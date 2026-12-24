OF=OF or{}
OF.ring=OF.ring or{}
OF.PARTY_ARENAS=OF.PARTY_ARENAS or{
"bowser1","bowser2","bowser3","the_plate",
}
local bO="in"
local bu="out"
local a3=1200
local aC=1800
local cH=400
local G={}
local cR=32
local bA={0.3*cR,0.45*cR,0.7*cR}
local T,ck,c5=1,2,3
G.WIRE_IDS,G.ID_AGAIN=1296,60
function G.after_id(id)return id%(G.WIRE_IDS-1)+1 end
G.FASTEST=0.88
local ax,aq,ay,aL,aP,bl=1,2,3,4,5,6
local b9=6
G.SHAPE_NAMES={"Line","Pincer","Ring","File","Zipper","Spiral"}
local a4={
{from=0,cap=4,every=0,size=0,shapes={},chase=0,fast=0},
{from=20,cap=6,every=15,size=6,shapes={ax,ay},
chase=0.15,fast=0},
{from=45,cap=8,every=13,size=7,
shapes={ax,ay,aq,aL},chase=0.25,fast=0},
{from=70,cap=10,every=11,size=9,
shapes={ax,ay,aq,aL,aP,bl},
chase=0.25,fast=0.2},
{from=100,cap=12,every=10,size=11,
shapes={ax,ay,aq,aL,aP,bl},
combo=true,chase=0.25,fast=0.3},
}
G.CAP_MOST=20
local ai=40
local ca=0.45
local O,a5=3,6
local aQ,aR,cl=1.0,0.45,90
local aa,bn=2,4
G.PAST_MIDDLE=0.3
local av=0.5
local ae=0.92
local cy=0.7
local cb=0.5
local b1=0.8
local GATES=12
G.LIGHT_LEAD=1.0
G.SAFE_GATE=450
G.SAFE_PATH=250
G.PATH_LOOK=1.5
G.CHASE_CLEAR=700
G.GATE_REST=1.2
local cI,a6,bw=0.35,200,0.5
local bB=0.15
local bC=21
G.CALL_LEAD=0.5
G.BREATHER=3
G.WAVE_MOST=12
G.LINE_GATES=5
G.RANK_EVERY=0.8
G.FILE_EVERY=0.5
G.SPIRAL_EVERY=0.3
G.SPIRAL_CURL=0.45
G.RING_STOP=0.3
G.GATE_GAP=0.8
local bS=0.25
local bT=120
local a7="bobomb_seg8_anims_0802396C"
local bU=0
local c6={1.0,1.6,2.6}
local cm=0.4
local cn=3.0
local X=150
local bo=150
local bD=60
local aW=0.3
local bp,bV=65,113
local a8=37
local co,cc=160,100
local aH="bxtouch"
local bq=600
local b2={"ofBxBombs","ofBxBombs2","ofBxBombs3","ofBxBombs4","ofBxBombs5"}
local dj=160
local aX=17
local bE=23000
local a2=3
local U={}
local bF=1
local a9=-99
local az=0
local aM=false
local aj=0
local ab={}
local bx=nil
local bombs={}
local aY=nil
local drawn={}
local al={}
local judged={}
local aN={}
local cS={}
local called=0
local bW=nil
local aI=nil
OF.gamemodes.hook("bombxing",HOOK_ON_LEVEL_INIT,function()
drawn={}
if aI~=nil then aI()end
end)
local aS=1000003.0
local function J(a,b,dn)
local n=(a*7919.0+b*104729.0+(dn or 0)*15485863.0)%aS
if n<0 then n=n+aS end
n=(n*n+7777.0)%aS
n=(n*1103.0+b*31.0+a)%aS
n=(n*n+12345.0)%aS
return n/aS
end
local function aO(t)
local k=math.min(math.max(t or 0,0)/cl,1)
return math.max(aQ-(aQ-aR)*k,aR)
end
local function ad(t)
local at=1
for i,row in ipairs(a4)do
if(t or 0)>=row.from then at=i end
end
return a4[at],at
end
local function cg(t,players)
local n=math.max(players or 0,1)
local c7=math.min(ad(t).cap+math.floor(math.max(n-4,0)/2),G.CAP_MOST)
if OF.gamemodes.option_now("bombs")=="more"then c7=math.floor(c7*1.5+0.5)end
return math.min(c7,ai)
end
local function bG(t)
local row=ad(t)
local c,f=math.floor(row.chase*100+0.5),math.floor(row.fast*100+0.5)
return{100-c-f,c,f}
end
local function cJ(t,dp)
local w=bG(t)
local at=dp*(w[1]+w[2]+w[3])
if at<w[1]then return T end
if at<w[1]+w[2]then return ck end
return c5
end
local function aF(t)
return 1+bS*math.min(math.max(t or 0,0)/bT,1)
end
local aA={bC}
local function R(n)
n=math.max(math.floor(n or 1),1)
for k=#aA+1,n do
aA[k]=aA[k-1]+ad(aA[k-1]).every
end
return aA[n]
end
local function ba(n)
return ad(R(n)).every-G.BREATHER-G.CALL_LEAD
end
local function bX(players,row)
row=row or a4[#a4]
local n=math.max(players or 0,0)
return math.min(row.size+math.floor(math.max(n-4,0)/3),G.WAVE_MOST)
end
local bb={}
local function aw(n)
if bb[n]~=nil then return bb[n]end
local row=ad(R(n))
local out={}
if#row.shapes>0 then
local pick=math.floor(J(n,11,12)*#row.shapes)+1
local was=n>1 and aw(n-1)[1]or nil
if row.shapes[pick]==was then pick=pick%#row.shapes+1 end
out[1]=row.shapes[pick]
if row.combo and#row.shapes>1 then
local c8=(pick+math.floor(J(n,21,22)*(#row.shapes-1)))%#row.shapes+1
out[2]=row.shapes[c8]
end
end
bb[n]=out
return out
end
local function aE(t)
local n=1
while R(n+1)-G.CALL_LEAD<=t do n=n+1 end
local call=R(n)-G.CALL_LEAD
if t<call then return"calm",n,call-t end
local done=R(n)+ba(n)
if t<done then return"wave",n,done-t end
if t<done+G.BREATHER then return"breather",n,done+G.BREATHER-t end
return"calm",n+1,R(n+1)-G.CALL_LEAD-t
end
local function ao(b,t)
local c9=b.boom-aO(b.boom)
local cK=t>=c9
local b3=0
if b.walking then
b3=math.max(math.min(t,c9)-b.seg,0)*30*bA[b.kind]
*aF(b.seg)
end
return b.x+math.sin(b.yaw)*b3,b.z+math.cos(b.yaw)*b3,cK
end
local da="0123456789abcdefghijklmnopqrstuvwxyz"
local function bd(n,width)
n=math.floor(n)
if n<0 then n=0 end
local out=""
for _=1,width do
local d=n%36
out=string.sub(da,d+1,d+1)..out
n=math.floor(n/36)
end
return out
end
local function aJ(text)
return tonumber(text,36)or 0
end
if type(OF.gamemodes.stream_codec)=="function"then
local cz={2,1,3,3,2,3,3}
OF.gamemodes.stream_codec(b2[1],2,{
pack=function(text)
if#text%aX~=0 then error("not whole entries")end
local out={}
OF.traffic.varint_put(out,#text//aX)
local at=1
while at<=#text do
for _,width in ipairs(cz)do
local n=tonumber(string.sub(text,at,at+width-1),36)
if n==nil then error("not base 36")end
OF.traffic.varint_put(out,n)
at=at+width
end
end
return table.concat(out)
end,
unpack=function(bytes,at,dq)
local count
count,at=OF.traffic.varint_get(bytes,at)
if count>1024 then error("entries")end
local out={}
for _=1,count do
for _,width in ipairs(cz)do
local n
n,at=OF.traffic.varint_get(bytes,at)
out[#out+1]=bd(n,width)
end
end
if at-1>(dq or#bytes)then error("past the body")end
return table.concat(out)
end,
})
end
local function bH(b,at)
return bd(b.id%1296,2)
..bd((b.kind-1)*2+(b.walking and 1 or 0),1)
..bd(b.x-at.x+bE,3)..bd(b.z-at.z+bE,3)
..bd(math.floor((b.yaw%(2*math.pi))/(2*math.pi)*1296+0.5)%1296,2)
..bd(b.seg*10+0.5,3)..bd(b.boom*10,3)
end
local function bf(e,at)
if#e~=aX then return nil end
local kw=aJ(string.sub(e,3,3))
return{id=aJ(string.sub(e,1,2)),
kind=math.floor(kw/2)+1,walking=kw%2==1,
x=aJ(string.sub(e,4,6))-bE+at.x,
z=aJ(string.sub(e,7,9))-bE+at.z,
yaw=aJ(string.sub(e,10,11))/1296*2*math.pi,
seg=aJ(string.sub(e,12,14))/10,
boom=aJ(string.sub(e,15,17))/10}
end
local function cp(dG)
local cT={}
for id in pairs(dG)do cT[#cT+1]=id end
table.sort(cT)
return cT
end
local am=5
local b4,N={},am
function OF.gm_bombxing_forget_sent()
b4,N={},am
end
local function br(at)
local parts={}
local full=N>=am
for _,id in ipairs(cp(U))do
local b=U[id]
local text=bH(b,at)
if full or b4[id]~=text then parts[#parts+1]=text end
b4[id]=text
if full then b.fullBoom=b.boom end
end
if#parts==0 then
N=N+1
return
end
N=full and 1 or N+1
local db=OF.util.chunk_parts(parts,dj)or{}
OF.gamemodes.stream_send(b2[1],db)
end
local function cA(at,t)
local text=OF.gamemodes.stream_read(b2[1])or""
if text~=aY then
aY=text
for i=1,#text-aX+1,aX do
local b=bf(string.sub(text,i,i+aX-1),at)
if b~=nil and al[b.id]~=nil and b.boom>al[b.id]+G.ID_AGAIN then
al[b.id],aN["w"..b.id],aN["t"..b.id]=nil,nil,nil
end
if b~=nil and not al[b.id]then bombs[b.id]=b end
end
end
for id,b in pairs(bombs)do
if t>b.boom+1 then bombs[id]=nil end
end
end
local function dc(b)
if b.hunt==nil then return nil end
for _,entry in ipairs(OF.ring.pushable())do
if entry.np~=nil and entry.np.globalIndex==b.hunt then
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil then return m end
end
end
return nil
end
local function c1(x,z)
local best,cq=nil,nil
for _,entry in ipairs(OF.ring.pushable())do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil then
local dx,dz=m.pos.x-x,m.pos.z-z
local d=dx*dx+dz*dz
if cq==nil or d<cq then best,cq=m,d end
end
end
return best
end
local function aZ(t)
return math.floor(t*10+1e-6)/10
end
OF.gm_bombxing_on_tenth=aZ
local function turn(b,t,yaw,c2)
local q=aZ(t)
local x,z=ao(b,q)
b.x,b.z,b.seg,b.yaw,b.walking=x,z,q,yaw,c2
aM=true
end
local function bI(b,x,z,at,r,dd,share)
local a=J(b.id,dd,7)*2*math.pi
local out=math.sqrt(J(b.id,dd,8))*r*(share or cy)
local tx,tz=at.x+math.sin(a)*out,at.z+math.cos(a)*out
return math.atan(tx-x,tz-z),math.sqrt((tx-x)^2+(tz-z)^2)
end
local function cB(x,z,at,dH,walk)
local dI=math.sqrt((x-at.x)^2+(z-at.z)^2)
return math.max(dI,dH or 0)/(30*bA[T]*aF(walk))+G.PAST_MIDDLE
end
local function P(g)
return(g%GATES)*2*math.pi/GATES
end
local function aG(g,at,r)
local a=P(g)
return at.x+math.sin(a)*r*ae,at.z+math.cos(a)*r*ae
end
local function across(a)
return a+math.pi
end
local function cC()
local out={}
for _,entry in ipairs(OF.ring.pushable())do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil then out[#out+1]=m end
end
return out
end
local function bs(r)
return math.max(G.SAFE_GATE,math.min(G.CHASE_CLEAR,r*0.75))
end
local function cL(px,pz,x,z,yaw,dJ)
local ux,uz=math.sin(yaw),math.cos(yaw)
local cU=math.max(math.min((px-x)*ux+(pz-z)*uz,dJ),0)
local dx,dz=px-(x+ux*cU),pz-(z+uz*cU)
return math.sqrt(dx*dx+dz*dz)
end
local function ch(g,t,at,r,who,aK)
aK=aK or{}
local dr,dt=aG(g,at,r)
for _,m in ipairs(who)do
local dx,dz=m.pos.x-dr,m.pos.z-dt
if dx*dx+dz*dz<G.SAFE_GATE*G.SAFE_GATE then return false end
if aK.yaw~=nil and aK.len~=nil
and cL(m.pos.x,m.pos.z,dr,dt,aK.yaw,aK.len)<G.SAFE_PATH then
return false
end
end
for _,b in pairs(U)do
if b.gate==g%GATES and math.abs(t-b.born)<G.GATE_REST
and(aK.wave==nil or b.wave~=aK.wave)then
return false
end
end
if aK.target~=nil then
local dx,dz=aK.target.pos.x-dr,aK.target.pos.z-dt
local clear=bs(r)
if dx*dx+dz*dz<clear*clear then return false end
end
return true
end
local function cD(id)
local room={}
for _,entry in ipairs(OF.ring.pushable())do
local outside=OF.util.asks(OF.ring,"outside")and OF.ring.outside(entry.localIndex)
if entry.np~=nil and not outside then room[#room+1]=entry end
end
if#room>1 then
for i=#room,1,-1 do
if room[i].np.globalIndex==bx then table.remove(room,i)end
end
end
return room[math.floor(J(id,6,7)*#room)+1]
end
local function cV(t,at,r,spec)
if not OF.util.is_host()then return nil end
local id=bF
local who=cC()
local walk=aZ(spec~=nil and spec.at or t+G.LIGHT_LEAD)
local b={id=id,walking=true,seg=walk,born=t}
if spec~=nil then
if not ch(spec.gate,t,at,r,who,{wave=spec.wave})then return nil end
b.gate,b.kind,b.wave=spec.gate%GATES,spec.kind or T,spec.wave
b.yaw=spec.yaw
b.nextTurn=walk+(spec.nextTurn or av)
b.boom=walk+(spec.fuse or O)
else
b.kind=cJ(t,J(id,2,2))
local target=nil
if ad(t).every>0 and J(id,6,6)<bB then
local pick=cD(id)
local m=pick~=nil and gMarioStates[pick.localIndex]or nil
if m~=nil and m.pos~=nil then
b.kind,b.hunt,target=ck,pick.np.globalIndex,m
end
end
local start=math.floor(J(id,1,1)*GATES)
local cM=J(id,4,6)<cb
for step=0,GATES-1 do
local g=(start+step)%GATES
local gx,gz=aG(g,at,r)
local aD={}
if b.kind==T then
b.x,b.z=gx,gz
aD.yaw,aD.aim=bI(b,gx,gz,at,r,0,cM and b1 or cy)
aD.len=30*bA[T]*aF(walk)*G.PATH_LOOK
else
aD.target=target
if aD.target==nil then
local best=nil
for _,m in ipairs(who)do
local d=(m.pos.x-gx)^2+(m.pos.z-gz)^2
if best==nil or d<best then best,aD.target=d,m end
end
end
end
if ch(g,t,at,r,who,aD)then
b.gate=g
b.yaw,b.aim=aD.yaw,aD.aim
if aD.target~=nil then
b.yaw=math.atan(aD.target.pos.x-gx,aD.target.pos.z-gz)
end
break
end
end
if b.gate==nil then return nil end
if b.hunt~=nil then bx=b.hunt end
b.nextTurn=walk+av
b.boom=walk+O+(a5-O)*J(id,3,3)
if b.kind==T then
local dL,dM=aG(b.gate,at,r)
local dK=cB(dL,dM,at,b.aim,walk)
b.nextTurn=walk+math.max(aa+(bn-aa)*J(id,5,5),dK)
b.boom=math.max(b.boom,b.nextTurn)
end
end
b.x,b.z=aG(b.gate,at,r)
if b.yaw==nil and b.kind~=T then
local best=nil
for _,m in ipairs(who)do
local d=(m.pos.x-b.x)^2+(m.pos.z-b.z)^2
if best==nil or d<best then
best=d
b.yaw=math.atan(m.pos.x-b.x,m.pos.z-b.z)
end
end
end
if b.yaw==nil then b.yaw=across(P(b.gate))end
b.boom=b.boom+aO(b.boom)
bF=G.after_id(bF)
U[id]=b
aM=true
return b
end
local function bY(n,t,r,size,shapes,cr)
if type(shapes)=="number"then shapes={shapes}end
shapes=shapes or aw(n)
cr=cr or ba(n)
local plan={}
if#shapes==0 or size<=0 then return plan,shapes[1]end
local base=t+G.LIGHT_LEAD
local du=t+cr
local used={}
local function add(g,off,yaw,kind,wish,de,own)
g=g%GATES
local walk=base+off
used[g]=used[g]or{}
local moved=true
while moved do
moved=false
for _,w in ipairs(used[g])do
if(own==nil or w.own~=own)and math.abs(w.at-walk)<G.GATE_GAP-1e-6 then
walk=w.at+G.GATE_GAP
moved=true
end
end
end
walk=aZ(walk+0.05)
local room=du-walk-aO(walk)
local cs=math.min(wish,room)
if cs<1.5 then return end
used[g][#used[g]+1]={at=walk,own=own}
plan[#plan+1]={at=walk,gate=g,angle=P(g),yaw=yaw,
kind=kind,fuse=cs,nextTurn=math.min(de or cs,cs),wave=n}
end
local wish=O+1+(a5-O-1)*J(n,19,20)
local function line(c,count,ci,off)
local order={0,1,-1,2,-2}
local heading=across(P(c))
for j=0,count-1 do
local dv=math.floor(j/ci)
local cN=j%ci
add(c+order[cN+1],off+dv*G.RANK_EVERY,heading,T,
wish+cN*0.12,(wish+cN*0.12)*0.85)
end
end
local c=math.floor(J(n,13,14)*GATES)
local parts=#shapes
local left=size
for k,shape in ipairs(shapes)do
local count=k<parts and math.ceil(size/parts)or left
left=left-count
local cd=c+(k-1)*3
local off=(k-1)*0.6
local own=k*100
if shape==ax then
line(cd,count,G.LINE_GATES,off)
elseif shape==aq then
local half=math.ceil(count/2)
line(cd,half,3,off)
line(cd+GATES/2,count-half,3,off)
elseif shape==ay then
local walk=r*(ae-G.RING_STOP)/(30*bA[T]*aF(base+off))
local m=math.min(count,GATES)
for j=0,m-1 do
local g=cd+math.floor(j*GATES/m+0.5)
add(g,off,across(P(g)),T,
math.max(walk+1.2,O),walk)
end
elseif shape==aL then
for j=0,count-1 do
add(cd,off+j*G.FILE_EVERY,nil,ck,O+1,av,own)
end
elseif shape==aP then
local half=math.ceil(count/2)
local a,dN={0,2,-2},{1,-1}
for j=0,half-1 do
local g=cd+a[j%3+1]
add(g,off+math.floor(j/3)*G.RANK_EVERY,across(P(cd)),T,
wish,wish*0.85)
end
for j=0,count-half-1 do
local g=cd+GATES/2+dN[j%2+1]
add(g,off+0.4+math.floor(j/2)*G.RANK_EVERY,P(cd),T,
wish,wish*0.85)
end
else
local step=G.SPIRAL_EVERY
if count>1 then
step=math.max(math.min(G.SPIRAL_EVERY,
(cr-G.LIGHT_LEAD-off-O-aQ)/(count-1)),0.1)
end
for j=0,count-1 do
local g=cd+j
add(g,off+j*step,across(P(g))+G.SPIRAL_CURL,T,
O+0.5,O)
end
end
end
return plan,shapes[1]
end
local function bZ(t)
if not OF.util.is_host()then return end
local at,r=OF.ring.at(),OF.ring.radius()
if at==nil or r==nil then return end
az=az+1
local count,bg=0,0
local who=nil
for id,b in pairs(U)do
if t>b.boom+aW and b.fullBoom==b.boom then
U[id]=nil
aM=true
elseif t>b.boom+aW then
count=count+1
elseif t<b.seg then
count=count+1
if b.wave==nil then bg=bg+1 end
if b.seg-t<=cI then
who=who or cC()
for _,m in ipairs(who)do
if(m.pos.x-b.x)^2+(m.pos.z-b.z)^2<a6*a6 then
b.seg,b.boom=b.seg+bw,b.boom+bw
b.nextTurn=b.nextTurn+bw
aM=true
break
end
end
end
else
count=count+1
if b.wave==nil then bg=bg+1 end
local x,z,cO=ao(b,t)
if not cO then
local dx,dz=x-at.x,z-at.z
local out=math.sqrt(dx*dx+dz*dz)
local c3=math.sin(b.yaw)*dx+math.cos(b.yaw)*dz>0
if out>r*ae and c3 and b.walking then
turn(b,t,bI(b,x,z,at,r,math.floor(t*10)),true)
elseif t>=b.nextTurn then
if b.kind==T then
local dw=aa
+(bn-aa)*J(b.id,math.floor(t*10),4)
b.nextTurn=t+dw
if b.walking then
turn(b,t,b.yaw,false)
else
turn(b,t,J(b.id,math.floor(t*10),5)*2*math.pi,true)
end
else
b.nextTurn=t+av
local m=dc(b)or c1(x,z)
if m~=nil then
turn(b,t,math.atan(m.pos.x-x,m.pos.z-z),true)
end
end
end
end
end
end
local players=#OF.ring.pushable()
while R(aj+1)-G.CALL_LEAD<=t do
aj=aj+1
local when=R(aj)
local row=ad(when)
local size=math.min(bX(players,row),ai-count-#ab)
if row.every>0 and size>0 and t<when+0.5 then
local plan=bY(aj,when,r,size)
for _,spec in ipairs(plan)do ab[#ab+1]=spec end
end
end
local i=1
while i<=#ab do
local spec=ab[i]
if t>=spec.at-G.LIGHT_LEAD then
table.remove(ab,i)
if count<ai and t<spec.at-G.LIGHT_LEAD+0.5
and cV(t,at,r,spec)~=nil then
count=count+1
end
else
i=i+1
end
end
local cW=aE(t)
local want=cg(t,players)
if cW=="wave"then
want=math.floor(want/2)
elseif cW=="breather"then
want=0
end
if bg<want and count<ai and t-a9>=ca then
a9=t
if cV(t,at,r)~=nil then count=count+1 end
end
local refresh=az%(a2*am)==0
if(aM or refresh)and az%a2==0 then
aM=false
if refresh then N=am end
br(at)
end
end
local function ct(o)
if o==nil or o.activeFlags==0 then return true end
return OF.util.asks(OF.util,"owns")and not OF.util.owns(o)
end
local function cP(o)
if not ct(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local a_=nil
local bh=nil
local function bi()
for id,o in pairs(drawn)do cP(o)drawn[id]=nil end
if a_~=nil then a_()end
if bh~=nil then bh()end
end
local function ag(x,z,at)
local y=OF.util.optional("find_floor_height",nil,x,at.y+400,z)
if type(y)~="number"or y<at.y-600 then return at.y end
return y
end
local aT={}
local a0,aU,ak={},{},{}
G.BOOM_FRAMES=9
G.BOOM_MOST=48
G.BOOM_SCALE=1.5
local b_,bj,bJ=5,95,0.8
aI=function()a0,aU,ak={},{},{}end
G.BOOM_MARK=0x42584230
local function cj(o)
return o~=nil and o.activeFlags~=0 and o.oBehParams==G.BOOM_MARK
end
local function b5(x,y,z,scale)
if#a0>=G.BOOM_MOST then return end
local o=OF.util.optional("spawn_non_sync_object",nil,
id_bhvStaticObject,E_MODEL_EXPLOSION,x,y,z,nil)
if o==nil then return end
o.oBehParams=G.BOOM_MARK
OF.util.optional("obj_set_billboard",nil,o)
OF.util.optional("obj_scale",nil,o,scale)
o.oAnimState=0
o.oOpacity=255
a0[#a0+1]=o
aU[#aU+1]=0
ak[#ak+1]=scale
end
local function bt(all)
local keep,bP,bk={},{},{}
for i,o in ipairs(a0)do
local cE=aU[i]+1
if all or cE>=G.BOOM_FRAMES then
if cj(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
elseif cj(o)then
o.oAnimState=cE
o.oOpacity=math.max(0,255-14*cE)
OF.util.optional("obj_scale",nil,o,(cE/G.BOOM_FRAMES+1)*ak[i])
keep[#keep+1]=o
bP[#bP+1]=cE
bk[#bk+1]=ak[i]
end
end
a0,aU,ak=keep,bP,bk
end
bh=function()bt(true)end
local function fx(kind,model,x,y,z,df,size,dg,dl)
local bz=OF.foes
if type(bz)~="table"or type(bz.fx)~="function"or type(bz.FX_MODEL)~="table"then
return nil
end
local id=bz.FX_MODEL[model]
if id==nil or bz[kind]==nil or df<1 then return nil end
return bz.fx(bz[kind],id,x,y,z,math.floor(df),size,dg,dl)
end
local function dA(id,x,y,z,t)
aT[id]={x=x,y=y,z=z,t=t}
b5(x,y,z,G.BOOM_SCALE)
for k=0,b_-1 do
local a=(k+id*0.37)*2*math.pi/b_
b5(x+math.sin(a)*bj,y-30,z+math.cos(a)*bj,
bJ)
end
fx("FX_WAVE","wave",x,y-bD+2,z,G.BOOM_FRAMES,1,0,function(f)
f.oVelY=40
f.oForwardVel=(X-40)/(G.BOOM_FRAMES-1)
end)
end
local function dh(id,x,z,at,t)
cP(drawn[id])
drawn[id]=nil
if al[id]then return end
al[id]=t or 0
dA(id,x,ag(x,z,at)+bD,z,t)
OF.gamemodes.round_sound_throttled("bxboom",4,
SOUND_GENERAL2_BOBOMB_EXPLOSION,nil)
end
local function dB(o)
local cX=gObjectAnimations~=nil and gObjectAnimations[a7]or nil
if cX==nil then return end
o.oAnimations=cX
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,bU,1.0)
end
local bK=X+250
local function c4(id,x,z)
if aN["w"..id]then return end
aN["w"..id]=true
if OF.ring.am_out()or not OF.util.can_play(0)then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local dx,dz=m.pos.x-x,m.pos.z-z
if dx*dx+dz*dz<=bK*bK then
OF.gamemodes.cue("hazard",nil,"bxnear")
end
end
G.KIND_FX={4,3,1}
G.PAD_WIDE=105/120
G.PAD_FLAT=0.02
G.PAD_FILL=90
G.PILLAR_TALL=520
G.BEAM_REACH=0.89
local ap=nil
local beams={}
local function bQ(x,z,at)
local a=math.atan(x-at.x,z-at.z)
return math.floor(a/(2*math.pi/GATES)+0.5)%GATES
end
local function cu(id,b,t,at)
if cS[id]then return end
cS[id]=true
local frames=(b.seg-t)*30
local y=ag(b.x,b.z,at)
local cF=G.KIND_FX[b.kind]or 4
fx("FX_FILL","fill",b.x,y+4,b.z,frames,G.PAD_FILL/100,cF)
beams[id]={o=fx("FX_PILLAR","beam",b.x,y,b.z,frames,1,cF,function(f)
f.oVelY=G.PILLAR_TALL/1000
end),gate=bQ(b.x,b.z,at)}
end
local function cv(t,at,b6)
local r=OF.ring.radius()
if r==nil then return end
if ap==nil then
ap=OF.util.optional("smlua_model_util_get_id",nil,"of_panel_arrows_geo")
if ap==E_MODEL_ERROR_MODEL then ap=false end
end
if not ap then return end
local cY={}
for g=0,GATES-1 do
local x,z=aG(g,at,r)
local token=OF.gamemodes.show_token("bxGate"..g,ap,
{x=x,y=ag(x,z,at)+1,z=z},nil)
if token~=nil then
token.oFaceAngleYaw=math.floor(across(P(g))*32768/math.pi)%65536
local wide=math.min(G.PAD_WIDE,r*ae*2*math.pi/GATES*0.42/120)
if b6[g]then wide=wide*(1.3+0.12*math.sin(t*18))end
OF.util.optional("obj_scale_xyz",nil,token,wide,wide*G.PAD_FLAT,wide)
cY[g]={x=token.oPosX or x,y=token.oPosY,z=token.oPosZ or z,wide=wide}
end
end
for id,cQ in pairs(beams)do
local o,pad=cQ.o,cY[cQ.gate]
if o==nil or o.activeFlags==0 or not b6[cQ.gate]then
beams[id]=nil
elseif pad~=nil then
o.oPosX,o.oPosZ=pad.x,pad.z
if pad.y~=nil then o.oPosY=pad.y end
o.oFriction=pad.wide*G.BEAM_REACH
end
end
local racer=OF.gm_shellrace
if type(racer)=="table"and OF.util.asks(racer,"paint_panels")
and OF.util.asks(racer,"panel_clock")then
racer.paint_panels(racer.panel_clock())
end
end
a_=function()
for g=0,GATES-1 do OF.gamemodes.hide_token("bxGate"..g)end
end
local function dC(id,b,x,z,t,at)
if aN["t"..id]then return end
aN["t"..id]=true
local frames=(b.boom-t)*30
local y=ag(x,z,at)
if OF.foes~=nil and OF.util.asks(OF.foes,"mark")then
OF.foes.mark(x,y,z,X,math.floor(frames)+4,3)
end
fx("FX_FILL","fill",x,y+4,z,frames,X/100,3)
end
local function dD(t,at)
local b7={}
for id,b in pairs(bombs)do
local x,z,a1=ao(b,t)
if a1 and t<b.boom then
c4(id,x,z)
dC(id,b,x,z,t,at)
end
if t<b.seg and ct(drawn[id])and not al[id]then
b7[bQ(b.x,b.z,at)]=true
cu(id,b,t,at)
elseif t>=b.boom then
dh(id,x,z,at,t)
else
local o=drawn[id]
local y=ag(x,z,at)
if ct(o)then
o=OF.util.optional("spawn_non_sync_object",nil,
id_bhvStaticObject,E_MODEL_BLACK_BOBOMB,x,y,z,nil)
drawn[id]=o
if o~=nil then dB(o)end
end
if o~=nil then
local rate=cm
if a1 then
rate=cn
elseif b.walking then
rate=c6[b.kind]*aF(b.seg)
end
if o.oAnimations~=nil then
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,
o,bU,rate)
end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
if a1 then
OF.gamemodes.round_sound_from(o,SOUND_AIR_BOBOMB_LIT_FUSE)
end
o.oFaceAngleYaw=math.floor(b.yaw*32768/math.pi)%65536
local scale=1.0
if a1 and math.floor(t*12)%2==0 then scale=1.3 end
if b.kind==c5 then scale=scale*1.2 end
OF.util.optional("obj_scale",nil,o,scale)
end
end
end
for id,o in pairs(drawn)do
if bombs[id]==nil then cP(o)drawn[id]=nil end
end
cv(t,at,b7)
end
local function b0(m)
if m.action~=nil and(m.action&ACT_FLAG_SHORT_HITBOX)~=0 then return cc end
return co
end
local function caught(m,t)
if m==nil or m.pos==nil then return false end
local dE=b0(m)
for id,blast in pairs(aT)do
if t-blast.t>aW then
aT[id]=nil
else
local dx,dz=m.pos.x-blast.x,m.pos.z-blast.z
local cZ=X+a8
if dx*dx+dz*dz<cZ*cZ
and m.pos.y<blast.y and m.pos.y+dE>blast.y-bo then
return true
end
end
end
return false
end
local function b8(m,t)
if m==nil or m.pos==nil then return nil end
local dF=b0(m)
for id,b in pairs(bombs)do
local o=drawn[id]
if t<b.boom and not al[id]and not ct(o)then
local scale=1
if o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale~=nil then
scale=o.header.gfx.scale.x or 1
end
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
local c_=bp*scale+a8
if dx*dx+dz*dz<c_*c_
and m.pos.y<o.oPosY+bV*scale and m.pos.y+dF>o.oPosY then
return id
end
end
end
return nil
end
local aB={}
local bL=1.5
local bM=false
local function aV()
if bM then return end
if not OF.util.asks(OF.net,"register_action")then return end
bM=true
OF.net.register_action(aH,"round_move",function(cG,di)
if not OF.util.is_host()then return false,"Only the host."end
if OF.gamemodes.current()==nil or OF.gamemodes.current().key~="bombxing"
or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
return false,"No round."
end
local at=OF.ring.at()
local b=U[tonumber(di)or-1]
if at==nil or b==nil then return false,"No such Bob-omb."end
local t=OF.gamemodes.since_start()
if t>=b.boom then return true end
local li=tonumber(cG)or-1
local was=OF.gamemodes.role(li)
if was==bu then
aB[li]=aB[li]or t
if t-aB[li]>bL then return false,"You are out."end
elseif was~=bO then
return false,"Not in this round."
end
local x,z=ao(b,t)
local m=gMarioStates[li]
if m==nil or m.pos==nil
or(m.pos.x-x)^2+(m.pos.z-z)^2>bq*bq then
return false,"Not near that Bob-omb."
end
b.x,b.z,b.seg,b.walking=x,z,t,false
b.boom=t
aM=false
br(at)
return true
end)
end
local function ce(t,at)
if OF.ring.am_out()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
if OF.gamemodes.in_grace()then return end
local id=b8(m,t)
if id~=nil then
local b=bombs[id]
local x,z=ao(b,t)
b.boom=t
dh(id,x,z,at,t)
aV()
if OF.util.asks(OF.net,"host_does")then
OF.util.report(OF.net.host_does(aH,id))
end
OF.ring.go_out("Touched a Bob-omb")
return
end
if caught(m,t)then
OF.ring.go_out("Caught in a Bob-omb's blast")
end
end
local function cw(n)
local names={}
for _,shape in ipairs(aw(n))do
names[#names+1]=OF.lang.t(G.SHAPE_NAMES[shape]or"Line")
end
return table.concat(names," + ")
end
bW=function(t)
local dm,n=aE(t)
if dm~="wave"or n<=called then return end
called=n
if OF.ring.am_out()or not OF.util.asks(OF.hud,"banner")then return end
if t>R(n)+G.LIGHT_LEAD then return end
OF.hud.banner("objective",OF.lang.fill("Wave @",tostring(n)),cw(n),{side="us"})
end
local mode={
key="bombxing",
resultsBy="survival",
name="Blast Crossing",
blurb="walking Bob-ombs keep coming in - be anywhere but the blast",
aims={[bO]="Stay out of every blast - one and you are out."},
how="Bob-ombs walk in through the glowing pads round the edge.\n"
.."A pad lights up a second before one comes through it.\n"
.."Yellow wanders, red chases you, ice blue chases fast.\n"
.."Each one stops and flashes before it blows: the red disc is the blast.\n"
.."Touch one and it goes off - and you are out.\n"
.."Caught in a blast is out. Off the edge is out too.\n"
.."Waves march in formation, then you get a breather.\n"
.."Last one standing wins, or all still up at the buzzer.",
minPlayers=2,
maps={"bowser1","bowser2","bowser3","the_plate","desert_cage","aquarium"},
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=120,
saysOut=true,
lensRole=bu,
music=SEQ_EVENT_BOSS,
target={name="arena width",
asks="Arena width",
shownIf=function()return false end,
default=a3,
min=800,max=aC,step=100},
out_cause=function()return OF.ring.cause and OF.ring.cause()or nil end,
options={
{key="size",name="Arena size",
help="how big the arena starts - it grows with the lobby",
choices={
{key="normal",name="normal",help="the usual arena, grown for a big lobby"},
{key="snug",name="snug",help="a smaller arena - less room to dodge"},
{key="roomy",name="roomy",help="a bigger arena - more room to run"},
}},
{key="bombs",name="Bob-ombs",
help="how many Bob-ombs walk the arena at once",
choices={
{key="normal",name="normal",help="the usual crowd, growing as it runs"},
{key="more",name="more",help="half as many again - very little room"},
}},
},
}
function mode.setup(players,bR)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,bO)
end
local named=bR~=nil and(bR.targetNamed
or(OF.gamemodes.targetChoice~=nil and OF.gamemodes.targetChoice[mode.key]~=nil))
if named then
OF.ring.set_opening(OF.ring.opening_for(bR.target,#players,aC))
else
OF.ring.set_opening(mode.size_opening(OF.gamemodes.option_now("size"),#players))
end
end
mode.SIZE_SCALE={normal=1,snug=0.8,roomy=1.25}
function mode.size_opening(pick,count)
local base=math.floor(a3*(mode.SIZE_SCALE[pick]or 1)+0.5)
return OF.ring.opening_for(base,count,aC)
end
function mode.pin()
OF.ring.pin()
end
local function cf()
if not OF.util.is_host()then return end
U,bF,a9,az,aM={},1,-99,0,false
OF.gm_bombxing_forget_sent()
aj,ab,bx=0,{},nil
end
function mode.on_start()
OF.ring.on_start()
cf()
aB={}
bombs,aY,al,judged,aN,aT={},nil,{},{},{},{}
cS,called,beams={},0,{}
bi()
aV()
end
function mode.scenery()
local at=OF.ring.at()
if at==nil or OF.gamemodes.state()~=OF.gamemodes.ACTIVE
or not OF.util.round_screen()then
bi()
return
end
local t=OF.gamemodes.since_start()
bt(false)
cA(at,t)
dD(t,at)
ce(t,at)
bW(t)
end
function mode.before_mario_update(m)
OF.ring.tick_window()
if OF.ring.am_out()then
OF.ring.watch_frame(m)
end
end
function mode.update()
if OF.ring.am_out()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
local at=OF.ring.at()
if at==nil then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
if(m.health or 0)<0x880 then m.health=0x880 end
m.hurtCounter=0
m.peakHeight=m.pos.y
if m.pos.y<at.y-cH then
OF.ring.go_out("Off the edge")
return
end
if OF.ring.timed_out(0)then
OF.ring.go_out("Off the arena")
end
end
function mode.host_update()
bZ(OF.gamemodes.since_start())
local ending,who=OF.ring.verdict()
if ending==OF.ring.LAST_ONE then
OF.gamemodes.finish("@ won.",who.np.name,who.np.name)
elseif ending==OF.ring.NOBODY_PUSHABLE then
OF.gamemodes.abandon("Nobody left on the arena for the Bob-ombs.")
elseif ending==OF.ring.RING_EMPTY then
OF.gamemodes.finish("The Bob-ombs got everybody.")
end
end
mode.symmetric=true
function mode.overtime()
return OF.ring.overtime(20)
end
function mode.on_timeout()
local ah=OF.ring.pushable()
if#ah==1 then
OF.gamemodes.finish("@ won.",ah[1].np.name,ah[1].np.name)
return
end
if#ah==0 then
OF.gamemodes.finish("Nobody won.")
return
end
local names={}
for _,entry in ipairs(ah)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#ah==1 and"Time - 1 player won."or"Time - @ players won.",{names=names},
tostring(#ah))
end
mode.seat={
take=function(cx)
aB[cx]=nil
return nil
end,
}
function mode.cleanup()
bi()
bombs,aY,al,judged,aN,aT={},nil,{},{},{},{}
cS,called,beams={},0,{}
if OF.util.is_host()then
OF.gamemodes.stream_send(b2[1],nil)
end
OF.ring.let_go()
end
function mode.terms()
return OF.lang.fill("last one up, @ arena, @ bombs at most",
OF.lang.t(OF.gamemodes.option_showing("bombxing","size")or"normal"),tostring(ai))
end
function mode.standing(bN)
if OF.gamemodes.role(bN)==bu then return"OUT"end
if not OF.util.can_play(bN)then return"AWAY"end
return nil
end
function mode.hud()
if OF.ring.am_out()then
OF.gamemodes.out_banner()
return
end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.asks(OF.hud,"state_line")then return end
local left=OF.ring.window_left~=nil and OF.ring.window_left(0)or nil
if left~=nil then
OF.hud.state_line("back",OF.lang.t("Back in"),{prio=85,tone="warn",
urgent=true,figure=math.max(1,math.ceil(left))})
return
end
local c0,n,rest=aE(OF.gamemodes.since_start())
if c0=="wave"then
OF.hud.state_line("bxwave",OF.lang.t("Wave"),{prio=60,tone="warn",figure=n})
elseif c0=="breather"then
OF.hud.state_line("bxrest",OF.lang.t("Breather"),{prio=55,tone="good",
meter=rest/G.BREATHER})
elseif rest<=5 then
OF.hud.state_line("bxnext",OF.lang.t("Next wave"),{prio=50,tone="mute",
figure=math.max(1,math.ceil(rest))})
end
end
function mode.sky_dome()
return"abendgold"
end
mode.bomb_pos=ao
mode.pace_at=aF
mode.plan_wave=bY
mode.wave_size=bX
mode.wave_time=R
mode.wave_life=ba
mode.wave_shapes=aw
mode.wave_state=aE
mode.phase_at=ad
mode.gate_xz=aG
mode.gate_of=bQ
mode.chase_clear=bs
mode.host_tick=bZ
mode.PHASES=a4
function mode.drawn()
return drawn
end
mode.HUNT_SHARE,mode.WANDER_LEAST=bB,aa
function mode.host_bombs()
return U
end
mode.after_id=G.after_id
mode.listen=cA
function mode.blown()return al end
mode.cap_for=cg
mode.weights_at=bG
mode.flash_for=aO
mode.pack_entry=bH
mode.unpack_entry=bf
function mode.bombs()
return bombs
end
function mode.hear(b)
if b~=nil and b.id~=nil then bombs[b.id]=b end
end
function mode.blasts()
return aT
end
mode.touching=b8
function mode.numbers()
return{blast=X,blastBelow=bo,body=bp,
bodyTall=bV,touch=aH,
speed=bA,keys=b2,entry=aX,
most=ai,anims=a7,waveFirst=bC,
paceMost=bS,paceFull=bT,ringStop=G.RING_STOP,
edge=ae,shapes=b9,gates=GATES,lead=G.LIGHT_LEAD,
safeGate=G.SAFE_GATE,safePath=G.SAFE_PATH,pathLook=G.PATH_LOOK,
chaseClear=G.CHASE_CLEAR,gateRest=G.GATE_REST,fastest=G.FASTEST,
flashLeast=aR,breather=G.BREATHER,callLead=G.CALL_LEAD,
run=cR,capMost=G.CAP_MOST,waveMost=G.WAVE_MOST,padClear=a6,
fuseMost=a5,booms=function()return#a0 end}
end
function mode.may_bank()
return false
end
mode.contract={
leaves=function(_,_)end,
endStats={},
controls={
{button="Stick",text="run"},
{button="A",text="jump"},
},
rules="Keep clear of the Bob-ombs walking in - a touch or a blast puts you out. The last one standing wins.",
}
OF.gamemodes.register(mode)
