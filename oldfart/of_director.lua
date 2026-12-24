OF=OF or{}
OF.director=OF.director or{}
local G=OF.director
G.JUMP=900
G.EASE_POS=0.22
G.EASE_FOCUS=0.35
G.ESTABLISH_FRAMES=45
G.WINNER_FRAMES=84
G.ORBIT_PER_FRAME=math.floor(20/360*65536/30)G.DUEL_FRAMES=150
G.DUEL_HEIGHT=300
G.DUEL_SPREAD=1.5
G.DUEL_LEAST=700
G.HUD_HOLDER="director"
local ao,ap=0.3,0.3
local aq,av=0.8,0.3
local J={shot=nil,holding=false,lastState=nil,established=false,crowned=false}G.state=J
G.restored=0
G.started=0
local function fold(a)a=math.floor(a+0.5)%65536
if a>=32768 then a=a-65536 end
return a
end
G.fold=fold
local function a5(a)return a*math.pi/32768 end
function G.along(x,y,z,aQ,a2,yaw)
local p,w=a5(a2),a5(yaw)return x+aQ*math.cos(p)*math.sin(w),y+aQ*math.sin(p),z+aQ*math.cos(p)*math.cos(w)end
function G.yaw_to(bK,bL,bM,bN)return fold(math.atan(bM-bK,bN-bL)*32768/math.pi)end
function G.ease(u)if u<=0 then return 0 end
if u>=1 then return 1 end
return u*u*(3-2*u)end
local function cr(p0,p1,p2,bo,t)
local t2,t3=t*t,t*t*t
return 0.5*((2*p1)+(-p0+p2)*t+(2*p0-5*p1+4*p2-bo)*t2+(-p0+3*p1-3*p2+bo)*t3)end
function G.spline(points,u)
local n=#points
if n==0 then return nil end
if n==1 then return points[1].x,points[1].y,points[1].z end
local aw,total={},0
for i=1,n-1 do
local a,b=points[i],points[i+1]
local d=math.sqrt((b.x-a.x)^2+(b.y-a.y)^2+(b.z-a.z)^2)aw[i]=d
total=total+d
end
if total<=0 then return points[1].x,points[1].y,points[1].z end
local want=OF.util.clamp(u,0,1)*total
local i=1
while i<n-1 and want>aw[i]do
want=want-aw[i]i=i+1
end
local t=aw[i]>0 and OF.util.clamp(want/aw[i],0,1)or 0
local a7,a8,a9,p3=points[i-1]or points[i],points[i],points[i+1],points[i+2]or points[i+1]return cr(a7.x,a8.x,a9.x,p3.x,t),cr(a7.y,a8.y,a9.y,p3.y,t),cr(a7.z,a8.z,a9.z,p3.z,t)end
local function clear(bO,bP,bQ,bp,py,bq)
local bR=OF.replay
if bR~=nil and type(bR.clear_view)=="function"then return bR.clear_view(bO,bP,bQ,bp,py,bq)end
return bp,py,bq
end
G.clear=clear
local function R(i)
local np,me=gNetworkPlayers[i],gNetworkPlayers[0]if np==nil or me==nil or not np.connected then return false end
if i==0 then return true end
return np.currLevelNum==me.currLevelNum and np.currAreaIndex==me.currAreaIndex
and np.currActNum==me.currActNum
end
G.same_room=R
function G.body(i)if type(i)~="number"or i<0 or not R(i)then return nil end
local m=gMarioStates[i]if m==nil or m.pos==nil then return nil end
return m.pos.x,m.pos.y+90,m.pos.z,m.faceAngle~=nil and m.faceAngle.y or 0
end
function G.seats()
local out={}
local modes=OF.gamemodes
local list=modes~=nil and OF.util.asks(modes,"participants")and modes.participants()or nil
if type(list)=="table"and#list>0 then
for _,e in ipairs(list)do
if R(e.localIndex)then out[#out+1]=e.localIndex end
end
else
for i=0,(MAX_PLAYERS or 16)-1 do
if R(i)then out[#out+1]=i end
end
end
table.sort(out)return out
end
function G.overview(points,yaw)if points==nil then
points={}for _,i in ipairs(G.seats())do
local x,y,z=G.body(i)if x~=nil then points[#points+1]={x=x,y=y,z=z}end
end
end
if#points==0 then return nil end
local x0,y0,z0,x1,z1,ys=math.huge,math.huge,math.huge,-math.huge,-math.huge,0
for _,p in ipairs(points)do
x0,z0,x1,z1=math.min(x0,p.x),math.min(z0,p.z),math.max(x1,p.x),math.max(z1,p.z)y0=math.min(y0,p.y)ys=ys+p.y
end
local cx,cz,cy=(x0+x1)/2,(z0+z1)/2,ys/#points
local aL=math.min(math.max(x1-x0,z1-z0,900),6000)
local ba=aL*0.85+900
local start=yaw or(gLakituState~=nil and gLakituState.yaw~=nil and fold(gLakituState.yaw+0x8000))or 0
return function(t)
local w=fold(start+t*G.ORBIT_PER_FRAME)
local bS,py,bT=G.along(cx,cy,cz,-ba,-0x2A00,w)return bS,py,bT,cx,cy,cz
end,{x=cx,y=cy,z=cz,spread=aL}end
G.ORBIT_STEP,G.ORBIT_TRIES,G.ORBIT_NEAR,G.ORBIT_BEYOND=0x1000,8,180,900
G.ORBIT_STEEP=0.7
G.ORBIT_FAN=0x0E00
G.ORBIT_WAYS={{1,1},{0.75,1},{0.55,1},{0.6,2.2},{0.45,3.2}}
function G.orbit_room(x,y,z,w,back,aR,P)
local br=OF.replay
local sweep=G.ORBIT_PER_FRAME*G.WINNER_FRAMES
local aD,near=1,G.ORBIT_NEAR
for _,part in ipairs({0,0.5,1})do
local ww=fold(w+sweep*part)
local px,py,pz=G.along(x,y+aR,z,back,0,ww)
local full=math.sqrt((px-x)^2+(py-y)^2+(pz-z)^2)if full>0 then
local got=br.sight_free(x,y,z,(px-x)*1.1,(py-y)*1.1,(pz-z)*1.1,P)/1.1
aD=math.min(aD,got/full)end
local nd=G.ORBIT_NEAR
for a=0,7 do
local h=a*0x2000
near=math.min(near,(br.sight_free(px,py,pz,sins(h)*nd*0.8,-nd*0.6,coss(h)*nd*0.8,P)))end
near=math.min(near,(br.sight_free(px,py,pz,0,-nd,0,P)))end
local bU,py,bV=G.along(x,y+aR,z,back,0,w)
local bx,by,bz=x-bU,y-py,z-bV
local aE=math.sqrt(bx*bx+bz*bz)
local ai=G.ORBIT_BEYOND
if aE>0 then
if aR/aE>=G.ORBIT_STEEP then
local k=G.ORBIT_BEYOND/math.sqrt(aE*aE+by*by)
local got,floor=br.sight_free(x,y,z,bx*k,by*k,bz*k,P)if not floor then ai=got end
else
local bb=atan2s(bz,bx)for _,aX in ipairs({0,G.ORBIT_FAN,-G.ORBIT_FAN})do
local h=bb+aX
local want=aX==0 and G.ORBIT_BEYOND or G.ORBIT_BEYOND*2/3
local got=br.sight_free(x,y,z,sins(h)*want,0,coss(h)*want,P)ai=math.min(ai,got*G.ORBIT_BEYOND/want)end
end
end
return aD,near,ai
end
function G.open_orbit_start(x,y,z,default,back,aS)
local bJ=OF.replay
if bJ==nil or type(bJ.sight_free)~="function"or type(bJ.sight_blockers)~="function"then
return default,back,aS
end
local aT=bJ.sight_blockers(x,y,z,back+G.ORBIT_BEYOND)
local best,ax,ay,am=default,back,aS,-math.huge
for step,way in ipairs(G.ORBIT_WAYS)do
local b,l=back*way[1],aS*way[2]for n=0,G.ORBIT_TRIES*2 do
local k=(n==0)and 0 or(((n+1)//2)*((n%2==1)and 1 or-1))
local w=fold(default+k*G.ORBIT_STEP)
local aW,near,aM=G.orbit_room(x,y,z,w,b,l,aT)if aW>=0.99 and near>=G.ORBIT_NEAR-1 and aM>=G.ORBIT_BEYOND-1 then
return w,b,l
end
local score=math.min(aW,1)*3+near/G.ORBIT_NEAR+aM/G.ORBIT_BEYOND-(step-1)*0.05
if score>am+0.01 then best,ax,ay,am=w,b,l,score end
end
end
return best,ax,ay
end
function G.orbit(bd,back,az,at)back,az=back or 620,az or 220
local start=nil
return function(t)
local x,y,z,face
if at~=nil then x,y,z=at()else x,y,z,face=G.body(bd)end
if x==nil then return nil end
if start==nil then
start,back,az=G.open_orbit_start(x,y,z,fold((face or 0)+0x8000-0x1800),back,az)end
local w=fold(start+t*G.ORBIT_PER_FRAME)
local bW,py,bX=G.along(x,y+az,z,back,0,w)return bW,py,bX,x,y,z
end
end
function G.ride(points,aU,aF,aG)aU,aF=aU or 0,aF or 0.08
return function(_,u)
local bf,py,bs=G.spline(points,u)if bf==nil then return nil end
local fx,fy,fz
if aG~=nil then fx,fy,fz=aG.x,aG.y,aG.z
else fx,fy,fz=G.spline(points,math.min(1,u+aF))end
if fx==bf and fz==bs then fz=fz+1 end
return bf,py+aU,bs,fx,fy,fz
end
end
function G.duel_pose(a,b,aH)
local bg,bY,bt=G.body(a)
local bh,by,bu=G.body(b)if bg==nil or bh==nil then return nil end
local mx,my,mz=(bg+bh)/2,(bY+by)/2,(bt+bu)/2
local dx,dz=bh-bg,bu-bt
local aj=math.sqrt(dx*dx+dz*dz)if aj<1 then dx,dz,aj=1,0,1 end
local nx,nz=-dz/aj,dx/aj
aH=aH or 1
local aY=math.max(G.DUEL_LEAST,aj*G.DUEL_SPREAD)return mx+nx*aY*aH,my+G.DUEL_HEIGHT,mz+nz*aY*aH,mx,my,mz
end
function G.duel_shot(a,b)
local aI=nil
return function()if aI==nil then
local bw,_,bZ=G.duel_pose(a,b,1)
local s=gLakituState
aI=1
if bw~=nil and s~=nil and s.pos~=nil then
local qx,_,qz=G.duel_pose(a,b,-1)if(qx-s.pos.x)^2+(qz-s.pos.z)^2<(bw-s.pos.x)^2+(bZ-s.pos.z)^2 then aI=-1 end
end
end
return G.duel_pose(a,b,aI)end
end
local aZ={pos={},focus={},curPos={},curFocus={},goalPos={},goalFocus={}}
local ak=nil
local N={px=0,py=0,pz=0,fx=0,fy=0,fz=0}G.cam=N
local function aN(s)for key,into in pairs(aZ)do
local from=s[key]if from~=nil then into.x,into.y,into.z=from.x,from.y,from.z else into.x=nil end
end
ak=s.yaw
end
local function al(s)for key,from in pairs(aZ)do
local into=s[key]if into~=nil and from.x~=nil then into.x,into.y,into.z=from.x,from.y,from.z end
end
if ak~=nil then s.yaw=ak end
end
local function put(v,x,y,z)if v~=nil then v.x,v.y,v.z=x,y,z end end
local function a3(bi,py,bj,bA,bB,bC,cut)
local s=gLakituState
if s==nil or s.pos==nil then return false end
if not J.holding then
aN(s)cut=true
end
if not cut and(bi-N.px)^2+(py-N.py)^2+(bj-N.pz)^2>G.JUMP^2 then cut=true end
if cut then
N.px,N.py,N.pz,N.fx,N.fy,N.fz=bi,py,bj,bA,bB,bC
else
N.px=N.px+(bi-N.px)*G.EASE_POS
N.py=N.py+(py-N.py)*G.EASE_POS
N.pz=N.pz+(bj-N.pz)*G.EASE_POS
N.fx=N.fx+(bA-N.fx)*G.EASE_FOCUS
N.fy=N.fy+(bB-N.fy)*G.EASE_FOCUS
N.fz=N.fz+(bC-N.fz)*G.EASE_FOCUS
end
put(s.pos,N.px,N.py,N.pz)put(s.curPos,N.px,N.py,N.pz)put(s.goalPos,N.px,N.py,N.pz)put(s.focus,N.fx,N.fy,N.fz)put(s.curFocus,N.fx,N.fy,N.fz)put(s.goalFocus,N.fx,N.fy,N.fz)s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
s.yaw=G.yaw_to(N.fx,N.fz,N.px,N.pz)J.holding=true
if cut then OF.util.optional("skip_camera_interpolation",nil)end
return true
end
local function release()if not J.holding then return false end
J.holding=false
local s=gLakituState
if s==nil then return false end
al(s)s.posHSpeed,s.posVSpeed=ao,ap
s.focHSpeed,s.focVSpeed=aq,av
OF.util.optional("skip_camera_interpolation",nil)return true
end
function G.holds_camera()return J.holding end
function G.active()return J.shot~=nil end
function G.playing(kind)
local s=J.shot
return s~=nil and(kind==nil or s.kind==kind)end
function G.taken(aO)
local u=OF.util
if u.asks(OF.camera,"driving")and OF.camera.driving()then return"photo"end
if u.asks(OF.camera,"lend_live")and OF.camera.lend_live()then return"lent"end
if not aO and u.asks(OF.spectate,"driving")and OF.spectate.driving()then return"spectate"end
if u.asks(OF.replay,"playing")and OF.replay.playing()then return"replay"end
if u.optional("is_transition_playing",false)==true then return"wipe"end
local m=gMarioStates[0]if m~=nil and m.area~=nil and m.area.camera~=nil and(m.area.camera.cutscene or 0)~=0 then
return"cutscene"end
return nil
end
local ad={}for _,name in ipairs({"HUD_DISPLAY_FLAG_LIVES","HUD_DISPLAY_FLAG_COIN_COUNT","HUD_DISPLAY_FLAG_STAR_COUNT","HUD_DISPLAY_FLAG_CAMERA_AND_POWER","HUD_DISPLAY_FLAG_CAMERA","HUD_DISPLAY_FLAG_POWER"})do
if type(_G[name])=="number"then ad[#ad+1]=_G[name]end
end
local aC=false
local function ae(on)if on==aC then return end
aC=on
if not OF.util.asks(OF.util,"hud_hide")then return end
for _,bit in ipairs(ad)do OF.util.hud_hide(bit,G.HUD_HOLDER,on)end
end
function G.play(U,force)if type(U)~="table"or type(U.pose)~="function"then return false,"no pose"end
local why=G.taken(U.overWatch==true)if why~=nil then return false,why end
if J.shot~=nil and not force and J.shot.kind~=U.kind then return false,"another shot"end
U.t=0
U.frames=math.max(1,math.floor(tonumber(U.frames)or 60))J.shot=U
G.started=G.started+1
return true
end
function G.stop()
local was=J.shot~=nil or J.holding
J.shot=nil
release()ae(false)return was
end
function G.yield()if J.shot==nil then return false end
return G.stop()end
function G.wants_eyes_off()return J.shot~=nil
end
G.ROUND_SHOTS={establish=true,winner=true,duelcam=true}
function G.frame()
local O=J.shot
if O==nil then
release()ae(false)return false
end
if G.taken(O.overWatch==true)~=nil then return G.stop()end
if G.ROUND_SHOTS[O.kind]and OF.groups~=nil and not OF.groups.sees_round(0)then
return G.stop()end
local m=gMarioStates[0]if O.skip~=false and m~=nil and m.controller~=nil and not OF.util.menu_has_screen()and(OF.util.has_flag(m.controller.buttonPressed or 0,B_BUTTON)or OF.util.has_flag(m.controller.buttonPressed or 0,A_BUTTON))then
return G.stop()end
if O.t>=O.frames then return G.stop()end
if gFirstPersonCamera~=nil and gFirstPersonCamera.enabled==true then
O.t=O.t+1
return false
end
local t=O.t
local u=G.ease(t/O.frames)
local ok,a4,py,bk,bD,bE,bF,cut=pcall(O.pose,t,u)if not ok or a4==nil then return G.stop()end
if O.walls~=false then a4,py,bk=clear(bD,bE,bF,a4,py,bk)end
a3(a4,py,bk,bD,bE,bF,cut==true)if O.hud~=false then ae(true)end
O.t=O.t+1
return true
end
local function inside()return OF.groups.sees_round(0)end
local function ag()
local modes=OF.gamemodes
return modes~=nil and OF.util.asks(modes,"current")and modes.current()or nil
end
G.OWN_CAMERA={skyaces=true,camohunt=true,downhill=true,flood=true,lasttile=true,hexheat=true,manhunt=true,turbosoccer=true,breakthrough=true,rimrush=true,shellpuck=true}
function G.establish()
local mode=ag()if mode==nil or mode.flyover==false or G.OWN_CAMERA[mode.key]then
return false,"the mode has its own opening"end
if not inside()then return false,"not taking part"end
if type(mode.openingShot)=="function"then
local ok,ah=pcall(mode.openingShot)if ok and type(ah)=="table"and type(ah.pose)=="function"then
ah.kind="establish"ah.bars=ah.bars~=false
ah.hud=false
return G.play(ah)end
end
local aA,aV
if type(mode.flyoverPoints)=="function"then
local ok,a6=pcall(mode.flyoverPoints)if ok and type(a6)=="table"then aA,aV=G.overview(a6)end
end
if aA==nil then aA,aV=G.overview()end
if aA==nil then return false,"nobody to show"end
local name=mode.name~=nil and OF.lang.t(mode.name)or nil
return G.play({kind="establish",frames=G.ESTABLISH_FRAMES,pose=aA,caption=name,bars=true,hud=false,info=aV})end
function G.crown()
local mode=ag()if mode==nil or mode.winnerCam==false then return false,"the mode has none"end
if not inside()then return false,"not taking part"end
local bn=OF.replay
if bn~=nil and OF.util.asks(bn,"playing")and bn.playing()then return false,"the replay has it"end
local pick=nil
if type(mode.winnerShot)=="function"then
local ok,a_=pcall(mode.winnerShot)if ok then pick=a_ end
end
if pick==nil and bn~=nil and OF.util.asks(bn,"decider")then pick=bn.decider()end
local T
if type(pick)=="table"and type(pick.pose)=="function"then
T=pick
T.kind="winner"T.frames=T.frames or G.WINNER_FRAMES
elseif type(pick)=="number"and G.body(pick)~=nil then
local bG=gNetworkPlayers[pick]T={kind="winner",frames=G.WINNER_FRAMES,pose=G.orbit(pick),caption=bG~=nil and OF.util.plain(bG.name)or nil,seat=pick}end
if T==nil then return false,"nobody to show"end
T.bars=T.bars~=false
T.overWatch=true
return G.play(T,true)end
G.DUEL_MODES={laststanding=true,knockout=true,sumo=true}
local function X(i)
local bH=gNetworkPlayers[i]if bH==nil or not bH.connected then return false end
local modes=OF.gamemodes
local role=modes.role(i)return role~=""and role~=modes.WAITING and modes.OUT_ROLES[role]~=true
end
function G.watch_duel()
local modes=OF.gamemodes
if modes==nil or not OF.util.asks(modes,"state")then return false end
local mode=ag()if modes.state()~=modes.ACTIVE or mode==nil or not G.DUEL_MODES[mode.key]then
J.duelLeft=nil
if J.shot~=nil and J.shot.kind=="duelcam"then G.stop()end
return false
end
local left,a,b=0,nil,nil
for i=0,(MAX_PLAYERS or 16)-1 do
if X(i)then
left=left+1
if a==nil then a=i elseif b==nil then b=i end
end
end
local was=J.duelLeft
J.duelLeft=left
local aJ=J.shot
if aJ~=nil and aJ.kind=="duelcam"and not(X(aJ.a)and X(aJ.b))then
G.stop()end
if was==nil or was<=2 or left~=2 then return false end
if a==0 or b==0 or not inside()then return false end
local bI=OF.teams
if OF.util.asks(bI,"in_play")and bI.in_play()and OF.util.asks(bI,"of")and bI.of(a)==bI.of(b)then
return false
end
if G.body(a)==nil or G.body(b)==nil then return false end
return G.play({kind="duelcam",frames=G.DUEL_FRAMES,pose=G.duel_shot(a,b),caption=OF.lang.t("LAST 2"),bars=true,overWatch=true,a=a,b=b})end
function G.watch_round()
local modes=OF.gamemodes
if modes==nil or not OF.util.asks(modes,"state")then return end
local now=modes.state()if now==J.lastState then return end
local was=J.lastState
J.lastState=now
if now==modes.COUNTDOWN then
G.establish()elseif now==modes.MOMENT and was==modes.ACTIVE then
J.crownAt=2
elseif now~=modes.MOMENT and now~=modes.ACTIVE then
if J.shot~=nil and(J.shot.kind=="winner"or J.shot.kind=="establish")then G.stop()end
end
if now==modes.ACTIVE and J.shot~=nil and J.shot.kind=="establish"then G.stop()end
end
local function update()if not J.rowIn then G.register_row()end
G.watch_round()G.watch_duel()if J.crownAt~=nil then
J.crownAt=J.crownAt-1
if J.crownAt<=0 then
J.crownAt=nil
G.crown()end
end
G.frame()end
G.BAR=0.085
G.CAPTION_TONE={255,255,255}
function G.hud()
local aa=J.shot
if aa==nil or aa.bars==false then return false end
local H=OF.hud
if H==nil or not OF.util.asks(H,"screen")then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local sw,sh=H.screen()
local k=math.min(1,aa.t/8,(aa.frames-aa.t)/8)if k<=0 then return false end
if OF.util.asks(H,"card_up")and H.card_up()then return false end
local aP=math.floor(sh*G.BAR*k)H.rect(0,0,sw,aP,"shade",235)H.rect(0,sh-aP,sw,aP,"shade",235)if OF.util.asks(OF.util,"claim_top_band")then OF.util.claim_top_band(math.floor(sh*G.BAR)+8,sh)end
if aa.caption~=nil and OF.util.asks(H,"text_centred")then
H.text_centred(OF.util.plain(aa.caption),sw/2,sh-aP*0.55,"heading",G.CAPTION_TONE,math.floor(255*k))end
if aa.skip~=false and OF.util.asks(H,"text_centred")then
H.text_centred(OF.util.say_buttons(OF.lang.t("B to skip")),sw-90,aP*0.5,"body","mute",math.floor(200*k))end
return true
end
G.DIALS={{"cam.mouse","camera_config_is_mouse_look_enabled","camera_config_enable_mouse_look"},{"cam.analog","camera_config_is_analog_cam_enabled","camera_config_enable_analog_cam"},{"cam.dpad","camera_config_is_dpad_enabled","camera_config_enable_dpad"},{"cam.collision","camera_config_is_collision_enabled","camera_config_enable_collisions"},{"cam.centering","camera_config_get_centering","camera_config_enable_centering"},{"cam.invertX","camera_config_is_x_inverted","camera_config_invert_x"},{"cam.invertY","camera_config_is_y_inverted","camera_config_invert_y"},{"cam.sensitivity","camera_config_get_x_sensitivity","camera_config_set_x_sensitivity"},{"cam.sensitivityY","camera_config_get_y_sensitivity","camera_config_set_y_sensitivity"},{"cam.aggression","camera_config_get_aggression","camera_config_set_aggression"},{"cam.pan","camera_config_get_pan_level","camera_config_set_pan_level"},{"cam.decel","camera_config_get_deceleration","camera_config_set_deceleration"},}
local ab={["cam.mouse"]={"cam.mouse"}}
local function aB(name)
local u=OF.util
if not u.asks(u,"setting_count")then return false end
for _,n in ipairs(ab[name]or{name})do
if u.setting_count(n)>0 then return true end
end
return false
end
local function aK(name)
local u=OF.util
if not u.asks(u,"setting_was")then return nil end
for _,n in ipairs(ab[name]or{name})do
local was=u.setting_was(n)if was~=nil then return was end
end
return nil
end
function G.take_settings()
local a0={}for _,d in ipairs(G.DIALS)do
if OF.util.binding(d[2])~=nil then
local was=aK(d[1])if was==nil then was=OF.util.optional(d[2],nil)end
a0[d[1]]=was
end
end
return a0
end
function G.give_settings(a1)if type(a1)~="table"then return 0 end
G.stop()
local n=0
for _,d in ipairs(G.DIALS)do
local was=a1[d[1]]if was~=nil and OF.util.binding(d[3])~=nil and not aB(d[1])then
local now=OF.util.optional(d[2],nil)if now~=nil and now~=was then
OF.util.optional(d[3],nil,was)n=n+1
end
end
end
if n>0 and OF.util.asks(OF.util,"settle_camera_mode")then OF.util.settle_camera_mode()end
G.restored=G.restored+n
return n
end
function G.register_row()if J.rowIn then return true end
local modes=OF.gamemodes
if modes==nil or type(modes.isolate)~="function"then return false end
J.rowIn=modes.isolate("camera",{take=function()return G.take_settings()end,give=function(bl)return G.give_settings(bl)end,})==true
return J.rowIn
end
G.update=update
hook_event(HOOK_UPDATE,update)
function G.ready()return true
end
