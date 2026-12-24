OF=OF or{}
OF.swarmblaster=OF.swarmblaster or{}
local G=OF.swarmblaster
local K={}
G.K=K
K.KEY="swarmblaster"
K.ROLE="blasting"
K.AT_KEY="ofM_SbAt"
K.WAVE_KEY="ofM_SbWave"
K.PTS_KEY="ofM_SwPts"
K.MUL_KEY="ofM_SbMul"
K.BOMB_KEY="ofM_SbBomb"
K.DROP_KEY="ofM_SbDrop"
K.BOOM_KEY="ofM_SbBoom"
K.ME_KEY="ofSbMe"
K.GOT_KEY="ofM_SbGot"
K.GOT_LOG=8
K.STREAM="ofSbE"
K.STREAM_ID=10
K.ASK_HIT,K.ASK_TAKE,K.ASK_BOMB,K.ASK_DOWN="sbhit","sbtake","sbbomb","sbdown"
G.ARENA={half=2600,pillar=160,pillarAt=1250}
function G.yard_here()return OF.mappacks.has(K.PLACE)end
K.PLACE="sentrysquare"
K.STREAM_EVERY=3
K.HIT_EVERY=6
K.ALIVE_BASE,K.ALIVE_PER,K.ALIVE_MOST=14,2,40
K.BREAK_SECONDS=4
K.SPAWN_EVERY=10
K.WAVES={ten=10,fifteen=15,twenty=20,endless=0}
K.LIVES={three=3,one=1,five=5}
K.MULT_EVERY,K.MULT_MOST=12,8
K.BOMBS_START,K.BOMBS_MOST=1,3
K.FLASH_MOST=60
K.DASHES=2
K.DASH_REFILL=4*30
K.SPEED,K.BOOTS_SPEED,K.DASH_SPEED,K.DASH_FRAMES=30,42,74,9
K.GUARD_FRAMES=90
K.SHOT_SPEED,K.SHOT_LIFE=78,24
K.FIRE_EVERY={[0]=5,[1]=5,[2]=3,[3]=6}
K.SPREAD=0x0900
K.DOWN_CLEAR=520
K.TIMED={[1]=15,[2]=15,[3]=15,[4]=10,[5]=8}
K.DROP_LIFE=12
K.DROP_MOST=8
K.DROP_CHANCE=7
K.CAM_UP_MIN,K.CAM_UP_MOST,K.CAM_TILT,K.CAM_EASE=3400,7600,0.28,0.12
K.CAM_SPEEDS={0.3,0.3,0.8,0.3}
G.KINDS={
[1]={pet="goomba",vanilla="E_MODEL_GOOMBA",hp=1,speed=21,radius=55,pts=50,scale=1.0},
[2]={pet="bobomb",vanilla="E_MODEL_BLACK_BOBOMB",hp=3,speed=13,radius=60,pts=100,scale=1.0},
[3]={pet="boo",vanilla="E_MODEL_BOO",hp=4,speed=10,radius=60,pts=150,scale=0.9,
keep=900,every=100},
[4]={pet="goomba",vanilla="E_MODEL_GOOMBA",hp=22,speed=7,radius=110,pts=800,scale=2.4},
[5]={orb=true,hp=1,speed=24,radius=45,pts=10,life=130},
[6]={pet="scuttlebug",vanilla="E_MODEL_SCUTTLEBUG",hp=1,speed=27,radius=50,pts=75,
scale=0.75,weave=0.7},
[7]={pet="bully",vanilla="E_MODEL_BULLY",hp=6,speed=9,radius=75,pts=250,scale=0.85,
charge={reach=1500,wind=24,frames=20,speed=62,cool=100}},
}
K.SKITTER_FROM,K.CHARGE_FROM=3,6
K.ACT_WIND=3
G.DROPS={
[1]={word="Spread shot",model="of_wpn_shotgun_geo",scale=0.22,sound="SOUND_MENU_COLLECT_RED_COIN"},
[2]={word="Rapid fire",model="of_wpn_smg_geo",scale=0.22,sound="SOUND_MENU_COLLECT_RED_COIN"},
[3]={word="Piercing lance",model="of_wpn_pike_geo",scale=0.2,sound="SOUND_MENU_COLLECT_RED_COIN"},
[4]={word="Swift boots",model="of_hz_perk_stride_geo",scale=0.4,sound="SOUND_GENERAL_BOING1"},
[5]={word="Guard",model="of_hz_perk_iron_geo",scale=0.4,sound="SOUND_GENERAL2_RIGHT_ANSWER"},
[6]={word="Field bomb",model="of_hz_pu_sweep_geo",scale=0.4,sound="SOUND_GENERAL_COIN"},
[7]={word="Extra life",vanilla="E_MODEL_1UP",scale=0.55,sound="SOUND_GENERAL_COLLECT_1UP"},
}
K.SHOT_LOOK={
[0]={model="E_MODEL_BLUE_FLAME",scale=3.2},
[1]={model="E_MODEL_RED_FLAME",scale=2.8},
[2]={model="E_MODEL_RED_FLAME",scale=2.4},
[3]={model="E_MODEL_BLUE_FLAME",scale=5.0},
}
K.SHOT_SOUND={
[0]={"SOUND_OBJ_SNUFIT_SHOOT",4},[1]={"SOUND_OBJ_FLAME_BLOWN",6},
[2]={"SOUND_OBJ_SNUFIT_SHOOT",3},[3]={"SOUND_OBJ_POUNDING_CANNON",6},
}
K.SHOT_Y=110
K.FX_LIFE,K.POP_LIFE=14,40
K.DROP_WEIGHTS={22,22,16,14,12,10,4}
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function bl(a)return math.sin((a or 0)*math.pi/0x8000)end
local function bn(a)return math.cos((a or 0)*math.pi/0x8000)end
local function ad(dx,dz)return math.floor(math.atan(dx,dz)*0x8000/math.pi)&0xFFFF end
local aE={}
local function model(name)
if aE[name]==nil then aE[name]=at_load("smlua_model_util_get_id",name)or false end
return aE[name]or nil
end
pcall(function()
for _,d in ipairs(G.DROPS)do if d.model~=nil then model(d.model)end end
model("of_foe_orb_geo")
end)
function G.drop_model(kind)
local d=G.DROPS[kind]
if d==nil then return nil end
if d.vanilla~=nil then return rawget(_G,d.vanilla)end
return model(d.model)
end
function G.kind_model(kind)
local k=G.KINDS[kind]
if k==nil then return nil end
if k.orb then return model("of_foe_orb_geo")end
local aF=OF.pets
if k.pet~=nil and aF~=nil and aF.BY_KEY~=nil and aF.BY_KEY[k.pet]~=nil then
local id=aF.model_of(aF.BY_KEY[k.pet])
if id~=nil then return id end
end
return rawget(_G,k.vanilla)
end
function G.field()
local at=gGlobalSyncTable[K.AT_KEY]
if type(at)~="string"or at==""then return nil end
local level,area,seed,bK,bL=string.match(at,"^(%-?%d+) (%-?%d+) (%d+) (%d+) (%d+)$")
if level==nil then return nil end
return{level=tonumber(level),area=tonumber(area),seed=tonumber(seed),
waves=tonumber(bK),lives=tonumber(bL),key=at}
end
function G.here_ok(f,aM)
local bY=gNetworkPlayers[aM or 0]
return f~=nil and bY~=nil and bY.currLevelNum==f.level and bY.currAreaIndex==f.area
end
function G.wave()
local s=gGlobalSyncTable[K.WAVE_KEY]
if type(s)~="string"then return{wave=0,phase=0,since=0,left=0}end
local w,p,t,l=string.match(s,"^(%d+) (%d) (%-?%d+) (%d+)$")
return{wave=tonumber(w)or 0,phase=tonumber(p)or 0,since=tonumber(t)or 0,left=tonumber(l)or 0}
end
function G.wave_size(w,players)
players=math.max(1,math.min(16,players or 1))
return math.floor((6+4*w)*(1+0.3*(players-1))+0.5)
end
function G.alive_most(players)
players=math.max(1,math.min(16,players or 1))
return math.min(K.ALIVE_MOST,K.ALIVE_BASE+K.ALIVE_PER*(players-1))
end
K.CURVE_FROM=5
K.HP_WAVES,K.HP_PER_PLAYER=4,0.08
K.FAST_FROM,K.FAST_MOST=6,6
function G.hp_for(kind,w,players)
local k=G.KINDS[kind]
if k==nil then return 1 end
players=math.max(1,math.min(16,players or 1))
if k.orb or k.hp<=1 or players<K.CURVE_FROM then return k.hp end
local bo=1+math.floor(math.max(0,w or 0)/K.HP_WAVES)
return math.floor(k.hp*bo*(1+K.HP_PER_PLAYER*(players-4))+0.5)
end
function G.speed_for(kind,w,players)
local k=G.KINDS[kind]
if k==nil then return 0 end
players=math.max(1,math.min(16,players or 1))
if k.orb or players<K.CURVE_FROM or(w or 0)<K.FAST_FROM then return k.speed end
return k.speed+math.min(K.FAST_MOST,w-K.FAST_FROM+1)
end
K.BOMB_REACH=1400
function G.bomb_reach(players)
if(players or 1)>=K.CURVE_FROM then return K.BOMB_REACH end
return nil
end
function G.gates()
local h=G.ARENA.half
return{
{x=0,z=-h-500,ix=0,iz=1},{x=0,z=h+500,ix=0,iz=-1},
{x=-h-500,z=0,ix=1,iz=0},{x=h+500,z=0,ix=-1,iz=0},
}
end
function G.keep_in(x,z,r)
local h=G.ARENA.half-r
if x<-h then x=-h elseif x>h then x=h end
if z<-h then z=-h elseif z>h then z=h end
local pa,ps=G.ARENA.pillarAt,G.ARENA.pillar+r
for cb=-1,1,2 do
for sz=-1,1,2 do
local dx,dz=x-cb*pa,z-sz*pa
if math.abs(dx)<ps and math.abs(dz)<ps then
if ps-math.abs(dx)<ps-math.abs(dz)then
x=cb*pa+(dx<0 and-ps or ps)
else
z=sz*pa+(dz<0 and-ps or ps)
end
end
end
end
return x,z
end
local function bS(s,cc,v)
if type(s)~="string"or#s~=16 then s=string.rep("0",16)end
v=math.max(0,math.min(9,v))
return s:sub(1,cc)..tostring(v)..s:sub(cc+2)
end
function G.digit_of(key,cd)
local s=gGlobalSyncTable[key]
if type(s)~="string"or#s~=16 then return 0 end
return tonumber(s:sub(cd+1,cd+1))or 0
end
function G.points()
local out,total={},0
local s=gGlobalSyncTable[K.PTS_KEY]
if type(s)=="string"then
for cv,bT in string.gmatch(s,"(%d+):(%d+),")do
out[tonumber(cv)]=tonumber(bT)
total=total+tonumber(bT)
end
end
return out,total
end
function G.drops()
local out={}
local s=gGlobalSyncTable[K.DROP_KEY]
if type(s)~="string"then return out end
for id,kind,x,z,bZ in string.gmatch(s,"(%d+) (%d) (%-?%d+) (%-?%d+) (%d+);")do
out[#out+1]={id=tonumber(id),kind=tonumber(kind),x=tonumber(x),z=tonumber(z),
born=tonumber(bZ)}
end
return out
end
G.rowSeen,G.rowRead={},{}
function G.row_of(bg)
local row=gPlayerSyncTable[bg]
local v=row~=nil and row[K.ME_KEY]or nil
if type(v)~="string"then return nil end
if G.rowSeen[bg]==v then return G.rowRead[bg]end
G.rowSeen[bg],G.rowRead[bg]=v,G.parse_row(v)
return G.rowRead[bg]
end
function G.parse_row(v)
local bb,ce,b_,bp,guard,b0=string.match(v,"^(%d) (%d+) (%d) (%d) (%d) (%d)$")
if bb==nil then return nil end
return{lives=tonumber(bb),aim=tonumber(ce),fire=b_=="1",weapon=tonumber(bp),
guard=guard=="1",dash=b0=="1"}
end
local H={bodies={},nextId=1,spawnAt=0,queue={},kills={},rng=1,
pts={},mult={},bombs={},drops={},dropId=1,boom=0,frame=0,gate=0,
gotLog={}}
G.H=H
local function O(n)
H.rng=(H.rng*1103515245+12345)&0x7FFFFFFF
return(H.rng>>8)%n
end
function G.now()
return OF.util.asks(OF.gamemodes,"since_start")and OF.gamemodes.since_start()or 0
end
K.PACK,K.PACK_GAP,K.RUSH_EVERY=3,5,4
function G.wave_theme(w)
w=w or 0
if w<=0 then return nil end
if w%5==0 then return"brute"end
if w>=3 and w%5==3 then return"rush"end
return nil
end
function G.lineup(w,players,a4)
a4=a4 or O
local n=G.wave_size(w,players)
local out={}
local theme=G.wave_theme(w)
if theme=="brute"then
for _=1,math.max(1,math.floor(w/5)+math.floor(players/6))do out[#out+1]=4 end
end
while#out<n do
local r=a4(100)
local kind=1
if theme=="rush"then
if r<45 then kind=6 end
elseif w>=4 and r<12+w then kind=3
elseif w>=K.CHARGE_FROM and r<20+w then kind=7
elseif w>=2 and r<50+w then kind=2
elseif w>=K.SKITTER_FROM and r<65+w then kind=6 end
out[#out+1]=kind
end
return out
end
local function P(w,phase,left)
OF.util.publish(K.WAVE_KEY,string.format("%.0f %.0f %.0f %.0f",w,phase,math.floor(G.now()),left))
end
local function J()
local parts={}
for b1=0,15 do
if H.pts[b1]~=nil then parts[#parts+1]=string.format("%.0f:%.0f,",b1,math.min(H.pts[b1],999999999))end
end
if(H.gone or 0)>0 then parts[#parts+1]=string.format("16:%.0f,",math.min(H.gone,999999999))end
OF.util.publish(K.PTS_KEY,table.concat(parts))
local bq,bombs={},{}
for cf=0,15 do
bq[#bq+1]=tostring(math.max(1,math.min(K.MULT_MOST,H.mult[cf]or 1)))
bombs[#bombs+1]=tostring(math.max(0,math.min(9,H.bombs[cf]or 0)))
end
OF.util.publish(K.MUL_KEY,table.concat(bq))
OF.util.publish(K.BOMB_KEY,table.concat(bombs))
end
local function U()
local parts={}
for _,d in ipairs(H.drops)do
parts[#parts+1]=string.format("%.0f %.0f %.0f %.0f %.0f;",d.id,d.kind,math.floor(d.x),math.floor(d.z),d.born)
end
OF.util.publish(K.DROP_KEY,table.concat(parts))
end
local function aY(x,z,kind)
if#H.drops>=K.DROP_MOST then table.remove(H.drops,1)end
x,z=G.keep_in(x,z,80)
H.drops[#H.drops+1]={id=H.dropId,kind=kind,x=x,z=z,born=math.floor(G.now())}
H.dropId=H.dropId%999+1
U()
end
local function aZ()
local total=0
for _,w in ipairs(K.DROP_WEIGHTS)do total=total+w end
local r=O(total)
for i,w in ipairs(K.DROP_WEIGHTS)do
if r<w then return i end
r=r-w
end
return 1
end
function G.targets(f)
local out={}
for bh=0,(MAX_PLAYERS or 16)-1 do
local m,b2=gMarioStates[bh],gNetworkPlayers[bh]
if m~=nil and b2~=nil and b2.connected and OF.gamemodes.role(bh)==K.ROLE and G.here_ok(f,bh)then
local row=G.row_of(bh)
if row~=nil and row.lives>0 then out[#out+1]={li=bh,x=m.pos.x,z=m.pos.z,gi=b2.globalIndex}end
end
end
return out
end
local function bi(list,x,z)
local best,b3=nil,math.huge
for _,p in ipairs(list)do
local d=(p.x-x)^2+(p.z-z)^2
if d<b3 then best,b3=p,d end
end
return best,b3
end
local function a_(b,ah,br)
b.act,b.t=2,0
if not br or ah==nil then return end
local k=G.KINDS[b.kind]
local bs=H.mult[ah]or 1
H.pts[ah]=(H.pts[ah]or 0)+(k.pts or 50)*bs
H.kills[ah]=(H.kills[ah]or 0)+1
if H.kills[ah]%K.MULT_EVERY==0 then H.mult[ah]=math.min(K.MULT_MOST,bs+1)end
H.killCount=(H.killCount or 0)+1
if not k.orb and(H.killCount%20==0 or O(100)<K.DROP_CHANCE)then
aY(b.x,b.z,aZ())
end
H.dirtyPts=true
end
function G.charge_step(b,c,d,dx,dz)
if not b.inside then return false end
if(b.dash or 0)>0 then
b.dash=b.dash-1
b.x,b.z=G.keep_in(b.x+b.cx,b.z+b.cz,G.KINDS[b.kind].radius)
if b.dash<=0 then b.act,b.t,b.cool=0,0,c.cool end
return true
end
if(b.wind or 0)>0 then
b.wind=b.wind-1
if b.wind<=0 then b.dash=c.frames end
return true
end
b.cool=(b.cool or 0)-1
if d~=nil and d>1 and d<c.reach and b.cool<=0 then
b.wind=c.wind
b.act,b.t=K.ACT_WIND,0
b.cx,b.cz=dx/d*c.speed,dz/d*c.speed
b.yaw=ad(dx,dz)
return true
end
return false
end
function G.host_frame(f)
H.frame=H.frame+1
local ae=G.wave()
local players=#OF.gamemodes.with_role(K.ROLE)
local targets=G.targets(f)
local now=G.now()
if ae.phase==0 then
if now-ae.since>=K.BREAK_SECONDS then
local w=ae.wave+1
if f.waves>0 and w>f.waves then return end
H.queue=G.lineup(w,players)
P(w,1,#H.queue)
end
else
if#H.queue>0 and H.frame>=H.spawnAt and#H.bodies<G.alive_most(players)then
local a5=G.wave_theme(ae.wave)=="rush"
if(H.packLeft or 0)<=0 then
H.gate=a5 and(H.gate%4+1)or(O(4)+1)
H.packLeft=a5 and 1 or K.PACK
end
H.packLeft=H.packLeft-1
H.spawnAt=H.frame+(a5 and K.RUSH_EVERY or(H.packLeft>0 and K.PACK_GAP or 2*K.SPAWN_EVERY))
local g=G.gates()[H.gate]
local kind=table.remove(H.queue,1)
local a0=(O(400)-200)
H.bodies[#H.bodies+1]={id=H.nextId,kind=kind,x=g.x+g.iz*a0,z=g.z+g.ix*a0,
yaw=ad(g.ix,g.iz),act=0,t=0,
hp=G.hp_for(kind,ae.wave,players),
sp=G.speed_for(kind,ae.wave,players),
inside=false,cool=60+O(60)}
H.nextId=H.nextId%9999+1
end
local live=0
for _,b in ipairs(H.bodies)do if b.act~=2 then live=live+1 end end
if#H.queue==0 and live==0 then
if f.waves>0 and ae.wave>=f.waves then
G.won=true
else
P(ae.wave,0,0)
end
elseif#H.queue~=ae.left and H.frame%15==0 then
P(ae.wave,1,#H.queue)
end
end
local keep={}
for _,b in ipairs(H.bodies)do
local k=G.KINDS[b.kind]
b.t=b.t+1
if b.act==2 then
if b.t<30 then keep[#keep+1]=b end
else
if b.act==1 and b.t>8 then b.act=0 end
if k.orb then
b.x,b.z=b.x+b.vx,b.z+b.vz
local h=G.ARENA.half
if b.t>k.life or math.abs(b.x)>h or math.abs(b.z)>h then b.act,b.t=2,20 end
else
local aK=bi(targets,b.x,b.z)
local gx,gz=aK~=nil and aK.x or 0,aK~=nil and aK.z or 0
local dx,dz=gx-b.x,gz-b.z
local d=math.sqrt(dx*dx+dz*dz)
local speed=(b.sp or k.speed)*(b.act==1 and 0.4 or 1)
if k.keep~=nil and d<k.keep and b.inside then speed=-speed*0.5 end
if k.charge~=nil and G.charge_step(b,k.charge,aK~=nil and d or nil,dx,dz)then
speed=0
end
if d>1 and speed~=0 then
b.yaw=ad(dx,dz)
local ux,uz=dx/d,dz/d
if k.weave~=nil and b.inside then
local s=math.sin((b.t+b.id*7)*0.18)*k.weave
ux,uz=(ux-uz*s)/math.sqrt(1+s*s),(uz+ux*s)/math.sqrt(1+s*s)
end
b.x,b.z=b.x+ux*speed,b.z+uz*speed
end
if math.abs(b.x)<G.ARENA.half-k.radius and math.abs(b.z)<G.ARENA.half-k.radius then
b.inside=true
end
if b.inside then b.x,b.z=G.keep_in(b.x,b.z,k.radius)end
if k.every~=nil and b.inside and aK~=nil and d>1 then
b.cool=b.cool-1
if b.cool<=0 and#H.bodies<K.ALIVE_MOST+8 then
b.cool=k.every+O(40)
local ok=G.KINDS[5]
keep[#keep+1]={id=H.nextId,kind=5,x=b.x,z=b.z,yaw=b.yaw,act=0,t=0,
hp=1,inside=true,vx=dx/d*ok.speed,vz=dz/d*ok.speed}
H.nextId=H.nextId%9999+1
end
end
end
keep[#keep+1]=b
end
end
H.bodies=keep
if H.frame%2==0 then
for i=1,#H.bodies do
local a=H.bodies[i]
local ka=G.KINDS[a.kind]
if a.act~=2 and not ka.orb then
for j=i+1,#H.bodies do
local b=H.bodies[j]
local kb=G.KINDS[b.kind]
if b.act~=2 and not kb.orb then
local dx,dz=b.x-a.x,b.z-a.z
local r=(ka.radius+kb.radius)*0.9
local dd=dx*dx+dz*dz
if dd<r*r and dd>0.01 then
local d=math.sqrt(dd)
local aN=(r-d)/2
a.x,a.z=a.x-dx/d*aN,a.z-dz/d*aN
b.x,b.z=b.x+dx/d*aN,b.z+dz/d*aN
end
end
end
end
end
end
local ai,changed={},false
for _,d in ipairs(H.drops)do
if now-d.born<K.DROP_LIFE then ai[#ai+1]=d else changed=true end
end
if changed then
H.drops=ai
U()
end
if H.dirtyPts and H.frame%10==0 then
H.dirtyPts=false
J()
end
if H.frame%K.STREAM_EVERY==0 then G.host_stream()end
end
function G.host_stream()
local rows={}
for _,b in ipairs(H.bodies)do
rows[#rows+1]=string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f",b.id,b.kind,math.floor(b.x),math.floor(b.z),
(b.yaw or 0)//256,b.act,math.max(0,b.hp))
end
OF.gamemodes.stream_send(K.STREAM,rows[1]~=nil and table.concat(rows,";")or"0 0 0 0 0 2 0")
end
if type(OF.gamemodes.stream_codec)=="function"then
OF.gamemodes.stream_codec(K.STREAM,K.STREAM_ID,{rows=";",fields=" "})
end
function G.host_hit(ax,text)
local f=G.field()
local cg=gNetworkPlayers[ax]
if f==nil or cg==nil or type(text)~="string"or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
return false
end
local m=gMarioStates[ax]
local bt={}
for _,b in ipairs(H.bodies)do bt[b.id]=b end
local any=false
for id,bu in string.gmatch(text,"(%d+):(%d+),")do
local b=bt[tonumber(id)]
bu=math.min(12,tonumber(bu)or 0)
if b~=nil and b.act~=2 and m~=nil
and(b.x-m.pos.x)^2+(b.z-m.pos.z)^2<(K.SHOT_SPEED*K.SHOT_LIFE+600)^2 then
b.hp=b.hp-bu
if b.hp<=0 then a_(b,cg.globalIndex,true)
elseif b.act~=K.ACT_WIND then b.act,b.t=1,0 end
any=true
end
end
return any
end
function G.host_take(ay,bw)
local ch=gNetworkPlayers[ay]
local m=gMarioStates[ay]
local id=math.tointeger(tonumber(bw))
if ch==nil or m==nil or id==nil then return false end
for i,d in ipairs(H.drops)do
if d.id==id and(d.x-m.pos.x)^2+(d.z-m.pos.z)^2<500*500 then
table.remove(H.drops,i)
U()
local b4=ch.globalIndex
if d.kind==6 then
H.bombs[b4]=math.min(K.BOMBS_MOST,(H.bombs[b4]or 0)+1)
H.dirtyPts=true
end
H.gotLog[#H.gotLog+1]=string.format("%.0f %.0f %.0f",b4,d.kind,d.id)
while#H.gotLog>K.GOT_LOG do table.remove(H.gotLog,1)end
OF.util.publish(K.GOT_KEY,table.concat(H.gotLog,";"))
return true
end
end
return false
end
function G.host_bomb(az)
local ci=gNetworkPlayers[az]
local m=gMarioStates[az]
if ci==nil or m==nil then return false end
local bj=ci.globalIndex
if(H.bombs[bj]or 0)<=0 then return false end
H.bombs[bj]=H.bombs[bj]-1
local aO=G.bomb_reach(#OF.gamemodes.with_role(K.ROLE))
for _,b in ipairs(H.bodies)do
if b.act~=2 and(aO==nil or(b.x-m.pos.x)^2+(b.z-m.pos.z)^2<aO*aO)then
local k=G.KINDS[b.kind]
H.pts[bj]=(H.pts[bj]or 0)+(k.pts or 50)
b.act,b.t,b.hp=2,0,0
end
end
H.boom=H.boom%999+1
OF.util.publish(K.BOOM_KEY,string.format("%.0f %.0f %.0f %.0f",H.boom,bj,math.floor(m.pos.x),math.floor(m.pos.z)))
J()
return true
end
function G.host_down(aA)
local b5=gNetworkPlayers[aA]
local m=gMarioStates[aA]
if b5==nil or m==nil then return false end
H.mult[b5.globalIndex]=1
H.kills[b5.globalIndex]=0
for _,b in ipairs(H.bodies)do
if b.act~=2 and(b.x-m.pos.x)^2+(b.z-m.pos.z)^2<K.DOWN_CLEAR*K.DOWN_CLEAR then
b.act,b.t,b.hp=2,0,0
end
end
J()
return true
end
local ap=false
local function X()
if ap or OF.net==nil or type(OF.net.register_action)~="function"then return end
ap=true
OF.net.register_action("sbhit","round_move",G.host_hit)
OF.net.register_action("sbtake","round_move",G.host_take)
OF.net.register_action("sbbomb","round_move",G.host_bomb)
OF.net.register_action("sbdown","round_move",G.host_down)
end
G.register_asks=X
function G.ask(name,x,y,z)
X()
return OF.net.host_does(name,x,y,z)
end
local S={bodies={},shots={},drops={},flashes={},frame=0,lastBoom=nil,stream=nil,fx={},pops={}}
G.S=S
local function av(o)
if o==nil or o.activeFlags==0 then return true end
return OF.util.asks(OF.util,"owns")and not OF.util.owns(o)
end
local function N(o)if not av(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end end
local function aG(m,x,y,z,scale)
if m==nil then return nil end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,m,x,y,z,function(o)
o.oIntangibleTimer=-1
o.oInteractType=0
end)
if o~=nil then OF.util.optional("obj_scale",nil,o,scale or 1)end
return o
end
function G.glow(m,x,y,z,scale)
local o=aG(m,x,y,z,scale)
if o~=nil and o.header~=nil and o.header.gfx~=nil then
o.header.gfx.node.flags=o.header.gfx.node.flags|(GRAPH_RENDER_BILLBOARD or 0x4)
end
return o
end
function G.clear_world()
for _,b in pairs(S.bodies)do N(b.o)end
for _,s in ipairs(S.shots)do N(s.o)end
for _,d in pairs(S.drops)do N(d.o)N(d.glow)end
for _,e in ipairs(S.fx)do N(e.o)end
S.bodies,S.shots,S.drops,S.stream,S.fx,S.pops={},{},{},nil,{},{}
S.alive=0
end
OF.gamemodes.hook("swarmblaster",HOOK_ON_LEVEL_INIT,function()
S.bodies,S.shots,S.drops,S.stream,S.fx,S.pops={},{},{},nil,{},{}
end)
local function aI()
local text=OF.gamemodes.stream_read(K.STREAM)
if text==S.stream then return end
S.stream=text
local bx={}
if type(text)=="string"then
for id,kind,x,z,yaw,cj,hp in string.gmatch(text,"(%d+) (%d+) (%-?%d+) (%-?%d+) (%d+) (%d+) (%d+)")do
id=tonumber(id)
if id~=0 then
bx[id]=true
local b=S.bodies[id]
if b==nil then
b={id=id,kind=tonumber(kind),x=tonumber(x),z=tonumber(z),t=0}
S.bodies[id]=b
end
b.tx,b.tz=tonumber(x),tonumber(z)
b.yaw=(tonumber(yaw)*256)&0xFFFF
local a=tonumber(cj)
if b.act~=a then
b.act,b.at=a,0
if a==1 or a==2 or a==K.ACT_WIND then G.body_fx(b,a)end
end
b.hp=tonumber(hp)
end
end
end
for id,b in pairs(S.bodies)do
if not bx[id]then
N(b.o)
S.bodies[id]=nil
end
end
end
function G.lift_of(k)
local a6=OF.pets
local e=k~=nil and k.pet~=nil and a6~=nil and a6.BY_KEY~=nil and a6.BY_KEY[k.pet]or nil
if e==nil or not e.fly or(e.scale or 0)<=0 then return 0 end
return math.floor((e.hover or 90)*(k.scale or 1)/e.scale)
end
function G.draw_bodies()
local aC=0
for _,b in pairs(S.bodies)do
local k=G.KINDS[b.kind]
if k~=nil and not k.orb and b.act~=2 then aC=aC+1 end
if k~=nil then
b.t=b.t+1
b.at=(b.at or 0)+1
local dx,dz=((b.tx or b.x)-b.x)*0.35,((b.tz or b.z)-b.z)*0.35
b.x,b.z=b.x+dx,b.z+dz
if av(b.o)then
b.sc=nil
b.o=aG(G.kind_model(b.kind),b.x,0,b.z,k.orb and 0.8 or k.scale)
if b.o~=nil and k.pet~=nil and OF.util.asks(OF.pets,"dress_as")then
OF.pets.dress_as(b.o,k.pet,k.scale)
end
end
local o=b.o
if o~=nil and k.pet~=nil and OF.util.asks(OF.pets,"step_as")then
OF.pets.step_as(o,k.pet,math.sqrt(dx*dx+dz*dz))
end
if o~=nil then
o.oPosX,o.oPosY,o.oPosZ=b.x,k.orb and 150 or G.lift_of(k),b.z
o.oFaceAngleYaw=k.orb and((o.oFaceAngleYaw+0x900)&0xFFFF)or b.yaw
if b.act==K.ACT_WIND then o.oPosX=b.x+((S.frame%2==0)and 14 or-14)end
local sc=G.body_scale(k,b.act,b.at)
if sc~=b.sc then
b.sc=sc
OF.util.optional("obj_scale",nil,o,sc)
end
end
end
end
S.alive=aC
return aC
end
K.HIT_SWELL,K.SWELL=5,1.25
function G.body_scale(k,bz,at)
local base=k.orb and 0.8 or k.scale
at=at or 0
if bz==2 then return math.max(0.05,base-at*0.1)end
if bz==1 and at<K.HIT_SWELL then return base*K.SWELL end
if bz==K.ACT_WIND then return base*1.12 end
return base
end
function G.shot_model(bA)
local bB=K.SHOT_LOOK[bA or 0]or K.SHOT_LOOK[0]
return rawget(_G,bB.model)or model("of_foe_orb_geo"),bB.scale
end
local function R(x,z,yaw,a1,mine)
local m_,k=G.shot_model(a1)
local o=G.glow(m_,x,K.SHOT_Y,z,k)
S.shots[#S.shots+1]={o=o,x=x,z=z,vx=bl(yaw)*K.SHOT_SPEED,vz=bn(yaw)*K.SHOT_SPEED,
life=K.SHOT_LIFE,mine=mine,pierce=a1==3 and 3 or 1,hit={}}
end
local me={lives=3,aim=nil,fire=false,weapon=0,weaponUntil=0,boots=0,guard=0,
dash=0,dashes=K.DASHES,fireCool=0,hits={},hitAt=0,rowSaid=nil,rowAt=-100,
wave=0,got=nil,started=false,lastBomb=0,gotIds={}}
G.me=me
function G.forget()
me.lives,me.aim,me.fire,me.weapon,me.weaponUntil,me.boots,me.guard=3,nil,false,0,0,0,0
me.dash,me.dashes,me.fireCool,me.hits,me.hitAt,me.rowSaid,me.rowAt=0,K.DASHES,0,{},0,nil,-100
me.dashRefill=0
me.wave,me.got,me.started,me.gotIds=0,nil,false,{}
S.lastBoom=nil
for k in pairs(H)do if type(H[k])=="table"then H[k]={}end end
H.nextId,H.spawnAt,H.dropId,H.boom,H.frame,H.gate,H.killCount=1,0,1,0,0,0,0
H.gone=0
H.packLeft=0
S.multSeen,S.alive=nil,0
G.won=nil
end
local function aJ()
local aD,kept=S.shots,0
for _,s in ipairs(aD)do
s.life=s.life-1
s.x,s.z=s.x+s.vx,s.z+s.vz
local aP=s.life<=0 or math.abs(s.x)>G.ARENA.half or math.abs(s.z)>G.ARENA.half
local ck,cl=G.ARENA.pillarAt,G.ARENA.pillar
if math.abs(math.abs(s.x)-ck)<cl and math.abs(math.abs(s.z)-ck)<cl then aP=true end
if s.mine and not aP then
for id,b in pairs(S.bodies)do
local k=G.KINDS[b.kind]
if k~=nil and b.act~=2 and not s.hit[id]then
local r=k.radius+30
if(b.x-s.x)^2+(b.z-s.z)^2<r*r then
s.hit[id]=true
me.hits[id]=(me.hits[id]or 0)+1
s.pierce=s.pierce-1
OF.util.optional("spawn_mist_particles_variable",nil,0,0,20)
if s.pierce<=0 then aP=true break end
end
end
end
end
if aP then
N(s.o)
else
if s.o~=nil and not av(s.o)then
s.o.oPosX,s.o.oPosZ=s.x,s.z
s.o.oAnimState=(s.o.oAnimState or 0)+1
end
kept=kept+1
aD[kept]=s
end
end
for i=#aD,kept+1,-1 do aD[i]=nil end
if S.frame-me.hitAt>=K.HIT_EVERY and next(me.hits)~=nil then
local parts={}
for id,n in pairs(me.hits)do parts[#parts+1]=string.format("%.0f:%.0f,",id,n)end
me.hits,me.hitAt={},S.frame
G.ask(K.ASK_HIT,table.concat(parts))
end
end
local aa={}
function G.shot_sound(m,bC,key)
local spec=K.SHOT_SOUND[bC or 0]or K.SHOT_SOUND[0]
local bU=rawget(_G,spec[1])
if bU==nil or m==nil or not OF.util.asks(OF.gamemodes,"round_sound_throttled")then return nil end
return OF.gamemodes.round_sound_throttled(key,spec[2],bU,m.marioObj)
end
function G.body_fx(b,bD)
local k=G.KINDS[b.kind]
if k==nil or not OF.util.asks(OF.gamemodes,"round_sound_throttled")then return false end
if bD==1 then
OF.gamemodes.round_sound_throttled("sbhit",3,SOUND_ACTION_HIT_3,b.o)
return true
end
if bD==K.ACT_WIND then
local cm=rawget(_G,"SOUND_OBJ_BULLY_METAL")or rawget(_G,"SOUND_OBJ_BULLY_WALK")or SOUND_ACTION_HIT_3
OF.gamemodes.round_sound_throttled("sbwind",6,cm,b.o)
local cw=G.glow(rawget(_G,"E_MODEL_SMOKE")or rawget(_G,"E_MODEL_SPARKLES"),b.x,40,b.z,2.5)
S.fx[#S.fx+1]={o=cw,t=0,k=2.5}
return true
end
if bD~=2 then return false end
local big=(k.hp or 1)>=10
OF.gamemodes.round_sound_throttled(big and"sbkillbig"or"sbkill",big and 1 or 2,
big and SOUND_OBJ_ENEMY_DEATH_LOW or(k.orb and SOUND_GENERAL_FLAME_OUT or SOUND_OBJ_ENEMY_DEFEAT_SHRINK),b.o)
if big then OF.util.optional("set_camera_shake_from_hit",nil,SHAKE_MED_DAMAGE or SHAKE_SMALL_DAMAGE)end
local cx=G.glow(rawget(_G,"E_MODEL_SPARKLES"),b.x,60,b.z,big and 6 or 3.5)
S.fx[#S.fx+1]={o=cx,t=0,k=big and 6 or 3.5}
if not k.orb then S.pops[#S.pops+1]={x=b.x,z=b.z,t=0,text="+"..tostring(k.pts or 50)}end
return true
end
function G.fx_frame()
local keep={}
for _,e in ipairs(S.fx)do
e.t=e.t+1
if e.t>=K.FX_LIFE or av(e.o)then
N(e.o)
else
e.o.oAnimState=e.t
OF.util.optional("obj_scale",nil,e.o,e.k*(1+e.t/K.FX_LIFE))
keep[#keep+1]=e
end
end
S.fx=keep
local a7={}
for _,p in ipairs(S.pops)do
p.t=p.t+1
if p.t<K.POP_LIFE then a7[#a7+1]=p end
end
S.pops=a7
end
function G.wear_frame()
for bk=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[bk]
local row=bk~=0 and G.row_of(bk)or nil
local guard=bk==0 and me.guard>0 or(row~=nil and row.guard)
local bM=bk==0 and me.boots>G.now()
if m~=nil and m.marioObj~=nil and(bk==0 or row~=nil)then
if guard and S.frame%5==0 then m.particleFlags=(m.particleFlags or 0)|(PARTICLE_SPARKLES or 0)end
if bM and(m.forwardVel or 0)>8 and S.frame%2==0 then
m.particleFlags=(m.particleFlags or 0)|(PARTICLE_DUST or 0)
end
end
end
end
function G.mult_cue()
local cn=gNetworkPlayers[0]
local now=G.digit_of(K.MUL_KEY,cn~=nil and cn.globalIndex or 0)
local was=S.multSeen
S.multSeen=now
if was==nil or now<=was or now<=1 then return false end
local m=gMarioStates[0]
if m~=nil then
S.pops[#S.pops+1]={x=m.pos.x,z=m.pos.z,t=0,text="x"..tostring(now),mult=true}
end
local bV=rawget(_G,"SOUND_GENERAL2_ONE_UP_APPEAR")or rawget(_G,"SOUND_MENU_COLLECT_SECRET")
if bV~=nil then OF.gamemodes.round_sound(bV)end
return true
end
function G.wave_cues()
local w=G.wave()
local key=tostring(w.wave)..":"..tostring(w.phase)
if S.waveSeen==key then return false end
local first=S.waveSeen==nil
S.waveSeen=key
if first or w.wave<=0 then return false end
if w.phase==1 then
OF.gamemodes.round_sound(SOUND_GENERAL_RACE_GUN_SHOT)
if OF.util.asks(OF.hud,"banner")then
local theme=G.wave_theme(w.wave)
local text=OF.lang.fill("Wave @",tostring(w.wave))
if theme=="rush"then text=OF.lang.fill("Wave @ - rush!",tostring(w.wave))
elseif theme=="brute"then text=OF.lang.fill("Wave @ - brutes!",tostring(w.wave))end
OF.hud.banner("objective",text,nil,{quiet=true})
end
else
OF.gamemodes.round_sound(SOUND_GENERAL2_RIGHT_ANSWER)
end
return true
end
local function ak()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return 0 end
local aQ=0
for li=1,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[li]
local row=G.row_of(li)
if m~=nil and row~=nil and row.fire and row.lives>0 then
aa[li]=(aa[li]or 0)-1
if aa[li]<=0 then
aa[li]=K.FIRE_EVERY[row.weapon]or 5
aQ=aQ+1
R(m.pos.x,m.pos.z,row.aim,row.weapon,false)
G.shot_sound(m,row.weapon,"sbshot"..li)
if row.weapon==1 then
R(m.pos.x,m.pos.z,(row.aim+K.SPREAD)&0xFFFF,row.weapon,false)
R(m.pos.x,m.pos.z,(row.aim-K.SPREAD)&0xFFFF,row.weapon,false)
end
end
end
end
return aQ
end
G.remote_fire=ak
local function aR()
local list=G.drops()
local bE={}
for _,d in ipairs(list)do
bE[d.id]=true
local have=S.drops[d.id]
if have==nil or av(have.o)then
local spec=G.DROPS[d.kind]
have={o=aG(G.drop_model(d.kind),d.x,80,d.z,spec~=nil and spec.scale or 1),d=d,
glow=G.glow(rawget(_G,"E_MODEL_SPARKLES"),d.x,40,d.z,2.6)}
S.drops[d.id]=have
end
local o=have.o
if have.glow~=nil and not av(have.glow)then have.glow.oAnimState=S.frame//2 end
if o~=nil then
o.oPosY=90+24*math.sin(S.frame*0.12+d.id)
o.oFaceAngleYaw=(o.oFaceAngleYaw+0x400)&0xFFFF
local left=K.DROP_LIFE-(G.now()-d.born)
if left<3 and S.frame%6<3 then
o.header.gfx.node.flags=o.header.gfx.node.flags|GRAPH_RENDER_INVISIBLE
else
o.header.gfx.node.flags=o.header.gfx.node.flags&~GRAPH_RENDER_INVISIBLE
end
end
end
for id,have in pairs(S.drops)do
if not bE[id]then
N(have.o)
N(have.glow)
S.drops[id]=nil
end
end
return list
end
local function aS()
local s=gGlobalSyncTable[K.BOOM_KEY]
if type(s)~="string"or s==S.lastBoom then return end
local first=S.lastBoom==nil
S.lastBoom=s
if first then return end
local _,_,x,z=string.match(s,"^(%d+) (%d+) (%-?%d+) (%-?%d+)$")
OF.gamemodes.round_sound(SOUND_GENERAL_EXPLOSION6)
OF.util.optional("set_camera_shake_from_hit",nil,SHAKE_LARGE_DAMAGE)
if OF.foes~=nil and type(OF.foes.wave)=="function"and x~=nil then
local bd=G.bomb_reach(#OF.gamemodes.with_role(K.ROLE))
local b6=bd~=nil and math.ceil((bd-100)/90)or 40
pcall(OF.foes.wave,tonumber(x),20,tonumber(z),100,90,b6,80,0)
end
S.flash=12
end
K.ACT=at_load("allocate_shared_action",ACT_GROUP_MOVING|ACT_FLAG_MOVING)
function G.blasting(m)return m~=nil and K.ACT~=nil and OF.act.of(m)==K.ACT end
local function aT()
local co=gNetworkPlayers[0]
return co~=nil and co.globalIndex or 0
end
G.lastAt={}
local function aB(m)
if m==nil then return false end
local moving=(m.forwardVel or 0)>4
if m.playerIndex==0 then
local c=m.controller
local sx,sy=c.stickX or 0,c.stickY or 0
local cp=math.min(1,math.sqrt(sx*sx+sy*sy)/64)
local speed=(me.boots>G.now()and K.BOOTS_SPEED or K.SPEED)
local vx,vz=0,0
if cp>0.15 then
vx,vz=sx/64*speed,-sy/64*speed
m.intendedYaw=ad(vx,vz)
end
if me.dash>0 then
me.dash=me.dash-1
vx,vz=bl(me.dashYaw)*K.DASH_SPEED,bn(me.dashYaw)*K.DASH_SPEED
m.particleFlags=m.particleFlags|PARTICLE_DUST
end
m.vel.x,m.vel.z=vx,vz
m.forwardVel=math.sqrt(vx*vx+vz*vz)
moving=m.forwardVel>4
if me.aim~=nil then
m.faceAngle.y=me.aim
elseif moving then
m.faceAngle.y=ad(vx,vz)
end
end
local speed=m.forwardVel or 0
if m.playerIndex~=0 then
local was=G.lastAt[m.playerIndex]
local x,z=m.pos.x,m.pos.z
speed=was~=nil and math.sqrt((x-was[1])^2+(z-was[2])^2)or 0
if speed>200 then speed=0 end
G.lastAt[m.playerIndex]={x,z}
moving=speed>4
end
if moving then
OF.util.optional("set_character_anim_with_accel",nil,m,rawget(_G,"CHAR_ANIM_RUNNING")or 0,
math.floor(math.max(0.5,speed/24)*0x10000))
else
OF.util.optional("set_character_animation",nil,m,rawget(_G,"CHAR_ANIM_IDLE_HEAD_CENTER")or 0)
end
local step=perform_ground_step(m)
if step==(GROUND_STEP_LEFT_GROUND or 0)then m.vel.y=0 end
m.vel.y=0
return false
end
G.act_blast=aB
if K.ACT~=nil then at_load("hook_mario_action",K.ACT,{every_frame=aB})end
local function aw()
local bF=me.weaponUntil>G.now()and me.weapon or 0
local m0=gMarioStates[0]
local cq=me.aim or(m0~=nil and m0.faceAngle~=nil and m0.faceAngle.y)or 0
local v=string.format("%.0f %.0f %.0f %.0f %.0f %.0f",math.max(0,math.min(9,me.lives)),cq%0x10000,
me.fire and 1 or 0,bF,me.guard>0 and 1 or 0,me.dash>0 and 1 or 0)
if v==me.rowSaid or S.frame-me.rowAt<4 then return end
me.rowSaid,me.rowAt=v,S.frame
OF.util.publish_row(0,K.ME_KEY,v)
end
G.say_row=aw
function G.got_frame()
local s=gGlobalSyncTable[K.GOT_KEY]
if type(s)~="string"or s==me.got then return end
me.got=s
for entry in string.gmatch(s,"[^;]+")do
local cy,kind,id=string.match(entry,"^(%d+) (%d+) (%d+)$")
id=tonumber(id)
if tonumber(cy)==aT()and id~=nil and not me.gotIds[id]then
me.gotIds[id]=true
G.wear_got(tonumber(kind))
end
end
end
function G.wear_got(kind)
local now=G.now()
if kind==1 or kind==2 or kind==3 then
me.weapon,me.weaponUntil=kind,now+K.TIMED[kind]
elseif kind==4 then
me.boots=now+K.TIMED[4]
elseif kind==5 then
me.guard=math.max(me.guard,K.TIMED[5]*30)
elseif kind==7 then
me.lives=math.min(9,me.lives+1)
end
OF.gamemodes.cue("good")
local spec=G.DROPS[kind]
local bW=spec~=nil and spec.sound~=nil and rawget(_G,spec.sound)or nil
if bW~=nil then OF.gamemodes.round_sound(bW)end
if spec~=nil and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t(spec.word),nil,{quiet=true})
end
end
function G.my_frame(f,m)
local now=G.now()
local aH=G.wave()
if not me.started then
me.started=true
me.lives=f.lives
me.wave=aH.wave
end
if aH.wave~=me.wave then
me.wave=aH.wave
me.dashes=K.DASHES
if me.lives<=0 and aH.phase==1 then
me.lives,me.guard=1,K.GUARD_FRAMES
OF.gamemodes.set_ghost(false)
end
end
G.got_frame()
if me.lives<=0 then
me.fire=false
OF.gamemodes.set_ghost(true)
aw()
return
end
if not G.blasting(m)and K.ACT~=nil and(m.health or 0)>=0x100 then set_mario_action(m,K.ACT,0)end
local input=me.input or{}
me.input=nil
me.aim=input.aim
me.fire=input.aim~=nil or input.fireB==true
local ag=me.weaponUntil>now and me.weapon or 0
if me.fireCool>0 then me.fireCool=me.fireCool-1 end
if me.fire and me.fireCool<=0 and aH.phase~=nil then
local yaw=me.aim or m.faceAngle.y
me.fireCool=K.FIRE_EVERY[ag]or 5
R(m.pos.x,m.pos.z,yaw,ag,true)
if ag==1 then
R(m.pos.x,m.pos.z,(yaw+K.SPREAD)&0xFFFF,ag,true)
R(m.pos.x,m.pos.z,(yaw-K.SPREAD)&0xFFFF,ag,true)
end
G.shot_sound(m,ag,"sbshot")
end
if me.dashes<=0 then
me.dashRefill=(me.dashRefill or 0)+1
if me.dashRefill>=K.DASH_REFILL then
me.dashes,me.dashRefill=K.DASHES,0
OF.gamemodes.round_sound_from(m.marioObj,SOUND_GENERAL_COIN_SPURT or SOUND_MENU_CLICK_FILE_SELECT)
end
else
me.dashRefill=0
end
if input.dash and me.dashes>0 and me.dash<=0 then
me.dashes=me.dashes-1
me.dash=K.DASH_FRAMES
me.dashYaw=m.intendedYaw or m.faceAngle.y
OF.gamemodes.round_sound_from(m.marioObj,SOUND_ACTION_SPIN)
end
if input.bomb and G.digit_of(K.BOMB_KEY,aT())>0 and now-me.lastBomb>1 then
me.lastBomb=now
G.ask(K.ASK_BOMB)
end
local T=me.askedAt
if T==nil then T={}me.askedAt=T end
for _,d in ipairs(G.drops())do
if(d.x-m.pos.x)^2+(d.z-m.pos.z)^2<140*140
and(T[d.id]==nil or now-T[d.id]>1 or now<T[d.id])then
T[d.id]=now
me.asked=d.id
G.ask(K.ASK_TAKE,d.id)
end
end
if me.guard>0 then
me.guard=me.guard-1
local aU=m.marioObj.header.gfx.node
if me.guard%6<3 then aU.flags=aU.flags|GRAPH_RENDER_INVISIBLE
else aU.flags=aU.flags&~GRAPH_RENDER_INVISIBLE end
elseif me.dash<=0 then
for _,b in pairs(S.bodies)do
local k=G.KINDS[b.kind]
if k~=nil and b.act~=2 then
local r=k.radius+45
if(b.x-m.pos.x)^2+(b.z-m.pos.z)^2<r*r then
G.lose_life(m)
break
end
end
end
end
aw()
end
function G.lose_life(m)
me.lives=me.lives-1
me.guard=K.GUARD_FRAMES
me.weapon,me.weaponUntil=0,0
G.ask(K.ASK_DOWN)
OF.gamemodes.cue("bad")
OF.gamemodes.round_sound_from(m.marioObj,SOUND_MARIO_ATTACKED)
OF.util.optional("set_camera_shake_from_hit",nil,SHAKE_SMALL_DAMAGE)
if me.lives<=0 then
local bG=m.marioObj.header.gfx.node
bG.flags=bG.flags&~GRAPH_RENDER_INVISIBLE
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("Out of lives - back next wave"),nil,{quiet=true})
end
end
end
G.camAt,G.camLent=nil,false
local function ab(bf,x,y,z)if bf~=nil then bf.x,bf.y,bf.z=x,y,z end end
function G.let_the_camera_go()
if G.camLent then
G.camLent=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(K.KEY)end
end
if G.camAt==nil then return false end
G.camAt=nil
local s=gLakituState
if s~=nil then
s.posHSpeed,s.posVSpeed=K.CAM_SPEEDS[1],K.CAM_SPEEDS[2]
s.focHSpeed,s.focVSpeed=K.CAM_SPEEDS[3],K.CAM_SPEEDS[4]
end
OF.util.optional("skip_camera_interpolation",nil)
return true
end
function G.lens_goal(f)
local list=G.targets(f)
if#list==0 then return 0,0,K.CAM_UP_MOST end
local x0,x1,z0,z1=math.huge,-math.huge,math.huge,-math.huge
for _,p in ipairs(list)do
x0,x1=math.min(x0,p.x),math.max(x1,p.x)
z0,z1=math.min(z0,p.z),math.max(z1,p.z)
end
local b7=math.max(x1-x0,(z1-z0)*1.4)
local up=math.max(K.CAM_UP_MIN,math.min(K.CAM_UP_MOST,2600+b7*1.1))
return(x0+x1)/2,(z0+z1)/2,up
end
function G.hold_the_camera(f)
local s=gLakituState
local a8=OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()
if s==nil or s.pos==nil or f==nil or a8 or not G.here_ok(f)
or(OF.util.asks(OF.util,"hands_on")and OF.util.hands_on()~=nil)
or(OF.util.asks(OF.util,"round_screen")and not OF.util.round_screen())then
G.let_the_camera_go()
return nil
end
if not G.camLent and OF.util.asks(OF.util,"lend_free_cam")then
OF.util.lend_free_cam(K.KEY)
G.camLent=true
end
local fx,fz,up=G.lens_goal(f)
local at=G.camAt
if at==nil then
at={x=fx,z=fz,up=up}
G.camAt=at
OF.util.optional("skip_camera_interpolation",nil)
else
at.x=at.x+(fx-at.x)*K.CAM_EASE
at.z=at.z+(fz-at.z)*K.CAM_EASE
at.up=at.up+(up-at.up)*K.CAM_EASE*0.5
end
local px,py,pz=at.x,at.up,at.z+at.up*K.CAM_TILT
ab(s.pos,px,py,pz)
ab(s.curPos,px,py,pz)
ab(s.goalPos,px,py,pz)
ab(s.focus,at.x,0,at.z)
ab(s.curFocus,at.x,0,at.z)
ab(s.goalFocus,at.x,0,at.z)
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
s.yaw=0
return py
end
local mode={
key="swarmblaster",
caps={tiebreak=false},
coop=true,
reach=function()return G.wave().wave,"Wave"end,
hearsAll=true,
name="Swarm Blaster",
blurb="a camera from above - hold the yard against the swarm, together",
how="The camera is above the yard; the stick moves you.\n"
.."C buttons or the right stick aim and fire while held; B fires ahead.\n"
.."A dashes through the swarm, Z sets off a field bomb.\n"
.."Big lobbies: a tougher swarm, and a bomb clears only near you.\n"
.."Pickups: spread, rapid fire, a lance, boots, a guard, bombs, lives.\n"
.."Kills raise your multiplier; a lost life resets it. One score for all.",
aims={[K.ROLE]="Hold the yard - shoot the swarm, together."},
minPlayers=1,
maps={},
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
noNametags=false,
defaultLimit=600,
music=SEQ_LEVEL_KOOPA_ROAD,
teams=false,
options={
{key="waves",name="Waves",
help="how many waves the lobby must hold out",
choices={
{key="ten",name="ten",help="a brute wave every fifth"},
{key="fifteen",name="fifteen",help="a longer stand"},
{key="twenty",name="twenty",help="for a strong lobby"},
{key="endless",name="endless",help="until the clock or the last life - for the score"},
}},
{key="lives",name="Lives",
help="how many lives every player starts with",
choices={
{key="three",name="three",help="the standard"},
{key="one",name="one",help="every touch counts"},
{key="five",name="five",help="a forgiving stand"},
}},
},
}
G.mode=mode
function mode.setup(players)
G.seated={}
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE)
if entry.np~=nil then G.seated[#G.seated+1]=entry.np.globalIndex end
end
return true
end
function mode.pin()
local place=OF.util.asks(OF.arena,"find")and G.yard_here()and OF.arena.find(K.PLACE)or nil
local bN=gNetworkPlayers[0]
if place==nil or bN==nil or place.level~=bN.currLevelNum then
G.noRoom=true
return
end
G.noRoom=false
G.forget()
H.rng=math.random(1,999999)
local bO=K.WAVES[OF.gamemodes.option_now("waves")or"ten"]or 10
local bP=K.LIVES[OF.gamemodes.option_now("lives")or"three"]or 3
OF.util.publish(K.AT_KEY,string.format("%.0f %.0f %.0f %.0f %.0f",bN.currLevelNum,bN.currAreaIndex,H.rng,bO,bP))
for _,b8 in ipairs(G.seated or{})do
H.pts[b8],H.mult[b8],H.bombs[b8]=0,1,K.BOMBS_START
end
J()
OF.util.publish(K.DROP_KEY,"")
P(0,0,0)
end
function G.warm_models()
local n=0
for kind in pairs(G.KINDS)do if G.kind_model(kind)~=nil then n=n+1 end end
return n
end
function mode.on_start()
X()
pcall(G.warm_models)
local host=OF.util.is_host()
local keep=host and{pts=H.pts,mult=H.mult,bombs=H.bombs,rng=H.rng}or nil
G.forget()
if keep~=nil then H.pts,H.mult,H.bombs,H.rng=keep.pts,keep.mult,keep.bombs,keep.rng end
end
function mode.late_join(aq)
OF.gamemodes.set_role(aq,K.ROLE)
local np=gNetworkPlayers[aq]
if OF.util.is_host()and np~=nil then
H.pts[np.globalIndex]=H.pts[np.globalIndex]or 0
H.mult[np.globalIndex]=H.mult[np.globalIndex]or 1
H.bombs[np.globalIndex]=H.bombs[np.globalIndex]or K.BOMBS_START
J()
end
return K.ROLE
end
mode.seat={
score="none",
take=function(aV)
local cr=gNetworkPlayers[aV]
if cr==nil then return nil end
local gi=cr.globalIndex
local kept=nil
if H.pts[gi]~=nil then
kept={pts=H.pts[gi],mult=H.mult[gi],bombs=H.bombs[gi],kills=H.kills[gi]}
end
H.pts[gi],H.mult[gi],H.bombs[gi],H.kills[gi]=nil,nil,nil,nil
if kept~=nil then H.gone=(H.gone or 0)+(kept.pts or 0)end
if OF.util.is_host()then J()end
return kept
end,
give=function(aW,kept,b9)
local cs=gNetworkPlayers[aW]
if b9~="back"or type(kept)~="table"or cs==nil then return end
local bQ=cs.globalIndex
H.pts[bQ],H.mult[bQ]=kept.pts or 0,kept.mult or 1
H.bombs[bQ],H.kills[bQ]=kept.bombs or K.BOMBS_START,kept.kills
H.gone=math.max(0,(H.gone or 0)-(kept.pts or 0))
J()
end,
}
function G.hand_back_mario()
local m=gMarioStates[0]
G.hold_mouse(false)
G.mouseYaw=nil
if m==nil or m.marioObj==nil then return end
local bH=m.marioObj.header.gfx.node
bH.flags=bH.flags&~GRAPH_RENDER_INVISIBLE
if G.blasting(m)then set_mario_action(m,ACT_IDLE,0)end
end
function mode.scenery()
S.frame=S.frame+1
local f=G.field()
if OF.gamemodes.state()==OF.gamemodes.OFF or f==nil or not G.here_ok(f)or not OF.util.round_screen()then
G.clear_world()
G.let_the_camera_go()
if OF.gamemodes.sceneryGone then G.hand_back_mario()end
return
end
G.hold_the_camera(f)
if(S.flash or 0)>0 then S.flash=S.flash-1 end
aI()
G.draw_bodies()
aR()
ak()
aJ()
aS()
G.fx_frame()
G.wear_frame()
G.wave_cues()
if OF.gamemodes.role(0)==K.ROLE then G.mult_cue()end
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local f=G.field()
local m=gMarioStates[0]
if f==nil or m==nil or OF.gamemodes.role(0)~=K.ROLE or not G.here_ok(f)then return end
G.my_frame(f,m)
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 or OF.gamemodes.role(0)~=K.ROLE then return end
if G.camAt~=nil and m.area~=nil and m.area.camera~=nil then m.area.camera.yaw=0 end
if not G.blasting(m)then return end
local c=m.controller
if c==nil then return end
local a9,ba=0,0
if(c.buttonDown&U_CBUTTONS)~=0 then ba=ba-1 end
if(c.buttonDown&D_CBUTTONS)~=0 then ba=ba+1 end
if(c.buttonDown&L_CBUTTONS)~=0 then a9=a9-1 end
if(c.buttonDown&R_CBUTTONS)~=0 then a9=a9+1 end
local rx,ry=tonumber(c.extStickX)or 0,tonumber(c.extStickY)or 0
if rx*rx+ry*ry>30*30 then a9,ba=rx,-ry end
local bI=(a9~=0 or ba~=0)and ad(a9,ba)or nil
local al=G.mouse_aim()
local a2=al~=nil and OF.util.asks(OF.flat,"mouse")and OF.flat.mouse("left",true)
if bI==nil and a2 then bI=al end
local was=me.input or{}
me.input={
aim=bI,
fireB=(c.buttonDown&B_BUTTON)~=0,
dash=was.dash or(c.buttonPressed&A_BUTTON)~=0
or(al~=nil and OF.flat.mouse("right",false)),
bomb=was.bomb or(c.buttonPressed&Z_TRIG)~=0,
}
for _,button in ipairs({A_BUTTON,B_BUTTON,Z_TRIG})do OF.input.take(m,button)end
for _,button in ipairs({U_CBUTTONS,D_CBUTTONS,L_CBUTTONS,R_CBUTTONS})do OF.input.take(m,button,true)end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if G.noRoom then
OF.gamemodes.abandon("Swarm Blaster is played in Sentry Square.")
return
end
local f=G.field()
if f==nil then return end
G.host_frame(f)
local _,total=G.points()
if G.won then
OF.gamemodes.finish_coop(OF.lang.fill("The yard held - every wave beaten, @ points.",tostring(total)),true)
return
end
local any,aL=false,false
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do
local row=G.row_of(entry.localIndex)
if row~=nil then
aL=true
if row.lives>0 then any=true end
end
end
if aL and not any and G.now()>3 then
OF.gamemodes.finish_coop(OF.lang.fill("The swarm took the yard at wave @ - @ points.",
tostring(G.wave().wave),tostring(total)),false)
end
end
function mode.still_winnable()
return#OF.gamemodes.with_role(K.ROLE)>=1
end
function mode.terms()
return OF.lang.t("hold the yard against every wave")
end
function mode.on_timeout()
local _,total=G.points()
OF.gamemodes.finish_coop(OF.lang.fill("Time - the yard held to wave @, @ points.",
tostring(G.wave().wave),tostring(total)),true)
end
function mode.controls_lines()
return{OF.lang.t("Stick - move   C buttons or mouse - aim and fire"),
OF.lang.t("B - fire ahead   A or right mouse - dash   Z - field bomb")}
end
function mode.pauseControls()
return OF.pause.walking({
move=OF.lang.t("Move (up is up on the screen)"),
jump=OF.lang.t("Dash"),attack=OF.lang.t("Fire ahead"),
crouch=OF.lang.t("Field bomb"),camera=OF.lang.t("Aim and fire")})
end
function G.left_in_wave(aX)
aX=aX or G.wave()
if aX.phase~=1 then return 0 end
return(aX.left or 0)+(S.alive or 0)
end
local aj={x=0,y=0,z=0}
function G.draw_pops()
if OF.util.world_screen==nil or#S.pops==0 then return 0 end
local n=0
for _,p in ipairs(S.pops)do
if OF.util.world_screen({x=p.x,y=160+p.t*5,z=p.z},aj)then
local a=math.floor(255*math.min(1,(K.POP_LIFE-p.t)/12))
local w=0
local size=p.mult and 1.6 or 1
local ok,tw=pcall(OF.util.text_size,p.text,size)
if ok and type(tw)=="number"then w=tw end
if p.mult then
OF.util.text(p.text,aj.x-w/2,aj.y,size,120,230,255,a)
else
OF.util.text(p.text,aj.x-w/2,aj.y,size,255,230,90,a)
end
n=n+1
end
end
return n
end
G.MOUSE={holder="swarmblaster",dead=18,fresh=3,cross=10}
G.mouseAt,G.mouseYaw,G.mouseHeld=-100,nil,false
function G.hold_mouse(on)
if on==G.mouseHeld then return end
G.mouseHeld=on
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse(G.MOUSE.holder,on)end
end
local am={x=0,y=0,z=0}
function G.read_mouse(m)
local ct=OF.util.asks(OF.flat,"kbm")and OF.flat.kbm()
if not ct or m==nil or OF.util.menu_has_screen()or OF.util.world_screen==nil then
G.hold_mouse(false)
G.mouseYaw=nil
return nil
end
G.hold_mouse(true)
local mx=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))
local my=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))
if mx==nil or my==nil or not OF.util.world_screen({x=m.pos.x,y=m.pos.y+80,z=m.pos.z},am)then
G.mouseYaw=nil
return nil
end
local ca,py=mx-am.x,my-am.y
G.mouseYaw=(ca*ca+py*py>G.MOUSE.dead*G.MOUSE.dead)and ad(ca,py)or nil
G.mouseAt=S.frame
G.aim_cross(mx,my)
return G.mouseYaw
end
function G.aim_cross(x,y)
if djui_hud_render_rect==nil then return end
local r=G.MOUSE.cross
djui_hud_set_color(255,255,0,230)
djui_hud_render_rect(x-r,y-1,r*2,2)
djui_hud_render_rect(x-1,y-r,2,r*2)
end
function G.mouse_aim()
if G.mouseYaw==nil or S.frame-G.mouseAt>G.MOUSE.fresh then return nil end
return G.mouseYaw
end
function G.draw_dash_bar()
if OF.hud==nil or type(OF.hud.prompt)~="function"then return false end
if OF.gamemodes.role(0)~=K.ROLE or me.lives<=0 or me.dashes>=K.DASHES then return false end
local other=OF.hud.state~=nil and OF.hud.state.prompt or nil
if other~=nil and other.action~="jump"and OF.hud.now()-(other.at or-100)<=1 then return false end
if me.dashes<=0 then
OF.hud.prompt("jump",OF.lang.t("Dash recharging"),(me.dashRefill or 0)/K.DASH_REFILL,{tone="bad"})
else
OF.hud.prompt("jump",OF.lang.t("Dash"),me.dashes/K.DASHES,{tone="target"})
end
return true
end
function mode.hud()
local f=G.field()
if f==nil then G.hold_mouse(false)return end
if OF.gamemodes.role(0)==K.ROLE and me.lives>0 then G.read_mouse(gMarioStates[0])else G.hold_mouse(false)end
if not G.here_ok(f)then
OF.gamemodes.away_banner("The yard is somewhere else")
return
end
if(S.flash or 0)>0 then
djui_hud_set_color(255,250,230,math.floor(math.min(K.FLASH_MOST,S.flash*K.FLASH_MOST/12)))
djui_hud_render_rect(0,0,djui_hud_get_screen_width(),djui_hud_get_screen_height())
end
if OF.util.asks(OF.util,"legend")then OF.util.legend(mode.controls_lines())end
local ao=G.wave()
local bX,total=G.points()
local cu=aT()
if OF.util.asks(OF.hud,"state_line")then
local a3=me.weaponUntil>G.now()and me.weapon or 0
local line=OF.lang.fill("Wave @   lives @",tostring(ao.wave),tostring(math.max(0,me.lives)))
.."   x"..tostring(G.digit_of(K.MUL_KEY,cu)).."   "
..OF.lang.fill("bombs @   dashes @",tostring(G.digit_of(K.BOMB_KEY,cu)),tostring(me.dashes))
if a3>0 then
line=line.."   "..OF.lang.fill("@ @s",OF.lang.t(G.DROPS[a3].word),
tostring(math.max(0,math.ceil(me.weaponUntil-G.now()))))
end
if me.boots>G.now()then
line=line.."   "..OF.lang.fill("boots @s",tostring(math.max(0,math.ceil(me.boots-G.now()))))
end
local left=G.left_in_wave(ao)
if ao.phase==1 and left>0 then line=line.."   "..OF.lang.fill("left @",tostring(left))end
if ao.phase==0 and ao.wave>0 then
line=OF.lang.fill("Wave @ held - the next in @",tostring(ao.wave),
tostring(math.max(1,math.ceil(K.BREAK_SECONDS-(G.now()-ao.since)))))
end
OF.hud.state_line("sbstate",line,{prio=40,tone=me.lives>0 and"cold"or"mute"})
end
local rows={}
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do
local bR=entry.np
if bR~=nil then
rows[#rows+1]={name=bR.name,score=bX[bR.globalIndex]or 0,
right=tostring(bX[bR.globalIndex]or 0),localIndex=entry.localIndex}
end
end
table.sort(rows,function(a,b)return a.score>b.score end)
if OF.util.asks(OF.gamemodes,"board_cap")then rows=OF.gamemodes.board_cap(rows,OF.gamemodes.SIDE_BOARD_ROWS or 16)end
OF.util.board(djui_hud_get_screen_width()*0.03,djui_hud_get_screen_height()*0.24,
OF.lang.fill("Team @",tostring(total)),rows,{width=200,column=140})
G.draw_dash_bar()
G.draw_pops()
end
function mode.cleanup()
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
G.hold_mouse(false)
G.mouseYaw=nil
G.clear_world()
G.let_the_camera_go()
if m~=nil and m.marioObj~=nil then
local bJ=m.marioObj.header.gfx.node
bJ.flags=bJ.flags&~GRAPH_RENDER_INVISIBLE
end
if m~=nil and G.blasting(m)then set_mario_action(m,ACT_IDLE,0)end
OF.gamemodes.set_ghost(false)
OF.util.publish_row(0,K.ME_KEY,"")
if OF.util.is_host()then
OF.util.publish(K.AT_KEY,nil)
OF.util.publish(K.WAVE_KEY,nil)
OF.util.publish(K.PTS_KEY,nil)
OF.util.publish(K.MUL_KEY,nil)
OF.util.publish(K.BOMB_KEY,nil)
OF.util.publish(K.DROP_KEY,nil)
OF.util.publish(K.BOOM_KEY,nil)
OF.util.publish(K.GOT_KEY,nil)
OF.gamemodes.stream_send(K.STREAM,nil)
end
G.forget()
G.noRoom=false
return true
end
mode.contract={
syncKeys={"ofM_SbAt","ofM_SbBomb","ofM_SbBoom","ofM_SbDrop","ofM_SbGot","ofM_SbMul",
"ofM_SbWave","ofM_SwPts"},
death="fake",
respawn="world",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Score"},
controls={
{button="Right stick",text="Aim and fire"},
{button="A",text="Dash"},
{button="Z",text="Field bomb"},
},
rules="Hold the yard against the swarm, together. Kills raise your multiplier; a lost life resets it.",
}
function mode.end_stat(key,i)
if key=="Score"then return OF.util.score(i)end
return nil
end
OF.gamemodes.register(mode)
