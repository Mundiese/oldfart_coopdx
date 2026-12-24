OF=OF or{}
OF.quickslots=OF.quickslots or{}
local G=OF.quickslots
G.STORE_KEY="quick_slots"G.DIRS={"up","right","down","left"}G.PAD={up=U_JPAD,right=R_JPAD,down=D_JPAD,left=L_JPAD}G.ARROW={up=U_CBUTTONS,right=R_CBUTTONS,down=D_CBUTTONS,left=L_CBUTTONS}G.HOLD=L_TRIG
G.ASSIGN=X_BUTTON or 0x0040
G.CLOUD="cloud"G.NAME_FRAMES=60
G.slots=G.slots or{}G.claimed=G.claimed or{}G.changedAt=G.changedAt or-1000
G.changedDir=G.changedDir or nil
local function T(key)if OF.store.load==nil then return nil end
return OF.store.load(key)end
function G.decode(text)
local out,i={},0
for part in string.gmatch(tostring(text or""),"[^,]+")do
i=i+1
local dir=G.DIRS[i]if dir==nil then break end
if part~="-"and string.match(part,"^[%w_]+$")~=nil then out[dir]=part end
end
return out
end
function G.encode(aO)
local parts={}for i,dir in ipairs(G.DIRS)do parts[i]=aO[dir]or"-"end
return table.concat(parts,",")end
G.slots=G.decode(T(G.STORE_KEY))G.AUTO_KEY="quick_slots_auto"
function G.decode_auto(text)
local out,i={},0
for part in string.gmatch(tostring(text or""),"[^,]+")do
i=i+1
local dir=G.DIRS[i]if dir==nil then break end
local n=tonumber(part)if n~=nil and n>0 then out[dir]=math.floor(n)end
end
return out
end
function G.encode_auto(auto)
local parts={}for i,dir in ipairs(G.DIRS)do
parts[i]=(auto[dir]~=nil and G.slots[dir]~=nil)and tostring(auto[dir])or"-"end
return table.concat(parts,",")end
G.auto=G.decode_auto(T(G.AUTO_KEY))for _,dir in ipairs(G.DIRS)do
if G.slots[dir]==nil then G.auto[dir]=nil end
end
G.autoSeq=0
for _,n in pairs(G.auto)do if n>G.autoSeq then G.autoSeq=n end end
local function save()if OF.util==nil then return end
if next(G.slots)==nil then
if type(OF.util.clear)=="function"then
OF.util.clear(G.STORE_KEY)
OF.util.clear(G.AUTO_KEY)end
elseif type(OF.util.store)=="function"then
OF.util.store(G.STORE_KEY,G.encode(G.slots))if next(G.auto)==nil then
if type(OF.util.clear)=="function"then OF.util.clear(G.AUTO_KEY)end
else
OF.util.store(G.AUTO_KEY,G.encode_auto(G.auto))end
end
end
local function P(text,kind)if G.quiet then return end
if OF.notify~=nil and type(OF.notify.show)=="function"then
OF.notify.show(text,kind or"info",2)end
end
local aF={TICK="toggle_on",PICK="toggle_on",BACK="toggle_off",DENIED="error",EMPTY="move"}
local function sound(kind)if OF.sounds==nil then return end
local which=OF.sounds[kind]or OF.sounds.TICK
if type(OF.sounds.ui)=="function"then OF.sounds.ui(aF[kind]or"select",which)elseif type(OF.sounds.play)=="function"then OF.sounds.play(which)end
end
G.SLOTTED={cap=true,flower=true,body=true}
function G.can_hold(key)if key==nil then return false end
if key==G.CLOUD then
return OF.modifiers~=nil and OF.modifiers.BY_KEY~=nil
and OF.modifiers.BY_KEY[G.CLOUD]~=nil
end
local p=OF.powerups
if p==nil or type(p.find)~="function"then return false end
local entry=p.find(key)if entry==nil or not p.is_toggle(entry)then return false end
local aD=p.slot_of(key)if aD==nil then return false end
return G.SLOTTED[aD]==true or aD==p.SLOT_BODY
end
function G.need_of(key)if key==G.CLOUD then return"modifier_self"end
return"powerup_self"end
function G.may(key)
local need=G.need_of(key)if OF.panel~=nil and type(OF.panel.may)=="function"then return OF.panel.may(need)end
if OF.perms~=nil and type(OF.perms.can)=="function"then return OF.perms.can(need)end
return false
end
function G.locked(key)if key==nil or OF.perms==nil or type(OF.perms.lock_says)~="function"then
return nil
end
if key==G.CLOUD then
local own=OF.perms.lock_says("o."..tostring(key))if own~=nil then return own end
else
local own=OF.perms.lock_says("p."..tostring(key))if own~=nil then return own end
end
return OF.perms.lock_says("f."..G.need_of(key))end
function G.name_of(key)if key==nil then return""end
if key==G.CLOUD then
local e=OF.modifiers~=nil and OF.modifiers.BY_KEY~=nil and OF.modifiers.BY_KEY[key]or nil
return OF.lang.t(e~=nil and e.name or"Cloud")end
local e=OF.powerups~=nil and type(OF.powerups.find)=="function"and OF.powerups.find(key)or nil
return OF.lang.t(e~=nil and e.name or key)end
function G.short_of(key)
local name=OF.util~=nil and type(OF.util.plain)=="function"and OF.util.plain(G.name_of(key))or G.name_of(key)
local N={}for w in string.gmatch(name,"%a+")do N[#N+1]=w end
if#N>=2 then
return string.upper(string.sub(N[1],1,1))..string.upper(string.sub(N[2],1,1))end
if#N==1 then
return string.upper(string.sub(N[1],1,1))..string.lower(string.sub(N[1],2,2))end
return"?"end
function G.dir_of(key)for _,dir in ipairs(G.DIRS)do
if G.slots[dir]==key then return dir end
end
return nil
end
function G.chord_words(dir)
local pad=OF.lang.fill("L + D-pad @",dir)
local keys="L + C-"..string.upper(string.sub(dir,1,1))..string.sub(dir,2)if OF.input~=nil and type(OF.input.device_says)=="function"then
return OF.input.device_says(pad,keys)end
return pad
end
G.SHARE_PAD="@ and @ share a button - both kept on the quick slots, hold L + D-pad to switch"G.SHARE_KEYS="@ and @ share a button - both kept on the quick slots, hold L + the D-pad keys to switch"
function G.switch_words()
local dev=OF.input~=nil and type(OF.input.device)=="function"and OF.input.device()or"pad"if dev=="mouse"then return G.SHARE_KEYS end
return G.SHARE_PAD
end
G.HOW="X puts a row on a quick slot; hold L and press its direction to use it."
function G.assign(key,dir)if not G.can_hold(key)then
return nil,OF.lang.t("Only caps, hand items, shapes and the cloud go on a quick slot.")end
if not G.may(key)then
return nil,OF.lang.t("You may not give yourself powerups here.")end
if G.PAD[dir]==nil then return nil,OF.lang.t("That is not a direction.")end
if G.slots[dir]==key then
G.slots[dir]=nil
G.auto[dir]=nil
save()P(OF.lang.fill("@ is off the quick slots.",G.name_of(key)))return"off"end
local was=G.dir_of(key)
local al=G.slots[dir]if was~=nil then
G.slots[was]=al
G.auto[was]=al~=nil and G.auto[dir]or nil
end
G.slots[dir]=key
G.auto[dir]=nil
save()P(OF.lang.fill("@ on quick slot: @",G.name_of(key),G.chord_words(dir)))return"set"end
function G.cycle(key)
local at=G.dir_of(key)if at==nil then
for _,dir in ipairs(G.DIRS)do
if G.slots[dir]==nil then return G.assign(key,dir)end
end
return G.assign(key,G.DIRS[1])end
for i,dir in ipairs(G.DIRS)do
if dir==at then
local ay=G.DIRS[i+1]if ay==nil then return G.assign(key,at)end
return G.assign(key,ay)end
end
return nil
end
G.USE_BODY={cape=true,bellsuit=true,rockroll=true}
function G.buttons_of(key)
local out={}if key==nil then return out end
if key==G.CLOUD then
out.airb=true
return out
end
local p=OF.powerups
if p==nil or type(p.slot_of)~="function"then return out end
local aR=p.slot_of(key)if aR==p.SLOT_FLOWER or G.USE_BODY[key]then out.use=true end
local mods=OF.modifiers
local aS=mods~=nil and type(mods.cloud_takes_b)=="function"and mods.cloud_takes_b(key)
local aG=not(type(p.use_is_b)=="function")or p.use_is_b()if aS and aG then out.airb=true end
return out
end
function G.competes(a,b)if a==nil or b==nil or a==b then return false end
if not G.can_hold(a)or not G.can_hold(b)then return false end
local p=OF.powerups
if a~=G.CLOUD and b~=G.CLOUD and p~=nil and type(p.share_slot)=="function"and p.share_slot(a,b)then
return true
end
local ba,bb=G.buttons_of(a),G.buttons_of(b)for word in pairs(ba)do
if bb[word]then return true end
end
return false
end
function G.worn(key)if key==nil then return false end
if key==G.CLOUD then
local mods=OF.modifiers
return mods~=nil and type(mods.in_force)=="function"and(mods.in_force(G.CLOUD,true)or 0)>0
end
local p=OF.powerups
return p~=nil and type(p.in_force)=="function"and(p.in_force(key,true)or 0)>0
end
function G.lobby_has(key)if key==G.CLOUD then
local mods=OF.modifiers
return mods~=nil and type(mods.room_level)=="function"and(mods.room_level(G.CLOUD)or 0)>0
end
local p=OF.powerups
return p~=nil and type(p.room_stop)=="function"and p.room_stop(key)~=nil
end
function G.follows_lobby(key)if not G.lobby_has(key)then return false end
if key==G.CLOUD then
local mods=OF.modifiers
return not(mods~=nil and type(mods.mine)=="table"and mods.mine[G.CLOUD]==false)end
local p=OF.powerups
return not(p~=nil and type(p.mine_state)=="function"and p.mine_state(key)==false)end
function G.rivals_of(key)
local out,aH={},{}
local p=OF.powerups
local function ae(other)if aH[other]or other==key then return end
aH[other]=true
if G.competes(key,other)and G.worn(other)then out[#out+1]=other end
end
for other,aP in pairs(p~=nil and p.mine or{})do
if aP==true then ae(other)end
end
if p~=nil and type(p.room)=="function"then
for other in pairs(p.room())do ae(other)end
end
if key~=G.CLOUD then ae(G.CLOUD)end
table.sort(out)return out
end
G.lobbyOff=G.lobbyOff or{}
local function ao(key)if not G.worn(key)then return end
if G.lobby_has(key)then G.lobbyOff[key]=true end
if key==G.CLOUD then
OF.modifiers.set_mine(G.CLOUD,false)return
end
OF.powerups.set_mine(key,false)end
function G.on_tick(key)if G.busy or not G.can_hold(key)then return true end
G.busy=true
local ok,done,why=pcall(function()
local U=G.rivals_of(key)G.lobbyOff[key]=nil
if not G.switching then
local az=false
for _,dir in ipairs(G.DIRS)do
if G.competes(key,G.slots[dir])then az=true end
end
if#U==0 and not az then return true end
local need={}for _,r in ipairs(U)do
if G.dir_of(r)==nil then need[#need+1]=r end
end
if G.dir_of(key)==nil then need[#need+1]=key end
local aA={[key]=true}for _,r in ipairs(need)do aA[r]=true end
local free=0
for _,dir in ipairs(G.DIRS)do
if G.slots[dir]==nil then free=free+1 end
end
local J={}for _,dir in ipairs(G.DIRS)do
if G.slots[dir]~=nil and G.auto[dir]~=nil and not aA[G.slots[dir]]then
J[#J+1]=dir
end
end
table.sort(J,function(a,b)return G.auto[a]<G.auto[b]end)if free+#J<#need then
return false,OF.lang.t("The quick slots are full - take one off by hand first.")end
local i=1
while free<#need do
local dir=J[i]i=i+1
local aI=G.slots[dir]G.slots[dir],G.auto[dir]=nil,nil
free=free+1
ao(aI)P(OF.lang.fill("@ removed from the quick slots.",G.name_of(aI)),"warn")end
for _,r in ipairs(need)do
for _,dir in ipairs(G.DIRS)do
if G.slots[dir]==nil then
G.autoSeq=G.autoSeq+1
G.slots[dir],G.auto[dir]=r,G.autoSeq
break
end
end
end
save()if#need>0 then
local other=U[1]~=nil and G.name_of(U[1])or nil
if other~=nil then
P(OF.lang.fill(G.switch_words(),G.name_of(key),other))else
local at=G.dir_of(key)P(OF.lang.fill("@ shares a button - switch on the quick slots: @",G.name_of(key),at~=nil and G.chord_words(at)or""))end
G.previewPending=true
end
end
for _,r in ipairs(U)do ao(r)end
local at=G.dir_of(key)if at~=nil then
G.changedAt=OF.hud~=nil and type(OF.hud.now)=="function"and OF.hud.now()or 0
G.changedDir=at
end
if OF.panel~=nil and type(OF.panel.mark_dirty)=="function"then OF.panel.mark_dirty()end
return true
end)G.busy=false
if not ok then
if log_to_console~=nil then log_to_console("quickslots: "..tostring(done),CONSOLE_MESSAGE_ERROR or 2)end
return true
end
if done==false then return false,why end
return true
end
G.roomSeen=G.roomSeen or nil
function G.room_keys()
local out={}
local p,mods=OF.powerups,OF.modifiers
if p~=nil and type(p.room)=="function"then
for key in pairs(p.room())do
if G.can_hold(key)then out[key]=true end
end
end
if mods~=nil and type(mods.room_level)=="function"and G.can_hold(G.CLOUD)and(mods.room_level(G.CLOUD)or 0)>0 then
out[G.CLOUD]=true
end
return out
end
local function O(keys)
local aE={}
local p=OF.powerups
for i,e in ipairs(p~=nil and p.EVERY or{})do aE[e.key]=i end
table.sort(keys,function(a,b)
local ra,rb=aE[a]or 9999,aE[b]or 9999
if ra~=rb then return ra<rb end
return a<b
end)return keys
end
function G.room_step()
local now=G.room_keys()
local was=G.roomSeen or{}
local first=G.roomSeen==nil
G.roomSeen=now
local ak,went={},{}for key in pairs(now)do if not was[key]then ak[#ak+1]=key end end
for key in pairs(was)do if not now[key]then went[#went+1]=key end end
if#ak==0 and#went==0 then return end
O(ak)G.quiet=first or#ak>2
for _,key in ipairs(ak)do
if G.follows_lobby(key)and#G.rivals_of(key)>0 then
local aT,why=G.on_tick(key)if aT==false then
ao(key)P(why,"warn")end
end
end
G.quiet=false
for key in pairs(was)do
if G.lobbyOff[key]and not now[key]then G.lobbyOff[key]=nil end
end
if#went>0 then
local back={}for key in pairs(G.lobbyOff)do back[#back+1]=key end
O(back)for _,key in ipairs(back)do
if#G.rivals_of(key)==0 then
G.lobbyOff[key]=nil
if key==G.CLOUD then OF.modifiers.set_mine(G.CLOUD,nil)else OF.powerups.set_mine(key,nil)end
end
end
end
end
local ag,ah,ap=false,false,nil
function G.panel_input(m,row,R,input)if input==nil or G.ASSIGN==nil then return false end
local sc=OF.shortcuts
if sc~=nil and sc.placing~=nil and type(sc.wheel_place_input)=="function"then
return sc.wheel_place_input(m,R,input)end
if R(G.ASSIGN)then
ag,ah=true,false
ap=row~=nil and row.quickKey or nil
if ap==nil then
ag=false
if sc~=nil and type(sc.wheel_place_start)=="function"then
sc.wheel_place_start(OF.panel~=nil and OF.panel.page or nil,row)return true
end
P(OF.lang.t("Only caps, hand items, shapes and the cloud go on a quick slot."),"warn")sound("DENIED")return true
end
end
if not ag then return false end
if input.held(G.ASSIGN)then
for _,dir in ipairs(G.DIRS)do
if R(G.PAD[dir])then
ah=true
local done,why=G.assign(ap,dir)if done==nil then P(why,"warn")sound("DENIED")else sound("TICK")end
end
end
return true
end
ag=false
if not ah then
local done,why=G.cycle(ap)if done==nil then P(why,"warn")sound("DENIED")else sound("TICK")end
end
if OF.panel~=nil and type(OF.panel.mark_dirty)=="function"then OF.panel.mark_dirty()end
return true
end
function G.row_help(key,help)
local dir=G.dir_of(key)if dir==nil then return help end
local aJ=OF.lang.fill("on quick slot @",G.chord_words(dir))if help==nil or help==""then return aJ end
return help.." - "..aJ
end
function G.live()if next(G.slots)==nil then return false end
if OF.forge~=nil and OF.forge.open==true then return false end
if OF.panel~=nil and OF.panel.open==true then return false end
if OF.util~=nil and type(OF.util.menu_has_screen)=="function"and OF.util.menu_has_screen()then return false end
if not OF.groups.free_here()then return false end
if OF.speedrun~=nil and type(OF.speedrun.is_running)=="function"and OF.speedrun.is_running()then return false end
if OF.util~=nil and type(OF.util.can_play)=="function"and not OF.util.can_play(0)then
return false
end
if OF.input~=nil and type(OF.input.dpad_held)=="function"and OF.input.dpad_held()then
return false
end
return true
end
function G.equipped(key)if key==nil then return false end
if key==G.CLOUD then
local mods=OF.modifiers
if mods==nil or type(mods.in_force)~="function"then return false end
return(mods.in_force(G.CLOUD)or 0)>0
end
local p=OF.powerups
if p==nil or type(p.in_force)~="function"then return false end
return(p.in_force(key)or 0)>0
end
local function ab(key)
local mods=OF.modifiers
if mods~=nil and type(mods.cloud_takes_b)=="function"then return mods.cloud_takes_b(key)end
if mods~=nil and mods.CLOUD_SHARES_B~=nil and mods.CLOUD_SHARES_B[key]then return false end
local p=OF.powerups
return p~=nil and p.slot_of(key)==p.SLOT_FLOWER
end
local function ad(key,on)
local ok,why=OF.powerups.set_mine(key,on)if not ok then return false,why end
return true
end
local function am(key)
local p,mods=OF.powerups,OF.modifiers
if key==G.CLOUD then
local ai={}for other,aQ in pairs(p~=nil and p.mine or{})do
if aQ==true then ai[#ai+1]=other end
end
table.sort(ai)for _,other in ipairs(ai)do
if ab(other)and(p.in_force(other)or 0)>0 then
ad(other,false)return G.name_of(other)end
end
return nil
end
if ab(key)and mods~=nil and type(mods.in_force)=="function"and(mods.in_force(G.CLOUD)or 0)>0 and mods.BY_KEY[G.CLOUD]~=nil
and mods.can_be_mine(G.CLOUD)then
mods.set_mine(G.CLOUD,false)return G.name_of(G.CLOUD)end
return nil
end
function G.use(dir)
local key=G.slots[dir]if key==nil then return nil,nil end
local aq=G.locked(key)if aq~=nil and not G.equipped(key)then return nil,aq end
local lobby=G.lobby_has(key)if not G.may(key)and aq==nil and not lobby then
return nil,OF.lang.t("You may not give yourself powerups here.")end
local on=G.equipped(key)
local ok,why
local X=nil
if not on then
local away=G.rivals_of(key)X=am(key)if X==nil and away[1]~=nil then X=G.name_of(away[1])end
end
G.switching=true
if not on and lobby then
G.on_tick(key)G.switching=true
if key==G.CLOUD then ok,why=OF.modifiers.set_mine(G.CLOUD,nil)else ok,why=OF.powerups.set_mine(key,nil)end
elseif key==G.CLOUD then
ok,why=OF.modifiers.set_mine(G.CLOUD,not on)else
ok,why=ad(key,not on)end
G.switching=false
if not ok then return nil,why end
G.changedAt=OF.hud~=nil and type(OF.hud.now)=="function"and OF.hud.now()or 0
G.changedDir=dir
if G.anim~=nil then
G.anim.pressAt[dir]=G.changedAt
G.anim.pressOn[dir]=not on
end
G.putAway=X
if OF.util.asks(OF.actionlog,"door")then
OF.actionlog.door(OF.lang.fill(on and"Quick slots: put away @"or"Quick slots: put on @",
OF.util.plain(tostring(G.name_of(key)or key))),OF.actionlog.KIND_MINE)end
return on and"off"or"on"end
function G.claims(button)if button==nil then return false end
if G.claimed[button]then return true end
if not G.live()then return false end
local input=OF.input
if input==nil or not input.held(G.HOLD)then return false end
local m=gMarioStates~=nil and gMarioStates[0]or nil
local aK=m~=nil and type(input.arrows_are_keys)=="function"and input.arrows_are_keys(m)for _,dir in ipairs(G.DIRS)do
if G.PAD[dir]==button then return true end
if aK and G.ARROW[dir]==button then return true end
end
return false
end
G.CHORD_FRAMES=4
G.prePress=G.prePress or{}G.frame=G.frame or 0
local function aC(dir)if G.slots[dir]==nil then
sound("EMPTY")return
end
local done,why=G.use(dir)if done==nil then
if why~=nil then P(why,"warn")end
sound("DENIED")else
sound(done=="on"and"PICK"or"BACK")end
end
function G.before_update(m)if m==nil or m.playerIndex~=0 or m.controller==nil then return end
local input=OF.input
if input==nil then return end
input.poll(m)G.room_step()G.frame=G.frame+1
for button in pairs(G.claimed)do
if not input.held(button)then G.claimed[button]=nil end
end
local aj=type(input.arrows_are_keys)=="function"and input.arrows_are_keys(m)
local holding=input.held(G.HOLD)if not holding then
for _,dir in ipairs(G.DIRS)do
if input.pressed(G.PAD[dir])or(aj and input.pressed(G.ARROW[dir]))then
G.prePress[dir]=G.frame
end
end
return
end
if not G.live()then return end
local first=input.pressed(G.HOLD)for _,dir in ipairs(G.DIRS)do
local pad,aa=G.PAD[dir],G.ARROW[dir]
local av=nil
if input.pressed(pad)then av=pad
elseif aj and input.pressed(aa)then av=aa
elseif first and G.prePress[dir]~=nil and G.frame-G.prePress[dir]<=G.CHORD_FRAMES then
if input.held(pad)then av=pad elseif aj and input.held(aa)then av=aa end
end
if av~=nil and not G.claimed[av]then
G.claimed[av]=true
G.prePress[dir]=nil
aC(dir)end
if input.held(pad)then G.claimed[pad]=true end
if aj and input.held(aa)then G.claimed[aa]=true end
end
for button in pairs(G.claimed)do input.take(m,button)end
end
G.TONE={wing={236,240,255},glide={236,240,255},soar={200,225,255},metal={170,178,196},vanish={120,150,255},allcaps={255,204,64},fire={255,120,40},ice={120,210,255},gale={150,235,170},spark={255,230,70},dream={200,140,255},hammer={200,150,100},rock={170,150,130},grenade={120,170,90},shovegrenade={120,200,200},waterpack={90,170,255},drill={210,210,220},balloon={255,120,170},bee={255,210,60},propeller={150,220,255},mega={255,90,80},cloud={245,248,255},owlwhistle={200,150,95},bulletride={120,126,140},flamebreath={255,140,50},bunnyears={255,200,220},hammerswing={190,160,120},rewindwatch={120,220,255},grapplevine={96,186,70},rockroll={160,150,140},bellsuit={246,196,72},heavymetal={176,184,196},cape={252,204,52},polevault={60,120,220},ropespool={176,132,80},tornado={200,226,246},glider={70,190,200},spikeegg={220,50,40},eggtoss={60,180,170},ribbonbeam={255,110,180},whirlwell={170,120,255},molotov={255,150,60},stickybomb={230,80,70},remotecharge={200,170,90},fanmine={150,170,120},smokeshell={190,196,204},}G.SLOT_TONE={cap={255,90,80},flower={255,170,70},body={255,140,200}}
function G.tone_of(key)if G.TONE[key]~=nil then return G.TONE[key]end
local p=OF.powerups
local aU=p~=nil and p.slot_of~=nil and p.slot_of(key)or nil
return G.SLOT_TONE[aU]or{200,204,214}end
G.TILE=19
G.ART="of_pui_"
local function aV(name,x,y,w,h,r,g,b,a)
local aL=OF.hud
if aL==nil or type(aL.own_art)~="function"or djui_hud_render_texture==nil then return nil end
local aB=aL.own_art(G.ART..name,w)if aB==nil then return nil end
local restore=djui_hud_get_filter~=nil and djui_hud_get_filter()or nil
if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
djui_hud_set_color(math.floor(r),math.floor(g),math.floor(b),math.max(0,math.min(255,math.floor(a))))djui_hud_render_texture(aB,x,y,w/(aB.width or 64),h/(aB.height or 64))if djui_hud_set_filter~=nil and restore~=nil then djui_hud_set_filter(restore)end
return true
end
G.art=aV
function G.has_icon(key)
local aM=OF.hud
return key~=nil and aM~=nil and type(aM.own_art)=="function"and aM.own_art(G.ART..key,64)~=nil
end
local aW={up={0,-1},right={1,0},down={0,1},left={-1,0}}
function G.shown()if next(G.slots)==nil then return false end
if OF.util~=nil and type(OF.util.menu_has_screen)=="function"and OF.util.menu_has_screen()then
return false
end
if OF.panel~=nil and OF.panel.open==true then return false end
if OF.util~=nil and type(OF.util.game_hud_hidden)=="function"and OF.util.game_hud_hidden()then
return false
end
return G.live()end
G.anim=G.anim or{shown=0,hold=0,last=nil,seen={},swapAt={},pressAt={},pressOn={}}
local function aw(v,target,step)if v<target then return math.min(target,v+step)end
return math.max(target,v-step)end
G.PREVIEW_FRAMES=90
function G.hud()
local ax=OF.hud
if ax==nil or type(ax.screen)~="function"then return end
local A=G.anim
local now=ax.now()
local dt=A.last~=nil and math.max(0,math.min(3,now-A.last))or 1
A.last=now
local aN=ax.MOTION.fast or 6
local want=G.shown()and 1 or 0
A.shown=aw(A.shown,want,dt/aN)if A.shown<=0 then
for _,dir in ipairs(G.DIRS)do A.seen[dir]=G.slots[dir]end
return
end
local holding=OF.util.asks(OF.input,"held")and OF.input.held(G.HOLD)and want==1
if want==1 and G.previewPending then
G.previewPending=false
G.previewUntil=now+G.PREVIEW_FRAMES
end
if want==1 and G.previewUntil~=nil and now<G.previewUntil then holding=true end
A.hold=aw(A.hold,holding and 1 or 0,dt/aN)
local w,h=ax.screen()for _,dir in ipairs(G.DIRS)do
local key=G.slots[dir]if A.seen[dir]~=key then
A.seen[dir]=key
A.swapAt[dir]=now
end
end
OF.edgegrid.quick_slots(G,A,now,ax.ease.out_cubic(A.shown),ax.ease.out_cubic(A.hold))return
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,G.before_update,{seat=OF.LOCAL_MARIO,pad=true})hook_event(HOOK_ON_HUD_RENDER,function()G.hud()if OF.records~=nil and type(OF.records.draw_board)=="function"then
if type(OF.hud_reset_params)=="function"then OF.hud_reset_params()end
OF.records.draw_board()end
end,{group="FREE"})
function G.forget()G.slots,G.claimed,G.auto,G.autoSeq={},{},{},0
G.busy,G.switching,G.quiet=false,false,false
G.changedAt,G.changedDir,G.putAway=-1000,nil,nil
G.previewPending,G.previewUntil=false,nil
G.lobbyOff,G.roomSeen={},nil
ag,ah,ap=false,false,nil
return true
end
