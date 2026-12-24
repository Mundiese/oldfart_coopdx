OF=OF or{}
OF.cabgleam=OF.cabgleam or{}
local G=OF.cabgleam
local K=OF.cabinet
local floor,min,ay,aH=math.floor,math.min,math.max,math.abs
G.W,G.H=400,300
G.N=8
G.KINDS=6
G.CELL=32
G.BX,G.BY=18,22
G.MODES={"Classic","Endless","Moves","Blitz"}G.MOVES=30
G.BLITZ_SECS=60
G.HINT_AFTER=5*30
G.FALL_V=4.5
G.CLEAR_FRAMES=9
G.SWAP_FRAMES=6
G.LEVEL_PTS=1500
local T={F=150,S=300,P=500}
local function N(bG,c,r)return bG.b[(r-1)*G.N+c]end
local function az(bH,c,r,v)bH.b[(r-1)*G.N+c]=v end
local function aa(bI)return floor(K.rand(bI)*G.KINDS)+1 end
local function ap(br,c,r,k)
local a,b=c>2 and N(br,c-1,r),c>2 and N(br,c-2,r)if a and b and a.k==k and b.k==k then return true end
a,b=r>2 and N(br,c,r-1),r>2 and N(br,c,r-2)if a and b and a.k==k and b.k==k then return true end
return false
end
local function P(a7)
local out={}
local a8=G.N
for r=1,a8 do
local c=1
while c<=a8 do
local g=N(a7,c,r)
local e=c
while e+1<=a8 and g~=nil and g.k>0 and N(a7,e+1,r)~=nil and N(a7,e+1,r).k==g.k do e=e+1 end
if g~=nil and g.k>0 and e-c+1>=3 then
local L={dir="h",cells={}}for x=c,e do L.cells[#L.cells+1]={x,r}end
out[#out+1]=L
end
c=e+1
end
end
for c=1,a8 do
local r=1
while r<=a8 do
local g=N(a7,c,r)
local e=r
while e+1<=a8 and g~=nil and g.k>0 and N(a7,c,e+1)~=nil and N(a7,c,e+1).k==g.k do e=e+1 end
if g~=nil and g.k>0 and e-r+1>=3 then
local L={dir="v",cells={}}for y=r,e do L.cells[#L.cells+1]={c,y}end
out[#out+1]=L
end
r=e+1
end
end
return out
end
G.find_lines=P
local function aq(bs,a9,ba,bb,bd)
local a,b=N(bs,a9,ba),N(bs,bb,bd)az(bs,a9,ba,b)az(bs,bb,bd,a)end
function G.find_move(bf)
local bt=G.N
for r=1,bt do
for c=1,bt do
for _,d in ipairs({{1,0},{0,1}})do
local c2,r2=c+d[1],r+d[2]if c2<=bt and r2<=bt then
local a,b=N(bf,c,r),N(bf,c2,r2)if a.sp=="P"or b.sp=="P"then return{c,r,c2,r2}end
aq(bf,c,r,c2,r2)
local ok=#P(bf)>0
aq(bf,c,r,c2,r2)if ok then return{c,r,c2,r2}end
end
end
end
end
return nil
end
local function aE(a3)for _=1,50 do
a3.b={}for r=1,G.N do
for c=1,G.N do
local k=aa(a3)
local tries=0
while ap(a3,c,r,k)and tries<12 do k=aa(a3)tries=tries+1 end
az(a3,c,r,{k=k,sp=nil,dy=-(G.N-r+2)*G.CELL,flash=0})end
end
if#P(a3)==0 and G.find_move(a3)~=nil then return end
end
end
function G.new(seed)
local bE={r=seed or 1,frames=0,score=0,over=false,phase="menu",mode=1,cur={4,4},held=nil,chain=0,level=1,levelPts=0,moves=G.MOVES,clock=G.BLITZ_SECS*30,idle=0,hint=nil,heard={},flash=0,said=nil,saidAt=0}aE(bE)return bE
end
local function U(bJ)return G.LEVEL_PTS+(bJ.level-1)*500 end
local function start(aW,mode)aW.mode,aW.phase=mode,"fall"aW.score,aW.level,aW.levelPts,aW.moves,aW.clock,aW.chain=0,1,0,G.MOVES,G.BLITZ_SECS*30,0
aE(aW)aW.heard.start=true
end
local function say(bw,text)bw.said,bw.saidAt=text,bw.frames end
local function aI(ae,lines,aA)
local ai={}
local function mark(c,r)if c<1 or c>G.N or r<1 or r>G.N then return end
ai[(r-1)*G.N+c]=true
end
local made={}
local used={}for i,A in ipairs(lines)do
for j=i+1,#lines do
local B=lines[j]if A.dir~=B.dir then
for _,p in ipairs(A.cells)do
for _,q in ipairs(B.cells)do
if p[1]==q[1]and p[2]==q[2]and not used[i]and not used[j]then
used[i],used[j]=true,true
made[#made+1]={c=p[1],r=p[2],sp="S",k=N(ae,p[1],p[2]).k}end
end
end
end
end
end
local aB=0
for i,L in ipairs(lines)do
local n=#L.cells
aB=aB+(n==3 and 50 or n==4 and 120 or 250)if not used[i]and n>=4 then
local at=L.cells[floor((n+1)/2)]if aA~=nil then
for _,p in ipairs(L.cells)do
for _,s in ipairs(aA)do if p[1]==s[1]and p[2]==s[2]then at=p end end
end
end
made[#made+1]={c=at[1],r=at[2],sp=n>=5 and"P"or"F",k=N(ae,at[1],at[2]).k}end
for _,p in ipairs(L.cells)do mark(p[1],p[2])end
end
local again=true
local aR={}while again do
again=false
for aC in pairs(ai)do
local g=ae.b[aC]if g~=nil and g.sp~=nil and not aR[aC]then
aR[aC]=true
again=true
local c,r=(aC-1)%G.N+1,floor((aC-1)/G.N)+1
aB=aB+T[g.sp]ae.heard.boom=true
if g.sp=="F"then
for dy=-1,1 do for dx=-1,1 do mark(c+dx,r+dy)end end
elseif g.sp=="S"then
for x=1,G.N do mark(x,r)end
for y=1,G.N do mark(c,y)end
elseif g.sp=="P"then
for j,h in ipairs(ae.b)do if h.k==g.k then ai[j]=true end end
end
end
end
end
for _,s in ipairs(made)do ai[(s.r-1)*G.N+s.c]=nil end
local count=0
for a1 in pairs(ai)do
ae.b[a1].flash=G.CLEAR_FRAMES
ae.b[a1].dead=true
count=count+1
end
for _,s in ipairs(made)do
local g=N(ae,s.c,s.r)g.sp,g.k,g.dead,g.flash=s.sp,s.sp=="P"and 0 or s.k,nil,6
if ae.mode==4 then ae.clock=ae.clock+3*30 end
ae.heard.special=true
end
ae.chain=ae.chain+1
local base=(aB+count*10)*ae.chain
ae.score=ae.score+base*(ae.mode==1 and ae.level or 1)ae.levelPts=ae.levelPts+base
ae.heard.pop=true
if ae.chain>=3 then say(ae,ae.chain>=5 and"INCREDIBLE!"or ae.chain>=4 and"SUPERB!"or"GREAT!")end
end
local function av(aL,bg,bh,bi,bj)
local a,b=N(aL,bg,bh),N(aL,bi,bj)
local aw={}if a.sp=="P"and b.sp=="P"then
for j=1,#aL.b do aw[j]=true end
else
local p=a.sp=="P"and a or b
local o=a.sp=="P"and b or a
p.k=o.k
for j,h in ipairs(aL.b)do if h.k==o.k then aw[j]=true end end
aw[(a.sp=="P"and(bh-1)*G.N+bg)or((bj-1)*G.N+bi)]=true
end
local n=0
for bk in pairs(aw)do
local g=aL.b[bk]g.flash,g.dead=G.CLEAR_FRAMES,true
if g.sp~=nil and g.sp~="P"then g.sp=nil end
n=n+1
end
aL.chain=1
local base=T.P+n*20
aL.score,aL.levelPts=aL.score+base*(aL.mode==1 and aL.level or 1),aL.levelPts+base
aL.heard.boom=true
end
local function aF(bu)for c=1,G.N do
local keep={}for r=G.N,1,-1 do
local g=N(bu,c,r)if not g.dead then keep[#keep+1]={g=g,from=r}end
end
local r=G.N
for _,e in ipairs(keep)do
e.g.dy=min(0,e.g.dy or 0)-(r-e.from)*G.CELL
az(bu,c,r,e.g)r=r-1
end
local bl=r
while r>=1 do
az(bu,c,r,{k=aa(bu),dy=-bl*G.CELL,flash=0})r=r-1
end
end
end
local a4={pu={0,-1},pd={0,1},pl={-1,0},pr={1,0}}
local function aM(bK)for _,g in ipairs(bK.b)do
if(g.dy or 0)<0 or(g.flash or 0)>0 then return false end
end
return true
end
local function aj(ak,c1,r1,aN,aO)
local a,b=N(ak,c1,r1),N(ak,aN,aO)ak.hint,ak.idle=nil,0
if a.sp=="P"or b.sp=="P"then
av(ak,c1,r1,aN,aO)ak.phase="clear"if ak.mode==3 then ak.moves=ak.moves-1 end
return
end
aq(ak,c1,r1,aN,aO)
local lines=P(ak)if#lines==0 then
aq(ak,c1,r1,aN,aO)ak.heard.no=true
ak.bounce={c1,r1,aN,aO,G.SWAP_FRAMES}return
end
ak.heard.swap=true
ak.chain=0
if ak.mode==3 then ak.moves=ak.moves-1 end
aI(ak,lines,{{c1,r1},{aN,aO}})ak.phase="clear"end
local function ag(ab)ab.chain=0
if(ab.mode==1 or ab.mode==3)and ab.levelPts>=U(ab)then
ab.levelPts=ab.levelPts-U(ab)ab.level=ab.level+1
ab.heard.level=true
say(ab,"LEVEL "..ab.level)if ab.mode==3 then ab.moves=G.MOVES end
end
if ab.mode==3 and ab.moves<=0 then
ab.over,ab.phase=true,"over"ab.heard.over=true
return
end
if G.find_move(ab)==nil then
if ab.mode==1 then
ab.over,ab.phase=true,"over"ab.heard.over=true
say(ab,"NO MORE MOVES")else
aE(ab)say(ab,"NEW BOARD")ab.phase="fall"end
end
end
function G.step(O,input)O.frames=O.frames+1
if O.flash>0 then O.flash=O.flash-1 end
if O.phase=="menu"then
if input.pl then O.mode=(O.mode-2)%#G.MODES+1 O.heard.move=true end
if input.pr then O.mode=O.mode%#G.MODES+1 O.heard.move=true end
if input.ap then start(O,O.mode)end
for _,g in ipairs(O.b)do if(g.dy or 0)<0 then g.dy=min(0,g.dy+G.FALL_V*2)end end
return
end
if O.over then return end
if O.mode==4 then
O.clock=O.clock-1
if O.clock<=0 and O.phase=="idle"then
O.over,O.phase=true,"over"O.heard.over=true
return
end
end
for _,g in ipairs(O.b)do
if(g.dy or 0)<0 then g.dy=min(0,g.dy+G.FALL_V+aH(g.dy)*0.06)end
if(g.flash or 0)>0 then g.flash=g.flash-1 end
end
if O.bounce~=nil then
O.bounce[5]=O.bounce[5]-1
if O.bounce[5]<=0 then O.bounce=nil end
end
if O.phase=="clear"then
local aS=false
for _,g in ipairs(O.b)do if g.dead and(g.flash or 0)>0 then aS=true end end
if not aS then
aF(O)O.phase="fall"end
return
end
if O.phase=="fall"then
if aM(O)then
local lines=P(O)if#lines>0 then
aI(O,lines,nil)O.phase="clear"else
O.phase="idle"ag(O)end
end
return
end
O.idle=O.idle+1
for key,d in pairs(a4)do
if input[key]then
if O.held~=nil then
local aX,aY=O.held[1]+d[1],O.held[2]+d[2]if aX>=1 and aX<=G.N and aY>=1 and aY<=G.N then
local bz,bA=O.held[1],O.held[2]O.held=nil
O.cur={aX,aY}aj(O,bz,bA,aX,aY)return
end
else
O.cur[1]=ay(1,min(G.N,O.cur[1]+d[1]))O.cur[2]=ay(1,min(G.N,O.cur[2]+d[2]))end
end
end
if input.ap then
local c,r=O.cur[1],O.cur[2]if O.held==nil then
O.held={c,r}O.heard.move=true
elseif aH(O.held[1]-c)+aH(O.held[2]-r)==1 then
local bB,bC=O.held[1],O.held[2]O.held=nil
aj(O,bB,bC,c,r)return
else
O.held={c,r}end
end
if input.bp then
if O.held~=nil then O.held=nil else O.hint=G.find_move(O)end
end
if O.hint==nil and O.idle>G.HINT_AFTER then O.hint=G.find_move(O)end
end
function G.bot(a5)
local al={}if a5.phase=="menu"then
if a5.frames%40==39 then al.ap=true end
return al
end
if a5.phase~="idle"or a5.frames%24~=0 then return al end
local mv=G.find_move(a5)if mv==nil then return al end
a5.cur={mv[1],mv[2]}a5.held={mv[1],mv[2]}al[mv[3]>mv[1]and"pr"or"pd"]=true
return al
end
function G.pic(ax)
local cells={}for i,g in ipairs(ax.b)do cells[i]={k=g.k,sp=g.sp,dy=g.dy or 0,flash=g.flash or 0,dead=g.dead}end
return{cells=cells,cur={ax.cur[1],ax.cur[2]},held=ax.held,hint=ax.hint,score=ax.score,mode=ax.mode,phase=ax.phase,level=ax.level,levelPts=ax.levelPts,need=U(ax),moves=ax.moves,clock=ax.clock,said=ax.said,saidAge=ax.frames-(ax.saidAt or 0),frames=ax.frames,over=ax.over,bounce=ax.bounce}end
local aZ={F="f",S="s",P="p"}
local a_={f="F",s="S",p="P"}
function G.enc(aP)
local parts={}for i=1,G.N*G.N do
local g=aP.cells[i]parts[i]=tostring(g.k or 0)..(g.sp and aZ[g.sp]or"-")end
local bn=aP.mode==3 and(aP.moves or 0)or(aP.mode==4 and floor((aP.clock or 0)/30)or(aP.level or 1))
local word=table.concat(parts)..K.b36(aP.cur[1],1)..K.b36(aP.cur[2],1)..K.b36(aP.mode,1)..K.b36(ay(0,bn),2)..(aP.phase=="menu"and"m"or(aP.over and"o"or"p"))if G.busy(aP.cells)then
local m={}for i=1,G.N*G.N do
local g=aP.cells[i]if g.dead and(g.flash or 0)>0 then
m[i]=string.char(65+min(9,floor((g.flash or 0)+0.5)))else
m[i]=K.b36(min(35,floor(-(g.dy or 0)/G.MOTION_Q+0.5)),1)end
end
word=word.."~"..table.concat(m)end
return word
end
G.MOTION_Q=8
function G.busy(cells)for _,g in ipairs(cells or{})do
if(g.dy or 0)<0 or(g.dead and(g.flash or 0)>0)then return true end
end
return false
end
function G.stream_now(bF)
local f=bF.frames or 0
if G.busy(bF.b)then return f%3==0 end
return f%6==0
end
function G.age(cells,am,menu)if am==nil or am<=0 then return cells end
am=min(am,30)
local whole=floor(am)
local part=am-whole
local out={}for i,g in ipairs(cells)do
local dy,fl=g.dy or 0,g.flash or 0
if dy<0 or(g.dead and fl>0)then
local aT,aU=dy,fl
for _=1,whole+(part>0 and 1 or 0)do
aT,aU=dy,fl
if dy<0 and menu then dy=min(0,dy+G.FALL_V*2)elseif dy<0 then dy=min(0,dy+G.FALL_V+aH(dy)*0.06)end
if fl>0 then fl=fl-1 end
end
if part>0 then dy,fl=aT+(dy-aT)*part,aU+(fl-aU)*part end
out[i]={k=g.k,sp=g.sp,dy=min(0,dy+(g.cdy or 0)),flash=fl,dead=g.dead}else
out[i]=g
end
end
return out
end
function G.blend(A,B,u,bo)if type(A)~="table"or type(B)~="table"or A.cells==nil or B.cells==nil then return A end
local menu=A.phase=="menu"
local a6=G.age(A.cells,bo,menu)
local out=K.copy_pic(A)
local cells={}for i,g in ipairs(A.cells)do
local b,w=B.cells[i],a6[i]if b~=nil and w~=nil and b.k==g.k and not g.dead and not b.dead and(g.dy or 0)<0 then
local c={}for k2,v in pairs(g)do c[k2]=v end
c.cdy=((b.dy or 0)-(w.dy or 0))*u
cells[i]=c
else
cells[i]=g
end
end
out.cells=cells
return out
end
function G.dec(s)
local N2=G.N*G.N
if#s<N2*2+6 then return nil end
local cells={}for i=1,N2 do
local k=tonumber(s:sub(i*2-1,i*2-1))or 0
local bD=a_[s:sub(i*2,i*2)]cells[i]={k=k,sp=bD,dy=0,flash=0}end
local at=N2*2+1
local mode=K.unb36(s:sub(at+2,at+2))
local aV=K.unb36(s:sub(at+3,at+4))
local ph=s:sub(at+5,at+5)if s:sub(at+6,at+6)=="~"and#s>=at+6+N2 then
for i=1,N2 do
local ch=s:sub(at+6+i,at+6+i)
local b=string.byte(ch)or 48
if b>=65 and b<=74 then
cells[i].dead,cells[i].flash=true,b-65
else
cells[i].dy=-K.unb36(ch)*G.MOTION_Q
end
end
end
return{cells=cells,cur={K.unb36(s:sub(at,at)),K.unb36(s:sub(at+1,at+1))},mode=mode,level=aV,moves=aV,clock=aV*30,phase=ph=="m"and"menu"or"idle",over=ph=="o",frames=0}end
G.GEMS={{255,60,80},{255,150,40},{255,230,70},{60,220,110},{70,140,255},{190,90,255},}
local R={255,255,255}
local function bp(C,kind,sp,cx,cy,s,a,now)
local col=G.GEMS[kind]or R
if sp=="P"then
for i=1,6 do
local a2=now*0.08+i*math.pi/3
K.dot(C,cx+math.cos(a2)*s*0.3,cy+math.sin(a2)*s*0.3,s*0.13,G.GEMS[i],a)end
C.quad("disc",cx-s*0.2,cy-s*0.2,s*0.4,s*0.4,R,a)return
end
if sp=="F"then C.quad("glow",cx-s*0.75,cy-s*0.75,s*1.5,s*1.5,{255,140,40},(0.55+0.3*math.sin(now*0.3))*a)end
if sp=="S"then C.quad("burst",cx-s*0.62,cy-s*0.62,s*1.24,s*1.24,R,(0.5+0.3*math.sin(now*0.25))*a)end
local h=s*0.4
if kind==1 then
C.quad("disc",cx-h,cy-h,2*h,2*h,col,a)elseif kind==2 then
C.rect(cx-h*0.85,cy-h*0.85,h*1.7,h*1.7,col,a)elseif kind==3 then
C.quad("burst",cx-h*1.1,cy-h*1.1,h*2.2,h*2.2,col,a)elseif kind==4 then
C.rect(cx-h*0.6,cy-h,h*1.2,h*2,col,a)C.rect(cx-h,cy-h*0.6,h*2,h*1.2,col,a)elseif kind==5 then
C.quad("disc",cx-h,cy-h,2*h,2*h,col,a)C.quad("disc",cx-h*0.76,cy-h*0.76,h*1.52,h*1.52,{22,30,70},a)C.quad("disc",cx-h*0.52,cy-h*0.52,h*1.04,h*1.04,col,a)else
C.quad("tri_l",cx-h,cy-h,h,2*h,col,a)C.quad("tri_r",cx,cy-h,h,2*h,col,a)end
end
function G.draw(C,X,x,y,w,h,a,live)
local k=w/G.W
local now=X.frames or(get_global_timer~=nil and get_global_timer()or 0)
local J=G.CELL*k
local bx,by=x+G.BX*k,y+G.BY*k
for r=1,G.N do
for c=1,G.N do
local a0=(r+c)%2==0 and{34,22,58}or{44,30,72}C.rect(bx+(c-1)*J,by+(r-1)*J,J,J,a0,0.95*a)end
end
local cells=X.cells or{}if(X.age or 0)>0 then cells=G.age(cells,X.age,X.phase=="menu")end
for i,g in ipairs(cells)do
local c,r=(i-1)%G.N+1,floor((i-1)/G.N)+1
local aQ,aG=bx+(c-0.5)*J,by+(r-0.5)*J+(g.dy or 0)*k
if X.bounce~=nil then
local B=X.bounce
local t=math.sin((1-B[5]/G.SWAP_FRAMES)*math.pi)*0.5
if B[1]==c and B[2]==r then aQ,aG=aQ+(B[3]-B[1])*J*t,aG+(B[4]-B[2])*J*t end
if B[3]==c and B[4]==r then aQ,aG=aQ+(B[1]-B[3])*J*t,aG+(B[2]-B[4])*J*t end
end
if aG>by-J*0.5 then
local ah=a
if g.dead then ah=a*(g.flash or 0)/G.CLEAR_FRAMES end
if ah>0.02 and(g.k or 0)>=0 then
if g.dead then C.quad("glow",aQ-J*0.6,aG-J*0.6,J*1.2,J*1.2,R,0.6*ah)end
bp(C,g.k,g.sp,aQ,aG,J,ah,now)end
end
end
if X.hint~=nil and now%30<18 then
for _,q in ipairs({{X.hint[1],X.hint[2]},{X.hint[3],X.hint[4]}})do
C.quad("ring",bx+(q[1]-1)*J,by+(q[2]-1)*J,J,J,{255,255,160},0.8*a)end
end
if X.held~=nil then
C.quad("glow",bx+(X.held[1]-1.25)*J,by+(X.held[2]-1.25)*J,J*1.5,J*1.5,{255,240,140},0.6*a)end
if X.cur~=nil and X.phase~="menu"then
local aJ,aK=bx+(X.cur[1]-1)*J,by+(X.cur[2]-1)*J
local t=2*k
C.rect(aJ,aK,J,t,R,a)C.rect(aJ,aK+J-t,J,t,R,a)C.rect(aJ,aK,t,J,R,a)C.rect(aJ+J-t,aK,t,J,R,a)end
local px=x+290*k
local ao={244,241,234}
local ad={255,214,90}K.say(OF.lang.t("GLEAM"),px+50*k,y+30*k,15*k/32,ad,a,"center")K.say(OF.lang.t("CASCADE"),px+50*k,y+52*k,11*k/32,{190,90,255},a,"center")K.say(OF.lang.t(string.upper(G.MODES[X.mode or 1]or"")),px+50*k,y+84*k,9*k/32,ao,0.85*a,"center")if X.score~=nil then
K.say(tostring(X.score),px+50*k,y+120*k,14*k/32,ao,a,"center")end
local mode=X.mode or 1
local aD,label
if mode==3 then aD,label=tostring(X.moves or 0),OF.lang.t("MOVES")elseif mode==4 then aD,label=tostring(ay(0,floor((X.clock or 0)/30))),OF.lang.t("SECONDS")elseif mode==1 then aD,label=tostring(X.level or 1),OF.lang.t("LEVEL")else aD,label="--",OF.lang.t("ENDLESS")end
K.say(aD,px+50*k,y+160*k,14*k/32,ad,a,"center")K.say(label,px+50*k,y+182*k,8*k/32,ao,0.75*a,"center")if(mode==1 or mode==3)and X.need~=nil then
local share=ay(0,min(1,(X.levelPts or 0)/X.need))C.rect(px+8*k,y+200*k,84*k,8*k,{50,40,80},a)C.rect(px+8*k,y+200*k,84*k*share,8*k,ad,a)end
if X.phase=="menu"then
C.rect(bx,by+J*2.5,J*G.N,J*3,{14,10,24},0.88*a)K.say(OF.lang.t("CHOOSE A MODE"),bx+J*4,by+J*3.1,9*k/32,ao,a,"center")K.say("< "..OF.lang.t(string.upper(G.MODES[mode]or"")).." >",bx+J*4,by+J*4,15*k/32,ad,a,"center")
local sub=({"LEVELS - ENDS WHEN NO MOVE IS LEFT","NO END, NO CLOCK","30 MOVES A LEVEL","ONE MINUTE"})[mode]or""K.say(OF.lang.t(sub),bx+J*4,by+J*4.8,7*k/32,ao,0.8*a,"center")if live and now%40<28 then K.say(OF.lang.t("A TO PLAY"),bx+J*4,by+J*6.2,8*k/32,ao,a,"center")end
end
if X.said~=nil and(X.saidAge or 99)<45 then
K.say(OF.lang.t(X.said),bx+J*4,by+J*4,18*k/32,ad,a*(1-(X.saidAge or 0)/45),"center")end
if X.over and not live then
C.rect(bx,by+J*3,J*G.N,J*2,{14,10,24},0.85*a)K.say(OF.lang.t("GAME OVER"),bx+J*4,by+J*4,16*k/32,ad,a,"center")end
end
G.SOUNDS={swap={file="sound/of_cab_pd_paddle.ogg",gain=0.6,fallback="SOUND_MENU_CHANGE_SELECT"},pop={file="sound/of_cab_pd_wall.ogg",gain=0.7,fallback="SOUND_GENERAL_COIN"},boom={file="sound/of_cab_pd_point.ogg",gain=0.9,fallback="SOUND_GENERAL_BREAK_BOX"},special={file="sound/of_cab_pd_serve.ogg",gain=0.8,fallback="SOUND_MENU_STAR_SOUND"},no={file="sound/of_cm_miss.ogg",gain=0.6,fallback="SOUND_MENU_CAMERA_BUZZ"},level={file="sound/of_cab_pd_serve.ogg",gain=0.9,fallback="SOUND_GENERAL_COLLECT_1UP"},over={file="sound/of_cm_over.ogg",gain=0.9,fallback="SOUND_MENU_STAR_SOUND"},move={file="sound/of_cab_pd_wall.ogg",gain=0.35,fallback="SOUND_MENU_CHANGE_SELECT"},start={file="sound/of_cm_serve.ogg",gain=0.7,fallback="SOUND_MENU_STAR_SOUND"},}G.DEF=K.game({key="gleam",name="Gleam Cascade cabinet",title="GLEAM CASCADE",geo="of_cab_gleam_geo",tint={190,90,255},W=G.W,H=G.H,new=G.new,step=G.step,pic=G.pic,enc=G.enc,dec=G.dec,draw=G.draw,bot=G.bot,sounds=G.SOUNDS,sound_names={"swap","pop","boom","special","no","level","over","move","start"},stream_now=G.stream_now,blend=function(A,B,u,bq)return G.blend(A,B,u,bq)end,hints={{key="Stick",label="Cursor, swap"},{key="A",label="Pick up, swap"},{key="B",label="Hint"},{key="Y",label="Step off"}},rate=4000,})
function G.ready()return G.DEF~=nil
end
