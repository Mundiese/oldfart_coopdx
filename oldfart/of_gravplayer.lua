OF=OF or{}
OF.gravplayer=OF.gravplayer or{}
local P=OF.gravplayer
local M=OF.gravaxes
local C=OF.gravcollide
local DOWN=M.DOWN
P.st={}for i=0,MAX_PLAYERS-1 do
P.st[i]={rep=DOWN,q={M.quat_of_dir(DOWN)},localAngle={0,0,0},lastWorld={0,0,0},voidFrames=0,held=nil,hitboxSaved=nil,turned=false,}end
local aq={}for _,name in ipairs({"ACT_HOLDING_POLE","ACT_GRAB_POLE_SLOW","ACT_GRAB_POLE_FAST","ACT_CLIMBING_POLE","ACT_TOP_OF_POLE_TRANSITION","ACT_TOP_OF_POLE","ACT_IN_CANNON","ACT_TORNADO_TWIRLING","ACT_GRABBED","ACT_BUBBLED","ACT_RIDING_HOOT","ACT_PULLING_DOOR","ACT_PUSHING_DOOR","ACT_WARP_DOOR_SPAWN","ACT_ENTERING_STAR_DOOR","ACT_UNLOCKING_KEY_DOOR","ACT_UNLOCKING_STAR_DOOR","ACT_EMERGE_FROM_PIPE","ACT_DISAPPEARED","ACT_DEBUG_FREE_MOVE","ACT_HOLDING_BOWSER","ACT_RELEASING_BOWSER","ACT_SHOT_FROM_CANNON",})do
local v=_G[name]if type(v)=="number"then aq[v]=true end
end
P.RELEASE=aq
function P.dir_of(i)if OF.gravity~=nil then return OF.gravity.dir_of(i)end
return DOWN
end
local function R()
local g=OF.gravity
return g==nil or not g.live
end
P.idle=R
function P.rep_of(i)return P.st[i].rep
end
local function ay(m)
local level=find_water_level(m.pos.x,m.pos.z)return level~=nil and level>m.pos.y+100
end
function P.wanted_rep(m)
local dir=P.dir_of(m.playerIndex)if dir==DOWN then return DOWN end
local a=m.action
if a==0 then return DOWN end
if(a&ACT_GROUP_MASK)==ACT_GROUP_SUBMERGED then return DOWN end
if aq[a]then return DOWN end
if ay(m)then return DOWN end
local FW=OF.floorwater
if FW~=nil and type(FW.swims)=="function"and FW.swims(m.playerIndex)then return DOWN end
return dir
end
function P.convert(m,from,to)if from==to then return end
local v=m.vel
v.x,v.y,v.z=M.reframe(from,to,v.x,v.y,v.z)
local sx,_,sz=M.reframe(from,to,m.slideVelX,0,m.slideVelZ)m.slideVelX,m.slideVelZ=sx,sz
m.slideYaw=M.reframe_yaw(from,to,m.slideYaw)
local fa=m.faceAngle
fa.y=M.reframe_yaw(from,to,fa.y)if m.action~=ACT_FLYING then fa.x=0 end
fa.z=0
m.intendedYaw=M.reframe_yaw(from,to,m.intendedYaw)
local _,bV=M.to_local(to,m.pos.x,m.pos.y,m.pos.z)m.peakHeight=bV
local bW=P.st[m.playerIndex]
local la=bW.localAngle
la[1],la[2],la[3]=0,fa.y,0
end
local J=nil
local function U(o,dir)o.oPosX,o.oPosY,o.oPosZ=M.to_local(dir,o.oPosX,o.oPosY,o.oPosZ)end
local function ax(o,dir)o.oPosX,o.oPosY,o.oPosZ=M.to_world(dir,o.oPosX,o.oPosY,o.oPosZ)end
local function G()if J==nil then return end
ax(J.o,J.dir)if J.mo~=nil and J.mo~=J.o then ax(J.mo,J.dir)end
local mm=J.mario
if mm~=nil then
local m,cJ=mm.m,J.dir
local wx,wy,wz=M.to_world(cJ,m.pos.x,m.pos.y,m.pos.z)m.pos.x,m.pos.y,m.pos.z=M.to_local(mm.posDir,wx,wy,wz)wx,wy,wz=M.to_world(cJ,m.vel.x,m.vel.y,m.vel.z)m.vel.x,m.vel.y,m.vel.z=M.to_local(mm.velDir,wx,wy,wz)end
J=nil
end
function P.touch_turned(m,o)
local F=OF.forge
if m==nil or o==nil or F==nil or type(F.grav_body)~="function"then return nil end
local bl=F.grav_body(o)if bl==nil then return nil end
local i=m.playerIndex or 0
local aS=C.active_for(m)and C.W.dir or DOWN
local bA=P.st[i]
local am=bA~=nil and bA.rep or DOWN
local bB,bC,bD=M.to_world(aS,m.pos.x,m.pos.y,m.pos.z)
local bX,bY,bZ=M.to_world(am,0,1,0)
local same=am==bl
local mx,my,mz=bB+bX*80,bC+bY*80,bD+bZ*80
local a6=F.grav_touches(o,mx,my,mz,same and 37 or 80,80)if a6==false then return false end
local a4=m.marioObj
local aM=INT_SUBTYPE_DELAY_INVINCIBILITY
if i==0 and aM~=nil and a4~=nil then
local across=(tonumber(a4.hurtboxRadius)or 0)>0 and a4.hurtboxRadius or 37
if not same then across=across+43 end
local sub=tonumber(o.oInteractionSubtype)or 0
if F.grav_touches(o,mx,my,mz,across,80,true)then
o.oInteractionSubtype=sub&~aM
else
o.oInteractionSubtype=sub|aM
end
end
F.grav_hitbox_own(o)
local mo=m.marioObj
U(o,bl)if mo~=nil and mo~=o then U(mo,bl)end
m.pos.x,m.pos.y,m.pos.z=M.to_local(bl,bB,bC,bD)
local vx,vy,vz=M.to_world(am,m.vel.x,m.vel.y,m.vel.z)m.vel.x,m.vel.y,m.vel.z=M.to_local(bl,vx,vy,vz)J={o=o,mo=mo,dir=bl,mario={m=m,posDir=aS,velDir=am}}return true
end
local O={}O[INTERACT_DOOR]=true
O[INTERACT_WARP_DOOR]=true
P.DOOR_TYPES=O
hook_event(HOOK_ALLOW_INTERACT,function(m,o,ad)
local bn=OF.gravplanet
if bn~=nil and bn.allow_interact~=nil then bn.allow_interact(m,o,ad)end
G()
local aT=P.touch_turned(m,o)if aT==false then return false end
if aT==true then return end
if R()then return end
if O[ad]and m~=nil and P.dir_of(m.playerIndex)~=DOWN then
return false
end
if not C.active_for(m)or o==nil then return end
local dir=C.W.dir
U(o,dir)
local a7=m.marioObj
if a7~=nil and a7~=o then U(a7,dir)end
J={o=o,mo=a7,dir=dir}end)hook_event(HOOK_ON_INTERACT,function(m,o,a5,value)
local bo=OF.gravplanet
if bo~=nil and bo.interacted~=nil then bo.interacted()end
if J==nil then return end
G()end)hook_event(HOOK_ON_INTERACTIONS,function(m)
local bp=OF.gravplanet
if bp~=nil and bp.interacted~=nil then bp.interacted()end
if J==nil then return end
G()end)
local av=0.30
local al=0x1800
local function ao(b_)
local q=b_.q
local b0,b1,b2,b3,by,b4,cx,cy,cz=M.quat_axes(q[1],q[2],q[3],q[4])return{b0,b1,b2},{b3,by,b4},{cx,cy,cz}end
function P.body_up(i)
local _,b5=ao(P.st[i])return b5
end
function P.tag_up(i)
local GP=OF.gravplanet
if GP~=nil and GP.on and type(GP.tag_up)=="function"then
local x,y,z=GP.tag_up(i)if x~=nil then return x,y,z end
return nil
end
if R()then return nil end
local bE=P.st[i]if bE==nil or not bE.turned then return nil end
local ey=P.body_up(i)if ey[2]>0.9999 then return nil end
return ey[1],ey[2],ey[3]end
function P.over_head(i,x,y,z,aD)
local bF,b6,b7=P.tag_up(i)if bF==nil then return x,y,z end
y=y-aD
return x+bF*aD,y+b6*aD,z+b7*aD
end
local function aU(bG)
local t={M.quat_of_dir(bG.rep)}
local q=bG.q
local w,x,y,z,done=M.quat_step(q[1],q[2],q[3],q[4],t[1],t[2],t[3],t[4],av)q[1],q[2],q[3],q[4]=w,x,y,z
return done
end
local function aN(m,a8,dir)
local o=m.marioObj
if o==nil then return end
if a8.hitboxSaved==nil then
a8.hitboxSaved={o.hitboxRadius,o.hitboxDownOffset}end
local h=o.hitboxHeight
if dir==M.UP then
o.hitboxRadius=a8.hitboxSaved[1]o.hitboxDownOffset=h
else
o.hitboxRadius=math.max(a8.hitboxSaved[1],100)o.hitboxDownOffset=h*0.5
end
end
local function ae(m,a9)
local o=m.marioObj
if o==nil or a9.hitboxSaved==nil then return end
o.hitboxRadius=a9.hitboxSaved[1]o.hitboxDownOffset=a9.hitboxSaved[2]a9.hitboxSaved=nil
end
function P.draw(m,st,N)
local o=m.marioObj
if o==nil then return end
local ap=o.header.gfx
local a_=aU(st)
local ex,b8,ez=ao(st)
local aV=not(a_ and st.rep==DOWN)
local dx,dy,dz=0,0,0
if N~=nil then
dx,dy,dz=M.to_world(st.rep,N[1],N[2],N[3])end
if st.rep~=DOWN or N~=nil then
ap.pos.x,ap.pos.y,ap.pos.z=m.pos.x+dx,m.pos.y+dy,m.pos.z+dz
end
if not aV then
if st.turned then
ap.shadowInvisible=false
ae(m,st)st.turned=false
end
return
end
st.turned=true
if ap.throwMatrix~=nil then ap.throwMatrix=nil end
local a=ap.angle
local bq=st.localAngle
bq[1],bq[2],bq[3]=a.x,a.y,a.z
local p,y,r=M.world_euler(ex,b8,ez,a.x,a.y,a.z)
local lw=st.lastWorld
if math.abs(M.s16(y-lw[2]))>al or math.abs(M.s16(r-lw[3]))>al
or math.abs(M.s16(p-lw[1]))>al then
local pa=ap.prevAngle
if pa~=nil then pa.x,pa.y,pa.z=p,y,r end
end
lw[1],lw[2],lw[3]=p,y,r
a.x,a.y,a.z=p,y,r
ap.shadowInvisible=true
if st.rep~=DOWN then aN(m,st,st.rep)else ae(m,st)end
end
local function aw(m)if R()or m==nil then return DOWN end
local bH=P.st[m.playerIndex or 0]return bH~=nil and bH.rep or DOWN
end
P.rep_for=aw
function P.local_pos(m)
local bd=aw(m)
local p=m.pos
if bd==DOWN or C.active_for(m)then return p.x,p.y,p.z end
return M.to_local(bd,p.x,p.y,p.z)end
function P.frame_ray(m,up,dx,dy,dz)if type(collision_find_surface_on_ray)~="function"then return nil end
local aJ=aw(m)
local p=m.pos
if aJ==DOWN then
local aZ=collision_find_surface_on_ray(p.x,p.y+up,p.z,dx,dy,dz)
local s=aZ~=nil and aZ.surface or nil
if s==nil or s.normal==nil then return nil end
local h=aZ.hitPos
return s,s.normal.x,s.normal.y,s.normal.z,h~=nil and h.x or p.x,h~=nil and h.y or p.y,h~=nil and h.z or p.z
end
local br,bs,bt=p.x,p.y,p.z
if C.active_for(m)then br,bs,bt=M.to_world(aJ,br,bs,bt)end
local b9,ca,cb=M.to_world(aJ,0,up,0)
local rx,ry,rz=M.to_world(aJ,dx,dy,dz)
local s,hx,hy,hz=C.cast(br+b9,bs+ca,bt+cb,rx,ry,rz)if s==nil or s.normal==nil then return nil end
local nx,ny,nz=C.world_normal(C.W,s)nx,ny,nz=M.to_local(aJ,nx,ny,nz)hx,hy,hz=M.to_local(aJ,hx,hy,hz)return s,nx,ny,nz,hx,hy,hz
end
local function X(yaw,x,z)
local a=M.s16_to_rad(yaw)
local c,s=math.cos(a),math.sin(a)return x*c+z*s,-x*s+z*c
end
local function aj(m,bI,f)bI.plat=nil
if(m.action&ACT_FLAG_AIR)~=0 then return end
if f==nil or C.is_pseudo(f)then return end
local o=f.object
if o==nil then return end
local dx,dy,dz=m.pos.x-o.oPosX,m.pos.y-o.oPosY,m.pos.z-o.oPosZ
local cc,cd=X(-o.oFaceAngleYaw,dx,dz)bI.plat={o=o,x=cc,y=dy,z=cd}end
local function az(m,bu)
local p=bu.plat
bu.plat=nil
if p==nil or bu.rep==DOWN then return end
local o=p.o
if o.activeFlags==0 then return end
local ce,cf=X(o.oFaceAngleYaw,p.x,p.z)
local bJ,bK,bL=o.oPosX+ce,o.oPosY+p.y,o.oPosZ+cf
if M.len(bJ-m.pos.x,bK-m.pos.y,bL-m.pos.z)>200 then return end
m.pos.x,m.pos.y,m.pos.z=bJ,bK,bL
end
P.yaw_rotate=X
local function aA(m)if R()then return end
local i=m.playerIndex
local aW=P.st[i]if aW==nil then return end
G()if C.W~=nil then C.close()end
az(m,aW)
local want=P.wanted_rep(m)if want~=aW.rep then
local aH=(m.action&ACT_FLAG_AIR)==0
P.convert(m,aW.rep,want)aW.rep=want
aW.justChanged=aH and want~=DOWN
end
if want==DOWN then return end
local aK=m.pos
local lx,ly,lz=M.to_local(want,aK.x,aK.y,aK.z)aK.x,aK.y,aK.z=lx,ly,lz
C.open(m,want)C.localize(m.floor)C.localize(m.ceil)C.localize(m.wall)
local o=m.marioObj
if o~=nil then
local aL=o.header.gfx
aL.pos.x,aL.pos.y,aL.pos.z=lx,ly,lz
local bw=aW.localAngle
aL.angle.x,aL.angle.y,aL.angle.z=bw[1],bw[2],bw[3]end
aW.held=m.heldObj
end
local function ab(m,bM)
local o=bM.held
bM.held=nil
if o==nil or m.heldObj~=nil then return end
if o.activeFlags==0 then return end
local up=P.body_up(m.playerIndex)
local fx,fz=M.yaw_dir(m.faceAngle.y)
local bf,bN,bg=M.to_world(P.st[m.playerIndex].rep,fx,0,fz)o.oPosX=m.pos.x+up[1]*60+bf*40
o.oPosY=m.pos.y+up[2]*60+bN*40
o.oPosZ=m.pos.z+up[3]*60+bg*40
local yaw=M.yaw_of(bf,bg)if yaw~=nil then
o.oMoveAngleYaw=yaw
o.oFaceAngleYaw=yaw
end
end
local function aB(m,cg)
local s=m.statusForCamera
if s==nil then return end
s.pos.x,s.pos.y,s.pos.z=m.pos.x,m.pos.y,m.pos.z
local ch,ci=M.yaw_dir(m.faceAngle.y)
local cj,_,ck=M.to_world(cg.rep,ch,0,ci)
local yaw=M.yaw_of(cj,ck)if yaw~=nil then s.faceAngle.y=yaw end
end
local T=32500
local function aO(m,a0,a1)if m.playerIndex~=0 then return end
if a1 then a0.voidFrames=a0.voidFrames+1 else a0.voidFrames=0 end
local p=m.pos
local out=math.abs(p.x)>T or math.abs(p.y)>T
or math.abs(p.z)>T
if out and not a0.voidKilled then
a0.voidKilled=true
a0.voidFrames=0
if OF.gravity then OF.gravity.fell_out()end
OF.groups.trigger_warp(m,WARP_OP_DEATH)end
end
local function aI(m,aX)
local cl,cm=M.yaw_dir(M.s16(m.faceAngle.y+aX))
local x,z=cl*5.0,cm*5.0
local p=m.pos
local fy=C.floor_at(p.x+x,p.y+100.0,p.z+z)
local by=C.floor_at(p.x-x,p.y+100.0,p.z-z)if fy==nil or by==nil then return 0 end
local fd=fy-p.y
local bx=p.y-by
local d=(fd*fd<bx*bx)and fd or bx
return M.rad_to_s16(math.atan(d,5.0))end
local function aE(m)if m.action~=ACT_WALKING then return end
local o=m.marioObj
if o==nil then return end
local target=-math.floor(aI(m,0)*m.forwardVel/40.0)
local aF=o.oMarioWalkingPitch or 0
if aF<target then aF=math.min(aF+0x800,target)else aF=math.max(aF-0x800,target)end
o.oMarioWalkingPitch=aF
o.header.gfx.angle.x=aF
end
local function aG(m)if R()then return end
local i=m.playerIndex
local aC=P.st[i]if aC==nil then return end
G()if C.active_for(m)then
local W=C.W
local a2=W.void
local aY=W.real
aE(m)
local o=m.marioObj
local delta=nil
local bO,bP,bQ=m.pos.x,m.pos.y,m.pos.z
if o~=nil then
local gp=o.header.gfx.pos
delta={gp.x-bO,gp.y-bP,gp.z-bQ}end
C.close()
local cn,co,cp=M.to_world(aC.rep,bO,bP,bQ)m.pos.x,m.pos.y,m.pos.z=cn,co,cp
P.draw(m,aC,delta)aB(m,aC)ab(m,aC)aO(m,aC,a2)aj(m,aC,aY)else
aC.plat=nil
aC.voidFrames=0
if aC.turned then P.draw(m,aC,nil)end
end
local g=OF.gravity
if i==0 and g~=nil and g.auto.on and g.auto_still_on()then g.auto_after(m,aC)end
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,aA)
local aa=nil
do
local chain=OF.hook_chain~=nil and OF.hook_chain(HOOK_BEFORE_MARIO_UPDATE)or nil
if chain~=nil then aa=chain[#chain]end
end
hook_event(HOOK_MARIO_UPDATE,aG)
local ag=nil
do
local chain=OF.hook_chain~=nil and OF.hook_chain(HOOK_MARIO_UPDATE)or nil
if chain~=nil then ag=chain[#chain]end
end
local function ah(chain,link,a3)if chain==nil or link==nil then return false end
for i=1,#chain do
if chain[i]==link then
table.remove(chain,i)if a3 then table.insert(chain,1,link)else table.insert(chain,link)end
return true
end
end
return false
end
P.hookLinks={before=aa,after=ag}P.move_link=ah
function P.order_hooks()if OF.hook_chain==nil then return false end
local a=ah(OF.hook_chain(HOOK_BEFORE_MARIO_UPDATE),aa,false)
local b=ah(OF.hook_chain(HOOK_MARIO_UPDATE),ag,true)return a and b
end
hook_event(HOOK_ON_MODS_LOADED,function()P.order_hooks()end)hook_event(HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,function(m)if R()then return end
if m.playerIndex==0 and OF.gravcam~=nil then
OF.gravcam.steer(m,P.st[0].rep)end
if C.active_for(m)then
C.geometry(m)
local W=C.W
local bR=P.st[m.playerIndex]
local changed=bR.justChanged
bR.justChanged=false
if(changed or W.void)and m.playerIndex==0 and m.action~=0
and(m.action&ACT_FLAG_AIR)==0
and(m.action&ACT_GROUP_MASK)~=ACT_GROUP_CUTSCENE
and m.pos.y>m.floorHeight+4 then
set_mario_action(m,ACT_FREEFALL,0)end
return false
end
end)
local function ak()if R()then return end
G()if C.W~=nil then C.close()end
for i=0,MAX_PLAYERS-1 do
local ba=P.st[i]ba.rep=DOWN
ba.voidFrames=0
ba.voidKilled=false
ba.held=nil
end
if OF.gravity~=nil and OF.gravity.auto.on then OF.gravity.auto_reset("level")end
end
P.forget_reps=ak
hook_event(HOOK_ON_LEVEL_INIT,ak)hook_event(HOOK_ON_WARP,function()if R()then return end
G()if C.W~=nil then C.close()end
local bb=P.st[0]bb.rep=DOWN
bb.voidFrames=0
bb.voidKilled=false
bb.held=nil
if OF.gravity~=nil and OF.gravity.auto.on then OF.gravity.auto_reset("warp")end
end)
function P.frame_of(i)if R()or i==nil then return DOWN end
local bS=OF.gravplanet
if bS~=nil and bS.on then return DOWN end
local bT=P.st[i]if bT==nil then return DOWN end
return bT.rep or DOWN
end
function P.vec_world(i,x,y,z)
local bh=P.frame_of(i)if bh==DOWN then return x,y,z end
return M.to_world(bh,x,y,z)end
function P.vec_local(i,x,y,z)
local bi=P.frame_of(i)if bi==DOWN then return x,y,z end
return M.to_local(bi,x,y,z)end
function P.up_of(i)
local bj=P.frame_of(i)if bj==DOWN then return 0,1,0 end
return M.to_world(bj,0,1,0)end
function P.normal_local(m,s)if s==nil or s.normal==nil then return nil end
local n=s.normal
if m==nil or C.active_for(m)then return n.x,n.y,n.z end
local bk=P.frame_of(m.playerIndex or 0)if bk==DOWN then return n.x,n.y,n.z end
return M.to_local(bk,n.x,n.y,n.z)end
P.GROUND_LEGS=3
function P.ground_under(dir,x,y,z,ai,aP)if type(collision_find_surface_on_ray)~="function"then return nil end
dir=M.valid(dir)and dir or DOWN
ai,aP=ai or 0,aP or 4000
local ux,uy,uz=M.to_world(dir,0,1,0)
local ox,oy,oz=x+ux*ai,y+uy*ai,z+uz*ai
local left=aP+ai
for _=1,P.GROUND_LEGS do
if left<=1 then return nil end
local aQ=collision_find_surface_on_ray(ox,oy,oz,-ux*left,-uy*left,-uz*left)
local s=aQ~=nil and aQ.surface or nil
local h=aQ~=nil and aQ.hitPos or nil
if s==nil or h==nil or s.normal==nil then return nil end
local n=s.normal
local cq,bU,cr=M.to_local(dir,n.x,n.y,n.z)if bU>0.01 then
local _,cs=M.to_local(dir,h.x,h.y,h.z)return h.x,h.y,h.z,s,cs,cq,bU,cr
end
local bz=(ox-h.x)*ux+(oy-h.y)*uy+(oz-h.z)*uz
left=left-math.max(bz,0)-2
ox,oy,oz=h.x-ux*2,h.y-uy*2,h.z-uz*2
end
return nil
end
function P.frame_cast(dir,ct,cu,cv,dx,dy,dz)if type(collision_find_surface_on_ray)~="function"or not M.valid(dir)then return nil end
local cw,cA,cB=M.to_world(dir,ct,cu,cv)
local cC,cD,cE=M.to_world(dir,dx,dy,dz)
local aR=collision_find_surface_on_ray(cw,cA,cB,cC,cD,cE)
local s=aR~=nil and aR.surface or nil
local h=aR~=nil and aR.hitPos or nil
if s==nil or h==nil or s.normal==nil then return nil end
local n=s.normal
local _,cF=M.to_local(dir,n.x,n.y,n.z)
local cG,cH,cI=M.to_local(dir,h.x,h.y,h.z)return cG,cH,cI,cF
end
function P.ready()return type(P.draw)=="function"end
