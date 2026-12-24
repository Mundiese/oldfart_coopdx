local P=OF.bind("get_first_person_enabled",false)
OF=OF or{}
OF.camset=OF.camset or{}
local G=OF.camset
G.HOLDER="camset"G.KEY_PREFIX="ofCs_"
local O={"your own","slow","calm","medium","quick","fast"}
local N={nil,15,30,50,75,100}G.LIST={{key="invx",group="look",name="Invert left-right",help="right on the stick or the mouse turns the view left - every camera, first person too",names={"off","on"},values={false,true}},{key="invy",group="look",name="Invert up-down",help="up on the stick or the mouse looks down - every camera, first person too",names={"off","on"},values={false,true}},{key="t_dist",group="third",name="Distance",help="how far behind you the camera sits"},{key="t_height",group="third",name="Height",help="the camera raised or lowered over you",names={"your own","lower","a little higher","higher","much higher"},values={nil,-60,60,140,240}},{key="t_angle",group="third",name="Angle",help="how steeply the camera looks down at you",names={"your own","flatter","a little steeper","steeper","from above"},values={nil,-8,8,16,28}},{key="t_fov",group="third",name="Field of view",help="how wide the picture is",names={"your own","45","55","65","75","90","115"},values={nil,45,55,65,75,90,115},store="t_fov3",was={{key="t_fov2",map={1,2,2,2,3,4,5,6,7}},{key="t_fov",map={1,2,2,3,4,5}}}},{key="t_stiff",group="third",name="Follow stiffness",help="how tightly the camera keeps behind you",names={"your own","loose","medium","firm","rigid"},values={nil,20,50,80,100}},{key="t_swivel",group="third",name="Swing speed",help="how fast the camera turns round behind you",names={"your own","slow","medium","quick","fast"},values={nil,15,45,75,100}},{key="t_sensx",group="third",name="Sensitivity left-right",help="how fast the stick and the mouse turn the camera",names=O,values=N},{key="t_sensy",group="third",name="Sensitivity up-down",help="how fast the stick and the mouse tilt the camera",names=O,values=N},{key="f_fov",group="first",name="Field of view",help="how wide the picture is, seen from Mario's eyes",names={"your own","30","60","70","80","90","100","115"},values={nil,30,60,70,80,90,100,115},store="f_fov2",was={key="f_fov",map={1,3,4,5,6,7}}},{key="f_sensx",group="first",name="Sensitivity left-right",help="how fast you turn your head",names=O,values=N},{key="f_sensy",group="first",name="Sensitivity up-down",help="how fast you look up and down",names=O,values=N},{key="f_aim",group="first",name="Aim sensitivity (L)",help="how fast you turn while L is held",names={"as normal","a little slower","half","a third"},values={1,0.75,0.5,0.33}},{key="f_smooth",group="first",name="Smoothing",help="how softly the view follows the stick and the mouse",names={"none","light","medium","heavy"},values={0,0.35,0.55,0.75}},{key="f_gunfov",group="first",name="Weapon field of view",help="how big the gun in your hands looks",names={"the mod's own","smaller","bigger"},values={0,10,-6}},{key="f_gunpos",group="first",name="Weapon position",help="where the gun sits on the screen",names={"the mod's own","lower","nearer the middle","further out","higher"},values={nil,{0,0.04},{-0.05,0},{0.05,0},{0,-0.03}}},{key="f_bob",group="first",name="Head bob",help="the gun sways as you run",names={"on","off"},values={1,0}},{key="f_eye",group="first",name="Eye height",help="your eyes a little lower or higher",names={"your own","lower","a little lower","a little higher","higher"},values={nil,-30,-12,12,30}},{key="f_cross",group="first",name="Crosshair",help="the crosshair's shape",names={"the mod's own","dot","cross","circle","off"},values={nil,"dot","cross","circle","off"}},{key="f_crosssize",group="first",name="Crosshair size",help="how big your own crosshair is",deadIf="cross_off",names={"medium","small","large"},values={1,0.7,1.5}},{key="f_crosscol",group="first",name="Crosshair colour",help="the colour of your own crosshair",deadIf="cross_off",names={"white","green","cyan","yellow","pink","red"},values={{255,255,255},{90,255,120},{90,230,255},{255,235,70},{255,120,220},{255,80,70}}},}G.BY_KEY={}for _,s in ipairs(G.LIST)do G.BY_KEY[s.key]=s end
local ag={}
local function R()return OF.util end
function G.names(key)
local s=G.BY_KEY[key]if s==nil then return{}end
if key=="t_dist"then
local F=OF.camfeel
return F~=nil and F.DISTANCE_NAMES or{"your own"}end
return s.names
end
function G.index(key)
local s=G.BY_KEY[key]if s==nil then return 1 end
if key=="t_dist"then
local F=OF.camfeel
return F~=nil and type(F.distance_index)=="function"and F.distance_index()or 1
end
local i=ag[key]if i==nil then
i=1
local u=R()if u~=nil and type(u.stored_integer)=="function"then
local ok,v=pcall(u.stored_integer,G.KEY_PREFIX..(s.store or key),-1)
local aC=s.was~=nil and(s.was.key~=nil and{s.was}or s.was)or nil
for _,was in ipairs(aC or{})do
if ok and type(v)=="number"and v>=1 then break end
local aL,old=pcall(u.stored_integer,G.KEY_PREFIX..was.key,-1)if aL and type(old)=="number"and was.map[old]~=nil then
ok,v=true,was.map[old]if type(u.store_integer)=="function"then
pcall(u.store_integer,G.KEY_PREFIX..s.store,v)end
end
end
if ok and type(v)=="number"and s.names[v]~=nil then
i=v
elseif s.group=="look"then
return G.seed_invert(key)end
end
ag[key]=i
end
return i
end
G.LEGACY_INVY={"f_invy","t_invy"}
function G.seed_invert(key)
local u=R()
local want=false
local found=false
if key=="invy"and u~=nil and type(u.stored_integer)=="function"then
for _,old in ipairs(G.LEGACY_INVY)do
local ok,v=pcall(u.stored_integer,G.KEY_PREFIX..old,1)if not found and ok and(v==2 or v==3)then want,found=v==3,true end
end
end
if not found and u~=nil then
local aV=key=="invx"and"cam.invertX"or"cam.invertY"
local aD=key=="invx"and"camera_config_is_x_inverted"or"camera_config_is_y_inverted"
local am=type(u.setting_was)=="function"and u.setting_was(aV)or nil
if am==nil then am=u.optional(aD,key=="invy")end
if key=="invx"then want=am==true else want=am~=true end
end
local i=want and 2 or 1
local aB=gMarioStates~=nil and gMarioStates[0]or nil
if aB==nil or aB.marioObj==nil then return i end
ag[key]=i
if u~=nil and type(u.store_integer)=="function"then pcall(u.store_integer,G.KEY_PREFIX..key,i)end
G.dirty=true
return i
end
function G.inverts()return G.value("invx")==true,G.value("invy")==true
end
function G.value(key)
local s=G.BY_KEY[key]if s==nil or s.values==nil then return nil end
return s.values[G.index(key)]end
function G.set_index(key,i)
local s=G.BY_KEY[key]if s==nil then return nil end
local names=G.names(key)i=math.floor(tonumber(i)or 1)if i<1 or i>#names then return G.index(key)end
if key=="t_dist"then
local F=OF.camfeel
if F~=nil and type(F.step_distance)=="function"then
local guard=0
while F.distance_index()~=i and guard<#names do
F.step_distance(1)guard=guard+1
end
end
return G.index(key)end
ag[key]=i
local u=R()if u~=nil and type(u.store_integer)=="function"then pcall(u.store_integer,G.KEY_PREFIX..(s.store or key),i)end
G.dirty=true
return i
end
function G.step(key,dir)
local n=#G.names(key)if n==0 then return nil end
local i=((G.index(key)-1+(dir or 1))%n)+1
return G.set_index(key,i)end
function G.forget()for _,s in ipairs(G.LIST)do
if s.key~="t_dist"then G.set_index(s.key,1)end
end
ag={}return true
end
function G.reset_screen()
local moved=false
for _,s in ipairs(G.LIST)do
if G.index(s.key)~=1 then moved=true end
end
if not moved then return false end
G.forget()G.set_index("t_dist",1)return true
end
G.OWN_CAMERA={skyaces=true,blastgrid=true,downhill=true,knockout=true,lasttile=true,neonwake=true,swarmblaster=true,teeter=true}
local function asks(t,name)return t~=nil and type(t[name])=="function"end
function G.first_person()
local u=R()return u~=nil and P()==true
end
function G.camera_owned(ao)if not ao and asks(OF.studiocam,"driving")and OF.studiocam.driving()then return true end
if asks(OF.venues,"holds_camera")and OF.venues.holds_camera()then return true end
if asks(OF.replay,"playing")and OF.replay.playing()then return true end
if asks(OF.replay,"holds_camera")and OF.replay.holds_camera()then return true end
if asks(OF.spectate,"is_active")and OF.spectate.is_active()then return true end
local C=OF.camera
if asks(C,"active")and C.active()then return true end
if asks(C,"lend_live")and C.lend_live()then return true end
if asks(C,"driving")and C.driving()then return true end
if asks(OF.director,"holds_camera")and OF.director.holds_camera()then return true end
if asks(OF.modifiers,"camera_is_held")and OF.modifiers.camera_is_held()then return true end
if OF.gravcam~=nil and asks(OF.gravcam,"owns")and OF.gravcam.owns()then return true end
local modes=OF.gamemodes
local aE=asks(modes,"current")and modes.current()or nil
if aE~=nil and asks(modes,"is_running")and modes.is_running()and asks(OF.groups,"round_here")and OF.groups.round_here()then
if aE.fixedCamera==true or G.OWN_CAMERA[aE.key]then return true end
end
return false
end
function G.in_round()return OF.groups.plays(0)==true
end
function G.view_first()
local F=OF.camfeel
if asks(F,"view_first")then return F.view_first()end
local a1=OF.pause
if a1~=nil and a1.viewWanted~=nil then return a1.viewWanted==true end
return G.first_person()end
function G.view_reason()
local F=OF.camfeel
if asks(F,"view_locked")then return F.view_locked()end
if G.in_round()then return"A round decides the view"end
if R()~=nil and R().binding("set_first_person_enabled")==nil then return"Not in this build"end
return nil
end
function G.set_view(first)
local M=OF.modifiers
if asks(M,"level")and M.level("view")>0 and asks(M,"set_mine")then
pcall(M.set_mine,"view",false)end
local F=OF.camfeel
if asks(F,"set_view")then return F.set_view(first)end
local a0=OF.pause
if a0==nil then return false end
a0.viewWanted=first==true
if asks(a0,"apply_view")then a0.apply_view()end
return true
end
function G.third_fov()if G.camera_owned()then return nil end
return G.value("t_fov")end
function G.first_fov()if G.camera_owned()then return nil end
return G.value("f_fov")end
local T={}
local function ap(aa,ax,aF,value)
local u=R()if u==nil or type(u.lend_setting)~="function"then return false end
if value==nil then
if T[aa]~=nil then
u.return_setting(aa,G.HOLDER)T[aa]=nil
end
return false
end
if T[aa]~=value or u.optional(ax,value)~=value then
u.lend_setting(aa,G.HOLDER,ax,aF,value)T[aa]=value
end
return true
end
G.lent=T
function G.apply_engine()
local a_=G.first_person()ap("cam.decel","camera_config_get_deceleration","camera_config_set_deceleration",G.value("t_stiff"))ap("cam.aggression","camera_config_get_aggression","camera_config_set_aggression",G.value("t_swivel"))ap("cam.sensitivity","camera_config_get_x_sensitivity","camera_config_set_x_sensitivity",G.value("t_sensx"))ap("cam.sensitivityY","camera_config_get_y_sensitivity","camera_config_set_y_sensitivity",G.value("t_sensy"))G.invert_engine()G.free_frame(a_)return a_
end
function G.invert_engine()
local u=R()if u==nil or type(u.lend_setting)~="function"then return false end
local x,y=G.inverts()
local aG={{"cam.invertX","camera_config_is_x_inverted","camera_config_invert_x",x},{"cam.invertY","camera_config_is_y_inverted","camera_config_invert_y",not y},}for _,p in ipairs(aG)do
local ah,ay,aH,value=p[1],p[2],p[3],p[4]
local alone=type(u.setting_count)~="function"or u.setting_count(ah)<=(T[ah]~=nil and 1 or 0)if T[ah]~=value or(alone and u.optional(ay,value)~=value)then
u.lend_setting(ah,G.HOLDER,ay,aH,value)T[ah]=value
end
end
return true
end
G.FREE_ROWS={"t_stiff","t_swivel","t_sensx","t_sensy"}
function G.free_wanted(a2)if a2 or G.camera_owned()then return false end
for _,key in ipairs(G.FREE_ROWS)do
if G.value(key)~=nil then return true end
end
return false
end
function G.free_frame(a3)
local u=R()if u==nil or type(u.lend_free_cam_on)~="function"then return false end
local want=G.free_wanted(a3)if want and not G.freeLent then
G.freeLent=u.lend_free_cam_on(G.HOLDER)==true
elseif not want and G.freeLent then
u.return_free_cam(G.HOLDER)G.freeLent=false
end
return G.freeLent==true
end
G.FREE_NOTE="Free camera on (for these settings)"G.FREE_HELP="stiffness, swing speed and sensitivity are the free camera's own dials - set them all back to your own for your normal camera"
function G.free_note()G.free_frame(G.first_person())if G.freeLent==true then return G.FREE_NOTE end
return nil
end
function G.lens_frame()
local h,a=G.value("t_height"),G.value("t_angle")if h==nil and a==nil then return false end
if G.first_person()or G.camera_owned()then return false end
local s=gLakituState
local m=gMarioStates~=nil and gMarioStates[0]or nil
if s==nil or s.pos==nil or s.focus==nil or m==nil then return false end
if m.area~=nil and m.area.camera~=nil and(m.area.camera.cutscene or 0)~=0 then return false end
local fx,fy,fz=s.focus.x,s.focus.y,s.focus.z
local dx,dy,dz=s.pos.x-fx,s.pos.y-fy,s.pos.z-fz
local ab=math.sqrt(dx*dx+dz*dz)if ab<1 then return false end
if a~=nil then
local d=math.sqrt(ab*ab+dy*dy)
local ae=math.atan(dy,ab)+math.rad(a)ae=math.max(math.rad(-30),math.min(math.rad(80),ae))
local nf=d*math.cos(ae)dx,dz=dx/ab*nf,dz/ab*nf
dy=d*math.sin(ae)end
if h~=nil then dy=dy+h end
s.pos.x,s.pos.y,s.pos.z=fx+dx,fy+dy,fz+dz
return true
end
function G.fp_drives()
local ix,iy=G.inverts()return ix or iy or G.value("f_sensx")~=nil or G.value("f_sensy")~=nil
or(G.value("f_aim")or 1)~=1 or(G.value("f_smooth")or 0)>0
end
local J={yaw=nil,pitch=nil,tyaw=nil,tpitch=nil,mine=false,eyeAdded=0}G.look=J
local function X(v)return((math.floor(v)+0x8000)%0x10000)-0x8000 end
function G.fp_frame(m)
local fp=gFirstPersonCamera
if m==nil or m.playerIndex~=0 or fp==nil then return false end
local aq=G.first_person()and G.fp_drives()and not G.camera_owned()and not(asks(OF.panel,"holds_view")and OF.panel.holds_view())if aq and OF.util.look_held_by_other(G.HOLDER)then aq=false end
if not aq then
if J.mine then
OF.util.look_free(G.HOLDER)J.mine=false
end
J.yaw,J.pitch=nil,nil
return false
end
if not J.mine then
J.mine=true
OF.util.look_hold(G.HOLDER,true,true)J.yaw,J.pitch=fp.yaw or 0,fp.pitch or 0
J.tyaw,J.tpitch=J.yaw,J.pitch
end
local c=m.controller
local u=R()
local sx=G.value("f_sensx")or tonumber(u.optional("camera_config_get_x_sensitivity",50))or 50
local sy=G.value("f_sensy")or tonumber(u.optional("camera_config_get_y_sensitivity",50))or 50
local kx,ky=0.3*sx,0.4*sy
local ai=c~=nil and(c.buttonDown or 0)or 0
local aU=OF.util.has_flag(ai,L_TRIG or 0x20)if aU then
local f=G.value("f_aim")or 1
kx,ky=kx*f,ky*f
end
local ex=c~=nil and(c.extStickX or 0)or 0
local ey=c~=nil and(c.extStickY or 0)or 0
if ex==0 then
ex=((OF.util.has_flag(ai,L_CBUTTONS or 0x2)and 1 or 0)-(OF.util.has_flag(ai,R_CBUTTONS or 0x1)and 1 or 0))*32
end
if ey==0 then
ey=((OF.util.has_flag(ai,U_CBUTTONS or 0x8)and 1 or 0)-(OF.util.has_flag(ai,D_CBUTTONS or 0x4)and 1 or 0))*24
end
local mx=tonumber(u.optional("djui_hud_get_raw_mouse_x",0))or 0
local my=tonumber(u.optional("djui_hud_get_raw_mouse_y",0))or 0
local aW,aX=G.inverts()
local aj=-ky*(ey-1.5*my)if aX then aj=-aj end
local aA=kx*(ex-1.5*mx)if aW then aA=-aA end
J.tyaw=J.tyaw+X((fp.yaw or 0)-J.yaw)J.tpitch=J.tpitch+((fp.pitch or 0)-J.pitch)if aU and fp.centerL then
J.tyaw=(m.faceAngle.y or 0)+0x8000
else
J.tyaw=J.tyaw+aA
end
J.tpitch=math.max(-0x3F00,math.min(0x3F00,J.tpitch+aj))
local k=1-(G.value("f_smooth")or 0)J.yaw=J.yaw+X(J.tyaw-J.yaw)*k
J.pitch=J.pitch+(J.tpitch-J.pitch)*k
fp.yaw=X(J.yaw)fp.pitch=math.floor(J.pitch+0.5)J.pitch=fp.pitch
J.yaw=fp.yaw
J.tyaw=X(J.tyaw)return true
end
function G.eye_want()if not G.first_person()or G.camera_owned()then return 0 end
return G.value("f_eye")or 0
end
function G.eye_add(m)
local aM=gFirstPersonCamera
if m==nil or m.playerIndex~=0 or aM==nil or aM.offset==nil then return end
if OF.util.asks(OF.modifiers,"eyes_following")and OF.modifiers.eyes_following()then return end
local want=(G.first_person()and not G.camera_owned())and G.value("f_eye")or nil
if want~=nil then
aM.offset.y=(aM.offset.y or 0)+want
J.eyeAdded=want
end
end
function G.eye_take(m)
local aN=gFirstPersonCamera
if m==nil or m.playerIndex~=0 or aN==nil or aN.offset==nil then return end
if J.eyeAdded~=0 then
aN.offset.y=(aN.offset.y or 0)-J.eyeAdded
J.eyeAdded=0
end
end
function G.gun_offsets(dx,dy,av,aO)
local aI=G.value("f_gunpos")if type(aI)=="table"then dx,dy=dx+aI[1],dy+aI[2]end
av=av+(G.value("f_gunfov")or 0)return dx,dy,av,aO
end
function G.draw_crosshair(a4,a5)
local shape=G.value("f_cross")if shape==nil then return nil end
if shape=="off"then return true end
local U=OF.hud
if U==nil or type(U.rect)~="function"then return nil end
local k=G.value("f_crosssize")or 1
local col=G.value("f_crosscol")or{255,255,255}
local cx,cy=a4/2,a5/2
if shape=="dot"then
local r=math.max(2,math.floor(3*k))U.rect(cx-r-1,cy-r-1,2*r+2,2*r+2,"outline",160)U.rect(cx-r,cy-r,2*r,2*r,col,240)elseif shape=="cross"then
local ad,t=math.floor(10*k),math.max(2,math.floor(2*k))U.rect(cx-ad-1,cy-t/2-1,2*ad+2,t+2,"outline",150)U.rect(cx-t/2-1,cy-ad-1,t+2,2*ad+2,"outline",150)U.rect(cx-ad,cy-t/2,2*ad,t,col,235)U.rect(cx-t/2,cy-ad,t,2*ad,col,235)else
local r=11*k
local step=math.pi/8
for i=0,15 do
local a=i*step
U.rect(cx+math.cos(a)*r-1,cy+math.sin(a)*r-1,2,2,col,230)end
U.rect(cx-1,cy-1,2,2,col,230)end
return true
end
function G.mod_cross_style()if not G.first_person()then return nil,1 end
local k=G.value("f_crosssize")or 1
local col=G.index("f_crosscol")~=1 and G.value("f_crosscol")or nil
return col,k
end
function G.own_crosshair(a6,a7)if G.value("f_cross")==nil or not G.first_person()then return false end
return G.draw_crosshair(a6,a7)==true
end
local function aw(s)return{name=s.name,kind="choice",options=G.names(s.key),index=G.index(s.key),step=function(dir)G.step(s.key,dir)end,key=s.key}end
function G.dead(s)if s==nil or s.deadIf==nil then return false end
if s.deadIf=="cross_off"then return G.value("f_cross")=="off"end
return false
end
function G.group_rows(group)
local rows={}for _,s in ipairs(G.LIST)do
if s.group==group and not G.dead(s)then rows[#rows+1]=aw(s)end
end
return rows
end
function G.view_row()if G.in_round()then return nil end
local why=G.view_reason()return{name="View",kind="choice",options={"Third person","First person"},index=G.view_first()and 2 or 1,reason=why~="A round decides the view"and why or nil,step=function()G.set_view(not G.view_first())end,key="view"}end
function G.pause_rows(sub)if sub=="third"or sub=="first"then return G.group_rows(sub)end
local rows={}
local aJ=G.view_row()if aJ~=nil then rows[#rows+1]=aJ end
for _,r in ipairs(G.group_rows("look"))do rows[#rows+1]=r end
rows[#rows+1]={name="Third person camera...",act="sub",sub="camera:third"}rows[#rows+1]={name="First person camera...",act="sub",sub="camera:first"}return rows
end
function G.build_page(panel)
local rows={}
local ak=G.view_row()if ak~=nil then
local r=panel.row(OF.lang.t("View"),255,255,255,function()if ak.reason~=nil then return OF.util.report(false,ak.reason)end
G.set_view(not G.view_first())end)r=panel.with_right(r,OF.lang.t(ak.options[ak.index]))table.insert(rows,panel.with_help(r,OF.lang.t("which camera you play with outside the rounds - a round decides its own")))end
if G.free_note()~=nil then
table.insert(rows,panel.info_row(OF.lang.t(G.FREE_NOTE),OF.lang.t(G.FREE_HELP),255,214,92))end
local aK={look={"Every camera","how the stick and the mouse turn every camera - first and third person, rides and the modes' own cameras"},third={"Third person","the camera behind you - the pause screen's Third person camera"},first={"First person","the view through Mario's eyes - the pause screen's First person camera"},}for _,group in ipairs({"look","third","first"})do
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t(aK[group][1])),OF.lang.t(aK[group][2])))for _,s in ipairs(G.LIST)do
if s.group==group and not G.dead(s)then
local key=s.key
local names=G.names(key)
local at=G.index(key)
local r
if type(s.values)=="table"and#s.values==2 and s.values[1]==false and s.values[2]==true then
r=panel.row(panel.tick(G.value(key)==true,OF.lang.t(s.name)),255,255,255,
function()G.step(key,1)end)else
r=panel.row(OF.lang.t(s.name),255,255,255,function()G.step(key,1)end)r=panel.with_right(r,OF.lang.t(names[at]or""))r=panel.with_slider(r,at-1,#names-1,function(wanted)G.set_index(key,wanted+1)end)end
r.key="camset:"..key
table.insert(rows,panel.with_help(r,OF.lang.t(s.help)))end
end
if group=="look"and OF.util.asks(OF.camera,"set_steady")then
table.insert(rows,panel.with_help(panel.row(panel.tick(OF.camera.steady_on(),
OF.lang.t("Hold my camera steady")),255,255,255,
function()
OF.util.report(OF.camera.set_steady(not OF.camera.steady_on()))end),
OF.lang.t("no screen shake on your screen; a round you play in keeps its own")))if OF.util.asks(OF.warp,"camera_holds")and OF.util.asks(OF.warp,"hold_camera")then
table.insert(rows,panel.with_help(panel.row(panel.tick(OF.warp.camera_holds(),
OF.lang.t("The size may steady your camera")),255,255,255,function()OF.warp.hold_camera()end),
OF.lang.t("in a tall course the game's camera cannot follow a fall at its own rate - untick and the fall is left to it, while the drawn angle is put back either way")))end
local aZ=OF.gravity
if aZ~=nil and type(aZ.cfg)=="table"and type(aZ.set_cam_rotate)=="function"then
table.insert(rows,panel.with_help(panel.row(panel.tick(aZ.cfg.camRotate,
OF.lang.t("The camera turns with it")),255,255,255,
function()aZ.set_cam_rotate(not aZ.cfg.camRotate)end),
OF.lang.t("when gravity is turned, the wall you stand on is the bottom of the screen - off keeps the game's camera upright")))end
end
end
table.insert(rows,panel.back_row())return rows
end
hook_event(HOOK_UPDATE,function()G.apply_engine()end)hook_event(HOOK_ON_PLAY_MODE_UPDATE,function(al)if al~=nil and al~=(PLAY_MODE_NORMAL or 0)then return end
G.lens_frame()end)hook_event(HOOK_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 then return end
OF.util.look_apply()G.fp_frame(m)G.eye_add(m)end,OF.LOCAL_MARIO)hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 then return end
G.eye_take(m)end,OF.LOCAL_MARIO)
function G.carry_over()
local F=OF.camfeel
if F==nil or type(F.speed_index)~="function"then return false end
local moved=false
local sp=F.speed_index()if sp~=1 then
G.set_index("t_sensx",sp)G.set_index("t_sensy",sp)
local guard=0
while F.speed_index()~=1 and guard<8 do F.step_speed(1)guard=guard+1 end
moved=true
end
if type(F.invert_index)=="function"then
local az=F.invert_index()if az~=1 then
G.set_index("invx",(az==4 or az==5)and 2 or 1)G.set_index("invy",(az==3 or az==5)and 2 or 1)
local guard=0
while F.invert_index()~=1 and guard<8 do F.step_invert(1)guard=guard+1 end
moved=true
end
end
return moved
end
hook_event(HOOK_ON_MODS_LOADED,function()pcall(G.carry_over)
local panel=OF.panel
if panel~=nil and type(panel.PAGES)=="table"and panel.PAGES.camset==nil then
panel.PAGES.camset={title="Camera settings",tab="me",up="client",build=function()return G.build_page(panel)end}end
local S=OF.shooter
if S~=nil and type(S.view_offsets)=="function"and not G.wrappedGun then
local aP=S.view_offsets
S.view_offsets=function(phase,bob,aY,aQ)
local dx,dy,aR,aS=aP(phase,(bob or 0)*(G.value("f_bob")or 1),aY,aQ)return G.gun_offsets(dx,dy,aR,aS)end
G.wrappedGun=true
end
local A=OF.arms
if A~=nil and type(A.draw_crosshair)=="function"and not G.wrappedCross then
local aT=A.draw_crosshair
A.draw_crosshair=function(sw,sh,m)if G.value("f_cross")~=nil and type(A.weapon)=="function"and A.weapon()~=nil then
if OF.util.asks(OF.wpnanim,"ads_hides_cross")and OF.wpnanim.ads_hides_cross()then return false end
return G.draw_crosshair(sw,sh)end
return aT(sw,sh,m)end
G.wrappedCross=true
end
end)
function G.ready()return true end
