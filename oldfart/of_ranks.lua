OF=OF or{}
OF.ranks=OF.ranks or{}
local G=OF.ranks
local O="rank_"
local R="vip_"
local P="rankend_"
local J="rankwho_"
local N="ranksame_"G.FOR_GOOD={key="forever",name="for good",minutes=0}
function G.expires_at(a0)if a0==nil then return 0 end
return OF.store.load_integer(
OF.util.storage_key(P,a0),0)end
local function ag(value)value=tostring(value or"")
local bx,bE,bV=string.match(value,"^4|(%d+)|(%d+)|(.*)$")if bx~=nil then
return OF.util.storage_unescape(bV),tonumber(bx)or 0,tonumber(bE)or 0
end
local bz,bI,bW=string.match(value,"^3|(%d+)|(%d+)|(.*)$")if bz~=nil then
return bW,tonumber(bz)or 0,tonumber(bI)or 0
end
local used,name=string.match(value,"^2|(%d+)|(.*)$")if used~=nil then
local at=tonumber(used)or 0
return name,at,(at>0)and 1 or 0
end
return value,0,0
end
local function ae()if OF.util.asks(OF.jail,"now")then return math.max(0,OF.jail.now())end
return 0
end
local function aG(name,used,bJ)return"4|"..string.format("%.0f",math.max(0,math.floor(tonumber(used)or 0))).."|"..string.format("%.0f",math.max(0,math.floor(tonumber(bJ)or 0))).."|"..OF.util.storage_escape(tostring(name or""))end
function G.visits(a1)if a1==nil then return 0 end
local _,_,bK=ag(OF.store.load(
OF.util.storage_key(J,a1),""))return bK
end
function G.remembered_name(a2)if a2==nil then return nil end
local name=ag(OF.store.load(
OF.util.storage_key(J,a2),""))if name==""then return nil end
return name
end
function G.last_used(a3)if a3==nil then return 0 end
local _,used=ag(OF.store.load(
OF.util.storage_key(J,a3),""))return used
end
G.stampedDay=G.stampedDay or{}
function G.note_used(aA,b4)if aA==nil then return false end
local now=ae()if now<=0 then return false end
local bL=math.floor(now/86400)if G.stampedDay[aA]==bL then return false end
G.stampedDay[aA]=bL
if OF.store.load_integer(OF.util.storage_key(O,aA),-1)<0 then
return false
end
local key=OF.util.storage_key(J,aA)
local name,used,bM=ag(OF.store.load(key,""))if used>0 and math.floor(used/86400)==bL then return false end
if name==""and b4~=nil and b4.name~=nil then name=OF.util.plain(b4.name)end
return OF.util.store(key,aG(name,now,bM+1))end
function G.tidy_entries()
local list={}if not OF.util.is_host()then return list end
local all=OF.store.load_all()or{}
local links={}for key,value in pairs(all)do
if string.sub(key,1,#N)==N then
links[#links+1]={key=key,value=tostring(value),from=OF.util.storage_unescape(string.sub(key,#N+1))}end
end
table.sort(links,function(a,b)return a.key<b.key end)for key in pairs(all)do
if string.sub(key,1,#O)==O then
local id=OF.util.storage_unescape(string.sub(key,#O+1))
local keys,who={key},{id}for _,bN in ipairs({P,J,R})do
local other=OF.util.storage_key(bN,id)if all[other]~=nil then keys[#keys+1]=other end
end
for _,link in ipairs(links)do
if link.value==id or link.from==id then
keys[#keys+1]=link.key
who[#who+1]=link.from
who[#who+1]=link.value
end
end
local name,used=ag(all[OF.util.storage_key(J,id)])
local tier=tonumber(all[key])
local ends=tonumber(all[OF.util.storage_key(P,id)])or 0
list[#list+1]={keys=keys,at=used,who=who,gone=function()G.set_aside(id,tier,ends,name)end}end
end
return list
end
function G.set_aside(id,tier,ends,name)if id==nil or tier==nil then return false end
if not(OF.util.asks(OF.util,"bulk_ready")and OF.util.bulk_ready())then return false end
local now=ae()return OF.util.store(OF.util.storage_key(OF.util.RANK_ASIDE_PREFIX,id),string.format("%.0f|%.0f|%.0f|%s",math.floor(tier),math.max(0,tonumber(ends)or 0),now,(string.gsub(tostring(name or""),"%c"," "))))end
function G.aside(id)if id==nil then return nil end
local text=OF.util.stored(OF.util.storage_key(OF.util.RANK_ASIDE_PREFIX,id))if type(text)~="string"then return nil end
local tier,ends,at,name=string.match(text,"^(%-?%d+)|(%d+)|(%d+)|(.*)$")if tier==nil then return nil end
return{tier=tonumber(tier),ends=tonumber(ends)or 0,at=tonumber(at)or 0,name=name}end
function G.forget_aside(id)if id==nil then return false end
return OF.util.clear(OF.util.storage_key(OF.util.RANK_ASIDE_PREFIX,id))end
function G.aside_for(aD)if not OF.util.is_host()or aD==nil or aD==0 then return nil end
local aX,bl=OF.util.player_identities(aD)for _,id in ipairs({aX or false,bl or false})do
local entry=id and G.aside(id)or nil
if entry~=nil then
local live=entry.ends<=0 or entry.ends>ae()
local b5=G.stored(aX or bl)or OF.TIER.NORMAL
if live and entry.tier>b5 then return{from=id,tier=entry.tier,ends=entry.ends,aside=true}end
if not live then G.forget_aside(id)end
end
end
return nil
end
G.asideSaid=G.asideSaid or{}
function G.note_aside(ah)if not OF.util.is_host()or ah==nil or ah==0 then return false end
local np=gNetworkPlayers[ah]if np==nil or not np.connected or G.asideSaid[ah]==np.name then return false end
G.asideSaid[ah]=np.name
local back=G.aside_for(ah)if back==nil then return false end
if OF.util.asks(OF.notify,"show")then
OF.notify.show("@ is back - their @ was tidied; their page gives it back","info",8,
OF.util.name_safe(np.name or"")or"",OF.perms.tier_name(back.tier))end
return true
end
function G.get(bg)return OF.perms.tier(bg)end
function G.color(tier)
local bt=OF.perms.tier_info(tier)return bt.r,bt.g,bt.b
end
function G.label(tier)return OF.perms.tier_label(tier)end
function G.stored(am)if am==nil then return nil end
local ends=G.expires_at(am)if ends>0 then
local now=OF.util.asks(OF.jail,"now")and OF.jail.now()or 0
if now>0 and ends<=now then
OF.store.remove(OF.util.storage_key(O,am))
OF.store.remove(OF.util.storage_key(P,am))return nil
end
end
local a4=OF.store.load_integer(
OF.util.storage_key(O,am),-1)if a4>=0 then
local bh=OF.perms.canon(a4)if bh~=a4 and OF.util.is_host()then
OF.util.store_integer(OF.util.storage_key(O,am),bh)end
return bh
end
if OF.store.load_bool(
OF.util.storage_key(R,am),false)then
return OF.TIER.VIP
end
return nil
end
local function aw(bn)if bn==nil then return nil end
local target=OF.store.load(
OF.util.storage_key(N,bn),"")if target==""then return nil end
return target
end
G.alias_of=aw
local function aM()
local links={}
local all=OF.store.load_prefix(N)if all==nil then return links end
for key,value in pairs(all)do
if string.sub(key,1,#N)==N then
links[#links+1]={key=key,from=OF.util.storage_unescape(string.sub(key,#N+1)),to=tostring(value),}end
end
table.sort(links,function(a,b)return a.key<b.key end)return links
end
G.bound=G.bound or{}
local function aN(aO,aH,aI)if aH==nil or aI==nil then return false end
if G.bound[aO]==aH then return false end
G.bound[aO]=aH
if aw(aH)==aI then return false end
return OF.util.store(
OF.util.storage_key(N,aH),aI)end
function G.identity(U)
local X,aa=OF.util.player_identities(U)if X==nil and aa==nil then return nil end
if G.asideSaid[U]~=(gNetworkPlayers[U]or{}).name then
G.note_aside(U)end
if X~=nil then
if G.stored(X)~=nil then
aN(U,aa,X)return X
end
if aa~=nil and G.stored(aa)~=nil then
local bA=aw(aa)if bA==nil then
aN(U,aa,X)return aa
elseif bA==X then
return aa
end
end
if aa~=nil then G.note_returning(U,aa,X)end
return X
end
if G.stored(aa)~=nil then return aa end
local aP=aw(aa)if aP~=nil and G.alias_walks_in(aP)then return aP end
if aP~=nil and G.stored(aP)~=nil then G.refused_alias(U)end
return aa
end
G.trustNames=false
function G.on_coopnet()
local own=OF.util.player_identities(0)return own~=nil
end
function G.alias_walks_in(bX)if G.on_coopnet()then return true end
if not G.trustNames then return false end
local tier=G.stored(bX)return tier~=nil and tier<OF.TIER.MOD
end
G.aliasRefused=G.aliasRefused or{}
function G.refused_alias(ax)if not OF.util.is_host()or ax==nil then return false end
local bY=gNetworkPlayers[ax]if bY==nil or G.aliasRefused[ax]==bY.name then return false end
G.aliasRefused[ax]=bY.name
if OF.util.asks(OF.notify,"show")then
OF.notify.show("@ matches a remembered rank by name only - not given","info",6,
OF.util.name_safe(bY.name or"")or"")end
return true
end
function G.returning(ao)if not OF.util.is_host()or ao==nil or ao==0 then return nil end
local aside=G.aside_for(ao)if aside~=nil then return aside end
local bo,a5=OF.util.player_identities(ao)if a5==nil then return nil end
local aJ=aw(a5)
local current=bo or a5
if aJ==nil or aJ==current then return nil end
local tier=G.stored(aJ)if tier==nil or tier<=(G.stored(current)or OF.TIER.NORMAL)then return nil end
for _,entry in ipairs(OF.util.connected_players())do
local cn,nm=OF.util.player_identities(entry.localIndex)if entry.localIndex~=ao and(cn==aJ or nm==aJ)then return nil end
end
return{from=aJ,tier=tier}end
G.returningSaid=G.returningSaid or{}
function G.note_returning(ap,ca,b3)if not OF.util.is_host()or ap==nil then return false end
local bZ=gNetworkPlayers[ap]if bZ==nil or G.returningSaid[ap]==bZ.name then return false end
local back=G.returning(ap)if back==nil then return false end
G.returningSaid[ap]=bZ.name
if OF.util.asks(OF.notify,"show")then
OF.notify.show("@ wears a remembered @'s name - their page gives it back","info",8,
OF.util.name_safe(bZ.name or"")or"",OF.perms.tier_name(back.tier))end
return true
end
function G.give_back(ai)
local back=G.returning(ai)if back==nil then return false,"Nothing remembered to give back."end
local ends=G.expires_at(back.from)
local a9=0
if ends~=nil and ends>0 then
a9=math.max(1,math.floor((ends-ae())/60))end
local ok,why=G.set(ai,back.tier,a9)if not ok then return false,why end
if back.aside then
G.forget_aside(back.from)G.returningSaid[ai]=nil
return true
end
for _,bO in ipairs({O,P,J,R})do
local key=OF.util.storage_key(bO,back.from)if OF.store.load(key,"")~=""then OF.store.remove(key)end
end
local aY,a6=OF.util.player_identities(ai)if aY~=nil and a6~=nil then
OF.util.store(OF.util.storage_key(N,a6),aY)G.bound[ai]=a6
end
G.returningSaid[ai]=nil
return true
end
local function aL(bi,tier)
local b6=gNetworkPlayers[bi]if b6==nil then return end
local a7=OF.perms.tier_info(tier)if a7.label==""then
network_player_set_description(b6,"",255,255,255,0)else
network_player_set_description(b6,a7.label,a7.r,a7.g,a7.b,255)end
end
G.published=G.published or{}G.publishedId=G.publishedId or{}G.slipped=G.slipped or 0
G.JOIN_FLOOR_KEY="rankjoin"G.KEPT_NORMAL_PREFIX="ranknone_"G.JOIN_FLOORS={OF.TIER.NORMAL,OF.TIER.CREW,OF.TIER.MOD}
function G.join_floor()if not OF.util.is_host()then return OF.TIER.NORMAL end
local v=OF.util.stored_integer(G.JOIN_FLOOR_KEY,OF.TIER.NORMAL)for _,t in ipairs(G.JOIN_FLOORS)do
if t==v then return v end
end
return OF.TIER.NORMAL
end
function G.set_join_floor(tier)if not OF.util.is_host()then return false,"That is the host's setting."end
local ok=false
for _,t in ipairs(G.JOIN_FLOORS)do
if t==tier then ok=true end
end
if not ok then return false,"That is not a rank."end
if tier==OF.TIER.NORMAL then
OF.util.clear(G.JOIN_FLOOR_KEY)else
OF.util.store_integer(G.JOIN_FLOOR_KEY,tier)end
G.refresh_all()return true
end
function G.step_join_floor(dir)
local now=G.join_floor()
local at=1
for i,t in ipairs(G.JOIN_FLOORS)do
if t==now then at=i end
end
local n=#G.JOIN_FLOORS
return G.set_join_floor(G.JOIN_FLOORS[((at-1+(dir or 1))%n)+1])end
function G.kept_normal(id)if id==nil then return false end
return OF.util.stored_integer(OF.util.storage_key(G.KEPT_NORMAL_PREFIX,id),0)==1
end
function G.wanted(aj)if OF.util.is_host_player(aj)then
return OF.TIER.HOST,G.publishedId[aj]end
local id=G.identity(aj)
local tier=G.stored(id)
local anchor=id
if tier==nil then
local bP=G.published[aj]if bP~=nil and id~=G.publishedId[aj]then
tier=bP
anchor=G.publishedId[aj]G.slipped=G.slipped+1
end
end
if tier==nil and not G.kept_normal(id)then
local floor=G.join_floor()if floor>OF.TIER.NORMAL then tier=floor end
end
if tier==nil then tier=OF.TIER.NORMAL end
if tier>=OF.TIER.HOST then tier=OF.TIER.MOD end
return tier,anchor
end
function G.refresh(aq)if not OF.util.is_host()then return end
local cb=gNetworkPlayers[aq]if cb==nil or not cb.connected then return end
local tier,anchor=G.wanted(aq)G.published[aq]=tier
G.publishedId[aq]=anchor
gPlayerSyncTable[aq].ofTier=tier
end
G.usedSeat=0
function G.stamp_one_seat()if not OF.util.is_host()then return false end
G.usedSeat=(G.usedSeat%(MAX_PLAYERS-1))+1
local b7=G.usedSeat
local b8=gNetworkPlayers[b7]if b8==nil or not b8.connected then return false end
local tier=G.published[b7]
local anchor=G.publishedId[b7]if tier==nil or tier==OF.TIER.NORMAL or tier>=OF.TIER.HOST
or anchor==nil then return false end
return G.note_used(anchor,b8)end
G.forged=G.forged or 0
function G.repair(aE)if not OF.util.is_host()then return false end
local wanted=G.published[aE]if wanted==nil then return false end
local row=gPlayerSyncTable[aE]if row==nil or row.ofTier==wanted then return false end
local ba=row.ofTier
row.ofTier=wanted
if OF.wireWatch then OF.note_sync("ofTier",ba~=wanted)end
G.forged=G.forged+1
local cc=gNetworkPlayers[aE]
local bB=OF.util.plain(cc~=nil and cc.name or"somebody")
OF.guard.note(OF.lang.fill("a rank in @'s row, set to @",bB,
OF.perms.tier_name(ba or OF.TIER.NORMAL)))
OF.guard.tell(
OF.lang.fill("A rank was written into @'s row. Put back - Control, Action log, has the rest.",bB),"A rank was written into somebody's row",8)return true
end
function G.forget(ay)G.published[ay]=nil
G.publishedId[ay]=nil
G.bound[ay]=nil
G.returningSaid[ay]=nil
end
function G.refresh_all()for _,entry in ipairs(OF.util.connected_players())do
G.refresh(entry.localIndex)end
end
local function aZ()return OF.util.asks(OF.stats,"make_room_now")and OF.stats.make_room_now(16)>0
end
G.COHOST_GIVES_UP_TO=OF.TIER.MOD
function G.is_rung(tier)return type(tier)=="number"and OF.perms.tier_position(tier)~=nil
end
function G.may_give(a_,target,tier)if OF.util.is_host_player(a_)then return true end
tier=OF.perms.canon(tier)if not G.is_rung(tier)then return false,"That is not a rank."end
if tier>G.COHOST_GIVES_UP_TO then
return false,"Only the host can make somebody a co-host."end
if OF.perms.tier(a_)<OF.perms.required("ranks",a_)then
return false,"Your rank cannot do that."end
return OF.util.may_act_on(a_,target)end
function G.set_for(b_,aQ,tier,bF)if not OF.util.is_host()then return false,"Only the host."end
local may,why=G.may_give(b_,aQ,tier)if not may then return false,why end
return G.set(aQ,OF.perms.canon(tier),bF)end
function G.set(T,tier,bb)tier=OF.perms.canon(tier)if not OF.util.is_host()then
if not OF.perms.can("ranks")then
return false,"Your rank cannot do that.","ranks"end
local may,why=G.may_give(0,T,tier)if not may then return false,why end
local who=network_global_index_from_local(T)if who==nil then return false,"They have left the lobby."end
return OF.net.host_does("rankset",who,tier,tostring(bb or""))end
if OF.util.is_host_player(T)then
return false,"The host's own rank is fixed."end
if not G.is_rung(tier)then return false,"That is not a rank."end
if tier>=OF.TIER.HOST then
return false,"There can only be one host."end
local id=G.identity(T)if id==nil then return false,"That player has no stable id."end
local aB=0
if OF.util.asks(OF.jail,"expiry_for")then
aB=OF.jail.expiry_for(bb)end
if tier==OF.TIER.NORMAL then aB=0 end
local az=OF.util.storage_key(O,id)
local aC=OF.util.storage_key(P,id)
local aU=OF.util.storage_key(J,id)
local bd=OF.store.load_integer(az,-1)
local bp=OF.store.load_integer(aC,0)
local function bu()if bd>=0 then
OF.util.store_integer(az,bd)else
OF.store.remove(az)end
if bp>0 then
OF.util.store_integer(aC,bp)else
OF.store.remove(aC)end
end
if tier==OF.TIER.NORMAL then
OF.util.store_integer(OF.util.storage_key(G.KEPT_NORMAL_PREFIX,id),1)else
OF.util.clear(OF.util.storage_key(G.KEPT_NORMAL_PREFIX,id))end
if tier==OF.TIER.NORMAL then
OF.store.remove(az)
OF.store.remove(aU)
local _,aF=OF.util.player_identities(T)if aF~=nil then
local link=OF.util.storage_key(N,aF)if aw(aF)==id or aF==id then
OF.store.remove(link)end
end
G.bound[T]=nil
elseif not OF.util.store_integer(az,tier)and not(aZ()and OF.util.store_integer(az,tier))then
return false,"The save file would not take that rank - nothing changed."end
if aB>0 then
if not OF.util.store_integer(aC,aB)and not(aZ()and OF.util.store_integer(aC,aB))then
bu()return false,"The save file would not take how long for - nothing changed."end
else
OF.store.remove(aC)end
OF.store.remove(OF.util.storage_key(R,id))
local b0=gNetworkPlayers[T]if tier~=OF.TIER.NORMAL then
local _,_,bq=ag(OF.store.load(aU,""))
OF.util.store(aU,aG(OF.util.plain(b0~=nil and b0.name or"")or"",ae(),math.max(bq,1)))G.stampedDay[id]=nil
G.keep_within_ceiling(id)end
G.refresh(T)
local aK=""if aB>0 and OF.util.asks(OF.jail,"until_text")then
aK=" ("..OF.jail.until_text(aB)..")"end
OF.notify.send_to(network_global_index_from_local(T),"You are now @","good",nil,OF.perms.tier_name(tier)..aK)
OF.notify.show("@ is now @","good",5,OF.util.name_safe(b0.name),
OF.perms.tier_name(tier)..aK)
OF.chatlog.add_system(b0.name.." set to "..OF.perms.tier_name(tier)..aK)return true
end
local av=30
local al=0
function G.sweep_expiries()if not OF.util.is_host()then return 0 end
al=al+1
if al>=av then al=0 end
local aV=0
for _,entry in ipairs(OF.util.connected_players())do
local li=entry.localIndex
if li%av==al then
local was=G.published[li]
local bQ=G.expires_at(G.publishedId[li]or OF.util.player_id(li))>0
local now=G.wanted(li)if was~=nil and now~=was then
G.refresh(li)end
if was~=nil and now<was and bQ then
aV=aV+1
OF.notify.show("@ has run out - they are @ again.","quiet",5,
OF.lang.fill("@'s @",OF.util.name_safe(entry.np.name),
OF.perms.tier_name(was)),
OF.perms.tier_name(now))
OF.notify.send_to(network_global_index_from_local(li),"Your @ has run out","info",5,OF.perms.tier_name(was))
OF.chatlog.add_system(OF.lang.fill("@'s rank ran out",entry.np.name),
OF.util.asks(OF.actionlog,"auto")and OF.actionlog.BY_THE_ROOM or nil)end
end
end
return aV
end
hook_event(HOOK_UPDATE,function()G.sweep_expiries()G.stamp_one_seat()end)
local function ak()
local br={}
local all=OF.store.load_prefix(O)if all==nil then return br end
for key,_ in pairs(all)do
if string.sub(key,1,#O)==O then
br[#br+1]=OF.util.storage_unescape(string.sub(key,#O+1))end
end
table.sort(br)return br
end
function G.remembered()
local list={}if not OF.util.is_host()then return list end
for _,id in ipairs(ak())do
local tier=G.stored(id)if tier~=nil and tier~=OF.TIER.NORMAL then
list[#list+1]={id=id,tier=tier,expires=G.expires_at(id),name=G.remembered_name(id),}end
end
table.sort(list,function(a,b)if a.tier~=b.tier then return a.tier>b.tier end
local bC=a.name or a.id
local bD=b.name or b.id
if bC~=bD then return bC<bD end
return a.id<b.id
end)return list
end
local aW={}
function G.remembered_count()return OF.util.stored_count(aW,G.remembered,
function(entry)return entry.expires end)end
function G.remembered_label(entry)if entry==nil then return""end
if entry.name~=nil and entry.name~=""then return entry.name end
return entry.id or""end
function G.forget_stored(ab)if not OF.util.is_host()then return false,"Host only."end
if ab==nil or ab==""then
return false,"No such record."end
if G.stored(ab)==nil then
return false,"Nothing is remembered for them."end
local a8={}for _,entry in ipairs(OF.util.connected_players())do
if G.identity(entry.localIndex)==ab then
a8[#a8+1]=entry.localIndex
end
end
OF.store.remove(OF.util.storage_key(O,ab))
OF.store.remove(OF.util.storage_key(P,ab))
OF.store.remove(OF.util.storage_key(J,ab))
OF.store.remove(OF.util.storage_key(R,ab))for _,link in ipairs(aM())do
if link.to==ab or link.from==ab then
OF.store.remove(link.key)end
end
for _,b1 in ipairs(a8)do
G.published[b1]=nil
G.publishedId[b1]=nil
G.bound[b1]=nil
G.refresh(b1)end
return true
end
G.CEILING=64
function G.keep_within_ceiling(bs)if not OF.util.is_host()then return 0 end
if OF.store.on_fs()then return 0 end
local bj={}for _,id in ipairs(ak())do
if G.stored(id)~=nil then bj[#bj+1]=id end
end
local over=#bj-G.CEILING
if over<=0 then return 0 end
local here={}if bs~=nil then here[bs]=true end
for _,entry in ipairs(OF.util.connected_players())do
local id=G.identity(entry.localIndex)if id~=nil then here[id]=true end
end
local candidates={}for _,id in ipairs(bj)do
if not here[id]then
local _,used,bR=ag(OF.store.load(
OF.util.storage_key(J,id),""))if OF.util.asks(OF.util,"seen_of")then used=math.max(used,OF.util.seen_of({id}))end
candidates[#candidates+1]={id=id,used=used,visits=bR}end
end
table.sort(candidates,function(a,b)if a.used~=b.used then return a.used<b.used end
if a.visits~=b.visits then return a.visits<b.visits end
return a.id<b.id
end)
local removed=0
local function bS(id)if OF.util.asks(OF.store,"trim")then return OF.store.trim(G.forget_stored,id)end
return G.forget_stored(id)end
for _,entry in ipairs(candidates)do
if removed>=over then break end
if bS(entry.id)then removed=removed+1 end
end
return removed
end
G.rememberedAtLoad=0
G.reclaimedAtLoad=0
function G.read_the_file()if not OF.util.is_host()then return 0,0 end
local kept,ad=0,0
for _,id in ipairs(ak())do
if G.stored(id)~=nil then
kept=kept+1
else
ad=ad+1
OF.store.remove(OF.util.storage_key(J,id))end
end
for _,link in ipairs(aM())do
if G.stored(link.to)==nil and G.stored(link.from)==nil then
ad=ad+1
OF.store.remove(link.key)end
end
local now=ae()if now>0 then
for _,id in ipairs(ak())do
local key=OF.util.storage_key(J,id)
local text=OF.store.load(key,"")
local name,used,bT=ag(text)if G.stored(id)~=nil and used<=0 then
OF.util.store(key,aG(name,now,math.max(bT,1)))end
end
end
local bf=G.keep_within_ceiling(nil)kept=kept-bf
ad=ad+bf
G.rememberedAtLoad=kept
G.reclaimedAtLoad=ad
return kept,ad
end
hook_event(HOOK_ON_MODS_LOADED,function()if OF.store.on_fs()then
OF.store.after_load("people",G.read_the_file)else
G.read_the_file()end
if OF.util.asks(OF.net,"register_action")then
OF.net.register_action("rankset","ranks",function(b2,who,tier,bG)
local target=OF.util.local_from_global(tonumber(who))
local _=bG
return G.set_for(b2,target,tonumber(tier),G.FOR_GOOD.minutes)end)end
end)
function G.may_offer(tier)return type(tier)=="number"and tier<OF.TIER.HOST
end
function G.asks_twice(tier)return tier==OF.TIER.COHOST
end
function G.promote(aR,bH)return G.set(aR,OF.perms.step_tier(G.get(aR),1),bH)end
function G.demote(aS)return G.set(aS,OF.perms.step_tier(G.get(aS),-1))end
function G.build_who_page(panel)
local rows={}rows[#rows+1]=panel.with_help(panel.label_row(OF.lang.t("Everybody in the lobby, and the rank they are holding.")),
OF.lang.t("a ticked name is somebody carrying a rank of their own"))rows[#rows+1]=panel.with_walk(panel.with_help(panel.label_row(OF.lang.t("Press a name to promote them. Z takes a rung back.")),
OF.lang.t("nothing on this page changes what a press means - it is the button")))rows[#rows+1]=panel.header_row(OF.lang.t("Who is here"))
local bw=0
for i=0,MAX_PLAYERS-1 do
local b9=gNetworkPlayers[i]if b9~=nil and b9.connected then
bw=bw+1
local tier=G.get(i)
local r,g,b=G.color(tier)
local bk=tier~=OF.TIER.NORMAL
local name=OF.util.name_safe(b9.name)
local built
if OF.util.is_host_player(i)then
built=panel.label_row(panel.tick(bk,name),r,g,b)else
local up=OF.perms.step_tier(tier,1)built=panel.gated_row("ranks",panel.tick(bk,name),r,g,b,function()if not G.may_offer(up)then
OF.util.report(false,OF.lang.t("Co-host is the highest rank a player can hold."))return
end
OF.util.report(G.promote(i,G.FOR_GOOD.minutes))end)if G.asks_twice(up)then
built=panel.with_confirm(built,"rankcohost"..tostring(i))end
if built.action~=nil then
built.altAction=function()if not bk then
OF.util.report(false,
OF.lang.t("They hold no rank to take back."))return
end
OF.util.report(G.demote(i))end
built.altPad=true
built.altLabel="demote"end
end
built=panel.level_right(built,bk,string.upper(OF.lang.t(OF.perms.tier_name(tier))))
local opens=OF.perms.tier_opens(tier)rows[#rows+1]=panel.with_help(built,opens~=nil
and OF.lang.fill("what that opens here: @",opens)or OF.lang.t("this rung opens nothing of its own in this lobby"))end
end
if bw==0 then
rows[#rows+1]=panel.with_help(panel.label_row(OF.lang.t("Nobody is here.")),
OF.lang.t("nobody is connected, so there is no rank to hand out"))end
rows[#rows+1]=panel.back_row()return rows
end
local function aT(tag,cd,bU)if G.repair(tag)then return end
aL(tag,bU)end
for i=0,MAX_PLAYERS-1 do
hook_on_sync_table_change(gPlayerSyncTable[i],"ofTier",i,aT)end
