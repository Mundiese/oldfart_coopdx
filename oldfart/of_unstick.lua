local U=OF.bind("get_time_stop_flags",0)
local ao=OF.bind("is_game_paused",false)
local ad=OF.bind("clock_elapsed_f64")
OF=OF or{}
OF.unstick=OF.unstick or{}
local G=OF.unstick
local aK=15*30
local ag=12*30
local ah=6*30
local aq=3*60*30
local av=4
local ai=16
local aC=5*30
local P=0
local J=0
local N=0
local R=0
local X=false
local O=0
local aa=false
G.doorRefused=G.doorRefused or 0
G.doorLetThrough=G.doorLetThrough or 0
G.freed=G.freed or 0
local function az(m)if m==nil or m.action==nil then return nil end
return m.action&ACT_GROUP_MASK
end
function G.asked_still()if OF.util.asks(OF.camera,"holds_freeze")and OF.camera.holds_freeze()then return true end
if OF.util.asks(OF.together,"is_frozen")and OF.together.is_frozen()then return true end
return false
end
function G.what_is_wrong()if X then return"a door armed a warp that will not fire"end
if J>=ag then return"a cutscene that will not end"end
if N>=ah then return"the world is frozen"end
if R>=aq then return"the pause menu is stuck open"end
return nil
end
function G.door_faults()return G.doorRefused,G.doorLetThrough
end
function G.cooling_for()return P
end
G.REFUSED_IN_ROUND="Unstick is off during rounds and speedruns"G.COMMAND="/unstuck"
function G.refused_now()
local aW=OF.groups
if aW~=nil and type(aW.round_here)=="function"then return aW.round_here(true)==true end
if OF.util.asks(OF.gamemodes,"is_open")and OF.gamemodes.is_open()then return true end
if OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()then return true end
return false
end
function G.free()if G.refused_now()then
return false,G.REFUSED_IN_ROUND
end
if P>0 then
return false,"Give it a few seconds and try again."end
P=aK
G.freed=G.freed+1
if OF.util.asks(OF.machines,"leave")then OF.machines.leave("unstick")end
OF.util.optional("reset_dialog_render_state")
OF.util.optional("set_dialog_box_state",nil,0)
OF.util.optional("set_menu_mode",nil,-1)
OF.util.optional("disable_time_stop_including_mario")
OF.util.optional("disable_time_stop")
local aI=gMarioStates[0]~=nil and gMarioStates[0].area or nil
local camera=aI~=nil and aI.camera or nil
if camera~=nil then
camera.cutscene=0
OF.util.optional("play_cutscene",nil,camera)end
local aN=gMarioStates[0]if aN~=nil and az(aN)==ACT_GROUP_CUTSCENE then
OF.util.optional("set_mario_action",nil,aN,ACT_IDLE,0)end
local me=gNetworkPlayers[0]if me~=nil then
local level=me.currLevelNum
local area=me.currAreaIndex or 1
local aO=me.currActNum or 1
if OF.util.asks(OF.gamemodes,"hold_here")and OF.util.asks(OF.gamemodes,"holding")then
local aP=OF.gamemodes.holding()if aP~=nil then
local also={}for other in pairs(aP.also or{})do
table.insert(also,other)end
table.sort(also)if OF.util.asks(OF.gamemodes,"restate_hold")then
OF.gamemodes.restate_hold(level,area,aO,also)else
OF.gamemodes.hold_here(level,area,aO,also)end
end
end
local aB=OF.util.asks(OF.gamemodes,"may_leave_level")and OF.gamemodes.may_leave_level()==false
local back=(not aB)and OF.util.asks(OF.together,"checkpoint")and OF.together.checkpoint()or nil
if back~=nil and(back.level~=level or back.area~=area)then
back=nil
end
if OF.util.optional("warp_to_level",false,level,area,aO)then
aa=back~=nil
OF.notify.show(back~=nil
and"Unstuck - back where you were standing"or"Unstuck - reloading the level","good",4)return true
end
end
if OF.util.optional("warp_restart_level",false)then
OF.notify.show("Unstuck - restarting the level","good",4)return true
end
if OF.util.optional("warp_to_start_level",false)then
OF.notify.show("Unstuck - back to the castle","warn",4)return true
end
return false,"Nothing this mod can do will move you. Rejoin the lobby."end
hook_event(HOOK_UPDATE,function()if P>0 then P=P-1 end
local m=gMarioStates[0]if m==nil then
J,N,R=0,0,0
return
end
if az(m)==ACT_GROUP_CUTSCENE then
J=J+1
else
J=0
end
local aJ=U()if type(aJ)=="number"and aJ~=0 and not G.asked_still()then
N=N+1
else
N=0
end
if ao()==true then
R=R+1
else
R=0
end
end)hook_event(HOOK_ON_LEVEL_INIT,function()J,N,R=0,0,0
X=false
O=0
if aa then
aa=false
if OF.util.asks(OF.together,"to_checkpoint")then
OF.together.to_checkpoint()end
end
G.skip_next_frame()end)
local aw=ACT_PULLING_DOOR or 0x00001320
local ax=ACT_PUSHING_DOOR or 0x00001321
local function aA(aQ)
local params=aQ~=nil and aQ.oBehParams or nil
if type(params)~="number"then return nil end
return(math.floor(params)>>16)&0xFF
end
local function aD(m)if m==nil or m.action==nil then return nil end
if m.action~=aw and m.action~=ax then return nil end
if not OF.util.has_flag(m.actionArg or 0,av)then return nil end
if(m.actionTimer or 0)~=ai then return nil end
if m.usedObj==nil then return"armed"end
local id=aA(m.usedObj)if id==nil then return nil end
local aR=OF.util.optional("area_get_warp_node",false,id)if aR==false then return nil end
if aR~=nil then return nil end
return"death"end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 then return end
if O>0 then O=O-1 end
local fault=aD(m)if fault==nil then return end
if OF.util.asks(OF.groups,"round_here")and OF.groups.round_here()then
G.doorRefused=G.doorRefused+1
OF.util.optional("set_mario_action",nil,m,ACT_IDLE,0)if O<=0 then
O=aC
OF.notify.show("That door leads nowhere - the round kept you here","warn",5)end
return
end
G.doorLetThrough=G.doorLetThrough+1
if fault=="armed"then X=true end
end,OF.LOCAL_MARIO)
local aL=nil
hook_event(HOOK_UPDATE,function()
local aE=G.what_is_wrong()if aE==nil then
aL=nil
return
end
if aL==aE then return end
local aV=OF.groups
if aV~=nil and type(aV.mine)=="function"and aV.mine()~=aV.FREE then return end
aL=aE
OF.util.chat(OF.lang.fill("Stuck? Type @",G.COMMAND),"warn")end)
local ay=0.1
local aF=6
local T=nil
local ap=0
local aj=0
local ak=0
local ab=true
G.hitches=G.hitches or{}G.hitchCount=G.hitchCount or 0
G.lastHitchAt=G.lastHitchAt or nil
function G.stalled_within(now,seconds)if type(now)~="number"or now~=now then return nil end
if type(seconds)~="number"or seconds~=seconds or seconds<0 then return nil end
if G.lastHitchAt==nil then return nil end
local aG=now-G.lastHitchAt
if aG<0 or aG>seconds then return nil end
return aG
end
function G.note_frame(now,aH,writes,host,al)if type(now)~="number"then return false end
local aS=T~=nil and(now-T)or nil
local aT=writes-aj
local moved=aH-ap
al=tonumber(al)or 0
local copied=math.max(0,al-ak)T,aj,ap=now,writes,aH
ak=al
if ab then
ab=false
return false
end
if aS==nil or aS<ay then return false end
G.hitchCount=G.hitchCount+1
G.lastHitchAt=now
table.insert(G.hitches,{seconds=aS,host=host==true,crowd=aH,roster=moved,writes=aT,reads=copied})table.sort(G.hitches,function(x,y)return x.seconds>y.seconds end)while#G.hitches>aF do table.remove(G.hitches)end
return true
end
function G.skip_next_frame()ab=true
end
function G.hitch_lines()
local out={}for _,entry in ipairs(G.hitches)do
local text=string.format("%.2fs",entry.seconds)..(entry.host and"  host"or"  guest").."  "..tostring(entry.crowd).." here"if entry.roster~=0 then
text=text.."  roster "..(entry.roster>0 and"+"or"")..tostring(entry.roster)end
if entry.writes~=0 then
text=text.."  "..tostring(entry.writes).." file write(s)"end
if(entry.reads or 0)~=0 then
text=text.."  "..tostring(entry.reads).." file read(s)"end
table.insert(out,text)end
return out
end
hook_event(HOOK_UPDATE,function()
local now=ad()
local aU=#OF.util.connected_players()G.note_frame(now,aU,OF.util.storeWrites or 0,OF.util.is_host(),
OF.util.storage_copies~=nil and OF.util.storage_copies()or 0)end)
local function ae()if not OF.util.asks(OF.actionlog,"report")then return false end
return OF.actionlog.report(OF.lang.t("Travel")..": "..OF.lang.t("Get me unstuck"),false,OF.actionlog.KIND_MINE)end
hook_chat_command("unstuck","- get yourself out of a stuck level",function()ae()return OF.util.report(G.free())end)hook_chat_command("u","- get yourself out of a stuck level",function()ae()return OF.util.report(G.free())end)
function G.build_row(panel)
local label=OF.lang.t("Get me unstuck")
local aM=G.what_is_wrong()
local refused,am=G.door_faults()if aM~=nil then
label=OF.lang.fill("Get me unstuck (@)",OF.lang.t(aM))elseif refused+am>0 then
label=OF.lang.fill("Get me unstuck - @ bad doors this session",tostring(refused+am))end
return panel.row(label,255,200,120,function()if OF.util.report(G.free())then panel.close()end
end)end
function G.ready()return true
end
