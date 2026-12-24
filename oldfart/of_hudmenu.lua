OF=OF or{}
OF.hud=OF.hud or{}
local G=OF.hud
G.MENU={
width=900,height=620,
pad=20,
header=68,tabs=44,crumb=34,footer=46,
row=32,
gap=20,
listShare=0.60,
valueRoom=216,
armFrames=150,
feedFrames=150,
feedLines=6,
feedLineH=32,
feedGap=4,
feedAgeRoom=64,
glowPeriod=120,
shinePeriod=180,shineFrames=18,
}
G.ACTIONS=G.ACTIONS or{}
G.ACTIONS.menuChoose={pad="A",mouse="left",key="Jump"}
G.ACTIONS.menuBack={pad="B",mouse="right",key="Punch"}
G.ACTIONS.menuTabL={pad="L",key="L"}
G.ACTIONS.menuTabR={pad="R",key="R"}
G.ACTIONS.menuView={pad="Z",key="Crouch"}
G.ACTIONS.menuScroll={pad="STICK",mouse="scroll",key="Move"}
G.ACTIONS.menuClose={pad="START",key="Start"}
G.CONFIRM_INK={255,220,120}
function G.confirm_text(aq)return OF.lang.fill("Click again to confirm: @",aq)end
function G.confirm_left(aj,key,now)
if aj==nil or aj.key~=key then return 0 end
local left=1-(now-aj.at)/G.MENU.armFrames
return left>0 and left or 0
end
function G.confirm_press(az,key,now)
if G.confirm_left(az,key,now)>0 then
G.sound("confirm")
return nil,true
end
G.sound("arm")
return{key=key,at=now},false
end
G.SOUND_CUES={
move="MOVE",step="MOVE",choose="PICK",arm="PICK",confirm="PICK",
toggle="TICK",back="BACK",disarm="BACK",tab="TAB",
open="OPEN",close="CLOSE",denied="DENIED",
}
G.UI_CUES={
move="move",step="slider_step",choose="select",arm="arm",confirm="confirm",
toggle="toggle_on",back="back",disarm="back",tab="tab",
open="open",close="close",denied="error",
}
function G.sound(ak)
local J=OF.sounds
if J==nil or type(J.ui)~="function"then return nil end
local name=G.UI_CUES[ak]or ak
local word=G.SOUND_CUES[ak]
local ah=word~=nil and J[word]or nil
if not J.ui(name,ah)then return nil end
return name
end
function G.menu_text_mid(text,x,aA,token,c,ab,ad,T)
text=tostring(text or"")
if text==""then return 0 end
if type(G.text_mid)=="function"then
return(G.text_mid(text,x,aA,token,c,ab,ad,T))or 0
end
local _,h=G.measure(text,token,T)
return(G.text(text,x,aA-(h or 0)/2,token,c,ab,ad,T))or 0
end
local av,ao,ay={},0,{}
local am={}
local ai,ae={},nil
local function channel(c)
c=c/255
if c<=0.03928 then return c/12.92 end
return((c+0.055)/1.055)^2.4
end
function G.luminance(c)
local r,g,b=G.colour(c)
return 0.2126*channel(r)+0.7152*channel(g)+0.0722*channel(b)
end
function G.contrast(a,b)
local la,lb=G.luminance(a),G.luminance(b)
if la<lb then la,lb=lb,la end
return(la+0.05)/(lb+0.05)
end
G.ACCENT_FLOOR=3.2
local O={}
function G.accent_lift(c)
return{G.accent_lift_rgb(G.colour(c))}
end
function G.accent_lift_rgb(r,g,b)
r,g,b=r or 255,g or 255,b or 255
local ground=G.C.plateHi
local w=O
if w.r==r and w.g==g and w.b==b and w.ground==ground and w.floor==G.ACCENT_FLOOR
and w.g1==ground[1]and w.g2==ground[2]and w.g3==ground[3]then
return w.or_,w.og,w.ob
end
local out
if G.contrast({r,g,b},ground)>=G.ACCENT_FLOOR then
out={r,g,b}
else
local lo,hi=0,1
for _=1,12 do
local t=(lo+hi)/2
local try={r+(255-r)*t,g+(255-g)*t,b+(255-b)*t}
if G.contrast(try,ground)>=G.ACCENT_FLOOR then hi=t else lo=t end
end
out={math.floor(r+(255-r)*hi+0.5),math.floor(g+(255-g)*hi+0.5),
math.floor(b+(255-b)*hi+0.5)}
end
O={r=r,g=g,b=b,ground=ground,floor=G.ACCENT_FLOOR,
g1=ground[1],g2=ground[2],g3=ground[3],or_=out[1],og=out[2],ob=out[3]}
return out[1],out[2],out[3]
end
local aw,ax={},1
function G.menu_chips(cx,cy,list,k)
k=G.clamp01(k or 1)
local size=22
local ap,U,X=G.glyph_set()
local P={}
local function row(R,ag,keep)
local N,total={},0
for i,al in ipairs(list)do
local aB=G.glyph_width(al[1],size,R)
local lw=G.measure(al[2],"caption")
N[i]={aB,lw}
total=total+aB+6+lw+(i<#list and G.S.s6 or 0)
end
local x=cx-total/2
for i,aa in ipairs(list)do
local gw,aC=N[i][1],N[i][2]
G.glyph(aa[1],x,cy-size/2,size,ag,R)
G.menu_text_mid(aa[2],x+gw+6,cy,"caption","ink2",ag)
if keep then P[#P+1]={x=x-4,y=cy-size/2-4,w=gw+6+aC+8,h=size+8,word=aa[3]}end
x=x+gw+6+aC+G.S.s6
end
end
row(ap,255*U*k,true)
if U<1 and X~=nil and X~=ap then row(X,255*(1-U)*k,false)end
return P
end
