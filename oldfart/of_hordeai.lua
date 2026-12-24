OF=OF or{}
OF.hordeai=OF.hordeai or{}
local G=OF.hordeai
G.RISE,G.APPROACH,G.TEAR,G.VAULT=1,2,3,4
G.CHASE,G.SWIPE,G.DEAD=5,6,7
G.EMERGE,G.VENT,G.CEIL=8,9,10
G.SCREAM=11
G.PIN,G.LEAP=12,13
G.STREAM_KEY="ofHzZ"G.STREAM_ID=9
G.STREAM_EVERY=4
G.PACKET_HIT="hzhit"G.HIT_EVERY=6
G.RISE_FRAMES=40
G.VAULT_FRAMES=22
G.DEAD_FRAMES=40
G.ENTRY={[8]={kind="riser",frames=54,open=30,lift={{0,-135},{4,-118},{7,-100},{11,-93},{14,-84},{17,-75},{20,-65},{23,-55},{27,-41},{31,-24},{36,-8},{42,0},{54,0}},liftBy={[1]={{0,-144},{4,-127},{7,-109},{11,-102},{14,-92},{17,-82},{20,-72},{23,-61},{27,-46},{31,-27},{36,-9},{42,0},{54,0}},[2]={{0,-87},{4,-66},{7,-44},{11,-33},{14,-29},{17,-25},{20,-20},{23,-16},{27,-11},{31,-8},{36,-3},{42,0},{54,0}},[3]={{0,-191},{4,-180},{7,-166},{11,-165},{14,-147},{17,-129},{20,-113},{23,-96},{27,-72},{31,-41},{36,-13},{42,0},{54,0}},[4]={{0,-143},{4,-127},{7,-110},{11,-103},{14,-90},{17,-77},{20,-65},{23,-52},{27,-33},{31,-20},{36,-7},{42,0},{54,0}},}},[9]={kind="vent",frames=38,open=22,hang=10,drop=17,land=26},[10]={kind="ceiling",frames=34,open=18,drop=0,land=15},}G.HANG_REACH={[0]=117,[1]=126,[2]=38,[3]=210,[4]=138}G.WADE,G.CLIMB=14,15
G.ENTRY[14]={kind="wade",frames=60,open=32,lift={{0,-230},{8,-205},{16,-165},{24,-118},{32,-66},{40,-24},{48,0},{60,0}}}G.ENTRY[15]={kind="vault",frames=32,open=10,over=12,drop=20,land=28}
function G.can_hit(c2,fT)if c2==G.RISE then return false end
local e=G.ENTRY[c2 or 0]return e==nil or(fT or 0)>=e.open
end
local function keyed(keys,f)if f<=keys[1][1]then return keys[1][2]end
for i=2,#keys do
local a,b=keys[i-1],keys[i]if f<=b[1]then
return a[2]+(b[2]-a[2])*(f-a[1])/math.max(1,b[1]-a[1])end
end
return keys[#keys][2]end
function G.entry_lift(cc,az,top,fU)
local e=G.ENTRY[cc or 0]if e==nil then return 0 end
az=math.max(0,az or 0)if e.lift~=nil then return keyed(e.liftBy~=nil and e.liftBy[fU or 0]or e.lift,az)end
top=top or 500
if cc==G.CLIMB then
if az<e.over then
local k=az/e.over
return(top-140)+160*(1-(1-k)*(1-k))end
if az<e.drop then return top+20-(az-e.over)*2 end
if az<e.land then
local k=(az-e.drop)/(e.land-e.drop)return(top+20-(e.drop-e.over)*2)*(1-k*k)end
return 0
end
local ev=G.HANG_REACH~=nil and G.HANG_REACH[fU or 0]or 118
if cc==G.VENT then
local cH=math.max(0,top-ev)if az<e.hang then
local k=az/e.hang
return(top+10)+(cH-top-10)*(1-(1-k)*(1-k))end
if az<e.drop then
return cH-math.sin((az-e.hang)/(e.drop-e.hang)*math.pi)*6
end
if az<e.land then
local k=(az-e.drop)/(e.land-e.drop)return cH*(1-k*k)end
return 0
end
if az<e.land then
local k=(az-e.drop)/(e.land-e.drop)return(top+20)*(1-k*k)end
return 0
end
function G.entry_near(x,z,kind)
local best,c3=nil,60*60
for i,e in ipairs(OF.util.asks(OF.hordemaps,"entries")and OF.hordemaps.entries()or{})do
if kind==nil or e.kind==kind then
local dx,dz=e.x-x,e.z-z
local d=dx*dx+dz*dz
if d<c3 then best,c3=i,d end
end
end
return best
end
G.SWIPE_TELL,G.SWIPE_HIT,G.SWIPE_HIT_END,G.SWIPE_END=10,10,15,24
G.SWIPE_FROM=95
G.REACH=125
G.REACH_UP=150
G.STAND_OFF=62
G.TEAR_BACK=70
G.WINDOW_SWIPE=150
G.RADIUS,G.TALL=34,160
G.APART=70
G.DIRECT=700
G.DIRECT_EVERY=6
G.STUCK_DIST,G.STUCK_FRAMES=150,120
G.DIRECT_STUCK=360
G.FAR_CELLS,G.FAR_REACH,G.FAR_UNSEEN,G.FAR_EVERY=45,7200,240,30
G.LONELY_REACH,G.LONELY_FRAMES=1800,900
G.UNSTICK_NEAR,G.UNSTICK_FAR,G.UNSTICK_MOST=6,16,3
G.RETARGET,G.RETARGET_GAIN=90,0.6
G.CROWD_WEIGHT=0.35
G.MAX=44
G.FREEZE_FRAMES=90
G.FROST_SHOTS,G.FROST_KEEP=12,30
G.LURE_REACH=1500
G.LURES={}G.ICE={}G.DRIVER=nil
function G.driver()return G.DRIVER or OF.horde
end
function G.zombies_drive()return G.DRIVER==nil or G.DRIVER==OF.horde
end
G.KINDS=G.KINDS or{}G.KIND_BY_ID=G.KIND_BY_ID or{}
function G.register_kind(key,b3)if type(key)~="string"or type(b3)~="table"or type(b3.id)~="number"then return false end
b3.key=key
G.KINDS[key]=b3
G.KIND_BY_ID[b3.id]=b3
return true
end
G.register_kind("walker",{id=1,name="Hollow",hp=1,speed=1,damage=50,radius=34,tall=160})
local H={list={},byId={},nextId=1,boards={},tornThis={},tornAt={},streamAt=-99,fieldTurn=0,frame=0}G.host=H
function G.forget()H.list,H.byId,H.nextId={},{},1
H.pinGrace={}H.boards,H.tornThis,H.tornAt={},{},{}H.streamAt,H.fieldTurn,H.frame=-99,0,0
H.sentTo={}G.LURES={}if G.forget_heard~=nil then G.forget_heard()end
return true
end
local function ag()return OF.gamemodes.room_now()end
local function a8(x,y,z)
local f=OF.util.optional("find_floor_height",nil,x,y,z)if type(f)~="number"or f<=-10000 then return nil end
return f
end
local function cn(v)return((math.floor(v)+0x8000)%0x10000)-0x8000 end
local function bQ(dx,dz)return math.floor(math.atan(dx,dz)*0x8000/math.pi)%0x10000
end
local function dA()for _=1,250 do
local id=H.nextId
H.nextId=H.nextId%250+1
if H.byId[id]==nil then return id end
end
return nil
end
function G.alive_count()
local n=0
for _,z in ipairs(H.list)do
if z.state~=G.DEAD then n=n+1 end
end
return n
end
function G.reset_boards(dB,full)H.boards={}for index in ipairs(dB or{})do H.boards[index]=full or OF.hordemaps.BOARDS end
return#H.boards
end
function G.boards(index)return H.boards[index]end
function G.set_boards(index,n)if H.boards[index]==nil then return false end
H.boards[index]=math.max(0,math.min(OF.hordemaps.BOARDS,n))return true
end
function G.new_round()H.tornThis={}return true
end
function G.take_torn(index)
local n=H.tornThis[index]or 0
if n<=0 then return false end
H.tornThis[index]=n-1
return true
end
G.PACE_SHARE,G.DAMAGE_SHARE=0.87,0.7
function G.spawn(aq)if not OF.gamemodes.room_hand()then return nil end
aq=aq or{}if#H.list>=G.MAX then return nil end
local kind=G.KINDS[aq.kind or"walker"]or G.KINDS.walker
local id=dA()if id==nil then return nil end
local dC=OF.hordemaps.windows()or{}
local w=aq.window~=nil and dC[aq.window]or nil
local x,y,z=aq.x,aq.y,aq.z
if w~=nil then x,y,z=w.ox,w.oy or w.y,w.oz end
local e=aq.entry~=nil and OF.hordemaps.entries()[aq.entry]or nil
if e~=nil then x,y,z=e.x,e.y,e.z end
if x==nil then return nil end
local dD=type(kind.hp_scale)=="function"and(tonumber(kind.hp_scale())or 1)or 1
local hp=math.max(1,math.floor((aq.hp or 150)*(kind.hp or 1)*dD))
local bB={id=id,kind=kind.key,kindId=kind.id,x=x,y=y,z=z,yaw=0,state=G.RISE,t=0,hp=hp,maxHp=hp,speed=(aq.speed or 8)*(kind.speed or 1)*G.PACE_SHARE,win=aq.window,target=nil,retargetAt=0,atk=0,hitsBy={},stuckX=x,stuckZ=z,stuckAt=H.frame,seenAt=H.frame,campAt=0,directAt=0,direct=false,damage=math.floor((kind.damage or 50)*G.DAMAGE_SHARE+0.5),radius=kind.radius or G.RADIUS,tall=kind.tall or G.TALL}if w~=nil then bB.yaw=w.yaw or 0 end
if e~=nil then
bB.state=e.kind=="riser"and G.EMERGE or(e.kind=="vent"and G.VENT
or(e.kind=="wade"and G.WADE or(e.kind=="vault"and G.CLIMB or G.CEIL)))bB.yaw,bB.entry,bB.win=e.yaw or 0,aq.entry,nil
end
H.byId[id]=bB
table.insert(H.list,bB)return bB
end
local function remove(c4)if c4.pin~=nil then G.unpin(c4,"gone")end
H.byId[c4.id]=nil
for at,other in ipairs(H.list)do
if other==c4 then table.remove(H.list,at)break end
end
end
function G.recycle(c5)if c5==nil or H.byId[c5.id]==nil then return false end
remove(c5)
local e_=G.driver()if OF.util.asks(e_,"zombie_recycled")then e_.zombie_recycled(c5)end
return true
end
G.DAMAGE_SCALES=G.DAMAGE_SCALES or{}G.LEGS_SHARE,G.LEGS_CHANCE,G.CRAWL_PACE,G.LEGLESS=0.55,0.3,6,100
G.CRAWL_REACH=0.5
G.CRAWL_TALL=70
function G.legs_go(ba,fd)if ba==nil or ba.legless or ba.state==G.DEAD or ba.kind~="walker"then return false end
if(ba.legDmg or 0)<ba.maxHp*G.LEGS_SHARE then return false end
ba.legRolled=true
if(fd or math.random())>=G.LEGS_CHANCE then return false end
ba.legless=true
ba.speed=G.CRAWL_PACE
return true
end
G.PART_ID=1000
function G.damage(id,P,gi,aU,c6,aT)if(tonumber(id)or 0)>G.PART_ID then
local owner=H.byId[id-G.PART_ID]
local pk=owner~=nil and G.KINDS[owner.kind]or nil
if pk==nil or type(pk.part_damage)~="function"or owner.state==G.DEAD then return nil end
P=math.max(0,math.floor(tonumber(P)or 0))if P<=0 then return nil end
local ok,fe=pcall(pk.part_damage,owner,P,gi,aU,c6,aT==true)return ok and fe or nil
end
local R=H.byId[id]if R==nil or R.state==G.DEAD or not G.can_hit(R.state,R.t)then return nil end
P=math.max(0,math.floor(tonumber(P)or 0))if P<=0 then return nil end
for _,fn in ipairs(G.DAMAGE_SCALES)do
local ok,f=pcall(fn,R,P,gi,aU,aT)if ok and type(f)=="number"then P=math.floor(P*f)end
end
local aV=G.KINDS[R.kind]if aV~=nil and type(aV.damage_scale)=="function"then
local ok,f=pcall(aV.damage_scale,R,P,gi,aU,aT==true)if ok and type(f)=="number"then P=math.max(0,math.floor(P*f+0.5))end
end
R.hp=R.hp-P
local aL=R.hp<=0
local bn=G.KINDS[R.kind]if bn~=nil and type(bn.on_hit)=="function"then
pcall(bn.on_hit,R,P,gi,aU,aT==true,aL)end
if not aL and(aU=="legs"or aU=="feet")then
R.legDmg=(R.legDmg or 0)+P
if not R.legRolled then G.legs_go(R)end
end
if aL then
R.hp=0
R.state,R.t=G.DEAD,0
R.killedBy,R.killZone,R.killMelee=gi,aU,aT==true
end
if R.pin~=nil then
R.pin.took=(R.pin.took or 0)+P
if aL then
G.unpin(R,"killed")elseif aT and gi~=R.pin.gi then
G.unpin(R,"knife")elseif R.pin.took>=(R.pin.breakAt or G.PIN_BREAK)then
G.unpin(R,"hurt")end
end
local e0=G.driver()if OF.util.asks(e0,"zombie_hit")then
e0.zombie_hit(gi,R,aL,aU,c6 or 1,aT==true)end
return aL and"kill"or"hit"end
G.PIN_FRAMES,G.PIN_BREAK,G.PIN_GRACE,G.PIN_DPS=90,40,60,12
G.PIN_STYLE=100
H.pinGrace=H.pinGrace or{}
function G.pinned_by(gO)for _,dO in ipairs(H.list)do
if dO.pin~=nil and dO.pin.gi==gO then return dO end
end
return nil
end
function G.pin_ok(ff)if ff==nil or G.pinned_by(ff)~=nil then return false end
return H.frame>=(H.pinGrace[ff]or-1)end
function G.pin(bR,fV,bo)if bR==nil or H.byId[bR.id]~=bR or bR.state==G.DEAD or not G.pin_ok(fV)then return false end
bo=bo or{}bR.pin={gi=fV,style=math.max(0,math.min(9,math.floor(bo.style or 0))),at=H.frame,frames=bo.frames or G.PIN_FRAMES,breakAt=bo.breakAt or G.PIN_BREAK,dps=bo.dps or G.PIN_DPS,took=0}bR.state,bR.t=G.PIN,0
return true
end
function G.unpin(aE,why)if aE==nil or aE.pin==nil then return false end
local gP=aE.pin.gi
aE.pin=nil
H.pinGrace[gP]=H.frame+G.PIN_GRACE
local kind=G.KINDS[aE.kind]if kind~=nil and type(kind.on_unpin)=="function"then pcall(kind.on_unpin,aE,why)end
if aE.state==G.PIN then
aE.state,aE.t=G.CHASE,0
aE.stuckX,aE.stuckZ,aE.stuckAt=aE.x,aE.z,H.frame
end
return true
end
function G.free(gQ,why)
local e1=G.pinned_by(gQ)if e1==nil then return false end
return G.unpin(e1,why or"free")end
local function bb(players)for _,dP in ipairs(H.list)do
local c7=dP.pin
if c7~=nil then
local here=false
for _,t in ipairs(players)do
if t.gi==c7.gi then here=true break end
end
if not here then
G.unpin(dP,"down")elseif H.frame-c7.at>=c7.frames then
G.unpin(dP,"time")end
end
end
end
G.pins_frame=bb
function G.pin_code(c8)if c8==nil or c8.gi==nil then return 0 end
return(c8.style or 0)*G.PIN_STYLE+c8.gi+1
end
local function targets()
local out={}
local e2=G.driver()for _,entry in ipairs(OF.util.connected_players())do
local fg=entry.localIndex
local ok=true
if OF.util.asks(e2,"targetable")then ok=e2.targetable(fg)end
local m=gMarioStates[fg]if ok and m~=nil and m.pos~=nil and entry.np~=nil then
local dQ=m.pos
local t={li=fg,gi=entry.np.globalIndex,m=m,x=dQ.x,y=dQ.y,z=dQ.z}out[#out+1]=t
out.byGi=out.byGi or{}out.byGi[t.gi]=t
end
end
return out
end
G.targets=targets
local function ah(gR)return"p"..tostring(gR)end
local function co(cp,t)
local f=OF.hordemaps.field(ah(t.gi))
local cI=OF.hordemaps.cell_of(cp.x,cp.y,cp.z)if f~=nil and cI~=nil and f.dist[cI]~=nil then return f.dist[cI]+1 end
local dx,dz=t.m.pos.x-cp.x,t.m.pos.z-cp.z
return math.sqrt(dx*dx+dz*dz)/OF.hordemaps.CELL+1
end
function G.pick_target(dR,list,load)
local best,aF,current=nil,nil,nil
for _,t in ipairs(list)do
local score=co(dR,t)*(1+G.CROWD_WEIGHT*(load[t.gi]or 0))if t.gi==dR.target then current=score end
if aF==nil or score<aF then best,aF=t,score end
end
if best==nil then return nil end
if current~=nil and aF>current*G.RETARGET_GAIN then return dR.target end
return best.gi
end
local function aW(dS,list)if dS.target==nil then return nil end
if list.byGi~=nil then return list.byGi[dS.target]end
for _,t in ipairs(list)do
if t.gi==dS.target then return t end
end
return nil
end
G.HOP_UP,G.HOP_AHEAD,G.HOP_FRAMES,G.HOP_ARC=180,70,9,40
function G.hop_from(aG,dx,dz,d,ty)if aG.legless or aG.hop~=nil or ty==nil then return false end
local dT=ty-aG.y
if dT<=95 or dT>G.HOP_UP+40 then return false end
local k=d<=G.HOP_AHEAD and 1 or G.HOP_AHEAD/d
local ew,ey=dx*k,dz*k
local fW,fX=aG.x+ew,aG.z+ey
local top=a8(fW,aG.y+G.HOP_UP+20,fX)if top==nil or top-aG.y<=95 or top-aG.y>G.HOP_UP or math.abs(top-ty)>120 then
return false
end
if ew*ew+ey*ey>1 then
local e3=OF.util.optional("collision_find_surface_on_ray",nil,aG.x,top+60,aG.z,ew,0,ey)if e3~=nil and e3.surface~=nil then return false end
end
aG.hop={t=0,x0=aG.x,y0=aG.y,z0=aG.z,x1=fW,y1=top,z1=fX}return true
end
local function bS(a4)
local h=a4.hop
h.t=h.t+1
local u=math.min(1,h.t/G.HOP_FRAMES)
local gS,gT=a4.x,a4.z
a4.x,a4.z=h.x0+(h.x1-h.x0)*u,h.z0+(h.z1-h.z0)*u
a4.y=h.y0+(h.y1-h.y0)*u+math.sin(u*math.pi)*G.HOP_ARC
if u>=1 then
a4.y=h.y1
a4.hop=nil
end
return math.sqrt((a4.x-gS)^2+(a4.z-gT)^2)end
local function ad(av,gU,fY,gV,speed,dE)if av.hop~=nil then return bS(av)end
local dx,dz=gU-av.x,gV-av.z
local d=math.sqrt(dx*dx+dz*dz)if d<=G.HOP_AHEAD+120 and G.hop_from(av,dx,dz,math.max(d,0.001),fY)then
return bS(av)end
if d<1 then return 0 end
local k=math.min(speed,d)/d
local ez,eA=dx*k,dz*k
av.yaw=bQ(dx,dz)for n=1,3 do
local eB=n==3 and 0 or ez
local eC=n==2 and 0 or eA
local nx,nz=av.x+eB,av.z+eC
if eB~=0 or eC~=0 then
local ny=a8(nx,av.y+90,nz)if ny==nil then ny=fY or av.y end
if ny-av.y<=95 and av.y-ny<=400
and(dE or OF.hordemaps.clear_between(av.x,av.y,av.z,nx,ny,nz))then
av.x,av.y,av.z=nx,ny,nz
return math.sqrt(eB*eB+eC*eC)end
end
end
return 0
end
G.step_toward=ad
G.BUCKET=140
local aA={z={},p={}}
local bI={-65537,-65536,-65535,-1,0,1,65535,65536,65537}
local function bd(x,z)return math.floor(x/G.BUCKET)*65536+math.floor(z/G.BUCKET)end
local function aX(into)for k,b in pairs(into)do
if b[1]==nil then
b.idle=(b.idle or 0)+1
if b.idle>30 then into[k]=nil end
else
b.idle=0
for i=#b,1,-1 do b[i]=nil end
end
end
end
local function put(into,key,v)
local b=into[key]if b==nil then b={}into[key]=b end
b[#b+1]=v
end
local function a5(list,players)aX(aA.z)aX(aA.p)for i=1,#list do
local b4=list[i]b4.bucket,b4.order=bd(b4.x,b4.z),i
put(aA.z,b4.bucket,b4)end
for i=1,#players do
local t=players[i]t.order=i
put(aA.p,bd(t.x or t.m.pos.x,t.z or t.m.pos.z),t)end
end
local near={}
local function cq(into,fh)
local n=0
for k=1,9 do
local b=into[fh+bI[k]]if b~=nil then
for i=1,#b do
local v=b[i]
local at=n
while at>0 and near[at].order>v.order do
near[at+1]=near[at]at=at-1
end
near[at+1]=v
n=n+1
end
end
end
return n
end
G.bucket_fill=a5
local function bf(X,list,players)
local bK=G.APART
local cr=bK*bK
local dU=G.DEAD
local cJ=X.bucket
if cJ~=nil then
local n=cq(aA.z,cJ)for i=1,n do
local other=near[i]if other~=X and other.state~=dU then
local dx,dz=X.x-other.x,X.z-other.z
local fi=dx*dx+dz*dz
if fi<cr and fi>0.01 and math.abs(X.y-other.y)<120 then
local d=math.sqrt(fi)
local dV=(bK-d)*0.25
X.x,X.z=X.x+dx/d*dV,X.z+dz/d*dV
end
end
end
local off=G.STAND_OFF
n=cq(aA.p,cJ)for i=1,n do
local t=near[i]
local fZ,f_=t.x or t.m.pos.x,t.z or t.m.pos.z
local dx,dz=X.x-fZ,X.z-f_
local fj=dx*dx+dz*dz
if fj<off*off and fj>0.01 and math.abs(X.y-(t.y or t.m.pos.y))<150 then
local d=math.sqrt(fj)X.x,X.z=fZ+dx/d*off,f_+dz/d*off
end
end
return
end
for i=1,#list do
local other=list[i]if other~=X and other.state~=dU then
local dx,dz=X.x-other.x,X.z-other.z
local fk=dx*dx+dz*dz
if fk<cr and fk>0.01 and math.abs(X.y-other.y)<120 then
local d=math.sqrt(fk)
local dW=(bK-d)*0.25
X.x,X.z=X.x+dx/d*dW,X.z+dz/d*dW
end
end
end
local off=G.STAND_OFF
for i=1,#players do
local t=players[i]
local f0,f1=t.x or t.m.pos.x,t.z or t.m.pos.z
local dx,dz=X.x-f0,X.z-f1
local fl=dx*dx+dz*dz
if fl<off*off and fl>0.01 and math.abs(X.y-(t.y or t.m.pos.y))<150 then
local d=math.sqrt(fl)X.x,X.z=f0+dx/d*off,f1+dz/d*off
end
end
end
G.keep_apart=bf
local function cK(c9,t)
local dy=t.m.pos.y-c9.y
if math.abs(dy)>150 then return false end
return OF.hordemaps.clear_between(c9.x,c9.y,c9.z,t.m.pos.x,t.m.pos.y,t.m.pos.z)end
local function bg(ay,t)
local px,py,pz=t.x or t.m.pos.x,t.y or t.m.pos.y,t.z or t.m.pos.z
local dx,dz=px-ay.x,pz-ay.z
local d=math.sqrt(dx*dx+dz*dz)if H.frame>=ay.directAt then
ay.directAt=H.frame+G.DIRECT_EVERY
ay.direct=d<=G.DIRECT and cK(ay,t)end
if ay.direct then return ad(ay,px,py,pz,ay.speed,true),d end
if OF.hordemaps.cell_count()==0 then return ad(ay,px,py,pz,ay.speed),d end
local fm=OF.hordemaps.cell_of(ay.x,ay.y,ay.z)
local bT=OF.hordemaps.next_step(ah(t.gi),fm)if bT~=nil then
local c=OF.hordemaps.cell(bT)return ad(ay,c.x,c.y,c.z,ay.speed,true),d
end
return ad(ay,px,py,pz,ay.speed),d
end
local function aY(w)
local back=G.TEAR_BACK+math.max(0,tonumber(w.depth)or 0)return w.x-sins(w.yaw or 0)*back,w.y,w.z-coss(w.yaw or 0)*back
end
G.tear_spot=aY
function G.tear_every(round)return math.floor(math.max(0.7,1.5-0.05*(round or 1))*30)end
local function bh(x,y,z,da,players)for _,t in ipairs(players)do
local dx,dy,dz=(t.x or t.m.pos.x)-x,(t.y or t.m.pos.y)-y,(t.z or t.m.pos.z)-z
if dx*dx+dz*dz<=da*da and math.abs(dy)<G.REACH_UP then return t end
end
return nil
end
local function aJ(cs,back)cs.state,cs.t=G.SWIPE,0
cs.after=back
cs.atk=(cs.atk+1)%200
end
function G.freeze(id)
local ct=H.byId[id]if ct==nil or ct.state==G.DEAD or ct.state==G.RISE then return false end
local f2=G.KINDS[ct.kind]if f2~=nil and f2.boss then return false end
ct.frozenTo=H.frame+G.FREEZE_FRAMES
return true
end
G.LURES_MOST=3
local function aK(i)
local l=table.remove(G.LURES,i)if l~=nil and OF.util.asks(OF.hordemaps,"forget_field")then OF.hordemaps.forget_field(ah(l.gi))end
return l
end
G.retire_lure=aK
function G.add_lure(x,y,z,frames,eD)if not OF.gamemodes.room_hand()then return nil end
while#G.LURES>=G.LURES_MOST do aK(1)end
H.lureSeq=(H.lureSeq or 0)+1
local key="lure"..H.lureSeq
local fo={gi=key,x=x,y=y,z=z,to=H.frame+(frames or 180),m={pos={x=x,y=y,z=z}},reach=eD}G.LURES[#G.LURES+1]=fo
local dX=OF.hordemaps.cell_count()>0 and OF.hordemaps.cell_of(x,y,z)or nil
if dX~=nil then OF.hordemaps.flow_to(ah(key),dX,H.frame)end
return key
end
local function a9(e4)
local best,cd=nil,nil
for i=#G.LURES,1,-1 do
local l=G.LURES[i]if H.frame>=l.to then
aK(i)else
local dx,dz=l.x-e4.x,l.z-e4.z
local d=dx*dx+dz*dz
local r=l.reach or G.LURE_REACH
if d<=r*r and(cd==nil or d<cd)then best,cd=l,d end
end
end
return best
end
G.lure_for=a9
local function a6(x,y,z)
local e5=G.driver()if OF.util.asks(e5,"seen")then return e5.seen(x,y,z)end
return false
end
G.SPOT_TRIES=12
function G.spot_near(t,fp)
local f=t~=nil and OF.hordemaps.field(ah(t.gi))or nil
if f==nil then return nil end
local near,e6=G.UNSTICK_NEAR,G.UNSTICK_FAR
local f3=(near+e6)/2
local list={}for index=1,OF.hordemaps.cell_count()do
local d=f.dist[index]if d~=nil and d>=near and d<=e6 then
list[#list+1]={index=index,score=math.abs(d-f3)+((index*7919+(fp or 0)*104729)%97)/25}end
end
table.sort(list,function(a,b)if a.score~=b.score then return a.score<b.score end
return a.index<b.index
end)for i=1,math.min(#list,G.SPOT_TRIES)do
local c=OF.hordemaps.cell(list[i].index)if c~=nil and not a6(c.x,c.y+80,c.z)then return c end
end
return nil
end
function G.unstick(ab,players)ab.unsticks=(ab.unsticks or 0)+1
if ab.unsticks>G.UNSTICK_MOST then return false end
local t=aW(ab,players)if t==nil then
local ce=nil
for _,p in ipairs(players)do
local d=(p.m.pos.x-ab.x)^2+(p.m.pos.z-ab.z)^2
if ce==nil or d<ce then t,ce=p,d end
end
end
local c=G.spot_near(t,ab.id+ab.unsticks)if c==nil then return false end
ab.x,ab.y,ab.z=c.x,c.y,c.z
ab.state,ab.t,ab.win=G.CHASE,0,nil
ab.target=t~=nil and t.gi or ab.target
ab.stuckX,ab.stuckZ,ab.stuckAt,ab.lonelyAt=ab.x,ab.z,H.frame,H.frame
ab.direct,ab.directAt=false,H.frame
ab.stuck=nil
return true
end
function G.far_from_all(bC,players)if#players==0 then return false end
local world=G.zombies_drive()and OF.hzworld or nil
if world~=nil and type(world.island_far)=="function"and world.island_far(bC.x,bC.y,bC.z)then
return true
end
local dY=OF.hordemaps.cell_count()>0 and OF.hordemaps.cell_of(bC.x,bC.y,bC.z)or nil
for _,t in ipairs(players)do
local f=dY~=nil and OF.hordemaps.field(ah(t.gi))or nil
local d=f~=nil and f.dist[dY]or nil
if d~=nil then
if d<=G.FAR_CELLS then return false end
else
local dx,dz=t.m.pos.x-bC.x,t.m.pos.z-bC.z
if dx*dx+dz*dz<=G.FAR_REACH*G.FAR_REACH then return false end
end
end
return true
end
local function bJ(db,f4)if(f4.left or 0)==0 and G.alive_count()<=2 then return false end
if not G.zombies_drive()then return true end
if db.kind~="walker"and OF.hordekinds~=nil and type(OF.hordekinds.special_now)=="function"and OF.hordekinds.special_now()then return false end
local W=OF.hzworld
if W~=nil and W.activeRooms~=nil and type(W.rooms_at)=="function"then
for _,room in ipairs(W.rooms_at(db.x,db.y,db.z))do
if W.activeRooms[room]then return false end
end
end
return true
end
local function a7(e7,players)
local dZ=G.LONELY_REACH*G.LONELY_REACH
for i=1,#players do
local t=players[i]
local dx,dz=(t.x or t.m.pos.x)-e7.x,(t.z or t.m.pos.z)-e7.z
if dx*dx+dz*dz<=dZ then return true end
end
return false
end
G.WARDS=G.WARDS or{}
function G.blocked(x,z)for _,b in ipairs(G.WARDS)do
local dx,dz=x-b.x,z-b.z
if dx*dx+dz*dz<b.r*b.r then return true end
end
return false
end
function G.no_walk(x,y,z)if G.blocked(x,z)then return true end
local world=G.zombies_drive()and OF.hzworld or nil
return world~=nil and type(world.no_walk)=="function"and world.no_walk(x,y,z)==true
end
function G.host_frame(b5)if not OF.gamemodes.room_hand()then return false end
b5=b5 or{}H.frame=H.frame+1
local players=targets()if#players>0 and OF.hordemaps.cell_count()>0 then
H.fieldTurn=H.fieldTurn%#players+1
local t=players[H.fieldTurn]
local d_=OF.hordemaps.cell_of(t.m.pos.x,t.m.pos.y,t.m.pos.z)if d_~=nil then OF.hordemaps.flow_to(ah(t.gi),d_,H.frame)end
end
local load={}for _,dc in ipairs(H.list)do
if dc.target~=nil and dc.state~=G.DEAD then
load[dc.target]=(load[dc.target]or 0)+1
end
end
local bp=OF.hordemaps.windows()or{}
local cL={}a5(H.list,players)for _,J in ipairs(H.list)do
if J.frozenTo~=nil then
if H.frame<J.frozenTo and J.state~=G.DEAD then goto continue end
J.frozenTo=nil
end
J.t=J.t+1
local st=J.state
local ox,oy,oz=J.x,J.y,J.z
if st==G.DEAD then
if J.t>G.STREAM_EVERY*3 then cL[#cL+1]=J end
elseif st==G.RISE then
if J.t>=G.RISE_FRAMES then
J.state,J.t=J.win~=nil and G.APPROACH or G.CHASE,0
end
elseif G.ENTRY[st]~=nil then
if J.t>=G.ENTRY[st].frames then
J.state,J.t=G.CHASE,0
J.stuckX,J.stuckZ,J.stuckAt=J.x,J.z,H.frame
end
elseif st==G.APPROACH then
local w=bp[J.win or 0]if w==nil then
J.state,J.t=G.CHASE,0
else
local tx,f5,tz=aY(w)ad(J,tx,f5,tz,J.speed,true)
local dx,dz=tx-J.x,tz-J.z
local sx,sz=J.x-J.stuckX,J.z-J.stuckZ
if sx*sx+sz*sz>=G.STUCK_DIST*G.STUCK_DIST then
J.stuckX,J.stuckZ,J.stuckAt=J.x,J.z,H.frame
elseif H.frame-J.stuckAt>G.STUCK_FRAMES then
J.x,J.y,J.z=tx,f5,tz
dx,dz=0,0
end
if dx*dx+dz*dz<30*30 then
J.yaw=w.yaw or J.yaw
J.state,J.t,J.campAt=G.TEAR,0,H.frame
J.tearFrom=H.frame
end
end
elseif st==G.TEAR then
J.campedFor=H.frame-(J.tearFrom or H.frame)
local w=bp[J.win or 0]
local boards=H.boards[J.win or 0]or 0
if w==nil or boards<=0 then
J.state,J.t=G.VAULT,0
else
local near=bh(w.x,w.y,w.z,G.WINDOW_SWIPE,players)if near~=nil then
J.target=near.gi
aJ(J,G.TEAR)elseif J.t>=G.tear_every(b5.round)then
J.t=0
H.boards[J.win]=boards-1
H.tornThis[J.win]=(H.tornThis[J.win]or 0)+1
H.tornAt[J.win]=H.frame
J.campAt=H.frame
local e8=G.driver()if OF.util.asks(e8,"board_torn")then e8.board_torn(J.win,H.boards[J.win])end
end
end
elseif st==G.VAULT then
local w=bp[J.win or 0]if w~=nil then
local gW,gX=w.x+sins(w.yaw or 0)*90,w.z+coss(w.yaw or 0)*90
local k=1/math.max(1,G.VAULT_FRAMES-J.t+1)J.x,J.z=J.x+(gW-J.x)*k,J.z+(gX-J.z)*k
J.y=a8(J.x,w.y+90,J.z)or w.y
end
if J.t>=G.VAULT_FRAMES then
J.state,J.t=G.CHASE,0
J.stuckX,J.stuckZ,J.stuckAt=J.x,J.z,H.frame
end
elseif st==G.SWIPE then
if J.t>=G.SWIPE_END then
J.state,J.t=J.after or G.CHASE,0
end
elseif st==G.CHASE and#G.LURES>0 and a9(J)~=nil then
local l=a9(J)
local _,d=bg(J,l)if d~=nil and d<=G.SWIPE_FROM then
J.yaw=bQ(l.x-J.x,l.z-J.z)if J.t%40==0 then aJ(J,G.CHASE)end
end
J.stuckX,J.stuckZ,J.stuckAt=J.x,J.z,H.frame
elseif st==G.CHASE then
if H.frame>=J.retargetAt or aW(J,players)==nil then
J.retargetAt=H.frame+G.RETARGET
local old=J.target
if old~=nil and load[old]~=nil then load[old]=load[old]-1 end
J.target=G.pick_target(J,players,load)if J.target~=nil then load[J.target]=(load[J.target]or 0)+1 end
end
local t=aW(J,players)if t~=nil then
local _,d=bg(J,t)
local from=J.legless and G.SWIPE_FROM*G.CRAWL_REACH or G.SWIPE_FROM
if d~=nil and d<=from and math.abs(t.m.pos.y-J.y)<G.REACH_UP and J.hop==nil then
J.yaw=bQ(t.m.pos.x-J.x,t.m.pos.z-J.z)aJ(J,G.CHASE)end
end
local f6,f7=J.x-J.stuckX,J.z-J.stuckZ
if f6*f6+f7*f7>=G.STUCK_DIST*G.STUCK_DIST or t==nil
or(J.state==G.SWIPE)then
J.stuckX,J.stuckZ,J.stuckAt=J.x,J.z,H.frame
elseif H.frame-J.stuckAt>(J.direct and G.DIRECT_STUCK or G.STUCK_FRAMES)then
J.stuck=true
end
if H.frame-(J.lonelyAt or H.frame)>G.LONELY_FRAMES then
if a7(J,players)then J.lonelyAt=H.frame else J.stuck=true end
elseif(H.frame+J.id)%4==0 and a7(J,players)then
J.lonelyAt=H.frame
end
J.lonelyAt=J.lonelyAt or H.frame
end
if J.state==G.CHASE or J.state==G.APPROACH then
bf(J,H.list,players)end
if(J.state==G.CHASE or J.state==G.APPROACH or J.state==G.TEAR)and(H.frame+J.id)%G.FAR_EVERY==0 then
if not G.far_from_all(J,players)or a6(J.x,J.y+80,J.z)then
J.seenAt=H.frame
elseif H.frame-(J.seenAt or H.frame)>=G.FAR_UNSEEN and bJ(J,b5)then
J.far=true
end
end
if(J.state==G.CHASE or J.state==G.APPROACH)and(J.x~=ox or J.z~=oz)and G.no_walk(J.x,J.y,J.z)and not G.no_walk(ox,oy,oz)then
J.x,J.y,J.z=ox,oy,oz
if J.hop~=nil then J.hop=nil end
J.stuckX,J.stuckZ,J.stuckAt,J.lonelyAt=ox,oz,H.frame,H.frame
end
local kind=G.KINDS[J.kind]if kind~=nil and type(kind.think)=="function"then pcall(kind.think,J,b5)end::continue::end
bb(players)for _,f8 in ipairs(cL)do remove(f8)end
for i=#H.list,1,-1 do
local cu=H.list[i]if cu.far then
G.recycle(cu)elseif cu.stuck and not G.unstick(cu,players)then
G.recycle(cu)end
end
if H.frame-H.streamAt>=G.STREAM_EVERY then
H.streamAt=H.frame
G.send(b5)end
return true
end
function G.pack(bD)bD=bD or{}
local rows={}rows[#rows+1]=string.format("1 %.0f %.0f %.0f %.0f %.0f",bD.round or 0,bD.phase or 0,G.alive_count(),bD.left or 0,H.frame or 0)
local b={"2"}for index=1,#H.boards do b[#b+1]=tostring(H.boards[index]or 0)end
rows[#rows+1]=table.concat(b," ")if type(bD.points)=="table"and#bD.points>0 then
rows[#rows+1]="3 "..table.concat(bD.points," ")end
local eE=#rows
for _,aH in ipairs(H.list)do
local row=string.format("0 %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",aH.id,math.floor(aH.x),math.floor(aH.y),math.floor(aH.z),math.floor((aH.yaw or 0)/256)%256,aH.state,math.min(aH.t,999),math.floor(100*aH.hp/math.max(1,aH.maxHp)),(aH.kindId or 1)+(aH.legless and G.LEGLESS or 0),aH.atk or 0)
local b6,mark=G.pin_code(aH.pin),math.floor(aH.mark or 0)if b6~=0 or mark~=0 then row=row..string.format(" %.0f %.0f",b6,mark)end
rows[#rows+1]=row
end
return table.concat(rows,";"),rows,eE
end
function G.parts(text)
local parts={}for at=1,#text,250 do parts[#parts+1]=string.sub(text,at,at+249)end
return parts
end
G.CULL={REACH=7000,BAND=800,UP=6}
function G.guest_rows(list,x,y,z,cM)
local C=G.CULL
local d0,eF=C.REACH*C.REACH,(C.REACH+C.BAND)*(C.REACH+C.BAND)
local pick={}for k,b7 in ipairs(list)do
local dx,dy,dz=b7.x-x,(b7.y-y)*C.UP,b7.z-z
local f9=dx*dx+dy*dy+dz*dz
local was=cM[b7.id]==true
if f9<=d0 or(was and f9<=eF)then
pick[#pick+1]=k
cM[b7.id]=true
elseif was then
cM[b7.id]=nil
end
end
return pick
end
function G.row_bytes(row)return string.sub(OF.traffic.text_pack(row,nil," "),2)end
function G.guest_body(d1,pick)
local out={}
OF.traffic.varint_put(out,#pick)for _,k in ipairs(pick)do out[#out+1]=d1[k]end
return table.concat(out)end
function G.send(ga)
local text,rows,dd=G.pack(ga)G.ownText=text
if OF.gamemodes==nil or type(OF.gamemodes.stream_send)~="function"then return text end
H.sentTo=H.sentTo or{}
local bi,shared=nil,{}
local count=#H.list
local function per(i,fq)
local eG,m=gNetworkPlayers[i],gMarioStates[i]if eG==nil or m==nil or m.pos==nil or count==0 then return nil end
local d2=G.driver()if d2==nil or type(d2.targetable)~="function"or not d2.targetable(i)then
H.sentTo[eG.globalIndex]=nil
return nil
end
local d3=H.sentTo[eG.globalIndex]or{}H.sentTo[eG.globalIndex]=d3
local cf=G.guest_rows(H.list,m.pos.x,m.pos.y,m.pos.z,d3)if#cf==count then return nil end
local pick={}for k=1,dd do pick[k]=k end
for _,k in ipairs(cf)do pick[#pick+1]=dd+k end
local key=table.concat(cf,",")
local g=shared[key]if g==nil then
local chosen={}for n,k in ipairs(pick)do chosen[n]=rows[k]end
local cv=table.concat(chosen,";")g={joined=cv,parts=G.parts(cv)}if fq~=nil then
if bi==nil then
bi={}for k,row in ipairs(rows)do bi[k]=G.row_bytes(row)end
end
g.body=G.guest_body(bi,pick)end
shared[key]=g
end
return g
end
OF.gamemodes.stream_send(G.STREAM_KEY,G.parts(text),per)return text
end
local bq={}
function G.fan(bU)if type(bU)~="string"or bU==""then return nil end
local rows,list,bL={},{},0
for row in string.gmatch(bU,"[^;]+")do
rows[#rows+1]=row
if string.sub(row,1,2)=="0 "then
local id,x,y,z=string.match(row,"^0 (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+)")list[#list+1]={id=tonumber(id)or 0,x=tonumber(x)or 0,y=tonumber(y)or 0,z=tonumber(z)or 0}elseif#list==0 then
bL=bL+1
else
return nil
end
end
local count=#list
if count==0 then return nil end
local bj,shared=nil,{}return function(i,fs)
local eH,m=gNetworkPlayers[i],gMarioStates[i]if eH==nil or m==nil or m.pos==nil then return nil end
if OF.horde==nil or type(OF.horde.targetable)~="function"or not OF.horde.targetable(i)then
bq[eH.globalIndex]=nil
return nil
end
local d4=bq[eH.globalIndex]or{}bq[eH.globalIndex]=d4
local cg=G.guest_rows(list,m.pos.x,m.pos.y,m.pos.z,d4)if#cg==count then return nil end
local pick={}for k=1,bL do pick[k]=k end
for _,k in ipairs(cg)do pick[#pick+1]=bL+k end
local key=table.concat(cg,",")
local g=shared[key]if g==nil then
local chosen={}for n,k in ipairs(pick)do chosen[n]=rows[k]end
local text=table.concat(chosen,";")g={joined=text,parts=G.parts(text)}if fs~=nil then
if bj==nil then
bj={}for k,row in ipairs(rows)do bj[k]=G.row_bytes(row)end
end
g.body=G.guest_body(bj,pick)end
shared[key]=g
end
return g
end
end
function G.end_stream()G.ownText=nil
if OF.gamemodes.room_hand()and OF.gamemodes~=nil and type(OF.gamemodes.stream_send)=="function"then
OF.gamemodes.stream_send(G.STREAM_KEY,nil)end
end
if OF.gamemodes~=nil and type(OF.gamemodes.stream_codec)=="function"then
OF.gamemodes.stream_codec(G.STREAM_KEY,G.STREAM_ID,{rows=";",fields=" "})end
local dF={}
local function bV(out,v,n,de)if v[1]==0 and n>=11 then
local b8=v[10]>=G.LEGLESS
local d5=#out.list+1
local z=de~=nil and de[d5]or nil
if z==nil then z={}end
z.id,z.x,z.y,z.z=v[2],v[3],v[4],v[5]z.yaw,z.state,z.t,z.hp=v[6]*256,v[7],v[8],v[9]z.kind=b8 and v[10]-G.LEGLESS or v[10]z.atk,z.legless=v[11],b8
local a2=n>=12 and v[12]or 0
z.pinGi=a2>0 and(a2-1)%G.PIN_STYLE or nil
z.pinStyle=a2>0 and math.floor((a2-1)/G.PIN_STYLE)or nil
z.mark=n>=13 and v[13]or 0
out.list[d5]=z
elseif v[1]==1 then
out.round,out.phase,out.alive,out.left=v[2],v[3],v[4],v[5]out.frame=n>=6 and v[6]or nil
elseif v[1]==2 then
for i=2,n do out.boards[i-1]=v[i]end
elseif v[1]==3 then
for i=2,n-1,2 do out.points[v[i]]=v[i+1]end
end
end
function G.unpack(text,old)
local out={boards={},points={},list={}}if type(text)~="string"or text==""then return out end
local df=type(old)=="table"and type(old.list)=="table"and old.list or nil
local v,n=dF,0
for word,gb in string.gmatch(text,"([^ ;]+)([ ;]?)")do
n=n+1
v[n]=tonumber(word)or 0
if gb~=" "then
bV(out,v,n,df)n=0
end
end
if n>0 then bV(out,v,n,df)end
return out
end
local aB={text=nil,data=nil,at=0}
local br=nil
function G.latest()
local text=G.ownText
if not OF.gamemodes.room_hand()or text==nil then
text=OF.gamemodes~=nil and type(OF.gamemodes.stream_read)=="function"and OF.gamemodes.stream_read(G.STREAM_KEY)or nil
end
if text~=aB.text then
aB.text=text
aB.data=G.unpack(text,aB.data)aB.at=ag()end
if aB.data==nil then
br=br or G.unpack(nil)return br,aB.at
end
return aB.data,aB.at
end
local ae={}
local bE=-99
function G.note_hit(id,d6,bs,eI,dg)
local p=ae[id]if p==nil then
p={d=0,z=bs or"chest",n=0,m=dg==true}ae[id]=p
end
p.d,p.n=p.d+(d6 or 0),p.n+(eI or 1)if bs=="head"or bs=="frost"or((bs=="blast"or bs=="gale")and p.z~="head")then p.z=bs end
if dg then p.m=true end
return true
end
local cw={head=1,chest=2,stomach=3,arms=4,legs=5,feet=6,frost=7,blast=8,gale=9}
local cx={"head","chest","stomach","arms","legs","feet","frost","blast","gale"}
function G.pack_hits(hits)
local parts={}
local dh={}for id in pairs(hits)do dh[#dh+1]=id end
table.sort(dh)
local bW,long={},0
for _,id in ipairs(dh)do
local p=hits[id]
local part=string.format("%.0f:%.0f:%.0f:%.0f:%.0f",id,math.floor(p.d+0.5),cw[p.z]or 2,p.n,p.m and 1 or 0)parts[#parts+1]=part
bW[#bW+1]=id
long=long+#part+(#parts>1 and 1 or 0)if long>230 then break end
end
return table.concat(parts,","),bW
end
function G.unpack_hits(text)
local out={}if type(text)~="string"then return out end
for id,d,z,n,m in string.gmatch(text,"(%d+):(%d+):(%d+):(%d+):(%d)")do
out[#out+1]={id=tonumber(id),d=tonumber(d),z=cx[tonumber(z)]or"chest",n=tonumber(n),m=m=="1"}end
return out
end
G.HIT_MOST,G.SHOTS_MOST=900,24
G.HIT_BURST=3
local bt={}
function G.forget_heard()bt={}end
function G.hear_hits(li,text)if not OF.gamemodes.room_hand()then return 0 end
local gc=gNetworkPlayers[li or-1]if gc==nil then return 0 end
if li~=0 then
local now=ag()
local b=bt[li]if b==nil then
b={left=G.HIT_BURST,at=now}bt[li]=b
end
local d7=now-b.at
if d7<0 then d7=G.HIT_BURST*G.HIT_EVERY end
b.left=math.min(G.HIT_BURST,b.left+d7/(G.HIT_EVERY-1))b.at=now
if b.left<1 then return 0 end
b.left=b.left-1
end
local e9=G.driver()if OF.util.asks(e9,"may_hurt")and not e9.may_hurt(li)then return 0 end
local n=0
for _,bF in ipairs(G.unpack_hits(text))do
local d=math.min(bF.d,G.HIT_MOST)
local cN=bF.z
local aM=H.byId[bF.id]if cN=="frost"then
if aM~=nil then
if H.frame-(aM.frostAt or-999)>G.FROST_KEEP then aM.frost=0 end
aM.frost,aM.frostAt=(aM.frost or 0)+math.min(bF.n,G.SHOTS_MOST),H.frame
if aM.frost>=G.FROST_SHOTS and G.freeze(bF.id)then
aM.frost=0
if type(G.on_freeze)=="function"then pcall(G.on_freeze,aM)end
end
end
cN="chest"elseif aM~=nil and(aM.frozenTo or 0)>H.frame then
d=math.max(d,aM.hp)aM.frozenTo=nil
end
if G.damage(bF.id,d,gc.globalIndex,cN,math.min(bF.n,G.SHOTS_MOST),bF.m)~=nil then
n=n+1
end
end
return n
end
function G.flush_hits(force)if next(ae)==nil then return false end
local now=ag()if not force and now-bE<G.HIT_EVERY then return false end
bE=now
local text,d8=G.pack_hits(ae)for _,id in ipairs(d8)do ae[id]=nil end
if text==""then return false end
if OF.gamemodes.room_hand()then
OF.gamemodes.room_run(G.hear_hits,0,text)return true
end
if OF.util.is_host()then
local me=gNetworkPlayers[0]return me~=nil and OF.gamemodes.hand_to_room("hit",{g=me.globalIndex,b=text})end
return OF.util.send_to_host(OF.packet_stamp({ofp=G.PACKET_HIT,b=text}))==true
end
function G.forget_hits()ae={}end
OF.packet_kind(G.PACKET_HIT,{round=true,fields={b="str"}},function(data)if not OF.util.is_host()then return end
local gd,gY=OF.util.asked_by(data)if gd==nil then return end
if OF.gamemodes.room_by_lead()then
OF.gamemodes.hand_to_room("hit",{g=gY,b=data.b})return
end
G.hear_hits(gd,data.b)end)
function G.hand_save()
local out={}for k,v in pairs(H)do
if k~="byId"and k~="sentTo"then out[k]=v end
end
out.lures=G.LURES
return out
end
function G.hand_load(t)
OF.gamemodes.hand_refill(H,t)H.lures=nil
H.list=type(H.list)=="table"and H.list or{}H.boards,H.tornThis,H.tornAt=H.boards or{},H.tornThis or{},H.tornAt or{}H.pinGrace,H.byId,H.sentTo=H.pinGrace or{},{},{}H.frame,H.nextId,H.fieldTurn,H.streamAt=H.frame or 0,H.nextId or 1,H.fieldTurn or 0,-99
for _,fa in ipairs(H.list)do H.byId[fa.id]=fa end
G.LURES=type(t.lures)=="table"and t.lures or{}return true
end
local cO={}G.puppets=cO
G.LIGHT={70,72,78}G.SHADE={8,8,12}G.METAL=0x200
G.MARK=0x484F5244
local U=GRAPH_RENDER_INVISIBLE or 16
local am=GRAPH_RENDER_HAS_ANIMATION or 32
local function bX(ao,d9,ft,id)
local _=d9
if ao==G.RISE then return MARIO_ANIM_WAKE_FROM_LYING end
if ao==G.EMERGE or ao==G.WADE or ao==G.CLIMB then
return MARIO_ANIM_SLOW_LEDGE_GRAB or MARIO_ANIM_FAST_LEDGE_GRAB
end
if ao==G.VENT or ao==G.CEIL then return MARIO_ANIM_GENERAL_FALL end
if ao==G.APPROACH or ao==G.CHASE then
if ft then return MARIO_ANIM_RUN_WITH_LIGHT_OBJ or MARIO_ANIM_WALK_WITH_LIGHT_OBJ end
return MARIO_ANIM_WALK_WITH_LIGHT_OBJ
end
if ao==G.TEAR then return MARIO_ANIM_FIRST_PUNCH end
if ao==G.VAULT then return MARIO_ANIM_FAST_LEDGE_GRAB or MARIO_ANIM_SLOW_LEDGE_GRAB end
if ao==G.SWIPE then return MARIO_ANIM_SECOND_PUNCH end
if ao==G.DEAD then
if(id or 0)%2==0 then return MARIO_ANIM_DYING_FALL_OVER end
return MARIO_ANIM_DYING_ON_BACK or MARIO_ANIM_DYING_FALL_OVER
end
return MARIO_ANIM_IDLE_HEAD_LEFT
end
G.anim_for=bX
G.RUN_FROM=18
G.RISE_DEPTH=150
G.VAULT_LIFT=50
local function bY(id)
local list=OF.util.connected_players()if#list==0 then return 0 end
return list[(id%#list)+1].localIndex
end
local function bZ(fu)
local m=gMarioStates[fu]if m==nil or m.marioObj==nil then return nil end
return OF.slots.model_of(m.marioObj)end
local function aa(o)if OF.util~=nil and type(OF.util.owns)=="function"then return OF.util.owns(o)end
return o~=nil and o.activeFlags~=nil and o.activeFlags~=0
end
function G.body_object(ea,x,y,z)if OF.slots==nil or type(OF.slots.spawn_non_sync)~="function"then return nil end
local model=bZ(ea)
local ge=gNetworkPlayers[ea]if model==nil or ge==nil then return nil end
local eb=ge.globalIndex
return OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(o)o.globalPlayerIndex=eb
o.oBehParams=G.MARK
o.hookRender=1
o.oIntangibleTimer=-1
o.oInteractType=0
o.oCollisionDistance=0
end)end
G.seat_for=function(id)return bY(id)end
local function cP(p)
local kind=G.KIND_BY_ID[p.kind or 1]if kind==nil or type(kind.body_model)~="function"then return nil end
local ok,model=pcall(kind.body_model,p)if not ok or model==nil then return nil end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,p.x,p.y,p.z,function(n)n.oBehParams=G.MARK
n.oIntangibleTimer=-1
n.oInteractType=0
n.oCollisionDistance=0
end)if o~=nil then o.oHealth=p.id end
p.own,p.ownKind=o~=nil,kind.id
return o
end
local function bG(p)if OF.slots==nil or type(OF.slots.spawn_non_sync)~="function"then return nil end
local mine=cP(p)if mine~=nil then return mine end
p.own=false
local cQ=bY(p.id)
local model=bZ(cQ)
local gf=gNetworkPlayers[cQ]if model==nil or gf==nil then return nil end
local ec=gf.globalIndex
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,p.x,p.y,p.z,function(o)o.globalPlayerIndex=ec
o.oBehParams=G.MARK
o.hookRender=1
o.oIntangibleTimer=-1
o.oInteractType=0
o.oCollisionDistance=0
end)p.seat=cQ
if o~=nil then
o.oHealth=p.id
if OF.hordedress~=nil and type(OF.hordedress.made)=="function"then
p.o=o
pcall(OF.hordedress.made,p)end
end
return o
end
G.make_body=bG
G.CARRIED={"hat","o2","held"}
local function cy(p)if p~=nil and aa(p.o)then OF.util.optional("obj_mark_for_deletion",nil,p.o)end
if p~=nil and aa(p.lo)then OF.util.optional("obj_mark_for_deletion",nil,p.lo)end
if p~=nil then
for _,key in ipairs(G.CARRIED)do
if aa(p[key])then OF.util.optional("obj_mark_for_deletion",nil,p[key])end
p[key]=nil
end
p.hatKey=nil
p.o,p.lo=nil,nil
end
end
function G.clear_bodies()for id,p in pairs(cO)do
cy(p)cO[id]=nil
end
G.light_back()return true
end
G.SNAPS=4
G.CARRY=3
G.SPREAD_MOST=6
G.TELEPORT=400
local N={off=nil,spread=0,r=nil,at=nil}G.clock=N
function G.hear_clock(F,L)if type(F)~="number"or type(L)~="number"then return false end
local o=F-L
if N.off==nil or o>N.off+60 or o<N.off-90 then
N.off,N.spread,N.r=o,0,nil
elseif o>N.off then
N.off=o
end
N.spread=N.spread+((N.off-o)-N.spread)*0.1
return true
end
function G.draw_clock(L)if N.off==nil or type(L)~="number"then return nil end
if N.at==L then return N.r end
N.at=L
N.off=N.off-0.02
local ed=OF.gamemodes.room_hand()and 0 or(1+math.min(G.SPREAD_MOST,2*N.spread))
local target=L+N.off-G.STREAM_EVERY-ed
if N.r==nil or math.abs(target-N.r)>30 then
N.r=target
else
N.r=N.r+1+math.max(-0.2,math.min(0.2,(target-N.r-1)*0.1))end
return N.r
end
function G.drop_draw_clock()N.off,N.spread,N.r,N.at=nil,0,nil,nil
end
function G.keep_snap(p,F,x,y,z,yaw)
local aj=p.snaps
if aj==nil then aj={}p.snaps=aj end
local bu=aj[#aj]if bu~=nil and F~=nil and bu.f~=nil and F<=bu.f then return false end
if bu~=nil and((x-bu.x)^2+(z-bu.z)^2>G.TELEPORT^2 or F==nil)then
for i=#aj,1,-1 do aj[i]=nil end
end
local s
if#aj>=G.SNAPS then s=table.remove(aj,1)else s={}end
s.f,s.x,s.y,s.z,s.yaw=F,x,y,z,yaw
aj[#aj+1]=s
local bw=aj[#aj-1]if bw~=nil and bw.f~=nil and F~=nil and F>bw.f then
local v=math.sqrt((x-bw.x)^2+(z-bw.z)^2)/(F-bw.f)p.pace=(p.pace or v)*0.6+v*0.4
end
return true
end
function G.sample_snaps(aw,fS,dG)
local n=aw~=nil and#aw or 0
if n==0 then return nil end
local T=aw[n]if fS==nil or T.f==nil or n==1 then return T.x,T.y,T.z,T.yaw end
if fS>=T.f then
local b_=aw[n-1]
local di=math.min(fS-T.f,G.CARRY)if not dG or di<=0 or b_.f==nil or T.f<=b_.f then
return T.x,T.y,T.z,T.yaw
end
local k=di/(T.f-b_.f)return T.x+(T.x-b_.x)*k,T.y,T.z+(T.z-b_.z)*k,T.yaw
end
if fS<=aw[1].f then return aw[1].x,aw[1].y,aw[1].z,aw[1].yaw end
for i=n-1,1,-1 do
local a,b=aw[i],aw[i+1]if a.f<=fS then
local k=(fS-a.f)/math.max(1,b.f-a.f)return a.x+(b.x-a.x)*k,a.y+(b.y-a.y)*k,a.z+(b.z-a.z)*k,cn(a.yaw+cn(b.yaw-a.yaw)*k)end
end
return T.x,T.y,T.z,T.yaw
end
function G.own_angles(o)
local a=o.header.gfx.angle
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=math.floor(a.x),math.floor(a.y),math.floor(a.z)end
local function ax(p,o,now,hw,full)
local dH=p.state==G.CHASE or p.state==G.APPROACH
local x,y,z,yaw=G.sample_snaps(p.snaps,hw,dH)if x==nil then x,y,z,yaw=p.x,p.y,p.z,p.yaw end
p.dx,p.dy,p.dz=x,y,z
p.clockR=hw
local turn=cn(yaw-(p.dyaw or yaw))p.dyaw=cn((p.dyaw or yaw)+turn*0.5)o.oPosX,o.oPosY,o.oPosZ=p.dx,p.dy,p.dz
o.oFaceAngleYaw,o.oMoveAngleYaw=p.dyaw,p.dyaw
local aN=o.header.gfx
aN.pos.x,aN.pos.y,aN.pos.z=p.dx,p.dy,p.dz
aN.angle.x,aN.angle.y,aN.angle.z=0,p.dyaw,0
local cR=(p.pace or 0)>=G.RUN_FROM
local cz=p.t+(now-p.at)
local bx=0
if p.state==G.RISE then
bx=-G.RISE_DEPTH*math.max(0,1-cz/(G.RISE_FRAMES*0.7))elseif G.ENTRY[p.state]~=nil then
if p.entry==nil then
p.entry=G.entry_near(p.x,p.z,G.ENTRY[p.state].kind)or false
end
local e=p.entry and OF.hordemaps.entries()[p.entry]or nil
local gg=gNetworkPlayers[p.seat or 0]
local gZ=gg~=nil and tonumber(gg.overrideModelIndex)or 0
bx=G.entry_lift(p.state,cz,e~=nil and e.top or 500,gZ)p.lift=bx
elseif p.state==G.VAULT then
bx=G.VAULT_LIFT*math.sin(math.min(1,cz/G.VAULT_FRAMES)*math.pi)end
o.oPosY=p.dy+bx
aN.pos.y=p.dy+bx
p.placedY=aN.pos.y
if p.hp~=nil and p.lastHp~=nil and p.hp<p.lastHp then p.flinch=8 end
p.lastHp=p.hp
if not full then
aN.angle.x=p.angX or 0
aN.pos.y=aN.pos.y+(p.yOff or 0)G.own_angles(o)return cR,cz
end
if(p.flinch or 0)>0 then
aN.angle.x=-0x900*p.flinch/8
p.flinch=p.flinch-1
elseif p.state==G.CHASE or p.state==G.APPROACH then
aN.angle.x=cR and 0x500 or(0x200+(p.id%5)*0x80)end
G.own_angles(o)return cR,cz
end
G.place_body=ax
local function b9(p,o,now,cS,b0)
local bH=o.header.gfx
if p.own then
local own=G.KIND_BY_ID[p.kind or 1]o.oBehParams2ndByte=p.kind or 1
if own~=nil and type(own.pose_body)=="function"then pcall(own.pose_body,o,p,now,cS,b0)end
p.angX=bH.angle.x
p.yOff=bH.pos.y-(p.placedY or bH.pos.y)G.own_angles(o)return
end
local cT=bX(p.state,p.kind,cS,p.id)
local aO=cT~=nil and OF.util.asks(OF.replay,"anim_pointer")and OF.replay.anim_pointer(cT)or nil
if aO~=nil then
local b1=bH.animInfo
local frames=(type(aO.loopEnd)=="number"and aO.loopEnd>1)and aO.loopEnd or 30
local frame
if p.state==G.DEAD then
frame=math.min(frames-1,math.floor(b0*frames/G.DEAD_FRAMES))elseif p.state==G.RISE then
frame=math.min(frames-1,math.floor(b0*frames/G.RISE_FRAMES))elseif G.ENTRY[p.state]~=nil then
frame=math.min(frames-1,math.floor(b0*frames/G.ENTRY[p.state].frames))elseif p.state==G.VAULT then
frame=math.min(frames-1,math.floor(b0*frames/G.VAULT_FRAMES))elseif p.state==G.SWIPE then
frame=math.min(frames-1,math.floor(b0*frames/G.SWIPE_END))elseif p.state==G.TEAR then
frame=math.floor(b0*0.8)%frames
else
p.cycle=((p.cycle or(p.id*7))+math.max(0.35,math.min(1.4,(p.pace or 8)/(cS and 24 or 12))))%frames
frame=math.floor(p.cycle)end
b1.curAnim=aO
b1.animID=cT
b1.animAccel=0
b1.animFrame=frame
b1.animYTrans=OF.replay~=nil and OF.replay.ROOT_SCALE or 0xBD
end
local kind=G.KIND_BY_ID[p.kind or 1]o.oBehParams2ndByte=p.kind or 1
if p.legless and p.state~=G.DEAD and kind~=nil and type(kind.draw_legless)=="function"then
pcall(kind.draw_legless,o,p)elseif p.legless and p.state~=G.DEAD then
G.draw_crawler(o,p)elseif kind~=nil and type(kind.draw)=="function"then
pcall(kind.draw,o,p)end
local cU=G.ICE[p.id]if cU~=nil and now<cU and p.state~=G.DEAD then
local cV=bH.animInfo
if p.iceFrame==nil then p.iceFrame=cV.animFrame end
cV.animFrame,cV.animAccel=p.iceFrame,0
else
if cU~=nil then G.ICE[p.id]=nil end
p.iceFrame=nil
end
p.angX=bH.angle.x
p.yOff=bH.pos.y-(p.placedY or bH.pos.y)G.own_angles(o)end
local function fv(p,now,hB)
local o=p.o
if not aa(o)then return end
local ee=o.header.gfx.node
local flags=tonumber(ee.flags)or 0
if OF.util.has_flag(flags,U)then flags=flags-U end
if OF.util.has_flag(flags,am)then flags=flags-am end
ee.flags=flags
local fw,gh=ax(p,o,now,hB,true)b9(p,o,now,fw,gh)end
G.pose=fv
function G.draw_crawler(o,p)
local aP=MARIO_ANIM_CRAWLING~=nil and OF.util.asks(OF.replay,"anim_pointer")and OF.replay.anim_pointer(MARIO_ANIM_CRAWLING)or nil
if aP==nil then return false end
local ch=o.header.gfx.animInfo
local frames=(type(aP.loopEnd)=="number"and aP.loopEnd>1)and aP.loopEnd or 30
if p.state==G.SWIPE then
p.crawlCycle=(p.crawlCycle or 0)+2.2
elseif(p.pace or 0)>0.5 then
p.crawlCycle=(p.crawlCycle or(p.id*3))+0.7
end
ch.curAnim=aP
ch.animID=MARIO_ANIM_CRAWLING
ch.animAccel=0
ch.animFrame=math.floor(p.crawlCycle or 0)%frames
o.header.gfx.angle.x=0
return true
end
function G.ice(x,y,z,near)
local best,dj=nil,(near or 80)^2
for id,p in pairs(cO)do
if p.state~=G.DEAD and p.dx~=nil then
local d=(p.dx-x)^2+(p.dz-z)^2
if d<=dj and math.abs(p.dy-y)<220 then best,dj=id,d end
end
end
if best~=nil then G.ICE[best]=ag()+G.FREEZE_FRAMES end
return best
end
OF.foes=OF.foes or{}
OF.foes.RIGS=OF.foes.RIGS or{}
OF.foes.CLIPS=OF.foes.CLIPS or{}
OF.foes.RIGS.hzlod=[[
root    -       0   0   0
hips    root    0  58   0
chest   hips    0  18   0
head    chest   0  44   4
armR    chest -22  38   0
foreR   armR    0 -30   0
armL    chest  22  38   0
foreL   armL    0 -30   0
thighR  hips  -10  -4   0
shinR   thighR  0 -28   0
thighL  hips   10  -4   0
shinL   thighL  0 -28   0
]]
OF.foes.CLIPS.hzlod={{"shamble",40,true,[[
 0: @ 0 -2 0 | hips 0 6 4 | chest 18 -6 -4 | head -6 8 10 | armR -78 6 -6 | foreR -12 0 0 | armL -66 -4 8 | foreL -20 0 0 | thighR -26 0 0 | shinR 10 0 0 | thighL 18 0 0 | shinL 24 0 0
10: @ 0 2 0 | thighR -8 0 0 | shinR 16 0 0 | thighL -4 0 0 | shinL 52 0 0
20: @ 0 -3 0 | hips 0 -6 -3 | chest 20 6 3 | head -4 2 6 | armR -70 6 -6 | armL -74 -4 8 | thighR 20 0 0 | shinR 26 0 0 | thighL -22 0 0 | shinL 8 0 0
30: @ 0 1 0 | thighR -2 0 0 | shinR 44 0 0 | thighL -10 0 0 | shinL 14 0 0
]]},{"run",20,true,[[
 0: @ 0 -6 0 | hips 0 10 0 | chest 30 -10 0 | head -20 0 0 | armR -84 0 -8 | foreR -20 0 0 | armL -40 0 10 | foreL -40 0 0 | thighR -48 0 0 | shinR 18 0 0 | thighL 28 0 0 | shinL 56 0 0
 5: @ 0 4 0 | thighR -10 0 0 | shinR 30 0 0 | thighL -18 0 0 | shinL 96 0 0
10: @ 0 -6 0 | hips 0 -10 0 | chest 30 10 0 | armR -40 0 -8 | foreR -40 0 0 | armL -84 0 10 | foreL -20 0 0 | thighR 28 0 0 | shinR 56 0 0 | thighL -48 0 0 | shinL 18 0 0
15: @ 0 4 0 | thighR -18 0 0 | shinR 96 0 0 | thighL -10 0 0 | shinL 30 0 0
]]},{"swipe",24,false,[[
 0: *shamble
 7<: @ 0 -2 -4 | chest 6 -24 0 | head -4 10 0 | armR -150 0 -20 | foreR -40 0 0 | armL -60 0 20 | foreL -30 0 0
12>: @ 0 -6 6 | chest 32 26 0 | head -10 -10 0 | armR -40 0 18 | foreR -6 0 0 | armL -90 0 10 | foreL -20 0 0
24: *shamble
]]},{"tear",30,true,[[
 0: @ 0 -2 0 | chest 22 0 0 | head -10 0 0 | armR -100 0 -8 | foreR -30 0 0 | armL -96 0 8 | foreL -34 0 0 | thighR -14 0 0 | shinR 18 0 0 | thighL 10 0 0 | shinL 12 0 0
12: @ 0 -1 -6 | chest 4 0 0 | head -2 0 0 | armR -60 0 -14 | foreR -70 0 0 | armL -56 0 14 | foreL -74 0 0
]]},{"climb",22,false,[[
 0: *shamble
 8: @ 0 -8 0 | chest 30 0 0 | armR -150 0 -10 | foreR -20 0 0 | armL -150 0 10 | foreL -20 0 0 | thighR -60 0 0 | shinR 70 0 0 | thighL -20 0 0 | shinL 40 0 0
16: @ 0 -2 6 | chest 26 0 0 | armR -110 0 -10 | armL -110 0 10 | thighR -20 0 0 | shinR 30 0 0 | thighL -70 0 0 | shinL 80 0 0
22: *shamble
]]},{"fall",40,false,[[
 0: *shamble
10: @ 0 -8 4 | hips -10 0 0 | chest 30 0 0 | head -16 0 0 | armR -110 0 -20 | armL -100 0 20 | thighR -20 0 0 | shinR 50 0 0 | thighL -10 0 0 | shinL 40 0 0
26>: @ 0 -44 12 | hips 86 0 0 | chest 6 0 0 | head -20 20 0 | armR -170 0 -30 | foreR -10 0 0 | armL -160 0 30 | foreL -10 0 0 | thighR -6 0 -4 | shinR 10 0 0 | thighL 2 0 4 | shinL 6 0 0
40: @ 0 -46 12 | hips 88 0 0
]]},{"fallback",40,false,[[
 0: *shamble
10: @ 0 -6 -4 | hips -8 0 0 | chest -20 0 0 | head -24 0 0 | armR -40 0 -40 | armL -30 0 40 | thighR -30 0 0 | shinR 40 0 0 | thighL -10 0 0 | shinL 30 0 0
26>: @ 0 -46 -14 | hips -84 0 0 | chest -6 0 0 | head 10 -20 0 | armR -20 0 -70 | foreR -20 0 0 | armL -10 0 70 | foreL -20 0 0 | thighR 6 0 -6 | shinR 14 0 0 | thighL -4 0 6 | shinL 6 0 0
40: @ 0 -48 -14 | hips -86 0 0
]]},{"idle",40,true,[[
 0: @ 0 -2 0 | chest 14 0 0 | head -8 10 8 | armR -60 0 -6 | foreR -20 0 0 | armL -54 0 6 | foreL -24 0 0 | thighR -4 0 0 | shinR 8 0 0 | thighL -4 0 0 | shinL 8 0 0
20: @ 0 -3 0 | chest 17 -4 0 | head -10 -6 4 | armR -64 0 -8 | armL -58 0 8
]]},}G.LOD={NEAR=3600,FAR=6500,SHADOW=1200,BAND=150,RAYS=5,HIDE_AFTER=2,EYE_MOVE=220,KEEP_NEAR=600,KEEP_WINDOW=320,OPENING=90}G.NEAR,G.MID,G.OFF=1,2,3
function G.lod_tier(was,d,hidden)
local L=G.LOD
if hidden then return G.OFF end
local gj=was==G.OFF and L.FAR-L.BAND or L.FAR+L.BAND
if d>gj then return G.OFF end
local near=was==G.NEAR and L.NEAR+L.BAND or L.NEAR-L.BAND
if was==nil then near=L.NEAR end
if d<=near then return G.NEAR end
return G.MID
end
local function dI(fx,fy,g_,g0,x,z,half)
local lx,lz=g_-fx,g0-fy
local ef=lx*lx+lz*lz
if ef<1 then return false end
local t=((x-fx)*lx+(z-fy)*lz)/ef
if t<=0 or t>=1 then return false end
local gk,gl=fx+lx*t-x,fy+lz*t-z
return gk*gk+gl*gl<=half*half
end
function G.lod_keep(g1,g2,fz,fB,dJ,dK)
local L=G.LOD
local dl=L.KEEP_WINDOW*L.KEEP_WINDOW
for _,list in ipairs({dJ or{},dK or{}})do
for _,w in ipairs(list)do
local wx,wz=w.x,w.z
if wx~=nil and wz~=nil then
local dx,dz=fz-wx,fB-wz
if dx*dx+dz*dz<=dl then return true end
local gm,g3=w.ox,w.oz
if gm~=nil and(fz-gm)^2+(fB-g3)^2<=dl then return true end
local half=(tonumber(w.width)or 160)/2+L.OPENING
if dI(g1,g2,fz,fB,wx,wz,half)then return true end
end
end
end
return false
end
local function aZ(eJ,eK,eM,x,y,z)
local ca=OF.util.optional("collision_find_surface_on_ray",nil,eJ,eK,eM,x-eJ,y-eK,z-eM)if ca==nil or ca.surface==nil or ca.hitPos==nil then return false end
local hx,hy,hz=ca.hitPos.x-eJ,ca.hitPos.y-eK,ca.hitPos.z-eM
local gn,gp,gq=x-eJ,y-eK,z-eM
return hx*hx+hy*hy+hz*hz<(gn*gn+gp*gp+gq*gq)-900
end
G.wall_between=aZ
local function gr()
local c=gLakituState~=nil and gLakituState.pos or nil
if c~=nil then return c.x,c.y,c.z end
local m=gMarioStates[0]if m~=nil and m.pos~=nil then return m.pos.x,m.pos.y+120,m.pos.z end
return nil
end
local LS={turn=0,rays=0,counts={0,0,0},shadows=0,animated=0,frame=0}G.lod_state=LS
function G.lod_rays(list,ex,g4,eN)
local L=G.LOD
local n=#list
LS.rays=0
if n==0 or ex==nil then return 0 end
local bz,bA=nil,nil
for _=1,math.min(n,L.RAYS)do
LS.turn=LS.turn%n+1
local p=list[LS.turn]
local x,z=p.dx or p.x,p.dz or p.z
local g5=(x-ex)^2+(z-eN)^2
p.rayX,p.rayZ=ex,eN
if g5<=L.KEEP_NEAR*L.KEEP_NEAR then
p.walls=0
else
p.rayHead=not p.rayHead
local y=(p.dy or p.y)+(p.rayHead and 130 or 60)+(p.lift or 0)LS.rays=LS.rays+1
if not aZ(ex,g4,eN,x,y,z)then
p.walls=0
else
bz=bz or(OF.hordemaps.windows()or{})bA=bA or(OF.hordemaps.entries()or{})if G.lod_keep(ex,eN,x,z,bz,bA)then
p.walls=0
else
p.walls=(p.walls or 0)+1
end
end
end
end
return LS.rays
end
local function a_(p,g6,g7)if(p.walls or 0)<G.LOD.HIDE_AFTER or p.rayX==nil then return false end
local m=G.LOD.EYE_MOVE
return(p.rayX-g6)^2+(p.rayZ-g7)^2<=m*m
end
G.out_of_sight=a_
local function ap(o,on)
local eg=o.header.gfx.node
local flags=tonumber(eg.flags)or 0
local was=OF.util.has_flag(flags,U)if on==not was then return end
if on then flags=flags-U else flags=flags+U end
eg.flags=flags
end
function G.lod_pose(p,now,g8,eO,g9,gs)
local o=p.o
if not aa(o)then return end
local L=G.LOD
local x,z=p.dx or p.x,p.dz or p.z
local d=eO~=nil and math.sqrt((x-eO)^2+((p.dy or p.y)-g9)^2+(z-gs)^2)or 0
local tier=G.lod_tier(p.tier,d,eO~=nil and a_(p,eO,gs))p.tier=tier
LS.counts[tier]=LS.counts[tier]+1
local eh=o.header.gfx.node
local flags=tonumber(eh.flags)or 0
if OF.util.has_flag(flags,am)then eh.flags=flags-am end
local eP=p.lo
local light=tier==G.MID and G.lod_light_ok(p)if tier==G.OFF then
ap(o,false)if aa(eP)then ap(eP,false)end
ax(p,o,now,g8,false)return
end
local full=tier==G.NEAR or(now+p.id)%2==0
if light then
ap(o,false)ax(p,o,now,g8,false)G.lod_light_pose(p,now,full)return
end
if aa(eP)then ap(eP,false)end
ap(o,true)
local aI=d>(p.shadowOff and L.SHADOW-L.BAND or L.SHADOW+L.BAND)if aI~=p.shadowOff then
p.shadowOff=aI
o.header.gfx.shadowInvisible=aI
end
if not aI then LS.shadows=LS.shadows+1 end
local fC,gt=ax(p,o,now,g8,full)if full then
LS.animated=LS.animated+1
b9(p,o,now,fC,gt)end
end
G.LOD_GEO="of_foe_hzlod_geo"G.LOD_RIG="hzlod"G.LOD_SIZE={[0]={1,1,1},[1]={0.95,1.1,0.95},[2]={0.95,0.8,0.95},[3]={0.9,1.2,0.9},[4]={1.2,1.0,1.15}}G.LOD_METAL={walker=0,porter=1,spitter=2}G.LOD_STATES={[G.APPROACH]=true,[G.CHASE]=true,[G.TEAR]=true,[G.SWIPE]=true,[G.VAULT]=true,[G.DEAD]=true}
local aQ={model=nil,reel=nil,asked=false}G.lod_model=aQ
local function cA()if not aQ.asked then
aQ.asked=true
if OF.util.asks(OF.foes,"bake")then aQ.reel=OF.foes.bake(G.LOD_RIG)end
if type(smlua_model_util_get_id)=="function"then
local ok,id=pcall(smlua_model_util_get_id,G.LOD_GEO)if ok then aQ.model=id end
end
end
return aQ.model~=nil and aQ.reel~=nil and aQ.reel.registered==true
end
function G.lod_light_ok(p)if p.legless or not G.LOD_STATES[p.state or 0]then return false end
local kind=G.KIND_BY_ID[p.kind or 1]if kind==nil then return false end
if p.own then
if type(kind.mid_model)~="function"then return false end
local ok,model=pcall(kind.mid_model,p)return ok and model~=nil
end
if G.LOD_METAL[kind.key]==nil then return false end
return cA()end
function G.lod_clip(p,cB,step)
local dL=p.state
if dL==G.CHASE or dL==G.APPROACH then
local cW=(p.pace or 0)>=G.RUN_FROM
local n=cW and 20 or 40
local rate=cW and math.max(0.7,math.min(1.5,(p.pace or 24)/26))or math.max(0.45,math.min(1.3,(p.pace or 8)/10))p.hzCycle=((p.hzCycle or(p.id*7))+rate*(step or 1))%n
return cW and"run"or"shamble",math.floor(p.hzCycle)end
if dL==G.SWIPE then return"swipe",math.min(24,math.floor(cB*24/G.SWIPE_END))end
if dL==G.TEAR then return"tear",math.floor(cB)%30 end
if dL==G.VAULT then return"climb",math.min(22,math.floor(cB*22/G.VAULT_FRAMES))end
if dL==G.DEAD then
return(p.id%2==0)and"fall"or"fallback",math.min(40,math.floor(cB*40/G.DEAD_FRAMES))end
return"idle",math.floor(cB)%40
end
function G.lod_light_pose(p,now,full)
local o=p.o
local lo=p.lo
local aR=p.own and G.KIND_BY_ID[p.kind or 1]or nil
if not aa(lo)then
local model=aQ.model
if aR~=nil then
local ok,m=pcall(aR.mid_model,p)model=ok and m or nil
end
lo=OF.slots~=nil and type(OF.slots.spawn_non_sync)=="function"and model~=nil
and OF.slots.spawn_non_sync(id_bhvStaticObject,model,o.oPosX,o.oPosY,o.oPosZ,function(n)n.oIntangibleTimer=-1
n.oInteractType=0
n.oCollisionDistance=0
end)or nil
p.lo=lo
if not aa(lo)then return false end
OF.util.optional("obj_skip_interpolation",nil,lo)p.loAnim=nil
full=true
end
local from,to=o.header.gfx,lo.header.gfx
if OF.util.has_flag(tonumber(to.node.flags)or 0,U)then
OF.util.optional("obj_skip_interpolation",nil,lo)end
lo.oPosX,lo.oPosY,lo.oPosZ=o.oPosX,o.oPosY,o.oPosZ
to.pos.x,to.pos.y,to.pos.z=from.pos.x,from.pos.y,from.pos.z
local dm=(p.flinch or 0)>0 and math.floor(-0x900*p.flinch/8)or 0
lo.oFaceAngleYaw,lo.oMoveAngleYaw,lo.oFaceAnglePitch,lo.oFaceAngleRoll=from.angle.y,from.angle.y,dm,0
to.angle.x,to.angle.y,to.angle.z=dm,from.angle.y,0
ap(lo,true)if not full then return true end
if(p.flinch or 0)>0 then p.flinch=math.max(0,p.flinch-2)end
if aR~=nil then
if type(aR.pose_mid)=="function"then
pcall(aR.pose_mid,lo,p,now,(p.t or 0)+(now-(p.at or now)))end
LS.animated=LS.animated+1
return true
end
local kind=G.KIND_BY_ID[p.kind or 1]
local gu=gNetworkPlayers[p.seat or 0]
local ha=gu~=nil and tonumber(gu.overrideModelIndex)or 0
local size=G.LOD_SIZE[ha]or G.LOD_SIZE[0]
local k=kind~=nil and kind.scale or 1
to.scale.x,to.scale.y,to.scale.z=size[1]*k,size[2]*k,size[3]*k
lo.oAnimState=G.LOD_METAL[kind~=nil and kind.key or"walker"]or 0
local gv=(p.t or 0)+(now-(p.at or now))
local fD,frame=G.lod_clip(p,gv,2)
local ci=to.animInfo
if p.loAnim~=aQ.reel.name or ci.curAnim==nil then
if smlua_anim_util_set_animation~=nil then pcall(smlua_anim_util_set_animation,lo,aQ.reel.name)end
p.loAnim=aQ.reel.name
end
local ei=G.ICE[p.id]if ei~=nil and now<ei and p.state~=G.DEAD and p.loFrame~=nil then
ci.animFrame=p.loFrame
else
p.loFrame=OF.foes.frame_of(aQ.reel,fD,frame)ci.animFrame=p.loFrame
end
ci.animAccel=0
LS.animated=LS.animated+1
return true
end
local a3={}
function G.lod_begin(list)LS.counts[1],LS.counts[2],LS.counts[3],LS.shadows,LS.animated=0,0,0,0,0
local gw,gx,gy=gr()
local n=0
for _,z in ipairs(list or{})do
local p=cO[z.id]if p~=nil then
n=n+1
a3[n]=p
end
end
for i=#a3,n+1,-1 do a3[i]=nil end
G.lod_rays(a3,gw,gx,gy)return gw,gx,gy
end
local a0=nil
local dM={}
function G.draw_frame()
local data,at=G.latest()
local now=ag()
local dn=data~=a0
a0=data
if dn and data.frame~=nil then G.hear_clock(data.frame,now)end
local hA=data.frame~=nil and G.draw_clock(now)or nil
local gz,gA,gB=G.lod_begin(data.list)
local live=dM
for id in pairs(live)do live[id]=nil end
for _,z in ipairs(data.list)do
live[z.id]=true
local p=cO[z.id]if p==nil then
p={id=z.id,judged=z.atk}cO[z.id]=p
p.x,p.y,p.z=z.x,z.y,z.z
p.dx,p.dy,p.dz=z.x,z.y,z.z
end
if p.state~=z.state or p.heardT~=z.t then p.at=at end
p.x,p.y,p.z,p.yaw,p.state,p.t,p.hp,p.kind=z.x,z.y,z.z,z.yaw,z.state,z.t,z.hp,z.kind
p.legless=z.legless==true
p.heardT=z.t
p.pinGi,p.pinStyle=z.pinGi,z.pinStyle
if p.mark~=(z.mark or 0)then p.mark,p.markAt=z.mark or 0,now-(z.t or 0)end
if p.atk~=z.atk then p.atk,p.swipeAt=z.atk,now-(z.state==G.SWIPE and z.t or 0)end
if dn then G.keep_snap(p,data.frame,z.x,z.y,z.z,z.yaw)end
if not aa(p.o)then
p.o=bG(p)if p.o~=nil then OF.util.optional("obj_skip_interpolation",nil,p.o)end
end
G.lod_pose(p,now,hA,gz,gA,gB)end
for id,p in pairs(cO)do
if not live[id]then
if p.state==G.DEAD and now-(p.at or now)<G.DEAD_FRAMES+15 and aa(p.o)then
G.lod_pose(p,now,hA,gz,gA,gB)else
cy(p)cO[id]=nil
end
end
end
return true
end
local function a1(p)return G.can_hit(p.state,(p.t or 0)+(ag()-(p.at or 0)))end
local O={}
function G.shot_targets()for i=#O,1,-1 do O[i]=nil end
for id,p in pairs(cO)do
if p.state~=G.DEAD and a1(p)and p.dx~=nil then
local kind=G.KIND_BY_ID[p.kind or 1]
local up=G.ENTRY[p.state]~=nil and(p.lift or 0)or 0
O[#O+1]={id=id,x=p.dx,y=p.dy+up,z=p.dz,radius=kind~=nil and kind.radius or G.RADIUS,tall=p.legless and G.CRAWL_TALL or(kind~=nil and kind.tall or G.TALL)}if kind~=nil and type(kind.part_target)=="function"then
local ok,part=pcall(kind.part_target,p)if ok and type(part)=="table"then
if part[1]~=nil then
for _,one in ipairs(part)do O[#O+1]=one end
elseif part.id~=nil then
O[#O+1]=part
end
end
end
end
end
table.sort(O,function(a,b)return a.id<b.id end)return O
end
function G.judge_swipes(m)if m==nil or m.pos==nil then return 0 end
local now=ag()
local cX=0
for _,p in pairs(cO)do
if p.state==G.SWIPE and p.atk~=p.judged and p.swipeAt~=nil then
local ej=now-p.swipeAt
if ej>=G.SWIPE_HIT and ej<=G.SWIPE_HIT_END+2 then
local x,y,z=p.dx or p.x,p.dy or p.y,p.dz or p.z
local bM=p.legless and G.REACH*G.CRAWL_REACH or G.REACH
local rk=G.KIND_BY_ID[p.kind or 1]if rk~=nil and rk.reach~=nil and not p.legless then bM=rk.reach end
local gC,wy,hb=G.tearing_at(x,y,z)if gC~=nil then x,y,z,bM=gC,wy,hb,G.WINDOW_SWIPE end
local dx,dy,dz=m.pos.x-x,m.pos.y-y,m.pos.z-z
if dx*dx+dz*dz<=bM*bM and math.abs(dy)<G.REACH_UP then
p.judged=p.atk
local kind=G.KIND_BY_ID[p.kind or 1]
local d=kind~=nil and kind.damage or 50
local fc=G.driver()if OF.util.asks(fc,"swiped")then
local taken=fc.swiped(d,x,z)if type(taken)=="number"then cX=cX+taken end
end
end
elseif ej>G.SWIPE_HIT_END+2 then
p.judged=p.atk
end
end
end
return cX
end
function G.push_out(m)if m==nil or m.pos==nil then return false end
local moved=false
for _,p in pairs(cO)do
if p.state~=G.DEAD and a1(p)and p.dx~=nil then
local dx,dz=m.pos.x-p.dx,m.pos.z-p.dz
local fE=dx*dx+dz*dz
local sk=G.KIND_BY_ID[p.kind or 1]
local r=(sk~=nil and sk.stand_off or G.STAND_OFF)-8
if fE<r*r and fE>0.01 and math.abs(m.pos.y-p.dy)<140 then
local d=math.sqrt(fE)
local gD,gE=p.dx+dx/d*r,p.dz+dz/d*r
if OF.hordemaps.clear_between(m.pos.x,m.pos.y,m.pos.z,gD,m.pos.y,gE)then
m.pos.x,m.pos.z=gD,gE
moved=true
end
end
end
end
return moved
end
G.FENCE_IN,G.FENCE_YARD,G.FENCE_SIDE=40,800,450
function G.window_zone(x,y,z)for index,w in ipairs(OF.hordemaps.published_windows())do
local width,_,fF,bN=G.opening(w)if bN>0 and y>w.y-120 and y<w.y+fF+60 then
local gF,gG=sins(w.yaw or 0),coss(w.yaw or 0)
local dx,dz=x-w.x,z-w.z
local aS=dx*gF+dz*gG
local dp=math.abs(dx*gG-dz*gF)if aS<G.FENCE_IN and dp<width/2+45 and aS>-(bN+60)then
return index,aS,w
end
if aS<=-(bN+60)and aS>-(bN+G.FENCE_YARD)and dp<G.FENCE_SIDE then
return index,aS,w
end
end
end
return nil
end
function G.fence(m)if m==nil or m.pos==nil then return false end
local index,cC,w=G.window_zone(m.pos.x,m.pos.y,m.pos.z)if index==nil then return false end
local eQ,eR=sins(w.yaw or 0),coss(w.yaw or 0)
local _,_,_,eS=G.opening(w)if cC<=-(eS+60)then
m.pos.x,m.pos.y,m.pos.z=w.x+eQ*80,w.y,w.z+eR*80
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
if ACT_IDLE~=nil then OF.util.optional("set_mario_action",nil,m,ACT_IDLE,0)end
return true
end
local ek=G.FENCE_IN-cC
m.pos.x,m.pos.z=m.pos.x+eQ*ek,m.pos.z+eR*ek
local into=m.vel.x*eQ+m.vel.z*eR
if into<0 then m.vel.x,m.vel.z=m.vel.x-eQ*into,m.vel.z-eR*into end
return true
end
function G.near(x,y,z,dq)
local n=0
for _,p in pairs(cO)do
if p.state~=G.DEAD and p.dx~=nil then
local dx,dy,dz=p.dx-x,p.dy-y,p.dz-z
if dx*dx+dz*dz<=dq*dq and math.abs(dy)<300 then n=n+1 end
end
end
return n
end
function G.in_front(m,eT,yaw,fG)if m==nil or m.pos==nil then return nil end
yaw=yaw or(m.faceAngle~=nil and m.faceAngle.y)or 0
local hc,hd=sins(yaw),coss(yaw)
local best,bO=nil,nil
for id,p in pairs(cO)do
if p.state~=G.DEAD and a1(p)and p.dx~=nil then
local kind=G.KIND_BY_ID[p.kind or 1]
local r=kind~=nil and kind.radius or G.RADIUS
local fH=p.legless and G.CRAWL_TALL or(kind~=nil and kind.tall or G.TALL)
local dx,dz=p.dx-m.pos.x,p.dz-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)if d-r<=eT and math.abs(p.dy-m.pos.y)<150+fH/2
and(d<r+30 or(dx*hc+dz*hd)/d>(fG or 0.5))and(bO==nil or d<bO)then
best,bO=id,d
end
end
end
return best,bO
end
function G.drawn_at(id)
local p=id~=nil and cO[id]or nil
if p==nil or p.dx==nil then return nil end
return p.dx,p.dy,p.dz
end
local bk={}
local cb={}
function G.drawn_state(eU)
local _=eU
return G.METAL
end
local function fI(s,cD,id)
local m=gMarioStates[s]
local ak=m~=nil and m.marioBodyState or nil
if ak==nil then return false end
if bk[s]==nil then
local w=cb[s]or{}cb[s]=w
w[1],w[2],w[3],w[4],w[5],w[6],w[7]=ak.lightR,ak.lightG,ak.lightB,ak.shadeR,ak.shadeG,ak.shadeB,ak.modelState
w.set,w.cap=nil,nil
bk[s]=w
end
local kind=G.KIND_BY_ID[cD or 1]
local L=kind~=nil and kind.light or G.LIGHT
local D=kind~=nil and kind.shade or G.SHADE
local cj=OF.hordedress
local el=nil
if cj~=nil and id~=nil and type(cj.tint_of)=="function"then L,D,el=cj.tint_of(cD,id)end
local np=gNetworkPlayers[s]
local w=bk[s]if np~=nil and(el~=nil or w.cap~=nil)and type(network_player_set_override_palette_color)=="function"then
local part=CAP or 6
if w.cap==nil then
w.cap={r=network_player_get_override_palette_color_channel(np,part,0),g=network_player_get_override_palette_color_channel(np,part,1),b=network_player_get_override_palette_color_channel(np,part,2)}end
network_player_set_override_palette_color(np,part,el or w.cap)end
bk[s].set=L
ak.lightR,ak.lightG,ak.lightB=L[1],L[2],L[3]ak.shadeR,ak.shadeG,ak.shadeB=D[1],D[2],D[3]ak.modelState=G.drawn_state(ak.modelState)return true
end
local function cE(s)
local was=bk[s]if was==nil then return false end
bk[s]=nil
local m=gMarioStates[s]
local aC=m~=nil and m.marioBodyState or nil
if aC==nil then return false end
local L=was.set or G.LIGHT
if aC.lightR==L[1]and aC.lightG==L[2]and aC.lightB==L[3]then
aC.lightR,aC.lightG,aC.lightB=was[1],was[2],was[3]aC.shadeR,aC.shadeG,aC.shadeB=was[4],was[5],was[6]end
aC.modelState=was[7]
local gH=gNetworkPlayers[s]if was.cap~=nil and gH~=nil and type(network_player_set_override_palette_color)=="function"then
network_player_set_override_palette_color(gH,CAP or 6,was.cap)was.cap=nil
end
return true
end
function G.light_back()for s in pairs(bk)do cE(s)end
end
local aD={}
local function dN(eV)
local s=aD[eV]if s==nil or(gNetworkPlayers[s]~=nil and gNetworkPlayers[s].globalIndex~=eV)then
s=OF.util.local_from_global(eV)aD[eV]=s
end
return s
end
G.seat_of_global=aD
function G.on_render(o)if o==nil then return false end
local mark=o.oBehParams==G.MARK
if not mark and next(bk)==nil then return false end
local gI=o.globalPlayerIndex
if gI==nil then return false end
local s=dN(gI)if s==nil then return false end
if mark then
local was=bk[s]
local ck=OF.hordedress
if was~=nil then
local kind=G.KIND_BY_ID[o.oBehParams2ndByte or 1]
local want=(kind~=nil and kind.light)or G.LIGHT
if ck~=nil and type(ck.tint_of)=="function"then
want=ck.tint_of(o.oBehParams2ndByte,o.oHealth)end
if was.set==want then
LS.tintsSkipped=(LS.tintsSkipped or 0)+1
return true
end
end
return fI(s,o.oBehParams2ndByte,o.oHealth)end
cE(s)return false
end
hook_event(HOOK_ON_OBJECT_RENDER,G.on_render)G.PLANK_GEO="of_hz_plank_geo"G.FRAME_GEO="of_blk_barkdark_geo"G.PLANK_LONG=480
G.PLANK_SCALE=0.25
G.TEAR_ORDER={3,6,1,4,2,5}G.BOARD_ROLL={0x2A0,-0x1C0,0x340,-0x300,0x180,-0x260}G.BOARD_SHIFT={-14,10,-6,16,-10,6}G.TEAR_SHAKE,G.FIX_FRAMES,G.LIE_FRAMES,G.SINK_FRAMES=6,10,150,30
G.BOARD_FALL=2.2
G.OPEN_WIDTH,G.OPEN_SILL,G.OPEN_HEAD=170,30,175
local W={objs={},text=nil}G.windowSets=W
local function cF(name)return OF.util.optional("smlua_model_util_get_id",nil,name)end
local function piece(model,x,y,z,yaw,he,sy,hf,eo)if model==nil or OF.slots==nil then return nil end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(o)o.oFaceAngleYaw,o.oMoveAngleYaw=yaw,yaw
o.oFaceAngleRoll=eo or 0
o.oIntangibleTimer=-1
o.oInteractType=0
o.oCollisionDistance=0
end)if o~=nil and o.header~=nil then
local fJ=o.header.gfx.scale
fJ.x,fJ.y,fJ.z=he,sy,hf
o.header.gfx.angle.y=yaw
o.header.gfx.angle.z=eo or 0
OF.util.optional("obj_skip_interpolation",nil,o)end
return o
end
local function place(o,x,y,z,eW,yaw,fK,gJ,hg,hh)if not aa(o)then return end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
local bl=o.header.gfx
bl.pos.x,bl.pos.y,bl.pos.z=x,y,z
bl.angle.x,bl.angle.y,bl.angle.z=eW,yaw,fK
if gJ~=nil then bl.scale.x,bl.scale.y,bl.scale.z=gJ,hg,hh end
end
local function ai(o,on)if not aa(o)then return end
local cY=o.header.gfx.node
local flags=tonumber(cY.flags)or 0
local hidden=OF.util.has_flag(flags,U)if on and hidden then cY.flags=flags-U end
if not on and not hidden then cY.flags=flags+U end
end
local function al(o,id)if id==nil or not aa(o)then return end
if OF.gamemodes~=nil and type(OF.gamemodes.round_sound_from)=="function"then
OF.gamemodes.round_sound_from(o,id)end
end
function G.opening(w)
local dr=tonumber(w.depth)or 0
if dr<=0 then return G.OPEN_WIDTH,G.OPEN_SILL,G.OPEN_HEAD,0 end
return tonumber(w.width)or 400,tonumber(w.sill)or 60,tonumber(w.head)or 450,dr
end
function G.board_home(w,cZ)
local width,ep,fL,dt=G.opening(w)
local yaw=w.yaw or 0
local hi,hj=sins(yaw),coss(yaw)
local hk,hl=coss(yaw),-sins(yaw)
local back=dt>0 and(dt-10)or 0
local n=OF.hordemaps.BOARDS
local y=w.y+ep+(fL-ep)*(cZ-0.5)/n
local du=G.BOARD_SHIFT[cZ]or 0
local x=w.x-hi*back+hk*du
local z=w.z-hj*back+hl*du
local long=(width+70)/G.PLANK_LONG
return x,y,z,G.BOARD_ROLL[cZ]or 0,long
end
function G.board_up(eq,n)
local total=OF.hordemaps.BOARDS
for at,s in ipairs(G.TEAR_ORDER)do
if s==eq then return at>total-n end
end
return eq<=n
end
function G.clear_windows()for _,gK in ipairs(W.objs)do
for _,o in ipairs(gK.all)do
if aa(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
end
W.objs,W.text={},nil
return true
end
function G.build_windows()
local text=gGlobalSyncTable[OF.hordemaps.WIN_KEY]if text==W.text then return false end
G.clear_windows()W.text=text
local eX,fM=cF(G.PLANK_GEO),cF(G.FRAME_GEO)for index,w in ipairs(OF.hordemaps.published_windows())do
local yaw=w.yaw or 0
local dv={all={},slots={},n=OF.hordemaps.BOARDS,w=w,fresh=true}
local _,_,_,eY=G.opening(w)if eY<=0 then
local hm,hn=coss(yaw),-sins(yaw)for _,er in ipairs({-1,1})do
local o=piece(fM,w.x+hm*95*er,w.y,w.z+hn*95*er,yaw,0.12,0.9,0.12)if o~=nil then table.insert(dv.all,o)end
end
end
for es=1,OF.hordemaps.BOARDS do
local x,y,z,et,long=G.board_home(w,es)
local fN=G.PLANK_SCALE
local o=piece(eX,x,y,z,yaw,fN*long,fN,fN,et)if o~=nil then
table.insert(dv.all,o)dv.slots[es]={o=o,up=true,x=x,y=y,z=z,roll=et,long=long}end
end
W.objs[index]=dv
end
return true
end
local function c_()return OF.gamemodes.room_now()end
local function cl(gL,fO,s,now)s.anim={kind="tear",at=now,seed=(fO*7919+#gL.all*31)%1000}al(s.o,SOUND_GENERAL_OPEN_WOOD_DOOR)end
local function cG(gM,ho,s,now)
local w=gM.w
local fP,fQ,fR,cm,yaw
local a=s.anim
if a~=nil and a.kind=="tear"and a.px~=nil then
fP,fQ,fR,cm,yaw=a.px,a.py,a.pz,a.pitch or 0,a.yaw or(w.yaw or 0)else
local hq,hr=sins(w.yaw or 0),coss(w.yaw or 0)
local _,_,_,dw=G.opening(w)fP,fR=s.x-hq*(dw>0 and 110 or 90),s.z-hr*(dw>0 and 110 or 90)fQ=(w.oy or w.y)+6
cm,yaw=0x4000,(w.yaw or 0)+0x1800
end
s.anim={kind="fix",at=now,fx=fP,fy=fQ,fz=fR,pitch=cm,yaw=yaw}ai(s.o,true)end
function G.board_frame(gN,s,now)
local w=gN.w
local o=s.o
local yaw=w.yaw or 0
local sc=G.PLANK_SCALE
local a=s.anim
if a==nil then
if s.placedUp==s.up and s.placedObj==o then return end
s.placedUp,s.placedObj=s.up,o
ai(o,s.up)if s.up then place(o,s.x,s.y,s.z,0,yaw,s.roll,sc*s.long,sc,sc)end
return
end
s.placedUp=nil
local f=now-a.at
local ix,iz=sins(yaw),coss(yaw)
local rx,rz=coss(yaw),-sins(yaw)if a.kind=="tear"then
if f<G.TEAR_SHAKE then
local j=math.sin(f*2.3)*4
place(o,s.x+rx*j-ix*f*1.5,s.y+math.sin(f*3.1)*2,s.z+rz*j-iz*f*1.5,0,yaw,s.roll+math.floor(math.sin(f*3)*0x200),sc*s.long,sc,sc)ai(o,true)return
end
if a.px==nil then
a.px,a.py,a.pz=s.x-ix*9,s.y,s.z-iz*9
local c0=((a.seed%2)==0)and 1 or-1
a.vx,a.vz=-ix*13+rx*c0*2.5,-iz*13+rz*c0*2.5
a.vy=8+(a.seed%5)a.pitch,a.yaw,a.spin=0,yaw,(0x700+(a.seed%7)*0x80)*c0
a.roll=s.roll
a.ground=OF.util.optional("find_floor_height",nil,a.px-ix*160,s.y+50,a.pz-iz*160)if type(a.ground)~="number"or a.ground<-10000 then a.ground=w.oy or w.y end
al(o,SOUND_GENERAL_BREAK_BOX)if OF.hordeshow~=nil and type(OF.hordeshow.splinters)=="function"then
pcall(OF.hordeshow.splinters,a.px,a.py,a.pz,a.seed,a.ground)end
end
if not a.landed then
a.px,a.py,a.pz=a.px+a.vx,a.py+a.vy,a.pz+a.vz
a.vy=a.vy-G.BOARD_FALL
a.pitch=(a.pitch+a.spin)%0x10000
a.roll=math.floor(a.roll*0.9)if a.py<=a.ground+6 and a.vy<0 then
if not a.bounced then
a.bounced=true
a.py,a.vy=a.ground+6,-a.vy*0.3
a.vx,a.vz=a.vx*0.4,a.vz*0.4
a.spin=math.floor(a.spin*0.3)al(o,SOUND_GENERAL_BOX_LANDING)else
a.landed,a.landAt=true,f
a.py,a.pitch,a.roll=a.ground+6,0x4000,0
end
end
place(o,a.px,a.py,a.pz,a.pitch,a.yaw,a.roll,sc*s.long,sc,sc)ai(o,true)return
end
local eu=f-a.landAt
if eu<G.LIE_FRAMES then
place(o,a.px,a.py,a.pz,0x4000,a.yaw,0,sc*s.long,sc,sc)ai(o,true)elseif eu<G.LIE_FRAMES+G.SINK_FRAMES then
local k=(eu-G.LIE_FRAMES)/G.SINK_FRAMES
place(o,a.px,a.py-14*k,a.pz,0x4000,a.yaw,0,sc*s.long*(1-0.3*k),sc*(1-k),sc)ai(o,true)else
s.anim=nil
ai(o,s.up)end
return
end
local n=G.FIX_FRAMES
if f>=n+4 then
s.anim=nil
place(o,s.x,s.y,s.z,0,yaw,s.roll,sc*s.long,sc,sc)ai(o,s.up)return
end
if f>=n then
if not a.knocked then
a.knocked=true
al(o,SOUND_GENERAL_POUND_WOOD_POST)end
local j=math.sin((f-n)*2.6)*(n+4-f)place(o,s.x-ix*j*0.6,s.y,s.z-iz*j*0.6,0,yaw,s.roll+math.floor(j*0x40),sc*s.long,sc,sc)return
end
local t=f/n
local e=1-(1-t)*(1-t)
local hs=math.max(a.fy,s.y)+70
local u=1-e
local x=a.fx*u+s.x*e
local z=a.fz*u+s.z*e
local y=a.fy*u*u+hs*2*u*e+s.y*e*e
local turn=cn(yaw-a.yaw)place(o,x,y,z,math.floor(a.pitch*u),a.yaw+math.floor(turn*e),math.floor(s.roll*e),sc*s.long,sc,sc)if f==0 then al(o,SOUND_GENERAL_SWISH_AIR)end
end
function G.show_boards(boards)
local now=c_()for index,b2 in ipairs(W.objs)do
local n=boards[index]or OF.hordemaps.BOARDS
for c1,s in pairs(b2.slots)do
local up=G.board_up(c1,n)if b2.fresh then
s.up=up
elseif up~=s.up then
s.up=up
if up then cG(b2,c1,s,now)else cl(b2,c1,s,now)end
end
G.board_frame(b2,s,now)end
b2.n,b2.fresh=n,false
end
end
function G.tearing_at(x,y,z)for _,w in ipairs(OF.hordemaps.published_windows())do
local ht,hu,hv=aY(w)
local dx,dz=ht-x,hv-z
if dx*dx+dz*dz<=45*45 and math.abs(hu-y)<150 then return w.x,w.y,w.z end
end
return nil
end
function G.window_near(x,y,z,eZ)
local best,bP=nil,nil
for index,w in ipairs(OF.hordemaps.published_windows())do
local dx,dy,dz=w.x-x,w.y-y,w.z-z
local d=math.sqrt(dx*dx+dz*dz)if d<=eZ and math.abs(dy)<200 and(bP==nil or d<bP)then best,bP=index,d end
end
return best,bP
end
function G.frame()G.light_back()G.build_windows()
local data=G.latest()G.show_boards(data.boards)G.draw_frame()G.flush_hits(false)end
function G.stand_down()G.clear_bodies()G.clear_windows()G.forget_hits()aB.text,aB.data=nil,nil
a0=nil
G.drop_draw_clock()if OF.util.is_host()then G.end_stream()end
G.forget()G.ownText=nil
G.LURES,G.ICE={},{}return true
end
