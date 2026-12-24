OF=OF or{}
OF.tgfleet=OF.tgfleet or{}
local G=OF.tgfleet
local function TT()return OF.ttcore end
local function TK()return OF.tablekit end
local floor,a4,min,dG,bU=math.floor,math.max,math.min,math.abs,math.sin
G.SCALE=1.2
G.GAP=9
G.MARGIN=10
G.PLACE_CLOCK=1800
G.SHOT_SHOW=24
G.SPLASH=40
G.HEX="0123456789abcdef"G.NAMES={["5"]="Carrier",["4"]="Battleship",["3a"]="Cruiser",["3b"]="Submarine",["2"]="Destroyer"}G.SHIP_GEO={["5"]="of_tt_ship_5_geo",["4"]="of_tt_ship_4_geo",["3a"]="of_tt_ship_3a_geo",["3b"]="of_tt_ship_3b_geo",["2"]="of_tt_ship_2_geo"}G.RULES={{n=10,kinds={"5","4","3a","3b","2"},again=false,apart=false},{n=8,kinds={"4","3a","3b","2","2"},again=false,apart=false},{n=10,kinds={"5","4","3a","3b","2"},again=true,apart=false},{n=10,kinds={"5","4","3a","3b","2"},again=false,apart=true},}
function G.rules(cM)return G.RULES[cM or 1]or G.RULES[1]end
local function aj(kind)return TK().FLEET_SHIP[kind]or 2 end
local function letter(v)return string.char(97+v)end
local function ae(ch)return(ch~=nil and ch~="")and(string.byte(ch)-97)or-1 end
local function aD(n,i,j)return j*n+i+1 end
G.idx=aD
function G.cells(n,kind,i,j,d)
local L=aj(kind)
local out={}for k=0,L-1 do
local ci,cj=i+(d=="h"and k or 0),j+(d=="v"and k or 0)if ci<0 or cj<0 or ci>=n or cj>=n then return nil end
out[#out+1]=aD(n,ci,cj)end
return out
end
function G.clash(cN,ships,a1)
local bH=G.rules(cN)
local s=ships[a1]if s==nil then return false,{}end
local mine=G.cells(bH.n,bH.kinds[a1],s.i,s.j,s.d)if mine==nil then return false,{}end
local taken={}for k,o in pairs(ships)do
if k~=a1 and o~=nil then
for _,c in ipairs(G.cells(bH.n,bH.kinds[k],o.i,o.j,o.d)or{})do taken[c]=true end
end
end
local a5={}for _,c in ipairs(mine)do
local cO,cP=(c-1)%bH.n,floor((c-1)/bH.n)
local bj=taken[c]==true
if not bj and bH.apart then
for di=-1,1 do
for dj=-1,1 do
local b3,b4=cO+di,cP+dj
if b3>=0 and b4>=0 and b3<bH.n and b4<bH.n and taken[aD(bH.n,b3,b4)]then bj=true end
end
end
end
if bj then a5[#a5+1]=c end
end
return#a5==0,a5
end
function G.encode(cQ,ships)
local dJ=G.rules(cQ)
local out={}for k=1,#dJ.kinds do
local s=ships[k]if s==nil then return nil end
out[k]=letter(s.i)..letter(s.j)..s.d
end
return table.concat(out)end
function G.decode(cR,code)
local dH=G.rules(cR)if type(code)~="string"or#code~=3*#dH.kinds then return nil end
local ships={}for k=1,#dH.kinds do
local i,j,d=ae(string.sub(code,3*k-2,3*k-2)),ae(string.sub(code,3*k-1,3*k-1)),string.sub(code,3*k,3*k)if d~="h"and d~="v"then return nil end
ships[k]={i=i,j=j,d=d}end
return ships
end
function G.legal(rs,ships)if ships==nil then return false end
for k=1,#G.rules(rs).kinds do
if ships[k]==nil or not G.clash(rs,ships,k)then return false end
end
return true
end
function G.random_fleet(ct,bk)
local cJ=G.rules(ct)for _=1,40 do
local ships,ok={},true
for k=1,#cJ.kinds do
local L=aj(cJ.kinds[k])
local aT=false
for _=1,200 do
local d=bk:int(1,2)==1 and"h"or"v"
local i=bk:int(0,cJ.n-(d=="h"and L or 1))
local j=bk:int(0,cJ.n-(d=="v"and L or 1))ships[k]={i=i,j=j,d=d}if G.clash(ct,ships,k)then aT=true break end
end
if not aT then ok=false break end
end
if ok then return ships end
end
return nil
end
local function other(b5,b6)return b6==b5.seat[1]and b5.seat[2]or b5.seat[1]end
local function ab(cu,bl)return bl==cu.seat[1]and 1 or(bl==cu.seat[2]and 2 or nil)end
function G.host_new(gs,cS,order,bV)gs.rng=bV
gs.rs=cS or 1
local dK=G.rules(gs.rs)gs.n=dK.n
local ay,aU=order[1],order[2]if bV:int(1,2)==1 then gs.seat={ay,aU}else gs.seat={aU,ay}end
gs.starter=ay
gs.fleet,gs.set,gs.prop,gs.shots={},{},{},{}for s=1,2 do gs.shots[s]={}gs.prop[s]=0 gs.set[s]=false end
gs.phase="p"gs.simul,gs.turn,gs.clock=true,0,G.PLACE_CLOCK
gs.last=nil
end
local function bW(bn,s,ships)
local cK=G.rules(bn.rs)
local out={}for k=1,#cK.kinds do
local sh=ships[k]out[k]={slot=k,kind=cK.kinds[k],i=sh.i,j=sh.j,d=sh.d,cells=G.cells(cK.n,cK.kinds[k],sh.i,sh.j,sh.d),hits=0,sunk=false}end
bn.fleet[s]=out
bn.plan=bn.plan or{}bn.plan[s]=ships
end
local function ad(aK)aK.phase="p"if not(aK.set[1]and aK.set[2])then return end
aK.phase="s"aK.simul,aK.clock=false,nil
aK.turn=aK.starter
aK.ev={"P",aK.starter,0}end
local function a2(ap)ap.missed={}for s=1,2 do
if not ap.set[s]then
local ships=(ap.plan~=nil and ap.plan[s]~=nil and G.legal(ap.rs,ap.plan[s]))and ap.plan[s]or G.random_fleet(ap.rs,ap.rng)bW(ap,s,ships)ap.set[s]=true
ap.missed[ap.seat[s]]=true
end
end
ad(ap)end
local function bI(am,aN,aa)
local s=ab(am,aN)if s==nil or am.phase~="s"then return false,"phase"end
local t=3-s
local n=am.n
aa=floor(tonumber(aa)or 0)if aa<1 or aa>n*n then return false,"cell"end
local aC=am.shots[t]if aC[aa]~=nil then return false,"shot"end
local N=nil
for _,cv in ipairs(am.fleet[t])do
for _,c in ipairs(cv.cells)do if c==aa then N=cv end end
end
local aV=1
if N==nil then
aC[aa]=1
else
aC[aa]=2
N.hits=N.hits+1
aV=2
if N.hits>=#N.cells then
N.sunk=true
for _,c in ipairs(N.cells)do aC[c]=3 end
aV=3
end
end
am.last={side=t,cell=aa,res=aV,slot=N~=nil and N.slot or 0}am.evVal=aa*10+aV
am.resolve=G.SHOT_SHOW
local aE=0
for _,cT in ipairs(am.fleet[t])do if not cT.sunk then aE=aE+1 end end
if aE==0 then
am.winner=aN
am.over=true
elseif aV==1 or not G.rules(am.rs).again then
am.turn=other(am,aN)else
am.turn=aN
end
return true
end
function G.host_ask(ai,aO,aW,x)if ai.phase=="p"then
if aO==0 and aW=="go"then
a2(ai)return true
end
local s=ab(ai,aO)if s==nil then return false,"seat"end
if ai.set[s]then return false,"set"end
if aW=="R"then
ai.plan=ai.plan or{}ai.plan[s]=G.random_fleet(ai.rs,ai.rng)ai.prop[s]=(ai.prop[s]+1)%10
return true
end
if string.sub(aW,1,1)=="F"then
local ships=G.decode(ai.rs,string.sub(aW,2))if not G.legal(ai.rs,ships)then return false,"fleet"end
bW(ai,s,ships)ai.set[s]=true
ai.ev={"f",aO,s}ad(ai)return true
end
return false,"act"end
if aW~="s"then return false,"act"end
return bI(ai,aO,x)end
function G.host_auto(ba,b7)if ba.phase=="p"then return"go"end
local s=ab(ba,b7)if s==nil then return nil end
local open={}for c=1,ba.n*ba.n do if ba.shots[3-s][c]==nil then open[#open+1]=c end end
if#open==0 then return nil end
return"s",open[ba.rng:int(1,#open)]end
function G.host_standin(aF,bo)
local s=ab(aF,bo)if s==nil then return nil end
if aF.phase=="p"then
if aF.set[s]then return nil end
local ships=G.random_fleet(aF.rs,aF.rng)return ships~=nil and("F"..G.encode(aF.rs,ships))or nil
end
local n,aP=aF.n,aF.shots[3-s]
local near={}for c=1,n*n do
if aP[c]==2 then
local cU,cV=(c-1)%n,floor((c-1)/n)for _,dd in ipairs({{1,0},{-1,0},{0,1},{0,-1}})do
local ni,nj=cU+dd[1],cV+dd[2]if ni>=0 and nj>=0 and ni<n and nj<n and aP[aD(n,ni,nj)]==nil then
near[#near+1]=aD(n,ni,nj)end
end
end
end
if#near>0 then return"s",near[aF.rng:int(1,#near)]end
local open={}for c=1,n*n do
local cW,cX=(c-1)%n,floor((c-1)/n)if aP[c]==nil and(cW+cX)%2==0 then open[#open+1]=c end
end
if#open>0 then return"s",open[aF.rng:int(1,#open)]end
return G.host_auto(aF,bo)end
function G.host_leave(bJ,bp)bJ.forfeit=bp
bJ.winner=other(bJ,bp)bJ.over=true
end
function G.result(b8)
local rows={}for s=1,2 do
local bq=b8.seat[s]
local aQ=0
for _,cY in ipairs(b8.fleet[3-s]or{})do if cY.sunk then aQ=aQ+1 end end
if bq==b8.forfeit then aQ=-1 end
rows[#rows+1]={seat=bq,score=aQ}end
return rows
end
function G.public(aq)
local n=aq.n
local cells={}for c=1,n*n do
local a,b=aq.shots[1][c]or 0,aq.shots[2][c]or 0
local v=a*4+b
cells[c]=string.sub(G.HEX,v+1,v+1)end
local aR={{},{}}for s=1,2 do
for _,br in ipairs(aq.fleet[s]or{})do
if br.sunk then aR[s][#aR[s]+1]=tostring(br.slot)..letter(br.i)..letter(br.j)..br.d end
end
end
local b9=aq.last~=nil and(aq.last.side.."."..aq.last.cell.."."..aq.last.res.."."..aq.last.slot)or""return table.concat({"F"..n,tostring(aq.seat[1]),tostring(aq.seat[2]),aq.phase..(aq.set[1]and"1"or"0")..(aq.set[2]and"1"or"0"),table.concat(cells),table.concat(aR[1]),table.concat(aR[2]),b9},"|")end
function G.private(bb,ca)
local s=ab(bb,ca)if s==nil then return nil end
local ships=(bb.plan~=nil)and bb.plan[s]or nil
local code=ships~=nil and G.encode(bb.rs,ships)or""return(bb.set[s]and"1"or"0")..tostring(bb.prop[s]or 0)..":"..(code or"")end
function G.read(cw,t)
local f={}for part in string.gmatch((cw or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<8 or string.sub(f[1],1,1)~="F"then return nil end
local n=tonumber(string.sub(f[1],2))or 0
if n<4 or n>10 or#f[5]~=n*n then return nil end
local bd={n=n,seat={tonumber(f[2])or 0,tonumber(f[3])or 0},phase=string.sub(f[4],1,1),set={string.sub(f[4],2,2)=="1",string.sub(f[4],3,3)=="1"},board={{},{}},sunk={{},{}},last=nil}for c=1,n*n do
local v=(string.find(G.HEX,string.sub(f[5],c,c),1,true)or 1)-1
bd.board[1][c],bd.board[2][c]=floor(v/4),v%4
end
local cZ=t~=nil and t.rs or 1
local dL=G.rules(cZ)for s=1,2 do
local code=f[5+s]for k=1,floor(#code/4)do
local bs=tonumber(string.sub(code,4*k-3,4*k-3))or 1
bd.sunk[s][#bd.sunk[s]+1]={slot=bs,kind=dL.kinds[bs]or"2",i=ae(string.sub(code,4*k-2,4*k-2)),j=ae(string.sub(code,4*k-1,4*k-1)),d=string.sub(code,4*k,4*k)}end
end
local ls,lc,lr,lk=string.match(f[8],"^(%d)%.(%d+)%.(%d)%.(%d)$")if ls~=nil then bd.last={side=tonumber(ls),cell=tonumber(lc),res=tonumber(lr),slot=tonumber(lk)}end
return bd
end
local function O(cb,i)if cb==nil or i==nil then return nil end
if i==cb.seat[1]then return 1 end
if i==cb.seat[2]then return 2 end
return nil
end
G.my_side=O
function G.mine(n,t)
local h=TT().my_private(n,t)
local bX,cc,code=string.match(h or"","^([01])(%d+):(%a*)$")if bX==nil then return nil end
return{set=bX=="1",prop=tonumber(cc)or 0,ships=code~=""and G.decode(t.rs,code)or nil}end
G.TONE={{214,64,52},{60,120,230}}
function G.seat_tone(t,i)
local s=O(t.vw or nil,i)return s~=nil and G.TONE[s]or nil
end
local function aG(c_,s,c0)return#G.rules(c0).kinds-#c_.sunk[s]end
function G.seat_word(t,i)
local bK=t.vw
local s=O(bK or nil,i)if s==nil then return nil end
if bK.phase=="p"then return bK.set[s]and OF.lang.t("Fleet set")or OF.lang.t("Setting the fleet")end
return OF.lang.fill("Ships afloat: @",tostring(aG(bK,s,t.rs)))end
function G.status(n,t,i)
local bf=t.vw
if not bf then return nil end
local s=O(bf,i)if bf.phase=="p"then
if s~=nil and not bf.set[s]then return OF.lang.t("Set your fleet - nobody sees it"),"good"end
return OF.lang.t("The fleets are being set"),"ink"end
if t.state=="R"and bf.last~=nil then
local L=bf.last
if L.res==3 then
local kind=G.rules(t.rs).kinds[L.slot]or"2"return OF.lang.fill("Sunk - the @",OF.lang.t(G.NAMES[kind]or"Ship")),"gold"end
return L.res==2 and OF.lang.t("Hit!")or OF.lang.t("Miss"),L.res==2 and"good"or"ink"end
if t.state~="T"then return nil end
if t.turn==i then return OF.lang.t("Your shot - pick a cell"),"good"end
local g=t.seats[t.turn]if g==nil then return nil end
return OF.lang.fill("@ to shoot",TT().name_of(g)),"ink"end
function G.hints(t,i)
local bL=t.vw
if not bL then return{}end
local s=O(bL,i)if s==nil then return{}end
if bL.phase=="p"and not bL.set[s]then
local bY=TT().selection(TT().my_seat()or 0)
local cz=bY~=nil and bY.ed or nil
if cz~=nil and cz.k>#G.rules(t.rs).kinds then
return{{"Z",OF.lang.t("Confirm fleet")},{"B",OF.lang.t("Take back")},{"Y",OF.lang.t("Random fleet")}}end
return{{"Stick",OF.lang.t("Move")},{"A",OF.lang.t("Turn")},{"Z",OF.lang.t("Set ship")},{"B",OF.lang.t("Take back")},{"Y",OF.lang.t("Random fleet")}}end
if t.turn~=i then return{}end
return{{"Stick",OF.lang.t("Aim")},{"A",OF.lang.t("Fire")}}end
local a6=Z_TRIG or 0x2000
local bM=Y_BUTTON or 0x0080
local a7=A_BUTTON or 0x8000
local bN=B_BUTTON or 0x4000
local function T(c,bit)return OF.util.has_flag(c.buttonPressed or 0,bit)end
local function bg(c1,a3)
local kind=c1.kinds[a3.k]if kind==nil then return end
local L=aj(kind)a3.ci=a4(0,min(c1.n-(a3.d=="h"and L or 1),a3.ci))a3.cj=a4(0,min(c1.n-(a3.d=="v"and L or 1),a3.cj))end
function G.editing(bh,dM)
local ships={}for k,s in pairs(bh.ships)do ships[k]=s end
if bh.k<=#dM.kinds then ships[bh.k]={i=bh.ci,j=bh.cj,d=bh.d}end
return ships
end
function G.input(n,t,i,c,dx,dy,ah)
local bt=t.vw
if t.state~="T"or not bt then return end
local s=O(bt,i)if s==nil then return end
local bu=G.rules(t.rs)if bt.phase=="p"then
if bt.set[s]then return end
local mine=G.mine(n,t)
local J=ah.ed
if J==nil or J.gid~=t.gid then
J={gid=t.gid,ships={},k=1,ci=floor(bu.n/2)-2,cj=floor(bu.n/2)-1,d="h",prop=0}ah.ed=J
end
if mine~=nil and mine.prop~=J.prop then
J.prop=mine.prop
if mine.ships~=nil then
J.ships,J.k,J.commit={},#bu.kinds+1,nil
for k,c2 in ipairs(mine.ships)do J.ships[k]=c2 end
end
J.wantProp=nil
end
if J.commit~=nil then
TT().move(n,t,J.commit)return
end
if J.wantProp~=nil then
TT().move(n,t,"R")end
if J.k<=#bu.kinds then
if dx~=0 then J.ci=J.ci+dx end
if dy~=0 then J.cj=J.cj-dy end
if T(c,a7)then J.d=J.d=="h"and"v"or"h"end
bg(bu,J)if T(c,a6)and G.clash(t.rs,G.editing(J,bu),J.k)then
J.ships[J.k]={i=J.ci,j=J.cj,d=J.d}J.k=J.k+1
OF.ttdraw.play(n,"knock")end
elseif T(c,a6)and G.legal(t.rs,J.ships)then
J.commit="F"..G.encode(t.rs,J.ships)TT().move(n,t,J.commit)return
end
if T(c,bN)and J.k>1 then
J.k=J.k-1
local back=J.ships[J.k]J.ships[J.k]=nil
if back~=nil then J.ci,J.cj,J.d=back.i,back.j,back.d end
end
if T(c,bM)and J.wantProp==nil then
J.wantProp=(J.prop+1)%10
TT().move(n,t,"R")end
return
end
if t.turn~=i then return end
ah.ti=ah.ti or floor(bu.n/2)ah.tj=ah.tj or floor(bu.n/2)if dx~=0 then ah.ti=a4(0,min(bu.n-1,ah.ti+dx))end
if dy~=0 then ah.tj=a4(0,min(bu.n-1,ah.tj-dy))end
local bw=aD(bu.n,ah.ti,ah.tj)if T(c,a7)and bt.board[3-s][bw]==0 then TT().move(n,t,"s",bw)end
end
local function aX(n,kind)if kind=="grid"then return n==8 and"of_tt_fleetgrid8_geo"or"of_tt_fleetgrid_geo"end
return n==8 and"of_tt_fleetscreen8_geo"or"of_tt_fleetscreen_geo"end
local function aY()return TK().FLEET_CELL*G.SCALE end
local function aZ(n)return(n*TK().FLEET_CELL+2*G.MARGIN)*G.SCALE/2 end
function G.frame(n,cd)
local yaw=OF.ttdraw.yaw_between(n,cd.seat[1],cd.seat[2])
local dN=aZ(cd.n)+G.GAP
return yaw,dN
end
local function ag(yaw,s)return(yaw+(s==2 and 0x8000 or 0))%0x10000 end
local function U(bZ,dO,i,j)
local C=aY()return(i-bZ/2+0.5)*C,dO+(j-bZ/2+0.5)*C
end
local function ak(b_,i,j)
local m=G.MARGIN
local W=b_*TK().FLEET_CELL+2*m
local H=W*0.8
local x=(i-b_/2+0.5)*TK().FLEET_CELL
local y=6+H-(m+(j+0.5)*TK().FLEET_CELL)/W*H
return x*G.SCALE,y*G.SCALE
end
G.SCREEN_FACE=1.2
local function aH(n,D,name,kind,ship,cA,dP,cB,k,ce,cf,n2)
local L=aj(kind)
local fi,fj,a_=ship.i,ship.j,0
if ship.d=="v"then fj,a_=ship.j+L-1,0x4000 end
local lx,lz=U(cA,dP,fi,fj)
local x,y,z=D.at(n,lx,TK().FLEET_TOP*G.SCALE+(ce or 0),lz,cB)G.count=G.count+1
D.put(n,name,G.SHIP_GEO[kind],x,y,z,k,(cB+a_)%0x10000,0,cf or 0)end
G.count,G.props_count=0,{}
function G.props(n,t,D,now)
local vw=t.vw
if not vw then return end
G.count=3
local cL=G.rules(t.rs)
local aB=vw.n
local yaw,b0=G.frame(n,vw)
local k=TK().PIECE_MODEL_K*G.SCALE
local top=TK().FLEET_TOP*G.SCALE
local me=TT().seat_of(t,TT().my_global())
local mine=O(vw,me)
local sx,sy,sz=D.at(n,0,0,0,yaw)D.put(n,"screen",aX(aB,"screen"),sx,sy,sz,k,yaw)
local e=t.ev
local a0=TT().event_age(n)
local X=(e.kind=="m"and e.val>0 and vw.last~=nil)and floor(e.val/10)or 0
for s=1,2 do
local ys=ag(yaw,s)
local gx,gy,gz=D.at(n,0,0,b0,ys)D.put(n,"grid"..s,aX(aB,"grid"),gx,gy,gz,k,ys)
local R=ag(yaw,3-s)
local av=(vw.last~=nil and vw.last.side==s and X>0 and a0<G.SHOT_SHOW)and X or 0
local aw={0,0}for j=0,aB-1 do
for i0=0,aB-1,5 do
aw[1],aw[2]=0,0
for b=0,min(4,aB-1-i0)do
local c=aD(aB,i0+b,j)
local v=vw.board[s][c]if v>0 and c~=av then
local kind=v==1 and 1 or 2
aw[kind]=aw[kind]+2^b
end
end
for kind=1,2 do
local bx=floor(aw[kind])if bx>0 then
local geo="of_tt_pegrow_"..(kind==1 and"m"or"h")..bx.."_geo"
local c3,c4=U(aB,b0,i0,j)
local px,py,pz=D.at(n,c3,top,c4,ys)G.count=G.count+1
D.put(n,"r"..s.."_"..j.."_"..i0 .."_"..kind,geo,px,py,pz,k,ys)if mine==3-s then
local qx,qy=ak(aB,i0,j)
local wx,wy,wz=D.at(n,qx,qy,G.SCREEN_FACE*G.SCALE,R)G.count=G.count+1
D.put(n,"q"..s.."_"..j.."_"..i0 .."_"..kind,geo,wx,wy,wz,k,R,0x4000)end
end
end
end
end
if av>0 then
local v=vw.board[s][av]
local i,j=(av-1)%aB,floor((av-1)/aB)
local geo=v==1 and"of_tt_peg_miss_geo"or"of_tt_peg_hit_geo"
local c5,c6=U(aB,b0,i,j)
local c7,py,c8=D.at(n,c5,D.fall(top+40,top,a0,G.SHOT_SHOW-4),c6,ys)G.count=G.count+1
D.put(n,"fresh"..s,geo,c7,py,c8,k,ys)if mine==3-s then
local c9,da=ak(aB,i,j)
local db,dc,de=D.at(n,c9,da,G.SCREEN_FACE*G.SCALE,R)G.count=G.count+1
D.put(n,"freshq"..s,geo,db,dc,de,k,R,0x4000)end
end
if vw.last~=nil and vw.last.side==s and X>0 and a0>=G.SHOT_SHOW-6 and a0<G.SHOT_SHOW+G.SPLASH then
local i,j=(X-1)%aB,floor((X-1)/aB)
local df,dg=U(aB,b0,i,j)
local cg=0.6+0.8*TK().clamp01((a0-G.SHOT_SHOW+6)/14)
local dh,py,dl=D.at(n,df,top,dg,ys)D.put(n,"splash"..s,"of_tt_splash_geo",dh,py,dl,k*cg,ys)end
local aI={}for _,bO in ipairs(vw.sunk[s])do
aI[bO.slot]=true
aH(n,D,"sunk"..s.."_"..bO.slot,bO.kind,bO,aB,b0,ys,k,-0.9*G.SCALE,0x0A00)end
if mine==s then
local bz=G.mine(n,t)
local b1=TT().selection(n)
local bP=b1~=nil and b1.ed or nil
local aL=vw.phase=="p"and not vw.set[s]and bP~=nil and bP.gid==t.gid
local ships=aL and G.editing(bP,cL)or(bz~=nil and bz.ships or nil)for ao,bQ in pairs(ships or{})do
if not aI[ao]and cL.kinds[ao]~=nil then
local hand=aL and ao==bP.k
local bA,bB=0,0
if hand then
local ok,cC=G.clash(t.rs,ships,ao)bA=(ok and 2.5 or 6)*G.SCALE+bU(now*0.15)*0.6
bB=ok and 0 or floor(bU(now*0.3)*0x500)
local bC=k*TK().FLEET_CELL/TK().BOARD_SQ
if ok then
for m,c in ipairs(G.cells(aB,cL.kinds[ao],bQ.i,bQ.j,bQ.d)or{})do
local dm,dn=U(aB,b0,(c-1)%aB,floor((c-1)/aB))
local dp,py,dq=D.at(n,dm,top+0.3,dn,ys)D.put(n,"fit"..m,"of_tt_lastmove_geo",dp,py,dq,bC,ys)end
else
for m,c in ipairs(cC)do
local dr,dt=U(aB,b0,(c-1)%aB,floor((c-1)/aB))
local du,py,dv=D.at(n,dr,top,dt,ys)D.put(n,"clash"..m,"of_tt_peg_hit_geo",du,py,dv,k,ys)end
end
end
aH(n,D,"own"..ao,cL.kinds[ao],bQ,aB,b0,ys,k,bA,bB)end
end
end
end
G.props_count[n]=G.count
local a8=mine~=nil and TT().selection(n)or nil
if a8~=nil and t.state=="T"and t.turn==me and vw.phase=="s"and a8.ti~=nil then
local cD=ag(yaw,mine)
local dw,dA=ak(aB,a8.ti,a8.tj)
local dB,dC,dD=D.at(n,dw,dA,(G.SCREEN_FACE+0.5)*G.SCALE,cD)D.put(n,"aim","of_tt_cursor_geo",dB,dC,dD,k*TK().FLEET_CELL/TK().BOARD_SQ*1.1,cD,0x4000)end
end
function G.camera(n,t,i,D)
local ck=t.vw
if not ck then return nil end
local s=O(ck,i)or 1
local yaw,dI=G.frame(n,ck)
local cE=ag(yaw,s)
local dE,py,dF=D.at(n,0,165*G.SCALE,dI+125*G.SCALE,cE)
local fx,fy,fz=D.at(n,0,22*G.SCALE,dI*0.25,cE)return"fleet"..s,dE,py,dF,fx,fy,fz
end
local bR,cl,b2,cm,cn={34,74,116},{236,240,246},{230,58,46},{120,24,20},{150,158,170}
local function a9(H2,x,y,P,cr,title,bi,cursor)
local w=cr*P
H2.plate(x-10,y-34,w+20,w+46,{})H2.text_mid(title,x,y-17,"caption","info",255,"left")H2.rect(x,y,w,w,bR,235)for c=1,cr*cr do
local i,j=(c-1)%cr,floor((c-1)/cr)
local cx,cy=x+i*P,y+j*P
local kind=bi(c)if kind=="ship"or kind=="shiphit"then H2.rect(cx+1,cy+1,P-2,P-2,cn,255)end
if kind=="sunk"then H2.rect(cx+1,cy+1,P-2,P-2,cm,255)end
if kind=="miss"then H2.rect(cx+P/2-2,cy+P/2-2,4,4,cl,255)end
if kind=="hit"or kind=="shiphit"or kind=="sunk"then
H2.rect(cx+P/2-3,cy+P/2-3,6,6,b2,255)end
if kind=="clash"then H2.rect(cx+1,cy+1,P-2,P-2,b2,200)end
if kind=="hand"then H2.rect(cx+1,cy+1,P-2,P-2,{150,220,160},230)end
end
for g=0,cr do
H2.rect(x+g*P,y,1,w,{120,170,210},120)H2.rect(x,y+g*P,w,1,{120,170,210},120)end
if cursor~=nil then
local i,j=cursor[1],cursor[2]
local bS,bT=x+i*P,y+j*P
H2.rect(bS-1,bT-1,P+2,2,"gold",255)H2.rect(bS-1,bT+P-1,P+2,2,"gold",255)H2.rect(bS-1,bT-1,2,P+2,"gold",255)H2.rect(bS+P-1,bT-1,2,P+2,"gold",255)end
end
function G.hud(n,t,i,az,sw,bD,D)
local aJ=t.vw
local s=O(aJ or nil,i)if not aJ or s==nil then return end
local co=G.rules(t.rs)
local cF=aJ.n
local bE=OF.lang.t(s==1 and"You are the Red fleet"or"You are the Blue fleet")
local w=az.ink_width(bE,"body")+70
local x,y=floor((sw-w)/2),floor(az.MARGIN+60)az.plate(x,y,w,38,{})D.disc(az,x+24,y+19,11,G.TONE[s],255)az.text_mid(bE,x+46,y+19,"body","ink",255,"left")
local cs=floor(min(20,(bD*0.36)/cF))
local cG=floor(sw-az.MARGIN-cF*cs-14)
local bF=G.mine(n,t)
local aM=TT().selection(n)
local ed=aM~=nil and aM.ed or nil
local al=aJ.phase=="p"and not aJ.set[s]and ed~=nil and ed.gid==t.gid
local ships=al and G.editing(ed,co)or(bF~=nil and bF.ships or nil)
local own,aA,ax={},{},{}for bG,cp in pairs(ships or{})do
for _,c in ipairs(G.cells(cF,co.kinds[bG]or"2",cp.i,cp.j,cp.d)or{})do
own[c]=true
if al and bG==ed.k then aA[c]=true end
end
end
if al and ed.k<=#co.kinds then
local ok,cH=G.clash(t.rs,ships,ed.k)if not ok then for _,c in ipairs(cH)do ax[c]=true end end
end
local cq=floor(bD*0.56)if aJ.phase=="s"then
local cursor=(t.turn==i and aM~=nil and aM.ti~=nil)and{aM.ti,aM.tj}or nil
a9(az,cG,floor(bD*0.16),cs,cF,OF.lang.t("Target"),function(c)
local v=aJ.board[3-s][c]return v==1 and"miss"or(v==2 and"hit"or(v==3 and"sunk"or nil))end,cursor)end
a9(az,cG,cq,cs,cF,OF.lang.t("Your waters"),function(c)
local v=aJ.board[s][c]if ax[c]then return"clash"end
if aA[c]then return"hand"end
if v==3 then return"sunk"end
if v==2 then return own[c]and"shiphit"or"hit"end
if v==1 then return"miss"end
return own[c]and"ship"or nil
end,nil)
local line,aS=nil,"ink"if al then
if ed.k<=#co.kinds then
local ok=G.clash(t.rs,ships,ed.k)
local name=OF.lang.t(G.NAMES[co.kinds[ed.k]]or"Ship")if ok then
line=OF.lang.fill("Set your @ - @ cells long",name,tostring(aj(co.kinds[ed.k])))else
line,aS=co.apart and OF.lang.t("It clashes - ships may not touch")or OF.lang.t("It clashes - move it"),"bad"end
else
line,aS=OF.lang.t("Every ship is set - Z confirms"),"good"end
elseif aJ.phase=="p"then
line,aS=OF.lang.t("Fleet set - waiting for the other side"),"ink2"else
line=OF.lang.fill("Enemy ships afloat: @ - yours: @",tostring(aG(aJ,3-s,t.rs)),tostring(aG(aJ,s,t.rs)))end
if line~=nil then
local lw=az.ink_width(line,"body")+40
az.plate(floor((sw-lw)/2),floor(bD-az.MARGIN-110),lw,36,{})az.text_mid(line,sw/2,floor(bD-az.MARGIN-92),"body",aS,255,"center")end
end
function G.hear(n,t,e)if e.kind~="m"then return end
local cI=e.val%10
if cI==3 then OF.ttdraw.play(n,"win")end
end
G.DEF={key="fleet",name="Fleet Hunt",family="board",seats={2,2},venues={palace=true,mode=true},moveSound="move",blurb="set your fleet in secret, then hunt the other one shot by shot",clock={turn=600},rulesets={{key="classic",name="Classic",clock=600,sheet={"2 players, a 10 x 10 grid each, a screen between them.","Set five ships in secret: 5, 4, 3, 3 and 2 cells long.","Ships may touch but never overlap. 60 s to set them.","Take turns: one shot a turn - miss, hit or sunk is called out.","Sink the whole other fleet first to win.","20 s a shot - when it runs out, a random cell is shot.",}},{key="quick",name="Quick",clock=600,sheet={"2 players, an 8 x 8 grid each.","Five ships: 4, 3, 3, 2 and 2 cells long.","Take turns, one shot a turn; sink them all to win.","20 s a shot - when it runs out, a random cell is shot.",}},{key="variant",name="Variant - a hit shoots again",clock=600,sheet={"Classic, with one change: a hit gives you another shot.","A miss passes the turn.","Sink the whole other fleet first to win.",}},{key="apart",name="Apart - no touching",clock=600,sheet={"Classic, but no two ships may touch - not even at a corner.","Every hit tells you more about the water round it.","Sink the whole other fleet first to win.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,public=G.public,private=G.private,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,seat_tone=G.seat_tone,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
