local br=OF.bind("find_floor_height",-11000)
OF=OF or{}
OF.markers=OF.markers or{}
local markers=OF.markers
local bt=210
local dT=6000
local J=30
local aD={x=0,y=0,z=0}
local world={x=0,y=0,z=0}
function markers.on()return OF.settings==nil or OF.settings.markers~=false
end
function markers.set(value)if OF.settings==nil then return false end
OF.settings.set_markers(value)return true
end
local dC={{key="roles",default=true,name="What each player is in the round, over their head",blurb="the bomb, the ball, the runner - off leaves the".." round's places and arrows alone"},{key="leader",default=true,name="Mark whoever is leading the round",blurb="the one player everybody else has to stop"},{key="sight",default=true,drawn=true,name="Hide marks behind walls",blurb="a mark for somebody out of sight fades away instead of floating".." over the wall they are behind"},{key="radar",default=false,readout=true,name="A minimap of who is near",blurb="your screen only: the floor plan round you and a dot for everybody close by, in the corner".." - not while you play a round (a shooter's round shows it anyway)"},}
local aZ={}for _,dU in ipairs(dC)do aZ[dU.key]=dU end
function markers.looks()
local list={}for index,bM in ipairs(dC)do
list[index]={key=bM.key,name=bM.name,blurb=bM.blurb,default=bM.default,drawn=bM.drawn==true,readout=bM.readout==true}end
return list
end
function markers.look(key)
local da=aZ[key]if da==nil then return false end
if OF.settings==nil or OF.settings.markerLooks==nil then
return da.default
end
local eG=OF.settings.markerLooks[key]if eG==nil then return da.default end
return eG==true
end
function markers.set_look(key,value)if aZ[key]==nil then
return false,"There is no mark setting called that."end
if OF.settings==nil or OF.settings.set_marker_look==nil then
return false,"The settings file is not loaded."end
OF.settings.set_marker_look(key,value==true)return true
end
local function bC(dx,dz,a_,aV,dy)
local vx,vz,rx,rz
local nx,ny,nz=0,1,0
if OF.util~=nil and type(OF.util.view_up)=="function"then nx,ny,nz=OF.util.view_up()end
if ny<0.9999 and gLakituState~=nil and gLakituState.pos~=nil and gLakituState.focus~=nil then
local e9=(gLakituState.focus.x or 0)-(gLakituState.pos.x or 0)
local fa=(gLakituState.focus.y or 0)-(gLakituState.pos.y or 0)
local fc=(gLakituState.focus.z or 0)-(gLakituState.pos.z or 0)
local d=e9*nx+fa*ny+fc*nz
local fx,fy,fz=e9-d*nx,fa-d*ny,fc-d*nz
local fl=math.sqrt(fx*fx+fy*fy+fz*fz)if fl>0.0001 then
fx,fy,fz=fx/fl,fy/fl,fz/fl
local qx,qy,qz=fy*nz-fz*ny,fz*nx-fx*nz,fx*ny-fy*nx
local eH=dy or 0
local dV=dx*fx+eH*fy+dz*fz
local eh=dx*qx+eH*qy+dz*qz
dx,dz=eh,dV
vx,vz,rx,rz=0,1,1,0
end
end
if vx==nil and gLakituState~=nil and gLakituState.pos~=nil
and gLakituState.focus~=nil then
local eU=(gLakituState.focus.x or 0)-(gLakituState.pos.x or 0)
local eV=(gLakituState.focus.z or 0)-(gLakituState.pos.z or 0)
local db=math.sqrt(eU*eU+eV*eV)if db>0.0001 then
vx,vz=eU/db,eV/db
rx,rz=-vz,vx
end
end
if vx==nil then
local b4=0
if gLakituState~=nil and gLakituState.yaw~=nil then
b4=gLakituState.yaw+0x8000
end
vx,vz=sins(b4),coss(b4)rx,rz=-coss(b4),sins(b4)end
local cv=dx*vx+dz*vz
local dc=dx*rx+dz*rz
local length=math.sqrt(dc*dc+cv*cv)if length<=0 then return a_*0.5,aV-J end
local dd,de=dc/length,-cv/length
local cX=a_*0.5-J
local cw=aV*0.5-J
local bD=math.huge
if math.abs(dd)>0.0001 then bD=cX/math.abs(dd)end
if math.abs(de)>0.0001 then
bD=math.min(bD,cw/math.abs(de))end
return a_*0.5+dd*bD,aV*0.5+de*bD
end
local function aA(x,y,ck,R)if y<R*0.5 then
local top=OF.util.counters_bottom(R)
local bN=OF.util.stack_bottom_over(x-J,x+J)if bN~=nil and bN>top then top=bN end
local floor=math.min(top+J*0.5,R*0.5)if top>0 and y<floor then y=floor end
if OF.util.asks(OF.hud,"cluster_clear")then
local under=OF.hud.cluster_clear(x)if under~=nil and y<under then y=math.min(under,R*0.5)end
end
if OF.util.asks(OF.hud,"plate_banner_top")then
local cz=OF.hud.plate_banner_top()if cz~=nil and y<cz+J*0.5 then y=math.min(cz+J*0.5,R*0.5)end
end
end
if x>OF.util.camera_icon_left(ck,R)-J then
local camera=OF.util.camera_icon_top(R)-J*0.5
if y>camera then y=camera end
end
if OF.util.asks(OF.util,"clear_of_boards")then
x,y=OF.util.clear_of_boards(x,y,J)end
return x,y
end
markers.keep_clear=aA
function markers.place(x,y,z)
local az=djui_hud_get_screen_width()
local am=djui_hud_get_screen_height()
local dD,dE,dF=x,z,0
if gLakituState~=nil and gLakituState.pos~=nil then
dD=x-gLakituState.pos.x
dE=z-gLakituState.pos.z
dF=y-gLakituState.pos.y
end
world.x,world.y,world.z=x,y,z
if OF.util.world_screen(world,aD)then
if aD.x>=J and aD.x<=az-J
and aD.y>=J and aD.y<=am-J then
return aD.x,aD.y,false
end
local ei,ej=aA(math.max(J,math.min(az-J,aD.x)),math.max(J,math.min(am-J,aD.y)),az,am)return ei,ej,true
end
local bO,bP=bC(dD,dE,az,am,dF)bO,bP=aA(bO,bP,az,am)return bO,bP,true
end
local cl=90
local cA=160
local bE=0.34
local bF=0.08
local ek=0.02
local bi=6
local a6=260
local b1={team=true,prey=true}
function markers.occluded(kind)if kind==nil then return false end
if not markers.look("sight")then return false end
if OF.util.asks(OF.gamemodes,"marker_occluded")then
local dW=OF.gamemodes.marker_occluded(kind)if dW~=nil then return dW==true end
end
return b1[kind]==true
end
local aq={}
local al={}
local T={}markers.SIGHT_LATCH=2
local av=0
function markers.clear_line(fd,fe,ff,tx,ty,tz)
local dx,dy,dz=tx-fd,ty-fe,tz-ff
if dx*dx+dy*dy+dz*dz<=a6*a6 then
return true,0
end
local eI=OF.util.optional("collision_find_surface_on_ray",nil,fd,fe,ff,dx,dy,dz)if eI==nil then return true,0 end
return eI.surface==nil,1
end
markers.FRONT_PASSES=4
function markers.clear_line_front(sx,sy,sz,fY,fZ,f_)
local bq=0
for _=1,markers.FRONT_PASSES do
local dx,dy,dz=fY-sx,fZ-sy,f_-sz
local eJ=math.sqrt(dx*dx+dy*dy+dz*dz)if eJ<=a6 then return true,bq end
local b5=OF.util.optional("collision_find_surface_on_ray",nil,sx,sy,sz,dx,dy,dz)bq=bq+1
if b5==nil or b5.surface==nil then return true,bq end
local n=b5.surface.normal
local dX=n==nil or(n.x*dx+n.y*dy+n.z*dz)<0
if dX or b5.hitPos==nil then return false,bq end
local k=4/eJ
sx,sy,sz=b5.hitPos.x+dx*k,b5.hitPos.y+dy*k,b5.hitPos.z+dz*k
end
return false,bq
end
local function cY(cB)
local m=gMarioStates[cB]if m==nil or m.pos==nil then return true,0 end
if gLakituState==nil or gLakituState.pos==nil then return true,0 end
local fg,fh,fi=gLakituState.pos.x,gLakituState.pos.y,gLakituState.pos.z
local clear,dG=markers.clear_line(fg,fh,fi,m.pos.x,m.pos.y+cl,m.pos.z)if clear then return true,dG end
local eW,more=markers.clear_line(fg,fh,fi,m.pos.x,m.pos.y+cA,m.pos.z)return eW,dG+more
end
function markers.sight(cC)
local value=aq[cC]if value==nil then return 1 end
return value
end
function markers.forget_sight()aq={}al={}T={}av=0
end
function markers.tick_sight(wanted)wanted=wanted or{}
local live={}for _,index in ipairs(wanted)do live[index]=true end
for index in pairs(aq)do
if not live[index]then aq[index]=nil end
end
for index in pairs(al)do
if not live[index]then al[index]=nil end
end
for index in pairs(T)do
if not live[index]then T[index]=nil end
end
if#wanted>0 then
local was=OF.util.optional("camera_get_checking_surfaces",false)==true
OF.util.optional("camera_set_checking_surfaces",nil,true)
local cD,asked=0,0
while cD<bi and asked<#wanted do
av=av+1
if av>#wanted then av=1 end
local index=wanted[av]
local eX,el=cY(index)if eX then
T[index]=0
al[index]=1
else
T[index]=(T[index]or 0)+1
if T[index]>=markers.SIGHT_LATCH then al[index]=0 end
end
cD=cD+el
asked=asked+1
end
OF.util.optional("camera_set_checking_surfaces",nil,was)end
for _,index in ipairs(wanted)do
local target=al[index]if target==nil then target=1 end
local value=aq[index]if value==nil then value=1 end
if value<target then
value=math.min(target,value+bE)elseif value>target then
value=math.max(target,value-bF)end
aq[index]=value
end
end
local b6={bomb=true,["the hill"]=true,["the line"]=true,["the flag"]=true,leading=true}
local bG=nil
local aE=false
function markers.leader()if OF.gamemodes==nil or OF.gamemodes.is_running==nil then return nil end
if not OF.gamemodes.is_running()then return nil end
local mode=OF.gamemodes.current()if mode~=nil and mode.resultsBy=="survival"then return nil end
if mode~=nil and mode.noNametags then return nil end
if mode~=nil and mode.noLeaderMark then return nil end
local best,who,df=0,nil,false
for _,entry in ipairs(OF.util.connected_players())do
local row=gPlayerSyncTable[entry.localIndex]
local score=OF.util.row_score(row)if score>best then
best,who,df=score,entry.localIndex,false
elseif score==best and score>0 then
df=true
end
end
if best<=0 or df then return nil end
return who
end
function markers.for_player(aQ)if aQ==0 then return nil end
if OF.gamemodes==nil or not OF.gamemodes.is_running()then return nil end
if not markers.look("roles")then return nil end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(aQ)then
return nil
end
if OF.util.asks(OF.gamemodes,"marked_player")then
local kind,r,g,b=OF.gamemodes.marked_player(aQ)if kind~=nil then return kind,r,g,b end
end
if markers.look("leader")then
local dH=bG
if not aE then dH=markers.leader()end
if dH==aQ then
local dg=OF.util.gold()return"leading",dg.r,dg.g,dg.b
end
end
return nil
end
function markers.places()
local list={}if OF.gamemodes==nil or OF.gamemodes.is_running==nil then return list end
if not OF.gamemodes.is_running()then return list end
if OF.util.asks(OF.gamemodes,"marked_place")then
local one=OF.gamemodes.marked_place()if type(one)=="table"and one.x~=nil then table.insert(list,one)end
end
local mode=OF.util.asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
if mode~=nil and type(mode.places)=="function"then
local ok,more=pcall(mode.places)if ok and type(more)=="table"then
for _,dh in ipairs(more)do
if type(dh)=="table"and dh.x~=nil then
table.insert(list,dh)end
end
end
end
return list
end
local a7=16
local G=56
local ab=4
local aL={{-1.0,0,40},{-0.55,150,40},{-0.22,255,255},{0.22,255,255},{0.55,150,40},{1.0,0,40}}markers.RING_SLOTS=a7
markers.RING_SEGMENTS=G
markers.RING_WIDTH=48
markers.RING_LIFT=12
markers.RING_FLOOR_REACH=500
markers.RING_FLOOR_HIGH=1500
markers.RING_FADE_IN=6
markers.RING_FADE_OUT=10
markers.RING_PULSE_PERIOD=90
markers.RING_PULSE_DEPTH=0.3
markers.RING_MOVE=8
markers.RING_RESIZE=0.01
local bj=false
local ai=nil
local ad={}markers.ringSlots=ad
local a0="of_ring_slot_"
local function di(eY)return string.format(a0.."%02.0f_geo",eY)end
function markers.ring_models()if bj then return ai end
bj=true
local found={}for dY=1,a7 do
local geo=di(dY)if not OF.util.optional("mod_file_exists",false,"actors/"..geo..".bin")then return nil end
local id=OF.util.optional("smlua_model_util_get_id",nil,geo)if type(id)~="number"or id==E_MODEL_ERROR_MODEL then return nil end
found[dY]=id
end
ai=found
return ai
end
function markers.forget_rings()for _,s in pairs(ad)do
if markers.slot_alive(s)then s.obj.activeFlags=0 end
end
for k in pairs(ad)do ad[k]=nil end
bj,ai=false,nil
end
local function b2(eZ)if vtx_get_from_name==nil or vtx_get_next_vertex==nil then return nil end
local list={}for c=0,G/ab-1 do
local name=string.format(a0.."%02.0f_vtx_%.0f",eZ,c)
local ok,v,count=pcall(vtx_get_from_name,name)if not ok or v==nil then return nil end
local want=(ab+1)*#aL
count=type(count)=="number"and count or want
for _=1,math.min(count,want)do
if v==nil then return nil end
list[#list+1]=v
v=vtx_get_next_vertex(v)end
end
return list
end
markers.RING_STEP_MOST=40
function markers.ring_heights(raw,dZ)
local n=#raw
if n==0 then return raw end
local most=math.max(markers.RING_STEP_MOST,(dZ or 0)*1.1)
local start,best=1,nil
for k=1,n do
local d=math.abs(raw[k])if best==nil or d<best then start,best=k,d end
end
local out={}out[start]=raw[start]
local dj=raw[start]for step=1,n-1 do
local k=(start-1+step)%n+1
local h=raw[k]if math.abs(h-dj)>most then h=dj end
out[k]=h
dj=h
end
return out
end
local function aO(s,x,y,z,cZ,width)if not OF.util.on_planet()then return false end
local GP,M=OF.gravplanet,OF.gravaxes
local k,eo,ep,uz=GP.planet_of(x,y,z)
local p=GP.planet(k)
local c,gA=p.c,p.r
local f0,f1,f2=GP.ground_point(x,y,z)
local ox,oy,oz=f0+eo*markers.RING_LIFT,f1+ep*markers.RING_LIFT,f2+uz*markers.RING_LIFT
local fj,fk,fm,_,_,_,fo,by,fp=M.quat_axes(GP.chart(eo,ep,uz))
local rows=#aL
local half=width/2
local b7=0
for f3=0,G/ab-1 do
for j=0,ab do
local fq=(f3*ab+j)%G
local dI=fq/G*2*math.pi
local e_,sn=math.cos(dI),math.sin(dI)
local f4,f5,f6=fj*e_+fo*sn,fk*e_+by*sn,fm*e_+fp*sn
for r=1,rows do
local v=s.vtx[b7*rows+r]if v==nil then return false end
local at=math.max(0,cZ+aL[r][1]*half)
local th=at/gA
local dx,dy,dz=M.norm(eo*math.cos(th)+f4*math.sin(th),ep*math.cos(th)+f5*math.sin(th),uz*math.cos(th)+f6*math.sin(th))
local g=gA+GP.relief_h(p,dx,dy,dz)+markers.RING_LIFT
local wx,wy,wz=c[1]+dx*g-ox,c[2]+dy*g-oy,c[3]+dz*g-oz
v.x=wx*fj+wy*fk+wz*fm
v.y=wx*eo+wy*ep+wz*uz
v.z=wx*fo+wy*by+wz*fp
end
b7=b7+1
end
end
s.x,s.y,s.z,s.radius,s.width=x,y,z,cZ,width
s.planet={ox,oy,oz}if s.obj~=nil then GP.stand_on(s.obj,ox,oy,oz,0,0)end
return true
end
markers.slot_place_planet=aO
local function cE(s,x,y,z,a3,width)if s.vtx==nil then s.vtx=b2(s.slot)end
if s.vtx==nil then return false end
if aO(s,x,y,z,a3,width)then return true end
if s.planet~=nil and s.obj~=nil then
s.obj.oFaceAnglePitch,s.obj.oFaceAngleYaw,s.obj.oFaceAngleRoll=0,0,0
end
s.planet=nil
local rows=#aL
local half=width/2
local eq=markers.RING_FLOOR_REACH
local raw={}for eK=0,G-1 do
local dJ=eK/G*2*math.pi
local fs,ft=x+math.cos(dJ)*a3,z+math.sin(dJ)*a3
local aW=OF.util.optional("find_floor_height",nil,fs,y+300,ft)
local dy=0
if type(aW)=="number"and math.abs(aW-y)<=eq then
dy=aW-y
else
aW=OF.util.optional("find_floor_height",nil,fs,y+markers.RING_FLOOR_HIGH,ft)if type(aW)=="number"and math.abs(aW-y)<=markers.RING_FLOOR_HIGH then
dy=aW-y
end
end
raw[eK+1]=dy
end
local dQ=markers.ring_heights(raw,2*math.pi*a3/G)
local b8=0
for c=0,G/ab-1 do
for j=0,ab do
local eM=(c*ab+j)%G
local dK=eM/G*2*math.pi
local f7,f8=math.cos(dK),math.sin(dK)
local dy=dQ[eM+1]+markers.RING_LIFT
for r=1,rows do
local v=s.vtx[b8*rows+r]if v==nil then return false end
local at=a3+aL[r][1]*half
v.x,v.y,v.z=f7*at,dy,f8*at
end
b8=b8+1
end
end
s.x,s.y,s.z,s.radius,s.width=x,y,z,a3,width
return true
end
local function cm(s,r,g,b,a)if gfx_get_from_name==nil or gfx_get_command==nil or gfx_set_command==nil then return end
if s.mat==nil then
local ok,fu=pcall(gfx_get_from_name,string.format(a0.."%02.0f_mat",s.slot))if not ok or fu==nil then return end
s.mat=gfx_get_command(fu,3)end
if s.mat==nil then return end
r,g,b,a=math.floor(r),math.floor(g),math.floor(b),math.floor(a)if s.cr==r and s.cg==g and s.cb==b and s.ca==a then return end
s.cr,s.cg,s.cb,s.ca=r,g,b,a
pcall(gfx_set_command,s.mat,"gsDPSetEnvColor(%i, %i, %i, %i)",r,g,b,a)end
local function bW()
local np=gNetworkPlayers[0]if np==nil then return""end
return tostring(np.currLevelNum)..":"..tostring(np.currAreaIndex)..":"..tostring(np.currActNum)end
local function a8(s)
local o=s.obj
if o==nil or o.activeFlags==nil or o.activeFlags==0 then return false end
if s.room~=bW()then return false end
local eN=o.header~=nil and o.header.gfx or nil
local d_=eN~=nil and eN.sharedChild or nil
local key=d_~=nil and d_._pointer or nil
if s.modelFor==o and s.modelNode==key then return true end
local model=OF.util.optional("obj_get_model_id_extended",nil,o)if model~=nil and ai~=nil and model~=ai[s.slot]then return false end
s.modelFor,s.modelNode=o,key
return true
end
markers.slot_alive=a8
local function cn(s,x,y,z)if a8(s)then return s.obj end
s.vtx,s.mat,s.cr=nil,nil,nil
s.radius=nil
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,ai[s.slot],x,y,z,nil)s.obj=o
s.room=bW()if o==nil then return nil end
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=0,0,0
o.oRoom=-1
if o.header~=nil and o.header.gfx~=nil then o.header.gfx.skipInViewCheck=true end
return o
end
local function c_(s,x,y,z)
local o=s.obj
if o==nil then return end
if s.planet~=nil then x,y,z=s.planet[1],s.planet[2],s.planet[3]end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
if o.header~=nil and o.header.gfx~=nil and o.header.gfx.pos~=nil then
o.header.gfx.pos.x,o.header.gfx.pos.y,o.header.gfx.pos.z=x,y,z
end
end
local function dl(id,x,z,b9,r,g,b,now)if id~=nil then
for _,s in pairs(ad)do
if s.id==id then return s end
end
else
local best,bw=nil,nil
for _,s in pairs(ad)do
if s.id==nil and s.claimed~=now and s.touched~=nil and now-s.touched<=2
and s.wr==r and s.wg==g and s.wb==b and s.radius~=nil
and math.abs(s.radius-b9)<=b9*0.05 then
local away=(s.x-x)^2+(s.z-z)^2
if away<=(math.max(300,b9*0.5))^2 and(bw==nil or away<bw)then
best,bw=s,away
end
end
end
if best~=nil then return best end
end
for dm=1,a7 do
local s=ad[dm]if s==nil then
s={slot=dm,alpha=0}ad[dm]=s
end
if(s.touched==nil or now-s.touched>2)and(s.alpha or 0)<=0 then
s.id=id
s.radius=nil
s.alpha=0
return s
end
end
return nil
end
local ak={}
local X=0
markers.FALLBACK_MOST=32
markers.FALLBACK_STALE=60
local function bg(key,at,bH)
local now=OF.util.asks(OF.hud,"now")and OF.hud.now()or 0
local st=ak[key]if st==nil then
if X>=markers.FALLBACK_MOST then
for k,old in pairs(ak)do
if old.at==nil or now-old.at>markers.FALLBACK_STALE then
ak[k]=nil
X=X-1
end
end
end
st={clear={true,true,true,true,true},turn=0,value=1,at=nil}ak[key]=st
X=X+1
end
if st.at~=now and gLakituState~=nil and gLakituState.pos~=nil then
st.at=now
st.turn=st.turn%5+1
local px,pz=at.x,at.z
if st.turn==2 then px=px+bH elseif st.turn==3 then px=px-bH
elseif st.turn==4 then pz=pz+bH elseif st.turn==5 then pz=pz-bH end
local was=OF.util.optional("camera_get_checking_surfaces",false)==true
OF.util.optional("camera_set_checking_surfaces",nil,true)
local clear=markers.clear_line(gLakituState.pos.x,gLakituState.pos.y,gLakituState.pos.z,px,at.y+30,pz)
OF.util.optional("camera_set_checking_surfaces",nil,was)st.clear[st.turn]=clear
local any=false
for i=1,5 do if st.clear[i]then any=true end end
local target=any and 1 or 0
if st.value<target then st.value=math.min(1,st.value+1/markers.RING_FADE_IN)elseif st.value>target then st.value=math.max(0,st.value-1/markers.RING_FADE_OUT)end
end
return st.value
end
markers.fallback_seen=bg
function markers.forget_fallback_sight()ak,X={},0 end
function markers.target_tone(cF)if cF==nil or cF=="gold"or cF=="accent"then return"target"end
return cF
end
local function dn(bk)if type(bk)=="table"and bk.r~=nil then return bk.r,bk.g,bk.b end
bk=markers.target_tone(bk)if OF.util.asks(OF.hud,"colour")then return OF.hud.colour(bk or"target")end
return 255,210,60
end
markers.COUNT_LIFT=140
markers.COUNT_PIP=10
local aw={}
local a1,aR={x=0,y=0,z=0},{x=0,y=0,z=0}
function markers.ring_count(key,bI,d0,count,bx)
local eO=OF.hud
if eO==nil or type(count)~="table"or count[2]==nil or count[2]<1 then return 0 end
local me=gMarioStates[0]if me~=nil and me.pos~=nil then
local across=OF.util.place_gap(me.pos.x,me.pos.y,me.pos.z,bI.x,bI.y or 0,bI.z)if across<=d0 then return 0 end
end
local id="count:"..tostring(key)if type(bx)=="table"and bx.r~=nil then bx={bx.r,bx.g,bx.b}end
if#aw>32 then aw={}end
local f9,ga,gb=OF.util.lift_point(bI.x,bI.y or 0,bI.z,60)aw[#aw+1]={id=id,x=f9,y=ga,z=gb}
local d1=markers.point_sight(id)if d1<=0.05 then return 0 end
aR.x,aR.y,aR.z=OF.util.lift_point(bI.x,bI.y or 0,bI.z,markers.COUNT_LIFT)if not OF.util.world_screen(aR,a1)then return 0 end
local word=tostring(count[1]or 0).."/"..tostring(count[2])eO.text_centred(word,a1.x,a1.y,"heading",bx,255*d1)return 1
end
function markers.take_count_wants()
local list=aw
aw={}return list
end
function markers.ring(id,cq,c0,d2,cG)
local drawn=markers.ring_body(id,cq,c0,d2,cG)if cG~=nil and cG.count~=nil and type(cq)=="table"and cq.x~=nil then
local key=id or string.format("%.0f:%.0f",math.floor(cq.x/100),math.floor(cq.z/100))markers.ring_count(key,cq,c0,cG.count,d2)end
return drawn
end
function markers.ring_body(id,aI,aF,e0,bz)if type(aI)~="table"or aI.x==nil then return 0 end
if type(aF)~="number"or aF<=0 then return 0 end
bz=bz or{}
local r,g,b=dn(e0)
local a=bz.alpha or 200
local now=OF.util.asks(OF.hud,"now")and OF.hud.now()or 0
local y=aI.y or 0
if markers.ring_models()~=nil and OF.slots~=nil then
local s=dl(id,aI.x,aI.z,aF,r,g,b,now)if s~=nil and cn(s,aI.x,y,aI.z)~=nil then
local width=bz.width or markers.RING_WIDTH
if s.radius==nil or math.abs(s.radius-aF)>aF*markers.RING_RESIZE
or s.width~=width
or(s.x-aI.x)^2+(s.y-y)^2+(s.z-aI.z)^2>markers.RING_MOVE^2 then
cE(s,aI.x,y,aI.z,aF,width)c_(s,aI.x,y,aI.z)end
s.touched,s.claimed=now,now
s.wr,s.wg,s.wb,s.wa=r,g,b,a
s.contested=bz.contested==true
return s.alpha>0 and G or 1
end
end
local key=id or string.format("%.0f:%.0f:%.0f",math.floor(aI.x/100),math.floor(aI.z/100),math.floor(aF))
local d3=bg(key,aI,aF)if d3<=0.02 then return 0 end
return OF.util.world_ring({x=aI.x,y=y,z=aI.z},aF,bz.segments or 40,bz.size or 4,r,g,b,a*d3,"edge")or 0
end
OF.util=OF.util or{}
OF.util.ring_route=function(...)return markers.ring(...)end
function markers.tick_rings()
local now=OF.util.asks(OF.hud,"now")and OF.hud.now()or 0
for _,s in pairs(ad)do
local want=0
if s.touched~=nil and now-s.touched<=1 then want=1 end
if want>s.alpha then
s.alpha=math.min(want,s.alpha+1/markers.RING_FADE_IN)elseif want<s.alpha then
s.alpha=math.max(want,s.alpha-1/markers.RING_FADE_OUT)end
local o=s.obj
if o~=nil and not a8(s)then
s.obj,s.vtx,s.mat,s.cr,s.radius=nil,nil,nil,nil,nil
o=nil
end
if o~=nil then
local k=s.alpha
if s.contested and want>0 then
local d4=0.5+0.5*math.sin(now*2*math.pi/markers.RING_PULSE_PERIOD)k=k*(1-markers.RING_PULSE_DEPTH*d4)end
cm(s,s.wr or 255,s.wg or 255,s.wb or 255,(s.wa or 200)*k)
local flags=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node~=nil
and o.header.gfx.node.flags or nil
local hidden=GRAPH_RENDER_INVISIBLE or 16
if flags~=nil then
if s.alpha<=0 then
o.header.gfx.node.flags=flags|hidden
elseif flags&hidden~=0 then
o.header.gfx.node.flags=flags&~hidden
end
end
end
if s.alpha<=0 and(s.touched==nil or now-s.touched>2)then s.id=nil end
end
end
function markers.place_ring(ca,cb,a2)if type(ca)~="table"or ca.x==nil then return 0 end
if type(cb)~="number"or cb<=0 then return 0 end
a2=a2 or{}
local id=ca.id~=nil and("place:"..tostring(ca.id))or nil
local count=nil
if type(a2.label)=="string"then
local have,of=string.match(a2.label,"^(%d+)/(%d+)$")if have~=nil then count={tonumber(have),tonumber(of)}end
end
return markers.ring(id,ca,cb,{r=a2.r or 255,g=a2.g or 255,b=a2.b or 255},{alpha=a2.alpha or 200,segments=a2.segments,size=a2.size or 3,count=count})end
markers.NEAR_IN=2500
markers.NEAR_OUT=2800
markers.COMPASS_FLOOR=600
markers.EDGE_CAP=4
markers.ON_CAP=6
markers.MERGE_PX=44
markers.LABEL_FRAMES=90
markers.MOVED=600
markers.OCCLUDED_SHARE=0.6
markers.FADE_IN=6
markers.FADE_OUT=10
markers.CROSSFADE=6
markers.PLAYER_LIFT=bt
markers.PLACE_LIFT=160
markers.CUE_PULSES=40
markers.HIDE_MODES={hideseek=true,sardines=true,prophunt=true}
function markers.players_marked(mode)if mode==nil and OF.util.asks(OF.gamemodes,"current")then
mode=OF.gamemodes.current()end
if mode==nil then return true end
if type(mode.marking)=="table"and mode.marking.players~=nil then
return mode.marking.players~=false
end
return not markers.HIDE_MODES[mode.key]end
local function cr(bQ,r,g,b)if r~=nil then return{r,g,b}end
if type(bQ)=="table"and bQ.r~=nil then return{bQ.r,bQ.g,bQ.b}end
return bQ or"target"end
local function bR(list)for at,a9 in ipairs(markers.places())do
local label=a9.label or"the hill"
local follow=a9.follow==true or b6[label]==true
list[#list+1]={id="place:"..tostring(a9.id or label)..":"..at,pos=a9,label=label,lift=bt,tone=cr(nil,a9.r,a9.g,a9.b),priority=90,compass=follow and"offscreen"or"never",ring=type(a9.ring)=="number"and{radius=a9.ring}or nil,occlude=true,}end
bG=markers.leader()aE=true
for _,entry in ipairs(OF.util.connected_players())do
local index=entry.localIndex
local kind,r,g,b=markers.for_player(index)if kind~=nil and kind~="team"and kind~="prey"and kind~="leading"then
list[#list+1]={id="player:"..kind..":"..index,player=index,label=kind,tone=cr(nil,r,g,b),priority=kind=="leading"and 60 or 70,compass=b6[kind]and"offscreen"or"never",occlude=markers.occluded(kind),legacyKind=kind,}end
end
aE=false
return list
end
function markers.targets(d5,own,c1)
local list={}if OF.gamemodes==nil or not OF.gamemodes.is_running()then return list end
local mode=OF.gamemodes.current()if c1==true then
elseif mode~=nil and type(mode.targets)=="function"then
local ok,d6=pcall(mode.targets,d5 or 0)if ok and type(d6)=="table"then
for _,t in ipairs(d6)do
if type(t)=="table"and t.id~=nil and(t.pos~=nil or t.player~=nil)then
list[#list+1]=t
end
end
end
else
bR(list)end
if own~=true and OF.quickchat~=nil and type(OF.quickchat.ping_targets)=="function"then
OF.quickchat.ping_targets(list)end
return list
end
local bl={}markers.tstate=bl
markers.lastPass={}
function markers.forget_pass()for k in pairs(bl)do bl[k]=nil end
if next(markers.lastPass)~=nil then markers.lastPass={}end
if markers.forget_points~=nil then markers.forget_points()end
end
local aj,ae,O={},{},{}
local aS=0
function markers.point_sight(id)
local v=aj[id]if v==nil then return 1 end
return v
end
local c2={}
function markers.tick_points(wanted,budget)
local live=c2
for _,w in ipairs(wanted)do live[w.id]=true end
for id in pairs(aj)do if not live[id]then aj[id]=nil end end
for id in pairs(ae)do if not live[id]then ae[id]=nil end end
for id in pairs(O)do if not live[id]then O[id]=nil end end
for id in pairs(live)do live[id]=nil end
if#wanted>0 and budget>0 and gLakituState~=nil and gLakituState.pos~=nil then
local was=OF.util.optional("camera_get_checking_surfaces",false)==true
OF.util.optional("camera_set_checking_surfaces",nil,true)
local cH,asked=0,0
while cH<budget and asked<#wanted do
aS=aS%#wanted+1
local w=wanted[aS]
local clear,er=markers.clear_line(gLakituState.pos.x,gLakituState.pos.y,gLakituState.pos.z,w.x,w.y,w.z)if clear then
O[w.id]=0
ae[w.id]=1
else
O[w.id]=(O[w.id]or 0)+1
if O[w.id]>=markers.SIGHT_LATCH then ae[w.id]=0 end
end
cH,asked=cH+math.max(er,1),asked+1
end
OF.util.optional("camera_set_checking_surfaces",nil,was)end
for _,w in ipairs(wanted)do
local target=ae[w.id]or 1
local value=aj[w.id]or 1
if value<target then value=math.min(target,value+bE)elseif value>target then value=math.max(target,value-bF)end
aj[w.id]=value
end
end
function markers.forget_points()for id in pairs(aj)do aj[id]=nil end
for id in pairs(ae)do ae[id]=nil end
for id in pairs(O)do O[id]=nil end
aS=0
end
local aM={}
function markers.want_sight(cI)aM[cI]=OF.util.asks(OF.hud,"now")and OF.hud.now()or 0
end
local function c3(index)return OF.groups.beside(index)end
local function dp(value,target,up,e1)if value<target then return math.min(target,value+up)end
if value>target then return math.max(target,value-e1)end
return value
end
local bJ={}
local function cs(t,c4)if t.player~=nil then
if not c4 then return nil end
local index=t.player
if index==0 then return nil end
local m=gMarioStates[index]if m==nil or m.pos==nil or not c3(index)then return nil end
if markers.hidden(index)then return nil end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(index)then
return nil
end
return m.pos.x,m.pos.y,m.pos.z,t.lift or markers.PLAYER_LIFT
end
local p=t.pos
if type(p)~="table"or p.x==nil then return nil end
return p.x,p.y or 0,p.z,t.lift or markers.PLACE_LIFT
end
markers.resolve=cs
function markers.BY_PRIORITY(a,b)if a.priority~=b.priority then return a.priority>b.priority end
if a.dist~=b.dist then return a.dist<b.dist end
return a.id<b.id
end
local cc,dq,c5,co,cJ={},{},{},{},{}
local bS,bX={},{}
local ba,aB,aG,aX,aH,bb={},{},{},{},{},{}
local bY,aY={{},{}},1
local cK={{},{}}
local function cut(list,n)for k=#list,n+1,-1 do list[k]=nil end
end
markers._passTables={rows=cc,rowPool=bS,drawn=bY}
function markers.render_targets(c6)
local bu=OF.hud
local me=gMarioStates[0]if bu==nil or me==nil or me.pos==nil then return{}end
local now=bu.now()
local mode=OF.gamemodes.current()
local c7=markers.players_marked(mode)
local list=markers.targets(0,nil,c6)
local sw,gC=bu.screen()aY=3-aY
local drawn,bZ=bY[aY],cK[aY]cut(drawn,0)
local d7=false
local rows=cc
cut(rows,0)for _,t in ipairs(list)do
local x,y,z,d8=cs(t,c7)if x~=nil then
local id=tostring(t.id)
local a4=bl[id]
local dx,dy,dz=x-me.pos.x,y-me.pos.y,z-me.pos.z
local cd=math.sqrt(dx*dx+dy*dy+dz*dz)if a4==nil or now-(a4.seen or-100)>2 then
a4={born=now,labelAt=now,alpha=0,form=nil,near=cd<markers.NEAR_IN,label=t.label,x=x,y=y,z=z,fresh=true}bl[id]=a4
else
a4.fresh=false
local jx,jz=x-a4.x,z-a4.z
if t.label~=a4.label or(t.player==nil and jx*jx+jz*jz>markers.MOVED^2)then
a4.labelAt=now
a4.moved=true
end
end
a4.seen,a4.label,a4.x,a4.y,a4.z=now,t.label,x,y,z
if a4.near then a4.near=cd<=markers.NEAR_OUT else a4.near=cd<markers.NEAR_IN end
bJ.x,bJ.y,bJ.z=x,y,z
ba.lift,ba.id=d8,"t:"..id
local where,gc,py,es=bu.marker_locate(bJ,ba)
local cL
local ct=t.compass or"offscreen"
local floor=markers.COMPASS_FLOOR
if t.ring~=nil and t.ring.radius~=nil then floor=math.max(floor,t.ring.radius)end
if where=="edge"then
if ct=="always"or(ct=="offscreen"and cd>floor)then cL="edge"end
elseif where=="on"then
if a4.near and t.overhead~=true then
if t.ring~=nil then cL="ring"end
else
cL="far"end
end
local n=#rows+1
local row=bS[n]if row==nil then row={};bS[n]=row end
row.t,row.id,row.st,row.form,row.dist,row.x,row.y,row.z=t,id,a4,cL,cd,x,y,z
row.lift,row.px,row.py,row.angle=d8,gc,py,es
row.priority=tonumber(t.priority)or 50
rows[n]=row
end
end
if#rows>1 then table.sort(rows,markers.BY_PRIORITY)end
local cM,d9,kept=0,0,dq
cut(kept,0)for _,row in ipairs(rows)do
if row.form=="edge"then
local c8=false
for _,k in ipairs(kept)do
if math.abs(k.px-row.px)<markers.MERGE_PX and math.abs(k.py-row.py)<markers.MERGE_PX then
c8=true
end
end
if c8 or cM>=markers.EDGE_CAP then
row.form=nil
else
cM=cM+1
kept[#kept+1]=row
end
elseif row.form=="far"then
if d9>=markers.ON_CAP then row.form=nil else d9=d9+1 end
end
end
local cN=markers.look("sight")
local N,ah=co,cJ
cut(N,0)cut(ah,0)for _,row in ipairs(rows)do
if cN and row.form=="far"and row.t.occlude~=false then
if row.t.player~=nil then
N[#N+1]=row.t.player
else
local n=#ah+1
local w=bX[n]if w==nil then w={};bX[n]=w end
w.id,w.x,w.y,w.z=row.id,row.x,row.y+60,row.z
ah[n]=w
end
end
end
for index,at in pairs(aM)do
if cN and now-at<=2 then
local eP=false
for _,w in ipairs(N)do if w==index then eP=true end end
if not eP then N[#N+1]=index end
else
aM[index]=nil
end
end
for _,w in ipairs(markers.take_count_wants())do ah[#ah+1]=w end
markers.tick_sight(N)markers.tick_points(ah,math.max(1,bi-#N))
local avoid=c5
cut(avoid,0)for _,row in ipairs(rows)do
local U,t=row.st,row.t
if row.form~=U.form then
if U.form~=nil and U.alpha>0 then
U.fading={form=U.form,alpha=U.alpha,px=U.px,py=U.py,angle=U.rimAngle}end
U.form=row.form
U.alpha=0
end
U.px,U.py,U.rimAngle=row.px,row.py,row.angle
local target=row.form~=nil and 1 or 0
U.alpha=dp(U.alpha,target,1/markers.FADE_IN,1/markers.FADE_OUT)if(U.fresh or U.moved)and row.priority>=80 and U.cuedAt~=U.labelAt then
U.cuedAt=U.labelAt
U.pulseUntil=now+markers.CUE_PULSES
if not d7 and type(bu.cue)=="function"then
bu.cue("objective")d7=true
end
end
U.moved=false
if t.urgent and not U.urgent and type(bu.cue)=="function"then bu.cue("alarm")end
U.urgent=t.urgent==true
local dr=markers.target_tone(t.tone)
local label=nil
if now-(U.labelAt or now)<markers.LABEL_FRAMES then label=t.label end
local dL=U.urgent or(U.pulseUntil~=nil and now<U.pulseUntil)if U.fading~=nil then
U.fading.alpha=U.fading.alpha-1/markers.CROSSFADE
if U.fading.alpha<=0 or U.fading.form=="ring"then U.fading=nil end
end
if U.fading~=nil and(U.fading.form=="edge"or U.fading.form=="far")then
aH[1],aH[2]=U.fading.form=="edge"and"edge"or"on",U.fading.px
aH[3],aH[4]=U.fading.py,U.fading.angle
aX.lift,aX.alpha,aX.icon,aX.placed=row.lift,255*U.fading.alpha,t.icon,aH
bu.marker(row,nil,dr,nil,aX)end
local a=U.alpha
if cN and row.form=="far"and t.occlude~=false then
local e2=t.player~=nil and markers.sight(t.player)or markers.point_sight(row.id)a=a*(markers.OCCLUDED_SHARE+(1-markers.OCCLUDED_SHARE)*e2)end
if row.form=="edge"or row.form=="far"then
if a>0.01 then
aG[1],aG[2]=row.form=="edge"and"edge"or"on",row.px
aG[3],aG[4]=row.py,row.angle
aB.lift,aB.alpha,aB.pulse,aB.avoid=row.lift,255*a,dL,avoid
aB.icon=type(t.icon)=="table"and t.icon or nil
aB.placed=aG
bu.marker(row,nil,dr,label,aB)end
end
if t.ring~=nil and t.ring.radius~=nil and U.near then
bb.alpha,bb.width,bb.contested=t.ring.alpha or 200,t.ring.width,t.contested
markers.ring("target:"..row.id,row,t.ring.radius,dr,bb)end
local n=#drawn+1
local d=bZ[n]if d==nil then d={};bZ[n]=d end
d.id,d.form,d.alpha,d.x,d.y,d.label,d.pulse=row.id,row.form,a,row.px,row.py,label,dL
drawn[n]=d
end
markers.lastPass=drawn
return drawn
end
local bA=nil
function markers.set_hide_veto(fn)bA=fn
end
function markers.hidden(bK)if OF.groups.hides_body(bK)then
return true
end
if bA==nil then return false end
local ok,hidden=pcall(bA,bK)return ok and hidden==true
end
function markers.pings_out()
local gB=OF.quickchat~=nil and OF.quickchat.pingState or nil
return gB~=nil and(tonumber(gB.count)or 0)>0
end
local function c9()
local b_=not markers.on()if(b_ and not markers.pings_out())or OF.gamemodes==nil or OF.gamemodes.is_running==nil
or not OF.gamemodes.is_running()then
markers.forget_pass()return
end
local me=gMarioStates[0]if me==nil then markers.forget_pass()return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)if OF.util.menu_has_screen()then markers.forget_pass()return end
if OF.util.asks(OF.hud,"card_up")and OF.hud.card_up()then
markers.forget_pass()return
end
if OF.util.asks(OF.arms,"picking")and OF.arms.picking()then
markers.forget_pass()return
end
if OF.groups.outside_round()then
markers.forget_pass()return
end
markers.render_targets(b_)end
markers.render=c9
local textures={}
local function texture(name)if textures[name]~=nil then return textures[name]end
if get_texture_info==nil then return nil end
local ok,dt=pcall(get_texture_info,name)if not ok or dt==nil then
textures[name]=false
return nil
end
textures[name]=dt
return dt
end
local cO=0x100
local ea=8
function markers.wedges(cP)
local m=gMarioStates[cP]if m==nil or m.health==nil then return nil end
if m.health<=0 then return 0 end
return math.min(math.floor(m.health/cO),ea)end
local bs={"coin_seg3_texture_03005780","coin_seg3_texture_03005F80","coin_seg3_texture_03006780","coin_seg3_texture_03006F80",}
local dR="texture_hud_char_S"
function markers.radar_frame(et)return(math.floor((et or 0)/4)%4)+1
end
function markers.radar_wanted()if OF.rules==nil or OF.rules.value==nil then return false end
return OF.rules.value("redradar")==1
end
function markers.secret_radar_wanted()if OF.rules==nil or OF.rules.value==nil then return false end
return OF.rules.value("secretradar")==1
end
function markers.area_count(cp,field)
local m=gMarioStates[0]
local area=m~=nil and m.area or nil
local total=area~=nil and area[field]or nil
if type(total)~="number"or total<=0 then return nil end
if count_objects_with_behavior==nil or get_behavior_from_id==nil then return nil end
local ok,left=pcall(count_objects_with_behavior,get_behavior_from_id(cp))if not ok or type(left)~="number"or left<0 then return nil end
local taken=math.max(0,math.min(total,total-left))return taken,total
end
function markers.red_coin_count()return markers.area_count(id_bhvRedCoin,"numRedCoins")end
function markers.secret_count()return markers.area_count(id_bhvHiddenStarTrigger,"numSecrets")end
function markers.trackers()
local list={}if markers.radar_wanted()then
local taken,total=markers.red_coin_count()if total~=nil then list[#list+1]={kind="coin",taken=taken,total=total}end
end
if markers.secret_radar_wanted()then
local taken,total=markers.secret_count()if total~=nil then list[#list+1]={kind="secret",taken=taken,total=total}end
end
return list
end
markers.TRACKER_MARKS={coin={behaviour=id_bhvRedCoin,label="Red coin",tone="bad"},secret={behaviour=id_bhvHiddenStarTrigger,label="Secret",tone="info"},}
function markers.tracker_target(kind)
local mark=markers.TRACKER_MARKS[kind]
local me=gMarioStates[0]if mark==nil or mark.behaviour==nil or me==nil or me.marioObj==nil then return nil end
if obj_get_nearest_object_with_behavior_id==nil then return nil end
local ok,o=pcall(obj_get_nearest_object_with_behavior_id,me.marioObj,mark.behaviour)if not ok or o==nil or type(o.oPosX)~="number"or type(o.oPosZ)~="number"then return nil end
return o
end
local aK={}
local function bd(list)
local H=OF.hud
if H==nil or type(H.marker)~="function"then return end
local avoid={}for _,t in ipairs(list)do
if t.taken<t.total then
local o=markers.tracker_target(t.kind)
local mark=markers.TRACKER_MARKS[t.kind]if o~=nil then
aK.x,aK.y,aK.z=o.oPosX,o.oPosY or 0,o.oPosZ
H.marker(aK,nil,mark.tone,mark.label,{lift=60,avoid=avoid})end
end
end
end
markers.TRACKER_CHIP=26
markers.TRACKER_GAP=6
function markers.tracker_place(count,width)
local H=OF.hud
local gD,sh=H.screen()
local x=H.MARGIN
local y=math.max(H.MARGIN,OF.util.counters_bottom(sh)+10)
local h=count*(markers.TRACKER_CHIP+markers.TRACKER_GAP)if OF.util.asks(OF.gamemodes,"is_open")and OF.gamemodes.is_open()and type(H.round_zones)=="function"then
for _,z in ipairs(H.round_zones())do
if x<z.x+z.w and x+(width or 160)>z.x and y<z.y+z.h and y+h>z.y then
y=z.y+z.h+6
end
end
end
return x,y
end
local function bL()if OF.util.menu_has_screen()then return end
if OF.util.game_hud_hidden()then return end
local list=markers.trackers()if#list==0 then return end
local H=OF.hud
if H==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)bd(list)djui_hud_set_resolution(RESOLUTION_DJUI)
local size=markers.TRACKER_CHIP
local aN=size-10
local ce,cf={},0
for i,t in ipairs(list)do
t.text=tostring(t.taken).." / "..tostring(t.total)ce[i]=8+aN+8+H.ink_width(t.text,"body")+10
cf=math.max(cf,ce[i])end
local x,y=markers.tracker_place(#list,cf)for i,t in ipairs(list)do
local e3=y+size/2
H.plate(x,y,ce[i],size,{alpha=1,lit=true})if t.kind=="coin"then
local cQ=texture(bs[markers.radar_frame(get_global_timer())])if cQ~=nil then
djui_hud_set_color(255,40,40,255)djui_hud_render_texture(cQ,x+8,e3-aN/2,aN/(cQ.width or aN),aN/(cQ.height or aN))end
else
local cR=texture(dR)if cR~=nil then
djui_hud_set_color(255,255,255,255)djui_hud_render_texture(cR,x+8,e3-aN/2,aN/(cR.width or aN),aN/(cR.height or aN))end
end
local done=t.taken>=t.total
H.text_mid(t.text,x+8+aN+8,e3,"body",done and"good"or"ink",255,"left")y=y+size+markers.TRACKER_GAP
end
djui_hud_set_resolution(RESOLUTION_DJUI)end
local ax=150
local ag=40
local bn=16
local ao=6
function markers.radar_shown()if OF.spectate~=nil and type(OF.spectate.is_active)=="function"and OF.spectate.is_active()then
return false
end
if not markers.map_fixed()and(not markers.on()or not markers.look("radar"))then return false end
if OF.util.menu_has_screen()then return false end
if OF.util.asks(OF.arms,"picking")and OF.arms.picking()then return false end
if markers.map_fixed()then
if OF.util.asks(OF.camera,"is_photographing")and OF.camera.is_photographing(0)then return false end
return gMarioStates[0]~=nil and gMarioStates[0].pos~=nil
end
if not OF.groups.free_here()then
return false
end
if OF.util.asks(OF.camera,"is_photographing")and OF.camera.is_photographing(0)then
return false
end
return gMarioStates[0]~=nil and gMarioStates[0].pos~=nil
end
function markers.radar_dots(aJ)
local du={}
local bT=aJ~=nil and aJ.li or 0
local me=gMarioStates[0]
local fv=gNetworkPlayers[0]if me==nil or me.pos==nil or fv==nil then return du end
local fw,fB=me.pos.x,me.pos.z
local scale,half=ag,ax/2-ao
local eu,ev=0,1
if aJ~=nil then
fw,fB,eu,ev=aJ.x,aJ.z,aJ.vx,aJ.vz
scale,half=aJ.scale or ag,aJ.half or half
else
local fC,gd=markers.lens_forward()if fC~=nil then eu,ev=fC,gd end
end
local ge,gf=-ev,eu
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local gg=entry.np
local m=gMarioStates[i]
local cS
if aJ==nil then
cS=markers.map_dot_shown(i)else
cS=((i==bT and aJ.selfDot)or markers.watch_dot_shown(bT,i))and(aJ.shows==nil or aJ.shows(i)==true)end
if i~=0 and gg~=nil and m~=nil and m.pos~=nil
and OF.groups.beside(i)and not markers.hidden(i)and cS then
local dM=markers.map_enemy(i,bT)
local fD,fE,eQ=m.pos.x,m.pos.z,nil
if dM then
local at=OF.arms~=nil and OF.arms.lastShotPos~=nil and OF.arms.lastShotPos[i]or nil
if at~=nil then fD,fE=at.x,at.z end
local eb=OF.arms~=nil and OF.arms.lastShotAt~=nil and OF.arms.lastShotAt[i]or nil
if eb~=nil then eQ=(OF.util.optional("clock_elapsed_f64",0)or 0)-eb end
end
local dx,dz=fD-fw,fE-fB
local dN=(dx*eu+dz*ev)/scale
local ec=(dx*ge+dz*gf)/scale
if math.abs(dN)<=half and math.abs(ec)<=half then
table.insert(du,{localIndex=i,x=-ec*markers.map_flip(),y=-dN,enemy=dM,age=eQ})end
end
end
return du
end
function markers.radar_colour(aT)
local own=markers.round_map("map_colour")if own~=nil then
local ok,r,g,b=pcall(own,aT)if ok and r~=nil then return r,g,b end
end
if OF.util.asks(OF.teams,"of")and OF.util.asks(OF.teams,"color_of")and OF.teams.of(aT)~=OF.teams.NONE then
return OF.teams.color_of(aT)end
return OF.util.player_color(aT)end
markers.MAP={CELL=160,COARSE=1024,SPAN=16384,PER_FRAME=400,ABOVE=420,RESTOREY=600,STEP=140,SHOT_SECONDS=2,FIXED={shooter=true,oitc=true,gungame=true,infected=true,rocketarena=true,laststanding=true,snd=true,horde=true,domination=true,ctf=true,oneflag=true},RACE={skytumble=true,patchwork=true}}
local MAP=markers.MAP
local map={key=nil}markers.map_state=map
function markers.map_fixed(who)
local fF=OF.gamemodes
if fF==nil or type(fF.is_running)~="function"or not fF.is_running()then return false end
local mode=type(fF.current)=="function"and fF.current()or nil
if mode==nil or not(MAP.FIXED[mode.key or""]or MAP.RACE[mode.key or""])then return false end
return OF.util.can_play(who or 0)==true
end
function markers.map_race()
local fG=OF.gamemodes
if fG==nil or type(fG.is_running)~="function"or not fG.is_running()then return false end
local mode=type(fG.current)=="function"and fG.current()or nil
return mode~=nil and MAP.RACE[mode.key or""]==true
end
function markers.map_enemy(gh,who)who=who or 0
if not markers.map_fixed(who)or markers.map_race()then return false end
local fH=OF.teams
if fH~=nil and type(fH.of)=="function"then
local mine=fH.of(who)if mine~=nil and mine~=fH.NONE and fH.of(gh)==mine then return false end
end
return true
end
function markers.map_dot_shown(fI,who)if not markers.map_enemy(fI,who)then return true end
local at=OF.arms~=nil and OF.arms.lastShotAt~=nil and OF.arms.lastShotAt[fI]or nil
if at==nil then return false end
local now=OF.util.optional("clock_elapsed_f64",0)or 0
return now-at<=MAP.SHOT_SECONDS
end
function markers.watch_dot_shown(who,li)if li==nil or li==who then return false end
local fJ=OF.gamemodes
if fJ==nil or type(fJ.is_running)~="function"or not fJ.is_running()then return true end
if who==nil then return false end
local Sp=OF.spectate
if Sp~=nil and type(Sp.is_spectating)=="function"and Sp.is_spectating(li)then return false end
if type(fJ.is_out)=="function"and fJ.is_out(li)then return false end
if not(OF.groups.plays(who)and OF.groups.plays(li))then
return false
end
if markers.map_fixed(who)then return markers.map_dot_shown(li,who)end
local e4=OF.teams
if e4==nil or type(e4.in_play)~="function"or not e4.in_play()or type(e4.of)~="function"then return false end
local cT=e4.of(who)return cT~=nil and cT~=e4.NONE and cT~=""and e4.of(li)==cT
end
local function bB(x,y,z)
local f=br(x,y,z)f=tonumber(f)or-11000
if f<=-10000 then return nil end
return f
end
function markers.map_begin(key,y,keep)if keep and map.ready and map.key==key and map.nx~=nil then
map.next={key=key,y0=y,ready=false,phase="coarse",at=0,h={}}return map.next
end
map.next=nil
map.key,map.y0,map.ready=key,y,false
map.phase,map.at,map.h="coarse",0,{}map.minI,map.maxI,map.minJ,map.maxJ=nil,nil,nil,nil
return map
end
function markers.map_storey()if map.next~=nil then return map.next.y0 end
return map.y0
end
local cU={"y0","ready","phase","at","h","e","nx","ny","minI","maxI","minJ","maxJ"}
local aU
function markers.map_step(budget)if map.key==nil then return map.ready end
local cg=map.next
if cg~=nil then
if aU(cg,budget)then
for _,k in ipairs(cU)do map[k]=cg[k]end
map.next=nil
end
return map.ready
end
if map.ready then return true end
return aU(map,budget)end
aU=function(map,budget)budget=budget or MAP.PER_FRAME
local fK=map.y0+MAP.ABOVE
if map.phase=="coarse"then
local n=math.floor(2*MAP.SPAN/MAP.COARSE)while budget>0 and map.at<n*n do
local a,b=map.at%n,math.floor(map.at/n)
local x,z=-MAP.SPAN+(a+0.5)*MAP.COARSE,-MAP.SPAN+(b+0.5)*MAP.COARSE
if bB(x,fK,z)~=nil or bB(x,20000,z)~=nil then
local i0,i1=math.floor((x-MAP.COARSE)/MAP.CELL),math.floor((x+MAP.COARSE)/MAP.CELL)
local j0,j1=math.floor((z-MAP.COARSE)/MAP.CELL),math.floor((z+MAP.COARSE)/MAP.CELL)map.minI,map.maxI=math.min(map.minI or i0,i0),math.max(map.maxI or i1,i1)map.minJ,map.maxJ=math.min(map.minJ or j0,j0),math.max(map.maxJ or j1,j1)end
map.at,budget=map.at+1,budget-2
end
if map.at>=n*n then
if map.minI==nil then map.ready=true return true end
map.nx=map.maxI-map.minI+1
map.ny=map.maxJ-map.minJ+1
map.phase,map.at="fine",0
end
return false
end
local total=map.nx*map.ny
while budget>0 and map.at<total do
local i,j=map.at%map.nx,math.floor(map.at/map.nx)
local x,z=(map.minI+i+0.5)*MAP.CELL,(map.minJ+j+0.5)*MAP.CELL
map.h[map.at+1]=bB(x,fK,z)or false
map.at,budget=map.at+1,budget-1
end
if map.at>=total then
map.e={}
local ew,H=map.nx,map.h
for ch=0,total-1 do
local hh=H[ch+1]if hh then
local i=ch%ew
local l=i>0 and H[ch]or false
local r=i<ew-1 and H[ch+2]or false
local u=H[ch+1-ew]or false
local d=H[ch+1+ew]or false
if not(l and r and u and d)or math.abs(l-hh)>MAP.STEP or math.abs(r-hh)>MAP.STEP
or math.abs(u-hh)>MAP.STEP or math.abs(d-hh)>MAP.STEP then
map.e[ch+1]=true
end
end
end
map.ready=true
end
return map.ready
end
function markers.map_height(gi,gj)if map.nx==nil then return nil end
local i,j=gi-map.minI,gj-map.minJ
if i<0 or j<0 or i>=map.nx or j>=map.ny then return nil end
local eR=j*map.nx+i
if eR>=map.at then return nil end
local h=map.h[eR+1]if h==false then return nil end
return h
end
markers.SURVEY_TOP=20000
function markers.survey(key)return{key=key,y0=markers.SURVEY_TOP-MAP.ABOVE,ready=false,phase="coarse",at=0,h={}}end
function markers.survey_step(s,budget)if type(s)~="table"then return false end
if s.ready then return true end
return aU(s,budget)end
function markers.map_class(gk,gl,py)if not map.ready or map.nx==nil then return nil end
local i,j=gk-map.minI,gl-map.minJ
if i<0 or j<0 or i>=map.nx or j>=map.ny then return nil end
local eS=j*map.nx+i+1
local h=map.h[eS]if not h then return nil end
if map.e[eS]then return"edge"end
if h<py-MAP.STEP then return"below"end
if h>py+MAP.STEP then return"above"end
return"here"end
local ex={here={"plateHi",225},below={"plate",210},above={"mute",120},edge={"ink2",235}}
local ey={255,255,255}
local function cV(name,ez)
local c=OF.hud~=nil and OF.hud.C~=nil and OF.hud.C[name]or nil
if c==nil then c=ey end
djui_hud_set_color(c[1],c[2],c[3],ez)end
local function bo(m)
local e5=gNetworkPlayers[0]
local key=string.format("%.0f:%.0f:%.0f",e5.currLevelNum or 0,e5.currAreaIndex or 0,e5.currActNum or 0)
local ci=m.pos.y-(m.floorHeight or m.pos.y)<40
if map.key~=key then
markers.map_begin(key,ci and m.pos.y or(m.floorHeight or m.pos.y))elseif map.ready and ci and math.abs(m.pos.y-markers.map_storey())>MAP.RESTOREY then
markers.map_begin(key,m.pos.y,true)end
markers.map_step()end
markers.map_frame=bo
local ap={cx=0,cy=0,mx=0,mz=0,vx=0,vz=1,k=ag}
local function aC(x,z)
local dx,dz=x-ap.mx,z-ap.mz
local fL,fM=ap.vx,ap.vz
return ap.cx-(ap.flip or 1)*(dx*-fM+dz*fL)/ap.k,ap.cy-(dx*fL+dz*fM)/ap.k
end
function markers.round_map(field)
local fN=OF.gamemodes
if fN==nil or type(fN.is_running)~="function"or not fN.is_running()then return nil end
if OF.groups~=nil and type(OF.groups.round_here)=="function"and not OF.groups.round_here()then return nil end
local mode=type(fN.current)=="function"and fN.current()or nil
if mode==nil or type(mode[field])~="function"then return nil end
return mode[field]end
function markers.map_flip()
local own=markers.round_map("map_flip")if own==nil then return 1 end
local ok,yes=pcall(own)return(ok and yes)and-1 or 1
end
function markers.lens_forward()
local own=markers.round_map("map_forward")if own~=nil then
local ok,fO,fP=pcall(own)if ok and fO~=nil and fP~=nil then return fO,fP end
end
if gLakituState==nil or gLakituState.pos==nil or gLakituState.focus==nil then return nil end
local e6=(gLakituState.focus.x or 0)-(gLakituState.pos.x or 0)
local e7=(gLakituState.focus.z or 0)-(gLakituState.pos.z or 0)
local dv=math.sqrt(e6*e6+e7*e7)if dv<=0.0001 then return nil end
return e6/dv,e7/dv
end
local function b0(d)
local cx,cy,dS=d.cx,d.cy,d.R
cV("shade",165)for y=-dS,dS-1,3 do
local half=math.sqrt(math.max(0,dS*dS-(y+1.5)^2))djui_hud_render_rect(cx-half,cy+y,2*half,3)end
ap.cx,ap.cy,ap.mx,ap.mz,ap.vx,ap.vz,ap.k=cx,cy,d.x,d.z,d.vx,d.vz,d.k
ap.flip=markers.map_flip()if map.nx~=nil and djui_hud_render_line~=nil then
local b3=(dS-2)*d.k
local py=d.y
local C=MAP.CELL
local eA=C/d.k+0.6
local gm,gn=math.floor((d.z-b3)/C),math.floor((d.z+b3)/C)
local eB,fQ,gp,e8,mh,me=map.ready,map.nx,map.ny,map.minI,map.h,map.e
local eC,eD=py-MAP.STEP,py+MAP.STEP
for fR=gm,gn do
local z=(fR+0.5)*C
local dz=z-d.z
local cW=math.sqrt(math.max(0,b3*b3-dz*dz))if cW>0 then
local xa,xb=d.x-cW,d.x+cW
local dw,ed=math.floor(xa/C),math.floor(xb/C)
local bf,cu=nil,nil
local j=eB and fR-map.minJ or-1
local dO=j>=0 and j<gp
local eE=dO and j*fQ+1 or 0
while dw<=ed+1 do
local class=nil
if dO and dw<=ed then
local i=dw-e8
if i>=0 and i<fQ then
local eT=eE+i
local h=mh[eT]if h then
if me[eT]then class="edge"elseif h<eC then class="below"elseif h>eD then class="above"else class="here"end
end
end
end
if class~=bf then
if bf~=nil then
local x0=math.max(xa,cu*C)
local x1=math.min(xb,dw*C)if x1>x0 then
local c=ex[bf]cV(c[1],c[2])
local gq,gr=aC(x0,z)
local gs,by=aC(x1,z)djui_hud_render_line(gq,gr,gs,by,eA)end
end
bf,cu=class,dw
end
dw=dw+1
end
end
end
end
if OF.storm~=nil and type(OF.storm.draw_map)=="function"then OF.storm.draw_map(aC,cx,cy,dS)end
if d.pings~=false and OF.quickchat~=nil and type(OF.quickchat.draw_map)=="function"then
OF.quickchat.draw_map(aC,cx,cy,dS)end
local dP=markers.round_map("map_paint")if dP~=nil then pcall(dP,aC,cx,cy,dS,d)end
local ay=d.dot or ao
for _,aP in ipairs(d.dots)do
local r,g,b=markers.radar_colour(aP.localIndex)if aP.enemy and OF.hud~=nil and OF.hud.C~=nil then r,g,b=OF.hud.C.red[1],OF.hud.C.red[2],OF.hud.C.red[3]end
if d.tone~=nil and not aP.enemy then
local t=d.tone(aP.localIndex)if t~=nil then r,g,b=t[1],t[2],t[3]end
end
local a=255
if aP.enemy and aP.age~=nil then
local ee=MAP.SHOT_SECONDS
a=255*math.max(0,math.min(1,(ee-aP.age)/(ee*0.6)))if aP.age<0.5 and djui_hud_render_line~=nil then
local rr=ay+aP.age*24
djui_hud_set_color(r,g,b,255*(1-aP.age/0.5))
local fS,py=cx+aP.x,cy+aP.y
for k=0,11 do
local fT,fU=k/12*2*math.pi,(k+1)/12*2*math.pi
djui_hud_render_line(fS+math.sin(fT)*rr,py+math.cos(fT)*rr,fS+math.sin(fU)*rr,py+math.cos(fU)*rr,1.5)end
end
end
cV("outline",220*a/255)djui_hud_render_rect(cx+aP.x-ay/2-1,cy+aP.y-ay/2-1,ay+2,ay+2)djui_hud_set_color(r,g,b,a)djui_hud_render_rect(cx+aP.x-ay/2,cy+aP.y-ay/2,ay,ay)end
local yaw=d.yaw
local l,ux,uy=0,0,0
if yaw~=nil then
local gt,gu=math.sin(yaw*math.pi/0x8000),math.cos(yaw*math.pi/0x8000)
local gv,gw=aC(d.x+gt*300,d.z+gu*300)ux,uy=gv-cx,gw-cy
l=math.sqrt(ux*ux+uy*uy)end
if l>0.01 and djui_hud_render_line~=nil then
ux,uy=ux/l,uy/l
local eF,py=-uy,ux
local ef,eg=cx+ux*8,cy+uy*8
djui_hud_set_color(255,255,255,255)djui_hud_render_line(ef,eg,cx-ux*5+eF*5,cy-uy*5+py*5,2.5)djui_hud_render_line(ef,eg,cx-ux*5-eF*5,cy-uy*5-py*5,2.5)djui_hud_render_line(cx-ux*5+eF*5,cy-uy*5+py*5,cx-ux*2,cy-uy*2,2.5)djui_hud_render_line(cx-ux*5-eF*5,cy-uy*5-py*5,cx-ux*2,cy-uy*2,2.5)else
djui_hud_set_color(255,255,255,255)djui_hud_render_rect(cx-ao/2,cy-ao/2,ao,ao)end
cV("ink2",90)if djui_hud_render_line~=nil then
local n=40
for k=0,n-1 do
local fV,fW=k/n*2*math.pi,(k+1)/n*2*math.pi
djui_hud_render_line(cx+math.sin(fV)*dS,cy+math.cos(fV)*dS,cx+math.sin(fW)*dS,cy+math.cos(fW)*dS,1.5)end
end
djui_hud_set_color(255,255,255,255)end
local bp={cx=0,cy=0,R=0,x=0,y=0,z=0,vx=0,vz=1,k=ag,yaw=0,dots=nil}
local function a5()if not markers.radar_shown()then return end
local me=gMarioStates[0]bo(me)djui_hud_set_resolution(RESOLUTION_DJUI)
local w=djui_hud_get_screen_width()
local h=djui_hud_get_screen_height()
local left=w-bn-ax
local top=h-bn-ax
local gx,gy=markers.lens_forward()bp.cx,bp.cy,bp.R=left+ax/2,top+ax/2,ax/2
bp.x,bp.y,bp.z=me.pos.x,me.pos.y,me.pos.z
bp.vx,bp.vz=gx or 0,gy or 1
bp.yaw=me.faceAngle~=nil and me.faceAngle.y or 0
bp.dots=markers.radar_dots()b0(bp)end
local P={cx=0,cy=0,R=0,x=0,y=0,z=0,vx=0,vz=1,k=ag,dots=nil,pings=false}
local aa={li=nil,x=0,z=0,vx=0,vz=1,scale=ag,half=0,shows=nil,selfDot=false}
function markers.draw_watch_map(v)if v==nil or djui_hud_render_rect==nil then return false end
local m=v.li~=nil and gMarioStates[v.li]or nil
local x,y,z=v.x,v.y,v.z
if m~=nil and m.pos~=nil then x,y,z=m.pos.x,m.pos.y,m.pos.z end
if x==nil or z==nil then return false end
local base=gMarioStates[0]if base==nil or base.pos==nil then return false end
bo(m~=nil and m.pos~=nil and m or{pos={x=x,y=y or base.pos.y,z=z},floorHeight=y or base.pos.y})
local k=v.scale or ag
P.cx,P.cy,P.R,P.k=v.cx,v.cy,v.R,k
P.x,P.y,P.z=x,y or base.pos.y,z
P.vx,P.vz=v.vx or 0,v.vz or 1
if markers.round_map("map_forward")~=nil then
local fX,gz=markers.lens_forward()if fX~=nil then P.vx,P.vz=fX,gz end
end
P.yaw=(m~=nil and m.faceAngle~=nil)and m.faceAngle.y or nil
P.tone,P.dot=v.tone,v.dot
aa.li,aa.x,aa.z,aa.vx,aa.vz=v.li,x,z,P.vx,P.vz
aa.scale,aa.half,aa.shows=k,v.R-(v.dot or ao),v.shows
aa.selfDot=v.li==nil
if v.li==nil then aa.li=v.filterLi end
if aa.li==nil and OF.gamemodes~=nil and type(OF.gamemodes.is_running)=="function"and OF.gamemodes.is_running()then
P.dots={}else
P.dots=markers.radar_dots(aa)end
b0(P)return true
end
markers.watch_view=P
markers.render_minimap=a5
function markers.render_hud()c9()if OF.tags~=nil and type(OF.tags.draw_round_tags)=="function"then OF.tags.draw_round_tags()end
if OF.hud~=nil and type(OF.hud.render_prompt)=="function"then OF.hud.render_prompt()end
markers.tick_rings()end
local function bh()if type(OF.hud_reset_params)=="function"then OF.hud_reset_params()end
end
hook_event(HOOK_ON_HUD_RENDER,function()a5()bh()bL()bh()markers.render_hud()end,{group="any"})
function markers.build_rows(panel)
local rows={}if panel==nil or panel.row==nil or panel.header_row==nil then
return rows
end
local bU={}for _,dA in ipairs(markers.looks())do
if not dA.drawn and not dA.readout then table.insert(bU,dA)end
end
for _,dB in ipairs(markers.looks())do
if dB.drawn and not dB.readout then table.insert(bU,dB)end
end
local half=nil
for _,bV in ipairs(bU)do
if bV.drawn~=half then
half=bV.drawn
if half then
local heading=panel.header_row("How a mark is drawn")if panel.with_help~=nil then
heading=panel.with_help(heading,"not through a wall")end
table.insert(rows,heading)else
table.insert(rows,panel.header_row("What a mark over a player shows"))end
end
local key=bV.key
local on=markers.look(key)
local text=panel.tick(on,OF.lang.t(bV.name))
local r,g,b=255,255,255
if not on then r,g,b=150,150,150 end
table.insert(rows,panel.with_help(panel.row(text,r,g,b,function()
OF.util.report(markers.set_look(key,not markers.look(key)))end),bV.blurb~=nil and OF.lang.t(bV.blurb)or nil))end
return rows
end
function markers.readout_rows(panel)
local rows={}if panel==nil or panel.row==nil or panel.tick==nil then return rows end
for _,cj in ipairs(markers.looks())do
if cj.readout then
local key=cj.key
local on=markers.look(key)
local r,g,b=255,255,255
if not on then r,g,b=150,150,150 end
local built=panel.row(panel.tick(on,OF.lang.t(cj.name)),r,g,b,
function()
OF.util.report(markers.set_look(key,not markers.look(key)))end)if panel.with_help~=nil and cj.blurb~=nil then
built=panel.with_help(built,OF.lang.t(cj.blurb))end
table.insert(rows,built)end
end
return rows
end
