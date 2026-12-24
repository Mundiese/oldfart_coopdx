OF=OF or{}
OF.cwheel=OF.cwheel or{}
local G=OF.cwheel
G.ART="of_hud_wheel"G.HISTORY=8
G.HISTORY_STORE="cwHistory"G.STICK_RATE=0.035
G.RING_STEP=1/72
G.REPEAT_AFTER=12
local function has(value,bq)return OF.util.has_flag(value,bq)end
local ao,aq,a0=L_MOUSE_BUTTON or 1,R_MOUSE_BUTTON or 4,M_MOUSE_BUTTON or 2
local aC=false
local function TK(token)if not aC or token=="heading"then return token end
return token=="caption"and"rowSmall"or"row"end
G.TK=TK
local function aD()return OF.hud~=nil and type(OF.hud.glyph_set)=="function"and OF.hud.glyph_set()=="kbm"end
function G.hsv(h,s,v)h=(h%1)*6
local i=math.floor(h)
local f=h-i
local p,q,t=v*(1-s),v*(1-s*f),v*(1-s*(1-f))
local r,g,b
if i==0 then r,g,b=v,t,p
elseif i==1 then r,g,b=q,v,p
elseif i==2 then r,g,b=p,v,t
elseif i==3 then r,g,b=p,q,v
elseif i==4 then r,g,b=t,p,v
else r,g,b=v,p,q end
return math.floor(r*255+0.5),math.floor(g*255+0.5),math.floor(b*255+0.5)end
function G.to_hsv(r,g,b)r,g,b=(r or 0)/255,(g or 0)/255,(b or 0)/255
local hi,lo=math.max(r,g,b),math.min(r,g,b)
local d=hi-lo
local h=0
if d>0 then
if hi==r then h=((g-b)/d)%6
elseif hi==g then h=(b-r)/d+2
else h=(r-g)/d+4 end
h=h/6
end
return h%1,hi>0 and d/hi or 0,hi
end
local function byte(v)return math.max(0,math.min(255,math.floor((tonumber(v)or 0)+0.5)))end
function G.hex(r,g,b)return string.format("%02X%02X%02X",byte(r),byte(g),byte(b))end
function G.from_hex(text)if type(text)~="string"or not string.match(text,"^%x%x%x%x%x%x$")then return nil end
return tonumber(string.sub(text,1,2),16),tonumber(string.sub(text,3,4),16),tonumber(string.sub(text,5,6),16)end
function G.turned(r,g,b,turn)
local h,s,v=G.to_hsv(r,g,b)return G.hsv(h+(turn or 0),s,v)end
function G.point(h,s)
local a=h*2*math.pi
return math.cos(a)*s,math.sin(a)*s
end
function G.rgb(W)return G.hsv(W.hue or 0,W.sat or 0,W.val or 1)end
local O=nil
function G.history()if O~=nil then return O end
O={}
local text=OF.util.stored(G.HISTORY_STORE,"")if type(text)=="string"then
for piece in string.gmatch(text,"[^,]+")do
local r,g,b=G.from_hex(piece)if r~=nil and#O<G.HISTORY then O[#O+1]={r,g,b}end
end
end
return O
end
function G.remember(r,g,b)
local list=G.history()r,g,b=byte(r),byte(g),byte(b)for i=#list,1,-1 do
if list[i][1]==r and list[i][2]==g and list[i][3]==b then table.remove(list,i)end
end
table.insert(list,1,{r,g,b})while#list>G.HISTORY do table.remove(list)end
local parts={}for i,c in ipairs(list)do parts[i]=G.hex(c[1],c[2],c[3])end
OF.util.store(G.HISTORY_STORE,table.concat(parts,","))return true
end
function G.recent_rgb(W,k)
local c=W.recent~=nil and W.recent[k]or nil
if c==nil then return nil end
if type(c)=="table"then return c[1],c[2],c[3]end
if type(W.unpack)=="function"then return W.unpack(c)end
return nil
end
G.PRESETS=15
G.PRESET_RECENT=5
local function J(W)return math.min(G.PRESETS,W.presets~=nil and#W.presets or 0)end
local function aa(W)
local bJ=J(W)>0 and G.PRESET_RECENT or G.HISTORY
return math.min(bJ,W.recent~=nil and#W.recent or 0)end
function G.swatch_rgb(W,k)
local bK=J(W)if k<=bK then
local c=W.presets[k].rgb
return c[1],c[2],c[3]end
return G.recent_rgb(W,k-bK)end
local function ab(W)return J(W)+aa(W)end
local function ad(W)return W.canReset==true and J(W)==0 end
local function T()
local a1=OF.util.optional("djui_hud_get_mouse_buttons_down",0)return type(a1)=="number"and math.floor(a1)or 0
end
function G.start(W,r,g,b,spec)spec=spec or{}W.kind="wheel"W.hue,W.sat,W.val=G.to_hsv(r,g,b)W.wheelAt={G.point(W.hue,W.sat)}W.from={byte(r),byte(g),byte(b)}W.recent=spec.recent or G.history()W.presets=type(spec.presets)=="table"and spec.presets or nil
W.unpack=spec.unpack
W.canReset=type(spec.reset)=="function"W.title=spec.title or W.title
W.pick,W.drag,W.latch,W.held=0,nil,true,0
W.cwMouse=T()return W
end
function G.start_ring(W,turn,spec)spec=spec or{}W.kind="ring"W.turn=(tonumber(turn)or 0)%1
W.fromTurn=W.turn
W.title=spec.title or W.title
W.samples=spec.samples or G.SAMPLES
W.drag,W.latch,W.held=nil,true,0
W.cwMouse=T()return W
end
local function ae(W,r,g,b)W.hue,W.sat,W.val=G.to_hsv(r,g,b)W.wheelAt={G.point(W.hue,W.sat)}end
function G.pick(W,k)
local r,g,b=G.swatch_rgb(W,k)if r==nil then return false end
W.pick=k
ae(W,r,g,b)if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("move")end
return true
end
function G.box(sw,sh)
local w,h=500,420
local x,y=math.floor(sw/2-w/2),math.floor(sh/2-h/2)return{x=x,y=y,w=w,h=h,cx=x+150,cy=y+186,r=118,val={x=x+292,y=y+68,w=26,h=236},new={x=x+344,y=y+68,w=136,h=50},old={x=x+344,y=y+118,w=136,h=32},recent={x=x+344,y=y+190,w=28,gap=8,per=4},reset={x=x+344,y=y+270,w=136,h=30},foot={x=x+16,y=y+328,w=w-32},close={x=x+w-44,y=y+10,w=30,h=30}}end
function G.ring_box(b1,b2)
local w,h=500,420
local x,y=math.floor(b1/2-w/2),math.floor(b2/2-h/2)return{x=x,y=y,w=w,h=h,cx=x+160,cy=y+192,rOut=124,rIn=94,list={x=x+316,y=y+70,w=168},foot={x=x+16,y=y+328,w=w-32},close={x=x+w-44,y=y+10,w=30,h=30}}end
function G.recent_at(B,k)
local bh=B.recent
return bh.x+((k-1)%bh.per)*(bh.w+bh.gap),bh.y+math.floor((k-1)/bh.per)*(bh.w+bh.gap)end
function G.preset_box(B,b3)
local bH={x=B.recent.x,y=B.y+176,w=20,gap=5,per=5}
local rows=math.max(1,math.ceil(b3/bH.per))
local bottom=bH.y+rows*(bH.w+bH.gap)B.preset=bH
B.nameY=bottom
B.recent={x=bH.x,y=bottom+44,w=20,gap=5,per=G.PRESET_RECENT}return B
end
function G.swatch_at(B,W,k)
local br=J(W)if br>0 and k<=br then
local ba=B.preset
return ba.x+((k-1)%ba.per)*(ba.w+ba.gap),ba.y+math.floor((k-1)/ba.per)*(ba.w+ba.gap),ba.w
end
local x,y=G.recent_at(B,k-br)return x,y,B.recent.w
end
local function layout(W,b4,b5)
local B=G.box(b4,b5)
local bL=J(W)if bL>0 then G.preset_box(B,bL)end
return B
end
local function X(W)if W.sw~=nil and W.sh~=nil then return W.sw,W.sh end
if OF.hud~=nil and type(OF.hud.screen)=="function"then return OF.hud.screen()end
return 960,720
end
local function aw(B,bM,bN)
local C=B.close
return aD()and bM>=C.x-2 and bM<=C.x+C.w+2 and bN>=C.y-2 and bN<=C.y+C.h+2
end
function G.hit(W,mx,my)
local B=layout(W,X(W))if aw(B,mx,my)then return"close"end
local bI=B.reset
if ad(W)and mx>=bI.x and mx<=bI.x+bI.w and my>=bI.y and my<=bI.y+bI.h then return"reset"end
local dx,dy=(mx-B.cx)/B.r,(B.cy-my)/B.r
if dx*dx+dy*dy<=1.05*1.05 then return"disc"end
if mx>=B.val.x-6 and mx<=B.val.x+B.val.w+6 and my>=B.val.y-4 and my<=B.val.y+B.val.h+4 then
return"bar"end
for k=1,ab(W)do
local rx,ry,size=G.swatch_at(B,W,k)if mx>=rx-2 and mx<=rx+size+2 and my>=ry-2 and my<=ry+size+2 then
return"recent",k
end
end
if mx>=B.old.x and mx<=B.old.x+B.old.w and my>=B.old.y and my<=B.old.y+B.old.h then return"old"end
return nil
end
function G.drag_to(W,what,b6,bO)
local B=G.box(X(W))if what=="disc"then
local dx,dy=(b6-B.cx)/B.r,(B.cy-bO)/B.r
local r=math.sqrt(dx*dx+dy*dy)if r>1 then dx,dy,r=dx/r,dy/r,1 end
W.wheelAt={dx,dy}if r>0.001 then W.hue=(math.atan(dy,dx)/(2*math.pi))%1 end
W.sat=math.min(1,r)elseif what=="bar"then
W.val=math.max(0,math.min(1,1-(bO-B.val.y)/B.val.h))end
W.pick=0
end
function G.ring_drag_to(W,b7,b8)
local B=G.ring_box(X(W))
local dx,dy=b7-B.cx,B.cy-b8
if dx*dx+dy*dy<4 then return end
W.turn=(math.atan(dy,dx)/(2*math.pi))%1
end
function G.input(W,m,pad)
local c=m~=nil and m.controller or nil
if c==nil then return nil end
pad=pad or{}
local aZ=pad.pressed or c.buttonPressed or 0
local aR=pad.down or c.buttonDown or 0
local bP,bQ=pad.sx or c.stickX or 0,pad.sy or c.stickY or 0
local md=T()
local mp=0
for _,b in ipairs({ao,a0,aq})do
if has(md,b)and not has(W.cwMouse or 0,b)then mp=mp+b end
end
W.cwMouse=md
local bs=md~=0
local function aT(b)return not bs and has(aZ,b)end
if W.latch and not has(aR,A_BUTTON)then W.latch=false end
local aK=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
local ax=nil
if W.kind=="ring"then
ax=G.ring_input(W,aT,aR,bP,bQ,md,mp,aK)else
ax=G.wheel_input(W,aT,aR,bP,bQ,md,mp,aK)end
if OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
if OF.util.asks(OF.input,"lock_movement")then OF.input.lock_movement(m)end
if OF.util.asks(OF.input,"take")then
for _,b in ipairs({A_BUTTON,B_BUTTON,X_BUTTON,Y_BUTTON,Z_TRIG,L_TRIG,R_TRIG,L_JPAD or 0x0200,R_JPAD or 0x0100})do
OF.input.take(m,b)end
end
return ax
end
local function ak(W,by)
local n=ab(W)if n==0 then return false end
local k=W.pick or 0
if k==0 then k=by>0 and 1 or n else k=(k-1+by)%n+1 end
return G.pick(W,k)end
local function al(W,at,bt)
local what,k=G.hit(W,at[1],at[2])if what=="close"then return"back"end
if what=="reset"then return"reset"end
if what=="disc"or what=="bar"then
if bt then W.drag=what else G.drag_to(W,what,at[1],at[2])end
elseif what=="recent"then
G.pick(W,k)elseif what=="old"and W.from~=nil then
ae(W,W.from[1],W.from[2],W.from[3])W.pick=0
end
return nil
end
function G.wheel_input(W,P,a2,bR,bS,b9,bu,aL)if math.abs(bR)>6 or math.abs(bS)>6 then
local at=W.wheelAt or{G.point(W.hue,W.sat)}
local px,py=at[1]+bR/64*G.STICK_RATE,at[2]+bS/64*G.STICK_RATE
local r=math.sqrt(px*px+py*py)if r>1 then px,py,r=px/r,py/r,1 end
W.wheelAt={px,py}if r>0.001 then W.hue=(math.atan(py,px)/(2*math.pi))%1 end
W.sat=math.min(1,r)W.pick=0
end
if has(a2,U_CBUTTONS or 0x0008)then W.val,W.pick=math.min(1,W.val+0.02),0 end
if has(a2,D_CBUTTONS or 0x0004)then W.val,W.pick=math.max(0,W.val-0.02),0 end
if aL~=0 then W.val,W.pick=math.max(0,math.min(1,W.val+(aL>0 and 0.05 or-0.05))),0 end
if P(L_TRIG)or P(L_JPAD or 0x0200)then ak(W,-1)end
if P(R_TRIG)or P(R_JPAD or 0x0100)then ak(W,1)end
local key=aD()
local at=W.mouseAt
if at~=nil and has(bu,ao)then
local a3=al(W,at,true)if a3~=nil then return a3 end
end
if key and at~=nil and P(B_BUTTON)then
local a4=al(W,at,false)if a4~=nil then return a4 end
end
if W.canReset and P(X_BUTTON)then return"reset"end
if W.drag~=nil then
if not has(b9,ao)then W.drag=nil
elseif at~=nil then G.drag_to(W,W.drag,at[1],at[2])end
end
if at~=nil and has(bu,aq)then
local what,k=G.hit(W,at[1],at[2])if what=="recent"then G.pick(W,k)end
end
if(P(A_BUTTON)and not W.latch)or has(bu,aq)then return"keep"end
if(P(B_BUTTON)and not key)or P(Z_TRIG)or P(Y_BUTTON)then return"back"end
return nil
end
function G.ring_input(W,ai,aF,sx,sy,ca,bw,aM)if sx*sx+sy*sy>48*48 then
W.turn=(math.atan(sy,sx)/(2*math.pi))%1
end
local back=has(aF,L_CBUTTONS or 0x0002)or has(aF,L_JPAD or 0x0200)
local on=has(aF,R_CBUTTONS or 0x0001)or has(aF,R_JPAD or 0x0100)
local dir=(on and 1 or 0)-(back and 1 or 0)if dir~=0 then
W.held=(W.held or 0)+1
if W.held==1 or(W.held>G.REPEAT_AFTER and W.held%2==0)then
W.turn=(W.turn+dir*G.RING_STEP)%1
if W.held==1 and OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("slider_step")end
end
else
W.held=0
end
if aM~=0 then W.turn=(W.turn+(aM>0 and 1 or-1)*G.RING_STEP)%1 end
if ai(X_BUTTON)then W.turn=0 end
local key=aD()
local at=W.mouseAt
local a5=key and at~=nil and ai(B_BUTTON)if at~=nil and(has(bw,ao)or a5)then
local B=G.ring_box(X(W))if aw(B,at[1],at[2])then
W.turn=W.fromTurn or W.turn
return"back"end
if at[1]>=B.x and at[1]<=B.x+B.w and at[2]>=B.y and at[2]<=B.foot.y then
if has(bw,ao)then W.drag="ring"else G.ring_drag_to(W,at[1],at[2])end
end
end
if W.drag~=nil then
if not has(ca,ao)then W.drag=nil
elseif at~=nil then G.ring_drag_to(W,at[1],at[2])end
end
if(ai(A_BUTTON)and not W.latch)or has(bw,aq)then return"keep"end
if(ai(B_BUTTON)and not key)or ai(Z_TRIG)or ai(Y_BUTTON)then
W.turn=W.fromTurn or W.turn
return"back"end
return nil
end
function G.legend_rows(kind,aS,aj)
local key=aD()if kind~="ring"and aS then
local rows=G.legend_rows(kind,false,aj)
local button=key and not aj
table.insert(rows,4,{button and{"X",{pad="X",mouse="left"}}or"X",OF.lang.t(button and"Reset - or its button"or"Reset")})return rows
end
if kind=="ring"then
if key then
return{{{{pad="STICK",key="Move"},{pad="STICK",mouse="left"}},OF.lang.t("Point the ring - or drag")},{{"C<","C>",{pad="STICK",mouse="scroll"}},OF.lang.t("A step")},{"X",OF.lang.t("Back to normal")},{{"A",{pad="A",mouse="right"}},OF.lang.t("Keep it")},{{"Z",{pad="B",mouse="left"}},OF.lang.t("Back - or the X")},}end
return{{{pad="STICK",key="Move"},OF.lang.t("Point the ring")},{{"C<","C>"},OF.lang.t("A step")},{"X",OF.lang.t("Back to normal")},{"A",OF.lang.t("Keep it")},{"B",OF.lang.t("Back without it")},}end
if key then
return{{{{pad="STICK",key="Move"},{pad="STICK",mouse="left"}},OF.lang.t("Colour - click or drag")},{{"C^","Cv",{pad="STICK",mouse="scroll"}},OF.lang.t("Brightness - or the bar")},{{"L","R",{pad="L",mouse="left"}},
OF.lang.t(aj and"Presets - a click, a right click keeps"or"Earlier colours - a click, a right click keeps")},{{"A",{pad="A",mouse="right"}},OF.lang.t("Keep it")},{{"Z",{pad="B",mouse="left"}},OF.lang.t("Back - or the X")},}end
return{{{pad="STICK",key="Move"},OF.lang.t("Colour")},{{"C^","Cv"},OF.lang.t("Brightness")},{{"L","R"},OF.lang.t(aj and"Presets, earlier colours"or"Earlier colours")},{"A",OF.lang.t("Keep it")},{"B",OF.lang.t("Back without it")},}end
local function aU(g)if type(g)=="table"and g[1]~=nil and g.pad==nil then return g end
return{g}end
function G.draw_legend(H_,F,rows)
local bi=H_.glyph_set()
local size=H_.HINT_SIZE
local line=size+6
local ay=math.ceil(#rows/2)
local function aB(row)
local w=0
for j,g in ipairs(aU(row[1]))do
if j>1 then w=w+H_.S.s1 end
w=w+H_.glyph_width(g,size,bi)end
return w
end
local az=0
for i=1,ay do
local row=rows[i]az=math.max(az,aB(row)+H_.S.s2+H_.ink_width(row[2],"caption"))end
local bx=F.x+math.max(math.floor(F.w/2),math.floor(az+H_.S.s6))for i,row in ipairs(rows)do
local x=i<=ay and F.x or bx
local y=F.y+((i-1)%ay)*line
local gx=x
for j,g in ipairs(aU(row[1]))do
if j>1 then gx=gx+H_.S.s1 end
gx=gx+H_.glyph(g,gx,y,size,255,bi)end
H_.text_mid(row[2],gx+H_.S.s2,y+size/2,TK("caption"),"ink",235,"left")end
end
function G.ring_rows(bz,cx,cy,bj,aG,c,aH)
local am=0
local top,bottom=math.floor(cy-aG),math.ceil(cy+aG)for y=top,bottom-1 do
local dy=(y+0.5)-cy
local aV=aG*aG-dy*dy
if aV>0 then
local xo=math.sqrt(aV)
local aW=bj*bj-dy*dy
if aW>0 then
local xi=math.sqrt(aW)bz.rect(cx-xo,y,xo-xi,1,c,aH)bz.rect(cx+xi,y,xo-xi,1,c,aH)am=am+2
else
bz.rect(cx-xo,y,2*xo,1,c,aH)am=am+1
end
end
end
return am
end
function G.draw_disc(bA,bT,bU,r,bk)
local aI=OF.util.asks(bA,"art")and bA.art(G.ART)or nil
local v=math.floor(255*math.max(0,math.min(1,bk or 1))+0.5)if aI and type(djui_hud_render_texture)=="function"then
local restore=djui_hud_get_filter~=nil and djui_hud_get_filter()or nil
if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
djui_hud_set_color(v,v,v,255)
local a6=2*r
djui_hud_render_texture(aI,bT-r,bU-r,a6/(aI.width or 128),a6/(aI.height or 128))if djui_hud_set_filter~=nil and restore~=nil then djui_hud_set_filter(restore)end
return true
end
local av,a_=9,36
local a7=r/av
for i=1,av do
local s=(i-0.5)/av
local bl=(i-0.5)*a7
local size=math.max(4,a7+1)
local count=math.max(6,math.floor(a_*i/av+0.5))for k=0,count-1 do
local bn=k/count
local a=bn*2*math.pi
local cb,cg,cc=G.hsv(bn,s,bk or 1)bA.rect(bT+math.cos(a)*bl-size/2,bU-math.sin(a)*bl-size/2,size,size,{cb,cg,cc},255)end
end
return false
end
function G.pic(bB,name,x,y,w,h,c,bb)
local aJ=OF.util.asks(bB,"art")and bB.art(name)or nil
if not aJ or type(djui_hud_render_texture)~="function"then return false end
local r,g,b=bB.colour(c)
local restore=djui_hud_get_filter~=nil and djui_hud_get_filter()or nil
if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
djui_hud_set_color(byte(r),byte(g),byte(b),byte(bb or 255))djui_hud_render_texture(aJ,x,y,w/(aJ.width or 64),h/(aJ.height or 64))if djui_hud_set_filter~=nil and restore~=nil then djui_hud_set_filter(restore)end
return true
end
local function R(cd,name,ce,cf,r,c,bd)return G.pic(cd,name,ce-r,cf-r,2*r,2*r,c,bd)end
local function rim(bV,bW,bX,bY,a8,aX)if not R(bV,"of_hud_rim",bW,bX,a8,"outline",aX)then
G.ring_rows(bV,bW,bX,bY,a8,"outline",aX)end
end
local function a9(bC,bD,bE,r,hot)if not R(bC,"of_hud_knob",bD,bE,r,hot and"accent"or"ink",255)then
G.ring_rows(bC,bD,bE,r*0.62,r,"outline",235)G.ring_rows(bC,bD,bE,r*0.72,r*0.9,hot and"accent"or"ink",255)end
end
local function ag(bf,W,C)
local at=W.mouseAt
local over=at~=nil and at[1]>=C.x and at[1]<=C.x+C.w and at[2]>=C.y and at[2]<=C.y+C.h
bf.rect(C.x-2,C.y-2,C.w+4,C.h+4,"outline",230)bf.rect(C.x,C.y,C.w,C.h,over and"accent"or"shade",255)
local pad=math.floor(C.w*0.22)if not G.pic(bf,"of_hud_close",C.x+pad,C.y+pad,C.w-2*pad,C.h-2*pad,over and"shade"or"ink",255)then
bf.text_mid("X",C.x+C.w/2,C.y+C.h/2,TK("body"),over and"shade"or"ink",255,"center")end
end
local function swatch(bF,x,y,w,r,g,b,bo)bF.rect(x-2,y-2,w+4,w+4,bo and"accent"or"outline",bo and 255 or 200)bF.rect(x,y,w,w,{r,g,b},255)bF.rect(x,y,w,math.max(2,math.floor(w/6)),"ink",40)end
local function aA(W)
local bZ=OF.util.optional("djui_hud_get_mouse_x",nil)
local b_=OF.util.optional("djui_hud_get_mouse_y",nil)if type(bZ)=="number"and type(b_)=="number"then W.mouseAt={bZ,b_}end
end
function G.draw(W)
local N=OF.hud
if N==nil or W==nil then return false end
aC=W.spec~=nil and W.spec.rowFace==true
W.sw,W.sh=N.screen()aA(W)if W.kind=="ring"then return G.draw_ring(W)end
local B=layout(W,W.sw,W.sh)N.plate(B.x,B.y,B.w,B.h,{alpha=0.96,strip="accent"})N.text(W.title or OF.lang.t("COLOUR WHEEL"),B.x+16,B.y+14,"heading","accent",255)if aD()then ag(N,W,B.close)end
G.draw_disc(N,B.cx,B.cy,B.r,W.val)rim(N,B.cx,B.cy,B.r-1,B.r+3,235)
local at=W.wheelAt or{G.point(W.hue,W.sat)}a9(N,B.cx+at[1]*B.r,B.cy-at[2]*B.r,10,W.drag=="disc")
local fr,fg,fb=G.hsv(W.hue,W.sat,1)if not G.pic(N,"of_hud_ramp",B.val.x,B.val.y,B.val.w,B.val.h,{fr,fg,fb},255)then
local steps=48
for j=0,steps-1 do
local r,g,b=G.hsv(W.hue,W.sat,1-(j+0.5)/steps)N.rect(B.val.x,B.val.y+j*B.val.h/steps,B.val.w,B.val.h/steps+1,{r,g,b},255)end
end
local vy=B.val.y+(1-W.val)*B.val.h
N.rect(B.val.x-6,vy-3,B.val.w+12,6,"outline",235)N.rect(B.val.x-5,vy-2,B.val.w+10,4,W.drag=="bar"and"accent"or"ink",255)
local r,g,b=G.rgb(W)N.rect(B.new.x-2,B.new.y-2,B.new.w+4,B.new.h+B.old.h+4,"outline",220)N.rect(B.new.x,B.new.y,B.new.w,B.new.h,{r,g,b},255)
local from=W.from or{r,g,b}N.rect(B.old.x,B.old.y,B.old.w,B.old.h,{from[1],from[2],from[3]},255)N.text(OF.lang.t("new"),B.new.x+6,B.new.y+4,TK("caption"),"ink",220)N.text(OF.lang.t("before"),B.old.x+6,B.old.y+4,TK("caption"),"ink",200)
local np=J(W)if np>0 then
N.text(OF.lang.t("Presets"),B.preset.x,B.preset.y-20,TK("caption"),"mute",235)
local aN=W.pick~=nil and W.pick>=1 and W.pick<=np and W.presets[W.pick]or nil
if aN~=nil then
N.text(OF.lang.t(aN.name),B.preset.x,B.nameY,TK("caption"),"ink",235)end
end
N.text(OF.lang.t("Earlier colours"),B.recent.x,B.recent.y-(np>0 and 22 or 24),TK("caption"),"mute",235)
local n=aa(W)if n==0 then
N.text(OF.lang.t("none yet"),B.recent.x,B.recent.y+(np>0 and 2 or 4),TK("caption"),"mute",200)end
for k=1,np+n do
local ch,ci,size=G.swatch_at(B,W,k)
local cr,cj,ck=G.swatch_rgb(W,k)if cr~=nil then swatch(N,ch,ci,size,cr,cj,ck,W.pick==k)end
end
if ad(W)then
local aE=B.reset
local aO=W.mouseAt
local over=aO~=nil and aO[1]>=aE.x and aO[1]<=aE.x+aE.w and aO[2]>=aE.y and aO[2]<=aE.y+aE.h
N.rect(aE.x-2,aE.y-2,aE.w+4,aE.h+4,"outline",230)N.rect(aE.x,aE.y,aE.w,aE.h,over and"accent"or"shade",255)
local gw=N.glyph_width("X",N.HINT_SIZE,N.glyph_set())
local tw=N.ink_width(OF.lang.t("Reset"),"caption")
local bg=aE.x+math.floor((aE.w-gw-N.S.s2-tw)/2)bg=bg+N.glyph("X",bg,aE.y+math.floor((aE.h-N.HINT_SIZE)/2),N.HINT_SIZE,255,N.glyph_set())N.text_mid(OF.lang.t("Reset"),bg+N.S.s2,aE.y+aE.h/2,TK("caption"),over and"shade"or"ink",255,"left")end
G.draw_legend(N,B.foot,G.legend_rows("wheel",W.canReset,np>0))return true
end
G.SAMPLES={{name="grass",rgb={92,168,62}},{name="sky",rgb={112,160,238}},{name="brick",rgb={186,120,78}},{name="a red cap",rgb={222,36,40}},}
function G.draw_ring(W)
local U=OF.hud
local B=G.ring_box(W.sw,W.sh)U.plate(B.x,B.y,B.w,B.h,{alpha=0.96,strip="accent"})U.text(W.title or OF.lang.t("HUE"),B.x+16,B.y+14,"heading","accent",255)if aD()then ag(U,W,B.close)end
if not R(U,"of_hud_dot",B.cx,B.cy,B.rIn+2,"shade",255)then
G.ring_rows(U,B.cx,B.cy,0,B.rIn,"shade",255)end
if not R(U,"of_hud_huering",B.cx,B.cy,B.rOut,{255,255,255},255)then
G.draw_disc(U,B.cx,B.cy,B.rOut,1)G.ring_rows(U,B.cx,B.cy,0,B.rIn,"shade",255)end
rim(U,B.cx,B.cy,B.rIn-2,B.rIn+2,235)rim(U,B.cx,B.cy,B.rOut-1,B.rOut+3,235)U.rect(B.cx+B.rOut+5,B.cy-1,10,3,"mute",235)
local a=(W.turn or 0)*2*math.pi
local bp=(B.rIn+B.rOut)/2
local hx,hy=B.cx+math.cos(a)*bp,B.cy-math.sin(a)*bp
local hr,hg,hb=G.hsv(W.turn or 0,1,1)R(U,"of_hud_dot",hx,hy,11,{hr,hg,hb},255)a9(U,hx,hy,17,W.drag~=nil)
local ap,aY=58,6
local x0,y0=B.cx-ap-aY/2,B.cy-ap-aY/2
for i,s in ipairs(W.samples or G.SAMPLES)do
local tx=x0+((i-1)%2)*(ap+aY)
local ty=y0+math.floor((i-1)/2)*(ap+aY)
local r,g,b=G.turned(s.rgb[1],s.rgb[2],s.rgb[3],W.turn)U.rect(tx,ty,ap,ap,{r,g,b},255)U.rect(tx,ty,16,16,{s.rgb[1],s.rgb[2],s.rgb[3]},255)U.rect(tx+16,ty,1,17,"shade",200)U.rect(tx,ty+16,17,1,"shade",200)end
local L=B.list
local degrees=math.floor((W.turn or 0)*360+0.5)%360
U.text(OF.lang.fill("@ degrees round",degrees),L.x,L.y-2,TK("body"),"ink",255)U.text(OF.lang.t("before - after"),L.x,L.y+26,TK("caption"),"mute",235)for i,s in ipairs(W.samples or G.SAMPLES)do
local y=L.y+52+(i-1)*40
local r,g,b=G.turned(s.rgb[1],s.rgb[2],s.rgb[3],W.turn)swatch(U,L.x,y,26,s.rgb[1],s.rgb[2],s.rgb[3],false)swatch(U,L.x+36,y,26,r,g,b,false)U.text_mid(OF.lang.t(s.name),L.x+72,y+13,TK("caption"),"ink",230,"left")end
G.draw_legend(U,B.foot,G.legend_rows("ring"))return true
end
G.screen=G.screen or{open=false}
function G.open_screen(spec)
local W={open=true,spec=spec}if spec.kind=="ring"then G.start_ring(W,spec.turn,spec)else
local c=spec.rgb or{255,255,255}G.start(W,c[1],c[2],c[3],spec)end
local b0=OF.panel
W.menu=b0~=nil and b0.open==true
if W.menu and type(b0.close)=="function"then b0.close()end
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("cwheel",true)end
if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("open")end
G.screen=W
return true
end
function G.screen_open()return G.screen~=nil and G.screen.open==true end
local function ah(W,aP)W.open=false
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("cwheel",false)end
local spec=W.spec or{}if aP=="reset"then
if type(spec.reset)=="function"then pcall(spec.reset)end
if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("select")end
elseif aP=="keep"then
if W.kind=="ring"then
if type(spec.keep)=="function"then pcall(spec.keep,W.turn)end
else
local r,g,b=G.rgb(W)G.remember(r,g,b)if type(spec.keep)=="function"then pcall(spec.keep,r,g,b)end
end
if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("select")end
else
if type(spec.back)=="function"then pcall(spec.back)end
if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("back")end
end
W.reopen=W.menu
end
function G.screen_input(m)
local W=G.screen
if W==nil or m==nil or m.controller==nil then return end
if W.open then
if OF.util.asks(OF.input,"hold_dpad")then OF.input.hold_dpad("cwheel",true)end
local aQ=G.input(W,m)if aQ~=nil then ah(W,aQ)end
return
end
if W.reopen then
local c=m.controller
local bG=(c.buttonDown or 0)&(A_BUTTON|B_BUTTON|Z_TRIG|Y_BUTTON)~=0 or T()~=0
if bG then
for _,b in ipairs({A_BUTTON,B_BUTTON,Z_TRIG,Y_BUTTON})do
if OF.util.asks(OF.input,"take")then OF.input.take(m,b)end
end
return
end
W.reopen=false
if OF.panel~=nil and type(OF.panel.show)=="function"and not OF.panel.open then OF.panel.show()end
end
end
function G.draw_screen()
local W=G.screen
if W==nil or not W.open then return false end
return G.draw(W)end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or(m.playerIndex or 0)~=0 then return end
G.screen_input(m)end,{group="any",seat=OF.LOCAL_MARIO,pad=true})hook_event(HOOK_ON_HUD_RENDER,function()if OF.util.menu_has_screen()then return end
if G.screen_open()then G.draw_screen()end
end,{group="any"})hook_event(HOOK_ON_LEVEL_INIT,function()
local W=G.screen
if W~=nil and W.open then ah(W,"back")W.reopen=false end
end,{group="any"})
