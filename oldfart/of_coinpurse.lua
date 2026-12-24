local T=OF.bind("get_global_timer",0)
OF=OF or{}
OF.coinpurse=OF.coinpurse or{}
local G=OF.coinpurse
local floor,ak,min=math.floor,math.max,math.min
G.PREFIX="ofCoin"G.BUCKETS=64
G.BUCKET_MOST=1000
G.GIFT=100
G.CHIPS=100
G.BET_CAP=20
G.DAY_STAKE=200
G.ARCADE_DAY=50
G.MOST=99999
G.CHIPS_MOST=9999
G.FLUSH=900
G.SHOW="ofCoinShow"
local H={rec={},session={},loaded={},dirty={},visit={},lastFlush=0,shown=nil,}G.H=H
local function O()return T()or 0 end
function G.today()
local t=OF.util.optional("get_date_and_time",nil)if t==nil or type(t.year)~="number"then return 0 end
return floor(t.year)*372+floor(t.month or 0)*31+floor(t.day or 1)end
function G.bucket(id)
local h=5381
for k=1,#id do h=(h*33+string.byte(id,k))%2147483647 end
return h%G.BUCKETS
end
function G.key(b)return string.format("%s%02.0f",G.PREFIX,b)end
function G.parse(text)
local out={}for entry in string.gmatch(text or"","[^;]+")do
local id,am,al,ah,ai=string.match(entry,"^([%w_]+):(%d+):(%d+):(%d+):(%d+)$")if id~=nil then
out[id]={bal=tonumber(am),day=tonumber(al),staked=tonumber(ah),arcade=tonumber(ai),seen=tonumber(al)}end
end
return out
end
function G.format(aa)
local ag={}for id in pairs(aa)do ag[#ag+1]=id end
table.sort(ag,function(a,b)
local da,db=aa[a].seen or 0,aa[b].seen or 0
if da~=db then return da>db end
return a<b
end)
local parts,aj={},0
for _,id in ipairs(ag)do
local r=aa[id]
local s=string.format("%s:%.0f:%.0f:%.0f:%.0f",id,r.bal,r.day,r.staked,r.arcade)if aj+#s+1>G.BUCKET_MOST then break end
parts[#parts+1]=s
aj=aj+#s+1
end
return table.concat(parts,";")end
local function R(b)if H.loaded[b]then return end
H.loaded[b]=true
local text=OF.util.asks(OF.util,"stored")and OF.util.stored(G.key(b))or nil
for id,r in pairs(G.parse(text))do
if H.rec[id]==nil then H.rec[id]=r end
end
end
local function U(b)
local out={}for id,r in pairs(H.rec)do
if not H.session[id]and G.bucket(id)==b then out[id]=r end
end
return out
end
function G.flush()if not OF.util.is_host()then return 0 end
local n=0
for b in pairs(H.dirty)do
R(b)if OF.util.asks(OF.util,"store_soon")then OF.util.store_soon(G.key(b),G.format(U(b)))end
n=n+1
end
H.dirty={}H.lastFlush=O()return n
end
local function P(id)if not H.session[id]then H.dirty[G.bucket(id)]=true end
end
function G.record_of(aw)
local X,named=OF.util.player_identities(aw)
local id=X or named
if id==nil then return nil,nil end
if X==nil then H.session[id]=true end
if not H.session[id]then R(G.bucket(id))end
local r=H.rec[id]
local ab=G.today()if r==nil then
r={bal=0,day=0,staked=0,arcade=0,seen=ab}H.rec[id]=r
end
if r.day~=ab then
r.staked,r.arcade=0,0
end
r.seen=ab
return r,id
end
local function J(g)
local ao=OF.util.local_from_global(g)if ao==nil then return nil end
return G.record_of(ao)end
function G.visit_start(li)if not OF.util.is_host()then return false end
local np=gNetworkPlayers[li]if np==nil or not np.connected then return false end
local g=np.globalIndex
if H.visit[g]~=nil then return false end
local r,id=G.record_of(li)if r==nil then return false end
local ad=0
if r.day~=G.today()then
r.day=G.today()ad=G.GIFT
r.bal=min(G.MOST,r.bal+ad)P(id)end
H.visit[g]={id=id,chips=G.CHIPS}H.shown=nil
if ad>0 then G.say(li,"gift",ad)end
return true
end
function G.visit_end(g)if H.visit[g]==nil then return false end
H.visit[g]=nil
H.shown=nil
if OF.util.is_host()then G.flush()end
return true
end
function G.visiting(g)return H.visit[g]~=nil end
function G.room(g)
local r=J(g)if r==nil then return 0 end
return ak(0,min(r.bal,G.BET_CAP,G.DAY_STAKE-r.staked))end
function G.balance(g)
local r=J(g)return r~=nil and r.bal or 0
end
function G.stake(g,n)n=floor(tonumber(n)or 0)if n<=0 or n>G.room(g)then return false end
local r,id=J(g)r.bal=r.bal-n
r.staked=r.staked+n
P(id)H.shown=nil
return true
end
function G.pay(g,n)n=floor(tonumber(n)or 0)if n<=0 then return false end
local r,id=J(g)if r==nil then return false end
r.bal=min(G.MOST,r.bal+n)P(id)H.shown=nil
return true
end
function G.chips(g)
local v=H.visit[g]return v~=nil and v.chips or 0
end
function G.chips_take(g,n)
local v=H.visit[g]n=floor(tonumber(n)or 0)if v==nil or n<=0 or n>v.chips then return false end
v.chips=v.chips-n
H.shown=nil
return true
end
function G.chips_give(g,n)
local v=H.visit[g]n=floor(tonumber(n)or 0)if v==nil or n<=0 then return false end
v.chips=min(G.CHIPS_MOST,v.chips+n)H.shown=nil
return true
end
function G.grant(ap,n,source)if not OF.util.is_host()then return 0 end
local r,id=G.record_of(ap)n=floor(tonumber(n)or 0)if r==nil or n<=0 then return 0 end
if source=="arcade"then
n=min(n,G.ARCADE_DAY-r.arcade)if n<=0 then return 0 end
r.arcade=r.arcade+n
end
r.bal=min(G.MOST,r.bal+n)P(id)H.shown=nil
G.say(ap,source or"round",n)return n
end
function G.spend(g,n)n=floor(tonumber(n)or 0)if not OF.util.is_host()or n<=0 then return false end
local r,id=J(g)if r==nil or r.bal<n then return false end
r.bal=r.bal-n
P(id)H.shown=nil
return true
end
function G.clear(ax)if not OF.util.is_host()then return false end
local r,id=G.record_of(ax)if r==nil then return false end
r.bal=0
P(id)H.shown=nil
return true
end
function G.say(ay,source,n)return false
end
local ae="0123456789abcdefghijklmnopqrstuvwxyz"
function G.b36(v,width)v=ak(0,floor(v))
local out=""for _=1,width do
local d=v%36
out=string.sub(ae,d+1,d+1)..out
v=floor(v/36)end
return out
end
function G.from36(s)
local v=0
for k=1,#s do
local d=string.find(ae,string.sub(s,k,k),1,true)if d==nil then return nil end
v=v*36+d-1
end
return v
end
function G.pack_show()
local parts={}for g=0,(MAX_PLAYERS or 16)-1 do
if H.visit[g]~=nil then
local r=J(g)if r~=nil then
parts[#parts+1]=G.b36(g,1)..G.b36(min(G.MOST,r.bal),4)..G.b36(min(G.CHIPS_MOST,H.visit[g].chips),3)..G.b36(min(35,G.room(g)),1)end
end
end
return table.concat(parts,",")end
local N={text=nil,t={}}
function G.show(g)
local text=gGlobalSyncTable[G.SHOW]if text~=N.text then
N.text=text
N.t={}for part in string.gmatch(text or"","[^,]+")do
if#part==9 then
local gg=G.from36(string.sub(part,1,1))if gg~=nil then
N.t[gg]={bal=G.from36(string.sub(part,2,5))or 0,chips=G.from36(string.sub(part,6,8))or 0,room=G.from36(string.sub(part,9,9))or 0}end
end
end
end
return N.t[g]end
G.CHECK_EVERY=30
H.checkAt=H.checkAt or-100
function G.host_update()if not OF.util.is_host()then return end
local f=O()if H.leftSince or f-H.checkAt>=G.CHECK_EVERY or f<H.checkAt then
H.checkAt,H.leftSince=f,nil
for g in pairs(H.visit)do
local aq=OF.util.local_from_global(g)
local av=aq~=nil and gNetworkPlayers[aq]or nil
if av==nil or not av.connected then G.visit_end(g)end
end
end
if H.shown==nil then
local text=G.pack_show()if text==""then text=nil end
if gGlobalSyncTable[G.SHOW]~=text then OF.util.publish(G.SHOW,text)end
H.shown=true
end
if next(H.dirty)~=nil and O()-H.lastFlush>=G.FLUSH then G.flush()end
end
hook_event(HOOK_UPDATE,function()G.host_update()end)hook_event(HOOK_ON_HUD_RENDER,function()if type(OF.cabinet)=="table"and type(OF.cabinet.hud_frame)=="function"then
OF.cabinet.hud_frame()end
end,{group="FREE"})hook_event(HOOK_ON_PLAYER_DISCONNECTED,function()H.leftSince=true end)
function G.ready()return true
end
