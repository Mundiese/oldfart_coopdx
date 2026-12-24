OF=OF or{}
OF.gravdoors=OF.gravdoors or{}
local D=OF.gravdoors
local M=OF.gravaxes
local DOWN=M.DOWN
D.enabled=true
D.NEAR=350
local al=D.NEAR*D.NEAR
local N=1
local R,T=1,2
function D.open_frame(ap)return math.floor(ap*9/16)end
local function am(i)if OF.gravity~=nil then return OF.gravity.dir_of(i)end
return DOWN
end
local function J()
local list={}
local me=gNetworkPlayers[0]if me==nil then return list end
for i=0,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
local m=gMarioStates[i]if np~=nil and np.connected and m~=nil and m.pos~=nil
and(i==0 or(np.currLevelNum==me.currLevelNum
and np.currAreaIndex==me.currAreaIndex
and np.currActNum==me.currActNum))and am(i)~=DOWN then
list[#list+1]={m.pos.x,m.pos.y,m.pos.z}end
end
return list
end
D.turned_here=J
local function near(list,o)for k=1,#list do
local p=list[k]
local dx,dy,dz=p[1]-o.oPosX,p[2]-o.oPosY,p[3]-o.oPosZ
if dx*dx+dy*dy+dz*dz<al then return true end
end
return false
end
local function U(o)
local need=math.floor((o.oBehParams or 0)/0x1000000)%0x100
if need<=0 then return true end
local m=gMarioStates[0]return m~=nil and(m.numStars or 0)>=need
end
local function X(o)return((o.oInteractType or 0)&INTERACT_WARP_DOOR)~=0
end
local function ab(list)if id_bhvDoor==nil then return 0 end
local ah=0
local o=obj_get_first_with_behavior_id(id_bhvDoor)while o~=nil do
if not X(o)and U(o)and near(list,o)then
local ao=o.header~=nil and o.header.gfx or nil
local ai=ao~=nil and ao.animInfo or nil
local aj=ai~=nil and ai.curAnim or nil
if aj~=nil and(aj.loopEnd or 0)>2 then
o.oAction=N
ai.animFrame=D.open_frame(aj.loopEnd-2)ah=ah+1
end
end
o=obj_get_next_with_same_behavior_id(o)end
return ah
end
local function ad(O,i)
local a,best,ae=O[i],nil,nil
for j=1,#O do
if j~=i then
local dx,dy,dz=O[j].oPosX-a.oPosX,O[j].oPosY-a.oPosY,O[j].oPosZ-a.oPosZ
local d=dx*dx+dy*dy+dz*dz
if ae==nil or d<ae then best,ae=j,d end
end
end
return best
end
local function P(list)if id_bhvStarDoor==nil then return 0 end
local G,want={},{}
local o=obj_get_first_with_behavior_id(id_bhvStarDoor)while o~=nil do
G[#G+1]=o
want[#G]=U(o)and near(list,o)o=obj_get_next_with_same_behavior_id(o)end
local aa={}for i=1,#G do aa[i]=ad(G,i)end
for _=1,#G do
local ag=false
for i=1,#G do
local j=aa[i]if not want[i]and j~=nil and want[j]then want[i]=true;ag=true end
end
if not ag then break end
end
local ak=0
for i=1,#G do
if want[i]then
local d=G[i]if(d.oAction or 0)==0 then
d.oAction=R
elseif d.oAction==T then
d.oTimer=0
end
ak=ak+1
end
end
return ak
end
function D.update()
local g=OF.gravity
if g==nil or not g.live then return end
if not D.enabled or obj_get_first_with_behavior_id==nil then return end
local list=J()D.lastHeld=0
if#list==0 then return end
D.lastHeld=ab(list)+P(list)end
hook_event(HOOK_UPDATE,D.update)
function D.ready()return type(D.update)=="function"end
