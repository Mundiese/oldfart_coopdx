OF=OF or{}
OF.billiards=OF.billiards or{}
local G=OF.billiards
local J=OF.machines
local N=OF.ballsim
local floor,ag,min,ah,bh,a5,bi,pi=math.floor,math.max,math.min,math.sqrt,math.abs,math.sin,math.cos,math.pi
G.DIM={halfL=150,halfW=75,ballR=4.5,capC=9.5,capS=9.5,mouthC=10,mouthS=10.5,rail=16,top=78,cushionH=5}
local D=G.DIM
G.TABLES=4
G.KEY="ofBl"G.SWING=44
G.V0,G.V1=50,640
G.AIM_FAST=0.035
G.AIM_CURVE=2.2
G.AIM_DEAD=6
G.AIM_FINE=0.12
G.STAND_OUT=58
G.AIM_LEAST=20
G.HOST_LEAST=8
G.OVER_SECS=7
G.LEFT_SECS=2
G.EMPTY_SECS=6
G.WIN_COINS=3
G.RUN_LIST=2
G.SOUNDS={cue={file="sound/of_cg_cue.ogg",gain=0.9,fallback="SOUND_ACTION_HIT_2"},click={file="sound/of_cg_click.ogg",gain=0.8,fallback="SOUND_GENERAL_BOX_LANDING"},rail={file="sound/of_cg_rail.ogg",gain=0.7,fallback="SOUND_ACTION_BOUNCE_OFF_OBJECT"},pocket={file="sound/of_cg_pocket.ogg",gain=0.9,fallback="SOUND_GENERAL_COIN_DROP"},rack={file="sound/of_cg_rack.ogg",gain=0.8,fallback="SOUND_GENERAL_BOX_LANDING"},win={file="sound/of_ct_win.ogg",gain=0.9,fallback="SOUND_MENU_STAR_SOUND"},}G.SOUND_NAMES={"cue","click","rail","pocket","rack","win"}G.BALL_GEO={}for k=0,15 do G.BALL_GEO[k+1]="of_cg_ball_"..k.."_geo"end
local function solid(c3)return c3>=1 and c3<=7 end
local function b9(c4)return c4>=9 and c4<=15 end
local function ad(c5,g)if g=="solid"then return solid(c5)end
if g=="stripe"then return b9(c5)end
return false
end
G.of_group=ad
G.KEYS={"ofBl1","ofBl2","ofBl3","ofBl4"}
local function bC(n)return G.KEYS[n]or(G.KEY..n)end
function G.pack(t)
local eX=string.format("%.0f,%.0f,%.0f,%.0f",t.scores[1],t.scores[2],t.scores[3],t.scores[4])
local sides={}for s=1,4 do sides[s]=t.sides[s]or"-"end
local ca="-"if t.ph=="R"and t.shot~=nil then
ca=string.format("%.0f,%.0f,%.0f,%.0f,%.0f",t.shot.dx,t.shot.dz,t.shot.v,t.shot.spin,t.shot.eng or 0)end
local c6="-"if t.ph=="A"and t.cpuAim~=nil then c6=string.format("%.0f:%.0f",t.cpuAim.a16,t.cpuAim.p100)end
return string.format("%.0f|%s|%s|%s|%.0f|%.0f|%s|%s|%.0f|%s|%s|%s|%.0f:%.0f|%s",t.ser%1000,t.ph,t.game,table.concat(sides),t.shooter or 0,t.inhand and 1 or 0,t.groups,eX,min(99,t.run or 0),t.balls,ca,t.said or"-",t.cpuLvl or 0,t.cpuSeat or 0,c6)end
function G.parse(s)if type(s)~="string"then return nil end
local f={}for part in string.gmatch(s.."|","([^|]*)|")do f[#f+1]=part end
if#f<12 then return nil end
local t={ser=tonumber(f[1]),ph=f[2],game=f[3],sides={},shooter=tonumber(f[5])or 0,inhand=f[6]=="1",groups=f[7],scores={},run=tonumber(f[9])or 0,balls=f[10],said=f[12]}for s=1,4 do
local c=string.sub(f[4],s,s)t.sides[s]=(c~="-"and c~="")and c or nil
end
local k=0
for v in string.gmatch(f[8],"%-?%d+")do k=k+1;t.scores[k]=tonumber(v)end
for s=k+1,4 do t.scores[s]=0 end
local dx,dz,v,eY,en=string.match(f[11],"^(%-?%d+),(%-?%d+),(%d+),(%-?%d+),?(%-?%d*)$")if dx~=nil then t.shot={dx=tonumber(dx),dz=tonumber(dz),v=tonumber(v),spin=tonumber(eY),eng=tonumber(en)or 0}end
local eZ,e_=string.match(f[13]or"","^(%d+):(%d+)$")t.cpuLvl,t.cpuSeat=tonumber(eZ)or 0,tonumber(e_)or 0
if t.cpuSeat==0 then t.cpuSeat=nil end
local dY,e0=string.match(f[14]or"","^(%d+):(%d+)$")if dY~=nil then t.cpuAim={a16=tonumber(dY),p100=tonumber(e0)}end
t.pos=N.pool_unpack(D,t.balls)if t.ser==nil or t.pos==nil then return nil end
return t
end
local V={}G.V=V
function G.view(n)
local v=V[n]if v==nil then
v={raw=nil,t=nil,anim=nil,animSer=nil,draw={}}V[n]=v
end
local raw=gGlobalSyncTable[bC(n)]if raw~=v.raw then
v.raw=raw
local t=G.parse(raw)if t~=nil then
if v.t==nil or v.t.ser~=t.ser then v.changedAt=J.now()end
v.t=t
end
end
return v
end
function G.balls(v)if v.anim~=nil and v.anim.moving then
local out={}for k=1,16 do
local b=v.anim.b[k]out[k]=b.on and{b.x,b.z}or false
end
return out,true
end
return v.t~=nil and v.t.pos or nil,false
end
local Hs={}G.Hs=Hs
local function a0()return N.pool_pack(N.pool_world(D,N.rack(D)))end
local function aC(n)
local t={n=n,ser=(Hs[n]~=nil and Hs[n].ser or 0)+1,ph="L",game=Hs[n]~=nil and Hs[n].game or"8",sides={},order={},idx={},shooter=0,inhand=false,groups="0",scores={0,0,0,0},run=0,balls=a0(),said="-",phAt=J.now(),brk=true,cpuLvl=Hs[n]~=nil and Hs[n].cpuLvl or G.CPU_DEFAULT or 2,cpuSeat=nil}Hs[n]=t
return t
end
function G.publish(n)
local t=Hs[n]if t==nil then return false end
t.ser=t.ser+1
t.phAt=J.now()
OF.util.publish(bC(n),G.pack(t))return true
end
function G.seated(n)
local out={}
local dZ=G.def
for i=0,(MAX_PLAYERS or 16)-1 do
local m,np=gMarioStates[i],gNetworkPlayers[i]if m~=nil and np~=nil and np.connected and dZ.act~=nil then
local an,cb=J.station_of(i)if an~=nil and an==G.spot_of(n)and out[cb]==nil then out[cb]=i end
end
end
return out
end
local function av(k)
local out=G.seated(k)
local t=Hs[k]if t~=nil and t.cpuSeat~=nil and t.ph~="L"and out[t.cpuSeat]==nil then out[t.cpuSeat]=-1 end
return out
end
G.seated_cpu=av
local a6,aU={},{}
function G.spot_of(k)if a6[k]==nil then
for _,row in ipairs(J.SPOTS)do
if row.kind=="billiards"and row.key=="billiards"..k then a6[k]=row.n;aU[row.n]=k end
end
end
return a6[k]end
function G.table_of(n)if aU[n]==nil then for k=1,G.TABLES do G.spot_of(k)end end
return aU[n]end
local function aD(t,bq,cc)
local list=t.order[bq]if list==nil or#list==0 then return nil end
for _=1,#list do
t.idx[bq]=(t.idx[bq]or 0)%#list+1
local cd=list[t.idx[bq]]if cc[cd]~=nil then return cd end
end
return nil
end
local function other(dp)return dp=="a"and"b"or"a"end
local function O(t,dq)if t.groups=="0"then return nil end
local bD=t.groups=="S"if dq=="a"then return bD and"solid"or"stripe"end
return bD and"stripe"or"solid"end
local function bS(c7,c8)return c7[c8+1]~=false and c7[c8+1]~=nil end
local function ai(d_,g)
local n=0
for ce=1,15 do
if ce~=8 and ad(ce,g)and bS(d_,ce)then n=n+1 end
end
return n
end
local function ay(list,name)
local e1=OF.rng
local n=#list
if n<2 then return list end
local k=(e1~=nil and type(e1.int)=="function")and e1.int(name,0,n-1)or(math.random(1,n)-1)
local out={}for i=1,n do out[i]=list[(i-1+k)%n+1]end
return out
end
G.random_rotate=ay
function G.host_start(n,game)
local aB=G.seated(n)
local T={}for s=1,4 do if aB[s]~=nil then T[#T+1]=s end end
if#T==0 then return false end
local bE=#T
local bF=Hs[n]~=nil and Hs[n].cpuLvl or 0
local aj=nil
if bF>0 and bE==1 then
for s=1,4 do if aB[s]==nil and aj==nil then aj=s end end
if aj~=nil then
T[#T+1]=aj
aB[aj]=-1
table.sort(T)end
end
T=ay(T,"mcbilliards")
local t=aC(n)t.cpuLvl,t.cpuSeat=bF,aj
t.game=(#T>=2 and game=="8")and"8"or"P"if t.game=="8"then
t.order={a={},b={}}for k,s in ipairs(T)do
local bT=(k%2==1)and"a"or"b"t.sides[s]=bT
t.order[bT][#t.order[bT]+1]=s
end
t.idx={a=0,b=0}t.turnSide="a"t.shooter=aD(t,"a",aB)else
t.order={p=T}t.idx={p=0}for _,s in ipairs(T)do t.sides[s]="p"end
t.turnSide="p"t.shooter=aD(t,"p",aB)end
t.players=bE
t.ph,t.brk,t.said="A",true,"R0"t.balls=a0()G.publish(n)return true
end
local function aw(t,a7,dr)
local dt=a7[t.shooter]if dt~=nil and dt>=0 and(t.run or 0)>=G.RUN_LIST and OF.util.asks(OF.cabinet,"host_hi")then
pcall(OF.cabinet.host_hi,"billiards",dt,t.run)end
t.run=0
local br=t.game=="8"and other(t.turnSide)or"p"
local bU=aD(t,br,a7)if bU==nil and t.game=="8"then
br=t.turnSide
bU=aD(t,br,a7)end
t.turnSide,t.shooter=br,bU or 0
t.inhand=dr and true or false
end
local function finish(t,bG,bj)t.ph="O"t.winners=bj
if(t.players or 1)>=2 then
for _,du in ipairs(bj)do
local dv=bG[du]if dv~=nil and dv>=0 then J.pay(dv,G.WIN_COINS)end
end
end
local dw=bG[t.shooter]if dw~=nil and dw>=0 and(t.run or 0)>=G.RUN_LIST and OF.util.asks(OF.cabinet,"host_hi")then
pcall(OF.cabinet.host_hi,"billiards",dw,t.run)end
end
local function ax(cf)
local x=-D.halfL/2
for k=0,40 do
for _,z in ipairs({0,12,-12,24,-24,36,-36,48,-48,60,-60})do
if N.free_at(D,cf,x-k*3,z,1)then cf[1]={x-k*3,z}return end
end
end
cf[1]={x,0}end
local function a8(cg)
local x=D.halfL/2
for k=0,60 do
if N.free_at(D,cg,x+k*2,0,9)then cg[9]={x+k*2,0}return end
end
cg[9]={x,0}end
function G.host_resolve(n,W)
local t=Hs[n]if t==nil or t.ph~="R"then return false end
local aN=av(n)
local before=N.pool_unpack(D,t.balls)
local aO={}for k=1,16 do aO[k]=W.b[k].on and{W.b[k].x,W.b[k].z}or false end
local U,ao=false,{}for _,k in ipairs(W.potted)do
if k==1 then U=true else ao[#ao+1]=k-1 end
end
local first=W.hit~=nil and(W.hit-1)or nil
local ap=t.shooter
local aV="M"
local keep=false
if t.game=="8"then
local aI=t.turnSide
local g=O(t,aI)
local az=g~=nil and ai(before,g)==0
local aJ=U or first==nil
if not aJ and not t.brk then
if g==nil then aJ=first==8
else aJ=not(ad(first,g)or(first==8 and az))end
end
local a2,own,any=false,0,0
for _,c9 in ipairs(ao)do
if c9==8 then a2=true
else
any=any+1
if g~=nil and ad(c9,g)then own=own+1 end
end
end
if a2 and t.brk then
a8(aO)a2=false
aV="E"end
if a2 then
local aE=(az and not aJ)and aI or other(aI)if U then ax(aO)end
t.balls=N.pool_pack(N.pool_world(D,aO))t.run=t.run+(aE==aI and 1 or 0)
local aW={}for _,s in ipairs(t.order[aE]or{})do aW[#aW+1]=s end
t.said=(aE==aI and"V"or"X")..ap
t.winSide=aE
finish(t,aN,aW)t.shot=nil
G.publish(n)return true
end
if g==nil and not t.brk and not aJ and any>0 then
local da=ao[1]==8 and ao[2]or ao[1]if da~=nil then
local ch=(aI=="a")==solid(da)t.groups=ch and"S"or"T"g=O(t,aI)own=0
for _,v in ipairs(ao)do if ad(v,g)then own=own+1 end end
end
end
if aJ then
aV=U and"S"or(first==nil and"N"or"W")elseif(t.brk and any>0)or own>0 or(g==nil and any>0)then
keep=true
aV=t.brk and"B"or"P"t.run=t.run+ag(own,(g==nil)and any or 0)end
if U then ax(aO)end
t.balls=N.pool_pack(N.pool_world(D,aO))t.brk=false
if not keep then aw(t,aN,aJ)end
else
local bH=0
for _,d0 in ipairs(ao)do bH=bH+(d0==8 and 3 or 1)end
local ci=t.shooter
if U then
bH=bH-1
ax(aO)end
t.scores[ci]=ag(0,(t.scores[ci]or 0)+bH)t.balls=N.pool_pack(N.pool_world(D,aO))t.brk=false
local left=0
for d3=1,15 do if aO[d3+1]then left=left+1 end end
if#ao>0 and not U then
keep=true
aV="P"t.run=t.run+#ao
else
aV=U and"S"or"M"end
if left==0 then
local best,aF=-1,{}for _,s in ipairs(t.order.p)do
local v=t.scores[s]or 0
if v>best then best,aF=v,{s}elseif v==best then aF[#aF+1]=s end
end
t.said="C"..ap
finish(t,aN,aF)t.shot=nil
G.publish(n)return true
end
if not keep then aw(t,aN,U)end
end
t.said=aV..ap
t.ph="A"t.shot=nil
G.publish(n)return true
end
function G.host_ask(g,fR,n,dA,a9,a,b)
local k=G.table_of(n)if k==nil then return false end
local t=Hs[k]or aC(k)if a9=="game"then
if t.ph~="L"then return false end
t.game=(a==1)and"P"or"8"G.publish(k)return true
end
if a9=="start"then
if t.ph~="L"then return false end
return G.host_start(k,t.game)end
if a9=="cpu"then
if t.ph~="L"then return false end
t.cpuLvl=((t.cpuLvl or 0)+1)%(#G.CPU_LEVELS+1)G.publish(k)return true
end
if t.ph~="A"or t.shooter~=dA then return false end
if a9=="place"then
if not t.inhand then return false end
local cj=N.pool_unpack(D,t.balls)
local x,z=a/N.POOL.QUANT-D.halfL,b/N.POOL.QUANT-D.halfW
if not N.free_at(D,cj,x,z,1)then return false end
cj[1]={x,z}t.balls=N.pool_pack(N.pool_world(D,cj))t.inhand=false
G.publish(k)return true
end
if a9=="shot"then
if J.now()-(t.phAt or 0)<G.HOST_LEAST then return false end
local cJ,power=floor(a)%0x10000,floor(b/100)
local ck,spin=floor(b%100/10)-4,floor(b%10)-4
if power<1 or power>100 or spin<-4 or spin>4 or ck<-4 or ck>4 then return false end
return G.host_shoot(k,t,cJ/0x10000*2*pi,power,spin,ck)end
return false
end
function G.host_shoot(k,t,db,power,spin,d4)t.shot={dx=floor(bi(db)*4096+0.5),dz=floor(a5(db)*4096+0.5),v=floor(G.V0+G.V1*power/100+0.5),spin=spin,eng=d4 or 0}if t.shot.dx==0 and t.shot.dz==0 then return false end
t.inhand=false
t.ph="R"G.publish(k)return true
end
G.CPU_LEVELS={{name="Easy",err=0.022,perr=0.14,cands=1,variants=1,runs=0,safeties=false,think=70},{name="Normal",err=0.011,perr=0.07,cands=4,variants=2,runs=4,safeties=true,think=50},{name="Hard",err=0.004,perr=0.03,cands=5,variants=3,runs=5,safeties=true,think=36},}G.CPU_DEFAULT=2
G.LEAVE_W={1.0,0.33,0.15}G.MISS=0.6
G.SAFE_BELOW=0.65
G.EVAL_SIGMA=0.012
local function ab(t,dc)
local out={}
local dB=t.turnSide
local g=t.game=="8"and O(t,dB)or nil
local b3=g~=nil and ai(dc,g)==0
for bI=1,15 do
if dc[bI+1]then
local ok
if t.game~="8"then ok=true
elseif t.brk then ok=true
elseif g==nil then ok=bI~=8
elseif b3 then ok=bI==8
else ok=ad(bI,g)end
if ok then out[#out+1]=bI end
end
end
return out
end
G.legal_balls=ab
local function X(d5,dC,dD,e2,e3,r,cK,cL)
local dx,dz=e2-dC,e3-dD
local L2=dx*dx+dz*dz
for k=1,16 do
local p=d5[k]if p and k~=cK and k~=cL then
local t=L2>0 and((p[1]-dC)*dx+(p[2]-dD)*dz)/L2 or 0
t=ag(0,min(1,t))
local ex,ez=dC+dx*t-p[1],dD+dz*t-p[2]if ex*ex+ez*ez<r*r then return false end
end
end
return true
end
local function bJ(dE)
local a=N.POOL.MU_R*N.POOL.G
return 1.4*ah(2*a*(dE*1.25+25))end
function G.cpu_candidates(t,aH,c)
local d6=D.ballR
local out={}c=c or aH[1]if not c then return out end
local bs=ab(t,aH)if t.brk then
local bt,d7=nil,1e9
for _,dd in ipairs(bs)do
local p=aH[dd+1]
local d=(p[1]-c[1])^2+(p[2]-c[2])^2
if d<d7 then bt,d7=dd,d end
end
if bt~=nil then
local p=aH[bt+1]out[1]={ang=math.atan(p[2]-c[2],p[1]-c[1]),power=100,spin=0,num=bt,score=1}end
return out
end
for _,bZ in ipairs(bs)do
local o=aH[bZ+1]for pk,d8 in ipairs(N.pockets(D))do
local d9,ea=d8[1]*0.97,d8[2]*0.94
local tx,tz=d9-o[1],ea-o[2]
local d2=ah(tx*tx+tz*tz)if d2>1 then
tx,tz=tx/d2,tz/d2
local gx,gz=o[1]-tx*2*d6,o[2]-tz*2*d6
local ux,uz=gx-c[1],gz-c[2]
local d1=ah(ux*ux+uz*uz)if d1>1 then
ux,uz=ux/d1,uz/d1
local cut=ux*tx+uz*tz
local b4=pk<=4 or bh(tz)>0.45
if cut>0.2 and b4 and X(aH,c[1],c[2],gx,gz,2*d6-0.2,1,bZ+1)and X(aH,o[1],o[2],d9,ea,2*d6-0.2,1,bZ+1)then
local vo=bJ(d2)
local vc=vo/(cut*(1+N.POOL.E_BALL)/2)vc=ah(vc*vc+2*N.POOL.MU_R*N.POOL.G*d1*1.6)
local power=J.clamp(floor((vc-G.V0)/G.V1*100+0.5),8,100)
local spin=cut>0.96 and-2 or 0
local score=cut*cut/(1+(d1+1.6*d2)/160)out[#out+1]={ang=math.atan(uz,ux),power=power,spin=spin,num=bZ,score=score,d1=d1,d2=d2,cut=cut,side=pk>4}end
end
end
end
end
table.sort(out,function(a,b)return a.score>b.score end)if#out==0 then
local best,eb=nil,1e9
for _,cl in ipairs(bs)do
local p=aH[cl+1]
local d=(p[1]-c[1])^2+(p[2]-c[2])^2
local clear=X(aH,c[1],c[2],p[1],p[2],2*d6-0.2,1,cl+1)if clear then d=d*0.25 end
if d<eb then best,eb=cl,d end
end
if best~=nil then
local p=aH[best+1]out[1]={ang=math.atan(p[2]-c[2],p[1]-c[1]),power=30,spin=0,num=best,score=0,safe=true}end
end
return out
end
function G.cpu_judge(t,de,W)
local aX,bu,any=false,false,0
for _,k in ipairs(W.potted)do
if k==1 then aX=true elseif k==9 then bu=true else any=any+1 end
end
local b_={}for _,ec in ipairs(ab(t,de))do b_[ec]=true end
local cm=aX or W.hit==nil or not b_[W.hit-1]if t.game~="8"then
if aX then return"foul"end
return(any>0 or bu)and"pot"or"safe"end
if bu and not t.brk then
local g=O(t,t.turnSide)if not cm and g~=nil and ai(de,g)==0 then return"win"end
return"lose"end
if cm then return"foul"end
if t.brk then return any>0 and"pot"or"safe"end
local g=O(t,t.turnSide)for _,k in ipairs(W.potted)do
local df=k-1
if df~=8 and(g==nil or ad(df,g))then return"pot"end
end
return"safe"end
local function aG(ed,c,dF,dG)
local W=N.pool_world(D,ed)
local dg=c.ang+(dF or 0)
local power=J.clamp(c.power*(1+(dG or 0)),1,100)N.pool_shot(W,floor(bi(dg)*4096+0.5),floor(a5(dg)*4096+0.5),floor(G.V0+G.V1*power/100+0.5),(c.spin or 0)/4,0)while N.pool_frame(W)do end
return W
end
G.cpu_sim=aG
local function a1(W)
local out={}for k=1,16 do local b=W.b[k]out[k]=b.on and{b.x,b.z}or false end
return out
end
function G.cpu_chance(c,cM)if c==nil or c.d1==nil then return 0 end
local half=(c.side and D.mouthS or D.mouthC*0.71)-0.5*D.ballR
local ee=math.atan(ag(0.3,half)/ag(c.d2,4))
local cn=ah(ag(0,1-c.cut*c.cut))
local ef=(cM or G.EVAL_SIGMA)*(c.d1+c.d2)/ag(c.d2,10)*(0.4+0.6*cn)return ag(0,min(1,ee/(2.5*ag(ef,1e-4))))end
function G.cpu_leave(t,dh,dH)if not dh[1]then return 0 end
local tt=setmetatable({turnSide=dH,brk=false},{__index=t})
local cN=G.cpu_candidates(tt,dh)
local ps={}for _,c in ipairs(cN)do if not c.safe then ps[#ps+1]=G.cpu_chance(c)end end
if#ps==0 then return 0.1 end
table.sort(ps,function(a,b)return a>b end)
local v=0
for i=1,3 do v=v+(ps[i]or 0)*G.LEAVE_W[i]end
return v
end
local function ak(name)
local e4=OF.rng
local function one()if e4~=nil and type(e4.int)=="function"then return(e4.int(name,0,2000)-1000)/1000 end
return math.random()*2-1
end
return(one()+one())/2
end
G.cpu_spread=ak
function G.cpu_variants(t,eg,L)
local a3=G.cpu_candidates(t,eg)
local out={}if t.brk then
local c=a3[1]if c~=nil then
for _,e5 in ipairs(L.runs>0 and{-0.015,0,0.015}or{0})do
out[#out+1]={ang=c.ang+e5,power=100,spin=0,num=c.num,brk=true}end
end
return out,a3
end
local n=0
for _,c in ipairs(a3)do
if c.safe then break end
n=n+1
if n>L.cands then break end
local list={{1.0,c.spin or 0},{1.25,c.spin or 0},{1.0,(c.cut or 0)>0.9 and 2 or-2}}for v=1,min(L.variants,#list)do
out[#out+1]={ang=c.ang,power=J.clamp(floor(c.power*list[v][1]+0.5),1,100),spin=list[v][2],num=c.num,cand=c}end
end
return out,a3
end
function G.cpu_safeties(t,b0)
local out={}
local c=b0[1]if not c then return out end
local e6=D.ballR
local list={}for _,co in ipairs(ab(t,b0))do
local o=b0[co+1]if X(b0,c[1],c[2],o[1],o[2],2*e6-0.2,1,co+1)then
list[#list+1]={num=co,d=(o[1]-c[1])^2+(o[2]-c[2])^2,o=o}end
end
table.sort(list,function(a,b)return a.d<b.d end)for i=1,min(3,#list)do
local e=list[i]
local base=math.atan(e.o[2]-c[2],e.o[1]-c[1])
local cut=math.asin(min(1,e6/ag(2*e6,ah(e.d))))for _,v in ipairs({{0,24},{cut,32},{-cut,32}})do
out[#out+1]={ang=base+v[1],power=v[2],spin=-1,num=e.num,safe=true}end
end
return out
end
function G.cpu_place(t,bk)
local eT=D.ballR
local best,eh=nil,-1
for _,cp in ipairs(ab(t,bk))do
local o=bk[cp+1]for _,pc in ipairs(N.pockets(D))do
local cq,cr=pc[1]*0.97-o[1],pc[2]*0.94-o[2]
local cO=ah(cq*cq+cr*cr)if cO>1 then
cq,cr=cq/cO,cr/cO
for _,back in ipairs({30,45,20,60})do
local x,z=o[1]-cq*(2*eT+back),o[2]-cr*(2*eT+back)if N.free_at(D,bk,x,z,1)and X(bk,o[1],o[2],pc[1],pc[2],2*eT-0.2,1,cp+1)and X(bk,x,z,o[1],o[2],2*eT-0.2,1,cp+1)then
local sc=1/(1+(cO+back)/160)if sc>eh then best,eh={x,z},sc end
break
end
end
end
end
end
if best~=nil then return best[1],best[2]end
for k=0,40 do
for _,z in ipairs({0,12,-12,24,-24,36,-36})do
local x=-D.halfL/2-k*3
if N.free_at(D,bk,x,z,1)then return x,z end
end
end
return-D.halfL/2,0
end
G.HOUSE_SHOW=40
function G.cpu_frame(k,t,f)if t==nil or t.ph~="A"or t.cpuSeat==nil or t.shooter~=t.cpuSeat then
if t~=nil then t.cpuPlan,t.cpuAim=nil,nil end
return
end
local L=G.CPU_LEVELS[t.cpuLvl or 0]if L==nil then return end
local ae=t.cpuPlan
if ae==nil or ae.ser~=t.ser then
ae={ser=t.ser,at=f}t.cpuPlan=ae
end
if f-ae.at<12 then return end
if ae.shot~=nil then
local cP=(G.CPU_LEVELS[t.cpuLvl or 0]or{}).think or 0
if f-ae.aimAt<G.HOUSE_SHOW or f-ae.at<cP then return end
local c=ae.shot
t.cpuPlan,t.cpuAim=nil,nil
G.host_shoot(k,t,c.ang,c.power,c.spin,0)return
end
local aA=N.pool_unpack(D,t.balls)if aA==nil then return end
if t.inhand then
local x,z=G.cpu_place(t,aA)aA[1]={x,z}t.balls=N.pool_pack(N.pool_world(D,aA))t.inhand=false
G.publish(k)ae.ser=t.ser
return
end
if ae.list==nil then
local dI,cQ=G.cpu_variants(t,aA,L)ae.list,ae.i,ae.best,ae.bestV=dI,0,nil,-1e9
ae.fallback=cQ[1]ae.safeList,ae.si,ae.bestSafe,ae.bestSafeV=nil,0,nil,-1e9
return true
end
if ae.i<#ae.list and L.runs>0 then
local v=ae.list[ae.i+1]if v.clean==nil then
local W=aG(aA,v,0,0)
local r=G.cpu_judge(t,aA,W)v.clean=r
v.leave=(r=="pot")and G.cpu_leave(t,a1(W),t.turnSide)or 0
v.ok,v.n=(r=="pot"or r=="win")and 1 or 0,1
v.win=r=="win"return true
end
if v.n<=L.runs then
local W=aG(aA,v,ak("mcbilliardsaim")*L.err*2,ak("mcbilliardspow")*L.perr*2)
local r=G.cpu_judge(t,aA,W)if r=="pot"or r=="win"then v.ok=v.ok+1 end
v.n=v.n+1
return true
end
v.p=v.ok/v.n
if v.brk then
v.value=v.p
else
v.value=v.p*((v.win and 3 or 1)+(v.leave or 0))-(1-v.p)*G.MISS
end
if v.value>ae.bestV then ae.best,ae.bestV=v,v.value end
ae.i=ae.i+1
return
end
local cR=ae.best~=nil and ae.best.p or 0
if L.safeties and not t.brk and cR<G.SAFE_BELOW then
if ae.safeList==nil then
ae.safeList=G.cpu_safeties(t,aA)return true
end
if ae.si<2*#ae.safeList then
ae.si=ae.si+1
local bl=ae.safeList[(ae.si+1)//2]
local W=aG(aA,bl,ak("mcbilliardsaim")*L.err*2,ak("mcbilliardspow")*L.perr*2)
local r=G.cpu_judge(t,aA,W)
local value
if r=="foul"or r=="lose"then value=-1.5
elseif r=="pot"or r=="win"then value=0.5
else value=-G.cpu_leave(t,a1(W),other(t.turnSide))*G.MISS end
bl.worth=(ae.si%2==1)and value or min(bl.worth or value,value)if ae.si%2==0 and bl.worth>ae.bestSafeV then ae.bestSafe,ae.bestSafeV=bl,bl.worth end
return true
end
end
local c=ae.best
if c==nil and L.runs==0 then c=ae.list[1]end
if ae.bestSafe~=nil and(c==nil or ae.bestSafeV>ae.bestV)then c=ae.bestSafe end
c=c or ae.fallback
if c==nil then
c={ang=0,power=20,spin=0}end
local ei=c.ang+ak("mcbilliardsaim")*L.err*2
local power=J.clamp(floor(c.power*(1+ak("mcbilliardspow")*L.perr*2)+0.5),1,100)
local di=floor(ei/(2*pi)*0x10000+0.5)%0x10000
ae.shot={ang=di/0x10000*2*pi,power=power,spin=c.spin or 0}ae.aimAt=f
t.cpuAim={a16=di,p100=power}G.publish(k)ae.ser=t.ser
return true
end
function G.house_takeover(k,t)if t==nil or t.cpuSeat==nil or t.ph~="A"then return false end
local bK=G.seated(k)
local s=t.cpuSeat
local to=bK[s]~=nil and s or nil
if to==nil then
for s2=1,4 do if to==nil and bK[s2]~=nil and t.sides[s2]==nil then to=s2 end end
if to==nil then return false end
t.sides[to],t.sides[s]=t.sides[s],nil
t.scores[to],t.scores[s]=t.scores[s],0
for _,list in pairs(t.order or{})do
for i,q in ipairs(list)do if q==s then list[i]=to end end
end
if t.shooter==s then t.shooter=to end
end
t.cpuSeat,t.cpuPlan,t.cpuAim=nil,nil,nil
t.said="H"..to
return true
end
local ba=0
function G.host_frame()
local f=J.now()for k=1,G.TABLES do
if Hs[k]==nil then
aC(k)G.publish(k)end
end
local first=f%G.TABLES
for i=0,G.TABLES-1 do
local k=(first+i)%G.TABLES+1
if G.cpu_frame(k,Hs[k],f)then break end
end
if f-ba<15 and f>=ba then return end
ba=f
for k=1,G.TABLES do
local t=Hs[k]if G.house_takeover(k,t)then G.publish(k)end
local aP=av(k)
local bL=false
for s=1,4 do if aP[s]~=nil and aP[s]>=0 and t.sides[s]~=nil then bL=true end end
if t.ph=="O"then
if f-t.phAt>G.OVER_SECS*30 then
local game=t.game
aC(k).game=game
G.publish(k)end
elseif t.ph~="L"then
if not bL then
t.emptyAt=t.emptyAt or f
if f-t.emptyAt>G.EMPTY_SECS*30 then
local game=t.game
aC(k).game=game
G.publish(k)end
else
t.emptyAt=nil
if t.ph=="A"and(t.shooter==0 or aP[t.shooter]==nil)then
t.goneAt=t.goneAt or f
if f-t.goneAt>G.LEFT_SECS*30 then
t.goneAt=nil
aw(t,aP,false)if t.shooter==0 then
local game=t.game
aC(k).game=game
else
t.said="M0"end
G.publish(k)end
else
t.goneAt=nil
end
end
end
end
end
local function aQ(k)
local n=G.spot_of(k)return n~=nil and J.spot(n)or nil
end
function G.tick()
local host=OF.util.is_host()
local here=OF.util.asks(OF.palace,"here")and OF.palace.here()if not host and not here then return end
local ej,fS,ek=J.cam_pos()for k=1,G.TABLES do
local v=G.view(k)
local t=v.t
if t~=nil and t.ph=="R"and t.shot~=nil and v.animSer~=t.ser then
v.animSer=t.ser
v.anim=N.pool_world(D,t.pos)N.pool_shot(v.anim,t.shot.dx,t.shot.dz,t.shot.v,t.shot.spin/4,(t.shot.eng or 0)/4)v.resolved=false
v.heardCue=false
end
if v.anim~=nil and v.anim.moving then
N.pool_frame(v.anim)
local cS=here and aQ(k)or nil
if cS~=nil and(cS.x-ej)^2+(cS.z-ek)^2<J.NEAR*J.NEAR then
G.sounds(cS,v)end
v.anim.ev={}end
if t~=nil and v.calledSer~=t.ser and here then
v.calledSer=t.ser
local cs=aQ(k)if cs~=nil and(cs.x-ej)^2+(cs.z-ek)^2<J.NEAR*J.NEAR then
if t.ph=="A"and t.said=="R0"then J.sound(cs,"rack",D.halfL/2,D.top,0)end
if t.ph=="O"then J.sound(cs,"win",0,D.top+40,0)end
end
end
if host and v.anim~=nil and not v.anim.moving and not v.resolved then
v.resolved=true
if Hs[k]~=nil and Hs[k].ph=="R"then G.host_resolve(k,v.anim)end
end
end
end
function G.sounds(cT,v)
local W=v.anim
if not v.heardCue then
v.heardCue=true
local c=W.b[1]J.sound(cT,"cue",c.x,D.top,c.z)end
local aR,rail,bb=nil,nil,nil
for _,e in ipairs(W.ev)do
if e[1]=="click"and e[3]>25 and(aR==nil or e[3]>aR[3])then aR=e end
if e[1]=="rail"and e[3]>40 and(rail==nil or e[3]>rail[3])then rail=e end
if e[1]=="pocket"then bb=e end
end
local f=J.now()if aR~=nil and f-(v.clickAt or-9)>=2 then
v.clickAt=f
local b=W.b[aR[2]]J.sound(cT,"click",b.x,D.top,b.z)end
if rail~=nil and f-(v.railAt or-9)>=3 then
v.railAt=f
local b=W.b[rail[2]]J.sound(cT,"rail",b.x,D.top,b.z)end
if bb~=nil then
local b=W.b[bb[2]]J.sound(cT,"pocket",b.x,D.top,b.z)end
end
local P={key="billiards",name="Billiards",word="Take a cue",body="of_cg_pool_geo",col="of_cg_pool_col",still_at_rest=true,seats={{-95,D.halfW+D.rail+46,180},{95,D.halfW+D.rail+46,180},{95,-D.halfW-D.rail-46,0},{-95,-D.halfW-D.rail-46,0}},labelUp=150,sounds=G.SOUNDS,}G.def=P
local function al(me)return G.table_of(me.n)end
local function bV(e7,e8)return math.atan(e8,e7)end
function P.start(me)me.ang,me.power,me.swing,me.spin,me.eng,me.view=pi,0,0,0,0,"cue"me.charging,me.placing,me.waitRelease=false,false,true
me.sent=0
end
function P.stop(me)J.stream("-",0,true)end
local function aq(v)
local dj=G.balls(v)return dj~=nil and dj[1]or nil
end
function P.frame(m,me,bM)
local k=al(me)if k==nil then return end
local v=G.view(k)
local t=v.t
if t==nil then return end
local A=A_BUTTON or 0x8000
local aa,ct=bM.pressed,bM.down
local bw=OF.util.has_flag(ct,A)if me.waitRelease and not bw then me.waitRelease=false end
local mine=t.ph=="A"and t.shooter==me.seat and not(v.anim~=nil and v.anim.moving)if OF.util.has_flag(aa,B_BUTTON or 0x4000)and t.ph~="L"then
me.view=me.view=="cue"and"top"or"cue"end
if t.ph=="L"then
me.charging,me.placing=false,false
if OF.util.has_flag(aa,B_BUTTON or 0x4000)then J.ask("game",t.game=="8"and 1 or 0,0)end
if OF.util.has_flag(aa,Z_TRIG or 0x2000)then J.ask("cpu",1,0)end
if OF.util.has_flag(aa,A)and not me.waitRelease then
J.ask("start",0,0)me.waitRelease=true
end
return
end
if not mine then
me.charging,me.placing,me.power=false,false,0
me.lastSer=nil
return
end
if me.lastSer~=t.ser then
me.lastSer=t.ser
me.turnAt=J.now()me.placing=t.inhand
local c=aq(v)if c~=nil then
me.px,me.pz=c[1],c[2]if me.turnShot~=t.ser then
me.turnShot=t.ser
local best,el=nil,1e9
for kk=2,16 do
local p=t.pos[kk]if p then
local d=(p[1]-c[1])^2+(p[2]-c[2])^2
if d<el then best,el=p,d end
end
end
if best~=nil then me.ang=bV(best[1]-c[1],best[2]-c[2])end
end
end
end
local dl=J.shot_due(me,me.turnAt)if dl and me.placing then
local c=aq(v)if c~=nil and N.free_at(D,t.pos,me.px or c[1],me.pz or c[2],1)then
J.ask("place",floor(((me.px or c[1])+D.halfL)*N.POOL.QUANT+0.5),floor(((me.pz or c[2])+D.halfW)*N.POOL.QUANT+0.5))end
me.placing=false
end
if dl and not me.placing and me.shotAt~=me.turnAt and J.now()-(me.turnAt or 0)>=G.AIM_LEAST then
local eo=floor((me.ang or 0)/(2*pi)*0x10000+0.5)%0x10000
local dJ=me.charging and J.clamp(floor(me.power*100+0.5),1,100)or 45
J.ask("shot",eo,dJ*100+((me.eng or 0)+4)*10+(me.spin or 0)+4)me.shotAt=me.turnAt
me.charging,me.power=false,0
me.waitRelease=bw
G.stream_aim(me,false)return
end
if me.placing then
local room=1.6
local c=aq(v)if c==nil then return end
local rx,rz,fx,fz=G.view_axes(me)
local sx,sy=bM.stickX/64*room,bM.stickY/64*room
local nx=J.clamp(me.px+rx*sx+fx*sy,-D.halfL+D.ballR,D.halfL-D.ballR)
local nz=J.clamp(me.pz+rz*sx+fz*sy,-D.halfW+D.ballR,D.halfW-D.ballR)me.px,me.pz=nx,nz
if OF.util.has_flag(aa,A)and not me.waitRelease then
me.waitRelease=true
if N.free_at(D,t.pos,me.px,me.pz,1)then
J.ask("place",floor((me.px+D.halfL)*N.POOL.QUANT+0.5),floor((me.pz+D.halfW)*N.POOL.QUANT+0.5))me.placing=false
else
J.sound(me.sp,"rail",me.px,D.top,me.pz)end
end
G.stream_aim(me,true)return
end
local dK=OF.util.has_flag(ct,Z_TRIG or 0x2000)and G.AIM_FINE or 1
me.ang=me.ang+G.aim_turn(bM.stickX)*dK
if OF.util.has_flag(aa,U_CBUTTONS or 0x0008)then me.spin=min(4,me.spin+1)end
if OF.util.has_flag(aa,D_CBUTTONS or 0x0004)then me.spin=ag(-4,me.spin-1)end
if OF.util.has_flag(aa,R_CBUTTONS or 0x0001)then me.eng=min(4,(me.eng or 0)+1)end
if OF.util.has_flag(aa,L_CBUTTONS or 0x0002)then me.eng=ag(-4,(me.eng or 0)-1)end
if bw and not me.waitRelease then
if not me.charging then me.charging,me.swing=true,0 end
me.swing=me.swing+1
local q=(me.swing%(G.SWING*2))/G.SWING
me.power=q<=1 and q or 2-q
elseif me.charging then
me.charging=false
if me.power>=0.03 and J.now()-(me.turnAt or 0)>=G.AIM_LEAST then
local ep=floor(me.ang/(2*pi)*0x10000+0.5)%0x10000
local dL=J.clamp(floor(me.power*100+0.5),1,100)J.ask("shot",ep,dL*100+((me.eng or 0)+4)*10+me.spin+4)me.shotAt=J.now()end
me.power=0
end
G.stream_aim(me,false)end
function G.view_axes(me)
local ok,eq,_,e9,fa,_,fc=pcall(P.camera,me)
local er=me.sp
if not ok or eq==nil or er==nil then return 1,0,0,-1 end
local a=er.yaw*pi/0x8000
local c,s=bi(a),a5(a)
local dx,dz=fa-eq,fc-e9
local lx,lz=dx*c-dz*s,dx*s+dz*c
local L=ah(lx*lx+lz*lz)if L<1e-6 then return 1,0,0,-1 end
lx,lz=lx/L,lz/L
return-lz,lx,lx,lz
end
function G.aim_turn(x)
local a=bh(x or 0)if a<=G.AIM_DEAD then return 0 end
local k=min(1,(a-G.AIM_DEAD)/(64-G.AIM_DEAD))
local turn=G.AIM_FAST*k^G.AIM_CURVE
return x<0 and-turn or turn
end
function G.stream_aim(me,b5)
local f=J.now()if f-(me.sent or 0)<3 then return end
me.sent=f
local es=floor(me.ang/(2*pi)*0x10000+0.5)%0x10000
local d=string.format("%.0f,%.0f,%.0f,%.0f,%.0f",es,floor(me.power*100),b5 and 1 or 0,floor(me.px or 0),floor(me.pz or 0))J.stream(d,0)end
local a4={}
function P.hear(cU,cu,from,d,sn,t)
local key="bl"..cU.n
if d=="-"then a4[cU.n]=nil J.track_drop(key)return end
local a,p,pl,x,z=string.match(d,"^(%d+),(%d+),(%d),(%-?%d+),(%-?%d+)$")if a==nil then return end
local was=a4[cU.n]if was==nil or was.seat~=cu or was.placing~=(pl=="1")then J.track_drop(key)end
a4[cU.n]={seat=cu,ang=tonumber(a)/0x10000*2*pi,power=tonumber(p)/100,placing=pl=="1",px=tonumber(x),pz=tonumber(z),at=J.now()}
local cv=tonumber(a)J.track_put(key,t,tonumber(x),tonumber(p),tonumber(z),cv>=0x8000 and cv-0x10000 or cv)end
local function bN(v,t)
local hv=v.house
local c=t.pos~=nil and t.pos[1]or nil
if c==nil then return nil end
if hv==nil or hv.balls~=t.balls then
local best,et=pi,1e9
for b=2,16 do
local q=t.pos[b]if q then
local d=(q[1]-c[1])^2+(q[2]-c[2])^2
if d<et then best,et=math.atan(q[2]-c[2],q[1]-c[1]),d end
end
end
hv={balls=t.balls,ang=best,base=best,power=0,f=-1,t0=J.now()}v.house=hv
end
local f=J.now()if hv.f~=f then
hv.f=f
local want,pw
if t.cpuAim~=nil then
want,pw=t.cpuAim.a16/0x10000*2*pi,t.cpuAim.p100/100
else
want,pw=hv.base+0.35*a5((f-hv.t0)*0.035),0
end
local d=(want-hv.ang+pi)%(2*pi)-pi
local step=ag(-0.12,min(0.12,d*0.2))if bh(d)<0.004 then step=d end
hv.ang=hv.ang+step
local b6=bh(d)<0.02
hv.power=hv.power+((b6 and pw or 0)-hv.power)*0.12
end
return{ang=hv.ang,power=hv.power,guide=true}end
local function aY(dM,v)
local me=J.me()
local t=v.t
if t==nil or t.ph~="A"then return nil end
if me~=nil and me.n==dM.n and t.shooter==me.seat then
return{ang=me.ang,power=me.power,placing=me.placing,px=me.px,pz=me.pz,mine=true}end
if t.cpuSeat~=nil and t.shooter==t.cpuSeat and not t.inhand then return bN(v,t)end
local h=a4[dM.n]if h~=nil and h.seat==t.shooter and J.now()-h.at<45 then
local x,p,z,yaw=J.track_at("bl"..dM.n)if x==nil then return h end
return{seat=h.seat,ang=(yaw or 0)/0x8000*pi,power=ag(0,(p or 0)/100),placing=h.placing,px=x,pz=z,at=h.at}end
return nil
end
function P.stand(m,cV,dN)
local k=G.table_of(cV.n)
local v=k~=nil and G.view(k)or nil
local t=v~=nil and v.t or nil
if t==nil or t.ph~="A"or t.shooter~=dN then return nil end
local bd=aY(cV,v)
local c=aq(v)if c==nil then return nil end
local dm=bd~=nil and bd.ang or pi
local cx,cz=c[1],c[2]if bd~=nil and bd.placing and bd.px~=nil then cx,cz=bd.px,bd.pz end
local cW,cX=bi(dm),a5(dm)
local fd,fe=D.halfL+D.rail+G.STAND_OUT,D.halfW+D.rail+G.STAND_OUT
local ff=cW~=0 and(fd-(cW>0 and-cx or cx))/bh(cW)or 1e9
local fg=cX~=0 and(fe-(cX>0 and-cz or cz))/bh(cX)or 1e9
local back=min(ff,fg)
local fh,fi=cx-cW*back,cz-cX*back
local wx,_,wz=J.to_world(cV,fh,0,fi)
local fj,_,fk=J.to_world(cV,cx,0,cz)
local yaw=floor(math.atan(fj-wx,fk-wz)/pi*0x8000)%0x10000
return wx,wz,yaw
end
function P.parts(b7)
local eU={balls={},dots={}}for k=1,16 do eU.balls[k]=J.piece(G.BALL_GEO[k],b7.x,b7.y,b7.z)end
eU.cue=J.piece("of_cg_cue_geo",b7.x,b7.y,b7.z)J.hide(eU.cue)return eU
end
function P.unparts(eV)for _,o in ipairs(eV.balls)do J.drop(o)end
for _,o in ipairs(eV.dots)do J.drop(o)end
J.drop(eV.cue)J.drop(eV.ghost)end
G.DOTS=14
local function bO(fl,fm)return floor(math.atan(fl,fm)/pi*0x8000)%0x10000 end
local function cw(a,b)return{a[1]*b[1]-a[2]*b[2]-a[3]*b[3]-a[4]*b[4],a[1]*b[2]+a[2]*b[1]+a[3]*b[4]-a[4]*b[3],a[1]*b[3]-a[2]*b[4]+a[3]*b[1]+a[4]*b[2],a[1]*b[4]+a[2]*b[3]-a[3]*b[2]+a[4]*b[1]}end
local function bx(fo,fp,fq,eu)
local h=eu/2
local s=math.sin(h)return{math.cos(h),fo*s,fp*s,fq*s}end
local function b1(q)
local n=ah(q[1]*q[1]+q[2]*q[2]+q[3]*q[3]+q[4]*q[4])if n<1e-9 then return{1,0,0,0}end
return{q[1]/n,q[2]/n,q[3]/n,q[4]/n}end
function G.rack_quat(b)return b1(cw(bx(0,1,0,(b*2.39996)%(2*pi)),bx(0,0,1,pi/2)))end
function G.roll_quat(q,dx,dz,r)
local d=ah(dx*dx+dz*dz)if d<1e-6 then return q end
return b1(cw(bx(dz/d,0,-dx/d,d/r),q))end
local function bW(a)return floor(a*0x8000/pi+0.5)%0x10000 end
function G.quat_angles(q)
local w,x,y,z=q[1],q[2],q[3],q[4]
local ev=2*(x*z+w*y)
local ew=2*(x*y+w*z)
local ey=1-2*(x*x+z*z)
local eA=2*(y*z-w*x)
local eB=1-2*(x*x+y*y)
local eC=ag(-1,min(1,-eA))
local cY=math.asin(eC)
local yaw,bX
if math.abs(eC)<0.9999 then
yaw=math.atan(ev,eB)bX=math.atan(ew,ey)else
local eD=1-2*(y*y+z*z)
local eE=2*(x*z-w*y)yaw,bX=math.atan(-eE,eD),0
end
return bW(cY),bW(yaw),bW(bX)end
function P.draw(sp,cI,now)
local k=G.table_of(sp.n)if k==nil then return end
local v=G.view(k)
local b2,bn=G.balls(v)if b2==nil then return end
local eF=D.ballR
local eG=v.draw
for b=1,16 do
local o=cI.balls[b]if J.gone(o)then
o=J.piece(G.BALL_GEO[b],sp.x,sp.y,sp.z)cI.balls[b]=o
end
local p=b2[b]
local bo=nil
if b==1 and not bn then
bo=aY(sp,v)if bo~=nil and bo.placing and bo.px~=nil then p={bo.px,bo.pz}end
end
if p then
local d=eG[b]if d==nil then d={x=p[1],z=p[2],q=G.rack_quat(b)}eG[b]=d end
local mx,mz=p[1]-d.x,p[2]-d.z
local step=ah(mx*mx+mz*mz)if step>0.01 and step<40 then d.q=G.roll_quat(d.q,mx,mz,eF)end
d.x,d.z=p[1],p[2]J.show(o)
local cZ,yaw,dO=G.quat_angles(d.q)J.place(o,sp,p[1],D.top+eF,p[2],yaw,cZ,dO)else
J.hide(o)end
end
local bf=(not bn)and aY(sp,v)or nil
local c=b2[1]if bf~=nil and c and not bf.placing then
if J.gone(cI.cue)then cI.cue=J.piece("of_cg_cue_geo",sp.x,sp.y,sp.z)end
local dP,dQ=bi(bf.ang),a5(bf.ang)
local cy=3+(bf.power or 0)*26
J.show(cI.cue)J.place(cI.cue,sp,c[1]-dP*(eF+cy),D.top+eF+1,c[2]-dQ*(eF+cy),bO(dP,dQ),-0x380,0)if bf.mine or bf.guide then
G.draw_guide(sp,cI,b2,c,dP,dQ)else
G.hide_guide(cI)end
else
J.hide(cI.cue)G.hide_guide(cI)end
end
function G.hide_guide(fQ)for _,o in ipairs(fQ.dots)do J.hide(o)end
J.hide(fQ.ghost)end
function G.draw_guide(bz,c_,bp,c,dR,dS)
local bA,aZ=N.pool_ray(D,bp,dR,dS)
local eW=D.ballR
local y=D.top+0.6
for i=1,G.DOTS do
local o=c_.dots[i]if J.gone(o)then
o=J.piece("of_cg_dot_geo",bz.x,bz.y,bz.z)c_.dots[i]=o
end
end
local main=G.DOTS-4
for i=1,main do
local s=eW+(bA-eW)*i/(main+1)
local o=c_.dots[i]if s<bA then
J.show(o)J.place(o,bz,c[1]+dR*s,y,c[2]+dS*s,0,0,0)else
J.hide(o)end
end
local eH,eI=c[1]+dR*bA,c[2]+dS*bA
if J.gone(c_.ghost)then c_.ghost=J.piece("of_cg_ghost_geo",bz.x,bz.y,bz.z)end
J.show(c_.ghost)J.place(c_.ghost,bz,eH,D.top+0.4,eI,0,0,0)for i=main+1,G.DOTS do J.hide(c_.dots[i])end
if aZ~=nil and bp[aZ]then
local cA,cB=bp[aZ][1]-eH,bp[aZ][2]-eI
local L=ah(cA*cA+cB*cB)if L>0 then
cA,cB=cA/L,cB/L
for i=1,4 do
local o=c_.dots[main+i]J.show(o)J.place(o,bz,bp[aZ][1]+cA*(eW+i*7),y,bp[aZ][2]+cB*(eW+i*7),0,0,0)end
end
end
end
function P.camera(me)
local c0=me.sp
local k=al(me)
local v=k~=nil and G.view(k)or nil
local t=v~=nil and v.t or nil
local mine=t~=nil and t.ph=="A"and t.shooter==me.seat and not(v.anim~=nil and v.anim.moving)if mine and me.view=="cue"and not me.placing then
local c=aq(v)if c~=nil then
local eJ,eK=bi(me.ang),a5(me.ang)
local fs,py,ft=J.to_world(c0,c[1]-eJ*95,D.top+42,c[2]-eK*95)
local fu,fy,fv=J.to_world(c0,c[1]+eJ*70,D.top,c[2]+eK*70)return fs,py,ft,fu,fy,fv,0.22
end
end
local st=P.seats[me.seat]
local dT=st[2]>0 and 1 or-1
local high=(mine and me.placing)or me.view=="top"
local fw,py,fB=J.to_world(c0,0,D.top+(high and 330 or 230),dT*(high and 70 or 230))
local fC,fD,fE=J.to_world(c0,0,D.top,0)return fw,py,fB,fC,fD,fE,0.12
end
function P.hide_self(me)
local k=al(me)
local v=k~=nil and G.view(k)or nil
local t=v~=nil and v.t or nil
return t~=nil and t.ph=="A"and t.shooter==me.seat and not(v.anim~=nil and v.anim.moving)end
function P.pose(m,fT,fF)return CHAR_ANIM_IDLE_HEAD_CENTER
end
G.HIDE_NEAR=140
G.HIDE_LINE=70
function G.hide_near(m)if m==nil or m.playerIndex==0 then return end
local me=J.me()if me==nil or me.def~=P or not P.hide_self(me)then return end
local o=m.marioObj
if o==nil or o.header==nil or o.header.gfx==nil then return end
local my=gMarioStates[0]
local hide=(m.pos.x-my.pos.x)^2+(m.pos.z-my.pos.z)^2<G.HIDE_NEAR*G.HIDE_NEAR
if not hide then
local k=al(me)
local v=k~=nil and G.view(k)or nil
local c=v~=nil and aq(v)or nil
local ok,px,_,pz=pcall(P.camera,me)if c~=nil and ok and px~=nil then
local fG,_,fH=J.to_world(me.sp,c[1],0,c[2])
local dx,dz=fG-px,fH-pz
local eM=dx*dx+dz*dz
local q=eM>0 and((m.pos.x-px)*dx+(m.pos.z-pz)*dz)/eM or 0
q=ag(0,min(1,q))
local eN,eO=px+dx*q-m.pos.x,pz+dz*q-m.pos.z
hide=eN*eN+eO*eO<G.HIDE_LINE*G.HIDE_LINE
end
end
if hide then
local dn=o.header.gfx
dn.node.flags=OF.util.add_flag(dn.node.flags or 0,GRAPH_RENDER_INVISIBLE or 16)end
end
hook_event(HOOK_MARIO_UPDATE,G.hide_near,{group="FREE"})
local cC={B="@ broke - shoots again",P="@ potted - shoots again",M="@ missed - next shot",S="Foul by @: the cue ball fell - ball in hand",N="Foul by @: nothing hit - ball in hand",W="Foul by @: the wrong ball first - ball in hand",E="The eight on the break - back on its spot",V="@ sank the eight - the game",X="@ sank the eight too early - the game is lost",C="The table is cleared",H="@ takes over from the house",}G.SAID=cC
local function R(bP,cD)
local dU=bP[cD]if dU==-1 then
local L=G.CPU_LEVELS[bP.cpuLvl or 0]return OF.lang.fill("House (@)",OF.lang.t(L~=nil and L.name or"Normal"))end
local eP=dU~=nil and gNetworkPlayers[dU]or nil
return eP~=nil and eP.name or OF.lang.fill("Seat @",tostring(cD))end
local function aS(bQ,t)if t==nil or t.cpuSeat==nil or t.ph=="L"then return bQ end
local out={cpuLvl=t.cpuLvl}for fI,fJ in pairs(bQ)do out[fI]=fJ end
if out[t.cpuSeat]==nil then out[t.cpuSeat]=-1 end
return out
end
local function bB(fK)
local eQ=J.occupancy()[fK.n]or{}return eQ
end
function G.said_line(t,cE)if t.said==nil or#t.said<2 then return nil end
local code,cF=string.sub(t.said,1,1),tonumber(string.sub(t.said,2))or 0
local cG=cC[code]if cG==nil then return nil end
return OF.lang.fill(cG,cF>0 and R(cE,cF)or"?")end
function P.hud(me)
local H,sw,sh=J.hud_begin()if H==nil then return end
local k=al(me)
local v=k~=nil and G.view(k)or nil
local t=v~=nil and v.t or nil
if t==nil then return end
local am=aS(bB(me.sp),t)
local a_=v.anim~=nil and v.anim.moving
local mine=t.ph=="A"and t.shooter==me.seat and not a_
local aK=t.game=="8"and OF.lang.t("Eight Ball")or OF.lang.t("Pocket Party")
local bR=t.sides[me.seat]
local you,best
if t.ph=="L"then
you={label=OF.lang.t("Billiards"),score=0}best={label=aK,score=0}elseif t.game=="8"then
local function label(dV)
local g=O(t,dV)if g=="solid"then return OF.lang.t("Solids")elseif g=="stripe"then return OF.lang.t("Stripes")end
return OF.lang.t("Open table")end
local function left(dW)
local g=O(t,dW)return g~=nil and ai(t.pos,g)or 7
end
local a,b=bR or"a",other(bR or"a")you={label=label(a),score=left(a)}best={label=label(b),score=left(b)}else
local top,aL=nil,-1
for s=1,4 do
if t.sides[s]~=nil and s~=me.seat and(t.scores[s]or 0)>aL then top,aL=s,t.scores[s]end
end
you={label=OF.lang.t("You"),score=t.scores[me.seat]or 0}best={label=top~=nil and R(am,top)or OF.lang.t("Best"),score=ag(0,aL)}end
local c1=aK
local bottom=J.top(H,you,best,c1)
local aM,bg=nil,"ink"if t.ph=="L"then
local L=G.CPU_LEVELS[t.cpuLvl or 0]aM=OF.lang.fill("@ - house player for a lone player: @",aK,L~=nil and OF.lang.t(L.name)or OF.lang.t("none"))elseif t.ph=="O"then
local list={}for _,s in ipairs(t.winners or{})do list[#list+1]=R(am,s)end
if t.game=="8"and#list==0 then
for s=1,4 do if t.sides[s]==t.winSide then list[#list+1]=R(am,s)end end
end
aM,bg=OF.lang.fill("@ won the game",table.concat(list," & ")),"gold"elseif a_ then
aM=OF.lang.t("Rolling...")elseif mine and me.placing then
aM,bg=OF.lang.t("Ball in hand: the stick moves it, A sets it down"),"gold"elseif mine then
aM,bg=OF.lang.t("Your shot: aim with the stick, hold A, let go"),"gold"else
aM=OF.lang.fill("@ to shoot",R(am,t.shooter))end
local y=J.line(H,sw,bottom+10,aM,bg=="gold"and"gold"or"accent",bg)if t.ph~="L"and J.now()-(v.changedAt or 0)<120 and not a_ then
local line=G.said_line(t,am)if line~=nil then J.line(H,sw,y+6,line,"info","ink")end
end
if mine and not me.placing and OF.util.asks(H,"labelled_bar")then
local dX=floor(sw/2-120)H.labelled_bar(dX,floor(sh*0.80),240,me.power,me.power>0.85 and"warn"or"accent",
OF.lang.t("Power"),{h=8,figure=string.format("%.0f%%",floor(me.power*100+0.5))})
local bY=me.spin==0 and OF.lang.t("centre")or(me.spin>0 and OF.lang.fill("follow @",tostring(me.spin))or OF.lang.fill("draw @",tostring(-me.spin)))H.labelled_bar(dX,floor(sh*0.80)+40,240,(me.spin+4)/8,"info",OF.lang.t("Spin"),{h=6,figure=bY})
local e=me.eng or 0
local b8=e==0 and OF.lang.t("centre")or(e>0 and OF.lang.fill("right @",tostring(e))or OF.lang.fill("left @",tostring(-e)))H.labelled_bar(dX,floor(sh*0.80)+72,240,(e+4)/8,"info",OF.lang.t("English"),{h=6,figure=b8})end
if OF.util.asks(OF.util,"board")then
local rows={}for s=1,4 do
local li=am[s]if li~=nil or t.sides[s]~=nil then
local aT=""if t.ph~="L"and t.game=="8"and t.sides[s]~=nil then
local g=O(t,t.sides[s])aT=g=="solid"and OF.lang.t("Solids")or(g=="stripe"and OF.lang.t("Stripes")or(t.sides[s]=="a"and OF.lang.t("Side A")or OF.lang.t("Side B")))elseif t.ph~="L"and t.sides[s]~=nil then
aT=tostring(t.scores[s]or 0)elseif t.ph=="L"then
aT=OF.lang.t("ready")end
if t.sides[s]==nil and t.ph~="L"then aT=OF.lang.t("next game")end
rows[#rows+1]={name=(t.shooter==s and t.ph=="A"and"> "or"")..R(am,s),right=aT,dim=li==nil,localIndex=(li~=nil and li>=0)and li or nil}end
end
if#rows>0 then pcall(OF.util.board,sw*0.03,sh*0.24,OF.lang.fill("Table @",tostring(k)),rows,{width=220,column=120})end
end
G.best_card(H,sw,sh)if t.ph=="L"then
H.hints({{"jump",OF.lang.t("Start")},{"attack",OF.lang.t("Game")},{"crouch",OF.lang.t("House player")},{"use",OF.lang.t("Step off")}})elseif mine and me.placing then
H.hints({{"move",OF.lang.t("Place")},{"jump",OF.lang.t("Set down")},{"use",OF.lang.t("Step off")}})elseif mine then
H.hints({{"move",OF.lang.t("Aim")},{"jump",OF.lang.t("Hold, let go")},{"camera",OF.lang.t("Spin, english")},{"attack",OF.lang.t("View")}})else
H.hints({{"attack",OF.lang.t("View")},{"use",OF.lang.t("Step off")}})end
end
function G.best_card(H,fL,fM)
local C=OF.cabinet
if not OF.util.asks(C,"hi_lists")then return end
local all,eR=C.hi_lists("billiards")
local lines={}
local list,cH=eR,OF.lang.t("Best run today")if#list==0 then list,cH=all,OF.lang.t("Best run")end
for i=1,min(3,#list)do lines[#lines+1]={OF.lang.fill("@  @",list[i].name,tostring(list[i].score))}end
if#lines==0 then lines[1]={OF.lang.t("No runs yet"),"mute"}end
lines[#lines+1]={OF.lang.fill("A win against a player: @ coins",tostring(G.WIN_COINS)),"mute"}J.card(H,fL,fM,cH,lines)end
function P.watch(fN,c2)
local k=G.table_of(fN.n)
local v=k~=nil and G.view(k)or nil
local t=v~=nil and v.t or nil
if t==nil or t.ph=="L"then return end
local H,fO,fP=J.hud_begin()if H==nil then return end
local who=R(aS(c2,t),t.shooter)
local eS=t.game=="8"and OF.lang.t("Eight Ball")or OF.lang.t("Pocket Party")J.watch_plate(H,fO,fP,who,eS)end
P.host_ask=G.host_ask
P.host_frame=G.host_frame
P.tick=G.tick
J.register_kind(P)
function G.ready()return true
end
