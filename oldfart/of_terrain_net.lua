OF=OF or{}
OF.terrain=OF.terrain or{}
local terrain=OF.terrain
terrain._=terrain._ or{}
local T=terrain._
T.net=T.net or{}
local G=T.net
G.PACKET="tr"
G.PER_PACKET=8
G.GAP_FRAMES=60
G.LOG_PACKETS_MAX=48
local bz="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
local cm={}
for i=1,64 do cm[string.byte(bz,i)]=i-1 end
local function N(parts,v)
v=math.floor(v)
local z=v>=0 and(v<<1)or(((-v)<<1)-1)
repeat
local d=z&31
z=z>>5
if z>0 then d=d|32 end
parts[#parts+1]=string.sub(bz,d+1,d+1)
until z==0
end
local function P(text,at)
local z,aY=0,0
while true do
local d=cm[string.byte(text,at)]
if d==nil then return nil,at end
at=at+1
z=z|((d&31)<<aY)
aY=aY+5
if d<32 then break end
if aY>60 then return nil,at end
end
local v=(z&1)==1 and-((z+1)>>1)or(z>>1)
return v,at
end
G.put_int,G.get_int=N,P
G.OPS={
{op="cut",code="c",fields={"shape","x","y","z","r","hx","hy","hz","yaw","brush","flags","debris","owner"}},
{op="damage",code="d",fields={"x","y","z","r","p","flags","owner"}},
{op="paint",code="p",fields={"x","y","z","r","rgb","mix","soft","fade","mode","team","owner"}},
{op="sculpt",code="s",fields={"x","y","z","r","dy","falloff","step","type","flat","owner"}},
{op="wall",code="w",fields={"h","x","y","z","height","rgb","alpha","solid","owner"}},
{op="wallx",code="x",fields={"h","x","y","z","owner"}},
{op="remove",code="r",fields={"h","owner"}},
{op="freeze",code="f",fields={"h","owner","ids*"}},
{op="melt",code="m",fields={"h","owner","x","y","z","rows*"}},
{op="unmelt",code="u",fields={"owner","hs*"}},
{op="blast",code="b",fields={"x","y","z","r","p","kind","owner"}},
{op="decal",code="k",fields={"kind","x","y","z","nx","ny","nz","size","yaw","rgb","life","owner"}},
{op="drop",code="q",fields={"h","x","z","R","r","y0","y1","owner","keep*"}},
{op="tile",code="t",fields={"h","x","y","z","s","t","owner"}},
{op="stamp",code="v",fields={"x","y","z","r","yaw","dy","soft","n","sid","owner","cells*"}},
{op="brush",code="g",fields={"x","y","z","r","kind","s","h","fall","seed","sid","owner","pts*"}},
{op="unq",code="y",fields={"owner","qs*"}},
{op="undo",code="z",fields={"dir","owner"}},
{op="nop",code="n",fields={}},
}
local bA,aR={},{}
for _,spec in ipairs(G.OPS)do bA[spec.op]=spec;aR[spec.code]=spec end
G.BY_OP,G.BY_CODE=bA,aR
function G.pack(dP)
local spec=bA[dP.op]
if spec==nil then return nil end
local parts={spec.code}
for _,f in ipairs(spec.fields)do
if string.sub(f,-1)=="*"then
local list=dP[string.sub(f,1,-2)]or{}
N(parts,#list)
for _,v in ipairs(list)do N(parts,tonumber(v)or 0)end
else
N(parts,tonumber(dP[f])or 0)
end
end
return table.concat(parts)
end
function G.unpack(text)
if type(text)~="string"or#text<1 then return nil end
local spec=aR[string.sub(text,1,1)]
if spec==nil then return nil end
local dQ={op=spec.op}
local at=2
for _,f in ipairs(spec.fields)do
local v
if string.sub(f,-1)=="*"then
local n
n,at=P(text,at)
if n==nil or n<0 or n>256 then return nil end
local list={}
for i=1,n do
v,at=P(text,at)
if v==nil then return nil end
list[i]=v
end
dQ[string.sub(f,1,-2)]=list
else
v,at=P(text,at)
if v==nil then return nil end
dQ[f]=v
end
end
if at~=#text+1 then return nil end
return dQ
end
G.logs=G.logs or{}
G.round=G.round or 0
local function aa(A)
if A~=nil then A.nextQ,A.gapSince,A.askedLog,A.plan,A.cacheTried=1,nil,nil,nil,nil end
end
G.rewind=aa
function G.forget_logs()
G.logs={}
G.round=G.round+1
G.hostSeq={}
G.asked={}
aa(T.current)
end
function G.log_key(db,cy)
return tostring(db or"w").."|"..tostring(cy)
end
function G.split_key(key)
local cn,area=string.match(tostring(key),"^([wrp])|(.+)$")
if cn==nil then return"w",key end
return cn,area
end
function G.my_key(A)
return G.log_key(terrain.scope(),A.key)
end
G.BEHIND_FRAMES=90
function G.host_round_is_behind(r)
if r==nil or r>=G.round then G.behindSince=nil;return false end
if G.behindSince==nil or G.behindR~=r then
G.behindSince,G.behindR=T.frame,r
return false
end
if T.frame-G.behindSince<G.BEHIND_FRAMES then return false end
for k in pairs(G.logs)do
if string.sub(k,1,2)~="w|"then G.logs[k]=nil end
end
G.round=r
G.asked={}
G.behindSince=nil
if terrain.scope()~="w"then aa(T.current)end
return true
end
function G.forget_round_logs()
for key in pairs(G.logs)do
if string.sub(key,1,2)=="r|"then G.logs[key]=nil;G.hostSeq[key]=nil end
end
G.round=G.round+1
G.asked={}
if terrain.scope()~="w"then aa(T.current)end
end
function G.forget_world_logs()
for key in pairs(G.logs)do
if string.sub(key,1,2)=="w|"then G.logs[key]=nil;G.hostSeq[key]=nil end
end
if terrain.scope()=="w"then
terrain.restore("repair")
local A=T.current
aa(A)
end
end
function G.standing_melts()
local out={}
for key,L in pairs(G.logs)do
if string.sub(key,1,2)=="w|"and L.ev~=nil then
local list,at={},{}
for q=1,L.top or 0 do
local a7=L.ev[q]
if a7~=nil and a7.op=="melt"and at[a7.h]==nil then
list[#list+1]=a7
at[a7.h]=#list
elseif a7~=nil and(a7.op=="remove"or a7.op=="unmelt")then
for _,h in ipairs(a7.op=="remove"and{a7.h}or(a7.hs or{}))do
if at[h]~=nil then list[at[h]]=false;at[h]=nil end
end
end
end
local keep={}
for _,d6 in ipairs(list)do if d6 then keep[#keep+1]=d6 end end
if#keep>0 then out[key]=keep end
end
end
return out
end
function G.repair_world()
if OF.util==nil or not OF.util.is_host()then return false,"Only the host mends the world."end
local dc=G.standing_melts()
G.forget_world_logs()
OF.util.send_all_stamped({ofp=G.PACKET,k="x",s="w",r=G.round})
for key,list in pairs(dc)do
for _,cz in ipairs(list)do
local a=G.host_number(key,{op="melt",h=cz.h,owner=cz.owner,x=cz.x,y=cz.y,
z=cz.z,rows=cz.rows},true)
if a~=nil then G.host_send(key,{a})end
end
G.after_store(key)
end
return true
end
G.HEAL_KEEP=0.5
G.heals=G.heals or 0
function G.heal_oldest(key)
if OF.util==nil or not OF.util.is_host()then return false end
local L=G.logs[key]
if L==nil then return false end
local dd=G.standing_melts()[key]or{}
local al={}
for q=1,L.top or 0 do
local bV=L.ev[q]
if bV~=nil and bV.op~="nop"and bV.op~="melt"and bV.op~="unmelt"and bV.op~="remove"
and bV.op~="unq"then
local op=T.ops[bV.op]
if op~=nil and op.stream~=true then al[#al+1]=bV end
end
end
local from=#al-math.floor(#al*G.HEAL_KEEP)+1
G.healing=true
G.logs[key],G.hostSeq[key]=nil,nil
if G.outbox[key]~=nil then G.outbox[key]=nil end
OF.util.send_all_stamped({ofp=G.PACKET,k="x",s=key,r=G.round})
G.forget_area_log(key)
local again={}
for _,cA in ipairs(dd)do
local a=G.host_number(key,{op="melt",h=cA.h,owner=cA.owner,x=cA.x,y=cA.y,
z=cA.z,rows=cA.rows},true)
if a~=nil then again[#again+1]=a end
end
local moved={}
for i=math.max(1,from),#al do
local copy=G.unpack(al[i].wire)
if copy~=nil then
local a=G.host_number(key,copy,true)
if a~=nil then again[#again+1]=a;moved[al[i]]=a end
end
end
G.healing=false
if T.undo~=nil and T.undo.remap~=nil then T.undo.remap(key,moved)end
if#again>0 then G.host_send(key,again)end
G.after_store(key)
G.heals=G.heals+1
return true
end
function G.strip_tiles(key)
if OF.util==nil or not OF.util.is_host()then return 0 end
local L=G.logs[key]
if L==nil then return 0 end
local keep,bB={},0
for q=1,L.top or 0 do
local cB=L.ev[q]
if cB~=nil and cB.op=="tile"then bB=bB+1
elseif cB~=nil and cB.op~="nop"and cB.op~="unq"then keep[#keep+1]=cB end
end
if bB==0 then return 0 end
G.healing=true
G.logs[key],G.hostSeq[key]=nil,nil
if G.outbox[key]~=nil then G.outbox[key]=nil end
OF.util.send_all_stamped({ofp=G.PACKET,k="x",s=key,r=G.round})
G.forget_area_log(key)
local again,moved={},{}
for _,d7 in ipairs(keep)do
local copy=G.unpack(d7.wire)
if copy~=nil then
local a=G.host_number(key,copy,true)
if a~=nil then again[#again+1]=a;moved[d7]=a end
end
end
G.healing=false
if T.undo~=nil and T.undo.remap~=nil then T.undo.remap(key,moved)end
if#again>0 then G.host_send(key,again)end
G.after_store(key)
return bB
end
function G.forget_area_log(key)
G.logs[key]=nil
local A=T.current
if A~=nil and terrain.scope()=="w"and G.my_key(A)==key then
terrain.restore("repair")
aa(A)
end
end
function terrain.world_shaped()
for key,L in pairs(G.logs)do
if string.sub(key,1,2)=="w|"and L.ev~=nil then
for q=1,L.top or 0 do
local cC=L.ev[q]
if cC~=nil and cC.op~="nop"and cC.op~="melt"and cC.op~="unmelt"
and cC.op~="remove"and cC.op~="unq"then
return true
end
end
end
end
return false
end
function terrain.repair_world()
if OF.util.asks(OF.util,"is_host")and OF.util.is_host()then return G.repair_world()end
if OF.net==nil or OF.net.host_does==nil or OF.net.register_action==nil then
return false,"Only the host mends the world."
end
return OF.net.host_does("mendworld",0)
end
function G.register_mend()
if G.mendRegistered or OF.net==nil or OF.net.register_action==nil then return end
G.mendRegistered=true
OF.net.register_action("mendworld","terrain",function()
if not OF.util.is_host()then return false,"Only the host."end
return G.repair_world()
end)
end
T.add_ticker("net.mend",function()G.register_mend()end)
G.CLIENT_NEVER={drop=true,nop=true,freeze=true,unq=true}
G.CLIENT_R={cut=900,sculpt=1500,paint=1500,damage=800,blast=1400,stamp=1400,brush=900}
G.CLIENT_HANDLE_OPS={wall=true,wallx=true,remove=true,melt=true}
function G.handle_of_seat(h,aF)
return math.type(h)=="integer"and h>=0 and h<65536 and aF~=nil
and h//4096==aF%16
end
function G.client_may(a8,ap)
if G.CLIENT_NEVER[a8.op]then return false end
local most=G.CLIENT_R[a8.op]
if most~=nil and type(a8.r)=="number"and a8.r>most then return false end
if a8.op=="cut"then
for _,f in ipairs({"hx","hy","hz"})do
if type(a8[f])=="number"and a8[f]>most then return false end
end
end
if ap~=nil then
if G.CLIENT_HANDLE_OPS[a8.op]and not G.handle_of_seat(a8.h,ap)then return false end
if a8.op=="unmelt"then
for _,h in ipairs(a8.hs or{})do
if not G.handle_of_seat(h,ap)then return false end
end
end
end
return true
end
G.SHAPE_RANK={sculpt="terrain",paint="terrain",melt="terrain",
stamp="terrain",brush="terrain",undo="terrain",
unmelt="terrain",cut="cheats_self",damage="cheats_self",blast="cheats_self"}
function G.rank_may(dR,R,de)
if dR.op=="blast"and T.fx~=nil and(dR.kind or 0)%8==T.fx.HEAVY_KIND and R~=nil
and R~=0 then
return G.heavy_may(R)
end
if de~="w"or R==nil or R==0 then return true end
local need=G.SHAPE_RANK[dR.op]
if need==nil then return true end
local d8=OF.perms
if d8==nil or type(d8.tier)~="function"or type(d8.required)~="function"then return true end
return d8.tier(R)>=d8.required(need,R)
end
G.HEAVY_ROW="heavymetal"
function G.heavy_may(bC)
local eD=OF.powerups
local d9=gNetworkPlayers~=nil and gNetworkPlayers[bC]or nil
if eD==nil or type(eD.carrying)~="function"or d9==nil then return false end
return eD.carrying(d9.globalIndex,G.HEAVY_ROW)==true
end
function G.sane(eE)
for _,f in ipairs({"x","y","z"})do
local v=eE[f]
if v~=nil and(type(v)~="number"or v~=v or v<-65536 or v>65536)then return false end
end
return true
end
function G.may_edit(key,bo)
local bD,area=G.split_key(key)
local bW=terrain.scope_of(bo or 0)
if bW=="p"or bD=="p"then return false,"run"end
if bD~=bW then return false,"scope"end
if bD=="w"then
for i=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if np~=nil and np.connected and terrain.scope_of(i)~="w"then
local at=string.format("%.0f:%.0f:%.0f",np.currLevelNum or 0,np.currAreaIndex or 0,np.currActNum or 0)
if at==area then return false,"round here"end
end
end
end
return true
end
local function am(key)
local L=G.logs[key]
if L==nil then L={top=0,ev={}};G.logs[key]=L end
return L
end
G.log_of=am
local function store(key,cS)
local L=am(key)
if L.ev[cS.q]==nil then
L.ev[cS.q]=cS
if cS.q>L.top then L.top=cS.q end
end
end
G.hostSeq=G.hostSeq or{}
G.bucket=G.bucket or{tokens=terrain.RATE_BURST,at=0}
G.players=G.players or{}
G.recentBlasts=G.recentBlasts or{}
G.refusedHost=G.refusedHost or 0
local function bX(b,rate,co)
local now=T.frame
local eF=now-(b.at or now)
b.at=now
b.tokens=math.min(co,(b.tokens or co)+eF*rate/30)
end
G.STREAM_PER_SECOND,G.STREAM_BURST,G.STREAM_PER_PLAYER=48,64,6
G.STREAM_LOG_MAX=3072
G.streamBucket=G.streamBucket or{tokens=G.STREAM_BURST,at=0}
G.streamPlayers=G.streamPlayers or{}
G.DENT_PER_SECOND,G.DENT_BURST,G.DENT_PER_PLAYER=12,16,2
G.dentBucket=G.dentBucket or{tokens=G.DENT_BURST,at=0}
G.dentPlayers=G.dentPlayers or{}
G.BRUSH_PER_SECOND,G.BRUSH_BURST,G.BRUSH_PER_PLAYER=16,24,4
G.brushBucket=G.brushBucket or{tokens=G.BRUSH_BURST,at=0}
G.brushPlayers=G.brushPlayers or{}
G.Q_MAX=(terrain.LOG_MAX+G.STREAM_LOG_MAX+6144)*4
local function ao(owner,stream)
local lobby,players,rate,aZ,per=G.bucket,G.players,terrain.RATE_PER_SECOND,
terrain.RATE_BURST,terrain.RATE_PER_PLAYER
if stream=="brush"then
lobby,players,rate,aZ,per=G.brushBucket,G.brushPlayers,G.BRUSH_PER_SECOND,
G.BRUSH_BURST,G.BRUSH_PER_PLAYER
elseif stream=="dent"then
lobby,players,rate,aZ,per=G.dentBucket,G.dentPlayers,G.DENT_PER_SECOND,
G.DENT_BURST,G.DENT_PER_PLAYER
elseif stream then
lobby,players,rate,aZ,per=G.streamBucket,G.streamPlayers,G.STREAM_PER_SECOND,
G.STREAM_BURST,G.STREAM_PER_PLAYER
end
bX(lobby,rate,aZ)
local pb=players[owner]
if pb==nil then pb={tokens=per*2,at=T.frame};players[owner]=pb end
bX(pb,per,per*2)
if lobby.tokens<1 or pb.tokens<1 then return false end
lobby.tokens=lobby.tokens-1
pb.tokens=pb.tokens-1
return true
end
local function a9(key,cD)
local keep={}
local ba=false
for _,b in ipairs(G.recentBlasts)do
if T.frame-b.at<=terrain.BLAST_MERGE_FRAMES then
keep[#keep+1]=b
local dx,dy,dz=b.x-cD.x,b.y-cD.y,b.z-cD.z
if b.key==key and dx*dx+dy*dy+dz*dz<=terrain.BLAST_MERGE_DIST^2 then ba=true end
end
end
if not ba then keep[#keep+1]={key=key,x=cD.x,y=cD.y,z=cD.z,at=T.frame}end
G.recentBlasts=keep
return ba
end
G.outbox=G.outbox or{}
local function aB(key,list)
local box=G.outbox[key]
if box==nil then box={};G.outbox[key]=box end
for _,eG in ipairs(list)do box[#box+1]=eG end
return true
end
G.host_send=aB
local function bE(key,list)
if not OF.util.is_host()then return false end
local i=1
while i<=#list do
local data={ofp=G.PACKET,k="e",s=key,q=list[i].q,r=G.round}
local n=0
while i<=#list and n<G.PER_PACKET do
n=n+1
data["e"..n]=list[i].wire
i=i+1
end
OF.util.send_all_stamped(data)
end
return true
end
function G.host_accept(key,ev,owner)
ev.owner=owner or ev.owner or 0
if ev.op=="blast"then
if not G.sane(ev)or type(ev.r)~="number"or ev.r<1 or ev.r>terrain.R_MAX
or type(ev.p)~="number"or ev.p<0 or ev.p>4095 or type(ev.kind)~="number"
or ev.kind<0 or ev.kind>511 then
G.refusedHost=G.refusedHost+1
return false,"size"
end
local bb=(ev.kind or 0)%8==2
local cT=T.fx~=nil and(ev.kind or 0)%8==T.fx.HEAVY_KIND
if not bb and not cT and a9(key,ev)then return false,"merged"end
if not ao(ev.owner,cT and"dent"or(bb and true or false))then
G.refusedHost=G.refusedHost+1
return false,"rate"
end
local fx=T.fx
if fx==nil or fx.preset_blast==nil then return false,"off"end
local cE=bb and function()return ao(ev.owner,false)end or nil
local ok,list=pcall(fx.preset_blast,key,ev,cE)
if not ok or type(list)~="table"or#list==0 then return false,"off"end
local ab={}
local br=G.heals
for _,sub in ipairs(list)do
sub.owner=ev.owner
local a=G.host_number(key,sub,true)
if G.heals~=br then ab,br={},G.heals end
if a~=nil then ab[#ab+1]=a end
end
aB(key,ab)
G.after_store(key)
return#ab>0,ab[1]and ab[1].q
end
local op=T.ops[ev.op]
local class=op~=nil and op.stream==true or false
if ev.op=="brush"then class="brush"end
if ev.op=="tile"then
local L=G.logs[key]
if L~=nil and L.byH~=nil and L.byH[ev.h]~=nil then return false,"dup"end
end
if not ao(ev.owner,class)then
G.refusedHost=G.refusedHost+1
return false,"rate"
end
local a=G.host_number(key,ev,false)
if a==nil then return false,"budget"end
aB(key,{a})
if T.undo~=nil and T.undo.note~=nil then T.undo.note(key,a)end
G.after_store(key)
return true,a.q
end
function G.host_number(key,aS,free)
local op=T.ops[aS.op]
if op==nil then return nil end
if not G.sane(aS)then G.refusedHost=G.refusedHost+1;return nil end
if op.validate~=nil then
local ok=op.validate(aS)
if not ok then G.refusedHost=G.refusedHost+1;return nil end
end
local L=am(key)
local stream=op.stream==true
local function aG()
if stream then return L.stream or 0 end
return L.live or(L.top-(L.stream or 0))
end
local live=aG()
local cU=stream and G.STREAM_LOG_MAX or terrain.LOG_MAX
if live>=cU then
local A=T.current
local bs=(A~=nil and G.my_key(A)==key)and(A.nextQ or 1)or 0
local dA=T.frame//G.COMPACT_AGE_FRAMES
if L.compactTop~=L.top or L.compactApplied~=bs or L.compactAge~=dA then
G.compact(key)
L.compactTop,L.compactApplied,L.compactAge=L.top,bs,dA
live=aG()
else
G.compactSkipped=(G.compactSkipped or 0)+1
end
end
if(live>=cU or L.top>=G.Q_MAX)and not stream
and string.sub(key,1,2)=="w|"and not G.healing then
if G.heal_oldest(key)then
L=am(key)
live=aG()
end
end
if live>=cU or L.top>=G.Q_MAX then
G.refusedHost=G.refusedHost+1
return nil
end
local q=(G.hostSeq[key]or L.top)+1
G.hostSeq[key]=q
aS.q=q
aS.at=T.frame
aS.wire=G.pack(aS)
if aS.wire==nil then return nil end
store(key,aS)
if stream then L.stream=(L.stream or 0)+1 else L.live=(L.live or 0)+1 end
if aS.h~=nil then
L.byH=L.byH or{}
local list=L.byH[aS.h]
if list==nil then list={};L.byH[aS.h]=list end
list[#list+1]=q
end
return aS
end
G.NOP=nil
G.COMPACT_AGE_FRAMES=30
function G.compact(key)
local L=G.logs[key]
if L==nil then return 0 end
local dB=T.fx~=nil and T.fx.KINDS or{}
local ea=T.fx~=nil and T.fx.KIND_IDS or{}
local b5={}
local n=0
if G.NOP==nil then G.NOP=G.pack({op="nop"})end
for q=L.top,1,-1 do
local b6=L.ev[q]
if b6~=nil and b6.op=="decal"then
local kind=ea[b6.kind]or"scorch"
b5[kind]=(b5[kind]or 0)+1
local df=dB[kind]~=nil and dB[kind].slots or 0
local dg=(b6.life or 0)>0 and b6.at~=nil and T.frame-b6.at>b6.life+60
if b5[kind]>df or dg then
L.ev[q]={op="nop",q=q,wire=G.NOP}
n=n+1
end
end
end
L.live=math.max(0,(L.live or L.top)-n)
local A=T.current
local cF=(A~=nil and G.my_key(A)==key)and(A.nextQ or 1)or math.huge
local bd=0
for h,list in pairs(L.byH or{})do
local aC=nil
for _,q in ipairs(list)do
local eb=L.ev[q]
if eb~=nil and eb.op=="remove"and q<cF then aC=q end
end
if aC~=nil then
for _,q in ipairs(list)do
local ec=L.ev[q]
if ec~=nil and ec.op~="nop"and q<=aC then
L.ev[q]={op="nop",q=q,wire=G.NOP}
bd=bd+1
end
end
L.byH[h]=nil
end
end
L.stream=math.max(0,(L.stream or 0)-bd)
G.compacted=(G.compacted or 0)+n+bd
return n+bd
end
function G.submit(A,bp)
local b7=G.pack(bp)
if b7==nil then return terrain.refuse(bp,"op")end
if#b7>250 then return terrain.refuse(bp,"size")end
T.stats.events=T.stats.events+1
local key=bp._key or G.my_key(A)
if OF.util==nil or OF.util.is_host()then
if bp._key==nil then
local may,why=G.may_edit(key,0)
if not may then return terrain.refuse(bp,why)end
end
local ok,q=G.host_accept(key,bp,bp.owner)
if not ok then return terrain.refuse(bp,q)end
return true,q
end
local dS=OF.util.send_to_host({ofp=G.PACKET,k="a",s=key,e1=b7,r=G.round})
if not dS then return terrain.refuse(bp,"net")end
return true,nil
end
G.PUMP_MS=4
G.CATCHUP_FROM,G.CATCHUP_SHARE,G.CATCHUP_FRAMES=16,2,900
G.DEAD_SHARE=6
G.BACKOFF_MS,G.BACKOFF_FRAMES=45,20
G.BACKOFF_OVER=1.5
G.NEAREST=true
G.immediate=G.immediate or false
function G.after_store(key)
local A=T.current
if G.immediate and A~=nil and G.my_key(A)==key then G.pump(A)end
end
function G.dead_time()
if G.deadAnswer~=nil then return G.deadAnswer end
local cV,cp=rawget(_G,"is_transition_playing"),rawget(_G,"is_game_paused")
if type(cV)=="function"then
local ok,v=pcall(cV)
if ok and v==true then return true end
end
if type(cp)=="function"then
local ok,v=pcall(cp)
if ok and v==true then return true end
end
return false
end
G.BUILDER_SHARE,G.BUILDER_FRAMES=3,120
function G.builder_time()
if G.builderAnswer~=nil then return G.builderAnswer end
local zw,F=OF.zoneworld,OF.forge
if zw==nil or zw.strokeAt==nil or F==nil or F.open~=true then return false end
return T.frame-zw.strokeAt<=G.BUILDER_FRAMES
end
function G.watch_frame()
local now=T.now()
local cW=G.lastPumpAt
G.lastPumpAt=now
if cW~=nil then
local bY=(now-cW)*1000-(G.lastPumpMs or 0)
G.lastGapMs=bY
local a_=G.usualGapMs or bY
if bY>G.BACKOFF_MS and bY>a_*G.BACKOFF_OVER then G.backoffUntil=T.frame+G.BACKOFF_FRAMES end
G.usualGapMs=a_+(math.min(bY,a_*3)-a_)*0.05
end
return G.backoffUntil~=nil and T.frame<G.backoffUntil
end
G.PLAN_OPS={cut=true,damage=true,paint=true,sculpt=true,decal=true,stamp=true,brush=true}
G.PLAN_MARGIN=96
G.PLAN_CAP_SHARE=0.8
function G.plan(A,L)
if A.noPlan or G.near_cap(A)then return nil end
local from=A.nextQ or 1
local list,b8,bF={},{},{}
local q=from
while L.ev[q]~=nil do
local ax=L.ev[q]
if ax.op=="nop"then
b8[#b8+1]=q
elseif ax.op=="decal"and type(ax.x)=="number"and type(ax.z)=="number"then
local kind=T.fx~=nil and T.fx.KIND_IDS~=nil and T.fx.KIND_IDS[ax.kind]or nil
bF[kind or"?"]=(bF[kind or"?"]or 0)+1
local spec=kind~=nil and T.fx.KINDS[kind]or nil
if spec~=nil then
local eQ=A.rings~=nil and A.rings[kind]or nil
local b9=0
if eQ~=nil then for _ in pairs(eQ.live)do b9=b9+1 end end
if b9+bF[kind]>spec.slots then return nil end
end
list[#list+1]={q=q,x=ax.x,z=ax.z,r=math.max(ax.size or 0,160)+80+G.PLAN_MARGIN}
elseif ax.op=="sculpt"and((tonumber(ax.flat)or 0)>>1)~=0 then
return nil
elseif G.PLAN_OPS[ax.op]and type(ax.x)=="number"and type(ax.z)=="number"then
local op=T.ops[ax.op]
local dh=(op~=nil and op.reach~=nil)and op.reach(ax)or 0
list[#list+1]={q=q,x=ax.x,z=ax.z,r=math.max(ax.r or 0,ax.hx or 0,ax.hz or 0,dh)*1.5+G.PLAN_MARGIN}
else
return nil
end
q=q+1
end
local to=q-1
if to-from+1<=G.CATCHUP_FROM or#list<2 then return nil end
local ai={}
local function find(i)
while ai[i]~=i do ai[i]=ai[ai[i]];i=ai[i]end
return i
end
local function di(i,j)
local ri,rj=find(i),find(j)
if ri~=rj then if ri<rj then ai[rj]=ri else ai[ri]=rj end end
end
for i=1,#list do ai[i]=i end
local owner={}
local function cq(i,thing)
local was=owner[thing]
if was==nil then owner[thing]=i else di(was,i)end
end
for i,e in ipairs(list)do
local dC=e.r
for _,c in ipairs(T.dl~=nil and T.dl.chunks_in_box(A,e.x-dC,-32768,e.z-dC,e.x+dC,32767,e.z+dC)or{})do
cq(i,c.root or c)
end
for _,ed in ipairs(T.col~=nil and T.col.recs_in_box(A,e.x-dC,-32768,e.z-dC,e.x+dC,32767,e.z+dC)or{})do
cq(i,ed)
end
end
local m=gMarioStates~=nil and gMarioStates[0]or nil
local px,pz=0,0
if m~=nil and m.pos~=nil then px,pz=m.pos.x,m.pos.z end
local groups,bZ={},{}
for i,e in ipairs(list)do
local root=find(i)
local g=bZ[root]
if g==nil then g={qs={},d=math.huge,first=e.q};bZ[root]=g;groups[#groups+1]=g end
g.qs[#g.qs+1]=e.q
local dx,dz=e.x-px,e.z-pz
local d=math.max(0,math.sqrt(dx*dx+dz*dz)-e.r)
if d<g.d then g.d=d end
end
table.sort(groups,function(a,b)if a.d~=b.d then return a.d<b.d end return a.first<b.first end)
local order={}
for _,g in ipairs(groups)do for _,one in ipairs(g.qs)do order[#order+1]=one end end
for _,one in ipairs(b8)do order[#order+1]=one end
A.capRefused=0
A.planRun=true
return{from=from,to=to,order=order,at=1,groups=#groups,L=L,restores=T.restoreCount}
end
function G.near_cap(A)
local k=G.PLAN_CAP_SHARE
return(A.ownCount or 0)>terrain.OWN_SURFACES_MAX*k or(A.hiddenCount or 0)>terrain.HIDDEN_SURFACES_MAX*k
end
function G.plan_unsafe(A)
return(A.capRefused or 0)>0 or G.near_cap(A)
end
function G.plan_abort(A)
G.planAborts=(G.planAborts or 0)+1
terrain.restore("replan")
T.col.flush()
aa(A)
A.noPlan,A.planRun,A.cacheTried,A.capRefused=true,nil,true,0
end
local function aD(A,L)
local cR=A.plan
if cR~=nil and(cR.L~=L or cR.restores~=T.restoreCount)then
A.plan,cR,A.planRun=nil,nil,nil
end
if cR~=nil then
local q=cR.order[cR.at]
cR.at=cR.at+1
if cR.at>#cR.order then A.plan=nil;A.nextQ=cR.to+1 end
if q==nil then return nil end
return L.ev[q]
end
local ee=L.ev[A.nextQ]
if ee==nil then return nil end
A.nextQ=A.nextQ+1
return ee
end
G.take_next=aD
function G.pump(A,ay)
if A==nil then return 0 end
if terrain.scope()=="p"then return 0 end
local L=G.logs[G.my_key(A)]
if L==nil then return 0 end
A.nextQ=A.nextQ or 1
if A.plan==nil and L.ev[A.nextQ]==nil and(T.job==nil or ay==nil)then
if ay==nil then G.finish_job(A)end
if L.top>=A.nextQ then
A.gapSince=A.gapSince or T.frame
end
return 0
end
if not terrain.area_ready()then
if A.decode==nil and T.dl~=nil then terrain.arm("events")end
return 0
end
if A.cacheTried==nil and(A.nextQ or 1)==1 and T.job==nil and A.plan==nil then
G.cache_start(A,L,ay==nil)
end
if G.snap_lost(A,L)then return 0 end
local n=0
if ay==nil then
G.finish_job(A)
while A.plan~=nil or L.ev[A.nextQ]~=nil do
if G.snap_lost(A,L)then return n end
local cG=aD(A,L)
if cG~=nil and cG.op=="unq"then
if G.apply_unq(A,L,cG)then
if G.snap_lost(A,L)then return n end
end
elseif cG~=nil and cG.op~="nop"then T.apply(A,cG)end
n=n+1
if A.planRun then
if G.plan_unsafe(A)then G.plan_abort(A)
elseif A.plan==nil then A.planRun=nil end
end
end
if L.ev[A.nextQ]==nil then A.gapSince=nil end
if n>0 and T.dl~=nil then T.dl.commit(A)end
return n
end
T.work,T.ecalls,T.ecallsAt=0,0,0
local b_=(L.top or 0)-A.nextQ
local aH=T.frame-(A.born or T.frame)<G.CATCHUP_FRAMES
local dT=G.slow==true
T.workCap=(aH and b_>G.CATCHUP_FROM)and terrain.WORK_PER_FRAME*G.CATCHUP_SHARE
or terrain.WORK_PER_FRAME
T.callsCap=nil
if aH and b_>G.CATCHUP_FROM and A.plan==nil and T.job==nil and G.NEAREST then
A.plan=G.plan(A,L)
if A.plan~=nil then G.plans=(G.plans or 0)+1 end
end
T.sliceMs=nil
if G.dead_time()then
T.workCap=math.max(T.workCap,terrain.WORK_PER_FRAME*G.DEAD_SHARE)
T.callsCap=terrain.CALLS_PER_FRAME*G.DEAD_SHARE
T.sliceMs=math.max(T.sliceMs or 0,terrain.SLICE_MS*G.DEAD_SHARE)
G.deadFrames=(G.deadFrames or 0)+1
elseif dT then
T.workCap=math.max(60,terrain.WORK_PER_FRAME//3)
T.callsCap=terrain.CALLS_PER_FRAME//3
T.sliceMs=terrain.SLICE_MS/2
G.backoffFrames=(G.backoffFrames or 0)+1
elseif G.builder_time()then
T.workCap=math.max(T.workCap,terrain.WORK_PER_FRAME*G.BUILDER_SHARE)
T.callsCap=terrain.CALLS_PER_FRAME*G.BUILDER_SHARE
T.sliceMs=terrain.SLICE_MS*G.BUILDER_SHARE
G.builderFrames=(G.builderFrames or 0)+1
end
local guard=0
T.slice_begin()
while guard<4096 do
guard=guard+1
if T.job==nil and(T.now()-T.sliceAt)*1000>=(T.sliceMs or terrain.SLICE_MS)and n>0 then break end
if T.job==nil then
if G.snap_lost(A,L)then break end
local cH=A.plan~=nil
local cI=aD(A,L)
if cI==nil then break end
n=n+1
if cI.op=="unq"then
if G.apply_unq(A,L,cI)then break end
elseif cI.op~="nop"then
T.jobEv,T.jobArea=cI,A
local left=(L.top or 0)-A.nextQ+2
local dj=cH or(aH and left>1)or left>G.CATCHUP_FROM
T.jobQuiet=dj
T.job=coroutine.create(function()
local done,why=T.apply(A,cI)
if done==false then G.lastRefused=why end
if T.dl~=nil then T.dl.commit(A)end
end)
end
end
if T.job~=nil then
local b0,bf=T.workTotal or 0,T.jobEv
local ok,ef=T.resume(T.job)
if bf~=nil and(T.workTotal or 0)>b0 then bf.cost=(bf.cost or 0)+(T.workTotal-b0)end
if not ok then
T.stats.faults=T.stats.faults+1
T.lastFault="job: "..tostring(ef)
T.job,T.jobEv=nil,nil
elseif coroutine.status(T.job)=="dead"then
local cX=(T.now()-(T.stepAt or T.now()))*1000
if cX>T.stepWorst then T.stepWorst,T.stepTag=cX,"end"end
local aX=T.ecalls-(T.ecallsAt or 0)
if aX>(T.callStepWorst or 0)then T.callStepWorst,T.callStepTag=aX,"end"end
T.job,T.jobEv=nil,nil
if A.planRun then
if G.plan_unsafe(A)then
G.plan_abort(A)
break
elseif A.plan==nil then
A.planRun=nil
end
end
else
break
end
end
if T.work>=T.workCap or T.ecalls>=(T.callsCap or terrain.CALLS_PER_FRAME)then break end
end
if T.job==nil and A.plan==nil and L.ev[A.nextQ]==nil then A.gapSince=nil end
return n
end
G.CACHE_OPS={cut=true,damage=true,paint=true,sculpt=true,decal=true,nop=true,blast=true,
stamp=true,brush=true,unq=true}
G.CACHE_MAX=8
G.CACHE_TRIS_MAX=24000
G.cache=G.cache or{}
G.cacheOrder=G.cacheOrder or{}
G.cacheStats=G.cacheStats or{kept=0,used=0,refused=0}
local function ah(A)
local h=T.FNV_START
local n=0
for _,cr in ipairs(A.colRecs or{})do
if not cr.own then
n=n+1
if n%16==1 then
h=T.fnv(h,T.round(cr.a.x));h=T.fnv(h,T.round(cr.b.y));h=T.fnv(h,T.round(cr.c.z))
end
end
end
h=T.fnv(h,n)
for _,eU in ipairs(A.nodes or{})do
local bG=0
for _,c in ipairs(eU.chunks or{})do
if c.root==nil then bG=bG+1;h=T.fnv(h,#(c.tris or{}))end
end
h=T.fnv(h,bG)
end
return T.fnv(h,A.renderTris or 0)
end
G.level_print=ah
local function aJ(C)
if C~=nil and C.kept~=nil and T.dl~=nil and T.dl.drop_kept~=nil then T.dl.drop_kept(C.kept)end
if C~=nil then C.kept=nil end
end
local function U(key,bg)
if G.cache[key]==nil then return end
if not bg then aJ(G.cache[key])end
G.cache[key]=nil
for i,k in ipairs(G.cacheOrder)do if k==key then table.remove(G.cacheOrder,i);break end end
end
function G.apply_unq(A,L,eg)
if G.NOP==nil then G.NOP=G.pack({op="nop"})end
local need,ca=false,0
for _,q in ipairs(eg.qs or{})do
if q<(eg.q or 0)then
local was=L.ev[q]
if was==nil then
if L.partial~=nil and q<=L.partial then need=true end
elseif was.op~="nop"then
need=true
L.ev[q]={op="nop",q=q,wire=G.NOP}
ca=ca+1
end
end
end
L.live=math.max(0,(L.live or L.top)-ca)
G.unqs=(G.unqs or 0)+1
if not need then return false end
local key=G.my_key(A)
U(key)
terrain.restore("undo")
aa(A)
A.born=T.frame
G.unqReplays=(G.unqReplays or 0)+1
return true
end
local function aj(L,dU)
for q=1,dU do
local cY=L.ev[q]
if cY==nil or not G.CACHE_OPS[cY.op]then return false end
if cY.op=="paint"and((cY.fade or 0)>0 or cY.keep)then return false end
end
return true
end
function G.snap_gather(A)
local hidden,own,place={},{},0
for _,dD in ipairs(A.colRecs)do
if not dD.own then
place=place+1
if dD.hidden then hidden[#hidden+1]=place end
end
end
for _,ae in ipairs(A.ownRecs or{})do
if not ae.gone and not ae.removing and not ae.hidden then
own[#own+1]={a={x=ae.a.x,y=ae.a.y,z=ae.a.z},b={x=ae.b.x,y=ae.b.y,z=ae.b.z},
c={x=ae.c.x,y=ae.c.y,z=ae.c.z},type=ae.type,force=ae.force,room=ae.room,tag=ae.tag,
key={ae.kq,ae.ks}}
end
end
local bh={}
for ni,eR in ipairs(A.nodes or{})do
if eR.extraKey==nil then
local dV=0
for _,c in ipairs(eR.chunks or{})do
if c.root==nil then
dV=dV+1
if c.verts~=nil or c.removed then
local cb={}
for _,cs in ipairs(c.kids or{})do
cb[#cb+1]={verts=cs.verts,mtris=cs.mtris,removed=cs.removed,paint=cs.paint}
end
bh[#bh+1]={node=ni,chunk=dV,verts=c.verts,mtris=c.mtris,
removed=c.removed,paint=c.paint,kids=cb}
end
end
end
end
end
local a0=nil
if A.cover~=nil then
a0={cells={},teams={}}
for k,v in pairs(A.cover.cells)do a0.cells[k]=v end
for k,v in pairs(A.cover.teams)do a0.teams[k]=v end
end
return hidden,own,bh,a0
end
function G.cache_keep(A,why)
if A==nil or G.CACHE_MAX<=0 then return false,"off"end
if T.job~=nil or A.plan~=nil then G.cacheWhy="busy";return false,"busy"end
if not terrain.dirty()or(A.applied or 0)==0 then G.cacheWhy="clean";return false,"clean"end
if T.dl==nil or not T.dl.decoded(A)or A.colRecs==nil then G.cacheWhy="decode";return false,"decode"end
local was=string.match(tostring(why),"^scope ([wrp]) ")
local key=was~=nil and G.log_key(was,A.key)or G.my_key(A)
local L=G.logs[key]
local cc=(A.nextQ or 1)-1
if L==nil or cc<1 or not aj(L,cc)then
G.cacheWhy="log"
G.cacheStats.refused=G.cacheStats.refused+1
U(key)
return false
end
local hidden,own,cZ,dl=G.snap_gather(A)
U(key)
local total=#own
for _,k in ipairs(G.cacheOrder)do total=total+#G.cache[k].own end
while#G.cacheOrder>0 and(#G.cacheOrder>=G.CACHE_MAX or total>G.CACHE_TRIS_MAX)do
local old=table.remove(G.cacheOrder,1)
total=total-#G.cache[old].own
aJ(G.cache[old])
G.cache[old]=nil
end
if total>G.CACHE_TRIS_MAX then return false end
G.cache[key]={key=key,L=L,round=G.round,upto=cc,print=ah(A),hidden=hidden,
own=own,chunks=cZ,cover=dl,applied=A.applied,why=why,at=T.frame}
if why=="area"and T.dl.keep_nodes~=nil then G.cache[key].kept=T.dl.keep_nodes(A)end
G.cacheOrder[#G.cacheOrder+1]=key
G.cacheStats.kept=G.cacheStats.kept+1
return true
end
function G.cache_find(A,L)
local key=G.my_key(A)
local aT=G.cache[key]
if aT==nil then return nil end
if T.col~=nil then T.col.index(A)end
if aT.L~=L or aT.round~=G.round or(L.top or 0)<aT.upto or aT.print~=ah(A)then
U(key)
G.cacheStats.refused=G.cacheStats.refused+1
return nil
end
return aT
end
function G.cache_apply(A,ad)
local col,dW=T.col,T.dl
if ad.text~=nil and not G.snap_decode_body(ad)then return false end
local adopted={}
if ad.kept~=nil and T.dl.adopt_kept~=nil then
local eh=ad.kept
ad.kept=nil
adopted=T.dl.adopt_kept(A,eh)
end
col.index(A)
local bt,place={},0
for _,dE in ipairs(A.colRecs)do
if not dE.own then place=place+1;bt[place]=dE end
end
for i,p in ipairs(ad.hidden)do
local dF=bt[p]
if dF~=nil then col.hide(A,dF)end
if i%64==0 then T.breath(4,"cache.hide")end
end
for _,t in ipairs(ad.own)do
col.add(A,t.type,t.a,t.b,t.c,{tag=t.tag,force=t.force,room=t.room,key=t.key})
T.breath(3,"cache.add")
end
for _,e in ipairs(ad.chunks)do
local dX=not adopted[e.node]and A.nodes[e.node]or nil
local root,dY=nil,0
for _,c in ipairs(dX~=nil and dX.chunks or{})do
if c.root==nil then dY=dY+1;if dY==e.chunk then root=c;break end end
end
if root~=nil then
local function c_(c,from)
c.verts,c.mtris,c.removed,c.paint=from.verts,from.mtris,from.removed,from.paint
for _,v in ipairs(c.verts or{})do v.slots=nil end
if c.verts~=nil then
local x0,y0,z0,x1,y1,z1=math.huge,math.huge,math.huge,-math.huge,-math.huge,-math.huge
for _,v in ipairs(c.verts)do
if v.x<x0 then x0=v.x end;if v.x>x1 then x1=v.x end
if v.y<y0 then y0=v.y end;if v.y>y1 then y1=v.y end
if v.z<z0 then z0=v.z end;if v.z>z1 then z1=v.z end
end
c.box={x0,y0,z0,x1,y1,z1}
dW.index_put(A,c)
end
end
c_(root,e)
T.breath(1+#(e.verts or{})//24,"cache.root")
for _,k in ipairs(e.kids)do
local b1={k="chunk",node=dX,root=root,seq={},pre={},loaded={},tris={},
lit=root.lit,tex=root.tex,layer=root.layer,material=root.material,ext=root.ext}
dX.chunks[#dX.chunks+1]=b1
b1.id=#dX.chunks
root.kids=root.kids or{}
root.kids[#root.kids+1]=b1
b1.kord=#root.kids
c_(b1,k)
T.breath(1+#(k.verts or{})//24,"cache.kid")
end
dW.touch(A,dX)
end
T.breath(2,"cache.chunk")
end
if ad.cover~=nil then
A.cover={cells={},teams={}}
for k,v in pairs(ad.cover.cells)do A.cover.cells[k]=v end
for k,v in pairs(ad.cover.teams)do A.cover.teams[k]=v end
end
dW.commit(A)
A.applied=(A.applied or 0)+(ad.applied or 0)
if(ad.capRefused or 0)>0 then A.capRefused=(A.capRefused or 0)+ad.capRefused end
return true
end
function G.cache_start(A,L,now)
A.cacheTried=true
local aq=G.cache_find(A,L)
if aq==nil then return false end
U(aq.key,true)
G.cacheStats.used=G.cacheStats.used+1
local a1={}
for q=1,aq.upto do
local ei=L.ev[q]
if ei~=nil and ei.op=="decal"then a1[#a1+1]=q end
end
A.nextQ=1
A.plan={from=1,to=aq.upto,order=a1,at=1,groups=0,L=L,restores=T.restoreCount}
if#a1==0 then A.plan,A.nextQ=nil,aq.upto+1 end
if now then
if G.cache_apply(A,aq)==false then G.snap_fallback(aq.key,"read")end
return true
end
A.cacheJob=true
T.jobEv,T.jobArea,T.jobQuiet={op="cache"},A,true
T.job=coroutine.create(function()
local ok,dG=pcall(G.cache_apply,A,aq)
if not ok then T.stats.faults=T.stats.faults+1;T.lastFault="cache: "..tostring(dG)end
A.cacheJob=nil
if(not ok or dG==false)and aq.why=="snap"then G.snap_fallback(aq.key,"read")end
end)
return true
end
function G.finish_job(A)
local guard=0
while T.job~=nil and guard<100000 do
guard=guard+1
T.work=-math.huge
local ok=T.resume(T.job)
if not ok or coroutine.status(T.job)=="dead"then T.job,T.jobEv=nil,nil end
end
T.work=0
end
function G.busy(A)
A=A or T.current
if A==nil then return false end
if T.job~=nil or A.plan~=nil then return true end
local L=G.logs[G.my_key(A)]
return L~=nil and L.ev[A.nextQ or 1]~=nil
end
T.add_ticker("net.pump",function(A)
if next(G.outbox)~=nil then
local box=G.outbox
G.outbox={}
for key,list in pairs(box)do
table.sort(list,function(a,b)return a.q<b.q end)
bE(key,list)
end
end
G.slow=G.watch_frame()
G.snap_tick()
if A==nil then G.lastPumpMs=0;return end
local c0=T.now()
local budget=G.PUMP_MS
if G.fade_whole(A)then budget=nil end
G.pump(A,budget)
G.lastPumpMs=(T.now()-c0)*1000
if A.snapWait~=nil and not G.snap_waiting(A)then G.snap_fallback(G.my_key(A),"wait")end
if A.gapSince~=nil and T.frame-A.gapSince>G.GAP_FRAMES and not G.snap_waiting(A)then
A.gapSince=T.frame
G.ask_log(A)
end
if A.askedLog~=true and OF.util~=nil and not OF.util.is_host()and A.born~=nil
and T.frame-A.born>G.ASK_AFTER then
A.askedLog=true
G.ask_log(A)
end
end)
G.ASK_AFTER=2
G.FADE_WHOLE_MAX=64
function G.fade_whole(A)
if A==nil or OF.util==nil or OF.util.optional("is_transition_playing",false)~=true then return false end
local L=G.logs[G.my_key(A)]
if L==nil or L.ev[A.nextQ or 1]==nil then return false end
return(L.top or 0)-(A.nextQ or 1)+1<=G.FADE_WHOLE_MAX
end
function G.ask_log(A)
if OF.util==nil or OF.util.is_host()then return false end
if terrain.scope()=="p"then return false end
local key=G.my_key(A)
local L=G.logs[key]
local w=nil
if G.SNAP_ON and not A.snapNo and(A.nextQ or 1)==1 and(L==nil or L.ev[1]==nil)and G.cache[key]==nil then
w=1
A.snapWait=T.frame
end
return OF.util.send_to_host({ofp=G.PACKET,k="l",s=key,q=A.nextQ or 1,r=G.round,w=w})
end
G.NOP_RUN_MAX=4096
local function ak(az,key,from,bi)
if not OF.util.is_host()then return false end
local L=G.logs[key]
if L==nil then return true end
local top=L.top
local q=math.max(1,math.floor(from))
if bi and q>top then
OF.util.send_to_player(az,{ofp=G.PACKET,k="e",s=key,q=1,t=top,r=G.round,w=0})
end
local aU=0
while q<=top and aU<G.LOG_PACKETS_MAX do
local ej=L.ev[q]
if ej==nil then
q=q+1
else
local run=0
if ej.op=="nop"then
run=1
while run<G.NOP_RUN_MAX and L.ev[q+run]~=nil and L.ev[q+run].op=="nop"do run=run+1 end
end
if run>=G.PER_PACKET then
OF.util.send_to_player(az,{ofp=G.PACKET,k="e",s=key,q=q,z=run,t=top,r=G.round,
w=bi and 0 or nil})
q=q+run
else
local data={ofp=G.PACKET,k="e",s=key,q=q,t=top,r=G.round,w=bi and 0 or nil}
local n=0
while q<=top and n<G.PER_PACKET and L.ev[q]~=nil do
n=n+1
data["e"..n]=L.ev[q].wire
q=q+1
end
OF.util.send_to_player(az,data)
end
aU=aU+1
end
end
return true
end
G.answer_log=ak
G.LOG_ASK_FRAMES=20
G.logAsked=G.logAsked or{}
function G.log_ask_ok(aK)
local cd=G.logAsked[aK]
if cd~=nil and T.frame-cd>=0 and T.frame-cd<G.LOG_ASK_FRAMES then
G.refusedHost=G.refusedHost+1
return false
end
G.logAsked[aK]=T.frame
return true
end
G.SNAP_ON=true
G.SNAP_VERSION=1
G.SNAP_MIN=16
G.SNAP_PART=240
G.SNAP_PER_PACKET=4
G.SNAP_PACKETS_MAX=8192
G.SNAP_PER_FRAME=16
G.SNAP_ENCODE_UNITS=512
G.SNAP_WAIT_FRAMES=600
G.SNAP_HOST_WAIT=300
G.SNAP_TELL_FRAMES=150
G.snapOut=G.snapOut or{}
G.snapIn=G.snapIn or{}
G.snapSerial=G.snapSerial or 0
G.snapStats=G.snapStats or{offered=0,sent=0,packets=0,chars=0,used=0,refused=0,fallback=0}
local J={}
G.SNAP=J
J.CH={}
for i=0,63 do J.CH[i]=string.sub(bz,i+1,i+1)end
local bH,aV,aE,bj,b2=string.pack,string.unpack,math.type,math.floor,math.tointeger
function J.put(bU,v,dH)
local t=type(v)
if t=="number"then
if aE(v)=="integer"then
N(bU,0);N(bU,v)
return
end
if v~=v then N(bU,8);return end
if v==math.huge then N(bU,6);return end
if v==-math.huge then N(bU,7);return end
if v==0 and 1/v<0 then N(bU,9);return end
local m=v
for k=0,6 do
if m==bj(m)then
local mi=b2(m)
if mi==nil then break end
N(bU,16+k);N(bU,mi)
return
end
m=m*2
end
local bits=aV("<i8",bH("<d",v))
N(bU,10);N(bU,bits>>32);N(bU,bits&0xFFFFFFFF)
elseif t=="boolean"then
N(bU,v and 2 or 1)
elseif t=="nil"then
N(bU,3)
elseif t=="string"then
N(bU,4);N(bU,dH(v))
elseif t=="table"then
N(bU,5);N(bU,#v)
for i=1,#v do J.put(bU,v[i],dH)end
else
error("snap: a "..t)
end
end
function J.get(text,at,ce)
local h
h,at=P(text,at)
if h==nil then return nil,nil end
if h==0 then
return P(text,at)
elseif h>=16 and h<=22 then
local m
m,at=P(text,at)
if m==nil then return nil,nil end
return m/(2.0^(h-16)),at
elseif h==10 then
local hi,lo
hi,at=P(text,at)
if hi==nil then return nil,nil end
lo,at=P(text,at)
if lo==nil or hi<0 or hi>0xFFFFFFFF or lo<0 or lo>0xFFFFFFFF then return nil,nil end
return aV("<d",bH("<i8",(hi<<32)|lo)),at
elseif h==1 then return false,at
elseif h==2 then return true,at
elseif h==3 then return nil,at
elseif h==4 then
local i
i,at=P(text,at)
if i==nil or ce[i]==nil then return nil,nil end
return ce[i],at
elseif h==5 then
local n
n,at=P(text,at)
if n==nil or n<0 or n>64 then return nil,nil end
local list={}
for i=1,n do
local v
v,at=J.get(text,at,ce)
if at==nil then return nil,nil end
list[i]=v
end
return list,at
elseif h==6 then return math.huge,at
elseif h==7 then return-math.huge,at
elseif h==8 then return 0/0,at
elseif h==9 then return-0.0,at
end
return nil,nil
end
G.SNAP_SKIP={slots=true,spring=true,dx=true,dy=true,dz=true,pkey=true}
J.FIRST={x=1,y=2,z=3}
function J.key_before(a,b)
local F=J.FIRST
local fa,fb=F[a],F[b]
if fa~=nil or fb~=nil then return(fa or 9)<(fb or 9)end
return a<b
end
function J.same(a,b)
if a==b then
if type(a)~="number"then return true end
if aE(a)~=aE(b)then return false end
if a==0 then return 1/a==1/b end
return true
end
if a~=a and b~=b then return true end
if type(a)=="table"and type(b)=="table"and#a==#b then
for i=1,#a do if not J.same(a[i],b[i])then return false end end
return true
end
return false
end
function J.buffer(ek)
local eC,n={},0
local CH,put=J.CH,J.put
local B={}
function B.int(v)
local z=v>=0 and(v<<1)or(((-v)<<1)-1)
repeat
local d=z&31
z=z>>5
if z>0 then d=d|32 end
n=n+1
eC[n]=CH[d]
until z==0
end
local int=B.int
function B.value(v)
if type(v)=="number"and v==v and v~=math.huge and v~=-math.huge and v~=0 then
if aE(v)=="integer"then int(0);int(v);return end
local m=v
local m7=v*64
for k=(m7==bj(m7))and 0 or 7,6 do
if m==bj(m)then
local el=b2(m)
if el==nil then break end
int(16+k);int(el)
return
end
m=m*2
end
local bits=aV("<i8",bH("<d",v))
int(10);int(bits>>32);int(bits&0xFFFFFFFF)
return
end
local Q={}
put(Q,v,ek)
for i=1,#Q do n=n+1;eC[n]=Q[i]end
end
function B.raw(text)n=n+1;eC[n]=text end
function B.text()return table.concat(eC,"",1,n)end
return B
end
function J.spend(k)
local W=J.W
if W==nil or W.co==nil then return end
W.left=W.left-k
if W.left<=0 and coroutine.running()==W.co then coroutine.yield("more")end
end
function J.encode_group(e,dI,owner,dJ)
local B=J.buffer(dI)
local int,value=B.int,B.value
local skip,same,bI=G.SNAP_SKIP,J.same,J.spend
local dK,nv={},0
local a2,aL=0,0
local function bk(list)
if list==nil then int(-1);return end
local c1,keys={},{}
for i,v in ipairs(list)do
for k in pairs(v)do
if not c1[k]and not skip[k]then
if type(k)~="string"then error("snap: a vertex key")end
c1[k]=true
keys[#keys+1]=k
end
end
if i%256==0 then bI(32)end
end
table.sort(keys,J.key_before)
local nk=#keys
if nk>24 then error("snap: a vertex of many fields")end
int(nk)
for j=1,nk do int(dI(keys[j]))end
int(#list)
local c2={}
for i,v in ipairs(list)do
local id=dK[v]
if id~=nil then
int(id)
else
local o=owner[v]
if o~=nil and o~=dJ then error("snap: a vertex of two chunks")end
owner[v]=dJ
nv=nv+1
dK[v]=nv
local bJ,bit=0,1
for j=1,nk do
local x,p=v[keys[j]],c2[j]
local aM
if x==p then
aM=type(x)=="number"and(aE(x)~=aE(p)or(x==0 and 1/x~=1/p))
elseif type(x)=="table"then
aM=not same(x,p)
else
aM=not(x~=x and p~=p)
end
if aM then bJ=bJ|bit end
bit=bit<<1
end
int(-1-bJ)
bit=1
for j=1,nk do
if bJ&bit~=0 then
local x=v[keys[j]]
value(x)
c2[j]=x
end
bit=bit<<1
end
end
a2=a2+1
if a2>=32 then a2=0;bI(32)end
end
end
local function bu(list)
if list==nil then int(-1);return end
int(#list)
local l1=0
for i,t in ipairs(list)do
local a=t[1]
int(a-l1);int(t[2]-a);int(t[3]-a)
l1=a
aL=aL+1
if aL>=256 then aL=0;bI(64)end
end
end
int(e.node);int(e.chunk)
value(e.removed);value(e.paint)
bk(e.verts);bu(e.mtris)
local c3=e.kids or{}
int(#c3)
for _,k in ipairs(c3)do
value(k.removed);value(k.paint)
bk(k.verts);bu(k.mtris)
end
return B.text(),nv
end
function J.encode_col(src,eo)
local B=J.buffer(eo)
local int,value,dm=B.int,B.value,J.spend
local hidden={}
for i,p in ipairs(src.hidden)do hidden[i]=p end
table.sort(hidden)
int(#hidden)
local c4=0
for _,p in ipairs(hidden)do int(p-c4);c4=p end
int(#src.own)
local lx,ly,lz=0,0,0
for i,t in ipairs(src.own)do
value(t.type);value(t.force);value(t.room);value(t.tag)
value(t.key~=nil and t.key[1]or nil);value(t.key~=nil and t.key[2]or nil)
local a,b,c=t.a,t.b,t.c
int(a.x-lx);int(a.y-ly);int(a.z-lz)
int(b.x-a.x);int(b.y-a.y);int(b.z-a.z)
int(c.x-a.x);int(c.y-a.y);int(c.z-a.z)
lx,ly,lz=a.x,a.y,a.z
if i%64==0 then dm(64)end
end
local a3=src.cover
value(a3~=nil)
if a3~=nil then
for _,map in ipairs({a3.cells,a3.teams})do
local n=0
for _ in pairs(map)do n=n+1 end
int(n)
for k,v in pairs(map)do value(k);value(v)end
end
end
return B.text()
end
function J.encode_head(src,ct,cJ)
local B=J.buffer(function()error("snap: a string in the head")end)
local int=B.int
int(G.SNAP_VERSION);int(src.upto);int(src.print)
int(src.applied or 0);int(src.capRefused or 0)
int(#ct)
for _,s in ipairs(ct)do
int(#s)
for i=1,#s do int(string.byte(s,i))end
end
int(#src.marks)
local lq=0
for _,m in ipairs(src.marks)do
int(m.q-lq);lq=m.q
int(#m.wire)
B.raw(m.wire)
end
int(cJ)
return B.text()
end
function G.snap_encode(src)
local c5,a4={},{}
local function dL(s)
local i=c5[s]
if i==nil then a4[#a4+1]=s;i=#a4;c5[s]=i end
return i
end
local bl,owner={},{}
for dM,e in ipairs(src.chunks)do bl[dM]=J.encode_group(e,dL,owner,dM)end
local col=J.encode_col(src,dL)
return J.encode_head(src,a4,#bl)..col..table.concat(bl)
end
function G.snap_decode_head(text)
if type(text)~="string"then return nil end
local at,v=1,nil
local function int()
if at==nil then return nil end
v,at=P(text,at)
if at==nil then return nil end
return v
end
local version,bK,lp,cK,refused=int(),int(),int(),int(),int()
if version~=G.SNAP_VERSION or bK==nil or bK<1 or lp==nil then return nil end
local bL=int()
if bL==nil or bL<0 or bL>4096 then return nil end
local c6={}
for i=1,bL do
local cu=int()
if cu==nil or cu<0 or cu>256 then return nil end
local bytes={}
for j=1,cu do
local b=int()
if b==nil or b<0 or b>255 then return nil end
bytes[j]=string.char(b)
end
c6[i]=table.concat(bytes)
end
local aI={upto=bK,print=lp,applied=cK,capRefused=refused,strs=c6,marks={},
hidden={},own={}}
local n=int()
if n==nil or n<0 then return nil end
local q=0
for i=1,n do
local d,bw=int(),int()
if bw==nil or bw<1 or bw>256 or at+bw-1>#text then return nil end
q=q+d
local c7=string.sub(text,at,at+bw-1)
at=at+bw
local c8=G.unpack(c7)
if c8==nil or c8.op~="decal"or q<1 or q>bK then return nil end
c8.q,c8.wire=q,c7
aI.marks[i]=c8
end
aI.groups=int()
if at==nil or aI.groups==nil or aI.groups<0 then return nil end
aI.text,aI.bodyAt=text,at
return aI
end
function G.snap_decode_body(av)
local text,cf=av.text,av.strs
local at,v=av.bodyAt,nil
local get=J.get
local function int()
if at==nil then return nil end
v,at=P(text,at)
if at==nil then return nil end
return v
end
local function aA()
if at==nil then return nil end
local x
x,at=get(text,at,cf)
return x
end
local hidden,own={},{}
local n=int()
if n==nil or n<0 then return false end
local p=0
for i=1,n do
local d=int()
if d==nil then return false end
p=p+d
hidden[i]=p
end
n=int()
if n==nil or n<0 then return false end
local ep,eq,er=0,0,0
for i=1,n do
local t={type=aA(),force=aA(),room=aA(),tag=aA()}
local kq,ks=aA(),aA()
if kq~=nil then t.key={kq,ks}end
local cL,cM,cN=int(),int(),int()
local eH,by,eI=int(),int(),int()
local eJ,eK,es=int(),int(),int()
if es==nil then return false end
cL,cM,cN=cL+ep,cM+eq,cN+er
t.a={x=cL,y=cM,z=cN}
t.b={x=cL+eH,y=cM+by,z=cN+eI}
t.c={x=cL+eJ,y=cM+eK,z=cN+es}
ep,eq,er=cL,cM,cN
own[i]=t
if i%64==0 then T.breath(26,"snap.read")end
end
local a5=nil
if aA()==true then
a5={cells={},teams={}}
for _,map in ipairs({a5.cells,a5.teams})do
local m=int()
if m==nil or m<0 then return false end
for _=1,m do
local k=aA()
local x=aA()
if at==nil or k==nil then return false end
map[k]=x
end
end
end
if at==nil then return false end
local bM
local a6,aN=0,0
local function cg()
local nk=int()
if nk==nil then return nil,false end
if nk==-1 then return nil,true end
if nk<0 or nk>24 then return nil,false end
local keys={}
for i=1,nk do
local id=int()
if id==nil or cf[id]==nil then return nil,false end
keys[i]=cf[id]
end
local count=int()
if count==nil or count<0 then return nil,false end
local list,c9={},{}
for i=1,count do
local bN=int()
if bN==nil then return nil,false end
if bN>0 then
local et=bM[bN]
if et==nil then return nil,false end
list[i]=et
else
local dZ=-1-bN
local vv,bit={},1
for j=1,nk do
local x
if dZ&bit~=0 then
x=aA()
if at==nil then return nil,false end
c9[j]=x
else
x=c9[j]
end
if type(x)=="table"then local c={};for w=1,#x do c[w]=x[w]end;x=c end
vv[keys[j]]=x
bit=bit<<1
end
bM[#bM+1]=vv
list[i]=vv
end
a6=a6+1
if a6>=64 then a6=0;T.breath(160,"snap.read")end
end
return list,true
end
local function cO(bn)
local count=int()
if count==nil then return nil,false end
if count==-1 then return nil,true end
if count<0 then return nil,false end
local list,eu={},0
for i=1,count do
local eM,eN,ew=int(),int(),int()
if ew==nil then return nil,false end
local a=eu+eM
local b,c=a+eN,a+ew
if a<1 or b<1 or c<1 or a>bn or b>bn or c>bn then return nil,false end
list[i]={a,b,c}
eu=a
aN=aN+1
if aN>=128 then aN=0;T.breath(40,"snap.read")end
end
return list,true
end
local function piece(e)
e.removed,e.paint=aA(),aA()
local ok
e.verts,ok=cg()
if not ok then return false end
e.mtris,ok=cO(e.verts~=nil and#e.verts or 0)
return ok and at~=nil
end
local b3={}
for i=1,av.groups do
bM={}
local e={node=int(),chunk=int(),kids={}}
if e.chunk==nil or not piece(e)then return false end
local nk=int()
if nk==nil or nk<0 then return false end
for j=1,nk do
local k={}
if not piece(k)then return false end
e.kids[j]=k
end
b3[i]=e
end
if at~=#text+1 then return false end
av.hidden,av.own,av.cover,av.chunks,av.text,av.strs=hidden,own,a5,b3,nil,nil
return true
end
function G.snap_decode(text)
local ch=G.snap_decode_head(text)
if ch==nil or not G.snap_decode_body(ch)then return nil end
return ch
end
function G.snap_weight(L,d_)
local n=0
for q=1,d_ do
local d0=L.ev[q]
if d0~=nil and d0.op~="nop"and d0.op~="decal"then n=n+1 end
end
return n
end
G.SNAP_REPLAY_FRAMES=1800
G.REPLAY_WORK_FRAME=550
G.SNAP_UNITS_FRAME=42
G.SNAP_EVENT_WORK=7000
function G.snap_units(A,C)
local n=0
if A~=nil then
for _,eV in ipairs(A.nodes or{})do
for _,c in ipairs(eV.chunks or{})do if c.verts~=nil then n=n+#c.verts end end
end
for _,r in ipairs(A.ownRecs or{})do if not r.gone then n=n+1 end end
return n
end
if type(C)=="table"then
for _,c in ipairs(C.chunks or{})do
n=n+#(c.verts or{})
for _,ex in ipairs(c.kids or{})do n=n+#(ex.verts or{})end
end
return n+#(C.own or{})
end
return nil
end
function G.replay_frames(L)
local ci=0
for q=1,L.top or 0 do
local dn=L.ev[q]
if dn~=nil and dn.op~="nop"and dn.op~="decal"then ci=ci+(dn.cost or G.SNAP_EVENT_WORK)end
end
return ci/G.REPLAY_WORK_FRAME
end
function G.snap_pays(key)
local L=G.logs[key]
if L==nil or(L.top or 0)<1 or G.snap_weight(L,L.top)<G.SNAP_MIN then return false,0,nil end
local aO=G.replay_frames(L)
if aO<G.SNAP_REPLAY_FRAMES then return false,aO,nil end
local A=T.current
local cv=(A~=nil and G.my_key(A)==key)and G.snap_units(A)or G.snap_units(nil,G.cache[key])
local cj=cv~=nil and cv/G.SNAP_UNITS_FRAME or nil
return cj==nil or cj<aO,aO,cj
end
function G.snap_try(bO,key)
if not G.SNAP_ON then return false end
local L=G.logs[key]
if L==nil or not G.snap_pays(key)then return false end
G.snapOut[bO]={key=key,asked=T.frame}
G.snapStats.offered=G.snapStats.offered+1
return true
end
function G.snap_decline(aP,key)
G.snapOut[aP]=nil
return ak(aP,key,1,true)
end
function J.writer(key)
local L=G.logs[key]
if L==nil then return nil end
local W={key=key,L=L,groups={},bodies={},owner={},touched={},gid={},
strs={},slist={},restores=T.restoreCount,rounds=0}
W.sid=function(s)
local i=W.strs[s]
if i==nil then W.slist[#W.slist+1]=s;i=#W.slist;W.strs[s]=i end
return i
end
local A=T.current
if A~=nil and G.my_key(A)==key then
if not terrain.area_ready()or T.dl==nil or not T.dl.decoded(A)or A.colRecs==nil then return nil end
W.A=A
W.where={}
for eO,eS in ipairs(A.nodes or{})do
if eS.extraKey==nil then
local d1=0
for _,c in ipairs(eS.chunks or{})do
if c.root==nil then
d1=d1+1
W.where[c]={eO,d1}
if c.verts~=nil or c.removed then W.groups[#W.groups+1]=c end
end
end
end
end
T.snapTouch=function(c)
local root=c.root or c
if W.where[root]~=nil then W.touched[root]=true end
end
else
local C=G.cache[key]
if C==nil or C.L~=L or C.round~=G.round or(C.upto or 0)<1 or C.chunks==nil
or not aj(L,C.upto)then
return nil
end
W.C=C
for _,e in ipairs(C.chunks)do W.groups[#W.groups+1]=e end
end
W.co=coroutine.create(function()return J.write_all(W)end)
return W
end
function J.write_group(W,g)
local b4=W.gid[g]
if b4==nil then b4=#W.bodies+1;W.gid[g]=b4 end
local e=g
if W.A~=nil then
local w=W.where[g]
e={node=w[1],chunk=w[2],removed=g.removed,paint=g.paint,verts=g.verts,mtris=g.mtris,
kids=g.kids}
end
W.bodies[b4]=J.encode_group(e,W.sid,W.owner,b4)
J.spend(2)
end
function J.write_all(W)
for _,g in ipairs(W.groups)do J.write_group(W,g)end
if W.C~=nil then
local C=W.C
W.src={upto=C.upto,print=C.print,hidden=C.hidden,own=C.own,cover=C.cover,
applied=C.applied,capRefused=C.capRefused}
W.col=J.encode_col(W.src,W.sid)
return"ready"
end
local A=W.A
while true do
local t=W.touched
W.touched={}
for root in pairs(t)do
if root.verts~=nil or root.removed then J.write_group(W,root)end
end
while T.job~=nil or A.plan~=nil do coroutine.yield("more")end
local cP=A.applied
local hidden,own,_,dp=G.snap_gather(A)
local src={upto=(A.nextQ or 1)-1,print=ah(A),hidden=hidden,own=own,cover=dp,
applied=A.applied,capRefused=A.capRefused}
local col=J.encode_col(src,W.sid)
if A.applied==cP and T.job==nil and A.plan==nil and next(W.touched)==nil then
W.src,W.col=src,col
return"ready"
end
W.rounds=W.rounds+1
coroutine.yield("more")
end
end
function J.write_step(W)
if T.restoreCount~=W.restores then return nil,"restore"end
if W.C~=nil and G.cache[W.key]~=W.C then return nil,"cache"end
if W.A~=nil and T.current~=W.A then return nil,"left"end
if W.rounds>30 then return nil,"busy"end
W.left=G.SNAP_ENCODE_UNITS
J.W=W
local ok,dN=coroutine.resume(W.co)
J.W=nil
if not ok then return nil,tostring(dN)end
if dN~="ready"then return"more"end
local src=W.src
if src.upto<1 or not aj(W.L,src.upto)then return nil,"log"end
src.marks={}
for q=1,src.upto do
local dq=W.L.ev[q]
if dq~=nil and dq.op=="decal"and dq.wire~=nil then src.marks[#src.marks+1]={q=q,wire=dq.wire}end
end
W.upto=src.upto
W.text=J.encode_head(src,W.slist,#W.bodies)..W.col..table.concat(W.bodies)
return"done"
end
function J.stop_writer()
G.snapWriter=nil
T.snapTouch=nil
end
function G.snap_tick()
if next(G.snapOut)==nil then
if G.snapWriter~=nil then J.stop_writer()end
return
end
local bP=OF.util
if bP==nil or not bP.is_host()then G.snapOut={};J.stop_writer();return end
local W=G.snapWriter
if W==nil then
for bQ,ey in pairs(G.snapOut)do
if ey.parts==nil then
W=J.writer(ey.key)
if W~=nil then G.snapWriter=W;break end
if T.frame-ey.asked>G.SNAP_HOST_WAIT or(T.current==nil or G.my_key(T.current)~=ey.key)then
G.snap_decline(bQ,ey.key)
end
end
end
end
if W~=nil then
local ok,cw,why=pcall(J.write_step,W)
if not ok or cw==nil or(cw=="done"and(#W.text+G.SNAP_PART*G.SNAP_PER_PACKET-1)
//(G.SNAP_PART*G.SNAP_PER_PACKET)>G.SNAP_PACKETS_MAX)then
G.snapWhyHost=ok and(why or"size")or tostring(cw)
G.snapStats.refused=G.snapStats.refused+1
J.stop_writer()
for bR,eP in pairs(G.snapOut)do
if eP.key==W.key and eP.parts==nil then G.snap_decline(bR,eP.key)end
end
elseif cw=="done"then
J.stop_writer()
G.snapSerial=(G.snapSerial%1048575)+1
local parts={}
for i=1,#W.text,G.SNAP_PART do parts[#parts+1]=string.sub(W.text,i,i+G.SNAP_PART-1)end
G.snapStats.sent=G.snapStats.sent+1
G.snapStats.chars=G.snapStats.chars+#W.text
for _,dr in pairs(G.snapOut)do
if dr.key==W.key and dr.parts==nil then
dr.parts,dr.len,dr.upto,dr.at,dr.h,dr.top=parts,#W.text,W.upto,1,G.snapSerial,W.L.top
dr.m=(#parts+G.SNAP_PER_PACKET-1)//G.SNAP_PER_PACKET
end
end
else
local wanted=false
for _,eT in pairs(G.snapOut)do if eT.key==W.key and eT.parts==nil then wanted=true end end
if not wanted then J.stop_writer()end
end
end
for X,bx in pairs(G.snapOut)do
local ez=gNetworkPlayers~=nil and gNetworkPlayers[X]or nil
if ez==nil or ez.connected==false then
G.snapOut[X]=nil
elseif bx.parts==nil then
if bx.told==nil or T.frame-bx.told>=G.SNAP_TELL_FRAMES then
bx.told=T.frame
bP.send_to_player(X,{ofp=G.PACKET,k="n",s=bx.key,i=0,r=G.round})
end
elseif bx.parts~=nil then
for _=1,G.SNAP_PER_FRAME do
local i=bx.at
if i>bx.m then break end
local data={ofp=G.PACKET,k="n",s=bx.key,q=bx.upto,t=bx.top,r=G.round,
h=bx.h,i=i,m=bx.m,l=bx.len}
for j=1,G.SNAP_PER_PACKET do
local part=bx.parts[(i-1)*G.SNAP_PER_PACKET+j]
if part==nil then break end
data["n"..j]=part
end
bP.send_to_player(X,data)
G.snapStats.packets=G.snapStats.packets+1
bx.at=i+1
end
if bx.at>bx.m then
G.snapOut[X]=nil
ak(X,bx.key,bx.upto+1)
end
end
end
end
function G.snap_waiting(A)
return A~=nil and A.snapWait~=nil and T.frame-A.snapWait<G.SNAP_WAIT_FRAMES
end
function G.snap_take(key,data)
local A0=T.current
if tonumber(data.i)==0 then
if A0~=nil and A0.snapWait~=nil and G.my_key(A0)==key then A0.snapWait=T.frame end
return true
end
local h,m,i,q,dO=tonumber(data.h),tonumber(data.m),tonumber(data.i),tonumber(data.q),tonumber(data.l)
if h==nil or m==nil or i==nil or q==nil or dO==nil then return false end
if m<1 or m>G.SNAP_PACKETS_MAX or i<1 or i>m or q<1 or q>G.Q_MAX then return false end
if tonumber(data.r)~=G.round and string.sub(key,1,2)~="w|"then return false end
local I=G.snapIn[key]
if I==nil or I.h~=h or I.m~=m or I.q~=q then
I={h=h,m=m,q=q,len=dO,t=tonumber(data.t),parts={},got=0}
G.snapIn[key]=I
end
I.at=T.frame
local A=T.current
if A~=nil and A.snapWait~=nil and G.my_key(A)==key then A.snapWait=T.frame end
if I.parts[i]==nil then
local bits={}
for j=1,G.SNAP_PER_PACKET do
local s=data["n"..j]
if type(s)~="string"then break end
bits[#bits+1]=s
end
I.parts[i]=table.concat(bits)
I.got=I.got+1
end
if I.got<I.m then return true end
G.snapIn[key]=nil
return G.snap_install(key,I)
end
function G.snap_install(key,I)
local text=table.concat(I.parts)
local ag=#text==I.len and G.snap_decode_head(text)or nil
local A=T.current
local here=A~=nil and G.my_key(A)==key
if ag==nil or ag.upto~=I.q then
G.snapStats.refused=G.snapStats.refused+1
return G.snap_fallback(key,"parts")
end
if here and((A.nextQ or 1)>1 or A.plan~=nil or(T.job~=nil and T.jobArea==A))then
A.snapWait=nil
return false
end
local L=am(key)
if G.NOP==nil then G.NOP=G.pack({op="nop"})end
G.NOP_EV=G.NOP_EV or{op="nop",wire=G.NOP}
local cx={}
for _,eA in ipairs(ag.marks)do cx[eA.q]=eA end
for q=1,ag.upto do
if L.ev[q]==nil then L.ev[q]=cx[q]or G.NOP_EV end
end
if ag.upto>L.top then L.top=ag.upto end
if I.t~=nil and I.t<=G.Q_MAX and I.t>L.top then L.top=I.t end
L.partial=math.max(L.partial or 0,ag.upto)
ag.key,ag.L,ag.round,ag.why,ag.at=key,L,G.round,"snap",T.frame
U(key)
G.cache[key]=ag
G.cacheOrder[#G.cacheOrder+1]=key
G.snapStats.used=G.snapStats.used+1
if here then A.cacheTried,A.snapWait=nil,nil end
return true
end
function G.snap_lost(A,L)
if L.partial==nil or(A.nextQ or 1)>L.partial or A.plan~=nil or A.cacheTried==nil then return false end
G.snap_fallback(G.my_key(A),"replay")
return true
end
function G.snap_fallback(key,why)
G.snapStats.fallback=G.snapStats.fallback+1
G.snapWhy=why
G.snapIn[key]=nil
local L=G.logs[key]
if L~=nil and L.partial~=nil then G.logs[key]=nil end
local C=G.cache[key]
if C~=nil and C.why=="snap"then U(key)end
local A=T.current
if A~=nil and G.my_key(A)==key then
aa(A)
A.snapWait,A.snapNo,A.cacheTried=nil,true,true
if T.frame-(A.born or T.frame)>G.ASK_AFTER then A.askedLog=true;G.ask_log(A)end
end
return false
end
function G.on_packet(data)
if type(data)~="table"or data.ofp~=G.PACKET then return end
local aW=OF.util
if aW==nil then return end
local key=data.s
if type(key)~="string"or#key>32 then return end
if aW.is_host()then
local O,aw=aW.asked_by(data)
if O==nil then return end
if data.k=="a"then
local ck=G.unpack(data.e1)
if ck==nil then return end
local bS,area=G.split_key(key)
if key~=G.log_key(bS,area)then return end
local dt=gNetworkPlayers[O]
if dt~=nil then
local da=string.format("%.0f:%.0f:%.0f",dt.currLevelNum or 0,dt.currAreaIndex or 0,dt.currActNum or 0)
if da~=area then return end
end
if not G.may_edit(key,O)then return end
if ck.op=="undo"then
if T.undo~=nil and G.rank_may(ck,O,bS)then
T.undo.client_ask(key,O,aw,ck.dir)
end
return
end
if not G.client_may(ck,aw)then
G.refusedHost=G.refusedHost+1
return
end
if not G.rank_may(ck,O,bS)then
G.refusedRank=(G.refusedRank or 0)+1
return
end
G.host_accept(key,ck,aw)
elseif data.k=="l"then
if G.log_ask_ok(O)then
if not(tonumber(data.w)==1 and(tonumber(data.q)or 1)<=1 and G.snap_try(O,key))then
ak(O,key,tonumber(data.q)or 1,tonumber(data.w)==1)
end
end
end
return
end
if data.k=="x"then
if aW.from_host_effect(data)then
if key~="w"and string.sub(key,1,2)=="w|"then G.forget_area_log(key)
else G.forget_world_logs()end
end
return
end
if data.k=="h"then
if T.undo~=nil and T.undo.on_reply~=nil then T.undo.on_reply(data)end
return
end
if data.k=="n"then
if aW.from_host_effect(data)then G.snap_take(key,data)end
return
end
if data.k~="e"then return end
if not aW.from_host_effect(data)then return end
if tonumber(data.w)==0 then
local A=T.current
if A~=nil and A.snapWait~=nil and G.my_key(A)==key then A.snapWait=nil end
end
if tonumber(data.r)~=nil and tonumber(data.r)~=G.round then
if tonumber(data.r)>G.round then
for k in pairs(G.logs)do
if string.sub(k,1,2)~="w|"then G.logs[k]=nil end
end
G.round=tonumber(data.r)
if terrain.scope()~="w"then aa(T.current)end
G.behindSince=nil
elseif not G.host_round_is_behind(tonumber(data.r))then
return
end
end
local q0=tonumber(data.q)
if q0==nil or q0<1 or q0>G.Q_MAX then return end
local run=tonumber(data.z)
if run~=nil then
if G.NOP==nil then G.NOP=G.pack({op="nop"})end
G.NOP_EV=G.NOP_EV or{op="nop",wire=G.NOP}
local L=am(key)
for q=q0,q0+math.min(math.max(run,0),G.NOP_RUN_MAX)-1 do
if L.ev[q]==nil then
L.ev[q]=G.NOP_EV
if q>L.top then L.top=q end
end
end
end
for n=1,G.PER_PACKET do
local cl=data["e"..n]
if cl==nil then break end
local du=G.unpack(cl)
if du~=nil then
du.q=q0+n-1
du.wire=cl
store(key,du)
end
end
local top=tonumber(data.t)
if top~=nil and top<=G.Q_MAX then
local L=am(key)
if top>L.top then L.top=top end
end
G.after_store(key)
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET,{fields={s="str",k="str",q="int?",r="int?",t="int?",z="int?",
w="int?",h="int?",i="int?",m="int?",l="int?"}},
G.on_packet)
end
terrain.on("area",function()
local A=T.current
if A~=nil then G.pump(A,G.PUMP_MS)end
end)
G.KEEP_PATH="terrain/world.txt"
G.KEEP_FORM="ofterr1"
G.KEEP_OPS={sculpt=true,paint=true,stamp=true,brush=true}
G.kept=G.kept or{read=false,areas={},touched={},restored={},ever={},loads=0,loadMs=0}
local function cQ(make)
if not OF.util.asks(OF.fsb,"fs")then return nil end
return(OF.fsb.fs(make))
end
function G.kept_read()
local K=G.kept
if K.read then return K.areas end
K.read=true
local eB=cQ(false)
if eB==nil then return K.areas end
local text=OF.fsb.quiet(function()
local file=eB:get_file(G.KEEP_PATH)
if file==nil then return nil end
file:set_text_mode(true)
file:rewind()
return file:read_string()
end)
if type(text)~="string"or string.sub(text,1,#G.KEEP_FORM+1)~=G.KEEP_FORM.."\n"then
return K.areas
end
for key,d2 in string.gmatch(text,"\n([^\t\n]+)\t([^\n]+)")do
local list=K.areas[key]
if list==nil then list={};K.areas[key]=list end
list[#list+1]=d2
end
return K.areas
end
local function aQ(key)
if type(key)~="string"or string.sub(key,1,2)~="w|"then return end
if OF.util==nil or not OF.util.is_host()or OF.fsb==nil then return end
G.kept.touched[key]=true
G.kept.ever[key]=true
OF.fsb.mark("terrain")
end
G.keep_touch=aQ
local bT=G.after_store
function G.after_store(key)
aQ(key)
return bT(key)
end
local bq=G.forget_world_logs
function G.forget_world_logs(...)
local K=G.kept
if OF.util.asks(OF.util,"is_host")and OF.util.is_host()and OF.util.asks(OF.fsb,"mark")then
G.kept_read()
for key in pairs(K.areas)do K.touched[key]=true end
K.areas={}
OF.fsb.mark("terrain")
end
return bq(...)
end
function G.kept_write(fs)
local K=G.kept
if next(K.touched)==nil then return nil end
G.kept_read()
for key in pairs(K.touched)do
local L=G.logs[key]
if L==nil then
K.areas[key]=nil
else
local list={}
for q=1,L.top or 0 do
local dv=L.ev[q]
if dv~=nil and G.KEEP_OPS[dv.op]and dv.wire~=nil then list[#list+1]=dv.wire end
end
K.areas[key]=#list>0 and list or nil
end
end
K.touched={}
local keys={}
for key in pairs(K.areas)do keys[#keys+1]=key end
table.sort(keys)
local out={G.KEEP_FORM}
for _,key in ipairs(keys)do
for _,d3 in ipairs(K.areas[key])do out[#out+1]=key.."\t"..d3 end
end
local text=table.concat(out,"\n").."\n"
return OF.fsb.quiet(function()
local file=fs:get_file(G.KEEP_PATH)
if#keys==0 then
if file~=nil then fs:delete_file(G.KEEP_PATH)end
return true
end
if file==nil then file=fs:create_file(G.KEEP_PATH,true)end
if file==nil then return false end
file:set_text_mode(true)
file:set_compression(6)
file:rewind()
local size=tonumber(file.size)or 0
if size>0 then file:erase(size)end
file:rewind()
return file:write_string(text)==true
end)==true
end
if OF.fsb~=nil then OF.fsb.register("terrain",G.kept_write)end
function G.kept_restore(key)
local K=G.kept
if K.restored[key]or K.ever[key]then return 0 end
K.restored[key]=true
if OF.util==nil or not OF.util.is_host()then return 0 end
local list=G.kept_read()[key]
if list==nil then return 0 end
local L=G.logs[key]
if L~=nil and(L.top or 0)>0 then return 0 end
local again={}
for _,d4 in ipairs(list)do
local d5=G.unpack(d4)
if d5~=nil and G.KEEP_OPS[d5.op]then
local a=G.host_number(key,d5,true)
if a~=nil then again[#again+1]=a end
end
end
if#again>0 and G.host_send~=nil then pcall(G.host_send,key,again)end
return#again
end
function G.load_whole()
if terrain.scope()~="w"then return 0 end
local A=T.current
if A==nil or A.key~=terrain.area_key()then return 0 end
local key=G.my_key(A)
G.kept_restore(key)
local L=G.logs[key]
if L==nil or(L.top or 0)<(A.nextQ or 1)then return 0 end
local dw=T.now()
if T.dl~=nil and not T.dl.decoded(A)then T.dl.finish(A)end
if A.colGrid==nil and T.col~=nil and T.col.index~=nil then T.col.index(A)end
local n=G.pump(A)
local K=G.kept
K.loads=K.loads+1
K.loadMs=(T.now()-dw)*1000
K.loadEvents=n
return n
end
if hook_event~=nil and HOOK_ON_LEVEL_INIT~=nil then
hook_event(HOOK_ON_LEVEL_INIT,function()pcall(G.load_whole)end)
end
function G.stats(A)
local L=A~=nil and G.logs[G.my_key(A)]or nil
return{log=L~=nil and L.top or 0,applied=A~=nil and((A.nextQ or 1)-1)or 0,
refusedHost=G.refusedHost,round=G.round}
end
function terrain.net_ready()
return true
end
