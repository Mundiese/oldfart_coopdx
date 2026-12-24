OF=OF or{}
OF.swap=OF.swap or{}
local G=OF.swap
G.PACKET_ASK="swpask"G.PACKET_HERE="swphere"G.PACKET_GO="swpgo"G.WAIT_FRAMES=5*30
local J=nil
local plan={}
local aA=20
local N=0
local frames=0
local ax=0
local aH={notready="@ is not in the game yet.",loading="@ is still loading their level.",cutscene="@ is in a cutscene.",nofloor="@ is not standing anywhere - a swap would freeze the other one.",}
function G.here()
local m=gMarioStates[0]
local np=gNetworkPlayers[0]if m==nil or np==nil or m.pos==nil then return nil,"notready"end
if not np.currAreaSyncValid then return nil,"loading"end
if m.floor==nil then return nil,"nofloor"end
if m.action~=nil and(m.action&ACT_GROUP_MASK)==ACT_GROUP_CUTSCENE then
return nil,"cutscene"end
return{level=np.currLevelNum,area=np.currAreaIndex,act=np.currActNum,x=m.pos.x,y=m.pos.y,z=m.pos.z,angle=m.faceAngle.y,}end
function G.cannot(P)
local a2=gNetworkPlayers[P]if a2==nil or not a2.connected then return"That player has left."end
local name=OF.util.name_safe(a2.name)if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(P)then
return OF.lang.fill("@ is serving a sentence.",name)end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(P)then
return OF.lang.fill("@ is watching somebody.",name)end
if OF.util.asks(OF.idle,"is_idle")and OF.idle.is_idle(P)then
return OF.lang.fill("@ is away.",name)end
if OF.groups.plays(P)then
return OF.lang.fill("@ is in a round.",name)end
return nil
end
local function T(aC)
local ba=OF.util.local_from_global(aC)if ba==nil then return""end
local bb=gNetworkPlayers[ba]if bb==nil then return""end
return OF.util.name_closed(bb.name)end
local function U(sentence)if J==nil then return end
local a,b=J.order[1],J.order[2]J=nil
local aK=sentence
if aK==nil or aK==""then
aK="The swap was called off - nobody moved."end
OF.notify.show("@","warn",5,aK)for _,aD in ipairs({a,b})do
OF.notify.send_to(aD,"The swap was called off - you did not move","warn",5)end
end
local function aI(aE,point)if not OF.util.is_host()then return false end
local li=OF.util.local_from_global(aE)if li==nil then return false end
if li==0 then
OF.net.teleport_to_position(point)return true
end
return OF.util.send_to_player(li,{ofp=G.PACKET_GO,lvl=point.level,area=point.area,act=point.act,x=point.x,y=point.y,z=point.z,angle=point.angle,})end
local function finish()
local a,b=J.order[1],J.order[2]
local pa,pb=J.who[a].point,J.who[b].point
if pa==nil or pb==nil then return end
if OF.util.local_from_global(a)==nil or OF.util.local_from_global(b)==nil then
U(OF.lang.t("One of them left before it could finish."))return
end
local ad,ae=T(a),T(b)
local aS=J.timer==true
local aT=J.cause=="chaos"J=nil
aI(a,pb)aI(b,pa)
local mine=network_global_index_from_local(0)if aS then
OF.notify.show("The swap timer traded @ and @.","good",5,ad,ae)
OF.notify.send_to(a,"The swap timer swapped you with @","good",5,ae)
OF.notify.send_to(b,"The swap timer swapped you with @","good",5,ad)elseif aT then
OF.notify.show("Chaos traded @ and @.","good",5,ad,ae)
OF.notify.send_to(a,"Chaos swapped you with @","good",5,ae)
OF.notify.send_to(b,"Chaos swapped you with @","good",5,ad)else
if a~=mine and b~=mine then
OF.notify.show("Swapped @ and @.","good",4,ad,ae)end
OF.notify.send_to(a,"You swapped places with @","good",5,ae)
OF.notify.send_to(b,"You swapped places with @","good",5,ad)end
if OF.util.asks(OF.chatlog,"add_system")then
OF.chatlog.add_system(OF.lang.fill("swapped @ and @",ad,ae))end
end
local al=0x8000
local function aL(aM,point)if point==nil then return false end
local a3=gNetworkPlayers[aM]if a3==nil then return false end
if point.level~=a3.currLevelNum then return false end
if point.area~=a3.currAreaIndex then return false end
local function ag(v)return type(v)=="number"and OF.finite(v)end
local x,y,z=point.x,point.y,point.z
if not(ag(x)and ag(y)and ag(z))then return false end
if point.angle~=nil and not ag(point.angle)then return false end
if point.act~=nil and not ag(point.act)then return false end
local floor=-11000
if OF.is_object(gLevelValues)then
floor=tonumber(gLevelValues.floorLowerLimit)or floor
end
if y<floor then return false end
if math.abs(x)>al or math.abs(z)>al then return false end
return true
end
local function aB(X,point,why)if J==nil then return end
local entry=J.who[X]if entry==nil or entry.point~=nil then return end
if point==nil then
local template=aH[tostring(why)]or"@ cannot be moved right now."U(OF.lang.fill(template,T(X)))return
end
if not aL(entry.localIndex,point)then
U(OF.lang.fill("@ answered with a place they are not in.",T(X)))return
end
entry.point=point
finish()end
local function run(ay,a4,a5,a_)
local a=tonumber(a4)
local b=tonumber(a5)if not OF.util.is_host()then return false,"Only the host."end
if a==nil or b==nil then return false,"Nobody to swap."end
if a==b then return false,"That is the same player twice."end
if J~=nil then return false,"A swap is already going on."end
local la=OF.util.local_from_global(a)
local lb=OF.util.local_from_global(b)if la==nil or lb==nil then return false,"That player has left."end
for _,bd in ipairs({la,lb})do
local may,aW=OF.util.may_touch(ay,bd)if not may then return false,aW end
end
local why=G.cannot(la)or G.cannot(lb)if why~=nil then return false,why end
local mine,az=nil,nil
if la==0 then mine=a elseif lb==0 then mine=b end
if mine~=nil then
local point,no=G.here()if point==nil then
return false,OF.lang.fill(aH[tostring(no)]or"@ cannot be moved right now.",T(mine))end
az=point
end
local id=ax+1
for _,entry in ipairs({{a,la},{b,lb}})do
if entry[2]~=0 then
local a6,aX=OF.util.send_to_player(entry[2],{ofp=G.PACKET_ASK,id=id})if not a6 then
return false,aX or"That player has left."end
end
end
ax=id
J={id=id,at=frames,order={a,b},who={[a]={localIndex=la},[b]={localIndex=lb}},}if mine~=nil then J.who[mine].point=az end
if a_=="chaos"and ay==0 then J.cause="chaos"end
return true,"Asked them both where they are."end
function G.waiting()return J~=nil
end
function G.begin(aU,aV,a0)if not OF.util.asks(OF.net,"host_does")then
return false,"The lobby's network part is not loaded."end
return OF.net.host_does("swap",aU,aV,a0)end
local function am(aN)
local out={}for _,entry in ipairs(OF.util.connected_players())do
local a7=entry.localIndex
if G.cannot(a7)==nil and OF.util.may_touch(aN,a7)then
local ai=network_global_index_from_local(a7)if ai~=nil then table.insert(out,ai)end
end
end
return out
end
local function aF(aO)if not OF.util.is_host()then return false,"Only the host."end
if J~=nil or#plan>0 then
return false,"A swap is already going on."end
local who=am(aO)if#who<2 then
return false,"There are not two people who can be moved."end
for i=#who,2,-1 do
local j=OF.rng.int("swap",i)who[i],who[j]=who[j],who[i]end
plan={}for i=1,#who-1,2 do
table.insert(plan,{who[i],who[i+1]})end
N=0
local left=#who%2
if left==1 then
return true,OF.lang.fill("Shuffling @ pair(s) - one person stays put.",#plan)end
return true,OF.lang.fill("Shuffling @ pair(s).",#plan)end
function G.pairs_left()if OF.util.is_host()then return#plan end
return math.floor(tonumber(gGlobalSyncTable.ofSwapLeft)or 0)end
function G.plan_pairs()
local out={}for _,pair in ipairs(plan)do
table.insert(out,{pair[1],pair[2]})end
return out
end
local function ak()if not OF.util.is_host()then return false,"Only the host."end
local left=#plan
plan={}N=0
if left==0 then return false,"No shuffle is going on."end
return true,OF.lang.fill("Stopped - @ pair(s) will not trade.",left)end
function G.stop_shuffle()if not OF.util.asks(OF.net,"host_does")then
return false,"The lobby's network part is not loaded."end
return OF.net.host_does("swapstop")end
function G.shuffle()if not OF.util.asks(OF.net,"host_does")then
return false,"The lobby's network part is not loaded."end
return OF.net.host_does("swapall")end
G.EVERY_STOPS={{name="never"},{name="every half minute",seconds=30},{name="every 90 seconds",seconds=90},{name="every three minutes",seconds=180},{name="every five minutes",seconds=300},}G.EVERY_PLAIN=1
local ab=G.EVERY_PLAIN
local O=nil
function G.every_stop()
local aY=ab
if not OF.util.is_host()then aY=gGlobalSyncTable.ofSwapEvery end
local at=math.floor(tonumber(aY)or G.EVERY_PLAIN)if at<1 or at>#G.EVERY_STOPS then at=G.EVERY_PLAIN end
return G.EVERY_STOPS[at],at
end
local function aP(a1,want)if not OF.util.is_host()then return false,"Only the host."end
local at=math.floor(tonumber(want)or G.EVERY_PLAIN)if at<1 then at=#G.EVERY_STOPS end
if at>#G.EVERY_STOPS then at=1 end
ab=at
O=clock_elapsed()
local aR=G.EVERY_STOPS[at]if aR==nil or aR.seconds==nil then
return true,"The swap timer is off."end
return true,OF.lang.fill("Two random players now swap places @.",OF.lang.t(aR.name))end
function G.stop_timer()if not OF.util.is_host()then return false end
local was=G.every_stop().seconds~=nil
ab=G.EVERY_PLAIN
O=nil
return was
end
function G.set_every(at)if not OF.util.asks(OF.net,"host_does")then
return false,"The lobby's network part is not loaded."end
return OF.net.host_does("swapevery",at)end
function G.next_every()
local _,at=G.every_stop()return G.set_every(at+1)end
local function aw()
local a8=G.every_stop()if a8.seconds==nil then return false end
if not OF.util.is_host()then return false end
if not OF.groups.free_here()then
return false
end
return true
end
local function ao(id)if OF.util.is_host()then return end
local point,why=G.here()
local ap
if point==nil then
ap={ofp=G.PACKET_HERE,id=id,no=why}else
ap={ofp=G.PACKET_HERE,id=id,lvl=point.level,area=point.area,act=point.act,x=point.x,y=point.y,z=point.z,angle=point.angle,}end
if OF.util.asks(OF.pass,"post")then return OF.pass.post(ap)end
return OF.util.send_to_host(ap)end
local function ah(data)if data==nil or data.ofp==nil then return end
if data.ofp==G.PACKET_HERE then
if not OF.util.is_host()then return end
if J==nil then return end
local _,aa=OF.util.asked_by(data)if aa==nil then return end
if tonumber(data.id)~=J.id then return end
if data.no~=nil then
aB(aa,nil,data.no)return
end
aB(aa,{level=data.lvl,area=data.area,act=data.act,x=data.x,y=data.y,z=data.z,angle=data.angle,})return
end
if not OF.util.from_host_effect(data)then return end
if data.ofp==G.PACKET_ASK then
ao(tonumber(data.id))return
end
if data.ofp==G.PACKET_GO then
OF.net.teleport_to_position({level=data.lvl,area=data.area,act=data.act,x=data.x,y=data.y,z=data.z,angle=data.angle,})return
end
end
hook_event(HOOK_ON_PACKET_RECEIVE,ah)
local function aQ()if J~=nil then N=aA;return end
if#plan==0 then return end
if N>0 then N=N-1;return end
local pair=table.remove(plan,1)
local ok,why=run(0,pair[1],pair[2])if ok and J~=nil and pair.timer==true then J.timer=true end
if not ok then
OF.notify.show("@","warn",4,why or OF.lang.t("That pair could not trade."))end
N=aA
end
function G.publish_state()if not OF.util.is_host()then return end
local left=#plan
if gGlobalSyncTable.ofSwapLeft~=left then OF.util.publish("ofSwapLeft",left)end
if gGlobalSyncTable.ofSwapEvery~=ab then OF.util.publish("ofSwapEvery",ab)end
end
hook_event(HOOK_UPDATE,function()frames=frames+1
if OF.util.is_host()then
aQ()G.publish_state()if aw()then
local now=clock_elapsed()if O==nil then O=now end
local a9=G.every_stop()if now-O>=a9.seconds then
O=now
if J==nil and#plan==0 then
local who=am(0)if#who>=2 then
local i=OF.rng.int("swap",#who)
local j=OF.rng.int("swap",#who-1)if j>=i then j=j+1 end
plan={{who[i],who[j],timer=true}}N=0
end
end
end
else
O=nil
end
end
if J==nil then return end
for _,aG in ipairs(J.order)do
if OF.util.local_from_global(aG)==nil then
U(OF.lang.t("One of them left before it could finish."))return
end
end
if frames-J.at>G.WAIT_FRAMES then
local aJ={}for _,aj in ipairs(J.order)do
if J.who[aj].point==nil then
table.insert(aJ,T(aj))end
end
U(OF.lang.fill("@ never answered.",table.concat(aJ,", ")))end
end)
function G.build_rows(panel,R)
local rows={}if R==nil or panel==nil then return rows end
local other=panel.selection_only_other(R)if other==nil then return rows end
local mine=network_global_index_from_local(R)
local aq=OF.util.local_from_global(other)if aq==nil then return rows end
local here=gNetworkPlayers[R]
local there=gNetworkPlayers[aq]if here==nil or there==nil then return rows end
table.insert(rows,panel.with_help(panel.gated_confirm_row("teleport_other","swap"..tostring(mine).."_"..tostring(other),
OF.lang.fill("Swap @ with @",here.name,there.name),255,200,120,function()
local ok,why=G.begin(mine,other)
OF.net.report_move(ok,why,
OF.lang.t("Asked them both where they are."))end),
OF.lang.t("they exchange places, across levels as readily as across a room")))return rows
end
function G.build_room_rows(panel)
local rows={}if panel==nil then return rows end
local left=G.pairs_left()if left>0 then
table.insert(rows,panel.with_help(panel.gated_row("teleport_other",
OF.lang.fill("Stop shuffling (@ pair(s) left)",left),255,200,120,function()
OF.util.report(G.stop_shuffle())end),
OF.lang.t("the pair being asked finishes; nothing after it starts")))else
table.insert(rows,panel.with_help(panel.gated_confirm_row("teleport_other","swapall",
OF.lang.t("Shuffle everybody"),255,200,120,function()
OF.util.report(G.shuffle())end),
OF.lang.t("the lobby is dealt into pairs and every pair swaps places")))end
return rows
end
function G.build_timer_row(panel)if panel==nil then return nil end
local aZ=G.every_stop()
local built=panel.gated_row("teleport_other",
OF.lang.t("Two players swap places"),255,255,255,function()
OF.util.report(G.next_every())end)return panel.with_help(panel.level_right(built,aZ.seconds~=nil,OF.lang.t(aZ.name)),
OF.lang.t("on its own, and never inside a round or a run"))end
local av=false
function G.ready()if av then return end
if not OF.util.asks(OF.net,"register_action")then return end
av=true
OF.net.register_action("swap","teleport_other",run)
OF.net.register_action("swapall","teleport_other",aF)
OF.net.register_action("swapstop","teleport_other",ak)
OF.net.register_action("swapevery","teleport_other",aP)end
hook_event(HOOK_UPDATE,function()G.ready()end)
