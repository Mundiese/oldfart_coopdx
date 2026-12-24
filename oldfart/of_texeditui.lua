OF=OF or{}
OF.texeditui=OF.texeditui or{}
local G=OF.texeditui
local floor,min,X=math.floor,math.min,math.max
local function opt(name,fallback,...)return OF.util.optional(name,fallback,...)end
local function now()return opt("get_global_timer",0)or 0 end
local function C()return OF.edge end
function G.size(kind)
local eq=OF.edgemenu~=nil and OF.edgemenu.G or{}if kind=="row"or kind=="value"then return eq.face or 0.85 end
if kind=="lit"then return eq.litFace or 1.05 end
if kind=="cell"then return 0.85 end
if kind=="chip"then return 0.75 end
if kind=="count"then return 0.65 end
return 0.75
end
local function RR(s,x,d2,kind,u,c,a,room,key)return C().rtext(s,x,d2,G.size(kind)*u,c,a,room,key)end
local function aC(s,kind,u)return C().rwidth(s,G.size(kind)*u)end
local function R()return OF.texedit end
local function RT()return OF.retint end
local function has(v,f)return OF.util.has_flag(v or 0,f)end
local function N(word)if OF.hud~=nil and type(OF.hud.sound)=="function"then OF.hud.sound(word)end end
local function cK()return OF.hud~=nil and type(OF.hud.glyph_set)=="function"and OF.hud.glyph_set()=="kbm"end
local ai,aj,bf=L_MOUSE_BUTTON or 1,R_MOUSE_BUTTON or 4,M_MOUSE_BUTTON or 2
G.L={gx=96,gy=312,tabY=254,tile=86,gap=12,cols=10,rows=6,lw=330,lh=86,lcols=3,px=1218,pw=606,pv=330,rowH=50}G.COMMIT_AFTER=18
G.PAINT_COMMIT_AFTER=15
G.UNDO_MOST=24
G.TABS={"This level","Levels","All textures","Changed","Search"}G.TAB_CHANGED,G.TAB_SEARCH=4,5
G.KEYS={"A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z","_","<","clear"}G.SEARCH_H=100
G.PIC_TOP=126
G.PIC_FOOT=G.PIC_TOP+G.L.pv
G.ORIG_S=80
G.BRUSHES={{d=1},{d=2},{d=3},{d=5},{d=7},{d=3,round=true},{d=5,round=true},{d=7,round=true}}G.TOOLS={"brush","rubber","fill"}G.TOOL_WORDS={brush="Brush",rubber="Rubber",fill="Fill"}G.GREY=0.1
G.BRUSH_STORE="teBrush"G.BRUSH_DEFAULT={size=3,rgb=0xE03030,rgb2=0xFFFFFF}G.S=G.S or{open=false}
local function ak(text)
local rows=RT().rows()
local out,br={},{}for dl in string.gmatch(text or"","%d+")do
local r=rows[tonumber(dl)]
local a4=r~=nil and RT().leader(r)or nil
if a4~=nil and not br[a4.i]then
br[a4.i]=true
out[#out+1]=a4
end
end
return out,br
end
function G.level_here()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local lvl=np~=nil and np.currLevelNum or nil
for i,L in ipairs((OF.texlist or{}).LEVELS or{})do
if _G[L.level]~=nil and _G[L.level]==lvl then return i,L end
end
return nil
end
local aD,al={},{}
local function bs(cmd,op)if op==(G_SETTIMG or 0xFD)and cmd~=nil then
local n=RT().name_of(opt("gfx_get_texture",nil,cmd))if n~=nil then al[n]=true end
end
return false
end
function G.scan_start()aD,al={},{}
local q={}
local ts=OF.texscroll
local m=gMarioStates[0]
local root=m~=nil and m.area~=nil and m.area.root~=nil and m.area.root.node or nil
if ts~=nil and ts.queue_lists~=nil then
if root~=nil then ts.queue_lists(root.children,q,4000)end
local first,after=rawget(_G,"obj_get_first"),rawget(_G,"obj_get_next")for _,name in ipairs(ts.OBJECT_LISTS or{})do
local list=rawget(_G,name)if type(list)=="number"and first~=nil then
local o,guard=first(list),0
while o~=nil and guard<1024 do
guard=guard+1
local shared=o.header~=nil and o.header.gfx~=nil and o.header.gfx.sharedChild or nil
if shared~=nil and not aD[shared]then
aD[shared]=true
ts.queue_lists(shared,q,600)end
o=after(o)end
end
end
end
G.scanQueue,G.scanAt=q,1
end
function G.scan_step(lists)
local q=G.scanQueue
if q==nil or gfx_parse==nil then return true end
for _=1,lists or 60 do
local dm=q[G.scanAt]if dm==nil then
G.scanQueue=nil
return true
end
G.scanAt=G.scanAt+1
pcall(gfx_parse,dm,bs)end
return false
end
function G.list()
local S=G.S
if S.tab==1 then
local _,L=G.level_here()
local out,b0=ak(L~=nil and L.rows or"")
local _,b1=RT().rows()
local aQ={}for name in pairs(al)do
local r=b1[name]
local a5=r~=nil and RT().leader(r)or nil
if a5~=nil and not b0[a5.i]then
b0[a5.i]=true
aQ[#aQ+1]=a5
end
end
table.sort(aQ,function(a,b)return a.i<b.i end)
local first,rest={},{}for _,r in ipairs(out)do
local on=false
for _,b2 in ipairs(RT().members(r))do if al[b2.name]then on=true end end
if on then first[#first+1]=r else rest[#rest+1]=r end
end
for _,r in ipairs(aQ)do first[#first+1]=r end
for _,r in ipairs(rest)do first[#first+1]=r end
return first
elseif S.tab==2 then
if S.level==nil then return nil end
local L=OF.texlist.LEVELS[S.level]return(ak(L~=nil and L.rows or""))elseif S.tab==G.TAB_CHANGED then
local out={}
local have=R().have
local keep=S.swap~=nil and S.swap.item or S.item
for _,r in ipairs(R().items())do
if have[r.i]~=nil or r==keep then out[#out+1]=r end
end
S.changedAt=R().changed
return out
elseif S.tab==G.TAB_SEARCH then
return G.search(S.query)end
return R().items()end
function G.refresh_keep()
local S=G.S
local at=S.swap~=nil and S.swap.at or S.sel
local was=S.list~=nil and S.list[at]or nil
G.refresh()if was==nil or S.list==nil then return end
for i,r in ipairs(S.list)do
if r==was then
if S.swap~=nil then S.swap.at=i else S.sel=i end
return
end
end
if S.swap~=nil then S.swap.at=X(1,min(S.swap.at,#S.list))end
end
local bg=nil
function G.haystack()if bg~=nil then return bg end
bg={}for _,r in ipairs(R().items())do
bg[r]=string.lower(r.label.." "..r.name.." "..(r.folder or"").." "..(r.group or""))end
return bg
end
function G.search(cw)
local out={}
local aR={}for w in string.gmatch(string.lower(cw or""),"%S+")do aR[#aR+1]=(string.gsub(w,"_"," "))end
if#aR==0 then return out end
local H=G.haystack()for _,r in ipairs(R().items())do
local text,ok=H[r],true
for _,w in ipairs(aR)do
if string.find(text,w,1,true)==nil then ok=false break end
end
if ok then out[#out+1]=r end
end
return out
end
function G.query_moved()
local S=G.S
G.commit(true)S.first=0
G.refresh()if S.swap~=nil then
S.swap.at,S.view=1,nil
else
G.pick(1)end
end
function G.type_key(k)
local S=G.S
local q=S.query or""if k=="<"then q=string.sub(q,1,#q-1)elseif k=="clear"then q=""elseif k=="_"then if q~=""and string.sub(q,-1)~=" "then q=q.." "end
elseif#q<24 then q=q..string.lower(k)end
if q==(S.query or"")then N("denied")return end
S.query=q
G.query_moved()N("move")end
function G.wants_chat()return G.S~=nil and G.S.open==true end
function G.find_chat(dn)
local S=G.S
local q=string.gsub(string.gsub(tostring(dn or""),"^%s+",""),"%s+$","")if S.focusAt=="paint"then G.paint_end()end
if S.focusAt=="choice"then G.choice_back()end
if S.tab~=G.TAB_SEARCH then
G.commit(true)if S.swap==nil then G.file_place()end
S.tab,S.level=G.TAB_SEARCH,nil
end
if S.focusAt=="keys"then S.focusAt=S.keysFrom or"grid"end
if S.focusAt~="swap"then S.focusAt="grid"end
S.query=string.lower(q)G.query_moved()
local n=S.list~=nil and#S.list or 0
if q==""then OF.notify.show("Search cleared","info",3)else OF.notify.show(OF.lang.fill("Search: @ - @",q,tostring(n)),n>0 and"info"or"warn",4)end
return true
end
function G.refresh()
local S=G.S
S.list=G.list()if S.list~=nil then S.sel=X(1,min(S.sel or 1,#S.list))end
end
G.places={}
function G.file_place()
local S=G.S
if S==nil or S.tab==nil then return end
local r=S.list~=nil and S.list[S.sel]or nil
G.places[S.tab]={tex=r~=nil and r.i or nil,sel=S.sel,first=S.first,level=S.level,lsel=S.lsel}G.places.tab=S.tab
G.places.query=S.query
end
function G.place_back()
local S=G.S
local at=G.places[S.tab]if at==nil then return false end
if S.tab==2 and at.level~=nil and OF.texlist.LEVELS[at.level]~=nil then
S.level,S.lsel=at.level,at.lsel or at.level
G.refresh()end
if S.list==nil or#S.list==0 then return true end
local cL=nil
if at.tex~=nil then
for i,r in ipairs(S.list)do if r.i==at.tex then cL=i break end end
end
S.sel=X(1,min(cL or at.sel or 1,#S.list))S.first=X(0,at.first or 0)return true
end
function G.open()if not R().may()then return false,"Your rank cannot do that."end
local size,dp,cX=G.brush_load()
local S={open=true,tab=G.places.tab or 1,sel=1,first=0,focusAt="grid",prow=1,chip=1,level=nil,lsel=1,size=size,brush=dp,brush2=cX,tool="brush",undo={},redo={},pfirst=0}S.query=G.places.query
G.S=S
if S.tab==1 then G.scan_start()end
G.refresh()G.place_back()
local dY=OF.panel
S.menu=dY~=nil and dY.open==true
if S.menu and type(dY.close)=="function"then dY.close()end
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("texedit",true)end
S.mouseWas=opt("djui_hud_get_mouse_buttons_down",0)or 0
S.latch=true
N("open")G.pick(S.sel)return true
end
function G.brush_load()
local text=OF.util.asks(OF.util,"stored")and OF.util.stored(G.BRUSH_STORE,"")or""text=type(text)=="string"and text or""
local size,cM,b3=string.match(text,"^(%d+) (%x%x%x%x%x%x) (%x%x%x%x%x%x)$")if size==nil then size,cM=string.match(text,"^(%d+) (%x%x%x%x%x%x)$")end
size=tonumber(size)
local D=G.BRUSH_DEFAULT
if size==nil or G.BRUSHES[size]==nil then return D.size,D.rgb,D.rgb2 end
return size,tonumber(cM,16),b3~=nil and tonumber(b3,16)or D.rgb2
end
function G.brush_save()
local S=G.S
if S==nil or S.size==nil or S.brush==nil then return end
local text=string.format("%.0f %06X %06X",S.size,S.brush,S.brush2 or G.BRUSH_DEFAULT.rgb2)if text==S.brushSaved then return end
local had=S.brushSaved==nil and OF.util.asks(OF.util,"stored")and OF.util.stored(G.BRUSH_STORE,"")or nil
S.brushSaved=text
if had==text then return end
if OF.util.asks(OF.util,"store")then OF.util.store(G.BRUSH_STORE,text)end
end
function G.close()
local S=G.S
G.commit(true)if S.swap==nil then G.file_place()end
if S.focusAt=="paint"then G.paint_end()end
G.brush_save()S.open=false
S.peek=false
R().peek=false
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("texedit",false)end
if OF.util.asks(OF.input,"hold_dpad")then OF.input.hold_dpad("texedit",false)end
S.reopen=S.menu
N("back")end
local function aa(cN)if cN==nil then return{mode=0}end
local c={}for k,v in pairs(cN)do c[k]=v end
return c
end
function G.pick(i)
local S=G.S
local r=S.list~=nil and S.list[i]or nil
S.hist=S.hist or{}if S.item~=nil and S.undo~=nil then S.hist[S.item.i]={undo=S.undo,redo=S.redo or{}}end
local h=r~=nil and S.hist[r.i]or nil
S.sel=i
S.item=r
S.draft=r~=nil and aa(R().edit_of(r.i))or nil
S.draftAt,S.sent=nil,nil
S.undo,S.redo,S.markOpen=h~=nil and h.undo or{},h~=nil and h.redo or{},nil
S.view=nil
S.chip=1
S.dropArm=nil
end
function G.peek(on)
local S=G.S
on=on==true
if(S.peek==true)==on then return end
S.peek=on
R().peek=on
S.view=nil
end
function G.touch(cy)
local S=G.S
S.draftAt=now()S.draftPaint=cy==true
S.view=nil
end
function G.commit(force)
local S=G.S
if S==nil or S.draftAt==nil or S.item==nil then return end
local wait=S.draftPaint and G.PAINT_COMMIT_AFTER or G.COMMIT_AFTER
if not force and(now()-S.draftAt<wait or S.drag~=nil or S.stroke)then return end
S.draftAt=nil
S.markOpen=nil
local ok,why=R().set(S.item.i,S.draft)if not ok then OF.util.report(false,why)end
end
function G.view()
local S=G.S
if S.view~=nil then return S.view end
local r=S.item
if r==nil then return nil end
local aG=S.draft or{mode=0}if S.layerT~=nil then aG.layer=G.layer_string()end
local aS=G.swap_hover()if aS~=nil then
aG=aa(aG)aG.src=aS.name~=r.name and aS.name or nil
aG.copy,aG.copyKey=nil,nil
local b4=S.swap.edited and"all"or nil
if S.swap.taking~=nil and S.choice~=nil and S.choice.items[S.choice.at]~=nil then
b4=S.choice.items[S.choice.at].id
end
if aG.src~=nil and b4~=nil then aG.copy=R().take_copy(aS,b4)end
end
local bytes,w,h=R().picture(r,aG)if bytes==nil then return nil end
S.view={bytes=bytes,w=w,h=h}return S.view
end
function G.paint_begin()
local S=G.S
local r=S.item
if r==nil or not R().paintable(r)then return false,"A sky takes colour changes only."end
local o=RT().original(r.name)if o==nil then return false,"This texture cannot be read."end
S.focusAt="paint"S.pw,S.ph=o.w,o.h
S.layerT={}
local d=S.draft
for k=1,o.w*o.h do S.layerT[k]=0 end
if d.layer~=nil and d.w==o.w and d.h2==o.h then
for k=1,o.w*o.h do S.layerT[k]=string.unpack("<I2",d.layer,(k-1)*2+1)end
end
S.cx,S.cy=o.w//2,o.h//2
S.fx,S.fy=S.cx+0.5,S.cy+0.5
S.undo,S.redo=S.undo or{},S.redo or{}S.markOpen=nil
S.view=nil
S.latch,S.mlatch=true,true
S.tool=S.tool or"brush"return true
end
function G.layer_string()
local S=G.S
local parts={}for k=1,#S.layerT do parts[k]=string.pack("<I2",S.layerT[k])end
return table.concat(parts)end
function G.paint_end()
local S=G.S
if S.stroke then G.stroke_end()end
S.focusAt="panel"if S.layerT~=nil then
S.draft.layer,S.draft.w,S.draft.h2=G.layer_string(),S.pw,S.ph
if not string.find(S.draft.layer,"[^%z]")then S.draft.layer,S.draft.w,S.draft.h2=nil,nil,nil end
end
S.layerT=nil
S.view=nil
G.commit(true)G.brush_save()end
local function snapshot()
local S=G.S
local c=aa(S.draft)if S.layerT~=nil then
local bC=G.layer_string()if string.find(bC,"[^%z]")then c.layer,c.w,c.h2=bC,S.pw,S.ph
else c.layer,c.w,c.h2=nil,nil,nil end
end
return c
end
G.snapshot=snapshot
function G.mark(kind,cY)
local S=G.S
if S.draft==nil then return end
if kind=="slider"and S.markOpen then return end
S.undo=S.undo or{}S.redoWas=S.redo
S.undo[#S.undo+1]={rec=snapshot(),many=cY}if#S.undo>G.UNDO_MOST then table.remove(S.undo,1)end
S.redo={}S.markOpen=kind=="slider"end
function G.unmark()
local S=G.S
table.remove(S.undo)if S.redoWas~=nil then S.redo=S.redoWas end
S.redoWas=nil
end
local function aA()
local S=G.S
if S.layerT==nil then return end
local d=S.draft
local same=d.layer~=nil and d.w==S.pw and d.h2==S.ph
for k=1,S.pw*S.ph do S.layerT[k]=same and string.unpack("<I2",d.layer,(k-1)*2+1)or 0 end
end
function G.step_back(from,to)
local S=G.S
local e=from~=nil and table.remove(from)or nil
if e==nil or S.item==nil then N("denied")return false end
local here={rec=snapshot()}if e.many~=nil then
local b5={}for _,m in ipairs(e.many)do
local had=R().edit_of(m.item)b5[#b5+1]={item=m.item,rec=had~=nil and aa(had)or nil}end
here.many=b5
local ok,why=R().set_many(e.many)if not ok then OF.util.report(false,why)end
end
to[#to+1]=here
local was=R().encode(here.rec)S.draft=aa(e.rec)aA()S.markOpen,S.redoWas=nil,nil
S.view=nil
if R().encode(S.draft)~=was then G.touch(S.layerT~=nil)end
return true
end
function G.undo()
local S=G.S
if G.step_back(S.undo,S.redo or{})then N("back")end
end
function G.redo()
local S=G.S
S.redo=S.redo or{}if G.step_back(S.redo,S.undo)then N("choose")end
end
function G.sync_draft_layer()
local S=G.S
S.draft.layer,S.draft.w,S.draft.h2=G.layer_string(),S.pw,S.ph
if not string.find(S.draft.layer,"[^%z]")then S.draft.layer,S.draft.w,S.draft.h2=nil,nil,nil end
G.touch(true)end
function G.footprint(b,d3,d4,w,h,each)
local d=b.d
local x0,cZ=d3-(d-1)//2,d4-(d-1)//2
local cO,dq=d/2,0.8*(d/2)^2
for y=cZ,cZ+d-1 do
for x=x0,x0+d-1 do
local inside=not b.round or d<=2 or((x-x0+0.5-cO)^2+(y-cZ+0.5-cO)^2<=dq)if inside and x>=0 and y>=0 and x<w and y<h then each(x,y)end
end
end
end
function G.dab(d5,d6)
local S=G.S
local b=G.BRUSHES[S.size]or G.BRUSHES[1]
local v=S.tool=="rubber"and 0 or R().pack5551((S.brush>>16)&0xFF,(S.brush>>8)&0xFF,S.brush&0xFF)
local changed=false
G.footprint(b,d5,d6,S.pw,S.ph,function(x,y)
local k=y*S.pw+x+1
if S.layerT[k]~=v then
S.layerT[k]=v
changed=true
end
end)if changed then G.sync_draft_layer()end
return changed
end
function G.shown_at(x,y)
local v=G.view()if v==nil then return 0,0,0 end
local i=(y*v.w+x)*4+1
local r,g,b=string.byte(v.bytes,i,i+2)return r or 0,g or 0,b or 0
end
function G.fill(dr,dt)
local S=G.S
local tr,tg,tb=G.shown_at(dr,dt)
local v=S.tool=="rubber"and 0 or R().pack5551((S.brush>>16)&0xFF,(S.brush>>8)&0xFF,S.brush&0xFF)
local b6,ah={},{dt*S.pw+dr}
local n=0
while#ah>0 and n<S.pw*S.ph do
local k=table.remove(ah)if not b6[k]then
b6[k]=true
local x,y=k%S.pw,k//S.pw
local r,g,b=G.shown_at(x,y)if math.abs(r-tr)+math.abs(g-tg)+math.abs(b-tb)<=12 then
S.layerT[k+1]=v
n=n+1
if x>0 then ah[#ah+1]=k-1 end
if x<S.pw-1 then ah[#ah+1]=k+1 end
if y>0 then ah[#ah+1]=k-S.pw end
if y<S.ph-1 then ah[#ah+1]=k+S.pw end
end
end
end
G.sync_draft_layer()end
function G.pick_brush()
local S=G.S
local du=OF.cwheel
if du==nil then return end
local c=S.brush
du.open_screen({kind="wheel",rowFace=true,rgb={(c>>16)&0xFF,(c>>8)&0xFF,c&0xFF},title=OF.lang.t("BRUSH COLOUR"),keep=function(r,g,b)S.brush=(r<<16)|(g<<8)|b
if S.tool=="rubber"then S.tool="brush"end
end})end
G.ROWS={{id="hue",kind="slider",name="Hue",from=-180,to=180,step=5},{id="sat",kind="slider",name="Saturation",from=-100,to=100,step=5},{id="val",kind="slider",name="Brightness",from=-100,to=100,step=5},{id="colour",kind="button",name="Turn it to a colour..."},{id="k",kind="slider",name="Colour strength",from=0,to=100,step=5},{id="paint",kind="button",name="Paint on it..."},{id="swap",kind="button",name="Draws as..."},{id="clip",kind="button",name="Copy / paste..."},{id="family",kind="button",name="Same on its family..."},{id="reset",kind="button",name="Back to the game's own"},{id="keep",kind="button",name="Keep this as a preset"},{id="presets",kind="chips",name="Presets"},}
function G.value(id)
local d=G.S.draft or{}if id=="hue"then return d.mode==1 and(d.h or 0)or 0 end
if id=="sat"then return d.mode==1 and(d.s or 0)or 0 end
if id=="val"then return d.mode==1 and(d.v or 0)or 0 end
if id=="k"then return d.mode==2 and(d.k or 100)or 0 end
return 0
end
function G.set_value(id,v)
local S=G.S
local d=S.draft
if d==nil then return end
local row
for _,r in ipairs(G.ROWS)do if r.id==id then row=r end end
v=X(row.from,min(row.to,floor(v/row.step+0.5)*row.step))if id=="k"then
if d.mode~=2 then return end
if d.k==v then return end
G.mark("slider")d.k=v
else
local field=id=="hue"and"h"or(id=="sat"and"s"or"v")if d.mode==1 and d[field]==v then return end
G.mark("slider")if d.mode~=1 then d.mode,d.h,d.s,d.v,d.rgb,d.k=1,0,0,0,nil,nil end
d[field]=v
end
G.touch(false)end
function G.press(id)
local S=G.S
if S.item==nil then return end
if id=="colour"then
local d7=OF.cwheel
local d=S.draft
local c=d.mode==2 and d.rgb or 0x40A0E0
d7.open_screen({kind="wheel",rowFace=true,rgb={(c>>16)&0xFF,(c>>8)&0xFF,c&0xFF},title=OF.lang.t("TURN IT TO"),keep=function(r,g,b)if S.draft~=d then return end
G.mark("colour")d.mode,d.rgb,d.k,d.h,d.s,d.v=2,(r<<16)|(g<<8)|b,d.mode==2 and d.k or 100,nil,nil,nil
G.touch(false)end,reset=function()if S.draft~=d then return end
G.mark("colour")d.mode,d.rgb,d.k=0,nil,nil
G.touch(false)end})elseif id=="paint"then
local ok,why=G.paint_begin()if not ok then OF.util.report(false,why)N("denied")else N("choose")end
elseif id=="swap"then
local ok,why=G.swap_begin()if not ok then OF.util.report(false,why)N("denied")else N("choose")end
elseif id=="reset"then
G.commit(true)G.reset_begin()elseif id=="clip"then
G.commit(true)G.clip_begin()elseif id=="family"then
G.commit(true)G.family_begin()elseif id=="keep"then
local ok,why=R().keep(S.item.i,S.draft)if not ok then OF.util.report(false,why)N("denied")else OF.notify.show("Kept as a preset","good",3)N("choose")end
end
end
local bh={}
function G.colourfulness(r)if r==nil then return 1 end
local had=bh[r.name]if had~=nil then return had end
local o=RT().original(r.name)if o==nil then return 1 end
local b7,n=0,0
for i=1,#o.px,16 do
local dv,dA,dB,d8=string.byte(o.px,i,i+3)if d8>128 then
local hi,lo=X(dv,dA,dB),min(dv,dA,dB)b7=b7+(hi>0 and(hi-lo)/hi or 0)n=n+1
end
end
local v=n>0 and b7/n or 1
bh[r.name]=v
return v
end
function G.apply_preset(k)
local S=G.S
if S.item==nil then return end
local list=R().presets_of(S.item.i)
local p=list[k]if p==nil then N("denied")return end
local ok,cP=pcall(R().decode,p.bytes)if not ok or cP==nil then return end
G.mark("preset")S.draft=cP
S.draftAt=nil
S.view=nil
local c_,why=R().apply_preset(S.item.i,k)if not c_ then OF.util.report(false,why)else N("choose")end
end
function G.drop_key(k)
local S=G.S
return"tepreset\31"..tostring(S.item~=nil and S.item.i or 0).."\31"..tostring(k)end
function G.drop_preset(k)
local S=G.S
if S.item==nil then return end
local list=R().presets_of(S.item.i)if list[k]==nil then N("denied")return end
local dC,go=OF.hud.confirm_press(S.dropArm,G.drop_key(k),now())S.dropArm=dC
if not go then return end
local ok,why=R().drop(S.item.i,k)if not ok then OF.util.report(false,why)N("denied")return end
S.chip=X(1,min(S.chip or 1,#R().presets_of(S.item.i)))
OF.notify.show("Preset deleted","good",3)end
function G.drop_left(k)if G.S.item==nil then return 0 end
return OF.hud.confirm_left(G.S.dropArm,G.drop_key(k),now())end
function G.drop_armed(k)return G.drop_left(k)>0 end
function G.swap_begin()
local S=G.S
local r=S.item
if r==nil then return false,"No such texture."end
G.commit(true)S.swap={item=r,tab=S.tab,level=S.level,sel=S.sel,first=S.first,list=S.list,at=S.sel}
local dD=S.draft~=nil and S.draft.src or r.name
for i,x in ipairs(S.list or{})do if x.name==dD then S.swap.at=i end end
S.focusAt="swap"S.view=nil
S.latch,S.mlatch=true,true
return true
end
function G.row_named(name)if name==nil then return nil end
local _,b8=RT().rows()return b8[name]end
function G.swap_hover()
local S=G.S
if S.swap==nil or(S.tab==2 and S.level==nil)or S.list==nil then return nil end
return S.list[S.swap.at]end
function G.swap_end(take,edited)
local S=G.S
local b9=S.swap
if b9==nil then return end
local bD=edited==true and"all"or(type(edited)=="string"and edited or nil)if bD==nil and take~=nil and take.name~=b9.item.name and R().takes_of(take).all then
G.take_begin(take)return
end
local copy=nil
if take~=nil and bD~=nil and bD~="image"and take.name~=b9.item.name then
copy=R().take_copy(take,bD)if copy==nil then
OF.util.report(false,"That texture has no edit here: A takes it as the game draws it.")N("denied")return
end
end
S.choice=nil
S.swap=nil
S.tab,S.level,S.sel,S.first,S.list,S.item=b9.tab,b9.level,b9.sel,b9.first,b9.list,b9.item
S.focusAt="panel"S.view=nil
S.latch,S.mlatch=true,true
if take==nil then N("back")return end
local src=take.name~=b9.item.name and take.name or nil
if src~=nil then
local ok,why=R().swap_ok(b9.item,take)if not ok then OF.util.report(false,why)N("denied")return end
end
local key=copy~=nil and RT().hash(R().encode(copy))or nil
if(S.draft.src or false)==(src or false)and(S.draft.copyKey or false)==(key or false)then N("back")return end
G.mark("swap")S.draft.src,S.draft.copy,S.draft.copyKey=src,src~=nil and copy or nil,src~=nil and key or nil
G.touch(false)N("choose")end
function G.choice_open(title,items,at,back)
local S=G.S
local first=nil
for i,it in ipairs(items)do if it.on and first==nil then first=i end end
if first==nil then return false end
if at==nil or items[at]==nil or not items[at].on then at=first end
S.choice={title=title,items=items,at=at,back=back,from=S.focusAt}S.focusAt="choice"S.view=nil
S.latch,S.mlatch=true,true
return true
end
function G.choice_take(k)
local S=G.S
local d9=S.choice
if d9==nil then return end
local it=d9.items[k or d9.at]if it==nil or not it.on then N("denied")return end
S.choice=nil
S.view=nil
S.latch,S.mlatch=true,true
it.run()end
function G.choice_back()
local S=G.S
local dZ=S.choice
if dZ==nil then return end
S.choice=nil
S.view=nil
S.latch,S.mlatch=true,true
if dZ.back~=nil then dZ.back()else S.focusAt=dZ.from or"panel"end
N("back")end
function G.choice_move(step)
local dj=G.S.choice
if dj==nil or step==0 then return end
local k=dj.at
repeat
k=k+step
until dj.items[k]==nil or dj.items[k].on
if dj.items[k]~=nil then
dj.at=k
G.S.view=nil
N("move")end
end
G.TAKE_NAMES={image="Its picture only",colour="Its picture and its colour",paint="Its picture and its paint",all="Everything of it",}
function G.take_begin(take)
local S=G.S
local offers=R().takes_of(take)
local items={}for _,bE in ipairs(R().TAKES)do
items[#items+1]={id=bE,name=G.TAKE_NAMES[bE],on=offers[bE]==true,run=function()S.focusAt="swap"G.swap_end(take,bE)end}end
S.swap.taking=take
G.choice_open(OF.lang.fill("Take from @:",OF.lang.t(take.label)),items,1,function()S.swap.taking=nil
S.focusAt="swap"end)end
G.OFF_NAMES={all="All of it",colour="The colour only",paint="The paint only",swap="The swap only"}
function G.reset_offers()
local S=G.S
local bi,bF,ca=R().layers(S.draft)
local n=(bi and 1 or 0)+(bF and 1 or 0)+(ca and 1 or 0)return{all=n>0,colour=bi,paint=bF,swap=ca},n
end
function G.reset_take(what)
local S=G.S
if S.item==nil then return end
local before=S.draft
local after=R().strip(before,what)G.mark("reset")S.lastOff={item=S.item.i,rec=aa(before)}S.draft=after~=nil and after or{mode=0}S.draftAt=nil
S.view=nil
local ok,why=R().set(S.item.i,after)if not ok then OF.util.report(false,why)else N("back")end
end
function G.reset_back_on()
local S=G.S
local ea=S.lastOff
if ea==nil or S.item==nil or ea.item~=S.item.i then return end
S.lastOff=nil
G.mark("reset")S.draft=aa(ea.rec)S.draftAt=nil
S.view=nil
local ok,why=R().set(S.item.i,S.draft)if not ok then OF.util.report(false,why)else N("choose")end
end
function G.reset_begin()
local S=G.S
local offers,n=G.reset_offers()
local aZ=S.lastOff~=nil and S.lastOff.item==S.item.i
if n<=1 and not aZ then G.reset_take("all")return end
local items={}for _,what in ipairs({"all","colour","paint","swap"})do
if offers[what]then
items[#items+1]={id=what,name=G.OFF_NAMES[what],on=true,run=function()S.focusAt="panel"G.reset_take(what)end}end
end
if aZ then
items[#items+1]={id="undo",name="Put back what came off",on=true,run=function()S.focusAt="panel"G.reset_back_on()end}end
G.choice_open(OF.lang.t("Back to the game's own:"),items,1,nil)N("choose")end
G.PASTE_NAMES={all="Paste all of it",colour="Paste the colour only",paint="Paste the paint only",swap="Paste the swap only"}G.clip=G.clip or nil
function G.copy()
local S=G.S
if S.item==nil or S.draft==nil then return false end
local cQ=snapshot()if R().empty(cQ)then OF.util.report(false,"Nothing to copy yet.")N("denied")return false end
G.clip={rec=cQ,label=S.item.label,name=S.item.name}
OF.notify.show(OF.lang.fill("Copied: @",OF.lang.t(S.item.label)),"good",3)N("choose")return true
end
function G.paste_offers(r)
local C0=G.clip
if C0==nil or r==nil then return{}end
local cb,a6,bt=R().layers(C0.rec)
local _,cc=RT().rows()
local s=bt and cc[C0.rec.src]or nil
bt=s~=nil and RT().leader(s)~=RT().leader(r)a6=a6 and R().paintable(r)return{all=true,colour=cb,paint=a6,swap=bt}end
function G.paste(what)
local S=G.S
if S.item==nil or G.clip==nil then N("denied")return false end
local after=R().graft(S.item,snapshot(),G.clip.rec,what)if S.focusAt=="paint"then G.paint_end()end
G.mark("paste")S.draft=after~=nil and after or{mode=0}S.draftAt=nil
S.view=nil
local ok,why=R().set(S.item.i,after)if not ok then OF.util.report(false,why)N("denied")return false end
N("choose")return true
end
function G.clip_begin()
local S=G.S
if S.item==nil then return end
local items={{id="copy",name="Copy this edit",on=not R().empty(S.draft),run=function()S.focusAt="panel"G.copy()end}}
local offers=G.paste_offers(S.item)for _,what in ipairs({"all","colour","paint","swap"})do
items[#items+1]={id="paste-"..what,name=G.PASTE_NAMES[what],on=offers[what]==true,run=function()S.focusAt="panel"G.paste(what)end}end
local title=G.clip~=nil and OF.lang.fill("Copied: @",OF.lang.t(G.clip.label))or OF.lang.t("Nothing copied yet")if not G.choice_open(title,items,G.clip~=nil and 2 or 1,nil)then
OF.util.report(false,"Nothing to copy yet.")N("denied")return
end
N("choose")end
G.FAMILY_NAMES={all="All of it",colour="The colour only",paint="The paint only",swap="The swap only"}
local cd={}
function G.family_count(r)if r==nil then return 0 end
local n=cd[r]if n==nil then
n=#R().family(r)cd[r]=n
end
return n
end
function G.family_name(r)
local f=r~=nil and r.folder or""return(string.gsub(string.match(f,"([^/]+)$")or f,"_"," "))end
function G.family_apply(what)
local S=G.S
if S.item==nil then return false end
local from=snapshot()
local list,was={},{}for _,t in ipairs(R().family(S.item))do
local had=R().edit_of(t.i)
local after=R().graft(t,had,from,what)if R().encode(after)~=R().encode(had)then
list[#list+1]={item=t.i,rec=after}was[#was+1]={item=t.i,rec=had~=nil and aa(had)or nil}end
end
if#list==0 then OF.util.report(false,"They all look like this already.")N("denied")return false end
local ok,why=R().set_many(list)if not ok then OF.util.report(false,why)N("denied")return false end
G.mark("family",was)
OF.notify.show(OF.lang.fill("The same on @ textures",tostring(#list)),"good",3)N("choose")return true
end
function G.family_begin()
local S=G.S
if S.item==nil then return end
local n=#R().family(S.item)
local bj,bG,ce=R().layers(S.draft)if n==0 then OF.util.report(false,"This texture has no family here.")N("denied")return end
local on={all=bj or bG or ce,colour=bj,paint=bG,swap=ce}
local items={}for _,what in ipairs({"all","colour","paint","swap"})do
items[#items+1]={id=what,name=G.FAMILY_NAMES[what],on=on[what]==true,run=function()S.focusAt="panel"G.family_apply(what)end}end
if not G.choice_open(OF.lang.fill("On all @ of @:",tostring(n),G.family_name(S.item)),items,1,nil)then
OF.util.report(false,"Nothing to put on them yet.")N("denied")return
end
N("choose")end
function G.choice_input(m,aT,cR,dE,bk,key)
local S=G.S
local dF=S.choice
if dF==nil then S.focusAt="panel"return end
local c=m.controller
if S.mouseMoved and S.at~=nil then
for _,r in ipairs(S.rects or{})do
if r.choice~=nil and r.choice~=dF.at and dF.items[r.choice]~=nil and dF.items[r.choice].on
and S.at[1]>=r.x and S.at[1]<=r.x+r.w and S.at[2]>=r.y and S.at[2]<=r.y+r.h then
dF.at,S.view=r.choice,nil
end
end
end
if has(dE,ai)and S.at~=nil then
for _,r in ipairs(S.rects or{})do
if r.choice~=nil and S.at[1]>=r.x and S.at[1]<=r.x+r.w and S.at[2]>=r.y and S.at[2]<=r.y+r.h then
G.choice_take(r.choice)return
end
end
end
local step=(cR(D_JPAD or 0x0400)and 1 or 0)-(cR(U_JPAD or 0x0800)and 1 or 0)
local dG=c.stickY or 0
if math.abs(dG)>48 then
S.stickV=(S.stickV or 0)+1
if S.stickV%6==1 then step=dG>0 and-1 or 1 end
else
S.stickV=0
end
if bk~=0 then step=bk>0 and-1 or 1 end
G.choice_move(step)if aT(A_BUTTON)and not S.latch then
G.choice_take()elseif(aT(B_BUTTON)and not key)or aT(Z_TRIG)or has(dE,aj)or aT(START_BUTTON)then
G.choice_back()end
end
local function ao()return floor(opt("djui_hud_get_mouse_buttons_down",0)or 0)end
function G.move_grid(dx,dy,cz)
local S=G.S
local L=G.L
if not cz and dy<0 and S.tab==G.TAB_SEARCH then
local at=S.swap~=nil and S.swap.at or S.sel
if S.list==nil or#S.list==0 or(at-1)//L.cols==0 then
G.keys_enter()return
end
end
if S.tab==2 and S.level==nil then
local n=#OF.texlist.LEVELS
S.lsel=X(1,min(n,S.lsel+dx+dy*L.lcols))N("move")return
end
local n=S.list~=nil and#S.list or 0
if n==0 then return end
if S.swap~=nil then
local to=X(1,min(n,S.swap.at+dx+dy*L.cols))if to~=S.swap.at then S.swap.at,S.view=to,nil N("move")end
return
end
local to=X(1,min(n,S.sel+dx+dy*L.cols))if to~=S.sel then
G.commit(true)G.pick(to)N("move")end
end
function G.tab(step)
local S=G.S
G.commit(true)if S.swap==nil then G.file_place()end
S.tab=(S.tab-1+step)%#G.TABS+1
if S.tab==1 then G.scan_start()end
S.first=0
if S.swap~=nil then
S.level=nil
S.swap.at,S.view=1,nil
S.list=nil
if S.focusAt=="keys"then S.focusAt="swap"end
G.refresh()if S.tab==G.TAB_SEARCH and(S.query or"")==""then G.keys_enter()end
N("move")return
end
S.sel,S.focusAt=1,"grid"S.level=nil
G.refresh()G.place_back()G.pick(S.sel)if S.tab==G.TAB_SEARCH and(S.query or"")==""then G.keys_enter()end
N("move")end
function G.keys_enter()
local S=G.S
if S.focusAt~="keys"then S.keysFrom=S.swap~=nil and"swap"or"grid"end
S.focusAt="keys"S.key=S.key or 1
S.latch,S.mlatch=true,true
end
function G.keys_input(m,ap,cf,dH,dI,key)
local S=G.S
local c=m.controller
if has(dH,ai)and S.at~=nil then
for _,r in ipairs(S.rects or{})do
if S.at[1]>=r.x and S.at[1]<=r.x+r.w and S.at[2]>=r.y and S.at[2]<=r.y+r.h then
if r.letter~=nil then
S.key=r.letter
G.type_key(G.KEYS[r.letter])return
end
if r.view~=nil then
if r.view~=S.tab then G.tab(r.view-S.tab)end
return
end
if r.close then G.close()return end
if r.hist~=nil then
if r.hist=="undo"then G.undo()else G.redo()end
return
end
end
end
S.focusAt=S.keysFrom or"grid"return
end
local dx=(cf(R_JPAD or 0x0100)and 1 or 0)-(cf(L_JPAD or 0x0200)and 1 or 0)
local cA,c0=c.stickX or 0,c.stickY or 0
S.stickT=(S.stickT or 0)+1
if math.abs(cA)>48 and math.abs(cA)>=math.abs(c0)and S.stickT>5 then S.stickT=0 dx=cA>0 and 1 or-1 end
local c1=cf(D_JPAD or 0x0400)or(c0<-48 and math.abs(c0)>math.abs(cA)and S.stickT>5)if dx~=0 then
local to=X(1,min(#G.KEYS,(S.key or 1)+dx))if to~=S.key then S.key=to N("move")end
end
if ap(L_TRIG)then G.tab(-1)return end
if ap(R_TRIG)then G.tab(1)return end
if ap(A_BUTTON)and not S.latch then
G.type_key(G.KEYS[S.key or 1])elseif ap(X_BUTTON)then
G.type_key("<")elseif c1 or(ap(B_BUTTON)and not key)or ap(Z_TRIG)or has(dH,aj)then
S.focusAt=S.keysFrom or"grid"S.latch=true
N("back")elseif ap(START_BUTTON)then
if S.swap~=nil then G.swap_end(nil)else G.close()end
end
end
function G.open_level(i)
local S=G.S
S.level,S.lsel=i,i
S.first=0
if S.swap~=nil then
S.swap.at,S.view=1,nil
G.refresh()N("choose")return
end
S.sel=1
G.refresh()G.pick(1)N("choose")end
function G.input(m)
local S=G.S
local c=m.controller
local a_,a7=c.buttonPressed or 0,c.buttonDown or 0
local md=ao()
local mp=0
for _,b in ipairs({ai,bf,aj})do
if has(md,b)and not has(S.mouseWas or 0,b)then mp=mp+b end
end
S.mouseWas=md
local bu=md~=0
local key=cK()
local function T(b)return not bu and has(a_,b)end
if S.latch and not has(a7,A_BUTTON)and not S.wheelShut then S.latch=false end
S.held=S.held or{}S.early=S.early or{}
local function aq(b)if not bu and has(a_,b)then
local same=S.early[b]==true
S.early[b]=nil
S.held[b]=1
return not same
end
if not has(a7,b)then
S.held[b],S.early[b]=nil,nil
return false
end
if S.held[b]==nil then
S.held[b],S.early[b]=1,true
return not bu
end
S.early[b]=nil
S.held[b]=S.held[b]+1
return S.held[b]>10 and S.held[b]%3==0
end
local ad=tonumber(opt("djui_hud_get_mouse_scroll_y",0))or 0
if S.focusAt=="paint"or S.focusAt=="swap"or S.focusAt=="choice"or S.focusAt=="keys"then G.peek(false)end
if S.tab==G.TAB_CHANGED and S.changedAt~=R().changed and S.focusAt~="paint"then G.refresh_keep()end
if S.focusAt=="keys"then
G.keys_input(m,T,aq,mp,ad,key)elseif S.focusAt=="paint"then
G.paint_input(m,T,aq,a7,md,mp,ad,key)elseif S.focusAt=="swap"then
G.swap_input(m,T,aq,md,mp,ad,key)elseif S.focusAt=="choice"then
G.choice_input(m,T,aq,mp,ad,key)else
if has(mp,ai)or(key and T(B_BUTTON)and S.at~=nil)then
G.click(S.at,has(mp,ai))end
if S.drag~=nil then
if not has(md,ai)then S.drag=nil
elseif S.at~=nil then G.drag_to(S.drag,S.at[1])end
end
if S.mouseMoved and S.at~=nil and S.item~=nil then
for _,r in ipairs(S.rects or{})do
if r.chip~=nil and S.at[1]>=r.x and S.at[1]<=r.x+r.w and S.at[2]>=r.y and S.at[2]<=r.y+r.h then
if S.chip~=r.chip then S.dropArm=nil end
S.focusAt,S.chip="panel",r.chip
for k,row in ipairs(G.ROWS)do if row.id=="presets"then S.prow=k end end
end
end
end
local bl=S.at~=nil and S.at[1]>=G.L.px-24 and S.item~=nil
and not(S.tab==2 and S.level==nil)if ad~=0 and bl and S.focusAt=="grid"then S.focusAt,S.prow="panel",S.prow or 1 end
if ad~=0 and S.focusAt~="panel"then G.move_grid(0,ad>0 and-1 or 1,true)end
if T(L_TRIG)then G.tab(-1)end
if T(R_TRIG)then G.tab(1)end
if S.item~=nil and S.focusAt~="keys"then
if T(L_CBUTTONS or 0x0002)then G.undo()elseif T(R_CBUTTONS or 0x0001)then G.redo()end
end
G.peek(S.focusAt=="grid"and not(S.tab==2 and S.level==nil)and has(a7,Y_BUTTON))if S.focusAt=="grid"then
local c2,c3=c.stickX or 0,c.stickY or 0
if aq(R_JPAD or 0x0100)then G.move_grid(1,0)end
if aq(L_JPAD or 0x0200)then G.move_grid(-1,0)end
if aq(D_JPAD or 0x0400)then G.move_grid(0,1)end
if aq(U_JPAD or 0x0800)then G.move_grid(0,-1)end
S.stickT=(S.stickT or 0)+1
if(math.abs(c2)>48 or math.abs(c3)>48)and S.stickT>6 then
S.stickT=0
if math.abs(c2)>math.abs(c3)then G.move_grid(c2>0 and 1 or-1,0)else G.move_grid(0,c3>0 and-1 or 1)end
end
if T(A_BUTTON)and not S.latch then
if S.tab==2 and S.level==nil then G.open_level(S.lsel)elseif S.item~=nil then S.focusAt,S.prow="panel",S.prow or 1 N("choose")end
elseif(T(B_BUTTON)and not key)or T(Z_TRIG)or has(mp,aj)then
if S.tab==2 and S.level~=nil then
G.commit(true)S.level=nil
S.list=nil
S.item=nil
N("back")else
G.close()end
elseif T(START_BUTTON)then
G.close()end
else
local rows=G.ROWS
local step=(aq(D_JPAD or 0x0400)and 1 or 0)-(aq(U_JPAD or 0x0800)and 1 or 0)
local cB=c.stickY or 0
if math.abs(cB)>48 and math.abs(cB)>math.abs(c.stickX or 0)then
S.stickV=(S.stickV or 0)+1
if S.stickV%6==1 then step=cB>0 and-1 or 1 end
else
S.stickV=0
end
if ad~=0 then step=ad>0 and-1 or 1 end
if step~=0 then
local to=X(1,min(#rows,S.prow+step))if to~=S.prow then S.prow=to N("move")end
end
local row=rows[S.prow]
local dir=(aq(R_JPAD or 0x0100)and 1 or 0)-(aq(L_JPAD or 0x0200)and 1 or 0)
local c4=c.stickX or 0
if math.abs(c4)>48 and math.abs(c4)>=math.abs(cB)then
S.stickT=(S.stickT or 0)+1
if S.stickT%4==1 then dir=c4>0 and 1 or-1 end
else
S.stickT=0
end
if row.kind=="slider"and dir~=0 then G.set_value(row.id,G.value(row.id)+dir*row.step)end
if row.kind=="chips"and dir~=0 then
local n=#R().presets_of(S.item~=nil and S.item.i or 0)S.chip=X(1,min(X(1,n),S.chip+dir))N("move")end
if T(A_BUTTON)and not S.latch then
if row.kind=="button"then G.press(row.id)elseif row.kind=="chips"then G.apply_preset(S.chip)end
elseif T(X_BUTTON)and row.kind=="slider"then
G.set_value(row.id,row.id=="k"and 100 or 0)elseif T(X_BUTTON)and row.kind=="chips"then
G.drop_preset(S.chip)elseif T(X_BUTTON)and row.id=="swap"and S.draft~=nil and S.draft.src~=nil then
G.mark("swap")S.draft.src,S.draft.copy,S.draft.copyKey=nil,nil,nil
G.touch(false)N("back")elseif(T(B_BUTTON)and not key)or T(Z_TRIG)or has(mp,aj)then
G.commit(true)S.focusAt="grid"N("back")elseif T(START_BUTTON)then
G.close()end
end
end
G.commit(false)S.wheelShut=nil
if OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
if OF.util.asks(OF.input,"lock_movement")then OF.input.lock_movement(m)end
if OF.util.asks(OF.input,"hold_dpad")then OF.input.hold_dpad("texedit",true)end
if OF.util.asks(OF.input,"take")then
for _,b in ipairs({A_BUTTON,B_BUTTON,X_BUTTON,Y_BUTTON,Z_TRIG,L_TRIG,R_TRIG,START_BUTTON,L_JPAD or 0x0200,R_JPAD or 0x0100,U_JPAD or 0x0800,D_JPAD or 0x0400})do
OF.input.take(m,b)end
end
end
function G.swap_input(m,am,bH,es,dJ,bn,key)
local S=G.S
local c=m.controller
local levels=S.tab==2 and S.level==nil
if S.mouseMoved and S.at~=nil then
local over=nil
for _,r in ipairs(S.rects or{})do
if r.swapTake~=nil and S.at[1]>=r.x and S.at[1]<=r.x+r.w and S.at[2]>=r.y
and S.at[2]<=r.y+r.h then over=r.swapTake end
end
if over~=S.swap.over then
S.swap.over,S.swap.edited,S.view=over,over=="edited",nil
end
end
if S.mouseMoved and S.at~=nil and not levels then
for _,r in ipairs(S.rects or{})do
if r.cell~=nil and r.cell~=S.swap.at and S.at[1]>=r.x and S.at[1]<=r.x+r.w
and S.at[2]>=r.y and S.at[2]<=r.y+r.h then
S.swap.at,S.view=r.cell,nil
end
end
end
if has(dJ,ai)and S.at~=nil then
for _,r in ipairs(S.rects or{})do
if S.at[1]>=r.x and S.at[1]<=r.x+r.w and S.at[2]>=r.y and S.at[2]<=r.y+r.h then
if r.view~=nil then if r.view~=S.tab then G.tab(r.view-S.tab)end
elseif r.close or r.swapBack then G.swap_end(nil)elseif r.swapTake~=nil then
if r.swapTake=="own"then G.swap_end(S.swap.item)else G.swap_end(G.swap_hover(),r.swapTake=="edited")end
elseif r.levelsBack then S.level,S.list=nil,nil N("back")elseif r.level~=nil then G.open_level(r.level)elseif r.letter~=nil then G.type_key(G.KEYS[r.letter])elseif r.cell~=nil and S.list~=nil then G.swap_end(S.list[r.cell])end
return
end
end
end
if bn~=0 then G.move_grid(0,bn>0 and-1 or 1,true)end
if am(L_TRIG)then G.tab(-1)end
if am(R_TRIG)then G.tab(1)end
if bH(R_JPAD or 0x0100)then G.move_grid(1,0)end
if bH(L_JPAD or 0x0200)then G.move_grid(-1,0)end
if bH(D_JPAD or 0x0400)then G.move_grid(0,1)end
if bH(U_JPAD or 0x0800)then G.move_grid(0,-1)end
local c5,c6=c.stickX or 0,c.stickY or 0
S.stickT=(S.stickT or 0)+1
if(math.abs(c5)>48 or math.abs(c6)>48)and S.stickT>6 then
S.stickT=0
if math.abs(c5)>math.abs(c6)then G.move_grid(c5>0 and 1 or-1,0)else G.move_grid(0,c6>0 and-1 or 1)end
end
if am(A_BUTTON)and not S.latch then
if levels then G.open_level(S.lsel)else G.swap_end(G.swap_hover())end
elseif am(Y_BUTTON)and not levels then
G.swap_end(G.swap_hover(),true)elseif am(X_BUTTON)then
G.swap_end(S.swap.item)elseif(am(B_BUTTON)and not key)or am(Z_TRIG)or has(dJ,aj)or am(START_BUTTON)then
if S.tab==2 and S.level~=nil then
S.level,S.list=nil,nil
N("back")else
G.swap_end(nil)end
end
end
function G.paint_input(m,ab,bI,c7,cg,c8,bo,key)
local S=G.S
local c=m.controller
local dK,dL=c.stickX or 0,c.stickY or 0
if math.abs(dK)>8 or math.abs(dL)>8 then
local k=0.006*X(S.pw,S.ph)/32
S.fx=X(0,min(S.pw-0.001,S.fx+dK*k))S.fy=X(0,min(S.ph-0.001,S.fy-dL*k))S.cx,S.cy=floor(S.fx),floor(S.fy)end
if bI(R_JPAD or 0x0100)then S.cx=min(S.pw-1,S.cx+1)S.fx=S.cx+0.5 end
if bI(L_JPAD or 0x0200)then S.cx=X(0,S.cx-1)S.fx=S.cx+0.5 end
if bI(D_JPAD or 0x0400)then S.cy=min(S.ph-1,S.cy+1)S.fy=S.cy+0.5 end
if bI(U_JPAD or 0x0800)then S.cy=X(0,S.cy-1)S.fy=S.cy+0.5 end
local ae=false
local B=S.canvasBox
if B~=nil and S.at~=nil and S.mouseMoved then
local cC,cD=floor((S.at[1]-B.x)/B.z),floor((S.at[2]-B.y)/B.z)if cC>=0 and cD>=0 and cC<S.pw and cD<S.ph then
S.cx,S.cy,S.fx,S.fy=cC,cD,cC+0.5,cD+0.5
ae=true
end
elseif B~=nil and S.at~=nil then
local dM,dN=floor((S.at[1]-B.x)/B.z),floor((S.at[2]-B.y)/B.z)ae=dM>=0 and dN>=0 and dM<S.pw and dN<S.ph
end
if has(c8,ai)and S.at~=nil and not ae then
for _,r in ipairs(S.trayRects or{})do
if S.at[1]>=r.x and S.at[1]<=r.x+r.w and S.at[2]>=r.y and S.at[2]<=r.y+r.h then
S.mlatch=true
G.tray(r.id)return
end
end
end
if S.mlatch and not has(cg,ai)and not S.wheelShut then S.mlatch=false end
if S.rlatch and not has(cg,aj)and not S.wheelShut then S.rlatch=false end
local ci=has(c7,A_BUTTON)and cg==0 and not S.latch
local cj=ae and has(cg,ai)and not S.mlatch
local a0=ae and has(cg,aj)and not S.rlatch
if S.tool=="fill"then
if(ci and ab(A_BUTTON))or(cj and has(c8,ai))then G.use_fill()end
elseif ci or cj or a0 then
if not S.stroke then
G.mark("paint")S.stroke,S.strokeDirty=true,false
end
local was=S.tool
if a0 then S.tool="rubber"end
if G.dab(S.cx,S.cy)then S.strokeDirty=true end
S.tool=was
elseif S.stroke then
G.stroke_end()end
if ae and has(c8,bf)then G.use_fill()end
if ab(X_BUTTON)then
local r,g,b=G.shown_at(S.cx,S.cy)S.brush=(r<<16)|(g<<8)|b
if S.tool~="brush"then S.tool="brush"end
N("choose")end
if ab(Y_BUTTON)then G.pick_brush()end
if ab(L_CBUTTONS or 0x0002)or ab(R_CBUTTONS or 0x0001)then G.swap_colours()end
if ab(L_TRIG)then G.step_tool(-1)end
if ab(R_TRIG)then G.step_tool(1)end
if ab(Z_TRIG)then G.undo()end
if ab(U_CBUTTONS or 0x0008)or(bo>0)then S.size=min(#G.BRUSHES,S.size+1)N("move")end
if ab(D_CBUTTONS or 0x0004)or(bo<0)then S.size=X(1,S.size-1)N("move")end
if(ab(B_BUTTON)and not key)or ab(START_BUTTON)then
G.paint_end()N("back")end
end
function G.stroke_end()
local S=G.S
S.stroke=false
if not S.strokeDirty and#S.undo>0 then G.unmark()end
S.strokeDirty=false
end
function G.use_fill()
local S=G.S
G.mark("paint")
local before=G.layer_string()G.fill(S.cx,S.cy)if G.layer_string()==before then G.unmark()end
N("choose")end
function G.swap_colours()
local S=G.S
S.brush,S.brush2=S.brush2 or G.BRUSH_DEFAULT.rgb2,S.brush
if S.tool=="rubber"then S.tool="brush"end
N("move")end
function G.step_tool(step)
local S=G.S
local at=1
for k,t in ipairs(G.TOOLS)do if t==S.tool then at=k end end
S.tool=G.TOOLS[(at-1+step)%#G.TOOLS+1]N("move")end
function G.tray(id)
local S=G.S
if id=="done"then G.paint_end()N("back")elseif id=="colour"then G.pick_brush()elseif id=="colour2"then G.swap_colours()elseif id=="brush"or id=="rubber"or id=="fill"then S.tool=id N("move")elseif id=="undo"then G.undo()elseif id=="redo"then G.redo()elseif type(id)=="number"then S.size=id N("move")end
end
function G.click(at,c9)
local S=G.S
if at==nil then return end
for _,r in ipairs(S.rects or{})do
if at[1]>=r.x and at[1]<=r.x+r.w and at[2]>=r.y and at[2]<=r.y+r.h then
if r.view~=nil then
if r.view~=S.tab then G.tab(r.view-S.tab)end
elseif r.close then
G.close()elseif r.hist~=nil then
if r.hist=="undo"then G.undo()else G.redo()end
elseif r.letter~=nil then
S.key=r.letter
G.type_key(G.KEYS[r.letter])elseif r.levelsBack then
G.commit(true)S.level,S.list,S.item=nil,nil,nil
N("back")elseif r.level~=nil then
G.open_level(r.level)elseif r.cell~=nil then
if r.cell~=S.sel then G.commit(true)G.pick(r.cell)N("move")end
S.focusAt="grid"elseif r.slider~=nil then
S.focusAt="panel"for k,row in ipairs(G.ROWS)do if row.id==r.slider then S.prow=k end end
if c9 then S.drag=r.slider end
G.drag_to(r.slider,at[1])elseif r.button~=nil then
S.focusAt="panel"for k,row in ipairs(G.ROWS)do if row.id==r.button then S.prow=k end end
G.press(r.button)elseif r.chip~=nil then
S.focusAt,S.chip="panel",r.chip
for k,row in ipairs(G.ROWS)do if row.id=="presets"then S.prow=k end end
G.apply_preset(r.chip)end
return
end
end
end
function G.drag_to(id,x)
local B=G.S.sliderBox
if B==nil or B[id]==nil then return end
local b=B[id]
local row
for _,r in ipairs(G.ROWS)do if r.id==id then row=r end end
local t=X(0,min(1,(x-b.x)/b.w))G.set_value(id,row.from+t*(row.to-row.from))end
local aN=setmetatable({},{__mode="k"})
local function P(list,x,y,w,h)
local n=#list+1
local aW=aN[list]if aW==nil then
aW={}aN[list]=aW
end
local r=aW[n]if r==nil then
r={}aW[n]=r
else
for k in next,r do r[k]=nil end
end
r.x,r.y,r.w,r.h=x,y,w,h
list[n]=r
return r
end
local function aO(list)if list==nil then return{}end
for i=#list,1,-1 do list[i]=nil end
return list
end
local aL={}
local function bw(aU)if aU==nil then return{}end
for id,b in pairs(aU)do
aL[id]=b
aU[id]=nil
end
return aU
end
local function a8(cE,id,x,w)
local b=aL[id]or{}aL[id]=nil
b.x,b.w=x,w
cE[id]=b
end
local bJ={}
local a9={255,255,255}
local function thumb(name,x,y,s,a,bottom)
local aE=bJ[name]if aE==nil then
aE=opt("get_texture_info",nil,name)or false
bJ[name]=aE
end
if not aE then return end
local w,h=aE.width or 32,aE.height or 32
local k=s/X(w,h)
local dO,da=w*k,h*k
if djui_hud_set_filter~=nil and FILTER_NEAREST~=nil then djui_hud_set_filter(FILTER_NEAREST)end
C().art(aE,x+(s-dO)/2,y+(bottom and(s-da)or(s-da)/2),dO,da,a9,a or 1)if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
end
local ay,bT={0,0,0},{70,70,76}
local ck={bytes=nil,w=nil,h=nil,n=0,list={}}
local function av(v)
local cv=ck
if cv.bytes==v.bytes and cv.w==v.w and cv.h==v.h then return cv end
local list,n=cv.list,0
local bytes,w=v.bytes,v.w
for db=0,v.h-1 do
local run,rr,rg,rb,ra=0,nil,nil,nil,nil
for dP=0,w-1 do
local i=(db*w+dP)*4+1
local r,g,b,a=string.byte(bytes,i,i+3)if r==rr and g==rg and b==rb and a==ra then
run=run+1
else
if run>0 and ra~=nil then
list[n+1],list[n+2],list[n+3]=dP-run,db,run
list[n+4],list[n+5],list[n+6],list[n+7]=rr,rg,rb,ra
n=n+7
end
rr,rg,rb,ra,run=r,g,b,a,1
end
end
if run>0 and ra~=nil then
list[n+1],list[n+2],list[n+3]=w-run,db,run
list[n+4],list[n+5],list[n+6],list[n+7]=rr,rg,rb,ra
n=n+7
end
end
for k=#list,n+1,-1 do list[k]=nil end
cv.bytes,cv.w,cv.h,cv.n=v.bytes,v.w,v.h,n
return cv
end
G.picture_runs=av
local function picture(v,x,y,z)
local dQ=C()
local er=av(v)
local list=er.list
for k=1,er.n,7 do
local start,dR,run,dc=list[k],list[k+1],list[k+2],list[k+6]if dc<255 then
dQ.rect(x+start*z,y+dR*z,run*z,z,bT,1)end
if dc>0 then
ay[1],ay[2],ay[3]=list[k+3],list[k+4],list[k+5]dQ.rect(x+start*z,y+dR*z,run*z,z,ay,dc/255)end
end
end
G.SWAP_KEY={pad="C",padText="<>",key="C<+C>"}
local aH=nil
local function bU()if aH==nil then
aH={}for s=0,35 do
local rr,gg,eb=RT().rgb((s/36-0.5)%1,0.8,0.95)aH[s+1]={floor(rr),floor(gg),floor(eb)}end
end
return aH
end
local function O(list,cl,label)list[#list+1]={action=cl,label=label}end
G.UNDO_KEY={pad="C",padText="C<",key="C<"}G.REDO_KEY={pad="C",padText="C>",key="C>"}
function G.history_hints(bK)
local S=G.S
if S.item==nil then return end
if S.undo~=nil and#S.undo>0 then O(bK,G.UNDO_KEY,"undo")end
if S.redo~=nil and#S.redo>0 then O(bK,G.REDO_KEY,"redo")end
end
function G.draw()
local S=G.S
local aB=C()if aB==nil then return end
if djui_hud_set_resolution~=nil and RESOLUTION_DJUI~=nil then djui_hud_set_resolution(RESOLUTION_DJUI)end
local u,sw,sh=aB.unit()
local L=G.L
local key=cK()S.rects=aO(S.rects)S.sliderBox=bw(S.sliderBox)
local mx,my=opt("djui_hud_get_mouse_x",nil),opt("djui_hud_get_mouse_y",nil)if type(mx)=="number"and type(my)=="number"then
local at={mx/u,my/u}S.mouseMoved=S.at==nil or math.abs(at[1]-S.at[1])>0.5 or math.abs(at[2]-S.at[2])>0.5
S.at=at
end
aB.begin(1,u)
local function d_(x,y,w,h,c,a)aB.rect(x*u,y*u,w*u,h*u,c,a)end
local function d0(s,x,ec,kind,c,a)return RR(s,x*u,ec*u,kind,u,c,a)/u end
d_(0,0,sw/u,sh/u,aB.INK,0.95)d_(0,0,sw/u,6,aB.ACC,1)
local MG=OF.edgemenu~=nil and OF.edgemenu.G or{idx=96,brandY=26,headY=96}
local HW=OF.edgemenu~=nil and OF.edgemenu.HEAD_W or 520
local title=string.upper(OF.lang.t("Texture editor"))aB.brand(MG.idx*u,MG.brandY*u,u,nil,1)
local hy=OF.util.asks(OF.edgemenu,"head_y")and OF.edgemenu.head_y(title,u,HW)or MG.headY*u
aB.headline(title,MG.idx*u,hy,u,1,2.8,HW)
local count=R().count()d0(OF.lang.fill("@ texture(s) changed for the lobby",tostring(count)),L.px,86,"help",aB.PAPER,0.8)if RT().full then d0(OF.lang.t("Texture memory is full for this session"),L.px,114,"help",aB.HOT,1)end
local bL=1920-96-44
d_(bL,40,44,44,aB.CHIP,1)d0("X",bL+15,62,"cell",aB.PAPER,1)P(S.rects,bL,40,44,44).close=true
if S.item~=nil and S.swap==nil and S.focusAt~="paint"and not(S.tab==2 and S.level==nil)then
local hx=bL-12
for _,h in ipairs({{"redo","Redo",S.redo},{"undo","Undo",S.undo}})do
local word=OF.lang.t(h[2])
local w=aC(word,"chip",u)/u+32
hx=hx-w
local on=h[3]~=nil and#h[3]>0
d_(hx,40,w,44,aB.CHIP,1)d0(word,hx+16,62,"chip",aB.PAPER,on and 1 or 0.4)P(S.rects,hx,40,w,44).hist=h[1]hx=hx-8
end
end
local dd=G.TABS
local EG=OF.edgegrid
if EG~=nil and EG.shelf_row~=nil then
local tags=G.tags or{}G.tags=tags
for i,name in ipairs(dd)do
tags[i]=tags[i]or{}tags[i].label=OF.lang.t(name)tags[i].count=(i==S.tab and S.list~=nil)and#S.list or nil
end
local dS=OF.hud~=nil and type(OF.hud.glyph_set)=="function"and OF.hud.glyph_set(now())or"pad"
local de=EG.shelf_row(L.gx*u,L.tabY*u,u,dS,tags,S.tab,
function(x,y,w,h)return P(S.rects,x/u,y/u,w/u,h/u)end)S.tabsEnd=de/u+40
end
if S.focusAt=="paint"then
G.draw_canvas(u)elseif S.tab==2 and S.level==nil then
G.draw_levels(u)else
G.draw_grid(u)end
G.draw_panel(u)
local J={}
local room=nil
if S.focusAt=="paint"then
local use=S.tool=="fill"and"fill"or(S.tool=="rubber"and"rub out"or"paint")room=sw-160*u
if key then
J[#J+1]={key="Click",label=use}O(J,"Y","brush colour")J[#J+1]={key="Right-click",label="rub out"}O(J,"X","take a colour")O(J,G.SWAP_KEY,"swap colours")J[#J+1]={key="Wheel",label="size"}O(J,"L","tool")O(J,"R","tool")O(J,"Z","undo")O(J,{pad="START",key="Start",literal=true},"done")else
O(J,"A",use)O(J,"Y","brush colour")O(J,"X","take a colour")O(J,G.SWAP_KEY,"swap colours")J[#J+1]={key="L/R",label="tool"}O(J,{pad="C",padText="C^v"},"size")O(J,"Z","undo")O(J,"B","done")end
elseif S.focusAt=="swap"then
if S.tab==2 and S.level==nil then
O(J,"menuChoose","open the level")else
O(J,"menuChoose","take it")O(J,"Y","everything of it")end
O(J,"X","its own picture")O(J,"menuTabR","next tab")O(J,"menuBack",(S.tab==2 and S.level~=nil)and"levels"or"back")elseif S.focusAt=="keys"then
J[#J+1]={key=key and"Click"or"<>",label="pick"}O(J,"menuChoose","type it")O(J,"X","one back")O(J,"menuTabR","next tab")O(J,"menuBack","to the grid")elseif S.focusAt=="choice"then
J[#J+1]={key=key and"Click"or"^v",label="pick"}O(J,"menuChoose","take it")O(J,"menuBack","back")elseif S.focusAt=="panel"then
local row=G.ROWS[S.prow]if row.kind=="slider"then
J[#J+1]={key=key and"Drag"or"<>",label="change"}O(J,"X",row.id=="k"and"full"or"no change")elseif row.kind=="chips"then
local n=S.item~=nil and#R().presets_of(S.item.i)or 0
if key then
J[#J+1]={key="Click",label="apply it"}else
J[#J+1]={key="<>",label="pick"}O(J,"menuChoose","apply it")end
if n>0 then O(J,"X",G.drop_armed(S.chip)and"again to confirm"or"delete")end
else
O(J,"menuChoose","open")if row.id=="swap"and S.draft~=nil and S.draft.src~=nil then O(J,"X","its own picture")end
end
O(J,"menuBack","to the grid")G.history_hints(J)else
O(J,"menuChoose",(S.tab==2 and S.level==nil)and"open the level"or"edit it")if not(S.tab==2 and S.level==nil)then O(J,"Y","hold: the game's own")end
O(J,"menuTabR","next tab")O(J,"menuBack",(S.tab==2 and S.level~=nil)and"levels"or"close")G.history_hints(J)end
local n=S.list~=nil and#S.list or 0
local at=S.swap~=nil and S.swap.at or S.sel
local bV=(S.focusAt=="paint"or(S.tab==2 and S.level==nil))and""or string.format("%.0f / %.0f",at or 0,n)aB.keybar(J,u,sw,sh,1,bV,nil,room)aB.finish()end
local function aP(x,y,w,h,a)
local aX=C()
local t=(aX.HL~=nil and aX.HL.d or 4)*(aX.lastUnit or 1)aX.rect(x-t,y-t,w+2*t,t,aX.ACC,a)aX.rect(x-t,y+h,w+2*t,t,aX.ACC,a)aX.rect(x-t,y,t,h,aX.ACC,a)aX.rect(x+w,y,t,h,aX.ACC,a)end
function G.draw_levels(u)
local S,L,bx=G.S,G.L,C()
local levels=OF.texlist.LEVELS
for i,ed in ipairs(levels)do
local col,row=(i-1)%L.lcols,(i-1)//L.lcols
local x,y=L.gx+col*(L.lw+L.gap),L.gy+row*(L.lh+L.gap)-(S.lfirst or 0)if y>=L.gy-1 and y+L.lh<=960 then
local bM=i==S.lsel
bx.rect(x*u,y*u,L.lw*u,L.lh*u,bM and bx.LIT or bx.CELL,1)bx.rect(x*u,(y+L.lh-4)*u,L.lw*u,4*u,bx.ACC,bM and 1 or 0.5)RR(ed.name,(x+16)*u,(y+L.lh/2-4)*u,"cell",u,bM and bx.ACC or bx.PAPER,1,(L.lw-30)*u,"telv"..i)if bM then aP(x*u,y*u,L.lw*u,L.lh*u,1)end
P(S.rects,x,y,L.lw,L.lh).level=i
end
end
local row=(S.lsel-1)//L.lcols
local top=row*(L.lh+L.gap)
local cm=960-L.gy-L.lh
S.lfirst=S.lfirst or 0
if top<S.lfirst then S.lfirst=top elseif top>S.lfirst+cm then S.lfirst=top-cm end
end
function G.draw_grid(u)
local S,L,aw=G.S,G.L,C()
local list=S.list or{}if S.tab==2 and S.level~=nil then
local lv=OF.texlist.LEVELS[S.level]
local dT=S.tabsEnd or 700
local ee=RR("< "..OF.lang.t(lv~=nil and lv.name or""),dT*u,(L.tabY+21)*u,"chip",u,aw.ACC,1)/u
P(S.rects,dT,L.tabY,ee,42).levelsBack=true
end
local gy,rows=G.grid_frame()if S.tab==G.TAB_SEARCH then G.draw_search(u)end
if#list==0 then
local say="No textures here."if S.tab==G.TAB_CHANGED then say="Nothing is changed yet."elseif S.tab==G.TAB_SEARCH then
say=(S.query or"")==""and"Pick letters above, or say /f and a word in chat"or"Nothing matches - fewer letters find more."end
RR(OF.lang.t(say),L.gx*u,(gy+40)*u,"help",u,aw.MUTE,1)return
end
local per=L.cols*rows
local cS=S.swap~=nil and S.swap.at or S.sel
local line=(cS-1)//L.cols
S.first=S.first or 0
if line<S.first then S.first=line elseif line>=S.first+rows then S.first=line-rows+1 end
for k=0,per-1 do
local i=S.first*L.cols+k+1
local r=list[i]if r==nil then break end
local col,row=k%L.cols,k//L.cols
local x,y=L.gx+col*(L.tile+L.gap),gy+10+row*(L.tile+L.gap)
local cT=i==cS
aw.rect(x*u,y*u,L.tile*u,L.tile*u,cT and aw.LIT or aw.CELL,1)thumb(r.name,(x+5)*u,(y+5)*u,(L.tile-10)*u,1)if R().have[r.i]~=nil then
aw.rect((x+L.tile-18)*u,(y+4)*u,14*u,14*u,aw.INK,0.9)aw.rect((x+L.tile-16)*u,(y+6)*u,10*u,10*u,aw.ACC,1)end
if r.group~=nil then
aw.rect((x+4)*u,(y+L.tile-14)*u,22*u,10*u,aw.INK,0.85)for d=0,2 do aw.rect((x+7+d*6)*u,(y+L.tile-11)*u,4*u,4*u,aw.PAPER,0.9)end
end
if cT then aP(x*u,y*u,L.tile*u,L.tile*u,(S.focusAt=="grid"or S.focusAt=="swap")and 1 or 0.5)end
P(S.rects,x,y,L.tile,L.tile).cell=i
end
local lines=(#list+L.cols-1)//L.cols
if lines>rows then
local dU=L.gx+L.cols*(L.tile+L.gap)+4
local h=rows*(L.tile+L.gap)aw.rect(dU*u,(gy+10)*u,6*u,h*u,aw.CHIP,1)
local kh=X(20,h*rows/lines)
local ef=(gy+10)+(h-kh)*S.first/X(1,lines-rows)aw.rect(dU*u,ef*u,6*u,kh*u,aw.ACC,1)end
end
function G.grid_frame()
local L=G.L
if G.S.tab==G.TAB_SEARCH then return L.gy+G.SEARCH_H,L.rows-1 end
return L.gy,L.rows
end
function G.draw_search(u)
local S,L,aI=G.S,G.L,C()
local W=L.cols*(L.tile+L.gap)-L.gap
local y=L.gy
local q=S.query or""
local bN=S.focusAt=="keys"aI.rect(L.gx*u,y*u,W*u,44*u,bN and aI.LIT or aI.CELL,1)aI.rect(L.gx*u,(y+40)*u,W*u,4*u,aI.ACC,bN and 1 or 0.5)if q==""then
RR(OF.lang.t("Search by name"),(L.gx+16)*u,(y+22)*u,"row",u,aI.MUTE,1)else
local w=RR(q,(L.gx+16)*u,(y+22)*u,"row",u,aI.ACC,1)if bN and(now()//15)%2==0 then aI.rect((L.gx+20)*u+w,(y+8)*u,3*u,28*u,aI.ACC,1)end
end
local ky=y+52
local kw=(W-120-4*#G.KEYS)/(#G.KEYS-1)
local x=L.gx
for k,word in ipairs(G.KEYS)do
local w=word=="clear"and 120 or kw
local on=bN and S.key==k
aI.rect(x*u,ky*u,w*u,34*u,on and aI.ACC or aI.CHIP,1)
local bO=word=="_"and"_"or(word=="<"and"<-"or(word=="clear"and OF.lang.t("Clear")or word))RR(bO,(x+X(3,(w-aC(bO,"chip",u)/u)/2))*u,(ky+17)*u,"chip",u,on and aI.INK or aI.PAPER,1)P(S.rects,x,ky,w,34).letter=k
x=x+w+4
end
end
function G.draw_canvas(u)
local S,L,Cc=G.S,G.L,C()
local v=G.view()if v==nil then return end
local bP,bQ=1040,480
local z=floor(min(bP/v.w,bQ/v.h))
local x,y=L.gx+floor((bP-v.w*z)/2),L.gy+20
S.canvasBox={x=x,y=y,z=z}Cc.rect((x-6)*u,(y-6)*u,(v.w*z+12)*u,(v.h*z+12)*u,Cc.CHIP,1)picture(v,x*u,y*u,z*u)
local b=G.BRUSHES[S.size]or G.BRUSHES[1]
local eg=S.tool=="rubber"and Cc.PAPER or Cc.ACC
local eh=S.tool=="fill"and 0.25 or 0.45
if S.tool=="fill"then b=G.BRUSHES[1]end
G.footprint(b,S.cx,S.cy,S.pw or v.w,S.ph or v.h,function(ei,ej)Cc.rect((x+ei*z)*u,(y+ej*z)*u,z*u,z*u,eg,eh)end)S.trayRects=aO(S.trayRects)
local ty=L.gy+20+bQ+22
local tx=L.gx
local c=S.brush
local df=S.brush2 or G.BRUSH_DEFAULT.rgb2
Cc.rect((tx+28)*u,(ty+20)*u,44*u,44*u,Cc.CHIP,1)Cc.rect((tx+32)*u,(ty+24)*u,36*u,36*u,{(df>>16)&0xFF,(df>>8)&0xFF,df&0xFF},1)P(S.trayRects,tx+56,ty+20,16,44).id="colour2"P(S.trayRects,tx+28,ty+56,44,8).id="colour2"Cc.rect(tx*u,ty*u,56*u,56*u,Cc.CHIP,1)Cc.rect((tx+6)*u,(ty+6)*u,44*u,44*u,{(c>>16)&0xFF,(c>>8)&0xFF,c&0xFF},1)P(S.trayRects,tx,ty,56,56).id="colour"
local sx,sy=tx+58,ty+1
local hot=S.at~=nil and S.at[1]>=sx-2 and S.at[1]<=sx+20 and S.at[2]>=sy-2 and S.at[2]<=sy+18
local a1=hot and Cc.ACC or Cc.PAPER
Cc.rect((sx+1)*u,(sy+4)*u,14*u,2*u,a1,1)Cc.rect((sx+12)*u,(sy+1)*u,2*u,8*u,a1,1)Cc.rect((sx+14)*u,(sy+3)*u,2*u,4*u,a1,1)Cc.rect((sx+3)*u,(sy+12)*u,14*u,2*u,a1,1)Cc.rect((sx+4)*u,(sy+9)*u,2*u,8*u,a1,1)Cc.rect((sx+2)*u,(sy+11)*u,2*u,4*u,a1,1)P(S.trayRects,sx-2,sy-2,22,20).id="colour2"Cc.glyph("Y",nil,(tx+78)*u,(ty+8)*u,40*u,1)tx=tx+138
for k,bz in ipairs(G.BRUSHES)do
local cU=S.size==k
Cc.rect(tx*u,ty*u,56*u,56*u,cU and Cc.LIT or Cc.CELL,1)
local bW=6
local ox,oy=tx+28-bz.d*bW/2,ty+28-bz.d*bW/2
G.footprint(bz,(bz.d-1)//2,(bz.d-1)//2,bz.d,bz.d,function(fx,fy)Cc.rect((ox+fx*bW)*u,(oy+fy*bW)*u,bW*u,bW*u,cU and Cc.ACC or Cc.PAPER,1)end)P(S.trayRects,tx,ty,56,56).id=k
tx=tx+64
end
ty=ty+64
tx=L.gx
for _,t in ipairs({{"brush","Brush"},{"rubber","Rubber"},{"fill","Fill"},{"undo","Undo"},{"redo","Redo"},{"done","Done"}})do
local word=OF.lang.t(t[2])
local w=aC(word,"chip",u)/u+36
local aY=S.tool==t[1]
local cF=t[1]=="done"and Cc.ACC or(aY and Cc.LIT or Cc.CHIP)Cc.rect(tx*u,ty*u,w*u,48*u,cF,1)if aY then Cc.rect(tx*u,(ty+44)*u,w*u,4*u,Cc.ACC,1)end
RR(word,(tx+18)*u,(ty+24)*u,"chip",u,t[1]=="done"and Cc.INK or(aY and Cc.ACC or Cc.PAPER),1)P(S.trayRects,tx,ty,w,48).id=t[1]tx=tx+w+12
end
end
function G.draw_panel(u)
local S,L,U=G.S,G.L,C()
local r=S.item
local px=L.px
U.rect((px-24)*u,100*u,(L.pw+24)*u,860*u,U.CELL,0.6)
local aF=S.swap~=nil
if r==nil or(S.tab==2 and S.level==nil and S.focusAt~="paint"and not aF)then
RR(OF.lang.t("Pick a texture on the left."),px*u,220*u,"help",u,U.MUTE,1)return
end
local v=G.view()if S.peek then
local o=RT().original(r.name)v=o~=nil and{bytes=o.px,w=o.w,h=o.h}or v
end
local top=G.PIC_TOP
if v~=nil and S.focusAt~="paint"then
local z=L.pv/X(v.w,v.h)
local w,h=v.w*z,v.h*z
local dV,dg=px+(L.pv-w)/2,top+L.pv-h
U.rect((dV-4)*u,(dg-4)*u,(w+8)*u,(h+8)*u,U.CHIP,1)G.picBox={y=dg-4,h=h+8}picture(v,dV*u,dg*u,z*u)elseif S.focusAt=="paint"then
thumb(r.name,px*u,(G.PIC_FOOT+4-160)*u,160*u,1,true)end
local nx=px+L.pv+20
local label=OF.lang.t(r.label)
local a2=RT().members(r)RR(label,nx*u,(top+16)*u,"row",u,U.ACC,1,(L.pw-L.pv-24)*u,"telabel")RR(string.format("%.0f x %.0f",r.w,r.h),nx*u,(top+52)*u,"help",u,U.PAPER,0.8)if#a2>1 then
RR(OF.lang.fill(r.sky and"@ sky tiles, changed as one"or"@ frames, changed as one",tostring(#a2)),nx*u,(top+84)*u,"help",u,U.PAPER,0.8)end
if R().have[r.i]~=nil then
RR(OF.lang.t("Changed for the lobby"),nx*u,(top+114)*u,"help",u,U.ACC,1)end
if S.peek then
RR(OF.lang.t("Y held: the game's own"),nx*u,(top+142)*u,"help",u,U.ACC,1,(L.pw-L.pv-24)*u)elseif S.draftAt~=nil then
RR(OF.lang.t("Sending..."),nx*u,(top+142)*u,"help",u,U.MUTE,1)end
G.draw_original(r,nx,G.PIC_FOOT-G.ORIG_S,G.ORIG_S,u,(L.pw-L.pv-24)-92)
local ba=(L.pw-L.pv-24)*u
local aV=G.swap_hover()
local az=aV or G.row_named(S.draft~=nil and S.draft.src or nil)if aF then
RR(OF.lang.t("Draw it as:"),nx*u,(top+170)*u,"help",u,U.ACC,1,ba)RR(aV~=nil and OF.lang.t(aV.label)or OF.lang.t("pick a texture on the left"),nx*u,(top+198)*u,"help",u,U.PAPER,1,ba,"teswap")end
if az~=nil and az~=r and(az.w~=r.w or az.h~=r.h)then
RR(OF.lang.fill("@ scaled to @",string.format("%.0f x %.0f",az.w,az.h),string.format("%.0f x %.0f",r.w,r.h)),nx*u,(top+226)*u,"help",u,U.MUTE,1,ba)end
local cn=G.colourfulness(r)<G.GREY
if cn and not aF then
local room=(L.pw-L.pv-24)*u
RR(OF.lang.t("Almost no colour here:"),nx*u,(top+170)*u,"help",u,U.HOT,1,room)RR(OF.lang.t("use Turn it to a colour"),nx*u,(top+198)*u,"help",u,U.HOT,1,room)end
local y0=top+L.pv+28
if S.focusAt=="choice"then G.draw_choice(u,px,y0)return end
if S.swap~=nil then G.draw_swap_choice(u,px,y0,aV)return end
local bR=X(1,floor((940-y0)/L.rowH))S.pfirst=S.pfirst or 0
if S.prow-1<S.pfirst then S.pfirst=S.prow-1 end
if S.prow>S.pfirst+bR then S.pfirst=S.prow-bR end
S.pfirst=X(0,min(S.pfirst,#G.ROWS-bR))
local y=y0
local d=S.draft or{}for k,row in ipairs(G.ROWS)do
if k>S.pfirst and k<=S.pfirst+bR then
local aJ=S.focusAt=="panel"and S.prow==k
local cV=(row.id=="k"and d.mode~=2)or(row.id=="paint"and not R().paintable(r))or(row.id=="keep"and R().empty(S.draft))or(cn and(row.id=="hue"or row.id=="sat"))or(row.id=="family"and(R().empty(S.draft)or G.family_count(r)==0))
local a=cV and 0.4 or 1
if aJ then U.rect((px-10)*u,(y-4)*u,(L.pw+4)*u,(L.rowH-4)*u,U.LIT,1)end
if row.kind=="slider"then
RR(OF.lang.t(row.name),px*u,(y+20)*u,aJ and"lit"or"row",u,aJ and U.ACC or U.PAPER,a)
local bX,bA=px+210,L.pw-300
local cW=G.value(row.id)
local t=(cW-row.from)/(row.to-row.from)if row.id=="hue"then
local dW=bU()for s=0,35 do
U.rect((bX+s*bA/36)*u,(y+16)*u,(bA/36+1)*u,8*u,dW[s+1],a)end
else
U.rect(bX*u,(y+17)*u,bA*u,6*u,U.CHIP,a)end
U.rect((bX+t*bA-5)*u,(y+8)*u,10*u,24*u,aJ and U.ACC or U.PAPER,a)RR(string.format("%+.0f",cW),(bX+bA+18)*u,(y+20)*u,"value",u,U.PAPER,a)if not cV or row.id~="k"then a8(S.sliderBox,row.id,bX,bA)end
P(S.rects,bX-10,y,bA+20,L.rowH-8).slider=row.id
elseif row.kind=="button"then
local name=OF.lang.t(row.name)if row.id=="colour"and d.mode==2 and d.rgb~=nil then
U.rect((px+L.pw-70)*u,(y+6)*u,40*u,28*u,{(d.rgb>>16)&0xFF,(d.rgb>>8)&0xFF,d.rgb&0xFF},1)end
RR(name,px*u,(y+20)*u,aJ and"lit"or"row",u,aJ and U.ACC or U.PAPER,a)if row.id=="swap"then
local src=G.row_named(d.src)
local bB=src~=nil and OF.lang.t(src.label)or OF.lang.t("itself")if src~=nil and d.copy~=nil then bB=OF.lang.fill(G.take_said(d.copy),bB)end
RR(bB,(px+300)*u,(y+20)*u,"value",u,src~=nil and U.ACC or U.PAPER,a,(L.pw-310)*u,"teswapv")end
if row.id=="clip"and G.clip~=nil then
RR(OF.lang.t(G.clip.label),(px+300)*u,(y+20)*u,"value",u,U.MUTE,1,(L.pw-310)*u,"teclipv")end
if row.id=="family"then
RR(OF.lang.fill("@ (@)",G.family_name(r),tostring(G.family_count(r))),(px+360)*u,(y+20)*u,"value",u,U.MUTE,a,(L.pw-370)*u,"tefamv")end
if row.id=="reset"then
local co,cG,di=R().layers(d)
local ax={}if co then ax[#ax+1]=OF.lang.t("colour")end
if cG then ax[#ax+1]=OF.lang.t("paint")end
if di then ax[#ax+1]=OF.lang.t("swap")end
if#ax>0 then
RR(table.concat(ax,", "),(px+360)*u,(y+20)*u,"value",u,U.MUTE,1,(L.pw-370)*u,"teresetv")end
end
P(S.rects,px-10,y,L.pw,L.rowH-8).button=row.id
else
local list=R().presets_of(r.i)
local ag=nil
for c=1,#list do if G.drop_armed(c)then ag=c end end
if ag~=nil then
RR(OF.hud.confirm_text(OF.lang.fill("Delete preset @",tostring(ag))),px*u,(y+20)*u,"row",u,
OF.hud.CONFIRM_INK,1,(L.pw-80)*u,"tedrop")U.rect(px*u,(y+40)*u,(L.pw-20)*G.drop_left(ag)*u,3*u,U.HOT,1)else
RR(OF.lang.t(row.name),px*u,(y+20)*u,aJ and"lit"or"row",u,aJ and U.ACC or U.PAPER,1)end
if#list==0 then
RR(OF.lang.t("none yet - Keep this as a preset adds one"),(px+210)*u,(y+20)*u,"help",u,U.MUTE,1)end
for c=1,#list do
if ag==nil or ag==c then
local cx=ag~=nil and px+L.pw-66 or px+210+(c-1)*46
local p=list[c]
local ok,aK=pcall(R().decode,p.bytes)
local bY=aJ and S.chip==c
local cH=G.drop_armed(c)U.rect(cx*u,(y+2)*u,40*u,36*u,cH and U.HOT or(bY and U.ACC or U.CHIP),1)if ok and aK~=nil then
if aK.mode==2 and aK.rgb~=nil then
U.rect((cx+5)*u,(y+7)*u,30*u,26*u,{(aK.rgb>>16)&0xFF,(aK.rgb>>8)&0xFF,aK.rgb&0xFF},1)elseif aK.mode==1 then
local rr,ek,el=RT().rgb(((aK.h or 0)/360)%1,0.75,0.9)U.rect((cx+5)*u,(y+7)*u,30*u,26*u,{floor(rr),floor(ek),floor(el)},1)end
if aK.layer~=nil then U.rect((cx+24)*u,(y+22)*u,10*u,10*u,U.PAPER,1)end
end
RR(tostring(c),(cx+4)*u,(y+14)*u,"count",u,U.INK,1)P(S.rects,cx,y+2,40,36).chip=c
end
end
end
y=y+L.rowH
end
end
end
function G.draw_original(r,x,y,s,u,room)
local cI=C()
local o=RT().original(r.name)if o==nil then return end
local cp=RT().make(string.format("of_txo_%.0f.tex",r.i),o.w,o.h,o.px,nil)
local k=s/X(o.w,o.h)
local dw,dh=o.w*k,o.h*k
local cq,bp=x+(s-dw)/2,y+s-dh
cI.rect((cq-4)*u,(bp-4)*u,(dw+8)*u,(dh+8)*u,cI.CHIP,1)if cp then
if djui_hud_set_filter~=nil and FILTER_NEAREST~=nil then djui_hud_set_filter(FILTER_NEAREST)end
cI.art(cp,cq*u,bp*u,dw*u,dh*u,{255,255,255},1)if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
else
picture({bytes=o.px,w=o.w,h=o.h},cq*u,bp*u,k*u)end
G.origShown=r.name
G.origBox={y=bp-4,h=dh+8}RR(OF.lang.t("The game's own"),(x+s+12)*u,(bp+dh/2)*u,"help",u,cI.MUTE,1,room*u)end
function G.draw_swap_choice(u,bZ,eo,bb)
local S,L,bd=G.S,G.L,C()
local r=S.item
local other=bb~=nil and bb.name~=r.name
local aM=other and R().copy_of(bb)~=nil
local a3={{id="game",action="menuChoose",name=aM and"Take it..."or"Take it",on=other},{id="edited",action="Y",name="Everything of it",on=aM},{id="own",action="X",name="Its own picture",on=true},}
local gw=0
for _,ep in ipairs(a3)do gw=X(gw,(bd.glyph_width(ep.action,nil,34*u)or 0)/u)end
local y=eo
for _,ch in ipairs(a3)do
local a=ch.on and 1 or 0.4
local cr=S.swap~=nil and S.swap.over==ch.id and ch.on
bd.rect((bZ-10)*u,(y-4)*u,(L.pw+4)*u,(L.rowH-4)*u,cr and bd.LIT or bd.CELL,1)bd.glyph(ch.action,nil,bZ*u,(y+4)*u,34*u,a)RR(OF.lang.t(ch.name),(bZ+gw+18)*u,(y+20)*u,cr and"lit"or"row",u,cr and bd.ACC or bd.PAPER,a,(L.pw-gw-30)*u)P(S.rects,bZ-10,y-4,L.pw+4,L.rowH-4).swapTake=ch.id
y=y+L.rowH
end
if other and not aM then
RR(OF.lang.t("this one has no edit here"),(bZ+gw+18)*u,(y+10)*u,"help",u,bd.MUTE,1,(L.pw-80)*u)end
RR(OF.lang.t("what it takes is a copy of now; later changes to it do not follow"),bZ*u,(y+44)*u,"help",u,bd.MUTE,1,(L.pw-10)*u,"teswapcopy")end
function G.take_said(copy)
local bq,bS,cs=R().layers(copy)if bq and not bS and not cs then return"@, with its colour"end
if bS and not bq and not cs then return"@, with its paint"end
return"@, as edited"end
function G.draw_choice(u,cJ,dX)
local S,L,b_=G.S,G.L,C()
local d1=S.choice
if d1==nil then return end
RR(d1.title,cJ*u,(dX+16)*u,"help",u,b_.ACC,1,(L.pw-10)*u,"techoicet")
local y=dX+40
for k,it in ipairs(d1.items)do
local ct=d1.at==k and it.on
local a=it.on and 1 or 0.4
b_.rect((cJ-10)*u,(y-4)*u,(L.pw+4)*u,(L.rowH-4)*u,ct and b_.LIT or b_.CELL,1)RR(OF.lang.t(it.name),cJ*u,(y+20)*u,ct and"lit"or"row",u,ct and b_.ACC or b_.PAPER,a,(L.pw-20)*u)P(S.rects,cJ-10,y-4,L.pw+4,L.rowH-4).choice=k
y=y+L.rowH
end
end
function G.door_rows(panel)
local rows={}if panel==nil or type(panel.gated_row)~="function"then return rows end
local n=R()~=nil and R().count()or 0
local row=panel.gated_row(R().PERM,OF.lang.t("Edit textures..."),200,230,255,function()
OF.util.report(G.open())end)if row~=nil and panel.with_right~=nil then
row=panel.with_right(row,n>0 and OF.lang.fill("@ changed",tostring(n))or OF.lang.t("none changed"))end
rows[#rows+1]=panel.with_help(row,
OF.lang.t("a grid of every texture: colours, paint, swaps, presets - everybody sees it, and the host keeps it"))return rows
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or(m.playerIndex or 0)~=0 then return end
local S=G.S
if S==nil then return end
if S.open then
if OF.util.asks(OF.cwheel,"screen_open")and OF.cwheel.screen_open()then
S.latch,S.mlatch,S.rlatch,S.wheelShut=true,true,true,true
S.mouseWas=ao()return
end
if S.tab==1 then
if not G.scan_step(60)or S.list==nil then
end
if G.scanQueue==nil and not S.scanned then
S.scanned=true
local keep=S.item
G.refresh()if keep~=nil and S.list~=nil then
for i,r in ipairs(S.list)do if r==keep then S.sel=i end end
end
end
end
G.input(m)return
end
if S.reopen then
local c=m.controller
local cu=ao()~=0
for _,b in ipairs({A_BUTTON,B_BUTTON,Z_TRIG,START_BUTTON})do
if has(c.buttonDown,b)then cu=true end
end
if cu then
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
if OF.util.asks(OF.cwheel,"screen_open")and OF.cwheel.screen_open()then return end
G.draw()end,{group="any"})hook_event(HOOK_ON_LEVEL_INIT,function()
local S=G.S
if S~=nil and S.open then
G.close()S.reopen=false
end
end,{group="any"})
