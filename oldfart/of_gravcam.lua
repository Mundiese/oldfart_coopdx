OF=OF or{}
OF.gravcam=OF.gravcam or{}
local G=OF.gravcam
local M=OF.gravaxes
local DOWN=M.DOWN
local U,a9=math.abs,math.sqrt
local ab=0.17
G.SWING_PER_FRAME=ab
local aG=0x800
G.T={18432,16384,18432}G.owned=false
G.dir=DOWN
G.S={1,0,0,0}G.swinging=false
G.armed=false
G.ran=false
G.vpos,G.vfocus,G.vroll=nil,nil,0
G.wrote=nil
G.rsign=1
G.halfErr=0
G.rollStep=0
G.lastRoll=nil
G.distEff=0
G.view=nil
G.force=false
function G.to_v(dir,x,y,z)
local bB=G.T
local lx,ly,lz=M.to_local(dir,x,y,z)return lx+bB[1],ly+bB[2],lz+bB[3]end
function G.from_v(dir,x,y,z)
local bC=G.T
return M.to_world(dir,x-bC[1],y-bC[2],z-bC[3])end
local function ap(aY,aZ,a_,a0,bw,a1,by,a2)return aY*bw-aZ*a1-a_*by-a0*a2,aY*a1+aZ*bw+a_*a2-a0*by,aY*by-aZ*a2+a_*bw+a0*a1,aY*a2+aZ*by-a_*a1+a0*bw
end
G.quat_mul=ap
local function ae()
local m=gMarioStates[0]return m~=nil and m.area~=nil and m.area.camera or nil
end
local function aa(v)return v~=nil and v.x~=nil and v.y~=nil and v.z~=nil
end
local function J(L)return L~=nil and aa(L.pos)and aa(L.focus)end
G.lakitu_ok=J
local function aw()
local L=gLakituState
local t={}
local function add(v)if aa(v)then t[#t+1]=v end end
if L~=nil then
add(L.curPos);add(L.curFocus);add(L.goalPos);add(L.goalFocus)end
local c=ae()if c~=nil then
add(c.pos)add(c.focus)end
return t
end
G.state_vecs=aw
local function X(fn)for _,v in ipairs(aw())do
v.x,v.y,v.z=fn(v.x,v.y,v.z)end
for _,v in pairs({G.vpos,G.vfocus})do
v[1],v[2],v[3]=fn(v[1],v[2],v[3])end
end
G.map_state=X
local function N(dir)
local c=ae()if c==nil or c.areaCenX==nil then return end
local key=c._pointer
if G.areaKey~=key or G.areaCenW==nil then
if dir==nil then return end
G.areaKey=key
G.areaCenW={c.areaCenX,c.areaCenY,c.areaCenZ}end
local w=G.areaCenW
if dir==nil then
c.areaCenX,c.areaCenY,c.areaCenZ=w[1],w[2],w[3]else
c.areaCenX,c.areaCenY,c.areaCenZ=G.to_v(dir,w[1],w[2],w[3])end
end
G.area_centre=N
local R={}for _,n in ipairs({"CAMERA_MODE_FIXED","CAMERA_MODE_PARALLEL_TRACKING","CAMERA_MODE_SPIRAL_STAIRS","CAMERA_MODE_BOSS_FIGHT"})do
if _G[n]~=nil then R[_G[n]]=true end
end
G.WORLD_MODES=R
local function aA()
local L=gLakituState
if not R[L.mode]then return end
local free=CAMERA_MODE_FREE_ROAM or 0x0A
L.mode=free
local c=ae()if c~=nil then c.mode=free end
end
local function am()if gLakituState==nil then return false end
if get_first_person_enabled()then return false end
if camera_is_frozen()then return false end
local aE,spec=OF.camera,OF.spectate
if aE~=nil and aE.active~=nil and aE.active()then return false end
if spec~=nil and spec.is_active~=nil and spec.is_active()then return false end
return true
end
G.camera_free=am
local function O(on)if not on and OF.util.asks(OF.warp,"camera_flag_latch")then OF.warp.camera_flag_latch()end
local v=0
if on then
if OF.util.asks(OF.warp,"camera_floor_held")and OF.warp.camera_floor_held()then return end
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local aI=me~=nil and me.currLevelNum or 0
local vanilla=true
if OF.util~=nil then vanilla=OF.util.optional("level_is_vanilla_level",true,aI)end
v=vanilla~=false and 1 or 0
end
if OF.util~=nil then
OF.util.optional("camera_set_use_course_specific_settings",nil,v)elseif camera_set_use_course_specific_settings~=nil then
camera_set_use_course_specific_settings(v)end
end
G.course_rules=O
local function ai()
local m=gMarioStates[0]
local s=m~=nil and m.statusForCamera or nil
if s==nil or s.pos==nil or s.faceAngle==nil or m.pos==nil or m.faceAngle==nil then return end
local bl=OF.util.asks(OF.gravplayer,"rep_of")and OF.gravplayer.rep_of(0)or DOWN
s.pos.x,s.pos.y,s.pos.z=m.pos.x,m.pos.y,m.pos.z
s.faceAngle.y=M.reframe_yaw(bl,DOWN,m.faceAngle.y)end
local function T(m)if m.playerIndex~=0 or not G.owned then return end
local s=m.statusForCamera
if s==nil or s.pos==nil or s.faceAngle==nil or m.pos==nil or m.faceAngle==nil then return end
local bn=OF.util.asks(OF.gravplayer,"rep_of")and OF.gravplayer.rep_of(0)or DOWN
s.pos.x,s.pos.y,s.pos.z=G.to_v(G.dir,m.pos.x,m.pos.y,m.pos.z)s.faceAngle.y=M.reframe_yaw(bn,G.dir,m.faceAngle.y)G.armed=true
end
G.hand_player=T
local function P()G.vpos,G.vfocus,G.vroll=nil,nil,0
G.wrote=nil
G.lastRoll=nil
G.rollStep=0
G.forget_node()end
local function take()
local L=gLakituState
if not J(L)then return end
if OF.gravcollide~=nil then OF.gravcollide.register_find_hooks()end
G.vpos={L.pos.x,L.pos.y,L.pos.z}G.vfocus={L.focus.x,L.focus.y,L.focus.z}G.vroll=L.roll or 0
local bD=G.T
X(function(x,y,z)return x+bD[1],y+bD[2],z+bD[3]end)G.dir=DOWN
G.S={1,0,0,0}G.swinging=false
G.owned=true
G.areaKey,G.areaCenW=nil,nil
N(DOWN)aA()O(false)
local m=gMarioStates[0]if m~=nil then T(m)end
end
G.take=take
local function ao(ran)
local L=gLakituState
local bE=G.T
X(function(x,y,z)return x-bE[1],y-bE[2],z-bE[3]end)if ran and G.vpos~=nil and G.vfocus~=nil and J(L)then
L.pos.x,L.pos.y,L.pos.z=G.vpos[1],G.vpos[2],G.vpos[3]L.focus.x,L.focus.y,L.focus.z=G.vfocus[1],G.vfocus[2],G.vfocus[3]L.roll=G.vroll or 0
end
N(nil)G.owned=false
G.dir=DOWN
G.S={1,0,0,0}G.swinging=false
P()ai()O(true)end
G.settle_back=ao
local function ah(ran)
local L=gLakituState
local dir=G.dir
if L~=nil then
X(function(x,y,z)return G.from_v(dir,x,y,z)end)if ran and G.vpos~=nil and G.vfocus~=nil and J(L)then
L.pos.x,L.pos.y,L.pos.z=G.vpos[1],G.vpos[2],G.vpos[3]L.focus.x,L.focus.y,L.focus.z=G.vfocus[1],G.vfocus[2],G.vfocus[3]L.roll=0
end
end
N(nil)G.owned=false
G.dir=DOWN
G.S={1,0,0,0}G.swinging=false
P()ai()O(true)end
G.force_back=ah
local function aj(m,ak)
local old=G.dir
if ak==old then return end
local p=m.pos
if not aa(p)then return end
local bF,bG,bH=G.to_v(old,p.x,p.y,p.z)
local bI,by,bJ=G.to_v(ak,p.x,p.y,p.z)
local dx,dy,dz=bI-bF,by-bG,bJ-bH
X(function(x,y,z)return x+dx,y+dy,z+dz end)
local qw,qx,qy,qz=M.quat_of_dir(old)
local nw,bK,bL,bM=M.quat_of_dir(ak)
local S=G.S
local tw,tx,ty,tz=ap(S[1],S[2],S[3],S[4],qw,qx,qy,qz)G.S={M.quat_norm(ap(tw,tx,ty,tz,nw,-bK,-bL,-bM))}G.dir=ak
G.swinging=true
N(ak)T(m)end
G.change_frame=aj
function G.forget_node()G.wrote=nil
end
function G.node_now(w)w=w or G.wrote
if w==nil then return nil end
local mods=OF.modifiers
if mods==nil or type(mods.camera_node)~="function"then return nil end
local aq=mods.camera_node()if aq==nil then return nil end
if type(cast_graph_node)~="function"then return nil end
aq=cast_graph_node(aq)if aq==nil then return nil end
local p,f=aq.pos,aq.focus
if p==nil or f==nil then return nil end
if U(p.x-w[1])>0.5 or U(p.y-w[2])>0.5 or U(p.z-w[3])>0.5
or U(f.x-w[4])>0.5 or U(f.y-w[5])>0.5 or U(f.z-w[6])>0.5 then
return nil
end
return aq
end
local function ag(bN,by,bO,bP,bQ,bR)return M.roll_for_up(bN*1000,by*1000,bO*1000,0,0,0,bP,bQ,bR)end
function G.prev_dir(bo,bp,bq,aS,uy,aT,want,aJ)
local bx,by,bz=bo,bp,bq
local az=0.004
for _=1,2 do
local r0=ag(bx,by,bz,aS,uy,aT)
local d=M.s16(want-r0)if U(d)<=8 then return bx,by,bz end
local aM,aN,aO=M.norm(M.cross(bx,by,bz,aS,uy,aT))if aM==0 and aN==0 and aO==0 then return nil end
local a3,a4,a5=M.cross(bx,by,bz,aM,aN,aO)
local ba,bb,bd=M.norm(bx+aM*az,by+aN*az,bz+aO*az)
local g1=M.s16(ag(ba,bb,bd,aS,uy,aT)-r0)/az
ba,bb,bd=M.norm(bx+a3*az,by+a4*az,bz+a5*az)
local g2=M.s16(ag(ba,bb,bd,aS,uy,aT)-r0)/az
local gg=g1*g1+g2*g2
if gg<1 then return nil end
local k=d/gg
local br,bs,sz=(aM*g1+a3*g2)*k,(aN*g1+a4*g2)*k,(aO*g1+a5*g2)*k
if M.len(br,bs,sz)>aJ then return nil end
bx,by,bz=M.norm(bx+br,by+bs,bz+sz)end
local d=M.s16(want-ag(bx,by,bz,aS,uy,aT))if U(d)>64 then return nil end
return bx,by,bz
end
function G.prev_place(aU,bf,by,bg,bt,bu,bA,aV)
local p,f=aU.pos,aU.focus
local ox,oy,oz=p.x-f.x,p.y-f.y,p.z-f.z
local av=M.len(ox,oy,oz)if av<1 then return false end
local a6,a7,a8=ox/av,oy/av,oz/av
local turn=M.len(bf-a6,by-a7,bg-a8)
local nx,ny,nz=G.prev_dir(a6,a7,a8,bt,bu,bA,aV,turn*1.5+0.02)if nx==nil then nx,ny,nz=bf,by,bg end
p.x,p.y,p.z=f.x+nx*av,f.y+ny*av,f.z+nz*av
local hx,hy,hz=M.norm(nx+bf,ny+by,nz+bg)G.lastHalfErr=U(M.s16(aV-ag(hx,hy,hz,bt,bu,bA)))return true
end
function G.turned(dir,S,w,p,f)
local function show(x,y,z)
local wx,wy,wz=G.from_v(dir,x,y,z)
local bS,ry,rz=M.quat_rotate(S[1],S[2],S[3],S[4],wx-w[1],wy-w[2],wz-w[3])return w[1]+bS,w[2]+ry,w[3]+rz
end
local bT,py,bU=show(p[1],p[2],p[3])
local bV,bW,bX=show(f[1],f[2],f[3])
local up=M.AXES[dir][2]
local bY,bZ,b_=M.quat_rotate(S[1],S[2],S[3],S[4],up[1],up[2],up[3])return bT,py,bU,bV,bW,bX,bY,bZ,b_
end
local function ay(m)
local L=gLakituState
if G.vpos==nil or G.vfocus==nil or not J(L)or m==nil or not aa(m.pos)then return end
local S=G.S
if G.swinging then
local w,x,y,z,done=M.quat_step(S[1],S[2],S[3],S[4],1,0,0,0,ab)G.S={w,x,y,z}if done then
G.S={1,0,0,0}G.swinging=false
end
S=G.S
end
local pw={m.pos.x,m.pos.y,m.pos.z}
local px,py,pz,fx,fy,fz,ux,aW,uz=G.turned(G.dir,S,pw,G.vpos,G.vfocus)
local dx,dz=fx-px,fz-pz
if dx*dx+dz*dz<1.0 then
local h=a9(ux*ux+uz*uz)if h>1e-6 then px,pz=px+ux/h,pz+uz/h else px=px+1 end
end
local bh,by,bi,bj=M.norm(px-fx,py-fy,pz-fz)G.distEff=bj or 0
local d=ux*bh+aW*by+uz*bi
ux,aW,uz=M.norm(ux-d*bh,aW-d*by,uz-d*bi)
local aB=M.roll_for_up(px,py,pz,fx,fy,fz,ux,aW,uz)
local step=G.lastRoll~=nil and M.s16(aB-G.lastRoll)or 0
G.lastRoll=aB
G.rollStep=step
local aP=aB
local aX=G.node_now()if aX~=nil and G.prev_place(aX,bh,by,bi,ux,aW,uz,aB)then
G.halfErr=G.lastHalfErr or 0
elseif U(step)>aG then
L.skipCameraInterpolationTimestamp=get_global_timer()G.halfErr=0
else
aP=M.s16(aB-math.floor(step/4+0.5))G.halfErr=U(math.floor(step/4+0.5))end
L.pos.x,L.pos.y,L.pos.z=px,py,pz
L.focus.x,L.focus.y,L.focus.z=fx,fy,fz
L.roll=M.s16(aP+(G.vroll or 0))G.wrote={px,py,pz,fx,fy,fz}end
G.display=ay
function G.open_window()G.armed=false
if not G.owned then return nil end
local L=gLakituState
if not J(L)then return nil end
local w,vp,vf=G.wrote,G.vpos,G.vfocus
if w~=nil and vp~=nil and vf~=nil and U(L.pos.x-w[1])<0.5 and U(L.pos.y-w[2])<0.5
and U(L.pos.z-w[3])<0.5 and U(L.focus.x-w[4])<0.5
and U(L.focus.y-w[5])<0.5 and U(L.focus.z-w[6])<0.5 then
L.pos.x,L.pos.y,L.pos.z=vp[1],vp[2],vp[3]L.focus.x,L.focus.y,L.focus.z=vf[1],vf[2],vf[3]end
N(G.dir)G.ran=true
return OF.gravcollide.open_cam(gMarioStates[0],G.dir,G.T)end
local function update(aC)
local C=OF.gravcollide
if C~=nil and C.W~=nil and C.W.cam then C.close()end
G.armed=false
local ran=G.ran
G.ran=false
local L=gLakituState
local m=gMarioStates[0]if ran and J(L)then
G.vpos={L.pos.x,L.pos.y,L.pos.z}G.vfocus={L.focus.x,L.focus.y,L.focus.z}G.vroll=L.roll or 0
end
if m==nil or m.marioObj==nil or m.area==nil or not aa(m.pos)or not J(L)then
if G.owned then ah(ran)end
return
end
local normal=aC==PLAY_MODE_NORMAL or aC==PLAY_MODE_PAUSED
if not normal then
if G.owned and ran then ay(m)end
return
end
local aD=OF.gravity and OF.gravity.effective_dir()or DOWN
local aQ=OF.util.asks(OF.gravplayer,"rep_of")and OF.gravplayer.rep_of(0)or DOWN
local ax=OF.gravity and OF.gravity.cfg.camRotate
local free=am()
local ad=aQ
if aQ~=aD then
if G.pendingDir~=aQ then G.pendingDir,G.pendingFrames=aQ,0 end
G.pendingFrames=G.pendingFrames+1
if G.pendingFrames<20 then ad=G.dir end
else
G.pendingDir=nil
end
if not ax then ad=DOWN end
local aR=free and((ax and aD~=DOWN)or(G.owned and(G.dir~=DOWN or G.swinging))or G.force)if not aR then
if G.owned then
if free and G.dir==DOWN and not G.swinging then ao(ran)else ah(ran)end
end
return
end
local aF=false
if not G.owned then
take()aF=true
end
if ad~=G.dir then
aj(m,ad)aF=true
end
aA()O(false)if ran or aF then ay(m)end
end
G.update=update
local function aK()
local g=OF.gravity
return not G.owned and not G.force and(g==nil or not g.live)end
G.idle_now=aK
hook_event(HOOK_ON_PLAY_MODE_UPDATE,function(aL)if aK()then return end
update(aL)end)hook_event(HOOK_MARIO_UPDATE,function(m)if not G.owned then return end
T(m)end,OF.LOCAL_MARIO)hook_event(HOOK_ON_SET_CAMERA_MODE,function(c,mode,frames)if not G.owned then return end
if R[mode]then return false end
end)hook_event(HOOK_ON_LEVEL_INIT,function()G.forget_node()if aK()then return end
if G.owned then
local C=OF.gravcollide
if C~=nil and C.W~=nil and C.W.cam then C.close()end
local dir=OF.gravity and OF.gravity.effective_dir()or DOWN
if not(OF.gravity and OF.gravity.cfg.camRotate)then dir=DOWN end
G.dir=dir
G.S={1,0,0,0}G.swinging=false
G.pendingDir=nil
G.areaKey,G.areaCenW=nil,nil
P()end
end)hook_event(HOOK_ON_WARP,function()G.forget_node()end)
local function al()if not J(gLakituState)then return nil end
local p,f=gLakituState.pos,gLakituState.focus
local rx,b0,b1,b2,b3,b4,b5,b6,b7=M.lookat_basis(p.x,p.y,p.z,f.x,f.y,f.z)if rx==nil then return nil end
return{r={rx,b0,b1},u={b2,b3,b4},f={b5,b6,b7},href={0,1,0},roll=0}end
G.current_view=al
function G.steer(m,aH)if G.owned then
if aH==G.dir or m.intendedMag<=0 then return end
m.intendedYaw=M.reframe_yaw(G.dir,aH,m.intendedYaw)return
end
if aH==DOWN then return end
if m.intendedMag<=0 then return end
local c=m.controller
if c==nil then return end
local sx,sy=c.stickX,c.stickY
if sx*sx+sy*sy<1 then return end
local v=al()if v==nil then return end
local n=M.AXES[aH][2]
local d,bk=M.stick_dir(sx,sy,v.r,v.u,v.f,v.href,n,G.rsign)G.rsign=bk
if d==nil then return end
local b8,_,b9=M.to_local(aH,d[1],d[2],d[3])
local yaw=M.yaw_of(b8,b9)if yaw~=nil then m.intendedYaw=yaw end
end
function G.ready()return type(G.steer)=="function"end
