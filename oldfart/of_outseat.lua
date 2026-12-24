OF=OF or{}
OF.outseat=OF.outseat or{}
local G=OF.outseat
G.OWN_SEAT={sumo=true,hexheat=true,drumroll=true,laststanding=true,oitc=true,hotpotato=true,greendemon=true,snd=true,skyaces=true,}G.LIVE_PRESS={camohunt=true,turncoat=true,giltframe=true,lastspark=true,trapline=true,crookedhand=true,}
function G.offers(key)
local modes=OF.gamemodes
if modes==nil or modes.when_out==nil then return false end
if key==nil then
local mode=modes.current()if mode==nil then return false end
key=mode.key
end
if type(key)~="string"then return false end
local row=modes.when_out(key)if row==nil or row.out=="none"then return false end
if G.OWN_SEAT[key]==true then return false end
return OF.util.asks(OF.spectate,"start")and OF.util.asks(OF.spectate,"watchable")end
local O=false
local ae=false
G.AUTO_SEAT={turncoat=true}G.AUTO_AFTER,G.AUTO_RETRY=75,30
local R=0
function G.auto_seats(key)if key==nil then
local mode=OF.gamemodes.current()key=mode~=nil and mode.key or nil
end
return key~=nil and G.AUTO_SEAT[key]==true
end
local function ao()
local list={}for _,aa in ipairs(OF.spectate.watchable())do
local li=OF.util.local_from_global(aa)if li~=nil and not OF.gamemodes.is_out(li)and OF.gamemodes.can_play(li)then
local role=OF.gamemodes.role(li)if role~=""and role~=OF.gamemodes.WAITING then
table.insert(list,{globalIndex=aa,localIndex=li})end
end
end
return list
end
local function U()
local best,ab=nil,nil
for _,entry in ipairs(ao())do
local near=OF.gamemodes.distance(0,entry.localIndex)or math.huge
if best==nil or near<ab
or(near==ab and entry.localIndex<best.localIndex)then
best,ab=entry,near
end
end
if best==nil then return nil end
return best.globalIndex
end
G.COMMAND="sitout"
function G.sitting_out()return OF.util.asks(OF.speedrun,"is_excluded")and OF.speedrun.is_excluded(0,OF.speedrun.KIND_MODE)end
function G.set_sitting_out(on)if not OF.util.asks(OF.speedrun,"set_excluded")then
return false,"Sitting out is not available in this build."end
return OF.speedrun.set_excluded(0,on==true,OF.speedrun.KIND_MODE)end
function G.reset_mine()if not G.sitting_out()then return false end
return G.set_sitting_out(false)==true
end
function G.toggle()return G.set_sitting_out(not G.sitting_out())end
local X=false
local P=false
local function J()
local modes=OF.gamemodes
local ak=modes.state()if ak==modes.OFF then
X,P=false,false
return false
end
if OF.util.asks(modes,"left_out_of_this_round")and modes.left_out_of_this_round(0)then
X=true
elseif ak==modes.COUNTDOWN or ak==modes.LOBBY or modes.is_waiting()then
X,P=false,false
end
return X
end
function G.roaming()return P and J()end
local function am()
local modes=OF.gamemodes
if modes.state()==modes.OFF then return false end
if G.sitting_out()then return false end
if J()then return not P end
if not G.offers()then return false end
if modes.is_over()then return modes.survived(0)==false end
return modes.is_out(0)end
local function N()return OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()end
local function ag()if ae then return end
ae=true
if G.line()~=nil then return end
if J()then
OF.notify.show("Round on - D-pad left watches","info",8)elseif G.offers()and G.auto_seats()then
OF.notify.show("You are dead - you watch the living (L / R: the next one)","info",8)elseif G.offers()then
OF.notify.show("D-pad left watches the rest","info",8)end
end
local function aB(m)if OF.util.menu_has_screen()then return end
OF.input.poll(m)if not OF.input.pressed(L_JPAD)then return end
if N()then
if not O then return end
if G.auto_seats()and not J()then return end
OF.spectate.stop()O=false
return
end
local aw=U()if aw==nil then
OF.util.report(false,"There is nobody left to watch.")return
end
O=OF.spectate.start(aw)==true
end
local function ah()if not O then return end
O=false
if OF.util.asks(OF.spectate,"stop")then OF.spectate.stop()end
end
function G.leave_button()if true then return nil,nil end
local input=OF.input
if input==nil or type(input.OPEN_BUTTONS)~="table"then return nil,nil end
local ax=OF.util.asks(input,"opener")and input.opener()or nil
local aC=OF.util.asks(input,"wheel_button")and input.wheel_button()or nil
for _,entry in ipairs(input.OPEN_BUTTONS)do
if entry.button~=ax and entry.button~=aC then
return entry.button,entry.name
end
end
return nil,nil
end
function G.choosing()
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.ACTIVE then return false end
if G.sitting_out()then return false end
if J()then return not P end
return modes.is_out(0)end
function G.leave()if not G.choosing()then return false,"There is no round to leave."end
if N()and OF.util.asks(OF.spectate,"can_stop")and OF.spectate.can_stop()then
OF.spectate.stop()end
O=false
if J()then
P=true
if OF.util.asks(OF.groups,"leave_me")then OF.groups.leave_me("leave")end
OF.notify.show("You play on your own until the next round","info",6)return true
end
return G.set_sitting_out(true)end
G.WALK_EVERY=150
local T=0
local ad=false
function G.in_round_room(level)
local modes=OF.gamemodes
if modes==nil or modes.state()==modes.OFF then return false end
if OF.util.asks(OF.groups,"has_list")and OF.groups.has_list(OF.groups.MODE)then
return OF.groups.mine()==OF.groups.MODE
end
if OF.util.asks(OF.groups,"sat_out")and OF.groups.mine()==OF.groups.FREE and OF.groups.sat_out("mode")then
return false
end
local mode=modes.current()if mode~=nil and mode.wholeGame then return nil end
local place=modes.round_place()if place==nil then return nil end
if level==nil then
local np=gNetworkPlayers[0]if np==nil then return nil end
level=np.currLevelNum
end
if level==place.level then return true end
local also=place.also
if OF.util.asks(OF.modeworld,"castle_also")then
also=OF.modeworld.castle_also(mode~=nil and mode.key or nil,place.level,place.also)end
for _,other in ipairs(also or{})do
if other==level then return true end
end
return false
end
G.afkOut=false
function G.afk_out()G.afkOut=true
return true
end
function G.back_in_round()G.leftRound=false
G.afkOut=false
return true
end
function G.free_of_the_round()
local modes=OF.gamemodes
if modes==nil or modes.state()==modes.OFF then
G.afkOut=false
G.leftRound=false
return false
end
if G.afkOut or G.leftRound then return true end
if OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()then
return false
end
if G.sitting_out()then return true end
return P and J()end
function G.plays_free()if not G.free_of_the_round()then return false end
if N()then return false end
return G.in_round_room()==false
end
function G.way_out()
local back=OF.util.asks(OF.gamemodes,"lobby_way_back")and OF.gamemodes.lobby_way_back()or nil
if back~=nil then return back end
local ways={{level=LEVEL_CASTLE_GROUNDS,area=1},{level=LEVEL_CASTLE,area=1},{level=LEVEL_CASTLE_COURTYARD,area=1},{level=LEVEL_BOB,area=1},}for _,way in ipairs(ways)do
if way.level~=nil and G.in_round_room(way.level)==false then
return way
end
end
return nil
end
local function ap()if not G.free_of_the_round()then
T,ad=0,false
return
end
if G.plays_free()then return end
if N()then return end
if G.in_round_room()~=true then return end
local aE=gNetworkPlayers[0]if aE==nil or not aE.currAreaSyncValid then return end
if T>0 then
T=T-1
return
end
T=G.WALK_EVERY
local way=G.way_out()if way==nil then return end
if not ad then
ad=true
OF.notify.show("A round is being played here - you are walked out of it","info",6)end
OF.groups.engine_warp(way.level,way.area,0)end
G.leftRound=false
function G.may_leave_round()
local modes,aF=OF.gamemodes,OF.groups
if modes==nil or not OF.util.asks(aF,"mine")then return false end
if aF.mine()~=aF.MODE then return false end
local aq=modes.state()return aq==modes.COUNTDOWN or aq==modes.ACTIVE
end
function G.leave_this_round()if not G.may_leave_round()then return false,"There is no round to leave."end
if N()and OF.util.asks(OF.spectate,"can_stop")and OF.spectate.can_stop()then
OF.spectate.stop()end
O=false
G.leftRound=true
OF.groups.leave_me("leave")
OF.notify.show("You left this round - you are dealt in again at the next one","info",6)return true
end
function G.leave_round_row(panel)if panel==nil or not G.may_leave_round()then return nil end
local row=panel.row(OF.lang.t("Leave this round"),255,200,140,function()if OF.util.report(G.leave_this_round())then panel.close()end
end)return panel.with_help(row,"out of this round now and back in the next one - sitting rounds out is the lasting tick")end
G.REJOIN_SAYS={out="watch",role="seeker",zero="zero"}
function G.join_says()
local aD,modes=OF.groups,OF.gamemodes
if not OF.util.asks(aD,"may_join")or modes==nil then return nil end
if aD.may_join(aD.MODE)then
local back=OF.util.asks(modes,"my_rejoin")and modes.my_rejoin()or nil
if back~=nil then return G.REJOIN_SAYS[back]or"watch"end
local role=modes.role(0)
local av=modes.state()==modes.ACTIVE and role~=nil
and(modes.OUT_ROLES[role]==true or role==modes.WAITING)if av then return"watch"end
return"join"end
if aD.mine()~=aD.FREE or not aD.has_list(aD.MODE)then return nil end
if modes.state()~=modes.ACTIVE and modes.state()~=modes.COUNTDOWN then return nil end
if G.sitting_out()then
local back=OF.util.asks(modes,"my_rejoin")and modes.my_rejoin()or nil
if back~=nil then return G.REJOIN_SAYS[back]or"watch"end
end
local mode=modes.current()if mode~=nil and OF.util.asks(modes,"refuses_latecomers")and modes.refuses_latecomers(mode.key)then
return"closed"end
if G.sitting_out()then return"join"end
return nil
end
function G.join_running_row(panel)
local aA=OF.groups
if not OF.util.asks(aA,"may_join")or panel==nil then return nil end
local g,text,help=nil,nil,nil
local says=G.join_says()if says=="closed"then
return panel.label_row(OF.lang.t("This round takes no latecomers - you play the next one"))elseif says=="watch"then
g,text,help=aA.MODE,OF.lang.t("Watch running round"),"you stepped out of this round - you watch it and play the next one"elseif says=="seeker"then
g,text,help=aA.MODE,OF.lang.t("Join as seeker"),"you left this round - you come back on the seeking side"elseif says=="zero"then
g,text,help=aA.MODE,OF.lang.t("Join (score starts at 0)"),"you left this round - you play on, your score starts again at 0"elseif says=="join"then
g,text,help=aA.MODE,OF.lang.t("Join running round"),"deals you into the round that is on, by its own latecomer rule"elseif aA.may_join(aA.RUN)then
g,text,help=aA.RUN,OF.lang.t("Watch the run"),"a run takes latecomers as watchers until the next one"end
if g==nil then return nil end
local row=panel.row(text,140,255,160,function()if g==aA.MODE and G.sitting_out()then
if OF.util.report(G.set_sitting_out(false))then panel.close()end
return
end
if OF.util.report(aA.ask_join(g))then panel.close()end
end)return panel.with_help(row,help)end
local function aj(m)
local modes=OF.gamemodes
local al=modes.state()if al==modes.OFF or al==modes.COUNTDOWN or al==modes.LOBBY then
ae=false
end
if not G.choosing()then return end
ag()if OF.util.menu_has_screen()then return end
local button=G.leave_button()if button==nil then return end
OF.input.poll(m)if OF.input.pressed(button)then OF.util.report(G.leave())end
end
local function step(m)if m==nil or m.playerIndex~=0 then return end
ap()aj(m)if G.plays_free()and OF.util.asks(OF.gamemodes,"is_ghost")and OF.gamemodes.is_ghost()then
OF.gamemodes.set_ghost(false)end
if not am()then
ah()R=0
return
end
if not J()and G.auto_seats()then
R=R+1
if not N()and R>=G.AUTO_AFTER
and(R-G.AUTO_AFTER)%G.AUTO_RETRY==0 then
local ay=U()if ay~=nil then
O=OF.spectate.start(ay)==true
end
end
end
if not N()then O=false end
aB(m)end
local function ai()
local modes=OF.gamemodes
if modes.state()~=modes.OFF then return true end
return OF.util.asks(OF.rounds,"is_running")and OF.rounds.is_running()end
function G.line()
local modes=OF.gamemodes
if modes==nil then return nil end
if G.sitting_out()then
if not ai()then return nil end
if OF.speedrun.muted_out(0)then
return OF.lang.t("You are muted and sit rounds out")end
return nil
end
if G.roaming()then
return OF.lang.t("You play on your own until the next round")end
if not G.choosing()then return nil end
if N()then return nil end
if J()then
return OF.lang.t("D-pad left to watch")end
if G.offers()and U()~=nil then
return OF.lang.t("D-pad left to watch")end
return nil
end
function G.leave_hint()return nil
end
local function az()if OF.util.menu_has_screen()then return end
local text=G.line()if text==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
OF.util.banner_low(text,0.7,200,200,200,255)end
hook_event(HOOK_BEFORE_MARIO_UPDATE,step,OF.LOCAL_MARIO)hook_event(HOOK_ON_HUD_RENDER,az,{group="any"})hook_chat_command("sitout","- sit the next rounds out, or join in again",function()return OF.util.report(G.toggle())end)
