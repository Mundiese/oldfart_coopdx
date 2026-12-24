OF=OF or{}
OF.storm=OF.storm or{}
local G=OF.storm
G.KEY="ofStorm"G.PHASES=4
G.GRID,G.SPAN,G.PER_FRAME=640,16000,80
G.DAMAGE_EVERY={60,48,36,15,15}G.ARMS_WEDGE=12
G.GLOW,G.RING_STEP=640,48
G.RING_NOW,G.RING_NEXT="storm","stormnext"G.BAD_FLOOR={[0x0001]=true,[0x000A]=true,[0x0023]=true,[0x002D]=true,[0x0038]=true}
local S={job=nil,said=nil,plan=nil,outFor=0,ringR=nil,nextSet=nil,now={x=0,z=0,r=0,nx=0,nz=0,nr=0,phase=0,closing=false,left=0,final=false}}G.state=S
local function aS(seed)
local s=math.floor(seed or 1)%2147483647
if s<=0 then s=s+2147483646 end
return function()s=(s*48271)%2147483647
return s/2147483647
end
end
function G.schedule(U)U=U or{}
local n=math.max(1,math.min(16,U.players or 16))
local k=0.75+0.25*(n-1)/15
local ak=math.floor((U.lead or 0)+0.5)
local w,s={},{}
local total=ak
for p=1,G.PHASES do
w[p]=math.floor((U.wait or 20)*k+0.5)s[p]=math.floor((U.shrink or 25)*k+0.5)total=total+w[p]+s[p]end
local room=(U.limit or 0)*0.85
if room>0 and total>room then
local f=(room-ak)/math.max(1,total-ak)for p=1,G.PHASES do
w[p]=math.max(4,math.floor(w[p]*f))s[p]=math.max(6,math.floor(s[p]*f))end
end
return ak,w,s
end
function G.make_plan(points,ae,seed)ae=ae or{}if type(points)~="table"or#points==0 then return nil end
local ao=aS(seed)
local mx,mz=0,0
for _,p in ipairs(points)do mx,mz=mx+p.x,mz+p.z end
mx,mz=mx/#points,mz/#points
local al=0
for _,p in ipairs(points)do
local d=(p.x-mx)^2+(p.z-mz)^2
if d>al then al=d end
end
al=math.sqrt(al)
local R={}for _,p in ipairs(points)do
if math.sqrt((p.x-mx)^2+(p.z-mz)^2)<=al*0.5 then R[#R+1]=p end
end
if#R==0 then R=points end
local c=R[math.floor(ao()*#R)+1]
local aT,cz=c.x,c.z
local r0=0
for _,p in ipairs(points)do
local d=(p.x-aT)^2+(p.z-cz)^2
if d>r0 then r0=d end
end
r0=math.min(32000,math.floor(math.sqrt(r0)+400))
local av=math.max(200,math.min(ae.final or 800,r0))
local ab={{x=math.floor(aT),z=math.floor(cz),r=r0}}
local step=(av/r0)^(1/G.PHASES)for p=1,G.PHASES do
local ag=ab[p]
local r=p==G.PHASES and av or math.floor(r0*step^p)
local x,z=ag.x,ag.z
if ae.shift then
local room=math.max(0,ag.r-r)*0.8
for _=1,8 do
local a,d=ao()*2*math.pi,ao()*room
local tx,tz=ag.x+math.sin(a)*d,ag.z+math.cos(a)*d
local near=false
for _,q in ipairs(points)do
if math.abs(q.x-tx)<G.GRID and math.abs(q.z-tz)<G.GRID then near=true break end
end
if near then x,z=math.floor(tx),math.floor(tz)break end
end
end
ab[p+1]={x=x,z=z,r=r}end
local aM,w,s=G.schedule(ae)return{lead=aM,c=ab,w=w,s=s}end
function G.pack(plan)if plan==nil then return nil end
local parts={"1",tostring(plan.lead)}for i=1,G.PHASES+1 do
local c=plan.c[i]parts[#parts+1]=string.format("%.0f,%.0f,%.0f",c.x,c.z,c.r)end
local t={}for p=1,G.PHASES do t[#t+1]=string.format("%.0f,%.0f",plan.w[p],plan.s[p])end
parts[#parts+1]=table.concat(t,",")return table.concat(parts,";")end
function G.unpack(text)if type(text)~="string"or text==""then return nil end
local fields={}for f in string.gmatch(text,"[^;]+")do fields[#fields+1]=f end
if fields[1]~="1"or#fields~=G.PHASES+4 then return nil end
local plan={lead=tonumber(fields[2])or 0,c={},w={},s={}}for i=1,G.PHASES+1 do
local x,z,r=string.match(fields[i+2],"^(%-?%d+),(%-?%d+),(%d+)$")if x==nil then return nil end
plan.c[i]={x=tonumber(x),z=tonumber(z),r=tonumber(r)}end
local p=0
for a,b in string.gmatch(fields[G.PHASES+4],"(%d+),(%d+)")do
p=p+1
plan.w[p],plan.s[p]=tonumber(a),tonumber(b)end
if p~=G.PHASES then return nil end
return plan
end
function G.plan()
local ah=gGlobalSyncTable~=nil and gGlobalSyncTable[G.KEY]or nil
if type(ah)~="string"then ah=nil end
if ah~=S.said then
S.said=ah
S.plan=G.unpack(ah)end
return S.plan
end
function G.active()return G.plan()~=nil
end
function G.at(t,plan)plan=plan or G.plan()
local o=S.now
if plan==nil then o.r=0 return nil end
local at=plan.lead
for p=1,G.PHASES do
local a,b=plan.c[p],plan.c[p+1]o.nx,o.nz,o.nr,o.phase=b.x,b.z,b.r,p
if t<at+plan.w[p]then
o.x,o.z,o.r,o.closing,o.final=a.x,a.z,a.r,false,false
o.left=(at+plan.w[p])-t
return o
end
at=at+plan.w[p]if t<at+plan.s[p]then
local k=(t-at)/math.max(1,plan.s[p])o.x,o.z=a.x+(b.x-a.x)*k,a.z+(b.z-a.z)*k
o.r=a.r+(b.r-a.r)*k
o.closing,o.final=true,false
o.left=(at+plan.s[p])-t
return o
end
at=at+plan.s[p]end
local ad=plan.c[G.PHASES+1]o.x,o.z,o.r,o.nx,o.nz,o.nr=ad.x,ad.z,ad.r,ad.x,ad.z,ad.r
o.phase,o.closing,o.final,o.left=G.PHASES+1,false,true,0
return o
end
function G.now()
local aW=OF.gamemodes
local t=(aW~=nil and type(aW.since_start)=="function")and(aW.since_start()or 0)or 0
return G.at(t)end
function G.outside(o,x,z)if o==nil then return-1 end
return math.sqrt((x-o.x)^2+(z-o.z)^2)-o.r
end
local function aw(x,z)
local find=rawget(_G,"collision_find_floor")if type(find)=="function"then
local s=find(x,20000,z)if s==nil or s.normal==nil or(s.normal.y or 0)<0.7 then return nil end
if G.BAD_FLOOR[s.type or 0]then return nil end
local y=-((s.normal.x or 0)*x+(s.normal.z or 0)*z+(s.originOffset or 0))/s.normal.y
if y<-9000 then return nil end
return y
end
local y=OF.util.optional("find_floor_height",-11000,x,20000,z)if type(y)~="number"or y<-9000 then return nil end
return y
end
G.probe=aw
local function ai()return OF.util.is_host()or OF.util.publishHeld~=nil
end
function G.host_begin(owner,ap)if not ai()then return false end
S.job={owner=owner,opts=ap or{},at=0,pts={},seed=(ap and ap.seed)or math.random(1,2147483000)}return true
end
function G.host_step(budget)
local ay=S.job
if ay==nil then return G.active()end
if not ai()then S.job=nil return false end
local n=math.floor(2*G.SPAN/G.GRID)budget=budget or G.PER_FRAME
while budget>0 and ay.at<n*n do
local i,j=ay.at%n,math.floor(ay.at/n)
local x,z=-G.SPAN+(i+0.5)*G.GRID,-G.SPAN+(j+0.5)*G.GRID
local y=aw(x,z)if y~=nil then ay.pts[#ay.pts+1]={x=x,y=y,z=z}end
ay.at,budget=ay.at+1,budget-1
end
if ay.at<n*n then return false end
S.job=nil
local plan=G.make_plan(ay.pts,ay.opts,ay.seed)if plan==nil then return false end
OF.util.publish(G.KEY,G.pack(plan))return true
end
function G.surveying()return S.job~=nil
end
function G.stop()S.job,S.outFor,S.ringR,S.nextSet=nil,0,nil,nil
if OF.util.is_host()and gGlobalSyncTable~=nil and gGlobalSyncTable[G.KEY]~=nil then
OF.util.publish(G.KEY,nil)end
if OF.ring~=nil and type(OF.ring.clear)=="function"then
OF.ring.clear(G.RING_NOW)
OF.ring.clear(G.RING_NEXT)end
S.said,S.plan=nil,nil
end
function G.tick_local(m)
local o=G.now()if o==nil or m==nil or m.pos==nil then S.outFor=0 return false end
if G.outside(o,m.pos.x,m.pos.z)<=0 then S.outFor=0 return false end
S.outFor=S.outFor+1
local every=G.DAMAGE_EVERY[math.min(o.phase,#G.DAMAGE_EVERY)]or 60
if S.outFor%every~=0 then return false end
local aj=OF.arms
if aj~=nil and type(aj.kit_mode)=="function"and aj.kit_mode()~=nil
and type(aj.hurt_self)=="function"then
return aj.hurt_self(G.ARMS_WEDGE,OF.lang.t("The storm got you"))==true
end
if(m.health or 0)<0x100 then return false end
m.hurtCounter=math.min(255,(m.hurtCounter or 0)+4)if type(play_sound)=="function"and SOUND_MARIO_ATTACKED~=nil and m.marioObj~=nil then
play_sound(SOUND_MARIO_ATTACKED,m.marioObj.header.gfx.cameraToObject)end
return true
end
function G.tick_world()
local aN=OF.ring
if aN==nil or type(aN.set)~="function"then return end
local o=G.now()if o==nil then
if S.ringR~=nil then aN.clear(G.RING_NOW)aN.clear(G.RING_NEXT)S.ringR,S.nextSet=nil,nil end
return
end
local r=math.floor(o.r/G.RING_STEP+0.5)*G.RING_STEP
if S.ringR~=r then
S.ringR=r
aN.set(G.RING_NOW,{x=math.floor(o.x),y=0,z=math.floor(o.z),r=r,colour="violet",mode="wall",glow=G.GLOW,scope="mode",follow=true})end
local want=not o.final and not(o.nr==o.r)
local key=want and(o.nx*7+o.nz*13+o.nr)or false
if S.nextSet~=key then
S.nextSet=key
if want then
aN.set(G.RING_NEXT,{x=o.nx,y=0,z=o.nz,r=o.nr,colour="white",mode="edge",scope="mode",follow=true})else
aN.clear(G.RING_NEXT)end
end
end
local O={key=nil,text=""}
local function X(o)
local key=(o.final and 9 or(o.closing and 2 or 1))*10+o.phase
if O.key==key then return O.text end
O.key=key
if o.final then
O.text=OF.lang.t("Final circle")elseif o.closing then
O.text=OF.lang.t("The circle is closing")else
O.text=OF.lang.t("The circle closes in")end
return O.text
end
G.line_words=X
function G.bearing(o,me)
local vx,vz=0,1
if gLakituState~=nil and gLakituState.pos~=nil and gLakituState.focus~=nil then
local aO=(gLakituState.focus.x or 0)-(gLakituState.pos.x or 0)
local aP=(gLakituState.focus.z or 0)-(gLakituState.pos.z or 0)
local aq=math.sqrt(aO*aO+aP*aP)if aq>0.0001 then vx,vz=aO/aq,aP/aq end
end
local dx,dz=o.x-me.pos.x,o.z-me.pos.z
local aC=dx*vx+dz*vz
local aQ=dx*-vz+dz*vx
return math.atan(-aQ,aC),G.outside(o,me.pos.x,me.pos.z)end
local J={170,90,255}
local function aa(aU,aV,a,size,col,aD)
local az=OF.hud
if djui_hud_render_line==nil or not OF.util.asks(az,"chevron")then return end
local aI=a-math.pi/2
az.chevron(aU,aV,aI,size+2,6,"outline",180)az.chevron(aU,aV,aI,size,4,col,aD)end
local function ax(out)if out<1200 then return OF.lang.t("In the storm - the circle is close")end
if out<4000 then return OF.lang.t("In the storm - run for the circle")end
return OF.lang.t("In the storm - the circle is far off")end
function G.hud(m)
local o=G.now()if o==nil then return false end
local N=OF.hud
if N==nil or not OF.util.asks(N,"screen")then return false end
if OF.util.asks(N,"state_line")then
N.state_line("storm",X(o),{prio=35,tone=o.closing and"warn"or"info",figure=(not o.final)and math.max(0,math.ceil(o.left))or nil,urgent=o.closing})end
m=m or gMarioStates[0]if m==nil or m.pos==nil then return true end
local a,out=G.bearing(o,m)if out<=0 then return true end
if OF.util.asks(N,"blocked")and N.blocked()then return true end
local sw,sh=N.screen()
local aE=0.6+0.4*math.sin((OF.util.optional("get_global_timer",0)or 0)*0.15)djui_hud_set_color(130,60,220,math.floor(70*aE))
local e=math.floor(sh*0.05)djui_hud_render_rect(0,0,sw,e)djui_hud_render_rect(0,sh-e,sw,e)djui_hud_render_rect(0,e,e,sh-2*e)djui_hud_render_rect(sw-e,e,e,sh-2*e)
local text=ax(out)
local cx,cy=sw/2,math.floor(sh*0.22)if OF.util.asks(OF.edgehud,"on")and OF.edgehud.on()and OF.edge~=nil then
local C=OF.edge
local u=C.unit()
local w,h=560*u,84*u
C.begin(1,u)C.para(cx-w/2,cy-h/2,w,h,14*u,C.INK,0.9)C.para_slice(cx-w/2,cy-h/2,w,h,14*u,0,8*u,J,1)C.text(C.fit(text,0.42*u,w-130*u),cx-w/2+110*u,cy-14*u,0.42*u,C.PAPER,1)C.finish()aa(cx-w/2+56*u,cy,a,26*u,C.PAPER,255)else
local _,_,aF=N.cap("body",1,"Ag")
local pad=N.S~=nil and N.S.s3 or 8
local w=520
local h=aF+pad*2+8
N.plate(cx-w/2,cy-h/2,w,h,{strip="bad"})N.text_mid(N.fit(text,"body",w-90),cx-w/2+70,cy,"body","ink",255,"left")aa(cx-w/2+36,cy,a,18,N.C.bad,255)end
return true
end
local aJ=48
local function T(am,aX,aY,a0,x,z,r,col,aG,aH)
local px,py,aK=nil,nil,false
djui_hud_set_color(col[1],col[2],col[3],aG)for k=0,aJ do
local aL=k/aJ*2*math.pi
local sx,sy=am(x+math.sin(aL)*r,z+math.cos(aL)*r)
local inside=(sx-aX)^2+(sy-aY)^2<=a0*a0
if px~=nil and inside and aK then djui_hud_render_line(px,py,sx,sy,aH)end
px,py,aK=sx,sy,inside
end
end
function G.draw_map(P,aA,aB,aR)if djui_hud_render_line==nil then return false end
local o=G.now()if o==nil then return false end
if not o.final and o.nr~=o.r then
T(P,aA,aB,aR,o.nx,o.nz,o.nr,OF.hud.C.ink,200,1.5)end
T(P,aA,aB,aR,o.x,o.z,o.r,J,255,2.5)
local aZ,a_=P(o.x,o.z)
local dx,dy=aZ-aA,a_-aB
local l=math.sqrt(dx*dx+dy*dy)if l>aR and l>0.01 then
dx,dy=dx/l,dy/l
djui_hud_set_color(J[1],J[2],J[3],255)djui_hud_render_line(aA+dx*(aR-9),aB+dy*(aR-9),aA+dx*(aR+3),aB+dy*(aR+3),4)end
djui_hud_set_rotation(0,0,0)return true
end
function G.ready()return true end
