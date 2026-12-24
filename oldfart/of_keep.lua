OF=OF or{}
OF.keep=OF.keep or{}
local keep=OF.keep
keep.MINE="kp_"keep.ROOM="kl_"keep.PART=1000
keep.EVERY=60
keep.refused=0
keep.SETTLE=90
keep.MINE_HALVES={}keep.ROOM_HALVES={}keep.restored=keep.restored or{mine=false,room=false}keep.wait=keep.wait or nil
keep.beat=keep.beat or 0
keep.saved=keep.saved or{}
local function asks(from,name)return OF.util.asks(from,name)end
local function sorted(aq)
local keys={}for key in pairs(aq or{})do
if type(key)=="string"then keys[#keys+1]=key end
end
table.sort(keys)return keys
end
local function G(text)return type(text)=="string"and text~=""and string.find(text,"[,=|%s]")==nil
end
function keep.pack(list)
local parts={}for _,pair in ipairs(list)do
if G(pair[1])and type(pair[2])=="number"then
parts[#parts+1]=pair[1].."="..string.format("%.0f",math.floor(pair[2]))end
end
return table.concat(parts,",")end
function keep.unpack(text)
local list={}if type(text)~="string"then return list end
for key,n in string.gmatch(text,"([^,=]+)=(%-?%d+)")do
list[#list+1]={key,tonumber(n)}end
return list
end
local function P(key,index)if index==1 then return key end
return key.."_"..tostring(index)end
function keep.parts(key)
local ae=OF.util.stored(key)if type(ae)~="string"then return 0 end
return math.floor(tonumber(string.match(ae,"^(%d+)|"))or 0)end
function keep.read(key)
local T=OF.util.stored(key)if type(T)~="string"or T==""then return""end
local count,first=string.match(T,"^(%d+)|(.*)$")count=tonumber(count)if count==nil or count<1 then return""end
local out={first}for index=2,count do
local piece=OF.util.stored(P(key,index))if type(piece)~="string"or piece==""then return""end
out[#out+1]=piece
end
return table.concat(out)end
function keep.write(key,text)text=tostring(text or"")
local had=keep.parts(key)
local count=math.ceil(#text/keep.PART)for index=1,count do
local piece=string.sub(text,(index-1)*keep.PART+1,index*keep.PART)if index==1 then piece=tostring(count).."|"..piece end
OF.util.store_soon(P(key,index),piece)end
for index=count+1,math.max(had,1)do
if index>count then OF.util.clear(P(key,index))end
end
return true
end
local function N(name,module,spec)
local half
half={name=name,held={},get=function()
local M=OF[module]if M==nil or type(M[spec.mine])~="table"or not asks(M,spec.state)then return""end
local list,U={},{}for _,key in ipairs(sorted(M[spec.mine]))do
local aa=M[spec.state](key)if aa==true then
list[#list+1]={key,spec.stop(M,key)or 1}U[key]=true
elseif aa==false then
list[#list+1]={key,0}U[key]=true
end
end
for _,key in ipairs(sorted(half.held))do
if U[key]then
half.held[key]=nil
else
list[#list+1]={key,half.held[key]}end
end
return keep.pack(list)end,retry=function()if next(half.held)==nil then return 0 end
local M=OF[module]if M==nil then return 0 end
if spec.need~=nil and asks(OF.perms,"can")and OF.perms.can(spec.need)~=true then return 0 end
local done,ab=0,{}for _,key in ipairs(sorted(half.held))do
if spec.yes(M,key,half.held[key])==true then
done=done+1
else
ab[key]=half.held[key]end
end
half.held=ab
return done
end,put=function(text)
local M=OF[module]if M==nil then return 0 end
local done=0
local may=spec.need==nil or not asks(OF.perms,"can")or OF.perms.can(spec.need)==true
half.held={}for _,pair in ipairs(keep.unpack(text))do
local ok
if pair[2]>0 then
if may then
ok=spec.yes(M,pair[1],pair[2])if ok~=true then half.held[pair[1]]=pair[2]end
else
keep.refused=keep.refused+1
half.held[pair[1]]=pair[2]end
else ok=spec.no(M,pair[1])end
if ok==true then done=done+1 end
end
return done
end,clear=function()half.held={}
local M=OF[module]if M~=nil and spec.clear~=nil then spec.clear(M)end
end,}table.insert(keep.MINE_HALVES,half)end
N("cheats","cheats",{need="cheats_self",mine="active",state="mine_state",stop=function(C,key)
local entry=asks(C,"find")and C.find(key)or nil
local steps=(entry~=nil and asks(C,"step_count"))and C.step_count(entry)or 1
return OF.util.clamp(math.floor((C.dialled or{})[key]or 1),1,math.max(steps,1))end,yes=function(C,key,n)return(C.set_level(key,n))end,no=function(C,key)return(C.set_mine(key,false))end,clear=function(C)if asks(C,"clear_local")then C.clear_local()end
if asks(C,"publish_mine")then C.publish_mine()end
end,})N("powerups","powerups",{need="powerup_self",mine="mine",state="mine_state",stop=function(az,key)return az.mine_stop(key)end,yes=function(aw,key,n)if asks(aw,"set_step")then aw.set_step(key,n)end
return(aw.set_mine(key,true))end,no=function(aA,key)return(aA.set_mine(key,false))end,clear=function(ax)if asks(ax,"forget_mine")then ax.forget_mine()end end,})N("modifiers","modifiers",{need="modifier_self",mine="mine",state="mine_state",stop=function(M,key)return M.mine_level(key)end,yes=function(M,key,n)return(M.set_mine_level(key,n))end,no=function(M,key)return(M.set_mine(key,false))end,clear=function(M)if asks(M,"clear_mine")then M.clear_mine()end end,})N("moves","moves",{need="modifier_self",mine="mine",state="mine_state",stop=function(V,key)return V.mine_step(key)end,yes=function(V,key,n)return(V.set_mine_step(key,n))end,no=function(V,key)return(V.set_mine(key,false))end,clear=function(V)if asks(V,"clear_mine")then V.clear_mine()end end,})table.insert(keep.MINE_HALVES,{name="colours",get=function()return asks(OF.modifiers,"mine_colours_text")and OF.modifiers.mine_colours_text()or""end,put=function(text)return asks(OF.modifiers,"put_mine_colours")and OF.modifiers.put_mine_colours(text)or 0 end,clear=function()if asks(OF.modifiers,"clear_mine_colours")then OF.modifiers.clear_mine_colours()end end,})keep.ALSO_MINE={function()
local ap=OF.rules
if ap==nil then return end
if type(ap.MINE_STORE)=="string"then OF.util.clear(ap.MINE_STORE)end
if type(ap.mineWish)=="table"then ap.mineWish={}end
if asks(ap,"forget_mine")then ap.forget_mine()end
if asks(ap,"apply")then pcall(ap.apply)end
end}
local function lobby(name,get,put,clear)table.insert(keep.ROOM_HALVES,{name=name,get=get,put=put,clear=clear})end
lobby("cheats",
function()return asks(OF.cheats,"room_text")and OF.cheats.room_text()or""end,
function(text)if not(asks(OF.cheats,"write_room_set")and asks(OF.cheats,"room_parse"))then return 0 end
return OF.cheats.write_room_set(OF.cheats.room_parse(text))==true and 1 or 0
end,
function()if asks(OF.cheats,"write_room_set")then OF.cheats.write_room_set({})end
end)lobby("powerups",
function()return asks(OF.powerups,"room_text")and OF.powerups.room_text()or""end,
function(text)if not(asks(OF.powerups,"write_room_set")and asks(OF.powerups,"room_parse"))then return 0 end
return OF.powerups.write_room_set(OF.powerups.room_parse(text))==true and 1 or 0
end,
function()if asks(OF.powerups,"write_room_set")then OF.powerups.write_room_set({})end
end)lobby("modifiers",
function()return asks(OF.modifiers,"text")and OF.modifiers.text()or""end,
function(text)if not asks(OF.modifiers,"publish_text")then return 0 end
return OF.modifiers.publish_text(text)==true and 1 or 0
end,
function()if asks(OF.modifiers,"publish_text")then OF.modifiers.publish_text("")end
end)lobby("colours",
function()return asks(OF.modifiers,"colours_text")and OF.modifiers.colours_text()or""end,
function(text)if not asks(OF.modifiers,"publish_colours")then return 0 end
return OF.modifiers.publish_colours(text)==true and 1 or 0
end,
function()if asks(OF.modifiers,"publish_colours")then OF.modifiers.publish_colours("")end
end)lobby("rules",
function()return asks(OF.rules,"wire_text")and OF.rules.wire_text()or""end,
function(text)if not asks(OF.rules,"publish_text")then return 0 end
local ok=OF.rules.publish_text(text)if asks(OF.rules,"apply")then pcall(OF.rules.apply)end
return ok~=false and 1 or 0
end,
function()if asks(OF.rules,"publish_text")then OF.rules.publish_text("")end
if asks(OF.rules,"apply")then pcall(OF.rules.apply)end
end)lobby("moves",
function()return asks(OF.moves,"text")and OF.moves.text()or""end,
function(text)if not asks(OF.moves,"put_text")then return 0 end
return OF.moves.put_text(text)==true and 1 or 0
end,
function()if asks(OF.moves,"put_text")then OF.moves.put_text("")end
end)lobby("modes",
function()
local av=OF.gamemodes
if av==nil or type(av.optionChoice)~="table"then return""end
local parts={}for _,J in ipairs(sorted(av.optionChoice))do
for _,R in ipairs(sorted(av.optionChoice[J]))do
local value=av.optionChoice[J][R]if G(J)and G(R)and G(value)and string.find(J..R,":",1,true)==nil then
parts[#parts+1]=J..":"..R.."="..value
end
end
end
return table.concat(parts,",")end,
function(text)
local ay=OF.gamemodes
if not asks(ay,"set_option")then return 0 end
local done=0
for ad,ag,value in string.gmatch(text or"","([^,:=]+):([^,:=]+)=([^,]+)")do
if ay.set_option(ad,ag,value)==true then done=done+1 end
end
return done
end,
function()if OF.gamemodes~=nil and type(OF.gamemodes.optionChoice)=="table"then
OF.gamemodes.optionChoice={}end
end)keep.MUSIC_SILENCE="silence"
function keep.music_text()
local M=OF.music
if not asks(M,"lobby_track")then return""end
local seq=M.lobby_track()if seq==nil or seq==0 then return""end
if seq==M.SILENCE then return keep.MUSIC_SILENCE end
for _,entry in ipairs(M.TRACKS or{})do
if entry.seq==seq then return entry.name end
end
return""end
function keep.music_put(text)
local M=OF.music
if not asks(M,"put_lobby")or text==nil or text==""then return 0 end
local seq=nil
if text==keep.MUSIC_SILENCE then seq=M.SILENCE end
for _,entry in ipairs(M.TRACKS or{})do
if seq==nil and entry.name==text then seq=entry.seq end
end
if seq==nil then return 0 end
return M.put_lobby(seq)==true and 1 or 0
end
keep.musicOwed=nil
keep.MUSIC_OWED_BEATS=30
keep.musicOwedLeft=0
lobby("music",
function()
local live=keep.music_text()if keep.musicOwed~=nil then
if live~=""then keep.musicOwed=nil else return keep.musicOwed end
end
return live
end,
function(text)
local n=keep.music_put(text)if n==0 and text~=nil and text~=""and keep.music_text()~=text then
keep.musicOwed,keep.musicOwedLeft=text,keep.MUSIC_OWED_BEATS
end
return n
end,
function()keep.musicOwed=nil
if asks(OF.music,"put_lobby")then OF.music.put_lobby(0)end
end)keep.ROOM_HALVES[#keep.ROOM_HALVES].retry=function()if keep.musicOwed==nil or not OF.util.is_host()then return 0 end
keep.musicOwedLeft=keep.musicOwedLeft-1
if keep.musicOwedLeft<0 then keep.musicOwed=nil return 0 end
if keep.music_put(keep.musicOwed)>0 then
keep.musicOwed=nil
return 1
end
return 0
end
function keep.option_pages()
local list={}for name,module in pairs(OF)do
if type(module)=="table"and name~="gamemodes"and type(rawget(module,"OPTS_KEY"))=="string"and type(rawget(module,"OPTS"))=="table"and rawget(module,"OPTS_STORE")==nil then
list[#list+1]=name
end
end
table.sort(list)return list
end
lobby("pages",
function()
local parts={}for _,name in ipairs(keep.option_pages())do
local text=gGlobalSyncTable[OF[name].OPTS_KEY]if type(text)=="string"and G(text)then
parts[#parts+1]=name.."="..text
end
end
return table.concat(parts,",")end,
function(text)
local done=0
for name,value in string.gmatch(text or"","([^,=]+)=([^,]+)")do
local module=OF[name]if type(module)=="table"and type(rawget(module,"OPTS_KEY"))=="string"and OF.util.publish(module.OPTS_KEY,value)then
done=done+1
end
end
return done
end,
function()for _,name in ipairs(keep.option_pages())do OF.util.publish(OF[name].OPTS_KEY,nil)end
end)
local function O(ah,half)return ah..half.name end
function keep.room_frozen()return asks(OF.fresh,"held_by_host")and OF.fresh.held_by_host()==true
end
function keep.save(which)
local ai=which=="room"and keep.ROOM_HALVES or keep.MINE_HALVES
local aj=which=="room"and keep.ROOM or keep.MINE
local wrote=0
for _,half in ipairs(ai)do
if half.retry~=nil then pcall(half.retry)end
local ok,text=pcall(half.get)if ok and type(text)=="string"then
local key=O(aj,half)if keep.saved[key]==nil then keep.saved[key]=keep.read(key)end
if keep.saved[key]~=text then
keep.write(key,text)keep.saved[key]=text
wrote=wrote+1
end
end
end
return wrote
end
function keep.restore(which)
local ak=which=="room"and keep.ROOM_HALVES or keep.MINE_HALVES
local al=which=="room"and keep.ROOM or keep.MINE
local done=0
for _,half in ipairs(ak)do
local key=O(al,half)
local text=keep.read(key)keep.saved[key]=text
if text~=""then
local ok,n=pcall(half.put,text)if ok and type(n)=="number"then done=done+n end
end
end
keep.restored[which]=true
return done
end
function keep.forget_mine()for _,half in ipairs(keep.MINE_HALVES)do
pcall(half.clear)
local key=O(keep.MINE,half)keep.write(key,"")keep.saved[key]=""end
for _,also in ipairs(keep.ALSO_MINE)do pcall(also)end
return true,"Your saved settings are forgotten - you follow the lobby again."end
function keep.reset_room()if not OF.util.is_host()then return false,"Only the host keeps the lobby's settings."end
for _,half in ipairs(keep.ROOM_HALVES)do
pcall(half.clear)
local key=O(keep.ROOM,half)keep.write(key,"")keep.saved[key]=""end
return true,"The lobby's saved settings are reset."end
function keep.any(which)
local am=which=="room"and keep.ROOM_HALVES or keep.MINE_HALVES
local ao=which=="room"and keep.ROOM or keep.MINE
for _,half in ipairs(am)do
if keep.read(O(ao,half))~=""then return true end
end
return false
end
local function X()return asks(OF.groups,"round_here")and OF.groups.round_here()==true
end
function keep.arm()if keep.restored.mine and(keep.restored.room or not OF.util.is_host())then return false end
if keep.wait==nil then keep.wait=keep.SETTLE end
return true
end
function keep.frame()if keep.wait~=nil then
keep.wait=keep.wait-1
if keep.wait>0 then return end
if OF.util.is_host()and not keep.restored.room then keep.restore("room")end
if X()then keep.wait=keep.EVERY return end
if not keep.restored.mine then keep.restore("mine")end
keep.wait=nil
end
keep.beat=keep.beat+1
if keep.beat<keep.EVERY then return end
keep.beat=0
if keep.restored.mine then keep.save("mine")end
if keep.restored.room and OF.util.is_host()and not keep.room_frozen()then keep.save("room")end
end
hook_event(HOOK_ON_SYNC_VALID,function()keep.arm()end)hook_event(HOOK_UPDATE,function()keep.frame()end)
