OF=OF or{}
OF.sky=OF.sky or{}
local sky=OF.sky
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local G=setmetatable({},{__index=function(t,k)
if OF.util==nil then return nil end
setmetatable(t,{__index=OF.util})
return OF.util[k]
end})
local function gamemodes()return OF.gamemodes end
local function teams()return OF.teams end
local function shooter()return OF.shooter end
local function ak()return OF.arms end
local function input()return OF.input end
local function H()return OF.hud end
local function bV()return OF.slots end
local function a1()return OF.gravaxes end
local function aI()return OF.gravplanet end
local function aG()return OF.COURSE_GROUND end
local function panel()return OF.panel end
local function venues()return OF.venues end
local function cu()return OF.spectate end
local function ci()return OF.modifiers end
local function engine()return OF.engine end
local function cv()return OF.director end
local function dg(ma,mb,mc,dx,dy,dz,jZ)
return false
end
local function bW()return OF.cheats end
local function hits()return OF.hits end
local function tags()return OF.tags end
local function rules()return OF.rules end
local function groups()return OF.groups end
local function eb()return OF.powerups end
local function spawner()return OF.spawner end
local function tank()return OF.tank end
local function eB()return OF.rides end
local function dW()return OF.notify end
local function b7()return OF.camfeel end
local function eW()return OF.forgeix end
local function aU(name,spec,fn)return OF.packet_kind(name,spec,fn)end
local function bh(data)return OF.packet_stamp(data)end
local function bX(word)return OF.lang.t(word)end
local function c4(n,one,g7)return OF.lang.plural(n,one,g7)end
local function dX(m,list,gj,j1,j2,free)
local FP=OF.forgeplay
if FP==nil or type(FP.ride_door)~="function"then return nil end
return FP.ride_door(m,list,gj,j1,j2,free)
end
local function g8(o,x,y,z,yaw,key)
if OF.forge~=nil and type(OF.forge.move_thing)=="function"then
OF.forge.move_thing(o,x,y,z,yaw,key)
else
o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,o.oMoveAngleYaw=x,y,z,yaw,yaw
OF.util.optional("network_send_object",nil,o,true)
end
end
local function gk(o)return tonumber(o.oSyncID)or 0 end
OF.gravplanet=OF.gravplanet or{}
OF.gravplanet.FREE=OF.gravplanet.FREE or{}
local ah="pilot"
local a2="out"
sky.ROLE_FLY,sky.ROLE_OUT=ah,a2
local aJ="ofM_SkyTo"
sky.TARGET_KEY=aJ
sky.PACKET_SHOT="skyshot"
sky.PACKET_DOWN="skydown"
sky.CRUISE,sky.BOOST,sky.SCOPED,sky.MIN=40,72,16,14
sky.ACCEL,sky.DECEL=2.4,1.6
sky.PITCH_RATE,sky.PITCH_MAX,sky.LEVEL=0x1C0,0x31C7,0xA0
sky.YAW_RATE,sky.YAW_EASE=0x260,0x38
sky.BANK_K,sky.BANK_MAX=12,0x2700
sky.DEADZONE=8
sky.SCOPE_AIM,sky.SCOPE_MOST,sky.SCOPE_REST,sky.SCOPE_FOV=0.4,120,60,20
sky.BOOST_FULL=150
sky.BOOST_REFILL=sky.BOOST_FULL/240
sky.ROLL_FRAMES,sky.ROLL_JINK,sky.ROLL_REST=24,17,90
sky.BOLT=45
sky.REACH=24000
sky.AIM_AHEAD=6000
sky.PLANE_SCALE=1.35
local ae=sky.PLANE_SCALE
sky.BODY_UP=45*ae
sky.SPHERES={{at=-45*ae,r=46*ae},{at=10*ae,r=52*ae},
{at=62*ae,r=34*ae,head=true}}
sky.AIM={cone=math.tan(math.rad(0.9)),lockCone=math.tan(math.rad(1.8)),least=30,most=260,
lockIn=math.cos(math.rad(2.5)),lockOut=math.cos(math.rad(4)),lockFrames=10,lockRay=6,
friction=0.65,near=1500,rollShrink=0.7}
sky.PROTECT=60
sky.DOWN_FRAMES=90
sky.DOWN_GRAVITY,sky.DOWN_TERMINAL=2.6,70
sky.RING_PAD,sky.RING_MIN,sky.RING_MAX=900,4500,13000
sky.BOUND_SOFT,sky.CEIL_UP,sky.SPAWN_UP,sky.SPAWN_R=1400,2600,1500,0.62
sky.SPAWNS=16
sky.CAM={back=1050,boostBack=1.2,up=150,ahead=1200,aheadUp=40,ease=0.50,distEase=0.08,
roll=0.3}
sky.CAM_ROLL=sky.CAM.roll
sky.NET={extrapMost=9,leadMost=4,errDecay=0.78,snap=1200,bankEase=0.35}
sky.MOUSE={gain=20,off=0x2700,steer=0.18,quiet=90,ramp=6}
sky.SENS={0.4,0.55,0.7,0.85,1.0,1.2,1.45,1.75,2.1}
sky.SENS_PLAIN=5
sky.MOUSE_STORE={on="sky_mouseaim",sens="sky_mousesens"}
local bi=nil
local function aB()
if bi==nil then
local n=math.floor(tonumber(G.stored(sky.MOUSE_STORE.sens,nil))or sky.SENS_PLAIN)
bi={on=G.stored(sky.MOUSE_STORE.on,nil)~="0",
sens=math.max(1,math.min(#sky.SENS,n))}
end
return bi
end
function sky.mouse_aim_on()
return aB().on
end
function sky.mouse_sens_step()
return aB().sens
end
function sky.set_mouse_aim(on)
if not G.store(sky.MOUSE_STORE.on,on and"1"or"0")then
return false,"The save file would not take that - nothing changed."
end
aB().on=on==true
return true
end
function sky.set_mouse_sens(step)
step=math.floor(tonumber(step)or sky.SENS_PLAIN)
if step<1 or step>#sky.SENS then return false,"That is not a setting."end
if not G.store(sky.MOUSE_STORE.sens,tostring(step))then
return false,"The save file would not take that - nothing changed."
end
aB().sens=step
return true
end
function sky.mouse_sens_words(step)
return tostring(math.floor(sky.SENS[step or sky.mouse_sens_step()]*100+0.5)).."%"
end
sky.SANITY={keep=20,reach=490*ae}
sky.BOXES,sky.ARROWS,sky.TRAIL_FAR,sky.TRAIL_LEN,sky.GLINT_CONE=6,3,9000,12,0.9945
local X,ax,ag,az=1,2,4,8
local ab,bj,aw=16,32,64
sky.BITS={frozen=X,scoped=ax,boost=ag,roll=az,
hidden=ab,crash=bj,rollLeft=aw}
local dh={dogfight=true,lastace=true}
local co=3
sky.WHERE={
{key="bob",level="LEVEL_BOB",name="Bob-omb Battlefield",
help="the open bowl, the mountain in the middle as cover"},
{key="wf",level="LEVEL_WF",name="Whomp's Fortress",
help="a tower to circle and a short drop all round"},
{key="ssl",level="LEVEL_SSL",name="Shifting Sand Land",
help="the wide desert, the pyramid and the pillars as cover"},
{key="ttm",level="LEVEL_TTM",name="Tall, Tall Mountain",
help="fights up and down the slopes of the peak"},
{key="thi",level="LEVEL_THI",name="Tiny-Huge Island",
help="the big island: hills, a lake and a mountain"},
{key="ccm",level="LEVEL_CCM",name="Cool, Cool Mountain",
help="a snowy peak, the slide's ridges below"},
{key="lll",level="LEVEL_LLL",name="Lethal Lava Land",
help="islands in a lava sea - fly low at your peril"},
{key="rr",level="LEVEL_RR",name="Rainbow Ride",
help="open sky round a carpet road and a house in the clouds"},
{key="castle",level="LEVEL_CASTLE_GROUNDS",name="Castle Grounds",
help="home turf, the castle as one big obstacle"},
}
sky.WHERE_BY={}
for _,row in ipairs(sky.WHERE)do sky.WHERE_BY[row.key]=row end
function sky.level_of(row)
if row==nil then return nil end
if row.venue~=nil then
local place=G.asks(venues(),"place_of")and venues().place_of(row.venue)or nil
return place~=nil and place.level or nil
end
return _G[row.level]
end
local S={
pitch=0,yawVel=0,speed=40,boost=150,scopeAt=nil,scopeRest=0,
rollAt=nil,rollDir=1,rollReady=0,boltAt=0,fireWas=false,zWas=false,
lifeAt=0,down=nil,lives=co,mark=nil,cam=nil,lens=false,hold=nil,
place=nil,spots={},rifles={},hidden={},trails={},seenBlast={},
planes={},planeHid={},turnBank=0,
longest=0,kick=0,warned=-999,seated=false,wingsSet=false,
blasts={},opened=false,
}
sky.state=S
local function J()
return G.optional("get_global_timer",0)or 0
end
local function av()
local modes=gamemodes()
if modes==nil or modes.since_start==nil then return 0 end
return math.floor((modes.since_start()or 0)*30)
end
local function N(v,lo,iC)
if v<lo then return lo end
if v>iC then return iC end
return v
end
local function has(v,b)return(v or 0)&b~=0 end
local function aj(v)return((math.floor(v)+0x8000)&0xFFFF)-0x8000 end
local function aC(v)
if v>=0 then return math.floor(v)end
return-math.floor(-v)
end
local function c7(v,target,step)
if v>target then return math.max(target,v-step)end
if v<target then return math.min(target,v+step)end
return target
end
local function aR(a)return a*math.pi/0x8000 end
local function aa(gl,yaw)
local p,y=aR(gl),aR(yaw)
local c=math.cos(p)
return sky.vec(c*math.sin(y),math.sin(p),c*math.cos(y))
end
sky.nose_of=aa
local function cw(yaw)
local y=aR(yaw)
return-math.cos(y),math.sin(y)
end
local function bY(yaw)
local j3,j4=cw(yaw)
return sky.vec(j3,0,j4)
end
sky.right3=bY
local ap=at_load("allocate_mario_action",
(ACT_GROUP_AIRBORNE or 0x080)|(ACT_FLAG_AIR or 0x800)
|(ACT_FLAG_SWIMMING_OR_FLYING or 0x10000000))
local T=at_load("allocate_mario_action",
(ACT_GROUP_AIRBORNE or 0x080)|(ACT_FLAG_AIR or 0x800)
|(ACT_FLAG_INVULNERABLE or 0x20000))
sky.ACT_SKY,sky.ACT_SKY_DOWN=ap,T
if ap~=nil then OF.gravplanet.FREE[ap]=true end
if T~=nil then OF.gravplanet.FREE[T]=true end
local function P(m)
return m~=nil and ap~=nil and m.action==ap
end
local function ai(m)
return m~=nil and T~=nil and m.action==T
end
sky.flying,sky.wrecked=P,ai
local mode
local function a3()
local modes=gamemodes()
if modes==nil or modes.current==nil or mode==nil then return nil end
if modes.current()~=mode then return nil end
return modes.state()
end
local function dY()
local iD=a3()
return iD~=nil and iD==gamemodes().ACTIVE
end
local function running()
local st=a3()
return st~=nil and(st==gamemodes().ACTIVE or st==gamemodes().COUNTDOWN)
end
sky.running=running
local function rule()
local pick=gamemodes().option_now("rule")
if dh[pick or""]then return pick end
return"dogfight"
end
sky.rule=rule
local function aE(key)
return sky.WHERE_BY[key or""]or sky.WHERE[1]
end
function sky.where_key(eX)
local ec
if eX then
ec=G.asks(gamemodes(),"option_showing")
and gamemodes().option_showing("skyaces","where")or nil
else
ec=gamemodes().option_now("where")
end
return aE(ec).key
end
sky.SKY_TILT=12
function sky.tilt_pivot(key)
local g9=aI()
local dZ=g9~=nil and g9.SETS~=nil and key~=nil and g9.SETS[key]or nil
if dZ==nil or dZ.planets==nil or#dZ.planets==0 then return nil end
local ha,hb,hc=0,0,0
for _,hd in ipairs(dZ.planets)do ha,hb,hc=ha+hd.c[1],hb+hd.c[2],hc+hd.c[3]end
local n=#dZ.planets
return ha/n,hb/n,hc/n
end
local frames={}
function sky.frame_of(row)
if row==nil or row.tilted~=true then return nil end
local eC=tonumber(sky.SKY_TILT)or 0
if eC==0 then return nil end
local f=frames[row.key]
if f~=nil and f.deg==eC then return f end
local x,y,z=sky.tilt_pivot(row.venue)
if x==nil then return nil end
local a=math.rad(eC)
f={deg=eC,cos=math.cos(a),sin=math.sin(a),x=x,y=y,z=z}
frames[row.key]=f
return f
end
function sky.frame()
local he=a3()
if he==nil or he==gamemodes().OFF or he==gamemodes().LOBBY then return nil end
return sky.frame_of(aE(sky.where_key(false)))
end
function sky.vec(x,y,z,f)
if f==nil then f=sky.frame()end
if not f then return x,y,z end
return x,y*f.cos-z*f.sin,y*f.sin+z*f.cos
end
function sky.unvec(x,y,z,f)
if f==nil then f=sky.frame()end
if not f then return x,y,z end
return x,y*f.cos+z*f.sin,-y*f.sin+z*f.cos
end
function sky.to_frame(x,y,z,f)
if f==nil then f=sky.frame()end
if not f then return x,y,z end
local a,b,c=sky.unvec(x-f.x,y-f.y,z-f.z,f)
return f.x+a,f.y+b,f.z+c
end
function sky.to_world(x,y,z,f)
if f==nil then f=sky.frame()end
if not f then return x,y,z end
local a,b,c=sky.vec(x-f.x,y-f.y,z-f.z,f)
return f.x+a,f.y+b,f.z+c
end
function sky.world_pose(eD,yaw,fh)
local f=sky.frame()
if f==nil or a1()==nil then return eD,yaw,fh end
return a1().world_euler({1,0,0},{0,f.cos,f.sin},{0,-f.sin,f.cos},eD,yaw,fh)
end
local function aA(di)
local row=gPlayerSyncTable[di]
local v=G.row_score(row)
return type(v)=="number"and v or 0
end
sky.score_of=aA
local function ay()
local want=gGlobalSyncTable[aJ]
if type(want)~="number"or want<=0 then return 12 end
return math.floor(N(want,3,60))
end
sky.target_kills=ay
local function aV()
return gamemodes().role(0)==a2
end
local function aL(dj)
if dj==0 then return false end
local m=gMarioStates[dj]
if not P(m)then return false end
if not G.in_fight(dj)then return false end
if G.optional("is_player_active",0,m)==0 then return false end
if teams().in_play()and teams().same(0,dj)then return false end
return true
end
sky.enemy_ok=aL
function sky.box_of(bH,area)
local d_=aG()~=nil and aG()[bH]~=nil
and aG()[bH][area or 1]or nil
if type(d_)~="string"or not G.asks(gamemodes(),"unpack_points")then return nil end
local d0=gamemodes().unpack_points(d_)
if#d0<4 then return nil end
local hf,hg=0,0
local ys={}
for _,p in ipairs(d0)do
hf,hg=hf+p.x,hg+p.z
ys[#ys+1]=p.y
end
local iE,iF=hf/#d0,hg/#d0
local fi=0
for _,p in ipairs(d0)do
local d=math.sqrt((p.x-iE)^2+(p.z-iF)^2)
if d>fi then fi=d end
end
table.sort(ys)
local low,top,gW=ys[1],ys[#ys],ys[math.floor((#ys+1)/2)]
local r=N(fi+sky.RING_PAD,sky.RING_MIN,sky.RING_MAX)
local fj=top+sky.CEIL_UP
local iG=N(gW+sky.SPAWN_UP,low+900,fj-700)
return{level=bH,area=area or 1,x=iE,z=iF,r=r,
low=low,mid=gW,top=top,ceil=fj,alt=iG}
end
sky.FLOOR_DOWN=1400
function sky.cluster_box(ed,key,f)
local hh=aI()
local d1=hh~=nil and hh.SETS~=nil and hh.SETS[key]or nil
if d1==nil or d1.planets==nil or#d1.planets==0 then return nil end
local hi={}
for i,p in ipairs(d1.planets)do
local x,y,z=p.c[1],p.c[2],p.c[3]
if f~=nil then x,y,z=sky.to_frame(x,y,z,f)end
hi[i]={x,y,z}
end
local hj,hk,n=0,0,0
for _,c in ipairs(hi)do hj,hk,n=hj+c[1],hk+c[3],n+1 end
local iH,iI=hj/n,hk/n
local fk,low,top,ee=0,math.huge,-math.huge,0
for i,p in ipairs(d1.planets)do
local c=hi[i]
local d=math.sqrt((c[1]-iH)^2+(c[3]-iI)^2)+p.r
if d>fk then fk=d end
low,top=math.min(low,c[2]-p.r),math.max(top,c[2]+p.r)
ee=ee+c[2]
end
local r=N(fk+sky.RING_PAD,sky.RING_MIN,sky.RING_MAX)
local fl=top+sky.CEIL_UP
return{level=ed,area=1,x=iH,z=iI,r=r,low=low,mid=ee/n,top=top,
ceil=fl,floor=low-sky.FLOOR_DOWN,alt=math.min(top+sky.SPAWN_UP,fl-700),
planets=key,frame=f}
end
function sky.place()
local row=aE(sky.where_key(false))
local level=sky.level_of(row)
if type(level)~="number"then return nil end
local p=S.place
local f=sky.frame_of(row)
if p==nil or p.level~=level or p.frame~=f then
if row.venue~=nil then
S.place=sky.cluster_box(level,row.venue,f)
else
S.place=sky.box_of(level,1)
end
p=S.place
end
return p
end
sky.PLANET_SKIN=30
function sky.planet_crash(x,y,z)
local GP=aI()
local p=S.place
if GP==nil or GP.on~=true or p==nil or p.planets==nil or type(GP.planet_of)~="function"then
return nil
end
local k,ux,uy,uz,r=GP.planet_of(x,y,z)
local hl=GP.planet(k)
local ground=hl.r+GP.relief_h(hl,ux,uy,uz)
if r<ground+sky.PLANET_SKIN then return"ground"end
local _,_,_,fm=GP.push_out_of_rocks(ux,uy,uz,r-(ground-hl.r),k)
if fm then return"wall"end
return nil
end
function sky.in_room(dl)
local p=sky.place()
if p==nil then return false end
local np=gNetworkPlayers[dl or 0]
return np~=nil and np.currLevelNum==p.level and np.currAreaIndex==p.area
end
function sky.spots()
local p=sky.place()
if p==nil or not sky.in_room(0)then return nil end
local f=p.frame
local key=p.level..":"..p.area..":"..(f~=nil and f.deg or 0)
if S.spots[key]~=nil then return S.spots[key]end
local list={}
for i=1,sky.SPAWNS do
local a=(i-1)*2*math.pi/sky.SPAWNS
local iJ=p.x+math.sin(a)*p.r*sky.SPAWN_R
local iK=p.z+math.cos(a)*p.r*sky.SPAWN_R
local yaw=aj(math.atan(p.x-iJ,p.z-iK)*0x8000/math.pi)
local x,y,z=iJ,p.alt+((i%3)-1)*160,iK
if f~=nil then x,y,z=sky.to_world(x,y,z,f)end
local floor=G.optional("find_floor_height",nil,x,y+4000,z)
if type(floor)=="number"and floor>-10000 and floor>y-600 then
y=math.min(floor+700,p.ceil-300)
end
local ef=G.optional("find_ceil_height",nil,x,y,z)
if type(ef)=="number"and ef<y+300 then y=ef-300 end
list[#list+1]={x=x,y=y,z=z,yaw=sky.clear_heading(x,y,z,yaw,f)}
end
S.spots[key]=list
return list
end
sky.CLEAR_AHEAD,sky.CLEAR_STEP=3200,0x1555
function sky.clear_heading(x,y,z,yaw,f)
local best,cz=yaw,-1
local w=f~=nil and f or false
for n=0,12 do
local turn=(n==0)and 0 or(((n+1)//2)*sky.CLEAR_STEP*((n%2==1)and 1 or-1))
local h=aj(yaw+turn)
local dx,dz=math.sin(aR(h)),math.cos(aR(h))
local free=sky.CLEAR_AHEAD
local hm,hn,ho=dx*sky.CLEAR_AHEAD,0,dz*sky.CLEAR_AHEAD
if w then hm,hn,ho=sky.vec(hm,hn,ho,w)end
local c8=G.optional("collision_find_surface_on_ray",nil,x,y+sky.BODY_UP,z,hm,hn,ho)
if c8~=nil and c8.surface~=nil and c8.hitPos~=nil then
local iL,hp,iM=c8.hitPos.x-x,c8.hitPos.y-y-sky.BODY_UP,c8.hitPos.z-z
if not w then hp=0 end
free=math.sqrt(iL*iL+hp*hp+iM*iM)
end
local back=sky.CAM.back+120
local hq,by,hr=-dx*back,sky.CAM.up,-dz*back
if w then hq,by,hr=sky.vec(hq,by,hr,w)end
local gX=G.optional("collision_find_surface_on_ray",nil,x,y+sky.BODY_UP,z,hq,by,hr)
local cA=gX==nil or gX.surface==nil
if free>=sky.CLEAR_AHEAD and cA then return h end
if free>cz and cA then best,cz=h,free end
end
return best
end
function sky.opening_spot(bZ)
local list=sky.spots()
if list==nil then return nil end
local iN=gNetworkPlayers[bZ or 0]
if iN==nil then return nil end
local aM={}
local cB=teams().in_play()and teams().of(bZ or 0)or nil
for _,entry in ipairs(gamemodes().played())do
local hs=teams().in_play()and teams().of(entry.localIndex)or nil
if hs==cB then aM[#aM+1]=entry.np.globalIndex end
end
table.sort(aM)
aM=gamemodes().turned(aM)
local at,n=1,math.max(1,#aM)
for i,g in ipairs(aM)do if g==iN.globalIndex then at=i end end
local first,dm=1,#list
if cB~=nil then
local sides={}
for _,ht in ipairs(teams().LIST or{})do sides[#sides+1]=ht.key end
local count=math.max(2,#sides)
local si=1
for i,key in ipairs(sides)do if key==cB then si=i end end
dm=math.floor(#list/count)
first=(si-1)*dm+1
end
local index=first+math.floor((at-1)*dm/n)%dm
return list[index]
end
sky.FRESH=2500
function sky.respawn_spot(eE,gm)
local list=sky.spots()
if list==nil then return nil end
local enemies={}
for _,entry in ipairs(G.connected_players())do
if aL(entry.localIndex)then
local o=gMarioStates[entry.localIndex]
enemies[#enemies+1]=o.pos
end
end
local best,cj=nil,-1
for _,b8 in ipairs(list)do
local fo=1e12
for _,e in ipairs(enemies)do
local d=(e.x-b8.x)^2+(e.y-b8.y)^2+(e.z-b8.z)^2
if d<fo then fo=d end
end
local gn=eE~=nil and((b8.x-eE)^2+(b8.z-gm)^2)<sky.FRESH^2
local score=fo-(gn and 1e11 or 0)
if score>cj then best,cj=b8,score end
end
return best
end
local function aW()
local F=b7()
return(F~=nil and type(F.sign_y)=="function")and F.sign_y()or 1
end
local function cq(v)
v=tonumber(v)or 0
if v>-sky.DEADZONE and v<sky.DEADZONE then return 0 end
return N(v/64,-1,1)
end
local function cC(bI,raw)
if raw==0 then return 0 end
bI=bI or 0
local step=1/sky.MOUSE.ramp
local same=bI==0 or(bI>0)==(raw>0)
if not same then bI=0 end
if math.abs(raw)>=0.99 and math.abs(raw)>math.abs(bI)+step then
return bI+(raw>0 and step or-step)
end
return raw
end
sky.ramp=cC
local bk="skyaces"
local function am(on)
if on==(S.mouseHeld==true)then return end
if on then
S.mouseHeld=G.asks(G,"lend_setting")and G.lend_setting("hudMouseLock",bk,
"djui_hud_is_mouse_locked","djui_hud_set_mouse_locked",true)==true
else
S.mouseHeld=false
if G.asks(G,"return_setting")then G.return_setting("hudMouseLock",bk)end
end
end
sky.grab_mouse=am
function sky.mouse_frame(j5,j6,yaw,dn,k)
local now=J()
local dx,dy=0,0
if S.mouseHeld and not(G.asks(panel(),"holds_view")and panel().holds_view())then
dx=tonumber(G.optional("djui_hud_get_raw_mouse_x",0))or 0
dy=tonumber(G.optional("djui_hud_get_raw_mouse_y",0))or 0
if dx~=0 or dy~=0 then S.mouseAt=now end
end
local fp=G.asks(input(),"device")and input().device()or"none"
local on=fp=="mouse"or(S.mouseAt~=nil and now-S.mouseAt<sky.MOUSE.quiet)
if G.menu_has_screen()then on=false end
if not sky.mouse_aim_on()then on=false end
am(on)
if not on then
S.aimYaw,S.aimPitch=nil,nil
return false
end
if S.aimYaw==nil or j5~=0 or j6~=0 then S.aimYaw,S.aimPitch=yaw,dn end
local fq=sky.MOUSE.gain*sky.SENS[sky.mouse_sens_step()]*(k or 1)
S.aimYaw=aj(S.aimYaw-dx*fq)
S.aimPitch=S.aimPitch-dy*fq
local off=sky.MOUSE.off
local fs=aj(S.aimYaw-yaw)
if fs>off then S.aimYaw=aj(yaw+off)elseif fs<-off then S.aimYaw=aj(yaw-off)end
S.aimPitch=N(S.aimPitch,math.max(-sky.PITCH_MAX,dn-off),math.min(sky.PITCH_MAX,dn+off))
return true
end
sky.CURSOR={off=0x1C00,spring=0.32,home=0.06,idle=45}
function sky.cursor_frame(c,k)
local now=J()
local turn,eg=0,0
if c~=nil and G.asks(b7(),"look_input")then turn,eg=b7().look_input(c)end
local dx,dy=0,0
local ft=G.asks(input(),"device")and input().device()or"none"
local eY=sky.mouse_aim_on()and not G.menu_has_screen()
and(ft=="mouse"or(S.mouseAt~=nil and now-S.mouseAt<sky.MOUSE.quiet))
am(eY)
if S.mouseHeld and not(G.asks(panel(),"holds_view")and panel().holds_view())then
dx=tonumber(G.optional("djui_hud_get_raw_mouse_x",0))or 0
dy=tonumber(G.optional("djui_hud_get_raw_mouse_y",0))or 0
if dx~=0 or dy~=0 then S.mouseAt=now end
end
local C=sky.CURSOR
local cy,cp=S.curYaw or 0,S.curPitch or 0
if turn~=0 or eg~=0 then
local j7,wp=-turn*C.off,eg*C.off
cy,cp=cy+(j7-cy)*C.spring,cp+(wp-cp)*C.spring
S.curAt,S.curBy=now,"stick"
elseif dx~=0 or dy~=0 then
local fu=sky.MOUSE.gain*sky.SENS[sky.mouse_sens_step()]*(k or 1)
cy,cp=cy-dx*fu,cp-dy*fu
S.curAt,S.curBy=now,"mouse"
elseif S.curBy=="stick"then
cy,cp=cy*(1-C.spring),cp*(1-C.spring)
elseif S.curAt==nil or now-S.curAt>C.idle then
cy,cp=cy*(1-C.home),cp*(1-C.home)
end
if math.abs(cy)<8 then cy=0 end
if math.abs(cp)<8 then cp=0 end
S.curYaw,S.curPitch=N(cy,-C.off,C.off),N(cp,-C.off,C.off)
return S.curYaw,S.curPitch
end
local function bJ(iO,rate)
return N(iO*sky.MOUSE.steer,-rate,rate)
end
sky.steer_to=bJ
local function b_(m)
if m==nil then return end
local want=(MARIO_WING_CAP or 0x8)|(MARIO_CAP_ON_HEAD or 0x10)
if(m.flags&want)~=want then m.flags=m.flags|want end
if(m.capTimer or 0)~=0 then m.capTimer=0 end
S.wingsSet=true
end
local function dp(m)
if m==nil or not S.wingsSet then return end
S.wingsSet=false
m.flags=m.flags&~(MARIO_WING_CAP or 0x8)
end
function sky.launch(m,bl,d2)
if m==nil or bl==nil or ap==nil then return false end
m.pos.x,m.pos.y,m.pos.z=bl.x,bl.y,bl.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.faceAngle.x,m.faceAngle.y,m.faceAngle.z=0,bl.yaw or 0,0
S.pitch,S.yawVel,S.speed=0,0,sky.CRUISE
S.boost,S.scopeAt,S.scopeRest,S.rollAt,S.rollReady=sky.BOOST_FULL,nil,0,nil,0
S.down,S.cam=nil,nil
S.lock,S.locked,S.lockN,S.friction=nil,false,0,false
S.aimYaw,S.aimPitch=nil,nil
S.curYaw,S.curPitch,S.curAt,S.curBy=0,0,nil,nil
if S.ring~=nil then for i=1,sky.SANITY.keep do S.ring[i].set=false end end
S.hold=d2 and{x=bl.x,y=bl.y,z=bl.z}or nil
b_(m)
set_mario_action(m,ap,d2 and X or 0)
m.health=0x880
return true
end
local function b9(m,x0,y0,z0,speed)
local dx,dy,dz=m.pos.x-x0,m.pos.y-y0,m.pos.z-z0
local want=(speed or 0)*0.25
return want>2 and dx*dx+dy*dy+dz*dz<want*want
end
sky.stalled=b9
local function iP(m)
local c=m.controller
local arg=m.actionArg or 0
local p=S.place or sky.place()
m.health,m.hurtCounter=0x880,0
m.peakHeight=m.pos.y
b_(m)
if has(arg,X)then
local h=S.hold
if h~=nil then m.pos.x,m.pos.y,m.pos.z=h.x,h.y,h.z end
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.angleVel.x,m.angleVel.y=0,0
return false
end
local now=J()
local gp=cC(S.stickX,c~=nil and cq(c.stickX)or 0)
local hu=cC(S.stickY,c~=nil and cq(c.stickY)*aW()or 0)
S.stickX,S.stickY=gp,hu
local fv=c~=nil and(c.buttonDown or 0)or 0
local eZ=c~=nil and(c.buttonPressed or 0)or 0
local eh=S.pitch
local bn=has(fv,L_TRIG or 0x0020)
if S.scopeRest>0 then S.scopeRest=S.scopeRest-1 end
if bn and S.scopeAt==nil and S.scopeRest<=0 then S.scopeAt=now end
if S.scopeAt~=nil and(not bn or now-S.scopeAt>=sky.SCOPE_MOST)then
if bn then S.scopeRest=sky.SCOPE_REST end
S.scopeAt=nil
end
local aX=S.scopeAt~=nil
local k=aX and sky.SCOPE_AIM or 1
if S.friction then k=k*sky.AIM.friction end
sky.cursor_frame(c,k)
S.aimYaw,S.aimPitch=nil,nil
local dq=false
if hu~=0 then
S.pitch=S.pitch-hu*sky.PITCH_RATE*k
elseif dq then
S.pitch=S.pitch+N((S.aimPitch-S.pitch)*sky.MOUSE.steer,-sky.PITCH_RATE*k,sky.PITCH_RATE*k)
else
S.pitch=c7(S.pitch,0,sky.LEVEL)
end
local f=p~=nil and p.frame or nil
local lx,ly,lz=m.pos.x,m.pos.y,m.pos.z
if f~=nil then lx,ly,lz=sky.to_frame(lx,ly,lz,f)end
if p~=nil and ly>p.ceil-150 then
S.pitch=math.min(S.pitch,-0x600*N((ly-p.ceil+150)/300,0.2,1))
end
if p~=nil and p.floor~=nil and ly<p.floor+150 then
S.pitch=math.max(S.pitch,0x600*N((p.floor+150-ly)/300,0.2,1))
end
S.pitch=N(S.pitch,-sky.PITCH_MAX,sky.PITCH_MAX)
local want=-gp*sky.YAW_RATE*k
if gp==0 and dq then
want=bJ(aj(S.aimYaw-(m.faceAngle.y or 0)),sky.YAW_RATE*k)
end
if S.yawVel<want then S.yawVel=math.min(want,S.yawVel+sky.YAW_EASE)
elseif S.yawVel>want then S.yawVel=math.max(want,S.yawVel-sky.YAW_EASE)end
local yaw=m.faceAngle.y or 0
if p~=nil then
local dx,dz=lx-p.x,lz-p.z
local d=math.sqrt(dx*dx+dz*dz)
local fw=p.r-sky.BOUND_SOFT
if d>fw then
local fB=math.atan(p.x-lx,p.z-lz)*0x8000/math.pi
local diff=aj(fB-yaw)
local share=N((d-fw)/sky.BOUND_SOFT,0,1)
yaw=yaw+N(diff,-0x500,0x500)*0.12*share
if d>p.r-40 then
local j8,j9=p.x+dx/d*(p.r-40),p.z+dz/d*(p.r-40)
m.pos.x,m.pos.y,m.pos.z=sky.to_world(j8,ly,j9,f or false)
end
end
end
yaw=aj(yaw+S.yawVel)
local aN=has(fv,A_BUTTON or 0x8000)and S.boost>0 and not aX
if aN then S.boost=S.boost-1 else S.boost=math.min(sky.BOOST_FULL,S.boost+sky.BOOST_REFILL)end
local top=aX and sky.SCOPED or(aN and sky.BOOST or sky.CRUISE)
if S.speed<top then S.speed=math.min(top,S.speed+sky.ACCEL)
else S.speed=math.max(top,S.speed-sky.DECEL*(aX and 3 or 1))end
S.speed=math.max(sky.MIN,S.speed)
if S.rollReady>0 then S.rollReady=S.rollReady-1 end
if has(eZ,Z_TRIG or 0x2000)and S.rollAt==nil and S.rollReady<=0 and not aX then
S.rollAt=now
local ei=gp
if ei==0 and dq then ei=-aj(S.aimYaw-(m.faceAngle.y or 0))end
S.rollDir=ei<0 and-1 or 1
S.rollReady=sky.ROLL_REST
gamemodes().round_sound_from(m.marioObj,SOUND_ACTION_SPIN)
end
local a4=nil
if S.rollAt~=nil then
a4=(now-S.rollAt)/sky.ROLL_FRAMES
if a4>=1 then S.rollAt,a4=nil,nil end
end
local ka,kb,kc=aa(S.pitch,yaw)
m.vel.x,m.vel.y,m.vel.z=ka*S.speed,kb*S.speed,kc*S.speed
local bank=N(-S.yawVel*sky.BANK_K,-sky.BANK_MAX,sky.BANK_MAX)
S.turnBank=bank
if a4~=nil then
local kd,ke,kf=bY(yaw)
local ej=math.sin(a4*math.pi)*sky.ROLL_JINK*S.rollDir
m.vel.x,m.vel.y,m.vel.z=m.vel.x+kd*ej,m.vel.y+ke*ej,m.vel.z+kf*ej
bank=bank+S.rollDir*sky.roll_curve(a4)*0x10000
end
m.forwardVel=S.speed
m.faceAngle.x=aC(S.pitch)
m.faceAngle.y=yaw
m.faceAngle.z=aj(bank)
m.slideVelX,m.slideVelZ=m.vel.x,m.vel.z
m.angleVel.y=math.floor(S.yawVel)
m.angleVel.x=aC(S.pitch-eh)
local bits=0
if aX then bits=bits|ax end
if aN then bits=bits|ag end
if a4~=nil then
bits=bits|az
if S.rollDir<0 then bits=bits|aw end
end
m.actionArg=bits
local kg,kh,z0=m.pos.x,m.pos.y,m.pos.z
local result=perform_air_step(m,0)
if result==AIR_STEP_NONE and b9(m,kg,kh,z0,S.speed)then
sky.crash(m,"wall")
return false
end
if result==AIR_STEP_LANDED then
sky.crash(m,"ground")
return false
end
local cD=sky.planet_crash(m.pos.x,m.pos.y,m.pos.z)
if cD~=nil then
sky.crash(m,cD)
return false
end
if result==AIR_STEP_HIT_WALL then
if m.wall~=nil then
sky.crash(m,"wall")
return false
end
if p~=nil then
local ki,_,kj=sky.to_frame(m.pos.x,m.pos.y,m.pos.z,f or false)
m.faceAngle.y=aj(math.atan(p.x-ki,p.z-kj)*0x8000/math.pi)
S.yawVel=0
end
elseif result==(AIR_STEP_HIT_LAVA_WALL or-99)then
sky.crash(m,"ground")
return false
end
local water=G.optional("find_water_level",nil,m.pos.x,m.pos.z)
if type(water)=="number"and water>-10000 and m.pos.y<water then
sky.crash(m,"water")
return false
end
if p~=nil and select(2,sky.to_frame(m.pos.x,m.pos.y,m.pos.z,f or false))<p.low-3000 then
sky.crash(m,"void")
return false
end
gamemodes().round_sound_from(m.marioObj,SOUND_MOVING_FLYING)
if aN and S.boostWas~=true then
gamemodes().round_sound_from(m.marioObj,SOUND_ACTION_FLYING_FAST)
end
S.boostWas=aN
return false
end
local function bD(m)
local want=(MARIO_WING_CAP or 0x8)|(MARIO_CAP_ON_HEAD or 0x10)
if(m.flags&want)~=want then m.flags=m.flags|want end
end
local function cE(m)
if m==nil or m.marioObj==nil then return end
local arg=m.actionArg or 0
local dr=0x10000
if has(arg,ag)then dr=0x1A000
elseif has(arg,ax)or has(arg,X)then dr=0x9000 end
if CHAR_ANIM_WING_CAP_FLY~=nil then
G.optional("set_character_anim_with_accel",nil,m,CHAR_ANIM_WING_CAP_FLY,dr)
end
local g=m.marioObj.header.gfx
local t=(J()+(m.playerIndex or 0)*11)*0.11
local e_=math.sin(t)*0x100
g.angle.x=-(m.faceAngle.x or 0)+e_
g.angle.y=m.faceAngle.y or 0
g.angle.z=m.faceAngle.z or 0
local bo=m.marioBodyState
if bo~=nil and bo.headAngle~=nil then
local bank=m.faceAngle.z or 0
if has(arg,az)then bank=0 end
local gq=N(-bank*0.35,-0x1400,0x1400)
local gr=N((m.faceAngle.x or 0)*0.25,-0x800,0x800)
bo.headAngle.y=math.floor(bo.headAngle.y+(gq-bo.headAngle.y)*0.3)
bo.headAngle.x=math.floor(bo.headAngle.x+(gr-bo.headAngle.x)*0.3)
end
if m.playerIndex~=0 then bD(m)end
end
local function c9(m)
if m==nil then return false end
if m.playerIndex~=0 then
cE(m)
return false
end
local result=iP(m)
if P(m)then
cE(m)
sky.remember_place(m)
end
return result
end
sky.act_sky=c9
local function a5(x,y,z,big)
if bV()==nil or type(bV().spawn_non_sync)~="function"then return end
local model,bhv=_G.E_MODEL_EXPLOSION,_G.id_bhvStaticObject
if type(model)~="number"or type(bhv)~="number"then return end
local o=bV().spawn_non_sync(bhv,model,x,y,z,function(iQ)
G.optional("obj_scale",nil,iQ,big and 2.2 or 1.4)
end)
if o~=nil then S.blasts[#S.blasts+1]={o=o,left=14,grow=big and 0.12 or 0.08}end
G.optional("spawn_mist_particles_variable",nil,20,120,46)
if G.asks(gamemodes(),"round_sound")then
gamemodes().round_sound(SOUND_GENERAL2_BOBOMB_EXPLOSION)
end
end
sky.blast_at=a5
local function cF()
for i=#S.blasts,1,-1 do
local b=S.blasts[i]
b.left=b.left-1
local eF=G.owns(b.o)
if b.left<=0 or not eF then
if eF then G.optional("obj_mark_for_deletion",nil,b.o)end
table.remove(S.blasts,i)
else
local kk=(b.o.header.gfx.scale.x or 1)+b.grow
G.optional("obj_scale",nil,b.o,kk)
end
end
end
function sky.go_down(m,cG,gs)
if m==nil or T==nil or ai(m)then return false end
local bu=cG==nil
S.down={at=J(),killer=cG,crash=bu,x=m.pos.x,z=m.pos.z,
spin=(cG~=nil and 1 or-1)*0x1300}
S.scopeAt,S.rollAt=nil,nil
if bu then
a5(m.pos.x,m.pos.y+40,m.pos.z,true)
m.vel.x,m.vel.y,m.vel.z=0,0,0
else
m.vel.x,m.vel.z=m.vel.x*0.6,m.vel.z*0.6
m.vel.y=math.max(m.vel.y*0.5,8)
G.optional("play_character_sound",nil,m,CHAR_SOUND_ATTACKED)
end
set_mario_action(m,T,bu and(bj|ab)or 0)
G.optional("set_camera_shake_from_hit",nil,SHAKE_LARGE_DAMAGE or 4)
if rule()=="lastace"then
S.lives=math.max(0,S.lives-1)
G.publish_row(0,"ofScore",S.lives)
if S.lives<=0 then
gamemodes().set_role(0,a2)
G.publish_row(0,"ofGmTime",gamemodes().since_start())
end
elseif bu and aA(0)>0 then
G.publish_row(0,"ofScore",aA(0)-1)
end
local word=bu and"CRASHED"or"SHOT DOWN"
local sub=nil
if bu then
sub=({ground="you touched the ground",wall="you hit a wall",
water="you hit the water",void="you fell out of the sky"})[gs or"ground"]
if rule()~="lastace"then sub=(sub or"").." - one kill lost"end
end
if rule()=="lastace"and S.lives>0 then
sub=c4(S.lives,"1 life left","@ lives left")
end
if G.asks(H(),"banner")then
H().banner("out",bX(word),sub~=nil and bX(sub)or nil,{quiet=true})
end
gamemodes().cue("bad")
return true
end
local function cH(m)
if m==nil or m.marioObj==nil then return false end
local arg=m.actionArg or 0
local ca=m.playerIndex or 0
local g=m.marioObj.header.gfx
if has(arg,ab)then
g.node.flags=g.node.flags&~(GRAPH_RENDER_ACTIVE or 1)
S.hidden[ca]=true
if ca~=0 and S.seenBlast[ca]==nil then
S.seenBlast[ca]=J()
a5(m.pos.x,m.pos.y+40,m.pos.z,has(arg,bj))
end
else
S.seenBlast[ca]=nil
G.optional("set_character_animation",nil,m,CHAR_ANIM_AIRBORNE_ON_STOMACH)
local t=(m.actionTimer or 0)
g.angle.x=math.floor(-0x1800-math.min(t*0x180,0x2000))
g.angle.y=m.faceAngle.y or 0
g.angle.z=aj((m.faceAngle.z or 0)+t*0x1300)
m.particleFlags=(m.particleFlags or 0)|(PARTICLE_FIRE or 0x800)
m.actionTimer=t+1
end
if ca~=0 then return false end
m.health,m.hurtCounter=0x880,0
local d=S.down
if d==nil then
S.down={at=J(),crash=true}
d=S.down
end
if not has(arg,ab)then
m.vel.y=math.max(m.vel.y-sky.DOWN_GRAVITY,-sky.DOWN_TERMINAL)
m.faceAngle.z=aj((m.faceAngle.z or 0)+0)
local result=perform_air_step(m,0)
local water=G.optional("find_water_level",nil,m.pos.x,m.pos.z)
local iR=type(water)=="number"and water>-10000 and m.pos.y<water
if result==AIR_STEP_LANDED or result==AIR_STEP_HIT_WALL or iR
or(S.place~=nil and select(2,sky.to_frame(m.pos.x,m.pos.y,m.pos.z,S.place.frame or false))
<S.place.low-3000)then
a5(m.pos.x,m.pos.y+40,m.pos.z,false)
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.actionArg=arg|ab
end
else
m.vel.x,m.vel.y,m.vel.z=0,0,0
end
if J()-d.at>=sky.DOWN_FRAMES then
if aV()then
local p=S.place
if p~=nil then m.pos.x,m.pos.y,m.pos.z=sky.to_world(p.x,p.ceil+400,p.z,p.frame or false)end
m.actionArg=arg|ab
else
sky.respawn(m)
end
end
return false
end
sky.act_down=cH
function sky.respawn(m)
m=m or gMarioStates[0]
local d=S.down
local fC=sky.respawn_spot(d~=nil and d.x or nil,d~=nil and d.z or nil)
if fC==nil then return false end
local g=m.marioObj.header.gfx
g.node.flags=g.node.flags|(GRAPH_RENDER_ACTIVE or 1)
S.hidden[0]=nil
sky.launch(m,fC,false)
m.invincTimer=sky.PROTECT
S.lifeAt=av()
S.boltAt=0
G.optional("spawn_mist_particles_variable",nil,12,60,30)
return true
end
local function cI()
for dt in pairs(S.hidden)do
local m=gMarioStates[dt]
if m==nil or m.marioObj==nil then
S.hidden[dt]=nil
elseif not(ai(m)and has(m.actionArg,ab))then
local g=m.marioObj.header.gfx
g.node.flags=g.node.flags|(GRAPH_RENDER_ACTIVE or 1)
S.hidden[dt]=nil
S.seenBlast[dt]=nil
end
end
end
function sky.crash(m,gt)
return sky.go_down(m,nil,gt)
end
local function aK()return true end
sky.no_gravity=aK
do
local aS=sky.frame
sky.frame_full=aS
local kept,da,du,cJ=false,nil,nil,nil
local a6={hits=0,misses=0,mismatches=0}
sky.frameStats=a6
function sky.frame()
local hv=G.pass_memo_gen
local g=hv~=nil and hv()or nil
if g==nil then return aS()end
local fD=sky.SKY_TILT
if kept and da==g and cJ==fD then
a6.hits=a6.hits+1
if G.passMemoProbe and aS()~=du then a6.mismatches=a6.mismatches+1 end
return du
end
a6.misses=a6.misses+1
local f=aS()
if hv()==g then kept,da,du,cJ=true,g,f,fD end
return f
end
end
if ap~=nil then
at_load("hook_mario_action",ap,{every_frame=c9,gravity=aK})
end
if T~=nil then
at_load("hook_mario_action",T,{every_frame=cH,gravity=aK})
end
local function bE()
if not G.asks(shooter(),"model_spec")then return nil,nil end
local row,id=shooter().model_spec("rifle")
if row==nil then return nil,nil end
return row,id
end
local function b0(fE)
local o=S.rifles[fE]
if o~=nil and G.owns(o.o)then
G.optional("obj_mark_for_deletion",nil,o.o)
end
S.rifles[fE]=nil
end
function sky.drop_rifles()
for hw in pairs(S.rifles)do b0(hw)end
end
local function cK()
local row,model=bE()
local wanted={}
if row~=nil and running()then
for _,entry in ipairs(G.connected_players())do
local bK=entry.localIndex
local m=gMarioStates[bK]
local dv=bK==0 and S.scopeAt~=nil
if P(m)and not dv and G.optional("is_player_active",0,m)~=0 then
local pl=S.planes[bK]
local hx,hy,hz
if pl==nil then hx,hy,hz=shooter().hand_of(m)end
if pl~=nil then hx,hy,hz=pl.x,pl.y,pl.z end
if hx~=nil or pl~=nil then
wanted[bK]=true
local cL=S.rifles[bK]
if cL==nil or not G.owns(cL.o)then
local o=G.asks(bV(),"spawn_non_sync")
and bV().spawn_non_sync(id_bhvStaticObject,model,hx,hy,hz,nil)or nil
if o~=nil then
local k=shooter().MODEL_SCALE*shooter().hold_of("rifle").k
G.optional("obj_scale_xyz",nil,o,k,k,k)
if G.asks(shooter(),"mark_ours")then shooter().mark_ours(o,model)end
end
cL={o=o}
S.rifles[bK]=cL
end
local o=cL.o
if o~=nil and pl~=nil then
local k=shooter().MODEL_SCALE*shooter().hold_of("rifle").k
local iS=((row.muzzleZ or 0)+(row.rear or 0))/2*k
local kl,km,kn=sky.plane_point(0,sky.PLANE.gunY-(row.muzzleY or 0)*k*0.5,
sky.PLANE.gunZ-iS,pl.p,pl.yw,pl.r)
o.oPosX,o.oPosY,o.oPosZ=pl.x+kl,pl.y+km,pl.z+kn
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=pl.p,pl.yw,pl.r
o.oMoveAngleYaw=o.oFaceAngleYaw
local gg=o.header.gfx
gg.pos.x,gg.pos.y,gg.pos.z=o.oPosX,o.oPosY,o.oPosZ
gg.angle.x,gg.angle.y,gg.angle.z=pl.p,pl.yw,pl.r
elseif o~=nil then
local vx,iT,vz=m.vel.x or 0,m.vel.y or 0,m.vel.z or 0
if bK~=0 then vx,iT,vz=0,0,0 end
local eG=-(m.faceAngle.x or 0)
o.oPosX,o.oPosY,o.oPosZ=hx+vx,hy+iT,hz+vz
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=eG,m.faceAngle.y or 0,m.faceAngle.z or 0
o.oMoveAngleYaw=o.oFaceAngleYaw
local e0=o.header.gfx
e0.pos.x,e0.pos.y,e0.pos.z=o.oPosX,o.oPosY,o.oPosZ
e0.angle.x,e0.angle.y,e0.angle.z=eG,o.oFaceAngleYaw,o.oFaceAngleRoll
end
end
end
end
end
for fF in pairs(S.rifles)do
if not wanted[fF]then b0(fF)end
end
end
function sky.muzzle(m)
local iU,ny,iV=aa(m.faceAngle.x or 0,m.faceAngle.y or 0)
local ek=S.rifles[m.playerIndex or 0]
local row=bE()
if ek~=nil and ek.o~=nil and row~=nil then
local k=shooter().MODEL_SCALE*shooter().hold_of("rifle").k
local o=ek.o
local gu=S.planes[m.playerIndex or 0]
if gu~=nil then
local ko,kp,kq=sky.plane_point(0,row.muzzleY*k,row.muzzleZ*k,gu.p,gu.yw,gu.r)
return o.oPosX+ko,o.oPosY+kp,o.oPosZ+kq
end
return o.oPosX+iU*row.muzzleZ*k,o.oPosY+ny*row.muzzleZ*k+row.muzzleY*k,
o.oPosZ+iV*row.muzzleZ*k
end
return m.pos.x+iU*90,m.pos.y+sky.BODY_UP+ny*90,m.pos.z+iV*90
end
local function aT(o)
local x,y,z=sky.pose_of(o.playerIndex or 0)
return x,y-sky.BODY_UP,z
end
sky.PLANE={
prop=60.5,
tipX=60,tipY=-3,tipZ=4,
gunY=-24,gunZ=10,
gear=36,
spin=0x2600,
spinFast=0x1400,
}
for _,key in ipairs({"prop","tipX","tipY","tipZ","gunY","gunZ","gear"})do
sky.PLANE[key]=sky.PLANE[key]*ae
end
local function aY(token)
if token==nil or ae==1 then return token end
local sc=token.header~=nil and token.header.gfx~=nil and token.header.gfx.scale or nil
if sc~=nil and sc.x~=ae then G.optional("obj_scale",nil,token,ae)end
return token
end
sky.at_size=aY
sky.PAINT_OF_SIDE={red="red",blue="blue",green="green",yellow="yellow"}
sky.PAINTS={"red","blue","green","yellow","purple","silver"}
local bL={}
local function bM(key)
local id=bL[key]
if id~=nil then return id end
if not G.optional("mod_file_exists",false,"actors/"..key..".bin")then return nil end
local got=G.optional("smlua_model_util_get_id",nil,key)
if type(got)~="number"or got==E_MODEL_ERROR_MODEL then return nil end
bL[key]=got
return got
end
function sky.plane_model(gv)
return bM("of_plane_"..(gv or"silver").."_geo")
end
function sky.plane_model_prop()return bM("of_plane_prop_geo")end
function sky.plane_model_parked()return bM("of_plane_parked_geo")end
function sky.forget_models()bL={}end
function sky.paint_of(fG)
if teams().in_play()then
local fH=sky.PAINT_OF_SIDE[teams().of(fG)or""]
if fH~=nil then return fH end
end
local m=gMarioStates[fG]
local t=m~=nil and m.character~=nil and m.character.type or nil
if t==(_G.CT_LUIGI or-1)then return"green"end
if t==(_G.CT_TOAD or-1)then return"blue"end
if t==(_G.CT_WARIO or-1)then return"yellow"end
if t==(_G.CT_WALUIGI or-1)then return"purple"end
return"red"
end
function sky.plane_point(hA,hB,hC,eH,yaw,fI)
local sx,gw=math.sin(aR(eH)),math.cos(aR(eH))
local sy,fJ=math.sin(aR(yaw)),math.cos(aR(yaw))
local sz,fK=math.sin(aR(fI)),math.cos(aR(fI))
local kr=hA*(fJ*fK+sx*sy*sz)+hB*(-fJ*sz+sx*sy*fK)+hC*(gw*sy)
local ks=hA*(gw*sz)+hB*(gw*fK)+hC*(-sx)
local kt=hA*(-sy*fK+sx*fJ*sz)+hB*(sy*sz+sx*fJ*fK)+hC*(gw*fJ)
return kr,ks,kt
end
local bN={}
function sky.draw_plane(name,gx,x,y,z,a7,yaw,cb,share)
a7,yaw,cb=sky.world_pose(a7,yaw,cb)
local id=sky.plane_model(gx)
local d3=id~=nil and sky.plane_model_prop()or nil
if id==nil then return nil end
local token=aY(gamemodes().show_token(name,id,{x=x,y=y,z=z}))
if token==nil then return nil end
gamemodes().pose_free(name)
token.oFaceAnglePitch,token.oFaceAngleYaw,token.oFaceAngleRoll=a7,yaw,cb
if token.oDrawingDistance~=nil then token.oDrawingDistance=20000 end
local g=token.header.gfx
g.pos.x,g.pos.y,g.pos.z=x,y,z
g.angle.x,g.angle.y,g.angle.z=a7,yaw,cb
if d3~=nil then
local spin=(bN[name]or 0)+sky.PLANE.spin+math.floor(sky.PLANE.spinFast*(share or 0))
spin=spin%0x10000
bN[name]=spin
local iW,iX,iY=sky.plane_point(0,0,sky.PLANE.prop,a7,yaw,cb)
local bO=aY(gamemodes().show_token(name.."P",d3,{x=x+iW,y=y+iX,z=z+iY}))
if bO~=nil then
gamemodes().pose_free(name.."P")
local r=aj(cb+spin)
bO.oFaceAnglePitch,bO.oFaceAngleYaw,bO.oFaceAngleRoll=a7,yaw,r
if bO.oDrawingDistance~=nil then bO.oDrawingDistance=20000 end
local pg=bO.header.gfx
pg.pos.x,pg.pos.y,pg.pos.z=x+iW,y+iX,z+iY
pg.angle.x,pg.angle.y,pg.angle.z=a7,yaw,r
end
end
return token
end
function sky.hide_plane(name)
gamemodes().hide_token(name)
gamemodes().hide_token(name.."P")
bN[name]=nil
end
local function aq(m,on)
if m==nil or m.marioObj==nil then return end
local dw=m.marioObj.header.gfx.node
if on then dw.flags=dw.flags|(GRAPH_RENDER_ACTIVE or 1)
else dw.flags=dw.flags&~(GRAPH_RENDER_ACTIVE or 1)end
end
sky.body_shown=aq
function sky.engine_of(hD,m)
local speed=hD==0 and S.speed or(m.forwardVel or sky.CRUISE)
local share=N((speed-sky.MIN)/(sky.BOOST-sky.MIN),0,1)
local a8=0.55
if has(m.actionArg,ag)then a8=1
elseif has(m.actionArg,ax)then a8=0.1 end
if has(m.actionArg,X)then share,a8=0.2,0.3 end
return share,a8
end
local bP={}
sky.poses=bP
function sky.roll_curve(t)
if t<=0 then return 0 end
if t>=1 then return 1 end
return 1-(1-t)^2.2
end
function sky.lead_of(hE)
local iZ=gNetworkPlayers[hE]
local hF=iZ~=nil and tonumber(iZ.ping)or 0
return N(math.floor((hF or 0)/2/(1000/30)+0.5),0,sky.NET.leadMost)
end
local function dA(d4,now)
local k=N(now-(d4.baseT or now),0,sky.NET.extrapMost)
local x,y,z,bw,yaw=d4.bx,d4.by,d4.bz,d4.bp,d4.byw
if d4.falling then
local ku,vy,kv=d4.vx,d4.vy,d4.vz
for _=1,k do
x,y,z=x+ku,y+vy,z+kv
vy=math.max(vy-sky.DOWN_GRAVITY,-sky.DOWN_TERMINAL)
end
return x,y,z,bw,yaw
end
local speed=d4.speed or 0
if speed<=0 then return x,y,z,bw,yaw end
for i=1,k do
yaw=yaw+(d4.yawVel or 0)
bw=N(bw+(d4.pitchVel or 0),-sky.PITCH_MAX,sky.PITCH_MAX)
local kw,kx,ky=aa(bw,yaw)
x,y,z=x+kw*speed,y+kx*speed,z+ky*speed
if d4.rollAt~=nil then
local t=(d4.baseT+i-d4.rollAt)/sky.ROLL_FRAMES
if t>0 and t<1 then
local kz,kA,kB=bY(yaw)
local el=math.sin(t*math.pi)*sky.ROLL_JINK*(d4.rollDir or 1)
x,y,z=x+kz*el,y+kA*el,z+kB*el
end
end
end
return x,y,z,bw,yaw
end
local function d5(m)
local t=m.actionTimer or 0
return math.floor(-0x1800-math.min(t*0x180,0x2000)),m.faceAngle.y or 0,
aj((m.faceAngle.z or 0)+t*0x1300)
end
local function d6(hG)
local t=(J()+(hG or 0)*11)*0.11
return math.floor(math.sin(t)*0x100)
end
function sky.pose_frame(bQ,m,up,kind)
local now=J()
local ad=bP[bQ]
if ad==nil or ad.kind~=kind then
ad={kind=kind,bank=0,ex=0,ey=0,ez=0,ep=0,eyw=0}
bP[bQ]=ad
end
local arg=m.actionArg or 0
local fa=m.faceAngle
if bQ~=0 and ad.at==now and ad.act==m.action then return ad end
if bQ==0 then
ad.x,ad.y,ad.z=m.pos.x,m.pos.y+up,m.pos.z
if kind=="down"then
ad.p,ad.yw,ad.r=d5(m)
else
ad.p,ad.yw,ad.r=-(fa.x or 0)+d6(bQ),fa.y or 0,fa.z or 0
end
ad.at,ad.act=now,m.action
return ad
end
local dB=ad.baseT==nil or ad.act~=m.action
local e1=dB or m.pos.x~=ad.sx or m.pos.y~=ad.sy or m.pos.z~=ad.sz
or fa.y~=ad.syw or fa.x~=ad.sp or arg~=ad.sarg
local d=sky.NET.errDecay
if e1 then
local ox,oy,oz,op,eI
if not dB then
ox,oy,oz,op,eI=dA(ad,now)
ox,oy,oz=ox+ad.ex*d,oy+ad.ey*d,oz+ad.ez*d
op,eI=op+ad.ep*d,eI+ad.eyw*d
end
ad.sx,ad.sy,ad.sz,ad.syw,ad.sp,ad.sarg=m.pos.x,m.pos.y,m.pos.z,fa.y,fa.x,arg
ad.bx,ad.by,ad.bz=m.pos.x,m.pos.y+up,m.pos.z
ad.bp,ad.byw=fa.x or 0,fa.y or 0
ad.speed=kind=="down"and 0 or(m.forwardVel or 0)
ad.yawVel=m.angleVel~=nil and(m.angleVel.y or 0)or 0
ad.pitchVel=m.angleVel~=nil and(m.angleVel.x or 0)or 0
ad.falling=kind=="down"
ad.vx,ad.vy,ad.vz=m.vel.x or 0,m.vel.y or 0,m.vel.z or 0
ad.baseT=now-sky.lead_of(bQ)
local db=has(arg,az)and kind~="down"
if db and not ad.rollWas then
ad.rollAt=ad.baseT
ad.rollDir=has(arg,aw)and-1 or 1
end
ad.rollWas=db
ad.act=m.action
ad.ex,ad.ey,ad.ez,ad.ep,ad.eyw=0,0,0,0,0
if not dB then
local kC,kD,kE,i_,i0=dA(ad,now)
local hH,hI,hJ=ox-kC,oy-kD,oz-kE
if hH*hH+hI*hI+hJ*hJ<=sky.NET.snap*sky.NET.snap then
ad.ex,ad.ey,ad.ez=hH,hI,hJ
ad.ep,ad.eyw=op-i_,aj(eI-i0)
end
end
else
ad.ex,ad.ey,ad.ez=ad.ex*d,ad.ey*d,ad.ez*d
ad.ep,ad.eyw=ad.ep*d,ad.eyw*d
end
local x,y,z,gy,yaw=dA(ad,now)
ad.x,ad.y,ad.z=x+ad.ex,y+ad.ey,z+ad.ez
if kind=="down"then
ad.p,ad.yw,ad.r=d5(m)
else
ad.p=math.floor(-(gy+ad.ep))+d6(bQ)
ad.yw=aj(yaw+ad.eyw)
local want=N(-(ad.yawVel or 0)*sky.BANK_K,-sky.BANK_MAX,sky.BANK_MAX)
ad.bank=ad.bank+(want-ad.bank)*sky.NET.bankEase
local r=ad.bank
if ad.rollAt~=nil then
local t=(now-ad.rollAt)/sky.ROLL_FRAMES
if t>=1 then ad.rollAt=nil
elseif t>0 then r=r+(ad.rollDir or 1)*sky.roll_curve(t)*0x10000 end
end
ad.r=aj(r)
end
local g=m.marioObj~=nil and m.marioObj.header.gfx or nil
if g~=nil then g.pos.x,g.pos.y,g.pos.z=ad.x,ad.y-up,ad.z end
ad.at=now
return ad
end
function sky.pose_of(fL)
local m=gMarioStates[fL]
local gz=bP[fL]
if gz~=nil and gz.at~=nil and J()-gz.at<=1 and m~=nil and gz.act==m.action then
return gz.x,gz.y,gz.z,-(gz.p or 0),gz.yw or 0
end
if m==nil then return 0,0,0,0,0 end
return m.pos.x,m.pos.y+sky.BODY_UP,m.pos.z,m.faceAngle.x or 0,m.faceAngle.y or 0
end
function sky.geometry_allowed(m)
if m==nil or m.playerIndex==0 then return nil end
local a=m.action
if a~=nil and(a==ap or a==T or(sky.ACT_SKY_FREE~=nil and a==sky.ACT_SKY_FREE))then
return false
end
return nil
end
function sky.planes_frame()
S.planes=S.planes or{}
local eo={}
for _,entry in ipairs(G.connected_players())do
local aO=entry.localIndex
local m=gMarioStates[aO]
local cr=m~=nil and ai(m)and not has(m.actionArg,ab)
local inside=m~=nil and G.optional("is_player_active",0,m)~=0
if inside and m.marioObj~=nil and(P(m)or cr)then
local hK=sky.pose_frame(aO,m,sky.BODY_UP,cr and"down"or"fly")
local x,y,z=hK.x,hK.y,hK.z
local gA,yaw,hL=hK.p,hK.yw,hK.r
local share,ep=sky.engine_of(aO,m)
local b1=aO==0 and S.scopeAt~=nil
local token=nil
if not b1 then
token=sky.draw_plane("skyPlane"..aO,sky.paint_of(aO),x,y,z,gA,yaw,hL,
cr and 0 or share)
else
sky.hide_plane("skyPlane"..aO)
end
if token~=nil or b1 then
aq(m,false)
S.planeHid[aO]=true
eo[aO]=true
S.planes[aO]=hK
end
if not cr and engine()~=nil then engine().feed("plane",aO,share,ep,x,y,z)end
end
end
for eq in pairs(S.planes)do
if not eo[eq]then
S.planes[eq]=nil
sky.hide_plane("skyPlane"..eq)
end
end
for er in pairs(S.planeHid)do
if not eo[er]then
local m=gMarioStates[er]
if not(ai(m)and has(m.actionArg,ab))then aq(m,true)end
S.planeHid[er]=nil
end
end
end
function sky.planes_clear()
for hM in pairs(S.planes or{})do sky.hide_plane("skyPlane"..hM)end
for hN in pairs(S.planeHid or{})do aq(gMarioStates[hN],true)end
S.planes,S.planeHid={},{}
end
function sky.trace(hO,hP,hQ,dx,dy,dz,dC)
dC=dC or sky.REACH
local A=sky.AIM
local best,aF,bR=nil,nil,false
for _,entry in ipairs(G.connected_players())do
local dD=entry.localIndex
local o=gMarioStates[dD]
if aL(dD)and(o.invincTimer or 0)<=0 then
local kF,py,kG,pp,i1=sky.pose_of(dD)
local kH,kI,kJ=aa(pp,i1)
local fM=has(o.actionArg,az)and A.rollShrink or 1
local hR=(S.lock==dD and S.locked)and A.lockCone or A.cone
for _,sp in ipairs(sky.SPHERES)do
local kK,kL,kM=kF+kH*sp.at,py+kI*sp.at,kG+kJ*sp.at
local wx,wy,wz=kK-hO,kL-hP,kM-hQ
local a9=wx*dx+wy*dy+wz*dz
if a9>0 and a9<=dC then
local gB=wx*wx+wy*wy+wz*wz-a9*a9
local d7=0
if not sp.head then d7=N(a9*hR,A.least,A.most)end
local r=sp.r*fM+d7
if gB<=r*r then
if aF==nil or a9<aF-1 then
best,aF,bR=entry,a9,sp.head==true
elseif best==entry and sp.head then
bR=true
end
end
end
end
end
end
if best==nil then return nil end
local wall=G.optional("collision_find_surface_on_ray",nil,
hO,hP,hQ,dx*aF,dy*aF,dz*aF)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
local i2,i3,i4=wall.hitPos.x-hO,wall.hitPos.y-hP,wall.hitPos.z-hQ
if math.sqrt(i2*i2+i3*i3+i4*i4)<aF-1 then return nil end
end
return best,aF,bR
end
function sky.aim_ray(m)
local dE,yaw=m.faceAngle.x or 0,m.faceAngle.y or 0
if m.playerIndex==0 and S.curYaw~=nil and(P(m)or(sky.free_flying~=nil and sky.free_flying(m)and sky.free~=nil
and sky.free.flight~=nil))then
dE=N(dE+(S.curPitch or 0),-0x3800,0x3800)
yaw=aj(yaw+S.curYaw)
end
local i5,i6,i7=aa(dE,yaw)
local hS=m.pos.x+i5*sky.AIM_AHEAD
local hT=m.pos.y+sky.BODY_UP+i6*sky.AIM_AHEAD
local hU=m.pos.z+i7*sky.AIM_AHEAD
local eJ=gLakituState~=nil and gLakituState.pos or nil
local gC,gD,gE=m.pos.x,m.pos.y+sky.BODY_UP,m.pos.z
if eJ~=nil then gC,gD,gE=eJ.x,eJ.y,eJ.z end
local dx,dy,dz=hS-gC,hT-gD,hU-gE
local eK=math.sqrt(dx*dx+dy*dy+dz*dz)
if eK<1 then return gC,gD,gE,i5,i6,i7,hS,hT,hU end
return gC,gD,gE,dx/eK,dy/eK,dz/eK,hS,hT,hU
end
function sky.lock_frame(m)
local A=sky.AIM
if m==nil or not P(m)or has(m.actionArg,X)then
S.lock,S.locked,S.lockN,S.friction=nil,false,0,false
return nil
end
local hV,hW,hX,dx,dy,dz=sky.aim_ray(m)
local best,dc,aZ=nil,A.lockIn,nil
for _,entry in ipairs(G.connected_players())do
local cM=entry.localIndex
local o=gMarioStates[cM]
if aL(cM)and(o.invincTimer or 0)<=0 then
local kN,py,kO=sky.pose_of(cM)
local hY,hZ,h_=kN-hV,py-hW,kO-hX
local fN=math.sqrt(hY*hY+hZ*hZ+h_*h_)
if fN>1 and fN<=sky.REACH then
local fO=(hY*dx+hZ*dy+h_*dz)/fN
if cM==S.lock then aZ=fO end
if fO>=dc then best,dc=cM,fO end
end
end
end
local now=J()
if S.locked then
local es=aZ==nil or aZ<A.lockOut
if not es and(now+(S.lock or 0))%A.lockRay==0 then
local kP,py,kQ=sky.pose_of(S.lock)
local gY=G.optional("collision_find_surface_on_ray",nil,hV,hW,hX,kP-hV,py-hW,kQ-hX)
es=gY~=nil and gY.surface~=nil
end
if es then S.lock,S.locked,S.lockN=nil,false,0 end
end
if not S.locked then
if best~=nil and best==S.lock then
S.lockN=(S.lockN or 0)+1
else
S.lock,S.lockN=best,best~=nil and 1 or 0
end
if S.lock~=nil and S.lockN>=A.lockFrames then
S.locked=true
gamemodes().round_sound(SOUND_MENU_CHANGE_SELECT or SOUND_MENU_CLICK_FILE_SELECT)
end
end
local h0=S.locked and aZ~=nil and aZ>=A.lockIn
local gF=G.asks(input(),"device")and input().device()=="mouse"and sky.mouse_aim_on()
S.friction=h0 and not gF and S.aimYaw==nil
return S.locked and S.lock or nil
end
function sky.fire(m)
if m==nil or not P(m)then return false end
local now=J()
if now<S.boltAt then return false end
S.boltAt=now+sky.BOLT
m.invincTimer=0
local fP,fQ,fR,dx,dy,dz=sky.aim_ray(m)
local cN,gG,dF=sky.trace(fP,fQ,fR,dx,dy,dz)
if cN==nil and dg(fP,fQ,fR,dx,dy,dz,sky.REACH)then S.mark={at=now,kind="kill"}end
local b2=gG or sky.REACH
if cN==nil then
local wall=G.optional("collision_find_surface_on_ray",nil,
fP,fQ,fR,dx*sky.REACH,dy*sky.REACH,dz*sky.REACH)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
local i8,i9,ja=wall.hitPos.x-fP,wall.hitPos.y-fQ,wall.hitPos.z-fR
b2=math.sqrt(i8*i8+i9*i9+ja*ja)
end
end
local kR,kS,qz=sky.muzzle(m)
local kT,kU,kV=fP+dx*b2,fQ+dy*b2,fR+dz*b2
if G.asks(bW(),"show_a_shot")then
local w=ak()~=nil and ak().INDEX~=nil and ak().INDEX.sniper or nil
bW().show_a_shot(kR,kS,qz,kT,kU,kV,w~=nil and{w=w,n=1}or nil)
end
if G.asks(ak(),"play")and gamemodes().hears_round()then ak().play("sniper")end
if G.asks(ak(),"fx_shot")then ak().fx_shot(0,"rifle")end
S.kick=1
if cN~=nil then
S.mark={at=now,kind=dF and"head"or"body"}
if dF and G.asks(ak(),"headshot_sound")then ak().headshot_sound()end
local kW,kX,kY=sky.pose_of(cN.localIndex)
G.send_to_player(cN.localIndex,bh({ofp=sky.PACKET_SHOT,
k=network_global_index_from_local(0),v=cN.np.globalIndex,
h=dF and 1 or 0,d=math.floor(b2),t=av(),
x=math.floor(kW),y=math.floor(kX),z=math.floor(kY)}))
end
return true,cN,dF
end
function sky.remember_place(m)
local bp=S.ring
if bp==nil then
bp={at=0}
for i=1,sky.SANITY.keep do bp[i]={x=0,y=0,z=0,set=false}end
S.ring=bp
end
bp.at=bp.at%sky.SANITY.keep+1
local e=bp[bp.at]
e.x,e.y,e.z,e.set=m.pos.x,m.pos.y+sky.BODY_UP,m.pos.z,true
end
function sky.was_near(x,y,z)
local fS=S.ring
if fS==nil then return true end
local r2=sky.SANITY.reach*sky.SANITY.reach
local any=false
for i=1,sky.SANITY.keep do
local e=fS[i]
if e.set then
any=true
if(e.x-x)^2+(e.y-y)^2+(e.z-z)^2<=r2 then return true end
end
end
return not any
end
function sky.hear_shot(data)
local me=gNetworkPlayers[0]
if me==nil or data.v~=me.globalIndex then return false end
if not dY()then return false end
if not G.can_play(0)or aV()then return false end
local m=gMarioStates[0]
if not P(m)or has(m.actionArg,X)then return false end
if(m.invincTimer or 0)>0 then return false end
local a_=G.local_from_global(data.k)
if a_==nil or a_==0 then return false end
if type(data.t)=="number"and data.t<S.lifeAt then return false end
if teams().in_play()and teams().same(0,a_)then return false end
local k=gMarioStates[a_]
if k~=nil and k.pos~=nil then
local kZ=(k.pos.x-m.pos.x)^2+(k.pos.y-m.pos.y)^2+(k.pos.z-m.pos.z)^2
if kZ>(sky.REACH+3000)^2 then return false end
end
if type(data.x)=="number"and not sky.was_near(data.x,data.y,data.z)then
sky.refusedFar=(sky.refusedFar or 0)+1
G.optional("log_to_console",nil,"skyshot refused: far")
return false
end
sky.go_down(m,a_)
G.send_to_player(a_,bh({ofp=sky.PACKET_DOWN,
k=data.k,v=data.v,h=data.h,d=data.d}))
return true
end
function sky.hear_down(data)
local me=gNetworkPlayers[0]
if me==nil or data.k~=me.globalIndex then return false end
if not dY()then return false end
S.mark={at=J(),kind="kill",head=data.h==1}
if data.h==1 and G.asks(H(),"banner")then
H().banner("medal",bX("HEADSHOT"),nil,{tone="good"})
end
if type(data.d)=="number"and data.d>S.longest then S.longest=data.d end
if rule()~="lastace"then G.publish_row(0,"ofScore",aA(0)+1)end
if G.asks(shooter(),"paid")then shooter().paid(data.v,false,"rifle")end
return true
end
aU(sky.PACKET_SHOT,{round=true,
fields={k="gi",v="gi",h="int",d="int",t="int?",x="int?",y="int?",z="int?"}},
sky.hear_shot)
aU(sky.PACKET_DOWN,{round=true,
fields={k="gi",v="gi",h="int",d="int?"}},sky.hear_down)
local function bq(v,x,y,z)v.x,v.y,v.z=x,y,z end
local function aH(on)
if on==S.lens then return end
S.lens=on
if G.asks(ci(),"lens_fov")then ci().lens_fov(on,sky.SCOPE_FOV)end
end
sky.lens=aH
local function gH(v)
return(v+0x8000)%0x10000-0x8000
end
function sky.chase(c,jb,by,jc,cs,yaw,speed)
local C=sky.CAM
local want=C.back+math.max(0,(speed or sky.CRUISE)-sky.CRUISE)*C.boostBack
cs=N(cs or 0,-sky.PITCH_MAX,sky.PITCH_MAX)
if c.yaw==nil then
c.yaw,c.pitch,c.back=yaw,cs,want
else
c.yaw=c.yaw+gH(yaw-c.yaw)*C.ease
c.pitch=c.pitch+(cs-c.pitch)*C.ease
c.back=c.back+(want-c.back)*C.distEase
end
local dx,dy,dz=aa(c.pitch,c.yaw)
local jd,je,jf=aa(c.pitch+0x4000,c.yaw)
local k_,py,k0=jb-dx*c.back+jd*C.up,by-dy*c.back+je*C.up,jc-dz*c.back+jf*C.up
local k1=jb+dx*C.ahead+jd*C.aheadUp
local k2=by+dy*C.ahead+je*C.aheadUp
local k3=jc+dz*C.ahead+jf*C.aheadUp
return k_,py,k0,k1,k2,k3
end
sky.CAM.outEase,sky.CAM.margin=0.15,40
function sky.clear_eye(c,gI,by,gJ,jg,py,jh)
local dx,dy,dz=jg-gI,py-by,jh-gJ
local gZ=math.sqrt(dx*dx+dy*dy+dz*dz)
if gZ<1 then return jg,py,jh end
local share=1
local dd=G.optional("collision_find_surface_on_ray",nil,gI,by,gJ,dx,dy,dz)
if dd~=nil and dd.surface~=nil and dd.hitPos~=nil then
local ji,jj,jk=dd.hitPos.x-gI,dd.hitPos.y-by,dd.hitPos.z-gJ
share=N((math.sqrt(ji*ji+jj*jj+jk*jk)-sky.CAM.margin)/gZ,0.1,1)
end
local b3=c.arm or 1
if share<b3 then b3=share else b3=b3+(share-b3)*sky.CAM.outEase end
c.arm=b3
return gI+dx*b3,by+dy*b3,gJ+dz*b3
end
function sky.frame_roll(k4,py,k5,k6,k7,k8)
local f=sky.frame()
if f==nil or a1()==nil then return 0 end
return a1().roll_for_up(k4,py,k5,k6,k7,k8,0,f.cos,f.sin)
end
local function ba(m,e2,py,e3,e4,fT,e5,fU)
local L=gLakituState
if L==nil then return false end
bq(L.pos,e2,py,e3)
bq(L.curPos,e2,py,e3)
bq(L.goalPos,e2,py,e3)
bq(L.focus,e4,fT,e5)
bq(L.curFocus,e4,fT,e5)
bq(L.goalFocus,e4,fT,e5)
L.yaw=aj(math.atan(e2-e4,e3-e5)*0x8000/math.pi)
local fV=sky.frame_roll(e2,py,e3,e4,fT,e5)
if fU~=nil or fV~=0 then L.roll=aj((L.roll or 0)+fV+(fU or 0)*sky.CAM.roll)end
local eM=m.area~=nil and m.area.camera or nil
if eM~=nil then
bq(eM.pos,e2,py,e3)
bq(eM.focus,e4,fT,e5)
eM.yaw=L.yaw
end
return true
end
sky.put_camera=ba
function sky.camera_frame()
local m=gMarioStates[0]
if G.asks(cv(),"active")and cv().active()then
aH(false)
S.cam=nil
return false
end
if m==nil or not running()or not sky.in_room(0)then
aH(false)
S.cam=nil
return false
end
if not P(m)and not ai(m)then
aH(false)
S.cam=nil
return false
end
if ai(m)and has(m.actionArg,ab)and aV()then
aH(false)
S.cam=nil
return false
end
if G.asks(cu(),"is_active")and cu().is_active()then
aH(false)
return false
end
local nx,jl,nz=aa(m.faceAngle.x or 0,m.faceAngle.y or 0)
local e6,by,e7=m.pos.x,m.pos.y+sky.BODY_UP,m.pos.z
local c=S.cam
if c==nil then
c={}
S.cam=c
end
local px,py,pz,fx,fy,fz
local jm,jn,jo=sky.vec(0,1,0)
if P(m)and S.scopeAt~=nil then
aH(true)
px,py,pz=e6+nx*40+jm*40,by+jn*40+jl*40,e7+nz*40+jo*40
fx,fy,fz=px+nx*3000,py+jl*3000,pz+nz*3000
c.yaw=nil
elseif ai(m)then
aH(false)
local d=S.down
if d~=nil and d.killer~=nil and gMarioStates[d.killer]~=nil then
fx,fy,fz=sky.pose_of(d.killer)
else
fx,fy,fz=e6,by,e7
end
if c.px==nil then
local k9=sky.CAM.up
c.px,c.py,c.pz=e6-nx*sky.CAM.back+jm*k9,by+jn*k9,e7-nz*sky.CAM.back+jo*k9
c.fx,c.fy,c.fz=e6,by,e7
end
px,py,pz=c.px,c.py,c.pz
local e=0.35
fx,fy,fz=c.fx+(fx-c.fx)*e,c.fy+(fy-c.fy)*e,c.fz+(fz-c.fz)*e
else
aH(false)
local eN,yaw=m.faceAngle.x or 0,m.faceAngle.y or 0
if S.aimYaw~=nil then eN,yaw=S.aimPitch,S.aimYaw end
px,py,pz,fx,fy,fz=sky.chase(c,e6,by,e7,eN,yaw,S.speed)
px,py,pz=sky.clear_eye(c,e6,by,e7,px,py,pz)
end
c.px,c.py,c.pz,c.fx,c.fy,c.fz=px,py,pz,fx,fy,fz
local h1=S.kick*70
S.kick=S.kick*0.72
if S.kick<0.02 then S.kick=0 end
local h2=(P(m)and S.scopeAt==nil)and(S.turnBank or 0)or nil
return ba(m,px,py,pz,fx,fy+h1,fz,h2)
end
local bS={x=0,y=0,z=0}
local bx={x=0,y=0,z=0}
local al={}
local function project(x,y,z)
if not G.asks(G,"world_screen")then return nil end
bx.x,bx.y,bx.z=x,y,z
if not G.world_screen(bx,bS)then return nil end
return bS.x,bS.y
end
local function cc(h3)
if teams().in_play()then
local et=teams().of(h3)
if et~=nil and H().C[et]~=nil then return et end
end
return"red"
end
local function cO()
local now=J()
local cP=gLakituState~=nil and gLakituState.pos or nil
for _,entry in ipairs(G.connected_players())do
local cd=entry.localIndex
local m=gMarioStates[cd]
local t=S.trails[cd]
if P(m)and not has(m.actionArg,X)then
if t==nil then t={pts={},seen=true,at=0};S.trails[cd]=t end
local ce=S.planes[cd]
if ce~=nil then
local P_=sky.PLANE
local la,lb,lc=sky.plane_point(P_.tipX,P_.tipY,P_.tipZ,ce.p,ce.yw,ce.r)
local ld,by,le=sky.plane_point(-P_.tipX,P_.tipY,P_.tipZ,ce.p,ce.yw,ce.r)
local most=sky.TRAIL_LEN+(has(m.actionArg,ag)and 6 or 0)
local pt
if now%2==0 or#t.pts==0 then
pt=#t.pts>=most and table.remove(t.pts)or{}
table.insert(t.pts,1,pt)
else
pt=t.pts[1]
end
pt.lx,pt.ly,pt.lz=ce.x+la,ce.y+lb,ce.z+lc
pt.rx,pt.ry,pt.rz=ce.x+ld,ce.y+by,ce.z+le
pt.boost=has(m.actionArg,ag)
while#t.pts>most do table.remove(t.pts)end
elseif now%2==0 then
local jp,py,jq=aT(m)
local jr,js,rz=bY(m.faceAngle.y or 0)
local jt,ju,jv=sky.vec(0,1,0)
local bank=aR(m.faceAngle.z or 0)
local fW=sky.PLANE.tipX
local cf=math.sin(bank)*fW
local cg=math.cos(bank)*fW
local most=sky.TRAIL_LEN+(has(m.actionArg,ag)and 6 or 0)
local d8=#t.pts>=most and table.remove(t.pts)or{}
local my=py+sky.BODY_UP
d8.lx,d8.ly,d8.lz=jp-jr*cg+jt*cf,my-js*cg+ju*cf,jq-rz*cg+jv*cf
d8.rx,d8.ry,d8.rz=jp+jr*cg-jt*cf,my+js*cg-ju*cf,jq+rz*cg-jv*cf
d8.boost=has(m.actionArg,ag)
table.insert(t.pts,1,d8)
while#t.pts>most do table.remove(t.pts)end
end
if cP~=nil and(now+cd)%6==0 then
local lf,py,lg=aT(m)
local g_=G.optional("collision_find_surface_on_ray",nil,
cP.x,cP.y,cP.z,lf-cP.x,py+sky.BODY_UP-cP.y,lg-cP.z)
t.seen=g_==nil or g_.surface==nil
end
elseif t~=nil then
if now%2==0 then table.remove(t.pts)end
if#t.pts==0 then S.trails[cd]=nil end
end
end
end
sky.TRAILS_MOST=8
local function bg(a,b)return a.d<b.d end
local eu,cQ={},{}
local function c5()
local me=gMarioStates[0]
if me==nil then return end
local near=eu
for i=#near,1,-1 do near[i]=nil end
for cR,t in pairs(S.trails)do
local m=gMarioStates[cR]
if m~=nil and m.pos~=nil and t.seen and not(cR==0 and S.scopeAt~=nil)then
local d=(m.pos.x-me.pos.x)^2+(m.pos.y-me.pos.y)^2+(m.pos.z-me.pos.z)^2
if d<sky.TRAIL_FAR^2 then
local row=cQ[cR]or{}
cQ[cR]=row
row.seat,row.t,row.d=cR,t,d
near[#near+1]=row
end
end
end
table.sort(near,bg)
if#near==0 then return end
local gK,h4,h5,h6,h7,h8=G.view_axis()
al.ex,al.ey,al.ez,al.fx,al.fy,al.fz=gK,h4,h5,h6,h7,h8
local fX=G.project_seen
local d9=G.stroke_screen
local pass=(sky.trailPass or 0)+1
sky.trailPass=pass
local h9=gK~=nil
for at=1,math.min(#near,sky.TRAILS_MOST)do
local t=near[at].t
local n=#t.pts
for i=1,n do
local q=t.pts[i]
if q.seenPass~=pass then
q.seenPass=pass
q.lsx,q.lsy=fX(nil,q.lx,q.ly,q.lz)
q.rsx,q.rsy=fX(nil,q.rx,q.ry,q.rz)
if h9 then
q.ld=(q.lx-gK)*h6+(q.ly-h4)*h7+(q.lz-h5)*h8
q.rd=(q.rx-gK)*h6+(q.ry-h4)*h7+(q.rz-h5)*h8
end
end
end
for i=1,n-1 do
local a,b=t.pts[i],t.pts[i+1]
local ia=1-(i-1)/n
local eO=(b.boost and 170 or 110)*ia
d9(al,a.ld,b.ld,a.lsx,a.lsy,b.lsx,b.lsy,2,245,248,255,eO)
d9(al,a.rd,b.rd,a.rsx,a.rsy,b.rsx,b.rsy,2,245,248,255,eO)
end
end
end
function sky.draw_cursor(x,y,hot,share,r)
local hud=H()
if hud==nil or x==nil then return false end
r=r or 16
local c=hot and"bad"or"ink"
hud.arc(x,y,r+1,1,4,"outline",150,28)
hud.arc(x,y,r,1,2,c,220,28)
hud.rect(x-2,y-2,4,4,"outline",160)
hud.rect(x-1,y-1,2,2,c,255)
for _,t in ipairs({{1,0},{-1,0},{0,1},{0,-1}})do
hud.line(x+t[1]*(r+4),y+t[2]*(r+4),x+t[1]*(r+11),y+t[2]*(r+11),2,c,220)
end
if share~=nil and share<1 then
hud.arc(x,y,r+7,math.max(0,share),3,"accent",230,32)
end
return true
end
function sky.draw_cursor_at(lh,li,lj,hot,share,r)
local x,y=project(lh,li,lj)
if x==nil then return false end
return sky.draw_cursor(x,y,hot,share,r)
end
function sky.draw_hit_cue(x,y,fY,kind)
local hud=H()
if hud==nil or x==nil or fY==nil or fY>14 then return false end
local a=math.floor(255*(1-fY/14))
local c=kind=="enemy"and"accent"or"bad"
for _,t in ipairs({{1,1},{-1,1},{1,-1},{-1,-1}})do
hud.line(x+t[1]*7,y+t[2]*7,x+t[1]*15,y+t[2]*15,2,c,a)
end
return true
end
local function cS(m,jw,jx)
local hud=H()
local _,_,_,dx,dy,dz,ll,lm,ln=sky.aim_ray(m)
local x,y=project(ll,lm,ln)
if x==nil then x,y=jw/2,jx/2 end
if S.scopeAt~=nil then x,y=jw/2,jx/2 end
local fZ=gLakituState.pos
local cT=sky.trace(fZ.x,fZ.y,fZ.z,dx,dy,dz)~=nil
local now=J()
local ib=now<S.boltAt
local c=cT and"bad"or"ink"
local r=16
sky.draw_cursor(x,y,cT,ib and 1-(S.boltAt-now)/sky.BOLT or nil,r)
if S.scopeAt==nil then
local j_=S.planes[0]
local lp,lq,lr=aa(m.faceAngle.x or 0,m.faceAngle.y or 0)
local ic,by,ie=m.pos.x,m.pos.y+sky.BODY_UP,m.pos.z
if j_~=nil then ic,by,ie=j_.x,j_.y,j_.z end
local near=sky.AIM.near
local qx,qy=project(ic+lp*near,by+lq*near,ie+lr*near)
if qx~=nil then
hud.rect(qx-4,qy-4,8,8,"outline",170)
hud.rect(qx-2.5,qy-2.5,5,5,c,235)
end
if S.aimYaw~=nil then
local jy,jz,jA=aa(S.aimPitch,S.aimYaw)
local f_=sky.AIM_AHEAD
local mx,jB=project(ic+jy*f_,by+jz*f_,ie+jA*f_)
if mx~=nil then
hud.arc(mx,jB,11,1,4,"outline",140,24)
hud.arc(mx,jB,10,1,2,"ink",210,24)
end
end
end
local gL=46
local share=N(S.boost/sky.BOOST_FULL,0,1)
hud.rect(x-gL/2-1,y+r+16,gL+2,5,"outline",150)
hud.rect(x-gL/2,y+r+17,gL*share,3,has(m.actionArg,ag)and"warn"or"info",230)
end
local function cU(lt,lu,m)
local mark=S.mark
if mark==nil then return end
local hud=H()
local f0=mark.kind=="kill"and 18 or 12
local eP=J()-mark.at
if eP<0 or eP>=f0 then return end
local _,_,_,_,_,_,lv,lw,lA=sky.aim_ray(m)
local e8,f1=project(lv,lw,lA)
if e8==nil or S.scopeAt~=nil then e8,f1=lt/2,lu/2 end
local dG=1-eP/f0
local g0=1+0.35*(1-math.min(1,eP/5))
local kind=mark.kind
local c=kind=="kill"and"bad"or(kind=="head"and"target"or"ink")
local size,bz=(kind=="kill"and 13 or 9)*g0,9*g0
for _,t in ipairs({{1,1},{1,-1},{-1,1},{-1,-1}})do
local x1,y1=e8+t[1]*bz,f1+t[2]*bz
local x2,y2=e8+t[1]*(bz+size),f1+t[2]*(bz+size)
hud.line(x1+1,y1+1,x2+1,y2+1,3,"outline",160*dG)
hud.line(x1,y1,x2,y2,kind=="kill"and 3 or 2,c,255*dG)
end
if kind=="head"or mark.head then
hud.diamond(e8,f1-bz-size-8,7,"outline",200*dG)
hud.diamond(e8,f1-bz-size-8,5,"target",255*dG)
end
end
local dH,b4,cV={},{},{}
local function cW(m,sw,sh)
local hud=H()
local list=dH
for i=#list,1,-1 do list[i]=nil end
for _,entry in ipairs(G.connected_players())do
local cX=entry.localIndex
if aL(cX)then
local o=gMarioStates[cX]
local jC,py,jD=aT(o)
local d=math.sqrt((jC-m.pos.x)^2+(py-m.pos.y)^2+(jD-m.pos.z)^2)
local row=b4[cX]or{}
b4[cX]=row
row.seat,row.x,row.y,row.z,row.d,row.sx,row.sy=cX,jC,py+sky.BODY_UP,jD,d,nil,nil
list[#list+1]=row
end
end
table.sort(list,bg)
local _,_,_,_,_,_,lB,lC,lD=sky.aim_ray(m)
local rx,ry=project(lB,lC,lD)
rx,ry=rx or sw/2,ry or sh/2
local dI,cY,f2,de=0,0,nil,1e9
local aP=cV
for i=#aP,1,-1 do aP[i]=nil end
for _,e in ipairs(list)do
local x,y=project(e.x,e.y,e.z)
if x~=nil and x>0 and x<sw and y>0 and y<sh then
if dI<sky.BOXES then
dI=dI+1
e.sx,e.sy=x,y
aP[#aP+1]=e
local g1=(x-rx)^2+(y-ry)^2
if g1<de then f2,de=e,g1 end
end
elseif cY<sky.ARROWS then
cY=cY+1
local ig,jE=x,y
if ig==nil then
local yaw=aR(gLakituState.yaw or 0)
local lE,lF=e.x-gLakituState.pos.x,e.z-gLakituState.pos.z
local ih=lE*math.cos(yaw)-lF*math.sin(yaw)
ig,jE=sw/2+(ih>0 and-1 or 1)*sw,sh/2+sh
end
local eQ=math.atan(jE-sh/2,ig-sw/2)
local jF=sw/2+math.cos(eQ)*(math.min(sw,sh)*0.42)
local jG=sh/2+math.sin(eQ)*(math.min(sw,sh)*0.42)
hud.chevron(jF,jG,eQ,14,4,"outline",180)
hud.chevron(jF,jG,eQ,12,3,cc(e.seat),230)
end
end
for _,e in ipairs(aP)do
local dJ=e==f2
local half=N(5200/math.max(e.d,1),9,34)
local f3=half*0.45
local c=cc(e.seat)
local w=dJ and 3 or 2
local dK=dJ and 240 or 170
if e.seat==S.lock then
if S.locked then
c,w,dJ="bad",3,true
dK=200+55*math.abs(math.sin(J()*0.4))
else
local share=N((S.lockN or 0)/sky.AIM.lockFrames,0,1)
half=half*(1.6-0.6*share)
f3=half*0.45
c="warn"
end
end
for _,t in ipairs({{-1,-1},{1,-1},{-1,1},{1,1}})do
local gM,gN=e.sx+t[1]*half,e.sy+t[2]*half
hud.line(gM,gN,gM-t[1]*f3,gN,w,c,dK)
hud.line(gM,gN,gM,gN-t[2]*f3,w,c,dK)
end
if dJ and G.asks(hud,"text_centred")then
hud.text_centred(string.format("%.0f",e.d/100).."m",e.sx,e.sy+half+10,
"body",c,230)
end
end
end
local function dL(jH,ii)
local hud=H()
local cx,cm=jH/2,ii/2
local r=ii*0.42
if type(hud.scope_frame)=="function"then cx,cm,r=hud.scope_frame(jH,ii,0.42)end
hud.scope_mask(cx,cm,r,"shade",235)
hud.arc(cx,cm,r,1,3,"outline",200,96)
hud.line(cx-r,cm,cx-14,cm,1,"outline",230)
hud.line(cx+14,cm,cx+r,cm,1,"outline",230)
hud.line(cx,cm-r,cx,cm-14,1,"outline",230)
hud.line(cx,cm+14,cx,cm+r,1,"outline",230)
if S.scopeAt~=nil then
local left=1-(J()-S.scopeAt)/sky.SCOPE_MOST
hud.arc(cx,cm,r-8,N(left,0,1),3,"info",200,64)
end
end
local function c6(m,md,mf)
local hud=H()
local now=J()
local any=false
for _,entry in ipairs(G.connected_players())do
local f4=entry.localIndex
local o=gMarioStates[f4]
if f4~=0 and P(o)and has(o.actionArg,ax)then
local jI,py,jJ=aT(o)
local ij,ik,il=m.pos.x-jI,m.pos.y-py,m.pos.z-jJ
local d=math.sqrt(ij*ij+ik*ik+il*il)
local lG,lH,lI=aa(o.faceAngle.x or 0,o.faceAngle.y or 0)
if d>1 and(ij*lG+ik*lH+il*lI)/d>=sky.GLINT_CONE then
any=true
local x,y=project(jI,py+sky.BODY_UP+20,jJ)
if x~=nil then
local dM=0.6+0.4*math.sin(now*0.6)
local s=10+8*dM
hud.line(x-s,y,x+s,y,3,"ink",255*dM)
hud.line(x,y-s,x,y+s,3,"ink",255*dM)
hud.diamond(x,y,7,"target",255)
end
end
end
end
return any
end
sky.RADAR_RANGE=12000
local function dN(m,mg,lJ)
local hud=H()
local gi=54
local f5,f6=24+gi,lJ-120-gi
hud.arc(f5,f6,gi+2,1,4,"outline",160,40)
hud.arc(f5,f6,gi,1,2,"ink2",150,40)
hud.arc(f5,f6,gi*0.5,1,1,"mute",110,28)
hud.rect(f5-2,f6-2,4,4,"accent",255)
local yaw=aR(m.faceAngle.y or 0)
local lK,_,mz=sky.to_frame(m.pos.x,m.pos.y,m.pos.z)
local function at(x,y,z)
x,_,z=sky.to_frame(x,y,z)
local dx,dz=x-lK,z-mz
local jK=dx*math.sin(yaw)+dz*math.cos(yaw)
local jL=-dx*math.cos(yaw)+dz*math.sin(yaw)
local k=gi/sky.RADAR_RANGE
local f7,f8=jL*k,-jK*k
local eR=math.sqrt(f7*f7+f8*f8)
if eR>gi-3 then f7,f8=f7/eR*(gi-3),f8/eR*(gi-3)end
return f5+f7,f6+f8,eR>gi-3
end
for _,entry in ipairs(G.connected_players())do
local dO=entry.localIndex
local o=gMarioStates[dO]
if dO~=0 and P(o)and G.optional("is_player_active",0,o)~=0 then
local x,y,edge=at(o.pos.x,o.pos.y,o.pos.z)
local im=teams().in_play()and teams().same(0,dO)
local c=cc(dO)
hud.rect(x-3,y-3,6,6,"outline",200)
if im then
hud.rect(x-2,y-2,4,4,c,140)
else
hud.rect(x-2,y-2,4,4,c,edge and 150 or 255)
end
end
end
end
sky.PULL_AHEAD=20
local function warning(m,e9)
local p=S.place
if S.pitch<-0x800 then
local floor=G.optional("find_floor_height",nil,m.pos.x,m.pos.y+50,m.pos.z)
if type(floor)=="number"and floor>-10000 and m.pos.y-floor<900 then
return"PULL UP","bad"
end
end
if S.pitch<0 then
if J()%4==0 then
local n=sky.PULL_AHEAD
local eS=G.optional("collision_find_surface_on_ray",nil,m.pos.x,m.pos.y+sky.BODY_UP,
m.pos.z,(m.vel.x or 0)*n,(m.vel.y or 0)*n,(m.vel.z or 0)*n)
S.pullUp=eS~=nil and eS.surface~=nil and eS.surface.normal~=nil and eS.surface.normal.y>0.3
end
if S.pullUp then return"PULL UP","bad"end
else
S.pullUp=false
end
if p~=nil and select(2,sky.to_frame(m.pos.x,m.pos.y,m.pos.z,p.frame or false))>p.ceil-300 then
return"SKY CEILING","warn"
end
if e9 then return"SCOPE ON YOU","warn"end
return nil
end
function sky.draw_hud()
local m=gMarioStates[0]
if m==nil or G.menu_has_screen()then return end
if not G.asks(OF,"hud")or type(H().screen)~="function"then return end
local fc,fd=H().screen()
c5()
if not P(m)then return end
if has(m.actionArg,X)then return end
local cZ=S.scopeAt~=nil
if cZ then dL(fc,fd)end
local fe=c6(m,fc,fd)
if not cZ then cW(m,fc,fd)end
cS(m,fc,fd)
cU(fc,fd,m)
if not cZ then dN(m,fc,fd)end
local word,io=warning(m,fe)
if word~=nil then
G.round_line(bX(word),"line",io)
local now=J()
if word=="PULL UP"and now-S.warned>=20 then
S.warned=now
gamemodes().round_sound(SOUND_GENERAL_SHORT_STAR or SOUND_MENU_CAMERA_BUZZ)
end
end
end
OF.gamemodes.hook("skyaces",HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,sky.geometry_allowed)
mode={
key="skyaces",
name="Sky Aces",
tagRule=nil,
noLeaderMark=true,
blurb="everybody flies, everybody has a one-shot rifle",
blurbTeams="squadrons in the air, one-shot rifles, the side with the most",
how="Everybody flies. Stick steers, A boosts, Z rolls.\n"
.."R (or B) fires the rifle: one direct hit brings a pilot down.\n"
.."Hold L for the scope: closer in, and slower.\n"
.."Right stick or mouse moves the aim cursor; the shot goes there.\n"
.."Hold a pilot in your sights to lock on: easier to hit.\n"
.."Touch the ground, a wall or the water: you go down.\n"
.."Dogfight: most kills. Last Ace: three lives each.",
aims={[ah]="Shoot them down. Keep off the ground."},
minPlayers=2,
maps="own",
placeOption="where",
votePlaces=function()
local out={}
for _,row in ipairs(sky.WHERE)do
local level=sky.level_of(row)
if level~=nil then
table.insert(out,{what="level",option="where",choice=row.key,
value={level=level,area=1,act=1,name=row.name}})
end
end
return out
end,
startPlace=setmetatable({},{__index=function(_,field)
local row=aE(sky.where_key(true))
if field=="level"then return sky.level_of(row)end
if field=="area"then return 1 end
if field=="act"then return 1 end
return nil
end}),
flatWorld=true,
walksBack=true,
wingCap=true,
saysOut=true,
shooterMoves=false,
room={sweep={"cannons","enemies","bosses","projectiles","spawners"},
rules={bubble=0,interactions=PLAYER_INTERACTIONS_NONE}},
roundKills=true,
noFriendlyFire=true,
killCause="rifle",
music=SEQ_LEVEL_BOSS_KOOPA,
defaultLimit=360,
teams=true,
target={name="kills to win",
asks="How many kills win the round",
default=12,min=3,max=60,step=1},
boardTitle="Kills",
options={
OF.gamemodes.SIDES_ROW,
{key="where",name="Where",
help="the course everybody flies over",
choices=(function()
local out={}
for _,row in ipairs(sky.WHERE)do
out[#out+1]={key=row.key,name=row.name,help=row.help}
end
return out
end)()},
{key="rule",name="Win by",
help="how the round is won",
choices={
{key="dogfight",name="dogfight",
help="back in the air after going down; most kills wins"},
{key="lastace",name="last ace",
help="three lives each; the last pilot flying wins"},
}},
},
}
sky.mode=mode
mode.target.auto=function(n,teams)
n=math.max(1,n)
if teams then return math.floor(N(10+2*n,15,60))end
return math.floor(N(8+n/2,8,20)+0.5)
end
function mode.build_rows(panel)
local rows={}
table.insert(rows,panel.with_help(panel.sub_header_row(OF.lang.t("Your controls")),
OF.lang.t("yours alone, kept in your own save")))
local on=sky.mouse_aim_on()
table.insert(rows,panel.with_key(panel.with_help(panel.with_right(
panel.row(panel.tick(on,OF.lang.t("Mouse aim")),255,255,255,function()
OF.util.report(sky.set_mouse_aim(not sky.mouse_aim_on()))
end),on and OF.lang.t("on")or OF.lang.t("off")),
OF.lang.t("on: the plane flies where the mouse points; off: keys or stick steer it")),
"gamemode:skymouse"))
local step=sky.mouse_sens_step()
local built=panel.row(OF.lang.t("Mouse sensitivity"),255,255,255,function()
OF.util.report(sky.set_mouse_sens(sky.mouse_sens_step()%#sky.SENS+1))
end)
built=panel.with_right(built,sky.mouse_sens_words(step))
built=panel.with_slider(built,step-1,#sky.SENS-1,function(wanted)
OF.util.report(sky.set_mouse_sens(wanted+1))
end)
table.insert(rows,panel.with_key(panel.with_help(built,
OF.lang.t("how far the aim mark moves for a move of the mouse")),"gamemode:skysens"))
return rows
end
sky.WIN_CAM={back=520,side=420,up=160,frames=84}
function mode.winnerShot()
local D=OF.director
if D==nil then return nil end
local c_=OF.replay~=nil and OF.util.asks(OF.replay,"decider")and OF.replay.decider()or nil
if type(c_)~="number"or D.body(c_)==nil then return nil end
local W=sky.WIN_CAM
local jM=gNetworkPlayers[c_]
return{frames=W.frames,seat=c_,
caption=jM~=nil and OF.lang.fill("@ - top ace",OF.util.plain(jM.name))or nil,
pose=function(t)
local ip,py,jN,lL,g2=sky.pose_of(c_)
if ip==nil then return nil end
local jO,_,jP=aa(lL or 0,g2 or 0)
local lM,_,lN=aa(0,(g2 or 0)+0x4000)
local eT=math.sin(t/W.frames*math.pi)*0.4+0.8
return ip-jO*W.back+lM*W.side*eT,py+W.up,jN-jP*W.back+lN*W.side*eT,
ip+jO*200,py,jN+jP*200
end}
end
function mode.target_now()
if rule()=="lastace"then return nil end
return ay()
end
function mode.terms()
local pick=OF.gamemodes.option_showing(mode.key,"rule")
local where=aE(sky.where_key(true)).name
if pick=="lastace"then
return OF.lang.fill("3 lives, last one up - over @",where)
end
return OF.lang.fill("first to @ kills - over @",tostring(ay()),where)
end
function mode.pauseControls()
return OF.pause.walking({move=OF.lang.t("Steer (forward dives, back climbs)"),
jump=OF.lang.t("Boost (hold)"),attack=OF.lang.t("Fire"),
crouch=OF.lang.t("Barrel roll"),camera=OF.lang.t("Move the aim cursor (the mouse too)")},
{{"shoot",OF.lang.t("Fire")},{"ads",OF.lang.t("Scope")}})
end
function mode.setup(players,ff)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,ah)
end
local target=math.floor(tonumber(OF.gamemodes.auto_target(mode,players,
ff or{target=12}))or 12)
OF.util.publish(aJ,target)
return true
end
local function bF()
S.pitch,S.yawVel,S.speed,S.boost=0,0,sky.CRUISE,sky.BOOST_FULL
S.scopeAt,S.scopeRest,S.rollAt,S.rollReady=nil,0,nil,0
S.boltAt,S.fireWas,S.lifeAt,S.down=0,false,0,nil
S.mark,S.cam,S.hold,S.longest,S.kick=nil,nil,nil,0,0
S.lives,S.seated,S.opened=co,false,false
S.trails,S.seenBlast={},{}
end
local dP=5
local bA=0
function mode.on_start()
bA=0
bF()
S.place=nil
S.late=OF.gamemodes.since_start()>dP
if OF.gamemodes.role(0)==ah and not S.late then
OF.util.publish_row(0,"ofScore",rule()=="lastace"and co or 0)
end
S.lifeAt=av()
end
local function bG()
if not S.late or OF.gamemodes.role(0)~=ah then return false end
S.late=false
if rule()=="lastace"then S.lives=1 end
OF.util.publish_row(0,"ofScore",rule()=="lastace"and S.lives or 0)
return true
end
mode.settle_late=bG
function mode.rejoin_out()return rule()=="lastace"end
function mode.late_join(dQ)
OF.gamemodes.set_role(dQ,ah)
return ah
end
function mode.scenery()
sky.planes_frame()
cK()
cF()
cI()
cO()
local m=gMarioStates[0]
if m==nil or OF.gamemodes.role(0)~=ah or not sky.in_room(0)then return end
if not OF.util.can_play(0)then return end
local jQ=OF.gamemodes.state()
if jQ==OF.gamemodes.COUNTDOWN then
if not P(m)or not has(m.actionArg,X)then
local f9=sky.opening_spot(0)
if f9~=nil then sky.launch(m,f9,true)end
end
elseif jQ==OF.gamemodes.ACTIVE then
if P(m)and has(m.actionArg,X)then
m.actionArg=0
S.hold=nil
S.lifeAt=av()
m.invincTimer=sky.PROTECT
elseif not P(m)and not ai(m)then
local ga=S.opened and sky.respawn_spot()or sky.opening_spot(0)
if ga~=nil then
sky.launch(m,ga,false)
m.invincTimer=sky.PROTECT
S.lifeAt=av()
end
end
S.opened=true
end
end
local function c0(m)
if not OF.util.asks(OF.spectate,"start")then return end
if OF.util.menu_has_screen()then return end
OF.input.poll(m)
if not OF.util.asks(OF.input,"pressed")or not OF.input.pressed(L_JPAD)then return end
if OF.spectate.is_active()then
OF.spectate.stop()
S.seated=false
return
end
for _,entry in ipairs(OF.gamemodes.with_role(ah))do
if entry.localIndex~=0 then
S.seated=OF.spectate.start(network_global_index_from_local(entry.localIndex))==true
return
end
end
OF.util.report(false,"There is nobody left to watch.")
end
function mode.update()
local m=gMarioStates[0]
if m==nil then return end
bG()
if aV()then
c0(m)
return
end
if not P(m)or has(m.actionArg,X)then
S.fireWas=false
sky.lock_frame(nil)
if S.mouseHeld then am(false)end
S.aimYaw,S.aimPitch=nil,nil
return
end
sky.lock_frame(m)
local c=m.controller
local gb=c~=nil and(c.buttonDown or 0)or 0
local dR=has(gb,R_TRIG or 0x0010)or has(gb,B_BUTTON or 0x4000)
if not dR and OF.util.asks(OF.arms,"fire_held")then dR=OF.arms.fire_held()end
if dR and not S.fireWas then sky.fire(m)end
S.fireWas=dR
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
if aV()then
OF.gamemodes.set_ghost(true)
end
end
function mode.may_attack()
return false
end
local function br()
return OF.gamemodes.with_role(ah)
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if rule()=="lastace"then
if OF.teams.in_play()then
local ev=OF.teams.last_side_standing(function(i)
return OF.gamemodes.role(i)==ah
end)
if ev then
OF.gamemodes.finish(OF.teams.result_text(),OF.gamemodes.team_winner(ev))
elseif ev==false then
OF.gamemodes.finish("Everybody went down.")
end
return
end
local left=br()
bA=math.max(bA,#OF.gamemodes.still_here())
if#left==1 and bA>1 then
OF.gamemodes.finish("@ won the sky.",left[1].np.name,left[1].np.name)
elseif#left==0 then
OF.gamemodes.finish("Everybody went down.")
end
return
end
local target=ay()
if OF.teams.in_play()then
local top=0
for _,iq in ipairs(OF.teams.LIST)do
top=math.max(top,OF.teams.score(iq.key)or 0)
end
if top>=target then
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner(OF.teams.leader()))
end
return
end
for _,entry in ipairs(br())do
if aA(entry.localIndex)>=target then
OF.gamemodes.finish((target==1 and"@ won with 1 kill."or"@ won with @ kills."),entry.np.name,
entry.np.name,tostring(target))
return
end
end
end
function mode.still_winnable()
if rule()=="lastace"then return#br()>=1 end
return#br()>=2
end
function mode.on_timeout()
if OF.teams.in_play()then
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner(OF.teams.leader()))
return
end
local bB=rule()=="lastace"
local best,names=OF.gamemodes.best_of(bB and br()or OF.gamemodes.played(),
function(entry)return aA(entry.localIndex)end)
if best==nil or best<=0 then
OF.gamemodes.finish(bB and"Time - nobody is left."or"Nobody shot anybody down.")
elseif#names>1 then
OF.gamemodes.finish(bB and(best==1 and"Time - a draw at 1 life."or"Time - a draw at @ lives.")or(best==1 and"Time - a draw at 1 kill."or"Time - a draw at @ kills."),
nil,tostring(best))
elseif bB then
OF.gamemodes.finish(best==1 and"@ won with 1 life left."or"@ won with @ lives left.",
names[1],names[1],tostring(best))
else
OF.gamemodes.finish((best==1 and"@ won with 1 kill."or"@ won with @ kills."),names[1],names[1],tostring(best))
end
end
sky.TAG_UP=80*ae
function mode.tag_point(dS)
local gO=S.planes[dS]
if gO==nil then return nil end
return gO.x,gO.y+sky.TAG_UP,gO.z
end
function mode.standing(b5)
if OF.gamemodes.role(b5)==a2 then return"OUT"end
if not OF.util.can_play(b5)then return"AWAY"end
return nil
end
function mode.hud()
if aV()then
OF.gamemodes.out_banner()
return
end
sky.draw_hud()
if rule()=="lastace"and OF.util.asks(OF.hud,"state_line")then
local items={}
for i=1,co do items[i]={icon="pip",tone="ink",empty=i>S.lives}end
OF.hud.state_line("lives",nil,{prio=50,icons=items})
end
end
function sky.hand_back(why)
local _=why
aH(false)
S.cam=nil
am(false)
S.aimYaw,S.aimPitch,S.lock,S.locked,S.lockN,S.friction=nil,nil,nil,false,0,false
S.curYaw,S.curPitch,S.curAt,S.curBy=nil,nil,nil,nil
local m=gMarioStates[0]
if m~=nil then
if(P(m)or ai(m))and ACT_FREEFALL~=nil then
set_mario_action(m,ACT_FREEFALL,0)
end
if m.marioObj~=nil then
local g=m.marioObj.header.gfx
g.node.flags=g.node.flags|(GRAPH_RENDER_ACTIVE or 1)
end
dp(m)
end
for ir in pairs(S.hidden)do
local o=gMarioStates[ir]
if o~=nil and o.marioObj~=nil then
local g=o.marioObj.header.gfx
g.node.flags=g.node.flags|(GRAPH_RENDER_ACTIVE or 1)
end
end
S.hidden={}
sky.drop_rifles()
for i=#S.blasts,1,-1 do
local b=S.blasts[i]
if OF.util.owns(b.o)then OF.util.optional("obj_mark_for_deletion",nil,b.o)end
S.blasts[i]=nil
end
S.trails={}
sky.planes_clear()
if OF.engine~=nil then OF.engine.stop_all("skyaces")end
return true
end
function mode.cleanup()
if S.seated and OF.util.asks(OF.spectate,"stop")then OF.spectate.stop()end
S.seated=false
sky.hand_back("cleanup")
if OF.util.is_host()then OF.util.publish(aJ,nil)end
bF()
return true
end
OF.gamemodes.hook("skyaces",HOOK_UPDATE,function()
if OF.gamemodes==nil or mode==nil then return end
if OF.gamemodes.current()~=mode then
if S.lens then aH(false)end
return
end
sky.camera_frame()
end)
function sky.watch_roll()
if OF.gamemodes==nil or mode==nil or OF.gamemodes.current()~=mode then return false end
if not(OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active())then return false end
local L=gLakituState
if L==nil then return false end
local gc=sky.frame_roll(L.pos.x,L.pos.y,L.pos.z,L.focus.x,L.focus.y,L.focus.z)
if gc==0 then return false end
L.roll=aj(gc)
return true
end
OF.gamemodes.hook("skyaces",HOOK_ON_PLAY_MODE_UPDATE,function()sky.watch_roll()end)
OF.gamemodes.hook("skyaces",HOOK_ON_LEVEL_INIT,function()
S.rifles,S.blasts,S.trails,S.hidden,S.seenBlast={},{},{},{},{}
S.planes,S.planeHid={},{}
S.cam=nil
for iu in pairs(bP)do bP[iu]=nil end
end)
OF.gamemodes.isolate("skyaces",{
give=function(_,why)
if S.lens or S.wingsSet or next(S.rifles)~=nil or next(S.hidden)~=nil
or next(S.planes)~=nil or next(S.planeHid)~=nil or S.mouseHeld then
sky.hand_back(why)
end
end,
settle=function()
local m=gMarioStates[0]
if m~=nil and(P(m)or ai(m))and not running()then
sky.hand_back("settle")
return true
end
if S.lens and not running()then
aH(false)
return true
end
return false
end,
})
sky.FREE={
reach=125,
above={-10,200},
liftoff=0x900,
bounce=0xA00,
hop=38,
fall={gravity=1.6,most=45,glide=0.08},
}
sky.FREE.reach=sky.FREE.reach*ae
local aD=256
local a0,cn=ag,az
local F={flight=nil,cam=nil,soft=false,kept={},drawn={},flown={},
hid={},shown={}}
sky.free=F
local U=at_load("allocate_mario_action",
(ACT_GROUP_AIRBORNE or 0x080)|(ACT_FLAG_AIR or 0x800)
|(ACT_FLAG_SWIMMING_OR_FLYING or 0x10000000)|(ACT_FLAG_INVULNERABLE or 0x20000))
sky.ACT_SKY_FREE=U
if U~=nil then aI().FREE[U]=true end
local function bT(o)
if o==nil then return end
local dT=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
local hidden=GRAPH_RENDER_INVISIBLE or 16
if dT~=nil and not G.has_flag(dT.flags or 0,hidden)then
dT.flags=(dT.flags or 0)+hidden
end
o.oInteractType=0
o.oIntangibleTimer=-1
G.watch_dirty(F.watch)
end
sky.FREE_BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 4,false,bT,nil,"of plane")
local bb={}
function sky.free_anchors()
if sky.FREE_BHV==nil then return bb end
if F.watch==nil then F.watch=G.watch_behaviour(sky.FREE_BHV,64)end
local gd=G.watched(F.watch)
if#gd==0 then return bb end
local out=nil
for _,o in ipairs(gd)do
if(o.activeFlags or 0)~=0 then
local g3=gk(o)
local kept=F.kept[g3]
out=out or{}
out[#out+1]={o=o,id=g3,x=kept and kept.x or o.oPosX,y=kept and kept.y or o.oPosY,
z=kept and kept.z or o.oPosZ,yaw=kept and kept.yaw or(o.oFaceAngleYaw or 0)}
end
end
return out or bb
end
local function ao(index)
return not groups().affects(index)
end
local function O(m)
return m~=nil and U~=nil and m.action==U
end
sky.free_flying=O
sky.PACKET_FREE_SHOT="skyfreeshot"
sky.FREE_SHOT={pad=40,wedges=3,block=40}
local function g4(lO,lP,lQ,dx,dy,dz,x,y,z)
return(x-lO)*dx+(y-lP)*dy+(z-lQ)*dz
end
function sky.free_fire(m)
if m==nil or not O(m)then return false end
local now=J()
if now<(F.boltAt or 0)then return false end
F.boltAt=now+sky.BOLT
local gP,gQ,gR,dx,dy,dz=sky.aim_ray(m)
local dU=sky.REACH
local wall=G.optional("collision_find_surface_on_ray",nil,
gP,gQ,gR,dx*sky.REACH,dy*sky.REACH,dz*sky.REACH)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
local jR,jS,jT=wall.hitPos.x-gP,wall.hitPos.y-gQ,wall.hitPos.z-gR
dU=math.sqrt(jR*jR+jS*jS+jT*jT)
end
local H=hits()
local ck=H~=nil and type(H.ray)=="function"
and H.ray(gP,gQ,gR,dx,dy,dz,dU,{pad=sky.FREE_SHOT.pad,body=sky.FREE_SHOT.pad*2})or nil
local kind,what,best=nil,nil,dU
if ck~=nil then
kind,best=ck.kind,ck.t
what=ck.o or ck.seat or ck.a
end
local lR,lS,lT=sky.muzzle(m)
local tx,ty,tz=gP+dx*best,gQ+dy*best,gR+dz*best
if G.asks(bW(),"show_a_shot")then
local w=ak()~=nil and ak().INDEX~=nil and ak().INDEX.sniper or nil
bW().show_a_shot(lR,lS,lT,tx,ty,tz,w~=nil and{w=w,n=1}or nil)
end
if G.asks(ak(),"play")then ak().play("sniper")end
if ck~=nil then
H.land(ck,1,4*sky.FREE_SHOT.wedges,m.pos.x,m.pos.y,m.pos.z,H.SHOOTER.plane,true)
if G.asks(ak(),"fx_impact")then ak().fx_impact(tx,ty,tz)end
F.markAt,F.markKind=now,kind
elseif wall~=nil and wall.surface~=nil and G.asks(ak(),"fx_impact")then
ak().fx_impact(tx,ty,tz)
end
if kind==nil and wall~=nil and wall.surface~=nil then
local I=eW()
if I~=nil and type(I.hit_blocks)=="function"then I.hit_blocks(tx,ty,tz,sky.FREE_SHOT.block,"blast")end
end
return true,kind,what
end
function sky.hear_free_shot(data)
local me=gNetworkPlayers[0]
if me==nil or data.v~=me.globalIndex then return false end
local m=gMarioStates[0]
if m==nil or ao(0)then return false end
local PU=eb()
if not(G.asks(PU,"room_is_fighting")and PU.room_is_fighting())then return false end
if(tonumber(m.invincTimer)or 0)>0 then return false end
if type(data.x)=="number"then
local lU=(data.x-m.pos.x)^2+(data.y-m.pos.y)^2+(data.z-m.pos.z)^2
if lU>(sky.REACH+3000)^2 then return false end
end
if hits()~=nil and type(hits().take)=="function"then
return hits().take(m,4*sky.FREE_SHOT.wedges,data.x,data.y,data.z,true)~=false
end
if O(m)then
sky.free_exit(m,"x")
elseif G.asks(PU,"knock_over")then
PU.knock_over(m)
end
m.hurtCounter=math.min((m.hurtCounter or 0)+4*sky.FREE_SHOT.wedges,0x7F)
m.invincTimer=30
return true
end
aU(sky.PACKET_FREE_SHOT,{fields={k="gi",v="gi",x="int?",y="int?",z="int?"}},
sky.hear_free_shot)
function sky.free_pilot_of(id)
if id==nil or id==0 then return nil end
if F.flight~=nil and F.flight.anchor==id then return 0 end
for i=1,MAX_PLAYERS-1 do
local m=gMarioStates[i]
local jU=gNetworkPlayers[i]
if jU~=nil and jU.connected and groups().same(i)and O(m)
and math.floor((m.actionArg or 0)/aD)==id then
return i
end
end
return nil
end
function sky.board_door(m)
if F.flight~=nil or m==nil or m.playerIndex~=0 or U==nil then return nil end
if F.noBoardUntil~=nil and J()<F.noBoardUntil then return nil end
if ao(0)or O(m)or P(m)then return nil end
return sky.free_door_of(m)
end
function sky.free_try_enter(m)
return G.asks(eB(),"frame")and eB().frame(m)or false
end
sky.FREE_DOOR={reach=300,lo=-80,hi=260}
local function b6(a)
return sky.free_pilot_of(a.id)==nil
and not(G.asks(spawner(),"is_wrecked")and spawner().is_wrecked(a.id))
end
function sky.free_door_of(m)
return dX(m,sky.free_anchors(),sky.FREE_DOOR.reach,sky.FREE_DOOR.lo,sky.FREE_DOOR.hi,b6)
end
function sky.use_label(m)
if F.flight~=nil or U==nil or P(m)then return nil end
local a=sky.free_door_of(m)
if a==nil then return nil end
return{x=a.x,y=a.y,z=a.z,up=220,word="Get in"}
end
function sky.ride_label(m)
if F.flight==nil or not O(m)then return nil end
return{word="Get out",glyph="use"}
end
function sky.free_enter(m,a)
S.curYaw,S.curPitch,S.curAt,S.curBy,S.aimYaw,S.aimPitch=0,0,nil,nil,nil,nil
F.flight={anchor=a.id,o=a.o,pitch=sky.FREE.liftoff,yawVel=0,speed=sky.CRUISE*0.75,
boost=sky.BOOST_FULL,rollAt=nil,rollDir=1,rollReady=0,turnBank=0}
F.cam=nil
F.drawn[a.id]=nil
m.pos.x,m.pos.y,m.pos.z=a.x,a.y+2,a.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.faceAngle.x,m.faceAngle.y,m.faceAngle.z=sky.FREE.liftoff,a.yaw or 0,0
m.hurtCounter=0
set_mario_action(m,U,a.id*aD)
gamemodes().round_sound(SOUND_ACTION_FLYING_FAST or SOUND_ACTION_TERRAIN_JUMP)
if G.asks(dW(),"show")then
dW().show("Stick steers, A boosts, Z rolls, R fires - Y gets out","info",4)
end
return true
end
function sky.free_exit(m,why)
local gS=F.flight
if gS==nil then return false end
sky.lastExit=why
local bU=nil
if why~="lost"and m~=nil then
local h=G.optional("find_floor_height",nil,m.pos.x,m.pos.y+40,m.pos.z)
if type(h)=="number"and h>-10000 then
bU={x=m.pos.x,y=h,z=m.pos.z,yaw=m.faceAngle.y or 0}
end
end
if bU~=nil then
F.kept[gS.anchor]=bU
if gS.o~=nil then g8(gS.o,bU.x,bU.y,bU.z,bU.yaw,"plane")end
end
F.flight=nil
F.cam=nil
am(false)
S.aimYaw,S.aimPitch=nil,nil
if not P(m)then S.curYaw,S.curPitch=nil,nil end
if m~=nil and O(m)then
m.faceAngle.x,m.faceAngle.z=0,0
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.pos.y=m.pos.y+60
set_mario_action(m,ACT_JUMP or ACT_FREEFALL,0)
m.vel.y=sky.FREE.hop
m.peakHeight=m.pos.y
F.soft=true
gamemodes().round_sound(SOUND_ACTION_TERRAIN_JUMP)
if G.camera_behind_soon~=nil then G.camera_behind_soon()end
end
return true
end
sky.SHOT_DOWN_HOLD=90
function sky.shot_down(m)
if F.flight==nil or m==nil then return false end
local iv=tonumber(m.hurtCounter)or 0
if G.asks(tank(),"bang")then tank().bang(m.pos.x,m.pos.y+60,m.pos.z,1)end
sky.free_exit(m,"shot")
m.hurtCounter=math.max(tonumber(m.hurtCounter)or 0,iv)
F.noBoardUntil=J()+sky.SHOT_DOWN_HOLD
sky.shotDowns=(sky.shotDowns or 0)+1
return true
end
local function ew(m)
local R=F.flight
if R==nil then return false end
local c=m.controller
local gT=cC(R.stickX,c~=nil and cq(c.stickX)or 0)
local iw=cC(R.stickY,c~=nil and cq(c.stickY)*aW()or 0)
R.stickX,R.stickY=gT,iw
local ex=c~=nil and(c.buttonDown or 0)or 0
local df=c~=nil and(c.buttonPressed or 0)or 0
local ey=R.pitch
if(tonumber(m.hurtCounter)or 0)>0 then return sky.shot_down(m)end
m.health,m.hurtCounter=math.max(m.health or 0x880,0x100),0
m.peakHeight=m.pos.y
if has(df,Y_BUTTON or 0x0080)then
sky.free_exit(m,"x")
return true
end
local bC=has(ex,R_TRIG or 0x0010)or has(ex,B_BUTTON or 0x4000)
if not bC and G.asks(ak(),"fire_held")then bC=ak().fire_held()end
if bC and not R.fireWas then sky.free_fire(m)end
R.fireWas=bC
local now=J()
sky.cursor_frame(c,1)
local dV=false
if iw~=0 then R.pitch=R.pitch-iw*sky.PITCH_RATE
elseif dV then
R.pitch=R.pitch+N((S.aimPitch-R.pitch)*sky.MOUSE.steer,-sky.PITCH_RATE,sky.PITCH_RATE)
else R.pitch=c7(R.pitch,0,sky.LEVEL)end
R.pitch=N(R.pitch,-sky.PITCH_MAX,sky.PITCH_MAX)
local want=-gT*sky.YAW_RATE
if gT==0 and dV then want=bJ(aj(S.aimYaw-(m.faceAngle.y or 0)),sky.YAW_RATE)end
if R.yawVel<want then R.yawVel=math.min(want,R.yawVel+sky.YAW_EASE)
elseif R.yawVel>want then R.yawVel=math.max(want,R.yawVel-sky.YAW_EASE)end
local yaw=aj((m.faceAngle.y or 0)+R.yawVel)
local aQ=has(ex,A_BUTTON or 0x8000)and R.boost>0
if aQ then R.boost=R.boost-1 else R.boost=math.min(sky.BOOST_FULL,R.boost+sky.BOOST_REFILL)end
local top=aQ and sky.BOOST or sky.CRUISE
if R.speed<top then R.speed=math.min(top,R.speed+sky.ACCEL)
else R.speed=math.max(top,R.speed-sky.DECEL)end
R.speed=math.max(sky.MIN,R.speed)
if R.rollReady>0 then R.rollReady=R.rollReady-1 end
if has(df,Z_TRIG or 0x2000)and R.rollAt==nil and R.rollReady<=0 then
R.rollAt=now
local ez=gT
if ez==0 and dV then ez=-aj(S.aimYaw-(m.faceAngle.y or 0))end
R.rollDir=ez<0 and-1 or 1
R.rollReady=sky.ROLL_REST
gamemodes().round_sound_from(m.marioObj,SOUND_ACTION_SPIN)
end
local bd=nil
if R.rollAt~=nil then
bd=(now-R.rollAt)/sky.ROLL_FRAMES
if bd>=1 then R.rollAt,bd=nil,nil end
end
local lV,lW,lX=aa(R.pitch,yaw)
m.vel.x,m.vel.y,m.vel.z=lV*R.speed,lW*R.speed,lX*R.speed
local bank=N(-R.yawVel*sky.BANK_K,-sky.BANK_MAX,sky.BANK_MAX)
R.turnBank=bank
if bd~=nil then
local lY,lZ=cw(yaw)
local ge=math.sin(bd*math.pi)*sky.ROLL_JINK*R.rollDir
m.vel.x,m.vel.z=m.vel.x+lY*ge,m.vel.z+lZ*ge
bank=bank+R.rollDir*sky.roll_curve(bd)*0x10000
end
m.forwardVel=R.speed
m.faceAngle.x=aC(R.pitch)
m.faceAngle.y=yaw
m.faceAngle.z=aj(bank)
m.angleVel.y=math.floor(R.yawVel)
m.angleVel.x=aC(R.pitch-ey)
local bits=0
if aQ then bits=bits|a0 end
if bd~=nil then
bits=bits|cn
if R.rollDir<0 then bits=bits|aw end
end
m.actionArg=R.anchor*aD+bits
local l_,l0,z0=m.pos.x,m.pos.y,m.pos.z
local result=perform_air_step(m,0)
if result==AIR_STEP_NONE and b9(m,l_,l0,z0,R.speed)then
R.pitch=math.min(R.pitch,-sky.FREE.bounce)
m.pos.y=m.pos.y-40
m.faceAngle.y=aj(yaw+0x8000)
R.yawVel=0
gamemodes().round_sound_from(m.marioObj,SOUND_ACTION_BONK)
elseif result==AIR_STEP_LANDED then
m.pos.y=math.max(m.pos.y,(m.floorHeight or m.pos.y)+4)
R.pitch=math.max(R.pitch,sky.FREE.bounce)
R.speed=math.max(sky.MIN,R.speed*0.9)
gamemodes().round_sound_from(m.marioObj,SOUND_ACTION_BOUNCE_OFF_OBJECT or SOUND_ACTION_TERRAIN_LANDING)
elseif result==AIR_STEP_HIT_WALL or result==(AIR_STEP_HIT_LAVA_WALL or-99)then
m.faceAngle.y=aj(yaw+0x8000)
R.yawVel=0
R.speed=math.max(sky.MIN,R.speed*0.8)
if m.wall~=nil then gamemodes().round_sound_from(m.marioObj,SOUND_ACTION_BONK)end
end
local water=G.optional("find_water_level",nil,m.pos.x,m.pos.z)
if type(water)=="number"and water>-10000 and m.pos.y<water then
m.pos.y=water+4
R.pitch=math.max(R.pitch,sky.FREE.bounce)
end
if m.pos.y<-10400 then
sky.free_exit(m,"lost")
return true
end
gamemodes().round_sound_from(m.marioObj,SOUND_MOVING_FLYING)
if aQ and R.boostWas~=true then
gamemodes().round_sound_from(m.marioObj,SOUND_ACTION_FLYING_FAST)
end
R.boostWas=aQ
return false
end
local function bs(m)
if m==nil then return false end
if m.playerIndex~=0 then return false end
if F.flight==nil then
set_mario_action(m,ACT_FREEFALL or ACT_JUMP,0)
return true
end
return ew(m)
end
sky.act_sky_free=bs
if U~=nil then
at_load("hook_mario_action",U,{every_frame=bs,gravity=aK})
end
function sky.free_before(m)
if m==nil or m.playerIndex~=0 then return false end
if F.soft then
if G.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)and not O(m)then
m.peakHeight=m.pos.y
else
F.soft=false
end
end
if F.flight==nil then return sky.free_try_enter(m)end
if ao(0)then return sky.free_exit(m,"round")end
if not O(m)then
return sky.free_exit(m,"taken")
end
if(tonumber(m.hurtCounter)or 0)>0 then return sky.shot_down(m)end
return false
end
function sky.free_camera(m)
local ix=F.flight
if ix==nil or m==nil or not O(m)then
F.cam=nil
return false
end
F.cam=F.cam or{}
local eU,yaw=m.faceAngle.x or 0,m.faceAngle.y or 0
if S.aimYaw~=nil then eU,yaw=S.aimPitch,S.aimYaw end
local by=m.pos.y+sky.PLANE.gear
local iy,py,iz,l1,l2,l3=sky.chase(F.cam,m.pos.x,by,m.pos.z,eU,yaw,ix.speed)
iy,py,iz=sky.clear_eye(F.cam,m.pos.x,by,m.pos.z,iy,py,iz)
return ba(m,iy,py,iz,l1,l2,l3,ix.turnBank or 0)
end
function sky.free_scenery()
local ct={}
local drawn=0
local cl=gamemodes().state()~=gamemodes().OFF and ao(0)
F.anyFlown=false
if not cl then
local ch={}
for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]
local jV=gNetworkPlayers[i]
if m~=nil and jV~=nil and jV.connected and groups().same(i)and O(m)
and G.optional("is_player_active",0,m)~=0 then
local id=math.floor((m.actionArg or 0)/aD)
ch[id]=i
if i~=0 then F.anyFlown=true end
local iB=sky.pose_frame(i,m,sky.PLANE.gear,"free")
local x,y,z=iB.x,iB.y,iB.z
local eV,yaw,gf=iB.p,iB.yw,iB.r
local gU=has(m.actionArg,a0)
local speed=i==0 and F.flight~=nil and F.flight.speed or(m.forwardVel or sky.CRUISE)
local share=N((speed-sky.MIN)/(sky.BOOST-sky.MIN),0,1)
local name="skyFree"..i
if sky.draw_plane(name,sky.paint_of(i),x,y,z,eV,yaw,gf,share)~=nil then
ct[name]=true
aq(m,false)
F.hid[i]=true
drawn=drawn+1
end
F.flown[id]={x=x,y=y,z=z,p=eV,yw=yaw,r=gf}
if engine()~=nil then
engine().feed("plane",i,share,gU and 1 or 0.55,x,y,z)
end
end
end
local c1=sky.plane_model_parked()
for _,a in ipairs(sky.free_anchors())do
if ch[a.id]==nil and c1~=nil
and not(G.asks(spawner(),"is_wrecked")and spawner().is_wrecked(a.id))then
local d=F.drawn[a.id]
local was=F.flown[a.id]
if d==nil then
if was~=nil then
d={x=was.x,y=was.y-sky.PLANE.gear,z=was.z,vy=0,p=was.p}
else
d={x=a.x,y=a.y,z=a.z,vy=0,p=0}
end
F.drawn[a.id]=d
end
F.flown[a.id]=nil
local j0=sky.FREE.fall
d.x=d.x+(a.x-d.x)*j0.glide
d.z=d.z+(a.z-d.z)*j0.glide
if d.y>a.y then
d.vy=math.min(j0.most,d.vy+j0.gravity)
d.y=math.max(a.y,d.y-d.vy)
else
d.y,d.vy=a.y,0
end
d.p=math.floor(d.p*0.9)
local name="skyFreeP"..a.id
local token=aY(gamemodes().show_token(name,c1,{x=d.x,y=d.y,z=d.z}))
if token~=nil then
token.oFaceAnglePitch,token.oFaceAngleYaw,token.oFaceAngleRoll=d.p,a.yaw,0
if token.oDrawingDistance~=nil then token.oDrawingDistance=20000 end
local g=token.header.gfx
g.pos.x,g.pos.y,g.pos.z=d.x,d.y,d.z
g.angle.x,g.angle.y,g.angle.z=d.p,a.yaw,0
ct[name]=true
drawn=drawn+1
local ea=sky.plane_model_prop()
if ea~=nil then
local jW,jX,jY=sky.plane_point(0,sky.PLANE.gear,sky.PLANE.prop,d.p,a.yaw,0)
local c2=aY(gamemodes().show_token(name.."P",ea,
{x=d.x+jW,y=d.y+jX,z=d.z+jY}))
if c2~=nil then
c2.oFaceAnglePitch,c2.oFaceAngleYaw,c2.oFaceAngleRoll=d.p,a.yaw,0x2000
local fg=c2.header.gfx
fg.pos.x,fg.pos.y,fg.pos.z=d.x+jW,d.y+jX,d.z+jY
fg.angle.x,fg.angle.y,fg.angle.z=d.p,a.yaw,0x2000
end
end
end
elseif ch[a.id]~=nil then
F.drawn[a.id]=nil
end
end
end
for name in pairs(F.shown)do
if not ct[name]then sky.hide_plane(name)end
end
F.shown=ct
for i in pairs(F.hid)do
local m=gMarioStates[i]
if not O(m)or cl then
if not P(m)and not ai(m)then aq(m,true)end
F.hid[i]=nil
end
end
return drawn
end
function sky.free_state()return F.flight end
sky.FREE_TAG={near=600,far=9000,most=1.0,least=0.55}
local bf,bt={x=0,y=0,z=0},{x=0,y=0,z=0}
function sky.free_tags()
local hud=H()
if hud==nil or not G.asks(G,"world_screen")then return 0 end
local c3
if G.asks(rules(),"tag_shape")then
c3=rules().tag_shape()~=0
else
c3=gServerSettings~=nil and G.flag(gServerSettings.nametags)~=0
end
if not c3 then return 0 end
if gamemodes().state()~=gamemodes().OFF and ao(0)then return 0 end
if(G.asks(hud,"blocked")and hud.blocked())or G.menu_has_screen()then return 0 end
local lk=gLakituState
if lk==nil or lk.pos==nil then return 0 end
local drawn=0
local g5=sky.FREE_TAG
for i=1,MAX_PLAYERS-1 do
local m=gMarioStates[i]
local iA=gNetworkPlayers[i]
local g6=bP[i]
if iA~=nil and iA.connected and O(m)and g6~=nil and g6.kind=="free"
and G.optional("is_player_active",0,m)~=0
and(not G.asks(groups(),"beside")or groups().beside(i))then
local name=G.asks(tags(),"answer_for")and tags().answer_for(i)or nil
if name==nil then name=iA.name end
bf.x,bf.y,bf.z=g6.x,g6.y+sky.TAG_UP,g6.z
local eA=math.sqrt((g6.x-lk.pos.x)^2+(g6.y-lk.pos.y)^2+(g6.z-lk.pos.z)^2)
if type(name)=="string"and name~=""and eA<=g5.far
and G.world_screen(bf,bt)then
local k=N(1-(eA-g5.near)/(g5.far-g5.near),0,1)
local gh=g5.least+(g5.most-g5.least)*k
local gV=255*N((g5.far-eA)/1500,0,1)
local r,g,b=255,255,255
if G.asks(tags(),"tint")then r,g,b=tags().tint(i)end
local top,base=hud.cap("body",gh,G.plain(name))
hud.outlined(name,bt.x,bt.y-(top+base)/2,"body",{r,g,b},gV,
"center",gh)
drawn=drawn+1
end
end
end
return drawn
end
sky.FREE_HUD_ASK=3
function sky.free_hud()
local m=gMarioStates[0]
if m==nil or F.flight==nil or not O(m)then return false end
if G.menu_has_screen()then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local l4,l5,l6,dx,dy,dz,l7,l8,l9=sky.aim_ray(m)
local now=J()
if now-(F.hotAt or-99)>=sky.FREE_HUD_ASK or now<(F.hotAt or 0)then
F.hotAt=now
local H2=hits()
F.hot=H2~=nil and type(H2.ray)=="function"
and H2.ray(l4,l5,l6,dx,dy,dz,sky.REACH,{pad=sky.FREE_SHOT.pad})~=nil
end
local share=nil
if now<(F.boltAt or 0)then share=1-(F.boltAt-now)/sky.BOLT end
local x,y=project(l7,l8,l9)
if x==nil then
x,y=djui_hud_get_screen_width()/2,djui_hud_get_screen_height()/2
end
sky.draw_cursor(x,y,F.hot==true,share,16)
if F.markAt~=nil then sky.draw_hit_cue(x,y,now-F.markAt,F.markKind)end
sky.freeHudDrawn=now
return true
end
function sky.free_hud_frame()
if F.anyFlown then
djui_hud_set_resolution(RESOLUTION_DJUI)
sky.free_tags()
end
if F.flight~=nil then sky.free_hud()end
end
function sky.free_forget()
if F.flight~=nil then am(false)end
F.flight,F.cam,F.drawn,F.flown,F.shown,F.hid,F.kept=nil,nil,{},{},{},{},{}
G.watch_dirty(F.watch)
return true
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)sky.free_before(m)end,{group="FREE",seat=OF.LOCAL_MARIO})
if HOOK_ON_HUD_RENDER_BEHIND~=nil then
hook_event(HOOK_ON_HUD_RENDER_BEHIND,function()sky.free_hud_frame()end,{group="FREE"})
end
hook_event(HOOK_UPDATE,function()
sky.free_scenery()
sky.free_camera(gMarioStates[0])
end,{group="FREE"})
hook_event(HOOK_ON_LEVEL_INIT,function()sky.free_forget()end,{group="FREE"})
local function add_rows()
local modes=OF.gamemodes
if modes==nil then return end
if type(modes.OPENING)=="table"then
modes.OPENING.skyaces={heal=true,gather=false,grace=false,safe=true,
why="Everybody starts in the air on a ring of spots round the course, "
.."held through the countdown and released at GO - so there is no "
.."gather. No grace: GO is two seconds of spawn protection each "
.."(broken by firing). Safe, because nothing but a shot or a crash "
.."takes a pilot down."}
end
if type(modes.ROUND_RULES)=="table"then
modes.ROUND_RULES.skyaces={keep={},
why="The whole round is the flight action, at its own speeds and with "
.."no gravity; a lent speed, jump or gravity rule would be a sky "
.."nobody else is flying in. The bubble is held off so going down "
.."is the mode's own wreck and respawn."}
end
if type(modes.LATE)=="table"then
modes.LATE.skyaces={join="play",
why="Everybody respawns in Dogfight: an arrival flies in at the best "
.."spot with the kills at nought; in Last Ace with one life."}
end
if type(modes.WHEN_OUT)=="table"then
modes.WHEN_OUT.skyaces={out="ghost",
why="Only Last Ace puts anybody out: out of lives, the pilot is parked "
.."out of sight and watches on D-pad left. Dogfight has no out."}
end
end
add_rows()
mode.contract={
syncKeys={"ofM_SkyTo"},
death="fake",
respawn="world",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Score","Deaths"},
controls={
{button="R",text="Fire"},
{button="Stick",text="Steer"},
},
rules="A dogfight in the sky: shoot the other planes down. First to the count wins, on the clock the most.",
}
function mode.end_stat(key,i)
if key=="Score"then return OF.util.score(i)end
if key=="Deaths"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
