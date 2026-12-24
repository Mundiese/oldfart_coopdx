OF=OF or{}
OF.tgmemory=OF.tgmemory or{}
local G=OF.tgmemory
local function TT()return OF.ttcore end
local function TK()return OF.tablekit end
local floor,aC,min,aT,aD=math.floor,math.max,math.min,math.abs,math.sin
G.PITCH=15
G.MOTIFS=24
G.MATCH_SHOW=36
G.MISS_SHOW=60
G.FLIP=9
G.FLY=22
G.PILE_STEP=0.35
G.TILE_K=0.01*1.5
G.BACK_GEO="of_tt_mem_00_geo"G.DIGITS="0123456789abcdefghijklmnopqrstuvwxyz"G.RULES={{cols=6,rows=6,tray="of_tt_memtray6_geo"},{cols=6,rows=4,tray="of_tt_memtray_geo"},{cols=8,rows=6,tray="of_tt_memtray8_geo"},}
function G.rules(rs)return G.RULES[rs or 1]or G.RULES[1]end
local function ag(f)return string.format("of_tt_mem_%02.0f_geo",f)end
function G.host_new(R,ba,order,aE)R.rng=aE
R.rs=ba or 1
if R.rs==3 and#order<4 then R.rs=1 end
local bo=G.rules(R.rs)
local count=bo.cols*bo.rows
local aF=count/2
local pick={}for f=0,G.MOTIFS-1 do pick[#pick+1]=f end
for k=#pick,2,-1 do
local r=aE:int(1,k)pick[k],pick[r]=pick[r],pick[k]end
local tiles={}for p=1,aF do
tiles[#tiles+1]=pick[p]tiles[#tiles+1]=pick[p]end
for k=#tiles,2,-1 do
local r=aE:int(1,k)tiles[k],tiles[r]=tiles[r],tiles[k]end
R.face=tiles
R.st,R.owner={},{}for k=1,count do R.st[k],R.owner[k]=0,0 end
R.order={}for k,s in ipairs(order)do R.order[k]=s end
R.pairs={}for _,s in ipairs(order)do R.pairs[s]=0 end
R.first,R.second,R.step=0,0,"f"R.turn=order[1]R.seen={}end
local function ab(aW,aX)
local at=1
for k,s in ipairs(aW.order)do if s==aX then at=k end end
return aW.order[at%#aW.order+1]end
local function am(a1)
local c=0
for k=1,#a1.st do if a1.st[k]==0 then c=c+1 end end
return c
end
function G.host_ask(P,bb,a2,x)if a2~="f"then return false,"act"end
if P.step~="f"and P.step~="s"then return false,"phase"end
local k=floor(tonumber(x)or 0)if k<1 or k>#P.st or P.st[k]~=0 then return false,"tile"end
P.st[k]=1
P.seen[k]=P.face[k]P.evVal=k
if P.step=="f"then
P.first,P.step=k,"s"P.resolve=G.FLIP+2
return true
end
P.second=k
if P.face[P.first]==P.face[k]then
P.step="m"P.resolve=G.MATCH_SHOW
else
P.step="x"P.resolve=G.MISS_SHOW
end
return true
end
function G.host_resolve(J)if J.step=="s"or J.step=="f"then return end
local a,b=J.first,J.second
if J.step=="m"then
J.st[a],J.st[b]=2,2
J.owner[a],J.owner[b]=J.turn,J.turn
J.pairs[J.turn]=(J.pairs[J.turn]or 0)+1
J.ev={"w",J.turn,a*100+b}if am(J)==0 then J.over=true end
else
J.st[a],J.st[b]=0,0
J.ev={"x",J.turn,a*100+b}J.turn=ab(J,J.turn)end
J.first,J.second,J.step=0,0,"f"end
function G.host_auto(aY,bd)
local open={}for k=1,#aY.st do if aY.st[k]==0 then open[#open+1]=k end end
if#open==0 then return nil end
return"f",open[aY.rng:int(1,#open)]end
function G.host_standin(gs,aG)
local aH=function()return gs.rng:int(1,10)<=7 end
local N,unknown={},{}for k=1,#gs.st do
if gs.st[k]==0 then
if gs.seen[k]~=nil and aH()then N[#N+1]=k else unknown[#unknown+1]=k end
end
end
if gs.step=="s"then
local want=gs.seen[gs.first]for _,k in ipairs(N)do if k~=gs.first and gs.seen[k]==want then return"f",k end end
if#unknown>0 then return"f",unknown[gs.rng:int(1,#unknown)]end
return G.host_auto(gs,aG)end
for a=1,#N do
for b=a+1,#N do
if gs.seen[N[a]]==gs.seen[N[b]]then return"f",N[a]end
end
end
if#unknown>0 then return"f",unknown[gs.rng:int(1,#unknown)]end
return G.host_auto(gs,aG)end
function G.host_leave(O,al)O.gone=O.gone or{}O.gone[al]=true
if O.turn==al then
if O.first>0 and O.st[O.first]==1 then O.st[O.first]=0 end
if O.second>0 and O.st[O.second]==1 then O.st[O.second]=0 end
O.first,O.second,O.step=0,0,"f"O.turn=ab(O,al)end
for k,s in ipairs(O.order)do
if s==al then table.remove(O.order,k)break end
end
end
function G.result(aZ)
local rows={}for _,s in ipairs(aZ.order)do rows[#rows+1]={seat=s,score=aZ.pairs[s]or 0}end
for s in pairs(aZ.gone or{})do rows[#rows+1]={seat=s,score=-1}end
return rows
end
function G.public(ae)
local bp=G.rules(ae.rs)
local tiles,ao={},{}for k=1,#ae.st do
local a3=ae.st[k]if a3==0 then
tiles[k]="."elseif a3==1 then
tiles[k]=string.char(97+ae.face[k])else
tiles[k]=string.char(65+ae.face[k])end
local o=ae.owner[k]or 0
ao[k]=string.sub(G.DIGITS,o+1,o+1)end
local ad={}for k,s in ipairs(ae.order)do ad[k]=tostring(ae.pairs[s]or 0)end
return table.concat({"M"..bp.cols..bp.rows,table.concat(ae.order,"."),table.concat(tiles),table.concat(ao),table.concat(ad,"."),ae.first.."."..ae.second,ae.step},"|")end
function G.read(a4)
local f={}for part in string.gmatch((a4 or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<7 or string.sub(f[1],1,1)~="M"then return nil end
local aI,rows=tonumber(string.sub(f[1],2,2))or 0,tonumber(string.sub(f[1],3,3))or 0
local count=aI*rows
if count<4 or#f[3]~=count or#f[4]~=count then return nil end
local vw={cols=aI,rows=rows,count=count,order={},tile={},owner={},pairs={}}for s in string.gmatch(f[2],"%d+")do vw.order[#vw.order+1]=tonumber(s)end
local k=0
for p in string.gmatch(f[5],"%d+")do
k=k+1
if vw.order[k]~=nil then vw.pairs[vw.order[k]]=tonumber(p)end
end
for t=1,count do
local ch=string.sub(f[3],t,t)
local b=string.byte(ch)if ch=="."then
vw.tile[t]={st=0}elseif b>=97 and b<97+G.MOTIFS then
vw.tile[t]={st=1,face=b-97}elseif b>=65 and b<65+G.MOTIFS then
vw.tile[t]={st=2,face=b-65}else
return nil
end
vw.owner[t]=(string.find(G.DIGITS,string.sub(f[4],t,t),1,true)or 1)-1
end
local a,b=string.match(f[6],"^(%d+)%.(%d+)$")vw.first,vw.second=tonumber(a)or 0,tonumber(b)or 0
vw.step=f[7]return vw
end
function G.seat_word(t,i)
local a_=t.vw
if not a_ or a_.pairs[i]==nil then return nil end
local p=a_.pairs[i]return p==1 and OF.lang.t("1 pair")or OF.lang.fill("@ pairs",tostring(p))end
local aw={{214,48,48},{246,200,40},{70,140,230},{80,190,110},{190,100,220},{240,140,60}}
function G.seat_tone(t,i)
local a5=t.vw
if not a5 then return nil end
for k,s in ipairs(a5.order)do if s==i then return aw[(k-1)%#aw+1]end end
return nil
end
function G.status(n,t,i)
local aq=t.vw
if not aq then return nil end
if t.state=="R"then
if aq.step=="m"then
if t.seats[t.turn]==nil and aq.first>0 then
local who=aq.owner[aq.first]if who==i then return OF.lang.t("A pair! Go again"),"good"end
end
return OF.lang.t("A pair!"),"good"end
if aq.step=="x"then return OF.lang.t("No pair - they turn back"),"ink"end
return nil
end
if t.state~="T"then return nil end
if t.turn==i then
return aq.step=="s"and OF.lang.t("Your turn - one more tile")or OF.lang.t("Your turn - turn a tile"),"good"end
local g=t.seats[t.turn]if g==nil then return nil end
return OF.lang.fill("@ to play",TT().name_of(g)),"ink"end
function G.hints(t,i)if t.turn~=i then return{}end
return{{"Stick",OF.lang.t("Pick a tile")},{"A",OF.lang.t("Turn it")}}end
local function aa(a9,k)
local col,row=(k-1)%a9.cols,floor((k-1)/a9.cols)return(col-(a9.cols-1)/2)*G.PITCH,(row-(a9.rows-1)/2)*G.PITCH
end
G.place_xz=aa
local function T(n,i)
local c,s=TT().spot(n),TT().seat_spot(n,i)if c==nil or s==nil then return 0 end
local a=(c.yaw or 0)*math.pi/0x8000
local dx,dz=s.x-c.x,s.z-c.z
local a6,a7=dx*math.cos(a)-dz*math.sin(a),dx*math.sin(a)+dz*math.cos(a)if aT(a7)>=aT(a6)then return a7>=0 and 0 or 2 end
return a6>=0 and 1 or 3
end
G.view_side=T
function G.input(n,t,i,c,dx,dy,X)
local aJ=t.vw
if t.state~="T"or t.turn~=i or not aJ then return end
local a8={cols=aJ.cols,rows=aJ.rows}X.col=X.col or floor(a8.cols/2)X.row=X.row or floor(a8.rows/2)
local av=T(n,i)
local dc,dr=0,0
if av==0 then dc,dr=dx,-dy
elseif av==2 then dc,dr=-dx,dy
elseif av==1 then dc,dr=-dy,-dx
else dc,dr=dy,dx end
X.col=aC(0,min(a8.cols-1,X.col+dc))X.row=aC(0,min(a8.rows-1,X.row+dr))
local k=X.row*a8.cols+X.col+1
if OF.util.has_flag(c.buttonPressed or 0,A_BUTTON or 0x8000)and aJ.tile[k]~=nil and aJ.tile[k].st==0 then
TT().move(n,t,"f",k)end
end
G.seen={}
local function aK(n,t,k,st)
local key=n..":"..t.gid
local m=G.seen[key]if m==nil then
local count=0
for _ in pairs(G.seen)do count=count+1 end
if count>12 then G.seen={}end
m={}G.seen[key]=m
end
local r=m[k]
local now=TT().now()if r==nil then
r={st=st,at=now-999}m[k]=r
elseif r.st~=st then
r.from,r.st,r.at=r.st,st,now
end
return now-r.at,r.from
end
function G.props(n,t,D,now)
local ai=t.vw
if not ai then return end
local a0=G.rules(t.rs)if a0.cols~=ai.cols or a0.rows~=ai.rows then a0={cols=ai.cols,rows=ai.rows,tray=G.RULES[1].tray}end
local c=TT().spot(n)
local yaw=c~=nil and c.yaw or 0
local k=TK().PIECE_MODEL_K
local x,y,z=D.at(n,0,0,0,yaw)D.put(n,"tray",a0.tray,x,y,z,k,yaw)
local me=TT().seat_of(t,TT().my_global())
local aj=yaw
if me~=nil then aj=(yaw+({0,0x4000,0x8000,0xC000})[T(n,me)+1])%0x10000 end
local aL,ax=TK().MEM_TILE_Y,TK().MEM_TILE_Y_DOWN
local U={}for t2=1,ai.count do
local ah=ai.tile[t2]
local ak,from=aK(n,t,t2,ah.st)
local lx,lz=aa(a0,t2)if ah.st==0 then
local aM,aN=0x8000,0
if ak<G.FLIP and from==1 then
local q=TK().clamp01(ak/G.FLIP)aM=floor(0x8000*q)aN=aD(q*math.pi)*6
end
local bf,py,bg=D.at(n,lx,ax+aN,lz,yaw)D.put(n,"t"..t2,G.BACK_GEO,bf,py,bg,G.TILE_K,yaw,0,aM)elseif ah.st==1 then
local aO,aP=0,0
if ak<G.FLIP then
local q=TK().clamp01(ak/G.FLIP)aO=floor(0x8000*(1-q))aP=aD(q*math.pi)*6
end
local bh,py,bi=D.at(n,lx,aL+aP,lz,yaw)D.put(n,"t"..t2,ag(ah.face),bh,py,bi,G.TILE_K,aj,0,aO)else
local who=ai.owner[t2]U[who]=(U[who]or 0)+1
local h=(U[who]-1)*G.PILE_STEP
local R0=D.radius(n)
local tx,ty,tz=D.toward(n,who,R0-62,0,0.3+h)
local ox,oy,oz=D.at(n,lx,aL,lz,yaw)
local px,py,pz=tx,ty,tz
if ak<G.FLY then px,py,pz=D.move(ox,oy,oz,tx,ty,tz,ak,G.FLY,22)end
local s=TT().seat_spot(n,who)
local az=s~=nil and s.yaw or yaw
D.put(n,"t"..t2,ag(ah.face),px,py,pz,G.TILE_K,az)end
end
local ay=me~=nil and TT().selection(n)or nil
if ay~=nil and t.state=="T"and t.turn==me and ay.col~=nil then
local kk=ay.row*ai.cols+ay.col+1
local bj,bk=aa(a0,kk)
local aQ=ai.tile[kk]
local bl,py,bn=D.at(n,bj,(aQ~=nil and aQ.st==0 and ax or aL)+0.6+aD(now*0.2)*0.3,bk,yaw)D.put(n,"aim","of_tt_cursor_geo",bl,py,bn,k*12/TK().BOARD_SQ*1.15,yaw)end
end
function G.camera(n,t,i,D)
local c,s=TT().spot(n),TT().seat_spot(n,i)if c==nil or s==nil then return nil end
local aA,aB=c.x-s.x,c.z-s.z
local aU=aC(1,math.sqrt(aA*aA+aB*aB))aA,aB=aA/aU,aB/aU
return"mem"..i,s.x+aA*45,c.y+D.TABLE_TOP+175,s.z+aB*45,c.x+aA*12,c.y+D.TABLE_TOP,c.z+aB*12
end
function G.hud(n,t,i,H2,sw,sh,D)
local ap=t.vw
if not ap then return end
local up={}for k=1,ap.count do
local aR=ap.tile[k]if aR.st==1 then up[#up+1]=aR.face end
end
if#up>0 then
local w=floor(min(150,sh*0.15))
local aV=24
local total=#up*w+(#up-1)*aV
local x0,y0=floor((sw-total)/2),floor(sh*0.80-w)H2.plate(x0-16,y0-16,total+32,w+32,{tint=ap.step=="m"and"good"or nil})for m,f in ipairs(up)do
local x=x0+(m-1)*(w+aV)if TK().draw_deck_cell(H2,"memory",f,x,y0,w,255)==nil then
H2.rect(x,y0,w,w,{240,236,226},255)end
end
end
if ap.pairs[i]~=nil then
local left=0
for k=1,ap.count do if ap.tile[k].st~=2 then left=left+1 end end
local aS=OF.lang.fill("Your pairs: @ - pairs left: @",tostring(ap.pairs[i]),tostring(floor(left/2)))
local w=H2.ink_width(aS,"body")+40
local x,y=floor((sw-w)/2),floor(H2.MARGIN+60)H2.plate(x,y,w,38,{})H2.text_mid(aS,sw/2,y+19,"body","ink",255,"center")end
end
function G.hear(n,t,e)if e.kind=="w"then OF.ttdraw.play(n,"win")end
if e.kind=="m"then OF.ttdraw.play(n,"card")end
end
G.DEF={key="memory",name="Memory Match",family="board",seats={2,6},venues={palace=true,mode=true},moveSound="card",blurb="turn two tiles - a pair is yours and you go again; the most pairs win",clock={turn=300},rulesets={{key="classic",name="Classic",clock=300,sheet={"2-6 players, 36 tiles face down: 18 pairs.","On your turn, turn two tiles.","A pair is yours and you go again.","Two that differ are shown 2 s, then turned back.","The most pairs win; equal counts share the place.","10 s a tile - when it runs out, one is turned for you.",}},{key="quick",name="Quick",clock=300,sheet={"2-6 players, 24 tiles: 12 pairs.","Turn two tiles; a pair is yours and you go again.","The most pairs win; equal counts share the place.",}},{key="big",name="Big - for 4 or more",clock=300,least=4,sheet={"4-6 players only: 48 tiles, 24 pairs.","Turn two tiles; a pair is yours and you go again.","The most pairs win; equal counts share the place.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_resolve=G.host_resolve,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,seat_tone=G.seat_tone,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
