OF=OF or{}
OF.fresh=OF.fresh or{}
local G=OF.fresh
G.STEPS={{name="the round",run=function()if OF.gamemodes==nil then return false end
if not OF.gamemodes.is_running()and OF.gamemodes.state()~=OF.gamemodes.RESULTS
and OF.gamemodes.state()~=OF.gamemodes.LOBBY then return false end
OF.gamemodes.stop(true)return true
end,},{name="the race",run=function()if OF.speedrun==nil or OF.speedrun.state()==OF.speedrun.OFF then
return false
end
OF.speedrun.stop(true)return true
end,},{name="the bingo card",run=function()if not OF.util.asks(OF.bingo,"running")then return false end
local had=OF.bingo.running()if had then OF.util.publish("ofBingoSeed",nil)end
if gGlobalSyncTable.ofBingoMode~=nil and OF.bingo.mode()~="mixed"then
OF.util.publish("ofBingoMode",nil)had=true
end
return had
end,},{name="the queue",run=function()if OF.rounds==nil then return false end
local had=OF.rounds.is_running()or OF.rounds.count()>0
if not had then return false end
OF.rounds.stop(true)
OF.rounds.clear()return true
end,},{name="the tournament",run=function()if not OF.util.asks(OF.tournament,"put")then return false end
return OF.tournament.put(false)==true
end,},{name="the sides",run=function()if OF.teams==nil or not OF.teams.in_play()then return false end
local aM=OF.teams.clear_all()return aM==true
end,},{name="the arena",run=function()if OF.arena==nil or gGlobalSyncTable.ofArenaClear~=true then return false end
OF.arena.close()return true
end,},{name="the swap timer",run=function()if not OF.util.asks(OF.swap,"stop_timer")then return false end
return OF.swap.stop_timer()==true
end,},{name="the chaos",covers="the chaos",run=function()if OF.chaos==nil or not OF.util.asks(OF.chaos,"on")then return false end
if not OF.chaos.on()then return false end
return OF.chaos.set(0)==true
end,},{name="the randomizer",run=function()if OF.rando==nil then return false end
local any=false
if OF.util.asks(OF.rando,"is_on")and OF.rando.is_on()and OF.util.asks(OF.rando,"set_on")then
any=OF.rando.set_on(false)==true
end
local moved=false
if OF.util.asks(OF.rando,"choice")and type(OF.rando.KNOBS)=="table"then
for _,aO in ipairs(OF.rando.KNOBS)do
if OF.rando.choice(aO.key)~=OF.rando.default(aO.key)then
moved=true
break
end
end
end
if moved and OF.util.asks(OF.rando,"reset")then
OF.rando.reset()any=true
end
return any
end,},{name="the painting shuffle",run=function()if not OF.util.asks(OF.shuffle,"seed")then return false end
local seed=OF.shuffle.seed()if seed==nil or seed==0 then return false end
return OF.shuffle.off()==true
end,},{name="the texture shuffle",run=function()
local M,a6=OF.modifiers,OF.texshuffle
if a6==nil or not OF.util.asks(M,"active")or not OF.util.asks(M,"apply_level")then return false end
local moved=false
for _,key in ipairs({a6.MODIFIER_KEY,a6.SWAP_KEY})do
if key~=nil and(M.active()[key]or 0)>0 then
M.apply_level(key,0,nil)moved=true
end
end
return moved
end,},{name="the rides",personal=true,run=function()if not OF.util.asks(OF.possess,"release_all")then return false end
return OF.possess.release_all()>0
end,},{name="the sprays",personal=true,run=function()if not OF.util.asks(OF.spray,"host_clear")or not OF.util.asks(OF.spray,"count")then return false end
if OF.spray.count()==0 then return false end
return OF.spray.host_clear(nil)==true
end,},{name="the carried powerups",personal=true,run=function()if not OF.util.asks(OF.powerups,"take_back_many")then
return false
end
local targets={}for _,player in ipairs(OF.util.connected_players())do
local ag=network_global_index_from_local(player.localIndex)if ag~=nil then
table.insert(targets,ag)end
end
if#targets==0 then return false end
local aP=OF.powerups.any_carried()or next(OF.powerups.mine or{})~=nil
OF.powerups.take_back_many(targets)return aP
end,},{name="the lobby's powerups",run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.powerups,"room_any")then return false end
if not OF.powerups.room_any()then return false end
return OF.powerups.clear_room()==true
end,},{name="the modifiers",covers="modifiers",run=function()if OF.modifiers==nil or not OF.modifiers.any()then return false end
if not OF.util.asks(OF.modifiers,"clear_now")then return false end
return OF.modifiers.clear_now()==true
end,},{name="my modifiers",covers="modifiers",personal=true,run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.modifiers,"clear_mine")then return false end
local aQ=OF.modifiers.mine_any()
OF.util.tell_all({ofp=OF.modifiers.PACKET,what="clearmine"})
OF.modifiers.clear_mine()return aQ
end,},{name="my harsh rules",covers="harsh rules",personal=true,run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.harsh,"clear_mine")then return false end
local aR=OF.harsh.mine_any()
OF.util.tell_all({ofp=OF.harsh.PACKET_MINE,what="clearmine"})
OF.harsh.clear_mine()return aR
end,},{name="my lobby rules",covers="the lobby rules",personal=true,run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.rules,"clear_everyones_mine")then return false end
return OF.rules.clear_everyones_mine()end,},{name="the cheats",covers="cheats",personal=true,run=function()if not OF.util.is_host()then return false end
if OF.cheats==nil or OF.cheats.clear_local==nil then return false end
local aS=false
for _,aT in pairs(OF.cheats.active or{})do
if aT~=nil and aT~=false then aS=true end
end
if#G.cheat_wearers()==0 and not aS then
if OF.cheats.publish_mine~=nil then OF.cheats.publish_mine()end
return false
end
OF.util.tell_all({ofp=OF.cheats.PACKET,what="clear"})
OF.cheats.clear_local()return true
end,},{name="the lobby's cheats",covers="cheats",run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.cheats,"room_any")then return false end
if not OF.cheats.room_any()then return false end
return OF.cheats.clear_room()==true
end,},{name="the hats",personal=true,run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.hats,"anyone_chose")then return false end
if not OF.hats.anyone_chose()then return false end
OF.util.tell_all({ofp=OF.hats.PACKET_SET,clear=1})
OF.hats.forget_mine()return true
end,},{name="the lobby's hats",run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.hats,"room_any")then return false end
local aB=OF.hats.room_any()
local aL=OF.util.asks(OF.hats,"room_fit_any")and OF.hats.room_fit_any()if not aB and not aL then return false end
local ad=true
if aB then ad=OF.hats.clear_room()==true end
if aL then ad=(OF.hats.clear_room_fit()==true)and ad end
return ad
end,},{name="the costumes",personal=true,run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.costumes,"anyone_chose")then return false end
if not OF.costumes.anyone_chose()then return false end
OF.util.tell_all({ofp=OF.costumes.PACKET_SET,clear=1})
OF.costumes.forget_mine()return true
end,},{name="the lobby's costume",run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.costumes,"room_any")then return false end
if not OF.costumes.room_any()then return false end
return OF.costumes.clear_room()==true
end,},{name="a different face every round",personal=true,run=function()if not OF.util.asks(OF.costumes,"rolling")or not OF.costumes.rolling()then return false end
OF.costumes.set_rolling(false)return true
end,},{name="the automatic rules",run=function()if not OF.util.is_host()or not OF.util.asks(OF.trouble,"rule_list")then return false end
local moved=false
for _,aC in ipairs(OF.trouble.rule_list())do
if aC.default~=nil and OF.trouble.mode(aC.key)~=aC.default then
moved=(OF.trouble.set_mode(aC.key,aC.default)==true)or moved
end
end
return moved
end,},{name="who may change a look",run=function()if not OF.util.is_host()or not OF.util.asks(OF.forgelook,"allowed")then return false end
if OF.forgelook.allowed()then return false end
return OF.forgelook.set_allowed(true)==true
end,},{name="the shapes and shows people chose",personal=true,run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.theme,"anyone_chose")then return false end
local had=OF.theme.anyone_chose()
OF.util.tell_all({ofp=OF.theme.PACKET_CLEAR})
OF.theme.forget_shape_mine()
OF.theme.set_show_mine(nil)return had
end,},{name="the lobby's light show",covers="the light show",run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.theme,"borrow_show")then return false end
return OF.theme.borrow_show(OF.theme.SHOW_DEFAULT)==true
end,},{name="the lobby's shape",covers="how everybody is drawn",run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.theme,"borrow_shape")then return false end
return OF.theme.borrow_shape(OF.theme.SHAPE_DEFAULT)==true
end,},{name="the moves",covers="the moves",run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.moves,"put_text")then return false end
return OF.moves.put_text("")==true
end,},{name="my moves",covers="the moves",personal=true,run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.moves,"clear_mine")then return false end
local aU=OF.moves.mine_any()
OF.util.tell_all({ofp=OF.moves.PACKET,what="clearmine"})
OF.moves.clear_mine()return aU
end,},{name="the pictures people built for themselves",personal=true,run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.modifiers,"forget_vision_mine")then
return false
end
local aV=OF.modifiers.vision_mine_any()
OF.util.tell_all({ofp=OF.modifiers.PACKET,what="clearvision"})
OF.modifiers.forget_vision_mine()return aV
end,},{name="the lobby's picture",covers="the lobby's picture",run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.modifiers,"borrow_vision")then
return false
end
return OF.modifiers.borrow_vision("")==true
end,},{name="the enemies you chose",personal=true,run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.enemies,"forget_mine")then return false end
local aW=OF.util.asks(OF.enemies,"mine_any")and OF.enemies.mine_any()
OF.util.tell_all({ofp=OF.enemies.PACKET,what="clear"})
OF.enemies.forget_mine()return aW==true
end,},{name="the enemies",covers="the enemies",run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.enemies,"put_text")then return false end
return OF.enemies.put_text("")==true
end,},{name="the music people chose for themselves",personal=true,run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.music,"anyone_chose")then return false end
local had=OF.music.anyone_chose()
OF.util.tell_all({ofp=OF.music.PACKET_CLEAR})
OF.music.forget_mine()return had
end,},{name="the lobby's music",covers="the lobby's music",run=function()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.music,"put_lobby")then return false end
return OF.music.put_lobby(OF.music.VANILLA)==true
end,},{name="the vote",run=function()if OF.vote==nil or not OF.vote.is_open()then return false end
return OF.vote.cancel()==true
end,},{name="the jail",run=function()if OF.jail==nil then return false end
local ah=0
for _,entry in ipairs(OF.util.connected_players())do
if OF.jail.is_jailed(entry.localIndex)then
if OF.jail.release(entry.localIndex,true)then
ah=ah+1
end
end
end
if OF.util.asks(OF.jail,"forget_all_stored_sentences")then
ah=ah+OF.jail.forget_all_stored_sentences()end
return ah>0
end,},{name="the mutes",run=function()if OF.mute==nil then return false end
local ak=0
for _,entry in ipairs(OF.util.connected_players())do
if OF.mute.is_muted(entry.localIndex)then
OF.mute.set(entry.localIndex,false,true)ak=ak+1
end
end
return ak>0
end,},{name="what was built",forge=true,run=function()
local F=OF.forge
if F==nil then return false end
local did=false
if OF.util.asks(OF.spawner,"release_cage_kids")and OF.spawner.release_cage_kids()>0 then did=true end
if#F.placed>0 and F.clear()==true then did=true end
if OF.util.asks(F,"clear_run")and OF.util.is_host()then
local ok,aX=F.clear_run("all","all","every",0)if ok and aX~=nil and not string.find(tostring(aX),"Nothing of that kind",1,true)then did=true end
end
if OF.util.is_host()and OF.util.asks(OF.bonusstars,"drop_forge")and OF.bonusstars.drop_forge(nil)>0 then did=true end
return did
end,},{name="what was dug and raised",forge=true,run=function()if not OF.util.is_host()or not OF.util.asks(OF.terrain,"repair_world")then return false end
local aY=not OF.util.asks(OF.terrain,"world_shaped")or OF.terrain.world_shaped()return OF.terrain.repair_world()==true and aY
end,},{name="the clearing page's picks",forge=true,run=function()
local F=OF.forge
if F==nil then return false end
local moved=(F.clearWhose~=nil and F.clearWhose~="all")or(F.clearWhere~=nil and F.clearWhere~="here")F.clearWhose,F.clearWhere="all","here"return moved
end,},{name="this level's Energy mode",run=function()
local C=OF.logic~=nil and OF.logic.circuit or nil
if C==nil or not OF.util.asks(C,"energy_here")or not C.energy_here()then return false end
return C.set_energy(false)~=false
end,},{name="the screen message",run=function()if gGlobalSyncTable.ofMessage==nil or gGlobalSyncTable.ofMessage==""then
return false
end
OF.util.publish("ofMessage","")return true
end,},{name="every page's own options",run=function()
local moved=0
local keys={}for key,module in pairs(OF)do
if type(module)=="table"and type(rawget(module,"OPTS_KEY"))=="string"and type(rawget(module,"OPTS"))=="table"then
keys[#keys+1]=key
end
end
table.sort(keys)for _,key in ipairs(keys)do
local al=OF[key].OPTS_KEY
if gGlobalSyncTable[al]~=nil and gGlobalSyncTable[al]~=""then
OF.util.publish(al,nil)moved=moved+1
end
end
return G.reset_all("reset_options")+moved>0
end,},{name="every mode's settings",run=function()
local a1=OF.gamemodes
if not OF.util.is_host()or a1==nil or type(a1.optionChoice)~="table"then return false end
local moved=next(a1.optionChoice)~=nil or(type(a1.targetChoice)=="table"and next(a1.targetChoice)~=nil)
local V=OF.mapvote
if V~=nil and type(V.wantVote)=="table"and next(V.wantVote)~=nil then moved=true end
if not moved then return false end
for key in pairs(a1.optionChoice)do a1.optionChoice[key]=nil end
if type(a1.targetChoice)=="table"then
for key in pairs(a1.targetChoice)do a1.targetChoice[key]=nil end
end
if V~=nil and type(V.wantVote)=="table"then
for key in pairs(V.wantVote)do V.wantVote[key]=nil end
end
return true
end,},{name="what each player picked on the other pages",personal=true,run=function()
OF.util.tell_all({ofp=G.MINE_PACKET,from=network_global_index_from_local(0)})return G.reset_all("reset_mine")>0
end,},{name="what rounds left on each screen",run=function()
OF.util.tell_all({ofp=G.ROUNDS_PACKET,from=network_global_index_from_local(0)})return G.reset_all("reset_after_rounds")>0
end,},{name="each screen's own toggles",personal=true,run=function()
OF.util.tell_all({ofp=G.SCREEN_PACKET,from=network_global_index_from_local(0)})return G.reset_all("reset_screen")>0
end,},}G.MINE_PACKET="freshmine"G.SCREEN_PACKET="freshscreen"G.ROUNDS_PACKET="freshrounds"
function G.reset_all(name)
local keys={}for key,module in pairs(OF)do
if type(module)=="table"and type(rawget(module,name))=="function"then
keys[#keys+1]=key
end
end
table.sort(keys)
local moved=0
for _,key in ipairs(keys)do
local ok,did=pcall(OF[key][name])if ok and did==true then moved=moved+1 end
end
return moved
end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if data==nil then return end
if data.ofp==G.MINE_PACKET then
if not OF.util.from_host(data)then return end
G.reset_all("reset_mine")elseif data.ofp==G.SCREEN_PACKET then
if not OF.util.from_host(data)then return end
G.reset_all("reset_screen")elseif data.ofp==G.ROUNDS_PACKET then
if not OF.util.from_host(data)then return end
G.reset_all("reset_after_rounds")end
end,{group="FREE"})G.REGISTRIES={{name="modifiers",hold="standsdown",read=function()if not OF.util.asks(OF.modifiers,"active")then return nil end
local names={}for key in pairs(OF.modifiers.active())do
local entry=OF.modifiers.BY_KEY~=nil and OF.modifiers.BY_KEY[key]or nil
names[#names+1]=entry~=nil and entry.name or key
end
table.sort(names)return names
end,},{name="cheats",hold="byhand",read=function()if OF.cheats==nil or OF.cheats.cheats_of==nil then return nil end
local names={}for _,entry in ipairs(OF.util.connected_players())do
local aG=OF.cheats.cheats_of(entry.localIndex)if aG~=nil and aG~=""then names[#names+1]=aG end
end
return names
end,},{name="the chaos",differs={label="Chaos",rest="off"},hold="standsdown",read=function()if not OF.util.asks(OF.chaos,"on")then return nil end
if not OF.chaos.on()then return{}end
return{"rolling"}end,},{name="the lobby rules",hold="standsdown",plain=function()if not OF.util.asks(OF.rules,"round_text")then return nil end
return OF.rules.round_text()end,put=function(value)if not OF.util.asks(OF.rules,"publish_text")then return false end
local text=value
if type(value)=="table"then
text=OF.rules.restore_text(value)or value.text
end
if type(text)~="string"then return false end
if OF.rules.wire_text()==text then return false end
OF.rules.publish_text(text)if OF.util.asks(OF.rules,"apply")then OF.rules.apply()end
return true
end,read=function()if not OF.util.asks(OF.rules,"would_change_for_round")then
return nil
end
if not OF.rules.would_change_for_round()then return{}end
return{"set to something a round would not want"}end,},{name="the light show",differs={label="Disco light show",rest="off"},hold="standsdown",read=function()if not OF.util.asks(OF.theme,"show_key")then return nil end
if OF.theme.show_key()=="off"then return{}end
return{OF.theme.show().name}end,},{name="how everybody is drawn",differs={label="How everybody is drawn",rest="solid"},hold="standsdown",read=function()if not OF.util.asks(OF.theme,"shape_key")then return nil end
if OF.theme.shape_key()=="solid"then return{}end
return{OF.theme.shape().name}end,},{name="harsh rules",differs={label="Difficulty",rest="off"},hold="standsdown",plain="",put=function(value)if not OF.util.asks(OF.harsh,"put_text")then return false end
local aH=OF.util.asks(OF.harsh,"disarm")and OF.harsh.disarm()>0
local put=OF.harsh.put_text(value)==true
return put or aH
end,read=function()if not OF.util.asks(OF.harsh,"any_on")then return nil end
if not OF.harsh.any_on()then return{}end
return{OF.harsh.label()}end,},{name="the enemies",differs={label="The course's own enemies",rest="as the game has them"},hold="standsdown",read=function()if not OF.util.asks(OF.enemies,"text")then return nil end
if OF.enemies.text()==""then return{}end
return{OF.enemies.label()}end,},{name="the painting shuffle",differs={label="Painting shuffle",rest="off"},hold="lend",snap=function()if not OF.util.asks(OF.shuffle,"seed")then return nil end
return OF.shuffle.seed()end,plain=0,put=function(value)if not OF.util.asks(OF.shuffle,"borrow_seed")then return false end
return OF.shuffle.borrow_seed(value)==true
end,read=function()if not OF.util.asks(OF.shuffle,"seed")then return nil end
local seed=OF.shuffle.seed()if seed<=0 then return{}end
return{OF.lang.fill("castle @",seed)}end,},{name="the doorways",differs={label="Warp gun doorways",rest="none open"},hold="standsdown",snap=function()if not OF.util.asks(OF.doorways,"armed")then return nil end
return OF.doorways.armed()end,plain=false,put=function(value)if not OF.util.asks(OF.doorways,"put_armed")then return false end
return OF.doorways.put_armed(value)==true
end,read=function()if not OF.util.asks(OF.doorways,"armed")then return nil end
if not OF.doorways.armed()then return{}end
local aD=#OF.doorways.list()if aD==0 then return{}end
return{OF.lang.fill("@ open",aD)}end,},{name="the moves",differs={label="Controls editor",rest="as the game has them"},hold="standsdown",read=function()if not OF.util.asks(OF.moves,"text")then return nil end
if OF.moves.text()==""then return{}end
return{OF.moves.label()}end,},{name="players together",differs={label="Players together",rest="off"},hold="lend",snap=function()if not OF.util.asks(OF.together,"snapshot")then return nil end
return OF.together.snapshot()end,plain={},put=function(value)if not OF.util.asks(OF.together,"restore")then return false end
return OF.together.restore(value)>0
end,read=function()if not OF.util.asks(OF.together,"on_now")then return nil end
return OF.together.on_now()end,},{name="the lobby's music",differs={label="The lobby's music",rest="the game's own"},hold="standsdown",read=function()if not OF.util.asks(OF.music,"lobby_track")then return nil end
if OF.music.lobby_track()==0 then return{}end
return{OF.music.track_name(OF.music.lobby_track())}end,},{name="the playlist",differs={label="Playlist",rest="off"},hold="leavesalone",snap=function()if not OF.util.asks(OF.playlist,"is_on")then return nil end
return OF.playlist.is_on()end,plain=false,put=function(value)if not OF.util.asks(OF.playlist,"put")then return false end
return OF.playlist.put(value)==true
end,read=function()if not OF.util.asks(OF.playlist,"is_on")then return nil end
if not OF.playlist.is_on()then return{}end
return{"the lobby picks what plays next"}end,},{name="the lobby's picture",differs={label="The lobby's picture",rest="the game's own"},hold="standsdown",read=function()if not OF.util.asks(OF.modifiers,"vision_is_on")then return nil end
if not OF.modifiers.vision_is_on()then return{}end
return{OF.lang.t("the lobby's picture")}end,},{name="the world's size",differs={label="World size",rest="unchanged"},hold="lend",snap=function()if not OF.util.asks(OF.warp,"world_snapshot")then return nil end
return OF.warp.world_snapshot()end,plain={x=1.0,y=1.0,z=1.0},put=function(value)if not OF.util.asks(OF.warp,"borrow_world")then return false end
return OF.warp.borrow_world(value)==true
end,also=function()if not OF.util.asks(OF.warp,"pace_toggle")or OF.warp.pace_toggle()then return false end
if not OF.util.asks(OF.warp,"set_pace")then return false end
return OF.warp.set_pace(true)==true
end,read=function()if not OF.util.asks(OF.warp,"is_on")then return nil end
if not OF.warp.is_on()then return{}end
return{OF.warp.summary()}end,},{name="the standings",hold="leavesalone",snap=function()if not OF.util.asks(OF.standings,"snapshot")then return nil end
return OF.standings.snapshot()end,plain={},put=function(value)if not OF.util.asks(OF.standings,"restore")then return false end
return OF.standings.restore(value)==true
end,read=function()if not OF.util.asks(OF.standings,"count")then return nil end
local players=OF.standings.count()if players==0 then return{}end
return{OF.lang.fill("@ on the table",players)}end,},{name="the Coin Palace's house games",differs={label="House games",rest="on"},hold="leavesalone",snap=function()if not OF.util.asks(OF.palace,"house_games")then return nil end
return OF.palace.house_games()end,plain=true,put=function(value)if not OF.util.asks(OF.palace,"set_house_games")then return false end
if OF.util.asks(OF.palace,"house_games")and OF.palace.house_games()==(value==true)then
return false
end
return OF.palace.set_house_games(value==true)==true
end,read=function()if not OF.util.asks(OF.palace,"house_games")then return nil end
if OF.palace.house_games()then return{}end
return{OF.lang.t("off")}end,},}for _,registry in ipairs(G.REGISTRIES)do
if registry.put~=nil and registry.plain~=nil and registry.step~=false then
table.insert(G.STEPS,{name=registry.name,covers=registry.name,run=function()
local moved=G.put_down(registry)if registry.also~=nil then
local ok,more=pcall(registry.also)moved=(ok and more==true)or moved
end
return moved
end,})end
end
function G.put_down(registry)if registry.put==nil then return false end
local ok,moved=pcall(registry.put,G.plain_of(registry))return ok and moved==true
end
function G.plain_of(registry)if type(registry.plain)=="function"then
local ok,value=pcall(registry.plain)return ok and value or nil
end
return registry.plain
end
function G.take_all()
local store={}if not OF.util.is_host()then return store end
for _,registry in ipairs(G.REGISTRIES)do
if registry.hold=="lend"and registry.snap~=nil then
local ok,was=pcall(registry.snap)if ok and was~=nil then
store[registry.name]=was
G.put_down(registry)end
end
end
return store
end
function G.give_back_all(store)if type(store)~="table"then return 0 end
if not OF.util.is_host()then return 0 end
local put=0
for _,registry in ipairs(G.REGISTRIES)do
local was=store[registry.name]if was~=nil and registry.put~=nil then
local ok,moved=pcall(registry.put,was)if ok and moved==true then put=put+1 end
end
end
return put
end
G.HOLD_KEY="ofLock"G.HOLD_LETTER="h"
local O=nil
function G.held_by_host()
local v=gGlobalSyncTable[G.HOLD_KEY]return v~=nil and v~=false and string.find(tostring(v),G.HOLD_LETTER,1,true)~=nil
end
local function R()if OF.util.asks(OF.cheats,"room_changed")then OF.cheats.room_changed()end
end
function G.hold(on,P)if not OF.perms.can("jail")then return false,"Your rank cannot do that.","jail"end
if not OF.util.is_host()then
return false,"Only the host can hold the lobby."end
on=on==true
if on==G.held_by_host()then
return false,on and"The lobby is already held."or"The lobby is not being held."end
OF.util.publish(G.HOLD_KEY,on and G.HOLD_LETTER or"")if on then
O=G.take_all()elseif O~=nil then
local store=O
O=nil
G.give_back_all(store)end
if OF.util.asks(OF.perms,"set_lockdown")then OF.perms.set_lockdown(on)end
R()
local who=OF.util.presser(P)if on then
if who~=nil then
OF.notify.send_all("@ has taken hold of the lobby","warn",6,who)else
OF.notify.send_all("The host has taken hold of the lobby","warn",6)end
if P~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(P,OF.lang.t("took hold of the lobby"))end
OF.chatlog.add_system(OF.lang.t("took hold of the lobby"),who)else
if who~=nil then
OF.notify.send_all("@ let the lobby go - it is yours again","good",5,who)else
OF.notify.send_all("The lobby is yours again","good",5)end
if P~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(P,OF.lang.t("let go of the lobby"))end
OF.chatlog.add_system(OF.lang.t("let go of the lobby"),who)end
return true
end
function G.toggle_hold(az)return G.hold(not G.held_by_host(),az)end
hook_on_sync_table_change(gGlobalSyncTable,G.HOLD_KEY,G.HOLD_KEY,function()if OF.util.asks(OF.guard,"repair")and OF.guard.repair(G.HOLD_KEY)then
return
end
R()end)
local am=nil
local function U()
local g=OF.groups
if g==nil or g.free_here==nil then return end
local now=g.free_here()if now==am then return end
local first=am==nil
am=now
if first then return end
if OF.util.asks(OF.modifiers,"force_moved")then OF.modifiers.force_moved()end
R()if OF.util.asks(OF.rules,"apply")then OF.rules.apply()end
for _,fn in ipairs(g.listeners~=nil and g.listeners.free or{})do
local ok,a5=pcall(fn,{free=now})if not ok and g.fault~=nil then g.fault("listener threw on free",a5)end
end
end
G.tell_free_edge=U
hook_event(HOOK_UPDATE,U)
function G.cheat_wearers()
local ae={}if OF.cheats==nil or OF.cheats.cheats_of==nil then return ae end
for _,entry in ipairs(OF.util.connected_players())do
local aZ=OF.cheats.cheats_of(entry.localIndex)if aZ~=nil and aZ~=""then
ae[#ae+1]=entry.localIndex
end
end
return ae
end
function G.left_on()
local left={}for _,registry in ipairs(G.REGISTRIES)do
local ok,names=pcall(registry.read)if ok and names~=nil and#names>0 then
left[#left+1]={name=registry.name,what=table.concat(names,", ")}end
end
return left
end
G.DIFF_GROUPS={rules="How the game plays",lobby="The lobby",cheats="Other players' cheats",modifiers="Modifiers",allCheats="Cheats",locks="Locks",ranks="What a rank can do"}
function G.differences(all)
local list={}
local function add(group,name,now,rest)list[#list+1]={group=group,name=name,now=now,rest=rest}end
local a3=OF.rules
if a3~=nil and type(a3.LIST)=="table"and OF.util.asks(a3,"rest_of")then
for _,entry in ipairs(a3.LIST)do
if entry.hidden~=true then
local now=a3.lobby_value(entry.key)
local rest=a3.rest_of(entry)if now~=nil and rest~=nil and now~=rest then
add(G.DIFF_GROUPS.rules,entry.name,a3.option_name(entry,now),a3.option_name(entry,rest))end
end
end
end
for _,registry in ipairs(G.REGISTRIES)do
if all and registry.name=="modifiers"then
local ok,names=pcall(registry.read)if ok and type(names)=="table"then
for _,name in ipairs(names)do add(G.DIFF_GROUPS.modifiers,name,"on","off")end
end
end
if registry.differs~=nil then
local ok,names=pcall(registry.read)if ok and type(names)=="table"and#names>0 then
add(G.DIFF_GROUPS.lobby,registry.differs.label,table.concat(names,", "),registry.differs.rest)end
end
end
if OF.util.asks(OF.locks,"locked_names")then
for _,name in ipairs(OF.locks.locked_names())do add(G.DIFF_GROUPS.locks,name,"locked","open")end
end
if OF.util.asks(OF.perms,"changed_rules")then
for _,rule in ipairs(OF.perms.changed_rules())do add(G.DIFF_GROUPS.ranks,rule.name,rule.now,rule.rest)end
end
local modes=OF.gamemodes
if OF.util.asks(modes,"current")and OF.util.asks(modes,"is_open")and modes.is_open()==true then
local mode=modes.current()if mode~=nil and type(mode.options)=="table"then
local group=OF.lang.fill("This round: @",OF.lang.t(mode.name))for _,T in ipairs(mode.options)do
local first=OF.util.asks(modes,"option_first")and modes.option_first(T)or(T.choices~=nil and T.choices[1]or nil)
local now=modes.option_now(T.key)if first~=nil and now~=nil and now~=first.key and modes.option_shown(mode,T)then
local a_=now
for _,choice in ipairs(T.choices)do
if choice.key==now then a_=choice.name or now end
end
add(group,T.name,a_,first.name or first.key)end
end
end
end
if OF.cheats~=nil and OF.util.asks(OF.cheats,"cheats_of")then
for _,entry in ipairs(OF.util.connected_players())do
if all or entry.localIndex~=0 then
local aI=OF.cheats.cheats_of(entry.localIndex)if aI~=nil and aI~=""then
local np=gNetworkPlayers[entry.localIndex]
local who=np~=nil and OF.util.display_name(np.name)or"?"add(all and G.DIFF_GROUPS.allCheats or G.DIFF_GROUPS.cheats,who,aI,"none")end
end
end
end
return list
end
function G.uncovered()
local ax={}for _,step in ipairs(G.STEPS)do
if step.covers~=nil then ax[step.covers]=true end
end
local open={}for _,registry in ipairs(G.REGISTRIES)do
if not ax[registry.name]then open[#open+1]=registry.name end
end
return open
end
function G.here(J,X,aN)
local done={}for _,step in ipairs(G.STEPS)do
if not(X and step.personal)and not(aN and step.forge)then
local ok=step.run()if ok then table.insert(done,step.name)end
end
end
if OF.util.asks(OF.warp,"land_pending")and OF.warp.land_pending()and OF.util.asks(OF.net,"reload_level")then
if OF.net.reload_level()==true then
table.insert(done,OF.lang.t("the map"))end
end
G.say_what_is_stuck(J)if#done==0 then
if J~=nil then
OF.notify.send_to(network_global_index_from_local(J),"Nothing was holding the lobby","info",4)end
return true,done
end
local who=J~=nil and gNetworkPlayers[J]or nil
local name=who~=nil and who.name~=nil and who.name~=""and OF.util.name_safe(who.name)or nil
if X then
if name==nil then
OF.notify.send_all("The lobby was put back, everybody's own things left on","info",5)else
OF.notify.send_all("@ put the lobby back, and left everybody's own things on","info",5,name)end
elseif name==nil then
OF.notify.send_all("The lobby was started fresh","info",5)else
OF.notify.send_all("@ started the lobby fresh","info",5,name)end
if J~=nil then
OF.notify.send_to(network_global_index_from_local(J),"Put back: @","info",6,table.concat(done,", "))end
return true,done
end
function G.say_what_is_stuck(ai)
local aq={}
local open={}for _,name in ipairs(G.uncovered())do open[name]=true end
for _,aJ in ipairs(G.left_on())do
if open[aJ.name]then
aq[#aq+1]=aJ.name.." ("..aJ.what..")"end
end
if#aq==0 then return false end
if ai==nil then return false end
OF.notify.send_to(network_global_index_from_local(ai),"Something is still on that the reset cannot reach: @","warn",8,table.concat(aq,", "))return true
end
local function ap()
local F=OF.forge
if not OF.util.asks(F,"clear_run")or not OF.util.is_host()then return false end
local did=false
for _,kind in ipairs({"enemies","bosses","monsters","ghosts"})do
local ok,a0=F.clear_run(kind,"all","every",0)if ok and a0~=nil and not string.find(tostring(a0),"Nothing of that kind",1,true)then did=true end
end
return did
end
local function aw()
local M=OF.modifiers
if not OF.util.asks(M,"active")or not OF.util.asks(M,"apply_level")then return false end
local moved=false
for _,key in ipairs({"gravityswap","autograv"})do
if(M.active()[key]or 0)>0 then
M.apply_level(key,0,nil)moved=true
end
end
return moved
end
local function N(...)
local runs={...}return function()
local any=false
for _,run in ipairs(runs)do
local ok,moved=pcall(run)if ok and moved~=false then any=true end
end
return any
end
end
local function ao(page)return function()if not OF.util.asks(OF.cheats,"reset_keys")or not OF.util.asks(OF.cheats,"drawn_keys")then return false end
return OF.cheats.reset_keys(OF.cheats.drawn_keys(page))end
end
local function av(a4)return function()if not OF.util.asks(OF.modifiers,"reset_home")then return false end
return OF.modifiers.reset_home(a4)end
end
local function aa(which)return function()if not OF.util.asks(OF.rules,"reset_page")then return false end
return OF.rules.reset_page(which)end
end
local function call(module,fn,arg)return function()
local M=OF[module]if not OF.util.asks(M,fn)then return false end
return M[fn](arg)end
end
local function aK()if not OF.util.asks(OF.panel,"body_reset")then return false end
return OF.panel.body_reset()()end
local function aA()if not OF.util.asks(OF.panel,"ground_reset")then return false end
return OF.panel.ground_reset()()end
G.FEATURE_RESETS={{id="modes",group="round",name="the round and queue",said="Reset the round and queue",steps={"the round","the queue","the tournament","the sides","the arena","the swap timer","the bingo card"},help="the round, the queue, a tournament, the sides, the arena, the swap timer and the bingo card"},{id="runs",group="round",name="Runs",steps={"the race"},help="the race that is running"},{id="moves",group="page",name="Moves",steps={"the moves","my moves"},page=N(call("moves","clear",0),aK,ao("moves"),av("controls"),call("moves","clear_mine")),help="every move, how everybody moves, the stick and the ground pound - the lobby's and everybody's own"},{id="harsh",group="page",name="Difficulty",steps={"harsh rules","my harsh rules"},page=N(ao("harsh"),call("harsh","clear"),av("harsh"),call("harsh","clear_mine")),help="easier and harder, every row - the lobby's and everybody's own"},{id="rules",group="page",name="How the game plays",steps={},page=call("rules","reset_rules_page"),help="every rule and cheat on that page - the lobby's and everybody's own"},{id="enemies",group="page",name="The course's own enemies",steps={"the enemies","the enemies you chose"},page=N(call("enemies","ask_clear"),aa("enemies"),aa("singlelevels")),help="how the course's enemies dress and hit, and how many are left - the lobby's and everybody's own"},{id="world",group="page",name="World physics",steps={"the world's size"},page=N(call("gravity","reset_page"),aA,aa("collision")),help="size, gravity, the ground, walls and edges - the lobby's and everybody's own"},{id="twists",group="page",name="Twists",steps={"the chaos","the randomizer","the painting shuffle","the texture shuffle"},page=N(call("chaos","reset_settings"),call("rando","press","reset"),call("modifiers","reset_demon_opts"),call("clones","reset_opts")),help="Chaos and its settings, the Randomizer, the shuffles, the Green Demon and the Cosmic Clones - every modifier is a choice of Reset across pages"},{id="music",group="page",name="Music",steps={"the lobby's music","the music people chose for themselves","the playlist"},page=call("music","reset_page"),help="the lobby's music, the playlist and the page's settings, and everybody's own track"},{id="visuals",group="page",name="Visuals",steps={"the lobby's picture","the pictures people built for themselves","the lobby's light show","the shapes and shows people chose"},page=call("modifiers","reset_visuals_page"),help="the lobby's picture, the light show, the weather and the textures, and everybody's own"},{id="shapes",group="page",name="How players look",steps={"the lobby's shape","the shapes and shows people chose"},page=call("panel","reset_shapes_page"),help="the shape everybody is drawn as, the size and the name over a head, and everybody's own - what people wear is Reset across pages"},{id="readouts",group="page",name="Read-outs",steps={},page=call("panel","reset_readouts_page"),help="every read-out and helper, the lobby's and everybody's own"},{id="powerups",group="page",name="Powerups",steps={"the carried powerups","the lobby's powerups"},page=N(call("powerups","reset_page"),call("cheats","reset_weapons_page")),help="the lobby's powerups, everything carried, the Weapon page, and everybody's own"},{id="spray",group="page",name="Spray paint",steps={"the sprays"},page=call("spray","reset_page"),help="every mark, the lobby's limits and everybody's own brush"},{id="cheats",group="across",name="every cheat",said="Reset every cheat",steps={"the cheats","the lobby's cheats"},help="every cheat on every page it is drawn on - Moves, Difficulty, Powerups, How players look, World physics, Read-outs - the lobby's and everybody's own"},{id="modifiers",group="across",name="every modifier",said="Reset every modifier",steps={"the modifiers","my modifiers"},help="every modifier on every page - Moves, Difficulty, World physics, Visuals, How players look, Music, Twists - the lobby's and everybody's own"},{id="everyrule",group="across",name="every lobby rule",said="Reset every lobby rule",steps={"the lobby rules","my lobby rules"},help="every rule on every page - How the game plays, Read-outs, World physics, How players look - the lobby's and everybody's own"},{id="gravity",group="across",name="Gravity swap",run=aw,help="Gravity Swap and its auto-turn off"},{id="players",group="across",name="hats, costumes, rides and doorways",said="Reset hats, costumes, rides and doorways",steps={"the hats","the lobby's hats","the costumes","the lobby's costume","the rides","players together","the doorways"},help="what everybody wears, the lobby's own, the rides, players carrying each other and the doorways"},}G.FEATURE_BY={}for at,f in ipairs(G.FEATURE_RESETS)do G.FEATURE_BY[f.id]=at end
G.PAGE_PACKET="freshpage"
function G.run_named(names)
local want,did={},false
for _,name in ipairs(names or{})do want[name]=true end
for _,step in ipairs(G.STEPS)do
if want[step.name]then
local ok,moved=pcall(step.run)if ok and moved==true then did=true end
end
end
return did
end
function G.forge_every()if not OF.util.is_host()then return false,"Only the host."end
if not G.run_named({"what was built","what was dug and raised"})then
return true,"Nothing the Forge built is standing"end
OF.notify.send_all("@ was put back","info",5,OF.lang.t("Forge"))return true
end
function G.clear_spawned()if not OF.util.is_host()then return false,"Only the host."end
if not ap()then return true,"No enemy placed in any level"end
return true,"Every enemy placed is taken down, in every level"end
function G.page_own(at)
local f=G.FEATURE_RESETS[math.floor(tonumber(at)or 0)]if f==nil or f.page==nil then return false end
if OF.util.asks(OF.perms,"as_plain")then OF.perms.as_plain(f.page)else pcall(f.page)end
if OF.util.asks(OF.panel,"mark_dirty")then OF.panel.mark_dirty()end
return true
end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if data==nil or data.ofp~=G.PAGE_PACKET then return end
if OF.util.is_host()or not OF.util.from_host(data)then return end
G.page_own(data.at)end,{group="FREE"})
function G.feature_here(at,a2)at=math.floor(tonumber(at)or 0)
local f=G.FEATURE_RESETS[at]if f==nil then return false,"No such reset."end
local did=false
if f.run~=nil then
local ok,moved=pcall(f.run)did=ok and moved==true
end
if f.page~=nil then
local ok,moved=pcall(f.page)did=(ok and moved~=false)or did
OF.util.tell_all({ofp=G.PAGE_PACKET,at=at})end
did=G.run_named(f.steps)or did
if not did then return true,OF.lang.fill("Nothing to put back in @",OF.lang.t(f.name))end
OF.notify.send_all("@ was put back","info",5,OF.lang.t(f.name))return true
end
function G.run_feature(id)
local at=G.FEATURE_BY[id]if at==nil then return false,"No such reset."end
if not OF.util.is_host()then return OF.net.host_does("freshpart",at)end
if not OF.perms.can("settings")then
return false,"Your rank cannot do that.","settings"end
return G.feature_here(at,0)end
local aj=false
function G.ready()if aj then return end
if not OF.util.asks(OF.net,"register_action")then return end
aj=true
OF.net.register_action("fresh","settings",function(aE,keep)if not OF.util.is_host()then return false,"Only the host."end
return G.here(aE,tonumber(keep)==1,tonumber(keep)==2)end)
OF.net.register_action("freshpart","settings",function(aF,at)if not OF.util.is_host()then return false,"Only the host."end
return G.feature_here(at,aF)end)end
hook_event(HOOK_UPDATE,function()G.ready()end,{group="FREE"})
function G.run(ab,ay)if not OF.util.is_host()then
return OF.net.host_does("fresh",ab and 1 or(ay and 2 or 0))end
if not OF.perms.can("settings")then
return false,"Your rank cannot do that.","settings"end
return G.here(0,ab==true,ay==true)end
