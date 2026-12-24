OF=OF or{}
OF.forgetint=OF.forgetint or{}
local G=OF.forgetint
G.KEYS={"ofForgeTint","ofForgeTint2"}G.STORE="ftColours"G.WIDE=240
local function opt(name,fallback,...)return OF.util.optional(name,fallback,...)end
function G.colours()if G.held~=nil then return G.held end
G.held={}
local text=OF.util.stored(G.STORE,"")if type(text)=="string"then
for key,aq in string.gmatch(text,"([^;=]+)=(%x%x%x%x%x%x)")do
local now=OF.util.asks(OF.spawner,"thing_now")and OF.spawner.thing_now(key)or nil
G.held[now or key]=tonumber(aq,16)end
end
return G.held
end
function G.save()
local parts={}for key,av in pairs(G.colours())do parts[#parts+1]=string.format("%s=%06X",key,av)end
table.sort(parts)while#table.concat(parts,";")>1000 do table.remove(parts,1)end
OF.util.store(G.STORE,table.concat(parts,";"))end
function G.colour_of(key)if key==nil then return nil end
return G.colours()[key]end
G.new_tint=G.colour_of
function G.set_colour(key,aw)if key==nil then return end
G.colours()[key]=aw
G.save()end
function G.open_wheel(key,name)
local cw=OF.cwheel
if key==nil or cw==nil or type(cw.open_screen)~="function"then return false end
if not G.can_tint(key)then return false,"This one has no colours to change."end
local ad=G.colour_of(key)
local start=ad~=nil and{(ad>>16)&0xFF,(ad>>8)&0xFF,ad&0xFF}or{230,60,50}return cw.open_screen({kind="wheel",rgb=start,title=OF.lang.fill("COLOUR: @",string.upper(OF.lang.t(name or key))),keep=function(r,g,b)G.set_colour(key,(r<<16)|(g<<8)|b)
OF.notify.show("@ goes down in this colour now","good",3,OF.lang.t(name or key))end,reset=function()G.set_colour(key,nil)
OF.notify.show("@ goes down in its own colours again","info",3,OF.lang.t(name or key))end,})end
function G.can_tint(key)
local entry=OF.util.asks(OF.spawner,"find")and OF.spawner.find(key)or nil
return entry~=nil and type(entry.model)=="number"and entry.model>0 and entry.model~=E_MODEL_NONE
end
local function R(o,key)if key~=nil and OF.util.asks(OF.forge,"is_block_key")and OF.forge.is_block_key(key)then return true end
local S=OF.spawner
return o~=nil and S~=nil and S.BLOCK~=nil and opt("obj_has_behavior_id",0,o,S.BLOCK)~=0
end
function G.painter(o,key,aj)if o==nil or aj==nil or OF.retint==nil then return nil end
local model=opt("obj_get_model_id_extended",nil,o)if model==nil or model==E_MODEL_NONE then return nil end
return OF.retint.forge_painter(o,model,aj,R(o,key))end
function G.paint_previews()
local F=OF.forge
if F==nil or F.previewOf==nil or next(F.previewOf)==nil then return end
if next(G.colours())==nil and not G.previewsPainted then return end
G.previewsPainted=false
for o,ag in pairs(F.previewOf)do
local ak=ag~=nil and G.colour_of(ag.key)or nil
if ak~=nil and o.activeFlags~=0 then
local p=G.painter(o,ag.key,ak)if p~=nil then
OF.retint.paint(o,p,false)G.previewsPainted=true
end
elseif OF.retint~=nil and OF.retint.painted[o._pointer or o]~=nil then
OF.retint.paint(o,nil)end
end
end
function G.ghost_list(o,dl)
local aB=OF.forge~=nil and OF.forge.ghost or nil
if aB==nil or aB.key==nil then return nil end
local al=G.colour_of(aB.key)if al==nil then return nil end
local p=G.painter(o,aB.key,al)return p~=nil and OF.retint.list_for(p,dl)or nil
end
local function am(n)
local digits="0123456789abcdefghijklmnopqrstuvwxyz"
local out=""n=tonumber(n)or 0
if n~=n or n<0 or n==math.huge then n=0 end
n=math.floor(n)
local guard=0
repeat
local d=n%36
out=string.sub(digits,d+1,d+1)..out
n=n//36
guard=guard+1
until n==0 or guard>=13
return out
end
G.b36=am
function G.pack(things)
local P,order={},{}for _,t in ipairs(things)do
local c=P[t.rgb]if c==nil then
c={}P[t.rgb]=c
order[#order+1]=t.rgb
end
c[#c+1]=am(t.id)end
table.sort(order)
local O,k,left={""},1,0
for _,ao in ipairs(order)do
local ah=string.format("%06X:",ao)
local open=false
for _,id in ipairs(P[ao])do
local text=O[k]
local piece=open and("."..id)or((text~=""and";"or"")..ah..id)if#text+#piece>G.WIDE then
if k<#G.KEYS then
k=k+1
O[k]=ah..id
open=true
else
left=left+1
end
else
O[k]=text..piece
open=true
end
end
end
for i=#O+1,#G.KEYS do O[i]=""end
return O,left
end
function G.unpack(text,into)into=into or{}if type(text)~="string"then return into end
for ax,ay in string.gmatch(text,"(%x%x%x%x%x%x):([%w%.]+)")do
local az=tonumber(ax,16)for id in string.gmatch(ay,"[%w]+")do
local n=tonumber(id,36)if n~=nil and n>0 then into[n]=az end
end
end
return into
end
local function N()
local aC=OF.groups
if aC~=nil and type(aC.free_here)=="function"and not aC.free_here()then return true end
local F=OF.forge
return F~=nil and type(F.room_is_held)=="function"and F.room_is_held()==true
end
G.room_is_held=N
function G.publish()
local F=OF.forge
if F==nil or F.placed==nil or N()then return 0 end
local things={}
local U=false
for _,entry in ipairs(F.placed)do
local o=entry.object
if type(entry.tint)=="number"and o~=nil and o.activeFlags~=0 then
if(tonumber(o.oSyncID)or 0)~=0 then
things[#things+1]={id=math.floor(o.oSyncID),rgb=entry.tint}else
U=true
end
end
end
G.walkedCount,G.walkPending=#F.placed,U
local ae,left=G.pack(things)
local ai=table.concat(ae,"|")if ai==G.lastText then return left end
G.lastText=ai
for i,key in ipairs(G.KEYS)do OF.util.publish_row(0,key,ae[i]or"")end
if left>0 and(G.warnedLeft or 0)<left then
OF.notify.show("Colours of @ things did not fit - they show their own","warn",5,tostring(left))end
G.warnedLeft=left
return left
end
local X={}
local split={}G.shown={}
function G.apply()
local F=OF.forge
if OF.retint==nil then return false end
local aa=F~=nil and F.placed or nil
if aa~=nil and(#aa~=G.walkedCount or G.walkPending)then G.publish()end
local want={}for i=0,(MAX_PLAYERS or 16)-1 do
local row=gPlayerSyncTable[i]if row~=nil and(F==nil or type(F.seat_rows_here)~="function"or F.seat_rows_here(i))then
local J=""for _,key in ipairs(G.KEYS)do
local v=row[key]if type(v)=="string"and v~=""then J=J..";"..v end
end
if J~=""then
local T=split[i]if T==nil or T.text~=J then
T={text=J,map=G.unpack(J)}split[i]=T
end
for id,aA in pairs(T.map)do want[id]=aA end
else
split[i]=nil
end
else
split[i]=nil
end
end
local index=nil
local L=OF.forgelook
for id,ap in pairs(want)do
local o=X[id]if o==nil or o.activeFlags==0 or(tonumber(o.oSyncID)or 0)~=id then
if index==nil and F~=nil and type(F.level_by_sync_id)=="function"then index=F.level_by_sync_id()end
o=index~=nil and index[id]or nil
X[id]=o
end
if o~=nil then
local key=G.key_of(o)
local p=G.painter(o,key,ap)
OF.retint.paint(o,p,true)
local ab=L~=nil and L.recs~=nil and L.recs[id]or nil
if ab~=nil and ab.o~=nil and ab.o.activeFlags~=0 then
OF.retint.paint(ab.o,G.painter(ab.o,nil,ap),true)end
G.shown[id]=o
end
end
for id,o in pairs(G.shown)do
if want[id]==nil then
if o.activeFlags~=0 then OF.retint.paint(o,nil)end
G.shown[id]=nil
end
end
return true
end
function G.key_of(o)
local F=OF.forge
for _,e in ipairs(F~=nil and F.placed or{})do
if e.object==o then return e.key end
end
return nil
end
function G.mark()G.due=true end
hook_event(HOOK_UPDATE,function()if G.due then
G.due=false
G.publish()end
G.paint_previews()end,{group="FREE"})hook_event(HOOK_ON_LEVEL_INIT,function()X,split,G.shown={},{},{}G.lastText,G.walkedCount=nil,nil
end,{group="FREE"})
