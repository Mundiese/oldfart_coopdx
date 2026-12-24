local G={}G.LIMIT=96
G.PACKET_KEEP="keep"G.PACKET_ASK="keepask"G.PACKET_SAY="keepsay"
local ay=300
local kept={}
local ah=-9999
local T={}G.kinds=G.kinds or{}G.FIELDS_MAX=8
local aB={}
local ap={}
function G.carries(N,fields,ai,ad)if type(N)~="number"then return false end
if type(fields)~="table"then return false end
if#fields==0 or#fields>G.FIELDS_MAX then return false end
for _,name in ipairs(fields)do
if type(name)~="string"then return false end
end
T[N]=fields
if type(ai)=="function"then aB[N]=ai end
ap[N]=nil
if type(ad)=="number"and fields[ad]~=nil then ap[N]=ad end
return true
end
function G.fields_of(aF)return T[aF]end
local function ae()return OF.util.optional("get_global_timer",0)or 0
end
local function U()
local np=gNetworkPlayers[0]if np==nil then return nil,nil end
return np.currLevelNum,np.currAreaIndex
end
function G.count()return#kept
end
function G.records()
local out={}for index,one in ipairs(kept)do
out[index]={id=one.id,model=one.model,x=one.x,y=one.y,z=one.z,yaw=one.yaw,param=one.param,level=one.level,area=one.area,by=one.by}end
return out
end
function G.forget_all()for index=#kept,1,-1 do kept[index]=nil end
ah=-9999
return true
end
function G.forget_kind(aG)
local aO=0
for index=#kept,1,-1 do
if kept[index].id==aG then
table.remove(kept,index)aO=aO+1
end
end
return aO
end
G.FORGET_REACH=1000
function G.forget_one(aH,level,area,x,y,z,aT)if type(x)~="number"or type(y)~="number"or type(z)~="number"then return false end
local best,aJ=nil,nil
for index,ag in ipairs(kept)do
if ag.id==aH and ag.level==level and ag.area==area then
local ok=true
if aT~=nil then
for at,value in pairs(aT)do
if ag.vals==nil or ag.vals[at]~=value then ok=false end
end
end
local dx,dz=ag.x-x,ag.z-z
if ok and dx*dx+dz*dz<=G.FORGET_REACH*G.FORGET_REACH then
local dy=ag.y-y
local d=dx*dx+dy*dy+dz*dz
if aJ==nil or d<aJ then best,aJ=index,d end
end
end
end
if best==nil then return false end
table.remove(kept,best)return true
end
function G.held_one(aI,level,area,aU)for _,X in ipairs(kept)do
if X.id==aI and X.level==level and X.area==area then
local ok=true
if aU~=nil then
for at,value in pairs(aU)do
if X.vals==nil or X.vals[at]~=value then ok=false end
end
end
if ok then
local aY={}for i,v in pairs(X.vals or{})do aY[i]=v end
return{x=X.x,y=X.y,z=X.z,vals=aY}end
end
end
return nil
end
local function aC(one)for _,aq in ipairs(kept)do
if aq.id==one.id and aq.level==one.level
and aq.area==one.area
and math.abs(aq.x-one.x)<1
and math.abs(aq.y-one.y)<1
and math.abs(aq.z-one.z)<1 then
return true
end
end
return false
end
local function aD(one)if one.uniq==nil then return nil end
for index,aZ in ipairs(kept)do
if aZ.id==one.id and aZ.uniq==one.uniq then return index end
end
return nil
end
G.PER_SEAT=8
local function av(by)if by==nil then return nil,0 end
local first,count=nil,0
for index,a6 in ipairs(kept)do
if a6.by==by then
count=count+1
if first==nil then first=index end
end
end
return first,count
end
local function store(one)if type(one)~="table"then return false end
if type(one.id)~="number"or type(one.x)~="number"then return false end
if aC(one)then return false end
local az=aD(one)if az~=nil then table.remove(kept,az)end
local first,count=av(one.by)if first~=nil and count>=G.PER_SEAT then table.remove(kept,first)end
while#kept>=G.LIMIT do table.remove(kept,1)end
table.insert(kept,one)return true
end
G.store=store
function G.remember(P,al,aw)if al==nil then return false end
if type(P)~="number"then return false end
G.kinds[P]=true
aw=aw or{}
local aX,a_=U()
local level=aw.level or aX
local area=aw.area or a_
if level==nil then return false end
local model=tonumber(aw.model)if model==nil then
model=tonumber(OF.util.asks(OF.slots,"model_of")and OF.slots.model_of(al)or OF.util.optional("obj_get_model_id_extended",nil,al))if model==E_MODEL_ERROR_MODEL then return false end
end
local one={id=P,model=model,x=al.oPosX,y=al.oPosY,z=al.oPosZ,yaw=al.oMoveAngleYaw or 0,param=al.oBehParams or 0,uniq=aw.uniq,level=level,area=area,}
local fields=T[P]if fields~=nil then
one.vals={}for index,name in ipairs(fields)do
one.vals[index]=tonumber(al[name])or 0
end
end
if type(one.x)~="number"or one.model==nil then return false end
if not store(one)then return false end
G.put_it_about(one)return true
end
local function ax(one)
local a0={id=one.id,mdl=one.model,x=one.x,y=one.y,z=one.z,yw=one.yaw,pr=one.param,uq=one.uniq,by=one.by,lvl=one.level,ar=one.area,}for index=1,G.FIELDS_MAX do
local value=one.vals~=nil and one.vals[index]or nil
if value==nil then break end
a0["v"..index]=value
end
return a0
end
G.wire_of=ax
function G.put_it_about(one)
local aE=ax(one)if OF.util.is_host()then
aE.ofp=G.PACKET_KEEP
if not OF.util.asks(OF.util,"tell_all")then return false end
return OF.util.tell_all(aE)~=false
end
aE.ofp=G.PACKET_SAY
aE.by=nil
return G.to_host(aE)end
function G.to_host(a1)if OF.util.asks(OF.pass,"post")then return OF.pass.post(a1)==true end
if not OF.util.asks(OF.util,"send_to_host")then return false end
return OF.util.send_to_host(a1)~=false
end
local function place(one)if one==nil or one.model==nil then return nil end
local fields=T[one.id]return OF.slots.spawn_lobby(one.id,one.model,one.x,one.y,one.z,function(aV)aV.oMoveAngleYaw=one.yaw or 0
aV.oFaceAngleYaw=one.yaw or 0
aV.oBehParams=one.param or 0
if fields~=nil and one.vals~=nil then
for index,name in ipairs(fields)do
local value=one.vals[index]if value~=nil then aV[name]=value end
end
end
end,nil,true)end
function G.put_down(id,model,x,y,z,yaw,a3,aK)
local level,area=U()if level==nil then return nil end
if type(id)~="number"or type(x)~="number"then return nil end
aK=aK or{}
local one={id=id,model=model,x=x,y=y,z=z,yaw=yaw or 0,param=a3 or 0,vals=aK.vals,uniq=aK.uniq,level=level,area=area}
local a4=place(one)if a4==nil then return nil end
if store(one)then G.put_it_about(one)end
return a4
end
function G.drop_the_unwanted()
local ak={}
local aP=0
for index=#kept,1,-1 do
local R=kept[index].id
if ak[R]==nil then
local a5=aB[R]ak[R]=(a5==nil)or(a5()~=false)end
if not ak[R]then
table.remove(kept,index)aP=aP+1
end
end
return aP
end
G.STANDS_NEAR=60
local function stands(one)
local first=OF.util.binding("obj_get_first_with_behavior_id")
local aM=OF.util.binding("obj_get_next_with_same_behavior_id")if first==nil or aM==nil or one.id==nil then return false end
local o,guard=first(one.id),0
local near=G.STANDS_NEAR*G.STANDS_NEAR
while o~=nil and guard<2000 do
local dx=(o.oPosX or 0)-(one.x or 0)
local dy=(o.oPosY or 0)-(one.y or 0)
local dz=(o.oPosZ or 0)-(one.z or 0)if o.activeFlags~=0 and dx*dx+dy*dy+dz*dz<=near then return true end
o=aM(o)guard=guard+1
end
return false
end
local function aL()
local me=gNetworkPlayers[0]if me==nil or not OF.util.asks(OF.util,"same_place")then return true end
for li=1,MAX_PLAYERS-1 do
local a7=gNetworkPlayers[li]if a7~=nil and a7.connected and OF.util.same_place(a7,me)then return false end
end
return true
end
function G.replay_here()G.drop_the_unwanted()
local level,area=U()if level==nil then return 0 end
if not OF.util.asks(OF.util,"area_authority")then return 0 end
if OF.util.area_authority()~=0 then return 0 end
local shared=not aL()
local made=0
for _,one in ipairs(kept)do
if one.level==level and one.area==area and not(shared and stands(one))then
if place(one)~=nil then made=made+1 end
end
end
return made
end
function G.ask_for_the_set()if#kept>0 then return false end
if ae()-ah<ay then return false end
ah=ae()if G.to_host({ofp=G.PACKET_ASK})then return true end
ah=-9999
return false
end
function G.answer_an_ask(am)if not OF.util.is_host()then return 0 end
if am==nil then return 0 end
if#kept==0 then return 0 end
local aQ=0
for _,one in ipairs(kept)do
local a2=ax(one)a2.ofp=G.PACKET_KEEP
if OF.util.asks(OF.util,"send_to_player")and OF.util.send_to_player(am,a2)then aQ=aQ+1 end
end
return aQ
end
local function O(data)
local one={id=tonumber(data.id),model=tonumber(data.mdl),x=tonumber(data.x),y=tonumber(data.y),z=tonumber(data.z),yaw=tonumber(data.yw)or 0,param=tonumber(data.pr)or 0,uniq=tonumber(data.uq),by=tonumber(data.by),level=tonumber(data.lvl),area=tonumber(data.ar),}
local fields=one.id~=nil and T[one.id]or nil
if fields~=nil then
one.vals={}for index=1,#fields do
one.vals[index]=tonumber(data["v"..index])or 0
end
end
return one
end
local aA=100000
local function J(v)return type(v)=="number"and v==v and v>-aA and v<aA
end
function G.sayable(one,aR)if type(one)~="table"or type(one.id)~="number"then return false end
if T[one.id]==nil and not G.kinds[one.id]then return false end
local at=ap[one.id]if aR~=nil and at~=nil then
if one.vals==nil or one.vals[at]~=aR then return false end
if one.uniq~=nil and one.uniq~=aR then return false end
end
return G.well_formed(one)end
function G.well_formed(one)if type(one)~="table"or type(one.id)~="number"or one.id~=one.id then return false end
if not(J(one.x)and J(one.y)and J(one.z))then return false end
if not J(one.yaw)or not J(one.param)then return false end
for _,key in ipairs({"level","area"})do
local v=one[key]if type(v)~="number"or v~=math.floor(v)or v<0 or v>255 then return false end
end
if one.model~=nil and not J(one.model)then return false end
if one.uniq~=nil and not J(one.uniq)then return false end
if one.by~=nil and(one.by~=math.floor(one.by)or one.by<0 or one.by>255)then return false end
for _,v in ipairs(one.vals or{})do
if not J(v)then return false end
end
return true
end
local aa={}
function G.ask_due(ao)if OF.util.asks(OF.util,"on_forget_seat")then
OF.util.on_forget_seat("persist asks",function(a8)aa[a8]=nil end)end
local now=ae()
local aS=aa[ao]if aS~=nil and now>=aS and now-aS<ay/2 then return false end
aa[ao]=now
return true
end
local function aN(data)if data==nil or data.ofp==nil then return end
if data.ofp==G.PACKET_KEEP then
if not OF.util.from_host_effect(data)then return end
local one=O(data)if not G.well_formed(one)then
G.refused=(G.refused or 0)+1
return
end
store(one)return
end
if data.ofp==G.PACKET_SAY then
local aW,aj=OF.util.asked_by(data)if aW==nil then return end
if OF.util.asks(OF.net,"do_budget")and not OF.net.do_budget(aW)then return end
local one=O(data)one.by=aj
if not G.sayable(one,aj)then
G.refused=(G.refused or 0)+1
return
end
if store(one)then G.put_it_about(one)end
return
end
if data.ofp==G.PACKET_ASK then
local who=OF.util.asked_by(data)if who~=nil and G.ask_due(who)then G.answer_an_ask(who)end
end
end
hook_event(HOOK_ON_PACKET_RECEIVE,aN)
local ab=false
function G.on_level_init()ab=true
G.ask_for_the_set()end
function G.on_sync_valid()if not ab then return 0 end
ab=false
return G.replay_here()end
hook_event(HOOK_ON_LEVEL_INIT,G.on_level_init)hook_event(HOOK_ON_SYNC_VALID,G.on_sync_valid)
function G.ready()return true
end
OF.persist=G
