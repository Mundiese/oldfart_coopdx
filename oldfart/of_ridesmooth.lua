OF=OF or{}
OF.ridesmooth=OF.ridesmooth or{}
local G=OF.ridesmooth
G.PACKET="vpose"G.filledAt=nil
local J=OF.bind("get_global_timer",0)
local function now()return J()end
function G.fill(ae)
local P=ae.SMOOTH_ACTS
for k in pairs(P)do P[k]=nil end
local function put(X,ab)if type(X)=="number"then P[X]=ab end end
local gs,sky,fr=OF.gunship,OF.sky,OF.forgerides
if gs~=nil then put(gs.ACT,"fly")end
if sky~=nil then put(sky.ACT_SKY_FREE,"fly")end
if fr~=nil then
put(fr.ACT_CARPET,"fly")put(fr.ACT_BIKE,"ground")put(fr.ACT_WC,"ground")put(fr.ACT_GRIND,"ground")put(fr.ACT_ZIP,"ground")end
local fm=OF.forgemount
if fm~=nil then put(fm.ACT_YOSHI,"ground")put(fm.ACT_BUS,"ground")end
if OF.tank~=nil then put(OF.tank.ACT,"ground")end
local U=OF.shellride
if U~=nil then put(U.RIDE_GROUND,"ground")put(U.RIDE_AIR,"ground")put(U.RIDE_HIT,"ground")end
local R=OF.ball
if R~=nil then put(R.RIDE_GROUND,"ground")put(R.RIDE_AIR,"ground")end
local O=OF.boardride
if O~=nil then
put(O.GROUND,"ground")put(O.AIR,"ground")put(O.GRIND,"ground")put(O.BAIL,"ground")end
local ss=OF.turbosoccer
if ss~=nil and not(type(ae.in_round)=="function"and ae.in_round(0))then put(ss.ACT_DRIVE,"ground")end
return P
end
local function live(i)
local T,me=gNetworkPlayers[i],gNetworkPlayers[0]return T~=nil and me~=nil and T.connected==true and T.currLevelNum==me.currLevelNum
and T.currAreaIndex==me.currAreaIndex and T.currActNum==me.currActNum
end
G.live=live
function G.frame()
local ad=OF.rides
if ad==nil or type(ad.smooth_frame)~="function"then return 0 end
local t=now()if G.filledAt==nil or t-G.filledAt>=30 or t<G.filledAt then
G.fill(ad)G.filledAt=t
end
return ad.smooth_frame(t,live)end
function G.send_mine()
local ag=OF.rides
local m=gMarioStates[0]if ag==nil or type(ag.smooth_mine)~="function"or m==nil then return false end
local aa=ag.smooth_mine(m)if aa==nil then return false end
local g=OF.util.optional("network_global_index_from_local",nil,0)if type(g)~="number"then return false end
return OF.util.send_area_unreliable({ofp=G.PACKET,g=g,d=aa})end
function G.hear(data)
local ah=OF.rides
if ah==nil or type(ah.smooth_hear)~="function"then return false end
local li=OF.util.optional("network_local_index_from_global",nil,data.g)if type(li)~="number"or li<=0 then return false end
return ah.smooth_hear(li,data.d,now())end
OF.packet_kind(G.PACKET,{fields={g="gi",d="str"}},G.hear)if HOOK_BEFORE_PLAY_MODE_UPDATE~=nil then
hook_event(HOOK_BEFORE_PLAY_MODE_UPDATE,function(N)if N~=nil and N~=(PLAY_MODE_NORMAL or 0)and N~=(PLAY_MODE_PAUSED or 2)then return end
G.frame()end,{group="any"})else
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m~=nil and m.playerIndex==0 then G.frame()end
end,{group="any"})end
hook_event(HOOK_UPDATE,function()G.send_mine()end,{group="any"})
function G.ready()return type(G.frame)=="function"and type(G.hear)=="function"end
