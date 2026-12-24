OF=OF or{}
OF.net=OF.net or{}
local G=OF.net
G.PACKET_WARP="warp"G.PACKET_TP="tp"G.PACKET_POS="pos"G.PACKET_ANNOUNCE="say"G.PACKET_MOON="moon"G.PACKET_CREDITS="credits"G.PACKET_TITLE="title"G.PACKET_THINGS="things"G.pendingTarget=nil
G.pendingPos=nil
G.pendingWarp=nil
G.pendingTimer=0
G.pendingWarped=false
G.lastSnapshot=nil
local function N()return network_global_index_from_local(0)end
local function bk(data)data.from=N()return OF.util.tell_all(data)end
local function R(c_,data)return OF.util.send_to_player(c_,data)end
function G.in_a_round(c0)
local groups=OF.groups
if groups==nil or groups.of==nil then return false end
return groups.of(c0 or 0)~=groups.FREE
end
G.IN_A_ROUND="They are in a round or a run - it owns where they stand."
local function ab(data)if OF.util.is_host()then return false,"You are the host."end
if OF.util.asks(OF.pass,"post")then return OF.pass.post(data)end
if not OF.util.send_to_host(data)then
return false,"There is no host to ask."end
return true,"Asked the host."end
function G.warp_local(level,area,de,bl,refusal)if OF.util.asks(OF.romhack,"travel_asked")then OF.romhack.travel_asked(level)end
if OF.util.asks(OF.idle,"note_doing")then
OF.idle.note_doing("warping to "..OF.util.level_name(level,area))end
if OF.util.asks(OF.groups,"takes_warp")and OF.groups.mine()~=OF.groups.FREE then
if OF.util.asks(OF.gamemodes,"hold_here")and OF.gamemodes.holding()~=nil then
OF.gamemodes.hold_here(OF.groups.vanilla_of(level),area,de,bl)end
local eb=OF.groups.takes_warp(level,area,de)if eb~=nil then
if eb then return true end
OF.util.report(false,(refusal~=nil and refusal~="")and refusal
or"There is no way into that part of the level.")return false
end
end
if OF.util.asks(OF.venues,"select_before_warp")and OF.venues.select_before_warp(level,area,de,bl,refusal)then
return true
end
if OF.util.asks(OF.gamemodes,"restate_hold")then
OF.gamemodes.restate_hold(level,area,de,bl)end
local b3=G.pendingWarp
if OF.util.asks(OF.warp,"land_warp_seen")then OF.warp.land_warp_seen(level,nil,area)end
if OF.groups.engine_warp(level,area,de)then
if b3~=nil and G.pendingWarp==b3
and b3.level~=level then
G.pendingWarp=nil
end
return true
end
if OF.util.asks(OF.warp,"forget_refusal")then OF.warp.forget_refusal()end
if refusal~=nil and refusal~=""then
OF.util.report(false,refusal)return false
end
OF.util.report(false,"There is no way into that part of the level.")return false
end
G.PORTAL_REFUSAL="That doorway leads nowhere right now."
function G.portal_act(df)df=math.floor(tonumber(df)or 0)if df<0 then return 0 end
if df>6 then return 6 end
return df
end
function G.warp_portal(level,area,e7)if type(level)~="number"then
OF.util.report(false,G.PORTAL_REFUSAL)return false
end
local venues=OF.venues
local before=venues~=nil and venues.selectPassing==true
if venues~=nil then venues.selectPassing=true end
local ok,result=pcall(G.warp_local,level,area or 1,G.portal_act(e7),nil,G.PORTAL_REFUSAL)if venues~=nil then venues.selectPassing=before end
if not ok then
OF.util.report(false,G.PORTAL_REFUSAL)return false
end
return result==true
end
local function ah()
local snapshot={}for _,entry in ipairs(OF.util.connected_players())do
local eO=entry.np
table.insert(snapshot,{globalIndex=network_global_index_from_local(entry.localIndex),level=eO.currLevelNum,area=eO.currAreaIndex,act=eO.currActNum,})end
G.lastSnapshot=snapshot
if OF.util.is_host()then
OF.util.publish("ofUndoWarp",#snapshot>0)end
end
function G.can_undo()if OF.util.is_host()then
return G.lastSnapshot~=nil and#G.lastSnapshot>0
end
return gGlobalSyncTable.ofUndoWarp==true
end
function G.warp_everyone(level,area,cr,refusal,aC)if not OF.perms.can("warp_lobby")then
return false,"Your rank cannot do that.","warp_lobby"end
if not OF.util.is_host()then
return ab({ofp=G.PACKET_WARP_ASK,lvl=level,area=area,act=cr,rd=(aC==true)and 1 or nil,})end
ah()if aC~=true and OF.util.asks(OF.arena,"left_by_warp")and not(OF.groups.busy())then
OF.arena.left_by_warp(level,area)end
local dg=aC~=true
and OF.groups.busy()if dg then
for _,entry in ipairs(OF.util.connected_players())do
local eP=entry.localIndex
if eP~=0 and not G.in_a_round(eP)then
R(eP,{ofp=G.PACKET_WARP,lvl=level,area=area,act=cr,lw=1,from=N()})end
end
if G.in_a_round(0)then return true end
G.warp_local(level,area,cr,nil,refusal)return true
end
if aC==true then
local cV=OF.speedrun~=nil and OF.speedrun.KIND_RUN or nil
G.send_the_field(level,area,cr,nil,cV)if OF.util.asks(OF.gamemodes,"room_moving")then
OF.gamemodes.room_moving()end
if G.leaves_behind(0,cV)==nil
and not(OF.util.asks(OF.groups,"expect_entry")and OF.groups.expect_entry(level,area,cr,"field",OF.groups.RUN))then
G.warp_local(level,area,cr,nil,refusal)end
return true
end
bk({ofp=G.PACKET_WARP,lvl=level,area=area,act=cr})if OF.util.asks(OF.gamemodes,"room_moving")then
OF.gamemodes.room_moving()end
G.warp_local(level,area,cr,nil,refusal)return true
end
function G.entrance_into_here(level,area)if level==LEVEL_CASTLE_GROUNDS then return true end
local id=0x0A
if level==LEVEL_CASTLE then
id=(area==3)and 0x00 or 0x01
elseif level==LEVEL_CASTLE_COURTYARD then
id=0x01
end
local ec=OF.util.optional("area_get_warp_node",false,id)if ec==false then return true end
return ec~=nil
end
function G.reload_level()
local me=gNetworkPlayers[0]if me==nil then return false,"Nothing is loaded to reload."end
local level=me.currLevelNum
local area=me.currAreaIndex
local e8=me.currActNum
local bD=false
if area~=1 and not G.entrance_into_here(level,area)then
area=1
bD=true
end
local ok,why,d4=G.warp_everyone(level,area,e8,"This map has no entrance, so it cannot be loaded again.")if ok and bD and OF.util.asks(OF.notify,"show")then
OF.notify.show("No entrance here, so the map reloads from its start.","info",6)end
return ok,why,d4
end
function G.reload_here()
local me=gNetworkPlayers[0]if me==nil then return false,"Nothing is loaded to reload."end
local level=me.currLevelNum
local area=me.currAreaIndex
local e9=me.currActNum
local bE=false
if area~=1 and not G.entrance_into_here(level,area)then
area=1
bE=true
end
local ok=G.warp_local(level,area,e9,nil,"This map has no entrance, so it cannot be loaded again.")if ok and bE and OF.util.asks(OF.notify,"show")then
OF.notify.show("No entrance here, so the map reloads from its start.","info",6)end
return ok==true
end
G.fieldMoved={}
function G.undo_warp(dh)if not OF.perms.can("warp_lobby")then
return false,"Your rank cannot do that.","warp_lobby"end
if not OF.util.is_host()then
return ab({ofp=G.PACKET_WARP_ASK,u=true})end
if G.lastSnapshot==nil or#G.lastSnapshot==0 then
return false,"There is no warp to take back."end
local snapshot=G.lastSnapshot
ah()for _,entry in ipairs(snapshot)do
local fa=OF.util.local_from_global(entry.globalIndex)
local moved=not dh or G.fieldMoved[entry.globalIndex]==true
if moved and(fa==nil or not(OF.groups.plays(fa)))then
G.warp_player(entry.globalIndex,entry.level,entry.area,entry.act)end
end
return true
end
G.PACKET_WARP_ASK="wrpask"G.PACKET_MOVE_ASK="moveask"G.MOVE_WARP="w"G.MOVE_MOON="m"G.MOVE_ONTO="t"G.MOVE_SPOT="p"G.MOVE_CREDITS="c"G.MOVE_TITLE="i"G.MOVE_THINGS="e"
local function aB()
local all={}for _,entry in ipairs(OF.util.connected_players())do
table.insert(all,network_global_index_from_local(entry.localIndex))end
return all
end
local function bF(point)return{lvl=point.level,area=point.area,act=point.act,x=point.x,y=point.y,z=point.z,angle=point.angle,}end
local function dI(c1,target)if c1==nil or target==nil then return false end
if target==c1 then return true end
if OF.groups.plays(target)then
return false,"They are in a round - it owns where they stand."end
local may,ed=OF.util.may_touch(c1,target)if not may then return false,ed end
return true
end
function G.report_move(ok,why,done)if not OF.util.report(ok,why)then return false end
if OF.util.is_host()then
if done~=nil then
local ee=OF.util.asks(OF.notify,"credit_named")and OF.notify.credit_named(0,done)if not ee and OF.util.asks(OF.notify,"show")then
OF.notify.show("@","info",4,done)end
end
else
local b4=why
if type(b4)~="string"or b4==""then b4="Asked the host."end
if b4=="Asked the host."then b4=done end
if b4~=nil and OF.util.asks(OF.notify,"show")then
OF.notify.show("@","quiet",3,OF.lang.t(b4))end
end
return true
end
local function J(ef,cw,eB)
local data=eB or{}data.ofp=G.PACKET_MOVE_ASK
data.a=ef
data.who=table.concat(cw,",")if OF.util.asks(OF.pass,"post")then return OF.pass.post(data)end
if not OF.util.send_to_host(data)then
return false,"There is no host to ask."end
return true,"Asked the host."end
function G.leaves_behind(eQ,kind)if OF.util.asks(OF.speedrun,"is_excluded")and OF.speedrun.is_excluded(eQ,kind)then
return"sitting"end
if OF.util.asks(OF.idle,"left_out")and OF.idle.left_out(eQ)then
return"away"end
if not OF.util.can_play(eQ,kind)then return"cannot"end
return nil
end
function G.send_the_field(level,area,fc,di,kind)
local cA=0
for _,entry in ipairs(OF.util.connected_players())do
local li=entry.localIndex
if li~=0 and li~=di then
local why=G.leaves_behind(li,kind)if why=="sitting"then
if(kind==nil or kind~=(OF.speedrun and OF.speedrun.KIND_RUN))and not OF.util.asks(OF.groups,"log_start")then
OF.notify.send_to(network_global_index_from_local(li),"The round has gone on without you - you are sitting out","info",5)end
elseif why=="away"then
cA=cA+1
elseif why=="cannot"then
else
R(li,{ofp=G.PACKET_WARP,lvl=level,area=area,act=fc,rf=1,rk=(kind~=nil and kind==(OF.speedrun and OF.speedrun.KIND_RUN))and 1 or nil})G.fieldMoved[entry.np.globalIndex]=true
end
end
end
return cA
end
function G.warp_the_round(level,area,dj,cs)if not OF.perms.can("warp_lobby")then
return false,"Your rank cannot do that.","warp_lobby"end
if not OF.util.is_host()then
return ab({ofp=G.PACKET_WARP_ASK,lvl=level,area=area,act=dj,rd=1,})end
ah()G.roundField={level=level,area=area or 1,act=dj or 1}G.fieldMoved={}
local cB=OF.speedrun~=nil and OF.speedrun.KIND_MODE or nil
local dl=G.send_the_field(level,area,dj,cs,cB)if dl>0 and OF.util.asks(OF.notify,"show")then
OF.notify.show("@ away from the keyboard - the round starts without them.","info",6,tostring(dl))end
if OF.util.asks(OF.gamemodes,"room_moving")then
OF.gamemodes.room_moving()end
if G.leaves_behind(0,cB)==nil and cs~=0 then
G.fieldMoved[0]=true
if not(OF.util.asks(OF.groups,"expect_entry")and OF.groups.expect_entry(level,area,dj,"field",OF.groups.MODE))then
G.warp_to(level,area,dj)end
end
return true
end
G.roundField=nil
G.fieldSentAt={}
function G.field_to_joiner(eR)if not OF.util.is_host()then return false end
local f,modes=G.roundField,OF.gamemodes
if f==nil or modes==nil or not OF.util.asks(modes,"state")or modes.state()~=modes.COUNTDOWN then
return false
end
local eg=gNetworkPlayers[eR or-1]if eg==nil or not eg.connected then return false end
local now=get_global_timer~=nil and get_global_timer()or 0
local dJ=G.fieldSentAt[eg.globalIndex]if dJ~=nil and now>=dJ and now-dJ<30 then return false end
G.fieldSentAt[eg.globalIndex]=now
G.fieldMoved[eg.globalIndex]=true
if eR==0 then
if not(OF.util.asks(OF.groups,"expect_entry")and OF.groups.expect_entry(f.level,f.area,f.act,"field",OF.groups.MODE))then
G.warp_to(f.level,f.area,f.act)end
return true
end
R(eR,{ofp=G.PACKET_WARP,lvl=f.level,area=f.area,act=f.act,rf=1})return true
end
function G.warp_player(a_,level,area,dm,bR)if not OF.perms.can("teleport_other")then
return false,"Your rank cannot do that.","teleport_other"end
if a_==N()then
if bR==true and OF.util.asks(OF.groups,"expect_entry")and OF.groups.expect_entry(level,area,dm,"late",OF.groups.MODE)then
return true
end
G.warp_local(level,area,dm)return true
end
if not OF.util.is_host()then
return J(G.MOVE_WARP,{a_},{lvl=level,area=area,act=dm})end
local eh=OF.util.local_from_global(a_)if eh==nil then return false,"That player has left."end
if bR==true then
local kind=OF.speedrun~=nil and OF.speedrun.KIND_MODE or nil
if G.leaves_behind(eh,kind)~=nil then
return false,"That player is not taking part."end
R(eh,{ofp=G.PACKET_WARP,lvl=level,area=area,act=dm,rl=1})return true
end
if G.in_a_round(eh)then return false,G.IN_A_ROUND end
R(eh,{ofp=G.PACKET_WARP,lvl=level,area=area,act=dm,lw=1})return true
end
G.LEAD_KEY="ofRoundLead"G.LEAD_EVERY=30
local bn=0
function G.round_lead()
local g=gGlobalSyncTable[G.LEAD_KEY]if type(g)~="number"then return nil end
return OF.util.local_from_global(g)end
function G.is_round_lead(c2)
local ei=G.round_lead()return ei~=nil and ei==(c2 or 0)end
function G.may_lead(ej)if type(ej)~="number"or ej<0 or ej>=MAX_PLAYERS then return false end
local fd=gNetworkPlayers[ej]if fd==nil or not fd.connected then return false end
return G.leaves_behind(ej)==nil
end
function G.pick_lead(bo,may)may=may or G.may_lead
if bo~=nil and may(bo)then return bo end
local best,bp=nil,nil
for i=0,MAX_PLAYERS-1 do
local eC=gNetworkPlayers[i]if eC~=nil and eC.connected and may(i)then
if bp==nil or eC.globalIndex<bp then
best,bp=i,eC.globalIndex
end
end
end
return best
end
local function aw()if OF.util.asks(OF.util,"on_forget_seat")then
OF.util.on_forget_seat("net round lead",function(fu)if not OF.util.is_host()then return end
local fe=gNetworkPlayers[fu]if fe~=nil and gGlobalSyncTable[G.LEAD_KEY]==fe.globalIndex then
OF.util.publish(G.LEAD_KEY,nil)end
end)end
end
function G.set_round_lead(eD)if not OF.util.is_host()then return false end
aw()
local g=nil
if eD~=nil and gNetworkPlayers[eD]~=nil and gNetworkPlayers[eD].connected then
g=gNetworkPlayers[eD].globalIndex
end
if gGlobalSyncTable[G.LEAD_KEY]~=g then OF.util.publish(G.LEAD_KEY,g)end
return true
end
function G.lead_settle()if not OF.util.is_host()then return false end
if gGlobalSyncTable[G.LEAD_KEY]==nil then return false end
if OF.groups.busy()then
return false
end
OF.util.publish(G.LEAD_KEY,nil)return true
end
local function aP()
local modes=OF.gamemodes
return modes~=nil and type(modes.state)=="function"and modes.state()~=modes.OFF
end
G.a_round_on=aP
local function aQ(ff)if not(OF.groups.plays(ff)==true)then
return false
end
if aP()then
return OF.groups.of(ff)==OF.groups.MODE
end
return true
end
G.lead_dealt=aQ
local function aW()return OF.groups.busy()==true
end
function G.lead_update()if not OF.util.is_host()then return nil end
aw()bn=bn+1
if bn<G.LEAD_EVERY then return G.round_lead()end
bn=0
if not aW()then
if gGlobalSyncTable[G.LEAD_KEY]~=nil then OF.util.publish(G.LEAD_KEY,nil)end
return nil
end
local cn=G.round_lead()
local bM=not aP()
local ax=bM and OF.util.asks(OF.speedrun,"starter_local")and OF.speedrun.starter_local()or nil
if ax~=nil and not aQ(ax)then ax=nil end
if cn~=nil and aQ(cn)and(ax==nil or ax==cn)then
return cn
end
local new=G.pick_lead(ax,aQ)if new==cn then return cn end
G.set_round_lead(new)if new~=nil and OF.util.asks(OF.groups,"toast")then
OF.groups.toast(bM and"RUN"or"VOTE",bM and"@ now leads the race's warps"or"@ leads the round now","info",5,OF.util.name_safe(gNetworkPlayers[new].name or""))elseif new~=nil and OF.util.asks(OF.notify,"send_all")then
OF.notify.send_all(bM and"@ now leads the race's warps"or"@ leads the round now","info",5,
OF.util.name_safe(gNetworkPlayers[new].name or""))end
return new
end
function G.lead_moves_round(cy,level,area,eK)if not OF.util.is_host()then return false,"You are not the host."end
if not aW()then return false,"There is no round to move."end
if cy==nil or not G.is_round_lead(cy)then
return false,"Only the round's lead can move the round."end
if not aP()and OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()then
return G.warp_everyone(level,area,eK,nil,true)end
local eS=gNetworkPlayers[cy]
local skip=nil
if eS~=nil and eS.currLevelNum==level and(eS.currAreaIndex or 1)==area then
skip=cy
end
return G.warp_the_round(level,area,eK,skip)end
function G.move_round_here()if not G.is_round_lead(0)then
return false,"Only the round's lead can move the round."end
local np=gNetworkPlayers[0]if np==nil or np.currLevelNum==nil or np.currLevelNum==0 then
return false,"You are not standing anywhere yet."end
local level,area,eM=np.currLevelNum,np.currAreaIndex or 1,np.currActNum or 1
if OF.util.is_host()then return G.lead_moves_round(0,level,area,eM)end
return ab({ofp=G.PACKET_WARP_ASK,lvl=level,area=area,act=eM,rd=1})end
function G.teleport_to(bS)if OF.util.asks(OF.cabinet,"door")and not OF.cabinet.door("tp")then return false end
local ek=OF.util.local_from_global(bS)if ek~=nil and not OF.groups.may_watch(ek)then
OF.notify.show("A hide round is on - you cannot go to its players","warn",4)return false
end
if ek~=nil and ek~=0 and not OF.groups.same(ek,0)then
OF.notify.show(G.IN_A_ROUND,"warn",4)return false
end
G.pendingTarget=bS
G.pendingPos=nil
G.pendingWarp=nil
G.pendingTimer=0
G.pendingWarped=false
G.pendingRetries,G.pendingAt=0,nil
end
function G.teleport_to_position(point)if OF.util.asks(OF.cabinet,"door")and not OF.cabinet.door("pos")then return false end
G.pendingTarget=nil
G.pendingPos=point
G.pendingWarp=nil
G.pendingTimer=0
G.pendingWarped=false
end
function G.warp_to(level,area,el)if level==nil then return false end
G.pendingTarget=nil
G.pendingPos=nil
if OF.util.asks(OF.groups,"mine")and OF.groups.mine()~=OF.groups.FREE then
G.pendingWarp=nil
return G.warp_local(level,area or 1,el or 1)end
G.pendingWarp={level=level,area=area or 1,act=el or 1}G.pendingTimer=0
G.pendingWarped=false
return G.warp_local(level,area or 1,el or 1)end
function G.forget_pending_warp()G.pendingWarp=nil
end
G.REACH=32768
G.TOO_FAR="That is too far away."
function G.too_far(point)if type(point)~="table"then return false end
for _,key in ipairs({"x","y","z","ox","oy","oz"})do
local v=point[key]if v~=nil and not(type(v)=="number"and v==v and v>=-G.REACH and v<=G.REACH)then
return true
end
end
return false
end
function G.send_to_position(a0,point)if not OF.perms.can("teleport_other")then
return false,"Your rank cannot do that.","teleport_other"end
if G.too_far(point)then return false,G.TOO_FAR end
if a0==N()then
G.teleport_to_position(point)return true
end
if not OF.util.is_host()then
return J(G.MOVE_SPOT,{a0},bF(point))end
local eT=OF.util.local_from_global(a0)if eT==nil then return end
if G.in_a_round(eT)then return false,G.IN_A_ROUND end
R(eT,{ofp=G.PACKET_POS,lvl=point.level,area=point.area,act=point.act,x=point.x,y=point.y,z=point.z,angle=point.angle,})end
function G.group_move_locked(cx,target)
local dn=OF.perms.lock_says("x.tpall")if dn==nil then return nil end
local moving=0
for _,gi in ipairs(cx or{})do
if tonumber(gi)~=tonumber(target)then moving=moving+1 end
end
if moving>=2 then return dn end
return nil
end
function G.send_everyone_to_position(point)if not OF.perms.can("teleport_other")then
return false,"Your rank cannot do that.","teleport_other"end
local dp=G.group_move_locked(aB())if dp~=nil then return false,dp end
if G.too_far(point)then return false,G.TOO_FAR end
if not OF.util.is_host()then
return J(G.MOVE_SPOT,aB(),bF(point))end
ah()for _,entry in ipairs(OF.util.connected_players())do
local eU=entry.localIndex
if eU~=0 and not G.in_a_round(eU)then
R(eU,{ofp=G.PACKET_POS,from=N(),lvl=point.level,area=point.area,act=point.act,x=point.x,y=point.y,z=point.z,angle=point.angle,})end
end
if not G.in_a_round(0)then G.teleport_to_position(point)end
return true
end
local dq=320
local dr=40
local dt=300
function G.moon_local()if OF.util.asks(OF.cabinet,"door")and not OF.cabinet.door("moon")then return false end
local m=gMarioStates[0]if m==nil then return end
m.vel.y=dq
m.forwardVel=dr
m.invincTimer=dt
m.peakHeight=m.pos.y
set_mario_action(m,ACT_THROWN_BACKWARD,1)
OF.util.limp_until_landed()
OF.notify.show("To the moon","info",4)end
function G.moon_player(a1)if not OF.perms.can("teleport_other")then
return false,"Your rank cannot do that.","teleport_other"end
if a1==N()then
G.moon_local()return true
end
if not OF.util.is_host()then
return J(G.MOVE_MOON,{a1})end
local eV=OF.util.local_from_global(a1)if eV==nil then return false,"That player has left."end
if G.in_a_round(eV)then return false,G.IN_A_ROUND end
R(eV,{ofp=G.PACKET_MOON})return true
end
function G.moon_many(aK)if not OF.util.is_host()then
return J(G.MOVE_MOON,aK)and#aK or 0
end
local dK=0
for _,cI in ipairs(aK or{})do
if G.moon_player(cI)then dK=dK+1 end
end
return dK
end
G.CREDITS_OP=WARP_OP_CREDITS_START or 0x17
G.YOU_IN_A_ROUND="You are in a round or a run - it owns where you stand."
function G.credits_local()if OF.util.asks(OF.cabinet,"door")and not OF.cabinet.door("credits")then return false end
local m=gMarioStates[0]if m==nil then return false,"Nobody to send."end
if G.in_a_round(0)then return false,G.YOU_IN_A_ROUND end
if OF.groups.trigger_warp(m,G.CREDITS_OP)==0 then
return false,"A warp is already under way."end
return true
end
function G.credits_player(a2)if not OF.perms.can("teleport_other")then
return false,"Your rank cannot do that.","teleport_other"end
if a2==N()then return G.credits_local()end
if not OF.util.is_host()then
return J(G.MOVE_CREDITS,{a2})end
local eW=OF.util.local_from_global(a2)if eW==nil then return false,"That player has left."end
if G.in_a_round(eW)then return false,G.IN_A_ROUND end
R(eW,{ofp=G.PACKET_CREDITS})return true
end
function G.credits_many(bA)if not OF.util.is_host()then
local mine,b9=false,{}for _,bT in ipairs(bA or{})do
if bT==N()then mine=true
else table.insert(b9,bT)end
end
local c3=0
if#b9>0 and J(G.MOVE_CREDITS,b9)then
c3=#b9
end
if mine and G.credits_local()then c3=c3+1 end
return c3
end
local dL=0
for _,cJ in ipairs(bA or{})do
if G.credits_player(cJ)then dL=dL+1 end
end
return dL
end
function G.title_local()if OF.util.asks(OF.cabinet,"door")and not OF.cabinet.door("title")then return false end
if G.in_a_round(0)then return false,G.YOU_IN_A_ROUND end
warp_special(SPECIAL_WARP_TITLE)return true
end
function G.title_player(a3)if not OF.perms.can("teleport_other")then
return false,"Your rank cannot do that.","teleport_other"end
if a3==N()then return G.title_local()end
if not OF.util.is_host()then
return J(G.MOVE_TITLE,{a3})end
local eX=OF.util.local_from_global(a3)if eX==nil then return false,"That player has left."end
if G.in_a_round(eX)then return false,G.IN_A_ROUND end
R(eX,{ofp=G.PACKET_TITLE})return true
end
function G.title_many(bB)if not OF.util.is_host()then
local mine,ca=false,{}for _,bU in ipairs(bB or{})do
if bU==N()then mine=true
else table.insert(ca,bU)end
end
local c4=0
if#ca>0 and J(G.MOVE_TITLE,ca)then
c4=#ca
end
if mine and G.title_local()then c4=c4+1 end
return c4
end
local dM=0
for _,cK in ipairs(bB or{})do
if G.title_player(cK)then dM=dM+1 end
end
return dM
end
function G.summon_player(a4,aL)if not OF.perms.can("teleport_other")then
return false,"Your rank cannot do that.","teleport_other"end
if a4==N()then
G.teleport_to(aL)return true
end
if not OF.util.is_host()then
return J(G.MOVE_ONTO,{a4},{tg=aL})end
local eY=OF.util.local_from_global(a4)if eY==nil then return false,"That player has left."end
if G.in_a_round(eY)then return false,G.IN_A_ROUND end
R(eY,{ofp=G.PACKET_TP,tg=aL})return true
end
function G.summon_many(am,ao)
local du=G.group_move_locked(am,ao)if du~=nil then return 0,du end
if not OF.util.is_host()then
return J(G.MOVE_ONTO,am,{tg=ao})and#am or 0
end
local moved,refusal=0,nil
for _,bV in ipairs(am)do
if bV~=ao then
local ok,why=G.summon_player(bV,ao)if ok then moved=moved+1 elseif refusal==nil then refusal=why end
end
end
return moved,refusal
end
function G.summon_everyone_to(aM)if not OF.perms.can("teleport_other")then
return 0,"Your rank cannot do that.","teleport_other"end
local dv=G.group_move_locked(aB(),aM)if dv~=nil then return 0,dv end
if not OF.util.is_host()then
local ok,why=J(G.MOVE_ONTO,aB(),{tg=aM})return ok and#aB()or 0,why
end
return G.summon_many(aB(),aM)end
local bW={"OBJ_LIST_GENACTOR","OBJ_LIST_PUSHABLE","OBJ_LIST_DESTRUCTIVE","OBJ_LIST_LEVEL"}
local cL={"INTERACT_DOOR","INTERACT_WARP_DOOR","INTERACT_WARP","INTERACT_POLE","INTERACT_CANNON_BASE","INTERACT_WHIRLPOOL","INTERACT_IGLOO_BARRIER","INTERACT_BBH_ENTRANCE","INTERACT_TORNADO"}G.THING_LISTS=bW
local function cC(o)if o==nil or o.activeFlags==0 then return false end
if o.collisionData~=nil then return false end
local dN=tonumber(o.oInteractType)or 0
for _,name in ipairs(cL)do
local eo=_G[name]if eo~=nil and OF.util.has_flag(dN,eo)then return false end
end
local eE=OF.forge~=nil and OF.forge.LEVEL_SPINE or{}for _,id in ipairs(eE)do
if id~=nil and OF.util.optional("obj_has_behavior_id",0,o,id)~=0 then
return false
end
end
for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]if m~=nil and(m.marioObj==o or m.heldObj==o or m.riddenObj==o
or m.usedObj==o
or(m.marioObj~=nil and m.marioObj.platform==o))then
return false
end
end
return true
end
G.is_thing=cC
function G.things()
local found={}
local first=OF.util.binding("obj_get_first")
local eN=OF.util.binding("obj_get_next")if first==nil or eN==nil then return found end
for _,name in ipairs(bW)do
local list=_G[name]
local o=list~=nil and first(list)or nil
local guard=0
while o~=nil and guard<1200 do
if cC(o)then table.insert(found,o)end
guard=guard+1
o=eN(o)end
end
return found
end
G.THING_KINDS={{key="goomba",ids={"id_bhvGoomba"}},{key="bobomb",ids={"id_bhvBobomb"}},{key="koopa",ids={"id_bhvKoopa"}},{key="bully",ids={"id_bhvSmallBully","id_bhvBigBully","id_bhvSmallChillBully"}},{key="boo",ids={"id_bhvBoo"}},{key="piranha",ids={"id_bhvPiranhaPlant"}},{key="chuckya",ids={"id_bhvChuckya"}},{key="amp",ids={"id_bhvCirclingAmp","id_bhvHomingAmp"}},{key="shell",ids={"id_bhvKoopaShell"}},{key="coin",ids={"id_bhvYellowCoin","id_bhvMovingYellowCoin","id_bhvSingleCoinGetsSpawned","id_bhvOneCoin"}},{key="redcoin",ids={"id_bhvRedCoin"}},{key="bluecoin",ids={"id_bhvBlueCoinJumping","id_bhvMovingBlueCoin","id_bhvHiddenBlueCoin"}},{key="star",ids={"id_bhvStar","id_bhvSpawnedStar"}},{key="heart",ids={"id_bhvRecoveryHeart"}},{key="1up",ids={"id_bhv1Up","id_bhv1upWalking","id_bhv1upRunningAway","id_bhvHidden1up"}},}
function G.kind_of(o)for _,kind in ipairs(G.THING_KINDS)do
for _,name in ipairs(kind.ids)do
local id=_G[name]if id~=nil and OF.util.optional("obj_has_behavior_id",0,o,id)~=0 then
return kind.key
end
end
end
return nil
end
local function d5(word)for _,kind in ipairs(G.THING_KINDS)do
if kind.key==word then return true end
end
return false
end
function G.parse_selector_args(text,cb)
local spec={notTypes={},notNames={}}if text==nil or text==""then return spec end
for pair in string.gmatch(text,"[^,]+")do
local key,value=string.match(pair,"^%s*([%w_]+)%s*=%s*(.-)%s*$")if key==nil then return nil,OF.lang.fill("Expected value for option '@'",pair)end
key=string.lower(key)if key=="limit"then
local n=tonumber(value)if n==nil or n~=math.floor(n)then
return nil,OF.lang.fill("Invalid integer '@'",value)end
if n<1 then return nil,"Limit must be at least 1"end
spec.limit=n
elseif key=="sort"then
value=string.lower(value)if value~="nearest"and value~="furthest"and value~="random"and value~="arbitrary"then
return nil,OF.lang.fill("Invalid or unknown sort type '@'",value)end
spec.sort=value
elseif key=="distance"then
local lo,hi=string.match(value,"^([%d%.]*)%.%.([%d%.]*)$")if lo==nil then
local exact=tonumber(value)if exact==nil then return nil,OF.lang.fill("Invalid range '@'",value)end
spec.dmin,spec.dmax=exact,exact
else
spec.dmin=lo~=""and tonumber(lo)or nil
spec.dmax=hi~=""and tonumber(hi)or nil
if(lo~=""and spec.dmin==nil)or(hi~=""and spec.dmax==nil)or(lo==""and hi=="")then
return nil,OF.lang.fill("Invalid range '@'",value)end
end
if(spec.dmin or 0)<0 then return nil,"Distance cannot be negative"end
elseif key=="name"then
if string.sub(value,1,1)=="!"then
table.insert(spec.notNames,string.lower(string.sub(value,2)))else
spec.name=string.lower(value)end
elseif key=="type"then
local dw=string.sub(value,1,1)=="!"
local word=string.lower(dw and string.sub(value,2)or value)word=string.gsub(word,"^minecraft:","")
local eF=cb and word=="player"or(not cb and d5(word))if not eF then return nil,OF.lang.fill("Unknown entity type '@'",word)end
if dw then table.insert(spec.notTypes,word)else spec.type=word end
else
return nil,OF.lang.fill("Unknown option '@'",key)end
end
return spec
end
local function dO(list,seed)
local cc=math.floor(tonumber(seed)or 1)%2147483647
if cc<=0 then cc=1 end
for i=#list,2,-1 do
cc=(cc*48271)%2147483647
local j=(cc%i)+1
list[i],list[j]=list[j],list[i]end
return list
end
function G.sort_and_limit(ba,spec,cM,cD,seed)
local sort=spec.sort or cM or"arbitrary"if sort=="nearest"or sort=="furthest"then
table.sort(ba,function(a,b)
local eZ,e_=a.d or math.huge,b.d or math.huge
if eZ==e_ then return(a.order or 0)<(b.order or 0)end
if sort=="nearest"then return eZ<e_ end
return eZ>e_
end)elseif sort=="random"then
dO(ba,seed)end
local dX=spec.limit or cD
if dX~=nil then
while#ba>dX do table.remove(ba)end
end
return ba
end
local function dP(d,spec)if spec.dmin==nil and spec.dmax==nil then return true end
if d==nil then return false end
if spec.dmin~=nil and d<spec.dmin then return false end
if spec.dmax~=nil and d>spec.dmax then return false end
return true
end
function G.select_things(bG)
local me=gNetworkPlayers[0]if me==nil or bG==nil then return{}end
if me.currLevelNum~=bG.lvl or me.currAreaIndex~=bG.area then return{}end
local spec=G.parse_selector_args(bG.args,false)if spec==nil then return{}end
local cW={}for index,o in ipairs(G.things())do
local kind=G.kind_of(o)
local ok=true
if spec.type~=nil and kind~=spec.type then ok=false end
for _,dQ in ipairs(spec.notTypes)do
if kind==dQ then ok=false end
end
if spec.name~=nil and kind~=spec.name then ok=false end
for _,dR in ipairs(spec.notNames)do
if kind==dR then ok=false end
end
local d=nil
if bG.ox~=nil then
local dx,dy,dz=o.oPosX-bG.ox,o.oPosY-bG.oy,o.oPosZ-bG.oz
d=math.sqrt(dx*dx+dy*dy+dz*dz)end
if ok and dP(d,spec)then
table.insert(cW,{o=o,d=d,order=index,kind=kind})end
end
local cN=bG.sel=="n"and"nearest"or"arbitrary"
local cE=bG.sel=="n"and 1 or nil
return G.sort_and_limit(cW,spec,cN,cE,bG.seed)end
function G.things_local(bH)
local cd=G.select_things(bH)for _,entry in ipairs(cd)do
local o=entry.o
o.oPosX,o.oPosY,o.oPosZ=bH.x,bH.y,bH.z
o.oHomeX,o.oHomeY,o.oHomeZ=bH.x,bH.y,bH.z
local yaw=nil
if bH.yaw~=nil then
yaw=bH.yaw
elseif bH.yr~=nil then
yaw=(tonumber(o.oFaceAngleYaw)or 0)+bH.yr
end
if yaw~=nil then
yaw=math.floor(yaw)%0x10000
if yaw>=0x8000 then yaw=yaw-0x10000 end
o.oFaceAngleYaw,o.oMoveAngleYaw=yaw,yaw
end
end
return#cd,cd[1]~=nil and cd[1].kind or nil
end
local function co(level,area)for _,entry in ipairs(OF.util.connected_players())do
local e0=entry.np
if e0~=nil and e0.currLevelNum==level and e0.currAreaIndex==area
and G.in_a_round(entry.localIndex)then
return true
end
end
return false
end
G.THINGS_IN_A_ROUND="A round is using that level - it owns what stands in it."G.THINGS_TIER=OF.TIER~=nil and OF.TIER.MOD or nil
local ce={"lvl","area","act","x","y","z","ox","oy","oz","sel","args","seed","yaw","yr"}G.JOB_FIELDS=ce
local function cf(fg,fh)
local out={ofp=fh}for _,key in ipairs(ce)do out[key]=fg[key]end
return out
end
local function bb(cX)if not G.move_fields_ok(G.PACKET_THINGS,cX)then return false,G.TOO_FAR end
if G.too_far(cX)then return false,G.TOO_FAR end
if co(cX.lvl,cX.area)then return false,G.THINGS_IN_A_ROUND end
bk(cf(cX,G.PACKET_THINGS))return true,G.things_local(cX)end
function G.move_things(dY)if not OF.perms.can("teleport_other")then
return false,"Your rank cannot do that.","teleport_other"end
local tier=G.THINGS_TIER or(OF.TIER and OF.TIER.MOD)if tier~=nil and OF.perms.tier(0)<tier then
return false,"Moving enemies and items is for Mod and up."end
if dY==nil then return false end
if G.too_far(dY)then return false,G.TOO_FAR end
if not OF.util.is_host()then
local data=cf(dY,nil)data.ofp=nil
local ok,why=J(G.MOVE_THINGS,{},data)if not ok then return false,why end
return true,"asked"end
return bb(dY)end
G.run_things_job=bb
local function ay(d6)return{{text=d6,r=255,g=255,b=255,raw=true}}end
G.PACKET_SAY_ASK="sayask"
local d7=120
local function U(d8)return OF.util.cut_coloured(tostring(d8 or""),d7)end
local function cp(name)return{text=OF.lang.t("from "),name=name or OF.lang.t("the host")}end
local function cY()
local eG=gNetworkPlayers[0]if eG==nil or eG.name==nil or eG.name==""then return nil end
return eG.name
end
function G.announce(bd,cg)
local dS=OF.util.asks(OF.gamemodes,"announce_held")and OF.gamemodes.announce_held()or nil
if dS~=nil then
OF.notify.show(dS,"bad",5)return false,dS
end
if not OF.util.is_host()then
return ab({ofp=G.PACKET_SAY_ASK,msg=U(bd),})end
bd=U(bd)cg=cg or cY()bk({ofp=G.PACKET_ANNOUNCE,msg=bd,by=cg})
OF.welcome.show_banner(ay(bd),cp(cg),true)return true
end
function G.announce_to(aN,bf,ch)if not OF.util.is_host()then
local ok,why=ab({ofp=G.PACKET_SAY_ASK,msg=U(bf),who=table.concat(aN,","),})if not ok then return 0,why end
return#aN,why
end
bf=U(bf)ch=ch or cY()
local cF=0
local ep,count={},0
for _,aD in ipairs(aN)do
if not ep[aD]and count<MAX_PLAYERS then
ep[aD]=true
count=count+1
if aD==N()then
OF.welcome.show_banner(ay(bf),cp(ch),true)cF=cF+1
else
local fi=OF.util.local_from_global(aD)if fi~=nil then
R(fi,{ofp=G.PACKET_ANNOUNCE,msg=bf,by=ch})cF=cF+1
end
end
end
end
return cF
end
G.PACKET_CHECK="chk"G.PACKET_CHECKED="chkd"G.PACKET_ASK="ask"G.PACKET_DO="hostdo"G.ACTIONS={}
function G.register_action(name,permission,run)G.ACTIONS[name]={perm=permission,run=run}end
function G.claim_stamp()return G.claimStamp
end
function G.host_claims(name,x,y,z)
local stamp=OF.util.asks(OF.gamemodes,"since_start")and OF.gamemodes.since_start()or nil
G.sendStamp=stamp
if OF.util.is_host()then G.claimStamp=stamp end
local e1,a,b,c=pcall(G.host_does,name,x,y,z)G.sendStamp,G.claimStamp=nil,nil
if not e1 then error(a,0)end
return a,b,c
end
function G.host_does(name,x,y,z)
local entry=G.ACTIONS[name]if entry==nil then return false,"No such thing."end
if not OF.perms.can(entry.perm)then
return false,"Your rank cannot do that.",entry.perm
end
if OF.util.is_host()then return OF.notify.acting(0,entry.run,0,x,y,z)end
local ok,why=ab({ofp=G.PACKET_DO,a=name,x=x,y=y,z=z~=nil and U(z)or nil,t=G.sendStamp})if not ok then return false,why or"No host to ask yet - try again in a second."end
return true,"asked"end
G.PACKET_ECHO="hostecho"G.COHOST={}G.DO_PER_SECOND=20
G.DO_TOAST_GAP=2.0
local bq,bg,bI={},{},{}G.ASK_GAP=20
G.askHeard={}
local function b5()if clock_elapsed~=nil then return clock_elapsed()end
return(get_global_timer~=nil and get_global_timer()or 0)/30
end
local function aj()if OF.util.asks(OF.util,"on_forget_seat")then
OF.util.on_forget_seat("net do budget",function(eH)bq[eH],bg[eH],bI[eH]=nil,nil,nil
G.askHeard[eH]=nil
end)end
end
function G.do_budget(br)aj()
local now=b5()if bq[br]==nil or now-bq[br]>=1.0 then
bq[br],bg[br]=now,0
end
bg[br]=bg[br]+1
if bg[br]<=G.DO_PER_SECOND then return true end
G.doDropped=(G.doDropped or 0)+1
return false
end
function G.do_toast_due(dZ)
local now=b5()
local at=bI[dZ]if at~=nil and now-at<G.DO_TOAST_GAP then return false end
bI[dZ]=now
return true
end
function G.register_cohost_action(name,permission,run,e2)G.COHOST[name]={echo=e2}G.register_action(name,permission,function(aX,x,y,z)if aX~=nil and aX~=0 and not OF.perms.is_cohost(aX)then
return false,"Only the host or a co-host may do that."end
local ok,why,value=run(aX,x,y,z)if OF.util.is_host()and aX~=nil and aX~=0 and ok~=false
and value~=nil then
OF.util.send_to_player(aX,{ofp=G.PACKET_ECHO,a=name,v=tostring(value)})end
if OF.util.is_host()and ok~=false and value~=nil
and OF.util.asks(OF.panel,"tell_cohosts")then
OF.panel.tell_cohosts(name,value,nil,aX)end
return ok,why
end)end
function G.cohost_does(name,x,y,z)if not OF.util.is_host()and not OF.perms.is_cohost(0)then
return false,"Only the host or a co-host may do that."end
return G.host_does(name,x,y,z)end
function G.register_setup_action(name,run,e3)G.COHOST[name]={echo=e3}G.ACTIONS[name]={perm="speedrun",setup=true,run=function(aY,x,y,z)if aY~=nil and aY~=0 and not OF.perms.can_set_up(aY)then
return false,"Your rank cannot do that."end
local ok,why,value=run(aY,x,y,z)if OF.util.is_host()and aY~=nil and aY~=0 and ok~=false
and value~=nil then
OF.util.send_to_player(aY,{ofp=G.PACKET_ECHO,a=name,v=tostring(value)})end
if OF.util.is_host()and ok~=false and value~=nil
and OF.util.asks(OF.panel,"tell_cohosts")then
OF.panel.tell_cohosts(name,value,nil,aY)end
return ok,why
end}end
function G.setup_does(name,x,y,z)
local entry=G.ACTIONS[name]if entry==nil then return false,"No such thing."end
if not OF.perms.can_set_up()then
return false,"Your rank cannot do that.","speedrun"end
if OF.util.is_host()then return OF.notify.acting(0,entry.run,0,x,y,z)end
local ok,why=ab({ofp=G.PACKET_DO,a=name,x=x,y=y,z=z~=nil and U(z)or nil})if not ok then return false,why or"No host to ask yet - try again in a second."end
return true,"asked"end
function G.take_echo(data)
local entry=G.COHOST[tostring(data.a)]if entry==nil or entry.echo==nil then return false end
entry.echo(data.v~=nil and tostring(data.v)or"")if OF.util.asks(OF.panel,"mark_dirty")then OF.panel.mark_dirty()end
return true
end
local bh=-9999
function G.asked_recently()if bh<=-9999 then return false end
local now=get_global_timer and get_global_timer()or 0
return(now-bh)<1800
end
function G.ask_for_rank(b6)
local fv=OF.util.local_from_global(0)if fv==nil then return false,"There is no host to ask."end
if OF.util.is_host()then return false,"You are the host."end
if string.lower(tostring(b6))=="host"then
return false,"Host is not a rank anybody can be given."end
if OF.util.asks(OF.perms,"tier_from_word")and OF.perms.tier_from_word(b6)==nil then
return false,"There is no rank by that name."end
local now=get_global_timer and get_global_timer()or 0
if now-bh<1800 then return false,"Already asked - give them a moment."end
bh=now
local ok,why=ab({ofp=G.PACKET_ASK,t=tostring(b6)})if not ok then
bh=-9999
return false,why or"There is no host to ask."end
return true,why or"Asked the host."end
function G.show_request(data)
local eI,cO=OF.util.asked_by(data)if eI==nil then return end
aj()
local now=b5()
local eq=G.askHeard[eI]if eq~=nil and now-eq<G.ASK_GAP then
G.askDropped=(G.askDropped or 0)+1
return
end
local who=OF.util.name_safe(gNetworkPlayers[eI].name)or("player "..tostring(cO))
local tier=OF.util.asks(OF.perms,"tier_from_word")and OF.perms.tier_from_word(data.t)or nil
if tier==nil then return end
local wanted=OF.perms.tier_name(tier)G.askHeard[eI]=now
OF.notify.show("@ is asking for @","warn",6,who,wanted)
OF.chatlog.add_system(OF.lang.fill("@ asked for @",who,wanted))end
local function ci(names,d_)
local text=table.concat(names,",")if#text<=d_ then return text end
return string.sub(text,1,d_-1).."+"end
local function aO()return OF.util.optional("network_is_moderator",false)==true
end
G.rollAnswered=false
local function aU()
local dA={ofp=G.PACKET_CHECKED,v=OF.VERSION,p=ci(OF.missing_parts and OF.missing_parts()or{},120),b=ci(OF.util.missing_bindings(),120),k=OF.perms.can("panel"),c=OF.util.asks(OF.panel,"controller_failure")and OF.panel.controller_failure()or nil,r=OF.util.asks(OF.panel,"render_failure")and OF.panel.render_failure()or nil,m=aO()or nil,}G.rollAnswered=true
if OF.util.asks(OF.pass,"post")then return OF.pass.post(dA)end
return OF.util.send_to_host(dA)end
G.answers=G.answers or{}
local function b7()if not OF.util.asks(OF.util,"on_forget_seat")then return false end
return OF.util.on_forget_seat("roll call answers",function(c5)
local a5=network_global_index_from_local(c5)if a5~=nil then
G.answers[a5]=nil
G.saidFaults[a5]=nil
end
end)end
G.saidFaults=G.saidFaults or{}G.FAULT_GAP=5.0
G.faultsHeld=0
function G.fault_clock()if clock_elapsed~=nil then return clock_elapsed()end
return(get_global_timer~=nil and get_global_timer()or 0)/30
end
function G.show_answer(data,c6,cz)
local e4=c6 or select(1,OF.util.asked_by(data))if e4==nil then return end
local X=network_global_index_from_local(e4)b7()
local before=G.answers[X]G.answers[X]={faultAt=before~=nil and before.faultAt or nil,version=tostring(data.v or"?"),parts=tostring(data.p or""),bindings=tostring(data.b or""),panel=data.k,controller=data.c~=nil and tostring(data.c)or nil,drawing=data.r~=nil and tostring(data.r)or nil,moderator=data.m==true,}
local who=OF.util.name_safe(gNetworkPlayers[e4].name)or("player "..tostring(X))
local d9=cz and before~=nil and before.moderator==true
if data.m==true and not d9 then
OF.notify.show("@ holds the game's own kick","warn",8,who)
OF.chatlog.add_system(OF.lang.fill("@ is a moderator in the game itself - /kick and /ban are theirs, not this menu's",who))end
local faults={}
local parts,cG=tostring(data.p or""),tostring(data.b or"")if parts~=""then table.insert(faults,"files: "..parts)end
if cG~=""then table.insert(faults,"missing: "..cG)end
if data.k==false then table.insert(faults,"rank cannot open the mod menu")end
if data.c~=nil and tostring(data.c)~=""then
table.insert(faults,"controls threw: "..tostring(data.c))end
if data.r~=nil and tostring(data.r)~=""then
table.insert(faults,"drawing threw: "..tostring(data.r))end
if#faults==0 then
if cz then return end
OF.util.chat(who.." - everything loaded ("..tostring(data.v)..")",nil,{more=true})return
end
local line=who.." - "..table.concat(faults,"; ")if cz and G.saidFaults[X]==line then return end
if cz then
local now=G.fault_clock()
local dT=G.answers[X].faultAt
if dT~=nil and now>=dT and now-dT<G.FAULT_GAP then
G.faultsHeld=G.faultsHeld+1
return
end
G.answers[X].faultAt=now
end
G.saidFaults[X]=line
OF.util.chat(line,"warn",{more=true})end
local dB=90
local T=nil
local aR=0
local function bC(cj)if T==nil or cj==nil then return end
T[cj]=nil
end
G.roll_answered=bC
local function cP()
local cH,bs={},{}for _,entry in ipairs(OF.util.connected_players())do
if T[entry.localIndex]then
local fj=entry.np
local name=OF.util.plain(fj~=nil and fj.name or"?")
local cQ=network_global_index_from_local(entry.localIndex)if OF.util.asks(OF.pass,"arriving")and OF.pass.arriving(cQ)then
table.insert(bs,name)else
table.insert(cH,name)end
end
end
T=nil
if#bs>0 then
OF.util.chat(OF.lang.fill("@ is still arriving - the mod answers for them on its own once they are in.",table.concat(bs,", ")),"warn")end
if#cH==0 then
if#bs==0 then
OF.util.chat(OF.lang.t("Everybody in the lobby has the mod."))end
return
end
OF.util.chat(OF.lang.fill("No answer from @ - they do not have the mod, so nothing you do reaches them.",table.concat(cH,", ")),"warn")end
function G.roll_update()if T==nil then return end
if not OF.util.is_host()then T=nil return end
aR=aR+1
if aR<dB then return end
cP()end
function G.roll_call()if not OF.util.is_host()then
return false,"Only the host can ask the lobby."end
bk({ofp=G.PACKET_CHECK})
OF.util.chat("Asking the lobby what loaded...")
local mine=OF.missing_parts and OF.missing_parts()or{}G.show_answer({v=OF.VERSION,p=table.concat(mine,","),b=table.concat(OF.util.missing_bindings(),","),k=OF.perms.can("panel"),m=aO()or nil,},0)T={}aR=0
for _,entry in ipairs(OF.util.connected_players())do
if not OF.util.is_host_player(entry.localIndex)then
T[entry.localIndex]=true
end
end
return true
end
local c7=48
local ak={}
local bt={}
local aE={}
function G.on_joiner(name,run)if type(name)~="string"or name==""then return false end
if type(run)~="function"then return false end
if bt[name]==nil then
if#ak>=c7 then return false end
table.insert(ak,name)end
bt[name]=run
aE[name]=nil
return true
end
function G.joiners()
local out={}for _,name in ipairs(ak)do table.insert(out,name)end
return out
end
function G.catch_up(aF)if not OF.util.is_host()then return 0 end
if aF==nil or aF==0 then return 0 end
local bu=OF.util.local_from_global(aF)if bu==nil or bu<=0 then return 0 end
if OF.wireWatch then OF.wire_mark("a joiner was caught up")end
local ran=0
for _,name in ipairs(ak)do
local ok,why=pcall(bt[name],aF,bu)if ok then
ran=ran+1
elseif not aE[name]then
aE[name]=true
OF.notify.show("@ could not catch a joining player up","bad",8,name)
OF.util.chat(OF.lang.fill("@ threw while catching a joiner up: @",name,OF.util.plain(tostring(why or"no reason given"))),"warn")end
end
return ran
end
local function aJ(eA,c8)if not OF.util.is_host()then return false end
return OF.util.send_to_player(c8,{ofp=G.PACKET_CHECK})end
G.on_joiner("roll call",aJ)
function G.joiners_broken()
local out={}for _,name in ipairs(ak)do
if aE[name]then table.insert(out,name)end
end
return out
end
G.EVENT_SECONDS=24
G.EVENT_MOST=48
G.EVENT_SEEN_MOST=256
G.EVENT_MARGIN=1
G.eventsReplayed=0
G.eventsDoubled=0
local a6=0
local bw={}
local bx={}
local ct={}
local ck=0
local function bX()
local now=tonumber(OF.util.optional("clock_elapsed",0))if now==nil or now~=now then return 0 end
return now
end
function G.event_serial()a6=a6+1
return a6
end
function G.note_event(a7,data)if a7==nil or type(data)~="table"or data.es==nil then return false end
local cl=bw[a7]if cl==nil then
cl={}bw[a7]=cl
end
local now=bX()while#cl>0 and(#cl>=G.EVENT_MOST or now-cl[1].t>G.EVENT_SECONDS)do
table.remove(cl,1)end
local copy={}for key,value in pairs(data)do copy[key]=value end
cl[#cl+1]={t=now,data=copy}return true
end
function G.events_logged(cR)return#(bw[cR]or{})end
local function cS(data)
local g=data.ofG
if(g~=1 and g~=2)or type(data.ofS)~="number"then return false end
local fw=OF.groups
local now=(fw~=nil and type(fw.serial)=="function")and fw.serial(g)or 0
return now~=0 and now~=data.ofS
end
function G.replay_events(bz,a8,fk)if not OF.util.is_host()then return 0 end
if bz==nil or bz<=0 or a8==nil then return 0 end
local er=bw[a8]if er==nil or#er==0 then return 0 end
local pk=OF.util.asks(OF.pass,"of")and OF.pass.of(a8)or nil
if pk==nil then return 0 end
local from=bX()-(tonumber(fk)or 0)-G.EVENT_MARGIN
local c9=0
for _,entry in ipairs(er)do
if entry.t>=from and entry.data.pk==pk and not cS(entry.data)then
local copy={}for key,value in pairs(entry.data)do copy[key]=value end
copy.rp=1
if OF.util.packet_fits(copy)and OF.util.send_to_player(bz,copy,false,{plain=true})then
c9=c9+1
end
end
end
G.eventsReplayed=G.eventsReplayed+c9
return c9
end
function G.event_seen(data)if type(data)~="table"or data.es==nil then return false end
if not OF.util.from_host(data)then return false end
local e5=data.es
local had=bx[e5]if had~=nil and(data.rp~=nil or had=="r")then
G.eventsDoubled=G.eventsDoubled+1
return true
end
if had==nil then
ck=ck%G.EVENT_SEEN_MOST+1
local old=ct[ck]if old~=nil then bx[old]=nil end
ct[ck]=e5
end
bx[e5]=data.rp~=nil and"r"or true
return false
end
local bY=48
local ad={}
local a9={}
local ae={}G.arrived=false
function G.on_arrival(name,run)if type(name)~="string"or name==""then return false end
if type(run)~="function"then return false end
if a9[name]==nil then
if#ad>=bY then return false end
table.insert(ad,name)end
a9[name]=run
ae[name]=nil
return true
end
function G.arrivals()
local out={}for _,name in ipairs(ad)do table.insert(out,name)end
return out
end
function G.arrivals_broken()
local out={}for _,name in ipairs(ad)do
if ae[name]then table.insert(out,name)end
end
return out
end
function G.arrival_reason(name)
local why=ae[name]if type(why)~="string"then return nil end
return why
end
function G.arrive()if OF.util.is_host()then return 0 end
if N()==0 then return 0 end
if G.arrived then return 0 end
G.arrived=true
local ran=0
for _,name in ipairs(ad)do
local ok,why=pcall(a9[name])if ok then
ran=ran+1
elseif not ae[name]then
ae[name]=
OF.util.plain(tostring(why or"no reason given"))or true
if OF.util.asks(OF.notify,"show")then
OF.notify.show("@ could not settle you into the lobby","bad",8,name)end
end
end
return ran
end
hook_event(HOOK_ON_SYNC_VALID,G.arrive)
local function bP()if G.rollAnswered then return false end
return aU()end
G.on_arrival("roll call answer",bP)G.FENCE_TIMEOUT=15.0
G.fenced=G.fenced or false
G.fenceAt=G.fenceAt or nil
G.fenceWhy=G.fenceWhy or nil
G.fenceTimeouts=G.fenceTimeouts or 0
local az={}
local bJ={}
local aS={}
local aG=0
local aA=nil
local function cm(name)
local ok,why=pcall(bJ[name])if ok then return true end
if not aS[name]then
aS[name]=OF.util.plain(tostring(why or"no reason given"))or true
end
return false
end
function G.on_fenced(name,run)if type(name)~="string"or name==""then return false end
if type(run)~="function"then return false end
if bJ[name]==nil then
if#az>=bY then return false end
table.insert(az,name)end
bJ[name]=run
aS[name]=nil
if G.fenced then cm(name)end
return true
end
function G.fenced_names()
local out={}for _,name in ipairs(az)do table.insert(out,name)end
return out
end
function G.fences_broken()
local out={}for _,name in ipairs(az)do
if aS[name]then table.insert(out,name)end
end
return out
end
function G.fence_close(why)if G.fenced then return 0 end
G.fenced=true
G.fenceWhy=why or"matched"G.fenceAt=aG
local es=G.fence_waited()aA=nil
if not OF.util.is_host()and OF.util.asks(OF.guard,"reassert_prefence")then
OF.guard.reassert_prefence()end
if why=="timeout"then
G.fenceTimeouts=G.fenceTimeouts+1
if OF.util.asks(OF.chatlog,"add_system")then
OF.chatlog.add_system(OF.lang.fill("Joined without matching the host after @ seconds",math.floor(es)))end
end
local ran=0
for _,name in ipairs(az)do
if cm(name)then ran=ran+1 end
end
if OF.util.asks(OF.syncaudit,"fence_closed")then OF.syncaudit.fence_closed(G.fenceWhy)end
return ran
end
local function bZ()if G.fenced then return true end
if OF.util.is_host()or N()==0 then
G.fence_close("host")return true
end
return false
end
local function b_()if OF.util.asks(OF.syncaudit,"clock")then return OF.syncaudit.clock()end
if clock_elapsed~=nil then return clock_elapsed()end
return aG/30
end
function G.fence_waited()if aA==nil then return 0 end
return b_()-aA
end
local function da()if G.fenced then return end
aG=aG+1
if aA==nil then aA=b_()end
if bZ()then return end
if G.fence_waited()>=G.FENCE_TIMEOUT then G.fence_close("timeout")end
end
hook_event(HOOK_UPDATE,da)hook_event(HOOK_ON_MODS_LOADED,bZ)
function G.engine_moderators()
local out={}for aH=0,MAX_PLAYERS-1 do
local dC=G.answers[aH]if dC~=nil and dC.moderator==true then
local fl=OF.util.local_from_global(aH)
local fm=fl~=nil and gNetworkPlayers[fl]or nil
if fm~=nil and fm.connected then
table.insert(out,aH)else
G.answers[aH]=nil
end
end
end
return out
end
local function dD(b8)
local t=gMarioStates[b8]if t==nil then return end
G.snap_to(t.pos.x,t.pos.y+60,t.pos.z,t.faceAngle.y)end
local function cZ(x,y,z,d0)
local m=gMarioStates[0]if m==nil then return end
if not OF.util.place_player(0,x,y,z)then return end
m.vel.x=0
m.vel.y=0
m.vel.z=0
m.forwardVel=0
if d0~=nil then m.faceAngle.y=d0 end
set_mario_action(m,ACT_FREEFALL,0)if OF.util.asks(OF.gamemodes,"put_back_body")then OF.gamemodes.put_back_body(m,false)end
if m.area~=nil and m.area.camera~=nil then
OF.util.optional("soft_reset_camera",nil,m.area.camera)end
end
G.snap_to=cZ
local bi="destfav"
local b0="destnote_"G.RECENT_PLACES=6
G.recentPlaces=G.recentPlaces or{}
function G.favourite_names()
local et=OF.store.load(bi,"")
local names={}for name in string.gmatch(tostring(et or""),"[^,]+")do
table.insert(names,name)end
return names
end
function G.favourites()
local list={}for _,name in ipairs(G.favourite_names())do
local entry=OF.util.find_destination(name)if entry~=nil then table.insert(list,entry)end
end
return list
end
function G.is_favourite(name)
local wanted=string.lower(tostring(name or""))for _,kept in ipairs(G.favourite_names())do
if string.lower(kept)==wanted then return true end
end
return false
end
function G.toggle_favourite(name)
local entry=OF.util.find_destination(name)if entry==nil then return false,"Nowhere called that."end
local kept={}
local removed=false
for _,was in ipairs(G.favourite_names())do
if string.lower(was)==string.lower(entry.name)then
removed=true
else
table.insert(kept,was)end
end
if not removed then table.insert(kept,entry.name)end
OF.util.store(bi,table.concat(kept,","))return true,entry.name,not removed
end
function G.note_of(name)
local entry=OF.util.find_destination(name)if entry==nil then return""end
return OF.store.load(OF.util.storage_key(b0,entry.name),"")end
function G.set_note(name,text)
local entry=OF.util.find_destination(name)if entry==nil then return false,"Nowhere called that."end
local key=OF.util.storage_key(b0,entry.name)if text==nil or text==""then
OF.util.store(key,"")return true,entry.name,false
end
OF.util.store(key,OF.util.storage_value(text))return true,entry.name,true
end
function G.recent_destinations()
local list={}for _,name in ipairs(G.recentPlaces)do
local entry=OF.util.find_destination(name)if entry~=nil then table.insert(list,entry)end
end
return list
end
function G.note_arrival(dU,dE)
local name=OF.util.level_name(dU,dE)if name==nil or name==""then return false end
local kept={name}for _,was in ipairs(G.recentPlaces)do
if was~=name and#kept<G.RECENT_PLACES then
table.insert(kept,was)end
end
G.recentPlaces=kept
return true
end
function G.random_destination()
local me=gNetworkPlayers[0]
local dV={}for _,entry in ipairs(OF.LEVELS)do table.insert(dV,entry)end
for _,entry in ipairs(OF.util.custom_levels())do table.insert(dV,entry)end
local bN={}for _,entry in ipairs(dV)do
local here=me~=nil and entry.level==me.currLevelNum
and entry.area==me.currAreaIndex
if not here then table.insert(bN,entry)end
end
if#bN==0 then return nil end
return bN[math.random(#bN)]end
hook_event(HOOK_ON_LEVEL_INIT,function()
local me=gNetworkPlayers[0]if me==nil then return end
G.note_arrival(me.currLevelNum,me.currAreaIndex)end)
function G.instant_warp(cu)
local me=gNetworkPlayers[0]if me==nil then return false end
if type(cu)~="number"then return false end
return G.note_arrival(me.currLevelNum,cu)end
if HOOK_ON_INSTANT_WARP~=nil then
hook_event(HOOK_ON_INSTANT_WARP,G.instant_warp)end
local function db()
local point=G.pendingPos
local me=gNetworkPlayers[0]if me.currLevelNum~=point.level or me.currAreaIndex~=point.area then
if not G.pendingWarped then
G.pendingWarped=true
G.warp_local(point.level,point.area,point.act)end
return
end
if not me.currAreaSyncValid then return end
cZ(point.x,point.y,point.z,point.angle)G.pendingPos=nil
end
local dc=45
local function cT()
local want=G.pendingWarp
local me=gNetworkPlayers[0]if me==nil or me.currLevelNum==nil or me.currLevelNum==0 then return end
local here=me.currLevelNum
if OF.util.asks(OF.groups,"vanilla_of")then here=OF.groups.vanilla_of(here)end
if here==want.level or me.currLevelNum==want.level then
if not me.currAreaSyncValid then return end
G.pendingWarp=nil
return
end
if(G.pendingTimer%dc)==0 then
G.warp_local(want.level,want.area,want.act)end
end
function G.tp_update()if G.pendingTarget==nil and G.pendingPos==nil
and G.pendingWarp==nil then
return
end
G.pendingTimer=G.pendingTimer+1
if G.pendingTimer>900 then
if OF.util.asks(OF.notify,"show")then
if G.pendingWarp~=nil then
OF.notify.show("Could not get you to that level.","bad",5)else
OF.notify.show("Teleport timed out.","bad",5)end
end
G.pendingTarget=nil
G.pendingPos=nil
G.pendingWarp=nil
return
end
if G.pendingWarp~=nil then
cT()return
end
if G.pendingPos~=nil then
db()return
end
local eJ=OF.util.local_from_global(G.pendingTarget)if eJ==nil then
G.pendingTarget=nil
return
end
local me=gNetworkPlayers[0]
local them=gNetworkPlayers[eJ]if them==nil or not them.connected then
G.pendingTarget=nil
G.pendingRetries,G.pendingAt,G.pendingSettle=0,nil,nil
if OF.util.asks(OF.notify,"show")then OF.notify.show("They left - nothing to teleport to.","info",4)end
return
end
if(them.currLevelNum or 0)==0 or(them.currAreaIndex or 0)==0 then
G.pendingSettle=nil
return
end
if me.currLevelNum~=them.currLevelNum or me.currAreaIndex~=them.currAreaIndex
or(me.currActNum or 0)~=(them.currActNum or 0)then
G.pendingSettle=nil
local at=G.pendingAt
local eu=G.pendingWarped and me.currAreaSyncValid==true and at~=nil
and(me.currLevelNum~=at.level or me.currAreaIndex~=at.area
or at.level~=them.currLevelNum or at.area~=them.currAreaIndex)if eu and(G.pendingRetries or 0)<G.RETRY_MOST then
G.pendingRetries=(G.pendingRetries or 0)+1
G.pendingWarped=false
end
if not G.pendingWarped then
G.pendingWarped=true
G.pendingAt={level=them.currLevelNum,area=them.currAreaIndex}G.warp_local(them.currLevelNum,them.currAreaIndex,them.currActNum)end
return
end
if not them.currPositionValid or me.currAreaSyncValid==false then
G.pendingSettle=nil
return
end
G.pendingSettle=(G.pendingSettle or 0)+1
if G.pendingSettle<G.TP_SETTLE or not G.tp_spot_ok(eJ)then return end
G.pendingSettle=nil
dD(eJ)G.pendingTarget=nil
G.pendingRetries,G.pendingAt=0,nil
end
G.RETRY_MOST=3
G.TP_SETTLE=3
function G.tp_spot_ok(fx)
local t=gMarioStates[fx]if t==nil or t.pos==nil then return false end
if type(find_floor_height)~="function"then return true end
local f=tonumber(find_floor_height(t.pos.x,t.pos.y+100,t.pos.z))return f~=nil and f>-10000 and t.pos.y-f<3000
end
local function aq(d1,what)if d1==nil then return false end
if not OF.util.asks(OF.notify,"credit_named")then return false end
return OF.notify.credit_named(d1,what)end
G.heldLetGo=0
local bj={"E_MODEL_MARIO","E_MODEL_LUIGI","E_MODEL_TOAD_PLAYER","E_MODEL_WALUIGI","E_MODEL_WARIO",}
function G.drawn_as_character(o)if o==nil then return false end
local model=OF.util.optional("obj_get_model_id_extended",nil,o)if type(model)~="number"then return false end
for _,name in ipairs(bj)do
local id=_G[name]if id~=nil and model==id then return true end
end
for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]
local fo=gNetworkPlayers[i]if m~=nil and m.marioObj~=nil and fo~=nil and fo.connected
and m.marioObj~=o then
local dF=OF.util.optional("obj_get_model_id_extended",nil,m.marioObj)if dF~=nil and dF==model then return true end
end
end
return false
end
function G.held_unsafe(m)if m==nil then return nil end
local o=m.heldObj
if o==nil then return nil end
if o.activeFlags==0 then return"gone"end
for i=0,MAX_PLAYERS-1 do
local other=gMarioStates[i]if other~=nil and other.marioObj~=nil and other.marioObj==o then
return"a player"end
end
if id_bhvMario~=nil
and OF.util.optional("obj_has_behavior_id",0,o,id_bhvMario)~=0 then
return"a player"end
if G.drawn_as_character(o)then return"a body"end
if m.playerIndex~=0 then
local dW=OF.util.has_flag(tonumber(o.oFlags)or 0,0x0400)
local dG=INTERACT_GRABBABLE~=nil
and OF.util.has_flag(tonumber(o.oInteractType)or 0,INTERACT_GRABBABLE)if not dW and not dG then return"not a thing a hand holds"end
end
return nil
end
function G.let_go_unsafe(m)
local why=G.held_unsafe(m)if why==nil then return nil end
if m.playerIndex==0 and why~="gone"then
OF.util.optional("mario_drop_held_object",nil,m)end
m.heldObj=nil
G.heldLetGo=G.heldLetGo+1
return why
end
hook_event(HOOK_MARIO_UPDATE,function(m)if m==nil then return end
G.let_go_unsafe(m)
local o=m.marioObj
if o~=nil and o.hookRender~=1 then o.hookRender=1 end
end,OF.ALL_SEATS)
function G.on_object_render(o)if o==nil then return end
local me=gMarioStates[0]
local mine=me~=nil and me.marioObj or nil
if mine~=nil and mine.oBehParams~=nil then
local dd=o.oBehParams
if type(dd)~="number"or dd<1 or dd>MAX_PLAYERS then return end
local m=gMarioStates[dd-1]if m~=nil and m.marioObj==o and m.heldObj~=nil then G.let_go_unsafe(m)end
return
end
for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]if m~=nil and m.marioObj==o then
if m.heldObj~=nil then G.let_go_unsafe(m)end
return
end
end
end
hook_event(HOOK_ON_OBJECT_RENDER,function(o)G.on_object_render(o)end,{route="mario"})G.grabsRepaired,G.grabsLetGo=0,0
local function bK(o)return o~=nil and o.activeFlags~=0
end
function G.let_go_grabbed(m)if m==nil or m.playerIndex~=0 or ACT_GRABBED==nil then return nil end
if m.action~=ACT_GRABBED then return nil end
if bK(m.usedObj)and m.usedObj~=m.marioObj then return nil end
if bK(m.heldByObj)and m.heldByObj~=m.marioObj then
m.usedObj=m.heldByObj
G.grabsRepaired=G.grabsRepaired+1
return"repaired"end
m.heldByObj=nil
m.usedObj=nil
if m.marioObj~=nil then m.marioObj.oInteractStatus=0 end
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
set_mario_action(m,ACT_FREEFALL or ACT_IDLE,0)G.grabsLetGo=G.grabsLetGo+1
return"let go"end
G.bodiesKept=0
local cv=nil
function G.keep_bodies(again)
local now=get_global_timer~=nil and get_global_timer()or nil
if not again and now~=nil and now==cv then return 0 end
cv=now
local kept=0
for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]
local fp=gNetworkPlayers[i]
local o=m~=nil and m.marioObj or nil
if o~=nil and o.activeFlags==0 and(i==0 or(fp~=nil and fp.connected))and(id_bhvMario==nil or OF.util.optional("obj_has_behavior_id",1,o,id_bhvMario)~=0)then
o.activeFlags=ACTIVE_FLAG_ACTIVE or 1
kept=kept+1
end
end
G.bodiesKept=G.bodiesKept+kept
return kept
end
G.cameraSettled=0
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil then return end
G.keep_bodies()G.let_go_grabbed(m)if m.playerIndex==0 and OF.util.asks(OF.util,"settle_camera_mode")and OF.util.settle_camera_mode()then
G.cameraSettled=G.cameraSettled+1
end
end,OF.ALL_SEATS)G.movesRefused=0
G.POS_MOST=1000000
local function av(v,fy,fz)return type(v)=="number"and v==v and v>=fy and v<=fz and math.floor(v)==v
end
local function ag(v,fB,fC)return v==nil or av(v,fB,fC)end
local function O(v)return type(v)=="number"and v==v and v>=-G.POS_MOST and v<=G.POS_MOST
end
local function aV(v)return v==nil or O(v)end
local function b1(v)return v==nil or type(v)=="string"end
function G.move_fields_ok(d2,d)if type(d)~="table"then return false end
if d2==G.PACKET_WARP then
return av(d.lvl,0,65535)and ag(d.area,0,255)and ag(d.act,0,255)elseif d2==G.PACKET_TP then
return av(d.tg,0,MAX_PLAYERS-1)elseif d2==G.PACKET_POS then
return av(d.lvl,0,65535)and av(d.area,0,255)and ag(d.act,0,255)and O(d.x)and O(d.y)and O(d.z)and aV(d.angle)elseif d2==G.PACKET_THINGS then
local ev=d.ox==nil and d.oy==nil and d.oz==nil
or(O(d.ox)and O(d.oy)and O(d.oz))return av(d.lvl,0,65535)and av(d.area,0,255)and ag(d.act,0,255)and O(d.x)and O(d.y)and O(d.z)and ev and ag(d.seed,0,2147483647)and aV(d.yaw)and aV(d.yr)and b1(d.sel)and b1(d.args)end
return true
end
local function aa()G.movesRefused=G.movesRefused+1
return false
end
G.DO_ARG_MOST=2147483648
G.DO_TEXT_MOST=256
function G.do_arg_ok(v)if v==nil or type(v)=="boolean"then return true end
if type(v)=="number"then return v==v and v>=-G.DO_ARG_MOST and v<=G.DO_ARG_MOST end
if type(v)=="string"then return#v<=G.DO_TEXT_MOST end
return false
end
function G.refuses_move(data)if data==nil then return false end
local ew=data.ofp==G.PACKET_TP or data.ofp==G.PACKET_POS
or data.ofp==G.PACKET_MOON or data.ofp==G.PACKET_CREDITS
or data.ofp==G.PACKET_TITLE
or(data.ofp==G.PACKET_WARP and data.lw~=nil)if not ew then return false end
return G.in_a_round(0)end
local function bQ(data)if data==nil or data.ofp==nil then return end
if data.ofp==G.PACKET_CHECKED then
if OF.util.is_host()then
local who=select(1,OF.util.asked_by(data))if who==nil or not G.do_budget(who)then return end
local ea=T~=nil and T[who]==true
bC(who)G.show_answer(data,nil,not ea)end
return
end
if data.ofp==G.PACKET_ASK then
if OF.util.is_host()then G.show_request(data)end
return
end
if data.ofp==G.PACKET_DO then
if not OF.util.is_host()then return end
local entry=G.ACTIONS[data.a]if entry==nil then return end
local aT,b2=OF.util.asked_by(data)if aT==nil then return end
if not G.do_budget(aT)then return end
local cq
if entry.setup==true then
cq=OF.perms.can_set_up(aT)else
cq=OF.perms.tier(aT)>=OF.perms.required(entry.perm,aT)end
if not cq then
if G.do_toast_due(aT)then
local ex=OF.perms.lock_says("f."..tostring(entry.perm))
OF.notify.send_to(b2,ex or"Your rank cannot do that.","bad",5)end
return
end
if not G.do_arg_ok(data.x)or not G.do_arg_ok(data.y)then
aa()return
end
local stamp=tonumber(data.t)G.claimStamp=(stamp~=nil and OF.finite(stamp))and stamp or nil
local e6,ok,why=pcall(OF.notify.acting,aT,entry.run,aT,data.x,data.y,data.z~=nil and U(data.z)or nil)G.claimStamp=nil
if not e6 then error(ok,0)end
if not ok and why~=nil and G.do_toast_due(aT)then
OF.notify.send_to(b2,why,"warn",4)end
return
end
if data.ofp==G.PACKET_SAY_ASK then
if not OF.util.is_host()then return end
local aZ,cU=OF.util.asked_by(data)if aZ==nil then return end
if not G.do_budget(aZ)then return end
if OF.perms.tier(aZ)<OF.perms.required("message",aZ)then
if G.do_toast_due(aZ)then
OF.notify.send_to(cU,"Your rank cannot do that.","bad",5)end
return
end
local bO=U(data.msg)if bO==""then return end
local bL=nil
if gNetworkPlayers[aZ]~=nil then bL=gNetworkPlayers[aZ].name end
if data.who==nil or data.who==""then
G.announce(bO,bL)else
local d3={}for piece in string.gmatch(tostring(data.who),"[^,]+")do
local index=tonumber(piece)if index~=nil then table.insert(d3,index)end
end
G.announce_to(d3,bO,bL)end
local fq=gNetworkPlayers[aZ]
OF.chatlog.add_system(
OF.lang.fill("showed the lobby: @",OF.util.plain(bO)),fq~=nil and fq.name or nil)return
end
if data.ofp==G.PACKET_WARP_ASK then
if not OF.util.is_host()then return end
local ap,aI=OF.util.asked_by(data)if ap==nil then return end
if not G.do_budget(ap)then return end
if data.rd~=nil then
local level=tonumber(data.lvl)if level==nil then return end
if not G.move_fields_ok(G.PACKET_WARP,{lvl=level,area=tonumber(data.area),act=tonumber(data.act)})then
aa()return
end
local moved,ey=G.lead_moves_round(ap,level,tonumber(data.area)or 1,tonumber(data.act)or 1)if not moved then
if G.do_toast_due(ap)then
OF.notify.send_to(aI,"@","bad",5,tostring(ey or"Refused."))end
end
return
end
if OF.perms.tier(ap)<OF.perms.required("warp_lobby",ap)then
if G.do_toast_due(ap)then
OF.notify.send_to(aI,"Your rank cannot do that.","bad",5)end
return
end
local fs=gNetworkPlayers[ap]
local who=fs~=nil and fs.name or nil
if data.u then
local ok,why=G.undo_warp()if not ok then
if G.do_toast_due(ap)then
OF.notify.send_to(aI,"@","bad",5,tostring(why or"Refused."))end
return
end
OF.chatlog.add_system(OF.lang.t("took the last lobby warp back"),who)aq(ap,OF.lang.t("took the last lobby warp back"))return
end
local level=tonumber(data.lvl)if level==nil then return end
if not G.move_fields_ok(G.PACKET_WARP,{lvl=level,area=tonumber(data.area),act=tonumber(data.act)})then
aa()return
end
local ok,why=G.warp_everyone(level,tonumber(data.area)or 1,tonumber(data.act)or 1)if not ok then
if G.do_toast_due(ap)then
OF.notify.send_to(aI,"@","bad",5,tostring(why or"Refused."))end
return
end
OF.chatlog.add_system(
OF.lang.fill("moved the lobby to @",OF.util.level_name(level)),who)aq(ap,
OF.lang.fill("moved the lobby to @",OF.util.level_name(level)))return
end
if data.ofp==G.PACKET_MOVE_ASK then
if not OF.util.is_host()then return end
local ai,al=OF.util.asked_by(data)if ai==nil then return end
if not G.do_budget(ai)then return end
if OF.perms.tier(ai)<OF.perms.required("teleport_other",ai)then
if G.do_toast_due(ai)then
OF.notify.send_to(al,"Your rank cannot do that.","bad",5)end
return
end
if data.a==G.MOVE_THINGS then
local tier=G.THINGS_TIER or(OF.TIER and OF.TIER.MOD)if tier~=nil and OF.perms.tier(ai)<tier then
if G.do_toast_due(ai)then
OF.notify.send_to(al,"Moving enemies and items is for Mod and up.","bad",5)end
return
end
local ez={}for _,key in ipairs(G.JOB_FIELDS)do ez[key]=data[key]end
if not G.move_fields_ok(G.PACKET_THINGS,ez)then aa()return end
local ok,why=G.run_things_job(ez)if not ok and G.do_toast_due(ai)then OF.notify.send_to(al,why,"bad",5)end
return
end
if data.a==G.MOVE_ONTO or data.a==G.MOVE_SPOT then
local asked={}for piece in string.gmatch(tostring(data.who or""),"[^,]+")do
asked[#asked+1]=tonumber(piece)end
local dH=G.group_move_locked(asked,data.tg)if dH~=nil then
if G.do_toast_due(ai)then
OF.notify.send_to(al,dH,"bad",5)end
return
end
end
local shape=nil
if data.a==G.MOVE_ONTO then shape=G.PACKET_TP
elseif data.a==G.MOVE_SPOT then shape=G.PACKET_POS
elseif data.a~=G.MOVE_MOON and data.a~=G.MOVE_CREDITS
and data.a~=G.MOVE_TITLE then shape=G.PACKET_WARP end
if shape~=nil and not G.move_fields_ok(shape,data)then aa()return end
if shape==G.PACKET_POS and G.too_far(data)then
if G.do_toast_due(ai)then OF.notify.send_to(al,G.TOO_FAR,"bad",5)end
return
end
local moved=0
for piece in string.gmatch(tostring(data.who or""),"[^,]+")do
local P=tonumber(piece)
local target=P~=nil
and OF.util.local_from_global(P)or nil
if dI(ai,target)and P~=data.tg then
if data.a==G.MOVE_MOON then
G.moon_player(P)elseif data.a==G.MOVE_CREDITS then
G.credits_player(P)elseif data.a==G.MOVE_TITLE then
G.title_player(P)elseif data.a==G.MOVE_ONTO then
G.summon_player(P,data.tg)elseif data.a==G.MOVE_SPOT then
G.send_to_position(P,{level=data.lvl,area=data.area,act=data.act,x=data.x,y=data.y,z=data.z,angle=data.angle,})else
G.warp_player(P,data.lvl,data.area,data.act)end
moved=moved+1
end
end
if moved>0 then
local ft=gNetworkPlayers[ai]
OF.chatlog.add_system(
OF.lang.fill("moved @ player(s)",moved),ft~=nil and ft.name or nil)aq(ai,OF.lang.fill("moved @ player(s)",moved))end
return
end
if not OF.util.from_host_effect(data)then return end
if data.ofp==G.PACKET_ECHO then
G.take_echo(data)return
end
if data.ofp==G.PACKET_CHECK then
aU()return
end
if G.refuses_move(data)then return end
if not G.move_fields_ok(data.ofp,data)then aa()return end
if(data.ofp==G.PACKET_WARP or data.ofp==G.PACKET_TP or data.ofp==G.PACKET_POS
or data.ofp==G.PACKET_MOON or data.ofp==G.PACKET_CREDITS or data.ofp==G.PACKET_TITLE)and OF.util.asks(OF.cabinet,"door")and not OF.cabinet.door(data.ofp)then
return
end
if data.ofp==G.PACKET_WARP then
if data.rf==1 and OF.util.asks(OF.gamemodes,"note_field_warp")then
OF.gamemodes.note_field_warp(data.lvl)end
if(data.rf==1 or data.rl==1)and OF.util.asks(OF.groups,"expect_entry")and OF.groups.expect_entry(data.lvl,data.area,data.act,data.rl==1 and"late"or"field",data.rk==1 and OF.groups.RUN or OF.groups.MODE)then
return
end
G.warp_to(data.lvl,data.area,data.act)if OF.util.asks(OF.notify,"show")then
OF.notify.show("The lobby moved to @","info",4,
OF.util.level_name(data.lvl))end
elseif data.ofp==G.PACKET_TP then
G.teleport_to(data.tg)elseif data.ofp==G.PACKET_THINGS then
G.things_local(data)elseif data.ofp==G.PACKET_POS then
G.teleport_to_position({level=data.lvl,area=data.area,act=data.act,x=data.x,y=data.y,z=data.z,angle=data.angle,})elseif data.ofp==G.PACKET_MOON then
G.moon_local()elseif data.ofp==G.PACKET_CREDITS then
G.credits_local()elseif data.ofp==G.PACKET_TITLE then
G.title_local()elseif data.ofp==G.PACKET_ANNOUNCE then
OF.welcome.show_banner(ay(U(data.msg)),cp(data.by),true)end
end
hook_event(HOOK_ON_PACKET_RECEIVE,bQ)hook_event(HOOK_UPDATE,function()G.tp_update()G.roll_update()G.lead_update()end)
