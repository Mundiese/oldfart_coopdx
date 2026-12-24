OF=OF or{}
OF.edgepause=OF.edgepause or{}
local P=OF.edgepause
local floor,min,R=math.floor,math.min,math.max
local function cut()return OF.edge end
local function E()return OF.edgeend end
P.G={edge=670,L=96,eyebrow=120,title=150,line=330,stars=368,rows=412,rowX=72,
rowW=560,lit=72,row=60,gap=12,bottom=980,card=1296,cardW=560}
function P.offers(a4)
return a4=="hub"or a4=="course"
end
P.KEY={pad="Y",key="Y"}
local function star(x,y,s,taken,a,coin)
local C=cut()
local bk=OF.pause
local key=taken and"full"or"open"
local ak=bk.glyph(key)
if coin then C.rect(x-3,y-3,s+6,s+6,taken and C.ACC or C.TRACK,(taken and 0.3 or 0.6)*a)end
if ak==nil then
C.para(x+s*0.2,y+s*0.2,s*0.6,s*0.6,s*0.15,taken and C.ACC or C.MUTE,a)
return
end
local bl=bk.GLYPH_INK[key]or{0,ak.width,0,ak.height}
local kx,ky=s/ak.width,s/ak.height
local dx=(ak.width/2-(bl[1]+bl[2])/2)*kx
local dy=(ak.height/2-(bl[3]+bl[4])/2)*ky
C.art(ak,x+dx,y+dy,s,s,taken and C.ACC or C.MUTE,taken and a or 0.8*a)
end
P.star=star
P.STAR_ROW=6
P.STAR_MOST=12
local function aq(entry,s,bn)
local n=min(#entry.stars,P.STAR_MOST)
local w=n*(s+bn)
if n>P.STAR_ROW then w=w+bn end
if entry.coinStar~=nil then w=w+bn+s+bn end
return w
end
P.star_line_w=aq
local function a5(entry,x,b0,s,aK,a,bX,room)
if room~=nil then
local w=aq(entry,s,aK)
if w>room and w>0 then
local k=room/w
s,aK=s*k,aK*k
end
end
local at=x
local n=min(#entry.stars,P.STAR_MOST)
local cc=R(2,floor(s/9))
for i=1,n do
if i==P.STAR_ROW+1 then at=at+aK end
if bX~=nil and i==bX then
cut().rect(at-2,b0+s/2+4,s+4,cc,cut().ACC,a)
end
star(at,b0-s/2,s,entry.stars[i],a)
at=at+s+aK
end
if entry.coinStar~=nil then
at=at+aK
star(at,b0-s/2,s,entry.coinStar,a,true)
at=at+s+aK
end
return at
end
function P.grid_w(s,bo)
return P.STAR_MOST*(s+bo)+bo+bo+s+3*bo
end
function P.star_grid(entry,x,cd,s,a6,a)
local n=min(#entry.stars,P.STAR_MOST)
for i=1,n do
local cz=x+(i-1)*(s+a6)+(i>P.STAR_ROW and a6 or 0)
star(cz,cd-s/2,s,entry.stars[i],a)
end
if entry.coinStar~=nil then
star(x+P.STAR_MOST*(s+a6)+a6+a6,cd-s/2,s,entry.coinStar,a,true)
end
end
local function aQ(n,top,u)
local b1=P.G
local need=(b1.lit+(n-1)*b1.row+(n-1)*b1.gap)*u
local room=(b1.bottom*u)-top
local s=need>room and room/need or 1
return b1.lit*u*s,b1.row*u*s,b1.gap*u*s,s
end
local ag={}
local function bb(b2,band,u,k)
local C=cut()
local bC=C.k
C.k=1
C.rect(0,0,b2,band,C.INK,1)
C.k=bC
C.rect(0,band,b2,4*u,C.ACC,k)
C.brand(40*u,band/2-C.CAP_MID*0.5*u,u,nil,k)
C.k=1
local ch=40*u
local label=E().UP("Options")
local lw=C.width(label,0.44*u)
local b3=OF.pause.PAD_KEY~=nil and{pad="R",key=OF.pause.PAD_KEY.R}or"shoot"
P.rHint=P.rHint or b3
local gw=C.glyph_width(P.rHint,nil,ch)
local hx=b2-40*u-lw-12*u-gw
local hy=floor(band/2-ch/2)
C.glyph(P.rHint,nil,hx,hy,ch,1)
C.text_cap(label,hx+gw+12*u,hy+ch/2,0.44*u,C.PAPER,1)
C.k=bC
ag.x,ag.y,ag.w,ag.h=hx,hy,gw+12*u+lw,ch
return ag
end
local ap={
rows={{key="A",label="Choose"},{key="^v",label="Move"},{key="B",label="Back"}},
rowsTracker={{key="A",label="Choose"},{key="^v",label="Move"},{key="B",label="Back"},
{action=P.KEY,label="Star tracker"}},
tracker={{key="^v",label="Scroll"},{key="B",label="Back"}},
diff={{key="A",label="Change in the menu"},{key="^v",label="Scroll"},{key="B",label="Back"}},
rowsScroll={{key="A",label="Choose"},{key="^v",label="Move"},{key="B",label="Back"},
{action={pad="RStick",key="Wheel"},label="Scroll"}},
}
P.HINTS=ap
local aw,ab={},0
local function kept(key)
return aw[key]
end
local function keep(key,text)
if ab>256 then aw,ab={},0 end
aw[key]=text
ab=ab+1
return text
end
local function aR(title,bz,line,u,k,ce)
local C=cut()
local bY=P.G
local dx=P.dx or 0
C.slab(bY.edge*u+dx*3,540*u,u,0.95*k)
C.text(bz,bY.L*u+dx,bY.eyebrow*u,0.5*u,C.ACC,k)
local t=1
if OF.hud~=nil and type(OF.hud.calm)=="function"and OF.hud.calm()~=true then
t=C.clamp01((ce or 30)/9)
end
local saved=C.k
C.k=saved*k
local b4=E().headline_under(title,bY.L*u+dx,(bY.eyebrow+30)*u,u,t,1.6,440,6)
C.k=saved
local ly=R(bY.line*u,b4+20*u)
if line~=nil and line~=""then
C.text(C.fit(line,0.38*u,560*u),bY.L*u+dx,ly,0.38*u,C.PAPER,k)
end
return ly-bY.line*u
end
local function a7(aS,bA,top,u,k,aD)
local C=cut()
local cA=P.G
local bO=OF.pause
local n=#aS
local b5,b6,bD,s=aQ(n,top,u)
local x,w=cA.rowX*u+(P.dx or 0),cA.rowW*u
local y=top
local rows=aD.rows
for i=#rows,n+1,-1 do rows[i]=nil end
for i=1,n do
local aa=bA(aS[i])
local bE=i==bO.line
local h=bE and b5 or b6
local bp=y+h/2
local al=aa.disabled~=nil
local value=nil
if al then value=aa.lockWord
elseif aa.kind=="choice"and aa.options~=nil then value=aa.options[aa.index or 1]end
local vw=0
if bE then
C.lit(x,y,w,h,20*u,k)
local cs=32*u*s
C.quad("chev",x+30*u,bp-cs/2,cs,cs,al and C.MUTE or C.ACC,k)
end
if value~=nil and value~=""then
vw=C.text_cap_right(E().UP(value),x+w-28*u,bp,0.36*u*R(0.8,s),
al and C.MUTE or C.ACC,k)+20*u
end
local tx=cA.L*u+40*u
local room=x+w-28*u-vw-tx
if bE then
local sc=C.fit_scale(E().UP(aa.name),0.62*u*R(0.8,s),room,0.36*u)
C.text_cap(C.fit(E().UP(aa.name),sc,room),tx,bp,sc,al and C.MUTE or C.ACC,k)
E().mark("pause",x,y,w,h)
else
C.text_cap(C.fit(aa.name,0.5*u*R(0.8,s),room),tx,bp,0.5*u*R(0.8,s),
al and C.MUTE or C.PAPER,k)
end
local box=rows[i]or{}
rows[i]=box
box.x,box.y,box.w,box.h,box.name,box.reason=x,y,w,h,aa.name,aa.disabled
y=y+h+bD
end
aD.options=aD.options or{}
aD.options.x,aD.options.y,aD.options.w,aD.options.h=x,top,w,y-bD-top
aD.bottom=y-bD
end
P.BOTH_GAP=6
local function aE(az)
return type(az)=="table"and az.pad~=nil and az.pad==az.key
end
function P.both_width(aL,bq,u)
local C=cut()
local cf=C.glyph_width(aL,"pad",bq)
if aE(aL)then return cf end
return cf+P.BOTH_GAP*u+C.glyph_width(aL,"kbm",bq)
end
function P.both_glyph(aM,x,y,br,a,u)
local C=cut()
local wp=C.glyph(aM,"pad",x,y,br,a)
if aE(aM)then return wp end
local wk=C.glyph(aM,"kbm",x+wp+P.BOTH_GAP*u,y,br,a)
return wp+P.BOTH_GAP*u+wk
end
local U={}
local function op(n,kind,text,xo,dy,bF)
local e=U[n]or{}
U[n]=e
e.kind,e.text,e.xo,e.dy,e.action=kind,text,xo,dy,bF
return n
end
P.cardOps=U
P.ruleLines,P.cells=U,U
local function bd(card,list,u,aX,f)
local C=cut()
local H=OF.hud
local n,y=0,0
local bP=0.74*u*f
local aj=30*u*f
local bQ=38*u*f
local aY=24*u
local room=aX-aY
local function aB(word)
if n>0 then y=y+14*u*f end
n=op(n+1,"head",E().UP(word),0,y)
y=y+bQ
end
local function lines(text,kind)
local aT=E().wrap_kept(OF.input.button_text(OF.lang.t(text)),bP,room,nil)
for j=1,#aT do
n=op(n+1,(j==1 and kind=="rule")and"rule"or"line",aT[j],aY,y)
y=y+aj
end
end
if card.what~=nil and card.what~=""then
aB("What to do")
lines(card.what,"line")
end
local rest=card.what~=nil and card.notes or card.rules
if(card.win~=nil and card.win~="")or(rest~=nil and#rest>0)then
aB("How to win")
if card.win~=nil and card.win~=""then lines(card.win,"line")end
for _,rule in ipairs(rest or{})do
lines(rule,"rule")
end
end
if#list>0 then
aB("Controls")
local aF=34*u*f
local col=0
for i=1,#list do
if list[i][1]~=nil then col=R(col,P.both_width(list[i][1],aF,u))end
end
col=min(col,aX*0.46)
local a8=col+16*u
for i=1,#list do
local bf=list[i]
local word=OF.lang.t(bf[2]or"")
if OF.util.asks(H,"say_buttons")then word=H.say_buttons(word)end
if bf[1]~=nil then
local aC=E().wrap_kept(word,bP,aX-a8,nil)
n=op(n+1,"chip",nil,0,y,bf[1])
local top=y+(aF-aj)/2
for j=1,#aC do
n=op(n+1,"line",aC[j],a8,top+(j-1)*aj)
end
y=y+R(aF,(aF-aj)/2+#aC*aj)+10*u*f
else
local aU=E().wrap_kept(word,bP,room,nil)
for j=1,#aU do
n=op(n+1,j==1 and"rule"or"line",aU[j],aY,y)
y=y+aj
end
y=y+10*u*f
end
end
end
for i=#U,n+1,-1 do U[i]=nil end
return y,bP,aj
end
P.CARD_SIZE=1.15
P.cardScroll={most=0}
local function aZ(card,list,u,k,cB,bZ)
local C=cut()
local cF=P.G
local T=OF.pause
local x,w=cF.card*u,cF.cardW*u
local aV=C.GRID.CP*u
local y=120*u
local bR=w-2*aV
local most=cB-120*u-y
local f=P.CARD_SIZE
local a_,cC,bs=bd(card,list,u,bR,f)
local h=min(most,168*u+a_+24*u)
local ad=C.card(x,y,w,h,u,k,E().UP("The round"),E().UP("How to play"))
local am=R(0,y+h-24*u-ad)
local over=R(0,a_-am)
P.cardScroll.most=over/u
if bZ~=nil then
bZ.box={x=x,y=ad,w=w,h=am,view=am/u,content=a_/u}
end
local aG=0
if T~=nil then
T.scrollY=R(0,min(over/u,T.scrollY or 0))
T.scrollShown=R(0,min(over/u,T.scrollShown or 0))
T.scrollShown=T.scrollShown+(T.scrollY-T.scrollShown)*0.45
if math.abs(T.scrollY-T.scrollShown)<0.5 then T.scrollShown=T.scrollY end
aG=T.scrollShown*u
end
P.cardScroll.shown=aG
local aN,ae=ad,nil
local bt=34*u*f
local bg=ad+am
for i=1,#U do
local e=U[i]
local ty=ad+e.dy-aG
local eh=e.kind=="chip"and bt or bs
if ty>=ad-0.5 and ty+eh<=bg+0.5 then
if e.kind=="head"then
if e.text==E().UP("Controls")then ae=ty end
C.text(e.text,x+aV,ty,0.4*u*f,C.HOT,k)
elseif e.kind=="chip"then
P.both_glyph(e.action,x+aV,ty,bt,k,u)
else
if e.kind=="rule"then C.para(x+aV+4*u,ty+10*u*f,11*u*f,11*u*f,3*u,C.HOT,k)end
C.special(e.text,x+aV+e.xo,ty,cC,C.INK,k)
end
if ae==nil then aN=ty+bs end
end
end
if over>0 then
local rx=x+w-aV/2-4*u
C.rect(rx,ad,8*u,am,C.TRACK,k)
local bG=R(40*u,am*am/a_)
C.rect(rx,ad+(am-bG)*(aG/over),8*u,bG,C.ACC,k)
end
return x,y,w,h,aN,ae or(y+h)
end
local function aO(entry)
local bS=OF.pause
if entry==nil then return E().UP("Course"),nil end
local title=E().UP(entry.name or"")
local aW=entry.act
local line=nil
if aW~=nil and entry.names~=nil and entry.names[aW]~=nil then
local key="act"..tostring(aW).."\0"..tostring(entry.names[aW])
line=kept(key)or keep(key,E().UP(OF.lang.t("Star")).." "..tostring(aW).."  -  "
..E().UP(entry.names[aW]))
else
local got,most=bS.taken_in(entry)
local key="stars"..got.."/"..most
line=kept(key)or keep(key,E().UP(OF.lang.t("Stars in this course")).."  "..got.." / "..most)
end
return title,line
end
local function bh(rows)
local got,most=0,0
for _,row in ipairs(rows)do
if row.kind=="head"then got,most=got+row.got,most+row.most end
end
local key="hub"..got.."/"..most
return kept(key)or keep(key,E().UP(OF.lang.t("Stars")).."  "..got.." / "..most),got
end
local cg={rows={},screen={},band={},title={}}
local a9={card={},rules={},controls={}}
function P.render(X,a,m)
local C=cut()
local O=OF.pause
local H=OF.hud
local u,sw,sh=C.unit()
local k=min(1,a/255)
C.begin(k,u)
local G=cg
G.kind=X
G.screen.w,G.screen.h=sw,sh
G.box,G.lines,G.tracker=nil,nil,nil
G.card,G.rules,G.controls=nil,nil,nil
C.rect(0,0,sw,sh,C.INK,0.35)
local band=O.BAND
if H~=nil and type(H.cap)=="function"then
local _,_,b7=H.cap("title",1,"A")
band=R(O.BAND,H.MARGIN+8+b7+H.S.s3)
end
local title,line
local bB=E().UP("Paused")
local card,mode=nil,nil
if X=="mode"then
card,mode=O.mode_card()
title=E().UP(card~=nil and card.name or"")
line=nil
elseif X=="hub"then
local rows=O.rows_now or O.overview()
title=E().UP(OF.lang.t("Castle"))
line=bh(rows)
else
local entry=O.tracker()
G.tracker={entry=entry}
title,line=aO(entry)
end
local want=((O.tracking and P.offers(X))or O.diffing)and 1 or 0
local t=P.swap_t(want)
G.swap=t
local rows=G.rows
if t>0.001 then
if O.diffing then
P.draw_diff(title,u,sw,sh,k*t,G,band,(1-t)*60*u)
else
P.draw_tracker(title,u,sw,sh,k*t,G,band,(1-t)*60*u)
end
end
if t>=0.999 or want==1 then
for i=#rows,1,-1 do rows[i]=nil end
end
if t<0.999 then
local kp=k*(1-t)
P.dx=-t*240*u
local a0=aR(title,bB,line,u,kp,O.age)
local top=P.G.rows*u+a0
if X=="course"and G.tracker.entry~=nil then
local entry=G.tracker.entry
local room=nil
if entry.kind~="secret"then
local key="coins"..tostring(entry.coinsNow or 0).."/"..tostring(entry.coins or 0)
local coins=kept(key)or keep(key,E().UP(OF.lang.t("Coins")).." "
..tostring(entry.coinsNow or 0).."   "..E().UP(OF.lang.t("Best")).." "
..tostring(entry.coins or 0))
local cD=C.text_cap_right(coins,(P.G.rowX+P.G.rowW)*u+P.dx,P.G.stars*u+a0,
0.36*u,C.ACC,kp)
room=(P.G.rowX+P.G.rowW)*u-cD-24*u-P.G.L*u
end
a5(entry,P.G.L*u+P.dx,P.G.stars*u+a0,28*u,8*u,kp,entry.act,room)
elseif X=="mode"and card~=nil then
local list=O.mode_controls(mode)
local cx,bT,cw,ci,bi,av=aZ(card,list,u,kp,sh,G)
local B=a9
B.card.x,B.card.y,B.card.w,B.card.h=cx,bT,cw,ci
B.rules.x,B.rules.y,B.rules.w,B.rules.h=cx,bT,cw,bi-bT
B.controls.x,B.controls.y,B.controls.w,B.controls.h=cx,av,cw,bT+ci-av
G.card,G.rules,G.controls=B.card,B.rules,B.controls
local aH=card.round
if card.what==nil then aH=card.objective end
if aH~=nil and aH~=""then
C.text(C.fit(E().UP(OF.lang.t(aH)),0.38*u,560*u),P.G.L*u+P.dx,
P.G.line*u+a0,0.38*u,C.PAPER,kp)
end
end
local note=OF.util.asks(O,"sub_note")and O.sub_note()or nil
G.note=nil
if note~=nil then
local nx,ny=P.G.L*u+40*u+P.dx,top+14*u
local room=(P.G.rowX+P.G.rowW)*u-28*u-(P.G.L*u+40*u)
local bU=C.fit(E().UP(OF.lang.t(note)),0.36*u,room)
C.rect(nx-24*u,ny-4*u,8*u,8*u,C.ACC,kp)
C.text_cap(bU,nx,ny,0.36*u,C.ACC,kp)
G.note={x=nx,y=ny-12*u,w=room,h=24*u,text=note}
top=top+40*u
end
local saved=rows
if want==1 then G.rows=P.ghostRows end
a7(O.options(m),P.item_of,top,u,kp,G)
G.rows=saved
P.dx=0
end
local b8=bb(sw,band,u,k)
G.band.h,G.band.hint=band,b8
G.title.y,G.title.h,G.title.text=P.G.title*u,120*u,title
G.title.x,G.title.w=P.G.L*u,(P.G.edge-P.G.L)*u
local bV=want==1 and(O.diffing and ap.diff or ap.tracker)
or(P.offers(X)and ap.rowsTracker
or((X=="mode"and G.card~=nil and P.cardScroll.most>0)and ap.rowsScroll
or ap.rows))
C.keybar(bV,u,sw,sh,k)
E().mark("pausescreen",nil)
C.finish()
return G
end
P.item_of=nil
P.ghostRows={}
P.dx=0
P.SWAP=9
local ao={want=0,frames=99}
function P.swap_t(want)
if ao.want~=want then ao.want,ao.frames=want,0 end
ao.frames=ao.frames+1
local H=OF.hud
if H~=nil and type(H.calm)=="function"and H.calm()==true then return want end
local e=cut().out_cubic(min(1,ao.frames/P.SWAP))
return want==1 and e or 1-e
end
function P.swap_reset(want)
ao.want,ao.frames=want or 0,99
end
local TR={w=1240,top=96,bottom=972,row=44,head=60,note=40,pad=24}
P.TR=TR
function P.draw_tracker(title,u,cj,cG,k,bH,band,a1)
local C=cut()
local J=OF.pause
local w=min(TR.w*u,cj-80*u)
local x=floor((cj-w)/2)
a1=a1 or 0
local ey=R(TR.top*u,band+20*u)+a1
C.text(E().UP("Paused").."  -  "..title,x,ey,0.42*u,C.ACC,k)
local saved=C.k
C.k=saved*k
local b9=E().headline_under(E().UP("Star tracker"),x,ey+26*u,u,1,1.1,520,6)
C.k=saved
local y=b9+20*u
local h=TR.bottom*u+a1-y
C.rect(x,y,w,h,C.INK,0.94*k)
C.rect(x,y,w,6*u,C.ACC,k)
local rows=J.rows_now or J.overview()
J.rows_now=rows
local here=bH.tracker~=nil and bH.tracker.entry or nil
local B=J.BOX
local bI,ah=J.overview_layout(rows)
local scale=TR.row*u/B.row
local ax=h-2*TR.pad*u
ah=ah*scale
bH.box={x=x,y=y,w=w,h=h,view=ax/scale,content=ah/scale}
local most=R(0,ah-ax)
J.scrollY=R(0,min(most/scale,J.scrollY))
J.scrollShown=R(0,min(most/scale,J.scrollShown))
J.scrollShown=J.scrollShown+(J.scrollY-J.scrollShown)*0.45
if math.abs(J.scrollY-J.scrollShown)<0.5 then J.scrollShown=J.scrollY end
local aA,aP=y+TR.pad*u,y+TR.pad*u+ax
local ck,cl=x+TR.pad*u,w-2*TR.pad*u-24*u
local aI=J.scrollShown*scale
for i,row in ipairs(rows)do
local top=aA+bI[i].top*scale-aI
local rh=bI[i].h*scale
if top>=aA-0.5 and top+rh<=aP+0.5 then
local edge=math.huge
if aI>0.5 then edge=min(edge,top-aA)end
if aI<most-0.5 then edge=min(edge,aP-top-rh)end
local la=k*R(0.25,min(1,(edge+6*u)/(40*u)))
P.tracker_line(row,ck,top,cl,rh,la,u,here)
end
end
if most>0 then
local cm=x+w-TR.pad*u-8*u
C.rect(cm,aA,8*u,ax,C.TRACK,k)
local bJ=R(40*u,ax*ax/ah)
C.rect(cm,aA+(ax-bJ)*(aI/most),8*u,bJ,C.ACC,k)
end
end
function P.draw_diff(title,u,cn,cH,k,co,band,a2)
local C=cut()
local N=OF.pause
local w=min(TR.w*u,cn-80*u)
local x=floor((cn-w)/2)
a2=a2 or 0
local cp=R(TR.top*u,band+20*u)+a2
C.text(E().UP("Paused").."  -  "..title,x,cp,0.42*u,C.ACC,k)
local saved=C.k
C.k=saved*k
local ca=E().headline_under(E().UP("What is different"),x,cp+26*u,u,1,1.1,520,6)
C.k=saved
local y=ca+20*u
local h=TR.bottom*u+a2-y
C.rect(x,y,w,h,C.INK,0.94*k)
C.rect(x,y,w,6*u,C.ACC,k)
local rows=N.diff_now or N.diff_rows()
N.diff_now=rows
local B=N.BOX
local bK,ai=N.overview_layout(rows)
local scale=TR.row*u/B.row
local ay=h-2*TR.pad*u
ai=ai*scale
co.box={x=x,y=y,w=w,h=h,view=ay/scale,content=ai/scale}
local most=R(0,ai-ay)
N.scrollY=R(0,min(most/scale,N.scrollY))
N.scrollShown=R(0,min(most/scale,N.scrollShown))
N.scrollShown=N.scrollShown+(N.scrollY-N.scrollShown)*0.45
if math.abs(N.scrollY-N.scrollShown)<0.5 then N.scrollShown=N.scrollY end
local aJ,bj=y+TR.pad*u,y+TR.pad*u+ay
local cq,cr=x+TR.pad*u,w-2*TR.pad*u-24*u
local bu=N.scrollShown*scale
for i,row in ipairs(rows)do
local top=aJ+bK[i].top*scale-bu
local ct=bK[i].h*scale
if top>=aJ-0.5 and top+ct<=bj+0.5 then
P.diff_line(row,cq,top,cr,ct,k,u)
end
end
if most>0 then
local cu=x+w-TR.pad*u-8*u
C.rect(cu,aJ,8*u,ay,C.TRACK,k)
local bL=R(40*u,ay*ay/ai)
C.rect(cu,aJ+(ay-bL)*(bu/most),8*u,bL,C.ACC,k)
end
end
function P.diff_line(row,x,top,w,h,a,u)
local C=cut()
local bM=top+h/2
if row.kind=="head"then
C.text_cap(E().UP(OF.lang.t(row.name)),x+8*u,bM+6*u,0.44*u,C.HOT,a)
return
end
if row.kind=="note"then
C.special(OF.lang.t(row.name),x+8*u,bM-12*u,0.8*u,C.MUTE,a)
return
end
C.para(x,top+3*u,w,h-6*u,12*u,C.CELL,0.9*a)
local bw=x+w-20*u
local nw=C.text_cap_right(C.fit(OF.lang.t(row.now),0.42*u,w*0.34),bw,bM,0.42*u,C.ACC,a)
local key="fresh\0"..tostring(row.rest)
local bW=kept(key)or keep(key,OF.lang.fill("fresh: @",OF.lang.t(row.rest)))
local fx=bw-nw-28*u
local fw=C.text_cap_right(C.fit(bW,0.32*u,w*0.26),fx,bM,0.32*u,C.MUTE,a)
local cv=x+24*u
C.text_cap(C.fit(OF.lang.t(row.name),0.42*u,fx-fw-24*u-cv),cv,bM,0.42*u,C.PAPER,a)
end
function P.tracker_line(row,x,top,w,h,a,u,here)
local C=cut()
local bx=OF.pause
local cy=top+h/2
if row.kind=="head"then
C.text_cap(E().UP(OF.lang.t(row.name)),x+8*u,cy+6*u,0.44*u,C.HOT,a)
local key="n"..row.got.."/"..row.most
local count=kept(key)or keep(key,row.got.." / "..row.most)
local cE=C.text_cap_right(count,x+w-8*u,cy+6*u,0.44*u,
(row.got>=row.most and row.most>0)and C.ACC or C.PAPER,a)
star(x+w-8*u-cE-34*u,cy+6*u-13*u,26*u,true,a)
return
end
if row.kind=="note"then
C.special(OF.lang.t(row.name),x+8*u,cy-12*u,0.8*u,C.MUTE,a)
return
end
local mine=here~=nil and here.name==row.name and here.kind==row.kind
local ph=h-6*u
if mine then
C.lit(x,top+3*u,w,ph,12*u,a)
else
C.para(x,top+3*u,w,ph,12*u,C.CELL,0.9*a)
end
local got,most=bx.taken_in(row)
local full=got==most and most>0
local cb=x+24*u
if row.number~=nil then
C.numtag(E().NUM(row.number),x+16*u,cy-14*u,48*u,28*u,0.32*u,C.INK,
(full or mine)and C.ACC or C.PAPER,a,8*u)
cb=x+80*u
end
local size,b_=26*u,6*u
local ba=96*u
local a3=x+w-20*u
local sx=a3-ba-P.grid_w(size,b_)
C.text_cap(C.fit(OF.lang.t(row.name),0.42*u,sx-cb-16*u),cb,cy,0.42*u,
mine and C.ACC or(full and C.PAPER or C.SOFT),a)
P.star_grid(row,sx,cy,size,b_,a)
if row.kind~="secret"then
local coins=E().NUM(row.coins or 0)
C.text_cap_right(coins,a3,cy,0.42*u,(row.coins or 0)>0 and C.PAPER or C.MUTE,a)
local bN=bx.glyph("coin")
if bN~=nil then
C.art(bN,a3-ba+8*u,cy-11*u,22*u,22*u,C.ACC,(row.coins or 0)>0 and a or 0.5*a)
end
end
end
function P.ready()
return true
end
