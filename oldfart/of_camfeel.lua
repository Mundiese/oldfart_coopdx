local aa=OF.bind("get_first_person_enabled",false)
local ai=OF.bind("is_game_paused",false)
OF=OF or{}
OF.camfeel=OF.camfeel or{}
local G=OF.camfeel
G.SPEED_NAMES={"your own","slow","calm","medium","quick","fast"}G.SPEEDS={nil,15,30,50,75,100}G.DISTANCE_NAMES={"your own","near","middle","far"}G.DISTANCES={nil,750,1250,1800}G.SHOOTER_DISTANCE=1250
G.ADS_PULL=0.62
G.ADS_PULL_SCOPE=0.45
G.WALL_GAP=40
G.NEAREST=150
local R="camfeel"
local ak,ao="ofCamSpeed","ofCamDist"
local J={speed=nil,dist=nil,lentSpeed=false,lentFree=false,scale=nil}G.state=J
local function T()return OF.util end
local function ad()if J.speed~=nil then return end
local u=T()J.speed,J.dist=1,1
if u~=nil and type(u.stored_integer)=="function"then
local ok,v=pcall(u.stored_integer,ak,1)if ok and type(v)=="number"and G.SPEED_NAMES[v]~=nil then J.speed=v end
ok,v=pcall(u.stored_integer,ao,1)if ok and type(v)=="number"and G.DISTANCE_NAMES[v]~=nil then J.dist=v end
end
end
function G.speed_index()ad()return J.speed end
function G.distance_index()ad()return J.dist end
local function save(key,v)
local u=T()if u~=nil and type(u.store_integer)=="function"then pcall(u.store_integer,key,v)end
end
function G.step_speed(dir)ad()
local n=#G.SPEED_NAMES
J.speed=((J.speed-1+(dir or 1))%n)+1
save(ak,J.speed)G.apply_speed(true)return J.speed
end
function G.step_distance(dir)ad()
local n=#G.DISTANCE_NAMES
J.dist=((J.dist-1+(dir or 1))%n)+1
save(ao,J.dist)return J.dist
end
function G.apply_speed(force)
local u=T()if u==nil or type(u.lend_setting)~="function"then return false end
local want=G.SPEEDS[G.speed_index()]if want==nil then
if J.lentSpeed then
u.return_setting("cam.sensitivity",R)u.return_setting("cam.sensitivityY",R)J.lentSpeed=false
end
return false
end
if force or not J.lentSpeed
or u.optional("camera_config_get_x_sensitivity",want)~=want then
u.lend_setting("cam.sensitivity",R,"camera_config_get_x_sensitivity","camera_config_set_x_sensitivity",want)u.lend_setting("cam.sensitivityY",R,"camera_config_get_y_sensitivity","camera_config_set_y_sensitivity",want)J.lentSpeed=true
end
return true
end
G.INVERT_NAMES={"your own","normal","up and down","left and right","both"}
local ah="ofCamInvert"J.invert,J.lentInvert=nil,false
function G.invert_index()if J.invert==nil then
J.invert=1
local u=T()if u~=nil and type(u.stored_integer)=="function"then
local ok,v=pcall(u.stored_integer,ah,1)if ok and type(v)=="number"and G.INVERT_NAMES[v]~=nil then J.invert=v end
end
end
return J.invert
end
function G.step_invert(dir)
local n=#G.INVERT_NAMES
J.invert=((G.invert_index()-1+(dir or 1))%n)+1
save(ah,J.invert)G.apply_invert(true)return J.invert
end
function G.invert_wanted()
local i=G.invert_index()if i==1 then return nil,nil end
return i==4 or i==5,i==3 or i==5
end
function G.inverted()
local x,y=G.invert_wanted()
local u=T()if x==nil then
x=u~=nil and u.optional("camera_config_is_x_inverted",false)==true
y=u~=nil and u.optional("camera_config_is_y_inverted",false)==true
end
return x,y
end
function G.mine()
local C=OF.camset
if C~=nil and type(C.inverts)=="function"then
local x,y=C.inverts()return x==true,y==true
end
local x,y=G.invert_wanted()return x==true,y==true
end
function G.sign_x()local x=G.mine()return x and-1 or 1 end
function G.sign_y()local _,y=G.mine()return y and-1 or 1 end
G.LOOK_DEAD=24
G.SENS_DEFAULT=50
function G.hands()
local F=OF.camfeel
local ix,iy=false,false
if F~=nil and type(F.mine)=="function"then ix,iy=F.mine()end
local sx=tonumber(OF.util.optional("camera_config_get_x_sensitivity",G.SENS_DEFAULT))or G.SENS_DEFAULT
local sy=tonumber(OF.util.optional("camera_config_get_y_sensitivity",G.SENS_DEFAULT))or G.SENS_DEFAULT
local kx=math.max(0.2,math.min(3,sx/G.SENS_DEFAULT))
local ky=math.max(0.2,math.min(3,sy/G.SENS_DEFAULT))return ix and-kx or kx,iy and-ky or ky
end
function G.look_input(c)
local aK,aL=G.hands()
local turn,ag=0,0
local ex,ey=tonumber(c.extStickX)or 0,tonumber(c.extStickY)or 0
if math.abs(ex)>G.LOOK_DEAD then turn=math.max(-1,math.min(1,ex/64))end
if math.abs(ey)>G.LOOK_DEAD then ag=math.max(-1,math.min(1,ey/64))end
local ay=c.buttonDown or 0
if turn==0 then
if OF.util.has_flag(ay,R_CBUTTONS or 0x1)then turn=turn+1 end
if OF.util.has_flag(ay,L_CBUTTONS or 0x2)then turn=turn-1 end
end
if ag==0 then
if OF.util.has_flag(ay,U_CBUTTONS or 0x8)then ag=ag+1 end
if OF.util.has_flag(ay,D_CBUTTONS or 0x4)then ag=ag-1 end
end
local mx=tonumber(OF.util.optional("djui_hud_get_raw_mouse_x",0))or 0
local my=tonumber(OF.util.optional("djui_hud_get_raw_mouse_y",0))or 0
return turn*aK,ag*aL,mx*aK,-my*aL
end
function G.apply_invert(force)
local u=T()if u==nil or type(u.lend_setting)~="function"then return false end
local x,y=G.invert_wanted()if x==nil then
if J.lentInvert then
u.return_setting("cam.invertX",R)u.return_setting("cam.invertY",R)J.lentInvert=false
end
return false
end
if force or not J.lentInvert
or u.optional("camera_config_is_x_inverted",x)~=x
or u.optional("camera_config_is_y_inverted",y)~=y then
u.lend_setting("cam.invertX",R,"camera_config_is_x_inverted","camera_config_invert_x",x)u.lend_setting("cam.invertY",R,"camera_config_is_y_inverted","camera_config_invert_y",y)J.lentInvert=true
end
return true
end
G.INVERT_JUMP=0x1800
J.fpPitch,J.fpYaw=nil,nil
function G.invert_frame()
local fp=gFirstPersonCamera
local u=T()if fp==nil or u==nil or aa()~=true then
J.fpPitch,J.fpYaw=nil,nil
return false
end
local x,y=G.mine()if not x and not y then
J.fpPitch,J.fpYaw=nil,nil
return false
end
local moved=false
if y and J.fpPitch~=nil and not fp.forcePitch then
local d=(fp.pitch or 0)-J.fpPitch
if d~=0 and math.abs(d)<G.INVERT_JUMP then
fp.pitch=math.max(-0x3F00,math.min(0x3F00,J.fpPitch-d))moved=true
end
end
if x and J.fpYaw~=nil and not fp.forceYaw then
local d=((fp.yaw or 0)-J.fpYaw+0x8000)%0x10000-0x8000
if d~=0 and math.abs(d)<G.INVERT_JUMP then
fp.yaw=(J.fpYaw-d+0x8000)%0x10000-0x8000
moved=true
end
end
J.fpPitch,J.fpYaw=fp.pitch or 0,fp.yaw or 0
return moved
end
function G.free_cam()
local u=T()return u~=nil and u.optional("camera_config_is_free_cam_enabled",false)==true
end
local function O()
local u=T()return u~=nil and u.optional("get_first_person_enabled",false)==true
end
local function X()
local A=OF.arms
if A==nil or type(A.gun_round)~="function"then return false end
local ok,live=pcall(A.gun_round)return ok and live==true and not O()end
G.shooter_third=X
function G.force_free_cam()
local u=T()if u==nil or type(u.lend_free_cam_on)~="function"then return false end
local want=X()if want and(not J.lentFree or not G.free_cam())then
J.lentFree=u.lend_free_cam_on(R)==true
elseif not want and J.lentFree then
u.return_free_cam(R)J.lentFree=false
end
return J.lentFree
end
function G.distance_want()
local aw=G.DISTANCES[G.distance_index()]
local aH=X()if aw==nil and aH then aw=G.SHOOTER_DISTANCE end
if aw==nil then return nil end
local out=OF.gamemodes~=nil and type(OF.gamemodes.is_out)=="function"and OF.gamemodes.is_out(0)if aH and not out then
local m=gMarioStates[0]
local pad=m~=nil and m.controller or nil
local shape=OF.util.asks(OF.shooter,"weapon_of")and OF.shooter.weapon_of(0)or nil
local pair=OF.util.asks(OF.arms,"pair_of")and OF.arms.pair_of(shape)if pad~=nil and not pair and((pad.buttonDown or 0)&(L_TRIG or 0x0020))~=0 then
local aC=shape=="sniper"or shape=="rifle"aw=aw*(aC and G.ADS_PULL_SCOPE or G.ADS_PULL)end
end
return aw
end
local function ae(m,ap)
local u=T()if O()then return true end
if OF.turbosoccer~=nil and OF.turbosoccer.freeCamHeld==true then return true end
if not ap and u.optional("camera_is_frozen",false)==true then return true end
if OF.camera~=nil and type(OF.camera.active)=="function"and OF.camera.active()then return true end
if OF.camera~=nil and type(OF.camera.lend_live)=="function"and OF.camera.lend_live()then return true end
if OF.camera~=nil and type(OF.camera.driving)=="function"and OF.camera.driving()then return true end
if OF.director~=nil and type(OF.director.holds_camera)=="function"and OF.director.holds_camera()then return true end
if OF.studiocam~=nil and type(OF.studiocam.driving)=="function"and OF.studiocam.driving()then return true end
if OF.spectate~=nil and type(OF.spectate.is_active)=="function"and OF.spectate.is_active()then return true end
local mods=OF.modifiers
if mods~=nil and type(mods.camera_is_held)=="function"and mods.camera_is_held()then return true end
if mods~=nil and type(mods.setting)=="function"and mods.setting("view","view",nil)~=nil then return true end
if m.area~=nil and m.area.camera~=nil then
local c=m.area.camera
if(c.cutscene or 0)~=0 then return true end
if CAMERA_MODE_C_UP~=nil and c.mode==CAMERA_MODE_C_UP then return true end
if CAMERA_MODE_INSIDE_CANNON~=nil and c.mode==CAMERA_MODE_INSIDE_CANNON then return true end
end
if u.action_group(m.action)==u.action_group(ACT_GROUP_CUTSCENE)then return true end
return false
end
function G.distance_frame()
local u=T()if u==nil then return false end
local m=gMarioStates[0]
local s=gLakituState
if m==nil or s==nil or s.pos==nil or s.focus==nil then return false end
local want=G.distance_want()if want==nil or ae(m)then
J.scale=nil
return false
end
local aD,aE,aF=s.focus.x,s.focus.y,s.focus.z
local dx,dy,dz=s.pos.x-aD,s.pos.y-aE,s.pos.z-aF
local d=math.sqrt(dx*dx+dy*dy+dz*dz)if d<1 then return false end
local az=J.scale or d
az=az+(want-az)*0.25
J.scale=az
local ux,uy,uz=dx/d,dy/d,dz/d
local U=az
local ax=u.optional("collision_find_surface_on_ray",nil,aD,aE,aF,ux*(U+G.WALL_GAP),uy*(U+G.WALL_GAP),uz*(U+G.WALL_GAP))if ax~=nil and ax.surface~=nil and ax.hitPos~=nil then
local aM,aN,aO=ax.hitPos.x-aD,ax.hitPos.y-aE,ax.hitPos.z-aF
U=math.min(U,math.sqrt(aM*aM+aN*aN+aO*aO)-G.WALL_GAP)end
if U<G.NEAREST then U=math.min(d,G.NEAREST)end
s.pos.x,s.pos.y,s.pos.z=aD+ux*U,aE+uy*U,aF+uz*U
return true
end
G.RECOVER=0.78
G.KICK_MOST=6
J.kick,J.fpKick=0,0
function G.recoil(aP)J.kick=math.min(G.KICK_MOST,J.kick+(tonumber(aP)or 0))return J.kick
end
function G.recoil_frame()
local m=gMarioStates[0]
local s=gLakituState
local aG=gFirstPersonCamera
J.kick=J.kick*G.RECOVER
if J.kick<0.02 then J.kick=0 end
if aG~=nil and O()then
local delta=J.kick-J.fpKick
if delta~=0 then
local p=(aG.pitch or 0)-delta*0x10000/360
aG.pitch=math.max(-0x3F00,math.min(0x3F00,p))if J.fpPitch~=nil then J.fpPitch=aG.pitch end
end
J.fpKick=J.kick
return true
end
J.fpKick=0
if J.kick<=0 or m==nil or s==nil or s.focus==nil or ae(m)then return false end
local dx,dy,dz=s.pos.x-s.focus.x,s.pos.y-s.focus.y,s.pos.z-s.focus.z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)s.focus.y=s.focus.y+d*math.tan(math.rad(J.kick))return true
end
function G.frame()G.apply_speed(false)if not(OF.camset~=nil and type(OF.camset.inverts)=="function")then G.apply_invert(false)end
G.invert_frame()G.force_free_cam()end
function G.lens_frame()G.distance_frame()G.recoil_frame()end
hook_event(HOOK_UPDATE,function()G.frame()end)hook_event(HOOK_ON_PLAY_MODE_UPDATE,function(aq)if aq~=nil and aq~=(PLAY_MODE_NORMAL or 0)then return end
G.lens_frame()end)G.VIEW_KEY="ofCamView"G.SETTINGS_API={"view_first","set_view","view_locked"}
local P=nil
local function al()if P~=nil then return P end
P=0
local u=T()if u~=nil and type(u.stored_integer)=="function"then
local ok,v=pcall(u.stored_integer,G.VIEW_KEY,0)if ok and(v==1 or v==2)then P=v end
end
return P
end
function G.view_first()
local aR=OF.pause
if aR~=nil and aR.viewWanted~=nil then return aR.viewWanted==true end
return al()==2
end
function G.view_locked()if OF.groups.plays(0)==true then
return"A round decides the view"end
if OF.util.binding("set_first_person_enabled")==nil then return"Not in this build"end
return nil
end
function G.set_view(first)first=first==true
P=first and 2 or 1
save(G.VIEW_KEY,P)
local aQ=OF.pause
if aQ==nil then return false,"Not ready"end
aQ.viewWanted=first
local why=G.view_locked()if why~=nil then return false,why end
if type(aQ.apply_view)=="function"then aQ.apply_view()end
return true
end
hook_event(HOOK_ON_MODS_LOADED,function()
local v=al()if v~=0 and OF.pause~=nil and OF.pause.viewWanted==nil then OF.pause.viewWanted=v==2 end
end)G.PREVIEW_BACK,G.PREVIEW_UP,G.PREVIEW_EYE=800,0x0C00,120
local preview={on=false,fpAtOpen=nil,hid=false}G.previewState=preview
local function N(v,x,y,z)v.x,v.y,v.z=x,y,z end
local function ab(m,on)
local aj=m~=nil and m.marioObj~=nil and m.marioObj.header.gfx.node or nil
if aj==nil then return end
local aA=GRAPH_RENDER_INVISIBLE or 16
local has=OF.util.has_flag(tonumber(aj.flags)or 0,aA)if on and not has then aj.flags=aj.flags+aA;preview.hid=true end
if not on and preview.hid then
if has then aj.flags=aj.flags-aA end
preview.hid=false
end
end
function G.preview_frame()
local aB=ai()==true
local aI=rawget(_G,"gFirstPersonCamera")
local m=gMarioStates[0]if not aB or aI==nil or m==nil or m.pos==nil then
if preview.on or preview.hid then ab(m,false)end
if preview.on then OF.util.optional("skip_camera_interpolation",nil)end
preview.on,preview.fpAtOpen=false,nil
return false
end
local aJ=aI.enabled==true
if preview.fpAtOpen==nil then preview.fpAtOpen=aJ end
if aJ==preview.fpAtOpen and not preview.on then return false end
local L=gLakituState
local yaw=m.faceAngle.y or 0
local aS=m.marioObj~=nil and tonumber(m.marioObj.header.gfx.scale.y)or 1
local hx,hy,hz=m.pos.x,m.pos.y+G.PREVIEW_EYE*(aS or 1),m.pos.z
local px,py,pz,fx,fy,fz
if aJ then
px,py,pz=hx,hy,hz
fx,fy,fz=hx+500*sins(yaw),hy,hz+500*coss(yaw)ab(m,true)else
local back=G.PREVIEW_BACK
px=hx-back*coss(G.PREVIEW_UP)*sins(yaw)py=hy+back*sins(G.PREVIEW_UP)pz=hz-back*coss(G.PREVIEW_UP)*coss(yaw)fx,fy,fz=hx,hy,hz
ab(m,false)end
N(L.pos,px,py,pz);N(L.curPos,px,py,pz);N(L.goalPos,px,py,pz)N(L.focus,fx,fy,fz);N(L.curFocus,fx,fy,fz);N(L.goalFocus,fx,fy,fz)if not preview.on then OF.util.optional("skip_camera_interpolation",nil)end
preview.on=true
return true
end
hook_event(HOOK_UPDATE,function()G.preview_frame()end)G.FIRST_PERSON_REASON="Not in first person"
function G.pause_rows()
local am=nil
if not G.free_cam()and not O()then
am="the game's own camera turns in fixed steps"end
local av={name="Camera distance",kind="choice",options=G.DISTANCE_NAMES,index=G.distance_index(),step=G.step_distance}if O()then av.reason=G.FIRST_PERSON_REASON end
return{{name="Camera speed",kind="choice",options=G.SPEED_NAMES,index=G.speed_index(),step=G.step_speed,note=am},av,{name="Invert camera",kind="choice",options=G.INVERT_NAMES,index=G.invert_index(),step=G.step_invert},}end
