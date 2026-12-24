OF=OF or{}
OF.cabsnake=OF.cabsnake or{}
local J=OF.cabsnake
local K=OF.cabinet
local floor,min,aa,al=math.floor,math.min,math.max,math.abs
J.W,J.H=400,300
J.COLS,J.ROWS=24,18
J.CELL=J.W/J.COLS
J.START_EVERY=6
J.FASTEST=2
J.BITE=10
J.GOLD=60
J.GOLD_FRAMES=7*30
J.MOST_STREAM=160
local R={U={0,-1},D={0,1},L={-1,0},R={1,0}}
local ab={U="D",D="U",L="R",R="L"}
local function O(aF,x,y,X)
local n=#aF.body-(X and 1 or 0)for k=1,n do
local c=aF.body[k]if c[1]==x and c[2]==y then return true end
end
return false
end
local function P(ao)for _=1,200 do
local x,y=floor(K.rand(ao)*J.COLS),floor(K.rand(ao)*J.ROWS)if not O(ao,x,y)and not(ao.gold and ao.gold[1]==x and ao.gold[2]==y)then
ao.food={x,y}return
end
end
end
function J.new(seed)
local az={r=seed or 1,frames=0,score=0,over=false,dir="R",queue={},tick=0,grow=2,eaten=0,heard={},flash=0}az.body={{8,9},{7,9},{6,9}}P(az)return az
end
local function every(aG)return aa(J.FASTEST,J.START_EVERY-floor(aG.eaten/6))end
function J.step(N,input)N.frames=N.frames+1
if N.flash>0 then N.flash=N.flash-1 end
local want=nil
if input.pu then want="U"elseif input.pd then want="D"elseif input.pl then want="L"elseif input.pr then want="R"end
if want~=nil then
local ad=N.queue[#N.queue]or N.dir
if want~=ad and want~=ab[ad]and#N.queue<2 then N.queue[#N.queue+1]=want end
end
if N.gold~=nil then
N.gold[3]=N.gold[3]-1
if N.gold[3]<=0 then N.gold=nil end
end
N.tick=N.tick+1
if N.tick<every(N)then return end
N.tick=0
if#N.queue>0 then
N.dir=table.remove(N.queue,1)N.heard.turn=true
end
local d=R[N.dir]
local ae=N.body[1]
local nx,ny=ae[1]+d[1],ae[2]+d[2]if nx<0 or ny<0 or nx>=J.COLS or ny>=J.ROWS or O(N,nx,ny,N.grow<=0)then
N.over=true
N.heard.crash=true
return
end
table.insert(N.body,1,{nx,ny})if N.grow>0 then N.grow=N.grow-1 else table.remove(N.body)end
if N.food~=nil and nx==N.food[1]and ny==N.food[2]then
N.eaten=N.eaten+1
N.grow=N.grow+2
N.score=N.score+J.BITE*(1+floor(N.eaten/10))N.heard.eat=true
P(N)if N.gold==nil and N.eaten%5==0 then
for _=1,100 do
local x,y=floor(K.rand(N)*J.COLS),floor(K.rand(N)*J.ROWS)if not O(N,x,y)and not(x==N.food[1]and y==N.food[2])then
N.gold={x,y,J.GOLD_FRAMES}N.heard.spawn=true
break
end
end
end
elseif N.gold~=nil and nx==N.gold[1]and ny==N.gold[2]then
N.score=N.score+J.GOLD+floor(N.gold[3]/3)N.grow=N.grow+1
N.gold=nil
N.flash=12
N.heard.gold=true
end
end
function J.bot(ap)
local ag=ap.body[1]
local target=ap.gold or ap.food or{12,9}
local best,bd=nil,nil
for name,d in pairs(R)do
if name~=ab[ap.dir]then
local ah,ai=ag[1]+d[1],ag[2]+d[2]if ah>=0 and ai>=0 and ah<J.COLS and ai<J.ROWS and not O(ap,ah,ai,true)then
local aq=al(ah-target[1])+al(ai-target[2])
local room=0
for _,e in pairs(R)do
local ax,ay=ah+e[1],ai+e[2]if ax>=0 and ay>=0 and ax<J.COLS and ay<J.ROWS and not O(ap,ax,ay,true)then room=room+1 end
end
local score=aq-room*0.8
if bd==nil or score<bd then best,bd=name,score end
end
end
end
local input={pu=best=="U",pd=best=="D",pl=best=="L",pr=best=="R"}ap.queue={}return input
end
function J.stream_now(aA,now)if aA.over then return(now or 0)%15==0 end
return aA.tick==0 or(aA.frames or 0)%15==0
end
function J.pic(am)return{body=am.body,dir=am.dir,food=am.food,gold=am.gold,score=am.score,over=am.over,flash=am.flash,frames=am.frames}end
function J.enc(av)
local b=av.body
local h=b[1]
local way={}for k=2,min(#b,J.MOST_STREAM)do
local dx,dy=b[k][1]-b[k-1][1],b[k][2]-b[k-1][2]way[#way+1]=dx==1 and"R"or dx==-1 and"L"or dy==1 and"D"or"U"end
local f=av.food or{0,0}
local g=av.gold or{0,0,0}return K.b36(h[1],1)..K.b36(h[2],1)..K.b36(f[1],1)..K.b36(f[2],1)..K.b36(g[1],1)..K.b36(g[2],1)..K.b36(min(1295,g[3]),2)..(av.over and"1"or"0")..(av.dir or"R")..table.concat(way)end
function J.dec(s)if#s<10 then return nil end
local aw={body={},food={K.unb36(s:sub(3,3)),K.unb36(s:sub(4,4))},over=s:sub(9,9)=="1",dir=s:sub(10,10),flash=0,frames=0}
local gt=K.unb36(s:sub(7,8))if gt>0 then aw.gold={K.unb36(s:sub(5,5)),K.unb36(s:sub(6,6)),gt}end
local x,y=K.unb36(s:sub(1,1)),K.unb36(s:sub(2,2))aw.body[1]={x,y}for k=11,#s do
local d=R[s:sub(k,k)]if d==nil then break end
x,y=x+d[1],y+d[2]aw.body[#aw.body+1]={x,y}end
return aw
end
J.INK={grid={40,60,90},head={190,255,120},body0={120,240,110},body1={30,160,150},food={255,70,90},gold={255,210,70},eye={10,20,20},wall={80,230,255},}
function J.draw(C,U,x,y,w,h,a,live)
local k=w/J.W
local G=J.CELL*k
local I=J.INK
local now=get_global_timer~=nil and get_global_timer()or 0
if G>6 then
for aB=1,J.COLS-1,2 do
for aC=1,J.ROWS-1,2 do
C.rect(x+aB*G-1,y+aC*G-1,2,2,I.grid,0.5*a)end
end
end
local edge=aa(1,2*k)C.rect(x,y,w,edge,I.wall,0.8*a)C.rect(x,y+h-edge,w,edge,I.wall,0.8*a)C.rect(x,y,edge,h,I.wall,0.8*a)C.rect(x+w-edge,y,edge,h,I.wall,0.8*a)if U.food~=nil then
local ak=0.8+0.2*math.sin(now*0.25)K.dot(C,x+(U.food[1]+0.5)*G,y+(U.food[2]+0.5)*G,G*0.34*ak,I.food,a)C.rect(x+(U.food[1]+0.5)*G-0.5*k,y+(U.food[2]+0.12)*G,aa(1,1.5*k),G*0.2,{90,200,90},a)end
if U.gold~=nil and(U.gold[3]>60 or now%8<5)then
local gx,gy=x+(U.gold[1]+0.5)*G,y+(U.gold[2]+0.5)*G
C.quad("burst",gx-G,gy-G,2*G,2*G,I.gold,0.5*a)K.dot(C,gx,gy,G*0.38,I.gold,a)end
local n=#U.body
for i=n,1,-1 do
local c=U.body[i]
local t=n>1 and(i-1)/(n-1)or 0
local col={I.body0[1]+(I.body1[1]-I.body0[1])*t,I.body0[2]+(I.body1[2]-I.body0[2])*t,I.body0[3]+(I.body1[3]-I.body0[3])*t}if i==1 then col=I.head end
if U.over and now%10<5 then col={255,80,80}end
local T=i==1 and 0.06 or 0.14
local cx,cy=x+c[1]*G,y+c[2]*G
C.quad("glow",cx-G*0.3,cy-G*0.3,G*1.6,G*1.6,col,0.16*a)C.rect(cx+G*T,cy+G*T,G*(1-2*T),G*(1-2*T),col,a)
local aj=U.body[i+1]if aj~=nil then
local mx,my=(c[1]+aj[1])/2,(c[2]+aj[2])/2
C.rect(x+mx*G+G*0.2,y+my*G+G*0.2,G*0.6,G*0.6,col,a)end
end
local hd=U.body[1]if hd~=nil then
local d=R[U.dir or"R"]or R.R
local aD,aE=x+(hd[1]+0.5)*G,y+(hd[2]+0.5)*G
local px,py=-d[2],d[1]for s=-1,1,2 do
local ex,ey=aD+d[1]*G*0.18+px*s*G*0.2,aE+d[2]*G*0.18+py*s*G*0.2
C.rect(ex-G*0.09,ey-G*0.09,G*0.18,G*0.18,I.eye,a)end
end
if(U.flash or 0)>0 then C.rect(x,y,w,h,I.gold,0.12*a*U.flash/12)end
if not live then
local ss=h/330
K.say(K.fmt(U.score or 0),x+8*k,y+14*k,ss,I.head,a)end
end
J.SOUNDS={eat={file="sound/of_cab_sn_eat.ogg",gain=0.9,fallback="SOUND_GENERAL_COIN"},turn={file="sound/of_cab_sn_turn.ogg",gain=0.35,fallback="SOUND_MENU_CHANGE_SELECT"},gold={file="sound/of_cab_sn_gold.ogg",gain=1.0,fallback="SOUND_GENERAL_COLLECT_1UP"},spawn={file="sound/of_cab_sn_spawn.ogg",gain=0.7,fallback="SOUND_GENERAL_STAR_APPEARS"},crash={file="sound/of_cab_sn_crash.ogg",gain=1.0,fallback="SOUND_MENU_CAMERA_BUZZ"},}J.DEF=K.game({key="snake",name="Snake cabinet",title="SNAKE",geo="of_cab_snake_geo",tint={120,255,140},W=J.W,H=J.H,new=J.new,step=J.step,pic=J.pic,enc=J.enc,dec=J.dec,draw=J.draw,bot=J.bot,sounds=J.SOUNDS,sound_names={"eat","turn","gold","spawn","crash"},stream_now=J.stream_now,hints={{key="Stick",label="Turn"},{key="A",label="Play again"},{key="Y",label="Step off"}},rate=400,})
function J.ready()return J.DEF~=nil
end
