OF=OF or{}
OF.gm_neonwake=OF.gm_neonwake or{}
local G=OF.gm_neonwake
local K={}
G.K=K
K.KEY="neonwake"
K.ROLE_RIDE="riding"
K.ROLE_OUT="out"
K.ARENA_KEY="ofM_NwArena"
K.OUT_KEY="ofNwOut"
K.CLAIM="ofNwHit"
K.CLAIM_GAP=3
K.CLAIM_FRESH=1.5
K.CLAIM_GIVE,K.CLAIM_SLACK,K.CLAIM_AHEAD=14,160,6
K.CLAIM_NEAR=2
K.TRACE=45
K.SPEEDS={normal=45,slow=36,fast=56}
K.TURN_DELAY=3
K.TURN_COST=0.05
K.RECOVER=1.2
K.FREE_RATE=0x444
K.FLICK_ON,K.FLICK_OFF=40,22
K.STICK_ON,K.STICK_LEAD=40,14
K.WAYS={up=0x8000,down=0,left=0xC000,right=0x4000}
K.CAM_UP,K.CAM_BACK,K.CAM_LEAD=6600,1160,860
K.CAM_EASE,K.CAM_ZOOM=0.22,0.06
K.CAM_FIT,K.CAM_MOST=1.15,30000
K.CAM_SPEEDS={0.3,0.3,0.8,0.3}
K.BOOST,K.BRAKE=1.5,0.6
K.BOOST_DRAIN,K.BRAKE_DRAIN,K.REFILL=1/45,1/90,1/180
K.REFILL_WAIT=15
K.GRIND_NEAR,K.GRIND_FAR,K.GRIND_MAX=80,300,0.4
K.GRIND_EVERY=3
K.BODY=40
K.BODY_UP=60
K.RUBBER_BASE,K.RUBBER_MAX,K.RUBBER_REFILL=4,8,90
K.WALL_H,K.WALL_ALPHA=250,255
K.CHUNK_POINTS=400
K.CHUNK_SECONDS=2
K.FADE_SECONDS=1.5
K.CORNER_SKIP=160
K.BEND_DROP,K.BEND_RUN=60,400
K.FREE_BEND,K.FREE_EVERY=0x200,6
K.SEND_RATE,K.SEND_BURST=6,12
K.ARENA_BASE,K.ARENA_PER=4400,846
K.SIZES={normal=1,small=0.8,large=1.25}
K.RING_MIN=900
K.SHRINK_AFTER_SECONDS,K.SHRINK_SECONDS=90,75
K.SPAWN_SHARES={0.55,0.45,0.35,0.25,0.15}
K.SPAWN_REACH=600
K.FALL_DROP=1200
K.GHOST_SECONDS=1
K.GO_HOLD=1
K.HORIZON=0.5
K.TIE=0.05
K.WALL_LIFE={endless=0,long=16,mid=12,short=8,snake=4}
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function X(a)return math.sin((a or 0)*math.pi/0x8000)end
local function ad(a)return math.cos((a or 0)*math.pi/0x8000)end
local function bd(a)return math.floor(a or 0)&0xFFFF end
G.sins,G.coss=X,ad
function G.now()
local modes=OF.gamemodes
return modes~=nil and modes.since_start~=nil and modes.since_start()or 0
end
function G.my_global()
local bS=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
return bS~=nil and bS.globalIndex or 0
end
function G.local_of(aC)
for i=0,(MAX_PLAYERS or 16)-1 do
local bD=gNetworkPlayers[i]
if bD~=nil and bD.connected and bD.globalIndex==aC then return i end
end
return nil
end
function G.seg_dist(x,z,bE,bF,b4,b5)
local dx,dz=b4-bE,b5-bF
local l2=dx*dx+dz*dz
local t=0
if l2>0 then t=math.max(0,math.min(1,((x-bE)*dx+(z-bF)*dz)/l2))end
local b6,b7=bE+dx*t,bF+dz*t
return math.sqrt((x-b6)^2+(z-b7)^2)
end
K.RIDE=at_load("allocate_mario_action",ACT_GROUP_MOVING|ACT_FLAG_MOVING)
K.AIR=at_load("allocate_mario_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR)
if OF.boardride~=nil and K.RIDE~=nil and K.AIR~=nil then
OF.boardride.EXTRA=OF.boardride.EXTRA or{}
OF.boardride.EXTRA[K.RIDE]=true
OF.boardride.EXTRA[K.AIR]=true
end
function G.on_ride(m)
return m~=nil and K.RIDE~=nil and(OF.act.of(m)==K.RIDE or OF.act.of(m)==K.AIR)
end
local me={}
G.me=me
local J={}
G.seen=J
function G.forget()
me.heading,me.speed,me.energy,me.refillWait=0,0,1,0
me.rubber,me.turnAt,me.frame,me.armed=K.RUBBER_MAX,-100,0,true
me.turnWant,me.boost,me.brake,me.steer=0,false,false,0
me.way=nil
me.chunks,me.pending={},{}
me.legYaw,me.lineX,me.lineZ,me.legAt=0,nil,nil,0
me.crashed,me.started,me.held,me.spot=nil,false,false,nil
me.crashWant=nil
me.wallWant,me.fadeAt,me.faded=false,nil,false
me.tokens,me.tokenAt=K.SEND_BURST,0
me.grind,me.grindAt=0,0
me.groundY=nil
J.newest,J.handles,J.outs,J.left={},{},{},nil
J.closingSaid,J.finalSaid=false,false
J.slots,J.slotN={},0
me.claimSeq,me.claimAt,J.claims=0,-100,{}
me.trace,me.traceN={},0
end
G.forget()
function G.speed_base()
return K.SPEEDS[OF.gamemodes.option_now("speed")or"normal"]or K.SPEEDS.normal
end
function G.free_steering()
return false
end
function G.stick_way(sx,sy,aT)
local bG,bH=math.abs(sx or 0),math.abs(sy or 0)
if bG<K.STICK_ON and bH<K.STICK_ON then return nil end
local across=(sx or 0)>0 and"right"or"left"
local a1=(sy or 0)>0 and"up"or"down"
if bG>=bH+K.STICK_LEAD then return across end
if bH>=bG+K.STICK_LEAD then return a1 end
if aT==across or aT==a1 then return aT end
return nil
end
function G.turn_to(heading,way)
local want=way~=nil and K.WAYS[way]or nil
if want==nil then return 0 end
local d=((want-(heading or 0))%0x10000+0x2000)//0x4000%4
if d==1 then return 1 end
if d==3 then return-1 end
return 0
end
G.camAt=nil
G.camLent=false
local function P(a2,x,y,z)
if a2==nil then return end
a2.x,a2.y,a2.z=x,y,z
end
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
function G.lens_goal(a)
local m=gMarioStates[0]
if OF.gamemodes.role(0)==K.ROLE_RIDE and m~=nil and m.pos~=nil and OF.util.can_play(0)then
local bf=me.started and K.CAM_LEAD or 0
return m.pos.x+X(me.heading or 0)*bf,a.y,m.pos.z+ad(me.heading or 0)*bf,
K.CAM_UP,K.CAM_BACK
end
local r=G.ring_radius(a,G.now())or a.r or K.ARENA_BASE
local up=math.max(K.CAM_UP,math.min(K.CAM_MOST,r*K.CAM_FIT/math.tan(math.rad(22.5))))
return a.x,a.y,a.z,up,K.CAM_BACK*up/K.CAM_UP
end
function G.hold_the_camera()
local s=gLakituState
local a=G.arena()
local aU=OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()
if s==nil or s.pos==nil or a==nil or aU or not G.in_room(0)
or(OF.util.asks(OF.util,"hands_on")and OF.util.hands_on()~=nil)
or(OF.util.asks(OF.util,"round_screen")and not OF.util.round_screen())then
G.let_the_camera_go()
return nil
end
if not G.camLent and OF.util.asks(OF.util,"lend_free_cam")then
OF.util.lend_free_cam(K.KEY)
G.camLent=true
end
local fx,fy,fz,up,back=G.lens_goal(a)
local at=G.camAt
if at==nil then
at={x=fx,z=fz,up=up,back=back}
G.camAt=at
OF.util.optional("skip_camera_interpolation",nil)
else
at.x=at.x+(fx-at.x)*K.CAM_EASE
at.z=at.z+(fz-at.z)*K.CAM_EASE
at.up=at.up+(up-at.up)*K.CAM_ZOOM
at.back=at.back+(back-at.back)*K.CAM_ZOOM
end
local bI,py,bJ=at.x,fy+at.up,at.z+at.back
P(s.pos,bI,py,bJ)
P(s.curPos,bI,py,bJ)
P(s.goalPos,bI,py,bJ)
P(s.focus,at.x,fy,at.z)
P(s.curFocus,at.x,fy,at.z)
P(s.goalFocus,at.x,fy,at.z)
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
s.yaw=0
return py
end
function G.wall_life(bg,pick)
pick=pick or OF.gamemodes.option_now("walls")or"auto"
if pick=="auto"then return(bg or 2)>=9 and K.WALL_LIFE.mid or 0 end
return K.WALL_LIFE[pick]or 0
end
function G.fades()
return OF.gamemodes.option_now("crashed")~="stay"
end
K.ARENA_LEAST=3600
function G.radius_for(bh,pick)
local n=math.max(2,math.min(16,bh or 2))
local full=K.ARENA_BASE+K.ARENA_PER*4
local r=math.max(K.ARENA_LEAST,full*math.sqrt(n/16))
return math.floor(r*(K.SIZES[pick or"normal"]or 1)+0.5)
end
local N={packed=nil,value=nil,round=nil}
function G.arena()
local ae=gGlobalSyncTable[K.ARENA_KEY]
if type(ae)~="string"or ae==""then return nil end
if ae~=N.packed then
local f={}
for word in string.gmatch(ae,"%S+")do f[#f+1]=tonumber(word)end
N.packed,N.value,N.round=ae,nil,nil
if#f>=8 then
N.round=f[1]
N.value={x=f[2],y=f[3],z=f[4],r=f[5],n=f[6],level=f[7],area=f[8]}
end
end
if N.value==nil then return nil end
local round=OF.packet_round~=nil and OF.packet_round()or N.round
if N.round~=round then return nil end
return N.value
end
function G.in_room(aJ)
local a=G.arena()
local bK=gNetworkPlayers[aJ or 0]
if a==nil or bK==nil then return false end
return bK.currLevelNum==a.level and bK.currAreaIndex==a.area
end
function G.ring_radius(a,t)
if a==nil then return nil end
local least=math.min(K.RING_MIN,a.r)
local over=math.max(0,(t or 0)-K.SHRINK_AFTER_SECONDS)
return math.max(least,a.r-over*(a.r-least)/K.SHRINK_SECONDS)
end
function G.inside(a,x,z,bi,t)
local h=G.ring_radius(a,t or G.now())-(bi or 0)
return math.abs(x-a.x)<h and math.abs(z-a.z)<h
end
function G.publish_arena(bL)
if not(OF.util.is_host()or OF.util.publishHeld~=nil)then return false end
if OF.util.is_host()and OF.gamemodes.room_by_lead()then return false end
if G.arena()~=nil then return true end
local here=OF.gamemodes.here_place(0)
if here==nil or here.level==nil then return false end
local aj=OF.gamemodes.round_place()
if aj==nil and not bL then return false end
local anchor=OF.gamemodes.round_anchor~=nil and OF.gamemodes.round_anchor()or 0
local bB=gNetworkPlayers[anchor or 0]
if bB==nil or bB.currAreaSyncValid==false then return false end
if aj~=nil and(aj.level~=here.level or(aj.area or 1)~=(here.area or 1))then return false end
local aS=#G.riders()
local r=G.radius_for(aS,OF.gamemodes.option_now("size"))
local y=here.y
local bM=OF.util.optional("find_floor_height",nil,here.x,here.y+200,here.z)
if type(bM)=="number"and bM>-10000 then y=bM end
local round=OF.packet_round~=nil and OF.packet_round()or 0
OF.util.publish(K.ARENA_KEY,string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",
round,here.x,y,here.z,r,math.max(2,aS),here.level,here.area or 1))
return true
end
function G.riders()
local list={}
for _,entry in ipairs(OF.util.connected_players())do
local role=OF.gamemodes.role(entry.localIndex)
if role==K.ROLE_RIDE or role==K.ROLE_OUT then list[#list+1]=entry.np.globalIndex end
end
table.sort(list)
if OF.gamemodes.turned~=nil then list=OF.gamemodes.turned(list,44)end
return list
end
function G.axis_yaw(dx,dz)
if math.abs(dx)>=math.abs(dz)then return dx>=0 and 0x4000 or 0xC000 end
return dz>=0 and 0 or 0x8000
end
function G.spot_for(aD,a)
a=a or G.arena()
if a==nil then return nil end
local list=G.riders()
local bj,n=1,math.max(1,#list)
for i,b8 in ipairs(list)do if b8==aD then bj=i end end
local turn=((OF.gamemodes.round_seed~=nil and OF.gamemodes.round_seed()or 0)%360)*math.pi/180
local a3=turn+(bj-1)*2*math.pi/n
local cx,cz=math.cos(a3),math.sin(a3)
local yaw=G.axis_yaw(-cz,cx)
for _,share in ipairs(K.SPAWN_SHARES)do
local x,z=a.x+cx*a.r*share,a.z+cz*a.r*share
local bw=OF.util.optional("find_floor_height",nil,x,a.y+K.SPAWN_REACH,z)
if type(bw)=="number"and bw>-10000 and math.abs(bw-a.y)<=K.SPAWN_REACH then
return{x=x,y=bw,z=z,yaw=yaw}
end
end
return{x=a.x+cx*120,y=a.y,z=a.z+cz*120,yaw=yaw}
end
K.NEON={
{0,240,255},{255,40,200},{255,200,0},{60,255,90},
{255,90,30},{120,90,255},{255,255,255},{0,140,255},
{200,255,0},{255,0,80},{0,255,190},{255,150,220},
{160,0,255},{255,230,140},{0,200,90},{255,120,0},
}
function G.colour_of(ak)
if OF.teams~=nil and OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then
local r,g,b=OF.teams.color_of(ak)
return{r=r or 255,g=g or 255,b=b or 255}
end
local bT=gNetworkPlayers[ak or 0]
local b9=bT~=nil and bT.globalIndex or 0
local c=K.NEON[(b9%#K.NEON)+1]
return{r=c[1],g=c[2],b=c[3]}
end
function G.colour_slot(bU)
J.slots=J.slots or{}
if J.slots[bU]==nil then
for _,other in ipairs(G.riders())do
if J.slots[other]==nil then
J.slotN=(J.slotN or 0)+1
J.slots[other]=J.slotN
end
end
end
return J.slots[bU]or 1
end
K.DECK_RGB={red={230,40,40},blue={40,90,230},green={40,200,70},
yellow={240,220,40},purple={150,60,210},orange={245,140,30}}
K.DECK_ORDER={"red","blue","green","yellow","purple","orange"}
function G.deck_for(aK)
local c=G.colour_of(aK)
local best,a4="red",math.huge
for _,key in ipairs(K.DECK_ORDER)do
local d=K.DECK_RGB[key]
local bk=(c.r-d[1])^2+(c.g-d[2])^2+(c.b-d[3])^2
if bk<a4 then best,a4=key,bk end
end
return best
end
function G.spend(n)
local f=me.frame
me.tokens=math.min(K.SEND_BURST,me.tokens+(f-me.tokenAt)*K.SEND_RATE/30)
me.tokenAt=f
if me.tokens<n then return false end
me.tokens=me.tokens-n
return true
end
local function T()return me.chunks[#me.chunks]end
function G.start_chunk(p)
local ca=OF.terrain
if ca==nil or type(ca.wall)~="function"then return false end
local ok,h=ca.wall({{x=p.x,y=p.y,z=p.z}},K.WALL_H,
{color=G.colour_of(0),alpha=K.WALL_ALPHA,solid=true})
if not ok or h==nil then return false end
me.chunks[#me.chunks+1]={h=h,born=G.now(),pts={{x=p.x,y=p.y,z=p.z}}}
me.pending={}
return true
end
function G.extend(p)
local c=T()
if c==nil then return false end
if#c.pts>=K.CHUNK_POINTS then
local ok=OF.terrain.wall_extend(c.h,p.x,p.y,p.z)
if ok==false then return false end
c.pts[#c.pts+1]={x=p.x,y=p.y,z=p.z}
c.closedAt=G.now()
return G.start_chunk(p)
end
local ok=OF.terrain.wall_extend(c.h,p.x,p.y,p.z)
if ok==false then return false end
local q={x=p.x,y=p.y,z=p.z}
c.pts[#c.pts+1]=q
me.pending[#me.pending+1]=q
return true
end
function G.settle_pending()
local c=T()
if c==nil or#me.pending==0 then return end
local aL=OF.terrain.wall_info(c.h)
if aL==nil or aL.last==nil then return end
for i=#me.pending,1,-1 do
local p=me.pending[i]
if math.abs(p.x-aL.last.x)<2 and math.abs(p.z-aL.last.z)<2 then
for _=1,i do table.remove(me.pending,1)end
return
end
end
end
function G.age_chunks(m)
local bl=G.wall_life(J.riders0)
if bl<=0 then return end
local now=G.now()
local c=T()
if c~=nil and now-c.born>=K.CHUNK_SECONDS and G.spend(2)then
local p={x=m.pos.x,y=m.pos.y,z=m.pos.z}
G.extend(p)
c.closedAt=now
G.start_chunk(p)
end
local first=me.chunks[1]
if first~=nil and first.closedAt~=nil and now-first.closedAt>=bl and G.spend(1)then
OF.terrain.remove(first.h)
table.remove(me.chunks,1)
end
end
function G.fade_walls()
if me.faded or me.fadeAt==nil or G.now()<me.fadeAt then return end
for i=#me.chunks,1,-1 do
if not G.spend(1)then return end
OF.terrain.remove(me.chunks[i].h)
table.remove(me.chunks,i)
end
me.faded=true
end
function G.note_walls()
local cb=OF.terrain
if cb==nil or type(cb.wall_list)~="function"then return end
for _,w in ipairs(cb.wall_list())do
if not J.handles[w.h]then
J.handles[w.h]=true
J.newest[w.owner]=w.h
end
end
end
function G.head_points(am,m,free)
local px,py,pz=m.pos.x,m.pos.y,m.pos.z
if free or math.abs(px-am.x)<30 or math.abs(pz-am.z)<30 then
return{{x=px,y=py,z=pz}}
end
local yaw=m.faceAngle.y or 0
local corner
if math.abs(X(yaw))>=math.abs(ad(yaw))then
corner={x=am.x,y=(am.y+py)/2,z=pz}
else
corner={x=px,y=(am.y+py)/2,z=am.z}
end
return{corner,{x=px,y=py,z=pz}}
end
function G.heads_frame()
G.note_walls()
local aM={}
local free=G.free_steering()
local aV=G.my_global()
for _,entry in ipairs(OF.util.connected_players())do
local i,bN=entry.localIndex,entry.np
local h=J.newest[bN.globalIndex]
local bn=OF.gamemodes.role(i)==K.ROLE_RIDE and G.on_ride(gMarioStates[i])
if h~=nil then
local aq=OF.terrain.wall_info(h)
if aq~=nil and aq.last~=nil and bn and G.in_room(i)then
local ao
if bN.globalIndex==aV then
ao={}
for _,p in ipairs(me.pending)do ao[#ao+1]=p end
local m=gMarioStates[0]
ao[#ao+1]={x=m.pos.x,y=m.pos.y,z=m.pos.z}
else
ao=G.head_points(aq.last,gMarioStates[i],free)
end
OF.terrain.wall_head(h,ao)
aM[bN.globalIndex]={from=aq.last,pts=ao}
elseif aq~=nil then
OF.terrain.wall_head(h,nil)
end
end
end
J.heads=aM
return aM
end
function G.hit_at(x,y,z)
local a=G.arena()
if a~=nil and not G.inside(a,x,z,K.BODY)then return"ring",-1 end
local ai=G.my_global()
local h,owner=OF.terrain.wall_touch(x,nil,z,K.BODY,
function(_,o)return o==ai end)
if h~=nil then return"wall",owner end
for bV,bo in pairs(J.heads or{})do
if bV~=ai then
local from=bo.from
for _,p in ipairs(bo.pts)do
if G.seg_dist(x,z,from.x,from.z,p.x,p.z)<K.BODY then return"wall",bV end
from=p
end
end
end
local corner=nil
local c=T()
if c~=nil then corner=c.pts[#c.pts]end
local aN=corner~=nil and(x-corner.x)^2+(z-corner.z)^2<K.CORNER_SKIP^2
for _,ch in ipairs(me.chunks)do
for i=1,#ch.pts-1 do
local p,q=ch.pts[i],ch.pts[i+1]
local skip=aN and math.abs(q.x-corner.x)<1 and math.abs(q.z-corner.z)<1
if not skip and G.seg_dist(x,z,p.x,p.z,q.x,q.z)<K.BODY then return"own",ai end
end
end
return nil
end
function G.grind_share(m)
local b3=OF.terrain
local x,y,z=m.pos.x,m.pos.y+K.BODY_UP,m.pos.z
local aW=G.my_global()
local c=T()
local skip=function(h,o,i)
if o~=aW then return false end
if c==nil or h~=c.h then return false end
local bp=b3.wall_info(h)
return bp~=nil and i>=bp.n-1
end
if b3.wall_touch(x,y,z,K.GRIND_NEAR,skip)~=nil then return 1 end
local bW=(K.GRIND_NEAR+K.GRIND_FAR)/2
if b3.wall_touch(x,y,z,bW,skip)~=nil then return 0.5 end
if b3.wall_touch(x,y,z,K.GRIND_FAR,skip)~=nil then return 0.2 end
return 0
end
function G.note_trace(m)
local n=me.traceN%K.TRACE+1
local p=me.trace[n]
if p==nil then
p={}
me.trace[n]=p
end
p.x,p.z=m.pos.x,m.pos.z
me.traceN=me.traceN+1
end
function G.on_my_light(x,z,a5)
local m=gMarioStates[0]
for ci,cc in ipairs(me.chunks)do
local aE=cc.pts
for i=1,#aE-1 do
local p,q=aE[i],aE[i+1]
if G.seg_dist(x,z,p.x,p.z,q.x,q.z)<a5 then return true end
end
if ci==#me.chunks and me.crashed==nil and m~=nil and#aE>=1 then
local p=aE[#aE]
local dx,dz=m.pos.x-p.x,m.pos.z-p.z
local bq=math.sqrt(dx*dx+dz*dz)
local keep=bq-K.BODY*K.CLAIM_NEAR
if keep>0 then
local ex,ez=p.x+dx*keep/bq,p.z+dz*keep/bq
if G.seg_dist(x,z,p.x,p.z,ex,ez)<a5 then return true end
end
end
end
return false
end
function G.claim_frame()
if me.frame-me.claimAt<K.CLAIM_GAP or#me.chunks==0 or me.faded then return nil end
if G.now()<(me.goAt or 0)+K.GO_HOLD+K.GHOST_SECONDS then return nil end
for _,entry in ipairs(OF.util.connected_players())do
local i,bX=entry.localIndex,entry.np
local o=gMarioStates[i]
if i~=0 and o~=nil and OF.gamemodes.role(i)==K.ROLE_RIDE and G.on_ride(o)and G.in_room(i)
and G.on_my_light(o.pos.x,o.pos.z,K.BODY)then
me.claimSeq,me.claimAt=me.claimSeq+1,me.frame
local round=OF.packet_round~=nil and OF.packet_round()or 0
OF.util.publish_row(0,K.CLAIM,string.format("%.0f %.0f %.0f %.2f %.0f %.0f",round,me.claimSeq,
bX.globalIndex,G.now(),o.pos.x,o.pos.z))
return bX.globalIndex
end
end
return nil
end
function G.on_light_of(gi,x,z,aO)
local cd=OF.terrain
if cd~=nil and type(cd.wall_touch)=="function"
and cd.wall_touch(x,nil,z,aO,function(_,o)return o~=gi end)~=nil then
return true
end
local aX=J.heads~=nil and J.heads[gi]or nil
if aX~=nil then
local from=aX.from
for _,p in ipairs(aX.pts)do
if G.seg_dist(x,z,from.x,from.z,p.x,p.z)<aO then return true end
from=p
end
end
local li=G.local_of(gi)
local o=li~=nil and gMarioStates[li]or nil
if o~=nil and G.on_ride(o)then
local a6=G.speed_base()*K.BOOST*K.CLAIM_AHEAD
local yaw=o.faceAngle.y or 0
local ce,cf=o.pos.x+X(yaw)*a6,o.pos.z+ad(yaw)*a6
if G.seg_dist(x,z,o.pos.x,o.pos.z,ce,cf)<aO then return true end
end
return false
end
function G.claim_holds(cg,cj,ck)
local near,bx=K.BODY+K.CLAIM_SLACK,K.BODY+K.CLAIM_GIVE
local n=math.min(me.traceN,K.TRACE)
for k=1,n do
local p=me.trace[k]
if p~=nil and(p.x-cj)^2+(p.z-ck)^2<=near*near and G.on_light_of(cg,p.x,p.z,bx)then
return true
end
end
return false
end
function G.claims_on_me()
local round=OF.packet_round~=nil and OF.packet_round()or 0
local aY=G.my_global()
local now=G.now()
local found=nil
for _,entry in ipairs(OF.util.connected_players())do
local i,bz=entry.localIndex,entry.np
local row=i~=0 and gPlayerSyncTable[i]or nil
local av=row~=nil and row[K.CLAIM]or nil
if type(av)=="string"and av~=""and J.claims[bz.globalIndex]~=av then
J.claims[bz.globalIndex]=av
local r,_,br,at,x,z=string.match(av,
"^(%-?%d+) (%d+) (%d+) (%-?[%d%.]+) (%-?%d+) (%-?%d+)$")
if found==nil and tonumber(r)==round and tonumber(br)==aY and tonumber(at)~=nil
and math.abs(now-tonumber(at))<=K.CLAIM_FRESH
and G.claim_holds(bz.globalIndex,tonumber(x),tonumber(z))then
found=bz.globalIndex
end
end
end
return found
end
K.CAUSE_TEXT={wall="Hit a wall of light",own="Hit your own wall",ring="Hit the arena's edge",
level="Crashed into the level",fall="Fell off the arena"}
function G.crash(m,ap,ag)
if me.crashed~=nil then return false end
local stamp=G.now()
me.crashed={stamp=stamp,cause=ap,killer=ag or-1}
OF.util.publish_row(0,K.OUT_KEY,string.format("%.3f %.0f %s",stamp,ag or-1,ap))
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
OF.gamemodes.set_role(0,K.ROLE_OUT)
if G.fades()then me.fadeAt=stamp+K.FADE_SECONDS end
if m~=nil and m.pos~=nil then
if OF.util.asks(OF.arms,"boom_picture")then OF.arms.boom_picture(m.pos.x,m.pos.y,m.pos.z)end
if set_mario_action~=nil then set_mario_action(m,ACT_HARD_BACKWARD_AIR_KB or ACT_FREEFALL,0)end
end
if OF.util.asks(OF.hud,"banner")then
local why=K.CAUSE_TEXT[ap]or K.CAUSE_TEXT.wall
if ap=="wall"and ag~=nil and ag>=0 then
local bY=G.local_of(ag)
if bY~=nil then why=OF.lang.fill("Hit @'s wall",gNetworkPlayers[bY].name)end
end
OF.hud.banner("out",OF.lang.t("CRASHED"),OF.lang.t(why))
end
return true
end
function G.rubber_cap()
local bs=OF.gamemodes.hazard_one_way~=nil and OF.gamemodes.hazard_one_way()or 0
return math.min(K.RUBBER_MAX,K.RUBBER_BASE+math.ceil((bs or 0)*30))
end
function G.speed_now(m)
local base=G.speed_base()
if me.boost and me.energy>0 then
me.energy=math.max(0,me.energy-K.BOOST_DRAIN)
base=base*K.BOOST
me.refillWait=K.REFILL_WAIT
elseif me.brake and me.energy>0 then
me.energy=math.max(0,me.energy-K.BRAKE_DRAIN)
base=base*K.BRAKE
me.refillWait=K.REFILL_WAIT
elseif me.refillWait>0 then
me.refillWait=me.refillWait-1
else
me.energy=math.min(1,me.energy+K.REFILL)
end
if me.frame-me.grindAt>=K.GRIND_EVERY then
me.grindAt=me.frame
me.grind=G.grind_share(m)
end
base=base*(1+K.GRIND_MAX*me.grind)
if me.speed<=0 then me.speed=base end
if me.speed<base then me.speed=math.min(base,me.speed+K.RECOVER)else me.speed=base end
return me.speed
end
function G.steer(m)
if G.free_steering()then
local turn=math.floor(-(me.steer or 0)/64*K.FREE_RATE)
if turn~=0 then me.heading=bd(me.heading+turn)end
local bO=math.abs(((me.heading-me.legYaw+0x8000)&0xFFFF)-0x8000)
if bO>K.FREE_BEND and me.frame-me.legAt>=K.FREE_EVERY and G.spend(1)then
G.extend({x=m.pos.x,y=m.pos.y,z=m.pos.z})
me.legYaw,me.legAt=me.heading,me.frame
end
return
end
if me.turnWant==0 or me.frame-me.turnAt<K.TURN_DELAY then return end
if not G.spend(1)then return end
local p={x=m.pos.x,y=m.pos.y,z=m.pos.z}
G.extend(p)
me.heading=bd(me.heading+me.turnWant*0x4000)
me.turnWant,me.turnAt=0,me.frame
me.speed=me.speed*(1-K.TURN_COST)
me.legYaw,me.legAt=me.heading,me.frame
G.hold_line(m)
end
function G.hold_line(m)
if G.free_steering()then
me.lineX,me.lineZ=nil,nil
return
end
if math.abs(X(me.heading))>0.5 then
me.lineX,me.lineZ=nil,m.pos.z
else
me.lineX,me.lineZ=m.pos.x,nil
end
end
function G.bend(m)
local c=T()
if c==nil then return end
local aZ=c.pts[#c.pts]
local run=math.sqrt((m.pos.x-aZ.x)^2+(m.pos.z-aZ.z)^2)
if run>=K.BEND_RUN and math.abs(m.pos.y-aZ.y)>K.BEND_DROP and G.spend(1)then
G.extend({x=m.pos.x,y=m.pos.y,z=m.pos.z})
end
end
function G.ride_frame(m,bC)
local a=G.arena()
if not me.started or me.crashed~=nil then
m.vel.x,m.vel.z,m.forwardVel=0,0,0
return
end
G.settle_pending()
if G.now()<(me.goAt or 0)+K.GO_HOLD then
m.vel.x,m.vel.z,m.forwardVel=0,0,0
m.faceAngle.y=me.heading
return
end
if not bC then G.steer(m)end
local speed=G.speed_now(m)
m.faceAngle.y=me.heading
local dx,dz=X(me.heading),ad(me.heading)
local bA=G.now()<(me.goAt or 0)+K.GO_HOLD+K.GHOST_SECONDS
local O,aw=nil,nil
if not bA then
local aF=math.max(1,math.ceil(speed/60))
for k=1,aF do
local s=speed*k/aF
O,aw=G.hit_at(m.pos.x+dx*s,m.pos.y,m.pos.z+dz*s)
if O~=nil then break end
local a_=G.nose()
if a_>0 then
O,aw=G.hit_at(m.pos.x+dx*(s+a_),m.pos.y,m.pos.z+dz*(s+a_))
if O~=nil then break end
end
end
if O==nil and a~=nil and m.pos.y<a.y-K.FALL_DROP then O="fall"end
end
if O~=nil then
if O~="fall"and me.rubber>=1 then
me.rubber=me.rubber-1
m.vel.x,m.vel.z=0,0
m.forwardVel=0
me.speed=me.speed*0.5
return
end
me.crashWant={cause=O,killer=aw}
return
end
me.rubber=math.min(G.rubber_cap(),me.rubber+K.RUBBER_MAX/K.RUBBER_REFILL)
m.vel.x,m.vel.z=dx*speed,dz*speed
m.forwardVel=speed
m.slideVelX,m.slideVelZ=m.vel.x,m.vel.z
if not bC then G.age_chunks(m)end
G.note_trace(m)
end
K.STEEP,K.CLIMB=0.6,40
function G.after_step(m,aG,bP)
if me.lineX~=nil then m.pos.x=me.lineX end
if me.lineZ~=nil then m.pos.z=me.lineZ end
local floor=m.floor
local ny=floor~=nil and floor.normal~=nil and floor.normal.y or 1
if(bP or 0)>K.CLIMB or ny<K.STEEP then aG,m.wall=true,nil end
if aG and me.started and me.crashed==nil then
local w=m.wall
local n=w~=nil and w.normal or nil
local into=n~=nil and((n.x or 0)*X(me.heading)+(n.z or 0)*ad(me.heading))or-1
if into<-0.5 then
if me.rubber>=1 then
me.rubber=me.rubber-1
else
me.crashWant={cause="level",killer=-1}
end
end
end
G.bend(m)
end
function G.look(m)
local B=OF.boardride
if B==nil or type(B.look_ground)~="function"then return end
B.look_ground(m)
if G.bikes()then
G.bike_look(m)
return
end
if m.playerIndex==0 and me.boost and me.energy>0 then B.wear(m,"of_sk_crouch",4)end
end
K.BIKE_K=0.25
K.BIKE_AHEAD=112
K.BIKE_NOSE=262
K.BIKE_SEAT=4
K.BIKE_RIDER=116
K.BIKE_SEAT_OF={}
K.BIKE_DUCK=6
G.bikeTokens=G.bikeTokens or{}
G.bikeModels=G.bikeModels or{}
function G.bike_model_of(ax)
local best,a7=1,math.huge
for n,c in ipairs(K.NEON)do
local d=(ax.r-c[1])^2+(ax.g-c[2])^2+(ax.b-c[3])^2
if d<a7 then best,a7=n,d end
end
if G.bikeModels[best]==nil then
G.bikeModels[best]=OF.util.optional("smlua_model_util_get_id",nil,"of_nw_bike_"..best.."_geo")or false
end
return G.bikeModels[best]or nil,best
end
function G.bikes()
if G.bikesThere==nil then G.bikesThere=G.bike_model_of({r=0,g=240,b=255})~=nil end
return G.bikesThere
end
function G.nose()
return G.bikes()and K.BIKE_NOSE or 0
end
function G.bike_look(m)
local B=OF.boardride
local bZ=m.marioObj~=nil and m.marioObj.header.gfx or nil
if bZ==nil then return end
B.wear(m,"of_fg_bike_sit",(m.actionTimer or 0)%30)
G.bike_seat(m)
end
function G.bike_seat(m)
local ay=m.marioObj~=nil and m.marioObj.header.gfx or nil
if ay==nil then return end
local yaw=m.faceAngle.y or 0
local bQ=(m.playerIndex==0 and me.boost and me.energy>0)and K.BIKE_DUCK or 0
ay.pos.x=m.pos.x+X(yaw)*K.BIKE_RIDER
ay.pos.z=m.pos.z+ad(yaw)*K.BIKE_RIDER
local ct=m.character~=nil and tonumber(m.character.type)or 0
ay.pos.y=m.pos.y+K.BIKE_SEAT+(K.BIKE_SEAT_OF[ct or 0]or 0)-bQ
ay.angle.x,ay.angle.y,ay.angle.z=0,yaw,0
end
G.BIKE_REPLAY={}
for s0=0,(MAX_PLAYERS or 16)-1 do G.BIKE_REPLAY[s0]="bike:"..s0 end
function G.place_bikes()
local here=OF.util.asks(OF.boardride,"room_now")and OF.boardride.room_now()or""
if G.bikeRoom~=here then
G.bikeTokens={}
G.bikeRoom=here
end
for index=0,(MAX_PLAYERS or 16)-1 do
local m,b_=gMarioStates[index],gNetworkPlayers[index]
local t=G.bikeTokens[index]
local bt=m~=nil and b_~=nil and b_.connected and G.on_ride(m)
local model,n=nil,nil
if bt then model,n=G.bike_model_of(G.colour_of(index))end
if t~=nil and(model==nil or t.n~=n or not OF.util.owns(t.o))then
if OF.util.owns(t.o)then OF.util.optional("obj_mark_for_deletion",nil,t.o)end
G.bikeTokens[index],t=nil,nil
end
if model~=nil and t==nil then
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,m.pos.x,m.pos.y,m.pos.z,nil)
if o~=nil then
OF.util.optional("obj_scale",nil,o,K.BIKE_K)
t={o=o,n=n}
G.bikeTokens[index]=t
end
end
if t~=nil then
local yaw=m.faceAngle.y or 0
if OF.util.asks(OF.replay,"ride")then OF.replay.ride(G.BIKE_REPLAY[index],t.o)end
OF.boardride.put(t.o,m.pos.x+X(yaw)*K.BIKE_AHEAD,m.pos.y,m.pos.z+ad(yaw)*K.BIKE_AHEAD,0,yaw,0)
end
end
end
function G.drop_bikes()
for index,t in pairs(G.bikeTokens)do
if G.bikeRoom==(OF.util.asks(OF.boardride,"room_now")and OF.boardride.room_now()or"")and OF.util.owns(t.o)then
OF.util.optional("obj_mark_for_deletion",nil,t.o)
end
G.bikeTokens[index]=nil
end
end
local function az(m)
if m==nil then return false end
if m.playerIndex==0 then
G.ride_frame(m,false)
end
G.look(m)
local y0=m.pos.y
local result=perform_ground_step(m)
if result==GROUND_STEP_LEFT_GROUND then
m.vel.y=0
set_mario_action(m,K.AIR,0)
return true
end
if m.playerIndex==0 then G.after_step(m,result==GROUND_STEP_HIT_WALL,m.pos.y-y0)end
return false
end
local function aH(m)
if m==nil then return false end
if m.playerIndex==0 then G.ride_frame(m,true)end
m.vel.y=math.max((m.vel.y or 0)-4,-75)
G.look(m)
local result=perform_air_step(m,0)
if result==AIR_STEP_LANDED then
m.vel.y=0
set_mario_action(m,K.RIDE,0)
return true
end
if m.playerIndex==0 then G.after_step(m,result==AIR_STEP_HIT_WALL)end
return false
end
G.act_ride,G.act_air=az,aH
if K.RIDE~=nil and K.AIR~=nil then
at_load("hook_mario_action",K.RIDE,{every_frame=az})
at_load("hook_mario_action",K.AIR,{every_frame=aH})
end
function G.mount(m)
if m==nil or K.RIDE==nil or G.on_ride(m)then return false end
set_mario_action(m,K.RIDE,0)
return true
end
function G.dismount(m)
if not G.on_ride(m)then return false end
set_mario_action(m,OF.act.of(m)==K.AIR and ACT_FREEFALL or ACT_IDLE,0)
return true
end
K.FEED_LINE={own="@ rode into their own light",ring="@ hit the edge",fall="@ fell off",
level="@ crashed",wall="@ crashed"}
function G.feed_frame()
for _,entry in ipairs(OF.util.connected_players())do
local i,np=entry.localIndex,entry.np
local row=gPlayerSyncTable[i]
local aA=row~=nil and row[K.OUT_KEY]or nil
if type(aA)=="string"and aA~=""and J.outs[np.globalIndex]~=aA then
J.outs[np.globalIndex]=aA
local _,U,a8=string.match(aA,"^(%S+) (%S+) (%S+)$")
U=tonumber(U)
if OF.util.asks(OF.hud,"feed_push")then
local mine=i==0
if a8=="wall"and U~=nil and U>=0 and U~=np.globalIndex then
local ki=G.local_of(U)
OF.hud.feed_push({left=ki~=nil and OF.util.name_safe(gNetworkPlayers[ki].name)or"?",icon="kill",
right=OF.util.name_safe(np.name),mine=mine or ki==0})
if ki==0 and not mine then OF.gamemodes.cue("good",nil,"nwkill")end
else
local line=K.FEED_LINE[a8]or K.FEED_LINE.level
OF.hud.feed_push({left=OF.lang.fill(line,OF.util.name_safe(np.name)),mine=mine})
end
end
end
end
local left=#G.alive_list()
if J.left~=nil and left==2 and J.left>2 and not J.finalSaid and OF.util.asks(OF.hud,"banner")then
J.finalSaid=true
OF.hud.banner("matchpoint",OF.lang.t("FINAL TWO"))
end
J.left=left
local a=G.arena()
if a~=nil and not J.closingSaid and G.now()>=K.SHRINK_AFTER_SECONDS and OF.util.asks(OF.hud,"banner")then
J.closingSaid=true
OF.hud.banner("timecall",OF.lang.t("THE EDGE CLOSES IN"))
end
end
function G.alive_list()
local list={}
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
if OF.gamemodes.role(i)==K.ROLE_RIDE and OF.gamemodes.in_contention(i)then list[#list+1]=entry end
end
return list
end
function G.out_stamp(aP)
local row=gPlayerSyncTable[aP]
local bu=row~=nil and row[K.OUT_KEY]or nil
if type(bu)~="string"then return nil end
return tonumber(string.match(bu,"^(%S+)"))
end
local mode={
key="neonwake",
hearsAll=true,
name="Neon Wake",
blurb="ride a trail of light - make the others hit it",
blurbTeams="ride a trail of light - the last side with a rider wins",
how="Your board never stops and leaves a wall of light.\n"
.."Push the stick the way to ride - never straight back.\n"
.."A boosts, B brakes: one meter, it refills on its own.\n"
.."Touch any wall, even your own or the edge: you are out.\n"
.."Last rider riding wins. After 90 seconds the edge closes in.",
aims={[K.ROLE_RIDE]="Keep riding - cut them off with your light."},
resultsBy="survival",
saysOut=true,
lensRole=K.ROLE_OUT,
minPlayers=2,
maps={"empty"},
roomsOut=setmetatable({},{
__index=function(_,i)
if G.roomsOutList==nil and OF.gm_single_level_rooms_out~=nil then
G.roomsOutList=OF.gm_single_level_rooms_out({})
end
return G.roomsOutList~=nil and G.roomsOutList[i]or nil
end,
__len=function()
if G.roomsOutList==nil and OF.gm_single_level_rooms_out~=nil then
G.roomsOutList=OF.gm_single_level_rooms_out({})
end
return G.roomsOutList~=nil and#G.roomsOutList or 0
end,
}),
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=180,
music=SEQ_LEVEL_KOOPA_ROAD,
teams=true,
options={
{key="walls",name="Wall length",
help="how long a wall of light stands before it fades",
choices={
{key="auto",name="auto",
help="endless up to eight riders, twelve seconds from nine"},
{key="endless",name="endless",
help="every wall stands until the round ends"},
{key="long",name="16 seconds",help="a long tail behind every rider"},
{key="mid",name="12 seconds",help="space opens up behind you"},
{key="short",name="8 seconds",help="short tails - cut close"},
{key="snake",name="4 seconds",help="a snake's tail, not a wall"},
}},
{key="speed",name="Speed",
help="how fast every board rides",
choices={
{key="normal",name="normal",help="about half again a run"},
{key="slow",name="slow",help="more time to read a gap"},
{key="fast",name="fast",help="for riders who already know it"},
}},
{key="size",name="Arena size",
help="the square field's size - it grows with the riders",
choices={
{key="normal",name="normal",help="the size for the riders"},
{key="small",name="small",help="a tighter field - cut off sooner"},
{key="large",name="large",help="a wider field - room to circle"},
}},
{key="crashed",name="Crashed riders' walls",
help="what a crash does to the rider's light",
choices={
{key="fade",name="fade",help="gone a second and a half after the crash"},
{key="stay",name="stay",help="stand until the round ends"},
}},
{key="replay",name="Replay at the end",
help="the seconds before the round was decided, again",
choices={
{key="short",name="the last three seconds",
help="played inside the ending - no extra wait"},
{key="long",name="the last six seconds",
help="the ending waits three seconds more"},
{key="off",name="no replay",
help="the winner's line over the world, as before"},
}},
},
}
function mode.setup(players)
OF.util.publish(K.ARENA_KEY,"")
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE_RIDE)
end
return true
end
function mode.pin()
G.publish_arena(true)
end
function mode.on_start()
G.forget()
G.endAt=nil
G.goneWalls,G.goneSent={},{}
me.goAt=G.now()
J.riders0=#G.riders()
if OF.terrain~=nil and type(OF.terrain.arm)=="function"then OF.terrain.arm(K.KEY)end
if OF.boardride~=nil then OF.boardride.lentTo=K.KEY end
end
function mode.late_join()
return nil
end
K.FLOOR_MODEL=at_load("smlua_model_util_get_id","of_nw_floor_geo")
K.FLOOR_HALF,K.FLOOR_LIFT,K.FLOOR_OVER=1000,2,1
K.EDGE_LIFT=10
K.LIFT_PER=300
function G.floor_lift()
local up=G.camAt~=nil and G.camAt.up or K.CAM_UP
return K.FLOOR_LIFT+math.max(0,up-K.CAM_UP)/K.LIFT_PER
end
function G.place_floor()
local a=G.arena()
local modes=OF.gamemodes
if a==nil or K.FLOOR_MODEL==nil or not G.in_room(0)then
if modes~=nil and type(modes.hide_token)=="function"then modes.hide_token("nwFloor")end
return nil
end
local aI=modes.show_token("nwFloor",K.FLOOR_MODEL,{x=a.x,y=a.y+G.floor_lift(),z=a.z},0)
if aI~=nil then
aI.oFaceAngleYaw,aI.oFaceAnglePitch,aI.oFaceAngleRoll=0,0,0
OF.util.optional("obj_scale",nil,aI,a.r*K.FLOOR_OVER/K.FLOOR_HALF)
end
return aI
end
function mode.scenery()
me.frame=me.frame+1
G.place_floor()
if OF.terrain~=nil and type(OF.terrain.mode_preset)=="function"then OF.terrain.mode_preset(K.KEY,1)end
if OF.boardride~=nil then OF.boardride.lentTo=K.KEY end
if OF.util.is_host()then
local aB=OF.gamemodes.state()==OF.gamemodes.COUNTDOWN
local a=aB and G.arena()or nil
local bR=gNetworkPlayers[0]
if a~=nil and bR~=nil and(a.level~=bR.currLevelNum or a.area~=bR.currAreaIndex)then
OF.util.publish(K.ARENA_KEY,"")
end
G.publish_arena(aB)
end
G.hold_the_camera()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
G.hold_on_spot()
return
end
if OF.terrain~=nil and type(OF.terrain.wall_head)=="function"then G.heads_frame()end
if me.started then G.claim_frame()end
G.feed_frame()
G.fade_walls()
end
function G.hold_on_spot()
local m=gMarioStates[0]
if m==nil or OF.gamemodes.role(0)~=K.ROLE_RIDE or not G.in_room(0)then return end
if not OF.util.can_play(0)then return end
if me.spotOf~=G.arena()then me.spot,me.spotOf=nil,G.arena()end
local R=me.spot or G.spot_for(G.my_global())
if R==nil then return end
if me.spot==nil then
me.spot=R
OF.net.snap_to(R.x,R.y+10,R.z,R.yaw)
end
G.mount(m)
m.pos.x,m.pos.z=R.x,R.z
m.faceAngle.y=R.yaw
m.vel.x,m.vel.z,m.forwardVel=0,0,0
me.heading=R.yaw
end
function mode.update()
local m=gMarioStates[0]
if m==nil or OF.gamemodes.role(0)~=K.ROLE_RIDE then return end
if me.crashWant~=nil and me.started and me.crashed==nil and not OF.util.can_play(0)then
local w=me.crashWant
me.crashWant=nil
G.crash(m,w.cause,w.killer)
return
end
if not OF.util.can_play(0)or not G.in_room(0)then return end
if not me.started then
local ah=me.spot or G.spot_for(G.my_global())
if ah==nil then return end
me.spot=ah
if not G.on_ride(m)then
OF.net.snap_to(ah.x,ah.y+10,ah.z,ah.yaw)
G.mount(m)
end
me.heading,me.legYaw=ah.yaw,ah.yaw
G.start_chunk({x=m.pos.x,y=m.pos.y,z=m.pos.z})
me.started=true
me.goAt=G.now()
me.rubber=G.rubber_cap()
G.hold_line(m)
return
end
if#me.chunks==0 and me.crashed==nil and me.frame%10==0 then
G.start_chunk({x=m.pos.x,y=m.pos.y,z=m.pos.z})
end
if me.crashWant==nil and me.crashed==nil and G.now()>=(me.goAt or 0)+K.GO_HOLD+K.GHOST_SECONDS then
local by=G.claims_on_me()
if by~=nil then me.crashWant={cause="wall",killer=by}end
end
if me.crashWant~=nil then
local w=me.crashWant
me.crashWant=nil
G.crash(m,w.cause,w.killer)
return
end
if not G.on_ride(m)and(m.health or 0)>=0x100 then G.mount(m)end
end
function mode.before_mario_update(m)
if G.camAt~=nil and m~=nil and m.playerIndex==0 and m.area~=nil and m.area.camera~=nil then
m.area.camera.yaw=0
end
if OF.gamemodes.role(0)==K.ROLE_OUT then
OF.gamemodes.set_ghost(true)
return
end
if OF.gamemodes.role(0)~=K.ROLE_RIDE or not G.on_ride(m)then return end
local c=m.controller
if c==nil then return end
local b0=c.stickX or 0
if G.free_steering()then
me.steer=b0
else
me.way=G.stick_way(b0,c.stickY or 0,me.way)
local turn=G.turn_to(me.heading,me.way)
if turn~=0 then me.turnWant=turn end
end
me.boost=(c.buttonDown&A_BUTTON)~=0
me.brake=(c.buttonDown&B_BUTTON)~=0 and not me.boost
c.buttonPressed=c.buttonPressed&~(A_BUTTON|B_BUTTON|Z_TRIG)
end
function mode.ringLook()
local a=G.arena()
if a==nil then return nil end
return{x=a.x,y=a.y,z=a.z,r=G.ring_radius(a,G.now()),level=a.level,area=a.area,look="edge",
shape="square",lift=K.EDGE_LIFT+G.floor_lift()*2-K.FLOOR_LIFT}
end
function mode.board_deck(aQ)
return G.deck_for(aQ)
end
G.goneWalls,G.goneSent={},{}
G.GONE_EVERY=10
function G.sweep_gone()
if next(G.goneWalls)==nil then return end
G.goneTick=(G.goneTick or 0)+1
if G.goneTick<G.GONE_EVERY then return end
G.goneTick=0
local b1=OF.terrain
if b1==nil or type(b1.wall_list)~="function"or type(b1.remove)~="function"then return end
local a0=0
for _,w in ipairs(b1.wall_list())do
if G.goneWalls[w.owner]and not G.goneSent[w.h]and a0<4 and b1.remove(w.h)then
G.goneSent[w.h]=true
a0=a0+1
end
end
end
function G.seat_left(i,_)
if not G.fades()then return end
local g=OF.gamemodes.global_of(i)
if g~=nil then G.goneWalls[g]=true end
end
function mode.host_update()
G.publish_arena(true)
G.sweep_gone()
if OF.teams.in_play()then
local aR=OF.teams.last_side_standing(function(i)
return OF.gamemodes.role(i)==K.ROLE_RIDE and OF.gamemodes.in_contention(i)
end)
if aR==nil then
G.endAt=nil
return
end
G.endAt=G.endAt or G.now()+K.HORIZON
if G.now()<G.endAt then return end
if aR==false then
OF.gamemodes.finish("Every side crashed at once.")
return
end
OF.gamemodes.finish(OF.teams.survival_text(aR),OF.gamemodes.team_winner(aR))
return
end
local a9=G.alive_list()
if#a9>=2 then
G.endAt=nil
return
end
G.endAt=G.endAt or G.now()+K.HORIZON
if G.now()<G.endAt then return end
G.judge(a9)
end
function G.judge(ba)
if#ba==1 then
local name=ba[1].np.name
OF.gamemodes.finish("@ won.",name,name)
return"one"
end
local aa={}
for _,entry in ipairs(OF.util.connected_players())do
local stamp=G.out_stamp(entry.localIndex)
if stamp~=nil and OF.gamemodes.role(entry.localIndex)==K.ROLE_OUT then
aa[#aa+1]={entry=entry,stamp=stamp}
end
end
if#aa==0 then
OF.gamemodes.abandon("Nobody rode.")
return"none"
end
table.sort(aa,function(a,b)
if a.stamp~=b.stamp then return a.stamp>b.stamp end
return a.entry.np.globalIndex<b.entry.np.globalIndex
end)
local names={aa[1].entry.np.name}
for k=2,#aa do
if aa[1].stamp-aa[k].stamp<=K.TIE then names[#names+1]=aa[k].entry.np.name end
end
if#names==1 then
OF.gamemodes.finish("@ won, riding longest.",names[1],names[1])
return"longest"
end
OF.gamemodes.finish("A head-on - @ riders won it together.",{names=names},tostring(#names))
return"draw"
end
function mode.on_timeout()
local ab=G.alive_list()
if#ab==1 then
OF.gamemodes.finish("@ won.",ab[1].np.name,ab[1].np.name)
return
end
if#ab==0 then
G.judge(ab)
return
end
local names={}
for _,entry in ipairs(ab)do names[#names+1]=entry.np.name end
OF.gamemodes.finish("Time - a draw, @ riders still riding.",{names=names},tostring(#ab))
end
function mode.cleanup()
local m=gMarioStates[0]
if type(OF.gamemodes.hide_token)=="function"then OF.gamemodes.hide_token("nwFloor")end
G.let_the_camera_go()
G.dismount(m)
OF.util.publish_row(0,K.OUT_KEY,"")
OF.util.publish_row(0,K.CLAIM,"")
if OF.util.is_host()then OF.util.publish(K.ARENA_KEY,"")end
if OF.terrain~=nil then
if type(OF.terrain.mode_preset)=="function"then OF.terrain.mode_preset(K.KEY,0)end
if type(OF.terrain.disarm)=="function"then OF.terrain.disarm(K.KEY)end
end
if OF.boardride~=nil then
OF.boardride.lentTo=nil
if type(OF.boardride.drop_all)=="function"then OF.boardride.drop_all()end
end
G.drop_bikes()
G.endAt=nil
G.goneWalls,G.goneSent={},{}
G.forget()
end
function mode.terms()
local walls=OF.gamemodes.option_showing(K.KEY,"walls")or"auto"
local row=mode.options[1]
local bb=walls
for _,b2 in ipairs(row.choices)do if b2.key==walls then bb=b2.name end end
return OF.lang.fill("the last rider riding - walls: @",OF.lang.t(bb))
end
function mode.standing(al)
if OF.gamemodes.role(al)==K.ROLE_OUT then return"OUT"end
if not OF.util.can_play(al)then return"AWAY"end
return nil
end
function mode.controls_lines()
local lines={OF.lang.t(G.free_steering()and"Stick - carve"or"Stick - ride up, left, right or down")}
lines[#lines+1]=OF.lang.t("A - boost   B - brake")
return lines
end
function mode.pauseControls()
return OF.pause.walking({
move=OF.lang.t(G.free_steering()and"Carve"or"Ride up, left, right or down"),
jump=OF.lang.t("Boost"),attack=OF.lang.t("Brake"),crouch=false,camera=false})
end
function mode.hud()
if OF.gamemodes.role(0)==K.ROLE_OUT then
OF.gamemodes.out_banner("Crashed")
return
end
if OF.gamemodes.role(0)~=K.ROLE_RIDE then return end
if not G.in_room(0)then
OF.gamemodes.away_banner("You are not in the arena")
return
end
if OF.util.asks(OF.util,"legend")then OF.util.legend(mode.controls_lines())end
if OF.util.asks(OF.hud,"state_line")then
local left=#G.alive_list()
OF.hud.state_line("nwstate",OF.lang.fill("Boost @ - riders left: @",
string.format("%.0f%%",me.energy*100),tostring(left)),{prio=50,tone="mute"})
end
end
if type(hook_event)=="function"then
OF.gamemodes.hook("neonwake",HOOK_MARIO_UPDATE,function(m)
if m==nil or m.playerIndex~=0 then return end
local B=OF.boardride
if B==nil or B.place_all==nil or B.lentTo~=K.KEY then
if next(G.bikeTokens)~=nil then G.drop_bikes()end
return
end
if G.bikes()then
if next(B.tokens)~=nil then B.drop_all()end
G.place_bikes()
else
B.place_all()
end
if OF.util.asks(OF.skatesfx,"frame_all")then OF.skatesfx.frame_all()end
end,OF.LOCAL_MARIO)
end
if type(hook_event)=="function"then
OF.gamemodes.hook("neonwake",HOOK_MARIO_UPDATE,function(m)
if m==nil or not G.on_ride(m)then return end
local B=OF.boardride
if B==nil or B.lentTo~=K.KEY or not G.bikes()then return end
G.bike_seat(m)
end)
end
mode.leadPin={keys={K.ARENA_KEY}}
mode.contract={
syncKeys={"ofM_NwArena"},
leaves=G.seat_left,
endStats={},
controls={},
rules="Ride and leave a wall of light; touch any wall or the edge and you are out. The last rider wins.",
}
OF.gamemodes.register(mode)
