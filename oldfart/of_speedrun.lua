OF=OF or{}
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}table.insert(OF.SLOT_NEEDS,function()return{E_MODEL_KOOPA_WITH_SHELL}end)
OF.speedrun=OF.speedrun or{}
local G=OF.speedrun
local function ae()if clock_elapsed_f64~=nil then return clock_elapsed_f64()end
return clock_elapsed()end
G.now_s=ae
G.OFF=0
G.COUNTDOWN=1
G.ACTIVE=2
G.RESULTS=3
G.PACKET_ASK="raceask"G.MODE_LEVEL="level"G.MODE_STAR="star"G.MODE_STARS="stars"G.STAR_TARGETS={{stars=0,name="0 Star",main=true,blurb="no stars at all - straight to Bowser in the Sky"},{stars=1,name="1 Star",main=true,blurb="the one star is Bowser's sub in Dire, Dire Docks - every star door skipped"},{stars=16,name="16 Star",main=true,blurb="the classic any% - the MIPS clip, and a BLJ up the endless stairs"},{stars=70,name="70 Star",main=true,blurb="what the endless stairs ask for without a trick"},{stars=120,name="120 Star",main=true,blurb="every star in the game, and then Bowser"},{stars=31,name="31 Star",blurb="what a full run asked for before the shortcut to sixteen"},{stars=50,name="50 Star",blurb="the long way through the castle, run for its own sake"},}
local ai=3
local dC=20
local br=ai*30
G.SCREEN_WAIT=8
G.timer=0
G.TIME_MOST=30*60*60*24
G.startedAt=nil
G.finished=false
G.lastPbBeaten=false
G.countSaid=false
G.lastBest=nil
G.raceAt=nil
local ab=false
G.LATE={[G.MODE_LEVEL]={join="watch",why="The race is one level and one clock, started before they ".."arrived. There is no shorter way in and no line to put them ".."on."},[G.MODE_STAR]={join="watch",why="One named star, and the whole race is how long it took to ".."reach it. Somebody who walks in beside it has the shortest ".."route in the room to a star everybody else ran for."},[G.MODE_STARS]={join="watch",why="A category is a count and then Bowser, and the count is kept ".."per runner from the countdown. An arrival starts on nought ".."with less of the race left to reach the target in, which is ".."not a race they can win and not one they can lose fairly."},}
function G.refuses_latecomers(mode)
local row=G.LATE[mode or G.mode()]return row==nil or row.join~="play"end
local b5=false
local function a6()if G.raceAt==nil then return nil end
local seconds=ae()-G.raceAt
if seconds<0 then seconds=0 end
return math.floor(seconds*30+0.5)end
G.ORIGIN_SHIFT_MOST=30
local function az(frames)if G.raceAt==nil then return false end
if type(frames)~="number"or frames<0 then return false end
local iQ=ae()-frames/30-G.host_one_way()if iQ>=G.raceAt then return false end
if not(G.raceAt-iQ<=G.ORIGIN_SHIFT_MOST)then return false end
G.raceAt=iQ
return true
end
G.settle_race_origin=az
local bk=false
local aR=false
local cS=nil
local dd=0
local function aS()cS=ae()dd=0
end
local function cl()if cS==nil then return 0 end
local seconds=ae()-cS
if seconds<0 then return 0 end
return seconds
end
G.WORD_KEYS={ofRunState=true,ofRunTeamTime=true,ofRunElapsed=true}G.PACKET_WORD="runword"G.heard=G.heard or{}
function G.word(key)
local h=G.heard[key]if h~=nil and not OF.util.is_host()then return h.v end
return gGlobalSyncTable[key]end
function G.say_word(key,value)
OF.util.publish(key,value)if value==""then value=nil end
if OF.util.is_host()then
OF.groups.send("RUN",{ofp=G.PACKET_WORD,k=key,v=value})
OF.groups.send("FREE",{ofp=G.PACKET_WORD,k=key,v=value})end
end
local function J()return G.word("ofRunState")or G.OFF
end
function G.is_running()return J()~=G.OFF
end
G.state=J
function G.run_level_act()
local level,hS=gGlobalSyncTable.ofRunLevel,gGlobalSyncTable.ofRunAct
if type(level)~="number"or level~=level then level=0 end
if type(hS)~="number"or hS~=hS then hS=0 end
return level,hS
end
function G.row_time(gL)
local row=gPlayerSyncTable[gL]
local time=row~=nil and row.ofRunTime or 0
if type(time)~="number"or time~=time then return 0 end
return time
end
G.PACKET_GO="rungo"G.GO_LEAD_FRAMES=12
G.GO_LEAD_CAP=0.15
G.goClock=nil
local function cm()if network_local_index_from_global==nil or gNetworkPlayers==nil then return nil end
local cq=network_local_index_from_global(0)if type(cq)~="number"or cq<=0 then return nil end
local ot=gNetworkPlayers[cq]
local iR=ot~=nil and tonumber(ot.ping)or nil
if iR==nil or iR<0 then return nil end
return iR
end
G.PING_WINDOW=10
G.pingLow={}
function G.sample_host_ping(de,at)de=de or cm()if de==nil then return nil end
at=at or ae()
local eW=math.floor(at)
local kW=eW%G.PING_WINDOW+1
local dD=G.pingLow[kW]if dD==nil or dD.second~=eW then
G.pingLow[kW]={second=eW,low=de}elseif de<dD.low then
dD.low=de
end
return de
end
function G.host_ping_floor(at)
local kX=math.floor(at or ae())
local low=nil
for _,eX in pairs(G.pingLow)do
if kX-eX.second<G.PING_WINDOW and(low==nil or eX.low<low)then
low=eX.low
end
end
return low
end
function G.host_one_way()
local ee=G.host_ping_floor()
local now=cm()if ee==nil or(now~=nil and now<ee)then ee=now end
if ee==nil or ee<0 then return 0 end
return math.min(ee/2000,G.GO_LEAD_CAP)end
G.GO_SLACK=0.5/30
function G.gun_gone()return G.goClock~=nil and ae()>=G.goClock-G.GO_SLACK
end
function G.hear_go(data)if not OF.util.from_host(data)then return false end
if J()~=G.COUNTDOWN then return false end
if G.goClock~=nil then return false end
local frames=math.max(0,math.min(90,data.f))G.goClock=ae()+frames/30-G.host_one_way()return true
end
OF.packet_kind(G.PACKET_GO,{fields={f="int"}},G.hear_go)G.GRANTS={speedo=1,still=1}
function G.grants(key)
local kY=G.GRANTS[key]if kY==nil then return nil end
local current=J()if current~=G.COUNTDOWN and current~=G.ACTIVE
and current~=G.RESULTS then
return nil
end
if G.run_excluded(0)then return nil end
if not G.in_this_run()then return nil end
local ou=OF.groups
if ou~=nil and type(ou.in_run)=="function"and not ou.in_run()and(current~=G.COUNTDOWN or ou.has_list(ou.RUN))then return nil end
return kY
end
function G.mode()return gGlobalSyncTable.ofRunMode or G.MODE_LEVEL
end
function G.format_time(frames)if frames==nil or frames<=0 then return"--:--.--"end
local bM=math.floor(frames*100/30)
local kC=math.floor(bM/6000)
local seconds=math.floor(bM/100)%60
local kZ=bM%100
return string.format("%.0f:%02.0f.%02.0f",kC,seconds,kZ)end
function G.gap_text(frames)frames=math.abs(math.floor(tonumber(frames)or 0))
local bN=math.floor(frames*100/30)if bN<6000 then
return string.format("%.0f.%02.0f",math.floor(bN/100),bN%100)end
return G.format_time(frames)end
local function gM(mode,iS,hT,target)
local tag=G.opts_tag(mode)if mode==G.MODE_STARS then
return"s"..tostring(math.floor(tonumber(target)or 0))..tag
end
local key=G.level_key(iS)if hT~=nil then key=key.."_"..tostring(hT)end
return key..tag
end
G.slot=gM
function G.level_key(eY)
local n=tonumber(eY)or 0
local function dE(text)
local out=string.lower(tostring(text or""))out=string.gsub(out,"[^%w]","")return string.sub(out,1,24)end
if OF.romhack~=nil and type(OF.romhack.level_name)=="function"then
local eZ=OF.romhack.level_name(n)if type(eZ)=="string"and dE(eZ)~=""then return"h"..dE(eZ)end
end
if n>=(LEVEL_COUNT or 39)and smlua_level_util_get_info~=nil then
local ok,iT=pcall(smlua_level_util_get_info,math.floor(n))if ok and iT~=nil then
local name=iT.shortName
if name==nil or name==""then name=iT.fullName end
if name~=nil and dE(name)~=""then return"c"..dE(name)end
end
end
return tostring(eY)end
function G.slot_label(mode,e_,hU,target)
local text
if mode==G.MODE_STARS then
text=tostring(math.floor(tonumber(target)or 0)).." Star"else
text=OF.util.concealed_level_name~=nil and OF.util.concealed_level_name(e_)or OF.util.level_name(e_)if hU~=nil then text=text.." #"..tostring(hU)end
end
if G.opts_tag(mode)~=""then text=text.." (house rules)"end
return text
end
local function hV(mode,iU,k_,target)return gM(mode,iU,k_,target)end
G.sessionBests=G.sessionBests or{}
function G.personal_best(iV,k0,mode,target)
local best=G.sessionBests[hV(mode,iV,k0,target)]if best==nil or best<=0 then return nil end
return best
end
function G.current_best()
local mode=G.mode()
local hW=nil
if mode==G.MODE_STAR then hW=gGlobalSyncTable.ofRunAct end
return G.personal_best(gGlobalSyncTable.ofRunLevel or 0,hW,mode,G.star_target())end
function G.current_slot()
local mode=G.mode()
local hX=nil
if mode==G.MODE_STAR then hX=gGlobalSyncTable.ofRunAct end
return gM(mode,gGlobalSyncTable.ofRunLevel or 0,hX,G.star_target())end
function G.current_label()
local mode=G.mode()
local hY=nil
if mode==G.MODE_STAR then hY=gGlobalSyncTable.ofRunAct end
return G.slot_label(mode,gGlobalSyncTable.ofRunLevel or 0,hY,G.star_target())end
local function cr(frames)
local mode=G.mode()
local hZ=nil
if mode==G.MODE_STAR then hZ=gGlobalSyncTable.ofRunAct end
frames=math.floor(tonumber(frames)or 0)if frames<=0 then return end
G.sessionBests[hV(mode,gGlobalSyncTable.ofRunLevel or 0,hZ,G.star_target())]=frames
end
local fP=16
function G.record_key(mode,iW,k1,target)return gM(mode,iW,k1,target)end
G.sessionRecords=G.sessionRecords or{}
function G.packed_record(key)
local cs=G.sessionRecords[key]
local kept=OF.records~=nil and OF.util.is_host()and OF.records.ready(false)and OF.records.best("r."..tostring(key))or nil
if kept~=nil and(cs==nil or(cs.time or 0)<=0 or kept.v<cs.time)then
cs={time=math.floor(kept.v),name=kept.name}end
if cs==nil or(cs.time or 0)<=0 then return""end
local name=cs.name or""if name==""then name="somebody"end
return tostring(cs.time).."|"..name
end
do
local dF,dG=nil,nil
function G.published_record()
local bT=gGlobalSyncTable.ofRunRecord
if bT==nil or bT==""then return nil end
if bT==dF then return dG end
local read=nil
if type(bT)=="string"then
local frames,name=string.match(bT,"^(%d+)|(.*)$")frames=tonumber(frames)if frames~=nil and frames>0 then
read={time=frames,name=OF.util.name_safe(name)}end
end
dF,dG=bT,read
return read
end
end
function G.row_owner(entry)if entry==nil then return nil,"-"end
if entry.side~=nil and G.is_team_run()then return"side"..tostring(entry.side),"-"end
local g=entry.globalIndex
local who,e0=entry.who,entry.char
if entry.departed~=true then
who=who or(g~=nil and G.finisherId[g]or nil)e0=e0 or(g~=nil and G.finisherChar[g]or nil)end
if who==nil and entry.localIndex~=nil then who=OF.util.player_id(entry.localIndex)end
if e0==nil and entry.localIndex~=nil and OF.records~=nil then
e0=OF.records.char_of(entry.localIndex)end
return who,e0 or"-"end
local function fQ(entry,jR)if not OF.util.is_host()then return nil end
local mode=G.mode()
local e1=nil
if mode==G.MODE_STAR then e1=gGlobalSyncTable.ofRunAct end
local key=G.record_key(mode,gGlobalSyncTable.ofRunLevel or 0,e1,G.star_target())
local k2=G.sessionRecords[key]
local aM=k2~=nil and(k2.time or 0)or 0
local kept=OF.util.asks(OF.records,"ready")and OF.records.ready(false)and OF.records.best("r."..key)or nil
if kept~=nil and(aM<=0 or kept.v<aM)then aM=kept.v end
if jR~=nil and OF.records~=nil then
OF.records.offer_board(key,G.slot_label(mode,gGlobalSyncTable.ofRunLevel or 0,e1,G.star_target()),jR,G.row_owner)end
if entry==nil or(entry.time or 0)<=0 then return nil end
if aM>0 and entry.time>=aM then return nil end
local name=OF.util.name_safe(entry.name or"")if entry.side~=nil and G.is_team_run()then
name=OF.lang.fill("@ team",G.side_name(entry.side))end
name=string.gsub(name,"|","/")name=OF.util.display_name(name,fP)if name==""then name="somebody"end
G.sessionRecords[key]={time=math.floor(entry.time),name=OF.util.storage_value(name)}
OF.util.publish("ofRunRecord",G.packed_record(key))return name,aM>0 and aM or nil
end
G.KIND_MODE="mode"G.KIND_RUN="run"
function G.kind_now()
local modes=OF.gamemodes
if modes~=nil and type(modes.state)=="function"and modes.state()~=modes.OFF then
return G.KIND_MODE
end
if J()~=G.OFF then return G.KIND_RUN end
return G.KIND_MODE
end
function G.row_key(kind)if kind==G.KIND_RUN then return"ofNoRun"end
return"ofNoRace"end
function G.chose_out(gN,kind)
local s=gPlayerSyncTable[gN]if s==nil then return false end
if kind==nil then return s.ofNoRace==true or s.ofNoRun==true end
return s[G.row_key(kind)]==true
end
function G.muted_out(gO)
local _=gO
return false
end
function G.is_excluded(b6,kind)if gPlayerSyncTable[b6]==nil then return false end
return G.chose_out(b6,kind or G.kind_now())or G.muted_out(b6)end
function G.run_excluded(gP)return G.is_excluded(gP,G.KIND_RUN)end
G.MUTED_WHY="Muted players do not take part in rounds or runs."G.TOLD={mode={selfOut="You are sitting game modes out",selfIn="You are joining game modes again",otherOut="A moderator excused you from game modes",otherIn="You are back in the game modes"},run={selfOut="You are sitting speedruns out",selfIn="You are joining speedruns again",otherOut="A moderator excused you from speedruns",otherIn="You are back in the speedruns"},both={selfOut="You are sitting game modes and speedruns out",selfIn="You are joining game modes and speedruns again",otherOut="A moderator excused you from game modes and speedruns",otherIn="You are back in the game modes and speedruns"},}
function G.keys_of(kind)if kind==G.KIND_MODE or kind==G.KIND_RUN then
return{G.row_key(kind)}end
return{"ofNoRace","ofNoRun"}end
local function dH(key,value)if key=="ofNoRun"then
OF.util.publish_row(0,"ofNoRun",value)else
OF.util.publish_row(0,"ofNoRace",value)end
G.forget_places()end
local function gQ(kind)return G.TOLD[kind]or G.TOLD.both
end
local function ey(kind)if kind==G.KIND_MODE then return"m"end
if kind==G.KIND_RUN then return"r"end
return nil
end
function G.kind_of_code(code)if code=="m"then return G.KIND_MODE end
if code=="r"then return G.KIND_RUN end
return nil
end
function G.set_excluded(aT,value,kind)if aT~=0 and not OF.perms.can("speedrun")then return false end
if G.muted_out(aT)then return false,G.MUTED_WHY end
if aT==0 then
for _,key in ipairs(G.keys_of(kind))do
dH(key,value)end
if value then
OF.notify.show(gQ(kind).selfOut,"info")else
OF.notify.show(gQ(kind).selfIn,"good")end
return true
end
local bO=network_global_index_from_local(aT)if not OF.util.is_host()then
OF.util.send_to_host({ofp=G.PACKET_ASK,who=bO,out=value and 1 or 0,k=ey(kind),})return true
end
if not OF.util.send_to_player(aT,{ofp=G.PACKET_SET,out=value and 1 or 0,k=ey(kind),})then
return false,"They are not here to tell."end
if value then
OF.notify.send_to(bO,gQ(kind).otherOut,"info")else
OF.notify.send_to(bO,gQ(kind).otherIn,"info")end
return true
end
local function aU()
local list={}for _,entry in ipairs(OF.util.connected_players())do
if OF.util.can_play(entry.localIndex,G.KIND_RUN)then
table.insert(list,entry)end
end
return list
end
function G.races_on(e2)if type(e2)~="number"then return false end
for _,entry in ipairs(OF.LEVELS or{})do
if entry.level==e2 and entry.custom~=true then return true end
end
return false
end
G.KEY_ONLY_LEVELS={[LEVEL_BOWSER_1 or-1]=true,[LEVEL_BOWSER_2 or-2]=true,[LEVEL_BOWSER_3 or-3]=true}
function G.door_offers(e3,kind)if not G.races_on(e3)then return false end
if kind=="star"and G.KEY_ONLY_LEVELS[e3]then return false end
return true
end
function G.held_by_vote()if not(OF.util.asks(OF.mapvote,"running")and OF.mapvote.running())then return 0 end
local iX=0
for i=0,MAX_PLAYERS-1 do
local ov=gNetworkPlayers[i]if ov~=nil and ov.connected
and not G.is_excluded(i,G.KIND_MODE)and not G.is_excluded(i,G.KIND_RUN)then
iX=iX+1
end
end
return iX
end
function G.lock_key(mode,iY,target)if not OF.util.asks(OF.locks,"run_key")then return nil end
return OF.locks.run_key(mode,iY,target)end
function G.locked(mode,iZ,target)return OF.perms.lock_says(G.lock_key(mode,iZ,target))end
function G.lock_door(key,built)if built==nil or not OF.perms.locked(key)then return built end
return OF.panel.locked_row(built.text,key)end
local function begin(mode,bs,mT,h_,title,target,bl)if not OF.perms.can("run_start")then
return false,"Your rank cannot do that.","run_start"end
local h0=G.locked(mode,bs,target)if h0~=nil then return false,h0 end
local h1=OF.util.asks(OF.romhack,"pinned_refusal")and OF.romhack.pinned_refusal(nil,bs)or nil
if h1~=nil then return false,h1 end
if not G.races_on(bs)then
return false,"Races are run on the game's own levels."end
if not OF.util.is_host()then
return false,"Only the host can start a race."end
local current=J()if current==G.COUNTDOWN or current==G.ACTIVE then
return false,"A race is already going. Stop it first."end
if#aU()==0 then
if G.held_by_vote()>0 then
return false,"The lobby is voting for the map - its players are held for that round."end
return false,"Nobody is free to run - everybody sits runs out or plays a round."end
OF.util.publish("ofRunMode",mode)
OF.util.publish("ofRunLevel",bs)
OF.util.publish("ofRunAct",h_)
OF.util.publish("ofRunStars",math.floor(tonumber(target)or 0))
OF.util.publish("ofRunTitle",title)
local sides=0
if mode==G.MODE_STARS then sides=G.opt("teams")end
G.deal_sides(sides>=2 and sides or 0,aU())
local ez=0
local dI=G.rando_pick()if dI>0 then ez=math.random(1000,9999)end
OF.util.publish(G.RANDO_KINDS_KEY,dI)
OF.util.publish(G.RANDO_KEY,ez)G.dealing=true
OF.util.publish("ofRunRecord",G.packed_record(G.record_key(mode,bs,(mode==G.MODE_STAR)and h_ or nil,target)))G.dealing=false
G.say_word("ofRunElapsed",0)
OF.util.publish("ofRunLine",",")if OF.util.asks(OF.transition,"begin")then
OF.transition.begin("run start","Starting",G.run_name())end
if OF.util.asks(OF.groups,"enter")then OF.groups.enter(OF.groups.RUN,aU())end
G.say_word("ofRunState",G.COUNTDOWN)aS()if bl~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(bl,
OF.lang.fill("started a race: @",title))end
OF.actionlog.by_hand(OF.util.presser(bl),
OF.lang.fill("started a race: @",title))G.runStarter=nil
if OF.util.asks(OF.net,"pick_lead")then
local gR=OF.net.pick_lead(bl,G.run_may_lead)if gR~=nil and gNetworkPlayers[gR]~=nil then
G.runStarter=gNetworkPlayers[gR].globalIndex
end
local kD=OF.util.asks(OF.net,"a_round_on")and OF.net.a_round_on()if not kD then OF.net.set_round_lead(gR)end
end
return true
end
function G.star_frozen()return J()==G.COUNTDOWN and OF.util.can_play(0,G.KIND_RUN)and not G.gun_gone()end
function G.run_may_lead(k3)if type(k3)~="number"or k3<0 or k3>=MAX_PLAYERS then return false end
local ow=gNetworkPlayers[k3]if ow==nil or not ow.connected then return false end
return OF.net.leaves_behind(k3,G.KIND_RUN)==nil
end
function G.starter_local()if G.runStarter==nil or J()==G.OFF then return nil end
local ox=OF.util.local_from_global(G.runStarter)if ox==nil then return nil end
return ox
end
function G.is_key_stage(df)return df==LEVEL_BITDW or df==LEVEL_BITFS
or df==LEVEL_BITS
end
function G.is_arena(dg)return dg==LEVEL_BOWSER_1 or dg==LEVEL_BOWSER_2
or dg==LEVEL_BOWSER_3
end
function G.ends_here(e4)return e4==LEVEL_BITS or e4==LEVEL_BOWSER_3
end
function G.group_world_act(level,gS)
local kV=OF.groups
if kV==nil or type(kV.mine)~="function"or kV.mine()~=kV.RUN then return nil end
local me=gNetworkPlayers[0]if level==nil and me~=nil then level=me.currLevelNum end
local v=kV.vanilla_of(tonumber(level))
local kind=kV.kind_of(v)if kind=="none"then return nil end
if gS and kind~="course"and kind~="secret"then return nil end
local bU=1
if kind=="course"then
bU=0
if me~=nil and kV.vanilla_of(me.currLevelNum)==v then
bU=kV.content_act(me.currActNum,v)end
if bU<1 then bU=kV.entry_act(v,kV.RUN)end
end
local target,mU=kV.world_for(v,bU,kV.RUN,0)if target==nil or type(mU)~="number"then return nil end
return mU
end
local function ax(level)
local world=G.group_world_act(level)if world~=nil then return world end
if not OF.util.asks(OF.course,"instance_act")then return nil end
return OF.course.instance_act(network_global_index_from_local(0))end
local eJ=7
function G.is_coin_run()if G.mode()~=G.MODE_STAR then return false end
if(gGlobalSyncTable.ofRunAct or 0)~=eJ then return false end
local course=OF.util.course_of_level(gGlobalSyncTable.ofRunLevel or 0)return type(course)=="number"and course>=1 and course<=15
end
local X=nil
local h2=8
local bP,bt=nil,0
local dh=300
local ah=0
function G.forget_red_coin_star()X=nil
ah=0
bP,bt=nil,0
end
function G.is_red_coin_run()return X~=nil
end
function G.red_coin_star()return X
end
local function ef()
local level,eA=G.run_level_act()if X~=nil then
if X.level~=level or X.act~=eA then
G.forget_red_coin_star()end
return
end
local phase=J()if phase~=G.COUNTDOWN and phase~=G.ACTIVE then return end
local mode=G.mode()if mode~=G.MODE_STAR and mode~=G.MODE_LEVEL then return end
if eA<1 or eA>6 then return end
local me=gNetworkPlayers[0]if me==nil or me.currLevelNum~=level then return end
if me.currActNum~=eA and OF.groups.content_act(me.currActNum,level)~=eA then
return
end
local room=level*4096+(me.currAreaIndex or 0)*64+eA
if bP~=room then bP,bt=room,0 end
if bt>=h2 then return end
bt=bt+1
local object=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvHiddenRedCoinStar)
local gT=0
while object~=nil and gT<64 do
gT=gT+1
if(OF.util.star_act_index(object)or-1)+1==eA then
X={level=level,act=eA,area=me.currAreaIndex,x=object.oPosX,y=object.oPosY,z=object.oPosZ,params=object.oBehParams or 0,}return
end
object=OF.util.optional("obj_get_next_with_same_behavior_id",nil,object)end
end
local function bC(star)
local coin=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvRedCoin)
local taken=0
while coin~=nil and taken<64 do
coin.parentObj=star
taken=taken+1
coin=OF.util.optional("obj_get_next_with_same_behavior_id",nil,coin)end
return taken
end
function G.red_coin_tick()if ah<=0 then return nil end
if X==nil then return nil end
local phase=J()if phase~=G.COUNTDOWN and phase~=G.ACTIVE then return nil end
if not OF.util.can_play(0,G.KIND_RUN)then return nil end
if OF.groups.mine()~=OF.groups.FREE then ah=0 return nil end
local me=gNetworkPlayers[0]if me==nil or me.currLevelNum~=X.level then return nil end
if me.currAreaIndex~=X.area then return nil end
local mine=ax()if mine==nil or me.currActNum~=mine then return nil end
ah=ah-1
if OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvHiddenRedCoinStar)~=nil then
ah=0
return nil
end
local star=OF.util.optional("spawn_sync_object",nil,id_bhvHiddenRedCoinStar,E_MODEL_NONE,X.x,X.y,X.z,
OF.util.spawn_setup(function(o)o.oBehParams=X.params
end))if star==nil then
if ah<=0 then
G.refuse_copy(X.level)
OF.net.warp_local(X.level,X.area,X.act,nil,
OF.lang.t("Could not get you red coins of your own."))G.note("The course stays shared - no red coins of your own","warn")return false
end
return nil
end
ah=0
return bC(star)end
local fR=8
local bb,aV=nil,0
local N=nil
local ct=300
local U=0
local bV=KOOPA_BP_KOOPA_THE_QUICK_BASE or 2
function G.forget_koopa_racer()N=nil
U=0
bb,aV=nil,0
end
function G.is_koopa_run()return N~=nil
end
function G.koopa_racer()return N
end
local function bW()
local object=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvKoopa)
local gU=0
while object~=nil and gU<64 do
gU=gU+1
local e5=object.oKoopaMovementType
if type(e5)=="number"and e5>=bV then
return object
end
object=OF.util.optional("obj_get_next_with_same_behavior_id",nil,object)end
return nil
end
local function c_()
local level,e6=G.run_level_act()if N~=nil then
if N.level~=level or N.act~=e6 then
G.forget_koopa_racer()end
return
end
local phase=J()if phase~=G.COUNTDOWN and phase~=G.ACTIVE then return end
local mode=G.mode()if mode~=G.MODE_STAR and mode~=G.MODE_LEVEL then return end
if e6<1 or e6>6 then return end
local me=gNetworkPlayers[0]if me==nil or me.currLevelNum~=level then return end
if me.currActNum~=e6 and OF.groups.content_act(me.currActNum,level)~=e6 then
return
end
local room=level*4096+(me.currAreaIndex or 0)*64+e6
if bb~=room then bb,aV=room,0 end
if aV>=fR then return end
aV=aV+1
local racer=bW()if racer==nil then return end
local a3=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvKoopaRaceEndpoint)if a3==nil then return end
N={level=level,act=e6,area=me.currAreaIndex,x=racer.oPosX,y=racer.oPosY,z=racer.oPosZ,params=racer.oBehParams or 0,params2=racer.oBehParams2ndByte or 0,movement=racer.oKoopaMovementType or bV,flagX=a3.oPosX,flagY=a3.oPosY,flagZ=a3.oPosZ,flagParams=a3.oBehParams or 0,flagParams2=a3.oBehParams2ndByte or 0,}end
function G.koopa_tick()if U<=0 then return nil end
if N==nil then return nil end
local phase=J()if phase~=G.COUNTDOWN and phase~=G.ACTIVE then return nil end
if not OF.util.can_play(0,G.KIND_RUN)then return nil end
if OF.groups.mine()~=OF.groups.FREE then U=0 return nil end
local me=gNetworkPlayers[0]if me==nil or me.currLevelNum~=N.level then return nil end
if me.currAreaIndex~=N.area then return nil end
local mine=ax()if mine==nil or me.currActNum~=mine then return nil end
U=U-1
if bW()~=nil then
U=0
return nil
end
local b7=id_bhvKoopaRaceEndpoint
if b7==nil then
U=0
return false
end
local i_=OF.util.optional("obj_get_first_with_behavior_id",nil,b7)if i_==nil then
i_=OF.util.optional("spawn_sync_object",nil,b7,E_MODEL_NONE,N.flagX,N.flagY,N.flagZ,
OF.util.spawn_setup(function(o)o.oBehParams=N.flagParams
o.oBehParams2ndByte=N.flagParams2
end))end
local racer=nil
if i_~=nil then
racer=OF.slots.spawn_sync(id_bhvKoopa,E_MODEL_KOOPA_WITH_SHELL,N.x,N.y,N.z,
function(o)o.oBehParams=N.params
o.oBehParams2ndByte=N.params2
o.oKoopaMovementType=N.movement
end,true)end
if racer==nil then
if U<=0 then
G.refuse_copy(N.level)
OF.net.warp_local(N.level,N.area,N.act,nil,
OF.lang.t("Could not get you a Koopa of your own."))G.note("The course stays shared - no Koopa of your own","warn")return false
end
return nil
end
U=0
return racer
end
G.ACT_WRAP=32
function G.is_first_star_run()if G.mode()~=G.MODE_LEVEL then return false end
local level=gGlobalSyncTable.ofRunLevel or 0
if G.is_key_stage(level)then return false end
local course=OF.util.course_of_level(level)return type(course)=="number"and course>=1 and course<=15
end
G.ACT_WIRE_MAX=255
G.CREDITS_ACT=99
G.FIRST_PRIVATE_ACT=7
G.COPIES=false
G.PRIVATE_STARS={[LEVEL_BOB or-1]={[1]="King Bob-omb",[2]="Koopa the Quick"},[LEVEL_WF or-1]={[1]="King Whomp"},[LEVEL_LLL or-1]={[1]="Big Bully",[2]="Bully the Bullies"},[LEVEL_SL or-1]={[2]="Chill Bully"},[LEVEL_SSL or-1]={[4]="Eyerok"},[LEVEL_THI or-1]={[3]="Koopa the Quick",[6]="Wiggler"},[LEVEL_BBH or-1]={[1]="Big Boo",[2]="Big Boo",[5]="Big Boo"},[LEVEL_CCM or-1]={[3]="the racing penguin"},}
function G.private_star(level,kE)
local f8=G.PRIVATE_STARS[level]if f8==nil then return nil end
return f8[kE]end
G.ROUND_FAMILY=7
function G.copy_families(base)
local list={}
local k=1
while base+G.ACT_WRAP*k<=G.ACT_WIRE_MAX do
if base+G.ACT_WRAP*k~=G.CREDITS_ACT
and k~=G.ROUND_FAMILY then
list[#list+1]=k
end
k=k+1
end
return list
end
function G.wrapped_act(base,fS)base=math.floor(tonumber(base)or 1)if base<1 or base>=G.ACT_WRAP then base=1 end
local index=math.floor(tonumber(fS)or 0)if index<0 then index=0 end
local families=G.copy_families(base)return base+G.ACT_WRAP*families[(index%#families)+1]end
local function aL(level)return OF.groups.kind_of(level)=="course"end
local function k4(level)return OF.groups.is_hub(level)end
G.SHARED_MISSIONS={[LEVEL_WF or-1]={[2]="the tower and its cannon have no model a Lua spawn can draw",[3]="the tower and its cannon have no model a Lua spawn can draw",[4]="the tower and its cannon have no model a Lua spawn can draw",[5]="the tower and its cannon have no model a Lua spawn can draw",[6]="the tower and its cannon have no model a Lua spawn can draw",},[LEVEL_CCM or-1]={[5]="the snowman's body has no model a Lua spawn can draw",},}
function G.mission_shared(level,oy)
local f9=G.SHARED_MISSIONS[level]if f9==nil then return nil end
return f9[oy]end
local cu={}
function G.mission_act(level,oz)
local mode=G.mode()if level==(gGlobalSyncTable.ofRunLevel or 0)and(mode==G.MODE_STAR or mode==G.MODE_LEVEL)then
local gV=math.floor(tonumber(gGlobalSyncTable.ofRunAct)or 1)if gV<1 then gV=1 end
return gV
end
local here=math.floor(tonumber(oz)or 0)if here>=1 and here<=6 then return here end
if here>6 and OF.util.asks(OF.groups,"content_act")and OF.groups.mine()~=OF.groups.FREE then
local ga=OF.groups.content_act(here,level)if ga>=1 then return ga end
end
if here>G.ACT_WRAP and here<=G.ACT_WIRE_MAX then
local eg=here%G.ACT_WRAP
if eg>=1 and eg<=6 then return eg end
end
return cu[level]or 1
end
function G.note_mission()
local me=gNetworkPlayers[0]if me==nil or not aL(me.currLevelNum)then return end
local jS=me.currActNum
if type(jS)=="number"and jS>=1 and jS<=6 then
cu[me.currLevelNum]=jS
end
end
function G.forget_missions()cu={}end
local bd={}
function G.refuse_copy(level)if level~=nil then bd[level]=true end
end
function G.forget_refused_copies()bd={}end
function G.copy_act(level,mV,c1)if level==nil or level==0 or k4(level)then return nil end
if OF.util.asks(OF.groups,"mine")and OF.groups.mine()~=OF.groups.FREE then
if OF.groups.mine()~=OF.groups.RUN then return nil end
if math.floor(tonumber(c1)or-1)~=network_global_index_from_local(0)then return nil end
local phase=J()if phase~=G.COUNTDOWN and phase~=G.ACTIVE then return nil end
return G.group_world_act(level,true)end
if not G.COPIES then
local k5=G.is_arena(level)or G.is_key_stage(level)if not k5 then
if not aL(level)then return nil end
if G.private_star(level,G.mission_act(level,mV))==nil then
return nil
end
end
end
if bd[level]then return nil end
local phase=J()if phase~=G.COUNTDOWN and phase~=G.ACTIVE then return nil end
local index=math.floor(tonumber(c1)or 0)
local di=OF.util.asks(OF.course,"instance_act")and OF.course.instance_act(index)or nil
if G.is_arena(level)then return di end
if not aL(level)then return di end
local gb=G.mission_act(level,mV)if G.mission_shared(level,gb)~=nil then
return G.wrapped_act(gb,index)end
return di
end
local function aW()if not OF.util.can_play(0,G.KIND_RUN)then return false end
return OF.groups.mine()==OF.groups.RUN and OF.groups.plays(0)end
G.races_here=aW
function G.fixed_entry_act(level,g)if OF.groups==nil or g~=OF.groups.RUN then return nil end
if J()~=G.COUNTDOWN and J()~=G.ACTIVE then return nil end
local mode=G.mode()if level~=(gGlobalSyncTable.ofRunLevel or 0)then return nil end
if mode~=G.MODE_STAR and mode~=G.MODE_LEVEL then return nil end
local gW=math.floor(tonumber(gGlobalSyncTable.ofRunAct)or 1)if gW<1 or gW>6 then return 1 end
return gW
end
if OF.groups~=nil then OF.groups.entryActChooser=G.fixed_entry_act end
local function b8()
local me=gNetworkPlayers[0]if me==nil then return nil end
local phase=J()if phase==G.COUNTDOWN
and me.currLevelNum~=(gGlobalSyncTable.ofRunLevel or 0)then
return nil
end
if G.copy_act(me.currLevelNum,me.currActNum,network_global_index_from_local(0))==nil then
return nil
end
return me.currLevelNum
end
G.alone_here=b8
G.my_instance_act=ax
local function bu()
local me=gNetworkPlayers[0]if me==nil then return nil end
return G.copy_act(me.currLevelNum,me.currActNum,network_global_index_from_local(0))end
G.owed_act=bu
function G.mission_rows(level,mW,area)
local out={}
local rh=OF.romhack
if rh~=nil and type(rh.snapshot_rows)=="function"and type(rh.engine_vanilla)=="function"and not rh.engine_vanilla(level)then
for _,r in ipairs(rh.snapshot_rows(level,mW,area or 1)or{})do
if r.from=="script"then
out[#out+1]={bhv=r.bhv,model=r.model,name=r.name,x=r.x,y=r.y,z=r.z,pitch=r.pitch,yaw=r.yaw,roll=r.roll,params=r.params,src="hack"}end
end
return out
end
local gc=OF.ACT_OBJECTS~=nil and OF.ACT_OBJECTS[level]or nil
if gc==nil then return out end
for _,row in ipairs(gc)do
local holds=false
for _,a in ipairs(row.acts or{})do
if a==mW then holds=true break end
end
if holds and row.area==(area or 1)and row.lacks==nil then
local bhv=_G["id_"..tostring(row.bhv)]
local model=_G[tostring(row.model)]if bhv~=nil and model~=nil then
out[#out+1]={bhv=bhv,model=model,name=row.bhv,x=row.x,y=row.y,z=row.z,pitch=row.pitch,yaw=row.yaw,roll=row.roll,params=row.params or 0,src=row.src,}end
end
end
return out
end
local dj=150
local function near(object,e7,thing)return math.abs((object[e7.."X"]or 0)-thing.x)<=dj
and math.abs((object[e7.."Y"]or 0)-thing.y)<=dj
and math.abs((object[e7.."Z"]or 0)-thing.z)<=dj
end
function G.row_standing(thing)
local object=OF.util.optional("obj_get_first_with_behavior_id",nil,thing.bhv)
local gX=0
while object~=nil and gX<64 do
gX=gX+1
if(object.oBehParams or 0)==thing.params
and(near(object,"oHome",thing)or near(object,"oPos",thing))then
return object
end
object=OF.util.optional("obj_get_next_with_same_behavior_id",nil,object)end
return nil
end
local aX=300
local P,c2=0,nil
function G.arm_mission_stock()P=aX
end
function G.mission_stock_tick()
local me=gNetworkPlayers[0]if me==nil then return nil end
local room=(me.currLevelNum or 0)*4096+(me.currAreaIndex or 0)*64+(me.currActNum or 0)if room~=c2 then
c2=room
P=aX
end
if P<=0 then return nil end
local phase=J()if phase~=G.COUNTDOWN and phase~=G.ACTIVE then return nil end
if not aW()then return nil end
if OF.groups.mine()~=OF.groups.FREE then P=0 return nil end
local level=me.currLevelNum
if not aL(level)then P=0 return nil end
local mine=ax()if mine==nil or me.currActNum~=mine then return nil end
local eh=G.mission_act(level,me.currActNum)if G.mission_shared(level,eh)~=nil then
P=0
return nil
end
P=P-1
local cv={}for _,thing in ipairs(G.mission_rows(level,eh,me.currAreaIndex))do
if G.row_standing(thing)==nil then cv[#cv+1]=thing end
end
if#cv==0 then
P=0
return 0
end
local cw={}
local first=G.stock_one(cv[1])if first==nil then
if P<=0 then
G.refuse_copy(level)
OF.net.warp_local(level,me.currAreaIndex or 1,eh,nil,
OF.lang.t("Could not get you a copy of this level of your own."))G.note("The course stays shared - no copy of your own","warn")return false
end
return nil
end
cw[1]={thing=cv[1],object=first}for index=2,#cv do
cw[#cw+1]={thing=cv[index],object=G.stock_one(cv[index])}end
for _,entry in ipairs(cw)do
if entry.object~=nil and entry.thing.name=="bhvHiddenRedCoinStar"then
bC(entry.object)end
end
P=0
return#cw
end
function G.whirlpool_frame()
local me=gNetworkPlayers[0]if me==nil or OF.ACT_WHIRLPOOLS==nil then return false end
if OF.groups.mine()~=OF.groups.FREE then return false end
local list=OF.ACT_WHIRLPOOLS[me.currLevelNum]if list==nil then return false end
local jT=me.currActNum
if type(jT)~="number"or jT<G.FIRST_PRIVATE_ACT
or jT==G.CREDITS_ACT then
return false
end
local phase=J()if phase~=G.COUNTDOWN and phase~=G.ACTIVE then return false end
local kF=G.mission_act(me.currLevelNum,jT)
local m=gMarioStates[0]
local area=m~=nil and m.area or nil
if area==nil or area.whirlpools==nil then return false end
local h3=false
for _,w in ipairs(list)do
if w.area==me.currAreaIndex and kF<(w.fromAct or 2)then
local i0=area.whirlpools[w.index]if i0~=nil and i0.strength~=0 then
i0.strength=0
h3=true
end
end
end
return h3
end
function G.snowman_frame()
local me=gNetworkPlayers[0]if me==nil or me.currLevelNum~=LEVEL_CCM then return false end
if OF.groups.mine()~=OF.groups.FREE then return false end
local k6=me.currActNum
if type(k6)~="number"or k6<G.FIRST_PRIVATE_ACT
or k6==G.CREDITS_ACT then
return false
end
if OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvSnowmansBottom)==nil then
return false
end
local whole=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvBigSnowmanWhole)if whole==nil then return false end
OF.util.optional("obj_mark_for_deletion",nil,whole)
local e8=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvSnowmansHead)
local cx=nil
for _,row in ipairs((OF.ACT_OBJECTS or{})[LEVEL_CCM]or{})do
if row.bhv=="bhvSnowmansHead"then cx=row break end
end
if e8~=nil and cx~=nil then
e8.oPosX,e8.oPosY,e8.oPosZ=cx.x,cx.y,cx.z
e8.oAction=0
end
return true
end
local aY=nil
function G.arena_is_shared()
local phase=J()if phase~=G.ACTIVE and phase~=G.COUNTDOWN then
return false
end
if not aW()then return false end
if OF.util.asks(OF.groups,"arrived")and not OF.groups.arrived()then return false end
if G.owed_room()~=nil then return false end
local me=gNetworkPlayers[0]if me==nil or b8()==nil then return false end
if not me.currAreaSyncValid then return false end
local want=bu()if want==nil then return false end
return me.currActNum~=want
end
local function fT()
local me=gNetworkPlayers[0]if me==nil or b8()==nil then
aY=nil
return
end
if not G.arena_is_shared()then
if me.currAreaSyncValid and me.currActNum==bu()then aY=nil end
return
end
local h4=tostring(me.currLevelNum)..":"..tostring(bu())if aY==h4 then return end
aY=h4
local arena=G.is_arena(me.currLevelNum)
local dJ=me.currLevelNum==(gGlobalSyncTable.ofRunLevel or 0)
local first=G.is_first_star_run()and not arena and dJ
local coins=G.is_coin_run()and not arena and dJ
local e9=G.is_red_coin_run()and not arena and not coins and dJ
local jU=G.is_koopa_run()and not arena and not coins
and not e9 and dJ
local gd=not arena and not first and not coins and not e9 and not jU
local refusal=OF.lang.t("Could not get you a Bowser of your own.")if gd then
refusal=OF.lang.t("Could not get you a copy of this level of your own.")elseif first then
refusal=OF.lang.t("Could not get you a course of your own.")elseif jU then
refusal=OF.lang.t("Could not get you a Koopa of your own.")elseif e9 then
refusal=OF.lang.t("Could not get you red coins of your own.")elseif coins then
refusal=OF.lang.t("Could not get you a course of your own.")end
local area=1
if e9 then area=(G.red_coin_star()or{}).area or 1 end
if jU then area=(G.koopa_racer()or{}).area or 1 end
if first then area=me.currAreaIndex or 1 end
OF.net.warp_local(me.currLevelNum,area,bu(),nil,refusal)if gd then
G.note("Your own copy of this level - the others have theirs","info")elseif first then
G.note("Your own copy of the course - the others race theirs","info")elseif jU then
G.note("Your own Koopa the Quick, racing you and nobody else","info")elseif e9 then
G.note("Your own course - eight red coins nobody else can take","info")elseif coins then
G.note("Your own course - a hundred coins nobody else can take","info")else
G.note("Your own Bowser - the others are fighting theirs","info")end
end
function G.star_name(course,mX)
local brief=OF.roundbrief
if brief~=nil and type(brief.star_name)=="function"then return brief.star_name(course,mX)end
if get_star_name==nil then return nil end
return get_star_name(course,mX)end
G.SMALL_WORDS={a=true,an=true,the=true,of=true,on=true,["in"]=true,to=true,["for"]=true,["and"]=true,at=true,by=true,from=true,with=true,over=true,into=true}
function G.star_title(name)if type(name)~="string"or name==""then return nil end
local index=0
local out=string.gsub(name,"%S+",function(word)index=index+1
local lower=string.lower(word)if index>1 and G.SMALL_WORDS[lower]then return lower end
return(string.gsub(word,"%-(%u)",function(c)return"-"..string.lower(c)end))end)return out
end
function G.level_title(aZ)if aZ.level==LEVEL_BITS then return aZ.name.." - whoever takes the Grand Star wins"end
if G.is_key_stage(aZ.level)then
return aZ.name.." - whoever takes the key wins"end
return aZ.name.." - first star wins"end
G.LEVEL_ACTION="runlevel"G.STAR_ACTION="runstar"G.STARS_ACTION="runstars"
local O={}
function G.start_level(ag,gY)
local h5=G.locked(G.MODE_LEVEL,ag.level)if h5~=nil then return false,h5 end
if not OF.util.is_host()and OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.LEVEL_ACTION,ag.level,ag.area,tostring(ag.act or 1))end
local ok,why=begin(G.MODE_LEVEL,ag.level,ag.area,ag.act,G.level_title(ag),nil,gY)if not ok then return false,why end
OF.net.warp_everyone(ag.level,ag.area,ag.act,nil,true)return true
end
function G.start_star(bD,cy,gZ)
local h6=G.locked(G.MODE_STAR)if h6~=nil then return false,h6 end
if not OF.util.is_host()and OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.STAR_ACTION,bD,cy)end
local fa=get_level_num_from_course_num(bD)
local i1=G.star_title(G.star_name(bD,cy))or("star "..cy)
local title=OF.util.course_name(bD).." - "..i1
local ok,why=begin(G.MODE_STAR,fa,1,cy,title,nil,gZ)if not ok then return false,why end
OF.net.warp_everyone(fa,1,cy,nil,true)return true
end
function G.start_stars(target,g_)
local wanted=tonumber(target)if wanted==nil then return false,"No such star count."end
target=math.floor(wanted)
local h7=G.locked(G.MODE_STARS,nil,target)if h7~=nil then return false,h7 end
if not OF.util.is_host()and OF.util.asks(OF.net,"host_does")then
local jV=false
for _,nx in ipairs(G.STAR_TARGETS)do
if nx.stars==target then jV=true end
end
if not jV then return false,"No such star count."end
return OF.net.host_does(G.STARS_ACTION,target)end
local entry=nil
for _,k7 in ipairs(G.STAR_TARGETS)do
if k7.stars==target then entry=k7 end
end
if entry==nil then return false,"No such star count."end
local title=entry.name
local ok,why=begin(G.MODE_STARS,LEVEL_CASTLE_GROUNDS,1,0,title,target,g_)if not ok then return false,why end
OF.net.warp_everyone(LEVEL_CASTLE_GROUNDS,1,0,nil,true)return true
end
function G.star_target()
local target=gGlobalSyncTable.ofRunStars
if type(target)~="number"or target~=target then return 0 end
return target
end
function G.ends_at_bowser()return G.mode()==G.MODE_STARS
end
G.GOT_KEY="ofRunGot"G.STARS_MOST=255
function G.stars_got(g0)
local row=gPlayerSyncTable[g0 or 0]
local value=row~=nil and row[G.GOT_KEY]or nil
if type(value)~="number"or value~=value or value<0 or value>G.STARS_MOST then return 0 end
return math.floor(value)end
local counted={}
function G.took_act(level,oA)
local name=tostring(level)..":"..tostring((oA or 1)-1)return counted[name]==true or G.team_took(name)end
function G.forget_counted()counted={}end
local function fc(k8)if k8==nil or OF.util.optional("obj_has_behavior_id",0,k8,id_bhvBowserKey)~=0 then
return nil
end
local index=OF.util.star_act_index(k8)if index==nil then return nil end
local here=gNetworkPlayers[0]
local fd=here~=nil and here.currLevelNum or 0
if G.is_arena(fd)then return nil end
return tostring(fd)..":"..tostring(index)end
local function fU(mY)if not G.counts_stars()then return end
local name=fc(mY)if name==nil then return end
local here=gNetworkPlayers[0]
local level=here~=nil and here.currLevelNum or 0
if counted[name]then return end
local kG=G.team_took(name)counted[name]=true
OF.util.publish_row(0,"ofRunGot",G.stars_got(0)+1)O.wrote("ofRunGot")G.publish_mine()if kG then return end
G.take_split("star",level,G.count_now(),nil,OF.util.star_act_index(mY))end
function G.counts_stars()return G.mode()==G.MODE_STARS
end
function G.count_met()
local target=G.star_target()if target<=0 then return true end
return G.count_now()>=target
end
G.TEAMS_KEY="ofRunTeams"G.TEAM_SET_KEY="ofRunTeamSet"G.TEAM_SET_KEYS={"ofRunTeamSet1","ofRunTeamSet2","ofRunTeamSet3","ofRunTeamSet4"}G.TEAM_TIME_KEY="ofRunTeamTime"G.SIDE_KEY="ofRunSide"G.MINE_KEY="ofRunMine"G.PICK_KEY="ofRunPick"G.TEAM_MAX=4
G.TEAM_SET_MAX=127
G.TEAM_EVERY=6
function G.side_label(i2,name)if i2==nil or i2<1 or not G.is_team_run()then return name end
return G.side_name(i2)..": "..tostring(name or"")end
function G.team_count()
local n=tonumber(gGlobalSyncTable[G.TEAMS_KEY])if n==nil or n<2 or n>G.TEAM_MAX then return 0 end
return math.floor(n)end
function G.is_team_run()if J()==G.OFF then return false end
return G.mode()==G.MODE_STARS and G.team_count()>=2
end
function G.side_of(g1)
local row=gPlayerSyncTable[g1 or 0]
local ei=row~=nil and tonumber(row[G.SIDE_KEY])or nil
if ei==nil or ei~=ei or ei<1 or ei>G.team_count()then return 0 end
return math.floor(ei)end
O.SIDE_FALLBACK={key="",name="Team",r=255,g=255,b=255}
function G.side_team(ny)
local all=OF.teams~=nil and OF.teams.ALL or nil
return(all~=nil and all[ny])or O.SIDE_FALLBACK
end
function G.side_name(nz)return OF.lang.t(G.side_team(nz).name)end
O.SET_LETTERS="0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ.-"
function G.pack_set(keys,oB)
local codes={}for name in pairs(oB or{})do
local level,index=string.match(tostring(name),"^(%d+):(%d+)$")level,index=tonumber(level),tonumber(index)if level~=nil and index~=nil and level>=0 and level<128 then
codes[#codes+1]=level*32+index%32
end
end
table.sort(codes)
local out={tostring(math.floor(tonumber(keys)or 0)%4)}for i=1,math.min(#codes,G.TEAM_SET_MAX)do
local code=codes[i]
local oC,oD=code//64,code%64
out[#out+1]=string.sub(O.SET_LETTERS,oC+1,oC+1)..string.sub(O.SET_LETTERS,oD+1,oD+1)end
return table.concat(out)end
function G.unpack_set(text)
local k9={}if type(text)~="string"or text==""then return 0,k9 end
local keys=tonumber(string.sub(text,1,1))or 0
if keys<0 or keys>3 then keys=0 end
for i=2,#text-1,2 do
local oE=string.find(O.SET_LETTERS,string.sub(text,i,i),1,true)
local oF=string.find(O.SET_LETTERS,string.sub(text,i+1,i+1),1,true)if oE~=nil and oF~=nil then
local code=(oE-1)*64+(oF-1)k9[tostring(code//32)..":"..tostring(code%32)]=true
end
end
return keys,k9
end
function O.set_size(oG)
local n=0
for _ in pairs(oG)do n=n+1 end
return n
end
O.read={}
function G.team_set(i3)
local key=G.TEAM_SET_KEYS[i3]
local text=key~=nil and gGlobalSyncTable[key]or nil
if type(text)~="string"then text=""end
local cache=O.read[i3]if cache==nil or cache.text~=text then
local keys,mZ=G.unpack_set(text)cache={text=text,keys=keys,set=mZ,size=O.set_size(mZ)}O.read[i3]=cache
end
return cache
end
function G.mine_packed()
local keys=0
if G.ownKeys~=nil and G.ownKeys[1]then keys=keys+1 end
if G.ownKeys~=nil and G.ownKeys[2]then keys=keys+2 end
return G.pack_set(keys,counted)end
function G.publish_mine()if not G.is_team_run()then return false end
OF.util.publish_row(0,"ofRunMine",G.mine_packed())O.wrote("ofRunMine")return true
end
function G.count_now()if not G.is_team_run()then return G.stars_got(0)end
local la=G.side_of(0)if la==0 then return G.stars_got(0)end
local lb=G.team_set(la)
local n=lb.size
for name in pairs(counted)do
if not lb.set[name]then n=n+1 end
end
return n
end
function G.team_got(g2)if g2==nil or g2<1 then return 0 end
if g2==G.side_of(0)then return G.count_now()end
return G.team_set(g2).size
end
function G.team_has_key(key)if not G.is_team_run()then return false end
local lc=G.side_of(0)if lc==0 then return false end
local keys=G.team_set(lc).keys
return math.floor(keys/(key==2 and 2 or 1))%2==1
end
function G.team_took(name)if not G.is_team_run()then return false end
local ld=G.side_of(0)if ld==0 then return false end
return G.team_set(ld).set[name]==true
end
O.timesRead={text=nil,list={}}
function G.team_time(i4)
local text=G.word(G.TEAM_TIME_KEY)if type(text)~="string"or i4==nil or i4<1 then return 0 end
local read=O.timesRead
if read.text~=text then
local list={}for part in string.gmatch(text,"[^,]+")do
local value=tonumber(part)if value==nil or value<=0 then value=0 end
list[#list+1]=math.floor(value)end
read.text,read.list=text,list
end
return read.list[i4]or 0
end
function G.deal_sides(want,players)if not OF.util.is_host()then return 0 end
want=math.floor(tonumber(want)or 0)players=players or{}
local n=math.min(want,#players,G.TEAM_MAX)if n<2 then n=0 end
local sides={}if n>0 then
local order={}for _,entry in ipairs(players)do order[#order+1]=entry end
table.sort(order,function(a,b)return network_global_index_from_local(a.localIndex)<network_global_index_from_local(b.localIndex)end)
local oH=math.ceil(#order/n)
local size={}for nA=1,n do size[nA]=0 end
local left={}for _,entry in ipairs(order)do
local row=gPlayerSyncTable[entry.localIndex]
local pick=row~=nil and tonumber(row[G.PICK_KEY])or 0
if pick~=nil and pick==pick then pick=math.floor(pick)else pick=0 end
if pick>=1 and pick<=n and size[pick]<oH then
sides[entry.localIndex]=pick
size[pick]=size[pick]+1
else
left[#left+1]=entry
end
end
for _,entry in ipairs(left)do
local best=1
for le=2,n do
if size[le]<size[best]then best=le end
end
sides[entry.localIndex]=best
size[best]=size[best]+1
end
for i5=1,n do
if size[i5]==0 then
local big=1
for other=2,n do
if size[other]>size[big]then big=other end
end
for index=#order,1,-1 do
local oI=order[index].localIndex
if sides[oI]==big and size[big]>1 then
sides[oI]=i5
size[big],size[i5]=size[big]-1,1
break
end
end
end
end
end
for i=0,MAX_PLAYERS-1 do
local oJ=gNetworkPlayers[i]if oJ~=nil and oJ.connected then
OF.util.publish_row(i,"ofRunSide",sides[i]or 0)end
end
for nB=1,G.TEAM_MAX do
OF.util.publish(G.TEAM_SET_KEYS[nB],"0")end
G.say_word(G.TEAM_TIME_KEY,"0,0,0,0")
OF.util.publish(G.TEAMS_KEY,n)G.teamUnion={}O.mergedText={}G.teamTimes={0,0,0,0}return n
end
function G.deal_latecomers(players)if not OF.util.is_host()or not G.is_team_run()then return 0 end
local n=G.team_count()
local size={}for nC=1,n do size[nC]=0 end
local left={}
local om=OF.groups
local lf=om~=nil and om.has_list~=nil and om.has_list(om.RUN)for _,entry in ipairs(players or{})do
local i6=G.side_of(entry.localIndex)
local runner=not lf or om.of(entry.localIndex)==om.RUN
if not runner then
elseif i6>0 then
size[i6]=size[i6]+1
else
left[#left+1]=entry
end
end
table.sort(left,function(a,b)return network_global_index_from_local(a.localIndex)<network_global_index_from_local(b.localIndex)end)for _,entry in ipairs(left)do
local best=1
for lg=2,n do
if size[lg]<size[best]then best=lg end
end
OF.util.publish_row(entry.localIndex,"ofRunSide",best)size[best]=size[best]+1
end
return#left
end
function G.my_pick()
local row=gPlayerSyncTable[0]
local pick=row~=nil and tonumber(row[G.PICK_KEY])or 0
if pick==nil or pick~=pick or pick<0 or pick>G.TEAM_MAX then return 0 end
return math.floor(pick)end
function G.set_pick(cz)
local current=J()if current==G.COUNTDOWN or current==G.ACTIVE then
return false,"The teams stay as dealt until this race ends."end
cz=math.floor(tonumber(cz)or 0)if cz<0 or cz>G.TEAM_MAX then cz=0 end
OF.util.publish_row(0,"ofRunPick",cz)if cz==0 then return true,"Any team - the deal puts you where a side is short"end
return true,OF.lang.fill("You ask for the @ team",G.side_name(cz))end
O.mergedText={}
function O.merge_seat(bn)
local dl=G.side_of(bn)if dl==0 then return false end
local row=gPlayerSyncTable[bn]
local text=row~=nil and row[G.MINE_KEY]or nil
local cA=O.mergedText[bn]if cA~=nil and cA.side==dl and cA.text==text and G.teamUnion~=nil
and G.teamUnion[dl]~=nil then
return false
end
local keys,oK=G.unpack_set(text)if cA==nil then
cA={}O.mergedText[bn]=cA
end
cA.side,cA.text=dl,text
G.teamUnion=G.teamUnion or{}
local a7=G.teamUnion[dl]if a7==nil then
local eB=G.team_set(dl)a7={keys=eB.keys,set={}}for name in pairs(eB.set)do a7.set[name]=true end
G.teamUnion[dl]=a7
end
local g3=false
for name in pairs(oK)do
if not a7.set[name]then a7.set[name]=true;g3=true end
end
for bit=1,2 do
if math.floor(keys/bit)%2==1 and math.floor(a7.keys/bit)%2==0 then
a7.keys=a7.keys+bit
g3=true
end
end
if g3 then a7.dirty=true end
return g3
end
function G.team_host_frame(force)if not OF.util.is_host()or not G.is_team_run()then return false end
local current=J()if current~=G.ACTIVE and current~=G.RESULTS then return false end
local frame=get_global_timer~=nil and get_global_timer()or 0
if not force and G.teamAt~=nil and frame>=G.teamAt
and frame-G.teamAt<G.TEAM_EVERY then
return false
end
G.teamAt=frame
for _,entry in ipairs(OF.util.connected_players())do
if G.on_the_line(entry.localIndex)then O.merge_seat(entry.localIndex)end
end
G.team_publish()return true
end
function G.team_publish()if not OF.util.is_host()then return false end
for nD,eP in pairs(G.teamUnion or{})do
if eP.dirty then
eP.dirty=false
OF.util.publish(G.TEAM_SET_KEYS[nD],G.pack_set(eP.keys,eP.set))end
end
local bE=G.teamTimes or{0,0,0,0}G.teamTimes=bE
local moved=false
for fe=1,G.team_count()do
do
local best=0
for _,entry in ipairs(OF.util.connected_players())do
if G.side_of(entry.localIndex)==fe then
local time=G.posted_time(entry.localIndex)if time>0 and(best==0 or time<best)then best=time end
end
end
for _,g4 in ipairs(G.departed or{})do
if g4.side==fe and(g4.time or 0)>0 and(best==0 or g4.time<best)then
best=g4.time
end
end
if best>0 and((bE[fe]or 0)<=0 or best<bE[fe])then
bE[fe]=best
moved=true
end
end
end
if moved then
G.say_word(G.TEAM_TIME_KEY,string.format("%.0f,%.0f,%.0f,%.0f",bE[1]or 0,bE[2]or 0,bE[3]or 0,bE[4]or 0))end
return true
end
function G.team_seat_left(g5)if not OF.util.is_host()or not G.is_team_run()then return false end
if not O.merge_seat(g5)then return false end
G.team_publish()return true
end
function G.team_follow()if not G.is_team_run()or G.finished then return false end
local current=J()if current~=G.ACTIVE and current~=G.RESULTS then return false end
if not ab or G.run_excluded(0)then return false end
local time=G.team_time(G.side_of(0))if time<=0 then return false end
G.forcedTime=time
G.finish_run("team")G.forcedTime=nil
return G.finished
end
function G.side_time_or(i7,time)if i7==nil or i7<1 or not G.is_team_run()then return time end
local ge=G.team_time(i7)if ge>0 then return ge end
return time
end
function G.team_done(g6)if not G.is_team_run()then return false end
return G.team_time(G.side_of(g6))>0
end
function G.player_done(a_)a_=a_ or 0
if a_==0 and G.finished==true then return true end
if G.row_time(a_)>0 then return true end
return G.team_done(a_)==true
end
G.PACKET_STOP="runoff"
function G.stop(jW,a0)
local i8=jW~=true and(a0==nil or a0==0)if i8 and not OF.perms.can("end_round")then return false end
if J()==G.OFF then return false end
if not OF.util.is_host()then
if not OF.util.send_to_host({ofp=G.PACKET_STOP})then
return false
end
return true
end
if OF.util.asks(OF.transition,"begin")then OF.transition.begin("run end","Back to","the lobby")end
G.say_word("ofRunState",G.OFF)O.hold_contact(G.OFF)if jW then return true end
OF.groups.toast("RUN","Speedrun cancelled","warn")if a0~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(a0,OF.lang.t("cancelled the race"))end
OF.actionlog.by_hand(OF.util.presser(a0),
OF.lang.t("cancelled the race"))return true
end
local aa
local aP={}
function G.forget_times()aP={}G.doubt={}G.doubtWhy={}G.finisherName={}G.finisherId={}G.finisherChar={}G.departed={}G.boardSerial=(G.boardSerial or 0)+1
end
G.finisherName={}G.finisherId={}G.finisherChar={}G.departed={}G.boardSerial=0
G.doubt={}G.doubted=0
G.STALL_WINDOW=5
G.stall={at=nil,low=nil,worst=0,worstAt=0}
function G.note_frame(at)
local st=G.stall
at=at or ae()if st.at~=nil then
local m_=at-st.at
if m_>=st.worst or at-st.worstAt>G.STALL_WINDOW then
st.worst,st.worstAt=m_,at
end
end
st.at=at
return st.worst
end
function G.host_stall_frames(at)
local lh=G.stall
at=at or ae()if lh.at==nil then return 0 end
local g7=at-lh.at
if at-lh.worstAt<=G.STALL_WINDOW and lh.worst>g7 then g7=lh.worst end
return math.max(0,math.ceil(g7*30)-1)end
function G.check_plausible(bo,fV,time)if not OF.util.is_host()or bo==0 then return true end
local cT=a6()if cT==nil or cT<=0 then return true end
local lj=G.side_of(bo)if lj>0 and G.is_team_run()then
local gf=G.team_time(lj)if gf>0 and time>=gf then return true end
end
local oM=gNetworkPlayers[bo]
local g8=oM~=nil and tonumber(oM.ping)or 0
if g8==nil or g8<0 then g8=0 end
local late=math.ceil(g8*30/1000)+45+G.host_stall_frames()if time<=cT+3 and time>=cT-late then return true end
G.doubt_time(fV,"clock",bo,time)return false
end
G.doubtWhy={}
function G.doubt_time(c3,why,dK,time)G.doubt[c3]=true
G.doubtWhy[c3]=why
G.doubted=G.doubted+1
if OF.util.asks(OF.chatlog,"add_system")then
local oN=dK~=nil and gNetworkPlayers[dK]or nil
local ml=OF.records~=nil and OF.records.DOUBT_WORDS[why]or why
OF.chatlog.add_system(OF.lang.fill("Time doubted (@): @",why,G.format_time(time or 0).." - "..tostring(ml)).." "..OF.lang.fill("by @",OF.util.name_safe(oN~=nil and oN.name or"?")))end
end
G.GOAL_WINDOW=10
function G.is_goal_level(bw)if type(bw)~="number"then return false end
if G.mode()==G.MODE_STARS then
return G.ends_here(bw)or bw==LEVEL_ENDING
end
return bw==gGlobalSyncTable.ofRunLevel or G.is_arena(bw)end
function G.check_goal(a1,c4,time)if not OF.util.is_host()or a1==0 then return true end
local nE=G.side_of(a1)if nE>0 and G.is_team_run()then return true end
local oO=gNetworkPlayers[a1]
local row=G.seen~=nil and G.seen[c4]or nil
local here=oO~=nil and oO.currLevelNum or nil
local nF=G.is_goal_level(here)or(row~=nil and row.goalAt~=nil and ae()-row.goalAt<=G.GOAL_WINDOW)
local why=nil
if not nF then
why="goal"elseif G.counts_stars()then
local target=G.star_target()if G.stars_got(a1)<target then
why="count"elseif target>1 and G.opts_tag(G.mode())==""then
local h8=row~=nil and row.splits or{}
local stage=G.STAGE_KEY or{BitDW="b1",BitFS="b2"}if h8[stage.BitDW]==nil or h8[stage.BitFS]==nil then
why="route"end
end
end
if why==nil then return true end
G.doubt_time(c4,why,a1,time)return false
end
function G.posted_time(ak)if not aa(ak)then return 0 end
local key=network_global_index_from_local(ak)
local kept=aP[key]if kept~=nil then return kept end
local row=gPlayerSyncTable[ak]
local time=(row~=nil and row.ofRunTime)or 0
if type(time)~="number"or time~=time or time<=0 or time>G.TIME_MOST then return 0 end
aP[key]=time
local oP=gNetworkPlayers[ak]G.finisherName[key]=oP~=nil and oP.name or nil
if OF.util.is_host()then
G.finisherId[key]=OF.util.player_id(ak)G.finisherChar[key]=OF.util.asks(OF.records,"char_of")and OF.records.char_of(ak)or nil
end
G.boardSerial=G.boardSerial+1
if G.check_plausible(ak,key,time)then
G.check_goal(ak,key,time)end
return time
end
local function dm()
local current=J()if current~=G.ACTIVE and current~=G.RESULTS then return end
for _,entry in ipairs(OF.util.connected_players())do
G.posted_time(entry.localIndex)end
end
function G.final_line()
local g9=G.results()
local first=g9[1]if first==nil or first.name==nil or first.name==""then
return OF.lang.t("Nobody finished.")end
if G.is_team_run()and first.side~=nil then
return OF.lang.fill("@ team wins in @",G.side_name(first.side),G.format_time(first.time))end
local name=OF.util.display_name(first.name,20)if math.max(G.field_size(),#g9)<=1 then
return OF.lang.fill("@ finished in @",name,G.format_time(first.time))end
local won=G.winners(g9)if#won==2 then
local both=OF.lang.fill("@ and @",name,OF.util.display_name(won[2].name or"",20))return OF.lang.fill("@ win in @",both,G.format_time(first.time))elseif#won>2 then
local nG=OF.lang.fill("@ and @ more",name,tostring(#won-1))return OF.lang.fill("@ win in @",nG,G.format_time(first.time))end
return OF.lang.fill("@ wins in @",name,G.format_time(first.time))end
function G.results()
local list={}for _,entry in ipairs(OF.util.connected_players())do
local time=G.posted_time(entry.localIndex)if time>0 then
local ha=G.side_of(entry.localIndex)time=G.side_time_or(ha,time)table.insert(list,{localIndex=entry.localIndex,name=G.side_label(ha,entry.np.name),time=time,side=ha>0 and ha or nil,globalIndex=network_global_index_from_local(entry.localIndex)})end
end
for _,bQ in ipairs(G.departed)do
table.insert(list,{name=G.side_label(bQ.side,bQ.name),time=G.side_time_or(bQ.side,bQ.time),side=bQ.side,globalIndex=bQ.globalIndex,departed=true,doubted=bQ.doubted,why=bQ.why,who=bQ.who,char=bQ.char})end
table.sort(list,function(a,b)if a.time~=b.time then return a.time<b.time end
if a.globalIndex~=b.globalIndex then return a.globalIndex<b.globalIndex end
return a.departed==true and b.departed~=true
end)for index=2,#list do
if list[index].time==list[index-1].time then
list[index].tied,list[index-1].tied=true,true
end
end
G.rank_board(list)return list
end
function G.rank_board(list)for index,row in ipairs(list)do
local before=list[index-1]if before~=nil and before.time==row.time then
row.rank,row.tied,before.tied=before.rank,true,true
else
row.rank=index
end
end
return list
end
function G.place_label(place,nH)return tostring(place)..(nH and"="or"")end
function G.winners(mm)
local out={}for _,row in ipairs(mm or{})do
if(row.rank or 1)==1 then out[#out+1]=row end
end
return out
end
function G.fastest_clock(mn)
local best=nil
for _,entry in ipairs(mn)do
local kH=entry.doubted
or(not entry.departed and entry.globalIndex~=nil and G.doubt[entry.globalIndex])if not kH and(best==nil or entry.time<best.time)then best=entry end
end
return best
end
local T=nil
G.LINE_KEY="ofRunLine"
function G.game_angle(degrees)
local raw=(tonumber(degrees)or 0)*0x8000
if raw<0 then return-math.floor(-raw/180)end
return math.floor(raw/180)end
function G.stock_one(thing)if thing==nil or thing.bhv==nil then return nil end
local turn=G.game_angle(thing.yaw)
local jX=G.game_angle(thing.pitch)
local lk=G.game_angle(thing.roll)
local params=thing.params or 0
return OF.slots.spawn_sync(thing.bhv,thing.model,thing.x,thing.y,thing.z,function(o)o.oBehParams=params
o.oBehParams2ndByte=math.floor(params/0x10000)%0x100
o.oMoveAngleYaw,o.oFaceAngleYaw=turn,turn
o.oMoveAnglePitch,o.oFaceAnglePitch=jX,jX
o.oMoveAngleRoll,o.oFaceAngleRoll=lk,lk
end,true)end
function G.publish_line()if not OF.util.is_host()or T==nil then return false end
local list={}for g in pairs(T)do list[#list+1]=g end
table.sort(list)
local text=","..table.concat(list,",")..(#list>0 and","or"")
OF.util.publish(G.LINE_KEY,text)return true
end
O.lineRead={text=nil,set=nil}
function G.published_line()
local text=gGlobalSyncTable[G.LINE_KEY]if type(text)~="string"or string.sub(text,1,1)~=","then return nil end
local read=O.lineRead
if read.text~=text then
local m0={}for g in string.gmatch(text,"%d+")do m0[tonumber(g)]=true end
read.text,read.set=text,m0
end
return read.set
end
function G.missed_gun()if T~=nil then return false end
local current=J()return current==G.ACTIVE or current==G.RESULTS
end
function G.line_taken()return T~=nil or G.missed_gun()end
function aa(aH)if T~=nil then
return T[network_global_index_from_local(aH)]==true
end
local oo=OF.groups
if oo.has_list(oo.RUN)then return oo.of(aH)==oo.RUN and oo.role(aH)==oo.PLAY end
if not G.missed_gun()then return true end
if aH==0 then return false end
local row=gPlayerSyncTable[aH]if row==nil then return false end
local time=row.ofRunTime
if type(time)=="number"and time>0 then return true end
local cB=G.published_line()if cB~=nil and next(cB)~=nil then
return cB[network_global_index_from_local(aH)]==true
end
return true
end
G.on_the_line=aa
function G.in_this_run()return ab
end
function G.shows_run()if G.watched_runner()~=nil then return true end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)then
return true
end
return G.in_this_run()and not G.run_excluded(0)end
function G.forget_seat(aI)if type(aI)~="number"then return false end
local nI=gNetworkPlayers[aI]if nI==nil then return false end
local g=network_global_index_from_local(aI)if type(g)~="number"or g<0 or g>=MAX_PLAYERS then return false end
local current=J()
local i9=0
if nI.connected~=true and(current==G.ACTIVE or current==G.RESULTS)then
G.posted_time(aI)i9=G.side_of(aI)G.team_seat_left(aI)end
local time=aP[g]if time~=nil then
local name=G.finisherName[g]if name==nil or name==""then name=nI.name end
table.insert(G.departed,{name=name,time=time,globalIndex=g,departed=true,doubted=G.doubt[g]==true,why=G.doubtWhy[g],who=G.finisherId[g],char=G.finisherChar[g],side=i9>0 and i9 or nil})end
aP[g]=nil
G.finisherName[g]=nil
G.doubt[g]=nil
G.doubtWhy[g]=nil
G.finisherId[g],G.finisherChar[g]=nil,nil
if T~=nil and T[g]then
T[g]=nil
G.publish_line()end
G.forget_places()if G.seen~=nil then G.seen[g]=nil end
if G.rivalAt~=nil then G.rivalAt[g]=nil end
G.boardSerial=(G.boardSerial or 0)+1
return true
end
function G.forget_places()end
function G.enrol_seat_forgetting()if G.seatEnrolled then return true end
if not OF.util.asks(OF.util,"on_forget_seat")then return false end
G.seatEnrolled=OF.util.on_forget_seat("speedrun line",G.forget_seat)
OF.util.on_forget_seat("speedrun resay",G.resay_to_newcomer)return G.seatEnrolled
end
G.RESAY_WINDOW=5.0
G.RESAY_KEYS={"ofRunTime","ofRunGot","ofRunMine"}G.resaid=0
G.ownWroteAt={}
function O.wrote(key)G.ownWroteAt[key]=ae()end
function G.resay_to_newcomer(b9)if type(b9)~="number"or b9==0 then return 0 end
local oQ=gNetworkPlayers[b9]if oQ==nil or oQ.connected~=true or J()==G.OFF then return 0 end
if not OF.util.asks(OF.guard,"reassert")then return 0 end
local now,hb=ae(),0
for _,key in ipairs(G.RESAY_KEYS)do
local at=G.ownWroteAt[key]if at~=nil and now-at<=G.RESAY_WINDOW and OF.guard.reassert(key)then
hb=hb+1
end
end
G.resaid=G.resaid+hb
return hb
end
function G.runner_left(hc)if type(hc)~="table"or T==nil then return false end
local pS=OF.groups
if pS==nil or hc.group~=pS.RUN then return false end
local g=hc.globalIndex
if type(g)~="number"or not T[g]then return false end
local oR=hc.localIndex
if aP[g]~=nil or(type(oR)=="number"and G.posted_time(oR)>0)then return false end
T[g]=nil
G.publish_line()G.boardSerial=(G.boardSerial or 0)+1
return true
end
function G.enrol_run_leaving()if G.leaveEnrolled then return true end
if not OF.util.asks(OF.groups,"on")then return false end
G.leaveEnrolled=OF.groups.on("left",G.runner_left)return G.leaveEnrolled
end
local function eK()G.enrol_seat_forgetting()G.enrol_run_leaving()G.forget_places()T={}
local m1=OF.groups
local ll=m1~=nil and m1.has_list~=nil and m1.has_list(m1.RUN)for _,entry in ipairs(aU())do
if not ll or(m1.of(entry.localIndex)==m1.RUN and m1.role(entry.localIndex)==m1.PLAY)then
T[network_global_index_from_local(entry.localIndex)]=true
end
end
end
local function c0()
local cC=0
for _,entry in ipairs(OF.util.connected_players())do
if aa(entry.localIndex)then
if G.posted_time(entry.localIndex)>0 then
cC=cC+1
elseif G.team_done(entry.localIndex)then
cC=cC+1
elseif OF.util.can_play(entry.localIndex,G.KIND_RUN)then
return false
end
end
end
return cC>0
end
do
G.COURSE_SHORT={}
local short=G.COURSE_SHORT
local function put(level,name)if type(level)=="number"then short[level]=name end
end
put(LEVEL_BOB,"BoB")put(LEVEL_WF,"WF")put(LEVEL_JRB,"JRB")put(LEVEL_CCM,"CCM")put(LEVEL_BBH,"BBH")put(LEVEL_HMC,"HMC")put(LEVEL_LLL,"LLL")put(LEVEL_SSL,"SSL")put(LEVEL_DDD,"DDD")put(LEVEL_SL,"SL")put(LEVEL_WDW,"WDW")put(LEVEL_TTM,"TTM")put(LEVEL_THI,"THI")put(LEVEL_TTC,"TTC")put(LEVEL_RR,"RR")put(LEVEL_BITDW,"BitDW")put(LEVEL_BITFS,"BitFS")put(LEVEL_BITS,"BitS")put(LEVEL_BOWSER_1,"BitDW")put(LEVEL_BOWSER_2,"BitFS")put(LEVEL_BOWSER_3,"BitS")put(LEVEL_PSS,"PSS")put(LEVEL_SA,"SA")put(LEVEL_WMOTR,"WMotR")put(LEVEL_TOTWC,"TotWC")put(LEVEL_COTMC,"CotMC")put(LEVEL_VCUTM,"VCutM")put(LEVEL_CASTLE,"Castle")put(LEVEL_CASTLE_GROUNDS,"Castle")put(LEVEL_CASTLE_COURTYARD,"Castle")G.FIGHTS={}
local function fight(level,stage,key,kI)if type(level)=="number"then
G.FIGHTS[level]={stage=stage,key=key,keyName=kI}end
end
fight(LEVEL_BOWSER_1,"BitDW","k1","Key 1")fight(LEVEL_BOWSER_2,"BitFS","k2","Key 2")fight(LEVEL_BOWSER_3,"BitS",nil,nil)G.STAGE_KEY={BitDW="b1",BitFS="b2",BitS="b3"}end
function G.course_short(ja)return G.COURSE_SHORT[ja]end
function G.is_castle_level(ca)return ca~=nil and(ca==LEVEL_CASTLE or ca==LEVEL_CASTLE_GROUNDS
or ca==LEVEL_CASTLE_COURTYARD)end
function G.is_exit_course(cb)if cb==nil or G.COURSE_SHORT[cb]==nil then return false end
if G.is_castle_level(cb)then return false end
return G.FIGHTS[cb]==nil
end
G.EXIT_SPLITS_FROM=70
function G.splits_by_exit(target)if G.mode()~=G.MODE_STARS then return false end
target=target or G.star_target()return target>=G.EXIT_SPLITS_FROM
end
function G.split_wanted(kind,count,target,jb)if kind=="exit"then
count=math.floor(tonumber(count)or 0)return count>0 and G.splits_by_exit(target)end
if kind~="star"then return true end
if G.mode()~=G.MODE_STARS then return false end
target=target or G.star_target()count=math.floor(tonumber(count)or 0)if target<=0 or count<=0 then return false end
if G.splits_by_exit(target)then return G.is_castle_level(jb)end
return true
end
function G.split_key(kind,jc,count)if kind=="star"or kind=="exit"then return"s"..tostring(math.floor(tonumber(count)or 0))end
local fight=G.FIGHTS[jc]if kind=="stage"then
return fight~=nil and G.STAGE_KEY[fight.stage]or"b0"end
if kind=="key"then return fight~=nil and fight.key or"k0"end
return"end"end
function G.castle_star_word(index)if index==nil then return G.COURSE_SHORT[LEVEL_CASTLE]or"Castle"end
if index==3 or index==4 then return"Mips"end
if index>=0 and index<=2 then return"Toad"end
return G.COURSE_SHORT[LEVEL_CASTLE]or"Castle"end
function G.split_name(kind,aA,count,index)count=math.floor(tonumber(count)or 0)
local stars=G.mode()==G.MODE_STARS
if kind=="star"or kind=="exit"then
local word=G.COURSE_SHORT[aA]or"Star"if kind=="star"and G.is_castle_level(aA)then
word=G.castle_star_word(index)end
return word.." ("..tostring(count)..")"end
local fight=G.FIGHTS[aA]if kind=="stage"then
return fight~=nil and fight.stage or"Bowser stage"end
if kind=="key"then
local name=fight~=nil and fight.keyName or"Key"if stars and G.star_target()>0 then
name=name.." ("..tostring(count)..")"end
return name
end
if stars or aA==LEVEL_BOWSER_3 or aA==LEVEL_BITS then
return"Bowser 3"end
if fight~=nil and fight.keyName~=nil then return fight.keyName end
if aA==LEVEL_BITDW then return"Key 1"end
if aA==LEVEL_BITFS then return"Key 2"end
return G.COURSE_SHORT[aA]or"Finish"end
function G.split_state(delta,bF,m2,lm)if m2~=nil and lm~=nil and m2<lm then return"best"end
if delta==nil then return"none"end
if delta<0 then
if bF~=nil and delta>bF then return"aheadLose"end
return"aheadGain"end
if bF~=nil and delta<bF then return"behindGain"end
return"behindLose"end
G.SEG_KEYS_MOST=4096
G.segKeys,G.segKeyCount={},0
function G.seg_key(cU,key)
local from=G.segKeys[cU]if from==nil then
from={}G.segKeys[cU]=from
end
local name=from[key]if name==nil then
if G.segKeyCount>=G.SEG_KEYS_MOST then
G.segKeys,G.segKeyCount={},0
from={}G.segKeys[cU]=from
end
name=cU..">"..key
from[key]=name
G.segKeyCount=G.segKeyCount+1
end
return name
end
function G.segments(list)
local out,gg,dL={},"start",0
for _,split in ipairs(list or{})do
out[#out+1]={key=G.seg_key(gg,split.key),frames=split.frames-dL}gg,dL=split.key,split.frames
end
return out
end
function G.sum_of_best(hd,jY)if hd==nil or#hd==0 or jY==nil then return nil end
local total,gh=0,"start"for _,split in ipairs(hd)do
local ln=jY[G.seg_key(gh,split.key)]if ln==nil then return nil end
total=total+ln
gh=split.key
end
return total
end
function G.keep_golds(he,list)
local moved=0
for _,h9 in ipairs(G.segments(list))do
if he[h9.key]==nil or h9.frames<he[h9.key]then
he[h9.key]=h9.frames
moved=moved+1
end
end
return moved
end
G.sessionSplits=G.sessionSplits or{}
function G.split_book(bX)bX=bX or G.current_slot()
local dn=G.sessionSplits[bX]if dn==nil then
dn={golds={}}
local kept=G.splits_read()[bX]if kept~=nil and kept.fromDisk then
if kept.best~=nil then
dn.best={}for i,e in ipairs(kept.best)do
dn.best[i]={key=e.key,name=e.name,frames=e.frames}end
end
for k,v in pairs(kept.golds or{})do dn.golds[k]=v end
end
G.sessionSplits[bX]=dn
end
return dn
end
G.SPLITS_PATH="ghosts/splits.bin"G.SPLITS_MAGIC="OFSB"G.SPLITS_ENTRY="<s1s2I4s4s4"G.SPLITS_BUDGET=256*1024
G.splitStore=G.splitStore or{read=false,list={},dirty=false}
function G.splits_lines(text,fn)for line in string.gmatch(text or"","[^\n]+")do
local a,b,c=string.match(line,"^([^\t]*)\t([^\t]*)\t?([^\t]*)$")if a~=nil then fn(a,b,c)end
end
end
function G.splits_read()
local nJ=G.splitStore
if nJ.read then return nJ.list end
nJ.read=true
local oS=OF.fsb.fs(false)if oS==nil then return nJ.list end
local bytes=OF.fsb.quiet(function()
local file=oS:get_file(G.SPLITS_PATH)if file==nil then return nil end
file:set_text_mode(false)file:rewind()
local size=tonumber(file.size)or 0
if size<=0 then return nil end
return file:read_bytes(size)end)if type(bytes)~="string"or string.sub(bytes,1,#G.SPLITS_MAGIC)~=G.SPLITS_MAGIC then
return nJ.list
end
pcall(function()
local at=#G.SPLITS_MAGIC+1
while at<=#bytes do
local gi,label,m3,eC,ff
gi,label,m3,eC,ff,at=string.unpack(G.SPLITS_ENTRY,bytes,at)
local e={label=label,day=m3,golds={},fromDisk=true}G.splits_lines(eC,function(key,name,frames)e.best=e.best or{}e.best[#e.best+1]={key=key,name=name,frames=tonumber(frames)or 0}end)G.splits_lines(ff,function(key,frames)e.golds[key]=tonumber(frames)end)nJ.list[gi]=e
end
end)return nJ.list
end
function G.splits_put(cV,hf,label)if cV==nil or hf==nil then return false end
local pp=G.splitStore
G.splits_read()
local e={label=label or cV,day=G.pb_today(),golds={}}if hf.best~=nil then
e.best={}for i,sp in ipairs(hf.best)do e.best[i]={key=sp.key,name=sp.name,frames=sp.frames}end
end
for k,v in pairs(hf.golds or{})do e.golds[k]=v end
pp.list[cV]=e
pp.dirty,pp.newest=true,cV
OF.fsb.mark("splits")return true
end
function G.splits_numbers(e)if e==nil then return nil,nil end
local dM=e.best
local pq=dM~=nil and#dM>0 and dM[#dM].frames or nil
return pq,G.sum_of_best(dM,e.golds)end
function G.splits_write(nK)
local nL=G.splitStore
if not nL.dirty then return nil end
nL.dirty=false
local cD,dN,used={},{},0
local function clean(text)return(string.gsub(tostring(text or""),"[\t\n]"," "))end
for ej,e in pairs(nL.list)do
local hg,eQ={},{}for _,nM in ipairs(e.best or{})do
hg[#hg+1]=clean(nM.key).."\t"..clean(nM.name).."\t"..math.floor(tonumber(nM.frames)or 0)end
for k,v in pairs(e.golds or{})do eQ[#eQ+1]=clean(k).."\t"..math.floor(tonumber(v)or 0)end
table.sort(eQ)
local ok,bytes=pcall(string.pack,G.SPLITS_ENTRY,ej,string.sub(clean(e.label),1,200),math.floor(e.day or 0),table.concat(hg,"\n"),table.concat(eQ,"\n"))if ok then
cD[ej]=bytes
dN[#dN+1]=ej
used=used+#bytes
end
end
table.sort(dN,function(a,b)
local oT,oU=nL.list[a].day or 0,nL.list[b].day or 0
if oT~=oU then return oT<oU end
return a<b
end)for _,cW in ipairs(dN)do
if used<=G.SPLITS_BUDGET then break end
if cW~=nL.newest then
used=used-#cD[cW]cD[cW],nL.list[cW]=nil,nil
end
end
local parts={G.SPLITS_MAGIC}for _,gj in ipairs(dN)do
if cD[gj]~=nil then parts[#parts+1]=cD[gj]end
end
local path=G.SPLITS_PATH
return OF.fsb.quiet(function()
local file=nK:get_file(path)if#parts==1 then
if file~=nil then nK:delete_file(path)end
return true
end
if file==nil then file=nK:create_file(path,false)end
if file==nil then return false end
file:set_text_mode(false)file:set_compression(0)file:rewind()
local size=tonumber(file.size)or 0
if size>0 then file:erase(size)end
file:rewind()return file:write_bytes(table.concat(parts))==true
end)==true
end
OF.fsb.register("splits",function(pr)return G.splits_write(pr)end)G.mySplits={}G.runRoute=nil
G.routeTaken=false
G.splitAt=nil
G.seen={}
function G.forget_splits()G.exitFrom=nil
G.mySplits={}G.runRoute=nil
G.routeTaken=false
G.splitAt=nil
G.seen={}G.rivalAt={}G.boardSerial=(G.boardSerial or 0)+1
end
G.PACKET_SPLIT="runsplit"G.rivalAt={}
function G.split_key_ok(key)if type(key)~="string"or#key>4 then return false end
return key=="end"or string.match(key,"^s%d%d?%d?$")~=nil
or string.match(key,"^b[0-3]$")~=nil or string.match(key,"^k[0-2]$")~=nil
end
local function a2(g,key,frames)if J()~=G.ACTIVE then return false end
if type(g)~="number"or g==network_global_index_from_local(0)then return false end
if not G.split_key_ok(key)or type(frames)~="number"then return false end
if G.rivalAt[g]~=nil and G.rivalAt[g][key]~=nil then return false end
local jZ=G.raceClock or 0
if frames<=0 or(jZ>0 and frames>jZ+30)then return false end
local mine=G.rivalAt[g]if mine==nil then
mine={}G.rivalAt[g]=mine
end
mine[key]=frames
local row=G.seen[g]if row~=nil and row.splits[key]~=nil then
row.splits[key]=frames
if row.last~=nil and row.last.key==key then row.last.frames=frames end
G.boardSerial=(G.boardSerial or 0)+1
end
return true
end
G.hear_split_from=a2
function G.relay_split(g,key,frames)if not OF.util.is_host()then return 0 end
local jd=0
for _,nN in ipairs(OF.groups.audience_of("RUN"))do
local oV=gNetworkPlayers[nN]if nN>0 and oV~=nil and oV.globalIndex~=g
and OF.groups.send_to(nN,{ofp=G.PACKET_SPLIT,g=g,s=key,f=frames},"RUN")then
jd=jd+1
end
end
return jd
end
function G.hear_split(data)if OF.util.is_host()then
local oW,g=OF.util.asked_by(data)if oW==nil then return false end
if not aa(oW)then return false end
if not a2(g,data.s,data.f)then return false end
G.relay_split(g,data.s,data.f)return true
end
if not OF.util.from_host(data)then return false end
return a2(data.g,data.s,data.f)end
OF.packet_kind(G.PACKET_SPLIT,{fields={g="gi?",s="str",f="int"}},G.hear_split)
function G.pay_winners(won)
local je=0
for _,row in ipairs(won or{})do
if row.localIndex~=nil
and not(row.globalIndex~=nil and G.doubt[row.globalIndex])then
OF.stats.record_race_win(row.localIndex)je=je+1
end
end
return je
end
function G.saw_split(a8,key,name,frames)if a8==nil or key==nil or type(frames)~="number"then return false end
local row=G.seen[a8]if row==nil then
row={splits={},count=0}G.seen[a8]=row
end
if row.splits[key]~=nil then return false end
local jf=G.rivalAt[a8]if jf~=nil and type(jf[key])=="number"then frames=jf[key]end
row.splits[key]=frames
row.count=(row.count or 0)+1
row.last={key=key,name=name,frames=frames}G.boardSerial=(G.boardSerial or 0)+1
return true
end
local function fg(mo,key)for _,split in ipairs(mo or{})do
if split.key==key then return split.frames,split end
end
return nil
end
G.route_at=fg
function G.take_split(kind,dp,count,frames,index)if not ab or G.run_excluded(0)then return nil end
if G.in_the_run~=nil and not G.in_the_run()then return nil end
if G.finished and kind~="final"then return nil end
if not G.split_wanted(kind,count,nil,dp)then return nil end
if tonumber(frames)==nil then G.read_clock_now()end
frames=math.floor(tonumber(frames)or G.timer or 0)if frames<=0 then return nil end
local key=G.split_key(kind,dp,count)for _,split in ipairs(G.mySplits)do
if split.key==key then return nil end
end
local jg=G.split_book()if not G.routeTaken then
G.runRoute=jg.best
G.routeTaken=true
end
local hh=G.mySplits[#G.mySplits]
local kJ=hh~=nil and hh.key or"start"
local j_=frames-(hh~=nil and hh.frames or 0)
local at=fg(G.runRoute,key)
local delta=at~=nil and(frames-at)or nil
local cE=nil
for index=#G.mySplits,1,-1 do
if G.mySplits[index].delta~=nil then
cE=G.mySplits[index].delta
break
end
end
local fh=kJ..">"..key
local jh=jg.golds[fh]
local split={kind=kind,key=key,name=G.split_name(kind,dp,count,index),frames=frames,seg=j_,segKey=fh,delta=delta,state=G.split_state(delta,cE,j_,jh),fromDelta=cE,at=OF.util.asks(OF.hud,"now")and OF.hud.now()or 0,}if jh==nil or j_<jh then jg.golds[fh]=j_ end
table.insert(G.mySplits,split)G.splitAt=split.at
G.saw_split(network_global_index_from_local(0),key,split.name,frames)if#key<=64 then
if OF.util.is_host()then
G.relay_split(0,key,frames)else
OF.util.send_to_host({ofp=G.PACKET_SPLIT,s=key,f=frames})end
end
if kind~="final"and OF.hud~=nil then
G.run_sound(OF.hud.sound_of(split.state=="best"and"gold"or"split"))end
return split
end
function G.previous_segment()
local hi=G.mySplits[#G.mySplits]if hi==nil then return nil end
local gk,dO="start",0
for _,split in ipairs(G.runRoute or{})do
if G.seg_key(gk,split.key)==hi.segKey then
local diff=hi.seg-(split.frames-dO)
local nO=hi.state=="best"and"best"or(diff<0 and"aheadGain"or"behindLose")return diff,nO
end
gk,dO=split.key,split.frames
end
return nil
end
function G.keep_split_book(kK)if#G.mySplits==0 then return false end
local ek=G.split_book()
local nP=G.mySplits[#G.mySplits]
local had=ek.best~=nil and ek.best[#ek.best]or nil
local kept=kK and(had==nil or nP.frames<(tonumber(had.frames)or 0))if kept then
local j0={}for index,split in ipairs(G.mySplits)do
j0[index]={key=split.key,name=split.name,frames=split.frames}end
ek.best=j0
end
G.keep_golds(ek.golds,G.mySplits)G.splits_put(G.current_slot(),ek,G.current_label())return kept
end
function G.split_rows(most)most=most or 5
local rows={}
local done=G.mySplits
local cc=G.runRoute
if not G.routeTaken then cc=G.split_book().best end
local eD=1
if cc~=nil then
for index=#done,1,-1 do
local found=nil
for r,split in ipairs(cc)do
if split.key==done[index].key then found=r break end
end
if found~=nil then eD=found+1 break end
end
end
local bx={}if cc~=nil and not G.finished then
for r=eD,#cc do
local taken=false
for _,split in ipairs(done)do
if split.key==cc[r].key then taken=true break end
end
if not taken then bx[#bx+1]=cc[r]end
end
end
local fi=math.min(#bx,(#done>0)and 1 or most)
local fj=math.min(#done,most-fi)fi=math.min(#bx,most-fj)for index=#done-fj+1,#done do
local split=done[index]rows[#rows+1]={name=split.name,frames=split.frames,delta=split.delta,state=split.state,split=split}end
for index=1,fi do
local split=bx[index]rows[#rows+1]={name=split.name,frames=split.frames,upcoming=true}end
return rows
end
function G.observe_runners()if J()~=G.ACTIVE then return end
local dP=G.raceClock or 0
local stars=G.counts_stars()for _,entry in ipairs(OF.util.connected_players())do
local lo=entry.localIndex
if lo~=0 and aa(lo)then
local g=network_global_index_from_local(lo)
local row=G.seen[g]if row==nil then
row={splits={},count=0}G.seen[g]=row
end
local oX=entry.np
local level=oX~=nil and oX.currLevelNum or nil
local ia=G.posted_time(lo)if dP>0 then
if stars then
local got=G.stars_got(lo)row.got=row.got or 0
while row.got<got do
row.got=row.got+1
if G.split_wanted("star",row.got,nil,level)then
G.saw_split(g,"s"..row.got,G.split_name("star",level,row.got),dP)end
end
end
if row.level~=nil and level~=row.level then
if stars and G.is_exit_course(row.level)and G.FIGHTS[level]==nil
and(row.got or 0)>(row.gotIn or 0)and G.split_wanted("exit",row.got)then
G.saw_split(g,G.split_key("exit",row.level,row.got),G.split_name("exit",row.level,row.got),dP)end
row.gotIn=row.got or 0
local into=G.FIGHTS[level]if into~=nil then
G.saw_split(g,G.split_key("stage",level),G.split_name("stage",level),dP)end
local out=G.FIGHTS[row.level]if out~=nil and out.key~=nil and level==LEVEL_CASTLE then
G.saw_split(g,out.key,G.split_name("key",row.level,row.got or 0),dP)end
end
end
if level~=nil then row.level=level end
if G.is_goal_level(level)then row.goalAt=ae()end
if ia>0 and row.splits["end"]==nil then
G.saw_split(g,"end",G.split_name("final",gGlobalSyncTable.ofRunLevel or level,row.got or 0),ia)end
end
end
end
local function c5(row)return row.seen~=nil and(row.seen.count or 0)or 0
end
local function hj(a,b)
local af,ps=a.posted>0,b.posted>0
if af~=ps then return af end
local nQ,nR=a.globalIndex,b.globalIndex
if af then
if a.posted~=b.posted then return a.posted<b.posted end
if nQ~=nR then return nQ<nR end
return a.departed==true and b.departed~=true
end
if(a.got or 0)~=(b.got or 0)then return(a.got or 0)>(b.got or 0)end
local ac,bc=c5(a),c5(b)if ac~=bc then return ac>bc end
local at=a.seen~=nil and a.seen.last~=nil and a.seen.last.frames or math.huge
local oY=b.seen~=nil and b.seen.last~=nil and b.seen.last.frames or math.huge
if at~=oY then return at<oY end
return nQ<nR
end
function G.race_rows()
local rows={}
local stars=G.counts_stars()for _,entry in ipairs(OF.util.connected_players())do
local ib=entry.localIndex
local taken=G.line_taken()
local mp=taken and aa(ib)or(not taken and OF.util.can_play(ib,G.KIND_RUN))if mp then
local g=network_global_index_from_local(ib)
local fk=G.side_of(ib)
local got=nil
if stars then
got=fk>0 and G.is_team_run()and G.team_got(fk)or G.stars_got(ib)end
rows[#rows+1]={localIndex=ib,globalIndex=g,name=G.side_label(fk,entry.np.name),posted=G.posted_time(ib),side=fk>0 and fk or nil,got=got,seen=G.seen[g],you=ib==0,}end
end
for _,ji in ipairs(G.departed)do
rows[#rows+1]={globalIndex=ji.globalIndex,name=ji.name,posted=ji.time,departed=true,you=false}end
for _,row in ipairs(rows)do
if row.posted>0 then row.posted=G.side_time_or(row.side,row.posted)end
end
table.sort(rows,hj)
local bY=rows[1]for place,row in ipairs(rows)do
row.place=place
local before=rows[place-1]if before~=nil and row.posted>0 and row.posted==before.posted then
row.place,row.tied,before.tied=before.place,true,true
end
local el=row.seen~=nil and row.seen.last or nil
row.split=el~=nil and el.name or nil
if place>1 and bY~=nil then
if row.posted>0 and bY.posted>0 then
row.gap=row.posted-bY.posted
elseif el~=nil and bY.seen~=nil and bY.seen.splits[el.key]~=nil then
row.gap=el.frames-bY.seen.splits[el.key]end
end
end
return rows
end
G.BOARD_EVERY=6
G.boardBuilds=0
function G.race_board()
local frame=get_global_timer~=nil and get_global_timer()or 0
local cache=G.boardCache
local current=J()if cache~=nil and cache.serial==G.boardSerial and cache.state==current
and frame>=cache.frame and frame-cache.frame<G.BOARD_EVERY then
return cache.rows
end
local rows=G.race_rows()G.boardBuilds=G.boardBuilds+1
G.boardCache={rows=rows,serial=G.boardSerial,state=current,frame=frame}return rows
end
function G.field_size()
local count=0
local taken=G.line_taken()for _,entry in ipairs(OF.util.connected_players())do
if taken then
if aa(entry.localIndex)then count=count+1 end
elseif OF.util.can_play(entry.localIndex,G.KIND_RUN)then
count=count+1
end
end
return count
end
function G.delta_text(frames)if frames==nil then return"-"end
local lp=frames<0 and"-"or"+"
local fl=math.floor(math.abs(frames)*10/30)
local seconds=math.floor(fl/10)if seconds<60 then
return string.format("%s%.0f.%.0f",lp,seconds,fl%10)end
return string.format("%s%.0f:%02.0f.%.0f",lp,math.floor(seconds/60),seconds%60,fl%10)end
G.EMPTY_RACE_SECONDS=60
G.EMPTY_SAID="Everybody left the race - it is over."G.emptyFrames=0
function G.racers_on_line()
local n=0
for _,entry in ipairs(OF.util.connected_players())do
if aa(entry.localIndex)then n=n+1 end
end
return n
end
function G.field_empty_step()if G.racers_on_line()>0 then
G.emptyFrames=0
return false
end
G.emptyFrames=G.emptyFrames+1
if G.emptyFrames<G.EMPTY_RACE_SECONDS*30 then return false end
G.emptyFrames=0
OF.groups.toast("RUN",G.EMPTY_SAID,"info",6)G.stop(true)return true
end
local function fW()if not OF.util.is_host()then return end
G.note_frame()
local current=J()if current==G.OFF then G.screenHeld=nil return end
G.team_host_frame()if current==G.COUNTDOWN then
G.screenHeld=G.screenHeld or ae()if ae()-G.screenHeld<G.SCREEN_WAIT
and OF.util.asks(OF.transition,"any_up")and OF.transition.any_up(aU())then
aS()end
local ic=cl()
local jj=G.GO_LEAD_FRAMES/30
if G.goClock==nil and ic>=ai-jj
and G.field_ready(ic+jj)then
G.goClock=ae()+jj
OF.groups.send("RUN",{ofp=G.PACKET_GO,f=G.GO_LEAD_FRAMES})end
if G.gun_gone()then
G.free_the_unloaded()G.say_word("ofRunState",G.ACTIVE)aS()G.deal_latecomers(aU())end
elseif current==G.ACTIVE then
if G.raceAt~=nil then
local frames=math.floor((ae()-G.raceAt)*30)if frames-dd>=30 then
dd=frames
G.say_word("ofRunElapsed",frames)end
end
if G.field_empty_step()then return end
if c0()then
G.say_word("ofRunState",G.RESULTS)aS()end
elseif current==G.RESULTS then
if cl()>=dC then
G.say_word("ofRunState",G.OFF)aS()O.hold_contact(G.OFF)end
end
end
local function bz(tag,lq,aB)if aB==G.OFF and OF.util.asks(OF.net,"lead_settle")then
OF.net.lead_settle()end
if lq==aB then return end
G.forget_places()aY=nil
G.forget_red_coin_star()G.forget_koopa_racer()G.forget_refused_copies()G.forget_missions()if G.forget_own~=nil then G.forget_own()end
if G.ghost_forget_recording~=nil then G.ghost_forget_recording()end
G.forget_owed_room()if aB==G.OFF or aB==G.COUNTDOWN then
T=nil
G.forget_times()end
if aB==G.OFF then
ab=false
G.goClock=nil
G.castleNote=false
cS=nil
end
local dq=OF.util.asks(OF.hud,"now")and OF.hud.now()or 0
if aB==G.COUNTDOWN then
G.forget_splits()G.countAt,G.goAt,G.cardAt,G.resultsAt=dq,nil,nil,nil
G.timedAtCredits,G.underRecord=false,nil
G.recordAtGun,G.recordSaid=nil,false
elseif aB==G.ACTIVE then
G.goAt=dq
G.recordAtGun=G.published_record()G.recordSaid=false
elseif aB==G.RESULTS then
G.resultsAt=dq
end
if aB==G.COUNTDOWN then
G.timer=0
G.screenHeld=nil
G.goClock=nil
G.startedAt=nil
G.raceAt=nil
ab=true
b5=false
G.finished=false
G.lastPbBeaten=false
G.countSaid=false
bk,aR=false,false
OF.util.publish_row(0,"ofRunTime",0)
OF.util.publish_row(0,"ofRunGot",0)
OF.util.publish_row(0,"ofRunMine","0")G.forget_counted()elseif aB==G.ACTIVE then
G.timer=0
G.startedAt=nil
if ab and G.goClock~=nil then
G.raceAt=math.min(G.goClock,ae())elseif ab then
G.raceAt=ae()else
G.raceAt=nil
end
G.finished=false
b5=false
G.countSaid=false
bk,aR=false,false
if ab then eK()end
G.publish_line()if not G.run_excluded(0)then
play_character_sound(gMarioStates[0],CHAR_SOUND_HERE_WE_GO)end
G.hear_the_count(nil)G.run_sound(OF.sounds.SHOT)elseif aB==G.RESULTS then
local eR=G.results()
local won=G.winners(eR)for _,row in ipairs(won)do
if row.localIndex==0 then OF.celebrate.win()end
end
if#eR>0 and OF.util.is_host()then
G.pay_winners(won)fQ(G.fastest_clock(eR),eR)end
end
end
G.PACKET_SET="runset"
local function fX(data)if data==nil or data.ofp~=G.PACKET_SET then return end
if not OF.util.from_host(data)then return end
if G.muted_out(0)then return end
local value=data.out==1
for _,key in ipairs(G.keys_of(G.kind_of_code(data.k)))do
dH(key,value)end
end
hook_event(HOOK_ON_PACKET_RECEIVE,fX)
local function fY(data)if data==nil or data.ofp~=G.PACKET_ASK then return end
if not OF.util.is_host()then return end
local eS,c6=OF.util.asked_by(data)if eS==nil then return end
if OF.perms.tier(eS)<OF.perms.required("speedrun",eS)then
OF.notify.send_to(c6,"Your rank cannot do that.","bad",5)return
end
local target=OF.util.local_from_global(data.who)
local may,lr=OF.util.may_act_on(eS,target)if not may then
OF.util.tell_asker(c6,lr)return
end
G.set_excluded(target,data.out==1,G.kind_of_code(data.k))end
hook_event(HOOK_ON_PACKET_RECEIVE,fY)
local function fm(data)if data==nil or data.ofp~=G.PACKET_STOP then return end
if not OF.util.is_host()then return end
local eT,fZ=OF.util.asked_by(data)if eT==nil then return end
if OF.perms.tier(eT)<OF.perms.required("end_round",eT)then
OF.notify.send_to(fZ,"Your rank cannot do that.","bad",5)return
end
G.stop(false,eT)end
hook_event(HOOK_ON_PACKET_RECEIVE,fm)
function G.heard_word(key,value)
local h=G.heard[key]
local was=h~=nil and h.v or nil
G.heard[key]={v=value}
OF.util.pass_memo_bump()if key=="ofRunState"then
bz(key,was or G.OFF,value or G.OFF)elseif key=="ofRunElapsed"then
if value~=was and type(value)=="number"then az(value)end
end
end
function O.client_key(key,lt,lu)if OF.util.is_host()then return true end
if OF.util.asks(OF.guard,"pre_fence")and OF.guard.pre_fence()then
G.heard_word(key,lt)else
if G.heard[key]==nil then G.heard[key]={v=lu}end
OF.util.pass_memo_bump()G.wordsIgnored=(G.wordsIgnored or 0)+1
end
return false
end
function G.snapshot_words()if OF.util.is_host()then return 0 end
local taken=0
for key in pairs(G.WORD_KEYS)do
if G.heard[key]==nil then
G.heard[key]={v=gGlobalSyncTable[key]}
OF.util.pass_memo_bump()taken=taken+1
end
end
return taken
end
hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.asks(OF.net,"on_fenced")then OF.net.on_fenced("speedrun words",G.snapshot_words)end
end)hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if type(data)~="table"or data.ofp~=G.PACKET_WORD then return end
if not OF.util.from_host(data)then return end
local key=data.k
if type(key)~="string"or not G.WORD_KEYS[key]then return end
local value=data.v
if key=="ofRunState"then
if not(value==G.OFF or value==G.COUNTDOWN or value==G.ACTIVE
or value==G.RESULTS)then return end
elseif key=="ofRunElapsed"then
if type(value)~="number"or value~=value or value<0 then return end
elseif value~=nil and type(value)~="string"then
return
end
G.heard_word(key,value)end)hook_on_sync_table_change(gGlobalSyncTable,"ofRunState",0,
function(tag,ie,ig)if OF.util.asks(OF.guard,"repair")and OF.guard.repair("ofRunState")then
return
end
if not O.client_key("ofRunState",ig,ie)then return end
bz(tag,ie,ig)end)hook_on_sync_table_change(gGlobalSyncTable,"ofRunElapsed",0,
function(tag,ih,fo)if OF.util.asks(OF.guard,"repair")and OF.guard.repair("ofRunElapsed")then
return
end
if not O.client_key("ofRunElapsed",fo,ih)then return end
if fo==ih then return end
az(fo)end)
local finish
function G.finish_run(reason)return finish(reason)end
local dQ
function G.read_clock_now()if J()~=G.ACTIVE or G.raceAt==nil then return G.timer end
local now=a6()if now~=nil and now>(G.timer or 0)then
G.timer=now
G.raceClock=now
end
return G.timer
end
local function dR()if J()==G.ACTIVE then
G.raceClock=a6()or 0
G.timer=G.raceClock
return
end
local from=G.raceAt
if J()~=G.ACTIVE then
if G.startedAt==nil then G.startedAt=ae()end
from=G.startedAt
end
if from==nil then
G.timer=0
return
end
local seconds=ae()-from
if seconds<0 then seconds=0 end
G.timer=math.floor(seconds*30+0.5)end
local function ii()if G.finished then return end
if not OF.util.can_play(0,G.KIND_RUN)then return end
if not bk then
local best=G.current_best()if best~=nil and G.timer>best then
bk=true
end
end
if not aR then
local record=G.published_record()if record~=nil and G.timer>record.time then
aR=true
end
end
end
do
function G.hears_run()
local current=J()if current~=G.COUNTDOWN and current~=G.ACTIVE then
return false
end
return OF.groups.of(0)==OF.groups.RUN
end
function G.run_sound(sound)if sound==nil or not G.hears_run()then return nil end
OF.sounds.play(sound)return sound
end
local cd=nil
function G.hear_the_count(frames)if type(frames)~="number"then
cd=nil
return nil
end
local left=math.ceil(frames/30)if left<1 or left==cd then return nil end
if not OF.util.asks(OF.gamemodes,"count_sound")then return nil end
local played=G.run_sound(OF.gamemodes.count_sound(left))if played~=nil then cd=left end
return played
end
end
function G.record_news()if J()~=G.RESULTS or G.recordSaid then return false end
local now=G.published_record()if now==nil then return false end
local was=G.recordAtGun
if was~=nil and now.time>=was.time then return false end
G.recordSaid=true
if was~=nil then
G.note("@ takes the lobby record - @ off it","good",now.name,G.gap_text(was.time-now.time))else
G.note("@ sets the first lobby record: @","good",now.name,G.format_time(now.time))end
return true
end
local function fp()
local current=J()if not G.seatEnrolled then G.enrol_seat_forgetting()end
if not OF.util.is_host()then G.sample_host_ping()end
ef()c_()G.note_mission()fT()G.red_coin_tick()G.koopa_tick()G.mission_stock_tick()G.whirlpool_frame()G.snowman_frame()dQ()if G.own_frame~=nil then G.own_frame()end
G.hold_castle_gates()if G.castleHeld~=nil then
local here=gNetworkPlayers[0]
local lv=here~=nil and((here.currLevelNum or 0)*16+(here.currAreaIndex or 0))or 0
if lv~=G.doorsNotedAt then
G.doorsNotedAt=lv
G.note_doors()end
end
if G.ghost_frame~=nil then G.ghost_frame()end
if G.runner_ghosts_frame~=nil then G.runner_ghosts_frame()end
dm()if current==G.ACTIVE then
G.raceClock=a6()or 0
G.observe_runners()end
G.record_news()if current==G.COUNTDOWN then
local ij=OF.util.asks(OF.transition,"active")and OF.transition.active()if ij then G.startedAt=nil end
dR()if not ij then G.hear_the_count(br-(G.timer or 0))end
elseif current==G.ACTIVE and not G.finished then
dR()ii()if G.mode()==G.MODE_STARS
and G.star_target()>0 and not G.countSaid
and G.count_met()then
G.countSaid=true
G.note("@ stars - now Bowser in the Sky","good",tostring(G.star_target()))G.run_sound(OF.sounds.CHIME)end
G.team_follow()elseif current==G.RESULTS and not G.finished then
G.team_follow()end
end
local function bp()
local mj=OF.groups
if mj==nil or type(mj.mine)~="function"then return true end
local g=mj.mine()if g==mj.FREE and type(mj.has_list)=="function"and not mj.has_list(mj.RUN)then return true end
return g==mj.RUN and(type(mj.plays)~="function"or mj.plays(0))end
G.in_the_run=bp
function finish(reason)if G.finished then return end
if G.run_excluded(0)then return end
if not bp()then return end
if not ab and G.refuses_latecomers()then return end
G.finished=true
G.read_clock_now()if G.forcedTime~=nil and G.forcedTime>0 then
G.timer=G.forcedTime
end
if G.timer>0 then
OF.util.publish_row(0,"ofRunTime",G.timer)O.wrote("ofRunTime")end
local here=gNetworkPlayers[0]G.take_split("final",here~=nil and here.currLevelNum or 0,G.count_now(),G.timer)G.lastBest=G.current_best()if G.timer>0
and(G.lastBest==nil or G.timer<G.lastBest)then
cr(G.timer)G.lastPbBeaten=true
end
G.keep_split_book(G.lastPbBeaten)if G.ghost_keep~=nil and reason~="team"then
G.ghost_keep(G.lastPbBeaten,G.current_slot(),G.timer)end
G.finishReason=reason
G.cardAt=nil
local record=G.published_record()
local c7=record~=nil and G.timer>0
and G.timer<record.time
G.underRecord=c7 and(record.time-G.timer)or nil
G.run_sound(OF.sounds.FINISH)if c7 then
G.run_sound(OF.sounds.RECORD)elseif G.lastPbBeaten then
G.run_sound(OF.sounds.BEST)end
end
local function ik(mq,here)return mq~=nil and here~=nil
and mq.currLevelNum==here.currLevelNum
and mq.currAreaIndex==here.currAreaIndex
and mq.currActNum==here.currActNum
end
local function bh()
local eo=0
local here=gNetworkPlayers[0]if here==nil then return 0 end
for _,entry in ipairs(aU())do
local i=entry.localIndex
if i~=0
and G.row_time(i)<=0
and ik(entry.np,here)then
eo=eo+1
end
end
return eo
end
local dS={[LEVEL_BOB]={[0]=true},[LEVEL_WF]={[0]=true},[LEVEL_BBH]={[0]=true,[1]=true,[4]=true},[LEVEL_LLL]={[0]=true,[1]=true},[LEVEL_SL]={[1]=true},[LEVEL_SSL]={[3]=true},[LEVEL_THI]={[5]=true},}
local function il(m4)
local here=gNetworkPlayers[0]if m4==nil or here==nil then return false end
local stars=dS[here.currLevelNum]if stars==nil then return false end
local index=OF.util.star_act_index(m4)if index==nil then return false end
return stars[index]==true
end
function G.is_boss_star(jk,index)
local stars=dS[jk]if stars==nil or index==nil then return false end
return stars[index]==true
end
local function f_(oZ,own)if G.mode()~=G.MODE_STARS then return end
if J()~=G.ACTIVE then return end
if own then return end
OF.reserve.coin_again(oZ,bh())end
local function bR(m,fq,cF,hk,own)if m==nil or m.playerIndex~=0 then return end
if not bp()then return end
if cF==INTERACT_COIN then
f_(fq,own)return
end
if cF~=INTERACT_STAR_OR_KEY then return end
if hk~=true then return end
if J()~=G.ACTIVE then return end
local mode=G.mode()if not own and OF.reserve.free_here()then
OF.reserve.again(fq,bh(),nil,il(fq))end
if not ab and G.refuses_latecomers()then
if not b5 then
b5=true
G.note("This run started before you arrived - it is not yours to finish","warn")end
return
end
fU(fq)if G.mode()==G.MODE_STARS and fq~=nil
and OF.util.optional("obj_has_behavior_id",0,fq,id_bhvBowserKey)~=0 then
G.take_split("key",gNetworkPlayers[0].currLevelNum,G.stars_got(0))G.note_own_key(gNetworkPlayers[0].currLevelNum)end
if G.ends_at_bowser()then
if not G.ends_here(gNetworkPlayers[0].currLevelNum)then return end
if not G.count_met()then
G.note("@ - not enough stars for this category yet","warn",
OF.lang.fill("@ of @",tostring(G.count_now()),tostring(G.star_target())))return
end
finish("Bowser is down!")return
end
if mode==G.MODE_STAR then
local wanted=(gGlobalSyncTable.ofRunAct or 1)-1
local got=OF.util.star_act_index(fq)if gNetworkPlayers[0].currLevelNum~=(gGlobalSyncTable.ofRunLevel or 0)then
return
end
if got~=nil and got~=wanted then
local name=G.star_name(
OF.util.course_of_level(gNetworkPlayers[0].currLevelNum),got+1)name=G.star_title(name)G.note("Wrong star@ - the race is still on.","warn",(name~=nil and name~="")and(" ("..name..")")or"")return
end
finish()return
end
finish()end
G.OWN_SCAN_EVERY=5
G.COIN_STAR_INDEX=6
G.OWN_1UP_REACH=67
G.OWN_SECRET_REACH=137
local al={}
local cX={}
local ep={}
local ce={}
local aC=0
G.ownStars=0
G.OWN_1UPS={"id_bhv1Up","id_bhv1upWalking","id_bhv1upRunningAway","id_bhv1upSliding","id_bhv1upJumpOnApproach","id_bhvHidden1up","id_bhvHidden1upInPole"}G.OWN_MOVING={"id_bhvMovingYellowCoin","id_bhvMovingBlueCoin","id_bhvBlueCoinJumping","id_bhvBlueCoinSliding","id_bhvSingleCoinGetsSpawned"}G.OWN_RED_STARS={"id_bhvHiddenRedCoinStar","id_bhvBowserCourseRedCoinStar"}
function G.forget_own()al,cX,ep,ce={},{},{},{}aC=0
G.ownStars=0
G.ownKeys={}end
function G.owns_pickups()return false
end
local function dT(m5,name)
local id=_G[name]if m5==nil or id==nil then return false end
local got=OF.util.optional("obj_has_behavior_id",0,m5,id)return got~=nil and got~=0 and got~=false
end
local function lw(o_,names)for _,name in ipairs(names)do
if dT(o_,name)then return true end
end
return false
end
local function bA()
local nS=gNetworkPlayers[0]if nS==nil then return"0:0"end
return tostring(nS.currLevelNum or 0)..":"..tostring(nS.currAreaIndex or 0)end
function G.own_spot_key(ly,kind)
local function q(v)return math.floor((tonumber(v)or 0)/16+0.5)end
return bA()..":"..kind..":"..q(ly.oPosX)..":"..q(ly.oPosY)..":"..q(ly.oPosZ)end
function G.own_star_key(m6)
local index=OF.util.star_act_index(m6)
local o0=gNetworkPlayers[0]
local level=o0~=nil and o0.currLevelNum or 0
if index==nil then return G.own_spot_key(m6,"star")end
return"star:"..tostring(level)..":"..tostring(index)end
function G.own_taken(key)return al[key]==true
end
local function bq(key)if al[key]then return end
al[key]=true
local here=bA()cX[here]=(cX[here]or 0)+1
end
local function hide(m7)if OF.util.asks(OF.arena,"hush")then return OF.arena.hush(m7)end
m7.oIntangibleTimer=-1
return true
end
local function kL(lz)if spawn_non_sync_object==nil or id_bhvGoldenCoinSparkles==nil then return end
OF.util.optional("spawn_non_sync_object",nil,id_bhvGoldenCoinSparkles,E_MODEL_SPARKLES,lz.oPosX or 0,lz.oPosY or 0,lz.oPosZ or 0,nil)end
local function fs(name)
local id=_G[name]if id==nil then return 0 end
return tonumber(OF.util.optional("obj_count_objects_with_behavior_id",0,id))or 0
end
local function ft(names)for _,name in ipairs(names)do
local id=_G[name]if id~=nil then
local m8=OF.util.optional("obj_get_first_with_behavior_id",nil,id)if m8~=nil then return m8 end
end
end
return nil
end
function G.own_star_at(anchor)if anchor==nil or id_bhvStar==nil then return nil end
local params=anchor.oBehParams or 0
OF.util.optional("play_puzzle_jingle",nil)return OF.util.optional("spawn_non_sync_object",nil,id_bhvStar,E_MODEL_STAR,anchor.oPosX or 0,anchor.oPosY or 0,anchor.oPosZ or 0,
OF.util.spawn_setup(function(o)o.oBehParams=params end))end
function G.own_take_coin(m,dU)if m==nil or dU==nil then return false end
local moving=lw(dU,G.OWN_MOVING)
local key=G.own_spot_key(dU,"coin")if not moving and al[key]then
hide(dU)return false
end
local value=math.max(1,math.floor(tonumber(dU.oDamageOrCoinValue)or 1))
local before=m.numCoins or 0
m.numCoins=before+value
m.healCounter=(m.healCounter or 0)+4*value
kL(dU)if moving then
OF.util.optional("obj_mark_for_deletion",nil,dU)else
bq(key)hide(dU)end
local need=(gLevelValues~=nil and gLevelValues.coinsRequiredForCoinStar)or 100
local o1=gNetworkPlayers[0]
local course=o1~=nil and o1.currCourseNum or 0
if course>=1 and course<=15 and before<need and m.numCoins>=need then
OF.util.optional("bhv_spawn_star_no_level_exit",nil,m.marioObj,G.COIN_STAR_INDEX,false)end
if dT(dU,"id_bhvRedCoin")then G.own_red_coin()end
return true
end
function G.own_red_coin()
local here=bA()
local got=(ep[here]or 0)+1
ep[here]=got
local total=fs("id_bhvRedCoin")if total<=0 then total=8 end
if SOUND_MENU_COLLECT_RED_COIN~=nil then
local step=math.max(0,math.min(7,got-1))
OF.util.optional("play_sound",nil,SOUND_MENU_COLLECT_RED_COIN+step*65536,gGlobalSoundSource or{x=0,y=0,z=0})end
if got==total then G.own_star_at(ft(G.OWN_RED_STARS))end
return got
end
function G.own_take_star(m,dV)if m==nil or dV==nil then return false end
if(m.health or 0)<256 then return false end
local key=G.own_star_key(dV)if al[key]then
hide(dV)return false
end
bq(key)hide(dV)G.ownStars=G.ownStars+1
local ms=gNetworkPlayers[0]
local level=ms~=nil and ms.currLevelNum or 0
local course=ms~=nil and ms.currCourseNum or 0
local index=OF.util.star_act_index(dV)or 0
local fu=gServerSettings or{}
local gl=fu.stayInLevelAfterStar==(STAR_NON_STOP or 2)
local bZ=OF.util.has_flag(dV.oInteractionSubtype or 0,INT_SUBTYPE_NO_EXIT or 0)
local lA=level==LEVEL_BOWSER_1 or level==LEVEL_BOWSER_2 or level==LEVEL_BOWSER_3
if not lA and(fu.stayInLevelAfterStar or 0)~=0 then bZ=true end
if not gl then OF.util.optional("mario_stop_riding_and_holding",nil,m)end
if not bZ then
m.hurtCounter,m.healCounter=0,0
if(m.capTimer or 0)>1 then m.capTimer=1 end
end
local dW=bZ and ACT_STAR_DANCE_NO_EXIT or ACT_STAR_DANCE_EXIT
local flags=m.action or 0
if OF.util.has_flag(flags,ACT_FLAG_SWIMMING or 0)or OF.util.has_flag(flags,ACT_FLAG_METAL_WATER or 0)then
dW=ACT_STAR_DANCE_WATER
end
if OF.util.has_flag(flags,ACT_FLAG_AIR or 0)then dW=ACT_FALL_AFTER_STAR_GRAB end
if m.marioObj~=nil and id_bhvStarKeyCollectionPuffSpawner~=nil then
OF.util.optional("spawn_non_sync_object",nil,id_bhvStarKeyCollectionPuffSpawner,E_MODEL_NONE,m.pos.x,m.pos.y,m.pos.z,nil)end
m.interactObj=dV
m.usedObj=dV
OF.util.optional("set_last_star_or_key",nil,0)
OF.util.optional("set_last_completed_course_num",nil,course)
OF.util.optional("set_last_completed_star_num",nil,index+1)
local file=(tonumber(OF.util.optional("get_current_save_file_num",1))or 1)-1
if index>=0 and index<=6 then
OF.util.optional("save_file_set_star_flags",nil,file,course-1,math.floor(2^index))
local total=OF.util.optional("save_file_get_total_star_count",nil,file,(COURSE_MIN or 1)-1,(COURSE_MAX or 25)-1)if type(total)=="number"then
for i=0,(MAX_PLAYERS or 16)-1 do
if gMarioStates[i]~=nil then gMarioStates[i].numStars=total end
end
end
end
if not bZ then
OF.util.optional("drop_queued_background_music",nil)
OF.util.optional("fadeout_level_music",nil,126)end
OF.util.optional("play_sound",nil,SOUND_MENU_STAR_SOUND,m.marioObj~=nil and m.marioObj.header.gfx.cameraToObject or gGlobalSoundSource)
OF.util.optional("update_mario_sound_and_camera",nil,m)
OF.util.optional("save_file_do_save",nil,file,true)if not(bZ and gl)and dW~=nil then
OF.util.optional("set_mario_action",nil,m,dW,bZ and 1 or 0)end
bR(m,dV,INTERACT_STAR_OR_KEY,true,true)return true
end
function G.own_allow(m,gm,cG)if m==nil or gm==nil or not G.owns_pickups()then return nil end
if cG==INTERACT_COIN then
if m.playerIndex==0 then
G.own_take_coin(m,gm)bR(m,gm,INTERACT_COIN,true,true)end
return false
end
if cG==INTERACT_STAR_OR_KEY then
if dT(gm,"id_bhvBowserKey")or dT(gm,"id_bhvGrandStar")then return nil end
if m.playerIndex==0 then G.own_take_star(m,gm)end
return false
end
return nil
end
local function cH(m,j1,j2)if m==nil or m.pos==nil or j1==nil then return false end
local dx,dz=(j1.oPosX or 0)-m.pos.x,(j1.oPosZ or 0)-m.pos.z
if dx*dx+dz*dz>j2*j2 then return false end
local dy=(j1.oPosY or 0)-m.pos.y
return dy>-60 and dy<190
end
local function hl(j3)
local flags=j3.activeFlags
if type(flags)=="number"and ACTIVE_FLAG_DORMANT~=nil
and OF.util.has_flag(flags,ACTIVE_FLAG_DORMANT)then
return false
end
local jl=j3.header~=nil and j3.header.gfx~=nil and j3.header.gfx.node or nil
if jl~=nil and type(jl.flags)=="number"and OF.util.has_flag(jl.flags,GRAPH_RENDER_INVISIBLE or 16)then
return false
end
return true
end
local function gn(name,fn,a,b)
local id=_G[name]if id==nil or obj_get_first_with_behavior_id==nil then return end
local j4=obj_get_first_with_behavior_id(id)
local guard=0
while j4~=nil and guard<200 do
guard=guard+1
fn(j4,a,b)j4=obj_get_next_with_same_behavior_id(j4)end
end
function G.own_take_1up(m,lB)
local key=G.own_spot_key(lB,"1up")if al[key]then hide(lB)return false end
bq(key)hide(lB)m.numLives=(m.numLives or 0)+1
if gLevelValues~=nil and OF.util.flag(gLevelValues.mushroom1UpHeal)==1 then
m.healCounter,m.hurtCounter=31,0
end
OF.util.optional("play_sound",nil,SOUND_GENERAL_COLLECT_1UP,gGlobalSoundSource or{x=0,y=0,z=0})return true
end
function G.own_take_secret(m,lC)
local key=G.own_spot_key(lC,"secret")if al[key]then hide(lC)return false end
bq(key)hide(lC)
local here=bA()
local got=(ce[here]or 0)+1
ce[here]=got
local total=fs("id_bhvHiddenStarTrigger")if total<=0 then total=5 end
if SOUND_MENU_COLLECT_SECRET~=nil then
local step=math.max(0,math.min(4,got-1))
OF.util.optional("play_sound",nil,SOUND_MENU_COLLECT_SECRET+step*65536,gGlobalSoundSource or{x=0,y=0,z=0})end
if got==total then G.own_star_at(ft({"id_bhvHiddenStar"}))end
return true
end
function O.own_1up_visit(j5,m,mt)j5.oIntangibleTimer=-1
if mt and hl(j5)and cH(m,j5,G.OWN_1UP_REACH)then
G.own_take_1up(m,j5)end
end
function O.own_secret_visit(j6,m,mu)j6.oIntangibleTimer=-1
if mu and hl(j6)and cH(m,j6,G.OWN_SECRET_REACH)then
G.own_take_secret(m,j6)end
end
function G.own_frame()if not G.owns_pickups()then return end
local m=gMarioStates[0]if m==nil then return end
local j7=(m.health or 0)>=256
for _,name in ipairs(G.OWN_1UPS)do
gn(name,O.own_1up_visit,m,j7)end
gn("id_bhvHiddenStarTrigger",O.own_secret_visit,m,j7)aC=aC+1
if aC<G.OWN_SCAN_EVERY then return end
aC=0
if(cX[bA()]or 0)<=0 or obj_get_first==nil then return end
local dX=obj_get_first(OBJ_LIST_LEVEL or 6)
local guard=0
while dX~=nil and guard<1200 do
guard=guard+1
if hl(dX)then
local kind=dX.oInteractType
if kind==INTERACT_COIN then
if al[G.own_spot_key(dX,"coin")]then hide(dX)end
elseif kind==INTERACT_STAR_OR_KEY then
if al[G.own_star_key(dX)]then hide(dX)end
end
end
dX=obj_get_next(dX)end
end
G.RUN_LOCKED={teleport_self=true,waypoint_use=true}
function G.locks_feature(kM)if not G.RUN_LOCKED[kM]then return false end
local current=J()if current~=G.COUNTDOWN and current~=G.ACTIVE then return false end
if not ab or G.finished then return false end
if G.run_excluded(0)then return false end
return true
end
if OF.perms~=nil and type(OF.perms.can)=="function"and not OF.perms.runLocked then
local can=OF.perms.can
OF.perms.runLocked=true
OF.perms.can=function(gp,...)if G.locks_feature(gp)then return false end
return can(gp,...)end
end
G.CASTLE_GATES={{"gLevelValues","infiniteStairsRequirement",32767},{"gBehaviorValues","MipsStar1Requirement",32767},{"gBehaviorValues","MipsStar2Requirement",32767},{"gBehaviorValues","ToadStar1Requirement",65535},{"gBehaviorValues","ToadStar2Requirement",65535},{"gBehaviorValues","ToadStar3Requirement",65535},{"gBehaviorValues","GrateStarRequirement",65535},}G.castleHeld=nil
function G.own_castle()return false
end
function G.save_total()
local file=(tonumber(OF.util.optional("get_current_save_file_num",1))or 1)-1
local total=OF.util.optional("save_file_get_total_star_count",nil,file,(COURSE_MIN or 1)-1,(COURSE_MAX or 25)-1)return tonumber(total)or 0
end
function G.castle_extra()if not G.own_castle()then return nil end
return math.max(0,G.save_total()-G.count_now())end
function G.hold_castle_gates()
local j8=G.castle_extra()if j8==nil then
local jm=G.castleHeld
if jm==nil then return false end
G.castleHeld=nil
for index,gate in ipairs(G.CASTLE_GATES)do
local m9=rawget(_G,gate[1])if m9~=nil and jm[index]~=nil then m9[gate[2]]=jm[index]end
end
return true
end
local fv=G.castleHeld
if fv==nil then
fv={}for index,gate in ipairs(G.CASTLE_GATES)do
local na=rawget(_G,gate[1])fv[index]=na~=nil and tonumber(na[gate[2]])or nil
end
G.castleHeld=fv
end
for index,gate in ipairs(G.CASTLE_GATES)do
local lD=rawget(_G,gate[1])
local base=fv[index]if lD~=nil and base~=nil then
local want=math.min(base+j8,gate[3])if lD[gate[2]]~=want then lD[gate[2]]=want end
end
end
return true
end
G.doorNeed={}
local function eE(o)return math.floor(tonumber(o.oPosX)or 0)..":"..math.floor(tonumber(o.oPosY)or 0)..":"..math.floor(tonumber(o.oPosZ)or 0)end
local function cI(o)
local params=tonumber(o.oBehParams)or 0
if params<0 then params=params+0x100000000 end
return math.floor(params/0x1000000)%0x100
end
function G.note_doors()if id_bhvStarDoor==nil or obj_get_first_with_behavior_id==nil then return 0 end
local noted=0
local o=obj_get_first_with_behavior_id(id_bhvStarDoor)while o~=nil do
local need=cI(o)if need>0 then
G.doorNeed[eE(o)]=need
noted=noted+1
end
o=obj_get_next_with_same_behavior_id(o)end
return noted
end
function G.door_need(o)if o==nil then return 0 end
local need=cI(o)if need>0 then return need end
return G.doorNeed[eE(o)]or 0
end
G.DOOR_SAID_FRAMES=90
function G.door_allow(m,nb,fw)if fw~=INTERACT_DOOR or m==nil or m.playerIndex~=0 or nb==nil then return nil end
if not G.own_castle()then return nil end
local need=G.door_need(nb)if need<=0 then return nil end
local own=G.count_now()if own>=need then return nil end
local frame=get_global_timer~=nil and get_global_timer()or 0
if G.doorSaidAt==nil or frame-G.doorSaidAt>=G.DOOR_SAID_FRAMES then
G.doorSaidAt=frame
G.note("This door wants @ of your own stars - you have @","warn",tostring(need),tostring(own))end
return false
end
G.KEY_FOR_DOOR={[1]=2,[2]=1}G.ownKeys=G.ownKeys or{}
function G.key_of_level(level)if level~=nil and level==rawget(_G,"LEVEL_BOWSER_1")then return 1 end
if level~=nil and level==rawget(_G,"LEVEL_BOWSER_2")then return 2 end
return nil
end
function G.note_own_key(level)
local key=G.key_of_level(level)if key==nil then return nil end
G.ownKeys[key]=true
G.publish_mine()return key
end
function G.forget_own_keys()G.ownKeys={}end
function G.key_door_need(o)if o==nil then return nil end
return G.KEY_FOR_DOOR[cI(o)]end
G.KEY_DOOR_FROM={[1]="Bowser in the Dark World",[2]="Bowser in the Fire Sea"}
function G.key_door_allow(m,nc,fx)if fx~=INTERACT_WARP_DOOR or m==nil or m.playerIndex~=0 or nc==nil then
return nil
end
if not G.own_castle()then return nil end
local o2=gNetworkPlayers[0]if o2==nil or o2.currLevelNum~=rawget(_G,"LEVEL_CASTLE")then return nil end
local key=G.key_door_need(nc)if key==nil or G.ownKeys[key]then return nil end
if G.team_has_key(key)then return nil end
local frame=get_global_timer~=nil and get_global_timer()or 0
if G.doorSaidAt==nil or frame-G.doorSaidAt>=G.DOOR_SAID_FRAMES then
G.doorSaidAt=frame
G.note("This door wants your own key from @","warn",
OF.lang.t(G.KEY_DOOR_FROM[key]))end
return false
end
OF.add_interact("of_speedrun.lua",function(m,lE,aD)if aD==INTERACT_DOOR then return G.door_allow(m,lE,aD)end
if aD==INTERACT_WARP_DOOR then
return G.key_door_allow(m,lE,aD)end
return G.own_allow(m,lE,aD)end,{group="RUN"})G.GHOST_STORE="run_ghost"G.GHOST_EVERY=2
G.GHOST_MOST=30*60*150//2
G.GHOST_ALPHA=110
G.GHOST_GAP_MOST=3*30
G.GHOST_MARK=0x47485354
G.GHOST_ALPHA_BIT=0x100
local ad=nil
local cJ={}
local R={objs={},models={}}
local ba=nil
local am=nil
local eq=nil
function G.ghost_on()if am==nil then
am=OF.util.stored(G.GHOST_STORE,"on")=="on"end
return am==true
end
function G.ghost_reread()am=nil
G.rivalPicked=nil
end
function G.set_ghost(on)am=on==true
OF.util.store(G.GHOST_STORE,am and"on"or"off")return true,am and"The ghost of your best run races with you"or"No ghost"end
function G.reset_screen()
local j9=G.rival_pick~=nil and G.rival_pick()~="off"if j9 then G.set_rival("off")end
if G.ghost_on()then return j9 end
G.set_ghost(true)return true
end
local function dr()
local nT=gNetworkPlayers[0]if nT==nil then return 0 end
return(nT.currLevelNum or 0)*16+(nT.currAreaIndex or 0)end
function G.ghost_forget_recording()ad=nil
eq=nil
local pt=OF.records~=nil and OF.records.ghost or nil
if pt~=nil and pt.forget_held~=nil then pt.forget_held()end
end
function G.ghost_last_run()return eq
end
function G.ghost_recording()return ad
end
function G.ghost_of(cY)
local g=cJ[cY]if g~=nil or cY==nil then return g end
local kept=G.pb_kept(cY)if kept==nil or kept.blob==nil then return nil end
local pu=OF.records~=nil and OF.records.ghost or nil
local nd=pu~=nil and pu.decode~=nil and pu.decode(kept.blob)or nil
if nd==nil then return nil end
g={rec=nd,time=kept.time}cJ[cY]=g
return g
end
G.GHOST_FORMAT="<fffhhhhhI4"G.GHOST_SIZE=string.packsize(G.GHOST_FORMAT)G.GHOST_CHUNK=15
local function aj(v)v=math.floor(tonumber(v)or 0)return(v+32768)%65536-32768
end
function G.ghost_point(r,i)if r==nil or i==nil or i<0 or i>=(r.n or 0)then return nil end
local mv=i//G.GHOST_CHUNK
local within=i%G.GHOST_CHUNK
local bytes=r.chunks[mv+1]if bytes==nil then
bytes=r.open[within+1]if bytes==nil then return nil end
return string.unpack(G.GHOST_FORMAT,bytes)end
return string.unpack(G.GHOST_FORMAT,bytes,within*G.GHOST_SIZE+1)end
function G.ghost_bytes(r)if r==nil then return 0 end
local n=0
for _,bytes in ipairs(r.chunks)do n=n+#bytes end
for _,bytes in ipairs(r.open)do n=n+#bytes end
return n
end
function G.ghost_record(hm)
local m=gMarioStates[0]if m==nil or m.marioObj==nil then return false end
hm=math.floor(tonumber(hm)or 0)
local k=hm//G.GHOST_EVERY
if k<0 or k>=G.GHOST_MOST then return false end
if ad==nil then
if k*G.GHOST_EVERY>30 then return false end
ad={n=0,chunks={},open={},from=k}end
local r=ad
if k<r.n then return false end
if(k-r.n)*G.GHOST_EVERY>G.GHOST_GAP_MOST then
ad=nil
G.ghostsDropped=(G.ghostsDropped or 0)+1
return false
end
local sample=G.ghost_pack(m)if sample==nil then return false end
G.ghost_push(r,k,sample)return true
end
function G.ghost_pack(m)m=m or gMarioStates[0]if m==nil or m.marioObj==nil then return nil end
local lF=m.marioObj.header~=nil and m.marioObj.header.gfx or nil
local x,y,z,hn,yaw,jn
if OF.util.asks(OF.replay,"drawn_pose")then
x,y,z,hn,yaw,jn=OF.replay.drawn_pose(m,lF)else
x,y,z,hn,yaw,jn=m.pos.x,m.pos.y,m.pos.z,0,m.faceAngle.y,0
end
local ho=lF~=nil and lF.animInfo or nil
local nU=ho~=nil and ho.animID or 0
local frame=ho~=nil and ho.animFrame or 0
local o3=math.max(0,math.floor(dr()))
local ok,sample=pcall(string.pack,G.GHOST_FORMAT,tonumber(x)or 0,tonumber(y)or 0,tonumber(z)or 0,aj(hn),aj(yaw),aj(jn),aj(nU),aj(frame),o3%0x100000000)if not ok then return nil end
return sample
end
function G.ghost_push(r,k,sample)if r==nil or sample==nil or k<r.n then return false end
for _=r.n,k do
r.open[#r.open+1]=sample
if#r.open>=G.GHOST_CHUNK then
r.chunks[#r.chunks+1]=table.concat(r.open)r.open={}end
end
r.n=k+1
return true
end
function G.ghost_drop(gq)if gq~=nil then cJ[gq]=nil end
end
function G.ghost_set(gr,ne,frames)if gr==nil or ne==nil then return false end
cJ[gr]={rec=ne,time=frames}return true
end
function G.ghost_keep(best,gs,frames)if ad==nil or ad.n<=0 then return false end
if(ad.from or 0)*G.GHOST_EVERY>30 then
ad=nil
return false
end
eq={rec=ad,slot=gs or"?",time=math.floor(tonumber(frames)or 0)}if not best then return false end
local dt=gs or"?"
local had=G.ghost_of(dt)
local time=math.floor(tonumber(frames)or 0)if had~=nil and(tonumber(had.time)or 0)>0 and time>=had.time then
ad=nil
return false
end
cJ[dt]={rec=ad,time=frames}G.pb_put(dt,ad,time)ad=nil
return true
end
G.PB_PATH="ghosts/pb.bin"G.PB_MAGIC="OFPB"G.PB_ENTRY="<s1I4I4s4"G.PB_BUDGET=1024*1024
G.pbStore=G.pbStore or{read=false,list={},dirty=false}
function G.pb_read()
local nV=G.pbStore
if nV.read then return nV.list end
nV.read=true
local o4=OF.fsb.fs(false)if o4==nil then return nV.list end
local bytes=OF.fsb.quiet(function()
local file=o4:get_file(G.PB_PATH)if file==nil then return nil end
file:set_text_mode(false)file:rewind()
local size=tonumber(file.size)or 0
if size<=0 then return nil end
return file:read_bytes(size)end)if type(bytes)~="string"or string.sub(bytes,1,#G.PB_MAGIC)~=G.PB_MAGIC then
return nV.list
end
pcall(function()
local at=#G.PB_MAGIC+1
while at<=#bytes do
local gt,time,nf,lG
gt,time,nf,lG,at=string.unpack(G.PB_ENTRY,bytes,at)nV.list[gt]={time=time,day=nf,blob=lG}end
end)return nV.list
end
function G.pb_kept(kN)return G.pb_read()[kN]end
function G.pb_today()
local now=get_time~=nil and get_time()or 0
return math.floor((tonumber(now)or 0)/86400)end
function G.pb_put(gu,ng,time)if ng==nil or time==nil or time<=0 then return false end
local pv=G.pbStore
G.pb_read()pv.list[gu]={time=time,day=G.pb_today(),rec=ng}pv.dirty,pv.newest=true,gu
OF.fsb.mark("pbghost")return true
end
function G.pb_write(nW)
local mk=G.pbStore
if not mk.dirty then return nil end
mk.dirty=false
local pw=OF.records~=nil and OF.records.ghost or nil
local nX=OF.util.asks(OF.records,"char_of")and OF.records.char_of(0)or"-"
local dY,used={},0
for gv,e in pairs(mk.list)do
if e.blob==nil and e.rec~=nil and pw~=nil and pw.encode~=nil then
e.blob=pw.encode(e.rec,e.time,nX)e.rec=nil
end
if e.blob==nil then
mk.list[gv]=nil
else
dY[#dY+1]=gv
used=used+#e.blob
end
end
table.sort(dY,function(a,b)
local o5,o6=mk.list[a].day or 0,mk.list[b].day or 0
if o5~=o6 then return o5<o6 end
return a<b
end)for _,cZ in ipairs(dY)do
if used<=G.PB_BUDGET then break end
if cZ~=mk.newest then
used=used-#mk.list[cZ].blob
mk.list[cZ]=nil
G.ghost_drop(cZ)end
end
local parts={G.PB_MAGIC}for _,gw in ipairs(dY)do
local e=mk.list[gw]if e~=nil then
parts[#parts+1]=string.pack(G.PB_ENTRY,gw,math.floor(e.time),math.floor(e.day or 0),e.blob)end
end
local path=G.PB_PATH
return OF.fsb.quiet(function()
local file=nW:get_file(path)if#parts==1 then
if file~=nil then nW:delete_file(path)end
return true
end
if file==nil then file=nW:create_file(path,false)end
if file==nil then return false end
file:set_text_mode(false)file:set_compression(0)file:rewind()
local size=tonumber(file.size)or 0
if size>0 then file:erase(size)end
file:rewind()return file:write_bytes(table.concat(parts))==true
end)==true
end
OF.fsb.register("pbghost",function(px)return G.pb_write(px)end)
function G.ghost_sample(g,mw,nh)if g==nil or g.rec==nil then return nil end
local r=g.rec
local at=(tonumber(mw)or 0)/G.GHOST_EVERY
local i=math.floor(at)if i<0 or i>=r.n then return nil end
local x1,y1,z1,p1,ni,r1,jo,frame,lH=G.ghost_point(r,i)if x1==nil then return nil end
if nh~=nil and lH~=nh then return nil end
local f=at-i
local x2,y2,z2,p2,nj,r2,ka,fy,nY=G.ghost_point(r,i+1)if x2==nil or nY~=lH then
x2,y2,z2,p2,nj,r2,f=x1,y1,z1,p1,ni,r1,0
end
local dx,dy,dz=x2-x1,y2-y1,z2-z1
if dx*dx+dy*dy+dz*dz>600*600 then f=0 end
if f>0 then
if ka==jo and fy>=frame then
frame=math.floor(frame+(fy-frame)*f)elseif f>=0.5 then
jo,frame=ka,fy
end
end
local jp=OF.util.asks(OF.replay,"lerp_angle")and OF.replay.lerp_angle
or function(a)return a end
return x1+dx*f,y1+dy*f,z1+dz*f,jp(ni,nj,f),jo,frame,jp(p1,p2,f),jp(r1,r2,f)end
local ay=GRAPH_RENDER_INVISIBLE or 16
local b_=GRAPH_RENDER_HAS_ANIMATION or 32
G.GHOST_FOREIGN_MARK=0x47485346
function G.ghost_alive(o)return o~=nil and o.activeFlags~=0
and(o.oBehParams==G.GHOST_MARK or o.oBehParams==G.GHOST_FOREIGN_MARK)end
function G.ghost_object(kind)
local o=R.objs[kind or"pb"]if G.ghost_alive(o)then return o end
return nil
end
function R.is_object(o)for _,nZ in pairs(R.objs)do
if nZ==o then return true end
end
return false
end
function G.ghost_remove(kind)for k,o in pairs(R.objs)do
if kind==nil or k==kind then
if G.ghost_alive(o)then
OF.util.optional("obj_mark_for_deletion",nil,o)end
R.objs[k],R.models[k]=nil,nil
end
end
end
G.GHOST_CHAR_MODELS={M="E_MODEL_MARIO",L="E_MODEL_LUIGI",T="E_MODEL_TOAD_PLAYER",W="E_MODEL_WARIO",V="E_MODEL_WALUIGI",}
function R.model(c8)
local m=gMarioStates[0]if c8~=nil then
local name=G.GHOST_CHAR_MODELS[c8]
local model=name~=nil and rawget(_G,name)or nil
if model~=nil then return model end
end
if m==nil or m.marioObj==nil then return nil end
return OF.slots.model_of(m.marioObj)end
function R.spawn(kind,x,y,z,model,mark)
local o7=gNetworkPlayers[0]if o7==nil or model==nil or id_bhvStaticObject==nil then return nil end
local lI=o7.globalIndex
local spawn=OF.util.asks(OF.slots,"spawn_non_sync")and OF.slots.spawn_non_sync
or spawn_non_sync_object
local o=spawn(id_bhvStaticObject,model,x,y,z,function(o)o.globalPlayerIndex=lI
o.hookRender=1
o.oBehParams=mark
o.oIntangibleTimer=-1
o.oInteractType=0
o.oCollisionDistance=0
end)R.objs[kind],R.models[kind]=o,model
return o
end
function G.record_ghost()
local pn=OF.records~=nil and OF.records.ghost or nil
if pn==nil or pn.pick==nil then return nil end
local place=pn.pick()if place<=0 then return nil end
return pn.want("r."..G.current_slot(),place)end
function G.ghost_clock(pace)return(tonumber(G.timer)or 0)*(pace or 1)end
function R.show(kind,g,f0,pace)
local x,y,z,yaw,lJ,frame,kb,lK
if g~=nil then
x,y,z,yaw,lJ,frame,kb,lK=G.ghost_sample(g,G.ghost_clock(pace),dr())end
if x==nil then
R.hide(kind)if g==nil then G.ghost_remove(kind)end
return
end
R.place(kind,x,y,z,yaw,lJ,frame,kb,lK,f0)end
function R.hide(kind)
local o=G.ghost_object(kind)if o~=nil then
local lL=o.header.gfx.node
lL.flags=OF.util.add_flag(lL.flags,ay)end
end
function R.place(kind,x,y,z,yaw,lM,frame,kc,lN,c9)
local model=R.model(c9)
local mark=c9~=nil and G.GHOST_FOREIGN_MARK or G.GHOST_MARK
local o=G.ghost_object(kind)if o~=nil and(R.models[kind]~=model or o.oBehParams~=mark)then
G.ghost_remove(kind)o=nil
end
o=o or R.spawn(kind,x,y,z,model,mark)if o==nil then return end
local da=o.header.gfx
local flags=tonumber(da.node.flags)or 0
if OF.util.has_flag(flags,ay)then flags=flags-ay end
if OF.util.has_flag(flags,b_)then flags=flags-b_ end
da.node.flags=flags
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=kc,yaw,lN
o.oMoveAngleYaw=yaw
da.pos.x,da.pos.y,da.pos.z=x,y,z
da.angle.x,da.angle.y,da.angle.z=kc,yaw,lN
local gx=OF.util.asks(OF.replay,"anim_pointer")and OF.replay.anim_pointer(lM)or nil
if gx~=nil and da.animInfo~=nil then
local fz=da.animInfo
fz.curAnim=gx
fz.animID=lM
fz.animAccel=0
fz.animFrame=frame
fz.animYTrans=(OF.replay and OF.replay.ROOT_SCALE)or 0xBD
end
local mine=gMarioStates[0].marioObj
if mine~=nil then mine.hookRender=1 end
end
function G.practice_ghost_place(x,y,z,yaw,n_,frame,mx,n0)R.place("prac",x,y,z,yaw,n_,frame,mx,n0,nil)end
function G.practice_ghost_hide(remove)if remove then G.ghost_remove("prac")else R.hide("prac")end
end
function G.ghost_frame()
local current=J()
local bB=current==G.ACTIVE and aW()and not G.finished
if bB then G.ghost_record(G.timer)end
local pb=nil
if(bB or current==G.COUNTDOWN)and G.ghost_on()then
pb=G.ghost_of(G.current_slot())if not bB then pb=nil end
end
R.show("pb",pb,nil)
local rg=nil
if(bB or current==G.COUNTDOWN)and aW()then rg=G.record_ghost()end
if not bB or rg==nil or rg.rec==nil then rg=nil end
if rg~=nil and rg.yours and pb~=nil and pb.time==rg.v then rg=nil end
R.show("rec",rg,rg~=nil and not rg.yours and(rg.char or"M")or nil)
local kd=bB and G.rival_now()or"off"
local rv=nil
if kd~="off"then rv=G.ghost_of(G.current_slot())end
local pace=kd=="master"and G.RIVAL_MASTER or 1
if rv~=nil and pace==1 and pb~=nil then rv=nil end
R.show("rival",rv,nil,pace)G.ghost_gap_frame(bB,rv or pb or rg,rv~=nil and pace or 1,rv~=nil and(pace>1 and"vs the master rival"or"vs the rival")or(pb~=nil and"vs your best"or"vs the record"))end
G.RIVAL_STORE="run_rival"G.RIVAL_MASTER=1.05
G.RIVAL_CHOICES={"off","normal","master"}G.gapNow=G.gapNow or{gap=nil,label=nil,near=0}
function G.rival_pick()if G.rivalPicked==nil then
local v=OF.util.stored(G.RIVAL_STORE,"off")if v~="normal"and v~="master"then v="off"end
G.rivalPicked=v
end
return G.rivalPicked
end
function G.set_rival(v)if v~="normal"and v~="master"then v="off"end
G.rivalPicked=v
OF.util.store(G.RIVAL_STORE,v)if v=="off"then return true,"No rival"end
return true,v=="master"and"The master rival: your best star run, 5% faster"or"The rival: your best star run"end
function G.rival_now()if G.mode()~=G.MODE_STAR then return"off"end
return G.rival_pick()end
function G.ghost_gap_frame(im,g,pace,label)
local jq=G.gapNow
local o8=OF.ghostlook~=nil and OF.ghostlook.race or nil
if not im or g==nil or g.rec==nil or o8==nil then
jq.gap=nil
if not im then jq.near=0 end
return
end
local t=G.timer or 0
if t<30 or t%o8.GAP_EVERY~=0 then return end
local m=gMarioStates[0]
local i,d=o8.nearest(g.rec,m.pos.x,m.pos.y,m.pos.z,dr(),jq.near)if i~=nil and d<=o8.GAP_FAR then
jq.near,jq.gap,jq.label=i,o8.gap_of(t,i,pace),label
else
jq.gap=nil
end
end
function G.ghost_gap_hud()
local n1=G.gapNow
local pT=OF.ghostlook~=nil and OF.ghostlook.race or nil
if n1.gap==nil or pT==nil then return false end
return pT.draw_gap(n1.gap,OF.lang.t(n1.label or""))end
G.GHOSTS_CHOICES={"off","mine","record","both"}G.GHOST_AT_STORE="run_rghostat"
function G.ghosts_choice()
local pz=OF.records~=nil and OF.records.ghost or nil
local nl=pz~=nil and pz.pick~=nil and pz.pick()>0
local mine=G.ghost_on()if mine and nl then return"both"end
if mine then return"mine"end
if nl then return"record"end
return"off"end
function G.record_place()
local pA=OF.records~=nil and OF.records.ghost or nil
local now=pA~=nil and pA.pick~=nil and pA.pick()or 0
if now>0 then return now end
local v=math.floor(tonumber(OF.util.stored(G.GHOST_AT_STORE,"1"))or 1)if v<1 or v>((OF.records~=nil and OF.records.TOP)or 5)then v=1 end
return v
end
function G.set_ghosts(choice)
local pB=OF.records~=nil and OF.records.ghost or nil
local place=G.record_place()G.set_ghost(choice=="mine"or choice=="both")if pB~=nil and pB.set_pick~=nil then
pB.set_pick((choice=="record"or choice=="both")and place or 0)end
if choice=="off"then return true,"No ghosts"end
if choice=="mine"then return true,"The ghost of your best run races with you"end
if choice=="record"then return true,OF.lang.fill("The #@ record ghost races with you",place)end
return true,"Your best and the record race with you"end
function G.step_ghosts()
local now=G.ghosts_choice()for i,c in ipairs(G.GHOSTS_CHOICES)do
if c==now then
return G.set_ghosts(G.GHOSTS_CHOICES[i%#G.GHOSTS_CHOICES+1])end
end
return G.set_ghosts("off")end
function G.step_record_place()
local pC=OF.records~=nil and OF.records.ghost or nil
if pC==nil or pC.set_pick==nil then return false end
local top=(OF.records~=nil and OF.records.TOP)or 5
local place=G.record_place()%top+1
OF.util.store(G.GHOST_AT_STORE,tostring(place))return pC.set_pick(place)end
function G.ghost_render(o)if o==nil then return false end
local m=gMarioStates[0]
local jr=m~=nil and m.marioBodyState or nil
if jr==nil then return false end
if G.ghost_alive(o)and R.is_object(o)then
if ba==nil then ba=jr.modelState or 0 end
local ke=G.GHOST_ALPHA
if o.oBehParams==G.GHOST_FOREIGN_MARK and OF.clones~=nil and OF.clones.OTHERS_ALPHA~=nil then
ke=OF.clones.OTHERS_ALPHA
end
jr.modelState=G.GHOST_ALPHA_BIT+ke
return true
end
if o==m.marioObj then G.ghost_give_back()end
return false
end
function G.ghost_give_back()if ba==nil then return end
local m=gMarioStates[0]
local lO=m~=nil and m.marioBodyState or nil
if lO~=nil then lO.modelState=ba end
ba=nil
end
if HOOK_ON_OBJECT_RENDER~=nil then
hook_event(HOOK_ON_OBJECT_RENDER,function(o)G.ghost_render(o)end)end
if OF.clones~=nil and OF.clones.LOOK_MARKS~=nil then
OF.clones.LOOK_MARKS[G.GHOST_FOREIGN_MARK]=true
end
do
G.RUNNER_GHOST_PACKET="srghost"G.RUNNER_GHOST_EVERY=3
G.RUNNER_GHOST_STALE=30
G.RUNNER_CHAR={[0]="M",[1]="L",[2]="T",[3]="V",[4]="W"}G.runnerPoses={}
local aN=0
local function a9(i)
local o9=OF.groups
return o9~=nil and o9.of(i)==o9.RUN and o9.role(i)==o9.PLAY
end
function G.runner_ghost_send()
local oq=OF.groups
if oq==nil or not a9(0)then return false end
aN=aN+1
if aN%G.RUNNER_GHOST_EVERY~=0 then return false end
local m,np=gMarioStates[0],gNetworkPlayers[0]if m==nil or m.marioObj==nil or np==nil or not np.currAreaSyncValid then return false end
local nm=m.marioObj.header.gfx
local x,y,z,hp,yaw,js
if OF.util.asks(OF.replay,"drawn_pose")then
x,y,z,hp,yaw,js=OF.replay.drawn_pose(m,nm)else
x,y,z,hp,yaw,js=m.pos.x,m.pos.y,m.pos.z,0,m.faceAngle.y,0
end
local hq=nm.animInfo
local data={ofp=G.RUNNER_GHOST_PACKET,ser=oq.serial(oq.RUN),x=math.floor(tonumber(x)or 0),y=math.floor(tonumber(y)or 0),z=math.floor(tonumber(z)or 0),p=aj(hp),w=aj(yaw),r=aj(js),a=hq~=nil and hq.animID or 0,f=hq~=nil and hq.animFrame or 0,l=oq.vanilla_of(np.currLevelNum)or 0,ar=np.currAreaIndex or 0,ac=np.currActNum or 0,c=tonumber(np.overrideModelIndex)or np.modelIndex or 0,v=(m.marioObj.header.gfx.node.flags&ay)~=0 and 0 or 1}
local jt=0
for _,n2 in ipairs(oq.audience(oq.RUN))do
if n2~=0 and a9(n2)then
OF.util.send_to_player(n2,data,true,{plain=true})jt=jt+1
end
end
return jt>0
end
local function dZ(data)if data==nil or data.ofp~=G.RUNNER_GHOST_PACKET then return end
local pa=OF.groups
if pa==nil or pa.mine()~=pa.RUN or tonumber(data.ser)~=pa.serial(pa.RUN)then return end
local my=type(data.from)=="number"and network_local_index_from_global(data.from)or nil
if my==nil or my<=0 or not a9(my)then return end
local pD=gNetworkPlayers[my].globalIndex
local frame=get_global_timer~=nil and get_global_timer()or 0
G.runnerPoses[pD]={x=tonumber(data.x)or 0,y=tonumber(data.y)or 0,z=tonumber(data.z)or 0,p=tonumber(data.p)or 0,w=tonumber(data.w)or 0,r=tonumber(data.r)or 0,a=tonumber(data.a)or 0,f=tonumber(data.f)or 0,l=tonumber(data.l)or 0,ar=tonumber(data.ar)or 0,ac=tonumber(data.ac),c=G.RUNNER_CHAR[tonumber(data.c)or 0]or"M",v=tonumber(data.v)==1,at=frame}end
hook_event(HOOK_ON_PACKET_RECEIVE,dZ)
function G.runner_ghosts_frame()
local po=OF.groups
local mz=gNetworkPlayers[0]
local frame=get_global_timer~=nil and get_global_timer()or 0
local mine=po~=nil and po.mine()==po.RUN and mz~=nil
local here=mine and(po.vanilla_of(mz.currLevelNum)or 0)or-1
for mA,aK in pairs(G.runnerPoses)do
local kind="r"..tostring(mA)
local lP=network_local_index_from_global(mA)
local n3=not mine or lP==nil or lP<0 or not a9(lP)or frame-aK.at>G.RUNNER_GHOST_STALE*10
local hr=OF.ghostlook
if hr==nil then
elseif n3 then
hr.remove(kind)G.runnerPoses[mA]=nil
elseif aK.l~=here or aK.ar~=mz.currAreaIndex or not aK.v
or(aK.ac~=nil and aK.ac~=(mz.currActNum or 0))or frame-aK.at>G.RUNNER_GHOST_STALE then
hr.hide(kind)else
local their=gMarioStates[lP]~=nil and gMarioStates[lP].marioObj or nil
local model=their~=nil and OF.slots.model_of(their)or nil
if model==nil or model==0 then
local name=G.GHOST_CHAR_MODELS[aK.c]model=name~=nil and rawget(_G,name)or nil
end
hr.show(kind,mA,model,aK.x,aK.y,aK.z,aK.p,aK.w,aK.r,aK.a,aK.f)end
end
G.runner_ghost_send()end
end
G.exitFrom=nil
function G.exit_tick(du)
local got=G.stars_got(0)
local from=G.exitFrom
if from~=nil and from.level~=du and got>(from.got or 0)and G.is_exit_course(from.level)and G.FIGHTS[du]==nil then
G.take_split("exit",from.level,got)end
G.exitFrom={level=du,got=got}return G.exitFrom
end
local function eM(type,cf)ah=dh
U=ct
G.arm_mission_stock()if J()~=G.ACTIVE then return end
G.exit_tick(cf)if G.FIGHTS[cf]~=nil then
G.take_split("stage",cf,G.stars_got(0))end
if not G.ends_at_bowser()then return end
if not G.count_met()then return end
if cf==LEVEL_ENDING then
if not G.finished then G.timedAtCredits=true end
finish("You beat the game!")end
end
local b0="race"G.OPTS_KEY="ofRunOpts"G.OPTS_ACTION="runopts"G.OPTS_STORE="run_opts2"G.OPTS={{key="text",name="Text boxes",vanilla=2,help="the signs, the boss openings and the level-start windows",steps={"skipped","kept"},stepHelp={"faster, and the time is kept apart from vanilla runs","as the game shows them, the way speedrun.com times a run"}},{key="star",name="After a star",vanilla=1,help="what a runner who takes a star does next",steps={"leave the level","Non-Stop"},stepHelp={"the game's own answer, as speedrun.com runs it","the star leaves you in the level - kept apart from vanilla runs"}},{key="doors",name="Doors",vanilla=2,help="the lobby's own Doors row, for the runners while they race",steps={"open as you run up","as the game has them"},stepHelp={"a star door you have not earned stays shut - kept apart from vanilla runs","every door opens the way the game opens it"}},{key="rando",name="Course paintings",vanilla=1,group="rando",bit=1,help="the fifteen course paintings lead to other courses",steps={"off","on"},stepHelp={"every painting leads where the game says","each painting leads to another course, the same for every runner - kept apart from vanilla runs"}},{key="secrets",name="Secret levels",vanilla=1,group="rando",bit=2,help="the six secret holes - the slide, the aquarium, the three cap stages, over the rainbow",steps={"off","on"},stepHelp={"every secret hole leads where the game says","the secret holes lead to other secrets (or courses, with the paintings on) - kept apart from vanilla runs"}},{key="bowsers",name="Bowser stages",vanilla=1,group="rando",bit=4,help="the three Bowser stages trade places - the keys come from where they now stand",steps={"off","on"},stepHelp={"every Bowser stage stands where the game put it","the Bowser stages are dealt with the other rows that are on; the last one never on the ground floor - kept apart from vanilla runs"}},{key="cdoors",name="Castle doors",vanilla=1,group="rando",bit=8,help="the front door, the courtyard door and the two key doors lead to each other's places",steps={"off","on"},stepHelp={"every castle door opens where the game says","each of the four doors opens where another one did, and leads back the way it came - kept apart from vanilla runs"}},{key="mirror",name="Mirror",vanilla=1,help="the whole castle left for right, for the runners while they race",steps={"off","on"},stepHelp={"the castle the right way round","the Mirror modifier on every runner, stick and all - kept apart from unmirrored runs"}},{key="teams",name="Teams",vanilla=1,help="star categories in teams: one star count a team, a star counted once",steps={"off","2 teams","3 teams","4 teams"},stepHelp={"everybody runs their own count","two teams share a star count - team times are kept apart from solo runs","three teams share a star count each - team times are kept apart from solo runs","four teams share a star count each - team times are kept apart from solo runs"}},}G.OPT_PRESETS={{key="vanilla",name="Vanilla",help="the speedrun.com rules: text kept, leave the level, doors as the game has them",sets={text=2,star=1,doors=2}},{key="party",name="Party",help="text skipped and doors that open as you run up - quick, and timed apart",sets={text=1,star=1,doors=1}},}
function G.opt(key)
local text=gGlobalSyncTable[G.OPTS_KEY]if type(text)~="string"then text=""end
for index,row in ipairs(G.OPTS)do
if row.key==key then
local step=tonumber(string.sub(text,index,index))or 1
if step<1 or step>#row.steps then step=1 end
return step
end
end
return 1
end
function G.keeps_text()return G.opt("text")==2 end
function G.rando_pick()
local hs=0
for _,row in ipairs(G.OPTS)do
if row.group=="rando"and row.bit~=nil and G.opt(row.key)==2 then
hs=hs+row.bit
end
end
return hs
end
function G.rando_on()return G.rando_pick()>0 end
G.RANDO_KEY="ofRunRando"
function G.rando_seed()
local current=J()if current~=G.COUNTDOWN and current~=G.ACTIVE then return 0 end
if G.run_excluded(0)then return 0 end
if current==G.ACTIVE and not ab then return 0 end
local seed=tonumber(gGlobalSyncTable[G.RANDO_KEY])if seed==nil or seed<=0 then return 0 end
return math.floor(seed)end
G.RANDO_KINDS_KEY="ofRunRandoKinds"
function G.rando_kinds()
local eU=tonumber(gGlobalSyncTable[G.RANDO_KINDS_KEY])if eU==nil or eU<=0 or eU>15 then return 1 end
return math.floor(eU)end
function G.opens_doors()return G.opt("doors")==1 end
function G.non_stop()return G.opt("star")==2 end
function G.mirror_on()return G.opt("mirror")==2 end
G.MIRROR_KEY="mirror"G.MIRROR_STEP=1
G.RACE_LAYER={mirror=true}
function G.race_level(key)if key~=G.MIRROR_KEY then return 0 end
local current=J()if current~=G.COUNTDOWN and current~=G.ACTIVE then return 0 end
if not G.mirror_on()then return 0 end
if OF.groups.has_list(OF.groups.RUN)then
return(OF.groups.mine()==OF.groups.RUN and OF.groups.plays(0))and G.MIRROR_STEP or 0
end
return G.run_excluded(0)and 0 or G.MIRROR_STEP
end
function G.hold_mirror()
local current=J()if(current==G.COUNTDOWN or current==G.ACTIVE)and G.mirror_on()then
return G.MIRROR_STEP
end
return 0
end
O.RANDO_BIT={}for _,row in ipairs(G.OPTS)do
if row.group=="rando"and row.bit~=nil then O.RANDO_BIT[row.key]=row.bit end
end
function G.opt_effective(key,mode)
local step=G.opt(key)
local bit=O.RANDO_BIT[key]if bit~=nil then
if J()==G.OFF and not G.dealing then return step end
local seed=tonumber(gGlobalSyncTable[G.RANDO_KEY])or 0
local kf=math.floor(tonumber(gGlobalSyncTable[G.RANDO_KINDS_KEY])or 0)if seed<=0 or kf<=0 then return 1 end
return math.floor(kf/bit)%2==1 and 2 or 1
end
if key~="teams"then return step end
local current=J()if mode==nil and current~=G.OFF then mode=G.mode()end
if mode~=nil and mode~=G.MODE_STARS then return 1 end
if current~=G.OFF or G.dealing then
local count=G.team_count()if count>=2 then return count end
return 1
end
return step
end
function G.opts_digits(mode)
local digits={}for index,row in ipairs(G.OPTS)do
digits[index]=tostring(G.opt_effective(row.key,mode))end
return table.concat(digits)end
function G.opts_vanilla(mode)for _,row in ipairs(G.OPTS)do
if G.opt_effective(row.key,mode)~=row.vanilla then return false end
end
return true
end
O.tagMemo={}
function G.opts_tag(mode)
local av=O.tagMemo
local text=gGlobalSyncTable[G.OPTS_KEY]
local current=J()
local sides=gGlobalSyncTable[G.TEAMS_KEY]
local seed=gGlobalSyncTable[G.RANDO_KEY]
local kg=gGlobalSyncTable[G.RANDO_KINDS_KEY]
local gy=gGlobalSyncTable.ofRunMode
local gz=G.dealing==true
if av.tag~=nil and av.text==text and av.state==current and av.mode==mode
and av.sides==sides and av.seed==seed and av.kinds==kg
and av.runMode==gy and av.dealing==gz then
return av.tag
end
local tag=""if not G.opts_vanilla(mode)then tag="_o"..G.opts_digits(mode)end
av.text,av.state,av.mode,av.sides=text,current,mode,sides
av.seed,av.kinds,av.runMode,av.dealing,av.tag=seed,kg,gy,gz,tag
return tag
end
function G.opt_shown(row)
local rule=row~=nil and row.shownIf or nil
if rule==nil then return true end
if type(rule)=="function"then
local ok,mB=pcall(rule,G.opt)return not ok or mB~=false
end
if type(rule)~="table"then return true end
for key,want in pairs(rule)do
local now=G.opt(key)if type(want)=="table"then
local any=false
for _,value in ipairs(want)do
if value==now then any=true end
end
if not any then return false end
elseif now~=want then
return false
end
end
return true
end
function G.opt_preset_now()for _,io in ipairs(G.OPT_PRESETS)do
local all=true
for _,row in ipairs(G.OPTS)do
if G.opt(row.key)~=(io.sets[row.key]or 1)then all=false end
end
if all then return io end
end
return nil
end
G.DOORS_RULE="opendoors"
function G.doors_stop()if G.opens_doors()then return 2 end
return 0
end
local function cK(digits)
local current=J()if current==G.ACTIVE or current==G.COUNTDOWN then
return false,"The settings change between races - stop this one first."end
OF.util.publish(G.OPTS_KEY,digits)
OF.util.store(G.OPTS_STORE,digits)return true
end
function G.set_opt(key,step,ht)if not OF.perms.can("speedrun")and ht==nil then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.OPTS_ACTION,tonumber(step),nil,tostring(key))end
return false,"No host to ask yet - try again in a second."end
local digits={}
local found=false
for index,row in ipairs(G.OPTS)do
local now=G.opt(row.key)if row.key==key then
now=G.wire_whole(step)or 1
if now<1 or now>#row.steps then now=1 end
found=true
end
digits[index]=tostring(now)end
if not found then return false,"No such setting."end
return cK(table.concat(digits))end
function G.apply_opt_preset(ip,hu)if not OF.perms.can("speedrun")and hu==nil then
return false,"Your rank cannot do that.","speedrun"end
local d_=nil
for _,entry in ipairs(G.OPT_PRESETS)do
if entry.key==ip then d_=entry end
end
if d_==nil then return false,"No such way to play it."end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.OPTS_ACTION,0,nil,"preset:"..d_.key)end
return false,"No host to ask yet - try again in a second."end
local digits={}for index,row in ipairs(G.OPTS)do
digits[index]=tostring(d_.sets[row.key]or 1)end
return cK(table.concat(digits))end
function G.step_opt_preset(hv)
local now=G.opt_preset_now()
local eF=1
for index,lQ in ipairs(G.OPT_PRESETS)do
if lQ==now then eF=index%#G.OPT_PRESETS+1 end
end
return G.apply_opt_preset(G.OPT_PRESETS[eF].key,hv)end
local cn=false
local function cp()if cn or not OF.util.is_host()then return end
cn=true
if type(gGlobalSyncTable[G.OPTS_KEY])=="string"then return end
local d0=OF.util.stored(G.OPTS_STORE)if type(d0)=="string"and string.match(d0,"^%d+$")and#d0<=#G.OPTS then
OF.util.publish(G.OPTS_KEY,d0)end
end
local db="speedrun-star"G.STAR_RULE_OF_STEP={0,2}
local function iq(running)
local step=G.opt("star")if running then
if OF.util.asks(OF.rules,"lend")then
OF.rules.lend("star",db,G.STAR_RULE_OF_STEP[step]or 0)end
elseif OF.util.asks(OF.rules,"give_back")then
OF.rules.give_back("star",db)end
end
local function d1(running)if not running then return end
if not OF.util.asks(OF.rules,"set_round")then return end
local want=nil
if not G.opens_doors()then want=G.doors_stop()end
if OF.rules.round_value(G.DOORS_RULE)~=want then
OF.rules.set_round(G.DOORS_RULE,want)end
end
G.hold_doors=d1
function O.hold_contact(current)
local running=current==G.COUNTDOWN or current==G.ACTIVE
if OF.util.is_host()then
cp()iq(running)d1(running)end
if not OF.util.is_host()then return end
if running then
if OF.util.asks(OF.rules,"lend")then
OF.rules.lend("interactions",b0,PLAYER_INTERACTIONS_NONE)end
elseif OF.util.asks(OF.rules,"give_back")then
OF.rules.give_back("interactions",b0)end
end
local aE=nil
local function hw(current)if not OF.util.is_host()then return end
if not OF.util.asks(OF.arena,"arm")then return end
local running=current==G.COUNTDOWN or current==G.ACTIVE
local gA=OF.util.asks(OF.gamemodes,"is_running")and OF.gamemodes.is_running()==true
running=false
if running then
if aE==nil then
local mC=OF.arena.armed_set()
local keys={}for _,ir in ipairs(OF.arena.OPTIONS)do
if mC[ir.key]==true then table.insert(keys,ir.key)end
end
aE={clear=gGlobalSyncTable.ofArenaClear==true,keys=keys,place=gGlobalSyncTable.ofArenaPlace or"",}end
if gGlobalSyncTable.ofArenaClear==true and not gA then OF.arena.close()end
elseif aE~=nil and not gA then
local was=aE
aE=nil
if was.clear then OF.arena.arm(true,was.keys,was.place)end
end
end
local ap=nil
function G.caps_unlocked()if ap==nil then return false end
return true
end
local function hx(current)return false
end
function G.run_seed_flags()
local current=J()if current~=G.COUNTDOWN and current~=G.ACTIVE then return 0 end
if G.mode()==G.MODE_STARS then return 0 end
return(SAVE_FLAG_HAVE_WING_CAP or 2)+(SAVE_FLAG_HAVE_METAL_CAP or 4)+(SAVE_FLAG_HAVE_VANISH_CAP or 8)end
if OF.runsave~=nil then OF.runsave.runSeed=G.run_seed_flags end
local function d2(list,value)
local kO=OF.save.before
local ok=OF.save.set_flags(list,value)
OF.save.before=kO
return ok
end
local function iu(current)if not OF.util.is_host()then return end
if not OF.util.asks(OF.save,"set_flags")then return end
if hx(current)then
if ap~=nil then return end
local were={}
local wanted={}for _,hy in ipairs(OF.save.CAP_FLAGS)do
were[hy]=OF.save.has_flag(hy)if not were[hy]then table.insert(wanted,hy)end
end
ap=were
if#wanted>0 then d2(wanted,true)end
elseif ap~=nil then
local were=ap
ap=nil
local off={}for _,lR in ipairs(OF.save.CAP_FLAGS)do
if not were[lR]then table.insert(off,lR)end
end
if#off>0 then d2(off,false)end
end
end
local aQ=nil
local aJ="ofRunCastle"
local co=false
function G.from_the_beginning()return G.mode()==G.MODE_STARS
end
function G.castle_held()return aQ
end
function O.take_the_castle()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.save,"world_take")then return false end
if aQ~=nil then return false end
if OF.util.asks(OF.modeworld,"castle_held")and OF.modeworld.castle_held()~=nil then
return false
end
if OF.util.asks(OF.save,"world_unpack")then
local gB=OF.save.world_unpack(OF.util.stored(aJ,""))if gB~=nil then
local ok,lS=OF.save.world_give_back(gB)if not ok then
OF.notify.show("The castle could not go back yet and is still held: @","warn",8,tostring(lS))return false
end
OF.util.clear(aJ)end
end
local ju,why=OF.save.world_take()if ju==nil then
if why~=nil and why~=""then
OF.notify.show(why,"warn",6)end
return false
end
aQ=ju
if OF.util.asks(OF.save,"world_pack")then
local iv=OF.save.world_pack(ju)if iv~=nil then OF.util.store(aJ,iv)end
end
G.castleNote=true
return true
end
local function f1(current)if not OF.util.is_host()then return end
if not OF.util.asks(OF.save,"world_give_back")then return end
local running=(current==G.COUNTDOWN or current==G.ACTIVE)and G.from_the_beginning()if running then return end
if aQ~=nil then
local n4=aQ
aQ=nil
local ok,why=OF.save.world_give_back(n4)if ok then
OF.util.clear(aJ)
OF.notify.show("The castle is back to how the lobby had it","info",6)return
end
OF.notify.show("The castle could not go back yet and is still held: @","warn",8,tostring(why))return
end
if co then return end
co=true
if not OF.util.asks(OF.save,"world_unpack")then return end
local lT=OF.save.world_unpack(OF.util.stored(aJ,""))if lT==nil then return end
local ok,why=OF.save.world_give_back(lT)if ok then
OF.util.clear(aJ)
OF.notify.show("A run did not finish - the castle is back to how it was","info",8)else
OF.notify.show("A run left the castle locked and it is still waiting: @","warn",8,tostring(why))end
end
function G.retries_on_death()if J()~=G.ACTIVE then return false end
if G.finished then return false end
local mode=G.mode()return mode==G.MODE_LEVEL or mode==G.MODE_STAR
end
local f2=900
local fB=150
local aF=nil
local function bi()
local me=gNetworkPlayers[0]if me==nil or me.currLevelNum==nil or me.currLevelNum==0 then
return nil
end
return{level=me.currLevelNum,area=1,act=me.currActNum or 1,frames=f2,settled=0}end
function G.owed_room()return aF
end
function G.forget_owed_room()aF=nil
end
function dQ()if aF==nil then return end
aF.frames=aF.frames-1
if aF.frames<=0 then
aF=nil
return
end
local me=gNetworkPlayers[0]if me==nil then return end
if not me.currAreaSyncValid then return end
if me.currLevelNum==aF.level and me.currActNum==aF.act then
aF.settled=aF.settled+1
if aF.settled>=fB then aF=nil end
return
end
local want=aF
aF=nil
local kP=OF.net.warp_local(want.level,want.area,want.act,nil,"Could not put you back at the start of that level.")if kP and OF.util.asks(OF.gamemodes,"give_full_health")then
OF.gamemodes.give_full_health()end
G.note("Back to the start - the attempt is yours to retake","info")end
function G.back_to_start()if not G.retries_on_death()then return false end
if not OF.util.can_play(0,G.KIND_RUN)then return false end
local want=bi()if want==nil then return false end
aF=nil
local er=OF.net.warp_local(want.level,want.area,want.act,nil,"Could not put you back at the start of that level.")if er and OF.util.asks(OF.gamemodes,"give_full_health")then
OF.gamemodes.give_full_health()end
if er then
G.note("Back to the start - the attempt is yours to retake","info")end
return er==true
end
G.RETRY_HOLD=L_TRIG or 0x0020
G.RETRY_BUTTON=B_BUTTON or 0x4000
G.RETRY_ACTION={pad="L+B",key="L+Punch"}G.RETRY_WAIT_MOST=300
function G.retry_waiting()
local wait=O.retryWait
if wait==nil then return false end
local pc=gNetworkPlayers[0]
local valid=pc~=nil and pc.currAreaSyncValid==true
if not valid then wait.loaded=true end
local now=get_global_timer~=nil and get_global_timer()or 0
if(wait.loaded and valid)or now-wait.at>G.RETRY_WAIT_MOST or now<wait.at then
O.retryWait=nil
return false
end
return true
end
function G.retry_press()if J()~=G.ACTIVE then O.retryWait=nil return false end
if G.retry_waiting()then return false end
if OF.util.menu_has_screen()then return false end
if not G.retries_on_death()then return false end
if not OF.util.asks(OF.input,"pressed")or not OF.input.held(G.RETRY_HOLD)or not OF.input.pressed(G.RETRY_BUTTON)then
return false
end
if not G.back_to_start()then return false end
G.retries=(G.retries or 0)+1
O.retryWait={at=get_global_timer~=nil and get_global_timer()or 0,loaded=false}return true
end
hook_event(HOOK_ON_DEATH,function(m)if m==nil or m.playerIndex~=0 then return end
if not bp()then return end
if not G.retries_on_death()then return end
if not OF.util.can_play(0,G.KIND_RUN)then return end
aF=bi()end)
local ao=false
local function iw()
local jv=G.counts_stars()
local best,cg,dv=nil,nil,nil
for _,f3 in ipairs(OF.spectate.watchable())do
local li=OF.util.local_from_global(f3)if li~=nil and li~=0 and aa(li)and G.posted_time(li)<=0 and OF.util.can_play(li,G.KIND_RUN)then
local hz=jv and G.stars_got(li)or 0
local near=math.huge
if OF.util.asks(OF.gamemodes,"distance")then
near=OF.gamemodes.distance(0,li)or math.huge
end
if best==nil or hz>cg
or(hz==cg and near<dv)or(hz==cg and near==dv and li<best)then
best,cg,dv=li,hz,near
end
end
end
if best==nil then return nil end
return network_global_index_from_local(best)end
function G.can_watch()if J()~=G.ACTIVE then return false end
if not G.finished then return false end
if not G.in_this_run()then return false end
return OF.util.asks(OF.spectate,"start")and OF.util.asks(OF.spectate,"watchable")end
local function ch()return OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()end
local function f4()if OF.util.menu_has_screen()then return false end
if not OF.input.pressed(L_JPAD)then return false end
if ch()then
if not ao then return false end
OF.spectate.stop()ao=false
return true
end
if not G.can_watch()then return false end
local lU=iw()if lU==nil then
OF.util.report(false,"There is nobody still running to watch.")return true
end
ao=OF.spectate.start(lU)==true
return true
end
local function ix(current)if current==G.ACTIVE or current==G.RESULTS then
if not ch()then ao=false end
return
end
if not ao then return end
ao=false
if OF.util.asks(OF.spectate,"stop")then OF.spectate.stop()end
end
local function bS(m)if m.playerIndex~=0 then return end
local current=J()
OF.rules.with_run_dress(O.hold_contact,current)hw(current)iu(current)f1(current)ix(current)if current==G.OFF then return end
local n5=OF.groups
if n5~=nil and type(n5.mine)=="function"and type(n5.has_list)=="function"and n5.mine()~=n5.RUN and n5.has_list(n5.RUN)then
return
end
OF.input.poll(m)if not OF.panel.open and f4()then
OF.input.eat_presses(m.controller)return
end
if not OF.panel.open and G.retry_press()then
OF.input.eat_presses(m.controller)return
end
if current==G.COUNTDOWN and OF.util.can_play(0,G.KIND_RUN)and not G.gun_gone()then
OF.input.hold(m)end
end
local f5=1.0
local kh=0.15
local aq=nil
local function d3()
local es=_G["gTextures"]if es~=nil and es.star~=nil then return es.star end
if aq~=nil then
if aq==false then return nil end
return aq
end
if get_texture_info==nil then aq=false;return nil end
local ok,jw=pcall(get_texture_info,"texture_hud_char_star")if not ok or jw==nil then aq=false;return nil end
aq=jw
return jw
end
G.star_glyph=d3
local d4="speedrun"
local function aw(hide)
OF.util.hud_hide(HUD_DISPLAY_FLAG_STAR_COUNT,d4,hide and true or false)end
G.hold_vanilla_counter=aw
local function fC()
local target=G.star_target()if target<=0 then
G.tallyWidth=0
return
end
local text=tostring(G.count_now()).."/"..tostring(target)
local jx=OF.util.gold()
local r,g,b=jx.r,jx.g,jx.b
local lV=G.is_team_run()and G.side_of(0)or 0
if lV>0 then
local jy=G.side_team(lV)r,g,b=jy.r,jy.g,jy.b
end
G.tallyWidth=OF.util.corner_counter(d3(),text,r,g,b,0,f5)end
G.tallyWidth=0
function G.tally_width()return G.tallyWidth or 0
end
G.LOOK={TONE={best="best",aheadGain="good",aheadLose={"good",0.45},behindGain={"bad",0.40},behindLose="bad",pb="info",none="ink2",upcoming="mute",},CLOCK_ROWS=5,PANEL_ROWS=34,PANEL_W=320,PAD=12,ROW=22,SPLIT_ROWS=5,RACE_ROWS=8,CARD_W=440,CARD_Y=0.60,ENTER=8,EXIT=5,POP=8,FLASH=6,GO=24,CARD_HOLD=150,BAR=18,STRIP=8,ROLL=12,GOLD=18,PB=42,BAND=78,BOARD_AT=60,RECAP_W=360,LOAD_WAIT=8,}
function G.tone(name)
local t=G.LOOK.TONE[name]if t==nil then return name or"ink"end
if type(t)=="table"then return OF.hud.lighten(t[1],t[2])end
return t
end
G.hudLog={times={}}
local function a4(text,role)
local ki=G.hudLog.times
ki[#ki+1]={text=text,role=role}end
local function hA(fD,hB)
local H=OF.hud
if fD==nil or fD<0 or fD>=G.LOOK.POP then return 1 end
if fD<2 then return 1+(hB-1)*fD/2 end
if fD<4 then return hB end
return hB-(hB-1)*H.ease.out_cubic((fD-4)/4)end
function G.clock_top()
local _,pE=OF.hud.screen()return math.floor(G.LOOK.CLOCK_ROWS*pE/240+0.5)end
function G.panel_top()
local H=OF.hud
local _,pF=H.screen()return math.floor(G.LOOK.PANEL_ROWS*pF/240+0.5)+H.S.s2
end
function G.watched_runner()if not ch()or not G.line_taken()then return nil end
local target=OF.spectate.target
local mD=target~=nil and OF.util.local_from_global(target)or nil
if mD==nil or mD==0 or not aa(mD)then return nil end
return mD
end
function G.clock_reading()
local mE=G.watched_runner()if mE~=nil then
local fE=G.posted_time(mE)if fE>0 then return G.format_time(fE),"good","good",fE,mE end
local kj=G.raceClock or 0
return G.format_time(kj),"ink",nil,kj,mE
end
if G.run_excluded(0)then return OF.lang.t("not racing"),"out",nil,nil,nil end
if not G.in_this_run()then return G.format_time(0),"mute",nil,0,nil end
local frames=G.timer or 0
if G.finished then
if G.lastPbBeaten then
return G.format_time(frames),"pb","pb",frames,0
end
return G.format_time(frames),"good","good",frames,0
end
local best=G.current_best()if best~=nil and frames>best then
return G.format_time(frames),"behindLose",nil,frames,0
end
return G.format_time(frames),"ink",nil,frames,0
end
function G.reserve_clock_row()
local current=J()if current~=G.ACTIVE and current~=G.RESULTS then return false end
if not G.shows_run()then return false end
local H=OF.hud
if H==nil or not OF.util.asks(OF.util,"hud_claim")then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local bottom=G.clock_top()+H.CHIP_H+H.S.s2
local y=OF.util.hud_claim(0,0)if bottom>y then OF.util.hud_push(bottom-y)end
return true
end
local function hC(now)
local H=OF.hud
local jz=G.LOOK
local text,n6,lW,frames,who=G.clock_reading()
local top=G.clock_top()
local mF={clockText=text,clockTone=G.tone(n6),countUp=true,top=top}if lW~=nil then mF.clockTint=G.tone(lW)end
if G.goAt~=nil and now-G.goAt>=0 then mF.enterAge=now-G.goAt end
H.top_cluster(mF,now)
local L=H.cluster_layout(mF)
local bG=G.mySplits[#G.mySplits]if who==0 and bG~=nil then
local beat=bG.kind=="final"and G.pb_moment()and"pb"or(bG.state=="best"and"best"or nil)if beat~=nil then
H.sweep(L.chipX,top,L.chipW,H.CHIP_H,now-(bG.at or now),G.tone(beat),jz.GOLD,220,40)end
end
local hD=G.mySplits[#G.mySplits]if who==0 and hD~=nil and hD.kind~="final"then
local kk=now-(hD.at or now)if kk>=0 and kk<jz.BAR then
local k=1-H.ease.in_cubic(kk/jz.BAR)
local w=L.chipW*(0.3+0.7*H.ease.out_back(math.min(1,kk/6)))H.rect(L.cx-w/2,top+H.CHIP_H+2,w,2,G.tone(hD.state),255*k)end
end
G.hudLog.clock={x=L.chipX,y=top,w=L.chipW,h=H.CHIP_H,text=text,frames=frames,who=who}if frames~=nil then a4(text,"clock")end
end
function G.run_name()
local mode=G.mode()if mode==G.MODE_STARS then
local target=G.star_target()for _,entry in ipairs(G.STAR_TARGETS)do
if entry.stars==target then return OF.lang.t(entry.name)end
end
return OF.lang.fill("@ Star",tostring(target))end
local level=gGlobalSyncTable.ofRunLevel or 0
local title=gGlobalSyncTable.ofRunTitle
if mode==G.MODE_STAR then
local course=OF.util.course_of_level(level)
local name=course~=nil and G.star_name(course,gGlobalSyncTable.ofRunAct or 1)or nil
if type(name)=="string"and name~=""then return G.star_title(name)end
end
if type(title)=="string"and title~=""then
return(string.match(title,"^(.-) %- ")or title)end
return OF.lang.t("Speedrun")end
function G.objective_line()
local mode=G.mode()if mode==G.MODE_STARS then
local target=G.star_target()
local lX=G.is_team_run()and G.side_of(0)or 0
if target>0 and lX>0 then
return OF.lang.fill("@ team: @ stars between you, then beat Bowser in the Sky",G.side_name(lX),tostring(target))end
if target>0 then
return OF.lang.fill("Collect @ stars, then beat Bowser in the Sky",tostring(target))end
return OF.lang.t("No stars at all - straight to Bowser in the Sky")end
local level=gGlobalSyncTable.ofRunLevel or 0
if mode==G.MODE_STAR then
local course=OF.util.course_of_level(level)return OF.lang.fill("Only this star counts - @",course~=nil and OF.util.course_name(course)or OF.lang.t("this course"))end
if level==LEVEL_BITS then return OF.lang.t("Whoever takes the Grand Star wins")end
if G.is_key_stage(level)then return OF.lang.t("Whoever takes the key wins")end
return OF.lang.t("First star wins")end
function G.options_note(all)
local parts={}if all or not G.keeps_text()then
parts[#parts+1]=G.keeps_text()and OF.lang.t("Text boxes kept")or OF.lang.t("Text boxes skipped")end
if all or G.non_stop()then
parts[#parts+1]=G.non_stop()and OF.lang.t("Non-Stop")or OF.lang.t("A star takes you out of the level")end
if all or G.opens_doors()then
parts[#parts+1]=G.opens_doors()and OF.lang.t("Doors open as you run up")or OF.lang.t("Doors as the game has them")end
local seed=tonumber(gGlobalSyncTable[G.RANDO_KEY])or 0
local hE=G.rando_pick()if J()~=G.OFF and seed>0 then hE=G.rando_kinds()end
if hE>0 then
local kl=G.rando_words(hE)parts[#parts+1]=seed>0 and OF.lang.fill("Randomizer (@), castle @",kl,tostring(seed))or OF.lang.fill("Randomizer (@)",kl)end
if G.mirror_on()then parts[#parts+1]=OF.lang.t("Mirrored")end
local sides=G.opt_effective("teams")if sides>=2 then parts[#parts+1]=OF.lang.fill("@ teams",tostring(sides))end
return table.concat(parts," - ")end
G.RANDO_WORDS={[1]="paintings",[2]="secrets",[4]="Bowser stages",[8]="doors"}
function G.rando_words(mG)
local hF={}for _,bit in ipairs({1,2,4,8})do
if math.floor((tonumber(mG)or 0)/bit)%2==1 then
hF[#hF+1]=OF.lang.t(G.RANDO_WORDS[bit])end
end
return table.concat(hF,", ")end
function G.loading_count()
local b1,total,late=0,0,0
local level=gGlobalSyncTable.ofRunLevel
local list=aU()
local gC=false
if type(level)=="number"and level>0 then
for _,entry in ipairs(list)do
if entry.np~=nil and entry.np.currLevelNum==level then gC=true break end
end
end
for _,entry in ipairs(list)do
total=total+1
local mH=entry.np
if mH~=nil then
if mH.currAreaSyncValid==false or mH.currLevelSyncValid==false then
b1=b1+1
elseif gC and mH.currLevelNum~=level and entry.localIndex~=0 then
b1=b1+1
late=late+1
end
end
end
return b1,total,late
end
G.ARRIVE_WAIT=2
G.ARRIVE_WAIT_DEFAULT=G.ARRIVE_WAIT
function G.field_ready(iy)if(iy or 0)>=ai+G.LOOK.LOAD_WAIT then return true end
local gD,_,late=G.loading_count()if gD==0 then return true end
return gD==late and(iy or 0)>=ai+G.ARRIVE_WAIT
end
function G.free_the_unloaded()if not OF.util.is_host()then return 0 end
local pG=OF.groups
if pG==nil or pG.leave==nil then return 0 end
local hG=0
for _,entry in ipairs(aU())do
local n7=entry.np
if entry.localIndex~=0 and n7~=nil
and(n7.currAreaSyncValid==false or n7.currLevelSyncValid==false)then
if pG.leave(entry.localIndex,"leave")~=nil then hG=hG+1 end
end
end
return hG
end
function G.intro_card(seconds,phase)
local card={round=OF.lang.t("SPEEDRUN"),name=G.run_name(),objective=G.objective_line(),rules={},tone="gold"}
local gE,total=G.loading_count()if seconds==nil and gE>0 then
card.rules[#card.rules+1]=OF.lang.fill("Waiting for @ of @ to finish loading",tostring(gE),tostring(total))end
local note=G.options_note(true)if note~=""then card.rules[#card.rules+1]=note end
if G.castleNote then
card.rules[#card.rules+1]=OF.lang.t("The castle is locked for this run - it goes back at the end")end
if type(seconds)=="number"and seconds>=1 then
phase=phase or 0
card.count={n=seconds,frac=math.max(0,math.min(1,phase/30))}card.left=math.max(0,math.min(1,(seconds-phase/30)/ai))end
card.hints={{"pause",OF.lang.t("Controls & rules")}}
local mode=G.mode()if mode==G.MODE_LEVEL or mode==G.MODE_STAR then
card.hints[#card.hints+1]={G.RETRY_ACTION,OF.lang.t("Retry")}end
return card
end
local function dw(now)
local eG=br-G.timer
local seconds=math.max(1,math.ceil(eG/30))if seconds~=G.countDigit then
G.countDigit,G.countPhase=seconds,0
else
G.countPhase=G.countPhase+1
end
local hH=eG<=0
if OF.util.asks(OF.rounds,"star_card")and OF.rounds.star_card(not hH and seconds or nil,G.countPhase)==true then
G.hudLog.card={kind="queuestar",held=hH}return
end
local card=G.intro_card(not hH and seconds or nil,G.countPhase)
local nn=now-(G.countAt or now)
local H=OF.hud
if H.intro_card(card,nn)and OF.util.asks(OF.gamemodes,"countdown_controls")then
OF.gamemodes.countdown_controls(nil,nn)end
G.hudLog.card={kind="countdown",name=card.name,held=hH}end
local function iz(now)if G.goAt==nil then return end
local H=OF.hud
local iA=now-G.goAt
if iA<0 or iA>G.LOOK.GO then return end
if iA<G.LOOK.EXIT then
local card=G.intro_card(nil,0)card.hints,card.rules=nil,{}H.intro_card(card,H.MOTION.base*(1-iA/G.LOOK.EXIT))end
H.go(iA)end
function G.rolled_delta(split,now)if split==nil or split.delta==nil then return nil end
local lY=now-(split.at or now)
local lZ=G.LOOK.ROLL
if lY<0 or lY>=lZ then return split.delta end
local from=split.fromDelta or 0
local k=OF.hud.ease.out_cubic(lY/lZ)return math.floor(from+(split.delta-from)*k+0.5)end
function G.live_delta(dc,iB)if dc==nil or G.finished or J()~=G.ACTIVE then return nil end
local live=(G.timer or 0)-dc
if live<=(iB or 0)then return nil end
return live
end
local function f6(x,y,now)
local H=OF.hud
local bf=G.LOOK
local l_=G.split_book()
local rows=G.split_rows(bf.SPLIT_ROWS)
local mI=G.routeTaken and G.runRoute or l_.best
local km=G.sum_of_best(mI,l_.golds)
local fF,jA=G.previous_segment()if#rows==0 and km==nil then
G.strip=nil
return y
end
local w,pad,bg=bf.PANEL_W,bf.PAD,bf.ROW
local _,_,jB=H.cap("body",1,"A")
local hI=y+pad+jB+8
local target=hI+#rows*bg+4+6+bg*2+pad/2-y
local strip=G.strip
if strip==nil then
strip={h=target}G.strip=strip
end
strip.h=strip.h+(target-strip.h)*0.35
if math.abs(target-strip.h)<0.5 then strip.h=target end
local h=strip.h
local l0=rows[1]~=nil and rows[1].split or nil
if strip.top~=nil and l0~=strip.top then
strip.left,strip.leftAt=strip.top,now
end
strip.top=l0
local iC=G.mySplits[#G.mySplits]
local l1=iC~=nil and(now-(iC.at or now))or 99
local l2=H.ease.out_cubic(math.min(1,math.max(0,l1)/bf.STRIP))
local kn=(1-l2)*bg*0.5
OF.edgehud.panel(x,y,w,h)
local d5=OF.lang.t("SPLITS")
local mJ=H.ink_width(d5,"body")H.text_base(d5,x+w-pad,y+pad+jB,"body","mute",230,"right")
local _,pH=H.cap("body",1,"A")
local jC=G.run_name()if G.mode()~=G.MODE_STARS then
jC=G.course_short(gGlobalSyncTable.ofRunLevel or 0)or jC
end
H.name(string.upper(jC),x+pad,y+pad+jB-pH,"body","gold",255,"left",w-pad*2-mJ-H.S.s3,{key="sr-splits-head"})
local d6=x+w-pad
local fG=d6-78
local fH=fG-52-(x+pad+10)if strip.left~=nil and now-strip.leftAt<bf.STRIP then
local k=H.ease.out_cubic((now-strip.leftAt)/bf.STRIP)
local nq=hI+bg/2-k*bg*0.5
local pd=255*(1-k)*(1-k)H.name_mid(strip.left.name,x+pad+10,nq,"row","ink",pd,"left",fH,{key="sr-split-left"})H.digits_mid(G.format_time(strip.left.frames),d6,nq,"row","ink2",pd,"right")end
local eH=nil
for index,row in ipairs(rows)do
if row.delta~=nil then eH=row.delta end
local top=hI+(index-1)*bg+kn
local iD=top+bg/2
local fI=row.split~=nil and(now-(row.split.at or now))or 99
local k=H.ease.out_cubic(math.min(1,math.max(0,fI)/H.MOTION.fast))
local a=255*k
local mK=(1-k)*10
if row.state=="best"then
if fI<bf.FLASH then
H.plate(x+4,top,w-8,bg-1,{lit=true,tint="best",alpha=1-fI/bf.FLASH})end
H.sweep(x+4,top,w-8,bg-1,fI,"best",bf.GOLD,210,70)H.diamond(x+pad+3,iD,6*H.punch(fI,1.7,2,3,6),"best",a)end
local jD=row.upcoming and"mute"or(row.state=="best"and fI<bf.GOLD and"best"or"ink")H.name_mid(row.name,x+pad+10+mK,iD,"row",jD,a,"left",fH,{key="sr-split"..index})if row.delta~=nil then
local iE=index==#rows or not rows[index+1]or rows[index+1].upcoming
local n8=iE and hA(fI-bf.ROLL,1.25)or 1
H.digits_mid(G.delta_text(G.rolled_delta(row.split,now)),fG,iD,"row",G.tone(row.state),a,"right",n8)end
if row.upcoming and(index==1 or not rows[index-1].upcoming)then
local live=G.live_delta(row.frames,eH)if live~=nil then
local pI=150+90*H.pulse(now,40)H.digits_mid(G.delta_text(live),fG,iD,"row",G.tone(live>0 and"behindLose"or"aheadLose"),pI,"right")G.hudLog.live=live
end
end
local text=G.format_time(row.frames)H.digits_mid(text,d6,iD,"row",row.upcoming and"mute"or"ink2",a,"right")a4(text,row.upcoming and"route"or"split")end
local ko=y+h-(6+bg*2+pad/2)H.rect(x+pad,ko,w-pad*2,1,"edge",40)
local jE=ko+6+bg/2
local l3=jE+bg
H.text_mid(OF.lang.t("Previous segment"),x+pad,jE,"body","mute",230,"left")H.digits_mid(fF~=nil and G.delta_text(fF)or"-",d6,jE,"row",G.tone(jA or"none"),255,"right")H.text_mid(OF.lang.t("Sum of best"),x+pad,l3,"body","mute",230,"left")
local gF=km~=nil and G.format_time(km)or"-"H.digits_mid(gF,d6,l3,"row","ink2",255,"right")if km~=nil then a4(gF,"sob")end
G.hudLog.splits={x=x,y=y,w=w,h=h,rows=#rows,slide=kn}return y+h
end
local function iF(x,y,now)
local H=OF.hud
local hJ=G.LOOK
local rows=G.race_board()if#rows==0 then return y end
local most=hJ.RACE_ROWS
local bH=rows
if#rows>most then
bH={}for index=1,most do bH[index]=rows[index]end
for index=most+1,#rows do
if rows[index].you then bH[most]=rows[index]end
end
end
local stars=G.counts_stars()
local kQ=G.watched_runner()
local w,pad,cL=hJ.PANEL_W,hJ.PAD,hJ.ROW
local _,_,jF=H.cap("body",1,"A")
local hK=y+pad+jF+8
local more=#rows-#bH
local h=hK+#bH*cL+(more>0 and cL or 0)+pad/2-y
OF.edgehud.panel(x,y,w,h)H.text_base(OF.lang.t("RACE"),x+pad,y+pad+jF,"body","gold",255)if more>0 then
H.text_mid(OF.lang.fill("+@ more on the line",tostring(more)),x+w/2,hK+#bH*cL+cL/2,"body","mute",220,"center")end
local dA=0
for _,row in ipairs(rows)do if row.posted>0 then dA=dA+1 end end
H.text_base(OF.lang.fill("@ of @ home",tostring(dA),tostring(#rows)),x+w-pad,y+pad+jF,"body","mute",230,"right")
local fJ=x+pad+14
local kp=fJ+10
local l4=x+w-pad
local fK=l4-70-64
local hL=fK-10
local jG=(stars and(hL-26)or(fK-8))-kp
for index,row in ipairs(bH)do
local top=hK+(index-1)*cL
local fL=top+cL/2
local hM=not row.you and row.localIndex~=nil and row.localIndex==kQ
if hM then OF.edgehud.row(x+4,top,w-8,cL-1,false,"info")end
if row.you then
local pJ=H.digits_width(G.place_label(row.place,row.tied),"row")or 10
OF.edgehud.place_frame(fJ+5,fL,pJ+10,cL-8)end
local n9=row.you and"gold"or(row.posted>0 and"ink"or"ink2")
local iG=(row.posted>0 and H.PODIUM[row.place])or"mute"H.digits_mid(G.place_label(row.place,row.tied),fJ,fL,"row",iG,255,"right")H.name_mid(row.name or"",kp,fL,"row",n9,255,"left",jG,{key="sr-race"..index})if stars then
H.digits_mid(tostring(row.got or 0),hL-12,fL,"row","ink2",255,"right")H.draw_glyph("star",hL-4,fL,9,"gold",255)end
if row.split~=nil then
H.name_mid(row.split,fK,fL,"row","mute",230,"left",64,{key="sr-race-split"..index})end
local d7=nil
if row.place==1 then
if row.posted>0 then d7=G.format_time(row.posted)end
elseif row.gap~=nil then
d7=G.delta_text(row.gap)end
if d7~=nil then
H.digits_mid(d7,l4,fL,"row","ink2",255,"right")a4(d7,row.place==1 and"posted"or"gap")end
end
G.hudLog.race={x=x,y=y,w=w,h=h,rows=#bH}return y+h
end
function G.finish_card()if not G.finished or not G.in_this_run()then return nil end
local frames=G.timer or 0
local card={kicker=string.upper(G.run_name()),time=G.format_time(frames),timeTone="ink",word=OF.lang.t("FINISH"),wordTone="good",pb=G.lastPbBeaten}
local best=G.lastBest
if G.lastPbBeaten and best~=nil then
card.timeTone,card.word,card.wordTone="pb",OF.lang.t("NEW SESSION BEST"),"pb"card.delta,card.deltaTone=G.delta_text(frames-best),"best"elseif G.lastPbBeaten then
card.timeTone="pb"card.line=OF.lang.t("First time this session")elseif best~=nil then
card.delta,card.deltaTone=G.delta_text(frames-best),"behindLose"card.line=OF.lang.t("on your session best")end
if G.underRecord~=nil then
card.record=OF.lang.fill("Under the lobby record by @",G.gap_text(G.underRecord))end
if G.field_size()>=2 then
local place,l5=nil,false
for index,row in ipairs(G.results())do
if row.localIndex==0 then place,l5=row.rank or index,row.tied end
end
if place~=nil then
local oa=l5 and G.place_label(place,true)or OF.hud.ordinal(place)card.place=OF.lang.fill("@ of @",oa,tostring(G.field_size()))end
end
local notes={}
local l6=G.options_note(false)if l6~=""then notes[#notes+1]=l6 end
if G.timedAtCredits then notes[#notes+1]=OF.lang.t("Timed at the credits")end
card.note=table.concat(notes," - ")return card
end
function G.results_card()
local card={kicker=string.upper(G.run_name()),word=OF.lang.t("RACE OVER"),wordTone="gold"}card.line=G.final_line()
local record=G.published_record()if record~=nil then
card.record=OF.lang.fill("Session record @ - @",G.format_time(record.time),record.name)end
return card
end
function G.vanilla_card_up()
local m=gMarioStates[0]return m~=nil and ACT_EXIT_LAND_SAVE_DIALOG~=nil and m.action==ACT_EXIT_LAND_SAVE_DIALOG
end
local function iH(card,k,ob,pe)
local H=OF.hud
local l7=G.LOOK
local sw,pK=H.screen()
local w=l7.CARD_W
local pad=H.CARD_PAD
local _,_,jH=H.cap("body",1,"A")
local _,_,fM=H.cap("title",1,"0")
local _,_,hN=H.cap("body",1,"A")
local lines=0
if card.line~=nil or card.delta~=nil or card.word~=nil then lines=lines+1 end
if card.record~=nil then lines=lines+1 end
if card.note~=nil and card.note~=""then lines=lines+1 end
local h=pad+jH+14+(card.time~=nil and(fM+14)or 0)+lines*(hN+10)+pad-6
local b2=0
if card.note~=nil and card.note~=""then b2=H.ink_width(card.note,"body")end
if card.line~=nil then b2=math.max(b2,H.ink_width(card.line,"body")+80)end
if card.record~=nil then b2=math.max(b2,H.ink_width(card.record,"body"))end
w=math.min(sw-H.MARGIN*2,math.max(w,b2+pad*2))
local x=sw/2-w/2
local y=pK*l7.CARD_Y-h/2+ob
local a=255*k
local strip=card.pb and"pb"or"gold"
local cM=nil
H.plate(x,y,w,h,{alpha=k,lit=card.pb==true})H.rect(x+2,y,w-4,3,G.tone(strip),a)
local base=y+pad+jH
local iI=0
if card.place~=nil then
iI=H.ink_width(card.place,"body")+H.S.s3
H.text_base(card.place,x+w-pad,base,"body","ink2",a,"right")end
local _,pL=H.cap("body",1,"A")H.name(card.kicker or"",x+pad,base-pL,"body","gold",a,"left",w-pad*2-iI,{key="sr-card-kicker"})base=base+14
if card.time~=nil then
local nr=base+fM/2
H.digits_mid(card.time,sw/2,nr,"title",G.tone(card.timeTone),a,"center",pe)a4(card.time,"card")cM={sw/2,nr,H.digits_width(card.time,"title")}base=base+fM+14
end
local function line(parts)
local total=0
for _,part in ipairs(parts)do
part.w=part.digits and H.digits_width(part.text,"body")or H.ink_width(part.text,"body")total=total+part.w
end
total=total+10*(#parts-1)
local mL=sw/2-total/2
for _,part in ipairs(parts)do
if part.digits then
H.digits_mid(part.text,mL,base+hN/2,"body",part.tone,a,"left")else
H.text_base(part.text,mL,base+hN,"body",part.tone,a)end
mL=mL+part.w+10
end
base=base+hN+10
end
local first={}if card.word~=nil and card.time~=nil then first[#first+1]={text=card.word,tone=G.tone(card.wordTone)}end
if card.delta~=nil then
first[#first+1]={text=card.delta,tone=G.tone(card.deltaTone),digits=true}end
if card.line~=nil then first[#first+1]={text=card.line,tone="ink2"}end
if card.time==nil and card.word~=nil then
H.text_mid(card.word,sw/2,base+fM/2,"title",G.tone(card.wordTone),a,"center")base=base+fM+14
first={}if card.line~=nil then first[1]={text=card.line,tone="ink"}end
end
if#first>0 then line(first)end
if card.record~=nil then line({{text=card.record,tone="gold"}})end
if card.note~=nil and card.note~=""then
H.text_base(card.note,sw/2-H.ink_width(card.note,"body")/2,base+jH,"body","mute",a)end
G.hudLog.card={kind=card.time~=nil and"finish"or"results",x=x,y=y,w=w,h=h,word=card.word,line=card.line,place=card.place}if cM~=nil then return cM[1],cM[2],cM[3]end
return nil
end
function G.pb_moment()return G.finished==true and G.lastPbBeaten==true and G.lastBest~=nil
end
local function et(oc,l8,kq,fN,now)
local H=OF.hud
local l9=G.LOOK
if fN==nil or fN<0 then return false end
if G.pbFlashFor~=G.cardAt then
G.pbFlashFor=G.cardAt
H.flash(now,0.22,6)end
if fN<l9.PB then
local t=fN/l9.PB
local k=H.ease.out_cubic(t)
local hO=18+30*k
local kr=hO+10+22*(1-t)
local a=230*(1-H.ease.in_cubic(t))
local pM=G.tone("pb")for i=0,15 do
local ks=i*math.pi/8+0.2
local c,s=math.cos(ks),math.sin(ks)
local sx=kq/2/30+1
H.line(oc+c*hO*sx,l8+s*hO,oc+c*kr*sx,l8+s*kr,2,(i%2==0)and pM or"gold",a)end
end
if fN>=4 then
H.cue_once("sr-pb"..tostring(G.cardAt),"pb")
local word=OF.lang.t("PB!")
local jI=H.punch(fN-4,1.45,2,3,6)
local od=(H.ink_width(word,"body")+H.S.s3)*jI
local _,_,oe=H.cap("body",1,"A")
local kR=(oe+H.S.s2+2)*jI
local og=oc+kq/2+H.S.s3
H.plate(og,l8-kR/2,od,kR,{tint=G.tone("pb"),lit=true})H.text_in(word,og,l8-kR/2,od,kR,"body","ink",255,jI)G.hudLog.pb={x=og,y=l8-kR/2,w=od,h=kR,age=fN}end
return true
end
local function eN(now)
local eu=G.LOOK
local H=OF.hud
if not G.finished or not G.in_this_run()then return false end
if G.vanilla_card_up()then
G.cardAt=nil
return true
end
if G.cardAt==nil then G.cardAt=now end
local gG=now-G.cardAt
local k=H.ease.out_cubic(math.min(1,gG/eu.ENTER))
local ma=(1-k)*12
if J()==G.ACTIVE and gG>eu.CARD_HOLD+eu.EXIT then return true end
local card=G.finish_card()if card==nil then return false end
if J()==G.ACTIVE then
if gG>eu.CARD_HOLD then
k=1-H.ease.in_cubic((gG-eu.CARD_HOLD)/eu.EXIT)ma=0
end
end
local pf,pN,tw=iH(card,k,ma,hA(gG-2,1.18))if pf~=nil and k>0.5 and G.pb_moment()then et(pf,pN,tw,gG,now)end
return true
end
G.endRows={}
function G.end_rows()
local rows=G.race_board()
local out=G.endRows
for index,row in ipairs(rows)do
local e=out[index]if e==nil then
e={}out[index]=e
end
local done=row.posted>0
e.name,e.localIndex,e.you=row.name or"",row.localIndex,row.you==true
e.out=not done
e.side=row.side
e.score=done and G.format_time(row.posted)or OF.lang.t("DNF")e.stat=(done and row.place>1 and row.gap~=nil)and G.delta_text(row.gap)or""end
for index=#out,#rows+1,-1 do out[index]=nil end
return out
end
G.endSides={}
function G.end_sides()
local sides=G.endSides
for index=#sides,1,-1 do sides[index]=nil end
local count=G.team_count()if count<2 then return sides end
local best,fO=nil,nil
local kS=G.end_rows()for ev=1,count do
local jJ=G.side_team(ev)
local entry={label=G.side_name(ev),colour={jJ.r,jJ.g,jJ.b},rows={},side=ev}
local time=nil
for _,row in ipairs(kS)do
if row.side==ev then
entry.rows[#entry.rows+1]={name=row.name,score=row.score,you=row.you,out=row.out,localIndex=row.localIndex}end
end
for _,row in ipairs(G.race_board())do
if row.side==ev and row.posted>0 and(time==nil or row.posted<time)then
time=row.posted
end
end
entry.score=time~=nil and G.format_time(time)or"-"if time~=nil and(best==nil or time<best)then best,fO=time,ev end
if#entry.rows>0 then sides[#sides+1]=entry end
end
for _,entry in ipairs(sides)do entry.winner=entry.side==fO end
return sides
end
G.RECAP_FIXED=0
G.RECAP_HEAD=28
local function ci(x,y,w,mb,oh)
local H=OF.hud
local pO=G.LOOK
local card=G.finish_card()
local cN=G.mySplits
if card==nil and#cN==0 then return 0 end
local _,pP=H.screen()
local pad,aO=H.CARD_PAD,H.ROW
local _,_,pQ=H.cap("caption",1,"A")
local _,_,jK=H.cap("title",1,"0")
local _,_,jL=H.cap("body",1,"A")
local face=G.RECAP_HEAD
local kt=pad+face+H.S.s2
local mM=card~=nil and(jK+H.S.s3+jL+H.S.s3)or 0
local mN=H.S.s2+aO*2+pad/2
local fixed=kt+mM+mN+H.S.s2
local room=math.max(1,math.floor((pP-H.MARGIN*2-fixed-aO)/aO))
local d8=math.min(#cN,room)
local b3=#cN-d8
local h=fixed+d8*aO+(b3>0 and aO or 0)if not oh then return h end
local k=H.ease.out_cubic(math.max(0,mb)/H.MOTION.base)
local a=255*k
y=y+(1-k)*16
local ku=G.pb_moment()H.plate(x,y,w,h,{alpha=k,lit=ku})H.rect(x+2,y,w-4,3,G.tone(ku and"pb"or"gold"),a)
local kv=x+pad
local gH=OF.lang.t("YOUR RUN")
local oi=H.ink_width(gH,"caption")H.text_mid(gH,x+w-pad,y+pad+face/2,"caption","mute",a,"right")H.name_mid(string.upper(G.run_name()),kv,y+pad+face/2,"body","gold",a,"left",x+w-pad-oi-H.S.s2-kv,{key="sr-recap-name"})
local base=y+kt
if card~=nil then
local ns=base+jK/2
local pg=hA(mb-2,1.18)H.digits_mid(card.time,x+pad,ns,"title",G.tone(card.timeTone),a,"left",pg)a4(card.time,"recap")if card.place~=nil then
H.text_mid(card.place,x+w-pad,ns,"body","ink2",a,"right")end
base=base+jK+H.S.s3
local lx=x+pad
local jM=base+jL/2
if card.word~=nil then
H.text_mid(card.word,lx,jM,"body",G.tone(card.wordTone),a,"left")lx=lx+H.ink_width(card.word,"body")+H.S.s2
end
if card.delta~=nil then
H.digits_mid(card.delta,lx,jM,"body",G.tone(card.deltaTone),a,"left")lx=lx+H.digits_width(card.delta,"body")+H.S.s2
end
if card.line~=nil then
H.name_mid(card.line,lx,jM,"body","ink2",a,"left",x+w-pad-lx,{key="sr-recap-line"})end
base=base+jL+H.S.s3
end
H.rect(x+pad,base,w-pad*2,1,"edge",40*k)base=base+H.S.s2/2
local eV=x+w-pad
local iJ=eV-78
local jN=iJ-52-(x+pad+12)if b3>0 then
H.text_mid(OF.lang.fill("+@ earlier splits",tostring(b3)),x+pad+12,base+aO/2,"caption","mute",a,"left")base=base+aO
end
local d9=0
for _,split in ipairs(cN)do
if split.state=="best"then d9=d9+1 end
end
for i=1,d8 do
local split=cN[b3+i]
local rk=H.ease.out_cubic(H.progress(mb,H.MOTION.base+(i-1)*2,H.MOTION.fast))*k
local ra=255*rk
local iK=base+(i-1)*aO+aO/2
local mO=(1-rk)*10
if i%2==0 then H.rect(x+8,iK-aO/2,w-16,aO-1,"edge",14*rk)end
if split.state=="best"then
H.diamond(x+pad+3,iK,6,"best",ra)end
H.name_mid(split.name,x+pad+12+mO,iK,"rowSmall",split.kind=="final"and"gold"or"ink",ra,"left",jN,{key="sr-recap"..i})if split.delta~=nil then
H.digits_mid(G.delta_text(split.delta),iJ,iK,"rowSmall",G.tone(split.state),ra,"right")end
H.digits_mid(G.format_time(split.frames),eV,iK,"rowSmall","ink2",ra,"right")end
base=base+d8*aO+H.S.s2
H.rect(x+pad,base-H.S.s1,w-pad*2,1,"edge",40*k)
local hP=base+aO/2
H.text_mid(OF.lang.t("Gold segments"),x+pad,hP,"body","mute",a*0.9,"left")H.digits_mid(tostring(d9),eV,hP,"row",d9>0 and"best"or"ink2",a,"right")
local mc=G.split_book()
local nt=G.sum_of_best(mc.best or G.runRoute,mc.golds)H.text_mid(OF.lang.t("Sum of best"),x+pad,hP+aO,"body","mute",a*0.9,"left")H.digits_mid(nt~=nil and G.format_time(nt)or"-",eV,hP+aO,"row","ink2",a,"right")G.hudLog.recap={x=x,y=y,w=w,h=h,rows=d8,earlier=b3,golds=d9}return h
end
G.draw_recap=ci
function G.end_board_shows(card)if card==nil then card=G.finish_card()end
local runner=card~=nil or#G.mySplits>0
local md=G.is_team_run()
local field=G.field_size()>=2 or md
return runner,md,field,field or runner
end
function G.board_up()if J()~=G.RESULTS then return false end
if not G.shows_run()then return false end
local now=OF.hud~=nil and type(OF.hud.now)=="function"and OF.hud.now()or 0
if now-(G.resultsAt or now)<G.LOOK.BOARD_AT then return false end
return select(4,G.end_board_shows())==true
end
G.END_BOARD={columns={"TIME","GAP"},podium=true,reveal="up"}
local function ew(now)
local H=OF.hud
local hQ=G.LOOK
if G.vanilla_card_up()then return end
local kw=now-(G.resultsAt or now)
local card=G.finish_card()
local word,sub,jO
if card~=nil then
word=(card.pb and G.lastBest~=nil)and"NEW BEST"or"FINISHED"sub,jO=card.place,word=="NEW BEST"and G.tone("pb")or"gold"else
local rc=G.results_card()word,sub,jO="RACE OVER",rc.line,"gold"end
G.hudLog.band={word=word,sub=sub}
local a5=kw-hQ.BOARD_AT
local runner,mf,field,dB=G.end_board_shows(card)if a5>=0 and dB then
local oj,sh=H.screen()
local cO=hQ.RECAP_W
local key="sr-end"..tostring(G.resultsAt)
local bI=G.END_BOARD
bI.title=G.run_name()
local record=G.published_record()bI.sub=record~=nil and OF.lang.fill("Session record @ - @",G.format_time(record.time),record.name)or OF.lang.t("RACE")bI.key=key
local beside=runner and field and oj>=H.MARGIN*2+cO+16+H.BOARD_W
bI.minX=beside and(H.MARGIN+cO+16)or nil
if field then
local jP
if mf then
jP=H.team_board(G.end_sides(),{title=bI.title,sub=bI.sub,key=key,minX=bI.minX},a5)~=nil
else
jP=H.scoreboard(G.end_rows(),bI,a5)==true
end
if jP then G.hudLog.card={kind=mf and"teams"or"board"}end
end
if runner and(beside or not field)then
local h=ci(0,0,cO,a5,false)if h>0 then
local x=beside and H.MARGIN or(oj/2-cO/2)if not field then
H.rect(0,0,oj,sh,H.C.shade,110*H.ease.out_cubic(a5/H.MOTION.base))end
ci(x,math.max(H.MARGIN,sh/2-h/2),cO,a5,true)if not field then G.hudLog.card={kind="recap"}end
end
end
end
if kw<hQ.BAND or not dB then
local mP=dB and H.progress(kw,hQ.BAND-8,8)or 0
H.state.result={kind=word=="NEW BEST"and"draw"or"win",word=OF.lang.t(word),sub=sub}H.band(OF.lang.t(word),sub,jO,kw,mP)end
end
local function bj()if ao and ch()then return end
if not G.can_watch()then return end
local H=OF.hud
local list={{"watch",OF.lang.t("Watch the runners")}}
local ph,pi=H.screen()
local y=H.corner_hint_y()
local width=H.hint_row_width(list)if ph-H.MARGIN-width<OF.util.camera_icon_left(ph,pi)then
y=math.min(y,OF.util.camera_icon_top(pi)-H.HINT_SIZE-4)end
H.hints(list,{y=y})G.hudLog.hint={y=y,w=width}end
G.COIN_HOLD="speedrun-coins"
function G.render_coins()
local m,pj=gMarioStates[0],gNetworkPlayers[0]if m==nil or pj==nil or(pj.currCourseNum or 0)<1 then return 0 end
if OF.util.asks(OF.modifiers,"coin_hit_hud")and OF.modifiers.coin_hit_hud()~=nil then
return 0
end
local textures=_G["gTextures"]
local ol=textures~=nil and textures.coin or nil
return OF.util.corner_counter(ol,tostring(m.numCoins or 0),255,255,255,G.tallyWidth or 0,1.0)or 0
end
G.NOTE_TONE={good="good",warn="warn",bad="bad",info="ink"}G.NOTE_ICON={good="capture",warn="bomb",bad="kill",info="score"}
function G.note(gI,kind,value,iL)
local H=OF.hud
if J()~=G.OFF and H~=nil and type(H.feed_push)=="function"then
H.feed_push({left=OF.lang.fill(gI,value,iL),leftColour=G.NOTE_TONE[kind]or"ink",icon=G.NOTE_ICON[kind]or"score",mine=true})return"feed"end
OF.notify.show(gI,kind,nil,value,iL)return"toast"end
local function eO(now)
local H=OF.hud
local x,y=H.MARGIN,G.panel_top()
local runner=G.in_this_run()and not G.run_excluded(0)and G.watched_runner()==nil
if runner then
local under=f6(x,y,now)if under>y then y=under+H.S.s2 end
end
if not runner or G.field_size()>=2 then iF(x,y,now)end
end
local function mg()if OF.util.asks(OF.venues,"holds_camera")and OF.venues.holds_camera()then return end
local current=J()
local live=current~=G.OFF
local running=live and G.shows_run()aw(running)
OF.util.hud_hide(HUD_DISPLAY_FLAG_COIN_COUNT,G.COIN_HOLD,running)if not running then
G.tallyWidth=0
if live and not OF.util.menu_has_screen()then
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)bj()end
return
end
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
local H=OF.hud
local now=H.now()
local cP=G.hudLog
cP.clock,cP.card,cP.splits,cP.race,cP.hint,cP.band=nil,nil,nil,nil,nil,nil
cP.live,cP.pb,cP.recap=nil,nil,nil
for index=#cP.times,1,-1 do cP.times[index]=nil end
G.tallyWidth=0
if G.counts_stars()then fC()end
G.tallyWidth=(G.tallyWidth or 0)+G.render_coins()if current==G.COUNTDOWN then
dw(now)else
hC(now)
local kT=current==G.RESULTS
and now-(G.resultsAt or now)>=G.LOOK.BOARD_AT
and select(4,G.end_board_shows())if not kT then eO(now)end
local _,pR=H.screen()H.feed_draw(now,math.max(H.MARGIN,OF.util.counters_bottom(pR)+H.S.s2))if current==G.ACTIVE then
iz(now)eN(now)G.ghost_gap_hud()elseif current==G.RESULTS then
ew(now)end
H.flash_draw(now)end
bj()end
function G.wire_whole(value)
local number=tonumber(value)if number==nil or number~=number or number==math.huge or number==-math.huge then
return nil
end
return math.floor(number)end
G.WIRE_AREA_MOST=7
G.WIRE_ACT_MOST=7
hook_event(HOOK_ON_MODS_LOADED,function()if OF.net==nil or OF.net.register_action==nil then return end
OF.net.register_action(G.OPTS_ACTION,"speedrun",function(eI,x,_,z)if not OF.util.is_host()then return false,"Only the host."end
local iM=string.match(tostring(z),"^preset:(%a+)$")if iM~=nil then return G.apply_opt_preset(iM,eI)end
return G.set_opt(tostring(z),tonumber(x),eI)end)
local panel=OF.panel
if panel~=nil and type(panel.PAGES)=="table"and panel.PAGES.runopts==nil then
panel.PAGES.runopts={title="Speedrun settings",tab="race",up="starcount",build=function()return G.build_opts_page(panel)end,}end
OF.net.register_action(G.LEVEL_ACTION,"run_start",
function(mQ,level,area,nu)if not OF.util.is_host()then return false,"Only the host."end
local cj=G.wire_whole(level)if cj==nil or cj<=0 then return false,"No such level."end
local aG,b4=1,1
if area~=nil then aG=G.wire_whole(area)end
if nu~=nil then b4=G.wire_whole(nu)end
if aG==nil or b4==nil or aG>G.WIRE_AREA_MOST
or b4>G.WIRE_ACT_MOST then
return false,"No such level."end
if aG<1 then aG=1 end
if b4<1 then b4=1 end
return G.start_level({level=cj,area=aG,act=b4,name=OF.util.level_name(cj,aG),},mQ)end)
OF.net.register_action(G.STAR_ACTION,"run_start",
function(mR,course,pk)if not OF.util.is_host()then return false,"Only the host."end
local bJ=G.wire_whole(course)
local ea=G.wire_whole(pk)if bJ==nil or ea==nil
or bJ<1 or ea<1 or ea>7 then
return false,"No such star."end
if not G.on_star_page(bJ)then return false,"No such star."end
return G.start_star(bJ,ea,mR)end)
OF.net.register_action(G.STARS_ACTION,"run_start",
function(mS,target)if not OF.util.is_host()then return false,"Only the host."end
return G.start_stars(target,mS)end)end)hook_event(HOOK_UPDATE,fW)hook_event(HOOK_UPDATE,fp)hook_event(HOOK_ON_INTERACT,bR)hook_event(HOOK_ON_LEVEL_INIT,eM)hook_event(HOOK_BEFORE_MARIO_UPDATE,bS,OF.LOCAL_MARIO)hook_event(HOOK_ON_HUD_RENDER,function()G.ghost_give_back()mg()end,{group="RUN"})
local function bK()
local jQ=OF.util.hudHeldBy
if jQ==nil then return end
local coins=jQ[HUD_DISPLAY_FLAG_COIN_COUNT]
local stars=jQ[HUD_DISPLAY_FLAG_STAR_COUNT]if(coins==nil or coins[G.COIN_HOLD]==nil)and(stars==nil or stars[d4]==nil)then return end
if J()~=G.OFF and G.shows_run()then return end
aw(false)
OF.util.hud_hide(HUD_DISPLAY_FLAG_COIN_COUNT,G.COIN_HOLD,false)end
G.let_counters_go=bK
hook_event(HOOK_UPDATE,bK,{group="any"})if HOOK_ON_HUD_RENDER_BEHIND~=nil then
hook_event(HOOK_ON_HUD_RENDER_BEHIND,function()G.reserve_clock_row()end,{group="RUN"})end
function G.build_starcount_page(panel)
local rows={}table.insert(rows,panel.label_row(
OF.lang.t("Every save is wiped to zero. Collect the count, then beat Bowser.")))table.insert(rows,panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Speedrun settings..."),255,255,255,function()panel.go("runopts")end),"text boxes, what a star does, the doors, the Randomizer, the Mirror and teams, for every race"))table.insert(rows,panel.with_help(panel.row(OF.lang.t("Your bests and sums of best..."),255,255,255,
function()panel.go("runbests")end),"per category: your best time and the sum of your best segments, kept on this machine"))
local groups={{name="The five categories",main=true,help="the five counts anybody who runs this game already races"},{name="Also run",main=false,help="the ones a lobby asks for that are not one of the five"},}for _,group in ipairs(groups)do
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t(group.name)),group.help))for _,entry in ipairs(G.STAR_TARGETS)do
if(entry.main==true)==group.main then
local target=entry.stars
local best=G.personal_best(0,nil,G.MODE_STARS,target)table.insert(rows,panel.with_help(panel.with_right(G.lock_door("r.s"..tostring(target),panel.gated_confirm_row("run_start","stars"..tostring(target),
OF.lang.t(entry.name),255,215,0,function()
OF.util.report(G.start_stars(target,0))panel.close()end)),best~=nil and G.format_time(best)or""),entry.blurb))end
end
end
if OF.records~=nil then
OF.records.page_rows(panel,rows,"r.s","Lobby records",OF.records.TOP,"Clear the category records")
OF.records.page_rows(panel,rows,"r.","Level and star race records",1,"Clear the level race records","r.s")
OF.records.doubt_rows(panel,rows)if OF.records.ghost_rows~=nil then OF.records.ghost_rows(panel,rows)end
end
table.insert(rows,panel.back_row())return rows
end
G.TRICK_NOTE="Trick bans (BLJ, MIPS clip, DDD skip) are on your honour - not enforced"G.JOIN_MODES="Join game modes"G.JOIN_RUNS="Join speedruns"G.JOIN_BOTH="Join game modes / speedruns"G.JOIN_MODES_HELP="ticked: rounds of a game mode deal you in - unticked: you play on your own meanwhile"G.JOIN_RUNS_HELP="ticked: speedruns count you as a runner - unticked: a race leaves you where you are"G.JOIN_BOTH_HELP="left box (A): game modes deal you in - right box (Z): speedruns count you as a runner"G.JOIN_BOTH_HELP_THEM="left box (A): game modes deal them in - right box (Z): speedruns count them as a runner"
function G.take_part_rows(panel)
local rows={}if G.muted_out(0)then
table.insert(rows,panel.with_help(panel.label_row(panel.tick(false,"")..panel.tick(false,OF.lang.t(G.JOIN_BOTH)).."   "..OF.lang.t("(Muted)")),"muted players take no part until they are raised"))return rows
end
local gJ=not G.chose_out(0,G.KIND_MODE)
local iN=not G.chose_out(0,G.KIND_RUN)
local built=panel.row(panel.tick(gJ,"")..panel.tick(iN,OF.lang.t(G.JOIN_BOTH)),255,255,255,function()if OF.util.asks(OF.outseat,"toggle")then
OF.util.report(OF.outseat.toggle())else
OF.util.report(G.set_excluded(0,gJ,G.KIND_MODE))end
end)built.altAction=function()
OF.util.report(G.set_excluded(0,iN,G.KIND_RUN))end
built.altBox=2
built.actionLabel="game modes"built.altLabel="speedruns"table.insert(rows,panel.with_help(built,G.JOIN_BOTH_HELP))return rows
end
G.OPT_NOTES={{text="These settings keep their own bests - not mixed with vanilla runs",shownIf=function(pick)for _,row in ipairs(G.OPTS)do
if pick(row.key)~=row.vanilla then return true end
end
return false
end},{text="Only a race is changed - the lobby gets its own back."},}
function G.opt_row(panel,row)
local key=row.key
local step=G.opt(key)
local kx=#row.steps==2 and row.steps[1]=="off"and row.steps[2]=="on"
local text=kx and panel.tick(step==2,OF.lang.t(row.name))or OF.lang.t(row.name)
local built=panel.gated_row("speedrun",text,255,220,120,
function()
OF.util.report(G.set_opt(key,step%#row.steps+1))end)
local word=row.steps[step]if word=="off"then word="none"end
if not kx then built=panel.with_right(built,OF.lang.t(word))end
local help=row.stepHelp~=nil and row.stepHelp[step]or row.help
return panel.with_key(panel.with_help(built,OF.lang.t(help)),"speedrun:"..key)end
G.RANDO_NOTES={"One castle number a race, the same castle for every runner.","Every mix is timed apart from the others.",}
function G.build_rando_rows(panel)
local ky=G.rando_pick()
local rows={panel.with_help(panel.header_row(OF.lang.t("Randomizer")),OF.lang.fill("course paintings, secret levels, Bowser stages and castle doors, each on or off - on now: @",ky>0 and G.rando_words(ky)or OF.lang.t("nothing"))),}for _,row in ipairs(G.OPTS)do
if row.group=="rando"and G.opt_shown(row)then
table.insert(rows,G.opt_row(panel,row))end
end
for _,text in ipairs(G.RANDO_NOTES)do
table.insert(rows,panel.label_row(OF.lang.t(text)))end
return rows
end
function G.build_opts_page(panel)
local rows={}
local now=G.opt_preset_now()table.insert(rows,panel.with_help(panel.with_right(panel.gated_row("speedrun",OF.lang.t("Play it as"),255,220,120,function()
OF.util.report(G.step_opt_preset())end),now~=nil and OF.lang.t(now.name)or OF.lang.t("custom")),
OF.lang.t(now~=nil and now.help or"Vanilla is one press: the speedrun.com rules")))for _,row in ipairs(G.OPTS)do
if row.group=="rando"then
elseif G.opt_shown(row)then
table.insert(rows,G.opt_row(panel,row))end
end
local eb=G.ghosts_choice()
local f7={off="no ghosts - a run is still timed and your best kept",mine="your own best run of this category races beside you - only you see it",record="the lobby's record run races beside you, where the host keeps its ghost - only you see it",both="your best and the lobby's record, the gap to the nearer at the top",}table.insert(rows,panel.with_key(panel.with_help(panel.with_right(panel.row(OF.lang.t("Ghosts"),255,220,120,function()
OF.util.report(G.step_ghosts())end),OF.lang.t(eb)),OF.lang.t(f7[eb])),"speedrun:ghost"))
local pU=OF.records~=nil and OF.records.ghost or nil
if pU~=nil and pU.pick~=nil and(eb=="record"or eb=="both")then
local place=G.record_place()table.insert(rows,panel.with_key(panel.with_help(panel.with_right(panel.row(OF.lang.t("Record ghost"),255,220,120,function()
OF.util.report(G.step_record_place())end),OF.lang.fill("#@ of the lobby",place)),
OF.lang.t("the lobby record at this place races beside you, where the host keeps its ghost - only you see it")),"speedrun:recghost"))end
local kz=G.rival_pick()
local hR={off="no rival in a star's run",normal="a star's run: your best run of that star races beside you",master="a star's run: your best run of that star, 5% faster - beat it to be the master",}table.insert(rows,panel.with_key(panel.with_help(panel.with_right(panel.row(OF.lang.t("Rival"),255,220,120,function()
local now=G.rival_pick()
local mh={off="normal",normal="master",master="off"}
OF.util.report(G.set_rival(mh[now]))end),OF.lang.t(kz)),OF.lang.t(hR[kz])),"speedrun:rival"))
local sides=G.opt("teams")if sides>=2 then
local pick=G.my_pick()if pick>sides then pick=0 end
local current=J()
local kA=(current==G.COUNTDOWN or current==G.ACTIVE)and G.is_team_run()
local mi=kA and G.side_of(0)or 0
local kB=pick>0 and G.side_name(pick)or OF.lang.t("any")
local help=OF.lang.t(pick>0 and"the side you ask for - the host's deal puts you there while that side has space"or"the deal puts you where a side is short")if kA then
kB=mi>0 and G.side_name(mi)or OF.lang.t("none")help=OF.lang.t("the teams stay as dealt until this race ends")end
table.insert(rows,panel.with_key(panel.with_help(panel.with_right(panel.row(OF.lang.t("Your team"),255,220,120,function()
OF.util.report(G.set_pick((pick+1)%(sides+1)))end),kB),help),"speedrun:pick"))end
for _,note in ipairs(G.OPT_NOTES)do
if G.opt_shown(note)then
table.insert(rows,panel.label_row(OF.lang.t(note.text)))end
end
for _,row in ipairs(G.build_rando_rows(panel))do table.insert(rows,row)end
table.insert(rows,panel.back_row())return rows
end
function G.build_bests_page(panel)
local rows={}
local list=G.splits_read()
local ec={}for kU in pairs(list)do ec[#ec+1]=kU end
table.sort(ec,function(a,b)return tostring(list[a].label)<tostring(list[b].label)end)if#ec==0 then
table.insert(rows,panel.label_row(OF.lang.t("No finished run yet - finish one and its splits are kept here.")))end
for _,ex in ipairs(ec)do
local pl,nv=G.splits_numbers(list[ex])table.insert(rows,panel.with_right(panel.label_row(tostring(list[ex].label or ex)),
OF.lang.fill("PB @  SoB @",pl~=nil and G.format_time(pl)or"-",nv~=nil and G.format_time(nv)or"-")))end
table.insert(rows,panel.back_row())return rows
end
function G.build_page(panel)
local rows={}for _,tick in ipairs(G.take_part_rows(panel))do
table.insert(rows,tick)end
local join=OF.util.asks(OF.gamemodes,"lobby_join_row")and OF.gamemodes.lobby_join_row(panel)or nil
if join~=nil then table.insert(rows,join)end
local who=OF.util.asks(OF.whoplays,"list_door")and OF.whoplays.list_door(panel)if who then table.insert(rows,who)end
if J()~=G.OFF then
local title=gGlobalSyncTable.ofRunTitle or"a run"
local ck=panel.label_row(OF.lang.fill("Running: @",title))if OF.util.asks(panel,"with_pulse")then
ck=panel.with_pulse(ck,true)end
table.insert(rows,ck)table.insert(rows,panel.gated_row("end_round",
OF.lang.t("Stop the speedrun"),255,140,90,function()G.stop(false,0)panel.close()end))end
if OF.util.asks(OF.gamemodes,"is_open")and OF.gamemodes.is_open()then
table.insert(rows,panel.gated_row("end_round",
OF.lang.t("Stop the round"),255,140,90,function()if OF.util.report(OF.gamemodes.stop(false,0))then panel.close()end
end))end
local ed=OF.util.asks(OF.gamemodes,"tabletop_games")and OF.gamemodes.tabletop_games()or 0
local iO=ed>0
and OF.lang.fill("Game modes (@ +@)...",#OF.gamemodes.LIST,ed)or OF.lang.fill("Game modes (@)...",#OF.gamemodes.LIST)
local cQ=panel.with_tone(panel.door_for_either("speedrun","mode_start",iO,255,255,255,function()panel.go("gamemodes")end),"key")if OF.util.asks(panel,"live")then
cQ=panel.with_pulse(cQ,panel.live("round","queue","rotation","tournament"))end
table.insert(rows,panel.rest_row(panel.with_help(cQ,"round games, then the table games a Table Top round deals - open one for its settings and its start")))if OF.util.asks(OF.rounds,"preset_row")then
table.insert(rows,OF.rounds.preset_row(panel))end
if OF.util.asks(OF.bingo,"build_page")then
local cR=panel.row(
OF.util.asks(OF.bingo,"running")and OF.bingo.running()and OF.lang.t("Bingo - the lobby's card...")or OF.lang.t("Bingo - deal the lobby a card..."),255,255,255,function()panel.go("bingo")end)if OF.util.asks(panel,"live")then
cR=panel.with_pulse(cR,panel.live("bingo"))end
table.insert(rows,panel.with_help(cR,"twenty-five things to do, dealt to the whole lobby at once"))end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Speedruns")),"races against the clock for the whole lobby, from a whole-game category to one star"))table.insert(rows,panel.with_help(panel.gated_row("run_start",
OF.lang.t("Speedrun categories..."),255,215,0,function()panel.go("starcount")end),"0, 1, 16, 70 and 120 Star, the two run beside them, and every race's settings"))table.insert(rows,panel.with_help(G.lock_door("r.first",panel.gated_row("run_start",
OF.lang.t("Race a level - first star wins..."),255,255,255,function()panel.levelMode="run"panel.runKind="star"panel.go("groups")end)),"pick any level and the first star anybody takes in it ends the race"))table.insert(rows,panel.with_help(G.lock_door("r.key",panel.gated_row("run_start",
OF.lang.t("Race Bowser - whoever takes the key wins..."),255,200,90,function()panel.levelMode="run"panel.runKind="key"panel.group=OF.BOWSER_GROUP
panel.go("levels")end)),"the three Bowser stages - two end on a key, the last on the Grand Star - and everybody gets their own Bowser"))table.insert(rows,panel.with_help(G.lock_door("r.star",panel.gated_row("run_start",
OF.lang.t("Race one named star..."),255,255,255,function()panel.starCourse=nil
panel.go("stars")end)),"a course and one of its seven stars, with everybody after the same one"))
local training=G.training_doors(panel)if#training>0 then
table.insert(rows,panel.with_help(#training>1
and panel.pop_row(OF.lang.t("Practice and TAS..."),training)or training[1],"save states, and your own inputs replayed"))end
if type(panel.pop_gather)=="function"then
rows=panel.pop_gather(rows,{panel.text_is(OF.lang.t("Race a level - first star wins...")),panel.text_is(OF.lang.t("Race Bowser - whoever takes the key wins...")),panel.text_is(OF.lang.t("Race one named star...")),},OF.lang.t("Race..."),OF.lang.t("a level's first star, Bowser's key, or one named star"))end
return rows
end
function G.training_doors(panel)
local rows={}if OF.util.asks(OF.together,"build_practice")then
table.insert(rows,panel.with_help(panel.gated_row("teleport_self",
OF.lang.t("Practice room - drill a trick..."),255,255,255,
function()panel.go("practice")end),"save where you are standing, and repeat the bit you keep losing"))end
if OF.util.asks(OF.practice,"door")then table.insert(rows,OF.practice.door(panel))end
if OF.util.asks(OF.tas,"build_page")then
table.insert(rows,panel.with_help(panel.row(
OF.lang.t("TAS tools - record and replay inputs..."),255,255,255,
function()panel.go("tas")end),"your own inputs, frame by frame - for practice, never for a race"))end
return rows
end
function G.on_star_page(iP)for _,course in ipairs(OF.COURSES or{})do
if course.num==iP then return true end
end
return false
end
function G.build_star_page(panel)
local rows={}if panel.starCourse==nil then
table.insert(rows,panel.label_row(OF.lang.t("Which course?")))for _,course in ipairs(OF.COURSES)do
local pm=course.num
table.insert(rows,panel.with_help(panel.row(course.name.."...",255,255,255,
function()panel.starCourse=pm end),"opens the seven stars of this course, with your best time on each"))end
table.insert(rows,panel.back_row("speedrun"))return rows
end
local bL=panel.starCourse
table.insert(rows,panel.label_row(
OF.lang.fill("@ - pick a star:",OF.util.course_name(bL))))for gK=1,7 do
local name=G.star_name(bL,gK)if name==nil or name==""then name=OF.lang.fill("Star @",gK)end
local best=G.personal_best(get_level_num_from_course_num(bL),gK)name=G.star_title(name)or name
local why="starts the race on this star - the clock runs until ".."somebody has it"if gK==7 then
why="a hundred coins, and a copy of the course each - nobody ".."can take a coin you need"end
table.insert(rows,panel.with_help(panel.with_right(G.lock_door("r.star",panel.gated_row("run_start",gK..". "..name,255,255,255,function()
OF.util.report(G.start_star(bL,gK,0))panel.close()end)),best~=nil and G.format_time(best)or""),why))end
table.insert(rows,panel.with_help(panel.row(OF.lang.t("< Other course"),180,180,180,function()panel.starCourse=nil
end),"back to the fifteen courses without leaving the page"))table.insert(rows,panel.back_row("speedrun"))return rows
end
