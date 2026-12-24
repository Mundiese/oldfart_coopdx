OF=OF or{}
OF.warheads=OF.warheads or{}
local G=OF.warheads
G.MODEL_SCALE=0.25
G.GEO={sticky="of_wh_sticky_geo",charge="of_wh_charge_geo",fan="of_wh_fan_geo",beam="of_wh_beam_geo",smoke="of_wh_canister_geo",whirl="of_wh_orb_geo",swirl="of_wh_swirl_geo",}G.KIND={sticky=1,charge=2,fan=3,smoke=4,whirl=5}G.KIND_KEY={}for key,n in pairs(G.KIND)do G.KIND_KEY[n]=key end
G.SPEC={sticky={name="Sticky bomb",size=1.5,stick=true,players=true,fuse=75,reach=560,life=150},charge={name="Remote charge",size=1.4,stick=true,placed=true,reach=720,life=150},fan={name="Fan mine",size=1.6,rest=true,placed=true,reach=680,life=120},smoke={name="Smoke shell",size=1.6,rest=true,pop=18,life=150},whirl={name="Whirl well",size=1.6,popOnHit=true,life=150},}G.MINE_ARM=45
G.TRIP_REACH=330
G.TRIP_CONE=0x2000
G.TRIP_TALL=170
G.TRIP_DELAY=8
G.BLAST_CONE=0x2800
G.BLAST_CLOSE=140
G.BEAM_HEIGHT=18
G.SMOKE_R=430
G.SMOKE_LIFE=14*30
G.SMOKE_GROW=50
G.SMOKE_FADE=90
G.WHIRL_R=760
G.WHIRL_LIFE=90
G.WHIRL_PULL_RIM=9
G.WHIRL_PULL_MID=30
G.WHIRL_HOLD=70
G.CATCH=80
G.PASS_REACH=110
G.PASS_REST=15
G.OWN_GRACE=10
G.PLACED_MOST=12
G.OWN_MOST={charge=1,fan=2}G.TACTICAL_WAIT=300
G.LOBBY_WAIT=150
G.FREE_ROW={sticky="stickybomb",charge="remotecharge",fan="fanmine",smoke="smokeshell",whirl="whirlwell"}G.FREE_TOOL={sticky="whsticky",charge="whcharge",fan="whfan",smoke="whsmoke",whirl="whirl"}G.FREE_WAIT={sticky=45,charge=30,fan=30,smoke=90,whirl=150}G.FREE_CLOUDS=2
G.FREE_PLACED_MOST=10
G.FREE_KEY="ofWhFree"G.PLACED_KEY="ofWhPlaced"G.PACKET_FLY,G.PACKET_STICK,G.PACKET_POP="whfly","whstk","whpop"G.PACKET_PUT,G.PACKET_DET,G.PACKET_TRIP,G.PACKET_BANG="whput","whdet","whtrip","whbang"G.PACKET_GONE="whgone"
local aq,aI=2.5,77.5
local S={fliers={},clouds={},wells={},placed={},seq=0,tactAt=-9999,shown=nil,passAt=-9999,models={},flyingN=0,freeAt={},shownFree=nil,}G.state=S
local H={list={},seq=0,pending={}}G.host=H
local HF={list={},seq=0,pending={}}G.hostFree=HF
local function now()return get_global_timer~=nil and get_global_timer()or 0
end
local function me()return network_global_index_from_local~=nil and network_global_index_from_local(0)or 0
end
local function av(key)
local name=G.GEO[key]if name==nil then return nil end
local aT=S.models[name]if aT==nil then
local id=OF.util.optional("smlua_model_util_get_id",nil,name)aT=(type(id)=="number"and id~=E_MODEL_ERROR_MODEL)and id or false
S.models[name]=aT
end
return aT or nil
end
local function aU(o)o.oIntangibleTimer=-1
end
local function P(key,x,y,z,size)
local model=av(key)if model==nil or id_bhvStaticObject==nil or not OF.util.asks(OF.slots,"spawn_non_sync")then
return nil
end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,aU)if o~=nil then OF.util.optional("obj_scale",nil,o,G.MODEL_SCALE*(size or 1))end
if o~=nil and OF.util.asks(OF.replay,"track")then OF.replay.track(o,model,false)end
return o
end
local function T(o)if OF.util.owns(o)then
OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function R(o,id)if id==nil then return end
if o~=nil and OF.util.asks(OF.sounds,"play_from")then
OF.sounds.play_from(o,id)elseif OF.util.asks(OF.sounds,"play")then
OF.sounds.play(id)end
end
local function X(gi)if type(gi)~="number"or gi<0 then return nil end
return OF.util.local_from_global(gi)end
local function aD(li,bb)
local ba=X(bb)if li==nil or ba==nil or li==ba then return li~=nil and li==ba end
return OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()and OF.teams.same(li,ba)end
local function ah(dx,dz)
local a=OF.util.optional("atan2s",nil,dz,dx)if type(a)=="number"then return a end
return math.floor(math.atan(dx,dz)*0x8000/math.pi)%0x10000
end
local function ad(a,b)
local d=(a-b)%0x10000
if d>0x8000 then d=d-0x10000 end
return math.abs(d)end
function G.classes_on()if not OF.util.asks(OF.arms,"on")or not OF.arms.on()then return false end
if not OF.util.asks(OF.arms,"class_now")then return false end
return true
end
local function ao(field)if not G.classes_on()then return nil end
local c=OF.arms.class_now()
local key=type(c)=="table"and c[field]or nil
if key==nil or G.SPEC[key]==nil then return nil end
return key
end
function G.lethal_now()return ao("lethal")end
function G.tactical_now()return ao("tactical")end
function G.tactical_wait()return math.max(0,S.tactAt-now())end
function G.free_scope()return OF.groups~=nil and type(OF.groups.free_here)=="function"and OF.groups.free_here()==true
end
function G.round_here()return G.classes_round()and not G.free_scope()end
function G.free_hears(bM)if not G.free_scope()or type(bM)~="number"then return false end
if bM==me()then return true end
local bw=X(bM)return bw~=nil and bw~=0 and OF.groups.beside(bw)and OF.groups.of(bw)==OF.groups.FREE
end
local function ak(bN,free)if not free then return OF.util.in_fight(bN)end
if bN~=0 and not OF.groups.beside(bN)then return false end
return not OF.util.asks(OF.powerups,"room_is_fighting")or OF.powerups.room_is_fighting()==true
end
G.touchable=ak
local function ae(data)data.sc=1
return OF.groups.send("FREE",OF.packet_stamp(data))end
G.send_free=ae
function G.throw(m,key,aV,share)
local spec=G.SPEC[key or""]if m==nil or m.playerIndex~=0 or spec==nil then return false end
if not G.round_here()then
if now()<(S.freeAt[key]or-9999)then return false end
S.freeAt[key]=now()+(G.FREE_WAIT[key]or G.LOBBY_WAIT)if key=="whirl"then S.tactAt=S.freeAt[key]end
elseif key=="smoke"or key=="whirl"then
if now()<S.tactAt then return false end
S.tactAt=now()+G.TACTICAL_WAIT
end
if key=="fan"then aV,share=false,0 end
local aJ=OF.gamemodes.current()
local function release(at)if OF.gamemodes.current()~=aJ then return false end
return G.launch(m,key,aV,share,at)end
if not OF.util.asks(OF.throws,"start")then return release(nil)end
local long=aV or(share or 1)>=(OF.throws.LOB_BELOW or 0.4)return OF.throws.start(m,long and"nade_far"or"nade_lob",key,release)==true
end
G.FAN_AHEAD=160
function G.fan_spot(m)
local yaw=(m.faceAngle.y or 0)%0x10000
local fx,fz=math.sin(yaw*math.pi/0x8000),math.cos(yaw*math.pi/0x8000)
local y0=m.pos.y+60
local d=G.FAN_AHEAD
local a2=OF.util.optional("collision_find_surface_on_ray",nil,m.pos.x,y0,m.pos.z,fx*d,0,fz*d)if a2~=nil and a2.surface~=nil and a2.hitPos~=nil then
local hx,hz=a2.hitPos.x-m.pos.x,a2.hitPos.z-m.pos.z
d=math.max(0,math.sqrt(hx*hx+hz*hz)-40)end
return m.pos.x+fx*d,y0,m.pos.z+fz*d,yaw,0,0
end
function G.launch(m,key,bx,share,at)if not OF.util.asks(OF.shooter,"throw_line")then return false end
local ox,oy,oz,yaw,speed,bg=OF.shooter.throw_line(m,bx==true,share,at)if ox==nil then return false end
S.seq=(S.seq+1)%4096
local bH=yaw
if key=="fan"then
ox,oy,oz,yaw,speed,bg=G.fan_spot(m)bH=yaw
end
local data={ofp=G.PACKET_FLY,k=G.KIND[key],s=S.seq,o=me(),x=math.floor(ox+0.5),y=math.floor(oy+0.5),z=math.floor(oz+0.5),w=math.floor(yaw)%0x10000,a=math.floor(bH)%0x10000,sp=speed,vy=bg}
local free=not G.round_here()if free then
if not G.free_scope()then return false end
ae(data)else
OF.util.send_all(OF.packet_stamp(data))end
local f=G.fly(data)if f~=nil and f.o~=nil and OF.util.asks(OF.shooter,"fp_launched")then OF.shooter.fp_launched(f.o)end
R(m.marioObj,SOUND_ACTION_THROW)return true
end
function G.fly(data)
local key=G.KIND_KEY[tonumber(data.k)or 0]
local spec=key~=nil and G.SPEC[key]or nil
if spec==nil then return nil end
local id=tostring(data.o)..":"..tostring(data.s)if S.fliers[id]~=nil then return S.fliers[id]end
local yaw=tonumber(data.w)or 0
local speed=tonumber(data.sp)or 0
local f={id=id,key=key,owner=data.o,seq=data.s,age=0,x=data.x,y=data.y,z=data.z,vx=speed*math.sin(yaw*math.pi/0x8000),vz=speed*math.cos(yaw*math.pi/0x8000),vy=tonumber(data.vy)or 0,aim=tonumber(data.a)or yaw,free=data.sc==1,}f.o=P(key,f.x,f.y,f.z,spec.size)S.fliers[id]=f
S.flyingN=S.flyingN+1
return f
end
OF.packet_kind(G.PACKET_FLY,{round=true,fields={k="int",s="int",o="gi",x="int",y="int",z="int",w="int",a="int",sp="finite",vy="finite",sc="int?"}},function(data)if data.sc==1 then
if not G.free_hears(data.o)or not G.lobby_flier(data)then return end
elseif not G.round_here()then
return
end
G.fly(data)end)
function G.classes_round()return OF.util.asks(OF.arms,"on")and OF.arms.on()==true
end
G.LOBBY_ROW,G.LOBBY_TOOL="whirlwell","whirl"
function G.lobby_flier(data)if type(data)~="table"then return false end
local key=G.KIND_KEY[tonumber(data.k)or 0]
local tool=key~=nil and G.FREE_TOOL[key]or nil
local K=OF.kit
return tool~=nil and K~=nil and type(K.carries)=="function"and K.carries(data.o,tool)==true
end
G.CHARGE_KIND="whirl"
local function aN(key)return key=="whirl"and G.CHARGE_KIND or("wh"..key)end
function G.free_refusal(key)
local mine=me()if key=="sticky"then
for _,f in pairs(S.fliers)do
if f.owner==mine and f.key=="sticky"then return"Your sticky bomb is still out"end
end
end
if now()<(S.freeAt[key]or-9999)then
if key=="whirl"then
return OF.lang.fill("The well gathers again in @ s",tostring(math.ceil((S.freeAt[key]-now())/30)))end
return""end
return nil
end
function G.lobby_swing(m,bO,key)key=key or"whirl"if m==nil or m.playerIndex~=0 or G.round_here()or G.SPEC[key]==nil then return false end
local K=OF.kit
if K==nil then return false end
local kind=aN(key)
local c=K.charging
if c~=nil and c.kind==kind and(K.clock or 0)-c.last>1 then
K.charging,c=nil,nil
end
if c~=nil and c.kind~=kind then c=nil end
if c==nil then
if not bO then return false end
if key=="charge"and G.free_set_off(m)then return true end
if type(K.throw_footing)=="function"and not K.throw_footing(m)then return false end
local no=G.free_refusal(key)if no~=nil then
if no==""then return false end
return false,no
end
if key=="fan"then return G.throw(m,key,false,0)end
K.charging={kind=kind,at=K.clock or 0,last=K.clock or 0}if OF.util.asks(OF.throws,"start")then
OF.throws.start(m,"nade_pin",key,nil,function()
local a5=K.charging
return a5~=nil and a5.kind==kind and(K.clock or 0)-a5.last<=1
end)end
return true
end
c.last=K.clock or 0
if type(K.b_held)=="function"and K.b_held(m)then return false end
local share=type(K.charge_share)=="function"and K.charge_share()or 1
K.charging=nil
local bz=type(K.aiming)=="function"and K.aiming(m)==true
return G.throw(m,key,bz,share)end
do
local K=OF.kit
if K~=nil then
K.EXTRA=K.EXTRA or{}K.ROW_OF=K.ROW_OF or{}for key,tool in pairs(G.FREE_TOOL)do
K.EXTRA[tool]=function(m,bP)return G.lobby_swing(m,bP,key)end
K.ROW_OF[tool]=G.FREE_ROW[key]end
end
end
local function J(f)if f==nil then return end
T(f.o)
OF.util.le_let_go("wh"..f.id)if S.fliers[f.id]~=nil then
S.fliers[f.id]=nil
S.flyingN=math.max(0,S.flyingN-1)end
end
local function ap(o,b2,cp,b3)if o==nil then return end
local bA=math.floor(math.acos(math.max(-1,math.min(1,cp or 1)))*0x8000/math.pi)o.oFaceAnglePitch=bA
o.oFaceAngleYaw=(b2==0 and b3==0)and 0 or ah(b2,b3)o.oFaceAngleRoll=0
end
G.face_normal=ap
local function aO(f)
local g=(OF.shooter~=nil and tonumber(OF.shooter.THROW_GRAVITY))or aq
local bQ=(OF.shooter~=nil and tonumber(OF.shooter.THROW_VY_MAX))or aI
f.vy=math.max(-bQ,f.vy-g)
local dx,dy,dz=f.vx,f.vy,f.vz
local aK=OF.util.optional("collision_find_surface_on_ray",nil,f.x,f.y,f.z,dx,dy,dz)if aK~=nil and aK.surface~=nil and aK.hitPos~=nil then
local n=aK.surface.normal
local b4,b5,b6=n~=nil and n.x or 0,n~=nil and n.y or 1,n~=nil and n.z or 0
f.x,f.y,f.z=aK.hitPos.x+b4*2,aK.hitPos.y+b5*2,aK.hitPos.z+b6*2
return"hit",b4,b5,b6
end
f.x,f.y,f.z=f.x+dx,f.y+dy,f.z+dz
return nil
end
local function bh(f,b7,cq,b8)if(cq or 0)>=0.5 then
f.vx,f.vy,f.vz=0,0,0
f.rest=true
local floor=OF.util.optional("find_floor_height",nil,f.x,f.y+40,f.z)if type(floor)=="number"and floor>-10000 then f.y=floor end
return true
end
local d=f.vx*b7+f.vz*b8
f.vx,f.vz=(f.vx-2*d*b7)*0.4,(f.vz-2*d*b8)*0.4
f.vy=math.min(f.vy,0)return false
end
local function aL(m)return m.pos.x,m.pos.y+80,m.pos.z
end
function G.stick(f,v,x,y,z)f.stuck={v=v,ox=x,oy=y,oz=z}f.vx,f.vy,f.vz=0,0,0
if f.fuseAt==nil and G.SPEC[f.key].fuse~=nil then f.fuseAt=f.age+G.SPEC[f.key].fuse end
if v~=nil and v>=0 and v==me()and OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.t("A sticky bomb is on you - touch somebody to pass it on"),"bad")end
end
OF.packet_kind(G.PACKET_STICK,{round=true,fields={o="gi",s="int",v="int",x="int",y="int",z="int",sc="int?"}},function(data)
local f=S.fliers[tostring(data.o)..":"..tostring(data.s)]if f==nil or f.free~=(data.sc==1)then return end
G.stick(f,data.v,data.x,data.y,data.z)end)
local function ax(f,v,x,y,z)
local data={ofp=G.PACKET_STICK,o=f.owner,s=f.seq,v=v,x=math.floor(x+0.5),y=math.floor(y+0.5),z=math.floor(z+0.5)}if f.free then ae(data)else OF.util.send_all(OF.packet_stamp(data))end
G.stick(f,v,data.x,data.y,data.z)end
local function aW(f)for _,entry in ipairs(OF.util.connected_players())do
local o=gMarioStates[entry.localIndex]
local bR=entry.np~=nil and entry.np.globalIndex or nil
if o~=nil and o.pos~=nil and bR~=nil and ak(entry.localIndex,f.free)and not(bR==f.owner and f.age<G.OWN_GRACE)then
local cr,by,cs=aL(o)
local dx,dy,dz=f.x-cr,f.y-by,f.z-cs
if dx*dx+dy*dy+dz*dz<=G.CATCH*G.CATCH then
return bR,dx,dy,dz
end
end
end
return nil
end
local function a6(f)
local st=f.stuck
if st.v~=nil and st.v>=0 then
local b9=X(st.v)
local o=b9~=nil and gMarioStates[b9]or nil
if o~=nil and o.pos~=nil then
local ct,by,cu=aL(o)return ct+st.ox,by+st.oy,cu+st.oz
end
return f.x,f.y,f.z
end
return st.ox,st.oy,st.oz
end
local function bd(f)if now()-S.passAt<G.PASS_REST then return false end
local mine=gMarioStates[0]if mine==nil or mine.pos==nil then return false end
for _,entry in ipairs(OF.util.connected_players())do
local bS=entry.localIndex
local o=gMarioStates[bS]if bS~=0 and o~=nil and o.pos~=nil and entry.np~=nil and ak(bS,f.free)then
local dx,dy,dz=o.pos.x-mine.pos.x,o.pos.y-mine.pos.y,o.pos.z-mine.pos.z
if dx*dx+dy*dy+dz*dz<=G.PASS_REACH*G.PASS_REACH then
S.passAt=now()ax(f,entry.np.globalIndex,f.stuck.ox,f.stuck.oy,f.stuck.oz)if OF.util.asks(OF.notify,"show")then OF.notify.show(OF.lang.t("Passed it on"),"good")end
return true
end
end
end
return false
end
function G.bang_fx(x,y,z,big)if OF.util.asks(OF.kit,"boom")then
OF.kit.boom(x,y,z)if big then
OF.kit.boom(x+90,y+20,z-60)
OF.kit.boom(x-80,y+30,z+70)end
end
OF.util.le_flash(x,y+60,z,255,170,80,big and 1400 or 1000,3,10)
local o=gMarioStates[0]if o~=nil and o.pos~=nil then
local dx,dz=o.pos.x-x,o.pos.z-z
if dx*dx+dz*dz<1600*1600 then
OF.util.optional("set_environmental_camera_shake",nil,SHAKE_ENV_EXPLOSION)end
end
if OF.util.asks(OF.sounds,"play")then OF.sounds.play(SOUND_GENERAL2_BOBOMB_EXPLOSION or SOUND_GENERAL_EXPLOSION6)end
end
function G.hurt(key,x,y,z,bI)
local spec=G.SPEC[key or""]if spec==nil or not OF.util.asks(OF.shooter,"set_off")then return 0 end
local bi={reach=spec.reach}if key=="fan"and type(bI)=="number"then
bi.only=function(entry)
local o=gMarioStates[entry.localIndex]if o==nil or o.pos==nil then return false end
local dx,dz=o.pos.x-x,o.pos.z-z
if dx*dx+dz*dz<=G.BLAST_CLOSE*G.BLAST_CLOSE then return true end
return ad(ah(dx,dz),bI)<=G.BLAST_CONE
end
end
local n=OF.shooter.set_off(x,y,z,me(),bi)if OF.util.asks(OF.arms,"terrain_impact")then
OF.arms.terrain_impact(x,y,z,"splash",math.floor(spec.reach*0.45),nil,nil,nil,key=="charge"and 2 or 1.2)end
return n
end
function G.pop(key,owner,x,y,z,own,free)if key=="smoke"then
G.cloud(x,y,z,free and owner or nil)elseif key=="whirl"then
G.well(x,y,z,owner,free)else
G.bang_fx(x,y,z,key=="charge")if free then
G.free_hurt(key,owner,x,y,z)elseif own then
G.hurt(key,x,y,z)end
end
end
function G.free_hurt(key,owner,x,y,z,bJ)
local spec=G.SPEC[key or""]
local K=OF.kit
if spec==nil or K==nil or type(K.hit_me)~="function"then return false end
local ca=X(owner)
local m=gMarioStates[0]
local bK=false
if ca~=nil and m~=nil and m.pos~=nil then
local dx,dy,dz=m.pos.x-x,m.pos.y+80-y,m.pos.z-z
local d2=dx*dx+dy*dy+dz*dz
local bj=key~="fan"or type(bJ)~="number"or dx*dx+dz*dz<=G.BLAST_CLOSE*G.BLAST_CLOSE
or ad(ah(dx,dz),bJ)<=G.BLAST_CONE
if d2<spec.reach*spec.reach and bj then
local bk=type(K.frag_wedges)=="function"and K.frag_wedges(math.sqrt(d2),spec.reach)or 2
bK=K.hit_me(ca,x,z,K.FRAG_PUSH or 45,K.FRAG_LIFT or 40,bk)==true
end
end
if type(K.strike_near)=="function"then K.strike_near(x,y+40,z,spec.reach,"ATTACK_FAST_ATTACK",{})end
return bK
end
OF.packet_kind(G.PACKET_POP,{round=true,fields={o="gi",s="int",k="int",x="int",y="int",z="int",sc="int?"}},function(data)
local free=data.sc==1
if free and not G.free_hears(data.o)then return end
local f=S.fliers[tostring(data.o)..":"..tostring(data.s)]J(f)
local key=G.KIND_KEY[tonumber(data.k)or 0]if key~=nil then G.pop(key,data.o,data.x,data.y,data.z,false,free)end
end)
local function O(f,x,y,z)
local data={ofp=G.PACKET_POP,o=f.owner,s=f.seq,k=G.KIND[f.key],x=math.floor(x+0.5),y=math.floor(y+0.5),z=math.floor(z+0.5)}if f.free then ae(data)else OF.util.send_all(OF.packet_stamp(data))end
J(f)G.pop(f.key,f.owner,x,y,z,true,f.free)end
local function ay(f)
local spec=G.SPEC[f.key]
local aE=f.owner==me()f.age=f.age+1
if f.o~=nil and f.o.activeFlags==0 then f.o=nil end
if f.stuck~=nil then
local x,y,z=a6(f)f.x,f.y,f.z=x,y,z
if f.stuck.v~=nil and f.stuck.v==me()then bd(f)end
elseif f.rest then
f.restAge=(f.restAge or 0)+1
else
local what,nx,ny,nz=aO(f)if what=="hit"then
if spec.stick then
if f.o~=nil then ap(f.o,nx,ny,nz)end
f.stuck={v=-1,ox=f.x,oy=f.y,oz=f.z}f.onto={nx,ny,nz}if spec.fuse~=nil then f.fuseAt=f.age+spec.fuse end
R(f.o,SOUND_GENERAL_BOX_LANDING_2 or SOUND_ACTION_TERRAIN_LANDING)elseif spec.popOnHit then
if aE then O(f,f.x,f.y,f.z)return end
f.rest=true
elseif spec.rest then
if bh(f,nx,ny,nz)then R(f.o,SOUND_ACTION_TERRAIN_LANDING)end
end
elseif spec.players and aE then
local cb,cv,cw,cA=aW(f)if cb~=nil then ax(f,cb,cv,cw,cA)end
end
end
if f.o~=nil then
f.o.oPosX,f.o.oPosY,f.o.oPosZ=f.x,f.y,f.z
if f.stuck==nil and not f.rest then
f.o.oFaceAnglePitch=(f.o.oFaceAnglePitch+0x1400)%0x10000
end
if f.key=="fan"and f.rest then
f.o.oFaceAnglePitch,f.o.oFaceAngleRoll,f.o.oFaceAngleYaw=0,0,f.aim
end
end
if f.fuseAt~=nil then
local left=f.fuseAt-f.age
local every=left>40 and 15 or(left>15 and 8 or 4)if left%every==0 then
R(f.o,SOUND_GENERAL2_SWITCH_TICK_FAST or SOUND_GENERAL_SWITCH_TICK_FAST)
OF.util.le_flash(f.x,f.y+10,f.z,255,40,30,260,2,4)end
end
if not aE then
if spec.placed and(f.stuck~=nil or f.rest)then
f.settled=f.settled or f.age
if f.age-f.settled>20 then J(f)end
end
if f.age>spec.life+90 then J(f)end
return
end
if f.fuseAt~=nil and f.age>=f.fuseAt then O(f,f.x,f.y,f.z)return end
if spec.placed and(f.stuck~=nil or(f.rest and(f.restAge or 0)>=2))and not f.asked then
f.asked=true
local n=f.onto or{0,1,0}G.ask_put(f,n[1],n[2],n[3])J(f)return
end
if spec.pop~=nil and f.rest and(f.restAge or 0)>=spec.pop then O(f,f.x,f.y,f.z)return end
if f.age>spec.life then
if spec.placed then J(f)else O(f,f.x,f.y,f.z)end
end
end
local bl="0123456789abcdefghijklmnopqrstuvwxyz"
local function az(n,width)n=math.max(0,math.floor(n))
local out=""for _=1,width do
local d=n%36
out=string.sub(bl,d+1,d+1)..out
n=math.floor(n/36)end
return out
end
local function U(s)
local n=tonumber(s,36)return n or 0
end
local aa=23000
function G.pack(id,t)return az(id%1296,2)..tostring(t.k)..string.format("%x",t.o%16)..(t.armed and"1"or"0")..az(t.x+aa,3)..az(t.y+aa,3)..az(t.z+aa,3)..az(math.floor((t.w or 0)%0x10000/64),2)..az(math.floor((t.p or 0)%0x10000/64),2)end
function G.unpack(text)
local out={}for part in string.gmatch(text or"","[^;]+")do
if#part==18 then
out[#out+1]={id=U(string.sub(part,1,2)),k=tonumber(string.sub(part,3,3))or 0,o=tonumber(string.sub(part,4,4),16)or 0,armed=string.sub(part,5,5)=="1",x=U(string.sub(part,6,8))-aa,y=U(string.sub(part,9,11))-aa,z=U(string.sub(part,12,14))-aa,w=U(string.sub(part,15,16))*64,p=U(string.sub(part,17,18))*64,}end
end
return out
end
local function ai()
local parts={}for id,t in pairs(H.list)do parts[#parts+1]=G.pack(id,t)end
table.sort(parts)
OF.util.publish(G.PLACED_KEY,table.concat(parts,";"))end
G.publish=ai
function G.ask_put(f,cc,cB,cd)
local w=f.key=="fan"and f.aim or((cc==0 and cd==0)and 0 or ah(cc,cd))
local p=math.floor(math.acos(math.max(-1,math.min(1,cB or 1)))*0x8000/math.pi)
local data={ofp=G.PACKET_PUT,k=G.KIND[f.key],x=math.floor(f.x+0.5),y=math.floor(f.y+0.5),z=math.floor(f.z+0.5),w=math.floor(w)%0x10000,p=p%0x10000,sc=f.free and 1 or nil}if OF.util.is_host()then return G.host_put(data,0)end
return OF.util.send_to_host(OF.packet_stamp(data))end
local function N()return OF.util.is_host()and G.classes_round()and OF.gamemodes.state()==OF.gamemodes.ACTIVE
end
function G.host_put(data,bB)if type(data)=="table"and data.sc==1 then return G.host_free_put(data,bB)end
if not N()then return false end
local key=G.KIND_KEY[tonumber(data.k)or 0]if key~="charge"and key~="fan"then return false end
local ce=bB~=nil and gNetworkPlayers[bB]or nil
if ce==nil or not OF.util.in_fight(bB)then return false end
local o=ce.globalIndex
local mine,al,total=0,nil,0
for id,t in pairs(H.list)do
total=total+1
if t.o==o and t.k==G.KIND[key]then
mine=mine+1
if al==nil or id<al then al=id end
end
end
if mine>=(G.OWN_MOST[key]or 1)and al~=nil then
H.list[al]=nil
total=total-1
end
if total>=G.PLACED_MOST then return false end
H.seq=H.seq%1295+1
H.list[H.seq]={k=G.KIND[key],o=o,x=data.x,y=data.y,z=data.z,w=data.w,p=data.p,armAt=now()+(key=="fan"and G.MINE_ARM or 0),armed=key~="fan"}ai()return H.seq
end
OF.packet_kind(G.PACKET_PUT,{round=true,fields={k="int",x="int",y="int",z="int",w="int",p="int",sc="int?"}},function(data)
local cf=OF.util.asked_by(data)if cf==nil then return end
G.host_put(data,cf)end)
function G.host_bang(id)
local t=H.list[id]if t==nil then return false end
H.list[id]=nil
ai()
local data={ofp=G.PACKET_BANG,i=id,k=t.k,o=t.o,x=t.x,y=t.y,z=t.z,w=t.w}
OF.util.send_all_stamped(OF.packet_stamp(data))G.hear_bang(data,true)return true
end
function G.hear_bang(data,own)if not own and not OF.util.from_host(data)then return false end
if data.sc==1 then return G.hear_free_bang(data)end
if tonumber(data.k)==0 then
G.click(data.i)return true
end
local key=G.KIND_KEY[tonumber(data.k)or 0]if key==nil then return false end
local bT=S.placed[data.i]if bT~=nil then G.unplace(data.i)end
G.bang_fx(data.x,data.y+10,data.z,key=="charge")if data.o==me()then G.hurt(key,data.x,data.y+10,data.z,data.w)end
return true
end
OF.packet_kind(G.PACKET_BANG,{round=true,fields={i="int",k="int",o="gi",x="int",y="int",z="int",w="int",sc="int?"}},function(data)G.hear_bang(data,false)end)
function G.host_detonate(cC)
local any=false
for id,t in pairs(H.list)do
if t.o==cC and t.k==G.KIND.charge then
G.host_bang(id)any=true
end
end
return any
end
OF.packet_kind(G.PACKET_DET,{round=true,fields={sc="int?"}},function(data)
local _,bU=OF.util.asked_by(data)if bU==nil then return end
if data.sc==1 then
G.host_free_detonate(bU)return
end
if not N()then return end
G.host_detonate(bU)end)
function G.host_trip(id,cg)
local t=H.list[id]if t==nil or t.k~=G.KIND.fan or not t.armed or H.pending[id]~=nil then return false end
if cg==nil or aD(cg,t.o)then return false end
H.pending[id]=now()+G.TRIP_DELAY
OF.util.send_all_stamped(OF.packet_stamp({ofp=G.PACKET_BANG,i=id,k=0,o=t.o,x=t.x,y=t.y,z=t.z,w=t.w}))G.click(id)return true
end
OF.packet_kind(G.PACKET_TRIP,{round=true,fields={i="int",sc="int?"}},function(data)
local bV=OF.util.asked_by(data)if bV==nil then return end
if data.sc==1 then
G.host_free_trip(data.i,bV)return
end
if not N()then return end
G.host_trip(data.i,bV)end)
function G.click(id)
local aX=S.placed[id]if aX~=nil and aX.o~=nil then
R(aX.o,SOUND_GENERAL2_SWITCH_TICK_SLOW or SOUND_GENERAL_SWITCH_TICK_SLOW)aX.clicked=true
end
end
function G.y_press(m)if m==nil or m.playerIndex~=0 or not G.classes_on()then return false end
if G.lethal_now()~="charge"then return false end
local mine=me()
local any=false
for _,f in pairs(S.fliers)do
if f.owner==mine and f.key=="charge"then
O(f,f.x,f.y,f.z)any=true
end
end
for _,bn in pairs(S.placed)do
if bn.t.o==mine and bn.t.k==G.KIND.charge then any=true end
end
if not any then return false end
if OF.util.is_host()then
G.host_detonate(mine)else
OF.util.send_to_host(OF.packet_stamp({ofp=G.PACKET_DET}))end
if OF.util.asks(OF.sounds,"play")then OF.sounds.play(SOUND_GENERAL2_SWITCH_TICK_FAST or SOUND_MENU_CLICK_FILE_SELECT)end
return true
end
function G.charges_out()
local n=0
for _,bo in pairs(S.placed)do
if bo.t.o==me()and bo.t.k==G.KIND.charge then n=n+1 end
end
return n
end
function G.unplace(id)
local aY=S.placed[id]if aY==nil then return end
T(aY.o)T(aY.b1)T(aY.b2)S.placed[id]=nil
end
local function place(t)
local key=G.KIND_KEY[t.k]
local spec=key~=nil and G.SPEC[key]or nil
if spec==nil then return nil end
local am={t=t}am.o=P(key,t.x,t.y,t.z,spec.size)if am.o~=nil then
if key=="fan"then
am.o.oFaceAngleYaw=t.w
else
am.o.oFaceAnglePitch,am.o.oFaceAngleYaw=t.p,t.w
end
end
if key=="fan"and t.armed then
for bp=-1,1,2 do
local b=P("beam",t.x,t.y+G.BEAM_HEIGHT,t.z,1)if b~=nil then
b.oFaceAngleYaw=(t.w+bp*G.TRIP_CONE)%0x10000
b.oFaceAnglePitch=0x0180
OF.util.optional("obj_scale_xyz",nil,b,G.MODEL_SCALE,G.MODEL_SCALE,G.MODEL_SCALE*G.TRIP_REACH/100)end
if bp<0 then am.b1=b else am.b2=b end
end
end
return am
end
function G.draw_placed()
local text=gGlobalSyncTable~=nil and gGlobalSyncTable[G.PLACED_KEY]or nil
text=type(text)=="string"and text or""if text==S.shown then return false end
S.shown=text
local bq={}for _,t in ipairs(G.unpack(text))do
bq[t.id]=true
local aZ=S.placed[t.id]if aZ~=nil and aZ.t.armed~=t.armed then
G.unplace(t.id)aZ=nil
end
if aZ==nil then S.placed[t.id]=place(t)end
end
for id in pairs(S.placed)do
if not bq[id]then G.unplace(id)end
end
return true
end
function G.watch_mines()if next(S.placed)==nil then return false end
local m=gMarioStates[0]if m==nil or m.pos==nil or not OF.util.in_fight(0)then return false end
for id,a7 in pairs(S.placed)do
local t=a7.t
if t.k==G.KIND.fan and t.armed and not a7.asked and not aD(0,t.o)then
local dx,dy,dz=m.pos.x-t.x,m.pos.y-t.y,m.pos.z-t.z
if dx*dx+dz*dz<=G.TRIP_REACH*G.TRIP_REACH and math.abs(dy)<=G.TRIP_TALL
and ad(ah(dx,dz),t.w)<=G.TRIP_CONE then
a7.asked=true
if OF.util.is_host()then
G.host_trip(id,0)else
OF.util.send_to_host(OF.packet_stamp({ofp=G.PACKET_TRIP,i=id}))end
return true
end
end
end
return false
end
function G.host_frame()if not OF.util.is_host()then return end
local t=now()
local changed=false
for id,a_ in pairs(H.list)do
if not a_.armed and t>=a_.armAt then
a_.armed=true
changed=true
end
if X(a_.o)==nil then
H.list[id]=nil
changed=true
end
end
if changed then ai()end
for id,at in pairs(H.pending)do
if t>=at then
H.pending[id]=nil
G.host_bang(id)end
end
end
function G.pack_free(id,t)return G.pack(id,t)..az(t.lv or 0,2)..az(t.ar or 0,1)..az(t.ac or 0,1)end
function G.unpack_free(text)
local out={}for part in string.gmatch(text or"","[^;]+")do
if#part==22 then
local t=G.unpack(string.sub(part,1,18))[1]if t~=nil then
t.lv,t.ar,t.ac=U(string.sub(part,19,20)),U(string.sub(part,21,21)),U(string.sub(part,22,22))out[#out+1]=t
end
end
end
return out
end
local function ab()
local parts={}for id,t in pairs(HF.list)do parts[#parts+1]=G.pack_free(id,t)end
table.sort(parts)
OF.util.publish(G.FREE_KEY,table.concat(parts,";"))end
local function aF(np)if np==nil then return nil end
return(np.currLevelNum or 0)%1296,(np.currAreaIndex or 0)%36,(np.currActNum or 0)%36
end
local function aR(t,cD)
local lv,ar,ac=aF(cD)return lv~=nil and t.lv==lv and t.ar==ar and t.ac==ac
end
function G.host_free_put(data,bW)if not OF.util.is_host()then return false end
local key=G.KIND_KEY[tonumber(data.k)or 0]if key~="charge"and key~="fan"then return false end
local bC=bW~=nil and gNetworkPlayers[bW]or nil
if bC==nil or not bC.connected or OF.groups.of(bW)~=OF.groups.FREE then return false end
local o=bC.globalIndex
local K=OF.kit
if K==nil or type(K.carries)~="function"or not K.carries(o,G.FREE_TOOL[key])then return false end
local mine,aj,total=0,nil,0
for id,t in pairs(HF.list)do
total=total+1
if t.o==o and t.k==G.KIND[key]then
mine=mine+1
if aj==nil or id<aj then aj=id end
end
end
if mine>=(G.OWN_MOST[key]or 1)and aj~=nil then
HF.list[aj]=nil
HF.pending[aj]=nil
total=total-1
end
if total>=G.FREE_PLACED_MOST then return false end
HF.seq=HF.seq%1295+1
local cE,ar,ac=aF(bC)HF.list[HF.seq]={k=G.KIND[key],o=o,x=data.x,y=data.y,z=data.z,w=data.w,p=data.p,armAt=now()+(key=="fan"and G.MINE_ARM or 0),armed=key~="fan",lv=cE,ar=ar,ac=ac}ab()return HF.seq
end
function G.host_free_bang(id)if not OF.util.is_host()then return false end
local t=HF.list[id]if t==nil then return false end
HF.list[id]=nil
HF.pending[id]=nil
ab()
local data={ofp=G.PACKET_BANG,i=id,k=t.k,o=t.o,x=t.x,y=t.y,z=t.z,w=t.w,sc=1}
OF.groups.send("FREE",OF.packet_stamp(data))G.hear_free_bang(data)return true
end
function G.hear_free_bang(data)if not G.free_scope()then return false end
local aG=S.placed["f"..tostring(data.i)]if tonumber(data.k)==0 then
if aG~=nil and aG.o~=nil then
R(aG.o,SOUND_GENERAL2_SWITCH_TICK_SLOW or SOUND_GENERAL_SWITCH_TICK_SLOW)aG.clicked=true
end
return aG~=nil
end
local key=G.KIND_KEY[tonumber(data.k)or 0]if key==nil or aG==nil then return false end
G.unplace("f"..tostring(data.i))G.bang_fx(data.x,data.y+10,data.z,key=="charge")G.free_hurt(key,data.o,data.x,data.y+10,data.z,data.w)return true
end
function G.host_free_detonate(cF)if not OF.util.is_host()then return false end
local any=false
for id,t in pairs(HF.list)do
if t.o==cF and t.k==G.KIND.charge then
G.host_free_bang(id)any=true
end
end
return any
end
function G.host_free_trip(id,bX)if not OF.util.is_host()then return false end
local t=HF.list[id]if t==nil or t.k~=G.KIND.fan or not t.armed or HF.pending[id]~=nil then return false end
local ch=bX~=nil and gNetworkPlayers[bX]or nil
if ch==nil or ch.globalIndex==t.o or OF.groups.of(bX)~=OF.groups.FREE then return false end
HF.pending[id]=now()+G.TRIP_DELAY
local data={ofp=G.PACKET_BANG,i=id,k=0,o=t.o,x=t.x,y=t.y,z=t.z,w=t.w,sc=1}
OF.groups.send("FREE",OF.packet_stamp(data))G.hear_free_bang(data)return true
end
function G.host_free_frame()if not OF.util.is_host()then return false end
local t0=now()
local changed=false
local K=OF.kit
for id,aw in pairs(HF.list)do
if not aw.armed and t0>=aw.armAt then
aw.armed=true
changed=true
end
local bY=X(aw.o)
local bZ=bY~=nil and gNetworkPlayers[bY]or nil
local key=G.KIND_KEY[aw.k]
local keep=bZ~=nil and bZ.connected and OF.groups.of(bY)==OF.groups.FREE and aR(aw,bZ)and(key=="fan"or(K~=nil and type(K.carries)=="function"and K.carries(aw.o,G.FREE_TOOL[key or""])==true))if not keep then
HF.list[id]=nil
HF.pending[id]=nil
changed=true
end
end
if changed then ab()end
for id,at in pairs(HF.pending)do
if t0>=at then G.host_free_bang(id)end
end
return true
end
function G.draw_free()
local text=gGlobalSyncTable~=nil and gGlobalSyncTable[G.FREE_KEY]or nil
text=type(text)=="string"and text or""
local ci=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local cG,ar,ac=aF(ci)
local room=tostring(cG).."/"..tostring(ar).."/"..tostring(ac)if text==S.shownFree and room==S.freeRoom then return false end
S.shownFree,S.freeRoom=text,room
local br={}for _,t in ipairs(G.unpack_free(text))do
if aR(t,ci)then
local key="f"..tostring(t.id)br[key]=true
local a0=S.placed[key]if a0~=nil and a0.t.armed~=t.armed then
G.unplace(key)a0=nil
end
if a0==nil then S.placed[key]=place(t)end
end
end
for key in pairs(S.placed)do
if type(key)=="string"and not br[key]then G.unplace(key)end
end
return true
end
function G.watch_free_mines()if next(S.placed)==nil then return false end
local m=gMarioStates[0]
local cH=OF.powerups
if m==nil or m.pos==nil or cH==nil or type(cH.ball_may_touch)~="function"or not cH.ball_may_touch(m)then
return false
end
for key,a8 in pairs(S.placed)do
local t=a8.t
if type(key)=="string"and t.k==G.KIND.fan and t.armed and not a8.asked and t.o~=me()then
local dx,dy,dz=m.pos.x-t.x,m.pos.y-t.y,m.pos.z-t.z
if dx*dx+dz*dz<=G.TRIP_REACH*G.TRIP_REACH and math.abs(dy)<=G.TRIP_TALL
and ad(ah(dx,dz),t.w)<=G.TRIP_CONE then
a8.asked=true
if OF.util.is_host()then
G.host_free_trip(t.id,0)else
OF.util.send_to_host(OF.packet_stamp({ofp=G.PACKET_TRIP,i=t.id,sc=1}))end
return true
end
end
end
return false
end
function G.free_charges_out()
local n=0
for key,bs in pairs(S.placed)do
if type(key)=="string"and bs.t.o==me()and bs.t.k==G.KIND.charge then n=n+1 end
end
return n
end
function G.free_set_off(m)if m==nil or m.playerIndex~=0 or not G.free_scope()then return false end
local mine=me()
local any=false
for _,f in pairs(S.fliers)do
if f.free and f.owner==mine and f.key=="charge"then
O(f,f.x,f.y,f.z)any=true
end
end
local a3=G.free_charges_out()>0
if not any and not a3 then return false end
if a3 then
if OF.util.is_host()then
G.host_free_detonate(mine)else
OF.util.send_to_host(OF.packet_stamp({ofp=G.PACKET_DET,sc=1}))end
end
if OF.util.asks(OF.sounds,"play")then OF.sounds.play(SOUND_GENERAL2_SWITCH_TICK_FAST or SOUND_MENU_CLICK_FILE_SELECT)end
return true
end
G.SMOKE_SPRITES={{0.0,0.0,250,900,255},{0.55,0.3,220,700,240},{0.55,1.55,250,660,230},{0.55,2.8,210,720,240},{0.55,4.05,260,680,230},{0.55,5.3,230,700,240},{0.9,0.95,170,520,180},{0.9,3.4,180,540,180},{0.25,1.0,420,700,205},{0.3,4.2,450,640,195},}G.SMOKE_STEPS=12
G.SMOKE_QUAD=50*4
G.SMOKE_DRIFT,G.SMOKE_LIFT=0.32,0.1
for k=1,G.SMOKE_STEPS do G.GEO["haze"..k]="of_wh_haze"..k.."_geo"end
local function aP(o)o.oIntangibleTimer=-1
OF.util.optional("obj_set_billboard",nil,o)if o.header~=nil and o.header.gfx~=nil then o.header.gfx.skipInViewCheck=true end
end
function G.cloud(x,y,z,owner)if owner~=nil then
local own={}for i,c in ipairs(S.clouds)do
if c.owner==owner then own[#own+1]=i end
end
while#own>=G.FREE_CLOUDS do
local i=table.remove(own,1)for _,p in ipairs(S.clouds[i].puffs)do T(p.o)end
table.remove(S.clouds,i)for k=1,#own do own[k]=own[k]-1 end
end
end
local c={x=x,y=y,z=z,at=now(),puffs={},owner=owner}
local floor=OF.util.optional("find_floor_height",nil,x,y+60,z)if type(floor)=="number"and floor>-10000 then c.y=floor end
local spin=((math.floor(x)*7+math.floor(z)*13)%628)/100
local first=av("haze1")for i,row in ipairs(G.SMOKE_SPRITES)do
local a=row[2]+spin
local px=x+math.cos(a)*G.SMOKE_R*row[1]
local pz=z+math.sin(a)*G.SMOKE_R*row[1]
local o=nil
if first~=nil and id_bhvStaticObject~=nil and OF.util.asks(OF.slots,"spawn_non_sync")then
o=OF.slots.spawn_non_sync(id_bhvStaticObject,first,px,c.y+row[3],pz,aP)if o~=nil and OF.util.asks(OF.replay,"track")then OF.replay.track(o,first,false)end
end
if o~=nil then
local da=row[1]>0 and a or(a+1.7)
local pace=G.SMOKE_DRIFT*(row[1]>0 and 1 or 0.4)c.puffs[#c.puffs+1]={o=o,x=px,y=c.y+row[3],z=pz,w=row[4],alpha=row[5],vx=math.cos(da)*pace,vz=math.sin(da)*pace,phase=i*0.9,flip=(i%2==0)and-1 or 1,step=1}end
end
if OF.util.asks(OF.sounds,"play")then OF.sounds.play(SOUND_GENERAL_FLAME_OUT or SOUND_OBJ_FLAME_BLOWN)end
S.clouds[#S.clouds+1]=c
return c
end
function G.cloud_look(a4)
local b_=math.min(1,a4/G.SMOKE_GROW)
local bD=0.3+0.7*(1-(1-b_)^3)+0.22*a4/G.SMOKE_LIFE
local a1=1
if a4<10 then a1=a4/10 end
local left=G.SMOKE_LIFE-a4
local out=0
if left<G.SMOKE_FADE then
out=1-math.max(0,left)/G.SMOKE_FADE
a1=a1*(1-out*out*(3-2*out))end
return bD*(1+0.25*out),a1,out
end
function G.haze_step(bE)return math.max(0,math.min(G.SMOKE_STEPS,math.floor(bE/255*G.SMOKE_STEPS+0.5)))end
local function ag()
local t=now()for i=#S.clouds,1,-1 do
local c=S.clouds[i]
local aM=t-c.at
local bF,b0,out=G.cloud_look(aM)for _,p in ipairs(c.puffs)do
local o=p.o
if o~=nil and o.activeFlags~=0 then
local bt=1+0.04*math.sin(aM/45+p.phase)
local size=p.w/G.SMOKE_QUAD*bF*bt
OF.util.optional("obj_scale_xyz",nil,o,size*p.flip,size,size)
local step=G.haze_step(p.alpha*b0)if step~=p.step then
p.step=step
local model=step>0 and av("haze"..step)or E_MODEL_NONE
if model~=nil then OF.slots.set_model(o,model)end
end
o.oPosX=p.x+p.vx*aM
o.oPosZ=p.z+p.vz*aM
o.oPosY=p.y+G.SMOKE_LIFT*aM+60*out*out+math.sin(aM/60+p.phase)*6
end
end
if aM>=G.SMOKE_LIFE then
for _,p in ipairs(c.puffs)do T(p.o)end
table.remove(S.clouds,i)end
end
end
G.work_clouds=ag
function G.veiled(aA)if#S.clouds==0 or aA==nil then return false end
local m=gMarioStates[aA]
local lk=gLakituState
if m==nil or m.pos==nil or lk==nil or lk.pos==nil then return false end
local cj,hy,ck=m.pos.x,m.pos.y+120,m.pos.z
local ex,ey,ez=lk.pos.x,lk.pos.y,lk.pos.z
local t=now()for _,c in ipairs(S.clouds)do
local bL=t-c.at
if bL>=G.SMOKE_GROW*0.5 and bL<G.SMOKE_LIFE-G.SMOKE_FADE*0.5 then
local r=G.SMOKE_R
local cx,cy,cz=c.x,c.y+100,c.z
local dx,dy,dz=cj-cx,hy-cy,ck-cz
if dx*dx+dy*dy+dz*dz<=r*r then return true end
local sx,sy,sz=cj-ex,hy-ey,ck-ez
local bu=sx*sx+sy*sy+sz*sz
if bu>1 then
local u=((cx-ex)*sx+(cy-ey)*sy+(cz-ez)*sz)/bu
if u>0 and u<1 then
local cl,py,cm=ex+sx*u-cx,ey+sy*u-cy,ez+sz*u-cz
if cl*cl+py*py+cm*cm<=(r*0.85)^2 then return true end
end
end
end
end
return false
end
function G.well(x,y,z,owner,free)
local w={x=x,y=y,z=z,at=now(),owner=owner,free=free==true or not G.round_here()}w.o=P("swirl",x,y+4,z,G.WHIRL_R/100)w.orb=P("whirl",x,y+90,z,G.SPEC.whirl.size*1.4)if OF.util.asks(OF.sounds,"play")then OF.sounds.play(SOUND_GENERAL_VANISH_SFX or SOUND_ENV_WIND2)end
S.wells[#S.wells+1]=w
return w
end
local function bf(w)
local m=gMarioStates[0]if m==nil or m.pos==nil then return false end
if not w.free then
if not OF.util.in_fight(0)then return false end
else
local cI=OF.powerups
if cI==nil or type(cI.ball_may_touch)~="function"or not cI.ball_may_touch(m)then return false end
end
if w.owner==me()or aD(0,w.owner)then return false end
local dx,dz=w.x-m.pos.x,w.z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)if d>G.WHIRL_R or math.abs(m.pos.y-w.y)>500 or d<1 then return false end
local wall=OF.util.optional("collision_find_surface_on_ray",nil,w.x,w.y+60,w.z,m.pos.x-w.x,0,m.pos.z-w.z)if wall~=nil and wall.surface~=nil then return false end
if d<=G.WHIRL_HOLD then
m.forwardVel=math.min(m.forwardVel or 0,4)return true
end
local b1=G.WHIRL_PULL_RIM+(G.WHIRL_PULL_MID-G.WHIRL_PULL_RIM)*(1-d/G.WHIRL_R)
local k=math.min(b1,d-G.WHIRL_HOLD*0.5)/d
m.pos.x=m.pos.x+dx*k-dz*k*0.35
m.pos.z=m.pos.z+dz*k+dx*k*0.35
return true
end
local function aQ(w)if obj_get_first_with_behavior_id==nil then return end
local aB={}if OF.util.asks(OF.gadgets,"fetch_kinds")then
for _,k in ipairs(OF.gadgets.fetch_kinds())do aB[#aB+1]=k end
end
if id_bhvKoopaShell~=nil then aB[#aB+1]=id_bhvKoopaShell end
for _,kind in ipairs(aB)do
local o=obj_get_first_with_behavior_id(kind)while o~=nil do
local dx,dy,dz=w.x-o.oPosX,w.y+40-o.oPosY,w.z-o.oPosZ
local d=math.sqrt(dx*dx+dy*dy+dz*dz)if d>20 and d<G.WHIRL_R then
local k=math.min(G.WHIRL_PULL_MID,d)/d
o.oPosX,o.oPosY,o.oPosZ=o.oPosX+dx*k,o.oPosY+dy*k,o.oPosZ+dz*k
end
o=obj_get_next_with_same_behavior_id(o)end
end
end
local function aC()
local t=now()for i=#S.wells,1,-1 do
local w=S.wells[i]
local aS=t-w.at
local k=math.min(1,aS/8)*math.min(1,(G.WHIRL_LIFE-aS)/8+0.2)if w.o~=nil and w.o.activeFlags~=0 then
w.o.oFaceAngleYaw=(w.o.oFaceAngleYaw-0x0900)%0x10000
OF.util.optional("obj_scale",nil,w.o,G.MODEL_SCALE*G.WHIRL_R/100*math.max(0.05,k))end
if w.orb~=nil and w.orb.activeFlags~=0 then
w.orb.oFaceAngleYaw=(w.orb.oFaceAngleYaw+0x0C00)%0x10000
w.orb.oPosY=w.y+90+math.sin(aS/5)*12
end
OF.util.le_hold("whwell"..i,w.x,w.y+90,w.z,150,120,255,700,1.5)bf(w)if aS%2==0 then aQ(w)end
if aS%20==0 and OF.util.asks(OF.sounds,"play_from")and w.orb~=nil then
OF.sounds.play_from(w.orb,SOUND_ENV_WIND2 or SOUND_GENERAL_SWISH_AIR)end
if aS>=G.WHIRL_LIFE then
T(w.o)T(w.orb)
OF.util.le_let_go("whwell"..i)table.remove(S.wells,i)if OF.util.asks(OF.util,"puff")then
OF.util.puff(E_MODEL_WHITE_PARTICLE_SMALL or E_MODEL_SMOKE,w.x,w.y+90,w.z,3,12,2,2)end
end
end
end
function G.forget_all()for _,f in pairs(S.fliers)do T(f.o)OF.util.le_let_go("wh"..f.id)end
for _,c in ipairs(S.clouds)do for _,p in ipairs(c.puffs)do T(p.o)end end
for i,w in ipairs(S.wells)do T(w.o)T(w.orb)OF.util.le_let_go("whwell"..i)end
for id in pairs(S.placed)do G.unplace(id)end
S.fliers,S.clouds,S.wells,S.placed,S.flyingN,S.shown={},{},{},{},0,nil
S.shownFree,S.freeRoom,S.freeAt=nil,nil,{}S.tactAt=-9999
local K=OF.kit
if K~=nil and type(K.charging)=="table"and type(K.charging.kind)=="string"and(K.charging.kind==G.CHARGE_KIND or string.sub(K.charging.kind,1,2)=="wh")then
K.charging=nil
end
return true
end
function G.host_clear()if not OF.util.is_host()then return false end
H.list,H.pending={},{}if gGlobalSyncTable~=nil and gGlobalSyncTable[G.PLACED_KEY]~=nil
and gGlobalSyncTable[G.PLACED_KEY]~=""then
OF.util.publish(G.PLACED_KEY,"")end
return true
end
function G.busy()return S.flyingN>0 or#S.clouds>0 or#S.wells>0 or next(S.placed)~=nil
end
local aH=false
function G.frame()
local classes=G.classes_round()
local live=classes and OF.gamemodes.state()==OF.gamemodes.ACTIVE
local free=G.free_scope()if next(HF.list)~=nil then G.host_free_frame()end
if live then
aH=true
G.host_frame()elseif aH or(classes and not free and G.busy())then
aH=false
if not free then G.forget_all()end
G.host_clear()end
if free then return G.free_frame()end
if not live then
if G.busy()then G.forget_all()end
return false
end
G.draw_placed()if not G.busy()then return true end
for _,f in pairs(S.fliers)do ay(f)end
if#S.clouds>0 then ag()end
if#S.wells>0 then aC()end
G.watch_mines()return true
end
function G.free_frame()G.draw_free()if not G.busy()then return false end
for _,f in pairs(S.fliers)do
if f.free then ay(f)else J(f)end
end
if#S.clouds>0 then ag()end
if#S.wells>0 then aC()end
G.watch_free_mines()return true
end
G.lobby_frame=G.free_frame
function G.y_line()
local key=G.lethal_now()if key=="sticky"then return OF.lang.t("Y - throw a sticky bomb: it sticks to walls and players")end
if key=="charge"then return OF.lang.t("Y - throw a remote charge, Y again sets it off")end
if key=="fan"then return OF.lang.t("Y - set a fan mine down in front of you, beams facing away")end
return nil
end
function G.b_line()
local key=G.tactical_now()if key=="smoke"then return OF.lang.t("B - throw a smoke shell")end
if key=="whirl"then return OF.lang.t("B - throw a whirl well that pulls enemies in")end
return nil
end
function G.class_words(c)if type(c)~="table"then return nil end
local y=c.lethal~=nil and G.SPEC[c.lethal]~=nil and G.SPEC[c.lethal].name or"Grenade"
local b=c.tactical~=nil and G.SPEC[c.tactical]~=nil and G.SPEC[c.tactical].name or"Flash bang"return OF.lang.t(y),OF.lang.t(b)end
function G.hud()if not G.busy()and S.tactAt<=now()then return false end
if not OF.util.asks(OF.hud,"state_line")then return false end
for _,f in pairs(S.fliers)do
if f.stuck~=nil and f.stuck.v==me()and f.fuseAt~=nil then
OF.hud.state_line("whstuck",OF.lang.t("Sticky bomb on you - touch somebody!"),{prio=90,tone="bad",figure=math.max(0,math.ceil((f.fuseAt-f.age)/30))})return true
end
end
if G.lethal_now()=="charge"and G.charges_out()>0 then
OF.hud.state_line("whcharge",OF.lang.t("Y - set off your charge"),{prio=30,tone="warn"})end
local key=G.tactical_now()if key~=nil and S.tactAt>now()then
OF.hud.state_line("whtact",OF.lang.fill("@ in",OF.lang.t(G.SPEC[key].name)),{prio=18,tone="dim",figure=math.ceil((S.tactAt-now())/30)})end
return true
end
function G.host_owner_gone(cn)if not OF.util.is_host()or type(cn)~="number"then return 0 end
local n=0
for id,t in pairs(H.list)do
if t.o==cn then
H.list[id]=nil
H.pending[id]=nil
n=n+1
end
end
if n>0 then ai()end
return n
end
OF.packet_kind(G.PACKET_GONE,{round=true,fields={}},function(data)
local _,co=OF.util.asked_by(data)if co==nil or not N()then return end
G.host_owner_gone(co)end)
function G.on_my_death(m)if m==nil or m.playerIndex~=0 or not G.classes_round()then return false end
local mine=me()for _,f in pairs(S.fliers)do
if f.owner==mine and(f.key=="charge"or f.key=="fan")then J(f)end
end
if OF.util.is_host()then
G.host_owner_gone(mine)else
OF.util.send_to_host(OF.packet_stamp({ofp=G.PACKET_GONE}))end
return true
end
hook_event(HOOK_ON_DEATH,function(m)G.on_my_death(m)end)hook_event(HOOK_UPDATE,function()G.frame()end)if OF.groups~=nil and type(OF.groups.on)=="function"then
for _,bG in ipairs({"entered","ended","left","returned","free"})do
OF.groups.on(bG,function(a9)if type(a9)=="table"and a9.localIndex~=nil and a9.localIndex~=0 then return end
G.forget_all()end)end
end
hook_event(HOOK_ON_LEVEL_INIT,function()G.forget_all()G.host_clear()end)
function G.ready()return true
end
