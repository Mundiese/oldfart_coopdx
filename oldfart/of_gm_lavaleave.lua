OF=OF or{}
OF.ring=OF.ring or{}
OF.PARTY_ARENAS=OF.PARTY_ARENAS or{
"bowser1","bowser2","bowser3","the_plate",
}
local bL=400
local aH=1200
local ao=1900
local J=1.0
local aQ=1.0
local ab=4.0
local ad=50
local R=10
local aj=20
local ak=37
local bt,bl=160,100
local a1=R*ab+ak
local aR=3
local aW=45
local aw=0.92
local aX=1
local ap=16
local bE,bn,aI=8.0,3.0,0.75
local b7,bu,bF=320,0.75,60
local b8=1.4
local aJ=1.0
local bo=1.5
local N={steady=6.0,fast=4.0}
local function O()
return N[OF.gamemodes.option_now("split")]or N.steady
end
local function aN()
return N[OF.gamemodes.option_showing("lavaleave","split")]
or N.steady
end
local function aB()
return OF.gamemodes.option_now("stomp")~="off"
end
local aa=0
local aq=0
local aK=0
local function aA()
aa=0
aq=0
aK=0
end
local function bw(m,t)
if m==nil then return false end
local bG=m.bounceSquishTimer or 0
local bM=bG>0 and aK==0
aK=bG
if bM and aB()and t>=aq then
aa=t+aJ
aq=aa+bo
OF.gamemodes.cue("bad",nil,"lavastomp")
end
return t<aa
end
local function ae(t,every)
if t<=0 then return 0 end
return math.floor(t/every)
end
local function P(t,every)
local bV=aX*2^ae(t,every)
if bV>ap then return ap end
return math.floor(bV)
end
local function aY(g)
return math.max(bn,bE*aI^g)
end
local function cc(g)
return math.max(bF,b7*bu^g)
end
local function bH(g)
return 1+(b8-1)*aI^g
end
local function aZ(index)
if index<=1 then return 0 end
return math.ceil(math.log(index,2)-1e-9)
end
local function a2(index)
local g=aZ(index)
if g<=0 then return nil end
return index-2^(g-1)
end
local T={}
local G={}
OF.gamemodes.hook("lavaleave",HOOK_ON_LEVEL_INIT,function()
for i in pairs(T)do T[i]=nil end
G.objs,G.plane={},nil
end)
local aC=1000003.0
local function ah(a,b,c,cE)
local n=(a*7919.0+b*104729.0+c*1299709.0+(cE or 0)*15485863.0)%aC
if n<0 then n=n+aC end
n=(n*n+7777.0)%aC
n=(n*1103.0+b*31.0+a)%aC
n=(n*n+12345.0)%aC
return n/aC
end
local spots={}
local a3,bN=150,330
local aO=math.pi*0.5
local walks={}
local bI=4
local bx=0.92
local bz=1.3
local ba=math.pi*(3-math.sqrt(5))
local function b9(index,t,every)
local count=P(t,every)
if count<bI or index>count then return nil end
local r=math.sqrt((index-0.5)/count)*bx
local a=index*ba
return math.sin(a)*r,math.cos(a)*r,bz/math.sqrt(count)
end
local function aL()
for key in pairs(spots)do spots[key]=nil end
for key in pairs(walks)do walks[key]=nil end
end
local a4=4
local function a5(index,bb)
if bb<0 then bb=0 end
local across=(OF.ring.opening~=nil and OF.ring.opening()or nil)
or OF.ring.radius()or OF.ring.FLOOR_RADIUS
local cZ=math.max(across*aw,1)
local every=N[OF.gamemodes.option_now("split")]or N.steady
local bd=a2(index)
local first=0
if bd~=nil then first=math.floor(aZ(index)*every/J)end
if bb<first then bb=first end
local w=walks[index]
if w==nil or bb<w.leg-a4+1 then
local u,v
if bd~=nil then
u,v=a5(bd,first)
else
local a=ah(index,0,1,0)*2*math.pi
local r=math.sqrt(ah(index,0,2,0))*0.8
u,v=math.sin(a)*r,math.cos(a)*r
end
w={leg=first,heading=ah(index,0,3,0)*2*math.pi,
at={[first]={u,v}}}
walks[index]=w
end
while w.leg<bb do
local n=w.leg+1
local u0,v0=w.at[w.leg][1],w.at[w.leg][2]
local heading=w.heading+(ah(index,n,1,0)*2-1)*aO
local br=(a3+(bN-a3)*ah(index,n,2,0))
*bH(ae(n*J,every))/cZ
local u,v=u0+math.sin(heading)*br,v0+math.cos(heading)*br
local hu,hv,cd=b9(index,n*J,every)
if hu~=nil and(u-hu)*(u-hu)+(v-hv)*(v-hv)>cd*cd then
heading=math.atan(hu-u0,hv-v0)+(ah(index,n,4,0)*2-1)*aO*0.5
u,v=u0+math.sin(heading)*br,v0+math.cos(heading)*br
end
if u*u+v*v>1 then
heading=math.atan(-u0,-v0)+(ah(index,n,3,0)*2-1)*aO*0.5
u,v=u0+math.sin(heading)*br,v0+math.cos(heading)*br
local d=math.sqrt(u*u+v*v)
if d>1 then u,v=u/d,v/d end
end
w.leg,w.heading=n,heading
w.at[n]={u,v}
w.at[n-a4]=nil
end
local ce=w.at[bb]
return ce[1],ce[2]
end
local function U(index,bW,at)
local bJ=a2(index)
if bJ~=nil then
local every=N[OF.gamemodes.option_now("split")]or N.steady
if bW<math.floor(aZ(index)*every/J)then
return U(bJ,bW,at)
end
end
local key=index*100000+bW
local bO=spots[key]
if bO~=nil then return bO[1],bO[2]end
local bs=(OF.ring.radius()or OF.ring.FLOOR_RADIUS)*aw
local u,v=a5(index,bW)
local x,z=at.x+u*bs,at.z+v*bs
spots[key]={x,z}
spots[key-2]=nil
return x,z
end
local function al(x,z,at)
local y=OF.util.optional("find_floor_height",nil,x,at.y+400,z)
if type(y)~="number"or y<at.y-600 then return at.y end
return y
end
local function X(index,t,at)
local cf=math.floor(t/J)
local bP=(t-cf*J)/J
local bX,bY=U(index,cf,at)
local c_,c0=U(index,cf+1,at)
local every=N[OF.gamemodes.option_now("split")]or N.steady
local cF=math.sin(bP*math.pi)*cc(ae(t,every))
local x,z=bX+(c_-bX)*bP,bY+(c0-bY)*bP
return x,al(x,z,at)+cF,z
end
local function bf(index,t,at)
local cy=math.floor(t/J)
local cG=(t-cy*J)/J
local c1,c2=U(index,cy+1,at)
local x,_,z=X(index,t,at)
return x,z,c1,c2,cG
end
for k,v in pairs({
STEPS={3,15,30,45},BIG_STEPS={50,60},BIG_FROM=9,MOST=6,
LEN_FIRST=200,LEN_LAST=320,DUR_FIRST=1.3,DUR_LAST=1.0,
EASE_FROM=3,EASE_TO=40,
SWITCH_BY=200,HOLD=2.0,LOCK=1.0,AHEAD=0.2,REST=0.5,SKIP_AFTER=1.0,
GAP=140,REACH=0.85,PULL_STEPS=12,TURNS={0,0.45,-0.45,0.9,-0.9,1.35,-1.35},
SCALE=4.0,FLARE=1.3,ARC=90,EMBERS={{0.07,0.6},{0.14,0.38}},
SPAWN_CLEAR=450,HELD_SPARE=0.5,
ENV={255,244,205},
KEY="ofLvHunt",STREAM_ID=21,SEND_EVERY=15,FIELDS=13,
sim={},lastHunted={},heldUntil={},started=0,sendIn=0,
heard={},objs={},shownMost=0,floorY={},
eligList={},points={},from={},to={},announced={},
})do G[k]=v end
if type(OF.gamemodes.stream_codec)=="function"then
OF.gamemodes.stream_codec(G.KEY,G.STREAM_ID,{rows=";",fields=" "})
end
local function av()
if type(OF.gamemodes.hazard_time)=="function"then return OF.gamemodes.hazard_time()end
return OF.gamemodes.since_start()
end
function G.count_at(t,cu,ca)
local n=0
for _,at in ipairs(G.STEPS)do if t>=at then n=n+1 end end
if(ca or 0)>=G.BIG_FROM then
for _,at in ipairs(G.BIG_STEPS)do if t>=at then n=n+1 end end
end
return math.max(0,math.min(n,math.ceil((cu or 0)/2),G.MOST))
end
function G.hop_at(t)
local e=(t-G.EASE_FROM)/(G.EASE_TO-G.EASE_FROM)
if e<0 then e=0 elseif e>1 then e=1 end
return G.LEN_FIRST+(G.LEN_LAST-G.LEN_FIRST)*e,
G.DUR_FIRST+(G.DUR_LAST-G.DUR_FIRST)*e
end
function G.pick(cH,taken,x,z)
local best,aS=nil,nil
for g,p in pairs(cH)do
if not taken[g]then
local d=(p[1]-x)^2+(p[2]-z)^2
if best==nil or d<aS or(d==aS and g<best)then
best,aS=g,d
end
end
end
return best,aS and math.sqrt(aS)
end
local function aT(x,z,c3,c4,most)
local dx,dz=x-c3,z-c4
local d=math.sqrt(dx*dx+dz*dz)
if d>most and d>0 then return c3+dx*most/d,c4+dz*most/d end
return x,z
end
local function bQ(x,z,cg)
for _,o in ipairs(cg)do
local dx,dz=x-o[1],z-o[2]
if dx*dx+dz*dz<G.GAP*G.GAP then return false end
end
return true
end
function G.place(fx,fz,px,pz,ch,c5,c6,r,ci)
local dx,dz=px-fx,pz-fz
local d=math.sqrt(dx*dx+dz*dz)
if d>ch and d>0 then dx,dz=dx*ch/d,dz*ch/d end
local most=r*G.REACH
for _,turn in ipairs(G.TURNS)do
local c,s=math.cos(turn),math.sin(turn)
local dc,dd=aT(fx+dx*c-dz*s,fz+dx*s+dz*c,c5,c6,most)
for k=0,G.PULL_STEPS-1 do
local f=1-k/G.PULL_STEPS
local x,z=aT(fx+(dc-fx)*f,fz+(dd-fz)*f,c5,c6,most)
if bQ(x,z,ci)then return x,z end
end
end
return fx,fz
end
function G.pos(r,t)
local s0,d,cv,cw,tx,tz,cj=r.s0,r.d,r.fx,r.fz,r.tx,r.tz,r.lock
if t<r.s0 and r.ps0~=nil then
s0,d,cv,cw,tx,tz,cj=r.ps0,r.s0-r.ps0,r.pfx,r.pfz,r.fx,r.fz,r.plock
end
local aM=d>0 and(t-s0)/d or 1
if aM<0 then aM=0 elseif aM>1 then aM=1 end
local moved=(tx-cv)~=0 or(tz-cw)~=0
local cI=moved and math.sin(aM*math.pi)*G.ARC or 0
return cv+(tx-cv)*aM,cw+(tz-cw)*aM,cI,aM,cj==1
end
local function a6(index,t,at)
local ck=math.floor(t/J)
local cl=(t-ck*J)/J
local x0,z0=U(index,ck,at)
local x1,z1=U(index,ck+1,at)
return x0+(x1-x0)*cl,z0+(z1-z0)*cl,x1,z1
end
function G.players(t)
local bA,bB=0,G.eligList
for g in pairs(bB)do bB[g]=nil end
local list=OF.ring.pushable~=nil and OF.ring.pushable()or{}
for _,entry in ipairs(list)do
local li=entry.localIndex
local np=entry.np or gNetworkPlayers[li]
local m=gMarioStates[li]
if np~=nil and m~=nil and m.pos~=nil then
bA=bA+1
local g=np.globalIndex or li
if(m.bounceSquishTimer or 0)>0 and aB()then
G.heldUntil[g]=t+aJ+G.SKIP_AFTER
end
if OF.ring.window_left(li)~=nil then G.heldUntil[g]=t+G.SKIP_AFTER end
local cJ=li==0 or OF.gamemodes.seen_now==nil or OF.gamemodes.seen_now(li,np)
if cJ and(G.heldUntil[g]or-1)<=t then
local p=G.points[g]
if p==nil then
p={}
G.points[g]=p
end
p[1],p[2]=m.pos.x,m.pos.z
bB[g]=p
end
end
end
return bA,bB
end
local function a9(at,t1,self)
local out={}
for index=1,P(t1,O())do
local _,_,lx,lz=a6(index,t1,at)
out[#out+1]={lx,lz}
end
for _,r in ipairs(G.sim)do
if r~=self then out[#out+1]={r.tx,r.tz}end
end
return out
end
local function bC(at,t,cm)
local bZ,b_,b0=at.x,at.z,-1
for index=1,P(t,O())do
local x,z=a6(index,t,at)
local near=math.huge
for _,b in ipairs(cm)do
local dx,dz=x-b[1],z-b[2]
near=math.min(near,dx*dx+dz*dz)
end
for _,r in ipairs(G.sim)do
local dx,dz=x-r.tx,z-r.tz
if dx*dx+dz*dz<G.GAP*G.GAP then near=-1 end
end
if near>b0 then bZ,b_,b0=x,z,near end
end
return bZ,b_
end
local function ax(self)
local taken={}
for _,r in ipairs(G.sim)do
if r~=self and r.g~=nil and r.g>=0 then taken[r.g]=true end
end
return taken
end
local function a_(r,de,d,df,dg,cK)
r.ps0,r.pfx,r.pfz,r.plock=r.s0,r.fx,r.fz,r.lock
r.s0,r.d,r.fx,r.fz,r.tx,r.tz,r.lock=de,d,r.tx,r.tz,df,dg,cK
end
local function cn(r,start,at,bR)
local g,near=G.pick(bR,ax(r),r.tx,r.tz)
local mine=r.g>=0 and bR[r.g]or nil
local turn=mine==nil
if not turn and g~=nil and g~=r.g and start-r.since>=G.HOLD then
local d=math.sqrt((mine[1]-r.tx)^2+(mine[2]-r.tz)^2)
turn=near+G.SWITCH_BY<d
end
if turn then
if g==nil then
r.g=-1
a_(r,start,G.REST,r.tx,r.tz,0)
return
end
r.since=start
r.g=g
G.lastHunted[g]=start
a_(r,start,G.LOCK,r.tx,r.tz,1)
return
end
G.lastHunted[r.g]=start
local c7,cz=G.hop_at(start)
local p=bR[r.g]
local co=OF.ring.radius()or OF.ring.FLOOR_RADIUS
local dh,di=G.place(r.tx,r.tz,p[1],p[2],c7,at.x,at.z,co,
a9(at,start+cz,r))
a_(r,start,cz,dh,di,0)
end
local function cL(v)return math.floor(v*100+0.5)end
local function whole(v)return math.floor(v+0.5)end
function G.pack()
local rows={}
for cM,r in ipairs(G.sim)do
rows[#rows+1]=table.concat({cM,r.g,r.lock,cL(r.s0),cL(r.d),
whole(r.fx),whole(r.fz),whole(r.tx),whole(r.tz),
r.plock or 0,cL(r.ps0 or r.s0),whole(r.pfx or r.fx),whole(r.pfz or r.fz)}," ")
end
if#rows==0 then return nil end
return table.concat(rows,";")
end
function G.unpack(text)
local out={}
if type(text)~="string"then return out end
for row in string.gmatch(text,"[^;]+")do
local f={}
for n in string.gmatch(row,"%-?%d+")do f[#f+1]=tonumber(n)end
if#f==G.FIELDS and f[1]>=1 and f[1]<=G.MOST then
out[f[1]]={g=f[2],lock=f[3],s0=f[4]/100,d=f[5]/100,
fx=f[6],fz=f[7],tx=f[8],tz=f[9],
plock=f[10],ps0=f[11]/100,pfx=f[12],pfz=f[13]}
end
end
return out
end
function G.host_frame(at)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or at==nil then return end
local t=av()
local b1,bD=G.players(t)
if G.started==0 or t<3 then G.started=math.max(G.started,b1)end
local want=G.count_at(t,b1,G.started)
local changed=false
while#G.sim>want do
G.sim[#G.sim]=nil
changed=true
end
if#G.sim<want and next(bD)~=nil then
local bg={}
for _,p in pairs(bD)do bg[#bg+1]=p end
local x,z=bC(at,t,bg)
local g=G.pick(bD,ax(nil),x,z)
if g~=nil then
local r={g=g,since=t,s0=t,d=G.LOCK,fx=x,fz=z,tx=x,tz=z,lock=1}
G.lastHunted[g]=t
G.sim[#G.sim+1]=r
changed=true
end
end
for _,r in ipairs(G.sim)do
local start=r.s0+r.d
if t>=start-G.AHEAD then
cn(r,start,at,bD)
changed=true
end
end
G.sendIn=G.sendIn-1
if changed or G.sendIn<=0 then
G.sendIn=G.SEND_EVERY
local text=G.pack()
if text~=nil or G.sentSome then
OF.gamemodes.stream_send(G.KEY,text)
G.sentSome=text~=nil
end
end
end
function G.reset()
G.sim,G.lastHunted,G.heldUntil={},{},{}
G.started,G.sendIn,G.sentSome=0,0,false
G.heard,G.heardText,G.shownMost,G.heardLock={},nil,0,nil
G.announced={}
end
G.PAINT="of_lv_whitehot"
local function a7(o)
local RT=OF.retint
if o==nil or RT==nil or type(RT.paint)~="function"or type(RT.painters)~="table"then return end
if RT.painters[G.PAINT]==nil then RT.painters[G.PAINT]={env=G.ENV}end
RT.paint(o,G.PAINT)
end
local function bh(list,k,x,y,z)
local o=list[k]
if o==nil or o.activeFlags==0 then
o=OF.util.optional("spawn_non_sync_object",nil,
id_bhvStaticObject,E_MODEL_RED_FLAME,x,y,z,nil)
list[k]=o
end
return o
end
local function aD(cp)
local list=G.objs[cp]
if list==nil then return end
for _,o in pairs(list)do
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
G.objs[cp]=nil
end
function G.clear_objs()
for cN in pairs(G.objs)do aD(cN)end
end
local function bp(n)
if not OF.util.asks(OF.hud,"banner")or G.announced[n]then return end
G.announced[n]=true
if n==1 then
OF.hud.banner("eliminated",OF.lang.t("HUNTER FLAME"),OF.lang.t("It hunts the nearest player"))
else
OF.hud.banner("eliminated",OF.lang.fill("@ HUNTERS",n),nil,{quiet=true})
end
end
local function a8()
local c8=gNetworkPlayers[0]
return c8~=nil and c8.globalIndex or 0
end
function G.draw(at)
local text=OF.gamemodes.stream_read(G.KEY)
if text~=G.heardText then
G.heardText=text
G.heard=G.unpack(text)
end
local t=av()
local n=0
for aP=1,G.MOST do
local r=G.heard[aP]
if r==nil then
aD(aP)
else
n=n+1
local list=G.objs[aP]or{}
G.objs[aP]=list
local x,z,cO,cP,cq=G.pos(r,t)
local y=al(x,z,at)
G.floorY[aP]=y
local size=G.SCALE
if cq and math.floor(cP*6)%2==0 then size=size*G.FLARE end
local o=bh(list,1,x,y,z)
if o~=nil then
o.oPosX,o.oPosY,o.oPosZ=x,y+cO+ad*size/ab,z
OF.util.optional("obj_set_billboard",nil,o)
OF.util.optional("obj_scale",nil,o,size)
o.oAnimState=(math.floor(t*20)+aP)%8
a7(o)
end
for k,e in ipairs(G.EMBERS)do
local ex,ez,cx=G.pos(r,t-e[1])
local ey=y
local eo=bh(list,k+1,ex,ey,ez)
if eo~=nil then
local es=G.SCALE*e[2]
eo.oPosX,eo.oPosY,eo.oPosZ=ex,ey+cx+ad*es/ab,ez
OF.util.optional("obj_set_billboard",nil,eo)
OF.util.optional("obj_scale",nil,eo,es)
eo.oAnimState=(math.floor(t*20)+aP+k*3)%8
a7(eo)
end
end
if cq and r.g==a8()and G.heardLock~=r.s0 and not OF.ring.am_out()then
G.heardLock=r.s0
OF.gamemodes.cue("hazard",nil,"lavahunt")
end
end
end
local cQ=OF.util.asks(OF.hud,"go_up")and OF.hud.go_up()
if n>G.shownMost and not cQ then
G.shownMost=n
bp(n)
end
end
function G.touching(m,t,cR)
if t<aa+G.HELD_SPARE then return false end
for _,list in pairs(G.objs)do
local o=list[1]
if o~=nil and o.activeFlags~=0 then
local scale=G.SCALE
if o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale~=nil then
scale=o.header.gfx.scale.x or scale
end
local wide,high=R*scale,aj*scale
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
local b2=wide+ak
if dx*dx+dz*dz<=b2*b2
and m.pos.y<o.oPosY+high and m.pos.y+cR>o.oPosY-high then
return true
end
end
end
return false
end
function G.draw_marks(at)
local t=av()
local cS=R*G.SCALE+ak
for cT,r in pairs(G.heard)do
local x,z,_,cr,cU=G.pos(r,t)
local fy=G.floorY[cT]or at.y
local from=G.from
from.x,from.y,from.z=x,fy+5,z
if cU then
local c9=r.g>=0 and network_local_index_from_global~=nil
and network_local_index_from_global(r.g)or nil
local m=c9~=nil and gMarioStates[c9]or nil
if m~=nil and m.pos~=nil then
local on=math.floor(cr*6)%2==0
local a=on and 235 or 120
local bi=G.to
bi.x,bi.y,bi.z=m.pos.x,m.pos.y+5,m.pos.z
OF.util.world_line(from,bi,3,255,236,170,a)
OF.util.zone_ring(bi,70,16,4,255,236,170,a)
end
else
local ix,iz=r.tx,r.tz
if t<r.s0 then ix,iz=r.fx,r.fz end
if ix~=x or iz~=z then
local b3=math.floor(110+140*cr)
local to=G.to
to.x,to.y,to.z=ix,fy+5,iz
OF.util.world_line(from,to,4,255,236,170,b3)
OF.util.zone_ring(to,cS,16,4,255,220,140,b3)
end
end
end
end
G.PLANE_BELOW=1400
function G.lava_below(at)
local SC=OF.scaler
if SC==nil or type(SC.lava_model)~="function"then return end
local model=SC.lava_model()
if model==nil then return end
local o=G.plane
if o==nil or o.activeFlags==0 then
if not OF.util.asks(OF.slots,"spawn_non_sync")then return end
o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,at.x,at.y-G.PLANE_BELOW,at.z,nil,true)
G.plane=o
if o==nil then return end
o.oDrawingDistance=100000
end
o.oPosX,o.oPosY,o.oPosZ=at.x,at.y-G.PLANE_BELOW,at.z
if not SC.lavaShown and type(SC.lava_flow)=="function"then SC.lava_flow()end
end
function G.lava_gone()
local o=G.plane
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
G.plane=nil
end
function G.state_line()
local me=a8()
local t=av()
for _,r in pairs(G.heard)do
if r.g==me then
local _,_,_,cV,cW=G.pos(r,t)
if cW then
OF.hud.state_line("hunted",OF.lang.t("Hunted"),{prio=75,tone="warn",
urgent=true,meter=cV})
else
OF.hud.state_line("hunted",OF.lang.t("Hunted"),{prio=60,tone="warn"})
end
return true
end
end
return false
end
local aF=nil
local function a0(at,every)
if at==nil then return end
local t=OF.gamemodes.since_start()
local count=P(t,every)
local split=aF~=nil and count>aF
aF=count
for index=1,count do
local x,y,z=X(index,t,at)
local aG=T[index]
if aG==nil or aG.activeFlags==0 then
aG=OF.util.optional("spawn_non_sync_object",nil,
id_bhvStaticObject,E_MODEL_RED_FLAME,x,y,z,nil)
T[index]=aG
end
if aG~=nil then
local size=aY(ae(t,every))
aG.oPosX,aG.oPosY,aG.oPosZ=x,y+ad*size/ab,z
OF.util.optional("obj_set_billboard",nil,aG)
OF.util.optional("obj_scale",nil,aG,size)
aG.oAnimState=(math.floor(t*15)+index)%8
end
if split and index==count then
OF.gamemodes.round_sound_throttled("lavasplit",15,
SOUND_OBJ_FLAME_BLOWN,aG)
end
end
for index=count+1,ap do
local cs=T[index]
if cs~=nil then
if OF.util.owns(cs)then
OF.util.optional("obj_mark_for_deletion",nil,cs)
end
T[index]=nil
end
end
end
local ag=0
local function bq(at)
ag=0
local t=OF.gamemodes.since_start()
if t<0 then return 0 end
local count=P(t,O())
for index=1,count do
local x,z,cA,cB,cX=bf(index,t,at)
if x~=nil then
local b4=math.floor(90+150*cX)
local from={x=x,y=al(x,z,at)+4,z=z}
local to={x=cA,y=al(cA,cB,at)+4,z=cB}
if OF.util.world_line(from,to,aR,255,140,40,b4)then
ag=ag+1
end
OF.util.zone_ring(to,aW,12,aR,255,90,30,b4)
end
end
return ag
end
local function ay()
for index,cC in pairs(T)do
if OF.util.owns(cC)then
OF.util.optional("obj_mark_for_deletion",nil,cC)
end
T[index]=nil
end
end
local function bj(index,t,at)
local aU=T[index]
if aU~=nil and aU.activeFlags~=0 then
local scale=ab
if aU.header~=nil and aU.header.gfx~=nil and aU.header.gfx.scale~=nil then
scale=aU.header.gfx.scale.x or scale
end
return aU.oPosX,aU.oPosY,aU.oPosZ,R*scale,
aj*scale
end
local x,y,z=X(index,t,at)
local size=aY(ae(t,O()))
return x,y+ad*size/ab,z,R*size,
aj*size
end
local function az(m,at,t,every)
if m==nil or m.pos==nil then return false end
if t<aQ then return false end
local bS=bt
if m.action~=nil and(m.action&ACT_FLAG_SHORT_HITBOX)~=0 then bS=bl end
local count=P(t,every)
for index=1,count do
local x,y,z,wide,high=bj(index,t,at)
local dx,dz=m.pos.x-x,m.pos.z-z
local b5=wide+ak
if dx*dx+dz*dz<=b5*b5
and m.pos.y<y+high and m.pos.y+bS>y-high then
return true
end
end
return G.touching(m,t,bS)
end
local function cb(m,at)
if at==nil or m==nil or m.pos==nil then return false end
return m.pos.y<at.y-bL
end
local bT="out"
local mode={
key="lavaleave",
caps={tiebreak=false},
resultsBy="survival",
name="Magma Mayhem",
blurb="fireballs loose on the rock, white-hot hunters on your heels - flee",
how="A rock plateau over the lava, with fireballs loose.\n"
.."They split into more of themselves as the round runs.\n"
.."White-hot hunter flames hop after one player each,\n"
.."and flare at their next target a second before.\n"
.."Touch one and you are out - no second chance.\n"
.."Jump on somebody and they are held still for a second.\n"
.."Step past the edge and you have seconds to get back.\n"
.."Slide off below it and that is out too, on the spot.\n"
.."The plateau narrows a little as the round runs,\n"
.."and more each time somebody goes out.\n"
.."How fast they split is set below.\n"
.."Last one on the rock wins.\n"
.."On the clock, everybody still standing on it.",
minPlayers=2,
maps=OF.PARTY_ARENAS,
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_SOLID}},
defaultLimit=60,
saysOut=true,
lensRole=bT,
music=SEQ_LEVEL_HOT,
target={name="plateau width",
asks="Plateau width",
shownIf=function()return false end,
default=aH,
min=600,max=ao,step=100},
out_cause=function()return OF.ring.cause and OF.ring.cause()or nil end,
options={
{key="size",name="Plateau size",
help="how big the plateau starts - it grows with the lobby",
choices={
{key="normal",name="normal",help="the usual plateau, grown for a big lobby"},
{key="snug",name="snug",help="a smaller plateau - less room to dodge"},
{key="roomy",name="roomy",help="a bigger plateau - more room to run"},
}},
{key="split",name="Fireball split",
help="sixteen want the rock crowded faster than four ever did",
choices={
{key="steady",name="normal",
help="one more every few seconds; what a small lobby "
.."sees"},
{key="fast",name="fast",
help="the same split, on a tighter schedule - for a full plateau"},
}},
{key="stomp",name="Stomps",
help="the round's only move players can use on one another",
choices={
{key="land",name="on",
help="land on somebody and they are held a second"},
{key="off",name="off",
help="the fire and the edge are the only things that "
.."reach you"},
}},
},
}
function mode.clock_for(total)
return total>=9 and 90 or 60
end
function mode.setup(players,aE)
G.reset()
if aE==nil or tonumber(aE.limit)==nil then
OF.gamemodes.set_round_clock(mode.clock_for(#players))
end
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,OF.ring.ROLE_IN)
end
local named=aE~=nil and(aE.targetNamed
or(OF.gamemodes.targetChoice~=nil and OF.gamemodes.targetChoice[mode.key]~=nil))
if named then
OF.ring.set_opening(OF.ring.opening_for(aE.target,#players,ao))
else
OF.ring.set_opening(mode.size_opening(OF.gamemodes.option_now("size"),#players))
end
end
mode.SIZE_SCALE={normal=1,snug=0.8,roomy=1.25}
function mode.size_opening(pick,count)
local base=math.floor(aH*(mode.SIZE_SCALE[pick]or 1)+0.5)
return OF.ring.opening_for(base,count,ao)
end
function mode.pin()
OF.ring.pin()
end
local function am(name,...)
local lp=OF.ring~=nil and OF.ring.lead_pin or nil
if lp==nil or type(lp[name])~="function"then return nil end
return lp[name](...)
end
mode.leadPin={
keys=function()return am("keys")or{}end,
give=function()return am("give")end,
given=function(c)return am("given",c)end,
facts=function()return am("facts")end,
take=function(f)return am("take",f)end,
}
function mode.on_start()
OF.ring.on_start()
aA()
aL()
end
function mode.before_mario_update(m)
if OF.util.round_screen()then
local at=OF.ring.at()
a0(at,O())
if at~=nil then
G.draw(at)
G.lava_below(at)
end
else
ay()
G.clear_objs()
G.lava_gone()
end
OF.ring.tick_window()
if OF.ring.am_out()then
aA()
OF.ring.watch_frame(m)
return
end
if bw(m,OF.gamemodes.since_start())then OF.input.hold(m)end
end
local bU=150
local bk=nil
local function bK(m,at,t,every)
if m==nil or m.pos==nil or t<aQ then return end
local ct=math.floor(t/J)
if bk==ct then return end
bk=ct
local b6=a1+bU
for index=1,P(t,every)do
local da,db=U(index,ct+1,at)
local dx,dz=m.pos.x-da,m.pos.z-db
if dx*dx+dz*dz<=b6*b6 then
OF.gamemodes.cue("hazard",nil,"lavahop")
return
end
end
end
function mode.update()
if OF.ring.am_out()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
local at=OF.ring.at()
if at==nil then return end
local m=gMarioStates[0]
if m~=nil then
if(m.health or 0)<0x880 then m.health=0x880 end
m.hurtCounter=0
if m.pos~=nil then m.peakHeight=m.pos.y end
end
local t=OF.gamemodes.since_start()
local every=O()
if az(m,at,t,every)then
OF.ring.go_out("Caught by the fire")
return
end
bK(m,at,t,every)
if cb(m,at)then
OF.ring.go_out("Off the edge")
return
end
if OF.ring.timed_out(0)then
OF.ring.go_out("Off the plateau")
end
end
function mode.host_update()
OF.ring.close_frame()
G.host_frame(OF.ring.at())
local ending,who=OF.ring.verdict()
if ending==OF.ring.LAST_ONE then
OF.gamemodes.finish("@ won.",who.np.name,
who.np.name)
elseif ending==OF.ring.NOBODY_PUSHABLE then
OF.gamemodes.abandon("Nobody left on the rock to threaten.")
elseif ending==OF.ring.RING_EMPTY then
OF.gamemodes.finish("Everybody went out.")
end
end
mode.symmetric=true
function mode.overtime()
return OF.ring.overtime(15)
end
function mode.on_timeout()
local ai=OF.ring.pushable()
if#ai==1 then
OF.gamemodes.finish("@ won.",ai[1].np.name,
ai[1].np.name)
return
end
if#ai==0 then
OF.gamemodes.finish("Nobody won.")
return
end
local names={}
for _,entry in ipairs(ai)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#ai==1 and"Time - 1 player won."or"Time - @ players won.",
{names=names},tostring(#ai))
end
function mode.cleanup()
ay()
G.clear_objs()
G.lava_gone()
if OF.util.is_host()and G.sentSome then OF.gamemodes.stream_send(G.KEY,nil)end
G.reset()
aA()
aL()
OF.ring.let_go()
end
function mode.sky_dome()return"abendgold"end
function mode.terms()
return OF.lang.fill("last one on the rock, fireballs splitting @",
(aN()<=N.fast)and"fast"or"steadily")
end
function mode.fire_leg(index)
local at=OF.ring.at()
if at==nil then return nil end
return bf(index,OF.gamemodes.since_start(),at)
end
function mode.flame(index)
local at=OF.ring.at()
if at==nil then return nil end
return bj(index,OF.gamemodes.since_start(),at)
end
function mode.judge_now()
local at=OF.ring.at()
if at==nil then return nil end
return az(gMarioStates[0],at,OF.gamemodes.since_start(),O())
end
mode.FIRE_BODY=a1
mode.HUNT=G
function mode.trails_drawn()
return ag
end
function mode.fire_position(index)
local at=OF.ring.at()
if at==nil then return nil end
return X(index,OF.gamemodes.since_start(),at)
end
function mode.fastest_hop(index,cY)
local at=OF.ring.at()
if at==nil then return nil end
local most=0
for cD=0,(cY or 30)-1 do
local dj,z0=U(index,cD,at)
local dl,dm=U(index,cD+1,at)
local d=math.sqrt((dl-dj)^2+(dm-z0)^2)
most=math.max(most,d/(J*30))
end
return most
end
function mode.count_at(t)return P(t,O())end
function mode.size_at(t)return aY(ae(t,O()))end
function mode.fire_position_at(index,t)
local at=OF.ring.at()
if at==nil then return nil end
return X(index,t,at)
end
function mode.stun_left()
local t=OF.gamemodes.since_start()
return math.max(0,aa-t),math.max(0,aq-t)
end
function mode.standing(aV)
if OF.gamemodes.role(aV)==OF.ring.ROLE_OUT then return"OUT"end
if not OF.util.can_play(aV)then return"AWAY"end
return nil
end
function mode.hud()
local at=OF.ring.at()
if at~=nil then
bq(at)
G.draw_marks(at)
end
if OF.ring.am_out()then
OF.gamemodes.out_banner()
return
end
local over=OF.ring.margin(0)
if over==nil then
OF.gamemodes.away_banner("You are not in the plateau's area")
return
end
if not OF.util.asks(OF.hud,"state_line")then return end
local left=OF.ring.window_left(0)
if left~=nil then
OF.hud.state_line("back",OF.lang.t("Back in"),{prio=85,tone="warn",
urgent=true,figure=math.max(1,math.ceil(left))})
elseif OF.gamemodes.since_start()<aa then
OF.hud.state_line("held",OF.lang.t("Held"),{prio=70,tone="cold"})
else
G.state_line()
end
end
function mode.pauseControls()
return OF.pause.walking({jump=OF.lang.t("Jump - land on somebody to hold them")})
end
mode.contract={
leaves=function(_,_)end,
endStats={},
controls={},
rules="Dodge the splitting fireballs and the white-hot hunters - one touch and you are out. The last one standing wins.",
}
OF.gamemodes.register(mode)
