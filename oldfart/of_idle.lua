OF=OF or{}
OF.idle=OF.idle or{}
local G=OF.idle
local br=60*30
local bB=8
G.LEFT_OUT_FRAMES=0
local O=0
local X=0
local aH=nil
local aN,bd,bf=nil,nil,nil
G.BACK_QUIET_FRAMES=60
local function aI(frames)
local seconds=math.floor((frames or 0)/30)if seconds<60 then return string.format("%.0fs",seconds)end
return string.format("%.0fm",math.floor(seconds/60))end
function G.in_a_round(aO)
local cZ=OF.groups
if cZ~=nil and type(cZ.role)=="function"and cZ.role(aO or 0)==cZ.PLAY then return true end
if OF.gamemodes==nil or not OF.gamemodes.is_running()then return false end
local role=OF.gamemodes.role(aO)return role~=""and role~=OF.gamemodes.WAITING
end
function G.is_idle(bC)
local row=gPlayerSyncTable[bC]if row==nil then return false end
return row.ofIdle==true
end
function G.left_out(aA)if not G.is_idle(aA)then return false end
if G.in_a_round(aA)then return false end
local bV=G.away_for(aA)if bV==nil then return false end
return bV>=G.LEFT_OUT_FRAMES
end
function G.seconds_still()return math.floor(O/30)end
G.AWAY_TOAST="Away after a minute - out of rounds until you are back."
local function ay(value)if gPlayerSyncTable[0].ofIdle==value then return end
OF.util.publish_row(0,"ofIdle",value)if value then
X=0
aH=OF.util.optional("get_global_timer",nil)
OF.notify.show(G.AWAY_TOAST,"warn",5)else
local now=OF.util.optional("get_global_timer",nil)
local bg=X
if type(now)=="number"and type(aH)=="number"and now>=aH then
bg=math.max(bg,now-aH)end
aH=nil
local c_=OF.groups
local free=c_~=nil and type(c_.mine)=="function"and c_.mine()==c_.FREE
if bg>=G.BACK_QUIET_FRAMES then
if not free and OF.util.asks(OF.gamemodes,"is_running")and OF.gamemodes.is_running()and not G.in_a_round(0)then
OF.notify.show("Back after @. A round is on - you are in the next.","good",6,aI(bg))else
OF.notify.show("Back after @. You are in the next round again.","good",4,aI(bg))end
end
X=0
end
end
function G.mark_back()O=0
ay(false)return true
end
function G.in_menu(bD)
local row=gPlayerSyncTable[bD or 0]return row~=nil and row.ofInMenu==true
end
local function a1(m)
local open=OF.util.menu_has_screen()if G.in_menu(0)~=open then OF.util.publish_row(0,"ofInMenu",open)end
if open then OF.util.keep_awake(m)end
end
local a7,a8=0,0
function G.stick_reads_menu()
local x,y=OF.input.stickX or 0,OF.input.stickY or 0
local b3,b4=a7,a8
a7,a8=x,y
if not OF.util.menu_has_screen()then return false end
local bE=OF.input.DEVICE_DEAD or 30
local out=math.abs(x)>=bE or math.abs(y)>=bE
if not out then return false end
local b5=math.abs(b3)>=bE or math.abs(b4)>=bE
if not b5 then return true end
return math.abs(x-b3)+math.abs(y-b4)>=(OF.input.DEVICE_TRAVEL or 8)end
local function cg(m)if m==nil or m.playerIndex~=0 then return end
a1(m)
OF.input.poll(m)if G.is_idle(0)then X=X+1 else X=0 end
local moved=false
if aN~=nil then
moved=math.abs(m.pos.x-aN)>bB
or math.abs(m.pos.y-bd)>bB
or math.abs(m.pos.z-bf)>bB
if not moved then moved=G.walked(m,aN,bd,bf)end
end
aN,bd,bf=m.pos.x,m.pos.y,m.pos.z
local ad=G.in_a_round(0)if ad and not G.wasInRound then O=0 end
G.wasInRound=ad
if ad and not G.round_counts()then
O=0
G.warned=false
local cH=OF.groups
local over=cH~=nil and((type(cH.returning)=="function"and cH.returning())or(cH.of(0)==cH.MODE and OF.gamemodes~=nil and not OF.gamemodes.is_running()))if G.is_idle(0)and not over then ay(false)end
return
end
if OF.util.asks(OF.cabinet,"at")and OF.cabinet.at(0)then
O=0
G.warned=false
if G.is_idle(0)then ay(false)end
return
end
local bP=G.stick_reads_menu()
local b0=(OF.input.down~=0)or G.moved_counts(m,moved,ad)or bP
or(ad and G.present_in_round(m))if b0 then
O=0
if G.is_idle(0)then ay(false)end
return
end
O=O+1
local ch=ad and G.round_away_frames()or br
if ad then G.round_warn(O)end
if O>=ch and not G.is_idle(0)then
ay(true)if ad then G.leave_round()end
end
end
function G.moved_counts(m,moved,b1)if not moved then return false end
if not b1 then return true end
if(m.intendedMag or 0)>0 then return true end
local I=OF.input
local b6=(I~=nil and I.DEVICE_DEAD)or 30
return I~=nil and(math.abs(I.stickX or 0)>=b6 or math.abs(I.stickY or 0)>=b6)end
G.WALKED=120
local ab=0
function G.walked(m,x,y,z)if(m.intendedMag or 0)<=0 then
ab=0
return false
end
ab=ab+math.sqrt((m.pos.x-x)^2+(m.pos.y-y)^2+(m.pos.z-z)^2)if ab<G.WALKED then return false end
ab=0
return true
end
G.AFK_SECONDS=60
G.AFK_WARN_SECONDS=20
G.ROUND_AWAY_FRAMES=G.AFK_SECONDS*30
G.ROUND_WARN_FRAMES=(G.AFK_SECONDS-G.AFK_WARN_SECONDS)*30
function G.round_away_frames()
local bS=tonumber(G.AFK_SECONDS)or 60
local modes=OF.gamemodes
if bS==60 and modes~=nil and type(modes.flow_afk)=="function"and modes.is_running()then
local mode=modes.current()if mode~=nil and modes.FLOW~=nil and modes.FLOW[mode.key]~=nil then
local own=modes.flow_afk(mode,modes.role(0))if type(own)=="number"then bS=own end
end
end
return math.max(1,math.floor(bS*30))end
function G.round_warn_frames()return math.max(0,G.round_away_frames()-math.floor((tonumber(G.AFK_WARN_SECONDS)or 20)*30))end
G.IDLE_EXEMPT={hideseek=true,sardines=true,prophunt=true,copsandrobbers=true,camohunt=true}
function G.afk_exempt(mode,role)if mode==nil then return false end
local modes=OF.gamemodes
if modes~=nil and type(modes.flow_afk)=="function"and modes.FLOW~=nil and modes.FLOW[mode.key]~=nil then
if role==nil and modes.is_running()then role=modes.role(0)end
return modes.flow_afk(mode,role)==false
end
if mode.idleExempt==true or G.IDLE_EXEMPT[mode.key]then return true end
local bh=mode.contract
return type(bh)=="table"and bh.afk==false
end
function G.round_counts()
local cF=OF.groups
if cF~=nil and type(cF.mine)=="function"and cF.mine()==cF.RUN then
if cF.role(0)~=cF.PLAY then return false end
local sr=OF.speedrun
if sr==nil or type(sr.state)~="function"or sr.state()~=sr.ACTIVE then return false end
if type(sr.player_done)=="function"and sr.player_done(0)then return false end
return true
end
local modes=OF.gamemodes
if modes==nil or not modes.is_running()then return false end
if modes.state()~=modes.ACTIVE then return false end
local mode=modes.current()if mode==nil or G.afk_exempt(mode)then return false end
if OF.util.asks(modes,"is_out")and modes.is_out(0)then return false end
local spec=mode.headStart
if type(spec)=="table"and type(spec.left)=="function"then
local ok,left=pcall(spec.left)if ok and(tonumber(left)or 0)>0 then return false end
end
if G.waits_in_round(mode)then return false end
return true
end
G.TURN_WAITS={lastspark=true,crookedhand=true,tabletop=true,plankpanic=true,bowserblast=true,giltframe=true,tennis=true}
function G.waits_in_round(mode)
local modes=OF.gamemodes
if mode==nil or modes==nil then return false end
if G.TURN_WAITS[mode.key]then return true end
local row=modes.FLOW~=nil and modes.FLOW[mode.key]or nil
if row~=nil and row.afk=="turns"then return true end
if type(modes.player_done)=="function"then return modes.player_done(0)==true end
local row=gPlayerSyncTable[0]return row~=nil and(tonumber(row.ofGmTime)or 0)>0
end
function G.present_in_round(m)
local u=OF.util
if u.optional("is_game_paused",false)==true then return true end
if u.menu_has_screen()then return true end
if u.optional("djui_is_chatbox_open",false)==true then return true end
if u.optional("djui_console_is_open",false)==true then return true end
local c=m.controller
if c~=nil and(math.abs(c.extStickX or 0)>8 or math.abs(c.extStickY or 0)>8)then return true end
if(tonumber(u.optional("djui_hud_get_raw_mouse_x",0))or 0)~=0
or(tonumber(u.optional("djui_hud_get_raw_mouse_y",0))or 0)~=0 then return true end
if(m.health or 0x880)<0x100 then return true end
if type(u.action_group)=="function"and ACT_GROUP_CUTSCENE~=nil
and u.action_group(m.action)==u.action_group(ACT_GROUP_CUTSCENE)then return true end
local c0=OF.replay
if c0~=nil and type(c0.playing)=="function"and c0.playing()then return true end
if u.asks(OF.spectate,"is_active")and OF.spectate.is_active()then return true end
return false
end
G.warned=false
function G.round_warn(frames)if frames<G.round_warn_frames()then
G.warned=false
return false
end
if G.warned then return true end
local left=math.max(0,math.ceil((G.round_away_frames()-frames)/30))if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("roundstate",OF.lang.t("ARE YOU THERE?"),
OF.lang.fill("Out of the round in @s - press anything",left))end
G.warned=true
return true
end
function G.leave_round()G.warned=false
local cG=OF.groups
local ran=cG~=nil and type(cG.mine)=="function"and cG.mine()==cG.RUN
if OF.util.asks(cG,"leave_me")then cG.leave_me("afk")end
if not ran and OF.util.asks(OF.outseat,"afk_out")then OF.outseat.afk_out()end
if OF.util.asks(OF.notify,"show")then
if ran then
OF.notify.show("You were away - out of this run until the next one","info",6)else
OF.notify.show("You were away - out of this round until the next one","info",6)end
end
return true
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,cg,OF.LOCAL_MARIO)hook_event(HOOK_ON_LEVEL_INIT,function()aN,bd,bf=nil,nil,nil
if G.area_arm~=nil then G.area_arm()end
end)G.PACKET_BACK="iback"G.crumbsOff=false
local frames=0
local P={}
local a2={}
local ae={}
local ao={}
local ap={}
local al=nil
local aB=nil
local function bi(aq)if P[aq]~=nil then
P[aq]=nil
OF.util.pass_memo_bump()end
a2[aq]=nil
ae[aq]=nil
end
local function aJ(aP)ao[aP]=nil
ap[aP]=nil
end
local function bs(av,c1)
local stamp=tonumber(c1.lastReceived)if stamp==nil or stamp~=stamp or stamp<=0 then return end
if ao[av]==nil then
ao[av]=stamp
elseif stamp~=ao[av]then
ap[av]=true
end
end
function G.away_for(aQ)
local bW=P[aQ]if bW==nil then return nil end
if not G.is_idle(aQ)then return nil end
return frames-bW
end
function G.away_text(aR)if not G.is_idle(aR)then return""end
local bX=G.away_for(aR)if bX==nil then return OF.lang.t("away")end
return OF.lang.fill("away @",aI(bX))end
local function bt()if not OF.util.is_host()then return end
for i=1,MAX_PLAYERS-1 do
local cq=G.silent_for(i)if cq==nil then
ae[i]=nil
elseif cq>=G.QUIET_SECONDS then
if not ae[i]then
ae[i]=true
local cI=gNetworkPlayers[i]
local name=cI~=nil and OF.util.plain(cI.name)or""if name~=""then
if OF.util.asks(OF.actionlog,"auto")then
OF.actionlog.auto(OF.lang.fill("@ went quiet on the wire",name))end
end
end
elseif ae[i]then
ae[i]=false
local cJ=gNetworkPlayers[i]
local name=cJ~=nil and OF.util.plain(cJ.name)or""if name~=""then
if OF.util.asks(OF.actionlog,"auto")then
OF.actionlog.auto(OF.lang.fill("@ came back on the wire",name))end
end
end
end
end
G.CATCHUP_SECONDS=6
local T,U={},{}
local aa={}G.linkBacks=0
function G.on_link_back(name,run)if type(name)~="string"or name==""then return false end
if run==nil and U[name]~=nil then
U[name]=nil
for k,n in ipairs(T)do
if n==name then table.remove(T,k)break end
end
return true
end
if type(run)~="function"then return false end
if U[name]==nil then table.insert(T,name)end
U[name]=run
return true
end
function G.link_backs()
local out={}for _,name in ipairs(T)do out[#out+1]=name end
return out
end
function G.link_back(aS,cr)
local ci=gNetworkPlayers[aS]if ci==nil or not ci.connected then return 0 end
G.linkBacks=G.linkBacks+1
local ran=0
for _,name in ipairs(T)do
local ok=pcall(U[name],aS,ci.globalIndex,cr)if ok then ran=ran+1 end
end
local who=OF.util.plain(ci.name or"")or""if who~=""and OF.util.asks(OF.actionlog,"auto")then
OF.actionlog.auto(OF.lang.fill("@ caught up after @s off the wire",who,tostring(math.floor(cr))))end
return ran
end
function G.host_silent_for()if OF.util.is_host()then return nil end
local host=OF.util.local_from_global(0)
local cv=(host~=nil and host>0)and gNetworkPlayers[host]or nil
if cv==nil or not cv.connected then return nil end
local now=tonumber(OF.util.optional("clock_elapsed",0))
local bj=tonumber(cv.lastReceived)if now==nil or now~=now or now<=0 or bj==nil or bj~=bj or bj<=0 then
return nil
end
return math.max(0,now-bj),host
end
function G.peer_link(aw)if OF.util.is_host()or aw==nil or aw==0 then return nil end
local cj=gNetworkPlayers[aw]if cj==nil or not cj.connected then return nil end
if cj.globalIndex~=0 and not ap[aw]then return nil end
local now=tonumber(OF.util.optional("clock_elapsed",0))
local bk=tonumber(cj.lastReceived)if now==nil or now~=now or now<=0 or bk==nil or bk~=bk or bk<=0 then
return nil
end
return math.max(0,now-bk)end
local function az(i,bY)if bY==nil then
aa[i]=nil
elseif bY>=G.CATCHUP_SECONDS then
if bY>(aa[i]or 0)then aa[i]=bY end
elseif aa[i]~=nil then
local cw=aa[i]aa[i]=nil
G.link_back(i,cw)end
end
function G.link_watch()
local own=G.ownGap
G.ownGap=nil
if own~=nil then
if OF.util.is_host()then
for i=1,MAX_PLAYERS-1 do
if G.silent_for(i)~=nil then
aa[i]=nil
G.link_back(i,own)end
end
else
local _,host=G.host_silent_for()if host~=nil then
aa[host]=nil
G.link_back(host,own)end
end
return
end
if OF.util.is_host()then
for i=1,MAX_PLAYERS-1 do az(i,G.silent_for(i))end
else
local cK,host=G.host_silent_for()for i=1,MAX_PLAYERS-1 do
if i~=host then aa[i]=nil end
end
if host~=nil then az(host,cK)end
end
end
local function bb(bF,aK,cL)if not OF.util.is_host()then return false end
if not OF.util.asks(OF.net,"catch_up")then return false end
if OF.util.asks(OF.net,"replay_events")then OF.net.replay_events(bF,aK,cL)end
return OF.net.catch_up(aK)>0
end
G.on_link_back("joiner list",bb)
local function a3()if OF.util.is_host()then return false end
if not(OF.util.asks(OF.perms,"is_cohost")and OF.perms.is_cohost(0))then return false end
if OF.trouble==nil or OF.trouble.SEND_ACTION==nil then return false end
if not OF.util.asks(OF.net,"cohost_does")then return false end
return OF.net.cohost_does(OF.trouble.SEND_ACTION)==true
end
G.on_link_back("co-host echo",a3)G.AREA_STALL_SECONDS=8
G.AREA_LINK_SECONDS=2
G.AREA_RETRY_SECONDS=30
G.AREA_STALL_SAID="This area did not load - leave and come back in to retry"G.areaStalls=0
G.areaRetries=0
local N={armed=false,place=nil,since=nil,stalled=false,retriedAt=nil}
local function aT(cx)return tostring(cx.currLevelNum)..":"..tostring(cx.currAreaIndex)..":"..tostring(cx.currActNum)end
function G.area_arm()N.armed,N.since,N.stalled=true,nil,false
local cM=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
N.place=cM~=nil and aT(cM)or nil
end
function G.area_state()return N
end
function G.area_forget()N.armed,N.place,N.since=false,nil,nil
N.stalled,N.retriedAt=false,nil
G.areaStalls,G.areaRetries=0,0
end
local function ah(text)if OF.util.asks(OF.actionlog,"auto")then OF.actionlog.auto(text)end
end
function G.area_watch(now)
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil or not np.connected or now==nil then return nil end
local place=aT(np)if place~=N.place then
if N.place~=nil then G.area_arm()end
N.place=place
end
if np.currAreaSyncValid~=false then
N.armed,N.since,N.stalled=false,nil,false
return nil
end
if not N.armed then return nil end
if N.since==nil then N.since=now end
if N.stalled then return nil end
local aU=now-N.since
if aU<G.AREA_STALL_SECONDS then return"waiting"end
if not OF.util.is_host()then
local cs=G.host_silent_for()if cs==nil or cs>=G.AREA_LINK_SECONDS then return"waiting"end
end
N.stalled=true
G.areaStalls=G.areaStalls+1
local where=OF.util.asks(OF.util,"level_name")and OF.util.level_name(np.currLevelNum,np.currAreaIndex)or place
if OF.util.is_host()and G.in_a_round(0)then
ah(OF.lang.fill("This machine's entry to @ stalled for @s (left alone in a round)",where,tostring(math.floor(aU))))return"logged"end
if N.retriedAt~=nil and now-N.retriedAt<G.AREA_RETRY_SECONDS then
ah(OF.lang.fill("This machine's entry to @ stalled again after @s",where,tostring(math.floor(aU))))if OF.util.asks(OF.notify,"show")then OF.notify.show(G.AREA_STALL_SAID,"warn",6)end
return"told"end
N.retriedAt=now
G.areaRetries=G.areaRetries+1
ah(OF.lang.fill("This machine's entry to @ stalled for @s - entering it again",where,tostring(math.floor(aU))))
local level,area,cN=np.currLevelNum,np.currAreaIndex,np.currActNum
pcall(OF.net.warp_local,level,area,cN)G.area_arm()return"retried"end
local function a4()frames=frames+1
for _,at in pairs(P)do
if frames-at==G.LEFT_OUT_FRAMES then OF.util.pass_memo_bump()break end
end
local now=tonumber(OF.util.optional("clock_elapsed",0))if now~=nil and now==now and now>0 then
if al~=nil and now-al>=G.OWN_STALL_SECONDS then aB=now end
if al~=nil and now-al>=G.CATCHUP_SECONDS then
G.ownGap=math.max(G.ownGap or 0,now-al)end
al=now
end
if frames%10==0 and G.crumb_frame~=nil and not G.crumbsOff then G.crumb_frame()end
if frames%6==0 and G.net_frame~=nil then G.net_frame()end
if OF.diagLook and G.look_frame~=nil then G.look_frame()end
if frames%30~=0 then return end
for i=0,MAX_PLAYERS-1 do
local cy=gNetworkPlayers[i]if cy==nil or not cy.connected then
bi(i)aJ(i)else
bs(i,cy)
local away=G.is_idle(i)if away and a2[i]==false then
P[i]=frames
OF.util.pass_memo_bump()end
if not away and P[i]~=nil then
P[i]=nil
OF.util.pass_memo_bump()end
a2[i]=away
end
end
bt()G.link_watch()G.area_watch(now)end
hook_event(HOOK_UPDATE,a4)hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)if m==nil then return end
if OF.util.is_host()and G.note_drop~=nil and G.was_dropped(m.playerIndex)then
G.note_drop(m.playerIndex)end
bi(m.playerIndex)end)hook_event(HOOK_ON_PLAYER_CONNECTED,function(m)if m==nil then return end
bi(m.playerIndex)aJ(m.playerIndex)if G.seat_joined~=nil and OF.util.is_host()then G.seat_joined(m.playerIndex)end
end)
local function aG(aV)if not OF.util.is_host()then return false,"Only the host."end
if aV==0 then
G.mark_back()return true
end
local ok,why=OF.util.send_to_player(aV,{ofp=G.PACKET_BACK})if not ok then return false,why or"They have left the lobby."end
return true
end
function G.bring_back(aL)
local li=OF.util.local_from_global(aL)if li==nil then return false,"That player has left."end
if not G.is_idle(li)then return false,"They are not away."end
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("awayback",aL)end
return aG(li)end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if data~=nil and data.ofp=="lastrun"and G.hear_packet~=nil then
G.hear_packet(data)return
end
if data~=nil and(data.ofp=="lookask"or data.ofp=="looksay")and G.hear_look~=nil then
G.hear_look(data)return
end
if data==nil or data.ofp~=G.PACKET_BACK then return end
if not OF.util.from_host(data)then return end
if not G.is_idle(0)then return end
G.mark_back()
OF.notify.show("The host marked you as back","info",5)end)G.DROP_SECONDS=15
G.QUIET_SECONDS=7
function G.silent_for(aC)if not OF.util.is_host()then return nil end
if aC==nil or aC==0 then return nil end
local cz=gNetworkPlayers[aC]if cz==nil or not cz.connected then return nil end
local now=tonumber(OF.util.optional("clock_elapsed",0))if now==nil or now~=now or now<=0 then return nil end
local bl=tonumber(cz.lastReceived)if bl==nil or bl~=bl or bl<=0 then return nil end
local b7=now-bl
if b7<0 then b7=0 end
return b7
end
function G.was_dropped(ax)if ax==nil or ax==0 then return false end
local cO=gNetworkPlayers[ax]if cO==nil then return false end
local now=tonumber(OF.util.optional("clock_elapsed",0))if now==nil or now~=now or now<=0 then return false end
local bn=tonumber(cO.lastReceived)if bn==nil or bn~=bn or bn<=0 then return false end
local ct=now-bn
if ct<G.QUIET_SECONDS then return false end
if OF.util.is_host()then return true end
return G.guest_can_judge(ax,now,ct)end
G.OWN_STALL_SECONDS=1
function G.guest_can_judge(aW,now,cP)if not ap[aW]then return false end
if al~=nil and now-al>=G.OWN_STALL_SECONDS then return false end
if aB~=nil and now-aB<=cP then return false end
for i=1,MAX_PLAYERS-1 do
local ck=gNetworkPlayers[i]if i~=aW and ck~=nil and ck.connected and ck.globalIndex==0 then
local bo=tonumber(ck.lastReceived)if bo==nil or bo~=bo or bo<=0 then return false end
if now-bo>=G.QUIET_SECONDS then return false end
end
end
return true
end
function G.gone_quiet(bG)
local cu=G.silent_for(bG)return cu~=nil and cu>=G.QUIET_SECONDS
end
function G.silent_text(bH)
local b8=G.silent_for(bH)if b8==nil or b8<G.QUIET_SECONDS then return""end
return OF.lang.fill("silent @s",string.format("%.0f",b8))end
function G.link_note(aX)
local cQ=aX~=nil and gNetworkPlayers[aX]or nil
if cQ==nil then return OF.lang.t("no connection to read")end
local b9=math.floor(tonumber(cQ.ping)or 0)if b9>=1000 then
return OF.lang.t("round trip is over a second - the game stops counting there")end
return OF.lang.fill("@ms there and back - the game shows half of that",b9)end
function G.build_rows(panel,R)
local rows={}if R==nil then return rows end
local cA=gNetworkPlayers[R]if cA==nil then return rows end
local aY=G.silent_for(R)if aY~=nil and aY>=G.QUIET_SECONDS then
local left=G.DROP_SECONDS-aY
if left<0 then left=0 end
local a9=panel.with_help(panel.with_right(panel.label_row(OF.lang.fill("@'s game has said nothing for @s",OF.util.name_safe(cA.name),string.format("%.0f",aY)),255,150,150),
OF.lang.fill("dropped in @s",string.format("%.0f",left))),G.link_note(R))a9.key="idle_silent"rows[#rows+1]=a9
end
if not G.is_idle(R)then return rows end
local bu=network_global_index_from_local(R)table.insert(rows,panel.with_help(panel.with_right(panel.gated_row("speedrun",OF.lang.fill("Mark @ as back",cA.name),160,255,160,function()
OF.util.report(G.bring_back(bu))end),G.away_text(R)),
OF.lang.t("they decide for themselves - this asks their game to clear it")))return rows
end
do
G.CRUMB_KEY="ofLastRun"G.DROPLOG_KEY="ofDropLog"G.PACKET_LASTRUN="lastrun"G.CRUMB_EVERY=10
G.DROPLOG_KEEP=24
G.GAP_NOTED=3
G.JOIN_NEAR=60
G.HOST_LOST=10
local J={said=nil,wroteAt=nil,doing=nil,began=nil,level=nil,read=false,last=nil,told=false,sent=false,sendTries=0,frames=0}G.crumb=J
local function aD()
local now=tonumber(OF.util.optional("clock_elapsed",0))if now==nil or now~=now then return 0 end
return now
end
local function a5()
local t=tonumber(OF.util.optional("get_time",0))if t==nil or t~=t then return 0 end
return math.floor(t)end
local function field(text,most)text=tostring(text or"")text=text:gsub("[|;\n]","/")if most~=nil and#text>most then text=text:sub(1,most)end
return text
end
function G.activity()
local cl=gNetworkPlayers[0]
local parts={}
local modes=OF.gamemodes
if modes~=nil and modes.state~=nil and modes.state()~=modes.OFF then
local mode=modes.current~=nil and modes.current()or nil
local name=mode~=nil and(mode.name or mode.key)or"a round"
local bI=modes.state()
local when=(bI==modes.COUNTDOWN and"countdown of ")or(bI==modes.RESULTS and"results of ")or(bI==modes.LOBBY and"waiting for ")or""parts[#parts+1]=when..tostring(name)end
if OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()then
parts[#parts+1]="a speedrun"end
if OF.util.asks(OF.forge,"mode_live")and OF.forge.mode_live()then
parts[#parts+1]="building"end
if#parts==0 then parts[#parts+1]="the lobby"end
local where="?"if cl~=nil and type(cl.currLevelNum)=="number"then
where=OF.util.level_name(cl.currLevelNum,cl.currAreaIndex)end
return table.concat(parts,", "),where
end
function G.note_doing(label)if label==nil then return false end
J.doing=field(label,40)return true
end
function G.crumb_text()
local what,where=G.activity()return"run|"..tostring(J.began or a5()).."|"..tostring(a5()).."|"..field(where,40).."|"..field(what,60).."|"..field(J.doing or"",40)end
function G.parse_crumb(text)if type(text)~="string"or text==""or text=="clean"then return nil end
local bw="crash"if text:sub(1,5)=="lost|"then
bw="lost"text=text:sub(6)end
local kind,cm,at,where,what,cn=text:match("^(%a+)|(%d*)|(%d*)|([^|]*)|([^|]*)|([^|]*)$")if kind~="run"then return nil end
return{verdict=bw,began=tonumber(cm),at=tonumber(at),where=where,what=what,doing=cn}end
function G.crumb_sentence(aj,who)if aj==nil then return nil end
local cR=aj.verdict=="lost"and"lost the connection to the host"or"ended without a clean exit (a crash, or the game was closed by force)"
local bx=""if aj.began~=nil and aj.at~=nil and aj.at>=aj.began then
bx=string.format(" %.0f min into the session,",math.floor((aj.at-aj.began)/60))end
local bp=aj.what or"?"if aj.doing~=nil and aj.doing~=""then bp=bp.." - "..aj.doing end
return string.format("%s %s:%s during %s in %s",who,cR,bx,bp,aj.where or"?")end
local function aM(force)
local text=G.crumb_text()
local ca=text:gsub("^run|%d*|%d*|","")if ca==J.said then return false end
local now=aD()if not force and J.wroteAt~=nil and now-J.wroteAt<G.CRUMB_EVERY then
return false
end
J.said,J.wroteAt=ca,now
if OF.util.asks(OF.util,"store_soon")then OF.util.store_soon(G.CRUMB_KEY,text)end
return true
end
G.write_crumb=aM
function G.crumb_frame()J.frames=J.frames+1
if not J.read then
J.read=true
local was=OF.store.load~=nil and OF.store.load(G.CRUMB_KEY)or nil
J.last=G.parse_crumb(was)J.began=a5()end
local cS=gNetworkPlayers[0]
local level=cS~=nil and cS.currLevelNum or nil
local force=J.level==nil or level~=J.level
J.level=level
aM(force)if J.last~=nil and not J.told and J.frames>9 then
J.told=true
J.toldLine=G.crumb_sentence(J.last,"Your last game")end
if J.last~=nil and not J.sent and not OF.util.is_host()and J.frames%3==0 and J.sendTries<120 then
J.sendTries=J.sendTries+1
if OF.util.asks(OF.pass,"settled")and OF.pass.settled()then
local l=J.last
local cT=(l.at~=nil and l.at>0)and math.max(0,a5()-l.at)or-1
local cB=(l.began~=nil and l.at~=nil)and math.max(0,l.at-l.began)or-1
J.sent=OF.util.send_to_host({ofp=G.PACKET_LASTRUN,v=l.verdict,w=field(l.where,40),a=field(l.what,60),d=field(l.doing,40),s=cB,g=cT})==true
end
end
end
function G.crumb_exit()
local a6="clean"if not OF.util.is_host()then
local host=OF.util.local_from_global(0)
local cU=(host~=nil and host>0)and gNetworkPlayers[host]or nil
local bT=cU~=nil and tonumber(cU.lastReceived)or nil
local now=aD()if bT~=nil and bT>0 and now>0 and now-bT>=G.HOST_LOST then
a6="lost|"..G.crumb_text()end
end
if OF.util.asks(OF.util,"store")then OF.util.store(G.CRUMB_KEY,a6)end
return a6
end
local ak={}
function G.seat_watch(bJ)return ak[bJ]end
function G.seat_joined(bK)ak[bK]={joinedAt=aD(),worst=0,gaps=0,inGap=false,peak=0}end
function G.net_frame()if not OF.util.is_host()then return end
for i=1,MAX_PLAYERS-1 do
local bz=G.silent_for(i)if bz==nil then
ak[i]=nil
else
local s=ak[i]if s==nil then
G.seat_joined(i)s=ak[i]end
if bz>s.worst then s.worst=bz end
if bz>s.peak then s.peak=bz end
if bz>=G.GAP_NOTED then
if not s.inGap then
s.inGap=true
s.gaps=s.gaps+1
end
elseif s.inGap then
s.inGap=false
end
end
end
end
local ag=nil
local function aE()if ag~=nil then return ag end
ag={}
local text=OF.store.load~=nil and OF.store.load(G.DROPLOG_KEY)or nil
if type(text)=="string"then
for row in text:gmatch("[^;]+")do
local t,name,here,where,what,cV,near,b2=row:match("^(%d*)|([^|]*)|(%d*)|([^|]*)|([^|]*)|(%d*)|(%d*)|([^|]*)$")if name~=nil then
ag[#ag+1]={at=tonumber(t)or 0,name=name,here=tonumber(here)or 0,where=where,what=what,gap=tonumber(cV)or 0,near=near=="1",lastrun=b2}end
end
end
return ag
end
local function bq()
local rows={}for i,e in ipairs(ag or{})do
if i>G.DROPLOG_KEEP then break end
rows[#rows+1]=string.format("%.0f|%s|%.0f|%s|%s|%.0f|%.0f|%s",e.at or 0,field(e.name,16),math.floor(e.here or 0),field(e.where,24),field(e.what,24),math.floor(e.gap or 0),e.near and 1 or 0,field(e.lastrun or"",24))end
local bQ=OF.util.pack_rows(rows,";",OF.util.STORE_MAX)if OF.util.asks(OF.util,"store_soon")then OF.util.store_soon(G.DROPLOG_KEY,bQ)end
return bQ
end
function G.drop_log()return aE()end
function G.note_drop(ai)if not OF.util.is_host()then return nil end
local cC=gNetworkPlayers[ai]if cC==nil then return nil end
local s=ak[ai]
local now=aD()
local near=false
for i=1,MAX_PLAYERS-1 do
local other=ak[i]if i~=ai and other~=nil and gNetworkPlayers[i]~=nil
and gNetworkPlayers[i].connected and now-other.joinedAt<G.JOIN_NEAR then
near=true
end
end
local what,where=G.activity()
local cb=G.silent_for(ai)if cb==nil then
local bL=tonumber(cC.lastReceived)cb=(bL~=nil and bL>0 and now>bL)and(now-bL)or 0
end
local entry={at=a5(),name=OF.util.plain(cC.name or"?"),here=s~=nil and(now-s.joinedAt)or 0,where=where,what=what,gap=math.max(cb,s~=nil and s.peak or 0),near=near,lastrun=""}
local cc=aE()table.insert(cc,1,entry)while#cc>G.DROPLOG_KEEP do table.remove(cc)end
bq()ak[ai]=nil
return entry
end
function G.hear_lastrun(am,data)if not OF.util.is_host()or am==nil or data==nil then return false end
local cW=gNetworkPlayers[am]if cW==nil then return false end
local s=ak[am]if s==nil then
G.seat_joined(am)s=ak[am]end
if s.lastrun then return false end
s.lastrun=true
local bA=data.v=="lost"and"lost"or"crash"
local bM={verdict=bA,where=field(data.w,40),what=field(data.a,60),doing=field(data.d,40)}
local seconds=tonumber(data.s)if seconds~=nil and seconds>=0 then bM.began,bM.at=0,seconds end
local name=OF.util.plain(cW.name or"?")
local line=G.crumb_sentence(bM,name.."'s last game")
local bZ=tonumber(data.g)if bZ~=nil and bZ>=0 and bZ<86400 then
line=line..string.format(" (%.0f min ago)",math.floor(bZ/60))end
G.lastrunLine=line
if OF.util.asks(OF.actionlog,"auto")then OF.actionlog.auto(line)end
for _,e in ipairs(aE())do
if e.name==name and(e.lastrun==nil or e.lastrun=="")then
e.lastrun=(bA=="lost"and"lost link"or"crashed")..", "..field(bM.what,14)bq()break
end
end
return true
end
function G.hear_packet(data)if not OF.util.is_host()then return false end
local owner=OF.util.asks(OF.pass,"owner")and OF.pass.owner(data.pk)or nil
local cD=owner~=nil and OF.util.local_from_global(owner)or nil
if cD==nil or cD<=0 then return false end
return G.hear_lastrun(cD,data)end
local function n(v)if type(v)=="number"then return tostring(math.floor(v))end
return"-"end
function G.sync_lines()
local out={}
local function add(label,value)out[#out+1]={label=label,value=value}end
local sa=type(OF.syncaudit)=="table"and OF.syncaudit or nil
if sa~=nil and type(sa.diag_line)=="function"then
local ok,text=pcall(sa.diag_line)add("sync audit",ok and type(text)=="string"and text or"-")else
sa=sa or{}
local cd=type(sa.lastRepaired)=="table"and table.concat(sa.lastRepaired," ",1,math.min(#sa.lastRepaired,5))or""add("sync audit",string.format("probes %s/%s   mismatches %s   repaired %s%s   re-asserts %s   fence %s, timeouts %s",n(sa.probesSent),n(sa.probesAnswered),n(sa.mismatches),n(sa.repaired),cd~=""and(" ("..cd..")")or"",n(sa.reasserts),type(sa.fenceSeconds)=="number"and string.format("%.1fs",sa.fenceSeconds)or"-",n(sa.fenceTimeouts)))end
local aZ=type(OF.objsync)=="table"and OF.objsync or{}
local sites=OF.util.asks(OF.util,"census_sites")and OF.util.census_sites(2)or{}
local runtime=aZ.runtimeObjects
add("synced objects",string.format("deleted %s   by a non-authority %s%s   early ids %s   runtime here %s%s",n(aZ.syncedDeletes),n(aZ.foreignDeletes),#sites>0 and(" ("..table.concat(sites,", ")..")")or"",n(aZ.earlyIds),n(runtime),(type(runtime)=="number"and runtime>64)and"  <- each entry costs twice that"or""))
local ba="-"if OF.util.asks(OF.slots,"objsync_line")then
local ok,text=pcall(OF.slots.objsync_line)if ok and type(text)=="string"then ba=text end
end
add("object deletes",ba)add("area entries",string.format("stalled %s   entered again %s",n(G.areaStalls),n(G.areaRetries)))add("broadcasts sent directed",n(OF.util.sendAllDirected))return out
end
function G.net_lines()
local lines={}
local function add(label,value)lines[#lines+1]={label=label,value=value}end
if J.toldLine~=nil then add("last game",J.toldLine)end
if not OF.util.is_host()then
local a_,bN=0,0
for i=1,MAX_PLAYERS-1 do
local co=gNetworkPlayers[i]
local b_=G.peer_link(i)if co~=nil and b_~=nil then
if co.globalIndex~=0 then a_=a_+1 end
if b_>=G.QUIET_SECONDS then bN=bN+1 end
add(field(OF.util.plain(co.name or"?"),16),string.format("%s   silent %.1fs%s",co.globalIndex==0 and"the host"or"direct link",b_,b_>=G.QUIET_SECONDS and"   <- quiet; the game drops a pair at 30s"or""))end
end
add("my links",a_==0
and"to the host only (direct connection, or nobody else has spoken yet)"or string.format("%.0f direct (CoopNet), %.0f quiet",a_,bN))else
local now=aD()
local any=false
for i=1,MAX_PLAYERS-1 do
local cp=gNetworkPlayers[i]if cp~=nil and cp.connected then
any=true
local s=ak[i]add(field(OF.util.plain(cp.name or"?"),16),string.format("ping %dms   silent %.1fs   worst %.1fs   gaps over %ds: %d   here %dm",math.floor(tonumber(cp.ping)or 0),G.silent_for(i)or 0,s~=nil and s.worst or 0,G.GAP_NOTED,s~=nil and s.gaps or 0,s~=nil and math.floor((now-s.joinedAt)/60)or 0))end
end
if not any then add("players","nobody else is here")end
end
local rate=(OF.wireWatch and OF.wire_rate~=nil)and OF.wire_rate()or nil
if rate~=nil and rate.bytesPerSecond~=nil then
add("this mod's upload",string.format("%.0f B/s   (%.0f bytes since the watch began)",rate.bytesPerSecond,rate.bytes or 0))else
add("this mod's upload","/ofdiag watch measures it")end
for _,line in ipairs(G.sync_lines())do lines[#lines+1]=line end
local ce=OF.util.is_host()and aE()or{}add("drops, newest first",#ce==0 and"none on file"or(#ce.." on file"))for i,e in ipairs(ce)do
if i>10 then break end
add(field(e.name,16),string.format("%s%.0fm in, %s, %s; silent %.0fs%s%s",e.at>0 and string.format("%.0fm ago, ",math.max(0,math.floor((a5()-e.at)/60)))or"",math.floor((e.here or 0)/60),e.where or"?",e.what or"?",math.floor(e.gap or 0),e.near and"; somebody was joining"or"",(e.lastrun~=nil and e.lastrun~="")and("; their game: "..e.lastrun)or""))end
return lines
end
function G.forget_crumbs()J.said,J.wroteAt,J.doing=nil,nil,nil
J.began,J.level,J.read,J.last=nil,nil,false,nil
J.told,J.sent,J.sendTries,J.frames=false,false,0,0
J.toldLine,G.lastrunLine=nil,nil
ag=nil
for k in pairs(ak)do ak[k]=nil end
end
hook_event(HOOK_ON_EXIT,function()if not G.crumbsOff then G.crumb_exit()end end)G.PACKET_LOOK_ASK="lookask"G.PACKET_LOOK_SAY="looksay"G.LOOK_EVERY=150
G.LOOK={
function()return OF.util.asks(OF.venues,"look_line")and OF.venues.look_line()or nil end,
function()return rawget(OF,"gm_flood_look_line")~=nil and OF.gm_flood_look_line()or nil end,
function()return rawget(OF,"gm_hideseek_look_line")~=nil and OF.gm_hideseek_look_line()or nil end,
function()return OF.util.asks(OF.gm_downhill,"look_line")and OF.gm_downhill.look_line()or nil end,}
local bO={}
local aF=0
function G.look_mine()
local out={}for _,cX in ipairs(G.LOOK)do
local ok,line=pcall(cX)if ok and type(line)=="string"and line~=""then out[#out+1]=line:sub(1,250)end
end
return out
end
function G.look_heard()return bO
end
function G.look_frame()if not OF.diagLook or not OF.util.is_host()then return false end
aF=aF-1
if aF>0 then return false end
aF=G.LOOK_EVERY
for _,token in ipairs({"FREE","MODE","RUN"})do
OF.groups.send(token,{ofp=G.PACKET_LOOK_ASK})end
return true
end
function G.hear_look(data)if data.ofp==G.PACKET_LOOK_ASK then
if not OF.util.from_host(data)then return false end
local mine=G.look_mine()return OF.util.send_to_host({ofp=G.PACKET_LOOK_SAY,a=mine[1],b=mine[2],c=mine[3],d=mine[4],n=#mine})==true
end
if data.ofp~=G.PACKET_LOOK_SAY or not OF.util.is_host()then return false end
local owner=OF.util.asks(OF.pass,"owner")and OF.pass.owner(data.pk)or nil
local cE=owner~=nil and OF.util.local_from_global(owner)or nil
local cY=(cE~=nil and cE>0)and gNetworkPlayers[cE]or nil
if cY==nil then return false end
local lines={}for _,k in ipairs({"a","b","c","d"})do
if type(data[k])=="string"then lines[#lines+1]=data[k]end
end
bO[field(OF.util.plain(cY.name or"?"),16)]={at=aD(),lines=lines}return true
end
function G.look_lines()
local lines={}
local function add(label,value)lines[#lines+1]={label=label,value=value}end
local mine=G.look_mine()
local me=field(OF.util.plain(gNetworkPlayers[0]~=nil and gNetworkPlayers[0].name or"me"),16)if#mine==0 then add(me,"no venue, no flood, no hunt, no shred to report")end
for i,line in ipairs(mine)do add(i==1 and me or"",line)end
if not OF.util.is_host()then
add("the others","only the host hears every machine")return lines
end
local now=aD()for name,bU in pairs(bO)do
if#bU.lines==0 then add(name,"nothing to report")end
for i,line in ipairs(bU.lines)do
add(i==1 and name or"",(i==1 and string.format("(%.0fs ago) ",math.floor(now-bU.at))or"")..line)end
end
return lines
end
end
local a0=false
function G.ready()if a0 then return end
if not OF.util.asks(OF.net,"register_action")then return end
a0=true
OF.net.register_action("awayback","speedrun",function(bR,who)if not OF.util.is_host()then return false,"Only the host."end
local target=OF.util.local_from_global(tonumber(who))
local may,cf=OF.util.may_act_on(bR,target)if not may then return false,cf end
return aG(target)end)end
hook_event(HOOK_UPDATE,function()G.ready()end)
