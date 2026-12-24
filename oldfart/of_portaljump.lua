OF.portaljump=OF.portaljump or{}
local jump=OF.portaljump
jump.TRIES=60
jump.WAIT=600
jump.SETTLE=30
jump.FADE=0x0C
jump.SPEED_CAP=96
jump.FALLBACK="The far side was not ready - you are at the level start."jump.HELD="Not while a round is running."jump.FAR_OFF="Doorways between levels are switched off."jump.travel=nil
jump.arrived=nil
jump.fallbacks=0
local ae={}for _,name in ipairs({"ACT_JUMP","ACT_DOUBLE_JUMP","ACT_TRIPLE_JUMP","ACT_LONG_JUMP","ACT_DIVE","ACT_BACKFLIP","ACT_SIDE_FLIP","ACT_WALL_KICK_AIR","ACT_FREEFALL","ACT_SPECIAL_TRIPLE_JUMP","ACT_TWIRLING"})do
local value=rawget(_G,name)if type(value)=="number"then ae[value]=true end
end
local ay=rawget(_G,"ACT_GROUP_MASK")or 0x000001C0
local ak=rawget(_G,"ACT_GROUP_AIRBORNE")or(2<<6)
local az=rawget(_G,"ACT_FLAG_INTANGIBLE")or 0x00001000
local al=160
local aT=rawget(_G,"MARIO_WING_CAP")or 0x08
local aK=rawget(_G,"MARIO_METAL_CAP")or 0x04
local aA=rawget(_G,"MARIO_VANISH_CAP")or 0x02
local aP=aT|aK|aA
local aQ=rawget(_G,"MARIO_CAP_ON_HEAD")or 0x10
local function ai(a_)return((math.floor(a_)+0x8000)%0x10000)-0x8000
end
function jump.teleport_busy()
local aL=OF.net
if aL==nil then return false end
return aL.pendingWarp~=nil or aL.pendingPos~=nil or aL.pendingTarget~=nil
end
function jump.far_end(pair,am)if pair==nil then return nil end
local aR=(am==2 or am=="b")and 2 or 1
local which=3-aR
local level,area,aM,yaw,x,y,z=nil,nil,nil,nil,nil,nil,nil
local R=OF.doorways
if R~=nil and type(R.end_room)=="function"then
level,area,aM,yaw=R.end_room(pair,which)end
if R~=nil and type(R.end_pos)=="function"then
x,y,z=R.end_pos(pair,which)end
if which==2 then
if level==nil then
level,area=pair.level2 or pair.level,pair.area2 or pair.area
aM,yaw=pair.act2,pair.yaw2
end
if x==nil then x,y,z=pair.bx,pair.by,pair.bz end
else
if level==nil then level,area,aM,yaw=pair.level,pair.area,pair.act1,pair.yaw1 end
if x==nil then x,y,z=pair.ax,pair.ay,pair.az end
end
if type(level)~="number"or type(x)~="number"or type(y)~="number"or type(z)~="number"then
return nil
end
return{level=level,area=area or 1,act=aM,yaw=yaw,x=x,y=y,z=z}end
local function aB()
local O=OF.doorways
if O==nil or O.BY_KEY==nil or O.BY_KEY.carried==nil then
return{h=1,v=1}end
local ao=O.BY_KEY.carried
local step=ao.steps[O.step("carried")]or ao.steps[ao.plain]if step==nil or step.carry==nil then return nil end
local h=step.carry
if step.chain~=nil and type(O.chain)=="function"then
h=h*(1+step.chain*(O.chain()or 0))end
return{h=h,v=step.fall and 1 or 0}end
function jump.stash(m)
local s={yaw=m.faceAngle~=nil and m.faceAngle.y or 0,action=m.action or 0,vx=0,vy=0,vz=0,fwd=0}s.air=((m.action or 0)&ay)==ak
local ag=OF.doorways
if ag~=nil and type(ag.far_carry)=="function"then
local a3,a4,a5,a2=ag.far_carry(m)s.vx,s.vy,s.vz,s.fwd=a3 or 0,a4 or 0,a5 or 0,a2 or 0
return s
end
local aj=aB()if aj==nil then return s end
local aa=jump.SPEED_CAP
local aU=(m.vel.x or 0)*aj.h
local aV=(m.vel.z or 0)*aj.h
local vy=(m.vel.y or 0)*aj.v
local aC=(m.forwardVel or 0)*aj.h
local aE=math.sqrt(aU*aU+aV*aV)if aE>aa then aU,aV=aU*aa/aE,aV*aa/aE end
if vy>aa then vy=aa end
if vy<-aa then vy=-aa end
if aC>aa then aC=aa end
if aC<-aa then aC=-aa end
s.vx,s.vy,s.vz,s.fwd=aU,vy,aV,aC
return s
end
function jump.keep_caps(m)
local flags=m.flags or 0
local aW=flags&aP
local left=tonumber(m.capTimer)or 0
if aW==0 or left<=0 then return nil end
return{caps=aW,left=left}end
function jump.caps_allowed()if OF.groups.sees_round(0)then return false end
local ah=OF.doorways
if ah~=nil and type(ah.held_for_round)=="function"and ah.held_for_round()then
return false
end
if OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()and OF.util.asks(OF.speedrun,"in_this_run")and OF.speedrun.in_this_run()then
return false
end
return true
end
local function aD(aF)
local U=gLevelValues
local seq=nil
if aF&aK~=0 then
seq=U~=nil and U.metalCapSequence or rawget(_G,"SEQ_EVENT_METAL_CAP")elseif aF&aA~=0 then
seq=U~=nil and U.vanishCapSequence or rawget(_G,"SEQ_EVENT_POWERUP")elseif aF&aT~=0 then
seq=U~=nil and U.wingCapSequence or rawget(_G,"SEQ_EVENT_POWERUP")end
if type(seq)~="number"then return end
OF.util.optional("play_cap_music",nil,(4<<8)|seq)end
function jump.give_caps(m,kept)if kept==nil or m==nil then return false end
if not jump.caps_allowed()then return false end
local flags=m.flags or 0
if flags&kept.caps==kept.caps then return false end
m.flags=flags|kept.caps|aQ
if(tonumber(m.capTimer)or 0)<kept.left then m.capTimer=kept.left end
aD(kept.caps)return true
end
function jump.may_jump(pair,m)
local J=OF.doorways
if m==nil or m.playerIndex~=0 or m.pos==nil then return false,nil end
if jump.travel~=nil then return false,nil end
if jump.arrived~=nil and jump.arrived.frames<=jump.SETTLE then return false,nil end
if J~=nil then
if type(J.unseen_here)=="function"and J.unseen_here()then
return false,nil
end
if type(J.held_for_round)=="function"and J.held_for_round()then
return false,jump.HELD
end
if type(J.live)=="function"and not J.live()then return false,nil end
if type(J.far_on)=="function"and not J.far_on()then
return false,jump.FAR_OFF
end
end
if OF.groups.sees_round(0)then
return false,jump.HELD
end
if OF.util.asks(OF.venues,"selecting")then return false,nil end
if OF.util.has_flag(m.action or 0,az)then return false,nil end
if ACT_BUBBLED~=nil and m.action==ACT_BUBBLED then return false,nil end
if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(0)then return false,nil end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)then
return false,nil
end
if jump.teleport_busy()then return false,nil end
return true
end
function jump.cross_far(pair,aG,m)m=m or gMarioStates[0]
local aS,why=jump.may_jump(pair,m)if not aS then return false,why end
local ab=jump.far_end(pair,aG)if ab==nil then
return false,OF.net~=nil and OF.net.PORTAL_REFUSAL or"That doorway leads nowhere."end
local r,g,b=255,255,255
if OF.doorways~=nil and type(OF.doorways.pair_colour)=="function"then
r,g,b=OF.doorways.pair_colour(pair)end
jump.travel={level=ab.level,area=ab.area,act=OF.net.portal_act(ab.act),x=ab.x,y=ab.y,z=ab.z,yaw=ab.yaw,stash=jump.stash(m),caps=jump.keep_caps(m),r=r,g=g,b=b,name=pair.name,phase="warping",frames=0,tries=0,}
local aX=jump.travel
if OF.doorways~=nil and type(OF.doorways.hold_chain)=="function"then
OF.doorways.hold_chain()end
if not OF.net.warp_portal(ab.level,ab.area,ab.act)then
if jump.travel==aX then jump.travel=nil end
return false
end
return true
end
local function aH(ap)
local s=ap.stash
local T=OF.doorways
if ap.yaw==nil or T==nil or T.BY_KEY==nil
or T.BY_KEY.facing==nil then
return s.yaw
end
local aq=T.BY_KEY.facing
local step=aq.steps[T.step("facing")]or aq.steps[aq.plain]if step==nil or step.along==nil or step.along=="speed"then return s.yaw end
local yaw=ai(ap.yaw)if step.along=="back"then yaw=ai(yaw+0x8000)end
return yaw
end
local function av(m,s)
local aN=OF.util.optional("find_water_level",nil,m.pos.x,m.pos.z)if type(aN)=="number"and aN>m.pos.y+al*0.5
and ACT_WATER_IDLE~=nil then
return ACT_WATER_IDLE
end
if s.air or s.vy>0 then
if ae[s.action]then return s.action end
return ACT_FREEFALL
end
if math.abs(s.fwd)>1 and ACT_WALKING~=nil then return ACT_WALKING end
return ACT_IDLE
end
local function a0(m,G)
local P=OF.doorways
if P==nil or type(P.put_on)~="function"then return false end
local y=G.y
if type(P.landing)=="function"then
local aO=P.landing(G.x,G.y,G.z)if aO==nil then return false end
y=aO
end
local s=G.stash
local yaw=aH(G)
local vx,vz=s.vx,s.vz
m.faceAngle.y=s.yaw
if type(P.land_far)=="function"then
local aY=P.land_far(m,G.x,y,G.z,{vx=s.vx,vy=s.vy,vz=s.vz,fwd=s.fwd},yaw,{strict=true})if not aY then return false end
vx,vz=m.vel.x,m.vel.z
else
local turn=ai(yaw-s.yaw)m.faceAngle.y=yaw
local aZ=P.put_on(m,G.x,y,G.z,{strict=true})if not aZ then return false end
local aI=math.sqrt(vx*vx+vz*vz)if turn~=0 and aI>0 then
local heading=ai(atan2s(vz,vx)+turn)vx,vz=aI*sins(heading),aI*coss(heading)end
end
set_mario_action(m,av(m,s),0)m.faceAngle.y=yaw
m.vel.x,m.vel.y,m.vel.z=vx,s.vy,vz
m.forwardVel=s.fwd
m.peakHeight=m.pos.y
local aw=m.marioObj
if aw~=nil then
aw.oVelX,aw.oVelY,aw.oVelZ=vx,s.vy,vz
aw.oFaceAngleYaw,aw.oMoveAngleYaw=yaw,yaw
end
OF.util.optional("play_transition",nil,WARP_TRANSITION_FADE_FROM_COLOR or 1,jump.FADE,G.r,G.g,G.b)return true
end
function jump.on_warp(a1,aJ,ax)
local X=jump.travel
if X==nil or X.phase~="warping"then return end
if aJ==X.level and(ax==nil or ax==X.area)then
X.phase="landing"X.tries=0
return
end
jump.travel=nil
end
function jump.before_update(m)if m==nil or m.playerIndex~=0 or m.pos==nil then return end
local ad=jump.arrived
if ad~=nil then
ad.frames=ad.frames+1
if ad.frames>jump.SETTLE then jump.arrived=nil end
end
local N=jump.travel
if N==nil then return end
if jump.teleport_busy()then jump.travel=nil return end
N.frames=N.frames+1
if N.phase~="landing"then
if N.frames>jump.WAIT then jump.travel=nil end
return
end
if a0(m,N)then
jump.give_caps(m,N.caps)jump.travel=nil
jump.arrived={x=m.pos.x,y=m.pos.y,z=m.pos.z,frames=0}return
end
N.tries=N.tries+1
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
if N.tries>=jump.TRIES then
jump.give_caps(m,N.caps)jump.travel=nil
jump.fallbacks=jump.fallbacks+1
OF.util.report(false,jump.FALLBACK)end
end
OF.doorways=OF.doorways or{}
OF.doorways.cross_far=jump.cross_far
hook_event(HOOK_ON_WARP,jump.on_warp)hook_event(HOOK_BEFORE_MARIO_UPDATE,jump.before_update,OF.LOCAL_MARIO)hook_event(HOOK_ON_LEVEL_INIT,function()jump.arrived=nil end)
