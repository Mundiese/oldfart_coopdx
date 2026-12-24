local aa=OF.bind("get_global_timer",0)
OF=OF or{}
OF.panel=OF.panel or{}
local panel=OF.panel
panel.row_look,panel.slot_look,panel.stuck_look=panel.row_look,panel.slot_look,panel.stuck_look
panel.cursor_look,panel.closing_look=panel.cursor_look,panel.closing_look
panel.plate_look=panel.plate_look
local fN={r=255,g=255,b=0}
local function aH()
local value=OF.GOLD
if type(value)~="table"or value.r==nil then return fN end
return value
end
panel.gold=aH
local function cL()
local r,g,b=nil,nil,nil
if OF.util.asks(OF.theme,"highlight")then r,g,b=OF.theme.highlight()end
if r==nil then
local value=aH()
r,g,b=value.r,value.g,value.b
end
if OF.util.asks(OF.hud,"accent_lift")then
if OF.util.asks(OF.hud,"accent_lift_rgb")then return OF.hud.accent_lift_rgb(r,g,b)end
local f9=OF.hud.accent_lift({r,g,b})
return f9[1],f9[2],f9[3]
end
return r,g,b
end
panel.highlight_rgb=cL
panel.RESET_ROW="Reset this page"
panel.RESET_OWN_ROW="Reset this page, your own boxes only"
panel.open=false
panel.page="main"
panel.selected=-1
panel.levelMode="everyone"
panel.runKind=nil
panel.pickMode="everyone"
panel.aim="self"
panel.dressGroup=nil
panel.modeKey=nil
panel.group="Castle"
panel.hatGroup=nil
panel.starCourse=nil
panel.waypoint=1
panel.modReason="none"
panel.banLength="forever"
panel.scroll=0
panel.confirm=nil
local ck=OF.hud~=nil and OF.hud.MENU~=nil and OF.hud.MENU.armFrames or 150
panel.CONFIRM_FRAMES=ck
panel.cursor=1
panel.landed=nil
panel.memory={}
panel.lastPage=nil
panel.tabPage={}
local cM={w=70,h=85}
panel.place={x=50,y=50}
local dC="panel_opacity"
local bZ=75
panel.opacity=OF.store.load_integer(dC,bZ)
panel.OPACITY_LIMITS={min=70,max=100,step=5}
function panel.settle_opacity(ga)
ga=math.floor(tonumber(ga)or bZ)
return math.max(panel.OPACITY_LIMITS.min,
math.min(panel.OPACITY_LIMITS.max,ga))
end
panel.opacity=panel.settle_opacity(panel.opacity)
function panel.opacity_steps()
return math.floor((panel.OPACITY_LIMITS.max-panel.OPACITY_LIMITS.min)
/panel.OPACITY_LIMITS.step)
end
function panel.opacity_step()
return math.floor((panel.opacity-panel.OPACITY_LIMITS.min)
/panel.OPACITY_LIMITS.step+0.5)
end
function panel.set_opacity(mg)
local wanted=OF.util.clamp(math.floor(tonumber(mg)or 0),
panel.OPACITY_LIMITS.min,panel.OPACITY_LIMITS.max)
panel.opacity=wanted
OF.util.store_integer(dC,wanted)
return true
end
function panel.set_opacity_step(step)
return panel.set_opacity(panel.OPACITY_LIMITS.min
+step*panel.OPACITY_LIMITS.step)
end
function panel.fade()
return panel.opacity/100
end
function panel.geometry()
local bk=djui_hud_get_screen_width()
local a8=djui_hud_get_screen_height()
local m_,m0=cM.w,cM.h
local width=OF.util.clamp(bk*(m_/100),
math.min(380,bk),bk-16)
local height=OF.util.clamp(a8*(m0/100),
math.min(240,a8),a8-16)
local oT=math.max(0,bk-width)
local oU=math.max(0,a8-height)
return oT*(panel.place.x/100),oU*(panel.place.y/100),
width,height
end
panel.rows=nil
panel.visibleRows=1
panel.title="oldfart's Lobby"
local ai=1.0
local hx=1.25
local aK=0.7
local c8=9
local fO=8
local eI=5
local cN=6
local X=12
local aO=18
function panel.lab_layout(width)
if width==nil then
local _,_,w=panel.geometry()
width=w
end
return OF.panelskin.layout(width,X,aO)
end
panel.TABS={
{key="players",name="Players",page="players"},
{key="travel",name="Travel",page="travel"},
{key="race",name="Modes",page="speedrun"},
{key="room",name="Fun",page="room"},
{key="control",name="Control",page="control"},
{key="me",name="Menu Settings",page="client"},
}
panel.tab=1
local function row(text,r,g,b,m1)
return{text=text,r=r,g=g,b=b,action=m1}
end
local function O(built,oV)
if built~=nil then
built.right=oV
built.levelSlot=true
end
return built
end
local function G(built,help)
if built~=nil then built.help=help end
return built
end
function panel.with_walk(built)
if built~=nil then built.walk=true end
return built
end
function panel.log_line(stamp,who,sentence,r,g,b,jk)
local parts={}
for _,part in ipairs({stamp,who,sentence})do
if part~=nil and tostring(part)~=""then parts[#parts+1]=tostring(part)end
end
local built=row(table.concat(parts,"  "),r or 220,g or 220,b or 220,jk)
built.logLine=true
if jk==nil then built.walk=true end
return built
end
local function gb(built)
if built~=nil then built.rest=true end
return built
end
panel.rest_row=gb
local function aA(built,value,steps,kh,oW)
if built==nil then return nil end
built.slider={value=value,steps=steps,holes=oW}
if built.action~=nil then built.slider.onChange=kh end
return built
end
function panel.tick(on,text)
return(on and"[X] "or"[ ] ")..tostring(text or"")
end
function panel.tick_some(text)
return"[-] "..tostring(text or"")
end
do
local pw="^%[[xX%s%-]%]%s"
function panel.row_ticks(r)
if type(r)~="table"then return false end
if r.ticks==true then return true end
if r.action==nil then return false end
if type(r.text)~="string"then return false end
return OF.util.plain(r.text):match(pw)~=nil
end
function panel.has_box(r)
if type(r)~="table"or type(r.text)~="string"then return false end
return OF.util.plain(r.text):match(pw)~=nil
end
function panel.box_span(text,index,scale)
if type(text)~="string"then return nil end
index=math.floor(tonumber(index)or 0)
if index<1 then return nil end
scale=scale or ai
local pT=panel.boxSlot
local at,from=1,0
for n=1,index do
local box=string.match(text,"^%[[xX%s%-]%]%s",at)
if box==nil then return nil end
local wide=pT or OF.util.width(box,scale)
if n==index then return from,from+wide end
from=from+wide
at=at+#box
end
return nil
end
function panel.alt_zone(row,left,scale)
if type(row)~="table"or row.altAction==nil or row.altPad then
return nil
end
local index=row.altBox or 1
local from,to=panel.box_span(row.text,index,scale)
if from==nil then
if panel.has_box(row)then return nil end
from,to=0,OF.util.width(panel.tick(true,""),scale or ai)
end
return left+from,left+to
end
end
function panel.level_right(built,on,level)
if built==nil then return nil end
if level==nil or level==""then return built end
if on then return O(built,level)end
built.levelSlot=true
return built
end
function panel.picker_row(built,level,changed)
if built==nil then return nil end
built.picker=true
if changed and built.action~=nil then built.moved=true end
return O(built,level)
end
local function J(text,r,g,b)
return{text=text,r=r or 150,g=g or 150,b=b or 150}
end
local function gc(text)
local built=J(text,aH().r,aH().g,aH().b)
built.loud=true
return built
end
local function P(text)
return{text=text,r=aH().r,g=aH().g,b=aH().b,
heading=true}
end
local function aU(text)
local ki=OF.util.gold()
return{text=text,r=ki.r,g=ki.g,b=ki.b,
heading=true,sub=true}
end
function panel.locked_row(text,key)
local why=OF.perms.lock_says(key)
if why~=nil and OF.util.asks(OF.mappacks,"is_pack_reason")and OF.mappacks.is_pack_reason(why)then
local built=panel.with_right(J(tostring(text or""),150,150,150),why)
built.lockedBy,built.packNeeds=key,why
return built
end
local built=J(tostring(text or"").."   "..OF.lang.t("(locked)"))
built.lockedBy=key
return built
end
function panel.lock_gate(key,built)
if built==nil or not OF.perms.locked(key)then return built end
return panel.locked_row(built.text,key)
end
local function gd(cl)
local kj=panel.gateMemo
if kj==nil then return OF.perms.can(cl),nil end
local ge=kj[cl]
if ge==nil then
local can=OF.perms.can(cl)and true or false
ge={can=can,host=can and OF.perms.needs_host(cl)and true or false}
kj[cl]=ge
end
return ge.can,ge.host
end
local function N(bL,text,r,g,b,m2)
local can,cO=gd(bL)
if can then
if cO==nil then cO=OF.perms.needs_host(bL)end
if cO and not OF.util.is_host()then
local hQ=J(text.."   "..OF.lang.t("(host only)"))
hQ.hostOnly=true
return hQ
end
local built=row(text,r,g,b,m2)
built.feature=bL
return built
end
local needs=OF.perms.required(bL)
if needs==OF.TIER.LOCKED then
return panel.locked_row(text,"f."..tostring(bL))
end
local denied
if OF.perms.needs_host(bL)then
denied=J(text.."   "..OF.lang.t("(host only)"))
denied.hostOnly=true
else
denied=J(text.."   ("
..OF.lang.t(OF.perms.tier_name(needs)).."+)")
end
denied.needs=needs
return denied
end
function panel.door_for_either(fs,gf,text,r,g,b,jl)
local built
if panel.may(fs)then
built=N(fs,text,r,g,b,jl)
else
built=N(gf,text,r,g,b,jl)
end
if built~=nil and built.action~=nil then built.feature=gf end
return built
end
local function aC(eJ,text,r,g,b,m3,px)
if OF.perms.can(eJ)and not OF.util.is_host()then
if px~=nil and OF.perms.is_cohost(0)then
return N(eJ,text,r,g,b,px)
end
local hR=J(text.."   "..OF.lang.t("(host only)"))
hR.hostOnly=true
return hR
end
return N(eJ,text,r,g,b,m3)
end
function panel.two_box(spec)
local text
if spec.boxes==false then
text=spec.name or""
else
local left=spec.lobbySome and panel.tick_some("")
or panel.tick(spec.lobbyOn,"")
local ir
if spec.mineBox==false then
ir=panel.tick_some(spec.name or"")
else
ir=panel.tick(spec.mineBox==true,spec.name or"")
end
text=left..ir
end
local gg=panel.may(spec.lobbyNeed)
local hS=panel.may(spec.mineNeed)
local m4=(spec.boxes==false)and 1 or 2
if gg and hS then
local built=row(text,spec.r,spec.g,spec.b,spec.onLobby)
built.feature=spec.lobbyNeed
built.altAction=spec.onMine
built.altBox=m4
built.actionLabel="for everybody"
built.altLabel="for me"
built.altMine=true
return built
end
if hS then
local built=panel.with_walk(row(text,spec.r,spec.g,spec.b,nil))
built.altAction=spec.onMine
built.altBox=m4
built.altLabel="for me"
built.altMine=true
return built
end
if gg then
local built=row(text,spec.r,spec.g,spec.b,spec.onLobby)
built.feature=spec.lobbyNeed
built.actionLabel="for everybody"
return built
end
return N(spec.mineNeed,text,spec.r,spec.g,spec.b,nil)
end
function panel.may(eK)
if eK==nil then return false end
if not OF.perms.can(eK)then return false end
if OF.perms.needs_host(eK)and not OF.util.is_host()then
return false
end
return true
end
function panel.two_box_level(iu,mine)
if iu==nil or iu==""then return nil end
if not mine then return iu end
return OF.lang.fill("@ (yours)",iu)
end
function panel.two_box_column(a0,bh,mh)
if a0==""then a0=nil end
if bh==""then bh=nil end
if not mh then return a0,nil end
if bh==nil then return a0,nil end
if a0==nil or a0==bh then
return OF.lang.fill("@ (yours)",bh),nil
end
local you=OF.lang.fill("you: @",bh)
return a0.."  "..you,you
end
function panel.two_slider(built,spec)
if built==nil then return nil end
local steps=math.max(1,math.floor(tonumber(spec.steps)or 1))
built.slider={
value=OF.util.clamp(math.floor(tonumber(spec.room)or 0),0,steps),
steps=steps,
holes=spec.holes,
rest=spec.rest~=nil and OF.util.clamp(math.floor(tonumber(spec.rest)or 0),0,steps)or nil,
onChange=spec.mayRoom and spec.setRoom or nil,
mine={
value=spec.mine~=nil
and OF.util.clamp(math.floor(tonumber(spec.mine)or 0),0,steps)or nil,
onChange=spec.mayMine and spec.setMine or nil,
},
}
if spec.mine~=nil and spec.mayMine and spec.clearMine~=nil then
built.clearMine=spec.clearMine
end
if spec.mayRoom and spec.roomNext~=nil and built.action~=nil then
built.actionLabel=OF.lang.fill("everybody -> @",spec.roomNext)
built.actionShort="everybody"
end
if spec.mayMine and spec.mineNext~=nil and built.altAction~=nil then
built.altLabel=OF.lang.fill("me -> @",spec.mineNext)
built.altShort="me"
end
return built
end
function panel.lobby_marker(built,at,step)
if built==nil or built.slider==nil or at==nil then return built end
built.slider.lobbyAt=OF.util.clamp(math.floor(tonumber(at)or 0),0,built.slider.steps or 0)
built.lobbyStep=(step~=nil and step~="")and tostring(step)or nil
return built
end
function panel.dial_target(bR,oX)
if bR==nil then return nil end
local mine=bR.mine
local kk=mine~=nil and mine.onChange~=nil
and(oX==true or bR.onChange==nil)
if kk then
local from=mine.value
if from==nil then from=bR.value end
return from,mine.onChange,true
end
if bR.onChange==nil then return nil end
return bR.value,bR.onChange,false
end
panel.HOLD_Z_FRAMES=15
panel.MINE_STOPS={true,false}
function panel.all_for_me(rows)
if type(rows)~="table"then return rows end
for _,r in ipairs(rows)do
if type(r)=="table"then r.mine=true end
end
return rows
end
function panel.mine_shown(lw,mi)
if lw~=nil then return lw end
if mi then return true end
return nil
end
function panel.mine_marked(oY)
return oY~=nil
end
function panel.next_mine(lx,mj)
local at=lx
for _=1,#panel.MINE_STOPS+1 do
if at==nil then
at=panel.MINE_STOPS[1]
else
local found=nil
for index,value in ipairs(panel.MINE_STOPS)do
if value==at then found=panel.MINE_STOPS[index+1]end
end
at=found
end
local c9=at
if c9==(mj and true or false)then c9=nil end
if c9~=lx then return c9 end
end
return nil
end
function panel.next_mine_level(ly,level,bC,cu)
bC=math.floor(tonumber(bC)or 1)
if bC<1 then bC=1 end
cu=math.floor(tonumber(cu)or 0)
local at=nil
if ly==false then
at=0
elseif ly==true then
at=math.floor(tonumber(level)or 1)
if at<1 then at=1 end
if at>bC then at=bC end
end
local b6={}
for m5=1,bC do b6[m5]=m5 end
b6[bC+1]=0
local index=0
if at~=nil then
for i=1,#b6 do
if b6[i]==at then index=i end
end
end
if bC<=1 then
for _=1,#b6 do
index=index+1
if index>#b6 then return nil end
if b6[index]~=cu then return b6[index]end
end
return nil
end
index=index+1
if index>#b6 then return nil end
return b6[index]
end
panel.rowsPage=nil
local function az(page)
return page~=nil and panel.PAGES~=nil and panel.PAGES[page]~=nil
end
local function bz(page)
if not az(page)then return end
local pz=panel.PAGES[page]
if pz~=nil and pz.transient==true then return end
panel.tabPage[panel.tab_of(page)]=page
end
function panel.cursor_identity()
if panel.rowsPage~=panel.page then return nil end
if panel.row_identity==nil or type(panel.rows)~="table"then
return nil
end
return panel.row_identity(panel.rows[panel.cursor])
end
function panel.remember()
if panel.page==nil then return end
bz(panel.page)
if panel.scroll==0 and panel.cursor<=1 then
panel.memory[panel.page]=nil
return
end
panel.memory[panel.page]={scroll=panel.scroll,cursor=panel.cursor,
key=panel.cursor_identity()}
end
function panel.page_for_tab(key)
local cv=panel.tabPage[key]
if az(cv)and panel.tab_of(cv)==key then
return cv
end
for _,tab in ipairs(panel.TABS)do
if tab.key==key then return tab.page end
end
return panel.TABS[1].page
end
panel.ROUND_TAB="race"
function panel.round_tab_only()
return OF.groups.in_mode()or OF.groups.in_run()
end
function panel.tab_is_open(key)
if panel.forge_only()then return key==panel.FORGE_TAB end
if not panel.round_tab_only()then return true end
return key==panel.ROUND_TAB
end
panel.FORGE_TAB="room"
panel.FORGE_PAGE="forge"
function panel.forge_only()
local forge=OF.forge
if forge==nil or forge.open~=true then return false end
return not panel.round_tab_only()
end
function panel.forge_page(page)
local kl=0
local at=page
while at~=nil and kl<8 do
if at==panel.FORGE_PAGE then return true end
local pA=panel.PAGES~=nil and panel.PAGES[at]or nil
if pA==nil then return false end
at=pA.up
kl=kl+1
end
if panel.TRAVEL_PAGES~=nil and panel.TRAVEL_PAGES[page]and panel.travelFrom~=nil then
return true
end
return false
end
function panel.page_is_open(page)
if panel.forge_only()then return panel.forge_page(page)end
return panel.tab_is_open(panel.tab_of(page))
end
panel.travelFrom=nil
panel.TRAVEL_PAGES={groups=true,levels=true,music=true,weapons=true}
panel.history={}
panel.HISTORY_DEEPEST=32
function panel.history_spot()
local lz,jm={},tostring(panel.page).."\31"
for key,pU in pairs(panel.folded or{})do
if string.sub(key,1,#jm)==jm then lz[key]=pU end
end
local page=panel.page=="main"and"players"or panel.page
return{page=page,scroll=panel.scroll,cursor=panel.cursor,
key=panel.cursor_identity(),folds=lz}
end
function panel.history_take(page)
local h=panel.history
for i=#h,1,-1 do
if h[i].page==page then
local pV=h[i]
for j=#h,i,-1 do h[j]=nil end
return pV
end
end
local pB=panel.PAGES~=nil and panel.PAGES[panel.page]or nil
if panel.pressing and pB~=nil and pB.up==page and#h>0 then return table.remove(h)end
return nil
end
function panel.history_push()
local h=panel.history
h[#h+1]=panel.history_spot()
while#h>panel.HISTORY_DEEPEST do table.remove(h,1)end
end
function panel.history_clear()
panel.history={}
end
local function go(page,pC)
local eM=nil
if pC~="tab"and panel.open and panel.page~=nil and page~=panel.page then
eM=panel.history_take(page)
if eM~=nil then
page=eM.page
elseif pC~="back"and az(panel.page)then
panel.history_push()
end
end
if panel.travelFrom~=nil and not panel.TRAVEL_PAGES[page]then panel.travelFrom=nil end
if az(page)and not panel.page_is_open(page)then
return
end
panel.slider_let_go()
panel.remember()
panel.page=page
bz(page)
panel.mark_arrival()
if not panel.open and az(page)then panel.lastPage=page end
panel.foldAsk=page
if eM~=nil then
local jn=tostring(page).."\31"
for key in pairs(panel.folded)do
if string.sub(key,1,#jn)==jn then panel.folded[key]=nil end
end
for key,pW in pairs(eM.folds or{})do panel.folded[key]=pW end
panel.foldSeen[page]=true
panel.foldAsk=false
end
local was=eM or panel.memory[page]
panel.scroll=was~=nil and was.scroll or 0
panel.cursor=was~=nil and was.cursor or 1
panel.confirm=nil
if panel.landed~=nil and panel.landed.page~=page then
panel.landed=nil
end
panel.putBackSaid=nil
if panel.forget_active~=nil then panel.forget_active()end
if page=="search"and panel.refresh_search~=nil then panel.refresh_search()end
if panel.rebuild~=nil then panel.rebuild()end
if was~=nil and was.key~=nil and panel.keep_cursor_on~=nil then
panel.keep_cursor_on(was.key)
end
if was==nil and panel.rest_cursor~=nil then panel.rest_cursor()end
end
panel.go=go
panel.backPage=nil
function panel.remember_before_round()
local page=panel.page
if not az(page)then return end
if page=="speedrun"or panel.tab_of(page)==panel.ROUND_TAB then return end
panel.remember()
panel.backPage=page
end
function panel.restore_after_round()
local page=panel.backPage
panel.backPage=nil
if not az(page)then return end
if not panel.page_is_open(page)then return end
panel.history_clear()
go(page,"back")
end
function panel.with_confirm(built,key)
if built==nil or built.action==nil then return built end
local jo=built.action
built.danger=true
if panel.confirm~=nil and panel.confirm.key==key then
built.confirming=built.text
built.text=OF.hud.confirm_text(built.text)
built.r,built.g,built.b=OF.hud.CONFIRM_INK[1],OF.hud.CONFIRM_INK[2],OF.hud.CONFIRM_INK[3]
built.action=function()
panel.confirm=nil
jo()
end
return built
end
built.action=function()panel.confirm={key=key,timer=0}end
built.confirmedAction=jo
return built
end
local function ap(key,text,r,g,b,m6)
return panel.with_confirm(row(text,r,g,b,m6),key)
end
do
panel.pop=nil
panel.POP_LINES=9
panel.popPlaces={}
local function a3(it)
return it~=nil and(it.action~=nil or it.altAction~=nil)
end
panel.pop_can=a3
local function jp(it)
return it~=nil and(it.altAction~=nil or it.popKeeps==true or it.keepConfirm==true
or panel.row_ticks(it))
end
function panel.pop_open(title,items,at,iv)
if type(items)~="table"then return false end
local first=nil
for i,it in ipairs(items)do
if a3(it)and first==nil then first=i end
end
if first==nil then return false end
local m7=iv~=nil and panel.popPlaces[tostring(panel.page).."\31"..tostring(iv)]or nil
if at==nil and m7~=nil then
for i,it in ipairs(items)do
if a3(it)and panel.row_identity(it)==m7 then first=i break end
end
end
if at~=nil and a3(items[at])then first=at end
panel.pop={title=title,items=items,at=first,page=panel.page,shown=first,top=0,
lines=panel.POP_LINES,rowId=iv,stick=0}
panel.pop_show(first)
OF.sounds.ui("open",OF.sounds.PICK)
return true
end
function panel.card_row(under)
local qL=panel.pop
if qL~=nil and qL.page==panel.page and type(qL.items)=="table"then
local it=qL.items[qL.at]
if it~=nil then return it end
end
return under
end
function panel.pop_close(oZ)
if panel.pop==nil then return false end
panel.pop=nil
if not oZ then OF.sounds.ui("back",OF.sounds.BACK)end
return true
end
function panel.pop_show(i)
local o_=panel.pop
if o_==nil or i==nil then return end
local lines=math.max(1,o_.lines or panel.POP_LINES)
if i<=o_.top then o_.top=i-1 end
if i>o_.top+lines then o_.top=i-lines end
o_.top=math.max(0,math.min(o_.top,math.max(0,#o_.items-lines)))
end
function panel.pop_step(step)
local qJ=panel.pop
if qJ==nil or step==0 then return false end
local n=#qJ.items
local at=qJ.at
for _=1,n do
at=((at-1+step)%n)+1
if a3(qJ.items[at])then
if at~=qJ.at then
qJ.at=at
panel.pop_show(at)
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
return false
end
end
return false
end
function panel.pop_scroll(by)
local oS=panel.pop
if oS==nil or by==0 then return false end
local lines=math.max(1,oS.lines or panel.POP_LINES)
local most=math.max(0,#oS.items-lines)
local top=math.max(0,math.min(most,oS.top+by))
if top==oS.top then return false end
oS.top=top
if oS.at<=top or oS.at>top+lines then
local from,to,dir=top+1,top+lines,1
if by<0 then from,to,dir=top+lines,top+1,-1 end
for i=from,to,dir do
if a3(oS.items[i])then oS.at=i break end
end
end
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
function panel.pop_choose(i,mine)
local kg=panel.pop
if kg==nil then return false end
local at=i or kg.at
local it=kg.items[at]
local fn=it~=nil and(mine and it.altAction
or(it.action~=nil and not it.keepConfirm and it.confirmedAction or it.action))or nil
if fn==nil then
OF.sounds.ui("error",OF.sounds.DENIED)
return false
end
local keep=jp(it)
if kg.rowId~=nil then
panel.popPlaces[tostring(kg.page).."\31"..tostring(kg.rowId)]=panel.row_identity(it)
end
if not keep then panel.pop=nil end
if OF.util.asks(OF.shortcuts,"used")then OF.shortcuts.used(panel.page,it)end
panel.popItem=it
local ok,qM=pcall(panel.run,fn,mine==true and it.altMine==true)
panel.popItem=nil
if not ok then error(qM,0)end
if keep and panel.pop==kg then
kg.at=at
if kg.rowId~=nil and type(panel.rebuild)=="function"then
pcall(panel.rebuild)
for _,r in ipairs(panel.rows or{})do
if type(r.pop)=="table"and panel.row_identity(r)==kg.rowId then
kg.items=r.pop
break
end
end
end
if kg.items[kg.at]==nil then kg.at=math.max(1,#kg.items)end
panel.pop_show(kg.at)
end
return true
end
function panel.pop_input(m,da,gh)
if panel.pop==nil then return false end
local o0=panel.pop
if o0.page~=panel.page or not panel.open then
panel.pop=nil
return false
end
local move=0
if gh(D_JPAD)then move=1 elseif gh(U_JPAD)then move=-1 end
if move==0 and m~=nil and OF.util.asks(OF.input,"stick_step")then
move=OF.input.stick_step(m)or 0
end
if move~=0 then panel.pop_step(move)end
local y=m~=nil and m.controller~=nil and tonumber(m.controller.extStickY)or 0
local km=OF.input~=nil and OF.input.DEVICE_DEAD or 24
if math.abs(y)<=km then
o0.stick=0
else
local m8=OF.util.clamp((math.abs(y)-km)/(80-km),0,1)
local rate=panel.STICK_SCROLL_SLOW+(panel.STICK_SCROLL_FAST-panel.STICK_SCROLL_SLOW)*m8*m8
o0.stick=(o0.stick or 0)+(y>0 and-rate or rate)
local whole=o0.stick>=0 and math.floor(o0.stick)or-math.floor(-o0.stick)
if whole~=0 then
o0.stick=o0.stick-whole
panel.pop_scroll(whole)
end
end
if da(A_BUTTON)then
panel.pop_choose()
elseif da(Z_TRIG)then
panel.pop_choose(nil,true)
elseif da(B_BUTTON)then
panel.pop_close()
elseif da(START_BUTTON)then
panel.pop=nil
panel.close()
end
return true
end
function panel.pop_row(text,items,r,g,b)
local open=nil
for _,it in ipairs(items)do
if a3(it)then open=true end
end
if open==nil then return items[1]end
local list={}
for _,it in ipairs(items)do
if it~=nil then table.insert(list,it)end
end
local built
built=row(text,r or 255,g or 255,b or 255,function()
panel.pop_open(text,list,nil,panel.row_identity(built))
end)
built.pop=list
return built
end
function panel.with_choices(rows)
local out={}
for _,r in ipairs(rows or{})do
out[#out+1]=r
if type(r)=="table"and type(r.pop)=="table"then
for _,it in ipairs(r.pop)do out[#out+1]=it end
end
end
return out
end
function panel.pop_item_of(rows,id,same)
if type(rows)~="table"or id==nil or id==""then return nil end
same=same or panel.row_identity
for index,r in ipairs(rows)do
if type(r)=="table"and type(r.pop)=="table"then
for k,it in ipairs(r.pop)do
if same(it)==id then return r,index,it,k end
end
end
end
return nil
end
function panel.pop_land(rows,id,same)
local r,index,_,k=panel.pop_item_of(rows,id,same)
if r==nil then return false end
panel.cursor=index
panel.pop_open(r.text,r.pop,k,panel.row_identity(r))
return true
end
local function cP(text)
local iw={}
for _=1,2 do
local mark,rest=string.match(text,"^%[([xX%s%-])%]%s*(.*)$")
if mark==nil then break end
iw[#iw+1]=(mark=="x"or mark=="X")and true or(mark=="-"and"some"or false)
text=rest
end
return iw,text
end
panel.pop_boxes=cP
local a9={rowH=50,pad=14,band=8,kick=40,box=30,rim=2}
panel.POP_G=a9
local eN=0.5
panel.POP_DIM=eN
local ft=0.75
panel.POP_QUIET=ft
local jq={n=0}
local aV={}
local function mk(C,sw,sh,fW)
local n=0
aV[1]=0
n=1
for k=1,fW.n do
local h=fW[k]
n=n+1 aV[n]=math.max(0,math.min(sh,h[2]))
n=n+1 aV[n]=math.max(0,math.min(sh,h[4]))
end
n=n+1 aV[n]=sh
for k=n+1,#aV do aV[k]=nil end
table.sort(aV)
for i=1,n-1 do
local y0,y1=aV[i],aV[i+1]
if y1>y0 then
local pD=(y0+y1)/2
local from=0
while true do
local db,hT=nil,nil
for k=1,fW.n do
local h=fW[k]
if h[2]<=pD and h[4]>=pD and h[3]>from and(db==nil or h[1]<db)then
db,hT=h[1],h[3]
end
end
if db==nil then
if sw>from then C.rect(from,y0,sw-from,y1-y0,C.INK,eN)end
break
end
if db>from then C.rect(from,y0,db-from,y1-y0,C.INK,eN)end
from=math.max(from,hT)
end
end
end
end
function panel.pop_place()
local pX=panel.pop
local C=OF.edge
if pX==nil or C==nil then return nil end
local u,qN,qO=C.unit()
local ix,d8=a9.rowH*u,(a9.band+a9.kick+a9.pad)*u
local n=#pX.items
local EM=OF.edgemenu
local B=EM~=nil and type(EM.lit_box)=="function"and EM.lit_box()or nil
local L=OF.panelskin~=nil and OF.panelskin.last or nil
local floor=(L~=nil and L.footerY or qO)-8*u
local pY=(L~=nil and L.tabsY~=nil and(L.tabsY+70*u))or 8*u
local x,y,w,lines,dc
if B~=nil then
local m9=B.skew or 18*u
local seam=C.PARA_SEAM or 0
w=B.w-m9+seam
local fu=floor-(B.y+B.h)
local fv=B.y-pY
dc=fu>=fv
local room=dc and fu or fv
lines=math.floor((room-d8)/ix)
lines=math.max(1,math.min(n,panel.POP_LINES,lines))
local h=d8+lines*ix
x=dc and B.x or(B.x+m9-seam)
y=dc and(B.y+B.h)or(B.y-h)
else
lines=math.max(1,math.min(n,panel.POP_LINES))
w=math.min(760*u,qN-80*u)
x=(qN-w)/2
y=(qO-(d8+lines*ix))/2
dc=true
end
if pX.lines~=lines then
pX.lines=lines
panel.pop_show(pX.at)
end
pX.below,pX.anchor=dc,B
return x,y,w,d8+lines*ix,u
end
function panel.pop_clock()
return tonumber(OF.util.optional("get_global_timer",0))or 0
end
panel.POP_GLIDE=3
local function d9(rG)
local fX=nil
for _,r in ipairs(panel.rows or{})do
if type(r.pop)=="table"and(r.pop==rG.items
or(rG.rowId~=nil and panel.row_identity(r)==rG.rowId))then
fX=r.right~=nil and string.lower(OF.util.plain(tostring(r.right)))or nil
break
end
end
local found,count=nil,0
for i,it in ipairs(rG.items)do
local iy,label=cP(OF.util.plain(tostring(it.text or"")))
local na=false
if#iy>=2 then
na=iy[1]==true
elseif#iy==0 and fX~=nil and fX~=""then
na=string.lower(label)==fX
end
if na then found,count=i,count+1 end
end
return count==1 and found or nil
end
panel.pop_set_of=d9
function panel.pop_render(cm,ea,hU,gi,moved)
local b_=panel.pop
if b_==nil then return end
if b_.page~=panel.page or not panel.open then
panel.pop=nil
return
end
local C=OF.edge
if C==nil then return end
local x,y,w,h,u=panel.pop_place()
if x==nil then return end
local gj,pad,band,fY=a9.rowH*u,a9.pad*u,a9.band*u,a9.kick*u
local B=b_.anchor
C.begin(1,u)
local _,rK,rL=C.unit()
local ah=jq
ah.n=0
if B~=nil then
local pE=8*u
ah.n=1
ah[1]=ah[1]or{}
ah[1][1],ah[1][2],ah[1][3],ah[1][4]=B.x-pE,B.y,B.x+B.w+pE,B.y+B.h
end
local EL=OF.edgemenu~=nil and OF.edgemenu.last or nil
if EL~=nil and EL.cardX~=nil and EL.cardY~=nil and EL.cardW~=nil and EL.cardH~=nil then
ah.n=ah.n+1
local k=ah.n
ah[k]=ah[k]or{}
ah[k][1],ah[k][2]=EL.cardX,EL.cardY
ah[k][3],ah[k][4]=EL.cardX+EL.cardW,EL.cardY+EL.cardH
end
if EL~=nil and EL.footX~=nil and EL.footY~=nil and EL.footW~=nil and EL.footH~=nil then
ah.n=ah.n+1
local k=ah.n
ah[k]=ah[k]or{}
ah[k][1],ah[k][2]=EL.footX,EL.footY
ah[k][3],ah[k][4]=EL.footX+EL.footW,EL.footY+EL.footH
end
mk(C,rK,rL,ah)
local t=math.max(1,math.floor(a9.rim*u+0.5))
C.rect(x,y,w,h,C.INK,1)
C.rect(x,y,w,t,C.ACC,1)
C.rect(x,y+h-t,w,t,C.ACC,1)
C.rect(x,y+t,t,h-2*t,C.ACC,1)
C.rect(x+w-t,y+t,t,h-2*t,C.ACC,1)
local pZ=string.upper(OF.util.name_safe(tostring(b_.title or"")))
local EG=OF.edgemenu~=nil and OF.edgemenu.G or nil
local o1=x+24*u
if B~=nil and EG~=nil and EG.text~=nil then o1=math.max(o1,EG.text*u)end
C.text_cap(C.fit(pZ,0.36*u,x+w-36*u-o1),o1,y+band+fY/2+2*u,0.36*u,
C.ACC,1)
local inside=cm>=x and cm<=x+w and ea>=y and ea<=y+h
local lA=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
if inside and lA~=0 then panel.pop_scroll(lA>0 and-1 or 1)end
local lines=b_.lines
local more=#b_.items>lines
local eb=x+20*u
local iz=w-40*u-(more and 8*u or 0)
local kn,dT=nil,false
local p_=OF.edgemenu~=nil and OF.edgemenu.G or nil
local nb=((p_~=nil and p_.tick)or 22)*u
local fZ=((p_~=nil and p_.box)or a9.box)*u
local iA=eb+24*u
if B~=nil and p_~=nil and p_.text~=nil then iA=math.max(iA,p_.text*u)end
local rh=gj-10*u
if b_.setFor~=b_.items then b_.setFor,b_.setAt=b_.items,d9(b_)end
local eO=b_.at-b_.top
local ec=nil
if eO>=1 and eO<=lines then
local to=y+band+fY+(eO-1)*gj
local now=panel.pop_clock()
local calm=OF.hud~=nil and type(OF.hud.calm)=="function"and OF.hud.calm()==true
if b_.glideTo==nil or b_.glideTop~=b_.top or calm then
b_.glideFrom=nil
elseif to~=b_.glideTo then
b_.glideFrom,b_.glideAt=b_.plateY or b_.glideTo,now
end
b_.glideTo,b_.glideTop=to,b_.top
ec=to
if b_.glideFrom~=nil then
local k=C.out_cubic((now-b_.glideAt)/panel.POP_GLIDE)
if k<1 then ec=b_.glideFrom+(to-b_.glideFrom)*k else b_.glideFrom=nil end
end
b_.plateY=ec
C.lit(eb,ec,iz,rh,14*u,1)
end
for line=1,lines do
local i=b_.top+line
local it=b_.items[i]
if it==nil then break end
local ry=y+band+fY+(line-1)*gj
local lB=cm>=eb and cm<=eb+iz and ea>=ry and ea<ry+gj
local can=a3(it)
if lB and moved and can and b_.at~=i then
b_.at=i
OF.sounds.ui("move",OF.sounds.MOVE)
end
local on=i==b_.at
local lC=ry+rh/2
local f_,label=cP(OF.util.plain(tostring(it.text or"")))
local ml=iA
if i==b_.setAt then
local qP=math.floor(rh*0.5+0.5)
C.rect(math.floor(ml-14*u+0.5),math.floor(lC-qP/2+0.5),math.max(2,math.floor(4*u+0.5)),
qP,C.ACC,1)
end
local f0={}
for k,lD in ipairs(f_)do
local p0=ml+(k-1)*fZ
C.tick(p0,lC-nb/2,nb,lD==true,can and 1 or 0.4)
if lD=="some"then C.rect(p0+nb*0.25,lC-1.5*u,nb*0.5,3*u,C.ACC,1)end
f0[k]=p0
end
if#f_>0 then ml=ml+#f_*fZ+4*u end
if it.right~=nil and it.right~=""then
label=label.."   "..OF.util.plain(tostring(it.right))
end
label=OF.util.name_safe(label)
C.text_cap(C.fit(label,0.36*u,eb+iz-ml-20*u),ml,lC,0.36*u,
(not can)and C.MUTE or(on and C.ACC or C.PAPER),(can and not on)and ft or 1)
if lB and hU and can then
kn=i
if#f_>=2 and f0[2]~=nil and cm>=f0[2]-(fZ-nb)/2
and cm<f0[2]+fZ then
dT=true
elseif it.action==nil then
dT=true
end
end
end
if more then
local tx=x+w-10*u
local ty,th=y+band+fY,lines*gj-10*u
C.rect(tx,ty,4*u,th,C.TRACK,1)
local jr=math.max(18*u,th*lines/#b_.items)
local p1=math.max(1,#b_.items-lines)
C.rect(tx,ty+(th-jr)*(b_.top/p1),4*u,jr,C.ACC,1)
local qQ=x+w/2
if b_.top>0 then
C.rect(qQ-30*u,y+band+6*u,60*u,6*u,C.ACC,1)
end
if b_.top+lines<#b_.items then
C.rect(qQ-30*u,y+h-10*u,60*u,6*u,C.ACC,1)
end
end
C.finish()
if kn~=nil then
panel.pop_choose(kn,dT)
elseif gi or(hU and not inside)then
panel.pop_close()
end
end
end
function panel.page_reset_row(page,run,help)
local built=panel.with_confirm(row(OF.lang.t(panel.RESET_ROW),255,80,80,function()
OF.util.report(run())
panel.mark_dirty()
end),"pagereset\31"..tostring(page))
built.key="pagereset"
built.pageReset=page
built.resetRun=run
return G(built,help or OF.lang.t("the whole page back to its defaults, and your "
.."own boxes here off - everybody else keeps their own"))
end
local function T(mm,key,text,r,g,b,js)
local built=N(mm,text,r,g,b,js)
if built.action==nil then return built end
local fw=ap(key,text,r,g,b,js)
fw.feature=built.feature
return fw
end
local function R()
local built=G(row(OF.lang.t("< Back"),180,180,180,
function()panel.back()end),
OF.lang.t("up to the page this one opened from"))
built.outside=true
built.exit=true
return built
end
panel.selection=panel.selection or{}
function panel.enrol_forgetting()
if panel.forgetting then return true end
if not OF.util.asks(OF.util,"on_forget_seat")then return false end
panel.forgetting=OF.util.on_forget_seat("the panel's ticked set",function(ed)
if panel.cohostsTold~=nil then panel.cohostsTold[ed]=nil end
local bl=network_global_index_from_local(ed)
if bl==nil then return end
if panel.selection[bl]~=nil then
panel.selection[bl]=nil
panel.dirty=true
end
if panel.selected==bl then
panel.selected=-1
panel.dirty=true
end
end)
return panel.forgetting
end
function panel.selection_list()
local list={}
for dD,on in pairs(panel.selection)do
if on and OF.util.local_from_global(dD)~=nil then
table.insert(list,dD)
end
end
table.sort(list)
return list
end
function panel.selection_count()
return#panel.selection_list()
end
function panel.selection_toggle(b7)
panel.enrol_forgetting()
if panel.selection[b7]then
panel.selection[b7]=nil
else
panel.selection[b7]=true
end
panel.dirty=true
end
function panel.selection_clear()
panel.selection={}
panel.dirty=true
end
local function ee()
local names={}
for _,hy in ipairs(panel.selection_list())do
local qR=OF.util.local_from_global(hy)
if qR~=nil then table.insert(names,gNetworkPlayers[qR].name)end
end
return table.concat(names,", ")
end
function panel.selection_out_of_reach()
local names={}
local me=network_global_index_from_local(0)
for _,dE in ipairs(panel.selection_list())do
if dE~=me then
local p2=OF.util.local_from_global(dE)
local may=OF.util.may_act_on(0,p2)
if not may then
local qS=p2~=nil and gNetworkPlayers[p2]or nil
table.insert(names,qS~=nil and qS.name or"?")
end
end
end
return names
end
function panel.selection_only_other(ef)
if ef==nil then return nil end
local list=panel.selection_list()
if#list~=1 then return nil end
local mine=network_global_index_from_local(ef)
if list[1]==mine then return nil end
return list[1]
end
local function ko()
local all={}
for _,entry in ipairs(OF.util.connected_players())do
table.insert(all,network_global_index_from_local(entry.localIndex))
end
return all
end
local function nc()
local list={}
local me=network_global_index_from_local(0)
for _,entry in ipairs(OF.util.connected_players())do
local dF=network_global_index_from_local(entry.localIndex)
if dF~=me then table.insert(list,dF)end
end
return list
end
local function am(mode)
local list
if mode=="selected"then list=panel.selection_list()
elseif mode=="everyone"then list=ko()
elseif mode=="others"then list=nc()
elseif mode=="player"then list={panel.selected}
else return{network_global_index_from_local(0)}end
list=OF.groups.out_of_reach(list)
return list
end
local b0={
self=OF.lang.t("just me"),
player=OF.lang.t("that player"),
selected=OF.lang.t("the ticked"),
others=OF.lang.t("everybody but me"),
everyone=OF.lang.t("everybody"),
}
function panel.aim_name(mode)
return b0[mode]or b0.self
end
function panel.aim_label(mode)
local name=panel.aim_name(mode)
if mode=="player"then
local p3=OF.util.local_from_global(panel.selected)
if p3~=nil and gNetworkPlayers[p3]~=nil then
return OF.util.name_closed(gNetworkPlayers[p3].name)
end
return name
end
if mode~="selected"then return name end
local jt=panel.selection_count()
if jt==0 then return name..OF.lang.t(" (none yet)")end
return name..OF.lang.fill(" (@)",jt)
end
function panel.aim_refusal(mode)
if mode==nil then mode=panel.aimed_at()end
if mode=="player"then
if OF.util.local_from_global(panel.selected)~=nil then return nil end
return OF.lang.t("That player has left. Press Aimed at to pick somebody else.")
end
if mode~="selected"then return nil end
if panel.selection_count()>0 then return nil end
return OF.lang.t("Nothing is ticked. Tick names on the Players list first.")
end
function panel.aim_check(mode)
if mode==nil then mode=panel.aimed_at()end
if mode=="player"then
local refusal=panel.aim_refusal(mode)
if refusal~=nil then return false,refusal end
return true,nil
end
if mode~="selected"then return true,nil end
local refusal=panel.aim_refusal(mode)
if refusal~=nil then return false,refusal end
local out=panel.selection_out_of_reach()
if#out==0 then return true,nil end
return#out<panel.selection_count(),
OF.lang.fill("Not @ - your rank cannot act on them.",
table.concat(out,", "))
end
local bs={"self","player","selected","others","everyone"}
panel.AIM_STOPS=bs
function panel.aimed_at()
local pF=panel.aim or"self"
if b0[pF]==nil then return"self"end
return pF
end
function panel.aim_at(mode)
if b0[mode]==nil then mode="self"end
panel.aim=mode
return true
end
function panel.open_aimed(page,mode)
panel.aim_at(mode)
go(page)
end
local function eP(mode)
for _,hz in ipairs(am(mode))do
if OF.util.local_from_global(hz)~=nil then return true end
end
return false
end
function panel.next_aim()
local at,here=1,panel.aimed_at()
for index,mode in ipairs(bs)do
if mode==here then at=index end
end
for step=1,#bs do
local mode=bs[(at+step-1)%#bs+1]
if mode=="self"or mode=="everyone"or mode=="selected"then
return mode
end
if eP(mode)then return mode end
end
return"self"
end
local function gk(gl,ju)
if OF.util.asks(OF.util,"level_name")then
local ok,name=pcall(OF.util.level_name,gl,ju)
if ok and type(name)=="string"and name~=""then return name end
end
return OF.lang.fill("level @",tostring(gl or"?"))
end
panel.where_of=gk
function panel.row_width(text,scale)
local face,H=panel.drawFont,OF.hud
if face==nil or type(text)~="string"or H==nil or type(H.text_size_in)~="function"
or djui_hud_get_font==nil or djui_hud_get_font()~=face then
return OF.util.width(text,scale)
end
return(H.text_size_in(face,text,scale))
end
local mn={face="board",scale=ai}
local function eQ(entry)
local tier=OF.ranks.get(entry.localIndex)
local tag=OF.perms.tier_label(tier)
local text=OF.util.name_safe(entry.np.name or"")
if text~=OF.util.plain(text)then text=text.."\\".."#".."\\"end
local who=OF.charselect~=nil and OF.charselect.suffix or nil
if who~=nil then text=text..(who(entry.localIndex)or"")end
local flags=""
if OF.mute.is_muted(entry.localIndex)then flags=flags.." (muted)"end
if OF.jail.is_jailed(entry.localIndex)then
local sentence=OF.jail.sentence_of(entry.localIndex)
flags=flags.." ("..(sentence and sentence.short or"jailed")..")"
end
if OF.speedrun.is_excluded(entry.localIndex)then flags=flags.." (sitting out)"end
if OF.util.asks(OF.spectate,"is_spectating")
and OF.spectate.is_spectating(entry.localIndex)then
flags=flags.." (watching)"
end
if OF.idle.is_idle(entry.localIndex)then flags=flags.." (away)"end
if OF.util.asks(OF.charselect,"in_menu")
and OF.charselect.in_menu(entry.localIndex)then
flags=flags.." (in the menu)"
end
if OF.util.asks(OF.costumes,"model_for")
and OF.costumes.model_for(entry.localIndex)~=nil then
local nd=OF.costumes.name_worn(entry.localIndex)
if nd~=nil then flags=flags.." ("..nd..")"end
end
if OF.util.is_host()and OF.notes.has(entry.localIndex)then flags=flags.." *"end
return text..flags,tag
end
local function bS(entry)
if OF.groups.secret_from_me(entry.localIndex)then
return OF.lang.t("in a hide round")
end
return gk(entry.np.currLevelNum,entry.np.currAreaIndex)
end
panel.player_where=bS
function panel.fold_travel_rows(rows)
local rH=panel.text_is
rows=panel.pop_gather(rows,{
rH(OF.lang.t("Go somewhere...")),
rH(OF.lang.t("Take everybody somewhere...")),
},OF.lang.t("Go to a level..."),OF.lang.t("you alone, or the whole lobby, to a level you pick next"))
rows=panel.pop_gather(rows,{
rH(OF.lang.t("Gather everybody to me")),
rH(OF.lang.t("Gather everybody to a player...")),
},OF.lang.t("Gather everybody..."),OF.lang.t("the whole lobby to where you stand, or to somebody you pick"))
local out,tiles,pG,eR={},{},nil,false
for _,r in ipairs(rows)do
if r.heading==true then
eR=OF.util.plain(tostring(r.text))==OF.lang.t("The Tiles")
if not eR then out[#out+1]=r end
elseif eR then
tiles[#tiles+1]=r
else
out[#out+1]=r
end
end
if#tiles==0 then return rows end
local bT=G(panel.pop_row(OF.lang.t("The Tiles..."),tiles),
OF.lang.t("the four grounds and the plain floor, each one moves you alone"))
local bU,fx={},false
for _,r in ipairs(out)do
if bT~=nil and fx and r.heading==true then
bU[#bU+1]=bT
bT=nil
end
if r.heading==true and OF.util.plain(tostring(r.text))==OF.lang.t("Where to next")then
fx=true
end
bU[#bU+1]=r
end
if bT~=nil then bU[#bU+1]=bT end
return bU
end
local function gm()
local rows={}
local me=network_global_index_from_local(0)
table.insert(rows,P(OF.lang.t("Where to next")))
table.insert(rows,G(N("teleport_self",OF.lang.t("Go somewhere..."),255,255,255,function()
panel.levelMode="self"
go("groups")
end),OF.lang.t("moves you alone; the lobby stays where it is")))
table.insert(rows,G(N("warp_lobby",OF.lang.t("Take everybody somewhere..."),255,255,255,function()
panel.levelMode="everyone"
go("groups")
end),OF.lang.t("takes the whole lobby to a level you pick next")))
table.insert(rows,G(panel.as_door(N("waypoint_use",
OF.lang.fill("Waypoints and doorways (@)",#OF.waypoints.list()),
255,255,255,function()go("waypoints")end)),
OF.lang.t("spots you have saved to send anybody to, and the Warp gun's two warps")))
if OF.util.asks(OF.palace,"build_page")then
table.insert(rows,G(panel.as_door(row(OF.lang.t("The Coin Palace..."),255,226,150,
function()go("palace")end)),
OF.lang.t("the hall of games: 16 of every arcade cabinet, tables, slots - you sit out of rounds inside")))
end
table.insert(rows,G(row(OF.lang.t("The Studio's walls and screen..."),
255,255,255,function()go("studio")end),
OF.lang.t("the colour of the walls and what is on your screen there")))
if OF.util.asks(OF.onlook,"travel_rows")then
for _,r in ipairs(OF.onlook.travel_rows(panel))do table.insert(rows,r)end
end
if OF.spectate.can_stop()then
table.insert(rows,G(row(OF.spectate.is_active()
and OF.lang.t("Stop spectating")or OF.lang.t("Stop spectating (give me my body back)"),
255,140,90,function()
OF.spectate.stop()
panel.close()
end),OF.lang.t("puts you back in your own body, wherever it was left")))
end
if OF.arena~=nil and type(OF.arena.TILES)=="table"and#OF.arena.TILES>0 then
table.insert(rows,P(OF.lang.t("The Tiles")))
for _,key in ipairs(OF.arena.TILES)do
local place=OF.arena.find(key)
if place~=nil then
local word=string.match(place.name or"",": (.+)$")or OF.lang.t("Plain")
table.insert(rows,G(N("teleport_self",word,255,255,255,function()
if type(place.level)~="number"then
OF.notify.show("That place is not installed on this machine.","warn",3)
return
end
local entry={level=place.level,area=place.area or 1,act=place.act or 1,
name=place.name,custom=true,key=place.key}
OF.net.warp_local(entry.level,entry.area,OF.util.destination_act(entry))
panel.close()
end),OF.lang.fill("@ - moves you alone",place.blurb or place.name)))
end
end
end
table.insert(rows,P(OF.lang.t("The whole lobby")))
table.insert(rows,G(panel.lock_gate("x.tpall",N("teleport_other",OF.lang.t("Gather everybody to me"),255,255,255,function()
local moved,why=OF.net.summon_everyone_to(me)
OF.net.report_move(moved>0,why,
OF.lang.fill("Summoned @ player(s).",moved))
end)),OF.lang.t("pulls the whole lobby to where you are standing")))
table.insert(rows,G(panel.lock_gate("x.tpall",N("teleport_other",OF.lang.t("Gather everybody to a player..."),255,255,255,function()
panel.pickMode="everyone"
go("pick")
end)),OF.lang.t("pulls the whole lobby to somebody you pick next")))
table.insert(rows,G(N("warp_lobby",OF.lang.t("Reload this map"),255,255,255,function()
OF.util.report(OF.net.reload_level())
end),OF.lang.t("starts this level again for everybody, from its opening")))
if OF.net.can_undo()then
table.insert(rows,G(N("warp_lobby",OF.lang.t("Undo the last warp"),255,255,255,function()
OF.net.report_move(OF.net.undo_warp())
panel.close()
end),OF.lang.t("sends the lobby back to the level it was in before the last one")))
end
local jv=panel.selection_count()
if jv>0 then
table.insert(rows,P(OF.lang.fill("The @ selected",jv)))
table.insert(rows,G(N("teleport_other",
OF.lang.t("Send them somewhere..."),120,255,120,function()
panel.levelMode="selected"
go("groups")
end),OF.lang.t("moves the ticked names to a level you pick next")))
table.insert(rows,G(N("teleport_other",
OF.lang.t("Gather them to me"),120,255,120,function()
local mo,refusal=panel.aim_check("selected")
if refusal~=nil then OF.util.report(false,refusal)end
if not mo then return end
local moved,why=
OF.net.summon_many(panel.selection_list(),me)
OF.net.report_move(moved>0,why,
OF.lang.fill("Summoned @ player(s).",moved))
end),OF.lang.t("pulls the ticked names to where you are standing")))
end
rows=panel.fold_travel_rows(rows)
return rows
end
local function iB()
local rows={}
table.insert(rows,G(row(OF.lang.t("What is different in this lobby..."),
255,220,120,function()go("active")end),
OF.lang.t("every setting and switch that is not what a fresh lobby has - for everybody to read")))
table.insert(rows,P(OF.lang.t("How the lobby plays")))
panel.rule_doors(rows)
table.insert(rows,P(OF.lang.t("What the lobby is like")))
table.insert(rows,G(
row(OF.lang.t("Twists..."),255,220,120,
function()go("chance")end),
"a shuffled world, a dealt hand, things that hunt you, and the level's own physics"))
table.insert(rows,G(O(panel.door_for_either("music","costume_self",
OF.lang.t("Music..."),
255,255,255,function()go("music")end),
OF.music.track_name(OF.music.lobby_track())),
OF.lang.t("what the whole lobby hears, and the playlist it is dealt from")))
table.insert(rows,G(panel.door_for_either("vision","costume_self",
OF.lang.t("Visuals - how the lobby looks..."),255,255,255,
function()go("vision")end),
OF.lang.t("the weather, the light, the shadows, and the looks this lobby is wearing")))
if OF.util.asks(OF.theme,"shape")then
table.insert(rows,G(O(panel.door_for_either("vision",
"costume_self",OF.lang.t("How players look..."),
255,255,255,function()go("shapes")end),
OF.lang.t(OF.theme.shape().name)),
"what you wear, the shape everybody is drawn as, and the name over their head"))
end
table.insert(rows,P(OF.lang.t("The level and the save file")))
table.insert(rows,G(panel.lock_gate("a.forge",N("spawn_object",
OF.forge.open and OF.lang.t("Forge: on...")or OF.lang.t("Forge - place things by hand..."),
255,255,255,function()go("forge")end)),
OF.lang.t("build in the level: blocks, enemies and props put where you stand")))
table.insert(rows,G(N("save_edit",
OF.lang.t("Save file editor - stars, keys, caps and doors..."),255,255,255,
function()go("save")end),
"the lobby's own progress file - the game keeps no backup of it"))
table.insert(rows,P(OF.lang.t("One player at a time")))
table.insert(rows,G(O(
N("cheats_self",OF.lang.t("Read-outs..."),255,255,255,
function()go("readouts")end),
OF.lang.fill("@ on",(OF.util.asks(OF.cheats,"page_count")
and OF.cheats.page_count("readouts")or 0)
+((OF.util.asks(OF.markers,"look")and OF.markers.look("radar"))
and 1 or 0))),
OF.lang.t("speed, time, where you are, and what the machine is doing underneath")))
table.insert(rows,G(N("powerup_self",OF.lang.t("Powerups..."),
255,255,255,function()go("powerups")end),
OF.lang.t("caps, coins, a star - the page asks who they go to")))
if OF.util.asks(OF.camera,"build_page")then
table.insert(rows,G(
row(OF.util.asks(OF.camera,"active")and OF.camera.active()
and OF.lang.t("Photo mode: on...")
or OF.lang.t("Photo mode - fly the camera..."),
255,255,255,function()go("camera")end),
OF.lang.t("your camera off your Mario, the HUD away, and a move it can fly")))
end
if OF.util.asks(OF.spray,"build_page")and panel.PAGES~=nil
and panel.PAGES.spray~=nil and OF.modifiers~=nil then
local on=(OF.modifiers.active()["spray"]or 0)>0
table.insert(rows,G(O(row(
on and OF.lang.t("Spray paint: on...")or OF.lang.t("Spray paint..."),
255,on and 200 or 255,on and 120 or 255,
function()go("spray")end),
OF.util.asks(OF.spray,"note")and OF.spray.note()or""),
OF.lang.t("your mark in your colour where you aim, and your pattern")))
end
return rows
end
function panel.build_collision()
local rows={
panel.label_row(OF.lang.t("These reach everybody at once."))}
table.insert(rows,panel.with_help(panel.gated_row("rules",
OF.lang.t(panel.RESET_ROW),255,140,90,
function()
if OF.util.asks(OF.rules,"reset_home")then
OF.util.report(OF.rules.reset_home("collision"))
end
end),
OF.lang.t("every setting on this page back to how the game ships, for everybody")))
for _,r in ipairs(OF.util.asks(OF.rules,"rows_for")
and OF.rules.rows_for(panel,"collision",true)or{})do
table.insert(rows,r)
end
for _,key in ipairs({"wallboost","rubberwalls"})do
local entry=OF.modifiers~=nil and OF.modifiers.BY_KEY~=nil
and OF.modifiers.BY_KEY[key]or nil
if entry~=nil and OF.util.asks(OF.modifiers,"two_box_row")then
table.insert(rows,OF.modifiers.two_box_row(panel,entry))
end
end
table.insert(rows,panel.back_row())
return rows
end
function panel.world_changed_text()
local n=0
local mods=OF.modifiers
if OF.util.asks(OF.warp,"is_on")and OF.warp.is_on()then n=n+1 end
if mods~=nil and type(mods.level)=="function"then
if(mods.level("gravityswap")or 0)>0 or(mods.level("autograv")or 0)>0
or(mods.level("lowgrav")or 0)>0 then n=n+1 end
if(mods.level("wallboost")or 0)>0 or(mods.level("rubberwalls")or 0)>0 then n=n+1 end
end
if OF.util.asks(mods,"count_on_home")and(mods.count_on_home("ground")or 0)>0 then n=n+1 end
if n==0 then return""end
return OF.lang.fill("@ changed",n)
end
function panel.build_world()
local folded,gn={},{}
local function fold(heading,help,built,kp)
for _,r in ipairs(built or{})do
if r.pageReset~=nil and r.resetRun~=nil then table.insert(gn,r.resetRun)end
end
panel.fold_rows(folded,heading,help,built,true,kp)
end
if OF.util.asks(OF.warp,"build_page")then
fold("Size","the whole level, or one axis of it, grown or shrunk while everybody plays",
OF.warp.build_page(panel),true)
end
if OF.util.asks(OF.gravity,"build_page")then
fold("Gravity","how hard everybody falls, and Gravity Swap - walls and ceilings to walk on",
OF.gravity.build_page(panel))
end
if OF.util.asks(OF.modifiers,"build_rows")then
fold("Ground","how slippery the floor is, what a step sounds like, and floors that bounce you",
panel.build_ground())
end
local rows={}
if#gn>0 then
table.insert(rows,panel.page_reset_row("world",function()
local ok,kq=true,nil
for _,run in ipairs(gn)do
local one,o2=run()
if one==false then ok=false end
kq=kq or o2
end
return ok,kq
end,OF.lang.t("size, gravity and the ground back to their defaults, and your own boxes here off")))
end
table.insert(rows,panel.label_row(OF.lang.t("How the level itself behaves - for everybody at once.")))
if OF.util.asks(OF.rules,"rows_for")then
table.insert(rows,panel.with_help(
panel.row(OF.lang.t("Walls and edges..."),255,255,255,function()go("collision")end),
OF.lang.t("how solid the walls, floors, ceilings and the level's edges are - and walls that launch or bounce you")))
end
for _,r in ipairs(folded)do table.insert(rows,r)end
table.insert(rows,panel.back_row())
return rows
end
local function a4(p4,kr,lE)
return function()
local lobby=true
if OF.util.asks(OF.modifiers,"reset_home")then lobby=OF.modifiers.reset_home(p4)end
if OF.util.asks(OF.rules,"reset_page")then OF.rules.reset_page(kr)end
if lE~=nil then lobby=(lE()~=false)and lobby end
if lobby then return true,"This page is back to its defaults, your own boxes off."end
return true,"Your own boxes on this page are off - the lobby's ask a higher rank."
end
end
function panel.home_cheats(rows,page)
if not OF.util.asks(OF.cheats,"home_rows")then return end
for _,r in ipairs(OF.cheats.home_rows(panel,page))do table.insert(rows,r)end
end
function panel.cheat_reset(page)
return function()
if not OF.util.asks(OF.cheats,"reset_keys")then return true end
return OF.cheats.reset_keys(OF.cheats.drawn_keys(page))
end
end
function panel.ground_reset()
return a4("ground","ground",panel.cheat_reset("ground"))
end
function panel.build_ground()
local rows={
panel.page_reset_row("ground",panel.ground_reset()),
panel.label_row(OF.lang.t("Every floor in the level at once. A ticks the lobby's box, Z yours."))}
for _,r in ipairs(OF.util.asks(OF.modifiers,"build_rows")
and OF.modifiers.build_rows(panel,"ground")or{})do
table.insert(rows,r)
end
panel.home_cheats(rows,"ground")
table.insert(rows,panel.back_row())
return rows
end
function panel.rule_doors(rows)
table.insert(rows,G(N("rules",OF.lang.t("How the game plays..."),255,255,255,
function()go("rules")end),
OF.lang.t("the game's own settings - stars, coins, doors and the courses")))
if OF.util.asks(OF.moves,"build_page")then
local moving=OF.util.asks(OF.moves,"anything_on")and OF.moves.anything_on()
if not moving and OF.util.asks(OF.modifiers,"count_on_home")then
moving=OF.modifiers.count_on_home("body")>0
end
table.insert(rows,G(O(row(
OF.lang.t("Moves..."),
255,255,255,function()go("moves")end),
moving and OF.lang.t("on")or""),
OF.lang.t("how everybody moves, the custom moves, the stick, and what a ground pound does")))
end
if OF.util.asks(OF.harsh,"build_page")then
table.insert(rows,G(O(
row(OF.lang.t("Difficulty - easier or harder..."),
255,255,255,function()go("harsh")end),
OF.util.asks(OF.harsh,"any_on")and OF.harsh.any_on()
and OF.lang.t("on")or""),
"easier: nothing kills you, the level leaves you be - harder: coins that kill, a level that restarts on the first scratch"))
end
if OF.util.asks(OF.enemies,"build_page")then
table.insert(rows,G(O(
N("speedrun",OF.lang.t("The course's own enemies..."),
255,255,255,function()go("enemies")end),
OF.util.asks(OF.enemies,"anything_on")and OF.enemies.anything_on()
and OF.lang.t("retuned")or""),
"how they dress, how hard they hit, and how much of the level's own cast is left"))
end
if panel.PAGES~=nil and panel.PAGES.world~=nil then
table.insert(rows,O(G(row(OF.lang.t("World physics..."),255,255,255,
function()go("world")end),
OF.lang.t("the level's size, its gravity, what the floor is and how solid the walls are")),
panel.world_changed_text()))
end
end
function panel.fold_rows(rows,heading,help,built,jw,ks)
table.insert(rows,G(P(OF.lang.t(heading)),help~=nil and OF.lang.t(help)or nil))
local ne=ks==true
for _,r in ipairs(built or{})do
if ne and r.heading==true then
ne=false
elseif r.exit==true then
elseif jw and r.pageReset~=nil then
elseif r.heading==true then
local sub=aU(r.text)
sub.help=r.help
table.insert(rows,sub)
else
table.insert(rows,r)
end
end
end
local function gp()
local rows={}
table.insert(rows,G(N("chaos",OF.lang.t("Randomizer..."),
255,220,120,function()go("rando")end),
OF.lang.t("a shuffled castle and a world drawn level by level, from rows you choose once")))
if OF.util.asks(OF.chaos,"build_page")then
local running=OF.util.asks(OF.chaos,"on")and OF.chaos.on()
table.insert(rows,O(G(N("chaos",
running and OF.lang.t("Chaos: on...")or OF.lang.t("Chaos..."),
255,running and 200 or 255,running and 120 or 255,
function()go("chaos")end),
OF.lang.t("the lobby deals itself something new on a clock, and never says what")),
running and OF.util.asks(OF.chaos,"label")and OF.chaos.label()or""))
end
if OF.util.asks(OF.modifiers,"build_demon_page")then
panel.fold_rows(rows,"Green Demon","a 1-UP that comes after everybody, and how it hunts",
OF.modifiers.build_demon_page(panel))
end
if OF.util.asks(OF.clones,"build_page")and OF.modifiers~=nil then
panel.fold_rows(rows,"Cosmic Clones","dark copies of you, and how they follow",
OF.clones.build_page(panel))
end
table.insert(rows,R())
return rows
end
local function du()
local nf=OF.theme.build_figure_page(panel)
local rows,gq={},false
local function fy()
table.insert(rows,G(P(OF.lang.t("What you wear")),
OF.lang.t("your costume, your hat and the pet at your heels - no rank is asked")))
table.insert(rows,G(O(
row(OF.lang.t("Costumes - be something else..."),255,255,255,
function()go("costumes")end),
OF.util.asks(OF.costumes,"name_worn")
and(OF.costumes.name_worn(0)or OF.lang.t("your own face"))or""),
OF.lang.t("what the lobby can be, and what you are")))
if OF.util.asks(OF.hats,"build_page")then
table.insert(rows,G(O(
row(OF.lang.t("Hats - wear something on your head..."),
255,255,255,function()go("hats")end),
OF.util.asks(OF.hats,"name_worn")
and(OF.hats.name_worn(0)or OF.lang.t("nothing"))or""),
OF.lang.t("what the lobby can wear, and what you have on")))
end
if OF.util.asks(OF.pets,"build_page")then
table.insert(rows,G(O(
row(OF.lang.t("Pets - a friend at your heels..."),
255,255,255,function()go("pets")end),
OF.util.asks(OF.pets,"name_of")
and(OF.pets.name_of(0)or OF.lang.t("nobody"))or""),
OF.lang.t("a creature that walks where you walk")))
end
end
table.insert(rows,panel.page_reset_row("shapes",panel.reset_shapes_page,OF.lang.t("the shape, the size, the name over a head and the rest of the page back to "
.."their defaults, your own boxes here off - everybody else keeps their own; what you wear is not touched")))
for _,r in ipairs(nf)do
if not gq and r.heading==true then
fy()
gq=true
end
table.insert(rows,r)
end
if not gq then
local exit=table.remove(rows)
fy()
table.insert(rows,exit)
end
return rows
end
function panel.reset_shapes_page()
local lobby=true
if OF.util.asks(OF.cheats,"reset_keys")then lobby=OF.cheats.reset_keys(OF.cheats.drawn_keys("shapes"))end
if OF.util.asks(OF.theme,"reset_shape")then lobby=OF.theme.reset_shape()~=false and lobby end
if OF.util.asks(OF.rules,"reset_page")then lobby=OF.rules.reset_page("look")~=false and lobby end
if OF.util.asks(OF.modifiers,"reset_home")then lobby=OF.modifiers.reset_home("shapes")and lobby end
lobby=lobby and OF.perms.can("vision")
if lobby then return true,"This page is back to its defaults, your own boxes off."end
return true,"Your own boxes on this page are off - the lobby's ask a higher rank."
end
local function gr()
local rows={
J(OF.lang.t("Each press puts one thing back. The red ones ask twice."))}
table.insert(rows,G(P(OF.lang.t("The lobby")),
"the whole lobby, one page or across pages, and what the host's save remembers"))
table.insert(rows,G(T("settings","freshroom",
OF.lang.t("Reset the lobby, keep what players chose"),255,200,120,
function()
OF.util.report(OF.fresh.run(true))
end),"every lobby setting on every page, every mode's settings, the round and queue, the Forge, the standings and every sentence - what somebody set for themselves stays; locks, ranks, permissions and the joiners' rank stay"))
table.insert(rows,G(T("settings","freshstart",
OF.lang.t("Reset everything"),255,200,120,function()
OF.util.report(OF.fresh.run())
end),"the lobby reset and everybody's own choices too, with everything the Forge built, its stars and the ground - locks, ranks, permissions and the joiners' rank stay as they are"))
table.insert(rows,G(T("settings","freshnoforge",
OF.lang.t("Reset everything but the Forge"),255,200,120,function()
OF.util.report(OF.fresh.run(false,true))
end),"the same as reset everything - the Forge's build, its stars, vehicles and enemies and the terrain stay, and so do locks, ranks, permissions and the joiners' rank"))
local cn=OF.lang.t("Reset the saved lobby settings")
local ba
if OF.util.is_host()then
ba=ap("keeproom",cn,255,200,120,function()
OF.util.report(OF.keep.reset_room())
end)
else
ba=J(cn.."   "..OF.lang.t("(host only)"))
ba.hostOnly=true
end
local gs=G(T("speedrun","modesettings",
OF.lang.t("Reset Game modes' settings"),255,200,120,function()
OF.util.report(OF.gamemodes.reset_all_mode_settings())
end),"every mode's choices, targets and map vote ticks back to how they ship")
table.insert(rows,G(ba,
"what the host's save brings back next time - the lobby's cheats, powerups, modifiers, colours, rules, moves, mode settings, music and page options - back to plain, now and on disk"))
if OF.util.asks(OF.fresh,"run_feature")and type(OF.fresh.FEATURE_RESETS)=="table"then
local f1,across={},{}
for _,f in ipairs(OF.fresh.FEATURE_RESETS)do
local id=f.id
local p5=f.said~=nil and OF.lang.t(f.said)or OF.lang.fill("Reset @",OF.lang.t(f.name))
local built=G(T("settings","freshpart"..id,
p5,255,200,120,function()
OF.util.report(OF.fresh.run_feature(id))
end),f.help)
table.insert(f.group=="across"and across or f1,built)
if id=="runs"then table.insert(f1,gs)end
end
if#f1>0 then
table.insert(rows,G(panel.with_tone(panel.pop_row(OF.lang.t("Reset one page..."),f1),
"danger"),"one page of the menu back, the lobby's and everybody's own - the rest of the lobby stays"))
end
if#across>0 then
table.insert(rows,G(panel.with_tone(panel.pop_row(OF.lang.t("Reset across pages..."),across),
"danger"),"every cheat, every modifier or every lobby rule wherever it is drawn, Gravity Swap, and what people wear"))
end
end
rows=panel.pop_gather(rows,{
panel.text_is(OF.lang.t("Reset the lobby, keep what players chose")),
panel.text_is(OF.lang.t("Reset everything")),
panel.text_is(OF.lang.t("Reset everything but the Forge")),
function(r)return r==ba end,
},OF.lang.t("Reset the lobby..."),OF.lang.t("keep what players chose, everything, everything but the Forge, or the saved settings"))
for _,r in ipairs(rows)do
if type(r.pop)=="table"and OF.util.plain(tostring(r.text))==OF.lang.t("Reset the lobby...")then
panel.with_tone(r,"danger")
end
end
if OF.util.asks(OF.forge,"clear_page")and panel.PAGES~=nil and panel.PAGES.forgeclearing~=nil then
table.insert(rows,G(P(OF.lang.t("The Forge")),
"what was built by hand, here and in every level"))
local gt=type(OF.forge.placed)=="table"and#OF.forge.placed or nil
table.insert(rows,O(G(panel.with_tone(N("spawn_object",
OF.lang.t("Forge clearing..."),255,200,140,function()go("forgeclearing")end),
"danger"),
OF.lang.t("by kind: yours, a player's, everybody's or the level's own - undo included")),
gt~=nil and tostring(gt)or""))
end
table.insert(rows,R())
return rows
end
function panel.brake_row()
local cQ=OF.util.asks(OF.fresh,"held_by_host")and OF.fresh.held_by_host()
local cR=cQ and OF.lang.t("Let the lobby go again")
or OF.lang.t("Freeze everything now - only you can act")
local dd
if OF.util.is_host()then
dd=aC("jail",cR,
cQ and 120 or 255,cQ and 255 or 200,cQ and 140 or 90,function()
OF.util.report(OF.fresh.toggle_hold(0))
end)
elseif OF.perms.is_cohost(0)then
dd=row(cR,
cQ and 120 or 255,cQ and 255 or 200,cQ and 140 or 90,
panel.ask_host(panel.BRAKE_ACTION,cQ and"off"or"on"))
else
dd=J(cR.."   "..OF.lang.t("(host only)"))
dd.hostOnly=true
end
if OF.util.is_host()then
return G(dd,"modifiers off, cheats off, nobody but you can do anything - Let the lobby go again lifts it")
end
return G(dd,"modifiers off, cheats off, nobody but the host can do anything - Let the lobby go again lifts it")
end
local function fP()
local rows={}
table.insert(rows,G(aC("settings",OF.lang.t("Permissions..."),
255,255,255,function()go("perms")end),
OF.lang.t("which rank each feature wants, one row per feature")))
table.insert(rows,G(N("ranks",
OF.lang.t("Promote or demote somebody..."),
255,255,255,function()go("permwho")end),
OF.lang.t("everybody in the lobby, what they hold, and one press to move it")))
table.insert(rows,G(aC("settings",
OF.lang.t("The rungs of the ladder..."),
255,255,255,function()go("permrungs")end),
OF.lang.t("how many ranks this lobby has, and what each one is called")))
table.insert(rows,G(panel.as_door(aC("ranks",
OF.lang.fill("Remembered ranks (@)",OF.ranks.remembered_count()),
255,255,255,function()go("remembered")end)),
OF.lang.t("who keeps a rank when they are not in the lobby")))
if OF.util.asks(OF.perms,"build_shields_page")then
table.insert(rows,G(N("ranks",
OF.lang.t("Who is protected..."),
255,255,255,function()go("permshield")end),
OF.lang.t("who a moderator may not act on, whatever rank they hold")))
end
table.insert(rows,R())
return rows
end
local function fQ()
local rows={}
if OF.util.asks(OF.ranks,"step_join_floor")then
local floor=OF.ranks.join_floor()
local p6=floor>OF.TIER.NORMAL and OF.perms.tier_name(floor)or"off"
local r=aC("ranks",OF.lang.t("Rank for new joiners"),255,255,255,
function()OF.util.report(OF.ranks.step_join_floor(1))end)
r.cycle=true
table.insert(rows,G(O(r,OF.lang.t(p6)),
OF.lang.t("every joiner without a rank you gave them by hand gets this one; a rank you set, crew or none, is never raised")))
end
table.insert(rows,G(O(
aC("jail",OF.lang.t("Action log..."),255,220,120,
function()go("actionlog")end,
function()
go("actionlog")
OF.util.report(OF.actionlog.ask_copy())
end),
tostring(OF.util.asks(OF.actionlog,"shown_count")and OF.actionlog.shown_count()or 0)),
"every action anybody took in this mod menu, with the name and the time"))
if OF.util.asks(OF.locks,"door")then
table.insert(rows,OF.locks.door(panel))
end
table.insert(rows,G(aC("settings",
OF.lang.t("Ranks and permissions..."),
255,255,255,function()go("rankhub")end),
OF.lang.t("which rank each feature wants, and who holds which rank: promote, rungs, protected, remembered")))
table.insert(rows,G(row(OF.lang.t("Reset..."),255,200,120,
function()go("resets")end),
"put the lobby, one page or the Forge back - every reset press in one place"))
table.insert(rows,G(N("settings",OF.lang.t("Moderation and logs..."),
255,255,255,function()go("order")end),
OF.lang.t("reports, quiet mode, mutes, warnings, bans, notes, the chat filter, the chat log, automatic actions and other mods")))
return rows
end
local function hA()
local rows={}
table.insert(rows,P(OF.lang.t("Keeping order")))
local bn=OF.util.asks(OF.recent,"report_count")
and OF.recent.report_count()or 0
table.insert(rows,G(O(
N("mute",OF.lang.t("Reports..."),
255,bn>0 and 200 or 255,bn>0 and 120 or 255,
function()go("reports")end),
bn>0 and tostring(bn)or""),
OF.lang.t("who the lobby has asked you to look at, and what is still on people")))
local eS=OF.mute.quiet_on()
local ng=eS and 176 or 255
local nh=eS and 96 or 255
table.insert(rows,G(O(aC("mute",
eS and OF.lang.t("Quiet mode is ON")or OF.lang.t("Quiet mode"),
255,ng,nh,
function()
OF.util.report(OF.mute.set_quiet(OF.mute.quiet_step(),0))
end),
OF.mute.quiet_name()),
OF.lang.t("only that rank and above may talk - press to step it")))
rows[#rows].cycle=true
table.insert(rows,G(panel.as_door(N("mute",
OF.lang.fill("Muted players (@)",OF.mute.count()),
255,255,255,function()go("mutes")end)),
OF.lang.t("who cannot talk, why, and one press to give it back")))
table.insert(rows,G(O(panel.as_door(N("mute",
OF.lang.fill("Warnings on record (@)",OF.jail.warn_total()),
255,255,255,function()go("warnings")end)),
OF.jail.escalates()and OF.lang.t("escalates")or OF.lang.t("record only")),
OF.lang.t("a word before a punishment, and the lobby remembers it")))
table.insert(rows,G(panel.with_tone(panel.as_door(N("ban",
OF.lang.fill("Ban list (@)",OF.jail.ban_count()),
255,255,255,function()go("bans")end)),false),
OF.lang.t("who the lobby will not let back in, and one press to forgive")))
table.insert(rows,G(panel.as_door(N("ban",
OF.lang.fill("Notes on players (@)",OF.notes.count()),
255,255,255,function()go("notes")end)),
OF.lang.t("what you wrote down about somebody, for the next session")))
table.insert(rows,G(panel.as_door(N("settings",
OF.lang.fill("Chat filter (@ words)",OF.filter.count()),
255,255,255,function()go("filter")end)),
OF.lang.t("words this lobby will not carry, and what happens to a line holding one")))
table.insert(rows,G(T("jail","amnesty",
OF.lang.t("Lift every mute and sentence"),120,255,140,function()
OF.util.report(OF.jail.amnesty(0))
end),"everybody in the lobby, race exclusions too - the ban list stays"))
table.insert(rows,P(OF.lang.t("Logs and what is running")))
table.insert(rows,O(
G(row(OF.lang.t("Chat log..."),255,255,255,
function()go("chatlog")end),
OF.lang.t("what the lobby has said, kept on this machine for this session")),
tostring(#((OF.chatlog~=nil and OF.chatlog.entries)or{}))))
panel.auto_rule_rows(rows,{filter=true})
local gu=OF.util.asks(OF.roommods,"clashes")
and#OF.roommods.clashes()or 0
table.insert(rows,G(O(
row(OF.lang.t("Other mods in this lobby..."),255,255,255,
function()go("roommods")end),
gu>0 and tostring(gu)or""),
OF.lang.t("every mod running in this lobby, Oldfart's packs among them, and which two of them were built to be run apart")))
if OF.util.asks(OF.util,"storage_gauge")then
local g=OF.util.storage_gauge()
table.insert(rows,G(P(OF.lang.t("Storage")),
g.store and"what this machine keeps for the mod against what the game allows: settings, ranks, bans, notes, purses, Forge builds, records and logs, all in the mod's files"
or"what this machine keeps for the mod against what the game allows: Forge builds, records and logs in files, ranks, bans, notes, settings and purses in the save file - tidied from 90%, the unimportant first"))
local function lF(text,share)
local built=J(text,200,200,200)
if share>=OF.util.STORAGE_WARN_AT then built=panel.with_tone(built,"danger")end
table.insert(rows,built)
end
if g.fs then
lF(OF.lang.fill("Files: @ of 32 MB, @ of 512 files",OF.util.storage_mb(g.bytes),tostring(g.files)),
math.max(g.byteShare,g.fileShare))
end
if not g.store then
lF(OF.lang.fill("Save file: @ of 4096 keys",tostring(g.keys)),g.keyShare)
end
end
table.insert(rows,R())
return rows
end
function panel.auto_rule_rows(rows,skip)
local list=OF.util.asks(OF.trouble,"rule_list")and OF.trouble.rule_list()
or{}
if not OF.util.is_host()and#list>0 and OF.util.asks(OF.net,"cohost_does")
and OF.util.asks(OF.perms,"is_cohost")and OF.perms.is_cohost(0)then
local now=tonumber(OF.util.optional("get_time",0))or 0
if now-(panel.rulesAskedAt or-100)>=5 then
panel.rulesAskedAt=now
OF.net.cohost_does(OF.trouble.SEND_ACTION)
end
end
for _,fz in ipairs(list)do
if not(skip~=nil and skip[fz.key])then
table.insert(rows,G(O(aC("settings",
OF.lang.t(fz.name),255,255,255,function()
OF.trouble.set_mode(fz.key,
OF.trouble.next_mode(OF.trouble.mode(fz.key),fz.key))
end,OF.trouble.ask_cycle(fz.key)),
OF.lang.t(OF.trouble.mode_name(OF.trouble.shown_mode(fz.key)))),
OF.lang.t(fz.help)))
end
end
end
local function kt()
local rows={}
table.insert(rows,panel.with_key(G(O(
panel.with_tone(row(OF.lang.t("Find anything..."),255,220,120,function()
if OF.util.asks(OF.find,"open")and OF.find.open()then return end
go("find")
end),"key"),"/find"),
OF.lang.t("every row in the menu, by name - type the word on the right in chat, and what you want")),
"findanything"))
table.insert(rows,P(OF.lang.t("On your screen")))
if OF.util.asks(OF.theme,"build_screen_page")then
table.insert(rows,G(
row(OF.lang.t("The menu, marks and notices..."),
255,255,255,function()go("screen")end),
OF.lang.t("how the menu sounds and looks, the marks over players, the fanfare, and the welcome banner")))
end
if panel.PAGES~=nil and panel.PAGES.camset~=nil then
table.insert(rows,G(row(OF.lang.t("Camera settings..."),255,255,255,
function()go("camset")end),
OF.lang.t("first or third person, distance, height, field of view, sensitivity, the crosshair - also on the pause screen")))
end
if panel.PAGES~=nil and panel.PAGES.soundset~=nil then
table.insert(rows,G(row(OF.lang.t("Sound settings..."),255,255,255,
function()go("soundset")end),
OF.lang.t("overall, music, effects, voices, menu and surroundings - also on the pause screen")))
end
table.insert(rows,P(OF.lang.t("Controls and shortcuts")))
table.insert(rows,G(row(OF.lang.t("Your controls - the pad and this menu..."),
255,255,255,function()go("controls")end),
OF.lang.t("rapid fire, and what the pad does while this menu is open")))
table.insert(rows,G(row(OF.lang.t("Your shortcuts - what you press most..."),
255,255,255,function()go("quick")end),
OF.lang.t("the rows you press most, gathered onto one page")))
table.insert(rows,G(
row(OF.lang.t("Commands - what you can type..."),255,255,255,
function()go("commands")end),
OF.lang.t("every word this mod adds to the chat box, grouped")))
table.insert(rows,G(ap("keepmine",OF.lang.t("Forget my saved settings"),
255,200,120,function()
OF.util.report(OF.keep.forget_mine())
end),
OF.lang.t("your own cheats, powerups, modifiers, colours, moves and how the game plays go back to the lobby's, now and next time")))
return rows
end
function panel.arrival_rows(rows)
if not OF.util.asks(OF.settings,"set_show_banner")then return rows end
table.insert(rows,G(P(OF.lang.t("When somebody arrives")),
"the banner and the chat line you see when a player joins or goes"))
table.insert(rows,G(
row(panel.tick(OF.settings.showBanner,
OF.lang.t("Welcome banner")),255,255,255,function()
OF.settings.set_show_banner(not OF.settings.showBanner)
end),
"the big hello across the middle of the screen, yours and everybody else's"))
local low=(OF.modmenu~=nil and OF.modmenu.BANNER_MIN)or 2
local high=(OF.modmenu~=nil and OF.modmenu.BANNER_MAX)or 15
local seconds=OF.util.clamp(OF.settings.bannerSeconds or low,low,high)
local cw=row(OF.lang.t("Banner seconds"),
255,220,120,function()
local wanted=seconds+1
if wanted>high then wanted=low end
OF.settings.set_banner_seconds(wanted)
end)
cw=O(cw,tostring(seconds))
table.insert(rows,G(aA(cw,seconds-low,high-low,
function(wanted)OF.settings.set_banner_seconds(low+wanted)end),
"how long it stays before it fades"))
table.insert(rows,G(
row(panel.tick(OF.settings.announceJoins,
OF.lang.t("Announce joins and leaves")),255,255,255,function()
OF.settings.set_announce_joins(not OF.settings.announceJoins)
end),
"the green and the red line in chat when somebody comes or goes"))
table.insert(rows,G(row(OF.lang.t("Preview the welcome banner"),
255,255,255,function()
OF.welcome.greet(0,OF.lang.t("Preview"))
panel.close()
end),OF.lang.t("shows you the banner once, so the seconds dial means something")))
return rows
end
local function fR()
local rows={}
local aQ=panel.selection_count()
local f2="A"
local hV=false
local jx=OF.util.asks(OF.input,"device")and OF.input.device()or"pad"
if jx=="mouse"then
f2="A click"
elseif jx~="pad"then
f2="A (or a click)"
end
if OF.util.asks(OF.input,"mouse_driving")then
hV=OF.input.mouse_driving()
end
local pH=hV and OF.lang.fill("@ ticks a name",f2)
or OF.lang.fill("@ ticks a name, @ opens one",f2,"Z")
local iC=OF.util.asks(OF.presence,"lobby_line")
and OF.presence.lobby_line()or nil
if iC~=nil and iC~=""then
table.insert(rows,J(iC.."\\#808080\\  -  "..pH))
else
table.insert(rows,J(pH))
end
if OF.util.asks(OF.shortcuts,"rows")then
for _,r in ipairs(OF.shortcuts.rows(panel))do table.insert(rows,r)end
end
table.insert(rows,P(OF.lang.t("Who is here")))
for _,entry in ipairs(OF.util.connected_players())do
local tier=OF.ranks.get(entry.localIndex)
local r,g,b=OF.ranks.color(tier)
local b8=network_global_index_from_local(entry.localIndex)
local ni=panel.selection[b8]==true
local o3,mp=eQ(entry)
local aw=G(O(
row(panel.tick(ni,o3),r,g,b,
function()panel.selection_toggle(b8)end),
bS(entry)),
OF.lang.t("A ticks this name, Z opens it; the door below acts on everybody ticked"))
aw.rankTag=mp or""
aw.nameRaw=entry.np.name
aw.ticks=true
aw.localIndex=entry.localIndex
aw.rankColour={r,g,b}
aw.selection=true
aw.swatch=true
aw.altAction=function()
panel.selected=b8
go("player")
end
aw.altPad=true
aw.altLabel="open"
table.insert(rows,aw)
end
if OF.spectate.is_active()then
table.insert(rows,P(OF.lang.t("The shot you are watching")))
local hW=OF.spectate.auto==true
table.insert(rows,G(row(hW
and OF.lang.t("The camera picks for itself: on")
or OF.lang.t("The camera picks for itself: off"),
255,255,255,function()
if OF.util.report(OF.spectate.set_auto(not hW))then
panel.rebuild()
end
end),OF.lang.t("the shot moves to whoever is worth watching, on its own")))
local ku=OF.util.asks(OF.gamemodes,"roles_dealt")
and OF.gamemodes.roles_dealt()or{}
if#ku>0 then
local cS=OF.spectate.role
local at=0
for index,qT in ipairs(ku)do
if qT==cS then at=index end
end
local mq=ku[at+1]
table.insert(rows,G(row(cS~=nil
and OF.lang.fill("Follow the job: @",cS)
or OF.lang.t("Follow the job: nobody"),
255,255,255,function()
if OF.util.report(OF.spectate.watch_role(mq))then
panel.rebuild()
end
end),
OF.lang.t("the shot follows whoever holds the job, and moves when it moves")))
end
if OF.util.asks(OF.onlook,"build_rows")then
for _,r in ipairs(OF.onlook.build_rows(panel))do table.insert(rows,r)end
end
end
table.insert(rows,P(OF.lang.t("What you can do")))
local b1=OF.util.connected_players()
local hB=aQ>=#b1 and#b1>0
local jy=G(row(OF.lang.t("Select everybody"),
255,255,255,function()
for _,entry in ipairs(b1)do
panel.selection[network_global_index_from_local(entry.localIndex)]=true
end
panel.dirty=true
end),OF.lang.t("ticks every name on the list at once"))
local gv=G(row(OF.lang.t("Select everybody but me"),
255,255,255,function()
panel.selection_clear()
local me=network_global_index_from_local(0)
for _,entry in ipairs(b1)do
local dG=network_global_index_from_local(entry.localIndex)
if dG~=me then panel.selection[dG]=true end
end
panel.dirty=true
end),OF.lang.t("ticks the whole lobby and leaves your own name alone"))
local iD=G(row(OF.lang.t("Select nobody"),255,255,255,function()
panel.selection_clear()
end),OF.lang.t("takes every tick off the list at once"))
table.insert(rows,O(G(panel.pop_row(OF.lang.t("Select..."),
{jy,gv,iD}),
OF.lang.t("tick everybody, everybody but you, or nobody")),
hB and OF.lang.t("everybody")or(aQ>0 and tostring(aQ)or"")))
local gw=OF.lang.t("Actions for the ticked players...")
if aQ>0 then
gw=OF.lang.fill("Actions for the @ ticked...",aQ)
end
table.insert(rows,G(panel.with_tone(row(gw,
aQ>0 and 120 or 255,255,aQ>0 and 120 or 255,
function()
local nj=panel.selection_list()
if#nj==0 then
go("multi")
return
end
local ms,why=panel.aim_check("selected")
if why~=nil then OF.util.report(false,why)end
if not ms then return end
go("multi")
end),aQ>0 and"key"or false),
OF.lang.t("move them, give them something, do something to them, or moderate them")))
local aN,iE=OF.recent.target()
if aN~=nil and iE then
table.insert(rows,G(O(N("mute",
OF.lang.fill("Mute @",aN.name),
255,200,120,function()OF.util.report(OF.recent.mute_last())end),
aN.what),
OF.lang.t("stops the lobby reading what they type in chat")))
table.insert(rows,G(T("jail",
"clearlast"..tostring(aN.id),
OF.lang.fill("Wrong person - take it all back off @",
aN.name),
120,255,140,function()
OF.util.report(OF.recent.clear_last())
end),
OF.lang.t("the ban, the sentence, the mute and sitting out races - and it still lands after they have left")))
end
if OF.util.asks(OF.together,"build_page")then
table.insert(rows,G(row(
OF.lang.t("Players together - the rope..."),
255,255,255,function()go("together")end),
OF.lang.t("tie the whole lobby together on an invisible rope")))
end
if OF.util.asks(OF.lobbytalk,"build_page")then
table.insert(rows,G(panel.with_pulse(O(row(
OF.lang.t("Talk to the lobby - polls, ready check, clock..."),
255,255,255,function()go("lobbytalk")end),
OF.lobbytalk.summary()),panel.live("vote","poll","ready","countdown")),
OF.lang.t("polls, rock the vote, a ready check, a clock, and team chat")))
end
return rows
end
local function dH(iF)
local id=OF.util.player_id(iF)
if id==nil then return OF.lang.t("no id at all")end
local hX=string.match(id,"^cn(.+)$")
if hX~=nil then
return OF.lang.fill("CoopNet @",hX)
end
return OF.lang.t("no CoopNet id - filed by name")
end
panel.identity_of=dH
function panel.teleport_row(target,mt,nl)
local me=network_global_index_from_local(0)
local b2={}
if not nl then
table.insert(b2,G(N("teleport_other",OF.lang.fill("Teleport @ to me",mt.name),
255,255,255,function()
local ok,why=OF.net.summon_player(target,me)
if not OF.net.report_move(ok,why,
OF.lang.fill("Summoned @.",OF.util.name_safe(mt.name)))then
return
end
local mine=gNetworkPlayers[0]
OF.notify.send_to(target,"@ pulled you over","info",
nil,OF.util.name_safe(mine~=nil and mine.name or"Somebody"))
end),OF.lang.t("pulls them to where you are standing, and tells them who did")))
end
table.insert(b2,G(N("teleport_self",OF.lang.fill("Teleport me to @",mt.name),
255,255,255,function()
OF.net.teleport_to(target)
panel.close()
end),OF.lang.t("moves you to them; nobody else is touched")))
table.insert(b2,G(panel.lock_gate("x.tpall",N("teleport_other",OF.lang.fill("Teleport everybody to @",mt.name),
255,255,255,function()
local moved,why=OF.net.summon_everyone_to(target)
OF.net.report_move(moved>0,why,
OF.lang.fill("Sent @ player(s) to @.",moved,mt.name))
panel.close()
end)),OF.lang.t("pulls the whole lobby to them, wherever they are")))
local eg=panel.pop_row(OF.lang.fill("Teleport... (@)",mt.name),b2)
if eg~=nil and eg.pop~=nil then
eg=G(eg,OF.lang.t("pick who goes where, then confirm it"))
end
return eg
end
function panel.pop_gather(rows,gx,name,help)
local found,first={},nil
for _,test in ipairs(gx)do
for i,r in ipairs(rows)do
if found[i]==nil and test(r)then
found[i]=true
first=(first==nil or i<first)and i or first
break
end
end
end
local items={}
for _,test in ipairs(gx)do
for i,r in ipairs(rows)do
if found[i]==true and test(r)then
items[#items+1]=r
found[i]="taken"
break
end
end
end
if#items<2 then return rows end
local out={}
for i,r in ipairs(rows)do
if i==first then out[#out+1]=G(panel.pop_row(name,items),help)end
if found[i]==nil then out[#out+1]=r end
end
return out
end
function panel.text_is(o4)
return function(r)
return OF.util.plain(tostring(r.confirming or r.text or""))==o4
end
end
function panel.text_starts(lG)
return function(r)
local text=OF.util.plain(tostring(r.confirming or r.text or""))
return r.heading~=true and string.sub(text,1,#lG)==lG
end
end
function panel.rank_under_moderate(rows,kv)
local before=#rows
rows=panel.pop_gather(rows,kv,OF.lang.t("Rank..."),
OF.lang.t("one rung up the ladder, or one down"))
if#rows>=before then return rows end
local out,bi,b9={},nil,false
for _,r in ipairs(rows)do
if r.heading==true and OF.util.plain(tostring(r.text))==OF.lang.t("Rank")then
b9=true
elseif b9 and type(r.pop)=="table"and bi==nil then
bi=r
b9=false
else
out[#out+1]=r
if bi~=nil and r.heading==true
and OF.util.plain(tostring(r.text))==OF.lang.t("Moderate")then
out[#out+1]=bi
bi=false
end
end
end
if bi then out[#out+1]=bi end
return out
end
function panel.fold_multi_rows(rows)
local qK,S=panel.text_is,panel.text_starts
rows=panel.pop_gather(rows,{
qK(OF.lang.t("Teleport them to me")),
qK(OF.lang.t("Teleport them to another player...")),
},OF.lang.t("Teleport them..."),OF.lang.t("to where you stand, or to somebody you pick"))
rows=panel.pop_gather(rows,{
qK(OF.lang.t("Launch them into the sky")),
qK(OF.lang.t("Send them somewhere...")),
},OF.lang.t("Send them..."),OF.lang.t("into the sky, or to a level you pick"))
rows=panel.rank_under_moderate(rows,{
S(OF.lang.t("Promote them all ")),
S(OF.lang.t("Demote them all ")),
})
rows=panel.pop_gather(rows,{
qK(OF.lang.t("Mute them")),
qK(OF.lang.t("Unmute them")),
},OF.lang.t("Mute or unmute them..."),OF.lang.t("stop the lobby reading their chat, or let it read them again"))
return rows
end
function panel.fold_player_rows(rows,name)
local pI,S=panel.text_is,panel.text_starts
rows=panel.pop_gather(rows,{
pI(OF.lang.fill("Launch @ into the sky",name)),
pI(OF.lang.fill("Send @ to another player...",name)),
pI(OF.lang.fill("Send @ somewhere...",name)),
},OF.lang.fill("Send @...",name),OF.lang.t("into the sky, to another player, or to a level you pick"))
rows=panel.pop_gather(rows,{
pI(OF.lang.fill("Put @ on my Mario",name)),
pI(OF.lang.fill("Steer @'s Mario",name)),
},OF.lang.fill("Take over @...",name),OF.lang.t("carry them on your Mario, or steer theirs"))
rows=panel.rank_under_moderate(rows,{
function(r)return r.key=="rankpromote"end,
S(OF.lang.t("Demote to ")),
function(r)return r.key=="rankback"end,
})
rows=panel.pop_gather(rows,{
pI(OF.lang.fill("Kick @ - into chat",name)),
pI(OF.lang.fill("Ban @ from the game - into chat",name)),
pI(OF.lang.t("How to actually disconnect them...")),
},OF.lang.fill("Disconnect @...",name),OF.lang.t("kick or ban them from the game, written into chat for you to send"))
return rows
end
local function gy()
local li=OF.util.local_from_global(panel.selected)
if li==nil then
return{J(OF.lang.t("That player has left.")),R()}
end
local rows={}
local np=gNetworkPlayers[li]
local me=network_global_index_from_local(0)
local eh=panel.selected==me
local tier=OF.ranks.get(li)
local o5,o6,o7=OF.ranks.color(tier)
local hY=J(np.name.."  -  "..OF.perms.tier_name(tier)
.."  -  "..bS({localIndex=li,np=np})
..OF.lang.fill("  -  ping @",tostring(np.ping)),
o5,o6,o7)
hY.swatch=true
table.insert(rows,hY)
table.insert(rows,J(dH(li),170,190,215))
for _,r in ipairs(OF.idle.build_rows(panel,li))do table.insert(rows,r)end
table.insert(rows,P(OF.lang.t("Move and do")))
table.insert(rows,panel.teleport_row(panel.selected,np,eh))
table.insert(rows,G(N("teleport_other",OF.lang.fill("Launch @ into the sky",np.name),255,200,120,function()
OF.util.report(OF.net.moon_player(panel.selected))
end),OF.lang.t("straight up, tumbling, and they land unharmed")))
if panel.selection_count()>0 then
table.insert(rows,G(N("teleport_other",OF.lang.fill("Teleport the @ selected to @",panel.selection_count(),np.name),
255,255,255,function()
local moved,why=
OF.net.summon_many(panel.selection_list(),panel.selected)
OF.net.report_move(moved>0,why,
OF.lang.fill("Sent @ player(s) to @.",moved,np.name))
panel.close()
end),OF.lang.t("pulls everybody ticked on the list to them")))
end
table.insert(rows,G(N("teleport_other",
OF.lang.fill("Send @ to another player...",np.name),255,255,255,
function()
panel.pickMode="one"
go("pick")
end),OF.lang.t("pulls them to somebody you pick next")))
table.insert(rows,G(N("teleport_other",OF.lang.fill("Send @ somewhere...",np.name),
255,255,255,function()
panel.levelMode="player"
go("groups")
end),OF.lang.t("moves this one player to a level you pick next")))
for _,r in ipairs(OF.swap.build_rows(panel,li))do table.insert(rows,r)end
if OF.util.asks(OF.together,"build_rows")then
for _,r in ipairs(OF.together.build_rows(panel,li))do
table.insert(rows,r)
end
end
if not eh then
table.insert(rows,G(N("spectate",OF.lang.fill("Spectate @",np.name),255,255,255,function()
OF.spectate.start(panel.selected)
panel.close()
end),OF.lang.t("watch through their eyes until you stop, on Travel")))
end
local eT=OF.settings.screenMessage or""
if eT~=""then
table.insert(rows,G(N("message",OF.lang.fill('Show @: "@"',np.name,eT),
255,215,0,function()
OF.net.announce_to({panel.selected},eT)
OF.notify.show("Message shown to @.","info",4,
OF.util.name_safe(np.name))
end),OF.lang.t("puts the banner you typed on their screen and nobody else's")))
end
table.insert(rows,G(N("powerup_other",
OF.lang.fill("Do something to @...",np.name),255,200,120,
function()
panel.open_aimed("doto","player")
end),OF.lang.t("zap, flatten, suck under - done once, to them")))
if not eh then
table.insert(rows,P(OF.lang.t("Rank")))
local length=OF.ranks.FOR_GOOD
local ei=OF.perms.step_tier(tier,1)
if OF.ranks.may_offer(ei)then
local dI=OF.lang.fill("Promote to @ @",
OF.lang.t(OF.perms.tier_name(ei)),OF.lang.t(length.name))
local function hZ()
OF.util.report(OF.ranks.promote(li,length.minutes))
end
local iG=OF.ranks.asks_twice(ei)
and T("ranks","rankcohost"..tostring(li),
dI,255,215,0,hZ)
or N("ranks",dI,255,215,0,hZ)
table.insert(rows,G(panel.with_key(iG,"rankpromote"),
OF.ranks.asks_twice(ei)
and OF.lang.t("makes them the host's second - press again to confirm")
or OF.lang.t("moves them one rung up the ladder, for good")))
end
table.insert(rows,G(N("ranks",OF.lang.fill("Demote to @",
OF.lang.t(OF.perms.tier_name(OF.perms.step_tier(tier,-1)))),
200,200,200,function()
OF.util.report(OF.ranks.demote(li))
end),OF.lang.t("moves them one rung down the ladder, straight away")))
local back=OF.util.is_host()and OF.util.asks(OF.ranks,"returning")and OF.ranks.returning(li)or nil
if back~=nil then
table.insert(rows,G(panel.with_key(T("ranks","rankback"..tostring(li),
OF.lang.fill("Give back @ (remembered)",OF.lang.t(OF.perms.tier_name(back.tier))),
120,230,140,function()
OF.util.report(OF.ranks.give_back(li))
end),"rankback"),
OF.lang.t(back.aside and"the rank the save file's tidy-up set aside while they were away - press again to confirm"
or"the rank this name held under its old CoopNet id - press again to confirm")))
end
table.insert(rows,P(OF.lang.t("Moderate")))
local gz=OF.util.is_host()
and OF.jail.warn_count(OF.util.player_id(li))or 0
table.insert(rows,G(O(N("mute",
OF.lang.fill("What @ has done...",np.name),255,255,255,
function()go("record")end),
gz>0 and OF.lang.fill("@ warning(s)",gz)or""),
OF.lang.t("their whole record in one place, before you decide anything")))
table.insert(rows,panel.reason_row("jail"))
table.insert(rows,G(O(N("mute",
OF.lang.fill("Warn @",np.name),255,220,120,function()
OF.util.report(OF.jail.warn(li,panel.modReason))
end),
OF.util.is_host()
and(OF.jail.warn_next_step(OF.util.player_id(li))
or OF.jail.reason_text(panel.modReason))
or OF.jail.reason_text(panel.modReason)),
OF.lang.t("a word on their screen, kept on their record")))
if gz>0 then
table.insert(rows,G(N("mute",
OF.lang.fill("Forgive @ - wipe their warnings",np.name),
160,255,160,function()
OF.util.report(OF.jail.forgive(li))
end),OF.lang.t("wipes the warnings off their record, back to none")))
end
local gA=OF.lang.fill("Mute @",np.name)
if OF.mute.is_muted(li)then gA=OF.lang.fill("Unmute @",np.name)end
table.insert(rows,G(N("mute",gA,255,180,90,function()
OF.mute.toggle(li)
end),OF.lang.t("stops the lobby reading what they type in chat")))
if OF.speedrun.muted_out(li)then
table.insert(rows,G(J(panel.tick(false,"")
..panel.tick(false,OF.lang.t(OF.speedrun.JOIN_BOTH)).."   "..OF.lang.t("(Muted)")),
OF.lang.t("muted players take no part until they are raised")))
else
local gB=OF.speedrun.chose_out(li,OF.speedrun.KIND_MODE)
local h_=OF.speedrun.chose_out(li,OF.speedrun.KIND_RUN)
local built=N("speedrun",
panel.tick(not gB,"")..panel.tick(not h_,OF.lang.t(OF.speedrun.JOIN_BOTH)),
255,255,255,function()
OF.util.report(OF.speedrun.set_excluded(li,not gB,OF.speedrun.KIND_MODE))
end)
if built.action~=nil then
built.altAction=function()
OF.util.report(OF.speedrun.set_excluded(li,not h_,OF.speedrun.KIND_RUN))
end
built.altBox=2
built.actionLabel="game modes"
built.altLabel="speedruns"
end
table.insert(rows,G(built,OF.lang.t(not eh and OF.speedrun.JOIN_BOTH_HELP_THEM
or OF.speedrun.JOIN_BOTH_HELP)))
end
if OF.jail.is_jailed(li)then
table.insert(rows,G(panel.acts(N("jail",OF.lang.fill("Release @ and send home",np.name),
120,255,120,function()
OF.util.report(OF.jail.release(li,true))
go("players")
end)),OF.lang.t("ends the sentence they are serving and puts them back")))
else
local iH=OF.jail.max_sentence()
table.insert(rows,G(panel.acts(O(T("jail",
"jail_"..tostring(iH.key),OF.lang.fill("Jail @",np.name),
255,140,90,function()
local why=nil
if panel.modReason~="none"then
why=OF.jail.reason_text(panel.modReason)
end
OF.util.report(OF.jail.punish(li,iH.key,why))
go("players")
end),OF.lang.t(iH.short))),
OF.lang.t("holds them until somebody lifts it, with the reason above")))
end
local kw=OF.mute.is_muted(li)or OF.jail.is_jailed(li)
or(OF.util.asks(OF.speedrun,"chose_out")
and OF.speedrun.chose_out(li))
if kw then
table.insert(rows,G(ap("clearplayer",
OF.lang.fill("Wrong person - take everything off @",np.name),
120,255,140,function()
OF.util.report(OF.jail.clear_player(li))
end),OF.lang.t("undoes every mute, sentence and exclusion this person is carrying")))
end
table.insert(rows,G(N("vote",OF.lang.fill("Ask the lobby to jail @",np.name),
255,200,120,function()
OF.util.report(OF.vote.start("jail",panel.selected))
go("vote")
end),OF.lang.t("puts it to the lobby instead of deciding it yourself")))
table.insert(rows,OF.notes.note_row(panel,li))
table.insert(rows,panel.ban_row(li,np.name))
for _,r in ipairs(panel.game_command_rows(li))do table.insert(rows,r)end
table.insert(rows,G(row(OF.lang.t("How to actually disconnect them..."),
200,200,200,function()
go("kickhelp")
end),OF.lang.t("what to type, because no mod may press the game's own kick")))
end
rows=panel.fold_player_rows(rows,np.name)
table.insert(rows,R())
return rows
end
function panel.game_command_rows(qU)
local qV=qU~=nil and gNetworkPlayers[qU]or nil
if qV==nil then return{}end
local name=OF.util.plain(tostring(qV.name or""))
local function cI(command,what)
local mu=OF.util.is_host()
or(network_is_moderator~=nil and network_is_moderator()==true)
if not mu then
OF.util.report(false,"The game's own kick and ban need the host or a Coop DX moderator.")
return
end
OF.util.chat(OF.lang.fill("@: @",OF.lang.t(what),
command.." "..name))
OF.util.chat(OF.lang.fill("Then: @","/confirm"))
panel.close()
end
return{
panel.past_ceiling(panel.with_tone(G(row(OF.lang.fill("Kick @ - into chat",name),255,90,90,
function()cI("/kick","Kick")end),
OF.lang.t("the game's own /kick with their name in it, ready to send")),"danger"),
"kick-ban-into-chat"),
panel.past_ceiling(panel.with_tone(G(row(OF.lang.fill("Ban @ from the game - into chat",name),255,90,90,
function()cI("/ban","Ban")end),
OF.lang.t("the game's own /ban with their name in it, ready to send")),"danger"),
"kick-ban-into-chat"),
}
end
local function gC()
local iI=OF.util.local_from_global(panel.selected)
if iI==nil then
return{J(OF.lang.t("That player has left.")),R()}
end
local qW=gNetworkPlayers[iI]
local rows={}
local tier=OF.ranks.get(iI)
local h0=J(qW.name.."  -  "..OF.perms.tier_name(tier),
OF.ranks.color(tier))
h0.swatch=true
table.insert(rows,h0)
table.insert(rows,P(OF.lang.t("Right now")))
local holding={}
if OF.mute.is_muted(iI)then table.insert(holding,"muted")end
local h1=OF.jail.sentence_of(iI)
if h1~=nil then table.insert(holding,h1.short)end
if OF.util.asks(OF.speedrun,"chose_out")then
if OF.speedrun.chose_out(iI,OF.speedrun.KIND_MODE)then
table.insert(holding,"sitting game modes out")
end
if OF.speedrun.chose_out(iI,OF.speedrun.KIND_RUN)then
table.insert(holding,"sitting speedruns out")
end
end
if#holding==0 then
table.insert(rows,J(OF.lang.t("Nothing is being held against them.")))
else
table.insert(rows,J(table.concat(holding,", ")))
end
if not OF.util.is_host()then
table.insert(rows,J(""))
table.insert(rows,J(OF.lang.t(
"The rest of a record is the host's - ask them.")))
table.insert(rows,R())
return rows
end
local id=OF.util.player_id(iI)
table.insert(rows,P(OF.lang.t("On record")))
local record=OF.jail.warn_record(id)
if record==nil then
table.insert(rows,J(OF.lang.t("Never warned.")))
else
table.insert(rows,O(
J(OF.lang.fill("Warned @ time(s)",record.count)),
OF.jail.reason_text(record.reason)))
table.insert(rows,G(N("mute",
OF.lang.t("Forgive - wipe the record"),160,255,160,function()
OF.util.report(OF.jail.forgive(iI))
end),OF.lang.t("takes the warnings off this person, back to none")))
end
local nm=OF.jail.ban_entry(id)
if nm~=nil then
table.insert(rows,O(
J(OF.lang.fill("Banned: @",OF.jail.reason_text(nm.reason))),
OF.jail.until_text(nm.expires)))
end
if OF.util.asks(OF.notes,"get")then
local note=OF.notes.get(id)
if note~=nil and note~=""then
table.insert(rows,J(OF.lang.fill("Note: @",note),
255,220,120))
end
end
if OF.util.asks(OF.actionlog,"touching")then
table.insert(rows,P(OF.lang.t("This session")))
local iJ=0
for _,entry in ipairs(OF.actionlog.touching(qW.name)or{})do
if iJ<6 then
table.insert(rows,O(J(entry.what or""),
entry.time or""))
iJ=iJ+1
end
end
if iJ==0 then
table.insert(rows,J(OF.lang.t("Nothing this session.")))
else
table.insert(rows,G(N("jail",OF.lang.t("The whole log..."),
255,255,255,function()go("actionlog")end),
OF.lang.t("everything the lobby has done this session, not only this person")))
end
end
table.insert(rows,R())
return rows
end
function panel.reason_row(need)
local items={}
for _,entry in ipairs(OF.jail.REASONS)do
local key=entry.key
items[#items+1]=N(need,OF.lang.t(entry.text),255,220,120,function()
panel.modReason=key
end)
end
local built=panel.pop_row(OF.lang.t("Reason..."),items,255,220,120)
return panel.with_key(G(O(built,OF.lang.t(OF.jail.reason_text(panel.modReason))),
OF.lang.t("rides along with the warning, the sentence and the ban")),"modreason")
end
function panel.ban_row(rM,name)
local items={}
for _,length in ipairs(OF.jail.BAN_LENGTHS)do
local mv,fB=length.minutes,length.key
items[#items+1]=panel.with_key(G(N("ban",
OF.lang.fill("Ban @ @",name,OF.lang.t(length.name)),255,90,90,function()
panel.banLength=fB
OF.util.report(OF.jail.ban(rM,mv,panel.modReason))
go("players")
end),OF.lang.t("keeps them out of this lobby, in the void every time they reconnect")),
"banconfirm:"..fB)
end
local built=panel.pop_row(OF.lang.fill("Ban @...",name),items,255,90,90)
return panel.with_key(G(built,OF.lang.t("keeps them out of this lobby - pick how long, the pick is the ban")),
"banrow")
end
local function dv()
local p7=OF.util.local_from_global(panel.selected)
if p7==nil then
return{J(OF.lang.t("That player has left.")),R()}
end
local qX=gNetworkPlayers[p7]
local length=OF.jail.ban_length(panel.banLength)
local rows={
panel.aim_fixed(qX.name),
J(OF.lang.t("A ban puts them in the void and keeps")),
J(OF.lang.t("them there every time they reconnect.")),
J(""),
}
table.insert(rows,G(O(N("ban",OF.lang.t("How long"),
255,220,120,function()
panel.banLength=OF.jail.next_ban_length(panel.banLength)
end),
OF.lang.t(length.name)),
OF.lang.t("how long they stay out before the lobby lets them back")))
table.insert(rows,panel.reason_row("ban"))
table.insert(rows,J(""))
table.insert(rows,G(panel.acts(panel.with_key(T("ban","ban",
OF.lang.fill("Ban @ @",qX.name,OF.lang.t(length.name)),
255,90,90,function()
OF.util.report(OF.jail.ban(p7,length.minutes,panel.modReason))
go("players")
end),"banconfirm")),
OF.lang.t("press again to confirm; the two dials above decide what it is")))
table.insert(rows,R())
return rows
end
local function eU()
local o8=OF.util.local_from_global(panel.selected)
local name="them"
if o8~=nil then name=gNetworkPlayers[o8].name end
local de=OF.util.is_host()
or(network_is_moderator~=nil and network_is_moderator()==true)
return{
panel.aim_fixed(name),
J(OF.lang.t("Disconnecting somebody is the game's own button,")),
J(OF.lang.t("and no mod is allowed to press it. So this one cannot.")),
J(""),
J(de and OF.lang.t("You can use it. In chat, type:")
or OF.lang.t("It needs the host or a Coop DX moderator,")),
J(de and""or OF.lang.t("which you are not.")),
gc(OF.lang.fill("   @","/kick".." "..name)),
gc(OF.lang.t("   /confirm")),
J(""),
J(de and OF.lang.t("For a permanent one use /permban instead.")
or OF.lang.t("The host hands that out with /moderator,")),
J(de and OF.lang.t("This mod's ban keeps them out without kicking.")
or OF.lang.t("which is not this mod's MOD rank.")),
gb(G(row(OF.lang.t("Print those lines into chat"),255,255,255,function()
if o8==nil then return end
local rN=gNetworkPlayers[o8]
OF.util.chat(OF.lang.fill("Copy this: @",
"/kick".." "..OF.util.plain(rN.name)))
OF.util.chat(OF.lang.fill("Then: @","/confirm"))
panel.close()
end),OF.lang.t("puts the two lines in chat so you can copy them"))),
R(),
}
end
local dJ
do
local function aW(list,qY)
local done,refused,why=0,{},nil
for _,dK in ipairs(list)do
local p8=OF.util.local_from_global(dK)
if p8==nil then
table.insert(refused,"?")
if why==nil then why=OF.lang.t("They have left the lobby.")end
else
local ok,reason=qY(p8,dK)
if ok==false then
local qZ=gNetworkPlayers[p8]
table.insert(refused,
qZ~=nil and OF.util.plain(qZ.name)or"?")
if why==nil then why=reason end
else
done=done+1
end
end
end
return done,refused,why
end
local function aq(done,refused,why,sentence)
if done==0 then
OF.util.report(false,why or OF.lang.t("Nobody could be reached."))
return false
end
OF.notify.show(sentence,"info",4,done)
if#refused>0 then
if why~=nil and why~=""then
OF.notify.show("Not @ - @","bad",5,
table.concat(refused,", "),why)
else
OF.notify.show("Not @.","bad",5,table.concat(refused,", "))
end
end
return true
end
function dJ()
local list=panel.selection_list()
if#list==0 then
local empty={}
table.insert(empty,J(OF.lang.t("Nobody is ticked.")))
table.insert(empty,J(OF.lang.t("Tick a name on the list and come back.")))
table.insert(empty,R())
return empty
end
local rows={}
local me=network_global_index_from_local(0)
table.insert(rows,panel.aim_fixed(panel.aim_label("selected")))
local _,_,width=panel.geometry()
local room=math.max(80,width-X*2)
local drawn=panel.wrap(ee(),panel.ROW_SCALE,room,6)
for _,line in ipairs(drawn)do
table.insert(rows,J(line,255,255,255))
end
local written=table.concat(drawn," ")
local df=0
for _,hC in ipairs(list)do
local q_=OF.util.local_from_global(hC)
local q0=q_~=nil and gNetworkPlayers[q_]or nil
if q0==nil or written:find(q0.name,1,true)==nil then
df=df+1
end
end
if df>0 then
table.insert(rows,J(OF.lang.fill("and @ more",df),
255,255,255))
end
table.insert(rows,G(row(OF.lang.t("Clear selection"),180,180,180,function()
panel.selection_clear()
go("players")
end),OF.lang.t("unticks everybody and goes back to the list")))
table.insert(rows,P(OF.lang.t("Move")))
table.insert(rows,G(N("teleport_other",OF.lang.t("Teleport them to me"),255,255,255,function()
local moved,why=OF.net.summon_many(list,me)
OF.net.report_move(moved>0,why,
OF.lang.fill("Summoned @ player(s).",moved))
panel.close()
end),OF.lang.t("pulls them to where you are standing")))
table.insert(rows,G(N("teleport_other",OF.lang.t("Teleport them to another player..."),
255,255,255,function()
panel.pickMode="selected"
go("pick")
end),OF.lang.t("pulls them to somebody you pick next")))
table.insert(rows,G(N("teleport_other",OF.lang.t("Send them somewhere..."),255,255,255,function()
panel.levelMode="selected"
go("groups")
end),OF.lang.t("moves them to a level you pick next")))
table.insert(rows,G(N("teleport_other",OF.lang.t("Launch them into the sky"),
255,200,120,function()
local nn=OF.net.moon_many(list)
local moved=nn>0
local why=nil
if not moved then why="Nobody could be moved."end
OF.net.report_move(moved,why,
OF.lang.fill("Launched @ player(s).",nn))
end),OF.lang.t("straight up, tumbling, and they land unharmed")))
table.insert(rows,P(OF.lang.t("Give")))
local eV=OF.settings.screenMessage or""
if eV~=""then
table.insert(rows,G(N("message",OF.lang.fill('Show them: "@"',eV),
255,215,0,function()
OF.notify.show("Message shown to @ player(s).","info",4,
OF.net.announce_to(list,eV))
panel.close()
end),OF.lang.t("puts the banner you typed on each of their screens")))
end
table.insert(rows,P(OF.lang.t("Do")))
table.insert(rows,G(N("powerup_other",
OF.lang.t("Do something to them..."),255,200,120,function()
panel.open_aimed("doto","selected")
end),OF.lang.t("zap, flatten, suck under - done once, to them")))
table.insert(rows,P(OF.lang.t("Rank")))
local length=OF.ranks.FOR_GOOD
local aB,aI=nil,nil
for _,hD in ipairs(list)do
local q1=OF.util.local_from_global(hD)
local now=q1~=nil and OF.ranks.get(q1)or nil
if now==nil then
aB,aI=false,false
else
local up,nq=OF.perms.step_tier(now,1),OF.perms.step_tier(now,-1)
if aB==nil then aB=up
elseif aB~=up then aB=false end
if aI==nil then aI=nq
elseif aI~=nq then aI=false end
end
end
local dg=aB~=nil and aB~=false
if not dg or OF.ranks.may_offer(aB)then
local h2=dg
and OF.lang.fill("Promote them all to @ @",
OF.lang.t(OF.perms.tier_name(aB)),OF.lang.t(length.name))
or OF.lang.fill("Promote them all one rung each @",
OF.lang.t(length.name))
local function dL()
local done,refused,why=aW(list,function(rO)
return OF.ranks.promote(rO,length.minutes)
end)
aq(done,refused,why,"Promoted @ player(s).")
end
local nr=(dg and OF.ranks.asks_twice(aB))
and T("ranks","rankcohostall",h2,255,215,0,dL)
or N("ranks",h2,255,215,0,dL)
table.insert(rows,G(nr,dg
and OF.lang.t("they are all on one rung, so they all land on one")
or OF.lang.t("they are on different rungs, so each moves one up")))
end
table.insert(rows,G(N("ranks",
(aI~=nil and aI~=false)
and OF.lang.fill("Demote them all to @",
OF.lang.t(OF.perms.tier_name(aI)))
or OF.lang.t("Demote them all one rung each"),
200,200,200,function()
local done,refused,why=aW(list,function(rP)
return OF.ranks.demote(rP)
end)
aq(done,refused,why,"Demoted @ player(s).")
end),(aI~=nil and aI~=false)
and OF.lang.t("they are all on one rung, so they all land on one")
or OF.lang.t("they are on different rungs, so each moves one down")))
table.insert(rows,P(OF.lang.t("Moderate")))
local ej=0
if OF.util.is_host()then
for _,hE in ipairs(list)do
local q2=OF.util.local_from_global(hE)
if q2~=nil then
ej=ej+OF.jail.warn_count(OF.util.player_id(q2))
end
end
end
if ej>0 then
table.insert(rows,G(O(N("mute",
OF.lang.t("Forgive them - wipe their warnings"),160,255,160,
function()
local done,refused,why=aW(list,function(rQ)
return OF.jail.forgive(rQ)
end)
aq(done,refused,why,"Forgave @ player(s).")
end),OF.lang.fill("@ warning(s)",ej)),
OF.lang.t("wipes every warning off each of them, back to none")))
end
table.insert(rows,G(N("mute",OF.lang.t("Mute them"),255,180,90,function()
local done,refused,why=aW(list,function(rR)
return OF.mute.set(rR,true)
end)
aq(done,refused,why,"Muted @ player(s).")
end),OF.lang.t("stops the lobby reading what any of them type in chat")))
table.insert(rows,G(N("mute",OF.lang.t("Unmute them"),255,255,255,function()
local done,refused,why=aW(list,function(rS)
return OF.mute.set(rS,false)
end)
aq(done,refused,why,"Unmuted @ player(s).")
end),OF.lang.t("lets the lobby read them again")))
table.insert(rows,G(N("speedrun",OF.lang.t("Sit modes and runs out for all of them"),255,255,255,function()
local done,refused,why=aW(list,function(rT)
return OF.speedrun.set_excluded(rT,true)
end)
aq(done,refused,why,"@ player(s) are sitting modes and runs out.")
end),OF.lang.t("game modes and speedruns both stop counting them in")))
table.insert(rows,G(N("jail",OF.lang.t("Release them all"),120,255,120,function()
local done,refused,why=aW(list,function(rU)
return OF.jail.release(rU,true)
end)
aq(done,refused,why,"Released @ player(s).")
go("players")
end),OF.lang.t("ends whatever sentence each of them is serving")))
table.insert(rows,G(O(T("jail","multijail",
OF.lang.t("Jail them all"),255,140,90,function()
local o9=OF.jail.max_sentence()
local why=nil
if panel.modReason~="none"then
why=OF.jail.reason_text(panel.modReason)
end
local done,refused,ns=aW(list,function(rV)
return OF.jail.punish(rV,o9.key,why)
end)
aq(done,refused,ns,"Jailed @ player(s).")
go("players")
end),OF.lang.t(OF.jail.max_sentence().short)),
OF.lang.t("press again to confirm; they are held until released")))
local gD=false
for _,hF in ipairs(list)do
local pa=OF.util.local_from_global(hF)
if pa~=nil and(OF.mute.is_muted(pa)or OF.jail.is_jailed(pa)
or(OF.util.asks(OF.speedrun,"chose_out")
and OF.speedrun.chose_out(pa)))then
gD=true
end
end
if gD then
table.insert(rows,G(ap("clearticked",
OF.lang.t("Wrong people - take everything off them"),
120,255,140,function()
local done,refused,why=aW(list,function(rW)
return OF.jail.clear_player(rW)
end)
aq(done,refused,why,"Cleared @ player(s).")
end),OF.lang.t("undoes every mute, sentence and exclusion the ticked are carrying")))
end
if#list==1 and list[1]~=me then
local only=OF.util.local_from_global(list[1])
local nt=only~=nil and gNetworkPlayers[only]or nil
if nt~=nil then
table.insert(rows,P(OF.lang.fill("Only @",nt.name)))
table.insert(rows,panel.teleport_row(list[1],nt,false))
table.insert(rows,G(N("spectate",
OF.lang.fill("Spectate @",nt.name),255,255,255,
function()
OF.spectate.start(list[1])
panel.close()
end),OF.lang.t("watch through their eyes until you stop, on Travel")))
local warnings=OF.util.is_host()
and OF.jail.warn_count(OF.util.player_id(only))or 0
table.insert(rows,G(O(N("mute",
OF.lang.fill("What @ has done...",nt.name),255,255,255,
function()
panel.selected=list[1]
go("record")
end),
warnings>0 and OF.lang.fill("@ warning(s)",warnings)or""),
OF.lang.t("their whole record in one place, before you decide anything")))
table.insert(rows,G(row(
OF.lang.t("How to actually disconnect them..."),
200,200,200,function()
panel.selected=list[1]
go("kickhelp")
end),
OF.lang.t("what to type, because no mod may press the game's own kick")))
end
end
rows=panel.fold_multi_rows(rows)
table.insert(rows,R())
return rows
end
end
local function iK()
local rows={
panel.aim_fixed(panel.aim_label(
panel.pickMode=="selected"and"selected"
or panel.pickMode=="one"and"player"or"everyone")),
J(OF.lang.t("Pick the player they should be sent to:")),
}
for _,entry in ipairs(OF.util.connected_players())do
local ca=network_global_index_from_local(entry.localIndex)
local r,g,b=OF.util.name_colour()
table.insert(rows,G(N("teleport_other",entry.np.name,r,g,b,
function()
local moved,why
if panel.pickMode=="selected"then
moved,why=OF.net.summon_many(panel.selection_list(),ca)
elseif panel.pickMode=="one"then
moved,why=OF.net.summon_many({panel.selected},ca)
else
moved,why=OF.net.summon_everyone_to(ca)
end
if moved==0 then
OF.util.report(false,why)
return
end
OF.net.report_move(true,nil,
OF.lang.fill("Sent @ player(s) to @.",moved,
OF.util.name_safe(entry.np.name)))
panel.close()
end),OF.lang.t("pulls them to wherever this player is standing")))
end
table.insert(rows,R())
return rows
end
local outside={}
function outside.help(mode)
if mode=="self"then
return OF.lang.t("the staff roll, for you alone; START skips it")
end
return OF.lang.t("each machine runs its own staff roll; START skips it")
end
function outside.credits(mode)
if mode=="self"then
if OF.util.report(OF.net.credits_local())then panel.close()end
return
end
local iL=OF.net.credits_many(am(mode))
local why=nil
if iL==0 then why="Nobody could be moved."end
OF.net.report_move(iL>0,why,
OF.lang.fill("Sent @ player(s) to the end credits.",iL))
if iL>0 then panel.close()end
end
function outside.title_lobby()
local iM=OF.net.title_many(am("everyone"))
local why=nil
if iM==0 then why="Nobody could be moved."end
OF.net.report_move(iM>0,why,
OF.lang.fill("Sent @ player(s) to the title screen.",iM))
if iM>0 then panel.close()end
end
local function gE()
local rows={}
local lH=panel.level_aim(panel.levelMode)
if lH~=nil then table.insert(rows,lH)end
table.insert(rows,J(OF.lang.t("Where to?")))
local lI=OF.util.asks(OF.romhack,"story_note")and OF.romhack.story_note()or nil
if lI~=nil then table.insert(rows,J(lI))end
if OF.mapgrid~=nil and OF.mapgrid.TRAVEL_MODES~=nil and OF.mapgrid.TRAVEL_MODES[panel.levelMode]then
local nu=panel.with_key(G(row(OF.lang.t("Every map as a grid..."),255,255,255,function()
panel.group=OF.mapgrid.ALL
go("levels")
OF.mapgrid.open(panel)
end),OF.lang.t("every place on this list as one grid of paintings - pick one to go there")),"travelgrid:door")
nu.notAShortcut=true
table.insert(rows,nu)
end
for _,group in ipairs(OF.util.level_groups())do
local first=OF.util.levels_in_group(group)[1]
local iN=first~=nil and first.custom==true
if not(group==OF.WAYPOINT_GROUP
and(panel.levelMode=="run"or panel.levelMode=="round"
or panel.levelMode=="pipe"))
and not(iN and panel.levelMode=="run")then
local count=0
for _,entry in ipairs(OF.util.levels_in_group(group))do
if panel.levelMode~="run"or not OF.util.asks(OF.speedrun,"door_offers")
or OF.speedrun.door_offers(entry.level,panel.runKind)then
count=count+1
end
end
table.insert(rows,G(row(OF.lang.fill("@ (@)",group,count),
255,255,255,function()
panel.group=group
go("levels")
end),group==OF.MODEMAP_GROUP
and OF.lang.t("every map built for the game modes, with the mode that offers it")
or(group==OF.BOSS_GROUP and OF.lang.t("arenas where a boss waits for whoever comes")
or(group==OF.TILES_GROUP and OF.lang.t("the huge flat floor, in tiles, sand, grass, stone or snow")
or(group==OF.PLANET_GROUP and OF.lang.t("small round worlds you run all the way round - the nearest one pulls you")
or OF.lang.t("the levels in this group, to pick one from"))))))
end
end
local mode=panel.levelMode
if mode=="pipe"and OF.util.asks(OF.forge,"pipe_group_rows")then
OF.forge.pipe_group_rows(panel,rows)
end
if mode=="self"or mode=="everyone"or mode=="selected"or mode=="player"then
table.insert(rows,J(OF.lang.t("Outside the levels")))
local function credits()outside.credits(mode)end
local bo
if mode=="self"then
bo=N("teleport_self",OF.lang.t("The end credits"),
255,255,255,credits)
elseif mode=="everyone"then
bo=N("warp_lobby",OF.lang.t("The end credits"),
255,255,255,credits)
else
bo=N("teleport_other",OF.lang.t("The end credits"),
255,255,255,credits)
end
table.insert(rows,G(bo,outside.help(mode)))
if mode=="self"then
table.insert(rows,G(N("teleport_self",
OF.lang.t("The title screen"),255,255,255,function()
if OF.util.report(OF.net.title_local())then panel.close()end
end),OF.lang.t("only ever you; START there brings you back to the castle")))
end
if mode=="everyone"then
table.insert(rows,G(N("warp_lobby",
OF.lang.t("The title screen"),255,255,255,outside.title_lobby),
OF.lang.t("takes the whole lobby there, and the session stays; START brings each player back to the castle")))
end
end
table.insert(rows,R())
return rows
end
local function eW(entry,mode)
if mode=="self"then
OF.net.teleport_to_position(entry.point)
return
end
if mode=="everyone"then
local ok,why=OF.net.send_everyone_to_position(entry.point)
OF.net.report_move(ok,why,
OF.lang.fill("Sent everybody to @",OF.util.accent()..entry.name))
return
end
local jz=OF.net.group_move_locked(am(mode))
if jz~=nil then
OF.util.report(false,jz)
return
end
local iO=0
for _,hG in ipairs(am(mode))do
if OF.net.send_to_position(hG,entry.point)then iO=iO+1 end
end
local moved=iO>0
local why=nil
if not moved then why="Nobody could be moved."end
OF.net.report_move(moved,why,
OF.lang.fill("Sent @ player(s) to @.",iO,entry.name))
end
local function iP(mode)
if mode=="everyone"then
return OF.lang.t("loads this level for the whole lobby")
end
if mode=="selected"then
return OF.lang.t("sends the ticked names to this level")
end
if mode=="player"then
return OF.lang.t("sends that one player to this level")
end
if mode=="run"then
return OF.lang.t("starts the race here - everybody in the lobby is warped in")
end
if mode=="round"then
return OF.lang.t("the next round is played here; nobody moves yet")
end
if mode=="pipe"then
return OF.lang.t("the Forge pipe leads here; nobody moves yet")
end
return OF.lang.t("takes you there alone; the lobby stays where it is")
end
local function gF()
local rows={}
local mode=panel.levelMode
local lJ=panel.level_aim(mode)
if lJ~=nil then table.insert(rows,lJ)end
if panel.group~=nil and panel.group~=""then
table.insert(rows,J(OF.lang.t(panel.group)))
end
local hH=OF.mapgrid~=nil and type(OF.mapgrid.travel_card)=="function"
and OF.mapgrid.TRAVEL_MODES[mode]==true
local function add(co,group)
local entry=co
local gG=co.point==nil and OF.util.asks(OF.romhack,"level_name")
and OF.romhack.level_name(co.level,co.area)or nil
if gG~=nil and gG~=co.name then
entry={}
for k,v in pairs(co)do entry[k]=v end
entry.name=gG
end
local bV=""
if mode=="run"then
local best=OF.speedrun.personal_best(entry.level)
if best~=nil then bV="   (best "..OF.speedrun.format_time(best)..")"end
end
if group==OF.MODEMAP_GROUP and entry.modes~=nil and#entry.modes>0 then
bV=bV.."   ["..tostring(entry.modes[1])
..(#entry.modes>1 and(" +"..(#entry.modes-1))or"").."]"
end
if mode~="run"and mode~="round"and OF.util.asks(OF.venues,"travel_suffix")then
bV=bV..OF.venues.travel_suffix(entry.level,entry.area)
end
local gH,refused=false,false
if mode=="run"and OF.util.asks(OF.speedrun,"door_offers")then
refused=not OF.speedrun.door_offers(entry.level,panel.runKind)
end
if mode=="round"then
refused=entry.point~=nil
or(OF.util.asks(OF.gamemodes,"accepts_level")
and not OF.gamemodes.accepts_level(panel.modeKey,entry))
local kx=OF.gamemodes~=nil and OF.gamemodes.levelChoice or nil
gH=kx~=nil and kx.level==entry.level
and(kx.area or 1)==(entry.area or 1)
end
if not refused then
table.insert(rows,G(row(
mode=="round"and panel.tick(gH,entry.name..bV)
or(entry.name..bV),255,255,255,function()
local mw,why=panel.aim_check(mode)
if why~=nil then OF.util.report(false,why)end
if not mw then return end
if entry.point~=nil then
eW(entry,mode)
panel.close()
return
end
if mode=="pipe"then
if OF.util.asks(OF.forge,"pipe_choose")
and OF.util.report(OF.forge.pipe_choose(entry))then
panel.levelMode="everyone"
panel.go(OF.forge.pipe_back())
end
return
end
if mode=="run"then
if not OF.util.report(OF.speedrun.start_level(entry,0))then return end
panel.close()
return
end
if mode=="round"then
if gH then
if OF.util.asks(OF.gamemodes,"set_level")then
OF.gamemodes.set_level(nil)
OF.notify.show("The next round has no level picked.",
"info",4)
end
elseif OF.util.asks(OF.gamemodes,"set_level")
and OF.gamemodes.set_level(entry)then
OF.notify.show("The next round is on @.","info",4,
entry.name)
end
panel.levelMode="everyone"
panel.go(OF.util.asks(OF.gamemodes,"place_door")
and OF.gamemodes.place_door()or"speedrun")
return
end
local nv=OF.util.destination_act(entry)
if mode=="everyone"then
if not OF.util.report(OF.net.warp_everyone(entry.level,entry.area,
nv))then
return
end
OF.net.report_move(true,nil,
OF.lang.fill("Loading @ for everybody.",entry.name))
panel.close()
return
end
if mode=="self"then
OF.net.warp_local(entry.level,entry.area,nv)
panel.close()
return
end
local iQ,refusal=0,nil
for _,hI in ipairs(am(mode))do
local ok,why=OF.net.warp_player(hI,entry.level,
entry.area,nv)
if ok then iQ=iQ+1 elseif refusal==nil then refusal=why end
end
if iQ>0 then
OF.net.report_move(true,nil,
OF.lang.fill("Sent @ player(s) to @.",iQ,entry.name))
panel.close()
else
OF.util.report(false,refusal or OF.lang.t("Nobody could be sent."))
end
end),iP(mode)))
if hH then
local built=rows[#rows]
built.mapCard=OF.mapgrid.travel_card(entry,group)
if built.key==nil then
built.key="travel:lv"..tostring(entry.level).."a"..tostring(entry.area or 1)
end
end
end
end
if OF.mapgrid~=nil and panel.group==OF.mapgrid.ALL then
local nx={}
for _,group in ipairs(OF.util.level_groups())do
if group~=OF.WAYPOINT_GROUP then
local jA=false
for _,gI in ipairs(OF.util.levels_in_group(group))do
local ny=tostring(gI.level)..":"..tostring(gI.area or 1)
if not nx[ny]then
nx[ny]=true
if not jA then
table.insert(rows,J(OF.lang.t(group)))
jA=true
end
add(gI,group)
end
end
end
end
else
for _,nz in ipairs(OF.util.levels_in_group(panel.group))do add(nz,panel.group)end
end
table.insert(rows,R())
return rows
end
local function h3(need,key)
return G(O(panel.with_key(N(need,
OF.lang.t("Aimed at"),
255,255,255,function()
panel.aim_at(panel.next_aim())
end),key),panel.aim_label(panel.aimed_at())),
OF.lang.t("who every press on this page goes to; it is kept when you leave"))
end
panel.aim_row=h3
function panel.aim_fixed(who)
return O(J(OF.lang.t("Aimed at")),tostring(who or""))
end
function panel.level_aim(mode)
if mode=="round"or mode=="pipe"then return nil end
if mode=="selected"or mode=="everyone"then
return panel.aim_fixed(panel.aim_label(mode))
end
if mode=="run"then
return panel.aim_fixed(panel.aim_name("everyone"))
end
if mode=="player"then
local p9=OF.util.local_from_global(panel.selected)
if p9~=nil and gNetworkPlayers[p9]~=nil then
return panel.aim_fixed(gNetworkPlayers[p9].name)
end
return panel.aim_fixed(panel.aim_name("player"))
end
return panel.aim_fixed(panel.aim_name("self"))
end
local function eX(rows,list,rX,pb,rI,pc)
if pc then
table.insert(rows,h3("powerup_self","givetarget"))
end
end
function panel.deed_track(key,ek)
local rY=OF.powerups
if rY.staying(key)then
return ek,ek,OF.lang.t("until it is switched off")
end
if ek>1 then
return(rY.step(key)or 1)-1,ek,OF.lang.t(rY.step_name(key)or"")
end
return 0,ek,OF.lang.t("the usual time")
end
function panel.deed_track_set(key,lK,wanted)
local rZ=OF.powerups
wanted=math.floor(tonumber(wanted)or 0)
if wanted>=lK then return rZ.set_stays(key,true)end
rZ.set_stays(key,false)
if lK>1 then return rZ.set_step(key,wanted+1)end
return true
end
local function bg(rows,list,need,qa,ax)
local group,sub=nil,nil
local mx=(not ax)and am(panel.aimed_at())or nil
local function fS()
if ax and OF.util.asks(OF.cheats,"page_rows")then
for _,built in ipairs(OF.cheats.page_rows(panel,"powerups"))do
table.insert(rows,built)
end
end
end
local function h4(shelf)
if not ax then return end
if shelf=="Gadgets"then fS()return end
if OF.util.asks(OF.cheats,"home_rows")then
for _,built in ipairs(OF.cheats.home_rows(panel,"powerups",shelf))do table.insert(rows,built)end
end
local nA=(shelf=="Caps"and"caps")or(shelf=="Toys"and"toys")or nil
if nA~=nil and OF.util.asks(OF.rules,"rows_for")then
for _,built in ipairs(OF.rules.rows_for(panel,nA,true))do
table.insert(rows,built)
end
end
end
local function el(entry)
local r,g,b=255,255,255
if entry.kind=="bad"then r,g,b=255,120,120 end
if entry.kind=="warn"then r,g,b=255,200,120 end
local text=OF.lang.t(entry.name)
local cx,dh,jB=false,false,false
local h5,eo,di=nil,false,0
if OF.powerups.is_toggle(entry)then
if ax then
cx=true
dh=OF.powerups.room_on(entry.key)
local lL=OF.powerups.mine_state(entry.key)
h5=panel.mine_shown(lL,dh)
eo=panel.mine_marked(lL)
di=OF.powerups.in_force(entry.key)
if di>0 then
r,g,b=OF.util.gold().r,OF.util.gold().g,OF.util.gold().b
end
else
local on,off=0,0
for _,who in ipairs(mx or{})do
if OF.powerups.toggled_on(who,entry)then on=on+1
else off=off+1 end
end
if on>0 then
r,g,b=OF.util.gold().r,OF.util.gold().g,OF.util.gold().b
end
if on>0 and off>0 then text=panel.tick_some(text)
else text=panel.tick(on>0 and off==0,text)end
end
elseif OF.powerups.can_stay(entry)then
end
local function dU(target)
local my,why=panel.aim_check(target)
if why~=nil then OF.util.report(false,why)end
if not my then return end
local iR,why,qb=
OF.powerups.give_many(am(target),entry.key)
if iR==0 then
OF.util.report(false,why or OF.lang.t("Nobody could be given that."))
return
end
local ep=qb or entry
if ax and target~="self"then
if OF.powerups.is_toggle(ep)
or OF.powerups.staying(ep.key)then
OF.notify.show("Switched @ for @ player(s).","info",4,
OF.lang.t(ep.name),iR)
else
OF.notify.show(qa,"info",4,OF.lang.t(ep.name),iR)
end
end
panel.close()
end
local built
if ax then
local lM=OF.powerups.step_count(entry)
local function iS(from)
if lM<=1 then return from>0 and 0 or 1 end
local at=from+1
if at>lM then at=0 end
return at
end
built=panel.two_box({
boxes=cx,
lobbyOn=dh,
lobbySome=jB,
mineBox=h5,
name=text,
lobbyNeed="powerup_other",
mineNeed="powerup_self",
r=r,g=g,b=b,
onLobby=function()
if not cx then dU("everyone")return end
local at=iS(OF.powerups.room_stop(entry.key)or 0)
local ok,why=OF.powerups.set_room_stop(entry.key,at)
if not OF.util.report(ok,why)then return end
OF.notify.show(at>0 and"@ is on for everybody."
or"@ is off for everybody.","info",4,
OF.lang.t(entry.name))
end,
onMine=function()
if not cx then dU("self")return end
OF.util.report(OF.powerups.set_mine(entry.key,
panel.next_mine(OF.powerups.mine_state(entry.key),
dh)))
end,
})
else
built=N(need,text,r,g,b,function()
dU(panel.aimed_at())
end)
end
built=G(built,OF.powerups.row_note(entry))
local dj=OF.powerups.step_count(entry)
if not ax and OF.powerups.can_stay(entry)then
local at,qc,qd=panel.deed_track(entry.key,dj)
built=O(built,qd)
built=aA(built,at,qc,function(wanted)
OF.util.report(panel.deed_track_set(entry.key,dj,wanted))
end)
elseif dj>1 then
local cT=OF.powerups.step_name(entry.key)or""
if ax and cx then
local pd=OF.powerups.mine_state(entry.key)
if pd==false then
cT=panel.two_box_level(OF.lang.t(panel.standby_word(entry.key)),true)or cT
elseif di>0 then
cT=panel.two_box_level(OF.lang.t(
OF.powerups.step_name_at(entry.key,di)or cT),
eo)or cT
elseif OF.util.asks(OF.powerups,"slider_at")then
local at=OF.powerups.slider_at(entry.key,panel.may("powerup_other"))
cT=at>0 and OF.lang.t(OF.powerups.step_name_at(entry.key,at)
or cT)or OF.lang.t("off")
end
end
built=O(built,cT)
if ax and cx and OF.util.asks(OF.powerups,"slider_at")then
local at,jC=OF.powerups.slider_at(entry.key,
panel.may("powerup_other"))
built=aA(built,at,dj,function(wanted)
OF.util.report(OF.powerups.slider_set(entry.key,wanted,jC))
end)
if OF.powerups.mine_state(entry.key)~=nil then
local room=OF.powerups.room_stop(entry.key)or 0
built=panel.lobby_marker(built,room,
room>0 and OF.lang.t(OF.powerups.step_name_at(entry.key,room)or"")or nil)
end
else
built=aA(built,(OF.powerups.step(entry.key)or 1)-1,
dj-1,function(wanted)
OF.util.report(OF.powerups.set_step(entry.key,wanted+1))
end)
built.deedStops={key=entry.key,rungs=dj}
end
elseif ax and cx
and OF.powerups.mine_state(entry.key)==false then
built=O(built,
panel.two_box_level(OF.lang.t(panel.standby_word(entry.key)),true)or"")
elseif entry.counted then
local at=OF.powerups.amount_of(entry.key)
built=O(built,tostring(OF.powerups.AMOUNTS[at]))
if OF.perms.can("powerup_tune")then
built=aA(built,at-1,#OF.powerups.AMOUNTS-1,function(wanted)
OF.util.report(OF.powerups.set_row_amount(entry.key,wanted+1))
end)
end
elseif OF.powerups.can_stay(entry)then
if ax then
built=O(built,OF.powerups.staying(entry.key)
and OF.lang.t("until it is switched off")
or OF.lang.t("the usual time"))
end
built=aA(built,
OF.powerups.staying(entry.key)and 1 or 0,1,
function(wanted)
OF.util.report(OF.powerups.set_stays(entry.key,wanted==1))
end)
elseif entry.timed and list~=OF.powerups.ACTIONS
and OF.powerups.howLong~=3 then
built=O(built,"x"..tostring(OF.powerups.LENGTHS[OF.powerups.howLong]))
end
if not ax and built~=nil then built.dialQuiet=true end
if ax and built~=nil and built.altAction~=nil
and OF.util.asks(OF.quickslots,"can_hold")and OF.quickslots.can_hold(entry.key)then
built.quickKey=entry.key
built.help=OF.quickslots.row_help(entry.key,built.help)
end
if OF.powerups.locked(entry.key)then
local ky=panel.locked_row(OF.lang.t(entry.name),
OF.powerups.lock_key(entry.key))
if entry.note~=nil then ky=panel.with_help(ky,OF.lang.t(entry.note))end
built=ky
end
if ax and built~=nil then built.slotKey=entry.key end
table.insert(rows,built)
if ax and entry.key=="propeller"and OF.util.asks(OF.modifiers,"two_box_row")
and OF.modifiers.BY_KEY.cloud~=nil then
local bj=OF.modifiers.two_box_row(panel,OF.modifiers.BY_KEY.cloud)
if bj~=nil and bj.altAction~=nil
and OF.util.asks(OF.quickslots,"can_hold")and OF.quickslots.can_hold("cloud")then
bj.quickKey="cloud"
bj.help=OF.quickslots.row_help("cloud",bj.help)
end
table.insert(rows,bj)
if OF.modifiers.BY_KEY.charbox~=nil then
table.insert(rows,OF.modifiers.two_box_row(panel,OF.modifiers.BY_KEY.charbox))
end
end
end
if ax then
for _,entry in ipairs(list)do
if entry.top and OF.powerups.on_menu(entry)then el(entry)end
end
end
for _,entry in ipairs(list)do
if OF.powerups.on_menu(entry)and not(ax and entry.top)then
if entry.group~=group then
if group~=nil then h4(group)end
group=entry.group
sub=nil
table.insert(rows,P(OF.lang.t(group or"Powerups")))
end
if entry.sub~=sub then
sub=entry.sub
if sub~=nil then
table.insert(rows,aU(OF.lang.t(sub)))
end
end
el(entry)
end
end
if group~=nil then h4(group)end
end
function panel.standby_word(key)
if OF.util.asks(OF.quickslots,"dir_of")and OF.quickslots.dir_of(key)~=nil then return"standby"end
return"off"
end
local function eY()
local rows={}
table.insert(rows,panel.page_reset_row("powerups",function()return OF.powerups.reset_page()end))
table.insert(rows,J(OF.lang.t(
"A hands this to everybody, Z hands it to you.")))
if OF.util.asks(OF.powerups,"step_use_button")then
OF.powerups.load_use_button()
local pick=OF.powerups.use_choice()
table.insert(rows,panel.with_help(panel.with_right(
panel.row(OF.lang.t("Use power-ups with"),255,255,255,
function()OF.powerups.step_use_button()end),
OF.lang.t(pick.name)),
OF.lang.t("your own button for every power-up's use - B keeps the punch, the rest leave B to the game")))
end
table.insert(rows,J(OF.lang.t(OF.powerups.ONE_AT_A_TIME)))
if OF.util.asks(OF.quickslots,"HOW")then
table.insert(rows,J(OF.lang.t(OF.quickslots.HOW)))
end
bg(rows,OF.powerups.LIST,nil,"Gave @ to @ player(s).",
true)
rows=panel.slot_pops(rows)
OF.powerups.say_group_help(rows)
table.insert(rows,R())
return rows
end
function panel.slot_pops(rows)
local nB=OF.powerups
if not OF.util.asks(nB,"slot_of")then return rows end
local function qe(r)
if r.slotKey==nil or r.heading or r.slider~=nil then return nil end
local s=nB.slot_of(r.slotKey)
if s==nB.SLOT_FLOWER or s==nB.SLOT_BODY then return s end
return nil
end
local function on(key)
return(nB.wearing~=nil and nB.wearing(key))or(nB.carries~=nil and nB.carries(key))
end
local function make(name,items,help)
local lN="off"
for _,it in ipairs(items)do
it.popKeeps=true
if on(it.slotKey)then
for _,e in ipairs(nB.LIST)do if e.key==it.slotKey then lN=OF.lang.t(e.name)end end
end
end
local built=G(panel.pop_row(name,items),help)
return O(built,lN)
end
local out,gJ,eq,shelf,aM,cp={},{},nil,nil,{},nil
local function dM()
if#aM>=2 then
out[cp]=make(OF.lang.fill("@...",shelf),aM,
OF.lang.t("one thing in the fists at a time - a pick takes the place of the last"))
elseif#aM==1 then
out[cp]=aM[1]
end
aM,cp={},nil
end
for _,r in ipairs(rows)do
if r.heading and r.sub~=true then
dM()
shelf=OF.util.plain(tostring(r.text or""))
end
local s=qe(r)
if s==nB.SLOT_FLOWER then
if cp==nil then out[#out+1]=false cp=#out end
aM[#aM+1]=r
elseif s==nB.SLOT_BODY then
if eq==nil then out[#out+1]=false eq=#out end
gJ[#gJ+1]=r
else
out[#out+1]=r
end
end
dM()
if eq~=nil then
out[eq]=(#gJ>=2)and make(OF.lang.t("Shape you take..."),gJ,
OF.lang.t("one shape at a time - a pick takes the place of the last"))or gJ[1]
end
local er={}
for _,r in ipairs(out)do if r~=false then er[#er+1]=r end end
local kept={}
for i,r in ipairs(er)do
local lO=er[i+1]
if not(r.heading and r.sub~=true and(lO==nil or(lO.heading and lO.sub~=true)or lO.exit))then
kept[#kept+1]=r
end
end
return kept
end
function panel.pop_from_stops(built,lP,now,pick)
if built==nil or built.action==nil or#lP<2 then return built end
local items,lQ={},nil
for _,st in ipairs(lP)do
local at=st.at
local it=G(row(st.name,255,255,255,function()pick(at)end),st.help or built.help)
it.feature,it.needs,it.hostOnly=built.feature,built.needs,built.hostOnly
it.lineText=OF.util.plain(tostring(built.text or""))..": "..OF.util.plain(tostring(st.name))
items[#items+1]=it
if at==now then lQ=st.name end
end
local out=panel.pop_row(built.text,items,built.r,built.g,built.b)
out.key,out.help,out.feature,out.needs,out.dialQuiet=built.key,built.help,built.feature,built.needs,built.dialQuiet
return O(out,lQ or"")
end
panel.DEED_STOP_PICKS={wound={1,2,4,7,8,9}}
panel.DEED_HEAD_POPS={
["Off the ground"]="Up and away...",["Mischief"]="Stop them in their tracks...",
["Punishment"]="Hurt them...",["What they lose"]="Take from them...",
}
function panel.deed_pops(rows)
local rJ=OF.powerups
local out={}
for _,r in ipairs(rows)do
local ds=r.deedStops
if ds~=nil and r.action~=nil then
local qf=r.action
local picks=panel.DEED_STOP_PICKS[ds.key]
local iT={}
for at=1,ds.rungs do
local keep=picks==nil
for _,k in ipairs(picks or{})do if k==at then keep=true end end
if keep then iT[#iT+1]={name=OF.lang.t(rJ.step_name_at(ds.key,at)or tostring(at)),at=at}end
end
local now=rJ.step(ds.key)or 1
if picks~=nil then
local best,pJ=picks[1],99
for _,k in ipairs(picks)do
if math.abs(k-now)<pJ then best,pJ=k,math.abs(k-now)end
end
if best~=now then rJ.set_step(ds.key,best)now=best end
end
local key=ds.key
out[#out+1]=panel.pop_from_stops(r,iT,now,function(at)
rJ.set_step(key,at)
qf()
end)
else
out[#out+1]=r
end
end
local bD,i={},1
while i<=#out do
local r=out[i]
bD[#bD+1]=r
i=i+1
if r.heading==true and r.sub~=true then
local qg=OF.util.plain(tostring(r.text or""))
local name=nil
for k,v in pairs(panel.DEED_HEAD_POPS)do
if string.sub(qg,1,#OF.lang.t(k))==OF.lang.t(k)then name=OF.lang.t(v)end
end
local gK,j={},i
while j<=#out and out[j].heading~=true and out[j].exit~=true do
gK[#gK+1]=out[j]
j=j+1
end
local f3={}
for _,x in ipairs(gK)do if panel.plain_action(x)then f3[#f3+1]=x end end
if name~=nil and#f3>=2 then
local jD=false
for _,x in ipairs(gK)do
if panel.plain_action(x)then
if not jD then
bD[#bD+1]=G(panel.pop_row(name,f3),r.help)
jD=true
end
else
bD[#bD+1]=x
end
end
else
for _,x in ipairs(gK)do bD[#bD+1]=x end
end
i=j
end
end
return bD
end
function panel.plain_action(r)
if type(r)~="table"or r.heading or r.exit or r.slider~=nil or r.altAction~=nil
or r.ticks==true or type(r.pop)=="table"then
return false
end
if r.action==nil and not(r.hostOnly or r.needs~=nil)then return false end
local text=OF.util.plain(tostring(r.confirming or r.text or""))
if string.match(text,"^%[")or string.match(text,"%.%.%.$")then return false end
if r.right~=nil and r.right~=""then return false end
return true
end
function panel.pop_sections(rows,join)
local f4,at={},1
while at<=#rows do
local r=rows[at]
if r.heading==true and r.sub==true then
local items,j,lR={},at+1,true
while j<=#rows and rows[j].heading~=true and rows[j].exit~=true do
if not panel.plain_action(rows[j])then lR=false end
items[#items+1]=rows[j]
j=j+1
end
if lR and#items>=2 then
f4[#f4+1]={from=at,to=j-1,name=OF.util.plain(tostring(r.text)),
items=items,help=r.help}
end
at=j
else
at=at+1
end
end
local gL={}
for _,nC in ipairs(f4)do gL[nC.name]=nC end
for _,pair in ipairs(join or{})do
local a,b=gL[OF.lang.t(pair[1])],gL[OF.lang.t(pair[2])]
if a~=nil and b~=nil then
local items={}
for _,it in ipairs(a.items)do items[#items+1]=it end
for _,it in ipairs(b.items)do items[#items+1]=it end
b.items,b.rowName=items,OF.lang.t(pair[3])
a.dropped=true
end
end
local out,i,dV={},1,1
while i<=#rows do
local cU=f4[dV]
if cU~=nil and i==cU.from then
if not cU.dropped then
local name=cU.rowName or(cU.name.."...")
out[#out+1]=G(panel.pop_row(name,cU.items),cU.help)
end
i=cU.to+1
dV=dV+1
else
out[#out+1]=rows[i]
i=i+1
end
end
return out
end
local function iU()
local target=panel.aimed_at()
local rows={}
eX(rows,OF.powerups.ACTIONS,false,nil,"none",true)
local need="powerup_other"
if target=="self"then need="powerup_self"end
bg(rows,OF.powerups.ACTIONS,need,"Did @ to @ player(s).")
OF.powerups.say_group_help(rows)
rows=panel.pop_sections(rows,{{"Pratfalls","An ending of its own","Pratfalls and endings..."}})
rows=panel.deed_pops(rows)
table.insert(rows,R())
return rows
end
local bp={}
function bp.rows(part)
local rows={}
for _,r in ipairs(OF.cheats.build_rows(panel,part))do
if r.heading==true and r.sub==true then
table.insert(rows,G(P(r.text),r.help))
else
table.insert(rows,r)
end
end
table.insert(rows,R())
return rows
end
function panel.reset_readouts_page()
local ok=OF.cheats.reset_page("readouts")
if OF.util.asks(OF.rules,"reset_page")then OF.rules.reset_page("readouts")end
return ok,OF.perms.can("cheats_lobby")and"This page is back to its defaults, your own boxes off."
or"Your own boxes on this page are off - the lobby's ask a higher rank."
end
function bp.readouts()
local rows=bp.rows("readouts")
table.insert(rows,1,panel.page_reset_row("readouts",panel.reset_readouts_page))
if OF.util.asks(OF.rules,"rows_for")then
local back=table.remove(rows)
for _,r in ipairs(OF.rules.rows_for(panel,"readouts"))do
table.insert(rows,r)
end
table.insert(rows,back)
end
if OF.util.asks(OF.markers,"readout_rows")then
local back=table.remove(rows)
for _,r in ipairs(OF.markers.readout_rows(panel))do
table.insert(rows,r)
end
table.insert(rows,back)
end
return rows
end
function panel.body_reset()
return a4("body","body",panel.cheat_reset("body"))
end
function panel.body_rows()
local rows={}
for _,r in ipairs(OF.util.asks(OF.modifiers,"build_rows")
and OF.modifiers.build_rows(panel,"body")or{})do
table.insert(rows,r)
end
for _,r in ipairs(OF.util.asks(OF.rules,"rows_for")
and OF.rules.rows_for(panel,"body",true)or{})do
table.insert(rows,r)
end
panel.home_cheats(rows,"body")
return rows
end
local function es()
local rows={}
table.insert(rows,G(N("waypoint_save",OF.lang.t("+ Save my position here"),120,255,120,function()
local point=OF.waypoints.save_here(nil)
if point~=nil then
OF.notify.show("Saved waypoint @","info",4,point.name)
end
end),OF.lang.t("remembers exactly where you are standing, to come back to")))
if#OF.waypoints.list()>0 then
table.insert(rows,G(aC("teleport_other",
OF.lang.t("Share all of these with the lobby"),255,215,0,function()
OF.util.report(OF.waypoints.share_all(0))
end,function()
OF.util.report(OF.waypoints.share_all(0))
end),OF.lang.t("hands your saved spots to everybody in the lobby")))
end
for _,point in ipairs(OF.waypoints.list())do
local qh=point.slot
table.insert(rows,G(O(row(point.name,
255,255,255,function()
panel.waypoint=qh
go("waypoint")
end),OF.util.level_name(point.level,point.area)),
OF.lang.t("what is saved here, and who can be sent to it")))
end
if OF.util.asks(OF.doorways,"build_rows")then
for _,r in ipairs(OF.doorways.build_rows(panel))do
table.insert(rows,r)
end
end
table.insert(rows,R())
return rows
end
local function eZ()
local point=nil
for _,candidate in ipairs(OF.waypoints.list())do
if candidate.slot==panel.waypoint then point=candidate end
end
if point==nil then
return{J(OF.lang.t("That waypoint is gone.")),R()}
end
local rows={
J(point.name.."  -  "..OF.util.level_name(point.level,point.area)),
J(OF.waypoints.numbers(point),170,190,215),
G(N("waypoint_use",OF.lang.t("Go there"),255,255,255,function()
OF.net.teleport_to_position(point)
panel.close()
end),OF.lang.t("takes you there alone; the lobby stays where it is")),
}
table.insert(rows,G(N("teleport_other",OF.lang.t("Send everybody there"),255,255,255,function()
local ok,why=OF.net.send_everyone_to_position(point)
OF.net.report_move(ok,why,
OF.lang.fill("Sent everybody to @",OF.util.accent()..point.name))
panel.close()
end),OF.lang.t("puts the whole lobby on this exact spot")))
local dW=panel.selection_count()
if dW>0 then
table.insert(rows,G(N("teleport_other",OF.lang.fill("Send the @ selected there",dW),
255,255,255,function()
local ok,why
for _,hJ in ipairs(panel.selection_list())do
local qi,reason=OF.net.send_to_position(hJ,point)
if ok==nil then ok,why=qi,reason end
end
OF.net.report_move(ok,why,
OF.lang.fill("Sent @ player(s) to @.",dW,point.name))
panel.close()
end),OF.lang.t("puts the ticked names on this exact spot")))
end
table.insert(rows,G(ap("delwp"..point.slot,
OF.lang.t("Delete this waypoint"),255,140,90,function()
OF.waypoints.delete(point.slot)
go("waypoints")
end),OF.lang.t("forgets this spot; the level itself is untouched")))
table.insert(rows,R())
return rows
end
local gM=16
local cq=8
panel.changes=panel.changes or{}
local function fC()
return OF.util.optional("get_global_timer",0)or 0
end
local function aG(built)
if built==nil then return nil end
if built.key~=nil and built.key~=""then return tostring(built.key)end
local text=OF.util.plain(tostring(built.text or""))
local cut
repeat
text,cut=string.gsub(text,"^%[[xX%s%-]%]%s*","")
until cut==0
local name=string.match(text,"^(.-): ")
if name~=nil and name~=""then text=name end
if text==""then return nil end
return text
end
panel.stable_key=aG
function panel.box_word(box,qj)
if box=="x"or box=="X"then return OF.lang.t("on")end
if box=="-"then
if qj=="mine"then return OF.lang.t("off")end
return OF.lang.t("some")
end
return OF.lang.t("off")
end
local function bt(built)
if built==nil then return nil end
if built.slider~=nil and built.slider.value~=nil then
return tostring(built.slider.value)
end
local iV=built.right
if iV~=nil and iV~=""then
return OF.util.plain(tostring(iV))
end
local text=OF.util.plain(tostring(built.text or""))
local gN,mz=string.match(text,"^%[([xX%s%-])%]%s*%[([xX%s%-])%]")
if gN~=nil then
return OF.lang.fill("@ / @",panel.box_word(gN,"lobby"),
panel.box_word(mz,"mine"))
end
local tick=string.match(text,"^%[([xX%s%-])%]")
if tick=="x"or tick=="X"then return OF.lang.t("on")end
if tick==" "then return OF.lang.t("off")end
if tick=="-"then return OF.lang.t("some")end
local value=string.match(text,"^.-: (.*)$")
if value~=nil and value~=""then return value end
return text
end
panel.row_value=bt
local function kz(built)
return OF.util.row_key((built~=nil and built.text)or"")
end
local function e_(before,after)
before,after=tostring(before or""),tostring(after or"")
if before==""or after==""then return before,after end
local gO=math.min(#before,#after)
local cb=0
while cb<gO
and string.sub(before,cb+1,cb+1)
==string.sub(after,cb+1,cb+1)do
cb=cb+1
end
local cy=0
while cy<gO-cb
and string.sub(before,#before-cy,#before-cy)
==string.sub(after,#after-cy,#after-cy)do
cy=cy+1
end
local a=string.sub(before,cb+1,#before-cy)
local b=string.sub(after,cb+1,#after-cy)
a=string.match(a,"^%s*(.-)%s*$")
b=string.match(b,"^%s*(.-)%s*$")
if a==""or b==""then return before,after end
return a,b
end
panel.differing_part=e_
function panel.change_snapshot()
if panel.page=="changed"then return nil end
if panel.confirm~=nil then return nil end
local built=panel.rows~=nil and panel.rows[panel.cursor]or nil
if built==nil then return nil end
if built.heading==true or built.exit==true then return nil end
local key=aG(built)
if key==nil then return nil end
return{
page=panel.page,
key=key,
feature=built.feature,
value=bt(built),
slider=built.slider~=nil and built.slider.value or nil,
}
end
function panel.drop_change(page,key)
for index,nD in ipairs(panel.changes)do
if nD.page==page and nD.key==key then
table.remove(panel.changes,index)
return true
end
end
return false
end
function panel.note_change(before)
if before==nil then return false end
if panel.page~=before.page then return false end
if panel.confirm~=nil then return false end
local now=nil
for _,built in ipairs(panel.rows or{})do
if aG(built)==before.key then
now=built
break
end
end
if now==nil then return false end
local after=bt(now)
if after==nil or after==before.value then return false end
local entry=nil
for index,nE in ipairs(panel.changes)do
if nE.page==before.page and nE.key==before.key then
entry=table.remove(panel.changes,index)
break
end
end
if entry==nil then
entry={
page=before.page,
key=before.key,
first=before.value,
firstSlider=before.slider,
}
end
entry.feature=before.feature
entry.name=kz(now)
entry.value=after
entry.at=fC()
if entry.value==entry.first then return false end
table.insert(panel.changes,1,entry)
while#panel.changes>gM do
table.remove(panel.changes)
end
return true
end
function panel.forget_changes()
panel.changes={}
panel.putBackSaid=nil
end
local function gP(frame)
if frame==nil then return""end
local seconds=math.floor((fC()-frame)/30)
if seconds<0 then return""end
if seconds<60 then return OF.lang.t("just now")end
local e0=math.floor(seconds/60)
if e0<60 then return OF.lang.fill("@ min ago",e0)end
return OF.lang.fill("@ h ago",math.floor(e0/60))
end
panel.how_long_ago=gP
panel.searchWord=nil
panel.searchRows=nil
local function gQ()
local rows={}
if panel.searchWord==nil or panel.searchWord==""then
table.insert(rows,J(OF.lang.t("Search from chat, then press the row that says to show these.")))
table.insert(rows,R())
return rows
end
table.insert(rows,J(OF.lang.fill("Matching '@'",panel.searchWord)))
for _,r in ipairs(panel.searchRows or{})do
table.insert(rows,r)
end
if#(panel.searchRows or{})==0 then
table.insert(rows,J(OF.lang.t("Nothing matches.")))
end
table.insert(rows,R())
return rows
end
local function gR()
local rows={}
local tier=OF.util.asks(OF.perms,"my_tier")and OF.perms.my_tier()or 0
if panel.activeFor~=tier then panel.activeRows=nil end
if panel.activeRows==nil and panel.refresh_active~=nil then
panel.refresh_active()
end
local found=panel.activeRows or{}
local total=panel.activeCount or#found
local lS=OF.util.asks(OF.fresh,"differences")and OF.fresh.differences()or{}
if panel.activeByName==nil and panel.refresh_active~=nil then panel.refresh_active()end
local count=#lS+total
if count==0 then
table.insert(rows,J(OF.lang.t(
"Nothing in this lobby is different from a fresh one.")))
table.insert(rows,J(OF.lang.t(
"Every setting, modifier and cheat somebody changes is listed here, for everybody to read.")))
table.insert(rows,R())
return rows
end
table.insert(rows,J(OF.lang.fill(
"@ different from a fresh lobby. Everybody sees this page.",tostring(count))))
if total>0 then
table.insert(rows,G(N("twists",
OF.lang.t("Turn every modifier and cheat off"),255,140,90,
function()
local any=false
if OF.modifiers.any()then
any=true
OF.util.report(OF.modifiers.clear())
end
if OF.util.asks(OF.cheats,"any_on")and OF.cheats.any_on()then
any=true
OF.cheats.clear_local()
end
if not any then OF.util.report(false,OF.lang.t("Nothing is on."))end
end),
OF.lang.t("everything the lobby is wearing and every cheat you have on, off")))
end
local nF=panel.activeByName or{}
local group=nil
for _,d in ipairs(lS)do
if d.group~=group then
group=d.group
table.insert(rows,P(OF.lang.t(group)))
end
local real=nF[string.lower(OF.lang.t(d.name))]
if real~=nil then
real.help=OF.lang.fill("a fresh lobby: @",OF.lang.t(d.rest))
..(real.diffWhere~=nil and("  -  "..real.diffWhere)or"")
table.insert(rows,real)
else
table.insert(rows,G(panel.with_walk(O(J(OF.lang.t(d.name)),
OF.lang.t(d.now))),OF.lang.fill("a fresh lobby: @",OF.lang.t(d.rest))))
end
end
if total==0 then
table.insert(rows,R())
return rows
end
table.insert(rows,P(OF.lang.t("Switched on - press one to change it")))
for _,r in ipairs(found)do
table.insert(rows,r)
end
if total>#found then
table.insert(rows,J(OF.lang.fill(
"@ more, on the pages they live on.",tostring(total-#found))))
end
table.insert(rows,R())
return rows
end
local function fT()
local rows={}
local e1=OF.chatlog.entries
for i=1,#e1 do
local e=e1[i]
local line=panel.log_line(e.time,OF.chatlog.who_of(e),e.message,e.r,e.g,e.b)
line.nameRaw=e.nameRaw
table.insert(rows,G(line,
OF.lang.t("one line of this lobby's chat, the oldest at the top")))
end
if#e1==0 then
table.insert(rows,J(OF.lang.t("Nothing logged yet.")))
end
table.insert(rows,G(ap("clearlog",OF.lang.t("Clear log"),255,140,90,function()
OF.chatlog.clear()
panel.scroll=0
end),OF.lang.t("empties this list on your machine; nobody else is affected")))
table.insert(rows,R())
return rows
end
local function iW()
local rows={}
if not OF.util.is_host()then
table.insert(rows,J(OF.lang.t("The ban list is the host's - ask them.")))
table.insert(rows,R())
return rows
end
for _,entry in ipairs(OF.jail.ban_list())do
table.insert(rows,G(O(
T("ban","unban_"..entry.id,
OF.lang.fill("Unban @ (releases and sends home)",entry.name)
.."  "..(OF.jail.is_name_ban(entry.id)
and OF.lang.t("(on the name)")
or OF.lang.t("(on their account)")),
255,255,255,function()
if OF.util.report(OF.jail.unban(entry.id))then
OF.notify.show("Unbanned @.","info",4,entry.name)
end
end),
OF.jail.until_text(entry.expires)),
OF.jail.reason_text(entry.reason)))
end
if#rows==0 then
table.insert(rows,J(OF.lang.t("No bans.")))
end
table.insert(rows,R())
return rows
end
local function e2()
local rows={}
if not OF.util.is_host()then
table.insert(rows,J(OF.lang.t("The warning list is the host's - ask them.")))
table.insert(rows,R())
return rows
end
local fD=OF.jail.escalates()
table.insert(rows,G(O(N("mute",
OF.lang.t("Warnings turn into a punishment by themselves"),
255,220,120,function()
OF.util.report(OF.jail.set_escalates(not OF.jail.escalates()))
end),
fD and OF.lang.t("yes")or OF.lang.t("no")),
OF.jail.warn_ladder_text()))
if fD then
table.insert(rows,J(OF.lang.t(
"A first warning is only a word. The player is told each time.")))
table.insert(rows,OF.jail.warn_rung_row(panel,"mute"))
table.insert(rows,OF.jail.warn_rung_row(panel,"jail"))
else
table.insert(rows,J(OF.lang.t(
"Nothing happens on its own - the count is a memory only.")))
end
table.insert(rows,OF.jail.warn_window_row(panel))
local list=OF.jail.warn_list()
if#list==0 then
table.insert(rows,J(OF.lang.t("Nobody has a warning on record.")))
table.insert(rows,R())
return rows
end
table.insert(rows,P(OF.lang.t("On record")))
for _,entry in ipairs(list)do
table.insert(rows,G(O(
J(OF.util.name_safe(entry.name),255,255,255),
OF.lang.fill("@ warning(s)",entry.count)),
OF.jail.reason_text(entry.reason)))
end
table.insert(rows,G(ap("forgiveall",
OF.lang.t("Forgive everybody - wipe every record"),160,255,160,
function()OF.util.report(OF.jail.forgive_all())end),
OF.lang.t("empties the whole warning book; press again to confirm")))
table.insert(rows,R())
return rows
end
local function hK()
local rows={}
local host=OF.util.is_host()
local list=OF.mute.list()
if OF.mute.quiet_on()then
table.insert(rows,G(J(OF.lang.fill(
"Quiet mode is on as well - only @ and above can talk at all.",
OF.perms.tier_name(OF.mute.quiet_tier())),255,176,96),
OF.lang.t("the switch for that is on Moderation, one page back")))
end
table.insert(rows,OF.mute.length_row(panel))
if not host then
table.insert(rows,J(OF.lang.t(
"Muted in this lobby. The host holds the rest - who else, and what for.")))
end
if#list==0 then
table.insert(rows,J(host and OF.lang.t("Nobody is muted.")
or OF.lang.t("Nobody in this lobby is muted.")))
table.insert(rows,R())
return rows
end
for _,entry in ipairs(list)do
local text=OF.lang.fill("Unmute @",OF.util.name_safe(entry.name or"?"))
if entry.here==nil then
text=text.."   "..OF.lang.t("(not in the lobby)")
end
local pe=OF.mute.left_text(entry)
local help
if entry.reason==nil then
help=OF.lang.t("the host holds the reason and the time for this one")
else
help=OF.mute.reason_text(entry.reason)
.." - "..OF.mute.source_text(entry.source)
local lT=OF.mute.since_text(entry.at)
if lT~=nil then
help=help..", "..OF.lang.fill("@ ago",lT)
end
end
table.insert(rows,G(O(
N("mute",text,255,255,255,function()
OF.util.report(OF.mute.lift(entry.id,entry.here))
end),pe),help))
end
table.insert(rows,G(T("mute","unmuteall",
OF.lang.t("Unmute everybody"),160,255,160,function()
OF.util.report(OF.mute.lift_all())
end),OF.lang.t("the mutes only - sentences and bans stay")))
table.insert(rows,R())
return rows
end
local function dX()
local rows={}
if not OF.util.is_host()then
table.insert(rows,J(OF.lang.t(
"The host holds the list of remembered ranks.")))
table.insert(rows,R())
return rows
end
local list=OF.ranks.remembered()
if#list==0 then
table.insert(rows,J(OF.lang.t(
"Nobody holds a rank in this lobby's file.")))
table.insert(rows,R())
return rows
end
table.insert(rows,J(OF.lang.t(
"Ranks the lobby keeps, whether or not they are here.")))
for _,entry in ipairs(list)do
local ends=OF.lang.t("for good")
if entry.expires>0 and OF.util.asks(OF.jail,"until_text")then
ends=OF.jail.until_text(entry.expires)
end
local r,g,b=OF.perms.tier_color(entry.tier)
table.insert(rows,G(O(T("ranks",
"forgetrank"..entry.id,
OF.util.plain(OF.ranks.remembered_label(entry)),r,g,b,
function()
OF.util.report(OF.ranks.forget_stored(entry.id))
end),OF.perms.tier_name(entry.tier)),
OF.lang.fill("held @ - press twice to take it back",ends)))
end
table.insert(rows,R())
return rows
end
local function hL()
local rows={}
table.insert(rows,G(T("permissions","resetperms",
OF.lang.t(panel.RESET_ROW),255,140,90,
function()
OF.util.report(OF.perms.reset())
end),
OF.lang.t("every row on this page at once, and nothing else this lobby has set")))
table.insert(rows,panel.info_row(OF.lang.t(
"Minimum rank per feature. A raises it, Z lowers it."),
OF.lang.t("the rank is on the right, in its own colour, and what the row covers is down here")))
if panel.PAGES~=nil and panel.PAGES.perms~=nil then
panel.PAGES.perms.shutOnArrival=OF.perms.GROUP_NAMES or{}
end
local reading={}
for _,group in ipairs(OF.perms.grouped_order())do
reading[#reading+1]=group
for _,e3 in ipairs(group.features)do
if group.subs~=nil and group.subs[e3]~=nil then
reading[#reading+1]={sub=true,name=group.subs[e3]}
end
reading[#reading+1]=e3
end
end
local function dY(mA,kA,built)
if built==nil then return built end
built.key="perm:"..mA
local r,g,b=OF.perms.tier_color(kA)
built.rightInk={r,g,b}
return built
end
for _,entry in ipairs(reading)do
if type(entry)=="table"and entry.sub then
table.insert(rows,aU(OF.lang.t(entry.name)))
goto continue
end
if type(entry)=="table"then
table.insert(rows,G(P(OF.lang.t(entry.name)),
OF.lang.t(entry.help)))
goto continue
end
local ak=entry
local aD=OF.perms.rank_required(ak)
local kB=OF.perms.tier_info(aD)
if OF.perms.FIXED[ak]then
table.insert(rows,dY(ak,aD,panel.with_walk(G(O(
J(OF.lang.t(OF.perms.LABELS[ak]or ak)),
OF.lang.fill("@, always",
OF.lang.t(OF.perms.tier_name(aD)))),
OF.perms.COVERS[ak]))))
goto continue
end
if OF.perms.needs_host(ak)then
table.insert(rows,dY(ak,aD,panel.with_walk(G(O(
J(OF.lang.t(OF.perms.LABELS[ak]or ak)),
OF.lang.fill("@ only",
OF.lang.t(OF.perms.tier_name(aD)))),
OF.perms.COVERS[ak]))))
goto continue
end
local built=N("permissions",
OF.lang.t(OF.perms.LABELS[ak]or ak),
kB.r,kB.g,kB.b,function()
local dZ=OF.perms.step_tier(aD,1)
if dZ==aD then
dZ=OF.perms.nearest_in_use(OF.TIER.NORMAL,1)
end
OF.util.report(OF.perms.set_required(ak,dZ))
end)
if built.action~=nil then
built.altAction=function()
local nG=OF.perms.step_tier(aD,-1)
if nG==aD then
OF.util.report(false,OF.lang.t(
"That is the lowest rung this lobby has."))
return
end
OF.util.report(OF.perms.set_required(ak,nG))
end
built.altPad=true
built.altLabel="lower"
end
table.insert(rows,dY(ak,aD,G(O(built,
OF.lang.t(OF.perms.tier_name(aD))),
OF.perms.COVERS[ak])))
::continue::
end
table.insert(rows,R())
return rows
end
function panel.reset_screen()
if panel.permsBy~="rank"then return false end
panel.permsBy=nil
return true
end
function panel.build_perms_by()
local jE=panel.permsBy=="rank"
local pick=row(OF.lang.t("Read it by"),255,220,120,function()
panel.permsBy=(panel.permsBy=="rank")and"feature"or"rank"
end)
pick=G(panel.picker_row(pick,OF.lang.t(jE and"rank"or"feature"),false),
OF.lang.t("the one ladder read from either end: what every setting needs, or what every rung may do"))
local rest=jE and OF.util.asks(OF.perms,"build_ladder_page")and OF.perms.build_ladder_page(panel)
or hL()
local rows={pick}
for _,r in ipairs(rest)do rows[#rows+1]=r end
return rows
end
function panel.turbo_rows(rows)
if not OF.util.asks(OF.input,"turbo_toggle")then return end
local at,now=OF.input.turbo_pick()
local items={}
for i,p in ipairs(OF.input.TURBO_PICKS)do
items[#items+1]=row(OF.lang.t(p.name),255,255,255,function()OF.input.set_turbo_pick(i)end)
end
table.insert(rows,panel.with_key(G(O(panel.pop_row(OF.lang.t("Rapid fire..."),items),
OF.lang.t(now.name)),
OF.lang.t("a button you hold, pressed again and again for you - nothing is sent")),"turbopick"))
if at==1 then return end
local rate=OF.input.turbo_rate()
table.insert(rows,panel.with_key(G(aA(O(
row(OF.lang.t("Repeat rate"),255,220,120,
function()OF.input.turbo_step_rate()end),
OF.lang.fill("about @ a second",string.format("%.0f",30/rate))),
OF.input.turbo_rate_stop()-1,#OF.input.TURBO_RATES-1,function(wanted)
OF.input.set_turbo_rate_stop(wanted+1)
end),
OF.lang.t("how fast a held button repeats")),"turborate"))
end
local function e4(panel)
local rows={}
if not OF.util.asks(OF.input,"panel_stop")then
table.insert(rows,J(OF.lang.t("Input is not loaded.")))
table.insert(rows,R())
return rows
end
table.insert(rows,J(OF.util.say_buttons(OF.lang.t(
"Hold Z and press L or R to jump to the next section of a long page."),true)))
local iX=OF.input.panel_stop()=="dead"
table.insert(rows,G(
row(panel.tick(iX,
OF.lang.t("Stop me dead, rather than letting me slide on")),
iX and 140 or 200,iX and 255 or 200,iX and 160 or 200,
function()OF.input.toggle_panel_stop_dead()end),
"you are frozen while this menu is open either way"))
panel.turbo_rows(rows)
table.insert(rows,R())
return rows
end
local ae={
players={title="Players",tab="players",
build=fR,arriveFolded=false},
quick={title="Your shortcuts",tab="me",up="client",
build=function()return OF.quick.build_page(panel)end},
search={title="Search results",tab="me",up="find",
build=gQ},
player={title="Player",tab="players",build=gy,up="players"},
multi={title="Player actions",tab="players",build=dJ,up="players"},
doto={title="Do something to them",tab="players",build=iU,up="player"},
pick={title="Send to which player?",tab="players",build=iK,up="players"},
tie={title="Tie them to which player?",tab="players",up="player",
build=function()return OF.together.build_tie_page(panel)end},
bond={title="Share their health bar with?",tab="players",up="player",
build=function()return OF.together.build_bond_page(panel)end},
record={title="Their record",tab="players",build=gC,up="player"},
ban_confirm={title="Ban",tab="players",build=dv,up="player"},
kickhelp={title="Disconnecting a player",tab="players",build=eU,up="player"},
vote={title="Vote",tab="players",up="lobbytalk",
build=function()return OF.vote.build_page(panel)end},
travel={title="Travel",tab="travel",build=gm},
groups={title="Destinations",tab="travel",build=gE,up="travel",
titleNow=function()
if panel.levelMode=="run"then return"Where to race"end
return nil
end},
levels={title="Levels",tab="travel",up="groups",
selections={
held=function()return panel.group end,
pick=function(value)panel.group=value end,
list=function()
local out=OF.util.level_groups()
if type(out)~="table"or#out==0 then
return{panel.group}
end
return out
end,
},
build=gF},
waypoints={title="Waypoints",tab="travel",build=es,up="travel"},
waypoint={title="Waypoint",tab="travel",up="waypoints",
selections={
held=function()return panel.waypoint end,
pick=function(value)panel.waypoint=value end,
list=function()
local out={}
for _,point in ipairs(
OF.util.asks(OF.waypoints,"list")
and OF.waypoints.list()or{})do
table.insert(out,point.slot)
end
if#out==0 then return{panel.waypoint}end
return out
end,
name=function(value)
for _,point in ipairs(
OF.util.asks(OF.waypoints,"list")
and OF.waypoints.list()or{})do
if point.slot==value then return point.name end
end
return nil
end,
},
build=eZ},
speedrun={title="Modes",tab="race",
build=function()return OF.speedrun.build_page(panel)end},
whoplays={title="Who is taking part",tab="race",up="speedrun",
build=function()return OF.whoplays.build_page(panel)end},
starcount={title="Star count races",tab="race",up="speedrun",
build=function()return OF.speedrun.build_starcount_page(panel)end},
stars={title="Pick a star",tab="race",up="speedrun",
selections={
held=function()
if panel.starCourse==nil then return""end
return panel.starCourse
end,
pick=function(value)
if value==""then
panel.starCourse=nil
return true
end
panel.starCourse=tonumber(value)
return panel.starCourse~=nil
end,
list=function()
local out={""}
for _,course in ipairs(OF.COURSES or{})do
table.insert(out,course.num)
end
return out
end,
name=function(value)
if value==""then
return OF.lang.t("no course yet")
end
return OF.util.course_name(tonumber(value))
end,
},
build=function()return OF.speedrun.build_star_page(panel)end},
gamemodes={title="Game modes",tab="race",up="speedrun",
build=function()return OF.gamemodes.build_page(panel)end},
queue={title="Round queue",tab="race",up="gamemodes",
build=function()return OF.rounds.build_page(panel)end},
gamemode={title="Game mode",tab="race",up="gamemodes",
titleNow=function()
local list=OF.gamemodes~=nil
and OF.gamemodes.BY_KEY or nil
local mode=(list~=nil and panel.modeKey~=nil)
and list[panel.modeKey]or nil
return mode~=nil and mode.name or nil
end,
shutOnArrival={"How it plays"},
selections={
held=function()return panel.modeKey end,
pick=function(value)panel.modeKey=value end,
list=function()
local out={}
for _,mode in ipairs(OF.gamemodes~=nil
and OF.gamemodes.LIST or{})do
table.insert(out,mode.key)
end
return out
end,
name=function(value)
for _,mode in ipairs(OF.gamemodes~=nil
and OF.gamemodes.LIST or{})do
if mode.key==value then
return OF.lang.t(mode.name)
end
end
return nil
end,
},
build=function()return OF.gamemodes.build_mode_page(panel)end},
playin={title="Where it is played",tab="race",up="gamemodes",
fold=false,
selections={
held=function()return panel.modeKey end,
pick=function(value)panel.modeKey=value end,
list=function()
local out={}
for _,mode in ipairs(OF.gamemodes~=nil
and OF.gamemodes.LIST or{})do
table.insert(out,mode.key)
end
return out
end,
name=function(value)
for _,mode in ipairs(OF.gamemodes~=nil
and OF.gamemodes.LIST or{})do
if mode.key==value then
return OF.lang.t(mode.name)
end
end
return nil
end,
},
build=function()return OF.gamemodes.build_where_page(panel)end},
room={title="Fun",tab="room",build=iB,
arriveFolded=false},
vision={title="Visuals",tab="room",up="room",
build=function()return OF.modifiers.build_visuals_page(panel)end},
world={title="World physics",tab="room",up="room",
build=function()return panel.build_world()end},
collision={title="Walls and edges",tab="room",up="world",
build=function()return panel.build_collision()end},
chance={title="Twists",tab="room",up="room",
build=gp},
costumes={title="Costumes",tab="room",up="shapes",
fold=false,
build=function()return OF.costumes.build_page(panel)end},
costumeset={title="Pick a costume",tab="room",up="costumes",
selections={
held=function()return panel.dressGroup end,
pick=function(value)panel.dressGroup=value end,
list=function()
local out={}
for _,group in ipairs(OF.costumes~=nil
and OF.costumes.GROUPS or{})do
table.insert(out,group.key)
end
return out
end,
name=function(value)
local group=OF.util.asks(OF.costumes,"group_of")
and OF.costumes.group_of(value)or nil
return group~=nil and OF.lang.t(group.name)or nil
end,
},
build=function()return OF.costumes.build_group_page(panel)end},
forge={title="Forge",tab="room",up="room",
build=function()return OF.forge.build_page(panel)end},
campaths={title="Camera paths",tab="room",up="forge",
build=function()return OF.campaths.list_page(panel)end},
campath={title="Camera path",tab="room",up="forge",
build=function()return OF.campaths.edit_page(panel)end},
forgeclearing={title="Forge clearing",tab="control",up="resets",
shutOnArrival={"The level's own, kept away","Every level (host)"},
build=function()return OF.forge.clear_page(panel)end},
forgelevel={title="Level",tab="room",up="forge",
build=function()return OF.forge.level_page(panel)end},
forgerules={title="Who builds",tab="room",up="forge",
build=function()return OF.forge.rules_page(panel)end},
forgemore={title="More",tab="room",up="forge",
shutOnArrival=OF.forge~=nil and OF.forge.MORE_SHUT or nil,
build=function()return OF.forge.more_page(panel)end},
forgekept={title="Builds in every level",tab="room",up="forge",
shutOnArrival={},
build=function()return OF.forge.kept_page(panel)end},
forgelevels={title="Kept levels",tab="room",up="forge",
shutOnArrival={},
build=function()return OF.forgelevels.page(panel)end},
forgepick={title="Spawn",tab="room",up="forge",
selections={
held=function()
if OF.forge~=nil and OF.forge.pick_blocks==true then return"blocks"end
local cat=OF.forgecat
return"things:"..tostring(cat~=nil and cat.view or"game")
end,
pick=function(value)
if OF.forge~=nil then OF.forge.pick_blocks=value=="blocks"end
local nH=type(value)=="string"and value:match("^things:(%w+)$")or nil
if nH~=nil and OF.util.asks(OF.forgecat,"show_view")then
OF.forgecat.show_view(nH)
end
end,
list=function()return{"things:of","things:game","things:cut","blocks"}end,
name=function(value)
if value=="blocks"then return OF.lang.t("Blocks")end
local nI=type(value)=="string"and value:match("^things:(%w+)$")or nil
local tab=nI~=nil and OF.util.asks(OF.forgecat,"tab_of_view")
and OF.forgecat.tab_of_view(nI)or nil
return tab~=nil and OF.lang.fill("Things to place: @",tab.chip)
or OF.lang.t("Things to place")
end,
},
build=function()return OF.forge.build_pick_page(panel)end},
forgelook={title="Change the look",tab="room",up="forge",
build=function()return OF.forgelook.build_page(panel)end},
forgeprops={title="Tune a thing",tab="room",up="forge",
build=function()return OF.forgeprops.build_page(panel)end},
forgewithin={title="Put together",tab="room",up="forge",
build=function()return OF.forgewithin.build_page(panel)end},
bingo={title="Bingo",tab="race",up="speedrun",fold=false,
build=function()return OF.bingo.build_page(panel)end},
rules={title="How the game plays",tab="room",up="room",
build=function()return OF.rules.build_page(panel)end},
shapes={title="How players look",tab="room",up="room",
build=du},
music={title="Music",tab="room",up="room",
build=function()return OF.music.build_page(panel)end},
together={title="Players together",tab="players",up="players",
build=function()return OF.together.build_page(panel)end},
practice={title="Practice room",tab="race",up="speedrun",
build=function()return OF.together.build_practice(panel)end},
pworld={title="Practice world",tab="race",up="speedrun",
build=function()return OF.practice.build_page(panel)end},
runbests={title="Your bests",tab="race",up="starcount",
build=function()return OF.speedrun.build_bests_page(panel)end},
pstar={title="Practice a star",tab="race",up="pworld",
build=function()return OF.practice.build_star_page(panel)end},
tas={title="TAS tools",tab="race",up="speedrun",
build=function()return OF.tas.build_page(panel)end},
notes={title="Notes",tab="control",up="order",
build=function()return OF.notes.build_page(panel)end},
filter={title="Chat filter",tab="control",up="order",
build=function()return OF.filter.build_page(panel)end},
order={title="Moderation and logs",tab="control",up="control",
build=hA,arriveFolded=false},
roommods={title="Other mods in this lobby",tab="control",up="order",
fold=false,
build=function()return OF.roommods.build_page(panel)end},
reports={title="Reports",tab="control",up="order",
build=function()return OF.recent.build_reports_page(panel)end},
client={title="Menu Settings",tab="me",
build=kt},
camera={title="Photo mode",tab="room",up="room",
build=function()return OF.camera.build_page(panel)end},
readouts={title="Read-outs",tab="room",up="room",
build=function()return bp.readouts()end},
commands={title="Commands",tab="me",up="client",
build=function()return OF.guide.build_page(panel)end},
controls={title="Your controls",tab="me",up="client",
build=function()return e4(panel)end},
powerups={title="Powerups",tab="room",build=eY,up="room"},
save={title="Save file editor",tab="room",up="room",
titleNow=function()
if not OF.util.asks(OF.ledger,"page_title")then return nil end
return OF.ledger.page_title()
end,
build=function()return OF.save.build_page(panel)end},
rando={title="Randomizer",tab="room",up="chance",
build=function()return OF.rando.build_page(panel)end},
savestar={title="One course's stars",tab="room",up="save",
selections={
held=function()
return OF.util.asks(OF.save,"star_course")
and OF.save.star_course()or nil
end,
pick=function(value)
if OF.util.asks(OF.save,"pick_star_course")then
OF.save.pick_star_course(value)
end
end,
list=function()
local out={}
for _,entry in ipairs(OF.ledger~=nil
and OF.ledger.COURSES or{})do
if(entry.stars or 0)>0 then
table.insert(out,entry.num)
end
end
table.insert(out,-1)
return out
end,
name=function(value)
if value==-1 then
return OF.lang.t("The castle itself")
end
return OF.util.course_name(value)
end,
},
build=function()return OF.save.build_star_page(panel)end},
savebonus={title="One world's bonus stars",tab="room",up="save",
selections={
held=function()
return OF.util.asks(OF.save,"bonus_world")
and OF.save.bonus_world()or nil
end,
pick=function(value)
if OF.util.asks(OF.save,"pick_bonus_world")then
OF.save.pick_bonus_world(value)
end
end,
list=function()
local out={}
if OF.util.asks(OF.save,"bonus_worlds")then
for _,world in ipairs(OF.save.bonus_worlds())do
table.insert(out,world.key)
end
end
return out
end,
name=function(value)
if OF.util.asks(OF.save,"bonus_worlds")then
for _,world in ipairs(OF.save.bonus_worlds())do
if world.key==value then
return OF.lang.fill("@. @",world.number,world.name)
end
end
end
return tostring(value)
end,
},
build=function()return OF.save.build_bonus_page(panel)end},
control={title="Control",tab="control",build=fQ},
resets={title="Reset",tab="control",up="control",
build=gr},
rankhub={title="Ranks and permissions",tab="control",up="control",
build=function()return fP()end},
perms={title="Permissions",tab="control",build=function()return panel.build_perms_by()end,up="rankhub",
shutOnArrival={}},
permwho={title="Promote or demote",tab="control",up="rankhub",
build=function()return OF.ranks.build_who_page(panel)end},
permrungs={title="The rungs of the ladder",tab="control",up="rankhub",
build=function()return OF.perms.build_rungs_page(panel)end},
permshield={title="Who is protected",tab="control",up="rankhub",
build=function()return OF.perms.build_shields_page(panel)end},
locks={title="Locks",tab="control",up="control",
shutOnArrival={},
build=function()return OF.locks.build_page(panel)end},
remembered={title="Remembered ranks",tab="control",build=dX,up="rankhub"},
bans={title="Ban list",tab="control",build=iW,up="order"},
warnings={title="Warnings",tab="control",build=e2,up="order"},
mutes={title="Muted players",tab="control",build=hK,up="order"},
active={title="What is different",tab="room",up="room",
fold=false,transient=true,build=gR},
find={title="Find anything",tab="me",up="client",
fold=false,transient=true,
build=function()return OF.find.build_page(panel)end},
chatlog={title="Chat log",tab="control",up="order",
build=fT},
actionlog={title="Action log",tab="control",up="control",
build=function()return OF.actionlog.build_page(panel)end},
}
do
local e5={
held=function()return panel.selected end,
pick=function(value)panel.selected=value end,
list=function()
local out={}
for index=0,MAX_PLAYERS-1 do
local q3=gNetworkPlayers[index]
if q3~=nil and q3.connected then
table.insert(out,network_global_index_from_local(index))
end
end
return out
end,
name=function(value)
local q4=OF.util.local_from_global(value)
local q5=q4~=nil and gNetworkPlayers[q4]or nil
if q5==nil then return nil end
local drawn=OF.util.plain(tostring(q5.name or""))
if drawn==""then return nil end
return drawn
end,
}
for _,key in ipairs({"player","record","ban_confirm",
"kickhelp","tie","bond"})do
ae[key].selections=e5
end
end
do
local d_={
held=function()return panel.hatGroup end,
pick=function(value)panel.hatGroup=value end,
list=function()
local out={}
for _,group in ipairs(OF.hats~=nil and OF.hats.GROUPS or{})do
table.insert(out,group.key)
end
return out
end,
name=function(value)
local group=OF.util.asks(OF.hats,"group_of")
and OF.hats.group_of(value)or nil
return group~=nil and OF.lang.t(group.name)or nil
end,
}
local function dN()
if ae.hatset~=nil and ae.hatset.selections==nil then
ae.hatset.selections=d_
end
end
dN()
hook_event(HOOK_ON_MODS_LOADED,dN)
end
function panel.search(word)
local jF=string.lower(tostring(word or""))
local found,hits,kC={},{},{}
if jF==""then return found end
local mB,mC=panel.page,panel.rows
for key,q6 in pairs(ae)do
if key~="main"and key~="search"and key~="find"
and key~="active"then
local ok,rows=pcall(q6.build)
if ok and type(rows)=="table"then
for _,r in ipairs(panel.with_choices(rows))do
local text=tostring(r.text or"")
if string.find(string.lower(text),jF,1,true)
and r.heading~=true and r.exit~=true then
local where=table.concat(panel.trail(key)," / ")
r.right=(r.right~=nil and r.right~="")
and(r.right.."  -  "..where)or where
table.insert(found,r)
local id=aG(r)or text
kC[key.."\31"..id]=(kC[key.."\31"..id]or 0)+1
table.insert(hits,{page=key,id=id,where=where,
nth=kC[key.."\31"..id]})
end
end
end
end
end
panel.page,panel.rows=mB,mC
panel.searchWord=tostring(word or"")
panel.searchRows=found
panel.searchHits=hits
return found
end
function panel.refresh_search()
local hits=panel.searchHits
if type(hits)~="table"or#hits==0 then return false end
local mD,mE=panel.page,panel.rows
local jG,jH,nJ=panel.cursor,panel.scroll,panel.tab
local jI=panel.aim
local built={}
local iY={}
for index,et in ipairs(hits)do
if built[et.page]==nil then
built[et.page]=false
local nK=ae[et.page]
if nK~=nil and nK.build~=nil then
local ok,rows=pcall(nK.build)
if ok and type(rows)=="table"then built[et.page]=rows end
end
end
local row,nL=nil,0
for _,r in ipairs(panel.with_choices(built[et.page]))do
if r.heading~=true and r.exit~=true
and(aG(r)or tostring(r.text or""))==et.id then
nL=nL+1
if nL==(et.nth or 1)then
row=r
break
end
end
end
if row~=nil then
row.right=(row.right~=nil and row.right~="")
and(row.right.."  -  "..et.where)or et.where
iY[index]=row
else
iY[index]=(panel.searchRows or{})[index]
end
end
panel.page,panel.rows=mD,mE
panel.cursor,panel.scroll,panel.tab=jG,jH,nJ
if panel.aim~=jI and panel.aim_at~=nil then panel.aim_at(jI)end
panel.searchRows=iY
return true
end
function panel.relive_gathered()
if panel.page=="active"and panel.forget_active~=nil then
panel.forget_active(true)
elseif panel.page=="search"then
panel.refresh_search()
end
end
panel.ACTIVE_SHOWN=24
local gS={
active=true,search=true,find=true,quick=true,
}
function panel.forget_active(kD)
if kD then
local nM=panel.activeHeld or{}
for _,r in ipairs(panel.activeRows or{})do
if r.filterKey~=nil then nM[r.filterKey]=true end
end
panel.activeHeld=nM
else
panel.activeHeld=nil
end
panel.activeRows=nil
panel.activeCount=nil
panel.activeFor=nil
return true
end
function panel.row_name_key(r)
local text=r.text
if r.slider~=nil and panel.slider_face~=nil then
local ok,face=pcall(panel.slider_face,r)
if ok and type(face)=="string"then text=face end
end
text=OF.util.plain(tostring(text or""))
for _=1,3 do
local cut
text,cut=string.gsub(text,"^%s*%[[xX%s%-]%]%s*","")
if cut==0 then break end
end
text=string.gsub(text,"%s*%.%.%.%s*$","")
text=string.gsub(text,":%s.*$","")
text=string.lower(string.match(text,"^%s*(.-)%s*$")or"")
if text==""then return nil end
return text
end
function panel.refresh_active()
local qk=panel.activeHeld or{}
local found,kept={},0
local gT={}
panel.activeByName=gT
local mF,mG=panel.page,panel.rows
local jJ,jK,nN=panel.cursor,panel.scroll,panel.tab
local nO=panel.aim
panel.aim_at("self")
for _,tab in ipairs(panel.TABS)do
local keys={}
for key,pK in pairs(ae)do
if pK.tab==tab.key and pK.build~=nil
and key~="main"and not gS[key]then
table.insert(keys,key)
end
end
table.sort(keys)
local jL=OF.lang.t(tab.name)
for _,key in ipairs(keys)do
local ok,rows=pcall(ae[key].build)
if ok and type(rows)=="table"then
local where=table.concat(panel.trail(key)," / ")
for _,r in ipairs(rows)do
if(r.action~=nil or r.slider~=nil or r.altAction~=nil)and not r.heading then
local ql=panel.row_name_key(r)
if ql~=nil and gT[ql]==nil then
gT[ql]=r
r.diffWhere=where
r.diffPage,r.diffKey=key,aG(r)
end
end
if r.catalogue~=nil then
local text=OF.util.plain(tostring(r.text or""))
local tick=string.match(text,"^%[([xX%s%-])%]")
local jM=string.match(text,
"^%[[xX%s%-]%]%s*%[([xX%s%-])%]")
if jM~=nil and tick==" "then tick=jM end
local mine=key.."\31"
..tostring(aG(r)or text)
if tick~=nil and(tick~=" "or qk[mine])then
r.filterKey=mine
r.diffPage,r.diffKey=key,aG(r)
r.right=(r.right~=nil and r.right~="")
and(r.right.."  -  "..jL)or jL
r.help=where
if r.action==nil then r.walk=true end
if tick~=" "then kept=kept+1 end
if#found<panel.ACTIVE_SHOWN then
table.insert(found,r)
end
end
end
end
end
end
end
panel.page,panel.rows=mF,mG
panel.cursor,panel.scroll,panel.tab=jJ,jK,nN
panel.aim_at(nO)
panel.activeRows=found
panel.activeCount=kept
panel.activeFor=OF.util.asks(OF.perms,"my_tier")and OF.perms.my_tier()or 0
return found
end
ae.main=ae.players
function panel.tab_of(page)
local pL=ae[page]
if pL==nil then return"players"end
return pL.tab or"players"
end
local cJ=8
function panel.page_title(lU)
if lU==nil then return nil end
local title=lU.title
if type(lU.titleNow)=="function"then
local ok,kE=pcall(lU.titleNow)
if ok and type(kE)=="string"and kE~=""then title=kE end
end
return title
end
function panel.trail(page)
local names,nP={},{}
local key=page
for _=1,cJ do
if key==nil or nP[key]then break end
local nQ=ae[key]
if nQ==nil then break end
nP[key]=true
table.insert(names,1,OF.lang.t(panel.page_title(nQ)))
key=nQ.up
end
return names
end
function panel.trail_keys(page)
local keys,nR={},{}
local key=page
for _=1,cJ do
if key==nil or nR[key]then break end
local pM=ae[key]
if pM==nil then break end
nR[key]=true
table.insert(keys,1,key)
key=pM.up
end
return keys
end
panel.crumbHits=nil
function panel.crumb_at(gU,gV)
local hits=panel.crumbHits
if hits==nil or type(gU)~="number"or type(gV)~="number"then
return nil
end
if gV<hits.top or gV>hits.bottom then return nil end
for _,lV in ipairs(hits.list)do
if gU>=lV.left and gU<=lV.right and lV.key~=panel.page then
return lV.key
end
end
return nil
end
local function cV(page)
local nS=ae[page]
if nS==nil or nS.build==nil then return nil end
local mH,mI=panel.page,panel.rows
local ok,rows=pcall(nS.build)
panel.page,panel.rows=mH,mI
if not ok or type(rows)~="table"then return nil end
return rows
end
local function hM(page,key)
local rows=cV(page)
if rows==nil then return nil end
for _,built in ipairs(rows)do
if panel.stable_key(built)==key then return built end
end
return nil
end
local cz=false
function panel.refresh_changes()
if cz then return panel.changes end
cz=true
local kF,kept={},{}
for _,entry in ipairs(panel.changes)do
if entry.page~="changed"then
if kF[entry.page]==nil then
kF[entry.page]=cV(entry.page)or false
end
local rows=kF[entry.page]
if rows then
for _,built in ipairs(rows)do
if panel.stable_key(built)==entry.key then
entry.value=panel.row_value(built)
entry.name=entry.name or panel.stable_key(built)
break
end
end
end
if entry.value~=entry.first then table.insert(kept,entry)end
end
end
panel.changes=kept
cz=false
return panel.changes
end
function panel.put_back(entry)
if entry==nil then return false,OF.lang.t("There is nothing to put back.")end
local named=OF.util.plain(tostring(entry.name or entry.key))
if ae[entry.page]==nil then
return false,OF.lang.fill("The page '@' is not there any more.",entry.page)
end
for mJ=0,cq do
local target=hM(entry.page,entry.key)
if target==nil then
return false,OF.lang.fill("'@' is not on that page any more.",named)
end
if panel.row_value(target)==entry.first then
panel.drop_change(entry.page,entry.key)
if panel.open then panel.rebuild()end
return true,OF.lang.fill("'@' is back where it was.",named)
end
if target.action==nil then
return false,OF.lang.fill("You cannot press that now: @",
OF.util.plain(tostring(target.text or named)))
end
if mJ==cq then break end
local ok
if target.slider~=nil and target.slider.onChange~=nil
and entry.firstSlider~=nil then
ok=pcall(target.slider.onChange,entry.firstSlider)
else
ok=pcall(target.action)
end
if not ok then
return false,OF.lang.fill("'@' threw while being put back.",named)
end
end
return false,OF.lang.fill(
"'@' has more settings than this can walk back. Set it by hand.",named)
end
function panel.sync_tab()
local key=panel.tab_of(panel.page)
for i,tab in ipairs(panel.TABS)do
if tab.key==key then
panel.tab=i
return
end
end
end
function panel.show_tab(index)
if#panel.TABS==0 then return end
if index<1 then index=#panel.TABS end
if index>#panel.TABS then index=1 end
local tab=panel.TABS[index]
if tab==nil then return end
if not panel.tab_is_open(tab.key)then return end
panel.tab=index
panel.history_clear()
if panel.forge_only()and not panel.forge_page(panel.page_for_tab(tab.key))then
go(panel.FORGE_PAGE,"tab")
return
end
go(panel.page_for_tab(tab.key),"tab")
end
function panel.tab_home(index)
local tab=panel.TABS[index]
if tab==nil or not panel.tab_is_open(tab.key)then return end
panel.tab=index
panel.tabPage[tab.key]=nil
if panel.memory~=nil then panel.memory[tab.page]=nil end
panel.history_clear()
if panel.forge_only()then
go(panel.FORGE_PAGE,"tab")
return
end
go(tab.page,"tab")
end
function panel.next_tab(jN)
panel.show_tab(panel.tab+jN)
OF.sounds.ui("tab",OF.sounds.TAB)
end
panel.PAGES=ae
panel.targets_for=am
panel.row=row
panel.with_right=O
panel.with_help=G
panel.with_slider=aA
panel.SWATCH_GAP=8
function panel.with_right_picture(r,texture,shape,qm)
if r~=nil then
r.rightPicture={texture=texture,shape=shape,flip=qm==true}
end
return r
end
function panel.draw_right_picture(r,jO,qn,jP,e6,lW)
local jQ=r~=nil and r.rightPicture or nil
if jQ==nil or djui_hud_render_texture==nil then return 0 end
local gW=panel.texture_info(jQ.texture)
local x=jO-panel.SWATCH_GAP-e6
local y=qn+(jP-e6)*0.5
if jQ.shape~=nil and OF.util.asks(OF.forge,"draw_shape_picture")then
OF.forge.draw_shape_picture(jQ.shape,x,y,e6,gW,lW,jQ.flip)
elseif gW~=nil then
djui_hud_set_color(255,255,255,lW)
djui_hud_render_texture(gW,x,y,e6/gW.width,e6/gW.height)
else
return 0
end
return e6+panel.SWATCH_GAP
end
panel.gridCol=1
panel.GRID_CELL=132
panel.GRID_GAP=6
function panel.grid_columns(width)
if width==nil then
local _,_,w=panel.geometry()
width=w
end
local room=(tonumber(width)or 400)-2*X-aO
return math.max(2,math.floor((room+panel.GRID_GAP)/(panel.GRID_CELL+panel.GRID_GAP)))
end
function panel.grid_col(r)
local cells=r~=nil and r.grid~=nil and r.grid.cells or nil
if cells==nil or#cells==0 then return nil end
if r.grid.live then
local iZ=panel.liveLand
if iZ~=nil and r.grid.hover==nil then
local here=type(panel.rows)=="table"and panel.rows[panel.cursor]or nil
if here~=nil and panel.row_identity(here)==iZ.id then
if panel.row_identity(r)==iZ.id then
return OF.util.clamp(math.floor(iZ.col),1,#cells)
end
else
panel.liveLand=nil
end
end
return OF.util.clamp(math.floor(r.grid.hover or r.grid.on or 1),1,#cells)
end
return OF.util.clamp(math.floor(panel.gridCol or 1),1,#cells)
end
function panel.grid_help(r)
local col=panel.grid_col(r)
local e7=col~=nil and r.grid.cells[col]or nil
if e7==nil then return r~=nil and r.help or nil end
if e7.help~=nil and e7.help~=""then
return OF.lang.fill("@ - @",e7.name or"",e7.help)
end
return e7.name
end
function panel.grid_select(r,col)
if r==nil or r.grid==nil then return false end
local was=panel.grid_col(r)
if r.grid.live then
r.grid.hover=OF.util.clamp(math.floor(col),1,#r.grid.cells)
r.help=panel.grid_help(r)
return was~=r.grid.hover
end
panel.gridCol=OF.util.clamp(math.floor(col),1,#r.grid.cells)
r.help=panel.grid_help(r)
return was~=panel.gridCol
end
function panel.grid_row(cells,per,help,dl)
cells=cells or{}
local names={}
for _,qo in ipairs(cells)do names[#names+1]=qo.name or""end
local built
built=row(table.concat(names,", "),255,255,255,function()
local col=panel.grid_col(built)
local kG=col~=nil and cells[col]or nil
if kG~=nil and kG.action~=nil then return kG.action()end
return nil
end)
if dl~=nil and not panel.may(dl)then
built.needs=OF.perms.required(dl)
if OF.perms.needs_host(dl)then built.hostOnly=true end
built.action=nil
end
built.grid={cells=cells,per=math.max(1,math.floor(per or#cells))}
built.help=help
return built
end
function panel.grid_walk(step)
local rows=panel.rows or{}
local current=rows[panel.cursor]
if current==nil or current.grid==nil then return false end
if current.grid.live then
local to=(current.grid.on or 1)+step
local kH=current.grid.cells[to]
if kH==nil or kH.action==nil then return false end
current.grid.hover=nil
panel.liveLand=nil
panel.run(kH.action)
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
local col=(panel.grid_col(current)or 1)+step
if col>=1 and col<=#current.grid.cells then
panel.grid_select(current,col)
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
local to=panel.cursor+(step>0 and 1 or-1)
local next=rows[to]
if next==nil or next.grid==nil or#next.grid.cells==0 then return false end
panel.cursor=to
panel.grid_select(next,step>0 and 1 or#next.grid.cells)
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
function panel.grid_layout(r,x,width,kI)
local per=(r.grid and r.grid.per)or 1
local kJ=0
if r.grid~=nil and r.grid.lead~=nil then
local u=(OF.edge~=nil and type(OF.edge.unit)=="function")and OF.edge.unit()or 1
kJ=r.grid.lead*u
end
local room=width-2*X-(kI or 0)-kJ
local pf=(room-panel.GRID_GAP*(per-1))/per
return x+X+kJ,math.max(8,pf)
end
function panel.grid_cell_at(r,x,width,kK,nT)
if r==nil or r.grid==nil then return nil end
local left,pg=panel.grid_layout(r,x,width,kK)
local lX=nT-left
if lX<0 then return nil end
local col=math.floor(lX/(pg+panel.GRID_GAP))+1
if col>#r.grid.cells then return nil end
return col
end
function panel.draw_grid(r,x,gX,width,a5,mK,nU,pN,kL)
if r==nil or r.grid==nil then return end
local left,eu=panel.grid_layout(r,x,width,kL)
local col=panel.grid_col(r)
local gY=math.max(8,math.min(mK,a5-4))
local scale=ai*0.82
local ph=OF.util.line_height(scale)
local q7,q8,q9=cL()
if pN then r.help=panel.grid_help(r)end
for index,e8 in ipairs(r.grid.cells)do
local nV=left+(index-1)*(eu+panel.GRID_GAP)
if pN and index==col then
panel.grid_rect(nV-2,gX+1,eu+4,a5-2,q7,q8,q9,120)
panel.grid_rect(nV-2,gX+a5-3,eu+4,2,q7,q8,q9,255)
else
panel.grid_rect(nV,gX+2,eu,a5-4,255,255,255,14)
end
local qp=nV+3
local py=gX+(a5-gY)*0.5
local gZ=panel.texture_info(e8.texture)
local kM=false
if e8.shape~=nil and OF.util.asks(OF.forge,"draw_shape_picture")then
OF.forge.draw_shape_picture(e8.shape,qp,py,gY,gZ,nU,e8.flip==true)
kM=true
elseif gZ~=nil and djui_hud_render_texture~=nil then
djui_hud_set_color(255,255,255,nU)
djui_hud_render_texture(gZ,qp,py,gY/gZ.width,gY/gZ.height)
kM=true
end
local lY=qp+(kM and(gY+panel.SWATCH_GAP)or 0)
local room=nV+eu-3-lY
local ra,rc,rd=255,255,255
if e8.here then
local g=aH()
ra,rc,rd=g.r,g.g,g.b
end
if room>6 then
OF.util.text(panel.fit_to(e8.name or"",scale,room),lY,
gX+(a5-ph)*0.5,scale,ra,rc,rd,nU)
end
end
end
panel.textureCache={}
panel.TEXTURE_MISS_RETRY=90
panel.UNDRAWABLE_TEXTURE="^of_.+_texture$"
function panel.texture_info(name)
if type(name)~="string"or name==""then return nil end
if string.find(name,panel.UNDRAWABLE_TEXTURE)then return nil end
local cW=panel.textureCache[name]
local now=aa~=nil and aa()or 0
if cW==nil or(type(cW)=="number"and now-cW>=panel.TEXTURE_MISS_RETRY)then
cW=now
if get_texture_info~=nil then
local ok,g_=pcall(get_texture_info,name)
if ok and type(g_)=="table"and g_.texture~=nil and(tonumber(g_.width)or 0)>0
and(tonumber(g_.height)or 0)>0 then
cW=g_
end
end
panel.textureCache[name]=cW
end
if type(cW)=="table"then return cW end
return nil
end
panel.label_row=J
panel.header_row=P
panel.sub_header_row=aU
panel.gated_row=N
panel.host_row=aC
panel.BRAKE_ACTION="brake"
hook_event(HOOK_ON_MODS_LOADED,function()
if OF.util.asks(OF.net,"register_cohost_action")then
OF.net.register_cohost_action(panel.BRAKE_ACTION,"panel",function(pi,x)
return OF.fresh.hold(x=="on",pi)
end)
end
end)
panel.STAR_FEED_ACTION="starfeed"
hook_event(HOOK_ON_MODS_LOADED,function()
if not OF.util.asks(OF.net,"register_cohost_action")then return end
OF.net.register_cohost_action(panel.STAR_FEED_ACTION,"settings",function(pj,want)
local g0=OF.lobbytalk
if want=="on"then g0.starFeedOn=true
elseif want=="off"then g0.starFeedOn=false
else g0.starFeedOn=not g0.starFeedOn end
local value=g0.starFeedOn and"on"or"off"
panel.tell_cohosts(panel.STAR_FEED_ACTION,value,nil,pj)
return true,nil,value
end,function(value)OF.lobbytalk.starFeedOn=value=="on"end)
end)
panel.ASK_TARGET={
[panel.STAR_FEED_ACTION]=function()
return(OF.lobbytalk~=nil and OF.lobbytalk.starFeedOn)and"off"or"on"
end,
}
panel.toldFrame=-1
panel.told={}
function panel.tell_cohosts(name,value,only,nW)
if not OF.util.is_host()or value==nil or not OF.util.asks(OF.net,"take_echo")
or not OF.util.asks(OF.perms,"is_cohost")then
return 0
end
local kN=tostring(value)
if kN==""then return 0 end
local frame=aa()
if panel.toldFrame~=frame then
panel.toldFrame=frame
panel.told={}
end
local kO=0
for i=1,(MAX_PLAYERS or 16)-1 do
local rf=gNetworkPlayers[i]
local id=i..":"..tostring(name)..":"..kN
if rf~=nil and rf.connected and i~=nW and(only==nil or only==i)
and not panel.told[id]and OF.perms.is_cohost(i)then
panel.told[id]=true
if OF.util.send_to_player(i,{ofp=OF.net.PACKET_ECHO,a=name,v=kN})then
kO=kO+1
end
end
end
return kO
end
panel.COHOST_NOW={
[panel.STAR_FEED_ACTION]=function()
if OF.lobbytalk==nil then return nil end
return{OF.lobbytalk.starFeedOn and"on"or"off"}
end,
}
panel.cohostsTold={}
function panel.catch_up_cohosts()
if not OF.util.is_host()or not OF.util.asks(OF.perms,"is_cohost")then return 0 end
local kP=0
for i=1,(MAX_PLAYERS or 16)-1 do
local rg=gNetworkPlayers[i]
if rg~=nil and rg.connected and OF.perms.is_cohost(i)then
if not panel.cohostsTold[i]then
panel.cohostsTold[i]=true
for name,now in pairs(panel.COHOST_NOW)do
for _,value in ipairs(now()or{})do
kP=kP+panel.tell_cohosts(name,value,i)
end
end
end
else
panel.cohostsTold[i]=nil
end
end
return kP
end
function panel.ask_host(name,x,y,z)
return function()
local target=panel.ASK_TARGET[name]
if x==nil and target~=nil then
return OF.util.report(OF.net.cohost_does(name,target(),y,z))
end
return OF.util.report(OF.net.cohost_does(name,x,y,z))
end
end
panel.confirm_row=ap
panel.gated_confirm_row=T
panel.back_row=R
panel.go=go
panel.ROW_SCALE=ai
panel.ROW_GAP=c8
panel.FOOTER_SCALE=aK
local function dO(width)
return math.floor(width*0.22)
end
function panel.level_band(rows,width)
local g1,any=0,false
for _,r in ipairs(rows or{})do
if r.slider~=nil and r.slider.steps~=nil and r.slider.steps>0 then
local name=panel.slider_face(r)
any=true
local w=OF.util.width(tostring(name or""),ai)
if w>g1 then g1=w end
end
end
if not any then return 0 end
local kQ=width-X*4-dO(width)
local lZ=math.floor(kQ/3)
local i_=math.floor(kQ-g1)
if i_<lZ and i_>=math.floor(kQ/8)then return i_ end
return math.max(1,lZ)
end
function panel.slider_columns(x,width,band,nX)
band=band or 0
local fE=x+width-X
local ev=dO(width)
local clear=math.max((band>0)and(band+X)or 0,
nX and aO or 0)
return fE-clear-ev,ev,fE,band
end
function panel.level_shown(dm,width,kR,band)
if dm==nil or dm==""then return""end
dm=tostring(dm)
if not kR then return dm end
if width==nil then
local _,_,w=panel.geometry()
width=w
end
return panel.fit_to(dm,ai,
band or panel.level_band(panel.rows,width))
end
function panel.text_room(pk,width,g2)
if width==nil then
local _,_,w=panel.geometry()
width=w
end
if g2 then
local nY=panel.slider_columns(0,width,
panel.level_band(panel.rows,width),true)
return nY-X*2
end
local room=width-X*2
local level=panel.level_shown(pk,width,g2)
if level~=""then
room=room-OF.util.width(level,ai)-X
end
return room
end
panel.ROW_WHITE={r=255,g=255,b=255}
panel.ROW_NOTE={r=200,g=200,b=200}
panel.ROW_DANGER={r=255,g=120,b=90}
panel.ROW_LASTING={r=255,g=205,b=70}
panel.ROW_GIVE={r=130,g=232,b=150}
panel.ROW_GO=panel.ROW_GIVE
panel.ROW_RANK=panel.ROW_LASTING
panel.ROW_KEY={r=110,g=190,b=255}
panel.ROW_UNDO={r=185,g=160,b=255}
panel.TONE_INK={
danger=panel.ROW_DANGER,
lasting=panel.ROW_LASTING,
give=panel.ROW_GIVE,
go=panel.ROW_GO,
rank=panel.ROW_RANK,
undo=panel.ROW_UNDO,
key=panel.ROW_KEY,
}
panel.TONE_WORDS={
danger={
"^stop the run","^stop the speedrun","^stop the round","^end the run","^end the round",
"^end this round","^kick ","^ban ","^wipe ",
"^clear the ","^clear log","^clear every ","^clear this ",
"^delete ","^forget ","^cut every ","^empty every ",
"^remove forge ","^remove every ","^remove all ",
"^empty this ","^lift every ","^take all ","^lock every ",
"^mute ","^jail ","^send .+ to the moon",
"^freeze the lobby",
"^freeze everything",
},
undo={"^reset ","^remove ","^put every ","^put everybody back",
"^put the .+ back","^mend the "},
rank={"^promote ","^demote ","^give .+ the rank ","^give rank ",
"^set .*rank to "},
lasting={" for good"," forever"},
go={"^start the ","^start a vote","^deal a card","^deal a new card",
"^run the track","^run this track","^ask who is ready"},
give={"^give ","^unlock ","^unban ","^unmute ","^unjail "},
}
panel.TONE_ORDER={"danger","undo","rank","lasting","go","give"}
function panel.with_tone(built,qq)
if type(built)=="table"then built.tone=qq end
return built
end
function panel.with_kicker(built,word)
if type(built)=="table"then built.kicker=word end
return built
end
function panel.past_ceiling(built,name)
if type(built)=="table"then built.pastCeiling=name end
return built
end
function panel.acts(built)
if type(built)=="table"then built.acts=true end
return built
end
function panel.reset_word(text)
text=string.lower(OF.util.plain(tostring(text or""))):gsub("^%s+","")
for _,nZ in ipairs({"danger","undo"})do
for _,mL in ipairs(panel.TONE_WORDS[nZ])do
if string.find(text,mL)~=nil then return nZ end
end
end
return nil
end
function panel.reset_text(text)
return panel.reset_word(text)~=nil
end
function panel.tone_of(r)
if type(r)~="table"or r.action==nil or r.heading then return nil end
if r.tone==false then return nil end
if panel.TONE_INK[r.tone]~=nil then return r.tone end
if r.danger or r.confirming~=nil then return"danger"end
if r.slider~=nil or r.swatch or r.loud then
return nil
end
local text=OF.util.plain(tostring(r.confirming or r.text or""))
text=string.lower(text):gsub("^%s+","")
if string.sub(text,1,1)=="["or string.sub(text,1,1)=="+"
or string.sub(text,-3)=="..."or string.find(text,"...",1,true)then
return nil
end
if r.altAction~=nil then
return panel.reset_word(text)
end
for _,n_ in ipairs(panel.TONE_ORDER)do
for _,mM in ipairs(panel.TONE_WORDS[n_])do
if string.find(text,mM)~=nil then return n_ end
end
end
return nil
end
function panel.ink_gap(a,b)
return math.abs(a.r-b.r)+math.abs(a.g-b.g)+math.abs(a.b-b.b)
end
function panel.hue_chroma(c)
local qr=math.max(c.r,c.g,c.b)
local r_=math.min(c.r,c.g,c.b)
local cX=qr-r_
if cX==0 then return 0,0 end
local h
if qr==c.r then h=((c.g-c.b)/cX)%6
elseif qr==c.g then h=(c.b-c.r)/cX+2
else h=(c.r-c.g)/cX+4 end
return h*60,cX
end
panel.KEY_CHROMA=80
panel.KEY_HUE=40
function panel.key_ink(e9)
if e9==nil and OF.util.asks(OF.theme,"active")then
e9=OF.theme.active()
end
local cY=e9~=nil and e9.accent or nil
if type(cY)~="table"or cY.r==nil then return panel.ROW_KEY end
local ri,n0=panel.hue_chroma(cY)
if n0<panel.KEY_CHROMA then return panel.ROW_KEY end
for _,qs in ipairs({panel.ROW_DANGER,panel.ROW_LASTING,panel.ROW_GIVE,panel.ROW_UNDO})do
local other=panel.hue_chroma(qs)
local l_=math.abs(ri-other)%360
if math.min(l_,360-l_)<panel.KEY_HUE then return panel.ROW_KEY end
end
if e9.panel~=nil and OF.util.asks(OF.theme,"contrast")
and OF.theme.contrast(cY,e9.panel)<(OF.theme.READABLE or 4.5)then
return panel.ROW_KEY
end
return cY
end
panel.PULSE_FRAMES=90
panel.PULSE_LIFT=0.35
function panel.pulse_ink(r,g,b,frame)
local phase=((tonumber(frame)or 0)%panel.PULSE_FRAMES)/panel.PULSE_FRAMES
local kS=panel.PULSE_LIFT*(0.5-0.5*math.cos(phase*2*math.pi))
return math.floor(r+(255-r)*kS+0.5),
math.floor(g+(255-g)*kS+0.5),
math.floor(b+(255-b)*kS+0.5)
end
do
local function a6(owner,name,...)
if not OF.util.asks(owner,name)then return false end
local ok,value=pcall(owner[name],...)
return ok and value==true
end
panel.LIVE={
round=function()return a6(OF.gamemodes,"is_running")end,
queue=function()return a6(OF.rounds,"is_running")end,
rotation=function()return a6(OF.playlist,"is_on")end,
tournament=function()
if not OF.util.asks(OF.tournament,"state")then return false end
local ok,t=pcall(OF.tournament.state)
return ok and type(t)=="table"and t.state=="r"
end,
race=function()return a6(OF.speedrun,"is_running")end,
vote=function()return a6(OF.vote,"is_open")end,
countdown=function()
if not OF.util.asks(OF.lobbytalk,"countdown")then return false end
local ok,c=pcall(OF.lobbytalk.countdown)
return ok and c~=nil
end,
poll=function()
if not OF.util.asks(OF.lobbytalk,"poll")then return false end
local ok,p=pcall(OF.lobbytalk.poll)
return ok and type(p)=="table"and(tonumber(p.left)or 0)>0
end,
ready=function()
if not OF.util.asks(OF.lobbytalk,"ready")then return false end
local ok,r=pcall(OF.lobbytalk.ready)
return ok and type(r)=="table"and(tonumber(r.left)or 0)>0
end,
bingo=function()return a6(OF.bingo,"running")end,
}
end
function panel.live(...)
for _,name in ipairs({...})do
local pO=panel.LIVE[name]
if pO~=nil and pO()==true then return true end
end
return false
end
function panel.is_setting_row(r)
if type(r)~="table"then return false end
if r.slider~=nil or r.altAction~=nil then return true end
local text=OF.util.plain(tostring(r.text or"")):gsub("^%s+","")
if string.sub(text,1,1)=="["then return true end
if r.action~=nil and r.right~=nil and r.right~=""
and not string.find(text,"...",1,true)then
return true
end
return false
end
function panel.with_pulse(built,on)
if type(built)~="table"or on~=true then return built end
if panel.is_setting_row(built)then return built end
built.pulse=true
if built.action~=nil and built.tone==nil and panel.tone_of(built)==nil then
built.tone="key"
built.pulseKey=true
end
return built
end
function panel.one_pulse(rows)
local n1=false
for _,r in ipairs(rows or{})do
if type(r)=="table"and r.pulse then
if n1 then
r.pulse=nil
if r.pulseKey then r.tone,r.pulseKey=nil,nil end
end
n1=true
end
end
return rows
end
function panel.tone_ink(n2,qt)
if n2=="key"then return panel.key_ink(qt)end
return panel.TONE_INK[n2]
end
function panel.ink_of(r)
if type(r)~="table"then return 255,255,255 end
if r.heading or r.swatch or r.loud then
return r.r or 255,r.g or 255,r.b or 255
end
local c
if r.pending then return 150,150,150 end
local n3=panel.tone_of(r)
if n3~=nil then
c=panel.tone_ink(n3)
elseif r.action~=nil then
c=panel.ROW_WHITE
else
local rj,qu,rk=r.r or 150,r.g or 150,r.b or 150
if rj==qu and qu==rk then return rj,qu,rk end
c=panel.ROW_NOTE
end
return c.r,c.g,c.b
end
function panel.slider_face(r)
local text=type(r)=="table"and r.text or nil
if type(text)~="string"then return text,r~=nil and r.right or nil end
if r.slider==nil then return text,r.right end
local name,level=text:match("^(.-%S)%s%s%-%s%s(%S.*)$")
if name==nil then name,level=text:match("^(.-[^%s:]):%s+(%S.*)$")end
if name==nil then return text,r.right end
local f5=r.right
if f5~=nil and f5~=""and tostring(f5)~=level then
level=level.."  "..tostring(f5)
end
return name,level
end
local fa=10
local bb=0
panel.SLOW_REFRESH=30
panel.SLOW_PAGES={
players=true,gamemodes=true,cheats=true,permwho=true,
forgepick=true,groups=true,vision=true,powerups=true,
}
local aX,bE=nil,nil
local ew=0
local cr=nil
local b3=-1
function panel.mark_arrival()end
function panel.mark_dirty()
panel.dirty=true
end
panel.SLIDER_ASK_GAP=3
function panel.slider_let_go()
local d0=panel.sliderDrag
panel.sliderDrag=nil
if d0==nil or d0.queued==nil or d0.queuedChange==nil then return false end
if d0.queued==d0.sent then return false end
local change,wanted=d0.queuedChange,d0.queued
OF.sounds.ui("slider_step",OF.sounds.MOVE)
panel.run(function()change(wanted)end)
return true
end
panel.PENDING_FRAMES=90
do
local ag={list={},count=0}
function panel.pending_count()return ag.count end
function panel.forget_pending()ag.list,ag.count={},0 end
function panel.want(pl,key,value)
if OF.util.is_host()or value==nil then return false end
local id=tostring(pl)..":"..tostring(key)
if ag.list[id]==nil then ag.count=ag.count+1 end
ag.list[id]={value=value,at=aa()}
panel.mark_dirty()
return true
end
function panel.drop_pending(id)
if ag.list[id]==nil then return end
ag.list[id]=nil
ag.count=math.max(0,ag.count-1)
panel.mark_dirty()
end
function panel.wanted(pm,key,n4)
if ag.count==0 then return nil end
local id=tostring(pm)..":"..tostring(key)
local one=ag.list[id]
if one==nil then return nil end
if one.value==n4 or OF.util.is_host()then
panel.drop_pending(id)
return nil
end
if aa()-one.at>panel.PENDING_FRAMES then return nil end
return one.value
end
function panel.age_pending()
if ag.count==0 then return 0 end
local now,dn=aa(),0
for id,one in pairs(ag.list)do
if now-one.at>panel.PENDING_FRAMES then
panel.drop_pending(id)
dn=dn+1
end
end
if dn>0 and OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.t("The host did not answer - try again."),"warn",4)
end
return dn
end
panel.LIVE_KEYS={
"ofRules","ofRules2","ofRules3","ofRules4",
"ofMods","ofMods2","ofMods3","ofMods4","ofVision","ofColours","ofDemonOpts",
"ofRoomCheats","ofRoomCheats2","ofRoomCheats3","ofRoomCheats4","ofRoomCheats5",
"ofNoBoxes","ofHarsh","ofPermadead","ofEnemy",
"ofMusic","ofMusicVol","ofRoundMusic",
"ofPerms","ofPerms2","ofPerms3","ofPerms4","ofPerms5","ofPerms6","ofPerms7","ofPerms8",
"ofPerms9",
"ofShow","ofShape","ofChaos","ofChaosWild","ofChaosNot","ofChaosDeck","ofChaosStunt",
"ofRandoView","ofRandoEntries",
}
panel.liveSeen={}
function panel.watch_live()
local i0,room=panel.liveSeen,gGlobalSyncTable
local moved=false
for _,key in ipairs(panel.LIVE_KEYS)do
local value=room[key]
if i0[key]~=value then
i0[key]=value
moved=true
end
end
local row=gPlayerSyncTable[0]
local tier=row~=nil and row.ofTier or nil
if i0.ofTier~=tier then
i0.ofTier=tier
moved=true
end
if moved then panel.mark_dirty()end
return moved
end
end
function panel.pending_row(row,mN)
if mN==nil or type(row)~="table"then return row end
row.pending=true
if type(row.text)=="string"then row.text=row.text.." ..."end
return row
end
panel.folded={}
local function a1(page,heading,n5)
return tostring(page).."\31"..tostring(n5 or"")
.."\31"..tostring(heading)
end
panel.foldSeen={}
panel.foldAsk=true
local dP=4
panel.FOLD_MARGIN=dP
function panel.should_fold(rows,fits)
local headings,fc,cc=0,0,false
for _,r in ipairs(rows)do
if r.heading and not r.sub then
headings=headings+1
cc=true
elseif r.heading then
cc=true
elseif not cc then
fc=fc+1
end
end
if headings<2 then return false end
if#rows<=fits+dP then return false end
return(fc+headings)*2<=#rows
end
local function ex(page)
return ae[page]or ae.players
end
local function i1(page,rows)
if not panel.foldAsk then return end
if panel.foldAsk~=true and panel.foldAsk~=page then return end
if panel.visibleRows<2 then return end
panel.foldAsk=false
if panel.foldSeen[page]then return end
if ex(page)~=nil and ex(page).shutOnArrival~=nil then
for _,name in ipairs(ex(page).shutOnArrival)do
panel.folded[a1(page,name,nil)]=true
end
panel.foldSeen[page]=true
return
end
local l0=ex(page)
if l0~=nil and l0.fold==false then return end
if l0~=nil and l0.arriveFolded==false then return end
if not panel.should_fold(rows,panel.visibleRows)then return end
panel.foldSeen[page]=true
local under={}
local at,top=nil,nil
for _,r in ipairs(rows)do
if r.heading then
at=r
under[r]=0
if not r.sub then top=r end
elseif at~=nil and r.outside~=true then
under[at]=under[at]+1
if top~=nil and top~=at then under[top]=under[top]+1 end
end
end
local jR=nil
for _,r in ipairs(rows)do
if r.heading and not r.sub then jR=r.text end
if r.heading and(under[r]or 0)>=3 then
panel.folded[a1(page,r.text,r.sub and jR or nil)]=true
end
end
end
local function g3(page,r,key,n6,n7)
local n8=n6 and"+  "or"-  "
return{
text=n7..n8..r.text,r=r.r,g=r.g,b=r.b,
heading=true,sub=r.sub,
right=r.right,help=r.help,
key="fold\31"..tostring(key),
action=function()
panel.foldSeen[page]=true
panel.folded[key]=not n6
if panel.open then panel.rebuild()end
end,
}
end
function panel.heading_of(r)
if type(r)~="table"or r.heading~=true then return nil end
local key=r.key
if type(key)~="string"or string.sub(key,1,5)~="fold\31"then
return nil
end
local kT=string.match(key,"^.*\31(.-)$")
if kT==nil or kT==""then return nil end
return kT
end
panel.filter=nil
function panel.filters_here(page)
page=page or panel.page
if not panel.open or page==nil or page=="find"then return false end
local n9=ae[page]
if n9==nil or n9.up==nil or n9.noFilter==true then return false end
if OF.util.asks(panel,"forge_page")and panel.forge_page(page)then return false end
return true
end
function panel.filter_words(pn)
local i2={}
for word in string.gmatch(string.lower(tostring(pn or"")),"%S+")do i2[#i2+1]=word end
return i2
end
function panel.set_filter(l1)
local l2=panel.filter_words(l1)
if#l2==0 then
panel.filter=nil
else
panel.filter={page=panel.page,query=tostring(l1),words=l2,hits=0}
end
if OF.util.asks(panel,"rebuild")then panel.rebuild()end
return panel.filter~=nil and panel.filter.hits or 0
end
function panel.clear_filter()
if panel.filter==nil then return false end
panel.filter=nil
if OF.util.asks(panel,"rebuild")then panel.rebuild()end
return true
end
function panel.filter_active(page)
local f=panel.filter
return f~=nil and f.page==(page or panel.page)
end
local function kU(r)
local text=string.lower(OF.util.plain(tostring(r.text or"")))
local help=string.lower(OF.util.plain(tostring(r.help or"")))
local po=string.lower(OF.util.plain(tostring(r.right or"")))
return text,help.." "..po
end
local function kV(r,pp)
if r.heading or r.exit==true then return false end
if r.action==nil and r.altAction==nil and r.slider==nil and r.lockKey==nil
and r.key==nil then return false end
local text,rest=kU(r)
for _,word in ipairs(pp)do
if string.find(text,word,1,true)==nil and string.find(rest,word,1,true)==nil then
return false
end
end
return true
end
function panel.filter_rows(page,rows)
local f=panel.filter
if f==nil or f.page~=page then return rows end
local keep,top,sub={},nil,nil
local hits=0
for _,r in ipairs(rows)do
if r.heading and not r.sub then
top,sub=r,nil
elseif r.heading then
sub=r
elseif kV(r,f.words)then
if top~=nil and not top.kept then top.kept=true;keep[#keep+1]=top end
if sub~=nil and not sub.kept then sub.kept=true;keep[#keep+1]=sub end
r.hitWords=f.words
keep[#keep+1]=r
hits=hits+1
end
end
for _,r in ipairs(keep)do r.kept=nil end
f.hits=hits
local out={}
local oa=panel.label_row(OF.lang.fill("Search: @, @ hits",f.query,tostring(hits)),255,220,120)
oa.outside=true
out[#out+1]=oa
local clear=panel.with_help(panel.row(OF.lang.t("Clear the search"),140,255,160,function()
panel.clear_filter()
end),OF.lang.t("the whole page again, its folds as they were"))
clear.outside=true
out[#out+1]=clear
if hits==0 then
out[#out+1]=panel.with_help(panel.row(OF.lang.t("Search the whole menu instead"),255,255,255,
function()
local q=f.query
panel.clear_filter()
if OF.util.asks(OF.find,"open_with")then OF.find.open_with(q)end
end),OF.lang.t("every page, not only this one"))
end
for _,r in ipairs(keep)do out[#out+1]=r end
local back=panel.with_help(panel.row(OF.lang.t("< Back"),180,180,180,function()
panel.clear_filter()
end),OF.lang.t("back to the whole list"))
back.outside=true
back.exit=true
out[#out+1]=back
return out
end
local function fU(page,rows)
local pP=ae[page]
if pP~=nil and pP.fold==false then return rows end
local fF=panel.filter_active(page)
local out={}
local jS,bF,dp=nil,false,false
local d1={}
local at,top=nil,nil
for _,r in ipairs(rows)do
if r.heading then
at=r
d1[r]=0
if not r.sub then top=r end
elseif at~=nil and r.outside~=true then
d1[at]=d1[at]+1
if top~=nil and top~=at then d1[top]=d1[top]+1 end
end
end
for _,r in ipairs(rows)do
if r.heading and not r.sub then
jS=r.text
local key=a1(page,r.text,nil)
bF=panel.folded[key]==true and not fF
dp=false
table.insert(out,g3(page,r,key,bF,""))
out[#out].held=d1[r]
elseif r.heading then
local key=a1(page,r.text,jS)
dp=panel.folded[key]==true and not fF
if not bF then
table.insert(out,g3(page,r,key,dp,"   "))
out[#out].held=d1[r]
end
elseif r.outside==true then
table.insert(out,r)
elseif not bF and not dp then
table.insert(out,r)
end
end
return out
end
panel.buildFailure=nil
local cK={}
local function dw(mO)
local ok,rows=pcall(mO.build)
if ok and type(rows)=="table"then
panel.buildFailure=nil
return rows
end
local reason=panel.short_reason(rows)
panel.buildFailure={page=panel.page,reason=reason}
if cK[panel.page]~=reason then
cK[panel.page]=reason
local ob=OF.lang.t("That page could not be built:").." "..reason
if OF.util.asked_in_chat()then
OF.util.chat(ob,"warn")
else
OF.notify.show(ob,"bad")
end
end
local built={
panel.label_row(OF.lang.t("This page could not be built.")),
}
for _,line in ipairs(panel.wrap(reason,0.75,380,3))do
table.insert(built,panel.label_row(line))
end
table.insert(built,panel.label_row(OF.lang.t("Say that line in the lobby.")))
if panel.page=="players"then
table.insert(built,panel.with_help(
panel.row(OF.lang.t("Try the Travel tab"),255,255,255,
function()panel.go("travel")end),
OF.lang.t("another tab, because the page that broke is the one you are on")))
else
table.insert(built,panel.with_help(
panel.row(OF.lang.t("Back to the players"),255,255,255,
function()panel.go("players")end),
OF.lang.t("the page this menu opens on, which is still working")))
end
return built
end
local function d2(rows,before)
before=before or rows
local aZ,open=nil,0
for _,r in ipairs(before)do
if r.action~=nil and r.exit~=true and r.heading~=true then
open=open+1
end
if r.needs~=nil and(aZ==nil or r.needs<aZ)then
aZ=r.needs
end
if r.hostOnly==true
and(aZ==nil or OF.TIER.HOST<aZ)then
aZ=OF.TIER.HOST
end
end
if aZ==nil then return end
local at=#rows+1
while at>1 and rows[at-1].exit==true do at=at-1 end
local function put(built)
table.insert(rows,at,built)
at=at+1
end
if aZ>=OF.TIER.HOST then
if open==0 then
put(J(OF.lang.t(
"Only the host can use this page, and host is not a rank "
.."anybody can be given.")))
else
put(J(OF.lang.t(
"The grey rows here are the host's own, and host is not a rank "
.."anybody can be given.")))
end
return
end
local tier=OF.lang.t(OF.perms.tier_name(aZ))
local opens=OF.perms.tier_opens(aZ)
if opens~=nil then
put(J(OF.lang.fill("The grey rows need @: @",tier,opens)))
else
put(J(OF.lang.fill("The grey rows need @.",tier)))
end
if OF.net.asked_recently()then
put(J(OF.lang.t("Asked. The host has been told.")))
else
put(row(OF.lang.fill("Ask the host for @",tier),
255,200,120,function()
OF.util.report(OF.net.ask_for_rank(tier))
end))
end
end
panel.wrapKept={count=0,fns={}}
function panel.wrap_label(text,room)
local kept=panel.wrapKept
local jT=kept.fns
local face=djui_hud_get_font~=nil and djui_hud_get_font()or-1
if jT.measure~=djui_hud_measure_text or jT.font~=djui_hud_set_font
or jT.width~=OF.util.width or jT.fit~=OF.util.fit or jT.wrap~=panel.wrap
or kept.count>=256 then
kept={count=0,fns={measure=djui_hud_measure_text,font=djui_hud_set_font,
width=OF.util.width,fit=OF.util.fit,wrap=panel.wrap}}
panel.wrapKept=kept
end
local cZ=kept[face]
if cZ==nil then cZ={};kept[face]=cZ end
local c_=cZ[room]
if c_==nil then c_={};cZ[room]=c_ end
local lines=c_[text]
if lines==nil then
lines=false
if OF.util.width(text,panel.ROW_SCALE)>room then
lines=panel.wrap(text,panel.ROW_SCALE,room,3)
end
c_[text]=lines
kept.count=kept.count+1
end
return lines
end
local function d3(rows)
if panel.page=="chatlog"then return rows end
local _,_,width=panel.geometry()
local room=width-X*2
if OF.util.asks(OF.edgemenu,"wrap_room")then room=OF.edgemenu.wrap_room(ai)or room end
if room<=0 then return rows end
local fd=djui_hud_get_font~=nil and djui_hud_get_font()or nil
if fd~=nil and FONT_ALIASED~=nil then djui_hud_set_font(FONT_ALIASED)end
local out={}
for _,r in ipairs(rows)do
local pq=r.action==nil and r.altAction==nil
and r.slider==nil and(r.right==nil or r.right=="")
local text=tostring(r.text or"")
local lines=pq and panel.wrap_label(text,room)or false
if lines then
for _,line in ipairs(lines)do
local copy={text=line}
for key,value in pairs(r)do
if key~="text"then copy[key]=value end
end
table.insert(out,copy)
end
else
table.insert(out,r)
end
end
if fd~=nil then djui_hud_set_font(fd)end
return out
end
function panel.onoff_ticks(rows)
if type(rows)~="table"then return rows end
local oc,mP=string.lower(OF.lang.t("on")),string.lower(OF.lang.t("off"))
local function one(r)
if type(r)~="table"or r.heading or r.cycle or r.slider~=nil or r.right==nil then return end
local i3=string.lower(OF.util.plain(tostring(r.right)))
local on=nil
if i3=="on"or i3==oc then on=true
elseif i3=="off"or i3==mP then on=false end
if on==nil then return end
local text=OF.util.plain(tostring(r.text or""))
if text==""or string.sub(text,-3)=="..."or string.match(text,"^%s*%[.%]")then return end
if r.key==nil then r.key=panel.row_identity(r)end
r.text=panel.tick(on,(string.gsub(tostring(r.text),"^%s+","")))
r.right=nil
r.onoffTick=true
end
for _,r in ipairs(rows)do
if type(r.pop)=="table"then
for _,it in ipairs(r.pop)do one(it)end
else
one(r)
end
end
return rows
end
function panel.rebuild()
local h6=ae[panel.page]or ae.players
local fG=panel.cursor_identity()
panel.gateMemo={}
local c0=OF.util.levelMemo
local c1=c0 or{}
OF.util.levelMemo=c1
panel.rows=dw(h6)
panel.onoff_ticks(panel.rows)
OF.util.levelMemo=c0
panel.roomsPage=(type(c1.rooms)=="table"and next(c1.rooms)~=nil)and panel.page or nil
if OF.util.asks(OF.util,"levels_ahead_drop")then OF.util.levels_ahead_drop()end
panel.gateMemo=nil
if OF.util.asks(OF.mapgrid,"offer")then pcall(OF.mapgrid.offer,panel,panel.rows)end
panel.one_pulse(panel.rows)
if panel.filter~=nil and panel.filter.page~=panel.page then panel.filter=nil end
if panel.filter_active(panel.page)then
panel.rows=panel.filter_rows(panel.page,panel.rows)
else
i1(panel.page,panel.rows)
end
local built=panel.rows
panel.rows=fU(panel.page,panel.rows)
d2(panel.rows,built)
panel.rows=d3(panel.rows)
if OF.util.asks(OF.find,"tab_root_row")then
local drawn=false
for _,r in ipairs(panel.rows)do
if r.key=="findanything"then drawn=true break end
end
local ok,kW=false,nil
if not drawn then ok,kW=pcall(OF.find.tab_root_row,panel)end
if ok and kW~=nil then table.insert(panel.rows,kW)end
end
OF.util.scroll_list(panel,panel.rows,1)
if panel.landed~=nil and panel.landed.page==panel.page
and OF.util.asks(OF.find,"row_at")then
local ok,at=pcall(OF.find.row_at,panel.rows,
panel.landed.key,panel.landed.heading)
local kX=(ok and type(at)=="number")and panel.rows[at]or nil
if kX~=nil and not panel.is_stop(kX)then kX.walk=true end
end
panel.title=OF.lang.t(panel.page_title(h6))
panel.crumbs=panel.trail(panel.page)
local jU=panel.selection_count()
if jU>0 then
panel.title=panel.title.."   -   "
..OF.lang.fill("@ selected",jU)
end
panel.dirty=false
bb=0
panel.sync_tab()
if panel.cursor>#panel.rows then panel.cursor=#panel.rows end
if panel.cursor<1 or not panel.is_stop(panel.rows[panel.cursor])then
panel.cursor=panel.landing(panel.rows)
end
if fG~=nil then panel.keep_cursor_on(fG)end
panel.count_stops()
panel.rowsPage=panel.page
panel.rowsRaw,panel.rowsRawFor=built,panel.rows
return panel.rows
end
local function kY(built,key)
if built~=nil then built.key=key end
return built
end
panel.with_key=kY
function panel.row_identity(row)
if row==nil then return nil end
if row.key~=nil and row.key~=""then return row.key end
local text=row.confirming or row.text
if text==nil or text==""then return nil end
local name=OF.util.row_key(text)
if name==nil or name==""then return nil end
return name
end
function panel.keep_cursor_on(g4)
if g4==nil or panel.rows==nil then return false end
local now=panel.rows[panel.cursor]
if now~=nil and panel.row_identity(now)==g4 then return true end
for index,r in ipairs(panel.rows)do
if panel.row_identity(r)==g4 and panel.is_stop(r)then
panel.cursor=index
return true
end
end
return false
end
local function h7(page,row,od,mine,jV,oe)
if not OF.util.asks(OF.actionlog,"report")then return false end
if row==nil or row.heading then return false end
local kZ=row.confirming or row.text or panel.row_identity(row)
if kZ==nil then return false end
if row.mine==true then mine=true end
local where=ae[page]~=nil and ae[page].title or page
if not oe and not panel.line_personal(row,mine)
and OF.util.asks(OF.panelskin,"feed_push")then
local text=OF.lang.t(tostring(where))..": "..OF.util.plain(tostring(kZ))
if jV then
panel.feedPending=text
else
OF.panelskin.feed_push(text)
end
end
return OF.actionlog.report(OF.lang.t(tostring(where))..": "
..OF.util.plain(tostring(kZ)),od,
mine==true and OF.actionlog.KIND_MINE or nil)
end
panel.LINE_PAGES={
player=true,doto=true,multi=true,ban_confirm=true,tie=true,
save=true,control=true,order=true,perms=true,permrungs=true,
permshield=true,permwho=true,remembered=true,
bans=true,mutes=true,warnings=true,
}
panel.LINE_TARGETED={player=true,doto=true,ban_confirm=true,
tie=true}
panel.LINE_EXEMPT={
actionlog="a filter on the log, not a setting",
}
function panel.line_box(r)
if type(r)~="table"or r.slider~=nil then return nil end
local text=OF.util.plain(tostring(r.text or""))
if string.match(text,"^%s*%[.%]%s*%[.%]")~=nil then return nil end
return string.match(text,"^%s*%[(.)%]")
end
function panel.line_words(page,was,now)
local r=was
local og=type(was)=="table"and was.dialQuiet==true
if now~=nil and not og
and(panel.is_toggle(was)or(type(was)=="table"and was.altAction~=nil))then
r=now
end
if type(r)~="table"then return nil end
local oh=false
local g5=panel.line_box(was)
if g5~=nil and g5~="-"and panel.is_toggle(was)
and(now==nil or panel.line_box(now)==g5)then
oh=true
end
local text
if r.slider~=nil then
local name,level=panel.slider_face(r)
text=OF.util.plain(tostring(name or r.text or""))
if level~=nil and level~=""then
text=text..": "..OF.util.plain(tostring(level))
end
else
text=OF.util.plain(tostring(r.lineText or r.confirming or r.text or""))
end
local box=string.match(text,"^%s*%[(.)%]")
for _=1,2 do text=string.gsub(text,"^%s*%[.%]%s*","",1)end
if og then box=nil end
if box~=nil then
if oh then box=box==" "and"X"or" "end
local l3=box==" "and"off"or(box=="-"and"some"or"on")
if r.right~=nil and r.right~=""and box~=" "then
l3=OF.util.plain(tostring(r.right))
end
text=text..": "..OF.lang.t(l3)
elseif r.slider==nil and type(r.right)=="string"and r.right~=""then
text=text..": "..OF.util.plain(r.right)
end
local me=OF.util.presser(0)or""
if me~=""then
text=string.gsub(text,"%f[%w]my%f[%W]",me.."'s")
text=string.gsub(text,"%f[%w]me%f[%W]",me)
end
if panel.LINE_TARGETED[page]then
local _,count=panel.line_target(page)
if count>1 then
text=text.." - "..OF.lang.fill(OF.lang.t("@ players"),count)
end
end
text=string.gsub(text,"^%s+","")
if text==""then return nil end
return text
end
function panel.line_target(page)
local mine=network_global_index_from_local(0)
local list
if page=="doto"then
list=am(panel.aimed_at())
elseif(panel.selected or-1)>=0 then
list={panel.selected}
else
return nil,0,false
end
local c2,one,me=0,nil,false
for _,cd in ipairs(list)do
if cd==mine then
me=true
elseif OF.util.local_from_global(cd)~=nil then
c2=c2+1
one=cd
end
end
if c2~=1 then one=nil end
return one,c2,me and c2==0
end
function panel.feed_quiet(page,was,jW)
if type(was)~="table"then return false end
if was.dialQuiet==true and jW~=nil and jW~=was.action then return true end
if panel.LINE_TARGETED[page]then
local _,_,k_=panel.line_target(page)
if k_ then return true end
end
return false
end
function panel.line_personal(was,mine)
if mine==true or was.mine==true then return true end
local h8=was.feature
if h8==nil then return true end
return string.match(tostring(h8),"_self$")~=nil
end
function panel.line_earned(page,was)
if type(was)~="table"or was.heading==true or was.exit==true then
return false
end
if panel.LINE_EXEMPT[page]~=nil then return false end
if was.selection==true then return false end
if panel.line_personal(was)then return false end
if panel.is_toggle(was)then return true end
return panel.LINE_PAGES[page]==true and was.feature~=nil
end
function panel.action_line(page,was,now,mine)
if not panel.line_earned(page,was)then return false end
if not OF.util.asks(OF.notify,"line_ask")then return false end
local target,_,g6=nil,0,false
if panel.LINE_TARGETED[page]then
target,_,g6=panel.line_target(page)
if g6 then return false end
end
if now~=nil and panel.is_toggle(was)and OF.util.is_host()
and was.dialQuiet~=true
and panel.row_value(now)==panel.row_value(was)
and panel.row_identity(now)==panel.row_identity(was)then
return false
end
local l4=panel.line_words(page,was,now)
if l4==nil then return false end
if panel.line_personal(was,mine)then return false end
return OF.notify.line_ask(was.feature,l4,panel.tone_of(was),target)
end
function panel.flush_feed(was,now)
local text=panel.feedPending
panel.feedPending=nil
if text==nil then return false end
if now~=nil and type(was)=="table"and panel.row_ticks(was)
and OF.util.is_host()
and panel.row_identity(now)==panel.row_identity(was)
and bt(now)==bt(was)then
return false
end
if not OF.util.asks(OF.panelskin,"feed_push")then return false end
OF.panelskin.feed_push(text)
return true
end
function panel.run(c3,mine)
if c3==nil then return end
local was=panel.popItem or(panel.rows~=nil and panel.rows[panel.cursor]or nil)
local jX=panel.pop
local i4=panel.confirm
local ey=panel.row_identity(was)
local aF=panel.page
local mQ=panel.open
local oi=panel.change_snapshot()
local k0=type(was)=="table"and(mine==true or was.mine==true
or(was.feature~=nil and string.match(tostring(was.feature),"_self$")~=nil))
local oj=(panel.is_toggle(was)or k0)and OF.util.asks(OF.notify,"hush")
if oj then OF.notify.hush(true)end
local k1,ol
local hN=panel.pressing
panel.pressing=true
if OF.util.asks(OF.notify,"acting")then
k1,ol=pcall(OF.notify.acting,0,c3)
else
k1,ol=pcall(c3)
end
panel.pressing=hN
if oj then OF.notify.hush(false)end
if not k1 then error(ol,0)end
if OF.util.asks(OF.quick,"remember")
and panel.page==aF and mQ and not(was~=nil and was.notAShortcut)
and not(panel.pop~=nil and panel.pop~=jX)then
local g7=ey
if OF.util.asks(OF.quick,"identity")then
g7=OF.quick.identity(was)
end
local h9=nil
local sweep=OF.util.asks(OF.find,"selections_of")
and OF.find.selections_of(ae[aF])or nil
if sweep~=nil then
local qv,got=pcall(sweep.held)
if qv then h9=got end
end
OF.quick.remember(aF,g7,h9)
end
local l5=(panel.confirm~=nil and panel.confirm~=i4)
or(panel.pop~=nil and panel.pop~=jX)
panel.feedPending=nil
if panel.page==aF and ey~=nil and not l5 then
h7(aF,was,false,mine,true,panel.feed_quiet(aF,was,c3))
end
local fe=ey~=nil and not l5
and(panel.page==aF or(type(was)=="table"and was.acts==true)
or panel.is_toggle(was))
if type(was)=="table"and was.dialQuiet==true and c3~=was.action then
fe=false
end
if panel.page==aF then panel.relive_gathered()end
if not panel.open then
panel.flush_feed(was,nil)
if fe then panel.action_line(aF,was,nil,mine)end
return
end
panel.rebuild()
panel.note_change(oi)
panel.keep_cursor_on(ey)
panel.flush_feed(was,panel.page==aF and panel.rows
and panel.rows[panel.cursor]or nil)
if fe then
panel.action_line(aF,was,panel.page==aF and panel.rows
and panel.rows[panel.cursor]or nil,mine)
end
end
panel.STICK_DEAD=30
panel.stickSlideDue=0
panel.stickSlideNeutral=true
function panel.stick_slide(m)
local x,y=0,0
if OF.util.asks(OF.input,"menu_stick")then
x,y=OF.input.menu_stick(m)
else
local bG=m~=nil and m.controller or nil
x=bG~=nil and(bG.stickX or 0)or 0
y=bG~=nil and(bG.stickY or 0)or 0
end
if math.abs(x)<panel.STICK_DEAD or math.abs(x)<=math.abs(y)then
panel.stickSlideNeutral=true
panel.stickSlideDue=0
return 0,false
end
local step=x>0 and 1 or-1
if panel.stickSlideNeutral then
panel.stickSlideNeutral=false
panel.stickSlideDue=OF.input.REPEAT_DELAY or 10
return step,true
end
panel.stickSlideDue=panel.stickSlideDue-1
if panel.stickSlideDue>0 then return 0,true end
panel.stickSlideDue=OF.input.REPEAT_INTERVAL or 3
return step,true
end
function panel.is_toggle(r)
if type(r)~="table"then return false end
if r.slider~=nil or r.picker==true then return true end
return panel.row_ticks(r)
end
function panel.nudge(step)
local current=panel.rows and panel.rows[panel.cursor]
if current~=nil and current.grid~=nil then return panel.grid_walk(step)end
if current==nil or current.slider==nil then return false end
local from,change=panel.dial_target(current.slider,panel.zHeldNow)
if change==nil then return false end
local f6=current.slider.holes
local wanted=from
for _=0,current.slider.steps do
wanted=OF.util.clamp(wanted+step,0,current.slider.steps)
if type(f6)~="table"or not f6[wanted]then break end
end
if type(f6)=="table"and f6[wanted]then return false end
if wanted==from then return false end
local om=panel.change_snapshot()
local oo=panel.row_identity(current)
local ia=panel.page
OF.sounds.ui("slider_step",OF.sounds.MOVE)
local oq=OF.util.asks(OF.notify,"hush")
if oq then OF.notify.hush(true)end
local qw,rl=pcall(change,wanted)
if oq then OF.notify.hush(false)end
if not qw then error(rl,0)end
panel.relive_gathered()
if panel.open then
panel.rebuild()
panel.keep_cursor_on(oo)
end
panel.note_change(om)
local now=panel.open and panel.rows and panel.rows[panel.cursor]or current
h7(ia,now,true,now~=nil and now.mine==true,nil,current.dialQuiet==true)
if current.dialQuiet~=true then
panel.action_line(ia,current,now,now~=nil and now.mine==true)
end
return true
end
local function says(jY,k2)
if not OF.util.asks(OF.input,"device_says")then return jY end
return OF.input.device_says(jY,k2)
end
local function jZ(row)
return type(row)=="table"and row.altBox==2
and panel.box_span(row.text,2)~=nil
end
function panel.hints(row)
local list={}
if panel.pop~=nil then
local it=panel.pop.items[panel.pop.at]
local two=it~=nil and it.altAction~=nil
if it~=nil and it.action~=nil then
table.insert(list,{key=says("A",two and"Click left [x]"or"Click"),
label=two and(it.actionLabel or"for everybody")or"do it"})
end
if two then
table.insert(list,{key=says("Z","Click right [x]"),label=it.altLabel or"for me"})
end
table.insert(list,{key=says("^v","Point"),label="pick",nav=true})
if#panel.pop.items>(panel.pop.lines or panel.POP_LINES)then
table.insert(list,{key=says("RStick","Wheel"),label="scroll",nav=true})
end
table.insert(list,{key=says("B","Right-click"),label="cancel",nav=true})
return list
end
if row~=nil then
local g8=jZ(row)
if row.slider~=nil and row.slider.mine~=nil then
if row.slider.onChange~=nil then
table.insert(list,{key=says("<>","Drag"),label="everybody's level"})
end
if row.slider.mine.onChange~=nil then
table.insert(list,{key=says(row.slider.onChange~=nil and"Z+<>"or"<>","Drag"),
label="my level"})
end
if row.clearMine~=nil then
table.insert(list,{key=says("hold Z","Right-click right [x]"),
label="follow lobby"})
end
elseif row.slider~=nil and row.slider.onChange~=nil then
table.insert(list,{key=says("<>","Drag"),label="set"})
elseif row.grid~=nil and row.grid.live then
table.insert(list,{key=says("<>","Point"),label="sort"})
elseif row.grid~=nil then
table.insert(list,{key=says("<>","Point"),label="walk the cells"})
end
if row.altAction~=nil and row.altPad then
if not(OF.util.asks(OF.input,"mouse_driving")
and OF.input.mouse_driving())then
table.insert(list,
{key="Z",label=row.altLabel or"open"})
end
elseif row.altAction~=nil then
local k3="Click the strip"
if g8 then k3="Click right [x]"
elseif panel.has_box(row)then k3="Click [x]"end
table.insert(list,{key=says("Z",k3),
label=row.altLabel or"tick",short=row.altShort})
elseif not(row.grid~=nil and row.grid.live)and panel.mode_sort_shown()then
local rm=OF.util.asks(OF.hud,"glyph_set")and OF.hud.glyph_set()=="kbm"
if not(OF.util.asks(OF.input,"mouse_driving")and OF.input.mouse_driving())then
table.insert(list,{key=rm and"Crouch key"or"Z",label="sort"})
end
end
if row.action~=nil then
local what="pick"
if row.heading then what="open"
elseif panel.row_ticks(row)then what="tick"end
if row.actionLabel~=nil then what=row.actionLabel end
table.insert(list,{
key=says("A",g8 and"Click left [x]"or"Click"),
label=what,short=row.actionLabel~=nil and row.actionShort or nil})
end
if row.quickKey~=nil then
local pQ=OF.util.asks(OF.hud,"glyph_set")and OF.hud.glyph_set()=="kbm"
table.insert(list,{key=pQ and"X key"or"X",label="to inventory",extra=true})
table.insert(list,{key=pQ and"X key + D-pad"or"X+D-pad",label="pick slot",extra=true})
elseif row.diffPage~=nil and panel.page=="active"then
local rn=OF.util.asks(OF.hud,"glyph_set")and OF.hud.glyph_set()=="kbm"
table.insert(list,{key=rn and"X key"or"X",label="go to its page",extra=true})
elseif panel.wheel_placeable(row)then
local ro=OF.util.asks(OF.hud,"glyph_set")and OF.hud.glyph_set()=="kbm"
table.insert(list,{key=ro and"X key"or"X",label="to wheel",extra=true})
end
end
table.insert(list,{key=says("^v","Wheel"),label="move",nav=true})
local here=ae[panel.page]
table.insert(list,{key=says("B","Right-click"),
label=panel.filter_active()and"clear search"
or((here~=nil and here.up~=nil)and"back"or"close"),
nav=true})
table.insert(list,{key=says("L/R","Click"),label="tabs",nav=true})
local rows=panel.rows or{}
if#rows>(panel.visibleRows or 0)then
local sections=panel.section_count(rows)
if sections>2 then
table.insert(list,{key=says("Z+L/R","Wheel on the bar"),
label="to sections",nav=true})
end
table.insert(list,{key=panel.ends_key(),label="top / bottom",nav=true})
end
return list
end
local function a7(r)
if r==nil then return false end
if r.action~=nil then return true end
return r.walk==true
end
panel.is_stop=a7
function panel.is_door(r)
if type(r)~="table"or r.action==nil or r.heading then return false end
if r.door==true then return true end
local text=r.text
return type(text)=="string"and string.find(text,"%.%.%.$")~=nil
end
function panel.wheel_placeable(row)
if type(row)~="table"or row.heading or row.notAShortcut or row.quickKey~=nil then return false end
if row.action==nil and row.altAction==nil then return false end
local sc=OF.shortcuts
if sc==nil or type(sc.wheel_entry_for)~="function"then return false end
return sc.wheel_entry_for(panel.page,row)~=nil
end
function panel.as_door(built)
if built~=nil then built.door=true end
return built
end
function panel.landing(rows)
local first=0
for i,r in ipairs(rows or{})do
if a7(r)then
if r.info~=true then return i end
if first==0 then first=i end
end
end
return first
end
function panel.info_row(text,help,r,g,b)
local built=panel.label_row(text,r,g,b)
built.walk,built.info=true,true
if help~=nil then built=panel.with_help(built,help)end
return built
end
function panel.rest_cursor()
if type(panel.rows)~="table"then return false end
for index,r in ipairs(panel.rows)do
if type(r)=="table"and r.rest==true and a7(r)then
panel.cursor=index
return true
end
end
return false
end
function panel.count_stops()
local rows=panel.rows
local at,total={},0
for i,r in ipairs(rows or{})do
if a7(r)and r.info~=true then
total=total+1
at[i]=total
end
end
panel.stopsFor,panel.stopsLen=rows,rows~=nil and#rows or 0
panel.stopsTotal,panel.stopsAt=total,at
return total
end
function panel.move_cursor(step)
if panel.rows==nil or#panel.rows==0 then return end
local index=panel.cursor
for _=1,#panel.rows do
index=index+step
if index<1 then index=#panel.rows end
if index>#panel.rows then index=1 end
if a7(panel.rows[index])then
panel.cursor=index
return
end
end
end
function panel.section_starts(rows)
local starts={}
if type(rows)~="table"or#rows==0 then return starts end
local function add(index)
if starts[#starts]~=index then starts[#starts+1]=index end
end
add(1)
for index,r in ipairs(rows)do
if type(r)=="table"and r.heading==true then add(index)end
end
add(#rows)
return starts
end
function panel.section_count(rows)
if type(rows)~="table"or#rows==0 then return 0 end
local count,k4=1,1
for index,r in ipairs(rows)do
if type(r)=="table"and r.heading==true and k4~=index then
count=count+1
k4=index
end
end
if k4~=#rows then count=count+1 end
return count
end
local function aP(rows,at)
for index=at,#rows do
if a7(rows[index])then return index end
end
return nil
end
function panel.section_target(step)
local rows=panel.rows
if type(rows)~="table"or#rows==0 then return nil end
local starts=panel.section_starts(rows)
if#starts==0 then return nil end
local cursor=panel.cursor or 0
if step>0 then
for _,at in ipairs(starts)do
if at>cursor then
local to=aP(rows,at)
if to~=nil then return at,to end
end
end
for _,at in ipairs(starts)do
local to=aP(rows,at)
if to~=nil then return at,to end
end
return nil
end
for i=#starts,1,-1 do
local at=starts[i]
local to=aP(rows,at)
if to~=nil and to<cursor then return at,to end
end
for i=#starts,1,-1 do
local at=starts[i]
local to=aP(rows,at)
if to~=nil then return at,to end
end
return nil
end
function panel.jump_section(step)
local rows=panel.rows
if type(rows)~="table"or#rows==0 then return false end
local at,to=panel.section_target(step)
if to==nil or to==panel.cursor then return false end
panel.cursor=to
local visible=panel.visibleRows
if type(visible)~="number"or visible<2 then visible=2 end
local top=at-1
if top>0 and type(panel.pinned_rows)=="function"
and panel.pinned_rows(rows,top)>0 then
top=top-1
end
if to>top+visible then top=to-visible end
panel.scroll=math.floor(
OF.util.clamp(top,0,math.max(0,#rows-visible)))
return true
end
function panel.jump_end(dir)
local rows=panel.rows
if type(rows)~="table"or#rows==0 then return false end
local to=nil
if dir<0 then
for i=1,#rows do if to==nil and a7(rows[i])then to=i end end
else
for i=#rows,1,-1 do if to==nil and a7(rows[i])then to=i end end
end
if to==nil then return false end
local visible=panel.visibleRows
if type(visible)~="number"or visible<2 then visible=2 end
local j_=dir<0 and 0 or math.max(0,#rows-visible)
if to==panel.cursor and j_==panel.scroll then return false end
panel.cursor,panel.scroll=to,j_
return true
end
function panel.ends_on_dpad()
return OF.util.asks(OF.hud,"glyph_set")and OF.hud.glyph_set()=="kbm"
end
function panel.ends_key()
if panel.ends_on_dpad()then return"D-Up/D-Down key   Click the bar"end
return says("Z+^v","Click the bar")
end
function panel.travel_from_here(page)
panel.travelFrom=page or panel.page
return panel.travelFrom
end
function panel.travel_return(fallback)
local to=panel.travelFrom or fallback
panel.travelFrom=nil
return to
end
function panel.back()
if panel.filter_active()then
panel.clear_filter()
return
end
if panel.page=="music"and panel.travelFrom~=nil then
if OF.util.asks(OF.music,"pick_cancel")then OF.music.pick_cancel()end
go(panel.travel_return())
return
end
if panel.page=="groups"and panel.travelFrom~=nil then
local to=panel.travel_return()
if panel.levelMode=="pipe"then
if OF.util.asks(OF.forge,"pipe_pick_cancel")then OF.forge.pipe_pick_cancel()end
panel.levelMode="everyone"
end
go(to)
return
end
if panel.forge_only()then
if panel.page==panel.FORGE_PAGE or not panel.forge_page(panel.page)then
panel.close()
return
end
local h=panel.history
while#h>0 and not panel.forge_page(h[#h].page)do table.remove(h)end
end
local h=panel.history
if#h>0 then
go(h[#h].page)
return
end
local ot=ae[panel.page]
if ot~=nil and ot.up~=nil then
go(ot.up,"back")
return
end
panel.close()
end
function panel.back_to(page)
for i=#panel.history,1,-1 do
if panel.history[i].page==page then
go(page)
return
end
end
panel.history_clear()
go(page,"back")
end
function panel.is_open()
return panel.open==true
end
panel.HUD_HOLDER="menu"
panel.hudHeld=false
function panel.hold_game_hud(on)
on=on==true
if on==panel.hudHeld then return on end
panel.hudHeld=on
if not OF.util.asks(OF.util,"hud_hide")then return on end
if panel.HUD_BITS==nil then
panel.HUD_BITS={}
for _,name in ipairs({"HUD_DISPLAY_FLAG_LIVES","HUD_DISPLAY_FLAG_COIN_COUNT",
"HUD_DISPLAY_FLAG_STAR_COUNT","HUD_DISPLAY_FLAG_CAMERA_AND_POWER","HUD_DISPLAY_FLAG_CAMERA",
"HUD_DISPLAY_FLAG_POWER","HUD_DISPLAY_FLAG_KEYS","HUD_DISPLAY_FLAG_TIMER"})do
if type(_G[name])=="number"then panel.HUD_BITS[#panel.HUD_BITS+1]=_G[name]end
end
end
for _,bit in ipairs(panel.HUD_BITS)do OF.util.hud_hide(bit,panel.HUD_HOLDER,on)end
return on
end
function panel.toggle()
if panel.open then panel.close()else panel.show()end
end
panel.refusedAt=nil
function panel.say_no_menu(asked)
local tier=OF.util.asks(OF.perms,"my_tier")and OF.perms.my_tier()or nil
if not asked and panel.refusedAt~=nil and panel.refusedAt==tier then
return false
end
panel.refusedAt=tier
local why=OF.lang.t("Your rank cannot open the mod menu.")
if OF.util.asks(OF.perms,"required")and OF.util.asks(OF.perms,"tier_name")then
local needs=OF.perms.required("panel")
if needs<OF.TIER.HOST then
why=OF.lang.fill("The mod menu opens at @ - ask the host for it.",
OF.lang.t(OF.perms.tier_name(needs)))
end
end
if asked then
OF.util.chat(why,"warn")
OF.sounds.ui("error",OF.sounds.DENIED)
else
OF.notify.show(why,"bad")
end
return true
end
panel.MODE_SORTS={
{key="kind",chip="Kinds",
help="grouped by what you do in them - each kind folds"},
{key="az",chip="A-Z",
help="every mode in one list, by name"},
{key="recent",chip="Recent",
help="the modes you played lately first, then the rest A-Z"},
{key="fav",chip="Favourites",
help="the modes you pinned first (Y, or a middle click on a mode), then the rest A-Z"},
}
panel.MODE_SORT_KEY="modes_sort"
panel.modeSortKey=nil
function panel.mode_sort()
if panel.modeSortKey==nil then
local saved=OF.util.asks(OF.util,"stored")and OF.util.stored(panel.MODE_SORT_KEY)or nil
panel.modeSortKey="kind"
for _,s in ipairs(panel.MODE_SORTS)do
if s.key==saved then panel.modeSortKey=s.key end
end
end
return panel.modeSortKey
end
panel.modeSortPlace={}
function panel.set_mode_sort(key)
local l6=false
for _,s in ipairs(panel.MODE_SORTS)do
if s.key==key then l6=true end
end
if not l6 then return false end
local was=panel.mode_sort()
if was==key then return true end
if panel.page=="gamemodes"and type(panel.rows)=="table"then
panel.modeSortPlace[was]={id=panel.row_identity(panel.rows[panel.cursor]),
scroll=panel.scroll or 0}
end
panel.modeSortKey=key
if key=="kind"then
if OF.util.asks(OF.util,"clear")then OF.util.clear(panel.MODE_SORT_KEY)end
elseif OF.util.asks(OF.util,"store")then
OF.util.store(panel.MODE_SORT_KEY,key)
end
if panel.open and type(panel.rebuild)=="function"then panel.rebuild()end
local place=panel.modeSortPlace[key]
if place~=nil and panel.page=="gamemodes"and panel.keep_cursor_on(place.id)then
panel.scroll=place.scroll
return true,true
end
return true,false
end
function panel.mode_sort_shown()
if panel.page~="gamemodes"or panel.rows==nil then return false end
for i=1,math.min(#panel.rows,16)do
local r=panel.rows[i]
if r~=nil and r.grid~=nil and r.grid.chips then return true,r end
end
return false
end
function panel.step_mode_sort(step)
local pr,chips=panel.mode_sort_shown()
if not pr then return false end
local was=panel.row_identity(panel.rows[panel.cursor])
local n,at=#panel.MODE_SORTS,1
for i,s in ipairs(panel.MODE_SORTS)do
if s.key==panel.mode_sort()then at=i end
end
local to=((at-1+(step or 1))%n)+1
local _,k5=panel.set_mode_sort(panel.MODE_SORTS[to].key)
if not k5 and not panel.keep_cursor_on(was)then panel.keep_cursor_on(panel.row_identity(chips))end
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
function panel.mode_sort_row()
local now=panel.mode_sort()
local cells,on={},1
local modes=OF.gamemodes
for i,s in ipairs(panel.MODE_SORTS)do
local key=s.key
local k6={name=OF.lang.t(s.chip),help=s.help,
action=function()return panel.set_mode_sort(key)end}
if key=="recent"and OF.util.asks(modes,"recent_played")then
k6.count=#modes.recent_played()
elseif key=="fav"and OF.util.asks(modes,"pinned_keys")then
k6.count=#modes.pinned_keys()
end
if key==now then on=i end
cells[i]=k6
end
local built=panel.grid_row(cells,#cells,"how this list is sorted - only for you")
built.grid.chips=true
built.grid.live=true
built.grid.on=on
built.grid.lead=56
built.notAShortcut=true
built.actionLabel="sort"
built.action=function()
local k7=panel.liveLand
local ou=k7~=nil and k7.id==panel.row_identity(built)and k7.col or nil
panel.liveLand=nil
local to=built.grid.hover or ou or(on%#cells+1)
local ov=cells[to]
if ov~=nil then return ov.action()end
return nil
end
built.help=panel.grid_help(built)
return built
end
panel.modeStarted=nil
function panel.started_mode(key,i5)
if key==nil then return end
panel.modeStarted={key=key,seed=i5}
end
local function dA(key)
local list=OF.gamemodes~=nil and OF.gamemodes.BY_KEY or nil
local mode=list~=nil and list[key]or nil
if mode==nil then return nil end
return panel.row_identity({text=OF.lang.t(mode.name).."..."})
end
local function d4()
local was=panel.modeStarted
if was==nil then return nil end
if not OF.util.asks(OF.gamemodes,"current")then return nil end
if OF.gamemodes.current()~=nil then return nil end
if gGlobalSyncTable.ofGmSeed==was.seed then return nil end
panel.modeStarted=nil
if ae.gamemodes==nil or not panel.page_is_open("gamemodes")then return nil end
return dA(was.key)
end
local function d5(id)
if panel.keep_cursor_on(id)then return true end
if not OF.util.asks(OF.gamemodes,"build_page")then return false end
local ok,raw=pcall(OF.gamemodes.build_page,panel)
if not ok or type(raw)~="table"then return false end
local heading=nil
for _,r in ipairs(raw)do
if r.heading then
heading=r.text
elseif heading~=nil and panel.row_identity(r)==id then
panel.folded[a1("gamemodes",heading,nil)]=nil
panel.rebuild()
return panel.keep_cursor_on(id)
end
end
return false
end
function panel.land_on(id)
if id==nil then return false end
if panel.keep_cursor_on(id)then return true end
if panel.pop_land(panel.rows,id)then return true end
local page=panel.page
local ow=ae[page]
if ow==nil or type(ow.build)~="function"then return false end
local ok,raw=pcall(ow.build)
if not ok or type(raw)~="table"then return false end
local top,sub=nil,nil
for _,r in ipairs(raw)do
if r.heading and not r.sub then top,sub=r.text,nil
elseif r.heading then sub=r.text
elseif top~=nil and(panel.row_identity(r)==id or panel.pop_item_of({r},id)~=nil)then
panel.folded[a1(page,top,nil)]=nil
if sub~=nil then panel.folded[a1(page,sub,top)]=nil end
panel.rebuild()
return panel.keep_cursor_on(id)or panel.pop_land(panel.rows,id)
end
end
return false
end
function panel.show()
local asked=OF.util.asked_in_chat()
if OF.jail~=nil and OF.jail.active then
local why=OF.lang.fill("@ - the mod menu is closed until it ends.",
OF.lang.t(OF.jail.reason~=""and OF.jail.reason or"You are jailed"))
if asked then
OF.util.chat(why,"warn")
OF.sounds.ui("error",OF.sounds.DENIED)
else
OF.notify.show(why,"bad")
end
return
end
if not OF.perms.can("panel")then
panel.say_no_menu(asked)
return
end
panel.open=true
panel.history_clear()
panel.page=panel.lastPage or panel.page_for_tab(panel.TABS[panel.tab].key)
if ae[panel.page]==nil then
panel.page=panel.page_for_tab(panel.TABS[panel.tab].key)
end
local bq=d4()
if bq~=nil then
panel.page="gamemodes"
panel.memory[panel.page]={scroll=0,cursor=1,key=bq}
end
if panel.lastPage==nil and#panel.TABS>0
and OF.util.asks(OF.util,"connected_players")
and#OF.util.connected_players()<=1 then
for index,tab in ipairs(panel.TABS)do
if tab.key=="race"then
panel.tab=index
panel.page=panel.page_for_tab(tab.key)
break
end
end
end
bz(panel.page)
local was=panel.memory[panel.page]
panel.scroll=was~=nil and was.scroll or 0
panel.cursor=was~=nil and was.cursor or 1
panel.confirm=nil
panel.foldAsk=panel.page
panel.mark_arrival()
panel.rebuild()
if was~=nil and was.key~=nil then panel.keep_cursor_on(was.key)end
if was==nil and panel.rest_cursor~=nil then panel.rest_cursor()end
if bq~=nil then d5(bq)end
if OF.util.asks(OF.mapgrid,"restore")then OF.mapgrid.restore(panel)end
if OF.util.asks(OF.input,"hold_mouse")then
OF.input.hold_mouse("panel",true)
end
panel.hold_view(true)
OF.sounds.ui("open",OF.sounds.OPEN)
end
do
local ff=nil
local f7=false
function panel.hold_view(on)
local qx=gFirstPersonCamera
local mR=(OF.util.asks(OF.input,"device")and OF.input.device()=="mouse")
or(tonumber(OF.util.optional("djui_hud_get_raw_mouse_x",0))or 0)~=0
or(tonumber(OF.util.optional("djui_hud_get_raw_mouse_y",0))or 0)~=0
if on and mR and qx~=nil and qx.enabled==true
and OF.util.binding("set_first_person_enabled")~=nil then
OF.util.optional("set_first_person_enabled",nil,false)
f7=true
elseif not on and f7 then
f7=false
OF.util.optional("set_first_person_enabled",nil,true)
end
if on then
if OF.util.optional("camera_config_is_mouse_look_enabled",false)==true
and OF.util.asks(OF.util,"lend_mouse_look")then
OF.util.lend_mouse_look("panel")
end
if qx==nil then return ff~=nil end
if ff==nil then
ff=true
OF.util.look_hold("panel",true,true)
end
return true
end
if ff==nil then return false end
OF.util.look_free("panel")
ff=nil
return true
end
function panel.holds_view()
return panel.open==true
end
function panel.view_held()
return ff~=nil
end
function panel.first_person_set_aside()
return f7
end
end
function panel.close()
if panel.open then
OF.sounds.ui("close",OF.sounds.CLOSE)
if OF.util.asks(OF.input,"swallow_after_close")then OF.input.swallow_after_close()end
end
panel.travelFrom=nil
panel.remember()
local ez=panel.PAGES[panel.page]
if ez~=nil and ez.transient==true then
panel.lastPage=panel.page_for_tab(panel.tab_of(panel.page))
else
panel.lastPage=panel.page
end
panel.open=false
panel.confirm=nil
panel.landed=nil
panel.slider_let_go()
panel.scrollDrag=nil
if panel.forget_active~=nil then panel.forget_active()end
if OF.util.asks(OF.mapgrid,"close")then OF.mapgrid.close(true,true)end
if OF.util.asks(OF.input,"hold_mouse")then
OF.input.hold_mouse("panel",false)
end
panel.hold_view(false)
end
local bH,cA=nil,nil
local j0=0.9
local hO=7
local function c4(m,height)
local i6=height-m.titleHeight-m.tabHeight-m.footerHeight
-cN*2
return math.max(1,math.floor(i6/m.rowHeight))
end
local function metrics()
local ib=OF.util.line_height(ai)
local fH=OF.util.line_height(hx)
local eA=OF.util.line_height(aK)
local ic=OF.util.line_height(j0)
return{
rowText=ib,
rowHeight=ib+c8,
titleHeight=fH+fO*2,
footerHeight=eA+eI*2,
tabHeight=ic+hO*2,
titleText=fH,
footerText=eA,
tabText=ic,
}
end
function panel.rows_that_fit()
local _,_,_,height=panel.geometry()
return c4(metrics(),height)
end
local fg=1
local function k8(x,y,w,h,r,g,b,a)
OF.util.rect(x,y,w,h,r,g,b,a*fg)
end
panel.grid_rect=k8
function panel.fade_now()
return fg
end
do
local j1=2048
local g9,i7={},0
local dQ,fI,ie=nil,nil,nil
function panel.fit_to(bM,scale,room)
local ig=djui_hud_get_font
if ig==nil or type(bM)~="string"
or type(scale)~="number"or scale~=scale
or type(room)~="number"or room~=room then
return OF.util.fit(bM,scale,room)
end
local ox=OF.util
local measure,width,l7=djui_hud_measure_text,ox.width,ox.fit
if measure~=dQ or width~=fI or l7~=ie
or i7>j1 then
g9,i7={},0
dQ,fI,ie=measure,width,l7
end
local ha=ig()
if ha==nil or ha~=ha then return l7(bM,scale,room)end
local eB=g9[ha]
if eB==nil then
eB={whole={}}
g9[ha]=eB
end
local fh=eB
if math.type(scale)=="integer"then fh=eB.whole end
local rooms=fh[scale]
if rooms==nil then
rooms={}
fh[scale]=rooms
end
local kept=rooms[room]
if kept==nil then
kept={}
rooms[room]=kept
end
local eC=kept[bM]
if eC==nil then
eC=l7(bM,scale,room)
kept[bM]=eC
i7=i7+1
end
return eC
end
end
panel.MARQUEE_SPEED=1
panel.MARQUEE_PAUSE=45
do
local i8=32
local kept,b4,fJ={},0,nil
local function split(text,scale)
local width=OF.util.width
if width~=fJ or b4>=i8 then
kept,b4,fJ={},0,width
end
local bN=kept[scale]
local k9=bN~=nil and bN[text]or nil
if k9~=nil then return k9[1],k9[2]end
local dq,f8={},{[0]=0}
for rp in string.gmatch(text,"[%z\1-\127\194-\244][\128-\191]*")do
dq[#dq+1]=rp
f8[#dq]=f8[#dq-1]+width(rp,scale)
end
if bN==nil then
bN={}
kept[scale]=bN
end
bN[text]={dq,f8}
b4=b4+1
return dq,f8
end
function panel.marquee_offset(hb,frame)
if hb<=0 then return 0 end
local i9,speed=panel.MARQUEE_PAUSE,panel.MARQUEE_SPEED
local moving=hb/speed
local phase=(frame or 0)%(i9+moving+i9)
return math.max(0,math.min(hb,(phase-i9)*speed))
end
function panel.marquee(text,scale,room,frame)
if type(text)~="string"or type(scale)~="number"or type(room)~="number"then
return text,0
end
if OF.util.width(text,scale)<=room then return text,0 end
if string.find(text,string.char(92,35),1,true)~=nil then
return panel.fit_to(text,scale,room),0
end
local list,edge=split(text,scale)
local offset=panel.marquee_offset(edge[#list]-room,frame)
local first,la=nil,0
for i=1,#list do
if first==nil and edge[i-1]>=offset-0.001 then first=i end
if edge[i]<=offset+room+0.001 then la=i end
end
if first==nil or la<first then return"",0 end
return table.concat(list,"",first,la),edge[first-1]-offset
end
end
do
local ih={}
function panel.marquee_frame(place,text)
local now=aa()
local hc=ih[place]
if hc==nil or hc.text~=text then
hc={text=text,at=now}
ih[place]=hc
end
return now-hc.at
end
end
function panel.legend_width(list,hd,rq)
local total=0
for index,oy in ipairs(list)do
total=total+OF.util.width(oy.key,aK)+hd*2
+4+OF.util.width(OF.lang.t(oy.label),aK)
if index<#list then total=total+rq end
end
return total
end
do
local cB,cC,a2=9,4,280
panel.FOOTER_GAP=cB
panel.FOOTER_SIDE_PADDING=X
function panel.footer_hints(row,room,chips)
local a_=panel.hints(row)
local aY=0
for _,qy in ipairs(a_)do
if not qy.nav then aY=aY+1 end
end
local function aR()
if chips then return OF.panelskin.legend_width(a_,aK,cB)end
return panel.legend_width(a_,cC,cB)
end
local help=row~=nil and row.help or nil
local c5=help~=nil and help~=""
while#a_>1 and(aR()>room
or(c5 and#a_>aY
and aR()>room-a2))do
table.remove(a_)
end
if c5 and aR()>room-a2 then
for _,lb in ipairs(a_)do
if lb.short~=nil then lb.label=lb.short end
end
end
if c5 then
for index=#a_,1,-1 do
if aR()<=room-a2 then break end
if a_[index].extra and#a_>1 then
table.remove(a_,index)
aY=aY-1
end
end
end
return a_,aY,aR
end
end
do
panel.logoInfo=nil
function panel.logo_info()
if panel.logoInfo==nil then
panel.logoInfo=false
if get_texture_info~=nil then
local ok,ja=pcall(get_texture_info,"oflogo")
if ok and type(ja)=="table"and(ja.width or 0)>0
and(ja.height or 0)>0 then
panel.logoInfo=ja
end
end
end
return panel.logoInfo or nil
end
end
local function dR(rows,j2)
if j2<=0 then return 0 end
for index=j2,1,-1 do
local candidate=rows[index]
if candidate~=nil and candidate.heading then return 1 end
end
return 0
end
panel.pinned_rows=dR
local function ce(cf,j3)
if panel.cursor<1 then return end
local rows=panel.rows or{}
local hidden=dR(rows,panel.scroll)
local bu=panel.scroll+1+hidden
local bW=panel.scroll+cf
if j3 then
if panel.cursor<bu then
panel.cursor=bu
elseif panel.cursor>bW then
panel.cursor=bW
else
return
end
local wanted=panel.cursor
for step=0,#rows do
local at=wanted+step
if panel.is_stop(rows[at])
and at>=bu and at<=bW then
panel.cursor=at
return
end
at=wanted-step
if panel.is_stop(rows[at])
and at>=bu and at<=bW then
panel.cursor=at
return
end
end
return
end
if panel.cursor<bu then
panel.scroll=panel.cursor-1-hidden
if panel.scroll<0 then panel.scroll=0 end
local l8=false
for i=panel.cursor-1,1,-1 do
if panel.is_stop(rows[i])then l8=true break end
end
if not l8 and panel.cursor<=cf then panel.scroll=0 end
elseif panel.cursor>bW then
panel.scroll=panel.cursor-cf
end
end
local oz={}
local function he()
if not panel.open then return end
if OF.jail.active then
panel.close()
return
end
if OF.util.asks(OF.perms,"can")and not OF.perms.can("panel")then
panel.close()
panel.say_no_menu(false)
return
end
if panel.round_tab_only()and az(panel.page)
and panel.tab_of(panel.page)~=panel.ROUND_TAB then
panel.page=panel.page_for_tab(panel.ROUND_TAB)
panel.sync_tab()
panel.rebuild()
end
if panel.forge_only()and az(panel.page)and not panel.forge_page(panel.page)then
panel.page=panel.FORGE_PAGE
panel.history_clear()
panel.sync_tab()
panel.rebuild()
end
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
djui_hud_set_mouse_locked(false)
fg=panel.fade()
local m=metrics()
local x,y,width,height=panel.geometry()
local rows=panel.rows
if rows==nil then rows=panel.rebuild()end
if OF.util.asks(OF.pickgrid,"takes")and OF.pickgrid.takes(panel)then
local lc,ld=djui_hud_get_mouse_x(),djui_hud_get_mouse_y()
local oA=aX==nil
or math.abs(lc-aX)>=1 or math.abs(ld-bE)>=1
aX,bE=lc,ld
local hf=djui_hud_get_mouse_buttons_pressed()
local oB=OF.util.has_flag(hf,L_MOUSE_BUTTON)or OF.input.mouse_pressed(L_MOUSE_BUTTON)
local oC=OF.util.has_flag(hf,R_MOUSE_BUTTON)or OF.input.mouse_pressed(R_MOUSE_BUTTON)
OF.pickgrid.render(lc,ld,oB,oC,oA,djui_hud_get_mouse_scroll_y())
OF.util.rect(lc+1,ld+1,9,2,0,0,0,150)
OF.util.rect(lc+1,ld+1,2,9,0,0,0,150)
OF.util.rect(lc,ld,9,2,aH().r,aH().g,aH().b,255)
OF.util.rect(lc,ld,2,9,aH().r,aH().g,aH().b,255)
return
end
local bO=y+m.titleHeight+m.tabHeight+cN
local av=c4(m,height)
panel.visibleRows=av
local bd=panel.lab_layout(width)
m=OF.panelskin.metrics(m)
x,y,width,height=bd.lx,bd.ly,bd.lw,bd.lh
bO=bd.ly
av=OF.panelskin.rows_in(bd,m)
panel.visibleRows=av
local fi=panel.level_band(rows,width)
local al=math.max(0,#rows-av)
local j4=panel.scrollToEnd==true
if panel.scrollToEnd then
panel.scroll=al
panel.scrollToEnd=false
end
local ab=djui_hud_get_mouse_x()
local ad=djui_hud_get_mouse_y()
local bI=aX==nil
or math.abs(ab-aX)>=1 or math.abs(ad-bE)>=1
aX,bE=ab,ad
local jb=3
local eD=djui_hud_get_mouse_scroll_y()
local j5=y+m.titleHeight
local hg=ad>=j5 and ad<=j5+m.tabHeight
and ab>=x and ab<=x+width
if bd then
local ii=bd.tabBar
hg=ad>=ii.y and ad<=ii.y+ii.h
and ab>=ii.x and ab<=ii.x+ii.w
end
local hh=hg and eD or 0
if hh~=0 then eD=0 end
local hi=12
local le=x+width-5
local bX=bO
local cg=av*m.rowHeight
local fj=ab>=le-hi and ab<=le+hi
and ad>=bX and ad<=bX+cg
local cD=0
if al>0 and not hg and fj then
cD=eD
if cD~=0 then eD=0 end
end
panel.scroll=panel.scroll-eD*jb
panel.scroll=math.floor(OF.util.clamp(panel.scroll,0,al))
if cD~=0 and panel.jump_section(cD>0 and-1 or 1)then
OF.sounds.ui("move",OF.sounds.MOVE)
end
local lf=cr==panel.page
ce(av,
(lf or j4)and panel.scroll~=ew)
panel.scroll=math.floor(OF.util.clamp(panel.scroll,0,al))
ew=panel.scroll
cr=panel.page
local fk=djui_hud_get_mouse_buttons_pressed()
local aL=OF.util.has_flag(fk,L_MOUSE_BUTTON)
or OF.input.mouse_pressed(L_MOUSE_BUTTON)
local aE=OF.util.has_flag(fk,R_MOUSE_BUTTON)
or OF.input.mouse_pressed(R_MOUSE_BUTTON)
local bA=M_MOUSE_BUTTON~=nil and(OF.util.has_flag(fk,M_MOUSE_BUTTON)
or OF.input.mouse_pressed(M_MOUSE_BUTTON))
local j6=OF.util.asks(OF.mapgrid,"is_open")and OF.mapgrid.is_open()
local j7,j8=aL,aE
if j6 then aL,aE,bA=false,false,false end
local lg,lh=aL,aE
if panel.pop~=nil then aL,aE,bA=false,false,false end
local qz=OF.util.has_flag(
OF.util.optional("djui_hud_get_mouse_buttons_down",0),L_MOUSE_BUTTON)
if aL then
local target=panel.crumb_at(ab,ad)
if target~=nil then
OF.sounds.ui("back",OF.sounds.MOVE)
panel.back_to(target)
return
end
end
OF.panelskin.backdrop(true)
if OF.panelskin.chrome(bd,{mouseX=ab,mouseY=ad,clicked=aL,
wheel=hh,now=OF.util.optional("get_global_timer",0)or 0})then
return
end
panel.listLeft,panel.drawScale=x+X,ai
panel.drawFont=bd and FONT_ALIASED or FONT_NORMAL
panel.rankChipNow=nil
panel.boxSlot=nil
djui_hud_set_font(FONT_ALIASED)
bd.boxCell=bd.boxCellFixed or panel.row_width(panel.tick(true,""),ai)
bd.boxes=0
panel.boxSlot=bd.boxCell
for _,each in ipairs(rows)do
bd.boxes=math.max(bd.boxes,#(OF.panelskin.split_boxes(each.text)))
end
local jc=nil
if panel.scroll>0 then
for index=panel.scroll,1,-1 do
local candidate=rows[index]
if candidate~=nil and candidate.heading then
jc=candidate
break
end
end
end
local mS,lj=panel.row_look,panel.slot_look
local ij=panel.cursor_look(panel.cursor,panel.scroll)
local ik=panel.cursor-panel.scroll
local d6=1
if jc~=nil then
panel.stuck_look(jc,x,bO,width,m.rowHeight)
d6=2
end
if panel.plate_look~=nil then
panel.plate_look(rows[panel.cursor],bO,m.rowHeight,ik,ij,d6,av)
end
for i=d6,av do
local index=i+panel.scroll
local r=rows[index]
if r~=nil then
local fl,jd=bO+(i-1)*m.rowHeight,m.rowHeight
fl,jd=lj(i,bO,m.rowHeight,ik,ij)
local bJ=panel.is_stop(r)
local cE=(al>0)and aO or 0
local bP=bJ
and ab>=x and ab<=x+width-cE
and ad>=fl and ad<=fl+jd
local fm,il=OF.util.in_font_call(panel.drawFont,panel.alt_zone,r,x+X)
local aS=bP and fm~=nil
and ab<il and ab>=fm
local bY,bf=nil,nil
if r.slider~=nil and r.slider.steps>0 and(r.slider.onChange~=nil
or(r.slider.mine~=nil and r.slider.mine.onChange~=nil))then
bY,bf=panel.slider_columns(x,width,
fi,al>0)
end
local im=bP and bY~=nil and not aS
and ab>=bY-6 and ab<=bY+bf+6
if bP and bI then panel.cursor=index end
if aS then
if aE and r.clearMine~=nil then
aE=false
OF.sounds.ui_press(r,true,OF.sounds.TICK)
panel.run(r.clearMine,true)
return
end
end
if im and aL then
panel.sliderDrag={index=index,x=bY,w=bf,
row=panel.row_identity(r)}
local mine=r.slider.mine
if mine~=nil and mine.onChange~=nil then
local function at(v)
return bY+bf*((v or 0)/math.max(1,r.slider.steps))
end
local j9=mine.value~=nil and at(mine.value)or nil
if r.slider.onChange==nil or(j9~=nil
and math.abs(ab-j9)<math.abs(ab-at(r.slider.value)))then
panel.sliderDrag.mine=true
end
end
end
local lk=panel.sliderDrag
if lk~=nil and lk.index==index
and(r.slider==nil or r.slider.steps==nil or r.slider.steps<=0
or panel.row_identity(r)~=lk.row)then
panel.slider_let_go()
end
if panel.sliderDrag~=nil and panel.sliderDrag.index==index then
if not OF.util.has_flag(
OF.util.optional("djui_hud_get_mouse_buttons_down",0),
L_MOUSE_BUTTON)then
panel.slider_let_go()
else
panel.cursor=index
local ps=OF.util.clamp(
(ab-panel.sliderDrag.x)
/math.max(1,panel.sliderDrag.w),0,1)
local wanted=math.floor(ps*r.slider.steps+0.5)
local change,now=r.slider.onChange,r.slider.value
if panel.sliderDrag.mine and r.slider.mine~=nil then
change,now=r.slider.mine.onChange,r.slider.mine.value
if now==nil then now=r.slider.value end
end
local cF=panel.sliderDrag
local ll=cF.sent
if ll==nil then ll=now end
if change~=nil and wanted~=ll then
local l9=aa()
local pt=OF.util.is_host()==false
if pt and cF.at~=nil
and l9-cF.at<panel.SLIDER_ASK_GAP then
cF.queued,cF.queuedChange=wanted,change
else
OF.sounds.ui("slider_step",OF.sounds.MOVE)
cF.sent,cF.at=wanted,l9
cF.queued,cF.queuedChange=nil,nil
panel.run(function()change(wanted)end)
return
end
end
end
end
if bP and bA and OF.util.asks(OF.shortcuts,"toggle_pin")then
OF.shortcuts.toggle_pin(panel.page,r)
return
end
if bP and r.grid~=nil and(bI or aL)then
local oD=panel.grid_cell_at(r,x,width,cE,ab)
if oD~=nil then panel.grid_select(r,oD)end
end
if bP and aL and not im then
local pu=aS and r.altAction or r.action
local sound=OF.sounds.MOVE
if pu~=nil then
sound=(panel.row_ticks(r)and not aS)
and OF.sounds.TICK or OF.sounds.PICK
end
OF.sounds.ui_press(r,aS,sound)
panel.cursor=index
if OF.util.asks(OF.shortcuts,"used")then OF.shortcuts.used(panel.page,r)end
if aS then
panel.run(r.altAction,r.altMine==true)
else
panel.run(r.action)
end
return
end
if aL and not bJ and(r.needs~=nil or r.hostOnly or r.lockedBy~=nil)
and ab>=x and ab<=x+width-cE
and ad>=fl and ad<=fl+jd then
local frame=OF.util.optional("get_global_timer",0)or 0
if frame~=b3 then
b3=frame
OF.sounds.ui("error",OF.sounds.DENIED)
end
end
local c=oz
c.r,c.index,c.slot,c.x,c.y,c.h,c.width=r,index,i,x,fl,jd,width
c.lit,c.selectable=bJ and index==panel.cursor,bJ
c.boxes,c.maxScroll,c.reserved=bd.boxes,al,cE
c.trackX,c.trackW,c.rowBand=bY,bf,fi
if c.trackX==nil and r.slider~=nil and(r.slider.steps or 0)>0 then
c.trackX,c.trackW=panel.slider_columns(x,width,fi,al>0)
end
c.inAlt,c.altFrom,c.altZone=aS,fm,il
c.place=OF.util.asks(OF.edgemenu,"place_of")and OF.edgemenu.place_of(index)or 0
mS(c)
end
end
if al>0 then
local qA=av/(#rows)
local ch=math.max(18,math.floor(cg*qA))
local room=cg-ch
local cs=bX+math.floor(room*(panel.scroll/al))
if not qz then
panel.scrollDrag=nil
elseif panel.scrollDrag==nil and aL and fj then
local mT=ad>=cs and ad<=cs+ch
if mT then
panel.scrollDrag={dy=ad-cs}
elseif panel.jump_end(ad<cs and-1 or 1)then
OF.sounds.ui("move",OF.sounds.MOVE)
end
end
if panel.scrollDrag~=nil and room>0 then
local wanted=(ad-panel.scrollDrag.dy-bX)/room
panel.scroll=math.floor(
OF.util.clamp(wanted*al+0.5,0,al))
cs=bX+math.floor(room*(panel.scroll/al))
end
local oE=(panel.scrollDrag~=nil or fj)and 255 or 190
local r0,r1,r2=cL()
OF.panelskin.thumb(le,cs,ch,r0,r1,r2,oE)
end
djui_hud_set_font(FONT_NORMAL)
local under=rows and rows[panel.cursor]or nil
local hj=panel.hints(under)
local oF=0
for _,qB in ipairs(hj)do
if not qB.nav then oF=oF+1 end
end
OF.panelskin.footer(bd,hj,oF,aK)
local card=panel.card_row(under)
local _,level=panel.slider_face(card or{})
if card~=nil and card.smallRight then level=nil end
OF.panelskin.detail(bd,card,level,OF.util.optional("get_global_timer",0)or 0)
if j6 then OF.mapgrid.render(ab,ad,j7,j8,bI)end
if panel.pop~=nil then panel.pop_render(ab,ad,lg,lh,bI)end
OF.util.rect(ab+1,ad+1,9,2,0,0,0,150)
OF.util.rect(ab+1,ad+1,2,9,0,0,0,150)
OF.util.rect(ab,ad,9,2,aH().r,aH().g,aH().b,255)
OF.util.rect(ab,ad,2,9,aH().r,aH().g,aH().b,255)
if aE then
OF.sounds.ui("back",OF.sounds.BACK)
panel.back()
end
end
local function ka()
panel.enrol_forgetting()
if panel.confirm~=nil then
panel.confirm.timer=panel.confirm.timer+1
if panel.confirm.timer>ck then
panel.confirm=nil
panel.mark_dirty()
end
end
if aa()%30==0 then panel.catch_up_cohosts()end
if panel.open then panel.hold_view(true)end
panel.hold_game_hud(panel.open)
if not panel.open then return end
panel.age_pending()
panel.watch_live()
bb=bb+1
local every=panel.SLOW_PAGES[panel.page]and panel.SLOW_REFRESH or fa
local ma=OF.util.asks(OF.mapgrid,"holds_rows")and OF.mapgrid.holds_rows()
local hk=bb>=every and not ma
local mb=panel.roomsPage~=nil and panel.roomsPage==panel.page and panel.rows~=nil
and OF.util.asks(OF.util,"levels_ahead_take")
if panel.dirty or panel.rows==nil or hk then
if hk and mb and not panel.dirty then
local mU=OF.util.levelMemo
OF.util.levelMemo=OF.util.levels_ahead_take()
panel.rebuild()
OF.util.levelMemo=mU
else
panel.rebuild()
end
elseif mb and not ma then
OF.util.levels_ahead_step(math.max(1,every-1))
end
end
panel.stickRows=0
panel.STICK_SCROLL_SLOW=0.15
panel.STICK_SCROLL_FAST=0.85
function panel.stick_scroll(m)
if m==nil or m.controller==nil then return 0 end
local y=tonumber(m.controller.extStickY)or 0
local lm=OF.input.DEVICE_DEAD
local moved=0
if math.abs(y)<=lm or OF.input.mouse_busy()then
panel.stickRows=0
else
local oG=OF.util.clamp((math.abs(y)-lm)/(80-lm),0,1)
local rate=panel.STICK_SCROLL_SLOW
+(panel.STICK_SCROLL_FAST-panel.STICK_SCROLL_SLOW)*oG*oG
panel.stickRows=panel.stickRows+(y>0 and-rate or rate)
local whole=panel.stickRows>=0 and math.floor(panel.stickRows)
or-math.floor(-panel.stickRows)
if whole~=0 then
panel.stickRows=panel.stickRows-whole
local most=math.max(0,#(panel.rows or{})-(panel.visibleRows or 0))
local before=panel.scroll
panel.scroll=math.floor(OF.util.clamp(panel.scroll+whole,0,most))
moved=panel.scroll-before
end
end
OF.input.claim_camera(m)
return moved
end
local bB
do
local aJ=false
local hl=nil
local cG,d7=false,nil
local function U(button)
if cG then return false end
local input=d7
return input.pressed(button)
end
local function aj(button)
if cG then return false end
local input=d7
return input.repeated(button)
end
function bB(m)
OF.input.poll(m)
local input=OF.input
if not panel.open then
if OF.util.asks(OF.input,"swallow_step")then OF.input.swallow_step(m)end
local bw=OF.input.opener()
if OF.util.asks(OF.input,"dpad_held")and OF.input.dpad_held()then
panel.openAt=nil
return
end
if OF.util.asks(OF.pointpick,"step")and OF.pointpick.step(m,bw)then
OF.input.take(m,bw)
return
end
local io=OF.util.asks(OF.quickslots,"claims")and OF.quickslots.claims(bw)
local Q=OF.quickslots
local tick=aa()or 0
if panel.openAt~=nil then
if io or(Q~=nil and Q.HOLD~=nil and input.held(Q.HOLD))or tick-panel.openAt>30 then
panel.openAt=nil
elseif tick>=panel.openAt then
panel.openAt=nil
panel.show()
OF.input.take(m,bw)
return
else
OF.input.take(m,bw)
end
end
if input.pressed(bw)and not io then
local wait=(OF.util.asks(Q,"live")and Q.live())and tonumber(Q.CHORD_FRAMES)or 0
if wait>0 then
panel.openAt=tick+wait
OF.input.take(m,bw)
else
panel.show()
OF.input.take(m,bw)
end
end
return
end
local bQ=OF.input.mouse_busy()
cG,d7=bQ,input
if OF.util.asks(OF.pickgrid,"input")and OF.pickgrid.input(m,input,U,aj)then
OF.input.claim(m,OF.input.PANEL_BUTTONS,OF.input.panel_stop())
OF.input.claim_camera(m)
return
end
if OF.util.asks(OF.mapgrid,"input")and OF.mapgrid.input(m,input,U,aj)then
OF.input.claim(m,OF.input.PANEL_BUTTONS,OF.input.panel_stop())
OF.input.claim_camera(m)
return
end
if panel.pop~=nil and panel.pop.page==panel.page and OF.util.asks(OF.quickslots,"panel_input")then
local it=panel.pop.items and panel.pop.items[panel.pop.at]or nil
if it~=nil and it.quickKey~=nil and OF.quickslots.panel_input(m,it,U,input)then
OF.input.claim(m,OF.input.PANEL_BUTTONS,OF.input.panel_stop())
return
end
end
if panel.pop_input(m,U,aj)then
OF.input.claim(m,OF.input.PANEL_BUTTONS,OF.input.panel_stop())
OF.input.claim_camera(m)
return
end
if panel.page=="active"and X_BUTTON~=nil and U(X_BUTTON)then
local here=panel.rows and panel.rows[panel.cursor]
if here~=nil and here.diffPage~=nil and OF.util.asks(OF.find,"jump")then
OF.sounds.ui("open",OF.sounds.PICK)
OF.find.jump(here.diffPage,here.diffKey)
OF.input.claim(m,OF.input.PANEL_BUTTONS,OF.input.panel_stop())
return
end
end
if OF.util.asks(OF.quickslots,"panel_input")
and OF.quickslots.panel_input(m,panel.rows and panel.rows[panel.cursor],U,input)then
OF.input.claim(m,OF.input.PANEL_BUTTONS,OF.input.panel_stop())
return
end
if U(Z_TRIG)then
aJ=false
hl=panel.cursor
end
local je=not bQ and input.held(Z_TRIG)
local ip=panel.ends_on_dpad()
local mc=false
if(je or ip)and(U(U_JPAD)or U(D_JPAD))then
mc=true
if je then aJ=true end
if panel.jump_end(U(U_JPAD)and-1 or 1)then OF.sounds.ui("move",OF.sounds.MOVE)end
end
local step=0
if not mc and not je and not ip then
if aj(D_JPAD)then step=1 end
if aj(U_JPAD)then step=-1 end
end
local kb=OF.input.arrows_are_keys(m)
if kb then
if step==0 and aj(D_CBUTTONS)then
step=1
OF.input.take(m,D_CBUTTONS)
end
if step==0 and aj(U_CBUTTONS)then
step=-1
OF.input.take(m,U_CBUTTONS)
end
end
local fK=input.stick_step(m)
local jf,ln=panel.stick_slide(m)
if ln then fK=0 end
if step==0 and not bQ then step=fK end
if step~=0 then
panel.move_cursor(step)
OF.sounds.ui("move",OF.sounds.MOVE)
end
panel.stick_scroll(m)
local dr=not bQ and input.held(Z_TRIG)
panel.zHeldNow=dr
local jump=0
if U(R_TRIG)then
if dr then jump=1 else panel.next_tab(1)end
end
if U(L_TRIG)then
if dr then jump=-1 else panel.next_tab(-1)end
end
if jump~=0 then
aJ=true
if panel.jump_section(jump)then OF.sounds.ui("move",OF.sounds.MOVE)end
end
local br=0
if aj(R_JPAD)then br=1 end
if aj(L_JPAD)then br=-1 end
if br==0 and not bQ then br=jf end
if kb then
if br==0 and aj(R_CBUTTONS)then
br=1
OF.input.take(m,R_CBUTTONS)
end
if br==0 and aj(L_CBUTTONS)then
br=-1
OF.input.take(m,L_CBUTTONS)
end
end
if br~=0 then
panel.nudge(br)
if dr then aJ=true end
end
local current=panel.rows and panel.rows[panel.cursor]
if dr and not aJ and hl==panel.cursor then
panel.zHoldFrames=(panel.zHoldFrames or 0)+1
if panel.zHoldFrames==panel.HOLD_Z_FRAMES and current~=nil
and current.clearMine~=nil then
aJ=true
OF.sounds.ui_press(current,true,OF.sounds.TICK)
panel.run(current.clearMine,true)
current=panel.rows and panel.rows[panel.cursor]
end
else
panel.zHoldFrames=0
end
if not bQ and input.released(Z_TRIG)then
local jg=current~=nil and current.altAction or nil
if not aJ and jg~=nil and hl==panel.cursor then
local oH=not current.altPad and panel.has_box(current)
OF.sounds.ui_press(current,true,oH and OF.sounds.TICK or OF.sounds.PICK)
if OF.util.asks(OF.shortcuts,"used")then OF.shortcuts.used(panel.page,current)end
panel.run(jg,current.altMine==true)
current=panel.rows and panel.rows[panel.cursor]
elseif not aJ and jg==nil and hl==panel.cursor then
if panel.step_mode_sort(1)then current=panel.rows and panel.rows[panel.cursor]end
end
aJ=false
hl=nil
end
if dr and(U(A_BUTTON)or U(B_BUTTON)
or U(START_BUTTON))then
aJ=true
end
if U(A_BUTTON)and current~=nil then
local sound=OF.sounds.MOVE
if current.action~=nil then
sound=panel.row_ticks(current)and OF.sounds.TICK
or OF.sounds.PICK
end
OF.sounds.ui_press(current,false,sound)
if OF.util.asks(OF.shortcuts,"used")then OF.shortcuts.used(panel.page,current)end
panel.run(current.action)
elseif U(B_BUTTON)then
OF.sounds.ui("back",OF.sounds.BACK)
panel.back()
elseif U(START_BUTTON)then
panel.close()
elseif Y_BUTTON~=nil and U(Y_BUTTON)and current~=nil
and OF.util.asks(OF.shortcuts,"toggle_pin")then
OF.shortcuts.toggle_pin(panel.page,current)
end
OF.input.claim(m,OF.input.PANEL_BUTTONS,OF.input.panel_stop())
end
end
local ay=nil
local aT={toldPad=false,toldDraw=false}
local bK=0
local fL=0
local function ct(m)
if m==nil or m.playerIndex~=0 then return end
local ok,rs=pcall(bB,m)
if ok then return end
ay=panel.short_reason(rs)
if not aT.toldPad then
aT.toldPad=true
OF.util.chat(OF.lang.t("The mod menu's controls hit an error:")
.." "..ay,"warn")
OF.notify.show("The mod menu's controls hit an error - it is in chat","bad",8)
end
end
local function ci(m)
if m==nil or m.playerIndex~=0 then return end
fL=bK
ct(m)
end
function panel.controller_failure()
return ay
end
local ao=nil
function panel.short_reason(rt)
local text=tostring(rt)
local at=string.find(text,"[^/\\]+%.lua:%d+:")
if at~=nil then return string.sub(text,at)end
local path,rest=string.match(text,'^%[string "(.-)"%](.*)$')
if path==nil then return text end
return(string.match(path,"([^/\\]+)$")or path)..rest
end
panel.DOOR_ROOM=20
function panel.wrap(text,scale,width,hm)
local lines={}
local rest=text
while rest~=""and#lines<hm do
local hn=OF.util.fit(rest,scale,width)
local kept=hn
local cut=string.match(hn,"^(.*)%.%.%.$")
if cut~=nil then kept=cut end
if kept==""then break end
if#kept<#rest then
local jh=nil
for at=#kept,math.floor(#kept*0.5),-1 do
if string.sub(kept,at,at)==" "then jh=at break end
end
if jh~=nil then kept=string.sub(kept,1,jh)end
end
table.insert(lines,#lines+1<hm and kept or hn)
rest=string.sub(rest,#kept+1)
end
if#lines==0 then return{text}end
return lines
end
function panel.break_for_test(mV,lo)
ao=mV
ay=lo
end
function panel.render_failure()
return ao
end
function panel.forget_failure()
ao=nil
ay=nil
aT.toldDraw=false
aT.toldPad=false
end
local function fo()
local rows=panel.rows
if type(rows)~="table"then return false end
local dS=djui_hud_get_screen_width()
local width=math.min(520,dS-40)
local x=(dS-width)*0.5
local y=40
local cH=16
local eE=math.min(#rows,18)
djui_hud_set_color(0,0,0,235)
djui_hud_render_rect(x-10,y-10,width+20,46+eE*cH)
djui_hud_set_color(255,220,80,255)
djui_hud_print_text("oldfart's Lobby v"..tostring(OF.VERSION)
.." - plain mode (the styled menu could not draw)",x,y,0.55)
y=y+20
local first=1
local cursor=panel.cursor or 1
if cursor>eE then first=cursor-eE+1 end
for offset=0,eE-1 do
local index=first+offset
local row=rows[index]
if row==nil then break end
local text=tostring(row.text or"")
if row.right~=nil and row.right~=""then
text=text.."   -   "..tostring(row.right)
end
if index==cursor then
djui_hud_set_color(255,255,255,255)
text="> "..text
elseif row.action~=nil then
djui_hud_set_color(200,200,200,255)
text="  "..text
else
djui_hud_set_color(140,140,140,255)
text="  "..text
end
djui_hud_print_text(text,x,y+offset*cH,0.5)
end
djui_hud_set_color(150,150,150,255)
djui_hud_print_text("A press   B back   /ofdiag for why this happened",
x,y+eE*cH+4,0.5)
return true
end
local c6
do
local fV=4
local cj=nil
local iq={x=0,y=0,w=0,h=0}
local function ho(hp,hq)
if bH==nil then
bH,cA=hp,hq
return false
end
local moved=math.abs(hp-bH)>=1
or math.abs(hq-cA)>=1
bH,cA=hp,hq
local now=OF.util.optional("get_global_timer",0)
if moved then cj=now end
if cj==nil then return false end
return(now-cj)<fV*30
end
function c6()
panel.badgeRect=nil
if panel.open then return end
if OF.jail~=nil and OF.jail.active then return end
if type(OF.util)~="table"or OF.util.optional==nil then return end
local eF=OF.util.optional("djui_hud_get_mouse_x",nil)
local eG=OF.util.optional("djui_hud_get_mouse_y",nil)
if eF==nil or eG==nil then return end
if not ho(eF,eG)then return end
local label=OF.lang.t("Menu")
local kc,ji=OF.util.text_size(label,0.9)
local w,h=kc+18,ji+10
local x=djui_hud_get_screen_width()-w-12
local y=12
iq={x=x,y=y,w=w,h=h}
panel.badgeRect=iq
local over=eF>=x and eF<=x+w
and eG>=y and eG<=y+h
OF.util.plate(x,y,w,h)
local lp=OF.util.gold()
OF.util.text(label,x+9,y+5,0.9,
over and lp.r or 220,over and lp.g or 220,
over and lp.b or 220,255)
local mW=OF.util.has_flag(
OF.util.optional("djui_hud_get_mouse_buttons_pressed",0),L_MOUSE_BUTTON)
if over and mW then panel.show()end
end
end
local function fp()
pcall(c6)
if not panel.open then
if panel.closing_look~=nil then pcall(panel.closing_look)end
return
end
ai,c8=OF.panelskin.ROW_SCALE,OF.panelskin.ROW_GAP
local H=OF.hud
if H~=nil and H.hold_round~=nil then H.hold_round(true)end
local ok,kd=pcall(he)
if H~=nil and H.hold_round~=nil then H.hold_round(false)end
ai,c8=panel.ROW_SCALE,panel.ROW_GAP
if ok then return end
local fM=false
local mX=pcall(function()fM=fo()end)
if mX and fM then
if not aT.toldDraw then
aT.toldDraw=true
local qC=pcall(function()
ao=panel.short_reason(kd)
OF.util.chat(OF.lang.fill("oldfart's Lobby v@ - @",
tostring(OF.VERSION),OF.lang.t("The mod menu could not draw:"))
.." "..ao,"warn",{now=true})
OF.util.chat(tostring(kd),nil,{more=true,now=true})
OF.util.chat(
OF.lang.t("Type /ofdiag for the full picture, and say what it shows."),nil,{more=true,now=true})
OF.notify.show("The menu is in plain mode - the reason is in chat","bad",6)
end)
if not qC then
pcall(djui_chat_message_create,
"oldfart".."'s Lobby v"..tostring(OF.VERSION)
.." - the menu is in plain mode: "..tostring(kd))
pcall(djui_chat_message_create,
"  Type /ofdiag and say what it shows.")
end
end
return
end
ao=panel.short_reason(kd)
if not aT.toldDraw then
aT.toldDraw=true
OF.util.chat(OF.lang.fill("oldfart's Lobby v@ - @",
tostring(OF.VERSION),OF.lang.t("The mod menu could not draw:"))
.." "..ao,"warn",{now=true})
OF.util.chat(tostring(kd),nil,{more=true,now=true})
OF.util.chat(
OF.lang.t("Type /ofdiag for the full picture, and say what it shows."),nil,{more=true,now=true})
OF.notify.show("The mod menu hit an error - it is in chat","bad",6)
end
local width=math.min(560,djui_hud_get_screen_width()-40)
local x=(djui_hud_get_screen_width()-width)*0.5
local y=djui_hud_get_screen_height()*0.35
local lines=panel.wrap(ao,0.7,width,3)
OF.util.rect(x-8,y-8,width+16,56+#lines*18,0,0,0,230)
OF.util.text(OF.lang.t("oldfart's Lobby - the mod menu could not draw"),x,y,0.9,
255,100,100,255)
for i,line in ipairs(lines)do
OF.util.text(line,x,y+8+i*18,0.7,220,220,220,255)
end
local missing=OF.missing_parts and OF.missing_parts()or{}
local oI="B or right-click closes this. Say this line in the lobby."
if#missing>0 then
oI="Did not load: "..OF.util.fit(table.concat(missing,", "),0.7,width)
end
OF.util.text(oI,x,y+22+#lines*18,0.7,170,170,170,255)
end
local function dB()
bK=bK+1
if bK-fL<2 then return end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.controller==nil then return end
ct(m)
end
hook_event(HOOK_ON_HUD_RENDER,function()
local ok,ru=pcall(fp)
if OF.util~=nil and type(OF.util.paint_above_menu)=="function"then
pcall(OF.util.paint_above_menu)
end
if not ok then error(ru,0)end
end,{group="any"})
hook_event(HOOK_UPDATE,ka)
hook_event(HOOK_BEFORE_MARIO_UPDATE,ci,{seat=OF.LOCAL_MARIO,pad=true})
hook_event(HOOK_UPDATE,dB)
hook_chat_command("mm","- open the oldfart mod menu",function()
panel.toggle()
return true
end)
hook_chat_command("say","- announce a message to the whole lobby",function(oJ)
if not OF.util.allowed("message")then return true end
if oJ==nil or oJ==""then return false end
OF.net.announce(oJ)
return true
end)
hook_chat_command("tell","- - show one player a big on-screen message",function(oK)
if not OF.util.allowed("message")then return true end
if oK==nil or oK==""then return false end
local name,text=string.match(oK,"^(%S+)%s+(.+)$")
if name==nil then
OF.util.chat(OF.lang.t("Usage: /tell [name] [text]"))
return true
end
local target=OF.util.named_player(name)
if target==nil then return true end
OF.net.announce_to({network_global_index_from_local(target)},text)
OF.util.chat(OF.lang.fill("Message shown to @.",OF.util.name_safe(gNetworkPlayers[target].name)))
return true
end)
local function bx()
if OF.groups.free_here()then
return false
end
OF.util.chat(OF.lang.t("a round or a run owns where everybody is standing"),"warn")
return true
end
hook_chat_command("go","<place> - send the lobby somewhere, or 'me <place>' for just you",
function(md)
if bx()then return true end
md=md or""
local alone=false
local wanted=string.match(md,"^%s*me%s+(.+)$")
if wanted~=nil then
alone=true
else
wanted=string.match(md,"^%s*(.-)%s*$")
end
if wanted==nil or wanted==""then
OF.util.chat(OF.lang.t("Usage: /go [me] <place>, for example /go Rainbow"))
return true
end
if not OF.util.allowed(alone and"teleport_self"or"warp_lobby")then
return true
end
local entry=OF.util.find_destination(wanted)
if entry==nil then
OF.util.chat(OF.lang.fill("Nowhere called '@'.",wanted),"warn")
return true
end
if entry.point~=nil then
if alone then
OF.net.teleport_to_position(entry.point)
else
local ok,why=OF.net.send_everyone_to_position(entry.point)
OF.net.report_move(ok,why,
OF.lang.fill("Sent everybody to @",
OF.util.accent()..entry.name))
end
return true
end
local pR=OF.util.destination_act(entry)
if alone then
OF.net.warp_local(entry.level,entry.area,pR)
return true
end
if OF.util.report(OF.net.warp_everyone(entry.level,entry.area,pR))then
OF.util.chat(OF.lang.fill("Loading @ for everybody.",entry.name))
end
return true
end)
do
panel.TP_OTHERS_TIER=OF.TIER~=nil and OF.TIER.MOD or nil
function panel.tp_tokens(rv)
local out,hr,dt={},"",0
for pv in string.gmatch(rv or"",".")do
if pv=="["then dt=dt+1 end
if pv=="]"and dt>0 then dt=dt-1 end
if dt==0 and string.match(pv,"%s")then
if hr~=""then table.insert(out,hr)end
hr=""
else
hr=hr..pv
end
end
if hr~=""then table.insert(out,hr)end
return out
end
function panel.tp_coord(token)
if token==nil then return nil end
local lq=string.sub(token,1,1)
if lq=="~"or lq=="^"then
local rest=string.sub(token,2)
local n=rest==""and 0 or tonumber(rest)
if n==nil then return nil end
return lq=="~"and"rel"or"local",n
end
local n=tonumber(token)
if n==nil then return nil end
return"abs",n
end
local tp={}
tp.MIX="Cannot mix world & local coordinates (everything must either use ^ or not)"
tp.ONE="Only one entity is allowed, but the provided selector allows more than one"
tp.BAD="Incorrect argument for command"
function panel.tp_location(a,b,c)
local qD,va=panel.tp_coord(a)
local qE,vb=panel.tp_coord(b)
local qF,vc=panel.tp_coord(c)
if qD==nil or qE==nil or qF==nil then return nil,tp.BAD end
local locals=(qD=="local"and 1 or 0)+(qE=="local"and 1 or 0)
+(qF=="local"and 1 or 0)
if locals~=0 and locals~=3 then return nil,tp.MIX end
local m=gMarioStates[0]
if m==nil then return nil,tp.BAD end
if locals==3 then
local yaw=(m.faceAngle.y or 0)*math.pi*2/65536
local rw,rx=math.sin(yaw),math.cos(yaw)
local r3,r4=rx,-rw
return{x=m.pos.x+r3*va+rw*vc,y=m.pos.y+vb,
z=m.pos.z+r4*va+rx*vc}
end
return{x=qD=="rel"and m.pos.x+va or va,
y=qE=="rel"and m.pos.y+vb or vb,
z=qF=="rel"and m.pos.z+vc or vc}
end
function tp.dist_to_me(rz)
local me,m=gNetworkPlayers[0],gMarioStates[rz]
local qG=gNetworkPlayers[rz]
if me==nil or qG==nil or m==nil or gMarioStates[0]==nil then return nil end
if qG.currLevelNum~=me.currLevelNum or qG.currAreaIndex~=me.currAreaIndex then
return nil
end
local o=gMarioStates[0].pos
local dx,dy,dz=m.pos.x-o.x,m.pos.y-o.y,m.pos.z-o.z
return math.sqrt(dx*dx+dy*dy+dz*dz)
end
function panel.tp_entity(token)
if token==nil or token==""then return nil,tp.BAD end
local letter,hs=string.match(token,"^@([sprane])%[(.*)%]$")
if letter==nil then letter=string.match(token,"^@([sprane])$")end
if letter==nil and string.sub(token,1,1)=="@"then
return nil,"Unknown selector type '"..token.."'"
end
if letter==nil then
local rA=OF.util.find_player_by_name(token)
if rA==nil then return{players={},single=true}end
return{players={rA},single=true}
end
hs=hs or""
if letter=="e"or letter=="n"then
local spec,why=OF.net.parse_selector_args(hs,false)
if spec==nil then return nil,why end
return{things={sel=letter,args=hs},
single=letter=="n"or spec.limit==1}
end
local spec,why=OF.net.parse_selector_args(hs,true)
if spec==nil then return nil,why end
local fq={}
for index,entry in ipairs(OF.util.connected_players())do
local qH=entry.localIndex
local ok=letter~="s"or qH==0
local name=string.lower(OF.util.plain(entry.np.name or""))
if spec.name~=nil and name~=spec.name then ok=false end
for _,lr in ipairs(spec.notNames)do
if name==lr then ok=false end
end
for _,lt in ipairs(spec.notTypes)do
if lt=="player"then ok=false end
end
local d=tp.dist_to_me(qH)
if(letter=="p"or spec.dmin~=nil or spec.dmax~=nil)and d==nil then
ok=false
end
if spec.dmin~=nil and d~=nil and d<spec.dmin then ok=false end
if spec.dmax~=nil and d~=nil and d>spec.dmax then ok=false end
if ok then table.insert(fq,{li=qH,d=d,order=index})end
end
local hP=(letter=="p"and"nearest")or(letter=="r"and"random")
or"arbitrary"
local ht=(letter=="p"or letter=="r")and 1 or nil
OF.net.sort_and_limit(fq,spec,hP,ht,math.random(1,2147483646))
local players={}
for _,e in ipairs(fq)do table.insert(players,e.li)end
local oM=letter=="s"or letter=="p"or letter=="r"or spec.limit==1
return{players=players,single=oM}
end
function panel.tp_parse(rB)
local t=panel.tp_tokens(rB)
if#t==0 then return nil,"Unknown or incomplete command"end
local plan={}
local at=1
if panel.tp_coord(t[1])~=nil then
if#t~=3 then return nil,tp.BAD end
plan.targets={players={0},single=true}
elseif#t==1 then
plan.targets={players={0},single=true}
else
local who,why=panel.tp_entity(t[1])
if who==nil then return nil,why end
plan.targets=who
at=2
end
if panel.tp_coord(t[at])==nil then
if#t~=at then return nil,tp.BAD end
local lu,why=panel.tp_entity(t[at])
if lu==nil then return nil,why end
if not lu.single then return nil,tp.ONE end
plan.dest=lu
return plan
end
local point,why=panel.tp_location(t[at],t[at+1],t[at+2])
if point==nil then return nil,why end
plan.point=point
at=at+3
if t[at]==nil then return plan end
if string.lower(t[at])=="facing"then
if t[at+1]~=nil and string.lower(t[at+1])=="entity"then
local anchor=t[at+3]
if(anchor~=nil and anchor~="eyes"and anchor~="feet")or t[at+4]~=nil then
return nil,tp.BAD
end
local face,mY=panel.tp_entity(t[at+2])
if face==nil then return nil,mY end
if not face.single then return nil,tp.ONE end
plan.facingEntity=face
return plan
end
if t[at+4]~=nil then return nil,tp.BAD end
local oN,mZ=panel.tp_location(t[at+1],t[at+2],t[at+3])
if oN==nil then return nil,mZ end
plan.facing=oN
return plan
end
if t[at+2]~=nil then return nil,tp.BAD end
local qI,vy=panel.tp_coord(t[at])
local rC=t[at+1]~=nil and panel.tp_coord(t[at+1])or"rel"
if qI==nil or rC==nil then return nil,tp.BAD end
if qI=="local"or rC=="local"then return nil,"Local coordinates are not allowed here"end
local turn=math.floor(-vy*65536/360+0.5)
if qI=="rel"then plan.yawRel=turn else plan.yaw=turn end
return plan
end
function tp.norm(a)
a=math.floor(a)%0x10000
if a>=0x8000 then a=a-0x10000 end
return a
end
function tp.yaw_towards(from,to)
local dx,dz=to.x-from.x,to.z-from.z
if dx==0 and dz==0 then return nil end
return tp.norm(math.atan(dx,dz)*65536/(math.pi*2))
end
function tp.coords_text(p)
return string.format("%.1f, %.1f, %.1f",p.x,p.y,p.z)
end
function tp.player_name(r5)
local rD=gNetworkPlayers[r5]
if rD==nil then return"?"end
return OF.util.chat_name(rD.name or"?")
end
function tp.entity_spot(mf)
if mf.players~=nil then
local ke=mf.players[1]
if ke==nil then return nil end
if ke~=0 and tp.dist_to_me(ke)==nil then return nil,tp.player_name(ke),ke end
local m=gMarioStates[ke]
return{x=m.pos.x,y=m.pos.y,z=m.pos.z},tp.player_name(ke),ke
end
local me,m=gNetworkPlayers[0],gMarioStates[0]
local hu=OF.net.select_things({lvl=me.currLevelNum,area=me.currAreaIndex,
ox=m.pos.x,oy=m.pos.y,oz=m.pos.z,sel=mf.things.sel,
args=mf.things.args,seed=1})
if hu[1]==nil then return nil end
local o=hu[1].o
return{x=o.oPosX,y=o.oPosY,z=o.oPosZ},hu[1].kind or"entity"
end
function tp.said(text,a,b)
OF.util.chat(OF.lang.fill(text,a,b))
end
function tp.refused(text)
OF.util.chat(OF.lang.t(text),"warn")
end
function panel.teleport_command(rE)
if bx()then return true end
local plan,why=panel.tp_parse(rE)
if plan==nil then
tp.refused(why)
return true
end
local targets=plan.targets
local kf=targets.things~=nil
for _,r6 in ipairs(targets.players or{})do
if r6~=0 then kf=true end
end
if kf then
if not OF.util.allowed("teleport_other")then return true end
local tier=panel.TP_OTHERS_TIER or(OF.TIER and OF.TIER.MOD)
if tier~=nil and OF.perms.tier(0)<tier then
tp.refused("Moving other players or @e with /tp is for Mod and up.")
return true
end
else
if not OF.util.allowed("teleport_self")then return true end
end
if targets.players~=nil and#targets.players==0 then
tp.refused("No player was found")
return true
end
local me,m=gNetworkPlayers[0],gMarioStates[0]
local hv,eH=nil,nil
local point=plan.point
if plan.dest~=nil then
local oO,name,r7=tp.entity_spot(plan.dest)
if name==nil then
tp.refused(plan.dest.players~=nil and"No player was found"or"No entity was found")
return true
end
hv,eH=name,r7
point=oO
if oO==nil and targets.things~=nil then
tp.refused("Enemies and items stay in their own level - that player is elsewhere.")
return true
end
end
if point~=nil then
point.level,point.area,point.act=
me.currLevelNum,me.currAreaIndex,me.currActNum
end
local b5=nil
if point~=nil and plan.facing~=nil then b5=tp.yaw_towards(point,plan.facing)end
if point~=nil and plan.facingEntity~=nil then
local oP=tp.entity_spot(plan.facingEntity)
if oP==nil then
tp.refused("No entity was found")
return true
end
b5=tp.yaw_towards(point,oP)
end
local c7=hv or(point~=nil and tp.coords_text(point))or"?"
if targets.things~=nil then
local pS={lvl=me.currLevelNum,area=me.currAreaIndex,act=me.currActNum,
x=point.x,y=point.y,z=point.z,ox=m.pos.x,oy=m.pos.y,oz=m.pos.z,
sel=targets.things.sel,args=targets.things.args,
seed=math.random(1,2147483646),
yaw=b5 or plan.yaw,yr=plan.yawRel}
local count=#OF.net.select_things(pS)
if count==0 then
tp.refused("No entity was found")
return true
end
local ok,oQ=OF.net.move_things(pS)
if not ok then
OF.util.report(false,oQ)
return true
end
tp.said("Teleported @ entities to @",tostring(count),c7)
return true
end
local moved,refusal,only=0,nil,nil
for _,lv in ipairs(targets.players)do
local ok,hw=true,nil
local jj=b5 or plan.yaw
if jj==nil and plan.yawRel~=nil then
jj=tp.norm((gMarioStates[lv].faceAngle.y or 0)+plan.yawRel)
end
if eH~=nil and point==nil then
local tg=network_global_index_from_local(eH)
if lv==0 then
OF.net.teleport_to(tg)
elseif lv~=eH then
ok,hw=OF.net.summon_player(network_global_index_from_local(lv),tg)
end
else
local oR={level=point.level,area=point.area,act=point.act,
x=point.x,y=point.y,z=point.z,angle=jj}
if lv==0 then
OF.net.teleport_to_position(oR)
else
ok,hw=OF.net.send_to_position(network_global_index_from_local(lv),oR)
if ok==nil then ok=true end
end
end
if ok then
moved=moved+1
only=lv
elseif refusal==nil then
refusal=hw
end
end
if moved==0 then
OF.util.report(false,refusal)
elseif moved==1 then
tp.said("Teleported @ to @",tp.player_name(only),c7)
else
tp.said("Teleported @ entities to @",tostring(moved),c7)
end
return true
end
hook_chat_command("tp","- teleport: who, then a player or x y z and a facing (@s @a @p @r @e @n)",
function(rF)return panel.teleport_command(rF)end)
end
