OF=OF or{}
OF.pickgrid=OF.pickgrid or{}
local G=OF.pickgrid
G.PAGES={forgepick=function(panel)if OF.util.asks(OF.forge,"build_pick_page")then return OF.forge.build_pick_page(panel)end
return{}end,forgelook=function(panel)if OF.util.asks(OF.forgelook,"build_page")then return OF.forgelook.build_page(panel)end
return{}end,}G.KIND={forgepick=function()if OF.forge~=nil and OF.forge.pick_blocks==true then return"blocks"end
return"things:"..tostring(OF.forgecat~=nil and OF.forgecat.view or"")end,}G.MODELS_MAX=30
G.GLIDE=0.34
G.SCROLL_GLIDE=0.28
G.S=nil
G.rects={}
local aw={}
function G.add_rect(x,y,w,h)
local list=G.rects
local n=#list+1
local r=aw[n]if r==nil then
r={}aw[n]=r
end
r.x,r.y,r.w,r.h=x,y,w,h
r.cell,r.look,r.step,r.tab,r.jump,r.track,r.tint=nil,nil,nil,nil,nil,nil,nil
list[n]=r
return r
end
local function now()if get_global_timer==nil then return 0 end
return get_global_timer()or 0
end
local function N(word)if OF.hud~=nil and type(OF.hud.sound)=="function"then OF.hud.sound(word)end
end
local function ah(v,lo,hi)if v<lo then return lo end
if v>hi then return hi end
return v
end
G.VIEWS={forgepick={chips=function()if not OF.util.asks(OF.forgecat,"chips")then return nil end
return OF.forgecat.chips()end,go=function(key)return OF.forgecat.show_view(key)end,step=function(step)return OF.forgecat.step_view(step)end,fav=function(key)return OF.forgecat.is_fav(key)end,can_fav=function(key)return OF.forgecat.of(key)~=nil end,toggle=function(key)return OF.forgecat.toggle_fav(key)end,},}G.FAV_HOLD=12
function G.views(panel)panel=panel or OF.panel
local V=panel~=nil and G.VIEWS[panel.page]or nil
if V==nil then return nil end
local ok,chips=pcall(V.chips)if not ok or type(chips)~="table"or#chips==0 then return nil end
return V,chips
end
function G.has_views()return G.takes(OF.panel)and G.views(OF.panel)~=nil
end
function G.view_go(key,aX)
local V=G.views(OF.panel)if V==nil or not V.go(key)then return false end
G.landing=aX or"first"if type(OF.panel.rebuild)=="function"then OF.panel.rebuild()end
N("tab")return true
end
function G.view_step(step,aY)
local V=G.views(OF.panel)if V==nil then return false end
V.step(step)G.landing=aY or"first"if type(OF.panel.rebuild)=="function"then OF.panel.rebuild()end
N("tab")return true
end
function G.toggle_fav(i)
local V=G.views(OF.panel)
local S=G.S
local c=S~=nil and S.cells~=nil and S.cells[i]or nil
if V==nil or c==nil or c.model==nil or not V.can_fav(c.model)then
N("denied")return nil
end
local on=V.toggle(c.model)if on==nil then
N("denied")if OF.util.asks(OF.notify,"show")then OF.notify.show("Favourites are full - take one off first","warn",3)end
return nil
end
for _,other in ipairs(S.cells)do
if other.model==c.model then other.fav=on end
end
N(on and"toggle"or"back")if OF.util.asks(OF.notify,"show")then
OF.notify.show(on and"@ is a favourite"or"@ is no longer a favourite",on and"good"or"info",2,c.name or"")end
local chips=select(2,G.views(OF.panel))for _,a0 in ipairs(chips or{})do
if a0.on and a0.key=="fav"and type(OF.panel.rebuild)=="function"then OF.panel.rebuild()end
end
return on
end
local function clean(text)text=tostring(text or"")text=string.gsub(text,"^%s+","")text=string.gsub(text,"^[%+%-]%s+","")return text
end
function G.cells_of(rows)
local sections,cells={},{}
local function aD(name,count)sections[#sections+1]={name=name,count=count,first=#cells+1,last=#cells}end
local function add(a1)if#sections==0 then aD("",nil)end
a1.section=#sections
cells[#cells+1]=a1
sections[#sections].last=#cells
end
for _,r in ipairs(rows or{})do
if type(r)~="table"then
elseif r.heading then
aD(clean(r.text),r.right)elseif r.exit or r.pickHide then
elseif r.grid~=nil then
for _,c in ipairs(r.grid.cells or{})do
add({name=c.name or"",help=c.help,model=c.model,here=c.here==true,use=type(c.use)=="table"and c.use or nil,slot=c.slot,action=c.action,locked=r.action==nil,needs=r.needs})end
elseif r.pickCell~=nil then
local p=r.pickCell
add({name=p.name or clean(r.text),help=r.help,model=p.key,look=p.look==true and p.key or nil,here=p.here==true,use=type(p.use)=="table"and p.use or nil,action=r.action,locked=r.action==nil,needs=r.needs})elseif r.action~=nil or r.needs~=nil then
add({name=clean(r.text),help=r.help,right=r.right,action=r.action,locked=r.action==nil,needs=r.needs})end
end
local kept={}for _,s in ipairs(sections)do
if s.last>=s.first then kept[#kept+1]=s end
end
for i,s in ipairs(kept)do
for c=s.first,s.last do
cells[c].section=i
cells[c].sectionName=s.name
end
end
return kept,cells
end
local function am(panel)return panel~=nil and panel.open==true and G.PAGES[panel.page]~=nil
end
function G.takes(panel)panel=panel or OF.panel
if not am(panel)then return false end
if G.VIEWS[panel.page]~=nil then return true end
local S=G.state(panel)return S~=nil and S.cells~=nil and#S.cells>0
end
local function T(panel,cells)
local at=panel.cursor or 1
while panel.rows~=nil and type(panel.rows[at])=="table"and panel.rows[at].pickHide and at>1 do
at=at-1
end
local r=panel.rows~=nil and panel.rows[at]or nil
if type(r)~="table"or r.heading or r.exit then return nil end
local name=r.pickCell~=nil and r.pickCell.name or clean(r.text)if r.grid~=nil and r.grid.cells~=nil then
local col=math.max(1,math.min(#r.grid.cells,math.floor(panel.gridCol or 1)))name=r.grid.cells[col]~=nil and r.grid.cells[col].name or nil
end
local aJ=OF.lang.t("Inventory")for i,c in ipairs(cells)do
if c.name==name and c.model~=nil and(c.sectionName or"")~=aJ then return i end
end
return nil
end
local function ae(panel,cells)
local first=T(panel,cells)if first~=nil then return first end
local at=panel.cursor or 1
while panel.rows~=nil and type(panel.rows[at])=="table"and panel.rows[at].pickHide and at>1 do
at=at-1
end
local r=panel.rows~=nil and panel.rows[at]or nil
if type(r)~="table"or r.heading or r.exit then return nil end
local name=r.pickCell~=nil and r.pickCell.name or clean(r.text)if r.grid~=nil and r.grid.cells~=nil then
local col=math.max(1,math.min(#r.grid.cells,math.floor(panel.gridCol or 1)))name=r.grid.cells[col]~=nil and r.grid.cells[col].name or nil
end
for i,c in ipairs(cells)do
if c.name==name then return i end
end
return nil
end
G.places={}
local function ao(page,kind)return tostring(page).."\31"..tostring(kind)end
function G.file_place(S)if S==nil or S.cells==nil or S.kind==nil then return false end
local c=S.cells[S.sel or 0]
local ba=c~=nil and S.sections~=nil and S.sections[c.section]or nil
G.places[ao(S.page,S.kind)]={name=c~=nil and c.name or nil,section=ba~=nil and ba.name or nil,scroll=S.scroll or 0}return true
end
function G.find_place(S)
local place=G.places[ao(S.page,S.kind)]if place==nil or place.name==nil or S.cells==nil then return nil end
for i,c in ipairs(S.cells)do
local bb=S.sections~=nil and S.sections[c.section]or nil
if c.name==place.name and(bb~=nil and bb.name or nil)==place.section then
return i,place.scroll
end
end
return nil
end
function G.state(panel)panel=panel or OF.panel
if not am(panel)then return nil end
local S=G.S
local kind=G.KIND[panel.page]~=nil and G.KIND[panel.page]()or nil
local U=S==nil or S.page~=panel.page or S.kind~=kind
if U then
G.file_place(S)S={page=panel.page,kind=kind,sel=nil,scroll=0,shown=0,follow=true,at=now(),fromGame=G.fromGame==true}G.fromGame=false
G.S=S
end
if U or S.src~=panel.rows or S.cells==nil then
local was=S.cells~=nil and S.sel~=nil and S.cells[S.sel]or nil
local ok,rows
if panel.rowsRawFor~=nil and panel.rowsRawFor==panel.rows and panel.rowsPage==panel.page
and type(panel.rowsRaw)=="table"then
ok,rows=true,panel.rowsRaw
else
ok,rows=pcall(G.PAGES[panel.page],panel)end
S.sections,S.cells=G.cells_of(ok and rows or{})S.src=panel.rows
local V=G.views(panel)if V~=nil then
for _,c in ipairs(S.cells)do
if c.model~=nil and V.can_fav(c.model)then c.fav=V.fav(c.model)==true end
end
end
local ag=nil
if was~=nil then
for i,c in ipairs(S.cells)do
if c.name==was.name and c.section==was.section then ag=i break end
end
end
if ag==nil and U then ag=T(panel,S.cells)end
if ag==nil and U then
local aK=OF.lang.t("Inventory")
local first=nil
for i,c in ipairs(S.cells)do
local bd=S.sections[c.section]if c.model~=nil and bd~=nil and bd.name~=aK then
if first==nil then first=i end
if c.here then ag=i break end
end
end
ag=ag or first
end
local kept=false
if U and G.landing=="kept"then
local at,aL=G.find_place(S)if at~=nil then
ag,kept=at,true
S.scroll,S.shown=aL,aL
end
end
if U and not kept and G.landing~=nil and#S.sections>0 then
local aM=OF.lang.t("Inventory")
local to=nil
if G.landing=="last"then
to=S.sections[#S.sections]else
for _,bf in ipairs(S.sections)do
if bf.name~=aM then to=bf break end
end
to=to or S.sections[1]end
ag=to.first
end
if U then G.landing=nil end
S.sel=ah(ag or S.sel or 1,1,math.max(1,#S.cells))S.follow=true
if S.L~=nil then G.place(S,S.L)end
end
if OF.find~=nil and OF.find.landed==panel.page then
OF.find.landed=nil
local at=ae(panel,S.cells)if at~=nil then S.sel,S.follow=at,true end
end
return S
end
function G.cursor_in_view(panel)panel=panel or OF.panel
local S=G.S
if S==nil or not G.takes(panel)or S.cells==nil then return false end
local at=ae(panel,S.cells)
local c=at~=nil and S.cells[at]or nil
if c==nil or at~=S.sel or c.top==nil then return false end
local L=G.layout(djui_hud_get_screen_width(),djui_hud_get_screen_height())return c.top>=S.scroll-0.5 and c.top+L.cellH<=S.scroll+L.bodyH+0.5
end
function G.close_from_game()
local panel=OF.panel
if G.S~=nil and G.S.fromGame and G.takes(panel)then
panel.close()G.S=nil
return true
end
return false
end
function G.pick(i)
local panel,S=OF.panel,G.S
local aG=S~=nil and S.cells~=nil and S.cells[i]or nil
if aG==nil then return false end
S.sel=i
if aG.locked or aG.action==nil then
N("denied")if OF.util.asks(OF.notify,"show")then
OF.notify.show("Your rank cannot do that.","bad")end
return false
end
N("choose")S.cells=nil
panel.run(aG.action)return true
end
function G.can_tint(i)
local panel,S=OF.panel,G.S
local aH=S~=nil and S.cells~=nil and S.cells[i]or nil
if aH==nil or aH.model==nil or panel==nil or panel.page~="forgepick"or aH.slot~=nil then
return false
end
return OF.util.asks(OF.forgetint,"can_tint")and OF.forgetint.can_tint(aH.model)end
function G.tint(i)
local S=G.S
local a2=S~=nil and S.cells~=nil and S.cells[i]or nil
if not G.can_tint(i)then
N("denied")return false
end
S.sel=i
local ok,why=OF.forgetint.open_wheel(a2.model,a2.name)if not ok and why~=nil then OF.util.report(false,why)end
return ok
end
function G.look(i,step)
local S=G.S
local X=S~=nil and S.cells~=nil and S.cells[i]or nil
if X~=nil and X.use~=nil and type(X.use.action)=="function"then
if X.locked then N("denied")return false end
N("choose")S.cells=nil
OF.panel.run(X.use.action)return true
end
if X==nil or X.look==nil or not OF.util.asks(OF.spawner,"next_variant")then return false end
if X.locked then N("denied")return false end
local aE=OF.spawner.next_variant(X.look,step or 1)if aE then
N("move")if OF.panel~=nil and type(OF.panel.mark_dirty)=="function"then OF.panel.mark_dirty()end
end
return aE
end
function G.layout(bp,bq)return OF.edgegrid.pick_layout(bp,bq)end
function G.place(S,L)
local bl=S.placedFor
if bl~=nil and bl.cells==S.cells and bl.sections==S.sections and bl.cols==L.cols
and bl.cellH==L.cellH and bl.gap==L.gap and bl.sectionH==L.sectionH and S.lines~=nil then
return
end
S.placedFor={cells=S.cells,sections=S.sections,cols=L.cols,cellH=L.cellH,gap=L.gap,sectionH=L.sectionH}
local y,line=0,0
S.lines={}for si,s in ipairs(S.sections)do
s.top=y
if s.name~=""then y=y+L.sectionH end
local col=0
for i=s.first,s.last do
local c=S.cells[i]if col==0 then
line=line+1
S.lines[line]={first=i,last=i,top=y,section=si}end
c.cx,c.line,c.top=col,line,y
S.lines[line].last=i
col=col+1
if col>=L.cols or i==s.last then
col=0
y=y+L.cellH+L.gap
end
end
y=y+6
end
S.height=y
end
function G.move(dx,dy)
local S=G.S
if S==nil or S.cells==nil or#S.cells==0 then return false end
local to=S.sel
if dx~=0 then
to=ah(S.sel+dx,1,#S.cells)elseif dy~=0 and S.lines~=nil then
local c=S.cells[S.sel]
local line=S.lines[(c.line or 1)+dy]if line==nil then return false end
to=math.min(line.first+(c.cx or 0),line.last)end
if to~=S.sel then
S.sel=to
S.follow=true
N("move")return true
end
return false
end
function G.ends(dir)
local S=G.S
if S==nil or S.cells==nil or#S.cells==0 then return false end
local to=dir<0 and 1 or#S.cells
if dir<0 then S.scroll=0 end
S.follow=true
if to==S.sel and dir<0 then return false end
S.sel=to
N("move")return true
end
function G.jump(step)
local S=G.S
if S==nil or S.cells==nil or#S.sections==0 then return false end
local c=S.cells[S.sel]
local at=c~=nil and c.section or 1
if G.views(OF.panel)~=nil then
if step>0 and at>=#S.sections then return G.view_step(1,"first")end
if step<0 and at<=1 then return G.view_step(-1,"last")end
end
local to=((at-1+step)%#S.sections)+1
S.sel=S.sections[to].first
S.follow=true
N("tab")return true
end
function G.jump_open(on)
local S=G.S
if S==nil or S.sections==nil or#S.sections<2 then return false end
if on==nil then on=S.jumpAt==nil end
if on then
local c=S.cells~=nil and S.cells[S.sel]or nil
S.jumpAt=c~=nil and c.section or 1
S.jumpShown=S.jumpAt
N("open")else
S.jumpAt=nil
N("back")end
return true
end
function G.jump_to(i)
local S=G.S
if S==nil or S.sections==nil or S.sections[i]==nil then return false end
S.sel=S.sections[i].first
S.follow=true
S.jumpAt=nil
N("choose")return true
end
function G.jump_input(m,ad,ax)
local S=G.S
if S==nil or S.jumpAt==nil then return false end
local n=#S.sections
local move=0
if ax(D_JPAD)then move=1 elseif ax(U_JPAD)then move=-1 end
if move==0 and OF.util.asks(OF.input,"stick_step")then move=OF.input.stick_step(m)or 0 end
if move~=0 then
S.jumpAt=((S.jumpAt-1+move)%n)+1
N("move")end
if ad(A_BUTTON)then
G.jump_to(S.jumpAt)elseif ad(B_BUTTON)or(X_BUTTON~=nil and ad(X_BUTTON))then
G.jump_open(false)elseif ad(START_BUTTON)then
S.jumpAt=nil
OF.panel.close()end
return true
end
function G.jump_layout(L,S)
local u=L.u or 1
local a3=44*u
return{x=L.x+L.pad,y=L.bodyY,w=math.min(440*u,L.w-2*L.pad),h=math.min(L.bodyH-8*u,#S.sections*a3+24*u),rowH=a3,u=u,inset=12*u}end
function G.jump_render(L,S,ai,aj,P,moved,aI)if S.jumpAt==nil then return P end
local aa=G.jump_layout(L,S)
local visible=math.max(1,math.floor((aa.h-2*aa.inset)/aa.rowH+1e-6))S.jumpTop=S.jumpTop or 1
if S.jumpAt<S.jumpTop then S.jumpTop=S.jumpAt end
if S.jumpAt>S.jumpTop+visible-1 then S.jumpTop=S.jumpAt-visible+1 end
if aI~=nil and aI~=0 then
S.jumpTop=ah(S.jumpTop-aI,1,math.max(1,#S.sections-visible+1))end
local C=OF.edge
local u=aa.u
C.begin(1,u)
local m=8*u
C.rect(aa.x-m,aa.y-m,aa.w+2*m,aa.h+2*m,C.INK,1)C.rect(aa.x-m,aa.y-m,aa.w+2*m,4*u,C.ACC,1)S.jumpShown=(S.jumpShown or S.jumpAt)+(S.jumpAt-(S.jumpShown or S.jumpAt))*G.GLIDE
for row=0,visible-1 do
local i=S.jumpTop+row
local s=S.sections[i]if s==nil then break end
local ry=aa.y+aa.inset+row*aa.rowH
local aR=ai>=aa.x and ai<=aa.x+aa.w and aj>=ry and aj<ry+aa.rowH
if aR and moved and S.jumpAt~=i then
S.jumpAt=i
N("move")end
local here=S.cells[S.sel]~=nil and S.cells[S.sel].section==i
local name=s.name~=""and s.name or OF.lang.t("Everything")
local count=s.count~=nil and tostring(s.count)or tostring(s.last-s.first+1)
local rx,rw,rh=aa.x+16*u,aa.w-32*u,aa.rowH-8*u
if i==S.jumpAt then C.lit(rx,ry,rw,rh,10*u,1)end
local bg=ry+rh/2
local cw=C.text_cap_right(count,rx+rw-20*u,bg,0.30*u,C.MUTE,1)
local label=string.upper(OF.util.name_safe(name))C.text_cap(C.fit(label,0.36*u,rw-64*u-cw),rx+20*u,bg,0.36*u,(here or i==S.jumpAt)and C.ACC or C.PAPER,1)if aR and P then
G.jump_to(i)P=false
end
end
S.jumpVisible=visible
if#S.sections>visible then
local aN,ay=aa.y+aa.inset,aa.h-2*aa.inset
local aS=math.max(16*u,ay*visible/#S.sections)
local most=#S.sections-visible
local a7=aN+(ay-aS)*((S.jumpTop-1)/most)C.rect(aa.x+aa.w-6*u,aN,3*u,ay,C.PAPER,0.12)C.rect(aa.x+aa.w-7*u,a7,5*u,aS,C.ACC,1)end
C.finish()if P then
if not(ai>=aa.x and ai<=aa.x+aa.w and aj>=aa.y and aj<=aa.y+aa.h)then
G.jump_open(false)end
P=false
end
return P
end
G.waitX=false
function G.x_waiting(input)if not G.waitX then return false end
if X_BUTTON~=nil and input~=nil and type(input.held)=="function"and input.held(X_BUTTON)then return true end
G.waitX=false
return false
end
function G.input(m,input,J,R)
local panel=OF.panel
if not G.takes(panel)then return false end
local S=G.state(panel)if S==nil then return false end
if S.cells==nil or#S.cells==0 then
if J(B_BUTTON)then
if not G.close_from_game()then N("back")panel.back()end
elseif J(START_BUTTON)then panel.close()end
return true
end
if G.jump_input(m,J,R)then return true end
local yh=S.yHold
if yh~=nil then
local a4=Y_BUTTON~=nil and input~=nil and type(input.held)=="function"and input.held(Y_BUTTON)if a4 and not yh.fired and now()-yh.at>=G.FAV_HOLD then
yh.fired=true
G.toggle_fav(yh.cell)elseif not a4 then
S.yHold=nil
if not yh.fired and not G.look(yh.cell,1)then N("denied")end
end
end
local ap=Z_TRIG~=nil and input~=nil and type(input.held)=="function"and input.held(Z_TRIG)if Z_TRIG~=nil and J(Z_TRIG)then S.zHeld,S.zChord=true,false end
local aF=OF.util.asks(panel,"ends_on_dpad")and panel.ends_on_dpad()
local aT=false
if(ap or aF)and(J(U_JPAD)or J(D_JPAD))then
aT=true
if ap then S.zChord=true end
G.ends(J(U_JPAD)and-1 or 1)end
if S.zHeld and not ap then
S.zHeld=false
if not S.zChord and G.views(panel)~=nil then
G.view_step(1,"kept")return true
end
end
if X_BUTTON~=nil and J(X_BUTTON)and not G.x_waiting(input)then
if G.empty_slot(S.sel)then return true end
G.jump_open(true)return true
end
if R(R_JPAD)then G.move(1,0)elseif R(L_JPAD)then G.move(-1,0)elseif aT or ap or aF then
elseif R(D_JPAD)then G.move(0,1)elseif R(U_JPAD)then G.move(0,-1)end
if OF.util.asks(input,"stick_step")then
local az=input.stick_step(m)if az~=0 then G.move(0,az)end
end
if type(panel.stick_slide)=="function"then
local aP=panel.stick_slide(m)if aP~=nil and aP~=0 then G.move(aP,0)end
end
local bn=m~=nil and m.controller~=nil and tonumber(m.controller.extStickY)or 0
if math.abs(bn)>24 then
S.scroll=S.scroll-bn*0.12
S.follow=false
end
if J(L_TRIG)then G.jump(-1)elseif J(R_TRIG)then G.jump(1)end
if J(R_CBUTTONS or 0x0001)and G.can_tint(S.sel)then
G.tint(S.sel)elseif J(A_BUTTON)then
G.pick(S.sel)elseif Y_BUTTON~=nil and J(Y_BUTTON)then
local c=S.cells[S.sel]
local V=G.views(panel)if V~=nil and c~=nil and c.model~=nil and V.can_fav(c.model)then
S.yHold={cell=S.sel,at=now(),fired=false}elseif not G.look(S.sel,1)then
N("denied")end
elseif J(B_BUTTON)then
if not G.close_from_game()then
N("back")panel.back()end
elseif J(START_BUTTON)then
panel.close()end
return true
end
local function aQ(x,y,w,h,r,g,b,a)if w<=0 or h<=0 then return end
OF.util.rect(x,y,w,h,r,g,b,a)end
local function aZ(p,q)return p.x0<q.x0 end
function G.holed_rect(x,y,w,h,a8,r,g,b,a)
local aA={}for _,al in ipairs(a8)do
local bh,bi=math.max(x,al.x),math.max(y,al.y)
local bj,bk=math.min(x+w,al.x+al.w),math.min(y+h,al.y+al.h)if bj>bh and bk>bi then aA[#aA+1]={x0=bh,y0=bi,x1=bj,y1=bk}end
end
if#aA==0 then aQ(x,y,w,h,r,g,b,a)return 1 end
local ys={y,y+h}for _,c in ipairs(aA)do ys[#ys+1]=c.y0 ys[#ys+1]=c.y1 end
table.sort(ys)
local drawn=0
for i=1,#ys-1 do
local y0,y1=ys[i],ys[i+1]if y1>y0 then
local aq={}for _,c in ipairs(aA)do
if c.y0<=y0 and c.y1>=y1 then aq[#aq+1]=c end
end
table.sort(aq,aZ)
local at=x
for _,s in ipairs(aq)do
if s.x0>at then aQ(at,y0,s.x0-at,y1-y0,r,g,b,a)drawn=drawn+1 end
at=math.max(at,s.x1)end
if at<x+w then aQ(at,y0,x+w-at,y1-y0,r,g,b,a)drawn=drawn+1 end
end
end
return drawn
end
local function inside(r,x,y)return r~=nil and x>=r.x and x<=r.x+r.w and y>=r.y and y<=r.y+r.h
end
function G.row_edge(S,need)
local best=nil
for _,line in ipairs(S.lines or{})do
local edge=line.top
local aU=S.sections~=nil and S.sections[line.section]or nil
if aU~=nil and aU.first==line.first and aU.name~=""then edge=aU.top end
if edge>=need-0.5 and(best==nil or edge<best)then best=edge end
end
return best or need
end
function G.advance(S,L)S.advancedAt=now()
local most=math.max(0,(S.height or 0)-L.bodyH+8)
local aO=S.cells~=nil and S.cells[S.sel]or nil
if S.follow and aO~=nil and aO.top~=nil then
local top=aO.top
local bottom=aO.top+L.cellH
local aV=S.sections[aO.section]if aV~=nil and aV.first==S.sel and aV.name~=""then top=aV.top end
if top<S.scroll then S.scroll=top end
if bottom>S.scroll+L.bodyH-8 then S.scroll=G.row_edge(S,bottom-L.bodyH+8)end
end
S.scroll=ah(S.scroll,0,most)if S.follow and S.scroll>0 then S.scroll=G.row_edge(S,S.scroll)end
S.shown=S.shown+(S.scroll-S.shown)*G.SCROLL_GLIDE
if math.abs(S.scroll-S.shown)<0.5 then S.shown=S.scroll end
end
function G.icon_at(i)
local S=G.S
if S==nil or S.L==nil or S.cells==nil or not G.takes(OF.panel)then return nil end
local c=S.cells[i]if c==nil or c.cx==nil or c.top==nil then return nil end
local L=S.L
local ix=L.x+L.pad+c.cx*(L.cellW+(L.gapX or L.gap))+(L.iconDX or 5)
local iy=L.bodyY+4-S.shown+c.top+(L.iconDY or 5)if iy<L.bodyY-2 or iy+L.icon>L.bodyY+L.bodyH+2 then return nil end
return ix,iy,L.icon
end
function G.tick()
local panel=OF.panel
if G.takes(panel)then
local S=G.S
if S~=nil and S.L~=nil and S.cells~=nil and S.advancedAt~=now()then
G.place(S,S.L)G.advance(S,S.L)end
G.modelsUp=true
return true
end
if G.modelsUp then
G.modelsUp=false
if OF.util.asks(OF.forge,"preview_release")then OF.forge.preview_release("pg:")end
end
return false
end
function G.render(a5,a6,a_,aB,moved,av)
local panel=OF.panel
local S=G.state(panel)
local aW=G.rects
for i=#aW,1,-1 do aW[i]=nil end
if S==nil then return false end
local sw,sh=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local L=G.layout(sw,sh)G.place(S,L)S.sw,S.sh,S.L=sw,sh,L
G.modelsUp=true
local most=math.max(0,(S.height or 0)-L.bodyH+8)if av~=nil and av~=0 then
S.scroll=ah(S.scroll-av*(L.cellH+L.gap),0,most)S.follow=false
end
if S.advancedAt~=now()then G.advance(S,L)end
local bo=S.cells[S.sel]
local top=L.bodyY+4-S.shown
OF.edgegrid.pick_grid(panel,S,L,bo,top,most)return G.pointer(panel,S,L,a5,a6,a_,aB,moved,av)end
function G.empty_slot(i)
local S=G.state(OF.panel)
local c=S~=nil and S.cells~=nil and S.cells[i]or nil
if c==nil or c.slot==nil or not OF.util.asks(OF.forge,"empty_slot")then return false end
local ok,why=OF.forge.empty_slot(c.slot)if ok then
N("back")if OF.panel~=nil and type(OF.panel.rebuild)=="function"then OF.panel.rebuild()end
else
N("denied")if why~=nil then OF.util.report(false,why)end
end
return true
end
function G.pointer(panel,S,L,aC,ak,O,ab,moved,a9)if S.jumpAt~=nil then
G.jump_render(L,S,aC,ak,O,moved,a9)if ab then G.jump_open(false)end
return true
end
for _,r in ipairs(G.rects)do
if inside(r,aC,ak)then
if r.cell~=nil and moved and S.sel~=r.cell then
S.sel=r.cell
S.follow=false
N("move")end
if O then
if r.tint~=nil then G.tint(r.tint)O=false
elseif r.look~=nil then G.look(r.look,r.step)O=false
elseif r.fav~=nil then G.toggle_fav(r.fav)O=false
elseif r.view~=nil then G.view_go(r.view,"kept")O=false
elseif r.tab~=nil then G.jump(r.tab)O=false
elseif r.jump then G.jump_open(true)O=false
elseif r.track~=nil then G.ends(ak<r.track and-1 or 1)O=false
elseif r.cell~=nil then G.pick(r.cell)O=false end
end
end
end
if ab then
local over=nil
for _,r in ipairs(G.rects)do
if r.cell~=nil and r.look==nil and inside(r,aC,ak)then over=r.cell end
end
if over~=nil and G.empty_slot(over)then return true end
if not G.close_from_game()then
N("back")panel.back()end
end
return true
end
