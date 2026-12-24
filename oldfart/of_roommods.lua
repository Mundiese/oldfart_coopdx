OF=OF or{}
OF.roommods=OF.roommods or{}
local G=OF.roommods
local ag=35*1048576
function G.tags(text)
local out={}if type(text)~="string"then return out end
for token in string.gmatch(text,"[^ ]+")do
table.insert(out,token)end
return out
end
function G.shared(a,b)
local out={}if a==nil or b==nil then return out end
local ak={}for _,tag in ipairs(b)do ak[tag]=true end
local already={}for _,tag in ipairs(a)do
if ak[tag]and not already[tag]then
already[tag]=true
table.insert(out,tag)end
end
return out
end
function G.engine_sees(a,b)if a==nil or b==nil then return false end
if#a==0 or#b==0 then return false end
for index,ai in ipairs(a)do
if index==1 then
for _,al in ipairs(b)do
if ai==al then return true end
end
elseif ai==b[1]then
return true
end
end
return false
end
local function ab(name)if type(name)~="string"then return false end
local lower=string.lower(name)return string.find(lower,"(wip)",1,true)~=nil
or string.find(lower,"[wip]",1,true)~=nil
end
local function J(bytes)if type(bytes)~="number"or bytes<=0 then return nil end
if bytes>=1048576 then
return string.format("%.1f MB",bytes/1048576)end
return string.format("%.0f KB",bytes/1024)end
G.size_text=J
function G.list()
local mods=gActiveMods
if not OF.is_object(mods)then return nil end
local own=OF.own_mod and OF.own_mod()or nil
local out={}for index=0,63 do
local mod=mods[index]if OF.is_object(mod)and type(mod.name)=="string"then
local category=mod.category
if type(category)~="string"or category==""then category=nil end
table.insert(out,{index=index,name=OF.util.plain(mod.name),category=category,tags=G.tags(mod.incompatible),declared=type(mod.incompatible)=="string"and mod.incompatible or nil,files=type(mod.fileCount)=="number"and mod.fileCount or nil,bytes=type(mod.size)=="number"and mod.size or nil,pausable=mod.pausable~=false,quiet=mod.ignoreScriptWarnings==true,off=mod.enabled==false,wip=ab(mod.name),ours=own~=nil and mod==own,})end
end
return out
end
function G.clash_line(ah)return"Warning: "..ah.a.name.." and "..ah.b.name.." both claim the same job"end
function G.clashes(list)list=list or G.list()
local out={}if list==nil then return out end
for i=1,#list do
for j=i+1,#list do
local a,b=list[i],list[j]
local tags=G.shared(a.tags,b.tags)if#tags>0 then
table.insert(out,{a=a,b=b,tags=tags,seen=G.engine_sees(a.tags,b.tags),mine=a.ours or b.ours,})end
end
end
local function aj(X)return(X.mine and"0"or"1")..(X.seen and"1"or"0")..X.a.name.."\1"..X.b.name
end
table.sort(out,function(x,y)return aj(x)<aj(y)end)return out
end
function G.notices(list)list=list or G.list()
local out={}if list==nil then return out end
local function say(am,text)table.insert(out,{tone=am,text=text})end
for _,entry in ipairs(list)do
if not entry.pausable then
say("warn",entry.name.." turns off pausing - alone in the lobby, this game will not pause.")end
end
local counted,order={},{}for _,entry in ipairs(list)do
if counted[entry.name]==nil then
counted[entry.name]=0
table.insert(order,entry.name)end
counted[entry.name]=counted[entry.name]+1
end
for _,name in ipairs(order)do
if counted[name]>1 then
say("warn",counted[name].." copies of "..name.." are loaded at once - they will overwrite each other.")end
end
for _,entry in ipairs(list)do
if entry.off then
if entry.bytes~=nil and entry.bytes>=ag then
say("warn",entry.name.." is over the 35 MB limit, so the game switched it off.")else
say("warn",entry.name.." is in the lobby's list but the game has it switched off.")end
end
if entry.quiet then
say("info",entry.name.." has its warnings silenced - if it goes wrong, nothing on screen will say so.")end
end
if OF.util.is_host()then
local total,O=0,0
for _,entry in ipairs(list)do
if entry.bytes~=nil then
total=total+entry.bytes
if entry.wip then O=O+entry.bytes end
end
end
local all=J(total)if all~=nil then
say("info","A joining player is sent up to "..all.." of mods.")end
local again=J(O)if again~=nil then
say("info",again.." of that is marked (wip): it is never saved on their machine, so it is sent again on every join.")end
end
local N=0
for _,entry in ipairs(list)do
if#entry.tags==0 then N=N+1 end
end
if N>0 then
say("info",N.." of them declare no tags, so nothing in this lobby can ever be ruled out against them.")end
return out
end
function G.build_page(panel)
local rows={}
local list=G.list()if list==nil then
table.insert(rows,panel.label_row("This build cannot be asked what else is loaded."))table.insert(rows,panel.label_row("Nothing is wrong - the game is older than the answer."))table.insert(rows,panel.back_row("control"))return rows
end
local host=OF.util.is_host()table.insert(rows,panel.with_help(panel.label_row(#list.." mod(s) are running in this lobby."),"everything the host has on, this one included"))table.insert(rows,panel.with_help(panel.label_row(host
and"They are this machine's own, and every joiner is sent them."or"They came from the host. Only these are running here."),"a lobby runs one set of mods and the host owns it"))
local ad=nil
for _,entry in ipairs(list)do
if entry.ours then ad=entry end
end
if ad~=nil and ad.declared~=nil then
table.insert(rows,panel.with_help(panel.label_row("This mod declares: "..ad.declared),"read back off this mod's own header, so the two cannot drift"))end
local U=G.clashes(list)
local R=0
for _,entry in ipairs(list)do
if not entry.ours then R=R+1 end
end
if#U>0 or R>=2 then
table.insert(rows,panel.header_row("Do two of them want the same thing?"))end
if#U==0 and R>=2 then
table.insert(rows,panel.with_help(panel.label_row("No two of them declare the same thing."),"nothing here is fighting anything else for the same job"))end
local ae=0
for _,P in ipairs(U)do
if not P.seen then ae=ae+1 end
table.insert(rows,panel.with_help(panel.with_right(panel.label_row(G.clash_line(P),255,P.seen and 200 or 140,P.seen and 120 or 90),table.concat(P.tags," ")),"both declare the tag on the right - turn one of them off, or expect them to fight"))if not P.seen then
table.insert(rows,panel.with_help(panel.label_row("   the game's own check calls these two compatible"),"it compares the first tag of each list and no others"))end
end
if ae>0 then
table.insert(rows,panel.with_help(panel.label_row("The game compares two tag lists by the first tag of each only."),"which is why the clash above went unreported by the game"))table.insert(rows,panel.with_help(panel.label_row("A shared tag that is not first in either list is invisible to it."),"reorder a mod's tags and the game sees the clash too"))end
local aa=G.notices(list)if#aa>0 then
table.insert(rows,panel.header_row("Worth knowing"))for _,T in ipairs(aa)do
local ao=T.tone=="warn"and panel.label_row(T.text,255,200,120)or panel.label_row(T.text)table.insert(rows,panel.with_help(ao,T.tone=="warn"and"worth a look before the next player joins"or"a fact about this lobby's mods, not a fault"))end
end
if OF.util.asks(OF.mappacks,"pack_rows")then
for _,r in ipairs(OF.mappacks.pack_rows(panel))do table.insert(rows,r)end
end
table.insert(rows,panel.header_row("What is loaded"))if not host then
table.insert(rows,panel.with_help(panel.label_row("Categories are not sent to a joining player, so these are the tags instead."),"the right-hand column means one thing here and another on the host"))end
for _,entry in ipairs(list)do
local what=entry.category
if what==nil and#entry.tags>0 then what=table.concat(entry.tags," ")end
table.insert(rows,panel.with_help(panel.with_right(panel.label_row(entry.name..(entry.ours and"   (this mod)"or""),255,255,255),what or""),"what the game files this mod under, and what it declares"))
local detail={}if entry.files~=nil then table.insert(detail,entry.files.." file(s)")end
local size=J(entry.bytes)if size~=nil then table.insert(detail,size)end
if entry.wip then table.insert(detail,"(wip)")end
if entry.off then table.insert(detail,"switched off")end
if#detail>0 then
table.insert(rows,panel.with_help(panel.label_row("   "..table.concat(detail,", ")),"what a joining player has to download for it"))end
end
for _,r in ipairs(rows)do
if r.action==nil and r.heading~=true
and r.help~=nil and r.help~=""then
r.walk,r.info=true,true
end
end
table.insert(rows,panel.back_row("control"))return rows
end
