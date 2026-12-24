OF=OF or{}
OF.plankpanic=OF.plankpanic or{}
local G=OF.plankpanic
local aN,T,ad,min,floor=math.sqrt,math.abs,math.max,math.min,math.floor
local function N(v,fG,fH)if v<fG then return fG elseif v>fH then return fH end return v end
local K={}
G.K=K
K.KEY="plankpanic"
K.ROLE="stacking"
K.OUT="out of the stack"
K.BL,K.BW,K.BH=300,100,60
K.LEVELS=18
K.PLANKS=K.LEVELS*3
K.THIN_MAX=1.2
K.STIFF=250
K.TOUCH=4
K.MU_S,K.MU_K=0.42,0.30
K.FMAX=2.6
K.FMAX_MOST,K.RAMP_FRAMES=16.0,45
K.GENTLE,K.FULL=0.6,0.85
K.SHOVE_FROM,K.SHOVE=3.0,14
K.TILT_GAIN=1.5
K.SPRING=0.05
K.G_EFF=900
K.HAND_SPEED=240
K.RELIEF=160
K.CREEP=0.05
K.FREE=300
K.FINE=50
K.EPS=0.5
K.GUST_MARGIN=12
K.GUST_FRAMES=90
K.WOBBLE_SPAN=45
K.STAND_TOP=110
K.TABLE_HALF,K.TABLE_SLAB,K.LEG=280,34,56
K.TABLE_GAP=1250
K.STAND_R,K.FLOOR_DROP=280,110
K.TABLE_LOOK,K.LEG_LOOK="blkbeamoak","blkbeamdark"
K.AR_KEY="ofM_PpAr"
K.MAPS={"the_plate"}
K.SEAT_R=470
K.MAX_TOWERS=4
K.PER_TOWER=4
K.TURN={short=20,mid=30,long=45}
K.FALL_FRAMES=150
K.HOST_GRACE=90
K.FUSE_MIN,K.FUSE_MAX=35,75
K.PTS_MOVE,K.PTS_LAST,K.PTS_DEEP,K.PTS_DIE=1,2,3,1
K.PTS_FALL,K.PTS_LATE,K.PTS_FUSE=-5,-2,-3
K.DEEP=6
K.COLOURS={"red","blue","green","gold"}
K.COLOUR_RGB={{222,70,62},{70,120,230},{70,184,96},{240,196,60}}
K.JOKER=5
K.STREAM_EVERY=3
K.SEAT_KEY="ofM_PpSeat"
K.AT_KEY="ofM_PpAt"
K.GOT_KEY="ofM_PpGot"
K.TOK_KEY="ofM_PpTok"
K.T_KEYS={"ofM_PpT1","ofM_PpT2","ofM_PpT3","ofM_PpT4"}
K.B_KEYS={"ofM_PpB1","ofM_PpB2","ofM_PpB3","ofM_PpB4"}
K.PACKET_STREAM,K.PACKET_MOVE,K.PACKET_GUST="ppS","ppM","ppG"
K.CAM_DIST,K.CAM_PITCH=1550,0.34
K.CAM_KEY="plankpanic"
K.CAM_SPEEDS={0.3,0.3,0.8,0.3}
K.SLOW,K.SLOW_FRAMES=0.33,60
K.DEBRIS_FRAMES=150
K.SETTLE=105
K.G_DEBRIS=1600
K.S=1
G.LENGTHS={"BL","BW","BH","THIN_MAX","TOUCH","SHOVE","HAND_SPEED","G_EFF","RELIEF","FREE","FINE","EPS",
"GUST_MARGIN","WOBBLE_SPAN","STAND_TOP","TABLE_HALF","TABLE_SLAB","LEG","TABLE_GAP","STAND_R",
"FLOOR_DROP","SEAT_R","CAM_DIST","G_DEBRIS"}
G.PER_LENGTH={"STIFF","SPRING"}
function G.scaled(s)
local out={}
for k,v in pairs(K)do out[k]=v end
for _,k in ipairs(G.LENGTHS)do out[k]=K[k]*s end
for _,k in ipairs(G.PER_LENGTH)do out[k]=K[k]/s end
out.S=K.S*s
return out
end
local function KT(hM)return(hM~=nil and hM.K)or K end
G.KT=KT
local cA="0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
local function bf(n)n=N(floor(n),0,61)return cA:sub(n+1,n+1)end
local function bg(c)local i=cA:find(c,1,true)return i~=nil and(i-1)or nil end
G.enc1,G.dec1=bf,bg
local function J()return OF.util.optional("get_global_timer",0)or 0 end
function G.frames()return floor((OF.gamemodes.since_start()or 0)*30)end
local function R()
local fI=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
return fI~=nil and fI.globalIndex or nil
end
local function ec(seed)
local s=(floor(seed)%2147483646)+1
return function()
s=(s*16807)%2147483647
return s/2147483647
end
end
G.rng=ec
function G.looks(seed,t,dP,gQ)
local K=gQ or K
local r=ec(seed+t*7919+dP*104729)
local out={}
for id=1,K.PLANKS do
local col=1+floor(r()*4)
out[id]={col=min(4,col),thin=r()*K.THIN_MAX}
end
return out
end
function G.fresh(seed,t,cB,KX)
local looks=G.looks(seed,t,cB,KX)
local K=KX or K
local hN={n=t,epoch=cB,ver=0,blocks={},shift={},mover=-1,deadline=0,dice=0,
fuse=0,gust=0,phase="p",fallAt=0,fall=nil,K=KX}
for id=1,K.PLANKS do
hN.blocks[id]={id=id,L=floor((id-1)/3)+1,s=(id-1)%3+1,off=0,
col=looks[id].col,thin=looks[id].thin}
end
return hN
end
local function P(L)return L%2==1 end
G.along_x=P
function G.derive(c_)
local K=KT(c_)
local lv={}
local top=0
for _,b in pairs(c_.blocks)do
if b.L>0 then
lv[b.L]=lv[b.L]or{}
table.insert(lv[b.L],b)
if b.L>top then top=b.L end
end
end
for L=1,top do
lv[L]=lv[L]or{}
table.sort(lv[L],function(a,c)return a.s<c.s end)
end
local base={[1]=0}
local cC={}
for L=1,top do
local aI=nil
for _,b in ipairs(lv[L])do
local h=(base[L]or 0)+K.BH-b.thin
if aI==nil or h>aI then aI=h end
end
base[L+1]=aI or base[L]
end
local a8={}
local count=0
for L=top,1,-1 do
a8[L]=count
count=count+#lv[L]
end
local bC=0
for L=1,top do if#lv[L]==3 then bC=L end end
local co={}
for L=1,top do
local _,dQ=G.carry_shares(lv[L],a8[L],0,K)
co[L]=-(dQ or 0)/K.BW*K.TILT_GAIN
end
local c9={}
for M=1,top+1 do
local lx,lz=0,0
local my=(base[M]or 0)+K.BH/2
for L=1,min(M-1,top)do
local d=co[L]*(my-(base[L+1]or 0))
if P(L)then lz=lz+d else lx=lx+d end
end
c9[M]={x=lx,z=lz}
end
c_.lv,c_.base,c_.tight,c_.above,c_.top,c_.topFull=lv,base,cC,a8,top,bC
c_.tilt,c_.lean=co,c9
local mx,mz,m=0,0,0
for L=top,1,-1 do
local xc=0
if m>0 then
local gR,gS=G.shift_at(c_,L)
if P(L)then xc=(mz/m-gS)/K.BW else xc=(mx/m-gR)/K.BW end
end
cC[L]=G.carry_shares(lv[L],a8[L],xc,K)
for _,b in ipairs(lv[L])do
local x,_,z=G.box_of(c_,b)
mx,mz,m=mx+x,mz+z,m+1
end
end
return c_
end
function G.carry_shares(planks,W,ev,gT)
local K=gT or K
local out={}
local n=#planks
if n==0 then return out,0 end
if n==1 then
out[planks[1].id]=1
return out,0
end
W=ad(0.05,W or 1)
local kx=W/K.STIFF
local xs,hs={},{}
local lo,hi=9,-9
for i,b in ipairs(planks)do
xs[i],hs[i]=b.s-2,K.BH-b.thin
lo,hi=min(lo,xs[i]),ad(hi,xs[i])
end
ev=N(ev or 0,lo,hi)
local best,aY,dR,cD=nil,nil,0,0
local function try(da)
local m=#da
local sx,cE,ew,db=0,0,0,0
for _,i in ipairs(da)do
sx,cE,ew,db=sx+xs[i],cE+xs[i]*xs[i],ew+hs[i],db+hs[i]*xs[i]
end
local dc=m*cE-sx*sx
if T(dc)<1e-9 then return end
local r1,r2=ew-kx,db-kx*ev
local a=(r1*cE-r2*sx)/dc
local fJ=(m*r2-sx*r1)/dc
local bD=0
local f={}
for i=1,n do
local aP=hs[i]-(a+fJ*xs[i])
local cF=false
for _,j in ipairs(da)do if j==i then cF=true end end
if cF then
if aP<0 then bD=bD-aP end
f[i]=ad(0,aP)
else
if aP>0 then bD=bD+aP end
f[i]=0
end
end
if aY==nil or bD<aY-1e-9*K.S then best,aY,dR,cD=f,bD,a,fJ end
end
if n==3 then try({1,2,3})end
for i=1,n do
for j=i+1,n do try({i,j})end
end
local cG=0
for i=1,n do cG=cG+(best~=nil and best[i]or 0)end
for i,b in ipairs(planks)do
local w=(best~=nil and cG>0)and best[i]/cG or 1/n
if w>1e-4 then out[b.id]=w end
end
return out,cD
end
function G.fall_pose(hS)
local f=hS.fall or{}
if f.id==nil or f.id<=0 then return nil end
return{id=f.id,off=f.off}
end
function G.shift_at(gU,L,a9)
local ln=gU.lean~=nil and gU.lean[L]or nil
local dd,sz=ln~=nil and ln.x or 0,ln~=nil and ln.z or 0
for l=1,L do
local s=gU.shift[l]
if s~=nil then dd,sz=dd+s.x,sz+s.z end
if a9~=nil and a9.L==l then dd,sz=dd+a9.x,sz+a9.z end
end
return dd,sz
end
function G.box_of(gV,b,off,dS)
local K=KT(gV)
local fK,fL=G.shift_at(gV,b.L,dS)
local o=off or b.off
local y=(gV.base[b.L]or 0)+(K.BH-b.thin)/2
local across=(b.s-2)*K.BW
if P(b.L)then
return o+fK,y,across+fL,K.BL/2,K.BW/2
end
return across+fK,y,o+fL,K.BW/2,K.BL/2
end
local function ex(bE)
if#bE<3 then return bE end
table.sort(bE,function(a,b)return a[1]<b[1]or(a[1]==b[1]and a[2]<b[2])end)
local function cross(o,a,b)return(a[1]-o[1])*(b[2]-o[2])-(a[2]-o[2])*(b[1]-o[1])end
local lower,ag={},{}
for _,p in ipairs(bE)do
while#lower>=2 and cross(lower[#lower-1],lower[#lower],p)<=0 do table.remove(lower)end
lower[#lower+1]=p
end
for i=#bE,1,-1 do
local p=bE[i]
while#ag>=2 and cross(ag[#ag-1],ag[#ag],p)<=0 do table.remove(ag)end
ag[#ag+1]=p
end
table.remove(lower)
table.remove(ag)
for _,p in ipairs(ag)do lower[#lower+1]=p end
return lower
end
G.hull=ex
local function inside(bh,x,z)
if#bh<3 then
return-1e9,nil
end
local best,edge=1e9,nil
for i=1,#bh do
local a,b=bh[i],bh[i%#bh+1]
local ey,ez=b[1]-a[1],b[2]-a[2]
local ed=aN(ey*ey+ez*ez)
if ed>1e-6 then
local d=(ey*(z-a[2])-ez*(x-a[1]))/ed
if d<best then best,edge=d,{a[1],a[2],b[1],b[2]}end
end
end
return best,edge
end
G.inside=inside
function G.stable(ee,bK,need)
need=need or 0
if ee.lv==nil then G.derive(ee)end
local hand=bK~=nil and bK.id or nil
local az=bK~=nil and bK.shift or nil
local S=KT(ee).S
local key=string.format("%.0f|%s|%.0f|%.0f|%.0f|%.0f|%.0f",hand or 0,(bK~=nil and bK.gone)and"g"or"",
bK~=nil and floor((bK.off or 0)/S*4)or 0,
az~=nil and az.L or 0,az~=nil and floor(az.x/S*4)or 0,
az~=nil and floor(az.z/S*4)or 0,floor(need/S))
local c=ee.stableCache
if c~=nil and c.key==key and c.lv==ee.lv then
return c[1],c[2],c[3],c[4],c[5]
end
local fM,fN,r3,r4,r5=G.stable_now(ee,hand,bK,az,need)
ee.stableCache={key=key,lv=ee.lv,fM,fN,r3,r4,r5}
return fM,fN,r3,r4,r5
end
local aQ,aR={},{}
local function a4(px,pz,n,gW,gX)
if n<3 then return-1e9,nil end
local start=1
for i=2,n do
if px[i]<px[start]or(px[i]==px[start]and pz[i]<pz[start])then start=i end
end
local h=0
local p=start
repeat
h=h+1
aQ[h],aR[h]=px[p],pz[p]
local q=(p%n)+1
for r=1,n do
local fO=(px[q]-px[p])*(pz[r]-pz[p])-(pz[q]-pz[p])*(px[r]-px[p])
if fO<0 or(fO==0 and(px[r]-px[p])^2+(pz[r]-pz[p])^2>(px[q]-px[p])^2+(pz[q]-pz[p])^2)then
q=r
end
end
p=q
until p==start or h>n
if h<3 then return-1e9,nil end
local best,ei=1e9,nil
for i=1,h do
local fP,fQ=aQ[i],aR[i]
local k=i%h+1
local eA,eB=aQ[k]-fP,aR[k]-fQ
local ef=aN(eA*eA+eB*eB)
if ef>1e-6 then
local d=(eA*(gX-fQ)-eB*(gW-fP))/ef
if d<best then best,ei=d,i end
end
end
if ei==nil then return-1e9,nil end
local k=ei%h+1
return best,{aQ[ei],aR[ei],aQ[k],aR[k]}
end
G.margin_of=a4
local PX,PZ={},{}
local bi,bj,bk,bl,b7,b8={},{},{},{},{},{}
function G.stable_now(eC,hand,eD,ba,need)
local K=KT(eC)
local n=0
local de,df=0,0
local eE=eD~=nil and eD.gone==true
for L=1,eC.top do
local eF=eC.shift[L]
if eF~=nil then de,df=de+eF.x,df+eF.z end
if ba~=nil and ba.L==L then de,df=de+ba.x,df+ba.z end
local dT=eC.lean~=nil and eC.lean[L]or nil
local fR,fS=de+(dT~=nil and dT.x or 0),df+(dT~=nil and dT.z or 0)
b7[L]=n+1
local gY=P(L)
for _,b in ipairs(eC.lv[L])do
if not(eE and b.id==hand)then
n=n+1
local o=(b.id==hand)and eD.off or b.off
local across=(b.s-2)*K.BW
if gY then
local fT,fU=o+fR,across+fS
bi[n],bj[n],bk[n],bl[n]=fT-K.BL/2,fT+K.BL/2,fU-K.BW/2,fU+K.BW/2
else
local fV,fW=across+fR,o+fS
bi[n],bj[n],bk[n],bl[n]=fV-K.BW/2,fV+K.BW/2,fW-K.BL/2,fW+K.BL/2
end
end
end
b8[L]=n
end
local least,at,b9,cH=1e9,nil,nil,nil
local eG,eH,m=0,0,0
for k=eC.top-1,0,-1 do
for i=b7[k+1],b8[k+1]do
eG,eH,m=eG+(bi[i]+bj[i])/2,eH+(bk[i]+bl[i])/2,m+1
end
if m>0 then
local np=0
if k==0 then
for i=b7[1],b8[1]do
PX[np+1],PZ[np+1]=bi[i],bk[i];PX[np+2],PZ[np+2]=bj[i],bk[i]
PX[np+3],PZ[np+3]=bi[i],bl[i];PX[np+4],PZ[np+4]=bj[i],bl[i]
np=np+4
end
else
for a=b7[k],b8[k]do
for c=b7[k+1],b8[k+1]do
local x0,x1=ad(bi[a],bi[c]),min(bj[a],bj[c])
local z0,z1=ad(bk[a],bk[c]),min(bl[a],bl[c])
if x1-x0>K.S and z1-z0>K.S then
PX[np+1],PZ[np+1]=x0,z0;PX[np+2],PZ[np+2]=x1,z0
PX[np+3],PZ[np+3]=x0,z1;PX[np+4],PZ[np+4]=x1,z1
np=np+4
end
end
end
end
local fX,fY=eG/m,eH/m
local ca,edge=a4(PX,PZ,np,fX,fY)
if ca<least then least,at,b9,cH=ca,k,edge,{fX,fY}end
end
end
return least>=need-K.EPS,least,at,b9,cH
end
function G.legal(fZ,b,aZ)
if b==nil or b.L<=0 then return false,"That plank is gone."end
if fZ.lv==nil then G.derive(fZ)end
if b.L>=fZ.topFull then return false,"Only from below the highest full level."end
if aZ~=nil and aZ>=1 and aZ<=4 and b.col~=aZ then
for _,c in pairs(fZ.blocks)do
if c.L>0 and c.L<fZ.topFull and c.col==aZ then
return false,OF.lang.fill("The die says @.",K.COLOURS[aZ])
end
end
end
return true
end
function G.grip(gM,b)
if gM.lv==nil then G.derive(gM)end
local aS=0
local bL=gM.tight[b.L]or{}
if bL[b.id]then
local dg=0
for _,w in pairs(bL)do dg=dg+w end
aS=(gM.above[b.L]or 0)*bL[b.id]/ad(1e-6,dg)
end
local cI=aS+1
return aS,K.MU_S*(aS+cI),K.MU_K*(aS+cI)
end
function G.push_step(f_,aF,cp,h)
local K=KT(f_)
local b=f_.blocks[aF.id]
local ah,aT,bM=G.grip(f_,b)
aF.from=aF.from or b.off
local bn=0
for id in pairs((f_.tight or{})[b.L]or{})do if id~=b.id then bn=bn+1 end end
if bn>0 and ah>0 then
local dh=ah*ad(0.25,1-T(aF.off-aF.from)/K.RELIEF)
bM=bM*(dh+dh+1)/(ah+ah+1)
ah=dh
end
aF.shoving=false
local di=T(cp)
if di>=K.FULL then aF.ramp=min(K.RAMP_FRAMES,(aF.ramp or 0)+h*30)else aF.ramp=0 end
local most=ad(K.FMAX_MOST,aT*1.2+0.5)
local bo=K.FMAX*min(1,di/K.GENTLE)+(most-K.FMAX)*(aF.ramp or 0)/K.RAMP_FRAMES
if di==0 then bo=K.FMAX end
aF.fmax=bo
local cJ=bo/K.SPRING
if cp~=0 then
aF.hand=aF.hand+cp*K.HAND_SPEED*h
else
aF.hand=aF.hand+(aF.off-aF.hand)*min(1,6*h)
end
aF.hand=N(aF.hand,aF.off-cJ,aF.off+cJ)
local F=N(K.SPRING*(aF.hand-aF.off),-bo,bo)
local dj=aT>0 and T(F)/aT or 9
if aF.v==0 then
if T(F)>aT then aF.v=F>0 and K.S or-K.S end
end
if aF.v~=0 then
local dir=aF.v>0 and 1 or-1
local a=(F-dir*bM)*K.G_EFF
local v=aF.v+a*h
if(v>0)~=(aF.v>0)or(T(v)<4*K.S and T(F)<=aT)then
v=0
end
aF.v=v
local step=v*h
aF.off=aF.off+step
if ah>0 and step~=0 then
local load=f_.above[b.L]or 0
local cq=K.MU_K*ah
local eI=K.MU_S*ad(0,load-ah)
local share=cq>0 and N((cq-eI)/cq,0,1)or 0
share=share+K.CREEP*ah/ad(1,load)
local moved=step*min(1,share)
if P(b.L)then aF.shiftX=aF.shiftX+moved else aF.shiftZ=aF.shiftZ+moved end
end
elseif ah>0 and T(F)>K.SHOVE_FROM then
aF.shoving=true
end
return dj,F
end
function G.lay(gZ,id,L,s,off)
local b=gZ.blocks[id]
b.L,b.s,b.off=L,s,off
gZ.lv=nil
G.derive(gZ)
end
function G.free_slots(gN,dl)
if gN.lv==nil then G.derive(gN)end
local L=gN.top
local taken={}
local n=0
for _,b in ipairs(gN.lv[L]or{})do
if b.id~=dl then taken[b.s]=true;n=n+1 end
end
if n>=3 or L==0 then
return L+1,{1,2,3}
end
local out={}
for s=1,3 do if not taken[s]then out[#out+1]=s end end
return L,out
end
function G.pack_head(c8)
local list={}
for L,s in pairs(c8.shift)do
if T(s.x)>=0.5 or T(s.z)>=0.5 then list[#list+1]={L=L,x=s.x,z=s.z}end
end
table.sort(list,function(a,b)return T(a.x)+T(a.z)>T(b.x)+T(b.z)end)
local sh={}
for i=1,min(12,#list)do
local e=list[i]
sh[#sh+1]=string.format("%.0f,%.0f,%.0f",e.L,N(floor(e.x+0.5),-999,999),N(floor(e.z+0.5),-999,999))
end
table.sort(sh)
local f=c8.fall
local eJ=f~=nil and string.format("%.0f,%.0f,%.0f,%.0f,%.0f",f.id or 0,floor(f.off or 0),f.L or 0,
floor(f.x or 0),floor(f.z or 0))or"-"
return string.format("%.0f.%.0f.%.0f.%.0f.%.0f.%.0f.%.0f.%s.%.0f.%.0f|%s|%s",c8.epoch,c8.ver,c8.mover,c8.deadline,c8.dice,
c8.fuse,c8.gust,c8.phase,c8.fallAt,c8.fallK or 0,table.concat(sh,";"),eJ)
end
function G.pack_blocks(hO)
local out={bf(hO.ver%62)}
for id=1,K.PLANKS do
local b=hO.blocks[id]
if b==nil or b.L<=0 then
out[#out+1]="000"
else
out[#out+1]=bf(b.L)..bf(b.s)..bf(floor(N(b.off,-310,300)/10+0.5)+31)
end
end
return table.concat(out)
end
function G.unpack(seed,t,dm,blocks)
if type(dm)~="string"or type(blocks)~="string"or#blocks~=1+3*K.PLANKS then return nil end
local h,g_,dn=string.match(dm,"^([^|]*)|([^|]*)|([^|]*)$")
if h==nil then return nil end
local f={}
for part in string.gmatch(h,"[^.]+")do f[#f+1]=part end
if#f~=10 then return nil end
local f0,ver=tonumber(f[1]),tonumber(f[2])
if f0==nil or ver==nil or bg(blocks:sub(1,1))~=ver%62 then return nil end
local cK=G.fresh(seed,t,f0)
cK.ver,cK.mover,cK.deadline,cK.dice=ver,tonumber(f[3])or-1,tonumber(f[4])or 0,tonumber(f[5])or 0
cK.fuse,cK.gust,cK.phase=tonumber(f[6])or 0,tonumber(f[7])or 0,f[8]
cK.fallAt,cK.fallK=tonumber(f[9])or 0,tonumber(f[10])or 0
for id=1,K.PLANKS do
local c=blocks:sub(2+(id-1)*3,1+id*3)
local b=cK.blocks[id]
if c=="000"then
b.L=0
else
b.L,b.s=bg(c:sub(1,1))or 0,bg(c:sub(2,2))or 2
b.off=((bg(c:sub(3,3))or 31)-31)*10
end
end
for L,x,z in string.gmatch(g_,"(%d+),(%-?%d+),(%-?%d+)")do
cK.shift[tonumber(L)]={x=tonumber(x),z=tonumber(z)}
end
if dn~="-"then
local id,off,L,x,z=string.match(dn,"^(%d+),(%-?%d+),(%d+),(%-?%d+),(%-?%d+)$")
if id~=nil then
cK.fall={id=tonumber(id),off=tonumber(off),L=tonumber(L),x=tonumber(x),z=tonumber(z)}
end
end
G.derive(cK)
return cK
end
local dp,cb=nil,nil
function G.at()
local text=gGlobalSyncTable[K.AT_KEY]
if type(text)~="string"then return nil end
if text~=dp then dp,cb=text,G.at_read(text)end
return cb
end
function G.at_read(text)
local seed,dq,eK,eM,after,turn=string.match(text,"^(%d+) (%d) (%d) (%d) (%d) (%d+)$")
if seed==nil then return nil end
return{seed=tonumber(seed),towers=tonumber(dq),dice=eK=="1",fuse=eM=="1",
out=after=="1",turn=tonumber(turn)}
end
local cache={}
function G.tower(t)
local at=G.at()
if at==nil then return nil end
local cr,blocks=gGlobalSyncTable[K.T_KEYS[t]],gGlobalSyncTable[K.B_KEYS[t]]
local c=cache[t]
if c~=nil and c.head==cr and c.blocks==blocks and c.seed==at.seed then return c.T end
local g0=G.unpack(at.seed,t,cr,blocks)
if g0==nil then return c~=nil and c.T or nil end
cache[t]={head=cr,blocks=blocks,seed=at.seed,T=g0}
return g0
end
function G.forget_cache()cache={}end
function G.seat_of(g)
local s=gGlobalSyncTable[K.SEAT_KEY]
if type(s)~="string"or g==nil or g<0 or g>15 then return nil end
return tonumber(s:sub(g+1,g+1))
end
function G.seat_live(g)
local li=OF.util.local_from_global(g)
if li==nil then return true end
local f1=OF.gamemodes
local role=f1.role(li)
if role==K.OUT or(f1.WAITING~=nil and role==f1.WAITING)then return false end
if type(f1.OUT_ROLES)=="table"and f1.OUT_ROLES[role]then return false end
return true
end
function G.seated(t)
local s=gGlobalSyncTable[K.SEAT_KEY]
local out={}
if type(s)~="string"then return out end
for g=0,15 do
if tonumber(s:sub(g+1,g+1))==t and G.seat_live(g)then out[#out+1]=g end
end
return out
end
local eg="0123456789abcdefghijklmnopqrstuvwxyz"
function G.points_g(g)
local s=gGlobalSyncTable[K.GOT_KEY]
if type(s)~="string"or g==nil or#s<(g+1)*2 then return 0 end
local v=tonumber(s:sub(g*2+1,g*2+2),36)
return v~=nil and v-400 or 0
end
function G.points_of(bN)
local f2=gNetworkPlayers[bN]
return f2~=nil and G.points_g(f2.globalIndex)or 0
end
local function X(g,p)
local s=gGlobalSyncTable[K.GOT_KEY]
if type(s)~="string"or#s~=32 then s=string.rep("b4",16)end
local v=N(G.points_g(g)+p+400,0,1295)
local two=string.format("%s%s",eg:sub(floor(v/36)+1,floor(v/36)+1),eg:sub(v%36+1,v%36+1))
OF.util.publish(K.GOT_KEY,s:sub(1,g*2)..two..s:sub(g*2+3))
end
G.ledger_add=X
local H={towers={},tokens={},lastWord={}}
G.H=H
local function O(fC)
fC.ver=fC.ver+1
OF.util.publish(K.B_KEYS[fC.n],G.pack_blocks(fC))
OF.util.publish(K.T_KEYS[fC.n],G.pack_head(fC))
end
G.publish_tower=O
local function av()
local out={}
for g=0,15 do out[#out+1]=tostring(min(9,H.tokens[g]or 0))end
OF.util.publish(K.TOK_KEY,table.concat(out))
end
local function U(dr,at)
local bO=G.seated(dr.n)
local now=G.frames()
if#bO==0 then
dr.mover,dr.phase=-1,"x"
return
end
local eh=bO[1]
for _,g in ipairs(bO)do
if g>dr.mover then eh=g break end
end
dr.mover=eh
dr.phase="p"
dr.deadline=now+at.turn*30
dr.dice=at.dice and(1+floor(math.random()*5))or 0
if at.fuse and(dr.fuse==0 or dr.fuse<=now)then
dr.fuse=now+(K.FUSE_MIN+floor(math.random()*(K.FUSE_MAX-K.FUSE_MIN)))*30
end
end
G.next_turn=U
function G.host_open(t,at)
local f3=G.fresh(at.seed,t,0)
G.derive(f3)
H.towers[t]=f3
local bP=G.seated(t)
if#bP>0 then f3.mover=bP[math.random(1,#bP)]-1 end
U(f3,at)
O(f3)
end
local function c0(fD,at)
local aA=G.fresh(at.seed,fD.n,fD.epoch+1)
aA.ver,aA.mover,aA.fuse=fD.ver,fD.mover,fD.fuse
G.derive(aA)
H.towers[fD.n]=aA
U(aA,at)
O(aA)
end
local function bw(g)
local f4=OF.util.local_from_global(g)
local f5=f4~=nil and gNetworkPlayers[f4]or nil
return f5~=nil and f5.name or"?"
end
function G.host_move(g,d)
local ok,f6=G.host_move_now(g,d)
if ok and type(d)=="table"then
local f7=OF.util.local_from_global(g)
if d.k=="t"then OF.gamemodes.turn_missed(f7)else OF.gamemodes.turn_kept(f7)end
end
return ok,f6
end
function G.host_move_now(g,d)
local at=G.at()
local aL=H.towers[d.t]
if at==nil or aL==nil or aL.mover~=g or d.v~=aL.ver or aL.phase~="p"then return false end
local b=aL.blocks[d.b]
local kind=d.k
if kind~="p"and kind~="f"and kind~="t"then return false end
if b==nil then return false end
if kind~="t"and not G.legal(aL,b,aL.dice)then return false end
local aU,dU=b.L,b.s
local dV,dW=0,0
if type(d.sh)=="string"then
local x,z=string.match(d.sh,"^(%-?%d+),(%-?%d+)$")
dV,dW=N(tonumber(x)or 0,-200,200),N(tonumber(z)or 0,-200,200)
end
if(dV~=0 or dW~=0)and aU>0 then
local s=aL.shift[aU+1]or{x=0,z=0}
aL.shift[aU+1]={x=s.x+dV,z=s.z+dW}
end
G.apply_nudges(aL,d.nd)
if kind=="p"then
local L,dX=G.free_slots(aL,b.id)
local ok=false
for _,s in ipairs(dX)do if s==d.s then ok=true end end
if not ok or d.L~=L then return false end
local a5=K.PTS_MOVE
local left=0
for _,c in ipairs(aL.lv[aU]or{})do if c.id~=b.id then left=left+1 end end
if left==1 then a5=a5+K.PTS_LAST end
if dU==2 and aU<=K.DEEP then a5=a5+K.PTS_DEEP end
if aL.dice>=1 and aL.dice<=4 and b.col==aL.dice then a5=a5+K.PTS_DIE end
G.lay(aL,b.id,L,d.s,N(d.o or 0,-K.FINE,K.FINE))
local stands,_,k=G.stable(aL,nil,aL.gust>G.frames()and K.GUST_MARGIN or 0)
if stands then
X(g,a5)
U(aL,at)
O(aL)
return true,a5
end
kind,d.fl="f",k or 0
end
if kind=="t"then
if d.o~=nil then b.off=N(d.o,-310,300)end
aL.lv=nil
G.derive(aL)
local stands,_,k=G.stable(aL,nil,aL.gust>G.frames()and K.GUST_MARGIN or 0)
if stands then
X(g,K.PTS_LATE)
U(aL,at)
O(aL)
return true,K.PTS_LATE
end
kind,d.fl="f",k or 0
end
aL.fall={id=b.id,off=N(d.o or b.off or 0,-310,300),L=d.fl or 0,x=dV,z=dW}
aL.fallK=d.fl or 0
aL.phase,aL.fallAt="f",G.frames()
X(g,K.PTS_FALL)
if at.towers>1 or at.out then
H.tokens[g]=(H.tokens[g]or 0)+1
av()
end
if at.out then
local f8=OF.util.local_from_global(g)
if f8~=nil then OF.gamemodes.set_role(f8,K.OUT)end
local s=gGlobalSyncTable[K.SEAT_KEY]
if type(s)=="string"and#s==16 then OF.util.publish(K.SEAT_KEY,s:sub(1,g).."-"..s:sub(g+2))end
end
O(aL)
H.lastWord[aL.n]=bw(g)
return true,K.PTS_FALL
end
function G.apply_nudges(gO,text)
if type(text)~="string"or text==""then return 0 end
local n=0
for id,off,x,z in string.gmatch(text,"(%d+),(%-?%d+),(%-?%d+),(%-?%d+)")do
if n<12 and G.nudge(gO,tonumber(id),tonumber(off),tonumber(x),tonumber(z),true)then n=n+1 end
end
if n>0 then
gO.lv=nil
gO.stableCache=nil
G.derive(gO)
end
return n
end
function G.nudge(eN,id,off,dY,dZ,later)
local K=KT(eN)
local b=eN.blocks[id or 0]
if b==nil or b.L<=0 then return false end
b.off=N(off or 0,-K.FREE+K.S,K.FREE-K.S)
dY,dZ=N(dY or 0,-200*K.S,200*K.S),N(dZ or 0,-200*K.S,200*K.S)
if dY~=0 or dZ~=0 then
local f9=eN.shift[b.L+1]or{x=0,z=0}
eN.shift[b.L+1]={x=f9.x+dY,z=f9.z+dZ}
end
if not later then
eN.lv=nil
eN.stableCache=nil
G.derive(eN)
end
return true
end
function G.place(fE,id,ga,gb,L,s,eO)
local K=KT(fE)
local b=fE.blocks[id or 0]
if b==nil or b.L<=0 then return false end
if(ga or 0)~=0 or(gb or 0)~=0 then
local gc=fE.shift[b.L+1]or{x=0,z=0}
fE.shift[b.L+1]={x=gc.x+ga,z=gc.z+gb}
end
fE.stableCache=nil
G.lay(fE,id,L,s,N(eO or 0,-K.FINE,K.FINE))
return true
end
function G.host_gust(g,t)
local fF=H.towers[t]
if fF==nil or fF.phase~="p"or(H.tokens[g]or 0)<=0 then return false end
if fF.gust>G.frames()then return false end
if G.seat_of(g)==t then return false end
H.tokens[g]=H.tokens[g]-1
av()
fF.gust=G.frames()+K.GUST_FRAMES
OF.util.publish(K.T_KEYS[fF.n],G.pack_head(fF))
return true
end
function G.host_tick()
local at=G.at()
if at==nil then return end
local now=G.frames()
for t=1,at.towers do
local bF=H.towers[t]
if bF~=nil then
if bF.phase=="f"then
if now-bF.fallAt>=K.FALL_FRAMES then c0(bF,at)end
elseif bF.phase=="x"then
if#G.seated(t)>0 then U(bF,at);O(bF)end
else
local cc=false
for _,g in ipairs(G.seated(t))do if g==bF.mover then cc=true end end
if not cc then
U(bF,at)
O(bF)
elseif at.fuse and bF.fuse>0 and now>=bF.fuse then
X(bF.mover,K.PTS_FUSE)
bF.fuse=0
U(bF,at)
O(bF)
elseif now>bF.deadline+K.HOST_GRACE then
X(bF.mover,K.PTS_LATE)
U(bF,at)
O(bF)
end
end
end
end
end
function G.tower_count(players,choice)
if choice=="one"then return 1 end
return N(math.ceil(players/K.PER_TOWER),1,K.MAX_TOWERS)
end
function G.deal(ej,dt)
local s={}
for g=0,15 do s[g+1]="-"end
table.sort(ej)
for i,g in ipairs(ej)do
if g>=0 and g<=15 then s[g+1]=tostring((i-1)%dt+1)end
end
return table.concat(s)
end
function G.seat_arrival(g,du)
local s=gGlobalSyncTable[K.SEAT_KEY]
if type(s)~="string"or#s~=16 or g<0 or g>15 then return end
local best,n=1,99
for t=1,du do
local c=#G.seated(t)
if c<n then best,n=t,c end
end
OF.util.publish(K.SEAT_KEY,s:sub(1,g)..tostring(best)..s:sub(g+2))
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(K.PACKET_MOVE,{round=true,fields={g="gi",t="int",v="int",k="str",b="int",
L="int?",s="int?",o="finite?",sh="str?",fl="int?",nd="str?"}},function(data)
if not OF.util.is_host()or OF.gamemodes.current()~=G.mode then return end
local _,bp=OF.util.asked_by(data)
if bp==nil or bp~=data.g then return end
G.host_move(bp,data)
end)
OF.packet_kind(K.PACKET_GUST,{round=true,fields={g="gi",t="int"}},function(data)
if not OF.util.is_host()or OF.gamemodes.current()~=G.mode then return end
local _,bq=OF.util.asked_by(data)
if bq==nil or bq~=data.g then return end
G.host_gust(bq,data.t)
end)
end
local function a6(data)
data.g=R()or 0
if OF.util.is_host()then
if data.ofp==K.PACKET_MOVE then G.host_move(data.g,data)else G.host_gust(data.g,data.t)end
return
end
OF.util.send_to_host(OF.packet_stamp(data))
end
local S={
centres=nil,
me=nil,
cam=nil,
objs={},
glow=nil,hand=nil,ghost=nil,
views={},
falls={},
stick={x=0,y=0,held=0},
watch=nil,
said={},
creakAt=0,
}
G.S=S
local al=nil
function G.table_spots(n)
local g=K.TABLE_GAP/2
if n<=1 then return{{0,0}}end
if n==2 then return{{-g,0},{g,0}}end
return{{-g,-g},{g,-g},{-g,g},{g,g}}
end
function G.centres()
local text=gGlobalSyncTable[K.AR_KEY]
local at=G.at()
if type(text)~="string"or at==nil then return nil end
local key=text.."|"..at.towers
if al==key and S.centres~=nil then return S.centres end
local x,y,z=string.match(text,"^(%-?%d+) (%-?%d+) (%-?%d+) %-?%d+ %-?%d+$")
if x==nil then return nil end
x,y,z=tonumber(x),tonumber(y),tonumber(z)
local out={}
for t,sp in ipairs(G.table_spots(at.towers))do
if t<=at.towers then out[t]={x=x+sp[1],y=y+K.STAND_TOP,z=z+sp[2]}end
end
S.centres,al=out,key
return out
end
local aj,aH={},nil
function G.build_tables()
local c=G.centres()
local kit=OF.mgkit
if c==nil or kit==nil or not OF.util.asks(kit,"wall")then return end
if aH==al and#aj>0 and not(OF.util.asks(kit,"gone")and kit.gone(aj[1]))then
return
end
G.clear_tables()
local top,dv={},{}
local h=K.TABLE_HALF
for _,c1 in ipairs(c)do
local dw=c1.y-K.STAND_TOP
top[#top+1]={x=c1.x,y=c1.y-K.TABLE_SLAB,z=c1.z,sx=2*h,sy=K.TABLE_SLAB,sz=2*h}
for _,g1 in ipairs({-1,1})do
for _,g2 in ipairs({-1,1})do
dv[#dv+1]={x=c1.x+g1*(h-K.LEG),y=dw,z=c1.z+g2*(h-K.LEG),
sx=K.LEG,sy=K.STAND_TOP-K.TABLE_SLAB,sz=K.LEG}
end
end
end
for _,o in ipairs(kit.wall(top,kit.block_model(K.TABLE_LOOK)or kit.block_model("blkbrickdarkgrey")))do
aj[#aj+1]=o
end
for _,o in ipairs(kit.wall(dv,kit.block_model(K.LEG_LOOK)or kit.block_model("blkbrickdarkgrey")))do
aj[#aj+1]=o
end
aH=al
end
function G.clear_tables()
if OF.mgkit~=nil and OF.util.asks(OF.mgkit,"wall_clear")then OF.mgkit.wall_clear(aj)end
aj,aH={},nil
end
function G.measure()
local kit=OF.mgkit
if kit==nil or not OF.util.asks(kit,"arena_measure")or kit.place_here(K.MAPS)==nil then return false end
local m=kit.arena_measure()
if m==nil then return false end
local gd=gNetworkPlayers[0]
OF.util.publish(K.AR_KEY,string.format("%.0f %.0f %.0f %.0f %.0f",m.x,m.y,m.z,gd.currLevelNum,
gd.currAreaIndex))
return true
end
function G.my_tower()
local g=R()
local t=G.seat_of(g)
if t~=nil then return t end
local at=G.at()
if at==nil then return nil end
S.watch=N(S.watch or 1,1,at.towers)
return S.watch
end
local function ai(d_,x,y,z)
return d_[1]*x+d_[2]*y+d_[3]*z,d_[4]*x+d_[5]*y+d_[6]*z,d_[7]*x+d_[8]*y+d_[9]*z
end
local function bx(cs)
local bQ,bR,bS=cs[1],cs[4],cs[7]
local l=aN(bQ*bQ+bR*bR+bS*bS)
bQ,bR,bS=bQ/l,bR/l,bS/l
local bz,by,bA=cs[2],cs[5],cs[8]
local d=bQ*bz+bR*by+bS*bA
bz,by,bA=bz-d*bQ,by-d*bR,bA-d*bS
l=aN(bz*bz+by*by+bA*bA)
bz,by,bA=bz/l,by/l,bA/l
local g3,g4,g5=bR*bA-bS*by,bS*bz-bQ*bA,bQ*by-bR*bz
cs[1],cs[4],cs[7]=bQ,bR,bS
cs[2],cs[5],cs[8]=bz,by,bA
cs[3],cs[6],cs[9]=g3,g4,g5
end
function G.angles(ge)
local g6=N(-ge[6],-1,1)
local d0=math.asin(g6)
local yaw=math.atan(ge[3],ge[9])
local eP=math.atan(ge[4],ge[5])
local k=0x8000/math.pi
return floor(d0*k)%0x10000,floor(yaw*k)%0x10000,floor(eP*k)%0x10000
end
local function bT(a)
local c,s=math.cos(a),math.sin(a)
return{c,0,s,0,1,0,-s,0,c}
end
G.rot_y=bT
local function c2(hP,b,off,d1)
local K=KT(hP)
local x,y,z=G.box_of(hP,b,off,d1)
local hT=P(b.L)and bT(0)or bT(math.pi/2)
local Ix,Iy,Iz=(K.BH^2+K.BW^2)/12,(K.BL^2+K.BW^2)/12,(K.BL^2+K.BH^2)/12
return{id=b.id,col=b.col,x=x,y=y,z=z,vx=0,vy=0,vz=0,wx=0,wy=0,wz=0,R=hT,
inv={1/Ix,1/Iy,1/Iz},still=0,fixed=false}
end
local function aM(b,x,y,z)
local dN=b.R
local eQ,ly,eR=dN[1]*x+dN[4]*y+dN[7]*z,dN[2]*x+dN[5]*y+dN[8]*z,dN[3]*x+dN[6]*y+dN[9]*z
eQ,ly,eR=eQ*b.inv[1],ly*b.inv[2],eR*b.inv[3]
return ai(dN,eQ,ly,eR)
end
local function cross(gf,gg,gh,gi,by,gj)
return gg*gj-gh*by,gh*gi-gf*gj,gf*by-gg*gi
end
local CS=1
local function bG(a,b,gk,py,gl,nx,ny,nz,gm)
local cL,cM,cN=gk-a.x,py-a.y,gl-a.z
local ct,cu,cv=cross(a.wx,a.wy,a.wz,cL,cM,cN)
ct,cu,cv=ct+a.vx,cu+a.vy,cv+a.vz
local bU,bV,bW=0,0,0
local cd,ce,cf=0,0,0
local aO=b~=nil and not b.fixed
if aO then
cd,ce,cf=gk-b.x,py-b.y,gl-b.z
bU,bV,bW=cross(b.wx,b.wy,b.wz,cd,ce,cf)
bU,bV,bW=bU+b.vx,bV+b.vy,bW+b.vz
end
local ek,el,eo=ct-bU,cu-bV,cv-bW
local vn=ek*nx+el*ny+eo*nz
a.touch=true
if aO then b.touch=true end
local share=aO and 0.5 or 1
local a_=ad(0,gm-0.5*CS)*0.6
a.x,a.y,a.z=a.x+nx*a_*share,a.y+ny*a_*share,a.z+nz*a_*share
if aO then b.x,b.y,b.z=b.x-nx*a_*share,b.y-ny*a_*share,b.z-nz*a_*share end
if vn>=0 then return end
if vn<-350*CS then G.clacks=(G.clacks or 0)+1 end
local function bX(eS,rx,ry,rz,dx,dy,dz)
local g7,g8,g9=cross(rx,ry,rz,dx,dy,dz)
local ha,hb,hc=aM(eS,g7,g8,g9)
local qx,qy,qz=cross(ha,hb,hc,rx,ry,rz)
return qx*dx+qy*dy+qz*dz
end
local k=1+bX(a,cL,cM,cN,nx,ny,nz)
if aO then k=k+1+bX(b,cd,ce,cf,nx,ny,nz)end
local e=-vn>200*CS and 0.15 or 0
local j=-(1+e)*vn/k
local tx,ty,tz=ek-vn*nx,el-vn*ny,eo-vn*nz
local tl=aN(tx*tx+ty*ty+tz*tz)
local jt=0
if tl>1e-4*CS then
tx,ty,tz=tx/tl,ty/tl,tz/tl
local kt=1+bX(a,cL,cM,cN,tx,ty,tz)
if aO then kt=kt+1+bX(b,cd,ce,cf,tx,ty,tz)end
jt=min(tl/kt,0.6*j)
end
local ix,iy,iz=nx*j-tx*jt,ny*j-ty*jt,nz*j-tz*jt
local function apply(ab,hd,he,hf,gn,gp,gq,a0)
ab.vx,ab.vy,ab.vz=ab.vx+a0*gn,ab.vy+a0*gp,ab.vz+a0*gq
local hg,hh,hj=cross(hd,he,hf,gn,gp,gq)
local hk,hl,hm=aM(ab,hg,hh,hj)
ab.wx,ab.wy,ab.wz=ab.wx+a0*hk,ab.wy+a0*hl,ab.wz+a0*hm
ab.still=0
end
apply(a,cL,cM,cN,ix,iy,iz,1)
if aO then apply(b,cd,ce,cf,ix,iy,iz,-1)end
end
local bH={-135,-45,45,135}
function G.debris_start(gr,k,edge,dA,dB)
local K=KT(gr)
local br={}
local d2=dB~=nil and dB.shift or nil
local eT,eU,dC,dD=0,0,1,0
if edge~=nil then
eT,eU=(edge[1]+edge[3])/2,(edge[2]+edge[4])/2
local eV,eW=edge[3]-edge[1],edge[4]-edge[2]
local l=aN(eV*eV+eW*eW)
if l>1e-6*K.S then dC,dD=eV/l,eW/l end
end
local py=(gr.base[k+1]or 0)
local eX,eY=dD,-dC
if dA~=nil and(dA[1]-eT)*eX+(dA[2]-eU)*eY<0 then dC,dD=-dC,-dD end
local w0=0.9
for _,b in pairs(gr.blocks)do
if b.L>0 then
local off=(dB~=nil and dB.id==b.id)and dB.off or nil
local ak=c2(gr,b,off,d2)
if b.L>k then
ak.wx,ak.wz=dC*w0,dD*w0
local hn,ho,hp=ak.x-eT,ak.y-py,ak.z-eU
ak.vx,ak.vy,ak.vz=cross(ak.wx,0,ak.wz,hn,ho,hp)
else
ak.fixed=true
end
br[#br+1]=ak
end
end
return{bodies=br,frame=0,K=gr.K}
end
function G.debris_step(D,h,ao)
local K=D.K or K
local S=K.S
CS=S
local cO=K.BH/2
local aw=D.bodies
ao=ao or 1
for _,b in ipairs(aw)do
if not b.fixed and b.still<20 then
if ao<1 then
b.vx,b.vy,b.vz=b.vx*ao,b.vy*ao,b.vz*ao
b.wx,b.wy,b.wz=b.wx*ao,b.wy*ao,b.wz*ao
end
b.vy=b.vy-K.G_DEBRIS*h
b.x,b.y,b.z=b.x+b.vx*h,b.y+b.vy*h,b.z+b.vz*h
local eZ=b.R
local wx,wy,wz=b.wx*h,b.wy*h,b.wz*h
for c=0,2 do
local x,y,z=eZ[1+c],eZ[4+c],eZ[7+c]
eZ[1+c],eZ[4+c],eZ[7+c]=x+(wy*z-wz*y),y+(wz*x-wx*z),z+(wx*y-wy*x)
end
bx(eZ)
end
end
for _,b in ipairs(aw)do
if not b.fixed and b.still<20 then
for _,hq in ipairs({-1,1})do
for _,hr in ipairs({-1,1})do
for _,ht in ipairs({-1,1})do
local hu,hv,hw=ai(b.R,hq*K.BL/2,hr*K.BH/2,ht*K.BW/2)
local gs,e_,gt=b.x+hu,b.y+hv,b.z+hw
local ground=(T(gs)<=K.STAND_R and T(gt)<=K.STAND_R)and 0 or-K.FLOOR_DROP
if e_<ground then bG(b,nil,gs,e_,gt,0,1,0,ground-e_)end
end
end
end
end
end
local n=#aw
for i=1,n do
local a=aw[i]
for j=i+1,n do
local c=aw[j]
if not(a.fixed and c.fixed)and(a.still<20 or c.still<20)then
local dx,dy,dz=a.x-c.x,a.y-c.y,a.z-c.z
if dx*dx+dy*dy+dz*dz<(330*S)*(330*S)then
local first,ax=a,c
if a.fixed then first,ax=c,a end
for _,ua in ipairs(bH)do
local cP,cQ,cR=ai(first.R,ua*S,0,0)
cP,cQ,cR=cP+first.x,cQ+first.y,cR+first.z
for _,ub in ipairs(bH)do
local cS,cT,cU=ai(ax.R,ub*S,0,0)
cS,cT,cU=cS+ax.x,cT+ax.y,cU+ax.z
local e0,e1,e2=cP-cS,cQ-cT,cR-cU
local e3=e0*e0+e1*e1+e2*e2
if e3<(2*cO)^2 and e3>1e-6*S*S then
local d=aN(e3)
bG(first,ax,(cP+cS)/2,(cQ+cT)/2,(cR+cU)/2,
e0/d,e1/d,e2/d,2*cO-d)
end
end
end
end
end
end
end
for _,b in ipairs(aw)do
if not b.fixed then
local gu=b.vx*b.vx+b.vy*b.vy+b.vz*b.vz
local wp=b.wx*b.wx+b.wy*b.wy+b.wz*b.wz
if gu<900*S*S and wp<0.2 then b.still=b.still+1 else b.still=0 end
if ao<1 and b.touch and gu<(250*S)*(250*S)and wp<4 then b.still=20 end
b.touch=false
if b.still>=20 then b.vx,b.vy,b.vz,b.wx,b.wy,b.wz=0,0,0,0,0,0 end
if b.y<-K.FLOOR_DROP-400*S then b.still=99 end
end
end
end
function G.debris_frame(D)
local K=D.K or K
D.frame=D.frame+1
local speed=D.frame<K.SLOW_FRAMES and K.SLOW or min(1,K.SLOW+(D.frame-K.SLOW_FRAMES)/30)
local n=ad(1,math.ceil(speed*3-0.01))
local e4=D.frame>K.SETTLE and 0.95 or 1
for _=1,n do G.debris_step(D,speed/30/n,e4)end
end
G.MODEL={}
local function model(name)
if G.MODEL[name]==nil then
local ok,id=pcall(smlua_model_util_get_id,name)
G.MODEL[name]=ok and id or false
end
return G.MODEL[name]or nil
end
local function aB(o)
if o==nil or o.activeFlags==0 then return true end
return OF.util.asks(OF.util,"owns")and not OF.util.owns(o)
end
local function aC(o)if not aB(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end end
local function spawn(name)
local id=model(name)
if id==nil or not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,id,0,-20000,0,nil)
if o~=nil then
o.oDrawingDistance=20000
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=0,0,0
end
return o
end
local function put(o,x,y,z,d3,yaw,e5)
if aB(o)then return end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=d3 or 0,yaw or 0,e5 or 0
if o.header~=nil and o.header.gfx~=nil then
local g=o.header.gfx
g.pos.x,g.pos.y,g.pos.z=x,y,z
g.angle.x,g.angle.y,g.angle.z=o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll
end
end
local function scale(o,k)if not aB(o)then OF.util.optional("obj_scale",nil,o,k)end end
G.put=put
local function ap(col)return"of_pp_plank_"..(K.COLOURS[col]or"red").."_geo"end
function G.view(t)
local dO=G.tower(t)
if dO==nil then return nil end
local me=S.me
if me~=nil and me.t==t and me.ver==dO.ver and dO.phase=="p"then
return dO,{id=me.id,off=me.off,hand=me.hand,strain=me.strain or 0,sliding=me.sliding,
shift=me.id~=nil and{L=dO.blocks[me.id].L+1,x=me.shiftX,z=me.shiftZ}or nil,
phase=me.phase,slot=me.slot,fine=me.fine,sel=me.sel,carryL=me.carryL}
end
local v=S.views[t]
if v~=nil and v.ver==dO.ver and J()-v.at<45 and dO.phase=="p"then
local b=v.id~=nil and dO.blocks[v.id]or nil
return dO,{id=v.id,off=v.off,hand=v.hand,strain=v.strain,sliding=v.sliding,
shift=b~=nil and{L=b.L+1,x=v.shiftX,z=v.shiftZ}or nil,
phase=v.phase,slot=v.slot,fine=v.fine,sel=v.sel,carryL=v.carryL}
end
return dO,nil
end
local function c3(hU,dE,dF)
local gv=N(1-(dF or 99)/K.WOBBLE_SPAN,0,1)
local cg=dE~=nil and dE.strain or 0
local e6=(dE~=nil and dE.phase=="push"and not dE.sliding and cg>0.5)and N(cg,0,1)or 0
local e7=hU.gust>G.frames()and 1 or 0
local amp=0.0012*gv+0.0010*e6+0.0025*e7
local f=J()
return amp*math.sin(f*0.55),amp*math.cos(f*0.43)
end
local function bY(t)
S.objs[t]=S.objs[t]or{}
return S.objs[t]
end
local function bZ(t)
local ch,ov=G.view(t)
local aq=bY(t)
local c=G.centres()
if ch==nil or c==nil or c[t]==nil then
for id,o in pairs(aq)do aC(o);aq[id]=nil end
return
end
local e8,e9,fa=c[t].x,c[t].y,c[t].z
if ch.phase=="f"then
local D=S.falls[t]
if D==nil or D.epoch~=ch.epoch then
local ep=G.fall_pose(ch)
local _,_,k,edge,gw=G.stable(ch,ep)
D=G.debris_start(ch,ch.fallK~=nil and ch.fallK>0 and min(ch.fallK,k or 0)or(k or 0),edge,gw,ep)
D.epoch=ch.epoch
S.falls[t]=D
if t==G.my_tower()then OF.gamemodes.cue("bad",nil,"ppfall")end
OF.gamemodes.round_sound(SOUND_GENERAL_BIG_POUND)
end
if D.frame<K.DEBRIS_FRAMES then
G.clacks=0
G.debris_frame(D)
if G.clacks>0 and t==G.my_tower()then
OF.gamemodes.round_sound_throttled("ppclack",3,SOUND_GENERAL_BOX_LANDING or 0,nil)
end
end
for _,b in ipairs(D.bodies)do
local o=aq[b.id]
if aB(o)then o=spawn(ap(b.col));aq[b.id]=o end
local p,y,r=G.angles(b.R)
put(o,e8+b.x,e9+b.y,fa+b.z,p,y,r)
end
return
end
S.falls[t]=nil
local _,dG=G.stable(ch,ov~=nil and{id=ov.id,off=ov.off,shift=ov.shift}or nil)
local gx,gy=c3(ch,ov,dG)
local cw={}
for _,b in pairs(ch.blocks)do
local c4=ov~=nil and ov.id==b.id and(ov.phase=="carry"or ov.phase=="drop")
if b.L>0 and not c4 then
cw[b.id]=true
local o=aq[b.id]
if aB(o)then o=spawn(ap(b.col));aq[b.id]=o end
local off=(ov~=nil and ov.id==b.id)and ov.off or nil
local x,y,z=G.box_of(ch,b,off,ov~=nil and ov.shift or nil)
put(o,e8+x+gx*y,e9+y,fa+z+gy*y,0,P(b.L)and 0 or 0x4000,0)
end
end
if ov~=nil and ov.id~=nil and(ov.phase=="carry"or ov.phase=="drop")then
local b=ch.blocks[ov.id]
cw[b.id]=true
local o=aq[b.id]
if aB(o)then o=spawn(ap(b.col));aq[b.id]=o end
local L=ov.carryL or(ch.top+1)
local fc={L=L,s=ov.slot or 2,off=ov.fine or 0,thin=b.thin,id=b.id}
local x,y,z=G.box_of(ch,fc)
local fd=ov.phase=="drop"and 0 or 60+8*math.sin(J()*0.2)
put(o,e8+x,e9+y+fd,fa+z,0,P(L)and 0 or 0x4000,0)
end
for id,o in pairs(aq)do
if not cw[id]then aC(o);aq[id]=nil end
end
end
local function ci()
local t=G.my_tower()
local eq,aD=nil,nil
if t~=nil then eq,aD=G.view(t)end
local c=G.centres()
local want=eq~=nil and aD~=nil and c~=nil and eq.phase=="p"
if not want then
for _,k in ipairs({"glow","hand","ghost"})do aC(S[k]);S[k]=nil end
return
end
local fe,ff,fg=c[t].x,c[t].y,c[t].z
local id=aD.id or aD.sel
local b=id~=nil and eq.blocks[id]or nil
if b~=nil and b.L>0 and(aD.phase=="pick"or aD.phase=="push")then
if aB(S.glow)then S.glow=spawn("of_pp_glow_geo")end
local x,y,z=G.box_of(eq,b,aD.id==b.id and aD.off or nil,aD.shift)
put(S.glow,fe+x,ff+y,fg+z,0,P(b.L)and 0 or 0x4000,0)
local d4=1+0.02*math.sin(J()*0.3)
scale(S.glow,d4)
else
aC(S.glow);S.glow=nil
end
if b~=nil and b.L>0 and aD.phase=="push"and S.cam~=nil then
if aB(S.hand)then S.hand=spawn("of_pp_hand_geo")end
local x,y,z=G.box_of(eq,b,aD.off,aD.shift)
local fh,fi=math.sin(S.cam.yaw*math.pi/0x8000),math.cos(S.cam.yaw*math.pi/0x8000)
local fj,fk=P(b.L)and 1 or 0,P(b.L)and 0 or 1
local near=(fh*fj+fi*fk)>=0 and 1 or-1
local c5=(aD.hand or aD.off)-aD.off
local gz=near*(K.BL/2+6)+c5*0.4
local hx,hz=x+fj*gz,z+fk*gz
local fl,fm=-near*fj,-near*fk
local yaw=floor(math.atan(-fm,fl)*0x8000/math.pi)%0x10000
put(S.hand,fe+hx,ff+y+2,fg+hz,0,yaw,0)
scale(S.hand,1.5)
else
aC(S.hand);S.hand=nil
end
if b~=nil and(aD.phase=="carry")then
if aB(S.ghost)then S.ghost=spawn("of_pp_glow_geo")end
local L=aD.carryL or(eq.top+1)
local fo={L=L,s=aD.slot or 2,off=aD.fine or 0,thin=b.thin,id=b.id}
local x,y,z=G.box_of(eq,fo)
put(S.ghost,fe+x,ff+y,fg+z,0,P(L)and 0 or 0x4000,0)
else
aC(S.ghost);S.ghost=nil
end
end
function G.clear_world()
G.clear_tables()
for t,fp in pairs(S.objs)do
for id,o in pairs(fp)do aC(o)end
S.objs[t]=nil
end
for _,k in ipairs({"glow","hand","ghost"})do aC(S[k]);S[k]=nil end
S.falls={}
end
local a1,aJ=false,false
local function a2(v,x,y,z)if v~=nil then v.x,v.y,v.z=x,y,z end end
function G.let_camera_go()
if aJ then
aJ=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(K.CAM_KEY)end
end
if not a1 then return false end
a1=false
local s=gLakituState
if s~=nil then
s.posHSpeed,s.posVSpeed=K.CAM_SPEEDS[1],K.CAM_SPEEDS[2]
s.focHSpeed,s.focVSpeed=K.CAM_SPEEDS[3],K.CAM_SPEEDS[4]
end
OF.util.optional("skip_camera_interpolation",nil)
S.cam=nil
return true
end
function G.hold_camera()
local s=gLakituState
local t=G.my_tower()
local c=G.centres()
local cx=OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()
if s==nil or s.pos==nil or t==nil or c==nil or c[t]==nil or cx
or(OF.util.asks(OF.util,"round_screen")and not OF.util.round_screen())then
G.let_camera_go()
return false
end
if not aJ and OF.util.asks(OF.util,"lend_free_cam")then
OF.util.lend_free_cam(K.CAM_KEY)
aJ=true
end
local d5,a3=G.view(t)
local ae=S.cam
if ae==nil or ae.t~=t then
ae={t=t,yaw=0x2000,goalYaw=0x2000,pitch=K.CAM_PITCH,fy=500,free=0}
S.cam=ae
OF.util.optional("skip_camera_interpolation",nil)
end
local mine=S.me~=nil and S.me.t==t
local v=S.views[t]
if not mine and v~=nil and v.yaw~=nil and J()>ae.free then ae.goalYaw=v.yaw end
local d=((ae.goalYaw-ae.yaw+0x8000)%0x10000)-0x8000
ae.yaw=(ae.yaw+d*0.15)%0x10000
local bb=420
if d5~=nil then
local L=(a3~=nil and(a3.id or a3.sel)~=nil and d5.blocks[a3.id or a3.sel]~=nil)
and d5.blocks[a3.id or a3.sel].L or floor((d5.top or 1)*0.6)
if a3~=nil and a3.phase=="carry"then L=(d5.top or 1)+1 end
bb=(d5.base[L]or(L*K.BH))+K.BH/2
bb=N(bb,200,1300)
end
ae.fy=ae.fy+(bb-ae.fy)*0.12
local a=ae.yaw*math.pi/0x8000
local gA=math.cos(ae.pitch)*K.CAM_DIST
local c6,py,d6=c[t].x+math.sin(a)*gA,c[t].y+ae.fy+math.sin(ae.pitch)*K.CAM_DIST,c[t].z+math.cos(a)*gA
local fx,fy,fz=c[t].x,c[t].y+ae.fy,c[t].z
if d5~=nil and d5.phase=="p"then
local _,dH=G.stable(d5,a3~=nil and{id=a3.id,off=a3.off,shift=a3.shift}or nil)
local er=N(1-dH/K.WOBBLE_SPAN,0,1)
local f=J()
c6,py=c6+math.sin(f*1.7)*3*er,py+math.cos(f*2.3)*2*er
end
a1=true
a2(s.pos,c6,py,d6);a2(s.curPos,c6,py,d6);a2(s.goalPos,c6,py,d6)
a2(s.focus,fx,fy,fz);a2(s.curFocus,fx,fy,fz);a2(s.goalFocus,fx,fy,fz)
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
local yaw=floor(math.atan(fx-c6,fz-d6)*0x8000/math.pi)
s.yaw=yaw>=0x8000 and yaw-0x10000 or yaw
return true
end
local function a7(L)
if S.cam==nil then return 1 end
local a=S.cam.yaw*math.pi/0x8000
local v=P(L)and math.sin(a)or math.cos(a)
return v>=0 and 1 or-1
end
local function aG(hy,L)
local list={}
for _,b in ipairs(hy.lv[L]or{})do list[#list+1]=b end
if S.cam==nil then return list end
local a=S.cam.yaw*math.pi/0x8000
local gB,gC=math.cos(a),-math.sin(a)
table.sort(list,function(p,q)
local hA,_,hB=G.box_of(hy,p)
local hC,_,hD=G.box_of(hy,q)
return hA*gB+hB*gC<hC*gB+hD*gC
end)
return list
end
local function b_(hQ,L,cV)
if S.cam==nil then return cV end
local a=S.cam.yaw*math.pi/0x8000
local gD,gE=math.cos(a),-math.sin(a)
local out={}
for _,s in ipairs(cV)do out[#out+1]=s end
table.sort(out,function(p,q)
local hE,_,hF=G.box_of(hQ,{L=L,s=p,off=0,thin=0})
local x2,_,z2=G.box_of(hQ,{L=L,s=q,off=0,thin=0})
return hE*gD+hF*gE<x2*gD+z2*gE
end)
return out
end
local function say(text)
if OF.util.asks(OF.notify,"show")then OF.notify.show(OF.lang.t(text),"info",3)end
end
local function aa(kind,d7)
local me=S.me
local data={ofp=K.PACKET_MOVE,t=me.t,v=me.ver,k=kind,b=me.id or me.sel or 1}
for k,v in pairs(d7 or{})do data[k]=v end
if me.id~=nil then
data.sh=string.format("%.0f,%.0f",floor(me.shiftX+0.5),floor(me.shiftZ+0.5))
end
if me.nudges~=nil and#me.nudges>0 then data.nd=table.concat(me.nudges,";")end
me.phase="sent"
me.sentAt=J()
a6(data)
end
local function bB(c)
local d8,sy=c.stickX or 0,c.stickY or 0
local st=S.stick
local dx,dy=0,0
local function step(v,fq)
if T(v)>50 then
if T(fq)<=50 then return v>0 and 1 or-1,0 end
return 0,1
end
return 0,0
end
local gF,hG=step(d8,st.x)
local gG,hH=step(sy,st.y)
if hG+hH>0 then st.held=st.held+1 else st.held=0 end
if st.held>12 and st.held%5==0 then
if T(d8)>50 then gF=d8>0 and 1 or-1 end
if T(sy)>50 then gG=sy>0 and 1 or-1 end
end
st.x,st.y=d8,sy
return gF,gG
end
function G.my_move(m)
local c=m.controller
local t=G.seat_of(R())
local aK=t~=nil and G.tower(t)or nil
if aK==nil or aK.phase~="p"or aK.mover~=R()then
S.me=nil
return false
end
local me=S.me
if me==nil or me.t~=t or me.ver~=aK.ver then
if me~=nil and me.phase=="sent"and me.t==t and me.ver~=aK.ver then S.me=nil end
me={t=t,ver=aK.ver,phase="pick",sel=nil,id=nil,off=0,v=0,hand=0,
shiftX=0,shiftZ=0,strain=0,slot=nil,fine=0,selL=nil,T=aK}
S.me=me
if OF.util.asks(OF.hud,"banner")then OF.hud.banner("call",OF.lang.t("Your move"),OF.lang.t("Pick a plank"))end
OF.gamemodes.cue("go",nil,"ppturn")
end
if me.T~=aK then
if me.nudges~=nil then
for _,n in ipairs(me.nudges)do G.apply_nudges(aK,n)end
end
me.T=aK
end
if me.phase=="sent"then return true end
local ay,bs=c.buttonPressed or 0,c.buttonDown or 0
local has=OF.util.has_flag
local dI,fs=bB(c)
if S.cam~=nil then
if has(ay,L_TRIG or 0x20)then S.cam.goalYaw=(S.cam.goalYaw+0x4000)%0x10000 end
if has(ay,R_TRIG or 0x10)then S.cam.goalYaw=(S.cam.goalYaw-0x4000)%0x10000 end
if has(bs,L_CBUTTONS or 0x2)then S.cam.goalYaw=(S.cam.goalYaw+0x300)%0x10000 end
if has(bs,R_CBUTTONS or 0x1)then S.cam.goalYaw=(S.cam.goalYaw-0x300)%0x10000 end
if has(bs,U_CBUTTONS or 0x8)then S.cam.pitch=min(1.1,S.cam.pitch+0.02)end
if has(bs,D_CBUTTONS or 0x4)then S.cam.pitch=ad(0.05,S.cam.pitch-0.02)end
end
local h=1/30
if me.phase=="pick"then
if me.selL==nil then me.selL=ad(1,floor(aK.topFull*0.5))end
if fs~=0 then me.selL=N(me.selL+fs,1,ad(1,aK.top))end
local row=aG(aK,me.selL)
if#row==0 then
me.sel=nil
else
local at=1
for i,b in ipairs(row)do if b.id==me.sel then at=i end end
if me.sel==nil or aK.blocks[me.sel].L~=me.selL then at=math.ceil(#row/2)end
if dI~=0 then at=N(at+dI,1,#row)end
me.sel=row[at].id
end
if dI~=0 or fs~=0 then OF.gamemodes.round_sound_throttled("ppsel",2,SOUND_MENU_CHANGE_SELECT,nil)end
if has(ay,A_BUTTON or 0x8000)and me.sel~=nil then
local ok,why=G.legal(aK,aK.blocks[me.sel],aK.dice)
if ok then
me.id,me.phase=me.sel,"push"
me.off,me.v,me.hand=aK.blocks[me.sel].off,0,aK.blocks[me.sel].off
OF.gamemodes.round_sound_throttled("ppgrab",2,SOUND_ACTION_TERRAIN_STEP or SOUND_MENU_CLICK_FILE_SELECT,nil)
else
say(why)
OF.gamemodes.round_sound_throttled("ppno",6,SOUND_MENU_CAMERA_BUZZ,nil)
end
end
elseif me.phase=="push"then
local b=aK.blocks[me.id]
local away=-a7(b.L)
local b0=N((c.stickY or 0)/64,-1,1)
if T(b0)<0.15 then b0=0 end
local ft=b0*away
local F=0
for _=1,3 do _,F=G.push_step(aK,me,ft,h/3)end
if not me.touched and(T(me.off-b.off)>=K.TOUCH or T(me.shiftX)+T(me.shiftZ)>=1)then
me.touched=true
end
me.strain=min(1,T(F)/K.FMAX_MOST)
me.sliding=me.v~=0
local dJ=me.strain
local hI={id=me.id,off=me.off,shift={L=b.L+1,x=me.shiftX,z=me.shiftZ}}
local need=aK.gust>G.frames()and K.GUST_MARGIN or 0
local ok,dK,k=G.stable(aK,hI,need)
me.margin=dK
if not ok then
aa("f",{o=me.off,fl=k or 0})
return true
end
if me.sliding then
if J()%6==0 then OF.gamemodes.round_sound_throttled("ppslide",5,SOUND_ENV_SLIDING or 0,nil)end
elseif dJ>0.6 and J()-S.creakAt>20 then
S.creakAt=J()
OF.gamemodes.round_sound_throttled("ppcreak",18,SOUND_GENERAL_OPEN_WOOD_DOOR or SOUND_ENV_SLIDING or 0,nil)
end
if has(ay,B_BUTTON or 0x4000)then
local moved=T(me.off-b.off)>=3 or T(me.shiftX)>=0.5 or T(me.shiftZ)>=0.5
if moved then
me.nudges=me.nudges or{}
me.nudges[#me.nudges+1]=string.format("%.0f,%.0f,%.0f,%.0f",me.id,floor(me.off+0.5),
floor(me.shiftX+0.5),floor(me.shiftZ+0.5))
G.apply_nudges(aK,me.nudges[#me.nudges])
end
me.phase,me.id="pick",nil
me.off,me.v,me.hand,me.shiftX,me.shiftZ,me.ramp,me.touched=0,0,0,0,0,0,false
me.from=nil
end
if T(me.off)>=K.FREE then
local L,b1=G.free_slots(aK,me.id)
me.carryL=L
me.slots=b1
me.slot=b1[math.ceil(#b1/2)]
me.fine=0
me.phase="carry"
me.armed,me.carryAt=false,J()
OF.gamemodes.round_sound_throttled("ppout",4,SOUND_GENERAL_COIN or 0,nil)
end
elseif me.phase=="carry"then
local b=aK.blocks[me.id]
local need=aK.gust>G.frames()and K.GUST_MARGIN or 0
local ok,dL,k=G.stable(aK,{id=me.id,off=me.off,gone=true,
shift={L=b.L+1,x=me.shiftX,z=me.shiftZ}},need)
me.margin=dL
if not ok then
aa("f",{o=me.off,fl=k or 0})
return true
end
local order=b_(aK,me.carryL,me.slots or{1,2,3})
local at=1
for i,s in ipairs(order)do if s==me.slot then at=i end end
if dI~=0 then at=N(at+dI,1,#order)end
me.slot=order[at]
local cW=N((c.stickY or 0)/64,-1,1)
if T(cW)>0.2 then
me.fine=N(me.fine+cW*a7(me.carryL)*-90*h,-K.FINE,K.FINE)
end
if not has(bs,A_BUTTON or 0x8000)and J()-(me.carryAt or 0)>=8 then me.armed=true end
if me.armed and has(ay,A_BUTTON or 0x8000)then
me.phase="drop"
me.dropAt=J()
end
elseif me.phase=="drop"then
if J()-(me.dropAt or 0)>=6 then
local aE=G.unpack(G.at().seed,t,G.pack_head(aK),G.pack_blocks(aK))
local ok,k=true,0
if aE~=nil then
aE.ver=aK.ver
local b=aE.blocks[me.id]
local cX=b.L
local s=aE.shift[cX+1]or{x=0,z=0}
aE.shift[cX+1]={x=s.x+me.shiftX,z=s.z+me.shiftZ}
G.lay(aE,me.id,me.carryL,me.slot,me.fine)
local need=aK.gust>G.frames()and K.GUST_MARGIN or 0
local fu,_,kk=G.stable(aE,nil,need)
ok,k=fu,kk
end
OF.gamemodes.round_sound(SOUND_ACTION_TERRAIN_LANDING or SOUND_GENERAL_BOX_LANDING)
if ok then
aa("p",{L=me.carryL,s=me.slot,o=me.fine})
else
aa("f",{o=me.off,fl=k or 0})
end
end
end
if me.phase~="sent"and G.frames()>=aK.deadline then
if me.phase=="carry"or me.phase=="drop"then
aa("p",{L=me.carryL,s=me.slot,o=me.fine})
else
aa("t",{o=me.id~=nil and me.off or nil})
end
end
return true
end
function G.send_stream()
local me=S.me
if me==nil or me.phase=="sent"or J()%K.STREAM_EVERY~=0 then return end
local data={ofp=K.PACKET_STREAM,t=me.t,v=me.ver,b=me.id or 0,sl=me.sel or 0,
o=floor(me.off),h=floor(me.hand),st=floor((me.strain or 0)*100)+(me.sliding and 1000 or 0),x=floor(me.shiftX*10),
z=floor(me.shiftZ*10),p=me.phase,y=S.cam~=nil and floor(S.cam.yaw)or 0,
s=me.slot or 0,f=floor(me.fine or 0),cl=me.carryL or 0,g=R()or 0}
if type(OF.packet_stamp)=="function"then OF.packet_stamp(data)end
if OF.util.asks(OF.util,"send_area_unreliable")then OF.util.send_area_unreliable(data)end
end
function G.hear_stream(d)
local gH=OF.util.local_from_global(d.g)
if gH==nil or gH==0 then return end
local hR=G.tower(d.t)
if hR==nil or hR.mover~=d.g then return end
S.views[d.t]={ver=d.v,id=d.b>0 and d.b or nil,sel=d.sl>0 and d.sl or nil,off=d.o,hand=d.h,
strain=((d.st or 0)%1000)/100,sliding=(d.st or 0)>=1000,shiftX=(d.x or 0)/10,shiftZ=(d.z or 0)/10,phase=d.p,yaw=d.y,
slot=d.s>0 and d.s or nil,fine=d.f,carryL=d.cl>0 and d.cl or nil,at=J()}
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(K.PACKET_STREAM,{round=true,fields={g="gi",t="int",v="int",b="int",sl="int",
o="int",h="int",st="int",x="int",z="int",p="str",y="int",s="int",f="int",
cl="int"}},function(data)
if OF.gamemodes.current()~=G.mode then return end
G.hear_stream(data)
end)
end
local mode={
key="plankpanic",
name="Plank Panic",
blurb="pull a plank from the wooden tower and lay it on top - do not be the one who topples it",
how="On your turn pick a plank below the top full level; A grabs it.\n"
.."Stick up pushes, down pulls; tilt it a little to test - a loose plank slides.\n"
.."A tight one needs the stick held full, and drags what it carries along.\n"
.."Test any plank - B lets it go where the hand left it.\n"
.."Once it is out, lay it on top: the stick picks the slot, A lays it.\n"
.."Whoever topples the tower is out. L / R turn the view.\n"
.."Out? D-pad up sends a gust at another tower.",
aims={[K.ROLE]="Take planks and lay them on top without toppling the tower.",
[K.OUT]="You toppled it - watch, and send your gust (D-pad up)."},
minPlayers=1,
maps=K.MAPS,
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
fixedCamera=true,
idleExempt=true,
hearsAll=true,
noNametags=true,
defaultLimit=420,
music=SEQ_LEVEL_WATER,
teams=false,
options={
{key="towers",name="Towers",
help="how the players share the towers",
choices={
{key="auto",name="four to a tower",help="a tower for every four players, four at most"},
{key="one",name="one tower",help="everybody takes turns at the same tower"},
}},
{key="die",name="Colour die",
help="whether a die picks the colour of the plank to take",
choices={
{key="off",name="off",help="any plank you dare"},
{key="on",name="on",help="the die's colour, or any on the joker - one point more"},
}},
{key="fuse",name="Fuse",
help="a hidden fuse at every tower, like a hot potato",
choices={
{key="off",name="off",help="take your time (the turn clock still runs)"},
{key="on",name="on",help="whoever is on the move when it goes loses 3"},
}},
{key="after",name="After a fall",
help="what toppling a tower costs",
choices={
{key="out",name="out",help="whoever toppled it is out; last one standing wins"},
{key="rebuild",name="minus five",help="the tower is built again and play goes on"},
}},
{key="clock",name="Turn clock",
help="how long a move may take",
choices={
{key="mid",name="30 seconds",help="the usual"},
{key="short",name="20 seconds",help="quick hands"},
{key="long",name="45 seconds",help="careful hands"},
}},
},
}
G.mode=mode
function mode.setup(players)
local cj={}
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE)
if entry.np~=nil then cj[#cj+1]=entry.np.globalIndex end
end
local ck=G.tower_count(#cj,OF.gamemodes.option_now("towers"))
OF.util.publish(K.SEAT_KEY,G.deal(cj,ck))
OF.util.publish(K.GOT_KEY,string.rep("b4",16))
OF.util.publish(K.TOK_KEY,string.rep("0",16))
for t=1,K.MAX_TOWERS do
OF.util.publish(K.T_KEYS[t],"")
OF.util.publish(K.B_KEYS[t],"")
end
H.towers,H.tokens,H.lastWord={},{},{}
H.pending=ck
H.started=#cj
return true
end
mode.leadPin={
keys=function()return{K.AR_KEY}end,
run=function()G.measure()end,
take=function()G.host_deal()end,
}
function G.host_deal()
local cl=H.pending or G.tower_count(#OF.gamemodes.with_role(K.ROLE),OF.gamemodes.option_now("towers"))
local turn=K.TURN[OF.gamemodes.option_now("clock")or"mid"]or K.TURN.mid
local seed=math.random(1,999999)
OF.util.publish(K.AT_KEY,string.format("%.0f %.0f %.0f %.0f %.0f %.0f",seed,cl,
OF.gamemodes.option_now("die")=="on"and 1 or 0,OF.gamemodes.option_now("fuse")=="on"and 1 or 0,
OF.gamemodes.option_now("after")~="rebuild"and 1 or 0,turn))
local at=G.at()
for t=1,cl do G.host_open(t,at)end
end
function mode.pin()
G.host_deal()
OF.util.publish(K.AR_KEY,nil)
G.measure()
end
local function aV()
S.centres,S.me,S.cam,S.watch=nil,nil,nil,nil
S.views,S.falls,S.said={},{},{}
S.stick={x=0,y=0,held=0}
S.gustAim=nil
G.forget_cache()
end
G.forget=aV
function mode.on_start()
aV()
OF.util.publish_row(0,"ofScore",0)
end
function mode.late_join(aW)
OF.gamemodes.set_role(aW,K.ROLE)
local gI=gNetworkPlayers[aW]
local at=G.at()
local dM=at~=nil and at.towers or H.pending or 1
if gI~=nil and OF.util.is_host()then G.seat_arrival(gI.globalIndex,dM)end
return K.ROLE
end
mode.seat={
take=function(b2)
local g=OF.gamemodes.global_of(b2)
if g==nil or g<0 or g>15 then return nil end
local cY=G.seat_of(g)
local s=gGlobalSyncTable[K.SEAT_KEY]
if OF.util.is_host()and cY~=nil and type(s)=="string"and#s==16 then
OF.util.publish(K.SEAT_KEY,s:sub(1,g).."-"..s:sub(g+2))
end
return cY
end,
give=function(aX,kept,fv)
if fv~="back"then return end
local at=G.at()
local g=OF.gamemodes.global_of(aX)
local s=gGlobalSyncTable[K.SEAT_KEY]
if at==nil or g==nil or g<0 or g>15 or type(s)~="string"or#s~=16 then return end
if OF.gamemodes.role(aX)==K.OUT then return end
local t=tonumber(kept)
if t~=nil and t>=1 and t<=at.towers then
OF.util.publish(K.SEAT_KEY,s:sub(1,g)..tostring(floor(t))..s:sub(g+2))
else
G.seat_arrival(g,at.towers)
end
end,
}
function mode.rejoin_zero(b3)
local g=OF.gamemodes.global_of(b3)
if g==nil or g<0 or g>15 or not OF.util.is_host()then return end
local p=G.points_g(g)
if p~=0 then G.ledger_add(g,-p)end
end
function mode.scenery()
local at=G.at()
if OF.gamemodes.state()==OF.gamemodes.OFF or at==nil or G.centres()==nil
or not OF.util.round_screen()then
G.clear_world()
G.let_camera_go()
return
end
G.build_tables()
for t=1,at.towers do bZ(t)end
for t=at.towers+1,K.MAX_TOWERS do
for id,o in pairs(S.objs[t]or{})do aC(o)end
S.objs[t]=nil
end
ci()
G.hold_camera()
end
function G.seat_spot(t,g)
local c=G.centres()
local hJ=G.tower(t)
if c==nil or c[t]==nil then return nil end
local cZ=G.seated(t)
local i,n=1,ad(1,#cZ)
for k,s in ipairs(cZ)do if s==g then i=k end end
local a=2*math.pi*(i-0.5)/n+math.pi/4
local r=K.SEAT_R
if hJ~=nil and hJ.mover==g and hJ.phase=="p"then
local yaw=nil
if g==R()and S.cam~=nil then yaw=S.cam.yaw
elseif S.views[t]~=nil then yaw=S.views[t].yaw end
if yaw~=nil then a,r=yaw*math.pi/0x8000,K.SEAT_R-80 end
end
local x,z=c[t].x+math.sin(a)*r,c[t].z+math.cos(a)*r
local face=floor(math.atan(c[t].x-x,c[t].z-z)*0x8000/math.pi)
return{x=x,y=c[t].y-K.STAND_TOP,z=z,yaw=face}
end
function mode.before_mario_update(m)
if m.playerIndex~=0 or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local c=m.controller
if c==nil or G.at()==nil or G.centres()==nil then return end
local g=R()
local t=G.seat_of(g)
local has=OF.util.has_flag
if t~=nil then
G.my_move(m)
local bt=G.seat_spot(t,g)
if bt~=nil then
m.pos.x,m.pos.y,m.pos.z=bt.x,bt.y,bt.z
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.y=bt.yaw
if m.action~=ACT_IDLE and(m.action==ACT_WALKING or m.action==ACT_JUMP or m.action==ACT_PUNCHING
or m.action==ACT_CROUCHING or m.action==ACT_FREEFALL)then
set_mario_action(m,ACT_IDLE,0)
end
end
else
local at=G.at()
if has(c.buttonPressed or 0,L_TRIG or 0x20)then S.watch=((S.watch or 1)-2)%at.towers+1 end
if has(c.buttonPressed or 0,R_TRIG or 0x10)then S.watch=(S.watch or 1)%at.towers+1 end
end
if(S.me==nil or S.me.phase=="sent")and S.cam~=nil then
local bu=false
if has(c.buttonDown or 0,L_CBUTTONS or 0x2)then S.cam.goalYaw=(S.cam.goalYaw+0x300)%0x10000;bu=true end
if has(c.buttonDown or 0,R_CBUTTONS or 0x1)then S.cam.goalYaw=(S.cam.goalYaw-0x300)%0x10000;bu=true end
if bu then S.cam.free=J()+90 end
end
local es=gGlobalSyncTable[K.TOK_KEY]
local mine=type(es)=="string"and tonumber(es:sub((g or 0)+1,(g or 0)+1))or 0
if t~=nil and(mine or 0)>0 and(S.me==nil or S.me.phase=="sent")then
local at=G.at()
local am={}
for k=1,at.towers do if k~=t then am[#am+1]=k end end
if#am>0 then
local i=1
for n,k in ipairs(am)do if k==S.gustAim then i=n end end
if has(c.buttonPressed or 0,R_TRIG or 0x10)then i=i%#am+1 end
if has(c.buttonPressed or 0,L_TRIG or 0x20)then i=(i-2)%#am+1 end
S.gustAim=am[i]
else
S.gustAim=nil
end
elseif t==nil then
S.gustAim=G.my_tower()
end
if has(c.buttonPressed or 0,U_JPAD or 0x0800)and(mine or 0)>0 then
if S.gustAim~=nil and S.gustAim~=t then
a6({ofp=K.PACKET_GUST,t=S.gustAim})
OF.gamemodes.cue("chime",nil,"ppgust")
else
say("There is no other tower to send a gust at.")
end
end
OF.input.take(m,OF.input.ALL_BUT_START)
c.stickX,c.stickY,c.stickMag=0,0,0
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
G.send_stream()
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if G.centres()==nil then
if gGlobalSyncTable[K.AR_KEY]==nil and not OF.gamemodes.room_by_lead()then G.measure()end
if G.frames()>90 then OF.gamemodes.abandon("Plank Panic is played on The Plate - its floor was not found.")end
return
end
G.host_tick()
local at=G.at()
if at~=nil and at.out and(H.started or 0)>=2 then
local left=OF.gamemodes.with_role(K.ROLE)
local bI=false
for t=1,at.towers do
local hK=H.towers[t]
if hK~=nil and hK.phase=="f"and G.frames()-hK.fallAt<K.FALL_FRAMES then bI=true end
end
if#left<=1 and not bI then
local name=left[1]~=nil and left[1].np.name or nil
if name~=nil then
OF.gamemodes.finish(OF.lang.fill("@ is the last one standing at the planks.",name),name,name)
else
OF.gamemodes.finish("Every tower came down - nobody is left.")
end
end
end
end
function mode.still_winnable()
return#OF.gamemodes.with_role(K.ROLE)>=1
end
function mode.terms()
local at=G.at()
if at~=nil and not at.out then return OF.lang.t("the most points at the clock - a fall costs five")end
return OF.lang.t("whoever topples a tower is out - the last one standing wins")
end
function mode.standing(b4)
return tostring(G.points_of(b4))
end
function mode.on_timeout()
local list=OF.gamemodes.with_role(K.ROLE)
local at=G.at()
if not(at~=nil and at.out and#list>0)then
for _,e in ipairs(OF.gamemodes.with_role(K.OUT))do list[#list+1]=e end
end
local best,names=OF.gamemodes.best_of(list,function(entry)return G.points_of(entry.localIndex)end,false)
if best==nil then
OF.gamemodes.finish("Time - nobody played a plank.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill((best==1 and"Time - a draw at 1 point."or"Time - a draw at @ points."),tostring(best)))
else
OF.gamemodes.finish(OF.lang.fill((best==1 and"@ won with 1 point."or"@ won with @ points."),names[1],tostring(best)),names[1],names[1])
end
end
local function cz(gP,at,me)
if gP.phase=="f"then return OF.lang.t("The tower came down!"),"bad"end
if gP.phase=="x"then return OF.lang.t("Nobody at this tower"),"mute"end
if gP.mover==R()then
if me~=nil and me.phase=="push"then return OF.lang.t("Stick up pushes, down pulls - B lets go"),"accent"end
if me~=nil and me.phase=="carry"then return OF.lang.t("Stick picks the slot, A lays it on top"),"accent"end
return OF.lang.t("Your move: pick a plank, A grabs it"),"accent"
end
local gJ=OF.util.local_from_global(gP.mover)
local gK=gJ~=nil and gNetworkPlayers[gJ]or nil
local name=gK~=nil and gK.name or"?"
return OF.lang.fill("@ is on the move",name),"accent"
end
function mode.hud()
local at=G.at()
local Hd=OF.hud
if at==nil or Hd==nil or not OF.util.asks(Hd,"plate")or not OF.util.asks(Hd,"state_line")then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local sw,d9=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local t=G.my_tower()
local bJ,c7=nil,nil
if t~=nil then bJ,c7=G.view(t)end
local now=G.frames()
local rows={}
if bJ~=nil then
local text,fw=cz(bJ,at,S.me)
local left=bJ.phase=="p"and ad(0,math.ceil((bJ.deadline-now)/30))or nil
Hd.state_line("pptower",text,{prio=70,tone=fw,figure=left,
urgent=left~=nil and left<=5,colour=bJ.phase=="f"})
if bJ.phase=="f"and S.fallSaid~=bJ.epoch then
S.fallSaid=bJ.epoch
if OF.util.asks(Hd,"banner")then Hd.banner("roundstate",OF.lang.t("TIMBER!"),nil,{quiet=true})end
end
if bJ.phase=="p"and bJ.dice>=1 then
local word=bJ.dice==K.JOKER and OF.lang.t("Die: joker - any plank")
or OF.lang.fill("Die: @",OF.lang.t(K.COLOURS[bJ.dice]))
rows[#rows+1]={word,"ink",bJ.dice==K.JOKER and{240,240,240}or K.COLOUR_RGB[bJ.dice]}
end
if bJ.phase=="p"and at.fuse and bJ.fuse>0 then
local et=(bJ.fuse-now)<10*30
rows[#rows+1]={et and OF.lang.t("The fuse hisses!")or OF.lang.t("The fuse burns"),et and"bad"or"ink"}
local gL=N(floor((bJ.fuse-now)/30),4,30)
if J()%gL==0 then OF.gamemodes.round_sound_throttled("ppfuse",3,SOUND_GENERAL_SHORT_STAR or SOUND_MENU_CHANGE_SELECT,nil)end
end
if c7~=nil and c7.phase=="push"then
local ea=N(c7.strain or 0,0,1)
local word,b5=OF.lang.t("Pushing..."),"ink"
if c7.sliding then word,b5=OF.lang.t("It slides"),"good"
elseif ea>=0.95 then word,b5=OF.lang.t("It holds - the tower takes the force"),"bad"
elseif ea>0.6 then word,b5=OF.lang.t("It holds fast"),"warn"end
rows[#rows+1]={word,b5,nil,ea,c7.sliding and"good"or(ea>0.6 and"bad"or"accent")}
end
if bJ.gust>now then rows[#rows+1]={OF.lang.t("A gust blows at this tower!"),"bad"}end
end
local g=R()
local eu=gGlobalSyncTable[K.TOK_KEY]
local mine=(type(eu)=="string"and g~=nil)and tonumber(eu:sub(g+1,g+1))or 0
if(mine or 0)>0 and S.gustAim~=nil then
rows[#rows+1]={OF.lang.fill("Gusts @ - D-pad up blows one at tower @",tostring(mine),tostring(S.gustAim)),"ink"}
end
if#rows>0 then
local pad,cm=Hd.S.s3,18
local bd=30
local cn=0
local w=0
for _,r in ipairs(rows)do
local rw=Hd.ink_width(r[1],"body")+(r[3]~=nil and cm+Hd.S.s2 or 0)
if r[4]~=nil then cn=240 end
w=ad(w,rw,cn)
end
w=floor(min(w+2*pad,sw-2*Hd.MARGIN))
local h=pad*2
for _,r in ipairs(rows)do h=h+bd+(r[4]~=nil and 14 or 0)end
local x=floor((sw-w)/2)
local y=floor(d9-Hd.MARGIN-h)
if OF.util.asks(OF.util,"in_round_corner")and OF.util.in_round_corner(x,y,w,h)then
local _,top=OF.util.round_meter_box(sw,d9)
y=floor(top-2*d9/240-h-1)
end
Hd.plate(x,y,w,h,{alpha=0.94,strip="accent"})
local cy=y+pad
for _,r in ipairs(rows)do
local eb=x+pad
if r[3]~=nil then
Hd.rect(eb,cy+(bd-cm)/2,cm,cm,r[3],255)
eb=eb+cm+Hd.S.s2
end
Hd.text_mid(r[1],eb,cy+bd/2,"body",r[2],255)
cy=cy+bd
if r[4]~=nil then
local mw=w-2*pad
Hd.rect(x+pad,cy,mw,8,"shade",200)
Hd.rect(x+pad,cy,floor(mw*r[4]),8,r[5],255)
cy=cy+14
end
end
end
local b6=OF.gamemodes.score_board(K.ROLE,G.points_of)
if OF.util.asks(OF.gamemodes,"board_cap")then
b6=OF.gamemodes.board_cap(b6,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(sw*0.03,d9*0.24,OF.lang.t("Points"),b6,{width=200,column=150})
end
function mode.cleanup()
G.clear_world()
G.let_camera_go()
if OF.util.is_host()then
for _,k in ipairs({K.SEAT_KEY,K.AT_KEY,K.GOT_KEY,K.TOK_KEY,K.AR_KEY})do OF.util.publish(k,nil)end
for t=1,K.MAX_TOWERS do
OF.util.publish(K.T_KEYS[t],nil)
OF.util.publish(K.B_KEYS[t],nil)
end
end
aV()
H.towers,H.tokens={},{}
return true
end
mode.forget=aV
OF.gamemodes.hook("plankpanic",HOOK_UPDATE,function()
if OF.gamemodes==nil or OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local p=G.points_g(R())
local row=gPlayerSyncTable[0]
if row~=nil and row.ofScore~=p then OF.util.publish_row(0,"ofScore",p)end
end)
OF.gamemodes.hook("plankpanic",HOOK_MARIO_UPDATE,function(m)
if OF.gamemodes==nil or OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local fB=gNetworkPlayers[m.playerIndex]
if fB==nil then return end
local t=G.seat_of(fB.globalIndex)
local hL=t~=nil and G.tower(t)or nil
if hL~=nil and hL.mover==fB.globalIndex and hL.phase=="p"and m.action==ACT_IDLE then
OF.util.optional("set_mario_animation",nil,m,CHAR_ANIM_FIRST_PERSON or CHAR_ANIM_IDLE_HEAD_CENTER or 0)
end
end)
function G.ready()return true end
mode.contract={
syncKeys={"ofM_PpAr","ofM_PpAt","ofM_PpB1","ofM_PpB2","ofM_PpB3","ofM_PpB4","ofM_PpGot","ofM_PpSeat","ofM_PpT1","ofM_PpT2","ofM_PpT3","ofM_PpT4","ofM_PpTok"},
leaves=function(_,_)end,
endStats={},
controls={
{button="Stick",text="pick a plank - push or pull it"},
{button="A",text="grab a plank - lay it on top"},
{button="B",text="let the plank go where it is"},
{button="L",text="turn the view left"},
{button="R",text="turn the view right"},
{button="D-pad up",text="out: send a gust at another tower"},
},
rules="On your turn take a plank from below the top full level and lay it on top. Whoever topples the tower is out; the last one standing wins.",
}
OF.gamemodes.register(mode)
