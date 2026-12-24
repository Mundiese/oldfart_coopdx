OF=OF or{}
OF.locks=OF.locks or{}
local G=OF.locks
G.WIRE_KEY="ofLocks"G.STORE_PREFIX="lock_"G.WIDEST=240
G.ACTION="lockset"G.ACTION_ALL="lockclear"
local aN="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"G.SECTIONS={{id="m",name="Game modes",help="one mode: nobody can start it, vote it in or queue it"},{id="r",name="Runs",help="one kind of speedrun race: nobody can start it"},{id="f",name="Menu sections",help="a whole permission: every row and command behind it, for every rank"},{id="x",name="Single actions",help="one thing out of a section that stays open"},{id="c",name="Cheats",fold=true,help="one cheat: off for everybody at once, and nobody can switch it on again"},{id="o",name="Modifiers",fold=true,help="one modifier: off for everybody at once, and nobody can switch it on again"},{id="p",name="Powerups",fold=true,help="one powerup: off for everybody at once, never handed out, given or dealt"},{id="z",name="Added later",hidden=true,help="keys added after the wire was laid, each shown with its own kind"},}G.ACTIONS={{key="x.tpall",name="Teleport everybody at once",help="moving two or more players in one press - one player at a time still works"},}G.APPENDED={{key="f.mode_start",shows="f"},{key="f.run_start",shows="f"},{key="f.twists",shows="f"},{key="f.scaler",shows="f"},{key="f.spawner",shows="f"},{key="f.terrain",shows="f"},{key="x.mappick",shows="x",name="Pick a mode's map",help="where a game mode is played: the map, level and arena rows"},{key="x.modeset",shows="x",name="Change a mode's settings",help="every other setup row of a game mode: targets, presets, options, teams"},{key="x.forgelogic",shows="x",name="Forge logic pieces",help="placing the Forge's logic and automation pieces - the rest of the Forge stays open"},{key="x.queue",shows="x",name="The round queue",help="lining rounds up and starting the queue - a round started by hand still starts"},{key="x.tournament",shows="x",name="Tournaments",help="starting or resuming a tournament"},}G.APPENDED_BY={}for at,entry in ipairs(G.APPENDED)do G.APPENDED_BY[entry.key]=at end
G.KEPT={permissions=true}
local N=nil
local T=nil
local ad=nil
local function J(owner,field)if owner==nil or type(owner[field])~="table"then return{}end
return owner[field]end
local function ae()return(((#J(OF.gamemodes,"LIST")*1000+#J(OF.cheats,"LIST"))*1000+#J(OF.modifiers,"LIST"))*1000+#J(OF.speedrun,"STAR_TARGETS"))*1000+#J(OF.powerups,"LIST")end
function G.run_entries()
local out={{key="r.first",name="Race a level - first star wins",help="any level; the first star taken ends it"},{key="r.key",name="Race Bowser - whoever takes the key wins",help="the three Bowser stages - two end on a key, the last on the Grand Star"},{key="r.star",name="Race one named star",help="a course and one of its seven stars"},}for _,aJ in ipairs(J(OF.speedrun,"STAR_TARGETS"))do
out[#out+1]={key="r.s"..tostring(math.floor(aJ.stars or 0)),name=tostring(aJ.name or aJ.stars),help=aJ.blurb}end
return out
end
function G.run_key(mode,aP,target)
local sr=OF.speedrun
if sr==nil then return nil end
if mode==sr.MODE_STARS then
return"r.s"..tostring(math.floor(tonumber(target)or 0))end
if mode==sr.MODE_STAR then return"r.star"end
if type(sr.is_key_stage)=="function"and sr.is_key_stage(aP)then
return"r.key"end
return"r.first"end
local function aU(a,b)return a.key<b.key end
local function ak(id)
local out={}if id=="m"then
for _,mode in ipairs(J(OF.gamemodes,"LIST"))do
if type(mode.key)=="string"then
out[#out+1]={key="m."..mode.key,name=mode.name or mode.key,help=mode.blurb}end
end
elseif id=="r"then
return G.run_entries()elseif id=="f"then
local aB=OF.perms
for U,_ in pairs(J(aB,"DEFAULTS"))do
if not(aB.FIXED or{})[U]and not G.KEPT[U]and G.APPENDED_BY["f."..U]==nil then
out[#out+1]={key="f."..U,name=(aB.LABELS or{})[U]or U,help=(aB.COVERS or{})[U]}end
end
elseif id=="x"then
for _,entry in ipairs(G.ACTIONS)do out[#out+1]=entry end
return out
elseif id=="c"then
for _,entry in ipairs(J(OF.cheats,"LIST"))do
if type(entry.key)=="string"then
out[#out+1]={key="c."..entry.key,name=entry.name or entry.key,help=entry.blurb}end
end
elseif id=="o"then
for _,entry in ipairs(J(OF.modifiers,"LIST"))do
if type(entry.key)=="string"then
out[#out+1]={key="o."..entry.key,name=entry.name or entry.key,help=entry.blurb}end
end
elseif id=="z"then
local aK=OF.perms
for _,entry in ipairs(G.APPENDED)do
local aa=string.match(entry.key,"^f%.(.+)$")if aa~=nil then
if J(aK,"DEFAULTS")[aa]~=nil then
out[#out+1]={key=entry.key,shows=entry.shows,name=(aK.LABELS or{})[aa]or aa,help=(aK.COVERS or{})[aa]}end
else
out[#out+1]={key=entry.key,shows=entry.shows,name=entry.name,help=entry.help}end
end
return out
elseif id=="p"then
local a7=OF.powerups
for _,entry in ipairs(J(a7,"LIST"))do
if type(entry.key)=="string"and(type(a7.on_menu)~="function"or a7.on_menu(entry))then
out[#out+1]={key="p."..entry.key,name=entry.name or entry.key,help=entry.note}end
end
end
table.sort(out,aU)return out
end
function G.catalogue()
local a2=ae()if N~=nil and ad==a2 then return N end
N,T,ad={},{},a2
for _,aH in ipairs(G.SECTIONS)do
for _,entry in ipairs(ak(aH.id))do
if T[entry.key]==nil then
entry.section=entry.shows or aH.id
N[#N+1]=entry
T[entry.key]=#N
end
end
end
return N
end
function G.entry(key)G.catalogue()
local at=T[key]if at==nil then return nil end
return N[at]end
function G.pack(a9)
local list=G.catalogue()
local most=math.min(#list,G.WIDEST*6)
local aC,aV={},0
for start=1,most,6 do
local value,bit=0,1
for i=start,math.min(start+5,most)do
if a9[list[i].key]then value=value+bit end
bit=bit*2
end
aC[#aC+1]=string.sub(aN,value+1,value+1)if value>0 then aV=#aC end
end
return"L"..table.concat(aC,"",1,aV)end
function G.unpack(text)
local aW={}if type(text)~="string"or string.sub(text,1,1)~="L"then return aW end
local list=G.catalogue()for c=2,math.min(#text,G.WIDEST+1)do
local value=(string.find(aN,string.sub(text,c,c),1,true)or 1)-1
local i=(c-2)*6
for _=1,6 do
i=i+1
if value%2==1 and list[i]~=nil then aW[list[i].key]=true end
value=math.floor(value/2)end
end
return aW
end
local aj,aq,aI,ay=nil,{},nil,nil
function G.in_force()
local text=gGlobalSyncTable~=nil and gGlobalSyncTable[G.WIRE_KEY]or nil
local frame=get_global_timer~=nil and get_global_timer()or 0
if text==aj and frame==ay then return aq end
ay=frame
local a3=ae()if text~=aj or a3~=aI then
aj,aI=text,a3
aq=G.unpack(text)end
return aq
end
local function aL(key)
local mp=OF.mappacks
return mp~=nil and mp.gating~=nil and mp.gating()and mp.lock_reason(key)~=nil
end
function G.none()if next(G.in_force())~=nil then return false end
local a8=OF.mappacks
return a8==nil or a8.gating==nil or not a8.gating()end
function G.holds(key)return G.in_force()[key]==true or aL(key)end
function G.host_holds(key)return G.in_force()[key]==true
end
function G.locked_names()
local names={}if G.none()then return names end
local ba=G.in_force()for _,entry in ipairs(G.catalogue())do
if ba[entry.key]then names[#names+1]=entry.name end
end
return names
end
function G.count()
local n=0
for _ in pairs(G.in_force())do n=n+1 end
return n
end
function G.stored()
local aX={}
local all=OF.store.on_fs()and OF.store.load_prefix(G.STORE_PREFIX)or OF.util.stored_all()if all==nil then return aX end
local aE=G.STORE_PREFIX
for key,value in pairs(all)do
if string.sub(key,1,#aE)==aE and value~=nil and value~=""then
aX[string.sub(key,#aE+1)]=true
end
end
return aX
end
function G.publish()if not OF.util.is_host()then return false end
return OF.util.publish(G.WIRE_KEY,G.pack(G.stored()))end
function G.may_lock(P)P=P or 0
if P==0 and OF.util.is_host()then return true end
if OF.util.is_host_player(P)then return true end
return OF.perms.is_cohost(P)end
local function aQ(aM,template,name)
local who=OF.util.presser(aM)or OF.util.presser(0)or"The host"if OF.util.asks(OF.notify,"send_all")then
OF.notify.send_all(template,"info",4,who,name)end
if OF.util.asks(OF.actionlog,"by_hand")then
OF.actionlog.by_hand(who,OF.lang.fill(template,who,name))end
end
function G.apply(key,on,al)if not OF.util.is_host()then return false,"Only the host can do that."end
if not G.may_lock(al or 0)then
return false,"Only the host or a co-host may change locks."end
local entry=G.entry(tostring(key))if entry==nil then return false,"Nothing by that name can be locked."end
local aF=G.STORE_PREFIX..entry.key
if on then
if T[entry.key]>G.WIDEST*6 then
return false,"The lock list is full."end
if not OF.util.store(aF,"1")then
return false,"The save file would not take that - nothing changed."end
else
OF.util.clear(aF)end
G.publish()
local kind=string.sub(entry.key,1,2)
local aO=on and(kind=="c."or kind=="o."or kind=="p.")aQ(al,aO and"@ locked @ - switched off for everybody"or(on and"@ locked @"or"@ unlocked @"),OF.lang.t(entry.name))return true
end
function G.apply_clear(am)if not OF.util.is_host()then return false,"Only the host can do that."end
if not G.may_lock(am or 0)then
return false,"Only the host or a co-host may change locks."end
local ao=0
for key,_ in pairs(G.stored())do
OF.util.clear(G.STORE_PREFIX..key)if G.entry(key)~=nil then ao=ao+1 end
end
G.publish()if ao>0 then aQ(am,"@ lifted every lock (@)",tostring(ao))end
return true
end
G.FEATURES={{id="modes",name="Game modes",main="Lock every game mode",prefix={"m."},keys={"f.mode_start","f.speedrun","x.modeset","x.mappick","x.queue","x.tournament"},help="nobody can start, vote in or queue a game mode, or set one up"},{id="runs",name="Runs",main="Lock every run",prefix={"r."},keys={"f.run_start"},help="nobody can start any kind of race"},{id="twists",name="Twists",main="Lock every twist",prefix={"o."},keys={"f.twists","f.chaos"},except={"o.gravityswap","o.autograv"},help="every twist off for everybody and cannot be switched on - Chaos and the Randomizer too"},{id="gravity",name="Gravity swap",main="Lock Gravity Swap",keys={"o.gravityswap","o.autograv"},help="Gravity Swap and its auto-turn off for everybody"},{id="world",name="World size",main="Lock the world's size",keys={"f.scaler"},help="the world's size cannot be changed"},{id="forge",name="Forge",main="Lock the Forge",keys={"f.spawn_object","f.terrain","x.forgelogic","f.doorway_own","f.waypoint_save"},help="building, the ground, logic pieces, doorways and saved waypoints"},{id="texedit",name="Texture Editor",main="Lock the Texture Editor",keys={"f.texedit"},help="nobody can change a texture"},{id="visuals",name="Visuals",main="Lock Visuals",keys={"f.vision"},help="how the lobby is drawn cannot be changed"},{id="spawner",name="Enemy spawner",main="Lock the enemy spawner",keys={"f.spawner"},help="no enemies, monsters or bosses dropped into the level"},{id="powerups",name="Powerups",main="Lock every powerup",prefix={"p."},keys={"f.powerup_self","f.powerup_tune"},help="every powerup off for everybody, never handed out, given or dealt"},{id="cheats",name="Cheats",main="Lock every cheat",prefix={"c."},keys={"f.cheats_self","f.cheats_lobby"},help="every cheat off for everybody and cannot be switched on"},{id="warp",name="Warp and maps",main="Lock warping and teleports",keys={"f.warp_lobby","x.tpall","f.teleport_other","f.teleport_self","f.waypoint_use","f.spectate"},help="loading a map for everybody, and moving yourself or others"},{id="music",name="Music",main="Lock the music",keys={"f.music","f.music_self"},help="the lobby's music and the track a player plays for themselves"},{id="players",name="Players and fun",main="Lock players and fun",keys={"f.powerup_other","f.possess_other","f.costume_other","f.share_health","f.fun_self","f.costume_self","f.possess_self","f.modifier_self","f.spray","f.signpost","f.rules","f.harsh_self","f.vote"},help="doing things to other players, and a player's own fun, how their game plays and what a mistake costs"},}G.CATEGORIES=G.FEATURES
G.ONE_BY_ONE={modes=true,runs=true}G.DEAD={["o.softland"]=true}
function G.category_keys(cat)
local out={}
local want,skip={},{}for _,key in ipairs(cat.keys or{})do want[key]=true end
for _,key in ipairs(cat.except or{})do skip[key]=true end
for _,entry in ipairs(G.catalogue())do
local aY=want[entry.key]==true
if not aY and not skip[entry.key]then
for _,a4 in ipairs(cat.prefix or{})do
if string.sub(entry.key,1,#a4)==a4 then aY=true break end
end
end
if aY then out[#out+1]=entry.key end
end
return out
end
function G.apply_many(keys,on,ap,name)if not OF.util.is_host()then return false,"Only the host can do that."end
if not G.may_lock(ap or 0)then
return false,"Only the host or a co-host may change locks."end
local changed=0
for _,key in ipairs(keys)do
local entry=G.entry(key)if entry~=nil then
local aG=G.STORE_PREFIX..entry.key
if on then
if T[entry.key]<=G.WIDEST*6 and OF.util.store(aG,"1")then changed=changed+1 end
else
OF.util.clear(aG)changed=changed+1
end
end
end
G.publish()aQ(ap,on and"@ locked @"or"@ unlocked @",OF.lang.t(name or"a category"))return true
end
function G.set_category(cat,on)if not G.may_lock(0)then
return false,"Only the host or a co-host may change locks."end
local keys=G.category_keys(cat)if OF.util.is_host()then return G.apply_many(keys,on,0,cat.name)end
local ok,why=true,nil
for _,key in ipairs(keys)do
ok,why=OF.net.cohost_does(G.ACTION,tostring(key),on and 1 or 0)end
return ok,why
end
function G.set(key,on)if not G.may_lock(0)then
return false,"Only the host or a co-host may change locks."end
if OF.util.is_host()then return G.apply(key,on,0)end
return OF.net.cohost_does(G.ACTION,tostring(key),on and 1 or 0)end
function G.unlock_all()if not G.may_lock(0)then
return false,"Only the host or a co-host may change locks."end
if OF.util.is_host()then return G.apply_clear(0)end
return OF.net.cohost_does(G.ACTION_ALL)end
function G.door(panel)
local count=G.count()
local aS=count>0 and OF.lang.fill("@ locked",tostring(count))or""if not G.may_lock(0)then
local denied=panel.label_row(OF.lang.t("Locks...").."   "..OF.lang.t("(co-host+)"))denied.needs=OF.TIER.COHOST
return panel.with_help(panel.with_right(denied,aS),
OF.lang.t("switch a mode, a run or a menu section off for everybody"))end
return panel.with_help(panel.with_right(panel.row(OF.lang.t("Locks..."),255,255,255,function()panel.go("locks")end),aS),
OF.lang.t("switch a mode, a run or a menu section off for everybody - ranks stay as they are"))end
local function ab(panel,entry,on)
local name=OF.lang.t(entry.name)
local built
if G.may_lock(0)then
local r,g,b=255,255,255
if on then r,g,b=255,120,100 end
built=panel.row(name,r,g,b,function()
OF.util.report(G.set(entry.key,not on))end)else
built=panel.label_row(name)end
built.lockKey=entry.key
built=panel.with_right(built,on and OF.lang.t("LOCKED")or OF.lang.t("unlocked"))if entry.help~=nil then built=panel.with_help(built,OF.lang.t(entry.help))end
return built
end
local function aT(a,b)return string.lower(OF.lang.t(tostring(a.name)))<string.lower(OF.lang.t(tostring(b.name)))end
function G.feature_state(cat,aR)aR=aR or G.in_force()
local keys=G.category_keys(cat)
local n=0
for _,key in ipairs(keys)do if aR[key]then n=n+1 end end
return n,#keys,keys
end
function G.build_page(panel)
local rows={}if type(panel.PAGES)=="table"and panel.PAGES.locks~=nil then
panel.PAGES.locks.shutOnArrival=G.shut_on_arrival()end
local av=G.in_force()
local aZ=panel.with_help(panel.label_row(OF.lang.t("A lock switches one thing off for everybody, the host too. Ranks stay as they are.")),
OF.lang.t("press a row to lock it, press it again to unlock it"))aZ.walk=true
rows[#rows+1]=aZ
if OF.util.asks(panel,"brake_row")then rows[#rows+1]=panel.brake_row()end
local count=G.count()if count>0 and G.may_lock(0)then
rows[#rows+1]=panel.with_help(panel.with_right(panel.row(
OF.lang.t("Unlock all"),140,255,160,function()
OF.util.report(G.unlock_all())end),OF.lang.fill("@ locked",tostring(count))),
OF.lang.t("everything goes back to what the ranks say"))end
local named={}for _,cat in ipairs(G.FEATURES)do
local aw,total,keys=G.feature_state(cat,av)if total>0 then
for _,key in ipairs(keys)do named[key]=true end
rows[#rows+1]=panel.with_help(panel.header_row(OF.lang.t(cat.name)),OF.lang.t(cat.help))
local all=aw==total
local built
if G.may_lock(0)then
local r,g,b=255,255,255
if all then r,g,b=255,120,100 end
built=panel.row(OF.lang.t(cat.main or cat.name),r,g,b,function()
OF.util.report(G.set_category(cat,not all))end)else
built=panel.label_row(OF.lang.t(cat.main or cat.name))end
built.lockKey="g."..cat.id
built.outside=true
local a_=all and OF.lang.t("LOCKED")or(aw>0 and OF.lang.fill("@ of @ locked",tostring(aw),tostring(total)))or OF.lang.t("unlocked")rows[#rows+1]=panel.with_help(panel.with_right(built,a_),OF.lang.t(cat.help))if total>1 then
local own,items={},{}for _,key in ipairs(cat.keys or{})do own[key]=true end
for _,key in ipairs(cat.keys or{})do
local entry=G.entry(key)if entry~=nil and not G.DEAD[key]then
rows[#rows+1]=ab(panel,entry,av[key]==true)end
end
for _,key in ipairs(keys)do
if not own[key]and not G.DEAD[key]then items[#items+1]=G.entry(key)end
end
if cat.id~="runs"then table.sort(items,aT)end
if G.ONE_BY_ONE[cat.id]or#items<2 or type(panel.pop_row)~="function"then
for _,entry in ipairs(items)do
rows[#rows+1]=ab(panel,entry,av[entry.key]==true)end
else
local ax,X={},0
for _,entry in ipairs(items)do
local one=ab(panel,entry,av[entry.key]==true)one.popKeeps=true
ax[#ax+1]=one
if av[entry.key]then X=X+1 end
end
local bb={twists="Lock one twist...",powerups="Lock one powerup...",cheats="Lock one cheat..."}
local a5=panel.pop_row(OF.lang.t(bb[cat.id]or"Lock one..."),ax)a5.key="locks:one:"..cat.id
rows[#rows+1]=panel.with_help(panel.with_right(a5,X>0 and OF.lang.fill("@ locked",tostring(X))or OF.lang.t("none")),
OF.lang.t("one of them on its own - press it again in the list to unlock it"))end
end
end
end
local aD={}for _,entry in ipairs(G.catalogue())do
if av[entry.key]and not named[entry.key]then aD[#aD+1]=entry end
end
if#aD>0 then
rows[#rows+1]=panel.with_help(panel.header_row(OF.lang.t("Locked one by one")),
OF.lang.t("single locks no section above names - press one to lift it"))for _,entry in ipairs(aD)do rows[#rows+1]=ab(panel,entry,true)end
end
rows[#rows+1]=panel.back_row()return rows
end
function G.shut_on_arrival()
local out={}for _,cat in ipairs(G.FEATURES)do out[#out+1]=cat.name end
return out
end
function G.switch_off()
local n=0
local host=OF.util.is_host()
local O,mods,pw=OF.cheats,OF.modifiers,OF.powerups
local R,ag=nil,nil
for key in pairs(G.in_force())do
local kind,name=string.sub(key,1,2),string.sub(key,3)if kind=="c."and O~=nil and type(O.find)=="function"and O.find(name)~=nil then
if type(O.active)=="table"and O.active[name]==true then
O.set_mine(name,nil)n=n+1
end
if host and type(O.room_on)=="function"and O.room_on(name)then
R=R or O.room_parse(O.room_text())R[name]=nil
n=n+1
end
elseif kind=="o."and mods~=nil and type(mods.BY_KEY)=="table"and mods.BY_KEY[name]~=nil then
if type(mods.mine)=="table"and mods.mine[name]==true then
mods.set_mine(name,nil)n=n+1
end
if host and((mods.active()or{})[name]or 0)>0 then
mods.apply_level(name,0,nil)n=n+1
end
elseif kind=="p."and pw~=nil and type(pw.find)=="function"and pw.find(name)~=nil then
if type(pw.take_carried)=="function"and pw.take_carried(name)then
n=n+1
end
if type(pw.mine)=="table"and pw.mine[name]==true then
pw.set_mine(name,nil)n=n+1
end
if host and type(pw.room_stop)=="function"and pw.room_stop(name)~=nil then
ag=ag or pw.room_parse(pw.room_text())ag[name]=nil
n=n+1
end
end
end
if R~=nil then O.write_room_set(R)end
if ag~=nil then pw.write_room_set(ag)end
return n
end
G.SWEEP_EVERY=15
local az,ai=nil,0
function G.sweep_tick()
local text=gGlobalSyncTable~=nil and gGlobalSyncTable[G.WIRE_KEY]or nil
ai=ai+1
if text==az and(ai<G.SWEEP_EVERY or G.none())then return end
az,ai=text,0
if G.none()then return end
G.switch_off()end
local aA=false
hook_event(HOOK_ON_MODS_LOADED,function()if not OF.util.asks(OF.net,"register_cohost_action")then return end
OF.net.register_cohost_action(G.ACTION,"panel",function(a0,key,on)return G.apply(tostring(key or""),tonumber(on)==1,a0)end)
OF.net.register_cohost_action(G.ACTION_ALL,"panel",function(a1)return G.apply_clear(a1)end)end)
local ah=nil
hook_event(HOOK_UPDATE,function()G.sweep_tick()if not OF.util.is_host()then return end
local a6=ae()if aA and ah==a6 then return end
aA,ah=true,a6
G.publish()end)
function G.ready()return true
end
