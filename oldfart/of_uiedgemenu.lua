OF=OF or{}
OF.edgemenu=OF.edgemenu or{}
local M=OF.edgemenu
local floor,min,am,cP=math.floor,math.min,math.max,math.abs
M.G={
idx=96,text=148,listX=136,listW=831,top=332,row=36,litExtra=18,litPlate=48,
plateX=76,R=884,litAir=44,face=0.85,litFace=1.05,tick=22,
card={x=1296,y=128,w=560},log={gap=20,lh=38,most=9,top=64,stamp=0.36},
bar=76,rule=6,
tabs={y=32,h=56,pad=24,icon=24,iconGap=10,between=6,right=1872,label=0.38},
edge=1070,edgeY=540,brandY=26,headY=96,box=30,counter=1856,
strip=14,path={x=120,y=298,px=96,py=196},
}
M.MOTION={slab={0,5},head={4,9},tabs={5,9},rows=5,openLead=6,pageLead=4,rowDur=4,
card={8,13},bar={11,15},close=6,page=6,grow=3,glide=3,tabShift=160,tabHold=4}
M.HEAD_W=520
M.last=nil
local function cut()return OF.edge end
M.HEAD_REF="FUN"
function M.head_y(title,u,cQ)
local C=OF.edge
local y=M.G.headY*u
local w1=C.width(title or"",1)
local r1=C.width(M.HEAD_REF,1)
if w1<=0 or r1<=0 then return y end
local ei=math.min(2.8,(cQ or M.HEAD_W)/w1)
local sr=math.min(2.8,(cQ or M.HEAD_W)/r1)
local dI=math.rad(C.SLANT)
local d=(w1*ei-r1*sr)/2
local e=C.CAP_MID*(sr-ei)
return y+(d*math.sin(dI)+e*math.cos(dI))*u
end
local function ax()
if get_global_timer==nil then return 0 end
return get_global_timer()or 0
end
local G={openAt=-1000,drawnAt=-1000,page=nil,pageAt=-1000,closedAt=-1000,
litIndex=nil,litWas=nil,litAt=-1000,title="",sub="",tab=1}
M.state=G
M.STALL=20
G.stall=0
local function ap(at)
local d=ax()-at
if G.stall>=M.STALL then d=d+10000 end
return d
end
M.since=ap
local function phase(cj)
local C=cut()
return C.out_cubic(C.seg(ap(G.openAt),cj[1],cj[2]))
end
local function calm()
local cR=OF.hud
return cR~=nil and type(cR.calm)=="function"and cR.calm()==true
end
local function O()
local mg=OF.mapgrid
return mg~=nil and mg.S~=nil and type(mg.is_open)=="function"and mg.is_open()==true
end
M.map_grid_up=O
local L={tabBar={},screen={}}
function M.layout(cS,eh,strip)
local C=cut()
local u,dq,sh=C.unit()
local cE=M.G
L.u,L.x,L.y,L.w,L.h=u,0,0,dq,sh
L.lx,L.ly=cE.listX*u,cE.top*u
L.lw=cE.listW*u
L.lh=am(cE.row*u*2,(sh-(cE.bar+14)*u)-L.ly)
L.px=dq-(1920-cE.card.x)*u
L.pw=cE.card.w*u
L.footerY=sh-cE.bar*u
L.tabsY,L.crumbY=cE.tabs.y*u,cE.brandY*u
L.tabBar.x,L.tabBar.y,L.tabBar.w,L.tabBar.h=dq-1300*u,cE.tabs.y*u,1300*u,cE.tabs.h*u
L.screen.w,L.screen.h=dq,sh
L.boxCellFixed=cE.box*u
L.cut=true
local cT=OF.panelskin
if cT~=nil then cT.last=L end
return L
end
local ba={}
function M.metrics(cF)
local u=cut().unit()
for key,value in pairs(cF)do ba[key]=value end
ba.rowText=32*u
ba.rowHeight=M.G.row*u
return ba
end
local ag={u=nil,room=nil}
local aV="The quick brown fox jumps over the lazy dog, then naps."
function M.wrap_room(scale)
local C=cut()
local u=C.unit()
local face=djui_hud_get_font~=nil and djui_hud_get_font()or-1
if ag.u==u and ag.scale==scale and ag.face==face then return ag.room end
local eK=M.G
local mine=C.rwidth(aV,eK.face*u)
local a2=djui_hud_get_font~=nil and djui_hud_get_font()or nil
if a2~=nil and FONT_ALIASED~=nil then djui_hud_set_font(FONT_ALIASED)end
local bX=OF.util.width(aV,scale or 1)
if a2~=nil then djui_hud_set_font(a2)end
local room=nil
if mine>0 and bX>0 then room=floor((eK.R-eK.text)*u*bX/mine)end
ag.u,ag.scale,ag.face,ag.room=u,scale,face,room
return room
end
function M.rows_in(dJ,m)
local n=am(1,floor((dJ.lh-M.G.litExtra*dJ.u)/m.rowHeight))
G.visible=n
return n
end
local function aI(cU,u)
if calm()then return 1,0 end
local C=cut()
local bf,bg=ap(G.openAt),ap(G.pageAt)
local steps=am(1,(G.visible or 1)-1)
local ck=bg<bf
local start
if ck then
start=(cU-1)*M.MOTION.pageLead/steps
else
start=M.MOTION.rows+(cU-1)*M.MOTION.openLead/steps
end
local rt=C.out_cubic(C.seg(min(bf,bg),start,start+M.MOTION.rowDur))
local dir=ck and(G.dir or 0)or 0
if dir~=0 then return rt,dir*M.MOTION.tabShift*u*(1-rt)end
return rt,-300*u*(1-rt)
end
M.row_motion=aI
function M.slot(i,cG,a5,aQ,aR)
local bb=M.G.litExtra*(L.u or 1)
local k=1
if not calm()then k=cut().out_cubic(ap(G.litAt)/M.MOTION.grow)end
local y=cG+(i-1)*a5
local h=a5
if aQ~=nil then
if i>aQ then y=y+bb*k end
if i==aQ then h=h+bb*k end
end
if aR~=nil and aR~=aQ and k<1 then
if i>aR then y=y+bb*(1-k)end
if i==aR then h=h+bb*(1-k)end
end
return y,h
end
function M.cursor_moved(index,cV)
if G.litIndex~=index then
local now=ax()
G.litWas=G.litIndex~=nil and(G.litIndex-(cV or 0))or nil
G.litIndex=index
G.litAt=now
G.glideFrom,G.glideFromH=nil,nil
if G.plateY~=nil and G.plateAt~=nil and now-G.plateAt<=2 and now~=G.pageAt then
G.glideFrom,G.glideFromH=G.plateY,G.plateH
end
end
return G.litWas
end
M.BAND_FLOOR=96
local function b9()
local eZ=M.G
return floor((eZ.R-eZ.text-150-16-12)/3)+2*(M.SL.chev+M.SL.chevGap)
end
M.BAND_MOST=340
local al={rows=nil,u=nil,nameEnd=0}
local function bE(rows,u)
if al.rows==rows and al.u==u then return al.nameEnd end
local C,panel,dV=cut(),OF.panel,OF.panelskin
local most=0
for _,r in ipairs(rows or{})do
if r.slider~=nil and(r.slider.steps or 0)>0 then
local name=panel.slider_face(r)
local cl,rest=dV.split_boxes(tostring(name or""))
local w=C.rwidth(OF.util.plain(tostring(rest or"")),M.G.face*u)
+(#cl>0 and(#cl*M.G.box+4)*u or 0)
if w>most then most=w end
end
end
al.rows,al.u,al.nameEnd=rows,u,M.G.text*u+most
return al.nameEnd
end
function M.level_band(rows,width)
local C=cut()
local panel=OF.panel
local u=L.u or C.unit()
local bh,any=0,false
for _,r in ipairs(rows or{})do
if r.slider~=nil and r.slider.steps~=nil and r.slider.steps>0 then
local _,level=panel.slider_face(r)
any=true
if level~=nil and level~=""then
local w=M.readout_width(r,OF.util.plain(tostring(level)),M.G.face*u,u)
if w>bh then bh=w end
end
end
end
if not any then return 0 end
local cW=floor(b9()*u)
local cH=bE(rows,u)
local dr=floor((M.G.R-16-150-12)*u-cH)
cW=am(cW,min(dr,floor(M.BAND_MOST*u)))
return min(am(floor(bh+0.5),floor(M.BAND_FLOOR*u)),cW)
end
function M.slider_columns(x,width,band,ej)
local u=L.u or cut().unit()
band=band or 0
local a6=x+(M.G.R-M.G.listX)*u
local a_=floor(150*u)
local clear=am(band>0 and(band+12*u)or 0,40*u)
return a6-clear-a_,a_,a6,band
end
function M.mark_arrival()
local panel=OF.panel
local now=ax()
if now-G.drawnAt>2 then
G.openAt=now
G.dir=0
elseif panel.tab~=G.tab and G.tab~=nil then
local count=#(panel.TABS or{})
local d=panel.tab-G.tab
if count>2 and math.abs(d)==count-1 then d=-d end
G.dir=d>0 and 1 or-1
if now-G.pageAt<M.MOTION.tabHold then
G.tab=panel.tab
G.page=panel.page
return
end
else
G.dir=0
end
G.tab=panel.tab
G.pageAt=now
G.page=panel.page
end
local function bF()
local now=ax()
if now==G.drawnAt then G.stall=G.stall+1 else G.stall=0 end
G.drawnAt=now
G.tab=OF.panel.tab
if OF.panel.page~=G.page then
G.page=OF.panel.page
G.pageAt=now
end
end
local cX,cY={0,3},{3,7}
function M.slab_alpha(dW)
return math.max(0.86,math.min(0.97,0.90+((dW or 0.75)-0.75)*0.28))
end
function M.backdrop(cZ)
local C=cut()
local panel=OF.panel
bF()
local u,eM,eN=C.unit()
local c_=panel.fade_now~=nil and panel.fade_now()or 1
C.begin(1,u)
C.rect(0,0,eM,eN,C.INK,0.25*c_*phase(cX))
local dx=calm()and 0 or-1900*u*(1-phase(M.MOTION.slab))
local edge=M.G.edge
if O()and OF.edgegrid~=nil then edge=edge+OF.edgegrid.MAP.edge end
C.slab(edge*u+dx,M.G.edgeY*u,u,M.slab_alpha(c_))
C.finish()
end
local ca={players="ic_players",travel="ic_travel",race="ic_modes",room="ic_fun",
control="ic_control",me="ic_settings"}
local cells,ak,aC={},{},{}
local function inside(r,x,y)
return r~=nil and r.w~=nil and x>=r.x and x<=r.x+r.w and y>=r.y and y<=r.y+r.h
end
local R={top=0,bottom=0,list={}}
local function c0()
local panel=OF.panel
local ab=panel.trail(panel.page)
local keys=panel.trail_keys(panel.page)
local tab=panel.TABS[panel.tab]
local title=ab[#ab]or(tab~=nil and OF.lang.t(tab.name))or""
if O()then
local a3=M.gridTrail or{}
M.gridTrail=a3
for i=1,#ab do a3[i]=ab[i]end
a3[#ab+1]=OF.lang.t("Maps")
for i=#ab+2,#a3 do a3[i]=nil end
return string.upper(OF.lang.t("Maps")),a3,keys
end
if OF.forge~=nil and OF.forge.pick_blocks==true and OF.pickgrid~=nil
and type(OF.pickgrid.takes)=="function"and OF.pickgrid.takes(panel)then
title=OF.lang.t("Choose a block")
local a4=M.blockTrail or{}
M.blockTrail=a4
for i=1,#ab do a4[i]=ab[i]end
a4[#ab+1]=title
for i=#ab+2,#a4 do a4[i]=nil end
ab=a4
end
return string.upper(OF.util.plain(tostring(title))),ab,keys
end
function M.chrome(bY,input)
local C=cut()
local panel=OF.panel
local u=bY.u
local dX=M.G
local eO=panel.fade_now~=nil and panel.fade_now()or 1
local now=ax()
C.begin(1,u)
local aG=calm()and 0 or-1900*u*(1-phase(M.MOTION.slab))
local title,bZ,keys=c0()
local bG=phase(cY)
local eP,e0=C.brand(dX.idx*u+aG*0.5,dX.brandY*u,u,nil,bG)
local t=phase(M.MOTION.head)
if not calm()and ap(G.pageAt)<M.MOTION.page and ap(G.openAt)>M.MOTION.head[2]then
t=C.seg(ap(G.pageAt),0,M.MOTION.page)
end
if calm()then t=1 end
G.title=title
G.headW=M.HEAD_W
if ak.x~=nil and ak.x>0 then
G.headW=math.max(300,math.min(M.HEAD_W,(ak.x-aG*0.5)/u-dX.idx-150))
end
G.headY=M.head_y(title,u,G.headW)
local b_=0
if not calm()and(G.dir or 0)~=0 and ap(G.pageAt)<M.MOTION.page then
b_=G.dir*M.MOTION.tabShift*u*(1-C.out_cubic(C.seg(ap(G.pageAt),0,M.MOTION.page-1)))
end
C.headline(title,dX.idx*u+aG*0.5+b_,G.headY,u,t,2.8,G.headW)
local n=#bZ
local list=R.list
for i=#list,1,-1 do list[i]=nil end
local eI=dX.path
local sc=0.34*u
local dY,py=eI.px*u+aG*0.5,eI.py*u
local x=eI.x*u+aG*0.5
local ty=eI.y*u
local from=am(1,n-3)
local c1=((dX.R-40)*u+aG*0.5)
C.rotate(C.SLANT,dY,py)
local c2,c3=math.sin(math.rad(C.SLANT)),math.cos(math.rad(C.SLANT))
if n<=1 then
local word=string.upper(OF.lang.t("Mod menu"))
C.text(word,x,ty,sc,C.ACC,bG)
else
for i=from,n do
local word=string.upper(OF.util.plain(tostring(bZ[i])))
local bi=i==n
if i>from then
x=x+12*u+C.text("/",x+12*u,ty,sc,C.ACC,0.9*bG)+14*u
end
if bi then word=C.fit(word,sc,am(40*u,c1-x))end
local w=C.width(word,sc)
local mx,my=x+w/2-dY,ty+16*sc-py
local c4,dK=dY+mx*c3+my*c2,py-mx*c2+my*c3
local over=(not bi)and cP(input.mouseX-c4)<=w/2 and cP(input.mouseY-dK)<=16*u
C.text(word,x,ty,sc,(bi or over)and C.ACC or C.PAPER,((bi or over)and 1 or 0.7)*bG)
if not bi and keys[i]~=nil and#keys==n then
list[#list+1]={left=c4-w/2,right=c4+w/2,key=keys[i],cy=dK}
end
x=x+w
if x>c1 then break end
end
end
C.unrotate()
R.top,R.bottom=ty-30*u,ty+40*u
for i=1,#list do
if i==1 then R.top,R.bottom=list[i].cy,list[i].cy end
R.top=min(R.top,list[i].cy-18*u)
R.bottom=am(R.bottom,list[i].cy+18*u)
end
panel.crumbHits=R
local bW=dX.tabs
local ta=phase(M.MOTION.tabs)
local ek=calm()and 0 or 900*u*(1-ta)
local b0=panel.round_tab_only()
local cm=OF.util.asks(OF.hud,"glyph_set")and OF.hud.glyph_set(now)or"pad"
local aD=C.CHIPS.h*u
local dZ,d_=bW.h*u,bW.y*u
local total=0
local count=#panel.TABS
for i=1,count do
local tab=panel.TABS[i]
local aJ=cells[i]
if aJ==nil then
aJ={}
cells[i]=aJ
end
aJ.name=string.upper(OF.lang.t(tab.name))
aJ.lw=C.width(aJ.name,bW.label*u)
aJ.w=(bW.pad*2+bW.icon+bW.iconGap)*u+aJ.lw
total=total+aJ.w+(i>1 and bW.between*u or 0)
end
for i=count+1,#cells do cells[i]=nil end
local rw=C.glyph_width("menuTabR",cm,aD)
local lw=C.glyph_width("menuTabL",cm,aD)
local cn=bY.screen.w-(1920-bW.right)*u
local x=cn-rw-12*u-total+ek
ak.x,ak.y,ak.w,ak.h=x-lw-12*u,d_+(dZ-aD)/2,lw,aD
C.glyph("menuTabL",cm,ak.x,ak.y,aD,ta)
local co=nil
for i=1,count do
local bj=cells[i]
bj.x,bj.y,bj.h=x,d_,dZ
if inside(bj,input.mouseX,input.mouseY)then co=i end
x=x+bj.w+bW.between*u
end
for i=1,count do
local aq=cells[i]
local tab=panel.TABS[i]
local closed=(b0 and tab.key~=panel.ROUND_TAB)
or(type(panel.tab_is_open)=="function"and not panel.tab_is_open(tab.key))
local on=i==panel.tab
local a=ta*(closed and 0.4 or 1)
local c5=14*u
if on then
C.lit(aq.x,aq.y,aq.w,aq.h,c5,ta)
else
C.para(aq.x,aq.y,aq.w,aq.h,c5,(co==i and not closed)and C.LIT or C.INK,0.9*a)
end
local gx=aq.x+(aq.w-(bW.icon+bW.iconGap)*u-aq.lw)/2
local dL=aq.y+aq.h/2
C.quad(ca[tab.key]or"ic_settings",gx,dL-bW.icon*u/2,bW.icon*u,bW.icon*u,
closed and C.MUTE or C.ACC,a)
C.text_cap(aq.name,gx+(bW.icon+bW.iconGap)*u,dL,bW.label*u,
on and C.ACC or(closed and C.MUTE or C.PAPER),on and a or 0.85*a)
end
aC.x,aC.y,aC.w,aC.h=x-bW.between*u+12*u,d_+(dZ-aD)/2,rw,aD
C.glyph("menuTabR",cm,aC.x,aC.y,aD,ta)
C.finish()
if input.clicked then
for i=1,count do
if inside(cells[i],input.mouseX,input.mouseY)then
if i~=panel.tab then panel.show_tab(i)else panel.tab_home(i)end
OF.sounds.ui("tab",OF.sounds.TAB)
return true
end
end
if inside(ak,input.mouseX,input.mouseY)then panel.next_tab(-1)return true end
if inside(aC,input.mouseX,input.mouseY)then panel.next_tab(1)return true end
end
if(input.wheel or 0)~=0 then
panel.next_tab(input.wheel>0 and-1 or 1)
return true
end
bY.tabBar.x=(ak.x or 0)-8*u
bY.tabBar.w=cn-bY.tabBar.x+8*u
return false
end
M.tabCells=cells
M.tabChips={l=ak,r=aC}
local function bH(r,g,b)return r>=235 and g>=235 and b>=235 end
local ah={0,0,0}
local aA={u=nil,w=0}
local function bw(C,u)
if aA.u==u then return aA.w end
local bk=0
local bI=OF.perms
for _,tier in ipairs(OF.TIER_ORDER or{})do
local label=bI~=nil and type(bI.tier_label)=="function"and bI.tier_label(tier)or nil
if label~=nil and label~=""then bk=am(bk,C.width(label,0.26*u))end
end
aA.u,aA.w=u,bk+18*u
return aA.w
end
local ad={0,0,0}
local X=nil
local function cI(r)
local C=cut()
local panel=OF.panel
local ir,ig,ib=panel.ink_of(r)
local bJ=panel.ROW_UNDO
if bJ~=nil and ir==bJ.r and ig==bJ.g and ib==bJ.b and not r.heading then return C.PAPER end
if bH(ir,ig,ib)then return C.PAPER end
if ir==ig and ig==ib then
ad[1],ad[2],ad[3]=min(255,ir+40),min(255,ig+40),min(255,ib+40)
return ad
end
ad[1],ad[2],ad[3]=ir,ig,ib
return ad
end
local function bK(level)
return type(level)=="string"and string.match(level,"^%s*[%-%+]?%d")~=nil
end
local dM={}
local function two(n)
local s=dM[n]
if s==nil then
s=string.format("%02.0f",n)
dM[n]=s
end
return s
end
M.two=two
local function W(text)return string.upper(OF.lang.t(text))end
M.SL={h=8,handleW=10,handleH=20,chev=14,chevGap=6,gap=12}
local P={lobbyAt=0,mineAt=0,lobby=nil,mine=nil,same=false}
local function aW(level)
local bl=string.match(OF.lang.t("@ (yours)"),"@(.*)$")or""
if bl~=""and#level>#bl and string.sub(level,-#bl)==bl then
return string.sub(level,1,#level-#bl),true
end
return level,false
end
local function aK(r,level)
local s=r.slider
if s==nil or level==nil then return nil end
if s.lobbyAt~=nil then
local mine=aW(level)
P.lobbyAt,P.mineAt=s.lobbyAt,s.value or 0
P.mine,P.lobby=mine,r.lobbyStep
P.same=P.lobby~=nil and P.lobbyAt==P.mineAt
return P
end
if s.mine==nil or s.mine.value==nil then return nil end
P.lobbyAt,P.mineAt=s.value or 0,s.mine.value
local you=r.rightMine
if type(you)=="string"and you~=""and#level>#you and string.sub(level,-#you)==you then
local cp=string.match(OF.lang.t("you: @"),"^(.-)@")or""
P.lobby=(string.gsub(string.sub(level,1,#level-#you),"%s+$",""))
if cp~=""and string.sub(you,1,#cp)==cp then you=string.sub(you,#cp+1)end
P.mine,P.same=you,false
return P
end
local step,dt=aW(level)
if dt then
P.mine=step
P.same=(s.value or 0)>0 and s.value==s.mine.value
P.lobby=P.same and step or nil
return P
end
P.lobby,P.mine,P.same=level,level,true
return P
end
M.two_view=aK
local function b1(C,s,cq,dN,scale,dO,a,room,key)
local w=C.rwidth(s,scale)
if w<=room+0.5 then
C.rtext(s,cq-w,dN,scale,dO,a)
return w
end
C.rtext(s,cq-room,dN,scale,dO,a,room,key)
return room
end
local function track(C,s,el,eo,a7,a,u,ep,dP,v)
local SL=M.SL
local steps=am(1,s.steps or 1)
local b2=C.px_per_unit()or 1
local px=1/b2
local function cb(x)return floor(x*b2+0.5)/b2 end
local function cc(x)return 2*am(1,floor(x*b2/2+0.5))/b2 end
a7=cb(a7)
local th=cc(SL.h*u)
local sb=3*u
local function a0(f)return el+sb/2+(eo-sb)*f end
local bn=C.clamp01((s.value or 0)/steps)
local bL=s.rest~=nil and C.clamp01(s.rest/steps)or 0
local lo,hi=min(bL,bn),am(bL,bn)
local base=(ep and 0.26 or 0.18)*a
local du=(dP and 0.45 or 1)*a
C.para(el,a7-th/2,eo,th,sb,C.PAPER,base)
if hi-lo>0 then
local x0=a0(lo)-sb/2
C.para(x0,a7-th/2,am(4*u,a0(hi)+sb/2-x0),th,sb,C.ACC,du)
end
if s.rest~=nil and s.rest>0 then
C.rect(a0(bL)-u,a7-th/2-4*u,2*u,th+8*u,C.PAPER,0.7*a)
end
local hw=am(2*px,cc(SL.handleW*u))
local hh=cc(SL.handleH*u)
local aX,aH=bn,nil
if v~=nil then
if s.lobbyAt~=nil then
aX,aH=bn,C.clamp01(v.lobbyAt/steps)
else
aX,aH=C.clamp01(v.mineAt/steps),bn
end
if v.lobby==nil then aH=nil end
end
local hx=cb(a0(aX)-hw/2)
if aH~=nil then
local q=th
local lx=cb(a0(aH)-q/2)
if cP(lx+q/2-(hx+hw/2))>=hw/2 then
C.rect(lx-px,a7-q/2-px,q+2*px,q+2*px,C.INK,0.9*a)
C.rect(lx,a7-q/2,q,q,C.SOFT,a)
end
end
C.rect(hx,a7-hh/2,hw,hh,C.PAPER,(dP and 0.6 or 1)*a)
end
M.slider_track=track
local function cJ(C,r,level,bM,b3,room,a,u,RS,eq,dQ,key)
local SL=M.SL
if level==nil or level==""or room<=0 then return end
local cr=eq and aK(r,level)==nil
local cw=SL.chev*u
local a1,aN=bM,room
if cr then
C.quad("chev",bM-cw,b3-cw/2,cw,cw,C.ACC,0.9*a)
a1=bM-cw-SL.chevGap*u
aN=room-2*(cw+SL.chevGap*u)
end
local you=r.rightMine
local left
if type(you)=="string"and you~=""and#level>#you and string.sub(level,-#you)==you
and C.rwidth(level,RS)<=aN+0.5 then
local yw=C.rwidth(you,RS)
C.rtext(you,a1-yw,b3,RS,C.HOT,a)
local d0=(string.gsub(string.sub(level,1,#level-#you),"%s+$",""))
left=a1-C.rwidth(level,RS)
C.rtext(d0,left,b3,RS,dQ,a)
else
left=a1-b1(C,level,a1,b3,RS,dQ,a,aN,key)
end
if cr then
C.quad("chev_l",left-SL.chevGap*u-cw,b3-cw/2,cw,cw,C.ACC,0.9*a)
end
end
M.slider_readout=cJ
local bN={up="chev_u",down="chev_d",left="chev_l",right="chev"}
function M.slot_chip(C,dir,dv,cs,u,a)
local word=string.upper(OF.lang.t("Slot"))
local d1=0.26*u
local iw=16*u
local w=12*u+iw+6*u+C.width(word,d1)+14*u
local h=24*u
local x=dv-14*u-w
C.para(x,cs-h/2,w,h,7*u,C.INK,a)
C.para_slice(x,cs-h/2,w,h,7*u,h-4*u,h,C.ACC,a)
C.quad(bN[dir]or"chev",x+12*u,cs-2*u-iw/2,iw,iw,C.ACC,a)
C.text_ink(word,x+12*u+iw+6*u+C.width(word,d1)/2,cs-2*u,d1,C.PAPER,a)
return w+14*u
end
function M.readout_width(r,level,scale,u)
local C=cut()
local SL=M.SL
if level==nil or level==""then return 0 end
local w=C.rwidth(level,scale)
if aK(r,level)~=nil then return w end
return w+2*(SL.chev+SL.chevGap)*u
end
function M.plate(r,cK,b4,ay,cL,cd,visible)
G.plateY=nil
if O()or r==nil or ay==nil or ay<(cd or 1)or ay>(visible or 0)then
return
end
local panel=OF.panel
if type(panel.is_stop)=="function"and not panel.is_stop(r)then return end
local C=cut()
local u=L.u or C.unit()
local d2=M.G
local y,h=M.slot(ay,cK,b4,ay,cL)
local er,off=aI(ay,u)
if er<=0 then return end
local a=er
local ph=min(d2.litPlate*u,h-4*u)
if ph<d2.row*u-4*u then ph=d2.row*u-4*u end
local aB=y+(h-ph)/2
if G.glideFrom~=nil then
local k=calm()and 1 or C.out_cubic(ap(G.litAt)/M.MOTION.glide)
if k<1 then
aB=G.glideFrom+(aB-G.glideFrom)*k
ph=G.glideFromH+(ph-G.glideFromH)*k
else
G.glideFrom=nil
end
end
G.plateY,G.plateH,G.plateAt=aB,ph,ax()
C.begin(1,u)
local dw=d2.plateX*u+off
local pw=(d2.R+d2.litAir-d2.plateX)*u
C.para(dw-10*u,aB-4*u,pw+20*u,ph+8*u,18*u,C.ACC,a)
C.para(dw,aB,pw,ph,14*u,C.LIT,a)
G.litBox=G.litBox or{}
G.litBox.x,G.litBox.y,G.litBox.w,G.litBox.h=dw-10*u,aB-4*u,pw+20*u,ph+8*u
G.litBox.skew=18*u
if panel.confirm~=nil and r.confirming~=nil then
local left=1-C.clamp01(panel.confirm.timer/(panel.CONFIRM_FRAMES or 150))
if left>0 then C.rect(dw+24*u,aB+ph-5*u,(pw-48*u)*left,3*u,C.HOT,a)end
end
C.finish()
end
function M.lit_box()
if G.plateY==nil or G.litBox==nil then return nil end
return G.litBox
end
function M.draw_hit(C,name,ct,x,dR,es,drawn,a,u)
if type(name)~="string"or type(ct)~="table"or drawn==nil or drawn<=0 then return false end
local low=string.lower(name)
local from,to=nil,nil
for _,word in ipairs(ct)do
local s,e=string.find(low,word,1,true)
if s~=nil and(from==nil or s<from)then from,to=s,e end
end
if from==nil then return false end
local cu=C.width(string.sub(name,1,from-1),es,FONT_ALIASED)
if cu>=drawn then return false end
local w=min(C.width(string.sub(name,from,to),es,FONT_ALIASED),drawn-cu)
C.rect(x+cu-2*u,dR-13*u,w+4*u,26*u,C.ACC,0.22*a)
C.rect(x+cu,dR+11*u,w,3*u,C.ACC,0.95*a)
return true
end
function M.row(ai)
if O()then return end
local C=cut()
local panel=OF.panel
local ce=OF.panelskin
local r=ai.r
local u=L.u or C.unit()
local dA=M.G
local d3=dA.face*u
C.begin(1,u)
local et,off=aI(ai.slot,u)
if et<=0 then C.finish()return end
local a=et
local y,h=ai.y,ai.h
local ae=ai.lit
local c6=dA.idx*u+off
local aw=dA.text*u+off
local N=dA.R*u+off
local J,aE=panel.slider_face(r)
if r.grid~=nil then J,aE="",nil end
J=type(J)=="string"and J or tostring(J or"")
local aL=r.slider~=nil and(r.slider.steps or 0)>0
local level=nil
if aE~=nil and aE~=""then level=OF.util.plain(tostring(aE))end
local aj=not ai.selectable and(r.needs~=nil or r.hostOnly or r.lockedBy~=nil)
local bz=cI(r)
if aj then bz=C.MUTE end
local T=y+dA.row*u/2
if ae then T=y+h/2 end
local key="row"..tostring(ai.index)
if r.heading then
local name=OF.util.plain(J)
local folded=string.match(name,"^%s*%+")~=nil
name=string.upper((string.gsub(name,"^%s*[%+%-]%s+","")))
local cf=r.held
local tag=nil
if cf~=nil and(folded or ae)then tag=cf.." "..OF.lang.t(cf==1 and"row"or"rows")end
local d4=0
if tag~=nil then d4=C.rtext_right(tag,N,T,0.75*u,C.PAPER,(ae and 0.8 or 0.55)*a)end
C.quad(folded and"chev"or"chev_d",c6+2*u,T-9*u,18*u,18*u,C.ACC,0.9*a)
local room=N-(d4>0 and d4+24*u or 0)-aw
local hs=(ae and 0.42 or 0.34)*u
local nw=C.text_cap(C.fit(name,hs,room),aw,T,hs,C.ACC,a)
if not folded and not ae and aw+nw+16*u<N then
C.rect(aw+nw+16*u,T-1*u,N-(aw+nw+16*u),2*u,C.ACC,0.35*a)
end
C.finish()
return
end
if ai.place~=nil and ai.place>0 and not ae then
C.rtext(two(ai.place),c6,T,0.7*u,C.ACC,0.7*a)
end
if r.action==nil and r.altAction==nil and not aL and level==nil and not aj
and r.localIndex==nil and r.grid==nil and r.texture==nil then
C.rtext(OF.util.plain(J),aw,T,0.78*u,C.PAPER,0.6*a,N-aw,key)
C.finish()
return
end
local aa=aw
X,J=ce.split_boxes(J)
local aS=dA.tick*u
for b=1,#X do
local eu=aw+(b-1)*dA.box*u
local cv=X[b]
C.tick(eu,T-aS/2,aS,cv=="on",(aj and 0.4 or 1)*a)
if cv=="some"then
local mw=aS*0.5
C.rect(eu+(aS-mw)/2,T-1.5*u,mw,3*u,C.ACC,a)
end
end
if#X>0 then aa=aw+#X*dA.box*u+4*u end
if aL and level==nil and#X>0 then
local any=false
for b=1,#X do
if X[b]~="off"then any=true end
end
if not any then level=OF.lang.t("off")end
end
if ai.inAlt and ai.altFrom~=nil then
C.para(ai.altFrom+off,T-17*u,ai.altZone-ai.altFrom,34*u,6*u,C.PAPER,0.12*a)
end
if r.rankTag~=nil then
local tw=bw(C,u)
if r.rankTag~=""then
local d5=r.rankColour or C.PAPER
C.para(aa,T-12*u,tw,24*u,7*u,C.INK,a)
C.para_slice(aa,T-12*u,tw,24*u,7*u,20*u,24*u,d5,a)
C.text_ink(r.rankTag,aa+tw/2,T-2*u,0.26*u,C.PAPER,a)
end
aa=aa+tw+10*u
end
if r.texture~=nil and type(panel.texture_info)=="function"then
local bo=panel.texture_info(r.texture)
local bp=28*u
if bo==nil or(bo.width or 0)<=0 then
bp=0
else
djui_hud_set_color(255,255,255,floor(255*a))
djui_hud_render_texture(bo,aa,T-bp/2,bp/bo.width,bp/bo.height)
aa=aa+bp+10*u
end
end
local b5=string.find(J,"%.%.%.$")~=nil
local bq=not aL and r.action~=nil and(b5 or panel.is_door(r))
if bq and b5 then J=string.sub(J,1,-4)end
local room=N
local av=N
local cx=bq and type(r.pop)=="table"
if cx then
local Pp=panel.pop
local up=Pp~=nil and Pp.page==panel.page and Pp.rowId~=nil
and(Pp.items==r.pop or Pp.rowId==panel.row_identity(r))
C.tri(N-8*u,T,14*u,7*u,up,ae and C.ACC or bz,(ae and 1 or 0.85)*a)
room=N-24*u
av=N-24*u
elseif bq then
if ae then
C.quad("chev",N-18*u,T-9*u,18*u,18*u,C.ACC,0.9*a)
else
C.quad("chev",N-16*u,T-8*u,16*u,16*u,C.ACC,0.8*a)
end
room=N-24*u
av=N-24*u
end
local aY=level~=nil and string.lower(level)or nil
if aL then
local cg=not ae and(aj or aY=="off")
if cg then
room=N
else
local tx,ev=ai.trackX+off,ai.trackW
local dS=aj or aY=="off"
M.slider_track(C,r.slider,tx,ev,T,a,u,ae,dS,aK(r,level))
local cM=aj and C.MUTE or(aY=="off"and C.PAPER or C.ACC)
M.slider_readout(C,r,level,N,T,N-(tx+ev)-M.SL.gap*u,(dS and 0.75 or 1)*a,u,d3,
ae,cM,ae and"rowstep"or("step"..tostring(ai.index)))
room=min(room,tx-16*u)
end
elseif level~=nil then
local d6=(av-aa)*0.45
local cy=r.smallRight and C.MUTE or C.ACC
local va=a
if cx then cy,va=C.PAPER,(ae and 0.7 or 0.55)*a end
local eQ=C.rtext_right(level,av,T,d3,cy,va,d6)
room=av-eQ-20*u
elseif aj then
local word=r.hostOnly and OF.lang.t("host")or OF.lang.t("locked")
local ew=C.rtext_right(word,N,T,0.75*u,C.MUTE,a)
C.quad("lock",N-ew-24*u,T-9*u,18*u,18*u,C.MUTE,a)
room=N-ew-34*u
elseif r.danger==true and r.action~=nil then
local d7=48*u
C.numtag("2X",N-d7,T-12*u,d7,24*u,0.28*u,C.HOT,C.PAPER,a,7*u)
room=N-d7-14*u
end
if r.rightPicture~=nil then
room=room-panel.draw_right_picture(r,room,T-14*u,28*u,28*u,floor(255*a))
end
if r.quickKey~=nil and OF.util.asks(OF.quickslots,"dir_of")then
local dir=OF.quickslots.dir_of(r.quickKey)
if dir~=nil then room=room-M.slot_chip(C,dir,room,T,u,a)end
end
local name=r.nameRaw~=nil and OF.util.name_safe(J)or OF.util.plain(J)
if r.exit==true then name=string.gsub(name,"^%s*<%s*","")end
local named,runs=false,nil
if r.nameRaw~=nil and OF.util.asks(OF.hud,"name_runs")then
local list=OF.hud.name_runs(r.nameRaw,"ink")
local run=list[1]
if run~=nil and run.r~=nil and string.find(tostring(r.nameRaw),"\\".."#",1,true)~=nil then
bz,named,runs=C.PAPER,true,list
end
end
if not named and r.localIndex~=nil and type(ce.player_ink)=="function"then
local pr,pg,pb=ce.player_ink(r.localIndex)
if pr~=nil then
ad[1],ad[2],ad[3]=pr,pg,pb
bz=ad
end
end
name=string.gsub(name,"^%s+","")
local bO=room-aa
if r.danger==true and not ae then bz=C.HOT end
local d8=ae and dA.litFace*u or d3
local bA=ae and C.ACC or bz
if r.pulse and not aj and type(panel.pulse_ink)=="function"then
local base=C.ACC
if ae then
ah[1]=255-(255-C.ACC[1])*0.25
ah[2]=255-(255-C.ACC[2])*0.25
ah[3]=255-(255-C.ACC[3])*0.25
base=ah
end
ah[1],ah[2],ah[3]=panel.pulse_ink(base[1],base[2],base[3],ax())
bA=ah
end
local nw=nil
if runs~=nil and r.nameRaw==nil and not ae and not r.pulse and r.danger~=true then
nw=M.name_runs(runs,name,OF.util.plain(tostring(r.nameRaw)),aa,T,d8,
(aj and 0.8 or 1)*a,bO)
end
if nw==nil then
nw=C.rtext(name,aa,T,d8,bA,(aj and 0.8 or 1)*a,bO,
ae and"rowlit"or key,ae)
end
if r.hitWords~=nil then
M.draw_hit(C,name,r.hitWords,aa,T,d8,nw,a,u)
elseif r.match~=nil and not ae then
C.rect(aa,T+12*u,min(bO,nw),2*u,C.ACC,0.6*a)
end
C.finish()
if r.grid~=nil and r.grid.chips then
M.sort_chips(r,ai,y,h,ae,a,u)
elseif r.grid~=nil then
panel.draw_grid(r,ai.x,y,ai.width,h,32*u,floor(255*a),ae,ai.reserved or 0)
end
end
function M.sort_chips(r,c7,y,h,e_,a,u)
local C=cut()
local panel=OF.panel
local left,cz=panel.grid_layout(r,c7.x,c7.width,c7.reserved or 0)
local dT=OF.hud~=nil and type(OF.hud.glyph_set)=="function"and OF.hud.glyph_set()or nil
local d9=30*u
local cA=y+h/2
local ex=cA-d9/2
C.begin(1,u)
local br=28*u
local gw=C.glyph_width("menuView",dT,br)
local eR=left-(r.grid.lead or 0)*u+am(0,((r.grid.lead or 0)*u-gw)/2)
C.glyph("menuView",dT,eR,cA-br/2,br,a)
local on=r.grid.on or 1
local cN=r.grid.hover
for index,ch in ipairs(r.grid.cells)do
local dB=left+(index-1)*(cz+panel.GRID_GAP)
local w=cz-4*u
local bP=index==on
C.slimtag(dB,ex,w,d9,10*u,bP,a)
local count=ch.count~=nil and tostring(ch.count)or nil
local eS=count~=nil and(C.rwidth(count,0.65*u)+8*u)or 0
local room=am(8*u,w-32*u-eS)
local nw=C.rtext(C.fit(ch.name or"",0.75*u,room),dB+16*u,cA,0.75*u,
bP and C.ACC or C.PAPER,a)
if count~=nil then
C.rtext(count,dB+24*u+nw,cA,0.65*u,C.ACC,(bP and 1 or 0.7)*a)
end
if cN==index and not bP then
C.rect(dB+8*u,ex+d9+4*u,w-16*u,2*u,C.ACC,a)
end
end
C.finish()
end
M.runInk={0,0,0}
function M.name_runs(runs,bQ,aF,x,c8,dC,a,room)
local C=cut()
if aF==""or string.sub(bQ,1,#aF)~=aF then return nil end
local rest=string.sub(bQ,#aF+1)
local total=C.rwidth(bQ,dC)
if total>room+0.5 then return nil end
local b6,at=M.runInk,x
for i=1,#runs do
local run=runs[i]
if run.r~=nil then b6[1],b6[2],b6[3]=run.r,run.g,run.b end
if run.star~=nil then
at=at+C.rtext(run.star=="hollow"and"\xE2\x98\x86"or"\xE2\x98\x85",at,c8,dC,b6,a)
elseif run.text~=""and run.r~=nil then
at=at+C.rtext(run.text,at,c8,dC,b6,a)
end
end
if rest~=""then at=at+C.rtext(rest,at,c8,dC,C.PAPER,a)end
return at-x
end
function M.title_scroll(s,x,y,scale,c,a,room,key)
local C=cut()
local w=C.width(s,scale)
if w<=room+0.5 then
C.text(s,x,y,scale,c,a)
return w
end
local eT=C.ROWF
local cB=eT.fadeW*scale/eT.scale
local c9=w-room+cB
local offset=C.marquee_offset(c9,C.marquee_frame(key or s,s),eT.speed*(C.lastUnit or 1))
local da=0
local runs=C.name_runs(s,c)
for r=1,#runs do
local run=runs[r]
local text=run.star~=nil and"\127"or run.text
local ey={run.r,run.g,run.b}
local i=1
while true do
local dD,j=C.next_glyph(text,i)
if dD==nil then break end
i=j
local cC=C.width(dD,scale)
local dE=x+da-offset
if dE>x+room then return room end
local kL=cC>0 and(1-am(0,x-dE)/cC)or 0
local kR=C.clamp01(((x+room)-(dE+cC))/cB)
local k=min(kL,kR)
if k>0.01 and dD~=" "then C.text(dD,dE,y,scale,ey,a*k)end
da=da+cC
end
end
return room
end
function M.stuck(row,x,y,width,h)
if O()then return end
local C=cut()
local u=L.u or C.unit()
local eU=M.G
C.begin(1,u)
local name=string.upper(OF.util.plain((string.gsub(tostring(row.text or""),"^%s*[%+%-]%s+",""))))
local db=y+h/2
C.quad("chev_d",(eU.idx+2)*u,db-9*u,18*u,18*u,C.ACC,0.9)
local ea=eU.text*u
local ez=C.text_cap(name,ea,db,0.34*u,C.ACC,1)
C.rect(ea+ez+16*u,db-1*u,am(0,eU.R*u-(ea+ez+16*u)),2*u,C.ACC,0.35)
C.finish()
end
function M.thumb(dc,dd,bx,hr,hg,hb,de)
if O()then return end
local C=cut()
local u=L.u or C.unit()
C.begin(1,u)
C.rect(dc,L.ly,4*u,L.lh-M.G.litExtra*u,C.PAPER,0.14)
C.rect(dc,dd,4*u,bx,C.ACC,0.9*de/255)
C.finish()
end
function M.rank_tag(x,eA,u,a)
local C=cut()
local aT=OF.perms
if aT==nil or type(aT.my_tier)~="function"then return 0 end
local tier=aT.my_tier()
local bR=string.upper(tostring(aT.tier_name(tier)or""))
if bR==""then return 0 end
local bs=C.HOT
if type(aT.tier_color)=="function"then
local r,g,b=aT.tier_color(tier)
if r~=nil then
G.tone=G.tone or{0,0,0}
G.tone[1],G.tone[2],G.tone[3]=r,g,b
bs=G.tone
end
end
local dF=C.width(bR,0.30*u)+28*u
bs=C.chip_fill(bs)
C.para(x,eA-16*u,dF,32*u,8*u,bs,a)
C.text_ink(bR,x+dF/2,eA,0.30*u,C.readable(C.PAPER,bs),a)
M.last=M.last or{}
M.last.rankX,M.last.rankW=x,dF
return dF
end
local aM={}
function M.footer(df,dG,bS,scale)
if M.last~=nil then M.last.footY=nil end
local C=cut()
local panel=OF.panel
local eb=OF.panelskin
local u=df.u
local cO=M.G
local sw,eV=df.screen.w,df.screen.h
local eW=panel.fade_now~=nil and panel.fade_now()or 1
local t=calm()and 1 or phase(M.MOTION.bar)
local dy=100*u*(1-t)
C.begin(1,u)
local top=eV-cO.bar*u+dy
C.rect(0,top,sw,cO.bar*u,C.INK,1)
C.rect(0,top-cO.rule*u,sw,cO.rule*u,C.ACC,1)
M.last=M.last or{}
M.last.footX,M.last.footY,M.last.footW,M.last.footH=0,top-cO.rule*u,sw,(cO.bar+cO.rule)*u
local eB=OF.util.asks(OF.hud,"glyph_set")and OF.hud.glyph_set()=="kbm"
local bt=O()and OF.edgegrid~=nil
local mine=bt and OF.edgegrid.map_hints()or eb.footer_keys(dG,eB)
for i=1,#mine do aM[i]=mine[i]end
for i=#mine+1,#aM do aM[i]=nil end
local dg=top+cO.bar*u/2-2*u
local drawn=C.legend(aM,sw/2,dg,u,sw-2*330*u,1,(not bt)and bS or nil)
local place,total=M.place_total()
if G.counterPlace~=place or G.counterTotal~=total then
G.counterPlace,G.counterTotal=place,total
G.counter=two(place).." / "..two(total)
end
local bB=G.counter
if bt then bB=OF.edgegrid.mapState.counter end
local eX=C.text_cap_right(bB,sw-(1920-cO.counter)*u,dg,0.5*u,C.ACC,1)
local bu=panel.selection_count()
if bu>0 then
C.text_cap_right(string.upper(OF.lang.fill("@ selected",bu)),sw-(1920-cO.counter)*u-eX-24*u,
dg,0.36*u,C.PAPER,0.8)
end
if G.version==nil then G.version="v"..tostring(OF.VERSION or"")end
local vw=C.rtext(G.version,cO.idx*u,dg,0.7*u,C.VERSION,0.55)
M.rank_tag(cO.idx*u+vw+16*u,dg,u,1)
C.finish()
return drawn
end
function M.place_total()
local panel=OF.panel
local place,total=0,0
local rows=panel.rows
if rows~=nil and panel.stopsFor==rows and panel.stopsLen==#rows and type(panel.stopsAt)=="table"then
total=panel.stopsTotal or 0
place=panel.stopsAt[panel.cursor]or 0
else
for i,r in ipairs(rows or{})do
if panel.is_stop(r)then
total=total+1
if i==panel.cursor then place=total end
end
end
end
return place,total
end
function M.place_of(index)
local panel=OF.panel
local rows=panel.rows
if rows~=nil and panel.stopsFor==rows and panel.stopsLen==#rows and type(panel.stopsAt)=="table"then
return panel.stopsAt[index]or 0
end
return 0
end
local b7={toggle="On or off",slider="Pick a level",page="Opens a page",double="Press twice"}
local a8,ec={},{}
local dh={}
local function ci(frames)
local s=floor((frames or 0)/30)
local key=s<60 and s or(1000+floor(s/60))
local word=dh[key]
if word==nil then
if s<60 then word=s.."S "..W("ago")else word=floor(s/60).."M "..W("ago")end
dh[key]=word
end
return word
end
local bT={at=-1000}
local function b8(ed,panel,r,level)
if r==nil then return nil end
local K=bT
local col=r.grid~=nil and type(panel.grid_col)=="function"and panel.grid_col(r)or nil
local di=OF.hud
local dU=di~=nil and type(di.glyph_set)=="function"and di.glyph_set()or nil
local t=ax()
if K.r==r and K.level==level and K.rows==panel.rows and K.index==panel.cursor and K.col==col
and K.set==dU and K.text==r.text and K.confirming==r.confirming and K.help==r.help
and K.needs==r.needs and K.hostOnly==r.hostOnly and K.action==r.action and K.slider==r.slider
and t>=K.at and t-K.at<15 then
return K.row
end
K.row=ed.detail_row(r,level,panel.rows,panel.cursor)
K.r,K.level,K.rows,K.index,K.col,K.set=r,level,panel.rows,panel.cursor,col,dU
K.text,K.confirming,K.help,K.needs,K.hostOnly,K.action,K.slider=
r.text,r.confirming,r.help,r.needs,r.hostOnly,r.action,r.slider
K.at=t
return K.row
end
M.BADGE_GAP=40
M.TITLE_LEAST=0.5
M.TITLE_TWO=30
M.TITLE_PAIR=0.46
local U={}
function M.detail(cD,r,level,now)
if M.last~=nil then M.last.cardX=nil end
if O()then return end
local C=cut()
local panel=OF.panel
local ee=OF.panelskin
local u=cD.u
local eJ=M.G
local row=b8(ee,panel,r,level)
if row==nil then return end
local t=calm()and 1 or phase(M.MOTION.card)
local x,w=cD.px,cD.pw
local bC=32*u
local y0=eJ.card.y*u
local dy=-1050*u*(1-t)
local turn=14*(1-t)
local y=y0+dy
local a9=0.9*u
local bU=32*u
local help=row.help
local n=0
if type(help)=="string"and help~=""then
if help~=G.bodyText or w~=G.bodyW then
G.bodyText,G.bodyW=help,w
G.bodyN=C.wrap(help,a9,w-2*bC,a8,6,FONT_ALIASED)
end
n=G.bodyN
else
G.bodyText=nil
end
local h=140*u+n*bU+24*u
local bD=row.now~=nil and row.now~=""and row.kind~="toggle"
if bD then h=h+52*u end
if row.disabled~=nil then h=h+40*u end
C.begin(1,u)
if turn~=0 then C.rotate(turn,x+w/2,y+h/2)end
local aO=row.kindWord
if aO==nil and row.kind=="slider"and not bK(tostring(row.now or""))then
aO="Pick one"
end
aO=string.upper(OF.lang.t(aO or b7[row.kind]or"Section"))
local aU
local place=M.place_of(panel.cursor)
if place>0 then aU=two(place)end
local title=string.upper(OF.util.name_safe(tostring(row.name or"")))
title=string.gsub(title,"^%s+","")
local aP=aU~=nil and 88*u or 0
local room=w-2*bC-(aP>0 and aP+M.BADGE_GAP*u or 0)
local ts=C.fit_scale(title,0.62*u,room,M.TITLE_LEAST*u)
local aZ=C.width(title,ts)>room+0.5
local bd=0
local dH=w-2*bC
if aZ then
ts=M.TITLE_PAIR*u
local first,rest="",nil
for word in string.gmatch(title,"%S+")do
if rest~=nil then
rest=rest.." "..word
else
local try=first==""and word or(first.." "..word)
if first~=""and C.width(try,ts)>room then rest=word else first=try end
end
end
U[1],U[2]=first,rest
for i=#U,3,-1 do U[i]=nil end
bd=M.TITLE_TWO*u
h=h+bd
end
M.last=M.last or{}
M.last.titleRoom,M.last.titleLines,M.last.titleScale=room,aZ and#U or 1,ts
M.last.badge,M.last.badgeX,M.last.titleX=aU,aU~=nil and(x+w-bC-aP)or nil,x+bC
C.rect(x,y,w,h,C.PAPER,1)
C.rect(x,y,w,10*u,C.HOT,1)
C.text(aO,x+bC,y+30*u,0.34*u,C.HOT_TEXT,1)
if aU~=nil then
C.numtag(aU,x+w-bC-aP,y+30*u,aP,48*u,0.56*u,C.INK,C.ACC,1,12*u)
end
if aZ then
M.title_scroll(U[1],x+bC,y+50*u,ts,C.HOT_TEXT,1,room,"cardtitle1")
if U[2]~=nil then
M.title_scroll(U[2],x+bC,y+80*u,ts,C.HOT_TEXT,1,dH,"cardtitle")
end
else
M.title_scroll(title,x+bC,y+56*u+(0.62*u-ts)*32,ts,C.HOT_TEXT,1,room,"cardtitle")
end
C.rect(x+bC,y+116*u+bd,w-2*bC,5*u,C.HOT,1)
local by=y+134*u+bd
for i=1,n do C.rtext(a8[i],x+bC,by+(i-1)*bU+16*u,a9,C.INK,1)end
by=by+n*bU+8*u
if bD then
local word=OF.lang.t("Set to")
local value=OF.util.plain(tostring(row.now))
local ww=C.rwidth(word,0.75*u)
local eC=min(w-2*bC,ww+C.rwidth(value,eJ.face*u)+48*u)
C.para(x+bC,by+6*u,eC,36*u,10*u,C.INK,1)
C.rtext(word,x+bC+16*u,by+24*u,0.75*u,C.PAPER,0.7)
C.rtext(value,x+bC+28*u+ww,by+24*u,eJ.face*u,C.ACC,1,eC-ww-44*u,"cardnow")
by=by+52*u
end
if row.disabled~=nil then
C.quad("lock",x+bC,by+8*u,22*u,22*u,C.HOT,1)
C.rtext(OF.lang.t(row.disabled),x+bC+32*u,by+19*u,0.8*u,C.HOT_TEXT,1,w-2*bC-32*u,"cardoff")
by=by+40*u
end
C.finish()
M.last=M.last or{}
M.last.cardY,M.last.cardH,M.last.bodyLines=y,h,n
M.last.cardX,M.last.cardW=x,w
M.log_card(cD,x,y+h+eJ.log.gap*u,w,u,t)
end
local ao={0,0,0}
function M.log_card(eD,x,y,w,u,t)
local C=cut()
local dp=M.G
local az=(OF.notify~=nil and type(OF.notify.feed_entries)=="function")
and OF.notify.feed_entries(30)or nil
if az==nil or#az==0 then return end
local LH=dp.log.lh*u
local dj=eD.footerY-24*u
local eE=floor((dj-y-(dp.log.top+18)*u)/LH)
local n=am(0,min(dp.log.most,#az,eE))
if n<=0 then return end
local eF=28*u
local h=dp.log.top*u+n*LH+18*u
C.begin(1,u)
C.rect(x,y,w,h,C.INK,0.94)
C.rect(x,y,w,6*u,C.ACC,1)
C.text(W("Activity"),x+eF,y+22*u,0.34*u,C.ACC,1)
G.logCount=G.logCount or{}
local key=n.."/"..#az
local bV=G.logCount[key]
if bV==nil then
bV=string.upper(OF.lang.fill("@ of @",n,#az))
G.logCount[key]=bV
end
C.text_right(bV,x+w-eF,y+22*u,dp.log.stamp*u,C.PAPER,0.8)
for i=1,n do
local e=az[i]
local dl=y+dp.log.top*u+(i-1)*LH+LH/2
if i%2==0 then C.rect(x+12*u,dl-LH/2+1*u,w-24*u,LH-2*u,C.PAPER,0.04)end
local eG=ci(e.age)
local eY=C.text_cap_right(eG,x+w-eF,dl,dp.log.stamp*u,C.ACC,0.95)
local dm=C.PAPER
local c=e.colour
if type(c)=="table"then
local r,g,b=c[1]or c.r,c[2]or c.g,c[3]or c.b
if type(r)=="number"and type(g)=="number"and type(b)=="number"then
if OF.hud~=nil and type(OF.hud.readable)=="function"then r,g,b=OF.hud.readable(r,g,b)end
ao[1],ao[2],ao[3]=r,g,b
dm=ao
end
end
local nx=x+eF
local who=e.who~=nil and e.who~=""and e.who or nil
local nw=0
if who~=nil and string.find(who,"\\".."#",1,true)~=nil and OF.util.asks(OF.hud,"name_runs")then
for _,run in ipairs(OF.hud.name_runs(who,"ink"))do
if run.text~=nil and run.text~=""and run.r~=nil then
ao[1],ao[2],ao[3]=run.r,run.g,run.b
nw=nw+C.rtext(run.text,nx+nw,dl,dp.face*u,ao,1)
end
end
elseif who~=nil then
nw=C.rtext(OF.util.name_safe(who),nx,dl,dp.face*u,dm,1)
end
local sx=nx+(nw>0 and nw+10*u or 0)
local room=x+w-eF-eY-18*u-sx
C.rtext(e.text or"",sx,dl,dp.face*u,C.PAPER,1,room,"log"..i)
end
C.finish()
M.last=M.last or{}
M.last.logY,M.last.logH,M.last.logN=y,h,n
end
function M.closing()
local C=cut()
local now=ax()
if now-G.drawnAt>M.MOTION.close or calm()then return end
if G.closedAt<G.drawnAt then G.closedAt=now end
local t=1-C.seg(now-G.closedAt,0,M.MOTION.close)
if t<=0 then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local u,ef,eH=C.unit()
C.begin(1,u)
local e=C.out_cubic(t)
local dx=-1900*u*(1-e)
C.rect(0,0,ef,eH,C.INK,0.25*e)
C.slab(M.G.edge*u+dx,M.G.edgeY*u,u,0.94)
C.headline(G.title or"",M.G.idx*u+dx*0.5,G.headY or M.G.headY*u,u,1,2.8,G.headW or M.HEAD_W)
local top=eH-M.G.bar*u+100*u*(1-e)
C.rect(0,top,ef,M.G.bar*u,C.INK,0.97)
C.rect(0,top-M.G.rule*u,ef,M.G.rule*u,C.ACC,1)
C.finish()
end
function M.page_veil()end
for _,name in ipairs({"chrome","row","plate","stuck","thumb","footer","detail","log_card","closing",
"backdrop"})do
local f=M[name]
if type(f)=="function"then
M[name]=function(...)return OF.edge.solid(f,...)end
end
end
M.SKIN_NAMES={"layout","metrics","rows_in","chrome","backdrop","thumb","footer","detail"}
M.PANEL_NAMES={"level_band","mark_arrival","slider_columns"}
M.HOOKS={row_look="row",slot_look="slot",stuck_look="stuck",cursor_look="cursor_moved",
plate_look="plate",closing_look="closing"}
function M.install()
local dn,panel=OF.panelskin,OF.panel
if dn==nil or panel==nil or OF.edge==nil then return false end
for _,n in ipairs(M.SKIN_NAMES)do dn[n]=M[n]end
for _,n in ipairs(M.PANEL_NAMES)do panel[n]=M[n]end
for eg,name in pairs(M.HOOKS)do panel[eg]=M[name]end
if OF.edgehud~=nil and type(OF.edgehud.applied)=="function"then OF.edgehud.applied()end
M.installed=true
return true
end
M.install()
