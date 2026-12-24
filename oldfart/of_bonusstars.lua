OF=OF or{}
OF.bonusstars=OF.bonusstars or{}
local G=OF.bonusstars
local function asks(t,name)return t~=nil and type(t[name])=="function"end
local function opt(name,fallback,...)
local fn=rawget(_G,name)if type(fn)~="function"then return fallback end
local ok,a,b=pcall(fn,...)if not ok or a==nil then return fallback end
return a,b
end
local function O(b6,n)return math.floor((tonumber(b6)or 0)/(2^(n-1)))%2==1 end
local function aj(r)return r~=nil and(r.stars[1]~=nil or r.hundred~=nil)end
local function aa(course)if type(course)~="number"or course<1 then return nil end
local rh=OF.romhack
if rh==nil or type(rh.studio)~="function"then return nil end
local ok,row=pcall(rh.studio,course)return ok and type(row)=="table"and row or nil
end
G.MOST=12
G.HUNDRED=13
G.KIND_PLAIN,G.KIND_FORGE,G.KIND_RED,G.KIND_HUNDRED=0,1,2,3
G.COND=G.COND or{}G.SAME=80
G.COURSE_BONUS=6
G.NAME_MOST=32
G.REACH=160
G.PACKET_REC="bsrec"G.PACKET_GOT="bsgot"G.PACKET_ASK="bsask"G.INDEX_KEY="bs_index"G.TOP_KEY="bs_top"G.HELLO_EVERY=300
G.SELECT_PREFIX="of_free_"G.BBH_HOLD={level=LEVEL_CASTLE_COURTYARD,area=1,node=0x0A}
local ax={"id_bhvPaintingStarCollectWarp","id_bhvPaintingDeathWarp","id_bhvLaunchStarCollectWarp"}G.records=G.records or{}G.got=G.got or{}G.mine=G.mine or{}G.lastHold=nil
local S={frame=0,have=false,helloAt=-1000,objects={},place=nil,placeFrame=0,gone={},hold=nil,holdDest=nil,camHeld=false,}G.state=S
local P=nil
local function aD()if P~=nil then return P end
P={}for _,name in ipairs({"LEVEL_BOB","LEVEL_WF","LEVEL_JRB","LEVEL_CCM","LEVEL_BBH","LEVEL_HMC","LEVEL_LLL","LEVEL_SSL","LEVEL_DDD","LEVEL_SL","LEVEL_WDW","LEVEL_TTM","LEVEL_THI","LEVEL_TTC","LEVEL_RR"})do
local level=rawget(_G,name)
local course=level~=nil and tonumber(opt("get_level_course_num",0,level))or 0
if course>=1 and course<=15 then P[course]=level end
end
return P
end
function G.level_of_course(course)return aD()[course]end
function G.level_number(level)level=tonumber(level)if level==nil then return nil end
local bt=rawget(_G,"OldfartStudioHub")
local aR=type(bt)=="table"and type(bt.numbers)=="table"and tonumber(bt.numbers[level])or nil
if aR~=nil and aR>0 then return math.floor(aR)end
local name=OF.util.level_name(level)
local n=type(name)=="string"and tonumber(string.match(name,"(%d+)%s*$"))or nil
if n~=nil and n>0 and n<100 then return n end
local aS=0
local levels=rawget(_G,"OldfartStudioLevels")for _,other in pairs(type(levels)=="table"and levels or{})do
if tonumber(other)~=nil and tonumber(other)<level then aS=aS+1 end
end
return 16+aS
end
function G.vanilla_key(level)return"v"..tostring(math.floor(tonumber(level)or 0))end
function G.level_of_key(ct)
local n=type(ct)=="string"and string.match(ct,"^v(%d+)$")or nil
return n~=nil and tonumber(n)or nil
end
function G.course_of_key(cX)
local level=G.level_of_key(cX)if level==nil then return 0 end
local course=tonumber(opt("get_level_course_num",0,level))or 0
if course>=1 and course<=15 then return course end
return 0
end
local function R(cu)
local v=OF.venues
return type(cu)=="string"and v~=nil and type(v.LAYOUTS)=="table"and v.LAYOUTS[cu]~=nil
end
function G.base_count(b7)if G.course_of_key(b7)>0 then return G.COURSE_BONUS end
if R(b7)then
local layout=OF.venues.LAYOUTS[b7]return type(layout.stars)=="table"and#layout.stars or 0
end
return 0
end
function G.room_for(cv)if G.course_of_key(cv)>0 then return G.COURSE_BONUS end
return math.max(0,G.MOST-G.base_count(cv))end
function G.key_here()
local v=OF.venues
if v~=nil and type(v.built)=="string"then return v.built end
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil or(np.currLevelNum or 0)<=0 then return nil end
local groups=OF.groups
if groups~=nil and asks(groups,"vanilla_of")and groups.vanilla_of(np.currLevelNum)~=np.currLevelNum then
return nil
end
return G.vanilla_key(np.currLevelNum)end
function G.free_here()
local groups=OF.groups
if groups~=nil and asks(groups,"free_here")and not groups.free_here()then return false end
local v=OF.venues
if v~=nil and asks(v,"round_mode")and v.round_mode()~=nil then return false end
return true
end
function G.count(cY)
local r=G.records[cY]if r==nil then return 0 end
local n=0
while r.stars[n+1]~=nil do n=n+1 end
return n
end
function G.star(cZ,n)
local r=G.records[cZ]if r~=nil and n==G.HUNDRED then return r.hundred end
return r~=nil and r.stars[n]or nil
end
function G.hundred(c_)
local r=G.records[c_]return r~=nil and r.hundred or nil
end
function G.name(cw,n)if n==G.HUNDRED then return"100-coin star"end
local bS=G.hack_star(cw,n)if bS~=nil and type(bS.name)=="string"and bS.name~=""then return bS.name end
local bT=G.star(cw,n)if bT~=nil and type(bT.name)=="string"and bT.name~=""then return bT.name end
return OF.lang.fill("Bonus star @",tostring(n))end
function G.hack_star(c0,n)
local course=G.course_of_key(c0)if course==0 or type(n)~="number"or n<1 or n>G.COURSE_BONUS then return nil end
local row=aa(course)
local b=row~=nil and type(row.bonus)=="table"and row.bonus[n]or nil
if type(b)~="table"then return nil end
local named=type(row.acts)=="table"and row.acts[G.COURSE_BONUS+n]or nil
return{acts=tonumber(b.acts)or 63,area=tonumber(b.area)or 1,x=tonumber(b.x)or 0,y=tonumber(b.y)or 0,z=tonumber(b.z)or 0,name=type(named)=="table"and named.name or nil,ready=type(row.ready)=="table"and row.ready[n]==true}end
local function ag(course,n)
local rt=rawget(_G,"OldfartStudioStars")if type(rt)~="table"or type(rt.owns)~="function"or type(rt.taken)~="function"then return nil end
local ok,yes=pcall(rt.owns,course,G.COURSE_BONUS+n)return ok and yes==true and rt or nil
end
G.studio_owner=ag
function G.taken(cx,n)
local course=n~=G.HUNDRED and G.course_of_key(cx)or 0
local cy=course>0 and ag(course,n)or nil
if cy~=nil then
local ok,yes=pcall(cy.taken,course,G.COURSE_BONUS+n)return ok and yes==true
end
return O(G.mine[cx]or 0,n)end
function G.taken_count(cz)
local got=0
for n=1,G.count(cz)do if G.taken(cz,n)then got=got+1 end end
return got
end
function G.keys()
local out={}for c1,r in pairs(G.records)do
if aj(r)then out[#out+1]=c1 end
end
table.sort(out)return out
end
function G.mine_total()
local got,all=0,0
for _,bU in ipairs(G.keys())do
got,all=got+G.taken_count(bU),all+G.count(bU)if G.hundred(bU)~=nil then
all=all+1
if G.taken(bU,G.HUNDRED)then got=got+1 end
end
end
return got,all
end
function G.course_number(c2)
local r=G.records[c2]return r~=nil and r.course or nil
end
function G.venue_courses()
local out={}for _,bV in ipairs(G.keys())do
local c=G.course_number(bV)if c~=nil and R(bV)and G.base_count(bV)==0 then
out[#out+1]={key=bV,number=c}end
end
table.sort(out,function(a,b)return a.number<b.number end)return out
end
function G.venue_total(cA)return math.min(G.MOST,G.base_count(cA)+G.count(cA))end
local function N(text)text=tostring(text or"")text=string.gsub(text,"[^ -~]","")text=string.gsub(text,"[|=;\\\"]","")text=string.gsub(text,"^%s+","")text=string.gsub(text,"%s+$","")text=string.gsub(text,"%s+"," ")return string.sub(text,1,G.NAME_MOST)end
G.clean_name=N
local function round(v)return math.floor((tonumber(v)or 0)+0.5)end
function G.rows_text(r)
local parts={}for n=1,G.MOST do
local st=r.stars[n]if st==nil then break end
local row={n,st.act,st.area,round(st.x),round(st.y),round(st.z)}if(st.k or 0)>0 then row[7]=st.k end
parts[#parts+1]=table.concat(row,".")end
local h=r.hundred
if h~=nil then
parts[#parts+1]=table.concat({G.HUNDRED,h.act,h.area,round(h.x),round(h.y),round(h.z),G.KIND_HUNDRED},".")end
return table.concat(parts,";")end
function G.names_text(r)
local parts={}for n=1,G.MOST do
local bW=r.stars[n]if bW==nil then break end
if bW.name~=nil and bW.name~=""then parts[#parts+1]=n.."="..bW.name end
end
return table.concat(parts,"|")end
function G.parse(rows,names,course)
local r={stars={},course=tonumber(course)}if r.course~=nil and r.course<16 then r.course=nil end
for n,cB,area,x,y,z,k in string.gmatch(tostring(rows or""),"(%d+)%.(%d+)%.(%d+)%.(%-?%d+)%.(%-?%d+)%.(%-?%d+)%.?(%d*)")do
n=tonumber(n)
local bu=n~=nil and{n=n,act=tonumber(cB)or 0,area=tonumber(area)or 1,x=tonumber(x)or 0,y=tonumber(y)or 0,z=tonumber(z)or 0,k=math.min(3,tonumber(k)or 0)}or nil
if n~=nil and n>=1 and n<=G.MOST then
if bu.k==G.KIND_HUNDRED then bu.k=G.KIND_FORGE end
r.stars[n]=bu
elseif n==G.HUNDRED then
bu.k=G.KIND_HUNDRED
r.hundred=bu
end
end
local k=0
while r.stars[k+1]~=nil do k=k+1 end
for n in pairs(r.stars)do if n>k then r.stars[n]=nil end end
for n,name in string.gmatch(tostring(names or""),"(%d+)=([^|]*)")do
local cC=r.stars[tonumber(n)]if cC~=nil then cC.name=N(name)end
end
return r
end
local function ba(map)
local parts={}for who,bw in pairs(map or{})do
if bw>0 then parts[#parts+1]=who.."="..math.floor(bw)end
end
table.sort(parts)return table.concat(parts,";")end
local function a0(text)
local out={}for who,b8 in string.gmatch(tostring(text or""),"([^=;]+)=(%d+)")do out[who]=tonumber(b8)end
return out
end
local function ab(cD,bx)
local level=G.level_of_key(cD)
local b9=OF.romhack
local word=level~=nil and b9~=nil and type(b9.place_word)=="function"and b9.place_word(level)or nil
local bz=word~=nil and("bs_"..word.."_")or"bs_"return OF.util.storage_key(bz,cD)..(bx or"")end
local function ay(c3)
local level=G.level_of_key(c3)
local ca=OF.romhack
if level==nil or ca==nil or type(ca.place_word)~="function"then return nil end
return ca.place_word(level)end
local function aM()
local lists={}for _,cE in ipairs(G.keys())do
local w=ay(cE)or""lists[w]=lists[w]or{}lists[w][#lists[w]+1]=cE
end
local bo={[""]=true}for _,c4 in ipairs(G.keys())do bo[ay(c4)or""]=true end
for w in pairs(bo)do
local key=w==""and G.INDEX_KEY or(G.INDEX_KEY.."_"..w)
local list,bb=lists[w]or{},{}for _,c5 in ipairs(list)do bb[c5]=true end
for bX in string.gmatch(OF.util.stored(key,""),"([%w_]+)")do
if not bb[bX]and(ay(bX)or"")~=w then
list[#list+1]=bX
bb[bX]=true
end
end
OF.util.store(key,table.concat(list,","))end
end
function G.host_load()if not OF.util.is_host()then return false end
G.records,G.got={},{}
local aG=OF.util.stored(G.INDEX_KEY,"")
local cb=OF.romhack
local word=cb~=nil and type(cb.slug)=="function"and(cb.slug()or"studio")or nil
if word~=nil then aG=aG..","..OF.util.stored(G.INDEX_KEY.."_"..word,"")end
for bq in string.gmatch(aG,"([%w_]+)")do
local r=G.parse(OF.util.stored(ab(bq),""),OF.util.stored(ab(bq,"_n"),""),
OF.util.stored(ab(bq,"_c"),""))if aj(r)then
G.records[bq]=r
G.got[bq]=a0(OF.util.stored(ab(bq,"_g"),""))end
end
S.loaded=true
return true
end
local function T(az)
local r=G.records[az]if not aj(r)then
OF.util.clear(ab(az))
OF.util.clear(ab(az,"_n"))
OF.util.clear(ab(az,"_g"))G.records[az],G.got[az]=nil,nil
else
OF.util.store(ab(az),G.rows_text(r))
local names=G.names_text(r)if names~=""then OF.util.store(ab(az,"_n"),names)else OF.util.clear(ab(az,"_n"))end
if r.course~=nil then OF.util.store(ab(az,"_c"),tostring(r.course))end
local g=ba(G.got[az])if g~=""then OF.util.store(ab(az,"_g"),g)else OF.util.clear(ab(az,"_g"))end
end
aM()end
local function ap(cF)
local r=G.records[cF]return{ofp=G.PACKET_REC,lk=cF,r=r~=nil and G.rows_text(r)or"-",nm=r~=nil and G.names_text(r)or"-",c=r~=nil and r.course or 0}end
local function J(c6)if not OF.util.is_host()then return false end
OF.util.tell_all(ap(c6))return true
end
local function al(c7)
local who=OF.util.player_id(c7)
local parts={}if who==nil then return""end
for _,cc in ipairs(G.keys())do
local bd=G.got[cc]~=nil and G.got[cc][who]or nil
if bd~=nil and bd>0 then parts[#parts+1]=cc..":"..math.floor(bd)end
end
return table.concat(parts,",")end
local function ae()G.mine={}
local who=OF.util.player_id(0)if who==nil then return end
for c8,map in pairs(G.got)do
if map[who]~=nil then G.mine[c8]=map[who]end
end
end
local function ad(cd)if not OF.util.is_host()then return false end
if cd==0 then ae()return true end
OF.util.send_to_player(cd,{ofp=G.PACKET_GOT,g=al(cd)})return true
end
local function aE(bA)if not OF.util.is_host()or bA==nil or bA<=0 then return false end
for _,c9 in ipairs(G.keys())do OF.util.send_to_player(bA,ap(c9))end
OF.util.send_to_player(bA,{ofp=G.PACKET_GOT,g=al(bA),all=table.concat(G.keys(),",")})return true
end
local function bp(op,da,n,a,b,c,d,e)
local data={ofp=G.PACKET_ASK,op=op,lk=da or"",n=n or 0,a=a,b=b,c=c,d=d,e=e}if OF.util.is_host()then return G.host_do(0,data)end
return OF.util.send_to_host(data)~=false
end
function G.may_edit(ce)if ce==0 and OF.util.is_host()then return true end
local aq=OF.perms
if aq==nil or not asks(aq,"tier")or not asks(aq,"required")then return false end
return aq.tier(ce)>=aq.required("spawn_object",ce)end
function G.next_course()
local top=15
local v=OF.venues
if v~=nil and type(v.LAYOUTS)=="table"and asks(v,"course_number")then
for key,layout in pairs(v.LAYOUTS)do
if type(layout.stars)=="table"and#layout.stars>0 then
top=math.max(top,v.course_number(v.LAYOUTS,key))end
end
end
for _,r in pairs(G.records)do
if r.course~=nil then top=math.max(top,r.course)end
end
top=math.max(top,math.floor(tonumber(OF.util.stored(G.TOP_KEY,"0"))or 0))if OF.util.is_host()then OF.util.store(G.TOP_KEY,tostring(top+1))end
return top+1
end
function G.star_at(db,k,x,y,z,area)
local r=G.records[db]x,y,z=tonumber(x),tonumber(y),tonumber(z)if r==nil or x==nil or y==nil or z==nil then return nil end
local function near(br)return br~=nil and(br.k or 0)==k and(area==nil or br.area==area)and math.abs(br.x-x)<=G.SAME and math.abs(br.y-y)<=G.SAME and math.abs(br.z-z)<=G.SAME
end
if k==G.KIND_HUNDRED then return near(r.hundred)and G.HUNDRED or nil end
for n=1,G.MOST do
local cG=r.stars[n]if cG==nil then break end
if near(cG)then return n end
end
return nil
end
function G.host_do(li,data)if not OF.util.is_host()then return false end
local op,U,n=data.op,data.lk,math.floor(tonumber(data.n)or 0)if op=="hello"then
if li>0 then aE(li)end
return true
end
if type(U)~="string"or not string.match(U,"^[%w_]+$")or#U>40 then return false end
local r=G.records[U]if op=="take"then
if r==nil or G.star(U,n)==nil then return false end
local who=OF.util.player_id(li)if who==nil then return false end
G.got[U]=G.got[U]or{}
local bB=G.got[U][who]or 0
if O(bB,n)then return false end
G.got[U][who]=bB+2^(n-1)T(U)ad(li)if asks(OF.lobbytalk,"bonus_star_line")then
OF.lobbytalk.bonus_star_line(li,G.name(U,n),G.place_name(U))end
return true
end
if not G.may_edit(li)then return false end
if op=="name"then
if r==nil or r.stars[n]==nil then return false end
r.stars[n].name=N(data.a)T(U)J(U)return true
end
if op=="place"then
local count=G.count(U)
local k=math.max(0,math.min(3,math.floor(tonumber(data.k)or 0)))if count>=G.room_for(U)and k~=G.KIND_HUNDRED then return false end
local x,y,z=tonumber(data.a),tonumber(data.b),tonumber(data.c)if x==nil or y==nil or z==nil then return false end
local cH=math.max(0,math.min(6,math.floor(tonumber(data.d)or 0)))
local area=math.max(1,math.min(8,math.floor(tonumber(data.e)or 1)))if k>0 and G.star_at(U,k,x,y,z,area)~=nil then return false end
if r==nil then
r={stars={}}G.records[U]=r
end
local bC={act=cH,area=area,x=round(x),y=round(y),z=round(z),k=k,name=N(data.nm)}if k==G.KIND_HUNDRED then
bC.n,bC.name=G.HUNDRED,nil
r.hundred=bC
else
bC.n=count+1
r.stars[count+1]=bC
end
if r.course==nil and R(U)and G.base_count(U)==0 then
r.course=tonumber(OF.util.stored(ab(U,"_c"),""))or G.next_course()end
T(U)J(U)return true
end
if op=="unplace"then
local k=math.max(0,math.min(3,math.floor(tonumber(data.k)or 0)))
local found=G.star_at(U,k,tonumber(data.a),tonumber(data.b),tonumber(data.c),math.floor(tonumber(data.e)or 1))if found==nil then return false end
if found==G.HUNDRED then
r.hundred=nil
for who,bD in pairs(G.got[U]or{})do
if O(bD,G.HUNDRED)then G.got[U][who]=bD-2^(G.HUNDRED-1)end
end
T(U)J(U)for _,entry in ipairs(OF.util.connected_players())do ad(entry.localIndex)end
return true
end
op,n="remove",found
end
if op=="remove"then
if r==nil or r.stars[n]==nil then return false end
local count=G.count(U)for k=n,count-1 do
r.stars[k]=r.stars[k+1]r.stars[k].n=k
end
r.stars[count]=nil
for who,bE in pairs(G.got[U]or{})do
local out=0
for k=1,count do
if O(bE,k)and k~=n then out=out+2^((k<n and k or k-1)-1)end
end
if O(bE,G.HUNDRED)then out=out+2^(G.HUNDRED-1)end
G.got[U][who]=out
end
local course=r.course
T(U)if G.records[U]~=nil then G.records[U].course=course end
J(U)for _,entry in ipairs(OF.util.connected_players())do ad(entry.localIndex)end
return true
end
return false
end
function G.export(dc)
local r=G.records[dc]if r==nil then return nil end
return{rows=G.rows_text(r),names=G.names_text(r),course=r.course}end
function G.import(a1,rows,names,course)if not OF.util.is_host()or type(a1)~="string"then return false end
if G.count(a1)>0 then return false end
local r=G.parse(rows,names,course)if not aj(r)then return false end
local room=G.room_for(a1)for n=room+1,G.MOST do r.stars[n]=nil end
if r.course==nil and R(a1)and G.base_count(a1)==0 then r.course=G.next_course()end
G.records[a1]=r
T(a1)J(a1)return true
end
function G.hack_seed()if not OF.util.is_host()then return 0 end
local changed=0
for course=1,15 do
local row=aa(course)
local level=G.level_of_course(course)if row~=nil and type(row.bonus)=="table"and level~=nil then
local bF=G.vanilla_key(level)
local parts={}for b=1,G.COURSE_BONUS do
local hk=G.hack_star(bF,b)if hk==nil then break end
local a2=1
while a2<6 and not O(hk.acts,a2)do a2=a2+1 end
parts[#parts+1]=table.concat({b,a2,hk.area,round(hk.x),round(hk.y),round(hk.z)},".")end
local want=table.concat(parts,";")
local r=G.records[bF]
local have=r~=nil and G.rows_text({stars=r.stars})or""if#parts>0 and want~=have then
local aT=G.parse(want,"",nil)aT.hundred=r~=nil and r.hundred or nil
aT.course=r~=nil and r.course or nil
G.records[bF]=aT
T(bF)J(bF)changed=changed+1
end
end
end
return changed
end
function G.place(x,y,z,bG,area,name,a3,kind)a3=a3 or G.key_here()if a3==nil then return false,"No bonus star can stand here."end
local m=gMarioStates[0]x,y,z=x or m.pos.x,y or m.pos.y+120,z or m.pos.z
local cI=gNetworkPlayers[0]if bG==nil then
bG=G.course_of_key(a3)>0 and math.max(1,math.min(6,cI.currActNum or 1))or 0
end
area=area or cI.currAreaIndex or 1
kind=math.max(0,math.min(3,math.floor(tonumber(kind)or 0)))if G.count(a3)>=G.room_for(a3)and kind~=G.KIND_HUNDRED then
return false,OF.lang.fill("This level holds @ bonus stars already.",tostring(G.room_for(a3)))end
local data={ofp=G.PACKET_ASK,op="place",lk=a3,n=0,a=round(x),b=round(y),c=round(z),d=bG,e=area,nm=N(name),k=kind}if OF.util.is_host()then return G.host_do(0,data)end
return OF.util.send_to_host(data)~=false
end
function G.unplace(cJ,kind,x,y,z,area)if cJ==nil then return false end
local data={ofp=G.PACKET_ASK,op="unplace",lk=cJ,n=0,a=round(x),b=round(y),c=round(z),e=area or 1,k=kind}if OF.util.is_host()then return G.host_do(0,data)end
return OF.util.send_to_host(data)~=false
end
function G.remove(n,bH)bH=bH or G.key_here()if bH==nil or G.star(bH,n)==nil then return false,"There is no such bonus star here."end
return bp("remove",bH,n)end
function G.forge_list(cf,area)
local out={}for n=1,G.count(cf)do
local bY=G.star(cf,n)if bY~=nil and(bY.k or 0)>0 and(area==nil or bY.area==area)then
out[#out+1]={n=n,st=bY}end
end
local h=G.hundred(cf)if h~=nil and(h.k or 0)>0 and(area==nil or h.area==area)then
out[#out+1]={n=G.HUNDRED,st=h}end
return out
end
local function ah(dd,bI)return G.unplace(dd,bI.k or 0,bI.x,bI.y,bI.z,bI.area)end
G.unplace_star=ah
function G.drop_stands(cg,stands)if not OF.util.is_host()or cg==nil or type(stands)~="table"then return 0 end
local bf=0
for _,sd in ipairs(stands)do
for _,f in ipairs(G.forge_list(cg))do
local bJ=f.st
if(bJ.k or 0)==sd.k and(sd.area==nil or bJ.area==sd.area)and math.abs(bJ.x-(tonumber(sd.x)or 1e9))<=G.SAME
and math.abs(bJ.z-(tonumber(sd.z)or 1e9))<=G.SAME then
if ah(cg,bJ)then bf=bf+1 end
break
end
end
end
return bf
end
function G.drop_forge(cK,area)if not OF.util.is_host()then return 0 end
local keys=cK~=nil and{cK}or G.keys()
local bg=0
for _,key in ipairs(keys)do
local list=G.forge_list(key,area)for i=#list,1,-1 do
if ah(key,list[i].st)then bg=bg+1 end
end
end
return bg
end
function G.set_name(n,name,bK)bK=bK or G.key_here()if bK==nil or G.star(bK,n)==nil then return false,"There is no such bonus star here."end
return bp("name",bK,n,N(name))end
function G.place_name(bZ)
local course=G.course_of_key(bZ)if course>0 then return OF.util.course_name(course)end
local level=G.level_of_key(bZ)if level~=nil then return OF.util.level_name(level,1)end
local v=OF.venues
local place=v~=nil and asks(v,"place_of")and v.place_of(bZ)or nil
return place~=nil and place.name or bZ
end
local function a4(data)if type(data)~="table"then return end
if data.ofp==G.PACKET_ASK then
if not OF.util.is_host()then return end
local ch=type(data.from)=="number"and network_local_index_from_global(data.from)or nil
if ch==nil or ch<=0 then return end
if data.op~="hello"then
local owner=asks(OF.pass,"owner")and OF.pass.owner(data.pk)or nil
if owner==nil or owner~=data.from then return end
end
G.host_do(ch,data)return
end
if data.ofp==G.PACKET_REC then
if OF.util.is_host()or not OF.util.from_host_effect(data)then return end
local ci=data.lk
if type(ci)~="string"or not string.match(ci,"^[%w_]+$")then return end
local r=G.parse(data.r~="-"and data.r or"",data.nm~="-"and data.nm or"",data.c)G.records[ci]=aj(r)and r or nil
S.place=nil
return
end
if data.ofp~=G.PACKET_GOT then return end
if OF.util.is_host()or not OF.util.from_host_effect(data)then return end
G.mine={}for de,cj in string.gmatch(tostring(data.g or""),"([%w_]+):(%d+)")do G.mine[de]=tonumber(cj)end
if type(data.all)=="string"then
local keep={}for df in string.gmatch(data.all,"([%w_]+)")do keep[df]=true end
for cL in pairs(G.records)do if not keep[cL]then G.records[cL]=nil end end
S.have=true
end
end
local function av(taken)if taken and E_MODEL_TRANSPARENT_STAR~=nil then return E_MODEL_TRANSPARENT_STAR end
return E_MODEL_STAR
end
local function ak()for _,o in pairs(S.objects)do
if OF.util.owns(o)then opt("obj_mark_for_deletion",nil,o)end
end
S.objects={}end
local function ao(ck,bL,area,aQ)if bL.area~=area then return false end
local cl=bL.k~=G.KIND_HUNDRED and G.hack_star(ck,bL.n)or nil
if cl~=nil and ag(G.course_of_key(ck),bL.n)~=nil then return false end
if cl~=nil then
if aQ>6 then aQ=(aQ-1)%6+1 end
return aQ>=1 and O(cl.acts,aQ)end
if G.course_of_key(ck)>0 then return bL.act==aQ end
return true
end
function G.cond_met(cM,bM)
local k=bM~=nil and bM.k or 0
local cN=bM~=nil and k~=G.KIND_HUNDRED and G.hack_star(cM,bM.n)or nil
if cN~=nil then return cN.ready end
if k~=G.KIND_RED and k~=G.KIND_HUNDRED then return true end
local fn=G.COND[k]if type(fn)~="function"then return k~=G.KIND_HUNDRED end
local ok,cO=pcall(fn,cM,bM)return ok and cO==true
end
local function aH(dg,n,bs,bN)
local bhv=rawget(_G,"id_bhvStaticObject")if bhv==nil then return nil end
local o=OF.slots.spawn_non_sync(bhv,av(G.taken(dg,n)),bs.x,bs.y,bs.z,
function(cP)cP.oFaceAngleYaw=0 end)if o==nil then return nil end
S.objects[n]=o
if bN then
if SOUND_GENERAL2_STAR_APPEARS~=nil then OF.sounds.play(SOUND_GENERAL2_STAR_APPEARS)end
if id_bhvSparkleSpawn~=nil then
OF.slots.spawn_non_sync(id_bhvSparkleSpawn,E_MODEL_NONE or 0,bs.x,bs.y,bs.z,nil)end
end
return o
end
local function a5(bO,area,b3)
local out={}for n=1,G.count(bO)do
local cQ=G.star(bO,n)if ao(bO,cQ,area,b3)then out[#out+1]={n,cQ}end
end
local h=G.hundred(bO)if h~=nil and ao(bO,h,area,b3)then out[#out+1]={G.HUNDRED,h}end
return out
end
local function aN(cm)ak()
local cR=gNetworkPlayers[0]
local area,cS=cR.currAreaIndex or 1,cR.currActNum or 0
if rawget(_G,"id_bhvStaticObject")==nil then return 0 end
local aI=0
S.waiting={}for _,e in ipairs(a5(cm,area,cS))do
local n,cT=e[1],e[2]if not S.gone[n]then
if G.cond_met(cm,cT)then
if aH(cm,n,cT,false)~=nil then aI=aI+1 end
else
S.waiting[n]=true
end
end
end
return aI
end
local function b_(a6,n)
OF.sounds.play(SOUND_MENU_STAR_SOUND)
local m=gMarioStates[0]if asks(OF.venues,"star_dance")then OF.venues.star_dance(m)end
if G.taken(a6,n)then return end
if asks(OF.split,"count_star")then OF.split.count_star("bonus:"..a6..":"..n)end
G.mine[a6]=(G.mine[a6]or 0)+2^(n-1)bp("take",a6,n)
local got,all=G.taken_count(a6),G.count(a6)if asks(OF.notify,"show")then
OF.notify.show("Bonus star @: @","good",5,got.."/"..all,G.name(a6,n))end
end
local function aU(m)
local aO=G.key_here()
local cU=gNetworkPlayers[0]
local where=aO~=nil and(aO..":"..tostring(cU.currAreaIndex)..":"..tostring(cU.currActNum))or nil
if aO==nil or not G.free_here()or G.count(aO)==0 then
if next(S.objects)~=nil then ak()end
S.place=nil
return
end
if S.place~=where then
if S.frame-S.placeFrame<15 then return end
S.place=where
aN(aO)return
end
if S.waiting~=nil and next(S.waiting)~=nil and S.frame%10==0 then
for n in pairs(S.waiting)do
local cn=G.star(aO,n)if cn==nil or S.gone[n]then
S.waiting[n]=nil
elseif G.cond_met(aO,cn)then
S.waiting[n]=nil
aH(aO,n,cn,true)end
end
end
local v=OF.venues
local a7=v~=nil and v.selecting~=nil
local spin=(S.frame*0x800)%0x10000
for n,o in pairs(S.objects)do
if OF.util.owns(o)then
o.oFaceAngleYaw=spin
if G.taken(aO,n)then OF.slots.set_model(o,av(true))end
if not a7 and m~=nil and not S.gone[n]then
local dx,dy,dz=m.pos.x-o.oPosX,m.pos.y+80-o.oPosY,m.pos.z-o.oPosZ
if dx*dx+dy*dy+dz*dz<=G.REACH*G.REACH then
S.gone[n]=true
b_(aO,n)opt("obj_mark_for_deletion",nil,o)S.objects[n]=nil
end
end
else
S.objects[n]=nil
end
end
end
function G.vanilla_row(flags)
local X=0
for i=1,6 do if O(flags,i)then X=X+1 end end
local visible,first,i=0,0,0
while i~=X do
if O(flags,visible+1)then
i=i+1
elseif first==0 then
first=visible+1
end
visible=visible+1
end
if visible==X and visible~=6 then
first=visible+1
visible=visible+1
end
if X==6 then first=visible end
if X==0 then first=1 end
return visible,first,X
end
local function aw()return(tonumber(opt("get_current_save_file_num",1))or 1)-1
end
function G.free_source(level)
local course=tonumber(opt("get_level_course_num",0,level))or 0
local b0=G.vanilla_key(level)
local src={course=course,heads=true}
local function flags()return tonumber(opt("save_file_get_star_flags",0,aw(),course-1))or 0 end
local function row()
local f=flags()
local visible,first,bh=G.vanilla_row(f)
local aV=G.free_here()and G.count(b0)or 0
visible=6
local studio=aa(course)if studio~=nil and aV==0 and tonumber(studio.n)~=nil then visible=math.max(1,math.min(6,math.floor(studio.n)))end
if course<1 and aV==0 then visible=1 end
return f,visible,first,bh,aV
end
local _,bi,_,_,bP=row()src.n=bi+bP
src.wanted=function()return G.free_here()end
src.taken=function(i)if course<1 and i<=6 then return false end
if i<=6 then return O(flags(),i)end
return G.taken(b0,i-6)end
src.skip=function()return false end
src.act_for=function(i)if i>6 then
local cV=G.star(b0,i-6)return cV~=nil and math.max(1,math.min(6,cV.act))or 1
end
return math.max(1,math.min(6,i))end
src.coin=function()
local studio=aa(course)if studio~=nil and studio.nocoin==true then return nil end
if not O(flags(),7)then return nil end
local named=studio~=nil and type(studio.coin)=="table"and studio.coin.name or nil
return{taken=true,name=named}end
src.screen=function(cursor)
local a8
if cursor>6 then a8=G.name(b0,cursor-6)else a8=opt("get_star_name","",course,cursor)end
local studio=aa(course)
local named=studio~=nil and type(studio.acts)=="table"and studio.acts[cursor]or nil
if type(named)=="table"and type(named.name)=="string"and named.name~=""then
a8=named.name
end
if course<1 then
local own=cursor>6 and a8 or OF.lang.fill("Star @",cursor)if type(named)=="table"and type(named.name)=="string"and named.name~=""then own=named.name end
return{best=0,world=OF.util.level_name(level),number=G.level_number(level),act=own}end
local world=studio~=nil and type(studio.name)=="string"and studio.name~=""and studio.name
or OF.util.course_name(course)
local number=course
if course>15 then
local bQ=rawget(_G,"OldfartStudioHub")
local aW=type(bQ)=="table"and type(bQ.numbers)=="table"and tonumber(bQ.numbers[level])or nil
if aW~=nil and aW>0 then number=math.floor(aW)end
end
return{best=tonumber(opt("save_file_get_course_coin_score",0,aw(),course-1))or 0,world=world,number=number,act=a8}end
return src
end
function G.venue_source(lk)
local v=OF.venues
local base=G.base_count(lk)
local src={course=0}src.n=G.venue_total(lk)src.wanted=function()if not G.free_here()then return false end
return v.select_camera_taken()~=true
end
src.taken=function(id)if id>base and id<=base+G.count(lk)then return G.taken(lk,id-base)end
local co=v.bonus_masks()[lk]or 0
return O(co,id)end
src.coin=function()if not v.coin_star(lk)then
if G.hundred(lk)~=nil and G.taken(lk,G.HUNDRED)then return{taken=true}end
return nil
end
return{taken=O(v.bonus_masks()[lk]or 0,v.COIN_STAR_ID)}end
src.screen=function(cursor)
local place=v.place_of(lk)
local bR
if cursor>base then bR=G.name(lk,cursor-base)else bR=v.star_name(lk,cursor)end
return{best=v.coin_best(lk),world=place~=nil and place.name or lk,number=v.select_number(lk),act=bR}end
return src
end
local ai={}
local function aJ()
local v=OF.venues
if v==nil or type(v.SOURCES)~="table"then return end
local want={}for _,cW in ipairs(G.keys())do
if R(cW)then want[cW]=true end
end
for b1 in pairs(ai)do
if not want[b1]and(v.selecting==nil or v.selecting.key~=b1)then
v.SOURCES[b1]=nil
ai[b1]=nil
end
end
for b2 in pairs(want)do
if v.selecting==nil or v.selecting.key~=b2 then
v.SOURCES[b2]=G.venue_source(b2)ai[b2]=true
end
end
end
local function aP(cp)for _,name in ipairs(ax)do
local id=rawget(_G,name)
local o=id~=nil and obj_get_first_with_behavior_id(id)or nil
while o~=nil do
if o.oBehParams2ndByte==cp then return o end
o=obj_get_next_with_same_behavior_id(o)end
end
return nil
end
local function bj(course,aA)if course==(COURSE_BBH or 5)then
if aA~=G.BBH_HOLD.level then return nil end
return{G.BBH_HOLD.area,G.BBH_HOLD.node}end
if aA~=LEVEL_CASTLE then return nil end
local rs=OF.runsave
return rs~=nil and type(rs.HOLD_NODE)=="table"and rs.HOLD_NODE[course]or nil
end
G.freeSelectOff=false
function G.free_hold(level,bk,bl,aB,aK)
local why,aX=nil,nil
local v=OF.venues
local course=tonumber(opt("get_level_course_num",0,level))or 0
if G.freeSelectOff then why="off"elseif course<1 or course>15 then why="not a main course"elseif OF.util.asks(OF.romhack,"studio_entry")and OF.romhack.studio_entry(level)=="secret"then
why="entered straight in (a Studio secret level)"elseif gLevelValues~=nil and OF.util.flag(gLevelValues.disableActs)==1 then why="every act at once"elseif not asks(v,"select_open")or type(v.SOURCES)~="table"then why="no select"elseif S.holdDest~=nil and S.holdDest.level==level
and(S.hold~=nil or(v.selecting~=nil and v.selecting.key==G.SELECT_PREFIX..tostring(level)))then
why,aX="held again",S.holdDest.dest
elseif not G.free_here()then why="not free"elseif v.selecting~=nil then why="a select is up"elseif v.select_camera_taken()then why="the camera is held"else
local row=bj(course,aB)
local aY=row~=nil and row[1]==aK and aP(row[2])or nil
if aY==nil then
why="no return node in this area"else
S.hold={level=level,area=bk,node=bl,frame=S.frame,x=aY.oPosX,y=aY.oPosY,z=aY.oPosZ}aX={destLevel=aB,destArea=aK,destWarpNode=row[2]}S.holdDest={level=level,dest=aX}why="held on node "..tostring(row[2])end
end
G.lastHold=why
return aX
end
function G.painting_select(level,area,cq,x,y,z)
local v=OF.venues
level=tonumber(level)if level==nil or G.freeSelectOff or not G.free_here()then return false end
local cr=OF.romhack
if cr~=nil and type(cr.studio_entry)=="function"and cr.studio_entry(level)=="secret"then return false end
if not asks(v,"select_open")or type(v.SOURCES)~="table"or v.selecting~=nil
or v.select_camera_taken()or S.hold~=nil then
return false
end
S.hold={level=level,area=tonumber(area)or 1,node=tonumber(cq)or 0x0A,frame=S.frame,x=tonumber(x)or 0,y=tonumber(y)or 0,z=tonumber(z)or 0,landed=true}S.holdDest=nil
G.lastHold="painting"return true
end
local function aC(a,cursor)
local src=OF.venues.SOURCES[a.key]
local b4=src~=nil and src.act_for(math.floor(tonumber(cursor)or 1))or 1
G.lastWarp={level=a.level,area=a.area,node=a.node,act=b4,cursor=cursor}
local ok=OF.groups.warp(a.level,a.area,b4,a.node,"free star select")==true
local brief=OF.roundbrief
if ok and src~=nil and type(src.screen)=="function"and brief~=nil and type(brief.choose)=="function"then
local aZ=src.screen(math.floor(tonumber(cursor)or 1))if type(aZ)=="table"then brief.choose(a.level,aZ.number,cursor,aZ.act)end
end
return ok
end
local function a9()
local h=S.hold
if h==nil then return end
if not h.landed and S.frame-h.frame<450 then return end
S.hold=nil
local m=gMarioStates[0]
local y=find_floor_height(h.x,h.y+100,h.z)if y>-10000 then
m.pos.x,m.pos.y,m.pos.z=h.x,y,h.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
end
set_mario_action(m,ACT_IDLE,0)if OF.venues~=nil and type(OF.venues.select_still)=="function"then OF.venues.select_still(m)end
local v=OF.venues
local key=G.SELECT_PREFIX..tostring(h.level)v.SOURCES[key]=G.free_source(h.level)
local away={level=h.level,area=h.area,node=h.node,act=1,key=key,warp=aC}if not v.select_open(key,away)then
aC(away,1)end
end
local function aL()
local v=OF.venues
local s=v~=nil and v.selecting or nil
local cs=s~=nil and type(s.key)=="string"and string.sub(s.key,1,#G.SELECT_PREFIX)==G.SELECT_PREFIX
if not cs then
if S.camHeld then
S.camHeld=false
opt("camera_unfreeze",nil)end
return
end
if not S.camHeld then
S.camHeld=true
opt("camera_freeze",nil)end
local m=gMarioStates[0]
local c=m.area~=nil and m.area.camera or nil
local L=gLakituState
if c~=nil and L~=nil then
c.pos.x,c.pos.y,c.pos.z=L.pos.x,L.pos.y,L.pos.z
c.focus.x,c.focus.y,c.focus.z=L.focus.x,L.focus.y,L.focus.z
end
if m.action==ACT_EXIT_AIRBORNE or m.action==ACT_EXIT_LAND_SAVE_DIALOG or m.action==ACT_DEATH_EXIT
or m.action==ACT_SPECIAL_EXIT_AIRBORNE or m.action==ACT_SPECIAL_DEATH_EXIT then
local y=find_floor_height(m.pos.x,m.pos.y+100,m.pos.z)if y>-10000 then m.pos.y=y end
m.vel.x,m.vel.y,m.vel.z=0,0,0
set_mario_action(m,ACT_IDLE,0)end
if OF.venues~=nil and type(OF.venues.select_still)=="function"then OF.venues.select_still(m)end
end
local function update()S.frame=S.frame+1
local groups=OF.groups
if groups~=nil and groups.freeEntryHold~=G.free_hold then OF.groups.freeEntryHold=G.free_hold end
if OF.util.is_host()then
if not S.loaded then G.host_load()ae()end
if S.frame%150==1 then G.hack_seed()end
S.have=true
elseif not S.have and S.frame-S.helloAt>=G.HELLO_EVERY and S.frame>90 then
S.helloAt=S.frame
bp("hello")end
if S.frame%30==0 then aJ()end
a9()aL()aU(gMarioStates[0])end
local function a_()S.placeFrame=S.frame
S.place=nil
S.objects={}S.gone={}S.waiting={}end
function G.lines_here()
local aF=G.key_here()if aF==nil then return{"No bonus star can stand here."}end
local out={OF.lang.fill("@: @ bonus stars",G.place_name(aF),tostring(G.count(aF)).."/"..tostring(G.room_for(aF)))}
local base=G.base_count(aF)for n=1,G.count(aF)do
local dh=G.star(aF,n)out[#out+1]=string.format("%.0f (star %.0f) %s - act %.0f, %s",n,base+n,G.name(aF,n),dh.act,G.taken(aF,n)and"collected"or"not collected")end
if G.hundred(aF)~=nil then
out[#out+1]="100-coin star - "..(G.taken(aF,G.HUNDRED)and"collected"or"not collected")end
local c=G.course_number(aF)if c~=nil then out[#out+1]=OF.lang.fill("Course number @",tostring(c))end
return out
end
function G.command(b5)
local am={}for w in string.gmatch(tostring(b5 or""),"%S+")do am[#am+1]=w end
local bn=string.lower(am[1]or"list")
local say=function(line)OF.util.chat(line)end
if bn=="name"then
local n=tonumber(am[2])
local name=string.match(tostring(b5 or""),"^%s*%S+%s+%S+%s+(.-)%s*$")or""if n==nil then say("/ofstar name <n> <name> - names bonus star n of this level.")return true end
local ok,why=G.set_name(math.floor(n),name)if ok==false then
OF.util.report(false,why or"That star cannot be named.")elseif N(name)==""then
say(OF.lang.fill("Bonus star @ has no name of its own again.",tostring(math.floor(n))))else
say(OF.lang.fill("Bonus star @ is now called @.",tostring(math.floor(n)),N(name)))end
return true
end
if bn=="place"then
local ok,why=G.place(nil,nil,nil,tonumber(am[2]),nil,nil)if ok==false then OF.util.report(false,why or"No bonus star can stand here.")end
return true
end
if bn=="remove"then
local ok,why=G.remove(math.floor(tonumber(am[2])or 0))if ok==false then OF.util.report(false,why)end
return true
end
for _,line in ipairs(G.lines_here())do say(line)end
return true
end
hook_event(HOOK_UPDATE,update)hook_event(HOOK_ON_LEVEL_INIT,a_)hook_event(HOOK_ON_PACKET_RECEIVE,a4)hook_event(HOOK_ON_WARP,function()if S.hold~=nil and S.frame>S.hold.frame then S.hold.landed=true end
S.placeFrame=S.frame
S.place=nil
end)hook_chat_command("ofstar","[list|name|place|remove] - the bonus stars of this level; name <n> <name> names one",G.command)
function G.ready()return true
end
