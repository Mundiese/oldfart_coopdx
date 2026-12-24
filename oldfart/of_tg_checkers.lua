OF=OF or{}
OF.tgcheckers=OF.tgcheckers or{}
local G=OF.tgcheckers
local function TT()return OF.ttcore end
local floor,bf,min,aE=math.floor,math.max,math.min,math.abs
G.SCALE=1.4
G.MOVE_FRAMES=12
G.LIFT=3
G.TAKEN_LIFT=6
G.QUIET_DRAW=80
G.SETUP=45
G.CLOCK=30*30
local ae,P=1,2
local function T(s)return(s-1)%8 end
local function J(s)return floor((s-1)/8)end
local function O(f,r)return r*8+f+1 end
G.file_of,G.rank_of,G.sq_at=T,J,O
local function on(f,r)return f>=0 and f<8 and r>=0 and r<8 end
local function dark(s)return(T(s)+J(s))%2==0 end
G.dark=dark
local bg={{1,1},{-1,1},{1,-1},{-1,-1}}
local a5={[0]=".",[ae]="r",[P]="R",[-ae]="w",[-P]="W"}
local aF={["."]=0,r=ae,R=P,w=-ae,W=-P}
function G.start(bh)
local b={}for s=1,64 do
b[s]=0
if dark(s)then
if J(s)<=2 then b[s]=ae elseif J(s)>=5 then b[s]=-ae end
end
end
return{b=b,side=1,flying=bh==true}end
function G.from_rows(rows,bP,bi)
local b={}for s=1,64 do b[s]=0 end
for k,row in ipairs(rows)do
local r=8-k
for f=0,7 do b[O(f,r)]=aF[string.sub(row,f+1,f+1)]or 0 end
end
return{b=b,side=bP or 1,flying=bi==true}end
local function X(bQ)return bQ==1 and 7 or 0 end
local function jumps(aS,s,ab,path,out)
local b=aS.b
local p=b[s]
local aJ=p>0 and 1 or-1
local aW=aE(p)==P
local f,r=T(s),J(s)
local found=false
for _,d in ipairs(bg)do
local forward=d[2]==aJ
if aW or forward or aS.flying then
if aW and aS.flying then
local k=1
while on(f+d[1]*k,r+d[2]*k)and b[O(f+d[1]*k,r+d[2]*k)]==0 do k=k+1 end
local mf,mr=f+d[1]*k,r+d[2]*k
if on(mf,mr)then
local aT=O(mf,mr)if b[aT]*aJ<0 and not ab[aT]then
local j=1
while on(mf+d[1]*j,mr+d[2]*j)and b[O(mf+d[1]*j,mr+d[2]*j)]==0 do
local aK=O(mf+d[1]*j,mr+d[2]*j)found=true
ab[aT]=true
b[s],b[aK]=0,p
path[#path+1]=aK
local list=ab.list
list[#list+1]=aT
if not jumps(aS,aK,ab,path,out)then
local cp={}for q=1,#list do cp[q]=list[q]end
local pp={}for q=1,#path do pp[q]=path[q]end
out[#out+1]={path=pp,caps=cp}end
list[#list]=nil
path[#path]=nil
b[s],b[aK]=p,0
ab[aT]=nil
j=j+1
end
end
end
else
local cf,mr,lf,lr=f+d[1],r+d[2],f+2*d[1],r+2*d[2]if on(lf,lr)then
local aU,av=O(cf,mr),O(lf,lr)if b[aU]*aJ<0 and not ab[aU]and b[av]==0 then
found=true
ab[aU]=true
b[s],b[av]=0,p
path[#path+1]=av
local list=ab.list
list[#list+1]=aU
local a6=not aW and lr==X(aJ)if a6 or not jumps(aS,av,ab,path,out)then
local b2={}for q=1,#list do b2[q]=list[q]end
local b3={}for q=1,#path do b3[q]=path[q]end
out[#out+1]={path=b3,caps=b2}end
list[#list]=nil
path[#path]=nil
b[s],b[av]=p,0
ab[aU]=nil
end
end
end
end
end
return found
end
function G.continuations(b4,s,taken)
local aL={list={}}for _,q in ipairs(taken or{})do aL[q]=true aL.list[#aL.list+1]=q end
local out={}jumps(b4,s,aL,{s},out)return out
end
function G.legal(a1)
local b,aX=a1.b,a1.side
local out={}for s=1,64 do
if b[s]*aX>0 then
local bR={list={}}jumps(a1,s,bR,{s},out)end
end
if#out>0 then return out end
for s=1,64 do
local p=b[s]*aX
if p>0 then
local f,r=T(s),J(s)for _,d in ipairs(bg)do
if p==P or d[2]==aX then
local k=1
while on(f+d[1]*k,r+d[2]*k)and b[O(f+d[1]*k,r+d[2]*k)]==0 do
out[#out+1]={path={s,O(f+d[1]*k,r+d[2]*k)},caps={}}if not(p==P and a1.flying)then break end
k=k+1
end
end
end
end
end
return out
end
function G.make(bj,mv)
local b=bj.b
local from,to=mv.path[1],mv.path[#mv.path]
local p=b[from]
local bk={p=p,taken={}}for k,q in ipairs(mv.caps)do
bk.taken[k]=b[q]b[q]=0
end
b[from]=0
local bl=p>0 and 1 or-1
local aG=aE(p)==ae and J(to)==X(bl)b[to]=aG and P*bl or p
bj.side=-bj.side
return bk,aG
end
function G.unmake(bn,bC,bo)
local b=bn.b
local from,to=bC.path[1],bC.path[#bC.path]b[to]=0
b[from]=bo.p
for k,q in ipairs(bC.caps)do b[q]=bo.taken[k]end
bn.side=-bn.side
end
function G.perft(a2,aM)if aM==0 then return 1 end
local list=G.legal(a2)if aM==1 then return#list end
local n=0
for _,b5 in ipairs(list)do
local u=G.make(a2,b5)n=n+G.perft(a2,aM-1)G.unmake(a2,b5,u)end
return n
end
function G.board_text(b6)
local cells={}for s=1,64 do cells[s]=a5[b6.b[s]]end
return table.concat(cells)end
function G.key(bK)return G.board_text(bK)..(bK.side==1 and"r"or"w")end
function G.steps(bL,chain)
local out,bp={},{}
local list
if chain~=nil then
list=G.continuations(bL,chain.path[#chain.path],chain.caps)else
list=G.legal(bL)end
for _,bD in ipairs(list)do
local from,to=bD.path[1],bD.path[2]
local key=from*100+to
if not bp[key]then
bp[key]=true
local bq=nil
if chain~=nil then bq=bD.caps[#chain.caps+1]else bq=bD.caps[1]end
out[#out+1]={from=from,to=to,cap=bq}end
end
return out
end
local function other(bS,bT)return bT==bS.red and bS.white or bS.red end
function G.host_new(ap,rs,order,b7)ap.rng=b7
ap.red,ap.white=order[1],order[2]ap.turn=ap.red
ap.pos=G.start(rs==2)ap.rep={[G.key(ap.pos)]=1}ap.chain,ap.last,ap.quiet,ap.reason=nil,nil,0,nil
end
local function aD(gs,aY)
local aH=gs.pos
local b=aH.b
local ch=gs.chain
local to=ch.path[#ch.path]for _,q in ipairs(ch.caps)do b[q]=0 end
local p=b[to]
local br=p>0 and 1 or-1
local ai=aE(p)==ae and J(to)==X(br)if ai then b[to]=P*br end
gs.last=ch.path
gs.quiet=(#ch.caps>0 or ai)and 0 or gs.quiet+1
gs.chain=nil
aH.side=-aH.side
gs.ev={ai and"k"or"m",aY,#ch.caps}
local key=G.key(aH)gs.rep[key]=(gs.rep[key]or 0)+1
if#G.legal(aH)==0 then
gs.over,gs.winner=true,aY
local any=false
for s=1,64 do if b[s]*aH.side>0 then any=true break end end
gs.reason=any and"blocked"or"taken"elseif gs.quiet>=G.QUIET_DRAW then
gs.over,gs.reason=true,"quiet"elseif gs.rep[key]>=3 then
gs.over,gs.reason=true,"repetition"else
gs.turn=other(gs,aY)end
end
function G.host_ask(ag,aw,bM,x)if ag.over then return false,"over"end
if aw~=ag.red and aw~=ag.white then return false,"seat"end
if bM=="r"then
ag.over,ag.reason,ag.winner=true,"resign",other(ag,aw)return true
end
if bM~="m"then return false,"act"end
local code=floor(tonumber(x)or-1)if code<0 or code>4095 then return false,"move"end
local from,to=code%64+1,floor(code/64)+1
local step=nil
for _,bU in ipairs(G.steps(ag.pos,ag.chain))do
if bU.from==from and bU.to==to then step=bU break end
end
if step==nil then return false,"move"end
local b=ag.pos.b
b[to],b[from]=b[from],0
if ag.chain==nil then ag.chain={path={from},caps={}}end
local a7=ag.chain
a7.path[#a7.path+1]=to
if step.cap~=nil then a7.caps[#a7.caps+1]=step.cap end
ag.evVal=code
local p=b[to]
local bV=p>0 and 1 or-1
local a8=aE(p)==ae and J(to)==X(bV)if step.cap~=nil and not a8 and#G.continuations(ag.pos,to,a7.caps)>0 then
ag.ev={"j",aw,#a7.caps}return true
end
aD(ag,aw)return true
end
function G.host_auto(bE,cg)if bE.over then return nil end
local list=G.steps(bE.pos,bE.chain)if#list==0 then return nil end
local b8=list[bE.rng:int(1,#list)]return"m",(b8.from-1)+(b8.to-1)*64
end
function G.host_standin(bs,bW)if bs.over then return nil end
local a3=bs.pos
if bs.chain~=nil then return G.host_auto(bs,bW)end
local best,ak=nil,-1e9
for _,bF in ipairs(G.legal(a3))do
local score=#bF.caps*10+bs.rng:int(0,9)/10
local u,a9=G.make(a3,bF)if a9 then score=score+6 end
local aN=0
for _,r in ipairs(G.legal(a3))do aN=bf(aN,#r.caps)end
score=score-aN*8
G.unmake(a3,bF,u)if score>ak then best,ak=bF,score end
end
if best==nil then return nil end
return"m",(best.path[1]-1)+(best.path[2]-1)*64
end
function G.host_leave(bt,bu)bt.forfeit=bu
bt.over,bt.reason,bt.winner=true,"forfeit",other(bt,bu)end
function G.result(aq)
local ax=aq.winner
if aq.reason==nil and aq.pos~=nil then
local count={[1]=0,[-1]=0}for s=1,64 do
local p=aq.pos.b[s]if p~=0 then count[p>0 and 1 or-1]=count[p>0 and 1 or-1]+aE(p)end
end
if count[1]~=count[-1]then ax=count[1]>count[-1]and aq.red or aq.white end
aq.reason=ax~=nil and"material_count"or"cap"end
local rows={}for _,s in ipairs({aq.red,aq.white})do
if s~=aq.forfeit then rows[#rows+1]={seat=s,score=s==ax and 1 or 0}end
end
if aq.forfeit~=nil then rows[#rows+1]={seat=aq.forfeit,score=-1}end
return rows
end
G.REASONS={taken="T",blocked="B",quiet="Q",repetition="R",resign="S",forfeit="L",material_count="C",cap="X"}
local al={}for word,code in pairs(G.REASONS)do al[code]=word end
local function aZ(list)return(list~=nil and#list>0)and table.concat(list,".")or"0"end
local function ay(text)
local out={}for x in string.gmatch(text or"","%d+")do
local v=tonumber(x)if v~=nil and v>=1 and v<=64 then out[#out+1]=v end
end
return out
end
function G.public(aO)
local bG=aO.chain
return table.concat({"K"..G.board_text(aO.pos),tostring(aO.red),tostring(aO.white),aO.pos.side==1 and"r"or"w",bG~=nil and aZ(bG.path)or"0",bG~=nil and aZ(bG.caps)or"0",aZ(aO.last),tostring(aO.quiet or 0),aO.reason~=nil and G.REASONS[aO.reason]or"-"},"|")end
function G.read(b9,t)
local f={}for part in string.gmatch((b9 or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<9 or string.sub(f[1],1,1)~="K"or#f[1]~=65 then return nil end
local b={}for s=1,64 do b[s]=aF[string.sub(f[1],s+1,s+1)]or 0 end
local ca={b=b,side=f[4]=="w"and-1 or 1,flying=t~=nil and t.rs==2}
local ba={pos=ca,red=tonumber(f[2])or 0,white=tonumber(f[3])or 0,last=ay(f[7]),quiet=tonumber(f[8])or 0,reason=al[f[9]],lastText=f[7]}
local path=ay(f[5])if#path>0 then ba.chain={path=path,caps=ay(f[6])}end
ba.taken={}for _,q in ipairs(ba.chain~=nil and ba.chain.caps or{})do ba.taken[q]=true end
return ba
end
function G.view_steps(bw)if bw.steps==nil then bw.steps=G.steps(bw.pos,bw.chain)end
return bw.steps
end
local function ad(cb,i)if i==cb.red then return 1 end
if i==cb.white then return-1 end
return nil
end
G.TONE={{200,40,36},{240,226,196}}
function G.seat_tone(t,i)
local bX=t.vw
if not bX then return nil end
if i==bX.red then return G.TONE[1]end
if i==bX.white then return G.TONE[2]end
return nil
end
local function count(bY,bZ)
local bx,aP=0,0
for s=1,64 do
local p=bY.pos.b[s]*bZ
if p==ae and not bY.taken[s]then bx=bx+1 elseif p==P and not bY.taken[s]then aP=aP+1 end
end
return bx,aP
end
G.count=count
function G.seat_word(t,i)
local b_=t.vw
if not b_ then return nil end
local a_=ad(b_,i)if a_==nil then return nil end
local cc,bH=count(b_,a_)return OF.lang.fill(a_==1 and"Red - @"or"Cream - @",tostring(cc+bH))end
function G.status(n,t,i)
local bI=t.vw
if not bI or t.state~="T"then return nil end
if t.turn==i then
if bI.chain~=nil then return OF.lang.t("Jump again - the capture goes on"),"good"end
local steps=G.view_steps(bI)if steps[1]~=nil and steps[1].cap~=nil then return OF.lang.t("Your move - you must capture"),"warn"end
return OF.lang.t("Your move"),"good"end
local g=t.seats[t.turn]if g==nil then return nil end
return OF.lang.fill(bI.pos.side==1 and"@ to move - Red"or"@ to move - Cream",TT().name_of(g)),"ink"end
function G.hints(t,i)
local n=TT().my_seat()
local aI=n~=nil and TT().selection(n)or nil
if t.turn~=i or t.state~="T"then return{{"Stick",OF.lang.t("Look")}}end
if aI~=nil and aI.ymenu then return{{"Y",OF.lang.t("Resign")},{"B",OF.lang.t("Back")}}end
local rows={{"Stick",OF.lang.t("Square")}}
local bJ=t.vw
local bb=(aI~=nil and aI.pick~=nil)or(bJ and bJ.chain~=nil)rows[#rows+1]={"A",bb and OF.lang.t("Move")or OF.lang.t("Pick")}if aI~=nil and aI.pick~=nil and not(bJ and bJ.chain)then rows[#rows+1]={"B",OF.lang.t("Back")}end
rows[#rows+1]={"Y",OF.lang.t("Resign")}return rows
end
function G.steps_from(ci,s)
local out,any={},false
for _,b0 in ipairs(G.view_steps(ci))do
if b0.from==s then out[b0.to]=b0 any=true end
end
return any and out or nil
end
local function U(c,bit)return OF.util.has_flag(c.buttonPressed or 0,bit)end
function G.input(n,t,i,c,dx,dy,N)
local vw=t.vw
if not vw or t.state~="T"then return end
local az=ad(vw,i)if az==nil then return end
if N.ver~=t.version then
if t.turn~=i or N.board~=t.pub then N.pick,N.ymenu=nil,nil end
N.ver,N.board=t.version,t.pub
end
N.cur=N.cur or(az==1 and O(2,2)or O(5,5))if dx~=0 or dy~=0 then
local f,r=T(N.cur)+dx*az,J(N.cur)+dy*az
N.cur=O(bf(0,min(7,f)),bf(0,min(7,r)))end
if t.turn~=i then return end
if vw.chain~=nil then N.pick=vw.chain.path[#vw.chain.path]end
if N.ymenu then
if U(c,Y_BUTTON or 0x0080)then
N.ymenu=nil
TT().move(n,t,"r")elseif U(c,B_BUTTON or 0x4000)or U(c,A_BUTTON or 0x8000)then
N.ymenu=nil
end
return
end
if U(c,Y_BUTTON or 0x0080)then N.ymenu=true return end
if U(c,B_BUTTON or 0x4000)and vw.chain==nil then N.pick=nil end
if not U(c,A_BUTTON or 0x8000)then return end
if N.pick~=nil then
local to=G.steps_from(vw,N.pick)if to~=nil and to[N.cur]~=nil then
local from=N.pick
if vw.chain==nil then N.pick=nil end
TT().move(n,t,"m",(from-1)+(N.cur-1)*64)return
end
if vw.chain~=nil then return end
if N.cur==N.pick then N.pick=nil return end
end
if vw.pos.b[N.cur]*az>0 and G.steps_from(vw,N.cur)~=nil then N.pick=N.cur end
end
local function aa(s)
local sq=OF.tablekit.BOARD_SQ*G.SCALE
return(T(s)-3.5)*sq,(3.5-J(s))*sq
end
G.sq_xz=aa
function G.board_yaw(n,cd)return OF.ttdraw.yaw_between(n,cd.red,cd.white)end
G.seen={}
local function am()return OF.util.optional("get_global_timer",0)or 0 end
local GEO={[ae]="of_tt_man_r_geo",[P]="of_tt_king_r_geo",[-ae]="of_tt_man_w_geo",[-P]="of_tt_king_w_geo"}
function G.props(n,t,D,cj)
local R=t.vw
if not R then return end
local TK=OF.tablekit
local yaw=G.board_yaw(n,R)
local k=TK.PIECE_MODEL_K*G.SCALE
local top=TK.BOARD_TOP*G.SCALE
local x,y,z=D.at(n,0,0,0,yaw)D.put(n,"board","of_tt_board8_geo",x,y,z,k,yaw)
local b=R.pos.b
local ah=R.chain~=nil and R.chain.path or R.last
local text=R.chain~=nil and("c"..table.concat(R.chain.path,"."))or("l"..R.lastText)
local aA=G.seen[n]if aA==nil or aA.text~=text then
G.seen[n]={text=text,at=aA==nil and-9999 or am()}aA=G.seen[n]end
local bN=am()-aA.at
local aj,aQ=nil,nil
if ah~=nil and#ah>=2 and bN<G.MOVE_FRAMES then aj,aQ=ah[#ah-1],ah[#ah]end
local me=TT().my_global()
local mine=TT().seat_of(t,me)
local bz=mine~=nil and ad(R,mine)or nil
local aV=bz~=nil and TT().selection(n)or nil
local aB=aV~=nil and t.state=="T"and t.turn==mine
for s=1,64 do
local p=b[s]if p~=0 then
local lx,lz=aa(s)
local ly=top
if s==aQ then
local fx,fz=aa(aj)
local jump=aE(J(aQ)-J(aj))>=2
lx,ly,lz=D.move(fx,top,fz,lx,top,lz,bN,G.MOVE_FRAMES,(jump and 9 or 3)*G.SCALE)end
if R.taken[s]then ly=ly+G.TAKEN_LIFT*G.SCALE end
if aB and aV.pick==s then ly=ly+G.LIFT*G.SCALE end
local px,py,pz=D.at(n,lx,ly,lz,yaw)D.put(n,"p"..s,GEO[p],px,py,pz,k,p>0 and yaw or(yaw+0x8000)%0x10000)end
end
if R.last~=nil and#R.last>=2 and R.chain==nil then
for w,s in ipairs({R.last[1],R.last[#R.last]})do
local ck,cl=aa(s)
local cm,py,cn=D.at(n,ck,top,cl,yaw)D.put(n,"last"..w,"of_tt_lastmove_geo",cm,py,cn,k,yaw)end
elseif R.chain~=nil then
local co,cq=aa(R.chain.path[1])
local cr,py,cs=D.at(n,co,top,cq,yaw)D.put(n,"last1","of_tt_lastmove_geo",cr,py,cs,k,yaw)end
if aV==nil or t.state~="T"or R.reason~=nil then return end
local ce=aV.cur or(bz==1 and O(2,2)or O(5,5))
local cx,cz=aa(ce)
local qx,qy,qz=D.at(n,cx,top+0.2*G.SCALE,cz,yaw)D.put(n,"cursor","of_tt_cursor_geo",qx,qy,qz,k*(aB and 1 or 0.85),yaw)if aB then
local pick=R.chain~=nil and R.chain.path[#R.chain.path]or aV.pick
if pick~=nil then
for to in pairs(G.steps_from(R,pick)or{})do
local ct,cu=aa(to)
local dx,dy,dz=D.at(n,ct,top-0.3*G.SCALE*0.7+0.1*G.SCALE,cu,yaw)D.put(n,"dot"..to,"of_tt_dot_geo",dx,dy,dz,k*1.7,yaw)end
else
local steps=G.view_steps(R)if steps[1]~=nil and steps[1].cap~=nil then
local done={}for _,st in ipairs(steps)do
if not done[st.from]then
done[st.from]=true
local cv,cy=aa(st.from)
local dx,dy,dz=D.at(n,cv,top-0.3*G.SCALE*2.2+0.1*G.SCALE,cy,yaw)D.put(n,"must"..st.from,"of_tt_dot_geo",dx,dy,dz,k*3.2,yaw)end
end
end
end
end
end
function G.camera(n,t,i,D)
local b1=t.vw
if not b1 then return nil end
local yaw=G.board_yaw(n,b1)
local aC=ad(b1,i)if aC==nil then
local c,s=TT().spot(n),TT().seat_spot(n,i)if c==nil or s==nil then return nil end
local a=yaw*math.pi/0x8000
aC=((s.x-c.x)*math.sin(a)+(s.z-c.z)*math.cos(a))>=0 and 1 or-1
end
local cA,py,cB=D.at(n,0,236,aC*168,yaw)
local cC,fy,cD=D.at(n,0,0,aC*14,yaw)return"checkers"..aC,cA,py,cB,cC,fy,cD
end
local ao={taken="Every piece taken",blocked="No move left",quiet="Draw - 40 moves each without a capture",repetition="Draw - the same position three times",resign="Resigned",forfeit="The other player left",material_count="Time is up - more pieces win",cap="Time is up - a draw",}G.END_WORDS=ao
function G.hud(n,t,i,H2,sw,sh,D)
local bd=t.vw
if not bd then return end
local y=floor(H2.MARGIN+60)if t.state=="G"or bd.reason~=nil then
local bA=OF.lang.t(ao[bd.reason or"cap"]or"Game over")
local w=H2.ink_width(bA,"body")+48
H2.plate(floor((sw-w)/2),y,w,38,{strip="gold"})H2.text_mid(bA,sw/2,y+19,"body","gold",255,"center")return
end
local a0=ad(bd,i)if a0==nil then return end
local cw=170
local x0=floor(sw/2-cw-6)for k2,s in ipairs({a0,-a0})do
local x=x0+(k2-1)*(cw+12)
local live=t.state=="T"and bd.pos.side==s
H2.plate(x,y,cw,40,{strip=live and"good"or nil,lit=live})D.disc(H2,x+20,y+20,10,s==1 and G.TONE[1]or G.TONE[2],255)
local a4,aR=count(bd,s)
local word=OF.lang.fill(a4==1 and"@ man"or"@ men",tostring(a4))if aR==1 then word=OF.lang.fill("@ + 1 king",tostring(a4))elseif aR>1 then word=OF.lang.fill("@ + @ kings",tostring(a4),tostring(aR))end
if k2==1 then word=OF.lang.fill("You: @",word)end
H2.text_mid(word,x+38,y+20,"body",live and"ink"or"ink2",255,"left")end
local bO=TT().selection(n)if bO~=nil and bO.ymenu and t.turn==i then
local bB=OF.lang.t("Y again: resign - B: back")
local w=H2.ink_width(bB,"body")+48
H2.plate(floor((sw-w)/2),y+50,w,38,{strip="warn"})H2.text_mid(bB,sw/2,y+69,"body","warn",255,"center")end
end
function G.hear(n,t,e)if e.kind=="k"then OF.ttdraw.play(n,"win")elseif e.kind=="j"then OF.ttdraw.play(n,"knock")end
end
G.DEF={key="checkers",name="Checkers",family="board",seats={2,2},order=11,thumb="checkers",blurb="English draughts - jumps are compulsory, the far row crowns a king",venues={palace=true,mode=true},moveSound="knock",setup=G.SETUP,clock={turn=G.CLOCK},rulesets={{key="classic",name="Classic",clock=G.CLOCK,sheet={"2 players, 12 men each on the dark squares. Red is drawn and starts.","Men step one square diagonally forward and capture forward.","Capturing is compulsory; a jump that can go on must go on.","The far row crowns a king (it ends the move); kings go all four ways.","No piece or no move left: you lose. 40 quiet moves each or 3 repeats: draw.","30 s a move - when it runs out, a move is made for you.",}},{key="flying",name="Flying kings",clock=G.CLOCK,sheet={"2 players, 12 men each on the dark squares. Red is drawn and starts.","Men step forward, but capture forward and backward.","Kings fly: any distance along a free diagonal, and capture from afar.","Capturing is compulsory; a jump that can go on must go on.","No piece or no move left: you lose. 40 quiet moves each or 3 repeats: draw.","30 s a move - when it runs out, a move is made for you.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,seat_tone=G.seat_tone,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
