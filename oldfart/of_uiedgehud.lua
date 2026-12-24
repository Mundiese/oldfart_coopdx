OF=OF or{}
OF.edgehud=OF.edgehud or{}
local H=OF.edgehud

local floor,min,max,sin,cos,pi,abs=math.floor,math.min,math.max,math.sin,math.cos,math.pi,math.abs

function H.on()
return OF.edge~=nil
end

function H.hidden()
local panel=OF.panel
if panel~=nil and type(panel.is_open)=="function"and panel.is_open()==true then return true end

local cs=OF.charselect
return cs~=nil and type(cs.menu_open)=="function"and cs.menu_open()==true
end

H.TAB_ICON={players="ic_players",travel="ic_travel",race="ic_modes",room="ic_fun",
control="ic_control",me="ic_settings"}

H.PAGE_ICON={travel="ic_travel",gamemodes="ic_modes",powerups="ic_powerups",forge="ic_forge",
costumes="ic_costumes",spray="ic_spray",cheats="ic_cheats",music="ic_music",emotes="ic_emotes",
players="ic_players",control="ic_control",client="ic_settings",room="ic_fun"}
local pageIcon={}
function H.page_icon(page)
if page==nil then return nil end
local hit=pageIcon[page]
if hit~=nil then return hit end
local panel=OF.panel
hit=H.PAGE_ICON[page]
if hit==nil and panel~=nil and type(panel.trail_keys)=="function"then
local keys=panel.trail_keys(page)or{}
for i=#keys,1,-1 do
if H.PAGE_ICON[keys[i]]~=nil then
hit=H.PAGE_ICON[keys[i]]
break
end
end
end
if hit==nil and panel~=nil and type(panel.tab_of)=="function"then hit=H.TAB_ICON[panel.tab_of(page)]end
hit=hit or"ic_settings"
pageIcon[page]=hit
return hit
end

H.last={wheel={n=0},cluster={x=0,y=0,w=0,h=0},toast=0,banner={h=0},
count={n=nil},band={y=0,h=0}}

H.WHEEL={
ry=310,rx=388,push=20,cy=-40,h=44,litH=50,pad=84,strip=0,
disc=34,scale=0.9,litScale=1.0,numScale=0.95,rot={0,0},
hubW=380,hubH=150,hubSkew=22,burst=1600,burstA=0.35,wash=0.30,
kicker=0.8,title=2.0,titleW=340,sub=0.8,subW=350,spoke=4,
open=0.72,

fewAt=4,few=0.72,

dimA=0.62,
}

H.WS={names={},glyphs={},icons={},lit={},dim={},previews={}}

function H.wheel_reset(n)
local WS=H.WS
local keep=n or 0
for i=#WS.names,keep+1,-1 do WS.names[i]=nil end
for i=1,max(keep,16)do
WS.glyphs[i],WS.icons[i],WS.lit[i],WS.dim[i],WS.previews[i]=nil,nil,nil,nil,nil
end
WS.sel,WS.kicker,WS.title,WS.sub,WS.cx,WS.cy=nil,nil,nil,nil,nil,nil
WS.fade,WS.open,WS.wash,WS.numbers,WS.n=1,1,true,true,n or 0
WS.hubW,WS.ringX,WS.ringY=nil,nil,nil
return WS
end

local function wheel_tag(C,u,W,i,x,y,word,glyph,icon,lit,dim,numbers,preview,under)
local on=lit>0.5
local sc=(on and W.litScale or W.scale)*u
local w=C.rwidth(word,sc)+W.pad*u
local h=(on and W.litH or W.h)*u
local left,top=x-w/2,y-h/2
local a=dim and W.dimA or 1
local sk=12*u
if on then C.litframe(left,top,w,h,sk,1)
else C.para(left,top,w,h,sk,C.INK,0.92*(dim and 0.8 or 1))end
local cw,ch=34*u,30*u
local cx0,cy0=left+14*u,y-ch/2
C.para(cx0,cy0,cw,ch,7*u,on and C.INK or C.TRACK,a)
if preview~=nil then
local ps=26*u
preview(C,cx0+(cw-ps)/2,y-ps/2,ps,a)
elseif icon~=nil then
C.quad(icon,cx0+(cw-22*u)/2,y-11*u,22*u,22*u,C.ACC,a)
elseif glyph~=nil and glyph~=""then
C.rtext_ink(glyph,cx0+cw/2,y,0.9*u,C.ACC,a,true)
end
C.rtext(word,left+60*u,y,sc,on and C.ACC or C.PAPER,a)

if numbers then
local s=H.num(i)
local nw=C.rwidth(s,W.numScale*u)+10*u
local ny=under and(top+h-4*u)or(top-18*u)
C.para(left+w-nw-2*u,ny,nw,22*u,4*u,C.INK,0.9*a)
C.rtext_right(s,left+w-7*u,ny+11*u,W.numScale*u,C.ACC,a)
end
return left,top,w,h
end

function H.frame()
if get_global_timer==nil then return 0 end
return get_global_timer()or 0
end

local nums={}
function H.num(i)
local s=nums[i]
if s==nil then
s=tostring(i)
nums[i]=s
end
return s
end

H.HUB_MARGIN=26
local hubLines={}
H.lastHub={subL=0,subR=0,cardL=0,cardR=0,lines=0}
function H.hub_lines(C,u,W,cx,cy,hw,hh,kicker,title,sub)
local sk=W.hubSkew*u
local top=cy-hh/2
local function mid(y)return cx+sk*(0.5-(y-top)/hh)end
local room=hw-sk-2*H.HUB_MARGIN*u
if kicker~=nil and kicker~=""then
C.rtext_mid(kicker,mid(cy-46*u),cy-46*u,W.kicker*u,C.ACC,1)
end
if title~=nil and title~=""then
local ts=W.title*u
local tw=C.rwidth(title,ts)
if tw>room then ts=ts*room/tw end
C.rtext_mid(title,mid(cy-4*u),cy-4*u,ts,C.PAPER,1,true)
end
if sub==nil or sub==""then return end
local ss=W.sub*u
local n=1
hubLines[1]=sub
for i=2,#hubLines do hubLines[i]=nil end
if C.rwidth(sub,ss)>room then
n=C.wrap(sub,ss,room,hubLines,2,FONT_SPECIAL)
if n<1 then n,hubLines[1]=1,sub end
end
local lineH=24*u
local y0=cy+44*u-(n-1)*lineH/2
local L=H.lastHub
L.lines,L.subL,L.subR=n,1e9,-1e9
for i=1,n do
local s,y=hubLines[i],y0+(i-1)*lineH
local sc=ss
local w=C.rwidth(s,sc)
if w>room then sc=sc*room/w end
local x=mid(y)
w=C.rtext_mid(s,x,y,sc,C.PAPER,0.85)
L.subL,L.subR=math.min(L.subL,x-w/2),math.max(L.subR,x+w/2)
local t=y-top
L.cardL,L.cardR=cx-hw/2+sk*(1-t/hh),cx+hw/2-sk*t/hh
end
end

function H.wheel(WS)
local C=OF.edge
WS=WS or H.WS
local u,sw,sh=C.unit()
local W=H.WHEEL
local n=max(1,WS.n or#WS.names)
local ringK=n<=W.fewAt and W.few or 1
local RX,RY=W.rx*(WS.ringX or 1),W.ry*(WS.ringY or 1)
local cx=WS.cx or sw/2
local cy=WS.cy or(sh/2+W.cy*u)
local fade=C.clamp01(WS.fade or 1)
local open=C.out_cubic(WS.open==nil and 1 or WS.open)
local reach=W.open+(1-W.open)*open
C.begin(fade,u)
if WS.wash~=false then C.rect(0,0,sw,sh,C.INK,W.wash)end

local B=W.burst*u
C.quad("burst",cx-B/2,cy-B/2,B,B,C.INK,W.burstA)

local sel=WS.sel
if sel~=nil and sel>=1 and sel<=n then
local ang=(sel-1)*2*pi/n
local r=(RY*ringK+W.push)*u*reach
local sx,sy=cx+sin(ang)*r*RX/RY,cy-cos(ang)*r
local len=math.sqrt((sx-cx)^2+(sy-cy)^2)

local deg=math.deg(math.atan(sy-cy,sx-cx))
C.rotate(-deg,cx,cy)
C.rect(cx,cy-W.spoke*u/2,len,W.spoke*u,C.ACC,1)
C.unrotate()
end

local hw,hh=(WS.hubW or W.hubW)*u,W.hubH*u
C.para(cx-hw/2,cy-hh/2,hw,hh,W.hubSkew*u,C.INK,0.96)
C.para_slice(cx-hw/2,cy-hh/2,hw,hh,W.hubSkew*u,hh-6*u,hh,C.ACC,1)

local names,glyphs,icons,lits,dims=WS.names,WS.glyphs,WS.icons,WS.lit,WS.dim
local previews=WS.previews or{}
for i=1,n do
local lit=C.clamp01(lits[i]or 0)
local ang=(i-1)*2*pi/n
local r=(RY*ringK+W.push*lit)*u*reach
local x,y=cx+sin(ang)*r*RX/RY,cy-cos(ang)*r
wheel_tag(C,u,W,i,x,y,names[i]or"",glyphs[i],icons[i],lit,dims[i]==true,WS.numbers~=false,
previews[i],y<cy-1)
end
local kicker,title,sub=WS.kicker,WS.title,WS.sub
if WS.hubW~=nil then
H.hub_lines(C,u,W,cx,cy,hw,hh,kicker,title,sub)
kicker,title,sub=nil,nil,nil
end
if kicker~=nil and kicker~=""then
C.rtext_mid(kicker,cx,cy-46*u,W.kicker*u,C.ACC,1)
end
if title~=nil and title~=""then
local ts=min(W.title*u,W.titleW*u/max(1,C.rwidth(title,1)))
C.rtext_mid(title,cx,cy-4*u,ts,C.PAPER,1,true)
end
if sub~=nil and sub~=""then
local ss=min(W.sub*u,W.subW*u/max(1,C.rwidth(sub,1)))
C.rtext_mid(sub,cx,cy+44*u,ss,C.PAPER,0.85)
end
C.finish()
local lw=H.last.wheel
lw.n,lw.sel,lw.cx,lw.cy,lw.u,lw.at,lw.ringK=n,sel,cx,cy,u,H.frame(),ringK
return true
end

H.TOAST_KIND={
good=OF.edge.GOOD,info=OF.edge.PAPER,warn=OF.edge.ACC,bad=OF.edge.HOT,
star=OF.edge.ACC,crit=OF.edge.RED,quiet=OF.edge.MUTE,rank=OF.edge.ACC,
}
H.TOAST_TEX={good="tick",rank="chev_u"}
H.TOAST_ICON={good="+",info="i",warn="!",bad="x",star="*",crit="!!",quiet="-",rank="^"}

H.TOAST={h=44,skew=12,shadow=6,disc=28,text=0.8,padL=58,padR=28,gap=8,
most=640,line=28}

local toastLines={}

function H.toast_size(words,u)
local C=OF.edge
local T=H.TOAST
local one=C.rwidth(words,T.text*u)
if one<=T.most*u then return one+(T.padL+T.padR)*u,T.h*u,nil end
local n=C.wrap(words,T.text*u,T.most*u,toastLines,2,FONT_SPECIAL)
if n<=1 then return one+(T.padL+T.padR)*u,T.h*u,nil end
local widest=0
for i=1,n do widest=max(widest,C.rwidth(toastLines[i],T.text*u))end
return widest+(T.padL+T.padR)*u,(T.h+T.line)*u,toastLines
end

local runColour={0,0,0}
function H.toast(words,kind,mid,top,a,left,runs)
local C=OF.edge
local T=H.TOAST
local u=C.unit()
local w,h,lines=H.toast_size(words,u)
local x=floor(mid-w/2+0.5)
local col=H.TOAST_KIND[kind]or H.TOAST_KIND.info
C.begin(a,u)
C.para(x+T.shadow*u,top+T.shadow*u,w,h,T.skew*u,col,0.85)
C.para(x,top,w,h,T.skew*u,C.INK,0.96)
local d=T.disc*u
local dx,dy=x+18*u,top+(h-d)/2

local disc=C.chip_fill(col)
local sign=C.luminance(disc[1],disc[2],disc[3])>=C.LIGHT_FILL and C.INK or C.PAPER
C.para(dx,dy,d,d,6*u,disc,1)

local pic=H.TOAST_TEX[kind]
if pic~=nil and C.tex(pic)~=nil then
C.quad(pic,dx+d*0.15,dy+d*0.15,d*0.7,d*0.7,sign,1)
else
C.rtext_ink(H.TOAST_ICON[kind]or"i",dx+d/2,dy+d/2,0.8*u,sign,1,true)
end

local tx=x+T.padL*u
if lines~=nil then
local first=top+(T.h/2-T.line/2)*u
for i=1,#lines do
C.rtext(lines[i],tx,first+(i-1)*T.line*u+T.line/2*u,T.text*u,C.PAPER,1)
end
elseif type(runs)=="table"and#runs>1 then
for i=1,#runs do
local run=runs[i]
local piece=OF.util.plain(run.text or"")
local c=C.PAPER
if not(run.r==220 and run.g==220 and run.b==220)then
runColour[1],runColour[2],runColour[3]=run.r or 255,run.g or 255,run.b or 255
c=runColour
end
tx=tx+C.rtext(piece,tx,top+h/2,T.text*u,c,1)
end
else
C.rtext(words,tx,top+h/2,T.text*u,C.PAPER,1)
end

if left~=nil and left>0 then
C.para_slice(x,top,w*min(1,left),h,T.skew*u,h-3*u,h,col,0.7)
end
C.finish()
H.last.toast=(H.last.toast or 0)+1
return x,top,w+T.shadow*u,h+T.shadow*u
end

H.BANNER={h=64,rule=4,red=OF.edge.ALARM,disc=40,text=0.32,line=26}
local bannerLines={}
function H.hook_banner(head,said)
local C=OF.edge
local B=H.BANNER
local u,sw=C.unit()
local room=sw-112*u
C.begin(1,u)
local sc=B.text*u

local n=C.wrap(said,sc,room,bannerLines,2)
local lh=B.line*u
local h=B.h*u+max(0,n-1)*lh
C.rect(0,0,sw,h,B.red,1)
C.rect(0,h,sw,B.rule*u,C.INK,1)
local d=B.disc*u
C.quad("disc",24*u,(h-d)/2,d,d,C.PAPER,1)
C.text_ink("!",24*u+d/2,h/2,0.5*u,B.red,1)
local first=h/2-n*lh/2
C.text_cap(C.fit(head,sc,room),80*u,first,sc,C.PAPER,1)
for i=1,n do
C.text_cap(bannerLines[i],80*u,first+i*lh,sc,C.PAPER,0.85)
end
C.finish()
local lb=H.last.banner
lb.h,lb.head,lb.said,lb.lines,lb.at=h+B.rule*u,head,bannerLines[1],n,H.frame()
return true
end

H.CLUSTER={chipW=0,chipPad=36,h=38,foot=4,sideW=230,skew=12,under=14,inset=26,
label=0.8,score=1.0,clock=1.0,word=0.8,scoreGap=16,pip=8,pipW=10,pipStep=14,
pipGap=6,room=24,ffaW=200}

local tone1,tone2,tone3={0,0,0},{0,0,0},{0,0,0}

local function rgb(into,c)
local hud=OF.hud
into[1],into[2],into[3]=hud.colour(c)
return into
end

function H.chip_h(u)
return floor(H.CLUSTER.h*(u or OF.edge.unit())+0.5)
end

H.ROW_TYPE={display=2.4,title=1.4,heading=0.8,body=0.75,caption=0.6}
function H.applied()
local hud=OF.hud
if hud==nil or OF.edge==nil then return end
hud.CHIP_H=H.chip_h()
if type(hud.TYPE)~="table"then return end
for name,scale in pairs(H.ROW_TYPE)do
local t=hud.TYPE[name]
if t~=nil then t.face,t.scale="board",scale end
end
end

local function cluster_pips(C,u,mid,y,score,target,col,mirrored,key)
local K=H.CLUSTER
if target==nil or target<=0 then return end
local hud=OF.hud
local s=K.pip*u
if target>12 then
local w=(K.sideW-2*K.inset)*u
local left=mid-w/2
C.para(left,y,w,s*0.6,3*u,C.TRACK,1)
local fw=w*hud.bar_share(key,(score or 0)/target)
if fw>0 then C.para(mirrored and(left+w-fw)or left,y,fw,s*0.6,3*u,col,1)end
return
end
local step=K.pipStep*u
local left=mid-(target-1)*step/2-s/2
for i=1,target do
local on=i<=(score or 0)
C.para(left+(i-1)*step,y,K.pipW*u,s,3*u,on and col or C.TRACK,1)
end
end

H.lastMatchFrame={}
local function cluster_side(C,u,x,y,w,h,side,flashAge,mirrored,match,now)
local K=H.CLUSTER
local hud=OF.hud
local col=rgb(mirrored and tone2 or tone1,side.colour or hud.C.ink)

col=C.chip_fill(col)
local skew=K.skew*u

if side.match or match then
local breath=0.5+0.5*sin((now or 0)*2*pi/60)
local t,gap=3*u,4*u
local fx,fw
if mirrored then
fx=x+K.under*u+gap
fw=x+w+t-fx
else
fx=x-t
fw=(x+w-K.under*u-gap)-fx
end
local mf=H.lastMatchFrame
mf.x,mf.y,mf.w,mf.h,mf.mirrored=fx,y-t,fw,h+2*t,mirrored
C.para(fx,y-t,fw,h+2*t,skew,C.PAPER,0.35+0.5*breath)
end
C.para(x,y,w,h,skew,col,1)

if flashAge~=nil and flashAge>=0 and flashAge<hud.MOTION.slow then
C.para(x,y,w,h,skew,C.PAPER,0.45*(1-flashAge/hud.MOTION.slow))
end
local pop=1
if flashAge~=nil and flashAge>=0 and flashAge<hud.MOTION.base then
pop=1.35-0.35*hud.ease.out_back(flashAge/hud.MOTION.base)
end
local mid=y+h/2
local score=H.num_text(side.score or 0)
local ss=K.score*u*pop
local outer=mirrored and(x+w-K.inset*u)or(x+K.inset*u)
local innerEdge=mirrored and(x+K.under*u+K.scoreGap*u)or(x+w-K.under*u-K.scoreGap*u)
local sw_=C.rwidth(score,ss)
local sx=mirrored and innerEdge or(innerEdge-sw_)

local ink=C.ink_on(col)
C.rtext(score,sx,mid,ss,ink,1)
local label=side.label~=nil and string.upper(OF.util.plain(side.label))or nil
if label~=nil then
local room=abs(innerEdge-outer)-sw_-24*u

if mirrored then C.rtext_right(label,outer,mid,K.label*u,ink,1,room,"side:right")
else C.rtext(label,outer,mid,K.label*u,ink,1,room,"side:left")end
end

if type(side.icon)=="table"and type(hud.icon)=="function"then
local ic=side.icon
local lw=label~=nil and C.rwidth(label,K.label*u)or 0
local wordEdge=mirrored and(outer-lw)or(outer+lw)
local scoreEdge=mirrored and(sx+sw_)or sx
local size=OF.util.clamp(abs(scoreEdge-wordEdge)-12*u,12*u,32*u)
local cx=(wordEdge+scoreEdge)/2
hud.icon(ic.icon or ic.name or"flag",cx,mid,size,ic.tone or side.colour,
ic.dim and 120 or 255,ic)

local kept=hud.state.sideIcons or{}
hud.state.sideIcons=kept
local slot=mirrored and 2 or 1
local rec=kept[slot]or{}
kept[slot]=rec
rec.cx,rec.size,rec.word,rec.score=cx,size,wordEdge,scoreEdge
end

local pipMid=mirrored and(x+K.under*u+(w-K.under*u)/2)or(x+(w-K.under*u)/2)
local py=y+h+K.pipGap*u
if side.pips~=nil then
local p=side.pips
cluster_pips(C,u,pipMid,py,p.alive or p[1]or 0,p.total or p[2]or 0,col,mirrored,nil)
else
cluster_pips(C,u,pipMid,py,side.score or 0,side.target,col,mirrored,
"side:"..tostring(side.key or(mirrored and"right"or"left")))
end
end

local clockKept,clockCount={},0
function H.clock_text(secs)
local s=clockKept[secs]
if s==nil then
if clockCount>=600 then clockKept,clockCount={},0 end
s=OF.hud.clock(secs)
clockKept[secs]=s
clockCount=clockCount+1
end
return s
end

local numText={}
function H.num_text(n)
local s=numText[n]
if s==nil then
s=tostring(n)
if math.type(n)=="integer"or(n==floor(n)and abs(n)<1000)then numText[n]=s end
end
return s
end

local function side_need(C,u,side)
local K=H.CLUSTER
local lw=side.label~=nil and C.rwidth(string.upper(OF.util.plain(side.label)),K.label*u)or 0
local dw=C.rwidth(H.num_text(side.score or 0),K.score*u)
local iw=type(side.icon)=="table"and 40*u or 0
return lw+dw+iw+(K.inset+K.under+K.scoreGap+K.room)*u
end

function H.cluster(st,now)
if H.hidden()then return(st.top or OF.hud.MARGIN)+H.CLUSTER.h*OF.edge.unit()end
local C=OF.edge
local hud=OF.hud
local K=H.CLUSTER
local u,sw=C.unit()
hud.CHIP_H=H.chip_h(u)
local cx=sw/2
local h=K.h*u
local clockText=st.clockText
local shown=clockText
if shown==nil and st.timer~=nil then shown=H.clock_text(math.ceil(max(0,st.timer)))end

local chipW=shown~=nil and(C.rwidth(shown,K.clock*u)+K.chipPad*u)or 20*u
if st.overtime then chipW=max(chipW,C.rwidth("OVERTIME",K.word*u)+K.chipPad*u)end
local chipX=cx-chipW/2
local settledY=st.top or hud.MARGIN
local dropSide=hud.cluster_drop(st.enterAge,1,settledY)
local y=settledY-hud.cluster_drop(st.enterAge,0,settledY)
local mid=y+h/2
local bottom=settledY+h
C.begin(1,u)

local left,right=chipX,chipX+chipW
if st.left~=nil and st.right~=nil then
local w=max(K.sideW*u,side_need(C,u,st.left),side_need(C,u,st.right))
local sy=settledY-dropSide
local m=st.match
local lx,rx=chipX-w+K.under*u,chipX+chipW-K.under*u
cluster_side(C,u,lx,sy,w,h,st.left,st.leftFlash,false,
m~=nil and(m=="left"or m==st.left.key),now)
cluster_side(C,u,rx,sy,w,h,st.right,st.rightFlash,true,
m~=nil and(m=="right"or m==st.right.key),now)
left,right=lx,rx+w
if(st.left.target or 0)>0 or(st.right.target or 0)>0 or st.left.pips~=nil then
bottom=bottom+K.pipGap*u+K.pip*u
end

if type(st.all)=="table"and#st.all>2 then
local got=hud.side_strip(st.all,cx,bottom+4*u,now)
if got~=nil then bottom=got end
end
elseif st.you~=nil then
local w=K.ffaW*u
local sy=settledY-dropSide
local d=0
if st.leadSwap~=nil and st.leadSwap>=0 and st.leadSwap<hud.MOTION.swap and st.leader~=nil then
d=(w+chipW-2*K.under*u)*(1-hud.ease.in_out_sine(st.leadSwap/hud.MOTION.swap))
end
hud.state.leadSwapShift=d
local lx,rx=chipX-w+K.under*u,chipX+chipW-K.under*u
H.ffa_slab(C,u,lx+d,sy,w,h,st.you,rgb(tone1,C.INK),false)
if st.leader~=nil then H.ffa_slab(C,u,rx-d,sy,w,h,st.leader,rgb(tone2,C.HOT),true)end

left,right=lx,st.leader~=nil and(rx+w)or(lx+w)
if(st.target or 0)>0 then
local barW=right-left-2*K.skew*u
local bx,by=left+K.skew*u,sy+h+K.pipGap*u
C.rect(bx,by,barW,4*u,C.INK,0.6)
local lead=st.leader~=nil and st.leader.score or 0
C.rect(bx,by,barW*C.clamp01(lead/st.target),4*u,C.MUTE,1)
C.rect(bx,by,barW*C.clamp01((st.you.score or 0)/st.target),4*u,C.ACC,1)
bottom=bottom+K.pipGap*u+4*u
end
end

H.cluster_chip(C,u,st,now,chipX,y,chipW,h,mid,cx)
C.finish()
local drawn=hud.state.clusterDrawn or{}
hud.state.clusterDrawn=drawn
drawn.x,drawn.y,drawn.w,drawn.h,drawn.at=left,settledY,right-left,bottom-settledY,now
drawn.entering=hud.cluster_entering(st.enterAge)
local lc=H.last.cluster
lc.x,lc.y,lc.w,lc.h,lc.chipX,lc.chipW,lc.at=left,settledY,right-left,h,chipX,chipW,now
return bottom
end

function H.ffa_slab(C,u,x,y,w,h,entry,col,mirrored)
local K=H.CLUSTER
local skew=K.skew*u
C.para(x,y,w,h,skew,col,1)
local ink=C.readable(mirrored and C.PAPER or C.ACC,col)
local mid=y+h/2
local score=H.num_text(entry.score or 0)
local ss=K.score*u
local sw_=C.rwidth(score,ss)
local inner=mirrored and(x+(K.under+K.scoreGap)*u)or(x+w-(K.under+K.scoreGap)*u)
local sx=mirrored and inner or(inner-sw_)
C.rtext(score,sx,mid,ss,C.readable(C.PAPER,col),1)
local outer=mirrored and(x+w-K.inset*u)or(x+K.inset*u)
local room=abs(inner-outer)-sw_-16*u

local name=OF.util.plain(OF.util.name_safe(entry.label or""))
ink=C.readable(C.PAPER,col)
local most=entry.livesMax or 0
if mirrored then
local nw=C.rwidth(name,K.label*u)
if nw<=room+0.5 then C.rtext(name,outer-nw,mid,K.label*u,ink,1)
else C.rtext(name,outer-room,mid,K.label*u,ink,1,room,"ffa:lead")end
else C.rtext(name,outer,mid,K.label*u,ink,1,room,"ffa:you")end
if most>0 then
local s=6*u
for i=1,most do
local px=mirrored and(outer-i*(s+4*u))or(outer+(i-1)*(s+4*u))
C.para(px,y+h+3*u,s+2*u,s,2*u,ink,i<=(entry.lives or 0)and 1 or 0.3)
end
end
end

function H.cluster_chip(C,u,st,now,x,y,w,h,mid,cx)
local K=H.CLUSTER
local hud=OF.hud
local foot=K.foot*u
local sk=K.skew*u

local px,pw=x-4*u,w+8*u
local function seam(fill,fillA,footCol)
C.para(px,y,pw,h,sk,fill,fillA)
C.para_slice(px,y,pw,h,sk,h-foot,h,footCol,1)
end
if st.clockText~=nil then
seam(C.INK,1,st.clockTint~=nil and rgb(tone3,st.clockTint)or C.ACC)
local col=st.clockTone~=nil and rgb(tone3,st.clockTone)or C.ACC
C.rtext_ink(st.clockText,cx,mid-1*u,(string.find(st.clockText,"%a")and K.word or K.clock)*u,col,1)
return
end
if st.overtime then
local breath=hud.pulse(now,30)
C.para(px,y,pw,h,sk,C.ACC,1)
C.para_slice(px,y,pw,h,sk,h-foot,h,C.HOT,0.6+0.4*breath)
C.rtext_ink("OVERTIME",cx,mid-1*u,K.word*u,C.INK,1)
return
end
if st.timer==nil then
if st.left~=nil and st.right~=nil then seam(C.INK,1,C.ACC)end
return
end
local secs=max(0,st.timer)
local rung=hud.clock_state(secs,st.countUp)
local late=rung~=nil and rung.tint~=nil
hud.state.clockRung=rung~=nil and rung.name or nil
seam(C.INK,1,(rung~=nil)and C.HOT or C.ACC)
local into=1-(secs-floor(secs))
if rung~=nil and rung.frame and secs>0 then
local a=0.9*(1-hud.ease.out_cubic(into))
C.para_frame(px,y,pw,h,sk,3*u,C.HOT,a)
C.para(px,y,pw,h,sk,C.INK,1)
C.para_slice(px,y,pw,h,sk,h-foot,h,C.HOT,1)
end
if not st.countUp then
local mark=hud.clock_mark_crossed(secs,now)
if mark~=nil and st.clockCalls and hud.CLOCK_CALL[mark]~=nil then
local word=hud.CLOCK_CALL[mark]
if OF.lang~=nil and type(OF.lang.t)=="function"then word=OF.lang.t(word)end
hud.banner("timecall",word,nil,{now=now})
end
end
local Cs=hud.state.clockSeen
if Cs~=nil and Cs.sweepAt~=nil then
local age=now-Cs.sweepAt
if age>=0 and age<hud.CLOCK_SWEEP.frames then
C.para(px,y,pw,h-foot,sk,C.PAPER,0.25*(1-age/hud.CLOCK_SWEEP.frames))
else
Cs.sweepAt=nil
end
end
local mult=1
if late and secs>0 then
local peak=rung.pop or 1.18
mult=peak-(peak-1)*hud.ease.out_cubic(into/0.25)
end
C.rtext_ink(H.clock_text(math.ceil(secs)),cx,mid-1*u,K.clock*u*mult,late and C.HOT or C.ACC,1)
if late and secs>0 and secs<=5 and not st.noBigCount then
hud.big_count(math.ceil(secs),1-(secs-floor(secs)))
end
end

function H.countdown(n,frac)
local hud=OF.hud
local cx,cy=hud.countdown_centre()
OF.edgeend.count_ring(cx,cy,n,frac,hud.COUNT_RING,1)
local lc=H.last.count
lc.n,lc.at,lc.word=n,H.frame(),H.num_text(n)
return true
end

H.GO={y=0.30,size=3.0,from=2.6,inF=5,holdTo=16,outF=8,echo=0.75,plateA=0.92}
function H.go_centre()
local _,sw,sh=OF.edge.unit()
return sw/2,sh*H.GO.y
end
function H.go(age)
local C=OF.edge
local G=H.GO
local cx,cy=H.go_centre()
local mult,alpha,shut=1,1,0
if age<G.inF then
local t=age/G.inF
mult=G.from-(G.from-1)*C.out_back(t)
alpha=C.clamp01(0.4+t*2)
elseif age<G.holdTo then
mult=1+0.04*(age-G.inF)/(G.holdTo-G.inF)
else
local e=C.clamp01((age-G.holdTo)/G.outF)^3
mult,alpha,shut=1.04+0.30*e,1-e,e
end
local lc=H.last.count
lc.n,lc.at,lc.word="GO!",H.frame(),"GO!"
if alpha<=0 then return true end
local u=C.unit()
C.begin(1,u)
local cap=OF.edgeend.TITLE_CAP
local sc=G.size*u*mult

local rest=G.size*u*min(mult,1.04)
local pw=(C.solid(C.width,"GO!",rest)+130*u)*(1-shut)
local ph=(cap.base-cap.top)*rest+64*u
H.goPlate=H.goPlate or{}
local gp=H.goPlate
gp.x,gp.y,gp.w,gp.h=cx-pw/2,cy-ph/2,pw,ph
C.rotate(C.SLANT,cx,cy)
if pw>2 then
C.rect(gp.x,gp.y,pw,ph,C.INK,G.plateA*min(1,alpha*1.4))
C.rect(gp.x,gp.y-6*u,pw,6*u,C.HOT,alpha)
C.rect(gp.x,gp.y+ph,pw,9*u,C.ACC,alpha)
end
C.solid(OF.edgeend.title_word,"GO!",cx,cy,sc,C.ACC,alpha,C.HOT,G.echo,16*u*mult)
C.unrotate()
C.finish()
return true
end

H.BAND={slant=4,word=1.4,sub=0.62,rule=10,shadow=8,pad=96}
function H.band(word,sub,tone,age,close,opts)
if H.hidden()then return false end
local C=OF.edge
local hud=OF.hud
local B=H.BAND
local u,sw,sh=C.unit()
local top,bandH=hud.result_band(sub)
if opts.y~=nil then top=sh*opts.y-bandH/2 end
local enter=opts.enter or hud.MOTION.slow
local open=hud.ease.out_cubic(age/max(1,enter))*(1-(close or 0))
local openH=bandH*open
if openH<=0 then return false end
local mid=top+bandH/2
local drawTop=mid-openH/2
local body=rgb(tone3,tone)
C.begin(1,u)
C.rotate(B.slant,sw/2,mid)

local light=body[1]*0.3+body[2]*0.59+body[3]*0.11>170
C.rect(-200*u,drawTop,sw+400*u,openH,light and C.INK or body,light and 0.92 or 1)
if light then C.rect(-200*u,drawTop,sw+400*u,B.rule*u,body,1)
else C.rect(-200*u,drawTop,sw+400*u,openH,C.INK,0.35)end
C.rect(-200*u,drawTop+openH,sw+400*u,B.rule*u,C.ACC,1)
C.unrotate()
local fade=1-(close or 0)
local hasSub=sub~=nil and sub~=""
local rise=opts.instant and 1 or hud.ease.out_cubic(hud.progress(opts.wordAge or age,2,hud.MOTION.base))
local a=rise*fade
local text=OF.util.plain(tostring(word or""))
local room=sw-2*B.pad*u

local want=B.word*2*u*(opts.mult or 1)
local ws=min(want,max(1.0*u,room/max(1,C.rwidth(text,1))))
local wy=hasSub and(mid-14*u)or mid
if a>0 and text~=""then
local shd=B.shadow*u*0.5
C.rotate(B.slant,sw/2,mid)
C.flat=true
C.rtext_mid(text,sw/2+shd,wy+shd,ws,C.INK,a,true)
C.flat=false
C.rtext_mid(text,sw/2,wy,ws,C.PAPER,a,true)
if hasSub then
local sk=hud.ease.out_cubic(hud.progress(opts.wordAge or age,hud.MOTION.base,hud.MOTION.base))*fade
local line=OF.util.plain(sub)
local ss=min(B.sub*2*u,room/max(1,C.rwidth(line,1)))
C.rtext_mid(line,sw/2,wy+10*ws+30*u,ss,C.ACC,sk)
end
C.unrotate()
end
C.finish()

hud.state.bandDrawn={x=0,y=drawTop,w=sw,h=openH,top=top,bandH=bandH,
capTop=wy-10*ws,base=wy+10*ws,last=top+bandH}
local lb=H.last.band
lb.y,lb.h,lb.word,lb.at=drawTop,openH,text,H.frame()
return true
end

function H.tag(x,y,w,h,tone,a)
if H.hidden()then return false end
local C=OF.edge
local u=C.unit()
local skew=8*u
C.begin(a,u)
C.para(x-skew/2,y,w+skew,h,skew,C.INK,0.88)
local foot=tone~=nil and tone~="gold"and tone~="accent"and rgb(tone3,tone)or C.HOT
C.para_slice(x-skew/2,y,w+skew,h,skew,h-3*u,h,foot,1)
C.finish()
end

H.CALL={word=1.7,most=640,pad=96,h=76,frame=8,frameY=6,foot=8,turn=4,skew=14,
subScale=0.9,subH=32,subGap=14}
H.lastCall={x=0,y=0,w=0,h=0,word=nil,seam=nil}
local function is_yellow(c)
local A=OF.edge.ACC
return c[1]==A[1]and c[2]==A[2]and c[3]==A[3]
end
function H.callout(word,col,cx,cy,k,age,sub)
local C=OF.edge
local K=H.CALL
local u=C.unit()
C.begin(k,u)
local t=C.out_back((age or 6)/6)
local sc=min(K.word*u,max(0.6*u,K.most*u/max(1,C.rwidth(word,1))))*(1.6-0.6*t)
local ww=C.rwidth(word,sc)
local w,h=ww+K.pad*u,K.h*u*min(1,sc/(K.word*u))
local x,y=cx-w/2,cy-h/2
local fx,fy,fw,fh=x-K.frame*u,y-K.frameY*u,w+2*K.frame*u,h+2*K.frameY*u
local fsk,sk=(K.skew+4)*u,K.skew*u
C.rotate(K.turn,cx,cy)
C.para(fx,fy,fw,fh,fsk,C.ACC,1)
C.para(x,y,w,h,sk,C.INK,0.96)
local yellow=is_yellow(col)
local seam
if yellow then

C.para_slice(fx,fy,fw,fh,fsk,fh-K.frameY*u-K.foot*u,fh,C.ACC,1)
seam="frame"
else
C.para_slice(x,y,w,h,sk,h-K.foot*u,h+1*u,col,1)
seam="inner"
end
C.rtext_mid(word,cx,cy-4*u,sc,C.PAPER,1,true)
C.unrotate()
local lc=H.lastCall
lc.x,lc.y,lc.w,lc.h,lc.word,lc.seam=x,y,w,h,word,seam
lc.fx,lc.fy,lc.fw,lc.fh=fx,fy,fw,fh
if sub~=nil and sub~=""then
local ss=K.subScale*u
local sw=C.rwidth(sub,ss)+36*u
local sy=cy+h/2+K.subGap*u
local shh=K.subH*u
C.para(cx-sw/2,sy,sw,shh,8*u,C.INK,0.94)
C.para_slice(cx-sw/2,sy,sw,shh,8*u,shh-4*u,shh,col,1)
C.rtext_mid(sub,cx,sy+shh/2-1*u,ss,yellow and C.ACC or C.PAPER,1)
end
C.finish()
return x,y,w,h
end

local function C_ACC()return OF.edge.ACC end
function H.stamp(text,tone,cx,cy,k,age)
if H.hidden()then return false end
local word=OF.util.plain(tostring(text or""))
if word==""or k<=0 then return false end

local col=(tone==nil or tone=="gold"or tone=="accent")and C_ACC()or rgb(tone3,tone)
H.callout(word,col,cx,cy,k,age)
return true
end

function H.panel(x,y,w,h)
local C=OF.edge
local u=C.unit()
C.begin(1,u)
C.rect(x,y,w,h,C.INK,0.9)
C.rect(x,y,w,5*u,C.ACC,1)
C.finish()
end

function H.place_frame(right,mid,w,h)
local C=OF.edge
local u=C.unit()
C.begin(1,u)
local ring=3*u
local sk=6*u
local x,y=right-w,mid-h/2
C.para(x-ring,y-ring,w+2*ring,h+2*ring,sk*(h+2*ring)/h,C.ACC,1)
C.para(x,y,w,h,sk,C.INK,1)
C.finish()
end

function H.row(x,y,w,h,mine,tone)
local C=OF.edge
local u=C.unit()
C.begin(1,u)
if mine then

C.litframe(x+6*u,y+4*u,w-12*u,h-8*u,0,1)
else
C.rect(x,y,w,h,C.LIT,0.9)
C.rect(x,y,4*u,h,rgb(tone3,tone or"info"),1)
end
C.finish()
end
