OF=OF or{}
OF.trouble=OF.trouble or{}
local G=OF.trouble
G.PACKET_REFUSED="ofNo"G.STUCK_SECONDS=20
local aK=40
local aY=20
local O={}
local aE={}
local ag={}
local ai={}
local J={}
local T={}
local function aF(P)O[P]=nil
aE[P]=nil
ag[P]=nil
ai[P]=nil
J[P]=nil
T[P]=nil
if G.heardAt~=nil then G.heardAt[P]=nil end
end
local aG=(U_CBUTTONS or 0x0008)+(D_CBUTTONS or 0x0004)+(L_CBUTTONS or 0x0002)+(R_CBUTTONS or 0x0001)
local function aP(m)if m==nil then return false end
local c=m.controller
if c==nil then return false end
local a0=math.floor(tonumber(c.buttonDown)or 0)if(a0&~aG)~=0 then return true end
return(tonumber(c.stickMag)or 0)>aY
end
G.trying=aP
local function av(ae)if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(ae)then
return true
end
local m=gMarioStates[ae]if m~=nil and OF.tank~=nil and OF.tank.ACT~=nil and m.action==OF.tank.ACT then return true end
if OF.util.asks(OF.idle,"is_idle")and OF.idle.is_idle(ae)then
return true
end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(ae)then
return true
end
return false
end
function G.stuck_for(az)if not OF.util.is_host()then return nil end
if az==nil then return nil end
local seconds=O[az]if seconds==nil or seconds<=0 then return nil end
return seconds
end
function G.is_stuck(aL)
local seconds=G.stuck_for(aL)return seconds~=nil and seconds>=G.STUCK_SECONDS
end
local function aQ(R,seconds)
local a2=gNetworkPlayers[R]if a2==nil then return end
local name=OF.util.plain(a2.name)if name==""then return end
if not ag[R]then
ag[R]=true
if OF.util.asks(OF.actionlog,"auto")then
OF.actionlog.auto(OF.lang.fill("@ looks stuck",name))end
end
local a6=OF.groups
if a6~=nil and type(a6.of)=="function"and a6.of(R)~=a6.FREE then return end
if not ai[R]then
ai[R]=true
if G.would("stuck","@ would have been told about /unstuck",name)then
OF.notify.send_to(network_global_index_from_local(R),"Stuck? Type /unstuck and the level reloads around you","info",8)end
end
end
local function aH()if not OF.util.is_host()then return end
for i=1,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
local m=gMarioStates[i]if np==nil or not np.connected or m==nil
or not np.currPositionValid or av(i)then
aF(i)else
local was=aE[i]aE[i]={x=m.pos.x,y=m.pos.y,z=m.pos.z}
local moved=was==nil
or math.abs(m.pos.x-was.x)>aK
or math.abs(m.pos.y-was.y)>aK
or math.abs(m.pos.z-was.z)>aK
if moved or not aP(m)then
O[i]=0
ag[i]=nil
ai[i]=nil
else
O[i]=(O[i]or 0)+1
if O[i]>=G.STUCK_SECONDS then
aQ(i,O[i])end
end
end
end
end
G.UNREACHABLE_SECONDS=15
function G.unreachable_for(aA)if not OF.util.is_host()then return nil end
if aA==nil then return nil end
local seconds=J[aA]if seconds==nil or seconds<=0 then return nil end
return seconds
end
function G.out_of_reach(aM)
local seconds=G.unreachable_for(aM)return seconds~=nil and seconds>=G.UNREACHABLE_SECONDS
end
local function aI()if not OF.util.is_host()then return end
if not OF.util.asks(OF.pass,"unreachable")then return end
local out={}for _,aN in ipairs(OF.pass.unreachable())do out[aN]=true end
for i=1,MAX_PLAYERS-1 do
local a1=gNetworkPlayers[i]if a1==nil or not a1.connected or not out[i]then
J[i]=0
T[i]=nil
else
J[i]=(J[i]or 0)+1
if J[i]>=G.UNREACHABLE_SECONDS and not T[i]then
T[i]=true
local name=OF.util.name_safe(a1.name)if name~=""then
OF.notify.show("@ has not finished saying hello","warn",7,name)if OF.util.asks(OF.actionlog,"auto")then
OF.actionlog.auto(OF.lang.fill("@ is out of reach",name))end
end
end
end
end
end
G.STILL_ON_SECONDS=300
G.STANDING={{key="hold",on=function()if not OF.util.asks(OF.fresh,"held_by_host")then return false end
if not OF.fresh.held_by_host()then return false end
return true
end,said="The lobby is being held - nobody but you can do anything",toast="The lobby has been held @ now",where="Control, the row under Moderation",},{key="quiet",on=function()return OF.util.asks(OF.mute,"quiet_on")and OF.mute.quiet_on()end,said="Quiet mode is on - most of the lobby cannot talk",toast="Quiet mode has been on @ now",where="Control, Moderation, Muted players says which rank",},}
local N={}
local aa={}
function G.standing_for(key)if not OF.util.is_host()then return nil end
local aV=N[key]if aV==nil then return nil end
return aV
end
function G.left_on(key)
local seconds=G.standing_for(key)return seconds~=nil and seconds>=G.STILL_ON_SECONDS
end
local function aC()if not OF.util.is_host()then
N={}aa={}return
end
for _,entry in ipairs(G.STANDING)do
if entry.on()then
N[entry.key]=(N[entry.key]or 0)+1
if N[entry.key]>=G.STILL_ON_SECONDS
and not aa[entry.key]then
aa[entry.key]=true
OF.notify.show(entry.toast,"warn",7,
OF.lang.fill("@ minutes",math.floor(N[entry.key]/60)))end
else
N[entry.key]=nil
aa[entry.key]=nil
end
end
end
G.MOST_REFUSALS=40
local aw=30
local am=-9999
G.HEAR_GAP=aw//2
G.heardAt=G.heardAt or{}G.refusals=G.refusals or{}
local function X()return OF.util.optional("get_global_timer",0)or 0
end
function G.note(ap,name)if ap==nil or ap==""then return false end
name=OF.util.plain(tostring(name or"?"))for index,entry in ipairs(G.refusals)do
if entry.feature==ap and entry.name==name then
entry.count=entry.count+1
entry.at=X()table.remove(G.refusals,index)table.insert(G.refusals,1,entry)return true
end
end
table.insert(G.refusals,1,{feature=ap,name=name,count=1,at=X()})while#G.refusals>G.MOST_REFUSALS do
table.remove(G.refusals)end
return true
end
function G.refused(aq)if aq==nil or aq==""then return false end
local frame=X()if frame-am<aw then return false end
am=frame
local a3=gNetworkPlayers[0]
local name=a3~=nil and OF.util.plain(a3.name)or"somebody"if OF.util.is_host()then return G.note(aq,name)end
return OF.util.send_to_host({ofp=G.PACKET_REFUSED,f=tostring(aq)})end
G.OFF="off"G.OBSERVE="observe"G.ON="on"G.MODES={G.OFF,G.OBSERVE,G.ON}
local aj={[G.OFF]="Off",[G.OBSERVE]="Just tell me",[G.ON]="On",}
function G.mode_name(mode)return aj[mode]or aj[G.ON]end
function G.is_mode(mode)return mode~=nil and aj[mode]~=nil
end
function G.modes_of(key)
local aW=G.rules[key]if aW~=nil and type(aW.modes)=="table"and#aW.modes>0 then return aW.modes end
return G.MODES
end
local function offers(key,mode)for _,value in ipairs(G.modes_of(key))do
if value==mode then return true end
end
return false
end
G.rules=G.rules or{}
local ao=0
local ax={}
local U={}
local ak={}G.TELL_RATE=300
function G.automatic(ay)if ay==nil or type(ay)~="table"then return false end
if ay.key==nil or ay.key==""then return false end
if G.rules[ay.key]~=nil then return false end
ao=ao+1
ay.order=ao
if not G.is_mode(ay.default)then ay.default=G.ON end
G.rules[ay.key]=ay
return true
end
function G.mode(key)
local aR=G.rules[key]if aR==nil then return G.ON end
if aR.get~=nil then
local mode=aR.get()if G.is_mode(mode)then return mode end
return aR.default
end
return ax[key]or aR.default
end
function G.set_mode(key,mode)
local aZ=G.rules[key]if aZ==nil then return false end
if not G.is_mode(mode)then return false end
if not offers(key,mode)then return false end
local was=G.mode(key)
local ok=true
if aZ.set~=nil then
ok=aZ.set(mode)~=false
else
ax[key]=mode
end
if ok and mode~=was then
U[key]=nil
ak[key]=nil
end
return ok
end
G.CYCLE_ACTION="rulecycle"G.SEND_ACTION="rulesend"G.hostModes={}
local function aB(only)
local parts={}for _,a_ in ipairs(G.rule_list())do
if only==nil or only==a_.key then
parts[#parts+1]=a_.key.."="..G.mode(a_.key)end
end
return table.concat(parts,",")end
function G.take_modes(text)for key,mode in string.gmatch(tostring(text or""),"([%w_]+)=([%w_]+)")do
if G.rules[key]~=nil and G.is_mode(mode)then
G.hostModes[key]=mode
end
end
return true
end
function G.shown_mode(key)if not OF.util.is_host()and G.hostModes[key]~=nil then
return G.hostModes[key]end
return G.mode(key)end
hook_event(HOOK_ON_MODS_LOADED,function()if not OF.util.asks(OF.net,"register_cohost_action")then return end
OF.net.register_cohost_action(G.CYCLE_ACTION,"settings",function(_,key,want)key=tostring(key or"")if G.rules[key]==nil then return false,"No such rule."end
local target=G.is_mode(want)and want or G.next_mode(G.mode(key),key)
local ok=G.set_mode(key,target)if not ok then return false,"That rule would not move."end
return true,nil,aB(key)end,G.take_modes)
OF.net.register_cohost_action(G.SEND_ACTION,"settings",function()return true,nil,aB()end,G.take_modes)end)
function G.ask_cycle(key)return function()
local want=G.next_mode(G.shown_mode(key),key)return OF.util.report(OF.net.cohost_does(G.CYCLE_ACTION,key,want))end
end
function G.next_mode(mode,key)
local aD=key~=nil and G.modes_of(key)or G.MODES
for index,value in ipairs(aD)do
if value==mode then
return aD[(index%#aD)+1]end
end
return aD[1]end
function G.rule_list()
local list={}for _,a4 in pairs(G.rules)do table.insert(list,a4)end
table.sort(list,function(a,b)return a.order<b.order end)return list
end
function G.rules_changed()
local count=0
for key in pairs(G.rules)do
if G.mode(key)~=G.ON then count=count+1 end
end
return count
end
function G.observed(key)return U[key]or 0
end
function G.would(key,sentence,value,aS)
local mode=G.mode(key)if mode==G.ON then return true end
if mode==G.OFF then return false end
U[key]=(U[key]or 0)+1
if not OF.util.is_host()then return false end
local frame=X()if frame-(ak[key]or-9999)>=G.TELL_RATE then
ak[key]=frame
if sentence~=nil and sentence~=""then
OF.notify.show(sentence,"quiet",6,value,aS)if OF.util.asks(OF.actionlog,"auto")then
OF.actionlog.auto(OF.lang.fill(sentence,value,aS))end
end
end
return false
end
G.automatic({key="stuck",name="Offer a stuck player the way out",help="a player fighting the same wall for "..string.format("%.0f",G.STUCK_SECONDS).." seconds is sent one line saying to type /unstuck",default=G.ON,})
local ad="0123456789ABCDEFGHJKMNPQRSTVWXYZ"G.CASE_LENGTH=3
local al=1
for _=1,G.CASE_LENGTH do al=al*#ad end
G.MOST_CASES=40
G.cases=G.cases or{}
local ah=0
local function aT(n)
local base=#ad
local out=""for _=1,G.CASE_LENGTH do
local aX=n%base
out=string.sub(ad,aX+1,aX+1)..out
n=math.floor(n/base)end
return out
end
function G.open_case(kind,name,detail)if not OF.util.is_host()then return nil end
if kind==nil or kind==""then return nil end
ah=ah+1
local code=aT(ah%al)table.insert(G.cases,1,{code=code,kind=OF.util.plain(tostring(kind)),name=OF.util.plain(tostring(name or"?")),detail=detail~=nil and OF.util.plain(tostring(detail))or nil,at=X(),})while#G.cases>G.MOST_CASES do
table.remove(G.cases)end
return code
end
local aU={I="1",L="1",O="0"}
function G.case(code)if code==nil then return nil end
code=string.upper(tostring(code))code=string.gsub(code,"[^0-9A-Z]","")for from,to in pairs(aU)do
code=string.gsub(code,from,to)end
if#code~=G.CASE_LENGTH then return nil end
for _,entry in ipairs(G.cases)do
if entry.code==code then return entry end
end
return nil
end
function G.case_suffix(code)if code==nil or code==""then return""end
return" "..OF.lang.fill("(case @)",tostring(code))end
function G.case_count()return#G.cases
end
function G.why_not(ab)if ab==nil then return nil end
if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(ab)then
return"jailed"end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(ab)then
return"watching"end
if OF.util.asks(OF.speedrun,"is_excluded")and OF.speedrun.is_excluded(ab)then
return"sitting out"end
if OF.util.asks(OF.idle,"left_out")and OF.idle.left_out(ab)then
return"away from the keyboard"end
return nil
end
function G.sidelined()
local list={}for _,entry in ipairs(OF.util.connected_players())do
local why=G.why_not(entry.localIndex)if why~=nil then
table.insert(list,{localIndex=entry.localIndex,name=OF.util.plain(entry.np.name),why=why,muted=OF.util.asks(OF.mute,"is_muted")and OF.mute.is_muted(entry.localIndex)or false,})end
end
return list
end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if data==nil or data.ofp~=G.PACKET_REFUSED then return end
if not OF.util.is_host()then return end
local li=OF.util.asked_by(data)if li==nil then return end
local a5=gNetworkPlayers[li]if a5==nil then return end
local aJ=tostring(data.f or"")if OF.perms.DEFAULTS==nil or OF.perms.DEFAULTS[aJ]==nil then return end
local frame=X()
local aO=G.heardAt[li]if aO~=nil and frame>=aO and frame-aO<G.HEAR_GAP then return end
G.heardAt[li]=frame
G.note(aJ,OF.util.plain(a5.name))end)hook_event(HOOK_UPDATE,function()aH()aI()aC()end,{every=30})hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)if m==nil then return end
aF(m.playerIndex)end)hook_event(HOOK_ON_PLAYER_CONNECTED,function(m)if m==nil then return end
aF(m.playerIndex)end)
