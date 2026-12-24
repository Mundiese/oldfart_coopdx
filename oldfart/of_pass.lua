OF=OF or{}
OF.pass=OF.pass or{}
local pass=OF.pass
pass.PACKET_ASK="ofpka"pass.PACKET="ofpk"pass.PACKET_OK="ofpko"pass.PACKET_DONE="ofpkd"pass.PACKET_SET="ofpks"pass.PACKET_POKE="ofpkp"
local ba=24
local aG="abcdefghijklmnopqrstuvwxyz0123456789"
local mine=nil
local ae=false
local az=nil
local R=0
local aR=10
local U={}
local ag={}
local ad={}
local ah={}
local tries={}
local aY={}
local aZ=10
local P=60
local X={}
local ao=P
local function a_()
local seconds=OF.util.optional("clock_elapsed_f64",nil)if type(seconds)~="number"then
seconds=(OF.util.optional("get_global_timer",0)or 0)/30
end
return math.floor((seconds%1)*1000000000)end
local function a2()
OF.util.seed_random()
local out={}for _=1,ba do
local at=(OF.util.random_int(1,#aG)+a_())%#aG+1
out[#out+1]=string.sub(aG,at,at)end
return table.concat(out)end
pass.mint=a2
function pass.mine()return mine
end
function pass.settled()return ae and mine~=nil
end
function pass.is_mine(value)if not pass.settled()then return false end
return value~=nil and value==mine
end
function pass.owner(value)if value==nil or value==""then return nil end
for aB,bh in pairs(U)do
if bh==value and ag[aB]then return aB end
end
return nil
end
function pass.of(ai)if ai==nil then return nil end
if not ad[ai]then return nil end
return U[ai]end
function pass.confirmed(aS)return ad[aS]==true
end
function pass.arriving(aj)if aj==nil then return false end
if ad[aj]then return false end
local aH=OF.util.local_from_global(aj)return aH~=nil and aH>0
end
function pass.caught_up(aT)return ah[aT]==true
end
function pass.unreachable()
local out={}if not OF.util.is_host()then return out end
for _,entry in ipairs(OF.util.connected_players())do
local aC=network_global_index_from_local(entry.localIndex)if aC~=0 and not ad[aC]then
table.insert(out,entry.localIndex)end
end
return out
end
local a3=16
local T={}
function pass.hold(ak,data)if ak==nil then return false end
local ap=T[ak]if ap==nil then
ap={}T[ak]=ap
end
if#ap>=a3 then
local kind=type(data)=="table"and data.ofp or nil
local at=1
if kind~=nil then
for i,bb in ipairs(ap)do
if type(bb)=="table"and bb.ofp==kind then at=i break end
end
end
table.remove(ap,at)end
if OF.stamp_owner~=nil then OF.stamp_owner(data)end
table.insert(ap,data)return true
end
function pass.held(aU)return#(T[aU]or{})end
function pass.held_list(aV)
local out={}for i,data in ipairs(T[aV]or{})do out[i]=data end
return out
end
local function aM(al)
local a7=T[al]T[al]=nil
if a7==nil then return 0 end
local aq=OF.util.local_from_global(al)if aq==nil or aq<=0 then return 0 end
local a4=0
local function aN()for _,data in ipairs(a7)do
if OF.util.send_to_player(aq,data)then a4=a4+1 end
end
end
if OF.unowned~=nil then OF.unowned(aN)else aN()end
return a4
end
local a9=8
local ab={}
local function aO()if OF.util.is_host()then return 0 end
if#ab==0 then return 0 end
local bg=ab
ab={}
local a5=0
local function aP()for _,data in ipairs(bg)do
if OF.util.send_to_host(data)then a5=a5+1 end
end
end
if OF.unowned~=nil then OF.unowned(aP)else aP()end
return a5
end
function pass.post(data)if OF.util.is_host()then return false,"You are the host."end
if type(data)~="table"then return false,"There is nothing to ask."end
local aK=OF.util.local_from_global(0)if aK==nil or aK<=0 then
return false,"There is no host to ask."end
if pass.settled()then
if OF.util.send_to_host(data)then return true,"Asked the host."end
return false,"There is no host to ask."end
if#ab>=a9 then table.remove(ab,1)end
if OF.stamp_owner~=nil then OF.stamp_owner(data)end
table.insert(ab,data)return true,"You are still arriving - it will reach the host."end
function pass.posted()return#ab
end
function pass.forget(G,a6)if G==nil then return end
U[G]=nil
ag[G]=nil
ad[G]=nil
tries[G]=nil
aY[G]=nil
if a6~=true then T[G]=nil end
ah[G]=nil
end
function pass.drop_mine()mine=nil
ae=false
R=0
ab={}end
function pass.stale()return R>=aR
end
function pass.forget_all()U={}ag={}ad={}tries={}aY={}T={}X={}ah={}az=nil
pass.drop_mine()end
local function a8(aa,a0)if not OF.util.is_host()then return false end
local av=OF.util.local_from_global(aa)if av==nil or av<=0 then return false end
if U[aa]==nil then U[aa]=a2()end
return OF.util.send_raw(av,{ofp=pass.PACKET,n=U[aa],c=a0,})end
pass.offer=a8
function pass.ask()if OF.util.is_host()then return false end
local ay=OF.util.local_from_global(0)if ay==nil or ay<=0 then return false end
if az==nil then az=a2()end
return OF.util.send_raw(ay,{ofp=pass.PACKET_ASK,c=az})end
local function bd(aW)if not OF.util.is_host()then return false end
local aw=OF.util.local_from_global(aW)if aw==nil or aw<=0 then return false end
return OF.util.send_raw(aw,{ofp=pass.PACKET_POKE})end
local frames=0
local function aX()frames=frames+1
if frames<P then return end
frames=0
X={}for _,entry in ipairs(OF.util.connected_players())do
local J=network_global_index_from_local(entry.localIndex)if J~=0 and not ad[J]then
bd(J)tries[J]=(tries[J]or 0)+1
if tries[J]==aZ and not aY[J]then
aY[J]=true
local np=gNetworkPlayers[entry.localIndex]
OF.notify.show(OF.lang.fill("@ is not answering the mod - nothing you press will reach them. They need to rejoin.",
OF.util.name_safe(np~=nil and np.name or"Somebody")),"bad",10)end
end
end
end
local function aL()if ao<P then ao=ao+1 end
frames=frames+1
if frames<P then return end
frames=0
if ae then return end
pass.ask()end
local function a1()if OF.util.is_host()then aX()else aL()end
end
local function aA(data)if data==nil then return end
if data.ofp==pass.PACKET_POKE then
if OF.util.is_host()then return end
if ao<P then return end
ao=0
pass.ask()return
end
if data.ofp==pass.PACKET then
if OF.util.is_host()then return end
if type(data.n)~="string"or data.n==""then return end
if az==nil or data.c~=az then
R=R+1
return
end
R=0
if ae and data.n==mine then
OF.util.send_raw(OF.util.local_from_global(0),{ofp=pass.PACKET_SET,pk=mine,})return
end
mine=data.n
ae=false
OF.util.send_raw(OF.util.local_from_global(0),{ofp=pass.PACKET_OK,pk=mine,})return
end
if data.ofp==pass.PACKET_ASK then
if not OF.util.is_host()then return end
if type(data.c)~="string"or data.c==""then return end
local N=tonumber(data.from)if N==nil or N==0 then return end
local aI=OF.util.local_from_global(N)if aI==nil or aI<=0 then return end
if ad[N]then
if X[N]then return end
X[N]=true
end
a8(N,data.c)return
end
if data.ofp==pass.PACKET_OK then
if not OF.util.is_host()then return end
if type(data.pk)~="string"then return end
for aD,bf in pairs(U)do
if bf==data.pk then
ag[aD]=true
local ax=OF.util.local_from_global(aD)if ax~=nil and ax>0 then
OF.util.send_raw(ax,{ofp=pass.PACKET_DONE,pk=bf})end
return
end
end
return
end
if data.ofp==pass.PACKET_DONE then
if OF.util.is_host()then return end
if mine==nil or data.pk~=mine then return end
ae=true
OF.util.send_raw(OF.util.local_from_global(0),{ofp=pass.PACKET_SET,pk=mine,})aO()return
end
if data.ofp==pass.PACKET_SET then
if not OF.util.is_host()then return end
if type(data.pk)~="string"then return end
for O,bi in pairs(U)do
if bi==data.pk then
ag[O]=true
ad[O]=true
tries[O]=0
aM(O)if not ah[O]then
ah[O]=true
if OF.util.asks(OF.net,"catch_up")then
OF.net.catch_up(O)end
end
return
end
end
return
end
end
local function aQ(m)if not OF.util.is_host()then return end
if m==nil then return end
local am=network_global_index_from_local(m.playerIndex)if am==nil or am==0 then return end
pass.forget(am,true)end
local function aJ(m)if m==nil then return end
local aE=network_global_index_from_local(m.playerIndex)if not OF.util.is_host()and aE==0 then
pass.drop_mine()return
end
pass.forget(aE)end
hook_event(HOOK_ON_PACKET_RECEIVE,aA)hook_event(HOOK_UPDATE,a1)hook_event(HOOK_ON_PLAYER_CONNECTED,aQ)hook_event(HOOK_ON_PLAYER_DISCONNECTED,aJ)hook_event(HOOK_ON_MODS_LOADED,function()if not OF.util.is_host()then
pass.ask()return
end
for _,entry in ipairs(OF.util.connected_players())do
local aF=network_global_index_from_local(entry.localIndex)if aF~=0 then bd(aF)end
end
end)
function pass.ready()return true
end
