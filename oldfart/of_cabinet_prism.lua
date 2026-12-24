OF=OF or{}
OF.cabprism=OF.cabprism or{}
local G=OF.cabprism
local K=OF.cabinet
local floor,min,aa,al,ba,aX,aY,aZ=math.floor,math.min,math.max,math.abs,math.sqrt,math.sin,math.cos,math.rad
G.W,G.H=400,300
G.COLS=10
G.ROWS=12
G.R=9
G.D=2*G.R
G.RH=G.D*0.8660254
G.FX=(G.W-G.COLS*G.D)/2
G.FY=14
G.LY=268
G.DEATH=G.FY+G.R+(G.ROWS-1)*G.RH-G.R
G.SPEED=420
G.SUB=6
G.STICK=0.82
G.AIM_MIN,G.AIM_MAX=12,168
G.AIM_RATE=2.4
G.AIM_FINE=0.5
G.START_ROWS=5
G.DROP_EVERY=8
G.DROP_LEAST=4
G.CLEAR_BONUS=500
G.DT=1/30
G.EMPTY=0
local function ah(bu,r)return(r+bu.shift)%2==1 end
local function J(bw,r)return ah(bw,r)and G.COLS-1 or G.COLS end
local function N(r,c)return(r-1)*G.COLS+c end
G.idx=N
local function T(bx,r,c)return G.FX+G.R+(c-1)*G.D+(ah(bx,r)and G.R or 0),G.FY+G.R+(r-1)*G.RH
end
G.centre=T
local function O(bj,r,c)
local out={}
local function add(rr,cc)if rr>=1 and rr<=G.ROWS and cc>=1 and cc<=J(bj,rr)then out[#out+1]={rr,cc}end
end
add(r,c-1)add(r,c+1)
local a=ah(bj,r)and 0 or-1
for _,rr in ipairs({r-1,r+1})do
add(rr,c+a)add(rr,c+a+1)end
return out
end
G.neighbours=O
local function ag(bk)if bk.score>=4000 then return 6 elseif bk.score>=1500 then return 5 end
return 4
end
local function ab(bl)return floor(K.rand(bl)*ag(bl))+1 end
local function P(a6)
local aG,list={},{}for r=1,G.ROWS do
for c=1,J(a6,r)do
local v=a6.cells[N(r,c)]if v>0 and not aG[v]then aG[v]=true list[#list+1]=v end
end
end
if#list==0 then return ab(a6)end
table.sort(list)return list[floor(K.rand(a6)*#list)+1]end
local function ap(a7,r)for c=1,G.COLS do a7.cells[N(r,c)]=G.EMPTY end
for c=1,J(a7,r)do a7.cells[N(r,c)]=ab(a7)end
end
local function az(aH)for r=G.ROWS,2,-1 do
for c=1,G.COLS do aH.cells[N(r,c)]=aH.cells[N(r-1,c)]end
end
aH.shift=(aH.shift+1)%2
ap(aH,1)for r=1,G.ROWS do
if J(aH,r)<G.COLS then aH.cells[N(r,G.COLS)]=G.EMPTY end
end
aH.heard.row=true
aH.flash=8
aH.rows=aH.rows+1
end
local function ai(bn)for c=1,J(bn,G.ROWS)do
if bn.cells[N(G.ROWS,c)]>0 then return true end
end
return false
end
local function ad(bo)for i=1,G.COLS*G.ROWS do bo.cells[i]=G.EMPTY end
for r=1,G.START_ROWS do ap(bo,r)end
end
function G.new(seed)
local aV={r=seed or 1,frames=0,score=0,over=false,shift=0,aim=90,cells={},cur=1,nxt=1,fly=nil,shots=0,rows=0,heard={},flash=0,pops={},bursts=0}ad(aV)aV.cur,aV.nxt=P(aV),P(aV)return aV
end
local function U(a_)
local a=aZ(a_)return aY(a),-aX(a)end
local function ae(bp,r,c,v)
local out,aC,ao={},{},{{r,c}}aC[N(r,c)]=true
while#ao>0 do
local p=table.remove(ao)out[#out+1]=p
for _,n in ipairs(O(bp,p[1],p[2]))do
local i=N(n[1],n[2])if not aC[i]and bp.cells[i]==v then
aC[i]=true
ao[#ao+1]=n
end
end
end
return out
end
G.group_of=ae
local function av(a8)
local ay,X={},{}for c=1,J(a8,1)do
local i=N(1,c)if a8.cells[i]>0 then ay[i]=true X[#X+1]={1,c}end
end
while#X>0 do
local p=table.remove(X)for _,n in ipairs(O(a8,p[1],p[2]))do
local i=N(n[1],n[2])if not ay[i]and a8.cells[i]>0 then
ay[i]=true
X[#X+1]=n
end
end
end
return ay
end
G.hanging=av
local function aA(aW,r,c,v,falls)if#aW.pops>=24 then table.remove(aW.pops,1)end
local x,y=T(aW,r,c)aW.pops[#aW.pops+1]={x=x,y=y,v=v,t=aW.frames,falls=falls}end
local function aI(a0,x,y)
local best,bd
for r=1,G.ROWS do
for c=1,J(a0,r)do
if a0.cells[N(r,c)]==G.EMPTY then
local ok=r==1
if not ok then
for _,n in ipairs(O(a0,r,c))do
if a0.cells[N(n[1],n[2])]>0 then ok=true break end
end
end
if ok then
local cx,cy=T(a0,r,c)
local d=(cx-x)^2+(cy-y)^2
if bd==nil or d<bd then best,bd={r,c},d end
end
end
end
end
return best
end
local function aJ(R,x,y,v)
local at=aI(R,x,y)R.fly=nil
if at==nil then
R.over=true
return
end
local r,c=at[1],at[2]R.cells[N(r,c)]=v
R.heard.stick=true
R.shots=R.shots+1
local aK=ae(R,r,c,v)if#aK>=3 then
for _,p in ipairs(aK)do
R.cells[N(p[1],p[2])]=G.EMPTY
aA(R,p[1],p[2],v,false)end
R.score=R.score+10*#aK
R.heard.burst=true
R.bursts=R.bursts+1
local aR=av(R)
local aq=0
for rr=1,G.ROWS do
for a1=1,J(R,rr)do
local i=N(rr,a1)if R.cells[i]>0 and not aR[i]then
aA(R,rr,a1,R.cells[i],true)R.cells[i]=G.EMPTY
aq=aq+1
end
end
end
if aq>0 then
R.score=R.score+floor(20*aq*(1+aq/4))R.heard.fall=true
end
local empty=true
for i=1,G.COLS*G.ROWS do if R.cells[i]>0 then empty=false break end end
if empty then
R.score=R.score+G.CLEAR_BONUS
R.heard.clear=true
R.flash=12
ad(R)end
end
if R.shots>=aa(G.DROP_LEAST,G.DROP_EVERY-floor(R.rows/6))then
R.shots=0
az(R)end
if ai(R)then
R.over=true
return
end
R.cur,R.nxt=R.nxt,P(R)
local aL=false
for i=1,G.COLS*G.ROWS do if R.cells[i]==R.cur then aL=true break end end
if not aL then R.cur=P(R)end
end
local function aj(bb,x,y)if y<=G.FY+G.R then return true end
local aN=(G.D*G.STICK)^2
local r0=aa(1,floor((y-G.FY-G.R)/G.RH))for r=r0,min(G.ROWS,r0+2)do
for c=1,J(bb,r)do
if bb.cells[N(r,c)]>0 then
local bf,bg=T(bb,r,c)if(bf-x)^2+(bg-y)^2<aN then return true end
end
end
end
return false
end
local function aD(a9,f,dt)f.x,f.y=f.x+f.vx*dt,f.y+f.vy*dt
local xl,xr=G.FX+G.R,G.FX+G.COLS*G.D-G.R
if f.x<xl then f.x,f.vx=xl+(xl-f.x),al(f.vx)a9.heard.wall=true end
if f.x>xr then f.x,f.vx=xr-(f.x-xr),-al(f.vx)a9.heard.wall=true end
if aj(a9,f.x,f.y)then
aJ(a9,f.x,aa(G.FY+G.R,f.y),f.v)return true
end
return false
end
function G.step(ak,input)ak.frames=ak.frames+1
if ak.flash>0 then ak.flash=ak.flash-1 end
if ak.over then return end
if ak.fly==nil then
local turn=-(input.x or 0)if al(turn)<0.15 then turn=0 end
ak.aim=ak.aim+turn*G.AIM_RATE
if input.pl and al(input.x or 0)<0.5 then ak.aim=ak.aim+G.AIM_FINE end
if input.pr and al(input.x or 0)<0.5 then ak.aim=ak.aim-G.AIM_FINE end
ak.aim=aa(G.AIM_MIN,min(G.AIM_MAX,ak.aim))if input.bp then
ak.cur,ak.nxt=ak.nxt,ak.cur
ak.heard.swap=true
end
if input.ap then
local dx,dy=U(ak.aim)ak.fly={x=G.W/2,y=G.LY,vx=dx*G.SPEED,vy=dy*G.SPEED,v=ak.cur}ak.heard.fire=true
end
return
end
for _=1,G.SUB do
if ak.fly==nil or aD(ak,ak.fly,G.DT/G.SUB)then break end
end
end
function G.landing(bq,a2)
local dx,dy=U(a2)
local f={x=G.W/2,y=G.LY,vx=dx*G.SPEED,vy=dy*G.SPEED}
local aS,aT=G.FX+G.R,G.FX+G.COLS*G.D-G.R
for _=1,400 do
f.x,f.y=f.x+f.vx/120,f.y+f.vy/120
if f.x<aS then f.x,f.vx=aS+(aS-f.x),al(f.vx)end
if f.x>aT then f.x,f.vx=aT-(f.x-aT),-al(f.vx)end
if aj(bq,f.x,f.y)then return aI(bq,f.x,aa(G.FY+G.R,f.y))end
end
return nil
end
function G.bot(aE)if aE.fly~=nil or aE.over then return{x=0}end
if aE.botAim==nil then
local best,score=90,-1
for k=0,31 do
local aP=G.AIM_MIN+2+k*(G.AIM_MAX-G.AIM_MIN-4)/31
local at=G.landing(aE,aP)if at~=nil then
local n=0
for _,nb in ipairs(O(aE,at[1],at[2]))do
if aE.cells[N(nb[1],nb[2])]==aE.cur then
n=n+#ae(aE,nb[1],nb[2],aE.cur)end
end
local s=n*10+at[1]+K.rand(aE)*3
if s>score then best,score=aP,s end
end
end
aE.botAim=best
end
local d=aE.botAim-aE.aim
if al(d)<1.5 and aE.frames%12==0 then
aE.botAim=nil
return{x=0,ap=true}end
return{x=aa(-1,min(1,-d/6))}end
function G.aim_line(br)
local out={}
local x,y=G.W/2,G.LY
local dx,dy=U(br.aim)
local a3,a4=G.FX+G.R,G.FX+G.COLS*G.D-G.R
local aw=0
for _=1,60 do
x,y=x+dx*8,y+dy*8
if x<a3 or x>a4 then
if aw>0 then break end
aw=1
dx=-dx
x=aa(a3,min(a4,x))end
if aj(br,x,y)then break end
out[#out+1]={x,y}end
return out
end
function G.pic(aF)return{cells=aF.cells,shift=aF.shift,aim=aF.aim,cur=aF.cur,nxt=aF.nxt,fly=aF.fly,score=aF.score,over=aF.over,flash=aF.flash,pops=aF.pops,frames=aF.frames,left=aa(G.DROP_LEAST,G.DROP_EVERY-floor(aF.rows/6))-aF.shots}end
function G.enc(aM)
local w={}for i=1,G.COLS*G.ROWS do w[i]=tostring(aM.cells[i]or 0)end
local aQ=""if aM.fly~=nil then aQ=K.b36(aM.fly.x,2)..K.b36(aM.fly.y+20,2)..tostring(aM.fly.v or 1)end
return table.concat(w)..tostring(aM.shift or 0)..K.b36((aM.aim or 90)*5,2)..tostring(aM.cur or 1)..tostring(aM.nxt or 1)..K.b36(aa(0,min(35,aM.left or 0)),1)..(aM.over and"1"or"0")..aQ
end
function G.dec(s)
local n=G.COLS*G.ROWS
if#s<n+7 then return nil end
local aO={cells={},flash=0,pops={}}for i=1,n do aO.cells[i]=tonumber(s:sub(i,i))or 0 end
local at=n+1
aO.shift=tonumber(s:sub(at,at))or 0;at=at+1
aO.aim=K.unb36(s:sub(at,at+1))/5;at=at+2
aO.cur=tonumber(s:sub(at,at))or 1;at=at+1
aO.nxt=tonumber(s:sub(at,at))or 1;at=at+1
aO.left=K.unb36(s:sub(at,at));at=at+1
aO.over=s:sub(at,at)=="1";at=at+1
if at+4<=#s then
aO.fly={x=K.unb36(s:sub(at,at+1)),y=K.unb36(s:sub(at+2,at+3))-20,v=tonumber(s:sub(at+4,at+4))or 1}end
return aO
end
G.INK={field={16,12,36},wall={150,110,230},aim={240,236,255},num={255,255,255},death={255,90,120},side={200,186,240},roof={255,214,110},orbs={{255,70,100},{255,176,50},{150,240,80},{70,230,220},{80,130,255},{215,100,255}},}
local function ax(C,x,y,r,c,a)C.quad("glow",x-r*1.8,y-r*1.8,r*3.6,r*3.6,c,0.22*a)C.quad("disc",x-r,y-r,2*r,2*r,{c[1]*0.62,c[2]*0.62,c[3]*0.62},a)C.quad("disc",x-r*0.82,y-r*0.86,1.64*r,1.64*r,c,a)
local l={min(255,c[1]+90),min(255,c[2]+90),min(255,c[3]+90)}C.quad("disc",x-r*0.55,y-r*0.62,0.8*r,0.8*r,l,0.8*a)C.quad("disc",x-r*0.42,y-r*0.5,0.32*r,0.32*r,{255,255,255},0.9*a)end
G.orb=ax
function G.draw(C,am,x,y,w,h,a,live)
local k=w/G.W
local I=G.INK
local now=get_global_timer~=nil and get_global_timer()or 0
local bs={shift=am.shift or 0}
local fx,fw=x+G.FX*k,G.COLS*G.D*k
C.rect(fx,y+G.FY*k,fw,(G.LY+G.R-G.FY)*k,I.field,0.92*a)C.quad("glow",fx-fw*0.1,y+G.FY*k,fw*1.2,fw*0.6,I.wall,0.06*a)C.rect(fx-2*k,y+(G.FY-2)*k,2*k,(G.LY+G.R-G.FY+2)*k,I.wall,a)C.rect(fx+fw,y+(G.FY-2)*k,2*k,(G.LY+G.R-G.FY+2)*k,I.wall,a)C.rect(fx-2*k,y+(G.FY-3)*k,fw+4*k,3*k,I.roof,a)
local warn=(am.left or 9)<=1 and now%20<10
C.rect(fx,y+G.DEATH*k,fw,1.2*k,I.death,(warn and 0.9 or 0.5)*a)for r=1,G.ROWS do
for c=1,J(bs,r)do
local v=am.cells[N(r,c)]or 0
if v>0 then
local bh,bi=T(bs,r,c)ax(C,x+bh*k,y+bi*k,(G.R-0.6)*k,I.orbs[v]or I.orbs[1],a)end
end
end
for _,p in ipairs(am.pops or{})do
local aB=(am.frames or 0)-p.t
if aB>=0 and aB<14 then
local c=I.orbs[p.v]or I.orbs[1]
local f=aB/14
if p.falls then
ax(C,x+p.x*k,y+(p.y+aB*aB*0.9)*k,(G.R-0.6)*k,c,(1-f)*a)else
local rr=G.R*(1+f*1.4)*k
C.quad("glow",x+p.x*k-rr,y+p.y*k-rr,2*rr,2*rr,c,(1-f)*0.7*a)end
end
end
if am.fly==nil and not am.over then
local L={aim=am.aim,cells=am.cells,shift=am.shift or 0}for n,d in ipairs(G.aim_line(L))do
local aU=aa(0.3,1-n/45)C.quad("disc",x+(d[1]-1.4)*k,y+(d[2]-1.4)*k,2.8*k,2.8*k,I.aim,aU*a)end
end
if am.fly~=nil then ax(C,x+am.fly.x*k,y+am.fly.y*k,(G.R-0.6)*k,I.orbs[am.fly.v]or I.orbs[1],a)end
local lx,ly=x+G.W/2*k,y+G.LY*k
local dx,dy=U(am.aim or 90)K.neon(C,lx,ly,lx+dx*26*k,ly+dy*26*k,2*k,I.roof,a)if am.fly==nil then ax(C,lx,ly,(G.R-0.6)*k,I.orbs[am.cur]or I.orbs[1],a)end
ax(C,lx-40*k,ly+4*k,(G.R-2.5)*k,I.orbs[am.nxt]or I.orbs[1],0.85*a)K.say(OF.lang.t("NEXT"),lx-40*k,ly+18*k,6*k/32,I.side,0.8*a,"center")
local ss=8*k/32
K.say(OF.lang.t("ROOF IN"),x+G.FX/2*k,y+60*k,ss,I.side,0.8*a,"center")K.say(tostring(am.left or 0),x+G.FX/2*k,y+84*k,14*k/32,warn and I.death or I.num,a,"center")for i=1,G.COLS do
if i<=(am.left or 0)then
C.quad("disc",x+(G.FX/2-14+(i-1)%4*9)*k,y+(104+floor((i-1)/4)*9)*k,5*k,5*k,I.roof,0.8*a)end
end
if(am.flash or 0)>0 then C.rect(fx,y+G.FY*k,fw,(G.LY-G.FY)*k,I.aim,0.06*a*am.flash/8)end
if not live then K.say(K.fmt(am.score or 0),x+8*k,y+20*k,h/330,I.roof,a)end
if live and am.fly==nil and not am.over and(am.frames or 0)<300 and now%40<28 then
K.say(OF.lang.t("MATCH THREE TO BURST"),x+w/2,y+(G.DEATH+14)*k,8*k/32,C.ACC,a,"center")end
end
G.SOUNDS={fire={file="sound/of_cab_bb_launch.ogg",gain=0.7,fallback="SOUND_ACTION_SPIN"},stick={file="sound/of_cab_pd_paddle.ogg",gain=0.5,fallback="SOUND_ACTION_BOUNCE_OFF_OBJECT"},burst={file="sound/of_cab_bb_brick.ogg",gain=0.85,fallback="SOUND_GENERAL_BREAK_BOX"},fall={file="sound/of_cab_sn_gold.ogg",gain=0.8,fallback="SOUND_GENERAL_COIN"},wall={file="sound/of_cab_bb_wall.ogg",gain=0.35,fallback="SOUND_MENU_CHANGE_SELECT"},swap={file="sound/of_cab_sn_turn.ogg",gain=0.5,fallback="SOUND_MENU_CHANGE_SELECT"},row={file="sound/of_cab_bb_metal.ogg",gain=0.7,fallback="SOUND_ACTION_METAL_STEP"},clear={file="sound/of_cab_bb_clear.ogg",gain=0.9,fallback="SOUND_MENU_STAR_SOUND"},}G.DEF=K.game({key="prism",name="Prism Pop cabinet",title="PRISM POP",geo="of_cab_prism_geo",tint={200,120,255},W=G.W,H=G.H,new=G.new,step=G.step,pic=G.pic,enc=G.enc,dec=G.dec,draw=G.draw,bot=G.bot,sounds=G.SOUNDS,sound_names={"fire","stick","burst","fall","wall","swap","row","clear"},smooth={{"aim"}},blend=function(A,B,u,a5)if A.fly==nil or B.fly==nil then return A end
local bt=K.copy_pic(A)bt.fly=K.blend_list({A.fly},{B.fly},u,20*a5)[1]return bt
end,hints={{key="Stick",label="Aim"},{key="A",label="Fire"},{key="B",label="Swap"},{key="Y",label="Step off"}},rate=4000,})
function G.ready()return G.DEF~=nil
end
