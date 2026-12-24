OF=OF or{}
local G="lakitu"
local J="running"
local ai=10
local PLACES={
empty={x=0,y=0,z=0},
}
local bK={"empty"}
local a3=1700
local U=420
local aS=34
local a4=2.4
local ba=0.92
local bb=140
local bd=500
local bG=5.0
local bQ=6.0
local aj=1.6
local bL=12
local aF=8.0
local a5=90
local a6=12
local ch=math.pi*0.4
local b6=1300
local X=50
local av=3.0
local bA=600
local bE=av-0.5
local bu=0.2
local ay=300
local aT="lkthrow"
local aG="lkhit"
local a7="lkbump"
local b7=0.4
local bf="ofM_LkAt"
local ci={"ofM_LkSpin","ofM_LkSpin2"}
local bR="ofM_LkGot"
local bg="ofM_LkTo"
local bU={"ofM_LkAt","ofM_LkGot","ofM_LkTo"}
local cF=160
local bH=18
local bh=23000
local aU=16
local b8="spiny_egg_seg5_anims_050157E4"
local bM="spiny_seg5_anims_05016EAC"
local N={}
local am=1
local aa={}
local P={}
local ab={}
local aH={}
local az={}
local ao=false
local ae={}
local aI=nil
local bi=false
local aD={}
local bj=-99
local a2=-1
local R,T=0,0
local ag={}
local aw=0
local cp="0123456789abcdefghijklmnopqrstuvwxyz"
local function aJ(n,width)
n=math.floor(n)
if n<0 then n=0 end
local out=""
for _=1,width do
local d=n%36
out=string.sub(cp,d+1,d+1)..out
n=math.floor(n/36)
end
return out
end
local function ah(text)
return tonumber(text,36)or 0
end
local function ak(players)
return math.max(1,math.floor(((players or 0)-1)/8)+1)
end
local function a8(players,bV)
if bV==nil or bV=="endless"then return aU end
if bV=="three"then return 3 end
if bV=="six"then return 6 end
return 2+math.floor((players or 0)/4)
end
local function aQ()
local value=gGlobalSyncTable[bg]
if type(value)~="number"or value<=0 then return ai end
return value
end
local function aV(bW)
local row=gPlayerSyncTable[bW]
return math.floor((row~=nil and tonumber(row.ofScore))or 0)
end
local function field()
local at=gGlobalSyncTable[bf]
if type(at)~="string"then return nil end
local key=string.match(at,"^(%S+) ")
local place=key~=nil and PLACES[key]or nil
if place==nil then return nil end
return{x=place.x,y=place.y,z=place.z,r=a3}
end
local function bw(bX)
local at=gGlobalSyncTable[bf]
local cK=gNetworkPlayers[bX or 0]
if type(at)~="string"or cK==nil then return false end
local _,level,area=string.match(at,"^(%S+) (%-?%d+) (%-?%d+)")
return level~=nil and cK.currLevelNum==tonumber(level)
and cK.currAreaIndex==tonumber(area)
end
local function bY()
local f=field()
if f==nil then return nil end
local _,level,area=string.match(gGlobalSyncTable[bf],"^(%S+) (%-?%d+) (%-?%d+)")
return{x=f.x,z=f.z,r=f.r,level=tonumber(level),area=tonumber(area)}
end
local function aK(s,t,f)
local aA=(t-s.born)*30
if aA<0 then aA=0 end
if t-s.born>aF then return nil end
local ap=math.sqrt(2*U/aj)
local x,z
if aA<ap then
x,z=s.x+s.vx*aA,s.z+s.vz*aA
local y=f.y+U-0.5*aj*aA*aA
return x,y,z,false
end
local lx,lz=s.x+s.vx*ap,s.z+s.vz*ap
local b9=(aA-ap)*bL
local a=s.yaw/1296*2*math.pi
x,z=lx+math.sin(a)*b9,lz+math.cos(a)*b9
local dx,dz=x-f.x,z-f.z
local d=math.sqrt(dx*dx+dz*dz)
if d>f.r then x,z=f.x+dx/d*f.r,f.z+dz/d*f.r end
return x,f.y,z,true
end
local function bk(s,f)
return aJ(s.id%1296,2)..aJ(s.by%36,1)..aJ(s.born*10,3)
..aJ(s.x-f.x+bh,3)..aJ(s.z-f.z+bh,3)
..aJ(s.vx*10+600,2)..aJ(s.vz*10+600,2)..aJ(s.yaw%1296,2)
end
local function aW(e,f)
if#e~=bH then return nil end
return{id=ah(string.sub(e,1,2)),by=ah(string.sub(e,3,3)),
born=ah(string.sub(e,4,6))/10,
x=ah(string.sub(e,7,9))-bh+f.x,
z=ah(string.sub(e,10,12))-bh+f.z,
vx=(ah(string.sub(e,13,14))-600)/10,
vz=(ah(string.sub(e,15,16))-600)/10,
yaw=ah(string.sub(e,17,18))}
end
local function aL(cR)
local cl={}
for id in pairs(cR)do cl[#cl+1]=id end
table.sort(cl)
return cl
end
local function ad()
local f=field()
if f==nil then return end
local parts={}
for _,id in ipairs(aL(N))do parts[#parts+1]=bk(N[id],f)end
local cq=OF.util.chunk_parts(parts,cF)or{}
for index,key in ipairs(ci)do OF.util.publish(key,cq[index])end
end
local function al()
local out={}
for g=0,15 do out[#out+1]=aJ(math.min(aa[g]or 0,1295),2)end
OF.util.publish(bR,table.concat(out))
end
local function bl(a9)
local text=gGlobalSyncTable[bR]
if type(text)~="string"or a9==nil then return 0 end
local at=a9*2+1
if#text<at+1 then return 0 end
return ah(string.sub(text,at,at+1))
end
local function ca()
local f=field()
if f==nil then return end
local text=OF.util.joined(ci)
if text==aI then return end
aI=text
local cr={}
for i=1,#text-bH+1,bH do
local s=aW(string.sub(text,i,i+bH-1),f)
if s~=nil then ae[s.id]=s cr[s.id]=true end
end
for id in pairs(ae)do if not cr[id]then ae[id]=nil end end
end
local function O()
local current=OF.gamemodes.current()
return current~=nil and current.key=="lakitu"
and OF.gamemodes.state()==OF.gamemodes.ACTIVE
end
local function cs(bN,t)
local count=0
for _,s in pairs(N)do
if s.by==bN and not s.orphan and t-s.born<=aF then count=count+1 end
end
return count
end
local function ct(c2,m,a)
local cL=math.sqrt(2*U/aj)
local best,aX=nil,nil
for _,entry in ipairs(OF.gamemodes.with_role(J))do
local rm=gMarioStates[entry.localIndex]
if entry.localIndex~=c2 and rm~=nil and rm.pos~=nil and OF.util.can_play(entry.localIndex)then
local dx,dz=rm.pos.x-m.pos.x,rm.pos.z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
if d<=b6 then
local off=math.abs((math.atan(dx,dz)-a+math.pi)%(2*math.pi)-math.pi)
if d<1 then off=0 end
if off<=ch then
local score=off*600+d
if aX==nil or score<aX then best,aX=rm,score end
end
end
end
end
if best==nil then return nil end
local cu=math.min(cL,30)
return best.pos.x+(best.vel~=nil and best.vel.x or 0)*cu,
best.pos.z+(best.vel~=nil and best.vel.z or 0)*cu
end
local function bn(cb)
if not OF.util.is_host()then return false,"Only the host."end
if not O()then return false,"No round."end
local f=field()
local li=tonumber(cb)or-1
local np,m=gNetworkPlayers[li],gMarioStates[li]
if f==nil or np==nil or m==nil or m.pos==nil then return false,"Nobody."end
if OF.gamemodes.role(li)~=G then return false,"Not the Lakitu."end
local t=OF.gamemodes.since_start()
if t-(az[np.globalIndex]or-99)<bu then return false,"Too soon."end
local players=#OF.gamemodes.with_role(G)+#OF.gamemodes.with_role(J)
if cs(np.globalIndex,t)>=a8(players,OF.gamemodes.option_now("spinies"))then
return false,"Your Spinies are all out."
end
local count=0
for _ in pairs(N)do count=count+1 end
if count>=aU then return false,"There are Spinies enough out already."end
local yaw=m.faceAngle~=nil and m.faceAngle.y or 0
local a=(yaw%65536)/65536*2*math.pi
local vx=(m.vel~=nil and m.vel.x or 0)*0.5+math.sin(a)*a6
local vz=(m.vel~=nil and m.vel.z or 0)*0.5+math.cos(a)*a6
local walk=a
local tx,tz=ct(li,m,a)
if tx~=nil then
local cv=math.sqrt(2*U/aj)
vx,vz=(tx-m.pos.x)/cv,(tz-m.pos.z)/cv
local speed=math.sqrt(vx*vx+vz*vz)
if speed>X then vx,vz=vx*X/speed,vz*X/speed end
if speed>0.01 then walk=math.atan(vx,vz)end
end
local s={id=am,by=np.globalIndex,born=t,x=m.pos.x,z=m.pos.z,
vx=math.max(-X,math.min(X,vx)),
vz=math.max(-X,math.min(X,vz)),
yaw=math.floor((walk%(2*math.pi))/(2*math.pi)*1296)%1296}
N[s.id]=s
az[np.globalIndex]=t
am=am%1295+1
ad()
return true
end
local function bI(cc,cw)
if not OF.util.is_host()then return false,"Only the host."end
if not O()then return false,"No round."end
local f=field()
local cM=tonumber(cc)or-1
local cG,m=gNetworkPlayers[cM],gMarioStates[cM]
if f==nil or cG==nil or m==nil or m.pos==nil then return false,"Nobody."end
if OF.gamemodes.role(cM)~=J then return false,"Not running."end
local s=N[tonumber(cw)or-1]
if s==nil then return false,"Already gone."end
local now=OF.gamemodes.since_start()
if now-(aH[cG.globalIndex]or-99)<bE then return false,"Too soon."end
local x,y,z=aK(s,now,f)
if x==nil then return false,"Already gone."end
if(m.pos.x-x)^2+(m.pos.z-z)^2+(m.pos.y-y)^2>bA*bA then
return false,"Not near it."
end
N[s.id]=nil
aH[cG.globalIndex]=now
if s.by~=cG.globalIndex and not s.orphan then aa[s.by]=(aa[s.by]or 0)+1 end
ad()
al()
return true
end
local function bB(cd,cm)
if not OF.util.is_host()then return false,"Only the host."end
if not O()then return false,"No round."end
local cN=tonumber(cd)or-1
local cO,m=gNetworkPlayers[cN],gMarioStates[cN]
if cO==nil or m==nil or m.pos==nil then return false,"Nobody."end
if OF.gamemodes.role(cN)~=J then return false,"Not running."end
local target=OF.util.local_from_global(tonumber(cm)or-1)
local tm=target~=nil and gMarioStates[target]or nil
local cx=target~=nil and gNetworkPlayers[target]or nil
if tm==nil or tm.pos==nil or cx==nil then return false,"Nobody up there."end
if OF.gamemodes.role(target)~=G then return false,"Not the Lakitu."end
local t=OF.gamemodes.since_start()
if t<(P[cx.globalIndex]or-1)then return false,"Too soon."end
if t<(ab[cO.globalIndex]or-1)then return false,"Too soon - you just fell off."end
if(m.pos.x-tm.pos.x)^2+(m.pos.z-tm.pos.z)^2>bd*bd then
return false,"Not near it."
end
if m.pos.y+160<tm.pos.y-60-ay or m.pos.y>tm.pos.y+ay then
return false,"Not under it."
end
local bx=cx.globalIndex
return OF.gamemodes.contest("lk"..tostring(bx),cO.globalIndex,OF.net.claim_stamp(),function(ce)
local cy=OF.util.local_from_global(ce)
local cz=OF.util.local_from_global(bx)
if cy==nil or cz==nil or OF.gamemodes.role(cz)~=G
or OF.gamemodes.role(cy)~=J then return end
local now=OF.gamemodes.since_start()
OF.gamemodes.set_role(cz,J)
OF.gamemodes.set_role(cy,G)
P[ce]=now+bG
ab[bx]=now+bQ
end)
end
local function bC(t)
for id,s in pairs(N)do
if t-s.born>aF then N[id]=nil end
end
local bz=OF.gamemodes.with_role(J)
local cf=#OF.gamemodes.with_role(G)
local want=ak(cf+#bz)
if cf<want and#bz>1 then
for cS in pairs(OF.gamemodes.deal_fair(bz,1,"lakitu"))do
OF.gamemodes.set_role(cS,G)
local cT=gNetworkPlayers[cS]
if cT~=nil then P[cT.globalIndex]=t+bG end
end
end
end
local function bo()
if not OF.util.is_host()then return end
N,am,aa,P={},1,{},{}
ab,aH,az={},{},{}
end
local bp=false
local function ax()
if bp then return end
if not OF.util.asks(OF.net,"register_action")then return end
bp=true
OF.net.register_action(aT,"round_move",bn)
OF.net.register_action(aG,"round_move",bI)
OF.net.register_action(a7,"round_move",bB)
end
local bZ=4.0
local bS,bq=nil,nil
local function aY(why,t)
if why==bS and bq~=nil and t>=bq and t-bq<bZ then return false end
bS,bq=why,t
return true
end
local function cA(name,x,key,t)
if aD[key]~=nil and t-aD[key]<b7 then return false end
aD[key]=t
ax()
if OF.util.asks(OF.net,"host_does")then
local ok,why=OF.net.host_claims(name,x)
if ok==false and why~=nil and name~=aG and aY(why,t)then
OF.notify.show(why,"info",2)
end
return ok~=false
end
return false
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local aM=at_load("allocate_shared_action",
(ACT_GROUP_AIRBORNE or 0x080)|(ACT_FLAG_AIR or 0x800))
local function aN(m)
return m~=nil and aM~=nil and OF.act.of(m)==aM
end
local function bD(m)
if m==nil then return false end
local f=field()
local c=m.controller
if m.playerIndex==0 and c~=nil then
local sx,sy=tonumber(c.stickX)or 0,tonumber(c.stickY)or 0
local cB=math.min(64,math.sqrt(sx*sx+sy*sy))/64
local cU,cV=0,0
if cB>0.05 then
local cW=m.area~=nil and m.area.camera~=nil and m.area.camera.yaw or 0
local yaw=math.floor(math.atan(sx,-sy)*0x8000/math.pi)+cW
local turn=yaw*2*math.pi/0x10000
cU,cV=math.sin(turn)*cB,math.cos(turn)*cB
m.faceAngle.y=yaw
end
R=(R+cU*a4)*ba
T=(T+cV*a4)*ba
local speed=math.sqrt(R*R+T*T)
if speed>aS then
R,T=R*aS/speed,T*aS/speed
end
m.vel.x,m.vel.z=R,T
end
m.vel.y=0
m.forwardVel=math.sqrt((m.vel.x or 0)^2+(m.vel.z or 0)^2)
if set_character_animation~=nil then set_character_animation(m,CHAR_ANIM_IDLE_HEAD_CENTER)end
if perform_air_step~=nil then perform_air_step(m,0)end
if f~=nil then
m.pos.y=f.y+U
m.vel.y=0
local dx,dz=m.pos.x-f.x,m.pos.z-f.z
local d=math.sqrt(dx*dx+dz*dz)
if d>f.r then
m.pos.x,m.pos.z=f.x+dx/d*f.r,f.z+dz/d*f.r
R,T=0,0
end
end
return false
end
if aM~=nil then
at_load("hook_mario_action",aM,{every_frame=bD})
end
local function aZ(m,f)
local lakitu=OF.gamemodes.role(0)==G and O()
if lakitu and not aN(m)and aM~=nil then
m.pos.y=f.y+U
R,T=0,0
set_mario_action(m,aM,0)
OF.gamemodes.cue("good")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("role",OF.lang.t("YOU RIDE"),nil,{quiet=true})
end
elseif not lakitu and aN(m)then
set_mario_action(m,ACT_FREEFALL,0)
if O()then
OF.gamemodes.cue("bad")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("role",OF.lang.t("KNOCKED OFF"),nil,{tone="bad",quiet=true})
end
end
end
end
local a_={x=0,y=0,z=0}
local function cH(name)
return gObjectAnimations~=nil and gObjectAnimations[name]or nil
end
local aC=5
local a0={11,8,12,8,9}
local aq=2.5
local bF=240
local bO=50
local function aB(i,k)
return"lkcloud"..i.."p"..k
end
local function b_(i,m,t)
local cj=2*math.cos(t*30*0x800/0x8000*math.pi)*aq
local yaw=(m.faceAngle~=nil and m.faceAngle.y or 0)/0x8000*math.pi
local b0=0
for k=0,aC-1 do
local a=yaw+2*math.pi/aC*k
local r=25*aq
a_.x=m.pos.x+math.sin(a)*r+cj
a_.y=m.pos.y-bO+a0[k+1]*aq+cj
a_.z=m.pos.z+math.cos(a)*r+cj
local part=OF.gamemodes.show_token(aB(i,k),E_MODEL_MIST,a_,nil)
if part~=nil then
OF.util.optional("obj_set_billboard",nil,part)
OF.util.optional("obj_scale",nil,part,aq)
part.oOpacity=bF
b0=b0+1
end
end
return b0
end
local function br(i)
for k=0,aC-1 do OF.gamemodes.hide_token(aB(i,k))end
end
local b1=-17
local function bP(o,bT)
o.oOpacity=255
local want=cH(bT and bM or b8)
if want~=nil then
if o.oAnimations~=want then o.oAnimations=want end
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,0,1.0)
end
o.oGraphYOffset=bT and b1 or 0
end
local function cC(t,f)
for i=0,MAX_PLAYERS-1 do
local cX=gNetworkPlayers[i]
local m=gMarioStates[i]
if cX~=nil and cX.connected and OF.gamemodes.role(i)==G and OF.groups.same_world(i)
and m~=nil and m.pos~=nil then
b_(i,m,t)
else
br(i)
end
end
local b2={}
for _,id in ipairs(aL(ae))do
local s=ae[id]
local x,y,z,aE=aK(s,t,f)
local name=(aE and"lkspiny"or"lkegg")..id
local cI=x~=nil and ag[name]==nil
if x~=nil then
a_.x,a_.y,a_.z=x,y,z
local o=OF.gamemodes.show_token(name,aE and E_MODEL_SPINY or E_MODEL_SPINY_BALL,a_,nil)
if o~=nil then
bP(o,aE)
o.oFaceAngleYaw=math.floor(s.yaw/1296*65536)%65536
if cI then
aw=aw+1
OF.gamemodes.round_sound_throttled("lk"..(aE and"hatch"or"throw"),4,
aE and SOUND_OBJ_SPINY_UNK59 or SOUND_OBJ_EVIL_LAKITU_THROW,o)
end
end
b2[name]=true
end
end
for name in pairs(ag)do
if not b2[name]then OF.gamemodes.hide_token(name)end
end
ag=b2
end
local function a1()
for i=0,(MAX_PLAYERS or 16)-1 do br(i)end
for name in pairs(ag)do OF.gamemodes.hide_token(name)end
ag={}
end
local function aR(t,f)
if OF.gamemodes.role(0)~=J or not O()then return nil end
if t-bj<av then return nil end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return nil end
for _,id in ipairs(aL(ae))do
local x,y,z=aK(ae[id],t,f)
if x~=nil and(m.pos.x-x)^2+(m.pos.z-z)^2<a5*a5
and m.pos.y<y+120 and m.pos.y+160>y then
bj=t
if(m.invincTimer or 0)<av*30 then m.invincTimer=math.floor(av*30)end
if atan2s~=nil then m.faceAngle.y=atan2s(m.pos.z-z,m.pos.x-x)end
m.forwardVel=-24
m.vel.y=24
if ACT_BACKWARD_AIR_KB~=nil then set_mario_action(m,ACT_BACKWARD_AIR_KB,0)end
OF.gamemodes.round_sound(SOUND_ACTION_BOUNCE_OFF_OBJECT)
cA(aG,id,"hit"..id,t)
return id
end
end
return nil
end
local function bs(t)
if OF.gamemodes.role(0)~=J or not O()then return nil end
local m=gMarioStates[0]
if m==nil or m.pos==nil or(m.vel~=nil and(m.vel.y or 0)<=0)then return nil end
for i=1,MAX_PLAYERS-1 do
local cD,cn=gNetworkPlayers[i],gMarioStates[i]
if cD~=nil and cD.connected and OF.gamemodes.role(i)==G and OF.groups.same_world(i)
and cn~=nil and cn.pos~=nil then
local cP=(m.pos.x-cn.pos.x)^2+(m.pos.z-cn.pos.z)^2
if cP<bb*bb and m.pos.y+160>=cn.pos.y-60
and m.pos.y<cn.pos.y then
cA(a7,cD.globalIndex,"bump"..cD.globalIndex,t)
return cD.globalIndex
end
end
end
return nil
end
local mode={
key="lakitu",
name="Lakitu's Cloud",
blurb="one rides the cloud and throws Spinies - knock him off and it is yours",
how="One player in every eight rides a cloud above the floor.\n"
.."The Lakitu throws Spinies with B: each hit is a point.\n"
.."Runners: jump up into the cloud to knock the Lakitu off.\n"
.."Whoever knocks him off takes the cloud and the throws.\n"
.."First to the target wins, or the most points at the clock.",
aims={[G]="Throw Spinies at the runners - and keep your cloud.",
[J]="Dodge the Spinies and jump up into the cloud."},
minPlayers=2,
maps={"empty"},
room={rules={interactions=PLAYER_INTERACTIONS_NONE}},
target={name="points to win",
asks="Points to win",
default=ai,min=5,max=30,step=5},
defaultLimit=180,
music=SEQ_LEVEL_WATER,
teams=false,
roleBanner=false,
studio={tint={170,200,230}},
options={
{key="spinies",name="Spinies out",
help="how many may be out at once, per cloud",
choices={
{key="endless",name="no limit",
help="the throw's own pace is the only limit"},
{key="crowd",name="for the lobby",
help="two and one more per four players: six at sixteen"},
{key="three",name="three",help="a few, whatever the lobby"},
{key="six",name="six",help="the floor crawls with them"},
}},
},
}
function mode.cluster()
if not OF.util.asks(OF.gamemodes,"ffa_cluster")then return nil end
return OF.gamemodes.ffa_cluster(mode)
end
mode.lakitus_for=ak
mode.arenaRing=bY
mode.spinies_for=a8
function mode.heard_spinies()return aw end
mode.spiny_at=aK
mode.pack_spiny=bk
mode.unpack_spiny=aW
mode.got_of=bl
mode.host_throw=bn
mode.host_hit=bI
mode.host_bump=bB
mode.host_tick=bC
mode.judge_spinies=aR
mode.judge_bump=bs
mode.act_cloud=bD
mode.listen=ca
mode.ride_by_role=aZ
mode.field=field
mode.CLOUD=aM
mode.CLOUD_HIGH=U
mode.GRACE=bG
mode.REVENGE=bQ
mode.HURT_GAP=av
mode.PLACES=PLACES
mode.draw=cC
mode.ROOM_RADIUS=a3
function mode.host_spinies()
return N
end
mode.refusal_said=aY
function mode.host_grace()
return P
end
function mode.setup(players,co)
local count=math.min(ak(#players),#players-1)
local cE=count>0 and OF.gamemodes.deal_fair(players,count,"lakitu")or{}
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,cE[entry.localIndex]and G or J)
end
OF.util.publish(bg,co.target or ai)
end
local function b3()
if not OF.util.asks(OF.arena,"find")then return nil end
local cQ=gNetworkPlayers[0]
if cQ==nil then return nil end
for _,bJ in ipairs(bK)do
local place=OF.arena.find(bJ)
if place~=nil and place.level~=nil and place.level==cQ.currLevelNum
and(place.area or 1)==(cQ.currAreaIndex or 1)then
return bJ
end
end
return nil
end
function mode.pin()
local keep=OF.gamemodes.state()==OF.gamemodes.ACTIVE and aa or nil
bo()
if keep~=nil then aa=keep end
if keep==nil and OF.util.is_host()then
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if entry.np~=nil then P[entry.np.globalIndex]=bG end
end
end
local key=b3()
if key==nil then
ao=true
return
end
ao=false
local cY=gNetworkPlayers[0]
OF.util.publish(bf,string.format("%s %.0f %.0f",key,cY.currLevelNum,cY.currAreaIndex))
al()
ad()
end
local function ck(f)
if bi then return end
local cZ=gNetworkPlayers[0]
if cZ==nil then return end
bi=true
local a=(cZ.globalIndex or 0)/16*2*math.pi
local x,z=f.x+math.sin(a)*f.r*0.6,f.z+math.cos(a)*f.r*0.6
local yaw=math.atan(f.x-x,f.z-z)
OF.net.snap_to(x,f.y+10,z,math.floor(yaw/math.pi*32768)%65536)
OF.util.camera_behind_soon()
end
function mode.on_start()
ae,aI,bi,aD={},nil,false,{}
bj,a2,R,T=-99,-1,0,0
a1()
ax()
end
function mode.late_join(bt)
OF.gamemodes.set_role(bt,J)
local cJ=gNetworkPlayers[bt]
if OF.util.is_host()and cJ~=nil then
aa[cJ.globalIndex],P[cJ.globalIndex],ab[cJ.globalIndex]=0,nil,nil
al()
end
return J
end
function mode.bank(b4)
local c_=gNetworkPlayers[b4]
if c_==nil then return nil end
return{got=aa[c_.globalIndex]or 0}
end
function mode.rejoin(aO,kept)
if not OF.util.is_host()then return false end
local c0=gNetworkPlayers[aO]
if c0==nil then return false end
local g=c0.globalIndex
aa[g]=type(kept)=="table"and tonumber(kept.got)or 0
P[g],ab[g]=nil,nil
al()
if OF.gamemodes.role(aO)==G then
local cg=#OF.gamemodes.with_role(G)
local want=ak(cg+#OF.gamemodes.with_role(J))
if cg>want then OF.gamemodes.set_role(aO,J)end
end
return true
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
local f=field()
if f==nil or not bw(0)then return end
aZ(m,f)
if aN(m)and m.controller~=nil
and OF.util.has_flag(m.controller.buttonPressed or 0,B_BUTTON or 0x4000)then
cA(aT,0,"throw",OF.gamemodes.since_start())
end
end
function mode.scenery()
local f=field()
if OF.gamemodes.state()==OF.gamemodes.OFF or f==nil
or not bw(0)or not OF.util.round_screen()then
a1()
return
end
local t=OF.gamemodes.since_start()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then ck(f)end
ca()
cC(t,f)
aR(t,f)
bs(t)
end
mode.seat={
score="none",
take=function(b5)
local g=OF.gamemodes.global_of(b5)
if g~=nil then
aa[g],P[g],ab[g]=nil,nil,nil
aH[g],az[g]=nil,nil
for _,s in pairs(N)do
if s.by==g then s.orphan=true end
end
end
return nil
end,
}
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local c1=gNetworkPlayers[0]
if c1==nil then return end
local got=bl(c1.globalIndex)
if got~=aV(0)then
if got>aV(0)and a2>=0 then OF.gamemodes.cue("good")end
OF.util.publish_row(0,"ofScore",got)
end
a2=got
end
local function everybody()
local out={}
for _,entry in ipairs(OF.gamemodes.with_role(G))do out[#out+1]=entry end
for _,entry in ipairs(OF.gamemodes.with_role(J))do out[#out+1]=entry end
return out
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if ao then
OF.gamemodes.abandon("Lakitu's Cloud is played in The Tiles.")
return
end
local t=OF.gamemodes.since_start()
local before=0
for _ in pairs(N)do before=before+1 end
bC(t)
local after=0
for _ in pairs(N)do after=after+1 end
if after~=before then ad()end
local target=aQ()
for _,entry in ipairs(everybody())do
local got=entry.np~=nil and bl(entry.np.globalIndex)or 0
if got>=target then
OF.gamemodes.finish((got==1 and"@ won with 1 point from the cloud."or"@ won with @ points from the cloud."),entry.np.name,
entry.np.name,tostring(got))
return
end
end
end
function mode.still_winnable()
return#everybody()>=2
end
function mode.terms()
return OF.lang.fill("first to @ points, or most at the clock",tostring(aQ()))
end
function mode.on_timeout()
local best,names=OF.gamemodes.best_of(everybody(),
function(entry)return entry.np~=nil and bl(entry.np.globalIndex)or 0 end)
if best==nil or best<=0 then
OF.gamemodes.finish("No Spiny reached anybody.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill((best==1 and"Time - a draw at 1 point."or"Time - a draw at @ points."),tostring(best)))
else
OF.gamemodes.finish("@ won - the most points from the cloud.",names[1],names[1])
end
end
function mode.hud()
local f=field()
if f==nil then return end
if not bw(0)then
OF.gamemodes.away_banner("The cloud is somewhere else")
return
end
local role=OF.gamemodes.role(0)
if role==G then
if OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("riding",OF.lang.t("Riding"),{prio=50,tone="target"})
end
OF.util.legend({OF.lang.t("Stick - steer the cloud"),OF.lang.t("B - throw a Spiny")})
else
OF.util.legend({OF.lang.t("Double jump under the cloud - knock the Lakitu off"),
OF.lang.t("Dodge the Spinies - they cannot be stomped")})
end
local aP={}
for _,entry in ipairs(everybody())do
aP[#aP+1]={name=entry.np~=nil and entry.np.name or"?",
score=aV(entry.localIndex),localIndex=entry.localIndex}
end
table.sort(aP,function(a,b)return a.score>b.score end)
for _,entry in ipairs(aP)do entry.right=tostring(entry.score)end
if OF.util.asks(OF.gamemodes,"board_cap")then
aP=OF.gamemodes.board_cap(aP,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(djui_hud_get_screen_width()*0.03,
djui_hud_get_screen_height()*0.24,OF.lang.t("Points"),aP,
{width=180,column=120})
end
function mode.cleanup()
a1()
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
if m~=nil and aN(m)then set_mario_action(m,ACT_FREEFALL,0)end
if OF.util.is_host()then
for _,key in ipairs(ci)do OF.util.publish(key,nil)end
for _,key in ipairs(bU)do OF.util.publish(key,nil)end
end
bo()
ao=false
ae,aI,bi,aD={},nil,false,{}
bj,a2,R,T=-99,-1,0,0
return true
end
function mode.pauseControls()
if OF.gamemodes.role(0)==G then
return OF.pause.walking({move=OF.lang.t("Steer the cloud"),
attack=OF.lang.t("Throw a Spiny")})
end
return OF.pause.walking({jump=OF.lang.t("Double jump under the cloud - knock the Lakitu off")})
end
mode.fairAfk={role=G,back=J}
mode.contract={
syncKeys={"ofM_LkAt","ofM_LkGot","ofM_LkSpin","ofM_LkSpin2","ofM_LkTo"},
leaves=function(_,_)end,
endStats={},
controls={},
rules="The Lakitu throws Spinies for points; runners jump into the cloud to take it over. The most points wins.",
}
OF.gamemodes.register(mode)
