OF=OF or{}
OF.cabbricks=OF.cabbricks or{}
local G=OF.cabbricks
local K=OF.cabinet
local floor,min,R,aa,ap=math.floor,math.min,math.max,math.abs,math.sqrt
G.W,G.H=400,300
G.COLS,G.ROWS=12,7
G.BW,G.BH=30,12
G.TOP=34
G.LEFT=(G.W-G.COLS*G.BW)/2
G.PADDLE_Y=278
G.PADDLE_W,G.PADDLE_H=54,8
G.WIDE=84
G.R=4
G.SPEED0=190
G.SPEED_STEP=14
G.SPEED_MAX=330
G.LIVES=3
G.DROP_V=70
G.POWER_FRAMES=15*30
G.DT=1/30
G.WALLS={{"bbbbbbbbbbbb","bbbbbbbbbbbb","bb!bbbbbb!bb","bbbbbbbbbbbb","bbbbbbbbbbbb","",""},{"mm..mmmm..mm","bbbbbbbbbbbb","b!bb!bb!bb!b","bbbbbbbbbbbb","..bbbbbbbb..","....bbbb....",""},{"b.b.b.b.b.b.",".b.b.b.b.b.b","b.b.!.b.b.b.",".b.b.b.!.b.b","b.b.b.b.b.b.",".m.m.m.m.m.m",""},{".....mm.....","....bbbb....","...bb!!bb...","..bbbbbbbb..",".bbbbbbbbbb.","mmmm....mmmm",""},{"mbbbbbbbbbbm","mb!bbbbbb!bm","mbbbmmmmbbbm","mbbbbbbbbbbm","mbbb!bb!bbbm","mmmmm..mmmmm",""},{"bb..bb..bb..","bb..bb..bb..","..bb..bb..bb","..!b..b!..bb","bb..bb..bb..","bb..bb..bb..","mm..mm..mm.."},{"!bbbbbbbbbb!","bmmmmmmmmmmb","bb!bbbbbb!bb","bbbbbbbbbbbb","bmmmb..bmmmb","bbbbbbbbbbbb",""},{"m..........m","mbbbbbbbbbbm","mb!.bbbb.!bm","mbbbbmmbbbbm","mbbbbbbbbbbm","m!bbbbbbbb!m","mmmmm..mmmmm"},}G.POWERS={"wide","triple","slow","catch"}G.SCORE={b=10,m=30,["!"]=25}
local function T(aD)
local layout=G.WALLS[(aD.level-1)%#G.WALLS+1]aD.cells={}aD.left=0
for r=1,G.ROWS do
local row=layout[r]or""for c=1,G.COLS do
local az=row:sub(c,c)
local hp=az=="b"and 1 or az=="m"and 2 or az=="!"and 1 or 0
aD.cells[(r-1)*G.COLS+c]={kind=hp>0 and az or".",hp=hp}if hp>0 then aD.left=aD.left+1 end
end
end
end
local function speed(aG)
local v=min(G.SPEED_MAX,G.SPEED0+(aG.level-1)*G.SPEED_STEP+floor(aG.hits/12)*6)if aG.power=="slow"then v=v*0.7 end
return v
end
local function serve(aL)aL.balls={{x=aL.px,y=G.PADDLE_Y-G.R-1,vx=0,vy=0,stuck=true,off=0}}end
function G.new(seed)
local aH={r=seed or 1,frames=0,score=0,over=false,level=1,lives=G.LIVES,px=G.W/2,pw=G.PADDLE_W,hits=0,drops={},power=nil,powerLeft=0,heard={},flash=0}T(aH)serve(aH)return aH
end
local function U(i)
local r,c=floor((i-1)/G.COLS),(i-1)%G.COLS
return G.LEFT+c*G.BW,G.TOP+r*G.BH
end
local function ag(aI,b)
local v=speed(aI)
local aA=-math.pi/2+(K.rand(aI)-0.5)*0.7
b.vx,b.vy,b.stuck=v*math.cos(aA),v*math.sin(aA),false
aI.heard.launch=true
end
local function N(aM,b)
local n=ap(b.vx*b.vx+b.vy*b.vy)if n<1 then return end
local v=speed(aM)b.vx,b.vy=b.vx/n*v,b.vy/n*v
if aa(b.vy)<v*0.28 then
b.vy=(b.vy<0 and-1 or 1)*v*0.28
b.vx=(b.vx<0 and-1 or 1)*ap(R(0,v*v-b.vy*b.vy))end
end
local function ah(aj,i)
local P=aj.cells[i]P.hp=P.hp-1
aj.hits=aj.hits+1
if P.hp>0 then
aj.heard.metal=true
aj.score=aj.score+5
return
end
aj.score=aj.score+(G.SCORE[P.kind]or 10)*aj.level
aj.heard.brick=true
if P.kind=="!"then
local x,y=U(i)
local kind=G.POWERS[floor(K.rand(aj)*#G.POWERS)+1]aj.drops[#aj.drops+1]={x=x+G.BW/2,y=y+G.BH/2,kind=kind}end
P.kind="."aj.left=aj.left-1
end
local function ai(ak,b)
local nx,ny=b.x+b.vx*G.DT,b.y+b.vy*G.DT
if nx<G.R then nx,b.vx=G.R,aa(b.vx)ak.heard.wall=true end
if nx>G.W-G.R then nx,b.vx=G.W-G.R,-aa(b.vx)ak.heard.wall=true end
if ny<G.R+10 then ny,b.vy=G.R+10,aa(b.vy)ak.heard.wall=true end
local c=floor((nx-G.LEFT)/G.BW)+1
local r=floor((ny-G.TOP)/G.BH)+1
if c>=1 and c<=G.COLS and r>=1 and r<=G.ROWS then
local i=(r-1)*G.COLS+c
if ak.cells[i]~=nil and ak.cells[i].hp>0 then
local oc=floor((b.x-G.LEFT)/G.BW)+1
local aq=floor((b.y-G.TOP)/G.BH)+1
if aq~=r then b.vy=-b.vy else b.vx=-b.vx end
if oc~=c and aq~=r then b.vx=-b.vx end
ah(ak,i)nx,ny=b.x,b.y
end
end
if b.vy>0 and ny>=G.PADDLE_Y-G.R and b.y<G.PADDLE_Y-G.R+2
and aa(nx-ak.px)<=ak.pw/2+G.R then
local off=(nx-ak.px)/(ak.pw/2)off=R(-1,min(1,off))
local v=speed(ak)
local aB=-math.pi/2+off*1.05
b.vx,b.vy=v*math.cos(aB),v*math.sin(aB)ny=G.PADDLE_Y-G.R
ak.heard.paddle=true
if ak.power=="catch"then b.stuck,b.off=true,nx-ak.px end
end
b.x,b.y=nx,ny
N(ak,b)end
function G.step(J,input)J.frames=J.frames+1
if J.flash>0 then J.flash=J.flash-1 end
local want=J.px+(input.x or 0)*9
if input.left and(input.x or 0)>-0.5 then want=J.px-7 end
if input.right and(input.x or 0)<0.5 then want=J.px+7 end
J.px=R(J.pw/2,min(G.W-J.pw/2,want))if J.powerLeft>0 then
J.powerLeft=J.powerLeft-1
if J.powerLeft==0 then J.power=nil J.pw=G.PADDLE_W end
end
for k=#J.balls,1,-1 do
local b=J.balls[k]if b.stuck then
b.x,b.y=J.px+(b.off or 0),G.PADDLE_Y-G.R-1
if input.ap then ag(J,b)end
else
ai(J,b)if b.y>G.H+10 then table.remove(J.balls,k)end
end
end
for k=#J.drops,1,-1 do
local d=J.drops[k]d.y=d.y+G.DROP_V*G.DT
if d.y>=G.PADDLE_Y-4 and d.y<=G.PADDLE_Y+G.PADDLE_H and aa(d.x-J.px)<=J.pw/2+6 then
table.remove(J.drops,k)J.heard.power=true
J.score=J.score+50
J.power,J.powerLeft=d.kind,G.POWER_FRAMES
J.pw=d.kind=="wide"and G.WIDE or G.PADDLE_W
if d.kind=="triple"then
J.power,J.powerLeft=nil,0
local src=J.balls[1]if src~=nil then
for s=-1,1,2 do
local nb={x=src.x,y=src.y,vx=src.vx+s*60,vy=src.vy,stuck=src.stuck,off=src.off}if nb.stuck then ag(J,nb)end
N(J,nb)J.balls[#J.balls+1]=nb
end
end
end
elseif d.y>G.H+10 then
table.remove(J.drops,k)end
end
if J.left<=0 then
J.level=J.level+1
J.score=J.score+500*(J.level-1)J.heard.clear=true
J.flash=18
J.drops,J.power,J.powerLeft,J.pw={},nil,0,G.PADDLE_W
T(J)serve(J)return
end
if#J.balls==0 then
J.lives=J.lives-1
J.heard.lose=true
J.drops,J.power,J.powerLeft,J.pw={},nil,0,G.PADDLE_W
if J.lives<=0 then
J.over=true
else
serve(J)end
end
end
function G.bot(aE)
local target,low=aE.px,-1
for _,b in ipairs(aE.balls)do
if b.vy>0 and b.y>low then target,low=b.x+math.sin(aE.frames*0.05)*10,b.y end
end
for _,d in ipairs(aE.drops)do if d.y>200 and low<150 then target=d.x end end
local dx=target-aE.px
return{x=R(-1,min(1,dx/9)),ap=aE.frames%40==0}end
function G.pic(av)return{cells=av.cells,balls=av.balls,px=av.px,pw=av.pw,drops=av.drops,lives=av.lives,level=av.level,score=av.score,over=av.over,flash=av.flash,power=av.power}end
local ao={["."]=".",b="1",m="2",["!"]="!"}
function G.enc(ay)
local w={}for i=1,G.COLS*G.ROWS do
local c=ay.cells[i]
local aF=ao[c and c.kind or"."]or"."if c~=nil and c.kind=="m"and c.hp==1 then aF="3"end
w[i]=aF
end
local balls={}for k=1,min(3,#ay.balls)do
local b=ay.balls[k]balls[#balls+1]=K.b36(b.x,2)..K.b36(b.y+20,2)end
local ab={}for k=1,min(3,#ay.drops)do
local d=ay.drops[k]ab[#ab+1]=K.b36(d.x,2)..K.b36(d.y,2)..d.kind:sub(1,1)end
return table.concat(w)..K.b36(ay.px,2)..K.b36(ay.pw,2)..K.b36(ay.lives,1)..K.b36(ay.level,1)..(ay.over and"1"or"0")..#balls..table.concat(balls)..table.concat(ab)end
local al={w="wide",t="triple",s="slow",c="catch"}
function G.dec(s)
local n=G.COLS*G.ROWS
if#s<n+8 then return nil end
local aw={cells={},balls={},drops={},flash=0}for i=1,n do
local ch=s:sub(i,i)
local kind=ch=="1"and"b"or(ch=="2"or ch=="3")and"m"or ch=="!"and"!"or"."aw.cells[i]={kind=kind,hp=ch=="2"and 2 or(kind~="."and 1 or 0)}end
local at=n+1
aw.px=K.unb36(s:sub(at,at+1));at=at+2
aw.pw=K.unb36(s:sub(at,at+1));at=at+2
aw.lives=K.unb36(s:sub(at,at));at=at+1
aw.level=K.unb36(s:sub(at,at));at=at+1
aw.over=s:sub(at,at)=="1";at=at+1
local aJ=tonumber(s:sub(at,at))or 0;at=at+1
for _=1,aJ do
aw.balls[#aw.balls+1]={x=K.unb36(s:sub(at,at+1)),y=K.unb36(s:sub(at+2,at+3))-20}at=at+4
end
while at+4<=#s do
aw.drops[#aw.drops+1]={x=K.unb36(s:sub(at,at+1)),y=K.unb36(s:sub(at+2,at+3)),kind=al[s:sub(at+4,at+4)]or"wide"}at=at+5
end
return aw
end
G.INK={brick={196,106,52},brickHi={236,150,84},mortar={70,34,20},metal={150,160,178},metalHi={214,222,236},bang={255,206,60},bangMark={120,60,10},paddle={80,210,255},paddleHi={210,250,255},ball={255,255,240},wide={120,255,140},triple={255,120,220},slow={120,170,255},catch={255,200,80},life={255,90,110},}
local ad={wide="W",triple="3",slow="S",catch="C"}
function G.draw(C,ae,x,y,w,h,a,live)
local k=w/G.W
local I=G.INK
local now=get_global_timer~=nil and get_global_timer()or 0
C.rect(x,y+8*k,w,2*k,I.metal,0.6*a)for i=1,G.COLS*G.ROWS do
local c=ae.cells[i]if c~=nil and c.kind~="."then
local bx,by=U(i)
local X,py,pw,O=x+(bx+1)*k,y+(by+1)*k,(G.BW-2)*k,(G.BH-2)*k
if c.kind=="b"then
C.rect(X,py,pw,O,I.brick,a)C.rect(X,py,pw,O*0.25,I.brickHi,a)C.rect(X+pw*0.5,py+O*0.5,R(1,k),O*0.5,I.mortar,a)C.rect(X,py+O*0.48,pw,R(1,k*0.8),I.mortar,a)elseif c.kind=="m"then
C.rect(X,py,pw,O,I.metal,a)C.rect(X,py,pw,O*0.3,I.metalHi,a)if c.hp==1 then C.rect(X+pw*0.3,py,R(1,k),O,I.mortar,a)end
C.rect(X+2*k,py+O*0.6,2*k,2*k,I.mortar,a)C.rect(X+pw-4*k,py+O*0.6,2*k,2*k,I.mortar,a)else
local am=0.75+0.25*math.sin(now*0.2+i)C.rect(X,py,pw,O,{I.bang[1]*am,I.bang[2]*am,I.bang[3]*am},a)C.rect(X+pw/2-1.2*k,py+O*0.15,2.4*k,O*0.45,I.bangMark,a)C.rect(X+pw/2-1.2*k,py+O*0.7,2.4*k,O*0.15,I.bangMark,a)end
end
end
for _,d in ipairs(ae.drops or{})do
local c=I[d.kind]or I.wide
local dx,dy=x+d.x*k,y+d.y*k
C.quad("glow",dx-14*k,dy-10*k,28*k,20*k,c,0.35*a)C.rect(dx-9*k,dy-4*k,18*k,8*k,c,a)
local word=ad[d.kind]or"?"
local ws=7*k/32
K.say(word,dx,dy,ws,C.INK,a,"center")end
local pc=ae.power~=nil and(I[ae.power]or I.paddle)or I.paddle
local ax=x+(ae.px-ae.pw/2)*k
C.quad("glow",ax-8*k,y+(G.PADDLE_Y-8)*k,(ae.pw+16)*k,24*k,pc,0.3*a)C.rect(ax,y+G.PADDLE_Y*k,ae.pw*k,G.PADDLE_H*k,pc,a)C.rect(ax,y+G.PADDLE_Y*k,ae.pw*k,2*k,I.paddleHi,a)for _,b in ipairs(ae.balls or{})do K.dot(C,x+b.x*k,y+b.y*k,G.R*k,I.ball,a)end
for l=1,R(0,(ae.lives or 1)-1)do
C.rect(x+(8+(l-1)*16)*k,y+(G.H-8)*k,12*k,4*k,I.life,a)end
local lv=OF.lang.fill("WALL @",tostring(ae.level or 1))
local ls=8*k/32
K.say(lv,x+w-8*k,y+(G.H-6)*k,ls,I.metalHi,0.8*a,"right")if(ae.flash or 0)>0 then C.rect(x,y,w,h,I.bang,0.15*a*ae.flash/18)end
if not live then K.say(K.fmt(ae.score or 0),x+8*k,y+20*k,h/330,I.paddleHi,a)end
if ae.balls~=nil and ae.balls[1]~=nil and ae.balls[1].stuck and live and now%30<20 then
local word=OF.lang.t("A  LAUNCH")
local s=11*k/32
K.say(word,x+w/2,y+h*0.66,s,C.ACC,a,"center")end
end
G.SOUNDS={paddle={file="sound/of_cab_bb_paddle.ogg",gain=0.8,fallback="SOUND_ACTION_BOUNCE_OFF_OBJECT"},wall={file="sound/of_cab_bb_wall.ogg",gain=0.5,fallback="SOUND_MENU_CHANGE_SELECT"},brick={file="sound/of_cab_bb_brick.ogg",gain=0.8,fallback="SOUND_GENERAL_BREAK_BOX"},metal={file="sound/of_cab_bb_metal.ogg",gain=0.8,fallback="SOUND_ACTION_METAL_STEP"},power={file="sound/of_cab_bb_power.ogg",gain=0.9,fallback="SOUND_GENERAL_COLLECT_1UP"},lose={file="sound/of_cab_bb_lose.ogg",gain=0.9,fallback="SOUND_MENU_CAMERA_BUZZ"},clear={file="sound/of_cab_bb_clear.ogg",gain=1.0,fallback="SOUND_GENERAL_STAR_APPEARS"},launch={file="sound/of_cab_bb_launch.ogg",gain=0.7,fallback="SOUND_ACTION_SPIN"},}G.DEF=K.game({smooth={{"px"}},blend=function(A,B,u,aC)
local aK=K.copy_pic(A)aK.balls=K.blend_list(A.balls,B.balls,u,16*aC)aK.drops=K.blend_list(A.drops,B.drops,u,8*aC)return aK
end,key="bricks",name="Brick Bash cabinet",title="BRICK BASH",geo="of_cab_bricks_geo",tint={255,160,80},W=G.W,H=G.H,new=G.new,step=G.step,pic=G.pic,enc=G.enc,dec=G.dec,draw=G.draw,bot=G.bot,sounds=G.SOUNDS,sound_names={"paddle","wall","brick","metal","power","lose","clear","launch"},hints={{key="Stick",label="Paddle"},{key="A",label="Launch"},{key="Y",label="Step off"}},rate=2500,})
function G.ready()return G.DEF~=nil
end
