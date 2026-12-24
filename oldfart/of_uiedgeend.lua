OF=OF or{}
OF.edgeend=OF.edgeend or{}
local E=OF.edgeend
local floor,min,N=math.floor,math.min,math.max
local function cut()return OF.edge end
local a0
E.GOOD=OF.edge~=nil and OF.edge.GOOD or nil
function E.on()
return OF.edge~=nil
end
E.last={surface=nil,lit=nil,frame=-1}
E.drawn={}
local aO={x=0,y=0,w=0,h=0}
local function mark(bz,g2,ly,ic,lh)
local ct=E.last
ct.surface=bz
E.drawn[bz]=(E.drawn[bz]or 0)+1
ct.frame=get_global_timer~=nil and get_global_timer()or 0
if g2==nil then
ct.lit=nil
else
aO.x,aO.y,aO.w,aO.h=g2,ly,ic,lh
ct.lit=aO
end
end
E.mark=mark
local bj,aH={},0
local function O(s)
s=tostring(s or"")
local cT=bj[s]
if cT~=nil then return cT end
if aH>512 then bj,aH={},0 end
local eh=OF.util.asks(OF.lang,"t")and OF.lang.t(s)or s
cT=string.upper(OF.util.asks(OF.util,"name_safe")and OF.util.name_safe(eh)or eh)
bj[s]=cT
aH=aH+1
return cT
end
E.UP=O
local ax,ad={},0
local function G(s)
s=tostring(s or"")
local cU=ax[s]
if cU~=nil then return cU end
if ad>512 then ax,ad={},0 end
cU=OF.util.asks(OF.util,"name_safe")and OF.util.name_safe(s)or s
ax[s]=cU
ad=ad+1
return cU
end
E.SHOWN=G
local cl={}
local function aj(n)
n=floor(tonumber(n)or 0)
local dJ=cl[n]
if dJ==nil then
dJ=tostring(n)
if n>-100 and n<1000 then cl[n]=dJ end
end
return dJ
end
E.NUM=aj
local bH={}
local function cu(seconds)
seconds=N(0,floor(tonumber(seconds)or 0))
local dK=bH[seconds]
if dK==nil then
dK=string.format("%.0f:%02.0f",floor(seconds/60),seconds%60)
if seconds<3600 then bH[seconds]=dK end
end
return dK
end
E.CLOCK=cu
local bU={}
function E.clock_left(seconds)
seconds=N(0,floor(tonumber(seconds)or 0))
local dL=bU[seconds]
if dL==nil then
dL=cu(seconds).." "..O("left")
if seconds<3600 then bU[seconds]=dL end
end
return dL
end
function E.arrive(g3,from,frames)
local C=cut()
local ei=OF.hud
if ei~=nil and type(ei.calm)=="function"and ei.calm()==true then return 1 end
return C.out_cubic(C.seg(g3 or 1000,from or 0,(from or 0)+(frames or 6)))
end
function E.panel(x,y,w,h,u,a,g4)
local C=cut()
C.rect(x,y,w,h,C.INK,0.94*a)
C.rect(x,y,w,6*u,g4 or C.ACC,a)
end
local fg=math.sin(math.rad(8))
function E.headline_under(word,x,fh,u,t,want,ej,clear)
local C=cut()
local ek=min(want,(ej or 600)/N(1,C.width(word,1)))*u
local ty=fh+(clear or 8)*u-5*ek+(C.width(word,ek)+120*u)*fg
C.headline(word,x,ty,u,t,ek/u,ej)
return ty+80*ek,ek
end
function E.row(x,y,w,h,g5,u,a,el)
local C=cut()
if g5 then
C.lit(x,y,w,h,el or 0,a)
else
C.para(x,y,w,h,el or 0,C.CELL,0.92*a)
end
end
function E.tag(word,x,y,w,h,ge,g6,scale,a)
local C=cut()
C.numtag(word,x,y,w,h,scale,ge,g6,a,10*h/40)
end
local bV={}
function E.side_colour(key)
if key==nil then return nil end
local cm=bV[key]
if cm~=nil then return cm or nil end
local ie=OF.teams
local row=ie~=nil and type(ie.find)=="function"and ie.find(key)or nil
if row~=nil and row.r~=nil then
cm={row.r,row.g,row.b}
else
local C=cut()
cm=(key=="red"and C.RED)or(key=="blue"and C.BLUE)or false
end
bV[key]=cm
return cm or nil
end
function E.side_of(bk)
local g7=OF.teams
if bk==nil or g7==nil or type(g7.of)~="function"then return nil end
if type(g7.in_play)=="function"and not g7.in_play()then return nil end
local key=g7.of(bk)
if key==nil or key==""then return nil end
return key,E.side_colour(key)
end
function E.slab(edge,u,a)
local C=cut()
C.slab(edge*u,540*u,u,0.94*a)
end
local SB={x=530,w=860,top=150,row=44,pitch=50,pad=18,foot=22,head=0.72}
E.SB=SB
local gf=math.sin(math.rad(8))
function E.scoreboard(rows,title,mode,left,bA)
local U=bA~=nil and bA.figure~=nil
local C=cut()
local u,g8,g9=C.unit()
local n=#rows
local w=SB.w*u
local x=min(SB.x*u,g8/2-w/2)
local y=SB.top*u
C.begin(1,u)
local word=O(title)
local want=SB.head
local fi=min(want,420/N(1,C.width(word,1)))*u
local bW=y+28*u
local ha=x+40*u
local hb=bW+(mode~=nil and 30 or 0)*u+8*u-5*fi+(C.width(word,fi)+120*u)*gf
local aM=hb+80*fi+30*u
local cv=aM+32*u
local a1=SB.pitch*u
local aE=SB.row*u
local eo=SB.foot*u
local room=g9-24*u-eo-cv
if n*a1>room and n>0 then
a1=room/n
aE=a1-N(4*u,a1*0.14)
end
local h=cv-y+n*a1+eo
C.rect(x,y,w,h,C.INK,0.95)
C.rect(x,y,w,8*u,C.ACC,1)
if mode~=nil and mode~=""then C.text(mode,ha,bW,0.4*u,C.ACC,1)end
C.headline(word,ha,hb,u,1,fi/u,420)
if left~=nil then
C.text_right(left,x+w-32*u,y+40*u,0.42*u,C.PAPER,1)
end
local teams=OF.teams~=nil and type(OF.teams.in_play)=="function"and OF.teams.in_play()
local dM=false
for i=1,n do if rows[i].ms~=nil then dM=true end end
local ig,hx,bI=x+40*u,x+96*u,x+440*u
local cn,gg=x+640*u,x+770*u
local hs=0.3*u
C.text("#",x+34*u,aM,hs,C.ACC,1)
C.text(O("Player"),hx,aM,hs,C.ACC,1)
if U then teams=false end
if teams then C.text(O("Team"),bI,aM,hs,C.ACC,1)end
if U then C.text(O(bA.figure),bI,aM,hs,C.ACC,1)end
if dM then
local pw=O("Ping")
C.text(pw,cn-C.width(pw,hs)/2,aM,hs,C.ACC,1)
end
if not U then
local fP=O("Score")
C.text(fP,gg-C.width(fP,hs)/2,aM,hs,C.ACC,1)
end
local rx,rw=x+SB.pad*u,w-2*SB.pad*u
local ry=cv
local di=nil
local ts=min(1,aE/(SB.row*u))
for i=1,n do
local row=rows[i]
local mine=row.localIndex==0
local bl=ry+aE/2
C.rect(rx,ry,rw,aE,C.CELL,1)
if mine then
C.rect(rx,ry,rw,aE,C.ACC,0.10)
di=ry
end
local f=N(1,2*u)
local gh=mine and 0.95 or 0.28
C.rect(rx,ry,rw,f,C.ACC,gh)
C.rect(rx,ry+aE-f,rw,f,C.ACC,gh)
C.rect(rx+rw-f,ry,f,aE,C.ACC,gh)
C.rect(rx,ry,(mine and 8 or 6)*u,aE,C.ACC,0.95)
local fQ=mine and C.ACC or C.PAPER
if row.place~=nil then
local pn=aj(row.place)
C.text_cap(pn,ig-C.width(pn,0.5*u*ts)/2+4*u,bl,0.5*u*ts,fQ,1)
end
local bO=hx
local name=G(row.name)
local dj=((teams or U)and bI or cn-80*u)-bO-24*u
local ep=mine and 64*u or 0
local hc=0.42*u*ts
local nw=C.name_cap(name,bO,bl,hc,fQ,1,dj-ep)
if mine then
E.tag(O("You"),bO+nw+12*u,bl-12*u,50*u,24*u,C.ACC,C.HOT,0.24*u,1)
ep=64*u
end
local cw=bO+nw+12*u+(mine and 64*u or 0)
if row.rank~=nil and row.rank~=""then
local eq=O(row.rank)
local gi=min(130*u,C.width(eq,0.24*u*ts)+24*u)
local er=cw
if er+gi<=((teams or U)and bI or cn-80*u)then
E.tag(eq,er,bl-12*u,gi,24*u,C.CELL,C.ACC,0.24*u,1)
cw=er+gi+8*u
end
end
if row.title~=nil and row.title~=""then
local es=O(row.title)
local hd=min(190*u,C.width(es,0.24*u*ts)+24*u)
if cw+hd<=((teams or U)and bI or cn-80*u)then
E.tag(es,cw,bl-12*u,hd,24*u,C.CELL,C.TITLE,0.24*u,1)
end
end
if teams and row.localIndex~=nil then
local key,cV=E.side_of(row.localIndex)
if key~=nil and cV~=nil then
local he=min(24*u,aE-8*u)
C.numtag(O(key),bI,bl-he/2,110*u,he,0.27*u*ts,cV,C.PAPER,1,8*u)
end
end
if row.ms~=nil then
local ms=aj(row.ms)
C.text_cap(ms,cn-C.width(ms,0.42*u*ts)/2,bl,0.42*u*ts,C.PAPER,0.85)
end
local co=G(row.fig or(row.ms==nil and row.right)or"")
if U then
C.name_cap(co,bI,bl,0.36*u*ts,C.SOFT,1,cn-60*u-bI,"where"..tostring(i))
co=""
end
if co~=""then
local fR=C.fit_scale(co,0.56*u*ts,2*(x+w-SB.pad*u-gg)-16*u,0.28*u)
C.text_cap(co,gg-C.width(co,fR)/2,bl,fR,C.ACC,1)
end
ry=ry+a1
end
mark("scoreboard",di and rx or nil,di,rw,aE)
if U and type(bA.mods)=="table"and#bA.mods>0 then
E.scoreboard_mods(bA.mods,x+w+16*u,y,u,g8,g9)
end
C.finish()
return true
end
E.SBM={w=320,row=34,pitch=38,pad=14,head=56}
function E.scoreboard_mods(names,mx,y,u,ih,ii)
local C=cut()
local M=E.SBM
local mw=min(M.w*u,ih-mx-24*u)
if mw<140*u then return false end
local n=#names
local a2,bX=M.pitch*u,M.row*u
local room=ii-24*u-y-M.head*u-M.pad*u
if n*a2>room and n>0 then
a2=room/n
bX=a2-N(3*u,a2*0.12)
end
local h=M.head*u+n*a2+M.pad*u
C.rect(mx,y,mw,h,C.INK,0.95)
C.rect(mx,y,mw,8*u,C.ACC,1)
C.text(O("Mods"),mx+20*u,y+22*u,0.3*u,C.ACC,1)
local ij=min(1,bX/(M.row*u))
local et=y+M.head*u
local gj,hf=mx+M.pad*u,mw-2*M.pad*u
for i=1,n do
local hg=et+bX/2
C.rect(gj,et,hf,bX,C.CELL,1)
C.rect(gj,et,4*u,bX,C.ACC,0.8)
C.name_cap(G(names[i]),gj+14*u,hg,0.34*u*ij,C.PAPER,1,hf-22*u,"sbmod"..tostring(i))
et=et+a2
end
return true
end
local eu={"ST","ND","RD"}
local function cW(place)
local p=floor(tonumber(place)or 0)
if p%100>=11 and p%100<=13 then return"TH"end
return eu[p%10]or"TH"
end
local RS={edge=590,pvx=960,pvy=200,top=110,h=190,line=0.6}
E.RS=RS
local aF={key=nil,at=nil,word=nil,line=nil}
E.RESULT_HEAD=aF
local cj={{action="list",label="Players"}}
function E.result_chrome(cy,i_,score,u,gk,ik)
local C=cut()
local H=OF.hud
E.slab(RS.edge,u,0.96)
local ev=H~=nil and type(H.band_area)=="function"and H.band_area()~=nil
local key=cy.key or cy.title or"results"
if aF.key~=key then aF.key,aF.at=key,nil end
if not ev then aF.at=(aF.at or-1)+1 end
if aF.at~=nil then
local t=E.arrive(aF.at,0,8)
local modes=OF.gamemodes
local kind,ew,line=nil,nil,""
if modes~=nil and type(modes.verdict)=="function"then kind,ew,line=modes.verdict()end
local K=kind~=nil and H~=nil and H.BANNER~=nil and H.BANNER[kind]or nil
local word=O(ew or(K~=nil and K.word)or"Round over")
line=line or""
aF.word,aF.line=word,line
C.rotate(5,RS.pvx*u,RS.pvy*u)
local wide=(2400*u)*t
local gl=-200*u
C.rect(gl,RS.top*u,wide,RS.h*u,C.HOT,1)
C.quad("stripes",gl,RS.top*u,wide,RS.h*u,C.INK,0.12)
C.rect(gl,(RS.top+RS.h-10)*u,wide,12*u,C.ACC,1)
local room=((score~=nil or cy.reach~=nil)and 1380 or 1680)*u
local fj=C.fit_scale(word,2.0*u,room,0.8*u)
word=C.fit(word,fj,room)
local hi=132*u+(2.0*u-fj)*24
C.text(word,120*u,hi+10*u,fj,C.HOT,t)
C.text(word,110*u,hi,fj,C.PAPER,t)
if line~=""then
local ls=C.fit_scale(O(line),RS.line*u,room,0.3*u)
C.mono=true
C.text(C.fit(O(line),ls,room),114*u,(RS.top+RS.h-62)*u,ls,C.PAPER,t)
C.mono=false
end
if score~=nil then
local fS=1.65*u
local w=C.width(score,fS)
C.text(score,min(1700*u,gk-60*u-w/2)-w/2,110*u,fS,C.ACC,t)
end
local a3=cy.reach
if a3~=nil and score==nil then
local fT,ex,fU=0.5*u,2.3*u,0.5*u
local fk=gk-70*u
local ey=tostring(a3.n)
local nw=C.width(ey,ex)
local ww=C.width(O(a3.word),fT)
local fl=fk-N(nw,ww)/2
C.text(O(a3.word),fl-ww/2,(RS.top+6)*u,fT,C.PAPER,t)
C.text(ey,fl-nw/2+6*u,(RS.top+24)*u+5*u,ex,C.INK,t*0.4)
C.text(ey,fl-nw/2,(RS.top+24)*u,ex,C.ACC,t)
if a3.sub~=nil then
local sub=O(a3.sub)
local hj=C.width(sub,fU)
C.text(sub,fl-hj/2,(RS.top+RS.h-50)*u,fU,C.PAPER,t)
end
end
C.unrotate()
end
C.keybar(cj,u,gk,ik,1)
end
local bY={x=1312,w=528,h=488,short=264}
E.MVB=bY
local RB={x=120,y=392,w=960,first=110,row=82,gap=18,pitch=96,step=16,skew=30,
stat=780,score=940,room=980,colMin=120}
E.RB=RB
local am={{},{},{}}
local ba={}
for i=1,16 do ba[i]="result"..i end
local ai={}
function E.results(rows,ao,bJ)
local C=cut()
local H=OF.hud
local u,gm,il=C.unit()
ao=ao or{}
bJ=bJ or 0
local count=min(#rows,16)
local k=E.arrive(bJ,0,9)
C.begin(k,u)
E.result_chrome(ao,bJ,nil,u,gm,il)
local x0=N(RB.x*u,(ao.minX or 0)+24*u)
local first,dl,dN,bP,step=RB.first*u,RB.row*u,RB.gap*u,RB.pitch*u,RB.step*u
local fm=min(bY.x*u,gm-80*u-bY.w*u)
local cX=N(0,N(0,count-1)*step-80*u)
local wk=min(1,N(0.55,(fm-32*u-x0-cX)/(RB.w*u)))
E.lastBoardRight=x0+RB.w*u*wk+cX
local y=RB.y*u
local need=first+dN+N(0,count-1)*bP
local room=(RB.room-RB.y)*u
local s=1
if need>room and count>1 then
s=room/need
first,dl,dN,bP,step=first*s,dl*s,dN*s,bP*s,step*min(1,s*1.5)
end
local ck=N(0.55,s)
local aP=ao.columns
local hk=y-40*u
local hl=aP~=nil and aP[1]~=nil and aP[1]~=""and O(aP[1])or nil
local d1=aP~=nil and aP[2]~=nil and aP[2]~=""and O(aP[2])or nil
local fo=(RB.skew+24)*u
local bZ=x0+(count>1 and(step+(RB.w*wk-80)*u)or RB.w*wk*u)-fo
local aQ,bd=0,0
for i=1,count do
local r=rows[i]
aQ=N(aQ,C.width(G(r.score or""),1))
if r.stat~=nil then bd=N(bd,C.width(G(r.stat),1))end
end
local bn=N(RB.colMin*u*wk,min(200*u,aQ*1.32*u*ck))
local b_=bZ-bn/2
local cz=N(RB.colMin*u*wk,bd*0.9*u*ck)
local cA=bZ-bn-28*u-cz/2
for hm=1,2 do
local word,hn=hm==1 and hl or d1,hm==1 and b_ or cA
if word~=nil then
local gn=C.width(word,0.4*u)
C.para(hn-gn/2-14*u,hk-10*u,gn+28*u,36*u,8*u,C.INK,0.92)
C.text(word,hn-gn/2,hk,0.4*u,C.ACC,1)
end
end
local up=ao.reveal=="up"
if up and H~=nil then H.reveal_cues(ao.key or ao.title or"board",count,bJ)end
for i=#ai,count+1,-1 do ai[i]=nil end
if H~=nil and H.state~=nil then H.state.revealOrder=up and ai or nil end
local dm=y
local fV=false
for i=1,count do
local row=rows[i]
local rk
if up and H~=nil then
local dO=H.reveal_delay(i,count)
ai[i]=dO
rk=H.ease.out_cubic(H.progress(bJ,dO,H.MOTION.reveal.row))
else
rk=E.arrive(bJ,i,6)
end
local P=i==1
local h=P and first or dl
local w=(P and RB.w*wk or RB.w*wk-80)*u
local cB=(1-rk)*-60*u
local ez=x0+(i-1)*step+cB
if rk>0.01 then
if P then
C.lit(ez,dm,w,h,RB.skew*u,rk)
fV=true
else
C.para(ez,dm,w,h,RB.skew*u,C.INK,0.92*rk)
end
local place=row.place or i
local ho=aj(place)
local fW=(P and 1.65 or 1.21)*u*ck
local im=C.width(ho,fW)
C.text(ho,ez+70*u*ck-im/2,dm+(P and 4 or 0)*u*s,fW,
(P or row.you)and C.ACC or C.PAPER,rk)
C.text(cW(place),ez+112*u*ck,dm+14*u*s,0.4*u*ck,C.ACC,rk)
local cY=dm+h/2
local eA=(P and 1.0 or 0.62)*u*ck
local fX=row.out and C.MUTE
or(row.you and C.ACC)
or E.name_ink(row.name)
or(P and C.ACC or C.PAPER)
local nx=ez+168*u*ck
local cZ=(d1~=nil and(cA-cz/2)or(b_-bn/2))-24*u
local bf=cZ-nx-(row.you and not P and 80*u or 0)
local ay=G(row.name)
local nw
local dP=C.fit_scale(ay,eA,bf,eA*0.7)
if C.width(ay,dP)<=bf+0.5 then
nw=C.text_cap(ay,nx,cY,dP,fX,rk)
else
nw=C.rtext(ay,nx,cY,eA,fX,rk,bf,ba[i])
end
if row.you and not P then
E.tag(O("You"),nx+nw+16*u,cY-14*u,56*u,28*u,C.ACC,C.HOT,0.26*u,rk)
end
if row.stat~=nil and d1~=nil then
local st=G(row.stat)
local c_=(P and 0.9 or 0.7)*u*ck
c_=min(c_,C.fit_scale(st,c_,cz,0.3*u))
C.text_cap(st,cA+cB-C.width(st,c_)/2,cY,c_,C.PAPER,rk)
end
local score=G(row.score or"")
if score~=""then
local c0=(P and 1.32 or 0.99)*u*ck
c0=min(c0,C.fit_scale(score,c0,bn,0.3*u))
C.text_cap(score,b_+cB-C.width(score,c0)/2,cY,c0,
row.out and C.MUTE or C.ACC,rk)
end
end
dm=dm+(P and(first+dN)or bP)
end
local top=rows[1]
local io=OF.tournament
if io~=nil and type(io.showing_board)=="function"and io.showing_board()then top=nil end
if ao.noMvp==true then top=nil end
if top~=nil then
local at=(up and H~=nil)and(H.reveal_delay(1,count)+H.MOTION.reveal.row)or 8
local mk=E.arrive(bJ,at,9)
if mk>0.01 then
local t1,t2,t3=am[1],am[2],am[3]
t1[1],t1[2]=G(top.score or""),hl or O("Score")
local aR=rows[2]
local bo=aR~=nil and aR.stat~=nil and G(aR.stat)or""
if d1~=nil and top.stat~=nil and G(top.stat)~=""then
t2[1],t2[2]=G(top.stat),d1
elseif d1~=nil and string.sub(bo,1,1)=="+"then
t2[1],t2[2]=bo,O("Lead")
else
local gp,gq=tonumber(top.score),aR~=nil and tonumber(aR.score)or nil
if gp~=nil and gq~=nil then
t2[1],t2[2]=(gp>=gq and"+"or"")..aj(gp-gq),O("Lead")
else
t2[1],t2[2]=aj(top.place or 1)..cW(top.place or 1),O("Place")
end
end
t3[1],t3[2]=aj(#rows),O("Players")
local own=ao.mvpTiles
if type(own)=="table"and#own>0 then
for i=1,3 do
local t,o=am[i],own[i]
if o~=nil then t[1],t[2]=G(o[1]or""),O(o[2]or"")end
end
end
E.mvp_card(O(G(top.name)),ao.title,am,RB.y*u+(1-mk)*24*u,mk,u,gm)
end
end
mark("results",fV and x0 or nil,y,RB.w*u*wk,first)
C.finish()
return true
end
function E.mvp_frame(x,y,w,h,a,u,eB)
local C=cut()
local ip=36*u
local f=N(1,2*u)
C.rect(x,y,w,h,C.INK,0.96*a)
C.rect(x,y,w,f,C.ACC,0.45*a)
C.rect(x,y+h-f,w,f,C.ACC,0.45*a)
C.rect(x,y,f,h,C.ACC,0.45*a)
C.rect(x+w-f,y,f,h,C.ACC,0.45*a)
C.rect(x,y,w,10*u,C.HOT,a)
C.text(O(eB or"Most valuable"),x+ip,y+34*u,0.36*u,C.ACC,a)
local eC,gr=108*u,46*u
C.numtag("MVP",x+w-ip-eC,y+26*u,eC,gr,0.6*u,C.HOT,C.PAPER,a,12*u)
return ip
end
function E.mvp_name(name,x,y,w,h,want,a,key)
local C=cut()
local u=C.lastUnit or 1
C.rect(x,y+4*u,6*u,h-8*u,C.HOT,a)
local room=w-24*u
local fY=C.fit_scale(name,want,room,want*0.45)
C.name_cap(name,x+22*u,y+h/2,fY,C.ACC,a,room,key)
return fY
end
function E.mvp_card(name,line,tiles,y,a,u,iq)
local C=cut()
local w=bY.w*u
local h=(tiles~=nil and bY.h or bY.short)*u
local x=min(bY.x*u,iq-80*u-w)
local fp=E.mvp_frame(x,y,w,h,a,u)
E.mvp_name(name,x+fp,y+92*u,w-2*fp,72*u,1.05*u,a,"mvp:name")
C.rect(x+fp,y+176*u,w-2*fp,4*u,C.ACC,a)
if line~=nil and line~=""then
C.special(C.fit(line,0.78*u,w-2*fp,FONT_SPECIAL),x+fp,y+194*u,0.78*u,C.PAPER,0.85*a)
end
if tiles~=nil then
local fZ=14*u
local dn=(w-2*fp-2*fZ)/3
local hp=176*u
local by=y+h-fp-hp
for i=1,3 do
local t=tiles[i]
local fq=x+fp+(i-1)*(dn+fZ)
C.rect(fq,by,dn,hp,C.CELL,a)
C.rect(fq,by,dn,4*u,C.ACC,0.9*a)
local f_=t[1]or""
local hq=C.fit_scale(f_,1.2*u,dn-24*u,0.4*u)
C.text_ink(f_,fq+dn/2,by+78*u,hq,C.ACC,a)
local word=t[2]or""
local hr=C.fit_scale(word,0.32*u,dn-20*u,0.2*u)
C.text_ink(word,fq+dn/2,by+140*u,hr,C.PAPER,0.8*a)
end
end
return h
end
local TB={y=400,band=72,row=56,gap=32,colMax=520}
E.TB=TB
local az={key=nil,text=nil}
function E.sides_score(sides)
local n=#sides
if n<2 or n>4 then return nil end
local key=""
for i=1,n do
local s=sides[i].score
if s==nil or s==""then return nil end
key=i==1 and G(s)or(key.." - "..G(s))
end
if az.key~=key then az.key,az.text=key,key end
return az.text
end
function E.team_results(sides,b0,b1)
local C=cut()
local H=OF.hud
local u,ir,gs=C.unit()
b0=b0 or{}
b1=b1 or 0
local n=#sides
local k=E.arrive(b1,0,9)
C.begin(k,u)
E.result_chrome(b0,b1,E.sides_score(sides),u,ir,gs)
local left=N(120*u,(b0.minX or 0)+24*u)
local dQ=1240*u
local eD=TB.gap*u
local ap=min(TB.colMax*u,(dQ-left-(n-1)*eD)/N(1,n))
local total=n*ap+(n-1)*eD
left=N(left,(left+dQ)/2-total/2)
local y=TB.y*u
local most=0
for i=1,n do most=N(most,min(#(sides[i].rows or{}),16))end
local cC=TB.row*u
local room=gs-60*u-y-TB.band*u-16*u
if most*cC>room and most>0 then cC=room/most end
local bK=false
for i=1,n do if sides[i].winner then bK=true end end
local xs=E.teamXs or{}
E.teamXs=xs
for i=n+1,#xs do xs[i]=nil end
local dp=nil
for i=1,n do
local aS=sides[i]
local cx=left+(i-1)*(ap+eD)
xs[i]=cx
local c1=aS.colour or C.MUTE
local b2=(bK and aS.winner)and H.TEAM_LAND[2]or H.TEAM_LAND[1]
local c2=H.ease.out_cubic(H.progress(b1,b2,H.MOTION.reveal.row))
if c2>0.01 then
if aS.winner and b1>=b2 then H.cue_once((b0.key or"team")..":win","stinger")end
local fs=TB.band*u
local cD=(1-c2)*30*u
if aS.winner then
C.hl_A(cx,y+cD,ap,fs,16*u,c2)
dp=cx
end
C.para(cx,y+cD,ap,fs,16*u,c1,c2)
local eE=y+cD+fs/2
local bL=G(aS.score or"")
local eF=0
if bL~=""then eF=C.text_cap_right(bL,cx+ap-32*u,eE,0.8*u,C.PAPER,c2)end
local bB=0
if aS.winner then
bB=124*u
E.tag(O("Winner"),cx+ap-32*u-eF-16*u-bB,eE-16*u,bB,32*u,C.INK,
C.ACC,0.30*u,c2)
bB=bB+16*u
end
local ft=ap-64*u-eF-bB-16*u
C.text_cap(C.fit(O(aS.label or""),0.56*u,ft),cx+32*u,eE,0.56*u,C.PAPER,c2)
local rows=aS.rows or{}
local count=min(#rows,16)
local eG=y+fs+16*u
for j=1,count do
local row=rows[j]
local at=b2+H.reveal_delay(j,count)-H.MOTION.reveal.start
local eH=H.ease.out_cubic(H.progress(b1,at,H.MOTION.reveal.row))*c2
if eH>0.01 then
local rh=cC-8*u
local eI=eG+rh/2
C.para(cx+8*u,eG,ap-16*u,rh,12*u,row.you and C.LIT or C.INK,0.9*eH)
if row.you then C.rect(cx+8*u+6*u,eG,6*u,rh,c1,eH)end
local f0=row.out and C.MUTE or(row.you and C.ACC or C.PAPER)
local f1=G(row.score or"")
local ht=0
if f1~=""then ht=C.text_cap_right(f1,cx+ap-36*u,eI,0.48*u,f0,eH)end
C.name_cap(G(row.name),cx+36*u,eI,0.46*u,f0,eH,ap-96*u-ht)
end
eG=eG+cC
end
end
end
mark("teams",dp,dp and y or nil,ap,TB.band*u)
C.finish()
return left,y,total,gs-60*u-y,xs
end
local MV={x=1312,w=528,h=256}
E.MV=MV
function E.mvp(card,hu,eJ)
local C=cut()
local u,iu,iv=C.unit()
local k=E.arrive(hu,0,9)
C.begin(k,u)
local w,h=MV.w*u,MV.h*u
local x=min(MV.x*u,iu-80*u-w)
local y=iv*(eJ or 0.62)-40*u+(1-k)*24*u
local gt=E.mvp_frame(x,y,w,h,1,u,card.label or"Most valuable")
local nm=O(G(card.name or""))
if nm~=""then E.mvp_name(nm,x+gt,y+84*u,w-2*gt,60*u,0.9*u,1,"mvp:hud")end
C.rect(x+gt,y+156*u,w-2*gt,4*u,C.ACC,1)
if card.stat~=nil and card.stat~=""then
local eK=G(card.stat)
local f2=C.fit_scale(eK,0.9*u,w-2*gt,0.4*u)
C.special(C.fit(eK,f2,w-2*gt,FONT_SPECIAL),x+gt,y+176*u,f2,C.PAPER,1)
end
mark("mvp",nil)
C.finish()
return true
end
function E.band(text,yc,u,hv,sub)
local C=cut()
local gu=djui_hud_get_screen_width()
local t=E.arrive(hv,0,6)
if t<=0 then return end
local h=168*u
local d2=gu/2
C.rotate(5,d2,yc)
local wide=(gu+400*u)*t
C.rect(d2-wide/2,yc-h/2,wide,h,C.HOT,0.96)
C.rect(d2-wide/2,yc+h/2,wide,12*u,C.ACC,1)
local fu=C.fit_scale(text,1.6*u,gu-320*u,0.6*u)
local w=C.width(text,fu)
local hz=yc-38*fu/u*u
C.text(text,d2-w/2+8*u,hz+8*u,fu,C.INK,t)
C.text(text,d2-w/2,hz,fu,C.PAPER,t)
C.unrotate()
if sub~=nil and sub~=""then
local hA=C.special(sub,0,-1000,0.9*u,C.PAPER,0)
C.special(sub,d2-hA/2,yc+h/2+32*u,0.9*u,C.PAPER,t)
end
end
function E.standing_card(eM,title,list,x,y,w,u,a,most)
local C=cut()
local n=min(#list,most or 16)
local dq,dR=48*u,56*u
local h=168*u+n*dR+32*u
local fv=C.card(x,y,w,h,u,a,eM,title)
local i0=C.GRID.CP*u
local d3=fv
local eN=nil
for i=1,n do
local e=list[i]
local mine=e.mine==true
local eO,fw=x+i0,w-2*i0
if mine then
C.lit(eO,d3,fw,dq,12*u,a)
eN=d3
else
C.para(eO,d3,fw,dq,12*u,C.INK,0.94*a)
end
local eP=d3+dq/2
local hB=mine and C.ACC or C.PAPER
C.text_cap(aj(i),eO+24*u,eP,0.44*u,C.ACC,a)
local f3=G(e.right or"")
local iw=f3~=""and C.text_cap_right(f3,eO+fw-24*u,eP,0.5*u,C.ACC,a)or 0
C.name_cap(G(e.name),eO+72*u,eP,0.46*u,hB,a,fw-120*u-iw)
d3=d3+dR
end
return h,eN
end
local aq={}
function E.tournament(list,eQ,title,line,c3)
local C=cut()
local u,i4,ix=C.unit()
C.begin(1,u)
for i=1,#list do
local e=aq[i]or{}
aq[i]=e
e.name,e.right=list[i].name,list[i].right
e.mine=c3~=nil and G(list[i].name)==G(c3)
end
for i=#list+1,#aq do aq[i]=nil end
local h7=C.GRID
local x,w=h7.CX*u,h7.CW*u
local _,eR=E.standing_card(eQ,title,aq,x,120*u,w,u,1,12)
if line~=nil and line~=""then
E.band(string.upper(G(line)),ix*0.30,u,1000)
end
mark("tournament",eR and x+h7.CP*u or nil,eR,w-2*h7.CP*u,48*u)
C.finish()
return true
end
local TT={edge=870,x=96,y=300,w=820,row=64,pitch=76}
E.TT=TT
function E.tournament_table(list,eS,title,line,c4)
local C=cut()
local u,i5,hC=C.unit()
C.begin(1,u)
E.slab(TT.edge,u,0.92)
C.text(eS,TT.x*u,32*u,0.42*u,C.ACC,1)
local gv=E.headline_under(title,TT.x*u,62*u,u,1,1.6,600,8)
local hy=N(TT.y*u,gv+24*u)
local x,w=TT.x*u,TT.w*u
local n=min(#list,16)
local bp,bC=TT.pitch*u,TT.row*u
local room=hC-60*u-hy-40*u
if n*bp>room and n>0 then
bp=room/n
bC=bp-N(4*u,bp*0.15)
end
local s=bC/(TT.row*u)
C.text("#",x,hy,0.36*u,C.ACC,1)
C.text(O("Player"),x+60*u,hy,0.36*u,C.ACC,1)
local hD=O("Total")
C.text(hD,x+w-75*u-C.width(hD,0.36*u)/2,hy,0.36*u,C.ACC,1)
local d4=hy+40*u
local dr=nil
for i=1,n do
local e=list[i]
local name=G(e.name)
local mine=c4~=nil and name==G(c4)
if mine then
C.lit(x-12*u,d4,w+24*u,bC,20*u*s,1)
dr=d4
else
C.para(x-12*u,d4,w+24*u,bC,20*u*s,C.CELL,0.96)
end
local eT=d4+bC/2
local f4=mine and C.ACC or C.PAPER
C.text_cap(aj(i),x+8*u,eT,0.6*u*N(0.6,s),f4,1)
local hE=x+60*u
local eU=G(e.right or"")
local f5=C.fit_scale(eU,0.7*u*N(0.6,s),260*u,0.3*u)
local hF=C.width(eU,f5)
C.text_cap(eU,x+w-75*u-hF/2,eT,f5,C.ACC,1)
C.name_cap(name,hE,eT,0.48*u*N(0.6,s),f4,1,x+w-150*u-hF/2-hE)
d4=d4+bp
end
if line~=nil and line~=""then
E.band(string.upper(G(line)),hC*0.30,u,1000)
end
mark("tournament",dr and x-12*u or nil,dr,w+24*u,bC)
C.finish()
return true
end
local VP={x=1420,y=260,w=440,rowH=58,pitch=68,ease=0.2}
E.VP=VP
local b3={}
local ab,bM={},nil
E.voteShown=ab
local function cE(i,want,fx)
want=N(0,min(1,tonumber(want)or 0))
local was=ab[i]
if was==nil or fx then ab[i]=want return want end
local now=was+(want-was)*VP.ease
if math.abs(now-want)<0.002 then now=want end
ab[i]=now
return now
end
function E.vote(v)
local C=cut()
local u,iy,iz=C.unit()
C.begin(1,u)
local w=VP.w*u
local x=min(VP.x*u,iy-40*u-w)
local dt=22*u
if bM~=v.question then
bM=v.question
for k in pairs(ab)do ab[k]=nil end
end
local fy=OF.util.asks(OF.hud,"calm")and OF.hud.calm()==true
b3=E.wrap_kept(v.question or"",0.6*u,w-2*dt,3)
local nq=#b3
local eV,dS=VP.rowH*u,VP.pitch*u
local h=74*u+nq*26*u+10*u+v.n*dS+44*u
local y=min(VP.y*u,iz-60*u-h)
E.panel(x,y,w,h,u,1)
local cF=v.seconds or 0
C.text(v.kicker or"",x+dt,y+26*u,0.3*u,C.ACC,1)
C.text_cap_right(cu(cF),x+w-dt,y+30*u,0.46*u,cF<=5 and C.HOT or C.PAPER,1)
local gx=C.clamp01(cF/N(1,v.total or 25))
local f6=y+50*u
C.rect(x+dt,f6,w-2*dt,4*u,C.CELL,1)
C.rect(x+dt,f6,(w-2*dt)*gx,4*u,cF<=5 and C.HOT or C.ACC,1)
local qy=y+76*u
for i=1,nq do
C.special(b3[i],x+dt,qy,0.6*u,C.PAPER,1)
qy=qy+26*u
end
local du=qy+10*u
local c5=N(1,v.voters or 1)
local dv=nil
for i=1,v.n do
local d5=v.choices[i]
local mine=v.mine==i
local fz,fB=x+dt,w-2*dt
E.row(fz,du,fB,eV,mine,u,1,12*u)
if mine then dv=du end
local hG=mine and C.ACC or C.PAPER
local c6=0
if d5.count~=nil then
local of=d5.count.."/"..c5
c6=C.width(of,0.34*u)+12*u
C.text_cap_right(of,fz+fB-18*u,du+20*u,0.34*u,C.PAPER,1)
end
C.text_cap(C.fit(d5.label or"",0.44*u,fB-36*u-c6),fz+18*u,du+20*u,0.44*u,hG,1)
if d5.count~=nil then
local gy=d5.tone or C.ACC
local hH,hI,by,gz=fz+18*u,fB-36*u,du+38*u,10*u
local share=cE(i,d5.count/c5,fy)
C.para(hH,by,hI,gz,4*u,C.INK,0.85)
if share>0.001 then C.para(hH,by,N(gz,hI*share),gz,4*u,gy,1)end
end
du=du+dS
end
local hJ=y+h-24*u
local cp=0
if v.status~=nil and v.status~=""then
local hK=O(v.status)
cp=C.width(hK,0.28*u)+16*u
C.text_cap_right(hK,x+w-dt,hJ,0.28*u,C.PAPER,0.85)
end
C.text_cap(C.fit(O(v.hint or""),0.28*u,w-2*dt-cp),x+dt,hJ,0.28*u,C.ACC,1)
mark("vote",dv and x+dt or nil,dv,w-2*dt,eV)
C.finish()
return true
end
local WB={y=205,pad=18,logo=34,gap=12,face=0.95,sub=0.72,line=34,subLine=28,
foot=4,skew=12,maxShare=0.46,drop=18}
E.WB=WB
function E.welcome(text,sub,k,hL,h8,runs)
local C=cut()
local u,hM,i6=C.unit()
C.begin(1,u)
k=C.clamp01(k or 0)
local bq=sub~=nil and sub~=""
local L=WB.logo*u
local h9=WB.pad*u
local gA=hM*WB.maxShare
local room=gA-2*h9-L-WB.gap*u
local gB,ss=WB.face*u,WB.sub*u
local hN=C.rwidth(text or"",gB)
local gC=bq and C.rwidth(sub,ss)or 0
local bQ=min(room,N(hN,gC))
local w=2*h9+L+WB.gap*u+bQ
local h=(WB.line+(bq and WB.subLine or 0))*u+2*10*u+WB.foot*u
local x=hM/2-w/2
local y=WB.y*u-(1-C.clamp01(hL or 1))*WB.drop*u
C.para(x,y,w,h,WB.skew*u,C.INK,0.92*k)
C.para_slice(x,y,w,h,WB.skew*u,h-WB.foot*u,h,C.ACC,k)
local a4=y+10*u+WB.line*u/2
local gD=x+h9+L+WB.gap*u
C.quad("logo",x+h9,(bq and(y+h/2-WB.foot*u/2)or a4)-L/2,L,L,C.PAPER,k)
if runs~=nil and#runs>0 and hN<=bQ+0.5 then
local px=gD
for _,run in ipairs(runs)do
px=px+(C.rtext(run.text,px,a4,gB,run.c,k)or 0)
end
else
C.rtext(text or"",gD,a4,gB,C.PAPER,k,bQ,"welcome")
end
if bq then
C.rtext(sub,gD,a4+(WB.line/2+WB.subLine/2)*u,ss,C.SOFT,k,bQ,"welcome:sub")
end
mark("welcome",x,y,w,h)
C.finish()
return true
end
E.HINT_PLATE={pad=16,a=0.82}
function E.hint_row(list,cG,y,h,u,a)
local C=cut()
local need=0
for i=1,#list do
local eW=list[i]
need=need+C.width(O(eW[2]),0.36*u)+10*u+C.glyph_width(eW[1],nil,h)
+(i<#list and 32*u or 0)
end
if need>0 then
local i1=E.HINT_PLATE.pad*u
C.para(cG-need-i1,y-4*u,need+2*i1,h+8*u,10*u,C.INK,E.HINT_PLATE.a*a)
end
local x=cG
for i=#list,1,-1 do
local dw=list[i]
local label=O(dw[2])
local iA=C.width(label,0.36*u)
x=x-iA
C.text_cap(label,x,y+h/2,0.36*u,C.PAPER,a)
x=x-10*u
local hO=C.glyph_width(dw[1],nil,h)
C.glyph(dw[1],nil,x-hO,y,h,a)
x=x-hO-32*u
end
return cG-x
end
local SC={w=680,h=104,chip=40}
E.SC=SC
local aI={card={},screen={},legend={},prev=nil,next=nil}
local aJ,aK={},{}
function E.straight_lit(C,x,y,w,h,u,a)
local f=N(1,2*u)
C.rect(x,y,w,h,C.CELL,a)
C.rect(x,y,w,h,C.ACC,0.10*a)
C.rect(x,y,w,f,C.ACC,0.95*a)
C.rect(x,y+h-f,w,f,C.ACC,0.95*a)
C.rect(x+w-f,y,f,h,C.ACC,0.95*a)
C.rect(x,y,8*u,h,C.ACC,0.95*a)
end
function E.spectate_card(c,cH,cI,keys)
local C=cut()
local u,sw,sh=C.unit()
local a=C.clamp01(c.alpha or 1)
C.begin(1,u)
local w=min(SC.w*u,cI-cH)
local h=SC.h*u
local br=(c.wayOut~=nil and 1 or 0)+(c.hints and#c.hints or 0)
local bD=br*48*u
local bg=30*u
local bottom=sh-32*u-bD-(br>0 and 12*u or 0)
local x=floor((sw-w)/2)
if x<cH then x=floor(cH)end
if x+w>cI then x=floor(cI-w)end
local y=floor(bottom-#c.notes*bg-12*u-h)
local H=OF.hud
if H~=nil and type(H.claim_floor)=="function"then H.claim_floor(y-16*u)end
E.straight_lit(C,x,y,w,h,u,a)
local hP=40*u
local d6=x+hP
local c7=0
if c.chips and keys~=nil then
local dA=SC.chip*u
local eX=y+22*u
local hQ=C.glyph_width(keys.L,nil,dA)
local hR=C.glyph_width(keys.R,nil,dA)
local fC=C.width("/",0.4*u)
local gE=x+w-hP-hR
local sx=gE-10*u-fC
local lx=sx-10*u-hQ
C.glyph(keys.L,nil,lx,eX,dA,a)
C.text_cap("/",sx,eX+dA/2,0.4*u,C.PAPER,a)
C.glyph(keys.R,nil,gE,eX,dA,a)
aJ.x,aJ.y,aJ.w,aJ.h=lx,eX,hQ,dA
aK.x,aK.y,aK.w,aK.h=gE,eX,hR,dA
aI.prev,aI.next=aJ,aK
c7=x+w-hP-lx+24*u
else
aI.prev,aI.next=nil,nil
end
local bs=x+w-hP-c7
C.text_cap(C.fit(O(c.kind or""),0.32*u,bs-d6),d6,y+26*u,0.32*u,C.PAPER,0.85*a)
local hw=0
if c.health~=nil then
hw=C.text_cap_right(c.health.text,bs,y+58*u,0.44*u,c.health.tone=="bad"and C.HOT or C.PAPER,a)
+20*u
end
if c.role~=nil and c.role~=""then
hw=hw+C.text_cap_right(C.fit(O(c.role),0.36*u,200*u),bs-hw,y+58*u,0.36*u,C.ACC,a)
+20*u
end
local d7=type(c.colour)=="table"and c.colour or C.ACC
C.name_cap(G(c.name or""),d6,y+58*u,0.6*u,d7,a,bs-hw-d6)
if c.line~=nil and c.line~=""then
C.text_cap(C.fit(O(c.line),0.30*u,x+w-hP-d6),d6,y+88*u,0.30*u,C.PAPER,0.85*a)
end
local ny=y+h+12*u
for i=1,#c.notes do
local note=c.notes[i]
local text=C.fit(O(note.text),0.30*u,cI-cH)
local iB=C.width(text,0.30*u)
C.text_cap(text,x+w/2-iB/2,ny+bg/2,0.30*u,
note.tone=="warn"and C.ACC or C.PAPER,(note.tone=="mute"and 0.7 or 1)*a)
ny=ny+bg
end
local base=sh-32*u-40*u
local a5=0
if c.hints then
for r=1,#c.hints do
local eY=E.hint_row(c.hints[r],sw-32*u,base,40*u,u,a)
a5=N(a5,eY)
if r==1 and c.stopHold~=nil then
C.hold_ring(sw-32*u-eY-30*u,base+20*u,15*u,c.stopHold,a,u)
end
base=base-48*u
end
end
if c.wayOut~=nil then
local wx=sw-32*u
for i=#c.wayOut,1,-1 do
wx=wx-C.text_cap_right(O(c.wayOut[i]),wx,base+20*u,0.30*u,C.PAPER,0.7*a)-40*u
end
end
local L=aI
L.card.x,L.card.y,L.card.w,L.card.h=x,y,w,h
L.screen.w,L.screen.h=sw,sh
L.legend.x,L.legend.y,L.legend.w,L.legend.h=sw-32*u-a5,sh-32*u-bD,a5,bD
mark("spectate",x,y,w,h)
C.finish()
return L
end
local aL,aT,aU={},{},{}
E.SPEC_MIDDLE=90
E.SPEC_CHIP_ROOM=150
function E.spectate_tabs(dB,d8,free,auto,list,c8,eZ,cq,a)
local C=cut()
local u=C.unit()
C.begin(1,u)
C.numtag(O("Spectator"),40*u,30*u,260*u,48*u,0.42*u,C.ACC,C.HOT,a,12*u)
local x,y,h=40*u,100*u,40*u
local a6=E.tabWords or{}
E.tabWords=a6
a6[1],a6[2],a6[3]=O(dB),O("Free"),O("Director")
local gF,gG,gH=d8 and not free,free,auto
for i=1,3 do
local w=C.width(a6[i],0.34*u)+40*u
local f7=(i==1 and gF)or(i==2 and gG)or(i==3 and gH)
if f7 then E.straight_lit(C,x,y,w,h,u,a)else C.rect(x,y,w,h,C.INK,0.94*a)end
C.text_ink(a6[i],x+w/2,y+h/2,0.34*u,f7 and C.ACC or C.PAPER,a)
if i==1 then aL.x,aL.y,aL.w,aL.h=x,y,w,h end
if i==3 then aT.x,aT.y,aT.w,aT.h=x,y,w,h end
x=x+w+8*u
end
x=x+16*u
local n=0
local iC=djui_hud_get_screen_width()
local fD=iC/2-E.SPEC_MIDDLE*u
local gI,gJ,room=0.3*u,14*u,E.SPEC_CHIP_ROOM*u
local f8=rawget(_G,"gNetworkPlayers")
local drawn=0
for k=1,n do
local li=list[k]
local np=f8~=nil and f8[li]or nil
local word=C.fit(O(G(np~=nil and np.name or aj(li))),gI,room)
local d9=N(h,C.width(word,gI)+2*gJ)
local ea=k<n and(46*u+6*u)or 0
if x+d9+ea>fD then break end
local bE=li==c8
C.rect(x,y,d9,h,bE and C.LIT or C.CELL,a)
if bE then C.rect(x,y,6*u,h,C.ACC,a)end
local _,c9=E.side_of(li)
if c9~=nil then C.rect(x,y+h-4*u,d9,4*u,c9,a)end
C.text_ink(word,x+d9/2,y+h/2,gI,bE and C.ACC or C.PAPER,a)
if eZ~=nil then
local d=cq[k]or{}
cq[k]=d
d.x,d.y,d.w,d.h,d.li=x,y,d9,h,li
eZ[k]=d
end
x=x+d9+6*u
drawn=k
end
local more=n-drawn
if more>0 then
C.para(x,y,46*u,h,8*u,C.INK,0.94*a)
C.text_ink("+"..aj(more),x+23*u,y+h/2,0.3*u,C.PAPER,a)
x=x+46*u+6*u
end
aU.x,aU.y,aU.w,aU.h=40*u,30*u,x-40*u,y+h-30*u
mark("spectatetabs",nil)
C.finish()
return aL,aT,aU
end
local T={}
local aA={key=nil,text=nil}
function E.onlook_board(dC,lines,a,calm,bF)
local C=cut()
local u,gK,i7=C.unit()
C.begin(1,u)
local fE=calm and 0 or(1-a)*24*u
C.numtag(O("Round on"),316*u,30*u,200*u,48*u,0.38*u,C.INK,C.PAPER,a,12*u)
local key=dC
for i=1,#lines do
if lines[i][2]~="ink"then key=key.."  -  "..G(lines[i][1])end
end
if aA.key~=key then aA.key,aA.text=key,string.upper(key)end
C.text_cap(C.fit(aA.text,0.42*u,gK-540*u-420*u),540*u,54*u,0.42*u,C.PAPER,a)
T.x,T.y,T.w,T.h=316*u,30*u,gK-316*u-420*u,48*u
local n=bF~=nil and min(#bF,3)or 0
if n>0 then
local w,x,y=360*u,gK-40*u-360*u+fE,30*u
local h=62*u+n*52*u+16*u
E.panel(x,y,w,h,u,0.9*a)
C.text(O("Leaders"),x+24*u,y+22*u,0.36*u,C.ACC,a)
for i=1,n do
local e=bF[i]
local hS=y+62*u+(i-1)*52*u
local hT=x+24*u
local hU=C.text_cap_right(aj(e.score),x+w-30*u,hS+20*u,0.5*u,C.ACC,a)
C.name_cap(G(e.name),hT,hS+20*u,0.42*u,C.PAPER,a,x+w-30*u-hU-16*u-hT)
end
T.x,T.y,T.w,T.h=x,y,w,h
end
mark("onlookboard",nil)
C.finish()
return T
end
function E.onlook_map(x,y,size,cJ,inside,a)
local C=cut()
local u=C.unit()
C.begin(1,u)
local top=y-cJ-16*u
E.panel(x,top,size,size+cJ+16*u,u,a)
C.text_cap(O("Map"),x+12*u,top+6*u+(cJ+10*u)/2,0.3*u,C.ACC,a)
mark("onlookmap",nil)
C.finish()
if type(inside)=="function"then inside(x+size/2,y+size/2-4*u,size/2-8*u)end
local r=E.mapDrawn
r.x,r.y,r.w,r.h,r.at=x,top,size,size+cJ+16*u,get_global_timer~=nil and get_global_timer()or 0
end
E.mapDrawn={x=0,y=0,w=0,h=0,at=nil}
function E.map_rect()
local r=E.mapDrawn
local now=get_global_timer~=nil and get_global_timer()or 0
if r.at==nil or now-r.at>2 or now<r.at then return nil end
return r
end
function E.onlook_list_head(x,y,w,h,cK,count,a)
local C=cut()
local u=C.unit()
C.begin(1,u)
E.panel(x,y,w,h,u,a)
C.text(O("Watch"),x+24*u,y+18*u,0.32*u,C.ACC,a)
C.text(C.fit(O(cK),0.56*u,w-140*u),x+24*u,y+44*u,0.56*u,C.PAPER,a)
C.text_right(count,x+w-24*u,y+50*u,0.36*u,C.PAPER,0.8*a)
C.finish()
end
function E.onlook_list_row(R,name,gL,dT,f9,gM,b4,a)
local C=cut()
local u=C.unit()
C.begin(1,u)
if f9 then
C.lit(R.x,R.y,R.w,R.h,10*u,a)
mark("onlooklist",R.x,R.y,R.w,R.h)
else
C.para(R.x,R.y,R.w,R.h,10*u,C.CELL,0.94*a)
C.rect(R.x+10*u,R.y+4*u,4*u,R.h-8*u,gL,a)
end
local e_=R.y+R.h/2
local e0=R.x+24*u
if b4~=nil then e0=e0+C.text_cap(O(b4),e0,e_,0.3*u,C.ACC,a)+10*u end
local hV=0
if dT~=""then
hV=C.text_cap_right(O(dT),R.x+R.w-20*u,e_,0.36*u,gM and C.ACC or C.PAPER,a)+12*u
end
C.name_cap(G(name),e0,e_,0.42*u,f9 and C.ACC or C.PAPER,a,R.x+R.w-20*u-hV-e0)
C.finish()
end
function E.legend_row(items,x,y,room,a,rows,size)
local C=cut()
local u=C.unit()
C.begin(1,u)
local h=size or 36*u
local cL,row=x,1
for _,dD in ipairs(items)do
local gw=C.glyph_width(dD[1],nil,h)
local label=O(dD[2])
local hW=C.width(label,0.34*u)+10*u
if cL+gw+hW-x>room then
if row>=(rows or 1)or cL==x then break end
row,cL,y=row+1,x,y+h+8*u
end
C.glyph(dD[1],nil,cL,y,h,a)
C.text_cap(label,cL+gw+10*u+2*u,y+h/2+2*u,0.34*u,C.INK,0.7*a)
C.text_cap(label,cL+gw+10*u,y+h/2,0.34*u,C.PAPER,a)
cL=cL+gw+hW+24*u
end
C.finish()
return cL-x
end
local bh,aB={},0
local a7={0,0,0}
function E.coloured_line(line,x,hX,scale,a)
local C=cut()
local runs=bh[line]
if runs==nil then
if aB>64 then bh,aB={},0 end
runs=false
local ia=OF.util
if string.find(line,"\\",1,true)~=nil and ia~=nil and type(ia.colour_runs)=="function"then
local da=ia.colour_runs(line)
if#da>0 then
runs={}
local H=OF.hud
for i,run in ipairs(da)do
local r,g,b=run.r,run.g,run.b
if H~=nil and type(H.readable)=="function"then r,g,b=H.readable(r,g,b)end
runs[i]={text=ia.plain(run.text or""),r=r,g=g,b=b}
end
end
end
bh[line]=runs
aB=aB+1
end
if runs==false then return C.text_cap(G(line),x,hX,scale,C.PAPER,a)end
local at=x
for i=1,#runs do
local run=runs[i]
a7[1],a7[2],a7[3]=run.r,run.g,run.b
at=at+C.text_cap(run.text,at,hX,scale,a7,a)
end
return at-x
end
local aV={}
local function b5(C,bR,e1,rows)
local u,iD,iE=C.unit()
local f=e1*u
local pad=40*f
local dU,dV=0.60*f,0.40*f
local aW,height=0,pad
local title=bR.title~=nil and bR.title~=""and O(G(bR.title))or nil
if title~=nil then
aW=N(aW,C.width(title,dU))
height=height+48*f+24*f
end
local n=0
for i=1,rows do
local line=bR.rows[i]
if line~=nil and line~=""then
aW=N(aW,C.width(G(line),dV))
height=height+32*f+16*f
n=n+1
end
end
if n>0 then height=height-16*f end
local w,h=aW+2*pad+8*f,height+pad
local b6=min(1,(iD-8)/w,(iE-8)/h)
if b6<1 then
f,pad,dU,dV,w,h=f*b6,pad*b6,dU*b6,dV*b6,w*b6,h*b6
end
return f,pad,dU,dV,w,h,title
end
function E.sign_size(fF,e2,rows)
local _,_,_,_,w,h=b5(cut(),fF,e2,rows)
return w,h
end
function E.sign(a8,e3,rows,place)
local C=cut()
local u,gN,gO=C.unit()
C.begin(1,u)
local f,pad,ga,hY,w,h,title=b5(C,a8,e3,rows)
local x=(gN-w)*((a8.x or 50)/100)
local y=(gO-h)*((a8.y or 50)/100)
x=N(4,min(x,gN-w-4))
y=N(4,min(y,gO-h-4))
if place~=nil then x,y=place(x,y,w,h,gN,gO)end
C.rect(x,y,w,h,C.INK,0.94)
C.rect(x,y,w,6*f,C.ACC,1)
C.rect(x,y,8*f,h,C.HOT,1)
local gP=x+8*f+pad
local at=y+pad
if title~=nil then
if string.find(a8.title,"\\",1,true)~=nil then
E.coloured_line(string.upper(a8.title),gP,at+24*f,ga,1)
else
C.text_cap(title,gP,at+24*f,ga,C.ACC,1)
end
at=at+48*f+24*f
end
for i=1,rows do
local line=a8.rows[i]
if line~=nil and line~=""then
E.coloured_line(line,gP,at+16*f,hY,1)
at=at+32*f+16*f
end
end
aV.x,aV.y,aV.w,aV.h=x,y,w,h
mark("sign",nil)
C.finish()
return aV
end
local gb={}
function E.tone(name)
local C=cut()
if name=="bad"then return C.HOT end
if name=="info"then return C.BLUE end
if name=="good"then return E.GOOD end
if name=="mute"then return C.MUTE end
if name=="ink"or name=="ink2"then return C.PAPER end
if type(name)=="table"then return name end
return C.ACC
end
local bi,aC={},0
function E.wrap_kept(text,scale,room,most)
local C=cut()
text=tostring(text)
if aC>256 then bi,aC={},0 end
local aX=bi[C.slim and 1 or 0]
if aX==nil then aX={}bi[C.slim and 1 or 0]=aX end
local aY=aX[text]
if aY==nil then aY={}aX[text]=aY end
local hZ=floor(scale*1000)*65536+floor(room)*16+(most or 0)
local db=aY[hZ]
if db==nil then
db={}
C.wrap(text,scale,room,db,most,FONT_SPECIAL)
aY[hZ]=db
aC=aC+1
end
return db
end
function E.report(title,eb,tab,gQ,e4,mine,h_,gR,e5)
local C=cut()
local u,h0,iF=C.unit()
local k=E.arrive(h_,0,9)
C.begin(k,u)
local count=min(#e4,16)
local w=860*u
local x=min(N((gR or 0)+24*u,h0/2-w/2),h0-40*u-w)
local b7,dW=52*u,60*u
local h=168*u+count*dW+72*u
local y=N(40*u,iF/2-h/2)
local fG=C.card(x,y,w,h,u,1,O(eb).."  "..aj(tab).." / "..aj(gQ),O(title))
local i2=C.GRID.CP*u
local dE=fG
for i=1,count do
local line=e4[i]
local you=line.gi~=nil and line.gi==mine
local ec,ed=x+i2,w-2*i2
C.rect(ec,dE,ed,b7,you and C.LIT or C.INK,1)
if you then C.hl_A(ec,dE,ed,b7,0,1)C.rect(ec,dE,ed,b7,C.LIT,1)end
C.rect(ec,dE,8*u,b7,E.tone(line.tone),1)
local gc=dE+b7/2
local iG=C.text_cap(C.fit(G(line.left or""),0.44*u,ed*0.34),ec+28*u,gc,0.44*u,
you and C.ACC or E.tone(line.tone),1)
C.text_cap_right(C.fit(G(line.right or""),0.38*u,ed-iG-72*u),ec+ed-24*u,gc,0.38*u,
C.PAPER,1)
dE=dE+dW
end
local iH=C.special(e5,0,-1000,0.8*u,C.INK,0)
C.special(e5,x+w/2-iH/2,y+h-52*u,0.8*u,C.INK,0.8)
mark("report",nil)
C.finish()
return true
end
local b8={}
a0=function(c,e6)
if c==nil then return nil end
local H=OF.hud
local t=b8[e6]
if t==nil then
t={}
b8[e6]=t
end
if H~=nil and type(H.colour)=="function"then
t[1],t[2],t[3]=H.colour(c)
else
return cut().PAPER
end
return t
end
local aD,X={},{}
local ae,aa={},{}
local aG,ag,dc={},0,{}
function E.name_ink(raw)
if type(raw)~="string"or string.find(raw,"\\".."#",1,true)==nil then return nil end
local kept=aG[raw]
if kept==nil then
kept=dc
local dF,H=OF.util,OF.hud
local runs=dF~=nil and type(dF.colour_runs)=="function"
and dF.colour_runs(raw,{r=-1,g=-1,b=-1})or{}
for i=1,#runs do
local run=runs[i]
if run.r~=-1 and G(run.text or"")~=""then
local r,g,b=run.r,run.g,run.b
if H~=nil and type(H.readable)=="function"then r,g,b=H.readable(r,g,b)end
kept={r,g,b}
break
end
end
if ag>=64 then aG,ag={},0 end
aG[raw]=kept
ag=ag+1
end
if kept==dc then return nil end
return kept
end
local bt={}
for i=1,32 do bt[i]="board"..i end
local J={tw=0,sc=1,th=20,nw=0}
E.BOARD_SHARE={0.22,0.4}
E.BOARD_NAME_FLOOR=60
local cM=6
local av,aw={},1
local function dd(title,rows,count,line,headings,ee,wide,share,cN,u,iI,iJ,iK)
local measure=djui_hud_measure_text
local s1,s2,e7=E.BOARD_SHARE[1],E.BOARD_SHARE[2],E.BOARD_NAME_FLOOR
for k=1,#av do
local r=av[k]
if r.count==count and r.line==line and r.title==title and r.titleRight==cN
and r.headings==headings and r.columns==ee and r.wide==wide and r.share==share
and r.u==u and r.sw==iI and r.sh==iJ and r.px==iK and r.measure==measure
and r.s1==s1 and r.s2==s2 and r.floor==e7 then
local names,e8,places=r.names,r.rights,r.places
local same=true
for i=1,count do
local e=rows[i]
if e.name~=names[i]or e.right~=e8[i]or e.place~=places[i]then
same=false
break
end
end
if same then return r end
end
end
return nil
end
local function de(title,rows,count,line,headings,ef,wide,share,cO,u,iL,iM,iN,
iO,whole,iP,iQ,nw,fH)
local r=av[aw]
if r==nil then
r={names={},rights={},places={},shown={},shownRight={}}
av[aw]=r
end
aw=aw%cM+1
r.count,r.line,r.title,r.titleRight,r.headings,r.columns,r.wide,r.share=count,line,title,
cO,headings,ef,wide,share
r.u,r.sw,r.sh,r.px,r.measure=u,iL,iM,iN,djui_hud_measure_text
r.s1,r.s2,r.floor=E.BOARD_SHARE[1],E.BOARD_SHARE[2],E.BOARD_NAME_FLOOR
local names,b9,places,dX,bu=r.names,r.rights,r.places,r.shown,r.shownRight
for i=1,count do
local e=rows[i]
names[i],b9[i],places[i]=e.name,e.right,e.place
dX[i],bu[i]=ae[i],aa[i]
end
for i=count+1,#names do names[i],dX[i],bu[i]=nil,nil,nil end
for i=count+1,#places do places[i]=nil end
for i=count+1,#b9 do b9[i]=nil end
r.tw,r.whole,r.sc,r.th,r.nw,r.chipW=iO,whole,iP,iQ,nw,fH
end
function E.forget_words()
bj,aH={},0
ax,ad={},0
av,aw={},1
E.wordsForgot=(E.wordsForgot or 0)+1
end
local bN,bb=nil,nil
function E.words_watch()
local L=OF.lang
local now=(L~=nil and type(L.current)=="function")and L.current()or nil
local list=gGlobalSyncTable~=nil and gGlobalSyncTable.ofFilter or nil
if now~=bN or list~=bb then
bN,bb=now,list
E.forget_words()
end
end
hook_event(HOOK_UPDATE,function()E.words_watch()end)
E.spanStats={hits=0,misses=0,mismatches=0}
local aZ
function E.board_span(title,rows,count,line,headings,a9,wide,share,ak)
local C=cut()
local u,gS,gT=C.unit()
local gU=C.px_per_unit()
local kept=dd(title,rows,count,line,headings,a9,wide,share,ak,u,gS,gT,gU)
if kept~=nil then
local bS=E.spanStats
bS.hits=bS.hits+1
local i3=OF.util
if i3~=nil and i3.passMemoProbe then
local iR,whole,iS,iT,nw=aZ(title,rows,count,line,headings,a9,wide,share,
ak,C,u,gS,gT,gU,true)
local same=iR==kept.tw and whole==kept.whole and iS==kept.sc and iT==kept.th
and nw==kept.nw and J.chipW==kept.chipW
for i=1,count do
if ae[i]~=kept.shown[i]or aa[i]~=kept.shownRight[i]then same=false end
end
if not same then bS.mismatches=bS.mismatches+1 end
end
local fI,cP=kept.shown,kept.shownRight
for i=1,count do ae[i],aa[i]=fI[i],cP[i]end
J.share=share
J.rows,J.count,J.line,J.headings,J.columns,J.wide,J.u=rows,count,line,
headings,a9,wide,u
J.tw,J.sc,J.th,J.nw,J.chipW=kept.tw,kept.sc,kept.th,kept.nw,kept.chipW
J.titleRight=ak
return kept.tw,kept.whole,kept.sc,kept.th,kept.nw
end
E.spanStats.misses=E.spanStats.misses+1
return aZ(title,rows,count,line,headings,a9,wide,share,ak,C,u,gS,gT,gU,false)
end
aZ=function(title,rows,count,line,headings,al,wide,share,ah,C,u,iU,iV,iW,eg)
local dG=share
local e9=N(20*u,line-4*u)
local df=min(1.0*u,e9/34)
local nw,vw,ca=0,0,0
for place=1,count do
local entry=rows[place]
local name=G(entry.name or"")
local cQ=entry.right~=nil and G(entry.right)or""
ae[place],aa[place]=name,cQ
local w=C.rwidth(name,df)
if w>nw then nw=w end
local r=cQ~=""and C.rwidth(cQ,df)or 0
if r>vw then vw=r end
local h1=C.rwidth(aj(entry.place or place),1.05*df)
if h1>ca then ca=h1 end
end
local cR=N(e9,ca+10*u+10*u)
local fJ=(wide~=nil and wide>1)and(wide-1)*48*u or 0
local fixed=cR+10*u+18*u+vw+fJ+20*u
J.share=share
local fK=(wide~=nil and wide>1)and wide or 1
share=E.BOARD_SHARE[al==2 and 2 or 1]*djui_hud_get_screen_width()*fK
*((type(share)=="number"and share>0 and share<1)and share or 1)
local room=N(E.BOARD_NAME_FLOOR*u,(share-(al==2 and 12*u or 0))/(al==2 and 2 or 1)-fixed)
if nw>room then nw=room end
local dH=fixed+nw
if headings>0 then
local fL=(ah~=nil and ah~="")and(C.rwidth(ah,0.9*df)+24*u)or 0
dH=N(dH,C.rwidth(O(G(title or"")),0.9*df)+40*u+fL)
end
local whole=al==2 and(2*dH+12*u)or dH
J.rows,J.count,J.line,J.headings,J.columns,J.wide,J.u=rows,count,line,
headings,al,wide,u
J.tw,J.sc,J.th,J.nw,J.chipW=dH,df,e9,nw,cR
J.titleRight=ah
if not eg then
de(title,rows,count,line,headings,al,wide,dG,ah,u,iU,iV,iW,
dH,whole,df,e9,nw,cR)
end
return dH,whole,df,e9,nw
end
function E.board(x,y,title,rows,aN,count,line,per,ib,g1,h2,gV,headings,dY,
bG,gW,iX,h3,height)
if OF.util.asks(OF.edgehud,"hidden")and OF.edgehud.hidden()then return end
local C=cut()
local u=C.unit()
C.begin(1,u)
local sk=10*u
local tw,sc,th,nw
if J.rows==rows and J.count==count and J.line==line and J.headings==headings
and J.columns==bG and J.wide==aN.wide and J.share==aN.share
and J.u==u and J.titleRight==aN.titleRight then
tw,sc,th,nw=J.tw,J.sc,J.th,J.nw
else
local whole
tw,whole,sc,th,nw=E.board_span(title,rows,count,line,headings,bG,aN.wide,aN.share,
aN.titleRight)
end
local left=x-gW
local bw=J.chipW or th
if headings>0 then
local cb=nil
local tc=aN.titleColour
if type(tc)=="table"then
local r,g,b=tc.r or tc[1],tc.g or tc[2],tc.b or tc[3]
if type(r)=="number"and type(g)=="number"and type(b)=="number"then
aD[1],aD[2],aD[3]=r,g,b
cb=aD
end
end
local fa,hh=y,th-4*u
if cb~=nil then
C.para(left,fa,tw,hh,sk,cb,1)
else
C.para(left,fa,tw,hh,sk,C.INK,0.94)
C.para_slice(left,fa,tw,hh,sk,hh-4*u,hh,C.ACC,1)
end
local cc=cb~=nil and C.readable(C.PAPER,cb)or C.ACC
C.rtext(O(G(title or"")),left+18*u,fa+hh/2,0.9*sc,cc,1)
local total=aN.titleRight
if total~=nil and total~=""then
local w=C.rwidth(total,0.9*sc)
C.rtext(total,left+tw-18*u-sk-w,fa+hh/2,0.9*sc,cc,1)
end
end
local cd=aN.colour
local sides=cd==nil and OF.teams~=nil and type(OF.teams.in_play)=="function"and OF.teams.in_play()
for place=1,count do
local entry=rows[place]
local ce=place-1
local a_=left
if bG==2 and ce>=per then
ce=ce-per
a_=left+tw+12*u
end
if dY==nil or ce<dY then
local cf=y+line*(ce+headings)
local fc=cf+th/2
local mine=entry.localIndex==0
local bT=aa[place]
local cr=entry.dim==true or entry.out==true or bT=="out"
local a=cr and 0.6 or 1
C.para(a_,cf,tw,th,sk,C.INK,0.88*a)
local cg=3*u
if mine then
C.para(a_-cg,cf-cg,bw+2*cg,th+2*cg,sk*(th+2*cg)/th,C.ACC,1)
C.para(a_,cf,bw,th,sk,C.INK,1)
else
C.para(a_,cf,bw,th,sk,C.TRACK,a)
end
local cs=mine and C.ACC or C.PAPER
if cr then cs=C.MUTE end
if cd~=nil and not cr then
local r,g,b=cd(entry.place or place)
if type(r)=="number"and type(g)=="number"and type(b)=="number"then
X[1],X[2],X[3]=C.legible_rgb(r,g,b,C.HUD_PLATE)
cs=X
end
elseif sides and entry.localIndex~=nil and not mine and not cr then
local cS=OF.teams.find(OF.teams.of(entry.localIndex))
if cS~=nil then
X[1],X[2],X[3]=C.legible_rgb(cS.r,cS.g,cS.b,C.HUD_PLATE)
cs=X
end
elseif not mine and not cr then
cs=E.name_ink(entry.name)or cs
end
local dg=aj(entry.place or place)
C.rtext_ink(dg,a_+bw/2,fc,1.05*sc,mine and C.ACC or C.PAPER,a,mine)
if bT~=""then
C.rtext(bT,a_+tw-20*u-C.rwidth(bT,sc),fc,sc,cr and C.MUTE or C.PAPER,1)
end
C.rtext(ae[place],a_+bw+10*u,fc,sc,cs,a,nw,bt[place])
end
end
E.lastBoard=E.lastBoard or{}
E.lastBoard.x,E.lastBoard.y,E.lastBoard.w,E.lastBoard.nameW=left,y,tw,nw
mark("board",nil)
C.finish()
end
function E.feed_line(x,y,h,e,ch,strip,k)
if OF.util.asks(OF.edgehud,"hidden")and OF.edgehud.hidden()then return end
local C=cut()
local u=C.unit()
C.begin(1,u)
local fM=min(0.8*u,h/34)
local pad,dZ=12*u,7*u
local lt=ch~=nil and G(ch)or nil
local rt=e.right~=nil and G(e.right)or nil
local lw=lt~=nil and C.rwidth(lt,fM)or 0
local h4=rt~=nil and C.rwidth(rt,fM)or 0
local w=pad*2+8*u+(lw>0 and lw or 0)+(h4>0 and dZ+h4+12*u+dZ or 0)+10*u
local gX=8*u
C.para(x-14*u,y,w+14*u,h,gX,e.mine and C.LIT or C.INK,0.85*k)
C.rect(x,y,4*u,h,a0(strip or"accent","strip")or C.ACC,k)
local fd=y+h/2
local tx=x+pad+4*u
if lt~=nil then
local fe=rt~=nil and a0(e.leftColour or"ink","left")or C.PAPER
if e.mine and rt==nil then fe=C.ACC end
C.rtext(lt,tx,fd,fM,fe,k)
tx=tx+lw+dZ
end
if rt~=nil then
if lt~=nil then
C.quad("chev",tx,fd-6*u,12*u,12*u,e.icon=="kill"and C.HOT or C.ACC,k)
tx=tx+12*u+dZ
end
C.rtext(rt,tx,fd,fM,a0(e.rightColour or"ink","right"),0.9*k)
end
mark("feed",nil)
C.finish()
end
E.COUNT_DIGIT=1.2
E.COUNT_FILL=1.5
E.COUNT_SHADOW=5
E.TITLE_CAP={top=12,base=53}
function E.title_word(s,iY,iZ,fN,face,a,fO,d_,off)
local C=cut()
local w=C.width(s,fN)
local x,y=iY-w/2,iZ-(E.TITLE_CAP.top+E.TITLE_CAP.base)*0.5*fN
if d_>0 then
C.flat=true
C.text(s,x+off,y+off,fN,fO,a*d_)
C.flat=false
end
C.text(s,x,y,fN,face,a)
return w
end
function E.count_digit(word,gY,gZ,dI,col,a,off)
local C=cut()
local H=OF.hud
local ox,oy
if H~=nil and type(H.ink_at)=="function"and H.INK~=nil and H.INK.title~=nil then
local l,r=H.ink_at(word,FONT_MENU,dI)
ox,oy=(l+r)*0.5,(H.INK.title.top+H.INK.title.base)*0.5*dI
else
local b=C.ink_box(word)
ox,oy=(b[1]+b[3])*0.5*dI,(b[2]+b[4])*0.5*dI
end
off=off or E.COUNT_SHADOW*dI
local half=off/2
C.rotate(C.SLANT,gY,gZ)
C.text(word,gY-ox+half,gZ-oy+half,dI,C.HOT,a,FONT_MENU)
C.text(word,gY-ox-half,gZ-oy-half,dI,col,a,FONT_MENU)
C.unrotate()
end
function E.count_ring(h5,h6,n,ci,bx,size)
local C=cut()
local H=OF.hud
ci=C.clamp01(ci or 0)
size=size or 1
C.begin(1,C.unit())
local dh=H.COUNT_FLOOR or 90
local d0=dh+(255-dh)*(1-H.ease.in_cubic(H.progress(ci,0.73,0.27)))
local tick=N(4,7*min(1,bx/78))
for i=0,11 do
local gd=-math.pi/2+i*math.pi/6
local ff=(i/12)>=ci
H.diamond(h5+math.cos(gd)*bx,h6+math.sin(gd)*bx,
ff and tick or tick*0.7,ff and C.ACC or H.C.mute,d0*(ff and 1 or 0.5))
end
local g_=H.ease.out_back(ci/0.2)
local g0=(1.6-0.6*g_)*size
local rest=bx/78*E.COUNT_DIGIT*E.COUNT_FILL*size
E.count_digit(aj(n),h5,h6,rest*g0/size,C.PAPER,d0/255,E.COUNT_SHADOW*rest)
mark("countring",nil)
C.finish()
return true
end
function E.ready()
return true
end
