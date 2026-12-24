OF=OF or{}
OF.tgplank=OF.tgplank or{}
local G=OF.tgplank
local function U()return OF.ttcore end
local function N()return OF.plankpanic end
local floor,aF,min,T,cc=math.floor,math.max,math.min,math.abs,math.sqrt
local function J(v,lo,hi)if v<lo then return lo elseif v>hi then return hi end return v end
G.S=1/8
G.STAND_R=150
G.FLOOR_DROP=52
G.SHIFTS=7
G.NUDGES=16
G.OFF_Q,G.SH_Q=620,1900
G.SEED_MOST=14776335
G.WAIT_REBUILD=180
G.ANIM=18
G.MOUSE_HOLDER="tgplank"
local KX=nil
function G.KX()if KX==nil and N()~=nil and type(N().scaled)=="function"then
KX=N().scaled(G.S)KX.STAND_R,KX.FLOOR_DROP=G.STAND_R,G.FLOOR_DROP
end
return KX
end
local a8="0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
local function e1(n)n=J(floor(n),0,61)return a8:sub(n+1,n+1)end
local function d1(c)local i=a8:find(c or"",1,true)return(c~=nil and#c==1 and i~=nil)and(i-1)or nil end
local function e2(n)n=J(floor(n),0,3843)return e1(floor(n/62))..e1(n%62)end
local function d2(s)if type(s)~="string"or#s~=2 then return nil end
local a,b=d1(s:sub(1,1)),d1(s:sub(2,2))if a==nil or b==nil then return nil end
return a*62+b
end
local function e4(n)return e2(floor(n/3844))..e2(n%3844)end
local function d4(s)if type(s)~="string"or#s~=4 then return nil end
local a,b=d2(s:sub(1,2)),d2(s:sub(3,4))if a==nil or b==nil then return nil end
return a*3844+b
end
G.e1,G.d1,G.e2,G.d2=e1,d1,e2,d2
local function S()return(G.KX()or{S=G.S}).S end
local function aj(v)return J(floor(v/S()+0.5),-G.OFF_Q,G.OFF_Q)end
local function aH(v)return J(floor(v/S()*4+0.5),-G.SH_Q,G.SH_Q)end
local function eo(v)return e2(aj(v)+G.OFF_Q)end
local function es(v)return e2(aH(v)+G.SH_Q)end
local function b_(s)local n=d2(s)return n~=nil and(n-G.OFF_Q)*S()or nil end
local function ds(s)local n=d2(s)return n~=nil and(n-G.SH_Q)/4*S()or nil end
G.w_off,G.w_sh=aj,aH
function G.fresh(seed,bI)
local de=N().fresh(seed,1,bI,G.KX())N().derive(de)return de
end
function G.copy(cx)
local C={n=cx.n,epoch=cx.epoch,ver=0,blocks={},shift={},K=cx.K,mover=-1,deadline=0,dice=0,fuse=0,gust=0,phase="p",fallAt=0}for id,b in pairs(cx.blocks)do
C.blocks[id]={id=b.id,L=b.L,s=b.s,off=b.off,col=b.col,thin=b.thin}end
for L,s in pairs(cx.shift)do C.shift[L]={x=s.x,z=s.z}end
N().derive(C)return C
end
function G.settle(b0)for _,b in pairs(b0.blocks)do b.off=aj(b.off)*S()end
local list={}for L,s in pairs(b0.shift)do
local x,z=aH(s.x)/4*S(),aH(s.z)/4*S()if x~=0 or z~=0 then list[#list+1]={L=L,x=x,z=z}end
end
table.sort(list,function(a,b)
local ma,mb=T(a.x)+T(a.z),T(b.x)+T(b.z)if ma~=mb then return ma>mb end
return a.L<b.L
end)b0.shift={}for k=1,min(G.SHIFTS,#list)do b0.shift[list[k].L]={x=list[k].x,z=list[k].z}end
b0.lv,b0.stableCache=nil,nil
N().derive(b0)return b0
end
function G.legal_list(c2)
local out={}for id=1,#c2.blocks do
local b=c2.blocks[id]if b~=nil and N().legal(c2,b,0)then out[#out+1]=b end
end
return out
end
local function now()return tonumber(OF.util.optional("get_global_timer",0))or 0 end
local function aw(cy)
local n=0
for _,s in ipairs(cy.order)do if not cy.out[s]then n=n+1 end end
return n
end
G.alive=aw
local function X(bn,from)
local at=1
for k,s in ipairs(bn.order)do if s==from then at=k end end
for step=1,#bn.order do
local s=bn.order[(at-1+step)%#bn.order+1]if not bn.out[s]then return s end
end
return from
end
G.next_seat=X
local function aD(c3)
local T0=U()
local ok,f=pcall(function()return T0.turn_clock(G.DEF,c3.rs)end)return(ok and type(f)=="number")and f or G.DEF.clock.turn
end
local function ab(bo,cd)bo.turn=cd
bo.nudges=0
bo.clock=nil
bo.turnEnds=now()+aD(bo)end
function G.host_new(gs,rs,order,b1)gs.rng=b1
gs.rs=rs or 1
gs.order={}for k,s in ipairs(order)do gs.order[k]=s end
gs.out,gs.outAt,gs.outN,gs.gone={},{},0,{}gs.seed=b1:int(0,G.SEED_MOST)gs.epoch=0
gs.T=G.fresh(gs.seed,gs.epoch)gs.moves,gs.phase,gs.last,gs.loser=0,"p",0,0
gs.fall,gs.lm=nil,nil
ab(gs,order[1])end
function G.parse(aa)if type(aa)~="string"then return nil end
local kind=aa:sub(1,1)
local id=d1(aa:sub(2,2))
local off,sx,sz=b_(aa:sub(3,4)),ds(aa:sub(5,6)),ds(aa:sub(7,8))if id==nil or off==nil or sx==nil or sz==nil then return nil end
local a={kind=kind,id=id,off=off,sx=sx,sz=sz}if kind=="p"then
if#aa~=12 then return nil end
a.L,a.s,a.fine=d1(aa:sub(9,9)),d1(aa:sub(10,10)),ds(aa:sub(11,12))if a.L==nil or a.s==nil or a.fine==nil then return nil end
elseif kind=="f"then
if#aa~=10 then return nil end
a.k,a.gone=d1(aa:sub(9,9))or 0,aa:sub(10,10)=="1"elseif kind=="n"then
if#aa~=8 then return nil end
else
return nil
end
return a
end
function G.ask_text(kind,id,off,c4,c5,L,s,ce,k,cf)
local a_=kind..e1(id)..eo(off)..es(c4)..es(c5)if kind=="p"then return a_..e1(L)..e1(s)..es(ce or 0)end
if kind=="f"then return a_..e1(k or 0)..(cf and"1"or"0")end
return a_
end
local function ag(ad,ax,cg)ad.fall=cg
ad.phase="f"ad.loser=ax
ad.ev={"f",ax,ad.epoch}if ad.rs==2 then
if not ad.out[ax]then
ad.out[ax]=true
ad.outN=ad.outN+1
ad.outAt[ax]=ad.outN
end
if aw(ad)<=1 then
ad.over=true
else
ad.roundOver=true
ad.wait=G.WAIT_REBUILD
ad.round=ad.epoch+1
end
else
ad.over=true
end
return true
end
G.topple=ag
function G.host_round(ay)ay.epoch=ay.epoch+1
ay.T=G.fresh(ay.seed,ay.epoch)ay.phase,ay.fall,ay.lm="p",nil,nil
ab(ay,X(ay,ay.loser))end
local function moved(aT,bp)aT.last=bp
aT.moves=aT.moves+1
if#G.legal_list(aT.T)==0 then
aT.over,aT.stuck=true,true
return
end
ab(aT,X(aT,bp))end
function G.host_ask(ae,am,cz)
local b2=N()if ae.over or ae.phase~="p"or am~=ae.turn then return false,"turn"end
local a=G.parse(cz)if a==nil then return false,"act"end
local bq=ae.T
local b=bq.blocks[a.id]if b==nil or b.L<=0 then return false,"plank"end
if not b2.legal(bq,b,0)then return false,"legal"end
local K=bq.K
local a9=200*K.S
a.sx,a.sz=J(a.sx,-a9,a9),J(a.sz,-a9,a9)if b2.along_x(b.L)then a.sz=0 else a.sx=0 end
local aI,ba,aG=b.L,b.s,b.off
if a.kind=="n"then
if ae.nudges>=G.NUDGES then return false,"nudges"end
ae.nudges=ae.nudges+1
b2.nudge(bq,a.id,a.off,a.sx,a.sz)G.settle(bq)ae.lm={kind="n",id=a.id,L=aI,s=ba,off=aG}ae.evVal=1
local stands=b2.stable(bq)if not stands then return ag(ae,am,{id=0,off=0,sx=0,sz=0,k=0,gone=false})end
ae.clock=aF(60,(ae.turnEnds or now())-now())return true
elseif a.kind=="f"then
local ch={id=a.id,off=a.off,sx=a.sx,sz=a.sz,k=a.k or 0,gone=a.gone}return ag(ae,am,ch)end
if T(a.off)<K.FREE-K.S then return false,"not out"end
local L,bJ=b2.free_slots(bq,a.id)
local ok=a.L==L
local aU=false
for _,s in ipairs(bJ)do if s==a.s then aU=true end end
if not ok or not aU then return false,"slot"end
local bi=b2.stable(bq,{id=a.id,off=a.off,gone=true,shift={L=aI+1,x=a.sx,z=a.sz}})if not bi then
return ag(ae,am,{id=a.id,off=a.off,sx=a.sx,sz=a.sz,k=0,gone=true})end
b2.place(bq,a.id,a.sx,a.sz,L,a.s,a.fine)G.settle(bq)ae.lm={kind="p",id=a.id,L=aI,s=ba,off=aG}ae.evVal=2
if not b2.stable(bq)then return ag(ae,am,{id=0,off=0,sx=0,sz=0,k=0,gone=false})end
moved(ae,am)return true
end
function G.pull(c_,id,ci,frames,every,P0)
local df=N()
local b=c_.blocks[id]
local me=P0 or{id=id,off=b.off,v=0,hand=b.off,shiftX=0,shiftZ=0}
local K=c_.K
local h=1/30
for f=1,frames do
for _=1,3 do df.push_step(c_,me,ci,h/3)end
local out=T(me.off)>=K.FREE
if out or f%(every or 1)==0 or f==frames then
local ok,_,k=df.stable(c_,{id=id,off=me.off,gone=out,shift={L=b.L+1,x=me.shiftX,z=me.shiftZ}})if not ok then return{fell=true,off=me.off,sx=me.shiftX,sz=me.shiftZ,frames=f,k=k or 0,gone=out}end
end
if out then return{out=true,off=me.off,sx=me.shiftX,sz=me.shiftZ,frames=f}end
end
return{out=false,off=me.off,sx=me.shiftX,sz=me.shiftZ,frames=frames}end
local function a0(dg,id,r)
local c6=N()
local L,bK=c6.free_slots(dg,id)
local best=nil
for _,s in ipairs(bK)do
local C=G.copy(dg)c6.place(C,id,r.sx,r.sz,L,s,0)
local ok,aV=c6.stable(C)if ok and(best==nil or aV>best.margin)then best={L=L,s=s,margin=aV}end
end
return best
end
function G.ai_move(cA,bj)
local c0=N()
local b3=cA.T
local K=b3.K
local list=G.legal_list(b3)if#list==0 then return nil end
local O={}for _,b in ipairs(list)do
local bb=c0.grip(b3,b)
local dir=b.off>0 and 1 or(b.off<0 and-1 or((b.id%2==0)and 1 or-1))
local br,bL=c0.stable(b3,{id=b.id,off=dir*K.FREE,gone=true})if br then
local score=bL-bb*12*K.S
if not bj then score=score+cA.rng:int(0,20)*K.S end
O[#O+1]={b=b,dir=dir,score=score,onTop=bb}end
end
local function order(x,y)if x.score~=y.score then return x.score>y.score end
return x.b.id<y.b.id
end
table.sort(O,order)for k=#O,9,-1 do O[k]=nil end
for _,c in ipairs(O)do
local bs,bM=c0.stable(b3,{id=c.b.id,off=c.dir*K.FREE*0.5})c.score=bs and min(c.score,bM-c.onTop*12*K.S)or-1e9
end
table.sort(O,order)for k=1,min(4,#O)do
local c=O[k]
local C=G.copy(b3)
local r=G.pull(C,c.b.id,c.dir,240,c.onTop>0 and 4 or 30)if r.out then
local bt=a0(b3,c.b.id,r)if bt~=nil then
return G.ask_text("p",c.b.id,r.off,r.sx,r.sz,bt.L,bt.s,0)end
end
end
local b=(O[1]~=nil and O[1].b)or list[1]
local dir=b.off>=0 and 1 or-1
local C=G.copy(b3)
local r=G.pull(C,b.id,dir,240,2)if r.out then
local L,bN=c0.free_slots(C,b.id)return G.ask_text("p",b.id,r.off,r.sx,r.sz,L,bN[1],0)end
return G.ask_text("f",b.id,r.off,r.sx,r.sz,nil,nil,nil,r.k or 0,r.gone)end
function G.host_standin(cj,ck)if cj.over or ck~=cj.turn then return nil end
return G.ai_move(cj,false)end
function G.host_auto(cl,cm)if cl.over or cm~=cl.turn then return nil end
return G.ai_move(cl,true)end
function G.host_leave(aq,ao)aq.gone[ao]=true
if not aq.out[ao]then
aq.out[ao]=true
aq.outN=aq.outN+1
aq.outAt[ao]=aq.outN
end
if aw(aq)<=1 then
aq.over=true
elseif aq.turn==ao then
ab(aq,X(aq,ao))end
end
function G.result(av)
local rows={}for _,s in ipairs(av.order)do
local score
if av.gone[s]then
score=-1
elseif av.rs==2 then
score=av.out[s]and(av.outAt[s]or 0)or(#av.order+1)elseif av.stuck then
score=1
elseif s==av.loser and av.phase=="f"then
score=0
elseif s==av.last or(aw(av)<=1 and not av.out[s])then
score=2
else
score=1
end
rows[#rows+1]={seat=s,score=score}end
return rows
end
function G.public(aE)
local cB=aE.T
local a1=0
for s in pairs(aE.out)do if s>=1 and s<=12 then a1=a1+2^(s-1)end end
local cn=e4(aE.seed)..e1(aE.epoch%62)..e2(a1)..e1(aE.loser or 0)..e1(aE.last or 0)..e2(aE.moves%3844)..(aE.phase=="f"and"f"or"p")
local blocks={}for id=1,#cB.blocks do
local b=cB.blocks[id]blocks[id]=e1(b.L)..e2((J(b.s,1,3)-1)*(2*G.OFF_Q+1)+aj(b.off)+G.OFF_Q)end
local ls={}for L in pairs(cB.shift)do ls[#ls+1]=L end
table.sort(ls)
local sh={}for _,L in ipairs(ls)do sh[#sh+1]=e1(L)..es(cB.shift[L].x)..es(cB.shift[L].z)end
local f=aE.fall
local co=f~=nil and(e1(f.id)..eo(f.off)..es(f.sx)..es(f.sz)..e1(f.k or 0)..(f.gone and"1"or"0"))or""
local m=aE.lm
local c7=m~=nil and(m.kind..e1(m.id)..e1(m.L)..e2((J(m.s,1,3)-1)*(2*G.OFF_Q+1)+aj(m.off)+G.OFF_Q))or""return cn.."|"..table.concat(blocks).."|"..table.concat(sh).."|"..co.."|"..c7
end
local function split(cC)
local f={}for part in string.gmatch((cC or"").."|","([^|]*)|")do f[#f+1]=part end
return f
end
function G.read(cD)
local c8=N()if c8==nil or G.KX()==nil then return nil end
local f=split(cD)if#f~=5 or#f[1]~=12 then return nil end
local h=f[1]
local seed,aJ,bu=d4(h:sub(1,4)),d1(h:sub(5,5)),d2(h:sub(6,7))if seed==nil or aJ==nil or bu==nil then return nil end
local vw={seed=seed,epoch=aJ,out={},loser=d1(h:sub(8,8))or 0,last=d1(h:sub(9,9))or 0,moves=d2(h:sub(10,11))or 0,phase=h:sub(12,12)}for s=1,12 do if floor(bu/2^(s-1))%2==1 then vw.out[s]=true end end
local cw=c8.fresh(seed,1,aJ,G.KX())if#f[2]~=3*#cw.blocks then return nil end
local aK=2*G.OFF_Q+1
for id=1,#cw.blocks do
local c=f[2]:sub(id*3-2,id*3)
local L,so=d1(c:sub(1,1)),d2(c:sub(2,3))if L==nil or so==nil then return nil end
local b=cw.blocks[id]b.L,b.s,b.off=L,floor(so/aK)+1,(so%aK-G.OFF_Q)*S()end
local cE=f[3]for k=1,floor(#cE/5)do
local c=cE:sub(k*5-4,k*5)
local L,x,z=d1(c:sub(1,1)),ds(c:sub(2,3)),ds(c:sub(4,5))if L~=nil and x~=nil and z~=nil then cw.shift[L]={x=x,z=z}end
end
c8.derive(cw)vw.T=cw
if#f[4]==9 then
local c=f[4]vw.fall={id=d1(c:sub(1,1))or 0,off=b_(c:sub(2,3))or 0,sx=ds(c:sub(4,5))or 0,sz=ds(c:sub(6,7))or 0,k=d1(c:sub(8,8))or 0,gone=c:sub(9,9)=="1"}end
if#f[5]==5 then
local c=f[5]
local so=d2(c:sub(4,5))or 0
vw.lm={kind=c:sub(1,1),id=d1(c:sub(2,2))or 0,L=d1(c:sub(3,3))or 0,s=floor(so/aK)+1,off=(so%aK-G.OFF_Q)*S()}end
return vw
end
G.cam=G.cam or{}G.falls=G.falls or{}G.anims=G.anims or{}G.mouse=G.mouse or{}
local function az(n,t)
local me=U().my_global()return me~=nil and U().seat_of(t,me)or nil
end
function G.lens(n,t,i)
local c=G.cam[n]if c==nil then
local yaw=0
local a2,a3=U().spot(n),i~=nil and U().seat_spot(n,i)or nil
if a2~=nil and a3~=nil then yaw=OF.tablekit.yaw_to(a3.x-a2.x,a3.z-a2.z)end
c={yaw=yaw,goal=yaw,pitch=0.42,dist=300}G.cam[n]=c
end
return c
end
local function ah(c,L)
local a=c.yaw*math.pi/0x8000
local v=N().along_x(L)and math.sin(a)or math.cos(a)return v>=0 and-1 or 1
end
local function bx(c9,L,c)
local list={}for _,b in ipairs(c9.lv[L]or{})do list[#list+1]=b end
local a=c.yaw*math.pi/0x8000
local rx,rz=math.cos(a),-math.sin(a)table.sort(list,function(p,q)
local px,_,pz=N().box_of(c9,p)
local qx,_,qz=N().box_of(c9,q)return px*rx+pz*rz<qx*rx+qz*rz
end)return list
end
local function aL(dh,L,bO,c)
local a=c.yaw*math.pi/0x8000
local cF,cG=math.cos(a),-math.sin(a)
local out={}for _,s in ipairs(bO)do out[#out+1]=s end
table.sort(out,function(p,q)
local da,_,z1=N().box_of(dh,{L=L,s=p,off=0,thin=0})
local x2,_,z2=N().box_of(dh,{L=L,s=q,off=0,thin=0})return da*cF+z1*cG<x2*cF+z2*cG
end)return out
end
local function ap(c,bit)return OF.util.has_flag(c.buttonPressed or 0,bit)end
local function aA(c,bit)return OF.util.has_flag(c.buttonDown or 0,bit)end
local function R(name)
local I=OF.input
return OF.util.asks(I,"mouse_pressed")and I.mouse_pressed(_G[name])or false
end
local function aM(name)
local I=OF.input
return OF.util.asks(I,"mouse_held")and I.mouse_held(_G[name])or false
end
local function cp(n,bz)
OF.ttdraw.play(n,"call")if bz~=nil and OF.util.asks(OF.notify,"show")then OF.notify.show(OF.lang.t(bz),"info",2)end
end
local function a4(cH,t,keep)
local me={ver=t.version,phase="pick",selL=keep and keep.selL or nil,sel=keep and keep.sel or nil,off=0,v=0,hand=0,shiftX=0,shiftZ=0,strain=0}cH.me=me
return me
end
local function aN(n,t,di,me,b4)me.was=me.phase=="push"and b4:sub(1,1)~="p"and"push"or"carry"me.phase,me.sentAt="sent",U().now()U().move(n,t,b4)end
function G.input(n,t,i,c,dx,dy,aB)
local cI=N()
local cq=t.vw
local L0=G.lens(n,t,i)if aA(c,L_CBUTTONS or 0x2)then L0.goal=(L0.goal+0x280)%0x10000 end
if aA(c,R_CBUTTONS or 0x1)then L0.goal=(L0.goal-0x280)%0x10000 end
if aA(c,U_CBUTTONS or 0x8)then L0.pitch=min(1.2,L0.pitch+0.02)end
if aA(c,D_CBUTTONS or 0x4)then L0.pitch=aF(0.08,L0.pitch-0.02)end
local bd=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
if bd~=0 then L0.dist=J(L0.dist-bd*18,170,460)end
if not cq or t.state~="T"or t.turn~=i or cq.phase~="p"then
aB.me=nil
return
end
local aY=cq.T
local K=aY.K
local me=aB.me
if me==nil or me.ver~=t.version then
me=a4(aB,t,me)if me.selL==nil then me.selL=aF(1,floor(aY.topFull*0.5))end
end
if me.phase=="sent"then
if U().now()-(me.sentAt or 0)>75 then me.phase="pick"end
return
end
if OF.util.asks(OF.input,"hold_mouse_frame")then OF.input.hold_mouse_frame(G.MOUSE_HOLDER)end
local M=G.mouse
local ak=M.x~=nil and(M.lastX==nil or T(M.x-M.lastX)+T(M.y-M.lastY)>2)M.lastX,M.lastY=M.x,M.y
local h=1/30
if me.phase=="pick"then
me.selL=J(me.selL or 1,1,aF(1,aY.top))if dy~=0 then me.selL=J(me.selL+dy,1,aF(1,aY.top))end
if ak and M.hover~=nil and aY.blocks[M.hover]~=nil then
me.sel,me.selL=M.hover,aY.blocks[M.hover].L
end
local row=bx(aY,me.selL,L0)if#row>0 then
local at=nil
for k,b in ipairs(row)do if b.id==me.sel then at=k end end
if at==nil then at=math.ceil(#row/2)end
if dx~=0 then at=J(at+dx,1,#row)end
me.sel=row[at].id
else
me.sel=nil
end
local aO=R("L_MOUSE_BUTTON")and M.hover~=nil
if aO then me.sel=M.hover end
if(ap(c,A_BUTTON or 0x8000)or aO)and me.sel~=nil then
local b=aY.blocks[me.sel]
local ok,why=cI.legal(aY,b,0)if ok then
me.id,me.phase=b.id,"push"me.off,me.v,me.hand,me.from,me.ramp=b.off,0,b.off,nil,0
me.shiftX,me.shiftZ,me.touched=0,0,false
me.drag=aO and{x=M.x,y=M.y,off=b.off}or nil
OF.ttdraw.play(n,"knock")else
cp(n,why)end
end
elseif me.phase=="push"then
local b=aY.blocks[me.id]
local a5=0
if me.drag~=nil and aM("L_MOUSE_BUTTON")and M.axis~=nil and M.x~=nil then
local bP=((M.x-me.drag.x)*M.axis[1]+(M.y-me.drag.y)*M.axis[2])/aF(0.05,M.axis[3])a5=J((me.drag.off+bP-me.hand)/(K.HAND_SPEED*h),-1,1)else
me.drag=nil
local aP=J((c.stickY or 0)/64,-1,1)if T(aP)<0.15 then aP=0 end
a5=aP*ah(L0,b.L)end
local F=0
for _=1,3 do _,F=cI.push_step(aY,me,a5,h/3)end
me.strain=min(1,T(F)/K.FMAX_MOST)me.sliding=me.v~=0
local ok,bA,k=cI.stable(aY,{id=me.id,off=me.off,shift={L=b.L+1,x=me.shiftX,z=me.shiftZ}})me.margin=bA
if not ok then
aN(n,t,aB,me,G.ask_text("f",me.id,me.off,me.shiftX,me.shiftZ,nil,nil,nil,k or 0,false))return
end
if me.sliding and U().now()%8==0 then OF.ttdraw.play(n,"card")end
if ap(c,B_BUTTON or 0x4000)or R("R_MOUSE_BUTTON")then
local moved=T(me.off-b.off)>=3*K.S or T(me.shiftX)+T(me.shiftZ)>=0.5*K.S
if moved then
aN(n,t,aB,me,G.ask_text("n",me.id,me.off,me.shiftX,me.shiftZ))else
me.phase,me.id,me.drag="pick",nil,nil
end
return
end
if T(me.off)>=K.FREE then
local L,aQ=cI.free_slots(aY,me.id)me.carryL,me.slots=L,aQ
me.slot=aQ[math.ceil(#aQ/2)]me.fine,me.phase,me.armed,me.carryAt,me.drag=0,"carry",false,U().now(),nil
OF.ttdraw.play(n,"knock")end
elseif me.phase=="carry"then
local b=aY.blocks[me.id]
local ok,bB,k=cI.stable(aY,{id=me.id,off=me.off,gone=true,shift={L=b.L+1,x=me.shiftX,z=me.shiftZ}})me.margin=bB
if not ok then
aN(n,t,aB,me,G.ask_text("f",me.id,me.off,me.shiftX,me.shiftZ,nil,nil,nil,k or 0,true))return
end
local order=aL(aY,me.carryL,me.slots or{1,2,3},L0)
local at=1
for k2,s in ipairs(order)do if s==me.slot then at=k2 end end
if dx~=0 then at=J(at+dx,1,#order)end
me.slot=order[at]if ak and M.slot~=nil then
for _,s in ipairs(order)do if s==M.slot then me.slot=s end end
end
local bf=J((c.stickY or 0)/64,-1,1)if T(bf)>0.2 then
me.fine=J(me.fine+bf*ah(L0,me.carryL)*90*K.S*h,-K.FINE,K.FINE)end
if not aA(c,A_BUTTON or 0x8000)and U().now()-(me.carryAt or 0)>=8 then me.armed=true end
local cJ=(me.armed and ap(c,A_BUTTON or 0x8000))or(R("L_MOUSE_BUTTON")and M.slot~=nil)if cJ or U().left(t)<=6 then
aN(n,t,aB,me,G.ask_text("p",me.id,me.off,me.shiftX,me.shiftZ,me.carryL,me.slot,me.fine))
OF.ttdraw.play(n,"knock")end
end
end
local function ai(col)return"of_pp_plank_"..(N().K.COLOURS[col]or"red").."_geo"end
local function a6(n,D)return D.at(n,0,0,0,0)end
local function bC(dm)return N().angles(dm)end
function G.pose(n,t)
local bQ=t.vw
if not bQ then return nil end
local i=az(n,t)
local b5=i~=nil and U().selection(n)or nil
local me=b5~=nil and b5.me or nil
if me~=nil and me.ver==t.version and t.turn==i and t.state=="T"and me.phase~="pick"and me.id~=nil then
local b=bQ.T.blocks[me.id]
local phase=me.phase=="sent"and(me.was or"push")or me.phase
return bQ.T,{id=me.id,off=me.off,phase=phase,slot=me.slot,fine=me.fine,carryL=me.carryL,strain=me.strain,shift={L=b.L+1,x=me.shiftX,z=me.shiftZ}},me
end
return bQ.T,nil,me
end
local function bk(n,t)
local dj=N()
local bR=t.vw
local key=bR.seed.."."..bR.epoch.."."..t.gid
local D=G.falls[n]if D~=nil and D.key==key then return D end
local f=bR.fall or{id=0,off=0,sx=0,sz=0,k=0}
local c1=bR.T
local ov=nil
if f.id>0 and c1.blocks[f.id]~=nil then
ov={id=f.id,off=f.off,gone=f.gone,shift={L=c1.blocks[f.id].L+1,x=f.sx,z=f.sz}}end
local _,_,k,edge,cK=dj.stable(c1,ov)D=dj.debris_start(c1,k or 0,edge,cK,ov)D.key=key
if ov~=nil and ov.gone then
for _,bD in ipairs(D.bodies)do if bD.id==f.id then bD.fixed=false end end
end
G.falls[n]=D
return D
end
function G.props(n,t,D,now)
local a7=N()
local cr=t.vw
if not cr or a7==nil then return end
local s=G.S
local fx,fy,fz=a6(n,D)
local aZ,P,me=G.pose(n,t)D.put(n,"shade","of_pp_shade_geo",fx,fy+0.15,fz,s,0)if cr.phase=="f"then
local F=bk(n,t)if F.frame<aZ.K.DEBRIS_FRAMES then
a7.clacks=0
a7.debris_frame(F)if(a7.clacks or 0)>0 and now%3==0 then D.play(n,"dice")end
end
for _,b in ipairs(F.bodies)do
local p,y,r=bC(b.R)D.put(n,"pk"..b.id,ai(b.col),fx+b.x,fy+b.y,fz+b.z,s,y,p,r)if not b.fixed then
D.put(n,"sh"..b.id,"of_pp_shade_geo",fx+b.x,fy+0.2,fz+b.z,s*0.4,y)end
end
return
end
G.falls[n]=nil
local A=G.anims[n]
local lm=cr.lm
if lm~=nil and lm.id>0 and(A==nil or A.version~=t.version)then
A={version=t.version,id=lm.id,at=now,kind=lm.kind}
local b=aZ.blocks[lm.id]if b~=nil then
local bS={L=lm.L,s=lm.s,off=lm.off,thin=b.thin,id=b.id}A.x,A.y,A.z=a7.box_of(aZ,bS)A.yaw=a7.along_x(lm.L)and 0 or 0x4000
end
G.anims[n]=A
end
local _,bE=a7.stable(aZ,P~=nil and{id=P.id,off=P.off,gone=P.phase~="push",shift=P.shift}or nil)
local cL=J(1-(bE or 99)/aZ.K.WOBBLE_SPAN,0,1)
local cs=(P~=nil and P.phase=="push"and(P.strain or 0)>0.5)and P.strain or 0
local amp=0.0012*cL+0.0010*cs
local cM,cN=amp*math.sin(now*0.55),amp*math.cos(now*0.43)for id=1,#aZ.blocks do
local b=aZ.blocks[id]
local bl=P~=nil and P.id==id and P.phase~="push"if b.L>0 and not bl then
local off=(P~=nil and P.id==id)and P.off or nil
local x,y,z=a7.box_of(aZ,b,off,P~=nil and P.shift or nil)
local yaw=a7.along_x(b.L)and 0 or 0x4000
if A~=nil and A.id==id and A.x~=nil and now-A.at<G.ANIM then
local k=(now-A.at)/G.ANIM
local ct=A.kind=="p"and math.sin(k*math.pi)*40*s or 0
x,y,z=A.x+(x-A.x)*k,A.y+(y-A.y)*k+ct,A.z+(z-A.z)*k
if A.kind=="p"and k<0.5 then yaw=A.yaw end
end
D.put(n,"pk"..id,ai(b.col),fx+x+cM*y,fy+y,fz+z+cN*y,s,yaw)end
end
if me~=nil and me.ver==t.version and t.state=="T"then
if me.phase=="pick"and me.sel~=nil and aZ.blocks[me.sel]~=nil then
local b=aZ.blocks[me.sel]
local x,y,z=a7.box_of(aZ,b)D.put(n,"glow","of_pp_glow_geo",fx+x,fy+y,fz+z,s,a7.along_x(b.L)and 0 or 0x4000)elseif P~=nil and P.phase=="push"then
local b=aZ.blocks[P.id]
local x,y,z=a7.box_of(aZ,b,P.off,P.shift)
local c=G.lens(n,t,nil)
local aW=-ah(c,b.L)
local bg=aZ.K.BL/2+4*s+(me.hand-me.off)*aW
local cu=a7.along_x(b.L)
local hx,hz=cu and x+aW*bg or x,cu and z or z+aW*bg
local yaw=cu and(aW>0 and 0x8000 or 0)or(aW>0 and 0x4000 or 0xC000)D.put(n,"hand","of_pp_hand_geo",fx+hx,fy+y,fz+hz,s,yaw)elseif P~=nil and P.phase=="carry"and me.carryL~=nil then
local b=aZ.blocks[P.id]
local bT={L=me.carryL,s=me.slot or 2,off=me.fine or 0,thin=b.thin,id=b.id}
local x,y,z=a7.box_of(aZ,bT)
local yaw=a7.along_x(me.carryL)and 0 or 0x4000
local cv=(60+8*math.sin(now*0.2))*s
D.put(n,"pk"..P.id,ai(b.col),fx+x,fy+y+cv,fz+z,s,yaw)D.put(n,"glow","of_pp_glow_geo",fx+x,fy+y,fz+z,s,yaw)end
end
end
function G.camera(n,t,i,D)
local cO=t.vw
if not cO then return nil end
local c=G.lens(n,t,i)
local d=(c.goal-c.yaw+0x8000)%0x10000-0x8000
c.yaw=(c.yaw+d*0.25)%0x10000
local cP=cO.T
local cQ,cR,cS=a6(n,D)
local aR=(cP.base[(cP.top or 0)+1]or 0)*0.5
local b6=U().selection(n)
local me=b6~=nil and b6.me or nil
if me~=nil and t.turn==i and me.selL~=nil and cP.base[me.selL]~=nil then
aR=aR*0.4+(cP.base[me.selL]+cP.K.BH*0.5)*0.6
end
local a=c.yaw*math.pi/0x8000
local cT=math.cos(c.pitch)
local db=cQ+math.sin(a)*cT*c.dist
local py=cR+aR+math.sin(c.pitch)*c.dist
local dc=cS+math.cos(a)*cT*c.dist
return"jenga",db,py,dc,cQ,cR+aR,cS
end
local function project(x,y,z)if type(djui_hud_world_pos_to_screen_pos)~="function"then return nil end
local out={x=0,y=0,z=0}
local ok,on=pcall(djui_hud_world_pos_to_screen_pos,{x=x,y=y,z=z},out)if not ok or not on then return nil end
return out.x,out.y
end
local function measure(n,t,i,D)
local cU=N()
local M=G.mouse
M.hover,M.slot,M.axis=nil,nil,nil
M.x,M.y=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil)),tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))
local b7=U().selection(n)
local me=b7~=nil and b7.me or nil
if M.x==nil or me==nil or t.turn~=i or t.state~="T"then return end
local bF=t.vw.T
local bU,bV,bW=a6(n,D)
local best,al=nil,26^2
if me.phase=="pick"then
for id=1,#bF.blocks do
local b=bF.blocks[id]if b.L>0 then
local x,y,z=cU.box_of(bF,b)for _,k in ipairs({0,-0.35,0.35})do
local cV=cU.along_x(b.L)
local cW,sy=project(bU+x+(cV and k*bF.K.BL or 0),bV+y,bW+z+(cV and 0 or k*bF.K.BL))if cW~=nil then
local d=(cW-M.x)^2+(sy-M.y)^2
if d<al then best,al=id,d end
end
end
end
end
M.hover=best
elseif me.phase=="push"and me.id~=nil then
local b=bF.blocks[me.id]
local x,y,z=cU.box_of(bF,b,me.off)
local cX=cU.along_x(b.L)
local x0,y0=project(bU+x,bV+y,bW+z)
local x1,y1=project(bU+x+(cX and bF.K.BL or 0),bV+y,bW+z+(cX and 0 or bF.K.BL))if x0~=nil and x1~=nil then
local bh=cc((x1-x0)^2+(y1-y0)^2)if bh>1 then M.axis={(x1-x0)/bh,(y1-y0)/bh,bh/bF.K.BL}end
end
elseif me.phase=="carry"and me.slots~=nil then
al=60^2
for _,s in ipairs(me.slots)do
local x,y,z=cU.box_of(bF,{L=me.carryL,s=s,off=0,thin=0})
local cY,dd=project(bU+x,bV+y,bW+z)if cY~=nil then
local d=(cY-M.x)^2+(dd-M.y)^2
if d<al then best,al=s,d end
end
end
M.slot=best
end
end
function G.hud(n,t,i,H2,sw,cZ,D)
local bX=t.vw
if not bX then return end
measure(n,t,i,D)
local dl=bX.T
local bG=OF.lang.fill("Level @ - @ moves",tostring(dl.top or 0),tostring(bX.moves or 0))
local w=H2.ink_width(bG,"body")+40
local x,y=floor((sw-w)/2),floor(H2.MARGIN+60)H2.plate(x,y,w,34,{})H2.text_mid(bG,sw/2,y+17,"body","ink",255,"center")
local b8=U().selection(n)
local me=b8~=nil and b8.me or nil
if me~=nil and t.turn==i and t.state=="T"and me.phase~="pick"and me.phase~="sent"then
local bw=260
local bH,by=floor((sw-bw)/2),y+44
H2.plate(bH-10,by-6,bw+20,50,{})
local aX=J(me.strain or 0,0,1)H2.rect(bH,by,bw,10,{60,60,70},220)H2.rect(bH,by,floor(bw*aX),10,{240,floor(220-160*aX),60},255)
local b9=J(1-(me.margin or 99)/dl.K.WOBBLE_SPAN,0,1)H2.rect(bH,by+18,bw,10,{60,60,70},220)H2.rect(bH,by+18,floor(bw*b9),10,{230,floor(200-170*b9),70},255)H2.text_mid(OF.lang.t("Strain / Wobble"),sw/2,by+38,"caption","ink2",255,"center")end
if t.rs==2 then
local aC={}for s in pairs(bX.out)do
local g=t.seats[s]if g~=nil then aC[#aC+1]=U().name_of(g)end
end
if#aC>0 then
table.sort(aC)
local line=OF.lang.fill("Out: @",table.concat(aC,", "))
local lw=H2.ink_width(line,"caption")+30
H2.plate(floor((sw-lw)/2),cZ-H2.MARGIN-300,lw,28,{})H2.text_mid(line,sw/2,cZ-H2.MARGIN-286,"caption","ink2",255,"center")end
end
end
function G.status(n,t,i)
local bY=t.vw
if not bY then return nil end
if bY.phase=="f"then
local g=t.seats[bY.loser]if g==nil then return nil end
return OF.lang.fill("@ toppled the tower!",U().name_of(g)),"bad"end
if t.state~="T"then return nil end
if bY.out[i]then return OF.lang.t("You are out - watch the tower"),"ink"end
if t.turn==i then
local ca=U().selection(n)
local me=ca~=nil and ca.me or nil
if me~=nil and me.phase=="push"then return OF.lang.t("Push or pull - let go to try another"),"good"end
if me~=nil and me.phase=="carry"then return OF.lang.t("Lay it on top"),"good"end
return OF.lang.t("Your turn - pick a plank"),"good"end
local g=t.seats[t.turn]if g==nil then return nil end
return OF.lang.fill("@ is pulling a plank",U().name_of(g)),"ink"end
function G.hints(t,i)if t.turn~=i or t.state~="T"then return{{"camera",OF.lang.t("Turn the view")}}end
local n=U().my_seat()
local cb=n~=nil and U().selection(n)or nil
local me=cb~=nil and cb.me or nil
local aS=OF.util.asks(OF.input,"mouse_driving")and OF.input.mouse_driving()
local rows={}if me~=nil and me.phase=="push"then
rows[#rows+1]={"move",OF.lang.t("Push / pull")}rows[#rows+1]={"B",OF.lang.t("Let go")}if aS then
rows[#rows+1]={"MouseL",OF.lang.t("Drag: push / pull")}rows[#rows+1]={"MouseR",OF.lang.t("Let go")}end
elseif me~=nil and me.phase=="carry"then
rows[#rows+1]={"move",OF.lang.t("Slot")}rows[#rows+1]={"A",OF.lang.t("Lay on top")}if aS then rows[#rows+1]={"MouseL",OF.lang.t("Lay on the slot")}end
else
rows[#rows+1]={"move",OF.lang.t("Level / plank")}rows[#rows+1]={"A",OF.lang.t("Grab")}if aS then rows[#rows+1]={"MouseL",OF.lang.t("Grab a plank")}end
end
rows[#rows+1]={"camera",OF.lang.t("Turn the view")}return rows
end
function G.seat_word(t,i)
local bZ=t.vw
if not bZ then return nil end
if bZ.out[i]then return OF.lang.t("Out")end
if bZ.last==i and bZ.moves>0 then return OF.lang.t("Last move")end
return nil
end
function G.hear(n,t,e)if e.kind=="f"then OF.ttdraw.play(n,"call")end
end
G.DEF={key="plankpanic",name="Plank Panic",family="board",seats={2,6},order=40,venues={palace=true,mode=true},moveSound="knock",thumb="plankpanic",blurb="pull a plank from the wobbly tower and lay it on top - topple it and you lose",clock={turn=1350},rulesets={{key="classic",name="Classic",clock=1350,sheet={"2-6 players, a tower of 18 levels of three planks.","Take one plank from below the highest full level and lay it on top, across the level under it.","Test planks: push one, and if it carries, let it go and try another - what you moved stays moved.","A plank that carries the levels above drags them along: the tower leans and can fall.","Whoever topples the tower loses; the last one who completed a move wins.","45 s a move - when it runs out, a careful move is made for you.","Pad: stick picks and pushes, A grabs and lays, B lets go, C turns the view.","Mouse: hover and click a plank, drag to push or pull, right click lets go.",}},{key="standing",name="Last standing",clock=1350,least=3,sheet={"3-6 players, the same tower and the same moves.","Whoever topples the tower is out, and the tower is built again.","The last player still in wins.","45 s a move - when it runs out, a careful move is made for you.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_round=G.host_round,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,status=G.status,hints=G.hints,seat_word=G.seat_word,hear=G.hear,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
