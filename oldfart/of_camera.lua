local av=OF.bind("get_first_person_enabled",false)
OF=OF or{}
OF.camera=OF.camera or{}
local G=OF.camera
local bf=0.3
local bg=0.3
local bh=0.8
local bi=0.3
local aX=1000
local X=0x0300
local aY=0x00C0
local aa=40
local O=0x3600
local bS=400
function G.snap_distance()return bS
end
local bE={{name="wide",degrees=80,func="CAM_FOV_APP_80"},{name="open",degrees=60,func="CAM_FOV_APP_60"},{name="normal",degrees=45,func="CAM_FOV_APP_45"},{name="tight",degrees=30,func="CAM_FOV_APP_30"},{name="long",degrees=20,func="CAM_FOV_APP_20"},}
local ae=3
G.on=false
G.eye=nil
G.look={yaw=0,pitch=0}G.roll=0
G.lens=ae
G.bars=true
G.freeze=false
G.mouseLook=false
G.where=nil
G.watching=nil
local T={hud=nil,frozen=false,mouse=false}
local holding=false
local function J(value)value=math.floor(value or 0)%0x10000
if value>=0x8000 then value=value-0x10000 end
return value
end
local function aZ(x,y,z,bT,bF,yaw)return x+bT*coss(bF)*sins(yaw),y+bT*sins(bF),z+bT*coss(bF)*coss(yaw)end
local function put(b3,x,y,z)if b3==nil then return end
b3.x,b3.y,b3.z=x,y,z
end
local function constant(name)
local value=_G[name]if type(value)~="number"then return nil end
return value
end
function G.lens_step(index)return bE[index]or bE[ae]end
function G.pace_name()return OF.util.fly_pace_name()end
local function aB(bG)
local np=gNetworkPlayers[bG]if np==nil then return nil end
return tostring(np.currLevelNum)..":"..tostring(np.currAreaIndex)end
local function here()return aB(0)end
local aN=120
local function ab(aI)if aI==nil then return nil end
local cW=gNetworkPlayers[aI]if cW==nil or not cW.connected then return nil end
local m=gMarioStates[aI]if m==nil or m.pos==nil then return nil end
return m.pos.x,m.pos.y+aN,m.pos.z,m
end
local function bB(c_,c0,c1,c2,c3,c4,bt)
local dx,dy,dz=c2-c_,c3-c0,c4-c1
local bU=math.sqrt(dx*dx+dz*dz)if bU<1 and math.abs(dy)<1 then return nil end
local yaw=(bU>=1)and J(atan2s(dz,dx))or J(bt or 0)return yaw,OF.util.clamp(J(atan2s(bU,dy)),-O,O)end
local function U()return OF.util.optional("get_first_person_enabled",false)==true
end
local function aQ()return not OF.groups.free_here()end
function G.active()if not G.on then return false end
if G.eye==nil then return false end
if gLakituState==nil then return false end
if aQ()then return false end
local m=gMarioStates[0]if m==nil then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then
return false
end
if OF.util.optional("is_transition_playing",false)then return false end
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then
return false
end
if U()then return false end
if G.where~=nil and here()~=G.where then return false end
return true
end
function G.is_photographing(bH)
local s=gPlayerSyncTable[bH]return s~=nil and s.ofPhoto==true
end
local function bV()if OF.util.binding("hud_hide")==nil then return end
if T.hud==nil then
T.hud=OF.util.optional("hud_is_hidden",false)==true
and not(OF.util.asks(OF.modifiers,"is_on")and OF.modifiers.is_on("hud"))and not(OF.util.asks(OF.pause,"holds_hud")and OF.pause.holds_hud())end
OF.util.optional("hud_hide",nil)end
local function aR()if T.hud==nil then return end
local wanted=T.hud
if OF.util.asks(OF.modifiers,"is_on")and OF.modifiers.is_on("hud")then
wanted=true
end
if OF.util.asks(OF.pause,"holds_hud")and OF.pause.holds_hud()then wanted=true end
T.hud=nil
if wanted then
OF.util.optional("hud_hide",nil)else
OF.util.optional("hud_show",nil)end
end
function G.holds_hud()return T.hud~=nil
end
function G.holds_freeze()return T.frozen==true
end
local function aw()
local bit=constant("ACTIVE_FLAG_INITIATED_TIME_STOP")if bit==nil then return 0 end
local count=0
for _,entry in ipairs(OF.util.connected_players())do
local m=gMarioStates[entry.localIndex]
local cd=m~=nil and m.marioObj or nil
if cd~=nil then
cd.activeFlags=(cd.activeFlags or 0)|bit
count=count+1
end
end
return count
end
local function aO()
local bit=constant("ACTIVE_FLAG_INITIATED_TIME_STOP")if bit==nil then return end
for index=0,MAX_PLAYERS-1 do
local m=gMarioStates[index]
local ce=m~=nil and m.marioObj or nil
if ce~=nil then
ce.activeFlags=(ce.activeFlags or 0)&~bit
end
end
end
local function bu()
local bit=constant("TIME_STOP_ENABLED")if bit==nil then return false end
if OF.util.binding("set_time_stop_flags")==nil then return false end
if not T.frozen then
local already=OF.util.optional("get_time_stop_flags",0)if type(already)=="number"and(already&bit)~=0 then return false end
if aw()==0 then return false end
OF.util.optional("set_time_stop_flags",nil,bit)T.frozen=true
return true
end
aw()return true
end
local function ag()if not T.frozen then return end
T.frozen=false
local bit=constant("TIME_STOP_ENABLED")if bit~=nil then OF.util.optional("clear_time_stop_flags",nil,bit)end
aO()end
local aJ="hudMouseLock"
local function a_()if not G.mouseLook or T.mouse then return end
T.mouse=OF.util.lend_setting(aJ,"camera","djui_hud_is_mouse_locked","djui_hud_set_mouse_locked",true)end
local function R()if not T.mouse then return end
T.mouse=false
OF.util.return_setting(aJ,"camera")end
local function b4(px,py,pz,fx,fy,fz,b5)
local s=gLakituState
local dx,dy,dz=px-s.pos.x,py-s.pos.y,pz-s.pos.z
local cf=(dx*dx+dy*dy+dz*dz)>bS*bS
put(s.pos,px,py,pz)put(s.curPos,px,py,pz)put(s.goalPos,px,py,pz)put(s.focus,fx,fy,fz)put(s.curFocus,fx,fy,fz)put(s.goalFocus,fx,fy,fz)s.posHSpeed,s.posVSpeed=0,0
s.focHSpeed,s.focVSpeed=0,0
s.yaw=J(G.look.yaw+0x8000)if not b5 then s.roll=J((s.roll or 0)+G.roll)end
holding=true
if not b5 then
local step=G.lens_step(G.lens)
local cg=constant(step.func)if cg~=nil then OF.util.optional("set_fov_function",nil,cg)end
end
if cf then OF.util.optional("skip_camera_interpolation",nil)end
end
local function release()if not holding then return false end
holding=false
if gLakituState==nil then return false end
gLakituState.posHSpeed=bf
gLakituState.posVSpeed=bg
gLakituState.focHSpeed=bh
gLakituState.focVSpeed=bi
OF.util.optional("skip_camera_interpolation",nil)return true
end
function G.driving()return holding
end
local function aS()
local was=release()aR()ag()R()return was
end
G.handback=aS
local function a7()
local s=gLakituState
if s==nil then return end
local bW=s.oldYaw
if bW==nil then bW=(s.yaw or 0)+0x8000 end
G.look.yaw=J(bW)G.look.pitch=OF.util.clamp(J(s.oldPitch or 0),-O,O)end
function G.start()if not OF.groups.free_here()then
return false,"a round or a run owns where everybody is standing"end
if G.on then return true end
if G.lent~=nil then return false,"The camera is lent to the round."end
local m=gMarioStates[0]if m==nil then return false,"There is no camera to take yet."end
if gLakituState==nil or gLakituState.pos==nil then
return false,"There is no camera to take yet."end
if U()then
return false,"You are looking out of your own eyes. Turn that off first."end
local cc,why=OF.util.enter_mode("photo")if not cc then return false,why end
G.on=true
G.roll=0
G.where=here()G.eye={x=gLakituState.pos.x,y=gLakituState.pos.y,z=gLakituState.pos.z,}a7()
OF.util.publish_row(0,"ofPhoto",true)return true
end
function G.stop()if not G.on then return false end
G.on=false
OF.util.publish_row(0,"ofPhoto",false)G.watching=nil
OF.util.leave_mode("photo")G.eye=nil
G.where=nil
G.roll=0
G.playFrame=nil
aS()
local m=gMarioStates[0]
local area=m~=nil and m.area or nil
if area~=nil and area.camera~=nil then
OF.util.optional("soft_reset_camera",nil,area.camera)end
return true
end
function G.toggle()if G.on then
G.stop()return true
end
return G.start()end
local ak=nil
function G.mode_live()return G.on==true
end
function G.mode_suspend()if not G.on then return false end
ak={eye={x=G.eye.x,y=G.eye.y,z=G.eye.z},yaw=G.look.yaw,pitch=G.look.pitch,roll=G.roll,lens=G.lens,where=G.where,watching=G.watching,}G.stop()return true
end
function G.mode_resume()if G.on then return true end
local al=ak
ak=nil
if not G.start()then return false end
if al~=nil and al.where==G.where then
G.eye.x,G.eye.y,G.eye.z=al.eye.x,al.eye.y,al.eye.z
G.look.yaw,G.look.pitch=al.yaw,al.pitch
G.roll=al.roll
G.lens=al.lens
if al.watching~=nil and aB(al.watching)==G.where then
G.watching=al.watching
end
end
return true
end
local aC,aD=0,0
local aE,aF=0,0
local function bj()
local bk=G.eye
if bk==nil then return end
local yaw=G.look.yaw
local ch=OF.util.menu_has_screen()and 0 or(OF.input.down or 0)
local cE,raw=OF.util.fly_mag(aC,aD)
local speed=OF.util.fly_speed(ch)*cE
if cE>0.05 then
local ux=aC/raw
local uy=aD/raw
bk.x=bk.x+(uy*sins(yaw)-ux*coss(yaw))*speed
bk.z=bk.z+(uy*coss(yaw)+ux*sins(yaw))*speed
end
bk.y=bk.y+OF.util.fly_lift(ch)end
function G.turn(cJ,ci)G.look.yaw=J(G.look.yaw+(cJ or 0))G.look.pitch=OF.util.clamp(J(G.look.pitch+(ci or 0)),-O,O)return true
end
local ao=0x4000
function G.tilt(cv)G.roll=OF.util.clamp(J(G.roll+(cv or 0)),-ao,ao)return true
end
function G.level_horizon()G.roll=0
return true
end
function G.watch(aK)if aK==nil then
G.watching=nil
return true
end
if ab(aK)==nil then
return false,"They are not in the lobby."end
G.watching=aK
return true
end
function G.step_watch(delta)
local order={}for _,entry in ipairs(OF.util.connected_players())do
table.insert(order,entry.localIndex)end
local count=#order+1
local at=count
for index,who in ipairs(order)do
if who==G.watching then at=index end
end
return G.watch(order[((at-1+(delta or 1))%count)+1])end
function G.watch_name()if G.watching==nil then return nil end
local cK=gNetworkPlayers[G.watching]if cK==nil or not cK.connected then return nil end
return OF.util.short_name(cK.name or"",14)end
local function bX()if G.watching==nil then return false end
if G.eye==nil then return false end
local cX,c5,c6=ab(G.watching)if cX==nil or aB(G.watching)~=G.where then
G.watching=nil
return false
end
local cj=G.eye
local yaw,cw=bB(cj.x,cj.y,cj.z,cX,c5,c6,G.look.yaw)if yaw==nil then return false end
G.look.yaw,G.look.pitch=yaw,cw
return true
end
local bI={{key="shoulder",name="Over the shoulder",turn=0x8900,back=230,lift=150,look=130,lens=3,help="behind them and a little to one side, looking past their head"},{key="low",name="Low, looking up",turn=0,back=280,lift=-30,look=200,lens=2,help="on the floor in front of them, looking up - nothing checks the ".."wall behind it"},{key="wide",name="The establishing shot",turn=0xA000,back=1600,lift=900,look=120,lens=1,help="far back and high, with as much of the level in frame as fits"},}
function G.shot_count()return#bI
end
function G.shot(index)return bI[index]end
function G.frame_shot(index)
local a4=bI[index]if a4==nil then return false end
if not G.on or G.eye==nil then
return false,"Start the camera first."end
if G.playing()then
return false,"The move is flying the camera."end
local cL,c7,cY,m=ab(G.watching or 0)if cL==nil then return false,"There is nobody to frame."end
local ck=c7-aN
local cl=(m.faceAngle~=nil and m.faceAngle.y)or 0
local ex,ey,ez=aZ(cL,ck+a4.lift,cY,a4.back,0,J(cl+a4.turn))
local yaw,cx=bB(ex,ey,ez,cL,ck+a4.look,cY,G.look.yaw)G.eye.x,G.eye.y,G.eye.z=ex,ey,ez
if yaw~=nil then
G.look.yaw,G.look.pitch=yaw,cx
end
G.lens=a4.lens
return true
end
local function aL()
local F=OF.camfeel
local sx=(F~=nil and type(F.sign_x)=="function")and F.sign_x()or 1
local sy=(F~=nil and type(F.sign_y)=="function")and F.sign_y()or 1
return sx,sy
end
local function bJ(force)if not(G.mouseLook or force)or not T.mouse then return end
if OF.util.asks(OF.panel,"holds_view")and OF.panel.holds_view()then return end
local mx=OF.util.optional("djui_hud_get_raw_mouse_x",0)or 0
local my=OF.util.optional("djui_hud_get_raw_mouse_y",0)or 0
if mx==0 and my==0 then return end
local c8,c9=aL()G.turn(-mx*aa*c8,-my*aa*c9)end
local function a8(m,cm)bJ(cm)
local cn=OF.input.DEVICE_DEAD or 30
if not OF.input.arrows_are_keys(m)then
if math.abs(aE)>cn or math.abs(aF)>cn then
local da,db=aL()G.turn(-(aE/64)*X*da,(aF/64)*X*db)return
end
end
local a5,aG=0,0
if OF.input.held(L_CBUTTONS)then a5=a5-X end
if OF.input.held(R_CBUTTONS)then a5=a5+X end
if OF.input.held(U_CBUTTONS)then aG=aG+X end
if OF.input.held(D_CBUTTONS)then aG=aG-X end
if a5~=0 or aG~=0 then
local dc,dd=aL()G.turn(a5*dc,aG*dd)end
if not cm and OF.input.held(Z_TRIG)then
if OF.input.held(R_TRIG)then G.tilt(aY)end
if OF.input.held(L_TRIG)then G.tilt(-aY)end
end
end
local function walk(index,delta,count)return((index-1+(delta or 1))%count)+1
end
function G.step_pace(delta)return OF.util.step_fly_pace(delta)end
function G.step_lens(delta)G.lens=walk(G.lens,delta,#bE)return true
end
function G.toggle_bars()G.bars=not G.bars
return true
end
function G.toggle_freeze()G.freeze=not G.freeze
return true
end
function G.toggle_mouse_look()G.mouseLook=not G.mouseLook
if not G.mouseLook then R()end
return true
end
G.lent=nil
G.LEND_BACK=650
G.LEND_EASE=0.3
G.LEND_PITCH=-0x0900
function G.lend_live()
local L=G.lent
if L==nil or G.on or G.eye==nil then return false end
if gLakituState==nil or gLakituState.pos==nil then return false end
if U()then return false end
if OF.util.optional("is_transition_playing",false)then return false end
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then return false end
local m=gMarioStates[0]if m==nil then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then return false end
return here()==L.where
end
function G.lent_to()return G.lent~=nil and G.lent.owner or nil
end
function G.lend(owner)if owner==nil then return false,"nobody asked"end
if G.lent~=nil then return G.lent.owner==owner end
if G.on then return false,"The photo camera is up."end
if gLakituState==nil or gLakituState.pos==nil then return false,"There is no camera to take yet."end
if U()then return false,"You are looking out of your own eyes. Turn that off first."end
G.lent={owner=owner,where=here(),follow=nil,settle=true,keep={eye=G.eye,yaw=G.look.yaw,pitch=G.look.pitch,watching=G.watching},}G.eye={x=gLakituState.pos.x,y=gLakituState.pos.y,z=gLakituState.pos.z}a7()G.watching=nil
aC,aD,aE,aF=0,0,0,0
return true
end
function G.unlend(owner)
local L=G.lent
if L==nil or(owner~=nil and L.owner~=owner)then return false end
G.lent=nil
release()R()G.eye=L.keep.eye
G.look.yaw,G.look.pitch=L.keep.yaw,L.keep.pitch
G.watching=L.keep.watching
aC,aD,aE,aF=0,0,0,0
local m=gMarioStates[0]
local area=m~=nil and m.area or nil
if area~=nil and area.camera~=nil then
OF.util.optional("soft_reset_camera",nil,area.camera)end
return true
end
function G.lend_ride(owner,bK)if type(bK)~="table"or#bK<2 then return false,"A ride needs two points."end
local ok,why=G.lend(owner)if not ok then return false,why end
G.lent.ride={marks=bK,frame=0}return true
end
function G.riding(owner)
local L=G.lent
return L~=nil and L.ride~=nil and(owner==nil or L.owner==owner)end
function G.look_at(x,y,z,de,df,dg)
local dx,dy,dz=de-x,df-y,dg-z
local cM=math.sqrt(dx*dx+dz*dz)return J(atan2s(dz,dx)),OF.util.clamp(J(atan2s(cM,dy)),-O,O)end
function G.lend_follow(ap)
local L=G.lent
if L==nil then return false end
if ap~=nil then
local dh,_,_,m=ab(ap)if dh==nil or aB(ap)~=L.where then return false end
G.look.yaw=J((m.faceAngle~=nil and m.faceAngle.y)or G.look.yaw)G.look.pitch=G.LEND_PITCH
L.settle=true
end
L.follow=ap
return true
end
function G.lend_following()return G.lent~=nil and G.lent.follow or nil
end
function G.lend_input(m)if not G.lend_live()or m==nil or m.controller==nil then return false end
OF.input.poll(m)
local ai=OF.util.menu_has_screen()aC=(not ai)and(m.controller.stickX or 0)or 0
aD=(not ai)and(m.controller.stickY or 0)or 0
aE=(not ai)and(m.controller.extStickX or 0)or 0
aF=(not ai)and(m.controller.extStickY or 0)or 0
if not ai then a8(m,true)end
return true
end
local function bw()
local L=G.lent
local tx,ty,tz=ab(L.follow)if tx==nil or aB(L.follow)~=L.where then
L.follow=nil
return false
end
local gx,gy,gz=aZ(tx,ty,tz,-G.LEND_BACK,G.look.pitch,G.look.yaw)if OF.util.binding("collision_find_surface_on_ray")~=nil then
local a6=collision_find_surface_on_ray(tx,ty,tz,gx-tx,gy-ty,gz-tz)if a6~=nil and a6.surface~=nil and a6.hitPos~=nil then
local hx,hy,hz=a6.hitPos.x,a6.hitPos.y,a6.hitPos.z
local d=math.sqrt((hx-tx)^2+(hy-ty)^2+(hz-tz)^2)gx,gy,gz=aZ(tx,ty,tz,-math.max(40,d-40),G.look.pitch,G.look.yaw)end
end
local a0=G.eye
local k=L.settle and 1 or G.LEND_EASE
L.settle=false
a0.x,a0.y,a0.z=a0.x+(gx-a0.x)*k,a0.y+(gy-a0.y)*k,a0.z+(gz-a0.z)*k
return true
end
local function bM()if not G.lend_live()then
release()R()
local L=G.lent
if L~=nil and L.ride~=nil and here()~=L.where then G.unlend(L.owner)end
return false
end
if not T.mouse then
T.mouse=OF.util.lend_setting(aJ,"camera","djui_hud_is_mouse_locked","djui_hud_set_mouse_locked",true)end
local bl=G.lent.ride
if bl~=nil then
local x,y,z,yaw,cy=G.path_at(bl.marks,bl.frame)if x==nil then
G.unlend(G.lent.owner)return false
end
bl.frame=bl.frame+1
G.eye.x,G.eye.y,G.eye.z=x,y,z
G.look.yaw,G.look.pitch=yaw or G.look.yaw,cy or G.look.pitch
elseif G.lent.follow==nil or not bw()then bj()end
local bC=G.eye
local di,dj,dl=aZ(bC.x,bC.y,bC.z,aX,G.look.pitch,G.look.yaw)b4(bC.x,bC.y,bC.z,di,dj,dl,true)return true
end
G.marks=G.marks or{}
local N={30,60,120,240}G.travel=2
local am=20
local ad=4
G.MAX_MARKS=am*ad
function G.mark()if not G.on or G.eye==nil then
return false,"Start the camera first."end
if#G.marks>=G.MAX_MARKS then
return false,"That is as many points as one move can hold."end
table.insert(G.marks,{x=G.eye.x,y=G.eye.y,z=G.eye.z,yaw=J(G.look.yaw),pitch=J(G.look.pitch),roll=J(G.roll),lens=G.lens,travel=N[G.travel]or N[2],})return true
end
function G.drop_last()if#G.marks==0 then return false,"There are no points to remove."end
table.remove(G.marks)return true
end
function G.clear_marks()G.marks={}G.playFrame=nil
G.cutOrder=nil
G.cutShowing=nil
return true
end
function G.step_travel(delta)G.travel=walk(G.travel,delta,#N)return true
end
function G.travel_frames()return N[G.travel]or N[2]end
function G.path_length(ba)ba=ba or G.marks
local total=0
for index=2,#ba do
total=total+(ba[index].travel or N[2])end
return total
end
local aq={{key="glide",name="it glides",help="the camera flies from point to point along a curve"},{key="cut",name="it cuts",help="the camera stands at each point for its time, then jumps"},{key="round",name="it cuts, for ever",help="the same cut, and after the last point it begins again"},{key="shuffle",name="it cuts, for ever, shuffled",help="the same round, in a new order every time it comes back"},}G.playStyle=1
G.cutOrder=nil
G.cutShowing=nil
function G.play_stop_count()return#aq
end
function G.play_stop(index)return aq[index]or aq[1]end
function G.step_play_style(delta)G.playStyle=walk(G.playStyle,delta,#aq)return true
end
function G.cuts()return G.play_stop(G.playStyle).key~="glide"end
function G.plays_for_ever()
local key=G.play_stop(G.playStyle).key
return key=="round"or key=="shuffle"end
function G.cut_length(bb)bb=bb or G.marks
local total=0
for index=1,#bb do
total=total+(bb[index].travel or N[2])end
return total
end
function G.play_length(b6)if G.cuts()then return G.cut_length(b6)end
return G.path_length(b6)end
function G.cut_at(a1,frame,order)a1=a1 or G.marks
if#a1==0 then return nil end
local total=0
for co=1,#a1 do
local index=(order~=nil and order[co])or co
local mark=a1[index]if mark==nil then return nil end
total=total+(mark.travel or N[2])if frame<total then return index end
end
return nil
end
local function a2(cz,a9)
local order={}for index=1,#cz do order[index]=index end
if G.play_stop(G.playStyle).key~="shuffle"then return order end
for index=#order,2,-1 do
local pick=OF.util.random_int(1,index)order[index],order[pick]=order[pick],order[index]end
if a9~=nil and#order>1 and order[1]==a9 then
order[1],order[#order]=order[#order],order[1]end
return order
end
local function bY()
local index=G.cut_at(G.marks,G.playFrame,G.cutOrder)if index==nil then
if not G.plays_for_ever()then
G.playFrame=nil
return false
end
G.cutOrder=a2(G.marks,G.cutShowing)G.playFrame=0
index=G.cut_at(G.marks,0,G.cutOrder)if index==nil then
G.playFrame=nil
return false
end
end
local mark=G.marks[index]G.cutShowing=index
G.eye.x,G.eye.y,G.eye.z=mark.x,mark.y,mark.z
G.look.yaw=mark.yaw
G.look.pitch=OF.util.clamp(mark.pitch,-O,O)G.roll=mark.roll or 0
G.lens=mark.lens or ae
G.playFrame=G.playFrame+1
return true
end
local function bn(p0,p1,p2,p3,t)
local t2=t*t
local t3=t2*t
return 0.5*((2*p1)+(-p0+p2)*t+(2*p0-5*p1+4*p2-p3)*t2+(-p0+3*p1-3*p2+p3)*t3)end
local function ay(from,to,t)return J(from+J(to-from)*t)end
function G.path_at(ah,frame)ah=ah or G.marks
local count=#ah
if count==0 then return nil end
if count==1 then
local only=ah[1]return only.x,only.y,only.z,only.yaw,only.pitch,only.roll,only.lens
end
local total=G.path_length(ah)if total<=0 then return nil end
if frame==nil or frame<0 then return nil end
if frame>total then return nil end
local u=frame/total
local b7=(u*u*(3-2*u))*total
local index=1
local a3=0
while index<count-1 do
local cF=ah[index+1].travel or N[2]if a3+cF>=b7 then break end
a3=a3+cF
index=index+1
end
local a=ah[index]
local b=ah[index+1]
local cG=b.travel or N[2]
local t=cG>0 and OF.util.clamp((b7-a3)/cG,0,1)or 1
local before=ah[index-1]or a
local after=ah[index+2]or b
return bn(before.x,a.x,b.x,after.x,t),bn(before.y,a.y,b.y,after.y,t),bn(before.z,a.z,b.z,after.z,t),ay(a.yaw,b.yaw,t),ay(a.pitch,b.pitch,t),ay(a.roll,b.roll,t),(t<0.5)and a.lens or b.lens
end
G.playFrame=nil
function G.playing()return G.playFrame~=nil
end
function G.play()if#G.marks<2 then
return false,"A move needs at least two points."end
if not G.on then
local ok,why=G.start()if not ok then return false,why end
end
G.cutShowing=nil
G.cutOrder=a2(G.marks,nil)G.playFrame=0
return true
end
function G.stop_playing()if G.playFrame==nil then return false end
G.playFrame=nil
return true
end
local function bN()if G.playFrame==nil then return false end
if G.cuts()then return bY()end
local cZ,py,dm,yaw,cA,cN,cO=G.path_at(G.marks,G.playFrame)if cZ==nil or#G.marks<2 then
G.playFrame=nil
return false
end
G.eye.x,G.eye.y,G.eye.z=cZ,py,dm
G.look.yaw=yaw
G.look.pitch=OF.util.clamp(cA,-O,O)G.roll=cN
G.lens=cO
G.playFrame=G.playFrame+1
return true
end
G.SLOTS=3
local bx="ofcamh_"
local bz="ofcamb_"
local b8=","
local cp=";"
local function aT(cP)return bx..tostring(cP)end
local function aU(cQ,cB)return bz..tostring(cQ).."_"..tostring(cB)end
local function bO(entry)return table.concat({tostring(math.floor(entry.x+0.5)),tostring(math.floor(entry.y+0.5)),tostring(math.floor(entry.z+0.5)),tostring(J(entry.yaw)),tostring(J(entry.pitch)),tostring(J(entry.roll)),tostring(math.floor(entry.lens or ae)),tostring(math.floor(entry.travel or N[2])),},b8)end
local function bA(text)
local fields={}for piece in string.gmatch(text,"[^"..b8.."]+")do
table.insert(fields,tonumber(piece))end
if#fields<8 then return nil end
for _,value in ipairs(fields)do
if value==nil then return nil end
end
return{x=fields[1],y=fields[2],z=fields[3],yaw=J(fields[4]),pitch=OF.util.clamp(J(fields[5]),-O,O),roll=OF.util.clamp(J(fields[6]),-ao,ao),lens=OF.util.clamp(math.floor(fields[7]),1,#bE),travel=OF.util.clamp(math.floor(fields[8]),1,N[#N]),}end
function G.slot_head(cR)
local bo=OF.store.load(aT(cR),"")if bo==nil or bo==""then return nil end
local level,area,count=string.match(bo,"^(%-?%d+)|(%-?%d+)|(%d+)$")if level==nil then return nil end
return{level=tonumber(level),area=tonumber(area),count=tonumber(count),}end
function G.slot_place(cS)
local bZ=G.slot_head(cS)if bZ==nil then return""end
return OF.util.level_name(bZ.level,bZ.area)end
function G.save(bp)if bp==nil or bp<1 or bp>G.SLOTS then return false end
if#G.marks<2 then
return false,"A move needs at least two points."end
local cT=gNetworkPlayers[0]if cT==nil then return false,"There is nowhere to save this from."end
for b9=0,ad-1 do
local pieces={}for offset=1,am do
local entry=G.marks[b9*am+offset]if entry==nil then break end
table.insert(pieces,bO(entry))end
local cq=table.concat(pieces,cp)if not OF.util.store(aU(bp,b9),cq)then return false end
end
return OF.util.store(aT(bp),table.concat({tostring(math.floor(cT.currLevelNum or 0)),tostring(math.floor(cT.currAreaIndex or 0)),tostring(#G.marks),},"|"))end
function G.load(bq)if bq==nil or bq<1 or bq>G.SLOTS then return false end
local cU=G.slot_head(bq)if cU==nil then return false,"That slot is empty."end
local list={}for cC=0,ad-1 do
local br=OF.store.load(aU(bq,cC),"")if br~=nil and br~=""then
for piece in string.gmatch(br,"[^"..cp.."]+")do
local entry=bA(piece)if entry~=nil then table.insert(list,entry)end
end
end
end
if#list<2 then return false,"That slot is empty."end
G.marks=list
G.playFrame=nil
return true
end
function G.forget(bs)if bs==nil or bs<1 or bs>G.SLOTS then return false end
for cD=0,ad-1 do
OF.util.clear(aU(bs,cD))end
OF.util.clear(aT(bs))return true
end
local function tick()if G.lent~=nil then
aR()ag()bM()return
end
if not G.active()then
aS()if G.on and((G.where~=nil and here()~=G.where)or aQ())then
G.stop()end
return
end
bN()if not G.playing()then bj()end
bX()bV()if G.freeze then
bu()else
ag()end
if G.mouseLook then
a_()else
R()end
local bD=G.eye
local dn,dp,dq=aZ(bD.x,bD.y,bD.z,aX,G.look.pitch,G.look.yaw)b4(bD.x,bD.y,bD.z,dn,dp,dq)end
function G.steady_on()return OF.settings~=nil and OF.settings.steadyCamera==true
end
function G.set_steady(value)if OF.settings==nil or OF.settings.set_steady_camera==nil then
return false,OF.lang.t("Settings are not loaded.")end
OF.settings.set_steady_camera(value==true)return true
end
function G.steady_stands_down()return OF.groups.plays(0)end
function G.hold_steady()if not G.steady_on()or G.steady_stands_down()then return false end
local lakitu=gLakituState
if lakitu==nil then return false end
local ca=lakitu.shakeMagnitude
if ca==nil then return false end
ca.x,ca.y,ca.z=0,0,0
lakitu.shakePitchPhase=0
lakitu.shakeYawPhase=0
lakitu.shakeRollPhase=0
return true
end
G.BOWSER_ARENAS={}for _,name in ipairs({"LEVEL_BOWSER_1","LEVEL_BOWSER_2","LEVEL_BOWSER_3"})do
local level=_G[name]if level~=nil then G.BOWSER_ARENAS[level]=true end
end
function G.skips_bowser_intro()
local me=gNetworkPlayers[0]if me==nil or not G.BOWSER_ARENAS[me.currLevelNum]then return false end
if gGlobalSyncTable.ofArenaClear==true then return true end
local modes=OF.gamemodes
if modes==nil or modes.state==nil or modes.state()==modes.OFF then
return false
end
if OF.groups.plays(0)then
return true
end
local aV=OF.spectate
return aV~=nil and aV.is_spectating~=nil
and aV.is_spectating(0)==true
end
function G.skip_bowser_intro()
local b_=rawget(_G,"CUTSCENE_ENTER_BOWSER_ARENA")or 144
local m=gMarioStates[0]
local camera=m~=nil and m.area~=nil and m.area.camera or nil
if camera==nil or camera.cutscene~=b_ then return false end
if not G.skips_bowser_intro()then return false end
camera.cutscene=0
OF.util.optional("play_cutscene",nil,camera)if m.action==ACT_READING_NPC_DIALOG then
set_mario_action(m,ACT_IDLE,0)end
local aH=obj_get_first_with_behavior_id(id_bhvBowser)while aH~=nil do
if aH.oBowserUnk88~=nil and aH.oBowserUnk88<2 then
aH.oBowserUnk88=2
end
aH=obj_get_next_with_same_behavior_id(aH)end
return true
end
hook_event(HOOK_UPDATE,function()tick()G.hold_steady()G.skip_bowser_intro()end)hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 then return end
if not G.active()then return end
local aj=OF.util.menu_has_screen()aC=(not aj)and(m.controller.stickX or 0)or 0
aD=(not aj)and(m.controller.stickY or 0)or 0
aE=(not aj)and(m.controller.extStickX or 0)or 0
aF=(not aj)and(m.controller.extStickY or 0)or 0
OF.input.hold(m)if not aj and G.watching==nil then a8(m)end
end,OF.LOCAL_MARIO)
local ax=GRAPH_RENDER_INVISIBLE or 16
G.inShot=false
G.poseLock=false
G.pose=nil
function G.toggle_in_shot()G.inShot=not G.inShot
return true
end
function G.toggle_pose_lock()G.poseLock=not G.poseLock
return true
end
function G.reset_screen()
local moved=false
if G.bars~=true then G.toggle_bars()moved=true end
if G.freeze then G.toggle_freeze()moved=true end
if G.mouseLook then G.toggle_mouse_look()moved=true end
if G.inShot then G.toggle_in_shot()moved=true end
if G.poseLock then G.toggle_pose_lock()moved=true end
if not G.controls_shown()then G.toggle_controls()moved=true end
return moved
end
function G.take_pose(m)if G.pose~=nil or m==nil or m.marioObj==nil then return end
local b0=m.marioObj.header.gfx.animInfo
if b0==nil then return end
G.pose={id=b0.animID,frame=b0.animFrame}end
function G.hold_pose(m)if m==nil or m.marioObj==nil then return false end
local bL=m.marioObj.header.gfx.animInfo
if bL==nil then return false end
G.take_pose(m)if bL.animID~=G.pose.id then
OF.util.optional("set_mario_animation",nil,m,G.pose.id)end
bL.animFrame=G.pose.frame
local now=OF.util.optional("get_area_update_counter",nil)if type(now)=="number"then bL.animTimer=now end
return true
end
G.climbDown=false
function G.climbing(m)if m==nil or m.action==nil then return false end
if((m.action or 0)&(ACT_FLAG_ON_POLE or 0x00100000))~=0 then return true end
local kit=OF.kit
if kit~=nil and kit.ACT_CAT_CLIMB~=nil and m.action==kit.ACT_CAT_CLIMB then return true end
local modes=OF.gamemodes
local cr=modes~=nil and modes.current~=nil and modes.current()or nil
if cr~=nil and type(cr.climbViewAside)=="function"then
local ok,aside=pcall(cr.climbViewAside,m)if ok and aside==true then return true end
end
return false
end
function G.climb_view(m)if m==nil or m.playerIndex~=0 or gFirstPersonCamera==nil then return false end
local up=G.climbing(m)if up and gFirstPersonCamera.enabled==true then
G.climbDown=true
G.climbGroup=OF.util.asks(OF.groups,"mine")and OF.groups.mine()or nil
OF.util.optional("set_first_person_enabled",nil,false)return true
end
if not up and G.climbDown then
G.climbDown=false
local same=G.climbGroup==(OF.util.asks(OF.groups,"mine")and OF.groups.mine()or nil)G.climbGroup=nil
if not same then return false end
OF.util.optional("set_first_person_enabled",nil,true)return true
end
return false
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)G.climb_view(m)end,OF.LOCAL_MARIO)
function G.hide_own_body(m)if m==nil or m.playerIndex~=0 or m.marioObj==nil then return false end
if av()~=true then return false end
local b1=m.marioObj.header.gfx.node
if not OF.util.has_flag(b1.flags,ax)then b1.flags=b1.flags+ax end
return true
end
hook_event(HOOK_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 then return end
G.hide_own_body(m)if not G.active()then
G.pose=nil
return
end
local cH=m.marioObj
if cH==nil then return end
G.take_pose(m)if G.poseLock then G.hold_pose(m)end
if G.inShot then return end
local b2=cH.header.gfx.node
if OF.util.has_flag(b2.flags,ax)then return end
b2.flags=b2.flags+ax
end,OF.LOCAL_MARIO)
local aP=0.115
G.showControls=true
G.FLY_HINTS={{"move","Fly"},{{pad="R",padText="R/L",key="R/L"},"Up / down"},{"jump","Faster"},}G.LOOK_HINT={"camera","Look"}
function G.controls_shown()return G.showControls~=false
end
function G.toggle_controls()G.showControls=not G.controls_shown()return true
end
function G.control_hints()return{G.FLY_HINTS[1],G.LOOK_HINT,G.FLY_HINTS[2],G.FLY_HINTS[3]}end
local function bP()if not G.active()then return end
if OF.util==nil or type(OF.util.rect)~="function"then return end
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
local az=djui_hud_get_screen_width()
local P=djui_hud_get_screen_height()if G.bars then
local cs=math.floor(P*aP)
OF.util.rect(0,0,az,cs,0,0,0,255)
OF.util.rect(0,P-cs,az,cs,0,0,0,255)end
local scale=0.7
local aM=OF.util.line_height(scale)
local degrees=math.floor(OF.util.optional("get_current_fov",G.lens_step(G.lens).degrees)+0.5)
local line=OF.lang.fill("@ - @",G.playing()and OF.lang.t("playing")or G.pace_name(),degrees.." deg - "..#G.marks.." points")
local bQ=OF.util.width(line,scale)
local cb=math.floor(P*aP)+aM
OF.util.text(line,az-bQ-aM,P-cb,scale,220,220,220,200)if G.controls_shown()and OF.util.asks(OF.hud,"hints")then
local H=OF.hud
local size=H.HINT_SIZE or 22
local y
if G.bars then
local cI=math.floor(P*aP)y=P-cI+math.floor((cI-size)/2)else
y=P-cb-size-aM
end
G.hintsDrawnAt=y
H.hints(G.control_hints(),{y=y})end
end
G.render=bP
hook_event(HOOK_ON_HUD_RENDER,function()bP()end,{group="FREE"})
function G.build_page(panel)
local rows={}table.insert(rows,panel.label_row("A camera of your own. Your Mario stays where he is."))if G.on then
table.insert(rows,panel.with_help(panel.row("Put the camera back",160,255,160,function()G.stop()end),
OF.lang.t("the game takes its camera back and you are where you left")))else
table.insert(rows,panel.with_help(panel.row("Take the camera",255,220,120,function()OF.util.report(G.start())end),
OF.lang.t("the stick flies the camera - your Mario stands still")))
local bR=OF.util.mode_notice("photo")if bR~=nil then table.insert(rows,panel.label_row(bR))end
end
table.insert(rows,panel.with_help(panel.header_row("The shot"),"what the camera sees and how quickly it moves while you fly it"))table.insert(rows,panel.with_help(panel.with_right(panel.row(OF.lang.t("Lens"),255,255,255,function()G.step_lens(1)end),
OF.lang.fill("@ (@ deg)",G.lens_step(G.lens).name,G.lens_step(G.lens).degrees)),
OF.lang.t("how much of the level fits in the shot")))table.insert(rows,panel.with_help(panel.with_right(panel.row(OF.lang.t("Pace"),255,255,255,function()G.step_pace(1)end),
OF.lang.t(G.pace_name())),
OF.lang.t("how fast the stick flies the camera")))table.insert(rows,panel.label_row("How fast noclip flies, too - they share one ladder."))table.insert(rows,panel.with_help(panel.row(panel.tick(G.bars,OF.lang.t("Black bars")),255,255,255,function()G.toggle_bars()end),
OF.lang.t("a strip top and bottom, so the shot is the shape of a film")))table.insert(rows,panel.with_help(panel.row(panel.tick(G.freeze,OF.lang.t("Hold the level still")),255,255,255,function()G.toggle_freeze()end),
OF.lang.t("stops the level's own moving parts while you line a shot up")))table.insert(rows,panel.label_row("The level holds still; people keep moving."))table.insert(rows,panel.with_help(panel.row(panel.tick(G.inShot,OF.lang.t("Put yourself in the shot")),255,255,255,function()G.toggle_in_shot()end),
OF.lang.t("your own Mario stays in your picture instead of stepping out")))table.insert(rows,panel.with_help(panel.row(panel.tick(G.poseLock,OF.lang.t("Hold your pose")),255,255,255,function()G.toggle_pose_lock()end),
OF.lang.t("frozen mid-move as you were when you took the camera")))table.insert(rows,panel.with_help(panel.row(panel.tick(G.mouseLook,OF.lang.t("Mouse look")),255,255,255,function()G.toggle_mouse_look()end),
OF.lang.t("steers the look with the mouse too, grabbed while this is on")))table.insert(rows,panel.with_help(panel.row(panel.tick(G.controls_shown(),OF.lang.t("On-screen controls")),255,255,255,function()G.toggle_controls()end),
OF.lang.t("the buttons and what they do, in the corner - noclip's too")))if G.roll~=0 then
table.insert(rows,panel.with_help(panel.row("Level the horizon",255,255,255,function()G.level_horizon()end),
OF.lang.t("takes the roll back out, so the shot sits square again")))end
table.insert(rows,panel.with_help(panel.header_row("The subject"),"who the camera is pointed at, and the framings it drops into"))table.insert(rows,panel.with_help(panel.with_right(panel.row(OF.lang.t("Follow"),255,255,255,function()G.step_watch(1)end),G.watch_name()or OF.lang.t("nobody")),
OF.lang.t("keeps the camera pointed at one person while you fly it")))
local bd={}for index=1,G.shot_count()do
local ct=G.shot(index)table.insert(bd,panel.with_help(panel.row(OF.lang.t(ct.name),255,255,255,
function()OF.util.report(G.frame_shot(index))end),
OF.lang.t(ct.help)))end
if#bd>1 and type(panel.pop_row)=="function"then
table.insert(rows,panel.with_help(panel.pop_row(OF.lang.t("Frame a shot..."),bd),
OF.lang.t("over the shoulder, low and looking up, or the establishing shot")))else
for _,r in ipairs(bd)do table.insert(rows,r)end
end
table.insert(rows,panel.label_row("A framing goes where the shot says. Nothing checks the wall."))table.insert(rows,panel.with_help(panel.header_row("The move"),"a flight saved as a run of points, and the press that flies it"))table.insert(rows,panel.with_help(panel.with_right(panel.row(OF.lang.t("Take a point here"),255,220,120,function()OF.util.report(G.mark())end),
OF.lang.fill("@ so far",#G.marks)),
OF.lang.t("saves where the camera is standing as one step of a move")))table.insert(rows,panel.with_help(panel.with_right(panel.row(OF.lang.t("Time to each point"),255,255,255,function()G.step_travel(1)end),
OF.lang.fill("@ frames",G.travel_frames())),G.cuts()and OF.lang.t("how long the camera stands at a point before it jumps")or OF.lang.t("how long the camera takes to fly from one point to the next")))table.insert(rows,panel.with_help(panel.with_right(panel.row(OF.lang.t("How it plays"),255,255,255,function()G.step_play_style(1)end),
OF.lang.t(G.play_stop(G.playStyle).name)),
OF.lang.t(G.play_stop(G.playStyle).help)))if#G.marks>0 then
table.insert(rows,panel.with_help(panel.row("Remove the last point",255,200,120,function()OF.util.report(G.drop_last())end),
OF.lang.t("takes the newest point off - the rest of the move stands")))table.insert(rows,panel.with_help(panel.confirm_row("camclear","Remove them all",255,140,90,function()G.clear_marks()end),
OF.lang.t("throws the whole move away - a saved slot is untouched")))end
if G.playing()then
table.insert(rows,panel.with_help(panel.row("Stop the move",160,255,160,function()G.stop_playing()end),
OF.lang.t("the camera stays where the move had got to")))else
table.insert(rows,panel.with_help(panel.with_right(panel.row(OF.lang.t("Play it"),160,255,160,function()OF.util.report(G.play())end),G.plays_for_ever()and OF.lang.fill("@ frames, then again",G.play_length())or OF.lang.fill("@ frames",G.play_length())),G.cuts()and OF.lang.t("cuts the camera between every point, on the beat above")or OF.lang.t("flies the camera through every point in the order taken")))end
local aW=rows
rows={}for aA=1,G.SLOTS do
local cu=G.slot_head(aA)if cu==nil then
table.insert(rows,panel.with_help(panel.with_right(panel.row(OF.lang.fill("Slot @",aA),255,255,255,function()OF.util.report(G.save(aA))end),
OF.lang.t("empty")),
OF.lang.t("keeps the move in hand on this machine, for later")))else
table.insert(rows,panel.with_help(panel.with_right(panel.confirm_row("camload"..aA,
OF.lang.fill("Slot @",aA),255,255,255,
function()OF.util.report(G.load(aA))end),cu.count.." points, "..G.slot_place(aA)),
OF.lang.t("loads it, and whatever points are in hand are lost")))table.insert(rows,panel.with_help(panel.confirm_row("camdel"..aA,
OF.lang.fill("   Clear slot @",aA),255,140,90,function()G.forget(aA)end),
OF.lang.t("empties the slot - what is in hand is untouched")))end
end
local kept=0
for cV=1,G.SLOTS do if G.slot_head(cV)~=nil then kept=kept+1 end end
if type(panel.pop_row)=="function"then
table.insert(aW,panel.with_help(panel.with_right(panel.pop_row(OF.lang.t("Saved moves..."),rows),
OF.lang.fill("@ of @",tostring(kept),tostring(G.SLOTS))),
OF.lang.t("three slots for the flight in hand - yours, and they outlive the level")))else
for _,r in ipairs(rows)do table.insert(aW,r)end
end
rows=aW
table.insert(rows,panel.back_row())return rows
end
