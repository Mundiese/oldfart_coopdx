OF=OF or{}
OF.zoneworld=OF.zoneworld or{}
local G=OF.zoneworld
local spawner=OF.spawner or{}G.WATER,G.FOG,G.ECHO,G.QUIET,G.RIDE,G.POINT=5,6,12,13,14,15
G.WEATHER={[7]="rain",[8]="snow",[9]="ash",[10]="fireflies",[11]="sakura"}G.WATER_CYCLE={600,180,300,120}G.FOG_INSIDE=0.6
G.ECHO_DELAYS={7,15}G.ECHO_MAX=12
G.RIDE_LEG,G.RIDE_FIRST=75,45
G.RIDE_OWNER="zone ride"
local function now()return tonumber(OF.util.optional("get_global_timer",0))or 0
end
local function inside(o,p,pad)if p==nil then return false end
local bi=(spawner.ZONE_RADIUS or 400)+(pad or 0)
local dx,dz,dy=p.x-o.oPosX,p.z-o.oPosZ,p.y-o.oPosY
return dx*dx+dz*dz<=bi*bi and dy>=-50 and dy<=(spawner.ZONE_HEIGHT or 700)end
G.inside=inside
function G.water_level(t)
local C=G.WATER_CYCLE
local full=spawner.ZONE_HEIGHT or 700
local a_=C[1]+C[2]+C[3]+C[4]t=math.floor(tonumber(t)or 0)%a_
local function aR(u)return u*u*(3-2*u)end
if t<C[1]then return full*aR(t/C[1])end
t=t-C[1]if t<C[2]then return full end
t=t-C[2]if t<C[3]then return full*(1-aR(t/C[3]))end
return 0
end
local ad={}
local function ax()for model in pairs(spawner.WATER_MODELS or{})do return model end
return nil
end
local function ae(o)
local level=G.water_level(OF.util.optional("get_network_area_timer",0))
local a3=spawner.ZONE_RADIUS or 400
local aL=spawner.WATER_CELL or 200
local was=ad[o]if was==nil or math.abs(was.level-level)>=1 or was.x~=o.oPosX or was.y~=o.oPosY
or was.z~=o.oPosZ then
ad[o]={level=level,x=o.oPosX,y=o.oPosY,z=o.oPosZ}if OF.util.asks(OF.venues,"water_add")then
if level>=4 then
OF.venues.water_add(o,o.oPosX-a3,o.oPosZ-a3,o.oPosX+a3,o.oPosZ+a3,o.oPosY+level,o.oPosY)else
OF.venues.water_remove(o)end
end
end
local model=ax()if model~=nil and type(obj_set_model_extended)=="function"then
if level>=4 then
if type(obj_has_model_extended)=="function"and obj_has_model_extended(o,model)==0 then
OF.slots.set_model(o,model)end
OF.util.optional("cur_obj_unhide",nil)if type(obj_scale_xyz)=="function"then
obj_scale_xyz(o,2*a3/aL,level/aL,2*a3/aL)end
elseif o.header~=nil and o.header.gfx~=nil then
obj_set_model_extended(o,E_MODEL_NONE)end
end
end
G.water_step=ae
local function ay()for o,_ in pairs(ad)do
if o.activeFlags==0 or math.floor(tonumber(o.oBehParams2ndByte)or 0)~=G.WATER then
ad[o]=nil
if OF.util.asks(OF.venues,"water_remove")then OF.venues.water_remove(o)end
end
end
end
local U={seen=-10,now=0,writing=false}
local wx={seen=-10,kind=nil}
local ab={}
function G.weather_here()if now()-wx.seen>2 then return nil end
return wx.kind
end
local function aM()
local want=(now()-U.seen<=2)and G.FOG_INSIDE or 0
if want==0 and not U.writing then return end
U.now=U.now+(want-U.now)*0.05
if want==0 and U.now<0.01 then
U.now,U.writing=0,false
return
end
U.writing=true
if OF.util.asks(OF.modifiers,"set_fog")then OF.modifiers.set_fog(U.now)end
end
G.fog_state=U
local J={}
local P=false
local function aA(aS,at)return at~=nil and aS.x==at.x and aS.y==at.y and aS.z==at.z
end
function G.sound(bits,aF)if P or aF==nil or type(bits)~="number"then return nil end
if aF.x==0 and aF.y==0 and aF.z==0 then return nil end
local t=now()for i=0,(MAX_PLAYERS or 16)-1 do
local s=ab[i]if s~=nil and t-s.at<=2 then
local m=gMarioStates[i]
local o=m~=nil and m.marioObj or nil
local at=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.cameraToObject or nil
if aA(aF,at)then
if s.kind==G.QUIET then
local me=ab[0]
local shared=me~=nil and t-me.at<=2 and me.zone==s.zone
if i~=0 and not shared then
return OF.groups.MUTED_SOUND or(15<<28)end
elseif s.kind==G.ECHO and#J<G.ECHO_MAX then
for _,e in ipairs(J)do
if e.bits==bits and e.pos==at and e.born>t-6 then return nil end
end
for _,d in ipairs(G.ECHO_DELAYS)do
J[#J+1]={bits=bits,pos=at,at=t+d,born=t,owner=i}end
end
return nil
end
end
end
return nil
end
local function aG()if#J==0 then return end
local t=now()for k=#J,1,-1 do
local e=J[k]if t>=e.at then
table.remove(J,k)
local m=gMarioStates[e.owner]if m~=nil and m.marioObj~=nil and type(play_sound)=="function"then
P=true
pcall(play_sound,e.bits,e.pos)P=false
end
elseif t<e.born then
table.remove(J,k)end
end
end
G.echoes=J
G.rode={}
local function aj(o)
local id=tonumber(o.oSyncID)or 0
if id==0 then id=math.floor(o.oPosX)*7+math.floor(o.oPosZ)*13+math.floor(o.oPosY)end
return id
end
function G.ride_marks(a0)
local C=OF.camera
if C==nil or type(C.look_at)~="function"or spawner.ZONEFX==nil then return nil end
local aB,points={},{}
local o=obj_get_first_with_behavior_id(spawner.ZONEFX)while o~=nil do
local k=math.floor(tonumber(o.oBehParams2ndByte)or 0)if k==G.RIDE then aB[#aB+1]=o elseif k==G.POINT then points[#points+1]=o end
o=obj_get_next_with_same_behavior_id(o)end
local mine={}for _,p in ipairs(points)do
local best,aC=nil,nil
for _,r in ipairs(aB)do
local d=(p.oPosX-r.oPosX)^2+(p.oPosY-r.oPosY)^2+(p.oPosZ-r.oPosZ)^2
if aC==nil or d<aC then best,aC=r,d end
end
if best==a0 then mine[#mine+1]=p end
end
if#mine==0 then return nil end
table.sort(mine,function(a,b)return aj(a)<aj(b)end)
local s=gLakituState
if s==nil or s.pos==nil or s.focus==nil then return nil end
local yaw,aU=C.look_at(s.pos.x,s.pos.y,s.pos.z,s.focus.x,s.focus.y,s.focus.z)
local ak={x=s.pos.x,y=s.pos.y,z=s.pos.z,yaw=yaw,pitch=aU,roll=0,travel=1}
local ag={ak}for i,p in ipairs(mine)do
ag[#ag+1]={x=p.oPosX,y=p.oPosY+160,z=p.oPosZ,yaw=math.floor(tonumber(p.oFaceAngleYaw)or 0),pitch=-0x0600,roll=0,travel=i==1 and G.RIDE_FIRST or G.RIDE_LEG}end
local back={x=ak.x,y=ak.y,z=ak.z,yaw=ak.yaw,pitch=ak.pitch,roll=0,travel=G.RIDE_FIRST}ag[#ag+1]=back
return ag
end
local function aH(o)
local m=gMarioStates[0]if m==nil or not inside(o,m.pos)then return end
if OF.forge~=nil and OF.forge.open==true then return end
local C=OF.camera
if C==nil or type(C.lend_ride)~="function"or C.lent~=nil then return end
local id=aj(o)if G.rode[id]then return end
G.rode[id]=true
local aP=G.ride_marks(o)if aP~=nil then C.lend_ride(G.RIDE_OWNER,aP)end
end
local al=false
local function am(m)if m==nil or m.playerIndex~=0 then return end
local C=OF.camera
if C==nil or type(C.riding)~="function"or not C.riding(G.RIDE_OWNER)then
al=false
return
end
local c=m.controller
if c==nil then return end
local b=OF.util.has_flag(c.buttonDown or 0,B_BUTTON)if b and not al then C.unlend(G.RIDE_OWNER)end
al=b
c.stickX,c.stickY,c.stickMag=0,0,0
c.buttonPressed=c.buttonPressed&~(A_BUTTON|B_BUTTON|Z_TRIG)end
G.ride_hold=am
function G.zone_more(o,kind)if kind==G.WATER then return ae(o)end
local m=gMarioStates[0]if kind==G.FOG then
if m~=nil and inside(o,m.pos,100)then U.seen=now()end
elseif G.WEATHER[kind]~=nil then
if m~=nil and inside(o,m.pos,150)then wx.seen,wx.kind=now(),G.WEATHER[kind]end
elseif kind==G.ECHO or kind==G.QUIET then
for i=0,(MAX_PLAYERS or 16)-1 do
local p=gMarioStates[i]if p~=nil and p.marioObj~=nil and is_player_active(p)~=0 and inside(o,p.pos)then
ab[i]={kind=kind,zone=o,at=now()}end
end
elseif kind==G.RIDE then
aH(o)end
end
local pa,pb={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.draw_points()if spawner.ZONEFX==nil or OF.forge==nil or OF.forge.open~=true then return 0 end
if OF.util.world_line==nil then return 0 end
local n=0
local o=obj_get_first_with_behavior_id(spawner.ZONEFX)while o~=nil do
if math.floor(tonumber(o.oBehParams2ndByte)or 0)==G.POINT then
local yaw=math.floor(tonumber(o.oFaceAngleYaw)or 0)pa.x,pa.y,pa.z=o.oPosX,o.oPosY+160,o.oPosZ
pb.x,pb.y,pb.z=pa.x+sins(yaw)*260,pa.y-40,pa.z+coss(yaw)*260
OF.util.world_line(pa,pb,2,255,160,160,230)n=n+1
end
o=obj_get_next_with_same_behavior_id(o)end
return n
end
G.TOOL_BRUSHES=3
G.BRUSHES={{key="raise",name="Raise ground",op="sculpt",dy=80},{key="lower",name="Lower ground",op="sculpt",dy=-80},{key="flatten",name="Flatten",op="flatten"},{key="grass",name="Grass",op="paint",rgb={78,150,58},track="grass"},{key="snow",name="Snow",op="paint",rgb={236,242,252},track="snow"},{key="sand",name="Sand",op="paint",rgb={222,196,138},track="sand"},{key="stone",name="Stone",op="paint",rgb={128,128,134}},{key="dirt",name="Dirt",op="paint",rgb={112,82,56}},{key="ice",name="Ice (slippery)",op="paint",rgb={172,212,240},surface="SURFACE_ICE"},{key="river",name="River",op="river"},{key="cave",name="Cave",op="cave"},}G.SIZES={160,260,400}G.RIVER_RGB={70,128,196}G.RIVER_DEPTH=150
G.PACE=15
G.brush,G.sizeStep=1,2
G.riverFrom=nil
local N={}G.queue=N
function G.brush_named(key)for i,b in ipairs(G.BRUSHES)do if b.key==key then return i end end
return nil
end
local function aD()
local a4=OF.terrain
if a4==nil or type(a4.ready)~="function"or not a4.ready()then return false,"The ground cannot be changed here."end
if type(a4.door_open)=="function"and not a4.door_open()then
return false,"The ground can be changed in the free-play world only."end
return true
end
local function X(x,y,z)
local h=OF.util.optional("find_floor_height",nil,x,y+300,z)if type(h)~="number"or h<-10000 then return nil end
return h
end
function G.frame_ground(x,y,z)
local frame=OF.util.lean_frame(0)
local bd=OF.gravplayer
if frame==nil or bd==nil or type(bd.ground_under)~="function"then return nil end
local hx,hy,hz=bd.ground_under(frame,x,y,z,300,12000)return frame,hx,hy,hz
end
local function aI(c)return(c[1]<<16)|(c[2]<<8)|c[3]end
function G.mark_stroke()
local bj=OF.terrain~=nil and OF.terrain._ or nil
G.strokeAt=bj~=nil and bj.frame or 0
end
function G.apply(x,y,z,yaw)G.mark_stroke()
local ok,why=aD()if not ok then return false,why end
local aV=OF.terrain
local b=G.BRUSHES[G.brush]
local r=G.SIZES[G.sizeStep]or 260
if b.op=="cave"then
local dx,dz=sins(yaw or 0),coss(yaw or 0)for k=0,2 do
local d=k*r*0.7
N[#N+1]=function()return aV.cut("sphere",{x=x+dx*d,y=y+r*0.45,z=z+dz*d,r=r*0.8},{rim=true,scorch=false,debris=4})end
end
return true
end
local frame,fx,fy,fz=G.frame_ground(x,y,z)if frame~=nil then
if fx==nil then return false,"There is no ground under the cursor."end
if b.op=="sculpt"then return aV.sculpt(fx,fy,fz,r,b.dy,{frame=frame})end
if b.op=="flatten"then return aV.flatten(fx,fy,fz,r,0,{frame=frame})end
return false,"On a wall or a ceiling the ground takes raise, lower and flatten."end
local gy=X(x,y,z)if gy==nil then return false,"There is no ground under the cursor."end
if b.op=="sculpt"then
return aV.sculpt(x,gy,z,r,b.dy)elseif b.op=="flatten"then
return aV.flatten(x,gy,z,r,gy)elseif b.op=="paint"then
if b.surface~=nil and _G[b.surface]~=nil then
local done,a1=aV.sculpt(x,gy,z,r,0,{type=_G[b.surface]})if not done then return false,a1 end
end
return aV.paint(x,gy,z,r,{b.rgb[1],b.rgb[2],b.rgb[3]},{mix=0.85,soft=0.4})elseif b.op=="river"then
if G.riverFrom==nil then
G.riverFrom={x=x,y=gy,z=z}return true
end
local a=G.riverFrom
G.riverFrom=nil
local dx,dz=x-a.x,z-a.z
local a5=math.sqrt(dx*dx+dz*dz)
local steps=math.max(1,math.min(16,math.floor(a5/(r*0.8))))for k=0,steps do
local u=k/steps
local px,pz=a.x+dx*u,a.z+dz*u
N[#N+1]=function()
local py=X(px,a.y+(gy-a.y)*u,pz)if py==nil then return true end
local done,w=aV.sculpt(px,py,pz,r*0.6,-G.RIVER_DEPTH)if not done then return false,w end
return aV.paint(px,py,pz,r*0.6,G.RIVER_RGB,{mix=0.9,soft=0.3})end
end
return true
end
return false
end
local function aE()if#N==0 then return end
if now()%G.PACE~=0 then return end
local a6=table.remove(N,1)G.mark_stroke()
local ok,why=a6()if not ok then
for k=#N,1,-1 do N[k]=nil end
OF.util.report(false,why=="round"and"The ground can be changed in the free-play world only."or"The ground refused that stroke.")end
end
G.PICKS={{key="raise",name="Raise ground",brush=1},{key="lower",name="Lower ground",brush=2},{key="flatten",name="Flatten",brush=3},}G.pick=G.pick or 1
local function aN()return G.PICKS[G.pick]or G.PICKS[1]end
local function aO()
local a7=OF.terrain~=nil and OF.terrain._ or nil
if a7==nil or a7.net==nil or a7.current==nil then return nil end
return a7.net.my_key(a7.current)end
local function aq()
local F=OF.forge
if F~=nil and type(F.remember_terrain)=="function"then F.remember_terrain(aO())end
end
G.remember=aq
function G.input(m,input,aQ,aW)
local F=OF.forge
if F==nil or m==nil then return false end
if aW then return false end
if OF.perms~=nil and not OF.perms.can("terrain")then return false end
if F.x_pressed~=nil and F.x_pressed(m)then
if aQ then
G.sizeStep=G.sizeStep%#G.SIZES+1
OF.notify.show("Brush size: @","info",2,tostring(G.SIZES[G.sizeStep]))else
G.pick=G.pick%#G.PICKS+1
local np=aN()if np.brush~=nil then G.brush=np.brush end
G.riverFrom=nil
OF.notify.show("Terrain brush: @","info",2,OF.lang.t(np.name))end
OF.sounds.ui("move",OF.sounds.MOVE)
OF.input.take(m,X_BUTTON or 0x0040)return true
end
if input.pressed(B_BUTTON)and not aQ then
if G.brush>G.TOOL_BRUSHES then G.brush=1 end
local at=F.aim_spot(m)
local ok,why=G.apply(at.x,at.y,at.z,m.faceAngle~=nil and m.faceAngle.y or 0)if ok then aq()end
OF.util.report(ok,why)if ok then OF.sounds.ui("select",OF.sounds.PICK)end
OF.input.take(m,B_BUTTON)return true
end
return false
end
function G.legend()
local a2="   "..OF.lang.t("L+B: undo   L+R+B: redo")
local b=G.BRUSHES[G.brush>G.TOOL_BRUSHES and 1 or G.brush]
local line=OF.lang.fill("Terrain  -  B: @   X: next brush   R+X: size @",
OF.lang.t(b.name),tostring(G.SIZES[G.sizeStep]))..a2
local ah
if b.op=="river"then
ah=G.riverFrom==nil and OF.lang.t("B where the river starts, B again where it ends")or OF.lang.t("B where the river ends")elseif b.op=="cave"then
ah=OF.lang.t("Aim at a slope or a wall: each B digs further in")elseif b.track~=nil then
ah=OF.lang.t("Players leave tracks where you paint it")else
ah=OF.lang.t("Only in the free-play world; a round puts the ground back. Colours: Spray paint")end
return line,ah
end
if OF.forge~=nil then
OF.forge.terrain_input=G.input
OF.forge.terrain_legend=G.legend
end
G.FRAME_RING_SEGS=24
local ao,ap={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.frame_ring(frame,x,y,z,ai,r,g,b,aX)if OF.util.world_line==nil then return false end
r,g,b=r or 255,g or 215,b or 120
local M=OF.gravaxes
local ux,uy,uz=M.to_world(frame,0,6,0)
local aY=0.75+0.25*math.sin(now()*0.2)
local n=G.FRAME_RING_SEGS
for k=0,n-1 do
local a8,a9=k/n*2*math.pi,(k+1)/n*2*math.pi
local x0,y0,z0=M.to_world(frame,math.cos(a8)*ai,0,math.sin(a8)*ai)
local x1,y1,z1=M.to_world(frame,math.cos(a9)*ai,0,math.sin(a9)*ai)ao.x,ao.y,ao.z=x+ux+x0,y+uy+y0,z+uz+z0
ap.x,ap.y,ap.z=x+ux+x1,y+uy+y1,z+uz+z1
OF.util.world_line(ao,ap,2,r,g,b,math.floor((aX or 220)*aY))end
return true
end
local O={x=0,y=0,z=0}
function G.draw_cursor()
local F=OF.forge
if F==nil or F.open~=true or type(F.current_tool)~="function"or F.current_tool()~="terrain"then
return false
end
local m=gMarioStates[0]if m==nil or OF.util.world_ring==nil then return false end
local at=F.aim_spot(m)
local frame,bf,bg,bh=G.frame_ground(at.x,at.y,at.z)if frame~=nil then return G.frame_ring(frame,bf or at.x,bg or at.y,bh or at.z,G.SIZES[G.sizeStep])end
local ba=X(at.x,at.y,at.z)or at.y
O.x,O.y,O.z=at.x,ba+6,at.z
local aZ=0.75+0.25*math.sin(now()*0.2)
OF.util.world_ring(O,G.SIZES[G.sizeStep],40,2,255,215,120,math.floor(220*aZ))if G.riverFrom~=nil then
O.x,O.y,O.z=G.riverFrom.x,G.riverFrom.y+6,G.riverFrom.z
OF.util.world_ring(O,G.SIZES[G.sizeStep]*0.6,32,2,90,160,255,230)if OF.util.world_line~=nil then
OF.util.world_line(O,{x=at.x,y=ba+6,z=at.z},2,90,160,255,200)end
end
return true
end
G.spots={}G.rivers={}G.TRACK={grass={color={52,104,38},alpha=120,life=300,size=34},snow={color={170,182,205},alpha=200,life=900,size=38},sand={color={168,140,92},alpha=170,life=600,size=36},}
local av={}for _,b in ipairs(G.BRUSHES)do
if b.track~=nil then av[aI(b.rgb)]=b.track end
end
local aJ=aI(G.RIVER_RGB)
function G.on_op(ev)if type(ev)~="table"or ev.op~="paint"then return end
local kind=av[ev.rgb]if kind~=nil then
if#G.spots>=200 then table.remove(G.spots,1)end
G.spots[#G.spots+1]={x=ev.x,y=ev.y,z=ev.z,r=ev.r,kind=kind}elseif ev.rgb==aJ and OF.util.asks(OF.venues,"water_add")then
local id="zwriver"..(#G.rivers+1)
local h=ev.r*0.75
OF.venues.water_add(id,ev.x-h,ev.z-h,ev.x+h,ev.z+h,ev.y-40,ev.y-G.RIVER_DEPTH-200)G.rivers[#G.rivers+1]=id
end
end
function G.forget()G.spots={}for _,id in ipairs(G.rivers)do
if OF.util.asks(OF.venues,"water_remove")then OF.venues.water_remove(id)end
end
G.rivers={}G.riverFrom=nil
for k=#N,1,-1 do N[k]=nil end
end
if OF.terrain~=nil and type(OF.terrain.on)=="function"then
OF.terrain.on("op",G.on_op)
OF.terrain.on("restore",G.forget)end
function G.track_kind(x,y,z)for k=#G.spots,1,-1 do
local s=G.spots[k]
local dx,dz=x-s.x,z-s.z
if dx*dx+dz*dz<=s.r*s.r and math.abs(y-s.y)<260 then return s.kind end
end
return nil
end
G.GROUND_TRACKS={sand=true,snow=true}
local R,T=nil,nil
function G.level_track_kind()
local bb=gNetworkPlayers[0]if bb==nil then return nil end
local level=bb.currLevelNum
if level~=R then
R,T=level,nil
local A=OF.arena
if A~=nil and type(A.TILES)=="table"and A.find~=nil then
for _,key in ipairs(A.TILES)do
local place=A.find(key)if place~=nil and place.level==level and G.GROUND_TRACKS[place.ground or""]then
T=place.ground
end
end
end
end
return T
end
local aK,aw={},{}
local function az()if not OF.util.asks(OF.terrain,"decal")then return end
local aa=G.level_track_kind()if#G.spots==0 and aa==nil then return end
local t=now()for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]if m~=nil and m.marioObj~=nil and is_player_active(m)~=0
and(m.action&(ACT_FLAG_AIR or 0x800))==0 and math.abs(m.forwardVel or 0)>6
and t-(aK[i]or-100)>=9 then
local kind=G.track_kind(m.pos.x,m.pos.y,m.pos.z)if kind==nil and aa~=nil and m.floor~=nil and m.floor.object==nil then
kind=aa
end
if kind~=nil and m.pos.y-(m.floorHeight or m.pos.y)<8 then
aK[i]=t
aw[i]=-(aw[i]or 1)
local yaw=m.faceAngle.y
local aT=aw[i]*14
local x=m.pos.x+coss(yaw)*aT
local z=m.pos.z-sins(yaw)*aT
local spec=G.TRACK[kind]
OF.terrain.decal("footprint",x,m.floorHeight or m.pos.y,z,{size=spec.size,yaw=yaw/10430.38,color=spec.color,alpha=spec.alpha,life=spec.life,fade=90})end
end
end
end
function G.update()ay()aM()aG()aE()az()end
hook_event(HOOK_UPDATE,G.update,{group="FREE"})hook_event(HOOK_BEFORE_MARIO_UPDATE,am,{group="FREE",seat=OF.LOCAL_MARIO})
function G.draw()G.draw_points()G.draw_cursor()end
hook_event(HOOK_ON_LEVEL_INIT,function()G.rode={}R=nil
ad={}for k=#J,1,-1 do J[k]=nil end
ab={}G.riverFrom=nil
end,{group="FREE"})
function G.ready()return type(G.zone_more)=="function"and type(G.apply)=="function"end
