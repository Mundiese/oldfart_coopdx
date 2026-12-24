OF.syncaudit=OF.syncaudit or{}
local G=OF.syncaudit
G.BUCKETS=64
G.fenceTook=nil
G.HOT=2.0
G.GRACE=1.5
G.REPAIR_GAP=5.0
G.PERIOD_ACTIVE=5.0
G.PERIOD_LOBBY=20.0
G.SPACING=1/3
G.WALK_EVERY=0.5
G.BURST_WRITES=8
G.BURST_DELAY=2.5
G.BURST_CONFIRM=1.5
G.SETTLE_GAP=5.0
G.FENCE_EVERY=1.0
G.FENCE_FOR=16.0
G.FENCE_ASK=3.0
G.ANSWER_GAP=2.0
G.ASK_GAP=5.0
G.FIELD_MAX=240
G.LIST_FIELDS=8
G.skew=G.skew or 0
function G.clock()
local t
if clock_elapsed_f64~=nil then t=clock_elapsed_f64()elseif clock_elapsed~=nil then t=clock_elapsed()else t=(G.frame or 0)/30 end
return t+G.skew
end
G.now=G.clock()G.PACKET_PROBE="sa1"G.PACKET_DIFF="sa2"G.PACKET_REASSERT="sa4"G.PACKET_FENCE_ME="sa5"G.PACKET_FENCED="sa6"G.PACKET_ROSTER="sa7"G.VOLATILE={"ofGmElapsed","ofM_FloodAt","ofRunElapsed","ofVoteWait","ofMvLeft","ofPoll","ofReady","ofCountdown","ofM_HpFuse","ofM_HpFuses2","ofM_HpStartFuse",}G.VOLATILE_SET={}for _,key in ipairs(G.VOLATILE)do G.VOLATILE_SET[key]=true end
G.probesSent=G.probesSent or 0
G.probesHeard=G.probesHeard or 0
G.answersSent=G.answersSent or 0
G.answersHeard=G.answersHeard or 0
G.mismatchBuckets=G.mismatchBuckets or 0
G.mismatchRows=G.mismatchRows or 0
G.repaired=G.repaired or 0
G.reassertAsks=G.reassertAsks or 0
G.bursts=G.bursts or 0
G.settles=G.settles or 0
G.lastRepaired=G.lastRepaired or{}G.fencesHeard=G.fencesHeard or{}G.frame=G.frame or 0
local bi=0xffffffff
local byte=string.byte
local function b6(text)
local h=2166136261
for i=1,#text do
h=((h~byte(text,i))*16777619)&bi
end
return h
end
G.fnv=b6
local function tag(value)
local kind=type(value)if kind=="number"then
if value~=value then return nil end
if value>-9007199254740992 and value<9007199254740992
and value==math.floor(value)then
return string.format("n%.0f",math.floor(value))end
return string.format("n%.17g",value)elseif kind=="boolean"then
return value and"T"or"F"elseif kind=="string"then
if value==""then return nil end
return"s"..value
end
return nil
end
G.tag=tag
function G.key_hash(key,value)
local t=tag(value)if t==nil then return nil end
return b6(key.."\0"..t)end
local bj={}
function G.bucket_of(key)
local b=bj[key]if b==nil then
b=b6(key)%G.BUCKETS
bj[key]=b
end
return b
end
local function fold(cI)return(cI~(cI>>16))&0xffff
end
G.fold=fold
local bK=setmetatable({},{__mode="k"})
local function T(store)
local c=bK[store]if c==nil then
c={v={},h={},at={},bucketAt={},changedAt=nil,n=0,sum=0,bsum=nil}bK[store]=c
end
return c
end
G.cache_for=T
local function bx(c,key,old,bg,now,cc)
local b=cc and G.bucket_of(key)or nil
if old~=nil then
c.sum=(c.sum-old)&bi
if b~=nil then c.bsum[b]=(c.bsum[b]-old)&bi end
end
if bg~=nil then
c.sum=(c.sum+bg)&bi
if b~=nil then c.bsum[b]=(c.bsum[b]+bg)&bi end
end
c.h[key]=bg
c.at[key]=now
c.changedAt=now
if b~=nil then c.bucketAt[b]=now end
end
local function walk(store,now,keep,a3)
local c=T(store)if a3 and c.bsum==nil then
c.bsum={}for b=0,G.BUCKETS-1 do c.bsum[b]=0 end
end
local cv,c3=c.v,c.h
local n,changed,added=0,0,0
for key,value in pairs(store)do
n=n+1
if cv[key]~=value then
if cv[key]==nil then added=added+1 end
cv[key]=value
if type(key)=="string"and keep(key)then
local old=c3[key]
local b7=G.key_hash(key,value)if b7~=old then
bx(c,key,old,b7,now,a3)changed=changed+1
end
end
end
end
if n~=c.n or changed>0 or added>0 then
local bk=nil
for key in pairs(cv)do
if store[key]==nil then
bk=bk or{}bk[#bk+1]=key
end
end
for _,key in ipairs(bk or{})do
local old=c3[key]cv[key]=nil
if old~=nil then
bx(c,key,old,nil,now,a3)changed=changed+1
end
end
end
c.n=n
return c,changed
end
local function aU(key)return not G.VOLATILE_SET[key]end
local function bd(ck)return function(key)return ck[key]~=nil end
end
local bC={}
function G.digest_view(bl,now,cl)
local d={rows={},rowAt={},globals=bl.globals,stores=bl.rows,changed=0}if bl.globals~=nil then
local c,changed=walk(bl.globals,now,aU,true)d.changed=changed
d.sum,d.bucketAt=c.bsum,c.bucketAt
else
d.sum={}for b=0,G.BUCKETS-1 do d.sum[b]=0 end
d.bucketAt=bC
end
local cd=bd(cl or{})for c4,store in pairs(bl.rows or{})do
local c,changed=walk(store,now,cd,false)d.rows[c4],d.rowAt[c4]=c.sum,c.changedAt
d.changed=d.changed+changed
end
return d
end
local function aZ(t)if t==nil then return nil end
if OF.sync_store~=nil then return OF.sync_store(t)end
local b8=rawget(t,"_table")if type(b8)=="table"then return b8 end
return nil
end
function G.live_view()
local bD={globals=aZ(gGlobalSyncTable),rows={},li={}}if gPlayerSyncTable==nil or gNetworkPlayers==nil then return bD end
for cK=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[cK]if np~=nil and np.connected and np.globalIndex~=nil then
local store=aZ(gPlayerSyncTable[cK])if store~=nil then
bD.rows[np.globalIndex]=store
bD.li[np.globalIndex]=cK
end
end
end
return bD
end
local function bL()if OF.guard~=nil and type(OF.guard.ROW_OWNER)=="table"then return OF.guard.ROW_OWNER end
return{}end
function G.digest(now)
local cm=G.live_view()
local d=G.digest_view(cm,now or G.now,bL())d.li=cm.li
return d
end
local function U(value,width)return OF.traffic.b64_put(value,width)end
local function aa(text,at,width)return OF.traffic.b64_get(text,at,width)end
local function aX(n)return string.sub(OF.traffic.B64,n+1,n+1)end
local function aM(text,at)return aa(text,at,1)end
local function hot(at,now)return at~=nil and now-at<G.HOT
end
function G.encode_probe(d,now,seq,flags,bn)
local parts={}
local lo,hi=0,0
for b=0,G.BUCKETS-1 do
parts[#parts+1]=U(fold(d.sum[b]),3)if hot(d.bucketAt[b],now)or(bn~=nil and hot(bn[b],now))then
if b<32 then lo=lo|(1<<b)else hi=hi|(1<<(b-32))end
end
end
local all=flags~=nil and flags.j
local rows,bZ={},0
for cL=0,15 do
local cJ=d.rows[cL]if cJ~=nil and(all or not hot(d.rowAt[cL],now))then
bZ=bZ|(1<<cL)rows[#rows+1]=U(cJ,6)else
rows[#rows+1]=U(0,6)end
end
local data={ofp=G.PACKET_PROBE,seq=seq,gb=table.concat(parts),hm=U(lo,6)..U(hi,6),rw=table.concat(rows),rm=U(bZ,3)}if flags~=nil and flags.j then data.j=true end
if flags~=nil and flags.b then data.b=true end
return data
end
function G.decode_probe(data)if type(data)~="table"or type(data.gb)~="string"or type(data.rw)~="string"then return nil end
if#data.gb~=G.BUCKETS*3 or#data.rw~=16*6 then return nil end
local p={fold={},hot={},rows={},seq=data.seq,j=data.j==true,b=data.b==true}
local dj=aa(data.hm,1,6)or 0
local dl=aa(data.hm,7,6)or 0
for b=0,G.BUCKETS-1 do
p.fold[b]=aa(data.gb,b*3+1,3)if p.fold[b]==nil then return nil end
local bit=b<32 and((dj>>b)&1)or((dl>>(b-32))&1)p.hot[b]=bit==1
end
local cM=aa(data.rm,1,3)or 0
for cN=0,15 do
if(cM>>cN)&1==1 then p.rows[cN]=aa(data.rw,cN*6+1,6)end
end
return p
end
function G.compare(bE,d,now,cB,bh)
local a4,rows={},{}for b=0,G.BUCKETS-1 do
if(bh or not bE.hot[b])and fold(d.sum[b])~=bE.fold[b]and(bh or not hot(d.bucketAt[b],now))then
a4[#a4+1]=b
end
end
for ce=0,15 do
local bM=bE.rows[ce]if bM~=nil and d.rows[ce]~=nil and d.rows[ce]~=bM
and not(bh and ce==cB)and(bh or not hot(d.rowAt[ce],now))then
rows[#rows+1]=ce
end
end
return a4,rows
end
local function bN(h)return U(h&0xffffff,4)end
function G.encode_answer(d,cf,rows,seq)
local fields,current,used={},{},0
local aC,aD={},{}
local function fits(bz)
local full,u=#fields,used
for _,entry in ipairs(bz)do
if u>0 and u+#entry+1>G.FIELD_MAX then full,u=full+1,0 end
u=u+#entry+1
end
if full+1>G.LIST_FIELDS then return false end
for _,entry in ipairs(bz)do
if used>0 and used+#entry+1>G.FIELD_MAX then
fields[#fields+1]=table.concat(current,",")current,used={},0
end
current[#current+1]=entry
used=used+#entry+1
end
return true
end
local bO=d.globals~=nil and T(d.globals)or nil
local aY={}if bO~=nil then
for key,h in pairs(bO.h)do
local b=G.bucket_of(key)
local list=aY[b]if list==nil then list={};aY[b]=list end
list[#list+1]="@"..key..":"..bN(h)end
end
for _,b in ipairs(cf)do
local bA=aY[b]or{}table.sort(bA)if fits(bA)then aC[#aC+1]=aX(b)end
end
for _,cO in ipairs(rows)do
local store=d.stores~=nil and d.stores[cO]or nil
local aR={}if store~=nil then
local cC=aX(cO)for key,h in pairs(T(store).h)do
aR[#aR+1]=cC..key..":"..bN(h)end
end
table.sort(aR)if fits(aR)then aD[#aD+1]=aX(cO)end
end
if#current>0 then fields[#fields+1]=table.concat(current,",")end
if#aC==0 and#aD==0 then return nil end
local data={ofp=G.PACKET_DIFF,seq=seq or 0}if#aC>0 then data.gb=table.concat(aC)end
if#aD>0 then data.rr=table.concat(aD)end
for i,text in ipairs(fields)do
if text~=""then data["k"..i]=text end
end
return data
end
function G.decode_answer(data)if type(data)~="table"then return nil end
local a={buckets={},rows={},g={},r={}}if type(data.gb)=="string"then
for i=1,#data.gb do
local b=aM(data.gb,i)if b~=nil then a.buckets[b]=true end
end
end
if type(data.rr)=="string"then
for i=1,#data.rr do
local cD=aM(data.rr,i)if cD~=nil and cD<16 then a.rows[cD]=true;a.r[cD]={}end
end
end
for i=1,G.LIST_FIELDS do
local text=data["k"..i]if type(text)=="string"then
for entry in string.gmatch(text,"[^,]+")do
local b9,key,h=string.match(entry,"^(.)([%w_]+):(....)$")
local value=h~=nil and aa(h,1,4)or nil
if value~=nil then
if b9=="@"then
a.g[key]=value
else
local cP=aM(b9,1)if cP~=nil and a.r[cP]~=nil then a.r[cP][key]=value end
end
end
end
end
end
return a
end
G.STRAYS_MOST=8
G.straysLeft=G.straysLeft or 0
function G.known_global(key)
local guard=OF.guard
if type(key)~="string"or guard==nil then return false end
return(guard.owned~=nil and guard.owned[key]==true)or(guard.GUARDED_SET~=nil and guard.GUARDED_SET[key]==true)or(guard.DELEGATED~=nil and guard.DELEGATED[key]==true)end
function G.plan(d,a)
local out={globals={},rows={}}
local bP=d.globals~=nil and T(d.globals)or nil
if bP~=nil then
local cn={}for key,h in pairs(bP.h)do
if a.buckets[G.bucket_of(key)]then
cn[key]=true
if a.g[key]~=(h&0xffffff)then out.globals[#out.globals+1]=key end
end
end
local aE={}for key in pairs(a.g)do
if not cn[key]and aU(key)then
if G.known_global(key)then
if a.buckets[G.bucket_of(key)]then out.globals[#out.globals+1]=key end
elseif a.buckets[b6(key)%G.BUCKETS]then
aE[#aE+1]=key
end
end
end
table.sort(aE)for index=1,math.min(#aE,G.STRAYS_MOST)do
out.globals[#out.globals+1]=aE[index]end
G.straysLeft=G.straysLeft+math.max(0,#aE-G.STRAYS_MOST)end
for cE in pairs(a.rows)do
local store=d.stores~=nil and d.stores[cE]or nil
if store~=nil then
local mine=T(store).h
local bQ=a.r[cE]or{}for key,h in pairs(mine)do
if bQ[key]~=(h&0xffffff)then out.rows[#out.rows+1]={gi=cE,key=key}end
end
for key in pairs(bQ)do
if mine[key]==nil then out.rows[#out.rows+1]={gi=cE,key=key}end
end
end
end
table.sort(out.globals)table.sort(out.rows,function(x,y)if x.gi~=y.gi then return x.gi<y.gi end
return x.key<y.key
end)return out
end
local noted={}
local aV={}
local aq={}
local a5={}
local a9,ax=-1,0
local ab,ay=nil,nil
local ad,a_,a0=nil,nil,-1000000
local aN=0
local cursor=0
local aA=0
local O={}
local am={}
local aS={}G.volatileNotes=G.volatileNotes or 0
G.notesTaken=G.notesTaken or 0
local function ai(name)table.insert(G.lastRepaired,1,name)while#G.lastRepaired>5 do table.remove(G.lastRepaired)end
end
function G.note(bR,key,value)if not network_is_server()then return end
local now=G.now
if bR==gGlobalSyncTable and type(key)=="string"then
if G.VOLATILE_SET[key]then
G.volatileNotes=G.volatileNotes+1
return
end
noted[key]=now
aV[G.bucket_of(key)]=now
end
ad=now
G.notesTaken=G.notesTaken+1
if a9~=G.frame then a9,ax=G.frame,0 end
ax=ax+1
if ax==G.BURST_WRITES and ab==nil then
ab=now+G.BURST_DELAY
end
end
OF.syncaudit_note=G.note
local function b_(key,cache,now)
local at=math.max(noted[key]or-1000000,(cache~=nil and cache.at[key])or-1000000)return now-at<G.GRACE
end
G.REPAIRED_MOST=512
G.repairedNames=0
local N=0
local function co(name,now)
local at=aq[name]if at~=nil and now>=at and now-at<G.REPAIR_GAP then return false end
if at==nil then
N=N+1
if N>G.REPAIRED_MOST then
N=0
for key,was in pairs(aq)do
if now<was or now-was>=G.REPAIR_GAP then aq[key]=nil
else N=N+1 end
end
N=N+1
end
end
aq[name]=now
G.repairedNames=N
return true
end
function G.reassert_packet(now,fields)
local data={ofp=G.PACKET_REASSERT,seq=math.floor((now or 0)*1000)}for i,text in ipairs(fields or{})do data["k"..i]=text end
return data
end
function G.fence_me_packet(now)return{ofp=G.PACKET_FENCE_ME,seq=math.floor((now or 0)*1000)}end
local function bS(cQ,keys,now)if not OF.util.is_host()then return false end
if#keys==0 then return false end
local at=a5[cQ]if at~=nil and now-at<G.ASK_GAP then return false end
local cR=OF.util.local_from_global(cQ)if cR==nil or cR<=0 then return false end
a5[cQ]=now
local fields,current,used={},{},0
for _,key in ipairs(keys)do
if used+#key+1>G.FIELD_MAX then
if#fields>=3 then break end
fields[#fields+1]=table.concat(current,",")current,used={},0
end
current[#current+1]=key
used=used+#key+1
end
if#current>0 then fields[#fields+1]=table.concat(current,",")end
local data=G.reassert_packet(now,fields)G.reassertAsks=G.reassertAsks+1
return OF.util.send_to_player(cR,data)end
function G.repair(d,a,now)if not OF.util.is_host()then return 0 end
local plan=G.plan(d,a)
local cp=d.globals~=nil and T(d.globals)or nil
local fixed=0
for _,key in ipairs(plan.globals)do
if not b_(key,cp,now)and co("g:"..key,now)then
if OF.guard.force(gGlobalSyncTable,key,gGlobalSyncTable[key])then
fixed=fixed+1
ai(key)end
end
end
local ca={}
local b0=bL()for _,P in ipairs(plan.rows)do
local c5=d.li~=nil and d.li[P.gi]or OF.util.local_from_global(P.gi)
local store=d.stores[P.gi]
local cache=store~=nil and T(store)or nil
local cq=cache~=nil and cache.at[P.key]~=nil and now-cache.at[P.key]<G.GRACE
if c5~=nil and not cq then
local who=b0[P.key]if who=="mine"and P.gi~=0 then
ca[P.gi]=ca[P.gi]or{}table.insert(ca[P.gi],P.key)elseif who=="mine"then
if co(P.gi..":"..P.key,now)and OF.guard.reassert(P.key)then
fixed=fixed+1
ai(P.key.."[0]")end
elseif who~=nil and co(P.gi..":"..P.key,now)then
local row=gPlayerSyncTable[c5]if OF.guard.force(row,P.key,row[P.key])then
fixed=fixed+1
ai(P.key.."["..P.gi.."]")end
end
end
end
local asked=0
for dm,keys in pairs(ca)do
if bS(dm,keys,now)then asked=asked+1 end
end
G.repaired=G.repaired+fixed
return fixed+asked
end
local function aw(dn)
local cS=gNetworkPlayers[dn]if cS==nil or not cS.connected then return nil end
local cr=cS.globalIndex
if cr==nil or cr==0 or not am[cr]then return nil end
if OF.util.asks(OF.pass,"confirmed")and not OF.pass.confirmed(cr)then return nil end
return cr
end
local function aj(dp,d,now,flags)if not OF.util.is_host()then return false end
aA=aA+1
local data=G.encode_probe(d,now,aA,flags,aV)G.roster_fields(data)if OF.util.send_to_player(dp,data,true)then
G.probesSent=G.probesSent+1
return true
end
return false
end
function G.fence_start(X,av)if not OF.util.is_host()then return false end
if X==nil or av==nil or av<=0 then return false end
if O[X]~=nil and O[X].li==av then return true end
O[X]={li=av,from=G.now,next=G.now}am[X]=true
G.fencesHeard[X]=nil
return true
end
function G.fencing(br)return O[br]~=nil
end
function G.audited(bs)return am[bs]==true
end
local function bf()return OF.util.asks(OF.gamemodes,"is_running")and OF.gamemodes.is_running()==true
end
local ap,bo=nil,nil
local function aO()if ap==nil then ap=G.digest(bo)end
return ap
end
local function bF(now)if not OF.util.is_host()then return end
ap,bo=nil,now
for c6,f in pairs(O)do
local cT=OF.util.local_from_global(c6)if cT==nil or cT~=f.li or now-f.from>G.FENCE_FOR then
O[c6]=nil
elseif now>=f.next then
f.next=now+G.FENCE_EVERY
aj(cT,aO(),now,{j=true})end
end
if ab~=nil and now>=ab then
ab,ay=nil,now+G.BURST_CONFIRM
G.bursts=G.bursts+1
for c7=1,(MAX_PLAYERS or 16)-1 do
local c8=aw(c7)if c8~=nil and O[c8]==nil then aj(c7,aO(),now,{b=true})end
end
elseif ay~=nil and now>=ay then
ay=nil
for c9=1,(MAX_PLAYERS or 16)-1 do
local da=aw(c9)if da~=nil and O[da]==nil then aj(c9,aO(),now,{b=true})end
end
end
for cU,at in pairs(aS)do
if now>=at then
aS[cU]=nil
local cF=OF.util.local_from_global(cU)if cF~=nil and cF>0 and aw(cF)~=nil and O[cU]==nil then
aj(cF,aO(),now,{b=true})end
end
end
if now<aN then return end
local count=0
for dq=1,(MAX_PLAYERS or 16)-1 do
if aw(dq)~=nil then count=count+1 end
end
if count==0 then
aN=now+G.SPACING
return
end
local cs=bf()and G.PERIOD_ACTIVE or G.PERIOD_LOBBY
aN=now+math.max(G.SPACING,cs/count)for _=1,(MAX_PLAYERS or 16)-1 do
cursor=cursor%((MAX_PLAYERS or 16)-1)+1
local db=aw(cursor)if db~=nil and O[db]==nil then
aj(cursor,aO(),now,nil)return
end
end
end
local aH={}
local a1=-1000000
local ae,aI,aP=nil,nil,-1000000
local ao=-1000000
local aW=-1000000
local function bG()return network_global_index_from_local(0)end
local function bT(d,cg,rows,b1)if OF.util.is_host()then return false end
local data=G.encode_answer(d,cg,rows,b1)if data==nil then return false end
if OF.util.send_to_host(data)then
G.answersSent=G.answersSent+1
return true
end
return false
end
local function aJ(now)if OF.util.is_host()then return false end
if now-ao<G.FENCE_EVERY then return false end
ao=now
local t=OF.net~=nil and OF.net.fenceAt or nil
return OF.util.send_to_host({ofp=G.PACKET_FENCED,t=t or 0,why=OF.net~=nil and OF.net.fenceWhy or"matched"})end
local function bU(now)if OF.util.is_host()then return false end
if OF.net==nil or OF.net.fenced or ae~=nil then return false end
if now-aW<G.FENCE_EVERY then return false end
if not(OF.util.asks(OF.pass,"settled")and OF.pass.settled())then return false end
aW=now
G.fenceAsked=G.fenceAsked or now
return OF.util.send_to_host(G.fence_me_packet(now))end
function G.fence_closed(why)if OF.util.is_host()or why=="host"then return false end
if G.fenceAsked~=nil then G.fenceTook=G.now-G.fenceAsked end
ao=-1000000
return aJ(G.now)end
function G.check_fence(now)if ae==nil then return false end
if OF.net==nil or OF.net.fenced then return false end
local d=G.digest(now)
local a6,rows=G.compare(ae,d,now,bG(),true)if#a6==0 and#rows==0 then
OF.net.fence_close("matched")aJ(now)return true
end
if now-aI>=G.FENCE_ASK and now-aP>=G.FENCE_ASK then
aP=now
G.mismatchBuckets=G.mismatchBuckets+#a6
G.mismatchRows=G.mismatchRows+#rows
bT(d,a6,rows,ae.seq)end
return false
end
local function b2(data)if OF.util.is_host()then return end
if not OF.util.from_host(data)then return end
local az=G.decode_probe(data)if az==nil then return end
G.probesHeard=G.probesHeard+1
local now=G.now
G.roster_heard(data,now)if az.j then
if OF.net~=nil and OF.net.fenced then
aJ(now)return
end
ae=az
aI=aI or now
G.check_fence(now)return
end
local d=G.digest(now)
local ch,rows=G.compare(az,d,now,bG(),false)
local b3={}
local aF,aG={},{}for _,b in ipairs(ch)do
b3["b"..b]=true
if az.b or aH["b"..b]then aF[#aF+1]=b end
end
for _,cV in ipairs(rows)do
b3["r"..cV]=true
if az.b or aH["r"..cV]then aG[#aG+1]=cV end
end
aH=b3
if#aF==0 and#aG==0 then return end
if not az.b and now-a1<G.ANSWER_GAP then return end
a1=now
G.mismatchBuckets=G.mismatchBuckets+#aF
G.mismatchRows=G.mismatchRows+#aG
bT(d,aF,aG,az.seq)end
G.ANSWER_WINDOW=10.0
G.ANSWERS_MOST=8
G.answersDropped=G.answersDropped or 0
local ak,ag={},{}
local function bV(data)if not OF.util.is_host()then return end
if not OF.util.asks(OF.pass,"owner")then return end
local bp=OF.pass.owner(data.pk)if bp==nil then return end
local a=G.decode_answer(data)if a==nil then return end
local now=G.now
if ak[bp]==nil or now<ak[bp]or now-ak[bp]>=G.ANSWER_WINDOW then
ak[bp],ag[bp]=now,0
end
ag[bp]=ag[bp]+1
if ag[bp]>G.ANSWERS_MOST then
G.answersDropped=G.answersDropped+1
return
end
G.answersHeard=G.answersHeard+1
am[bp]=true
local cG=G.repair(G.digest(now),a,now)if cG>0 then aS[bp]=now+G.BURST_CONFIRM end
end
local function bt(data)if OF.util.is_host()then return end
if not OF.util.from_host(data)then return end
if not OF.util.asks(OF.guard,"reassert")then return end
for i=1,4 do
local text=data["k"..i]if type(text)=="string"then
for key in string.gmatch(text,"[%w_]+")do OF.guard.reassert(key)end
end
end
end
local function bW(data)if not OF.util.is_host()then return end
if not OF.util.asks(OF.pass,"owner")then return end
local cH=OF.pass.owner(data.pk)if cH==nil then return end
O[cH]=nil
am[cH]=true
G.fencesHeard[cH]={t=tonumber(data.t)or 0,why=data.why}end
local function bu(data)if not OF.util.is_host()then return end
if not OF.util.asks(OF.pass,"owner")then return end
local cW=OF.pass.owner(data.pk)if cW==nil then return end
G.fence_start(cW,OF.util.local_from_global(cW))end
OF.packet_kind(G.PACKET_PROBE,{fields={seq="int",gb="str",hm="str",rw="str",rm="str",j="bool?",b="bool?",rc="str?",rs="str?",re="int?"}},b2)
OF.packet_kind(G.PACKET_DIFF,{fields={seq="int",gb="str?",rr="str?",k1="str?"}},bV)
OF.packet_kind(G.PACKET_REASSERT,{fields={seq="int?",k1="str"}},bt)
OF.packet_kind(G.PACKET_FENCED,{fields={t="int?",why="str?"}},bW)
OF.packet_kind(G.PACKET_FENCE_ME,{fields={seq="int?"}},bu)G.SEAT_CONFIRM=10.0
OF.seatwatch=OF.seatwatch or{}
local J=OF.seatwatch
J.phantom=J.phantom or{}J.seen=J.seen or{}J.pend=J.pend or{}J.phantoms=J.phantoms or 0
J.reseats=J.reseats or 0
J.missing=J.missing or 0
J.rosters=J.rosters or 0
J.epoch=J.epoch or nil
local al={}
local bX=math.floor(G.clock()*1000)%2000000000
local serial={}
local ah=nil
local function aT()
local b4,parts=0,{}for dr=0,15 do parts[dr+1]=U(0,2)end
for dt=0,(MAX_PLAYERS or 16)-1 do
local ct=gNetworkPlayers[dt]if ct~=nil and ct.connected and ct.globalIndex~=nil and ct.globalIndex<16 then
local cu=ct.globalIndex
if serial[cu]==nil then serial[cu]=1 end
b4=b4|(1<<cu)parts[cu+1]=U(serial[cu]%4096,2)end
end
return b4,table.concat(parts)end
function G.roster_fields(data)if not OF.util.is_host()then return data end
local cX,ci=aT()data.rc,data.rs,data.re=U(cX,3),ci,bX
return data
end
local function aB()if not OF.util.is_host()then return 0 end
local bH=0
for dc=1,(MAX_PLAYERS or 16)-1 do
local cY=gNetworkPlayers[dc]
local dd=cY~=nil and cY.connected and cY.globalIndex or nil
if dd~=nil and am[dd]then
if OF.util.send_to_player(dc,G.roster_fields({ofp=G.PACKET_ROSTER}))then
bH=bH+1
end
end
end
J.rosters=J.rosters+bH
return bH
end
G.send_roster=aB
local function bI(de)
local cw=network_local_index_from_global(de)if cw==nil or cw<=0 or cw>=(MAX_PLAYERS or 16)then return nil end
local cZ=gNetworkPlayers[cw]if cZ==nil or not cZ.connected or cZ.globalIndex~=de then return nil end
return cw
end
local function aK()if OF.util.asks(OF.util,"forget_player_cache")then OF.util.forget_player_cache()end
end
local function bq(df,du)J.phantom[df]=du
aK()
OF.seat_replay(HOOK_ON_PLAYER_DISCONNECTED,gMarioStates[df])J.phantoms=J.phantoms+1
end
local function bw(cx,dg)if J.phantom[cx]==nil then
J.phantom[cx]=dg
aK()
OF.seat_replay(HOOK_ON_PLAYER_DISCONNECTED,gMarioStates[cx])end
J.phantom[cx]=nil
aK()
OF.seat_replay(HOOK_ON_PLAYER_CONNECTED,gMarioStates[cx])aH["r"..dg]=true
J.reseats=J.reseats+1
end
function G.reconcile(c_,cj,cb,now)if OF.util.is_host()then return 0 end
if cb~=J.epoch then
J.epoch=cb
for dv in pairs(J.seen)do J.seen[dv]=nil end
for dw in pairs(J.pend)do J.pend[dw]=nil end
end
local mine=bG()
local aQ=0
for gi=1,15 do
if gi~=mine then
local bB=(c_>>gi)&1==1
local li=bI(gi)
local s=cj[gi]
local b5=J.pend[gi]
local want=nil
if bB and li~=nil then
al[gi]=nil
if J.seen[gi]==nil and J.phantom[li]==nil then
J.seen[gi]=s
elseif J.seen[gi]~=s then
want="reseat"end
elseif li~=nil then
al[gi]=nil
if J.phantom[li]==nil then want="phantom"end
elseif bB then
J.seen[gi]=nil
if not al[gi]then want="missing"end
else
al[gi]=nil
J.seen[gi]=nil
end
if want==nil then
J.pend[gi]=nil
elseif b5==nil then
J.pend[gi]={kind=want,since=now}elseif now-b5.since>=G.SEAT_CONFIRM then
J.pend[gi]=nil
if want=="missing"then
al[gi]=true
J.missing=J.missing+1
elseif want=="phantom"then
bq(li,gi)J.seen[gi]=nil
aQ=aQ+1
else
bw(li,gi)J.seen[gi]=s
aQ=aQ+1
end
else
b5.kind=want
end
end
end
return aQ
end
function G.roster_heard(data,now)if OF.util.is_host()then return false end
if type(data.rc)~="string"or type(data.rs)~="string"or#data.rs~=32 then return false end
local cy=aa(data.rc,1,3)if cy==nil then return false end
local a7={}for c0=0,15 do
a7[c0]=aa(data.rs,c0*2+1,2)if a7[c0]==nil then return false end
end
J.rosters=J.rosters+1
G.reconcile(cy,a7,tonumber(data.re)or 0,now or G.now)return true
end
local function bY(data)if OF.util.is_host()then return end
if not OF.util.from_host(data)then return end
G.roster_heard(data,G.now)end
OF.packet_kind(G.PACKET_ROSTER,{fields={rc="str",rs="str",re="int"}},bY)
local function ba(m,cz)if OF.seatReplaying~=nil or m==nil or gNetworkPlayers==nil then return end
local c1=m.playerIndex
local dh=gNetworkPlayers[c1]
local cA=dh~=nil and dh.globalIndex or nil
if c1~=nil then J.phantom[c1]=nil end
if cA~=nil then
J.seen[cA],J.pend[cA]=nil,nil
if OF.util.is_host()then
if cz then serial[cA]=(serial[cA]or 0)+1 end
aB()ah=G.now+G.SEAT_CONFIRM+1
end
end
end
hook_event(HOOK_ON_PLAYER_CONNECTED,function(m)ba(m,true)end)
local function bJ(now)if ah~=nil and now>=ah then
ah=nil
aB()end
for dA in pairs(J.phantom)do
local m=gMarioStates[dA]
local o=m~=nil and m.marioObj or nil
if o~=nil then
o.header.gfx.node.flags=o.header.gfx.node.flags|GRAPH_RENDER_INVISIBLE
end
end
end
function G.seat_line()
local n=0
for _ in pairs(J.phantom)do n=n+1 end
return string.format("seats: phantoms %.0f (now %.0f), reseats %.0f, missing %.0f, rosters %.0f",J.phantoms,n,J.reseats,J.missing,J.rosters)end
function G.forget(R)if R==nil then return false end
am[R],O[R],a5[R]=nil,nil,nil
aS[R]=nil
ak[R],ag[R]=nil,nil
return true
end
hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)if m==nil or gNetworkPlayers==nil then return end
local di=gNetworkPlayers[m.playerIndex]G.forget(di~=nil and di.globalIndex or nil)ba(m,false)end)
local aL=nil
local function update()G.frame=G.frame+1
G.now=G.clock()
local now=G.now
if OF.util==nil then return end
bJ(now)
local a8=aL==nil or now-aL>=G.WALK_EVERY
local bb=aL==nil
if a8 then aL=now end
if OF.util.is_host()then
if a8 then
local d=G.digest(now)if d.changed>0 and not bb then ad=now end
if d.changed>=G.BURST_WRITES and ab==nil and not bb then
ab=now+G.BURST_DELAY
end
if ad~=nil and ad~=a_ and ab==nil
and now-ad>=G.BURST_DELAY and now-a0>=G.SETTLE_GAP then
a_,a0=ad,now
G.settles=G.settles+1
ab=now
end
end
bF(now)return
end
bU(now)if a8 then
if ae~=nil and OF.net~=nil and not OF.net.fenced then
G.check_fence(now)else
G.digest(now)end
end
end
hook_event(HOOK_UPDATE,update)
function G.report()return{probesSent=G.probesSent,probesHeard=G.probesHeard,answersSent=G.answersSent,answersHeard=G.answersHeard,mismatchBuckets=G.mismatchBuckets,mismatchRows=G.mismatchRows,repaired=G.repaired,reassertAsks=G.reassertAsks,reasserts=OF.guard~=nil and OF.guard.reasserts or nil,bursts=G.bursts,settles=G.settles,lastRepaired=table.concat(G.lastRepaired,", "),fenced=OF.net~=nil and OF.net.fenced or nil,fenceAt=OF.net~=nil and OF.net.fenceAt or nil,fenceWhy=OF.net~=nil and OF.net.fenceWhy or nil,fenceTimeouts=OF.net~=nil and OF.net.fenceTimeouts or nil,fenceTook=G.fenceTook,}end
function G.diag_line()
local r=G.report()
local a2="fence "..tostring(r.fenceWhy or"-")if r.fenceTook~=nil then a2=a2..string.format(" %.1fs",r.fenceTook)end
if(r.fenceTimeouts or 0)>0 then a2=a2..", timeouts "..r.fenceTimeouts end
local c2=r.lastRepaired~=""and(" ("..r.lastRepaired..")")or""if network_is_server()then
return string.format("probes %.0f, answers %.0f, repaired %.0f%s, owner asks %.0f, bursts %.0f, settles %.0f, %s",r.probesSent,r.answersHeard,r.repaired,c2,r.reassertAsks,r.bursts,r.settles,G.seat_line())end
return string.format("probes heard %.0f, answered %.0f, buckets %.0f, rows %.0f, re-sent %.0f, %s, %s",r.probesHeard,r.answersSent,r.mismatchBuckets,r.mismatchRows,r.reasserts or 0,a2,G.seat_line())end
