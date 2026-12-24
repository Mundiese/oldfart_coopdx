OF=OF or{}
OF.cabduel=OF.cabduel or{}
local G=OF.cabduel
local K=OF.cabinet
local floor,min,aa,ao,aM=math.floor,math.min,math.max,math.abs,math.sqrt
G.W,G.H=400,300
G.DT=1/30
G.PAD_X=18
G.PAD_W,G.PAD_H=7,52
G.PAD_V=260
G.R=4.5
G.V0,G.V_STEP,G.V_MAX=210,14,430
G.TO=7
G.PAIR_NEAR=1200
G.PAD_EASE=0.6
G.BALL_EASE=0.78
G.GLIDE_MAX=220
local function T(t)if t==nil or G.DEF==nil then return nil end
local best,bd=nil,G.PAIR_NEAR*G.PAIR_NEAR
local across,aQ=nil,G.PAIR_NEAR*G.PAIR_NEAR
for _,o in ipairs(K.cabinets(G.DEF))do
if o.id~=t.id then
local dx,dz=o.x-t.x,o.z-t.z
local d=dx*dx+dz*dz
if d<bd then best,bd=o,d end
local turn=math.abs((((o.yaw or 0)-(t.yaw or 0))%0x10000)-0x8000)if turn<0x2000 and d<aQ then across,aQ=o,d end
end
end
local pick=across or best
return pick and pick.id or nil
end
local function serve(ap,aq)ap.bx,ap.by=G.W/2,G.H/2
local dir=aq or(K.rand(ap)<0.5 and-1 or 1)
local aI=(K.rand(ap)-0.5)*0.9
ap.v=G.V0
ap.vx,ap.vy=dir*ap.v*math.cos(aI),ap.v*math.sin(aI)ap.wait=30
ap.rally=0
end
local function U()return OF.util.optional("get_network_area_timer",0)or 0 end
local function newer(a,b)local d=((a or 0)-(b or 0))%1296 return d>0 and d<600 end
local function ah(aN)return aN=="L"and"R"or"L"end
function G.new(seed,t)
local aW={r=seed or 1,frames=0,score=0,over=false,l=G.H/2,rr=G.H/2,sl=0,sr=0,side="L",mode="cpu",pair=T(t),heard={},hits=0,flash=0,winner=nil,own="L",ser=1}serve(aW)return aW
end
local function al(aX)if aX.pair==nil or G.DEF==nil then return"cpu","L"end
local other=K.player_of(G.DEF,aX.pair)if other==nil or other==0 then return"cpu","L"end
local mine=gNetworkPlayers[0]and gNetworkPlayers[0].globalIndex or 0
local av=gNetworkPlayers[other]and gNetworkPlayers[other].globalIndex or 0
return"versus",mine<av and"L"or"R"end
local function ae(y,input)
local v=(input.y or 0)if input.up and v<0.5 then v=1 end
if input.down and v>-0.5 then v=-1 end
return aa(G.PAD_H/2,min(G.H-G.PAD_H/2,y-v*G.PAD_V*G.DT))end
local function point(ak,ag)if ag then ak.sl=ak.sl+1 else ak.sr=ak.sr+1 end
ak.own=ag and"R"or"L"ak.ser=(ak.ser or 0)+1
ak.heard.point=true
ak.flash=14
if ak.sl>=G.TO or ak.sr>=G.TO then
ak.over=true
ak.winner=ak.sl>ak.sr and"L"or"R"return
end
serve(ak,ag and 1 or-1)end
local function R(N)if N.wait>0 then N.wait=N.wait-1 return end
local aw=N.mode=="versus"
local X,ny=N.bx+N.vx*G.DT,N.by+N.vy*G.DT
if ny<G.R then ny,N.vy=G.R,ao(N.vy)N.heard.wall=true end
if ny>G.H-G.R then ny,N.vy=G.H-G.R,-ao(N.vy)N.heard.wall=true end
local function aJ(ax,x,dir)if ao(ny-ax)<=G.PAD_H/2+G.R then
local off=(ny-ax)/(G.PAD_H/2)N.v=min(G.V_MAX,N.v+G.V_STEP)
local aK=off*0.95
N.vx,N.vy=dir*N.v*math.cos(aK),N.v*math.sin(aK)X=x+dir*(G.PAD_W/2+G.R)N.rally=N.rally+1
N.hits=N.hits+1
N.heard.paddle=true
return true
end
return false
end
if N.vx<0 and X<=G.PAD_X+G.PAD_W/2+G.R and N.bx>G.PAD_X then aJ(N.l,G.PAD_X,1)end
if N.vx>0 and X>=G.W-G.PAD_X-G.PAD_W/2-G.R and N.bx<G.W-G.PAD_X then
aJ(N.rr,G.W-G.PAD_X,-1)end
if aw then
local mine=N.own==N.side
if(X<-10 and N.side~="L")or(X>G.W+10 and N.side~="R")then
X=aa(-10,min(G.W+10,X))N.bx,N.by=X,ny
return
end
if mine and((N.side=="L"and N.bx<G.W/2 and X>=G.W/2)or(N.side=="R"and N.bx>G.W/2 and X<=G.W/2))then
N.own=ah(N.side)N.ser=(N.ser or 0)+1
end
if not mine and((N.side=="L"and X<G.W*0.3 and N.vx<0)or(N.side=="R"and X>G.W*0.7 and N.vx>0))then
N.own=N.side
N.ser=(N.ser or 0)+1
end
end
N.bx,N.by=X,ny
if N.bx<-10 then point(N,false)elseif N.bx>G.W+10 then point(N,true)end
end
G.LEVELS={{name="Easy",react=12,err=70,v=170,every=18},{name="Normal",react=7,err=45,v=215,every=12},{name="Hard",react=3,err=34,v=255,every=8},}G.LEVEL_START=2
function G.predict_y(aR,x)if ao(aR.vx or 0)<1 then return G.H/2,0 end
local t=(x-aR.bx)/aR.vx
if t<0 then return G.H/2,0 end
local lo,w=G.R,G.H-2*G.R
local y=(aR.by-lo+aR.vy*t)%(2*w)if y>w then y=2*w-y end
return lo+y,t
end
function G.cpu(aF,ay,x)
local L=G.LEVELS[aF.lvl or G.LEVEL_START]or G.LEVELS[G.LEVEL_START]
local O=aF.ai or{}aF.ai=O
O.f=(O.f or 0)+1
local az=(x>G.W/2)==(aF.vx>0)and(aF.wait or 0)<=0
local vs=aF.vy>0 and 1 or-1
if az then
O.seenAt=O.seenAt or O.f
local again=O.aimAt==nil or O.f-O.aimAt>=L.every or O.vys~=vs
if again and O.f-O.seenAt>=L.react then
local y,t=G.predict_y(aF,x)
local off=(K.rand(aF)-0.5)*2*L.err*(0.6+0.4*min(1,t*2))
local aG=(K.rand(aF)-0.5)*G.PAD_H*0.6
O.target,O.aimAt,O.vys=y+off+aG,O.f,vs
end
else
O.seenAt,O.aimAt,O.target=nil,nil,G.H/2
end
local v=L.v*G.DT
local d=(O.target or G.H/2)-ay
return aa(G.PAD_H/2,min(G.H-G.PAD_H/2,ay+aa(-v,min(v,d))))end
local aS=G.cpu
local function aH(aA)
local mine=aA.side=="L"and aA.sl or aA.sr
local aB=aA.side=="L"and aA.sr or aA.sl
local s=mine*100+aA.hits*10
if aA.over and aA.winner==aA.side then s=s+1000+(mine-aB)*100 end
aA.score=s
end
function G.step(J,input,t)J.frames=J.frames+1
if J.flash>0 then J.flash=J.flash-1 end
if t~=nil and J.pair==nil and J.frames%30==1 then J.pair=T(t)end
local mode,aC=al(J)if mode~=J.mode or aC~=J.side then
J.mode,J.side=mode,aC
J.sl,J.sr,J.hits,J.over,J.winner=0,0,0,false,nil
J.own,J.ser,J.lastP="L",1,nil
serve(J)J.heard.serve=true
end
if J.side=="L"then J.l=ae(J.l,input)else J.rr=ae(J.rr,input)end
if J.mode=="cpu"then
J.own=J.side
if input.zp then
J.lvl=(J.lvl or G.LEVEL_START)%#G.LEVELS+1
J.ai=nil
end
J.rr=aS(J,J.rr,G.W-G.PAD_X)R(J)else
local P=K.view_of(G.DEF,J.pair)if P~=nil and P.me~=nil then
local aL=2*G.PAD_V*G.DT
local function aD(y)return y+aa(-aL,min(aL,(P.me-y)*G.PAD_EASE))end
if J.side=="L"then J.rr=aD(J.rr)else J.l=aD(J.l)end
end
if P~=nil and P~=J.lastP and P.ser~=nil then
J.lastP=P
local am=(J.side=="L"and J.bx<G.W/2)or(J.side=="R"and J.bx>G.W/2)
local handed=newer(P.ser,J.ser)and P.own==J.side and am and not P.over and not J.over
and(P.sl or 0)==J.sl and(P.sr or 0)==J.sr and(P.wait or 0)<=0 and J.wait<=0
if handed then
J.ser,J.own=P.ser,P.own
elseif newer(P.ser,J.ser)or(P.ser==J.ser and P.own~=J.side and J.own~=J.side)then
J.ser,J.own=P.ser,P.own
local point=(P.sl or 0)~=J.sl or(P.sr or 0)~=J.sr
J.sl,J.sr=aa(J.sl,P.sl or 0),aa(J.sr,P.sr or 0)
local aO,aP=J.bx,J.by
J.bx,J.by,J.vx,J.vy,J.wait=P.bx,P.by,P.vx or J.vx,P.vy or J.vy,P.wait or 0
J.v=aM(J.vx*J.vx+J.vy*J.vy)if P.over and not J.over then J.over,J.winner=true,P.winner end
if(P.flash or 0)>J.flash then J.flash=P.flash end
local aE=P.clk~=nil and(U()-P.clk)%1296 or 0
if aE>1 and aE<=10 and not J.over then
local aj=J.heard
J.heard={}for _=1,aE-1 do R(J)end
J.heard=aj
end
local ex,ey=(J.ox or 0)+aO-J.bx,(J.oy or 0)+aP-J.by
if not point and(P.wait or 0)<=0 and ex*ex+ey*ey<G.GLIDE_MAX*G.GLIDE_MAX then
J.ox,J.oy=ex,ey
else
J.ox,J.oy=0,0
end
end
end
if not J.over then R(J)end
end
J.ox,J.oy=(J.ox or 0)*G.BALL_EASE,(J.oy or 0)*G.BALL_EASE
aH(J)end
function G.bot(aT)
local target=aT.by+math.sin(aT.frames*0.05)*10
local d=target-aT.l
return{y=aa(-1,min(1,-d/8))}end
function G.pic(ab)return{l=ab.l,rr=ab.rr,bx=ab.bx,by=ab.by,sl=ab.sl,sr=ab.sr,mode=ab.mode,side=ab.side,over=ab.over,winner=ab.winner,flash=ab.flash,score=ab.score,me=ab.side=="L"and ab.l or ab.rr,wait=ab.wait,vx=ab.vx or 0,vy=ab.vy or 0,own=ab.own or"L",ser=ab.ser or 0,clk=U()%1296,dbx=ab.bx+(ab.ox or 0),dby=ab.by+(ab.oy or 0),lvl=ab.lvl or G.LEVEL_START}end
function G.enc(ai)return K.b36(ai.l,2)..K.b36(ai.rr,2)..K.b36(ai.bx+20,2)..K.b36(ai.by+20,2)..K.b36(ai.sl,1)..K.b36(ai.sr,1)..(ai.mode=="versus"and"d"or"c")..(ai.side or"L")..(ai.over and"1"or"0")..(ai.winner or"-")..K.b36(min(35,ai.flash or 0),1)..K.b36(ai.me,2)..K.b36((ai.vx or 0)+600,2)..K.b36((ai.vy or 0)+600,2)..(ai.own or"L")..K.b36((ai.ser or 0)%1296,2)..K.b36(min(35,ai.wait or 0),1)..K.b36((ai.clk or 0)%1296,2)..K.b36(ai.lvl or G.LEVEL_START,1)end
function G.dec(s)if#s<17 then return nil end
local w=s:sub(14,14)return{l=K.unb36(s:sub(1,2)),rr=K.unb36(s:sub(3,4)),bx=K.unb36(s:sub(5,6))-20,by=K.unb36(s:sub(7,8))-20,sl=K.unb36(s:sub(9,9)),sr=K.unb36(s:sub(10,10)),mode=s:sub(11,11)=="d"and"versus"or"cpu",side=s:sub(12,12),over=s:sub(13,13)=="1",winner=w~="-"and w or nil,flash=K.unb36(s:sub(15,15)),me=K.unb36(s:sub(16,17)),vx=#s>=27 and K.unb36(s:sub(18,19))-600 or nil,vy=#s>=27 and K.unb36(s:sub(20,21))-600 or nil,own=#s>=27 and s:sub(22,22)or nil,ser=#s>=27 and K.unb36(s:sub(23,24))or nil,wait=#s>=27 and K.unb36(s:sub(25,25))or nil,clk=#s>=27 and K.unb36(s:sub(26,27))or nil,lvl=#s>=28 and K.unb36(s:sub(28,28))or nil}end
G.INK={net={120,110,170},left={80,220,255},right={255,90,170},ball={255,255,235},digits={244,241,234},}
function G.draw(C,ad,x,y,w,h,a,live)
local k=w/G.W
local I=G.INK
local now=get_global_timer~=nil and get_global_timer()or 0
for aU=6,G.H-6,18 do C.rect(x+(G.W/2-1.5)*k,y+aU*k,3*k,10*k,I.net,0.7*a)end
local ds=24*k/32
local sl,sr=tostring(ad.sl or 0),tostring(ad.sr or 0)if ad.over and live then sl,sr="",""end
K.say(sl,x+(G.W/2-30)*k,y+34*k,ds,I.left,0.85*a,"right")K.say(sr,x+(G.W/2+30)*k,y+34*k,ds,I.right,0.85*a)
local function pad(cx,cy,c)C.quad("glow",x+(cx-12)*k,y+(cy-G.PAD_H/2-10)*k,24*k,(G.PAD_H+20)*k,c,0.35*a)C.rect(x+(cx-G.PAD_W/2)*k,y+(cy-G.PAD_H/2)*k,G.PAD_W*k,G.PAD_H*k,c,a)end
pad(G.PAD_X,ad.l or G.H/2,I.left)pad(G.W-G.PAD_X,ad.rr or G.H/2,I.right)if not ad.over and(ad.wait or 0)<=0 or now%8<5 then
K.dot(C,x+(ad.dbx or ad.bx or 0)*k,y+(ad.dby or ad.by or 0)*k,G.R*k,I.ball,a)end
if(ad.flash or 0)>0 then C.rect(x,y,w,h,I.ball,0.10*a*ad.flash/14)end
local s=9*k/32
local lw=(ad.mode=="versus"or not live)and OF.lang.t("PLAYER 1")or OF.lang.t("YOU")
local rw=ad.mode=="versus"and OF.lang.t("PLAYER 2")or OF.lang.t("CABINET")
local L=G.LEVELS[ad.lvl or G.LEVEL_START]if ad.mode~="versus"and L~=nil then rw=OF.lang.fill("CABINET (@)",string.upper(OF.lang.t(L.name)))end
if live and ad.mode=="versus"then
if ad.side=="L"then lw=OF.lang.t("YOU")else rw=OF.lang.t("YOU")end
end
K.say(lw,x+10*k,y+(G.H-10)*k,s,I.left,0.8*a)K.say(rw,x+w-10*k,y+(G.H-10)*k,s,I.right,0.8*a,"right")if ad.over and ad.winner~=nil and not live then
local word=OF.lang.t(ad.winner=="L"and"LEFT WINS"or"RIGHT WINS")
local ws=18*k/32
K.say(word,x+w/2,y+h*0.52,ws,ad.winner=="L"and I.left or I.right,a,"center")end
if live and not ad.over and ad.mode=="cpu"and now%60<40 then
local word=OF.lang.t("A SECOND PLAYER AT THE OTHER CABINET STARTS A DUEL")
local ws=7*k/32
K.say(word,x+w/2,y+h*0.9,ws,C.ACC,0.8*a,"center")end
end
G.SOUNDS={paddle={file="sound/of_cab_pd_paddle.ogg",gain=0.8,fallback="SOUND_ACTION_BOUNCE_OFF_OBJECT"},wall={file="sound/of_cab_pd_wall.ogg",gain=0.5,fallback="SOUND_MENU_CHANGE_SELECT"},point={file="sound/of_cab_pd_point.ogg",gain=0.9,fallback="SOUND_GENERAL_COIN"},serve={file="sound/of_cab_pd_serve.ogg",gain=0.8,fallback="SOUND_MENU_STAR_SOUND"},}G.DEF=K.game({key="paddle",name="Paddle Duel cabinet",title="PADDLE DUEL",geo="of_cab_duel_geo",tint={255,110,200},W=G.W,H=G.H,new=G.new,step=G.step,pic=G.pic,enc=G.enc,dec=G.dec,draw=G.draw,bot=G.bot,sounds=G.SOUNDS,sound_names={"paddle","wall","point","serve"},stream_every=2,smooth={{"bx","by"},{"l","rr"}},smooth_cut=function(aV,old)return(aV.sl or 0)~=(old.sl or 0)or(aV.sr or 0)~=(old.sr or 0)or(aV.wait or 0)>0 end,hints={{key="Stick",label="Paddle"},{key="Z",label="Cabinet level"},{key="A",label="Play again"},{key="Y",label="Step off"}},rate=400,})
function G.ready()return G.DEF~=nil
end
