OF=OF or{}
OF.spectate=OF.spectate or{}
local G=OF.spectate
local aN=GRAPH_RENDER_INVISIBLE or 16
G.target=nil
G.free=false
G.auto=false
G.role=nil
G.look={yaw=0,pitch=0}G.eye=nil
G.anchor=nil
G.waited=0
local function bK(value,bit)if value==nil then return false end
return math.floor(value/bit)%2==1
end
local function bL(value,bit)if bK(value,bit)then return value end
return value+bit
end
local function bR(value,bit)if not bK(value,bit)then return value end
return value-bit
end
function G.body_kept(bS)if OF.util.asks(OF.ragdoll,"is_corpse")then return OF.ragdoll.is_corpse(bS)end
return false
end
function G.is_spectating(bT)
local s=gPlayerSyncTable[bT]return s~=nil and s.ofSpectating==true
end
local function aO(m)if m==nil or m.marioObj==nil then return end
if OF.groups.hide_body(m)then
return
end
if m.playerIndex~=0 and G.pov_first_person(m.playerIndex)then
local n=m.marioObj.header.gfx.node
n.flags=bL(n.flags,aN)return
end
if not G.is_spectating(m.playerIndex)then return end
if G.body_kept(m.playerIndex)then return end
local cI=m.marioObj.header.gfx.node
cI.flags=bL(cI.flags,aN)end
G.borrowed=G.borrowed or false
local function O(on)if gMarioStates[0]==nil then return end
OF.util.intangible("spectate",on)G.borrowed=on and true or false
end
function G.is_active()return G.target~=nil or G.free
end
function G.mode_live()return G.is_active()end
local function ah()if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(0)then
return true,"You are in jail - the jail decides where you are."end
return false
end
G.held_elsewhere=ah
G.home=nil
local function a4()return OF.groups.plays(0)==true
end
function G.remember_home(always)if G.home~=nil then
if always then G.home.always=true end
return false
end
if a4()then return false end
local m=gMarioStates[0]
local np=gNetworkPlayers[0]if m==nil or np==nil or m.pos==nil then return false end
local venue=nil
if OF.util.asks(OF.venues,"at")then venue=OF.venues.at(np.currLevelNum,np.currAreaIndex)end
G.home={level=np.currLevelNum,area=np.currAreaIndex,act=np.currActNum,x=m.pos.x,y=m.pos.y,z=m.pos.z,angle=m.faceAngle~=nil and m.faceAngle.y or 0,cam=OF.util.optional("cam_select_alt_mode",nil,0),venue=venue,always=always==true,}return true
end
function G.home_exists(bh)if bh==nil or type(bh.level)~="number"then return false end
if bh.venue~=nil and OF.venues~=nil and type(OF.venues.LAYOUTS)=="table"and OF.venues.LAYOUTS[bh.venue]==nil then
return false
end
if bh.level>=50 then
local dC=OF.util.optional("smlua_level_util_get_info",nil,bh.level)if dC==nil then return false end
end
return true
end
function G.go_home()
local ag=G.home
G.home=nil
if ag==nil or a4()then return nil end
local dD=gNetworkPlayers[0]
local m=gMarioStates[0]if dD==nil or m==nil then return nil end
local bt=dD.currLevelNum==ag.level and dD.currAreaIndex==ag.area
if bt and not ag.always then return nil end
if not G.home_exists(ag)then
local level,area=ag.level,1
if type(level)~="number"or(level>=50
and OF.util.optional("smlua_level_util_get_info",nil,level)==nil)then
level=(gLevelValues~=nil and gLevelValues.entryLevel)or LEVEL_CASTLE_GROUNDS
end
if OF.util.asks(OF.net,"warp_to")then OF.net.warp_to(level,area,0)end
OF.notify.show("The place you left is gone - you are at the level's start","warn",5)return"spawn"end
if ag.cam~=nil then OF.util.optional("cam_select_alt_mode",nil,ag.cam)end
if bt then
m.pos.x,m.pos.y,m.pos.z=ag.x,ag.y,ag.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
if m.faceAngle~=nil then m.faceAngle.y=ag.angle end
if m.marioObj~=nil then vec3f_copy(m.marioObj.header.gfx.pos,m.pos)end
return"here"end
if OF.util.asks(OF.net,"teleport_to_position")then
OF.net.teleport_to_position({level=ag.level,area=ag.area,act=ag.act,x=ag.x,y=ag.y,z=ag.z,angle=ag.angle})return"warp"end
return nil
end
local function ad(ap)G.target=ap
G.free=false
G.eye=nil
G.anchor=nil
G.waited=0
if G.plan_switch(ap)=="cut"then
G.turnedAt=nil
local eg=OF.util.local_from_global(ap)
local t=eg~=nil and gMarioStates[eg]or nil
if t~=nil and t.faceAngle~=nil and not G.free then
local y=math.floor(t.faceAngle.y or 0)%0x10000
G.look.yaw=y>=0x8000 and y-0x10000 or y
G.look.pitch=G.CHASE_PITCH or G.look.pitch
end
end
OF.util.enter_mode("spectate")
OF.util.publish_row(0,"ofSpectating",true)if G.body_kept(0)then return end
O(true)
OF.net.teleport_to(ap)end
G.look_at=ad
function G.start(aF)if OF.output_muted~=nil and OF.output_muted("start")then return false end
if aF==network_global_index_from_local(0)then return false end
local cG=OF.util.local_from_global(aF)if cG==nil then return false end
if OF.util.asks(OF.groups,"same")and not OF.groups.same(cG,0)then return false end
if G.practice_apart()then return false end
local taken,why=ah()if taken then return OF.util.report(false,why)end
if OF.util.asks(OF.onlook,"shows")and not OF.onlook.shows("body",cG)then
if OF.util.asks(OF.onlook,"refuse_watch")then return OF.onlook.refuse_watch(cG)end
return OF.util.report(false,"This round keeps that player off your screen.")end
if not OF.groups.may_watch(cG)then
return OF.util.report(false,"A hide round is on - its players cannot be watched from outside it")end
if not G.is_active()then
G.remember_home(false)G.view="eyes"G.directorView=nil
end
G.coverFor=nil
ad(aF)
OF.notify.show("Spectating @","info",4,
OF.util.name_safe(gNetworkPlayers[cG].name))return true
end
function G.round_only()
local eP=OF.gamemodes
if eP==nil or type(eP.is_running)~="function"or not eP.is_running()then return false end
return OF.groups.sees_round(0)end
function G.practice_apart()
local eh=OF.groups
return eh~=nil and eh.PRACTICE~=nil and type(eh.mine)=="function"and eh.mine()==eh.PRACTICE
end
function G.watchable()
local list={}if G.practice_apart()then return list end
local mine=network_global_index_from_local(0)
local br=G.round_only()for _,entry in ipairs(OF.util.connected_players())do
local ei=network_global_index_from_local(entry.localIndex)
local fq=OF.groups
local b8=not OF.util.asks(fq,"same")or fq.same(entry.localIndex,0)if ei~=mine and b8 and not G.is_spectating(entry.localIndex)and not(br and not OF.groups.plays(entry.localIndex))and OF.groups.may_watch(entry.localIndex)and not(OF.util.asks(OF.onlook,"shows")and not OF.onlook.shows("body",entry.localIndex))then
table.insert(list,ei)end
end
return list
end
function G.step(delta)
local list=G.watchable()if#list<2 then
return OF.util.report(false,"There is nobody else to watch.")end
local at=1
for i,eQ in ipairs(list)do
if eQ==G.target then at=i end
end
ad(list[((at-1+delta)%#list)+1])if OF.util.asks(OF.onlook,"note_manual")then OF.onlook.note_manual()end
if OF.util.asks(OF.sounds,"play")then OF.sounds.play(OF.sounds.MOVE)end
return true
end
function G.can_stop()return G.target~=nil or G.free or G.borrowed
end
local bu=0.3
local bw=0.3
local bx=0.8
local bz=0.3
local X=120
local aK=150
local c8={[LEVEL_BBH or-1]=true,[LEVEL_CASTLE or-2]=true,[LEVEL_HMC or-3]=true}
function G.roomy(cg,t)if c8[cg]then return true end
return t~=nil and(tonumber(t.currentRoom)or 0)>0
end
local P={750,1250,2000}
local bl=1000
local ae={6,18,45,95,240}
local a5=3
local bA=38
local ai=0x0300
local T=0x3600
local ch=400
G.dist=G.dist or 2
G.pace=G.pace or 3
G.DIST_STORE="spectateZoom"G.PACE_STORE="spectatePace"
function G.load_settings()if not OF.util.asks(OF.util,"stored_integer")then return false end
local d=OF.util.stored_integer(G.DIST_STORE,G.dist)
local p=OF.util.stored_integer(G.PACE_STORE,G.pace)if type(d)=="number"and d>=1 and d<=#P then G.dist=d end
if type(p)=="number"and p>=1 and p<=#ae then G.pace=p end
local v=OF.util.stored_integer(G.VIEW_STORE or"spectateView",1)if type(v)=="number"and G.VIEWS~=nil and G.VIEWS[v]~=nil then
G.view=G.VIEWS[v]end
return true
end
hook_event(HOOK_ON_MODS_LOADED,G.load_settings)
local function J(value)value=math.floor(value)%0x10000
if value>=0x8000 then value=value-0x10000 end
return value
end
local function aD(x,y,z,ci,bU,yaw)return x+ci*coss(bU)*sins(yaw),y+ci*sins(bU),z+ci*coss(bU)*coss(yaw)end
function G.round_keeps_me(fs,ej)
local GR=OF.groups
if not OF.util.asks(GR,"round_here")or not GR.round_here()then return false end
if GR.mine()==GR.RUN then
return OF.util.asks(fs,"contract_value")and fs.contract_value(ej,"group")=="RUN"end
return true
end
function G.shot()G.povRoll,G.povFov,G.povAds=nil,nil,nil
if not G.is_active()then return nil end
if gLakituState==nil then return nil end
if OF.util.optional("is_transition_playing",false)then return nil end
local m=gMarioStates[0]if m==nil then return nil end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)and not G.body_kept(0)and not(OF.util.asks(OF.replay,"dying")and OF.replay.dying(m))then
return nil
end
if OF.util.asks(OF.replay,"playing")and OF.replay.playing()~=nil then return nil end
if OF.util.asks(OF.director,"playing")and OF.director.playing("duelcam")then return nil end
if OF.util.asks(OF.director,"playing")and OF.director.playing("winner")then return nil end
local ef=OF.gamemodes
local cv=ef~=nil and OF.util.asks(ef,"current")and ef.current()or nil
if cv~=nil and type(cv.spectate_shot)=="function"and OF.util.asks(ef,"is_running")and ef.is_running()and G.round_keeps_me(ef,cv)then
local ok,a,b,c,d,e,f=pcall(cv.spectate_shot)if ok and a~=nil then return a,b,c,d,e,f end
end
local bi=G.look
if G.free then
local bB=G.eye
if bB==nil then return nil end
local eR,eS,eT=aD(bB.x,bB.y,bB.z,bl,bi.pitch,bi.yaw)return bB.x,bB.y,bB.z,eR,eS,eT
end
local cj=OF.util.local_from_global(G.target)if cj==nil then return nil end
if OF.net.pendingTarget~=nil then return nil end
local them=gNetworkPlayers[cj]
local t=gMarioStates[cj]if them==nil or t==nil then return nil end
if not them.currPositionValid then return nil end
local hx,hy,hz=t.pos.x,t.pos.y+X,t.pos.z
if G.riding()then
hx,hy,hz=G.ride_point(hx,hy,hz,t.vel)
local dE=P[G.dist]or P[2]
local px,py,pz=aD(hx,hy,hz,-dE,bi.pitch,bi.yaw)px,py,pz=G.clear_shot(hx,hy,hz,px,py,pz)px,py,pz=G.room_shot(hx,hy,hz,px,py,pz,t.currentRoom)return px,py,pz,hx,hy,hz
end
G.ridePoint=nil
local bC=G.view_now()if bC=="overview"then
local a,b,c,d,e,f=G.overview_shot(cj)if a~=nil then return a,b,c,d,e,f end
elseif bC=="eyes"then
local a,b,c,d,e,f=G.pov_shot()if a~=nil then return a,b,c,d,e,f end
a,b,c,d,e,f=G.eyes_shot(t,cj)if a~=nil then return a,b,c,d,e,f end
elseif bC=="tv"then
local a,b,c,d,e,f=G.tv_shot(cj,t)if a~=nil then return a,b,c,d,e,f end
end
local bV=G.zoom_now()if bC=="ball"then
local dF,by,ek=nil,nil,nil
if OF.util.asks(OF.onlook,"ball_focus")then dF,by,ek=OF.onlook.ball_focus()end
if dF~=nil then
local dx,dy,dz=dF-hx,by-hy,ek-hz
local dr=math.sqrt(dx*dx+dy*dy+dz*dz)if dr<6000 then
hx,hy,hz=hx+dx*0.45,hy+dy*0.45,hz+dz*0.45
bV=math.max(bV,dr*0.8+400)end
end
end
hx,hy,hz=G.follow_point(cj,hx,hy,hz,G.FOLLOW_TAU)if bC~="ball"then G.chase_steer(t,hx,hy,hz,bV)end
local dG,py,dH=aD(hx,hy,hz,-bV,bi.pitch,bi.yaw)dG,py,dH=G.clear_shot(hx,hy,hz,dG,py,dH)return dG,py,dH,hx,hy,hz
end
G.CLEAR_GAP=40
function G.clear_shot(c9,da,db,dI,py,dJ)
local dx,dy,dz=dI-c9,py-da,dJ-db
local d=math.sqrt(dx*dx+dy*dy+dz*dz)if d<1 then return dI,py,dJ end
local cw=OF.util.optional("collision_find_surface_on_ray",nil,c9,da,db,dx,dy,dz)if cw==nil or cw.surface==nil or cw.hitPos==nil then return dI,py,dJ end
local q=cw.hitPos
local hd=math.sqrt((q.x-c9)^2+(q.y-da)^2+(q.z-db)^2)
local k=math.max(0,hd-G.CLEAR_GAP)/d
return c9+dx*k,da+dy*k,db+dz*k
end
local b9=G.clear_shot
function G.clear_shot(eU,el,eV,cJ,py,cK)cJ,py,cK=b9(eU,el,eV,cJ,py,cK)
local cx=G.CLEAR_GAP
local bW=OF.util.optional("find_ceil_height",nil,cJ,math.min(py,el)+20,cK)if type(bW)=="number"and bW<19000 and py>bW-cx then
py=bW-cx
end
local floor=OF.util.optional("find_floor_height",nil,cJ,py+40,cK)if type(floor)=="number"and floor>-10000 and py<floor+cx then py=floor+cx end
return cJ,py,cK
end
G.ROOM_STEPS=8
function G.room_shot(dc,dd,de,df,py,dg,room)room=tonumber(room)or 0
if room<=0 then return df,py,dg end
local find=rawget(_G,"collision_find_floor")if type(find)~="function"then return df,py,dg end
local n=G.ROOM_STEPS
for j=0,n-1 do
local k=1-j/n
local x,y,z=dc+(df-dc)*k,dd+(py-dd)*k,de+(dg-de)*k
local f=find(x,y,z)
local r=f~=nil and tonumber(f.room)or nil
if r==room or r==0 then return x,y,z end
end
return dc+(df-dc)/n,dd+(py-dd)/n,de+(dg-de)/n
end
G.FOLLOW_TAU=0.12
G.PAN_TAU=0.25
G.FOLLOW_SNAP=600
G.BLEND_FRAMES=12
G.BLEND_REACH=1500
G.ZOOM_EASE=0.35
local follow={on=false,who=nil,x=0,y=0,z=0}
local U={left=0,x=0,y=0,z=0}G.followState,G.blendState=follow,U
local function a6(eo)return 1-math.exp(-(1/30)/math.max(eo or 0.12,0.01))end
local function calm()return OF.util.asks(OF.onlook,"calm")and OF.onlook.calm()==true
end
G.RECENTER_FRAMES=40
G.CHASE_PITCH=-0x0A00
G.RECENTER_TAU=0.45
G.CLOSE_SHARE=0.45
G.SWING_TAU=0.18
local cL={{0,-0x1C00},{0x2000,-0x1200},{-0x2000,-0x1200},{0x4000,-0x1400},{-0x4000,-0x1400}}
local function aP(dK,dL,dM,dN,dh,yaw)
local eW,py,eX=aD(dK,dL,dM,-dN,dh,yaw)
local qx,qy,qz=G.clear_shot(dK,dL,dM,eW,py,eX)
local dx,dy,dz=qx-dK,qy-dL,qz-dM
return math.sqrt(dx*dx+dy*dy+dz*dz)end
G.SWING_HOLD=45
local aa={on=false,yaw=0,pitch=0,till=0,who=nil}G.swingState=aa
function G.chase_steer(t,ep,eq,er,bX)
local aj=G.look
local now=get_global_timer()
local ck=G.turnedAt==nil or now-G.turnedAt>G.RECENTER_FRAMES
local who=G.target
if aa.on and(aa.who~=who or not ck)then aa.on=false end
local have=aP(ep,eq,er,bX,aj.pitch,aj.yaw)
local bj=have<bX*G.CLOSE_SHARE
if bj and not aa.on and ck then
local best,bM=nil,have
for _,sw in ipairs(cL)do
local yaw,cy=J(aj.yaw+sw[1]),OF.util.clamp(aj.pitch+sw[2],-T,T)
local cM=aP(ep,eq,er,bX,cy,yaw)if cM>bM+40 then best,bM={yaw,cy},cM end
if cM>=bX*0.9 then break end
end
if best~=nil then
aa.on,aa.yaw,aa.pitch,aa.till,aa.who=true,best[1],best[2],now+G.SWING_HOLD,who
end
end
if aa.on then
local k=a6(G.SWING_TAU)aj.yaw=J(aj.yaw+J(aa.yaw-aj.yaw)*k)aj.pitch=aj.pitch+(aa.pitch-aj.pitch)*k
if now>aa.till and not bj then aa.on=false end
if now>aa.till+G.SWING_HOLD then aa.on=false end
return have
end
if ck and t~=nil and t.faceAngle~=nil and not calm()and not bj then
local k=a6(G.RECENTER_TAU)
local want=J(t.faceAngle.y or 0)aj.yaw=J(aj.yaw+J(want-aj.yaw)*k)aj.pitch=aj.pitch+(G.CHASE_PITCH-aj.pitch)*k
end
return have
end
function G.follow_point(who,x,y,z,es)if not follow.on or follow.who~=who then
follow.on,follow.who=true,who
follow.x,follow.y,follow.z=x,y,z
else
local dx,dy,dz=x-follow.x,y-follow.y,z-follow.z
if dx*dx+dy*dy+dz*dz>G.FOLLOW_SNAP*G.FOLLOW_SNAP then
follow.x,follow.y,follow.z=x,y,z
U.left=0
else
local k=a6(es)follow.x,follow.y,follow.z=follow.x+dx*k,follow.y+dy*k,follow.z+dz*k
end
end
local dO,dP,dQ=follow.x,follow.y,follow.z
if U.left>0 then
local u=1-U.left/G.BLEND_FRAMES
local e=u*u*(3-2*u)dO=U.x+(dO-U.x)*e
dP=U.y+(dP-U.y)*e
dQ=U.z+(dQ-U.z)*e
U.left=U.left-1
end
return dO,dP,dQ
end
local ab=nil
function G.plan_switch(bG)ab=nil
U.left=0
if not follow.on or calm()or not G.holding_now()then
follow.on=false
return"cut"end
local di=OF.util.local_from_global(bG)
local t=di~=nil and gMarioStates[di]or nil
if t==nil or t.pos==nil or not OF.groups.beside(di)then
follow.on=false
return"cut"end
local dx,dy,dz=t.pos.x-follow.x,t.pos.y+X-follow.y,t.pos.z-follow.z
if dx*dx+dy*dy+dz*dz>G.BLEND_REACH*G.BLEND_REACH then
follow.on=false
return"cut"end
U.left=G.BLEND_FRAMES
U.x,U.y,U.z=follow.x,follow.y,follow.z
follow.who=di
follow.x,follow.y,follow.z=t.pos.x,t.pos.y+X,t.pos.z
return"blend"end
function G.forget_follow()follow.on,follow.who,U.left,ab=false,nil,0,nil
end
function G.zoom_now()
local want=P[G.dist]or P[2]if ab==nil or calm()then
ab=want
return want
end
local d=want-ab
if math.abs(d)<1 then ab=want else ab=ab+d*G.ZOOM_EASE end
return ab
end
G.VIEWS={"chase","overview","tv","ball","eyes"}G.VIEW_NAMES={chase="Chase",overview="Overview",tv="TV camera",ball="Ball camera",eyes="Player view"}G.VIEW_STORE="spectateView"G.view=G.view or"chase"G.directorView=nil
function G.view_allowed(cN)if cN=="chase"then return true end
if OF.util.asks(OF.onlook,"view_allowed")then return OF.onlook.view_allowed(cN)==true end
return false
end
function G.view_now()
local v=G.view
if G.auto and G.directorView~=nil then v=G.directorView end
if not G.view_allowed(v)then return"chase"end
return v
end
function G.set_view(cl)
local at=nil
for i,one in ipairs(G.VIEWS)do if one==cl then at=i end end
if at==nil then return false,"There is no such view."end
if not G.view_allowed(cl)then return false,"This round does not offer that view."end
G.view=cl
G.directorView=nil
if OF.util.asks(OF.util,"store_integer")then OF.util.store_integer(G.VIEW_STORE,at)end
return true
end
function G.cycle_view()
local now=G.view_now()
local at=1
for i,one in ipairs(G.VIEWS)do if one==now then at=i end end
for step=1,#G.VIEWS do
local v=G.VIEWS[((at-1+step)%#G.VIEWS)+1]if G.view_allowed(v)then
if OF.util.asks(OF.onlook,"note_manual")then OF.onlook.note_manual()end
return G.set_view(v)end
end
return false,"This round offers one view."end
G.OVER_PITCH=-0x2C00
G.LEVEL_BOX=32000
local over={x=0,y=0,z=0,n=0,spread=0}
local function counted(i,eY,shows)if i==0 or i==eY then return nil end
local m=gMarioStates[i]if m==nil or m.pos==nil or not OF.groups.beside(i)or G.is_spectating(i)then
return nil
end
if shows~=nil and not shows("body",i)then return nil end
return m
end
function G.over_reach()
local GP=OF.gravplanet
local cO=(GP~=nil and type(GP.span)=="function")and GP.span()or 0
return math.max(6000,cO),math.max(7000,cO*0.8)end
function G.overview_point(dR)
local t=gMarioStates[dR]if t==nil or t.pos==nil then return nil end
local sx,sy,sz,n=t.pos.x,t.pos.y,t.pos.z,1
local shows=OF.util.asks(OF.onlook,"shows")and OF.onlook.shows or nil
local bY=G.over_reach()
local list=OF.util.connected_players()for _,entry in ipairs(list)do
local m=counted(entry.localIndex,dR,shows)if m~=nil then
local dx,dz=m.pos.x-t.pos.x,m.pos.z-t.pos.z
if dx*dx+dz*dz<bY*bY then
sx,sy,sz,n=sx+m.pos.x,sy+m.pos.y,sz+m.pos.z,n+1
end
end
end
local dS,eZ,dT=sx/n,sy/n,sz/n
local dt,du=t.pos.x-dS,t.pos.z-dT
local bD=math.sqrt(dt*dt+du*du)for _,entry in ipairs(list)do
local m=counted(entry.localIndex,dR,shows)if m~=nil then
local dx,dz=m.pos.x-dS,m.pos.z-dT
local d=math.sqrt(dx*dx+dz*dz)if d<bY and d>bD then bD=d end
end
end
over.x,over.y,over.z,over.n,over.spread=dS,eZ,dT,n,bD
return over
end
local function aI(v)return OF.util.clamp(v,-G.LEVEL_BOX,G.LEVEL_BOX)end
function G.overview_shot(et)
local o=G.overview_point(et)if o==nil then return nil end
local dU,dV,dW=G.follow_point(et,o.x,o.y+60,o.z,G.PAN_TAU)
local _,most=G.over_reach()
local dX=OF.util.clamp(o.spread*1.4+1400,1600,most)
local dY,py,dZ=aD(dU,dV,dW,-dX,G.OVER_PITCH,G.look.yaw)dY,py,dZ=G.clear_shot(dU,dV,dW,aI(dY),aI(py),aI(dZ))return dY,py,dZ,dU,dV,dW
end
G.EYE_HEIGHT=135
G.EYE_TAU=0.12
G.EYE_TURN=0x0600
local al={yaw=nil,pitch=nil}G.eyesState=al
function G.aim_of(d_,t)
local W=OF.wpnanim
if d_==nil or d_==0 or t==nil or W==nil or type(W.cam_state)~="function"then return nil end
local eu=W.cam_state(d_)
local hr=eu~=nil and eu.headRotation or nil
if hr==nil or(hr.z or 0)==0 or type(W.aim_unpack)~="function"then return nil end
local ev=W.aim_unpack(hr.x)return J((t.faceAngle.y or 0)+(hr.y or 0)),
OF.util.clamp(J(math.floor(ev*0x10000/360)),-T,T)end
function G.eyes_shot(t,e_)if t==nil or t.pos==nil then return nil end
local want,am=G.aim_of(e_,t)if want==nil then want=t.faceAngle.y or 0 end
if am==nil then am=0 end
if al.yaw==nil then al.yaw,al.pitch=want,am end
local k=a6(G.EYE_TAU)
local turn=J(want-al.yaw)*k
if turn>G.EYE_TURN then turn=G.EYE_TURN elseif turn<-G.EYE_TURN then turn=-G.EYE_TURN end
al.yaw=J(al.yaw+turn)al.pitch=(al.pitch or am)+(am-(al.pitch or am))*k
local d0,cP,d1=aD(t.pos.x,t.pos.y+G.EYE_HEIGHT,t.pos.z,60,0,al.yaw)
local floor=OF.util.optional("find_floor_height",nil,d0,cP+100,d1)if type(floor)=="number"and floor>-10000 and cP<floor+G.EYE_HEIGHT*0.8 then
cP=floor+G.EYE_HEIGHT*0.8
end
local e0,e1,e2=aD(d0,cP,d1,bl,al.pitch,al.yaw)return d0,cP,d1,e0,e1,e2
end
G.PACKET_CAM="ofcam"G.PACKET_CAM_ASK="ofcamask"G.POV_ASK_EVERY=30
G.POV_ASK_KEEP=75
G.POV_DELAY=2
G.POV_STALE=15
G.POV_QUEUE=8
local N={from=nil,queue={},last=nil,heardAt=nil,askedAt=nil,seq=0,askers={},fovHeld=false,fp=false}G.povState=N
local function ao()return OF.util.optional("get_global_timer",0)or 0 end
local R={tick=nil,ok=false}G.povSnap=R
function G.pov_snap()
local t=ao()if R.tick==t then return false end
local L=gLakituState
if L==nil or L.pos==nil or L.focus==nil then R.ok=false return false end
R.tick,R.ok=t,true
R.px,R.py,R.pz=L.pos.x,L.pos.y,L.pos.z
R.fx,R.fy,R.fz=L.focus.x,L.focus.y,L.focus.z
R.r=L.roll or 0
R.v=tonumber(OF.util.optional("get_current_fov",45))or 45
R.p=OF.util.optional("get_first_person_enabled",false)==true
return true
end
function G.pov_send()if next(N.askers)==nil then return 0 end
if not R.ok then G.pov_snap()end
if not R.ok then return 0 end
local now,cm=ao(),0
local fp=R.p
local data=nil
for gi,at in pairs(N.askers)do
if now-at>G.POV_ASK_KEEP then
N.askers[gi]=nil
else
local dj=OF.util.local_from_global(gi)
local ew=dj~=nil and gNetworkPlayers[dj]or nil
if ew==nil or not ew.connected or dj==0 then
N.askers[gi]=nil
else
if data==nil then
N.seq=(N.seq+1)%0x10000
data={ofp=G.PACKET_CAM,n=N.seq,px=math.floor(R.px+0.5),py=math.floor(R.py+0.5),pz=math.floor(R.pz+0.5),fx=math.floor(R.fx+0.5),fy=math.floor(R.fy+0.5),fz=math.floor(R.fz+0.5),r=math.floor(R.r),v=math.floor(R.v*10+0.5),p=fp and 1 or 0,a=math.floor((OF.util.asks(OF.wpnanim,"ads_share")and OF.wpnanim.ads_share()or 0)*100+0.5)}end
if OF.util.send_to_player(dj,data,true,{plain=true})then cm=cm+1 end
end
end
end
return cm
end
function G.pov_wanted()return G.target~=nil and not G.free and G.view_now()=="eyes"end
function G.pov_step()if not G.pov_wanted()then
if N.from~=nil then N.from,N.queue,N.last,N.heardAt=nil,{},nil,nil end
return nil
end
local now=ao()if N.from~=G.target then
N.from,N.queue,N.last,N.heardAt,N.askedAt=G.target,{},nil,nil,nil
end
if N.askedAt==nil or now-N.askedAt>=G.POV_ASK_EVERY then
N.askedAt=now
local d2=OF.util.local_from_global(G.target)if d2~=nil and d2~=0 then
OF.util.send_to_player(d2,{ofp=G.PACKET_CAM_ASK},true,{plain=true})end
end
local q=N.queue
if#q>G.POV_DELAY+2 then
while#q>G.POV_DELAY+1 do table.remove(q,1)end
end
if#q>G.POV_DELAY or(N.last==nil and#q>0)then
N.last=table.remove(q,1)end
return N.last
end
function G.pov_receive(data)if type(data)~="table"then return false end
if data.ofp==G.PACKET_CAM_ASK then
local from=data.from
if type(from)=="number"and from==from and from>=0 and from<256 and from%1==0 then
N.askers[from]=ao()end
return true
end
if data.ofp~=G.PACKET_CAM then return false end
if N.from==nil or data.from~=N.from then return false end
local n=tonumber(data.n)
local cn=N.queue[#N.queue]or N.last
if n~=nil and cn~=nil and cn.n~=nil then
local cz=(n-cn.n)%0x10000
if cz==0 or cz>0x8000 then return false end
end
local q=N.queue
q[#q+1]={n=n,px=data.px,py=data.py,pz=data.pz,fx=data.fx,fy=data.fy,fz=data.fz,r=data.r or 0,v=(tonumber(data.v)or 450)/10,p=data.p==1,a=math.max(0,math.min(100,tonumber(data.a)or 0))/100}while#q>G.POV_QUEUE do table.remove(q,1)end
N.heardAt=ao()return true
end
hook_event(HOOK_ON_PACKET_RECEIVE,G.pov_receive)
function G.pov_shot()
local s=N.last
if s==nil or N.heardAt==nil or ao()-N.heardAt>G.POV_STALE then
N.fp=false
return nil
end
N.fp=s.p==true
G.povRoll=s.r
G.povFov=s.v
G.povAds=s.a
return s.px,s.py,s.pz,s.fx,s.fy,s.fz
end
function G.pov_first_person(ex)if not N.fp or N.last==nil or not G.pov_wanted()then return false end
if ex==nil then return true end
return OF.util.local_from_global(G.target)==ex
end
function G.pov_lens(on)
local mods=OF.modifiers
if mods==nil or type(mods.lens_fov)~="function"then return false end
if on and G.povFov~=nil then
if N.fovAt~=G.povFov then
N.fovAt=G.povFov
mods.lens_fov(true,G.povFov,"spectatepov")end
N.fovHeld=true
elseif N.fovHeld then
N.fovHeld,N.fovAt=false,nil
mods.lens_fov(false,nil,"spectatepov")end
return N.fovHeld
end
G.TV_REACH=2600
G.TV_EVERY=15
local tv={on=false,who=nil,x=0,y=0,z=0,due=0}G.tvState=tv
local function co(t)
local yaw=t.faceAngle.y or 0
local vx,vz=t.vel~=nil and t.vel.x or 0,t.vel~=nil and t.vel.z or 0
if vx*vx+vz*vz>100 then yaw=atan2s(vz,vx)end
local cQ,cR,cS=t.pos.x,t.pos.y+X,t.pos.z
local d3,d4,d5=aD(cQ,cR+280,cS,1500,0,J(yaw+0x1800))
local bN=OF.util.optional("collision_find_surface_on_ray",nil,cQ,cR,cS,d3-cQ,d4-cR,d5-cS)if bN~=nil and bN.surface~=nil and bN.hitPos~=nil then
local k=0.85
d3=cQ+(bN.hitPos.x-cQ)*k
d4=cR+(bN.hitPos.y-cR)*k
d5=cS+(bN.hitPos.z-cS)*k
end
tv.x,tv.y,tv.z=aI(d3),aI(d4),aI(d5)end
function G.tv_shot(d6,t)if t==nil or t.pos==nil then return nil end
local d7,d8,d9=t.pos.x,t.pos.y+X,t.pos.z
local dx,dy,dz=d7-tv.x,d8-tv.y,d9-tv.z
local ey=dx*dx+dy*dy+dz*dz>G.TV_REACH*G.TV_REACH
tv.due=tv.due-1
local bO=false
if tv.on and tv.due<=0 then
tv.due=G.TV_EVERY
local dv=OF.util.optional("collision_find_surface_on_ray",nil,tv.x,tv.y,tv.z,d7-tv.x,d8-tv.y,d9-tv.z)bO=dv~=nil and dv.surface~=nil
end
if not tv.on or tv.who~=d6 or ey or bO then
tv.on,tv.who,tv.due=true,d6,G.TV_EVERY
co(t)end
local e3,e4,e5=G.follow_point(d6,d7,d8,d9,G.PAN_TAU)return tv.x,tv.y,tv.z,e3,e4,e5
end
function G.forget_views()tv.on,tv.who,al.yaw,al.pitch=false,nil,nil,nil
end
G.RIDE_EASE=0.55
G.RIDE_SNAP=600
function G.ride_point(x,y,z,bP)
local e6=bP~=nil and tonumber(bP.x)or 0
local vy=bP~=nil and tonumber(bP.y)or 0
local e7=bP~=nil and tonumber(bP.z)or 0
local wx,wy,wz=x+e6,y+vy,z+e7
local p=G.ridePoint
if p==nil then
p={x=wx,y=wy,z=wz}G.ridePoint=p
return wx,wy,wz
end
local dx,dy,dz=wx-p.x,wy-p.y,wz-p.z
if dx*dx+dy*dy+dz*dz>G.RIDE_SNAP*G.RIDE_SNAP then
p.x,p.y,p.z=wx,wy,wz
else
local k=G.RIDE_EASE
p.x,p.y,p.z=p.x+dx*k,p.y+dy*k,p.z+dz*k
end
return p.x,p.y,p.z
end
local holding=false
G.holding_now=function()return holding end
local function put(cA,x,y,z)if cA==nil then return end
cA.x,cA.y,cA.z=x,y,z
end
G.lastShot={at=nil}
local function bZ(cT,py,cU,fx,fy,fz)
local s=gLakituState
local dx,dy,dz=cT-s.pos.x,py-s.pos.y,cU-s.pos.z
local cV=(dx*dx+dy*dy+dz*dz)>ch*ch
put(s.pos,cT,py,cU)put(s.curPos,cT,py,cU)put(s.goalPos,cT,py,cU)put(s.focus,fx,fy,fz)put(s.curFocus,fx,fy,fz)put(s.goalFocus,fx,fy,fz)s.posHSpeed,s.posVSpeed=0,0
s.focHSpeed,s.focVSpeed=0,0
s.yaw=J(G.look.yaw+0x8000)
local mods=OF.modifiers
local now=OF.util.optional("get_global_timer",0)or 0
s.roll=(mods~=nil and type(mods.horizonAt)=="number"and now-mods.horizonAt<=1
and mods.horizonRoll)or 0
if G.povRoll~=nil then s.roll=G.povRoll end
local bs=s.shakeMagnitude
if bs~=nil then bs.x,bs.y,bs.z=0,0,0 end
holding=true
local a0=G.lastShot
a0.px,a0.py,a0.pz,a0.fx,a0.fy,a0.fz=cT,py,cU,fx,fy,fz
a0.at=OF.util.optional("get_global_timer",0)or 0
if cV then OF.util.optional("skip_camera_interpolation",nil)end
end
local function release()if not holding then return false end
holding=false
if gLakituState==nil then return false end
gLakituState.posHSpeed=bu
gLakituState.posVSpeed=bw
gLakituState.focHSpeed=bx
gLakituState.focVSpeed=bz
OF.util.optional("skip_camera_interpolation",nil)return true
end
G.HOLD_STILL=45
function G.hold_still(cH)
local aG=G.lastShot
local now=OF.util.optional("get_global_timer",0)or 0
if aG.at==nil or not holding or(not cH and now-aG.at>G.HOLD_STILL)then
return release()end
if OF.util.optional("is_transition_playing",false)then return release()end
local at=aG.at
bZ(aG.px,aG.py,aG.pz,aG.fx,aG.fy,aG.fz)aG.at=at
return true
end
G.release=release
function G.driving()return holding
end
local function ca()
local s=gLakituState
if s==nil then return end
local cp=s.oldYaw
if cp==nil then cp=(s.yaw or 0)+0x8000 end
G.look.yaw=J(cp)G.look.pitch=OF.util.clamp(J(s.oldPitch or 0),-T,T)end
function G.fly(on)if on==false then
G.free=false
G.eye=nil
G.anchor=nil
return true
end
local m=gMarioStates[0]if m==nil then return false,"There is no Mario to fly."end
local taken,why=ah()if taken then return false,why end
if OF.util.asks(OF.onlook,"may_fly")and not OF.onlook.may_fly()then
return false,"This round keeps its watchers on the players."end
OF.util.enter_mode("spectate")if not G.is_active()then G.remember_home(false)end
if G.target~=nil then G.flyFrom=G.target end
G.free=true
G.target=nil
G.anchor={x=m.pos.x,y=m.pos.y,z=m.pos.z}
local s=gLakituState
if s~=nil and s.pos~=nil then
G.eye={x=s.pos.x,y=s.pos.y,z=s.pos.z}ca()else
G.eye={x=m.pos.x,y=m.pos.y+X,z=m.pos.z}end
OF.util.publish_row(0,"ofSpectating",true)if not G.body_kept(0)then O(true)end
return true
end
function G.toggle_fly()if not G.free then return G.fly(true)end
local ok,why=G.fly(false)if not ok then return false,why end
local back=G.back_from_fly()if back~=nil then
ad(back)else
G.stop()end
return true
end
function G.back_from_fly()
local list=G.watchable()
local was=G.flyFrom
G.flyFrom=nil
for _,ez in ipairs(list)do if ez==was then return ez end end
local cB=G.eye or(gLakituState~=nil and gLakituState.pos)or nil
local best,b_=nil,nil
for _,eA in ipairs(list)do
local ea=OF.util.local_from_global(eA)
local m=ea~=nil and gMarioStates[ea]or nil
local d=0
if cB~=nil and m~=nil then
local dx,dy,dz=m.pos.x-cB.x,m.pos.y-cB.y,m.pos.z-cB.z
d=dx*dx+dy*dy+dz*dz
local eb,me=gNetworkPlayers[ea],gNetworkPlayers[0]if eb~=nil and me~=nil and(eb.currLevelNum~=me.currLevelNum or eb.currAreaIndex~=me.currAreaIndex)then
d=d+1e12
end
end
if b_==nil or d<b_ then best,b_=eA,d end
end
return best
end
function G.cycle_camera()if G.free then
local ok,why=G.toggle_fly()if ok and G.zView~=nil and G.view_allowed(G.zView)then
G.view=G.zView
end
G.zView=nil
return ok,why
end
if G.target~=nil and G.view_now()~="eyes"and G.view_allowed("eyes")then
G.zView=G.view
G.view="eyes"G.directorView=nil
return true
end
if G.zView==nil then G.zView=G.view end
return G.toggle_fly()end
local aQ,aR=0,0
local a7,a8=0,0
local function cq()
local a9=G.eye
if a9==nil then return end
local yaw=G.look.yaw
local raw=math.sqrt(aQ*aQ+aR*aR)
local dw=math.min(raw,64)/64
local speed=(ae[G.pace]or ae[3])*dw
local free=not OF.util.menu_has_screen()if free and OF.input.held(A_BUTTON)then speed=speed*a5 end
if dw>0.05 then
local ux=aQ/math.max(raw,1)
local uy=aR/math.max(raw,1)a9.x=a9.x+(uy*sins(yaw)-ux*coss(yaw))*speed
a9.z=a9.z+(uy*coss(yaw)+ux*sins(yaw))*speed
end
if free and OF.input.held(R_TRIG)then a9.y=a9.y+bA end
if free and OF.input.held(L_TRIG)then a9.y=a9.y-bA end
end
function G.turn(cW,cb)
local b0=G.look
if(cW or 0)~=0 or(cb or 0)~=0 then G.turnedAt=get_global_timer()end
b0.yaw=J(b0.yaw+(cW or 0))b0.pitch=OF.util.clamp(J(b0.pitch+(cb or 0)),-T,T)return true
end
G.look_signs=function()
local F=OF.camfeel
local e8=(F~=nil and type(F.sign_x)=="function")and F.sign_x()or 1
local e9=(F~=nil and type(F.sign_y)=="function")and F.sign_y()or 1
return e8,e9
end
local function aS(m)
local cX=OF.input.DEVICE_DEAD or 30
local eB,eC=G.look_signs()if not OF.input.arrows_are_keys(m)then
local x=a7/64
local y=a8/64
if math.abs(a7)>cX or math.abs(a8)>cX then
G.turn(x*ai*eB,y*ai*eC)return
end
end
local bk,aJ=0,0
if OF.input.held(L_CBUTTONS)then bk=bk-ai end
if OF.input.held(R_CBUTTONS)then bk=bk+ai end
if OF.input.held(U_CBUTTONS)then aJ=aJ+ai end
if OF.input.held(D_CBUTTONS)then aJ=aJ-ai end
if bk~=0 or aJ~=0 then G.turn(bk*eB,aJ*eC)end
end
G.look_step=aS
function G.get_behind()if G.free then return false,"Nobody is being watched."end
local eD=OF.util.local_from_global(G.target)
local t=eD~=nil and gMarioStates[eD]or nil
if t==nil then return false,"Nobody is being watched."end
G.look.yaw=J(t.faceAngle.y or 0)return true
end
function G.step_range(delta)delta=delta or 1
if G.free then
G.pace=((G.pace-1+delta)%#ae)+1
if OF.util.asks(OF.util,"store_integer")then
OF.util.store_integer(G.PACE_STORE,G.pace)end
return true
end
G.dist=((G.dist-1+delta)%#P)+1
if OF.util.asks(OF.util,"store_integer")then
OF.util.store_integer(G.DIST_STORE,G.dist)end
return true
end
function G.chase_range()return P[G.dist]or P[2]end
function G.fly_pace()return ae[G.pace]or ae[3]end
function G.chase_steps()
local out={}for i,one in ipairs(P)do out[i]=one end
return out
end
function G.fly_steps()
local out={}for i,one in ipairs(ae)do out[i]=one end
return out
end
function G.fly_pace_top()
local top=0
for _,one in ipairs(ae)do
if one>top then top=one end
end
return top
end
function G.snap_distance()return ch
end
function G.fly_sprint()return a5
end
function G.stop()if not G.can_stop()then return end
G.target=nil
G.flyFrom,G.zView=nil,nil
G.pov_lens(false)G.free=false
G.eye=nil
G.anchor=nil
G.auto=false
G.role=nil
G.waited=0
G.directorView=nil
G.forget_follow()G.forget_views()if OF.util.asks(OF.onlook,"on_stop")then OF.onlook.on_stop()end
local b1=release()
local area=gMarioStates[0]~=nil and gMarioStates[0].area or nil
if b1 and area~=nil and area.camera~=nil then
OF.util.optional("soft_reset_camera",nil,area.camera)end
OF.util.publish_row(0,"ofSpectating",false)O(false)
local m=gMarioStates[0]if m~=nil then
if m.marioObj~=nil then
m.marioObj.header.gfx.node.flags=bR(m.marioObj.header.gfx.node.flags,aN)end
set_mario_action(m,ACT_FREEFALL,0)end
G.go_home()if OF.util.asked_in_chat()then
OF.util.chat("Stopped spectating.")end
end
local b2=6*30
local bH=1
local aX=0
local b3={}
local function a1(ba)
local score=0
local t=gMarioStates[ba]if t==nil then return 0 end
if G.DOING~=nil and t.action~=nil and G.DOING[t.action]~=nil then
score=score+3
end
local was=b3[ba]if was~=nil then
local dx,dy,dz=t.pos.x-was.x,t.pos.y-was.y,t.pos.z-was.z
local moved=math.sqrt(dx*dx+dy*dy+dz*dz)score=score+math.min(moved/20,2)end
return score
end
G.interest=function(b4)return a1(b4)end
local function aq()for _,entry in ipairs(OF.util.connected_players())do
local t=gMarioStates[entry.localIndex]if t~=nil then
local was=b3[entry.localIndex]if was==nil then
was={}b3[entry.localIndex]=was
end
was.x,was.y,was.z=t.pos.x,t.pos.y,t.pos.z
end
end
end
function G.candidates()
local list=G.watchable()if G.role==nil or G.role==""then return list end
local kept={}for _,eE in ipairs(list)do
local eF=OF.util.local_from_global(eE)if eF~=nil and OF.util.asks(OF.gamemodes,"role")and OF.gamemodes.role(eF)==G.role then
table.insert(kept,eE)end
end
return kept
end
local function cc()if aX>0 then
aX=aX-1
return
end
aX=b2
local best,aT=nil,-1
for _,eG in ipairs(G.candidates())do
local eH=OF.util.local_from_global(eG)if eH~=nil then
local score=a1(eH)if score>aT then best,aT=eG,score end
end
end
if best==nil then return end
if best==G.target then return end
if G.target~=nil then
local eI=OF.util.local_from_global(G.target)if eI~=nil and aT<=a1(eI)+bH then return end
end
ad(best)end
local function bn()if G.role==nil or G.role==""then return end
if not OF.util.asks(OF.gamemodes,"role")then return end
if G.target~=nil then
local eJ=OF.util.local_from_global(G.target)if eJ~=nil and OF.gamemodes.role(eJ)==G.role then return end
end
local list=G.candidates()if#list==0 then return end
if list[1]==G.target then return end
ad(list[1])end
function G.watch_role(role)if not OF.util.asks(OF.gamemodes,"with_role")then
return false,"There is no round to take sides in."end
if role==nil or role==""then
G.role=nil
return true
end
local was=G.role
G.role=role
if#G.candidates()==0 then
G.role=was
return false,"Nobody in the round has that job."end
bn()return true
end
local bb=15*30
local a2=false
function G.covers_hud()return G.is_active()end
G.STALE_FRAMES=30
local aA=0
G.DEATH_CUTSCENES={}for _,name in ipairs({"CUTSCENE_STANDING_DEATH","CUTSCENE_DEATH_ON_STOMACH","CUTSCENE_DEATH_ON_BACK","CUTSCENE_QUICKSAND_DEATH","CUTSCENE_WATER_DEATH","CUTSCENE_SUFFOCATION_DEATH","CUTSCENE_NONPAINTING_DEATH","CUTSCENE_DEATH_EXIT"})do
local v=rawget(_G,name)if type(v)=="number"then G.DEATH_CUTSCENES[v]=true end
end
function G.calm_own_death()
local m=gMarioStates[0]if m==nil or m.area==nil then return false end
if not(G.is_active()or G.body_kept(0))then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then return false end
local bE=false
local cC=m.area.camera
if cC~=nil and G.DEATH_CUTSCENES[cC.cutscene]then
cC.cutscene=0
OF.util.optional("play_cutscene",nil,cC)bE=true
end
local L=gLakituState
local aL=L~=nil and L.shakeMagnitude or nil
if aL~=nil and(aL.x~=0 or aL.y~=0 or aL.z~=0)then
aL.x,aL.y,aL.z=0,0,0
bE=true
end
return bE
end
local function update()
OF.util.cover_game_hud("spectate",G.covers_hud())G.calm_own_death()G.pov_send()G.pov_step()if not G.pov_wanted()then G.pov_lens(false)end
if G.is_active()and not G.is_spectating(0)and not G.body_kept(0)then
aA=aA+1
if aA>=G.STALE_FRAMES then
aA=0
G.target,G.free,G.eye,G.anchor=nil,false,nil,nil
G.flyFrom,G.zView,G.home=nil,nil,nil
G.pov_lens(false)O(false)release()return
end
else
aA=0
end
if G.is_active()then
local taken,why=ah()if taken then
G.stop()if not a2 then
a2=true
OF.util.report(false,why)end
return
end
end
a2=false
if G.free then
local m=gMarioStates[0]
local at=G.anchor
if m~=nil and at~=nil then
m.pos.x,m.pos.y,m.pos.z=at.x,at.y,at.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
if m.marioObj~=nil then vec3f_copy(m.marioObj.header.gfx.pos,m.pos)end
end
cq()aq()
local eK,py,fa,fc,fd,fe=G.shot()if eK==nil then release()else bZ(eK,py,fa,fc,fd,fe)end
return
end
if G.is_active()then
bn()if G.auto then
if OF.util.asks(OF.onlook,"director_step")then OF.onlook.director_step()else cc()end
end
end
aq()if G.target==nil then
release()return
end
local cr=OF.util.local_from_global(G.target)if cr==nil then
local list=G.candidates()if(G.auto or G.role~=nil)and#list>0 then
ad(list[1])return
end
OF.notify.show("The player you were watching left","warn",5)G.stop()return
end
if OF.util.asks(OF.groups,"same")and not OF.groups.same(cr,0)then
local list=G.candidates()if(G.auto or G.role~=nil)and#list>0 and list[1]~=G.target then
ad(list[1])return
end
OF.notify.show("Cannot reach the player you were watching","warn",5)G.stop()return
end
local me=gNetworkPlayers[0]
local them=gNetworkPlayers[cr]if me.currLevelNum~=them.currLevelNum or me.currAreaIndex~=them.currAreaIndex
or(me.currActNum or 0)~=(them.currActNum or 0)then
if G.body_kept(0)then
if G.cover_for(cr)then return end
G.waiting=cr
G.hold_still(true)return
end
release()G.waited=G.waited+1
if G.waited>bb then
local list=G.candidates()if(G.auto or G.role~=nil)and#list>0
and list[1]~=G.target then
ad(list[1])return
end
OF.notify.show("Cannot reach the player you were watching","warn",5)G.stop()return
end
if OF.net.pendingTarget==nil then OF.net.teleport_to(G.target)end
return
end
if not them.currPositionValid then
G.hold_still(false)return
end
G.waited=0
G.waiting=nil
G.back_from_cover(cr)
local m=gMarioStates[0]
local t=gMarioStates[cr]if m==nil or t==nil then
release()return
end
local skip=G.body_kept(0)if not skip and G.riding()and not G.roomy(me.currLevelNum,t)then
local dx,dz=m.pos.x-t.pos.x,m.pos.z-t.pos.z
local dy=m.pos.y-(t.pos.y+X)skip=dx*dx+dz*dz<aK*aK and math.abs(dy)<aK
end
if not skip then
m.pos.x=t.pos.x
m.pos.y=t.pos.y+X
m.pos.z=t.pos.z
end
if not G.body_kept(0)then
m.vel.x=0
m.vel.y=0
m.vel.z=0
m.forwardVel=0
m.faceAngle.y=t.faceAngle.y
if m.marioObj~=nil then vec3f_copy(m.marioObj.header.gfx.pos,m.pos)end
end
local ec,py,ff,fg,fh,fi=G.shot()if ec==nil then G.hold_still(false)else bZ(ec,py,ff,fg,fh,fi)end
G.pov_lens(ec~=nil and G.povFov~=nil)end
G.coverFor=nil
function G.cover_for(fj)
local me=gNetworkPlayers[0]if me==nil then return false end
for _,eM in ipairs(G.watchable())do
local i=OF.util.local_from_global(eM)
local dl=i~=nil and gNetworkPlayers[i]or nil
if dl~=nil and i~=fj and dl.currLevelNum==me.currLevelNum and dl.currAreaIndex==me.currAreaIndex
and(dl.currActNum or 0)==(me.currActNum or 0)then
if G.coverFor==nil then G.coverFor=G.target end
ad(eM)return true
end
end
return false
end
function G.back_from_cover(ft)
local want=G.coverFor
if want==nil or want==G.target then G.coverFor=nil return false end
local wi=OF.util.local_from_global(want)
local me,dm=gNetworkPlayers[0],wi~=nil and gNetworkPlayers[wi]or nil
if dm==nil or not dm.connected then G.coverFor=nil return false end
if dm.currLevelNum==me.currLevelNum and dm.currAreaIndex==me.currAreaIndex then
G.coverFor=nil
ad(want)return true
end
return false
end
function G.view_yaw()return J(G.look.yaw+0x8000)end
function G.riding()
local bF=OF.together
if not OF.util.asks(bF,"crewing")then return false end
local cY=bF.crewing(0)return cY~=nil and G.target==cY
end
G.ENTRY={}for _,dA in ipairs({ACT_SPAWN_SPIN_AIRBORNE or 0,ACT_SPAWN_SPIN_LANDING or 0,ACT_SPAWN_NO_SPIN_AIRBORNE or 0,ACT_SPAWN_NO_SPIN_LANDING or 0,ACT_TELEPORT_FADE_IN or 0,ACT_EMERGE_FROM_PIPE or 0,ACT_WARP_DOOR_SPAWN or 0,ACT_EXIT_AIRBORNE or 0,ACT_FALLING_EXIT_AIRBORNE or 0,ACT_SPECIAL_EXIT_AIRBORNE or 0,ACT_DEATH_EXIT or 0})do
if dA~=0 then G.ENTRY[dA]=true end
end
local function aH(m)if not G.is_active()then return end
if m.playerIndex~=0 then return end
if G.riding()then
O(true)
local aU=OF.util.menu_has_screen()a7=(not aU)and(m.controller.extStickX or 0)or 0
a8=(not aU)and(m.controller.extStickY or 0)or 0
if not aU then
aS(m)if OF.util.asks(OF.onlook,"mouse_look")then OF.onlook.mouse_look(G.turn)end
OF.input.poll(m)if OF.input.pressed(R_TRIG)then
G.step_range(1)if OF.util.asks(OF.together,"ask_zoom")then OF.together.ask_zoom()end
end
end
return
end
local av=OF.util.menu_has_screen()aQ=(not av)and(m.controller.stickX or 0)or 0
aR=(not av)and(m.controller.stickY or 0)or 0
a7=(not av)and(m.controller.extStickX or 0)or 0
a8=(not av)and(m.controller.extStickY or 0)or 0
OF.input.freeze(m)if G.ENTRY[m.action]then set_mario_action(m,ACT_FREEFALL,0)end
if not av then
aS(m)if OF.util.asks(OF.onlook,"mouse_look")then OF.onlook.mouse_look(G.turn)end
G.read_pad(m)end
if G.body_kept(0)then
if G.borrowed then O(false)end
return
end
O(true)end
G.REPLAY_HOLD=15
G.STOP_HOLD=30
function G.button_stops()return G.can_stop()and not G.round_only()and not G.riding()end
local ay,aB=-1,false
local ak,aw=-1,false
function G.stop_hold()if ak<=0 or aw or not G.button_stops()then return nil end
return math.min(1,ak/G.STOP_HOLD)end
function G.read_pad(m)
local ax=OF.util.asks(OF.onlook,"list_open")and OF.onlook or nil
if ax~=nil and ax.list_open()then
ay,aB=-1,false
ak,aw=-1,false
ax.list_input(m,aQ,aR)return
end
local dn=Y_BUTTON~=nil and G.button_stops()
local cs=false
if dn then
if OF.input.pressed(Y_BUTTON)then ak,aw=0,false end
if ak>=0 and OF.input.held(Y_BUTTON)then
ak=ak+1
if ak==G.STOP_HOLD and not aw then
aw=true
G.stop()ak=-1
return
end
elseif ak>=0 then
cs=not aw
ak,aw=-1,false
end
else
ak,aw=-1,false
cs=Y_BUTTON~=nil and OF.input.pressed(Y_BUTTON)end
if OF.input.pressed(Z_TRIG)then OF.util.report(G.cycle_camera())end
if G.free then
ay,aB=-1,false
if OF.input.pressed(B_BUTTON)then G.step_range(1)end
else
if OF.input.pressed(B_BUTTON)then ay,aB=0,false end
if ay>=0 and OF.input.held(B_BUTTON)then
ay=ay+1
if ay==G.REPLAY_HOLD and not aB then
aB=true
if ax~=nil then OF.util.report(ax.instant_replay())end
end
elseif ay>=0 then
if not aB then G.step_range(1)end
ay,aB=-1,false
end
if OF.input.pressed(R_TRIG)then G.step(1)end
if OF.input.pressed(L_TRIG)then G.step(-1)end
if OF.input.pressed(A_BUTTON)then G.get_behind()end
local dp=OF.util.asks(OF.quickchat,"may")and OF.quickchat.may()if X_BUTTON~=nil and not dp and OF.input.pressed(X_BUTTON)then
OF.util.report(G.cycle_view())end
if cs then
OF.util.report(G.set_auto(not G.auto))end
end
if ax~=nil then
if OF.input.pressed(U_JPAD)then ax.open_list()end
if OF.input.pressed(D_JPAD)then ax.cycle_detail()end
end
end
G.DOING={}
local cD=G.DOING
local function says(cd,cZ)if cd==nil then return end
cD[cd]=cZ
end
says(ACT_BUBBLED,"down")says(ACT_STAR_DANCE_EXIT,"taking a star")says(ACT_DROWNING,"drowning")says(ACT_BURNING_GROUND,"on fire")says(ACT_BURNING_JUMP,"on fire")says(ACT_SHOCKED,"shocked")says(ACT_STANDING_DEATH,"dying")says(ACT_DEATH_ON_BACK,"dying")says(ACT_DEATH_ON_STOMACH,"dying")says(ACT_QUICKSAND_DEATH,"dying")says(ACT_ELECTROCUTION,"dying")says(ACT_SUFFOCATION,"dying")
local function dq(b5)
local t=gMarioStates[b5]if t==nil or t.action==nil then return"somewhere"end
local named=cD[t.action]if named~=nil then return named end
if OF.util.has_flag(t.action,ACT_FLAG_ON_POLE)then return"on a pole"end
if OF.util.has_flag(t.action,ACT_FLAG_HANGING)then return"hanging on"end
if OF.util.has_flag(t.action,ACT_FLAG_SWIMMING)then return"swimming"end
if OF.util.has_flag(t.action,ACT_FLAG_RIDING_SHELL)then return"on a shell"end
local group=OF.util.action_group(t.action)if group==OF.util.action_group(ACT_GROUP_SUBMERGED)then return"underwater"end
if group==OF.util.action_group(ACT_GROUP_AIRBORNE)then return"in the air"end
if group==OF.util.action_group(ACT_GROUP_MOVING)then return"running"end
if group==OF.util.action_group(ACT_GROUP_STATIONARY)then return"standing"end
if group==OF.util.action_group(ACT_GROUP_CUTSCENE)then return"in a cutscene"end
if group==OF.util.action_group(ACT_GROUP_OBJECT)then return"grappling"end
return"climbing"end
G.doing=dq
local function c_(b6)
local t=gMarioStates[b6]if t==nil or t.health==nil or t.health<=0 then return 0 end
return math.min(math.floor(t.health/0x100),8)end
function G.watchers()
local count=0
for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=0 and G.is_spectating(entry.localIndex)then
count=count+1
end
end
return count
end
local function bd(notes)
local parts={}if G.riding()then
parts[1]=OF.lang.t("Players page   -   Stop steering")elseif G.button_stops()then
notes.stopRow={{G.KEYS.Y,OF.lang.t("hold: stop spectating")}}return
else
parts[1]=OF.lang.t("Travel   -   Stop spectating")end
local leave=OF.util.asks(OF.outseat,"leave_hint")and OF.outseat.leave_hint()if leave~=nil and leave~=false then parts[2]=leave end
notes.wayOut=parts
end
local function aY(notes)if G.driving()then return end
notes[#notes+1]={text=OF.lang.t("the game has the camera for a moment"),tone="warn"}end
local bI=150
local az=0
local a3=nil
local function aV()
local c0=tostring(G.free).."\31"..tostring(G.target)if c0~=a3 then
a3=c0
az=bI
end
if az>0 then az=az-1 end
return az>0
end
function G.forget_hints()az,a3=0,nil
return true
end
G.KEYS={L={pad="L",key="L"},R={pad="R",key="R"},A={pad="A",key="Jump"},B={pad="B",key="Punch"},Z={pad="Z",key="Crouch"},C={pad="C",key="Camera"},STICK={pad="STICK",key="Move"},X={pad="X",key="X"},Y={pad="Y",key="Y"},UP={pad="DPAD",padText="^",key="D^"},DOWN={pad="DPAD",padText="v",key="Dv"},}
function G.legend(kind,c1)
local K=G.KEYS
if kind=="steer"then
return{{{K.STICK,OF.lang.t("drive their Mario")}},{{K.R,OF.lang.t("zoom")},{K.C,OF.lang.t("look")}}}end
if kind=="free"then
return{{{K.STICK,OF.lang.t("move")},{K.L,OF.lang.t("down")},{K.R,OF.lang.t("up")},{K.A,OF.lang.t("faster")}},{{K.B,OF.lang.t("speed")},{K.C,OF.lang.t("look")},{K.Z,OF.lang.t("back to a player")}}}end
local low={}if c1 then
low[#low+1]={K.L,OF.lang.t("previous")}low[#low+1]={K.R,OF.lang.t("next")}end
low[#low+1]={K.A,OF.lang.t("get behind")}low[#low+1]={K.Z,OF.lang.t(G.view_now()~="eyes"and G.view_allowed("eyes")and"their view"or"free camera")}return{low,{{K.B,OF.lang.t("zoom, hold: replay")},{K.X,OF.lang.t("view")},{K.Y,OF.lang.t("director")},{K.UP,OF.lang.t("players")}}}end
G.CARD={width=460,pad=12,gap=6,chip=22}G.layout=nil
local function bo(c)
local H=OF.hud
if H==nil then return end
local eN,sh=H.screen()
local fu=G.CARD
local fk=math.floor(255*math.max(0,math.min(1,c.alpha or 1)))if fk<=0 then return end
local c2,c3=H.MARGIN,eN-H.MARGIN
if OF.util.asks(OF.onlook,"column")then c2,c3=OF.onlook.column(eN,sh)end
G.layout=OF.edgeend.spectate_card(c,c2,c3,G.KEYS)return
end
local aC={}
local function bp(cE,row)if row==nil then return cE end
for i=#aC,1,-1 do aC[i]=nil end
aC[1]=row
for i,r in ipairs(cE or{})do aC[i+1]=r end
return aC
end
local function bf()
local notes={}
local me=gNetworkPlayers[0]
local where=me~=nil and OF.util.level_name(me.currLevelNum,me.currAreaIndex)or nil
aY(notes)bd(notes)bo({alpha=OF.util.asks(OF.onlook,"card_alpha")and OF.onlook.card_alpha()or 1,kind=OF.lang.t("FREE CAMERA"),name=OF.lang.t("Free camera"),colour="gold",line=OF.lang.fill("over @",where or OF.lang.t("somewhere")),notes=notes,wayOut=notes.wayOut,hints=bp(aV()and G.legend("free")or nil,notes.stopRow),stopHold=notes.stopRow~=nil and G.stop_hold()or nil,})end
local aZ={}
function G.steer_label(name)
local H=OF.hud
if H==nil then return nil end
local fl,fm=H.screen()
local text=OF.lang.fill("Steering: @",name or"")
local tw,th=H.measure(text,"body")tw,th=tw or 120,th or 16
local ed,ee=14,7
local w,h=math.floor(tw+ed*2+0.5),math.floor(th+ee*2+0.5)
local x,y=math.floor((fl-w)/2+0.5),math.floor(fm-H.MARGIN-h-8+0.5)H.plate(x,y,w,h,{strip="accent"})H.text_in(text,x+3,y,w-3,h,"body","ink")return x,y,w,h
end
local function aM()if OF.util.menu_has_screen()then return end
if G.target~=nil and not G.free and G.riding()then
G.layout=nil
local eO=OF.util.local_from_global(G.target)
local them=eO~=nil and gNetworkPlayers[eO]or nil
G.steer_label(OF.util.name_safe(tostring(them~=nil and them.name or"")))return
end
if G.free then
bf()return
end
if G.target==nil then return end
local li=OF.util.local_from_global(G.target)if li==nil then return end
local me=gNetworkPlayers[0]
local them=gNetworkPlayers[li]
local cF=them~=nil and me~=nil and OF.groups.beside(li)
local r,g,b=OF.util.player_color(li)
local c4={OF.hud.readable(r or 255,g or 255,b or 255)}
local ce=nil
if cF then
local wv=c_(li)
local ct="good"if wv<=4 then ct="bad"elseif wv<8 then ct="warn"end
local b7=aZ[wv]if b7==nil then b7=OF.lang.fill("health @/8",tostring(wv));aZ[wv]=b7 end
ce={text=b7,tone=ct}end
local role=nil
if OF.util.asks(OF.gamemodes,"role")then
local cu=OF.gamemodes.role(li)if type(cu)=="string"and cu~=""then role=string.upper(cu)end
end
local line
if not cF then
line=OF.lang.t("catching up with them")else
local where=them~=nil and OF.util.level_name(them.currLevelNum,them.currAreaIndex)or nil
line=where
end
local notes={}aY(notes)
local aW=nil
if G.role~=nil and G.auto then
aW=OF.lang.fill("following the @, picking for itself",G.role)elseif G.role~=nil then
aW=OF.lang.fill("following the @",G.role)elseif G.auto then
aW=OF.lang.t("picking for itself")end
if aW~=nil then notes[#notes+1]={text=aW,tone="warn"}end
local bg=G.riding()
local bq=aV()if bq and not bg then
local cf=G.watchers()if cf>0 and not(OF.util.asks(OF.onlook,"shows")and not OF.onlook.shows("watchers",li))then
notes[#notes+1]={text=OF.lang.fill("@ other(s) are watching too",tostring(cf)),tone="mute"}end
end
bd(notes)
local bQ=#G.watchable()>1
if OF.util.asks(OF.onlook,"card_notes")then OF.onlook.card_notes(notes,li)end
bo({alpha=OF.util.asks(OF.onlook,"card_alpha")and OF.onlook.card_alpha()or 1,kind=bg and OF.lang.t("STEERING")or OF.lang.t("SPECTATING"),index=li,name=OF.util.name_safe(tostring(them~=nil and them.name or"")),colour=c4,role=role,health=ce,line=line,notes=notes,wayOut=notes.wayOut,chips=bQ and not bg,hints=bp(bq and G.legend(bg and"steer"or"watch",bQ)or nil,notes.stopRow),stopHold=notes.stopRow~=nil and G.stop_hold()or nil,})end
function G.set_auto(on)if not on then
G.auto=false
return true
end
if#G.watchable()==0 then
return false,"There is nobody to watch."end
G.auto=true
return true
end
G.update_frame=update
hook_event(HOOK_UPDATE,update)hook_event(HOOK_BEFORE_MARIO_UPDATE,aH,OF.LOCAL_MARIO)hook_event(HOOK_MARIO_UPDATE,aO)
local function aE()G.pov_snap()
local H=OF.hud
local c5=H~=nil and type(H.hold_round)=="function"and type(H.round_held)=="function"and not H.round_held()if c5 then H.hold_round(true)end
local fo=OF.onlook
local ok,c6,dB,c7=true,nil,true,nil
if not OF.util.asks(fo,"open_pass")then
ok,c6=pcall(aM)else
fo.open_pass()ok,c6=pcall(aM)fo.close_pass()if OF.util.asks(OF.onlook,"render")then dB,c7=pcall(OF.onlook.render)end
end
if c5 then H.hold_round(false)end
if not ok then error(c6)end
if not dB then error(c7)end
end
hook_event(HOOK_ON_HUD_RENDER,aE,{group="any"})G.render_hud_pass=aE
G.render_hud=aM
hook_event(HOOK_ON_NAMETAGS_RENDER,function(a_)if G.is_spectating(a_)then return{name=""}end
if OF.util.asks(OF.replay,"blanks_tags")and OF.replay.blanks_tags()then return{name=""}end
if OF.groups.hides_body(a_)then
return{name=""}end
end)hook_event(HOOK_ON_DEATH,function(m)if m==nil or m.playerIndex~=0 then return end
if G.parks_body(m)then return false end
end)
function G.parks_body(m)return m~=nil and m.playerIndex==0 and G.is_active()and not G.body_kept(0)end
hook_event(HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,function(m)if G.parks_body(m)then return false end
end)
function G.toggle(bJ)if G.is_active()then
G.stop()else
G.start(bJ)end
end
