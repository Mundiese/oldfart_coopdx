OF=OF or{}
OF.texscroll=OF.texscroll or{}
local G=OF.texscroll
G.KEY="texscroll"G.PACE_KEY="texpace"G.OP_SIZE=0xF2
G.OP_TILE=0xF5
G.CLAMP=2
G.MIRROR=1
G.FIELD_MAX=0xFFF
G.DL_NODES={[0x015]=true,[0x016]=true,[0x017]=true,[0x019]=true,[0x01A]=true,[0x01B]=true,[0x01C]=true,[0x01D]=true,[0x030]=true,}G.LISTS_A_FRAME=6
G.WALK_BUDGET=4096
G.OBJECT_EVERY=30
G.MOST=1200
G.RATES={[0]=2,1,4,8}G.DIRS={{1,0},{-1,0},{0,-1},{0,1},{1,-1},{-1,-1},{1,1},{-1,1},}G.OWN_WAY=9
G.WOBBLE=10
G.WOBBLE_SIZE=8
G.WOBBLE_FRAMES=90
G.known={}G.live={}G.area=nil
G.queue=nil
G.queueAt=1
G.listsSeen={}G.modelsSeen={}G.objectClock=0
G.written=0
G.fallSet=nil
G.fallFrom=nil
local function word(v)return math.floor(tonumber(v)or 0)&0xFFFFFFFF
end
local function P(c)
local p=c._pointer
if p~=nil then return p end
return c
end
local function J(key)
local venues=OF.venues
local ab=venues~=nil and venues.fallCmds or nil
if ab~=G.fallFrom then
G.fallFrom=ab
G.fallSet=nil
if type(ab)=="table"then
G.fallSet={}for _,e in ipairs(ab)do
if e[1]~=nil then G.fallSet[P(e[1])]=true end
end
end
end
return G.fallSet~=nil and G.fallSet[key]==true
end
function G.words(aN,aS,aT,aU,aV)return(G.OP_SIZE<<24)|((aS&0xFFF)<<12)|(aT&0xFFF),((aN&7)<<24)|((aU&0xFFF)<<12)|(aV&0xFFF)end
local function T(lo,hi,mode)if mode==nil or(mode&G.CLAMP)~=0 then return 0 end
local width=hi-lo+4
if width<=0 then return 0 end
local p=(mode&G.MIRROR)~=0 and width*2 or width
if hi+p>G.FIELD_MAX then return 0 end
return p
end
function G.adopt(c,modes)if#G.live>=G.MOST then return nil end
local key=P(c)if G.seen[key]then return nil end
G.seen[key]=true
if J(key)then return nil end
if G.ownedKeys[key]then return nil end
local w0,w1=word(c.w0),word(c.w1)
local e=G.known[key]if e~=nil and not((e.ww0==w0 and e.ww1==w1)or(e.w0==w0 and e.w1==w1))then
e=nil
end
if e==nil then
local aj=(w1>>24)&7
local mode=modes[aj]
local aw,ax=(w0>>12)&0xFFF,w0&0xFFF
local ay,az=(w1>>12)&0xFFF,w1&0xFFF
e={cmd=c,key=key,w0=w0,w1=w1,ww0=w0,ww1=w1,tile=aj,uls=aw,ult=ax,lrs=ay,lrt=az,ps=mode~=nil and T(aw,ay,mode.s)or 0,pt=mode~=nil and T(ax,az,mode.t)or 0,os=0,ot=0}if e.ps==0 and e.pt==0 then return nil end
G.known[key]=e
end
e.cmd=c
e.lvl=G.area~=nil and string.match(G.area,"^([^:]*)")or nil
e.n=#G.live+1
G.live[e.n]=e
return e
end
local N,O=nil,0
local function ah(c,op)if op==G.OP_TILE then
local aO=word(c.w1)N[(aO>>24)&7]={t=(aO>>18)&3,s=(aO>>8)&3}elseif op==G.OP_SIZE then
local aP=(word(c.w1)>>24)&7
if aP<=1 and G.adopt(c,N)~=nil then O=O+1 end
end
end
function G.read_list(ak)
local parse=rawget(_G,"gfx_parse")if ak==nil or parse==nil then return 0 end
local lk=P(ak)if G.listsSeen[lk]then return 0 end
G.listsSeen[lk]=true
N,O={},0
parse(ak,ah)
local found=O
N=nil
return found
end
function G.queue_lists(first,out,budget)if first==nil or budget<=0 then return budget end
local al=rawget(_G,"cast_graph_node")
local R=first
repeat
budget=budget-1
if budget<=0 then return 0 end
if G.DL_NODES[R.type or-1]and al~=nil then
local U=al(R)if U~=nil and U.displayList~=nil then out[#out+1]=U.displayList end
end
budget=G.queue_lists(R.children,out,budget)R=R.next
until R==nil or R==first or budget<=0
return budget
end
G.OBJECT_LISTS={"OBJ_LIST_DESTRUCTIVE","OBJ_LIST_GENACTOR","OBJ_LIST_PUSHABLE","OBJ_LIST_LEVEL","OBJ_LIST_DEFAULT","OBJ_LIST_SURFACE","OBJ_LIST_POLELIKE","OBJ_LIST_UNIMPORTANT"}
function G.queue_objects()
local first,after=rawget(_G,"obj_get_first"),rawget(_G,"obj_get_next")if first==nil or after==nil then return 0 end
local added=0
for _,name in ipairs(G.OBJECT_LISTS)do
local list=rawget(_G,name)if type(list)=="number"then
local o=first(list)
local guard=0
while o~=nil and guard<1024 do
guard=guard+1
local aA=o.header~=nil and o.header.gfx or nil
local shared=aA~=nil and aA.sharedChild or nil
if shared~=nil then
local k=P(shared)if not G.modelsSeen[k]then
G.modelsSeen[k]=true
G.queue=G.queue or{}
local before=#G.queue
if G.DL_NODES[shared.type or-1]then
local am=rawget(_G,"cast_graph_node")
local X=am~=nil and am(shared)or nil
if X~=nil and X.displayList~=nil then
G.queue[#G.queue+1]=X.displayList
end
end
G.queue_lists(shared.children,G.queue,G.WALK_BUDGET)added=added+(#G.queue-before)end
end
o=after(o)end
end
end
return added
end
local function here()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil then return nil end
return tostring(np.currLevelNum)..":"..tostring(np.currAreaIndex)..":"..tostring(np.currActNum)end
function G.new_area(key)
local was=G.area~=nil and string.match(G.area,"^([^:]*)")or nil
if was~=nil and was==string.match(key,"^([^:]*)")then G.restore()end
G.hand_back()G.known=G.only_moved()G.live,G.seen={},{}G.listsSeen,G.modelsSeen={},{}G.area=key
G.queue,G.queueAt={},1
G.objectClock=0
local m=gMarioStates[0]
local area=m~=nil and m.area or nil
local root=area~=nil and area.root or nil
local top=root~=nil and root.node or nil
if top~=nil then G.queue_lists(top.children,G.queue,G.WALK_BUDGET)end
end
G.seen={}
function G.scan_step(lists)
local q=G.queue
if q==nil then return true end
for _=1,lists or G.LISTS_A_FRAME do
local aB=q[G.queueAt]if aB==nil then
G.queue,G.queueAt=nil,1
return true
end
G.queueAt=G.queueAt+1
G.read_list(aB)end
return false
end
function G.moved()
local n=0
for _,e in pairs(G.known)do
if e.ww0~=e.w0 or e.ww1~=e.w1 then n=n+1 end
end
return n
end
local function write(e,os,aQ)
local aC=rawget(_G,"gfx_set_command")if aC==nil then return false end
local aD,aE,aF,aG=e.uls+os,e.lrs+os,e.ult+aQ,e.lrt+aQ
aC(e.cmd,"gsDPSetTileSize(%i, %i, %i, %i, %i)",e.tile,aD,aF,aE,aG)e.os,e.ot=os,aQ
e.ww0,e.ww1=G.words(e.tile,aD,aF,aE,aG)G.known[e.key]=e
G.written=G.written+1
return true
end
local function ad(e)return word(e.cmd.w0)~=e.ww0 or word(e.cmd.w1)~=e.ww1
end
function G.restore(force)
local n=0
for _,e in ipairs(G.live)do
if not J(e.key)then
local moved=e.os~=0 or e.ot~=0
if moved and(force or not ad(e))then
if write(e,0,0)then n=n+1 end
end
end
end
if force then
local lvl=G.area~=nil and string.match(G.area,"^([^:]*)")or nil
local ae={}for _,e in ipairs(G.live)do ae[e]=true end
for _,e in pairs(G.known)do
if not ae[e]and e.lvl~=nil and e.lvl==lvl and(e.os~=0 or e.ot~=0)and not J(e.key)then
if write(e,0,0)then n=n+1 end
end
end
n=n+G.hand_back()end
return n
end
function G.hand_back()
local n=0
for _,e in pairs(G.known)do
if(e.ww0~=e.w0 or e.ww1~=e.w1)and not J(e.key)then
local ok,ao=pcall(ad,e)if ok and not ao and write(e,0,0)then n=n+1 end
end
end
return n
end
function G.offset(e,dir,rate,now)
local ds,dt
if dir==G.WOBBLE then
local a=(now%G.WOBBLE_FRAMES)/G.WOBBLE_FRAMES*2*math.pi
local r=G.WOBBLE_SIZE*rate
ds,dt=math.floor(math.sin(a)*r+0.5),math.floor(math.cos(a)*r+0.5)else
local d=G.DIRS[dir]if dir==G.OWN_WAY then d=G.DIRS[((e.n or 1)*5)%#G.DIRS+1]end
if d==nil then return 0,0 end
ds,dt=d[1]*rate*now,d[2]*rate*now
end
local os=e.ps>0 and ds%e.ps or 0
local aX=e.pt>0 and dt%e.pt or 0
return os,aX
end
function G.setting()
local mods=OF.modifiers
if mods==nil or type(mods.level)~="function"then return 0,G.RATES[0]end
local dir=mods.level(G.KEY)or 0
if dir<=0 then return 0,G.RATES[0]end
local pace=mods.level(G.PACE_KEY)or 0
return dir,G.RATES[pace]or G.RATES[0]end
G.hereAsked={known=nil,area=nil,answer=false}
function G.known_here()
local asked=G.hereAsked
if asked.known==G.known and asked.area==G.area then return asked.answer end
local lvl=G.area~=nil and string.match(G.area,"^([^:]*)")or nil
local aa=false
for _,e in pairs(G.known)do
if e.lvl==nil or e.lvl==lvl then aa=true break end
end
asked.known,asked.area,asked.answer=G.known,G.area,aa
return aa
end
function G.update()if next(G.owned)~=nil then G.own_step(OF.util.optional("get_global_timer",0)or 0)end
local key=here()if key==nil then return end
local dir,rate=G.setting()if key~=G.area then
G.new_area(key)end
local wanted=dir>0 or G.wasOn==true or G.known_here()if not wanted then return end
G.scan_step()G.objectClock=G.objectClock-1
if G.objectClock<=0 then
G.objectClock=G.OBJECT_EVERY
G.queue_objects()end
if dir<=0 then
local first=G.wasOn==true
G.wasOn=false
if G.restore(first)>0 then G.known=G.only_moved()end
return
end
G.wasOn=true
local now=OF.util.optional("get_global_timer",0)or 0
J(nil)
local falls=G.fallSet
local live=G.live
local d=G.DIRS[dir]
local sx,sy=0,0
if d~=nil then sx,sy=d[1]*rate*now,d[2]*rate*now end
for i=1,#live do
local e=live[i]
local os,ot
if d~=nil then
local ps,pt=e.ps,e.pt
os=ps>0 and sx%ps or 0
ot=pt>0 and sy%pt or 0
else
os,ot=G.offset(e,dir,rate,now)end
if(os~=e.os or ot~=e.ot)and(falls==nil or not falls[e.key])then
local c=e.cmd
if word(c.w0)==e.ww0 and word(c.w1)==e.ww1 then write(e,os,ot)end
end
end
end
G.owned={}G.ownedKeys={}
local function ai(name)
local get,at,op=rawget(_G,"gfx_get_from_name"),rawget(_G,"gfx_get_command"),rawget(_G,"gfx_get_op")if get==nil or at==nil or op==nil or type(name)~="string"then return nil end
local ok,list=pcall(get,name)if not ok or list==nil then return nil end
local aW,c=pcall(at,list,0)if not aW or c==nil or op(c)~=G.OP_SIZE then return nil end
return c
end
function G.own(name,ds,aY,ap)
local e=G.owned[name]if e==nil then
local c=ai(name)if c==nil then return false end
local aR,aq=word(c.w0),word(c.w1)
local aH,aI=(aR>>12)&0xFFF,aR&0xFFF
local aJ,aK=(aq>>12)&0xFFF,aq&0xFFF
e={cmd=c,key=P(c),tile=(aq>>24)&7,w0=aR,w1=aq,uls=aH,ult=aI,lrs=aJ,lrt=aK,ps=T(aH,aJ,0),pt=T(aI,aK,0),os=0,ot=0}G.owned[name]=e
G.ownedKeys[e.key]=true
end
e.ds,e.dt,e.holder=tonumber(ds)or 0,tonumber(aY)or 0,ap
return true
end
function G.own_rate(name,ds,aZ)
local e=G.owned[name]if e==nil then return false end
e.ds,e.dt=tonumber(ds)or 0,tonumber(aZ)or 0
return true
end
function G.own_step(now)
local aL=rawget(_G,"gfx_set_command")if aL==nil then return 0 end
local n=0
for _,e in pairs(G.owned)do
local os=e.ps>0 and math.floor(e.ds*now)%e.ps or 0
local av=e.pt>0 and math.floor(e.dt*now)%e.pt or 0
if os~=e.os or av~=e.ot then
aL(e.cmd,"gsDPSetTileSize(%i, %i, %i, %i, %i)",e.tile,e.uls+os,e.ult+av,e.lrs+os,e.lrt+av)e.os,e.ot=os,av
n=n+1
end
end
return n
end
function G.own_release(ag)
local aM=rawget(_G,"gfx_set_command")
local n=0
for name,e in pairs(G.owned)do
if ag==nil or e.holder==ag then
if aM~=nil and(e.os~=0 or e.ot~=0)then
pcall(aM,e.cmd,"gsDPSetTileSize(%i, %i, %i, %i, %i)",e.tile,e.uls,e.ult,e.lrs,e.lrt)end
G.ownedKeys[e.key]=nil
G.owned[name]=nil
n=n+1
end
end
return n
end
function G.only_moved()
local keep={}for k,e in pairs(G.known)do
if e.ww0~=e.w0 or e.ww1~=e.w1 then keep[k]=e end
end
return keep
end
function G.restore_all()G.restore(true)G.known=G.only_moved()return true
end
function G.forget()G.known,G.live,G.seen={},{},{}G.listsSeen,G.modelsSeen={},{}G.area,G.queue,G.queueAt=nil,nil,1
G.objectClock,G.written=0,0
G.fallSet,G.fallFrom=nil,nil
end
hook_event(HOOK_UPDATE,G.update)
function G.ready()return type(G.update)=="function"and type(G.restore_all)=="function"end
