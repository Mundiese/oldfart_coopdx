OF=OF or{}
OF.shortcuts=OF.shortcuts or{}
local G=OF.shortcuts
G.PINNED_KEY="menu_pinned"G.RECENT_KEY="menu_recent"G.MOST_PINNED=8
G.MOST_RECENT=5
G.PAGE="players"
local ae,ag=";","|"
local function ak(text)return(string.gsub(tostring(text or""),"[^%w _%-%./]",function(c)return string.format("%%%02X",string.byte(c))end))end
local function R(text)return(string.gsub(tostring(text or""),"%%(%x%x)",function(aU)return string.char(tonumber(aU,16))end))end
local function decode(text)
local out={}for entry in string.gmatch(tostring(text or""),"[^;]+")do
local page,id,name=string.match(entry,"^([^|]*)|([^|]*)|([^|]*)$")if page~=nil and page~=""and id~=nil and id~=""then
page,id,name=R(page),R(id),R(name)if OF.savemig~=nil and type(OF.savemig.text)=="function"then
id,name=OF.savemig.text(id),OF.savemig.text(name)end
out[#out+1]={page=page,id=id,name=name~=""and name or id}end
end
return out
end
local function ax(list)
local parts={}for _,e in ipairs(list)do
parts[#parts+1]=table.concat({ak(e.page),ak(e.id),ak(e.name or"")},ag)end
return table.concat(parts,ae)end
G.encode,G.decode=ax,decode
local function load(key)if OF.store.load==nil then return{}end
return decode(OF.store.load(key))end
G.pins=load(G.PINNED_KEY)G.recent=load(G.RECENT_KEY)
local function save(key,list)if OF.util~=nil and type(OF.util.store)=="function"then
if#list==0 then
if type(OF.util.clear)=="function"then OF.util.clear(key)end
else
OF.util.store(key,ax(list))end
end
end
function G.name_of(row)
local text=OF.util.plain(tostring(row~=nil and row.text or""))text=text:gsub("^%s+","")text=text:gsub("^Click again to confirm: ","")for _=1,3 do text=text:gsub("^%[[ xX%-]%]%s*","")end
text=text:gsub("^[%+%-]%s%s","")text=text:gsub("%.%.%.$","")return text
end
function G.can_hold(page,row)if row==nil or row.shortcut or row.heading or row.notAShortcut then return false end
if row.action==nil and row.altAction==nil then return false end
if row.altPad then return false end
local panel=OF.panel
local id=panel~=nil and type(panel.row_identity)=="function"and panel.row_identity(row)or nil
if id==nil or string.sub(id,1,5)=="fold\31"then return false end
local name=G.name_of(row)if name==""or name=="< Back"or string.find(name,"^<%s")then return false end
return true,id,name
end
local function al(list,page,id)for i,e in ipairs(list)do
if e.page==page and e.id==id then return i end
end
return nil
end
local function ab(text)if OF.notify~=nil and type(OF.notify.show)=="function"then OF.notify.show(text,"info",2)end
end
function G.toggle_pin(page,row)if row~=nil and row.shortcut and row.pinPage~=nil then
page,row=row.pinPage,{key=row.pinId,text=row.pinName,action=true}end
local ok,id,name=G.can_hold(page,row)if not ok then return nil end
local at=al(G.pins,page,id)
local ay
if at~=nil then
table.remove(G.pins,at)ay="unpin"ab(OF.lang.fill("Unpinned @",name))else
if#G.pins>=G.MOST_PINNED then table.remove(G.pins)end
table.insert(G.pins,1,{page=page,id=id,name=name})ay="pin"ab(OF.lang.fill("Pinned @ to the top of Players",name))end
save(G.PINNED_KEY,G.pins)if OF.panel~=nil and type(OF.panel.mark_dirty)=="function"then OF.panel.mark_dirty()end
if OF.hud~=nil and type(OF.hud.sound)=="function"then OF.hud.sound("toggle")end
return ay
end
G.ONE_SHOT={"^Stop the ","^End ","^Leave ","^Exit ","^Quit ","^Stop spectating","^Call the tournament off","^Put the card away","^Refuse it now","^No$","^Stop playback","^Stop recording","^Back to the start",}
function G.one_shot(row,name)if row~=nil and row.oneShot==true then return true end
name=tostring(name or G.name_of(row))for _,aH in ipairs(G.ONE_SHOT)do
if string.find(name,aH)then return true end
end
return false
end
function G.used(page,row)if type(row)=="table"and row.pop~=nil then return false end
local ok,id,name=G.can_hold(page,row)if not ok then return false end
if G.one_shot(row,name)then return false end
local at=al(G.recent,page,id)if at==1 then return true end
if at~=nil then table.remove(G.recent,at)end
table.insert(G.recent,1,{page=page,id=id,name=name})while#G.recent>G.MOST_RECENT do table.remove(G.recent)end
save(G.RECENT_KEY,G.recent)return true
end
function G.settle(entry)
local panel=OF.panel
if entry==nil or panel==nil or OF.quick==nil or type(OF.quick.settled)~="function"or entry.page==nil or entry.id==nil then return entry end
local page,id=OF.quick.settled(entry.page,entry.id)if page~=nil and panel.PAGES~=nil and panel.PAGES[page]~=nil then
entry.page,entry.id=page,id
end
return entry
end
function G.go_to(entry)
local panel=OF.panel
if panel==nil or type(panel.go)~="function"then return false end
G.settle(entry)panel.go(entry.page)if type(panel.rebuild)=="function"then panel.rebuild()end
if type(panel.land_on)=="function"then panel.land_on(entry.id)elseif type(panel.keep_cursor_on)=="function"then panel.keep_cursor_on(entry.id)end
return true
end
function G.path_of(page)
local panel=OF.panel
if panel==nil or type(panel.trail)~="function"then return""end
return table.concat(panel.trail(page)or{}," > ")end
local function T(panel,entry)G.settle(entry)
local built=panel.with_help(panel.with_right(panel.row(entry.name,255,255,255,function()G.go_to(entry)end),G.path_of(entry.page)),
OF.lang.t("takes you straight there, and Y unpins it"))built.shortcut=true
built.key="shortcut\31"..entry.page.."\31"..entry.id
built.pinPage,built.pinId,built.pinName=entry.page,entry.id,entry.name
return built
end
function G.rows(panel)
local rows={}
local ah=OF.lang.t("Pinned")
local ai=OF.lang.t("Recent")table.insert(rows,panel.with_help(panel.header_row(ah),
OF.lang.t("your favourite rows, one press away - only you see them")))if#G.pins==0 then
local ad,U=OF.lang.t("Y"),OF.lang.t("a middle click")
local aJ=OF.input~=nil and type(OF.input.device_says)=="function"and OF.input.device_says(ad,U)or OF.lang.t("Y")if aJ==ad.."   "..U then aJ=OF.lang.fill("@ or @",ad,U)end
table.insert(rows,panel.label_row("   "..OF.lang.fill("Press @ on any row to pin it here",aJ)))else
for _,entry in ipairs(G.pins)do table.insert(rows,T(panel,entry))end
end
if#G.recent>0 then
table.insert(rows,panel.with_help(panel.header_row(ai),
OF.lang.t("the last rows you used, newest first")))for _,entry in ipairs(G.recent)do
if not G.one_shot(nil,entry.name)then table.insert(rows,T(panel,entry))end
end
end
return rows
end
G.WHEEL_KEY="menu_wheel"G.WHEEL_SLOTS=8
G.WHEEL_BUTTON=R_JPAD or 0x0100
G.WHEEL_OPEN_FRAMES=5
G.WHEEL_LIT_FRAMES=4
G.WHEEL_DEAD=30
G.WHEEL_TAP_FRAMES=10
G.WHEEL_SHOW_AFTER=4
G.wheelLast=nil
G.WHEEL_DEFAULT={"travel","gamemodes","powerups","forge","costumes","spray","harsh","music"}G.WHEEL_PAD={{U_JPAD or 0x0800,1},{R_JPAD or 0x0100,3},{D_JPAD or 0x0400,5},{L_JPAD or 0x0200,7}}
function G.wheel_decode(text)if type(text)~="string"or text==""then return nil end
local out={}
local found=false
for entry in string.gmatch(text,"[^;]+")do
local at,page,id,name,who=string.match(entry,"^(%d+)|([^|]*)|([^|]*)|([^|]*)|([^|]*)$")if at==nil then
at,page,id,name=string.match(entry,"^(%d+)|([^|]*)|([^|]*)|([^|]*)$")end
at=tonumber(at)if at~=nil and at>=1 and at<=G.WHEEL_SLOTS and page~=nil and page~=""then
name=R(name)who=who~=nil and R(who)or""out[at]={page=R(page),id=R(id),name=name~=""and name or nil,who=who~=""and who or nil}found=true
end
end
if not found then return nil end
return out
end
function G.wheel_encode(aM)
local parts={}for at=1,G.WHEEL_SLOTS do
local e=aM[at]if e~=nil then
local fields={tostring(at),ak(e.page),ak(e.id or""),ak(e.name or"")}if e.who~=nil then fields[5]=ak(e.who)end
parts[#parts+1]=table.concat(fields,ag)end
end
return#parts>0 and table.concat(parts,ae)or"0"end
function G.wheel_defaults()
local out={}
local aC=OF.panel~=nil and OF.panel.PAGES or nil
for at,page in ipairs(G.WHEEL_DEFAULT)do
if aC==nil or aC[page]~=nil then out[at]={page=page,id=""}end
end
return out
end
local function ap()
local text=OF.store.load~=nil and OF.store.load(G.WHEEL_KEY)or nil
if text=="0"then return{}end
return G.wheel_decode(text)end
G.wheelSlots=ap()
function G.wheel_slots()if G.wheelSlots==nil then G.wheelSlots=G.wheel_defaults()end
return G.wheelSlots
end
local function aq()if OF.util~=nil and type(OF.util.store)=="function"then
OF.util.store(G.WHEEL_KEY,G.wheel_encode(G.wheel_slots()))end
if OF.panel~=nil and type(OF.panel.mark_dirty)=="function"then OF.panel.mark_dirty()end
end
function G.wheel_name(e)if e==nil then return nil end
if e.name~=nil and e.name~=""then return e.name end
local panel=OF.panel
local aP=panel~=nil and panel.PAGES~=nil and panel.PAGES[e.page]or nil
local title=aP~=nil and type(panel.page_title)=="function"and panel.page_title(aP)or e.page
return OF.lang.t(title or e.page)end
function G.per_player(page)
local aD=OF.panel~=nil and OF.panel.PAGES or nil
if aD==nil then return false end
for _=1,8 do
if page==nil then return false end
if page=="player"then return true end
local aQ=aD[page]page=aQ~=nil and aQ.up or nil
end
return false
end
function G.wheel_entry_for(page,row)
local ok,id,name=G.can_hold(page,row)if ok and G.per_player(page)then
local panel=OF.panel
local li=panel~=nil and OF.util.local_from_global(panel.selected)or nil
local who=li~=nil and OF.util.player_id(li)or nil
if who==nil then return nil end
local np=gNetworkPlayers[li]
local named=np~=nil and OF.util.plain(np.name)or""return{page=page,id=id,name=named~=""and(name..": "..named)or name,who=who}end
if ok then return{page=page,id=id,name=name}end
local text=row~=nil and G.name_of(row)or""if page~=nil and(text=="< Back"or string.find(text,"^<%s")~=nil or row==nil)then
return{page=page,id=""}end
return nil
end
function G.wheel_set(at,entry)if at==nil or at<1 or at>G.WHEEL_SLOTS then return false end
G.wheel_slots()[at]=entry
aq()return true
end
function G.wheel_sector(x,y)x,y=x or 0,y or 0
if x*x+y*y<G.WHEEL_DEAD*G.WHEEL_DEAD then return nil end
local aE=2*math.pi/G.WHEEL_SLOTS
return math.floor((math.atan(x,y)+aE/2)/aE)%G.WHEEL_SLOTS+1
end
G.wheel=G.wheel or{open=false,phase=0,choice=nil,lit={},litWas={}}
function G.wheel_live()
local az=OF.util
if OF.forge~=nil and OF.forge.open==true then return false end
if OF.panel~=nil and OF.panel.open==true then return false end
if az~=nil and type(az.menu_has_screen)=="function"and az.menu_has_screen()then return false end
if OF.input~=nil and type(OF.input.blocked)=="function"and OF.input.blocked()then return false end
if not OF.groups.free_here()then return false end
if OF.speedrun~=nil and type(OF.speedrun.is_running)=="function"and OF.speedrun.is_running()then
return false
end
if OF.emotes~=nil and OF.emotes.open==true then return false end
local A=OF.arms
if A~=nil and type(A.free_gun)=="function"and type(A.binds)=="function"and A.free_gun()~=nil then
local _,reload=A.binds()if reload==G.WHEEL_BUTTON then return false end
end
return true
end
function G.wheel_claims(button)return button~=nil and button==G.WHEEL_BUTTON
end
local function J(kind)if OF.sounds~=nil and type(OF.sounds.ui)=="function"then
OF.sounds.ui(kind=="move"and"wheel_tick"or kind,kind=="move"and OF.sounds.MOVE
or(kind=="back"and OF.sounds.BACK or OF.sounds.PICK))end
end
function G.wheel_use(at)
local e=G.wheel_slots()[at]if e==nil then return false,"This place on the wheel is empty - X on a menu row puts one there."end
local ok,why,own=G.wheel_run(e)if ok then
if own then
G.wheelLast={page=e.page,id=e.id,name=e.name,who=e.who}else
G.wheelLast={room=true}end
end
return ok,why
end
G.OWN_FEATURES={cheats_self=true,powerup_self=true,modifier_self=true,costume_self=true,teleport_self=true,possess_self=true,waypoint_use=true,waypoint_save=true,spray=true,spectate=true,panel=true}
function G.own_deed(e,row)if e.id==nil or e.id==""then return true end
if e.who~=nil or G.per_player(e.page)then return false end
if row==nil or row.actionLabel=="for everybody"then return false end
if row.feature==nil then return true end
return G.OWN_FEATURES[row.feature]==true
end
function G.wheel_repeat()if G.wheelLast==nil then
return false,"Nothing to repeat yet - hold D-pad right, aim at a place and let go."end
if G.wheelLast.room then
return false,"A tap repeats only what touches you - aim at the place again."end
local ok,why=G.wheel_run(G.wheelLast)return ok,why
end
local function am(fn)
local was=OF.sounds~=nil and OF.sounds.ui or nil
if was~=nil then
OF.sounds.ui=function(name,...)if name=="open"or name=="close"then return false end
return was(name,...)end
end
local ok,aV=pcall(fn)if was~=nil then OF.sounds.ui=was end
if not ok then error(aV,0)end
end
function G.wheel_run(e)
local panel=OF.panel
if panel==nil or type(panel.go)~="function"then return false,"The menu is not loaded."end
local O=panel.selected
local aA=panel.lastPage
local av=type(panel.memory)=="table"and panel.memory[e.page]or nil
local function ao()panel.lastPage=aA
if type(panel.memory)=="table"then panel.memory[e.page]=av end
end
if e.who~=nil then
local found=nil
for _,entry in ipairs(OF.util.connected_players())do
if OF.util.player_id(entry.localIndex)==e.who then found=entry break end
end
if found==nil or found.np==nil then
return false,OF.lang.fill("@ is not in the lobby right now.",G.wheel_name(e))end
panel.selected=found.np.globalIndex
end
local X=panel.open==true
if not X then
if type(panel.show)=="function"then am(panel.show)end
if panel.open~=true then
panel.selected=O
return false,nil
end
end
panel.go(e.page)if type(panel.rebuild)=="function"then panel.rebuild()end
if panel.page~=e.page then
if not X and panel.open==true then
am(panel.close)ao()end
if e.who~=nil and not X then panel.selected=O end
return false,OF.lang.fill("@ cannot be opened right now.",G.wheel_name(e))end
if e.id==nil or e.id==""then return true,nil,true end
local row,index=nil,nil
for i,r in ipairs(panel.rows or{})do
if type(panel.row_identity)=="function"and panel.row_identity(r)==e.id then row,index=r,i break end
end
local choice=nil
if row==nil and type(panel.pop_item_of)=="function"then
local _,at,it=panel.pop_item_of(panel.rows,e.id)if it~=nil then row,index,choice=it,at,it end
end
if row==nil or row.action==nil then
return false,OF.lang.fill("@ is not on its page right now.",G.wheel_name(e))end
panel.cursor=index
panel.popItem=choice
local ran,aW=pcall(panel.run,row.action)panel.popItem=nil
if not ran then error(aW,0)end
local aN=row.danger==true and panel.confirm~=nil
if not X and not aN and panel.open==true and panel.page==e.page then
am(panel.close)ao()end
if e.who~=nil and panel.open~=true then panel.selected=O end
return true,nil,G.own_deed(e,row)end
local function aB(W,aX)for at=1,G.WHEEL_SLOTS do
local v=W.lit[at]or 0
W.litWas[at]=v
if aX==at then
if v<G.WHEEL_LIT_FRAMES then v=v+1 end
elseif v>0 then
v=v-1
end
W.lit[at]=v
end
end
function G.wheel_place_start(page,row)
local entry=G.wheel_entry_for(page,row)if entry==nil then
ab(OF.lang.t("That row cannot go on the wheel."))return false
end
G.placing=entry
G.wheel.open,G.wheel.choice=true,nil
J("pick")return true
end
local function aS()return(OF.quickslots~=nil and OF.quickslots.ASSIGN)or X_BUTTON or 0x0040
end
function G.wheel_place_input(m,N,input)if G.placing==nil then return false end
local W=G.wheel
local c=m~=nil and m.controller or nil
local aa=c~=nil and G.wheel_sector(c.stickX,c.stickY)or nil
for _,aR in ipairs(G.WHEEL_PAD)do
if N(aR[1])then aa=aR[2]end
end
if aa~=nil and aa~=W.choice then J("move")end
if aa~=nil then W.choice=aa end
if N(B_BUTTON)or N(aS())then
G.placing,W.open=nil,false
J("back")return true
end
if Y_BUTTON~=nil and N(Y_BUTTON)and W.choice~=nil then
local was=G.wheel_slots()[W.choice]G.wheel_set(W.choice,nil)if was~=nil then ab(OF.lang.fill("@ taken off the wheel",G.wheel_name(was)))end
J("pick")return true
end
if N(A_BUTTON)and W.choice~=nil then
local entry=G.placing
G.wheel_set(W.choice,entry)ab(OF.lang.fill("@ is on your quick wheel",G.wheel_name(entry)))G.placing,W.open=nil,false
J("pick")return true
end
return true
end
function G.wheel_frame(m)
local W=G.wheel
if m==nil or m.controller==nil then return end
if G.placing~=nil then
if OF.panel==nil or OF.panel.open~=true then G.placing,W.open=nil,false end
else
local c=m.controller
local button=G.WHEEL_BUTTON
local aT=(c.buttonDown or 0)&button~=0
if not G.wheel_live()then
W.open,W.choice=false,nil
elseif not W.open then
local P
if OF.input~=nil and type(OF.input.poll)=="function"and type(OF.input.pressed)=="function"then
OF.input.poll(m)P=OF.input.pressed(button)else
P=(c.buttonPressed or 0)&button~=0
end
if P and OF.util.asks(OF.quickslots,"claims")and OF.quickslots.claims(button)then
P=false
end
if P then W.open,W.choice,W.held=true,nil,0 end
end
if W.open and aT then
W.held=(W.held or 0)+1
local aj=G.wheel_sector(c.stickX,c.stickY)if aj~=nil and aj~=W.choice then J("move")end
if aj~=nil then W.choice=aj end
if OF.input~=nil and type(OF.input.claim)=="function"then
local aK=(m.action or 0)&(ACT_FLAG_AIR|ACT_FLAG_SWIMMING)==0
OF.input.claim(m,{button},aK and"dead"or true)end
elseif W.open then
W.open=false
local at=W.choice
local ok,why=true,nil
if at~=nil then
ok,why=G.wheel_use(at)elseif(W.held or 0)<=G.WHEEL_TAP_FRAMES then
ok,why=G.wheel_repeat()end
W.held=0
if not ok and why~=nil then
if OF.notify~=nil and type(OF.notify.show)=="function"then OF.notify.show(why,"bad",3)end
W.phase=0
end
end
end
local aI=W.open and(G.placing~=nil or W.choice~=nil or(W.held or 0)>=G.WHEEL_SHOW_AFTER)if aI then
if W.phase<G.WHEEL_OPEN_FRAMES then W.phase=W.phase+1 end
elseif W.phase>0 then
W.phase=W.phase-1
end
aB(W,W.open and W.choice or nil)end
function G.wheel_draw()
local W=G.wheel
local aY=OF.hud
if W.phase<=0 or aY==nil then return false end
if G.placing==nil and OF.util.menu_has_screen()then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)return G.wheel_draw_cut()end
function G.wheel_draw_cut()
local W=G.wheel
local H=OF.edgehud
local WS=H.wheel_reset(G.WHEEL_SLOTS)
local aF=G.wheel_slots()for at=1,G.WHEEL_SLOTS do
local e=aF[at]WS.names[at]=e~=nil and G.wheel_name(e)or OF.lang.t("empty")WS.icons[at]=e~=nil and H.page_icon(e.page)or nil
WS.glyphs[at]=e==nil and"-"or nil
WS.lit[at]=(W.lit[at]or 0)/G.WHEEL_LIT_FRAMES
WS.dim[at]=e==nil
end
local aw=W.choice~=nil and aF[W.choice]or nil
local title,under
if G.placing~=nil then
title=OF.lang.fill("Place: @",G.wheel_name(G.placing))under=OF.lang.t("aim, A puts it here, Y empties, B back")elseif aw~=nil then
title=G.wheel_name(aw)
local aG=G.path_of(aw.page)under=aG~=""and aG or OF.lang.t("let go to open it")else
title=OF.lang.t("Quick wheel")under=W.choice~=nil and OF.lang.t("empty - X on a menu row puts one here")or(G.wheelLast~=nil and OF.lang.fill("aim and let go - a quick tap repeats @",G.wheel_name(G.wheelLast)))or OF.lang.t("aim at a place and let go")end
local aL=W.phase/G.WHEEL_OPEN_FRAMES
WS.sel,WS.fade,WS.open,WS.wash=W.choice,aL,aL,W.open==true
WS.kicker=(OF.lang.t("Quick"))WS.title=(title)WS.sub=under
return H.wheel(WS)end
function G.wheel_rows(panel)
local rows={}table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Your quick wheel")),
OF.lang.t("hold D-pad right, aim, let go - X on any menu row puts it here")))
local aO=G.wheel_slots()
local where={"top","top right","right","bottom right","bottom","bottom left","left","top left"}for at=1,G.WHEEL_SLOTS do
local e=aO[at]
local text=OF.lang.fill("@: @",OF.lang.t(where[at]),e~=nil and G.wheel_name(e)or OF.lang.t("empty"))
local built=panel.row(text,e~=nil and 255 or 150,e~=nil and 255 or 150,e~=nil and 255 or 150,e~=nil and function()G.wheel_set(at,nil)ab(OF.lang.fill("@ taken off the wheel",G.wheel_name(e)))end or nil)built.notAShortcut=true
built.key="wheel\31"..tostring(at)table.insert(rows,panel.with_help(built,e~=nil and OF.lang.t("A takes it off the wheel")or OF.lang.t("X on any menu row puts one here")))end
return rows
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or(m.playerIndex or 0)~=0 then return end
G.wheel_frame(m)end,{seat=OF.LOCAL_MARIO,pad=true})hook_event(HOOK_ON_HUD_RENDER,function()G.wheel_draw()end,{group="any"})
function G.forget()G.pins,G.recent={},{}G.wheelSlots,G.placing,G.wheelLast=nil,nil,nil
G.wheel={open=false,phase=0,choice=nil,lit={},litWas={},held=0}return true
end
