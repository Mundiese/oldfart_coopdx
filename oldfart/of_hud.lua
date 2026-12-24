OF=OF or{}
OF.hud=OF.hud or{}

local hud=OF.hud

hud.C={
ink={255,255,255},
ink2={214,218,230},
mute={150,156,172},
plate={16,18,28},

edgeInk={13,11,18},
edgePaper={244,241,234},
plateHi={40,46,64},
shade={6,7,12},
edge={255,255,255},

accent={255,204,64},
gold={255,204,64},

red={255,75,62},
blue={60,120,255},

green={70,215,95},
yellow={255,215,50},
hunter={255,75,62},
runner={79,200,255},
target={255,210,60},
neutral={240,240,240},
out={140,140,140},
outline={20,20,20},
good={110,236,140},
bad={255,92,92},
warn={255,178,56},
info={140,210,255},
best={255,215,64},

cold={160,210,255},

silver={200,204,214},
bronze={214,146,96},

key={232,234,242},
keyInk={30,32,44},
}

hud.BODY={
red={230,32,30},
blue={30,80,230},
green={30,170,50},
yellow={235,190,20},
}

hud.OUT_SHARE=0.6

hud.PAD_COLOUR={
A={70,110,255},B={40,190,90},START={230,60,60},
C={255,206,30},Z={150,150,160},L={150,150,160},
R={150,150,160},STICK={120,124,136},DPAD={120,124,136},
}

hud.CHIP={
shadow={colour="shade",alpha=120},
keyTop={colour="ink",alpha=90},
keyLip={colour="shade",alpha=200},
padBar=3,
inkLift=0.55,
button=hud.PAD_COLOUR,
}

hud.TYPE={
display={face="title",scale=1.20},
title={face="title",scale=0.70},
heading={face="title",scale=0.50},
body={face="title",scale=0.38},
caption={face="title",scale=0.28},
row={face="board",scale=0.85},
rowSmall={face="board",scale=0.70},
}

hud.TYPE_SCALE={"display","title","heading","body","row"}

hud.TYPE_FLOOR={title="body",board="row"}

hud.TEAM_GLYPH={red="circle",blue="square",green="diamond",yellow="star"}

hud.S={s1=4,s2=8,s3=12,s4=16,s6=24,s8=32,s12=48}
hud.MARGIN=24
hud.ROW=22

hud.MOTION={instant=3,fast=6,base=9,slow=15,hold=90,feed=105}

hud.MOTION.banner={enter=8,hold=60,exit=6}
hud.MOTION.band={enter=15,hold=45,exit=6}
hud.MOTION.cut,hud.MOTION.stale,hud.MOTION.merge=4,90,90

hud.MOTION.state={enter=6,exit=4,minHold=60}

hud.MOTION.reveal={row=6,stagger=4,start=15}

hud.MOTION.pop,hud.MOTION.swap=6,10
hud.MOTION.roll={least=6,per=2,most=20}

hud.FEED_LINES=4
hud.CALLOUT_FRAMES=45

hud.GLYPH_SETTLE=0
hud.GLYPH_FADE=6

local function clamp01(t)
if t~=t or t<=0 then return 0 end
if t>=1 then return 1 end
return t
end
hud.clamp01=clamp01

hud.ease={
linear=function(t)return clamp01(t)end,
out_cubic=function(t)
local u=1-clamp01(t)
return 1-u*u*u
end,
out_quint=function(t)
local u=1-clamp01(t)
return 1-u*u*u*u*u
end,
in_cubic=function(t)
local v=clamp01(t)
return v*v*v
end,
out_back=function(t)
local v=clamp01(t)
local c1=1.4
local c3=c1+1
local u=v-1
return 1+c3*u*u*u+c1*u*u
end,

in_out_sine=function(t)
return 0.5-0.5*math.cos(math.pi*clamp01(t))
end,
}

function hud.pulse(frame,period)
period=period or 30
return 0.5+0.5*math.sin((frame or 0)*2*math.pi/period)
end

function hud.progress(age,delay,dur)
if dur==nil or dur<=0 then return 1 end
return clamp01(((age or 0)-(delay or 0))/dur)
end

function hud.envelope(age,inDur,hold,outDur)
age=age or 0
if age<0 then return 0 end
local up=hud.ease.out_cubic(hud.progress(age,0,inDur or hud.MOTION.base))
if hold==nil then return up end
local outStart=(inDur or 0)+hold
if age<outStart then return up end
return up*(1-hud.ease.in_cubic(hud.progress(age,outStart,outDur or hud.MOTION.base)))
end

function hud.now()
if get_global_timer==nil then return 0 end
return get_global_timer()or 0
end

function hud.card_up()
local at=hud.state~=nil and hud.state.introAt or nil
if type(at)~="number"then return false end
local now=hud.now()
return now-at<=1 and now>=at
end

hud.state=hud.state or{
feed={},
callout=nil,
objective=nil,
glyph={set="none",prev=nil,changedAt=-1000,pending=nil,pendingAt=0},
tracked={},
}

function hud.colour(c)

if type(c)=="table"and c~=hud.C.gold and c~=hud.C.accent then
return c[1]or 255,c[2]or 255,c[3]or 255
end
if c=="gold"or c=="accent"or c==hud.C.gold or c==hud.C.accent then
local util=OF.util
if util~=nil and type(util.gold)=="function"then
local g=util.gold()
if type(g)=="table"and g.r~=nil then return g.r,g.g,g.b end
end
return hud.C.gold[1],hud.C.gold[2],hud.C.gold[3]
end

if c=="dim"then c="mute"end
if type(c)=="string"then c=hud.C[c]or hud.C.ink end
if type(c)~="table"then c=hud.C.ink end
return c[1]or 255,c[2]or 255,c[3]or 255
end

local shadeStore={lighten=setmetatable({},{__mode="k"}),
darken=setmetatable({},{__mode="k"})}
local shadeCount=0

local function shade_kept(kind,c,r,g,b,k)
local store=shadeStore[kind]
local key=c
if key==nil or key~=key then key=false end
local row=store[key]
if row==nil or row.r~=r or row.g~=g or row.b~=b then
if shadeCount>=512 then
shadeStore={lighten=setmetatable({},{__mode="k"}),
darken=setmetatable({},{__mode="k"})}
shadeCount=0
store=shadeStore[kind]
end
row={r=r,g=g,b=b,at={}}
store[key]=row
end
return row.at
end

function hud.lighten(c,amount)
local r,g,b=hud.colour(c)
local k=clamp01(amount or 0)
local at=shade_kept("lighten",c,r,g,b,k)
local out=at[k]
if out==nil then
out={r+(255-r)*k,g+(255-g)*k,b+(255-b)*k}
at[k]=out
shadeCount=shadeCount+1
end
return out
end

function hud.darken(c,amount)
local r,g,b=hud.colour(c)
local k=1-clamp01(amount or 0)
local at=shade_kept("darken",c,r,g,b,k)
local out=at[k]
if out==nil then
out={r*k,g*k,b*k}
at[k]=out
shadeCount=shadeCount+1
end
return out
end

local function byte(v)
v=math.floor((v or 0)+0.5)
if v<0 then return 0 end
if v>255 then return 255 end
return v
end

function hud.screen()
djui_hud_set_resolution(RESOLUTION_DJUI)
return djui_hud_get_screen_width(),djui_hud_get_screen_height()
end

function hud.unrotate()
djui_hud_set_rotation(0,0,0)
end

function hud.blocked()
local util=OF.util
if util~=nil and type(util.menu_has_screen)=="function"then
return util.menu_has_screen()==true
end
return false
end

function hud.rect(x,y,w,h,c,alpha,from)
if w<=0 or h<=0 then return end
local r,g,b=hud.colour(c)
OF.util.rect(x,y,w,h,r,g,b,byte(alpha or 255),from)
end

function hud.diamond(cx,cy,size,c,alpha)
local half=size/2
djui_hud_set_rotation(0x2000,0.5,0.5)
hud.rect(cx-half,cy-half,size,size,c,alpha)
hud.unrotate()
end

function hud.line(x1,y1,x2,y2,width,c,alpha)
local r,g,b=hud.colour(c)
djui_hud_set_color(byte(r),byte(g),byte(b),byte(alpha or 255))
djui_hud_render_line(x1,y1,x2,y2,width or 2)
hud.unrotate()
end

function hud.chevron(cx,cy,angle,size,width,c,alpha)
local tipX=cx+math.cos(angle)*size
local tipY=cy+math.sin(angle)*size
local back=size*0.9
for _,turn in ipairs({2.5,-2.5})do
hud.line(tipX,tipY,tipX+math.cos(angle+turn)*back,
tipY+math.sin(angle+turn)*back,width or 3,c,alpha)
end
end

hud.ARROW_WEIGHT=2
local ARROW_TURN={
up=function(x,y)return x,y end,
down=function(x,y,_,h)return x,h-1-y end,
left=function(x,y)return y,x end,
right=function(x,y,_,h)return h-1-y,x end,
}
local function build_arrow_runs(dir,size,style)
size=math.max(4,math.floor((size or 8)+0.5))
style=style or"arrow"
local t=hud.ARROW_WEIGHT
local cells,w,h={},0,0
local function put(from,y,len)
for x=from,from+len-1 do cells[#cells+1]={x,y}end
end
local n=math.max(2,math.floor(size/2))
if style=="chevron"then
w,h=2*n,n
for k=0,n-1 do
if k*2<t then
put(n-1-k,k,2*k+t)
else
put(n-1-k,k,t)
put(n-1+k,k,t)
end
end
else
w,h=2*n,n
for k=0,n-1 do put(n-1-k,k,2*k+t)end
if style~="head"then
h=math.max(size,n+2)
for y=n,h-1 do put(n-t/2,y,t)end
end
end
local turn=ARROW_TURN[dir]or ARROW_TURN.up
local bw,bh=w,h
if dir=="left"or dir=="right"then bw,bh=h,w end
local rows={}
for _,c in ipairs(cells)do
local x,y=turn(c[1],c[2],w,h)
rows[y]=rows[y]or{}
rows[y][x]=true
end
local runs={}
for y=0,bh-1 do
local x=0
while x<bw do
if rows[y]~=nil and rows[y][x]then
local from=x
while x<bw and rows[y][x]do x=x+1 end
runs[#runs+1]={from,y,x-from}
else
x=x+1
end
end
end
return runs,bw,bh
end

do
local store,storeWeight={},nil
function hud.arrow_runs(dir,size,style)
size=math.max(4,math.floor((size or 8)+0.5))
style=style or"arrow"
if storeWeight~=hud.ARROW_WEIGHT then store,storeWeight={},hud.ARROW_WEIGHT end
local byStyle=store[style]
if byStyle==nil then byStyle={};store[style]=byStyle end
local byDir=byStyle[dir or"up"]
if byDir==nil then byDir={};byStyle[dir or"up"]=byDir end
local hit=byDir[size]
if hit==nil then
local runs,bw,bh=build_arrow_runs(dir,size,style)
hit={runs,bw,bh}
byDir[size]=hit
end
return hit[1],hit[2],hit[3]
end
end

function hud.arrow_glyph(dir,cx,cy,size,c,alpha,style)
alpha=alpha or 255
if style=="dpad"then
local x,y=math.floor(cx-size/2+0.5),math.floor(cy-size/2+0.5)
hud.plate(x,y,size,size,{alpha=alpha/255,lit=true})
local mx,my=x+size/2,y+size/2
local arm=2*math.floor(size*0.16+0.5)
local reach=math.floor(size*0.40+0.5)
hud.rect(mx-reach,my-arm/2,reach*2,arm,hud.C.mute,alpha*0.85)
hud.rect(mx-arm/2,my-reach,arm,reach*2,hud.C.mute,alpha*0.85)
local lx,ly,lw,lh
if dir=="left"then lx,ly,lw,lh=mx-reach,my-arm/2,reach-arm/2,arm
elseif dir=="right"then lx,ly,lw,lh=mx+arm/2,my-arm/2,reach-arm/2,arm
elseif dir=="up"then lx,ly,lw,lh=mx-arm/2,my-reach,arm,reach-arm/2
else lx,ly,lw,lh=mx-arm/2,my+arm/2,arm,reach-arm/2 end
hud.rect(lx,ly,lw,lh,c or hud.C.ink,alpha)
return size
end
local runs,w,h=hud.arrow_runs(dir,size,style)
local x0=math.floor(cx-w/2+0.5)
local y0=math.floor(cy-h/2+0.5)

local render=djui_hud_render_rect
for i,run in ipairs(runs)do
if i==1 or render==nil then
hud.rect(x0+run[1],y0+run[2],run[3],1,c,alpha)
else
render(x0+run[1],y0+run[2],run[3],1)
end
end
return w
end

hud.ARC_LIFT=0.5
function hud.arc(cx,cy,radius,fraction,width,c,alpha,segments)
segments=segments or 32
local count=math.floor(segments*clamp01(fraction)+0.5)
if count<=0 then return 0 end
local r,g,b=hud.colour(c)
djui_hud_set_color(byte(r),byte(g),byte(b),byte(alpha or 255))
local step=2*math.pi/segments
width=width or 3
local lift=width*hud.ARC_LIFT
local px,py=cx,cy-radius
for i=1,count do
local a=-math.pi/2+i*step
local nx,ny=cx+math.cos(a)*radius,cy+math.sin(a)*radius
djui_hud_render_line(px,py-lift,nx,ny-lift,width)
px,py=nx,ny
end
hud.unrotate()
return count
end

function hud.scope_frame(sw,sh,share)
return math.floor(sw/2+0.5),math.floor(sh/2+0.5),math.floor(sh*share+0.5)
end

function hud.plate(x,y,w,h,opts)
opts=opts or{}
local k=clamp01(opts.alpha==nil and 1 or opts.alpha)
if k<=0 or w<=0 or h<=0 then return end
local body=opts.lit and hud.C.plateHi or hud.C.plate
if opts.tint~=nil then
local tr,tg,tb=hud.colour(opts.tint)
body={body[1]*0.7+tr*0.3*0.6,body[2]*0.7+tg*0.3*0.6,
body[3]*0.7+tb*0.3*0.6}
end

hud.rect(x-1,y+1,w+2,h+3,hud.C.shade,50*k)
hud.rect(x,y+2,w,h,hud.C.shade,70*k)

local cut=math.min(2,math.floor(math.min(w,h)/4))
hud.rect(x+cut,y,w-cut*2,h,body,205*k)
hud.rect(x,y+cut,cut,h-cut*2,body,205*k)
hud.rect(x+w-cut,y+cut,cut,h-cut*2,body,205*k)

hud.rect(x+cut,y,w-cut*2,1,hud.C.edge,34*k)
if opts.strip~=nil then
local sx=opts.right and(x+w-3)or x
hud.rect(sx,y+cut,3,h-cut*2,opts.strip,255*k)
end
end

function hud.in_round()
local util=OF.util
if util==nil or type(util.round_faces_on)~="function"then return false end
return util.round_faces_on()==true
end

local passRound=nil
function hud.hold_round(on)
if on and hud.in_round~=nil then
passRound=hud.in_round()and true or false
else
passRound=nil
end
end

function hud.round_held()
return passRound~=nil
end

local function face_for(token,text,mult)

if(token=="caption"or token=="rowSmall")
and(passRound==true or(passRound==nil and hud.in_round~=nil and hud.in_round()))then
hud.state.floored=(hud.state.floored or 0)+1
token=token=="caption"and hud.TYPE_FLOOR.title or hud.TYPE_FLOOR.board
end
local t=type(token)=="table"and token or hud.TYPE[token or"body"]or hud.TYPE.body
local scale=(t.scale or 0.38)*(mult or 1)

local edge=OF.edge
local lift=edge~=nil and edge.lift or nil
if t.face=="board"then
if lift~=nil then scale=lift(scale,edge.CAP_ROW)end
return _G["FONT_ALIASED"],scale,"board"
end
local util=OF.util
local face=util~=nil and util.hud_face~=nil and util.hud_face(text)or nil
if face~=nil then
if lift~=nil then scale=lift(scale,edge.CAP_TITLE)end
return face,scale,"title"
end
scale=scale*2
if lift~=nil then scale=lift(scale,edge.CAP_ROW)end
return _G["FONT_ALIASED"],scale,"board"
end
hud.face_for=face_for

local function ink_list(text)
local out={}
for v in string.gmatch(text,"[^,]+")do out[#out+1]=tonumber(v)end
return out
end
hud.INK={
title={
top=12,base=53,
l=ink_list("1,2,1,1,1,1,1,1,14,1,1,1,2,4,1,1,2,1,2,2,1,1,2,2,2,1,1,1,2,14,2,2,2,1,1,2,"
.."2,1,1,2,2,2,2,2,1,1,1,2,1,2,1,1,1,1,1,2,2,1,2,1,14,1,2,2,1,1,1,1,1,1,1,1,1,1,1,"
.."2,2,1,1,1,2,2,2,2,1,1,1,1,1,2,2,1,15,2"),
r=ink_list("25,30,45,44,47,48,19,28,42,33,39,25,34,28,35,40,33,41,44,38,43,39,42,42,40,"
.."24,25,36,36,49,48,45,44,41,44,42,42,46,41,44,30,46,47,45,45,41,42,43,43,43,51,41,"
.."41,44,46,48,49,44,28,44,40,36,58,30,39,34,35,34,37,35,32,33,22,37,36,23,39,33,35,"
.."34,34,37,41,35,36,36,38,40,32,34,31,18,44,54"),
},
board={
top=6,base=26,
l=ink_list("1,0,0,0,0,0,1,0,2,0,2,2,2,2,2,0,2,0,0,0,0,0,0,0,1,2,2,0,2,0,2,0,0,0,0,0,0,"
.."0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,2,2,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,"
.."0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,0,0"),
r=ink_list("8,10,12,10,12,14,6,6,8,10,12,6,8,6,10,12,10,12,12,12,12,12,12,12,12,6,6,8,8,"
.."8,12,16,10,10,10,10,10,10,10,10,8,10,10,8,14,14,10,10,10,10,10,10,10,10,14,12,10,"
.."10,8,10,8,10,10,5,10,8,8,10,8,10,10,8,5,8,8,5,12,8,8,8,10,8,8,8,8,8,12,10,8,8,8,"
.."4,8,14"),
},
}

local function last_char_start(text)
local i=#text
while i>1 do
local b=string.byte(text,i)
if b<0x80 or b>0xBF then break end
i=i-1
end
return i
end

local function ink_box_measured(plain,scale,m)
local util=OF.util
local w,h=util.text_size(plain,scale)
local first=string.find(plain,"[^ ]")
if first==nil then return 0,0,m.top*scale,m.base*scale,w,h end
local trimmed=string.gsub(plain," +$","")
local last=last_char_start(trimmed)
local lead=first>1 and util.text_size(string.sub(plain,1,first-1),scale)or 0
local fb=string.byte(plain,first)
local l=lead
if fb>=33 and fb<=126 then l=lead+(m.l[fb-32]or 0)*scale end
local lb=string.byte(trimmed,last)
local before=last>1 and util.text_size(string.sub(trimmed,1,last-1),scale)or 0
local r
if lb>=33 and lb<=126 and#trimmed-last==0 then
r=before+(m.r[lb-32]or 0)*scale
else
r=util.text_size(trimmed,scale)
end
if r<l then r=l end
return l,r,m.top*scale,m.base*scale,w,h
end

local inkStore,inkStoreFor,inkStoreSize,inkStoreSize2={},nil,nil,0
local inkOld={}
local function ink_facts(plain,face)
local util=OF.util
local measure,size=djui_hud_measure_text,util.text_size
if inkStoreFor~=measure or inkStoreSize~=size then
inkStore,inkStoreFor,inkStoreSize,inkStoreSize2,inkOld={},measure,size,0,{}
elseif inkStoreSize2>=1024 then
inkOld,inkStore,inkStoreSize2=inkStore,{},0
end
local byFace=inkStore[face]
if byFace==nil then byFace={};inkStore[face]=byFace end
local f=byFace[plain]
if f~=nil then return f end
local oldFace=inkOld[face]
f=oldFace~=nil and oldFace[plain]or nil
if f~=nil then
byFace[plain]=f
inkStoreSize2=inkStoreSize2+1
return f
end
local w,h=size(plain,1)
f={w=w,h=h}
local first=string.find(plain,"[^ ]")
if first~=nil then
local trimmed=string.gsub(plain," +$","")
local last=last_char_start(trimmed)
f.first,f.fb=first,string.byte(plain,first)
f.lead=first>1 and size(string.sub(plain,1,first-1),1)or nil
f.lb=string.byte(trimmed,last)
f.ends=#trimmed-last==0
f.before=last>1 and size(string.sub(trimmed,1,last-1),1)or nil
f.trimmed=size(trimmed,1)
end
byFace[plain]=f
inkStoreSize2=inkStoreSize2+1
return f
end

local function ink_known(plain,face)
if face==nil or inkStoreFor~=djui_hud_measure_text or inkStoreSize~=OF.util.text_size then
return false
end
local byFace,oldFace=inkStore[face],inkOld[face]
if byFace~=nil and byFace[plain]~=nil then return true end

return inkStoreSize2<1024 and oldFace~=nil and oldFace[plain]~=nil
end

local function ink_box(plain,scale,key,face)
local m=hud.INK[key]or hud.INK.board
if face==nil then return ink_box_measured(plain,scale,m)end
local f=ink_facts(plain,face)
local w,h=f.w*scale,f.h*scale
if f.first==nil then return 0,0,m.top*scale,m.base*scale,w,h end
local lead=f.lead~=nil and f.lead*scale or 0
local fb=f.fb
local l=lead
if fb>=33 and fb<=126 then l=lead+(m.l[fb-32]or 0)*scale end
local lb=f.lb
local before=f.before~=nil and f.before*scale or 0
local r
if lb>=33 and lb<=126 and f.ends then
r=before+(m.r[lb-32]or 0)*scale
else
r=f.trimmed*scale
end
if r<l then r=l end
return l,r,m.top*scale,m.base*scale,w,h
end

local function plain_of(text)
text=tostring(text or"")
local util=OF.util
if util~=nil and type(util.plain)=="function"then return util.plain(text)end
return text
end

local sizeW,sizeH,sizeFor,sizeSize,sizeCount={},{},nil,nil,0
local sizeSet=nil

local sizeOldW,sizeOldH={},{}

local function size_store(face)
local measure,size=djui_hud_measure_text,OF.util.text_size
if sizeFor~=measure or sizeSize~=size or sizeSet~=djui_hud_set_font then
sizeW,sizeH,sizeFor,sizeSize,sizeCount={},{},measure,size,0
sizeSet=djui_hud_set_font
sizeOldW,sizeOldH={},{}
elseif sizeCount>=1024 then
sizeOldW,sizeOldH,sizeW,sizeH,sizeCount=sizeW,sizeH,{},{},0
end
local ws=sizeW[face]
if ws==nil then
ws={}
sizeW[face],sizeH[face]=ws,{}
end
return ws,sizeH[face]
end

local function size_here(face,plain,scale)
if face==nil or type(plain)~="string"then return OF.util.text_size(plain,scale)end
local ws,hs=size_store(face)
local w=ws[plain]
if w==nil then
local oldW,oldH=sizeOldW[face],sizeOldH[face]
w=oldW~=nil and oldW[plain]or nil
if w~=nil and oldH[plain]~=nil then
ws[plain],hs[plain]=w,oldH[plain]
sizeCount=sizeCount+1
return w*scale,hs[plain]*scale
end
local h
w,h=OF.util.text_size(plain,1)
if type(w)~="number"or type(h)~="number"then
return OF.util.text_size(plain,scale)
end
ws[plain],hs[plain]=w,h
sizeCount=sizeCount+1
end
return w*scale,hs[plain]*scale
end

function hud.text_size_in(face,text,scale)
if face~=nil and type(text)=="string"then
local ws,hs=size_store(face)
local w=ws[text]
if w~=nil then return w*scale,hs[text]*scale end
local oldW=sizeOldW[face]
if oldW~=nil and oldW[text]~=nil then return size_here(face,text,scale)end
return OF.util.in_font_call(face,size_here,face,text,scale)
end
return OF.util.in_font_call(face,OF.util.text_size,text,scale)
end
local text_size_in=hud.text_size_in

function hud.measure(text,token,mult)

if hud.name_measure~=nil and OF.util.has_star(text)then return hud.name_measure(text,token,mult)end
text=plain_of(text)
local face,scale=face_for(token,text,mult)
return text_size_in(face,text,scale)
end

function hud.ink(text,token,mult)
text=plain_of(text)
local face,scale,key=face_for(token,text,mult)
if ink_known(text,face)then return ink_box(text,scale,key,face)end
return OF.util.in_font_call(face,ink_box,text,scale,key,face)
end

function hud.ink_at(text,face,scale)
local key=nil
if face~=nil and face==_G["FONT_MENU"]then key="title"
elseif face~=nil and face==_G["FONT_ALIASED"]then key="board"end
if key==nil or type(scale)~="number"then return nil end
text=plain_of(text)
if ink_known(text,face)then return ink_box(text,scale,key,face)end
return OF.util.in_font_call(face,ink_box,text,scale,key,face)
end

function hud.ink_width(text,token,mult)
local l,r=hud.ink(text,token,mult)
return(r or 0)-(l or 0)
end

function hud.cap(token,mult,text)
local _,scale,key=face_for(token,text or"0",mult)
local m=hud.INK[key]or hud.INK.board
return m.top*scale,m.base*scale,(m.base-m.top)*scale
end

local function aligned_left(x,l,rr,align)
if align=="center"then return x-(l+rr)/2 end
if align=="right"then return x-rr end
return x-l
end

local function text_body(text,x,y,token,align,mult,from,face,scale,key,r,g,b,alpha)
local l,rr,_,_,w,h=ink_box(text,scale,key,face)
local left=aligned_left(x,l,rr,align)
local prev=nil
if from~=nil then
local _,prevScale=face_for(token,text,from.mult or mult)
local pl,pr=ink_box(text,prevScale,key,face)
prev={x=aligned_left(x,pl,pr,align),y=from.y or y,scale=prevScale}
end
OF.util.text(text,left,y,scale,r,g,b,byte(alpha or 255),prev)
return w,h
end

function hud.text(text,x,y,token,c,alpha,align,mult,from)

if OF.util.has_marks(text)then
return hud.name(text,x,y,token,c,alpha,align,nil,{mult=mult})
end
text=plain_of(text)
if text==""then return 0,0 end
local face,scale,key=face_for(token,text,mult)
local r,g,b=hud.colour(c or"ink")

local edge=OF.edge
if edge~=nil and edge.legible_rgb~=nil then r,g,b=edge.legible_rgb(r,g,b)end
return OF.util.in_font_call(face,text_body,text,x,y,token,align,mult,from,
face,scale,key,r,g,b,alpha)
end

local stock_text=hud.text

function hud.text_mid(text,x,cy,token,c,alpha,align,mult,fromMult)
local top,base=hud.cap(token,mult,plain_of(text))
local from=nil
if fromMult~=nil then
local pt,pb=hud.cap(token,fromMult,plain_of(text))
from={mult=fromMult,y=cy-(pt+pb)/2}
end
return hud.text(text,x,cy-(top+base)/2,token,c,alpha,align,mult,from)
end

function hud.text_base(text,x,by,token,c,alpha,align,mult)
local _,base=hud.cap(token,mult,plain_of(text))
return hud.text(text,x,by-base,token,c,alpha,align,mult)
end

function hud.text_centred(text,cx,cy,token,c,alpha,mult,fromMult)
return hud.text_mid(text,cx,cy,token,c,alpha,"center",mult,fromMult)
end

function hud.text_in(text,bx,by,bw,bh,token,c,alpha,mult)
return hud.text_mid(text,bx+bw/2,by+bh/2,token,c,alpha,"center",mult)
end

function hud.fit(text,token,room)

text=tostring(text or"")
local util=OF.util
if util==nil or type(util.fit_name)~="function"then return plain_of(text)end
local face,scale=face_for(token,plain_of(text))
return util.in_font(face,function()
return util.fit_name(text,scale,room)
end)
end

function hud.sentence(text)
text=tostring(text or"")
return(string.gsub(text,"^(%s*)(%l)",function(space,first)
return space..string.upper(first)
end))
end

local wrapStore,wrapCount={},0
local wrapFor,wrapSize,wrapMeasure,wrapFace=nil,nil,nil,nil

local function wrap_built(text,token,room,most)
local lines={}
most=most or 99
local current=""
for word in string.gmatch(text,"%S+")do
local try=current==""and word or(current.." "..word)
if current~=""and#lines<most-1 and hud.measure(try,token)>room then
lines[#lines+1]=current
current=word
else
current=try
end
end
if current~=""then lines[#lines+1]=current end
return lines
end

function hud.wrap(text,token,room,most)
text=plain_of(text)
if text==""then return{}end
if type(token)~="string"or token=="caption"or token=="rowSmall"then
return wrap_built(text,token,room,most)
end
local util=OF.util
if wrapFor~=djui_hud_measure_text or wrapSize~=util.text_size or wrapMeasure~=hud.measure
or wrapFace~=util.hud_face or wrapCount>=128 then
wrapStore,wrapCount={},0
wrapFor,wrapSize,wrapMeasure,wrapFace=djui_hud_measure_text,util.text_size,hud.measure,
util.hud_face
end
local held=wrapStore[text]
if held~=nil and held.token==token and held.room==room and held.most==most then
return held.lines
end
local lines=wrap_built(text,token,room,most)
if held==nil then
held={}
wrapStore[text]=held
wrapCount=wrapCount+1
end
held.token,held.room,held.most,held.lines=token,room,most,lines
return lines
end

local cellCh,cellW,cellMid={},{},{}

local function digits_body(text,x,y,face,scale,m,r,g,b,a,align)
local cell=size_here(face,"0",scale)
local zero=((m.r[16]or 1)-(m.l[16]or 0))*scale
local ratio=zero>0 and cell/zero or 1
local n,total=#text,0
for i=1,n do
local ch=string.sub(text,i,i)
local bt=string.byte(ch)
local il,ir
if bt>=33 and bt<=126 then il,ir=m.l[bt-32]or 0,m.r[bt-32]or 0
else il,ir=0,size_here(face,ch,scale)/scale end
local inkW=(ir-il)*scale
local w
if bt>=48 and bt<=57 then w=cell
elseif bt==32 then w=size_here(face," ",scale)
else w=inkW*ratio end
cellCh[i],cellW[i],cellMid[i]=ch,w,(il+ir)/2*scale
total=total+w
end
local left=x
if align=="center"then left=x-total/2
elseif align=="right"then left=x-total end
for i=1,n do
local w=cellW[i]
if cellCh[i]~=" "then
OF.util.text(cellCh[i],left+w/2-cellMid[i],y,scale,r,g,b,a)
end
left=left+w
end
return total
end

function hud.digits(text,x,y,token,c,alpha,align,mult)
text=plain_of(text)
local face,scale,key=face_for(token,"0",mult)
local m=hud.INK[key]or hud.INK.board
local r,g,b=hud.colour(c or"ink")
return OF.util.in_font_call(face,digits_body,text,x,y,face,scale,m,r,g,b,
byte(alpha or 255),align)
end

function hud.digits_mid(text,x,cy,token,c,alpha,align,mult)
local top,base=hud.cap(token,mult,"0")
return hud.digits(text,x,cy-(top+base)/2,token,c,alpha,align,mult)
end

local function digits_width_body(text,face,scale,m)
local cell=size_here(face,"0",scale)
local zero=((m.r[16]or 1)-(m.l[16]or 0))*scale
local ratio=zero>0 and cell/zero or 1
local total=0
for i=1,#text do
local bt=string.byte(text,i)
if bt>=48 and bt<=57 then total=total+cell
elseif bt==32 then total=total+size_here(face," ",scale)
elseif bt>=33 and bt<=126 then
total=total+((m.r[bt-32]or 0)-(m.l[bt-32]or 0))*scale*ratio
else total=total+size_here(face,string.sub(text,i,i),scale)end
end
return total
end

function hud.digits_width(text,token,mult)
text=plain_of(text)
local face,scale,key=face_for(token,"0",mult)
local m=hud.INK[key]or hud.INK.board
return OF.util.in_font_call(face,digits_width_body,text,face,scale,m)
end

hud.NAME_FLOOR=120

function hud.readable(r,g,b)
local lum=0.299*r+0.587*g+0.114*b
if lum>=hud.NAME_FLOOR then return r,g,b end
local k=(hud.NAME_FLOOR-lum)/math.max(1,255-lum)
return r+(255-r)*k,g+(255-g)*k,b+(255-b)*k
end

local runsStore,runsCount={},0
local runsParse,runsStrip,runsLift,runsFloor=nil,nil,nil,nil
local runsJoined=setmetatable({},{__mode="k"})

hud.STAR_FULL="\xE2\x98\x85"
hud.STAR_HOLLOW="\xE2\x98\x86"
hud.STAR_ART={full={"of_hud_star","of_hud_star_s"},hollow={"of_hud_star_empty","of_hud_star_empty_s"}}
hud.STAR_SHARE=1.25
hud.STAR_PAD=0.06

function hud.star_slot(capH)
local side=math.max(1,capH or 8)*hud.STAR_SHARE
local pad=math.max(1,side*hud.STAR_PAD)
return side,pad,side+2*pad
end

hud.starsDrawn=0
function hud.name_star(kind,x,capTop,capBase,alpha,prev,run)
local side,pad,slot=hud.star_slot(capBase-capTop)
local names=hud.STAR_ART[kind]or hud.STAR_ART.full
local info=hud.art(side<(hud.ICON_SMALL or 28)and names[2]or names[1])or hud.art(names[1])
if info==nil then return slot end
local w=info.width or 64
local a=alpha or 255
if a<0 then a=0 elseif a>255 then a=255 end

if run~=nil and run.tint==true then
djui_hud_set_color(math.floor(run.r or 255),math.floor(run.g or 255),math.floor(run.b or 255),math.floor(a))
else
djui_hud_set_color(255,255,255,math.floor(a))
end
local sx,sy=x+pad,(capTop+capBase)/2-side/2
local interp=rawget(_G,"djui_hud_render_texture_interpolated")
if prev~=nil and type(interp)=="function"then
interp(info,prev.x,prev.y,prev.side/w,prev.side/w,sx,sy,side/w,side/w)
else
djui_hud_render_texture(info,sx,sy,side/w,side/w)
end
djui_hud_set_color(255,255,255,255)
hud.starsDrawn=hud.starsDrawn+1
return slot
end

local function cut_at_stars(text,add,star)
local sub=string.sub
local next_star=OF.util.next_star
local at=1

for _=1,#text do
local s,e,kind=next_star(text,at)
if s==nil then break end
if s>at then add(sub(text,at,s-1))end
star(kind)
at=e+1
end
if at<=#text then add(sub(text,at))end
end

function hud.readable_light(r,g,b)
local edge=OF.edge
local ink=edge~=nil and edge.INK or hud.C.edgeInk
local paper=edge~=nil and edge.PAPER or hud.C.edgePaper

if r<ink[1]and g<ink[2]and b<ink[3]then return ink[1],ink[2],ink[3]end
if edge==nil or type(edge.contrast)~="function"then return r,g,b end
local nr,ng,nb=r,g,b
for step=0,25 do
local k=step*0.04
nr,ng,nb=r+(ink[1]-r)*k,g+(ink[2]-g)*k,b+(ink[3]-b)*k
if edge.contrast({nr,ng,nb},paper)>=(edge.INK_ON_FLOOR or 4.5)then break end
end
return math.floor(nr+0.5),math.floor(ng+0.5),math.floor(nb+0.5)
end

function hud.name_runs(text,tone)
local tr,tg,tb=hud.colour(tone or"ink")
return hud.ink_runs(text,tr,tg,tb,false)
end

function hud.ink_runs(text,tr,tg,tb,light)
text=tostring(text or"")
light=light==true

local close="\\".."#FFFFFFFF".."\\"
if string.find(text,close,1,true)~=nil then
text=string.gsub(text,close,"\\".."#".."\\")
end
local util=OF.util
local parse=util~=nil and type(util.colour_runs)=="function"and util.colour_runs or nil
local strip=util~=nil and util.plain or nil
if runsParse~=parse or runsStrip~=strip or runsLift~=hud.readable
or runsFloor~=hud.NAME_FLOOR or runsCount>=256 then
runsStore,runsCount={},0
runsParse,runsStrip,runsLift,runsFloor=parse,strip,hud.readable,hud.NAME_FLOOR
end
local held=runsStore[text]
if held~=nil and held.r==tr and held.g==tg and held.b==tb and held.light==light then
return held.out
end
local runs
if parse~=nil then
runs=parse(text,{r=tr,g=tg,b=tb})
else
runs={{text=text,r=tr,g=tg,b=tb}}
end
local out,pieces={},{}
local stars=0
for _,run in ipairs(runs)do
local plain=plain_of(run.text)
if plain~=""then
local r,g,b=run.r,run.g,run.b
if r~=tr or g~=tg or b~=tb then
if light then r,g,b=hud.readable_light(r,g,b)else r,g,b=hud.readable(r,g,b)end
end
if util.next_star(plain,1)==nil then
out[#out+1]={text=plain,r=r,g=g,b=b}
pieces[#pieces+1]=plain
else
cut_at_stars(plain,function(part)
out[#out+1]={text=part,r=r,g=g,b=b}
pieces[#pieces+1]=part
end,function(kind)
out[#out+1]={text="",star=kind,r=r,g=g,b=b,
tint=(r~=tr or g~=tg or b~=tb)}
stars=stars+1
end)
end
end
end
out.stars=stars
if held==nil then
held={}
runsStore[text]=held
runsCount=runsCount+1
end
held.r,held.g,held.b,held.out,held.light=tr,tg,tb,out,light
runsJoined[out]=table.concat(pieces)
return out
end

local function runs_plain(runs)
local joined=runsJoined[runs]
if joined~=nil then return joined end
local pieces={}
for i,run in ipairs(runs)do pieces[i]=run.text end
return table.concat(pieces)
end

function hud.name_measure(text,token,mult)
local runs=hud.name_runs(text,"ink")
local plain=runs_plain(runs)
local face,scale,key=face_for(token,plain,mult)
local w,h=text_size_in(face,plain,scale)
local stars=runs.stars or 0
if stars>0 then
local m=hud.INK[key]or hud.INK.board
local _,_,slot=hud.star_slot((m.base-m.top)*scale)
w=(w or 0)+stars*slot
end
return w,h
end

hud.MARQUEE={speed=1,pause=45}

function hud.marquee_offset(travel,frame)
if travel<=0 then return 0 end
local pause,speed=hud.MARQUEE.pause,hud.MARQUEE.speed
local moving=travel/speed
local phase=(frame or 0)%(pause+moving+pause)
return math.max(0,math.min(travel,(phase-pause)*speed))
end

hud.MARQUEE_MOST=128
local mqOf,mqCount=nil,0
function hud.marquee_frame(key,text,now)
now=now or hud.now()
hud.state.marquee=hud.state.marquee or{}
if hud.state.marquee~=mqOf then mqOf,mqCount=hud.state.marquee,0 end
local held=hud.state.marquee[key]
if held==nil or held.text~=text then
if held==nil then
if mqCount>=hud.MARQUEE_MOST then
hud.state.marquee,mqCount={},0
mqOf=hud.state.marquee
end
mqCount=mqCount+1
end
held={text=text,at=now}
hud.state.marquee[key]=held
end
held.seen=now
return now-held.at
end

local MARQUEE_FROM={x=0,y=0,scale=1}
local function name_body(runs,plain,x,y,align,room,okey,face,scale,key,a)
local util=OF.util
local l,rr,_,_,w,h=ink_box(plain,scale,key,face)

local stars=runs.stars or 0
local capTop,capBase,slot,extra=0,0,0,0
if stars>0 then
local m=hud.INK[key]or hud.INK.board
capTop,capBase=y+m.top*scale,y+m.base*scale
local _,_,room1=hud.star_slot(capBase-capTop)
slot,extra=room1,stars*room1
w=w+extra
end
if room==nil or w<=room then
local left=x-l
if align=="center"then left=x-(l+rr+extra)/2
elseif align=="right"then left=x-rr-extra end
for _,run in ipairs(runs)do
if run.star~=nil then
left=left+hud.name_star(run.star,left,capTop,capBase,a,nil,run)
else
util.text(run.text,left,y,scale,run.r,run.g,run.b,a)
left=left+size_here(face,run.text,scale)
end
end
return w,h
end

local x0=x
if align=="center"then x0=x-room/2 elseif align=="right"then x0=x-room end
local frame=hud.marquee_frame(okey or plain,plain)

local fade=size_here(face,"m",scale)
if fade==nil or fade<=0 then fade=1 end
local travel=w-room+fade
local offset=hud.marquee_offset(travel,frame)
local before=hud.marquee_offset(travel,frame-1)
local pen=0
local from=MARQUEE_FROM
local byteAt,sub=string.byte,string.sub
for _,run in ipairs(runs)do

if run.star~=nil then
local cx=x0+pen-offset
local kLeft=1-math.max(0,x0-cx)/slot
local kRight=math.max(0,math.min(1,((x0+room)-(cx+slot))/fade))
local k=math.min(kLeft,kRight)
if k>0 then hud.name_star(run.star,cx,capTop,capBase,a*k,nil,run)end
pen=pen+slot
end

local text=run.text
local i,n=1,#text
while i<=n do
local lead=byteAt(text,i)
local j=i+1
while j<=n do
local c=byteAt(text,j)
if c<128 or c>191 then break end
j=j+1
end
local ch=(lead<=127 or(lead>=194 and lead<=244))and sub(text,i,j-1)or nil
if ch==nil then j=i+1 end
i=j
if ch~=nil then
local adv=size_here(face,ch,scale)
local cx=x0+pen-offset

local hidden=math.max(0,x0-cx)
local kLeft=adv>0 and(1-hidden/adv)or 0
local kRight=math.max(0,math.min(1,((x0+room)-(cx+adv))/fade))
local k=math.min(kLeft,kRight)
if ch~=" "and k>0 then
from.x,from.y,from.scale=x0+pen-before,y,scale
util.text(ch,cx,y,scale,run.r,run.g,run.b,a*k,from)
end
pen=pen+adv
end
end
end
return room,h
end

function hud.name(text,x,y,token,tone,alpha,align,room,opts)
local runs=hud.name_runs(text,tone)
if#runs==0 then return 0,0 end
local plain=runs_plain(runs)
local face,scale,key=face_for(token,plain,opts~=nil and opts.mult or nil)
local a=byte(alpha or 255)
return OF.util.in_font_call(face,name_body,runs,plain,x,y,align,room,
opts~=nil and opts.key or nil,face,scale,key,a)
end
hud.label=hud.name

function hud.name_mid(text,x,cy,token,tone,alpha,align,room,opts)
local top,base=hud.cap(token,opts and opts.mult,plain_of(text))
return hud.name(text,x,cy-(top+base)/2,token,tone,alpha,align,room,opts)
end

function hud.clock(seconds,tenths)
seconds=math.max(0,seconds or 0)
local whole=math.floor(seconds)
local h=math.floor(whole/3600)
local m=math.floor((whole%3600)/60)
local s=whole%60
local out
if h>0 then out=string.format("%.0f:%02.0f:%02.0f",h,m,s)
else out=string.format("%.0f:%02.0f",m,s)end
if tenths then out=out..string.format(".%.0f",math.floor((seconds-whole)*10))end
return out
end

function hud.glyph_set(now)
now=now or hud.now()
local st=hud.state.glyph
local input=OF.input
local want=nil
if input~=nil and type(input.chip_set)=="function"then
want=input.chip_set()
elseif input~=nil and type(input.device)=="function"then
local device=input.device()
if device=="mouse"then want="kbm"elseif device=="pad"then want="pad"end
end
if(want=="kbm"or want=="pad")and want~=st.set then
st.prev,st.set,st.changedAt,st.pending=st.set,want,now,nil
end
return st.set,clamp01((now-st.changedAt)/hud.GLYPH_FADE),st.prev
end

hud.ACTIONS={
move={pad="STICK",key="Move"},
jump={pad="A",key="Jump"},
attack={pad="B",key="Punch"},
crouch={pad="Z",key="Crouch"},
aim={pad="L",mouse="back",key="L"},
fire={pad="L+B",key="L+Punch"},
grenade={pad="Y",key="Y"},

use={pad="Y",key="Y"},

spacejump={pad="A",key="Start"},
pause={pad="START",mouse="middle",key="Start"},

flash={pad="B",key="Punch"},
shoot={pad="R",mouse="left",key="R"},
ads={pad="L",mouse="right",key="L"},
sprint={pad="X",key="X"},
camera={pad="C",key="Camera"},

list={pad="Select",key="Players"},
watch={pad="DPAD",padText="<",key="D<"},
leave={pad="DPAD",padText=">",key="D>"},

dpadup={pad="DPAD",padText="^",key="D^"},

dpadright={pad="DPAD",padText=">",key="D>"},

dpadleft={pad="DPAD",padText="<",key="D<"},
dpaddown={pad="DPAD",padText="v",key="Dv"},

labNext={pad="L+C",padText="L+C>",key="L+C>"},
labBack={pad="L+C",padText="L+C<",key="L+C<"},
labDo={pad="L+C",padText="L+C^",key="L+C^"},
labDev={pad="L+C",padText="L+Cv",key="L+Cv"},
}

hud.KEY_WORDS={RStick="R-stick",LStick="L-stick",Back="Back",Select="Select"}
local DIRECTION={Left="left",Right="right",Up="up",Down="down",
["<"]="left",[">"]="right",["^"]="up",["v"]="down",["*"]="any"}
hud.DIRECTION=DIRECTION

hud.MOUSE_PARTS={MouseL="left",MouseR="right",MouseM="middle",Wheel="scroll"}

local function build_glyph_parts(words)
local parts={}
words=tostring(words or"")

local pieces={}
if words=="+"or words==","then pieces={words}
else
for piece in string.gmatch(words,"[^+]+")do pieces[#pieces+1]=piece end
if#pieces==0 then pieces={words}end
end
for _,piece in ipairs(pieces)do
local dir=DIRECTION[piece]
if hud.MOUSE_PARTS[piece]~=nil then
parts[#parts+1]={mouse=hud.MOUSE_PARTS[piece]}
elseif dir~=nil then
parts[#parts+1]={arrow=dir}
else
local word,tail=string.match(piece,"^(.-)([<>%^v])$")
if word~=nil and word~=""and#piece<=3 then
parts[#parts+1]={word=word,arrow=DIRECTION[tail]}
else
parts[#parts+1]={word=hud.KEY_WORDS[piece]or piece}
end
end
end
return parts
end

local glyph_parts
do
local store,count={},0
glyph_parts=function(words)
local key=tostring(words or"")
local hit=store[key]
if hit~=nil then return hit end
if count>=256 then store,count={},0 end
hit=build_glyph_parts(key)
store[key]=hit
count=count+1
return hit
end
end
hud.glyph_parts=glyph_parts

hud.BUTTON_MOVE={A="Jump",B="Punch",Z="Crouch"}

local wordsStore,partsStore,movesCount={},{},0
local movesBM,movesLang,movesT,movesChip,movesSaidN=nil,nil,nil,nil,-1
local movesSaid={}
local movesGen=0
local move_words_built,move_parts_built

local movesRaw,movesFrame,movesName,movesStrings={},nil,nil,nil

local function moves_fresh()
local bm=hud.BUTTON_MOVE
local lang=OF.lang
local t=lang~=nil and type(lang.t)=="function"and lang.t or nil
local chip=hud.CHIP~=nil and hud.CHIP.button or nil
local same=bm==movesBM and lang==movesLang and t==movesT and chip==movesChip
and movesCount<256
local n=0
local frame=get_global_timer~=nil and get_global_timer()or nil
local name=lang~=nil and type(lang.current)=="function"and lang.current()or nil
local strings=name~=nil and type(lang.STRINGS)=="table"and lang.STRINGS[name]or nil
if same and type(bm)=="table"then
local quick=frame~=nil and frame==movesFrame and name==movesName
and strings==movesStrings
for button,word in pairs(bm)do
n=n+1
if quick then
if movesRaw[button]~=word then
same=false
break
end
else
local said=word
if t~=nil then said=t(word)end
if movesSaid[button]~=said then
same=false
break
end
movesRaw[button]=word
end
end
if same and n==movesSaidN then
movesFrame,movesName,movesStrings=frame,name,strings
return
end
end
movesSaid,movesRaw,n={},{},0
if type(bm)=="table"then
for button,word in pairs(bm)do
n=n+1
local said=word
if t~=nil then said=t(word)end
movesSaid[button]=said
movesRaw[button]=word
end
end
movesFrame,movesName,movesStrings=frame,name,strings
movesBM,movesLang,movesT,movesChip,movesSaidN=bm,lang,t,chip,n
wordsStore,partsStore,movesCount={},{},0
movesGen=movesGen+1
end

function hud.moves_generation()
moves_fresh()
return movesGen
end

local function move_word(button)
local word=hud.BUTTON_MOVE[button]
if word==nil then return nil end
if OF.lang~=nil and type(OF.lang.t)=="function"then return OF.lang.t(word)end
return word
end

function hud.move_words(entry)
if type(entry)~="table"or type(entry.pad)~="string"then return nil end
if entry.pad==entry.key then return nil end
moves_fresh()
local pad,key=entry.pad,tostring(entry.key or"")
local byPad=wordsStore[pad]
if byPad==nil then
byPad={}
wordsStore[pad]=byPad
end
local kept=byPad[key]
if kept==nil then
kept=move_words_built(entry)or false
byPad[key]=kept
movesCount=movesCount+1
end
return kept or nil
end

move_words_built=function(entry)
local keys={}
for piece in string.gmatch(tostring(entry.key or""),"[^+]+")do keys[#keys+1]=piece end
local out,moved,i={},false,0
for button in string.gmatch(entry.pad,"[^+]+")do
i=i+1
local word=move_word(button)
if word~=nil then moved=true else word=keys[i]or button end
out[#out+1]=word
end
if not moved then return nil end
return table.concat(out,"+")
end

function hud.say_buttons(text)
local input=OF.input
if input==nil or type(input.button_text)~="function"then return text end
return input.button_text(text)
end

function hud.chip_says(action,label,set)
if set~="kbm"or type(label)~="string"then return false end
local kind,words=hud.glyph_words(action,set)
return kind=="move"and type(words)=="string"
and string.lower(words)==string.lower(OF.util.plain(label))
end

local function glyph_words(action,set)
local entry=type(action)=="table"and action
or hud.ACTIONS[action]or{pad=tostring(action),key=tostring(action)}
if set=="kbm"then

if type(action)=="table"and action.literal==true and entry.key~=nil then
return"key",entry.key
end
if entry.mouse~=nil then return"mouse",entry.mouse end

if type(action)=="string"and hud.ACTIONS[action]==nil then
local said=hud.prompt_key(action,"kbm")
if hud.BUTTON_MOVE[action]~=nil then
return"move",said,{pad=action,key=said}
end
return"key",said
end
local moved=hud.move_words(entry)
if moved~=nil then return"move",moved,entry end
return"key",entry.key or entry.pad
end

if set=="none"and not(type(action)=="string"and string.sub(action,1,4)=="menu")then
local both=entry
if type(action)=="string"and hud.ACTIONS[action]==nil and hud.BUTTON_MOVE[action]~=nil then
both={pad=action}
end
if hud.move_words(both)~=nil then

local p=hud.move_parts(both,"none")
if not p.joined then
local words={}
for _,item in ipairs(p)do words[#words+1]=item.part.word or""end
p.joined=table.concat(words,"+")
end
return"move",p.joined,both
end
end
return"pad",entry.padText or entry.pad,entry.pad
end
hud.glyph_words=glyph_words

local function chip_pad(size)return math.max(6,math.floor(size*0.36))end
local function arrow_size(size)return size*0.42 end
local JOINT=12

local function mouse_width(size)
local w=math.max(9,math.floor(size*0.72+0.5))
return w%2==0 and w+1 or w
end

local function part_width(part,size)
if part.mouse~=nil then return mouse_width(size)end
local pad=chip_pad(size)
local w=0
if part.word~=nil then w=w+hud.ink_width(part.word,"caption")end
if part.arrow~=nil then
if w>0 then w=w+3 end
w=w+arrow_size(size)
end
return math.max(size,w+pad*2)
end

function hud.move_parts(entry,set)
if type(entry)~="table"or type(entry.pad)~="string"then return{}end
moves_fresh()

local setKey=set
if setKey==nil then setKey=false end
local bySet=partsStore[setKey]
if bySet==nil then
bySet={}
partsStore[setKey]=bySet
end
local pad,key=entry.pad,tostring(entry.key or"")
local byPad=bySet[pad]
if byPad==nil then
byPad={}
bySet[pad]=byPad
end
local kept=byPad[key]
if kept==nil then
kept=move_parts_built(entry,set)
byPad[key]=kept
movesCount=movesCount+1
end
return kept
end

move_parts_built=function(entry,set)
local out={}
local keys={}
for piece in string.gmatch(tostring(entry.key or""),"[^+]+")do keys[#keys+1]=piece end
local i=0
for button in string.gmatch(entry.pad,"[^+]+")do
i=i+1
local word=move_word(button)
if word~=nil then
if set=="none"then word=button.." "..word end
out[#out+1]={part={word=word},kind="pad",
colour=hud.CHIP.button[button]or hud.CHIP.button.Z}
elseif set=="none"then
for _,part in ipairs(glyph_parts(button))do
out[#out+1]={part=part,kind="pad",
colour=hud.CHIP.button[part.word or"Z"]or hud.CHIP.button.Z}
end
else

for _,part in ipairs(glyph_parts(keys[i]or button))do
if hud.BIND_CHIPS[part.word or""]then
out[#out+1]={part=part,kind="pad",colour=hud.CHIP.button[part.word]or hud.CHIP.button.Z}
else
out[#out+1]={part=part,kind="key",colour=hud.CHIP.button.Z}
end
end
end
end
return out
end
hud.BIND_CHIPS={L=true,R=true,X=true,Y=true}

local chipPlate={alpha=1,lit=true}

local function draw_chip(part,x,y,size,alpha,kind,colour)
local S=hud.CHIP
local w=part_width(part,size)
local k=alpha/255
hud.rect(x,y+2,w,size,hud.C[S.shadow.colour],S.shadow.alpha*k)
chipPlate.alpha=k
hud.plate(x,y,w,size,chipPlate)
local ink=hud.C.ink
if kind=="key"then
hud.rect(x+2,y,w-4,1,hud.C[S.keyTop.colour],S.keyTop.alpha*k)
hud.rect(x+2,y+size-2,w-4,2,hud.C[S.keyLip.colour],S.keyLip.alpha*k)
else
hud.rect(x+2,y+size-S.padBar,w-4,S.padBar,colour,255*k)
ink=hud.lighten(colour,S.inkLift)
end
local cy=y+(kind=="key"and size-2 or size-S.padBar)/2
local ww=part.word~=nil and hud.ink_width(part.word,"caption")or 0
local aw=part.arrow~=nil and arrow_size(size)or 0
local gap=(ww>0 and aw>0)and 3 or 0
local left=x+w/2-(ww+gap+aw)/2
if part.word~=nil then
hud.text_mid(part.word,left,cy,"caption",ink,alpha,"left")
end
if part.arrow~=nil then
hud.arrow_glyph(part.arrow,left+ww+gap+aw/2,cy,aw,ink,alpha)
end
return w
end

hud.EDGE_CHIP=true
local function edge_chip()
if hud.EDGE_CHIP~=true then return nil end
local E=OF.edge
if E==nil or type(E.hud_chip)~="function"then return nil end
return E
end

function hud.mouse_glyph(x,y,size,which,alpha)
which=tostring(which or"")
alpha=alpha or 255
local E=edge_chip()
if E~=nil then return E.hud_chip("mouse",which,nil,"kbm",x,y,size or 22,alpha,true)end
local w=math.max(9,math.floor(size*0.72+0.5))
if w%2==0 then w=w+1 end
local h=math.max(12,math.floor(size+0.5))
x,y=math.floor(x+0.5),math.floor(y+0.5)
local ink,lit=hud.C.ink,"gold"
local mid=x+(w-1)/2
local split=y+math.floor(h*0.45)
local function has(word)return string.find(which,word,1,true)~=nil end
hud.plate(x,y,w,h,{alpha=alpha/255,lit=true})

hud.rect(x+2,y,w-4,1,ink,alpha)
hud.rect(x+2,y+h-1,w-4,1,ink,alpha)
hud.rect(x,y+2,1,h-4,ink,alpha)
hud.rect(x+w-1,y+2,1,h-4,ink,alpha)
hud.rect(x+1,y+1,1,1,ink,alpha)
hud.rect(x+w-2,y+1,1,1,ink,alpha)
hud.rect(x+1,y+h-2,1,1,ink,alpha)
hud.rect(x+w-2,y+h-2,1,1,ink,alpha)

hud.rect(x+1,split,w-2,1,ink,alpha)

local wheelTop=y+3
local wheelH=math.max(3,split-y-6)
local wheelOn=has("middle")or has("scroll")

local boxTop,boxBottom=wheelTop-1,wheelTop+wheelH-1

local half=math.max(1,math.floor(w*0.1))
local wheelW=half*2+1
local left,right=x+1,x+w-2
if has("left")then
hud.rect(left,y+2,(mid-half-1)-left+1,split-y-2,lit,alpha)
hud.rect(left+1,y+1,(mid-half-1)-(left+1)+1,1,lit,alpha)
if boxTop-(y+1)>0 then hud.rect(mid-half,y+1,half,boxTop-(y+1),lit,alpha)end
if split-(boxBottom+1)>0 then hud.rect(mid-half,boxBottom+1,half,split-(boxBottom+1),lit,alpha)end
end
if has("right")then
hud.rect(mid+half+1,y+2,right-(mid+half+1)+1,split-y-2,lit,alpha)
hud.rect(mid+half+1,y+1,(right-1)-(mid+half+1)+1,1,lit,alpha)
if boxTop-(y+1)>0 then hud.rect(mid+1,y+1,half,boxTop-(y+1),lit,alpha)end
if split-(boxBottom+1)>0 then hud.rect(mid+1,boxBottom+1,half,split-(boxBottom+1),lit,alpha)end
end
hud.rect(mid,y+1,1,boxTop-(y+1),ink,alpha)
hud.rect(mid,boxBottom+1,1,split-(boxBottom+1),ink,alpha)
hud.rect(mid-half,boxTop,wheelW,boxBottom-boxTop+1,wheelOn and lit or ink,alpha)
if has("scroll")then

hud.rect(mid,y-3,1,2,lit,alpha)
hud.rect(mid,split+2,1,2,lit,alpha)
end
if has("back")then hud.rect(x-2,y+math.floor(h*0.55),2,math.floor(h*0.22),lit,alpha)end

if has("front")then hud.rect(x-2,y+math.floor(h*0.25),2,math.floor(h*0.22),lit,alpha)end
return w
end

local function pad_colour(part)
local word=part.word or(part.arrow~=nil and"C")or"Z"
if part.arrow~=nil and part.word==nil then word="STICK"end
if string.find(word,"stick",1,true)~=nil then word="STICK"end
return hud.CHIP.button[word]or hud.CHIP.button.Z
end

local function glyph_drawn(kind,words,entry,x,y,size,alpha,set)
if kind=="mouse"then return hud.mouse_glyph(x,y,size,words,alpha)end
local E=edge_chip()
if E~=nil then return E.hud_chip(kind,words,entry,set,x,y,size,alpha,true)end
if kind=="move"then
local left=x
for i,item in ipairs(hud.move_parts(entry,set))do
if i>1 then
hud.text_mid("+",left+JOINT/2,y+size/2,"caption","mute",alpha,"center")
left=left+JOINT
end
left=left+draw_chip(item.part,left,y,size,alpha,item.kind,item.colour)
end
return left-x
end
local parts=glyph_parts(words)
local left=x
for i,part in ipairs(parts)do
if i>1 then
hud.text_mid("+",left+JOINT/2,y+size/2,"caption","mute",alpha,"center")
left=left+JOINT
end
if part.mouse~=nil then
left=left+hud.mouse_glyph(left,y,size,part.mouse,alpha)
else
left=left+draw_chip(part,left,y,size,alpha,kind,pad_colour(part))
end
end
return left-x
end

hud.GLYPH_REPLAY=true
local glyphKept,glyphKeptCount,recording={},0,nil
local recordNames=nil
local function record_names()
if recordNames~=nil then return recordNames end
recordNames={}
for name,value in pairs(_G)do
if type(value)=="function"and string.sub(name,1,9)=="djui_hud_"
and string.sub(name,1,13)~="djui_hud_get_"and name~="djui_hud_measure_text"
and name~="djui_hud_world_pos_to_screen_pos"and name~="djui_hud_is_pause_menu_created"then
recordNames[#recordNames+1]=name
end
end
table.sort(recordNames)
return recordNames
end

local function swap(name,value)
local was=rawget(_ENV,name)
rawset(_ENV,name,value)
return was
end
local function replay(ops)
for i=1,#ops do
local op=ops[i]
local fn,n=_ENV[op[1]],op[2]
if n==0 then fn()
elseif n==1 then fn(op[3])
elseif n==2 then fn(op[3],op[4])
elseif n==3 then fn(op[3],op[4],op[5])
elseif n==4 then fn(op[3],op[4],op[5],op[6])
elseif n==5 then fn(op[3],op[4],op[5],op[6],op[7])
elseif n==6 then fn(op[3],op[4],op[5],op[6],op[7],op[8])
else fn(table.unpack(op,3,n+2))end
end
end
local function record_into(ok,...)
local names,real=record_names(),recording.real
for i=#names,1,-1 do
local name=names[i]
rawset(_ENV,name,real[name])
end
recording=nil
if not ok then error((...),0)end
return...
end
local function glyph_recorded(kind,words,entry,x,y,size,alpha,set)
local names=record_names()
local ops,real={},{}
recording={real=real}
for i=1,#names do
local name=names[i]
local fn=nil
local shim=function(...)
ops[#ops+1]={name,select("#",...),...}
return fn(...)
end
local was=swap(name,shim)
fn=was~=nil and was or _G[name]
real[name]=was
end
local floored=hud.state.floored or 0
local w=record_into(pcall(glyph_drawn,kind,words,entry,x,y,size,alpha,set))
return w,ops,(hud.state.floored or 0)-floored
end

local function kept_step(at,key)
local next=at[key]
if next==nil then
next={}
at[key]=next
end
return next
end

local seamList,seamWas=nil,{}
local accentWas={-1,-1,-1}
local function seams_moved()
local util=OF.util
if seamList==nil then
if util==nil then return true end
seamList={}
for _,k in ipairs({"mouse_glyph","text_mid","plate","rect","lighten","ink_width","ink","text",
"cap","arrow_glyph","arrow_runs","colour","measure","in_round","name"})do
seamList[#seamList+1]={hud,k}
end
for _,k in ipairs({"rect","text","plain","in_font_call","hud_face","text_size","byte",
"title_tick_pull"})do
seamList[#seamList+1]={util,k}
end
seamList[#seamList+1]={_ENV,"djui_hud_measure_text"}
seamList[#seamList+1]={_ENV,"djui_hud_get_font"}

local E=OF.edge
if E~=nil then
for _,k in ipairs({"hud_chip","para","para_slice","quad","text_ink","text","rect","tex"})do
seamList[#seamList+1]={E,k}
end
end
seamList[#seamList+1]={hud,"EDGE_CHIP"}
end
local moved=false
for i=1,#seamList do
local seam=seamList[i]
local now=seam[1][seam[2]]
if seamWas[i]~=now then
seamWas[i]=now
moved=true
end
end

local acc=OF.edge~=nil and OF.edge.ACC or nil
if acc~=nil and(acc[1]~=accentWas[1]or acc[2]~=accentWas[2]or acc[3]~=accentWas[3])then
accentWas[1],accentWas[2],accentWas[3]=acc[1],acc[2],acc[3]
moved=true
end
return moved
end

function hud.glyph(action,x,y,size,alpha,set)
set=set or hud.glyph_set()
alpha=alpha or 255
size=size or 22
local kind,words,entry=glyph_words(action,set)
if kind=="move"or type(words)~="string"or recording~=nil or hud.GLYPH_REPLAY~=true
or type(x)~="number"or type(y)~="number"or type(size)~="number"or type(alpha)~="number"
or x~=x or y~=y or size~=size or alpha~=alpha then
return glyph_drawn(kind,words,entry,x,y,size,alpha,set)
end
if seams_moved()then glyphKept,glyphKeptCount={},0 end
local font=djui_hud_get_font~=nil and djui_hud_get_font()or false
local floor=passRound
if floor==nil then floor=hud.in_round~=nil and hud.in_round()and true or false end
local at=kept_step(kept_step(kept_step(kept_step(kept_step(kept_step(kept_step(
glyphKept,kind),words),size),alpha),x),y),font)
local kept=at[floor]
if kept~=nil then
hud.glyphReplays=(hud.glyphReplays or 0)+1
replay(kept.ops)
if kept.floored~=0 then hud.state.floored=(hud.state.floored or 0)+kept.floored end
return kept.w
end
local w,ops,floored=glyph_recorded(kind,words,entry,x,y,size,alpha,set)
if glyphKeptCount>=512 then

glyphKept,glyphKeptCount={},0
else
at[floor]={w=w,ops=ops,floored=floored}
glyphKeptCount=glyphKeptCount+1
end
return w
end

function hud.mouse_width(size,which)
size=size or 22
local E=edge_chip()
if E~=nil then return E.hud_chip("mouse",tostring(which or""),nil,"kbm",0,0,size,0,false)end
local w=math.max(9,math.floor(size*0.72+0.5))
return w%2==0 and w+1 or w
end

function hud.glyph_width(action,size,set)
set=set or hud.glyph_set()
size=size or 22
local kind,words,entry=glyph_words(action,set)
local E=edge_chip()
if E~=nil then return E.hud_chip(kind,words,entry,set,0,0,size,0,false)end
if kind=="mouse"then
local w=math.max(9,math.floor(size*0.72+0.5))
return w%2==0 and w+1 or w
end
if kind=="move"then
local total=0
for i,item in ipairs(hud.move_parts(entry,set))do
if i>1 then total=total+JOINT end
total=total+part_width(item.part,size)
end
return total
end
local total=0
for i,part in ipairs(glyph_parts(words))do
if i>1 then total=total+JOINT end
total=total+part_width(part,size)
end
return total
end

function hud.hint_row(list,x,y,alpha,set)
local size=hud.HINT_SIZE
set=set or hud.glyph_set()
local hx=x
for index,item in ipairs(list)do
if index>1 then hx=hx+hud.S.s6 end
hx=hx+hud.glyph(item[1],hx,y,size,alpha,set)
if not hud.chip_says(item[1],item[2],set)then
hx=hx+hud.S.s2
hud.text_mid(item[2],hx,y+size/2,"caption","ink2",alpha,"left")
hx=hx+hud.ink_width(item[2],"caption")
end
end
return hx-x
end

function hud.hint_row_width(list,set)
local w=0
for index,item in ipairs(list)do
if index>1 then w=w+hud.S.s6 end
w=w+hud.glyph_width(item[1],hud.HINT_SIZE,set)
if not hud.chip_says(item[1],item[2],set)then
w=w+hud.S.s2+hud.ink_width(item[2],"caption")
end
end
return w
end

function hud.header(title,sub,hints,claim,tone,subTone)
if title==nil or title==""or hud.blocked()then return nil end
local sw=hud.screen()
local _,_,titleH=hud.cap("heading",1,plain_of(title))
local subH=0
if sub~=nil and sub~=""then
local _,_,h=hud.cap("body",1,plain_of(sub))
subH=h
end
local room=sw-hud.MARGIN*2-hud.S.s4*2
local inkW=hud.ink_width(title,"heading")
if subH>0 then inkW=math.max(inkW,hud.ink_width(sub,"body"))end
local pw=math.min(inkW,room)+hud.S.s4*2
local ph=titleH+hud.S.s2*2+(subH>0 and(subH+hud.S.s2)or 0)
local hintW=(hints~=nil and#hints>0)and hud.hint_row_width(hints)or 0
local tall=ph+(hintW>0 and(hud.S.s2+hud.HINT_SIZE)or 0)
local top=claim~=nil and claim(tall,math.max(pw,hintW))or hud.MARGIN
hud.plate(sw/2-pw/2,top,pw,ph,{strip=tone or"gold"})
hud.text_mid(title,sw/2,top+hud.S.s2+titleH/2,"heading",tone or"gold",255,"center")
if subH>0 then
hud.text_mid(sub,sw/2,top+hud.S.s2*2+titleH+subH/2,"body",
subTone or"warn",255,"center")
end
if hintW>0 then
hud.hint_row(hints,sw/2-hintW/2,top+ph+hud.S.s2,255)
end
return top+tall
end

function hud.corner_hint_y()
local _,sh=hud.screen()
local size=hud.HINT_SIZE
local y=sh-hud.MARGIN-size
if OF.util.asks(OF.markers,"radar_shown")and OF.markers.radar_shown()then
y=math.min(y,sh-16-150-hud.S.s2-size)
end
return y
end

function hud.hint_bottom_y()
local _,sh=hud.screen()
local y=sh-hud.MARGIN-hud.HINT_SIZE
local util=OF.util
if util~=nil and util.roundMeterCorner==true and type(util.camera_icon_top)=="function"then
y=math.min(y,util.camera_icon_top(sh)-hud.HINT_SIZE)
end
return y
end

hud.HINT_SIZE=22
function hud.hints(list,opts)
if type(list)~="table"or#list==0 or hud.blocked()then return 0 end
opts=opts or{}
local sw,sh=hud.screen()
local size=hud.HINT_SIZE
local set,fade,prev=hud.glyph_set()
local function row(useSet,alpha,y)
local x=sw-hud.MARGIN
for i=#list,1,-1 do
local item=list[i]

if not hud.chip_says(item[1],item[2],useSet)then
local lw=hud.ink_width(item[2],"caption")
x=x-lw
hud.text_mid(item[2],x,y+size/2,"caption","ink2",alpha,"left")
x=x-hud.S.s2
end
local gw=hud.glyph_width(item[1],size,useSet)
hud.glyph(item[1],x-gw,y,size,alpha,useSet)
x=x-gw-hud.S.s6
end
return sw-hud.MARGIN-x
end
local y=opts.y or hud.hint_bottom_y()

local k=opts.alpha==nil and 1 or clamp01(opts.alpha)
if k<=0 then return 0 end
local width=row(set,255*fade*k,y)
if fade<1 and prev~=nil and prev~=set then row(prev,255*(1-fade)*k,y)end
return width
end

hud.SOUND={
tick="SOUND_GENERAL_COIN",
go="SOUND_MENU_STAR_SOUND_LETS_A_GO",
score="SOUND_MENU_COLLECT_RED_COIN",
objective="SOUND_GENERAL2_RIGHT_ANSWER",
kill="SOUND_OBJ_DEFAULT_DEATH",
body="SOUND_MENU_CAMERA_BUZZ",
flag="SOUND_MENU_COLLECT_SECRET",
dropped="SOUND_MENU_CAMERA_ZOOM_OUT",
captured="SOUND_MENU_STAR_SOUND",
pass="SOUND_GENERAL_BOING1",
boom="SOUND_GENERAL2_BOBOMB_EXPLOSION",
warn="SOUND_GENERAL2_SWITCH_TICK_FAST",
alarm="SOUND_GENERAL_ENEMY_ALERT1",
overtime="SOUND_GENERAL_BIG_CLOCK",
win="SOUND_GENERAL2_STAR_APPEARS",

loss="SOUND_MENU_HAND_DISAPPEAR",
draw="SOUND_MENU_CAMERA_ZOOM_OUT",
mvp="SOUND_GENERAL2_1UP_APPEAR",
move="SOUND_MENU_CHANGE_SELECT",
vote="SOUND_MENU_CLICK_FILE_SELECT",
roulette="SOUND_MENU_MESSAGE_APPEAR",
reveal="SOUND_MENU_STAR_SOUND",
ready="SOUND_GENERAL_COIN",
allready="SOUND_GENERAL2_RIGHT_ANSWER",
split="SOUND_MENU_MESSAGE_NEXT_PAGE",
gold="SOUND_MENU_COLLECT_RED_COIN",
pb="SOUND_GENERAL2_STAR_APPEARS",

them="SOUND_MENU_CAMERA_ZOOM_OUT",
lead="SOUND_GENERAL2_RIGHT_ANSWER",
matchpoint="SOUND_GENERAL_SHORT_STAR",
sideswitch="SOUND_MENU_CAMERA_TURN",
out="SOUND_MENU_CAMERA_BUZZ",
last="SOUND_MENU_CAMERA_ZOOM_IN",
role="SOUND_MENU_HAND_APPEAR",
stinger="SOUND_MENU_STAR_SOUND",
medal="SOUND_GENERAL_COLLECT_1UP",
notice="SOUND_MENU_MESSAGE_APPEAR",
}

function hud.sound_of(event)
local name=hud.SOUND[event]
if name==nil then return nil end
return _G[name]
end

hud.SOUND_RATE={same=3,tier=10,low={below=50,gap=15}}

function hud.cue_allowed(sound,tier,now)
if tier==nil then return true end
now=now or hud.now()
local log=hud.state.cueLog
if log==nil then
log={bySound={},tier=nil,tierAt=-1000,lowAt=-1000}
hud.state.cueLog=log
end
local R=hud.SOUND_RATE
local last=log.bySound[sound]
if last~=nil and now-last>=0 and now-last<R.same then return false end
if log.tier~=nil and tier<log.tier and now-log.tierAt>=0 and now-log.tierAt<R.tier then
return false
end
if tier<R.low.below and now-log.lowAt>=0 and now-log.lowAt<R.low.gap then return false end
log.bySound[sound]=now
if log.tier==nil or tier>=log.tier or now-log.tierAt>=R.tier then
log.tier,log.tierAt=tier,now
end
if tier<R.low.below then log.lowAt=now end
return true
end

function hud.cue(event,tier,now)
local sound=hud.sound_of(event)
local sounds=OF.sounds
if sound==nil or sounds==nil or type(sounds.play)~="function"then return false end
if not hud.cue_allowed(sound,tier,now)then return false end
sounds.play(sound)
return true
end

hud.CUED_KEEP=32
function hud.cue_once(key,event)
local cued=hud.state.cued
if cued==nil then
cued={}
hud.state.cued=cued
end
if cued[key]then return false end
cued[key]=true
local order=hud.state.cuedOrder
if order==nil then
order={}
hud.state.cuedOrder=order
end
order[#order+1]=key
while#order>hud.CUED_KEEP do
cued[table.remove(order,1)]=nil
end
return hud.cue(event)
end

local CHIP_W,CHIP_H=120,40
local SIDE_W=116
local SIDE_GAP=4

local SIDE_INSET=14
hud.CHIP_W,hud.CHIP_H,hud.SIDE_W,hud.SIDE_GAP,hud.SIDE_INSET=CHIP_W,CHIP_H,SIDE_W,
SIDE_GAP,SIDE_INSET

function hud.side_shape(side)
if type(side)~="table"then return nil end
if side.key~=nil and hud.TEAM_GLYPH[side.key]~=nil then return hud.TEAM_GLYPH[side.key]end
if side.shape=="diamond"or side.shape==nil then return hud.TEAM_GLYPH.red end
return side.shape
end

hud.SCORE_BAR={chase=0.25,snap=0.004,edge=2}
function hud.bar_share(key,share,now)
share=clamp01(share)
if key==nil then return share end
local bars=hud.state.scoreBars or{}
hud.state.scoreBars=bars
local b=bars[key]
now=now or hud.now()

if b==nil or now-(b.at or now)>30 or share<b.shown-0.5 then
b={shown=share}
bars[key]=b
end
if b.at~=now then
local d=share-b.shown
if math.abs(d)<=hud.SCORE_BAR.snap then b.shown=share
else b.shown=b.shown+d*hud.SCORE_BAR.chase end
b.at=now
end
return b.shown
end

local function side_baseline(y)
local top,base=hud.cap("heading",1,"0")
return y+CHIP_H/2+(base-top)/2
end
hud.side_baseline=side_baseline

hud.SIDE_ROOM=10
function hud.side_width(st)
if type(st)~="table"or type(st.left)~="table"or type(st.right)~="table"then
return SIDE_W
end
local need=0
for k=1,2 do
local side=k==1 and st.left or st.right
local lw=side.label~=nil and hud.ink_width(side.label,"caption")or 0
local dw=hud.measure(tostring(side.score or 0),"heading")
local iw=type(side.icon)=="table"and 24 or 0
need=math.max(need,SIDE_INSET*2+lw+hud.SIDE_ROOM+iw+dw)
end
return math.max(SIDE_W,math.ceil(need))
end

local clusterKept={}
function hud.cluster_layout(st)
local sw=hud.screen()
local cx=sw/2
local chipW=CHIP_W
if st~=nil and st.overtime then chipW=math.max(CHIP_W,hud.ink_width("OVERTIME","body")+32)end
if st~=nil and st.clockText~=nil then
chipW=math.max(CHIP_W,hud.clock_text_width(st.clockText)+32)
end
local chipX=cx-chipW/2
local ffaW=SIDE_W+24
local sideW=hud.side_width(st)

local K=clusterKept
for i=1,2 do
local L=K[i]
if L~=nil and L.cx==cx and L.chipW==chipW and L.sideW==sideW then

if i==2 then K[2],K[1]=K[1],L end
return L
end
end
local L={
cx=cx,chipX=chipX,chipW=chipW,
leftX=chipX-SIDE_GAP-sideW,rightX=chipX+chipW+SIDE_GAP,sideW=sideW,
ffaLeftX=chipX-SIDE_GAP-ffaW,ffaRightX=chipX+chipW+SIDE_GAP,ffaW=ffaW,
}
K[2],K[1]=K[1],L
return L
end

hud.ROUND_TOP_H=136
function hud.round_zones()
local sw,sh=hud.screen()
local L=hud.cluster_layout()
local left=math.min(L.leftX,L.ffaLeftX)-hud.S.s4
local right=math.max(L.rightX+L.sideW,L.ffaRightX+L.ffaW)+hud.S.s4
local legendW=460
return{
{x=left,y=0,w=right-left,h=hud.MARGIN+hud.ROUND_TOP_H,name="top"},
{x=sw-hud.MARGIN-legendW,y=sh-hud.MARGIN-hud.HINT_SIZE-16,
w=legendW+hud.MARGIN,h=hud.HINT_SIZE+16+hud.MARGIN,name="legend"},
}
end

hud.BIG_COUNT={share=0.8,alpha=200,enter=4,hold=10,exit=6}
function hud.big_count(n,into)
local B=hud.BIG_COUNT
local f=clamp01(into or 0)*30
local enter=B.enter
local exit=B.exit
if f>=enter+B.hold+exit then return false end
local a=B.alpha*hud.envelope(f,enter,B.hold,exit)
if a<=0 then return false end
local land=hud.ease.out_back(f/math.max(1,enter))
local mult=B.share*(1+0.25*(1-land))
local cx,cy=hud.countdown_centre()
hud.text_centred(tostring(n),cx,cy,"display","warn",a,mult)
hud.state.bigCount={n=n,alpha=a}
return true
end

hud.CLOCK_STATE={
{name="final",at=5,tone="bad",tint="bad",pop=1.22,frame=true},
{name="late",at=10,tone="warn",tint="warn",pop=1.18},
{name="soon",at=30,foot="warn"},
}

hud.CLOCK_MARKS={60,30}
hud.CLOCK_SWEEP={frames=18,width=18,alpha=90}

hud.CLOCK_CALL={[60]="ONE MINUTE",[30]="30 SECONDS"}

function hud.clock_state(secs,countUp)
if countUp or type(secs)~="number"then return nil end
for _,rung in ipairs(hud.CLOCK_STATE)do
if secs<=rung.at then return rung end
end
return nil
end

function hud.clock_mark_crossed(secs,now)
local C=hud.state.clockSeen
if C==nil then
C={}
hud.state.clockSeen=C
end
local prev=C.secs

if prev~=nil and(secs>prev+2 or(C.at~=nil and now-C.at>30))then prev=nil end
C.secs,C.at=secs,now
if prev==nil then return nil end
for _,mark in ipairs(hud.CLOCK_MARKS)do
if prev>mark and secs<=mark then
C.sweepAt=now
return mark
end
end
return nil
end

local function frame_rects(x,y,w,h,stroke,c,a)
hud.rect(x-stroke,y-stroke,w+stroke*2,stroke,c,a)
hud.rect(x-stroke,y+h,w+stroke*2,stroke,c,a)
hud.rect(x-stroke,y,stroke,h,c,a)
hud.rect(x+w,y,stroke,h,c,a)
end
hud.frame_rects=frame_rects

function hud.sweep(x,y,w,h,age,tone,frames,alpha,width)
frames=frames or hud.CLOCK_SWEEP.frames
if age==nil or age<0 or age>=frames then return false end
width=width or hud.CLOCK_SWEEP.width
local t=hud.ease.out_cubic(age/frames)
local bx=x-width+(w+width)*t
local l,r=math.max(x+2,bx),math.min(x+w-2,bx+width)

if r>l then hud.rect(l,y+1,r-l,h-2,tone or"ink",(alpha or hud.CLOCK_SWEEP.alpha)*(1-t))end
return true
end

hud.CLUSTER_ENTER={frames=12,stagger=3}
function hud.cluster_drop(enterAge,step,top)
if enterAge==nil then return 0 end
local E=hud.CLUSTER_ENTER
local t=hud.progress(enterAge,(step or 0)*E.stagger,E.frames)
if t>=1 then return 0 end
return((top or hud.MARGIN)+CHIP_H+12)*(1-hud.ease.out_back(t))
end
function hud.cluster_entering(enterAge)
if enterAge==nil then return false end
local E=hud.CLUSTER_ENTER
return enterAge<E.frames+2*E.stagger
end

function hud.clock_text_width(text)
if string.find(text,"%a")then return hud.ink_width(text,"body")end
return hud.digits_width(text,"heading")
end

function hud.top_cluster(st,now)
if st==nil or hud.blocked()then return 0 end
now=now or hud.now()

return OF.edgehud.cluster(st,now)
end

hud.SIDE_STRIP={w=64,h=22,gap=4,glyph=10}

function hud.side_strip_card(all)
local S=hud.SIDE_STRIP
return S.w,S.h
end

function hud.side_strip_height(all)
if type(all)~="table"or#all==0 then return 0 end
local _,h=hud.side_strip_card(all)
return h
end

function hud.side_strip(all,cx,y,now)
if type(all)~="table"or#all==0 then return nil end
local S=hud.SIDE_STRIP
now=now or hud.now()
local cardW,cardH=hud.side_strip_card(all)
local total=#all*cardW+(#all-1)*S.gap
local x=cx-total/2
local best=nil
for _,side in ipairs(all)do
if best==nil or(side.score or 0)>best then best=side.score or 0 end
end
local level=0
for _,side in ipairs(all)do
if(side.score or 0)==best then level=level+1 end
end
local drawn={}
for index,side in ipairs(all)do
local px=x+(index-1)*(cardW+S.gap)
local leads=level==1 and(side.score or 0)==best
hud.plate(px,y,cardW,cardH,{strip=side.colour,tint=side.colour,lit=leads})
hud.draw_glyph(side.shape or"circle",px+16,y+S.h/2,S.glyph,side.colour,255)
hud.digits_mid(tostring(side.score or 0),px+cardW-8,y+S.h/2,"body",
leads and hud.lighten(side.colour,0.5)or hud.C.ink,255,"right")
if side.mine then hud.rect(px+4,y+cardH-2,cardW-8,2,"gold",255)end
drawn[index]={x=px,w=cardW,h=cardH,key=side.key,leads=leads}
end
hud.state.sideStrip=drawn
return y+cardH
end

hud.CLUSTER_MARGIN=12
function hud.cluster_clear(x,halfW)
local now=hud.now()
local function fresh(t)return t~=nil and type(t.at)=="number"and now-t.at<=1 and now>=t.at end
local reach=hud.MARKER.cap+(halfW or 0)
local bottom=nil
local c,slot=hud.state.clusterDrawn,hud.state.lineSlot
if fresh(c)and x>=c.x-reach and x<=c.x+c.w+reach then bottom=c.y+c.h end

if fresh(slot)and slot.w~=nil and slot.w>0 and x>=slot.x-reach
and x<=slot.x+slot.w+reach then
bottom=math.max(bottom or 0,slot.y+slot.h)
end
if bottom==nil then return nil end
return bottom+hud.MARKER.cap+hud.CLUSTER_MARGIN
end

function hud.feed_push(e,now)
if type(e)~="table"then return false end

if type(e.left)=="string"then e.left=hud.say_buttons(e.left)end

e.born=now or hud.now()

if e.right==nil then
for _,old in ipairs(hud.state.feed)do
if old.right==nil and old.left==e.left and old.icon==e.icon
and e.born-(old.born or 0)>=0 and e.born-(old.firstBorn or old.born or 0)<=hud.FEED_MERGE then
old.count=(old.count or 1)+1
old.firstBorn=old.firstBorn or old.born
old.born=e.born
return true
end
end
end
table.insert(hud.state.feed,1,e)
while#hud.state.feed>hud.FEED_LINES+2 do table.remove(hud.state.feed)end
return true
end

hud.FEED_NAME_ROOM=150

hud.FEED_MERGE=120

hud.FEED_SHARE=0.36

function hud.feed_draw(now,top)
if hud.blocked()then return 0 end
now=now or hud.now()
local y=top or hud.MARGIN
local rowH=30
local plateH=rowH-4
local life=hud.MOTION.fast+hud.MOTION.feed+hud.MOTION.base
local kept,drawn={},0

local sw=hud.screen()
local floor=OF.util.asks(OF.util,"board_floor")
and OF.util.board_floor(hud.MARGIN,hud.MARGIN+sw*hud.FEED_SHARE,y)or nil
for _,e in ipairs(hud.state.feed)do
local age=now-(e.born or now)
if age<life and drawn<hud.FEED_LINES and floor~=nil and y+plateH>floor-4 then
table.insert(kept,e)
elseif age<life and drawn<hud.FEED_LINES then
table.insert(kept,e)
drawn=drawn+1
local k=hud.envelope(age,hud.MOTION.fast,hud.MOTION.feed,hud.MOTION.base)
local slide=(1-hud.ease.out_cubic(age/hud.MOTION.fast))*60

local leftText=e.left
if leftText~=nil and(e.count or 1)>1 then leftText=leftText.." x"..e.count end

local x=hud.MARGIN-slide
e.drawnX=x
local strip=e.mine and"gold"or(e.right==nil and e.leftColour or nil)
OF.edgeend.feed_line(x,y,plateH,e,leftText,strip,k)
y=y+rowH
end
end
hud.state.feed=kept
return drawn
end

function hud.callout_draw(now)
local c=hud.state.callout
if c==nil or hud.blocked()then return false end
now=now or hud.now()
local age=now-c.born
if age>hud.CALLOUT_FRAMES+hud.MOTION.base then
hud.state.callout=nil
return false
end
local sw,sh=hud.screen()
local k=hud.envelope(age,hud.MOTION.fast,hud.CALLOUT_FRAMES,hud.MOTION.base)
local mult=0.7+0.3*hud.ease.out_back(age/hud.MOTION.fast)

local y=sh*0.70
local foot=OF.util.asks(OF.gamemodes,"side_bottom")and OF.gamemodes.side_bottom()or nil
if type(foot)=="number"and foot>y-30 then
y=math.min(foot+30,sh-hud.MARGIN-30)
end

return OF.edgehud.stamp(c.text,c.tone,sw/2,y,k,age)
end

function hud.band_rhythm(titleToken,titleMult,subToken,hasSub,pad,gap)
local _,_,th=hud.cap(titleToken,titleMult,"A")
local _,_,sh=hud.cap(subToken,1,"A")
local h=pad+th+(hasSub and(gap+sh)or 0)+pad
local titleBase=pad+th
local subBase=titleBase+gap+sh
return h,titleBase,subBase
end

function hud.countdown_centre()
local sw,sh=hud.screen()
return sw/2,sh*0.42
end
hud.COUNT_RING=78
hud.COUNT_FLOOR=90

function hud.countdown(n,frac)
if hud.blocked()then return false end

if OF.edgehud~=nil then return OF.edgehud.countdown(n,frac)end
local cx,cy=hud.countdown_centre()
return hud.countdown_at(cx,cy,n,frac,hud.COUNT_RING,1)
end

function hud.countdown_at(cx,cy,n,frac,radius,size)
frac=clamp01(frac or 0)

local edgeend=OF.edgeend
if edgeend~=nil and type(edgeend.on)=="function"and edgeend.on()then
return edgeend.count_ring(cx,cy,n,frac,radius,size or 1)
end
size=size or 1
local land=hud.ease.out_back(frac/0.2)
local mult=(1.6-0.6*land)*size

local fromMult=nil
if frac>0 then
fromMult=(1.6-0.6*hud.ease.out_back(math.max(0,frac-1/30)/0.2))*size
end

local alpha=hud.COUNT_FLOOR
+(255-hud.COUNT_FLOOR)*(1-hud.ease.in_cubic(hud.progress(frac,0.73,0.27)))

local tick=math.max(4,7*math.min(1,radius/78))
for i=0,11 do
local a=-math.pi/2+i*math.pi/6
local lit=(i/12)>=frac
hud.diamond(cx+math.cos(a)*radius,cy+math.sin(a)*radius,
lit and tick or tick*0.7,lit and"gold"or hud.C.mute,alpha*(lit and 1 or 0.5))
end
hud.text_centred(tostring(n),cx,cy,"display","ink",alpha,mult,fromMult)
return true
end

function hud.go(age)
if age==nil or age<0 or age>24 or hud.blocked()then return false end
hud.state.goAt=hud.now()

if OF.edgehud~=nil then return OF.edgehud.go(age)end
local cx,cy=hud.countdown_centre()
local mult=1.3-0.3*hud.ease.out_quint(age/hud.MOTION.fast)
local fromMult=age>0 and(1.3-0.3*hud.ease.out_quint((age-1)/hud.MOTION.fast))or nil
local alpha=255*(1-hud.ease.in_cubic(hud.progress(age,14,10)))
hud.text_centred("GO!",cx,cy,"display","good",alpha,mult,fromMult)
return true
end

hud.RESULT={
win={word="VICTORY",tone="gold"},
loss={word="DEFEAT",tone="bad"},
draw={word="DRAW",tone="info"},
}
hud.RESULT_Y=0.40

function hud.result_band(sub)
local _,sh=hud.screen()
local hasSub=sub~=nil and sub~=""
local h,titleBase,subBase=hud.band_rhythm("display",1,"body",hasSub,22,16)
local cy=sh*hud.RESULT_Y
return cy-h/2,h,titleBase,subBase
end

function hud.result(kind,sub,age,word)
if hud.blocked()then return false end
local look=hud.RESULT[kind]or hud.RESULT.draw
word=word or look.word
age=age or 0

hud.state.result={kind=kind,word=word,sub=sub}
local sw=hud.screen()
local top,bandH,titleBase,subBase=hud.result_band(sub)
local open=hud.ease.out_cubic(age/hud.MOTION.slow)

local openH=bandH*open
local drawTop=top+(bandH-openH)/2
hud.rect(0,drawTop,sw,openH,hud.darken(look.tone,0.78),220)
hud.rect(0,drawTop,sw,2,look.tone,255)
hud.rect(0,drawTop+openH-2,sw,2,look.tone,255)

local settle=hud.ease.out_quint(hud.progress(age,2,hud.MOTION.slow))
local track=26-20*settle
local alpha=255*hud.ease.out_cubic(hud.progress(age,2,hud.MOTION.base))
local util=OF.util
local ascii=util==nil or type(util.hud_face)~="function"or util.hud_face(word)~=nil
if ascii and#word<=14 then
local widths,total={},0
for i=1,#word do
widths[i]=hud.ink_width(string.sub(word,i,i),"display")
if string.sub(word,i,i)==" "then widths[i]=hud.measure(" ","display")end
total=total+widths[i]+(i<#word and track or 0)
end
local x=sw/2-total/2
for i=1,#word do
hud.text_base(string.sub(word,i,i),x,top+titleBase,"display",look.tone,alpha,"left")
x=x+widths[i]+track
end
else
hud.name(word,sw/2,top+titleBase-select(2,hud.cap("display",1,"A")),"display",
look.tone,alpha,"center",sw-hud.MARGIN*4,{key="result-word"})
end
if sub~=nil and sub~=""then
local sk=hud.ease.out_cubic(hud.progress(age,hud.MOTION.base,hud.MOTION.base))
local _,sb=hud.cap("body",1,plain_of(sub))
hud.name(sub,sw/2,top+subBase-sb,"body","ink2",255*sk,"center",
sw-hud.MARGIN*4,{key="result-sub"})
end
return true
end

hud.MVP_W,hud.MVP_H=400,96

function hud.mvp(card,age,opts)
if card==nil or hud.blocked()then return false end
return OF.edgeend.mvp(card,age,opts~=nil and opts.y or nil)
end

local markScreen={x=0,y=0,z=0}
local markWorld={x=0,y=0,z=0}

local lastMark={x=nil,y=nil,size=nil,state=nil}

function hud.last_marker()
return lastMark.x,lastMark.y,lastMark.size
end

local function project(x,y,z)
markWorld.x,markWorld.y,markWorld.z=x,y,z
local util=OF.util
if util==nil or util.world_screen==nil then return nil end
if not util.world_screen(markWorld,markScreen)then return nil end
return markScreen.x,markScreen.y
end

function hud.camera_direction(pos)
local lk=gLakituState
if lk==nil or lk.pos==nil or lk.focus==nil or pos==nil then return nil end

local rx,ry,rz,ux,uy,uz,fx,fy,fz=nil,0,nil,nil,nil,nil,nil,nil,nil
if OF.util~=nil and type(OF.util.camera_axes)=="function"then
rx,ry,rz,ux,uy,uz,fx,fy,fz=OF.util.camera_axes()
end
if rx==nil then
fx,fy,fz=lk.focus.x-lk.pos.x,lk.focus.y-lk.pos.y,lk.focus.z-lk.pos.z
local len=math.sqrt(fx*fx+fy*fy+fz*fz)
if len<0.001 then return nil end
fx,fy,fz=fx/len,fy/len,fz/len
rx,ry,rz=1,0,0
ux,uy,uz=0,1,0
end
local dx,dy,dz=pos.x-lk.pos.x,(pos.y or 0)-lk.pos.y,pos.z-lk.pos.z
local side=dx*rx+dy*ry+dz*rz
local up=dx*ux+dy*uy+dz*uz
local ahead=dx*fx+dy*fy+dz*fz
local util=OF.util
if util~=nil and type(util.mirror_x)=="function"then
local a,b=util.mirror_x(100),util.mirror_x(200)
if type(a)=="number"and type(b)=="number"and b<a then side=-side end
end
local down=-up
if ahead<0 then down=down-ahead end
return side,down,ahead
end

hud.MARKER={
share=0.026,least=14,most=30,cap=22,rim=4,
ax=0.86,ay=0.80,wide=16/9,
enter=0.92,leave=1.0,slide=0.35,
chars=12,
}
hud.MARKER_SCALE={near=15,far=60,min=0.8,max=1.0}

function hud.marker_size()
local _,sh=hud.screen()
local M=hud.MARKER
local base=math.max(M.least,math.min(M.most,(sh or 720)*M.share))
return math.min(base,M.cap-M.rim)
end

function hud.marker_scale(dist)
local s=hud.MARKER_SCALE
if dist==nil then return s.max end
local t=clamp01((dist-s.near)/(s.far-s.near))
t=t*t*(3-2*t)
return s.max-(s.max-s.min)*t
end

function hud.marker_ellipse()
local sw,sh=hud.screen()
local M=hud.MARKER
local halfW=math.min(sw/2,sh*M.wide/2)
return sw/2,sh/2,halfW*M.ax,sh/2*M.ay
end

function hud.marker_label(label)
if type(label)~="string"or label==""then return nil end
local most=hud.MARKER.chars
local function cut_at(n)
if utf8~=nil and utf8.offset~=nil then
local at=utf8.offset(label,n+1)
if at~=nil then return label:sub(1,at-1)end
end
return label:sub(1,n)
end
local n=(utf8~=nil and utf8.len~=nil and utf8.len(label))or#label
if n<=most then return label end
local head=cut_at(most)

local after=cut_at(most+1):sub(#head+1)
if after==" "then return(head:gsub("%s+$",""))end
local lastSpace=head:match("^.*()%s")
if lastSpace~=nil and lastSpace>1 then
return(head:sub(1,lastSpace-1):gsub("[%s%-]+$",""))
end
return head
end

hud.state.marks=hud.state.marks or{}

local function wrap_angle(a)
while a>math.pi do a=a-2*math.pi end
while a<-math.pi do a=a+2*math.pi end
return a
end

function hud.marker_locate(pos,opts)
if pos==nil then return nil end
opts=opts or{}
local cx,cy,ax,ay=hud.marker_ellipse()

local lx,ly,lz=pos.x,(pos.y or 0)+(opts.lift or 0),pos.z
if(opts.lift or 0)~=0 and OF.util~=nil and type(OF.util.lift_point)=="function"then
lx,ly,lz=OF.util.lift_point(pos.x,pos.y or 0,pos.z,opts.lift)
end
local sx,sy=project(lx,ly,lz)
local norm=nil
if sx~=nil then
local ex,ey=(sx-cx)/ax,(sy-cy)/ay
norm=math.sqrt(ex*ex+ey*ey)
end
local st=nil
local now=hud.now()
if opts.id~=nil then
st=hud.state.marks[opts.id]
if st==nil or now-(st.at or-100)>2 then
st={on=nil,phi=nil}
hud.state.marks[opts.id]=st
end
st.at=now
end
local M=hud.MARKER
local inside
if norm==nil then
inside=false
elseif st==nil or st.on==nil then
inside=norm<=1
elseif st.on then
inside=norm<=M.leave
else
inside=norm<=M.enter
end
if inside and sx~=nil then
if st~=nil then st.on,st.phi=true,nil end
return"on",sx,sy,nil,norm
end
local dx,dy
if sx~=nil then
dx,dy=sx-cx,sy-cy
else
local side,down=hud.camera_direction(pos)
dx,dy=side or 0,down or 1
end
if math.abs(dx)<0.001 and math.abs(dy)<0.001 then dy=1 end
local phi=math.atan(dy/ay,dx/ax)
if st~=nil then
if st.phi~=nil then phi=st.phi+wrap_angle(phi-st.phi)*M.slide end
st.on,st.phi=false,phi
end
local px,py=cx+math.cos(phi)*ax,cy+math.sin(phi)*ay
local angle=math.atan(py-cy,px-cx)

local markers=OF.markers
if markers~=nil and type(markers.keep_clear)=="function"then
local sw,sh=hud.screen()
px,py=markers.keep_clear(px,py,sw,sh)
end
return"edge",px,py,angle,norm
end

function hud.marker(pos,glyph,tone,label,opts)
lastMark.x,lastMark.y,lastMark.size,lastMark.state=nil,nil,nil,nil
if pos==nil or hud.blocked()then return nil end
opts=opts or{}

local state,px,py,angle
if type(opts.placed)=="table"then
state,px,py,angle=opts.placed[1],opts.placed[2],opts.placed[3],opts.placed[4]
else
state,px,py,angle=hud.marker_locate(pos,opts)
end
if state==nil or px==nil then return nil end
if state=="edge"and angle==nil then angle=0 end
local sw,sh=hud.screen()
local cy=sh/2
local alpha=opts.alpha or 255
if opts.pulse then alpha=alpha*(160+95*hud.pulse(hud.now(),opts.pulsePeriod or 20))/255 end
if alpha<=1 then return nil end

local dist=nil
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m~=nil and m.pos~=nil then
local dx,dy,dz=pos.x-m.pos.x,(pos.y or 0)-m.pos.y,pos.z-m.pos.z
dist=math.sqrt(dx*dx+dy*dy+dz*dz)/100
end
local k=hud.marker_scale(dist)*(opts.scale or 1)
local base=hud.marker_size()
if type(opts.size)=="number"then base=math.min(opts.size,base)end
local size=base*k

local wordMult=1

if type(opts.avoid)=="table"then
local lift=size+26
for _=1,8 do
local clear=true
for _,at in ipairs(opts.avoid)do
if math.abs(at.x-px)<44 and math.abs(at.y-py)<lift-1 then clear=false end
end
if clear then break end
py=py-lift
end
table.insert(opts.avoid,{x=px,y=py})
end
lastMark.x,lastMark.y,lastMark.size,lastMark.state=px,py,size,state

local word=hud.marker_label(label)
if type(opts.icon)=="table"then

local ic=opts.icon
hud.icon(ic.name or ic.icon or"letter",px,py,size*1.3,tone,alpha,ic)
if ic.ring~=nil and ic.ring>0 then
hud.arc(px,py,size*0.85,ic.ring,2,ic.ringTone or tone,alpha,24)
end
word=nil
else

hud.diamond(px,py,size+hud.MARKER.rim,hud.C.shade,alpha*0.7)
hud.diamond(px,py,size,tone,alpha)
hud.diamond(px,py-size*0.14,size*0.42,hud.lighten(tone,0.45),alpha*0.55)
end

local half=size*0.71
local _,capBase,capH=hud.cap("body",wordMult,"A")

if word~=nil and OF.util.asks(OF.util,"on_a_board")then
local ww=math.min(200,hud.measure(word,"body",wordMult)or 0)
local wy=py-half-6-capH
if state~="on"and py<=cy then wy=py+half+6 end
local x0,x1,y1=px-ww/2,px+ww/2,wy+capH
if OF.util.on_a_board(x0,wy,x1,y1)then word=nil end

local under=hud.cluster_clear(px,ww/2)
if under~=nil and wy<under-hud.MARKER.cap then word=nil end
end
if state=="on"then
if word~=nil then
hud.name(word,px,py-half-5-capBase,
"body",tone,alpha,"center",200,{mult=wordMult,key="mark-"..word})
end
return"on"
end
hud.chevron(px+math.cos(angle)*(half+4),py+math.sin(angle)*(half+4),
angle,8*math.max(0.8,k),3,tone,alpha)

if word~=nil then
local by
if py>cy then by=py-half-6 else by=py+half+6+capH end
hud.name(word,px,by-capBase,"body",tone,alpha,"center",
200,{mult=wordMult,key="edge-"..word})
end
return"edge"
end

hud.GLYPH={"circle","square","down","ring","star","diamond","cross"}

local function glyph_shape(name,cx,cy,s,c,alpha)
local h=s/2
if name=="square"then
hud.rect(cx-h,cy-h,s,s,c,alpha)
elseif name=="diamond"then
hud.diamond(cx,cy,s*0.8,c,alpha)
elseif name=="circle"or name=="ring"then
hud.rect(cx-s*0.4,cy-s*0.4,s*0.8,s*0.8,c,alpha)
hud.diamond(cx,cy,s*0.72,c,alpha)
elseif name=="star"then
hud.diamond(cx,cy,s*0.72,c,alpha)
hud.rect(cx-s*0.3,cy-s*0.3,s*0.6,s*0.6,c,alpha)
hud.rect(cx-s*0.06,cy-h,s*0.12,s,c,alpha)
hud.rect(cx-h,cy-s*0.06,s,s*0.12,c,alpha)
elseif name=="down"then

local rows=math.max(3,math.floor(s*0.8))
for i=0,rows-1 do
local w=s*(1-i/rows)
hud.rect(cx-w/2,cy-rows/2+i,w,1,c,alpha)
end
elseif name=="cross"then
hud.line(cx-h,cy-h,cx+h,cy+h,math.max(2,s*0.22),c,alpha)
hud.line(cx-h,cy+h,cx+h,cy-h,math.max(2,s*0.22),c,alpha)
end
end

function hud.draw_glyph(name,cx,cy,size,tone,alpha)
alpha=alpha or 255
size=size or 10
local known=false
for _,g in ipairs(hud.GLYPH)do if g==name then known=true end end
if not known then return false end
glyph_shape(name,cx,cy,size+2,hud.C.outline,alpha)
glyph_shape(name,cx,cy,size,tone,alpha)
if name=="ring"then
glyph_shape("circle",cx,cy,size*0.45,hud.C.outline,alpha)
end
return true
end

hud.PROMPT={y=0.64,chip=24,gap=10,pad=10,bar=4}

hud.state.prompt=hud.state.prompt or nil

function hud.prompt(action,label,progress,opts)
if action==nil then return nil end
opts=opts or{}
local now=hud.now()
local st=hud.state.prompt
local same=st~=nil and st.action==action and st.label==label
and now-(st.at or-100)<=2
hud.state.prompt={
action=action,label=label,tone=opts.tone or"target",
progress=type(progress)=="number"and clamp01(progress)or nil,
at=now,born=same and st.born or now,alpha=same and st.alpha or 0,
}
return hud.state.prompt
end

function hud.prompt_key(action,set)
local input=OF.input
if input~=nil and type(input.prompt_label)=="function"then
return input.prompt_label(action,set)
end
local entry=hud.ACTIONS[action]
if entry==nil then return tostring(action)end
if set=="kbm"then return hud.move_words(entry)or entry.key or entry.pad end
return entry.padText or entry.pad
end

function hud.draw_prompt()
local st=hud.state.prompt
if st==nil then return false end
local now=hud.now()
local idle=now-(st.at or now)
local M=hud.MOTION
if idle>1 then
st.alpha=(st.alpha or 0)-1/M.base
else
st.alpha=math.min(1,(st.alpha or 0)+1/M.fast)
end
if st.alpha<=0 then hud.state.prompt=nil return false end
if hud.blocked()then return false end
local sw,sh=hud.screen()
local P=hud.PROMPT
local a=255*hud.ease.out_cubic(st.alpha)
local label=type(st.label)=="string"and st.label or""
local chipW=hud.glyph_width(st.action,P.chip)
local textW=hud.measure(label,"body")
local w=chipW+(label~=""and(P.gap+textW)or 0)+P.pad*2
local h=P.chip+P.pad*2+(st.progress~=nil and(P.bar+6)or 0)
local x,y=math.floor(sw/2-w/2),math.floor(sh*P.y)

if OF.util.asks(OF.util,"right_of_boards")then
local right=OF.util.right_of_boards(x,y,x+w,y+h)
if right~=nil then x=math.floor(math.min(right+hud.S.s4,sw-hud.MARGIN-w))end
end
hud.plate(x,y,w,h,{alpha=st.alpha})
hud.glyph(st.action,x+P.pad,y+P.pad,P.chip,a)
if label~=""then
hud.text_mid(label,x+P.pad+chipW+P.gap,y+P.pad+P.chip/2,"body","ink",a,"left")
end
if st.progress~=nil then
local bx,by,bw=x+P.pad,y+P.pad+P.chip+6,w-P.pad*2
hud.rect(bx,by,bw,P.bar,hud.C.shade,a*0.8)
hud.rect(bx,by,bw*st.progress,P.bar,st.tone,a)
end
return true
end

function hud.render_prompt()
if hud.state.prompt==nil then return end
if OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
hud.draw_prompt()
end

hud.METER={h=6,pad=4}

function hud.meter(x,y,w,fraction,tone,opts)
opts=opts or{}
local M=hud.METER
local h=opts.h or M.h
local a=opts.alpha or 255
local k=clamp01(fraction or 0)
local pad=M.pad
local top=y
if opts.label~=nil or opts.figure~=nil then
local _,capBase,capH=hud.cap("caption",1,"A")
if opts.label~=nil then
hud.text_base(opts.label,x,y+capH,"caption","ink",a,"left")
end
if opts.figure~=nil then
hud.text_base(opts.figure,x+w,y+capH,"caption","ink2",a,"right")
end
top=y+capH+4
local _=capBase
end
hud.plate(x-pad,top-pad,w+pad*2,h+pad*2,{alpha=a/255})
hud.rect(x,top,w,h,hud.C.shade,a*0.85)

if type(opts.bands)=="table"then
for _,band in ipairs(opts.bands)do
local b0,b1=clamp01(band[1]or 0),clamp01(band[2]or 0)
if b1>b0 then hud.rect(x+w*b0,top,w*(b1-b0),h,band[3]or"accent",a*0.45)end
end
end
if k>0 then
hud.rect(x,top,w*k,h,tone or"target",a)
hud.rect(x,top,w*k,1,hud.lighten(tone or"target",0.5),a*0.8)
end

if type(opts.marks)=="table"then
for _,mk in ipairs(opts.marks)do
local at=clamp01(mk)
hud.rect(math.floor(x+w*at),top-2,1,h+4,"ink",a*0.9)
end
end
return x-pad,y-pad,w+pad*2,(top-y)+h+pad*2
end

function hud.labelled_bar(x,y,w,share,tone,label,opts)
opts=opts or{}
local _,_,capH=hud.cap("caption",1,"A")
local h=opts.h or 8
return hud.meter(x,y-capH-4,w,share,tone,{h=h,label=label,figure=opts.figure,
alpha=opts.alpha,marks=opts.marks,bands=opts.bands})
end

local OUTLINE={{-1,0},{1,0},{0,-1},{0,1}}
local function outlined_body(shape,x,y,align,face,scale,key,or_,og,ob,r,g,b,a)
local l,rr,_,_,w,h=ink_box(shape,scale,key,face)
local text=OF.util.text
for i=1,4 do
local o=OUTLINE[i]
text(shape,aligned_left(x+o[1],l,rr,align),y+o[2],scale,or_,og,ob,a)
end
text(shape,aligned_left(x,l,rr,align),y,scale,r,g,b,a)
return w,h
end

function hud.outlined(text,x,y,token,c,alpha,align,mult)

local shape=plain_of(text)
if hud.text==stock_text and type(text)=="string"and shape==text and text~=""then
local floored=hud.state.floored or 0
local face,scale,key=face_for(token,shape,mult)
local lifted=(hud.state.floored or 0)-floored

if lifted~=0 then hud.state.floored=(hud.state.floored or 0)+lifted*4 end
local or_,og,ob=hud.colour(hud.C.outline)
local r,g,b=hud.colour(c or"ink")
return OF.util.in_font_call(face,outlined_body,shape,x,y,align,face,scale,key,
or_,og,ob,r,g,b,byte(alpha or 255))
end
for _,o in ipairs(OUTLINE)do
hud.text(shape,x+o[1],y+o[2],token,hud.C.outline,alpha,align,mult)
end
return hud.text(text,x,y,token,c,alpha,align,mult)
end

local runFace,runBack=nil,nil
local runFrom={x=0,y=0,mult=1}

function hud.runs_begin()
if runBack~=nil or djui_hud_set_font==nil then return false end
runBack=FONT_NORMAL
if djui_hud_get_font~=nil then runBack=djui_hud_get_font()end
runFace=nil
return true
end
function hud.runs_end()
if runBack==nil then return end
if runFace~=nil then djui_hud_set_font(runBack)end
runFace,runBack=nil,nil
end

local pullFrom={x=0,y=0,scale=1}
local function run_body(text,x,y,token,face,scale,key,or_,og,ob,r,g,b,a,mult,prevX,prevY,prevMult,pull)
local l,rr,_,_,w,h=ink_box(text,scale,key,face)
local pl,prevScale=nil,nil
if prevX~=nil then
local _
_,prevScale=face_for(token,text,prevMult or mult)
pl=ink_box(text,prevScale,key,face)
end
if pull then
local whole=OF.util.text
for i=1,5 do
local o=OUTLINE[i]
local ox,oy=o and o[1]or 0,o and o[2]or 0
local from=nil
if prevX~=nil then
pullFrom.x,pullFrom.y,pullFrom.scale=(prevX+ox)-pl,prevY+oy,prevScale
from=pullFrom
end
if i<5 then whole(text,(x+ox)-l,y+oy,scale,or_,og,ob,a,from)
else whole(text,x-l,y,scale,r,g,b,a,from)end
end
return w,h
end
local sa=math.floor(a*0.65)
local draw=OF.util.text_checked
for i=1,4 do
local o=OUTLINE[i]
if prevX~=nil then
draw(text,(x+o[1])-l,y+o[2],scale,or_,og,ob,a,sa,(prevX+o[1])-pl,prevY+o[2],prevScale)
else
draw(text,(x+o[1])-l,y+o[2],scale,or_,og,ob,a,sa)
end
end
if prevX~=nil then
draw(text,x-l,y,scale,r,g,b,a,sa,prevX-pl,prevY,prevScale)
else
draw(text,x-l,y,scale,r,g,b,a,sa)
end
return w,h
end

local function channel(v)
if type(v)~="number"then return 255 elseif v<0 then return 0 elseif v>255 then return 255 end
return math.floor(v)
end

function hud.outlined_run(text,x,y,token,r,g,b,alpha,mult,prevX,prevY,prevMult,keep)
local util=OF.util
local or_,og,ob=hud.colour(hud.C.outline)
if text==""then return 0,0 end

local fast=hud.text==stock_text and util.stock_text~=nil and util.text==util.stock_text
and type(util.text_checked)=="function"
local face,scale,key
local pull=false
if fast then
face,scale,key=face_for(token,text,mult)

pull=string.find(text,"'",1,true)~=nil and face~=nil and face==_G["FONT_MENU"]
end
if not fast then
local from=nil
for i=1,4 do
local o=OUTLINE[i]
if prevX~=nil then
runFrom.x,runFrom.y,runFrom.mult=prevX+o[1],prevY+o[2],prevMult or mult
from=runFrom
end
hud.text(text,x+o[1],y+o[2],token,{or_,og,ob},alpha,"left",mult,from)
end
if prevX~=nil then
runFrom.x,runFrom.y,runFrom.mult=prevX,prevY,prevMult or mult
from=runFrom
end
return hud.text(text,x,y,token,{r,g,b},alpha,"left",mult,from)
end
local a=byte(alpha or 255)
or_,og,ob=channel(or_),channel(og),channel(ob)
r,g,b=channel(r or 255),channel(g or 255),channel(b or 255)

local edge=OF.edge
if keep~=true and edge~=nil and edge.legible_rgb~=nil then r,g,b=edge.legible_rgb(r,g,b)end
if runBack~=nil and face~=nil then
if runFace~=face then
djui_hud_set_font(face)
runFace=face
end
return run_body(text,x,y,token,face,scale,key,or_,og,ob,r,g,b,a,mult,prevX,prevY,prevMult,pull)
end
return util.in_font_call(face,run_body,text,x,y,token,face,scale,key,or_,og,ob,r,g,b,a,
mult,prevX,prevY,prevMult,pull)
end

local function card_frame(w,h,age,tone,minX,below,shade)
local sw,sh=hud.screen()
local k=hud.ease.out_cubic((age or 0)/hud.MOTION.base)
w=math.min(w,sw-hud.MARGIN*2)
h=math.min(h,sh-hud.MARGIN*2)
local x=sw/2-w/2

if minX~=nil and x<minX then x=math.min(minX,sw-hud.MARGIN-w)end

local lift=0
if type(below)=="number"and below>0 then
lift=math.min(below/2,math.max(0,sh/2-h/2-hud.MARGIN))
end
local y=sh/2-h/2-lift+(1-k)*16

hud.rect(0,0,sw,sh,hud.C.shade,110*k*(type(shade)=="number"and clamp01(shade)or 1))
hud.plate(x,y,w,h,{alpha=k})
if tone~=nil then hud.rect(x+2,y,w-4,3,tone,255*k)end
return x,y,k,w,h
end
hud.card_frame=card_frame

hud.CARD_PAD=24
hud.CARD_HEAD=38
hud.CARD_CAPTION_SHARE=0.55
local function card_header(x,y,w,title,right,a,titleTone,room)
local base=y+hud.CARD_HEAD
local _,tb=hud.cap("heading",1,tostring(title or""))

local rw=0
if right~=nil and right~=""then
local most=(w-hud.CARD_PAD*2)*hud.CARD_CAPTION_SHARE
rw=math.min(hud.ink_width(plain_of(right),"caption"),most)
local _,cb=hud.cap("caption",1,plain_of(right))
hud.name(right,x+w-hud.CARD_PAD,base-cb,"caption","mute",a,"right",most,
{key="card-caption"})
end
local titleRoom=w-hud.CARD_PAD*2-rw-(rw>0 and hud.S.s4 or 0)
hud.name(title or"",x+hud.CARD_PAD,base-tb,"heading",titleTone or"ink",a,"left",
math.min(room or titleRoom,titleRoom),{key="card-title"})
return base
end
hud.card_header=card_header

function hud.intro_card(card,age)
if card==nil or hud.blocked()then return false end

hud.introAt=hud.now()

local w=620
local room=w-64
local headRoom=card.count~=nil and(room-hud.INTRO_RING*2-16)or room
local _,_,capC=hud.cap("caption",1,"A")
local _,_,capT=hud.cap("title",1,"A")
local _,_,capB=hud.cap("body",1,"A")
local lineStep=capB+9
local objective=hud.wrap(hud.sentence(hud.say_buttons(card.objective)),"body",headRoom,3)
local rules={}
for i,line in ipairs(card.rules or{})do
if i>3 then break end
rules[i]=hud.wrap(hud.sentence(hud.say_buttons(line)),"body",room-18,2)
end
local rulesH=0
for _,lines in ipairs(rules)do rulesH=rulesH+#lines*lineStep+3 end
local hintsH=card.hints~=nil and(hud.HINT_SIZE+20)or 0
local h=26+capC+10+capT+16+math.max(1,#objective)*lineStep
+(rulesH>0 and(12+rulesH)or 0)+hintsH+28
if card.count~=nil then h=math.max(h,32+hud.INTRO_RING*2+32)end

local x,y,k
x,y,k,w,h=card_frame(w,h,age,card.tone or"gold",nil,card.below,card.shade)
local a=255*k
local tx=x+32
local roundBase=y+26+capC
local nameBase=roundBase+10+capT
local _,cb=hud.cap("caption",1,"A")
hud.name(card.round or"NEXT ROUND",tx,roundBase-cb,"caption","mute",a,"left",headRoom,
{key="intro-round"})

local nameText=tostring(card.name or"")
local nameMult=1
local nameW=hud.ink_width(nameText,"title")
if nameW>headRoom and nameW>0 then nameMult=math.max(0.7,headRoom/nameW*0.995)end
local _,nb=hud.cap("title",nameMult,nameText)
hud.name(card.name or"",tx,nameBase-nb,"title","ink",a,"left",headRoom,
{key="intro-name",mult=nameMult})

local ok=hud.ease.out_cubic(hud.progress(age or 0,4,hud.MOTION.base))
local base=nameBase+16+capB
local _,bb=hud.cap("body",1,"A")
for _,line in ipairs(objective)do
hud.text(line,tx,base-bb,"body",card.tone or"gold",a*ok)
base=base+lineStep
end
base=base-lineStep+12+capB
for i,lines in ipairs(rules)do
local rk=hud.ease.out_cubic(hud.progress(age or 0,6+i*3,hud.MOTION.base))
hud.diamond(tx+4,base-capB/2,6,card.tone or"gold",a*rk)
for _,line in ipairs(lines)do
hud.text(line,tx+18,base-bb,"body","ink2",a*rk)
base=base+lineStep
end
base=base+3
end

if card.hints~=nil then
hud.hint_row(card.hints,tx,y+h-28-hud.HINT_SIZE,a)
end
if card.left~=nil then
hud.rect(x+2,y+h-6,(w-4)*clamp01(card.left),3,card.tone or"gold",200*k)
end

if card.count~=nil then
local r=hud.INTRO_RING
hud.countdown_at(x+w-32-r,y+32+r,card.count.n,card.count.frac,r,0.6)
end
hud.state.introAt=hud.now()
hud.state.intro={x=x,y=y,w=w,h=h,ring=card.count~=nil and
{x=x+w-32-hud.INTRO_RING,y=y+32+hud.INTRO_RING,r=hud.INTRO_RING}or nil}
return true
end
hud.INTRO_RING=40

hud.BOARD_W=520

hud.PODIUM={"gold","silver","bronze"}
function hud.scoreboard(rows,opts,age)
if rows==nil or hud.blocked()then return false end

return OF.edgeend.results(rows,opts,age)
end

hud.CARD_ART=hud.CARD_ART or{}
local function card_art(x,y,w,h,card,alpha)
local painter=card.art~=nil and hud.CARD_ART[card.art]or nil
if type(painter)=="function"then
local ok,done=pcall(painter,x,y,w,h,alpha,card)
if ok and done then return true end
end
local tone=card.tone or hud.C.info
hud.rect(x,y,w,h,hud.darken(tone,0.55),alpha)
local util=OF.util

if card.random and util~=nil and type(util.random_painting)=="function"
and util.random_painting(x+(w-h)/2,y,h/64,alpha)then
hud.rect(x,y,w,2,hud.lighten(tone,0.4),alpha)
return true
end
if card.level~=nil and util~=nil and type(util.painting_for_place)=="function"then
local scale=h/64
if util.painting_for_place(card.level,card.area or 1,x+(w-64*scale)/2,y,
scale,alpha)then
hud.rect(x,y,w,2,hud.lighten(tone,0.4),alpha)
return true
end
end
for i=0,2 do
hud.rect(x,y+h*(0.45+i*0.18),w,h*0.18,hud.darken(tone,0.35+i*0.15),
alpha*(0.5+i*0.15))
end
hud.rect(x,y,w,2,hud.lighten(tone,0.4),alpha)
hud.text_centred(string.sub(OF.util.name_safe(card.name or"?"),1,1),x+w*0.5,y+h*0.5,
"display",hud.lighten(tone,0.3),alpha*0.45,math.min(1,h/110))
return false
end
hud.card_art=card_art

local function corner_tag(word,x,y,alpha,tone)
local tw=hud.ink_width(word,"caption")
local _,_,capH=hud.cap("caption",1,"A")
local pw,ph=tw+hud.S.s4,capH+hud.S.s2+2
hud.plate(x-pw,y,pw,ph,{alpha=alpha/255,tint=tone or"gold"})
hud.text_in(word,x-pw,y,pw,ph,"caption",tone or"gold",alpha)
end

hud.TEAM_COL_W=260
hud.TEAM_GAP=16
hud.TEAM_BAND=40
hud.TEAM_LAND={15,39}
function hud.team_board(sides,opts,age)
if type(sides)~="table"or#sides==0 or hud.blocked()then return nil end
return OF.edgeend.team_results(sides,opts,age)
end

function hud.map_cards(cards,opts,age)
if cards==nil or hud.blocked()then return nil end
opts=opts or{}
local count=math.min(#cards,4)
local cw,ch,gap=210,250,18
local w=count*cw+(count-1)*gap+hud.CARD_PAD*2
local h=ch+120
local x,y,k=card_frame(w,h,age,"gold")
local a=255*k
local phase=opts.phase or"vote"
local pk=hud.ease.out_cubic((opts.phaseAge or 0)/hud.MOTION.slow)
local title=opts.title or"VOTE FOR THE NEXT MAP"
if phase=="tie"then title="A TIE - DRAWING ONE"
elseif phase=="reveal"then title="NEXT MAP"end
local clockW=80
local base=card_header(x,y,w,title,nil,a,phase=="vote"and"ink"or"gold",
w-hud.CARD_PAD*2-clockW-hud.S.s4)
if phase=="vote"and opts.secs~=nil then
local late=opts.secs<=5
local _,_,capH=hud.cap("heading",1,"0")
local chipH=30

local chipY=base-capH/2-chipH/2
hud.plate(x+w-hud.CARD_PAD-clockW,chipY,clockW,chipH,
{alpha=k,tint=late and hud.C.warn or nil})
hud.digits_mid(hud.clock(opts.secs),x+w-hud.CARD_PAD-clockW/2,chipY+chipH/2,
"body",late and"warn"or"ink",a,"center")
end
local rects={}
local _,_,capB=hud.cap("body",1,"A")
local _,_,capC=hud.cap("caption",1,"A")
for i=1,count do
local card=cards[i]
local winner=opts.winner==i
local lit=(phase=="vote"and opts.selected==i)or(phase=="tie"and opts.highlight==i)
or(phase=="reveal"and winner)
local ck=hud.ease.out_cubic(hud.progress(age or 0,i*2,hud.MOTION.base))*k
local cx=x+hud.CARD_PAD+(i-1)*(cw+gap)
local cy=y+64-(lit and 8 or 0)+(1-ck)*20
local scale=1
if phase=="reveal"then
if winner then
local centre=x+w/2-cw/2
cx=cx+(centre-cx)*pk
scale=1+0.12*pk
cy=cy-10*pk
else
ck=ck*(1-pk)
end
elseif phase=="tie"and not card.tied then
ck=ck*0.35
end
local sw2,sh2=cw*scale,ch*scale
cx=cx-(sw2-cw)/2
rects[i]={x=cx,y=cy,w=sw2,h=sh2}
if ck>0.01 then
if lit then
local glow=hud.pulse(hud.now(),phase=="tie"and 8 or 40)
hud.rect(cx-3,cy-3,sw2+6,sh2+6,"gold",(140+80*glow)*ck)
end
hud.plate(cx,cy,sw2,sh2,{alpha=ck,lit=lit})
local artH=112*scale
card_art(cx+2,cy+2,sw2-4,artH,card,255*ck)
local inner=sw2-24
local nameBase=cy+2+artH+14+capB
local _,nb=hud.cap("body",1,plain_of(card.name or""))
hud.name(card.name or"",cx+12,nameBase-nb,"body","ink",255*ck,"left",inner,
{key="vote-name"..i})
local _,tb=hud.cap("caption",1,plain_of(card.tags or""))
hud.name(card.tags or"",cx+12,nameBase+10+capC-tb,"caption","mute",255*ck,
"left",inner,{key="vote-tags"..i})

local voters=card.voters or{}
local footMid=cy+sh2-22
local px=cx+16
for v,tone in ipairs(voters)do
local col=(v-1)%8
local row=math.floor((v-1)/8)
hud.diamond(px+col*14,footMid-row*12,8,tone,255*ck)
end
local n=#voters
hud.text_mid(string.format("%.0f vote%s",n,n==1 and""or"s"),cx+sw2-12,
footMid,"caption","ink2",255*ck,"right")
if opts.mine==i and phase~="reveal"then
corner_tag("YOUR PICK",cx+sw2-8,cy+8,255*ck,"gold")
end
end
end
return rects
end

hud.GRID={cw=176,ch=150,art=92,gap=14,cols=5}

function hud.map_grid_layout(count)
local sw,sh=hud.screen()
local g=hud.GRID
local cols=math.max(1,math.min(g.cols,count,
math.floor((sw-hud.MARGIN*2-hud.CARD_PAD*2+g.gap)/(g.cw+g.gap))))
local rowsFit=math.max(1,math.floor((sh-hud.MARGIN*2-96+g.gap)/(g.ch+g.gap)))
local rows=math.max(1,math.min(rowsFit,math.ceil(count/cols)))
local w=cols*g.cw+(cols-1)*g.gap+hud.CARD_PAD*2
local h=72+rows*(g.ch+g.gap)-g.gap+30
return{cols=cols,rows=rows,w=w,h=h,totalRows=math.ceil(count/cols)}
end

function hud.map_grid(cards,opts,age)
if cards==nil or#cards==0 or hud.blocked()then return nil,0 end
opts=opts or{}
local g=hud.GRID
local L=hud.map_grid_layout(#cards)
local x,y,k,w,h=card_frame(L.w,L.h,age,"gold")
local a=255*k
local sel=math.max(1,math.min(#cards,opts.selected or 1))
local selRow=math.floor((sel-1)/L.cols)
local first=opts.first or 0
if selRow<first then first=selRow end
if selRow>=first+L.rows then first=selRow-L.rows+1 end
first=math.max(0,math.min(first,L.totalRows-L.rows))
card_header(x,y,w,opts.title or"PICK THE MAP",
string.format("%.0f MAPS",#cards),a)
local rects={}
local _,_,capB=hud.cap("rowSmall",1,"A")
local _,_,capC=hud.cap("caption",1,"A")
for r=0,L.rows-1 do
for c=0,L.cols-1 do
local i=(first+r)*L.cols+c+1
local card=cards[i]
if card~=nil then
local lit=i==sel
local ck=hud.ease.out_cubic(hud.progress(age or 0,r*L.cols+c,hud.MOTION.base))*k
local cx=x+hud.CARD_PAD+c*(g.cw+g.gap)
local cy=y+60+r*(g.ch+g.gap)-(lit and 4 or 0)
rects[i]={x=cx,y=cy,w=g.cw,h=g.ch}
if lit then
local glow=hud.pulse(hud.now(),40)
hud.rect(cx-3,cy-3,g.cw+6,g.ch+6,"gold",(140+80*glow)*ck)
end
hud.plate(cx,cy,g.cw,g.ch,{alpha=ck,lit=lit})
card_art(cx+2,cy+2,g.cw-4,g.art,card,255*ck)
local nameBase=cy+2+g.art+10+capB
local _,nb=hud.cap("rowSmall",1,plain_of(card.name or""))
hud.name(card.name or"",cx+10,nameBase-nb,"rowSmall",lit and"ink"or"ink2",
255*ck,"left",g.cw-20,{key="grid"..i})
if card.tags~=nil then
local _,tb=hud.cap("caption",1,plain_of(card.tags))
hud.name(card.tags,cx+10,nameBase+8+capC-tb,"caption","mute",
255*ck,"left",g.cw-20,{key="grid-tags"..i})
end
if opts.mine==i then corner_tag(opts.mineWord or"PICKED",cx+g.cw-6,cy+6,255*ck,"gold")end
end
end
end

if L.totalRows>L.rows then
local barX=x+w-10
local barY=y+60
local barH=L.rows*(g.ch+g.gap)-g.gap
hud.rect(barX,barY,3,barH,hud.C.plate,200*k)
hud.rect(barX,barY+barH*first/L.totalRows,3,barH*L.rows/L.totalRows,"gold",255*k)
end
if opts.sub~=nil then
hud.text_base(opts.sub,x+hud.CARD_PAD,y+h-12,"caption","mute",a)
end
return rects,first
end

function hud.roulette(tied,winner,age,frames)
if type(tied)~="table"or#tied==0 then return winner end
if(age or 0)>=(frames or 60)*0.66 then return winner end
local step=math.floor((-5+math.sqrt(25+8*math.max(0,age or 0)))/2)
return tied[(step%#tied)+1]
end

function hud.stocks(x,y,lives,most,tone)
for i=1,most or 0 do
local px=x+(i-1)*9
if i<=(lives or 0)then
hud.diamond(px+3,y+3,6,tone or"good",255)
else
hud.diamond(px+3,y+3,6,hud.C.mute,90)
end
end
return(most or 0)*9
end

function hud.ordinal(n)
n=math.floor(n or 0)
local tens=n%100
local suffix="TH"
if tens<11 or tens>13 then
local last=n%10
if last==1 then suffix="ST"elseif last==2 then suffix="ND"
elseif last==3 then suffix="RD"end
end
return tostring(n)..suffix
end

function hud.role_badge_height()
local _,_,capH=hud.cap("body",1,"A")
return capH+hud.S.s2*2
end
function hud.role_badge(word,tone,y)
if word==nil or hud.blocked()then return 0 end
local tw=hud.ink_width(word,"body")
local pw,ph=tw+hud.S.s3*2+3,hud.role_badge_height()
y=y or hud.MARGIN
hud.plate(hud.MARGIN,y,pw,ph,{strip=tone})
hud.text_in(word,hud.MARGIN+3,y,pw-3,ph,"body",tone,255)
return pw
end

function hud.split_tone(delta,segment,bestSegment)
if segment~=nil and bestSegment~=nil and segment<bestSegment then return"best"end
if delta==nil then return"ink2"end
if delta<0 then return"good"end
return"bad"
end

function hud.punch(age,peak,up,hold,settle)
if age==nil or age<0 then return 1 end
up,hold,settle=up or 2,hold or 2,settle or 4
local rise=(peak or 1.15)-1
if rise==0 then return 1 end
if age<up then return 1+rise*hud.ease.out_cubic(age/math.max(1,up))end
if age<up+hold then return 1+rise end
local t=(age-up-hold)/math.max(1,settle)
if t>=1 then return 1 end
return 1+rise*(1-hud.ease.out_cubic(t))
end

function hud.pop(key,value,now,peak)
now=now or hud.now()
hud.state.pops=hud.state.pops or{}
local p=hud.state.pops[key]
if p==nil then
hud.state.pops[key]={value=value,at=nil}
return 1,nil
end
if p.value~=value then p.value,p.at=value,now end
if p.at==nil then return 1,nil end
local age=now-p.at
local dur=hud.MOTION.pop
if age<0 or age>=dur then return 1,age end
local rise=(peak or 1.3)-1

local t=age/dur
if t<0.33 then return 1+rise*hud.ease.out_cubic(t/0.33),age end
return 1+rise*(1-hud.ease.out_back((t-0.33)/0.67)),age
end

function hud.roll(key,value,now)
if type(value)~="number"then return value,1 end
now=now or hud.now()
hud.state.rolls=hud.state.rolls or{}
local r=hud.state.rolls[key]
if r==nil then
hud.state.rolls[key]={from=value,to=value,at=now,dur=0}
return value,1
end
if r.to~=value then
local shown=hud.roll_value(r,now)
local R=hud.MOTION.roll
local dur=math.min(R.most,R.least+R.per*math.abs(value-shown))
r.from,r.to,r.at,r.dur=shown,value,now,dur
end
local shown=hud.roll_value(r,now)
local pop=1
if r.dur>0 then pop=hud.punch(now-r.at-r.dur,1.2,2,2,4)end
return shown,pop
end

function hud.roll_value(r,now)
if r.dur<=0 or now-r.at>=r.dur then return r.to end
local k=hud.ease.out_cubic((now-r.at)/r.dur)
local v=r.from+(r.to-r.from)*k
if math.floor(r.to)==r.to and math.floor(r.from)==r.from then
if r.to>=r.from then v=math.floor(v)else v=math.ceil(v)end
end
return v
end

hud.ICONS={"star","coin","key","grand","tag","flag","bomb","pip","letter","heart","balloon"}

function hud.icon_texture(name)
local globals=_G["gTextures"]
if globals==nil then return nil end
local ok,info=pcall(function()return globals[name]end)
if ok then return info end
return nil
end

hud.ICON_ART={
bomb={rom={"bobomb_seg8_texture_0801DA60","bobomb_seg8_texture_0801EA60"},own="of_hud_bomb",
fuse="of_hud_fuse",fuseBox={0.5,-0.24,0.42},
spark="of_hud_spark",sparkAt={rom={0.605,-0.114,0.4},own={0.73,0.1,0.5}}},
key={rom={"bowser_key_left_texture","bowser_key_right_texture"},own="of_hud_key",
ownEmpty="of_hud_key_empty",scale=1.15},
grand={own="of_hud_star",ownEmpty="of_hud_star_empty",glow="of_hud_glow"},
star={ownEmpty="of_hud_star_empty"},
tag={own="of_hud_tag",ownEmpty="of_hud_tag_empty",tint=true},

heart={own="of_hud_heart",ownEmpty="of_hud_heart_empty",tint=true},
balloon={own="of_hud_balloon",ownEmpty="of_hud_balloon_empty",tint=true},
}

hud.ICON_PICTURES={
"of_hud_bomb","of_hud_bomb_s",
"of_hud_fuse","of_hud_fuse_s",
"of_hud_spark","of_hud_spark_s",
"of_hud_key","of_hud_key_s",
"of_hud_key_empty","of_hud_key_empty_s",
"of_hud_star","of_hud_star_s",
"of_hud_star_empty","of_hud_star_empty_s",
"of_hud_glow","of_hud_glow_s",
"of_hud_tag","of_hud_tag_s",
"of_hud_tag_empty","of_hud_tag_empty_s",
"of_hud_heart","of_hud_heart_s",
"of_hud_heart_empty","of_hud_heart_empty_s",
"of_hud_balloon","of_hud_balloon_s",
"of_hud_balloon_empty","of_hud_balloon_empty_s",

"of_hud_print","of_hud_print_s",
}

hud.SLIDE_MOST=160
hud.slides={}
local slideCount=0
function hud.slid(key,x,y,scale)
local now=get_global_timer~=nil and get_global_timer()or 0
local held=hud.slides[key]
local prev=nil
if held~=nil and held.at==now-1
and math.abs(held.x-x)<=hud.SLIDE_MOST and math.abs(held.y-y)<=hud.SLIDE_MOST then
prev={x=held.x,y=held.y,scale=held.scale}
end
if held==nil then
if slideCount>=512 then hud.slides,slideCount={},0 end
held={}
hud.slides[key]=held
slideCount=slideCount+1
end
if held.at~=now then held.x,held.y,held.scale,held.at=x,y,scale or 1,now end
return prev
end
function hud.texture(info,x,y,sw,sh,prev)
if info==nil then return false end
local interp=rawget(_G,"djui_hud_render_texture_interpolated")
if prev~=nil and type(interp)=="function"then
interp(info,prev.x,prev.y,sw*(prev.k or 1),sh*(prev.k or 1),x,y,sw,sh)
return true
end
djui_hud_render_texture(info,x,y,sw,sh)
return true
end

hud.ICON_SMALL=28

hud.artCache={}
function hud.art(name)
if name==nil then return nil end
local artInfo=hud.artCache
local info=artInfo[name]
if info==nil then
info=false
if type(get_texture_info)=="function"then
local ok,got=pcall(get_texture_info,name)
if ok and type(got)=="table"then info=got end
end
artInfo[name]=info
end
return info or nil
end

function hud.own_art(base,size)
if base==nil then return nil end
if(size or 64)<hud.ICON_SMALL then return hud.art(base.."_s")or hud.art(base)end
return hud.art(base)or hud.art(base.."_s")
end

local function draw_art(info,x,y,w,h,r,g,b,a)
local restore=djui_hud_get_filter~=nil and djui_hud_get_filter()or nil
if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
djui_hud_set_color(byte(r),byte(g),byte(b),byte(a))
djui_hud_render_texture(info,x,y,w/(info.width or 64),h/(info.height or 64))
if djui_hud_set_filter~=nil and restore~=nil then djui_hud_set_filter(restore)end
end

hud.SCOPE_ART="of_hud_scope"
function hud.scope_mask(cx,cy,r,c,alpha)
local sw,sh=hud.screen()
c=c or"shade"
alpha=alpha or 235
hud.rect(0,0,sw,cy-r,c,alpha)
hud.rect(0,cy+r,sw,sh-cy-r,c,alpha)
hud.rect(0,cy-r,cx-r,2*r,c,alpha)
hud.rect(cx+r,cy-r,sw-cx-r,2*r,c,alpha)
local info=hud.art(hud.SCOPE_ART)
if info~=nil then
local red,green,blue=hud.colour(c)
draw_art(info,cx-r,cy-r,2*r,2*r,red,green,blue,alpha)
return true
end
local step=2
for y=cy-r,cy+r-step,step do
local mid=(y+step/2-cy)/r
local half=math.sqrt(math.max(0,1-mid*mid))*r
hud.rect(cx-r,y,r-half,step,c,alpha)
hud.rect(cx+half,y,r-half,step,c,alpha)
end
return false
end

local function draw_halves(names,cx,cy,size,r,g,b,a)
local left,right=hud.art(names[1]),hud.art(names[2])
if left==nil or right==nil then return false end
local h=size
local w=size*((left.width or 32)/(left.height or 64))
draw_art(left,cx-w,cy-h/2,w,h,r,g,b,a)
draw_art(right,cx,cy-h/2,w,h,r,g,b,a)
return true
end

local function draw_icon_art(name,cx,cy,size,tone,alpha,empty)
local art=hud.ICON_ART[name]
if art==nil then return nil end
size=size*(art.scale or 1)
local h=size/2
if name=="grand"and not empty then
local glow=hud.own_art(art.glow,size*1.8)
if glow~=nil then
local gr,gg,gb=hud.colour("gold")
draw_art(glow,cx-size*0.9,cy-size*0.9,size*1.8,size*1.8,gr,gg,gb,alpha*0.9)
end
local star=hud.icon_texture("star")
if star~=nil then
local w=star.width or 16
djui_hud_set_color(255,255,255,byte(alpha))
djui_hud_render_texture(star,cx-h,cy-h,size/w,size/w)
return"rom"
end
end
if art.rom~=nil and not empty then
if draw_halves(art.rom,cx,cy,size,255,255,255,alpha)then
local fuse=art.fuse~=nil and hud.own_art(art.fuse,size*art.fuseBox[3])or nil
if fuse~=nil then
local f=art.fuseBox
draw_art(fuse,cx-h+(f[1]-f[3]/2)*size,cy-h+f[2]*size,f[3]*size,f[3]*size,
255,255,255,alpha)
end
return"rom"
end
elseif art.rom~=nil and empty and art.ownEmpty==nil then
local r,g,b=hud.colour(hud.C.mute)
if draw_halves(art.rom,cx,cy,size,r,g,b,alpha*0.6)then return"rom"end
end
local own=hud.own_art(empty and art.ownEmpty or art.own,size)
if own==nil then return nil end
local r,g,b=255,255,255
if art.tint then r,g,b=hud.colour(empty and hud.C.mute or tone)end
draw_art(own,cx-h,cy-h,size,size,r,g,b,alpha*(empty and 0.9 or 1))
return"own"
end

local function bomb_spark(source,cx,cy,size,tone,alpha)
local art=hud.ICON_ART.bomb
local at=art.sparkAt[source]or art.sparkAt.own
local s=size*at[3]
local spark=hud.own_art(art.spark,s)
if spark==nil then return end
if tone==nil or tone=="ink"or tone==hud.C.ink then tone="warn"end
local r,g,b=hud.colour(tone)
draw_art(spark,cx-size/2+at[1]*size-s/2,cy-size/2+at[2]*size-s/2,s,s,r,g,b,alpha)
end

function hud.icon(name,cx,cy,size,tone,alpha,opts)
opts=opts or{}
alpha=alpha or 255
size=size or 18
tone=tone or"ink"
local h=size/2
if name=="key"or name=="grand"or name=="tag"or name=="bomb"or name=="heart"or name=="balloon"
or(name=="star"and opts.empty)then
local source=draw_icon_art(name,cx,cy,size,tone,alpha,opts.empty)
if source~=nil then
if name=="bomb"then bomb_spark(source,cx,cy,size,tone,alpha)end
hud.state.iconArt=hud.state.iconArt or{}
hud.state.iconArt[name]=source
return true
end
hud.state.iconArt=hud.state.iconArt or{}
hud.state.iconArt[name]="shape"
end
if opts.empty then
alpha=alpha*0.45
tone=hud.C.mute
end
if name=="grand"then name="star"end
if name=="tag"then name="pip"end
if name=="star"or name=="coin"then
local info=hud.icon_texture(name)
if info~=nil then
local w=info.width or 16
local r,g,b=hud.colour(opts.empty and hud.C.mute or"ink")
djui_hud_set_color(byte(r),byte(g),byte(b),byte(alpha))
djui_hud_render_texture(info,cx-h,cy-h,size/w,size/w)
return true
end
if name=="star"then return hud.draw_glyph("star",cx,cy,size,tone or"target",alpha)end
hud.draw_glyph("circle",cx,cy,size*0.9,tone or"target",alpha)
hud.rect(cx-size*0.08,cy-size*0.28,size*0.16,size*0.56,hud.C.outline,alpha*0.6)
return true
elseif name=="key"then

hud.draw_glyph("ring",cx-size*0.22,cy-size*0.18,size*0.5,tone,alpha)
hud.line(cx-size*0.05,cy,cx+h,cy+h*0.9,math.max(2,size*0.14),tone,alpha)
hud.rect(cx+size*0.2,cy+size*0.22,size*0.12,size*0.2,tone,alpha)
hud.rect(cx+size*0.34,cy+size*0.32,size*0.12,size*0.16,tone,alpha)
return true
elseif name=="flag"then
hud.rect(cx-h*0.7,cy-h,math.max(2,size*0.1),size,hud.C.ink2,alpha)
hud.rect(cx-h*0.7+2,cy-h,size*0.62,size*0.42,tone,alpha)
return true
elseif name=="bomb"then
hud.draw_glyph("circle",cx,cy+size*0.06,size*0.82,tone,alpha)
hud.line(cx+size*0.12,cy-size*0.3,cx+size*0.3,cy-h,2,hud.C.warn,alpha)
return true
elseif name=="pip"then
return hud.draw_glyph("circle",cx,cy,size*0.5,tone,alpha)
elseif name=="heart"or name=="balloon"then

hud.draw_glyph("circle",cx-size*0.18,cy-size*0.1,size*0.5,tone,alpha)
hud.draw_glyph("circle",cx+size*0.18,cy-size*0.1,size*0.5,tone,alpha)
hud.diamond(cx,cy+size*0.12,size*0.62,tone,alpha)
return true
elseif name=="letter"then

local fill=opts.fill or hud.C.out
local shape=type(opts.fill)=="string"and hud.TEAM_GLYPH[opts.fill]or"circle"
hud.draw_glyph(shape,cx,cy,size,fill,alpha)
if opts.text~=nil then
hud.text_centred(opts.text,cx,cy,"body",hud.letter_ink(fill),alpha)
end
return true
end
return hud.draw_glyph(name,cx,cy,size,tone,alpha)
end

local letterInk={}
function hud.letter_ink(fill)
local kept=type(fill)=="string"and letterInk[fill]or nil
if kept~=nil then return kept end
local ink="ink"
local E=OF.edge
if E~=nil and type(E.readable)=="function"and E.INK~=nil and E.PAPER~=nil then
local r,g,b=hud.colour(fill)
if E.readable(E.PAPER,{r,g,b})==E.INK then ink=E.INK end
end
if type(fill)=="string"then letterInk[fill]=ink end
return ink
end

hud.ICON_ROW={size=26,gap=8,countGap=4,ref=1080/2}

function hud.icon_size()

local _,_,capH=hud.cap("heading",1,"A")
return math.max(14,math.floor(capH*1.25+0.5))
end

local function item_text(item)
if item.count~=nil then return tostring(item.count)end
if item.icon=="letter"then return nil end
return item.text
end

local function count_width(t,opts)
if opts.digits then return hud.digits_width(t,opts.digits)end
return hud.ink_width(t,"body")
end

hud.ICON_ROW_DIVIDER={w=1,gap=10,share=0.62,alpha=0.22}

function hud.icon_row_width(items,opts)
opts=opts or{}
local size=opts.size or hud.icon_size()
local I=hud.ICON_ROW
local D=hud.ICON_ROW_DIVIDER
local w=0
for i,item in ipairs(items or{})do
if item.divider then
w=w+D.w+2*D.gap
else
w=w+size
local t=item_text(item)
if t~=nil and t~=""then w=w+I.countGap+count_width(t,opts)end
local nxt=items[i+1]
if nxt~=nil and not nxt.divider then w=w+(item.gap or I.gap)end
end
end
return w,size
end

local iconRowOpts={}
function hud.icon_row(items,cx,y,opts)
if type(items)~="table"or#items==0 or hud.blocked()then return 0,0 end
opts=opts or{}
local now=opts.now or hud.now()
local alpha=opts.alpha or 255
local w,size=hud.icon_row_width(items,opts)
local x=cx-w/2
local I=hud.ICON_ROW
local D=hud.ICON_ROW_DIVIDER
local key=opts.key or"row"
hud.state.iconPops=0
for i,item in ipairs(items)do
if item.divider then
x=x+D.gap
local dh=size*D.share
hud.rect(math.floor(x+0.5),y-dh/2,D.w,dh,hud.C.ink,alpha*D.alpha)
x=x+D.w+D.gap
else
local t=item_text(item)
local sig=tostring(item.count).."|"..tostring(item.fill).."|"..tostring(item.empty)
.."|"..tostring(item.ring and math.floor(item.ring*4)or"")
.."|"..tostring(item.text)
local mult,popAge=hud.pop(key..":"..i,sig,now)
if popAge~=nil and popAge==0 then hud.state.iconPops=hud.state.iconPops+1 end
local a=alpha*(item.dim and 0.55 or 1)
if item.blink then
a=a*(0.45+0.55*hud.pulse(now,60))
end
local icx=x+size/2
local s=size*mult
local fill=item.fill
if type(fill)=="string"and hud.C[fill]==nil then fill=nil end

local io=iconRowOpts
io.text=item.letter or(item.icon=="letter"and item.text or nil)
io.fill,io.empty=fill,item.empty
hud.icon(item.icon or"pip",icx,y,item.icon=="letter"and s or s*0.86,
item.tone or fill or"ink",a,io)
if item.ring~=nil and item.ring>0 then
hud.arc(icx,y,size*0.62,item.ring,2,item.ringTone or"ink",a,24)
end
x=x+size
if t~=nil and t~=""then
x=x+I.countGap
local tw=count_width(t,opts)
if opts.digits then
hud.digits_mid(t,x,y,opts.digits,item.countTone or"ink",a,"left",mult)
else
hud.text_mid(t,x,y,"body",item.countTone or"ink",a,"left",mult)
end
x=x+tw
end
local nxt=items[i+1]
if nxt~=nil and not nxt.divider then x=x+(item.gap or I.gap)end
end
end
return w,size
end

hud.STATE_LINE={padX=12,padY=6,strip=3,most=32,meterH=2,room=0.42}

local function line_room(sw)
return math.floor((sw or hud.screen())*hud.STATE_LINE.room)
end
hud.state_line_room=line_room

hud.STATE_LINE_LEAST=0.6
function hud.state_line(id,text,opts)
if id==nil then return false end
local D=hud.state.lineDecl
local at=hud.now()
if D==nil or D.drawn or D.at~=at then
D={drawn=false,at=at}
hud.state.lineDecl=D
end
if#D>=hud.STATE_LINE.most then return false end
opts=opts or{}
D[#D+1]={id=id,text=text,prio=opts.prio or 50,tone=opts.tone,
figure=opts.figure,urgent=opts.urgent==true,colour=opts.colour==true,
icons=opts.icons,iconOpts=opts.iconOpts,
meter=type(opts.meter)=="number"and clamp01(opts.meter)or nil}
return true
end

local function line_take(entry,now)
return{id=entry.id,text=entry.text,prio=entry.prio,tone=entry.tone,
figure=entry.figure,urgent=entry.urgent,colour=entry.colour,icons=entry.icons,
iconOpts=entry.iconOpts,meter=entry.meter,since=now}
end

function hud.state_line_resolve(now)
now=now or hud.now()
local D=hud.state.lineDecl or{drawn=true}

local list=(D.drawn or(D.at~=nil and D.at~=hud.now()))and{}or D
D.drawn=true

local seen=hud.state.lineSeen or{}
local nextSeen={}
local best,cur=nil,nil
local S=hud.state.line
for _,e in ipairs(list)do
nextSeen[e.id]=seen[e.id]or now
if S~=nil and e.id==S.id then cur=e end
if best==nil or e.prio>best.prio
or(e.prio==best.prio and nextSeen[e.id]>nextSeen[best.id])then
best=e
end
end
hud.state.lineSeen=nextSeen
local M=hud.MOTION.state
if S==nil then
if best~=nil then hud.state.line=line_take(best,now)end
elseif cur==nil then

hud.state.lineGhost={entry=S,at=now}
hud.state.line=best~=nil and line_take(best,now)or nil
if hud.state.line~=nil then hud.state.line.wordsAt=now+M.exit end
elseif best~=nil and best.id~=S.id
and(best.prio>cur.prio
or(best.prio==cur.prio and now-S.since>=M.minHold))then
hud.state.lineGhost={entry=S,at=now}
hud.state.line=line_take(best,now)
hud.state.line.wordsAt=now+M.exit
else

S.text,S.prio,S.tone,S.figure=cur.text,cur.prio,cur.tone,cur.figure
S.urgent,S.colour,S.icons,S.meter=cur.urgent,cur.colour,cur.icons,cur.meter
S.iconOpts=cur.iconOpts
end
return hud.state.line
end

local function line_words(e,now,rolled)
local fig=e.figure
if fig~=nil and rolled then fig=hud.roll("state:"..e.id,fig,now)end
if e.text==nil or e.text==""then return fig~=nil and tostring(fig)or""end
local text=hud.say_buttons(e.text)
if fig==nil then return text end
return text.." "..tostring(fig)
end

local function line_width(e,now)
local L=hud.STATE_LINE
local inner
if e.icons~=nil then
inner=hud.icon_row_width(e.icons,e.iconOpts)
else
inner=math.min(hud.ink_width(line_words(e,now,false),"heading"),line_room())
end
return L.strip+L.padX*2+inner
end

function hud.state_line_height()
local L=hud.STATE_LINE
local _,_,capH=hud.cap("heading",1,"A")
return math.floor(capH+L.padY*2+0.5)
end

hud.COLOUR_CODE=string.char(92).."#"
function hud.state_line_draw(y,now)
now=now or hud.now()
local S=hud.state_line_resolve(now)
hud.state.lineFrame={plates=0,id=S and S.id or nil}

local slot=hud.state.lineSlot or{}
hud.state.lineSlot=slot
slot.y,slot.h,slot.at,slot.x,slot.w=y,hud.state_line_height(),now,nil,0
if hud.blocked()then return y end
local G=hud.state.lineGhost
local M=hud.MOTION.state
local outDur=M.exit
local inDur=M.enter
if G~=nil and now-G.at>=outDur then
G=nil
hud.state.lineGhost=nil
end
if S==nil and G==nil then return y end
local sw=hud.screen()
local h=hud.state_line_height()
if(S~=nil and S.icons~=nil)or(G~=nil and G.entry.icons~=nil)then
h=math.max(h,hud.icon_size()+8)
end
hud.state.lineSlot.h=h
local L=hud.STATE_LINE

local inK=S~=nil and hud.ease.out_cubic(hud.progress(now-S.since,0,inDur))or 0
local outK=G~=nil and(1-hud.ease.in_cubic(hud.progress(now-G.at,0,outDur)))or 0
local w
if S~=nil and G~=nil then
w=line_width(G.entry,now)+(line_width(S,now)-line_width(G.entry,now))*inK
elseif S~=nil then
w=line_width(S,now)
else
w=line_width(G.entry,now)
end
local plateK=S~=nil and math.max(inK,G~=nil and 1 or 0)or outK
if S~=nil and G==nil then plateK=inK end
local tone=(S~=nil and S.tone)or(G~=nil and G.entry.tone)or"accent"
local x=sw/2-w/2
local breath=1
if S~=nil and S.urgent then breath=0.75+0.25*hud.pulse(now,45)end

OF.edgehud.tag(x,y,w,h,tone,plateK*breath)
hud.state.lineFrame.plates=1
hud.state.lineSlot.x,hud.state.lineSlot.w=x,w
local mid=y+h/2
local function words(e,k,drop)
if k<=0 then return end
local a=255*k*(e.urgent and breath or 1)
local ink=e.colour and(e.tone or"ink")or"ink"
if e.icons~=nil then
local rowOpts=e.iconOpts or{}
hud.icon_row(e.icons,sw/2+L.strip/2,mid+drop,{key="state:"..e.id,
alpha=a,now=now,digits=rowOpts.digits,size=rowOpts.size})
else
local text=line_words(e,now,true)
local _,pop=1,1
if e.figure~=nil then _,pop=hud.roll("state:"..e.id,e.figure,now)end
local room=line_room(sw)
local wide=hud.ink_width(text,"heading")

local fitK=wide>0 and room/wide or 1
if wide>room and fitK>=hud.STATE_LINE_LEAST
and not string.find(text,hud.COLOUR_CODE,1,true)then
hud.text_mid(text,sw/2+L.strip/2,mid+drop,"heading",ink,a,"center",
fitK*(pop~=1 and(1+(pop-1)*0.5)or 1))
elseif wide>room then
hud.name_mid(text,sw/2+L.strip/2,mid+drop,"heading",ink,a,"center",
room,{key="state:"..e.id})
else
hud.text_mid(text,sw/2+L.strip/2,mid+drop,"heading",ink,a,"center",
pop~=1 and(1+(pop-1)*0.5)or nil)
end
end

if e.meter~=nil then
local mx,mw=x+L.strip+L.padX,w-L.strip-L.padX*2
local my=y+h-L.meterH-2
if mw>0 then
hud.rect(mx,my,mw,L.meterH,hud.C.shade,a*0.85)
if e.meter>0 then hud.rect(mx,my,mw*e.meter,L.meterH,e.tone or"accent",a)end
end
end
end

if G~=nil then words(G.entry,outK,0)end
if S~=nil and G==nil then
local wordsK=inK
if S.wordsAt~=nil then
wordsK=hud.ease.out_cubic(hud.progress(now-S.wordsAt,0,inDur))
end
words(S,wordsK,(1-wordsK)*4)
end

if hud.state.line~=nil then hud.state.line.drawnAt=S~=nil and now or nil end
return y+h
end

hud.BANNER={
out={look="plate",prio=70,tone="bad",sound="out",you=true,word="OUT"},
eliminated={look="plate",prio=30,tone="warn",wordTone="ink",sound="last"},
sideswitch={look="band",prio=80,tone="info",sound="sideswitch",word="SIDE SWITCH"},
point={look="plate",prio=50,tone="good",sound="score",them="them",word="POINT"},
lead={look="plate",prio=55,tone="accent",sound="lead",them="them"},
matchpoint={look="band",prio=80,tone="accent",sound="matchpoint",word="MATCH POINT"},
overtime={look="band",prio=80,tone="warn",sound="overtime",word="OVERTIME"},
finish={look="band",prio=100,tone="ink",sound=nil,word="FINISH!",punch=true,
enter=8,hold=26},
win={look="band",prio=100,tone="target",sound="win",word="VICTORY"},
lose={look="band",prio=100,tone="bad",sound="loss",word="DEFEAT"},
draw={look="band",prio=100,tone="info",sound="draw",word="DRAW"},
roundend={look="band",prio=100,tone="ink2",sound="notice",word="ROUND OVER"},
roundstate={look="band",prio=80,tone="warn",sound="notice"},
objective={look="plate",prio=50,tone="target",sound="notice",us="objective",
them="alarm"},
role={look="plate",prio=70,tone="target",sound="role",you=true},

call={look="call",prio=75,tone="ink",sound=nil,loud="notice",enter=4,exit=4,hold=60},
medal={look="medal",prio=40,tone="good",sound="medal"},

timecall={look="plate",prio=30,tone="warn",sound="notice",hold=45},

round={look="band",prio=80,tone="ink",sound="notice",word="ROUND"},
}

hud.BANNER.loss=hud.BANNER.lose

hud.BANNER_CEREMONY={finish=true,win=true,lose=true,loss=true,draw=true,roundend=true}
hud.BANNER_Y={plate=0.30,band=0.40,call=0.30}

hud.BANNER_Y_REPLAY=0.17
function hud.band_y()
if OF.util.asks(OF.replay,"playing")and OF.replay.playing()~=nil then return hud.BANNER_Y_REPLAY end
return hud.BANNER_Y.band
end

local function banners()
local B=hud.state.banners
if B==nil then
B={cur=nil,wait=nil,shown=0}
hud.state.banners=B
end
return B
end

function hud.banner_timing(kind,hold)
local K=hud.BANNER[kind]or hud.BANNER.objective
local T=K.look=="band"and hud.MOTION.band or hud.MOTION.banner
local enter=K.enter or T.enter
local exit=K.exit or T.exit
return enter,hold or K.hold or T.hold,exit
end

hud.SCORE_NEWS={point=true,lead=true,matchpoint=true}

function hud.score_quiet()
local modes=OF.gamemodes
if modes==nil or type(modes.current)~="function"then return false end
local ok,mode=pcall(modes.current)
return ok and type(mode)=="table"and mode.quietScore==true
end

local function banner_sound(b)
local K=hud.BANNER[b.kind]
if hud.SCORE_NEWS[b.kind]and hud.score_quiet()then return nil end
if b.side=="them"and K.them~=nil then return K.them end
if b.side=="us"and K.us~=nil then return K.us end
if K.sound==nil and b.loud==true then return K.loud end
return K.sound
end

local function banner_tones(b)
local K=hud.BANNER[b.kind]
local tone=b.tone
if tone==nil then
if b.kind=="objective"then
tone=(b.side=="us"and"good")or(b.side=="them"and"bad")or"target"
elseif b.kind=="point"or b.kind=="lead"then
tone=(b.side=="them"and"bad")or K.tone
else
tone=K.tone
end
end
local wordTone=b.wordTone or K.wordTone
if wordTone==nil then
if b.side=="them"then wordTone="ink2"
elseif K.look=="plate"and b.kind~="objective"then wordTone=tone
else wordTone=(K.look=="band")and tone or"ink"end
end
return tone,wordTone
end

local function banner_start(B,b,now)
b.born=now
b.holdFrom=nil
b.exitAt,b.exitDur=nil,nil
B.cur=b
B.shown=(B.shown or 0)+1
local event=banner_sound(b)
b.sounded=false
if event~=nil and not b.quiet then b.sounded=hud.cue(event,b.prio,now)end
end

function hud.banner_phase(b,now)
if b==nil or b.born==nil then return"done"end
local enter,hold,exit=hud.banner_timing(b.kind,b.hold)
local age=now-b.born
if b.exitAt~=nil then
if now>=b.exitAt+b.exitDur then return"done"end
if now>=b.exitAt then return"exit"end
end
if age<enter then return"enter"end
local holdEnd=(b.holdFrom or(b.born+enter))+hold
if now<holdEnd then return"hold"end
if b.kind=="finish"and b.handedOver then return"hold"end
if now<holdEnd+exit then return"exit"end
return"done"
end

function hud.go_up()
local G=OF.gamemodes
local at=hud.state.goAt
return G~=nil and(tonumber(G.goFrames)or 0)>0 and at~=nil and hud.now()-at<=1
end

function hud.banner_tick(now)
now=now or hud.now()
local B=banners()
if B.cur~=nil and hud.banner_phase(B.cur,now)=="done"then B.cur=nil end
if B.wait~=nil and hud.go_up()then B.wait.asked=now end
if B.cur==nil and B.wait~=nil and not hud.go_up()then
local w=B.wait
B.wait=nil
if now-w.asked<=hud.MOTION.stale then
banner_start(B,w,now)
else
B.dropped=(B.dropped or 0)+1
end
end
local c=B.cur
hud.state.banner=c~=nil and{kind=c.kind,text=c.text,sub=c.sub,born=c.born,
phase=hud.banner_phase(c,now),count=c.count}or nil
return c
end

hud.TELLING={eliminated=true,lead=true,matchpoint=true}

function hud.banner(kind,text,sub,opts)
if type(sub)=="table"and opts==nil then
opts=sub
sub=opts.sub
end
opts=opts or{}
local K=hud.BANNER[kind]
if K==nil then return false end
if kind=="loss"then kind="lose"end
if hud.TELLING[kind]and OF.util.asks(OF.gamemodes,"hides_alive")and OF.gamemodes.hides_alive()then
return false
end
text=text or K.word or""
if K.look~="medal"and K.look~="call"then text=string.upper(text)end
if K.look=="medal"then
hud.callout(text,opts.tone or K.tone,opts.now,opts.quiet==true)
return"medal"
end
local now=opts.now or hud.now()
local B=banners()
hud.banner_tick(now)
local b={kind=kind,text=text,sub=sub,side=opts.side,tone=opts.tone,
wordTone=opts.wordTone,prio=opts.prio or K.prio,hold=opts.hold,asked=now,
count=1,quiet=opts.quiet==true,loud=opts.quiet==false,tag=opts.tag}
local cur=B.cur

local function same(o)
return o~=nil and o.kind==b.kind and o.text==b.text and now-o.asked<=hud.MOTION.merge
end
if same(cur)and cur.exitAt==nil then
cur.count=cur.count+1
cur.mergedAt,cur.asked=now,now
local enter=hud.banner_timing(cur.kind,cur.hold)
cur.holdFrom=math.max(now,cur.born+enter)
return"merged"
end
if same(B.wait)then
B.wait.count=B.wait.count+1
B.wait.asked=now
return"merged"
end
if cur==nil and not hud.go_up()then
banner_start(B,b,now)
return"shown"
end
if cur==nil then
if B.wait==nil or b.prio>=B.wait.prio then B.wait=b end
return"queued"
end

if cur.kind=="finish"and hud.BANNER_CEREMONY[kind]and kind~="finish"then
cur.handedOver=true
cur.from={text=cur.text,tone=select(1,banner_tones(cur)),at=now}
cur.kind,cur.text,cur.sub,cur.tone,cur.side=b.kind,b.text,b.sub,b.tone,b.side
cur.wordTone,cur.hold,cur.handoverAt=b.wordTone,b.hold,now
cur.loud=b.loud
cur.holdFrom=now
local event=banner_sound(cur)
if event~=nil and not b.quiet then hud.cue(event,cur.prio,now)end
return"handover"
end
if b.prio>cur.prio then

if cur.exitAt==nil or cur.exitAt+cur.exitDur>now+hud.MOTION.cut then
cur.exitAt,cur.exitDur=now,hud.MOTION.cut
end
if B.wait==nil or b.prio>=B.wait.prio then B.wait=b end
return"interrupt"
end

if B.wait==nil or b.prio>=B.wait.prio then
B.wait=b
return"queued"
end
return false
end

function hud.banner_retext(tag,text,now)
local B=hud.state.banners
if tag==nil or B==nil then return false end
now=now or hud.now()
hud.banner_tick(now)
text=string.upper(text or"")
local cur=B.cur
if cur~=nil and cur.tag==tag and cur.exitAt==nil then
cur.text,cur.asked=text,now
local enter=hud.banner_timing(cur.kind,cur.hold)
cur.holdFrom=math.max(now,cur.born+enter)
return true
end
if B.wait~=nil and B.wait.tag==tag then
B.wait.text,B.wait.asked=text,now
return true
end
return false
end

function hud.banner_drop(tag,now)
local B=hud.state.banners
if tag==nil or B==nil then return false end
now=now or hud.now()
local dropped=false
if B.wait~=nil and B.wait.tag==tag then
B.wait=nil
dropped=true
end
local cur=B.cur
if cur~=nil and cur.tag==tag and(cur.exitAt==nil or cur.exitAt+cur.exitDur>now+hud.MOTION.cut)then
cur.exitAt,cur.exitDur=now,hud.MOTION.cut
dropped=true
end
return dropped
end

function hud.banner_clear()
hud.state.banners=nil
hud.state.banner=nil
end

function hud.band(word,sub,tone,age,close,opts)
opts=opts or{}

return OF.edgehud.band(word,sub,tone,age,close,opts)
end

function hud.band_area()
local st=hud.state.banners
local b=st~=nil and st.cur or nil
if b==nil or b.born==nil then return nil end
local K=hud.BANNER[b.kind]
if K==nil or K.look~="band"then return nil end
if hud.banner_phase(b,hud.now())=="done"then return nil end
local _,sh=hud.screen()
local _,bandH=hud.result_band(b.sub)
local top=sh*hud.band_y()-bandH/2
return top,top+bandH
end

hud.PLATE_GAP=8

hud.PLATE_MOST=420

function hud.claim_floor(y)
local f=hud.state.floor
if f==nil then
f={}
hud.state.floor=f
end
f.y,f.at=y,hud.now()
end

function hud.floor_now(now)
local f=hud.state.floor
if f==nil or f.at==nil then return nil end
now=now or hud.now()
if now-f.at>1 or now<f.at then return nil end
return f.y
end

function hud.banner_rect(now)
local br=hud.state.bannerRect
if br==nil or br.at==nil then return nil end
now=now or hud.now()
if now-br.at>1 or now<br.at then return nil end
return br
end

function hud.plate_banner_top(now)
local slot=hud.state.lineSlot
if slot==nil or type(slot.at)~="number"then return nil end
now=now or hud.now()
if now-slot.at>1 or now<slot.at then return nil end
return slot.y+slot.h+hud.PLATE_GAP
end

local function banner_sub(b)
if(b.count or 1)<=1 then return b.sub end
local x="x"..tostring(b.count)
if b.sub==nil or b.sub==""then return x end
return b.sub.." - "..x
end

function hud.banner_draw(now)
now=now or hud.now()
local b=hud.banner_tick(now)
if b==nil or hud.blocked()then return false end

if hud.go_up()then
b.born,b.holdFrom,b.exitAt,b.exitDur=now,nil,nil,nil
return false
end
local K=hud.BANNER[b.kind]
local enter,hold,exit=hud.banner_timing(b.kind,b.hold)
local phase=hud.banner_phase(b,now)
local age=now-b.born

local outK=0
if phase=="exit"then
local at=b.exitAt or((b.holdFrom or(b.born+enter))+hold)
local dur=b.exitDur or exit
outK=hud.ease.in_cubic(hud.progress(now-at,0,dur))
end
local tone,wordTone=banner_tones(b)
local sub=banner_sub(b)
local sw,sh=hud.screen()
if K.look=="band"then
local mult=1
if K.punch then mult=hud.punch(age,1.4,2,2,4)end
local opts={wordTone=wordTone,y=hud.band_y(),enter=enter,mult=mult,
instant=K.punch==true}
local bandAge=age
if b.handoverAt~=nil then

local k=hud.progress(now-b.handoverAt,0,6)
local fr,fg,fb=hud.colour(b.from.tone)
local tr,tg,tb=hud.colour(tone)
local mix={fr+(tr-fr)*k,fg+(tg-fg)*k,fb+(tb-fb)*k}
opts.bodyTone=hud.darken(mix,0.78)
opts.wordAge=now-b.handoverAt
opts.fromWord,opts.fromTone=b.from.text,b.from.tone
bandAge=math.max(enter,age)
hud.band(b.text,sub,mix,bandAge,outK,opts)
return true
end
hud.band(b.text,sub,tone,bandAge,outK,opts)
if K.punch and age<3 then hud.flash(now,0.2,3)end
return true
end

local inK=hud.ease.out_cubic(hud.progress(age,0,math.max(1,enter)))
local token=K.look=="call"and"display"or"title"
local hasSub=sub~=nil and sub~=""and K.look~="call"
local h,titleBase,subBase=hud.band_rhythm(token,1,"body",hasSub,12,8)
local ww=hud.ink_width(b.text,token)
local subW=hasSub and hud.ink_width(sub,"body")or 0
local w=math.max(ww,subW)+48+3

w=math.min(w,math.max(ww+48+3,math.min(sw-hud.MARGIN*2,hud.PLATE_MOST)))
local subRoom=w-48-3
local drop=(1-inK)*24-outK*8
local x=sw/2-w/2
local y=sh*(hud.BANNER_Y[K.look]or 0.30)-h/2-drop

local under=K.look=="plate"and hud.plate_banner_top(now)or nil
if under~=nil then y=under-drop end

local card=OF.util.asks(OF.arms,"picker_frame")and OF.arms.picker_frame()or nil
if card~=nil and y+h>card.y-hud.S.s1 then
y=card.y-hud.S.s1-h-drop
if y<hud.MARGIN*0.5 then return false end
end

local cx=sw/2
if OF.util.asks(OF.util,"right_of_boards")then
local right=OF.util.right_of_boards(x,y,x+w,y+h)
if right~=nil then
local left=right+hud.S.s4
local room=sw-hud.MARGIN-left
w=math.max(ww+48+3,math.min(w,room))
subRoom=w-48-3
x=left+math.max(0,(room-w)/2)
cx=x+w/2
end
end
local alpha=inK*(1-outK)

local br=hud.state.bannerRect
if br==nil then
br={}
hud.state.bannerRect=br
end
br.x,br.y,br.w,br.h,br.at=x,y,w,h,now
hud.plate(x,y,w,h,{alpha=alpha,strip=tone,lit=b.side~="them"})
local land=1
if b.side~="them"then land=1.15-0.15*hud.ease.out_back(hud.progress(age,0,math.max(1,enter)))end
hud.text_base(b.text,cx+1.5,y+titleBase,token,wordTone,255*alpha,"center",land)
if hasSub then
local sk=hud.ease.out_cubic(hud.progress(age,3,math.max(1,enter)))*(1-outK)
local subMult=1
if b.mergedAt~=nil then
local ma=now-b.mergedAt
subMult=hud.punch(ma,1.3,2,0,4)
end
if subW>subRoom then
local _,sb=hud.cap("body",1,plain_of(sub))
hud.name(sub,cx+1.5,y+subBase-sb,"body","ink2",255*sk,"center",subRoom,
{key="banner-sub"})
else
hud.text_base(sub,cx+1.5,y+subBase,"body","ink2",255*sk,"center",subMult)
end
end
return true
end

function hud.callout(text,tone,now,quiet)
if text==nil then return false end
now=now or hud.now()
hud.state.callout={text=text,tone=tone or"good",born=now}
if not quiet then hud.cue("medal",hud.BANNER.medal.prio,now)end
return true
end

hud.FLASH={most=3,window=30,alpha=0.25}

function hud.flash(now,share,frames)
now=now or hud.now()
local F=hud.state.flashes or{}
hud.state.flashes=F
local cur=F.cur
if cur~=nil and now>=cur.at and now<cur.at+cur.frames then return true end
local recent={}
for _,at in ipairs(F.starts or{})do
if now-at>=0 and now-at<hud.FLASH.window then recent[#recent+1]=at end
end
F.starts=recent
if#recent>=hud.FLASH.most then return false end
recent[#recent+1]=now
F.cur={at=now,frames=frames or 3,share=math.min(hud.FLASH.alpha,share or 0.2)}
return true
end

function hud.flash_draw(now)
now=now or hud.now()
local F=hud.state.flashes
if F==nil or F.cur==nil then return false end
local c=F.cur
local age=now-c.at
if age<0 or age>=c.frames then return false end
local sw,sh=hud.screen()
local a=255*c.share*(1-age/c.frames)
hud.rect(0,0,sw,sh,"ink",a)
return true
end

function hud.reveal_delay(i,count)
local R=hud.MOTION.reveal
count=math.max(1,count or 1)
local stagger=math.min(R.stagger,40/count)
return R.start+(count-i)*stagger
end

function hud.reveal_cues(key,count,age)
hud.state.reveals=hud.state.reveals or{}
local last=hud.state.reveals[key]
if last==nil or age<last then last=-1 end
for i=1,math.min(count,3)do
local at=hud.reveal_delay(i,count)
if at>last and at<=age then
if i==1 then hud.cue("stinger")else hud.cue("move")end
end
end
hud.state.reveals[key]=age
end
