OF=OF or{}
OF.botbrain=OF.botbrain or{}
local G=OF.botbrain
local K={}G.K=K
K.MOST=12
K.THINK_EVERY=6
K.THINK_MOST=3
K.DIRS=16
K.SLACK=0.08
K.NAMES={"Mochi","Pebble","Biscuit","Noodle","Pudding","Sprout","Bramble","Tofu","Wobble","Juniper","Clover","Pickle","Dumpling","Marble","Truffle","Waffle"}K.COLOURS={{236,120,120},{110,178,236},{236,214,110},{128,214,140},{236,156,92},{180,146,236},{110,214,210},{236,146,200},{200,220,110},{214,110,156},{110,200,170},{236,190,160},}K.TAG=" (bot)"K.CHOICES={{key="off",name="off",help="only the players"},{key="f6",name="fill to 6",help="bots fill the field to six",fill=6},{key="f8",name="fill to 8",help="bots fill the field to eight",fill=8},{key="f12",name="fill to 12",help="bots fill the field to twelve",fill=12},{key="a4",name="4 more",help="four bots join the round, whoever plays",add=4},}K.ALIASES={a2="f6",a6="f6",a8="f8"}K.AIM_WORST,K.AIM_BEST=16,6
K.REACT_WORST,K.REACT_BEST=12,4
function G.option_row()return{key="bots",name="Bots",help="computer players on the field - never in sides",aliases=K.ALIASES,choices=K.CHOICES}end
function G.choice(key)key=K.ALIASES[key]or key
for _,c in ipairs(K.CHOICES)do if c.key==key then return c end end
return K.CHOICES[1]end
function G.wanted(key,aw)
local c=G.choice(key)if c.add~=nil then return math.min(K.MOST,c.add)end
if c.fill~=nil then return math.max(0,math.min(K.MOST,c.fill-(aw or 0)))end
return 0
end
function G.fills(key)return G.choice(key).fill~=nil
end
function G.name(aG,seed)
local n=#K.NAMES
return K.NAMES[((aG-1+(seed or 0))%n)+1]end
function G.board_name(aH,seed)return G.name(aH,seed)..K.TAG
end
function G.colour(aI)
local c=K.COLOURS[((aI-1)%#K.COLOURS)+1]return c[1],c[2],c[3]end
function G.rand(b)b.rng=(b.rng*1103515245+12345)%2147483648
return b.rng/2147483648
end
function G.wobble(b)return(G.rand(b)+G.rand(b)+G.rand(b))/1.5-1
end
function G.brain(ah,seed)
local b={slot=ah,rng=((seed or 1)*7919+ah*104729)%2147483648+1}for _=1,3 do G.rand(b)end
b.skill=0.35+0.5*G.rand(b)b.aim=K.AIM_WORST+(K.AIM_BEST-K.AIM_WORST)*b.skill
b.react=math.floor(K.REACT_WORST+(K.REACT_BEST-K.REACT_WORST)*b.skill+0.5)b.phase=(ah-1)%K.THINK_EVERY
b.dx,b.dz,b.push=0,-1,1
b.first={}b.interest,b.danger={},{}b.thinks=0
return b
end
function G.due(b,frame,aD)if(aD or 0)>=K.THINK_MOST then return false end
if b.lastAt==nil or b.urgent or frame-b.lastAt>=K.THINK_EVERY*2 then return true end
return frame%K.THINK_EVERY==b.phase
end
K.DX,K.DZ={},{}for i=1,K.DIRS do
local a=(i-1)*2*math.pi/K.DIRS
K.DX[i],K.DZ[i]=math.sin(a),-math.cos(a)end
function G.clear(b)for i=1,K.DIRS do b.interest[i],b.danger[i]=0,0 end
end
function G.toward(map,dx,dz,ae,wide,av)
local d=math.sqrt(dx*dx+dz*dz)if d<1e-6 or ae<=0 then return end
dx,dz=dx/d,dz/d
wide=wide or 0
for i=1,K.DIRS do
local aF=K.DX[i]*dx+K.DZ[i]*dz
if aF>wide then
local v=ae*(aF-wide)/(1-wide)if av then
if v>map[i]then map[i]=v end
else
map[i]=map[i]+v
end
end
end
end
function G.choose(b)
local least=math.huge
for i=1,K.DIRS do if b.danger[i]<least then least=b.danger[i]end end
local best,am=1,-math.huge
for i=1,K.DIRS do
if b.danger[i]<=least+K.SLACK then
local v=b.interest[i]+0.06*(K.DX[i]*b.dx+K.DZ[i]*b.dz)-0.5*b.danger[i]if v>am then best,am=i,v end
end
end
local l,r=((best-2)%K.DIRS)+1,(best%K.DIRS)+1
local wl=b.danger[l]<=least+K.SLACK and math.max(0,b.interest[l])or 0
local wr=b.danger[r]<=least+K.SLACK and math.max(0,b.interest[r])or 0
local wb=math.max(1e-3,b.interest[best])
local dx=K.DX[best]*wb+K.DX[l]*wl*0.5+K.DX[r]*wr*0.5
local dz=K.DZ[best]*wb+K.DZ[l]*wl*0.5+K.DZ[r]*wr*0.5
local d=math.sqrt(dx*dx+dz*dz)if d<1e-6 then return K.DX[best],K.DZ[best],b.danger[best]end
return dx/d,dz/d,b.danger[best]end
function G.turn(dx,dz,aN)
local a=aN*math.pi/180
local c,s=math.cos(a),math.sin(a)return dx*c-dz*s,dx*s+dz*c
end
function G.aim_off(b,dx,dz,share)return G.turn(dx,dz,G.wobble(b)*b.aim*(share or 1))end
function G.seen_long(b,owner,frame)
local f=b.first[owner]if f==nil or frame-f.last>30 then
f={at=frame,last=frame}b.first[owner]=f
end
f.last=frame
return frame-f.at>=b.react
end
function G.forget_old(b,frame)for owner,f in pairs(b.first)do
if frame-f.last>60 then b.first[owner]=nil end
end
end
function G.edge(b,x,z,cx,cz,half,U,near,ax)for i=1,K.DIRS do
local dx,dz=K.DX[i],K.DZ[i]
local room
if U~=nil then
local ox,oz=x-cx,z-cz
local bq=ox*dx+oz*dz
local c=ox*ox+oz*oz-U*U
local ay=bq*bq-c
room=ay>0 and(-bq+math.sqrt(ay))or 0
else
local rx=dx>1e-6 and(cx+half-x)/dx or(dx<-1e-6 and(cx-half-x)/dx or math.huge)
local rz=dz>1e-6 and(cz+half-z)/dz or(dz<-1e-6 and(cz-half-z)/dz or math.huge)room=math.min(rx,rz)end
if room<near then
local v=(ax or 1)*(1-math.max(0,room)/near)if v>b.danger[i]then b.danger[i]=v end
end
end
end
function G.orb_think(b,v)G.clear(b)b.thinks,b.lastAt=b.thinks+1,v.frame
b.split=false
local x,z=v.x,v.z
local ao=v.eat
local J,N,X=0,nil,math.huge
local ai=0.6+0.8*b.skill
for _,q in ipairs(v.others)do
local dx,dz=q.x-x,q.z-z
local d=math.sqrt(dx*dx+dz*dz)
local edge=d-q.r-v.r1
if q.m>=v.ms*ao*0.92 then
local R=260+v.r1*0.5
if q.m*0.5>=v.ms*ao then R=R+(v.lunge+v.lungePer*q.r*0.7)*0.9 end
if edge<R and(G.seen_long(b,q.owner,v.frame)or edge<120)then
local O=1-math.max(0,edge)/R
O=O*O
G.toward(b.danger,dx,dz,O,-0.2,true)if O>J then J=O end
end
elseif not q.shield and v.m1>=q.m*ao*1.08 then
local aj=ai*q.m/(d+150)if v.m1>q.m*2.5 and d>700 then aj=aj*0.3 end
G.toward(b.interest,dx,dz,aj*4,0.2)if d<X then N,X=q,d end
elseif q.m>=v.ms*0.85 and d<q.r+v.r1+120 then
G.toward(b.danger,dx,dz,0.15,0.3,true)end
end
for _,p in ipairs(v.pellets)do
local dx,dz=p.x-x,p.z-z
local d=math.sqrt(dx*dx+dz*dz)G.toward(b.interest,dx,dz,(p.v or 1)*6/(d+220),0.3)end
for _,t in ipairs(v.thorns or{})do
local dx,dz=t.x-x,t.z-z
local d=math.sqrt(dx*dx+dz*dz)if v.m1>v.thornMass*0.9 then
local ap=v.r1+v.thornR+220
if d<ap then G.toward(b.danger,dx,dz,0.9*(1-d/ap),0.1,true)end
elseif J>0.2 and d<1400 then
G.toward(b.interest,dx,dz,J*1.5/(1+d/400),0.3)end
end
G.edge(b,x,z,v.cx,v.cz,v.half,nil,v.r1+380,0.95)G.toward(b.interest,v.cx-x,v.cz-z,0.02,-0.5)
local dx,dz,aJ=G.choose(b)dx,dz=G.aim_off(b,dx,dz,aJ>0.25 and 0.4 or 1)b.dx,b.dz,b.push=dx,dz,1
if N~=nil and v.pieces*2<=math.min(4,v.most)and v.m1>=v.splitMin and J<0.05
and(b.splitAt==nil or v.frame-b.splitAt>120)then
local half=v.m1*0.5
local aE=(v.lunge+v.lungePer*math.sqrt(half)*18)*0.85
if half>=N.m*ao*1.12 and X-N.r<aE and G.rand(b)<0.25+0.45*b.skill then
local aK,aL=N.x-x,N.z-z
local d=math.max(1,math.sqrt(aK*aK+aL*aL))b.dx,b.dz=G.aim_off(b,aK/d,aL/d,0.6)b.split,b.splitAt=true,v.frame
end
end
if b.thinks%20==0 then G.forget_old(b,v.frame)end
return b
end
function G.yaw_of(dx,dz)return math.floor(math.atan(dx,dz)*0x8000/math.pi)&0xFFFF
end
local az,aA={},{}
function G.arc(x,z,yaw,want,turn,speed,frames,steps)
local per=frames/steps
local y=yaw
for k=1,steps do
local d=((want-y+0x8000)&0xFFFF)-0x8000
local most=turn*per
if d>most then d=most elseif d<-most then d=-most end
local aO=math.floor(y+d*0.5)&0xFFFF
y=math.floor(y+d)&0xFFFF
local a=aO*math.pi/0x8000
x,z=x+math.sin(a)*speed*per,z+math.cos(a)*speed*per
az[k],aA[k]=x,z
end
return az,aA
end
K.COIL_STEPS=6
K.COIL_AHEAD=24
function G.coil_think(b,v)G.clear(b)b.thinks,b.lastAt,b.urgent=b.thinks+1,v.frame,false
local x,z,w=v.x,v.z,v.w
local P=w*v.headShare
local ag=w*1.4+40
local steps=K.COIL_STEPS
local n=v.n
for _,h in ipairs(v.heads)do
local a=h.yaw*math.pi/0x8000
local aR,aS=math.sin(a),math.cos(a)for t=3,18,3 do
n=n+1
v.px[n],v.pz[n],v.pw[n]=h.x+aR*h.speed*t,h.z+aS*h.speed*t,h.w
end
end
local aM=(ag+P+160)^2
for i=1,K.DIRS do
local want=G.yaw_of(K.DX[i],K.DZ[i])
local aT,aU=G.arc(x,z,v.yaw,want,v.turn,v.speed,K.COIL_AHEAD,steps)
local ab=0
for k=1,steps do
local sx,sz=aT[k],aU[k]
local near=math.huge
for j=1,n do
local dx,dz=v.px[j]-sx,v.pz[j]-sz
local d2=dx*dx+dz*dz
if d2<aM then
local d=math.sqrt(d2)-P-v.pw[j]*v.bodyShare
if d<near then near=d end
end
end
local aP,aQ=sx-v.cx,sz-v.cz
local out=v.radius-w*0.3-math.sqrt(aP*aP+aQ*aQ)if out<near then near=out end
local aB=1-0.5*(k-1)/(steps-1)
local ak=(1-math.max(0,near)/ag)*aB
if near<=0 then ak=aB end
if ak>ab then ab=ak end
end
b.danger[i]=ab
end
local aa,T=nil,math.huge
for _,h in ipairs(v.heads)do
local hx,hz=h.x-x,h.z-z
local d=math.sqrt(hx*hx+hz*hz)if d<900 and(G.seen_long(b,h.owner,v.frame)or d<200)then
local a=h.yaw*math.pi/0x8000
local fx,fz=h.x+math.sin(a)*h.speed*12,h.z+math.cos(a)*h.speed*12
local ex,ez=fx-x,fz-z
local ed=math.sqrt(ex*ex+ez*ez)
local aq=1-math.min(1,ed/(300+h.w*2))if aq>0 then G.toward(b.danger,ex,ez,aq*0.8,0.2,true)end
if h.mass<v.mass*0.85 and d<700 and d<T then aa,T=h,d end
end
end
for _,p in ipairs(v.pellets)do
local dx,dz=p.x-x,p.z-z
local d=math.sqrt(dx*dx+dz*dz)G.toward(b.interest,dx,dz,(p.v or 1)*5/(d+180),0.35)end
if aa~=nil and G.rand(b)<0.3+0.5*b.skill then
local a=aa.yaw*math.pi/0x8000
local aC=160+T*0.5
local tx,tz=aa.x+math.sin(a)*aC-x,aa.z+math.cos(a)*aC-z
G.toward(b.interest,tx,tz,0.6+0.6*b.skill,0.4)b.hunting=true
else
b.hunting=false
end
G.toward(b.interest,v.cx-x,v.cz-z,0.015,-0.5)
local dx,dz,ad=G.choose(b)dx,dz=G.aim_off(b,dx,dz,ad>0.3 and 0.35 or 1)b.dx,b.dz=dx,dz
b.want=G.yaw_of(dx,dz)b.sprintFor=math.max(0,(b.sprintFor or 0)-K.THINK_EVERY)if(b.sprintFor or 0)<=0 and v.mass>v.sprintMin+8 and ad<0.15
and(b.sprintRest==nil or v.frame-b.sprintRest>90)then
local al=0
for _,p in ipairs(v.pellets)do
if(p.v or 1)>=2 and(p.x-x)*dx+(p.z-z)*dz>0 then al=al+p.v end
end
if al>=8 or(b.hunting and T<450)or ad>0.05 and G.rand(b)<0.3 then
b.sprintFor=24+math.floor(G.rand(b)*24)b.sprintRest=v.frame+b.sprintFor
end
end
if ad>=0.5 then b.sprintFor=0 end
b.sprint=b.sprintFor>0
if b.thinks%20==0 then G.forget_old(b,v.frame)end
return b
end
function G.ready()return true end
