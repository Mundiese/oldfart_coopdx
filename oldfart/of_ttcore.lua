local aP=OF.bind("get_global_timer",0)
OF=OF or{}
OF.ttcore=OF.ttcore or{}
local G=OF.ttcore
G.on_result=nil
local TK=OF.tablekit
local floor,aC,min,aO=math.floor,math.max,math.min,math.abs
local K={}G.K=K
K.COUNT=16
K.KEYS_A={"ofTtA1","ofTtA2","ofTtA3","ofTtA4","ofTtA5","ofTtA6","ofTtA7","ofTtA8","ofTtA9","ofTtA10","ofTtA11","ofTtA12","ofTtA13","ofTtA14","ofTtA15","ofTtA16"}K.KEYS_B={"ofTtB1","ofTtB2","ofTtB3","ofTtB4","ofTtB5","ofTtB6","ofTtB7","ofTtB8","ofTtB9","ofTtB10","ofTtB11","ofTtB12","ofTtB13","ofTtB14","ofTtB15","ofTtB16"}K.KEYS_C={"ofTtC1","ofTtC2","ofTtC3","ofTtC4","ofTtC5","ofTtC6","ofTtC7","ofTtC8","ofTtC9","ofTtC10","ofTtC11","ofTtC12","ofTtC13","ofTtC14","ofTtC15","ofTtC16"}K.PACKET_ASK,K.PACKET_PRIV="ttask","ttpriv"K.PACKET_NO="ttno"K.STAND_RETRY,K.STAND_TRIES=30,3
K.STANDIN=100
K.MAX_SEATS=16
K.SETUP=45
K.GAME_END=240
K.COUNTDOWN=600
K.ALL_READY=30
K.AWAY_AFTER=2
K.AWAY_TURN=90
K.AWAY_STAND=1800
K.ROUND_END=120
K.STANDIN_THINK=40
K.AUTO_WAIT=90
K.PUBLIC_MAX=236
K.FAMILY_CLOCK={card=600,dice=450,board=900}K.ASK_LEN=40
K.PRIV_LEN=200
K.STAKE_MOST=5
K.PRACTICE=20
G.clockScale=nil
G.camOverride=nil
local function J()return aP()or 0 end
K.PASS_S=0.34
local function bb()return OF.util.wall_s()end
G.now=J
local function aD()
local np=gNetworkPlayers[0]if np==nil or np.globalIndex==nil or np.globalIndex<0 then return nil end
return np.globalIndex
end
G.my_global=aD
G.GAMES=G.GAMES or{}G.GAME_LIST=G.GAME_LIST or{}
function G.register_game(ak)if type(ak)~="table"or type(ak.key)~="string"or#ak.key>12 or string.find(ak.key,"[;,|]")then
return false
end
if type(ak.host_new)~="function"or type(ak.host_ask)~="function"or type(ak.host_auto)~="function"or type(ak.public)~="function"or type(ak.result)~="function"then
return false
end
ak.seats=ak.seats or{2,2}ak.rulesets=ak.rulesets or{{key="classic",name="Classic",sheet={}}}if G.GAMES[ak.key]==nil then G.GAME_LIST[#G.GAME_LIST+1]=ak.key end
G.GAMES[ak.key]=ak
return true
end
function G.take_pending()
local list=OF.ttpending
OF.ttpending=nil
for _,dj in ipairs(list or{})do G.register_game(dj)end
end
function G.games_for(venue,dl)
local out={}
local v=G.VENUES[venue]for _,key in ipairs(G.GAME_LIST)do
local bF=G.GAMES[key]if bF~=nil and(bF.venues==nil or bF.venues[venue]~=false)and(v==nil or type(v.allows)~="function"or v.allows(bF))then
out[#out+1]=bF
end
end
local at={}for k,dm in ipairs(out)do at[dm]=k end
table.sort(out,function(a,b)
local fa,fb=G.FAMILY_ORDER[a.family or"board"]or 9,G.FAMILY_ORDER[b.family or"board"]or 9
if fa~=fb then return fa<fb end
if(a.order or 50)~=(b.order or 50)then return(a.order or 50)<(b.order or 50)end
return at[a]<at[b]end)return out
end
G.FAMILY_ORDER={card=1,dice=2,board=3}
function G.turn_clock(b5,rs)
local row=b5.rulesets[rs or 1]
local frames=(row~=nil and row.clock)or(b5.clock~=nil and b5.clock.turn)or K.FAMILY_CLOCK[b5.family or"board"]or 900
if G.clockScale~=nil then frames=aC(30,floor(frames*G.clockScale))end
return frames
end
G.VENUES=G.VENUES or{}G.SLOTS=G.SLOTS or{}
function G.venue(key,row)if type(row)~="table"or type(row.tables)~="table"then return false end
row.key=key
row.first=row.first or 1
for k=1,#row.tables do
local n=row.first+k-1
if n<1 or n>K.COUNT then return false end
local owner=G.SLOTS[n]if owner~=nil and owner.venue~=key then return false end
end
G.VENUES[key]=row
for k=1,#row.tables do G.SLOTS[row.first+k-1]={venue=key,k=k}end
return true
end
function G.venue_of(n)
local s=G.SLOTS[n]return s~=nil and G.VENUES[s.venue]or nil,s~=nil and s.k or nil
end
function G.inside(n,c2)
local v=G.venue_of(n)if v==nil then return false end
local dn=gNetworkPlayers[c2 or 0]if dn==nil or not dn.connected then return false end
local ed=OF.groups
if OF.util.asks(ed,"of")then
local want=ed[v.group or"FREE"]if want~=nil and ed.of(c2 or 0)~=want then return false end
end
if type(v.here)=="function"then
local ok,inside=pcall(v.here,c2 or 0)return ok and inside==true
end
return true
end
function G.level_floor(x,y,z)
local dp=OF.util.optional("find_floor_height",nil,x,y,z)
local from=y
for _=1,6 do
local bp=OF.util.optional("collision_find_surface_on_ray",nil,x,from,z,0,-4000,0)if bp==nil or bp.surface==nil or bp.hitPos==nil then return dp end
if bp.surface.object==nil then return bp.hitPos.y end
from=bp.hitPos.y-2
end
return dp
end
G.spotCache={}
function G.spot(n)
local v,k=G.venue_of(n)if v==nil then return nil end
local level=type(v.level)=="function"and v.level()or nil
local c=G.spotCache[n]if c~=nil and c.level==level then return c end
local row
if type(v.table)=="function"then row=v.table(k)else row=v.tables[k]end
if row==nil then return nil end
local y=row.y
if row.floor~=false then
local fy=G.level_floor(row.x,(row.y or 0)+400,row.z)if type(fy)=="number"and fy>-20000 then y=fy end
end
c={x=row.x,y=y or 0,z=row.z,yaw=row.yaw or 0,seats=min(K.MAX_SEATS,row.seats or 4),level=level,venue=v.key,ringHolder={}}G.spotCache[n]=c
return c
end
K.SEAT_ARC,K.SEAT_LEAST=135,190
function G.chair_spot(n,i)
local c=G.spot(n)if c==nil or i==nil or i<1 or i>c.seats then return nil end
local v=G.venue_of(n)
local r=TK.ring_radius(c.seats,K.SEAT_ARC,K.SEAT_LEAST)return TK.ring(c.ringHolder,c,i,c.seats,r,(c.yaw or 0)*math.pi/0x8000,v~=nil and v.span or nil)end
K.LAYOUT_CLEAR=100
K.LAYOUT_GLIDE=30
K.LAYOUT_OUT=90
local PI,ap=math.pi,2*math.pi
local function bs(a)a=a%ap
if a>PI then a=a-ap end
return a
end
local a0={S=true,T=true,R=true,E=true,G=true}
local function ae(i,count,bt)if bt~=nil and bt<ap-1e-6 then
local k=count>1 and(i-1)/(count-1)or 0.5
return-bt/2+k*bt
end
return bs((i-1)*ap/math.max(1,count))end
G.chair_angle=ae
function G.layout_targets(cl,count,bT)if cl==nil or bT==nil or bT>=ap-1e-6 then return nil end
local bd=cl.layout
if bd==nil then bd=cl.family=="board"and"even"or"arc"end
local out
if type(bd)=="function"then
local ok,got=pcall(bd,count,bT)if not ok or type(got)~="table"or#got~=count then return nil end
out={}for k=1,count do
if type(got[k])~="number"then return nil end
out[k]=bs(got[k])end
elseif bd=="even"and count==2 then out={-PI/2,PI/2}elseif bd=="even"and count==3 then out={-2*PI/3,0,2*PI/3}elseif bd=="even"and count==4 then out={-3*PI/4,-PI/4,PI/4,3*PI/4}else return nil end
table.sort(out)return out
end
local bu={}
local function cG(k)if bu[k]~=nil then return bu[k]end
local out,cQ,used={},{},{}
local function go(d)if d>k then
local p={}for j=1,k do p[j]=cQ[j]end
out[#out+1]=p
return
end
for j=1,k do
if not used[j]then
used[j],cQ[d]=true,j
go(d+1)used[j]=false
end
end
end
go(1)bu[k]=out
return out
end
local function bf(aV,aQ,count,c3,clear,bU)
local base,bV={},0
for i=1,count do base[i]=ae(i,count,c3)end
local function bg(a)for i=1,count do
if aQ[i]and aO(bs(a-aV[i]))<clear then return false end
end
return true
end
local taken={}for i=1,count do
if not aQ[i]and bg(base[i])then aV[i],taken[i]=base[i],true end
end
for i=1,count do
if aV[i]==nil then
local best,dq=nil,math.huge
for j=1,count do
if aQ[j]and not taken[j]and bg(base[j])then
local d=aO(base[j]-base[i])if d<dq then best,dq=j,d end
end
end
if best~=nil then aV[i],taken[best]=base[best],true end
end
end
for i=1,count do
if aV[i]==nil then
local used={}for j=1,count do if aV[j]~=nil then used[#used+1]=aV[j]end end
if bU then used[#used+1]=PI end
table.sort(used)
local cR,wide=0,-1
for k=1,#used do
local cH=used[k]
local c4=k<#used and used[k+1]or used[1]+ap
if c4-cH>wide then cR,wide=bs(cH+(c4-cH)/2),c4-cH end
end
aV[i]=cR
end
bV=bV+aO(aV[i]-base[i])end
return bV
end
function G.layout_of(t,count,bW,bX,cm)if t==nil or not a0[t.state]or t.def==nil or count==nil or count<2 then return nil end
local cn=t.def
local players,bh={},{}for i=1,math.min(count,t.n or 0)do
local c5=t.st[i]if t.seats[i]~=nil and(c5=="p"or c5=="a"or c5=="h")then
players[#players+1]=i
bh[i]=true
end
end
local k=#players
if k<2 or k>6 then return nil end
local am=nil
if type(cn.teams)=="function"then
am={}
local sizes,names={},{}for _,i in ipairs(players)do
local ok,s=pcall(cn.teams,t,i)if not ok or s==nil then am=nil break end
if sizes[s]==nil then names[#names+1]=s end
sizes[s]=(sizes[s]or 0)+1
am[i]=s
end
if am~=nil and not(#names==2 and sizes[names[1]]==sizes[names[2]])then am=nil end
if am~=nil then for _,i in ipairs(players)do am[i]=am[i]==names[1]and 0 or 1 end end
end
local targets=G.layout_targets(cn,k,bW)if targets==nil then
if am==nil then return nil end
targets={}for j,i in ipairs(players)do targets[j]=ae(i,count,bW)end
table.sort(targets)end
local clear=2*math.asin(min(1,K.LAYOUT_CLEAR/(2*math.max(1,cm or K.SEAT_LEAST))))
local best,bi=nil,math.huge
for _,p in ipairs(cG(k))do
local ok=true
if am~=nil then
for j=1,k do
if p[j]%2~=am[players[j]]%2 then
ok=false
break
end
end
if not ok then
ok=true
for j=1,k do if p[j]%2==am[players[j]]%2 then ok=false break end end
end
end
if ok then
local co={}for j=1,k do co[players[j]]=targets[p[j]]end
local cp=bf(co,bh,count,bW,clear,bX)if cp<bi-1e-9 then best,bi=co,cp end
end
end
return best
end
local function bq(c,a,r)
local w=a+(c.yaw or 0)*PI/0x8000
local ox,oz=math.sin(w)*r,math.cos(w)*r
return{x=c.x+ox,y=c.y,z=c.z+oz,yaw=TK.yaw_to(-ox,-oz),a=w}end
function G.seat_spot(n,i)
local c=G.spot(n)if c==nil or i==nil or i<1 or i>c.seats then return nil end
local v=G.venue_of(n)
local bY=v~=nil and v.span or nil
local r=TK.ring_radius(c.seats,K.SEAT_ARC,K.SEAT_LEAST)
local t=G.view(n)if c.layT~=t then
c.layT=t
local cq=G.layout_of(t,c.seats,bY,v~=nil and v.dealer==true,r)
local key="-"if cq~=nil then
local parts={}for j=1,c.seats do parts[j]=string.format("%.4f",cq[j])end
key=table.concat(parts,",")end
if key~=c.layKey then
local now=J()
local from={}for j=1,c.seats do
from[j]=c.layShown~=nil and c.layShown(j,now)or ae(j,c.seats,bY)end
local to=cq or{}for j=1,c.seats do if to[j]==nil then to[j]=ae(j,c.seats,bY)end end
local at=c.layKey~=nil and now or-K.LAYOUT_GLIDE
c.layKey,c.laySpots=key,{}c.layShown=function(j,f)
local k=TK.clamp01((f-at)/K.LAYOUT_GLIDE)return from[j]+(to[j]-from[j])*TK.ease(k),k
end
c.layFrom,c.layTo=from,to
end
end
if c.layKey==nil then return G.chair_spot(n,i)end
local a1=c.laySpots[i]if a1~=nil then return a1 end
local a,k=c.layShown(i,J())if k>=1 then
if c.layKey=="-"then a1=G.chair_spot(n,i)else a1=bq(c,a,r)end
c.laySpots[i]=a1
return a1
end
local moving=aO(c.layTo[i]-c.layFrom[i])>1e-6
return bq(c,a,r+(moving and K.LAYOUT_OUT*math.sin(k*PI)or 0))end
function G.dealer_spot(n)
local c=G.spot(n)
local v=G.venue_of(n)if c==nil or v==nil or not v.dealer then return nil end
if c.dealerSpot~=nil then return c.dealerSpot end
local r=TK.ring_radius(c.seats,K.SEAT_ARC,K.SEAT_LEAST)
local a=(c.yaw or 0)*math.pi/0x8000+math.pi
local dr,dt=math.sin(a)*r,math.cos(a)*r
c.dealerSpot={x=c.x+dr,y=c.y,z=c.z+dt,yaw=TK.yaw_to(-dr,-dt)}return c.dealerSpot
end
local function a2(xs,n,fmt)
local out={}for i=1,n do
local v=xs[i]out[i]=v==nil and""or(fmt~=nil and string.format(fmt,v)or tostring(v))end
return table.concat(out,",")end
function G.unpack(bw)
local ta,du,tc=bw[1],bw[2],bw[3]if type(ta)~="string"or type(du)~="string"or type(tc)~="string"then return nil end
local a,b=TK.fields(ta),TK.fields(du)
local c6=string.find(tc,";",1,true)if c6==nil or#a<11 or#b<5 then return nil end
local c={string.sub(tc,1,c6-1)}if not TK.same_serial({a,b,c})then return nil end
local en,kind,c7,dv=string.match(a[8],"^(%d+)%.(%a)%.(%d+)%.(%-?%d+)$")
local t={serial=tonumber(a[1])or 0,game=a[2],rs=tonumber(a[3])or 1,state=a[4],turn=tonumber(a[5])or 0,version=tonumber(a[6])or 0,left=tonumber(a[7])or 0,ev={n=tonumber(en)or 0,kind=kind or"-",seat=tonumber(c7)or 0,val=tonumber(dv)or 0},gid=tonumber(a[9])or 0,cap=tonumber(a[10])or 0,aux=a[11]or"",stake=tonumber(a[12])or 0,total=tonumber(a[13])or 0,aiLvl=tonumber(a[14])or 2,seats={},st={},place={},score={},pub=string.sub(tc,c6+1),got=J(),}t.def=G.GAMES[t.game]
local dw,places,cr=TK.words(b[2]),TK.words(b[4]),TK.words(b[5])t.n=#dw
for i=1,t.n do
t.seats[i]=tonumber(dw[i])
local dA=string.sub(b[3],i,i)t.st[i]=dA~=""and dA or"-"t.place[i]=tonumber(places[i])t.score[i]=tonumber(cr[i])end
return t
end
G.reads={}
function G.view(n)
local r=G.reads[n]if r==nil then
r={texts={},keys={K.KEYS_A[n],K.KEYS_B[n],K.KEYS_C[n]}}G.reads[n]=r
end
local t=TK.read_parts(r.keys,r,G.unpack)if t~=nil and t.vw==nil and t.def~=nil and type(t.def.read)=="function"then
local ok,vw=pcall(t.def.read,t.pub,t)t.vw=ok and vw or false
end
return t
end
function G.left(t)if t==nil then return 0 end
return aC(0,t.left-(J()-t.got))end
function G.seat_of(t,g)if t==nil or g==nil then return nil end
for i=1,t.n do if t.seats[i]==g then return i end end
return nil
end
function G.my_seat()
local g=aD()if g==nil then return nil end
for n=1,K.COUNT do
if G.SLOTS[n]~=nil then
local t=G.view(n)
local i=G.seat_of(t,g)
local off=G.S~=nil and G.S.off[n]if off and i==nil then G.S.off[n]=nil end
if i~=nil and not off then return n,i,t end
end
end
return nil
end
function G.name_of(g)if g==nil then return"?"end
if g>=K.STANDIN then return OF.lang.fill("Stand-in @",tostring(g-K.STANDIN))end
local dB=OF.util.local_from_global(g)
local dC=dB~=nil and gNetworkPlayers[dB]or nil
return dC~=nil and dC.name or"?"end
function G.rank(rows,low,b6)
local list={}for k,r in ipairs(rows or{})do list[k]={seat=r.seat or r[1],score=r.score or r[2]or 0,k=k}end
local function dD(a,b)if a.score~=b.score then
if low then return a.score<b.score end
return a.score>b.score
end
local dE=b6~=nil and b6(a.seat,b.seat)or 0
if dE~=0 then return dE<0 end
return a.k<b.k
end
table.sort(list,dD)for k,r in ipairs(list)do
local bx=list[k-1]if bx~=nil and bx.score==r.score and(b6==nil or b6(bx.seat,r.seat)==0)then
r.place=bx.place
else
r.place=k
end
end
return list
end
function G.points(place,n,c8)if n==2 then
if c8 then return 1 end
return place==1 and 3 or 0
end
return aC(0,n-(place or n))end
local H={tables={},serial=0}G.H=H
G.refused={}G.leaves={}
local function note(list,row)list[#list+1]=row
if#list>24 then table.remove(list,1)end
end
local function ao()return OF.util.is_host()end
local function X(dF,which)
local c=0
for i=1,dF.seats do
local s=dF.seat[i]if s~=nil and(which==nil or string.find(which,s.st,1,true))then c=c+1 end
end
return c
end
G.seat_count=X
function G.host_table(n)
local bZ=H.tables[n]if bZ~=nil then return bZ end
local c=G.spot(n)
local v=G.venue_of(n)if v==nil then return nil end
local ec=OF.rng
H.made=(H.made or 0)+1
local seed=(OF.util.asks(ec,"entropy")and ec.entropy()or 1)+n*7919+H.made*104729
bZ={n=n,venue=v,seats=c~=nil and c.seats or 4,seat={},state="O",turn=0,version=0,deadline=nil,ev={n=0,kind="-",seat=0,val=0},evSerial=0,gid=0,cap=0,game=nil,rs=1,gs=nil,told={},dirty=true,serial=0,sitClock=0,stake=0,total=0,aiLvl=2,rng=OF.util.asks(ec,"new")and ec.new("ttable"..n,seed)or nil,think={}}if bZ.rng==nil then
local s=seed
bZ.rng={int=function(_,lo,hi)s=(s*48271)%2147483647
return lo+s%(hi-lo+1)end}end
H.tables[n]=bZ
return bZ
end
function G.event(cs,kind,c9,dG)cs.evSerial=(cs.evSerial+1)%10000
cs.ev={n=cs.evSerial,kind=kind,seat=c9 or 0,val=floor(dG or 0)}cs.dirty=true
end
local function U(da)da.version=(da.version+1)%100000
da.dirty=true
end
local function T(cI,ee,frames)cI.state=ee
cI.deadline=frames~=nil and(J()+frames)or nil
cI.total=frames or 0
cI.dirty=true
end
local function R(dH)return dH.game~=nil and G.GAMES[dH.game]or nil end
local function aq(dI)
local best,at=0,math.huge
for i=1,dI.seats do
local s=dI.seat[i]if s~=nil and s.st~="h"and s.sat<at then best,at=i,s.sat end
end
return best
end
local function a3(s)return s~=nil and(s.st=="p"or s.st=="a"or s.st=="h")end
local function players(dJ)
local out={}for i=1,dJ.seats do if a3(dJ.seat[i])then out[#out+1]=i end end
return out
end
G.players=players
function G.practice(dK)for i=1,dK.seats do
local s=dK.seat[i]if s~=nil and s.g>=K.STANDIN then return true end
end
return false
end
local function aR(dL)
local cf=dL~=nil and H.tables[dL.n]or nil
if cf==nil then return nil,nil end
local p=cf.venue~=nil and cf.venue.purse or nil
if p==nil or G.practice(cf)then return cf,nil end
return cf,p
end
function G.room(ef,i,kind)
local dM,p=aR(ef)
local s=dM~=nil and dM.seat[i]or nil
if s==nil then return 0 end
if p==nil then return K.PRACTICE end
if s.st=="h"or s.g>=K.STANDIN then return 0 end
local ok,v=pcall(p.room,s.g,kind or"coins")return ok and floor(tonumber(v)or 0)or 0
end
function G.take(dN,i,aE,kind)aE=floor(aE or 0)
local dO,p=aR(dN)
local s=dO~=nil and dO.seat[i]or nil
if s==nil or aE<=0 then return false end
if p==nil then return true end
if s.st=="h"or s.g>=K.STANDIN or aE>G.room(dN,i,kind)then return false end
local ok,done=pcall(p.take,s.g,aE,kind or"coins")return ok and done==true
end
function G.give(eg,i,aF,kind)aF=floor(aF or 0)
local dP,p=aR(eg)
local s=dP~=nil and dP.seat[i]or nil
if s==nil or aF<=0 or p==nil or s.g>=K.STANDIN then return false end
if s.st=="h"then
if type(p.credit)=="function"and s.pid~=nil then pcall(p.credit,s.pid,aF,kind or"coins")end
return true
end
local ok,done=pcall(p.give,s.g,aF,kind or"coins")return ok and done~=false
end
function G.pay_pot(eh,bG,cJ,kind)
local total=0
for _,v in pairs(bG)do total=total+v end
if total~=cJ then
OF.util.optional("log_to_console",nil,"Table game: a pot did not add up - nothing paid")return false
end
for i,v in pairs(bG)do G.give(eh,i,v,kind)end
return true
end
local function bz(bj,i,force)if not ao()then return false end
local s=bj.seat[i]
local ct=R(bj)if s==nil or s.st=="h"or bj.gs==nil or ct==nil or type(ct.private)~="function"then
bj.told[i]=nil
return false
end
local ok,h=pcall(ct.private,bj.gs,i)if not ok or h==nil then h=""end
h=string.sub(tostring(h),1,K.PRIV_LEN)
local key=bj.gid..":"..h
if not force and bj.told[i]==key then return false end
bj.told[i]=key
if s.g>=K.STANDIN then return false end
local db=OF.util.local_from_global(s.g)if db==nil then return false end
local data={ofp=K.PACKET_PRIV,t=bj.n,s=bj.gid%10000,v=bj.version,h=h==""and"-"or h}if db==0 then
G.hear_private(data)return true
end
return OF.util.send_to_player(db,data)end
G.tell=bz
function G.pack_a(aS,now)
local e=aS.ev
local left=aS.deadline~=nil and aC(0,aS.deadline-now)or 0
return table.concat({tostring(aS.serial),aS.game or"-",tostring(aS.rs),aS.state,tostring(aS.turn),tostring(aS.version),string.format("%.0f",min(99999,left)),string.format("%.0f.%s.%.0f.%.0f",e.n,e.kind,e.seat,aC(-999,min(9999,e.val))),tostring(aS.gid%10000),tostring(aS.cap),string.sub(aS.aux or"",1,20),tostring(aC(0,min(K.STAKE_MOST,aS.stake or 0))),string.format("%.0f",min(99999,aS.total or 0)),tostring(aS.aiLvl or 2)},";")end
function G.pack_b(cg)
local g,dQ,place,score={},{},{},{}for i=1,cg.seats do
local s=cg.seat[i]g[i]=s~=nil and s.g or nil
dQ[i]=s~=nil and s.st or"-"place[i]=s~=nil and s.place or nil
score[i]=s~=nil and s.score~=nil and aC(-999,min(9999,floor(s.score)))or nil
end
return table.concat({tostring(cg.serial),a2(g,cg.seats),table.concat(dQ),a2(place,cg.seats),a2(score,cg.seats)},";")end
function G.pack_c(cK)
local cS=R(cK)
local bH=""if cK.gs~=nil and cS~=nil then
local ok,s=pcall(cS.public,cK.gs)bH=ok and type(s)=="string"and s or""if#bH>K.PUBLIC_MAX then
OF.util.optional("log_to_console",nil,"Table game: a public state was too long and was cut")bH=string.sub(bH,1,K.PUBLIC_MAX)end
end
return tostring(cK.serial)..";"..bH
end
local function aL(bI)H.serial=(H.serial+1)%100000
bI.serial=H.serial
local now=J()
OF.util.publish(K.KEYS_B[bI.n],G.pack_b(bI))
OF.util.publish(K.KEYS_C[bI.n],G.pack_c(bI))
OF.util.publish(K.KEYS_A[bI.n],G.pack_a(bI,now))bI.dirty=false
end
G.publish=aL
local function ax(n)
OF.util.publish(K.KEYS_A[n],nil)
OF.util.publish(K.KEYS_B[n],nil)
OF.util.publish(K.KEYS_C[n],nil)end
local function finish(ay)
local cu=R(ay)
local ok,rows=pcall(cu.result,ay.gs)if not ok or type(rows)~="table"then rows={}end
local ad=G.rank(rows,cu.lowWins,cu.tie)
local bA=#ad
local a4=bA>=2 and ad[1].place==ad[bA].place
for i=1,ay.seats do
local s=ay.seat[i]if s~=nil then s.place,s.score=nil,nil end
end
for _,r in ipairs(ad)do
local s=ay.seat[r.seat]if s~=nil then
s.place,s.score=r.place,r.score
s.points=G.points(r.place,bA,a4)end
end
ay.result=ad
local br=0
for _,v in pairs(ay.friendly or{})do br=br+v end
if br>0 then
local bk,aG={},{}if a4 then
for i,v in pairs(ay.friendly)do bk[i]=v end
else
for _,r in ipairs(ad)do if r.place==1 then aG[#aG+1]=r.seat end end
local each=floor(br/aC(1,#aG))for k,i in ipairs(aG)do bk[i]=each+(k==1 and(br-each*#aG)or 0)end
end
G.pay_pot(ay.gs,bk,br,"coins")end
ay.friendly=nil
ay.aux=a4 and"draw"or("win"..tostring(ad[1]~=nil and ad[1].seat or 0))ay.turn=0
U(ay)T(ay,"G",K.GAME_END)G.event(ay,"G",ad[1]~=nil and ad[1].seat or 0,a4 and 1 or 0)if type(G.on_result)=="function"then pcall(G.on_result,ay,ad,a4)end
if type(ay.venue.on_result)=="function"then
local ok,dR=pcall(ay.venue.on_result,ay,ad,a4)if not ok then OF.util.optional("log_to_console",nil,"Table venue error: "..tostring(dR))end
end
end
local function aj(a8)
local gs,dS=a8.gs,R(a8)if gs.over then return finish(a8)end
if gs.roundOver then
T(a8,"E",gs.wait or K.ROUND_END)a8.turn=0
U(a8)return
end
a8.turn=gs.turn or 0
local s=a8.seat[a8.turn]
local frames=gs.clock or G.turn_clock(dS,a8.rs)if gs.clock~=nil and G.clockScale~=nil then frames=aC(30,floor(frames*G.clockScale))end
if s~=nil and(s.st=="a"or s.st=="h")then frames=min(frames,K.AWAY_TURN)end
T(a8,"T",frames)U(a8)end
local function ah(ch,kind,i)
local ev=ch.gs.ev
ch.gs.ev=nil
if type(ev)=="table"and type(ev[1])=="string"then
G.event(ch,string.sub(ev[1],1,1),ev[2]or 0,ev[3]or 0)elseif kind~=nil then
G.event(ch,kind,i,ch.gs.evVal or 0)end
ch.gs.evVal=nil
end
local function ai(bo,i,dT,x,y,auto)
local dU=R(bo)
local ok,b7,why=pcall(dU.host_ask,bo.gs,i,dT,x,y)if not ok then
OF.util.optional("log_to_console",nil,"Table game error: "..tostring(b7))return false,"error"end
if not b7 then return false,why or"illegal"end
ah(bo,"m",i)if(bo.gs.resolve or 0)>0 then
T(bo,"R",bo.gs.resolve)bo.gs.resolve=0
bo.turn=0
U(bo)else
aj(bo)end
return true
end
G.apply_move=ai
K.AI_LEVELS={"Easy","Normal","Hard"}
local function aH(dc,i,cv)
local lvl=dc.aiLvl or 2
local fn=cv.host_standin
if lvl<=1 and type(cv.host_auto)=="function"and dc.rng:int(1,3)==1 then fn=cv.host_auto end
return pcall(fn,dc.gs,i,lvl)end
local function a5(cL,i,ci)
local cw=R(cL)
local ok,b8,x,y
if ci and type(cw.host_standin)=="function"then
ok,b8,x,y=aH(cL,i,cw)else
ok,b8,x,y=pcall(cw.host_auto,cL.gs,i)end
if not ok or b8==nil then return false end
return ai(cL,i,b8,x,y,true)end
local function start(tb)
local a6=R(tb)if a6==nil then return false end
local aW={}for i=1,tb.seats do
local s=tb.seat[i]if s~=nil and s.st=="r"then aW[#aW+1]=i end
end
table.sort(aW,function(a,b)return tb.seat[a].sat<tb.seat[b].sat end)
local most=a6.seats[2]or a6.seats[1]
local chosen={}for k=1,min(#aW,most)do chosen[aW[k]]=true end
local order={}for i=1,tb.seats do
local s=tb.seat[i]if s~=nil then
if chosen[i]then
s.st="p"order[#order+1]=i
else
s.st="w"end
s.timeouts,s.place,s.score,s.awayAt=0,nil,nil,nil
end
end
if#order<(a6.seats[1]or 1)then return false end
tb.friendly=nil
if(tb.stake or 0)>0 and a6.family=="board"then
local b9={n=tb.n}
local b_,kept={},{}for _,i in ipairs(order)do
if G.take(b9,i,tb.stake,"coins")then b_[i]=tb.stake kept[#kept+1]=i
else tb.seat[i].st="w"end
end
if#kept<(a6.seats[1]or 1)then
for i,v in pairs(b_)do G.give(b9,i,v,"coins")end
for _,i in ipairs(kept)do tb.seat[i].st="r"end
return false
end
order,tb.friendly=kept,b_
end
local first=nil
if tb.lastStarter~=nil and tb.lastSet==table.concat(order,",")then
for k,i in ipairs(order)do if i==tb.lastStarter then first=k%#order+1 end end
end
if first==nil then first=tb.rng:int(1,#order)end
local bl={}for k=1,#order do bl[k]=order[(first+k-2)%#order+1]end
tb.lastStarter,tb.lastSet=bl[1],table.concat(order,",")tb.gid=tb.gid+1
tb.told={}tb.result=nil
tb.aux=""tb.gs={turn=bl[1],order=bl,n=tb.n}
local ok,dV=pcall(a6.host_new,tb.gs,tb.rs,bl,tb.rng)if not ok then
OF.util.optional("log_to_console",nil,"Table game error: "..tostring(dV))tb.gs=nil
return false
end
U(tb)tb.turn=0
T(tb,"S",a6.setup or K.SETUP)G.event(tb,"S",bl[1],#bl)return true
end
G.start=start
local function aa(cx)return cx.gs~=nil and(cx.state=="S"or cx.state=="T"or cx.state=="R"or cx.state=="E")end
G.game_running=aa
local function leave(ag,i,dW)
local s=ag.seat[i]if s==nil then return end
note(G.leaves,{n=ag.n,g=s.g,why=dW,at=J(),st=s.st})
local az=a3(s)and aa(ag)
local cy=R(ag)if az and type(cy.host_leave)=="function"then
local ok,dX=pcall(cy.host_leave,ag.gs,i,"gone")if not ok then OF.util.optional("log_to_console",nil,"Table game error: "..tostring(dX))end
end
ag.seat[i]=nil
ag.told[i]=nil
ag.think[i]=nil
G.event(ag,"u",i,az and 1 or 0)if az then
ah(ag,nil)if#players(ag)<(cy.seats[1]or 1)then ag.gs.over=true end
if ag.gs.over then
finish(ag)elseif ag.state=="T"and(ag.gs.resolve or 0)>0 then
T(ag,"R",ag.gs.resolve)ag.gs.resolve=0
ag.turn=0
U(ag)elseif ag.state=="T"and(ag.turn==i or ag.gs.roundOver or(ag.gs.turn or 0)~=ag.turn)then
aj(ag)else
U(ag)end
end
ag.cap=aq(ag)ag.dirty=true
end
G.leave=leave
local function aT(cz,i)
local s=cz.seat[i]if s==nil or s.g>=K.STANDIN then return false end
if cz.venue==nil or cz.venue.group~="MODE"then return false end
local dY=OF.util.local_from_global(s.g)
local g=s.g
leave(cz,i,"away")if cz.byeTable then return true end
if dY==nil then return true end
if OF.util.asks(OF.notify,"send_to")then
OF.notify.send_to(g,"You were away - out of this round until the next one","info",6)end
if OF.util.asks(OF.groups,"leave")then OF.groups.leave(dY,"afk")end
return true
end
G.away_out=aT
local function dd(aI,i)
local s=aI.seat[i]if s==nil or s.st=="h"then return end
local b0=aI.venue.hold or 0
if aI.stoodNo~=nil and aI.stoodNo[s.g]then b0=0 end
if b0>0 and s.pid~=nil and s.g<K.STANDIN then
s.held={st=s.st,untilS=bb()+b0}aI.heldNext=min(aI.heldNext or s.held.untilS,s.held.untilS)s.st="h"aI.told[i]=nil
G.event(aI,"h",i,0)note(G.leaves,{n=aI.n,g=s.g,why="held",at=J()})if aI.state=="T"and aI.turn==i then aI.deadline=min(aI.deadline or 0,J()+K.AWAY_TURN)end
aI.cap=aq(aI)U(aI)return
end
leave(aI,i,"gone")end
function G.host_drop(g,n)if not OF.util.is_host()then return false end
local cj=G.H.tables[floor(tonumber(n)or 0)]if cj==nil or cj.venue==nil or cj.venue.key~="palace"then return false end
for i=1,cj.seats do
local s=cj.seat[i]if s~=nil and s.g==g and s.g<K.STANDIN then
if s.st=="h"and s.held~=nil then s.st=s.held.st end
leave(cj,i,"gone")return true
end
end
return false
end
local function bn(a9,i,dZ)
local s=a9.seat[i]
local ei=gNetworkPlayers[dZ]s.g=ei.globalIndex
local was=s.held~=nil and s.held.st or"w"if was=="p"or was=="a"then
s.st=aa(a9)and"p"or"w"else
s.st=(was=="r")and"w"or was
end
if s.st=="h"then s.st="w"end
s.held=nil
s.timeouts=0
a9.told[i]=nil
G.event(a9,"b",i,0)note(G.leaves,{n=a9.n,g=s.g,why="back",at=J()})a9.cap=aq(a9)U(a9)bz(a9,i,true)if type(a9.venue.on_back)=="function"then pcall(a9.venue.on_back,a9,i,dZ)end
end
local aX={sit=true,stand=true,ready=true,game=true,rs=true,stake=true,fill=true}
local function av(g)for n,d_ in pairs(H.tables)do
for i=1,d_.seats do
local s=d_.seat[i]if s~=nil and s.g==g and s.st~="h"then return n,i end
end
end
return nil
end
function G.host_ask(g,n,ver,al,x,y)
local N=G.host_table(n)if N==nil or g==nil or type(al)~="string"then return false,"table"end
local li=g<K.STANDIN and OF.util.local_from_global(g)or nil
if g<K.STANDIN and(li==nil or(al~="stand"and not G.inside(n,li)))then return false,"outside"end
if N.venue.managed and aX[al]then return false,"managed"end
if al=="sit"then
if av(g)~=nil then return false,"seated"end
if N.stoodNo~=nil then N.stoodNo[g]=nil end
local cA=li~=nil and OF.util.player_id(li)or nil
for k=1,N.seats do
local o=N.seat[k]if o~=nil and o.st=="h"and cA~=nil and o.pid==cA then
bn(N,k,li)return true
end
end
local i=floor(tonumber(x)or 0)if i<1 or i>N.seats or N.seat[i]~=nil then
i=nil
for k=1,N.seats do if N.seat[k]==nil then i=k break end end
end
if i==nil and g<K.STANDIN and not aa(N)then
for k=N.seats,1,-1 do
local o=N.seat[k]if i==nil and o~=nil and o.g>=K.STANDIN then
leave(N,k,"stand")if N.seat[k]==nil then i=k end
end
end
end
if i==nil then return false,"full"end
N.sitClock=N.sitClock+1
N.seat[i]={g=g,pid=cA,st=aa(N)and"n"or"w",sat=N.sitClock,timeouts=0}if N.state=="O"then
T(N,"M",nil)if N.game==nil then
local list=G.games_for(N.venue.key)N.game=list[1]~=nil and list[1].key or nil
N.rs=1
end
end
N.cap=aq(N)G.event(N,"s",i,0)U(N)return true
end
local i=nil
for k=1,N.seats do
local s=N.seat[k]if s~=nil and s.g==g and(s.st~="h"or al=="stand")then i=k end
end
if i==nil then return false,"seat"end
local s=N.seat[i]if s.st=="a"then
s.st,s.timeouts,s.awayAt="p",0,nil
U(N)end
if al=="stand"then
leave(N,i,"stand")return true
end
if al=="here"then return true end
if al=="hand"then
bz(N,i,true)return true
end
if al=="ready"and x~=nil then
if N.state~="M"or(s.st~="w"and s.st~="r")then return false,"phase"end
local want=(tonumber(x)or 0)~=0 and"r"or"w"if s.st~=want then
s.st=want
N.countFrom=nil
U(N)end
return true
end
if al=="fill"then
if N.state~="M"or N.cap~=i then return false,"captain"end
if(tonumber(x)or 1)<0 then
N.noAuto=N.game
for k=1,N.seats do
local o=N.seat[k]if o~=nil and o.g>=K.STANDIN then leave(N,k,"stand")end
end
N.countFrom=nil
U(N)return true
end
local cB=R(N)
local most=min(N.seats,cB~=nil and(cB.seats[2]or cB.seats[1])or N.seats)
local have=X(N)if have>=most or G.fill(N.n,have+1)<1 then return false,"full"end
N.countFrom=nil
U(N)return true
end
local bJ=N.state=="T"and N.gs~=nil and(R(N)or{}).loose==true
if ver~=N.version and not bJ then return false,"version"end
if al=="ready"then
if N.state~="M"or(s.st~="w"and s.st~="r")then return false,"phase"end
s.st=s.st=="r"and"w"or"r"N.countFrom=nil
U(N)return true
end
if al=="ailvl"then
if N.state~="M"or N.cap~=i then return false,"captain"end
N.aiLvl=(floor(N.aiLvl or 2)%#K.AI_LEVELS)+1
U(N)return true
end
if al=="stake"then
local cT=R(N)if N.state~="M"or N.cap~=i then return false,"captain"end
if cT==nil or cT.family~="board"or N.venue.purse==nil then return false,"stake"end
N.stake=(floor(N.stake or 0)+floor(tonumber(x)or 1))%(K.STAKE_MOST+1)for k=1,N.seats do
local o=N.seat[k]if o~=nil and o.st=="r"and o.g<K.STANDIN then o.st="w"end
end
N.countFrom=nil
U(N)return true
end
if al=="game"or al=="rs"then
if N.state~="M"or N.cap~=i then return false,"captain"end
local list=G.games_for(N.venue.key)if al=="game"then
local at=1
for k,d in ipairs(list)do if d.key==N.game then at=k end end
local d=list[(at-1+floor(tonumber(x)or 1))%aC(1,#list)+1]if d==nil then return false,"game"end
N.game,N.rs=d.key,1
if d.family~="board"then N.stake=0 end
else
local ca=R(N)if ca==nil then return false,"game"end
local step=floor(tonumber(x)or 1)>=0 and 1 or-1
local cC=X(N,"wr")for _=1,#ca.rulesets do
N.rs=(N.rs-1+step)%#ca.rulesets+1
if(ca.rulesets[N.rs].least or 0)<=cC then break end
end
end
for k=1,N.seats do
local o=N.seat[k]if o~=nil and o.st=="r"and o.g<K.STANDIN then o.st="w"end
end
N.countFrom=nil
U(N)return true
end
if N.state~="T"or N.gs==nil then return false,"phase"end
if s.st~="p"then return false,"seat"end
local d0=R(N)if not(d0.simultaneous or N.gs.simul)and N.turn~=i then return false,"turn"end
s.timeouts=0
return ai(N,i,string.sub(al,1,K.ASK_LEN),x,y,false)end
function G.release_stood(n,g)
local bK=G.host_table(n)if bK==nil or g==nil or g>=K.STANDIN then return 0 end
local d1=OF.util.local_from_global(g)
local cU=d1~=nil and OF.util.player_id(d1)or nil
bK.stoodNo=bK.stoodNo or{}bK.stoodNo[g]=true
local ba=0
for k=1,bK.seats do
local s=bK.seat[k]if s~=nil and(s.g==g or(s.st=="h"and cU~=nil and s.pid==cU))then
if s.st=="h"and s.held~=nil then s.st=s.held.st end
leave(bK,k,"stand")ba=ba+1
end
end
if ba>0 then U(bK)end
return ba
end
local function refused(cM,i,why)note(G.refused,{n=cM~=nil and cM.n or 0,seat=i or 0,why=why,at=J()})if cM~=nil then cM.dirty=true end
end
OF.packet_kind(K.PACKET_ASK,{fields={g="gi",t="int",v="int",a="str",x="int?",y="int?"}},function(data)if not OF.util.is_host()then return end
local _,aJ=OF.util.asked_by(data)if aJ==nil or aJ~=data.g or data.t<1 or data.t>K.COUNT or#data.a>K.ASK_LEN then return end
local ok,why=G.host_ask(aJ,data.t,data.v,data.a,data.x,data.y)if not ok then
refused(H.tables[data.t],nil,why)if data.a=="stand"then
local de=OF.util.local_from_global(aJ)if de~=nil and de>0 then
OF.util.send_to_player(de,{ofp=K.PACKET_NO,t=data.t,a="stand",w=tostring(why or"")})
local v=G.venue_of(data.t)if v~=nil and not v.managed then G.release_stood(data.t,aJ)end
end
end
end
end)
function G.stood_here(n)if n==nil or G.S==nil then return end
G.S.off[n]=true
G.S.standAsked=nil
end
OF.packet_kind(K.PACKET_NO,{fields={t="int",a="str",w="str?"}},function(data)if not OF.util.from_host(data)or data.t<1 or data.t>K.COUNT then return end
local v=G.venue_of(data.t)if data.a=="stand"and v~=nil and not v.managed then G.stood_here(data.t)end
end)G.lastAsk=nil
function G.ask(n,bL,x,y)
local g=aD()if g==nil then return false end
local t=G.view(n)
local ver=t~=nil and t.version or 0
G.lastAsk={n=n,act=bL,v=ver,at=J()}if bL=="sit"and G.S~=nil then G.S.off[n]=nil end
if OF.util.is_host()then
local ok,why=G.host_ask(g,n,ver,bL,x,y)if not ok then refused(H.tables[n],nil,why)end
if not ok and bL=="stand"then
local v=G.venue_of(n)if v~=nil and not v.managed then G.stood_here(n)end
end
return ok
end
return OF.util.send_to_host({ofp=K.PACKET_ASK,g=g,t=n,v=ver,a=bL,x=x,y=y})end
G.priv={}
function G.hear_private(data)G.priv[data.t]={gid=data.s,v=data.v,h=data.h=="-"and""or data.h,at=J()}end
OF.packet_kind(K.PACKET_PRIV,{fields={t="int",s="int",v="int",h="str"}},function(data)if not OF.util.from_host(data)then return end
if data.t<1 or data.t>K.COUNT then return end
G.hear_private(data)end)
function G.my_private(n,t)
local p=G.priv[n]t=t or G.view(n)if p==nil or t==nil or p.gid~=t.gid%10000 then return""end
return p.h
end
function G.fill(n,count)if not ao()then return 0 end
local bB=G.host_table(n)if bB==nil then return 0 end
local made=0
for i=1,bB.seats do
if X(bB)>=(count or bB.seats)then break end
if bB.seat[i]==nil then
if G.host_ask(K.STANDIN+i,n,bB.version,"sit",i)and bB.seat[i]~=nil then
made=made+1
if bB.seat[i].st=="w"then bB.seat[i].st="r"end
end
end
end
return made
end
function G.close(n)if not ao()then return false end
H.tables[n]=nil
ax(n)return true
end
function G.deal(n,game,ej,aM)if not ao()then return false end
local v=G.venue_of(n)
local cb=G.GAMES[game or""]if v==nil or not v.managed or cb==nil or type(aM)~="table"then return false end
G.close(n)G.spotCache[n]=nil
local aY=G.host_table(n)if aY==nil or#aM>aY.seats or#aM<(cb.seats[1]or 1)then
H.tables[n]=nil
return false
end
aY.game,aY.rs,aY.stake=cb.key,aC(1,min(#cb.rulesets,floor(ej or 1))),0
for i,g in ipairs(aM)do
local d2=g<K.STANDIN and OF.util.local_from_global(g)or nil
aY.sitClock=aY.sitClock+1
aY.seat[i]={g=g,pid=d2~=nil and OF.util.player_id(d2)or nil,st="r",sat=aY.sitClock,timeouts=0}end
aY.cap=aq(aY)T(aY,"M",nil)if not start(aY)then
G.close(n)return false
end
aL(aY)return true
end
function G.end_now(n)
local cD=ao()and H.tables[n]or nil
if cD==nil or not aa(cD)then return false end
cD.gs.over=true
finish(cD)aL(cD)return true
end
local function bC(aA,now)
local cV=R(aA)if cV~=nil and aa(aA)and type(aA.venue.allows)=="function"and not aA.venue.allows(cV)then
for i=1,aA.seats do
local s=aA.seat[i]if s~=nil and a3(s)then leave(aA,i,"closed")end
end
end
aA.heldNext=nil
local t=bb()for i=1,aA.seats do
local s=aA.seat[i]if s~=nil and s.g<K.STANDIN then
if s.st=="h"then
if t>=s.held.untilS then
s.st=s.held.st
leave(aA,i,"gone")else
aA.heldNext=min(aA.heldNext or s.held.untilS,s.held.untilS)end
else
local d3=OF.util.local_from_global(s.g)if d3==nil or not G.inside(aA.n,d3)then dd(aA,i)end
end
end
end
for cN=0,(MAX_PLAYERS or 16)-1 do
local df=gNetworkPlayers[cN]if df~=nil and df.connected and av(df.globalIndex)==nil then
local cc=nil
for i=1,aA.seats do
local s=aA.seat[i]if s~=nil and s.st=="h"then
cc=cc or OF.util.player_id(cN)if cc~=nil and s.pid==cc and G.inside(aA.n,cN)then bn(aA,i,cN)break end
end
end
end
end
end
local function bM(P,now)
local bN=R(P)if bN==nil or(type(P.venue.allows)=="function"and not P.venue.allows(bN))then
local list=G.games_for(P.venue.key)
local first=list[1]if first==nil then return end
P.game,P.rs,P.stake=first.key,1,0
U(P)bN=first
end
local aK=X(P,"wr")
local row=bN.rulesets[P.rs]if row~=nil and(row.least or 0)>aK and P.rs~=1 then
P.rs=1
for k=1,P.seats do
local o=P.seat[k]if o~=nil and o.st=="r"and o.g<K.STANDIN then o.st="w"end
end
P.countFrom=nil
U(P)end
local need=bN.seats[1]or 1
if not P.venue.managed then
local aZ=0
for k=1,P.seats do
local o=P.seat[k]if o~=nil and o.g<K.STANDIN and(o.st=="w"or o.st=="r")then aZ=aZ+1 end
end
if aZ>=need then
P.aloneAt=nil
for k=1,P.seats do
local o=P.seat[k]if o~=nil and o.auto then leave(P,k,"stand")P.countFrom=nil end
end
aK=X(P,"wr")elseif aZ>=1 and aK<need and P.noAuto~=P.game then
P.aloneAt=P.aloneAt or now
if now-P.aloneAt>=K.AUTO_WAIT then
local before={}for k=1,P.seats do before[k]=P.seat[k]~=nil end
if G.fill(P.n,need)>0 then
for k=1,P.seats do if not before[k]and P.seat[k]~=nil then P.seat[k].auto=true end end
P.countFrom=nil
U(P)aK=X(P,"wr")end
end
else
P.aloneAt=nil
end
end
local bD=X(P,"r")if bD>=need and bD==aK then
if P.countFrom==nil or P.countAll~=true then P.countFrom,P.countAll=now,true end
P.aux="go"if now-P.countFrom>=K.ALL_READY then P.countFrom=nil return start(P)end
elseif bD>=need then
if P.countFrom==nil or P.countAll then P.countFrom,P.countAll=now,false end
P.aux=tostring(aC(0,K.COUNTDOWN-(now-P.countFrom)))if now-P.countFrom>=K.COUNTDOWN then P.countFrom=nil return start(P)end
else
if P.countFrom~=nil or P.aux~=""then P.dirty=true end
P.countFrom,P.aux=nil,""end
if P.countFrom~=nil and(now-P.countFrom)%30==0 then P.dirty=true end
end
local function bE(aw,now,bO)for i=1,aw.seats do
local s=aw.seat[i]if s~=nil and s.g>=K.STANDIN and s.st=="p"and type(bO.host_standin)=="function"then
local th=aw.think[i]
local key=bO.loose and 0 or aw.version
if th==nil or th.key~=key then
aw.think[i]={key=key,at=now+K.STANDIN_THINK+aw.rng:int(0,30)}elseif now>=th.at then
th.at=math.huge
if bO.loose then aw.think[i]=nil end
local ok,cW,x,y=aH(aw,i,bO)if ok and cW~=nil then ai(aw,i,cW,x,y,true)return end
end
end
end
if aw.deadline~=nil and now>=aw.deadline then
aw.gs.missed=nil
local ok,cX,x,y=pcall(bO.host_auto,aw.gs,0)
local bP=aw.gs.missed
aw.gs.missed=nil
local a_={}for b1 in pairs(type(bP)=="table"and bP or{})do
local o=aw.seat[b1]if o~=nil and o.st=="p"and o.g<K.STANDIN then
o.timeouts=(o.timeouts or 0)+1
if o.timeouts>=K.AWAY_AFTER then
o.st,o.awayAt="a",now
G.event(aw,"a",b1,0)a_[#a_+1]=b1
end
end
end
if not ok or cX==nil or not ai(aw,0,cX,x,y,true)then aj(aw)end
table.sort(a_)for _,dg in ipairs(a_)do aT(aw,dg)end
end
end
local function bQ(aB,now)
local b2=R(aB)if b2~=nil and(b2.simultaneous or aB.gs.simul)and aB.turn==0 then return bE(aB,now,b2)end
local i=aB.turn
local s=aB.seat[i]if s==nil then
aB.gs.over=true
return finish(aB)end
if s.g>=K.STANDIN and s.st=="p"then
local cO=aB.think[i]
local key=aB.version
if cO==nil or cO.key~=key then
aB.think[i]={key=key,at=now+K.STANDIN_THINK+aB.rng:int(0,30)}elseif now>=cO.at then
cO.at=math.huge
a5(aB,i,true)return
end
end
if aB.deadline~=nil and now>=aB.deadline then
local cE=false
if s.st=="p"and s.g<K.STANDIN then
s.timeouts=(s.timeouts or 0)+1
if s.timeouts>=K.AWAY_AFTER then
s.st,s.awayAt="a",now
G.event(aB,"a",i,0)cE=true
end
end
if not a5(aB,i)then
aj(aB)end
if cE then aT(aB,i)end
end
end
function G.host_update()if not ao()then return end
local now=J()
local t=bb()for n,O in pairs(H.tables)do
local d4=now%10==n%10 or t-(O.passS or-1e9)>=K.PASS_S
or(O.heldNext~=nil and t>=O.heldNext)if d4 then
O.passS=t
bC(O,now)end
if X(O)==0 then
H.tables[n]=nil
ax(n)else
local real=false
for i=1,O.seats do
local s=O.seat[i]if s~=nil and s.g<K.STANDIN then real=true end
end
if not real and not O.venue.managed then
for i=1,O.seats do if O.seat[i]~=nil then leave(O,i,"alone")end end
H.tables[n]=nil
ax(n)else
local st=O.state
if st=="M"then
if not O.venue.managed then bM(O,now)end
elseif st=="S"and now>=(O.deadline or 0)then
aj(O)elseif st=="T"then
bQ(O,now)elseif st=="R"and now>=(O.deadline or 0)then
local cY=R(O)if type(cY.host_resolve)=="function"then
local ok,d5=pcall(cY.host_resolve,O.gs)if not ok then
OF.util.optional("log_to_console",nil,"Table game error: "..tostring(d5))O.gs.over=true
end
ah(O,nil)end
if(O.gs.resolve or 0)>0 and not O.gs.over then
T(O,"R",O.gs.resolve)O.gs.resolve=0
U(O)else
O.gs.resolve=0
aj(O)end
elseif st=="E"and now>=(O.deadline or 0)then
local cZ=R(O)O.gs.roundOver=false
if type(cZ.host_round)=="function"then
local ok,d6=pcall(cZ.host_round,O.gs,O.rng)if not ok then
OF.util.optional("log_to_console",nil,"Table game error: "..tostring(d6))O.gs.over=true
end
end
G.event(O,"E",0,O.gs.round or 0)if O.gs.over then
finish(O)elseif(O.gs.resolve or 0)>0 then
T(O,"R",O.gs.resolve)O.gs.resolve=0
O.turn=0
U(O)else
aj(O)end
ah(O,nil)elseif st=="G"and now>=(O.deadline or 0)and not O.venue.managed then
for i=1,O.seats do
local s=O.seat[i]if s~=nil and s.st~="h"then s.st=s.g>=K.STANDIN and"r"or"w"end
if s~=nil then s.place,s.score=nil,nil end
end
O.gs,O.turn,O.aux=nil,0,""T(O,"M",nil)U(O)end
for i=1,O.seats do
local s=O.seat[i]if s~=nil and s.st=="a"and s.awayAt~=nil and(O.venue.awayStand or K.AWAY_STAND)>0
and now-s.awayAt>(O.venue.awayStand or K.AWAY_STAND)then
leave(O,i,"away")end
end
if O.gs~=nil then for i=1,O.seats do bz(O,i)end end
if O.dirty then aL(O)end
end
end
end
end
local S={seated=nil,standAsked=nil,sel={},protected=false,hold=0,stick=false,seen={},evAt={},sheet=false,cam=nil,off={}}G.S=S
G.ACT_SIT=TK.sit_action(true,"tabletop","Table game")G.ACT_SIT_ROUND=TK.sit_action(false,"tabletop_round","Table game")
function G.is_sit_action(cF)return cF~=nil and(cF==G.ACT_SIT or cF==G.ACT_SIT_ROUND)end
function G.protect(on)if on==S.protected then return end
S.protected=on
local C=OF.cabinet
if on and OF.util.asks(C,"hold")then
pcall(C.hold,0,"tabletop")elseif not on and OF.util.asks(C,"release")then
pcall(C.release,0,"tabletop")end
end
G.hereAt,G.hereList=-1,{}
function G.here()
local now=J()if G.hereAt==now then return G.hereList end
G.hereAt=now
local list=G.hereList
for k=#list,1,-1 do list[k]=nil end
for n=1,K.COUNT do
if G.SLOTS[n]~=nil and G.inside(n,0)then list[#list+1]=n end
end
return list
end
K.REACH=240
function G.seat_in_reach(m)if m==nil or G.ACT_SIT==nil then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0x2000)then return nil end
if m.heldObj~=nil then return nil end
if OF.util.asks(OF.cabinet,"at")and OF.cabinet.at(0)then return nil end
if OF.forge~=nil and OF.forge.open==true then return nil end
local cd,ce,d7=nil,nil,K.REACH*K.REACH
for _,n in ipairs(G.here())do
local c=G.spot(n)
local v=G.venue_of(n)if c~=nil and not(v~=nil and v.managed)and aO(m.pos.y-c.y)<150 then
local t=G.view(n)for i=1,c.seats do
if t==nil or t.seats[i]==nil then
local s=G.seat_spot(n,i)
local d=(m.pos.x-s.x)^2+(m.pos.z-s.z)^2
if d<d7 then cd,ce,d7=n,i,d end
end
end
end
end
return cd,ce
end
function G.use_label(m)if S.seated~=nil then return nil end
local M=OF.ttmenu
if OF.util.asks(M,"use_label")then
local l=M.use_label(m)if l~=nil then return l end
end
local n,i=G.seat_in_reach(m)if n==nil then return nil end
local s=G.seat_spot(n,i)
local t=G.view(n)
local c_=t~=nil and t.def or nil
return{x=s.x,y=s.y,z=s.z,word=c_~=nil and OF.lang.fill("Sit: @",c_.name)or"Sit down"}end
local function ab(c,bit)return OF.util.has_flag(c.buttonPressed or 0,bit)end
G.pressed=ab
K.ASK_LOCK=12
K.LEAVE_HOLD=30
function G.clear_felt(m)if m==nil or m.pos==nil then return false end
for _,n in ipairs(G.here())do
local v=G.venue_of(n)
local c=G.spot(n)
local t=G.view(n)if v~=nil and v.managed and c~=nil and t~=nil and t.gid>0 then
local r=TK.ring_radius(c.seats or 6,K.SEAT_ARC,K.SEAT_LEAST)+70
local dx,dz=m.pos.x-c.x,m.pos.z-c.z
local d=math.sqrt(dx*dx+dz*dz)if d<r and m.pos.y<c.y+400 then
if d<1 then dx,dz,d=0,1,1 end
local k=(r+90)/d
m.pos.x,m.pos.z=c.x+dx*k,c.z+dz*k
local dh=OF.util.optional("find_floor_height",nil,m.pos.x,m.pos.y+100,m.pos.z)if type(dh)=="number"and dh>-20000 then m.pos.y=dh end
m.vel.x,m.vel.z,m.forwardVel=0,0,0
return true
end
end
end
return false
end
function G.mario_frame(m)if m==nil or m.playerIndex~=0 or m.controller==nil then return end
if S.seated==nil and#G.here()==0 then return end
local c=m.controller
local aU=Y_BUTTON or 0x0080
local n,i,t=G.my_seat()
local vn=n~=nil and G.venue_of(n)or nil
local aN=vn~=nil and vn.managed==true
if n==nil then
if S.seated~=nil then
S.seated=nil
if G.is_sit_action(m.action)then
if OF.util.asks(OF.cabinet,"let")then
OF.cabinet.let(set_mario_action,m,ACT_IDLE,0)else
set_mario_action(m,ACT_IDLE,0)end
end
G.protect(false)if S.cam~=nil then S.cam:release()end
end
S.standAsked=nil
local M=OF.ttmenu
if OF.util.asks(M,"browse_frame")and M.browse_frame(m,c)then return end
G.clear_felt(m)
local wn=G.watching()if S.watch~=nil and wn==nil then G.watch_step(1)wn=G.watching()end
if wn~=nil then
local d8=c.stickX or 0
if aO(d8)>45 then
if not S.stick then G.watch_step(d8>0 and 1 or-1)end
S.stick=true
else
S.stick=false
end
if ab(c,aU)or ab(c,B_BUTTON or 0x4000)then
S.watch=nil
if S.cam~=nil then S.cam:release()end
else
if OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
OF.input.freeze(m)end
return
end
if ab(c,aU)and#G.watch_list()>0 and not(OF.util.asks(OF.input,"blocked")and OF.input.blocked())and G.seat_in_reach(m)==nil then
if OF.util.asks(OF.input,"take")then OF.input.take(m,aU)end
G.watch_step(1)return
end
if ab(c,aU)and not(OF.util.asks(OF.input,"blocked")and OF.input.blocked())then
local tn,ti=G.seat_in_reach(m)if tn~=nil then
if OF.util.asks(OF.input,"take")then OF.input.take(m,aU)end
G.ask(tn,"sit",ti)end
end
return
end
if S.seated~=n then
S.seated=n
S.sel[n]={}S.hold=0
S.sheet=false
S.zoom=false
S.watch=nil
G.protect(not aN)if t.gid>0 and G.my_private(n,t)==""then G.ask(n,"hand")end
end
local b3=G.seat_spot(n,i)if b3==nil then return end
local running=t.state=="S"or t.state=="T"or t.state=="R"or t.state=="E"
local mine=t.st[i]
local bR=OF.util.asks(OF.cabinet,"moderated")and OF.cabinet.moderated(0)
local cP=OF.util.has_flag(c.buttonDown or 0,B_BUTTON or 0x4000)if mine=="a"and(c.buttonPressed or 0)~=0 and S.backAsked~=t.version then
S.backAsked=t.version
G.ask(n,"here")end
local bS=t.state=="M"and not S.zoom and ab(c,B_BUTTON or 0x4000)if not aN and(bR or bS or(ab(c,aU)and not(running and(mine=="p"or mine=="a"))))then
if OF.util.asks(OF.input,"take")then OF.input.take(m,aU)end
if bS and OF.util.asks(OF.input,"take")then OF.input.take(m,B_BUTTON or 0x4000)end
if S.standAsked==nil then G.ask_stand(n,t)end
end
if cP and not aN then S.hold=S.hold+1 else S.hold=0 end
if S.hold==K.LEAVE_HOLD and S.standAsked==nil then G.ask_stand(n,t)end
if G.stand_retry(n,t)then return end
local dx,dy=0,0
local sx,sy=c.stickX or 0,c.stickY or 0
if aO(sx)>45 or aO(sy)>45 then
if not S.stick then
if aO(sx)>=aO(sy)then dx=sx>0 and 1 or-1 else dy=sy>0 and 1 or-1 end
end
S.stick=true
else
S.stick=false
end
if ab(c,X_BUTTON or 0x0040)then S.sheet=not S.sheet end
if ab(c,R_TRIG or 0x0010)then S.zoom=not S.zoom elseif S.zoom and ab(c,B_BUTTON or 0x4000)then S.zoom=false end
local c0=S.sel[n]if S.zoom and dx~=0 then S.zoomK=(S.zoomK or 1)+dx end
if S.standAsked==nil then
if t.state=="M"then
local M=OF.ttmenu
if OF.util.asks(M,"input")then
M.input(n,t,i,c,dx,dy)else
if ab(c,A_BUTTON or 0x8000)and(mine=="w"or mine=="r")then G.ask(n,"ready",mine=="r"and 0 or 1)end
if t.cap==i and dy~=0 then G.ask(n,"game",-dy)end
if t.cap==i and dx~=0 then G.ask(n,"rs",dx)end
end
elseif t.def~=nil and type(t.def.input)=="function"and(mine=="p"or mine=="a")then
G.jump_cursor(n,t,i,c0)
local ok,d9=pcall(t.def.input,n,t,i,c,dx,dy,c0)if not ok then OF.util.optional("log_to_console",nil,"Table game input: "..tostring(d9))end
end
end
TK.hold_on_seat(m,b3,b3.yaw,aN and G.ACT_SIT_ROUND or G.ACT_SIT)if OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
OF.input.freeze(m)end
function G.ask_stand(n,t)G.ask(n,"stand")S.standAsked={at=J(),v=t~=nil and t.version or 0,tries=1}end
function G.stand_retry(n,t)
local sa=S.standAsked
if sa==nil or t==nil then return false end
if J()-sa.at<K.STAND_RETRY and sa.v==t.version then return false end
if sa.tries>=K.STAND_TRIES then
G.stood_here(n)return true
end
G.ask(n,"stand")sa.at,sa.v,sa.tries=J(),t.version,sa.tries+1
return false
end
S.myTurn=S.myTurn or{}
function G.jump_cursor(n,t,i,ea)
local ck=t.state=="T"and t.turn==i
if not ck then
S.myTurn[n]=nil
return
end
if S.myTurn[n]then return end
local hand=G.my_private(n,t)if hand==""or type(t.def.first_card)~="function"then return end
S.myTurn[n]=true
local ok,k=pcall(t.def.first_card,n,t,i,hand)if ok and type(k)=="number"and k>=1 and k<=#hand then ea.cur=k end
end
function G.move(n,t,eb,x,y)
local a7=S.sel[n]
local now=J()if a7~=nil and a7.askedAt==t.version and now-(a7.askedFrame or-9999)<K.ASK_LOCK then return false end
if a7~=nil then a7.askedAt,a7.askedFrame=t.version,now end
local ok=G.ask(n,eb,x,y)if not ok and a7~=nil then a7.askedAt=nil end
return ok
end
function G.selection(n)return S.sel[n]end
function G.sheet_open()return S.sheet==true end
function G.watch_list()
local list={}for _,n in ipairs(G.here())do
local v=G.venue_of(n)
local t=G.view(n)if v~=nil and v.managed and t~=nil and t.def~=nil and t.gid>0
and(t.state=="S"or t.state=="T"or t.state=="R"or t.state=="E")then
for i=1,t.n do
if t.seats[i]~=nil then list[#list+1]={n=n,i=i}end
end
end
end
return list
end
function G.watching()
local w=S.watch
if w==nil then return nil end
local t=G.view(w.n)if t==nil or t.def==nil or t.seats[w.i]==nil or t.gid<=0 or t.state=="M"or t.state=="O"or not G.inside(w.n,0)then
return nil
end
return w.n,w.i,t
end
function G.watch_step(dir)
local list=G.watch_list()if#list==0 then S.watch=nil return end
local at=0
for k,e in ipairs(list)do
if S.watch~=nil and e.n==S.watch.n and e.i==S.watch.i then at=k end
end
local c1=list[((at-1+dir)%#list)+1]S.watch={n=c1.n,i=c1.i}end
function G.zoom_open()return S.zoom==true end
function G.zoom_index()return S.zoomK or 1 end
function G.leave_hold()return S.hold,K.LEAVE_HOLD end
local function di(n,t)
local e=t.ev
if S.seen[n]==e.n then return end
local first=S.seen[n]==nil
S.seen[n]=e.n
S.evAt[n]=J()if first then return end
local D=OF.ttdraw
if OF.util.asks(D,"hear")then D.hear(n,t,e)end
if t.def~=nil and type(t.def.hear)=="function"then pcall(t.def.hear,n,t,e)end
end
function G.event_age(n)return J()-(S.evAt[n]or-9999)end
S.turnHeard=S.turnHeard or{}
function G.turn_cue(n,i,t)
local mine=n~=nil and t~=nil and type(i)=="number"and i>0 and t.state=="T"and t.turn==i
local key=n or 0
local was=S.turnHeard[key]==true
if n==nil then
S.turnHeard={}return false
end
S.turnHeard[key]=mine or nil
if mine and not was then
local D=OF.ttdraw
if OF.util.asks(D,"play")then D.play(n,"knock")end
return true
end
return false
end
function G.scenery()
local here=G.here()
local D=OF.ttdraw
if#here==0 then
if S.away then return end
S.away=true
if OF.util.asks(D,"drop_all")then D.drop_all()end
if S.cam~=nil then S.cam:release()end
return
end
S.away=nil
for _,n in ipairs(here)do
local t=G.view(n)if t~=nil then di(n,t)end
if OF.util.asks(D,"draw_table")then D.draw_table(n,t)end
end
if OF.util.asks(D,"forget_flights")then D.forget_flights()end
local n,i,t=G.my_seat()G.turn_cue(n,i,t)if OF.util.asks(D,"hold_hud")then D.hold_hud(n~=nil)end
local over=G.camOverride or(OF.tables~=nil and OF.tables.camOverride or nil)if over~=nil then
if S.cam==nil then S.cam=TK.camera("tabletop")end
S.cam:hold("override"..over[1]..over[3],over[1],over[2],over[3],over[4],over[5],over[6],1)return
end
if n~=nil then
if S.cam==nil then S.cam=TK.camera("tabletop")end
local b4=OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()if b4 or gLakituState==nil or not OF.util.asks(D,"camera")then
S.cam:release()else
local beat,px,py,pz,fx,ek,fz=D.camera(n,t,i)if beat~=nil then S.cam:hold(beat,px,py,pz,fx,ek,fz,0.12)else S.cam:release()end
end
elseif G.watching()~=nil and gLakituState~=nil and OF.util.asks(D,"camera")then
local el,wi,wt=G.watching()if S.cam==nil then S.cam=TK.camera("tabletop")end
local beat,eo,py,ep,eq,er,es=D.camera(el,wt,wi)if beat~=nil then S.cam:hold(beat,eo,py,ep,eq,er,es,0.12)else S.cam:release()end
elseif S.cam~=nil then
S.cam:release()end
end
if type(OF.tables)=="table"and type(OF.tables.venue_row)=="function"then G.venue("palace",OF.tables.venue_row())end
if type(OF.tabletop)=="table"and type(OF.tabletop.venue_row)=="function"then G.venue("mode",OF.tabletop.venue_row())end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)G.mario_frame(m)end,OF.LOCAL_MARIO)hook_event(HOOK_MARIO_UPDATE,function(m)
local D=OF.ttdraw
if OF.util.asks(D,"body_update")then D.body_update(m)end
end)hook_event(HOOK_UPDATE,function()G.host_update()G.scenery()end)if type(OF.cabinet)=="table"and type(OF.cabinet.hud_share)=="function"then
OF.cabinet.hud_share(function()
local D=OF.ttdraw
if OF.util.asks(D,"hud")then D.hud()end
end)end
hook_event(HOOK_ON_LEVEL_INIT,function()G.spotCache={}G.hereAt=-1
local D=OF.ttdraw
if OF.util.asks(D,"drop_all")then D.drop_all()end
if S.cam~=nil then S.cam:release()end
end)G.take_pending()if type(OF.tabletop)=="table"and type(OF.tabletop.take_games)=="function"then
OF.tabletop.take_games(G)if type(OF.tabletop.paint_cards)=="function"then OF.tabletop.paint_cards()end
end
function G.ready()return true
end
