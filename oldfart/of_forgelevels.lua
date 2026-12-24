OF=OF or{}
OF.forgelevels=OF.forgelevels or{}
local fl=OF.forgelevels
fl.MOST=10
fl.NAME_MOST=24
fl.PART=1000
fl.OBJECT_PARTS=12
fl.TERRAIN_PARTS=24
fl.INDEX="flindex"
fl.VERSION=1
fl.SETTLE=20
fl.TERRAIN_PER_FRAME=16
fl.MATCH=12
fl.BUILDS={
}
fl.pendingName=fl.pendingName or nil
fl.visit=fl.visit or nil
fl.loadedUpto=fl.loadedUpto or{}
function fl.clean_name(text)
local s=string.gsub(tostring(text or""),"[^%w %-%.!'%?]","")
s=string.gsub(string.gsub(s,"^%s+",""),"%s+$","")
s=string.gsub(s,"%s+"," ")
return string.sub(s,1,fl.NAME_MOST)
end
local function G(key)return OF.util.stored(key)end
function fl.index()
local out={}
for n in tostring(G(fl.INDEX)or""):gmatch("%d+")do out[#out+1]=tonumber(n)end
return out
end
local function N(list)
if#list==0 then return OF.util.clear(fl.INDEX)end
local parts={}
for _,n in ipairs(list)do parts[#parts+1]=tostring(n)end
return OF.util.store_soon(fl.INDEX,table.concat(parts,","))
end
local function field(v)return(string.gsub(tostring(v==nil and"-"or v),"|",""))end
function fl.meta_text(m)
return table.concat({tostring(fl.VERSION),field(m.name),field(m.base),field(m.vanilla),
field(m.area or 1),field(m.act or 1),field(m.levelName),field(m.things or 0),
field(m.strokes or 0),field(m.objectParts or 0),field(m.terrainParts or 0)},"|")
end
function fl.meta_read(text)
if type(text)~="string"then return nil end
local f={}
for word in(text.."|"):gmatch("([^|]*)|")do f[#f+1]=word end
if tonumber(f[1])~=fl.VERSION or#f<11 then return nil end
local function U(v,d)return math.floor(tonumber(v)or d)end
return{name=f[2],base=f[3]~="-"and f[3]or nil,vanilla=tonumber(f[4]),
area=U(f[5],1),act=U(f[6],1),levelName=f[7],things=U(f[8],0),
strokes=U(f[9],0),objectParts=math.min(U(f[10],0),fl.OBJECT_PARTS),
terrainParts=math.min(U(f[11],0),fl.TERRAIN_PARTS)}
end
function fl.meta(n)return fl.meta_read(G("fl"..n.."m"))end
function fl.list()
local out={}
for _,n in ipairs(fl.index())do
local m=fl.meta(n)
if m~=nil then
m.slot=n
out[#out+1]=m
end
end
return out
end
function fl.read(n)
local m=fl.meta(n)
if m==nil then return nil end
local rows,wires={},{}
for k=1,m.objectParts do rows[#rows+1]=G("fl"..n.."o"..k)or""end
for k=1,m.terrainParts do
for w in tostring(G("fl"..n.."t"..k)or""):gmatch("[^%.]+")do wires[#wires+1]=w end
end
m.rows,m.terrain=table.concat(rows,";"),wires
m.circuit=G("fl"..n.."a")
return m
end
local function cut(items,aw,most)
local parts,current,count={},"",0
for _,aa in ipairs(items)do
if#aa<=fl.PART then
local add=current==""and aa or(current..aw..aa)
if#add>fl.PART then
if#parts+1>=most then
if current~=""then parts[#parts+1]=current end
return parts,count
end
parts[#parts+1]=current
current=aa
else
current=add
end
count=count+1
end
end
if current~=""then parts[#parts+1]=current end
return parts,count
end
fl.cut=cut
function fl.base_here()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil then return nil end
local level,area,act=np.currLevelNum,np.currAreaIndex or 1,np.currActNum or 1
local out={level=level,area=area,act=act}
local build=fl.build_here()
if build~=nil then
out.base=build.key
elseif OF.util.asks(OF.venues,"wanted")and OF.venues.wanted()~=nil then
out.base=OF.venues.wanted()
elseif OF.arena~=nil and type(OF.arena.PLACES)=="table"and OF.util.asks(OF.arena,"find")then
for _,row in ipairs(OF.arena.PLACES)do
if row.script~=nil then
local place=OF.arena.find(row.key)
if place~=nil and place.level==level and(place.area or 1)==area then
out.base=row.key
break
end
end
end
end
if out.base==nil then
if level==nil or level>=(CUSTOM_LEVEL_NUM_START or 50)then return nil end
out.vanilla=level
end
local name=nil
if out.base~=nil and OF.util.asks(OF.arena,"name_of")then name=OF.arena.name_of(out.base)end
if name==nil and OF.util.asks(OF.util,"level_name")then
local ok,n=pcall(OF.util.level_name,level,area)
if ok then name=n end
end
out.levelName=tostring(name or("level "..tostring(level)))
return out
end
function fl.terrain_here()
local aB=OF.terrain~=nil and OF.terrain._ or nil
local X=aB~=nil and aB.net or nil
local A=aB~=nil and aB.current or nil
if X==nil or A==nil or X.my_key==nil then return{}end
local key=X.my_key(A)
local L=X.logs~=nil and X.logs[key]or nil
if L==nil then return{}end
local out={}
for q=(fl.loadedUpto[key]or 0)+1,L.top or 0 do
local ev=L.ev[q]
if ev~=nil and ev.op~="nop"and ev.op~="unq"then
local am=ev.wire or X.pack(ev)
if am~=nil then out[#out+1]=am end
end
end
return out
end
local function ae(list)
local taken={}
for _,n in ipairs(list)do taken[n]=true end
for n=1,fl.MOST do if not taken[n]then return n end end
return nil
end
function fl.next_name(levelName)
local ao=fl.clean_name(fl.pendingName or"")
if ao~=""then return ao end
local base=fl.clean_name(levelName or"Forge level")
if base==""then base="Forge level"end
local names={}
for _,m in ipairs(fl.list())do names[m.name]=true end
for k=1,fl.MOST+1 do
local name=string.sub(base,1,fl.NAME_MOST-3).." "..k
if not names[name]then return name end
end
return base
end
function fl.keep(name)
if not OF.util.is_host()then return false,"Only the host keeps a build as a level."end
local F=OF.forge
if F==nil or F.keep_capture==nil or F.keep_parse==nil then return false,"The Forge is not loaded."end
local list=fl.index()
local slot=ae(list)
if slot==nil then
return false,OF.lang.fill("@ kept levels already - delete one first",tostring(fl.MOST))
end
local base=fl.base_here()
if base==nil then return false,"This level cannot be kept."end
local rows={}
for _,r in ipairs(F.keep_parse((F.keep_capture())))do rows[#rows+1]=r.text end
local wires=fl.terrain_here()
if#rows==0 and#wires==0 then return false,"Nothing is built here yet."end
local ag,things=cut(rows,";",fl.OBJECT_PARTS)
local ah,strokes=cut(wires,".",fl.TERRAIN_PARTS)
name=fl.clean_name(name or fl.next_name(base.levelName))
if name==""then name=fl.next_name(base.levelName)end
local m={name=name,base=base.base,vanilla=base.vanilla,area=base.area,act=base.act,
levelName=base.levelName,things=things,strokes=strokes,
objectParts=#ag,terrainParts=#ah}
for k,part in ipairs(ag)do OF.util.store_soon("fl"..slot.."o"..k,part)end
for k,part in ipairs(ah)do OF.util.store_soon("fl"..slot.."t"..k,part)end
OF.util.store_soon("fl"..slot.."m",fl.meta_text(m))
local C=OF.logic~=nil and OF.logic.circuit or nil
local machine=C~=nil and type(C.snapshot)=="function"and C.snapshot()or nil
if machine~=nil then
OF.util.store_soon("fl"..slot.."a",machine)
elseif G("fl"..slot.."a")~=nil then
OF.util.clear("fl"..slot.."a")
end
local ak=fl.stars_key(base)
local stars=ak~=nil and OF.util.asks(OF.bonusstars,"export")and OF.bonusstars.export(ak)or nil
if stars~=nil then
OF.util.store_soon("fl"..slot.."s",tostring(stars.course or"-").."|"..stars.rows.."|"..stars.names)
elseif G("fl"..slot.."s")~=nil then
OF.util.clear("fl"..slot.."s")
end
list[#list+1]=slot
N(list)
fl.pendingName=nil
if things<#rows or strokes<#wires then
OF.notify.show("Kept @ - @ did not fit","warn",5,name,
OF.lang.fill("@ things and @ strokes",tostring(#rows-things),tostring(#wires-strokes)))
else
OF.notify.show("Kept @ as a level: @","info",4,name,
OF.lang.fill("@ things, @ strokes",tostring(things),tostring(strokes)))
end
if OF.util.asks(OF.actionlog,"by_hand")then
OF.actionlog.by_hand(OF.util.presser(),OF.lang.fill("kept the build as a level: @",name))
end
return true,slot
end
function fl.stars_key(base)
if base==nil or not OF.util.asks(OF.bonusstars,"vanilla_key")then return nil end
local V=OF.venues
if base.base~=nil and V~=nil and type(V.LAYOUTS)=="table"and V.LAYOUTS[base.base]~=nil then
return base.base
end
if base.vanilla~=nil then return OF.bonusstars.vanilla_key(base.vanilla)end
return nil
end
local function T(n,m)
for k=1,math.max(m and m.objectParts or 0,fl.OBJECT_PARTS)do
if G("fl"..n.."o"..k)~=nil then OF.util.clear("fl"..n.."o"..k)end
end
for k=1,math.max(m and m.terrainParts or 0,fl.TERRAIN_PARTS)do
if G("fl"..n.."t"..k)~=nil then OF.util.clear("fl"..n.."t"..k)end
end
OF.util.clear("fl"..n.."m")
if G("fl"..n.."a")~=nil then OF.util.clear("fl"..n.."a")end
if G("fl"..n.."s")~=nil then OF.util.clear("fl"..n.."s")end
end
function fl.forget(n)
if not OF.util.is_host()then return false,"Only the host deletes a kept level."end
local m=fl.meta(n)
T(n,m)
local kept={}
for _,s in ipairs(fl.index())do if s~=n then kept[#kept+1]=s end end
N(kept)
if m~=nil then OF.notify.show("Deleted the kept level @","info",3,m.name)end
return true
end
function fl.rename(n,name)
if not OF.util.is_host()then return false,"Only the host renames a kept level."end
local m=fl.meta(n)
if m==nil then return false,"That kept level is gone."end
name=fl.clean_name(name)
if name==""then return false,"Say the name first: /keeplevel [name]"end
m.name=name
OF.util.store_soon("fl"..n.."m",fl.meta_text(m))
fl.pendingName=nil
return true
end
function fl.chat(ax)
if not OF.util.is_host()then
OF.util.chat(OF.lang.t("Only the host keeps a build as a level."),"warn")
return true
end
local name=fl.clean_name(ax)
if name==""then
OF.util.chat(OF.lang.t("Say a name: /keeplevel [name], then Forge > Level > Keep as a level."),"warn")
return true
end
fl.pendingName=name
OF.util.chat(OF.lang.fill("The next kept level is called @ - keep it on Forge > Level > Keep as a level.",name))
return true
end
function fl.page(panel)
local rows,P={},{}
if not OF.util.is_host()then
table.insert(rows,panel.label_row(OF.lang.t("Only the host keeps a build as a level")))
table.insert(rows,panel.back_row())
return rows,P
end
local list=fl.list()
local base=fl.base_here()
local next=fl.next_name(base~=nil and base.levelName or nil)
table.insert(rows,panel.with_help(panel.with_right(panel.gated_row("spawn_object",
OF.lang.t("Keep this build as a level"),255,255,255,
function()OF.util.report(fl.keep())end),next),
OF.lang.t("a copy of the things and the terrain here, for the Studio")))
table.insert(rows,panel.label_row(OF.lang.t("Say /keeplevel and a name in chat to name it first")))
table.insert(rows,panel.with_right(panel.label_row(OF.lang.t("Kept levels")),
OF.lang.fill("@ of @",tostring(#list),tostring(fl.MOST))))
for _,m in ipairs(list)do
local slot,name=m.slot,m.name
table.insert(rows,panel.with_right(panel.header_row(name),m.levelName))
P[#P+1]=name
table.insert(rows,panel.with_right(panel.label_row(OF.lang.t("Kept")),
OF.lang.fill("@ things, @ strokes",tostring(m.things),tostring(m.strokes))))
local ab=fl.clean_name(fl.pendingName or"")
if ab~=""and ab~=name then
table.insert(rows,panel.with_help(panel.row(OF.lang.fill("Rename to @",ab),
255,255,255,function()OF.util.report(fl.rename(slot,ab))end),
OF.lang.t("the name you said last in chat")))
end
table.insert(rows,panel.with_help(panel.gated_confirm_row("spawn_object",
"forgelevelgone"..slot,OF.lang.t("Delete this kept level"),255,200,140,
function()OF.util.report(fl.forget(slot))end),
OF.lang.t("the copy goes; a level exported from it stays")))
end
if OF.panel~=nil and OF.panel.PAGES~=nil and OF.panel.PAGES.forgelevels~=nil then
OF.panel.PAGES.forgelevels.shutOnArrival=P
end
table.insert(rows,panel.back_row())
return rows,P
end
function fl.level_row(panel,rows)
if not OF.util.is_host()then return 0 end
table.insert(rows,panel.with_help(panel.with_right(panel.row(
OF.lang.t("Keep as a level..."),255,255,255,function()panel.go("forgelevels")end),
OF.lang.fill("@ of @",tostring(#fl.index()),tostring(fl.MOST))),
OF.lang.t("a named copy of this build, for the Studio to export")))
return 1
end
fl.SWEEP={"bosses","hazards","enemies","projectiles","spawners","bystanders","currents","cannons","pickups"}
function fl.register_places()
local A=OF.arena
if A==nil or type(A.PLACES)~="table"then return 0 end
local have,n={},0
for _,row in ipairs(A.PLACES)do have[row.key]=true end
for _,b in ipairs(fl.BUILDS)do
if type(b)=="table"and type(b.key)=="string"and not have[b.key]then
local modes=type(b.onlyFor)=="table"and b.onlyFor or{}
table.insert(A.PLACES,{key=b.key,name=b.name,blurb=b.blurb or"a Forge build kept as a level",
note=b.note or"a Forge build on a level of its own",level=b.level,script=b.script,
area=b.area or 1,act=b.act or 1,sweep=fl.SWEEP,suits=modes,onlyFor=modes,
forgeBuild=true})
have[b.key]=true
n=n+1
end
end
return n
end
fl.register_places()
function fl.build_of(key)
for _,b in ipairs(fl.BUILDS)do if b.key==key then return b end end
return nil
end
function fl.build_here()
local open=gGlobalSyncTable~=nil and gGlobalSyncTable.ofArenaPlace or nil
if type(open)~="string"or open==""then return nil end
local b=fl.build_of(open)
if b==nil or not OF.util.asks(OF.arena,"find")then return nil end
local place=OF.arena.find(b.key)
local ap=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if place==nil or ap==nil or place.level~=ap.currLevelNum or(place.area or 1)~=(ap.currAreaIndex or 1)then
return nil
end
return b
end
function fl.payload_here()
local b=fl.build_here()
if b~=nil then
return{key=b.key,rows=b.forgeRows,terrain=b.forgeTerrain,circuit=b.forgeCircuit,build=true,
stars=b.bonusStars,starNames=b.bonusNames}
end
local V=OF.venues
if V==nil or type(V.LAYOUTS)~="table"or not OF.util.asks(V,"wanted")then return nil end
local key=V.wanted()
local layout=key~=nil and V.LAYOUTS[key]or nil
if layout==nil or(layout.forgeRows==nil and layout.forgeTerrain==nil)then return nil end
return{key=key,rows=layout.forgeRows,terrain=layout.forgeTerrain,circuit=layout.forgeCircuit}
end
function fl.standing(row)
local entry=OF.util.asks(OF.spawner,"find")and OF.spawner.find(row.key)or nil
if entry==nil or entry.bhv==nil then return true end
local first=OF.util.binding("obj_get_first_with_behavior_id")
local ai=OF.util.binding("obj_get_next_with_same_behavior_id")
if first==nil or ai==nil then return false end
local o,guard=first(entry.bhv),0
while o~=nil and guard<4000 do
if o.activeFlags~=0 and math.abs((o.oPosX or 0)-row.x)<=fl.MATCH and math.abs((o.oPosY or 0)-row.y)<=fl.MATCH
and math.abs((o.oPosZ or 0)-row.z)<=fl.MATCH then
return true
end
o=ai(o)
guard=guard+1
end
return false
end
function fl.take_down(key)
local F=OF.forge
if F==nil or type(F.placed)~="table"then return 0 end
local kept,n={},0
for _,entry in ipairs(F.placed)do
if entry.shipped==key then
if entry.object~=nil and entry.object.activeFlags~=0 and OF.util.asks(OF.spawner,"take_down")then
OF.spawner.take_down(entry.object,entry.key)
n=n+1
end
else
kept[#kept+1]=entry
end
end
F.placed=kept
return n
end
local function O(p)
local aq=gNetworkPlayers[0]
return string.format("%s|%.0f:%.0f:%.0f",p.key,aq.currLevelNum or 0,aq.currAreaIndex or 0,aq.currActNum or 0)
end
function fl.visit_start(p)
local V={name=O(p),key=p.key,build=p.build,waited=0,rows=nil,wires=nil,logKey=nil}
fl.visit=V
return V
end
local function R(V,p)
local F=OF.forge
V.rows={}
if type(p.rows)=="string"and p.rows~=""and F~=nil and F.keep_parse~=nil then
for _,row in ipairs(F.keep_parse(p.rows))do
if not fl.standing(row)then V.rows[#V.rows+1]=row end
end
end
V.wires={}
local av=OF.terrain~=nil and OF.terrain._ or nil
local al=av~=nil and av.net or nil
local A=av~=nil and(type(av.area)=="function"and av.area()or av.current)or nil
if al~=nil and A~=nil and type(p.terrain)=="table"and#p.terrain>0 then
V.logKey=al.my_key(A)
local L=al.logs~=nil and al.logs[V.logKey]or nil
if L==nil or(L.top or 0)==0 then
for _,w in ipairs(p.terrain)do V.wires[#V.wires+1]=w end
end
end
V.at,V.wireAt=1,1
if p.build and type(p.stars)=="string"and p.stars~=""and OF.util.asks(OF.bonusstars,"import")then
OF.bonusstars.import(OF.bonusstars.key_here(),p.stars,p.starNames)
end
end
function fl.lay_step(V)
local F=OF.forge
local ad,J=0,0
local pace=(F~=nil and F.keep_pace~=nil)and F.keep_pace()or 4
while V.at<=#V.rows and ad<pace do
local row=V.rows[V.at]
V.at=V.at+1
local o=F.keep_one(row)
if o~=nil then
local entry=F.placed[#F.placed]
if entry~=nil and entry.object==o then entry.shipped=V.key end
ad=ad+1
end
end
local aC=OF.terrain~=nil and OF.terrain._ or nil
local aj=aC~=nil and aC.net or nil
local list={}
while aj~=nil and V.wireAt<=#V.wires and J<fl.TERRAIN_PER_FRAME do
local ay=aj.unpack(V.wires[V.wireAt])
V.wireAt=V.wireAt+1
if ay~=nil then
local a=aj.host_number(V.logKey,ay,false)
if a~=nil then
list[#list+1]=a
fl.loadedUpto[V.logKey]=a.q
J=J+1
end
end
end
if#list>0 then
aj.host_send(V.logKey,list)
aj.after_store(V.logKey)
end
return ad,J
end
function fl.update()
if OF.util==nil or not OF.util.is_host()then return end
local az=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if az==nil then return end
local p=fl.payload_here()
local V=fl.visit
if p==nil then
if V~=nil then
if V.build then fl.take_down(V.key)end
fl.visit=nil
end
return
end
if V==nil or V.name~=O(p)then
if V~=nil and V.build and V.key~=p.key then fl.take_down(V.key)end
V=fl.visit_start(p)
end
if V.done then return end
if not az.currAreaSyncValid then V.waited=0;return end
V.waited=V.waited+1
if V.waited<fl.SETTLE then return end
if V.rows==nil then R(V,p)end
fl.lay_step(V)
if V.at>#V.rows and V.wireAt>#V.wires then
V.done=true
local C=OF.logic~=nil and OF.logic.circuit or nil
if type(p.circuit)=="string"and p.circuit~=""and C~=nil and type(C.restore_snapshot)=="function"then
C.restore_snapshot(p.circuit)
end
end
end
hook_event(HOOK_UPDATE,function()fl.update()end,{group="FREE"})
hook_chat_command("keeplevel","- name the Forge build the host keeps as a level",
function(aA)return fl.chat(aA)end)
function fl.ready()return true end
