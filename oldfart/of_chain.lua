OF=OF or{}
OF.chain=OF.chain or{}
local chain=OF.chain
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
chain.LENGTH=520
chain.SLIP=20
chain.JERK_MOST=60
chain.GROUND_JERK=30
chain.LEAD=3
chain.GRAVITY=4
chain.FALL_MOST=75
chain.DAMP=0.995
chain.PUMP=0.6
chain.HANDS_HANG=150
chain.HANDS_STAND=70
chain.DRAG_BASE=6
chain.DRAG_EACH=4
chain.HOIST_LEAST=100
chain.PAY_OUT=2
chain.FAR=3
chain.REHANG_AFTER=10
chain.ROW_KEY="ofLink"chain.BRACE=1
local aJ=rawget(_G,"AIR_STEP_CHECK_LEDGE_GRAB")or 1
local av=rawget(_G,"MARIO_ANIM_HANG_ON_OWL")or rawget(_G,"MARIO_ANIM_HANG_ON_CEILING")
local aj=rawget(_G,"MARIO_ANIM_IDLE_ON_LEDGE")
local aw=rawget(_G,"MARIO_ANIM_SKID_ON_GROUND")or rawget(_G,"MARIO_ANIM_PUSHING")chain.HANG=at_load("allocate_shared_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR)chain.DRAG=at_load("allocate_shared_action",ACT_GROUP_MOVING|ACT_FLAG_MOVING)
local src=nil
local me={hangR=nil,rehangIn=0,zDown=false,sent=nil,quiet=0}chain.view={stretch={},weight=0,hanging=false,dragged=false,braced=false}
function chain.use(source)src=source
end
function chain.release()src=nil
local m=gMarioStates[0]if m~=nil and(OF.act.of(m)==chain.HANG or OF.act.of(m)==chain.DRAG)then
set_mario_action(m,OF.act.of(m)==chain.HANG and ACT_FREEFALL or ACT_IDLE,0)end
me.hangR,me.rehangIn,me.sent=nil,0,nil
chain.view.weight,chain.view.hanging,chain.view.dragged=0,false,false
if gPlayerSyncTable[0]~=nil and gPlayerSyncTable[0][chain.ROW_KEY]~=0 then
OF.util.publish_row(0,"ofLink",0)end
end
function chain.active()return src~=nil end
function chain.length()return(src~=nil and tonumber(src.length))or chain.LENGTH end
function chain.hush(frames)me.quiet=math.max(me.quiet,frames or 0)end
local function O(m)return m~=nil and(m.action&ACT_FLAG_AIR)~=0 end
chain.air=O
local function ak()
local bq=gNetworkPlayers[0]return bq~=nil and bq.globalIndex or 0
end
local function ay(br)if br==nil then return nil end
local li=OF.util.optional("network_local_index_from_global",nil,br)if li==nil or li<0 then return nil end
local np,mine=gNetworkPlayers[li],gNetworkPlayers[0]
local m=gMarioStates[li]if np==nil or not np.connected or m==nil or m.pos==nil or mine==nil then return nil end
if li~=0 and(np.currLevelNum~=mine.currLevelNum or np.currAreaIndex~=mine.currAreaIndex
or np.currAreaSyncValid==false)then
return nil
end
return m,li
end
chain.body=ay
local function G(m)if m==nil or OF.act.of(m)~=chain.HANG then return nil end
return(m.actionArg or 0)-1
end
chain.anchor_of=G
local function aa(m,a4)if m==nil then return false end
if not O(m)then return true end
return OF.act.of(m)==chain.HANG and G(m)~=a4
end
chain.anchored=aa
local function ab(m)if m~=nil and OF.act.of(m)==chain.HANG then return chain.HANDS_HANG end
return chain.HANDS_STAND
end
local function a9(m,bG)
local k=bG==0 and 0 or chain.LEAD
return m.pos.x+m.vel.x*k,m.pos.y+m.vel.y*k,m.pos.z+m.vel.z*k
end
local function ad()if src==nil then return nil end
local bH=ak()for k,c in ipairs(src.chains()or{})do
for i,g in ipairs(c)do
if g==bH then return c,i,k end
end
end
return nil
end
chain.my_chain=ad
local function P(c,i,bI)
local total,aX,aK=0,nil,-1
for _,dir in ipairs({-1,1})do
local from,j=bI,i+dir
local first=nil
while c[j]~=nil do
local m=ay(c[j])if m==nil or G(m)~=from then break end
total=total+1
if first==nil then first=m end
from,j=c[j],j+dir
end
if first~=nil then
local mm=gMarioStates[0]
local d=(first.pos.x-mm.pos.x)^2+(first.pos.z-mm.pos.z)^2
if d>aK then aX,aK=first,d end
end
end
return total,aX
end
chain.weight_on_me=P
local function J(m)if m==nil then return false end
if m.action==ACT_LEDGE_GRAB then return true end
return not O(m)and me.zDown
end
function chain.braced(m)return J(m)end
local function ae(m)
local g=m.marioObj~=nil and m.marioObj.header.gfx or nil
if g~=nil then g.pos.x,g.pos.y,g.pos.z=m.pos.x,m.pos.y,m.pos.z end
end
local function az(dx,dz)return math.floor(math.atan(dx,dz)*32768/math.pi+0.5)%65536 end
local function U(m,bJ,py,bK,r,up,most)
local qx,qy,qz=m.pos.x,m.pos.y+up,m.pos.z
local dx,dy,dz=qx-bJ,qy-py,qz-bK
local d=math.sqrt(dx*dx+dy*dy+dz*dz)if d<=r or d<=0 then return false end
local over=d-r
local take=math.min(over,most or chain.JERK_MOST)
local ux,uy,uz=dx/d,dy/d,dz/d
m.pos.x,m.pos.y,m.pos.z=m.pos.x-ux*take,m.pos.y-uy*take,m.pos.z-uz*take
ae(m)
local out=m.vel.x*ux+m.vel.y*uy+m.vel.z*uz
if out>0 then
m.vel.x,m.vel.y,m.vel.z=m.vel.x-ux*out,m.vel.y-uy*out,m.vel.z-uz*out
end
return true
end
chain.hold_at=U
local function aO(m,bL,bM,r)
local dx,dz=m.pos.x-bL,m.pos.z-bM
local d=math.sqrt(dx*dx+dz*dz)if d<=r or d<=0 then return false end
local take=math.min(d-r,chain.GROUND_JERK)
local ba,bb=dx/d,dz/d
local nx,nz=m.pos.x-ba*take,m.pos.z-bb*take
local fy=OF.util.optional("find_floor_height",nil,nx,m.pos.y+100,nz)if type(fy)~="number"or fy<m.pos.y-100 then return false end
m.pos.x,m.pos.z=nx,nz
ae(m)
local out=m.vel.x*ba+m.vel.z*bb
if out>0 then
m.vel.x,m.vel.z=m.vel.x-ba*out,m.vel.z-bb*out
if m.forwardVel>4 then mario_set_forward_vel(m,m.forwardVel*0.5)end
end
return true
end
local function aL(m,aT,r)me.hangR=r
set_mario_action(m,chain.HANG,aT+1)if CHAR_SOUND_WHOA~=nil then OF.util.optional("play_character_sound",nil,m,CHAR_SOUND_WHOA)end
end
function chain.frame(m)
local v=chain.view
v.weight,v.dragged,v.braced=0,false,false
v.stretch[1],v.stretch[2]=nil,nil
v.hanging=OF.act.of(m)==chain.HANG
if src==nil or not src.live()then
if OF.act.of(m)==chain.HANG then set_mario_action(m,ACT_FREEFALL,0)end
if OF.act.of(m)==chain.DRAG then set_mario_action(m,ACT_IDLE,0)end
return false
end
local c,i=ad()if c==nil then return false end
local gi=ak()
local L=chain.length()m.peakHeight=m.pos.y
if me.rehangIn>0 then me.rehangIn=me.rehangIn-1 end
if me.quiet>0 then me.quiet=me.quiet-1 return false end
local al,aY=P(c,i,gi)v.weight=al
v.braced=J(m)if not O(m)and al>0 and OF.act.of(m)~=chain.DRAG and m.action~=ACT_LEDGE_GRAB
and not(al==1 and v.braced)and chain.DRAG~=nil and aY~=nil then
set_mario_action(m,chain.DRAG,0)return true
end
if m.action==ACT_LEDGE_GRAB and al>=2 then
set_mario_action(m,ACT_FREEFALL,0)return true
end
local moved=false
for bd,j in ipairs({i-1,i+1})do
local n,bN=ay(c[j])if n~=nil then
local ng=c[j]
local px,py,pz=a9(n,bN)
local up=ab(m)
local aP=ab(n)
local dx,dy,dz=m.pos.x-px,m.pos.y+up-(py+aP),m.pos.z-pz
local d=math.sqrt(dx*dx+dy*dy+dz*dz)v.stretch[bd]=d/L
local aU=d>L+chain.SLIP and d<L*chain.FAR
if aU and OF.act.of(m)==chain.HANG then
if G(m)~=ng then
moved=U(m,px,py+aP,pz,L,up)or moved
end
elseif aU and O(m)then
if aa(n,gi)and m.pos.y+up<=py+aP+60 and me.rehangIn<=0
and chain.HANG~=nil and OF.act.of(m)~=chain.DRAG then
aL(m,ng,L)return true
elseif not aa(n,gi)then
moved=U(m,px,py+aP,pz,L+(d-L)*0.5,up)or moved
else
moved=U(m,px,py+aP,pz,L,up)or moved
end
elseif aU and OF.act.of(m)~=chain.DRAG then
local ax=G(n)==gi
if not ax and not O(n)and(py-m.pos.y)>L*0.7 then
set_mario_action(m,ACT_FREEFALL,0)m.vel.y=8
return true
elseif not ax and not O(n)then
moved=aO(m,px,pz,math.sqrt(math.max(0,L*L-dy*dy)))or moved
end
end
end
end
return moved
end
local function am(m)if av~=nil then set_mario_animation(m,av)end
local g=m.marioObj~=nil and m.marioObj.header.gfx or nil
if g~=nil then g.angle.x,g.angle.y,g.angle.z=0,m.faceAngle.y,0 end
end
local function aZ(m)
local bf,bg=m.vel.x,m.vel.z
local hs=math.sqrt(bf*bf+bg*bg)if hs>4 then m.faceAngle.y=az(bf,bg)end
m.forwardVel=math.min(hs,48)me.rehangIn=chain.REHANG_AFTER
me.hangR=nil
set_mario_action(m,ACT_JUMP,0)end
local a_={}
local ai=20
function chain.lip(a,x,z,into)if a==nil or a.pos==nil then return nil end
local dx,dz=x-a.pos.x,z-a.pos.z
local h=math.sqrt(dx*dx+dz*dz)if h<1 then return nil end
local bs,bt=dx/h,dz/h
local a0=a.pos.y
for d=ai,chain.length(),ai do
local bu=OF.util.optional("find_floor_height",nil,a.pos.x+bs*d,a0+60,a.pos.z+bt*d)if type(bu)~="number"or bu<a0-40 then
local out=into or a_
local e=d-ai*0.5
out.x,out.y,out.z,out.d=a.pos.x+bs*e,a0+4,a.pos.z+bt*e,e
out.over=math.sqrt(e*e+chain.HANDS_STAND*chain.HANDS_STAND)return out
end
end
return nil
end
local function aA(m)if m==nil then return false end
m.actionTimer=(m.actionTimer or 0)+1
if m.playerIndex~=0 then
am(m)return false
end
local bO=ak()
local bP=G(m)
local a,bw=ay(bP)if src==nil or not src.live()or a==nil or not aa(a,bO)then
me.hangR=nil
set_mario_action(m,ACT_FREEFALL,0)return false
end
local L=chain.length()if(a.pos.x-m.pos.x)^2+(a.pos.y-m.pos.y)^2+(a.pos.z-m.pos.z)^2>(L*chain.FAR)^2 then
me.hangR=nil
set_mario_action(m,ACT_FREEFALL,0)return false
end
local r=me.hangR or L
r=math.min(L,r+chain.PAY_OUT)me.hangR=r
if(m.controller.buttonPressed&A_BUTTON)~=0 and m.actionTimer>6 then
aZ(m)return false
end
if(m.intendedMag or 0)>2 then
local a1=chain.PUMP*math.min(1,m.intendedMag/32)
local bx=(m.intendedYaw or 0)*math.pi/32768
m.vel.x=m.vel.x+math.sin(bx)*a1
m.vel.z=m.vel.z+math.cos(bx)*a1
end
m.vel.y=math.max(m.vel.y-chain.GRAVITY,-chain.FALL_MOST)m.vel.x,m.vel.y,m.vel.z=m.vel.x*chain.DAMP,m.vel.y*chain.DAMP,m.vel.z*chain.DAMP
local step=perform_air_step(m,aJ)if step==AIR_STEP_LANDED then
me.hangR=nil
set_mario_action(m,ACT_FREEFALL_LAND,0)return false
elseif step==AIR_STEP_GRABBED_LEDGE then
me.hangR=nil
if aj~=nil then set_mario_animation(m,aj)end
set_mario_action(m,ACT_LEDGE_GRAB,0)return false
end
local bh,py,bi=a9(a,bw)py=py+ab(a)
local ao=not O(a)and chain.lip(a,m.pos.x,m.pos.z)or nil
local aM=r
if ao~=nil then
local hx,hz=m.pos.x-a.pos.x,m.pos.z-a.pos.z
local ah=math.sqrt(hx*hx+hz*hz)if m.pos.y+chain.HANDS_HANG<ao.y and ah<ao.d+40 and ah>1 then
local a2=(ao.d+40)/ah
m.pos.x,m.pos.z=a.pos.x+hx*a2,a.pos.z+hz*a2
local aB=-(m.vel.x*hx+m.vel.z*hz)/ah
if aB>0 then
m.vel.x,m.vel.z=m.vel.x+hx/ah*aB,m.vel.z+hz/ah*aB
end
ae(m)end
aM=math.max(chain.HOIST_LEAST*0.5,r-ao.over)bh,py,bi=ao.x,ao.y,ao.z
end
U(m,bh,py,bi,aM,chain.HANDS_HANG)
local dx,dy,dz=m.pos.x-bh,m.pos.y+chain.HANDS_HANG-py,m.pos.z-bi
if dx*dx+dy*dy+dz*dz<(aM*0.55)^2 and ao==nil then
me.hangR=nil
set_mario_action(m,ACT_FREEFALL,0)return false
end
m.faceAngle.y=az(-dx,-dz)m.peakHeight=m.pos.y
am(m)return false
end
chain.act_hang=aA
local function aC(m)if m==nil then return false end
m.actionTimer=(m.actionTimer or 0)+1
if aw~=nil then set_mario_animation(m,aw)end
if m.playerIndex~=0 then return false end
local c,i=ad()if src==nil or not src.live()or c==nil then
set_mario_action(m,ACT_IDLE,0)return false
end
local aD,aE=P(c,i,ak())
local aQ=J(m)if aD==0 or aE==nil or(aD==1 and aQ)then
set_mario_action(m,me.zDown and ACT_CROUCHING or ACT_IDLE,0)return false
end
if(m.controller.buttonPressed&A_BUTTON)~=0 then
set_jumping_action(m,ACT_JUMP,0)return false
end
local speed=chain.DRAG_BASE+chain.DRAG_EACH*(aD-1)if aQ then speed=chain.DRAG_BASE*0.5 end
m.faceAngle.y=az(aE.pos.x-m.pos.x,aE.pos.z-m.pos.z)m.forwardVel=speed
m.vel.x=speed*math.sin(m.faceAngle.y*math.pi/32768)m.vel.z=speed*math.cos(m.faceAngle.y*math.pi/32768)m.vel.y=0
local step=perform_ground_step(m)if step==GROUND_STEP_LEFT_GROUND then
set_mario_action(m,ACT_FREEFALL,0)return false
end
if m.actionTimer%8==1 and m.marioObj~=nil and SOUND_MOVING_TERRAIN_SLIDE~=nil then
OF.util.optional("play_sound",nil,SOUND_MOVING_TERRAIN_SLIDE+(m.terrainSoundAddend or 0),m.marioObj.header.gfx.cameraToObject)end
local g=m.marioObj~=nil and m.marioObj.header.gfx or nil
if g~=nil then g.angle.x,g.angle.y,g.angle.z=0,m.faceAngle.y,0 end
m.peakHeight=m.pos.y
return false
end
chain.act_drag=aC
if chain.HANG~=nil then at_load("hook_mario_action",chain.HANG,{every_frame=aA})end
if chain.DRAG~=nil then at_load("hook_mario_action",chain.DRAG,{every_frame=aC})end
function chain.before(m)if m==nil or m.playerIndex~=0 or m.controller==nil then return end
local c=m.controller
me.zDown=(c.buttonDown&Z_TRIG)~=0
if src==nil or not src.live()then return end
if chain.view.weight>0 and not O(m)then
if OF.util.asks(OF.input,"take")then OF.input.take(m,B_BUTTON)end
end
local ap=0
if J(m)then ap=ap+chain.BRACE end
if ap~=me.sent then
me.sent=ap
OF.util.publish_row(0,"ofLink",ap)end
end
hook_event(HOOK_MARIO_UPDATE,function(m)if src==nil or m==nil or m.playerIndex~=0 then return end
chain.frame(m)end,OF.LOCAL_MARIO)chain.LINKS=14
chain.SAG=0.35
chain.SAG_MOST=220
chain.STEEL={r=200,g=206,b=216}chain.OTHERS_ALPHA=0.5
local PX,PY,PD={},{},{}
local aV={}chain.drawnLinks=0
local function R(axis,bj,a5,bk,bz,by,bA,a6,aF,aq,bl,bn,aR)
local bo=math.sqrt((bz-bj)^2+(by-a5)^2+(bA-bk)^2)
local steps=math.max(3,math.min(chain.LINKS,math.floor(bo/36+0.5)))
local a3=math.min(math.max(0,a6)*chain.SAG,chain.SAG_MOST)if aR~=nil then a3=math.max(0,math.min(a3,(a5+by)*0.5-aR))end
local dx,dy,dz=bz-bj,by-a5,bA-bk
for k=0,steps do
local t=k/steps
local bp=4*t*(1-t)*a3
local x,y,z=bj+dx*t,a5+dy*t-bp,bk+dz*t
PX[k],PY[k]=OF.util.project_seen(nil,x,y,z)if axis~=nil then
PD[k]=(x-axis.ex)*axis.fx+(y-axis.ey)*axis.fy+(z-axis.ez)*axis.fz
else
PD[k]=1000
end
end
local r,g,b=aF.r,aF.g,aF.b
if bn then
local beat=0.5+0.5*math.sin((OF.util.optional("get_global_timer",0)or 0)*0.35)r,g,b=r+(255-r)*0.5*beat,g*(1-0.35*beat),b*(1-0.35*beat)end
local S=chain.STEEL
for k=1,steps do
local a7=math.max(1,((PD[k-1]or 1)+(PD[k]or 1))*0.5)
local w=math.max(3,math.min(10,3600/a7))if bl then w=w*0.9 end
local face=k%2==1
if face then
OF.util.stroke_screen(axis,PD[k-1],PD[k],PX[k-1],PY[k-1],PX[k],PY[k],w+3,r*0.2,g*0.2,b*0.2,230*aq)
OF.util.stroke_screen(axis,PD[k-1],PD[k],PX[k-1],PY[k-1],PX[k],PY[k],w,r,g,b,255*aq)
OF.util.stroke_screen(axis,PD[k-1],PD[k],PX[k-1],PY[k-1],PX[k],PY[k],math.max(1,w*0.3),r*0.35,g*0.35,b*0.35,220*aq)else
OF.util.stroke_screen(axis,PD[k-1],PD[k],PX[k-1],PY[k-1],PX[k],PY[k],math.max(1.5,w*0.45)+2,S.r*0.18,S.g*0.18,S.b*0.18,220*aq)
OF.util.stroke_screen(axis,PD[k-1],PD[k],PX[k-1],PY[k-1],PX[k],PY[k],math.max(1.5,w*0.45),S.r,S.g,S.b,255*aq)end
chain.drawnLinks=chain.drawnLinks+1
end
end
local function N(m)
local g=m.marioObj~=nil and m.marioObj.header.gfx or nil
local p=g~=nil and g.pos or m.pos
return p.x,p.y+ab(m),p.z
end
function chain.draw()chain.drawnLinks=0
if src==nil or(src.drawn~=nil and not src.drawn())then return 0 end
if OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()then return 0 end
if OF.util.asks(OF.replay,"playing")and OF.replay.playing()then return 0 end
local axis=OF.util.asks(OF.together,"rope_axis")and OF.together.rope_axis()or nil
if axis==nil then return 0 end
local L=chain.length()
local _,_,mine=ad()
local a8=ak()for k,c in ipairs(src.chains()or{})do
local aG=c.colour or chain.STEEL
local aN=(mine==nil or k==mine)and 1 or chain.OTHERS_ALPHA
local T,aH=nil,nil
for _,g in ipairs(c)do
local m=ay(g)if m~=nil then
if T~=nil then
local bB,bC,bD=N(T)
local bE,by,bF=N(m)
local d=math.sqrt((bE-bB)^2+(by-bC)^2+(bF-bD)^2)
local aW=k==mine and((g==a8 and G(T)==a8 and not O(m))or(aH==a8 and G(m)==a8 and not O(T)))
local X,ag=nil,nil
if G(m)==aH and not O(T)then X,ag=T,m
elseif G(T)==g and not O(m)then X,ag=m,T end
local aI=X~=nil and chain.lip(X,ag.pos.x,ag.pos.z,aV)or nil
if aI~=nil then
local sx,sy,sz=N(X)
local bQ,hy,bR=N(ag)R(axis,sx,sy,sz,aI.x,aI.y,aI.z,0,aG,aN,true,aW)R(axis,aI.x,aI.y,aI.z,bQ,hy,bR,0,aG,aN,true,aW)else
local aS=nil
if not O(T)and not O(m)then
aS=math.min(T.marioObj.header.gfx.pos.y,m.marioObj.header.gfx.pos.y)+8
end
R(axis,bB,bC,bD,bE,by,bF,L-d,aG,aN,d>=L-4,aW,aS)end
end
T,aH=m,g
end
end
end
return chain.drawnLinks
end
hook_event(HOOK_ON_HUD_RENDER,function()if src==nil then return end
chain.draw()end,{group="FREE",lend="of_chain.lua"})
function chain.ready()return type(chain.frame)=="function"and type(chain.draw)=="function"and chain.HANG~=nil
end
