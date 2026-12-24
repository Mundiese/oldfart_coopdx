OF=OF or{}
OF.forgeaids=OF.forgeaids or{}
local G=OF.forgeaids
G.RISE_FIRST,G.RISE_STEP,G.RISE_COUNT=-1600,100,26
G.REACH={
jump={apex=338,
land={1654,1597,1550,1504,1448,1401,1355,1300,1255,1210,1155,1111,1066,1013,969,908,847,778,701,583,false,false,false,false,false,false},
grab={1761,1714,1657,1610,1563,1507,1461,1415,1360,1314,1269,1214,1170,1125,1072,1028,975,914,845,768,658,false,false,false,false,false}},
double={apex=480,
land={1817,1769,1721,1664,1616,1569,1513,1466,1420,1365,1319,1273,1219,1173,1129,1075,1022,960,899,821,718,533,false,false,false,false},
grab={1935,1876,1828,1780,1723,1676,1629,1572,1526,1479,1424,1378,1332,1278,1232,1188,1134,1081,1028,958,888,794,650,false,false,false}},
triple={apex=630,
land={1982,1933,1885,1826,1778,1730,1673,1626,1579,1522,1476,1429,1374,1328,1282,1228,1182,1129,1075,1013,943,856,727,false,false,false},
grab={1982,1933,1885,1826,1778,1730,1673,1626,1579,1522,1476,1429,1374,1328,1282,1228,1182,1129,1075,1013,943,856,727,false,false,false}},
long={apex=240,
land={3020,3020,2942,2871,2801,2717,2647,2563,2480,2398,2302,2206,2111,2002,1881,1748,1602,1418,1171,false,false,false,false,false,false,false},
grab={3020,3020,3020,3006,2935,2865,2781,2711,2627,2544,2461,2365,2283,2174,2066,1958,1824,1678,1507,1273,false,false,false,false,false,false}},
back={apex=512,
land={804,786,763,744,726,703,685,666,644,625,607,585,566,547,524,506,483,460,430,401,363,303,false,false,false,false},
grab={804,786,763,744,726,703,685,666,644,625,607,585,566,547,524,506,483,460,430,401,363,303,false,false,false,false}},
side={apex=512,
land={1536,1491,1437,1392,1348,1295,1251,1208,1156,1113,1070,1019,977,935,884,843,793,744,679,615,535,409,false,false,false,false},
grab={1640,1595,1550,1496,1451,1407,1354,1310,1267,1215,1171,1129,1078,1035,993,943,901,852,802,745,681,601,490,false,false,false}},
kick={apex=512,
land={1941,1891,1831,1781,1732,1673,1624,1576,1518,1470,1422,1365,1318,1271,1214,1168,1112,1057,984,912,822,680,false,false,false,false},
grab={2051,2001,1951,1891,1841,1792,1733,1684,1636,1578,1529,1482,1424,1377,1330,1274,1227,1172,1116,1052,980,890,765,false,false,false}},
}
G.RUN=32
G.MOVES={
{key="jump",name="Single jump",r=255,g=255,b=255},
{key="double",name="Double jump",r=90,g=205,b=255},
{key="triple",name="Triple jump",r=110,g=235,b=120},
{key="long",name="Long jump",r=255,g=160,b=55},
{key="back",name="Backflip",r=235,g=110,b=235},
{key="side",name="Side flip",r=255,g=225,b=80},
{key="kick",name="Wall kick",r=255,g=95,b=95},
}
G.GRAB={r=150,g=200,b=255}
G.TURN_STEP=15
G.LENGTH_STEP=100
G.LENGTH_MAX=20000
G.STICK_DEAD=30
G.FOLLOW_EVERY=4
G.arcs={on=false,x=0,y=0,z=0,yaw=0,follow=false,pick=0}
G.ruler={on=false,x=0,y=0,z=0,yaw=0,pitch=0,units=1000,
mode="length",marks=0,bx=0,by=0,bz=0}
G.edit="arcs"
function G.launch_speed(key,run)
run=run or G.RUN
if key=="jump"then return 42+run*0.25,run*0.8 end
if key=="double"then return 52+run*0.25,run*0.8 end
if key=="triple"then return 69,run*0.8 end
if key=="long"then return 30,math.min(run*1.5,48)end
if key=="back"then return 62,-16 end
if key=="side"then return 62,8 end
if key=="kick"then return 62,math.max(run,24)end
return nil
end
function G.fly(key,fall,aS)
local vy,fv=G.launch_speed(key)
if vy==nil then return nil,0 end
local long=key=="long"
local aY=long and 48 or 32
local aF=long and 2 or 4
local aT=key=="back"and-1 or 1
fall=tonumber(fall)or 1
local d,h,aw=0,0,0
local out={{d=0,h=0}}
for _=1,aS or(fall<1 and 1200 or 240)do
if fv>0.35 then fv=fv-0.35 elseif fv<-0.35 then fv=fv+0.35 else fv=0 end
fv=fv+1.5*aT
if fv>aY then fv=fv-1 end
if fv<-16 then fv=fv+2 end
d,h=d+fv,h+vy
if h>aw then aw=h end
out[#out+1]={d=d,h=h}
vy=math.max(vy-aF,-75)
if fall~=1 and vy<0 then vy=vy*fall end
if h<G.RISE_FIRST then break end
end
return out,aw
end
function G.crossing(points)
for i=2,#points do
local a,b=points[i-1],points[i]
if a.h>=0 and b.h<0 then
return a.d+(b.d-a.d)*(a.h/(a.h-b.h))
end
end
return nil
end
function G.gap(key,aZ)
local row=G.REACH[key]
if row==nil then return nil,nil end
local i=math.floor(((aZ or 0)-G.RISE_FIRST)/G.RISE_STEP+0.5)+1
if i<1 or i>G.RISE_COUNT then return nil,nil end
return row.land[i]or nil,row.grab[i]or nil
end
function G.move(key)
for i,a6 in ipairs(G.MOVES)do
if a6.key==key then return a6,i end
end
return nil
end
function G.find_move(word)
word=string.lower(tostring(word or""))
if word==""then return nil end
for i,a7 in ipairs(G.MOVES)do
if a7.key==word or string.sub(string.lower(a7.name),1,#word)==word then return i end
end
return nil
end
function G.tick_step(length)
for _,s in ipairs({50,100,250,500,1000,2500,5000})do
if length/s<=10 then return s end
end
return 10000
end
local function dir(yaw,aU)
local y,p=math.rad(yaw or 0),math.rad(aU or 0)
return math.sin(y)*math.cos(p),math.sin(p),math.cos(y)*math.cos(p)
end
G.dir=dir
local function round(v)return math.floor((tonumber(v)or 0)+0.5)end
local function ag(aI)
aI=(tonumber(aI)or 0)%360
return aI
end
function G.ruler_end()
local aG=G.ruler
if aG.mode=="points"and aG.marks>=2 then return aG.bx,aG.by,aG.bz end
local dx,dy,dz=dir(aG.yaw,aG.pitch)
return aG.x+dx*aG.units,aG.y+dy*aG.units,aG.z+dz*aG.units
end
function G.fall()
local M=OF.modifiers
if OF.util.asks(M,"is_on")and M.is_on("lowgrav")and OF.util.asks(M,"setting")then
return tonumber(M.setting("lowgrav","fall",0.72))or 1,"Everybody's gravity"
end
local C=OF.cheats
if OF.util.asks(C,"is_on")and C.is_on("lowgrav")and OF.util.asks(C,"setting")then
return tonumber(C.setting("lowgrav","fall",0.72))or 1,"Low gravity"
end
return 1,nil
end
function G.warning()
local M,C=OF.modifiers,OF.cheats
if OF.util.asks(M,"is_on")and(M.is_on("gravityswap")or M.is_on("autograv"))then
return"Gravity turns in this lobby - the arcs are for gravity pointing down"
end
if OF.util.asks(C,"is_on")then
if C.is_on("moonjump")then return"Moon jump is on - the arcs are the game's jumps"end
if C.is_on("airjump")then return"Mid-air jumps are on - the arcs are single jumps"end
end
local F=OF.forge
if G.fall()==1 and OF.util.asks(F,"arc_gravity_scale")and F.arc_gravity_scale()<0.98 then
return"A jump here went higher than the game's - the arcs are the game's jumps"
end
return nil
end
local function ae()
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil then return nil end
return m
end
local function facing(m)
if m==nil or m.faceAngle==nil then return 0 end
return ag((m.faceAngle.y or 0)*360/65536)
end
function G.spot(cursor)
local m=ae()
if m==nil then return nil end
local F=OF.forge
if cursor~=false and F~=nil and F.open and type(F.aim_spot)=="function"then
local ok,p=pcall(F.aim_spot,m)
if ok and type(p)=="table"and type(p.x)=="number"then return p.x,p.y,p.z,"cursor"end
end
return m.pos.x,m.pos.y,m.pos.z,"feet"
end
local kept={key=nil,list=nil,ticks=0,screen={x=0,y=0,z=0},
at={x=0,y=0,z=0},a={x=0,y=0,z=0},b={x=0,y=0,z=0}}
function G.world_arcs(x,y,z,yaw,fall)
local bl,_,bn=dir(yaw,0)
local out={}
for _,a_ in ipairs(G.MOVES)do
local T,a0=G.fly(a_.key,fall)
local points,ao={{x=x,y=y,z=z}},false
local aJ=math.max(2,math.ceil(#T/40))
local i=1
while i<#T do
i=math.min(#T,i+aJ)
local f=T[i]
local p={x=x+bl*f.d,y=y+f.h,z=z+bn*f.d}
local ah=points[#points]
if i>3 and collision_find_surface_on_ray~=nil then
local ai=collision_find_surface_on_ray(ah.x,ah.y,ah.z,
p.x-ah.x,p.y-ah.y,p.z-ah.z)
if ai~=nil and ai.surface~=nil and ai.hitPos~=nil then
points[#points+1]={x=ai.hitPos.x,y=ai.hitPos.y,z=ai.hitPos.z}
ao=true
break
end
end
points[#points+1]=p
end
local land,grab=G.gap(a_.key,0)
out[#out+1]={move=a_,points=points,apex=a0,landed=ao,
gap=land,grab=grab,flown=G.crossing(T)}
end
return out
end
local function ap()
local A=G.arcs
local m=ae()
if A.follow and m~=nil then
kept.ticks=kept.ticks+1
if kept.list==nil or kept.ticks>=G.FOLLOW_EVERY then
kept.ticks=0
A.x,A.y,A.z,A.yaw=m.pos.x,m.pos.y,m.pos.z,facing(m)
end
end
local fall=G.fall()
local key=string.format("%.0f,%.0f,%.0f,%.1f,%.3f",round(A.x),round(A.y),round(A.z),A.yaw,fall)
if kept.list==nil or kept.key~=key then
kept.list=G.world_arcs(A.x,A.y,A.z,A.yaw,fall)
kept.key=key
end
return kept.list,fall
end
function G.forget()
kept.list,kept.key=nil,nil
end
local function label(x,y,z,text,r,g,b,a,scale)
local bj=OF.util
if bj.world_screen==nil or bj.world_label==nil then return end
kept.at.x,kept.at.y,kept.at.z=x,y,z
if bj.world_screen(kept.at,kept.screen)then
bj.world_label(kept.screen.x,kept.screen.y,text,scale or 0.42,r,g,b,a or 255)
end
end
local function line(bo,bp,bq,bx,by,bz,size,r,g,b,a)
kept.a.x,kept.a.y,kept.a.z=bo,bp,bq
kept.b.x,kept.b.y,kept.b.z=bx,by,bz
return OF.util.world_line(kept.a,kept.b,size,r,g,b,a)
end
function G.arc_words(arc,fall)
local high=tostring(round(arc.apex))
local far
if fall==1 and arc.gap~=nil then
far=tostring(round(arc.gap))
if arc.grab~=nil and arc.grab>arc.gap+1 then
far=OF.lang.fill("@ (ledge @)",far,tostring(round(arc.grab)))
end
elseif arc.flown~=nil then
far=tostring(round(math.abs(arc.flown)))
end
if far==nil then return OF.lang.fill("@ up",high)end
return OF.lang.fill("@ far, @ up",far,high)
end
local function aq(arc,A)
local aK=arc.move
local row=G.REACH[aK.key]
if row==nil then return 0 end
local aL=aK.key=="back"and-1 or 1
local fx,_,fz=dir(A.yaw,0)
fx,fz=fx*aL,fz*aL
local aV,drawn=G.GRAB,0
local X,P,top=nil,nil,nil
for i=1,G.RISE_COUNT do
local a1=G.RISE_FIRST+(i-1)*G.RISE_STEP
local y=A.y+a1
local land,grab=row.land[i]or nil,row.grab[i]or nil
if land~=nil then
local a8,a9=A.x+fx*land,A.z+fz*land
if X~=nil then line(X[1],X[2],X[3],a8,y,a9,2,aK.r,aK.g,aK.b,200)end
X={a8,y,a9}
else
X=nil
end
if grab~=nil then
local gx,gz=A.x+fx*grab,A.z+fz*grab
if P~=nil then line(P[1],P[2],P[3],gx,y,gz,2,aV.r,aV.g,aV.b,200)end
if grab>(land or 0)+1 then
local lx,lz=A.x+fx*(land or 0),A.z+fz*(land or 0)
line(lx,y,lz,gx,y,gz,1,aV.r,aV.g,aV.b,120)
end
P={gx,y,gz}
top=P
drawn=drawn+1
else
P=nil
end
end
if top~=nil then
label(top[1],top[2]+60,top[3],OF.lang.t("ledge grab reach"),aV.r,aV.g,aV.b,230,0.38)
end
return drawn
end
function G.draw_arcs()
local A=G.arcs
if not A.on then return 0 end
local list,fall=ap()
local aj=OF.util.gold()
local a2,_,a3=dir(A.yaw,0)
line(A.x,A.y+2,A.z,A.x+a2*160,A.y+2,A.z+a3*160,3,aj.r,aj.g,aj.b,230)
line(A.x-a3*40,A.y+2,A.z+a2*40,A.x+a3*40,A.y+2,A.z-a2*40,3,aj.r,aj.g,aj.b,230)
local drawn=0
for k,arc in ipairs(list)do
local mv=arc.move
local aM=A.pick==0 or A.pick==k
local aW=aM and 235 or 70
for i=2,#arc.points do
local p,q=arc.points[i-1],arc.points[i]
line(p.x,p.y,p.z,q.x,q.y,q.z,aM and 3 or 2,mv.r,mv.g,mv.b,aW)
drawn=drawn+1
end
if aM then
local top=arc.points[1]
for _,p in ipairs(arc.points)do if p.y>top.y then top=p end end
label(top.x,top.y+40,top.z,OF.lang.fill("@: @",OF.lang.t(mv.name),G.arc_words(arc,fall)),
mv.r,mv.g,mv.b,255)
end
if A.pick==k and fall==1 then drawn=drawn+aq(arc,A)end
end
local why=G.warning()
local _,am=G.fall()
if why~=nil then
label(A.x,A.y+220,A.z,OF.lang.t(why),255,120,90,255)
elseif am~=nil then
label(A.x,A.y+220,A.z,OF.lang.fill("Flown with @ - not measured",OF.lang.t(am)),255,200,120,255)
end
return drawn
end
function G.draw_ruler()
local ax=G.ruler
if not ax.on then return 0 end
local ex,ey,ez=G.ruler_end()
if ax.mode=="points"and ax.marks==1 then
local x,y,z=G.spot()
if x==nil then return 0 end
ex,ey,ez=x,y,z
end
local dx,dy,dz=ex-ax.x,ey-ax.y,ez-ax.z
local length=math.sqrt(dx*dx+dy*dy+dz*dz)
local c={r=120,g=230,b=255}
line(ax.x,ax.y,ax.z,ex,ey,ez,3,c.r,c.g,c.b,240)
if length<1 then return 1 end
local ux,uy,uz=dx/length,dy/length,dz/length
local ay=math.sqrt(ux*ux+uz*uz)
local px,pz=1,0
if ay>0.01 then px,pz=uz/ay,-ux/ay end
local step=G.tick_step(length)
local aA=step/5
local drawn,n=1,math.floor(length/aA)
for i=0,n do
local t=i*aA
local ak=i%5==0
local half=ak and 40 or 18
local x,y,z=ax.x+ux*t,ax.y+uy*t,ax.z+uz*t
line(x-px*half,y,z-pz*half,x+px*half,y,z+pz*half,ak and 3 or 2,c.r,c.g,c.b,ak and 230 or 150)
if ak and i>0 then label(x,y+30,z,tostring(round(t)),c.r,c.g,c.b,220,0.34)end
drawn=drawn+1
end
line(ex-px*50,ey,ez-pz*50,ex+px*50,ey,ez+pz*50,3,255,255,255,240)
label(ax.x+dx*0.5,ax.y+dy*0.5+80,ax.z+dz*0.5,OF.lang.fill("@ long",tostring(round(length))),255,255,255,255,0.5)
local across=math.sqrt(dx*dx+dz*dz)
if math.abs(dy)>=1 then
label(ex,ey+70,ez,OF.lang.fill("@ across, @ up",tostring(round(across)),tostring(round(dy))),c.r,c.g,c.b,255,0.4)
end
return drawn
end
local function aN()
if not(G.arcs.on or G.ruler.on)then return end
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
G.draw_ruler()
G.draw_arcs()
end
function G.arcs_at(x,y,z,yaw)
local A=G.arcs
if x==nil then return false,"Nowhere to put them."end
A.on,A.x,A.y,A.z=true,x,y,z
if yaw~=nil then A.yaw=ag(yaw)end
G.forget()
return true
end
function G.ruler_at(x,y,z,yaw)
local a4=G.ruler
if x==nil then return false,"Nowhere to put it."end
a4.on,a4.x,a4.y,a4.z=true,x,y,z
if a4.mode=="points"then a4.marks=1 end
if yaw~=nil then a4.yaw=ag(yaw)end
return true
end
function G.turn(which,aX)
if which=="arcs"then
G.arcs.yaw=ag(G.arcs.yaw+aX)
G.forget()
else
G.ruler.yaw=ag(G.ruler.yaw+aX)
end
return true
end
function G.tilt(ba)
local bt=G.ruler
bt.pitch=math.max(-90,math.min(90,bt.pitch+ba))
return true
end
function G.set_length(units)
units=tonumber(units)
if units==nil or units<=0 then return false,"A length is a number above nought."end
G.ruler.units=math.min(G.LENGTH_MAX,units)
G.ruler.mode="length"
return true
end
function G.focus_step(step)
local A=G.arcs
A.pick=(A.pick+step)%(#G.MOVES+1)
return true
end
function G.focus_name()
local bb=G.MOVES[G.arcs.pick]
return bb~=nil and OF.lang.t(bb.name)or OF.lang.t("every jump")
end
function G.place()
local x,y,z=G.spot()
if x==nil then return false end
local m=ae()
if G.edit=="arcs"then
return G.arcs_at(x,y,z,G.arcs.on and G.arcs.yaw or facing(m))
end
local az=G.ruler
if G.edit=="points"then
az.mode="points"
if not az.on or az.marks~=1 then
az.on,az.marks,az.x,az.y,az.z=true,1,x,y,z
else
az.marks,az.bx,az.by,az.bz=2,x,y,z
end
return true
end
az.mode="length"
return G.ruler_at(x,y,z,az.on and az.yaw or facing(m))
end
function G.clear(which)
which=which or G.edit
if which=="arcs"then
G.arcs.on,G.arcs.follow=false,false
G.forget()
else
G.ruler.on,G.ruler.marks=false,0
end
return true
end
G.EDITS={"arcs","ruler","points"}
function G.next_edit()
for i,e in ipairs(G.EDITS)do
if e==G.edit then
G.edit=G.EDITS[i%#G.EDITS+1]
break
end
end
if G.edit=="points"then G.ruler.mode,G.ruler.marks="points",0 end
if G.edit=="ruler"then G.ruler.mode="length"end
return G.edit
end
local function aB(bd)
local out={}
for w in tostring(bd or""):gmatch("%S+")do out[#out+1]=string.lower(w)end
return out
end
local function offset(w,yaw)
local a,b,c=tonumber(w[2]),tonumber(w[3]),tonumber(w[4])
if a~=nil and b~=nil and c~=nil then return a,b,c end
if a~=nil then
local br,_,bs=dir(yaw,0)
return br*a,0,bs*a
end
return nil
end
local function J(ok,why,line,first,aO)
if not ok then
OF.util.report(false,why)
elseif line~=nil then
OF.notify.show(line,"info",3,first,aO)
end
return true
end
G.ARCS_HELP="/arcs here | aim | follow | turn 45 | face 90 | move 200 | up 100 | focus long | off"
G.RULER_HELP="/ruler 1500 | here | aim | turn 45 | tilt 30 | level | move 200 | up 100 | from | to | off"
function G.chat_arcs(bf)
local w=aB(bf)
local A=G.arcs
local m=ae()
local O=w[1]or""
if O==""then
if A.on then return J(G.clear("arcs"))end
return J(G.arcs_at(m and m.pos.x,m and m.pos.y,m and m.pos.z,facing(m)),nil,
"Jump arcs from your feet - /arcs help names the rest")
end
if O=="help"then return J(true,nil,G.ARCS_HELP)end
if O=="off"then return J(G.clear("arcs"))end
if O=="here"then
A.follow=false
return J(G.arcs_at(m and m.pos.x,m and m.pos.y,m and m.pos.z,facing(m)))
end
if O=="aim"then
local x,y,z,what=G.spot()
A.follow=false
return J(G.arcs_at(x,y,z,A.on and A.yaw or facing(m)),nil,
what=="cursor"and"Jump arcs at the Forge's cursor"or"Jump arcs at your feet - open the Forge to aim")
end
if O=="follow"then
A.follow=not A.follow
if A.follow then A.on=true end
G.forget()
return J(true,nil,A.follow and"Jump arcs follow you"or"Jump arcs stay where they are")
end
if not A.on then return J(false,"No jump arcs out - /arcs puts them at your feet.")end
if O=="turn"then
G.turn("arcs",tonumber(w[2])or 45)
return J(true,nil,"Jump arcs face @ degrees",tostring(round(A.yaw)))
end
if O=="face"then
A.yaw=w[2]~=nil and ag(tonumber(w[2])or 0)or facing(m)
G.forget()
return J(true,nil,"Jump arcs face @ degrees",tostring(round(A.yaw)))
end
if O=="move"or O=="up"then
local dx,dy,dz
if O=="up"then dx,dy,dz=0,tonumber(w[2])or 100,0 else dx,dy,dz=offset(w,A.yaw)end
if dx==nil then return J(false,"Move by <x> <y> <z>, or by <n> along their facing.")end
A.follow=false
return J(G.arcs_at(A.x+dx,A.y+dy,A.z+dz))
end
if O=="focus"then
local i=G.find_move(w[2])
A.pick=i or 0
if i==nil and w[2]~=nil and w[2]~="all"then
return J(false,"No such jump - single, double, triple, long, back, side, kick or all.")
end
return J(true,nil,"Picked out: @",G.focus_name())
end
return J(true,nil,G.ARCS_HELP)
end
function G.chat_ruler(bg)
local w=aB(bg)
local R=G.ruler
local m=ae()
local N=w[1]or""
if N==""then
if R.on then return J(G.clear("ruler"))end
R.mode="length"
return J(G.ruler_at(m and m.pos.x,m and m.pos.y,m and m.pos.z,facing(m)),nil,
"A ruler @ long from your feet - /ruler <length> sets the length",tostring(round(R.units)))
end
if tonumber(N)~=nil or N=="length"then
local ok,why=G.set_length(tonumber(N)or tonumber(w[2]))
if not ok then return J(ok,why)end
if not R.on then G.ruler_at(m and m.pos.x,m and m.pos.y,m and m.pos.z,facing(m))end
return J(true,nil,"The ruler is @ long",tostring(round(R.units)))
end
if N=="help"then return J(true,nil,G.RULER_HELP)end
if N=="off"then return J(G.clear("ruler"))end
if N=="here"then
R.mode="length"
return J(G.ruler_at(m and m.pos.x,m and m.pos.y,m and m.pos.z,facing(m)))
end
if N=="aim"then
R.mode="length"
local x,y,z,what=G.spot()
return J(G.ruler_at(x,y,z,R.on and R.yaw or facing(m)),nil,
what=="cursor"and"The ruler starts at the Forge's cursor"or"The ruler starts at your feet - open the Forge to aim")
end
if N=="from"then
local x,y,z=G.spot()
if x==nil then return J(false,"Nowhere to mark.")end
R.on,R.mode,R.marks,R.x,R.y,R.z=true,"points",1,x,y,z
return J(true,nil,"First point marked - /ruler to marks the second")
end
if N=="to"then
local x,y,z=G.spot()
if x==nil then return J(false,"Nowhere to mark.")end
if not R.on or R.mode~="points"then return J(false,"Mark the first point with /ruler from.")end
R.marks,R.bx,R.by,R.bz=2,x,y,z
local dx,dy,dz=x-R.x,y-R.y,z-R.z
return J(true,nil,"@ apart (@)",tostring(round(math.sqrt(dx*dx+dy*dy+dz*dz))),
OF.lang.fill("@ across, @ up",tostring(round(math.sqrt(dx*dx+dz*dz))),tostring(round(dy))))
end
if not R.on then return J(false,"No ruler out - /ruler <length> puts one at your feet.")end
if N=="turn"then
G.turn("ruler",tonumber(w[2])or 45)
return J(true,nil,"The ruler faces @ degrees",tostring(round(R.yaw)))
end
if N=="tilt"then
R.mode="length"
G.tilt(tonumber(w[2])or 15)
return J(true,nil,"The ruler is tilted @ degrees",tostring(round(R.pitch)))
end
if N=="level"then
R.pitch=0
return J(true,nil,"The ruler is level")
end
if N=="move"or N=="up"then
local dx,dy,dz
if N=="up"then dx,dy,dz=0,tonumber(w[2])or 100,0 else dx,dy,dz=offset(w,R.yaw)end
if dx==nil then return J(false,"Move by <x> <y> <z>, or by <n> along the ruler.")end
R.x,R.y,R.z=R.x+dx,R.y+dy,R.z+dz
if R.mode=="points"and R.marks>=2 then R.bx,R.by,R.bz=R.bx+dx,R.by+dy,R.bz+dz end
return true
end
return J(true,nil,G.RULER_HELP)
end
local function U(v)
if math.abs(v or 0)<=G.STICK_DEAD then return 0 end
return v>0 and 1 or-1
end
local function ad(step)
if G.edit=="arcs"then return G.focus_step(step)end
if G.edit=="ruler"then return G.tilt(step*G.TURN_STEP)end
return false
end
function G.input(m,input,aa,ab,rx,ry)
local F=OF.forge
if F==nil or type(F.repeat_step)~="function"then return false end
rx,ry=tonumber(rx)or 0,tonumber(ry)or 0
if(aa or ab)and OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
local across=math.abs(rx)>=math.abs(ry)
local which=G.edit=="arcs"and"arcs"or"ruler"
local turn=F.repeat_step("aidsturn",(aa and not ab and across)and U(rx)or 0)
if turn~=0 then return G.turn(which,-turn*G.TURN_STEP)end
local aP=F.repeat_step("aidslength",(aa and not ab and not across and G.edit=="ruler")and U(ry)or 0)
if aP~=0 then
return G.set_length(math.max(G.LENGTH_STEP,G.ruler.units+aP*G.LENGTH_STEP))
end
local av=F.repeat_step("aidstilt",(ab and not aa and across)and U(rx)or 0)
if av~=0 then return ad(av)end
if input.pressed(B_BUTTON)and not ab then
if aa then G.clear()else OF.util.report(G.place())end
OF.input.take(m,B_BUTTON)
return true
end
if not ab and not aa and type(F.x_pressed)=="function"and F.x_pressed(m)then
G.next_edit()
OF.input.take(m,X_BUTTON or 0x0040)
return true
end
return false
end
function G.mouse(m,aC,aH,a5,aD,aE)
local did=false
if aC~=0 then
local step=aC>0 and 1 or-1
if aE and not aD then
G.turn(G.edit=="arcs"and"arcs"or"ruler",step*G.TURN_STEP)
elseif aD and not aE then
ad(step)
elseif G.edit=="ruler"then
OF.util.report(G.set_length(math.max(G.LENGTH_STEP,G.ruler.units+step*G.LENGTH_STEP)))
else
return false
end
did=true
end
if R_MOUSE_BUTTON~=nil then
if OF.util.has_flag(aH or 0,R_MOUSE_BUTTON)then
G.clear()
did=true
end
if OF.util.has_flag(a5 or 0,R_MOUSE_BUTTON)then OF.input.take(m,A_BUTTON)end
end
return did
end
function G.legend(aQ)
local turn=aQ and"R+wheel"or"R+right stick"
local aR=aQ and"L+wheel"or"L+right stick"
local line
if G.edit=="arcs"then
line=OF.lang.fill("Jumps & ruler  -  B: jump arcs at the cursor   X: the ruler   @: turn   "
.."@: pick out a jump   R+B: clear",turn,aR)
elseif G.edit=="ruler"then
line=OF.lang.fill(aQ and"Jumps & ruler  -  B: the ruler at the cursor   X: two points   @: turn   "
.."L+wheel: tilt   wheel: length   R+B: clear"
or"Jumps & ruler  -  B: the ruler at the cursor   X: two points   @: turn, up or down the length   "
.."L+right stick: tilt   R+B: clear",turn)
else
local bu=G.ruler
line=OF.lang.t(bu.on and bu.marks==1 and"Jumps & ruler  -  B: the second point   X: jump arcs   R+B: clear"
or"Jumps & ruler  -  B: the first point   X: jump arcs   R+B: clear")
end
local al
local why=G.warning()
if why~=nil then
al=OF.lang.t(why)
elseif G.edit=="arcs"then
al=G.arcs.on and OF.lang.fill("facing @ degrees, @ picked out",tostring(round(G.arcs.yaw)),G.focus_name())
or OF.lang.t("only you see them   /arcs help in the chat")
else
local bk=G.ruler
al=bk.on and bk.mode=="length"
and OF.lang.fill("@ long, facing @ degrees",tostring(round(bk.units)),tostring(round(bk.yaw)))
or OF.lang.t("only you see it   /ruler help in the chat")
end
return line,al
end
hook_chat_command("arcs","[here|aim|follow|turn|face|move|up|focus|off|help] - every jump's arc from a point, on your screen only; /arcs turn 45, /arcs focus long",
function(bh)return G.chat_arcs(bh)end)
hook_chat_command("ruler","[here|aim|turn|tilt|level|move|up|from|to|off|help] - a ruler of <length> from a point, on your screen only; /ruler 1500, /ruler from then /ruler to",
function(bi)return G.chat_ruler(bi)end)
hook_event(HOOK_ON_HUD_RENDER,aN,{group="FREE"})
hook_event(HOOK_ON_LEVEL_INIT,function()
G.clear("arcs")
G.clear("ruler")
end,{group="FREE"})
if OF.forge~=nil then
OF.forge.aids_input=G.input
OF.forge.aids_mouse=G.mouse
OF.forge.aids_legend=G.legend
end
function G.ready()
return G.REACH~=nil and type(G.draw_arcs)=="function"
end
