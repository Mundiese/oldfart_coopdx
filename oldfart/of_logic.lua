OF=OF or{}
OF.logic=OF.logic or{}
local logic=OF.logic
logic.TARGET,logic.BUTTON,logic.ZONE=1,2,3
logic.KIND_NAMES={[1]="target",[2]="button",[3]="zone"}
logic.KEYS={lgtarget=1,lgbutton=2,lgzone=3}
logic.AUTO_KEYS={"ausource","augate","aulamp","audoor","aupiston","audispense",
"aunote","auonoff","aubelt","auboost","ausignal","auactuate","autrap","aupower",
"autone"}
for _,key in ipairs(logic.AUTO_KEYS)do logic.KEYS[key]=0 end
logic.MAX_LINK=31
logic.MAX_WIRES=24
logic.STATE_KEY="ofLogic"
logic.WIRES_KEY="ofWires"
logic.WIRES_KEYS={"ofWires","ofWires2","ofWires3","ofWires4",
"ofWires5","ofWires6","ofWires7","ofWires8"}
logic.ACTION="logic"
logic.ZONE_RADIUS=300
logic.ZONE_HEIGHT=400
logic.HIT_REACH=170
logic.SHOT_WIDTH=90
logic.TARGET_MIDDLE=120
logic.RESET_FRAMES=90
logic.PENDING_FRAMES=45
logic.RESULT_FRAMES=30*12
logic.FPS=30
logic.MAX_DOWN=28
logic.EVENTS={"pressed","entered","left","hit","alldown","timer"}
logic.ACTIONS={"raise","start","flip","timer_start","timer_stop","message","finish"}
local ba={pressed="p",entered="e",left="l",hit="h",alldown="a",timer="t"}
local aW={raise="r",start="s",flip="o",timer_start="b",timer_stop="x",
message="m",finish="f"}
local bb,aX={},{}
for k,v in pairs(ba)do bb[v]=k end
for k,v in pairs(aW)do aX[v]=k end
logic.ACTION_NUMBERED={raise=true,start=true}
logic.MESSAGES={"Go!","The door is open","Halfway there","Well done","Time is up"}
function logic.kind(o)
if o==nil then return 0 end
local kind=math.floor(tonumber(o.oBehParams2ndByte)or 0)
if logic.KIND_NAMES[kind]==nil then return 0 end
return kind
end
function logic.link(o)
if o==nil then return 0 end
local params=math.floor(tonumber(o.oBehParams)or 0)
return(params>>24)&0xFF
end
function logic.params(kind,link)
link=math.max(0,math.min(logic.MAX_LINK,math.floor(tonumber(link)or 1)))
return((link&0xFF)<<24)+((math.floor(kind)&0xFF)<<16)
end
function logic.find(key)
local kind=logic.KEYS[key]
if kind==nil or OF.spawner==nil or OF.spawner.LOGIC==nil then return nil end
local models={[1]=E_MODEL_WOODEN_SIGNPOST,[2]=E_MODEL_PURPLE_SWITCH,[3]=E_MODEL_NONE}
return{key=key,name="Logic",bhv=OF.spawner.LOGIC,model=models[kind],
reach=20000,params=logic.params(kind,1),logic=true}
end
logic.forgeLink=1
function logic.setup(o)
if o==nil then return end
local params=math.floor(tonumber(o.oBehParams)or 0)&0xFFFFFF
if logic.circuit~=nil and logic.circuit.kind_of(o)~=nil then
local a=logic.circuit.free_address(logic.restoring,logic.replacing)
o.oBehParams=params+((a&0xFF)<<24)
return
end
o.oBehParams=params+((logic.forgeLink&0xFF)<<24)
end
logic.restoring=nil
logic.replacing=nil
local function a2(list,word)
for i,w in ipairs(list)do if w==word then return i end end
return nil
end
function logic.wire(on,src,act,dst,arg)
if type(on)=="table"then
on,src,act,dst,arg=on.on or on[1],on.src or on[2],on.act or on[3],
on.dst or on[4],on.arg or on[5]
end
if a2(logic.EVENTS,on)==nil or a2(logic.ACTIONS,act)==nil then return nil end
if on=="timer"and act=="timer_start"then return nil end
local dL=on=="timer"and 3600 or logic.MAX_LINK
src=math.floor(tonumber(src)or 0)
dst=math.floor(tonumber(dst)or 0)
if src<0 or src>dL or dst<0 or dst>logic.MAX_LINK then return nil end
if type(arg)=="string"then
arg=arg:gsub("[;|]"," "):sub(1,60)
if arg==""then arg=nil end
elseif arg~=nil then
arg=tostring(math.floor(tonumber(arg)or 0))
end
return{on=on,src=src,act=act,dst=dst,arg=arg}
end
function logic.message_text(arg)
local n=tonumber(arg)
if n~=nil and logic.MESSAGES[n]~=nil then return logic.MESSAGES[n]end
if type(arg)=="string"and arg~=""then return arg end
return logic.MESSAGES[1]
end
function logic.encode(wires)
local rows={}
for i,w in ipairs(wires or{})do
if i>logic.MAX_WIRES then break end
local row=ba[w.on]..w.src..aW[w.act]..w.dst
if w.arg~=nil then row=row..":"..w.arg end
rows[#rows+1]=row
end
return table.concat(rows,";")
end
function logic.decode(text)
local out={}
if type(text)~="string"then return out end
for row in text:gmatch("[^;]+")do
local e,src,a,dst,rest=row:match("^(%a)(%d+)(%a)(%d+)(.*)$")
if e~=nil then
local arg=rest:match("^:(.*)$")
local w=logic.wire(bb[e],src,aX[a],dst,arg)
if w~=nil then out[#out+1]=w end
end
end
return out
end
function logic.room_key(level,area)
if type(level)~="number"then return""end
if OF.forge~=nil and type(OF.forge.keep_key_for)=="function"then
local key=OF.forge.keep_key_for(level,area)
if type(key)=="string"then return key end
end
return tostring(level).."a"..tostring(math.floor(tonumber(area)or 1))
end
function logic.room_here()
local eg=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if eg==nil then return""end
return logic.room_key(eg.currLevelNum,eg.currAreaIndex)
end
function logic.decode_rooms(text)
local out={}
if type(text)~="string"then return out end
for group in text:gmatch("[^|]+")do
local room,code=group:match("^([%w]+)=(.*)$")
if room~=nil then
local list=logic.decode(code)
if#list>0 then out[room]=list end
end
end
return out
end
function logic.encode_rooms(rooms)
local keys={}
for room,list in pairs(rooms or{})do
if type(room)=="string"and room:match("^[%w]+$")and#list>0 then
keys[#keys+1]=room
end
end
if#keys>1 then table.sort(keys)end
local groups={}
for _,room in ipairs(keys)do groups[#groups+1]=room.."="..logic.encode(rooms[room])end
return table.concat(groups,"|")
end
local av={parts={},rooms={}}
function logic.wires_text()
if gGlobalSyncTable==nil then return nil end
local parts={}
for _,key in ipairs(logic.WIRES_KEYS)do
local part=gGlobalSyncTable[key]
if type(part)=="string"and part~=""then parts[#parts+1]=part end
end
return table.concat(parts,"|")
end
function logic.forge_rooms()
local moved=false
for k,key in ipairs(logic.WIRES_KEYS)do
local part=gGlobalSyncTable~=nil and gGlobalSyncTable[key]or nil
if part~=av.parts[k]then
av.parts[k]=part
moved=true
end
end
if moved then av.rooms=logic.decode_rooms(logic.wires_text())end
return av.rooms
end
logic.hostRooms=nil
function logic.forge_wires(room)
room=room or logic.room_here()
if logic.hostRooms~=nil and OF.util.is_host()then
return logic.hostRooms[room]or{}
end
return logic.forge_rooms()[room]or{}
end
function logic.venue_wires(key)
local out={}
local layout=key~=nil and OF.venues~=nil and OF.venues.LAYOUTS~=nil
and OF.venues.LAYOUTS[key]or nil
if layout==nil or type(layout.wires)~="table"then return out end
for _,row in ipairs(layout.wires)do
local w=logic.wire(row)
if w~=nil then out[#out+1]=w end
end
return out
end
function logic.place_here()
local key=OF.venues~=nil and OF.venues.built or nil
return type(key)=="string"and key or""
end
function logic.wires_for(place,room)
local out={}
for _,w in ipairs(logic.venue_wires(place))do out[#out+1]=w end
for _,w in ipairs(logic.forge_wires(room))do out[#out+1]=w end
return out
end
function logic.group_wired(g,wires)
for _,w in ipairs(wires or logic.wires_for(logic.place_here()))do
if w.act=="raise"and w.dst==g then return true end
end
return false
end
function logic.empty_state()
return{running=false,start=0,elapsed=0,raised={},down={},hits={},
result=nil,seq=0,starts={},levelNum=0,areaNum=0}
end
local function ab(t)
local keys={}
for k in pairs(t)do keys[#keys+1]=k end
table.sort(keys)
return keys
end
function logic.pack(aR)
local parts={}
parts[#parts+1]=string.format("c%.0f.%.0f.%.0f",aR.running and 1 or 0,
math.floor(aR.start or 0),math.floor(aR.elapsed or 0))
local g={}
for _,k in ipairs(ab(aR.raised))do if aR.raised[k]then g[#g+1]=tostring(k)end end
parts[#parts+1]="g"..table.concat(g,",")
local d={}
local dZ=#parts+1
parts[dZ]="d"
local d_=#parts+1
parts[d_]="h"
if aR.result~=nil then
parts[#parts+1]=string.format("r%.0f.%.0f.%.0f",aR.result.frames,aR.result.hits,aR.seq)
else
parts[#parts+1]="r..."..aR.seq
end
local d0=#parts+1
parts[d0]="m"
parts[#parts+1]=string.format("a%.0f.%.0f",aR.levelNum or 0,aR.areaNum or 0)
local used=#table.concat(parts,"|")
local m={}
for _,link in ipairs(ab(aR.starts))do
local s=aR.starts[link]
local piece=link.."."..s.count.."."..s.t0
local dc=#piece+(#m>0 and 1 or 0)
if used+dc>logic.PACK_MOST then break end
used=used+dc
m[#m+1]=piece
end
parts[d0]="m"..table.concat(m,",")
local h={}
for _,eN in ipairs(ab(aR.hits))do
local piece=eN.."."..aR.hits[eN]
local dd=#piece+(#h>0 and 1 or 0)
if used+dd>logic.PACK_MOST then break end
used=used+dd
h[#h+1]=piece
end
parts[d_]="h"..table.concat(h,",")
for _,id in ipairs(ab(aR.down))do
if#d>=logic.MAX_DOWN then break end
local piece=id.."."..aR.down[id]
local de=#piece+(#d>0 and 1 or 0)
if used+de>logic.PACK_MOST then break end
used=used+de
d[#d+1]=piece
end
parts[dZ]="d"..table.concat(d,",")
return table.concat(parts,"|")
end
logic.PACK_MOST=250
logic.CLOCK_MOST=2147483647
logic.ID_MOST=65535
local function numbers(text)
local out={}
for n in(text or""):gmatch("-?%d+")do out[#out+1]=tonumber(n)end
return out
end
function logic.unpack(text)
local bw=logic.empty_state()
if type(text)~="string"or text==""then return bw end
for part in text:gmatch("[^|]+")do
local tag,a3=part:sub(1,1),part:sub(2)
if tag=="c"then
local v=numbers(a3)
bw.running,bw.start,bw.elapsed=v[1]==1,v[2]or 0,v[3]or 0
elseif tag=="g"then
for _,n in ipairs(numbers(a3))do bw.raised[n]=true end
elseif tag=="d"then
for id,eO in a3:gmatch("(%d+)%.(%d+)")do bw.down[tonumber(id)]=tonumber(eO)end
elseif tag=="h"then
for fm,n in a3:gmatch("(%d+)%.(%d+)")do bw.hits[tonumber(fm)]=tonumber(n)end
elseif tag=="r"then
local f,hits,seq=a3:match("^(%d*)%.(%d*)%.(%d+)$")
bw.seq=tonumber(seq)or 0
if f~=nil and f~=""then bw.result={frames=tonumber(f),hits=tonumber(hits)or 0}end
elseif tag=="m"then
for link,count,t0 in a3:gmatch("(%d+)%.(%d+)%.(-?%d+)")do
bw.starts[tonumber(link)]={count=tonumber(count),t0=tonumber(t0)}
end
elseif tag=="a"then
local v=numbers(a3)
bw.levelNum,bw.areaNum=v[1]or 0,v[2]or 0
end
end
return bw
end
local ai={text=false,st=nil}
function logic.state()
local text=gGlobalSyncTable~=nil and gGlobalSyncTable[logic.STATE_KEY]or nil
if text~=ai.text or ai.st==nil then
ai.text=text
ai.st=logic.unpack(text)
end
return ai.st
end
local function a4()
if type(get_network_area_timer)~="function"then return 0 end
return math.floor(tonumber(get_network_area_timer())or 0)
end
logic.area_now=a4
local function J()
return type(get_global_timer)=="function"and math.floor(tonumber(get_global_timer())or 0)or 0
end
logic.pending={}
function logic.standing(o,dM,wires)
if o==nil then return false end
dM=dM or logic.state()
local id=math.floor(tonumber(o.oSyncID)or 0)
if dM.down[id]~=nil then return false end
local p=logic.pending[id]
if p~=nil and J()-p<logic.PENDING_FRAMES then return false end
local g=logic.link(o)
return dM.raised[g]==true or not logic.group_wired(g,wires)
end
local host=nil
local G={fellAt={},fellIn={},fellRoom={},startedAt=nil,fired={},place=""}
local function b8()
if host==nil then host=logic.unpack(gGlobalSyncTable~=nil and gGlobalSyncTable[logic.STATE_KEY]or nil)end
return host
end
local function aA()
host.seq=(host.seq or 0)+1
if OF.util.publish~=nil then
OF.util.publish(logic.STATE_KEY,logic.pack(host))
elseif gGlobalSyncTable~=nil then
gGlobalSyncTable[logic.STATE_KEY]=logic.pack(host)
end
end
local function ax(fo)
local n=0
for _,v in pairs(fo.hits)do n=n+v end
return n
end
logic.total_hits=ax
local function bx(text,kind,value)
if OF.util.asks(OF.notify,"send_all")then
OF.notify.send_all(text,kind or"info",4,value)
end
end
local aC
local function bG(w,t,place)
local st=host
if w.act=="raise"then
st.raised[w.dst]=true
for id,g in pairs(st.down)do
if g==w.dst then st.down[id]=nil G.fellAt[id]=nil end
end
elseif w.act=="start"then
local s=st.starts[w.dst]or{count=0,t0=0}
st.starts[w.dst]={count=(s.count+1)%1000,t0=t}
elseif w.act=="flip"then
if OF.util.asks(OF.spawner,"host_onoff")then OF.spawner.host_onoff(0)end
elseif w.act=="timer_start"then
st.running,st.start,st.elapsed,st.result=true,t,0,nil
st.hits,st.down,st.raised={},{},{}
G.fellAt,G.fellIn,G.fired={},{},{}
G.fellRoom={}
G.startedAt=J()
G.place=place
G.room=G.roomNow
bx("Course started")
elseif w.act=="timer_stop"then
if st.running then st.elapsed=math.max(0,t-st.start)end
st.running=false
elseif w.act=="message"then
bx(logic.message_text(w.arg))
elseif w.act=="finish"then
if st.running then st.elapsed=math.max(0,t-st.start)end
st.running=false
st.result={frames=st.elapsed,hits=ax(st)}
local text=OF.util.asks(OF.speedrun,"format_time")
and OF.speedrun.format_time(st.elapsed)or tostring(st.elapsed)
bx("Course done: @","good",text.."  "..st.result.hits.." hits")
end
end
aC=function(event,n,t,place,b9)
b9=b9 or 0
if b9>4 then return 0 end
local wires=logic.wires_for(place,G.roomNow)
local ran=0
for pass=1,2 do
for _,w in ipairs(wires)do
local first=w.act=="timer_start"
if w.on==event and w.src==n and((pass==1)==first)then
bG(w,t,place)
ran=ran+1
end
end
end
return ran
end
function logic.host_report(bd,text,place)
if not OF.util.is_host()then
return false,"Only the host."
end
if type(text)~="string"then return false end
local v={}
for word in text:gmatch("[^:]+")do v[#v+1]=word end
local event,n,t=v[1],tonumber(v[2]),tonumber(v[3])
if a2(logic.EVENTS,event)==nil or n==nil or t==nil then return false end
if event=="timer"or event=="alldown"then return false end
n,t=math.floor(n),math.floor(t)
if n<0 or n>logic.MAX_LINK then return false end
if t~=t or t<0 or t>logic.CLOCK_MOST then return false end
bd=math.floor(tonumber(bd)or 0)
if OF.groups.plays(bd)then
return false,"Not inside a round"
end
place=type(place)=="string"and place or""
local c8=b8()
local np=gNetworkPlayers~=nil and gNetworkPlayers[bd]or nil
if np~=nil then c8.levelNum,c8.areaNum=np.currLevelNum or 0,np.currAreaIndex or 0 end
G.roomNow=np~=nil and logic.room_key(np.currLevelNum,np.currAreaIndex)or nil
if event=="hit"then
local id,left=tonumber(v[4])or 0,tonumber(v[5])or 1
if id~=id or id>logic.ID_MOST or left~=left then return false end
id,left=math.floor(id),math.floor(left)
if id<=0 or c8.down[id]~=nil then return false end
c8.down[id]=n
G.fellAt[id]=J()
G.fellIn[id]=place
G.fellRoom[id]=G.roomNow
local eP=np~=nil and np.globalIndex or bd
c8.hits[eP]=(c8.hits[eP]or 0)+1
aC("hit",n,t,place)
if left<=0 then aC("alldown",n,t,place)end
else
aC(event,n,t,place)
end
aA()
return true
end
function logic.course_attended(dN)
if dN==nil or(dN.levelNum or 0)==0 then return true end
for i=0,(MAX_PLAYERS or 16)-1 do
local dO=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if dO~=nil and(i==0 or dO.connected)and dO.currLevelNum==dN.levelNum
and dO.currAreaIndex==dN.areaNum then
return true
end
end
return false
end
function logic.host_update()
if host==nil then return false end
local now=J()
if now%30==0 and(host.running or next(host.raised)~=nil or next(host.down)~=nil)
and not logic.course_attended(host)then
return logic.host_reset()
end
local changed=false
for id,at in pairs(G.fellAt)do
local g=host.down[id]
if g==nil then
G.fellAt[id]=nil
elseif now-at>=logic.RESET_FRAMES
and not logic.group_wired(g,logic.wires_for(G.fellIn[id],
G.fellRoom[id]))then
host.down[id]=nil
G.fellAt[id]=nil
changed=true
end
end
if host.running and G.startedAt~=nil then
local seconds=(now-G.startedAt)/logic.FPS
G.roomNow=G.room
for i,w in ipairs(logic.wires_for(G.place,G.room))do
if w.on=="timer"and seconds>=w.src and not G.fired[i]then
G.fired[i]=true
bG(w,host.start+math.floor(seconds*logic.FPS),G.place)
changed=true
end
end
end
if changed then aA()end
return changed
end
function logic.host_reset()
host=logic.empty_state()
G={fellAt={},fellIn={},fellRoom={},startedAt=nil,fired={},place=""}
aA()
return true
end
function logic.report(event,n,cS)
local text=event..":"..math.floor(n)..":"..a4()
if cS~=nil then text=text..":"..cS end
local place=logic.place_here()
if OF.util.is_host()then
return logic.host_report(0,text,place)
end
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(logic.ACTION,text,nil,place)
end
return false
end
logic.KEEP_PREFIX="lw"
logic.KEEP_INDEX="lwrooms"
local function aY()
return OF.forge~=nil
and type(OF.forge.keep_on)=="function"and OF.forge.keep_on()
end
local function bf(room,list)
if not aY()or room==""then return false end
local index,df={},false
for r in tostring(OF.util.stored(logic.KEEP_INDEX,"")or""):gmatch("[%w]+")do
if r==room then df=true end
if r~=room or#list>0 then index[#index+1]=r end
end
if#list>0 and not df then index[#index+1]=room end
OF.util.store_soon(logic.KEEP_PREFIX..room,logic.encode(list))
OF.util.store_soon(logic.KEEP_INDEX,table.concat(index,","))
return true
end
logic.PUBLISH_MOST=250
local function aj()
if logic.hostRooms==nil then
logic.hostRooms={}
for room,list in pairs(logic.forge_rooms())do logic.hostRooms[room]=list end
end
return logic.hostRooms
end
local function bz()
local out={}
for i=0,(MAX_PLAYERS or 16)-1 do
local dP=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if dP~=nil and(i==0 or dP.connected)then
out[logic.room_key(dP.currLevelNum,dP.currAreaIndex)]=true
end
end
return out
end
local function X()
local rooms=aj()
local stood=bz()
local here=logic.room_here()
local keys={}
for room in pairs(stood)do
if rooms[room]~=nil and#rooms[room]>0 then keys[#keys+1]=room end
end
if#keys>1 then
table.sort(keys,function(a,b)
if(a==here)~=(b==here)then return a==here end
return a<b
end)
end
local aT={}
for k=1,#logic.WIRES_KEYS do aT[k]={}end
for _,room in ipairs(keys)do
for k=1,#aT do
aT[k][room]=rooms[room]
if#logic.encode_rooms(aT[k])<=logic.PUBLISH_MOST then break end
aT[k][room]=nil
end
end
local cT={}
for k,key in ipairs(logic.WIRES_KEYS)do
local text=logic.encode_rooms(aT[k])
cT[k]=text
local now=gGlobalSyncTable~=nil and gGlobalSyncTable[key]or nil
if(now or"")~=text then
if OF.util.publish~=nil then OF.util.publish(key,text)
elseif gGlobalSyncTable~=nil then gGlobalSyncTable[key]=text end
end
end
return table.concat(cT,"|")
end
logic.publish_rooms=X
function logic.keep_restore()
if not aY()then return 0 end
local rooms,put=aj(),0
for room in tostring(OF.util.stored(logic.KEEP_INDEX,"")or""):gmatch("[%w]+")do
if rooms[room]==nil then
local list=logic.decode(OF.util.stored(logic.KEEP_PREFIX..room,"")or"")
if#list>0 then rooms[room],put=list,put+1 end
end
end
if put>0 then X()end
return put
end
local function bR(list,room)
aj()[room]=#list>0 and list or nil
X()
bf(room,list)
end
function logic.forget_room_wires(room)
if not OF.util.is_host()then return false end
if type(room)~="string"or room==""then return false end
local rooms=aj()
local had=rooms[room]~=nil
rooms[room]=nil
X()
local index={}
for r in tostring(OF.util.stored(logic.KEEP_INDEX,"")or""):gmatch("[%w]+")do
if r~=room then index[#index+1]=r else had=true end
end
if OF.util.stored(logic.KEEP_PREFIX..room)~=nil then
OF.util.clear(logic.KEEP_PREFIX..room)
had=true
end
if#index>0 then
OF.util.store_soon(logic.KEEP_INDEX,table.concat(index,","))
elseif OF.util.stored(logic.KEEP_INDEX)~=nil then
OF.util.clear(logic.KEEP_INDEX)
end
if logic.circuit~=nil and logic.circuit.forget_room~=nil and logic.circuit.forget_room(room)then
had=true
end
return had
end
function logic.forget_all_wires()
if not OF.util.is_host()then return 0 end
local cK,cL=0,{}
for room in pairs(aj())do cL[room]=true end
for r in tostring(OF.util.stored(logic.KEEP_INDEX,"")or""):gmatch("[%w]+")do cL[r]=true end
for room in pairs(cL)do
if logic.forget_room_wires(room)then cK=cK+1 end
end
logic.hostRooms={}
X()
if logic.circuit~=nil and logic.circuit.forget_all~=nil then logic.circuit.forget_all()end
return cK
end
function logic.host_wires(op,arg,room)
if not OF.util.is_host()then
return false,"Only the host."
end
room=type(room)=="string"and room~=""and room or logic.room_here()
if room==""then return false,"Not in a level yet."end
local list={}
for _,w in ipairs(logic.forge_wires(room))do list[#list+1]=w end
if op=="add"then
local ct=logic.decode(arg)
if#ct==0 then return false,"That wire is not one I know."end
for _,w in ipairs(ct)do
if#list>=logic.MAX_WIRES then return false,"That is as many wires as a level holds."end
list[#list+1]=w
end
if#logic.encode_rooms({[room]=list})>logic.PUBLISH_MOST then
return false,"That is as many wires as a level holds."
end
elseif op=="del"then
local i=math.floor(tonumber(arg)or 0)
if list[i]==nil then return false end
table.remove(list,i)
elseif op=="clear"then
list={}
else
return false
end
bR(list,room)
return true
end
function logic.ask_wires(op,arg)
if OF.util.is_host()then
return logic.host_wires(op,arg)
end
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(logic.ACTION,"wire",op,arg)
end
return false,"No host to ask yet - try again in a second."
end
local aI=nil
local cu=setmetatable({},{__mode="k"})
local aK={}
function logic.standing_in(group,dg)
local n=0
if OF.spawner==nil or OF.spawner.LOGIC==nil or obj_get_first_with_behavior_id==nil then
return 0
end
local fp,wires=logic.state(),logic.wires_for(logic.place_here())
local o=obj_get_first_with_behavior_id(OF.spawner.LOGIC)
while o~=nil do
if o~=dg and o.activeFlags~=0 and logic.kind(o)==logic.TARGET
and logic.link(o)==group and logic.standing(o,fp,wires)then
n=n+1
end
o=obj_get_next_with_same_behavior_id(o)
end
return n
end
function logic.hit(o)
if o==nil or logic.kind(o)~=logic.TARGET or not logic.standing(o)then return false end
local id=math.floor(tonumber(o.oSyncID)or 0)
if id<=0 then return false end
local left=logic.standing_in(logic.link(o),o)
logic.pending[id]=J()
if OF.util.asks(OF.sounds,"play")and SOUND_ACTION_HIT~=nil then
OF.sounds.play(SOUND_ACTION_HIT)
end
return logic.report("hit",logic.link(o),id..":"..left)
end
local function cv(m)
local eh=ACT_FLAG_ATTACKING or 0x00800000
return m~=nil and((m.action or 0)&eh)~=0
end
function logic.punch_reaches(m,o)
if not cv(m)then return false end
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
local dy=(m.pos.y+60)-(o.oPosY+logic.TARGET_MIDDLE)
return dx*dx+dz*dz<=logic.HIT_REACH*logic.HIT_REACH and math.abs(dy)<=200
end
function logic.shot(fq,fs,ft,dx,dy,dz,ca)
if OF.spawner==nil or OF.spawner.LOGIC==nil or obj_get_first_with_behavior_id==nil then
return nil
end
ca=tonumber(ca)or 6000
local best,bH=nil,ca
local o=obj_get_first_with_behavior_id(OF.spawner.LOGIC)
while o~=nil do
if o.activeFlags~=0 and logic.kind(o)==logic.TARGET and logic.standing(o)then
local px,py,pz=o.oPosX-fq,o.oPosY+logic.TARGET_MIDDLE-fs,o.oPosZ-ft
local aU=px*dx+py*dy+pz*dz
if aU>0 and aU<bH then
local eQ,eR,eS=px-dx*aU,py-dy*aU,pz-dz*aU
if eQ*eQ+eR*eR+eS*eS<=logic.SHOT_WIDTH*logic.SHOT_WIDTH then
best,bH=o,aU
end
end
end
o=obj_get_next_with_same_behavior_id(o)
end
if best~=nil then logic.hit(best)end
return best
end
local bg=0x4000
local bI=0x0C00
logic.mayHold=nil
function logic.init(o)
if o==nil then return end
logic.mayHold=true
if logic.circuit.kind_of(o)~=nil then return logic.circuit.init(o)end
o.oCollisionDistance=20000
if logic.kind(o)==logic.TARGET then
o.oFaceAnglePitch=logic.standing(o)and 0 or bg
end
end
function logic.loop(o)
if o==nil then return end
local kind=logic.kind(o)
if kind==0 then return logic.circuit.loop(o)end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if kind==logic.TARGET then
local up=logic.standing(o)
local cb=up and 0 or bg
local aL=math.floor(tonumber(o.oFaceAnglePitch)or 0)
if aL<cb then aL=math.min(cb,aL+bI)
elseif aL>cb then aL=math.max(cb,aL-bI)end
o.oFaceAnglePitch=aL
if up and m~=nil and logic.punch_reaches(m,o)then logic.hit(o)end
elseif kind==logic.BUTTON then
if type(load_object_collision_model)=="function"then load_object_collision_model()end
local eT=ACT_FLAG_AIR or 0x800
local bT=m~=nil and m.floor~=nil and m.floor.object==o
and((m.action or 0)&eT)==0
if bT and aI~=o then logic.report("pressed",logic.link(o))end
if bT then aI=o elseif aI==o then aI=nil end
elseif kind==logic.ZONE then
if m==nil then return end
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
local dy=m.pos.y-o.oPosY
local inside=dx*dx+dz*dz<=logic.ZONE_RADIUS*logic.ZONE_RADIUS
and dy>=-50 and dy<=logic.ZONE_HEIGHT
local was=cu[o]
if was~=nil and inside~=was then
logic.report(inside and"entered"or"left",logic.link(o))
end
cu[o]=inside
end
end
function logic.movers_update(ei)
ei=ei or logic.state()
if not OF.util.asks(OF.spawner,"movers_here")then return 0 end
local started=0
for link,s in pairs(ei.starts)do
if aK[link]~=s.count then
aK[link]=s.count
for _,o in ipairs(OF.spawner.movers_here())do
local spec=OF.spawner.mover_read(o)
if spec~=nil and spec.trigger=="wired"and spec.link==link then
if OF.spawner.mover_go(o,s.t0)then started=started+1 end
end
end
end
end
return started
end
local function bJ(frames)
if OF.util.asks(OF.speedrun,"format_time")then
return OF.speedrun.format_time(frames)
end
return tostring(frames)
end
local function here(ej)
local ek=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if ek==nil then return false end
return ej.levelNum==0 or(ek.currLevelNum==ej.levelNum and ek.currAreaIndex==ej.areaNum)
end
local ay={seq=nil,at=0}
function logic.readout(a5,now)
a5=a5 or logic.state()
if not here(a5)then return nil end
if a5.running then
return{title=OF.util.asks(OF.lang,"t")and OF.lang.t("Course")or"Course",
lines={bJ(math.max(1,a4()-a5.start)),
OF.util.asks(OF.lang,"fill")and OF.lang.fill("Hits: @",tostring(ax(a5)))
or("Hits: "..ax(a5))}}
end
if a5.result==nil then return nil end
now=now or J()
if ay.seq~=a5.seq then ay.seq,ay.at=a5.seq,now end
if now-ay.at>logic.RESULT_FRAMES then return nil end
local lines={bJ(a5.result.frames),
OF.util.asks(OF.lang,"fill")and OF.lang.fill("Hits: @",tostring(a5.result.hits))or("Hits: "..a5.result.hits)}
for _,gi in ipairs(ab(a5.hits))do
local li=network_local_index_from_global~=nil and network_local_index_from_global(gi)or nil
local eU=li~=nil and gNetworkPlayers~=nil and gNetworkPlayers[li]or nil
local name=eU~=nil and eU.name or("#"..gi)
lines[#lines+1]=name.."  "..a5.hits[gi]
end
return{title=OF.util.asks(OF.lang,"t")and OF.lang.t("Course done")or"Course done",lines=lines}
end
function logic.draw_readout()
local card=logic.readout()
if card==nil or OF.util.world_label==nil then return false end
local w=djui_hud_get_screen_width()
local y=70
OF.util.world_label(w*0.5,y,card.title,0.8,255,220,120,240)
for i,line in ipairs(card.lines)do
OF.util.world_label(w*0.5,y+30+(i-1)*26,line,i==1 and 0.9 or 0.6,255,255,255,230)
end
return true
end
local aJ,bA={x=0,y=0,z=0},{x=0,y=0,z=0}
function logic.draw_marks()
if OF.util.asks(OF.spawner,"draw_zones")then pcall(OF.spawner.draw_zones)end
if OF.util.asks(OF.zoneworld,"draw")then pcall(OF.zoneworld.draw)end
if OF.util.asks(OF.spawner,"draw_weapons")then pcall(OF.spawner.draw_weapons)end
if OF.util.asks(OF.spawner,"light_frame")then pcall(OF.spawner.light_frame)end
if OF.spawner==nil or OF.spawner.LOGIC==nil or obj_get_first_with_behavior_id==nil then
return 0
end
if OF.util.world_ring==nil then return 0 end
if logic.mayHold==false then return 0 end
local bK=OF.forge~=nil and OF.forge.open==true
local drawn=0
local o=obj_get_first_with_behavior_id(OF.spawner.LOGIC)
if o==nil then logic.mayHold=false end
while o~=nil do
local kind=logic.kind(o)
aJ.x,aJ.y,aJ.z=o.oPosX,o.oPosY,o.oPosZ
if kind==logic.ZONE then
OF.util.world_ring(aJ,logic.ZONE_RADIUS,24,2,120,220,255,bK and 220 or 120)
drawn=drawn+1
end
if bK and OF.util.world_screen~=nil then
aJ.y=o.oPosY+260
if OF.util.world_screen(aJ,bA)then
OF.util.world_label(bA.x,bA.y,
(logic.KIND_NAMES[kind]or"?").." "..logic.link(o),0.5,255,230,140,220)
drawn=drawn+1
end
end
o=obj_get_next_with_same_behavior_id(o)
end
return drawn
end
function logic.renumber(el)
local used={}
if OF.spawner~=nil and OF.spawner.LOGIC~=nil and obj_get_first_with_behavior_id~=nil then
local o=obj_get_first_with_behavior_id(OF.spawner.LOGIC)
while o~=nil do
if o.activeFlags~=0 then used[logic.link(o)]=true end
o=obj_get_next_with_same_behavior_id(o)
end
end
if OF.spawner~=nil and type(OF.spawner.movers_here)=="function"then
for _,o in ipairs(OF.spawner.movers_here())do
local spec=OF.spawner.mover_read(o)
if spec~=nil and spec.trigger=="wired"then used[spec.link]=true end
end
end
for _,w in ipairs(logic.forge_wires())do
if w.on~="timer"then used[w.src]=true end
used[w.dst]=true
end
local map,next={},1
local sorted={}
for _,n in ipairs(el or{})do
n=math.floor(tonumber(n)or 0)
if n>0 and map[n]==nil then map[n]=false sorted[#sorted+1]=n end
end
table.sort(sorted)
for _,n in ipairs(sorted)do
while next<=logic.MAX_LINK and used[next]do next=next+1 end
if next>logic.MAX_LINK then return nil end
map[n]=next
used[next]=true
end
return map
end
function logic.wire_mapped(w,map)
w=logic.wire(w)
if w==nil then return nil end
local src,dst=w.src,w.dst
if w.on~="timer"then
src=map[src]
if not src then return nil end
end
if logic.ACTION_NUMBERED[w.act]then
dst=map[dst]
if not dst then return nil end
end
return logic.wire(w.on,src,w.act,dst,w.arg)
end
function logic.wire_inside(w,links)
local named=0
if w.on~="timer"then
if not links[w.src]then return false end
named=named+1
end
if logic.ACTION_NUMBERED[w.act]then
if not links[w.dst]then return false end
named=named+1
end
return named>0
end
OF.logic.circuit=OF.logic.circuit or{}
local circuit=OF.logic.circuit
do
local C=circuit
C.TICK_FRAMES=3
C.MAX_PARTS=40
C.MAX_WIRES=40
C.SLOTS=6
C.PARTS_KEYS,C.WIRES_KEYS,C.STATE_KEYS={},{},{}
for k=1,C.SLOTS do
C.PARTS_KEYS[k]="ofAutoP"..k
C.WIRES_KEYS[k]="ofAutoW"..k
C.STATE_KEYS[k]="ofAutoS"..k
end
C.KIND_BASE=32
C.COLOURS={
{name="red",r=255,g=70,b=60},
{name="blue",r=70,g=140,b=255},
{name="green",r=80,g=230,b=110},
{name="yellow",r=255,g=215,b=60},
}
C.BLUE=2
C.USE_REACH=170
C.PLATE_TOP=12
C.CELL=200
C.BASE_TOP=40
C.BELT_TOP=24
C.HEAD_REST=60
C.GATE_DROP=380
C.KINDS={
{id="lever",name="Lever",fam="source",says="Y flips it on or off"},
{id="button",name="Button",fam="source",says="Y presses it; it stays on a moment",
set={10,1,35,"tenths of a second it stays on"},
set2={0,0,35,"tenths of a second it rests after a press"}},
{id="plate",name="Pressure plate",fam="source",says="on while enough stand on it - its strength is how many",
set={1,1,8,"players it needs on it together"}},
{id="trip",name="Tripwire",fam="source",says="a beam ahead of it; a pulse when somebody runs through",
set={4,1,12,"cells its beam reaches"}},
{id="clock",name="Clock",fam="source",says="on and off for ever; a wire into it can pause it",
set={5,1,35,"tenths of a second on, then as long off"}},
{id="sensor",name="Player sensor",fam="source",says="on while players are near - its strength is how many",
set={3,1,12,"cells it sees round itself"}},
{id="daylight",name="Daylight sensor",fam="source",says="a sun that rises and sets - strong at noon, off at night",
set={4,1,30,"minutes one whole day lasts"}},
{id="and",name="AND gate",fam="logic",says="on while every wire into it is on"},
{id="or",name="OR gate",fam="logic",says="on while any wire into it is on"},
{id="not",name="NOT gate",fam="logic",says="on while nothing into it is on"},
{id="xor",name="XOR gate",fam="logic",says="on while an odd number of wires into it are on"},
{id="delay",name="Delay",fam="logic",says="passes what comes in, later",
set={2,1,30,"tenths of a second it waits"}},
{id="latch",name="Latch",fam="logic",says="a red wire switches it on, a blue wire off, and it stays",
set={1,1,3,"steps: 1 any red; 2 red then green; 3 red, green, then yellow"}},
{id="toggle",name="Toggle",fam="logic",says="every time a wire into it comes on, it flips"},
{id="compare",name="Comparator",fam="logic",says="on while the red side is at least the blue side (or its number)",
set={1,1,15,"the strength it asks for with no blue wire"}},
{id="counter",name="Counter",fam="logic",says="counts red wires coming on; on from its number; a blue wire resets it",
set={4,1,15,"the count that switches it on"}},
{id="pulse",name="Pulse",fam="logic",says="a short pulse whenever what comes in changes"},
{id="lamp",name="Lamp",fam="output",says="lights while it is powered"},
{id="gate",name="Gate",fam="output",says="a solid door that slides into the floor while it is powered"},
{id="piston",name="Piston",fam="output",says="pushes out while powered and shoves whoever is in front",
set={1,1,3,"cells it pushes out"}},
{id="sticky",name="Sticky piston",fam="output",says="a piston that brings back whoever stands on its head",
set={1,1,3,"cells it pushes out"}},
{id="dispense",name="Dispenser",fam="output",says="throws out a coin each time it is powered"},
{id="tone",name="Tone box",fam="output",says="sounds its tone each time it is powered",
set={1,1,16,"its tone, low to high"}},
{id="onoff",name="ON/OFF switcher",fam="output",says="flips the level's ON/OFF blocks each time it is powered",
set={1,1,2,"the channel it flips: 1 the lobby's blocks, 2 the second channel's"}},
{id="belt",name="Conveyor",fam="output",says="carries whoever stands on it while it is powered",
set={3,1,8,"how fast it runs"}},
{id="booster",name="Booster",fam="output",says="launches whoever runs over it while it is powered",
set={4,1,8,"how hard it throws"}},
{id="sender",name="Sender",fam="output",
says="sends what reaches it on its channel - to receivers, and it starts movers on that number",
set={1,1,31,"its channel"}},
{id="receiver",name="Receiver",fam="source",says="gives what the senders on its channel send",
set={1,1,31,"its channel"}},
{id="window",name="Time window",fam="logic",says="passes what comes in only between two hours of the day",
set={6,0,23,"the hour it opens"},set2={18,0,23,"the hour it closes"}},
{id="actuator",name="Actuator",fam="output",
says="takes the block or thing beside it away while powered (or brings it)",
set={1,1,2,"1: away while powered, 2: there only while powered"}},
{id="fence",name="Electric fence",fam="output",says="shocks whoever touches its line while powered",
set={2,1,4,"cells its line reaches"}},
{id="blade",name="Blade trap",fam="output",says="a spinning blade that hits whoever comes close while powered"},
{id="dart",name="Dart trap",fam="output",says="shoots a dart ahead each time it is powered",
set={6,1,12,"cells a dart flies"}},
{id="power",name="Power source",fam="source",
says="feeds the outputs in Energy mode: a generator, a battery or a solar cell",
set={1,1,3,"1: generator, 2: battery, 3: solar"}},
{id="crank",name="Crank",fam="source",
says="Y turns it a notch: its strength climbs with every notch, then round to nothing",
set={4,1,15,"notches in one turn"}},
}
C.FILTERS={"players","the red team","the blue team","crates and enemies","players, crates and enemies"}
for _,id in ipairs({"plate","sensor","trip"})do
for _,k in ipairs(C.KINDS)do
if k.id==id then k.set2={1,1,#C.FILTERS,"who works it"}end
end
end
C.WATTS={lamp=5,gate=10,piston=15,sticky=15,dispense=5,tone=2,onoff=5,belt=10,
booster=10,sender=1,actuator=5,fence=10,blade=20,dart=10}
C.SUPPLY={100,60,45}
C.BATTERY_FULL=600
C.ROWS={
{key="ausource",name="Switches and sensors",kinds={"lever","button","plate","trip","clock","sensor","daylight",
"crank"}},
{key="augate",name="Logic gate",kinds={"and","or","not","xor","delay","latch","toggle","compare","counter","pulse",
"window"}},
{key="aulamp",name="Lamp",kinds={"lamp"}},
{key="audoor",name="Gate",kinds={"gate"}},
{key="aupiston",name="Piston",kinds={"piston","sticky"}},
{key="audispense",name="Dispenser",kinds={"dispense"},items=true},
{key="autone",name="Tone box",kinds={"tone"}},
{key="auonoff",name="ON/OFF switcher",kinds={"onoff"}},
{key="aubelt",name="Conveyor",kinds={"belt"}},
{key="auboost",name="Booster",kinds={"booster"}},
{key="ausignal",name="Sender and receiver",kinds={"sender","receiver"}},
{key="auactuate",name="Actuator",kinds={"actuator"}},
{key="autrap",name="Trap",kinds={"fence","blade","dart"}},
{key="aupower",name="Power source",kinds={"power"}},
}
C.BY_ID={}
for i,k in ipairs(C.KINDS)do
k.index=i
C.BY_ID[k.id]=i
end
C.FIRES={dispense=true,tone=true,onoff=true,dart=true}
C.REPORTED={lever=true,button=true,plate=true,trip=true,sensor=true,crank=true}
local eV="0123456789abcdefghijklmnopqrstuvwxyz"
local function ak(n,width)
n=math.max(0,math.floor(tonumber(n)or 0))
local out=""
for _=1,width do
local d=n%36
out=eV:sub(d+1,d+1)..out
n=(n-d)//36
end
return out
end
local function O(text)
local n=tonumber(text,36)
return n~=nil and math.floor(n)or nil
end
C.b36,C.un36=ak,O
function C.kind_of(o)
if o==nil then return nil end
local k=math.floor(tonumber(o.oBehParams2ndByte)or 0)-C.KIND_BASE
if C.KINDS[k]==nil then return nil end
return k
end
function C.address(o)
if o==nil then return 0 end
return(math.floor(tonumber(o.oBehParams)or 0)>>24)&0xFF
end
function C.byte_of(id)
local i=C.BY_ID[id]
return i~=nil and C.KIND_BASE+i or nil
end
function C.setting_spec(kind)
local k=C.KINDS[kind]
return k~=nil and k.set or nil
end
function C.clamp_setting(kind,v,which)
local k=C.KINDS[kind]
local s=k~=nil and(which==2 and k.set2 or k.set)or nil
if s==nil then return 0 end
v=math.floor(tonumber(v)or s[1])
if v<s[2]or v>s[3]then return s[1]end
return v
end
function C.setting2_spec(kind)
local k=C.KINDS[kind]
return k~=nil and k.set2 or nil
end
function C.empty_room()
return{kinds={},set={},set2={},wires={},energy=false}
end
local function N(t)
local out={}
for a in pairs(t)do out[#out+1]=a end
table.sort(out)
return out
end
C.sorted_addrs=N
function C.encode_parts(r)
local out={"!"..ak(r.energy and 1 or 0,1)}
for _,a in ipairs(N(r.kinds))do
local k=r.kinds[a]
out[#out+1]=ak(a,2)..ak(k,1)..ak(C.clamp_setting(k,r.set[a]),1)
..ak(C.clamp_setting(k,(r.set2 or{})[a],2),1)
end
return table.concat(out)
end
function C.encode_wires(r)
local out={}
for _,w in ipairs(r.wires)do
out[#out+1]=ak(w.s,2)..ak(w.d,2)..ak(w.c,1)
end
return table.concat(out)
end
function C.decode_parts(text,r)
r=r or C.empty_room()
r.set2=r.set2 or{}
if type(text)~="string"then return r end
local five=text:sub(1,1)=="!"
if five then
r.energy=(O(text:sub(2,2))or 0)%2==1
text=text:sub(3)
end
for bS in text:gmatch(five and"%w%w%w%w%w"or"%w%w%w%w")do
local a,k,v=O(bS:sub(1,2)),O(bS:sub(3,3)),O(bS:sub(4,4))
if a~=nil and a>0 and a<=255 and C.KINDS[k]~=nil then
r.kinds[a]=k
r.set[a]=C.clamp_setting(k,v)
r.set2[a]=C.clamp_setting(k,five and O(bS:sub(5,5))or nil,2)
end
end
return r
end
function C.decode_wires(text,r)
r=r or C.empty_room()
if type(text)~="string"then return r end
for cc in text:gmatch("%w%w%w%w%w")do
local s,d,c=O(cc:sub(1,2)),O(cc:sub(3,4)),O(cc:sub(5,5))
if s~=nil and d~=nil and s~=d and s>0 and d>0 and s<=255 and d<=255
and C.COLOURS[c]~=nil and#r.wires<C.MAX_WIRES then
r.wires[#r.wires+1]={s=s,d=d,c=c}
end
end
return r
end
local d1,cU={},{}
for v=0,15 do d1[v]=string.format("%x",v)end
for a=0,255 do cU[a]=ak(a,2)end
function C.encode_state(cw,order)
local out,n={},0
for _,a in ipairs(order or N(cw))do
local v=cw[a]
if v~=nil and v>0 then
n=n+1
out[n]=(cU[a]or ak(a,2))..d1[math.min(15,math.floor(v))]
end
end
return table.concat(out)
end
function C.decode_state(text)
local out={}
if type(text)~="string"then return out end
local d2=text:find("|",1,true)
if d2~=nil then text=text:sub(1,d2-1)end
for cV in text:gmatch("%w%w%w")do
local a,v=O(cV:sub(1,2)),tonumber(cV:sub(3,3),16)
if a~=nil and v~=nil then out[a]=v end
end
return out
end
C.STATE_MOST=250
function C.encode_extra(r,most)
most=most or C.STATE_MOST
local out={}
if r.starts~=nil and next(r.starts)~=nil then
local t={}
for _,eW in ipairs(N(r.starts))do t[#t+1]=ak(eW,1)..ak(r.starts[eW],1)end
out[#out+1]="s"..table.concat(t)
end
if r.gone~=nil and next(r.gone)~=nil then
local t={}
for _,a in ipairs(N(r.gone))do t[#t+1]=ak(a,2)end
out[#out+1]="g"..table.concat(t)
end
if r.energy then
local t={}
for _,a in ipairs(N(r.low or{}))do t[#t+1]=ak(a,2)end
if#t>0 then out[#out+1]="u"..table.concat(t)end
local w=r.watts or{}
out[#out+1]="w"..math.floor(w.demand or 0).."."..math.floor(w.supply or 0)
end
if r.hasWindow then out[#out+1]="h"..C.hour_of(r.tick or 0)end
if#out==0 then return""end
for i,d3 in ipairs(out)do
if d3:sub(1,1)=="g"then table.remove(out,i)out[#out+1]=d3 break end
end
local kept,used={},0
for _,dh in ipairs(out)do
if used+#dh+1<=most then
kept[#kept+1]=dh
used=used+#dh+1
end
end
if#kept==0 then return""end
return"|"..table.concat(kept,"|")
end
function C.decode_extra(text)
local x={starts={},gone={},low={},watts=nil,hour=nil}
if type(text)~="string"then return x end
for part in text:gmatch("|([^|]+)")do
local tag,bU=part:sub(1,1),part:sub(2)
if tag=="s"then
for c,n in bU:gmatch("(%w)(%w)")do x.starts[O(c)]=O(n)end
elseif tag=="g"then
for a in bU:gmatch("%w%w")do x.gone[O(a)]=true end
elseif tag=="u"then
for a in bU:gmatch("%w%w")do x.low[O(a)]=true end
elseif tag=="w"then
local d,eX=bU:match("^(%d+)%.(%d+)$")
if d~=nil then x.watts={demand=tonumber(d),supply=tonumber(eX)}end
elseif tag=="h"then
x.hour=tonumber(bU)
end
end
return x
end
C.HOUR_TICKS=600
function C.hour_of(tick)
return(6+math.floor((tonumber(tick)or 0)/C.HOUR_TICKS))%24
end
function C.window_open(from,to,cd)
if from==to then return true end
if from<to then return cd>=from and cd<to end
return cd>=from or cd<to
end
function C.signal(kind,value,setting)
local id=C.KINDS[kind]~=nil and C.KINDS[kind].id or nil
value=value or 0
if id=="counter"then
return value>=C.clamp_setting(kind,setting)and 15 or 0
end
if id~=nil and C.FIRES[id]then return 0 end
return value
end
function C.plan(r)
local p=r.plan
if p~=nil then return p end
p={order=N(r.kinds),id={},set={},set2={},ins={}}
local bB={}
r.hasWindow=false
for _,a in ipairs(p.order)do
p.id[a]=C.KINDS[r.kinds[a]].id
p.set[a]=C.clamp_setting(r.kinds[a],r.set[a])
p.set2[a]=C.clamp_setting(r.kinds[a],(r.set2 or{})[a],2)
if p.id[a]=="sender"then
local list=bB[p.set[a]]
if list==nil then list={}bB[p.set[a]]=list end
list[#list+1]=a
elseif p.id[a]=="window"then
r.hasWindow=true
end
end
for _,a in ipairs(p.order)do
if p.id[a]=="receiver"then
for _,sa in ipairs(bB[p.set[a]]or{})do
local list=p.ins[a]
if list==nil then list={}p.ins[a]=list end
list[#list+1]={s=sa,c=1,v=0,mode=0,th=0}
end
end
end
for _,w in ipairs(r.wires)do
local sk=r.kinds[w.s]
if sk~=nil and r.kinds[w.d]~=nil then
local list=p.ins[w.d]
if list==nil then list={}p.ins[w.d]=list end
local d4=C.KINDS[sk].id
local mode=d4=="counter"and 1 or(C.FIRES[d4]and 2 or 0)
list[#list+1]={s=w.s,c=w.c,v=0,mode=mode,th=C.clamp_setting(sk,r.set[w.s])}
end
end
for _,list in pairs(p.ins)do
table.sort(list,function(x,y)if x.s~=y.s then return x.s<y.s end return x.c<y.c end)
end
r.plan=p
return p
end
function C.replan(r)
if r==nil then return end
r.plan,r.pubParts,r.pubWires=nil,nil,nil
end
local function di(p,eo)
for _,list in pairs(p.ins)do
for _,e in ipairs(list)do
local v=eo[e.s]or 0
if e.mode==1 then v=v>=e.th and 15 or 0 elseif e.mode==2 then v=0 end
e.v=v
end
end
return p.ins
end
local ce={}
local function T(list,colour,cx)
local best=0
for _,i in ipairs(list or ce)do
if(colour==nil or i.c==colour)and(cx==nil or i.c~=cx)and i.v>best then
best=i.v
end
end
return best
end
local function bV(list)
local n=0
for _,i in ipairs(list or ce)do if i.v>0 then n=n+1 end end
return n
end
local function cf(list,colour)
for _,i in ipairs(list or ce)do if i.c==colour then return true end end
return false
end
function C.walk_order(list)return list end
local R={}
local function bh(at,a,tick,long)
local t=at~=nil and at[a]or nil
return(t~=nil and tick-t<long)and 15 or 0
end
R.lever=function(a,_,_,_,_,_,d5)return(d5.lever~=nil and d5.lever[a])and 15 or 0 end
R.button=function(a,_,_,set,_,_,eY,tick)return bh(eY.pressAt,a,tick,set)end
R.trip=function(a,_,_,_,_,_,eZ,tick)return bh(eZ.tripAt,a,tick,3)end
local function bW(a,d6)
local n=0
for _ in pairs(d6.on~=nil and d6.on[a]or ce)do n=n+1 end
return math.min(15,n)
end
R.plate=function(a,_,_,set,_,_,e_)
local n=bW(a,e_)
return n>=math.max(1,set or 1)and n or 0
end
R.sensor=function(a,_,_,_,_,_,e0)return bW(a,e0)end
R.crank=function(a,_,_,set,_,_,d7)
local c=d7.crank~=nil and d7.crank[a]or 0
return math.floor(15*math.min(c,set)/math.max(1,set)+0.5)
end
R.clock=function(_,list,any,set,m)
if list==nil or any>0 then m.t=(m.t or 0)+1 end
return(((m.t or 0)//set)%2==0)and 15 or 0
end
R.daylight=function(_,_,_,set,_,_,_,tick)
local d8=set*600
return math.max(0,math.floor(15*math.sin((tick%d8)/d8*2*math.pi)+0.5))
end
R["and"]=function(_,list)return(list~=nil and bV(list)==#list)and 15 or 0 end
R["or"]=function(_,_,any)return any>0 and 15 or 0 end
R["not"]=function(_,_,any)return any>0 and 0 or 15 end
R.xor=function(_,list)return(bV(list)%2==1)and 15 or 0 end
R.delay=function(_,_,any,set,m)
local q=m.q
if q==nil then q={}m.q=q end
q[#q+1]=any>0 and 15 or 0
while#q>set do table.remove(q,1)end
return#q>=set and q[1]or 0
end
R.latch=function(a,list,any,set,m)
if(set or 1)>=2 then return R.sequence(a,list,any,set,m)end
if T(list,C.BLUE)>0 then m.on=false
elseif T(list,nil,C.BLUE)>0 then m.on=true end
return m.on and 15 or 0
end
R.toggle=function(_,_,any,_,m)
local now=any>0
if now and not m.last then m.on=not m.on end
m.last=now
return m.on and 15 or 0
end
R.compare=function(_,list,_,set)
local want=cf(list,C.BLUE)and T(list,C.BLUE)or set
local have=T(list,nil,C.BLUE)
return(have>0 and have>=want)and 15 or 0
end
R.counter=function(a,list,_,_,m,ep)
local now=T(list,nil,C.BLUE)>0
local n=ep[a]or 0
if T(list,C.BLUE)>0 then n=0
elseif now and not m.last then n=math.min(15,n+1)end
m.last=now
return n
end
local aZ={1,3,4}
R.sequence=function(_,list,_,set,m)
m.rose=m.rose or{}
if T(list,C.BLUE)>0 then
m.step,m.on=0,false
end
for _,c in ipairs({1,3,4})do
local now=T(list,c)>0
if now and not m.rose[c]then
local want=aZ[(m.step or 0)+1]
if not m.on then
if c==want then
m.step=(m.step or 0)+1
if m.step>=set then m.on=true end
else
m.step=c==aZ[1]and 1 or 0
end
end
end
m.rose[c]=now
end
return m.on and 15 or 0
end
R.pulse=function(_,_,any,_,m)
local v=(m.seen~=nil and m.seen~=any)and 15 or 0
m.seen=any
return v
end
R.window=function(_,_,any,set,_,_,_,tick,_,eq)
return C.window_open(set,eq or set,C.hour_of(tick))and any or 0
end
R.sender=function(a,_,any,_,m,_,_,_,fx)
local now=any>0
if now and not m.last and fx~=nil then fx[#fx+1]={id="sender",a=a}end
m.last=now
return any
end
R.power=function(_,list,any,set,m,_,_,tick)
if set==2 then
local full=C.BATTERY_FULL
m.charge=m.charge or full
return math.floor(15*m.charge/full+0.5)
elseif set==3 then
return C.sun(tick)
end
return(list==nil or any>0)and 15 or 0
end
function C.sun(tick)
local er=((tonumber(tick)or 0)%(24*C.HOUR_TICKS))/C.HOUR_TICKS+6
return math.max(0,math.floor(15*math.sin((er-6)/12*math.pi)+0.5))
end
local function dQ(id)
return function(a,_,any,_,m,es,_,_,et)
local now=any>0
local v=es[a]or 0
if now and not m.last then
v=v%15+1
if et~=nil then et[#et+1]={id=id,a=a}end
end
m.last=now
return v
end
end
for id in pairs(C.FIRES)do R[id]=dQ(id)end
local function c9(_,_,any)return any end
for _,k in ipairs(C.KINDS)do if R[k.id]==nil then R[k.id]=c9 end end
C.RULE=R
function C.brownout(p,dj,d9,tick)
local am,aD=0,{}
for _,a in ipairs(p.order)do
if p.id[a]=="power"then
local kind=p.set[a]
local m=d9[a]
if m==nil then m={}d9[a]=m end
if kind==1 then
if dj[a]==nil or T(dj[a])>0 then am=am+C.SUPPLY[1]end
elseif kind==2 then
m.charge=m.charge or C.BATTERY_FULL
aD[#aD+1]=m
else
am=am+math.floor(C.SUPPLY[3]*C.sun(tick)/15)
end
end
end
local bi=0
for _,m in ipairs(aD)do if m.charge>0 then bi=bi+C.SUPPLY[2]end end
local low,bX,bj={},0,0
local failed=false
for _,a in ipairs(p.order)do
local w=C.WATTS[p.id[a]]
if w~=nil and T(dj[a])>0 then
bX=bX+w
if not failed and bj+w<=am+bi then
bj=bj+w
else
failed=true
low[a]=true
end
end
end
local ap=math.max(0,bj-am)
for _,m in ipairs(aD)do
if ap>0 and m.charge>0 then
m.charge=math.max(0,m.charge-1)
ap=ap-C.SUPPLY[2]
elseif bj<am and m.charge<C.BATTERY_FULL then
m.charge=m.charge+1
end
end
return low,{demand=bX,supply=am+bi}
end
function C.step(r,cg,cy,dl,tick,fu)
cg=cg or{}
cy=cy or{}
dl=dl or{}
local p=C.plan(r)
local ea=di(p,cg)
local out={}
local e1,eu,dR=p.id,p.set,p.set2
local low=nil
if r.energy then low,r.watts=C.brownout(p,ea,cy,tick)else r.watts=nil end
r.low=low
for _,a in ipairs(C.walk_order(p.order))do
local list=ea[a]
local m=cy[a]
if m==nil then m={}cy[a]=m end
local any=T(list)
if low~=nil and low[a]then any=0 end
out[a]=R[e1[a]](a,list,any,eu[a],m,cg,dl,tick,fu,dR[a])
end
return out
end
local ah={texts={},rooms={}}
function C.published()
if gGlobalSyncTable==nil then return ah.rooms end
local moved=false
for k=1,C.SLOTS do
local p,w,s=gGlobalSyncTable[C.PARTS_KEYS[k]],gGlobalSyncTable[C.WIRES_KEYS[k]],
gGlobalSyncTable[C.STATE_KEYS[k]]
local t=ah.texts[k]
if t==nil or t[1]~=p or t[2]~=w or t[3]~=s then
ah.texts[k]={p,w,s}
moved=true
end
end
if not moved then return ah.rooms end
local rooms={}
for k=1,C.SLOTS do
local p,w,s=table.unpack(ah.texts[k])
local room=type(p)=="string"and p:match("^([%w]+)=")or nil
if room~=nil then
local r=C.decode_parts(p:sub(#room+2))
if type(w)=="string"and w:sub(1,#room+1)==room.."="then
C.decode_wires(w:sub(#room+2),r)
end
r.values={}
r.extra=C.decode_extra(nil)
if type(s)=="string"and s:sub(1,#room+1)==room.."="then
r.values=C.decode_state(s:sub(#room+2))
r.extra=C.decode_extra(s:sub(#room+2))
end
r.slot=k
rooms[room]=r
end
end
ah.rooms=rooms
return rooms
end
local cW={kinds={},set={},set2={},wires={},values={},extra=C.decode_extra(nil)}
C.EMPTY=cW
function C.here(room)
if OF.util.is_host()and C.hostRooms~=nil then
local r=C.hostRooms[room or logic.room_here()]
if r~=nil then return r end
end
return C.published()[room or logic.room_here()]or cW
end
function C.value_here(o,r)
r=r or C.here()
return r.values[C.address(o)]or 0
end
C.hostRooms=nil
C.KEEP_PARTS,C.KEEP_WIRES,C.KEEP_INDEX="ap","aw","aurooms"
local function ad()
local r=C.empty_room()
r.values,r.mem,r.tick={},{},0
r.inp={lever={},pressAt={},tripAt={},on={}}
r.starts,r.gone,r.missing={},{},{}
return r
end
C.new_host_room=ad
local aB=C.decode_extra(nil)
function C.extra_of(r)
if r==nil then return aB end
if r.extra~=nil then return r.extra end
local x=r.extraView
if x==nil then x={}r.extraView=x end
x.starts,x.gone,x.low,x.watts=r.starts or aB.starts,r.gone or aB.gone,
r.low or aB.low,r.watts
x.hour=r.hasWindow and C.hour_of(r.tick or 0)or nil
return x
end
C.KEEP_RUN="ar"
C.RUN_KINDS={lever=true,latch=true,toggle=true,counter=true,power=true,crank=true}
function C.encode_run(r)
local out={}
local p=C.plan(r)
for _,a in ipairs(p.order)do
local id,v=p.id[a],nil
if id=="lever"and r.inp.lever[a]then v=1
elseif(id=="latch"or id=="toggle")and r.mem[a]~=nil and r.mem[a].on then v=1
elseif id=="counter"and(r.values[a]or 0)>0 then v=math.min(15,r.values[a])
elseif id=="crank"and r.inp.crank~=nil and(r.inp.crank[a]or 0)>0 then v=math.min(15,r.inp.crank[a])
elseif id=="power"and p.set[a]==2 and r.mem[a]~=nil and r.mem[a].charge~=nil then
v=math.floor(r.mem[a].charge*35/C.BATTERY_FULL)
end
if v~=nil then out[#out+1]=ak(a,2)..ak(v,1)end
end
return table.concat(out)
end
function C.adopt_run(r,text,aS)
local got={}
if type(text)=="string"then
for cX in text:gmatch("%w%w%w")do
local a,v=O(cX:sub(1,2)),O(cX:sub(3,3))
if a~=nil and v~=nil and r.kinds[a]~=nil then got[a]=v end
end
end
local p=C.plan(r)
for _,a in ipairs(p.order)do
local id=p.id[a]
local v=got[a]
if v==nil and aS~=nil and C.RUN_KINDS[id]and id~="power"then
local ch=aS[a]or 0
v=id=="counter"and ch or(ch>0 and 1 or nil)
if id=="crank"then
v=ch>0 and math.floor(ch*C.clamp_setting(r.kinds[a],r.set[a])/15+0.5)or nil
end
end
local m=r.mem[a]or{}
r.mem[a]=m
m.last=true
if v~=nil then
if id=="lever"then r.inp.lever[a]=v>0 r.values[a]=v>0 and 15 or nil
elseif id=="latch"or id=="toggle"then m.on=v>0 r.values[a]=v>0 and 15 or nil
elseif id=="counter"then r.values[a]=math.min(15,v)
elseif id=="crank"then
r.inp.crank=r.inp.crank or{}
r.inp.crank[a]=v
elseif id=="power"then m.charge=math.floor(v*C.BATTERY_FULL/35)end
end
if aS~=nil and aS[a]~=nil and r.values[a]==nil then r.values[a]=aS[a]end
end
return r
end
local function keeps()
return OF.forge~=nil and type(OF.forge.keep_on)=="function"and OF.forge.keep_on()
end
function C.host_rooms()
if C.hostRooms==nil then
C.hostRooms={}
for room,bY in pairs(C.published())do
local r=ad()
for a,k in pairs(bY.kinds)do r.kinds[a],r.set[a],r.set2[a]=k,bY.set[a],(bY.set2 or{})[a]end
for _,w in ipairs(bY.wires)do r.wires[#r.wires+1]={s=w.s,d=w.d,c=w.c}end
r.energy=bY.energy==true
for fv,n in pairs((bY.extra or aB).starts)do r.starts[fv]=n end
C.adopt_run(r,nil,bY.values)
C.hostRooms[room]=r
end
if keeps()then
for room in tostring(OF.util.stored(C.KEEP_INDEX,"")or""):gmatch("[%w]+")do
if C.hostRooms[room]==nil then
local r=ad()
C.decode_parts(OF.util.stored(C.KEEP_PARTS..room,"")or"",r)
C.decode_wires(OF.util.stored(C.KEEP_WIRES..room,"")or"",r)
if next(r.kinds)~=nil then
C.adopt_run(r,OF.util.stored(C.KEEP_RUN..room,"")or"",nil)
C.hostRooms[room]=r
end
end
end
end
end
return C.hostRooms
end
local function P(room,r)
if not keeps()or room==""then return false end
local empty=r==nil or next(r.kinds)==nil
local index,dm={},false
for k in tostring(OF.util.stored(C.KEEP_INDEX,"")or""):gmatch("[%w]+")do
if k==room then dm=true end
if k~=room or not empty then index[#index+1]=k end
end
if not empty and not dm then index[#index+1]=room end
if empty then
OF.util.clear(C.KEEP_PARTS..room)
OF.util.clear(C.KEEP_WIRES..room)
if(OF.util.stored(C.KEEP_RUN..room,"")or"")~=""then OF.util.clear(C.KEEP_RUN..room)end
else
OF.util.store_soon(C.KEEP_PARTS..room,C.encode_parts(r))
OF.util.store_soon(C.KEEP_WIRES..room,C.encode_wires(r))
end
OF.util.store_soon(C.KEEP_INDEX,table.concat(index,","))
return true
end
local function al(i)
local dn=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if dn==nil or not(i==0 or dn.connected)then return nil end
return logic.room_key(dn.currLevelNum,dn.currAreaIndex),dn
end
C.room_of=al
C.keep_room=P
C.RUN_EVERY=150
function C.keep_run(room,r)
if not keeps()or room==""or r==nil or next(r.kinds)==nil then return false end
local text=C.encode_run(r)
if text==(r.runKept or"")then return false end
r.runKept=text
OF.util.store_soon(C.KEEP_RUN..room,text)
return true
end
local function a6(room)
local rooms=C.host_rooms()
local r=rooms[room]
if r==nil then
r=ad()
rooms[room]=r
end
return r
end
local function aE(r,a,kind)
if a==nil or a<=0 or a>255 or C.KINDS[kind]==nil then return false end
r.gone=r.gone or{}
r.missing=r.missing or{}
if r.kinds[a]==nil then
if C.count_parts(r)>=C.MAX_PARTS then return false end
end
local b5=r.gone[a]~=nil
r.gone[a],r.missing[a]=nil,nil
if r.kinds[a]~=kind then
if b5 then C.drop_wires(r,a)end
r.kinds[a]=kind
r.set[a]=C.clamp_setting(kind,nil)
r.set2=r.set2 or{}
r.set2[a]=C.clamp_setting(kind,nil,2)
r.mem[a]=nil
r.values[a]=nil
C.replan(r)
elseif b5 then
C.replan(r)
end
return true
end
C.learn=aE
local function b6(r)
if r.extra~=nil then return r.extra.gone end
return r.gone or{}
end
function C.count_parts(r)
local n=0
local ev=b6(r)
for a in pairs(r.kinds)do if not ev[a]then n=n+1 end end
return n
end
function C.count_wires(r)
local n=0
local dp=b6(r)
for _,w in ipairs(r.wires)do
if not dp[w.s]and not dp[w.d]then n=n+1 end
end
return n
end
function C.drop_wires(r,a)
local kept,cM={},0
for _,w in ipairs(r.wires)do
if w.s==a or w.d==a then cM=cM+1 else kept[#kept+1]=w end
end
r.wires=kept
return cM
end
C.GONE_REST=1800
function C.forget_part(r,a)
C.drop_wires(r,a)
r.kinds[a],r.set[a],r.mem[a],r.values[a]=nil,nil,nil,nil
if r.set2~=nil then r.set2[a]=nil end
if r.gone~=nil then r.gone[a]=nil end
if r.missing~=nil then r.missing[a]=nil end
r.inp.lever[a],r.inp.pressAt[a],r.inp.tripAt[a],r.inp.on[a]=nil,nil,nil,nil
if r.inp.crank~=nil then r.inp.crank[a]=nil end
C.replan(r)
end
function C.host_report(bk,text)
if not OF.util.is_host()then return false,"Only the host."end
if type(text)~="string"then return false end
local what,a,kind,thing=text:match("^c:(%a+):(%d+):(%d+):?(%d*)$")
a,kind=tonumber(a),tonumber(kind)
thing=tonumber(thing or"")
if what==nil or a==nil or C.KINDS[kind]==nil then return false end
local id=C.KINDS[kind].id
if not C.REPORTED[id]then return false end
bk=math.floor(tonumber(bk)or 0)
if OF.groups.plays(bk)then
return false,"Not inside a round"
end
local room,e2=al(bk)
if room==nil or room==""then return false end
local r=a6(room)
if not aE(r,a,kind)then return false,"That is as many parts as one level runs."end
local e3=e2~=nil and e2.globalIndex or bk
if what=="y"and id=="lever"then
r.inp.lever[a]=not r.inp.lever[a]
elseif what=="y"and id=="crank"then
local da=C.clamp_setting(kind,r.set[a])
r.inp.crank=r.inp.crank or{}
local c=(r.inp.crank[a]or 0)+1
if c>da then c=0 end
r.inp.crank[a]=c
elseif what=="y"and id=="button"then
local on=C.clamp_setting(kind,r.set[a])
local rest=C.clamp_setting(kind,(r.set2 or C.EMPTY.set2)[a],2)
local dq=r.inp.pressAt[a]
if dq==nil or r.tick-dq>=on+rest then r.inp.pressAt[a]=r.tick end
elseif what=="t"and id=="trip"then
r.inp.tripAt[a]=r.tick
elseif(what=="on"or what=="off")and(id=="plate"or id=="sensor")then
local set=r.inp.on[a]or{}
r.inp.on[a]=set
if thing~=nil then
set["o"..thing]=what=="on"and e3 or nil
else
set[e3]=what=="on"or nil
end
else
return false
end
return true
end
function C.host_tool(cY,op,arg)
if not OF.util.is_host()then return false,"Only the host."end
if op=="lease"then return C.host_lease(cY)>0 end
local room=al(math.floor(tonumber(cY)or 0))
if room==nil or room==""then return false,"Not in a level yet."end
local r=a6(room)
C.replan(r)
arg=type(arg)=="string"and arg or""
if op=="wire"then
local s,ew,d,dk,c=arg:match("^(%w%w)(%w)(%w%w)(%w)(%w)$")
s,ew,d,dk,c=O(s or""),O(ew or""),O(d or""),O(dk or""),O(c or"")
if s==nil or d==nil or s==d or C.COLOURS[c]==nil then return false,"That wire is not one I know."end
if not aE(r,s,ew)or not aE(r,d,dk)then return false,"That is as many parts as one level runs."end
for i,w in ipairs(r.wires)do
if w.s==s and w.d==d then
if w.c==c then
table.remove(r.wires,i)
P(room,r)
return true,"Wire taken away."
end
w.c=c
P(room,r)
return true,"Wire recoloured."
end
end
if#r.wires>=C.MAX_WIRES then
for _,ga in ipairs(N(r.gone or{}))do C.forget_part(r,ga)end
end
if#r.wires>=C.MAX_WIRES then return false,"That is as many wires as one level holds."end
r.wires[#r.wires+1]={s=s,d=d,c=c}
P(room,r)
return true,"Wired."
elseif op=="cut"then
local a,k=arg:match("^(%w%w)(%w)$")
a,k=O(a or""),O(k or"")
if a==nil then return false end
local kept,ci={},0
for _,w in ipairs(r.wires)do
if w.s==a or w.d==a then ci=ci+1 else kept[#kept+1]=w end
end
r.wires=kept
P(room,r)
return ci>0,ci>0 and"Its wires are taken away."or"It has no wires."
elseif op=="tune"then
local a,k,v=arg:match("^(%w%w)(%w)(%w)$")
a,k,v=O(a or""),O(k or""),O(v or"")
if a==nil or C.setting_spec(k)==nil then return false,"That part has nothing to set."end
if not aE(r,a,k)then return false,"That is as many parts as one level runs."end
r.set[a]=C.clamp_setting(k,v)
r.mem[a]=nil
P(room,r)
return true
elseif op=="tune2"then
local a,k,v=arg:match("^(%w%w)(%w)(%w)$")
a,k,v=O(a or""),O(k or""),O(v or"")
if a==nil or C.setting2_spec(k)==nil then return false,"That part has no second setting."end
if not aE(r,a,k)then return false,"That is as many parts as one level runs."end
r.set2[a]=C.clamp_setting(k,v,2)
P(room,r)
return true
elseif op=="learn"then
local a,k=arg:match("^(%w%w)(%w)$")
a,k=O(a or""),O(k or"")
if a==nil or C.KINDS[k]==nil then return false end
if r.kinds[a]==k then return true end
local ok=aE(r,a,k)
if ok then P(room,r)end
return ok,not ok and"That is as many parts as one level runs."or nil
elseif op=="gone"or op=="back"then
local a,k=arg:match("^(%w%w)(%w)$")
a,k=O(a or""),O(k or"")
if a==nil or r.kinds[a]==nil then return false end
if op=="back"then return aE(r,a,k or r.kinds[a])end
r.gone[a]=C.hostFrame
return true
elseif op=="energy"then
r.energy=arg=="1"
r.low,r.watts=nil,nil
P(room,r)
return true,r.energy and"Energy mode on here: outputs need power sources."or"Energy mode off here."
elseif op=="clear"then
C.host_rooms()[room]=nil
P(room,nil)
C.host_publish()
return true
end
return false
end
function C.snapshot(room)
local r=C.host_rooms()[room or logic.room_here()]
if r==nil or next(r.kinds)==nil then return nil end
return C.encode_parts(r).."/"..C.encode_wires(r).."/"..C.encode_run(r)
end
function C.restore_snapshot(text,room)
if not OF.util.is_host()or type(text)~="string"or text==""then return 0 end
room=room or logic.room_here()
if room==nil or room==""then return 0 end
local have=C.host_rooms()[room]
if have~=nil and#have.wires>0 then return 0 end
local parts,wires,run=text:match("^([^/]*)/([^/]*)/?([^/]*)$")
if parts==nil then return 0 end
local r=a6(room)
C.decode_parts(parts,r)
r.wires={}
C.decode_wires(wires,r)
C.replan(r)
C.adopt_run(r,run,nil)
P(room,r)
local n=0
for _ in pairs(r.kinds)do n=n+1 end
return n
end
local function dr(r,room,here)
for _,set in pairs(r.inp.on)do
for e4,by in pairs(set)do
local who=by==true and e4 or by
if here[who]~=room then set[e4]=nil end
end
end
end
C.written={}
C.stateAt={}
C.STATE_GAP=6
function C.host_publish(present,full)
local rooms=C.host_rooms()
local a7=logic.room_here()
if present==nil then
present={}
for i=0,(MAX_PLAYERS or 16)-1 do
local room=al(i)
if room~=nil then present[room]=true end
end
full=true
end
local keys={}
for room in pairs(present)do
if rooms[room]~=nil and next(rooms[room].kinds)~=nil then keys[#keys+1]=room end
end
table.sort(keys,function(x,y)
if(x==a7)~=(y==a7)then return x==a7 end
return x<y
end)
local written=0
local function put(key,text,bL)
text=text or""
if(C.written[key]or"")==text and not full then return end
if bL and not full and C.hostFrame-(C.stateAt[key]or-1000)<C.STATE_GAP then return end
if bL then C.stateAt[key]=C.hostFrame end
local now=gGlobalSyncTable~=nil and gGlobalSyncTable[key]or nil
C.written[key]=text~=""and text or nil
if(now or"")~=text then
OF.util.publish(key,text)
written=written+1
end
end
for k=1,C.SLOTS do
local room=keys[k]
local p,w,dt=nil,nil,nil
if room~=nil then
local r=rooms[room]
if r.pubParts==nil then
r.pubParts=room.."="..C.encode_parts(r)
r.pubWires=room.."="..C.encode_wires(r)
end
local function cap(text,du)
if#text<=250 then return text end
local n=math.floor((250-du)/5)
return text:sub(1,du+n*5)
end
p,w=cap(r.pubParts,#room+1+2),cap(r.pubWires,#room+1)
dt=room.."="..C.encode_state(r.values,C.plan(r).order)
dt=dt..C.encode_extra(r,C.STATE_MOST-#dt)
end
put(C.PARTS_KEYS[k],p)
put(C.WIRES_KEYS[k],w)
put(C.STATE_KEYS[k],dt,true)
end
return written
end
C.hostFrame=0
function C.host_frame()
if not OF.util.is_host()or C.hostRooms==nil then return 0 end
if next(C.hostRooms)==nil and next(C.written)==nil then return 0 end
C.hostFrame=C.hostFrame+1
if C.hostFrame%C.TICK_FRAMES~=0 then return 0 end
local here={}
for i=0,(MAX_PLAYERS or 16)-1 do
local room,e5=al(i)
if room~=nil then here[e5~=nil and e5.globalIndex or i]=room end
end
local present={}
for _,room in pairs(here)do present[room]=true end
local bC=0
for _,room in ipairs(N(C.hostRooms))do
local r=C.hostRooms[room]
if present[room]and next(r.kinds)~=nil then
dr(r,room,here)
r.tick=r.tick+1
local e6={}
r.values=C.step(r,r.values,r.mem,r.inp,r.tick,e6)
for _,f in ipairs(e6)do
if f.id=="onoff"and OF.util.asks(OF.spawner,"host_onoff")then
pcall(OF.spawner.host_onoff,C.clamp_setting(r.kinds[f.a],r.set[f.a])-1)
elseif f.id=="sender"then
local e7=C.clamp_setting(r.kinds[f.a],r.set[f.a])
r.starts[e7]=(r.starts[e7]or 0)%35+1
end
end
bC=bC+1
if C.hostFrame%C.RUN_EVERY==0 then C.keep_run(room,r)end
end
if C.hostFrame%30==0 then C.host_tidy(room,r,present[room])end
end
C.host_publish(present,C.hostFrame%30==0)
return bC
end
function C.host_tidy(room,r,db)
local changed=false
for _,a in ipairs(N(r.gone or{}))do
if C.hostFrame-r.gone[a]>=C.GONE_REST then
C.forget_part(r,a)
changed=true
end
end
local e8=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if db and room==logic.room_here()and e8~=nil and e8.currAreaSyncValid~=false then
local up=C.standing_here()
r.missing=r.missing or{}
for _,a in ipairs(N(r.kinds))do
if up[a]or(r.gone~=nil and r.gone[a]~=nil)then
r.missing[a]=nil
else
r.missing[a]=(r.missing[a]or 0)+30
if r.missing[a]>=C.GONE_REST then
C.forget_part(r,a)
changed=true
end
end
end
end
if changed then P(room,r)end
return changed
end
function C.forget_room(room)
if not OF.util.is_host()or type(room)~="string"then return false end
local had=C.host_rooms()[room]~=nil
C.hostRooms[room]=nil
P(room,nil)
C.host_publish()
return had
end
function C.forget_all()
if not OF.util.is_host()then return 0 end
local n=0
for _,room in ipairs(N(C.host_rooms()))do
if C.forget_room(room)then n=n+1 end
end
for k in tostring(OF.util.stored(C.KEEP_INDEX,"")or""):gmatch("[%w]+")do P(k,nil)end
C.hostRooms={}
C.host_publish()
return n
end
function C.report(what,o,thing)
local kind=C.kind_of(o)
if kind==nil then return false end
local text="c:"..what..":"..C.address(o)..":"..kind
if thing~=nil then text=text..":"..math.floor(thing)end
if OF.util.is_host()then return C.host_report(0,text)end
if OF.util.asks(OF.net,"host_does")then return OF.net.host_does(logic.ACTION,text,nil,"")end
return false
end
function C.ask_tool(op,arg)
if OF.util.is_host()then return C.host_tool(0,op,arg)end
if OF.util.asks(OF.net,"host_does")then return OF.net.host_does(logic.ACTION,"circuit",op,arg or"")end
return false,"No host to ask yet - try again in a second."
end
C.LEASE_KEY="ofAuLease"
C.LEASE_N=4
C.LEASE_LOW=128
C.LEASE_REST=90
local function bM()
return type(get_global_timer)=="function"and math.floor(tonumber(get_global_timer())or 0)or 0
end
function C.parse_lease(text)
if type(text)~="string"then return nil end
local room,list=text:match("^(.-)=(%w*)$")
if room==nil or room==""then return nil end
local out={}
for two in list:gmatch("%w%w")do
local a=O(two)
if a~=nil and a>=C.LEASE_LOW and a<=255 then out[#out+1]=a end
end
return room,out
end
local function ae()
local used={}
if OF.spawner~=nil and OF.spawner.LOGIC~=nil and obj_get_first_with_behavior_id~=nil then
local o=obj_get_first_with_behavior_id(OF.spawner.LOGIC)
while o~=nil do
if o.activeFlags~=0 and C.kind_of(o)~=nil then used[C.address(o)]=true end
o=obj_get_next_with_same_behavior_id(o)
end
end
return used
end
C.standing_here=ae
local function a8(room)
local dv={}
for i=1,(MAX_PLAYERS or 16)-1 do
local e9=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[i]or nil
if e9~=nil and e9.connected and row~=nil then
local r,list=C.parse_lease(row[C.LEASE_KEY])
if r==room then for _,a in ipairs(list)do dv[a]=true end end
end
end
return dv
end
C.leases={}
function C.host_lease(bl)
if not OF.util.is_host()then return 0 end
bl=math.floor(tonumber(bl)or 0)
local room,fa=al(bl)
if room==nil or room==""then return 0 end
local ex=fa~=nil and fa.globalIndex or bl
local now=bM()
local aM=C.leases[room]or{held={},rest={}}
C.leases[room]=aM
for _,a in ipairs(aM.held[ex]or{})do aM.rest[a]=now end
aM.held[ex]=nil
local bZ={}
for a in pairs((C.host_rooms()[room]or{}).kinds or{})do bZ[a]=true end
if room==logic.room_here()then for a in pairs(ae())do bZ[a]=true end end
for other,list in pairs(aM.held)do
local cZ=false
for i=0,(MAX_PLAYERS or 16)-1 do
local r2,eb=al(i)
if r2==room and eb~=nil and eb.globalIndex==other then cZ=true end
end
if cZ then for _,a in ipairs(list)do bZ[a]=true end else aM.held[other]=nil end
end
for a,at in pairs(aM.rest)do
if now-at<C.LEASE_REST then bZ[a]=true else aM.rest[a]=nil end
end
local list,text={},""
for a=C.LEASE_LOW,255 do
if#list>=C.LEASE_N then break end
if not bZ[a]then list[#list+1]=a text=text..ak(a,2)end
end
aM.held[ex]=list
OF.util.publish_row(bl,C.LEASE_KEY,room.."="..text)
return#list
end
C.leaseAsked=-1000
function C.ask_lease()
if OF.util.is_host()then return C.host_lease(0)>0 end
local now=bM()
if now-C.leaseAsked<15 then return false end
C.leaseAsked=now
return C.ask_tool("lease","")
end
function C.free_address(wanted,cz)
local room=logic.room_here()
local used=ae()
local others=a8(room)
wanted=math.floor(tonumber(wanted)or 0)
if wanted>0 and wanted<=255 and(cz or not used[wanted])and not others[wanted]then return wanted end
for a in pairs(C.here().kinds)do used[a]=true end
local function bn()
local mine=gPlayerSyncTable~=nil and gPlayerSyncTable[0]or nil
local r,list=C.parse_lease(mine~=nil and mine[C.LEASE_KEY]or nil)
if r~=room then return nil,0 end
local pick,left=nil,0
for _,a in ipairs(list)do
if not used[a]and not others[a]then
if pick==nil then pick=a else left=left+1 end
end
end
return pick,left
end
local a,left=bn()
if a==nil and OF.util.is_host()then
C.ask_lease()
a,left=bn()
end
if a~=nil then
if left<2 and not OF.util.is_host()then C.ask_lease()end
return a
end
C.ask_lease()
local fc=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local class=(fc~=nil and fc.globalIndex or 0)%16
for b=1,C.LEASE_LOW-1 do
if b%16==class and not used[b]and not others[b]then return b end
end
return 0
end
end
do
local C=circuit
local ao=C.b36
local function a9()
return OF.groups.plays(0)==true
end
local aN={}
function C.model(geo)
if aN[geo]~=nil then return aN[geo]or nil end
aN[geo]=false
local get=(OF.shadowed~=nil and OF.shadowed.smlua_model_util_get_id)or rawget(_G,"smlua_model_util_get_id")
if type(get)~="function"then return nil end
local ok,id=pcall(get,geo)
if not ok or type(id)~="number"or(E_MODEL_ERROR_MODEL~=nil and id==E_MODEL_ERROR_MODEL)then return nil end
aN[geo]=id
return id
end
local bo={}
function C.collision(name)
if bo[name]~=nil then return bo[name]or nil end
bo[name]=false
local get=rawget(_G,"smlua_collision_util_get")
if type(get)~="function"then return nil end
local ok,col=pcall(get,name)
if not ok or col==nil then return nil end
bo[name]=col
return col
end
C.LOOKS={
lever={body="of_au_lever_geo",col="of_au_base_col",piece="of_au_lever_arm_geo"},
button={body="of_au_button_geo",col="of_au_base_col",piece="of_au_button_cap_geo"},
plate={body="of_au_plate_geo",col="of_au_plate_col",lit="of_au_plate_on_geo"},
trip={body="of_au_trip_geo",col="of_au_base_col",lit="of_au_trip_on_geo"},
clock={body="of_au_clock_geo",col="of_au_base_col",piece="of_au_clock_hand_geo"},
sensor={body="of_au_sensor_geo",col="of_au_base_col",lit="of_au_sensor_on_geo"},
daylight={body="of_au_daylight_geo",col="of_au_base_col",lit="of_au_daylight_on_geo"},
lamp={body="of_au_lamp_geo",col="of_au_base_col",lit="of_au_lamp_on_geo"},
gate={body="of_au_gate_geo",col="of_au_base_col",piece="of_au_gate_leaf_geo",pieceCol="of_au_gate_leaf_col"},
piston={body="of_au_piston_geo",col="of_au_cube_col",piece="of_au_piston_head_geo",pieceCol="of_au_head_col",
rod="of_au_piston_rod_geo"},
sticky={body="of_au_piston_geo",col="of_au_cube_col",piece="of_au_sticky_head_geo",pieceCol="of_au_head_col",
rod="of_au_piston_rod_geo"},
dispense={body="of_au_dispense_geo",col="of_au_cube_col"},
tone={body="of_au_tone_geo",col="of_au_cube_col",lit="of_au_tone_on_geo"},
onoff={body="of_au_onoff_geo",col="of_au_base_col",lit="of_au_onoff_on_geo"},
belt={body="of_au_belt_geo",col="of_au_belt_col",lit="of_au_belt_on_geo"},
booster={body="of_au_booster_geo",col="of_au_plate_col",lit="of_au_booster_on_geo"},
sender={body="of_au_sender_geo",col="of_au_base_col",lit="of_au_sender_on_geo"},
receiver={body="of_au_receiver_geo",col="of_au_base_col",lit="of_au_receiver_on_geo"},
actuator={body="of_au_actuator_geo",col="of_au_plate_col",lit="of_au_actuator_on_geo"},
fence={body="of_au_fence_geo",col="of_au_base_col",lit="of_au_fence_on_geo"},
blade={body="of_au_blade_geo",col="of_au_base_col",piece="of_au_blade_disc_geo"},
dart={body="of_au_dart_geo",col="of_au_cube_col",lit="of_au_dart_on_geo"},
power={body="of_au_power_geo",col="of_au_cube_col",lit="of_au_power_on_geo"},
crank={body="of_au_crank_geo",col="of_au_base_col",piece="of_au_crank_handle_geo"},
}
C.PLATE_TEAM={body="of_au_plate2_geo",lit="of_au_plate2_on_geo"}
for _,k in ipairs(C.KINDS)do
if k.fam=="logic"then
C.LOOKS[k.id]={body="of_au_chip_"..k.id.."_geo",col="of_au_base_col",
lit="of_au_chip_"..k.id.."_on_geo"}
end
end
C.STAND_IN=E_MODEL_PURPLE_SWITCH
local function bD(o)
local kind=C.kind_of(o)
if kind==nil then return nil,nil end
return C.LOOKS[C.KINDS[kind].id],C.KINDS[kind].id
end
C.look_of=bD
local function wear(o,geo)
local id=geo~=nil and C.model(geo)or nil
if id==nil then return false end
if not OF.util.asks(OF.slots,"set_model")then return false end
OF.slots.set_model(o,id)
return true
end
local bE=setmetatable({},{__mode="k"})
local cj=setmetatable({},{__mode="k"})
local aO=setmetatable({},{__mode="k"})
local bN=setmetatable({},{__mode="k"})
local ck={along=0,up=0,turn=0,pitch=0}
local function part(o)
local t=bN[o]
if t==nil then t={}bN[o]=t end
return t
end
local function cl(o)
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oCollisionDistance=1200
o.oDrawingDistance=20000
end
local function cm(o)
local p=o.parentObj
if p==nil or p==o or p.activeFlags==0 then
obj_mark_for_deletion(o)
return
end
local yaw=math.floor(tonumber(p.oFaceAngleYaw)or 0)
local s,c=sins(yaw),coss(yaw)
local t=aO[o]or ck
if bE[p]~=o and cj[p]~=o then
obj_mark_for_deletion(o)
return
end
o.oPosX=p.oPosX+s*t.along
o.oPosY=p.oPosY+t.up
o.oPosZ=p.oPosZ+c*t.along
o.oFaceAngleYaw=yaw+t.turn
o.oFaceAnglePitch=t.pitch
o.oFaceAngleRoll=0
if t.stretch~=nil then
local k=t.stretch>0.01 and t.stretch or 0.001
o.header.gfx.scale.x,o.header.gfx.scale.y,o.header.gfx.scale.z=k>0.001 and 1 or k,k>0.001 and 1 or k,k
end
if o.collisionData~=nil and type(load_object_collision_model)=="function"then
load_object_collision_model()
end
end
do
local hb=(OF.shadowed~=nil and OF.shadowed.hook_behavior)or rawget(_G,"hook_behavior")
if type(hb)=="function"then
local ok,id=pcall(hb,nil,OBJ_LIST_SURFACE or 9,false,cl,cm,"of auto piece")
if ok then C.PIECE_BHV=id end
end
end
local function ps(o)
local t=aO[o]
if t==nil then t={along=0,up=0,turn=0,pitch=0}aO[o]=t end
return t
end
local aG,aP=nil,nil
local function b3(c)
c.parentObj=aG
if aP~=nil then c.collisionData=C.collision(aP)end
end
local function a_(p,geo,col)
local id=C.model(geo)
if id==nil or C.PIECE_BHV==nil or not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
aG,aP=p,col
local child=OF.slots.spawn_non_sync(C.PIECE_BHV,id,p.oPosX,p.oPosY,p.oPosZ,b3)
if OF.util.asks(OF.slots,"keep_through_round")then OF.slots.keep_through_round(child)end
aG,aP=nil,nil
return child
end
local function cN(p,look)
local child=bE[p]
if child~=nil and child.activeFlags~=0 then return child end
if look==nil or look.piece==nil then return nil end
child=a_(p,look.piece,look.pieceCol)
bE[p]=child
return child
end
function C.ghost_look(entry)
if entry==nil then return nil end
local S=OF.spawner
local v=S~=nil and type(S.chosen)=="function"and S.chosen(entry)or nil
local id=v~=nil and v.kind or(entry.ghostKinds~=nil and entry.ghostKinds[1]~=nil and entry.ghostKinds[1].kind)or nil
local look=id~=nil and C.LOOKS[id]or nil
local parts={}
if look~=nil and look.piece~=nil then
local geo=look.piece
parts[1]={model=function()return C.model(geo)end}
end
return{parts=parts}
end
local function dw(p,look)
local child=cj[p]
if child~=nil and child.activeFlags~=0 then return child end
if look==nil or look.rod==nil then return nil end
child=a_(p,look.rod,nil)
cj[p]=child
return child
end
local cA,b7=-1,nil
local function ag()
local now=J()
if now~=cA then
cA,b7=now,C.here()
end
return b7
end
C.room_now=ag
local bp=setmetatable({},{__mode="k"})
local bO=setmetatable({},{__mode="k"})
local bP=setmetatable({},{__mode="k"})
local function b_(now,cn,step)
if now<cn then return math.min(cn,now+step)end
if now>cn then return math.max(cn,now-step)end
return now
end
local function a0()
return gMarioStates~=nil and gMarioStates[0]or nil
end
local function aF(m,o,top)
if m==nil or m.pos==nil then return false end
if m.floor~=nil and m.floor.object==o then return true end
local yaw=math.floor(tonumber(o.oFaceAngleYaw)or 0)
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
local half=C.CELL*0.5
local s,c=sins(yaw),coss(yaw)
local lx,lz=dx*c-dz*s,dx*s+dz*c
local fd=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
return not fd and math.abs(lx)<=half and math.abs(lz)<=half
and m.pos.y>=o.oPosY-10 and m.pos.y<=o.oPosY+top+30
end
C.stands_on=aF
local function edge(o,now)
local was=bp[o]
bp[o]=now
if was==nil then
if now then C.report("on",o)end
return
end
if now~=was then C.report(now and"on"or"off",o)end
end
function C.beam(o,cells)
local yaw=math.floor(tonumber(o.oFaceAngleYaw)or 0)
local ec=cells*C.CELL
return o.oPosX+sins(yaw)*100,o.oPosY+70,o.oPosZ+coss(yaw)*100,
o.oPosX+sins(yaw)*(100+ec),o.oPosY+70,o.oPosZ+coss(yaw)*(100+ec)
end
local function a1(m,o,cells)
if m==nil then return false end
local x0,y0,z0,x1,_,z1=C.beam(o,cells)
local dx,dz=x1-x0,z1-z0
local dA=dx*dx+dz*dz
if dA<=0 then return false end
local t=((m.pos.x-x0)*dx+(m.pos.z-z0)*dz)/dA
if t<0 or t>1 then return false end
local fe,ff=x0+dx*t-m.pos.x,z0+dz*t-m.pos.z
return fe*fe+ff*ff<=50*50 and m.pos.y<=y0+40 and m.pos.y+160>=y0
end
C.across_beam=a1
function C.play_note(o,n)
n=math.max(1,math.min(16,math.floor(n or 1)))
local base=SOUND_MENU_COLLECT_RED_COIN
if base==nil then return false end
local bits=base+(((n-1)%8)<<16)
local at=o~=nil and o.header~=nil and o.header.gfx.cameraToObject or nil
if n>8 and type(play_sound_with_freq_scale)=="function"and at~=nil then
pcall(play_sound_with_freq_scale,bits,at,2.0)
elseif type(play_sound)=="function"and at~=nil then
pcall(play_sound,bits,at)
end
return true
end
C.DISPENSE_ITEMS={
{name="a coin",bhv="id_bhvMovingYellowCoin",model="E_MODEL_YELLOW_COIN"},
{name="a blue coin",bhv="id_bhvMovingBlueCoin",model="E_MODEL_BLUE_COIN"},
{name="a shell",bhv="id_bhvKoopaShell",model="E_MODEL_KOOPA_SHELL"},
}
function C.item_of(o)
local dB=((math.floor(tonumber(o.oBehParams)or 0)>>8)&0xFF)+1
return C.DISPENSE_ITEMS[dB]~=nil and dB or 1
end
local aH=0
local function bF(c)
c.oMoveAngleYaw=aH
c.oForwardVel=18
c.oVelY=28
end
function C.dispense(o)
local dC=C.DISPENSE_ITEMS[C.item_of(o)]
local bhv,model=rawget(_G,dC.bhv),rawget(_G,dC.model)
if bhv==nil or model==nil or not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
local yaw=math.floor(tonumber(o.oFaceAngleYaw)or 0)
aH=yaw
local dD=OF.slots.spawn_non_sync(bhv,model,o.oPosX+sins(yaw)*130,o.oPosY+100,
o.oPosZ+coss(yaw)*130,bF)
aH=0
if type(play_sound)=="function"and o.header~=nil and SOUND_GENERAL_BOX_LANDING~=nil then
pcall(play_sound,SOUND_GENERAL_BOX_LANDING,o.header.gfx.cameraToObject)
end
return dD
end
local function b4(o,m,out,ey)
if m==nil or m.pos==nil then return false end
local yaw=math.floor(tonumber(o.oFaceAngleYaw)or 0)
local s,c=sins(yaw),coss(yaw)
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
local co=dx*s+dz*c
local ez=dx*c-dz*s
local face=C.HEAD_REST+40+out
if math.abs(ez)>110 or m.pos.y>o.oPosY+200 or m.pos.y+150<o.oPosY then return false end
if ey>0 and co>60 and co<face+40 then
local dE=face+45-co
m.pos.x,m.pos.z=m.pos.x+s*dE,m.pos.z+c*dE
m.forwardVel=math.max(m.forwardVel or 0,0)
m.vel.x,m.vel.z=s*30,c*30
return true
end
return false
end
function C.takes_player(bq)
if bq==4 then return false end
if bq==2 or bq==3 then
local eA=OF.util.asks(OF.teams,"of")and OF.teams.of(0)or""
return eA==(bq==2 and"red"or"blue")
end
return true
end
function C.takes_things(cB)return cB==4 or cB==5 end
C.THING_LISTS={"OBJ_LIST_PUSHABLE","OBJ_LIST_GENACTOR","OBJ_LIST_DESTRUCTIVE"}
C.THING_BHVS={"id_bhvPushableMetalBox","id_bhvBreakableBoxSmall"}
C.THING_EVERY=6
local function br(fn)
local first,cC=rawget(_G,"obj_get_first"),rawget(_G,"obj_get_next")
if first~=nil and cC~=nil then
for _,name in ipairs(C.THING_LISTS)do
local list=rawget(_G,name)
if list~=nil then
local t,guard=first(list),0
while t~=nil and guard<300 do
if t.activeFlags~=0 and(tonumber(t.oSyncID)or 0)>0 then fn(t)end
t=cC(t)
guard=guard+1
end
end
end
end
local cD,c_=rawget(_G,"obj_get_first_with_behavior_id"),rawget(_G,"obj_get_next_with_same_behavior_id")
if cD~=nil and c_~=nil then
for _,name in ipairs(C.THING_BHVS)do
local id=rawget(_G,name)
if id~=nil then
local t,guard=cD(id),0
while t~=nil and guard<300 do
if t.activeFlags~=0 and(tonumber(t.oSyncID)or 0)>0 then fn(t)end
t=c_(t)
guard=guard+1
end
end
end
end
end
C.each_thing=br
function C.thing_on(id,o,t,set)
local dx,dy,dz=t.oPosX-o.oPosX,t.oPosY-o.oPosY,t.oPosZ-o.oPosZ
if id=="plate"then
local half=C.CELL*0.5+30
return math.abs(dx)<=half and math.abs(dz)<=half and dy>=-20 and dy<=C.PLATE_TOP+60
elseif id=="sensor"then
local cp=set*C.CELL
return dx*dx+dz*dz<=cp*cp and math.abs(dy)<=cp
elseif id=="trip"then
local eB={pos={x=t.oPosX,y=t.oPosY,z=t.oPosZ}}
return C.across_beam(eB,o,set)
end
return false
end
local bs=setmetatable({},{__mode="k"})
function C.things_frame(o,id,set)
local now={}
br(function(t)
if C.thing_on(id,o,t,set)then now[math.floor(t.oSyncID)]=true end
end)
local was=bs[o]or{}
for ed in pairs(now)do
if not was[ed]then
if id=="trip"then C.report("t",o)else C.report("on",o,ed)end
end
end
if id~="trip"then
for ee in pairs(was)do if not now[ee]then C.report("off",o,ee)end end
end
bs[o]=now
return now
end
C.MOVER_LISTS={"OBJ_LIST_GENACTOR","OBJ_LIST_PUSHABLE","OBJ_LIST_DESTRUCTIVE","OBJ_LIST_LEVEL"}
C.ITEM_INTERACT={"INTERACT_COIN","INTERACT_GRABBABLE","INTERACT_WATER_RING","INTERACT_CAP"}
function C.movable_thing(t)
if t==nil or t.activeFlags==0 or t.oHeldState~=nil and t.oHeldState~=0 then return false end
if OF.util.asks(OF.forgeplay,"in_pipe")and OF.forgeplay.in_pipe(t)then return false end
if C.unmovable(t)then return false end
local id=tonumber(t.oSyncID)or 0
if id>0 and OF.util.optional("sync_object_is_owned_locally",false,id)~=true then return false end
return true
end
local bt,aa=-1,{}
function C.movers()
local now=J()
if bt==now then return aa end
bt=now
for i=#aa,1,-1 do aa[i]=nil end
local first,cE=rawget(_G,"obj_get_first"),rawget(_G,"obj_get_next")
if first==nil or cE==nil then return aa end
for fg,name in ipairs(C.MOVER_LISTS)do
local list=rawget(_G,name)
local t,guard=list~=nil and first(list)or nil,0
while t~=nil and guard<400 do
local keep=true
if fg==4 then
keep=false
local it=tonumber(t.oInteractType)or 0
for _,n in ipairs(C.ITEM_INTERACT)do
local f=rawget(_G,n)
if f~=nil and OF.util.has_flag(it,f)then keep=true break end
end
elseif fg==1 then
keep=(tonumber(t.oInteractType)or 0)~=0
end
if keep and C.movable_thing(t)then aa[#aa+1]=t end
t=cE(t)
guard=guard+1
end
end
return aa
end
function C.nudge(t,dx,dz)
if OF.util.asks(OF.spawner,"wake")then OF.spawner.wake(t)end
t.oPosX,t.oPosZ=t.oPosX+dx,t.oPosZ+dz
t.oHomeX,t.oHomeZ=(t.oHomeX or t.oPosX)+dx,(t.oHomeZ or t.oPosZ)+dz
if t.header~=nil and t.header.gfx~=nil then
t.header.gfx.pos.x,t.header.gfx.pos.z=t.oPosX,t.oPosZ
end
end
local function aQ(o,x,y,z)
local yaw=math.floor(tonumber(o.oFaceAngleYaw)or 0)
local s,c=sins(yaw),coss(yaw)
local dx,dz=x-o.oPosX,z-o.oPosZ
return dx*c-dz*s,dx*s+dz*c,y-o.oPosY,s,c
end
C.part_local=aQ
function C.belt_things(o,set)
local speed=4+set*3
local half=C.CELL*0.5
local n=0
for _,t in ipairs(C.movers())do
local eC,dS,up,s,c=aQ(o,t.oPosX,t.oPosY,t.oPosZ)
if math.abs(eC)<=half and math.abs(dS)<=half and up>=C.BELT_TOP-30 and up<=C.BELT_TOP+40 then
C.nudge(t,s*speed,c*speed)
n=n+1
end
end
return n
end
function C.piston_things(o,out)
local face=C.HEAD_REST+40+out
local n=0
for _,t in ipairs(C.movers())do
local eD,cq,up,s,c=aQ(o,t.oPosX,t.oPosY,t.oPosZ)
if math.abs(eD)<=110 and up>-150 and up<C.CELL and cq>40 and cq<face+40 then
local dF=face+45-cq
C.nudge(t,s*dF,c*dF)
if t.oForwardVel~=nil then t.oForwardVel=0 end
n=n+1
end
end
return n
end
C.MOVABLE_LISTS={"OBJ_LIST_SURFACE"}
function C.movable_near(x,y,z,c0,skip)
local first,cF=rawget(_G,"obj_get_first"),rawget(_G,"obj_get_next")
if first==nil or cF==nil then return nil end
local best,dT=nil,c0*c0
for _,name in ipairs(C.MOVABLE_LISTS)do
local list=rawget(_G,name)
local t,guard=list~=nil and first(list)or nil,0
while t~=nil and guard<2000 do
if t.activeFlags~=0 and t~=skip then
local cO=C.home_of(t)
local dx,dy,dz=cO.x-x,cO.y-y,cO.z-z
local d=dx*dx+dz*dz
if math.abs(dy)<=160 and(d<dT or(d==dT and best~=nil and t.oSyncID<best.oSyncID))
and(tonumber(t.oSyncID)or 0)>0 and not C.unmovable(t)then
best,dT=t,d
end
end
t=cF(t)
guard=guard+1
end
end
best=C.movable_more(x,y,z,dT,best)
return best
end
C.movable_more=function(x,y,z,dU,best)
local S=OF.spawner
local cG,dV=rawget(_G,"obj_get_first_with_behavior_id"),rawget(_G,"obj_get_next_with_same_behavior_id")
if S==nil or S.CAGEFX==nil or cG==nil then return best,dU end
local t,guard=cG(S.CAGEFX),0
while t~=nil and guard<200 do
if t.activeFlags~=0 and(tonumber(t.oSyncID)or 0)>0 then
local cP=C.home_of(t)
local dx,dy,dz=cP.x-x,cP.y-y,cP.z-z
local d=dx*dx+dz*dz
if math.abs(dy)<=160 and d<dU then best,dU=t,d end
end
t=dV(t)
guard=guard+1
end
return best,dU
end
function C.unmovable(t)
local S=OF.spawner
if S==nil then return true end
if S.MOVER~=nil and obj_has_behavior_id~=nil and obj_has_behavior_id(t,S.MOVER)~=0 then return true end
if S.LOGIC~=nil and obj_has_behavior_id~=nil and obj_has_behavior_id(t,S.LOGIC)~=0 then return true end
if C.PIECE_BHV~=nil and obj_has_behavior_id~=nil and obj_has_behavior_id(t,C.PIECE_BHV)~=0 then return true end
return false
end
local moved=setmetatable({},{__mode="k"})
function C.home_of(t)
local ef=moved[t]
if ef~=nil then return ef.home end
return{x=t.oPosX,y=t.oPosY,z=t.oPosZ}
end
C.HIDE_DROP=12000
function C.displace(t,dx,dy,dz,hidden)
if t==nil then return false end
local aq=moved[t]
if aq==nil then
if dx==0 and dy==0 and dz==0 and not hidden then return false end
aq={home={x=t.oPosX,y=t.oPosY,z=t.oPosZ}}
moved[t]=aq
elseif aq.at~=nil and(math.abs(t.oPosX-aq.at.x)>1 or math.abs(t.oPosY-aq.at.y)>1
or math.abs(t.oPosZ-aq.at.z)>1)then
aq.home={x=t.oPosX-aq.off.x,y=t.oPosY-aq.off.y,z=t.oPosZ-aq.off.z}
end
if hidden then dy=dy-C.HIDE_DROP end
local x,y,z=aq.home.x+dx,aq.home.y+dy,aq.home.z+dz
if(t.oPosX~=x or t.oPosY~=y or t.oPosZ~=z)and OF.util.asks(OF.spawner,"wake")then
OF.spawner.wake(t)
end
t.oPosX,t.oPosY,t.oPosZ=x,y,z
if t.header~=nil and t.header.gfx~=nil then
t.header.gfx.pos.x,t.header.gfx.pos.y,t.header.gfx.pos.z=x,y,z
local c1=GRAPH_RENDER_INVISIBLE or 16
local flags=t.header.gfx.node.flags
if hidden and(flags&c1)==0 then t.header.gfx.node.flags=flags|c1
elseif not hidden and(flags&c1)~=0 then t.header.gfx.node.flags=flags&~c1 end
end
if dx==0 and dy==0 and dz==0 then
moved[t]=nil
else
aq.at,aq.off={x=x,y=y,z=z},{x=dx,y=dy,z=dz}
end
return true
end
C.moved=moved
local b0=setmetatable({},{__mode="k"})
C.TARGET_EVERY=45
function C.target(o,x,y,z,dW)
local t=b0[o]
local now=J()
if t~=nil and t.obj~=nil and t.obj.activeFlags~=0 and now-t.at<C.TARGET_EVERY then return t.obj end
if t~=nil and t.obj~=nil and t.obj.activeFlags~=0 and moved[t.obj]~=nil then
t.at=now
return t.obj
end
local found=C.movable_near(x,y,z,dW,o)
b0[o]={obj=found,at=now}
return found
end
function C.trap_hit(m,o,dG,c2)
if m==nil or m.marioObj==nil or a9()then return false end
if(m.invincTimer or 0)>0 or(m.action==(ACT_SHOCKED or-1))then return false end
local fighting=OF.util.asks(OF.powerups,"room_is_fighting")and OF.powerups.room_is_fighting()
if fighting then m.hurtCounter=(m.hurtCounter or 0)+4*dG end
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
if type(atan2s)=="function"then m.faceAngle.y=atan2s(-dz,-dx)end
if c2 and ACT_SHOCKED~=nil then
set_mario_action(m,ACT_SHOCKED,0)
elseif ACT_BACKWARD_AIR_KB~=nil then
set_mario_action(m,ACT_BACKWARD_AIR_KB,0)
m.forwardVel,m.vel.y=-32,26
end
m.invincTimer=40
local sound=c2 and SOUND_AIR_AMP_BUZZ or SOUND_ACTION_HIT_2
if type(play_sound)=="function"and sound~=nil then pcall(play_sound,sound,m.marioObj.header.gfx.cameraToObject)end
return true,fighting
end
function C.trap_enemies(o,c3,fw,y1)
local n=0
local first,dH=rawget(_G,"obj_get_first"),rawget(_G,"obj_get_next")
local list=rawget(_G,"OBJ_LIST_GENACTOR")
if first==nil or list==nil then return 0 end
local t,guard=first(list),0
while t~=nil and guard<300 do
local dx,dy,dz=t.oPosX-o.oPosX,t.oPosY-o.oPosY,t.oPosZ-o.oPosZ
if t.activeFlags~=0 and dx*dx+dz*dz<=c3*c3 and dy>=fw and dy<=y1
and(tonumber(t.oInteractType)or 0)~=0 then
t.oInteractStatus=(INT_STATUS_INTERACTED or 0x8000)|(INT_STATUS_WAS_ATTACKED or 0x2000)|(ATTACK_PUNCH or 1)
n=n+1
end
t=dH(t)
guard=guard+1
end
return n
end
function C.fence_line(o,cells)
local yaw=math.floor(tonumber(o.oFaceAngleYaw)or 0)
local s,c=sins(yaw),coss(yaw)
return o.oPosX+s*60,o.oPosZ+c*60,o.oPosX+s*(60+cells*C.CELL),o.oPosZ+c*(60+cells*C.CELL)
end
function C.near_fence(m,o,cells)
local eE,z0,fy,fz=C.fence_line(o,cells)
local dx,dz=fy-eE,fz-z0
local dI=dx*dx+dz*dz
local t=dI>0 and((m.pos.x-eE)*dx+(m.pos.z-z0)*dz)/dI or 0
t=math.max(0,math.min(1,t))
local fh,fi=eE+dx*t-m.pos.x,z0+dz*t-m.pos.z
return fh*fh+fi*fi<=70*70 and m.pos.y<=o.oPosY+190 and m.pos.y+150>=o.oPosY
end
function C.trap_enemies_line(o,cells)
local fj,z0,fB,fC=C.fence_line(o,cells)
local n=0
for k=0,cells do
local f=cells>0 and k/cells or 0
local spot={oPosX=fj+(fB-fj)*f,oPosY=o.oPosY,oPosZ=z0+(fC-z0)*f}
n=n+C.trap_enemies(spot,110,-60,190)
end
return n
end
C.DART_SPEED=70
local bQ=setmetatable({},{__mode="k"})
local function cH(o)
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oDrawingDistance=12000
end
local function cI(o)
local cJ=bQ[o]
if cJ==nil then obj_mark_for_deletion(o)return end
cJ.left=cJ.left-C.DART_SPEED
o.oPosX=o.oPosX+cJ.s*C.DART_SPEED
o.oPosZ=o.oPosZ+cJ.c*C.DART_SPEED
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m~=nil and m.pos~=nil then
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
if dx*dx+dz*dz<80*80 and m.pos.y<=o.oPosY+20 and m.pos.y+160>=o.oPosY then
C.trap_hit(m,o,1,false)
cJ.left=0
end
end
if C.trap_enemies(o,90,-120,60)>0 then cJ.left=0 end
if cJ.left<=0 then obj_mark_for_deletion(o)end
end
do
local fk=(OF.shadowed~=nil and OF.shadowed.hook_behavior)or rawget(_G,"hook_behavior")
if type(fk)=="function"then
local ok,id=pcall(fk,nil,OBJ_LIST_DEFAULT or 8,false,cH,cI,"of auto dart")
if ok then C.DART_BHV=id end
end
end
local aV=0
local function cr(c)
c.oFaceAngleYaw,c.oMoveAngleYaw=aV,aV
end
function C.throw_dart(o,cells)
local id=C.model("of_au_dart_bolt_geo")
if id==nil or C.DART_BHV==nil or not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
local yaw=math.floor(tonumber(o.oFaceAngleYaw)or 0)
aV=yaw
local d=OF.slots.spawn_non_sync(C.DART_BHV,id,o.oPosX+sins(yaw)*110,o.oPosY+95,
o.oPosZ+coss(yaw)*110,cr)
aV=0
if d~=nil then bQ[d]={s=sins(yaw),c=coss(yaw),left=cells*C.CELL}end
if type(play_sound)=="function"and SOUND_OBJ_SNUFIT_SHOOT~=nil and o.header~=nil then
pcall(play_sound,SOUND_OBJ_SNUFIT_SHOOT,o.header.gfx.cameraToObject)
end
return d
end
C.startsSeen={}
C.startsRoom=nil
function C.movers_frame()
if logic.mayHold~=true then return 0 end
local r=ag()
local starts=C.extra_of(r).starts
local eF=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local where=eF~=nil and(eF.currLevelNum*64+(eF.currAreaIndex or 0))or-1
if C.startsRoom~=where then
C.startsRoom,C.startsSeen=where,{}
for fD,n in pairs(starts)do C.startsSeen[fD]=n end
return 0
end
if next(starts)==nil then return 0 end
local S=OF.spawner
local started=0
for eG,n in pairs(starts)do
local eH=C.startsSeen[eG]
C.startsSeen[eG]=n
if eH~=n and S~=nil and OF.util.asks(S,"movers_here")then
local now=S.mover_now()
for _,mv in ipairs(S.movers_here())do
local spec=S.mover_read(mv)
if spec~=nil and spec.trigger=="wired"and spec.link==eG and S.mover_go(mv,now)then
started=started+1
if OF.util.asks(OF.util,"send_all")and OF.util.asks(S,"mover_stamp_room")then
OF.util.send_all(S.mover_stamp_room({ofp=S.PACKET_MOVER_GO,id=mv.oSyncID,t0=now}))
end
end
end
end
end
return started
end
C.litLamps=setmetatable({},{__mode="k"})
C.LAMP_LIGHT={rgb={255,214,140},radius=1200,intensity=2.0}
function C.loop(o)
local look,id=bD(o)
if look==nil then return end
if o.collisionData~=nil and type(load_object_collision_model)=="function"then load_object_collision_model()end
local r=ag()
local a=C.address(o)
local v=r.values[a]or 0
local kind=C.kind_of(o)
local set=C.clamp_setting(kind,r.set[a])
local dJ=C.clamp_setting(kind,(r.set2 or C.EMPTY.set2)[a],2)
local m=a0()
local bu=a9()
local me=part(o)
if id=="lamp"and v>0 then C.litLamps[o]=J()end
if look.lit~=nil then
local want=(v>0 and(id~="power"or r.energy==true))and look.lit or look.body
if id=="plate"and set>=2 then want=v>0 and C.PLATE_TEAM.lit or C.PLATE_TEAM.body end
if C.FIRES[id]then
local dX=me.litAt~=nil and J()-me.litAt or 99
want=dX<8 and look.lit or look.body
end
if me.worn~=want then
if wear(o,want)then me.worn=want end
end
end
local child=cN(o,look)
if child~=nil then
local p=ps(child)
if id=="lever"then
p.pitch=b_(p.pitch,v>0 and 0x1C00 or-0x1C00,0x0700)
p.up=C.BASE_TOP
elseif id=="button"then
if p.up==0 then p.up=C.BASE_TOP end
p.up=b_(p.up,v>0 and C.BASE_TOP-8 or C.BASE_TOP,4)
elseif id=="clock"then
p.up=C.BASE_TOP
if v>0 then p.turn=(p.turn+0x0400)%0x10000 end
elseif id=="crank"then
p.up=C.BASE_TOP
local eI=math.floor(v/15*0x10000)%0x10000
local d=(eI-p.turn)%0x10000
if d>0x20 then p.turn=(p.turn+math.min(d,0x0600))%0x10000 end
elseif id=="blade"then
p.up=C.BASE_TOP
p.spin=b_(p.spin or 0,v>0 and 0x1800 or 0,0x0080)
p.turn=(p.turn+p.spin)%0x10000
elseif id=="gate"then
p.up=b_(p.up,v>0 and-C.GATE_DROP or 0,38)
elseif id=="piston"or id=="sticky"then
local cQ=v>0 and set*C.CELL or 0
local before=p.along
p.along=b_(p.along,cQ,50)
local b1=dw(o,look)
if b1~=nil then
local q=ps(b1)
q.along,q.stretch=C.HEAD_REST+p.along,p.along/C.CELL
end
if p.along>0 or before>0 then
local yaw=math.floor(tonumber(o.oFaceAngleYaw)or 0)
local block=C.target(o,o.oPosX+sins(yaw)*C.CELL,o.oPosY,o.oPosZ+coss(yaw)*C.CELL,110)
if block~=nil then C.displace(block,sins(yaw)*p.along,0,coss(yaw)*p.along,false)end
end
if not bu and cQ>0 and p.along>1 then C.piston_things(o,p.along)end
if m~=nil and not bu then
b4(o,m,p.along,cQ)
if id=="sticky"and p.along<before and m.floor~=nil and m.floor.object==child then
local yaw=math.floor(tonumber(o.oFaceAngleYaw)or 0)
m.pos.x=m.pos.x+sins(yaw)*(p.along-before)
m.pos.z=m.pos.z+coss(yaw)*(p.along-before)
end
end
end
end
if C.FIRES[id]then
local dK=bO[o]
if dK~=nil and dK~=v then
me.litAt=J()
if id=="dispense"then C.dispense(o)
elseif id=="tone"then C.play_note(o,set)
elseif id=="dart"then C.throw_dart(o,set)end
end
bO[o]=v
end
if id=="actuator"then
local t=C.target(o,o.oPosX,o.oPosY,o.oPosZ,C.CELL*1.3)
if t~=nil then
local away=(v>0)==(set==1)
if away or C.moved[t]~=nil then C.displace(t,0,0,0,away)end
end
end
if not bu and(id=="plate"or id=="sensor"or id=="trip")and C.takes_things(dJ)
and J()%C.THING_EVERY==C.address(o)%C.THING_EVERY then
C.things_frame(o,id,set)
end
if id=="belt"and v>0 and not bu then C.belt_things(o,set)end
if m==nil or bu then return end
if id=="fence"and v>0 and C.near_fence(m,o,set)then
C.trap_hit(m,o,1,true)
elseif id=="blade"and v>0 then
local dx,dy,dz=m.pos.x-o.oPosX,m.pos.y-o.oPosY,m.pos.z-o.oPosZ
if dx*dx+dz*dz<150*150 and dy>-60 and dy<170 then C.trap_hit(m,o,2,false)end
if J()%15==0 then C.trap_enemies(o,170,-60,170)end
end
if id=="fence"and v>0 and J()%15==0 then C.trap_enemies_line(o,set)end
local mine=(id=="plate"or id=="sensor"or id=="trip")and C.takes_player(dJ)or false
if id=="plate"then
edge(o,mine and aF(m,o,C.PLATE_TOP))
elseif id=="sensor"then
local cs=set*C.CELL
local dx,dy,dz=m.pos.x-o.oPosX,m.pos.y-o.oPosY,m.pos.z-o.oPosZ
edge(o,mine and dx*dx+dz*dz<=cs*cs and math.abs(dy)<=cs)
elseif id=="trip"then
local now=mine and a1(m,o,set)
if now and not bp[o]then C.report("t",o)end
bp[o]=now
elseif id=="belt"and v>0 and aF(m,o,C.BELT_TOP)then
local yaw=math.floor(tonumber(o.oFaceAngleYaw)or 0)
local speed=4+set*3
m.pos.x,m.pos.z=m.pos.x+sins(yaw)*speed,m.pos.z+coss(yaw)*speed
elseif id=="booster"and v>0 and aF(m,o,C.PLATE_TOP)then
local at=bP[o]
if at==nil or J()-at>20 then
bP[o]=J()
local yaw=math.floor(tonumber(o.oFaceAngleYaw)or 0)
m.faceAngle.y=yaw
m.forwardVel=30+set*12
m.vel.y=20+set*4
if type(set_mario_action)=="function"and ACT_JUMP~=nil then set_mario_action(m,ACT_JUMP,0)end
if type(play_sound)=="function"and SOUND_GENERAL_BOING1~=nil then
pcall(play_sound,SOUND_GENERAL_BOING1,m.marioObj.header.gfx.cameraToObject)
end
end
end
end
function C.note_gone(o)
local kind=C.kind_of(o)
if kind==nil then return false end
local a=C.address(o)
if OF.spawner~=nil and OF.spawner.LOGIC~=nil then
local other=obj_get_first_with_behavior_id(OF.spawner.LOGIC)
while other~=nil do
if other~=o and other.activeFlags~=0 and C.address(other)==a and C.kind_of(other)==kind then
return false
end
other=obj_get_next_with_same_behavior_id(other)
end
end
return C.ask_tool("gone",ao(a,2)..ao(kind,1))
end
function C.init(o)
local look=bD(o)
if look==nil then return end
logic.mayHold=true
local kind,a=C.kind_of(o),C.address(o)
local r=C.here()
if a>0 and C.extra_of(r).gone[a]then
C.ask_tool("back",ao(a,2)..ao(kind,1))
elseif a>0 and r.kinds[a]~=kind and OF.util.asks(OF.perms,"can")and OF.perms.can("spawn_object")then
C.ask_tool("learn",ao(a,2)..ao(kind,1))
end
o.oCollisionDistance=1500
o.oDrawingDistance=20000
o.collisionData=look.col~=nil and C.collision(look.col)or nil
if wear(o,look.body)then part(o).worn=look.body end
end
function C.use_door(m)
if m==nil or m.playerIndex~=0 or m.pos==nil then return nil end
if OF.forge~=nil and OF.forge.open==true then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)or a9()then return nil end
if logic.mayHold==false or OF.spawner==nil or OF.spawner.LOGIC==nil then return nil end
local now=J()
if C.handlesAt==nil or now-C.handlesAt>=15 or now<C.handlesAt then
C.handlesAt=now
local list={}
local o=obj_get_first_with_behavior_id(OF.spawner.LOGIC)
while o~=nil do
local kind=C.kind_of(o)
local id=kind~=nil and C.KINDS[kind].id or nil
if id=="lever"or id=="button"or id=="crank"then list[#list+1]={o=o,id=id}end
o=obj_get_next_with_same_behavior_id(o)
end
C.handles=list
end
local best,fl,bid=nil,C.USE_REACH*C.USE_REACH,nil
for _,h in ipairs(C.handles or{})do
local o=h.o
if o.activeFlags~=0 and math.abs(m.pos.y-o.oPosY)<200 and C.kind_of(o)~=nil then
local d=(m.pos.x-o.oPosX)^2+(m.pos.z-o.oPosZ)^2
if d<fl then best,fl,bid=o,d,h.id end
end
end
return best,bid
end
function C.use(m,best)
if best==nil then return false end
C.report("y",best)
if type(play_sound)=="function"and SOUND_GENERAL_CLOSE_WOOD_DOOR~=nil then
pcall(play_sound,SOUND_GENERAL_CLOSE_WOOD_DOOR,best.header.gfx.cameraToObject)
end
C.usedAt={o=best,at=J()}
return true
end
function C.use_frame(m)
if m==nil or m.playerIndex~=0 or m.controller==nil then return false end
if OF.rides~=nil and type(OF.rides.row)=="function"and OF.rides.row("aulever")~=nil then return false end
if not OF.util.has_flag(m.controller.buttonPressed or 0,Y_BUTTON or 0x0080)then return false end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then return false end
local best=C.use_door(m)
if best==nil then return false end
C.use(m,best)
if OF.util.asks(OF.input,"take")then OF.input.take(m,Y_BUTTON or 0x0080)end
return true
end
do
local row={key="aulever",up=150,
word=function(a)return a.word or"Pull"end,
door=function(m)
local o,id=C.use_door(m)
if o==nil then return nil end
return{o=o,x=o.oPosX,y=o.oPosY,z=o.oPosZ,
word=id=="crank"and"Turn"or id=="button"and"Press"or"Pull"}
end,
enter=function(m,d)C.use(m,d.o)return false end}
if OF.rides~=nil and type(OF.rides.register)=="function"then
OF.rides.register(row)
else
OF.rides=OF.rides or{}
OF.rides.queue=OF.rides.queue or{}
table.insert(OF.rides.queue,row)
end
end
C.glasses=false
function C.set_glasses(on)
C.glasses=on==true
OF.util.store_soon("autoGlasses",C.glasses and 1 or 0)
return true,C.glasses and"Wire view on."or"Wire view off."
end
function C.load_glasses()
if not OF.util.asks(OF.util,"stored_integer")then return false end
C.glasses=OF.util.stored_integer("autoGlasses",0)==1
return true
end
hook_event(HOOK_ON_MODS_LOADED,C.load_glasses)
function C.glasses_row(panel)
local row=panel.row(panel.tick(C.glasses,OF.lang.t("Wire view glasses")),255,255,255,
function()OF.util.report(C.set_glasses(not C.glasses))end)
row.mine=true
return panel.with_help(row,
OF.lang.t("see every automation wire here and the signal running along it - your screen only"))
end
function OF.logic.reset_mine()
if not C.glasses then return false end
C.set_glasses(false)
return true
end
function C.view_on()
return C.glasses
end
function C.parts_here()
local out={}
if OF.spawner==nil or OF.spawner.LOGIC==nil or obj_get_first_with_behavior_id==nil then return out end
local o=obj_get_first_with_behavior_id(OF.spawner.LOGIC)
while o~=nil do
if o.activeFlags~=0 and C.kind_of(o)~=nil then out[C.address(o)]=o end
o=obj_get_next_with_same_behavior_id(o)
end
return out
end
local from,to,b2={x=0,y=0,z=0},{x=0,y=0,z=0},{x=0,y=0,z=0}
local c4={x=0,y=0,z=0}
C.WIRE_UP=120
C.STATE_COLOURS={on={80,235,110},low={255,210,60},broken={255,70,60}}
C.DRAW_MOST=100
C.DRAW_REACH=2400
function C.wire_state(r,w,a,b)
local x=C.extra_of(r)
if a==nil or b==nil or x.gone[w.s]or x.gone[w.d]then return"broken"end
local on=C.signal(r.kinds[w.s]or C.kind_of(a),r.values[w.s],r.set[w.s])>0
if not on then return"off"end
if x.low[w.d]then return"low"end
return"on"
end
function C.draw_wires()
if not C.view_on()or logic.mayHold==false then return 0 end
if OF.util.world_line==nil then return 0 end
local r=ag()
if#r.wires==0 then return 0 end
local parts=C.parts_here()
local drawn=0
local now=J()
local m=a0()
local function c5(o)
if m==nil or o==nil then return false end
local dx,dz=o.oPosX-m.pos.x,o.oPosZ-m.pos.z
return dx*dx+dz*dz>C.DRAW_REACH*C.DRAW_REACH
end
for i,w in ipairs(r.wires)do
if drawn>=C.DRAW_MOST then break end
local a,b=parts[w.s],parts[w.d]
local state=C.wire_state(r,w,a,b)
local col=C.COLOURS[w.c]or C.COLOURS[1]
if a~=nil and b~=nil and not(c5(a)and c5(b))then
local on=state=="on"or state=="low"
from.x,from.y,from.z=a.oPosX,a.oPosY+C.WIRE_UP,a.oPosZ
to.x,to.y,to.z=b.oPosX,b.oPosY+C.WIRE_UP,b.oPosZ
local k=on and 1 or 0.35
OF.util.world_line(from,to,on and 3 or 2,math.floor(col.r*k),math.floor(col.g*k),
math.floor(col.b*k),on and 255 or 170)
drawn=drawn+1
if on and OF.util.world_ring~=nil then
local t=((now+i*7)%30)/30
c4.x=from.x+(to.x-from.x)*t
c4.y=from.y+(to.y-from.y)*t
c4.z=from.z+(to.z-from.z)*t
OF.util.world_ring(c4,14,8,3,255,255,255,230)
end
local dY=C.STATE_COLOURS[state]
if dY~=nil and OF.util.world_ring~=nil then
OF.util.world_ring(to,26,12,4,dY[1],dY[2],dY[3],240)
end
elseif(a~=nil or b~=nil)and not c5(a or b)then
local o=a or b
from.x,from.y,from.z=o.oPosX,o.oPosY+C.WIRE_UP,o.oPosZ
to.x,to.y,to.z=o.oPosX,o.oPosY+C.WIRE_UP+140,o.oPosZ
local sc=C.STATE_COLOURS.broken
OF.util.world_line(from,to,2,sc[1],sc[2],sc[3],220)
if OF.util.world_ring~=nil then OF.util.world_ring(to,18,10,3,sc[1],sc[2],sc[3],240)end
drawn=drawn+1
end
end
if OF.util.world_screen~=nil and OF.util.world_label~=nil then
for eJ,o in pairs(parts)do
if drawn>=C.DRAW_MOST then break end
if not c5(o)then
b2.x,b2.y,b2.z=o.oPosX,o.oPosY+260,o.oPosZ
if OF.util.world_screen(b2,b2)then
OF.util.world_label(b2.x,b2.y,C.label(o,r,eJ),0.45,255,240,170,230)
drawn=drawn+1
end
end
end
end
return drawn
end
function C.draw_fences()
if logic.mayHold~=true or OF.util.world_line==nil or OF.spawner==nil or OF.spawner.LOGIC==nil then return 0 end
local r=ag()
if next(r.values)==nil then return 0 end
local n=0
local now=J()
local o=obj_get_first_with_behavior_id(OF.spawner.LOGIC)
while o~=nil do
local kind=C.kind_of(o)
if kind~=nil and C.KINDS[kind].id=="fence"and(r.values[C.address(o)]or 0)>0 then
local cells=C.clamp_setting(kind,r.set[C.address(o)])
local fE,z0,fF,fG=C.fence_line(o,cells)
for _,h in ipairs({70,130})do
from.x,from.y,from.z=fE,o.oPosY+h+((now+h)%4)*2,z0
to.x,to.y,to.z=fF,o.oPosY+h,fG
OF.util.world_line(from,to,2,170,225,255,200+(now%3)*18)
n=n+1
end
end
o=obj_get_next_with_same_behavior_id(o)
end
return n
end
function C.label(o,r,cR)
local kind=C.kind_of(o)
local k=C.KINDS[kind]
local text=OF.lang.t(k.name)
local s=k.set
if s~=nil then text=text.." "..C.setting_text(kind,r.set[cR])end
if k.set2~=nil then text=text.." "..C.setting2_text(kind,(r.set2 or C.EMPTY.set2)[cR])end
local v=r.values[cR]or 0
if k.id=="counter"then text=text.."  "..v
elseif not C.FIRES[k.id]and v>0 then text=text.."  "..v end
return text
end
function C.setting_text(kind,v)
local k=C.KINDS[kind]
v=C.clamp_setting(kind,v)
if k.id=="button"or k.id=="clock"or k.id=="delay"then return string.format("%.1fs",v/10)end
if k.id=="daylight"then return v.." min"end
if k.id=="trip"or k.id=="sensor"or k.id=="piston"or k.id=="sticky"then
return v..(v==1 and" cell"or" cells")
end
if k.id=="compare"or k.id=="counter"then return">= "..v end
if k.id=="tone"then return"tone "..v end
if k.id=="sender"or k.id=="receiver"then return"ch "..v end
if k.id=="window"then return string.format("%02.0f:00",v)end
if k.id=="onoff"then return v==2 and"channel 2"or"channel 1"end
if k.id=="fence"or k.id=="dart"then return v..(v==1 and" cell"or" cells")end
if k.id=="actuator"then return v==2 and"shows"or"hides"end
if k.id=="power"then return({"generator","battery","solar"})[v]or tostring(v)end
return tostring(v)
end
function C.setting2_text(kind,v)
local k=C.KINDS[kind]
v=C.clamp_setting(kind,v,2)
if k.id=="window"then return string.format("- %02.0f:00",v)end
if k.id=="button"then return string.format("%.1f s",v/10)end
return OF.lang.fill("(@)",OF.lang.t(C.FILTERS[v]or C.FILTERS[1]))
end
function C.budget_text(r)
r=r or ag()
local parts,wires=C.count_parts(r),C.count_wires(r)
local c6={}
for a,kind in pairs(r.kinds)do
local id=C.KINDS[kind].id
if(id=="sender"or id=="receiver")and not C.extra_of(r).gone[a]then
c6[C.clamp_setting(kind,r.set[a])]=true
end
end
local n=0
for _ in pairs(c6)do n=n+1 end
local text=OF.lang.fill("Parts @/@",tostring(parts),tostring(C.MAX_PARTS)).."   "
..OF.lang.fill("Wires @/@",tostring(wires),tostring(C.MAX_WIRES)).."   "
..OF.lang.fill("Channels @",tostring(n))
if r.energy then
local c7=C.extra_of(r).watts or{demand=0,supply=0}
text=text.."   "..OF.lang.fill("Power @/@ W",tostring(c7.demand),tostring(c7.supply))
end
return text
end
function C.set_energy(on)
return C.ask_tool("energy",on and"1"or"0")
end
function C.energy_here()
return ag().energy==true
end
function C.prefab_wire(things,wires,eK)
local asked,refused=0,nil
for _,w in ipairs(wires or{})do
local a,b=things[w[1]],things[w[2]]
if a~=nil and b~=nil and C.kind_of(a)~=nil and C.kind_of(b)~=nil then
local ok,why=C.ask_tool("wire",ao(C.address(a),2)..ao(C.kind_of(a),1)..ao(C.address(b),2)
..ao(C.kind_of(b),1)..ao(math.max(1,math.min(#C.COLOURS,w[3]or 1)),1))
if ok then asked=asked+1 elseif refused==nil then refused=why end
end
end
for _,row in ipairs(eK or{})do
local o=things[row[1]]
local kind=o~=nil and C.kind_of(o)or nil
if kind~=nil and C.setting_spec(kind)~=nil then
local ok,why=C.ask_tool("tune",ao(C.address(o),2)..ao(kind,1)..ao(C.clamp_setting(kind,row[2]),1))
if ok then asked=asked+1 elseif refused==nil then refused=why end
end
if kind~=nil and row[3]~=nil and C.setting2_spec(kind)~=nil then
local ok,why=C.ask_tool("tune2",ao(C.address(o),2)..ao(kind,1)..ao(C.clamp_setting(kind,row[3],2),1))
if ok then asked=asked+1 elseif refused==nil then refused=why end
end
end
return asked,refused
end
end
local az=false
function logic.register()
if az then return true end
if OF.util.asks(OF.net,"register_action")then
az=true
OF.net.register_action(logic.ACTION,"round_move",function(U,x,y,z)
if OF.util~=nil and not OF.util.is_host()then return false,"Only the host."end
if x=="wire"then
if OF.util.asks(OF.perms,"tier")and OF.util.asks(OF.perms,"required")
and OF.perms.tier(U)<OF.perms.required("spawn_object",U)then
return false,"Your rank cannot do that."
end
if y=="reset"then return logic.host_reset()end
local eM=gNetworkPlayers~=nil and gNetworkPlayers[U]or nil
if eM==nil then return false end
return logic.host_wires(y,z,logic.room_key(eM.currLevelNum,eM.currAreaIndex))
end
if x=="circuit"then
if OF.util.asks(OF.perms,"tier")and OF.util.asks(OF.perms,"required")
and OF.perms.tier(U)<OF.perms.required("spawn_object",U)then
return false,"Your rank cannot do that."
end
return logic.circuit.host_tool(U,y,z)
end
if type(x)=="string"and x:sub(1,2)=="c:"then
return logic.circuit.host_report(U,x)
end
return logic.host_report(U,x,z)
end)
end
return az
end
hook_event(HOOK_ON_MODS_LOADED,logic.register)
hook_event(HOOK_UPDATE,function()
if not az then logic.register()end
if OF.util.is_host()then
if not logic.keptRestored then
logic.keptRestored=true
logic.keep_restore()
end
logic.roomTick=(logic.roomTick or 0)+1
if logic.hostRooms~=nil and logic.roomTick%30==0 then logic.publish_rooms()end
logic.host_update()
logic.circuit.host_rooms()
logic.circuit.host_frame()
end
logic.movers_update()
logic.circuit.movers_frame()
end)
hook_event(HOOK_ON_LEVEL_INIT,function()
logic.mayHold=nil
aI=nil
logic.pending={}
aK={}
logic.circuit.startsSeen={}
logic.circuit.startsRoom=nil
end)
hook_event(HOOK_ON_HUD_RENDER,function()
if OF.util.menu_has_screen()then return end
if djui_hud_set_resolution~=nil then djui_hud_set_resolution(RESOLUTION_DJUI)end
logic.draw_marks()
logic.draw_readout()
logic.circuit.draw_wires()
logic.circuit.draw_fences()
end,{group="FREE"})
