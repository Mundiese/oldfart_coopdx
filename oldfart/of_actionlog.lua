OF=OF or{}
OF.actionlog=OF.actionlog or{}
local G=OF.actionlog
local bC=240
local aD=4
G.entries=G.entries or{}
local ae=false
local function aU()ae=true
end
function G.count()return#G.entries
end
G.BY_THE_ROOM="the lobby"G.ROOM_RANK="itself"
local function N()return get_global_timer and get_global_timer()or 0
end
G.KIND_MENU="menu"G.KIND_ACTION="action"G.KIND_ROOM="room"G.KIND_MINE="mine"G.KIND_STOPS={G.KIND_MENU,G.KIND_ACTION,G.KIND_ROOM,G.KIND_MINE}
function G.kind_name(kind)if kind==G.KIND_MENU then return OF.lang.t("menu presses")end
if kind==G.KIND_ACTION then return OF.lang.t("what was done")end
if kind==G.KIND_ROOM then return OF.lang.t("the lobby itself")end
if kind==G.KIND_MINE then
return OF.lang.t("done to themselves")end
return OF.lang.t("everything")end
local R=30*60
G.WHEN_STOPS={R,10*R,60*R}
function G.next_stop(aX,current)if current==nil or current==""then return aX[1]end
for index,value in ipairs(aX)do
if value==current then return aX[index+1]end
end
return nil
end
function G.when_name(within)if within==R then return OF.lang.t("the last minute")end
if within==10*R then return OF.lang.t("the last ten minutes")end
if within==60*R then return OF.lang.t("the last hour")end
return OF.lang.t("the whole session")end
local bo=46
local aY=28
local O=12
local a5=20
local function T(value)if value==nil then return nil end
value=OF.util.plain(tostring(value))if value==""then return nil end
return OF.util.shorten(value,a5)end
local X,aq=nil,-9999
function G.behalf(name)if name==nil or name==""then return false end
X,aq=OF.util.plain(tostring(name)),N()return true
end
local function a6(name)if name==nil or name==""then return nil end
local bD=string.lower(OF.util.plain(name))for _,entry in ipairs(OF.util.connected_players())do
if string.lower(OF.util.plain(entry.np.name))==bD then return OF.util.name_safe(entry.np.name)end
end
return nil
end
G.raw_of=a6
local function bw(name)if name==nil or name==""then return""end
local bE=string.lower(OF.util.plain(name))for _,entry in ipairs(OF.util.connected_players())do
if string.lower(OF.util.plain(entry.np.name))==bE then
return OF.perms.tier_name(OF.perms.tier(entry.localIndex))end
end
return""end
function G.record(what,who,change)if what==nil or what==""then return false end
local kind,was,now,case=nil,nil,nil,nil
if type(change)=="table"then
kind=change.kind
was,now=change.was,change.now
case=change.case
elseif type(change)=="string"and change~=""then
kind=change
end
local stamp="--:--"if OF.util.asks(OF.chatlog,"stamp")then stamp=OF.chatlog.stamp()end
if who==nil and X~=nil and N()==aq then
who,X=X,nil
end
local aC=OF.util.plain(tostring(who or OF.lang.t("the host")))
local aZ
local ak=false
if who==nil then
aZ="host"elseif aC==OF.lang.t(G.BY_THE_ROOM)then
aZ=G.ROOM_RANK
ak=true
else
aZ=bw(aC)end
if kind==nil then
kind=ak and G.KIND_ROOM or G.KIND_ACTION
end
table.insert(G.entries,{time=stamp,who=aC,whoRaw=(not ak and who~=nil)and a6(aC)or nil,rank=aZ,what=OF.util.plain(tostring(what)),kind=kind,was=T(was),now=T(now),case=T(case),at=N(),})aU()while#G.entries>bC do
local bF,aV,most={},nil,0
for _,entry in ipairs(G.entries)do
local count=(bF[entry.who]or 0)+1
bF[entry.who]=count
if count>most then most,aV=count,entry.who end
end
for index,entry in ipairs(G.entries)do
if entry.who==aV then
table.remove(G.entries,index)break
end
end
end
return true
end
function G.auto(what,was,now,case)if not OF.util.is_host()then return false end
return G.record(what,G.BY_THE_ROOM,{kind=G.KIND_ROOM,was=was,now=now,case=case})end
function G.by_hand(who,what,was,now)if who==nil or who==""then return false end
if not OF.util.is_host()then return false end
return G.record(what,who,{was=was,now=now})end
function G.door(what,kind)if what==nil or what==""then return false end
if OF.panel~=nil and OF.panel.pressing==true then return false end
if OF.util.asks(OF.util,"asked_in_chat")and OF.util.asked_in_chat()then return false end
return G.report(what,nil,kind)end
G.PRIVATE_COMMANDS={t=true,w=true,r=true,tell=true,report=true,appeal=true}
function G.command(name,bX)if type(name)~="string"or name==""then return false end
local line="/"..name
local rest=OF.util.plain(tostring(bX or""))if rest~=""and not G.PRIVATE_COMMANDS[name]then line=line.." "..rest end
return G.report(OF.lang.fill("typed @",line))end
local aw="ofLogUse"
local aP=30
local aE=-9999
local aF=nil
local function aG(page)
local panel=OF.panel
if panel==nil or panel.PAGES==nil then return nil end
local bG=panel.PAGES[page]if bG==nil or bG.build==nil then return nil end
local bx,bz=panel.page,panel.rows
local ok,rows=pcall(bG.build)panel.page,panel.rows=bx,bz
if not ok or type(rows)~="table"then return nil end
return rows
end
local reading=false
local bH="^%[([Xx%s%-])%]%s*"
local function aj(built)
local key=OF.panel.stable_key(built)if key==nil then return nil end
return(string.gsub(key,bH,""))end
local function aH(built)
local value=OF.panel.row_value(built)if value==nil then return nil end
local box=string.match(value,bH)if box=="X"or box=="x"then return OF.lang.t("on")end
if box==" "then return OF.lang.t("off")end
if box=="-"then return OF.lang.t("some")end
return value
end
local function aI(what,bI)if bI==true then return nil,nil end
if reading then return nil,nil end
local panel=OF.panel
if panel==nil or not panel.open then return nil,nil end
if not OF.util.asks(panel,"row_value")then return nil,nil end
if not OF.util.asks(panel,"stable_key")then return nil,nil end
local row=panel.rows~=nil and panel.rows[panel.cursor]or nil
if row==nil then return nil,nil end
local a_=OF.util.plain(tostring(row.confirming or row.text or""))if a_==""or#a_>#what then return nil,nil end
if string.sub(what,-#a_)~=a_ then return nil,nil end
local key=aj(row)
local before=aH(row)if key==nil or before==nil then return nil,nil end
reading=true
local rows=aG(panel.page)reading=false
if rows==nil then return nil,nil end
for _,built in ipairs(rows)do
if aj(built)==key then
local after=aH(built)if after==nil or after==before then return nil,nil end
if OF.util.asks(panel,"differing_part")then
return panel.differing_part(before,after)end
return before,after
end
end
return nil,nil
end
function G.report(what,a7,kind)if what==nil or what==""then return false end
what=tostring(what)if kind~=G.KIND_MINE then kind=G.KIND_MENU end
local frame=N()if frame-aE<aP and(a7==true or what==aF)then
return false
end
aE,aF=frame,what
local was,now=aI(what,a7)
local np=gNetworkPlayers[0]
local name=np~=nil and OF.util.plain(np.name)or"somebody"if OF.util.is_host()then
return G.record(what,name,{kind=kind,was=was,now=now})end
return OF.util.send_to_host({ofp=aw,w=G.cut_bytes(tostring(what),240),f=T(was),t=T(now),me=kind==G.KIND_MINE or nil})end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if data~=nil and data.ofp==G.COPY_PACKET then
if not OF.util.is_host()and OF.util.from_host(data)then
G.take_copy(data)end
return
end
if data==nil or data.ofp~=aw then return end
if not OF.util.is_host()then return end
if type(data.w)~="string"or data.w==""then return end
local li=OF.util.asked_by(data)if li==nil then return end
local b2=gNetworkPlayers[li]if b2==nil then return end
G.record(tostring(data.w),OF.util.plain(b2.name),{kind=data.me==true and G.KIND_MINE
or G.KIND_MENU,was=data.f,now=data.t})end)G.COPY_ACTION="logsend"G.CLEAR_ACTION="logclear"G.COPY_PACKET="ofLogCopy"G.COPY_FIELDS={"time","who","rank","what","kind","was","now","case"}G.hostCopy=nil
G.COPY_LINE_MAX=240
local function az(text,most)if#text<=most then return text end
local cut=string.sub(text,1,math.max(0,most))while#cut>0 do
local bY=string.byte(cut,#cut)if bY<0x80 then break end
local al=#cut
while al>1 and string.byte(cut,al)>=0x80 and string.byte(cut,al)<0xC0 do
al=al-1
end
local first=string.byte(cut,al)
local need=first>=0xF0 and 4 or first>=0xE0 and 3 or first>=0xC0 and 2 or 1
if#cut-al+1>=need then break end
cut=string.sub(cut,1,al-1)end
return cut
end
G.cut_bytes=az
function G.copy_line(entry,now)
local parts={}for index,field in ipairs(G.COPY_FIELDS)do
parts[index]=(string.gsub(tostring(entry[field]or""),"[\30\31]"," "))end
local at=tonumber(entry.at)
local bS=at~=nil and tostring(math.max(0,now-at))or""
local count=#parts
local function width()
local n=#bS+count
for _,part in ipairs(parts)do n=n+#part end
return n
end
local guard=0
while width()>G.COPY_LINE_MAX and guard<16 do
guard=guard+1
local ag=1
for index=2,count do
if#parts[index]>#parts[ag]then ag=index end
end
local over=width()-G.COPY_LINE_MAX
parts[ag]=az(parts[ag],#parts[ag]-over)end
parts[count+1]=bS
return table.concat(parts,"\31")end
G.COPY_TEXT_MAX=250
G.copySerial=0
function G.copy_pieces(now)
local pieces,current={},nil
for _,entry in ipairs(G.entries)do
local line=G.copy_line(entry,now)if current~=nil and#current+1+#line<=G.COPY_TEXT_MAX then
current=current.."\30"..line
else
if current~=nil then pieces[#pieces+1]=current end
current=line
end
end
if current~=nil then pieces[#pieces+1]=current end
return pieces
end
function G.send_copy(a0)if not OF.util.is_host()then return false end
local pieces=G.copy_pieces(N())G.copySerial=(G.copySerial%30000)+1
local of=math.max(1,#pieces)for piece=1,of do
OF.util.send_to_player(a0,{ofp=G.COPY_PACKET,c=G.copySerial,n=piece,of=of,t=pieces[piece]})end
return true
end
local function a8(line,now)
local count=#G.COPY_FIELDS
local fields={}for field in string.gmatch(line.."\31","([^\31]*)\31")do
fields[#fields+1]=field
end
local entry={}for index,name in ipairs(G.COPY_FIELDS)do
local value=fields[index]if value~=nil and value~=""then entry[name]=value end
end
entry.who=OF.util.plain(entry.who or"")entry.what=OF.util.plain(entry.what or"")
local bT=tonumber(fields[count+1])entry.at=bT~=nil and(now-bT)or nil
return entry
end
G.copyPieces=nil
function G.take_copy(data)
local piece=math.floor(tonumber(data.n)or 1)
local of=math.floor(tonumber(data.of)or 1)if piece<1 or of<1 or piece>of or of>4096 then return false end
local serial=tonumber(data.c)or 0
local av=G.copyPieces
if av==nil or av.serial~=serial then
av={serial=serial,of=of,texts={}}G.copyPieces=av
end
av.texts[piece]=tostring(data.t or"")
local now=N()
local copy={}for index=1,av.of do
local text=av.texts[index]if text~=nil then
for line in string.gmatch(text,"[^\30]+")do
copy[#copy+1]=a8(line,now)end
end
end
G.hostCopy=copy
if OF.util.asks(OF.panel,"mark_dirty")then OF.panel.mark_dirty()end
return true
end
function G.ask_copy()if OF.util.is_host()then return true end
return OF.net.cohost_does(G.COPY_ACTION)end
function G.shown()if not OF.util.is_host()and G.hostCopy~=nil then
return G.hostCopy
end
return G.entries
end
function G.shown_count()return#G.shown()end
hook_event(HOOK_ON_MODS_LOADED,function()if not OF.util.asks(OF.net,"register_cohost_action")then return end
OF.net.register_cohost_action(G.COPY_ACTION,"jail",function(a1)if a1==nil or a1==0 then return true end
return G.send_copy(a1)end)
OF.net.register_cohost_action(G.CLEAR_ACTION,"jail",function()G.clear()return true,nil,"cleared"end,function()G.hostCopy={}end)end)
function G.clear()G.entries={}aU()if G.forget_room~=nil then G.forget_room()end
end
function G.by(name)
local a9=string.lower(tostring(name or""))if a9==""then return G.entries end
local found={}for _,entry in ipairs(G.entries)do
if string.find(string.lower(entry.who),a9,1,true)then
table.insert(found,entry)end
end
return found
end
local ad=2
function G.touching(name)
local am=string.lower(tostring(name or""))if am==""then return G.entries end
if#am<ad then return G.by(name)end
local found={}for _,entry in ipairs(G.entries)do
if string.find(string.lower(entry.who),am,1,true)or string.find(string.lower(entry.what),am,1,true)or(entry.case~=nil and string.lower(entry.case)==am)then
table.insert(found,entry)end
end
return found
end
function G.names()
local bJ,list={},{}for index=#G.entries,1,-1 do
local who=G.entries[index].who
if not bJ[who]then
bJ[who]=true
table.insert(list,who)end
end
return list
end
function G.people()
local list=G.names()
local bp={}for _,who in ipairs(list)do bp[string.lower(who)]=true end
for _,entry in ipairs(OF.util.connected_players())do
local name=OF.util.plain(entry.np.name)
local key=string.lower(name)if not bp[key]and#key>=ad then
for _,line in ipairs(G.entries)do
if string.find(string.lower(line.what),key,1,true)then
bp[key]=true
table.insert(list,name)break
end
end
end
end
return list
end
function G.filtered(who,kind,within)
local found=G.touching(who)
local narrow=(kind~=nil and kind~="")
local ba=(within~=nil and within>0)if not narrow and not ba then return found end
local frame=N()
local kept={}for _,entry in ipairs(found)do
local bb=(not narrow)or entry.kind==kind
local bd=(not ba)or(entry.at~=nil and(frame-entry.at)<=within)if bb and bd then
kept[#kept+1]=entry
end
end
return kept
end
local aJ=60
local aK=4
local aQ=3
local aa=nil
local P=nil
local ao=-9999
local U=0
local function a2()if not OF.util.asks(OF.fresh,"left_on")then return nil end
local ok,left=pcall(OF.fresh.left_on)if not ok or type(left)~="table"then return nil end
local bt={}for _,entry in ipairs(left)do
if type(entry)=="table"and entry.name~=nil then
bt[tostring(entry.name)]=tostring(entry.what or"")end
end
return bt
end
local function aR()if not OF.util.asks(OF.rules,"wire_text")then return nil end
local ok,text=pcall(OF.rules.wire_text)if not ok or type(text)~="string"then return nil end
return text
end
local ay="the lobby rules"
local function aS(before,after)if not OF.util.asks(OF.rules,"parse_text")then return{}end
if not OF.util.asks(OF.rules,"option_name")then return{}end
if type(OF.rules.LIST)~="table"then return{}end
local ok,was=pcall(OF.rules.parse_text,before)if not ok or type(was)~="table"then return{}end
local now
ok,now=pcall(OF.rules.parse_text,after)if not ok or type(now)~="table"then return{}end
local moved={}for _,entry in ipairs(OF.rules.LIST)do
if entry.key~=nil and was[entry.key]~=now[entry.key]then
local from,to=nil,nil
if was[entry.key]~=nil then
from=OF.rules.option_name(entry,was[entry.key])end
if now[entry.key]~=nil then
to=OF.rules.option_name(entry,now[entry.key])end
local ah={entry.name}if from~=nil then ah[#ah+1]=from end
if to~=nil then ah[#ah+1]=to end
moved[#moved+1]={name=entry.name,was=from,now=to,needles=ah}end
end
return moved
end
local function aL(from,bq,bA)from=math.max(1,math.min(from,#G.entries)+1)bq=math.min(bq,#G.entries)for index=from,bq do
local entry=G.entries[index]
local bZ=string.lower(tostring(entry.what or"").." "..tostring(entry.now or""))for _,aM in ipairs(bA)do
if type(aM)=="string"and#aM>=aQ
and string.find(bZ,string.lower(aM),1,true)~=nil then
return true
end
end
end
return false
end
function G.watch_room()if not OF.util.is_host()then return false end
local frame=N()if frame-ao<aJ then return false end
ao=frame
local ap=a2()if ap==nil then return false end
local ab=aR()if aa==nil then
aa,P,U=ap,ab,#G.entries
return false
end
local names={}for name in pairs(ap)do names[#names+1]=name end
for name in pairs(aa)do
if ap[name]==nil then names[#names+1]=name end
end
table.sort(names)
local moved={}for _,name in ipairs(names)do
local was,now=aa[name]or"",ap[name]or""if was~=now then
local a,b=was,now
if OF.util.asks(OF.panel,"differing_part")then
a,b=OF.panel.differing_part(was,now)end
moved[#moved+1]={name=name,was=was,now=now,needles={name,a,b}}end
end
local br={}if ab~=nil and P~=nil and ab~=P then
br=aS(P,ab)end
if#br>0 then
for index=#moved,1,-1 do
if moved[index].name==ay then
table.remove(moved,index)end
end
for _,change in ipairs(br)do moved[#moved+1]=change end
end
local b_=#G.entries
local filed,more=0,0
for _,change in ipairs(moved)do
if aL(U,b_,change.needles)then
elseif filed>=aK then
more=more+1
else
filed=filed+1
G.auto(OF.lang.fill("@ changed",change.name),change.was,change.now)end
end
if more>0 then
G.auto(OF.lang.fill("and @ more settings moved",more))end
aa,P,U=ap,ab,#G.entries
return filed>0 or more>0
end
function G.forget_room()aa,P,ao,U=nil,nil,-9999,0
end
function G.refused_by_feature()
local list={}if not OF.util.asks(OF.trouble,"refusals")then return list end
if type(OF.trouble.refusals)~="table"then return list end
local bK={}for order,entry in ipairs(OF.trouble.refusals)do
local key=entry.feature
if type(key)=="string"and key~=""then
local got=bK[key]if got==nil then
got={feature=key,count=0,names={},order=order}bK[key]=got
list[#list+1]=got
end
got.count=got.count+(tonumber(entry.count)or 1)if entry.name~=nil and entry.name~=""then
got.names[#got.names+1]=tostring(entry.name)end
end
end
table.sort(list,function(a,b)if a.count~=b.count then return a.count>b.count end
return a.order<b.order
end)return list
end
function G.refused_help(entry)if entry==nil or#entry.names==0 then
return OF.lang.t("Somebody pressed this and their rank said no.")end
if#entry.names==1 then
return OF.lang.fill("@ pressed this and their rank said no.",
OF.util.shorten(entry.names[1],14))end
return OF.lang.fill("@ and @ other(s) pressed this and their rank said no.",
OF.util.shorten(entry.names[1],14),#entry.names-1)end
function G.reset_screen()
local panel=OF.panel
if type(panel)~="table"then return false end
local moved=panel.logWho~=nil or panel.logKind~=nil or panel.logSince~=nil
panel.logWho,panel.logKind,panel.logSince=nil,nil,nil
return moved
end
G.KIND_TINT={[G.KIND_MENU]={225,225,225},[G.KIND_ACTION]={255,196,120},[G.KIND_ROOM]={150,190,255},[G.KIND_MINE]={165,165,170},}
function G.age_band(aW)if aW==nil then return 5 end
aW=tonumber(aW)or 0
if aW<R then return 1 end
if aW<10*R then return 2 end
if aW<60*R then return 3 end
return 4
end
function G.age_heading(band)if band==1 then return OF.lang.t("In the last minute")end
if band==2 then return OF.lang.t("In the last ten minutes")end
if band==3 then return OF.lang.t("In the last hour")end
if band==5 then return OF.lang.t("From an earlier session")end
return OF.lang.t("Earlier this session")end
local function bf(panel)
local rows={}
local who=panel.logWho
if who==""then who=nil end
local kind=panel.logKind
local within=panel.logSince
local found=G.filtered(who,kind,within)
local names=G.people()
local refused=G.refused_by_feature()if#refused>0 then
local bP=math.min(#refused,aD)table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Stopped by a rank")),
OF.lang.fill("@ thing(s) somebody pressed and their rank would not let them",#refused)))for index=1,bP do
local entry=refused[index]
local bL=entry.feature
if OF.util.asks(OF.perms,"LABELS")then
bL=OF.perms.LABELS[entry.feature]or entry.feature
end
table.insert(rows,panel.with_help(panel.with_right(panel.with_walk(panel.label_row(OF.lang.t(bL),255,200,120)),
OF.lang.fill("@ time(s)",entry.count)),G.refused_help(entry)))end
local bg=panel.host_row("settings",
OF.lang.t("Set who may do these..."),255,255,255,
function()panel.go("perms")end)panel.with_help(bg,OF.lang.t("opens the ladder, where the rung each of these wants is set"))table.insert(rows,bg)end
if#names>0 then
local ax=panel.row(panel.tick(who~=nil,OF.lang.t("One name only")),255,200,120,function()panel.logWho=G.next_stop(names,panel.logWho)panel.scroll=0
end)panel.level_right(ax,who~=nil,who~=nil
and OF.util.shorten(who,14)or nil)panel.with_help(ax,OF.lang.t("step through every name this log holds, the lobby itself among them"))if type(panel.pop_row)=="function"then
local items={panel.row(OF.lang.t("everybody"),255,255,255,function()panel.logWho=nil
panel.scroll=0
end)}for _,name in ipairs(names)do
local one=name
items[#items+1]=panel.row(OF.util.shorten(one,14),255,255,255,function()panel.logWho=one
panel.scroll=0
end)end
local bU=panel.pop_row(OF.lang.t("One name..."),items,255,200,120)bU.key="actionlog:who"ax=panel.with_help(panel.with_right(bU,who~=nil and OF.util.shorten(who,14)or OF.lang.t("everybody")),OF.lang.t("every name this log holds, the lobby itself among them"))end
table.insert(rows,ax)end
local sort=panel.row(panel.tick(kind~=nil and kind~="",OF.lang.t("One kind only")),255,200,120,function()panel.logKind=G.next_stop(G.KIND_STOPS,panel.logKind)panel.scroll=0
end)panel.level_right(sort,kind~=nil and kind~="",G.kind_name(kind))panel.with_help(sort,OF.lang.t("narrow the list to one sort of line"))table.insert(rows,sort)
local when=panel.row(panel.tick(within~=nil and within>0,OF.lang.t("Recent only")),255,200,120,function()panel.logSince=G.next_stop(G.WHEN_STOPS,panel.logSince)panel.scroll=0
end)panel.level_right(when,within~=nil and within>0,G.when_name(within))panel.with_help(when,OF.lang.t("drop everything older than the stretch of time on the right"))table.insert(rows,when)if#found~=G.count()then
table.insert(rows,panel.with_help(panel.label_row(
OF.lang.fill("@ of @ shown",#found,G.count())),
OF.lang.t("how much of the record the rows above are letting past")))end
if#found==0 then
local bM=OF.lang.t("Nothing recorded yet.")if G.count()>0 then
bM=OF.lang.t("Nothing here matches. Widen it with the rows above.")end
table.insert(rows,panel.with_help(panel.label_row(bM),
OF.lang.t("there is nothing to show under the rows above")))end
local bQ=N()
local aN=nil
for index=#found,1,-1 do
local entry=found[index]
local at=tonumber(entry.at)
local band=G.age_band(at~=nil and(bQ-at)or nil)if band~=aN then
aN=band
table.insert(rows,panel.with_help(panel.header_row(G.age_heading(band)),
OF.lang.t("the lines under this heading happened in that stretch of time, newest first")))end
local a3=entry.whoRaw~=nil and OF.util.name_closed(entry.whoRaw,14)or OF.util.shorten(entry.who,14)if entry.rank~=nil and entry.rank~=""then
a3=a3.." ("..entry.rank..")"end
local bB=entry.who
local ai=""if entry.case~=nil and OF.util.asks(OF.trouble,"case_suffix")then
ai=OF.trouble.case_suffix(entry.case)end
local budget=bo-#ai
if budget<O then budget=O end
local change=nil
if entry.was~=nil or entry.now~=nil then
change=OF.util.shorten(tostring(entry.was or OF.lang.t("nothing")).." -> "..tostring(entry.now or OF.lang.t("nothing")),aY)end
local function bh(most)if change==nil then
return OF.util.shorten(entry.what,most)..ai
end
local room=most-#change-2
if room<O then room=O end
return OF.util.shorten(entry.what,room)..ai.."  "..change
end
local sentence=bh(budget)
local room=panel.text_room~=nil and panel.text_room(nil)or nil
if room~=nil and panel.ROW_SCALE~=nil then
local bN=OF.util.width(tostring(entry.time or"").."  "..a3.."  ",panel.ROW_SCALE)while budget>O
and bN+OF.util.width(sentence,panel.ROW_SCALE)>room do
budget=budget-1
sentence=bh(budget)end
sentence=OF.util.fit(sentence,panel.ROW_SCALE,room-bN)end
local bs=G.KIND_TINT[entry.kind or""]or G.KIND_TINT[G.KIND_MENU]
local line=panel.log_line(entry.time,a3,sentence,bs[1],bs[2],bs[3],function()panel.logWho=bB
panel.scroll=0
end)panel.with_help(line,OF.lang.t("press to read this name's lines on their own"))rows[#rows+1]=line
end
if#names>1 and who==nil then
table.insert(rows,panel.header_row(OF.lang.t("Show one name only")))for _,name in ipairs(names)do
table.insert(rows,panel.with_help(panel.row(name,255,255,255,function()panel.logWho=name
panel.scroll=0
end),
OF.lang.t("show only the lines this name is in")))end
end
local clear=panel.host_row("jail",OF.lang.t("Clear the log"),255,140,90,function()G.clear()panel.scroll=0
end,function()OF.util.report(OF.net.cohost_does(G.CLEAR_ACTION))end)if clear.action~=nil and not OF.util.is_host()then
clear=panel.confirm_row("clearactionlog",OF.lang.t("Clear the log"),255,140,90,function()
OF.util.report(OF.net.cohost_does(G.CLEAR_ACTION))panel.scroll=0
end)elseif clear.action~=nil then
clear=panel.confirm_row("clearactionlog",OF.lang.t("Clear the log"),255,140,90,function()G.clear()panel.scroll=0
end)end
panel.with_help(clear,OF.lang.t("throw the whole record away and start it empty"))table.insert(rows,clear)table.insert(rows,panel.back_row())return rows
end
function G.build_page(panel)
local own=G.entries
G.entries=G.shown()
local ok,rows=pcall(bf,panel)G.entries=own
if not ok then error(rows,0)end
return rows
end
do
local aO="actionlog.txt"
local bO="oflog 1"
local bV="\t"
local bi={"time","who","rank","kind","what","was","now","case"}
local function b0(text)if text==nil then return""end
return(string.gsub(tostring(text),"[%z\1-\31]"," "))end
local function J(b1)
local hide=OF.util.binding("mod_fs_hide_errors")if hide~=nil then pcall(hide,true)end
local ok,result=pcall(b1)if hide~=nil then pcall(hide,false)end
if not ok then return nil end
return result
end
local function fs(make)
local get=OF.util.binding("mod_fs_get")if get==nil then return nil end
local bu=J(function()return get()end)if bu~=nil or not make then return bu end
local aA=OF.util.binding("mod_fs_get_last_error")
local bW=aA~=nil and J(function()return aA()end)or nil
if type(bW)=="string"and bW~=""then return nil end
local bj=OF.util.binding("mod_fs_exists")if bj~=nil and J(function()return bj()end)==true then return nil end
local bk=OF.util.binding("mod_fs_create")if bk==nil then return nil end
return J(function()return bk()end)end
local function bl(a4,make)if a4==nil then return nil end
local file=J(function()return a4:get_file(aO)end)if file==nil and make then
file=J(function()return a4:create_file(aO,true)end)end
if file==nil then return nil end
J(function()return file:set_text_mode(true)end)J(function()return file:rewind()end)return file
end
local function aT(line)
local entry,index={},1
for piece in string.gmatch(line..bV,"([^\t]*)\t")do
local field=bi[index]if field==nil then break end
if piece~=""then entry[field]=piece end
index=index+1
end
if entry.what==nil or entry.what==""then return nil end
entry.time=entry.time or"--:--"entry.who=entry.who or OF.lang.t("the host")entry.rank=entry.rank or""entry.kind=entry.kind or G.KIND_ACTION
return entry
end
function G.from_disk()
local file=bl(fs(false),false)if file==nil then return{}end
local text=J(function()return file:read_string()end)if type(text)~="string"or text==""then return{}end
local lines={}for line in string.gmatch(text.."\n","([^\n]*)\n")do
lines[#lines+1]=line
end
if lines[1]~=bO then return{}end
local kept={}for index=#lines,2,-1 do
if lines[index]~=""and#kept<bC then
local entry=aT(lines[index])if entry~=nil then kept[#kept+1]=entry end
end
end
local found={}for index=#kept,1,-1 do found[#found+1]=kept[index]end
return found
end
local function rewrite(file,text)
local size=tonumber(file.size)or 0
if size>0 then J(function()return file:erase(size)end)end
J(function()return file:rewind()end)return J(function()return file:write_string(text)end)==true
end
local aB=3
local refused=0
function G.commit(force,bn)if not ae then return false end
if refused>=aB and not force then return false end
local bR=fs(true)
local file=bl(bR,true)if file==nil then refused=refused+1;return false end
local out={bO}for _,entry in ipairs(G.entries)do
local row={}for index,field in ipairs(bi)do
row[index]=b0(entry[field])end
out[#out+1]=table.concat(row,bV)end
if not rewrite(file,table.concat(out,"\n").."\n")then
refused=refused+1
return false
end
if not bn then OF.fsb.mark("actionlog")end
ae=false
refused=0
return true
end
OF.fsb.register("actionlog",function()if not ae then return nil end
return G.commit(true,true)end)hook_event(HOOK_ON_LEVEL_INIT,function()G.commit()end)hook_event(HOOK_ON_EXIT,function()G.commit(true)end)
function G.restore()
local found=G.from_disk()for _,entry in ipairs(found)do
G.entries[#G.entries+1]=entry
end
ae=false
return#found
end
hook_event(HOOK_ON_MODS_LOADED,function()G.restore()end)end
