OF=OF or{}
OF.edge=OF.edge or{}
local cut=OF.edge
local floor,min,aI,ev,ew,dM=math.floor,math.min,math.max,math.sin,math.cos,math.rad
cut.INK={13,11,18}
cut.LIT={42,38,51}
cut.CELL={31,28,39}
cut.CHIP={52,48,62}
cut.PAPER={244,241,234}
cut.HOT={255,45,85}
cut.HOT_TEXT={200,16,46}
cut.RED={255,59,78}
cut.BLUE={47,125,255}
cut.MUTE={138,132,148}
cut.TRACK={58,54,70}
cut.MOUSE=cut.TRACK
cut.DIM={90,85,102}
cut.SOFT={201,195,184}
cut.GOOD={34,197,94}
cut.PURPLE={168,85,247}
cut.SLATE={100,116,139}
cut.HUD_PLATE={61,66,81}
cut.ALARM={200,30,30}
cut.TITLE={255,210,74}
cut.VERSION={255,136,0}
cut.ACC={255,255,0}
cut.FIXED_ACC={255,255,0}
cut.SLANT=8
cut.SKEW={row=24,cell=16,tag=12,chip=10,tick=8}
cut.GRID={unit=8,L=96,IDX=96,TXT=160,R=952,END=968,CX=1296,CW=560,CP=40}
cut.HL={a=6,aSkew=18,d=4,lap=60,rest=30,tail=220,head=72}
cut.CHIPS={h=40,skew=10,bar=5,gap=4,toLabel=12,between=40,glyph=0.42,label=0.44,
outline=3,lift=0.55}
cut.CHIP_OPTICAL={A=2.9,D=-1.4,F=-1.3,H=1.7,I=-2.2,J=4.7,K=-1.0,L=-1.7,S=1.1,
["4"]=1.9,["5"]=1.1,["8"]=-1.0}
cut.TEX={
tri_l="of_eg_tri_l",tri_r="of_eg_tri_r",gradh="of_eg_gradh",brush="of_eg_brush",
splat="of_eg_splat",burst="of_eg_burst",halftone="of_eg_halftone",stripes="of_eg_stripes",
disc="of_eg_disc",ring="of_eg_ring",glow="of_eg_glow",chev="of_eg_chev",
chev_d="of_eg_chev_d",chev_l="of_eg_chev_l",chev_u="of_eg_chev_u",tick="of_eg_tick",
lock="of_eg_lock",mouse_body="of_eg_mouse_body",mouse_line="of_eg_mouse_line",
mouse_l="of_eg_mouse_l",mouse_r="of_eg_mouse_r",mouse_w="of_eg_mouse_w",glyph_f="of_eg_glyph_f",
logo="oflogo",
}
cut.k=1
local aN={}
local aX=0
function cut.forget_textures()
for key in pairs(aN)do aN[key]=nil end
aX=aX+1
end
function cut.tex(name)
local real=cut.TEX[name]
if real==nil then
real="of_eg_"..name
cut.TEX[name]=real
end
local kept=aN[real]
if kept==nil then
kept=false
if get_texture_info~=nil then
local ok,b7=pcall(get_texture_info,real)
if ok and type(b7)=="table"and(b7.width or 0)>0 then kept=b7 end
end
aN[real]=kept
end
return kept or nil
end
function cut.unit()
local ex,sh=djui_hud_get_screen_width(),djui_hud_get_screen_height()
return min(ex/1920,sh/1080),ex,sh
end
local function cK(c)
c=c/255
if c<=0.03928 then return c/12.92 end
return((c+0.055)/1.055)^2.4
end
function cut.luminance(r,g,b)
return 0.2126*cK(r)+0.7152*cK(g)+0.0722*cK(b)
end
cut.INK_ON_FLOOR=4.5
function cut.contrast(a,b)
local la=cut.luminance(a[1]or 0,a[2]or 0,a[3]or 0)
local lb=cut.luminance(b[1]or 0,b[2]or 0,b[3]or 0)
if la<lb then la,lb=lb,la end
return(la+0.05)/(lb+0.05)
end
cut.LIGHT_FILL=0.4
function cut.readable(bW,a6,least)
if type(bW)~="table"or type(a6)~="table"then return bW end
least=least or cut.INK_ON_FLOOR
if cut.contrast(bW,a6)>=least then return bW end
if bW==cut.HOT and cut.contrast(cut.HOT_TEXT,a6)>=least then return cut.HOT_TEXT end
if cut.luminance(a6[1]or 0,a6[2]or 0,a6[3]or 0)>=cut.LIGHT_FILL then return cut.INK end
return cut.PAPER
end
local aS,ak={},0
function cut.chip_fill(T,least)
if type(T)~="table"or type(T[1])~="number"then return T end
least=least or cut.INK_ON_FLOOR
if cut.luminance(T[1],T[2],T[3])>=cut.LIGHT_FILL then return T end
if cut.contrast(cut.PAPER,T)>=least then return T end
local key=(T[1]*256+T[2])*256+T[3]
local kept=aS[key]
if kept~=nil then return kept end
local r,g,b=T[1],T[2],T[3]
local out={r,g,b}
for step=1,20 do
local k=1-step*0.04
out[1],out[2],out[3]=floor(r*k+0.5),floor(g*k+0.5),floor(b*k+0.5)
if cut.contrast(cut.PAPER,out)>=least then break end
end
if ak>=64 then aS,ak={},0 end
aS[key]=out
ak=ak+1
return out
end
cut.LEGIBLE_FROM=0.1
local ae,N={},0
function cut.legible_rgb(r,g,b,a7,least)
a7=a7 or cut.HUD_PLATE
least=least or cut.INK_ON_FLOOR
local key=((r*256+g)*256+b)*4096+(a7[1]or 0)*16+least
local kept=ae[key]
if kept~=nil then return kept[1],kept[2],kept[3]end
local e4=cut.PAPER
local lf=cut.luminance(a7[1]or 0,a7[2]or 0,a7[3]or 0)
if cut.luminance(r,g,b)<cut.LEGIBLE_FROM then
ae[key]={r,g,b}
N=N+1
return r,g,b
end
local nr,ng,nb=r,g,b
for step=0,25 do
local k=step*0.04
nr,ng,nb=r+(e4[1]-r)*k,g+(e4[2]-g)*k,b+(e4[3]-b)*k
local l=cut.luminance(nr,ng,nb)
local e5,e6=math.max(l,lf),math.min(l,lf)
if(e5+0.05)/(e6+0.05)>=least or l<lf then break end
end
nr,ng,nb=floor(nr+0.5),floor(ng+0.5),floor(nb+0.5)
if N>=512 then ae,N={},0 end
ae[key]={nr,ng,nb}
N=N+1
return nr,ng,nb
end
function cut.ink_on(c)
if type(c)~="table"then return cut.PAPER end
local L=cut.luminance(c[1]or 0,c[2]or 0,c[3]or 0)
local ey=cut.PAPER
local dt=(cut.luminance(ey[1],ey[2],ey[3])+0.05)/(L+0.05)
if dt>=cut.INK_ON_FLOOR then return ey end
if L<(cut.LIGHT_FILL or 0.4)then return ey end
return cut.INK
end
local ag=nil
local aB=false
local bj,bk,b8,b9=1,0,0,0
local G=0
cut.lastUnit=1
function cut.begin(k,u)
cut.k=k or 1
cut.lastUnit=u or cut.lastUnit
if aB then cut.unrotate()end
if G==0 then cut.slim=true end
ag=djui_hud_get_filter~=nil and djui_hud_get_filter()or nil
if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
end
cut.dirty=false
function cut.reset_state()
cut.dirty=false
aB,bj,bk=false,1,0
G=0
cut.slim=true
cut.k=1
ag=nil
end
function cut.finish()
cut.slim=true
cut.flat,cut.mono=false,false
if aB then cut.unrotate()end
if djui_hud_set_filter~=nil and ag~=nil then djui_hud_set_filter(ag)end
ag=nil
cut.k=1
end
function cut.clamp01(t)
if t~=t or t==nil then return 0 end
if t<0 then return 0 elseif t>1 then return 1 end
return t
end
local ab=cut.clamp01
function cut.seg(t,a,b)return ab((t-a)/(b-a))end
function cut.out_cubic(t)t=ab(t)return 1-(1-t)^3 end
function cut.out_back(t)
t=ab(t)
local c=1.9
return 1+(c+1)*(t-1)^3+c*(t-1)^2
end
cut.ROT_SIGN=1
function cut.rotate(cs,e7,py)
if cs==0 or cs==nil then
if aB then cut.unrotate()end
return
end
local r=dM(cs)
bj,bk,b8,b9=ew(r),ev(r),e7 or 0,py or 0
aB=true
cut.dirty=true
djui_hud_set_rotation(floor(cs*cut.ROT_SIGN*65536/360+0.5),0,0)
end
function cut.unrotate()
aB=false
cut.dirty=G~=0
bj,bk=1,0
djui_hud_set_rotation(0,0,0)
end
local function place(x,y)
if not aB then return x,y end
local dx,dy=x-b8,y-b9
return b8+dx*bj+dy*bk,b9-dx*bk+dy*bj
end
cut.place=place
local function byte(v)
v=floor(v+0.5)
if v<0 then return 0 elseif v>255 then return 255 end
return v
end
cut.badColour=nil
local function ca(c)
if type(c)~="table"then return tostring(type(c))end
if c.r~=nil or c.g~=nil or c.b~=nil then
return string.format("{ r = %s, g = %s, b = %s }",tostring(c.r),tostring(c.g),tostring(c.b))
end
return string.format("{ %s, %s, %s }",tostring(c[1]),tostring(c[2]),tostring(c[3]))
end
local function aY(c,a)
local cb=cut.badColour
if cb~=nil then
cb.count=cb.count+1
return
end
local cL="Edge: a colour that is not three numbers ("..ca(c)..", share "
..tostring(a)..") was drawn in the text token"
cut.badColour={said=cL,count=1}
if type(log_to_console)=="function"then pcall(log_to_console,cL,CONSOLE_MESSAGE_WARNING or 1)end
end
local function O(c,a)
local r,g,b
if type(c)=="table"then r,g,b=c[1],c[2],c[3]end
if type(r)~="number"or type(g)~="number"or type(b)~="number"then
aY(c,a)
c=cut.PAPER
r,g,b=c[1],c[2],c[3]
end
if type(a)~="number"then
aY(c,a)
a=1
end
local v=floor(255*a*cut.k+0.5)
r,g,b=floor(r+0.5),floor(g+0.5),floor(b+0.5)
if r<0 then r=0 elseif r>255 then r=255 end
if g<0 then g=0 elseif g>255 then g=255 end
if b<0 then b=0 elseif b>255 then b=255 end
if v<0 then v=0 elseif v>255 then v=255 end
djui_hud_set_color(r,g,b,v)
end
function cut.rect(x,y,w,h,c,a)
a=a or 1
if w<=0 or h<=0 or a*cut.k<=0.002 then return end
O(c,a)
x,y=place(x,y)
djui_hud_render_rect(x,y,w,h)
end
function cut.quad(name,x,y,w,h,c,a)
if name=="splat"and cut.slim then
return cut.para(x+w*0.08,y+h*0.32,w*0.84,h*0.36,h*0.08,c or cut.PAPER,a)
end
a=a or 1
if w==0 or h==0 or a*cut.k<=0.002 then return false end
local bL=cut.tex(name)
if bL==nil then return false end
O(c or cut.PAPER,a)
x,y=place(x,y)
djui_hud_render_texture(bL,x,y,w/bL.width,h/bL.height)
return true
end
function cut.art(bl,x,y,w,h,c,a)
a=a or 1
if bl==nil or(bl.width or 0)<=0 or w==0 or h==0 or a*cut.k<=0.002 then return false end
O(c or cut.PAPER,a)
x,y=place(x,y)
djui_hud_render_texture(bl,x,y,w/bl.width,h/bl.height)
return true
end
cut.PARA_SEAM=0.75
local cM,cN,ct=nil,nil,-1
function cut.para(x,y,w,h,aC,c,a)
a=a or 1
if w<=0 or h<=0 or a*cut.k<=0.002 then return end
if aC==nil or aC<=0 then return cut.rect(x,y,w,h,c,a)end
aC=min(aC,w/2)
O(c,a)
local rx,ry=place(x+aC-cut.PARA_SEAM,y)
djui_hud_render_rect(rx,ry,w-2*aC+2*cut.PARA_SEAM,h)
if ct~=aX then cM,cN,ct=cut.tex("tri_l"),cut.tex("tri_r"),aX end
local L,e2=cM,cN
if L~=nil and e2~=nil then
local lx,ly=place(x,y)
djui_hud_render_texture(L,lx,ly,aC/L.width,h/L.height)
local qx,qy=place(x+w-aC,y)
djui_hud_render_texture(e2,qx,qy,aC/e2.width,h/e2.height)
end
end
function cut.para_slice(x,y,w,h,cc,t0,t1,c,a)
local tl=x+cc*(1-t0/h)
local tr=x+w-cc*t0/h
local dV=x+cc*(1-t1/h)
cut.para(dV,y+t0,tr-dV,t1-t0,tl-dV,c,a)
end
function cut.para_frame(x,y,w,h,dW,t,c,a)
cut.para(x-t,y-t,w+2*t,h+2*t,dW,c,a)
end
function cut.fade(x,y,w,h,c,a)
return cut.quad("gradh",x,y,w,h,c,a)
end
local P={
1,9,25,54,1,2,31,31,1,7,45,55,1,10,45,54,1,8,47,53,1,9,49,55,1,2,19,31,1,5,29,59,14,5,42,59,
1,4,33,36,1,19,39,54,1,29,25,63,2,22,34,41,4,28,28,54,1,4,35,54,1,14,40,53,2,14,34,53,
1,13,41,53,1,13,45,53,2,12,38,53,1,13,43,53,1,14,40,53,1,14,42,53,1,13,42,53,1,13,40,53,
1,13,25,55,1,12,26,63,1,15,36,54,1,19,36,49,14,15,49,54,1,10,48,53,1,11,45,52,1,13,44,52,
1,11,41,52,1,11,44,52,1,11,42,53,2,14,42,52,1,10,46,52,1,12,41,52,1,10,44,53,1,12,30,52,
1,9,46,52,2,7,47,54,1,10,45,53,1,6,45,53,1,10,41,55,1,12,42,52,1,9,43,53,1,11,43,53,1,12,43,53,
1,10,51,53,1,12,41,53,1,16,41,54,1,10,44,53,1,11,46,56,2,8,49,55,2,9,50,53,1,11,45,53,
1,5,28,56,1,8,45,53,14,6,40,57,1,3,36,39,1,23,58,41,1,3,31,31,1,21,39,54,1,9,35,54,1,22,35,53,
1,9,34,54,1,21,37,54,1,11,35,53,1,19,32,61,1,10,33,53,1,12,22,53,1,13,37,62,1,9,36,57,
1,9,24,54,2,20,39,54,1,21,33,54,1,21,36,53,1,19,35,62,1,19,35,62,2,20,37,53,1,21,41,53,
2,16,35,53,1,21,36,53,1,18,36,53,1,21,38,53,1,19,41,55,1,21,33,61,1,21,34,53,1,1,31,63,
1,9,18,53,14,1,44,63,2,18,55,45,
}
cut.INK_TABLE=P
local bn=768
local kept,U,aQ={},0,nil
local function bg(cO)
if aQ~=djui_hud_measure_text or U>=bn then
kept,U,aQ={},0,djui_hud_measure_text
end
local aZ=kept[cO]
if aZ==nil then
aZ={}
kept[cO]=aZ
end
return aZ
end
cut.KERN_GAP=-6
cut.KERN_LEAST=8
local bX={[39]=true,[40]=true,[41]=true,[45]=true,[62]=true,[91]=true,[93]=true,[34]=true}
local function bE(b)
return b~=nil and bX[b]==true
end
local ay={}
function cut.kern_pull(a,b)
if not(bE(a)or bE(b))then return 0 end
if a==nil or b==nil or a<=32 or b<=32 or a>=127 or b>=127 then return 0 end
local bY=ay[a]
if bY==nil or ay.m~=djui_hud_measure_text then
if ay.m~=djui_hud_measure_text then ay={m=djui_hud_measure_text}end
bY=djui_hud_measure_text(string.char(a))or 0
ay[a]=bY
end
local ez=P[(a-33)*4+3]
local eA=P[(b-33)*4+1]
local want=ez-eA+cut.KERN_GAP
if want-bY>-cut.KERN_LEAST then return 0 end
return want-bY
end
local cP=string.char(92,35)
local function aT(s)
return string.find(s,"['()%->%[%]\"]")~=nil and string.find(s,cP,1,true)==nil
end
cut.has_mark=aT
local function bM(s)
local n,cQ=#s,0
local cd=nil
for i=1,n do
local b=string.byte(s,i)
if cd~=nil then cQ=cQ+cut.kern_pull(cd,b)end
cd=b
end
return cQ
end
cut.slim=true
local aq=(72-33)*4
cut.SLIM={most=1.05,k=(P[aq+4]-P[aq+2])/20}
local function J(scale,dX)
if dX~=nil or not cut.slim or scale==nil then return nil end
if scale>=cut.SLIM.most*(cut.lastUnit or 1)then return nil end
return scale*cut.SLIM.k
end
cut.slim_scale=J
function cut.solid(fn,...)
local was=cut.slim
cut.slim=false
G=G+1
cut.dirty=true
local a,b,c=fn(...)
G=G>0 and G-1 or 0
cut.slim=was
return a,b,c
end
cut.FLOOR={cap=7}
cut.CAP_TITLE=P[aq+4]-P[aq+2]
cut.CAP_ROW=20
function cut.px_per_unit()
if djui_hud_get_resolution~=nil and RESOLUTION_DJUI~=nil
and djui_hud_get_resolution()~=RESOLUTION_DJUI then return nil end
if djui_gfx_get_scale==nil then return 1 end
local dY=djui_gfx_get_scale()
if type(dY)~="number"or dY<=0 then return 1 end
return dY
end
function cut.lift(scale,rows)
if type(scale)~="number"or scale<=0 then return scale end
local eB=cut.px_per_unit()
if eB==nil then return scale end
local least=cut.FLOOR.cap/((rows or cut.CAP_TITLE)*eB)
if scale<least then return least end
return scale
end
function cut.cap_rows(ce)
if ce==nil or ce==FONT_MENU then return cut.CAP_TITLE end
if ce==FONT_HUD then return 14 end
return cut.CAP_ROW
end
local ad=cut.lift
function cut.reflow(step,scale,dZ)
if type(scale)~="number"or scale<=0 then return step end
return step*ad(scale,cut.cap_rows(dZ))/scale
end
local bZ="\xE2\x98"
function cut.width(s,scale,aD)
scale=ad(scale,cut.cap_rows(aD))
local eC=J(scale,aD)
if eC~=nil then
djui_hud_set_font(FONT_ALIASED)
return cut.rwidth(s,eC)
end
aD=aD or FONT_MENU
djui_hud_set_font(aD)
local b_=bg(aD)
local w=b_[s]
if w==nil then
if cut.star_width~=nil and OF.util.has_star(s)then
w=cut.star_width(s,aD)
djui_hud_set_font(aD)
else
w=djui_hud_measure_text(s)
if aD==FONT_MENU and aT(s)then w=w+bM(s)end
end
b_[s]=w
U=U+1
end
return w*(scale or 1)
end
local width=cut.width
local a8={}
local a_,aE=nil,0
local function bF(s)
if a_~=djui_hud_measure_text or aE>=bn then
a8,aE,a_={},0,djui_hud_measure_text
end
local box=a8[s]
if box~=nil then return box end
local eD,d_,x1,y1=nil,1e9,nil,-1e9
local n=#s
local first,cf=nil,nil
for i=1,n do
local b=string.byte(s,i)
if b>32 and b<127 then
local at=(b-33)*4
if first==nil then first=at end
cf=i
if P[at+2]<d_ then d_=P[at+2]end
if P[at+4]>y1 then y1=P[at+4]end
end
end
if first==nil then
box={0,0,0,0}
else
eD=P[first+1]
local cR=(string.byte(s,cf)-33)*4
local before=width(string.sub(s,1,cf-1),1,FONT_MENU)
x1=before+P[cR+3]
box={eD,d_,x1,y1}
end
a8[s]=box
aE=aE+1
return box
end
cut.ink_box=bF
function cut.text(s,x,y,scale,c,a,av)
local bo=ad(scale,cut.cap_rows(av))
if bo~=scale then
local eE=(av==nil or av==FONT_MENU)and(P[aq+2]+P[aq+4])*0.5 or 16
y=y+eE*(scale-bo)
scale=bo
end
local eF=J(scale,av)
if eF~=nil then
return cut.rtext(s,x,y+(P[aq+2]+P[aq+4])*0.5*scale,eF,c,a)
end
a=a or 1
av=av or FONT_MENU
local w=width(s,scale,av)
if a*cut.k<=0.002 then return w end
if cut.star_text~=nil and OF.util.has_marks(s)then
cut.star_text(s,x,y,scale,c,a,av)
return w
end
O(c or cut.PAPER,a)
if av==FONT_MENU and aT(s)then
local n,from,cS,cg=#s,1,0,nil
for i=1,n+1 do
local b=i<=n and string.byte(s,i)or nil
local cT=(cg~=nil and b~=nil)and cut.kern_pull(cg,b)or 0
if b==nil or cT~=0 then
local run=string.sub(s,from,i-1)
local e8,py=place(x+cS*scale,y)
djui_hud_print_text(run,e8,py,scale)
local b0=bg(av)
local rw=b0[run]
if rw==nil then
rw=djui_hud_measure_text(run)or 0
b0[run]=rw
U=U+1
end
cS=cS+rw+cT
from=i
end
cg=b
end
return w
end
x,y=place(x,y)
djui_hud_print_text(s,x,y,scale)
return w
end
function cut.text_right(s,du,y,scale,c,a,cU)
local w=width(s,scale,cU)
cut.text(s,du-w,y,scale,c,a,cU)
return w
end
function cut.text_ink(s,eG,eH,scale,c,a)
scale=ad(scale,cut.CAP_TITLE)
local eI=J(scale,nil)
if eI~=nil then return cut.rtext_ink(s,eG,eH,eI,c,a)end
local b=bF(s)
return cut.text(s,eG-(b[1]+b[3])*0.5*scale,eH-(b[2]+b[4])*0.5*scale,scale,c,a)
end
local az=(P[(72-33)*4+2]+P[(72-33)*4+4])*0.5
cut.CAP_MID=az
function cut.text_cap(s,x,e9,scale,c,a)
scale=ad(scale,cut.CAP_TITLE)
return cut.text(s,x,e9-az*scale,scale,c,a)
end
function cut.name_cap(s,x,d0,scale,c,a,room,key)
if type(s)~="string"then s=tostring(s or"")end
scale=ad(scale,cut.CAP_TITLE)
local w=width(s,scale)
if room==nil or w<=room+0.5 then return cut.text_cap(s,x,d0,scale,c,a)end
local ss=J(scale,nil)
if ss==nil then
local cV=cut.fit_scale(s,scale,room)
ss=J(cV,nil)
if ss==nil then return cut.text_cap(cut.fit(s,cV,room),x,d0,cV,c,a)end
end
cut.rtext(s,x,d0,ss,c,a,room,key or s)
return room
end
function cut.text_cap_right(s,dv,fa,scale,c,a)
scale=ad(scale,cut.CAP_TITLE)
local w=width(s,scale)
cut.text(s,dv-w,fa-az*scale,scale,c,a)
return w
end
local function aF(s,scale,face)
if face==FONT_SPECIAL and cut.slim then return cut.rwidth(s,scale)end
return width(s,scale,face)
end
cut.face_width=aF
function cut.fit_scale(s,want,room,least)
least=least or want*0.6
local w=width(s,want)
if w<=0 or w<=room then return want end
local k=want*room/w
if J(want,nil)==nil and J(k,nil)~=nil then
local ws=width(s,k)
if ws>0 then k=min(k*room/ws,cut.SLIM.most*(cut.lastUnit or 1)*0.9999)end
end
return aI(least,k)
end
local a9,aG,a0={},0,nil
function cut.fit(s,scale,room,bN)
local w
if bN==FONT_SPECIAL and cut.slim then w=cut.rwidth(s,scale)else w=width(s,scale,bN)end
if w<=room then return s end
if aG>=bn or a0~=djui_hud_measure_text then
a9,aG,a0={},0,djui_hud_measure_text
end
local fk=(bN or 0)+(cut.slim and 0.5 or 0)
local aJ=a9[fk]
if aJ==nil then aJ={}a9[fk]=aJ end
local aK=aJ[s]
if aK==nil then aK={}aJ[s]=aK end
local aA=aK[scale]
if aA==nil then aA={}aK[scale]=aA end
local rk=floor(room)
local b1=aA[rk]
if b1~=nil then return b1 end
local lo,hi=0,#s
while lo<hi do
local cW=floor((lo+hi+1)/2)
if aF(string.sub(s,1,cW).."...",scale,bN)<=room then lo=cW else hi=cW-1 end
end
while lo>0 and lo<#s do
local eJ=string.byte(s,lo+1)
if eJ<128 or eJ>191 then break end
lo=lo-1
end
local at=1
for _=1,#s do
local from,to=string.find(s,"\\".."#%x*".."\\",at)
if from==nil or from>lo then break end
if to>lo then lo=from-1 break end
at=to+1
end
b1=string.sub(s,1,lo).."..."
aA[rk]=b1
aG=aG+1
return b1
end
function cut.special(s,x,y,scale,c,a)
local bp=ad(scale,cut.CAP_ROW)
if bp~=scale then
y=y+16*(scale-bp)
scale=bp
end
if cut.slim then return cut.rtext(s,x,y+16*scale,scale,c or cut.INK,a)end
a=a or 1
local total=width(s,scale,FONT_SPECIAL)
if a*cut.k<=0.002 then return total end
local cu=cut.tex("glyph_f")
if cu==nil or string.find(s,"f",1,true)==nil then
O(c or cut.INK,a)
djui_hud_set_font(FONT_SPECIAL)
local fc,py=place(x,y)
djui_hud_print_text(s,fc,py,scale)
return total
end
local fW=width("f",scale,FONT_SPECIAL)
local at,bG=1,x
while at<=#s do
local f=string.find(s,"f",at,true)
local run=string.sub(s,at,(f or(#s+1))-1)
if run~=""then
O(c or cut.INK,a)
djui_hud_set_font(FONT_SPECIAL)
local fd,py=place(bG,y)
djui_hud_print_text(run,fd,py,scale)
bG=bG+width(run,scale,FONT_SPECIAL)
end
if f==nil then break end
O(c or cut.INK,a)
local gx,gy=place(bG,y)
if djui_hud_set_filter~=nil and FILTER_NEAREST~=nil then djui_hud_set_filter(FILTER_NEAREST)end
djui_hud_render_texture(cu,gx,gy,2*scale,2*scale)
if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
bG=bG+fW
at=f+1
end
return total
end
function cut.wrap(text,scale,room,out,most,cX)
for i=#out,1,-1 do out[i]=nil end
local line=""
for word in string.gmatch(tostring(text or""),"%S+")do
local try=line==""and word or(line.." "..word)
if line~=""and aF(try,scale,cX)>room then
out[#out+1]=line
line=word
if most~=nil and#out>=most then break end
else
line=try
end
end
if line~=""and(most==nil or#out<most)then out[#out+1]=line end
if most~=nil and#out>=most and line~=out[#out]then
out[#out]=cut.fit(out[#out].." ...",scale,room,cX)
end
return#out
end
cut.ROWF={scale=0.85,pitch=36,cell=32,speed=1,pause=45,fadeW=14}
local bO,X,aw={},0,nil
local function al(scale)
local cY=OF.hud
if cY~=nil and type(cY.star_slot)=="function"then
local _,_,d1=cY.star_slot(20*scale)
return d1
end
return 26*scale
end
cut.star_slot=al
local a1,sub=string.byte,string.sub
local function a2(s,i)
local n=#s
if i>n then return nil end
local j=i+1
while j<=n do
local c=a1(s,j)
if c<128 or c>191 then break end
j=j+1
end
return sub(s,i,j-1),j
end
cut.next_glyph=a2
local function dN(dw)
if dw=="\127"then return"full"end
if#dw==3 and sub(dw,1,2)==bZ then
local cZ=a1(dw,3)
if cZ==0x85 then return"full"elseif cZ==0x86 then return"hollow"end
end
return nil
end
function cut.star_cap(c_)
if c_==FONT_MENU or c_==nil then return P[aq+2],P[aq+4]end
return 6,26
end
local function aa(s,c)
if type(c)~="table"or type(c[1])~="number"then c=cut.PAPER end
local light=cut.luminance(c[1],c[2],c[3])<0.25
return OF.hud.ink_runs(s,floor(c[1]+0.5),floor(c[2]+0.5),floor(c[3]+0.5),light)
end
cut.name_runs=aa
cut.flat=false
cut.mono=false
local function ba(run)
local t=run.rgb
if t==nil then
t={run.r,run.g,run.b}
run.rgb=t
end
return t
end
function cut.star_width(s,c0)
djui_hud_set_font(c0)
local top,base=cut.star_cap(c0)
local c1=OF.hud
local c2=(base-top)*1.4
if c1~=nil and type(c1.star_slot)=="function"then
local _,_,sl=c1.star_slot(base-top)
c2=sl
end
local runs=aa(s,nil)
local w=0
for i=1,#runs do
local run=runs[i]
if run.star~=nil then w=w+c2
elseif run.text~=""then w=w+djui_hud_measure_text(run.text)end
end
return w
end
function cut.star_text(s,x,y,scale,c,a,ch)
local top,base=cut.star_cap(ch)
local bq,bH=y+top*scale,y+base*scale
local dO=OF.hud
local runs=aa(s,c)
local a3=x
a=a or 1
local dA=floor(255*a*cut.k)
for i=1,#runs do
local run=runs[i]
if run.star~=nil then
local fe,py=place(a3,bq)
if cut.flat then
local _,_,sl=dO.star_slot(bH-bq)
a3=a3+sl
else
a3=a3+dO.name_star(run.star,fe,py,py+(bH-bq),dA,nil,run)
end
elseif run.text~=""then
djui_hud_set_font(ch)
O((cut.flat or cut.mono)and(c or cut.PAPER)or ba(run),a)
local ff,py=place(a3,y)
djui_hud_print_text(run.text,ff,py,scale)
a3=a3+djui_hud_measure_text(run.text)*scale
end
end
djui_hud_set_font(ch)
return a3-x
end
function cut.rwidth(s,scale)
if type(s)~="string"then s=tostring(s or"")end
scale=ad(scale or 1,cut.CAP_ROW)
local w1=bO[s]
if w1~=nil and aw==djui_hud_measure_text then return w1*(scale or 1)end
if X>=bn or aw~=djui_hud_measure_text then
bO,X,aw={},0,djui_hud_measure_text
end
if not OF.util.has_star(s)then
w1=width(s,1,FONT_ALIASED)
bO[s]=w1
X=X+1
return w1*(scale or 1)
end
if w1==nil then
w1=0
local d2=al(1)
local runs=aa(s,nil)
for r=1,#runs do
local run=runs[r]
if run.star~=nil then w1=w1+d2
elseif run.text~=""then w1=w1+width(run.text,1,FONT_ALIASED)end
end
bO[s]=w1
X=X+1
end
return w1*(scale or 1)
end
local br,aO={},0
function cut.marquee_frame(key,text)
local now=get_global_timer~=nil and(get_global_timer()or 0)or 0
local aL=br[key]
if aL==nil or aL.text~=text then
if aL==nil then
if aO>=128 then br,aO={},0 end
aO=aO+1
aL={}
br[key]=aL
end
aL.text,aL.at=text,now
end
return now-aL.at
end
function cut.marquee_offset(bs,frame,speed)
if bs<=0 then return 0 end
local e3=cut.ROWF
speed=speed or e3.speed
local moving=bs/speed
local phase=(frame or 0)%(e3.pause+moving+e3.pause)
return aI(0,min(bs,(phase-e3.pause)*speed))
end
local function ci(s,d3,d4,scale,c,a,room,offset,d5)
local y=d4-16*scale
local b2,cE=d4-10*scale,d4+10*scale
local dB=cut.ROWF.fadeW*scale
local d6=al(scale)
local b3=d5 and aI(1,cut.lastUnit or 1)or nil
local c3=0
local c4=OF.hud
local runs=aa(s,c)
for r=1,#runs do
local run=runs[r]
local text=run.star~=nil and"*"or run.text
local dP=run.star==nil and((cut.flat or cut.mono)and c or ba(run))or nil
local i=1
while true do
local c5,j=a2(text,i)
if c5==nil then break end
i=j
local kind=run.star
local cv=kind~=nil and d6 or width(c5,scale,FONT_ALIASED)
local c6=d3+c3-(offset or 0)
local k=1
if room~=nil then
local hidden=aI(0,d3-c6)
local kL=cv>0 and(1-hidden/cv)or 0
local kR=ab(((d3+room)-(c6+cv))/dB)
k=min(kL,kR)
end
if k>0.01 and c5~=" "then
if kind~=nil then
if not cut.flat and c4~=nil and type(c4.name_star)=="function"then
local fg,sy=place(c6,b2)
c4.name_star(kind,fg,sy,sy+(cE-b2),floor(255*a*k*cut.k))
end
else
cut.text(c5,c6,y,scale,dP,a*k,FONT_ALIASED)
if b3~=nil then cut.text(c5,c6+b3,y,scale,dP,a*k,FONT_ALIASED)end
end
end
c3=c3+cv
end
end
end
cut.NEAR_FIT=1.12
function cut.rtext(s,x,cF,scale,c,a,room,key,bP)
if type(s)~="string"then s=tostring(s or"")end
scale=ad(scale,cut.CAP_ROW)
a=a or 1
local bI=OF.util.has_marks(s)
local w=bI and cut.rwidth(s,scale)or width(s,scale,FONT_ALIASED)
if a*cut.k<=0.002 then return room~=nil and min(w,room)or w end
if not bI and(room==nil or w<=room+0.5)then
local y=cF-16*scale
O(c or cut.PAPER,a)
local d7,py=place(x,y)
djui_hud_print_text(s,d7,py,scale)
if bP then
d7,py=place(x+aI(1,cut.lastUnit or 1),y)
djui_hud_print_text(s,d7,py,scale)
end
return w
end
if room==nil or w<=room+0.5 then
local y=cF-16*scale
local b4,cG=cF-10*scale,cF+10*scale
local d8=al(scale)
local c7=OF.hud
local bt=x
local runs=aa(s,c)
djui_hud_set_font(FONT_ALIASED)
for r=1,#runs do
local run=runs[r]
if run.star~=nil then
if not cut.flat and c7~=nil and type(c7.name_star)=="function"then
local fh,eK=place(bt,b4)
c7.name_star(run.star,fh,eK,eK+(cG-b4),floor(255*a*cut.k),nil,run)
end
bt=bt+d8
elseif run.text~=""then
local eM=(cut.flat or cut.mono)and(c or cut.PAPER)or ba(run)
O(eM,a)
local d9,py=place(bt,y)
djui_hud_print_text(run.text,d9,py,scale)
if bP then
d9,py=place(bt+aI(1,cut.lastUnit or 1),y)
djui_hud_print_text(run.text,d9,py,scale)
end
bt=bt+width(run.text,scale,FONT_ALIASED)
djui_hud_set_font(FONT_ALIASED)
end
end
return w
end
if w<=room*cut.NEAR_FIT then
return cut.rtext(s,x,cF,scale*room/w,c,a,nil,nil,bP)
end
local dC=cut.ROWF.fadeW*scale
local c8=w-room+dC
local frame=cut.marquee_frame(key or s,s)
local offset=cut.marquee_offset(c8,frame,cut.ROWF.speed*(cut.lastUnit or 1))
ci(s,x,cF,scale,c,a,room,offset,bP)
return room
end
function cut.rtext_right(s,cw,eN,scale,c,a,room,key)
if type(s)~="string"then s=tostring(s or"")end
local asked=scale
scale=ad(scale,cut.CAP_ROW)
local w=cut.rwidth(s,scale)
if room~=nil and w>room+0.5 and key~=nil then
cut.rtext(s,cw-room,eN,asked,c,a,room,key)
return room
end
if room~=nil and w>room+0.5 then
s=cut.fit(s,scale,room,FONT_ALIASED)
w=cut.rwidth(s,scale)
end
cut.rtext(s,cw-w,eN,scale,c,a)
return w
end
function cut.rtext_mid(s,fi,fj,scale,c,a,ea)
scale=ad(scale,cut.CAP_ROW)
local w=cut.rwidth(s,scale)
cut.rtext(s,fi-w/2,fj,scale,c,a,nil,nil,ea)
return w
end
local aU,am={},0
function cut.rtext_ink(s,eO,eP,scale,c,a,cj)
if type(s)~="string"then s=tostring(s or"")end
scale=ad(scale,cut.CAP_ROW)
local m=OF.hud~=nil and OF.hud.INK~=nil and OF.hud.INK.board or nil
if m==nil or#s==0 then return cut.rtext_mid(s,eO,eP,scale,c,a,cj)end
local kept=aU[s]
if kept==nil then
local n=#s
local l,r=0,width(s,1,FONT_ALIASED)
local fb,eb=a1(s,1),a1(s,n)
if fb>=33 and fb<=126 then l=m.l[fb-32]or 0 end
if eb>=33 and eb<=126 then
r=(n>1 and width(sub(s,1,n-1),1,FONT_ALIASED)or 0)+(m.r[eb-32]or r)
end
if am>=bn then aU,am={},0 end
kept={(l+r)*0.5,r-l,(m.top+m.base)*0.5}
aU[s]=kept
am=am+1
end
local eQ=cj and aI(1,cut.lastUnit or 1)or 0
local y=eP-kept[3]*scale
local x=eO-kept[1]*scale-eQ/2
width(s,scale,FONT_ALIASED)
O(c or cut.PAPER,a or 1)
local ec,py=place(x,y)
djui_hud_print_text(s,ec,py,scale)
if cj then
ec,py=place(x+eQ,y)
djui_hud_print_text(s,ec,py,scale)
end
return kept[2]*scale
end
function cut.litframe(x,y,w,h,bb,a)
local u=cut.lastUnit or 1
local t=4*u
bb=bb or 0
cut.para(x-t-bb/4,y-t,w+2*t+bb/2,h+2*t,bb+2*u,cut.ACC,a)
cut.para(x,y,w,h,bb,cut.LIT,a)
end
function cut.slimtag(x,y,w,h,c9,on,a,dD)
if on then cut.litframe(x,y,w,h,c9,a)
else cut.para(x,y,w,h,c9,cut.CELL,(dD or 0.94)*(a or 1))end
end
function cut.slab(cx,da,u,a)
local top,h=-400*u,1900*u
local left=cx-2370*u
cut.rotate(cut.SLANT,cx-570*u,da)
cut.rect(left,top,2370*u,h,cut.INK,a or 0.94)
cut.rect(left+2370*u,top,20*u,h,cut.ACC,1)
cut.rect(left+2390*u,top,30*u,h,cut.HOT,1)
cut.fade(left+2420*u,top,420*u,h,cut.INK,0.6)
cut.unrotate()
end
function cut.slab_edge(dE,db,y)
return dE+math.tan(dM(cut.SLANT))*(y-db)
end
function cut.headline(s,x,y,u,t,want,ed)
t=t==nil and 1 or t
local eR=width(s,1)
local sc=min(want or 2.8,(ed or 600)/aI(1,eR))*u
local k=cut.out_back(t)
local s2=sc*(2-k)
local a=ab(t*3)
if a<=0 then return sc end
local eS,eT=x,y+100*u
cut.rotate(cut.SLANT,eS,eT)
cut.quad("brush",x-40*u,y+5*s2,eR*s2+120*u,200*s2/3,cut.ACC,0.95*a)
local off=12*s2/2.8
cut.text(s,x+off,y+off,s2,cut.HOT,a)
cut.text(s,x,y,s2,cut.PAPER,a)
cut.unrotate()
return sc
end
function cut.brand(x,y,u,sub,a)
local ee=0.5*u
local dc=y+az*ee
local L=44*u
cut.quad("logo",x,dc-L/2,L,L,cut.PAPER,a)
local tx=x+L+12*u
tx=tx+cut.text_cap("OLD",tx,dc,ee,cut.FIXED_ACC,a)
tx=tx+cut.text_cap("FART",tx,dc,ee,cut.PAPER,a)
local bQ=tx+24*u
if sub~=nil and sub~=""then bQ=bQ+cut.text_cap(sub,bQ,dc,0.36*u,cut.PAPER,0.7*a)end
return bQ,dc
end
function cut.card(x,y,w,h,u,a,bu,title,bR)
local eu=cut.GRID.CP*u
cut.rect(x,y,w,h,cut.PAPER,a)
cut.rect(x,y,w,12*u,cut.HOT,a)
if bu~=nil and bu~=""then cut.text(bu,x+eu,y+40*u,0.40*u,cut.HOT_TEXT,a)end
local aM=0
if bR~=nil and bR~=""then
aM=104*u
cut.numtag(bR,x+w-eu-aM,y+36*u,aM,56*u,0.66*u,cut.INK,cut.ACC,a)
end
if title~=nil and title~=""then
local room=w-2*eu-(aM>0 and aM+40*u or 0)
local ef=cut.fit_scale(title,0.9*u,room,0.5*u)
local top=y+72*u+(0.9*u-ef)*32
cut.name_cap(title,x+eu,top+az*ef,ef,cut.HOT_TEXT,a,room,"card:title")
end
cut.rect(x+eu,y+144*u,w-2*eu,6*u,cut.ACC,a)
return y+168*u
end
function cut.numtag(s,x,y,w,h,scale,bS,eU,a,eg)
bS=cut.chip_fill(bS or cut.INK)
cut.para(x,y,w,h,eg or 14*(h/56),bS,a)
cut.text_ink(s,x+w/2,y+h/2,scale,cut.readable(eU or cut.ACC,bS),a)
end
function cut.hl_A(x,y,w,h,bw,a)
local t=cut.HL.a*(cut.lastUnit or 1)
local s=(bw~=nil and bw>0)and bw or cut.HL.aSkew*(cut.lastUnit or 1)
if bw~=nil and bw>0 then
cut.para(x-t,y-t,w+2*t,h+2*t,s,cut.ACC,a)
else
cut.para(x-t-s/2,y-t,w+2*t+s,h+2*t,s,cut.ACC,a)
end
end
function cut.hl_A_ring(x,y,w,h,ck,a)
local t=cut.HL.a*(cut.lastUnit or 1)
ck=ck or 0
local S=ck*(h+2*t)/h
cut.para_slice(x-t,y-t,w+2*t,h+2*t,S,0,t,cut.ACC,a)
cut.para_slice(x-t,y-t,w+2*t,h+2*t,S,h+t,h+2*t,cut.ACC,a)
cut.para(x-t,y-t,t+S,h+2*t,S,cut.ACC,a)
cut.para(x+w-S+t,y-t,t+S,h+2*t,S,cut.ACC,a)
end
function cut.para_window(x,y,w,h,aV,dd,eh,hs,c,a)
a=a or 1
if a*cut.k<=0.002 then return end
local L,fx=cut.tex("tri_l"),cut.tex("tri_r")
cut.rect(x+aV-0.75,y,dd-x-aV+0.75,h,c,a)
cut.rect(dd,y,hs,eh-y,c,a)
cut.rect(dd,eh+hs,hs,y+h-eh-hs,c,a)
cut.rect(dd+hs,y,x+w-aV-dd-hs+0.75,h,c,a)
if L~=nil and fx~=nil and aV>0 then
cut.quad("tri_l",x,y,aV,h,c,a)
cut.quad("tri_r",x+w-aV,y,aV,h,c,a)
end
end
function cut.tri(fl,fm,w,h,up,c,a)
local u=cut.lastUnit or 1
local px=math.max(1,floor(u+0.5))
local n=math.max(2,floor(h/px+0.5))
local top=floor(fm-n*px/2+0.5)
for k=0,n-1 do
local f=up and((k+1)/n)or((n-k)/n)
local eV=math.max(px,floor(w*f/2+0.5)*2)
cut.rect(floor(fl-eV/2+0.5),top+k*px,eV,px,c,a)
end
end
function cut.lit(x,y,w,h,de,a)
cut.hl_A(x,y,w,h,de,a)
cut.para(x,y,w,h,de or 0,cut.LIT,a)
end
function cut.hl_frame(x,y,w,h,a,dF,col)
local t=(dF or cut.HL.d)*(cut.lastUnit or 1)
col=col or cut.ACC
cut.rect(x-t,y-t,w+2*t,t,col,a)
cut.rect(x-t,y+h,w+2*t,t,col,a)
cut.rect(x-t,y,t,h,col,a)
cut.rect(x+w,y,t,h,col,a)
end
cut.HOLD_BEADS=20
function cut.hold_ring(fo,fp,r,ei,a,u)
local n=cut.HOLD_BEADS
local eW=math.floor(cut.clamp01(ei or 0)*n+0.5)
local b=math.max(2,5*(u or 1))
for k=0,n-1 do
local dQ=2*math.pi*k/n
local x=fo+math.sin(dQ)*r-b/2
local y=fp-math.cos(dQ)*r-b/2
cut.rect(x,y,b,b,k<eW and cut.ACC or cut.TRACK,a or 1)
end
end
function cut.hl_D(x,y,w,h,dG,a,cy,col)
local u=cut.lastUnit or 1
local t=(cy or cut.HL.d)*u
cut.hl_frame(x,y,w,h,a,cy,col)
local dH=cut.HL.lap+cut.HL.rest
local f=(dG or 0)%dH
if f>=cut.HL.lap then return end
local p=(f/cut.HL.lap)*2*(w+h)
local hx,hy,dx,dy
if p<w then hx,hy,dx,dy=x+p,y-t/2,1,0
elseif p<w+h then hx,hy,dx,dy=x+w+t/2,y+(p-w),0,1
elseif p<2*w+h then hx,hy,dx,dy=x+w-(p-w-h),y+h+t/2,-1,0
else hx,hy,dx,dy=x-t/2,y+h-(p-2*w-h),0,-1 end
local cl=min(cut.HL.tail*u,(dx~=0)and w or h)
if dx==1 then cut.quad("gradh",hx,hy-t/2,-cl,t,cut.PAPER,a)
elseif dx==-1 then cut.quad("gradh",hx,hy-t/2,cl,t,cut.PAPER,a)
else
cut.rotate(dy==1 and 90 or-90,hx,hy)
cut.quad("gradh",hx,hy-t/2,-cl,t,cut.PAPER,a)
cut.unrotate()
end
local g=cut.HL.head*u
cut.quad("glow",hx-g/2,hy-g/2,g,g,cut.PAPER,a)
end
function cut.tick(x,y,s,on,a)
local k=s/40
local K=8*k
cut.para(x-3*k,y-3*k,s+6*k,s+6*k,K,cut.INK,a)
if on then
cut.para(x,y,s,s,K,cut.ACC,a)
cut.quad("tick",x+s/2-16*k,y+s/2-16*k,32*k,32*k,cut.INK,a)
else
cut.para(x,y,s,s,K,cut.PAPER,0.85*a)
cut.para(x+4*k,y+4*k,s-8*k,s-8*k,K*(s-8*k)/s,cut.LIT,a)
end
end
function cut.switch(x,y,w,h,on,a,df,cH)
local dg=10*h/40
local eX=0.40*h/40
cut.para(x,y,w,h,dg,on and cut.ACC or cut.LIT,a)
cut.para(x+w+8*h/40,y,w,h,dg,on and cut.LIT or cut.ACC,a)
cut.text_ink(df or"ON",x+w/2,y+h/2,eX,on and cut.HOT_TEXT or cut.PAPER,on and a or 0.5*a)
cut.text_ink(cH or"OFF",x+w*1.5+8*h/40,y+h/2,eX,on and cut.PAPER or cut.HOT_TEXT,
on and 0.5*a or a)
end
function cut.switch_width(w,h)return 2*w+8*h/40 end
function cut.slider(x,y,w,h,n,ej,a,mine)
n=aI(2,n)
local dR=aI(2,floor(w/n*0.14))
local sw=(w-dR*(n-1))/n
local cm=min(8*h/36,sw/3)
local dh=ej*n
for i=0,n-1 do
local sx=x+i*(sw+dR)
local share=ab(dh-i)
if share>=0.999 then
cut.para(sx,y,sw,h,cm,cut.ACC,a)
else
cut.para(sx,y,sw,h,cm,cut.PAPER,0.25*a)
if share>0.001 then cut.para(sx,y,sw,h,cm,cut.ACC,a*share)end
end
end
if mine~=nil then
local fq=x+ab(mine)*w
cut.para(fq-6,y+h+3,12,6,3,cut.HOT,a)
end
end
function cut.swatch(x,y,w,h,c,on,a,bx)
bx=bx or 16*w/72
if on then cut.hl_A(x,y,w,h,bx,a)end
cut.para(x,y,w,h,bx,c,a)
if on and h>=40 then
local tw,th=min(w-8,40*w/72),24*w/72
local eY,ty=x+w/2-tw/2-bx*0.15,y+h-th-8*w/72
cut.rect(eY,ty,tw,th,cut.INK,a)
cut.text_ink("ON",eY+tw/2,ty+th/2,0.3*w/72,cut.ACC,a)
end
end
local function bT(part)
local H=OF.hud
local word=part.word or(part.arrow~=nil and"C")or"Z"
if part.arrow~=nil and part.word==nil then word="STICK"end
if string.find(word,"stick",1,true)~=nil then word="STICK"end
local bz=H~=nil and H.CHIP~=nil and H.CHIP.button or nil
if bz==nil then return cut.MUTE end
return bz[word]or bz.Z or cut.MUTE
end
local bh={up="chev_u",down="chev_d",left="chev_l",right="chev"}
local a4={0,0,0}
local function aH(part,h)
local C=cut.CHIPS
local k=h/C.h
if part.mouse~=nil then return(40+C.skew)*k end
local ww=part.word~=nil and width(string.upper(part.word),C.glyph*k)or 0
local ek=part.arrow~=nil and 20*k or 0
if ww>0 and ek>0 then return aI(40*k,ww+ek+4*k+24*k)+C.skew*k end
if ek>0 then return(40+C.skew)*k end
return aI(40*k,ww+24*k)+C.skew*k
end
local function bi(part,kind,c,x,y,h,a)
local C=cut.CHIPS
local k=h/C.h
local w=aH(part,h)
local bA=C.skew*k
local o=C.outline*k
cut.para(x-o,y-o,w+2*o,h+2*o,bA,cut.INK,a)
cut.para(x,y,w,h,bA,cut.CHIP,a)
local cz=(kind~="pad"and kind~="dpad")or part.mouse~=nil
local dS=C.bar*k
local b5=cut.PAPER
if not cz then
cut.para_slice(x,y,w,h,bA,h-dS,h,c,a)
local cn=C.lift
a4[1],a4[2],a4[3]=c[1]+(255-c[1])*cn,c[2]+(255-c[2])*cn,
c[3]+(255-c[3])*cn
b5=a4
else
cut.para_slice(x,y,w,h,bA,0,2*k,cut.PAPER,0.35*a)
end
local cA=cz and h or h-dS
local cI=y+cA/2
local di=x+w/2+bA*(0.5-cA/2/h)
if part.mouse~=nil then
local mw=32*k
local mx,my=di-mw/2,cI-mw/2
cut.quad("mouse_body",mx,my,mw,mw,cut.MOUSE,a)
local m=part.mouse
if string.find(m,"left",1,true)then cut.quad("mouse_l",mx,my,mw,mw,cut.ACC,a)end
if string.find(m,"right",1,true)then cut.quad("mouse_r",mx,my,mw,mw,cut.ACC,a)end
if string.find(m,"scroll",1,true)or string.find(m,"middle",1,true)then
cut.quad("mouse_w",mx,my,mw,mw,cut.ACC,a)
end
cut.quad("mouse_line",mx,my,mw,mw,cut.PAPER,a)
return w
end
if kind=="dpad"then
local t=floor(9*k+0.5)
local bU=3*t
local x0,y0=floor(di-bU/2+0.5),floor(cI-bU/2+0.5)
local d=part.arrow
local dT=d=="any"and 1 or 0.45
cut.rect(x0+t,y0,t,bU,cut.PAPER,dT*a)
cut.rect(x0,y0+t,bU,t,cut.PAPER,dT*a)
cut.rect(x0+t+2*k,y0+t+2*k,t-4*k,t-4*k,cut.CHIP,a)
if d~="any"then
local fs=(d=="left"and x0)or(d=="right"and x0+2*t)or(x0+t)
local ft=(d=="up"and y0)or(d=="down"and y0+2*t)or(y0+t)
cut.rect(fs,ft,t,t,cut.PAPER,a)
end
return w
end
local word=part.word~=nil and string.upper(part.word)or nil
local bC=part.arrow~=nil and 20*k or 0
if word~=nil and bC>0 then
local el=width(word,C.glyph*k)
local left=di-(el+4*k+bC)/2
cut.text_ink(word,left+el/2,cI,C.glyph*k,b5,a)
cut.quad(bh[part.arrow]or"chev",left+el+4*k,cI-bC/2,bC,bC,b5,a)
elseif bC>0 then
cut.quad(bh[part.arrow]or"chev",di-bC/2,cI-bC/2,bC,bC,b5,a)
elseif word~=nil then
cut.text_ink(word,di-(cut.CHIP_OPTICAL[word]or 0)*C.glyph*k,cI,C.glyph*k,b5,a)
end
return w
end
local b6={mouse=""}
local function aj(kind,cB,entry,eZ,x,y,h,a,co)
local H=OF.hud
if H==nil then return 0 end
local C=cut.CHIPS
local k=h/C.h
local left=x
if kind=="mouse"then
local part=b6
part.mouse=tostring(cB or"")
if co then return bi(part,"key",cut.MUTE,x,y,h,a)end
return aH(part,h)
end
local list,n
if kind=="move"then
list=H.move_parts(entry,eZ)
n=#list
else
list=H.glyph_parts(cB)
n=#list
end
for i=1,n do
local bB=list[i]
local part,a5,c
if kind=="move"then part,a5,c=bB.part,bB.kind,bB.colour
else part,a5,c=bB,kind,bT(bB)end
if a5=="pad"and entry=="DPAD"and part.arrow~=nil and part.word==nil then a5="dpad"end
if i>1 then
local e_=width("+",0.4*k)+8*k
if co then cut.text_ink("+",left+e_/2,y+h/2,0.4*k,cut.ACC,a)end
left=left+e_
end
if co then left=left+bi(part,a5,c,left,y,h,a)
else left=left+aH(part,h)end
if i<n then left=left+C.gap*k end
end
return left-x
end
local function ah(dj,dU,x,y,h,a,eo)
local H=OF.hud
if H==nil or type(H.glyph_words)~="function"then return 0 end
local kind,dI,entry=H.glyph_words(dj,dU)
return aj(kind,dI,entry,dU,x,y,h,a,eo)
end
local ax,ao={},0
local function bD(word)
local cC=ax[word]
if cC==nil then
if ao>=256 then ax,ao={},0 end
cC={pad=word,key=word}
ax[word]=cC
ao=ao+1
end
return cC
end
function cut.keys(key,x,y,h,a,cp)
local cq=OF.panelskin
if cq==nil or type(cq.key_pieces)~="function"then return 0 end
local C=cut.CHIPS
local k=h/C.h
local left=x
local pieces=cq.key_pieces(key)
for i=1,#pieces do
local piece=pieces[i]
if i>1 then left=left+C.gap*k end
if piece.glyph~=nil then
left=left+ah(piece.glyph,piece.set,left,y,h,a,cp)
elseif piece.sep~=nil then
local e0=width(piece.sep,0.4*k)+8*k
if cp then cut.text_ink(piece.sep,left+e0/2,y+h/2,0.4*k,cut.ACC,a)end
left=left+e0
else
left=left+ah(bD(piece.word),"kbm",left,y,h,a,cp)
end
end
return left-x
end
function cut.glyph(dl,dm,x,y,h,a)
local H=OF.hud
if dm==nil and H~=nil and type(H.glyph_set)=="function"then dm=H.glyph_set()end
return ah(dl,dm,x,y,h,a,true)
end
function cut.glyph_width(dn,dp,h)
local H=OF.hud
if dp==nil and H~=nil and type(H.glyph_set)=="function"then dp=H.glyph_set()end
return ah(dn,dp,0,0,h,0,false)
end
function cut.keys_width(key,h)
return cut.keys(key,0,0,h,0,false)
end
function cut.hud_chip(kind,dJ,entry,e1,x,y,size,dK,ep)
local eq,cJ=cut.k,cut.slim
cut.k,cut.slim=1,false
local dq=djui_hud_get_font~=nil and djui_hud_get_font()or nil
local ok,w=pcall(aj,kind,dJ,entry,e1,x,y,size,(dK or 255)/255,ep)
cut.k,cut.slim=eq,cJ
if dq~=nil and djui_hud_set_font~=nil then djui_hud_set_font(dq)end
if not ok then error(w,0)end
return w
end
function cut.keybar(bV,u,dr,fu,a,bd,dy,room)
local top=fu-76*u+(dy or 0)
cut.rect(0,top,dr,76*u,cut.INK,0.97*a)
cut.rect(0,top-6*u,dr,6*u,cut.ACC,a)
local er=top+38*u-2*u
if bV~=nil and#bV>0 then cut.legend(bV,dr/2,er,u,room or(dr-660*u),a)end
if bd~=nil and bd~=""then cut.text_cap_right(bd,dr-64*u,er,0.5*u,cut.ACC,a)end
return top,er
end
local bf,bJ={},{}
local cr,cD,aR,ap={},nil,nil,0
local function aP(key,h)
if cD~=h or aR~=djui_hud_measure_text or ap>=256 then
cr,cD,aR,ap={},h,djui_hud_measure_text,0
end
local w=cr[key]
if w==nil then
w=cut.keys_width(key,h)
cr[key]=w
ap=ap+1
end
return w
end
local aW,R={},0
function cut.legend(ai,fv,es,u,room,a,bK)
local C=cut.CHIPS
local h=C.h*u
local n=#ai
local total=0
local et=OF.util.asks(OF.lang,"t")
for i=1,n do
local word=et and OF.lang.t(ai[i].label)or tostring(ai[i].label)
local label=aW[word]
if label==nil then
if R>=256 then aW,R={},0 end
label=string.upper(word)
aW[word]=label
R=R+1
end
bJ[i]=label
local fw=ai[i].action~=nil and cut.glyph_width(ai[i].action,nil,h)
or aP(tostring(ai[i].key or""),h)
bf[i]=fw+C.toLabel*u+width(label,C.label*u)
end
for i=1,n do total=total+bf[i]+(i>1 and C.between*u or 0)end
while n>1 and total>room do
total=total-bf[n]-C.between*u
n=n-1
end
local x=fv-total/2
for i=1,n do
local dL=bK~=nil and i>bK
local kw
if ai[i].action~=nil then kw=cut.glyph(ai[i].action,nil,x,es-h/2,h,a)
else kw=cut.keys(ai[i].key,x,es-h/2,h,a,true)end
x=x+kw+C.toLabel*u
x=x+cut.text_cap(bJ[i],x,es,C.label*u,cut.PAPER,dL and 0.6*a or a)+C.between*u
end
return n
end
for _,name in ipairs({"headline","brand","legend","keys","glyph","keybar","card","numtag","switch",
"glyph_width","keys_width"})do
local f=cut[name]
if type(f)=="function"then
cut[name]=function(...)return cut.solid(f,...)end
end
end
