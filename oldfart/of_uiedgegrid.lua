OF=OF or{}
OF.edgegrid=OF.edgegrid or{}
local J=OF.edgegrid
local floor,min,al,cr=math.floor,math.min,math.max,math.ceil
local function cut()return OF.edge end
local function cb()
if get_global_timer==nil then return 0 end
return get_global_timer()or 0
end
local function calm()
local ct=OF.hud
return ct~=nil and type(ct.calm)=="function"and ct.calm()==true
end
local bp,aj=-1,0
local function aO(dh)
local now=cb()
if now==bp then aj=aj+1 else bp,aj=now,0 end
if aj>=20 then return(dh or 0)+10000 end
return dh
end
J.settled=aO
local function O(s)
s=tostring(s or"")
if OF.util~=nil and type(OF.util.plain)=="function"then return OF.util.plain(s)end
return s
end
local bY={}
local am=0
local function kept(key,build,a,b,c)
local bI=bY[key]
if bI~=nil then return bI end
if am>512 then bY,am={},0 end
bI=build(a,b,c)
bY[key]=bI
am=am+1
return bI
end
local function aX(cu,out,i,x,y,w,h)
local r=cu[i]
if r==nil then
r={}
cu[i]=r
end
r.x,r.y,r.w,r.h=x,y,w,h
out[i]=r
return r
end
function J.picture(card,x,y,s,a)
local C=cut()
local cv=OF.hud
local bq=card.art~=nil and cv~=nil and cv.CARD_ART~=nil and cv.CARD_ART[card.art]or nil
if type(bq)=="function"then
local ok,done=pcall(bq,x,y,s,s,255*a*C.k,card)
if ok and done then return true end
end
local aP=OF.util
if card.random and aP~=nil and type(aP.random_painting)=="function"
and aP.random_painting(x,y,s/64,floor(255*a*C.k+0.5))then
return true
end
if card.level~=nil and aP~=nil and type(aP.painting_for_place)=="function"then
if aP.painting_for_place(card.level,card.area or 1,x,y,s/64,floor(255*a*C.k+0.5))then
return true
end
end
C.rect(x,y,s,s,C.CELL,a)
local letter=string.upper(string.sub(O(card.name or"?"),1,1))
C.text_ink(letter,x+s/2,y+s/2,s/140,C.MUTE,a)
return false
end
function J.splat_count(n,dM,dN,size,du,dO,a)
local C=cut()
C.quad("splat",dM-size/2,dN-size/2,size,size,du or C.HOT,a)
C.text_ink(kept("n"..n,tostring,n),dM,dN,size/150,dO or C.PAPER,a)
end
J.MAP={x=96,y=316,tile=240,inset=8,bar=56,gapX=32,gapY=16,cols=5,rows=2,
pageY=956,edge=485,name=0.48}
function J.map_cols(count)
return al(1,min(J.MAP.cols,count or 1))
end
local cm,ao={},{}
J.mapState={first=0,shown=0,total=0,counter="",rects=ao}
local function bJ(page,cZ)
return string.upper(OF.lang.t("Page")).." "..page.." / "..cZ
end
local function bt(a,b,n)
return a.."-"..b.." / "..n
end
function J.map_grid(a_,bu,cw)
local C=cut()
for k in pairs(ao)do ao[k]=nil end
if a_==nil or#a_==0 then return ao,0 end
bu=bu or{}
local M=J.MAP
local u=C.unit()
local n=#a_
local aQ=J.map_cols(n)
local rows=M.rows
local di=al(1,min(n,bu.selected or 1))
local bK=cr(n/aQ)
local first=floor(floor((di-1)/aQ)/rows)*rows
local c_=calm()
cw=aO(cw)
C.begin(1,u)
local bX,B,I=M.tile*u,M.bar*u,M.inset*u
local bZ,cz=nil,nil
local a0=0
for r=0,rows-1 do
for c=0,aQ-1 do
local i=(first+r)*aQ+c+1
local card=a_[i]
if card~=nil then
a0=i
local order=r*aQ+c
local t=1
if not c_ then t=C.out_cubic(C.seg(cw or 99,1+order*0.8,6+order*0.8))end
local x=(M.x+c*(M.tile+M.gapX))*u
local y=(M.y+r*(M.tile+M.bar+M.gapY))*u
local dy=(1-t)*40*u
local a=t
local cA=i==di
C.rect(x,y+dy,bX,bX,C.CELL,a)
J.picture(card,x+I,y+I+dy,bX-2*I,a)
C.rect(x,y+bX+dy,bX,B,C.INK,0.95*a)
C.rect(x,y+bX+dy,bX,4*u,C.ACC,(cA and 1 or 0.85)*a)
local mine=bu.mine==i
local room=bX-48*u-(mine and 40*u or 0)
local full=card.ofPlain
if full==nil or card.ofPlainOf~=card.name then
full=O(card.name or"")
card.ofPlain,card.ofPlainOf=full,card.name
end
local dP=C.fit_scale(full,M.name*u,room,0.34*u)
C.text_cap(C.fit(full,dP,room),x+24*u,y+bX+4*u+(B-4*u)/2+dy,dP,
cA and C.ACC or C.PAPER,a)
if mine then C.tick(x+bX-24*u-28*u,y+bX+4*u+(B-4*u)/2-14*u+dy,28*u,true,a)end
local a5=card.voters
if type(a5)=="table"and#a5>0 then
J.splat_count(#a5,x+bX-28*u,y+24*u+dy,88*u,C.HOT,C.PAPER,a)
end
if cA then bZ,cz=x,y+dy end
aX(cm,ao,i,x,y,bX,bX+B)
end
end
end
if bZ~=nil then C.hl_frame(bZ,cz,bX,bX+B,1)end
local a1=cr(bK/rows)
if a1>1 then
local page=floor(first/rows)+1
local py=M.pageY*u
local eq=C.text_cap(kept("p"..page.."/"..a1,bJ,page,a1),M.x*u,py,0.40*u,C.ACC,1)
local er=M.x*u+al(eq+40*u,160*u)
for p=1,min(a1,12)do
C.para(er+(p-1)*96*u,py-8*u,80*u,16*u,6*u,p==page and C.ACC or C.CHIP,1)
end
end
C.finish()
local S=J.mapState
S.first,S.total=first,n
local from=first*aQ+1
if S.from~=from or S.shown~=a0 or S.n~=n then
S.from,S.shown,S.n=from,a0,n
S.counter=bt(from,a0,n)
end
return ao,first
end
local ap={{key="A",label="Pick"},{key="<>",label="Move"},{key="B",label="Back"}}
function J.map_hints()
local input=OF.input
local says=input~=nil and type(input.device_says)=="function"and input.device_says or nil
if says~=nil then
ap[1].key=says("A","Click")
ap[2].key=says("<>","Point")
ap[3].key=says("B","Right-click")
end
return ap
end
J.VOTE_CURSOR={lift=18,thick=8}
J.VOTE={y=760,h=216,w=560,gap=24,left=96,room=1728,pic=168,pad=24,bar=6,pips=5}
local b_,ag={},{}
J.voteRects=ag
local aq={}
local aR={}
local a6={}
local function bw(bx)
bx=al(0,floor(bx))
return string.format("%.0f:%02.0f",floor(bx/60),bx%60)
end
local function bL(v)return"+"..v end
local function aZ(n,of)return tostring(n).."/"..tostring(of)end
local X,ak=0,nil
J.voteShown={}
J.VOTE_EASE=0.18
function J.vote_share(i,want)
want=al(0,min(1,tonumber(want)or 0))
local was=J.voteShown[i]
if was==nil or calm()then
J.voteShown[i]=want
return want
end
local now=was+(want-was)*J.VOTE_EASE
if math.abs(now-want)<0.002 then now=want end
J.voteShown[i]=now
return now
end
local function bz(n,of)
return OF.lang.fill("@ of @ voted",tostring(n),tostring(of))
end
local function bk(count)
for i=1,count do
local list=aq[i]
if list==nil then
list={}
aq[i]=list
end
for k=#list,1,-1 do list[k]=nil end
aR[i]=false
end
local mv=OF.mapvote
if mv==nil or not OF.util.asks(OF.gamemodes,"participants")or gPlayerSyncTable==nil then return 0 end
local everybody=OF.gamemodes.participants()
for _,entry in ipairs(everybody)do
local row=gPlayerSyncTable[entry.localIndex]
local pick=row~=nil and row[mv.ROW_KEY]or 0
if type(pick)=="number"and pick>=1 and pick<=count then
local dQ=gNetworkPlayers~=nil and gNetworkPlayers[entry.localIndex]or nil
local raw=dQ~=nil and dQ.name or"?"
local name=a6[raw]
if name==nil then
name=O(raw)
a6[raw]=name
end
local list=aq[pick]
list[#list+1]=name
if entry.localIndex==0 then aR[pick]=#list end
end
end
return#everybody
end
local function bM()return string.upper(OF.lang.t("Just played"))end
function J.just_tag(x,bottom,room,u,a)
local C=cut()
local word=kept("justPlayed",bM)
local dR=C.fit_scale(word,0.30*u,room-26*u,0.22*u)
local c0=34*u
local es=math.min(room,C.width(word,dR)+26*u)
local dv=bottom-c0
C.rect(x,dv,es,c0,C.INK,0.92*a)
C.rect(x,dv,5*u,c0,C.ACC,a)
C.text_cap(word,x+15*u,dv+c0/2,dR,C.ACC,a)
return word
end
local av={0,0,0}
local function bN(i,card,x,y,w,u,a,dj)
local C=cut()
local V=J.VOTE
local h,dl,S=V.h*u,V.pad*u,V.pic*u
local aS=card.tone or C.ACC
C.rect(x,y,w,h,dj and C.LIT or C.INK,0.94*a)
C.rect(x,y,w,V.bar*u,aS,a)
C.rect(x+dl-4*u,y+dl-4*u,S+8*u,S+8*u,C.CELL,a)
J.picture(card,x+dl,y+dl,S,a)
if card.just then J.just_tag(x+dl,y+dl+S,S,u,a)end
local cB=x+dl+S+24*u
local aJ=x+w-64*u
local n=type(card.voters)=="table"and#card.voters or 0
local room=aJ-48*u-cB
local full=O(card.name or"")
local dS=C.fit_scale(full,0.56*u,room,0.38*u)
C.text_cap(C.fit(full,dS,room),cB,y+56*u,dS,dj and C.FIXED_ACC or C.PAPER,a)
local everybody=al(1,X)
local share=J.vote_share(i,n/everybody)
local dT,by,dw=cB,y+92*u,V.bar*3*u
local dU=al(40*u,aJ-56*u-cB)
C.para(dT,by,dU,dw,6*u,C.CHIP,a)
if share>0.001 then C.para(dT,by,al(dw,dU*share),dw,6*u,aS,a)end
local of=kept("n"..n.."/"..X,aZ,n,X)
C.text_ink(of,aJ,y+64*u,0.56*u,C.PAPER,a)
local vw=C.width(string.upper(OF.lang.t(n==1 and"Vote"or"Votes")),0.30*u)
C.text_cap(string.upper(OF.lang.t(n==1 and"Vote"or"Votes")),aJ-vw/2,y+120*u,0.30*u,C.ACC,a)
if ak==i then
local t4=4*u
C.rect(x,y,w,t4,aS,a)
C.rect(x,y+h-t4,w,t4,aS,a)
C.rect(x,y,t4,h,aS,a)
C.rect(x+w-t4,y,t4,h,aS,a)
end
local names=aq[i]
local nx,ny,c1=cB,y+152*u,32*u
local c2=x+w-dl
if names==nil or#names==0 then
local mr,mg,mb=C.legible_rgb(C.MUTE[1],C.MUTE[2],C.MUTE[3],C.HUD_PLATE)
av[1],av[2],av[3]=mr,mg,mb
C.text_cap(OF.lang.t("nobody yet"),nx,ny+c1/2,0.30*u,av,a)
return
end
for k=1,#names do
local nm=names[k]
local tw=C.width(nm,0.30*u)+24*u
local rest=#names-k
if nx+tw>c2-(rest>0 and 56*u or 0)then
C.text_cap(kept("+"..(rest+1),bL,rest+1),nx,ny+c1/2,0.32*u,C.ACC,a)
break
end
C.para(nx,ny,tw,c1,6*u,C.CHIP,a)
C.text_cap(nm,nx+12*u,ny+c1/2,0.30*u,aR[i]==k and C.ACC or C.PAPER,a)
nx=nx+tw+8*u
end
end
function J.map_vote(ah,T,aK,aA)
local C=cut()
for k in pairs(ag)do ag[k]=nil end
if ah==nil or#ah==0 then return ag end
T,aA=T or{},aA or{}
local V=J.VOTE
local u,sw,dV=C.unit()
local n=min(#ah,4)
local aB=calm()
local phase=T.phase or"vote"
local everybody=bk(n)
X=everybody
ak=nil
do
local best,bA=0,0
for i=1,n do
local c=type(ah[i].voters)=="table"and#ah[i].voters or 0
if c>best then best,bA,ak=c,1,i
elseif c==best and c>0 then bA=bA+1 end
end
if bA~=1 then ak=nil end
end
if(aK or 0)<2 then for k in pairs(J.voteShown)do J.voteShown[k]=nil end end
aK=aO(aK)
if T.phaseAge~=nil and aK~=nil and aK>=10000 then T.phaseAge=T.phaseAge+10000 end
C.begin(1,u)
local k=aB and 1 or C.out_cubic(C.seg(aK or 99,0,6))
if phase~="reveal"then
C.headline(string.upper(OF.lang.t("Vote!")),96*u,150*u,u,aB and 1 or C.seg(aK or 99,2,8),1.6,360)
end
if phase~="reveal"and aA.modeName~=nil and aA.modeName~=""then
J.modeHeadline=C.headline(string.upper(aA.modeName),104*u,300*u,u,
aB and 1 or C.seg(aK or 99,4,10),1.0,900)
end
if phase=="vote"and T.secs~=nil then
local pw,ph=224*u,72*u
local px,py=sw/2-pw/2,24*u
C.para(px,py,pw,ph,18*u,C.INK,0.96*k)
C.para_slice(px,py,pw,ph,18*u,ph-6*u,ph,C.ACC,k)
local b0=floor(T.secs)
C.text_ink(kept("c"..b0,bw,b0),sw/2,py+(ph-6*u)/2,0.8*u,
b0<=5 and C.HOT or C.PAPER,k)
local a2=0
for i=1,n do a2=a2+(type(ah[i].voters)=="table"and#ah[i].voters or 0)end
local line=kept("v"..a2.."/"..everybody,bz,a2,everybody)
local et=C.width(line,0.32*u)
C.text_cap(line,sw/2-et/2,py+ph+28*u,0.32*u,C.ACC,k)
end
local cC=V.gap*u
local w=min(V.w*u,(V.room*u-(n-1)*cC)/n)
local total=n*w+(n-1)*cC
local x0=sw/2-total/2
local y=V.y*u
local pk=aB and 1 or C.out_cubic(C.seg(T.phaseAge or 99,0,8))
local b1=nil
for i=1,n do
local card=ah[i]
local t=aB and 1 or C.out_cubic(C.seg(aK or 99,i*2,i*2+6))
local x=x0+(i-1)*(w+cC)
local dy=(1-t)*60*u
local cD=(phase=="vote"and T.selected==i)or(phase=="tie"and T.highlight==i)
or(phase=="reveal"and T.winner==i)
local a=t
if phase=="reveal"and T.winner~=i then a=a*(1-0.55*pk)end
if phase=="tie"and not card.tied then a=a*0.45 end
local cE=cD and J.VOTE_CURSOR.lift*u or 0
bN(i,card,x,y+dy-cE,w,u,a,cD)
if cD then b1=i end
aX(b_,ag,i,x,y-cE,w,V.h*u)
end
if b1~=nil then
local r=ag[b1]
local VC=J.VOTE_CURSOR
C.hl_frame(r.x,r.y,r.w,r.h,1,VC.thick,C.FIXED_ACC)
end
if phase=="vote"then
local c3=J.voteHints
C.keybar(c3,u,sw,dV,k)
else
local top,eu=C.keybar(nil,u,sw,dV,k)
local word=aA.under or""
if phase=="tie"then word=OF.lang.t("A tie - drawing one")end
word=string.upper(word)
local ww=C.width(word,0.40*u)
C.text_cap(word,sw/2-ww/2,eu,0.40*u,C.PAPER,k)
end
if phase=="reveal"and T.winner~=nil and ah[T.winner]~=nil then
local cc=ah[T.winner]
local dx=aB and 0 or-2300*u*(1-pk)
local b2=360*u
C.rotate(5,sw/2,b2)
C.rect(-300*u+dx,b2-115*u,sw+600*u,230*u,C.HOT,1)
C.rect(-300*u+dx,b2+115*u,sw+600*u,10*u,C.ACC,1)
C.text(string.upper(OF.lang.t("The lobby chose")),140*u+dx,b2-96*u,0.40*u,C.PAPER,1)
local name=string.upper(O(cc.name or""))
local dW=C.fit_scale(name,1.4*u,1100*u,0.7*u)
C.text(name,148*u+dx,b2-44*u+8*u,dW,C.INK,1)
C.text(name,140*u+dx,b2-44*u,dW,C.PAPER,1)
C.unrotate()
local F,I=300*u,20*u
local fx,fy=1440*u-dx*0.2,b2-F/2-30*u
C.rect(fx,fy,F,F,C.PAPER,pk)
J.picture(cc,fx+I,fy+I,F-2*I,pk)
local c4=type(cc.voters)=="table"and#cc.voters or 0
J.splat_count(c4,fx+F-10*u,fy+10*u,120*u,C.ACC,C.HOT,pk)
end
C.finish()
return ag
end
J.voteHints={{action="move",label="Choose"},{action="jump",label="Vote"}}
J.PICK={x=96,y=336,w=796,pad=0,shelfH=34,top=396,bottom=932,cellH=60,gapY=8,
gapX=12,icon=46,iconDX=20,iconDY=7,skew=14,sectionH=36,cols=2,help=962,
chipH=30,chipRow=42,star=18}
local c5={}
function J.pick_layout(eW,ev)
local C=cut()
local u=C.unit()
local bB=J.PICK
local L=c5
L.u=u
local cd=OF.pickgrid~=nil and type(OF.pickgrid.has_views)=="function"and OF.pickgrid.has_views()
local b3=cd and bB.chipRow or 0
L.views=cd==true
L.chipY=bB.y*u
L.x,L.y,L.w=bB.x*u,(bB.y+b3)*u,bB.w*u
L.pad=bB.pad*u
L.head=(bB.top-bB.y)*u
L.bodyY=(bB.top+b3)*u
L.bodyH=(bB.bottom-bB.top-b3)*u
L.h=ev-82*u-L.y
L.foot=L.h-L.head-L.bodyH
L.gap,L.gapX=bB.gapY*u,bB.gapX*u
L.cellH=bB.cellH*u
L.icon=bB.icon*u
L.iconDX,L.iconDY=bB.iconDX*u,bB.iconDY*u
L.sectionH=bB.sectionH*u
L.cols=bB.cols
L.cellW=(L.w-2*L.pad-L.gapX*(L.cols-1))/L.cols
return L
end
local a3,a7={},{}
local bO={}
local function a8(i)
local k=bO[i]
if k==nil then
k="pg"..i
bO[i]=k
end
return k
end
local ai={
{action="menuChoose",label=""},{action="Y",label="change its look"},
{action="menuTabR",label="next shelf"},
{action="C>",label="its colour",tint=true},
{action="menuView",label="next tab"},
{action="X",label="jump to a shelf"},
{key="Z+^v",label="top / bottom",ends=true},
{action="menuBack",label="back"},
}
local aw={}
local bl={mouseX=-1,mouseY=-1,clicked=false,wheel=0}
local function two(n)
n=floor(n or 0)
if n<10 then return"0"..n end
return tostring(n)
end
local function bC(a,b)return two(a).." / "..two(b)end
function J.shelf_tag_w(name,count,u)
local C=cut()
if count==nil then return C.rwidth(name,0.85*u)+32*u end
return C.rwidth(name,0.85*u)+C.rwidth(kept("n"..count,tostring,count),0.75*u)+44*u
end
function J.shelf_tag(x,dA,w,dB,name,count,on,u)
local C=cut()
C.slimtag(x,dA,w,dB,10*u,on,1)
local nw=C.rtext(name,x+16*u,dA+dB/2,0.85*u,on and C.ACC or C.PAPER,1)
if count~=nil then
C.rtext(kept("n"..count,tostring,count),x+24*u+nw,dA+dB/2,0.75*u,C.ACC,on and 1 or 0.7)
end
end
local function ce(S,i,u)
local s=S.sections[i]
local name=s.name~=""and O(s.name)or OF.lang.t("Everything")
local count=s.count~=nil and s.count or(s.last-s.first+1)
return J.shelf_tag_w(name,count,u),name,count
end
function J.shelf_row(x,c6,u,cf,tags,on,a9)
local C=cut()
local c7,aC=J.PICK.shelfH*u,32*u
local ew=C.glyph_width("menuTabL",cf,aC)
C.glyph("menuTabL",cf,x,c6+(c7-aC)/2,aC,1)
x=x+ew+16*u
for i,t in ipairs(tags)do
local w=J.shelf_tag_w(t.label,t.count,u)
J.shelf_tag(x,c6,w,c7,t.label,t.count,i==on,u)
if a9~=nil then a9(x,c6,w,c7).view=i end
x=x+w+12*u
end
C.glyph("menuTabR",cf,x+4*u,c6+(c7-aC)/2,aC,1)
return x+4*u+C.glyph_width("menuTabR",cf,aC)
end
local function bn(L,u,eX,sh,bD,aD,list)
local C=cut()
local dX=OF.edgemenu~=nil and OF.edgemenu.G or{edge=1070,edgeY=540}
local aE,bP=dX.edge*u,dX.edgeY*u
local tn=math.tan(math.rad(C.SLANT))
local ex=math.cos(math.rad(C.SLANT))
local XR=bD+4*u
local D=ex*(aE+tn*(aD-bP)-XR)
OF.pickgrid.holed_rect(0,0,XR+1,sh,list,C.INK[1],C.INK[2],C.INK[3],floor(255*C.k+0.5))
local cF=tn*(sh+200*u-aD)
C.quad("tri_l",XR+cF,aD,-cF-1,sh+200*u-aD,C.INK,1)
C.rotate(C.SLANT,aE,bP)
C.rect(aE-D-6*u,-600*u,D+6*u,2400*u,C.INK,1)
C.rect(aE,-600*u,20*u,2400*u,C.ACC,1)
C.rect(aE+20*u,-600*u,30*u,2400*u,C.HOT,1)
C.fade(aE+50*u,-600*u,420*u,2400*u,C.INK,0.6)
C.unrotate()
end
local function aG(bE,dY,u)
local C=cut()
local name=OF.lang.t(bE.name)
local w=C.rwidth(name,dY*u)+32*u
local count=nil
if bE.count~=nil then
count=kept("n"..bE.count,tostring,bE.count)
w=w+C.rwidth(count,(dY-0.1)*u)+8*u
end
return w,name,count
end
local function ba(chips,ey,u,ez)
local w=ez+16*u
for i,cG in ipairs(chips)do
if cG.tab and not(chips[i-1]~=nil and chips[i-1].tab)then w=w+16*u end
w=w+aG(cG,ey,u)+10*u
end
return w
end
function J.pick_chips(L,u,dm,chips)
local C=cut()
local eY=J.PICK
local eA=OF.pickgrid
local cn,co=L.chipY,eY.chipH*u
local bb=28*u
local zw=C.glyph_width("menuView",dm,bb)
local k1,k2=chips[1].count or 0,chips[2].count or 0
local ax=J.chipFit
local sc
if ax~=nil and ax.a==k1 and ax.b==k2 and ax.u==u and ax.w==L.w and ax.zw==zw then
sc=ax.sc
else
sc=0.75
while sc>0.5 and ba(chips,sc,u,zw)>L.w do sc=sc-0.05 end
J.chipFit={a=k1,b=k2,u=u,w=L.w,zw=zw,sc=sc}
end
local cx=L.x
C.glyph("menuView",dm,cx,cn+(co-bb)/2,bb,1)
cx=cx+zw+16*u
for i,aT in ipairs(chips)do
if aT.tab and not(chips[i-1]~=nil and chips[i-1].tab)then
C.rect(cx+2*u,cn+6*u,2*u,co-12*u,C.ACC,0.6)
cx=cx+16*u
end
local w,name,count=aG(aT,sc,u)
C.slimtag(cx,cn,w,co,10*u,aT.on,1)
local nw=C.rtext(name,cx+16*u,cn+co/2,sc*u,aT.on and C.ACC or C.PAPER,1)
if count~=nil then
C.rtext(count,cx+24*u+nw,cn+co/2,(sc-0.1)*u,C.ACC,aT.on and 1 or 0.7)
end
eA.add_rect(cx,cn,w,co).view=aT.key
cx=cx+w+10*u
end
end
function J.pick_grid(panel,S,L,ae,top,most)
local C=cut()
local pg=OF.pickgrid
local u,dZ,d_=C.unit()
local ep=J.PICK
local now=cb()
C.begin(1,u)
local lines=S.lines or{}
local lo,hi=1,#lines
local c8=L.bodyY-L.cellH-top
while lo<hi do
local cH=(lo+hi)//2
if lines[cH].top>c8 then hi=cH else lo=cH+1 end
end
local nh=0
local R=L.x+L.pad
local bQ=lo
pg.asked=0
local cI=OF.util.asks(OF.forge,"lens_paused")and OF.forge.lens_paused()
for li=lo,#lines do
local line=lines[li]
if top+line.top>=L.bodyY+L.bodyH then break end
for i=line.first,line.last do
local c=S.cells[i]
pg.asked=pg.asked+1
local c9=L.x+L.pad+c.cx*(L.cellW+L.gapX)
local da=top+c.top
c.sx,c.sy=c9,da
if c.model~=nil and not cI and da+L.cellH>L.bodyY and da<L.bodyY+L.bodyH then
local eB,d0=c9+L.iconDX,da+L.iconDY
local y0=al(d0,L.bodyY)
local y1=min(d0+L.icon,L.bodyY+L.bodyH)
if y1>y0 then
nh=nh+1
local h=a7[nh]
if h==nil then
h={}
a7[nh]=h
end
h.x,h.y,h.w,h.h=eB,y0,L.icon,y1-y0
a3[nh]=h
end
end
if c9+L.cellW>R then R=c9+L.cellW end
end
end
for k=nh+1,#a3 do a3[k]=nil end
R=al(R,L.x+L.w)+2*C.HL.a*u
bn(L,u,dZ,d_,R,L.bodyY-L.cellH,a3)
local models=0
local bd=ep.skew*u
local b4,bF=nil,nil
for eC=bQ,#lines do
local line=lines[eC]
if top+line.top>=L.bodyY+L.bodyH then break end
for i=line.first,line.last do
local c=S.cells[i]
local bR,cy=c.sx,c.sy
if cy+L.cellH>L.bodyY and cy<L.bodyY+L.bodyH then
local ay=i==S.sel
local a=c.locked and 0.5 or 1
local hx,hy=bR+L.iconDX,cy+L.iconDY
local cJ=ay and C.LIT or C.CELL
if c.model~=nil then
C.para_window(bR,cy,L.cellW,L.cellH,bd,hx,hy,L.icon,cJ,1)
else
C.para(bR,cy,L.cellW,L.cellH,bd,cJ,1)
end
if ay then b4,bF=bR,cy end
local ab=bR+L.iconDX
if c.model~=nil then
local b5=false
local whole=hy>=L.bodyY-2 and hy+L.icon<=L.bodyY+L.bodyH+2
local id="pg:"..tostring(i)
local F=OF.forge
local live=whole and models<pg.MODELS_MAX and OF.util.asks(F,"draw_slot")
local cg=live and F.preview_ready(id)
if not cg then C.rect(hx,hy,L.icon,L.icon,C.INK,1)end
if OF.util.asks(F,"draw_slot")then
local ok,d1=pcall(F.draw_slot,c.model,hx,hy,L.icon,c.locked and 120 or 255,id,
true,pg.icon_at,i,not live,not whole)
b5=ok and d1==true
if b5 and live then
models=models+1
F.preview_mark(id,ay)
end
end
if not b5 and not cg then
C.text_ink("?",hx+L.icon/2,hy+L.icon/2,0.5*u,C.MUTE,1)
end
local rim,ra=C.CHIP,1
if c.here then rim=C.ACC end
local t=2*u
C.rect(hx-t,hy-t,L.icon+2*t,t,rim,ra)
C.rect(hx-t,hy+L.icon,L.icon+2*t,t,rim,ra)
C.rect(hx-t,hy,t,L.icon,rim,ra)
C.rect(hx+L.icon,hy,t,L.icon,rim,ra)
if c.locked then C.quad("lock",hx+L.icon-22*u,hy+4*u,18*u,18*u,C.PAPER,1)end
local dn=OF.forgetint
if not c.locked and dn~=nil and pg.can_tint(i)then
local bS=dn.colour_of(c.model)
local cs=16*u
local cK,cL=hx+L.icon-cs-3*u,hy+L.icon-cs-3*u
if bS~=nil or ay then
C.rect(cK-2*u,cL-2*u,cs+4*u,cs+4*u,C.INK,0.9)
if bS~=nil then
C.rect(cK,cL,cs,cs,{(bS>>16)&0xFF,(bS>>8)&0xFF,bS&0xFF},1)
else
C.rect(cK,cL,cs,cs,C.PAPER,0.25)
C.rect(cK+cs*0.3,cL+cs*0.3,cs*0.4,cs*0.4,C.PAPER,0.8)
end
end
if cy>=L.bodyY-2 and cy+L.cellH<=L.bodyY+L.bodyH+2 then
pg.add_rect(cK-4*u,cL-4*u,cs+8*u,cs+8*u).tint=i
end
end
ab=hx+L.icon+16*u
end
local room=bR+L.cellW-bd-16*u-ab
if c.fav~=nil and L.views then
local st=ep.star*u
local d2,d3=bR+L.cellW-bd-st-6*u,cy+5*u
room=room-st-8*u
local H=OF.hud
if H~=nil and type(H.art)=="function"and H.STAR_ART~=nil
and(c.fav or ay)then
local dC=H.art(c.fav and H.STAR_ART.full[1]or H.STAR_ART.hollow[1])
C.art(dC,d2,d3,st,st,c.fav and C.ACC or C.PAPER,c.fav and 1 or 0.55)
end
if cy>=L.bodyY-2 and cy+L.cellH<=L.bodyY+L.bodyH+2 then
pg.add_rect(d2-4*u,d3-4*u,st+8*u,st+8*u).fav=i
end
end
local ch=ay and C.ACC or(c.here and C.ACC or C.PAPER)
if c.locked then ch=C.MUTE end
local aa=nil
if c.use~=nil and c.use.said~=nil then
aa=c.use.said
elseif c.look~=nil and OF.util.asks(OF.spawner,"variant_name")then
aa=OF.spawner.variant_name(c.look)
end
local aL=cy+L.cellH/2
local full=O(c.name or"")
local dD=0.85*u
local d4,d5=aL-14*u,aL+14*u
if aa~=nil then d4,d5=aL-22*u,aL+25*u end
if d4<L.bodyY or d5>L.bodyY+L.bodyH then
elseif aa~=nil and c.use~=nil then
C.rtext(full,ab,aL-10*u,dD,ch,1,room,a8(i))
local d6=aL+13*u
local word=C.fit(OF.lang.t(aa),0.7*u,room-8*u,FONT_ALIASED)
local eD=C.rtext(word,ab,d6,0.7*u,C.PAPER,0.9*a)
local d7=pg.add_rect(ab-4*u,d6-12*u,eD+8*u,24*u)
d7.look,d7.step=i,1
elseif aa~=nil then
C.rtext(full,ab,aL-10*u,dD,ch,1,room,a8(i))
local ly=aL+13*u
local aH=12*u
local word=C.fit(OF.lang.t(aa),0.7*u,room-2*aH-24*u,FONT_ALIASED)
C.quad("chev_l",ab,ly-aH/2,aH,aH,C.ACC,a)
local eE=C.rtext(word,ab+aH+4*u,ly,0.7*u,ay and C.PAPER or C.ACC,0.9*a)
local rx=ab+aH+4*u+eE+4*u
C.quad("chev",rx,ly-aH/2,aH,aH,C.ACC,a)
local lr=pg.add_rect(ab-4*u,ly-aH,aH+8*u,2*aH)
lr.look,lr.step=i,-1
lr=pg.add_rect(rx-4*u,ly-aH,aH+8*u,2*aH)
lr.look,lr.step=i,1
else
C.rtext(full,ab,aL,dD,ch,1,room,a8(i))
end
if cy>=L.bodyY-2 and cy+L.cellH<=L.bodyY+L.bodyH+2 then
pg.add_rect(bR,cy,L.cellW,L.cellH).cell=i
end
end
end
end
if b4~=nil and bF+L.cellH>L.bodyY and bF<L.bodyY+L.bodyH then
C.hl_A_ring(b4,bF,L.cellW,L.cellH,bd,1)
end
for _,s in ipairs(S.sections)do
local cM=top+s.top
if s.name~=""and cM+L.sectionH>L.bodyY and cM<L.bodyY+L.bodyH then
local name=string.upper(O(s.name))
local nw=C.text_cap(name,L.x+L.pad,cM+L.sectionH/2-4*u,0.36*u,C.ACC,1)
local count=s.count~=nil and s.count or(s.last-s.first+1)
local eF=C.text_cap(kept("n"..count,tostring,count),L.x+L.pad+nw+12*u,
cM+L.sectionH/2-4*u,0.30*u,C.MUTE,1)
local d8=L.x+L.pad+nw+eF+28*u
C.rect(d8,cM+L.sectionH/2-5*u,al(0,L.x+L.w-L.pad-d8),2*u,C.ACC,0.25)
end
end
local ci=R+6*u
C.rect(0,L.bodyY-L.cellH-L.gap-8*u,ci,L.cellH+L.gap+8*u,C.INK,1)
C.rect(0,L.bodyY+L.bodyH,ci,L.cellH+L.gap,C.INK,1)
if most>0 then
local dE=L.x+L.w+4*u
C.rect(dE,L.bodyY,3*u,L.bodyH,C.PAPER,0.12)
local bG=al(24*u,L.bodyH*L.bodyH/(S.height+8))
local cj=L.bodyY+(L.bodyH-bG)*(S.shown/most)
C.para(dE-2*u,cj,7*u,bG,2*u,C.ACC,1)
pg.add_rect(dE-8*u,L.bodyY,19*u,L.bodyH).track=cj+bG/2
end
local aM=(ae~=nil and S.sections[ae.section]~=nil)and ae.section or 1
local bT=OF.hud~=nil and type(OF.hud.glyph_set)=="function"and OF.hud.glyph_set(now)or"pad"
local aF=32*u
local ty,th=L.y,ep.shelfH*u
local x=L.x
local lw=C.glyph_width("menuTabL",bT,aF)
local rw=C.glyph_width("menuTabR",bT,aF)
C.glyph("menuTabL",bT,x,ty+(th-aF)/2,aF,1)
pg.add_rect(x-4*u,ty,lw+8*u,th).tab=-1
x=x+lw+16*u
local a4=L.x+L.w-rw-16*u
local n=#S.sections
local ck=28*u
if n>1 then
x=x+ck
a4=a4-ck
end
local b6=x
local from=S.shelfFrom or 1
if aM<from then from=aM end
for _=1,n+1 do
local used,cN=0,from-1
for i=from,n do
local w=ce(S,i,u)
if x+used+w>a4 then break end
used=used+w+12*u
cN=i
end
if aM<=cN or from>=aM then break end
from=from+1
end
S.shelfFrom=from
local az=from-1
for i=from,n do
local w,name,count=ce(S,i,u)
if x+w>a4 then break end
az=i
local on=i==aM
J.shelf_tag(x,ty,w,th,name,count,on,u)
if n>1 then pg.add_rect(x,ty,w,th).jump=true end
x=x+w+12*u
end
S.shelfLast=az
if n>1 then
local cO,d=ty+th/2-3*u,6*u
if from>1 then
for k=0,2 do C.rect(b6-ck+k*9*u,cO,d,d,C.ACC,0.8)end
end
if az<n then
for k=0,2 do C.rect(x+k*9*u,cO,d,d,C.ACC,0.8)end
end
x=x+ck
end
C.glyph("menuTabR",bT,x+4*u,ty+(th-aF)/2,aF,1)
pg.add_rect(x,ty,rw+8*u,th).tab=1
if L.views then
local _,chips=pg.views(panel)
if chips~=nil then
J.pick_chips(L,u,bT,chips)
end
end
if ae~=nil and ae.help~=nil and ae.help~=""then
local dF=O(ae.name or"").." - "..O(ae.help)
C.rtext(dF,L.x,ep.help*u,0.75*u,ae.locked and C.MUTE or C.PAPER,0.6,L.w,"pghelp")
end
C.finish()
if OF.edgemenu~=nil and type(OF.edgemenu.layout)=="function"then
local d9=OF.edgemenu.layout()
pcall(OF.edgemenu.chrome,d9,bl)
end
C.begin(1,u)
local blocks=OF.forge~=nil and OF.forge.pick_blocks==true
ai[1].label=blocks and"build with it"or"into the slot"
if OF.panel~=nil and OF.panel.page=="forgelook"then ai[1].label="wear this look"end
for _,h in ipairs(ai)do
if h.action=="menuBack"then h.label=S.fromGame and"close"or"back"end
end
local k=0
for i=1,#ai do
local h=ai[i]
local keep=true
if h.action=="Y"then
local looks=ae~=nil and(ae.look~=nil or ae.use~=nil)
local star=L.views and ae~=nil and ae.fav~=nil
keep=looks or star
h.label=(ae~=nil and ae.use~=nil and ae.use.word)or"change its look"
if star then h.label=looks and"look, hold: favourite"or"hold: favourite"end
end
if h.action=="X"then keep=n>1 end
if h.tint then keep=ae~=nil and pg.can_tint(S.sel)end
if h.action=="menuView"then keep=L.views end
if h.ends then
keep=most>0
if keep and OF.util.asks(OF.panel,"ends_key")then h.key=OF.panel.ends_key()end
end
if keep then
k=k+1
aw[k]=h
end
end
for i=k+1,#aw do aw[i]=nil end
local place=S.sel or 0
C.keybar(aw,u,dZ,d_,1,kept("c"..place.."/"..#S.cells,bC,place,#S.cells))
C.finish()
end
J.QUICK={cx=190,cy=800,tile=84,gap=8,disc=40,card=350,name=0.72,pip=12,dir=22}
local dG={up="^",down="v",left="<",right=">"}
local aU={up={0,-1},right={1,0},down={0,1},left={-1,0}}
local aN={}
local bf={0,0,0}
function J.quick_slots(qs,A,now,bU,U)
local C=cut()
local u,eZ,eG=C.unit()
local Q=J.QUICK
local bj,cl=Q.tile*u,Q.gap*u
local cP,b7=Q.cx*u-(1-bU)*24*u,eG-(1080-Q.cy)*u
local k=bU
C.begin(k,u)
local aV=bj*(0.62+0.38*U)
C.rect(cP-aV/2,b7-aV/2,aV,aV,C.INK,0.6)
local gh=32*u
local gw=C.glyph_width("L",nil,gh)
C.glyph("L",nil,cP-gw/2,b7-gh/2,gh,1)
J.quickDrawn=J.quickDrawn or{}
J.quickDrawn.cells,J.quickDrawn.hub,J.quickDrawn.pips,J.quickDrawn.names=0,true,0,0
if U<0.98 then
local pip=Q.pip*u
for _,dir in ipairs(qs.DIRS)do
local key=qs.slots[dir]
if key~=nil then
local ox,oy=aU[dir][1],aU[dir][2]
local eH,py=cP+ox*(aV/2+pip*0.9),b7+oy*(aV/2+pip*0.9)
C.para(eH-pip/2,py-pip/2,pip,pip,3*u,qs.equipped(key)and C.ACC or C.PAPER,(1-U)*0.9)
J.quickDrawn.pips=J.quickDrawn.pips+1
end
end
end
for _,dir in ipairs(qs.DIRS)do
local key=qs.slots[dir]
local eI,eJ=aU[dir][1],aU[dir][2]
local mx,dH=cP+eI*(bj+cl),b7+eJ*(bj+cl)
local x,y=mx-bj/2,dH-bj/2
if U<=0.02 then
elseif key==nil then
C.rect(x,y,bj,bj,C.INK,0.6*U)
C.rtext_mid(OF.lang.t("empty"),mx,dH,Q.name*u,C.MUTE,0.9*U)
J.quickDrawn.cells=J.quickDrawn.cells+1
else
J.quickDrawn.cells=J.quickDrawn.cells+1
local on=qs.equipped(key)
local b8=qs.tone_of(key)
if on then C.litframe(x,y,bj,bj,0,U)else C.rect(x,y,bj,bj,C.INK,0.9*U)end
local aI=A.pressAt[dir]~=nil and now-A.pressAt[dir]or 1000
if aI>=0 and aI<14 and not on then
local f=1-aI/14
C.para_frame(x,y,bj,bj,0,4*u,C.ACC,f*U)
C.rect(x,y,bj,bj,C.INK,U)
end
local dy=dH-10*u
if qs.has_icon(key)then
local is=40*u
qs.art(key,mx-is/2,dy-is/2,is,is,255,255,255,(on and 255 or 205)*k*U)
else
local b9=on and 1 or 0.85
bf[1],bf[2],bf[3]=b8[1]*b9,b8[2]*b9,b8[3]*b9
C.rtext_ink(qs.short_of(key),mx,dy,1.1*u,C.ACC,U,true)
end
local name=aN[key]
if name==nil then
name=O(qs.name_of(key))
aN[key]=name
end
local eK=min(Q.name*u,(bj-8*u)/al(1,C.rwidth(name,1)))
C.rtext_mid(name,mx,y+bj-13*u,eK,on and C.ACC or C.PAPER,U)
J.quickDrawn.names=J.quickDrawn.names+1
if not on and qs.locked(key)~=nil then
C.quad("lock",x+bj-18*u,y+4*u,15*u,15*u,C.PAPER,U)
end
end
end
local cQ=now-(qs.changedAt or-1000)
local key=qs.changedDir~=nil and qs.slots[qs.changedDir]or nil
local dI=OF.hud~=nil and OF.hud.MOTION~=nil and OF.hud.MOTION.fast or 6
local base=OF.hud~=nil and OF.hud.MOTION~=nil and OF.hud.MOTION.base or 9
local lx=Q.card*u
if key~=nil and cQ>=0 and cQ<qs.NAME_FRAMES+base then
local a=OF.hud.envelope(cQ,dI,qs.NAME_FRAMES-12,base)
local on=qs.equipped(key)
local cR=OF.lang.t(on and"On your hand"or"Put away")
C.rtext(cR,lx+(1-a)*12*u,b7-14*u,0.75*u,C.ACC,a)
local word=O(qs.name_of(key))
if qs.putAway~=nil and on then word=OF.lang.fill("@ (@ put away)",word,qs.putAway)end
C.rtext(word,lx+(1-a)*12*u,b7+14*u,1.05*u,C.PAPER,a)
end
if U>0.05 then
local eM=Q.dir*u
for _,dir in ipairs(qs.DIRS)do
local eN,eO=aU[dir][1],aU[dir][2]
local eP,eQ=cP+eN*(bj+cl),b7+eO*(bj+cl)
C.keys(dG[dir],eP-bj/2+3*u,eQ-bj/2+3*u,eM,U,true)
end
end
C.finish()
end
local function bH(name)return OF.lang.fill("let go: open @'s page",name)end
function J.point_pick(pp,project)
local C=cut()
local u=C.unit()
C.begin(1,u)
local W,H,l,t=92*u,150*u,28*u,5*u
for _,e in ipairs(pp.list)do
local x,y=project(e)
if x~=nil then
if e.gi==pp.target then
C.rect(x-W,y-H,l,t,C.ACC,1)
C.rect(x-W,y-H,t,l,C.ACC,1)
C.rect(x+W-l,y-H,l,t,C.ACC,1)
C.rect(x+W-t,y-H,t,l,C.ACC,1)
C.rect(x-W,y+H-t,l,t,C.ACC,1)
C.rect(x-W,y+H-l,t,l,C.ACC,1)
C.rect(x+W-l,y+H-t,l,t,C.ACC,1)
C.rect(x+W-t,y+H-l,t,l,C.ACC,1)
local np=gNetworkPlayers~=nil and gNetworkPlayers[e.li]or nil
local name=np~=nil and string.upper(O(np.name))or"?"
local nw=C.width(name,0.40*u)
local ea,dJ=al(2*W,nw+64*u),40*u
C.para(x-ea/2,y-H-24*u-dJ,ea,dJ,12*u,C.ACC,1)
C.text_ink(name,x+0,y-H-24*u-dJ/2,0.40*u,C.HOT,1)
if#pp.list>1 then
C.quad("chev_l",x-W-64*u,y-18*u,36*u,36*u,C.ACC,0.9)
C.quad("chev",x+W+28*u,y-18*u,36*u,36*u,C.ACC,0.9)
end
if np~=nil then
local cS=kept("lg"..np.name,bH,O(np.name))
local eb=C.width(cS,0.30*u)
C.text_cap(cS,x-eb/2,y+H+24*u,0.30*u,C.PAPER,1)
end
else
C.para(x-8*u,y-48*u,16*u,10*u,3*u,C.ACC,0.7)
end
end
end
C.finish()
end
J.PAINT={gx=96,gy=332,cell=30,px=1218,pw=606,colY=176,sw=56,gap=10,cols=5,
frame=6,trayGap=22,line=64,chipW=132,chipH=48,sq=56}
J.PAINT_TRAY={}
do
local Q=J.PAINT
local list=J.PAINT_TRAY
local cT=Q.gy+16*Q.cell+Q.trayGap
list[#list+1]={id="swap",x=Q.gx+56,y=cT+20,w=16,h=44}
list[#list+1]={id="swap",x=Q.gx+28,y=cT+56,w=44,h=8}
list[#list+1]={id="swap",x=Q.gx+56,y=cT-1,w=22,h=20}
for k=1,4 do
list[#list+1]={id="size"..k,x=Q.gx+138+(k-1)*Q.line,y=cT,w=Q.sq,h=Q.sq}
end
local db={{"brush","Brush"},{"rubber","Rubber"},{"fill","Fill"},{"mirror","Mirror"},
{"undo","Undo"},{"redo","Redo"},{"done","Done"}}
for i,w in ipairs(db)do
list[#list+1]={id=w[1],x=Q.gx+(i-1)*(Q.chipW+12),y=cT+Q.line,w=Q.chipW,h=Q.chipH,
word=w[2]}
end
end
function J.painter_tray_at(ec,ed,e_,e0)
local u=cut().unit()
for _,t in ipairs(J.PAINT_TRAY)do
local x,y=t.x*u,t.y*u
if ec>=x and ec<x+t.w*u and ed>=y and ed<y+t.h*u then return t.id end
end
return nil
end
function J.painter_box(e1,e2)
local u=cut().unit()
local eR=J.PAINT
return floor(eR.gx*u),floor(eR.gy*u),al(4,floor(eR.cell*u))
end
function J.painter_swatch_at(ee,ef,e3,e4,count)
local u=cut().unit()
local Q=J.PAINT
local S,dp=Q.sw*u,Q.gap*u
for i=1,count or 0 do
local col=(i-1)%Q.cols
local row=floor((i-1)/Q.cols)
local eg,eh=Q.px*u+col*(S+dp),Q.colY*u+row*(S+dp)
if ee>=eg and ee<eg+S and ef>=eh and ef<eh+S then return i end
end
return nil
end
local P={0,0,0}
local bV={
{action="jump",mouse="Click",label="use the tool"},
{key="<>",mouse="Wheel",label="colour"},
{action="Y",label="keep"},
{action="X",mouse="Right-click",label="take colour"},
{key="R",mouse="Click a tool",label="tool"},
{key="C^v",mouse="Click a size",label="size"},
{key="C<",mouse="Click the arrows",label="swap colours"},
{action="crouch",label="undo"},
{key="L",mouse="Click Redo",label="redo"},
{key="C>",mouse="Click Mirror",label="mirror"},
}
local ad={pad={},mouse={}}
for i,k in ipairs(bV)do
ad.pad[i]={action=k.action,key=k.key,label=k.label}
if k.mouse~=nil then ad.mouse[i]={key=k.mouse,label=k.label}
else ad.mouse[i]={action=k.action,key=k.key,label=k.label}end
end
local bg,bh={},nil
local function face(kind)
local eS=OF.texeditui
if eS~=nil and type(eS.size)=="function"then return eS.size(kind)end
return kind=="help"and 0.75 or(kind=="chip"and 0.75 or 0.85)
end
function J.paint_board(G,aY,cp)
local C=cut()
local u,cU,dK=C.unit()
local Q=J.PAINT
C.begin(1,u)
local function bo(x,y,w,h,c,a)C.rect(x*u,y*u,w*u,h*u,c,a)end
C.rect(0,0,cU,dK,C.INK,0.95)
C.rect(0,0,cU,6*u,C.ACC,1)
local MG=OF.edgemenu~=nil and OF.edgemenu.G or{idx=96,brandY=26,headY=96}
local HW=OF.edgemenu~=nil and OF.edgemenu.HEAD_W or 520
local cV=(OF.lang~=nil and type(OF.lang.current)=="function")and OF.lang.current()or nil
if cV~=bh then bg,bh={},cV end
local title=bg[aY.slot]
if title==nil then
title=string.upper(OF.lang.fill("Draw @",OF.lang.t(G.PATTERNS[aY.slot].name)))
bg[aY.slot]=title
end
C.brand(MG.idx*u,MG.brandY*u,u,nil,1)
local eT=OF.util.asks(OF.edgemenu,"head_y")and OF.edgemenu.head_y(title,u,HW)or MG.headY*u
C.headline(title,MG.idx*u,eT,u,1,2.8,HW)
C.rtext(OF.lang.t(G.BOARD_KICKER or"Your mark"),Q.px*u,86*u,face("help")*u,C.PAPER,0.8)
local bW,by,N=J.painter_box(cU,dK)
local Gn=G.GRID
local size=N*Gn
local r,g,b=G.my_colour()
local fr=Q.frame*u
C.rect(bW-fr,by-fr,size+2*fr,size+2*fr,C.CHIP,1)
C.rect(bW,by,size,size,C.CELL,1)
for y=0,Gn-1 do
for x=0,Gn-1 do
local v=aY.px[cp(x,y)]or 0
if v~=0 then
local dq=G.PALETTE[v]
local c=dq
if dq=="own"then
P[1],P[2],P[3]=r,g,b
c=P
end
C.rect(bW+x*N,by+y*N,N,N,c,1)
end
end
end
for i=1,Gn-1 do
C.rect(bW+i*N,by,1,size,C.CHIP,0.8)
C.rect(bW,by+i*N,size,1,C.CHIP,0.8)
end
local eU=aY.tool=="rubber"and C.PAPER or C.ACC
local eV=aY.tool=="fill"and 0.25 or 0.45
local function cW(x,y)C.rect(bW+x*N,by+y*N,N,N,eU,eV)end
if aY.tool=="fill"or G.footprint==nil then cW(aY.x,aY.y)else G.footprint(aY.x,aY.y,cW)end
if aY.mirror and G.mirror_x~=nil then
C.rect(bW+size/2-u,by,2*u,size,C.ACC,0.7)
local function cX(x,y)cW(G.mirror_x(x),y)end
if aY.tool=="fill"or G.footprint==nil then cX(aY.x,aY.y)else G.footprint(aY.x,aY.y,cX)end
end
local dc,dd=bW+aY.x*N,by+aY.y*N
local t=3*u
C.rect(dc-t,dd-t,N+2*t,t,C.ACC,1)
C.rect(dc-t,dd+N,N+2*t,t,C.ACC,1)
C.rect(dc-t,dd,t,N,C.ACC,1)
C.rect(dc+N,dd,t,N,C.ACC,1)
local function aW(k)
local pc=G.PALETTE[k]
if pc=="own"then
P[1],P[2],P[3]=r,g,b
return P
end
return pc or C.CHIP
end
local de=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))or-1
local my=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))or-1
local e5=J.PAINT_TRAY
local ca=Q.gy+Gn*Q.cell+Q.trayGap
local tx=Q.gx
local sq=Q.sq
bo(tx+28,ca+20,44,44,C.CHIP,1)
bo(tx+32,ca+24,36,36,aW(aY.colour2 or 3),1)
bo(tx,ca,sq,sq,C.CHIP,1)
bo(tx+6,ca+6,sq-12,sq-12,aW(aY.colour),1)
local sx,sy=tx+58,ca+1
local hot=de>=(sx-2)*u and de<(sx+20)*u and my>=(sy-2)*u and my<(sy+18)*u
local br=hot and C.ACC or C.PAPER
bo(sx+1,sy+4,14,2,br,1)
bo(sx+12,sy+1,2,8,br,1)
bo(sx+14,sy+3,2,4,br,1)
bo(sx+3,sy+12,14,2,br,1)
bo(sx+4,sy+9,2,8,br,1)
bo(sx+2,sy+11,2,4,br,1)
tx=tx+138
local bs=G.BRUSHES or{}
for k=1,#bs do
local ei=bs[k]
local dr=k==aY.size
bo(tx,ca,sq,sq,dr and C.LIT or C.CELL,1)
local d=ei.d
local dpx=8
local ej,ek=tx+(sq-d*dpx)/2,ca+(sq-d*dpx)/2
local dt,el=d/2,0.8*(d/2)^2
for yy=0,d-1 do
for xx=0,d-1 do
if not ei.round or d<=2 or((xx+0.5-dt)^2+(yy+0.5-dt)^2<=el)then
bo(ej+xx*dpx,ek+yy*dpx,dpx,dpx,dr and C.ACC or C.PAPER,1)
end
end
end
tx=tx+Q.line
end
for _,tp in ipairs(e5)do
if tp.word~=nil then
local word=OF.lang.t(tp.word)
local bi=aY.tool==tp.id or(tp.id=="mirror"and aY.mirror==true)
local done=tp.id=="done"
local df=done and C.ACC or(bi and C.LIT or C.CHIP)
bo(tp.x,tp.y,tp.w,tp.h,df,1)
if bi then bo(tp.x,tp.y+tp.h-4,tp.w,4,C.ACC,1)end
local over=de>=tp.x*u and de<(tp.x+tp.w)*u and my>=tp.y*u and my<(tp.y+tp.h)*u
local dL=done and C.INK or((bi or over)and C.ACC or C.PAPER)
C.rtext(word,(tp.x+18)*u,(tp.y+tp.h/2)*u,face("chip")*u,dL,1,(tp.w-30)*u)
end
end
bo(Q.px-24,100,Q.pw+24,860,C.CELL,0.6)
C.rtext(OF.lang.t("Colour"),Q.px*u,(Q.colY-30)*u,face("help")*u,C.ACC,1)
local S,cY=Q.sw,Q.gap
for i=1,#G.PALETTE do
local col=(i-1)%Q.cols
local row=floor((i-1)/Q.cols)
local qx,qy=Q.px+col*(S+cY),Q.colY+row*(S+cY)
local on=i==aY.colour
bo(qx,qy,S,S,on and C.LIT or C.CHIP,1)
bo(qx+6,qy+6,S-12,S-12,aW(i),1)
if on then
bo(qx,qy+S-4,S,4,C.ACC,1)
local t2=3
bo(qx-t2,qy-t2,S+2*t2,t2,C.ACC,1)
bo(qx-t2,qy,t2,S,C.ACC,1)
bo(qx+S,qy,t2,S,C.ACC,1)
end
end
local rows=floor((#G.PALETTE-1)/Q.cols)+1
local eo=Q.colY+rows*(S+cY)+30
local tool=(G.TOOL_WORDS~=nil and G.TOOL_WORDS[aY.tool])or"Brush"
C.rtext(OF.lang.t("Tool"),Q.px*u,eo*u,face("help")*u,C.ACC,1)
C.rtext(OF.lang.t(tool),Q.px*u,(eo+34)*u,face("row")*u,C.PAPER,1)
local cq=OF.input~=nil and type(OF.input.device)=="function"and OF.input.device()=="mouse"
local dg=G.BOARD_KEYS or(cq and ad.mouse or ad.pad)
C.keybar(dg,u,cU,dK,1,"",nil,cU-160*u)
C.finish()
return true
end
