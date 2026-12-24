OF=OF or{}
OF.cabvolley=OF.cabvolley or{}
local G=OF.cabvolley
local K=OF.cabinet
local floor,min,O,X,ao,aC,aI,aJ=math.floor,math.min,math.max,math.abs,math.sqrt,math.sin,math.cos,math.rad
G.W,G.H=400,300
G.COLS,G.ROWS=7,8
G.CELL=30
G.FX=(G.W-G.COLS*G.CELL)/2
G.FY=14
G.FLOOR=G.FY+(G.ROWS+1)*G.CELL
G.R=3.5
G.SPEED=330
G.HURRY_AFTER=5*30
G.GAP=3
G.SUB=4
G.AIM_MIN,G.AIM_MAX=12,168
G.AIM_RATE=2.4
G.AIM_FINE=0.5
G.RING_R=7
G.RING=-1
G.MOST_FLYING=6
G.DT=1/30
local function aa(r,c)return(r-1)*G.COLS+c end
local function R(i)
local r,c=floor((i-1)/G.COLS)+1,(i-1)%G.COLS+1
local aK,aL=G.FX+(c-1)*G.CELL,G.FY+(r-1)*G.CELL
return aK+1,aL+1,aK+G.CELL-1,aL+G.CELL-1
end
G.cell_box=R
local function U(az)
local free={}for c=1,G.COLS do free[c]=c end
local function take()
local k=floor(K.rand(az)*#free)+1
return table.remove(free,k)end
az.cells[aa(1,take())]=G.RING
local n=1+floor(K.rand(az)*min(G.COLS-1,2+floor(az.turn/3)))for _=1,n do
local c=take()if c==nil then break end
az.cells[aa(1,c)]=(az.turn>3 and K.rand(az)<0.22)and 2*az.turn or az.turn
end
end
local function ab(aV)for c=1,G.COLS do
local v=aV.cells[aa(G.ROWS,c)]or 0
if v>0 then return false end
end
for r=G.ROWS,2,-1 do
for c=1,G.COLS do aV.cells[aa(r,c)]=aV.cells[aa(r-1,c)]or 0 end
end
for c=1,G.COLS do aV.cells[aa(1,c)]=0 end
return true
end
function G.new(seed)
local aM={r=seed or 1,frames=0,score=0,over=false,turn=1,balls=1,gain=0,lx=G.W/2,aim=90,phase="aim",fly={},toLaunch=0,launchAt=0,volleyAt=0,cells={},heard={},flash=0,nx=nil}for i=1,G.COLS*G.ROWS do aM.cells[i]=0 end
U(aM)ab(aM)U(aM)return aM
end
local function J()return G.FLOOR-G.R end
local function ah(x)return O(G.FX+G.R+1,min(G.FX+G.COLS*G.CELL-G.R-1,x))end
local function ai(aN)
local a=aJ(aN)return aI(a),-aC(a)end
local function ak(b)
local v=ao(b.vx*b.vx+b.vy*b.vy)if v<1 then return end
if X(b.vy)<v*0.12 then
b.vy=(b.vy<0 and-1 or 1)*v*0.12
b.vx=(b.vx<0 and-1 or 1)*ao(O(0,v*v-b.vy*b.vy))end
end
local function aO(aD,i)aD.cells[i]=aD.cells[i]-1
aD.score=aD.score+1
aD.heard.hit=true
if aD.cells[i]<=0 then aD.cells[i]=0 aD.heard.gone=true end
end
local function blocks(aH,b)
local c0=floor((b.x-G.R-G.FX)/G.CELL)+1
local c1=floor((b.x+G.R-G.FX)/G.CELL)+1
local r0=floor((b.y-G.R-G.FY)/G.CELL)+1
local r1=floor((b.y+G.R-G.FY)/G.CELL)+1
local best,bd,aq,av=nil,0,0,0
for r=O(1,r0),min(G.ROWS,r1)do
for c=O(1,c0),min(G.COLS,c1)do
local i=aa(r,c)
local v=aH.cells[i]or 0
if v==G.RING then
local aX,aY=G.FX+(c-0.5)*G.CELL,G.FY+(r-0.5)*G.CELL
if(b.x-aX)^2+(b.y-aY)^2<(G.R+G.RING_R)^2 then
aH.cells[i]=0
aH.gain=aH.gain+1
aH.heard.ring=true
end
elseif v>0 then
local aP,aQ,aR,aS=R(i)
local qx,qy=O(aP,min(aR,b.x)),O(aQ,min(aS,b.y))
local dx,dy=b.x-qx,b.y-qy
local d2=dx*dx+dy*dy
local T,nx,ny
if d2>1e-9 then
if d2<G.R*G.R then
local d=ao(d2)T,nx,ny=G.R-d,dx/d,dy/d
end
else
local l,rr,t,bo=b.x-aP,aR-b.x,b.y-aQ,aS-b.y
local m=min(l,rr,t,bo)T=m+G.R
if m==l then nx,ny=-1,0 elseif m==rr then nx,ny=1,0 elseif m==t then nx,ny=0,-1
else nx,ny=0,1 end
end
if T~=nil and T>bd then best,bd,aq,av=i,T,nx,ny end
end
end
end
if best==nil then return end
b.x,b.y=b.x+aq*bd,b.y+av*bd
local vn=b.vx*aq+b.vy*av
if vn<0 then b.vx,b.vy=b.vx-2*vn*aq,b.vy-2*vn*av end
ak(b)aO(aH,best)end
local function am(aW,b,dt)b.x,b.y=b.x+b.vx*dt,b.y+b.vy*dt
local xl,xr=G.FX+G.R,G.FX+G.COLS*G.CELL-G.R
if b.x<xl then b.x,b.vx=xl,X(b.vx)aW.heard.wall=true end
if b.x>xr then b.x,b.vx=xr,-X(b.vx)aW.heard.wall=true end
if b.y<G.FY+G.R then b.y,b.vy=G.FY+G.R,X(b.vy)aW.heard.wall=true end
blocks(aW,b)if b.vy>0 and b.y>=J()then
b.y=J()return true
end
return false
end
local function aF(aA)aA.phase,aA.toLaunch,aA.launchAt,aA.volleyAt,aA.gain,aA.nx="fly",aA.balls,0,aA.frames,0,nil
aA.heard.fire=true
end
local function ap(aj)aj.balls=aj.balls+aj.gain
aj.gain=0
aj.lx=ah(aj.nx or aj.lx)aj.nx=nil
aj.fly,aj.toLaunch={},0
aj.phase="aim"aj.turn=aj.turn+1
aj.score=aj.score+10
if not ab(aj)then
aj.over=true
return
end
U(aj)aj.heard.turn=true
aj.flash=8
end
function G.step(N,input)N.frames=N.frames+1
if N.flash>0 then N.flash=N.flash-1 end
if N.over then return end
if N.phase=="aim"then
local turn=-(input.x or 0)if X(turn)<0.15 then turn=0 end
N.aim=N.aim+turn*G.AIM_RATE
if input.pl and X(input.x or 0)<0.5 then N.aim=N.aim+G.AIM_FINE end
if input.pr and X(input.x or 0)<0.5 then N.aim=N.aim-G.AIM_FINE end
N.aim=O(G.AIM_MIN,min(G.AIM_MAX,N.aim))if input.ap then aF(N)end
return
end
if N.toLaunch>0 and N.frames-N.launchAt>=G.GAP then
local dx,dy=ai(N.aim)N.fly[#N.fly+1]={x=N.lx,y=J(),vx=dx*G.SPEED,vy=dy*G.SPEED}N.toLaunch=N.toLaunch-1
N.launchAt=N.frames
end
if input.bp then
N.toLaunch=0
N.fly={}N.heard.back=true
end
local quick=(N.frames-N.volleyAt)>=G.HURRY_AFTER and 2 or 1
local n=G.SUB*quick
for _=1,n do
for k=#N.fly,1,-1 do
if am(N,N.fly[k],G.DT/G.SUB)then
if N.nx==nil then N.nx=N.fly[k].x end
table.remove(N.fly,k)end
end
end
if N.toLaunch<=0 and#N.fly==0 then ap(N)end
end
function G.bot(aE)if aE.phase~="aim"then return{x=0}end
aE.botAim=aE.botAim or(25+K.rand(aE)*130)
local d=aE.botAim-aE.aim
if X(d)<2 and aE.frames%20==0 then
aE.botAim=nil
return{x=0,ap=true}end
return{x=O(-1,min(1,-d/6))}end
function G.aim_line(aZ)
local out={}
local x,y=aZ.lx,J()
local dx,dy=ai(aZ.aim)
local P=0
for s=1,60 do
x,y=x+dx*9,y+dy*9
if x<G.FX+G.R or x>G.FX+G.COLS*G.CELL-G.R then
if P>0 then break end
P=P+1
dx=-dx
x=O(G.FX+G.R,min(G.FX+G.COLS*G.CELL-G.R,x))end
if y<G.FY+G.R then break end
local c,r=floor((x-G.FX)/G.CELL)+1,floor((y-G.FY)/G.CELL)+1
if r>=1 and r<=G.ROWS and c>=1 and c<=G.COLS and(aZ.cells[aa(r,c)]or 0)>0 then break end
out[#out+1]={x,y}if P>0 and s>6 and#out>40 then break end
end
return out
end
function G.pic(aw)return{cells=aw.cells,fly=aw.fly,lx=aw.lx,aim=aw.aim,phase=aw.phase,balls=aw.balls,toLaunch=aw.toLaunch,turn=aw.turn,score=aw.score,over=aw.over,flash=aw.flash,nx=aw.nx}end
function G.enc(aB)
local w={}for i=1,G.COLS*G.ROWS do
local v=aB.cells[i]or 0
w[i]=v==G.RING and"zz"or K.b36(min(1294,O(0,v)),2)end
local ax={}for k=1,min(G.MOST_FLYING,#(aB.fly or{}))do
local b=aB.fly[k]ax[#ax+1]=K.b36(b.x,2)..K.b36(b.y+20,2)end
return table.concat(w)..K.b36(aB.lx,2)..K.b36(aB.aim*5,2)..K.b36(aB.turn,2)..K.b36(aB.balls,2)..(aB.phase=="fly"and"f"or"a")..(aB.over and"1"or"0")..table.concat(ax)end
function G.dec(s)
local n=G.COLS*G.ROWS
if#s<2*n+10 then return nil end
local ay={cells={},fly={},flash=0,toLaunch=0}for i=1,n do
local t=s:sub(2*i-1,2*i)ay.cells[i]=t=="zz"and G.RING or K.unb36(t)end
local at=2*n+1
ay.lx=K.unb36(s:sub(at,at+1));at=at+2
ay.aim=K.unb36(s:sub(at,at+1))/5;at=at+2
ay.turn=K.unb36(s:sub(at,at+1));at=at+2
ay.balls=K.unb36(s:sub(at,at+1));at=at+2
ay.phase=s:sub(at,at)=="f"and"fly"or"aim";at=at+1
ay.over=s:sub(at,at)=="1";at=at+1
while at+3<=#s do
ay.fly[#ay.fly+1]={x=K.unb36(s:sub(at,at+1)),y=K.unb36(s:sub(at+2,at+3))-20}at=at+4
end
return ay
end
G.INK={field={14,16,34},wall={90,100,150},ball={250,250,240},aim={220,235,255},ring={120,255,150},num={255,255,255},floor={255,150,60},side={170,180,220},ramp={{70,200,255},{90,230,160},{250,220,70},{255,150,60},{255,80,120},{200,90,255}},}
local function ae(v,turn)
local t=min(1,v/O(1,2*(turn or 1)))
local al=G.INK.ramp
local f=t*(#al-1)+1
local i=min(#al-1,floor(f))
local u=f-i
local a,b=al[i],al[i+1]return{a[1]+(b[1]-a[1])*u,a[2]+(b[2]-a[2])*u,a[3]+(b[3]-a[3])*u}end
function G.draw(C,ag,x,y,w,h,a,live)
local k=w/G.W
local I=G.INK
local now=get_global_timer~=nil and get_global_timer()or 0
local fx,fw=x+G.FX*k,G.COLS*G.CELL*k
C.rect(fx,y+G.FY*k,fw,(G.FLOOR-G.FY)*k,I.field,0.9*a)C.rect(fx-2*k,y+(G.FY-2)*k,2*k,(G.FLOOR-G.FY+2)*k,I.wall,a)C.rect(fx+fw,y+(G.FY-2)*k,2*k,(G.FLOOR-G.FY+2)*k,I.wall,a)C.rect(fx-2*k,y+(G.FY-2)*k,fw+4*k,2*k,I.wall,a)C.rect(fx,y+G.FLOOR*k,fw,1.5*k,I.floor,0.8*a)
local ns=9*k/32
for i=1,G.COLS*G.ROWS do
local v=ag.cells[i]or 0
local x0,y0,x1,y1=R(i)if v>0 then
local c=ae(v,ag.turn)C.rect(x+x0*k,y+y0*k,(x1-x0)*k,(y1-y0)*k,c,a)C.rect(x+x0*k,y+y0*k,(x1-x0)*k,3*k,{min(255,c[1]+60),min(255,c[2]+60),min(255,c[3]+60)},a)K.say(tostring(v),x+(x0+x1)/2*k,y+(y0+y1)/2*k,ns,I.num,a,"center")elseif v==G.RING then
local cx,cy=x+(x0+x1)/2*k,y+(y0+y1)/2*k
local ad=1+0.12*aC(now*0.25+i)C.quad("disc",cx-G.RING_R*ad*k,cy-G.RING_R*ad*k,2*G.RING_R*ad*k,2*G.RING_R*ad*k,I.ring,a)C.quad("disc",cx-(G.RING_R-2.2)*k,cy-(G.RING_R-2.2)*k,2*(G.RING_R-2.2)*k,2*(G.RING_R-2.2)*k,I.field,a)K.say("+1",cx,cy,6*k/32,I.ring,a,"center")end
end
if ag.phase~="fly"and not ag.over then
for n,d in ipairs(G.aim_line(ag))do
local aG=O(0.25,1-n/50)C.quad("disc",x+(d[1]-1.3)*k,y+(d[2]-1.3)*k,2.6*k,2.6*k,I.aim,aG*a)end
end
for _,b in ipairs(ag.fly or{})do K.dot(C,x+b.x*k,y+b.y*k,G.R*k,I.ball,a)end
if ag.phase~="fly"or(ag.toLaunch or 0)>0 then
K.dot(C,x+ag.lx*k,y+J()*k,G.R*k,I.ball,a)end
if ag.nx~=nil then K.dot(C,x+ag.nx*k,y+J()*k,G.R*k,I.ball,0.6*a)end
local aT="x"..tostring(ag.phase=="fly"and(ag.toLaunch or 0)or(ag.balls or 1))K.say(aT,x+ah(ag.lx)*k,y+(G.FLOOR+8)*k,7*k/32,I.side,0.9*a,"center")
local ss=8*k/32
K.say(OF.lang.t("TURN"),x+G.FX/2*k,y+60*k,ss,I.side,0.8*a,"center")K.say(tostring(ag.turn or 1),x+G.FX/2*k,y+84*k,14*k/32,I.num,a,"center")K.say(OF.lang.t("BALLS"),x+(G.W-G.FX/2)*k,y+60*k,ss,I.side,0.8*a,"center")K.say(tostring(ag.balls or 1),x+(G.W-G.FX/2)*k,y+84*k,14*k/32,I.ring,a,"center")if(ag.flash or 0)>0 then C.rect(fx,y+G.FY*k,fw,(G.FLOOR-G.FY)*k,I.aim,0.06*a*ag.flash/8)end
if not live then K.say(K.fmt(ag.score or 0),x+8*k,y+20*k,h/330,I.ring,a)end
if live and ag.phase~="fly"and not ag.over and(ag.turn or 1)<=2 and now%40<28 then
K.say(OF.lang.t("AIM, THEN FIRE"),x+w/2,y+(G.FLOOR-40)*k,8*k/32,C.ACC,a,"center")end
end
G.SOUNDS={fire={file="sound/of_cab_bb_launch.ogg",gain=0.7,fallback="SOUND_ACTION_SPIN"},hit={file="sound/of_cab_bb_paddle.ogg",gain=0.5,fallback="SOUND_ACTION_BOUNCE_OFF_OBJECT"},gone={file="sound/of_cab_bb_brick.ogg",gain=0.8,fallback="SOUND_GENERAL_BREAK_BOX"},wall={file="sound/of_cab_bb_wall.ogg",gain=0.35,fallback="SOUND_MENU_CHANGE_SELECT"},ring={file="sound/of_cab_bb_power.ogg",gain=0.8,fallback="SOUND_GENERAL_COLLECT_1UP"},turn={file="sound/of_cab_bb_metal.ogg",gain=0.6,fallback="SOUND_ACTION_METAL_STEP"},back={file="sound/of_cab_bb_lose.ogg",gain=0.5,fallback="SOUND_MENU_CHANGE_SELECT"},}G.DEF=K.game({smooth={{"lx","aim"}},blend=function(A,B,u,aU)
local a_=K.copy_pic(A)a_.fly=K.blend_list(A.fly,B.fly,u,16*aU)return a_
end,key="volley",name="Block Volley cabinet",title="BLOCK VOLLEY",geo="of_cab_volley_geo",tint={90,200,255},W=G.W,H=G.H,new=G.new,step=G.step,pic=G.pic,enc=G.enc,dec=G.dec,draw=G.draw,bot=G.bot,sounds=G.SOUNDS,sound_names={"fire","hit","gone","wall","ring","turn","back"},hints={{key="Stick",label="Aim"},{key="A",label="Fire"},{key="B",label="Call back"},{key="Y",label="Step off"}},rate=4000,})
function G.ready()return G.DEF~=nil
end
