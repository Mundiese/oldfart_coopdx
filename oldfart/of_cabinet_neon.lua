OF=OF or{}
OF.cabneon=OF.cabneon or{}
local G=OF.cabneon
local K=OF.cabinet
local floor,min,P,aH,ab,R,O,aw=math.floor,math.min,math.max,math.abs,math.sqrt,math.cos,math.sin,math.atan
G.W,G.H=400,300
G.DT=1/30
G.SHIP_V=150
G.SHIP_R=7
G.BOLT_V=360
G.FIRE_EVERY=4
G.SHIPS=3
G.NOVAS=3
G.MOST_FOES=60
G.MOST_BOLTS=60
G.GRACE=60
G.KINDS={drift={r=8,v=32,pts=50},hunt={r=7,v=62,pts=100},split={r=9,v=40,pts=150},small={r=5,v=70,pts=50},weave={r=8,v=54,pts=200},}G.KIND_CH={drift="d",hunt="h",split="s",small="m",weave="w"}G.CH_KIND={d="drift",h="hunt",s="split",m="small",w="weave"}
local function T(aj)aj.wave=aj.wave+1
local n=4+aj.wave*2
local N={"drift"}if aj.wave>=2 then N[#N+1]="hunt"end
if aj.wave>=3 then N[#N+1]="split"end
if aj.wave>=5 then N[#N+1]="weave"end
aj.spawns={}for k=1,n do
local ad=floor(K.rand(aj)*4)
local t=K.rand(aj)
local x=ad==0 and 12 or ad==1 and G.W-12 or t*G.W
local y=ad==2 and 12 or ad==3 and G.H-12 or t*G.H
aj.spawns[#aj.spawns+1]={x=x,y=y,kind=N[floor(K.rand(aj)*#N)+1],at=aj.frames+20+k*6}end
aj.heard.wave=true
aj.banner=60
end
function G.new(seed)
local aM={r=seed or 1,frames=0,score=0,over=false,x=G.W/2,y=G.H/2,vx=0,vy=0,aim=0,foes={},bolts={},booms={},ships=G.SHIPS,novas=G.NOVAS,mult=1,kills=0,wave=0,spawns={},grace=G.GRACE,banner=0,heard={},shot=0,nova=0}T(aM)return aM
end
local function ax(aK,x,y,c,big)aK.booms[#aK.booms+1]={x=x,y=y,t=0,c=c,big=big}while#aK.booms>12 do table.remove(aK.booms,1)end
end
local function ay(ak,k)
local f=ak.foes[k]
local spec=G.KINDS[f.kind]ak.score=ak.score+spec.pts*ak.mult
ak.kills=ak.kills+1
if ak.kills%8==0 then ak.mult=min(10,ak.mult+1)end
ax(ak,f.x,f.y,f.kind,false)ak.heard.boom=true
table.remove(ak.foes,k)if f.kind=="split"then
for s=-1,1,2 do
ak.foes[#ak.foes+1]={x=f.x+s*6,y=f.y,kind="small",vx=s*40,vy=0,ph=K.rand(ak)*6}end
end
end
local function al(X)X.ships=X.ships-1
X.mult=1
X.heard.die=true
ax(X,X.x,X.y,"ship",true)X.foes={}X.spawns={}X.bolts={}if X.ships<=0 then
X.over=true
return
end
X.x,X.y,X.vx,X.vy=G.W/2,G.H/2,0,0
X.grace=G.GRACE
X.wave=X.wave-1
T(X)end
function G.step(J,input)J.frames=J.frames+1
if J.banner>0 then J.banner=J.banner-1 end
if J.grace>0 then J.grace=J.grace-1 end
if J.nova>0 then J.nova=J.nova-1 end
local mx,my=input.x or 0,-(input.y or 0)
local ml=ab(mx*mx+my*my)if ml>1 then mx,my=mx/ml,my/ml end
J.vx=J.vx+(mx*G.SHIP_V-J.vx)*0.35
J.vy=J.vy+(my*G.SHIP_V-J.vy)*0.35
J.x=P(G.SHIP_R,min(G.W-G.SHIP_R,J.x+J.vx*G.DT))J.y=P(G.SHIP_R,min(G.H-G.SHIP_R,J.y+J.vy*G.DT))
local aC,aD=input.ax or 0,-(input.ay or 0)
local ah=aC*aC+aD*aD>0.09
if ah then J.aim=aw(aD,aC)elseif ml>0.2 then J.aim=aw(my,mx)end
J.shot=J.shot+1
if ah and J.shot>=G.FIRE_EVERY and#J.bolts<G.MOST_BOLTS then
J.shot=0
for s=-1,1,2 do
local a=J.aim+s*0.06
J.bolts[#J.bolts+1]={x=J.x+R(a)*8,y=J.y+O(a)*8,vx=R(a)*G.BOLT_V,vy=O(a)*G.BOLT_V}end
if J.frames%12<G.FIRE_EVERY then J.heard.shot=true end
end
if input.bp and J.novas>0 then
J.novas=J.novas-1
J.nova=20
J.heard.nova=true
for k=#J.foes,1,-1 do ay(J,k)end
J.spawns={}end
for k=#J.bolts,1,-1 do
local b=J.bolts[k]b.x,b.y=b.x+b.vx*G.DT,b.y+b.vy*G.DT
if b.x<-4 or b.y<-4 or b.x>G.W+4 or b.y>G.H+4 then
table.remove(J.bolts,k)else
for f=#J.foes,1,-1 do
local e=J.foes[f]
local r=G.KINDS[e.kind].r+2
if(e.x-b.x)^2+(e.y-b.y)^2<r*r then
table.remove(J.bolts,k)ay(J,f)break
end
end
end
end
for k=#J.spawns,1,-1 do
local s=J.spawns[k]if J.frames>=s.at and#J.foes<G.MOST_FOES then
J.foes[#J.foes+1]={x=s.x,y=s.y,kind=s.kind,vx=0,vy=0,ph=K.rand(J)*6}table.remove(J.spawns,k)J.heard.spawn=true
end
end
local aa=1+min(1.2,(J.wave-1)*0.06)for k=#J.foes,1,-1 do
local e=J.foes[k]
local spec=G.KINDS[e.kind]
local dx,dy=J.x-e.x,J.y-e.y
local d=P(1,ab(dx*dx+dy*dy))e.ph=(e.ph or 0)+0.08
if e.kind=="drift"then
e.vx=R(e.ph*0.7)*spec.v+dx/d*12
e.vy=O(e.ph*0.9)*spec.v+dy/d*12
elseif e.kind=="weave"then
local px,py=-O(J.aim),R(J.aim)
local az=(e.x-J.x)*px+(e.y-J.y)*py
local aq=aH(az)<30 and(az<0 and-1 or 1)*70 or 0
e.vx=dx/d*spec.v+px*aq
e.vy=dy/d*spec.v+py*aq
else
e.vx=e.vx+(dx/d*spec.v-e.vx)*0.08
e.vy=e.vy+(dy/d*spec.v-e.vy)*0.08
end
e.x=P(4,min(G.W-4,e.x+e.vx*aa*G.DT))e.y=P(4,min(G.H-4,e.y+e.vy*aa*G.DT))if J.grace<=0 and d<spec.r+G.SHIP_R-2 then
al(J)return
end
end
for _,b in ipairs(J.booms)do b.t=b.t+1 end
while#J.booms>0 and J.booms[1].t>24 do table.remove(J.booms,1)end
if#J.foes==0 and#J.spawns==0 then
J.score=J.score+250*J.wave
T(J)end
end
function G.bot(aA)
local near,nd=nil,nil
for _,e in ipairs(aA.foes)do
local d=(e.x-aA.x)^2+(e.y-aA.y)^2
if nd==nil or d<nd then near,nd=e,d end
end
local input={x=0,y=0,ax=0,ay=0}if near~=nil then
local dx,dy=near.x-aA.x,near.y-aA.y
local d=P(1,ab(dx*dx+dy*dy))input.ax,input.ay=dx/d,-dy/d
local away=d<90 and-1 or 0.2
local cx,cy=(G.W/2-aA.x)/G.W,(G.H/2-aA.y)/G.H
input.x=dx/d*away+cx+O(aA.frames*0.03)*0.3
input.y=-(dy/d*away+cy)end
return input
end
function G.pic(ai)return{x=ai.x,y=ai.y,aim=ai.aim,foes=ai.foes,bolts=ai.bolts,booms=ai.booms,ships=ai.ships,novas=ai.novas,mult=ai.mult,wave=ai.wave,score=ai.score,over=ai.over,grace=ai.grace,banner=ai.banner,nova=ai.nova,spawns=ai.spawns,frames=ai.frames}end
function G.enc(am)
local out={K.b36(am.x,2),K.b36(am.y,2),K.b36(floor(((am.aim or 0)%(2*math.pi))*100),2),K.b36(am.ships,1),K.b36(am.novas,1),K.b36(am.mult,1),K.b36(min(1295,am.wave),2),(am.over and"1"or"0"),K.b36(min(35,am.grace or 0),1),K.b36(min(35,am.nova or 0),1)}
local ae={}for k=1,min(24,#am.foes)do
local e=am.foes[k]ae[#ae+1]=(G.KIND_CH[e.kind]or"d")..K.b36(e.x,2)..K.b36(e.y,2)end
out[#out+1]=K.b36(#ae,1)out[#out+1]=table.concat(ae)
local ag={}for k=1,min(8,#am.bolts)do
local b=am.bolts[#am.bolts-k+1]ag[#ag+1]=K.b36(b.x,2)..K.b36(b.y,2)end
out[#out+1]=table.concat(ag)return table.concat(out)end
function G.dec(s)if#s<17 then return nil end
local ao={foes={},bolts={},booms={},spawns={},banner=0,frames=0}ao.x,ao.y=K.unb36(s:sub(1,2)),K.unb36(s:sub(3,4))ao.aim=K.unb36(s:sub(5,6))/100
ao.ships,ao.novas,ao.mult=K.unb36(s:sub(7,7)),K.unb36(s:sub(8,8)),K.unb36(s:sub(9,9))ao.wave=K.unb36(s:sub(10,11))ao.over=s:sub(12,12)=="1"ao.grace,ao.nova=K.unb36(s:sub(13,13)),K.unb36(s:sub(14,14))
local n=K.unb36(s:sub(15,15))
local at=16
for _=1,n do
ao.foes[#ao.foes+1]={kind=G.CH_KIND[s:sub(at,at)]or"drift",x=K.unb36(s:sub(at+1,at+2)),y=K.unb36(s:sub(at+3,at+4)),ph=at}at=at+5
end
while at+3<=#s do
ao.bolts[#ao.bolts+1]={x=K.unb36(s:sub(at,at+1)),y=K.unb36(s:sub(at+2,at+3)),vx=1,vy=0}at=at+4
end
return ao
end
G.INK={grid={40,30,90},ship={255,255,255},shipGlow={120,220,255},bolt={255,240,140},drift={90,160,255},hunt={255,80,200},split={160,255,90},small={200,255,150},weave={255,150,60},warn={255,60,80},nova={200,140,255},}
local function ap(C,k,x,y,av,c,a,aI)for i=1,#av do
local p,q=av[i],av[i%#av+1]K.neon(C,x+p[1]*k,y+p[2]*k,x+q[1]*k,y+q[2]*k,aI,c,a)end
end
local function shape(kind,r,ph)
local out={}if kind=="drift"then
for i=0,5 do out[#out+1]={r*R(i*math.pi/3+ph),r*O(i*math.pi/3+ph)}end
elseif kind=="hunt"or kind=="small"then
out={{0,-r},{r*0.7,0},{0,r},{-r*0.7,0}}elseif kind=="split"then
for i=0,9 do
local rr=i%2==0 and r or r*0.45
out[#out+1]={rr*R(i*math.pi/5+ph),rr*O(i*math.pi/5+ph)}end
else
local ca,sa=R(ph*0.5),O(ph*0.5)for _,p in ipairs({{-r,-r*0.4},{r,-r*0.4},{r,r*0.4},{-r,r*0.4}})do
out[#out+1]={p[1]*ca-p[2]*sa,p[1]*sa+p[2]*ca}end
end
return out
end
function G.draw(C,U,x,y,w,h,a,live)
local k=w/G.W
local I=G.INK
local now=get_global_timer~=nil and get_global_timer()or 0
local lw=P(1.2,2.0*k)
local step=25
for gx=0,G.W,step do
local aE=(U.x-gx)*0.02
C.rect(x+(gx+aE)*k,y,P(2,1.2*k),h,I.grid,0.45*a)end
for gy=0,G.H,step do
local aF=(U.y-gy)*0.02
C.rect(x,y+(gy+aF)*k,w,P(2,1.2*k),I.grid,0.45*a)end
for _,s in ipairs(U.spawns or{})do
if(s.at or 0)-(U.frames or 0)<20 and now%6<3 then
C.quad("ring",x+(s.x-10)*k,y+(s.y-10)*k,20*k,20*k,I.warn,0.6*a)end
end
for _,e in ipairs(U.foes or{})do
local spec=G.KINDS[e.kind]or G.KINDS.drift
local c=I[e.kind]or I.drift
ap(C,k,x+e.x*k,y+e.y*k,shape(e.kind,spec.r,(e.ph or 0)+now*0.05),c,a,lw)end
for _,b in ipairs(U.bolts or{})do
local n=P(1,ab((b.vx or 1)^2+(b.vy or 0)^2))
local tx,ty=(b.vx or 1)/n*5,(b.vy or 0)/n*5
K.neon(C,x+(b.x-tx)*k,y+(b.y-ty)*k,x+b.x*k,y+b.y*k,lw,I.bolt,a)end
for _,b in ipairs(U.booms or{})do
local t=(b.t or 0)/24
local c=I[b.c]or I.shipGlow
local r=(b.big and 60 or 22)*t
C.quad("ring",x+(b.x-r)*k,y+(b.y-r)*k,2*r*k,2*r*k,c,(1-t)*a)for s=0,7 do
local an=s*math.pi/4+(b.x%7)
local r0,r1=r*0.5,r*0.9
K.neon(C,x+(b.x+R(an)*r0)*k,y+(b.y+O(an)*r0)*k,x+(b.x+R(an)*r1)*k,y+(b.y+O(an)*r1)*k,lw*0.8,c,(1-t)*a)end
end
if not U.over and((U.grace or 0)<=0 or now%6<4)then
local an=U.aim or 0
local aJ={{9,0},{-6,-6},{-3,0},{-6,6}}
local out={}for _,p in ipairs(aJ)do out[#out+1]={p[1]*R(an)-p[2]*O(an),p[1]*O(an)+p[2]*R(an)}end
C.quad("glow",x+(U.x-14)*k,y+(U.y-14)*k,28*k,28*k,I.shipGlow,0.35*a)ap(C,k,x+U.x*k,y+U.y*k,out,I.ship,a,lw*1.2)end
if(U.nova or 0)>0 then
local t=1-U.nova/20
local r=260*t
C.quad("ring",x+(U.x-r)*k,y+(U.y-r)*k,2*r*k,2*r*k,I.nova,(1-t)*a)end
local s=8*k/32
for l=1,P(0,(U.ships or 1)-1)do
ap(C,k,x+(10+(l-1)*14)*k,y+(G.H-10)*k,{{5,0},{-4,-4},{-4,4}},I.ship,a,lw)end
for l=1,U.novas or 0 do
C.quad("ring",x+(G.W-14-(l-1)*14)*k,y+(G.H-16)*k,10*k,10*k,I.nova,a)end
local aG=OF.lang.fill("x@",tostring(U.mult or 1))K.say(aG,x+w-8*k,y+14*k,s*1.3,I.bolt,a,"right")if(U.banner or 0)>0 then
local word=OF.lang.fill("WAVE @",tostring(U.wave or 1))
local ws=16*k/32
K.say(word,x+w/2,y+h*0.3,ws,I.shipGlow,a*min(1,U.banner/20),"center")end
if not live then K.say(K.fmt(U.score or 0),x+8*k,y+14*k,h/330,I.bolt,a)end
end
G.SOUNDS={shot={file="sound/of_cab_ns_shot.ogg",gain=0.35,fallback="SOUND_MENU_CHANGE_SELECT"},boom={file="sound/of_cab_ns_boom.ogg",gain=0.8,fallback="SOUND_GENERAL_BREAK_BOX"},spawn={file="sound/of_cab_ns_spawn.ogg",gain=0.4,fallback="SOUND_MENU_CHANGE_SELECT"},wave={file="sound/of_cab_ns_wave.ogg",gain=0.9,fallback="SOUND_GENERAL_STAR_APPEARS"},die={file="sound/of_cab_ns_die.ogg",gain=1.0,fallback="SOUND_GENERAL_EXPLOSION6"},nova={file="sound/of_cab_ns_nova.ogg",gain=1.0,fallback="SOUND_GENERAL_EXPLOSION6"},}G.DEF=K.game({smooth={{"x","y","aim"}},blend=function(A,B,u,aB)
local aL=K.copy_pic(A)aL.foes=K.blend_list(A.foes,B.foes,u,8*aB)aL.bolts=K.blend_list(A.bolts,B.bolts,u,18*aB)return aL
end,key="neon",name="Neon Swarm cabinet",title="NEON SWARM",geo="of_cab_neon_geo",tint={120,200,255},W=G.W,H=G.H,new=G.new,step=G.step,pic=G.pic,enc=G.enc,dec=G.dec,draw=G.draw,bot=G.bot,sounds=G.SOUNDS,sound_names={"shot","boom","spawn","wave","die","nova"},hints={{key="Stick",label="Fly"},{key="C",label="Shoot"},{key="B",label="Nova"},{key="Y",label="Step off"}},rate=20000,})
function G.ready()return G.DEF~=nil
end
