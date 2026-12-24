OF=OF or{}
OF.rng=OF.rng or{}
local G=OF.rng
G.streams=G.streams or{}
local X=0x9e3779b97f4a7c15
local ae=0xbf58476d1ce4e5b9
local ag=0x94d049bb133111eb
local T=0xcbf29ce484222325
local P=0x100000001b3
local U=1.0/9007199254740992.0
local N=9007199254740992
function G.whole(v)v=tonumber(v)if v==nil or v~=v or v==math.huge or v==-math.huge then return 0 end
if math.type(v)=="integer"then return v end
if v>=N or v<=-N then v=math.fmod(v,N)end
return math.tointeger(math.floor(v))or 0
end
local whole=G.whole
function G.hash(name,number)
local h=T
name=tostring(name or"")for i=1,#name do
h=(h~string.byte(name,i))*P
end
local n=whole(number)h=(h~n)*P
return h
end
local function R(s)s.state=s.state+X
local z=s.state
z=(z~(z>>30))*ae
z=(z~(z>>27))*ag
return z~(z>>31)end
local J={}J.__index=J
function J:float()return(R(self)>>11)*U
end
function J:int(low,high)if high==nil then low,high=1,low end
low,high=whole(tonumber(low)or 1),whole(tonumber(high)or 1)if high<low then low,high=high,low end
local aa=high-low+1
return low+math.floor(((R(self)>>11)*U)*aa)%aa
end
function J:pick(list)if type(list)~="table"or#list==0 then return nil end
return list[self:int(1,#list)]end
function J:shuffle(list)if type(list)~="table"then return list end
for i=#list,2,-1 do
local j=self:int(1,i)list[i],list[j]=list[j],list[i]end
return list
end
function J:seed(value)self.state=G.hash(self.name,value)self.seededWith=value
return self
end
function G.new(name,seed)
local s=setmetatable({name=tostring(name or""),state=0},J)return s:seed(seed)end
local O=nil
function G.entropy()if O~=nil then return O end
local t=0
if type(get_time)=="function"then t=tonumber(get_time())or 0 end
local ab=0
if type(clock_elapsed_f64)=="function"then ab=tonumber(clock_elapsed_f64())or 0 end
local ad=0
if type(network_global_index_from_local)=="function"then
ad=tonumber(network_global_index_from_local(0))or 0
end
O=whole(t)*1000003+whole((ab%1)*1000000000)+whole(ad)*7919
return O
end
function G.stream(name,seed)
local s=G.streams[name]if s==nil then
s=G.new(name,seed~=nil and seed or G.entropy())G.streams[name]=s
elseif seed~=nil then
s:seed(seed)end
return s
end
function G.reseed(name,seed)return G.stream(name):seed(seed)end
function G.round_seed()
local seed=gGlobalSyncTable~=nil and gGlobalSyncTable.ofGmSeed or nil
if type(seed)~="number"then return 0 end
return whole(seed)end
G.rounds=G.rounds or{}
function G.round(name)
local seed=G.round_seed()
local s=G.rounds[name]if s==nil or s.seededWith~=seed then
s=G.new("round:"..tostring(name),seed)G.rounds[name]=s
end
return s
end
function G.object(o,name)
local id=0
if o~=nil then id=tonumber(o.oSyncID)or 0 end
return G.new("object:"..tostring(name)..":"..tostring(id),G.round_seed())end
function G.int(name,low,high)return G.stream(name):int(low,high)end
function G.float(name)return G.stream(name):float()end
function G.pick(name,list)return G.stream(name):pick(list)end
function G.shuffle(name,list)return G.stream(name):shuffle(list)end
