OF=OF or{}
OF.traffic=OF.traffic or{}
local G=OF.traffic
G.MAX_BYTES=1000
G.UDP_IP=28
G.ACK=40
G.BYTES_HEAD=5+2+2+4
G.CUSTOM_HEAD=5+2+1+4
G.SYNC_HEAD=5+8+2+2+4
G.PATH_GLOBAL=19
G.PATH_ROW=28
function G.room_of(aS)
local np=gNetworkPlayers~=nil and gNetworkPlayers[aS or 0]or nil
if np==nil or not np.connected then return nil end
return(np.currCourseNum or 0),(np.currActNum or 0),(np.currLevelNum or 0),(np.currAreaIndex or 0)end
function G.same_room(a,b)
local ca,cc,la,ra=G.room_of(a)if ca==nil then return false end
local cb,cd,lb,rb=G.room_of(b)if cb==nil then return false end
return ca==cb and cc==cd and la==lb and ra==rb
end
function G.room_peers(aE,skip)
local list={}aE=aE or 0
for i=1,(MAX_PLAYERS or 16)-1 do
if i~=skip and G.same_room(aE,i)then list[#list+1]=i end
end
return list
end
function G.send_to_room(data,ba,bA)if type(data)~="table"or OF.util==nil then return 0 end
local bb=0
for _,ce in ipairs(G.room_peers(bA))do
local copy={}for key,value in pairs(data)do copy[key]=value end
if OF.util.send_to_player(ce,copy,ba~=true)then bb=bb+1 end
end
return bb
end
G.KIND_TRACER=1
G.KIND_FORM=2
G.KIND_PEER=3
local br={}G.received=0
G.refused=0
function G.on_kind(kind,aQ)if type(kind)~="number"or type(aQ)~="function"then return false end
br[kind]=aQ
return true
end
function G.can_bytes()return network_send_bytestring_to~=nil
end
function G.put_bytes(R,bytes,aF,name)if type(bytes)~="string"or#bytes<1 or#bytes>G.MAX_BYTES then return false end
if R==nil or R<=0 or R>=(MAX_PLAYERS or 16)then return false end
if not G.can_bytes()then return false end
if OF.wireWatch then G.note_bytes(name or"bytes",#bytes,aF)end
network_send_bytestring_to(R,aF==true,bytes)return true
end
function G.on_bytes(bytes)if type(bytes)~="string"or#bytes<1 or#bytes>G.MAX_BYTES+64 then
G.refused=G.refused+1
return
end
local aR=br[string.byte(bytes,1)]if aR==nil then
G.refused=G.refused+1
return
end
local ok=pcall(aR,bytes,2)if ok then G.received=G.received+1
else G.refused=G.refused+1 end
end
if HOOK_ON_PACKET_BYTESTRING_RECEIVE~=nil then
hook_event(HOOK_ON_PACKET_BYTESTRING_RECEIVE,G.on_bytes)end
local aT={}
local az={}
local function bB(id,name,b3,fields,bz)
local entry={id=id,name=name,ofp=b3,fields=fields,deliver=bz}aT[name]=entry
az[id]=entry
return entry
end
bB(1,"rag","rgp",{{"n","<I2"},{"g","<I1"},{"x","<i4"},{"y","<i4"},{"z","<i4"},{"s","<s2"},},function(data)if OF.util.asks(OF.ragdoll,"on_packet")then OF.ragdoll.on_packet(data)end
end)bB(2,"ball","ballat",{{"id","<I4"},{"n","<I4"},{"o","<I1"},{"s","<s2"},},function(data)if OF.util.asks(OF.ball,"receive_state")then OF.ball.receive_state(data)end
end)G.forms=aT
local function aG(v)return type(v)=="number"and v==v and math.floor(v)==v
end
function G.pack_form(name,data)
local f=aT[name]if f==nil or type(data)~="table"then return nil end
local bd,parts=0,{}for index,field in ipairs(f.fields)do
local value=data[field[1]]if value~=nil then
local fmt=field[2]if string.find(fmt,"s",1,true)then
if type(value)~="string"then return nil end
elseif not aG(value)then
return nil
end
bd=bd|(1<<(index-1))
local ok,bC=pcall(string.pack,fmt,value)if not ok then return nil end
parts[#parts+1]=bC
end
end
return string.pack("<I1I1I2",G.KIND_FORM,f.id,bd)..table.concat(parts)end
function G.unpack_form(bytes,at)
local id,bD
id,bD,at=string.unpack("<I1I2",bytes,at)
local f=az[id]if f==nil then return nil end
local data={ofp=f.ofp}for index,field in ipairs(f.fields)do
if bD&(1<<(index-1))~=0 then
data[field[1]],at=string.unpack(field[2],bytes,at)end
end
return data,f
end
G.on_kind(G.KIND_FORM,function(bytes,at)
local data,f=G.unpack_form(bytes,at)if data==nil then error("unknown form")end
f.deliver(data)end)
function G.send_form(name,data,aH,a_)
local bs=G.room_peers(a_)if#bs==0 then return 0,"nobody"end
local bytes=G.can_bytes()and G.pack_form(name,data)or nil
if bytes~=nil then
local bf=0
for _,cf in ipairs(bs)do
if G.put_bytes(cf,bytes,aH,name)then bf=bf+1 end
end
return bf,"bytes"end
return G.send_to_room(data,aH,a_),"table"end
G.tracerQueue=G.tracerQueue or{}G.tracerSeq=G.tracerSeq or 0
G.TRACER_ENTRY="<I1i2i2i2i2i2i2I1I1"G.TRACER_MOST=60
local function ai(v)v=tonumber(v)or 0
if v~=v then v=0 end
local n=math.floor(v/2+0.5)if n<-32767 then n=-32767 elseif n>32767 then n=32767 end
return n
end
local function byte(v)if type(v)~="number"or v~=v or v==math.huge or v==-math.huge then return 0 end
return math.floor(v+1)%256
end
G.tracer_byte=byte
function G.queue_tracer(aI,aj,cg,ch,ci,cj,by,ck,w,n)if type(aj)~="number"then return false end
local q=G.tracerQueue
q[#q+1]={li=aI,gi=aj,cg,ch,ci,cj,by,ck,w=w,n=n}return true
end
local function aJ(cl,aa)if OF.util==nil or not OF.util.is_host()then return false end
return OF.util.send_to_player(cl,{ofp="shot",gi=aa.gi,ax=aa[1],ay=aa[2],az=aa[3],bx=aa[4],by=aa[5],bz=aa[6],w=aa.w,n=aa.n},true)end
function G.flush_tracers()
local q=G.tracerQueue
if#q==0 then return 0 end
G.tracerQueue={}
local aq={}
local order={}for _,bg in ipairs(q)do
local bE=bg.li or 0
for _,li in ipairs(G.room_peers(bE,bg.li))do
if aq[li]==nil then
aq[li]={}order[#order+1]=li
end
local list=aq[li]list[#list+1]=bg
end
end
local X=0
for _,bN in ipairs(order)do
local list=aq[bN]
local a0=G.pass_of_local(bN)if G.can_bytes()and a0~=nil then
local at=1
while at<=#list do
local bh=math.min(#list,at+G.TRACER_MOST-1)G.tracerSeq=(G.tracerSeq+1)%0x10000
local parts={string.pack("<I1I2I1",G.KIND_TRACER,G.tracerSeq,bh-at+1)}for i=at,bh do
local ab=list[i]parts[#parts+1]=string.pack(G.TRACER_ENTRY,ab.gi,ai(ab[1]),ai(ab[2]),ai(ab[3]),ai(ab[4]),ai(ab[5]),ai(ab[6]),byte(ab.w),byte(ab.n))end
local aU=table.concat(parts)aU=aU..string.pack("<I4",G.tag(a0,aU))if G.put_bytes(bN,aU,false,"shot")then
X=X+1
end
at=bh+1
end
else
for _,bS in ipairs(list)do
if aJ(bN,bS)then X=X+1 end
end
end
end
return X
end
G.on_kind(G.KIND_TRACER,function(bytes,at)
local bT=G.check_tag(bytes,G.my_pass(),nil)
local seq,count
seq,count,at=string.unpack("<I2I1",bytes,at)if at+count*string.packsize(G.TRACER_ENTRY)-1>bT then error("short")end
local aK=OF.cheats
for _=1,count do
local gi,b4,b5,b6,b7,by,b8,w,n
gi,b4,b5,b6,b7,by,b8,w,n,at=string.unpack(G.TRACER_ENTRY,bytes,at)if aK~=nil and aK.take_a_shot~=nil then
aK.take_a_shot(gi,b4*2,b5*2,b6*2,b7*2,by*2,b8*2,w>0 and(w-1)or nil,n>0 and(n-1)or nil)end
end
end)hook_event(HOOK_UPDATE,function()if#G.tracerQueue>0 then G.flush_tracers()end
if G.watch_clocks~=nil then G.watch_clocks()end
end)G.CLOCKED={"ofVoteWait","ofMvLeft","ofPoll","ofReady","ofCountdown"}G.clockSeen=G.clockSeen or{}
local function av(key)
local value=gGlobalSyncTable~=nil and gGlobalSyncTable[key]or nil
local aL=G.clockSeen[key]if aL==nil or aL.v~=value then
aL={v=value,at=get_global_timer~=nil and get_global_timer()or 0}G.clockSeen[key]=aL
end
return aL
end
function G.watch_clocks()for _,key in ipairs(G.CLOCKED)do av(key)end
end
function G.left_now(key,left)if type(left)~="number"or left<=0 then return left end
local bU=av(key)
local now=get_global_timer~=nil and get_global_timer()or 0
local bV=math.floor(math.max(now-bU.at,0)/30)return math.max(1,left-bV)end
G.CLOCK_OWNERS={{"lobbytalk","republish_clocks"},{"mapvote","republish_left"},{"vote","republish_wait"},}
function G.catch_up_clocks()if OF.util==nil or not OF.util.is_host()then return 0 end
local bi=0
for _,owner in ipairs(G.CLOCK_OWNERS)do
local file=OF[owner[1]]if file~=nil and type(file[owner[2]])=="function"and file[owner[2]]()then
bi=bi+1
end
end
return bi
end
if OF.net~=nil and type(OF.net.on_joiner)=="function"then
OF.net.on_joiner("count-downs",function()return G.catch_up_clocks()end)end
local bF="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local a1={}for i=1,64 do a1[string.byte(bF,i)]=i-1 end
G.B64=bF
function G.b64_put(value,width,scale,bW)
local top=(1<<(6*width))-1
local n=math.floor((tonumber(value)or 0)/(scale or 1)+(bW or 0)+0.5)if n<0 then n=0 elseif n>top then n=top end
local out={}for i=width,1,-1 do
local bt=n&63
out[i]=string.sub(bF,bt+1,bt+1)n=n>>6
end
return table.concat(out)end
function G.b64_get(text,at,width,scale,bX)if type(text)~="string"or#text<at+width-1 then return nil end
local n=0
for i=at,at+width-1 do
local bu=a1[string.byte(text,i)]if bu==nil then return nil end
n=(n<<6)|bu
end
return(n-(bX or 0))*(scale or 1)end
G.PEER_DEMON=1
G.PEER_STEER=2
G.PEER_PAD=3
G.peerSeq=G.peerSeq or{}G.peers=G.peers or{}
local function U()return get_global_timer~=nil and get_global_timer()or 0
end
local function N()
local r=OF.packet_round~=nil and OF.packet_round()or 0
return math.floor(tonumber(r)or 0)%256
end
function G.peer_send(channel,value,to)if not G.can_bytes()then return 0 end
local me=network_global_index_from_local~=nil and network_global_index_from_local(0)or 0
local seq=((G.peerSeq[channel]or 0)+1)%0x10000
G.peerSeq[channel]=seq
local aV
if value==nil then
aV=string.pack("<I1",0)elseif type(value)=="string"and#value<=255 then
aV=string.pack("<I1s1",1,value)elseif aG(value)then
aV=string.pack("<I1i4",2,value)else
return 0
end
local bytes=string.pack("<I1I1I1I1I2",G.KIND_PEER,channel,me,N(),seq)..aV
local bj=0
for _,cm in ipairs(to or G.room_peers())do
if G.put_bytes(cm,bytes,false,"peer"..channel)then bj=bj+1 end
end
return bj
end
G.on_kind(G.KIND_PEER,function(bytes,at)
local channel,from,round,seq,tag
channel,from,round,seq,tag,at=string.unpack("<I1I1I1I2I1",bytes,at)if from>=(MAX_PLAYERS or 16)then error("no such seat")end
local value=nil
if tag==1 then value=string.unpack("<s1",bytes,at)elseif tag==2 then value=string.unpack("<i4",bytes,at)elseif tag~=0 then error("unknown value")end
if round~=N()then return end
local P=G.peers[channel]if P==nil then
P={}G.peers[channel]=P
end
local was=P[from]if was~=nil and was.round==round then
local bG=(was.seq-seq)%0x10000
if bG<0x8000 then return end
end
if was==nil then
P[from]={value=value,seq=seq,round=round,at=U()}else
was.value,was.seq,was.round,was.at=value,seq,round,U()end
end)
function G.peer_read(channel,aP,bO)
local aA=G.peers[channel]
local entry=aA~=nil and aA[aP]or nil
if entry==nil then return nil,false end
if entry.round~=N()then return nil,false end
if U()-entry.at>(bO or 45)then return nil,false end
return entry.value,true
end
function G.peer_forget(channel)if channel==nil then
for key in pairs(G.peers)do G.peers[key]=nil end
else
G.peers[channel]=nil
end
return true
end
function G.trickle_due(al,value,now,every)if value==al.sent and al.written then return false end
local frame=U()if not now and al.at~=nil and frame-al.at<(every or 30)then return false end
al.sent,al.at,al.written=value,frame,true
return true
end
G.KIND_STREAM=4
G.KIND_RELAY=5
G.KIND_GHOST=6
G.KIND_TEXEDIT=7
G.forged=0
G.streamBytesSent=0
G.relayBytesSent=0
G.KIND_SOUNDEDIT=8
local a2=16777619
local a3=2166136261
local am={}
local O=0
local function ao(h,text)for i=1,#text do
h=((h~string.byte(text,i))*a2)&0xffffffff
end
return h
end
local function bY(h)h=h~(h>>16)h=(h*0x85ebca6b)&0xffffffff
h=h~(h>>13)h=(h*0xc2b2ae35)&0xffffffff
return h~(h>>16)end
function G.tag(ae,bytes,round)if type(ae)~="string"or ae==""or type(bytes)~="string"then return nil end
local h=am[ae]if h==nil then
if O>=64 then am,O={},0 end
h=ao(a3,ae)am[ae]=h
O=O+1
end
h=ao(h,bytes)if round~=nil then h=ao(h,"#"..tostring(round))end
return bY(h)end
local function ad(aW)
local bZ=gNetworkPlayers~=nil and gNetworkPlayers[aW]or nil
if bZ==nil or not bZ.connected or OF.pass==nil or OF.pass.of==nil then return nil end
return OF.pass.of(bZ.globalIndex)end
G.pass_of_local=ad
local function ay()if OF.pass==nil or OF.pass.settled==nil or not OF.pass.settled()then return nil end
return OF.pass.mine()end
local function ag(bytes,a4,round)if a4==nil then error("no pass")end
local aC=#bytes-3
if aC<2 then error("short")end
local tag=string.unpack("<I4",bytes,aC)if G.tag(a4,string.sub(bytes,1,aC-1),round)~=tag then
G.forged=G.forged+1
error("bad tag")end
return aC-1
end
G.check_tag,G.my_pass=ag,ay
local function J(out,n)while n>=0x80 do
out[#out+1]=string.char((n&0x7f)|0x80)n=n>>7
end
out[#out+1]=string.char(n)end
local function T(bytes,at)
local n,aD=0,0
while true do
local b=string.byte(bytes,at)if b==nil or aD>56 then error("varint")end
at=at+1
n=n|((b&0x7f)<<aD)if b<0x80 then return n,at end
aD=aD+7
end
end
G.varint_put,G.varint_get=J,T
local function bk(token)if token=="-0"then return 0 end
if#token>15 or not string.find(token,"^%-?%d+$")then return nil end
local v=tonumber(token)if v==nil or string.format("%.0f",v)~=token then return nil end
return(v>=0 and v*2 or-v*2-1)+1
end
local function aM(code)if code==0 then return"-0"end
local z=code-1
local v=(z%2==0)and(z//2)or-((z+1)//2)return string.format("%.0f",v)end
local function split(text,bw)
local out={}if bw==nil or bw==""then
out[1]=text
return out
end
local at=1
while true do
local i=string.find(text,bw,at,true)if i==nil then
out[#out+1]=string.sub(text,at)return out
end
out[#out+1]=string.sub(text,at,i-1)at=i+#bw
end
end
function G.text_pack(text,bH,bl)if type(text)~="string"then error("not text")end
local out={}
local rows=split(text,bH)J(out,#rows)for _,row in ipairs(rows)do
local fields=split(row,bl)
local codes,mixed={},false
for i,token in ipairs(fields)do
codes[i]=bk(token)if codes[i]==nil then mixed=true end
end
J(out,#fields*2+(mixed and 1 or 0))for i,token in ipairs(fields)do
if not mixed then
J(out,codes[i])elseif codes[i]~=nil then
J(out,codes[i]*2)else
J(out,#token*2+1)out[#out+1]=token
end
end
end
return table.concat(out)end
function G.text_unpack(bytes,at,bI,bn,aX)aX=aX or#bytes
local ap
ap,at=T(bytes,at)if ap>4096 then error("rows")end
local rows={}for r=1,ap do
local bo
bo,at=T(bytes,at)
local count,mixed=bo>>1,(bo&1)==1
if count>4096 then error("fields")end
local fields={}for f=1,count do
local code
code,at=T(bytes,at)if not mixed then
fields[f]=aM(code)elseif code&1==0 then
fields[f]=aM(code>>1)else
local length=code>>1
if at+length-1>aX then error("short field")end
fields[f]=string.sub(bytes,at,at+length-1)at=at+length
end
end
rows[r]=table.concat(fields,bn or"")end
if at-1>aX then error("past the body")end
return table.concat(rows,bI or""),at
end
function G.stream_bytes(aw,bp,seq,bJ)if not G.can_bytes()or type(bJ)~="string"then return false end
local a5=ad(aw)if a5==nil then return false end
local round=OF.packet_round~=nil and OF.packet_round()or 0
local ok,b_=pcall(string.pack,"<I1I1I3I1",G.KIND_STREAM,bp,seq,N())if not ok then return false end
local bytes=b_..bJ
bytes=bytes..string.pack("<I4",G.tag(a5,bytes,round))if#bytes>G.MAX_BYTES then return false end
if G.put_bytes(aw,bytes,false,"gmstream")then
G.streamBytesSent=G.streamBytesSent+1
return true
end
return false
end
G.on_kind(G.KIND_STREAM,function(bytes,at)
local aN,seq,round
aN,seq,round,at=string.unpack("<I1I3I1",bytes,at)if round~=N()then return end
local b0=ag(bytes,ay(),OF.packet_round~=nil and OF.packet_round()or 0)
local modes=OF.gamemodes
if modes==nil or modes.stream_receive_bytes==nil then error("no streams")end
if not modes.stream_receive_bytes(aN,seq,bytes,at,b0)then error("refused")end
end)G.RELAY_BODY="<I1i2i2i2i2I4i2"
function G.relay_pack(data)if type(data)~="table"then return nil end
local a6=ay()if a6==nil then return nil end
local v=tonumber(data.v)or 0
local bQ=math.floor(v*10+0.5)if bQ/10~=v then return nil end
for _,key in ipairs({"g","x","y","z","yaw","a"})do
local value=data[key]if not aG(value)then return nil end
end
local ok,bK=pcall(string.pack,"<I1"..string.sub(G.RELAY_BODY,2),G.KIND_RELAY,data.g,data.x,data.y,data.z,data.yaw,data.a,bQ)if not ok then return nil end
return bK..string.pack("<I4",G.tag(a6,bK))end
function G.relay_send(aY,data)if not G.can_bytes()then return false end
local bytes=G.relay_pack(data)if bytes==nil then return false end
if G.put_bytes(aY,bytes,false,"gmrelay")then
G.relayBytesSent=G.relayBytesSent+1
return true
end
return false
end
G.on_kind(G.KIND_RELAY,function(bytes,at)if OF.util==nil or not OF.util.is_host()then error("not the host")end
local g,x,y,z,yaw,a,bR
g,x,y,z,yaw,a,bR,at=string.unpack(G.RELAY_BODY,bytes,at)if g>=(MAX_PLAYERS or 16)then error("no such seat")end
local bL=OF.util.asks(OF.pass,"of")and OF.pass.of(g)or nil
local b1=ag(bytes,bL,nil)if at-1~=b1 then error("length")end
local b2=OF.util.local_from_global(g)
local modes=OF.gamemodes
if b2==nil or b2<=0 or modes==nil or modes.relay_receive==nil then error("nobody")end
modes.relay_receive({ofp=modes.PACKET_RELAY,g=g,x=x,y=y,z=z,yaw=yaw,a=a,v=bR/10},b2)end)G.meterExtra=0
G.meterAcks=0
local function a7()
local n=0
for i=1,(MAX_PLAYERS or 16)-1 do
local b9=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if b9~=nil and b9.connected then n=n+1 end
end
return n
end
local function ah(name,bytes)if bytes==nil or bytes<=0 then return end
G.meterExtra=G.meterExtra+bytes
OF.wireBytes=OF.wireBytes or{}
OF.wireBytes[name]=(OF.wireBytes[name]or 0)+bytes
end
local function bx(v)if OF.util.asks(OF.util,"lnt_size")then return OF.util.lnt_size(v)end
return 9
end
function G.sync_cost(key,value,row)return G.SYNC_HEAD+bx(key)+(row and G.PATH_ROW or G.PATH_GLOBAL)+bx(value)+G.UDP_IP
end
function G.sync_cost_counted(key,value)return 12+bx(key)+bx(value)end
function G.packet_cost(data)if OF.util==nil or OF.util.packet_cost==nil then return 0 end
local counted=OF.util.packet_cost(data)return counted-16+G.CUSTOM_HEAD+G.UDP_IP
end
function G.note_bytes(name,length,bq)if OF.note_packet~=nil then OF.note_packet(name,nil)end
ah(name,length+G.BYTES_HEAD+G.UDP_IP)if bq==true then G.meterAcks=G.meterAcks+G.ACK end
return true
end
local function aZ(key)
local aO=OF.util~=nil and OF.util.PLAYER_ROW_DEFAULTS or nil
return aO~=nil and aO[key]~=nil
end
function G.wrap_meter()if OF.note_sync==nil or OF.note_sync==G.meterSync then return false end
G.meterWrapped=true
local a8=OF.note_sync
local ak=OF.note_packet
local ax=OF.watch_wire
local aB=OF.wire_rate
function OF.note_sync(key,bM,value)a8(key,bM,value)if not bM then return end
local name=tostring(key)
local a9=a7()
local bP=G.sync_cost(name,value,aZ(name))ah(name,(bP-G.sync_cost_counted(name,value))*a9)G.meterAcks=G.meterAcks+G.ACK*a9
end
if ak~=nil then
function OF.note_packet(kind,data,everybody)ak(kind,data,everybody)if type(data)~="table"or OF.util==nil or OF.util.packet_cost==nil then return end
local more=G.packet_cost(data)-OF.util.packet_cost(data)ah(tostring(kind or"unnamed"),more*(everybody and a7()or 1))end
end
if ax~=nil then
function OF.watch_wire(on)G.meterExtra,G.meterAcks=0,0
return ax(on)end
end
if aB~=nil then
function OF.wire_rate()
local rate=aB()if type(rate)~="table"then return rate end
rate.bytes=(rate.bytes or 0)+G.meterExtra
rate.ackBytes=G.meterAcks
if rate.seconds~=nil and rate.seconds>0 then
rate.bytesPerSecond=rate.bytes/rate.seconds
rate.ackBytesPerSecond=rate.ackBytes/rate.seconds
end
return rate
end
end
G.meterSync=OF.note_sync
return true
end
G.wrap_meter()
