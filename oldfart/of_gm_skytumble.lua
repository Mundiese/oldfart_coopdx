OF=OF or{}
local G={}
OF.gm_skytumble=G
local J=OF.tumble
local K=J.K
local aC="ofM_TbGame"
local aw="ofM_TbRun"
local aI="ofM_TbPts"
local bR="tbrun"
local bG="rolling"
G.PAR={rollaway=240,skyline=45}
G.CLOCK=2.5
G.INTRO,G.COUNT,G.RESULT=8,3*30,7*30
G.MARIO_SCALE=0.55
G.MARIO_DROP=52
G.DROP_BY_CHAR={[0]=42,[1]=43,[2]=31,[3]=57,[4]=45}
function G.drop_of(m)
local t=m~=nil and m.character~=nil and m.character.type or 0
return G.DROP_BY_CHAR[t]or G.MARIO_DROP
end
G.ORB_MODEL_R=100
G.CAM={dist=980,height=360,ahead=260,focusUp=60,follow=0.07,followFrom=6,
ease=0.32,lean=1.0}
local function U()
local cN=gNetworkPlayers[0]
return cN~=nil and cN.globalIndex or 0
end
local function X(bd)
local cO=gNetworkPlayers[bd]
return cO~=nil and cO.globalIndex or nil
end
local function aT(g)
if type(network_local_index_from_global)~="function"then return nil end
local i=network_local_index_from_global(g)
if i==nil or i<0 or i>=(MAX_PLAYERS or 16)then return nil end
local cP=gNetworkPlayers[i]
if cP==nil or not cP.connected then return nil end
return i
end
local function aJ(bf)
local cQ=gNetworkPlayers[bf]
local name=cQ~=nil and cQ.name or"?"
if OF.util.asks(OF.util,"name_safe")then return OF.util.name_safe(name)end
return name
end
local function N()
return(get_global_timer~=nil and get_global_timer())or 0
end
local function bt(key,fallback)
local v=OF.gamemodes.option_showing("skytumble",key)
if v==nil then return fallback end
return v
end
function G.place()
local bH=OF.gamemodes.roundLevel
if bH~=nil then return{level=bH.level,area=bH.area or 1}end
local np=gNetworkPlayers[0]
if np==nil then return nil end
return{level=np.currLevelNum,area=np.currAreaIndex}
end
local function ab(list)
local out={}
for _,r in ipairs(type(list)=="table"and list or{})do
if type(r)=="table"and r.x~=nil then out[#out+1]={r.x,r.y,r.z,r.yaw or 0}end
end
return out
end
local ae,T=nil,{}
function G.course(n,laps)
local place=G.place()
if place==nil or n==nil then return nil end
local key=tostring(place.level)..":"..tostring(place.area)
if ae~=key then ae,T=key,{}end
local id=tostring(n)..":"..tostring(laps or 1)
if T[id]~=nil then return T[id]or nil end
local ok,bS=pcall(OF.gamemodes.venue_survey,place)
local c=nil
if ok and type(bS)=="table"then
local starts,gates,goal=ab(bS["tbS"..n]),ab(bS["tbC"..n]),ab(bS["tbF"..n])
local bg=G.info(n)
if bg~=nil and bg.laps and(laps or 1)>1 then
local all={}
for cR=1,laps do
for _,g in ipairs(gates)do all[#all+1]=g end
if cR<laps then all[#all+1]=goal[1]end
end
gates=all
end
c=J.course(starts,gates,goal)
if c~=nil then c.laps=(bg~=nil and bg.laps)and(laps or 1)or nil end
end
T[id]=c or false
return c
end
G.MAP_PACE,G.MAP_PAR_LEAST=540,30
G.CIRCUIT_NEAR=2500
local aU,ag=nil,false
function G.forget_map()
aU,ag=nil,false
end
function G.map_info()
local place=G.place()
if place==nil then return nil end
local key=tostring(place.level)..":"..tostring(place.area)
if aU==key then return ag or nil end
aU,ag=key,false
local venue=OF.util.asks(OF.venues,"at")and OF.venues.at(place.level,place.area or 1)or nil
if venue==nil then return nil end
local ok,bT=pcall(OF.gamemodes.venue_survey,place)
if not ok or type(bT)~="table"then return nil end
local starts,gates,goal=ab(bT.tbS1),ab(bT.tbC1),ab(bT.tbF1)
if#starts==0 or#goal==0 then return nil end
local path,b0={starts[1]},0
for _,g in ipairs(gates)do path[#path+1]=g end
path[#path+1]=goal[1]
for i=2,#path do
b0=b0+math.sqrt((path[i][1]-path[i-1][1])^2+(path[i][3]-path[i-1][3])^2)
end
local row=OF.util.asks(OF.arena,"find")and OF.arena.find(venue)or nil
local s1,f1=starts[1],goal[1]
local circuit=math.sqrt((f1[1]-s1[1])^2+(f1[3]-s1[3])^2)<G.CIRCUIT_NEAR
and math.abs(f1[2]-s1[2])<400
ag={name=type(row)=="table"and row.name or venue,key="c1",laps=circuit or nil,
par=G.PAR[venue]or math.max(G.MAP_PAR_LEAST,math.floor(b0/G.MAP_PACE+0.5))}
return ag
end
function G.info(n)
local map=G.map_info()
if map~=nil and n==1 then return map end
return nil
end
local ai={text=nil,game=nil}
function G.game()
local text=gGlobalSyncTable[aC]
if text~=ai.text then ai.text,ai.game=text,J.read_game(text)end
return ai.game
end
local aj={text=nil,runs={}}
function G.runs()
local text=gGlobalSyncTable[aw]
if text~=aj.text then aj.text,aj.runs=text,J.read_runs(text)end
return aj.runs
end
local ax={text=nil,pts={}}
function G.points()
local text=gGlobalSyncTable[aI]
if text~=ax.text then ax.text,ax.pts=text,J.read_points(text)end
return ax.pts
end
function G.laps()
return tonumber(bt("laps","3"))or 3
end
function G.course_now()
local g=G.game()
if g==nil or g.course<=0 then return nil,g end
local b1=G.info(g.course)
return G.course(g.course,(b1~=nil and b1.laps)and G.laps()or 1),g
end
local H=nil
local function ak()
local bU={}
for _,entry in ipairs(OF.gamemodes.participants())do
local g=X(entry.localIndex)
if g~=nil then bU[#bU+1]=g end
end
table.sort(bU)
return bU
end
local function P(force)
if H==nil then return end
local left=0
if H.phase==J.INTRO then left=(G.INTRO-H.t)/30
elseif H.phase==J.COUNT then left=(G.COUNT-H.t)/30
elseif H.phase==J.RACE and H.st~=nil then left=(H.st.limit-H.st.now)/30
elseif H.phase==J.RESULT then left=(G.RESULT-H.t)/30 end
local line=J.pack_game({phase=H.phase,stage=H.stage,of=#H.order,course=H.order[H.stage]or 0,
seq=H.seq,left=math.ceil(left),order=table.concat(H.order)})
if force or line~=H.sentGame then
H.sentGame=line
OF.util.publish(aC,line)
end
end
local function R()
if H==nil or H.st==nil then return end
local line=J.pack_runs(H.st.runs)
if line~=H.sentRuns then
H.sentRuns=line
OF.util.publish(aw,line)
end
end
local function ah()
if H==nil then return end
OF.util.publish(aI,J.pack_points(H.pts))
end
local function a4(n)
local bI=G.info(n)
if bI==nil then return 120*30 end
local cB=bI.par*G.CLOCK*((bI.laps and G.laps())or 1)
return math.floor(cB*30)
end
local function phase(p)
H.phase,H.t=p,0
P(true)
end
local function a5(k)
H.stage=k
H.seq=(H.seq+1)%100
H.st=nil
phase(J.INTRO)
OF.util.publish(aw,J.pack_runs({}))
H.sentRuns=nil
end
local function a6(g)
local c=G.course_now()
local i=aT(g)
local r=H.st~=nil and H.st.runs[g]or nil
if c==nil or i==nil or r==nil then return r~=nil and r.cp or 0 end
local m=gMarioStates[i]
return J.progress(c,r.cp,m.pos.x,m.pos.y+G.drop_of(m),m.pos.z)
end
local function bu()
local ct=J.result(H.st,a6)
for _,e in ipairs(ct)do
H.pts[e.id]=(H.pts[e.id]or 0)+e.pts
if e.place==1 and e.fin~=nil then H.wins[e.id]=(H.wins[e.id]or 0)+1 end
end
H.last=ct
R()
ah()
phase(J.RESULT)
end
local function bJ()
H.phase=J.DONE
P(true)
local rows=G.final_rows()
local names={}
for _,r in ipairs(rows)do
if r.place==1 then names[#names+1]=r.name end
end
local a9=false
for _,e in ipairs(H.last or{})do if e.fin~=nil then a9=true end end
if#names==0 then
OF.gamemodes.finish("Nobody was left racing.")
elseif not a9 then
OF.gamemodes.finish("@ won - furthest along the course.",names[1],names[1])
elseif#names>1 then
OF.gamemodes.finish("@ won.",{names=names},OF.util.list_of(names))
else
OF.gamemodes.finish("@ won.",names[1],names[1])
end
end
function G.host_frame()
if H==nil then return end
H.t=H.t+1
if H.phase==J.INTRO then
if H.t>=G.INTRO then phase(J.COUNT)else P(false)end
elseif H.phase==J.COUNT then
P(false)
if H.t>=G.COUNT then
H.st=J.stage(ak(),a4(H.order[H.stage]))
phase(J.RACE)
R()
end
elseif H.phase==J.RACE then
for _,g in ipairs(ak())do
if J.join(H.st,g)then R()end
end
if J.tick(H.st)then bu()end
if H.t%15==0 then P(false)end
elseif H.phase==J.RESULT then
if H.t>=G.RESULT then
bJ()
end
end
end
function G.host_run(g,seq,dc,cS)
if H==nil or H.st==nil or H.phase~=J.RACE or seq~=H.seq then return false end
if J.report(H.st,g,dc,cS)then
R()
return true
end
return false
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(bR,{round=true,fields={g="gi",s="int",c="int",f="int"}},function(data)
if not OF.util.is_host()or OF.gamemodes.current()~=G.mode then return end
local _,bw=OF.util.asked_by(data)
if bw==nil or bw~=data.g then return end
G.host_run(data.g,data.s,data.c,data.f>=0 and data.f or nil)
end)
end
local function bK(seq,cT,cu)
if OF.util.is_host()then return G.host_run(U(),seq,cT,cu)end
return OF.util.send_to_host(OF.packet_stamp({ofp=bR,g=U(),s=seq,c=cT,f=cu or-1}))
end
local me=nil
local function aV()
return{b=J.new_ball(0,0,0),tilt={x=0,z=0},seq=-1,passed=0,fin=nil,frames=0,
falls=0,held=0,cam=nil,yaw=0,focus=nil,carrier=nil,bumpAt={},boostIn={},
word=nil,wordAge=0,sentCp=-1,racing=false,slot=1,spun=0,
leftFloor=nil,
countSeq=-1,countT=0,countDigit=0,goAge=-1}
end
local function bY()
local mine,n=U(),0
for _,g in ipairs(ak())do
n=n+1
if g==mine then return n end
end
return 1
end
local function say(text,cC)
if me~=nil then me.word,me.wordTone,me.wordAge=OF.lang.t(text),cC or"good",0 end
end
local function a7()
local out={}
local b2=OF.forgehaz
if b2==nil or b2.BHV==nil or b2.BHV.bumper==nil or obj_get_first_with_behavior_id==nil then return out end
local o=obj_get_first_with_behavior_id(b2.BHV.bumper)
local guard=0
while o~=nil and guard<256 do
guard=guard+1
local sc=(o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale~=nil)and o.header.gfx.scale.y or 1
out[#out+1]={x=o.oPosX,y=o.oPosY,z=o.oPosZ,r=(b2.BUMPER_R or 110)*sc}
o=obj_get_next_with_same_behavior_id(o)
end
return out
end
G.SAFE_UP,G.SAFE_DOWN,G.SAFE_LEVEL=400,700,0.9
local aW
local function bh(x,y,z)
G.lastSurface=nil
local _,fy,_,_,ny=aW(x,y+G.SAFE_UP,z,0,-(G.SAFE_UP+G.SAFE_DOWN),0)
local s=G.lastSurface
if fy==nil or ny==nil or ny<G.SAFE_LEVEL or(s~=nil and s.object~=nil)then return nil end
return fy+K.R+10
end
function G.comeback(c,aX,cD)
local x,y,z,yaw=J.respawn(c,aX,cD)
if aX<=0 then return x,y,z,yaw end
local g=c.gates[math.min(aX,#c.gates)]
if g.safe==nil and aW~=nil and collision_find_surface_on_ray~=nil then
local a=math.rad(yaw)
local drums=a7()
local cj,cU,sz=J.safe_spot(x,g.y,z,math.sin(a),math.cos(a),drums,bh)
if cj~=nil and#drums==0 then return cj,cU,sz,yaw end
if cj~=nil then g.safe={cj,cU,sz}end
end
if g.safe~=nil then return g.safe[1],g.safe[2],g.safe[3],yaw end
return x,y,z,yaw
end
local function al(c,b3)
local x,y,z,yaw=G.comeback(c,b3,me.slot)
J.place(me.b,x,y,z)
OF.gamemodes.put_back_body(gMarioStates[0],false)
me.tilt.x,me.tilt.z=0,0
me.yaw=yaw*0x10000/360
me.cam=nil
me.carrier=nil
OF.util.optional("skip_camera_interpolation",nil)
end
G.put_back=al
aW=function(dd,de,df,dx,dy,dz)
if collision_find_surface_on_ray==nil then return nil end
local aK=collision_find_surface_on_ray(dd,de,df,dx,dy,dz)
if aK==nil or aK.surface==nil then return nil end
local s=aK.surface
local n=s.normal
if n==nil then return nil end
G.lastSurface=s
return aK.hitPos.x,aK.hitPos.y,aK.hitPos.z,n.x,n.y,n.z
end
local bi={ray=aW}
G.WORLD=bi
local function bZ(o)
local k=math.pi/0x8000
return{x=o.oPosX,y=o.oPosY,z=o.oPosZ,pitch=(tonumber(o.oFaceAnglePitch)or 0)*k,
yaw=(tonumber(o.oFaceAngleYaw)or 0)*k,roll=(tonumber(o.oFaceAngleRoll)or 0)*k}
end
G.INSIDE_FRAMES=20
G.CARRY_KEEP=20
local function am(b)
local c=me.carrier
me.carrier=nil
if c==nil or c.dx==nil then return end
b.vx,b.vy,b.vz=b.vx+c.dx,b.vy+math.max(0,c.dy),b.vz+c.dz
me.leftFloor={o=c.o,dx=c.dx,dy=math.max(0,c.dy),dz=c.dz,at=N()}
end
local function bj(b)
if not b.grounded then am(b)return end
G.lastSurface=nil
aW(b.x,b.y,b.z,-b.nx*(K.R+20),-b.ny*(K.R+20),-b.nz*(K.R+20))
local s=G.lastSurface
local o=s~=nil and s.object or nil
if o==nil then am(b)return end
local c=me.carrier
if c~=nil and c.o~=o then am(b)c=nil end
local lf=me.leftFloor
if c==nil and lf~=nil then
if lf.o==o and N()-lf.at<=G.CARRY_KEEP then
b.vx,b.vy,b.vz=b.vx-lf.dx,b.vy-lf.dy,b.vz-lf.dz
end
me.leftFloor=nil
end
local now=bZ(o)
local dx,dy,dz=0,0,0
if c~=nil then
local cV,cW,cX=J.carry_point(c.pose,now,b.x,b.y,b.z)
dx,dy,dz=cV-b.x,cW-b.y,cX-b.z
b.x,b.y,b.z=cV,cW,cX
end
me.carrier={o=o,pose=now,dx=dx,dy=dy,dz=dz}
end
G.carry=bj
G.BUMPER_SHARE=0.85
G.BOOST_ADD=34
G.BELT_CARRY,G.BELT_GRIP=1.6,0.035
local function aY(b)
local fh=OF.forgehaz
local now=N()
if fh~=nil and fh.BHV~=nil and fh.BHV.bumper~=nil and obj_get_first_with_behavior_id~=nil then
local o=obj_get_first_with_behavior_id(fh.BHV.bumper)
local guard=0
while o~=nil and guard<256 do
guard=guard+1
local s=(o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale~=nil)and o.header.gfx.scale.y or 1
local dG,Hh=(fh.BUMPER_R or 110)*s,(fh.BUMPER_H or 150)*s
local dx,dz=b.x-o.oPosX,b.z-o.oPosZ
local d=math.sqrt(dx*dx+dz*dz)
if d<dG+K.R and b.y>o.oPosY-K.R*0.5 and b.y<o.oPosY+Hh+K.R*0.6 then
local id=o.oSyncID or 0
if(me.bumpAt[id]or-99)+8<=now then
me.bumpAt[id]=now
local nx,nz=(d>0.01)and dx/d or 1,(d>0.01)and dz/d or 0
local b4=(dG+K.R)-d+2
b.x,b.z=b.x+nx*b4,b.z+nz*b4
local pw=(fh.BUMP~=nil and fh.BUMP[2])or{58,34}
local vn=b.vx*nx+b.vz*nz
local out=math.max(pw[1]*G.BUMPER_SHARE*0.6,-vn)+pw[1]*G.BUMPER_SHARE*0.4
b.vx,b.vz=b.vx-vn*nx+nx*out,b.vz-vn*nz+nz*out
b.vy=math.max(b.vy,pw[2]*0.35)
b.grounded=false
OF.gamemodes.round_sound(SOUND_GENERAL_BOING1 or 0)
end
end
o=obj_get_next_with_same_behavior_id(o)
end
end
local ft=OF.forgetravel
if ft==nil or type(ft.each_rec)~="function"or type(ft.to_local)~="function"then return end
local bottom=b.y-K.R
ft.each_rec("boost",function(b5)
local o=b5.o
local cY=(o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale~=nil)and o.header.gfx.scale.x or 1
local lx,ly,lz=ft.to_local(o,b.x,bottom,b.z)
local on=math.abs(lx)<100*cY and math.abs(lz)<100*cY and math.abs(ly-16)<50
if on and not me.boostIn[b5.id]then
local yaw=(tonumber(o.oFaceAngleYaw)or 0)*math.pi/0x8000
local cZ,c_=math.sin(yaw),math.cos(yaw)
local bk=b.vx*cZ+b.vz*c_
local want=math.min(K.CAP,math.max(bk,0)+G.BOOST_ADD)
b.vx,b.vz=b.vx+cZ*(want-bk),b.vz+c_*(want-bk)
OF.gamemodes.round_sound(SOUND_GENERAL_BOING2 or 0)
end
me.boostIn[b5.id]=on
return false
end)
if b.grounded and type(ft.belt_look)=="function"then
ft.each_rec("belt",function(cv)
local o=cv.o
local c0=(o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale~=nil)and o.header.gfx.scale.x or 1
local dg=(o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale~=nil)and o.header.gfx.scale.y or 1
local dh,di,dj=ft.to_local(o,b.x,bottom,b.z)
if math.abs(dh)>100*c0 or math.abs(dj)>100*c0 or math.abs(di-(ft.BELT_H or 200)*dg)>30 then
return false
end
local speed,cE=ft.belt_look(cv)
local v=((ft.BELT_SPEED or{})[speed]or 5)*cE
local yaw=(tonumber(o.oFaceAngleYaw)or 0)*math.pi/0x8000
local dx,dz=math.sin(yaw),math.cos(yaw)
b.x,b.z=b.x+dx*v,b.z+dz*v
local ck=b.vx*dx+b.vz*dz
local bL=(v*G.BELT_CARRY-ck)*G.BELT_GRIP
if bL*v>0 then b.vx,b.vz=b.vx+dx*bL,b.vz+dz*bL end
return true
end)
end
end
local aD,works=nil,{parts={}}
function G.works()
local place=G.place()
if place==nil then return works end
local key=tostring(place.level)..":"..tostring(place.area)
if aD==key then return works end
aD,works=key,{parts={}}
local ok,cw=pcall(OF.gamemodes.venue_survey,place)
if not ok or type(cw)~="table"then return works end
for _,kind in ipairs(J.PART_ORDER)do
for n,row in ipairs(ab(cw[J.PARTS[kind].key]))do
row[4]=(tonumber(row[4])or 0)*360/0x10000
works.parts[#works.parts+1]={kind=kind,n=n,row=row}
end
end
return works
end
local function ay()
local t=OF.util.optional("get_network_area_timer",0)
return(tonumber(t)or 0)/30
end
G.clock_s=ay
local bx=setmetatable({},{__mode="k"})
local az={}
local ao,aL={},{}
local function bM(geo)
if ao[geo]==nil then
local id=OF.util.optional("smlua_model_util_get_id",nil,geo)
ao[geo]=(type(id)=="number"and id~=E_MODEL_ERROR_MODEL)and id or false
end
return ao[geo]or nil
end
local function b6(name)
if name==nil then return nil end
if aL[name]==nil then
aL[name]=OF.util.optional("smlua_collision_util_get",nil,name)or false
end
return aL[name]or nil
end
local function aM(r)
return math.floor(r*0x8000/math.pi+0.5)%0x10000
end
local function aQ(o,part,t)
local p=J.part_pose(part.kind,part.n,part.row,t)
o.oPosX,o.oPosY,o.oPosZ=p.x,p.y,p.z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=aM(p.pitch),aM(p.yaw),aM(p.roll)
o.oMoveAnglePitch,o.oMoveAngleYaw,o.oMoveAngleRoll=o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll
end
local function bz(o)
o.oFlags=(o.oFlags or 0)|(OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0x08)
o.oCollisionDistance=6000
o.oDrawingDistance=40000
end
local function bA(o)
local part=bx[o]
if part==nil then return end
aQ(o,part,ay())
if o.collisionData~=nil and type(load_object_collision_model)=="function"then
load_object_collision_model()
end
end
if type(hook_behavior)=="function"then
G.PART_BHV=hook_behavior(nil,OBJ_LIST_SURFACE or 9,false,bz,bA,"of tumble part")
end
local function aZ(o)
if o==nil or o.activeFlags==0 then return false end
return not OF.util.asks(OF.util,"owns")or OF.util.owns(o)
end
local function bl(o)if aZ(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end end
function G.stand_works()
local w=G.works()
local t=ay()
for i,part in ipairs(w.parts)do
if not aZ(az[i])and G.PART_BHV~=nil then
local dH=J.PARTS[part.kind]
local id=bM(dH.geo)
if id~=nil then
local o=OF.slots.spawn_non_sync(G.PART_BHV,id,part.row[1],part.row[2],part.row[3],nil)
if o~=nil then
bx[o]=part
local col=b6(dH.col)
if col~=nil then o.collisionData=col end
aQ(o,part,t)
az[i]=o
end
end
end
end
end
function G.take_works_down()
for i,o in pairs(az)do
bl(o)
az[i]=nil
end
aD,works=nil,{parts={}}
end
local function bB(b)
local t=ay()
local b7=0
for _,part in ipairs(G.works().parts)do
if part.kind=="arm"then
local now=J.part_pose("arm",part.n,part.row,t)
local cF=J.part_pose("arm",part.n,part.row,t-1/30)
b7=math.max(b7,J.arm_push(b,J.PARTS.arm,cF,now))
end
end
if b7>8 then OF.gamemodes.round_sound(SOUND_ACTION_BOUNCE_OFF_OBJECT or 0)end
end
local ad={}
local function ap(i)
local m=gMarioStates[i]
local e=ad[i]
if e==nil then
e={turn=0}
ad[i]=e
end
local v=m.vel
J.ease(e,m.pos.x,m.pos.y+G.drop_of(m),m.pos.z,v.x,v.y,v.z,0.4)
e.turn=(e.turn+math.sqrt(v.x*v.x+v.y*v.y+v.z*v.z)/K.R)%(2*math.pi)
return e
end
local function aN(i)
local m=gMarioStates[i]
return m~=nil and m.action==G.ACT
end
G.MOUSE={gain=0.018,spring=0.88,quiet=20}
local aq="skytumble"
local function aa(on)
if me==nil or on==(me.mouseHeld==true)then return end
if on then
me.mouseHeld=OF.util.asks(OF.util,"lend_setting")and OF.util.lend_setting("hudMouseLock",aq,
"djui_hud_is_mouse_locked","djui_hud_set_mouse_locked",true)==true
else
me.mouseHeld=false
if OF.util.asks(OF.util,"return_setting")then OF.util.return_setting("hudMouseLock",aq)end
end
end
G.grab_mouse=aa
function G.mouse_stick(live)
local b8=OF.util.asks(OF.input,"device")and OF.input.device()or"none"
local menu=OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()
aa(live and b8=="mouse"and not menu)
if not me.mouseHeld then
me.mx,me.my=0,0
return nil
end
local dx=tonumber(OF.util.optional("djui_hud_get_raw_mouse_x",0))or 0
local dy=tonumber(OF.util.optional("djui_hud_get_raw_mouse_y",0))or 0
local M=G.MOUSE
me.mx=math.max(-1,math.min(1,(me.mx or 0)*M.spring+dx*M.gain))
me.my=math.max(-1,math.min(1,(me.my or 0)*M.spring-dy*M.gain))
if dx~=0 or dy~=0 then me.mouseAt=N()end
if me.mouseAt==nil or N()-me.mouseAt>M.quiet*4 then return nil end
return me.mx,me.my
end
G.SPAN_STEP,G.SPAN_MAX,G.SPAN_UP,G.SPAN_DOWN=50,2600,700,160
function G.gate_span(g,now)
if g==nil or g.left~=nil then return end
if g.spanAsked~=nil and now-g.spanAsked<15 then return end
g.spanAsked=now
local a=(tonumber(g.yaw)or 0)*math.pi/0x8000
local c1,c2=math.sin(a),math.cos(a)
local function a_(s)
local x,z=g.x-c2*s,g.z+c1*s
local _,y=aW(x,g.y+G.SPAN_UP,z,0,-(G.SPAN_UP+G.SPAN_DOWN),0)
return y~=nil
end
if not a_(0)then return end
local function bV(cG)
local s=0
while s<G.SPAN_MAX and a_(cG*(s+G.SPAN_STEP))do s=s+G.SPAN_STEP end
return s
end
g.hx,g.hz=c1,c2
g.left,g.right=bV(-1),bV(1)
end
local bC="tbbump"
G.BUMP_WINDOW=12
local function a0(g,now)
me.metAt=me.metAt or{}
local t=me.metAt[g]
return t~=nil and now-t>=0 and now-t<G.BUMP_WINDOW
end
function G.take_bump(from,c3,c4,c5,px,py,pz)
if me==nil or not me.racing or me.fin~=nil or me.held>0 then return false end
local now=N()
if a0(from,now)then return false end
me.metAt[from]=now
local b=me.b
local function aA(v,cx)return math.max(-cx,math.min(cx,v))end
b.vx,b.vy,b.vz=b.vx+aA(c3,K.CAP),b.vy+aA(c4,K.CAP),b.vz+aA(c5,K.CAP)
b.x,b.y,b.z=b.x+aA(px,K.R),b.y+aA(py,K.R),b.z+aA(pz,K.R)
return true
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(bC,{round=true,fields={g="gi",f="gi",x="finite",y="finite",z="finite",
u="finite",v="finite",w="finite"}},function(data)
if OF.gamemodes.current()~=G.mode or data.g~=U()or me==nil then return end
local i=aT(data.f)
if i==nil or i==0 or not aN(i)then return end
local e=ad[i]or ap(i)
local b=me.b
if(e.x-b.x)^2+(e.y-b.y)^2+(e.z-b.z)^2>(3*K.R)^2 then return end
G.take_bump(data.f,data.x,data.y,data.z,data.u,data.v,data.w)
end)
end
local function bD(i,g,jx,jy,jz,dl,dm,dn,bN)
OF.util.send_to_player(i,OF.packet_stamp({ofp=bC,g=g,f=U(),x=-jx,y=-jy,z=-jz,
u=-dl*bN,v=-dm*bN,w=-dn*bN}),true,{plain=true})
end
G.PARK_KEEP,G.PARK_PULL=0.86,0.12
function G.park(b,goal)
local hx,hz=goal.hx,goal.hz
if hx==nil then
local a=(tonumber(goal.yaw)or 0)*math.pi/0x8000
hx,hz=math.sin(a),math.cos(a)
end
local dx,dz=b.x-goal.x,b.z-goal.z
local bn=dx*hx+dz*hz
local across=-dx*hz+dz*hx
if goal.left~=nil then
local cy=math.max(0,math.min(goal.left,goal.right)-K.R)
local keep=math.max(-cy,math.min(cy,across))
b.x,b.z=b.x-hz*(keep-across)*G.PARK_PULL,b.z+hx*(keep-across)*G.PARK_PULL
end
b.vx,b.vy,b.vz=b.vx*G.PARK_KEEP,0,b.vz*G.PARK_KEEP
b.x=b.x+b.vx-hx*bn*G.PARK_PULL
b.z=b.z+b.vz-hz*bn*G.PARK_PULL
b.y=b.y+(goal.y+K.R-b.y)*0.3
b.grounded,b.nx,b.ny,b.nz=true,0,1,0
b.turn=(b.turn+math.sqrt(b.vx*b.vx+b.vz*b.vz)/K.R)%(2*math.pi)
return bn
end
function G.void_y(c,a1)
local a=a1<=0 and c.starts[1]or c.gates[math.min(a1,#c.gates)]
local b=c.gates[math.min(a1+1,#c.gates)]or a
local low=math.min(a~=nil and a.y or c.floor,b~=nil and b.y or c.floor)
return low-K.FALL
end
G.COUNT_FROM=3
function G.count_frame(g)
if me==nil or g==nil then return end
if g.phase==J.COUNT then
if me.countSeq~=g.seq then me.countSeq,me.countT,me.countDigit=g.seq,0,0
else me.countT=me.countT+1 end
local bW=G.count_digit()
if bW~=me.countDigit then
me.countDigit=bW
local m=gMarioStates[0]
OF.gamemodes.round_sound(SOUND_GENERAL_COIN or 0)
end
end
if me.goAge>=0 then
me.goAge=me.goAge+1
if me.goAge>24 then me.goAge=-1 end
end
end
function G.count_digit()
if me==nil then return G.COUNT_FROM,0 end
local t=math.max(0,me.countT or 0)
local n=math.max(1,G.COUNT_FROM-math.floor(t/30))
return n,n==1 and math.min(1,(t-30*(G.COUNT_FROM-1))/30)or(t%30)/30
end
G.REPLAY_AFTER=75
function G.replay_start(c)
me.replay,me.passed,me.homeT=true,0,0
al(c,0)
me.held=15
say("Again! Roll it once more","good")
end
function G.home(g)
if g==nil then return false end
local r=G.runs()[g]
return r~=nil and r.fin~=nil
end
function G.my_frame(m)
local c,g=G.course_now()
if c==nil or g==nil or me==nil then return end
if g.seq~=me.seq then
me.seq,me.passed,me.fin,me.frames,me.sentCp,me.falls=g.seq,0,nil,0,-1,0
me.leftFloor=nil
me.replay,me.homeT=false,0
me.slot=bY()
me.racing=false
al(c,0)
end
if m.action~=G.ACT and G.ACT~=nil then set_mario_action(m,G.ACT,0)end
G.count_frame(g)
local aS=m.controller
local sx,sy=(aS.stickX or 0)/64,(aS.stickY or 0)/64
local dp,dq=math.sin(me.yaw*math.pi/0x8000),math.cos(me.yaw*math.pi/0x8000)
local live=g.phase==J.RACE and(me.fin==nil or me.replay)and me.held<=0
local mx,my=G.mouse_stick(g.phase==J.RACE or g.phase==J.COUNT)
if mx~=nil and mx*mx+my*my>sx*sx+sy*sy then sx,sy=mx,my end
if not live then sx,sy=0,0 end
J.tilt_step(me.tilt,J.stick_target(sx,sy,dp,dq))
if g.phase~=J.RACE then
local x,y,z=J.respawn(c,0,me.slot)
if me.passed==0 then me.b.x,me.b.y,me.b.z,me.b.vx,me.b.vy,me.b.vz=x,y,z,0,0,0 end
return
end
if not me.racing then
me.racing=true
me.frames=0
me.goAge=0
OF.gamemodes.round_sound(SOUND_MENU_STAR_SOUND_LETS_A_GO or 0)
end
if me.fin==nil then me.frames=me.frames+1 end
if me.held>0 then
me.held=me.held-1
return
end
local b=me.b
if me.fin~=nil and not me.replay then
G.park(b,c.gates[#c.gates])
G.follow(b,aS)
me.homeT=(me.homeT or 0)+1
if me.homeT>=G.REPLAY_AFTER then G.replay_start(c)end
return
end
local gx,gy,gz=J.gravity(me.tilt.x,me.tilt.z)
local ev=J.step(b,gx,gy,gz,bi)
bj(b)
aY(b)
bB(b)
if ev.land~=nil and ev.land>14 then
OF.gamemodes.round_sound(SOUND_ACTION_TERRAIN_LANDING or 0)
end
if bt("bumps","on")=="on"and me.fin==nil then
local now=N()
for _,entry in ipairs(OF.gamemodes.participants())do
local i=entry.localIndex
if i~=0 and aN(i)and not G.home(X(i))then
local e=ad[i]or ap(i)
local gi=X(i)
local bX=gi~=nil and not a0(gi,now)
local before={b.vx,b.vy,b.vz}
local aO,dr,dt,du,dv,dw,dA,cH=J.bump(b,e.x,e.y,e.z,e.vx,e.vy,e.vz)
if aO>0 and not bX then
b.vx,b.vy,b.vz=before[1],before[2],before[3]
elseif aO>0 then
me.metAt[gi]=now
bD(i,gi,dr,dt,du,dv,dw,dA,cH)
end
if aO>6 and bX then
OF.gamemodes.round_sound(SOUND_ACTION_BOUNCE_OFF_OBJECT or 0)
end
end
end
end
if me.replay then
local b9=c.gates[me.passed+1]
G.gate_span(b9,N())
if b9~=nil and J.in_gate(b9,b.x,b.y,b.z)then
me.passed=me.passed+1
if me.passed>=#c.gates then
say("GOAL!","good")
OF.gamemodes.round_sound(SOUND_MENU_STAR_SOUND or 0)
me.homeT,me.replay=0,false
else
OF.gamemodes.round_sound(SOUND_GENERAL_COIN or 0)
end
end
elseif me.fin==nil then
local ca=c.gates[me.passed+1]
G.gate_span(ca,N())
if ca~=nil and J.in_gate(ca,b.x,b.y,b.z)then
me.passed=me.passed+1
if me.passed>=#c.gates then
me.fin=me.frames
say("GOAL!","good")
OF.gamemodes.round_sound(SOUND_MENU_STAR_SOUND or 0)
else
OF.gamemodes.round_sound(SOUND_GENERAL_COIN or 0)
if c.laps~=nil then
local per=math.floor(#c.gates/c.laps)
if per>0 and me.passed%per==0 then
say(OF.lang.fill("LAP @",math.floor(me.passed/per)+1),"good")
end
end
end
bK(me.seq,me.passed,me.fin)
me.sentCp=me.passed
me.homeT=0
end
end
local cl=G.void_y(c,me.passed)
G.lastSurface=nil
local _,_,_,_,cz=aW(b.x,b.y,b.z,0,320,0)
if cz~=nil and cz>0.5 then me.inside=(me.inside or 0)+1 else me.inside=0 end
if J.fell(c,b.y,cl)or b.y<-5500 or me.inside>=G.INSIDE_FRAMES then
me.inside=0
me.falls=me.falls+1
al(c,math.min(me.passed,#c.gates-1))
me.held=15
say("FALL OUT","bad")
OF.gamemodes.round_sound(SOUND_MARIO_WAAAOOOW or 0)
end
G.follow(b,aS)
end
local function aB()
local bo=OF.gamemodes.state()
return bo==OF.gamemodes.ACTIVE or bo==OF.gamemodes.MOMENT or bo==OF.gamemodes.RESULTS
end
G.showing=aB
function G.end_frame(m)
if me==nil then return end
aa(false)
if G.ACT==nil or m.action~=G.ACT then return end
local b=me.b
local c=G.course_now()
if not me.racing or me.held>0 then
b.vx,b.vy,b.vz=0,0,0
return
end
if me.fin~=nil and not me.replay and c~=nil then
G.park(b,c.gates[#c.gates])
return
end
if b.rest~=true and c~=nil and(J.fell(c,b.y,G.void_y(c,me.passed))or b.y<-5500)then
b.vx,b.vy,b.vz=0,0,0
b.rest=true
return
end
J.wind_down(b,bi)
bj(b)
end
function G.follow(b,cm)
local cb=math.sqrt(b.vx*b.vx+b.vz*b.vz)
if cb>G.CAM.followFrom then
local want=math.atan(b.vx,b.vz)*0x8000/math.pi
local d=(want-me.yaw+0x8000)%0x10000-0x8000
me.yaw=(me.yaw+d*G.CAM.follow*math.min(1,cb/30))%0x10000
end
local cc=cm.buttonDown or 0
if OF.util.has_flag(cc,L_CBUTTONS or 0x0002)then me.yaw=(me.yaw+600)%0x10000 end
if OF.util.has_flag(cc,R_CBUTTONS or 0x0001)then me.yaw=(me.yaw-600)%0x10000 end
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
G.ACT=at_load("allocate_mario_action",(ACT_GROUP_AUTOMATIC or 0x1C0)|(ACT_FLAG_INTANGIBLE or 0x10000000)
|(ACT_FLAG_INVULNERABLE or 0x20000))
function G.act_roll(m)
local ba
if m.playerIndex==0 and me~=nil then
local b=me.b
m.pos.x,m.pos.y,m.pos.z=b.x,b.y-G.drop_of(m),b.z
m.vel.x,m.vel.y,m.vel.z=b.vx,b.vy,b.vz
ba=math.sqrt(b.vx*b.vx+b.vz*b.vz)
if ba>0.5 then m.faceAngle.y=math.floor(math.atan(b.vx,b.vz)*0x8000/math.pi)end
else
ba=math.sqrt(m.vel.x*m.vel.x+m.vel.z*m.vel.z)
end
m.forwardVel=ba
m.peakHeight=m.pos.y
if ba<2 then
at_load("set_mario_animation",m,MARIO_ANIM_FIRST_PERSON or 0)
else
at_load("set_mario_anim_with_accel",m,MARIO_ANIM_RUNNING or 0x72,math.floor(math.min(4,ba/8)*0x10000))
end
at_load("vec3f_copy",m.marioObj.header.gfx.pos,m.pos)
at_load("vec3s_set",m.marioObj.header.gfx.angle,0,m.faceAngle.y,0)
return 0
end
if G.ACT~=nil then
at_load("hook_mario_action",G.ACT,{every_frame=G.act_roll})
end
local function bO()
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then return false end
if OF.util.optional("is_transition_playing",false)==true then return false end
return gLakituState~=nil and gLakituState.pos~=nil
end
function G.camera_frame()
if me==nil or not bO()then return end
local m=gMarioStates[0]
if m==nil or m.action~=G.ACT or m.area==nil or m.area.camera==nil then return end
local b,C=me.b,G.CAM
local f=me.focus
if f==nil then
f={x=b.x,y=b.y,z=b.z}
me.focus=f
else
f.x=f.x+(b.x-f.x)*0.6
f.y=f.y+(b.y-f.y)*C.ease
f.z=f.z+(b.z-f.z)*0.6
end
local yaw=me.yaw*math.pi/0x8000
local fx,fz=math.sin(yaw),math.cos(yaw)
local tx,tz=me.tilt.x*C.lean,me.tilt.z*C.lean
local cA=tx*fx+tz*fz
tx,tz=tx-2*cA*fx,tz-2*cA*fz
local ex,ey,ez=J.turn(tx,tz,-fx*C.dist,C.height,-fz*C.dist)
local dB,dC,dD=J.turn(tx,tz,fx*C.ahead,C.focusUp,fz*C.ahead)
local ux,uy,uz=J.turn(tx,tz,0,1,0)
local p={x=f.x+ex,y=f.y+ey,z=f.z+ez}
local a={x=f.x+dB,y=f.y+dC,z=f.z+dD}
local s=gLakituState
s.pos.x,s.pos.y,s.pos.z=p.x,p.y,p.z
s.curPos.x,s.curPos.y,s.curPos.z=p.x,p.y,p.z
s.goalPos.x,s.goalPos.y,s.goalPos.z=p.x,p.y,p.z
s.focus.x,s.focus.y,s.focus.z=a.x,a.y,a.z
s.curFocus.x,s.curFocus.y,s.curFocus.z=a.x,a.y,a.z
s.goalFocus.x,s.goalFocus.y,s.goalFocus.z=a.x,a.y,a.z
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
s.roll=J.roll_for_up(p.x,p.y,p.z,a.x,a.y,a.z,ux,uy,uz)
local back=math.floor(math.atan(p.x-a.x,p.z-a.z)*0x8000/math.pi)%0x10000
s.yaw=back
local a2=m.area.camera
a2.pos.x,a2.pos.y,a2.pos.z=p.x,p.y,p.z
a2.focus.x,a2.focus.y,a2.focus.z=a.x,a.y,a.z
a2.yaw=back
end
local aR={}
function G.orb_model(bp)
local aE="red"
if OF.util.asks(OF.ball,"balloon_colour")then aE=OF.ball.balloon_colour(bp)or"red"end
local aP=aR[aE]
if aP==nil then
aP=false
local geo="of_tb_orb_"..aE.."_geo"
local id=OF.util.optional("smlua_model_util_get_id",nil,geo)
if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then aP=id end
aR[aE]=aP
end
if aP~=false then return aP,K.R/G.ORB_MODEL_R end
local id,scale=OF.ball.model(K.R)
return id,scale
end
local drawn={}
local function a3(i,x,y,z,cd,turn)
local id,scale=G.orb_model(i)
local name="tbOrb"..i
local token=OF.gamemodes.show_token(name,id,{x=x,y=y,z=z})
if token==nil then return end
drawn[i]=true
OF.util.optional("obj_scale",nil,token,scale)
token.oFaceAngleYaw=math.floor(cd*0x8000/math.pi)%0x10000
token.oFaceAnglePitch=math.floor(turn*0x8000/math.pi)%0x10000
end
function G.draw_orbs()
local ce={}
for _,entry in ipairs(OF.gamemodes.participants())do
local i=entry.localIndex
local m=gMarioStates[i]
if m~=nil and aN(i)then
ce[i]=true
if i==0 and me~=nil then
a3(0,me.b.x,me.b.y,me.b.z,me.b.travel,me.b.turn)
else
local e=ap(i)
local cf=math.atan(e.vx or 0,e.vz or 1)
a3(i,e.x,e.y,e.z,cf,e.turn)
end
end
end
for i in pairs(drawn)do
if not ce[i]then
OF.gamemodes.hide_token("tbOrb"..i)
drawn[i]=nil
ad[i]=nil
end
end
end
local scaled={}
function G.scale_mario(m)
local o=m~=nil and m.marioObj or nil
if o==nil then return end
local s=(m.action==G.ACT)and G.MARIO_SCALE or nil
if s~=nil then
o.header.gfx.scale.x,o.header.gfx.scale.y,o.header.gfx.scale.z=s,s,s
scaled[m.playerIndex]=true
elseif scaled[m.playerIndex]then
o.header.gfx.scale.x,o.header.gfx.scale.y,o.header.gfx.scale.z=1,1,1
scaled[m.playerIndex]=nil
end
end
local function a8()
for i in pairs(scaled)do
local m=gMarioStates[i]
if m~=nil and m.marioObj~=nil then
m.marioObj.header.gfx.scale.x,m.marioObj.header.gfx.scale.y,m.marioObj.header.gfx.scale.z=1,1,1
end
scaled[i]=nil
end
end
function G.standings()
local c,g=G.course_now()
if c==nil then return{}end
local runs=G.runs()
local list={}
for _,entry in ipairs(OF.gamemodes.participants())do
local i=entry.localIndex
local cI=X(i)
if cI~=nil then
local r=runs[cI]or{cp=0}
local cJ,bE=r.cp,r.fin
local x,y,z
local cg=false
if i==0 and me~=nil then
cg=bE==nil and me.fin~=nil
cJ,bE=math.max(cJ,me.passed),bE or me.fin
x,y,z=me.b.x,me.b.y,me.b.z
else
local m=gMarioStates[i]
x,y,z=m.pos.x,m.pos.y+G.drop_of(m),m.pos.z
end
list[#list+1]={id=cI,i=i,fin=bE,prov=cg,
prog=bE~=nil and#c.gates or J.progress(c,math.min(cJ,#c.gates),x,y,z)}
end
end
J.order(list)
return list,c,g
end
local av={}
local aF
function G.final_rows()
local g=G.game()
if g==nil then return av end
if g.phase==J.RACE or g.phase==J.INTRO or g.phase==J.COUNT then
local list,c=G.standings()
local rows={}
for k,e in ipairs(list)do
local bq
if e.fin~=nil then bq=aF(e.fin)
elseif c~=nil then bq=string.format("%.0f%%",100*math.min(1,(e.prog or 0)/math.max(1,#c.gates)))
end
rows[#rows+1]={localIndex=e.i,name=aJ(e.i),right=bq,place=k}
end
return rows
end
local c6,runs=G.points(),G.runs()
local list={}
for _,entry in ipairs(OF.gamemodes.participants())do
local cK=X(entry.localIndex)
if cK~=nil then list[#list+1]={i=entry.localIndex,id=cK,pts=c6[cK]or 0}end
end
table.sort(list,function(a,b)
if a.pts~=b.pts then return a.pts>b.pts end
return a.id<b.id
end)
local rows={}
for k,e in ipairs(list)do
local place=k
if k>1 and list[k-1].pts==e.pts then place=rows[k-1].place end
local r=runs[e.id]
local cn=(r~=nil and r.fin~=nil)and aF(r.fin)or"--"
rows[k]={localIndex=e.i,name=aJ(e.i),right=cn,place=place}
end
av=rows
return rows
end
aF=function(frames)
local t=math.max(0,math.floor((frames or 0)/3))
return string.format("%.0f:%02.0f.%.0f",math.floor(t/600),math.floor(t/10)%60,t%10)
end
G.clock=aF
local function bb(n)
local s="th"
if n%100<11 or n%100>13 then
if n%10==1 then s="st"elseif n%10==2 then s="nd"elseif n%10==3 then s="rd"end
end
return tostring(n)..s
end
function G.draw_hud()
local O=OF.hud
if O==nil or me==nil then return end
local sw,sh=O.screen()
local list,c,g=G.standings()
if c==nil or g==nil then return end
local cL=G.info(g.course)or{name=""}
local name=OF.lang.t(cL.name)
local n=math.max(1,#c.gates)
local mine=0
for _,e in ipairs(list)do if e.i==0 then mine=math.min(1,(e.prog or 0)/n)end end
local bF=nil
if c.laps~=nil then
local per=math.max(1,math.floor(#c.gates/c.laps))
local c7=math.min(c.laps,math.floor(me.passed/per)+1)
bF=OF.lang.fill("LAP @",tostring(c7).."/"..tostring(c.laps))
end
if type(O.state_line)=="function"then
O.state_line("tbCourse",name,{figure=bF,prio=40,tone="target",meter=mine})
end
local co=OF.gamemodes.stateLineY or(O.MARGIN or 16)+60
local cp=type(O.state_line_height)=="function"and O.state_line_height()or 28
local ch=math.min(360,math.floor(sw*0.38))
local cq,by=sw/2-ch/2,co+cp+12
O.rect(cq-2,by-1,ch+4,8,O.C.plate,150)
O.rect(cq,by+1,ch*mine,4,O.C.gold,140)
for _,e in ipairs(list)do
if e.i~=0 then O.diamond(cq+ch*math.min(1,(e.prog or 0)/n),by+3,8,O.C.ink2,210)end
end
O.diamond(cq+ch*mine,by+3,13,O.C.gold,255)
local rx,ry,rr=70,sh-70,40
O.arc(rx,ry,rr,1,3,O.C.ink2,170,32)
local yaw=me.yaw*math.pi/0x8000
local c8,c9=math.sin(yaw),math.cos(yaw)
local da=(me.tilt.x*c8+me.tilt.z*c9)/K.TILT
local cr=(me.tilt.x*-c9+me.tilt.z*c8)/K.TILT
O.diamond(rx+cr*rr,ry-da*rr,12,O.C.gold,255)
O.diamond(rx,ry,5,O.C.ink2,200)
local modes=OF.gamemodes
if g.phase==J.COUNT and OF.util.asks(modes,"draw_count_digit")then
local cs,cM=G.count_digit()
modes.draw_count_digit(cs,cM*30)
end
if me.goAge>=0 and type(O.go)=="function"then O.go(me.goAge)end
if me.word~=nil and me.wordAge<60 then
me.wordAge=me.wordAge+1
local a=math.floor(255*math.min(1,(60-me.wordAge)/15))
O.text_centred(me.word,sw/2,sh*0.62,"title",O.C[me.wordTone]or O.C.ink,a)
end
if g.phase==J.RESULT then G.draw_results(sw,sh,list)end
end
function G.draw_results(dE,dF,list)
local aG=OF.hud
local rows=math.min(#list,16)
local w,bP=420,20
local x,y=dE/2-w/2,dF/2-(rows*bP+40)/2
aG.rect(x,y,w,rows*bP+40,aG.C.plate,200)
aG.text(OF.lang.t("RESULTS"),x+14,y+8,"body",aG.C.gold,255)
for k=1,rows do
local e=list[k]
local yy=y+32+(k-1)*bP
local col=e.i==0 and aG.C.gold or aG.C.ink
aG.text(bb(k),x+14,yy,"caption",col,255)
aG.text(aJ(e.i),x+64,yy,"caption",col,255)
aG.text(e.fin~=nil and aF(e.fin)or"--",x+260,yy,"caption",col,230)
end
end
local mode={
key="skytumble",
name="Sky Tumble",
ownGo=true,
blurb="you are a glass orb - tilt your world and roll for the goal",
how="You are a glass orb on a floating sky stage.\n"
.."The stick tilts YOUR world: the stage tips on your screen, you roll downhill.\n"
.."One race on the map you pick: the gates in order, then through the goal ring.\n"
.."Fall off and you are back at your last gate.\n"
.."Bumpers throw you, boost pads fling you, belts push you, ferries carry you.\n"
.."Turntables, rocking slabs and rising pillars carry you; sweeper arms shove.\n"
.."C-left / C-right turn the view. Keyboard: the move keys or the mouse tilt.\n"
.."First home wins; places lock at the goal and you roll on till the rest finish.\n"
.."When all but the last are home, it ends: places by time, then by distance.",
aims={[bG]="Roll through the gates to the goal ring - fastest wins the race."},
lobbyRules={interactions=PLAYER_INTERACTIONS_NONE},
minPlayers=1,
teams=false,
symmetric=true,
pinsOnPlayers=false,
maps={},
mapCourse={need={"tbS1","tbF1"},also={"tbC1","tbDisc","tbArm","tbRock","tbLift"}},
defaultLimit=0,
music=SEQ_LEVEL_SLIDE,
boardTitle="Race",
resultsBy="splits",
fixedCamera=true,
room={sweep={"cannons","enemies","hazards"}},
options={
{key="laps",name="Laps",
help="the laps of a circuit (the Skyline Circuit)",
choices={
{key="3",name="3",help="about two minutes"},
{key="4",name="4",help="about three minutes"},
{key="5",name="5",help="about four minutes"},
}},
{key="bumps",name="Orb bumps",
help="whether the orbs knock each other",
choices={
{key="on",name="on",help="orbs bounce off each other"},
{key="off",name="off",help="orbs roll through each other"},
}},
},
}
G.mode=mode
function mode.terms()
local map=G.map_info()
if map~=nil and map.laps then return OF.lang.fill("@, @ laps",map.name,G.laps())end
if map~=nil then return OF.lang.fill("@, start to goal",map.name)end
return OF.lang.t("one race, start to goal")
end
function mode.setup(players,b_)
local _=b_
for _,entry in ipairs(players)do OF.gamemodes.set_role(entry.localIndex,bG)end
end
function mode.late_join(br)
local _=br
return bG
end
function mode.player_done(aH)
local db=gNetworkPlayers[aH]
if db~=nil and G.home(db.globalIndex)then return true end
return aH==0 and me~=nil and me.fin~=nil
end
function mode.on_start()
av={}
me=aV()
ad={}
ae,T=nil,{}
G.forget_map()
H=nil
if OF.util.is_host()then
H={phase=J.INTRO,t=0,stage=1,seq=0,pts={},wins={},st=nil,
order={1}}
a5(1)
ah()
end
end
function mode.cleanup()
local m=gMarioStates[0]
if m~=nil and m.action==G.ACT then
at_load("set_mario_action",m,ACT_FREEFALL or 0x0100088C,0)
end
for i in pairs(drawn)do OF.gamemodes.hide_token("tbOrb"..i)end
drawn,ad={},{}
G.take_works_down()
a8()
if me~=nil then aa(false)end
me,H=nil,nil
ae,T=nil,{}
if OF.util.is_host()then
OF.util.publish(aC,nil)
OF.util.publish(aw,nil)
OF.util.publish(aI,nil)
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if H==nil then return end
if G.course_now()==nil then
H.noCourse=(H.noCourse or 0)+1
if H.noCourse>150 then
OF.gamemodes.abandon("This place has no Sky Tumble course.")
return
end
end
G.host_frame()
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if me==nil then me=aV()end
local mine=G.points()[U()]or 0
if OF.util.score(0)~=mine then OF.util.publish_row(0,"ofScore",mine)end
end
function mode.scenery()
if OF.gamemodes.sceneryGone or not aB()then
for i in pairs(drawn)do OF.gamemodes.hide_token("tbOrb"..i)end
drawn={}
G.take_works_down()
return
end
G.draw_orbs()
G.stand_works()
end
function mode.hud()
if not OF.util.can_play(0)then return end
pcall(G.draw_hud)
end
function mode.clock_face()
local g=G.game()
if g==nil then return nil end
if g.phase==J.RACE then return{timer=g.left}end
return nil
end
function mode.standing(bs)
local list=G.standings()
for k,e in ipairs(list)do
if e.i==bs then return bb(k)end
end
return nil
end
function mode.may_attack(bQ,ci)
local _,_=bQ,ci
return false
end
function mode.death_place(from)
local _=from
if me==nil then return nil end
return{x=me.b.x,y=me.b.y-G.drop_of(gMarioStates[0]),z=me.b.z}
end
function G.host_book()return H end
function G.leaves(i,why)
if H~=nil and H.st~=nil then
local g=X(i)
local run=g~=nil and H.st.runs[g]or nil
if run~=nil and run.fin~=nil and why=="afk"then return i end
if g~=nil and J.left(H.st,g)then R()end
end
return i
end
mode.contract={
syncKeys={"ofM_TbGame","ofM_TbRun","ofM_TbPts"},
death="fake",
respawn="own",
late="play",
leaves=function(i,why)return G.leaves(i,why)end,
endStats={"Place","Time"},
nameTag="engine",
controls={
{button="Stick",text="Tilt the world"},
{button="C",text="Turn the view"},
{button="Mouse",text="Tilt the world (keyboard and mouse)"},
},
rules="Each player is a glass orb; the stick tilts their own world and the orb rolls downhill. Pass the "
.."gates in order to the goal ring; a fall puts you back at your last gate (on safe ground, never on a "
.."bumper). Your place is locked the moment you reach the goal, then you are back at the start to roll "
.."the course again while the rest finish. First home wins; when all but the last are home the race is "
.."over and placed, like Turbo Racer.",
}
function mode.controls_lines()
local t=OF.lang.t
local say=OF.util.asks(OF.input,"device_says")and OF.input.device_says or function(a)return a end
return{
say(t("Stick").." - "..t("tilt your world"),t("Move keys or mouse").." - "..t("tilt your world")),
say(t("C-left / C-right").." - "..t("turn the view"),t("Camera keys").." - "..t("turn the view")),
}
end
function mode.board()
return G.final_rows()
end
mode.end_stat=OF.gamemodes.board_stat
function G.before_frame(m)
if m.playerIndex~=0 or me==nil or not aB()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
G.end_frame(m)
return
end
if not OF.util.can_play(0)then
aa(false)
return
end
G.my_frame(m)
end
G.me_now=function()return me end
OF.gamemodes.hook(mode,HOOK_BEFORE_MARIO_UPDATE,function(m)G.before_frame(m)end)
OF.gamemodes.hook(mode,HOOK_MARIO_UPDATE,function(m)
if not aB()then return end
G.scale_mario(m)
end)
OF.gamemodes.hook(mode,HOOK_ON_PLAY_MODE_UPDATE,function()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or not OF.util.can_play(0)then return end
G.camera_frame()
end)
OF.gamemodes.register(mode)
