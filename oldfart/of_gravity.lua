OF=OF or{}
OF.gravity=OF.gravity or{}
local G=OF.gravity
local M=OF.gravaxes
local DOWN=M.DOWN
G.KEY="gravityswap"G.ROW="ofGravity"G.CLOCK_KEY="ofGravClock"G.SWITCH_FRAMES=30*30
G.CROUCH_SPEEDUP=5
G.STOP_DIR={M.UP,M.NORTH,M.EAST,M.SOUTH,M.WEST}G.RANDOM_STOP=#G.STOP_DIR+1
G.CAM_STORE="ofGravCam"G.cfg=G.cfg or{camRotate=true}G.live=false
G.myLevel=0
G.mine=false
G.hostClock=false
G.remote=0
G.dir=DOWN
G.frame=0
G.lastShown=DOWN
G.message=nil
G.left=G.SWITCH_FRAMES
G.cur=M.UP
G.next=M.NORTH
G.clockOn=false
G.hostLeft=G.SWITCH_FRAMES
G.hostDir=M.UP
G.hostNext=M.NORTH
G.hostSeq=0
G.hostRunning=false
G.grace=nil
G.falls={}G.FALL_LOOP=3
G.FALL_WINDOW=30*60
local function N()return OF.modifiers
end
local function X(d)if M.valid(d)then return d end
return DOWN
end
local function J(current)
local d=math.random(0,M.COUNT-2)if d>=current then d=d+1 end
return d
end
G.random_other=J
local function P(current)
local d=J(current)if d==DOWN then d=J(DOWN)end
if d==current then d=(current%(M.COUNT-1))+1 end
return d
end
G.random_turned=P
function G.say(text)G.message=text
if OF.util.asks(OF.notify,"show")then OF.notify.show(text,"info",4)end
end
function G.stop_dir(aP)if aP==G.RANDOM_STOP then return nil end
return G.STOP_DIR[aP]end
local am,aw,ao,ap,ax=nil,DOWN,M.UP,30,0
function G.clock()
local text=gGlobalSyncTable[G.CLOCK_KEY]if type(text)~="string"then return DOWN,M.UP,30,0 end
if text~=am then
am=text
local d,n,s,q=string.match(text,"^(%d+) (%d+) (%d+) (%d+)$")aw=X(tonumber(d))ao=X(tonumber(n))ap=tonumber(s)or 30
ax=tonumber(q)or 0
end
return aw,ao,ap,ax
end
function G.clock_value(dir,aN,aV,seq)return string.format("%.0f %.0f %.0f %.0f",dir,aN,math.max(0,math.floor(aV)),seq)end
local function av()
local value=G.clock_value(G.hostDir,G.hostNext,math.ceil(G.hostLeft/30),G.hostSeq)if gGlobalSyncTable[G.CLOCK_KEY]~=value and OF.util.asks(OF.util,"publish")then
OF.util.publish(G.CLOCK_KEY,value)end
end
local function ad()if G.myLevel<=0 then return"off"end
local aB=G.myLevel
if G.mine then
if aB==G.RANDOM_STOP then return"pr"end
return"p"..aB
end
if aB==G.RANDOM_STOP then
local _,_,_,seq=G.clock()return"lr"..seq
end
return"l"..aB
end
function G.wanted_dir()if G.padDir~=nil then return G.padDir end
local aH=G.myLevel
if aH==nil or aH<=0 then return DOWN end
local d=G.stop_dir(aH)if d~=nil then return d end
if G.mine then return G.cur end
local cd=G.clock()return cd
end
function G.effective_dir()return G.dir
end
function G.random_on()return G.myLevel==G.RANDOM_STOP
end
function G.countdown()if not G.random_on()then return nil end
if G.mine then
return math.ceil(G.left/30),G.next
end
local _,aO,aW=G.clock()return math.max(0,aW),aO
end
local function t(text)if OF.util.asks(OF.lang,"t")then return OF.lang.t(text)end
return text
end
function G.fell_out()if G.auto.on then
G.auto_reset("fell")return true
end
local now=G.frame
local kept={}for _,at in ipairs(G.falls)do
if now-at<G.FALL_WINDOW then kept[#kept+1]=at end
end
kept[#kept+1]=now
G.falls=kept
if#kept>=G.FALL_LOOP then
G.falls={}G.say(t("Fell out three times - down until the gravity changes"))G.reset_down()return true
end
G.say(t("Fell out of the world - your gravity stays on"))return false
end
function G.reset_down()if G.mine and G.myLevel==G.RANDOM_STOP then
G.cur=DOWN
G.left=G.SWITCH_FRAMES
if G.next==DOWN then G.next=P(DOWN)end
return
end
G.grace=ad()end
local function ah(m)if m==nil or m.marioObj==nil or m.action==0 then return false end
if is_game_paused()then return false end
if get_dialog_id()>=0 then return false end
if(m.action&ACT_GROUP_MASK)==ACT_GROUP_CUTSCENE then return false end
if m.freeze~=nil and m.freeze>0 then return false end
if gNetworkPlayers[0]==nil or gNetworkPlayers[0].currLevelNum==0 then return false end
return true
end
local function ae(m)if m.action==ACT_CROUCHING and math.abs(m.forwardVel)<1 then
return G.CROUCH_SPEEDUP
end
return 1
end
local function aj(m)
local on=G.mine and G.myLevel==G.RANDOM_STOP
if not on then
G.clockOn=false
return
end
if not G.clockOn then
G.clockOn=true
G.cur=P(DOWN)G.next=J(G.cur)G.left=G.SWITCH_FRAMES
end
if not ah(m)then return end
G.left=G.left-ae(m)if G.left<=0 then
G.cur=G.next
G.next=J(G.cur)G.left=G.SWITCH_FRAMES
end
end
local function az(m)
local mods=N()
local wanted=G.hostClock and mods~=nil
and mods.room_level(G.KEY)==G.RANDOM_STOP
if not wanted then
G.hostRunning=false
return
end
if not G.hostRunning then
G.hostRunning=true
G.hostDir=P(DOWN)G.hostNext=J(G.hostDir)G.hostLeft=G.SWITCH_FRAMES
G.hostSeq=G.hostSeq+1
end
if ah(m)then
G.hostLeft=G.hostLeft-ae(m)end
if G.hostLeft<=0 then
G.hostDir=G.hostNext
G.hostNext=J(G.hostDir)G.hostSeq=G.hostSeq+1
G.hostLeft=G.SWITCH_FRAMES
end
av()end
local function ag(d)for aX,sd in ipairs(G.STOP_DIR)do
if sd==d then return aX end
end
return nil
end
G.stop_of_dir=ag
function G.choose_dir(dir)
local mods=N()if mods==nil then return false end
if dir==DOWN then return mods.set_mine_level(G.KEY,0)end
local aQ=ag(dir)if aQ==nil then return false end
return mods.set_mine_level(G.KEY,aQ)end
G.padDir=nil
local function T()
local a4=OF.groups
return a4~=nil and type(a4.free_here)=="function"and not a4.free_here()end
function G.pad_turn(dir)if not T()then return G.choose_dir(dir)end
if not M.valid(dir)then return false end
G.live=true
if G.auto.on then
local s=G.auto
s.dir,s.lock,s.pending,s.airFrames=dir,0,nil,0
G.padDir=nil
G.dir=dir
return true
end
if dir==DOWN then G.padDir=nil else G.padDir=dir end
return true
end
function G.pad_reset(why)G.padDir=nil
return G.auto_reset(why)end
function G.pad_revert()if G.padDir==nil and not T()then return false end
G.pad_reset("pad")return true
end
function G.seat(level)
local auto=G.auto_in_force()if auto~=G.auto.on then G.auto_switch(auto)end
if auto then
G.live=true
G.myLevel=0
G.mine=false
return G.dir
end
if G.padDir~=nil then
G.live=true
return G.padDir
end
if level<=0 and not G.live then
if OF.util.asks(OF.util,"is_host")and OF.util.is_host()then
local mods=N()
local bo=G.RANDOM_STOP
local named=mods~=nil and(mods.active()[G.KEY]==bo
or mods.round_set()[G.KEY]==bo)if named then G.live=true end
end
return 0
end
G.myLevel=level
if level<=0 then
G.mine=false
return 0
end
G.live=true
local mods=N()G.mine=mods~=nil and mods.level_is_yours(G.KEY)==true
return G.dir
end
function G.count_remote()
local n=0
for i=1,MAX_PLAYERS-1 do
local a1=gNetworkPlayers[i]
local row=gPlayerSyncTable[i]
local v=row~=nil and tonumber(row[G.ROW])or nil
if a1~=nil and a1.connected and v~=nil and v>0 then n=n+1 end
end
G.remote=n
if n>0 then G.live=true end
return n
end
function G.dir_of(i)if OF.gravplanet~=nil and OF.gravplanet.on then return DOWN end
if i==0 then return G.dir end
local row=gPlayerSyncTable[i]
local v=row~=nil and tonumber(row[G.ROW])or nil
return X(v)end
local function ay()
local a5,aS=OF.gravplayer,OF.gravcam
if aS~=nil and aS.owned then return true end
if a5~=nil and a5.st~=nil then
for i=0,MAX_PLAYERS-1 do
local aY=a5.st[i]if aY~=nil and(aY.rep~=DOWN or aY.turned)then return true end
end
end
return false
end
G.settling=ay
function G.update()if not G.live then return end
G.frame=G.frame+1
local m=gMarioStates[0]if m==nil then return end
if G.padDir~=nil and not T()then G.pad_reset("round end")end
if T()and OF.util.asks(OF.groups,"lends")and not OF.groups.lends("of_modifiers.lua")and OF.util.asks(N(),"publish_seats")then
N().publish_seats()end
local mods=N()G.hostClock=OF.util.is_host()and mods~=nil
and mods.room_level(G.KEY)==G.RANDOM_STOP
aj(m)az(m)
local want=G.wanted_dir()if G.grace~=nil then
if G.grace~=ad()then G.grace=nil else want=DOWN end
end
if G.myLevel<=0 then G.grace=nil end
if G.auto.on then want=G.auto.dir end
if OF.gravplanet~=nil and OF.gravplanet.on then
want=DOWN
if G.auto.dir~=DOWN then G.auto_reset("moon")end
end
G.dir=want
if want~=G.lastShown then
G.lastShown=want
play_sound(SOUND_GENERAL_SHORT_STAR,gGlobalSoundSource)end
if G.myLevel<=0 and not G.hostClock and G.remote<=0
and want==DOWN and not G.auto.on and G.padDir==nil and not ay()then
G.live=false
G.myLevel=0
G.mine=false
end
end
function G.on_death(m)if m~=nil and m.playerIndex==0 then G.padDir=nil end
if m~=nil and m.playerIndex==0 and G.auto.on then G.auto_reset("death")end
return nil
end
G.AUTO_KEY="autograv"G.AUTO={LOCK=15,SNAP=0.77,STICK=0.5,STICK_MAG=8,CEIL_REACH=12,REACH=200,EDGE_PROBE=40,EDGE_BACK=140,EDGE_FACE=150,EDGE_FLOOR=400,AIR_RETURN=75,HEAD=160,HEAD_SHORT=100,}
local O=G.AUTO
function G.body_scale()
local w=1
local C=OF.cheats
if OF.util.asks(C,"wanted_scale_for")then w=tonumber(C.wanted_scale_for(0))or 1 end
if not(w>0)then w=1 end
return math.max(0.1,math.min(w,8))end
function G.head_height(m,aC)aC=aC or 1
local o=m~=nil and m.marioObj or nil
local short=m~=nil and(m.action&(ACT_FLAG_SHORT_HITBOX or 0))~=0
local base=short and O.HEAD_SHORT or O.HEAD
local raw=o~=nil and tonumber(o.hitboxHeight)or nil
if raw==nil or raw<=0 then raw=base end
if math.abs(raw-base*aC)<0.5 then return raw end
return raw*aC
end
function G.world_factor()
local W=OF.warp
if not OF.util.asks(W,"picture_scaled")then return 1 end
local on,fx,fy,fz=W.picture_scaled()if not on then return 1 end
return math.max(math.abs(fx or 1),math.abs(fy or 1),math.abs(fz or 1),1)end
function G.air_return(world)return math.floor(O.AIR_RETURN*math.sqrt(math.max(world or 1,1))+0.5)end
G.autoHold=nil
G.auto=G.auto or{on=false,dir=DOWN,lock=0,pending=nil,airFrames=0,lastVelY=0,lastGrounded=true,turns=0,why=nil,}
function G.snap_dir(nx,ny,nz)
local best,ak=nil,-2
for d=0,M.COUNT-1 do
local g=M.GRAVITY[d]
local aT=-(g[1]*nx+g[2]*ny+g[3]*nz)if aT>ak then best,ak=d,aT end
end
if ak<O.SNAP then return nil end
return best
end
function G.stick_toward(sx,sy,sz,aU,a6,a7,a8)if aU==nil or aU<O.STICK_MAG then return false end
return(sx*a6+sy*a7+sz*a8)<-O.STICK
end
local function turn(s,d,why)s.dir=d
s.lock=O.LOCK
s.pending=nil
s.airFrames=0
s.turns=s.turns+1
s.why=why
return d,why
end
local function aD(s,why)s.pending=nil
s.airFrames=0
s.lock=0
if s.dir==DOWN then return nil end
s.dir=DOWN
s.why=why
return DOWN,why
end
function G.auto_reset(why)
local d,w=aD(G.auto,why)if G.auto.on then G.dir=DOWN end
return d,w
end
function G.auto_decide(s,aa)if s.lock>0 then s.lock=s.lock-1 end
if aa.water then
return aD(s,"water")end
local st=aa.stick or{x=0,y=0,z=0,mag=0}if not aa.air or not aa.eligible then
s.airFrames=0
local p=s.pending
s.pending=nil
if p~=nil and aa.eligible and s.lock<=0 and not aa.kicked and p.age<=12
and G.stick_toward(st.x,st.y,st.z,st.mag,p.n[1],p.n[2],p.n[3])then
s.wallAt=p.at
return turn(s,p.dir,"wall")end
return nil
end
s.airFrames=s.airFrames+1
local p=s.pending
if p~=nil then
p.age=p.age+1
if aa.kicked then
s.pending=nil
elseif not aa.kickWindow and s.lock<=0 then
s.pending=nil
if G.stick_toward(st.x,st.y,st.z,st.mag,p.n[1],p.n[2],p.n[3])then
s.wallAt=p.at
return turn(s,p.dir,"wall")end
elseif p.age>30 then
s.pending=nil
end
end
local n=aa.wallN
if n~=nil and s.pending==nil and not aa.kicked then
local d=G.snap_dir(n[1],n[2],n[3])if d~=nil and d~=s.dir then
if aa.kickWindow or s.lock>0 then
s.pending={dir=d,n={n[1],n[2],n[3]},age=0,at=aa.at}elseif G.stick_toward(st.x,st.y,st.z,st.mag,n[1],n[2],n[3])then
s.wallAt=aa.at
return turn(s,d,"wall")end
end
end
if s.lock>0 then return nil end
n=aa.ceilN
if n~=nil and aa.rising and aa.aHeld and not aa.ceilHang then
local d=G.snap_dir(n[1],n[2],n[3])if d~=nil and d~=s.dir then return turn(s,d,"ceiling")end
end
n=aa.edgeN
if n~=nil then
local d=G.snap_dir(n[1],n[2],n[3])if d~=nil and d~=s.dir then return turn(s,d,"edge")end
end
if s.dir~=DOWN and s.airFrames>(aa.airReturn or O.AIR_RETURN)and not G.autoHold then
return aD(s,"fall")end
return nil
end
function G.auto_in_force()
local mods=N()if mods==nil or type(mods.in_force)~="function"or mods.BY_KEY==nil
or mods.BY_KEY[G.AUTO_KEY]==nil then
return false
end
return((mods.in_force(G.AUTO_KEY))or 0)>0
end
local function R(s)if s==nil then return nil end
if OF.util.asks(OF.gravcollide,"is_pseudo")and OF.gravcollide.is_pseudo(s)then return nil end
local n=s.normal
return{n.x,n.y,n.z}end
local function al(px,py,pz,dx,dy,dz)if not OF.util.asks(OF.gravcollide,"cast")then return nil end
return OF.gravcollide.cast(px,py,pz,dx,dy,dz)end
local function aq(m,up,mx,my,mz,k)k=k or 1
local p=m.pos
local ab,back=O.EDGE_FLOOR*k,O.EDGE_BACK*math.max(k,1)if al(p.x,p.y,p.z,-up[1]*ab,-up[2]*ab,-up[3]*ab)~=nil then
return nil
end
local function aJ(aE)
local ox=p.x-up[1]*aE+mx*10
local oy=p.y-up[2]*aE+my*10
local oz=p.z-up[3]*aE+mz*10
local s,a9,ba,bb=al(ox,oy,oz,-mx*back,-my*back,-mz*back)if s==nil then return nil end
local n=R(s)if n==nil or(n[1]*mx+n[2]*my+n[3]*mz)<O.SNAP then return nil end
return n,a9,ba,bb
end
local n,bd,bf,bg=aJ(O.EDGE_PROBE*k)if n==nil or aJ(O.EDGE_FACE*k)==nil then return nil end
return n,bd,bf,bg
end
G.edge_face=aq
function G.auto_sense(m,aR)
local s=G.auto
local a=m.action
local ev={}ev.air=(a&ACT_FLAG_AIR)~=0
local bp=OF.gravplayer
ev.eligible=a~=0 and(a&ACT_GROUP_MASK)~=ACT_GROUP_CUTSCENE
and not(bp~=nil and bp.RELEASE[a])and m.heldObj==nil
local FW=OF.floorwater
ev.water=(a&ACT_GROUP_MASK)==ACT_GROUP_SUBMERGED
or(a&ACT_FLAG_SWIMMING)~=0
or find_water_level(m.pos.x,m.pos.z)>m.pos.y+100
or(FW~=nil and type(FW.swims)=="function"and FW.swims(m.playerIndex or 0))ev.kicked=a==ACT_WALL_KICK_AIR
ev.kickWindow=a==ACT_AIR_HIT_WALL
or((a==ACT_SOFT_BONK or a==ACT_BACKWARD_AIR_KB)and m.prevAction==ACT_AIR_HIT_WALL and m.wallKickTimer>0)
local bh,bi=M.yaw_dir(m.intendedYaw)
local wx,wy,wz=M.to_world(aR,bh,0,bi)ev.stick={x=wx,y=wy,z=wz,mag=m.intendedMag}ev.aHeld=(m.input&INPUT_A_DOWN)~=0
local aF=G.body_scale()ev.body=aF
ev.airReturn=G.air_return(G.world_factor())if not ev.air or not ev.eligible or ev.water then return ev end
local p=m.pos
ev.wallN=R(m.wall)if ev.wallN~=nil then ev.at={p.x,p.y,p.z}end
if s.lock>0 then return ev end
local g=M.GRAVITY[aR]
local up={-g[1],-g[2],-g[3]}
local bj=G.head_height(m,aF)ev.rising=s.lastVelY>0 and m.vel.y<=0
if ev.rising and ev.aHeld then
local half=bj*0.5
local aG=half+O.CEIL_REACH*math.max(aF,1)
local cs=al(p.x+up[1]*half,p.y+up[2]*half,p.z+up[3]*half,up[1]*aG,up[2]*aG,up[3]*aG)if cs~=nil then
ev.ceilN=R(cs)ev.ceilHang=cs.type==SURFACE_HANGABLE
end
end
if s.lastGrounded and a==ACT_FREEFALL and m.intendedMag>=O.STICK_MAG then
local vx,vy,vz=M.to_world(aR,m.vel.x,0,m.vel.z)
local aK=M.len(vx,vy,vz)if aK>1 then
local n,bk,bl,bn=aq(m,up,vx/aK,vy/aK,vz/aK,math.max(aF,0.3))if n~=nil then ev.edgeN,ev.edgeHit=n,{bk,bl,bn}end
end
end
return ev
end
function G.apply_turn(m,aZ,from,to,why,aL)
local bq=OF.gravplayer
if not OF.util.asks(bq,"convert")then return false end
local g=M.GRAVITY[to]
local p=m.pos
local hx,hy,hz=nil,nil,nil
if aL~=nil then
hx,hy,hz=aL[1],aL[2],aL[3]else
local aI=G.body_scale()
local hb=G.head_height(m,aI)
local U=O.REACH*math.max(aI,1)if why=="ceiling"then U=hb+O.CEIL_REACH*math.max(aI,1)+20 end
local s
s,hx,hy,hz=al(p.x,p.y,p.z,g[1]*U,g[2]*U,g[3]*U)
local fu=M.GRAVITY[from]if s==nil and why=="wall"then
for _,h in ipairs({30,150,hb*0.5})do
s,hx,hy,hz=al(p.x-fu[1]*h,p.y-fu[2]*h,p.z-fu[3]*h,g[1]*U,g[2]*U,g[3]*U)if s~=nil then break end
end
end
local at=G.auto.wallAt
if s==nil and why=="wall"and at~=nil then
for _,h in ipairs({30,150})do
s,hx,hy,hz=al(at[1]-fu[1]*h,at[2]-fu[2]*h,at[3]-fu[3]*h,g[1]*U,g[2]*U,g[3]*U)if s~=nil then break end
end
end
if s==nil then return false end
end
local fg=M.GRAVITY[from]p.x,p.y,p.z=hx-g[1]*4,hy-g[2]*4,hz-g[3]*4
local a2=m.forwardVel
bq.convert(m,from,to)aZ.rep=to
aZ.justChanged=false
set_mario_action(m,ACT_FREEFALL,0)
local lx,_,lz
if why=="edge"then
lx,_,lz=M.to_local(to,fg[1],fg[2],fg[3])else
lx,_,lz=M.to_local(to,-fg[1],-fg[2],-fg[3])end
local yaw=M.yaw_of(lx,lz)if yaw~=nil then
m.faceAngle.y=yaw
local la=aZ.localAngle
if la~=nil then la[2]=yaw end
end
if why=="edge"then
m.forwardVel=a2
else
m.forwardVel=0
m.vel.x,m.vel.z=0,0
end
m.vel.y=-4
m.peakHeight=select(2,M.to_local(to,p.x,p.y,p.z))return true
end
function G.auto_after(m,a3)
local s=G.auto
if not s.on or m.playerIndex~=0 then return end
if OF.gravplanet~=nil and OF.gravplanet.on then return end
local from=a3.rep
local before=s.dir
local a_=G.auto_sense(m,from)s.wallAt=nil
local d,why=G.auto_decide(s,a_)if d~=nil and(why=="wall"or why=="ceiling"or why=="edge")then
if d~=from and G.apply_turn(m,a3,from,d,why,a_.edgeHit)then
G.dir=d
else
s.dir,s.lock=before,0
end
elseif d~=nil then
G.dir=d
end
s.lastVelY=d==nil and m.vel.y or 0
s.lastGrounded=not a_.air
end
function G.auto_switch(on)
local s=G.auto
if s.on==on then return end
s.on=on
s.dir=DOWN
s.lock,s.pending,s.airFrames=0,nil,0
s.lastVelY,s.lastGrounded=0,true
end
G.autoStoodDown=0
G.autoStoodWhere=nil
function G.auto_still_on()if G.auto_in_force()then return true end
G.autoStoodDown=G.autoStoodDown+1
G.autoStoodWhere=G.where_line()G.auto_switch(false)G.dir=G.wanted_dir()return false
end
function G.where_line()
local a0,mods=OF.groups,N()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local function ai(t,name,...)if not OF.util.asks(t,name)then return"?"end
local ok,v=pcall(t[name],...)return ok and tostring(v)or"err"end
return string.format("grp=%s free=%s held=%s back=%s dress=%s lends=%s/%s ag=%s gs=%s l%s a%s",ai(a0,"mine"),ai(a0,"free_here"),ai(a0,"held"),ai(a0,"returning"),ai(mods,"round_text"),ai(a0,"lends","of_gravity.lua"),ai(a0,"lends","of_modifiers.lua"),ai(mods,"in_force",G.AUTO_KEY),ai(mods,"in_force",G.KEY),np~=nil and tostring(np.currLevelNum)or"?",np~=nil and tostring(np.currAreaIndex)or"?")end
function G.diag_lines()
local s,mv=G.auto,OF.moves
local function aM(key)if not OF.util.asks(mv,"in_force")then return"?"end
local ok,v=pcall(mv.in_force,key)return ok and tostring(v)or"err"end
return{"grav: "..G.where_line(),string.format("grav: auto on=%s dir=%s live=%s dir=%s level=%s mine=%s pad=%s hold=%s moon=%s",tostring(s.on),tostring(s.dir),tostring(G.live),tostring(G.dir),tostring(G.myLevel),tostring(G.mine),tostring(G.padDir),tostring(G.autoHold),tostring(OF.gravplanet~=nil and OF.gravplanet.on)),string.format("grav: wall run=%s wall climb=%s stood down=%d last: %s",aM("wallrun"),aM("wallclimb"),G.autoStoodDown,tostring(G.autoStoodWhere or"never")),}end
function G.set_cam_rotate(on)G.cfg.camRotate=on and true or false
if OF.util.asks(OF.util,"store_bool")then OF.util.store_bool(G.CAM_STORE,G.cfg.camRotate)end
return G.cfg.camRotate
end
function G.reset_screen()if G.cfg.camRotate==true then return false end
G.set_cam_rotate(true)return true
end
local function aA(key,default)if not OF.util.asks(OF.util,"stored")then return default end
local v=OF.util.stored(key,"")if v==true or v=="true"or v=="1"then return true end
if v==false or v=="false"or v=="0"then return false end
return default
end
function G.load_settings()G.cfg.camRotate=aA(G.CAM_STORE,true)end
function G.rank()return OF.modifiers~=nil and OF.modifiers.ROW_RANK or"twists"end
function G.reset_page()
local lobby=true
if OF.util.asks(OF.cheats,"reset_keys")then lobby=OF.cheats.reset_keys(OF.cheats.drawn_keys("gravity"))end
if OF.util.asks(OF.modifiers,"reset_keys")then
lobby=OF.modifiers.reset_keys({G.KEY,G.AUTO_KEY})and lobby
end
if G.cfg.camRotate~=true then G.set_cam_rotate(true)end
if lobby then return true,"Gravity: the lobby's back to its defaults, your own boxes off."end
return true,"Gravity: your own boxes off - the lobby's ask a higher rank."end
function G.build_page(panel)
local rows={}
local mods=OF.modifiers
if panel.page_reset_row~=nil then
table.insert(rows,panel.page_reset_row("gravity",G.reset_page))end
table.insert(rows,panel.label_row(OF.lang.t("How hard everybody falls, and which way gravity pulls.")))if OF.util.asks(OF.cheats,"page_rows")then
for _,r in ipairs(OF.cheats.page_rows(panel,"gravity"))do table.insert(rows,r)end
end
local entry=mods~=nil and mods.BY_KEY[G.KEY]or nil
if entry~=nil then table.insert(rows,mods.two_box_row(panel,entry))end
local auto=mods~=nil and mods.BY_KEY[G.AUTO_KEY]or nil
if auto~=nil then
table.insert(rows,mods.two_box_row(panel,auto))if(mods.level(G.AUTO_KEY)or 0)>0 then
table.insert(rows,panel.label_row(OF.lang.t("Hit a wall holding the stick toward it, or bump a ceiling holding A. A wall kick still kicks.")))end
end
if mods~=nil and mods.round_holds()then
table.insert(rows,panel.label_row(
OF.lang.t("A round has these - the settings come back after it.")))end
table.insert(rows,panel.back_row())return rows
end
hook_event(HOOK_UPDATE,function()G.update()end,{group="FREE",lend="of_gravity.lua"})hook_event(HOOK_ON_DEATH,function(m)G.on_death(m)end,{group="FREE",lend="of_gravity.lua"})hook_event(HOOK_ON_PLAYER_DISCONNECTED,function()if G.live then G.count_remote()end
end,{group="FREE",lend="of_gravity.lua"})hook_event(HOOK_ON_PLAYER_CONNECTED,function()G.count_remote()end,{group="FREE",lend="of_gravity.lua"})for i=1,MAX_PLAYERS-1 do
hook_on_sync_table_change(gPlayerSyncTable[i],G.ROW,i,function()G.count_remote()end)end
hook_event(HOOK_ON_MODS_LOADED,function()G.load_settings()if OF.net~=nil and type(OF.net.on_fenced)=="function"then
OF.net.on_fenced("gravity swap recount",function()G.count_remote()end)end
end,{group="FREE",lend="of_gravity.lua"})
function G.ready()return type(G.build_page)=="function"end
