OF=OF or{}
OF.secret=OF.secret or{}
local G=OF.secret
G.PULSE_EVERY=30
G.SILENCE_LIMIT=5*30
G.TOKEN_MOST=16777215
G.TOKENS_KEPT=4*16
function G.reset(ae)if type(ae)~="table"then return false end
ae.pulseIn=0
ae.silence=0
ae.frame=0
ae.tokens={}ae.outOfIt={}ae.emptiedByRetire=false
ae.claimed=false
return true
end
function G.stamp(aa)
local id=OF.util.asks(OF.fair,"person")and OF.fair.person(aa)or OF.util.player_id(aa)if id~=nil then return id end
local np=gNetworkPlayers[aa]if np==nil then return nil end
return"seat"..tostring(np.globalIndex)end
function G.tell(entry,data,aP)if not OF.util.is_host()then return false end
if type(entry)~="table"or type(data)~="table"then return false end
if entry.localIndex==0 then
if type(aP)=="function"then aP(data)end
return true
end
return OF.util.send_to_player(entry.localIndex,data)==true
end
function G.set_of(csv)
local a1={}if type(csv)~="string"then return a1 end
for piece in string.gmatch(csv,"[^,]+")do
local n=tonumber(piece)if n~=nil then a1[n]=true end
end
return a1
end
function G.count_of(csv)if type(csv)~="string"or csv==""then return 0 end
local n=0
for _ in string.gmatch(csv,"[^,]+")do n=n+1 end
return n
end
local ah=0
function G.new_token()ah=ah+1
local m=gMarioStates~=nil and gMarioStates[0]or nil
local seed=tostring({}).."|"..tostring(ah).."|"..tostring(OF.util.optional("get_global_timer",0)or 0)if m~=nil and m.pos~=nil then
seed=seed..string.format("|%.3f|%.3f|%.3f",m.pos.x or 0,m.pos.y or 0,m.pos.z or 0)end
local h=2166136261
for at=1,#seed do
h=(h~string.byte(seed,at))*16777619%4294967296
end
return(h%16777215)+1
end
OF.fair=OF.fair or{}do
local fair=OF.fair
fair.PUBLIC={name="public",beta=2.0,cap=1}fair.HIDDEN={name="hidden",beta=1.0,cap=2}fair.OWED_LO,fair.OWED_HI=-3,3
fair.WEIGHT_LO,fair.WEIGHT_HI=-2,3
fair.WIN_BONUS=1.0
fair.LOSER_BONUS=2.0
fair.AFK_SWAP_SECONDS=30
fair.CHECK_POINTS=5
fair.CHECK_DEALS=20
local function aA(x,lo,hi)if x<lo then return lo end
if x>hi then return hi end
return x
end
fair.clamp=aA
fair.alias=fair.alias or{}fair.worn=fair.worn or{}
function fair.names_of(aI)
local id=fair.person(aI)return id~=nil and fair.worn[id]or{}end
fair.books=fair.books or{}
function fair.person(am)if am==nil or OF.util==nil or OF.util.player_identities==nil then return nil end
local P,named=OF.util.player_identities(am)if P~=nil then
if named~=nil and fair.alias[named]~=P then
fair.alias[named]=P
fair.merge(named,P)
local ai=fair.worn[P]if ai==nil then
ai={}fair.worn[P]=ai
end
local have=false
for at=1,#ai do
if ai[at]==named then have=true break end
end
if not have then ai[#ai+1]=named end
end
return P
end
if named~=nil then return fair.alias[named]or named end
return nil
end
local function fold(aB,from,into)
local ap,had=aB.owed,aB.count or aB.had
if ap==nil then return end
if ap[from]==nil and(had==nil or had[from]==nil)then return end
ap[into]=aA((ap[into]or 0)+(ap[from]or 0),fair.OWED_LO,fair.OWED_HI)ap[from]=nil
for _,field in ipairs({"count","had","seen","share"})do
local t=aB[field]if t~=nil and t[from]~=nil then
t[into]=(t[into]or 0)+t[from]t[from]=nil
end
end
for _,field in ipairs({"last","streak","streaks"})do
local t=aB[field]if t~=nil and t[from]~=nil then
t[into]=math.max(t[into]or 0,t[from])t[from]=nil
end
end
end
function fair.merge(from,into)if from==nil or into==nil or from==into then return false end
for _,bn in pairs(fair.books)do fold(bn,from,into)end
local modes=OF.gamemodes
if modes~=nil and type(modes.dealHistory)=="table"then
for _,bo in pairs(modes.dealHistory)do fold(bo,from,into)end
end
return true
end
function fair.race_key(u,a2)u=tonumber(u)or 0
local e
if u>=0 and u<1 then e=-math.log(1-u)else e=40+math.abs(u)end
return e/math.max(a2,1e-9)end
function fair.weight(bp,profile)
local bq=(profile or fair.PUBLIC).beta
return math.exp(bq*aA(bp or 0,fair.WEIGHT_LO,fair.WEIGHT_HI))end
function fair.choose(ao,need,profile)
local free=0
for _,one in ipairs(ao)do if not one.blocked then free=free+1 end end
local a3=free>=need
for _,one in ipairs(ao)do
one.race=fair.race_key(one.draw,fair.weight((one.owed or 0)+(one.bonus or 0),profile))one.out=a3 and one.blocked or false
end
table.sort(ao,function(a,b)if a.out~=b.out then return not a.out end
if a.race~=b.race then return a.race<b.race end
return(a.place or 0)<(b.place or 0)end)
local chosen={}for i=1,math.min(need,#ao)do chosen[i]=ao[i]end
return chosen
end
function fair.settle(J,keys,got)J.owed=J.owed or{}J.count=J.count or{}J.last=J.last or{}J.streak=J.streak or{}J.seen=J.seen or{}J.share=J.share or{}J.number=(J.number or 0)+1
local n,k=#keys,0
for _,key in ipairs(keys)do if got[key]then k=k+1 end end
if n==0 then return J end
local bj=k/n
for _,key in ipairs(keys)do
local had=got[key]and 1 or 0
J.owed[key]=aA((J.owed[key]or 0)+bj-had,fair.OWED_LO,fair.OWED_HI)J.seen[key]=(J.seen[key]or 0)+1
J.share[key]=(J.share[key]or 0)+bj
if had==1 then
J.count[key]=(J.count[key]or 0)+1
J.last[key]=J.number
J.streak[key]=(J.streak[key]or 0)+1
else
J.streak[key]=0
end
end
J.lastK,J.lastN=k,n
return J
end
function fair.register(a4,aJ)if type(a4)=="string"and type(aJ)=="table"then
fair.books[a4]=aJ
aJ.job=a4
end
return aJ
end
function fair.line(aj,key)if type(aj)~="table"then return nil end
return{had=(aj.count or{})[key]or 0,owed=(aj.owed or{})[key]or 0,streak=(aj.streak or{})[key]or 0,last=(aj.last or{})[key],seen=(aj.seen or{})[key]or 0,share=(aj.share or{})[key]or 0,}end
function fair.ordinal(n)n=math.floor(tonumber(n)or 0)
local a5=n%100
local word="th"if a5<11 or a5>13 then
local aR=n%10
if aR==1 then word="st"elseif aR==2 then word="nd"elseif aR==3 then word="rd"end
end
return tostring(n)..word
end
fair.KEY="ofGmFair"
function fair.publish_brief(aq,a_)if not OF.util.is_host()then return false end
local parts={}for i=1,math.min(#aq,16)do
parts[#parts+1]=string.format("%.0f:%.0f",math.max(0,math.min(99,aq[i][1]or 0)),math.max(0,math.min(99,aq[i][2]or 0)))end
OF.util.publish(fair.KEY,string.format("b%.0f|",math.max(0,math.min(999,(a_ or 0)*10)))..table.concat(parts,","))return true
end
function fair.brief()
local text=gGlobalSyncTable~=nil and gGlobalSyncTable[fair.KEY]or nil
if type(text)~="string"or text:sub(1,1)~="b"then return nil end
local bk,list=text:match("^b(%d+)|(.*)$")if bk==nil then return nil end
local out={average=(tonumber(bk)or 0)/10,holders={},order={}}for gi,n in string.gmatch(list,"(%d+):(%d+)")do
out.holders[tonumber(gi)]=tonumber(n)out.order[#out.order+1]=tonumber(gi)end
return out
end
function fair.hash(text)
local h=0xcbf29ce484222325
for at=1,#text do
h=(h~string.byte(text,at))*0x100000001b3
end
return string.format("%016x",h)end
local function ab()return OF.packet_round~=nil and OF.packet_round()or 0
end
function fair.round_seed_for_deal(aY)
local round=ab()
local proof=fair.proof
if proof~=nil and proof.round==round then return proof.seed end
proof={round=round,seed=aY}proof.hash=fair.hash(string.format("%08x|%.0f",aY,round))fair.proof=proof
if OF.util.is_host()then OF.util.publish(fair.KEY,"c"..proof.hash)end
return proof.seed
end
function fair.reveal_round()
local proof=fair.proof
if not OF.util.is_host()then return false end
if proof==nil or proof.round~=ab()then
if gGlobalSyncTable[fair.KEY]~=nil then OF.util.publish(fair.KEY,nil)end
return false
end
OF.util.publish(fair.KEY,string.format("r%08x.%s",proof.seed,proof.hash))proof.revealed=true
return true
end
function fair.clear_round()if fair.proof~=nil and fair.proof.round~=ab()then fair.proof=nil end
if OF.util.is_host()and gGlobalSyncTable[fair.KEY]~=nil then OF.util.publish(fair.KEY,nil)end
end
fair.seen=fair.seen or{}
function fair.watch()
local text=gGlobalSyncTable~=nil and gGlobalSyncTable[fair.KEY]or nil
if text==fair.seen.last then return end
fair.seen.last=text
if type(text)~="string"then return end
local kind=text:sub(1,1)if kind=="c"then
fair.seen.commit,fair.seen.round=text:sub(2),ab()elseif kind=="r"then
local seed,br=text:match("^r(%x+)%.(%x+)$")
local ak=fair.seen.commit
fair.seen.verdict=nil
if seed~=nil and ak~=nil then
local ok=br==ak
and fair.hash(string.format("%08x|%.0f",tonumber(seed,16)or-1,fair.seen.round or-1))==ak
fair.seen.verdict=ok
if not ok and OF.util.chat~=nil then
OF.util.chat("The host's hidden role draw did not match what it promised at the start.","warn")end
end
fair.seen.commit=nil
end
end
end
local N=nil
local function aS(x,text)for at=1,#text do
x=((x~string.byte(text,at))*16777619)%4294967296
end
return x
end
local function al()if N==nil then
local seed=aS(2166136261,tostring({}).."|"..tostring(OF.util.optional("get_time",0)or 0).."|"..tostring(OF.util.optional("get_global_timer",0)or 0).."|"..tostring(math.random(1,2147483646)))N=seed~=0 and seed or 2463534242
end
local x=N
x=(x~(x<<13))&0xFFFFFFFF
x=x~(x>>17)x=(x~(x<<5))&0xFFFFFFFF
if x==0 then x=2463534242 end
N=x
return x
end
function G.private_roll()return al()/4294967296
end
G.WEIGHTS={fresh=5,had=1,step=2,most=9,streak=2}
function G.weigh_round(R,aZ,aC)if type(R)~="table"then return false end
if R.proof~=nil then
local again=G.replay(R)or{}
local ok,n=true,0
for id in pairs(aZ or{})do
n=n+1
if not again[id]then ok=false end
end
OF.fair.lastVerify={job=R.job or R.proof.job,ok=ok,revealed=n,seed=R.proof.seed}R.proof=nil
end
local got={}for _,id in ipairs(aC or{})do if aZ[id]then got[id]=true end end
OF.fair.settle(R,aC or{},got)R.streaks=R.streak
if R.job~=nil then OF.fair.register(R.job,R)end
return true
end
local function a6(seed,text)
local x=aS(seed~0x9E3779B9,text or"")if x==0 then x=2463534242 end
return function()x=(x~(x<<13))&0xFFFFFFFF
x=x~(x>>17)x=(x~(x<<5))&0xFFFFFFFF
if x==0 then x=2463534242 end
return x/4294967296
end
end
local function az(rows,count,seed,bw)
local bs=a6(seed,bw)
local a7={}for place,row in ipairs(rows)do
a7[place]={row=row,place=place,draw=bs(),owed=row.owed,blocked=row.blocked}end
local got={}for _,one in ipairs(OF.fair.choose(a7,count,OF.fair.HIDDEN))do got[one.row.id]=true end
return got
end
function G.deal_weighted(O,players,count,a8,a9)if type(O)=="table"and type(a9)=="string"then OF.fair.register(a9,O)end
if type(O)=="table"then O.hidden=true end
if OF.util.asks(OF.gamemodes,"note_deal")then OF.gamemodes.note_deal(players)end
local ba=type(O)=="table"and O.owed or nil
local aH=type(O)=="table"and(O.streak or O.streaks)or nil
al()N=aS(N,tostring(OF.util.optional("get_global_timer",0)or 0))if N==0 then N=2463534242 end
local bx=G.WEIGHTS.streak or OF.fair.HIDDEN.cap
local rows,bb={},{}for _,entry in ipairs(players or{})do
local id=(type(a8)=="function"and a8(entry))or G.stamp(entry.localIndex)or("li"..tostring(entry.localIndex))rows[#rows+1]={id=id,owed=ba~=nil and ba[id]or 0,blocked=aH~=nil and(aH[id]or 0)>=bx}bb[id]=entry.localIndex
end
count=math.max(0,math.min(math.floor(tonumber(count)or 0),#rows))
local seed=OF.fair.round_seed_for_deal(al())
local name=((type(O)=="table"and O.job)or a9 or"hidden").."|"..tostring(type(O)=="table"and O.number or 0)if type(O)=="table"then
O.proof={seed=seed,job=name,count=count,rows=rows,round=OF.fair.proof~=nil
and OF.fair.proof.round or 0}end
local aQ={}for id in pairs(az(rows,count,seed,name))do aQ[bb[id]]=true end
return aQ
end
function G.replay(bd)
local proof=type(bd)=="table"and bd.proof or nil
if proof==nil then return nil end
return az(proof.rows,proof.count,proof.seed,proof.job)end
function G.pulse(aD,token)if type(aD)~="table"or aD.here==nil then return false end
if OF.util.is_host()then
return G.heard(aD,token)end
if token==nil then
return OF.util.send_anonymous({ofp=aD.here})end
return OF.util.send_anonymous({ofp=aD.here,t=token})end
function G.beat(av,token)if type(av)~="table"then return false end
av.pulseIn=(av.pulseIn or 0)-1
if av.pulseIn>0 then return false end
av.pulseIn=G.PULSE_EVERY
G.pulse(av,token)return true
end
function G.heard(ad,token)if type(ad)~="table"then return false end
if not OF.util.is_host()then return false end
ad.silence=0
local t=tonumber(token)if t~=nil and t==math.floor(t)and t>0 and t<=G.TOKEN_MOST then
ad.tokens=ad.tokens or{}if ad.tokens[t]==nil then
local aT=0
for _ in pairs(ad.tokens)do aT=aT+1 end
if aT>=G.TOKENS_KEPT then return true end
end
ad.tokens[t]=ad.frame or 0
ad.emptiedByRetire=false
end
return true
end
function G.retire(ag,token)if type(ag)~="table"or ag.retire==nil then return false end
local t=tonumber(token)if t==nil then return false end
if OF.util.is_host()then
if ag.tokens~=nil and ag.tokens[t]~=nil then
ag.tokens[t]=nil
ag.emptiedByRetire=next(ag.tokens)==nil
return true
end
return false
end
return OF.util.send_anonymous({ofp=ag.retire,t=t})end
function G.claim(aK,token)if type(aK)~="table"or aK.win==nil then return false end
local t=tonumber(token)if t==nil then return false end
if OF.util.is_host()then return G.won(aK,t)end
return OF.util.send_anonymous({ofp=aK.win,t=t})end
function G.won(aE,token)if type(aE)~="table"or not OF.util.is_host()then return false end
local t=tonumber(token)if t==nil or aE.tokens==nil or aE.tokens[t]==nil then return false end
aE.tokens[t]=nil
aE.claimed=true
return true
end
function G.tick(U)if type(U)~="table"then return 0 end
U.frame=(U.frame or 0)+1
U.silence=(U.silence or 0)+1
if U.tokens~=nil then
for t,at in pairs(U.tokens)do
if U.frame-at>G.SILENCE_LIMIT then U.tokens[t]=nil end
end
end
return U.silence
end
function G.holders(aU)if type(aU)~="table"or aU.tokens==nil then return 0 end
local n=0
for _ in pairs(aU.tokens)do n=n+1 end
return n
end
function G.receive(X,data)if type(X)~="table"or type(data)~="table"then return false end
if data.ofp==X.here and X.here~=nil then
if OF.util.is_host()then G.heard(X,data.t)end
return true
end
if data.ofp==X.retire and X.retire~=nil then
if OF.util.is_host()then G.retire(X,data.t)end
return true
end
if data.ofp==X.win and X.win~=nil then
if OF.util.is_host()then G.won(X,data.t)end
return true
end
return false
end
function G.note_the_dead(aw,aV,ax)if type(aw)~="table"then return 0 end
ax=ax or{}aw.outOfIt=aw.outOfIt or{}
local aL=0
for _,entry in ipairs(OF.gamemodes.with_role(aV))do
local id=G.stamp(entry.localIndex)if id~=nil and not aw.outOfIt[id]then
aL=aL+1
if ax.haste and not ax.private then
OF.util.publish("ofGmLimit",(gGlobalSyncTable.ofGmLimit or 0)+(ax.perDeath or 30))end
end
if id~=nil then aw.outOfIt[id]=true end
if ax.mute and OF.util.asks(OF.mute,"is_muted")and not OF.mute.is_muted(entry.localIndex)and OF.mute.round_silence(entry.localIndex)then
aw.holding=true
end
end
return aL
end
function G.was_out(aW,aM)if type(aW)~="table"or aW.outOfIt==nil then return false end
local id=G.stamp(aM)return id~=nil and aW.outOfIt[id]==true
end
function G.give_back(bf)if type(bf)=="table"then bf.holding=false end
if OF.util.asks(OF.mute,"round_release")then OF.mute.round_release()end
end
function G.hush(bg,m,a0,ay)if m==nil then return nil end
ay=ay or{}if ay.livingOnly and ay.readerDead then return nil end
if m.playerIndex==0 and(bg.deadNotice or 0)<=0 then
bg.deadNotice=90
OF.notify.show(ay.word or"The dead say nothing until the round ends","bad",4)end
if ay.livingOnly then return false end
local bz=gNetworkPlayers[m.playerIndex]
local reads=not(OF.util.asks(OF.onlook,"playing")and OF.onlook.playing(0))if reads and not(OF.util.asks(OF.mute,"is_muted")and OF.mute.is_muted(m.playerIndex))and OF.util.asks(OF.chatlog,"add_system")then
OF.chatlog.add_system("said this while dead: "..tostring(a0),
OF.util.plain(bz~=nil and bz.name or"?"))end
return false
end
function G.cool(aN)if type(aN)=="table"and(aN.deadNotice or 0)>0 then
aN.deadNotice=aN.deadNotice-1
end
end
function G.is_confirmed(key,aF)
local found=gGlobalSyncTable[key]if type(found)~="string"or found==""then return false end
for piece in string.gmatch(found,"[^,]+")do
if tonumber(string.match(piece,"^(%-?%d+)"))==aF then return true end
end
return false
end
function G.found_field(key,aG)
local found=gGlobalSyncTable[key]if type(found)~="string"or found==""then return nil end
for piece in string.gmatch(found,"[^,]+")do
local bB,rest=string.match(piece,"^(%-?%d+):?(.*)$")if tonumber(bB)==aG then return rest~=""and rest or nil end
end
return nil
end
function G.found_count(key)
local found=gGlobalSyncTable[key]if type(found)~="string"or found==""then return 0 end
local n=0
for _ in string.gmatch(found,"[^,]+")do n=n+1 end
return n
end
function G.found_plus(key,entry)
local found=gGlobalSyncTable[key]if type(found)=="string"and found~=""then return found..","..entry end
return entry
end
function G.confirmed_alive(key,aO)return math.max(aO,#OF.gamemodes.still_here()-G.found_count(key))end
function G.stand_over(aX,bh,key,bi,bt,bA)aX.foundProgress=aX.foundProgress or{}
local T=aX.foundProgress
for who,bu in pairs(bh)do
if G.is_confirmed(key,who)then
T[who]=nil
else
local bl=OF.gamemodes.distance_to_place(bu)if bl~=nil and bl<=bi then
local at=(T[who]or 0)+1
if at>=bt then
T[who]=nil
bA(who)else
T[who]=at
end
else
T[who]=nil
end
end
end
end
function G.ready()return true
end
