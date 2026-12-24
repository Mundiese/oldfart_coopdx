OF=OF or{}
OF.standings=OF.standings or{}
local G=OF.standings
G.KEY="ofStandings"
local ae="\31"
local P=2
local ag=1295
local al="-"
local am=12
local aC=6
G.CURVES={{key="steep",id="s",name="steep",points={10,6,4,3,2,1},tail=0},{key="measured",id="m",name="measured",points={8,6,5,4,3,2},tail=1},{key="flat",id="f",name="flat",points={4,3,2},tail=1},}G.BY_KEY={}G.BY_ID={}for _,ak in ipairs(G.CURVES)do
G.BY_KEY[ak.key]=ak
G.BY_ID[ak.id]=ak
end
G.DEFAULT_CURVE="measured"G.FINALES={{key="off",id="o",name="off",times=1},{key="double",id="d",name="double",times=2},{key="treble",id="t",name="treble",times=3},}G.BY_FINALE={}G.BY_FINALE_ID={}for _,step in ipairs(G.FINALES)do
G.BY_FINALE[step.key]=step
G.BY_FINALE_ID[step.id]=step
end
G.DEFAULT_FINALE="double"
local O=true
local T=G.DEFAULT_CURVE
local R=G.DEFAULT_FINALE
local N=false
local record={}
local order={}
local function ah(name)name=string.gsub(tostring(name or""),ae,"")return OF.util.display_name(name,am)end
local function aa(value)value=math.floor(tonumber(value)or 0)if value<0 then return 0 end
if value>ag then return ag end
return value
end
local function ab(a,b)if a.points~=b.points then return a.points>b.points end
return a.name<b.name
end
local ai=120
local function ao()
local ax=nil
if OF.gamemodes~=nil then ax=tonumber(OF.gamemodes.SEAT_SECONDS)end
if ax==nil or ax<=0 then return ai end
return ax
end
local function ad()
local here={}
local now=clock_elapsed()for _,entry in ipairs(OF.util.connected_players())do
local id=OF.util.player_id(entry.localIndex)if id~=nil then
here[id]=true
local row=record[id]if row~=nil then row.seen=now end
end
end
local aK=ao()for id,row in pairs(record)do
local aL=row.seen
if here[id]==nil and aL~=nil and now-aL<aK then
here[id]=true
end
end
return here
end
function G.curve_of(key)return G.BY_KEY[key or""]or G.BY_KEY[G.DEFAULT_CURVE]end
function G.points_for(place,key)place=math.floor(tonumber(place)or 0)if place<1 then return 0 end
local aF=G.curve_of(key or G.curve_key())return aF.points[place]or aF.tail
end
local function aD()if not O then return al end
local step=G.BY_FINALE[R]or G.BY_FINALE[G.DEFAULT_FINALE]
local id=step.id
if N and step.times>1 then id=string.upper(id)end
return G.curve_of(T).id..id
end
local function ay()if not O then return al end
local list={}
local here=ad()for _,id in ipairs(order)do
local row=record[id]if row~=nil and here[id]then
list[#list+1]={name=ah(row.called),points=row.points}end
end
table.sort(list,ab)
local aM=OF.util.pack_to_fit(list,function(entry,width)return OF.util.short_name(entry.name,width)..OF.rules.to36(entry.points,P)end,am,aC,ae)
local aN=aD()if aM==""then return aN end
return aN..ae..aM
end
local function ap()return gGlobalSyncTable[G.KEY]or""end
function G.is_on()if OF.util.is_host()then return O==true end
return string.sub(ap(),1,1)~=al
end
function G.curve_key()if OF.util.is_host()then return T end
local aR=string.sub(ap(),1,1)
local aG=G.BY_ID[aR]return aG~=nil and aG.key or G.DEFAULT_CURVE
end
function G.curve_name(key)return G.curve_of(key or G.curve_key()).name
end
function G.finale_of(key)return G.BY_FINALE[key or""]or G.BY_FINALE[G.DEFAULT_FINALE]end
function G.finale_key()if OF.util.is_host()then return R end
local step=G.BY_FINALE_ID[string.lower(string.sub(ap(),2,2))]return step~=nil and step.key or G.DEFAULT_FINALE
end
function G.finale_name(key)return G.finale_of(key or G.finale_key()).name
end
function G.finale_times(key)return G.finale_of(key or G.finale_key()).times
end
function G.finale_coming()if not G.is_on()then return false end
if G.finale_times()<=1 then return false end
if OF.util.is_host()then return N==true end
local aq=string.sub(ap(),2,2)return aq~=""and aq==string.upper(aq)and aq~=string.lower(aq)end
function G.board()
local list={}if OF.util.is_host()then
if not O then return list end
local here=ad()for _,id in ipairs(order)do
local row=record[id]if row~=nil and here[id]then
list[#list+1]={name=ah(row.called),points=row.points,rounds=row.rounds}end
end
table.sort(list,ab)return list
end
local aB=ap()if aB==""then return list end
local first=true
for piece in string.gmatch(aB..ae,"([^"..ae.."]*)"..ae)do
if first then
first=false
elseif#piece>P then
local name=OF.util.name_safe(string.sub(piece,1,#piece-P))
local points=OF.rules.from36(string.sub(piece,-P))if points~=nil then
list[#list+1]={name=name,points=points}end
end
end
table.sort(list,ab)return list
end
function G.leader()
local list=G.board()if#list==0 then return nil end
if#list>1 and list[2].points==list[1].points then return nil end
return list[1]end
function G.total()
local aO=0
for _,row in ipairs(G.board())do aO=aO+(row.points or 0)end
return aO
end
function G.count()return#G.board()end
local function U()if not OF.util.is_host()then return false end
OF.util.publish(G.KEY,ay())return true
end
function G.give(X,name,points)if not OF.util.is_host()then return 0 end
if type(X)~="string"or X==""then return 0 end
local row=record[X]if row==nil then
row={called=name or X,points=0,rounds=0}record[X]=row
order[#order+1]=X
end
if name~=nil and name~=""then row.called=name end
row.points=aa(row.points+(tonumber(points)or 0))row.rounds=row.rounds+1
row.seen=clock_elapsed()return row.points
end
function G.record()if not OF.util.is_host()then return 0 end
if OF.util.asks(OF.gamemodes,"is_waiting")and OF.gamemodes.is_waiting()then return 0 end
if OF.util.asks(OF.tournament,"record")then OF.tournament.record()end
if not O then return 0 end
if not OF.util.asks(OF.gamemodes,"finishing_order")then return 0 end
local az=OF.gamemodes.finishing_order()if#az==0 then return 0 end
local aH=1
if OF.util.asks(OF.rounds,"in_finale")and OF.rounds.in_finale()then
aH=G.finale_times()end
local places=OF.util.asks(OF.gamemodes,"board_places")and OF.gamemodes.board_places(az)or{}
local aA=0
for index,entry in ipairs(az)do
local av=OF.util.player_id(entry.localIndex)if av~=nil then
G.give(av,entry.name,G.points_for(places[index]or index)*aH)aA=aA+1
end
end
if aA>0 then U()end
return aA
end
function G.set_on(want)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then return false,"Only the host can do that."end
want=want==true
if want==O then return false end
O=want
U()return true
end
function G.set_curve(key)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then return false,"Only the host can do that."end
if G.BY_KEY[key]==nil then return false,"No such points curve."end
if key==T then return false end
T=key
U()return true
end
function G.cycle_curve()
local at=1
local now=G.curve_key()for index,aQ in ipairs(G.CURVES)do
if aQ.key==now then at=index break end
end
return G.set_curve(G.CURVES[at%#G.CURVES+1].key)end
function G.set_finale(key)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then return false,"Only the host can do that."end
if G.BY_FINALE[key]==nil then return false,"No such finale."end
if key==R then return false end
R=key
U()return true
end
function G.cycle_finale()
local at=1
local now=G.finale_key()for index,step in ipairs(G.FINALES)do
if step.key==now then at=index break end
end
return G.set_finale(G.FINALES[at%#G.FINALES+1].key)end
function G.arm_finale(want)if not OF.util.is_host()then return false end
want=want==true
if want==N then return false end
N=want
U()return true
end
function G.clear()if not OF.util.is_host()then return false end
local had=#order>0
record,order={},{}U()return had
end
function G.clear_here()if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then return false,"Only the host can do that."end
if not G.clear()then return false,"The standings are empty."end
return true
end
function G.snapshot()if not OF.util.is_host()then return nil end
local aE={keeping=O,curve=T,finale=R,order={},rows={}}for index,id in ipairs(order)do
aE.order[index]=id
local row=record[id]aE.rows[id]={called=row.called,points=row.points,rounds=row.rounds}end
return aE
end
function G.restore(value)if not OF.util.is_host()then return false end
if type(value)~="table"then return false end
local had=#order>0
record,order={},{}for index,id in ipairs(value.order or{})do
local row=(value.rows or{})[id]if row~=nil then
order[index]=id
record[id]={called=row.called,points=aa(row.points),rounds=math.floor(tonumber(row.rounds)or 0)}end
end
local want=value.keeping
if want~=nil then O=want==true end
if value.curve~=nil and G.BY_KEY[value.curve]~=nil then
T=value.curve
end
if value.finale~=nil and G.BY_FINALE[value.finale]~=nil then
R=value.finale
end
N=false
U()return had or#order>0
end
local aI=0.03
local aJ=0.24
local function aw()if gGlobalSyncTable.ofQueueOn~=true then return false end
return OF.gamemodes.state()==OF.gamemodes.OFF
end
local J={}
local aj={}
function G.results_board()if not OF.util.asks(OF.gamemodes,"state")then return nil end
if OF.gamemodes.state()~=OF.gamemodes.RESULTS and not aw()then
return nil
end
if OF.gamemodes.state()==OF.gamemodes.RESULTS then return nil end
if not G.is_on()then return nil end
if OF.gamemodes.state()==OF.gamemodes.RESULTS then
if OF.groups.outside_round()then
return nil
end
elseif OF.util.asks(OF.speedrun,"is_excluded")and OF.speedrun.is_excluded(0)then
return nil
end
if OF.util.asks(OF.tournament,"showing_board")and OF.tournament.showing_board()then
return nil
end
if OF.util.menu_has_screen()then return nil end
local list=G.board()if#list<2 then return nil end
for index,entry in ipairs(list)do
local row=J[index]if row==nil then
row={}J[index]=row
end
row.name=entry.name
row.right=tostring(entry.points)end
for index=#J,#list+1,-1 do J[index]=nil end
return OF.lang.t("Standings"),J,djui_hud_get_screen_width()*aI,djui_hud_get_screen_height()*aJ
end
local function aP()
local title,rows,x,y=G.results_board()if title==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
OF.util.board(x,y,title,rows,aj)end
hook_event(HOOK_ON_HUD_RENDER,aP,{group="VOTE"})
function G.ready()return true
end
