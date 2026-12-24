OF=OF or{}
OF.kohit=OF.kohit or{}
local G=OF.kohit
G.LAG_MOST=10
G.LAG_SHIELD=0.67
G.SHAKE=3
G.DI_MOST=18
G.LEDGE_SAFE=15
G.JUGGLE_GAP=6
G.STRONG=12
G.CROUCH_KEEP=0.67
G.SDI_STEP=8
G.HITBOX_SCALE=1
G.FIRST_GROW=1.1
function G.body_of(m)
local c=m~=nil and m.character~=nil and tonumber(m.character.type)or 0
c=math.floor(c or 0)if c<0 or c>4 then c=0 end
return c+1
end
function G.clip(name)if name==nil or OF.anim==nil or OF.anim.CLIPS==nil then return nil end
return OF.anim.CLIPS[name]end
function G.size_of(m)
local o=m~=nil and m.marioObj or nil
local s=o~=nil and o.header.gfx.scale~=nil and tonumber(o.header.gfx.scale.y)or 1
if s==nil or s<=0 then s=1 end
return s
end
function G.to_world(m,x,y,z,yaw)
local k=G.size_of(m)yaw=yaw or(m.faceAngle~=nil and m.faceAngle.y)or 0
local s,c=sins(yaw),coss(yaw)x,y,z=x*k,y*k,z*k
return m.pos.x+x*c+z*s,m.pos.y+y,m.pos.z-x*s+z*c
end
function G.state_of(m)if m==nil or OF.act.of(m)==nil then return nil end
local kit=OF.kokit
if kit~=nil and type(kit.state_of)=="function"then return kit.state_of(m)end
return nil
end
function G.spheres_of(m,frame)
local J=G.state_of(m)if J==nil then return nil end
if frame~=nil and J.spheres==nil then
J={clip=J.clip,frame=frame,seq=J.seq,key=J.key,charge=J.charge,stale=J.stale,move=J.move,yaw=J.yaw}end
local now,before,rows
if J.spheres~=nil then
now,rows=J.spheres,J.rows
else
local row=G.clip(J.clip)if row==nil or row.hits==nil then return nil end
local per=row.hits[G.body_of(m)]or row.hits[1]if per==nil then return nil end
now=per[J.frame+1]before=J.frame>0 and per[J.frame]or nil
rows=row.hits.rows
end
local ak=nil
if now==nil and J.spheres==nil and J.key~=nil and OF.kokit~=nil and OF.kokit.LINGER~=nil then
local L=OF.kokit.LINGER[J.key]
local row=G.clip(J.clip)
local per=row~=nil and row.hits~=nil and(row.hits[G.body_of(m)]or row.hits[1])or nil
if L~=nil and per~=nil and J.frame>=L.from and J.frame<=L.to then
for f=J.frame,1,-1 do
if per[f]~=nil then now=per[f]break end
end
before,ak=now,L.row
end
end
local first=false
if now==nil and ak==nil and J.spheres==nil and J.frame>0 then
local row=G.clip(J.clip)
local per=row~=nil and row.hits~=nil and(row.hits[G.body_of(m)]or row.hits[1])or nil
if per~=nil and per[J.frame]~=nil then now,before=per[J.frame],nil end
elseif now~=nil and J.spheres==nil and before==nil then
first=true
end
if now==nil then return nil end
local out={}
local aY=OF.kokit~=nil and OF.kokit.HITBOX or nil
local aT=(aY~=nil and J.key~=nil and aY[J.key])or G.HITBOX_SCALE
if first then aT=aT*G.FIRST_GROW end
for _,s in ipairs(now)do
local x,y,z=G.to_world(m,s[1],s[2],s[3],J.yaw)
local e={x=x,y=y,z=z,r=s[4]*G.size_of(m)*aT,id=s[5],row=ak or rows[s[6]],group=s[7]}if before~=nil then
for _,b in ipairs(before)do
if b[5]==s[5]then
e.px,e.py,e.pz=G.to_world(m,b[1],b[2],b[3],J.yaw)end
end
end
out[#out+1]=e
end
return out,J
end
function G.hurt_of(m)if m==nil or m.pos==nil or OF.act.of(m)==nil then return nil end
if OF.util.has_flag(m.action,ACT_FLAG_INTANGIBLE or(1<<12))then return nil end
if ACT_LEDGE_GRAB~=nil and m.action==ACT_LEDGE_GRAB and(m.actionTimer or 0)<G.LEDGE_SAFE
and((m.playerIndex or 0)~=0 or OF.kokit==nil or OF.kokit.ledgeSafe~=false)then
return nil
end
local ax=OF.anim~=nil and OF.anim.HURTBOXES or nil
local b=ax~=nil and(ax[G.body_of(m)]or ax[1])or{8,82,28,99,21}
local k=G.size_of(m)
local top,aK,aL=b[2],b[4],b[5]
local bk=G.state_of(m)if bk~=nil then
local row=G.clip(bk.clip)if row~=nil then
if row.low~=nil then
top,aK=top*row.low,aK*row.low
end
for _,w in ipairs(row.intangible or{})do
if bk.frame>=w[1]and bk.frame<=w[2]then
if w[3]=="body"then return nil end
if w[3]=="head"then aL=nil end
end
end
end
end
return{x=m.pos.x,z=m.pos.z,bottom=m.pos.y+b[1]*k,top=m.pos.y+top*k,r=b[3]*k,headY=m.pos.y+aK*k,headR=aL~=nil and aL*k or nil}end
local function R(t)if t<0 then return 0 end
if t>1 then return 1 end
return t
end
function G.segments(a0,bw,b0,b1)
local ux,uy,uz=bw.x-a0.x,bw.y-a0.y,bw.z-a0.z
local a6,vy,a7=b1.x-b0.x,b1.y-b0.y,b1.z-b0.z
local wx,wy,wz=a0.x-b0.x,a0.y-b0.y,a0.z-b0.z
local a=ux*ux+uy*uy+uz*uz
local b=ux*a6+uy*vy+uz*a7
local c=a6*a6+vy*vy+a7*a7
local d=ux*wx+uy*wy+uz*wz
local e=a6*wx+vy*wy+a7*wz
local s,t
local bs=a*c-b*b
if a<=1e-9 and c<=1e-9 then
s,t=0,0
elseif a<=1e-9 then
s,t=0,R(e/c)elseif c<=1e-9 then
s,t=R(-d/a),0
else
s=bs>1e-9 and R((b*e-c*d)/bs)or 0
t=(b*s+e)/c
if t<0 then
t,s=0,R(-d/a)elseif t>1 then
t,s=1,R((b-d)/a)end
end
local p={x=a0.x+ux*s,y=a0.y+uy*s,z=a0.z+uz*s}
local q={x=b0.x+a6*t,y=b0.y+vy*t,z=b0.z+a7*t}
local dx,dy,dz=p.x-q.x,p.y-q.y,p.z-q.z
return dx*dx+dy*dy+dz*dz,p,q
end
function G.touches(s,h)if s==nil or h==nil then return nil end
local bO={x=s.px or s.x,y=s.py or s.y,z=s.pz or s.z}
local bP={x=s.x,y=s.y,z=s.z}
local d2,p,q=G.segments(bO,bP,{x=h.x,y=h.bottom,z=h.z},{x=h.x,y=h.top,z=h.z})
local ag=s.r+h.r
if d2<=ag*ag then
return{x=(p.x+q.x)/2,y=(p.y+q.y)/2,z=(p.z+q.z)/2}end
if h.headR~=nil then
local c={x=h.x,y=h.headY,z=h.z}d2,p,q=G.segments(bO,bP,c,c)ag=s.r+h.headR
if d2<=ag*ag then
return{x=(p.x+q.x)/2,y=(p.y+q.y)/2,z=(p.z+q.z)/2}end
end
return nil
end
function G.lag_of(d)
local f=math.floor((math.floor((tonumber(d)or 0)/3+3))/2)if f<1 then f=1 end
if f>G.LAG_MOST then f=G.LAG_MOST end
return f
end
function G.di(aq,up,bx,bz)
local a8=math.sqrt(aq*aq+up*up)
local bt=math.sqrt(bx*bx+bz*bz)if a8<1e-6 or bt<24 then return aq,up end
local a=math.atan(up,aq)
local s=math.atan(bz,bx)
local turn=math.rad(G.DI_MOST)*math.sin(s-a)*math.min(1,bt/64)a=a+turn
return a8*math.cos(a),a8*math.sin(a)end
G.landed={}G.lastHit={}G.clock=0
local function X(m,bQ)return tostring(OF.act.of(m))..":"..tostring(bQ.seq or 0)..":"..tostring(bQ.key)end
function G.first_touch(bl,bR,key,group)G.landed[bl]=G.landed[bl]or{}
local aI=G.landed[bl][bR]if aI==nil or aI.swing~=key then
aI={swing=key,groups={}}G.landed[bl][bR]=aI
end
if aI.groups[group]then return false end
aI.groups[group]=true
return true
end
function G.guard_lets(b6,b7,aQ)
local aU=G.lastHit[b7]if not aQ or aU==nil or aU.by==b6 then return true end
return G.clock-aU.at>=G.JUGGLE_GAP
end
G.victim=nil
G.attackerLeft=0
G.fly=nil
G.DECAY=2.2
G.BOUNCE_SPEED=34
G.BOUNCE_KEEP=0.55
G.WALL_KEEP=0.55
G.REEL_TRACTION=1.4
G.TUMBLE_KB=78
local function aa(group,bA,shared)
local name=shared and"allocate_shared_action"or"allocate_mario_action"
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G["allocate_mario_action"]if type(fn)~="function"then return nil end
local ok,id=pcall(fn,group|bA)if not ok or id==0 then return nil end
return id
end
G.ACT_HITLAG=aa(ACT_GROUP_STATIONARY or 0,ACT_FLAG_STATIONARY or(1<<9))G.ACT_LAUNCH=aa(ACT_GROUP_AIRBORNE or(2<<6),ACT_FLAG_AIR or(1<<11),true)G.ACT_REEL=aa(ACT_GROUP_MOVING or(1<<6),ACT_FLAG_MOVING or(1<<10),true)
function G.struck_action(aR)return aR~=nil and aR~=0 and(aR==G.ACT_HITLAG or aR==G.ACT_LAUNCH or aR==G.ACT_REEL)end
if type(OF.gm_ko_air_kb_actions)=="table"then
for _,bu in ipairs({G.ACT_HITLAG,G.ACT_LAUNCH,G.ACT_REEL})do
if bu~=nil then OF.gm_ko_air_kb_actions[bu]=true end
end
end
function G.freeze_attacker(n)G.attackerLeft=math.max(G.attackerLeft,math.floor(n or 0))end
function G.attacker_frozen()return G.attackerLeft>0
end
local function ay(b8)
local k=math.floor(tonumber(b8)or 0)if k<0 then k=0 end
if k>4095 then k=4095 end
return k
end
function G.freeze_victim(m,n,bS)if m==nil or m.vel==nil then return end
G.victim={left=math.floor(n or 0),x=m.pos.x,y=m.pos.y,z=m.pos.z,vx=m.vel.x,vy=m.vel.y,vz=m.vel.z,kb=tonumber(bS)or 0,air=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or(1<<11)),flicked=true}if G.ACT_HITLAG~=nil then set_mario_action(m,G.ACT_HITLAG,ay(bS))end
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
end
local function ap()
local kit=OF.kokit
if kit~=nil and kit.raw~=nil then return kit.raw.x or 0,kit.raw.y or 0 end
local c=gMarioStates[0]~=nil and gMarioStates[0].controller or nil
return c~=nil and(c.stickX or 0)or 0,c~=nil and(c.stickY or 0)or 0
end
function G.launch(m,kb)if m==nil or m.vel==nil or G.ACT_LAUNCH==nil then return false end
local vx,bT,vz=m.vel.x or 0,m.vel.y or 0,m.vel.z or 0
local across=math.sqrt(vx*vx+vz*vz)if across>1 and m.faceAngle~=nil then m.faceAngle.y=atan2s(-vz,-vx)end
local aJ=m.pos.y<=(m.floorHeight or-20000)+4
G.fly={lx=vx,ly=bT,lz=vz,kb=tonumber(kb)or 0}if aJ and bT<=0.5 and G.ACT_REEL~=nil then
G.fly.ly=0
set_mario_action(m,G.ACT_REEL,ay(kb))m.vel.y=0
else
if aJ then m.pos.y=m.pos.y+1 end
set_mario_action(m,G.ACT_LAUNCH,ay(kb))end
m.vel.x,m.vel.y,m.vel.z=vx,G.fly.ly,vz
m.forwardVel=-across
m.slideVelX,m.slideVelZ=vx,vz
m.knockbackTimer=10
return true
end
function G.release_victim(m)
local v=G.victim
G.victim=nil
if v==nil or m==nil or m.vel==nil then return false end
local bU,b9,bV=v.vx,v.vy,v.vz
local yaw=OF.gm_ko_stick_yaw~=nil and OF.gm_ko_stick_yaw(m,64,0)or 0x4000
local rx,rz=sins(yaw),coss(yaw)
local aM=bU*rx+bV*rz
local bB,bC=bU-aM*rx,bV-aM*rz
local ca,cb=ap()
local bW,u2=G.di(aM,b9,ca,cb)m.pos.x,m.pos.y,m.pos.z=v.x,v.y,v.z
m.vel.x,m.vel.y,m.vel.z=bB+bW*rx,u2,bC+bW*rz
if not v.air and m.vel.y<0 then m.vel.y=-m.vel.y*G.BOUNCE_KEEP end
return G.launch(m,v.kb)end
function G.struck(m,bX,aZ)if m==nil or m.vel==nil then return false end
aZ=math.floor(tonumber(aZ)or 0)if aZ>0 and G.ACT_HITLAG~=nil then
G.freeze_victim(m,aZ,bX)return true
end
return G.launch(m,bX)end
function G.hold_frame(m)if G.attackerLeft>0 then G.attackerLeft=G.attackerLeft-1 end
local v=G.victim
if v==nil then return false end
if m.pos==nil then G.victim=nil return false end
if OF.act.of(m)~=G.ACT_HITLAG then G.victim=nil return false end
v.left=v.left-1
if v.left<0 then return G.release_victim(m)end
local sx,sy=ap()
local out=sx*sx+sy*sy>=40*40
if out and not v.flicked then
local yaw=OF.gm_ko_stick_yaw~=nil and OF.gm_ko_stick_yaw(m,64,0)or 0x4000
local a9=math.sqrt(sx*sx+sy*sy)v.x=v.x+sins(yaw)*G.SDI_STEP*sx/a9
v.z=v.z+coss(yaw)*G.SDI_STEP*sx/a9
if v.air or sy>0 then v.y=v.y+G.SDI_STEP*sy/a9 end
end
v.flicked=out
m.pos.x,m.pos.y,m.pos.z=v.x,v.y,v.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
return true
end
function G.shake_frame(m)
local v=G.victim
if v==nil or m.pos==nil or OF.act.of(m)~=G.ACT_HITLAG then return false end
m.pos.x,m.pos.y,m.pos.z=v.x,v.y,v.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
return true
end
function G.carry_frame(m)
local f=G.fly
if f==nil or m==nil or OF.act.of(m)==nil then return false end
if G.struck_action(OF.act.of(m))then return false end
if not OF.util.has_flag(m.action,ACT_FLAG_AIR or(1<<11))then G.fly=nil return false end
local h=math.sqrt(f.lx*f.lx+f.lz*f.lz)if h<=G.DECAY then G.fly=nil return false end
local k=(h-G.DECAY)/h
f.lx,f.lz=f.lx*k,f.lz*k
local was=m.forwardVel or 0
local ah=was
if ah>G.DECAY then ah=ah-G.DECAY elseif ah<-G.DECAY then ah=ah+G.DECAY else ah=0 end
m.forwardVel=ah
if was~=0 and m.vel~=nil then
local k=ah/was
m.vel.x,m.vel.z=m.vel.x*k,m.vel.z*k
end
return true
end
local function aN(m,ba,f,fallback)
local kit=OF.kokit
if ba~=nil and kit~=nil and type(kit.wear)=="function"and kit.wear(m,ba,f)then return true end
if fallback~=nil then OF.util.optional("set_mario_animation",nil,m,fallback)end
return false
end
local function a3(m)return(tonumber(m.actionArg)or 0)>=G.TUMBLE_KB
end
function G.act_hitlag(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
aN(m,"of_sm_struck",math.min(t,3),MARIO_ANIM_BACKWARD_AIR_KB)if m.vel~=nil then m.vel.x,m.vel.y,m.vel.z=0,0,0 end
m.forwardVel=0
local o=m.marioObj
if o~=nil then
local d=(t%2==0)and G.SHAKE or-G.SHAKE
local s,c=sins(m.faceAngle.y or 0),coss(m.faceAngle.y or 0)o.header.gfx.pos.x=m.pos.x+d*c
o.header.gfx.pos.y=m.pos.y
o.header.gfx.pos.z=m.pos.z-d*s
o.header.gfx.angle.x,o.header.gfx.angle.y,o.header.gfx.angle.z=0,m.faceAngle.y or 0,0
end
if m.playerIndex==0 and G.victim==nil and t>G.LAG_MOST+2 then
return set_mario_action(m,ACT_FREEFALL,0)end
return false
end
function G.rise_over(av,aO,ai,bb)av,aO,ai=tonumber(av)or 0,tonumber(aO)or 0,tonumber(ai)or 0
if bb and ai>aO+0.5 then return aO+av end
if av>0 then return ai end
return nil
end
local function aH(m,aw,bD)
local az=m.pos.y
local bd=OF.util.asks(OF.komoves,"one_way")and OF.komoves.one_way(m,az)or false
local over=G.rise_over(aw,bD,az,bd)if over~=nil then
m.pos.y=over+((over==az)and 1 or 0)m.vel.y=aw
return false
end
local f=G.fly or{lx=0,ly=0,lz=0,kb=0}
local a=OF.gm_ko_api
local al=a~=nil and a.hitstun()>0
local aA=OF.kofeel~=nil and type(OF.kofeel.tumbling)=="function"and OF.kofeel.tumbling()if OF.util.asks(OF.kokit,"try_tech")and OF.kokit.try_tech(m)then return true end
if(al or aA)and f.kb>=G.TUMBLE_KB and-aw>=G.BOUNCE_SPEED then
f.ly=-aw*G.BOUNCE_KEEP
f.lx,f.lz=f.lx*G.BOUNCE_KEEP,f.lz*G.BOUNCE_KEEP
m.vel.x,m.vel.y,m.vel.z=f.lx,f.ly,f.lz
m.pos.y=m.pos.y+1
m.particleFlags=(m.particleFlags or 0)|(PARTICLE_MIST_CIRCLE or 0)|(PARTICLE_HORIZONTAL_STAR or 0)if OF.util.asks(OF.gamemodes,"round_sound_from")and m.marioObj~=nil then
OF.gamemodes.round_sound_from(m.marioObj,SOUND_ACTION_TERRAIN_HEAVY_LANDING or SOUND_ACTION_HIT)end
f.bounced=true
return false
end
G.fly=nil
m.knockbackTimer=0
if(al or aA)and f.kb>=G.TUMBLE_KB and ACT_HARD_BACKWARD_GROUND_KB~=nil then
local h=math.sqrt(m.vel.x*m.vel.x+m.vel.z*m.vel.z)set_mario_action(m,ACT_HARD_BACKWARD_GROUND_KB,0)m.forwardVel=-math.min(18,h*0.3)m.particleFlags=(m.particleFlags or 0)|(PARTICLE_MIST_CIRCLE or 0)if a~=nil then a.clear_hitstun()end
if OF.kofeel~=nil and type(OF.kofeel.stop_tumbling)=="function"then OF.kofeel.stop_tumbling()end
return true
end
local h=math.sqrt(f.lx*f.lx+f.lz*f.lz)if al and h>6 and G.ACT_REEL~=nil then
G.fly={lx=f.lx,ly=0,lz=f.lz,kb=f.kb}m.vel.y=0
return set_mario_action(m,G.ACT_REEL,m.actionArg or 0)end
if a~=nil then a.clear_hitstun()end
m.forwardVel=0
return set_mario_action(m,ACT_FREEFALL_LAND or ACT_IDLE,0)end
function G.act_launch(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
local spin=a3(m)if spin then
aN(m,"of_sm_tumble",t,MARIO_ANIM_AIR_FORWARD_KB or MARIO_ANIM_BACKWARD_AIR_KB)else
aN(m,"of_sm_launched",t,MARIO_ANIM_BACKWARD_AIR_KB)end
if m.playerIndex~=0 then
OF.util.optional("perform_air_step",nil,m,0)return false
end
local f=G.fly
if f==nil then
f={lx=0,ly=0,lz=0,kb=tonumber(m.actionArg)or 0}G.fly=f
end
local ox,cc,oz=m.vel.x-f.lx,m.vel.y-f.ly,m.vel.z-f.lz
local bf=math.sqrt(f.lx*f.lx+f.ly*f.ly+f.lz*f.lz)if bf>0 then
local k=math.max(0,bf-G.DECAY)/bf
f.lx,f.ly,f.lz=f.lx*k,f.ly*k,f.lz*k
end
m.vel.x,m.vel.y,m.vel.z=f.lx+ox,f.ly+cc,f.lz+oz
local h=math.sqrt(m.vel.x*m.vel.x+m.vel.z*m.vel.z)m.forwardVel=-h
m.slideVelX,m.slideVelZ=m.vel.x,m.vel.z
local a=OF.gm_ko_api
m.knockbackTimer=(a~=nil and a.hitstun()>0)and 10 or 0
local a_,bE=m.vel.y,m.pos.y
local step=OF.util.optional("perform_air_step",nil,m,0)if step==AIR_STEP_LANDED then return aH(m,a_,bE)end
if step==AIR_STEP_HIT_WALL and m.wall~=nil and m.wall.normal~=nil then
local nx,nz=m.wall.normal.x or 0,m.wall.normal.z or 0
local into=f.lx*nx+f.lz*nz
if into<0 then
f.lx=(f.lx-2*into*nx)*G.WALL_KEEP
f.lz=(f.lz-2*into*nz)*G.WALL_KEEP
m.vel.x,m.vel.z=f.lx,f.lz
m.particleFlags=(m.particleFlags or 0)|(PARTICLE_VERTICAL_STAR or 0)if OF.util.asks(OF.gamemodes,"round_sound_from")and m.marioObj~=nil then
OF.gamemodes.round_sound_from(m.marioObj,SOUND_ACTION_BONK or SOUND_ACTION_HIT)end
end
elseif f.ly>0 and a_>0.5 and math.abs(m.vel.y+4)<0.01 then
f.ly=-f.ly*G.BOUNCE_KEEP
m.vel.y=f.ly
end
return false
end
function G.act_reel(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
aN(m,"of_sm_reel",t,MARIO_ANIM_SOFT_BACK_KB or MARIO_ANIM_BACKWARD_KB)if m.playerIndex~=0 then
OF.util.optional("perform_ground_step",nil,m)return false
end
local f=G.fly
if f==nil then
f={lx=0,ly=0,lz=0,kb=tonumber(m.actionArg)or 0}G.fly=f
end
local h=math.sqrt(f.lx*f.lx+f.lz*f.lz)if h>0 then
local k=math.max(0,h-G.DECAY-G.REEL_TRACTION)/h
f.lx,f.lz=f.lx*k,f.lz*k
end
m.vel.x,m.vel.y,m.vel.z=f.lx,0,f.lz
m.forwardVel=-math.sqrt(f.lx*f.lx+f.lz*f.lz)m.slideVelX,m.slideVelZ=m.vel.x,m.vel.z
if math.abs(m.forwardVel)>8 and t%2==0 then
m.particleFlags=(m.particleFlags or 0)|(PARTICLE_DUST or 0)end
local step=OF.util.optional("perform_ground_step",nil,m)if step==(GROUND_STEP_LEFT_GROUND or 1)then
f.ly=0
return set_mario_action(m,G.ACT_LAUNCH,m.actionArg or 0)end
local a=OF.gm_ko_api
if(a==nil or a.hitstun()<=0)and math.abs(m.forwardVel)<2 then
G.fly=nil
return set_mario_action(m,ACT_IDLE,0)end
return false
end
function G.hitstun_over(m)if m==nil or OF.act.of(m)~=G.ACT_REEL then return false end
if math.abs(m.forwardVel or 0)>=2 then return true end
G.fly=nil
set_mario_action(m,ACT_IDLE,0)return true
end
function G.holds(m)return m~=nil and G.ACT_HITLAG~=nil and OF.act.of(m)==G.ACT_HITLAG
end
if G.ACT_HITLAG~=nil then pcall(hook_mario_action,G.ACT_HITLAG,{every_frame=G.act_hitlag})end
if G.ACT_LAUNCH~=nil then pcall(hook_mario_action,G.ACT_LAUNCH,{every_frame=G.act_launch})end
if G.ACT_REEL~=nil then pcall(hook_mario_action,G.ACT_REEL,{every_frame=G.act_reel})end
function G.flight(bY,a1)
local v=OF.gm_ko_speed~=nil and OF.gm_ko_speed(bY)or 0.7*(tonumber(bY)or 0)if a1==nil then
local x,sp=0,v
while sp>0 do x=x+sp;sp=sp-G.DECAY-G.REEL_TRACTION end
return x,0,0
end
local r=math.rad(a1)
local lx,ly=v*math.cos(r),v*math.sin(r)
local oy,x,y,aV,t=0,0,0,0,0
while t<600 do
local bg=math.sqrt(lx*lx+ly*ly)if bg>0 then
local k=math.max(0,bg-G.DECAY)/bg
lx,ly=lx*k,ly*k
end
local bn=ly+oy
x,y,t=x+lx,y+bn,t+1
if y>aV then aV=y end
if y<=0 and t>1 then break end
bn=math.max(-75,bn-4)oy=bn-ly
end
return x,aV,t
end
function G.feel(T,at,ab,aB)ab=tonumber(ab)or 0
if at~=nil and OF.util.asks(OF.slots,"spawn_non_sync")and id_bhvSparkleSpawn~=nil then
OF.slots.spawn_non_sync(id_bhvSparkleSpawn,E_MODEL_SPARKLES or E_MODEL_NONE or 0,at.x,at.y,at.z,nil)end
if T~=nil and ab>=G.STRONG and not aB then
T.particleFlags=(T.particleFlags or 0)|(PARTICLE_HORIZONTAL_STAR or 0)end
local sound
if aB then
sound=SOUND_ACTION_BOUNCE_OFF_OBJECT or SOUND_ACTION_HIT
elseif ab>=G.STRONG then
sound=SOUND_ACTION_HIT_3 or SOUND_ACTION_HIT
elseif ab>=7 then
sound=SOUND_ACTION_HIT_2 or SOUND_ACTION_HIT
else
sound=SOUND_ACTION_HIT
end
if sound~=nil and T~=nil and T.marioObj~=nil
and OF.util.asks(OF.gamemodes,"round_sound_from")then
OF.gamemodes.round_sound_from(T.marioObj,sound)end
end
local function N(aS)if aS<G.STRONG then return end
OF.util.optional("set_camera_shake_from_hit",nil,aS>=18 and(SHAKE_LARGE_DAMAGE or 5)or(SHAKE_MED_DAMAGE or 4))end
local function api()return OF.gm_ko_api
end
function G.round_on()
local a=api()return a~=nil and OF.gamemodes.current()==a.mode and OF.gamemodes.state()==OF.gamemodes.ACTIVE
end
local function aC()
local a=api()
local out={}for _,entry in ipairs(OF.gamemodes.with_role(a.ROLE_FIGHT))do
local i=entry.localIndex
local m=gMarioStates[i]
local np=gNetworkPlayers[i]if m~=nil and m.pos~=nil and np~=nil and np.connected
and(i==0 or OF.groups.beside(i))and OF.util.can_play(i)then
out[#out+1]=i
end
end
return out
end
G.fighters=aC
function G.allowed(ad,aD)G.asking=true
local ok=true
if OF.util.asks(OF.rules,"may_attack")then ok=OF.rules.may_attack(ad,aD)~=false end
if ok then ok=OF.groups.may_attack(ad,aD)~=false end
if ok and OF.util.asks(OF.teams,"refuses_hit")and OF.teams.refuses_hit(ad,aD)then ok=false end
G.asking=false
return ok
end
function G.take(bF,s,cd,at)
local a=api()
local m=gMarioStates[0]
local O=gMarioStates[bF]if a==nil or m==nil or O==nil then return nil end
if not G.allowed(O,m)then return nil end
local kit=OF.kokit
local P=kit~=nil and kit.damage_of(O,cd,s.row)or 0
P=P*(tonumber(a.damage_scale(O,m))or 1)
local bZ=gNetworkPlayers[bF]
local aW=OF.koshield~=nil and OF.act.of(m)==OF.koshield.ACT_SHIELD
local aX=m.action==ACT_CROUCHING or m.action==ACT_START_CROUCHING
local bG=a.take_hit(O,s.row,P,bZ~=nil and bZ.globalIndex or nil,true)G.lastHit[0]={by=bF,at=G.clock}
local bh=G.lag_of(P)if bG==nil then
if aW then
G.feel(m,at,P,true)end
return nil
end
if aX and m.vel~=nil then
m.vel.x,m.vel.y,m.vel.z=m.vel.x*G.CROUCH_KEEP,m.vel.y*G.CROUCH_KEEP,m.vel.z*G.CROUCH_KEEP
m.forwardVel=(m.forwardVel or 0)*G.CROUCH_KEEP
bh=math.max(1,math.floor(bh*G.CROUCH_KEEP))end
G.struck(m,bG,bh)G.feel(m,at,P,false)N(P)return bG
end
function G.landed_mine(ce,s,bH,at)
local a=api()
local aE=gMarioStates[ce]
local kit=OF.kokit
local aF=kit~=nil and kit.damage_of(gMarioStates[0],bH,s.row)or 0
local ae=OF.koshield~=nil and aE~=nil and OF.act.of(aE)==OF.koshield.ACT_SHIELD
G.freeze_attacker(math.floor(G.lag_of(aF)*(ae and G.LAG_SHIELD or 1)))G.feel(aE,at,aF,ae)N(aF)if a~=nil and not ae then a.landed(gMarioStates[0],bH.key)end
if kit~=nil and type(kit.landed)=="function"then kit.landed(bH)end
end
function G.frame()G.clock=G.clock+1
if not G.round_on()then return 0 end
local list=aC()
local a2={}for _,i in ipairs(list)do a2[i]=G.hurt_of(gMarioStates[i])end
local count=0
for _,bo in ipairs(list)do
local bI=gMarioStates[bo]
local actors=bo==0 and G.actors()or nil
for _,f in ipairs(G.frames_to_test(bo,bI))do
count=count+G.test_attacker(bo,bI,f,list,a2)if actors~=nil then count=count+G.test_actors(bI,f,actors)end
end
end
return count
end
function G.actors()
local a=api()
local mode=a~=nil and a.mode or nil
if mode==nil or type(mode.ko_targets)~="function"or type(mode.ko_hit_actor)~="function"then
return nil
end
local ok,list=pcall(mode.ko_targets)if not ok or type(list)~="table"or#list==0 then return nil end
return list
end
function G.test_actors(bi,f,actors)
local am,bp=G.spheres_of(bi,f)if am==nil then return 0 end
local a=api()
local mode=a~=nil and a.mode or nil
if mode==nil then return 0 end
local key=X(bi,bp)
local kit=OF.kokit
table.sort(am,function(p,q)return p.id<q.id end)
local count=0
for _,t in ipairs(actors)do
local h={x=t.x,z=t.z,bottom=t.y,top=t.y+(t.tall or 160),r=t.radius or 37,headY=t.headY,headR=t.headR}for _,s in ipairs(am)do
local at=G.touches(s,h)if at~=nil and G.first_touch(0,"actor"..tostring(t.id),key,s.group)then
local aj=kit~=nil and kit.damage_of(bi,bp,s.row)or 0
local ok,bJ=pcall(mode.ko_hit_actor,t.id,aj,s.row,bi,at)if ok and bJ then
count=count+1
G.freeze_attacker(G.lag_of(aj))G.feel(nil,at,aj,false)N(aj)if a.landed~=nil then a.landed(bi,bp.key)end
if kit~=nil and type(kit.landed)=="function"then kit.landed(bp)end
end
break
end
end
end
return count
end
G.CATCH_UP=4
G.seen={}
function G.frames_to_test(bq,b_)
local st=G.state_of(b_)if st==nil then
G.seen[bq]=nil
G.landed[bq]=nil
return{}end
local key=X(b_,st)
local aP=G.seen[bq]
local out={}if st.spheres~=nil then
out[1]=0
elseif aP~=nil and aP.key==key then
if st.frame>aP.frame then
for f=math.max(aP.frame+1,st.frame-G.CATCH_UP),st.frame do out[#out+1]=f end
end
else
out[1]=st.frame
end
G.seen[bq]={key=key,frame=st.frame}return out
end
function G.test_attacker(bj,b2,f,list,br)
local count=0
local ao,bK=G.spheres_of(b2,f)if ao~=nil then
local key=X(b2,bK)for _,vi in ipairs(list)do
local h=br[vi]if vi~=bj and h~=nil then
table.sort(ao,function(p,q)return p.id<q.id end)
local U=false
for _,s in ipairs(ao)do
if not U then
local at=G.touches(s,h)if at~=nil then
local vm=gMarioStates[vi]
local a=api()
local a4=vi==0 and a~=nil and a.hitstun()>0
if G.guard_lets(bj,vi,a4)and G.first_touch(bj,vi,key,s.group)then
U=true
count=count+1
if vi==0 then
G.take(bj,s,bK,at)elseif bj==0 then
G.landed_mine(vi,s,bK,at)else
G.feel(vm,at,0,false)end
end
end
end
end
end
end
end
return count
end
hook_event(HOOK_UPDATE,function()
local ok,why=pcall(G.frame)if not ok and OF.util.asks(OF.util,"note_fault")then OF.util.note_fault("kohit",why)end
end)hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 then return end
if not G.round_on()then
G.victim=nil
G.attackerLeft=0
G.fly=nil
if G.struck_action(OF.act.of(m))then
set_mario_action(m,OF.util.has_flag(m.action,ACT_FLAG_AIR or(1<<11))and ACT_FREEFALL or ACT_IDLE,0)end
return
end
G.hold_frame(m)G.carry_frame(m)end,OF.LOCAL_MARIO)hook_event(HOOK_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 then return end
G.shake_frame(m)end,OF.LOCAL_MARIO)
function G.forget()G.seen={}G.landed={}G.lastHit={}G.victim=nil
G.attackerLeft=0
G.fly=nil
end
G.debug=false
function G.toggle_debug()G.debug=not G.debug
return true,G.debug and"Hitboxes shown: red hits, yellow bodies, blue untouchable."or"Hitboxes hidden."end
local function project(x,y,z)
local o={x=0,y=0,z=0}if OF.util.world_screen({x=x,y=y,z=z},o)then return o.x,o.y end
return nil
end
local function aG(x,y,z,r,red,green,bL)
local cx,cy=project(x,y,z)if cx==nil then return end
local ex,ey=project(x,y+r,z)if ex==nil then return end
local pr=math.abs(ey-cy)if pr<2 then pr=2 end
djui_hud_set_color(red,green,bL,230)for i=0,23 do
local t=i*math.pi/12
djui_hud_render_rect(cx+math.cos(t)*pr-1.5,cy+math.sin(t)*pr-1.5,3,3)end
end
local function line(x0,y0,z0,x1,y1,z1,red,green,bM)
local bN,b3=project(x0,y0,z0)
local b4,by=project(x1,y1,z1)if bN==nil or b4==nil then return end
djui_hud_set_color(red,green,bM,200)for i=0,10 do
local t=i/10
djui_hud_render_rect(bN+(b4-bN)*t-1,b3+(by-b3)*t-1,2,2)end
end
function G.draw()if not G.debug then return 0 end
djui_hud_set_resolution(RESOLUTION_N64 or 0)
local n=0
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local b5=gNetworkPlayers[i]if m~=nil and m.pos~=nil and b5~=nil and b5.connected and(i==0 or OF.groups.beside(i))then
local h=G.hurt_of(m)if h~=nil then
aG(h.x,h.bottom,h.z,h.r,240,200,40)aG(h.x,h.top,h.z,h.r,240,200,40)line(h.x,h.bottom,h.z,h.x,h.top,h.z,240,200,40)if h.headR~=nil then aG(h.x,h.headY,h.z,h.headR,240,200,40)end
else
aG(m.pos.x,m.pos.y+60,m.pos.z,30,60,120,255)end
local a5=G.spheres_of(m)for _,s in ipairs(a5 or{})do
aG(s.x,s.y,s.z,s.r,255,30,30)if s.px~=nil then line(s.px,s.py,s.pz,s.x,s.y,s.z,255,120,120)end
n=n+1
end
end
end
djui_hud_set_resolution(RESOLUTION_DJUI)return n
end
hook_event(HOOK_ON_HUD_RENDER,function()if OF.util.menu_has_screen()then return end
if not G.debug then return end
pcall(G.draw)end,{group="MODE"})
function G.ready()return type(G.frame)=="function"and type(G.touches)=="function"end
