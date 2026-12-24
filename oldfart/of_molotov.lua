OF=OF or{}
OF.molotov=OF.molotov or{}
local G=OF.molotov
G.ROW,G.TOOL,G.PROP="molotov","molotov","molotov"G.GEO="of_molotov_geo"G.SHARD_GEO={"of_molotov_shard_a_geo","of_molotov_shard_b_geo","of_molotov_shard_c_geo"}G.PACKET="mlfly"G.SIZE=1.0
G.SPIN=0x1100
G.LIFE=150
G.CATCH=75
G.OWN_GRACE=12
G.WAIT=40
G.SHARDS_LO,G.SHARDS_HI=6,9
G.CRACK={{"SOUND_GENERAL_BREAK_BOX",1}}G.CATCH_SOUND="SOUND_GENERAL_FLAME_OUT"G.PATCH_R_LO,G.PATCH_R_HI=260,360
G.PATCH_LIFE=6*30
G.PATCH_GROW,G.PATCH_FADE=10,30
G.FLAMES_LO,G.FLAMES_HI=26,34
G.FLOOR_BELOW=600
G.FLAME_SIZE=1.6
G.FLAME_LIFT=26
G.FIRE_GEO="of_molotov_fire%d_geo"G.FIRE_FRAMES,G.FIRE_STEP=4,3
G.FIRE_SIZE=1.0
G.SCORCH_GEO="of_molotov_scorch%d_geo"G.SCORCH_STEPS,G.SCORCH_R,G.SCORCH_LINGER=4,50,90
G.EMBER_GEO="of_molotov_ember_geo"G.EMBERS_MOST,G.EMBER_EVERY,G.EMBER_LIFE=10,4,40
G.PATCH_MOST=6
G.OWN_PATCHES=2
G.BURN_TALL=90
G.BURN_EVERY=45
G.ENEMY_EVERY=30
G.FIRE_ATTACK="ATTACK_FROM_ABOVE"
local S={fliers={},patches={},seq=0,readyAt=-9999,burnAt=-9999,model={},flying=0,scorches={}}G.state=S
local function now()return get_global_timer~=nil and get_global_timer()or 0
end
local function me()return network_global_index_from_local~=nil and network_global_index_from_local(0)or 0
end
local function J(name)
local al=S.model[name]if al==nil then
local id=OF.util.optional("smlua_model_util_get_id",nil,name)al=(type(id)=="number"and id~=E_MODEL_ERROR_MODEL)and id or false
S.model[name]=al
end
return al or nil
end
local function am(o)o.oIntangibleTimer=-1
end
local function P(model,x,y,z,size)if model==nil or id_bhvStaticObject==nil or not OF.util.asks(OF.slots,"spawn_non_sync")then
return nil
end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,am)if o~=nil then OF.util.optional("obj_scale",nil,o,size or 1)end
return o
end
local function U(o)if OF.util.owns(o)then
OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function R(o,name,a6)if OF.util.asks(OF.arms,"sound_layer")and o~=nil then
if OF.arms.sound_layer(name,a6 or 1,o,1,true)~=nil then return true end
end
local bits=rawget(_G,name)if type(bits)~="number"then return false end
if o~=nil and OF.util.asks(OF.sounds,"play_from")then return OF.sounds.play_from(o,bits)~=false end
if OF.util.asks(OF.sounds,"play")then return OF.sounds.play(bits)~=false end
return false
end
local function aK(seed)
local s=math.floor(math.abs(seed))%2147483647
if s==0 then s=1 end
return function(bh,bu)s=(s*48271)%2147483647
return bh+(bu-bh)*(s/2147483647)end
end
function G.hears(gi,ay)
local bi=OF.groups
if bi==nil or not bi.free_here()then return false end
if gi==me()then return true end
local li=OF.util.local_from_global(gi)if li==nil or li==0 or not bi.beside(li)or bi.of(li)~=bi.FREE then return false end
if not ay then return true end
local K=OF.kit
return K~=nil and type(K.carries)=="function"and K.carries(gi,G.TOOL)==true
end
function G.swing(m,a7)if m==nil or m.playerIndex~=0 then return false end
local K=OF.kit
if K==nil then return false end
local c=K.charging
if c~=nil and c.kind==G.TOOL and(K.clock or 0)-c.last>1 then
K.charging,c=nil,nil
end
if c~=nil and c.kind~=G.TOOL then c=nil end
if c==nil then
if not a7 then return false end
if type(K.throw_footing)=="function"and not K.throw_footing(m)then return false end
local ok,why=G.may_throw()if not ok then return false,why end
K.charging={kind=G.TOOL,at=K.clock or 0,last=K.clock or 0}if OF.util.asks(OF.throws,"start")then
OF.throws.start(m,"nade_pin",G.PROP,nil,function()
local az=K.charging
return az~=nil and az.kind==G.TOOL and(K.clock or 0)-az.last<=1
end)end
return true
end
c.last=K.clock or 0
if type(K.b_held)=="function"and K.b_held(m)then return false end
local share=type(K.charge_share)=="function"and K.charge_share()or 1
K.charging=nil
local aX=type(K.aiming)=="function"and K.aiming(m)==true
return G.throw(m,aX,share)end
function G.may_throw()if not OF.util.asks(OF.shooter,"throw_line")then return false,"The throw is not loaded."end
if now()<S.readyAt then return false end
local mine=me()for _,f in pairs(S.fliers)do
if f.owner==mine then return false end
end
return true
end
function G.throw(m,aE,share)
local ok,why=G.may_throw()if not ok then return false,why end
local function release(at)return G.launch(m,aE,share,at)end
if not OF.util.asks(OF.throws,"start")then return release(nil)end
local long=aE or(share or 1)>=(OF.throws.LOB_BELOW or 0.4)return OF.throws.start(m,long and"nade_far"or"nade_lob",G.PROP,release)==true
end
function G.launch(m,aF,share,at)if m==nil or not OF.util.asks(OF.shooter,"throw_line")then return false end
if not OF.groups.free_here()then return false end
local ox,oy,oz,yaw,speed,a8=OF.shooter.throw_line(m,aF==true,share,at)if ox==nil then return false end
S.seq=(S.seq+1)%4096
S.readyAt=now()+G.WAIT
local data={ofp=G.PACKET,b=0,s=S.seq,o=me(),x=math.floor(ox+0.5),y=math.floor(oy+0.5),z=math.floor(oz+0.5),w=math.floor(yaw)%0x10000,sp=speed,vy=a8,q=math.floor(OF.util.clamp(aF and 1 or(tonumber(share)or 1),0,1)*10+0.5)}
OF.groups.send("FREE",OF.packet_stamp(data))
local f=G.fly(data)if f~=nil and f.o~=nil and OF.util.asks(OF.shooter,"fp_launched")then OF.shooter.fp_launched(f.o)end
R(m.marioObj,"SOUND_ACTION_THROW",1)return true
end
function G.fly(data)
local id=tostring(data.o)..":"..tostring(data.s)if S.fliers[id]~=nil then return S.fliers[id]end
local yaw=tonumber(data.w)or 0
local speed=tonumber(data.sp)or 0
local f={id=id,owner=data.o,seq=data.s,age=0,q=tonumber(data.q)or 10,x=data.x,y=data.y,z=data.z,vx=speed*math.sin(yaw*math.pi/0x8000),vz=speed*math.cos(yaw*math.pi/0x8000),vy=tonumber(data.vy)or 0,yaw=yaw,}f.o=P(J(G.GEO),f.x,f.y,f.z,G.SIZE)if f.o~=nil then f.o.oFaceAngleYaw=yaw end
S.fliers[id]=f
S.flying=S.flying+1
return f
end
local function ae(f)if f==nil or S.fliers[f.id]==nil then return end
S.fliers[f.id]=nil
S.flying=math.max(0,S.flying-1)end
OF.packet_kind(G.PACKET,{round=true,fields={b="int",s="int",o="gi",x="int",y="int",z="int",w="int?",sp="finite?",vy="finite?",q="int?"}},function(data)if data.o==me()then return end
if data.b==1 then
if not G.hears(data.o,false)then return end
local f=S.fliers[tostring(data.o)..":"..tostring(data.s)]if f~=nil then G.burst(f,data.x,data.y,data.z,0,1,0)end
return
end
if not G.hears(data.o,true)then return end
G.fly(data)end)
local function ao(f)for _,entry in ipairs(OF.util.connected_players())do
local a9=entry.localIndex
local o=gMarioStates[a9]
local bj=entry.np~=nil and entry.np.globalIndex or nil
if o~=nil and o.pos~=nil and bj~=nil and(a9==0 or OF.groups.beside(a9))and not(bj==f.owner and f.age<G.OWN_GRACE)then
local dx,dy,dz=f.x-o.pos.x,f.y-(o.pos.y+80),f.z-o.pos.z
if dx*dx+dy*dy+dz*dz<=G.CATCH*G.CATCH then return true end
end
end
return false
end
local function ap(f)f.age=f.age+1
if f.o~=nil and f.o.activeFlags==0 then f.o=nil end
local g=(OF.shooter~=nil and tonumber(OF.shooter.THROW_GRAVITY))or 2.5
local ba=(OF.shooter~=nil and tonumber(OF.shooter.THROW_VY_MAX))or 77.5
f.vy=math.max(-ba,f.vy-g)
local ag=OF.util.optional("collision_find_surface_on_ray",nil,f.x,f.y,f.z,f.vx,f.vy,f.vz)if ag~=nil and ag.surface~=nil and ag.hitPos~=nil then
local n=ag.surface.normal
local bk,ny,bl=n~=nil and n.x or 0,n~=nil and n.y or 1,n~=nil and n.z or 0
G.burst(f,ag.hitPos.x+bk*4,ag.hitPos.y+ny*4,ag.hitPos.z+bl*4,bk,ny,bl)return
end
f.x,f.y,f.z=f.x+f.vx,f.y+f.vy,f.z+f.vz
if f.o~=nil then
f.o.oPosX,f.o.oPosY,f.o.oPosZ=f.x,f.y,f.z
f.o.oFaceAnglePitch=(f.o.oFaceAnglePitch+G.SPIN)%0x10000
end
if f.owner==me()and ao(f)then
OF.groups.send("FREE",OF.packet_stamp({ofp=G.PACKET,b=1,s=f.seq,o=f.owner,x=math.floor(f.x+0.5),y=math.floor(f.y+0.5),z=math.floor(f.z+0.5)}))G.burst(f,f.x,f.y,f.z,0,1,0)return
end
if f.age>G.LIFE then G.burst(f,f.x,f.y,f.z,0,1,0)end
end
function G.burst(f,x,y,z,bw,bD,bx)if f==nil or f.burst then return nil end
f.burst=true
ae(f)
local o=f.o
for _,aG in ipairs(G.CRACK)do R(o,aG[1],aG[2])end
if o~=nil then
if OF.util.asks(OF.kit,"hide")then OF.kit.hide(o)end
S.gone=S.gone or{}S.gone[#S.gone+1]={o=o,at=now()+20}end
local aL=aK(x*31+z*17+(f.seq or 0)*7919+(f.owner or 0))G.shards(x,y,z,aL)
local fx,fz=x+(bw or 0)*30,z+(bx or 0)*30
local floor=OF.util.optional("find_floor_height",nil,fx,y+60,fz)if type(floor)~="number"or floor<y-G.FLOOR_BELOW or floor<=-10000 then return nil end
local q=OF.util.clamp((tonumber(f.q)or 10)/10,0,1)
local p=G.light(fx,floor,fz,G.PATCH_R_LO+(G.PATCH_R_HI-G.PATCH_R_LO)*q,f.owner,aL)if p~=nil and p.flames[1]~=nil then R(p.flames[1].o,G.CATCH_SOUND,1)end
return p
end
function G.shards(x,y,z,T)if OF.slots==nil or OF.slots.spawn_non_sync==nil or id_bhvBreakBoxTriangle==nil then return 0 end
T=T or aK(x+z)
local made=0
local n=math.floor(T(G.SHARDS_LO,G.SHARDS_HI+0.99))for i=1,n do
local model=J(G.SHARD_GEO[(i-1)%#G.SHARD_GEO+1])if model~=nil then
local o=OF.slots.spawn_non_sync(id_bhvBreakBoxTriangle,model,x,y+8,z,function(X)X.oMoveAngleYaw=math.floor(T(0,65535))X.oForwardVel=T(4,11)X.oVelY=T(8,22)X.oGravity=-2.6
X.oFaceAnglePitch=math.floor(T(0,65535))X.oFaceAngleRoll=math.floor(T(0,65535))X.oAngleVelPitch=math.floor(T(-0x1400,0x1400))X.oAngleVelRoll=math.floor(T(-0x1400,0x1400))X.oAnimState=2
OF.util.optional("obj_scale",nil,X,T(1.6,2.4))end)if o~=nil then made=made+1 end
end
end
if id_bhvSparkleSpawn~=nil and E_MODEL_SPARKLES~=nil then
OF.slots.spawn_non_sync(id_bhvSparkleSpawn,E_MODEL_SPARKLES,x,y+20,z,nil)end
S.shardsMade=(S.shardsMade or 0)+made
return made
end
function G.light(x,y,z,r,owner,N)N=N or aK(x+z)
local own,aa=0,nil
for i,p in ipairs(S.patches)do
if p.owner==owner then
own=own+1
if aa==nil then aa=i end
end
end
if own>=G.OWN_PATCHES and aa~=nil then G.put_out(aa)end
while#S.patches>=G.PATCH_MOST do G.put_out(1)end
local p={x=x,y=y,z=z,r=r,at=now(),owner=owner,flames={},seen={},id=(S.lit or 0)+1}S.lit=p.id
local count=r>=(G.PATCH_R_LO+G.PATCH_R_HI)/2 and G.FLAMES_HI or G.FLAMES_LO
local spots={{0,0,1.3}}
local aH={{0.3,0.2,1.1,1.25},{0.6,0.35,0.9,1.05},{0.88,0.45,0.62,0.8}}
local left=count-1
for i,aq in ipairs(aH)do
local n=i==#aH and left or math.floor(left*aq[2]/1.0+0.5)left=left-n
local turn=N(0,6.28)for k=1,n do
local a=turn+(k/n)*2*math.pi+N(-0.15,0.15)
local d=r*aq[1]*N(0.9,1.08)spots[#spots+1]={math.cos(a)*d,math.sin(a)*d,N(aq[3],aq[4])}end
end
local own=false
for _,s in ipairs(spots)do
local bn,bo=x+s[1],z+s[2]
local fy=OF.util.optional("find_floor_height",nil,bn,y+120,bo)if type(fy)=="number"and math.abs(fy-y)<=140 then
local frame=math.floor(N(1,G.FIRE_FRAMES+0.99))
local o=P(own and J(string.format(G.FIRE_GEO,frame))or E_MODEL_RED_FLAME,bn,fy,bo,0.05)if o~=nil then
if own then
o.oFaceAngleYaw=math.floor(N(0,65535))else
OF.util.optional("obj_set_billboard",nil,o)end
if o.header~=nil and o.header.gfx~=nil then o.header.gfx.skipInViewCheck=true end
local k=s[3]*(r/G.PATCH_R_LO)p.flames[#p.flames+1]={o=o,size=k*(own and G.FIRE_SIZE or G.FLAME_SIZE),tall=N(0.8,1.35),phase=N(0,6.28),y=fy,frame=frame,step=math.floor(N(0,G.FIRE_STEP-0.01)),own=own}end
end
end
p.scorchStep=1
local nx,bp,nz,aA,size=G.scorch_fit(x,y,z,r*1.15)p.scorch=P(J(string.format(G.SCORCH_GEO,1)),x+nx*aA,y+bp*aA,z+nz*aA,size/G.SCORCH_R)if p.scorch~=nil then
p.scorch.oFaceAnglePitch=math.floor(math.acos(math.max(-1,math.min(1,bp)))*0x8000/math.pi)p.scorch.oFaceAngleYaw=(nx==0 and nz==0)and math.floor(N(0,65535))or(OF.util.optional("atan2s",0,nz,nx)or 0)p.scorch.oFaceAngleRoll=0
end
p.embers={}S.patches[#S.patches+1]=p
return p
end
G.SCORCH_STRAY=14
G.SCORCH_SHRINK={1.0,0.8,0.62,0.48,0.36}G.SCORCH_LIFT_MOST=10
function G.scorch_fit(x,y,z,aM)
local function aJ(a_)
local aN={{0,0,0}}for _,f in ipairs({0.5,1.0})do
for k=0,7 do
local a=k*math.pi/4+(f<1 and math.pi/8 or 0)
local dx,dz=math.cos(a)*a_*f,math.sin(a)*a_*f
local bb=OF.util.optional("find_floor_height",nil,x+dx,y+160,z+dz)if type(bb)=="number"and math.abs(bb-y)<=220 then aN[#aN+1]={dx,bb-y,dz}end
end
end
return aN
end
local function bq(a0)
local n,sx,sz,sy,aO,aP,aQ,aR,aS=0,0,0,0,0,0,0,0,0
for _,q in ipairs(a0)do
n=n+1
sx,sz,sy=sx+q[1],sz+q[3],sy+q[2]aO,aP,aQ=aO+q[1]*q[1],aP+q[3]*q[3],aQ+q[1]*q[3]aR,aS=aR+q[1]*q[2],aS+q[3]*q[2]end
local mx,mz,my=sx/n,sz/n,sy/n
local a1,a2,aI=aO/n-mx*mx,aP/n-mz*mz,aQ/n-mx*mz
local a3,a4=aR/n-mx*my,aS/n-mz*my
local aT=a1*a2-aI*aI
local a,b=0,0
if math.abs(aT)>1e-6 then
a,b=(a3*a2-a4*aI)/aT,(a4*a1-a3*aI)/aT
end
local c=my-a*mx-b*mz
local bd,lo=-1e9,1e9
for _,q in ipairs(a0)do
local d=q[2]-(c+a*q[1]+b*q[3])bd,lo=math.max(bd,d),math.min(lo,d)end
return a,b,c,bd,lo
end
local aU,a,b,c,hi,br
for _,f in ipairs(G.SCORCH_SHRINK)do
aU=aM*f
a,b,c,hi,br=bq(aJ(aU))if hi-br<=G.SCORCH_STRAY then break end
end
hi=math.min(hi,G.SCORCH_LIFT_MOST)
local aV=math.sqrt(a*a+1+b*b)
local bz,bs,bA=-a/aV,1/aV,-b/aV
return bz,bs,bA,(c+math.max(0,hi))*bs+2,aU
end
function G.put_out(i,av)
local p=S.patches[i]if p==nil then return end
for _,bB in ipairs(p.flames)do U(bB.o)end
for _,e in ipairs(p.embers or{})do U(e.o)end
OF.util.le_let_go("mofire"..p.id)table.remove(S.patches,i)if p.scorch~=nil then
if av then
S.scorches=S.scorches or{}S.scorches[#S.scorches+1]={o=p.scorch,at=now()}else
U(p.scorch)end
end
end
local function ab(o,step,aB)if o==nil or o.activeFlags==0 then return aB end
step=math.max(0,math.min(G.SCORCH_STEPS,step))if step==aB then return aB end
local model=step>0 and J(string.format(G.SCORCH_GEO,step))or E_MODEL_NONE
if model~=nil and OF.util.asks(OF.slots,"set_model")then OF.slots.set_model(o,model)end
return step
end
local function ad()
local t=now()for i=#S.scorches,1,-1 do
local sc=S.scorches[i]
local left=1-(t-sc.at)/G.SCORCH_LINGER
if left<=0 or sc.o==nil or sc.o.activeFlags==0 then
U(sc.o)table.remove(S.scorches,i)else
sc.step=ab(sc.o,math.ceil(left*G.SCORCH_STEPS),sc.step or G.SCORCH_STEPS)end
end
end
local function aj(p,ak,k)
local model=J(G.EMBER_GEO)if model~=nil and ak%G.EMBER_EVERY==0 and#p.embers<G.EMBERS_MOST and k>0.3 then
local a=ak*2.399
local d=p.r*0.7*((ak*37)%100)/100
local ex,ez=p.x+math.cos(a)*d,p.z+math.sin(a)*d
local o=P(model,ex,p.y+30,ez,1)if o~=nil then
OF.util.optional("obj_set_billboard",nil,o)p.embers[#p.embers+1]={o=o,at=ak,vx=math.cos(a*1.7)*0.8,vz=math.sin(a*1.3)*0.8,vy=2.4+(ak%7)*0.25}end
end
for j=#p.embers,1,-1 do
local e=p.embers[j]
local aC=ak-e.at
if aC>=G.EMBER_LIFE or e.o.activeFlags==0 then
U(e.o)table.remove(p.embers,j)else
e.o.oPosX,e.o.oPosY,e.o.oPosZ=e.o.oPosX+e.vx+math.sin(aC*0.3+j)*0.6,e.o.oPosY+e.vy,e.o.oPosZ+e.vz
OF.util.optional("obj_scale",nil,e.o,1.2*(1-aC/G.EMBER_LIFE)+0.2)end
end
end
function G.burn_me(p)
local m=gMarioStates[0]if m==nil or m.pos==nil then return false end
local dx,dz=m.pos.x-p.x,m.pos.z-p.z
if dx*dx+dz*dz>p.r*p.r*0.9 then return false end
local aw=OF.util.optional("find_floor_height",nil,m.pos.x,m.pos.y+80,m.pos.z)
local under=type(aw)=="number"and aw or p.y
if math.abs(under-p.y)>140 or m.pos.y-under>G.BURN_TALL then return false end
if now()-S.burnAt<G.BURN_EVERY then return false end
local aW=OF.powerups
if aW==nil or type(aW.ball_may_touch)~="function"or not aW.ball_may_touch(m)then return false end
local K=OF.kit
local bt=OF.util.local_from_global(p.owner)if K~=nil and type(K.stands_down)=="function"and bt~=nil and K.stands_down(bt)then return false end
S.burnAt=now()if aW.iced~=nil and aW.iced[0]~=nil and aW.iced[0].on and(tonumber(m.freeze)or 0)>0 then
m.freeze=0
return true
end
if type(aW.duck_shell)=="function"and aW.duck_shell(m)then return true end
return type(aW.set_alight)=="function"and aW.set_alight(m)==true
end
function G.burn_enemies(p)
local a5=OF.powerups
if a5==nil or type(a5.each_enemy)~="function"or type(a5.strike)~="function"then return 0 end
local ax=_G[G.FIRE_ATTACK]if type(ax)~="number"then return 0 end
local n=0
a5.each_enemy(function(o)if not a5.may_hit_enemy(o)then return end
local dx,dy,dz=(o.oPosX or 0)-p.x,(o.oPosY or 0)-p.y,(o.oPosZ or 0)-p.z
if dx*dx+dz*dz<=p.r*p.r and dy>-120 and dy<220 then
if type(a5.let_go)=="function"then a5.let_go(o)end
if a5.strike(o,ax,p.x,p.y+20,p.z)then n=n+1 end
end
end)return n
end
local function ah()
local t=now()for i=#S.patches,1,-1 do
local p=S.patches[i]
local O=t-p.at
if O>=G.PATCH_LIFE then
G.put_out(i,true)if OF.util.asks(OF.util,"puff")then
OF.util.puff(E_MODEL_SMOKE,p.x,p.y+40,p.z,2.2,24,3,2)end
else
local k=math.min(1,O/G.PATCH_GROW)*math.min(1,(G.PATCH_LIFE-O)/G.PATCH_FADE)for j,fl in ipairs(p.flames)do
local o=fl.o
if o~=nil and o.activeFlags~=0 then
local aY=1+0.12*math.sin(O*0.45+fl.phase)+0.06*math.sin(O*1.3+j)
local size=math.max(0.05,fl.size*k*aY)if fl.own then
if(O+fl.step)%G.FIRE_STEP==0 then
fl.frame=fl.frame%G.FIRE_FRAMES+1
local model=J(string.format(G.FIRE_GEO,fl.frame))if model~=nil and OF.util.asks(OF.slots,"set_model")then OF.slots.set_model(o,model)end
end
OF.util.optional("obj_scale_xyz",nil,o,size*1.25,size*fl.tall*(1+0.1*math.sin(O*0.7+fl.phase)),size*1.25)o.oFaceAngleYaw=(o.oFaceAngleYaw+0x60)%0x10000
else
o.oAnimState=(o.oAnimState+1)%8
OF.util.optional("obj_scale",nil,o,size)o.oPosY=fl.y+size*G.FLAME_LIFT
end
end
end
p.scorchStep=ab(p.scorch,math.ceil(math.min(1,O/20)*G.SCORCH_STEPS),p.scorchStep)aj(p,O,k)
local bf=1+0.15*math.sin(O*0.9)+0.08*math.sin(O*2.3)
OF.util.le_hold("mofire"..p.id,p.x,p.y+60,p.z,255,140,50,p.r*2.4,(1.2*k+0.2)*bf)if O%18==9 and OF.util.asks(OF.util,"puff")then
OF.util.puff(E_MODEL_SMOKE,p.x+math.sin(O)*p.r*0.3,p.y+140,p.z+math.cos(O)*p.r*0.3,1.4,30,3,2)end
if O%30==0 and p.flames[1]~=nil then
R(p.flames[1].o,"SOUND_AIR_BLOW_FIRE",1)end
G.burn_me(p)if O%G.ENEMY_EVERY==5 then G.burn_enemies(p)end
end
end
end
function G.forget_all()for _,f in pairs(S.fliers)do U(f.o)end
for i=#S.patches,1,-1 do G.put_out(i)end
for _,g in ipairs(S.gone or{})do U(g.o)end
for _,bC in ipairs(S.scorches or{})do U(bC.o)end
S.fliers,S.patches,S.gone,S.flying,S.scorches={},{},{},0,{}
local K=OF.kit
if K~=nil and type(K.charging)=="table"and K.charging.kind==G.TOOL then K.charging=nil end
return true
end
function G.busy()return S.flying>0 or#S.patches>0 or(S.gone~=nil and#S.gone>0)or(S.scorches~=nil and#S.scorches>0)end
function G.frame()if not G.busy()then return false end
if not OF.groups.free_here()then
G.forget_all()return false
end
for _,f in pairs(S.fliers)do ap(f)end
if#S.patches>0 then ah()end
if S.scorches~=nil and#S.scorches>0 then ad()end
if S.gone~=nil and#S.gone>0 then
local t=now()for i=#S.gone,1,-1 do
if t>=S.gone[i].at then
U(S.gone[i].o)table.remove(S.gone,i)end
end
end
return true
end
do
local K=OF.kit
if K~=nil then
K.EXTRA=K.EXTRA or{}K.EXTRA[G.TOOL]=function(m,bg)return G.swing(m,bg)end
K.ROW_OF=K.ROW_OF or{}K.ROW_OF[G.TOOL]=G.ROW
end
end
local function ai(aZ)if OF.groups==nil or type(OF.groups.on)~="function"then return end
OF.groups.on(aZ,function(aD)if type(aD)=="table"and aD.localIndex~=nil and aD.localIndex~=0 then return end
G.forget_all()end)end
ai("entered")ai("ended")ai("left")ai("returned")ai("free")hook_event(HOOK_UPDATE,function()G.frame()end,{group="FREE"})hook_event(HOOK_ON_LEVEL_INIT,function()G.forget_all()end,{group="FREE"})
function G.ready()return true
end
