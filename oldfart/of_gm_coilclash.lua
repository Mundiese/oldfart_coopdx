OF=OF or{}
OF.gm_coilclash=OF.gm_coilclash or{}
local G=OF.gm_coilclash
local K={}
G.K=K
K.KEY="coilclash"
K.ROLE="coiling"
K.ARENA_KEY="ofM_CoilArena"
K.ROW="ofCoil"
K.HIT="ofCoilHit"
K.HIT_NEWS=3
K.START=10
K.LEN_BASE,K.LEN_PER,K.LEN_MAX=240,22,7000
K.WIDTH_BASE,K.WIDTH_PER,K.WIDTH_MAX=34,5,110
K.SPEED,K.SPRINT=26,44
K.SPRINT_MIN=14
K.SPRINT_BURN=0.1
K.CRUMB_EVERY,K.CRUMB_VALUE,K.CRUMB_BATCH=10,1,3
K.TURN=0x520
K.STEP=24
K.HEAD_DRAWN=1.12
K.HEAD_SHARE,K.BODY_SHARE=0.8*K.HEAD_DRAWN,0.8
K.NOSE_AHEAD,K.NOSE_R=0.5,0.3
K.NOSE_SHARE=K.NOSE_R*K.HEAD_DRAWN
K.SHIELD_SECONDS=2.5
K.RESPAWN_SECONDS=3
K.CUT="ofCoilCut"
K.CUT_GAP=6
K.CUT_FRESH=1.5
K.CUT_SLACK,K.CUT_LAG,K.CUT_SLACK_MOST=20,4,200
K.REMAINS_EVERY=96
K.REMAINS_SHARE=0.6
K.REMAINS_MOST=60
K.FIELD_BASE,K.FIELD_PER=2200,620
K.SIZES={normal=1,small=0.8,large=1.25}
K.PELLETS_BASE,K.PELLETS_PER=130,20
K.PELLET_SHARES={normal=1,rich=1.4,sparse=0.65}
K.PELLET_PERIOD=16
K.PELLET_RADIUS=13
K.GOALS={off=0,l100=100,l200=200,l400=400}
K.ROW_EVERY=10
K.SPAN_BASE,K.SPAN_PER,K.SPAN_EASE=760,6.5,0.06
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function ak(a)return math.sin((a or 0)*math.pi/0x8000)end
local function al(a)return math.cos((a or 0)*math.pi/0x8000)end
function G.now()
local modes=OF.gamemodes
return modes~=nil and modes.since_start~=nil and modes.since_start()or 0
end
function G.length(cn)
return math.min(K.LEN_MAX,K.LEN_BASE+K.LEN_PER*math.max(0,cn or 0))
end
function G.width(co)
return math.min(K.WIDTH_MAX,K.WIDTH_BASE+K.WIDTH_PER*math.sqrt(math.max(0,co or 0)))
end
function G.field_radius(players,pick)
local n=math.max(2,math.min(16,players or 2))
return math.floor((K.FIELD_BASE+K.FIELD_PER*math.sqrt(n))*(K.SIZES[pick or"normal"]or 1)+0.5)
end
function G.pellet_slots(players,pick)
local n=math.max(2,math.min(16,players or 2))
return math.min(OF.flat.K.SLOTS_MAX,
math.floor((K.PELLETS_BASE+K.PELLETS_PER*n)*(K.PELLET_SHARES[pick or"normal"]or 1)))
end
function G.turn_toward(from,to,most)
local d=((to-from+0x8000)&0xFFFF)-0x8000
if d>most then d=most elseif d<-most then d=-most end
return(from+d)&0xFFFF
end
K.ACT=at_load("allocate_shared_action",ACT_GROUP_MOVING|ACT_FLAG_MOVING)
function G.coiling(m)
return m~=nil and K.ACT~=nil and OF.act.of(m)==K.ACT
end
local me={}
G.me=me
local N={}
G.seen=N
function G.forget()
me.mass,me.born,me.deadAt,me.lives=0,0,nil,0
me.heading,me.want,me.sprint,me.sprinting=0,nil,false,false
me.frame,me.seq,me.rowAt,me.rowSaid=0,0,-100,nil
me.hitSeq,me.started,me.spot=0,false,nil
me.cutSeq,me.cutAt=0,-100
me.crumbs,me.crumbAt={},0
me.span,me.camX,me.camZ=nil,nil,nil
N.paths,N.hits,N.coils,N.cuts={},{},{},{}
N.rows,N.seats,N.seatsAt={},nil,nil
end
G.forget()
function G.arena()
return OF.flat.arena(K.ARENA_KEY)
end
function G.in_room(a_)
return OF.flat.stands_here(G.arena(),a_)
end
K.SEAT_ROLES={[K.ROLE]=true}
function G.seats()
if N.seats==nil or N.seatsAt~=me.frame then
N.seats,N.seatsAt=OF.flat.seats(K.SEAT_ROLES),me.frame
end
return N.seats
end
function G.colour_of(aY)
return OF.flat.colour_of(G.seats(),aY)
end
function G.start_spot(aZ,a)
a=a or G.arena()
if a==nil then return nil end
local list=G.seats()
local cp=OF.flat.seat_of(list,aZ)or 1
local n=math.max(1,#list)
local bu=((a.seed or 0)%360)*math.pi/180+(cp-1)*2*math.pi/n
local cO,cP=math.cos(bu),math.sin(bu)
local yaw=math.floor(math.atan(-cP,cO)*0x8000/math.pi)&0xFFFF
return{x=a.x+cO*a.reach*0.6,y=a.y,z=a.z+cP*a.reach*0.6,yaw=yaw}
end
function G.new_path()
return{x={},z={},n=0,first=1,hx=nil,hz=nil,
minX=0,maxX=0,minZ=0,maxZ=0,boxAt=-100}
end
function G.seed_path(bw,x,z,yaw,length)
bw.x,bw.z,bw.n,bw.first={},{},0,1
local dx,dz=ak(yaw),al(yaw)
local count=math.max(2,math.floor((length or K.LEN_BASE)/K.STEP))
for i=count,0,-1 do
bw.n=bw.n+1
bw.x[bw.n],bw.z[bw.n]=x-dx*i*K.STEP,z-dz*i*K.STEP
end
bw.hx,bw.hz=x,z
bw.boxAt=-100
return bw
end
function G.extend_path(az,x,z,length)
if az.n==0 then
az.n=1
az.x[1],az.z[1]=x,z
end
local lx,lz=az.x[az.n],az.z[az.n]
local dx,dz=x-lx,z-lz
local d=math.sqrt(dx*dx+dz*dz)
while d>=K.STEP do
lx,lz=lx+dx/d*K.STEP,lz+dz/d*K.STEP
az.n=az.n+1
az.x[az.n],az.z[az.n]=lx,lz
dx,dz=x-lx,z-lz
d=math.sqrt(dx*dx+dz*dz)
end
az.hx,az.hz=x,z
local keep=math.floor((length or K.LEN_BASE)/K.STEP)+1
local first=math.max(1,az.n-keep+1)
for i=az.first,first-1 do az.x[i],az.z[i]=nil,nil end
if first>az.first then az.first=first end
if az.first>2000 then
local nx,nz,k={},{},0
for i=az.first,az.n do
k=k+1
nx[k],nz[k]=az.x[i],az.z[i]
end
az.x,az.z,az.n,az.first=nx,nz,k,1
end
return az
end
function G.path_box(bM,frame)
if frame-bM.boxAt<10 and bM.boxAt>=0 then return end
bM.boxAt=frame
local bh,bi,bj,bk=math.huge,-math.huge,math.huge,-math.huge
for i=bM.first,bM.n do
local x,z=bM.x[i],bM.z[i]
if x<bh then bh=x end
if x>bi then bi=x end
if z<bj then bj=z end
if z>bk then bk=z end
end
bM.minX,bM.maxX,bM.minZ,bM.maxZ=bh-480,bi+480,bj-480,bk+480
end
function G.on_body(bN,x,z,b7,b8,cq,b9)
if bN==nil or bN.n<bN.first then return false end
if x<bN.minX or x>bN.maxX or z<bN.minZ or z>bN.maxZ then return false end
local bx=b7*K.HEAD_SHARE+b8*K.BODY_SHARE+(b9 or 0)
local r2=bx*bx
local cr=bN.n-math.floor((cq or 0)/K.STEP)
for i=bN.first,cr do
local dx,dz=bN.x[i]-x,bN.z[i]-z
if dx*dx+dz*dz<r2 then return true,i end
end
return false
end
function G.nose(x,z,yaw,w)
local bz=w*K.HEAD_DRAWN*K.NOSE_AHEAD
return x+ak(yaw or 0)*bz,z+al(yaw or 0)*bz
end
function G.nose_on_body(dl,x,z,yaw,a0,ca,cb)
local c2,c3=G.nose(x,z,yaw,a0)
local cc=a0*(K.NOSE_SHARE-K.HEAD_SHARE)
return G.on_body(dl,c2,c3,a0,ca,0,(cb or 0)+cc)
end
function G.pack_row(round,seq,cs,ct,bO)
return string.format("%.0f %.0f %.0f %.2f %.0f",round,seq,math.floor((cs or 0)+0.5),ct or 0,bO and 1 or 0)
end
function G.unpack_row(text)
if type(text)~="string"then return nil end
local round,seq,cu,cv,bP=string.match(text,"^(%-?%d+) (%d+) (%d+) (%-?[%d%.]+) ([01])$")
if round==nil then return nil end
return{round=tonumber(round),seq=tonumber(seq),mass=math.min(99999,tonumber(cu)),
born=tonumber(cv),sprint=bP=="1"}
end
function G.adopt_score()
local had=math.floor(tonumber(OF.util.row_score(gPlayerSyncTable[0]))or 0)
if G.scoreSaid~=nil and had>G.scoreSaid then G.bonus=(G.bonus or 0)+(had-G.scoreSaid)end
G.scoreSaid=had
end
function G.publish(force)
if not force and me.frame-me.rowAt<K.ROW_EVERY then return false end
local round=OF.packet_round~=nil and OF.packet_round()or 0
local bQ=G.pack_row(round,0,me.mass,me.born,me.sprinting)
if not force and bQ==me.rowSaid then return false end
me.seq=me.seq+1
me.rowSaid,me.rowAt=bQ,me.frame
OF.util.publish_row(0,K.ROW,G.pack_row(round,me.seq,me.mass,me.born,me.sprinting))
G.adopt_score()
local score=math.floor(me.mass+0.5)+(G.bonus or 0)
local row=gPlayerSyncTable[0]
if row~=nil and row.ofScore~=score then OF.util.publish_row(0,"ofScore",score)end
G.scoreSaid=score
return true
end
function G.coil_of(ag)
local row=gPlayerSyncTable[ag]
local text=row~=nil and row[K.ROW]or nil
local kept=N.rows[ag]
if kept==nil or kept.text~=text then
kept={text=text,got=G.unpack_row(text)}
N.rows[ag]=kept
end
local got=kept.got
if got==nil then return nil end
local round=OF.packet_round~=nil and OF.packet_round()or got.round
if got.round~=round then return nil end
return got
end
function G.snapshot()
local a=G.arena()
local av=N.coils
for _,c in pairs(av)do c.live=false end
if a==nil then return av end
local now=G.now()
local live=OF.gamemodes.state()==OF.gamemodes.ACTIVE
for _,entry in ipairs(OF.util.connected_players())do
local i,cQ=entry.localIndex,entry.np
if OF.gamemodes.role(i)==K.ROLE and OF.flat.stands_here(a,i)then
local m=gMarioStates[i]
local ah,aH,aE
if i==0 and me.started then
if me.mass>0 then ah,aH,aE=me.mass,me.born,me.sprinting end
elseif i~=0 then
local got=G.coil_of(i)
if got~=nil and got.mass>0 then ah,aH,aE=got.mass,got.born,got.sprint end
end
if ah==nil and not live then ah,aH,aE=K.START,0,false end
if ah~=nil and m~=nil and m.pos~=nil then
local cw=cQ.globalIndex
local c=av[cw]
if c==nil then
c={path=G.new_path()}
av[cw]=c
end
local cM=c.path
if c.born~=aH or cM.hx==nil or math.abs(cM.hx-m.pos.x)+math.abs(cM.hz-m.pos.z)>500 then
G.seed_path(cM,m.pos.x,m.pos.z,m.faceAngle.y or 0,G.length(ah))
c.px,c.pz=m.pos.x,m.pos.z
else
c.px,c.pz=c.x,c.z
end
c.x,c.z,c.yaw=m.pos.x,m.pos.z,m.faceAngle.y or 0
c.mass,c.born,c.sprint=ah,aH,aE
c.w=G.width(ah)
G.extend_path(cM,c.x,c.z,G.length(ah))
G.path_box(cM,me.frame)
c.r,c.g,c.b=G.colour_of(cw)
c.name=OF.util.short_name(OF.flat.plain_name(cQ.name),14)
c.shield=now-(aH or 0)<K.SHIELD_SECONDS
c.mine,c.localIndex,c.live=i==0,i,true
end
end
end
G.bots_snapshot(av,now,live)
return av
end
function G.lay_remains(P,seq,cd,cx,bR)
local F=OF.flat.field
if F==nil or cd==nil or cd.n<cd.first then return 0 end
local ba=math.max(1,math.floor(K.REMAINS_EVERY/K.STEP))
local count=math.min(K.REMAINS_MOST,math.floor((cd.n-cd.first)/ba)+1)
local each=math.max(1,math.floor((cx or K.START)*K.REMAINS_SHARE/count+0.5))
local cR=(P%#OF.flat.K.HUES)+1
local bl=0
for k=0,count-1 do
local i=cd.n-k*ba
if i>=cd.first then
local jx=(OF.flat.unit(P,seq,k*2+1)-0.5)*60
local jz=(OF.flat.unit(P,seq,k*2+2)-0.5)*60
OF.flat.add_loose(F,(bR or 0)+OF.flat.loose_id(P,32+(seq%32),k),cd.x[i]+jx,
cd.z[i]+jz,each,cR)
bl=bl+1
end
end
return bl
end
K.CAUSE_TEXT={body="Ran into a coil",edge="Ran off the field"}
function G.break_up(bA,aF)
if me.mass<=0 then return false end
local cy=me.mass
me.hitSeq=me.hitSeq+1
me.deadAt=G.now()
me.mass,me.sprinting=0,false
local round=OF.packet_round~=nil and OF.packet_round()or 0
OF.util.publish_row(0,K.HIT,string.format("%.0f %.0f %.0f %.0f %.0f",round,me.hitSeq,aF or-1,
math.floor(cy+0.5),math.floor(G.now()*10)))
G.publish(true)
if OF.util.asks(OF.hud,"banner")then
local why=K.CAUSE_TEXT[bA]or K.CAUSE_TEXT.body
local by=aF~=nil and aF>=0 and G.name_of(aF)or nil
if bA=="body"and by~=nil then
why=OF.lang.fill("Ran into @",by)
else
why=OF.lang.t(why)
end
OF.hud.banner("out",OF.lang.t("BROKEN UP"),why)
end
OF.gamemodes.cue("bad")
return true
end
function G.hits_frame()
local round=OF.packet_round~=nil and OF.packet_round()or 0
for _,entry in ipairs(OF.util.connected_players())do
local i,np=entry.localIndex,entry.np
local row=gPlayerSyncTable[i]
local aP=row~=nil and row[K.HIT]or nil
if type(aP)=="string"and aP~=""and N.hits[np.globalIndex]~=aP then
N.hits[np.globalIndex]=aP
local r,seq,ae,bn,at=string.match(aP,"^(%-?%d+) (%d+) (%-?%d+) (%d+) (%d+)$")
local ce=at~=nil and G.now()-tonumber(at)/10<=K.HIT_NEWS
if tonumber(r)==round and ce then
ae,bn,seq=tonumber(ae),tonumber(bn),tonumber(seq)
local c=N.coils[np.globalIndex]
if c~=nil then
G.lay_remains(np.globalIndex,seq,c.path,math.min(bn,99999))
c.path.hx=nil
end
if OF.util.asks(OF.hud,"feed_push")then
local ki=ae>=0 and OF.util.local_from_global(ae)or nil
local by=ae>=0 and G.name_of(ae,true)or nil
if by~=nil then
OF.hud.feed_push({left=by,icon="kill",right=np.name,
mine=i==0 or ki==0})
if ki==0 then OF.gamemodes.cue("good")end
else
OF.hud.feed_push({left=OF.lang.fill("@ ran off the field",np.name),mine=i==0})
end
end
end
end
end
end
function G.spawn(am)
me.mass,me.sprinting=K.START,false
me.born,me.deadAt=G.now(),nil
me.lives=me.lives+1
if am~=nil then
OF.net.snap_to(am.x,(am.y or 0)+10,am.z,am.yaw or 0)
me.heading=am.yaw or 0
me.camX,me.camZ,me.span=am.x,am.z,nil
end
G.publish(true)
return true
end
function G.fair_spot()
local a=G.arena()
local F=OF.flat.field
if a==nil or F==nil then return nil end
local ao={}
for _,c in pairs(N.coils)do
if c.live and not c.mine then
ao[#ao+1]={x=c.x,z=c.z,r=300}
local c0=c.path
for i=c0.first,c0.n,12 do ao[#ao+1]={x=c0.x[i],z=c0.z[i],r=c.w}end
end
end
local aI=OF.flat.fair_spot(F,OF.flat.my_global(),me.lives,ao,10)
if aI==nil then return nil end
aI.y=a.y
aI.yaw=math.floor(math.atan(a.x-aI.x,a.z-aI.z)*0x8000/math.pi)&0xFFFF
return aI
end
function G.cut_frame()
if me.frame-me.cutAt<K.CUT_GAP or me.mass<=0 then return nil end
local mine=N.coils[OF.flat.my_global()]
if mine==nil or not mine.live then return nil end
for cS,c in pairs(N.coils)do
if c.live and not c.mine and not c.shield and not OF.flat.same_side(0,c.localIndex)
and G.nose_on_body(mine.path,c.x,c.z,c.yaw,c.w,mine.w)then
me.cutSeq,me.cutAt=me.cutSeq+1,me.frame
local round=OF.packet_round~=nil and OF.packet_round()or 0
OF.util.publish_row(0,K.CUT,string.format("%.0f %.0f %.0f %.1f",round,me.cutSeq,cS,G.now()))
return cS
end
end
return nil
end
function G.cut_holds(c4,x,z,w,speed,yaw)
local c=N.coils[c4]
if c==nil or not c.live or c.mine then return false end
local bB=math.min(K.CUT_SLACK_MOST,K.CUT_SLACK+(speed or 0)*K.CUT_LAG)
local share=K.HEAD_SHARE
if yaw~=nil then
x,z=G.nose(x,z,yaw,w)
share=K.NOSE_SHARE
end
if G.on_body(c.path,x,z,w,c.w,0,bB+w*(share-K.HEAD_SHARE))then return true end
local bC=w*share+c.w*K.BODY_SHARE+bB
local cf=(c.sprint and K.SPRINT or K.SPEED)*K.CUT_LAG
local c5,c6=ak(c.yaw),al(c.yaw)
for d=0,cf,K.STEP do
local dx,dz=c.x+c5*d-x,c.z+c6*d-z
if dx*dx+dz*dz<bC*bC then return true end
end
return false
end
function G.cut_on_me(m,w)
local round=OF.packet_round~=nil and OF.packet_round()or 0
local bo=OF.flat.my_global()
local now=G.now()
local speed=G.speed_now()
local found=nil
for _,entry in ipairs(OF.util.connected_players())do
local i,cg=entry.localIndex,entry.np
local row=i~=0 and gPlayerSyncTable[i]or nil
local aQ=row~=nil and row[K.CUT]or nil
if type(aQ)=="string"and aQ~=""and N.cuts[cg.globalIndex]~=aQ then
N.cuts[cg.globalIndex]=aQ
local r,_,bS,at=string.match(aQ,"^(%-?%d+) (%d+) (%d+) (%-?[%d%.]+)$")
if found==nil and tonumber(r)==round and tonumber(bS)==bo and tonumber(at)~=nil
and math.abs(now-tonumber(at))<=K.CUT_FRESH and not OF.flat.same_side(0,i)
and G.cut_holds(cg.globalIndex,m.pos.x,m.pos.z,w,speed,m.faceAngle.y)then
found=cg.globalIndex
end
end
end
return found
end
function G.grow_frame(m)
local F=OF.flat.field
local a=G.arena()
if F==nil or a==nil or me.mass<=0 then return end
local now=G.now()
local w=G.width(me.mass)
local got=OF.flat.eat(F,m.pos.x,m.pos.z,w*0.6+22)
if got>0 then me.mass=me.mass+got end
me.sprinting=me.sprint and me.mass>K.SPRINT_MIN
if me.sprinting then
me.mass=me.mass-K.SPRINT_BURN
if me.frame-me.crumbAt>=K.CRUMB_EVERY then
me.crumbAt=me.frame
local mine=N.coils[OF.flat.my_global()]
local cz=mine~=nil and mine.path or nil
if cz~=nil and cz.n>=cz.first then
me.crumbs[#me.crumbs+1]={x=cz.x[cz.first],z=cz.z[cz.first],v=K.CRUMB_VALUE,
hue=(OF.flat.my_global()%#OF.flat.K.HUES)+1}
end
end
end
if#me.crumbs>=K.CRUMB_BATCH or(#me.crumbs>0 and not me.sprinting)then
OF.flat.drop(F,me.crumbs)
me.crumbs={}
end
if now-me.born>=K.SHIELD_SECONDS then
local dx,dz=m.pos.x-a.x,m.pos.z-a.z
if dx*dx+dz*dz>(a.reach-w*0.3)^2 then
G.break_up("edge",-1)
return
end
for c7,c in pairs(N.coils)do
if c.live and not c.mine and not OF.flat.same_side(0,c.localIndex)
and G.nose_on_body(c.path,m.pos.x,m.pos.z,m.faceAngle.y,w,c.w)then
G.break_up("body",c7)
return
end
end
local by=G.cut_on_me(m,w)or G.bot_cut_on_me(m,w)
if by~=nil then
G.break_up("body",by)
return
end
else
G.cut_on_me(m,w)
G.bot_cut_on_me(m,w)
end
G.cut_frame()
G.publish(false)
end
function G.speed_now()
return me.sprinting and K.SPRINT or K.SPEED
end
function G.slither_frame(m)
if me.mass<=0 or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
m.vel.x,m.vel.z,m.forwardVel=0,0,0
return
end
if me.want~=nil then me.heading=G.turn_toward(me.heading,me.want,K.TURN)end
local speed=G.speed_now()
m.faceAngle.y=me.heading
m.vel.x,m.vel.z=ak(me.heading)*speed,al(me.heading)*speed
m.forwardVel=speed
end
local function aA(m)
if m==nil then return false end
if m.playerIndex==0 then G.slither_frame(m)end
OF.util.optional("set_character_animation",nil,m,rawget(_G,"CHAR_ANIM_IDLE_HEAD_CENTER")or 0)
m.vel.y=0
perform_ground_step(m)
return false
end
G.act_slither=aA
if K.ACT~=nil then at_load("hook_mario_action",K.ACT,{every_frame=aA})end
function G.mount(m)
if m==nil or K.ACT==nil or G.coiling(m)then return false end
set_mario_action(m,K.ACT,0)
return true
end
K.BOT_GI=100
K.BOT_ROWS={"ofM_CoilBot1","ofM_CoilBot2","ofM_CoilBot3","ofM_CoilBot4","ofM_CoilBot5","ofM_CoilBot6",
"ofM_CoilBot7","ofM_CoilBot8","ofM_CoilBot9","ofM_CoilBot10","ofM_CoilBot11","ofM_CoilBot12"}
K.BOT_CUT="ofM_CoilBotCut"
K.BOT_PACKET="cbp"
K.MAKE_ROOM="cbmr"
K.BOT_SEND=3
K.BOT_PER_PACKET=6
K.BOT_CHECK=30
K.BOT_LOOSE=262144
K.BOT_SIGHT=700
local J={list={},view={},rows={},frame=0,final={},hits={}}
G.bots=J
function G.bots_forget()
J.list,J.view,J.rows,J.hits={},{},{},{}
J.frame,J.started,J.cap,J.startHumans=0,false,0,nil
J.cutSeq,J.cutAt,J.cutSaid=0,-100,nil
end
G.bots_forget()
function G.is_bot(cA)
return type(cA)=="number"and cA>K.BOT_GI and cA<=K.BOT_GI+OF.botbrain.K.MOST
end
function G.seed()
local a=G.arena()
return a~=nil and a.seed or 0
end
function G.name_of(gi,bD)
if G.is_bot(gi)then
local bT=gi-K.BOT_GI
return bD and OF.botbrain.board_name(bT,G.seed())or OF.botbrain.name(bT,G.seed())
end
local cT=gi~=nil and gi>=0 and OF.util.local_from_global(gi)or nil
local cB=cT~=nil and gNetworkPlayers[cT]or nil
return cB~=nil and(bD and cB.name or OF.flat.plain_name(cB.name))or nil
end
function G.bot_pick()
if OF.teams.in_play()then return"off"end
return OF.gamemodes.option_now("bots")or"off"
end
function G.pack_bot_row(round,b)
return string.format("%.0f %.0f %.0f %.2f %.0f %.0f %.0f %.0f %.0f",round,b.seq,math.floor(b.mass+0.5),
b.born,b.sprinting and 1 or 0,b.hitSeq,b.killer or-1,b.hitAt or 0,b.hitMass or 0)
end
function G.bot_row(bp)
local text=gGlobalSyncTable[K.BOT_ROWS[bp]]
local kept=J.rows[bp]
if kept==nil or kept.text~=text then
local got=nil
if type(text)=="string"then
local r,seq,cC,cD,bU,bV,bW,ch,bK=string.match(text,
"^(%-?%d+) (%d+) (%d+) (%-?[%d%.]+) ([01]) (%d+) (%-?%d+) (%d+) (%d+)$")
if r~=nil then
got={round=tonumber(r),seq=tonumber(seq),mass=math.min(99999,tonumber(cC)),
born=tonumber(cD),sprint=bU=="1",hitSeq=tonumber(bV),
killer=tonumber(bW),hitAt=tonumber(ch),hitMass=math.min(99999,tonumber(bK))}
end
end
kept={text=text,got=got}
J.rows[bp]=kept
end
local got=kept.got
if got==nil then return nil end
if got.round~=(OF.packet_round~=nil and OF.packet_round()or got.round)then return nil end
return got
end
function G.bot_publish(b,force)
if not force and J.frame-b.rowAt<K.ROW_EVERY then return false end
local round=OF.packet_round~=nil and OF.packet_round()or 0
local seq=b.seq
b.seq=0
local bX=G.pack_bot_row(round,b)
b.seq=seq
if not force and bX==b.rowSaid then return false end
b.seq=b.seq+1
b.rowSaid,b.rowAt=bX,J.frame
OF.gamemodes.publish(K.BOT_ROWS[b.slot],G.pack_bot_row(round,b))
return true
end
function G.bot_spawn(b)
local a=G.arena()
local F=OF.flat.field
if a==nil or F==nil then return false end
local ap={}
for _,c in pairs(N.coils)do
if c.live and c.bot~=b.slot then
ap[#ap+1]={x=c.x,z=c.z,r=300}
local c1=c.path
for i=c1.first,c1.n,12 do ap[#ap+1]={x=c1.x[i],z=c1.z[i],r=c.w}end
end
end
local a1=OF.flat.fair_spot(F,b.gi,b.lives,ap,10)
b.x,b.z=a1~=nil and a1.x or a.x,a1~=nil and a1.z or a.z
b.heading=math.floor(math.atan(a.x-b.x,a.z-b.z)*0x8000/math.pi)&0xFFFF
b.mass,b.sprinting,b.born,b.deadAt,b.lives=K.START,false,G.now(),nil,b.lives+1
b.brain.want,b.brain.sprint=b.heading,false
G.bot_publish(b,true)
return true
end
function G.bot_new(a2)
local b={slot=a2,gi=K.BOT_GI+a2,mass=0,born=0,lives=0,heading=0,seq=0,
rowAt=-100,hitSeq=0,x=0,z=0,sprinting=false,crumbs={},crumbAt=0}
b.brain=OF.botbrain.brain(a2,G.seed())
J.list[a2]=b
G.bot_spawn(b)
return b
end
function G.bot_remove(b)
OF.gamemodes.publish(K.BOT_ROWS[b.slot],"")
J.list[b.slot]=nil
N.coils[b.gi]=nil
end
function G.bot_count()
local n=0
for _ in pairs(J.list)do n=n+1 end
return n
end
function G.bot_smallest()
local low,bq=nil,math.huge
for _,b in pairs(J.list)do
if b.mass<bq or(b.mass==bq and low~=nil and b.slot>low.slot)then low,bq=b,b.mass end
end
return low
end
function G.humans()
return#OF.gamemodes.with_role(K.ROLE)
end
function G.fixed_want()
local more=G.humans()-(J.startHumans or G.humans())
return math.max(0,math.min(J.cap,J.cap-more))
end
function G.bots_fill()
local pick=G.bot_pick()
local want=OF.botbrain.fills(pick)and OF.botbrain.wanted(pick,G.humans())or G.fixed_want()
if pick=="off"then want=0 end
local have=G.bot_count()
while have>want do
G.bot_remove(G.bot_smallest())
have=have-1
end
for bY=1,OF.botbrain.K.MOST do
if have>=want then break end
if J.list[bY]==nil then
G.bot_new(bY)
have=have+1
end
end
end
function G.bot_make_room()
if not G.authority()then
if OF.util.is_host()then return OF.gamemodes.hand_to_room(K.MAKE_ROOM,{})end
return false
end
if not J.started then return false end
local b=G.bot_smallest()
if b==nil then return false end
G.bot_remove(b)
return true
end
local bb,bd,bf,R,O,br={},{},{},{},{},{}
function G.bot_view(b,a,F)
local x,z=b.x,b.z
local aw=K.BOT_SIGHT
local n,h=0,0
for cU,c in pairs(N.coils)do
if c.live and cU~=b.gi then
local cm=c.path
if x>cm.minX-aw and x<cm.maxX+aw and z>cm.minZ-aw and z<cm.maxZ+aw then
for i=cm.first,cm.n-1,3 do
local px,pz=cm.x[i],cm.z[i]
if n<140 and math.abs(px-x)<aw and math.abs(pz-z)<aw then
n=n+1
bb[n],bd[n],bf[n]=px,pz,c.w
end
end
end
if math.abs(c.x-x)<900 and math.abs(c.z-z)<900 then
h=h+1
local e=R[h]or{}
R[h]=e
e.x,e.z,e.yaw,e.w,e.mass,e.owner=c.x,c.z,c.yaw,c.w,c.mass,cU
e.speed=c.sprint and K.SPRINT or K.SPEED
end
end
end
for i=h+1,#R do R[i]=nil end
local k=0
local a3=OF.flat.K.CELL
local ax=700
for c8=math.floor((x-ax)/a3),math.floor((x+ax)/a3)do
for c9=math.floor((z-ax)/a3),math.floor((z+ax)/a3)do
local list=F.cells[c8*4096+c9]
if list~=nil then
for s in pairs(list)do
if not F.gone[s]and k<40 then
k=k+1
local p=O[k]or{}
O[k]=p
p.x,p.z,p.v=F.px[s],F.pz[s],F.value
end
end
end
end
end
if F.looseCount>0 then
for _,l in pairs(F.loose)do
if k<64 and math.abs(l.x-x)<ax and math.abs(l.z-z)<ax then
k=k+1
local p=O[k]or{}
O[k]=p
p.x,p.z,p.v=l.x,l.z,l.v
end
end
end
for i=k+1,#O do O[i]=nil end
local v=br
v.x,v.z,v.yaw,v.w=x,z,b.heading,G.width(b.mass)
v.speed,v.turn,v.mass,v.sprintMin=b.sprinting and K.SPRINT or K.SPEED,K.TURN,b.mass,K.SPRINT_MIN
v.px,v.pz,v.pw,v.n=bb,bd,bf,n
v.heads,v.pellets=R,O
v.cx,v.cz,v.radius=a.x,a.z,a.reach
v.headShare,v.bodyShare=K.HEAD_SHARE,K.BODY_SHARE
v.frame=J.frame
return v
end
function G.bot_break(b,bZ)
b.hitSeq,b.killer,b.hitAt,b.hitMass=b.hitSeq+1,bZ or-1,math.floor(G.now()*10),b.mass
b.mass,b.sprinting,b.deadAt=0,false,G.now()
G.bot_publish(b,true)
end
function G.bot_cut(b)
if J.frame-J.cutAt<K.CUT_GAP then return false end
local mine=N.coils[b.gi]
if mine==nil or not mine.live then return false end
for da,c in pairs(N.coils)do
if c.live and c.bot==nil and not c.shield and G.nose_on_body(mine.path,c.x,c.z,c.yaw,c.w,mine.w)then
J.cutSeq,J.cutAt=J.cutSeq+1,J.frame
local round=OF.packet_round~=nil and OF.packet_round()or 0
OF.util.publish(K.BOT_CUT,string.format("%.0f %.0f %.0f %.1f %.0f",round,J.cutSeq,da,G.now(),b.gi))
return true
end
end
return false
end
local T,aq={},{}
function G.bot_claims()
for i=#T,1,-1 do T[i]=nil end
local round=OF.packet_round~=nil and OF.packet_round()or 0
local now=G.now()
for _,entry in ipairs(OF.util.connected_players())do
local i,cE=entry.localIndex,entry.np
local row=i~=0 and gPlayerSyncTable[i]or nil
local aR=row~=nil and row[K.CUT]or nil
if type(aR)=="string"and aR~=""and aq[cE.globalIndex]~=aR then
aq[cE.globalIndex]=aR
local r,_,bg,at=string.match(aR,"^(%-?%d+) (%d+) (%d+) (%-?[%d%.]+)$")
if tonumber(r)==round and G.is_bot(tonumber(bg))and tonumber(at)~=nil
and math.abs(now-tonumber(at))<=K.CUT_FRESH then
T[#T+1]={gi=cE.globalIndex,victim=tonumber(bg)}
end
end
end
return T
end
function G.bot_frame(b,a,F,b_,ab)
local now=G.now()
if b.mass<=0 then
if b.deadAt~=nil and now-b.deadAt>=K.RESPAWN_SECONDS then G.bot_spawn(b)end
return ab
end
local ad=b.brain
if OF.botbrain.due(ad,J.frame,ab)then
OF.botbrain.coil_think(ad,G.bot_view(b,a,F))
ab=ab+1
end
if ad.want~=nil then b.heading=G.turn_toward(b.heading,ad.want,K.TURN)end
if not ad.urgent and(J.frame+b.slot)%2==0 and J.frame-(ad.lastAt or 0)>=2 then
local w0=G.width(b.mass)
local db,dc=b.x+ak(b.heading)*K.SPEED*5,b.z+al(b.heading)*K.SPEED*5
for dd,c in pairs(N.coils)do
if c.live and dd~=b.gi and G.on_body(c.path,db,dc,w0,c.w,0,30)then
ad.urgent=true
break
end
end
end
b.sprinting=ad.sprint==true and b.mass>K.SPRINT_MIN
local speed=b.sprinting and K.SPRINT or K.SPEED
b.x,b.z=b.x+ak(b.heading)*speed,b.z+al(b.heading)*speed
local w=G.width(b.mass)
local got=OF.flat.eat(F,b.x,b.z,w*0.6+22)
if got>0 then b.mass=b.mass+got end
if b.sprinting then
b.mass=b.mass-K.SPRINT_BURN
local mine=N.coils[b.gi]
local cF=mine~=nil and mine.path or nil
if J.frame-b.crumbAt>=K.CRUMB_EVERY and cF~=nil and cF.n>=cF.first then
b.crumbAt=J.frame
b.crumbs[#b.crumbs+1]={x=cF.x[cF.first],z=cF.z[cF.first],v=K.CRUMB_VALUE,hue=(b.slot%8)+1}
end
end
if#b.crumbs>=K.CRUMB_BATCH or(#b.crumbs>0 and not b.sprinting)then
OF.flat.drop(F,b.crumbs)
b.crumbs={}
end
if now-b.born>=K.SHIELD_SECONDS then
local dx,dz=b.x-a.x,b.z-a.z
if dx*dx+dz*dz>(a.reach-w*0.3)^2 then
G.bot_break(b,-1)
return ab
end
for cV,c in pairs(N.coils)do
if c.live and cV~=b.gi and G.nose_on_body(c.path,b.x,b.z,b.heading,w,c.w)then
G.bot_break(b,cV)
return ab
end
end
for _,aM in ipairs(b_)do
if aM.victim==b.gi and G.cut_holds(aM.gi,b.x,b.z,w,speed,b.heading)then
aM.victim=nil
G.bot_break(b,aM.gi)
return ab
end
end
end
G.bot_cut(b)
G.bot_publish(b,false)
return ab
end
function G.bot_send()
if not G.authority()or J.frame%K.BOT_SEND~=0 then return 0 end
local ay,bs={},0
for bt=1,OF.botbrain.K.MOST do
local b=J.list[bt]
if b~=nil and b.mass>0 then
ay[#ay+1]=string.format("%.0f,%.0f,%.0f,%.0f,%.0f",bt,b.x,b.z,
math.floor(b.heading*360/65536+0.5)%360,b.sprinting and 1 or 0)
end
if#ay==K.BOT_PER_PACKET or(bt==OF.botbrain.K.MOST and#ay>0)then
local data=OF.packet_stamp({ofp=K.BOT_PACKET,f=J.frame,p=table.concat(ay,";")})
if OF.util.is_host()then OF.groups.send("MODE",data,true)
else OF.gamemodes.room_send_all(data,true)end
bs=bs+1
ay={}
end
end
return bs
end
function G.hear_bots(data)
if G.authority()then return false end
for word in string.gmatch(data.p,"[^;]+")do
local aB,x,z,cW,b0=string.match(word,"^(%d+),(%-?%d+),(%-?%d+),(%d+),([01])$")
aB=tonumber(aB)
if aB~=nil and aB>=1 and aB<=OF.botbrain.K.MOST then
local v=J.view[aB]
if v==nil then
v={}
J.view[aB]=v
end
if v.f==nil or data.f>v.f or data.f<v.f-3000 then
v.f,v.x,v.z=data.f,tonumber(x),tonumber(z)
v.yaw=math.floor(tonumber(cW)*65536/360+0.5)&0xFFFF
v.sprint,v.at=b0=="1",J.frame
if v.sx==nil or math.abs(v.sx-v.x)+math.abs(v.sz-v.z)>400 then v.sx,v.sz=v.x,v.z end
end
end
end
return true
end
function G.bot_roll(cG)
local v=J.view[cG]
if v==nil or v.x==nil then return nil end
local bE=math.min(12,J.frame-v.at)
local speed=v.sprint and K.SPRINT or K.SPEED
local de,df=v.x+ak(v.yaw)*speed*bE,v.z+al(v.yaw)*speed*bE
v.sx,v.sz=v.sx+(de-v.sx)*0.5,v.sz+(df-v.sz)*0.5
return v.sx,v.sz,v.yaw,v.sprint
end
function G.bot_adopt(a)
local n=0
for aC=1,OF.botbrain.K.MOST do
local row=J.list[aC]==nil and G.bot_row(aC)or nil
local v=J.view[aC]
if row~=nil and(row.mass<=0 or(v~=nil and v.x~=nil))then
local b={slot=aC,gi=K.BOT_GI+aC,mass=row.mass,born=row.born,lives=1,
heading=v~=nil and v.yaw or 0,seq=row.seq,rowAt=-100,hitSeq=row.hitSeq,
killer=row.killer,hitAt=row.hitAt,hitMass=row.hitMass,
x=v~=nil and v.x or a.x,z=v~=nil and v.z or a.z,
sprinting=false,crumbs={},crumbAt=0}
b.brain=OF.botbrain.brain(aC,G.seed())
b.brain.want,b.brain.sprint=b.heading,false
if b.mass<=0 then b.mass,b.deadAt=0,G.now()end
J.list[aC]=b
n=n+1
end
end
return n
end
function G.bots_frame(b1)
local a,F=G.arena(),OF.flat.field
if a==nil or F==nil or F.owner~=K.KEY or not G.in_room(0)then return end
if not J.started then
J.started=true
J.cap=OF.botbrain.wanted(G.bot_pick(),G.humans())
J.startHumans=G.humans()
G.bot_adopt(a)
G.bots_fill()
elseif J.frame%K.BOT_CHECK==0 then
G.bots_fill()
end
local bF=0
for cH=1,OF.botbrain.K.MOST do
local b=J.list[cH]
if b~=nil then bF=G.bot_frame(b,a,F,b1,bF)end
end
G.bot_send()
end
function G.bots_snapshot(bG,now,live)
local host=G.authority()
for aD=1,OF.botbrain.K.MOST do
local x,z,yaw,aJ,aS,aT
if host then
local b=J.list[aD]
if b~=nil and b.mass>0 then x,z,yaw,aJ,aS,aT=b.x,b.z,b.heading,b.mass,b.born,b.sprinting end
elseif live then
local got=G.bot_row(aD)
if got~=nil and got.mass>0 then
x,z,yaw,aT=G.bot_roll(aD)
aJ,aS=got.mass,got.born
end
end
if x~=nil then
local cX=K.BOT_GI+aD
local c=bG[cX]
if c==nil then
c={path=G.new_path()}
bG[cX]=c
end
local cN=c.path
if c.born~=aS or cN.hx==nil or math.abs(cN.hx-x)+math.abs(cN.hz-z)>500 then
G.seed_path(cN,x,z,yaw,G.length(aJ))
c.px,c.pz=x,z
else
c.px,c.pz=c.x,c.z
end
c.x,c.z,c.yaw=x,z,yaw
c.mass,c.born,c.sprint=aJ,aS,aT
c.w=G.width(aJ)
G.extend_path(cN,x,z,G.length(aJ))
G.path_box(cN,me.frame)
c.r,c.g,c.b=OF.botbrain.colour(aD)
c.name=OF.botbrain.name(aD,G.seed())
c.shield=now-(aS or 0)<K.SHIELD_SECONDS
c.mine,c.localIndex,c.bot,c.live=false,nil,aD,true
end
end
end
function G.bots_hits()
local live=OF.gamemodes.state()==OF.gamemodes.ACTIVE
for aa=1,OF.botbrain.K.MOST do
local got=G.bot_row(aa)
if got~=nil and got.hitSeq>0 and J.hits[aa]~=got.hitSeq then
J.hits[aa]=got.hitSeq
if G.now()-got.hitAt/10<=K.HIT_NEWS then
local c=N.coils[K.BOT_GI+aa]
if c~=nil then
G.lay_remains(aa,got.hitSeq,c.path,got.hitMass,K.BOT_LOOSE)
c.path.hx=nil
end
if OF.util.asks(OF.hud,"feed_push")then
local by=got.killer>=0 and G.name_of(got.killer,true)or nil
local name=OF.botbrain.board_name(aa,G.seed())
if by~=nil then
OF.hud.feed_push({left=by,icon="kill",right=name,
mine=got.killer==OF.flat.my_global()})
else
OF.hud.feed_push({left=OF.lang.fill("@ ran off the field",name),mine=false})
end
if got.killer==OF.flat.my_global()then OF.gamemodes.cue("good")end
end
end
end
if live then
if got~=nil then
local row=J.final[aa]or{}
J.final[aa]=row
row.name,row.score,row.bot=OF.botbrain.board_name(aa,G.seed()),math.floor(got.mass+0.5),aa
row.right=tostring(row.score)
else
J.final[aa]=nil
end
end
end
end
function G.bot_cut_on_me(m,w)
local aU=gGlobalSyncTable[K.BOT_CUT]
if type(aU)~="string"or aU==""or aU==J.cutSaid then return nil end
J.cutSaid=aU
local r,_,b2,at,b3=string.match(aU,"^(%-?%d+) (%d+) (%d+) (%-?[%d%.]+) (%d+)$")
local round=OF.packet_round~=nil and OF.packet_round()or 0
b3=tonumber(b3)
if tonumber(r)==round and tonumber(b2)==OF.flat.my_global()and tonumber(at)~=nil
and math.abs(G.now()-tonumber(at))<=K.CUT_FRESH and G.is_bot(b3)
and G.cut_holds(b3,m.pos.x,m.pos.z,w,G.speed_now(),m.faceAngle.y)then
return b3
end
return nil
end
local U={}
local function aL(x,y)
if x.score~=y.score then return x.score>y.score end
return x.name<y.name
end
function G.with_bots(aN)
for _,row in pairs(J.final)do aN[#aN+1]=row end
table.sort(aN,aL)
return aN
end
function G.board()
for i=#U,1,-1 do U[i]=nil end
local any=false
for _,entry in ipairs(OF.gamemodes.played())do
local li=entry.localIndex
local bH=OF.gamemodes.final_of(li)
local score=bH~=nil and bH.score or OF.util.score(li)
if score>0 then any=true end
U[#U+1]={localIndex=li,name=entry.np.name,score=score,right=tostring(score)}
end
for _,row in pairs(J.final)do if row.score>0 then any=true end end
if not any then return{}end
return G.with_bots(U)
end
local mode={
key="coilclash",
ownBody=function(dg)return OF.gamemodes.role(dg)==K.ROLE end,
hearsAll=true,
name="Coil Clash",
blurb="grow your coil - make the others run into it",
blurbTeams="grow your coils - the side with the most length wins",
how="You are a coil that never stops; pellets grow you.\n"
.."Nose into another coil and you break up; a coil ramming your side breaks.\n"
.."Your own coil never hurts you - so cut the others off.\n"
.."Hold A to sprint: it burns length and leaves crumbs.\n"
.."Broken up? You come back short. Longest coil wins.",
aims={[K.ROLE]="Grow, and make the others run into you."},
minPlayers=2,
maps={"empty"},
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
noNametags=true,
defaultLimit=180,
music=SEQ_EVENT_POWERUP,
teams=true,
fourSides=true,
sidesStages={empty=4},
options={
OF.gamemodes.SIDES_ROW,
{key="goal",name="Length to win",
help="the first coil this long wins at once",
choices={
{key="off",name="off",help="the longest coil at the clock wins"},
{key="l100",name="100",help="a short clash"},
{key="l200",name="200",help="a proper clash"},
{key="l400",name="400",help="for a long clock"},
}},
{key="size",name="Field size",
help="the field's size - it grows with the players",
choices={
{key="normal",name="normal",help="the size for the players"},
{key="small",name="small",help="coils everywhere"},
{key="large",name="large",help="space to grow in peace"},
}},
{key="pellets",name="Pellets",
help="how much there is to eat",
choices={
{key="normal",name="normal",help="the amount for the players"},
{key="rich",name="rich",help="everybody grows fast"},
{key="sparse",name="sparse",help="a broken coil is the meal"},
}},
OF.botbrain.option_row(),
},
}
G.mode=mode
function mode.setup(players)
OF.util.publish(K.ARENA_KEY,"")
J.final={}
for _,entry in ipairs(players)do OF.gamemodes.set_role(entry.localIndex,K.ROLE)end
return true
end
G.PLACES={empty={x=0,z=0,y=1}}
function G.publish_arena(cI)
local n=#G.seats()
n=n+OF.botbrain.wanted(G.bot_pick(),n)
local text=OF.flat.arena_text(K.ARENA_KEY,G.field_radius(n,OF.gamemodes.option_now("size")),n,cI,
G.PLACES.empty)
if text==nil then return G.arena()~=nil end
OF.util.publish(K.ARENA_KEY,text)
return true
end
function mode.pin()
G.publish_arena(true)
end
mode.leadPin={
hand=true,
relays={K.BOT_PACKET},
relayTo=function(dj,dh)
return OF.groups.hears("MODE",dh)==true
end,
keys=function()
local list={K.ARENA_KEY,K.BOT_CUT}
for _,key in ipairs(K.BOT_ROWS)do list[#list+1]=key end
return list
end,
handed=function(tag)
if tag==K.MAKE_ROOM then G.bot_make_room()end
end,
}
function G.authority()
if type(OF.gamemodes.room_hand)~="function"then return OF.util.is_host()end
return OF.gamemodes.room_hand(mode)==true
end
function mode.rejoin_fresh()
me.mass,me.started,me.deadAt,me.sprinting=0,false,nil,false
G.bonus,G.scoreSaid=0,0
end
function mode.on_start()
G.forget()
G.bots_forget()
J.final={}
OF.util.publish_row(0,"ofScore",0)
G.bonus,G.scoreSaid=0,0
end
function mode.late_join(a4)
OF.gamemodes.set_role(a4,K.ROLE)
G.bot_make_room()
return K.ROLE
end
function G.open_field()
local a=G.arena()
if a==nil then return nil end
local F=OF.flat.field
if F~=nil and F.seed==a.seed and F.owner==K.KEY then return F end
F=OF.flat.open({seed=a.seed,slots=G.pellet_slots(a.n,OF.gamemodes.option_now("pellets")),
radius=a.reach,x=a.x,z=a.z,period=K.PELLET_PERIOD,value=1,margin=120})
F.owner=K.KEY
return F
end
function mode.scenery()
me.frame=me.frame+1
J.frame=J.frame+1
if J.started and not G.authority()then J.list,J.started={},false end
if OF.util.is_host()then
local aV=OF.gamemodes.state()==OF.gamemodes.COUNTDOWN
local a=aV and G.arena()or nil
local cJ=gNetworkPlayers[0]
if a~=nil and cJ~=nil and(a.level~=cJ.currLevelNum or a.area~=cJ.currAreaIndex)then
OF.util.publish(K.ARENA_KEY,"")
end
G.publish_arena(aV)
end
local F=G.open_field()
if F==nil then return end
OF.flat.tick(F,G.now())
G.snapshot()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
G.hold_on_spot()
return
end
G.hits_frame()
G.bots_hits()
end
function G.hold_on_spot()
local m=gMarioStates[0]
if m==nil or OF.gamemodes.role(0)~=K.ROLE or not G.in_room(0)then return end
if not OF.util.can_play(0)then return end
local X=me.spot or G.start_spot(OF.flat.my_global())
if X==nil then return end
if me.spot==nil then
me.spot=X
OF.net.snap_to(X.x,X.y+10,X.z,X.yaw)
me.camX,me.camZ=X.x,X.z
end
G.mount(m)
m.pos.x,m.pos.z=X.x,X.z
m.faceAngle.y=X.yaw
m.vel.x,m.vel.z,m.forwardVel=0,0,0
me.heading=X.yaw
end
K.LATE_SECONDS=3
function G.first_spot(m)
if G.now()>K.LATE_SECONDS then return G.fair_spot()or G.start_spot(OF.flat.my_global())end
local aK=G.start_spot(OF.flat.my_global())
if aK==nil then return nil end
me.spot=aK
me.heading=aK.yaw
if math.abs(m.pos.x-aK.x)+math.abs(m.pos.z-aK.z)<60 then return nil end
return aK
end
function mode.update()
local m=gMarioStates[0]
if m==nil or OF.gamemodes.role(0)~=K.ROLE then return end
if not OF.util.can_play(0)or not G.in_room(0)or OF.flat.field==nil then return end
if not G.coiling(m)and(m.health or 0)>=0x100 then G.mount(m)end
if not me.started then
me.started=true
G.spawn(G.first_spot(m))
return
end
if me.mass<=0 then
if me.deadAt~=nil and G.now()-me.deadAt>=K.RESPAWN_SECONDS then
G.spawn(G.fair_spot()or G.start_spot(OF.flat.my_global()))
end
return
end
G.grow_frame(m)
end
function mode.before_mario_update(m)
if OF.gamemodes.role(0)~=K.ROLE or not G.coiling(m)then return end
local c=m.controller
if c==nil then return end
local sx,sy=c.stickX or 0,c.stickY or 0
local cY,di=OF.flat.pointer_dir()
if sx*sx+sy*sy>20*20 then
me.want=math.floor(math.atan(sx,-sy)*0x8000/math.pi)&0xFFFF
elseif cY~=nil then
me.want=math.floor(math.atan(cY,di)*0x8000/math.pi)&0xFFFF
else
me.want=nil
end
me.sprint=(c.buttonDown&A_BUTTON)~=0 or OF.flat.mouse("left",true)
c.buttonPressed=c.buttonPressed&~(A_BUTTON|B_BUTTON|Z_TRIG)
end
function G.goal()
return K.GOALS[OF.gamemodes.option_now("goal")or"off"]or 0
end
local function ai(a5)
local row=gPlayerSyncTable[a5]
return math.floor((row~=nil and tonumber(row.ofScore))or 0)
end
G.score_of=ai
function mode.host_update()
G.publish_arena(true)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
G.bots_frame(G.bot_claims())
local a6=G.goal()
if a6<=0 then return end
if OF.teams.in_play()then
if OF.flat.top_side_score()>=a6 then OF.flat.finish_sides()end
return
end
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do
local length=ai(entry.localIndex)
if length>=a6 and entry.np~=nil then
OF.gamemodes.room_finish("@ grew to @ and won.",entry.np.name,entry.np.name,tostring(length))
return
end
end
for b4=1,OF.botbrain.K.MOST do
local b=J.list[b4]
if b~=nil and b.mass>=a6 then
local name=OF.botbrain.board_name(b4,G.seed())
OF.gamemodes.room_finish("@ grew to @ and won.",name,name,tostring(math.floor(b.mass)))
return
end
end
end
function mode.alone_ok()
if OF.teams.in_play()then return false end
local pick=OF.gamemodes.option_showing(mode.key,"bots")
return pick~=nil and pick~="off"
end
function mode.still_winnable()
local n=0
for _ in pairs(J.final)do n=n+1 end
return#OF.gamemodes.with_role(K.ROLE)+n>=2
end
function G.best_all(score)
local best,names=OF.gamemodes.best_of(OF.gamemodes.with_role(K.ROLE),
function(entry)return score(entry.localIndex)end)
for _,row in pairs(J.final)do
if best==nil or row.score>best then
best,names=row.score,{row.name}
elseif row.score==best then
names[#names+1]=row.name
end
end
table.sort(names)
return best,names
end
function mode.cluster()
return OF.gamemodes.side_cluster(function(key)return OF.teams.score(key)end,G.goal())
end
function mode.on_timeout()
if OF.teams.in_play()then
OF.flat.finish_sides()
return
end
local best,names=G.best_all(ai)
if best==nil or best<=0 then
OF.gamemodes.finish("Nobody is left on the field.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill("Time - a draw at @.",tostring(best)))
else
OF.gamemodes.finish("@ won - the longest coil.",names[1],names[1])
end
end
function mode.terms()
local a7=G.goal()
if OF.teams.in_play()then
if a7>0 then return OF.lang.fill("first side to length @, or the most length at the clock",tostring(a7))end
return OF.lang.t("the side with the most length at the clock")
end
if a7>0 then return OF.lang.fill("first to length @, or the longest coil at the clock",tostring(a7))end
return OF.lang.t("the longest coil at the clock")
end
function mode.cleanup()
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
OF.flat.release_pointer()
if m~=nil and G.coiling(m)then set_mario_action(m,ACT_IDLE,0)end
OF.util.publish_row(0,K.ROW,"")
OF.util.publish_row(0,K.HIT,"")
OF.util.publish_row(0,K.CUT,"")
if OF.util.is_host()then
OF.util.publish(K.ARENA_KEY,"")
for cK=1,OF.botbrain.K.MOST do OF.gamemodes.publish(K.BOT_ROWS[cK],"")end
OF.util.publish(K.BOT_CUT,"")
end
if OF.flat.field~=nil and OF.flat.field.owner==K.KEY then OF.flat.close()end
G.forget()
G.bots_forget()
return true
end
function mode.standing(a8)
if not OF.util.can_play(a8)then return"AWAY"end
return nil
end
function mode.controls_lines()
return{OF.lang.t("Stick or mouse - steer"),OF.lang.t("Hold A or left mouse button - sprint (burns length)")}
end
function G.focus()
local bI=N.coils
local mine=bI[OF.flat.my_global()]
if mine~=nil and mine.live then return mine end
local best,bJ=nil,-1
for _,c in pairs(bI)do
if c.live and c.mass>bJ then best,bJ=c,c.mass end
end
return best
end
function G.draw_coil(c,ci)
local aW=OF.flat
local cL=c.path
local w=c.w
local aG=math.max(1,math.floor(w*0.5/K.STEP+0.5))
local aO=(c.shield and ci)and 140 or 255
local hx,hz=c.x-c.px,c.z-c.pz
if c.sprint then
aW.sprite("of_flat_glow",c.x,c.z,w*2.6,c.r,c.g,c.b,110,c.px,c.pz)
end
local links=0
local offset=(cL.n-cL.first)%aG
for i=cL.first+offset,cL.n-1,aG do
local band=math.floor(i/aG)%4==0
local k=band and 0.78 or 1
local aX=(i-cL.first)/aG
local size=w*(aX<6 and(0.55+0.075*aX)or 1)
if aW.sprite("of_flat_scale",cL.x[i],cL.z[i],size,(c.r*k)//1,(c.g*k)//1,(c.b*k)//1,aO)then
links=links+1
end
end
aW.sprite("of_flat_scale",c.x,c.z,w*1.12,c.r,c.g,c.b,aO,c.px,c.pz)
local fx,fz=ak(c.yaw),al(c.yaw)
local cZ,c_=fz,-fx
for b5=-1,1,2 do
local ex=c.x+fx*w*0.42+cZ*w*0.48*b5
local ez=c.z+fz*w*0.42+c_*w*0.48*b5
aW.sprite("of_flat_disc",ex,ez,w*0.36,250,250,250,aO,ex-hx,ez-hz)
aW.sprite("of_flat_disc",ex+fx*w*0.12,ez+fz*w*0.12,w*0.19,16,16,24,aO,
ex+fx*w*0.12-hx,ez+fz*w*0.12-hz)
end
return links
end
local order={}
local function bL(x,y)return x.mass<y.mass end
function mode.underlay()
local a=G.arena()
local aj=OF.flat
if a==nil or not aj.stands_here(a,0)then return end
local focus=G.focus()
local cj,ck,want=a.x,a.z,a.reach*1.05
if focus~=nil then
cj,ck=focus.x,focus.z
want=K.SPAN_BASE+K.SPAN_PER*focus.w
end
local cut=me.span==nil
me.span=cut and want or me.span+(want-me.span)*K.SPAN_EASE
if me.camX==nil or cut then me.camX,me.camZ=cj,ck end
local own=focus~=nil and focus.mine
me.camX=own and cj or me.camX+(cj-me.camX)*0.12
me.camZ=own and ck or me.camZ+(ck-me.camZ)*0.12
aj.begin()
aj.look(me.camX,me.camZ,me.span,cut)
aj.floor("weave",{radius=a.reach,x=a.x,z=a.z})
aj.draw_pellets(aj.field,K.PELLET_RADIUS,function(v)return 12+math.sqrt(v)*7 end)
local n=0
for _,c in pairs(N.coils)do
if c.live then
n=n+1
order[n]=c
end
end
for i=n+1,#order do order[i]=nil end
table.sort(order,bL)
local cl=math.floor(me.frame/4)%2==0
local links=0
for _,c in ipairs(order)do links=links+G.draw_coil(c,cl)end
G.linksDrawn=links
for _,c in ipairs(order)do
if aj.on_screen(c.x,c.z,c.w*3)then
aj.label(c.name,c.x,c.z-c.w*2.1,c.w*0.9,255,255,255,255,nil,11,30)
end
end
aj.finish()
end
function mode.hud()
if OF.gamemodes.role(0)~=K.ROLE then OF.flat.release_pointer()return end
if not G.in_room(0)then
OF.flat.release_pointer()
OF.gamemodes.away_banner("You are not on the field")
return
end
local m0=gMarioStates[0]
if G.coiling(m0)then OF.flat.read_pointer(m0.pos.x,m0.pos.z)else OF.flat.release_pointer()end
if OF.util.asks(OF.util,"legend")then OF.util.legend(mode.controls_lines())end
if OF.util.asks(OF.hud,"state_line")then
if me.mass<=0 and me.started then
local left=math.max(0,K.RESPAWN_SECONDS-(G.now()-(me.deadAt or 0)))
OF.hud.state_line("coilstate",OF.lang.fill("Back in @",string.format("%.0f",math.ceil(left))),
{prio=60,tone="mute"})
else
local b6=G.goal()
local text=b6>0
and OF.lang.fill("Length @ / @",tostring(math.floor(me.mass+0.5)),tostring(b6))
or OF.lang.fill("Length @",tostring(math.floor(me.mass+0.5)))
OF.hud.state_line("coilstate",text,{prio=50,tone="mute"})
end
end
local a9=G.with_bots(OF.gamemodes.score_board(K.ROLE,ai))
if OF.util.asks(OF.gamemodes,"board_cap")then
a9=OF.gamemodes.board_cap(a9,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(djui_hud_get_screen_width()*0.03,djui_hud_get_screen_height()*0.24,
OF.lang.t("Length"),a9,{width=200,column=130})
end
mode.boardOwn=true
mode.board=G.board
mode.contract={
syncKeys={"ofM_CoilArena","ofM_CoilBotCut",
"ofM_CoilBot1","ofM_CoilBot2","ofM_CoilBot3","ofM_CoilBot4","ofM_CoilBot5","ofM_CoilBot6",
"ofM_CoilBot7","ofM_CoilBot8","ofM_CoilBot9","ofM_CoilBot10","ofM_CoilBot11","ofM_CoilBot12"},
leaves=function(_,_)end,
endStats={},
controls={},
rules="Grow your coil and cut the others off - only the nose counts: a nose into another coil breaks it up, a coil rammed in the side lives. The longest coil wins.",
}
if OF.packet_kind~=nil then
OF.packet_kind(K.BOT_PACKET,{round=true,fields={f="int",p="str"}},G.hear_bots)
end
OF.gamemodes.register(mode)
