OF=OF or{}
OF.soundeditui=OF.soundeditui or{}
local G=OF.soundeditui
local floor,min,aa=math.floor,math.min,math.max
local function opt(name,fallback,...)return OF.util.optional(name,fallback,...)end
local function now()return opt("get_global_timer",0)or 0 end
local function C()return OF.edge end
local function N()return OF.soundedit end
local function SL()return OF.soundlist end
local function ai(s)return OF.lang.t(s)end
local function has(v,f)return OF.util.has_flag(v or 0,f)end
local function O(word)if OF.hud~=nil and type(OF.hud.sound)=="function"then OF.hud.sound(word)end end
local function bO()return OF.hud~=nil and type(OF.hud.glyph_set)=="function"and OF.hud.glyph_set()=="kbm"end
local aH,a7,bp=L_MOUSE_BUTTON or 1,R_MOUSE_BUTTON or 4,M_MOUSE_BUTTON or 2
function G.size(kind)
local cf=OF.edgemenu~=nil and OF.edgemenu.G or{}if kind=="row"or kind=="value"then return cf.face or 0.85 end
if kind=="lit"then return cf.litFace or 1.05 end
if kind=="cell"then return 0.85 end
if kind=="chip"then return 0.75 end
if kind=="count"then return 0.65 end
return 0.75
end
local function RR(s,x,cy,kind,u,c,a,room,key)return C().rtext(s,x,cy,G.size(kind)*u,c,a,room,key)end
local function ao(s,bG,b8,kind,u,c,a,room)return C().rtext_right(s,bG,b8,G.size(kind)*u,c,a,room)end
G.L={gx=96,gy=312,tabY=254,lw=1040,rowH=46,rows=13,px=1218,pw=606,prowH=46}G.PICK_REST=10
G.TABS={{id="changed",name="Changed",kind="list"},{id=1,name="Mario",kind="list"},{id=2,name="Voices",kind="list"},{id=3,name="Enemies",kind="list"},{id=4,name="Objects",kind="list"},{id=5,name="World",kind="list"},{id=6,name="Menu",kind="list"},{id="lines",name="Voice lines",kind="list"},{id="search",name="Search",kind="list"},{id="lobby",name="Whole lobby",kind="rows"},{id="presets",name="Presets",kind="rows"},}G.TAB_OF={}for i,t in ipairs(G.TABS)do G.TAB_OF[t.id]=i end
G.WORDS={"jump","step","land","coin","star","door","hit","explosion","bowser","boo","water","wind","menu","pause","yahoo"}G.KEYS={"A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z","1","2","_","<","clear"}G.S=G.S or{open=false}
local aN=nil
local function a3()if aN~=nil then return aN end
aN={s={},v={}}for i,s in ipairs(SL().S)do aN.s[i]=string.lower(s[2].." "..s[1])end
for i,v in ipairs(SL().V)do aN.v[i]=string.lower(v[2].." voice "..v[1])end
return aN
end
local function matches(text,bH)for _,w in ipairs(bH)do
if string.find(text,w,1,true)==nil then return false end
end
return true
end
function G.words_of(bI)
local aR={}for w in string.gmatch(string.lower(bI or""),"%S+")do aR[#aR+1]=(string.gsub(w,"_"," "))end
return aR
end
function G.items_of(ap,bJ)
local out={}
local by=N().index()if type(ap)=="number"then
for _,s in ipairs(SL().S)do
if s[3]==ap then out[#out+1]={s=N().key_of(s[4])}end
end
elseif ap=="lines"then
for i=1,#SL().V do out[#out+1]={v=i-1}end
elseif ap=="changed"then
for _,s in ipairs(SL().S)do
local key=N().key_of(s[4])if N().rules[key]~=nil then out[#out+1]={s=key}end
end
for i=1,#SL().V do
if N().voice[i-1]~=nil then out[#out+1]={v=i-1}end
end
elseif ap=="search"then
local aS=G.words_of(bJ)if#aS==0 then return out end
local H=a3()for i,s in ipairs(SL().S)do
if matches(H.s[i],aS)then out[#out+1]={s=N().key_of(s[4])}end
end
for i=1,#SL().V do
if matches(H.v[i],aS)then out[#out+1]={v=i-1}end
end
end
local _=by
return out
end
function G.refresh()
local S=G.S
local t=G.TABS[S.tab]if S.pick~=nil then
S.list=G.items_of(S.pick.tab,S.query)
local want=S.pick.mode=="voice"and"v"or"s"for i=#S.list,1,-1 do if S.list[i][want]==nil then table.remove(S.list,i)end end
S.pick.sel=aa(1,min(S.pick.sel or 1,aa(1,#S.list)))elseif t.kind=="list"then
S.list=G.items_of(t.id,S.query)S.sel=aa(1,min(S.sel or 1,aa(1,#S.list)))else
S.list=nil
S.rowsList=G.rows_of(t.id)S.sel=aa(1,min(S.sel or 1,#S.rowsList))end
S.listSerial=N().serial
end
function G.item()
local S=G.S
if S.pick~=nil then return S.pick.item end
if S.list==nil then return nil end
return S.list[S.sel]end
local function ab(key)
local s=N().sound(key)return s~=nil and ai(SL().S[s.i][2])or"?"end
local function U(line)
local V=N().voice_line(line)return V~=nil and ai(V[2])or"?"end
G.label_of,G.line_label=ab,U
function G.summary(a4)if a4.s~=nil then
local r=N().rules[a4.s]if r==nil then return nil end
if r.mute then return ai("muted")end
local parts={}if r.swap~=nil then parts[#parts+1]=OF.lang.fill("plays @",ab(r.swap))end
if r.pool~=nil and#r.pool>0 then
parts[#parts+1]=OF.lang.fill("or one of @",tostring(#r.pool+(r.swap~=nil and 0 or 1)))end
if(r.pitch or 0)~=0 then parts[#parts+1]=string.format("%+.0f",r.pitch)end
if(r.fset or 0)~=0 or(r.fclr or 0)~=0 then parts[#parts+1]=ai("flags")end
return table.concat(parts,"  ")end
local v=N().voice[a4.v]if v==nil then return nil end
if v.mute then return ai("muted")end
local parts={}if v.swap~=nil then parts[#parts+1]=OF.lang.fill("says @",U(v.swap))end
if(v.pitch or 0)~=0 then parts[#parts+1]=string.format("%+.0f",v.pitch)end
return table.concat(parts,"  ")end
G.places={}
function G.file_place()
local S=G.S
if S==nil or S.tab==nil then return end
G.places[S.tab]={sel=S.sel,first=S.first}G.places.tab=S.tab
end
function G.place_back()
local S=G.S
local at=G.places[S.tab]if at==nil then return false end
local n=S.list~=nil and#S.list or(S.rowsList~=nil and#S.rowsList or 1)S.sel=aa(1,min(at.sel or 1,aa(1,n)))S.first=aa(0,at.first or 0)return true
end
function G.open()if not N().may()then return false,N().no()end
local aX=G.S~=nil and G.S.query or""
local S={open=true,tab=G.places.tab or 2,sel=1,first=0,zone="list",prow=1,chip=1,key=1,query=aX}G.S=S
G.refresh()G.place_back()
local b5=OF.panel
S.menu=b5~=nil and b5.open==true
if S.menu and type(b5.close)=="function"then b5.close()end
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("soundedit",true)end
S.mouseWas=opt("djui_hud_get_mouse_buttons_down",0)or 0
S.latch=true
O("open")return true
end
function G.close()
local S=G.S
if S.pick==nil then G.file_place()end
N().stop_preview()S.open=false
S.pick=nil
S.choice=nil
if S.zone=="choice"then S.zone="list"end
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("soundedit",false)end
if OF.util.asks(OF.input,"hold_dpad")then OF.input.hold_dpad("soundedit",false)end
S.reopen=S.menu
O("back")end
function G.is_open()return G.S~=nil and G.S.open==true end
function G.wants_chat()return G.is_open()end
function G.notice(a8,n)
local cat=OF.forgecat
if cat~=nil and type(cat.notice)=="function"then return cat.notice(a8,n)end
return"Search: "..a8.." - "..tostring(n)end
function G.search_for(bK)
local S=G.S
S.query=tostring(bK or""):gsub("^%s+",""):gsub("%s+$","")if S.pick==nil then
S.tab=G.TAB_OF.search
S.sel,S.first,S.zone=1,0,"list"end
G.refresh()return S.query
end
function G.find_chat(bU)
local q=G.search_for(bU)if q==""then
OF.notify.show("Search cleared","info",3)return true
end
local n=#G.items_of("search",q)
OF.notify.show(G.notice(q,n),n>0 and"info"or"warn",4)return true
end
function G.type_key(k)
local S=G.S
local q=S.query or""if k=="<"then q=string.sub(q,1,#q-1)elseif k=="clear"then q=""elseif k=="_"then if q~=""and string.sub(q,-1)~=" "then q=q.." "end
elseif#q<24 then q=q..string.lower(k)end
S.query=q
G.refresh()O("move")end
G.SOUND_ROWS={{id="hear",kind="button",name="Hear it"},{id="mute",kind="switch",name="Mute"},{id="swap",kind="button",name="Plays as"},{id="pool",kind="chips",name="Or one of"},{id="pitch",kind="slider",name="Pitch",from=-12,to=12,step=1},{id="f1",kind="flag",flag=1},{id="f2",kind="flag",flag=2},{id="f3",kind="flag",flag=3},{id="f4",kind="flag",flag=4},{id="f5",kind="flag",flag=5},{id="f6",kind="flag",flag=6},{id="reset",kind="button",name="Back to the game's own"},}G.VOICE_ROWS={{id="hear",kind="button",name="Hear it"},{id="mute",kind="switch",name="Mute"},{id="swap",kind="button",name="Said as"},{id="pitch",kind="slider",name="Pitch",from=-12,to=12,step=1},{id="reset",kind="button",name="Back to the game's own"},}
function G.panel_rows()
local it=G.item()if it==nil then return{}end
return it.v~=nil and G.VOICE_ROWS or G.SOUND_ROWS
end
local function copy(t)if t==nil then return{}end
local c={}for k,v in pairs(t)do
if type(v)=="table"then
local l={}for i,x in ipairs(v)do l[i]=x end
c[k]=l
else
c[k]=v
end
end
return c
end
local function report(ok,why)if not ok then OF.util.report(false,why)O("denied")end
return ok
end
local function change(fn)
local it=G.item()if it==nil then return end
if it.s~=nil then
local r=copy(N().rules[it.s])fn(r)report(N().set_rule(it.s,r))else
local v=copy(N().voice[it.v])fn(v)report(N().set_voice(it.v,v))end
end
local function ad(r,k)
local b=1<<(k-1)if((r.fset or 0)&b)~=0 then return 1 end
if((r.fclr or 0)&b)~=0 then return 2 end
return 0
end
local function T(r,k,bV)
local b=1<<(k-1)r.fset=(r.fset or 0)&~b
r.fclr=(r.fclr or 0)&~b
if bV==1 then r.fset=r.fset|b elseif bV==2 then r.fclr=r.fclr|b end
end
G.flag_state,G.set_flag_state=ad,T
function G.value(id)
local it=G.item()if it==nil then return 0 end
local r=it.s~=nil and N().rules[it.s]or N().voice[it.v]if id=="pitch"then return r~=nil and(r.pitch or 0)or 0 end
return 0
end
local function ah()
local it=G.item()if it==nil then return false end
if it.v~=nil then return true end
local s=N().sound(it.s)return s~=nil and s.discrete
end
G.pitchable=ah
function G.step_row(row,dir)
local it=G.item()if it==nil then return end
if row.kind=="slider"then
if row.id=="pitch"and not ah()then O("denied")return end
local v=aa(row.from,min(row.to,G.value(row.id)+dir*row.step))if v==G.value(row.id)then return end
change(function(r)r.pitch=v end)O("move")elseif row.kind=="flag"then
change(function(r)T(r,row.flag,(ad(r,row.flag)+(dir>0 and 1 or 2))%3)end)O("move")elseif row.kind=="switch"then
change(function(r)r.mute=not r.mute end)O("choose")elseif row.kind=="chips"then
local r=N().rules[it.s]
local n=(r~=nil and r.pool~=nil)and#r.pool or 0
G.S.chip=aa(1,min(n+1,(G.S.chip or 1)+dir))O("move")end
end
function G.press(row)
local S=G.S
local it=G.item()if it==nil then return end
if row.id=="hear"then
if it.s~=nil then N().preview(it.s,false)else N().preview_voice(it.v,false)end
elseif row.id=="mute"or row.kind=="flag"then
G.step_row(row,1)elseif row.id=="swap"then
G.pick_begin(it.v~=nil and"voice"or"swap")elseif row.id=="pool"then
local r=N().rules[it.s]
local n=(r~=nil and r.pool~=nil)and#r.pool or 0
if(S.chip or 1)>n then
if n>=N().POOL_MOST then O("denied")return end
G.pick_begin("pool")else
local k=S.chip
change(function(rr)table.remove(rr.pool,k)end)O("back")end
elseif row.id=="reset"then
G.reset_begin()elseif row.kind=="slider"then
G.step_row(row,1)end
end
function G.alt(row)
local it=G.item()if it==nil then return end
if row.kind=="slider"then change(function(r)r.pitch=0 end)O("back")elseif row.kind=="flag"then change(function(r)T(r,row.flag,0)end)O("back")elseif it.s~=nil then N().preview(it.s,true)else N().preview_voice(it.v,true)end
end
function G.pick_begin(mode)
local S=G.S
local it=G.item()if it==nil then return end
local tab=1
if it.s~=nil then
local s=N().sound(it.s)tab=s~=nil and s.tab or 1
end
S.pick={mode=mode,item=it,tab=mode=="voice"and"lines"or tab,sel=1,rest=0,back=S.sel}S.zone="pick"G.refresh()
local r=it.s~=nil and N().rules[it.s]or N().voice[it.v]
local a9=mode=="swap"and r~=nil and r.swap or nil
if mode=="voice"then a9=r~=nil and r.swap or it.v end
for i,x in ipairs(S.list or{})do
if(x.s~=nil and x.s==a9)or(x.v~=nil and x.v==a9)or(a9==nil and x.s==it.s)then S.pick.sel=i end
end
O("choose")end
function G.pick_tab(step)
local S=G.S
if S.pick==nil or S.pick.mode=="voice"then return end
local t=S.pick.tab
local order={1,2,3,4,5,6,"search"}
local at=1
for i,v in ipairs(order)do if v==t then at=i end end
S.pick.tab=order[(at-1+step)%#order+1]S.pick.sel,S.pick.first,S.pick.rest=1,0,0
G.refresh()O("move")end
function G.pick_end(take,bq)
local S=G.S
local bF=S.pick
if bF==nil then return end
local x=take and S.list~=nil and S.list[bF.sel]or nil
if x~=nil and bq==nil and bF.mode~="pool"then
local aG=bF.mode=="voice"
local to=aG and x.v or x.s
local self=aG and bF.item.v or bF.item.s
if to~=nil and to~=self and N().takes_of(to,aG)then
G.take_begin(x,aG)return
end
end
S.pick=nil
S.zone="panel"G.refresh()S.sel=bF.back or S.sel
N().stop_preview()if x==nil then O("back")return end
local it=bF.item
if bF.mode=="voice"then
report(N().set_voice(it.v,(function()
local v=copy(N().voice[it.v])N().swap_to(v,x.v~=it.v and x.v or nil,bq,true)return v
end)()))else
local r=copy(N().rules[it.s])if bF.mode=="swap"then
N().swap_to(r,x.s~=it.s and x.s or nil,bq,false)else
r.pool=r.pool or{}r.pool[#r.pool+1]=x.s
end
report(N().set_rule(it.s,r))end
O("choose")end
function G.choice_open(title,items,at,back)
local S=G.S
local first=nil
for i,it in ipairs(items)do if it.on and first==nil then first=i end end
if first==nil then return false end
if at==nil or items[at]==nil or not items[at].on then at=first end
S.choice={title=title,items=items,at=at,back=back,from=S.zone}S.zone="choice"S.latch=true
return true
end
function G.choice_take(k)
local S=G.S
local bW=S.choice
if bW==nil then return end
local it=bW.items[k or bW.at]if it==nil or not it.on then O("denied")return end
S.choice=nil
S.zone=bW.from=="choice"and"panel"or(bW.from or"panel")S.latch=true
it.run()end
function G.choice_back()
local S=G.S
local b6=S.choice
if b6==nil then return end
S.choice=nil
S.zone=b6.from or"panel"S.latch=true
if b6.back~=nil then b6.back()end
O("back")end
function G.choice_move(step)
local bT=G.S.choice
if bT==nil or step==0 then return end
local k=bT.at
repeat k=k+step until bT.items[k]==nil or bT.items[k].on
if bT.items[k]~=nil then
bT.at=k
O("move")end
end
G.TAKE_NAMES={sound={"Its sound only","Its line only"},own={"Its sound, its pitch and its effects","Its line and its pitch"},}
function G.take_begin(x,ba)
local items={}for _,br in ipairs(N().TAKES)do
items[#items+1]={id=br,name=G.TAKE_NAMES[br][ba and 2 or 1],on=true,run=function()G.pick_end(true,br)end}end
local name=ba and U(x.v)or ab(x.s)G.choice_open(OF.lang.fill("Take from @:",name),items,1,nil)O("choose")end
G.OFF_NAMES={all="All of it",mute="The mute only",swap="The swap only",pitch="The pitch only",flags="The effects only"}G.OFF_WORDS={mute="mute",swap="swap",pitch="pitch",flags="effects"}
local function aA(it)if it==nil then return nil end
if it.s~=nil then return N().rules[it.s]end
return N().voice[it.v]end
G.rule_of=aA
local function aC(a,b)return a~=nil and b~=nil and a.s==b.s and a.v==b.v end
local function aI(it,r)if it.s~=nil then return report(N().set_rule(it.s,r))end
return report(N().set_voice(it.v,r))end
function G.reset_take(what)
local S=G.S
local it=G.item()if it==nil then return end
local before=aA(it)if before==nil then O("back")return end
S.lastOff={s=it.s,v=it.v,rec=copy(before)}if aI(it,N().strip(copy(before),what))then O("back")end
end
function G.reset_back_on()
local S=G.S
local b9=S.lastOff
local it=G.item()if b9==nil or not aC(b9,it)then return end
S.lastOff=nil
if aI(it,copy(b9.rec))then O("choose")end
end
function G.reset_begin()
local S=G.S
local it=G.item()if it==nil then return end
local l,n=N().layers(aA(it))
local aO=S.lastOff~=nil and aC(S.lastOff,it)if n<=1 and not aO then G.reset_take("all")return end
local items={}if n>1 then
items[#items+1]={id="all",name=G.OFF_NAMES.all,on=true,run=function()G.reset_take("all")end}for _,what in ipairs(N().LAYERS)do
if l[what]then
items[#items+1]={id=what,name=G.OFF_NAMES[what],on=true,run=function()G.reset_take(what)end}end
end
elseif n==1 then
items[#items+1]={id="all",name=G.OFF_NAMES.all,on=true,run=function()G.reset_take("all")end}end
if aO then
items[#items+1]={id="undo",name="Put back what came off",on=true,run=function()G.reset_back_on()end}end
G.choice_open(ai("Back to the game's own:"),items,1,nil)O("choose")end
function G.choice_input(bb,dy,ca,aY,back)
local S=G.S
local bX=S.choice
if bX==nil then S.zone="panel"return end
if S.at~=nil and S.mouseMoved then
for _,r in ipairs(S.rects or{})do
if r.choice~=nil and r.choice~=bX.at and bX.items[r.choice]~=nil and bX.items[r.choice].on
and S.at[1]>=r.x and S.at[1]<=r.x+r.w and S.at[2]>=r.y and S.at[2]<=r.y+r.h then
bX.at=r.choice
end
end
end
if has(ca,aH)and S.at~=nil then
for _,r in ipairs(S.rects or{})do
if r.choice~=nil and S.at[1]>=r.x and S.at[1]<=r.x+r.w and S.at[2]>=r.y and S.at[2]<=r.y+r.h then
G.choice_take(r.choice)return
end
end
end
local step=dy
if aY~=0 then step=aY>0 and-1 or 1 end
G.choice_move(step)if bb(A_BUTTON)and not S.latch then G.choice_take()elseif back or bb(START_BUTTON)then G.choice_back()end
end
local aT={"Mario's moves","Voices","Enemies","Objects","World and ambience","Menu"}
function G.rows_of(id)
local rows={}if id=="lobby"then
rows[#rows+1]={head="For the lobby"}rows[#rows+1]={id="gpitch",kind="slider",name="Every sound's pitch",from=-12,to=12,step=1,help="every one-shot sound up or down in semitones; a sound's own pitch wins"}for k,f in ipairs(N().FLAGS)do
rows[#rows+1]={id="gflag",flag=k,kind="flag",name=OF.lang.fill("Every sound: @",ai(f.name)),help=f.help.." - a sound's own setting wins"}end
for k,w in ipairs(aT)do
rows[#rows+1]={id="quiet",tab=k,kind="switch",name=OF.lang.fill("Silence: @",ai(w)),help="every sound of this kind, the game's and other mods' alike"}end
rows[#rows+1]={id="resetall",kind="button",name="Every sound back to the game's own",help="the lobby's sounds as the game plays them; your own presets stay"}rows[#rows+1]={head="On this machine"}
local ss=OF.soundset
if ss~=nil and ss.LIST~=nil then
for _,s in ipairs(ss.LIST)do
rows[#rows+1]={id="vol",key=s.key,kind="slider",name=s.name,from=0,to=10,step=1,help=s.help.." - only you hear this, the same as Sound settings"}end
end
else
rows[#rows+1]={head="Built in"}for _,p in ipairs(N().PRESETS)do
rows[#rows+1]={id="preset",preset=p.id,kind="button",name=p.name,help=p.help}end
rows[#rows+1]={head="Your own"}rows[#rows+1]={id="keep",kind="button",name="Keep the lobby's sounds as a preset",help="into the first empty slot; kept on this machine across lobbies"}for bs=1,N().MINE_MOST do
rows[#rows+1]={id="mine",slot=bs,kind="button",name=OF.lang.fill("Own preset @",tostring(bs)),help="A uses it for the lobby, Y keeps the lobby's sounds over it, X empties it"}end
end
return rows
end
function G.row_value(row)
local g=N().glob
if row.id=="gpitch"then return g.pitch or 0 end
if row.id=="vol"then return(OF.soundset.index(row.key)or 11)-1 end
return 0
end
local function ag(fn)
local g=copy(N().glob)fn(g)report(N().set_glob(g))end
function G.rows_step(row,dir)if row==nil or row.head then return end
if row.id=="gpitch"then
local v=aa(row.from,min(row.to,G.row_value(row)+dir))if v~=G.row_value(row)then ag(function(g)g.pitch=v end)O("move")end
elseif row.id=="vol"then
local v=aa(0,min(10,G.row_value(row)+dir))
OF.soundset.set_index(row.key,v+1)O("move")elseif row.id=="gflag"then
ag(function(g)T(g,row.flag,(ad(g,row.flag)+(dir>0 and 1 or 2))%3)end)O("move")elseif row.id=="quiet"then
ag(function(g)g.quiet=(g.quiet or 0)~(1<<(row.tab-1))end)O("choose")end
end
function G.rows_press(row)if row==nil or row.head then return end
if row.kind=="slider"or row.kind=="flag"or row.kind=="switch"then G.rows_step(row,1)return end
if row.id=="resetall"then
if report(N().reset_all())then O("back")end
elseif row.id=="preset"then
if report(N().apply_preset(row.preset))then O("choose")end
elseif row.id=="keep"then
local ok,why=N().save_mine(nil)if ok then OF.util.report(true,OF.lang.fill("Kept as own preset @",tostring(why)))O("choose")else report(false,why)end
elseif row.id=="mine"then
if report(N().use_mine(row.slot))then O("choose")end
end
end
function G.rows_alt(row,which)if row==nil then return end
if row.id=="gpitch"and which=="X"then ag(function(g)g.pitch=0 end)O("back")elseif row.id=="gflag"and which=="X"then ag(function(g)T(g,row.flag,0)end)O("back")elseif row.id=="vol"and which=="X"then OF.soundset.set_index(row.key,11)O("back")elseif row.id=="mine"and which=="X"then
if report(N().drop_mine(row.slot))then O("back")end
elseif row.id=="mine"and which=="Y"then
local ok,why=N().save_mine(row.slot)if ok then OF.util.report(true,OF.lang.fill("Kept as own preset @",tostring(row.slot)))O("choose")else report(false,why)end
end
end
local function aq()return floor(opt("djui_hud_get_mouse_buttons_down",0)or 0)end
function G.move(dy)
local S=G.S
if S.pick~=nil then
local n=S.list~=nil and#S.list or 0
if n==0 then return end
local to=aa(1,min(n,S.pick.sel+dy))if to~=S.pick.sel then S.pick.sel,S.pick.rest=to,0 O("move")end
return
end
if S.rowsList~=nil and S.list==nil then
local n=#S.rowsList
local to=S.sel
repeat to=to+dy until to<1 or to>n or not S.rowsList[to].head
if to>=1 and to<=n then S.sel=to O("move")end
return
end
local n=S.list~=nil and#S.list or 0
if n==0 then return end
local to=aa(1,min(n,S.sel+dy))if to~=S.sel then
S.sel=to
S.prow,S.chip=1,1
O("move")end
end
function G.tab(step)
local S=G.S
if S.pick~=nil then G.pick_tab(step)return end
G.file_place()S.tab=(S.tab-1+step)%#G.TABS+1
S.sel,S.first,S.zone,S.prow=1,0,"list",1
G.refresh()if S.rowsList~=nil and S.list==nil and S.rowsList[1]~=nil and S.rowsList[1].head then S.sel=2 end
G.place_back()O("move")end
function G.go_tab(i)
local S=G.S
if i==S.tab then return end
G.tab(i-S.tab)end
function G.input(m)
local S=G.S
local c=m.controller
local aP,bt=c.buttonPressed or 0,c.buttonDown or 0
local md=aq()
local mp=0
for _,b in ipairs({aH,bp,a7})do
if has(md,b)and not has(S.mouseWas or 0,b)then mp=mp+b end
end
S.mouseWas=md
local a5=md~=0
local key=bO()
local function P(b)return not a5 and has(aP,b)end
if S.latch and not has(bt,A_BUTTON)then S.latch=false end
S.held=S.held or{}S.early=S.early or{}
local function aQ(b)if not a5 and has(aP,b)then
local same=S.early[b]==true
S.early[b]=nil
S.held[b]=1
return not same
end
if not has(bt,b)then
S.held[b],S.early[b]=nil,nil
return false
end
if S.held[b]==nil then
S.held[b],S.early[b]=1,true
return not a5
end
S.early[b]=nil
S.held[b]=S.held[b]+1
return S.held[b]>10 and S.held[b]%3==0
end
local aJ=tonumber(opt("djui_hud_get_mouse_scroll_y",0))or 0
local back=(P(B_BUTTON)and not key)or P(Z_TRIG)or has(mp,a7)
local mx,my=S.at~=nil and S.at[1]or nil,S.at~=nil and S.at[2]or nil
S.mouseMoved=mx~=nil and(mx~=S.mouseX or my~=S.mouseY)S.mouseX,S.mouseY=mx,my
if S.zone=="choice"then
local sy=c.stickY or 0
local dy=(aQ(D_JPAD or 0x0400)and 1 or 0)-(aQ(U_JPAD or 0x0800)and 1 or 0)S.stickT=(S.stickT or 0)+1
if math.abs(sy)>48 and S.stickT>5 then S.stickT=0 dy=sy>0 and-1 or 1 end
local bl=S.zone
G.choice_input(P,dy,mp,aJ,back)if P(A_BUTTON)and S.zone~=bl then S.latch=true end
G.claim(m)return
end
if has(mp,aH)or(key and P(B_BUTTON)and S.at~=nil)then G.click(S.at,has(mp,aH))end
if S.drag~=nil then
if not has(md,aH)then S.drag=nil
elseif S.at~=nil then G.drag_to(S.drag,S.at[1])end
end
if aJ~=0 and S.zone~="panel"then G.move(aJ>0 and-1 or 1)end
if P(L_TRIG)then G.tab(-1)end
if P(R_TRIG)then G.tab(1)end
local bY=c.stickY or 0
local sx=c.stickX or 0
local dy=(aQ(D_JPAD or 0x0400)and 1 or 0)-(aQ(U_JPAD or 0x0800)and 1 or 0)
local dx=(aQ(R_JPAD or 0x0100)and 1 or 0)-(aQ(L_JPAD or 0x0200)and 1 or 0)S.stickT=(S.stickT or 0)+1
if math.abs(bY)>48 and S.stickT>5 then S.stickT=0 dy=bY>0 and-1 or 1 end
if math.abs(sx)>48 and S.stickT>5 then S.stickT=0 dx=sx>0 and 1 or-1 end
local tab=G.TABS[S.tab]
local bn=S.zone
if S.zone=="pick"then
if dy~=0 then G.move(dy)end
S.pick.rest=(S.pick.rest or 0)+1
local x=S.list~=nil and S.list[S.pick.sel]or nil
if S.pick.rest==G.PICK_REST and x~=nil then
if x.s~=nil then N().preview(x.s,true)else N().preview_voice(x.v,true)end
end
if P(A_BUTTON)and not S.latch then G.pick_end(true)elseif P(X_BUTTON)and x~=nil then
if x.s~=nil then N().preview(x.s,true)else N().preview_voice(x.v,true)end
elseif P(Y_BUTTON)and S.pick.mode~="voice"then
if S.pick.tab~="search"then
S.pick.tab,S.pick.sel="search",1
G.refresh()end
S.zone="keys"O("choose")elseif back then G.pick_end(false)elseif P(START_BUTTON)then G.pick_end(false)G.close()end
elseif S.zone=="keys"then
if dx~=0 then S.key=aa(1,min(#G.KEYS,S.key+dx))O("move")end
if P(A_BUTTON)and not S.latch then G.type_key(G.KEYS[S.key])elseif P(X_BUTTON)then G.type_key("<")elseif back or dy>0 then S.zone=S.pick~=nil and"pick"or"list"O("back")elseif P(START_BUTTON)then G.close()end
elseif S.zone=="panel"then
local rows=G.panel_rows()if dy~=0 then
S.prow=aa(1,min(#rows,S.prow+dy))O("move")end
local row=rows[S.prow]if row~=nil and dx~=0 then G.step_row(row,dx)end
if row~=nil and P(A_BUTTON)and not S.latch then G.press(row)elseif row~=nil and P(X_BUTTON)then G.alt(row)elseif back then S.zone="list"N().stop_preview()O("back")elseif P(START_BUTTON)then G.close()end
elseif tab.kind=="rows"then
if dy~=0 then G.move(dy)end
local row=S.rowsList[S.sel]if dx~=0 then G.rows_step(row,dx)end
if P(A_BUTTON)and not S.latch then G.rows_press(row)elseif P(X_BUTTON)then G.rows_alt(row,"X")elseif P(Y_BUTTON)then G.rows_alt(row,"Y")elseif back or P(START_BUTTON)then G.close()end
else
if dy~=0 then G.move(dy)end
local it=G.item()if P(A_BUTTON)and not S.latch then
if it~=nil then
S.zone,S.prow,S.chip="panel",1,1
O("choose")end
elseif P(X_BUTTON)and it~=nil then
if it.s~=nil then N().preview(it.s,false)else N().preview_voice(it.v,false)end
elseif P(Y_BUTTON)then
if tab.id~="search"then G.go_tab(G.TAB_OF.search)end
S.zone="keys"O("choose")elseif dx>0 and it~=nil then
S.zone,S.prow="panel",1
O("move")elseif back or P(START_BUTTON)then
G.close()end
end
if P(A_BUTTON)and S.zone~=bn then S.latch=true end
G.claim(m)end
function G.claim(m)if OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
if OF.util.asks(OF.input,"lock_movement")then OF.input.lock_movement(m)end
if OF.util.asks(OF.input,"hold_dpad")then OF.input.hold_dpad("soundedit",true)end
if OF.util.asks(OF.input,"take")then
for _,b in ipairs({A_BUTTON,B_BUTTON,X_BUTTON,Y_BUTTON,Z_TRIG,L_TRIG,R_TRIG,START_BUTTON,L_JPAD or 0x0200,R_JPAD or 0x0100,U_JPAD or 0x0800,D_JPAD or 0x0400})do
OF.input.take(m,b)end
end
end
function G.click(at,bu)
local S=G.S
if at==nil then return end
for _,r in ipairs(S.rects or{})do
if at[1]>=r.x and at[1]<=r.x+r.w and at[2]>=r.y and at[2]<=r.y+r.h then
if r.view~=nil then
if S.pick~=nil then
if r.ptab~=nil and r.ptab~=S.pick.tab then
S.pick.tab,S.pick.sel,S.pick.first,S.pick.rest=r.ptab,1,0,0
G.refresh()O("move")end
else
G.go_tab(r.view)end
elseif r.close then
if S.pick~=nil then G.pick_end(false)else G.close()end
elseif r.item~=nil then
if S.pick~=nil then
if r.item==S.pick.sel then G.pick_end(true)else
S.pick.sel,S.pick.rest=r.item,0
O("move")end
else
S.sel,S.zone,S.prow,S.chip=r.item,"list",1,1
local it=S.list[r.item]if it~=nil then
if it.s~=nil then N().preview(it.s,false)else N().preview_voice(it.v,false)end
end
end
elseif r.row~=nil then
S.sel=r.row
local row=S.rowsList[r.row]if row.kind=="slider"then
if bu then S.drag={rows=r.row}end
G.drag_to({rows=r.row},at[1])else
G.rows_press(row)end
elseif r.prow~=nil then
S.zone,S.prow="panel",r.prow
local row=G.panel_rows()[r.prow]if row.kind=="slider"then
if bu then S.drag={prow=r.prow}end
G.drag_to({prow=r.prow},at[1])elseif row.kind~="chips"then
G.press(row)end
elseif r.chip~=nil then
S.zone,S.chip="panel",r.chip
for k,row in ipairs(G.panel_rows())do if row.id=="pool"then S.prow=k G.press(row)end end
elseif r.letter~=nil then
S.zone,S.key="keys",r.letter
G.type_key(G.KEYS[r.letter])elseif r.word~=nil then
S.query=r.word
G.refresh()O("choose")end
return
end
end
end
function G.drag_to(d,x)
local S=G.S
local box=S.sliderBox~=nil and S.sliderBox[d.prow and("p"..d.prow)or("r"..tostring(d.rows))]or nil
if box==nil then return end
local t=aa(0,min(1,(x-box.x)/box.w))if d.prow~=nil then
local row=G.panel_rows()[d.prow]if row==nil or(row.id=="pitch"and not ah())then return end
local v=floor(row.from+t*(row.to-row.from)+0.5)if v~=G.value(row.id)then change(function(r)r.pitch=v end)end
else
local row=S.rowsList[d.rows]if row==nil then return end
local v=floor(row.from+t*(row.to-row.from)+0.5)
local bP=G.row_value(row)if v~=bP then G.rows_step(row,v-bP)end
end
end
local aD=setmetatable({},{__mode="k"})
local function X(list,x,y,w,h)
local n=#list+1
local aK=aD[list]if aK==nil then
aK={}aD[list]=aK
end
local r=aK[n]if r==nil then
r={}aK[n]=r
else
for k in next,r do r[k]=nil end
end
r.x,r.y,r.w,r.h=x,y,w,h
list[n]=r
return r
end
local function aZ(list)if list==nil then return{}end
for i=#list,1,-1 do list[i]=nil end
return list
end
local function R(list,bw,label)list[#list+1]={action=bw,label=label}end
local function a_(u,x,y,w,t,bQ,a,id)
local a6=C()a6.rect(x*u,(y+17)*u,w*u,6*u,a6.CHIP,a)a6.rect(x*u,(y+17)*u,w*t*u,6*u,a6.ACC,(bQ and 0.9 or 0.5)*a)a6.rect((x+t*w-5)*u,(y+8)*u,10*u,24*u,bQ and a6.ACC or a6.PAPER,a)G.S.sliderBox[id]={x=x,w=w}end
local am={[0]="the game's own",[1]="on",[2]="off"}
function G.draw()
local S=G.S
local av=C()if av==nil then return end
if S.listSerial~=N().serial then
local bo=S.sel
G.refresh()S.sel=aa(1,min(bo,aa(1,S.list~=nil and#S.list or(S.rowsList~=nil and#S.rowsList or 1))))end
if djui_hud_set_resolution~=nil and RESOLUTION_DJUI~=nil then djui_hud_set_resolution(RESOLUTION_DJUI)end
local u,sw,sh=av.unit()
local L=G.L
S.rects=aZ(S.rects)S.sliderBox={}
local bZ,b_=opt("djui_hud_get_mouse_x",nil),opt("djui_hud_get_mouse_y",nil)if type(bZ)=="number"and type(b_)=="number"then S.at={bZ/u,b_/u}end
av.begin(1,u)
local function cb(x,y,w,h,c,a)av.rect(x*u,y*u,w*u,h*u,c,a)end
cb(0,0,sw/u,sh/u,av.INK,0.95)cb(0,0,sw/u,6,av.ACC,1)
local MG=OF.edgemenu~=nil and OF.edgemenu.G or{idx=96,brandY=26,headY=96}
local HW=OF.edgemenu~=nil and OF.edgemenu.HEAD_W or 520
local title=string.upper(ai(S.pick~=nil and(S.pick.mode=="pool"and"Add to the set"or(S.pick.mode=="voice"and"Said as"or"Plays as"))or"Sound editor"))av.brand(MG.idx*u,MG.brandY*u,u,nil,1)
local hy=OF.util.asks(OF.edgemenu,"head_y")and OF.edgemenu.head_y(title,u,HW)or MG.headY*u
av.headline(title,MG.idx*u,hy,u,1,2.8,HW)
local n=N().count()RR(OF.lang.fill("@ sound(s) changed for the lobby",tostring(n)),L.px*u,86*u,"help",u,av.PAPER,0.8)if not N().active and not N().is_plain()then
RR(ai("A round is on: the lobby's sounds come back after it"),L.px*u,114*u,"help",u,av.HOT,1)end
local bx=1920-96-44
cb(bx,40,44,44,av.CHIP,1)RR("X",(bx+15)*u,62*u,"cell",u,av.PAPER,1)X(S.rects,bx,40,44,44).close=true
G.draw_tabs(u)if S.pick~=nil or G.TABS[S.tab].kind=="list"then G.draw_list(u)else G.draw_rows(u)end
G.draw_panel(u)
local J={}
local tab=G.TABS[S.tab]if S.zone=="choice"then
J[#J+1]={key=bO()and"Click"or"^v",label="pick"}R(J,"menuChoose","take it")R(J,"menuBack","back")elseif S.zone=="pick"then
R(J,"menuChoose","take it")R(J,"X","hear it")if S.pick.mode~="voice"then
R(J,"Y","search")R(J,"menuTabR","next kind")end
R(J,"menuBack","keep as it was")elseif S.zone=="keys"then
J[#J+1]={key="<>",label="letter"}R(J,"menuChoose","type it")R(J,"X","rub out")R(J,"menuBack","to the list")elseif S.zone=="panel"then
local row=G.panel_rows()[S.prow]if row~=nil and(row.kind=="slider"or row.kind=="flag"or row.kind=="chips")then
J[#J+1]={key="<>",label="change"}end
if row~=nil and row.kind=="chips"then R(J,"menuChoose","add or take out")else R(J,"menuChoose","press")end
if row~=nil and(row.kind=="slider"or row.kind=="flag")then R(J,"X","the game's own")else R(J,"X","hear the game's own")end
R(J,"menuBack","to the list")elseif tab.kind=="rows"then
local row=S.rowsList~=nil and S.rowsList[S.sel]or nil
if row~=nil and(row.kind=="slider"or row.kind=="flag")then
J[#J+1]={key="<>",label="change"}R(J,"X","back")end
if row~=nil and row.id=="mine"then
R(J,"menuChoose","use it")R(J,"Y","keep over it")R(J,"X","empty it")else
R(J,"menuChoose","press")end
R(J,"menuTabR","next tab")R(J,"menuBack","close")else
R(J,"menuChoose","edit it")R(J,"X","hear it")R(J,"Y","search")R(J,"menuTabR","next tab")R(J,"menuBack","close")end
local count=""if S.list~=nil then count=string.format("%.0f / %.0f",(S.pick~=nil and S.pick.sel or S.sel)or 0,#S.list)end
av.keybar(J,u,sw,sh,1,count)av.finish()end
G.tags=G.tags or{}
function G.draw_tabs(u)
local S,L,bL=G.S,G.L,C()
local EG=OF.edgegrid
if EG==nil or EG.shelf_tag==nil then return end
local tags=G.tags
local bd
local aw=nil
if S.pick~=nil then
aw=S.pick.mode=="voice"and{"lines"}or{1,2,3,4,5,6,"search"}for i,id in ipairs(aw)do
tags[i]=tags[i]or{}tags[i].word=ai(G.TABS[G.TAB_OF[id]].name)tags[i].count=id==S.pick.tab and S.list~=nil and#S.list or nil
if id==S.pick.tab then bd=i end
end
for i=#aw+1,#tags do tags[i]=nil end
else
for i,t in ipairs(G.TABS)do
tags[i]=tags[i]or{}tags[i].word=ai(t.name)
local c=nil
if t.id=="changed"then c=N().count()elseif t.id=="search"and(S.query or"")~=""then c=i==S.tab and S.list~=nil and#S.list or nil
elseif i==S.tab and S.list~=nil then c=#S.list end
tags[i].count=c
end
for i=#G.TABS+1,#tags do tags[i]=nil end
bd=S.tab
end
local bf=OF.hud~=nil and type(OF.hud.glyph_set)=="function"and OF.hud.glyph_set(now())or"pad"
local th,al=(EG.PICK~=nil and EG.PICK.shelfH or 34)*u,32*u
local x=L.gx*u
local ty=L.tabY*u
local bg=(L.gx+L.lw)*u
bL.glyph("menuTabL",bf,x,ty+(th-al)/2,al,1)x=x+bL.glyph_width("menuTabL",bf,al)+16*u
local rw=bL.glyph_width("menuTabR",bf,al)+20*u
local ax,total={},0
for i,t in ipairs(tags)do
ax[i]=EG.shelf_tag_w(t.word,t.count,u)total=total+ax[i]+12*u
end
local first=1
while first<bd and x+total>bg-rw do
total=total-ax[first]-12*u
first=first+1
end
for i=first,#tags do
local w=ax[i]if x+w>bg-rw then break end
EG.shelf_tag(x,ty,w,th,tags[i].word,tags[i].count,i==bd,u)
local r=X(S.rects,x/u,ty/u,w/u,th/u)r.view=i
if aw~=nil then r.ptab=aw[i]end
x=x+w+12*u
end
bL.glyph("menuTabR",bf,x+4*u,ty+(th-al)/2,al,1)end
function G.plate(x,y,w,h,u,a)
local aE=C()
local t=(aE.HL~=nil and aE.HL.d or 4)*u
local b0,Y,W,H=x*u,y*u,w*u,h*u
aE.rect(b0,Y,W,H,aE.LIT,1)aE.rect(b0-t,Y-t,W+2*t,t,aE.ACC,a or 1)aE.rect(b0-t,Y+H,W+2*t,t,aE.ACC,a or 1)aE.rect(b0-t,Y,t,H,aE.ACC,a or 1)aE.rect(b0+W,Y,t,H,aE.ACC,a or 1)end
function G.draw_search(u,y)
local S,L,aj=G.S,G.L,C()
local q=S.query or""
local bh=S.zone=="keys"aj.rect(L.gx*u,y*u,L.lw*u,44*u,bh and aj.LIT or aj.CELL,1)aj.rect(L.gx*u,(y+40)*u,L.lw*u,4*u,aj.ACC,bh and 1 or 0.5)if q==""then
RR(ai("Pick letters below, or say /f and a word in chat"),(L.gx+16)*u,(y+22)*u,"row",u,aj.MUTE,1)else
local w=RR(q,(L.gx+16)*u,(y+22)*u,"row",u,aj.ACC,1)if bh and(now()//15)%2==0 then aj.rect((L.gx+20)*u+w,(y+8)*u,3*u,28*u,aj.ACC,1)end
end
local ky=y+52
local kw=(L.lw-30*4)/#G.KEYS
local x=L.gx
for k,word in ipairs(G.KEYS)do
local w=word=="clear"and kw+120 or kw-4
local on=bh and S.key==k
aj.rect(x*u,ky*u,w*u,34*u,on and aj.ACC or aj.CHIP,1)
local aU=word=="_"and ai("space")or(word=="<"and"<-"or(word=="clear"and ai("Clear")or word))if word=="_"then
RR(aU,(x+2)*u,(ky+17)*u,"count",u,on and aj.INK or aj.PAPER,1,(w-4)*u)else
RR(aU,(x+aa(4,(w-C().rwidth(aU,G.size("chip")*u)/u)/2))*u,(ky+17)*u,"chip",u,on and aj.INK or aj.PAPER,1)end
X(S.rects,x,ky,w,34).letter=k
x=x+w+4
end
local wy=ky+44
x=L.gx
for _,word in ipairs(G.WORDS)do
local w=C().rwidth(word,G.size("chip")*u)/u+24
if x+w>L.gx+L.lw then break end
local on=q==word
aj.slimtag(x*u,wy*u,w*u,30*u,10*u,on,1)RR(word,(x+12)*u,(wy+15)*u,"chip",u,on and aj.ACC or aj.PAPER,1)X(S.rects,x,wy,w,30).word=word
x=x+w+8
end
return wy+42
end
function G.draw_list(u)
local S,L,ay=G.S,G.L,C()
local list=S.list or{}
local y0=L.gy
local ak=S.pick~=nil and S.pick.tab or G.TABS[S.tab].id
if ak=="search"then y0=G.draw_search(u,y0)end
local a0=S.pick~=nil and S.pick.sel or S.sel
local ae=aa(1,floor((940-y0)/L.rowH))if#list==0 then
local say=ak=="changed"and"Nothing changed yet - every sound is the game's own."or(ak=="search"and"Nothing matches - fewer letters find more."or"Nothing here.")if ak=="search"and(S.query or"")==""then say="Say what to look for."end
RR(ai(say),L.gx*u,(y0+30)*u,"help",u,ay.MUTE,1)return
end
local aL=S.pick~=nil and"pfirst"or"first"
local first=S[aL]or 0
if a0-1<first then first=a0-1 elseif a0-1>=first+ae then first=a0-ae end
S[aL]=first
local a1=S.zone=="list"or S.zone=="pick"for k=1,ae do
local i=first+k
local it=list[i]if it==nil then break end
local y=y0+(k-1)*L.rowH
local bz=i==a0
if bz then G.plate(L.gx,y,L.lw,L.rowH-6,u,a1 and 1 or 0.5)else ay.rect(L.gx*u,y*u,L.lw*u,(L.rowH-6)*u,ay.CELL,1)end
local name,sub,loop
if it.s~=nil then
local s=N().sound(it.s)name=ab(it.s)loop=s~=nil and not s.discrete
if ak=="changed"or ak=="search"or S.pick~=nil then
sub=ai(SL().TABS[s.tab])end
else
name=U(it.v)if ak~="lines"then sub=ai("Voice line")end
end
local bA=S.pick==nil and G.summary(it)or nil
if bA~=nil then ay.rect(L.gx*u,y*u,6*u,(L.rowH-6)*u,ay.ACC,1)end
local nx=L.gx+22
local nw=RR(name,nx*u,(y+20)*u,bz and"lit"or"row",u,bz and ay.ACC or ay.PAPER,1,520*u,"se"..i)/u
if sub~=nil then RR(sub,(nx+nw+14)*u,(y+21)*u,"help",u,ay.MUTE,1)end
local bi=L.gx+L.lw-16
if bA~=nil then
ao(bA,bi*u,(y+20)*u,"value",u,ay.ACC,1,380*u)elseif loop then
ao(ai("loops"),bi*u,(y+21)*u,"help",u,ay.MUTE,1)end
X(S.rects,L.gx,y,L.lw,L.rowH-6).item=i
end
if#list>ae then
local b1=L.gx+L.lw+8
local h=ae*L.rowH
ay.rect(b1*u,y0*u,6*u,h*u,ay.CHIP,1)
local kh=aa(20,h*ae/#list)
local cc=y0+(h-kh)*first/aa(1,#list-ae)ay.rect(b1*u,cc*u,6*u,kh*u,ay.ACC,1)end
end
function G.draw_rows(u)
local S,L,aF=G.S,G.L,C()
local rows=S.rowsList or{}
local aB=floor((940-L.gy)/L.rowH)
local first=S.first or 0
if S.sel-1<first then first=S.sel-1 elseif S.sel-1>=first+aB then first=S.sel-aB end
if first>0 and rows[first]~=nil and rows[first].head and S.sel-1==first then first=first-1 end
S.first=aa(0,first)
local g=N().glob
local mine=S.tab==G.TAB_OF.presets and N().mine_list()or nil
for k=1,aB do
local i=S.first+k
local row=rows[i]if row==nil then break end
local y=L.gy+(k-1)*L.rowH
if row.head then
RR(string.upper(ai(row.head)),L.gx*u,(y+26)*u,"chip",u,aF.ACC,1)aF.rect(L.gx*u,(y+40)*u,L.lw*u,2*u,aF.ACC,0.4)else
local bj=i==S.sel
if bj then G.plate(L.gx,y,L.lw,L.rowH-6,u,1)else aF.rect(L.gx*u,y*u,L.lw*u,(L.rowH-6)*u,aF.CELL,1)end
local name=ai(row.name)
local a=1
local value=nil
local on=false
if row.id=="gflag"then
local b2=ad(g,row.flag)value=ai(am[b2])on=b2~=0
elseif row.id=="quiet"then
on=((g.quiet or 0)>>(row.tab-1))&1==1
value=on and ai("silent")or ai("plays")elseif row.id=="mine"then
local p=mine[row.slot]if p==nil then value,a=ai("empty"),0.6
else value,on=OF.lang.fill("@ change(s)",tostring(p.n)),true end
elseif row.id=="preset"then
value=nil
end
if on then aF.rect(L.gx*u,y*u,6*u,(L.rowH-6)*u,aF.ACC,1)end
RR(name,(L.gx+22)*u,(y+20)*u,bj and"lit"or"row",u,bj and aF.ACC or aF.PAPER,a,560*u,"ser"..i)
local bk=L.gx+L.lw-16
if row.kind=="slider"then
local v=G.row_value(row)
local t=(v-row.from)/(row.to-row.from)
local cd,ce=L.gx+600,L.lw-760
a_(u,cd,y-2,ce,t,bj,1,"r"..i)
local bM=row.id=="vol"and(tostring(v*10).."%")or string.format("%+.0f",v)ao(bM,bk*u,(y+20)*u,"value",u,aF.PAPER,1)elseif value~=nil then
ao(value,bk*u,(y+20)*u,"value",u,on and aF.ACC or aF.PAPER,a)end
X(S.rects,L.gx,y,L.lw,L.rowH-6).row=i
end
end
end
local function aM(it)if it.v~=nil then return"said by every character in their own voice"end
local s=N().sound(it.s)if s==nil then return""end
if not s.discrete then return"a loop: plays while it is asked for every frame, so it takes no pitch"end
if s.terrain then return"one rule for every ground it is played on"end
return"the game's own sample: muted, swapped, pitched and flagged, never its volume alone"end
function G.draw_panel(u)
local S,L,Cc=G.S,G.L,C()
local px=L.px
Cc.rect((px-24)*u,150*u,(L.pw+24)*u,810*u,Cc.CELL,0.6)
local tab=G.TABS[S.tab]if S.pick==nil and tab.kind=="rows"then
local row=S.rowsList~=nil and S.rowsList[S.sel]or nil
local y=186
RR(ai(tab.name),px*u,y*u,"lit",u,Cc.ACC,1)if row~=nil and row.help~=nil then
G.wrap(ai(row.help),px,y+46,L.pw-20,u)end
G.wrap(ai("What the engine allows: a sound muted, swapped for another of the game's sounds, pitched (one-shots), ".."and its distance, echo and music flags. A vanilla sound's own volume and its waveform stay the game's."),px,700,L.pw-20,u,Cc.MUTE)return
end
local it=S.pick~=nil and S.pick.item or G.item()if it==nil then
RR(ai("Pick a sound on the left."),px*u,220*u,"help",u,Cc.MUTE,1)return
end
local top=170
local name=it.s~=nil and ab(it.s)or U(it.v)RR(name,px*u,(top+16)*u,"lit",u,Cc.ACC,1,(L.pw-10)*u,"sename")
local bN=it.s~=nil and("SOUND_"..SL().S[N().sound(it.s).i][1])or("CHAR_SOUND_"..N().voice_line(it.v)[1])RR(bN,px*u,(top+50)*u,"help",u,Cc.MUTE,1,(L.pw-10)*u)RR(ai(aM(it)),px*u,(top+78)*u,"help",u,Cc.PAPER,0.8,(L.pw-10)*u)
local b3=G.summary(it)if b3~=nil then RR(ai("Changed for the lobby"),px*u,(top+106)*u,"help",u,Cc.ACC,1)end
if S.zone=="choice"then G.draw_choice(u,px,top+140)return end
if S.pick~=nil then
local x=S.list~=nil and S.list[S.pick.sel]or nil
if x~=nil then
RR(ai("Passing over a sound plays it; A takes it."),px*u,(top+160)*u,"help",u,Cc.PAPER,0.8)RR(x.s~=nil and ab(x.s)or U(x.v),px*u,(top+200)*u,"row",u,Cc.PAPER,1,(L.pw-10)*u)end
return
end
local y=top+140
local rows=G.panel_rows()
local r=it.s~=nil and N().rules[it.s]or N().voice[it.v]
local s=it.s~=nil and N().sound(it.s)or nil
for k,row in ipairs(rows)do
local a2=S.zone=="panel"and S.prow==k
local bR=row.id=="pitch"and not ah()
local a=bR and 0.4 or 1
if a2 then G.plate(px-10,y-4,L.pw+4,L.prowH-4,u,1)end
local label=row.name~=nil and ai(row.name)or ai(N().FLAGS[row.flag].name)RR(label,px*u,(y+18)*u,a2 and"lit"or"row",u,a2 and Cc.ACC or Cc.PAPER,a)
local az=px+L.pw-16
local vx=px+230
if row.kind=="slider"then
local v=G.value(row.id)
local t=(v-row.from)/(row.to-row.from)a_(u,vx,y-2,L.pw-330,t,a2,a,"p"..k)ao(bR and ai("loop")or string.format("%+.0f",v),az*u,(y+18)*u,"value",u,Cc.PAPER,a)elseif row.kind=="switch"then
local on=r~=nil and r.mute
ao(on and ai("muted")or ai("plays"),az*u,(y+18)*u,"value",u,on and Cc.ACC or Cc.PAPER,1)elseif row.kind=="flag"then
local st=r~=nil and ad(r,row.flag)or 0
local word=ai(am[st])if st==0 and s~=nil then
local own=(s.bits&N().FLAGS[row.flag].bit)~=0
word=OF.lang.fill("as the game: @",own and ai("on")or ai("off"))end
ao(word,az*u,(y+18)*u,"value",u,st~=0 and Cc.ACC or Cc.PAPER,1)elseif row.id=="swap"then
local word=ai("itself")if r~=nil and r.swap~=nil then
word=it.s~=nil and ab(r.swap)or U(r.swap)if(r.tpitch or 0)~=0 or(r.tfset or 0)~=0 or(r.tfclr or 0)~=0 then
word=OF.lang.fill("@, as edited",word)end
end
ao(word,az*u,(y+18)*u,"value",u,(r~=nil and r.swap~=nil)and Cc.ACC or Cc.PAPER,1,330*u)elseif row.id=="reset"then
local l=N().layers(r)
local aV={}for _,what in ipairs(N().LAYERS)do if l[what]then aV[#aV+1]=ai(G.OFF_WORDS[what])end end
if#aV>0 then
ao(table.concat(aV,", "),az*u,(y+18)*u,"value",u,Cc.MUTE,1,260*u)end
elseif row.kind=="chips"then
local aW=r~=nil and r.pool or{}
local cx=vx
for c=1,#aW+1 do
local add=c>#aW
if add and#aW>=N().POOL_MOST then break end
local word=add and"+"or ab(aW[c])
local w=add and 36 or min(150,C().rwidth(word,G.size("count")*u)/u+20)
local on=a2 and S.chip==c
Cc.rect(cx*u,(y+2)*u,w*u,34*u,on and Cc.ACC or Cc.CHIP,1)RR(word,(cx+10)*u,(y+19)*u,add and"chip"or"count",u,on and Cc.INK or Cc.PAPER,1,(w-14)*u)X(S.rects,cx,y+2,w,34).chip=c
cx=cx+w+6
end
end
X(S.rects,px-10,y,L.pw,L.prowH-6).prow=k
y=y+L.prowH
end
end
function G.draw_choice(u,bB,b4)
local S,L,bC=G.S,G.L,C()
local b7=S.choice
if b7==nil then return end
RR(b7.title,bB*u,(b4+16)*u,"help",u,bC.ACC,1,(L.pw-10)*u,"sechoicet")
local y=b4+40
for k,it in ipairs(b7.items)do
local bD=b7.at==k and it.on
local a=it.on and 1 or 0.4
if bD then G.plate(bB-10,y-4,L.pw+4,L.prowH-4,u,1)else bC.rect((bB-10)*u,(y-4)*u,(L.pw+4)*u,(L.prowH-4)*u,bC.CELL,1)end
RR(ai(it.name),bB*u,(y+18)*u,bD and"lit"or"row",u,bD and bC.ACC or bC.PAPER,a,(L.pw-20)*u)X(S.rects,bB-10,y-4,L.pw+4,L.prowH-4).choice=k
y=y+L.prowH
end
end
function G.wrap(text,x,y,w,u,c)
local bS=C()
local line=""
local scale=G.size("help")*u
for word in string.gmatch(text,"%S+")do
local try=line==""and word or(line.." "..word)if bS.rwidth(try,scale)/u>w and line~=""then
RR(line,x*u,y*u,"help",u,c or bS.PAPER,0.85)y=y+30
line=word
else
line=try
end
end
if line~=""then RR(line,x*u,y*u,"help",u,c or bS.PAPER,0.85)end
return y+30
end
function G.door_rows(panel)
local rows={}if panel==nil or type(panel.gated_row)~="function"or N()==nil then return rows end
local n=N().count()
local row=panel.gated_row("soundedit",OF.lang.t("Sound editor..."),200,230,255,function()
OF.util.report(G.open())end)if row~=nil and panel.with_right~=nil then
row=panel.with_right(row,n>0 and OF.lang.fill("@ changed",tostring(n))or OF.lang.t("none changed"))end
rows[#rows+1]=panel.with_help(row,
OF.lang.t("every sound effect and voice line: mute, swap, pitch, flags, presets - everybody hears it, and the host keeps it"))return rows
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or(m.playerIndex or 0)~=0 then return end
local S=G.S
if S==nil then return end
if S.open then
G.input(m)return
end
if S.reopen then
local c=m.controller
local bE=aq()~=0
for _,b in ipairs({A_BUTTON,B_BUTTON,Z_TRIG,START_BUTTON})do
if has(c.buttonDown,b)then bE=true end
end
if bE then
for _,b in ipairs({A_BUTTON,B_BUTTON,Z_TRIG,START_BUTTON})do
if OF.util.asks(OF.input,"take")then OF.input.take(m,b)end
end
return
end
S.reopen=false
if OF.panel~=nil and type(OF.panel.show)=="function"and not OF.panel.open then OF.panel.show()end
end
end,{group="any",seat=OF.LOCAL_MARIO,pad=true})hook_event(HOOK_ON_HUD_RENDER,function()
local S=G.S
if S==nil or not S.open then return end
G.draw()end,{group="any"})hook_event(HOOK_ON_LEVEL_INIT,function()
local S=G.S
if S~=nil and S.open then
G.close()S.reopen=false
end
end,{group="any"})
function G.ready()return true end
