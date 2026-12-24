OF=OF or{}
OF.oneall=OF.oneall or{}
local J=OF.oneall
J.ROLE_OPTION={key="role",name="Special role",help="who takes the round's special role",choices={{key="rotate",name="rotates",help="everybody in turn - whoever has had it least"},{key="loser",name="the round's loser",help="whoever went out first last round (or scored least)"},},}J.lastLoser={}
function J.person_of_global(g)if type(g)~="number"then return nil end
local li=OF.util.local_from_global(g)if li==nil then return nil end
local aj=gNetworkPlayers[li]if aj==nil or not aj.connected then return nil end
return OF.gamemodes.deal_key({localIndex=li,np=aj})end
local function T()if OF.gamemodes==nil or OF.gamemodes.option_now==nil then return"rotate"end
return OF.gamemodes.option_now("role")or"rotate"end
function J.deal(players,count,ae)count=math.max(1,math.floor(count or 1))
local ad={}if T()=="loser"then
local want=J.lastLoser[ae or""]if want~=nil then ad[want]=OF.fair.LOSER_BONUS end
end
return OF.gamemodes.deal_it(players,count,false,{bonus=ad})end
function J.loser_of(R)R=R or{}
local N,P,G=nil,nil,nil
local low,O,ai=nil,nil,false
local ag=OF.gamemodes.WAITING
for i=0,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
local role=OF.gamemodes.role(i)if np~=nil and np.connected and role~=nil and role~=""and role~=ag
and not R[role]then
local row=gPlayerSyncTable[i]if role=="out"then
local at=tonumber(row~=nil and row.ofGmTime or nil)or math.huge
if at~=at then at=math.huge end
if P==nil or at<P then
N,P,G=np.globalIndex,at,nil
elseif at==P then
G=G or{N}G[#G+1]=np.globalIndex
end
end
local score=tonumber(OF.util.row_score_or_nil(row))or 0
if O==nil or score<O then
low,O,ai=np.globalIndex,score,false
elseif score==O then
ai=true
end
end
end
if G~=nil then
local seed=OF.util.asks(OF.rng,"round_seed")and OF.rng.round_seed()or 0
local pick=OF.util.asks(OF.rng,"hash")and OF.rng.hash("against-loser",seed)or 0
return G[(pick%#G)+1]end
if N~=nil then return N end
if low~=nil and not ai then return low end
return nil
end
function J.note_loser(U,ah)J.lastLoser[U or""]=J.person_of_global(J.loser_of(ah))return J.lastLoser[U or""]end
function J.forget()J.lastLoser={}J.roleGrace={}end
J.roleGrace={}
function J.banked_role(role)
local modes=OF.gamemodes
local key=gGlobalSyncTable.ofGmKey
local best=nil
for _,X in pairs(modes.heldSeats or{})do
if X.key==key and X.role==role
and(best==nil or(X.at or 0)<(best.at or 0))then
best=X
end
end
return best
end
function J.role_gone(role)
local modes=OF.gamemodes
if not modes.role_is_gone(role)then
J.roleGrace[role]=nil
return false
end
if not OF.util.is_host()then return true end
local aa=tonumber(modes.DROP_GRACE)or 0
if aa<=0 or modes.state()~=modes.ACTIVE then return true end
local ab=J.banked_role(role)if ab==nil then
J.roleGrace[role]=nil
return true
end
local now=clock_elapsed()
local wait=J.roleGrace[role]if wait==nil or wait.seat~=ab then
wait={seat=ab,at=now+aa}J.roleGrace[role]=wait
OF.gamemodes.tell_round("Waiting @s for @ to come back","warn",6,tostring(aa),ab.name)end
return now>=wait.at
end
