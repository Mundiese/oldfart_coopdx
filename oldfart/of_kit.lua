OF=OF or{}
OF.kit=OF.kit or{}
local kit=OF.kit
kit.ROCK="rock"
kit.SHOVE="shove"
kit.DRILL="drill"
kit.HOVER="hover"
kit.FRAG="frag"
kit.NUT="nut"
kit.ROW_OF={rock="rock",shove="shovegrenade",drill="drill",hover="waterpack",
frag="grenade",nut="flashbang",owl="owlwhistle",bullet="bulletride",breath="flamebreath",
swing="hammerswing",rewind="rewindwatch",vine="grapplevine",
vault="polevault",spool="ropespool",tornado="tornado"}
kit.EXTRA=kit.EXTRA or{}
kit.KIND_ROCK=1
kit.KIND_SHOVE=2
kit.KIND_FRAG=3
kit.KIND_FX=10
kit.KIND_JET=11
kit.KIND_RING=12
kit.KIND_PACK=13
kit.KIND_BOOM=14
kit.ROCK_R=120
kit.ROCK_MESH_R=180
kit.ROCK_MODEL="E_MODEL_HMC_ROLLING_ROCK"
kit.ROCK_SPEED=46
kit.ROCK_TOP=70
kit.ROCK_GRAVITY=4
kit.ROCK_DOWNHILL=3
kit.ROCK_LIFE=150
kit.ROCK_BOUNCES=2
kit.ROCK_STEP=60
kit.ROCK_AHEAD=150
kit.ROCK_PAD=50
kit.ROCK_PUSH=45
kit.ROCK_LIFT=38
kit.ROCK_WEDGES=1
kit.ROCK_REST=20
kit.ROCK_MOST=3
kit.SHOVE_MODEL="E_MODEL_BOBOMB_BUDDY"
kit.FRAG_MODEL="E_MODEL_BLACK_BOBOMB"
kit.MARK_OF={[2]=1,[3]=2}
kit.SHOVE_MOST=2
kit.FRAG_MOST=2
kit.FRAG_REST=60
kit.FRAG_RADIUS=560
kit.TERRAIN_BLAST=220
kit.FRAG_PUSH=30
kit.FRAG_LIFT=32
kit.LOB_LIFE=300
kit.LOB_SPENT=0x47
kit.SHOVE_RADIUS=650
kit.SHOVE_PUSH=75
kit.SHOVE_LIFT=46
kit.SAFE_FRAMES=120
kit.SHOVE_REST=30
kit.LINGER=45
kit.BOWSER_SHARE={[1]=1,[2]=0.2,[3]=1}
kit.BOWSER_REACH=190+250
kit.DRILL_SPIN=14
kit.DRILL_SINK=150
kit.DRILL_SPEED=30
kit.DRILL_TURN=0x0C00
kit.DRILL_MOST=300
kit.DRILL_UP=72
kit.DRILL_HIT_FRAMES=12
kit.DRILL_HIT_R=170
kit.DRILL_HIT_HIGH=260
kit.DRILL_LAUNCH=70
kit.DRILL_WEDGES=1
kit.DRILL_CLIMB=80
kit.DRILL_DROP=120
kit.DRILL_FLAT=0.7
kit.DRILL_SPIN_RATE=0x2800
kit.DRILL_HIT_BELOW=60
kit.FUEL=150
kit.FUEL_START=10
kit.REFILL_GROUND=1
kit.REFILL_WATER=8
kit.HOVER_RISE=9
kit.HOVER_PULL=4
kit.HOVER_FALL=-10
kit.HOVER_SPEED=20
kit.HOVER_TURN=0x0600
kit.HOVER_BRAKE=5
kit.PACK_MODEL="of_kit_jetpack_geo"
kit.JET_MODEL="of_kit_jet_geo"
kit.JET_MATERIAL="of_kit_jet_material"
kit.PACK_NOZZLE_X=13
kit.PACK_NOZZLE_Y=-40
kit.PACK_NOZZLE_Z=-15
kit.JET_UNIT=100
kit.PACK_UP=84
kit.PACK_BACK=16
kit.PACK_LOOK=15
kit.JET_LONG=260
kit.JET_RATE=14
kit.JET_PERIOD=128
kit.SAMPLE_DRILL="sound/of_drill.aiff"
kit.SAMPLE_HOVER="sound/of_hover.aiff"
local function mine()
return OF.util.optional("network_global_index_from_local",0,0)or 0
end
local function bits(...)
local b5=0
for _,b in ipairs({...})do b5=b5+(b or 0)end
return b5
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function aj(cu)
return math.floor(cu or 0)%0x10000
end
local function aB(yaw,want,most)
local bp=((want-yaw+0x8000)%0x10000)-0x8000
if bp>most then bp=most elseif bp<-most then bp=-most end
return aj(yaw+bp)
end
local function aD(dx,dz,fallback)
return OF.util.optional("atan2s",fallback or 0,dz,dx)or fallback or 0
end
local function aT(dr)
if dr==nil or gNetworkPlayers==nil then return false end
local np,me=gNetworkPlayers[dr],gNetworkPlayers[0]
if np==nil or me==nil or not np.connected then return false end
return np.currLevelNum==me.currLevelNum and np.currAreaIndex==me.currAreaIndex
end
local function d4()return OF.powerups end
local function J(dt)
if OF.util.asks(OF.gadgets,"stands_down")then return OF.gadgets.stands_down(dt)==true end
return not OF.groups.affects(dt)
end
kit.stands_down=J
function kit.carries(ba,tool)
local row=kit.ROW_OF[tool or""]
if row==nil or not OF.util.asks(OF.powerups,"carrying")then return false end
return OF.powerups.carrying(ba,row)==true
end
function kit.b_refused()
return OF.util.asks(OF.powerups,"b_refused")and OF.powerups.b_refused()==true
end
function kit.b_held(m)
if m==nil or m.controller==nil or kit.b_refused()then return false end
if OF.util.asks(OF.powerups,"use_down")then return OF.powerups.use_down(m)==true end
return OF.util.has_flag(m.controller.buttonDown or 0,B_BUTTON)
end
function kit.use_pressed(m)
if m==nil or kit.b_refused()then return false end
if OF.util.asks(OF.powerups,"use_pressed")then return OF.powerups.use_pressed(m)==true end
return OF.util.has_flag(m.input or 0,INPUT_B_PRESSED)
end
local bq=kit.use_pressed
function kit.floor_limit()
local br=gLevelValues
if br==nil then return-11000 end
return tonumber(br.floorLowerLimit)or-11000
end
function kit.floor_at(x,y,z)
if type(find_floor)~="function"then return nil end
local height,bd=find_floor(x,y,z)
local b6=kit.floor_limit()
if bd==nil or height==nil or height<=b6+1 then return nil end
return height,bd
end
local bZ={
"SURFACE_BURNING","SURFACE_DEATH_PLANE","SURFACE_INSTANT_QUICKSAND",
"SURFACE_INSTANT_MOVING_QUICKSAND","SURFACE_DEEP_QUICKSAND",
"SURFACE_DEEP_MOVING_QUICKSAND","SURFACE_QUICKSAND","SURFACE_MOVING_QUICKSAND",
"SURFACE_SHALLOW_QUICKSAND","SURFACE_SHALLOW_MOVING_QUICKSAND",
"SURFACE_VERTICAL_WIND","SURFACE_HORIZONTAL_WIND",
}
function kit.hostile(bb)
for _,name in ipairs(bZ)do
local v=_G[name]
if type(v)=="number"and v==bb then return true end
end
return false
end
function kit.wet(x,b7,z)
if type(find_water_level)~="function"then return false end
local bN=find_water_level(x,z)
return type(bN)=="number"and bN>b7+10
end
function kit.diggable(x,y,z)
local height,floor=kit.floor_at(x,y,z)
if height==nil then return nil,"There is no ground there."end
if floor.object~=nil then return nil,"Not through a platform."end
local ny=floor.normal~=nil and floor.normal.y or 1
if ny<kit.DRILL_FLAT then return nil,"Too steep to dig."end
if kit.hostile(floor.type or 0)then return nil,"Not into that."end
if kit.wet(x,height,z)then return nil,"Not under water."end
return height
end
local function bh(d5,d6,d7,dx,dy,dz)
if OF.util.asks(OF.gadgets,"cast")then return OF.gadgets.cast(d5,d6,d7,dx,dy,dz)end
return nil
end
local function ab(m,x,y,z)
local p=d4()
if p~=nil and type(p.body_apart)=="function"then return p.body_apart(m,x,y,z)end
local dx,dy,dz=m.pos.x-x,m.pos.y+80-y,m.pos.z-z
return dx*dx+dy*dy+dz*dz
end
local function sound(id)
if id~=nil and OF.util.asks(OF.sounds,"play")then OF.sounds.play(id)end
end
local function O(o,id)
if id~=nil and OF.util.asks(OF.sounds,"play_from")then OF.sounds.play_from(o,id)end
end
kit.samples=kit.samples or{}
function kit.sample(path)
local b8=kit.samples[path]
if b8~=nil then return b8 or nil end
if type(audio_sample_load)~="function"then return nil end
local ok,bs=pcall(audio_sample_load,path)
kit.samples[path]=(ok and bs)or false
return(ok and bs)or nil
end
function kit.play_sample(path,m,fallback,volume)
local bt=kit.sample(path)
if bt~=nil and type(audio_sample_play)=="function"and m~=nil and m.pos~=nil then
pcall(audio_sample_play,bt,{x=m.pos.x,y=m.pos.y,z=m.pos.z},volume or 1)
return true
end
if fallback~=nil and m~=nil and m.marioObj~=nil then
O(m.marioObj,fallback)
end
return false
end
kit.safeFor=0
function kit.fly(m,cv,cw,cS,cT,bu)
if m==nil or m.pos==nil then return false end
local dx,dz=m.pos.x-cv,m.pos.z-cw
local yaw=(dx*dx+dz*dz)>1 and aD(dx,dz,m.faceAngle.y)or m.faceAngle.y
m.faceAngle.y=aj(yaw+0x8000)
set_mario_action(m,ACT_THROWN_BACKWARD,0)
m.forwardVel=-(cS or 40)
m.vel.x=sins(m.faceAngle.y)*m.forwardVel
m.vel.z=coss(m.faceAngle.y)*m.forwardVel
m.vel.y=cT or 40
if(bu or 0)>0 then
m.hurtCounter=(m.hurtCounter or 0)+4*bu
end
kit.safeFor=kit.SAFE_FRAMES
return true
end
function kit.hit_me(b9,x,z,cU,cV,ca)
local m=gMarioStates[0]
if m==nil or J(b9)then return false end
local p=d4()
if p==nil or type(p.ball_may_touch)~="function"or not p.ball_may_touch(m)then
return false
end
return kit.fly(m,x,z,cU,cV,ca)
end
kit.bowserShare=0
function kit.hit_bowser(x,y,z,share)
local p=d4()
if p==nil or type(id_bhvBowser)~="number"then return false end
local P=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvBowser)
if P==nil or P.activeFlags==0 or not p.may_hit_enemy(P)then return false end
local aU=p.BOWSER_HIT_ACTION or 12
local aE=p.BOWSER_DEAD_ACTION or 4
if P.oAction==aU or P.oAction==aE
or(P.oHealth or 0)<=0 or(P.oHeldState or 0)~=0 then
return false
end
local dx,dy,dz=(P.oPosX or 0)-x,(P.oPosY or 0)-y,(P.oPosZ or 0)-z
if dx*dx+dy*dy+dz*dz>kit.BOWSER_REACH*kit.BOWSER_REACH then return false end
kit.bowserShare=kit.bowserShare+(share or 1)
if kit.bowserShare<0.999 then
sound(SOUND_OBJ_BOWSER_LAUGH)
return true
end
kit.bowserShare=0
P.oHealth=(P.oHealth or 1)-1
P.oAction=P.oHealth<=0 and aE or aU
OF.util.optional("network_send_object",nil,P,true)
sound(SOUND_GENERAL_METAL_POUND)
return true
end
function kit.strike_near(x,y,z,cx,cb,cc)
local p=d4()
if p==nil or type(p.each_enemy)~="function"then return 0 end
local word=_G[cb or"ATTACK_KICK_OR_TRIP"]
local a0=0
p.each_enemy(function(o)
if cc[o]or not p.may_hit_enemy(o)then return end
if p.touches(o,x,y,z,cx)then
cc[o]=true
if p.strike(o,word)then a0=a0+1 end
end
end)
return a0
end
kit.live=kit.live or{}
local function ak(o)
local cd=OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1
if not OF.util.has_flag(o.oFlags or 0,cd)then
o.oFlags=(o.oFlags or 0)+cd
end
end
local function ae(o)
local du=kit.live[o]
local gi=(du~=nil and du.lobbed)and(tonumber(o.oBehParams2ndByte)or-1)
or(o.oBehParams or 0)-1
if gi<0 then return nil,nil end
return gi,OF.util.local_from_global(gi)
end
local function scale(o,s)
OF.util.optional("obj_scale",nil,o,s)
end
function kit.remove(o)
if o==nil then return end
local cy=kit.live[o]
if cy~=nil and cy.kind<kit.KIND_FX and OF.util.asks(OF.slots,"delete_synced")then
cy.done,cy.removed=true,true
if OF.slots.delete_synced(o)then kit.live[o]=nil end
return
end
kit.live[o]=nil
OF.util.optional("obj_mark_for_deletion",nil,o)
end
function kit.forget_gone()
local aI=nil
for o,eO in pairs(kit.live)do
if o.activeFlags==0 then
aI=aI or{}
aI[#aI+1]=o
end
end
if aI~=nil then for _,o in ipairs(aI)do kit.live[o]=nil end end
end
local function al(o)
ak(o)
local kind=o.oBehParams2ndByte or 0
if kind==0 then return end
local had=kit.live[o]
if had~=nil and had.kind==kind and(had.age or 0)==0 then return end
local dv={
kind=kind,age=0,
x=o.oPosX or 0,y=o.oPosY or 0,z=o.oPosZ or 0,
yaw=o.oMoveAngleYaw or 0,speed=o.oForwardVel or 0,vy=o.oVelY or 0,
bounces=0,touches=0,seen={},hitMe=false,
}
if kind==kit.KIND_ROCK then
scale(o,kit.ROCK_R/kit.ROCK_MESH_R)
o.oGraphYOffset=kit.ROCK_R
dv.dir=kit.grav_of(o)
elseif kind>=kit.KIND_FX then
local cO=o.header~=nil and o.header.gfx or nil
if cO~=nil then cO.skipInViewCheck=true end
end
kit.live[o]=dv
end
function kit.rock_frame(o,G)
if G.age>kit.ROCK_LIFE then return false end
if OF.util.on_planet()and OF.util.asks(OF.gravplanet,"roll_step")then
return kit.rock_planet_frame(o,G)
end
if G.dir~=nil and G.dir~=0 and OF.util.asks(OF.gravaxes,"valid")and OF.gravaxes.valid(G.dir)then
return kit.rock_axis_frame(o,G,G.dir)
end
local cW=kit.ROCK_R
local dx,dz=sins(G.yaw)*G.speed,coss(G.yaw)*G.speed
local wall=G.speed>0.5 and bh(G.x,G.y+cW,G.z,
dx+sins(G.yaw)*cW,0,dz+coss(G.yaw)*cW)or nil
if wall~=nil and math.abs(wall.ny or 0)<0.7 then
G.bounces=G.bounces+1
if G.bounces>kit.ROCK_BOUNCES then return false end
local nx,nz=wall.nx or 0,wall.nz or 0
local nl=math.sqrt(nx*nx+nz*nz)
if nl>0.001 then
nx,nz=nx/nl,nz/nl
local vx,vz=sins(G.yaw),coss(G.yaw)
local d=vx*nx+vz*nz
G.yaw=aD(vx-2*d*nx,vz-2*d*nz,G.yaw)
else
G.yaw=aj(G.yaw+0x8000)
end
G.speed=G.speed*0.8
O(o,SOUND_GENERAL_BIG_POUND or SOUND_ACTION_BONK)
dx,dz=sins(G.yaw)*G.speed,coss(G.yaw)*G.speed
end
local ce,cf=G.x+dx,G.z+dz
local height,floor=kit.floor_at(ce,G.y+kit.ROCK_STEP,cf)
if height==nil then
G.vy=G.vy-kit.ROCK_GRAVITY
G.x,G.y,G.z=ce,G.y+G.vy,cf
if G.y<kit.floor_limit()+500
or G.age>60 and G.vy<-60 then
return false
end
else
if kit.hostile(floor.type or 0)and height>=G.y-20 then return false end
if kit.wet(ce,height,cf)and G.y<(find_water_level(ce,cf)or-11000)then
return false
end
if height>G.y+2 then
G.y,G.vy=height,0
else
G.vy=G.vy-kit.ROCK_GRAVITY
G.y=G.y+G.vy
if G.y<=height then
if G.vy<-30 then O(o,SOUND_GENERAL_BIG_POUND or SOUND_ACTION_TERRAIN_LANDING)end
G.y,G.vy=height,0
end
end
G.x,G.z=ce,cf
if G.vy==0 and floor.normal~=nil then
local cz=(floor.normal.x or 0)*sins(G.yaw)+(floor.normal.z or 0)*coss(G.yaw)
G.speed=math.max(8,math.min(kit.ROCK_TOP,G.speed+cz*kit.ROCK_DOWNHILL*10))
end
end
local aJ,aK=ae(o)
local cX,cY,cZ=G.x,G.y+cW,G.z
if not G.hitMe and aJ~=nil and aJ~=mine()then
local m=gMarioStates[0]
local bO=cW+kit.ROCK_PAD
if m~=nil and m.pos~=nil and ab(m,cX,cY,cZ)<bO*bO then
G.hitMe=true
if kit.carries(aJ,kit.ROCK)and kit.hit_me(aK,G.x,G.z,
kit.ROCK_PUSH,kit.ROCK_LIFT,kit.ROCK_WEDGES)then
sound(SOUND_ACTION_HIT_2 or SOUND_ACTION_HIT)
end
end
end
if aK~=nil and not J(aK)then
if kit.strike_near(cX,cY,cZ,cW,"ATTACK_FAST_ATTACK",G.seen)>0 then
O(o,SOUND_ACTION_HIT_3 or SOUND_ACTION_HIT)
end
if not G.seen.bowser and kit.hit_bowser(cX,cY,cZ,kit.BOWSER_SHARE[kit.KIND_ROCK])then
G.seen.bowser=true
end
end
o.oPosX,o.oPosY,o.oPosZ=G.x,G.y,G.z
o.oMoveAngleYaw,o.oFaceAngleYaw=G.yaw,G.yaw
o.oFaceAnglePitch=aj((o.oFaceAnglePitch or 0)+G.speed*0x8000/(math.pi*cW))
return true
end
function kit.rock_planet_frame(o,aF)
local dq=kit.ROCK_R
local dw,dA,dB=OF.gravplanet.roll_step(aF,kit.ROCK_GRAVITY)
local c_,c0,c1=aF.x+dw*dq,aF.y+dA*dq,aF.z+dB*dq
local aL,aM=ae(o)
if not aF.hitMe and aL~=nil and aL~=mine()then
local m=gMarioStates[0]
local bP=dq+kit.ROCK_PAD
if m~=nil and m.pos~=nil and ab(m,c_,c0,c1)<bP*bP then
aF.hitMe=true
if kit.carries(aL,kit.ROCK)and kit.hit_me(aM,aF.x,aF.z,
kit.ROCK_PUSH,kit.ROCK_LIFT,kit.ROCK_WEDGES)then
sound(SOUND_ACTION_HIT_2 or SOUND_ACTION_HIT)
end
end
end
if aM~=nil and not J(aM)then
if kit.strike_near(c_,c0,c1,dq,"ATTACK_FAST_ATTACK",aF.seen)>0 then
O(o,SOUND_ACTION_HIT_3 or SOUND_ACTION_HIT)
end
end
o.oGraphYOffset=0
o.oPosX,o.oPosY,o.oPosZ=c_,c0,c1
aF.roll=aj((aF.roll or 0)+aF.speed*0x8000/(math.pi*dq))
local GP,M=OF.gravplanet,OF.gravaxes
local w,qx,qy,qz=GP.chart(dw,dA,dB)
local d8,d9,ea,eb,by,ec,ex,ey,ez=M.quat_axes(w,qx,qy,qz)
local p,y,r=M.world_euler({d8,d9,ea},{eb,by,ec},{ex,ey,ez},aF.roll,aF.yaw,0)
o.oFaceAnglePitch,o.oMoveAngleYaw,o.oFaceAngleYaw,o.oFaceAngleRoll=p,y,y,r
return true
end
kit.GRAV_FIELD="oHealth"
kit.ROCK_FLOOR_REACH=4000
kit.ROCK_EDGE=32000
function kit.grav_of(o)
local v=math.floor(tonumber(o~=nil and o[kit.GRAV_FIELD])or 0)-1
local M=OF.gravaxes
if M==nil or not M.valid(v)then return 0 end
return v
end
function kit.rock_axis_frame(o,N,dir)
local M,cg=OF.gravaxes,OF.gravplayer
if cg==nil or type(cg.ground_under)~="function"then return false end
local c2=kit.ROCK_R
local function cA(x,y,z,dx,dy,dz)
local wx,wy,wz=M.to_world(dir,x,y,z)
local ed,vy,ee=M.to_world(dir,dx,dy,dz)
local aV=bh(wx,wy,wz,ed,vy,ee)
if aV==nil then return nil end
aV.nx,aV.ny,aV.nz=M.to_local(dir,aV.nx or 0,aV.ny or 0,aV.nz or 0)
return aV
end
local lx,ly,lz=M.to_local(dir,N.x,N.y,N.z)
local dx,dz=sins(N.yaw)*N.speed,coss(N.yaw)*N.speed
local wall=N.speed>0.5 and cA(lx,ly+c2,lz,
dx+sins(N.yaw)*c2,0,dz+coss(N.yaw)*c2)or nil
if wall~=nil and math.abs(wall.ny or 0)<0.7 then
N.bounces=N.bounces+1
if N.bounces>kit.ROCK_BOUNCES then return false end
local b_,b0=wall.nx or 0,wall.nz or 0
local c3=math.sqrt(b_*b_+b0*b0)
if c3>0.001 then
b_,b0=b_/c3,b0/c3
local dC,dD=sins(N.yaw),coss(N.yaw)
local d=dC*b_+dD*b0
N.yaw=aD(dC-2*d*b_,dD-2*d*b0,N.yaw)
else
N.yaw=aj(N.yaw+0x8000)
end
N.speed=N.speed*0.8
O(o,SOUND_GENERAL_BIG_POUND or SOUND_ACTION_BONK)
dx,dz=sins(N.yaw)*N.speed,coss(N.yaw)*N.speed
end
local c4,c5=lx+dx,lz+dz
local ef,eg,eh=M.to_world(dir,c4,ly+kit.ROCK_STEP,c5)
local ei,_,_,floor,height,dE,_,dF=cg.ground_under(dir,ef,eg,eh,0,kit.ROCK_FLOOR_REACH)
if ei==nil then
N.vy=N.vy-kit.ROCK_GRAVITY
lx,ly,lz=c4,ly+N.vy,c5
if N.age>60 and N.vy<-60 then return false end
else
if kit.hostile(floor.type or 0)and height>=ly-20 then return false end
if height>ly+2 then
ly,N.vy=height,0
else
N.vy=N.vy-kit.ROCK_GRAVITY
ly=ly+N.vy
if ly<=height then
if N.vy<-30 then O(o,SOUND_GENERAL_BIG_POUND or SOUND_ACTION_TERRAIN_LANDING)end
ly,N.vy=height,0
end
end
lx,lz=c4,c5
if N.vy==0 then
local cB=(dE or 0)*sins(N.yaw)+(dF or 0)*coss(N.yaw)
N.speed=math.max(8,math.min(kit.ROCK_TOP,N.speed+cB*kit.ROCK_DOWNHILL*10))
end
end
N.x,N.y,N.z=M.to_world(dir,lx,ly,lz)
local edge=kit.ROCK_EDGE
if math.abs(N.x)>edge or math.abs(N.y)>edge or math.abs(N.z)>edge then return false end
local cC,cD,cE=M.to_world(dir,lx,ly+c2,lz)
local aN,aO=ae(o)
if not N.hitMe and aN~=nil and aN~=mine()then
local m=gMarioStates[0]
local bQ=c2+kit.ROCK_PAD
if m~=nil and m.pos~=nil and ab(m,cC,cD,cE)<bQ*bQ then
N.hitMe=true
if kit.carries(aN,kit.ROCK)and kit.hit_me(aO,N.x,N.z,
kit.ROCK_PUSH,kit.ROCK_LIFT,kit.ROCK_WEDGES)then
sound(SOUND_ACTION_HIT_2 or SOUND_ACTION_HIT)
end
end
end
if aO~=nil and not J(aO)then
if kit.strike_near(cC,cD,cE,c2,"ATTACK_FAST_ATTACK",N.seen)>0 then
O(o,SOUND_ACTION_HIT_3 or SOUND_ACTION_HIT)
end
if not N.seen.bowser and kit.hit_bowser(cC,cD,cE,kit.BOWSER_SHARE[kit.KIND_ROCK])then
N.seen.bowser=true
end
end
o.oGraphYOffset=0
o.oPosX,o.oPosY,o.oPosZ=cC,cD,cE
N.roll=aj((N.roll or 0)+N.speed*0x8000/(math.pi*c2))
local A=M.AXES[dir]
local p,y,r=M.world_euler(A[1],A[2],A[3],N.roll,N.yaw,0)
o.oFaceAnglePitch,o.oMoveAngleYaw,o.oFaceAngleYaw,o.oFaceAngleRoll=p,y,y,r
return true
end
function kit.roll_rock(m)
if m==nil or m.pos==nil then return false end
if not kit.throw_footing(m)then return false end
if not OF.util.asks(OF.throws,"start")then return kit.throw_rock(m)end
if kit.alive(kit.KIND_ROCK)>=kit.ROCK_MOST then return false,"Your rocks are still rolling."end
if kit.clock-kit.rockAt<kit.ROCK_REST then return false end
return OF.throws.start(m,"rock",nil,function()
return kit.throw_rock(m)
end)
end
kit.rockAt=-9999
kit.clock=0
function kit.throw_rock(m)
if m==nil or m.pos==nil then return false end
if kit.alive(kit.KIND_ROCK)>=kit.ROCK_MOST then return false,"Your rocks are still rolling."end
if kit.clock-kit.rockAt<kit.ROCK_REST then return false end
local yaw=m.faceAngle.y or 0
local aW=kit.ROCK_AHEAD
local bw=OF.util.on_planet()
local cF=m.playerIndex or 0
local bi=0
local ch=OF.gravplayer
if not bw and ch~=nil and type(ch.frame_of)=="function"then bi=ch.frame_of(cF)end
local aa=nil
if not bw then
local ej,ek,el=OF.util.lean_vec(cF,0,kit.ROCK_R,0)
local rx,ry,rz=OF.util.lean_vec(cF,sins(yaw)*(aW+kit.ROCK_R),0,coss(yaw)*(aW+kit.ROCK_R))
aa=bh(m.pos.x+ej,m.pos.y+ek,m.pos.z+el,rx,ry,rz)
if aa~=nil and bi~=0 then
local _,eo=OF.gravaxes.to_local(bi,aa.nx or 0,aa.ny or 0,aa.nz or 0)
aa.ny=eo
end
end
if aa~=nil and math.abs(aa.ny or 0)<0.7 then
return false,"No room to roll it."
end
local x,y,z=OF.util.lean_point(cF,
m.pos.x+sins(yaw)*aW,m.pos.y,m.pos.z+coss(yaw)*aW)
local o=kit.spawn(kit.KIND_ROCK,kit.ROCK_MODEL,x,y,z,yaw,
kit.ROCK_SPEED+math.max(0,(m.forwardVel or 0)*0.5),0,bi)
if o==nil then return false,"This level has no space left for it."end
kit.rockAt=kit.clock
sound(SOUND_ACTION_THROW)
return true
end
function kit.mark_for(kind)
local S=OF.shooter
local off=kit.MARK_OF[kind or 0]
if type(S)~="table"or type(S.NADE_MARK)~="number"or off==nil then return nil end
return S.NADE_MARK+off
end
function kit.kind_of_mark(mark)
if type(mark)~="number"then return nil end
for kind in pairs(kit.MARK_OF)do
if kit.mark_for(kind)==mark then return kind end
end
return nil
end
function kit.lob_state(kind)
return{kind=kind,lobbed=true,age=0,seen={},x=0,y=0,z=0}
end
kit.charging=nil
function kit.charge_full()
local full=OF.util.asks(OF.shooter,"lob")and tonumber(OF.shooter.CHARGE_FULL)or nil
return(full~=nil and full>0)and full or 30
end
function kit.charge_share()
local c=kit.charging
if c==nil or kit.clock-c.last>1 then return nil end
return OF.util.clamp((kit.clock-c.at)/kit.charge_full(),0,1)
end
function kit.aiming(m)
return m~=nil and m.controller~=nil
and OF.util.has_flag(m.controller.buttonDown or 0,L_TRIG or 0x0020)
end
kit.lobAt=kit.lobAt or{}
function kit.may_lob(m,kind)
if m==nil or m.pos==nil then return false end
if not OF.util.asks(OF.shooter,"lob")then return false,"The grenade is not loaded."end
local bR=kind==kit.KIND_SHOVE
if kit.alive(kind)>=(bR and kit.SHOVE_MOST or kit.FRAG_MOST)then
return false,"They have not gone off yet."
end
if kit.clock-(kit.lobAt[kind]or-9999)<(bR and kit.SHOVE_REST or kit.FRAG_REST)then
return false
end
if OF.util.asks(OF.shooter,"dying")and OF.shooter.dying(m)then return false end
return true
end
function kit.lob(m,kind,share,cG,at)
local ok,why=kit.may_lob(m,kind)
if not ok then return false,why end
kit.hand_marks()
local model=_G[kind==kit.KIND_SHOVE and kit.SHOVE_MODEL or kit.FRAG_MODEL]
local mark=kit.mark_for(kind)
if type(model)~="number"or mark==nil then return false end
local function spawn(bhv,e,x,y,z,fn)
if not OF.util.asks(OF.slots,"spawn_lobby")then return nil end
if type(at)=="table"and at.x~=nil then x,y,z=at.x,at.y,at.z end
return OF.slots.spawn_lobby(bhv,e,x,y,z,fn)
end
local from=(type(at)=="table"and at.x~=nil)and at or nil
local o=OF.shooter.lob(m,cG==true,share,{model=model,mark=mark,spawn=spawn,from=from})
if o==nil then return false,"This level has no space left for it."end
kit.live[o]=kit.live[o]or kit.lob_state(kind)
kit.lobAt[kind]=kit.clock
sound(SOUND_ACTION_THROW)
return true
end
function kit.throw_footing(m)
if m==nil then return false end
return not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
end
function kit.lob_step(m,kind,c6)
local c=kit.charging
if c~=nil and(c.kind~=kind or kit.clock-c.last>1)then
kit.charging,c=nil,nil
end
if c==nil then
if not c6 then return false end
if not kit.throw_footing(m)then return false end
local ok,why=kit.may_lob(m,kind)
if not ok then return false,why end
kit.charging={kind=kind,at=kit.clock,last=kit.clock}
if OF.util.asks(OF.throws,"start")then
OF.throws.start(m,"nade_pin",kit.prop_of(kind),nil,function()
local now=kit.charging
return now~=nil and now.kind==kind and kit.clock-now.last<=1
end)
end
return true
end
c.last=kit.clock
if kit.b_held(m)then return false end
local share=kit.charge_share()
kit.charging=nil
local bj=kit.aiming(m)
if not OF.util.asks(OF.throws,"start")then return kit.lob(m,kind,share,bj)end
local ok,why=kit.may_lob(m,kind)
if not ok then return false,why end
local long=bj or(share or 1)>=OF.throws.LOB_BELOW
return OF.throws.start(m,long and"nade_far"or"nade_lob",kit.prop_of(kind),function(at)
return kit.lob(m,kind,share,bj,at)
end)
end
function kit.nut_reach(share)
local lo=OF.util.asks(OF.gadgets,"throw_nut")and tonumber(OF.gadgets.NUT_AHEAD)or 300
local hi=tonumber(OF.shooter~=nil and OF.shooter.FLASH_FAR)or 2600
return lo+(hi-lo)*OF.util.clamp(tonumber(share)or 0,0,1)
end
function kit.may_nut(m)
if m==nil or m.pos==nil or not OF.util.asks(OF.gadgets,"throw_nut")then return false end
if OF.util.asks(OF.shooter,"dying")and OF.shooter.dying(m)then return false end
if OF.gadgets.clock-OF.gadgets.nutAt<OF.gadgets.nut_cooldown()then return false,"Too soon."end
return true
end
function kit.nut_step(m,c7)
local c=kit.charging
if c~=nil and(c.kind~=kit.NUT or kit.clock-c.last>1)then
kit.charging,c=nil,nil
end
if c==nil then
if not c7 then return false end
local ok,why=kit.may_nut(m)
if not ok then return false,why end
if not kit.throw_footing(m)then
if OF.util.asks(OF.throws,"face_view")then OF.throws.face_view(m)end
return OF.gadgets.throw_nut(m,nil,false)==true
end
kit.charging={kind=kit.NUT,at=kit.clock,last=kit.clock}
if OF.util.asks(OF.throws,"start")then
OF.throws.start(m,"nade_pin","flash",nil,function()
local now=kit.charging
return now~=nil and now.kind==kit.NUT and kit.clock-now.last<=1
end)
end
return true
end
c.last=kit.clock
if kit.b_held(m)then return false end
local share=kit.charge_share()
kit.charging=nil
local bk=kit.aiming(m)==true
local cH=bk and kit.nut_reach(1)or kit.nut_reach(share)
local function ci()return OF.gadgets.throw_nut(m,cH,bk)==true end
if not OF.util.asks(OF.throws,"start")then
if OF.util.asks(OF.throws,"face_view")then OF.throws.face_view(m)end
return ci()
end
local ok,why=kit.may_nut(m)
if not ok then return false,why end
local long=bk or(share or 1)>=OF.throws.LOB_BELOW
return OF.throws.start(m,long and"nade_far"or"nade_lob","flash",ci)
end
function kit.prop_of(kind)
return kind==kit.KIND_SHOVE and"shove"or"frag"
end
function kit.lob_lands(T,mark)
if T==nil then return false end
local kind=kit.kind_of_mark(mark)
if kind==nil then return false end
local st=kit.live[T]
if st==nil or not st.lobbed then
st=kit.lob_state(kind)
kit.live[T]=st
end
st.age=st.age+1
if st.done then
T.oAction=kit.LOB_SPENT
T.oIntangibleTimer=-1
if not st.removed and st.age-(st.doneAge or st.age)>=kit.LINGER then
st.removed=true
kit.remove(T)
end
return true
end
local bx=T.oAction
if bx~=(BOBOMB_ACT_EXPLODE or 3)and bx~=kit.LOB_SPENT
and st.age<=kit.LOB_LIFE then
return false
end
st.x,st.y,st.z=T.oPosX or 0,T.oPosY or 0,T.oPosZ or 0
T.oAction=kit.LOB_SPENT
T.oIntangibleTimer=-1
T.oForwardVel,T.oVelY=0,0
kit.hide(T)
st.done,st.doneAge=true,st.age
if kind==kit.KIND_SHOVE then kit.burst(T,st)else kit.blast(T,st)end
return true
end
function kit.hand_marks()
local S=OF.shooter
if type(S)~="table"or type(S.landers)~="table"then return false end
for kind in pairs(kit.MARK_OF)do
local mark=kit.mark_for(kind)
if mark~=nil then S.landers[mark]=kit.lob_lands end
end
return true
end
kit.hand_marks()
function kit.burst(o,cj)
local bf,aP=ae(o)
local x,y,z=cj.x,cj.y,cj.z
kit.ring(x,y,z)
kit.deafen(cj,x,y,z)
O(o,SOUND_GENERAL_EXPLOSION6 or SOUND_GENERAL2_BOBOMB_EXPLOSION)
if aP==nil or J(aP)then return false end
local m=gMarioStates[0]
local bl=kit.SHOVE_RADIUS
if m~=nil and m.pos~=nil and ab(m,x,y+40,z)<bl*bl then
if bf==mine()then
if not J(0)then kit.fly(m,x,z,kit.SHOVE_PUSH,kit.SHOVE_LIFT,0)end
elseif kit.carries(bf,kit.SHOVE)then
kit.hit_me(aP,x,z,kit.SHOVE_PUSH,kit.SHOVE_LIFT,0)
end
end
kit.strike_near(x,y+40,z,bl,"ATTACK_KICK_OR_TRIP",cj.seen)
kit.hit_bowser(x,y+40,z,kit.BOWSER_SHARE[kit.KIND_SHOVE])
return true
end
function kit.frag_wedges(ck,aX)
aX=aX or kit.FRAG_RADIUS
local hp=nil
if OF.util.asks(OF.arms,"grenade_damage")then hp=OF.arms.grenade_damage(ck,aX)end
if type(hp)~="number"then
hp=130+(15-130)*OF.util.clamp((ck or 0)/math.max(1,aX),0,1)
end
return math.max(1,math.min(8,math.floor(hp*8/100+0.5)))
end
function kit.deafen(c8,x,y,z)
if c8==nil or c8.rang then return false end
c8.rang=true
local m=gMarioStates[0]
if m==nil or m.pos==nil or not OF.util.asks(OF.gadgets,"ring_ears")then return false end
local bS=(OF.shooter~=nil and tonumber(OF.shooter.DEAF_RADIUS))or 900
local dx,dy,dz=x-m.pos.x,y-m.pos.y,z-m.pos.z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d>=bS then return false end
return OF.gadgets.ring_ears(1-d/bS)==true
end
function kit.blast(o,cl)
local aQ,aR=ae(o)
local x,y,z=cl.x,cl.y,cl.z
kit.boom(x,y,z)
kit.deafen(cl,x,y,z)
O(o,SOUND_GENERAL2_BOBOMB_EXPLOSION or SOUND_GENERAL_EXPLOSION6)
if aR==nil or J(aR)then return false end
if aQ==mine()and OF.util.asks(OF.terrain,"on_impact")then
pcall(OF.terrain.on_impact,x,y,z,{kind="splash",r=kit.TERRAIN_BLAST,power=1.2})
end
local m=gMarioStates[0]
local aY=kit.FRAG_RADIUS
if m~=nil and m.pos~=nil and(aQ==mine()or kit.carries(aQ,kit.FRAG))then
local bT=ab(m,x,y+40,z)
if bT<aY*aY then
kit.hit_me(aR,x,z,kit.FRAG_PUSH,kit.FRAG_LIFT,
kit.frag_wedges(math.sqrt(bT),aY))
end
end
kit.strike_near(x,y+40,z,aY,"ATTACK_FAST_ATTACK",cl.seen)
kit.hit_bowser(x,y+40,z,kit.BOWSER_SHARE[kit.KIND_FRAG])
return true
end
function kit.ring(x,y,z)
kit.spawn_fx(kit.KIND_RING,"E_MODEL_SMOKE",x,y+40,z)
if type(id_bhvHorStarParticleSpawner)=="number"and OF.util.asks(OF.slots,"spawn_non_sync")then
OF.slots.spawn_non_sync(id_bhvHorStarParticleSpawner,E_MODEL_NONE or 0,x,y+40,z,nil)
end
end
kit.BOOM_FRAMES=9
function kit.boom(x,y,z)
local o=kit.spawn_fx(kit.KIND_BOOM,"E_MODEL_EXPLOSION",x,y,z)
if o==nil then return nil end
OF.util.optional("obj_set_billboard",nil,o)
o.oGraphYOffset=100
o.oAnimState=0
o.oOpacity=255
return o
end
function kit.hide(o)
local bK=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if bK~=nil and GRAPH_RENDER_INVISIBLE~=nil then
bK.flags=OF.util.add_flag(tonumber(bK.flags)or 0,GRAPH_RENDER_INVISIBLE)
return true
end
return false
end
kit.FX_EXTRA=kit.FX_EXTRA or{}
function kit.fx_frame(o,av)
local bU=kit.FX_EXTRA[av.kind]
if bU~=nil then return bU(o,av)end
if av.kind==kit.KIND_BOOM then
if av.age>=kit.BOOM_FRAMES then
if type(id_bhvBobombBullyDeathSmoke)=="number"and OF.util.asks(OF.slots,"spawn_non_sync")then
OF.slots.spawn_non_sync(id_bhvBobombBullyDeathSmoke,E_MODEL_SMOKE or 0,av.x,av.y,av.z,nil)
end
return false
end
o.oAnimState=av.age
scale(o,1+av.age/kit.BOOM_FRAMES)
o.oOpacity=math.max(0,255-av.age*14)
return true
elseif av.kind==kit.KIND_RING then
if av.age>14 then return false end
scale(o,2+av.age*1.2)
o.oOpacity=math.max(0,255-av.age*18)
return true
elseif av.kind==kit.KIND_JET or av.kind==kit.KIND_PACK then
av.idle=(av.idle or 0)+1
return av.idle<=2
end
return false
end
local function aC(o)
ak(o)
local kind=o.oBehParams2ndByte or 0
if kind==0 then return end
local aA=kit.live[o]
if aA==nil then
al(o)
aA=kit.live[o]
if aA==nil then return end
end
aA.age=aA.age+1
if aA.done then
if not aA.removed and aA.age-(aA.doneAge or aA.age)>=kit.LINGER then
aA.removed=true
kit.remove(o)
end
return
end
local aZ
if kind==kit.KIND_ROCK then
aZ=kit.rock_frame(o,aA)
if not aZ then OF.util.optional("spawn_mist_particles",nil)end
else
aZ=kit.fx_frame(o,aA)
end
if not aZ then
if kind<kit.KIND_FX then
kit.hide(o)
aA.done,aA.doneAge=true,aA.age
return
end
kit.remove(o)
end
end
kit.obj_loop=aC
if type(hook_behavior)=="function"and kit.BEHAVIOUR==nil then
kit.BEHAVIOUR=hook_behavior(nil,OBJ_LIST_DEFAULT,false,al,aC,"of kit")
kit.FX=hook_behavior(nil,OBJ_LIST_UNIMPORTANT or OBJ_LIST_DEFAULT,false,
al,aC,"of kit fx")
end
function kit.spawn(kind,bz,x,y,z,yaw,speed,climb,c9)
local bhv,model=kit.BEHAVIOUR,_G[bz]
if type(bhv)~="number"or type(model)~="number"then return nil end
if not OF.util.asks(OF.slots,"spawn_lobby")then return nil end
local me=mine()
local o=OF.slots.spawn_lobby(bhv,model,x,y,z,function(o)
o.oIntangibleTimer=-1
o[kit.GRAV_FIELD]=(c9 or 0)+1
o.oMoveAngleYaw=yaw
o.oFaceAngleYaw=yaw
o.oBehParams=me+1
o.oBehParams2ndByte=kind
o.oForwardVel=speed or 0
o.oVelY=climb or 0
end)
if o~=nil then al(o)end
return o
end
kit.models=kit.models or{}
function kit.model_id(name)
if name==nil then return nil end
local game=_G[name]
if type(game)=="number"then return game end
local bV=kit.models[name]
if bV~=nil then return bV or nil end
local id=nil
if OF.util.optional("mod_file_exists",false,"actors/"..name..".bin")then
id=OF.util.optional("smlua_model_util_get_id",nil,name)
if type(id)~="number"or id==E_MODEL_ERROR_MODEL then id=nil end
end
kit.models[name]=id or false
return id
end
function kit.spawn_fx(kind,bA,x,y,z)
local bhv,model=kit.FX,kit.model_id(bA)
if type(bhv)~="number"or type(model)~="number"then return nil end
if not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
local o=OF.slots.spawn_non_sync(bhv,model,x,y,z,function(o)
o.oIntangibleTimer=-1
o.oBehParams2ndByte=kind
end)
if o~=nil then al(o)end
return o
end
function kit.fx_kept(o,kind)
if o==nil or o.activeFlags==0 then return false end
local da=kit.live[o]
if da==nil or da.done then return false end
return kind==nil or da.kind==kind
end
function kit.draw_at(m,yaw)
local o=m~=nil and m.marioObj or nil
local a1=o~=nil and o.header~=nil and o.header.gfx or nil
if a1==nil or a1.pos==nil then return false end
a1.pos.x,a1.pos.y,a1.pos.z=m.pos.x,m.pos.y,m.pos.z
if yaw~=nil and a1.angle~=nil then a1.angle.y=yaw end
return true
end
function kit.alive(kind)
local me=mine()
local n=0
for o,dG in pairs(kit.live)do
if dG.kind==kind and not dG.done and ae(o)==me
and o.activeFlags~=0 then
n=n+1
end
end
return n
end
function kit.one_alive(kind)return kit.alive(kind)>0 end
function kit.owns(o)
if o==nil or OF.util.binding("obj_has_behavior_id")==nil then return false end
for _,bhv in ipairs({kit.BEHAVIOUR,kit.FX})do
if type(bhv)=="number"and obj_has_behavior_id(o,bhv)~=0 then return true end
end
if type(id_bhvBobomb)=="number"and obj_has_behavior_id(o,id_bhvBobomb)~=0
and OF.util.asks(OF.shooter,"lobbed")then
return kit.kind_of_mark(OF.shooter.lobbed(o))~=nil
end
return false
end
kit.ACT_DRILL_IN=at_load("allocate_mario_action",bits(ACT_GROUP_STATIONARY or 0,
ACT_FLAG_STATIONARY or 0x200,ACT_FLAG_INVULNERABLE or 0x20000))
kit.ACT_DRILL_UNDER=at_load("allocate_mario_action",bits(ACT_GROUP_MOVING or 0x40,
ACT_FLAG_MOVING or 0x400,ACT_FLAG_INTANGIBLE or 0x1000,ACT_FLAG_INVULNERABLE or 0x20000))
kit.ACT_DRILL_UP=at_load("allocate_mario_action",bits(ACT_GROUP_AIRBORNE or 0x80,
ACT_FLAG_AIR or 0x800,ACT_FLAG_ATTACKING or 0x800000))
kit.ACT_HOVER=at_load("allocate_mario_action",bits(ACT_GROUP_AIRBORNE or 0x80,
ACT_FLAG_AIR or 0x800,ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION or 0x1000000))
local function ag(aG)
return aG~=nil and(aG==kit.ACT_DRILL_IN or aG==kit.ACT_DRILL_UNDER
or aG==kit.ACT_DRILL_UP)
end
kit.is_drill=ag
local function hide(m)
local bL=m.marioObj~=nil and m.marioObj.header~=nil and m.marioObj.header.gfx~=nil
and m.marioObj.header.gfx.node or nil
if bL~=nil and GRAPH_RENDER_INVISIBLE~=nil then
bL.flags=OF.util.add_flag(tonumber(bL.flags)or 0,GRAPH_RENDER_INVISIBLE)
end
end
local function a2(m)
return m.marioObj~=nil and m.marioObj.header~=nil and m.marioObj.header.gfx or nil
end
function kit.still_mine(tool)
return kit.carries(mine(),tool)
end
function kit.start_drill(m)
if m==nil or m.pos==nil or kit.ACT_DRILL_IN==nil then return false end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)then return false,"The drill needs the ground."end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)then return false,"Not under water."end
local ok,why=kit.diggable(m.pos.x,m.pos.y+50,m.pos.z)
if ok==nil then return false,why end
set_mario_action(m,kit.ACT_DRILL_IN,0)
return true
end
function kit.act_drill_in(m)
m.forwardVel=0
if m.vel~=nil then m.vel.x,m.vel.y,m.vel.z=0,0,0 end
m.actionTimer=(m.actionTimer or 0)+1
OF.util.optional("set_character_animation",nil,m,CHAR_ANIM_TWIRL or CHAR_ANIM_START_TWIRL or 0)
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_DIRT or PARTICLE_DUST)
local bB=a2(m)
if bB~=nil and bB.angle~=nil and bB.pos~=nil then
local k=math.min(1,m.actionTimer/kit.DRILL_SPIN)
bB.angle.y=aj(m.faceAngle.y+m.actionTimer*kit.DRILL_SPIN_RATE)
bB.pos.y=m.pos.y-kit.DRILL_SINK*k*k
end
if m.playerIndex~=0 then return false end
if m.actionTimer>=kit.DRILL_SPIN then
set_mario_action(m,kit.ACT_DRILL_UNDER,0)
end
return false
end
function kit.act_drill_under(m)
hide(m)
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_DIRT or PARTICLE_DUST)
if m.playerIndex~=0 then return false end
m.actionTimer=(m.actionTimer or 0)+1
if bq(m)or m.actionTimer>kit.DRILL_MOST or not kit.still_mine(kit.DRILL)then
return kit.pop_up(m)
end
if m.vel~=nil then m.vel.x,m.vel.y,m.vel.z=0,0,0 end
local cP=m.intendedMag or 0
if cP<4 then
m.forwardVel=0
return false
end
m.faceAngle.y=aB(m.faceAngle.y,m.intendedYaw or m.faceAngle.y,kit.DRILL_TURN)
local speed=kit.DRILL_SPEED*math.min(1,cP/32)
local dx,dz=sins(m.faceAngle.y)*speed,coss(m.faceAngle.y)*speed
local dH,dI=m.pos.x+dx,m.pos.z+dz
local height=kit.diggable(dH,m.pos.y+kit.DRILL_CLIMB,dI)
if height==nil or height>m.pos.y+kit.DRILL_CLIMB or height<m.pos.y-kit.DRILL_DROP then
m.forwardVel=0
return false
end
local wall=bh(m.pos.x,m.pos.y+60,m.pos.z,dx*2,0,dz*2)
if wall~=nil and math.abs(wall.ny or 0)<0.7 then
m.forwardVel=0
return false
end
m.pos.x,m.pos.y,m.pos.z=dH,height,dI
m.forwardVel=speed
return false
end
function kit.pop_up(m)
if m==nil or kit.ACT_DRILL_UP==nil then return false end
set_mario_action(m,kit.ACT_DRILL_UP,0)
m.vel.y=kit.DRILL_UP
m.forwardVel=0
return true
end
kit.DRILL_CLIP="of_kit_drill_up"
function kit.act_drill_up(m)
m.actionTimer=(m.actionTimer or 0)+1
local worn=OF.anim~=nil and type(OF.anim.wear)=="function"
and OF.anim.wear(m,kit.DRILL_CLIP,m.actionTimer-1)==true
if not worn then
OF.util.optional("set_character_animation",nil,m,CHAR_ANIM_TWIRL or CHAR_ANIM_START_TWIRL or 0)
end
local cm=a2(m)
if cm~=nil and cm.angle~=nil then
cm.angle.y=aj(m.faceAngle.y+m.actionTimer*kit.DRILL_SPIN_RATE)
end
if m.actionTimer<=3 then
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_DIRT or PARTICLE_DUST)
end
if m.playerIndex~=0 then
OF.util.optional("perform_air_step",nil,m,0)
return false
end
m.peakHeight=m.pos.y
local step=OF.util.optional("perform_air_step",nil,m,0)
if step==AIR_STEP_LANDED and m.actionTimer>2 then
set_mario_action(m,ACT_FREEFALL_LAND or ACT_IDLE,0)
elseif m.vel.y<0 and m.actionTimer>kit.DRILL_HIT_FRAMES then
set_mario_action(m,ACT_FREEFALL,0)
end
return false
end
kit.fuel=kit.FUEL
function kit.can_hover(m)
if m==nil or kit.ACT_HOVER==nil then return false end
if kit.fuel<kit.FUEL_START then return false end
local am=m.action or 0
if not OF.util.has_flag(am,ACT_FLAG_AIR)then return false end
if am==kit.ACT_HOVER or ag(am)then return false end
if OF.util.has_flag(am,ACT_FLAG_SWIMMING_OR_FLYING)
or OF.util.has_flag(am,ACT_FLAG_INVULNERABLE)
or OF.util.has_flag(am,ACT_FLAG_ON_POLE)
or OF.util.has_flag(am,ACT_FLAG_HANGING)then
return false
end
if m.heldObj~=nil or m.riddenObj~=nil then return false end
return true
end
function kit.act_hover(m)
m.actionTimer=(m.actionTimer or 0)+1
OF.util.optional("set_character_animation",nil,m,CHAR_ANIM_GENERAL_FALL or 0)
if m.playerIndex~=0 then
OF.util.optional("perform_air_step",nil,m,0)
return false
end
if not kit.b_held(m)or kit.fuel<=0 or not kit.still_mine(kit.HOVER)then
set_mario_action(m,ACT_FREEFALL,0)
return false
end
kit.fuel=kit.fuel-1
if m.actionTimer==1 then
m.faceAngle.x=0
if m.vel.y<0 then m.vel.y=0 end
end
if m.vel.y<kit.HOVER_FALL then m.vel.y=kit.HOVER_FALL end
m.vel.y=OF.util.optional("approach_f32",m.vel.y,m.vel.y,kit.HOVER_RISE,
kit.HOVER_PULL,kit.HOVER_PULL)or m.vel.y
local cQ=m.intendedMag or 0
if cQ>4 then
m.faceAngle.y=aB(m.faceAngle.y,m.intendedYaw or m.faceAngle.y,kit.HOVER_TURN)
end
local want=kit.HOVER_SPEED*math.min(1,cQ/32)
local cI=(m.forwardVel or 0)>kit.HOVER_SPEED and kit.HOVER_BRAKE or 1.5
m.forwardVel=OF.util.optional("approach_f32",m.forwardVel,m.forwardVel,want,1.5,cI)
or want
m.vel.x=sins(m.faceAngle.y)*m.forwardVel
m.vel.z=coss(m.faceAngle.y)*m.forwardVel
m.peakHeight=m.pos.y
local step=OF.util.optional("perform_air_step",nil,m,0)
if step==AIR_STEP_LANDED then
set_mario_action(m,ACT_FREEFALL_LAND or ACT_IDLE,0)
elseif step==AIR_STEP_HIT_WALL then
m.forwardVel=0
end
return false
end
if kit.ACT_DRILL_IN~=nil then
at_load("hook_mario_action",kit.ACT_DRILL_IN,{every_frame=kit.act_drill_in})
end
if kit.ACT_DRILL_UNDER~=nil then
at_load("hook_mario_action",kit.ACT_DRILL_UNDER,{every_frame=kit.act_drill_under})
end
if kit.ACT_DRILL_UP~=nil then
at_load("hook_mario_action",kit.ACT_DRILL_UP,{every_frame=kit.act_drill_up})
end
if kit.ACT_HOVER~=nil then
at_load("hook_mario_action",kit.ACT_HOVER,{every_frame=kit.act_hover})
end
function kit.worn_frame(m,tool,a3)
if m==nil then return false end
if tool==kit.HOVER then
if kit.b_held(m)and kit.can_hover(m)then
set_mario_action(m,kit.ACT_HOVER,0)
return true
end
return false
end
if tool==kit.SHOVE then return kit.lob_step(m,kit.KIND_SHOVE,a3)end
if tool==kit.FRAG then return kit.lob_step(m,kit.KIND_FRAG,a3)end
if tool==kit.NUT then return kit.nut_step(m,a3)end
local bW=kit.EXTRA[tool]
if bW~=nil then return bW(m,a3)end
if not a3 then return false end
if tool==kit.ROCK then return kit.roll_rock(m)end
if tool==kit.DRILL then
if ag(m.action)then return false end
return kit.start_drill(m)
end
return false
end
kit.seen={}
kit.pop={}
kit.hole={}
kit.jets={}
kit.packs={}
kit.wears={}
function kit.watch(m)
if m==nil then return end
local b1=m.playerIndex or 0
local ai=m.action
local was=kit.seen[b1]
if ai~=was then
kit.seen[b1]=ai
kit.entered(m,b1,ai,was)
end
if ai==kit.ACT_DRILL_UNDER or ai==kit.ACT_DRILL_IN then
if ai==kit.ACT_DRILL_UNDER then hide(m)end
kit.mark_hole(m,b1)
elseif ai==kit.ACT_DRILL_UP then
kit.climb_hits(m,b1)
elseif ai==kit.ACT_HOVER then
kit.jet_place(m,b1)
end
end
function kit.entered(m,b2,ao,was)
if ao==kit.ACT_DRILL_IN then
kit.play_sample(kit.SAMPLE_DRILL,m,SOUND_ACTION_SPIN,1)
kit.mark_hole(m,b2)
elseif ao==kit.ACT_DRILL_UP then
kit.play_sample(kit.SAMPLE_DRILL,m,SOUND_ACTION_SPIN,1)
local a4=kit.hole[b2]
if a4==nil then
local aH=tonumber(m.floorHeight)
if aH==nil or aH>m.pos.y then aH=m.pos.y end
a4={x=m.pos.x,y=aH,z=m.pos.z}
end
kit.pop[b2]={frames=0,seen={},me=false,x=a4.x,y=a4.y,z=a4.z}
elseif ao==kit.ACT_HOVER then
kit.play_sample(kit.SAMPLE_HOVER,m,SOUND_GENERAL_WATER_LEVEL_TRIG,0.8)
end
if was==kit.ACT_HOVER and ao~=kit.ACT_HOVER then kit.jets_off(b2)end
if ao~=kit.ACT_DRILL_UP then kit.pop[b2]=nil end
if ao~=kit.ACT_DRILL_IN and ao~=kit.ACT_DRILL_UNDER then kit.hole[b2]=nil end
end
function kit.mark_hole(m,dJ)
local aS=kit.hole[dJ]
if aS==nil then
aS={}
kit.hole[dJ]=aS
end
aS.x,aS.y,aS.z=m.pos.x,m.pos.y,m.pos.z
end
function kit.climb_hits(m,bM)
local ap=kit.pop[bM]
if ap==nil then
ap={frames=0,seen={},me=false,x=m.pos.x,y=m.pos.y,z=m.pos.z}
kit.pop[bM]=ap
end
ap.frames=ap.frames+1
if ap.frames>kit.DRILL_HIT_FRAMES then return end
local dK=gNetworkPlayers~=nil and gNetworkPlayers[bM]or nil
if dK==nil or not aT(bM)or J(bM)then return end
if not kit.carries(dK.globalIndex,kit.DRILL)then return end
local x,z=ap.x,ap.z
if bM~=0 and not ap.me then
local me=gMarioStates[0]
if me~=nil and me.pos~=nil and kit.over_hole(me,ap,m)then
ap.me=true
if kit.hit_me(bM,x,z,10,kit.DRILL_LAUNCH,kit.DRILL_WEDGES)then
sound(SOUND_ACTION_HIT_2 or SOUND_ACTION_HIT)
end
end
end
local y=math.max(ap.y,m.pos.y)
kit.strike_near(m.pos.x,y+80,m.pos.z,kit.DRILL_HIT_R,"ATTACK_FROM_BELOW",ap.seen)
if not ap.seen.bowser and kit.hit_bowser(m.pos.x,y+80,m.pos.z,kit.BOWSER_SHARE[3])then
ap.seen.bowser=true
end
end
function kit.over_hole(body,bC,bg)
local dx,dz=body.pos.x-bC.x,body.pos.z-bC.z
if dx*dx+dz*dz>=kit.DRILL_HIT_R*kit.DRILL_HIT_R then return false end
local top=math.max(bC.y,bg~=nil and bg.pos.y or bC.y)+kit.DRILL_HIT_HIGH
return body.pos.y>bC.y-kit.DRILL_HIT_BELOW and body.pos.y<top
end
kit.PACK_RISE=0.30
kit.PACK_BACK_T=28
kit.PACK_SPINE_MIN=25
kit.PACK_SPINE_MAX=220
kit.packSeen=kit.packSeen or{}
local R={x=0,y=0,z=0}
local ay={x=0,y=0,z=0}
local az={x=0,y=0,z=0}
local function a5(x,y,z)
local l=math.sqrt(x*x+y*y+z*z)
if l<0.0001 then return 0,1,0,0 end
return x/l,y/l,z/l,l
end
local function ad(db,dL,dc,dM,ep,dN)
local bX=math.sqrt(db*db+dc*dc)
local yaw=aD(db,dc,0)
local cJ=OF.util.optional("atan2s",0,bX,-dL)or 0
local sy,dO=sins(yaw),coss(yaw)
local sp,eq=-dL,bX
local dP,dQ,dR=sp*sy,eq,sp*dO
local dS,dT=dO,-sy
local dd=OF.util.optional("atan2s",0,dM*dP+ep*dQ+dN*dR,
-(dM*dS+dN*dT))or 0
return aj(yaw),aj(cJ),aj(dd)
end
kit.frame_angles=ad
kit.PACK_RISE_TORSO=0.45
kit.PACK_WIDTH_MIN=8
kit.PACK_BACK_OF={[0]=22,[1]=20,[2]=20,[3]=19,[4]=34}
kit.PACK_BACK_SPAN=19.75
kit.PACK_SIZE_OF={[2]=0.8}
kit.PACK_RISE_OF={[2]=1.0}
local U={x=0,y=0,z=0}
local X={x=0,y=0,z=0}
function kit.char_of(er)
local de=gNetworkPlayers~=nil and gNetworkPlayers[er]or nil
if de==nil then return nil end
return de.overrideModelIndex or de.modelIndex
end
function kit.back_depth(es,a6,scale)
local dU=kit.char_of(es)
local d=dU~=nil and kit.PACK_BACK_OF[dU]or nil
if d~=nil then return d*scale end
local df=a6~=nil and a6/math.max(scale,0.05)or kit.PACK_BACK_SPAN
return kit.PACK_BACK_T*math.max(0.6,math.min(1.8,df/kit.PACK_BACK_SPAN))*scale
end
kit.packSpan=kit.packSpan or{}
function kit.pack_frame(m)
local aw=a2(m)
local px,py,pz=m.pos.x,m.pos.y,m.pos.z
local yaw=m.faceAngle.y or 0
local scale=1
if aw~=nil and aw.pos~=nil and aw.angle~=nil then
px,py,pz=aw.pos.x,aw.pos.y,aw.pos.z
yaw=aw.angle.y or yaw
if aw.scale~=nil then
scale=math.max(0.05,((aw.scale.x or 1)+(aw.scale.y or 1)+(aw.scale.z or 1))/3)
end
end
local bD=m.playerIndex or 0
local now=OF.util.optional("get_global_timer",0)or 0
local ah=kit.packSeen[bD]
local bE=ah
if ah~=nil and ah.t==now then bE=ah.ref or ah end
if bE~=nil then bE.ref=nil end
kit.packSeen[bD]={x=px,y=py,z=pz,t=now,ref=bE}
ah=bE
local tx,ty,tz,ux,uy,uz,a_=nil,nil,nil,nil,nil,nil,nil
local fx,fy,fz=sins(yaw),0,coss(yaw)
local bF=OF.util.on_planet()
if bF then
local f=m.faceAngle.y or 0
fx,fy,fz=OF.util.lean_vec(bD,sins(f),0,coss(f))
end
local b3,cn,co,a7,back=nil,nil,nil,nil,nil
local size=1
if ah~=nil and type(get_mario_anim_part_pos)=="function"and MARIO_ANIM_PART_TORSO~=nil
and MARIO_ANIM_PART_HEAD~=nil
and get_mario_anim_part_pos(m,MARIO_ANIM_PART_TORSO,R)
and get_mario_anim_part_pos(m,MARIO_ANIM_PART_HEAD,ay)then
local ox,oy,oz=R.x-ah.x,R.y-ah.y,R.z-ah.z
local bY=400*scale
if ox*ox+oy*oy+oz*oz<bY*bY then
tx,ty,tz=px+ox,py+oy,pz+oz
if MARIO_ANIM_PART_BUTT~=nil and get_mario_anim_part_pos(m,MARIO_ANIM_PART_BUTT,az)then
kit.packButt=kit.packButt or{}
kit.packButt[bD]={px+az.x-ah.x,py+az.y-ah.y,pz+az.z-ah.z}
end
if MARIO_ANIM_PART_UPPER_LEFT~=nil and MARIO_ANIM_PART_UPPER_RIGHT~=nil
and get_mario_anim_part_pos(m,MARIO_ANIM_PART_UPPER_LEFT,U)
and get_mario_anim_part_pos(m,MARIO_ANIM_PART_UPPER_RIGHT,X)then
local dg,dh,di,bn=a5(U.x-X.x,U.y-X.y,
U.z-X.z)
if bn*0.5>=kit.PACK_WIDTH_MIN*scale and bn*0.5<=kit.PACK_SPINE_MAX*scale then
local sx=(U.x+X.x)*0.5-R.x
local dV=(U.y+X.y)*0.5-R.y
local sz=(U.z+X.z)*0.5-R.z
local d=sx*dg+dV*dh+sz*di
local et,eu,ev,cp=a5(sx-dg*d,dV-dh*d,sz-di*d)
if cp>=4*scale and cp<=kit.PACK_SPINE_MAX*scale then
ux,uy,uz=et,eu,ev
b3,cn,co=dg,dh,di
fx,fy,fz=cn*uz-co*uy,co*ux-b3*uz,b3*uy-cn*ux
local cK=kit.char_of(bD)
a7=cp*((cK~=nil and kit.PACK_RISE_OF[cK])or kit.PACK_RISE_TORSO)
back=kit.back_depth(bD,bn*0.5,scale)
size=(cK~=nil and kit.PACK_SIZE_OF[cK])or 1
kit.packSpan[bD]=bn*0.5/scale
end
end
end
if ux==nil then
local hx,hy,hz
hx,hy,hz,a_=a5(ay.x-R.x,ay.y-R.y,ay.z-R.z)
if a_>=kit.PACK_SPINE_MIN*scale and a_<=kit.PACK_SPINE_MAX*scale then
ux,uy,uz=hx,hy,hz
else
tx=nil
end
end
end
end
if tx==nil then
if bF then
local bG,bH,bI=OF.util.lean_vec(bD,0,1,0)
local dW,dX,dY=bH*fz-bI*fy,bI*fx-bG*fz,bG*fy-bH*fx
local b,h=kit.PACK_BACK*scale,kit.PACK_UP*scale
local y0,p0,r0=ad(fx,fy,fz,bG,bH,bI)
return px-fx*b+bG*h,py-fy*b+bH*h,pz-fz*b+bI*h,y0,p0,r0,scale,
{fx,fy,fz},{bG,bH,bI},{dW,dX,dY}
end
local ew=px-fx*kit.PACK_BACK*scale
local eA=pz-fz*kit.PACK_BACK*scale
local eB,eC,eD=ad(fx,0,fz,0,1,0)
return ew,py+kit.PACK_UP*scale,eA,eB,eC,eD,scale,
{fx,0,fz},{0,1,0},{fz,0,-fx}
end
if b3==nil then
local d=fx*ux+fy*uy+fz*uz
local gx,gy,gz,dj=a5(fx-ux*d,fy-uy*d,fz-uz*d)
if dj<0.2 then gx,gy,gz=a5(-ux*uy,1-uy*uy,-uz*uy)end
fx,fy,fz=gx,gy,gz
b3,cn,co=uy*fz-uz*fy,uz*fx-ux*fz,ux*fy-uy*fx
a7=a_*kit.PACK_RISE
back=kit.PACK_BACK_T*scale
end
local eE=tx+ux*a7-fx*back
local eF=ty+uy*a7-fy*back
local eG=tz+uz*a7-fz*back
local y1,p1,r1=ad(fx,fy,fz,ux,uy,uz)
return eE,eF,eG,y1,p1,r1,scale*size,{fx,fy,fz},{ux,uy,uz},{b3,cn,co},
{tx,ty,tz}
end
function kit.pack_point(eH,eI,eJ,f,u,l,cq,cr,cs,scale)
scale=scale or 1
cq,cr,cs=cq*scale,cr*scale,cs*scale
return eH+l[1]*cq+u[1]*cr+f[1]*cs,
eI+l[2]*cq+u[2]*cr+f[2]*cs,
eJ+l[3]*cq+u[3]*cr+f[3]*cs
end
function kit.pack_place(m,li)
local ax=kit.wears[li]
if ax==nil or kit.clock-ax.at>=kit.PACK_LOOK then
local dZ=gNetworkPlayers~=nil and gNetworkPlayers[li]or nil
local on=dZ~=nil and(li==0 or aT(li))and kit.carries(dZ.globalIndex,kit.HOVER)
and not ag(m.action)and not J(li)
ax=ax or{}
ax.at,ax.on=kit.clock,on==true
kit.wears[li]=ax
end
if not ax.on or ag(m.action)then
local bo=kit.packs[li]
if bo~=nil and bo.activeFlags~=0 and kit.live[bo]~=nil then kit.remove(bo)end
kit.packs[li]=nil
return nil
end
local o=kit.packs[li]
if o==nil or o.activeFlags==0 or kit.live[o]==nil then
o=kit.spawn_fx(kit.KIND_PACK,kit.PACK_MODEL,m.pos.x,m.pos.y,m.pos.z)
kit.packs[li]=o
if o==nil then return nil end
end
local d_=kit.live[o]
if d_~=nil then d_.idle=0 end
local x,y,z,yaw,cL,dl,scale=kit.pack_frame(m)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oMoveAngleYaw=yaw,yaw
o.oFaceAnglePitch,o.oFaceAngleRoll=cL,dl
OF.util.optional("obj_scale",nil,o,scale)
return o
end
function kit.jet_place(m,d0)
local pair=kit.jets[d0]
if pair==nil then
pair={}
kit.jets[d0]=pair
end
local eK,eM,eN,yaw,cM,dm,scale,f,u,l=kit.pack_frame(m)
for side=1,2 do
local o=pair[side]
if o==nil or o.activeFlags==0 or kit.live[o]==nil then
o=kit.spawn_fx(kit.KIND_JET,kit.JET_MODEL,m.pos.x,m.pos.y,m.pos.z)
pair[side]=o
end
if o~=nil then
local dn=side==1 and 1 or-1
local d1=kit.live[o]
if d1~=nil then d1.idle=0 end
local long=kit.JET_LONG*(0.92+0.08*math.sin((kit.clock+side*7)*0.9))
o.oPosX,o.oPosY,o.oPosZ=kit.pack_point(eK,eM,eN,f,u,l,
kit.PACK_NOZZLE_X*dn,kit.PACK_NOZZLE_Y,kit.PACK_NOZZLE_Z,scale)
o.oFaceAngleYaw,o.oMoveAngleYaw=yaw,yaw
o.oFaceAnglePitch,o.oFaceAngleRoll=cM,dm
OF.util.optional("obj_scale_xyz",nil,o,scale,long*scale/kit.JET_UNIT,scale)
end
end
if kit.clock%4==0 then
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_SHALLOW_WATER_SPLASH or 0)
end
end
function kit.jets_off(d2)
local pair=kit.jets[d2]
kit.jets[d2]=nil
if pair==nil then return end
for _,o in pairs(pair)do
if o~=nil and o.activeFlags~=0 then kit.remove(o)end
end
end
kit.jetCmd=nil
local aq=nil
local function b4(c,op)
if aq==nil and op==0xF2 then aq=c end
end
function kit.jet_scroll(now)
if next(kit.jets)==nil then return nil end
local cmd=kit.jetCmd
if cmd==nil then
local get,parse=rawget(_G,"gfx_get_from_name"),rawget(_G,"gfx_parse")
if get==nil or parse==nil then return nil end
local ok,list=pcall(get,kit.JET_MATERIAL)
if not ok or list==nil then return nil end
aq=nil
parse(list,b4)
cmd,aq=aq,nil
if cmd==nil then return nil end
kit.jetCmd=cmd
end
local cR=rawget(_G,"gfx_set_command")
if cR==nil then return nil end
local off=math.floor(now*kit.JET_RATE)%kit.JET_PERIOD
cR(cmd,"gsDPSetTileSize(%i, %i, %i, %i, %i)",0,0,off,124,124+off)
return off
end
function kit.local_frame(m)
kit.clock=kit.clock+1
if kit.clock%30==0 and next(kit.live)~=nil then kit.forget_gone()end
if kit.safeFor<=0 and kit.fuel>=kit.FUEL and not kit.OURS[m.action]then return end
if kit.safeFor>0 then
kit.safeFor=kit.safeFor-1
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)then m.peakHeight=m.pos.y end
end
if kit.fuel<kit.FUEL and m.action~=kit.ACT_HOVER then
local d3=OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)
or(type(m.waterLevel)=="number"and m.pos.y<m.waterLevel)
if d3 then
kit.fuel=math.min(kit.FUEL,kit.fuel+kit.REFILL_WATER)
elseif not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)then
kit.fuel=math.min(kit.FUEL,kit.fuel+kit.REFILL_GROUND)
end
end
if ag(m.action)and m.action~=kit.ACT_DRILL_UP and not kit.still_mine(kit.DRILL)then
kit.pop_up(m)
end
end
function kit.fuel_bar()
if not OF.util.asks(OF.powerups,"wearing")or not OF.powerups.wearing(kit.ROW_OF.hover)then
return false
end
if kit.fuel>=kit.FUEL then return false end
if OF.util.menu_has_screen()or djui_hud_get_screen_width==nil then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local width,height=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local w,h=120,8
local x,y=width*0.5-w*0.5,height*0.88
if OF.util.asks(OF.hud,"labelled_bar")then
OF.hud.labelled_bar(x,y,w,math.max(0,kit.fuel/kit.FUEL),{90,180,255},
OF.lang.t("Jetpack"),{h=h})
return true
end
OF.util.plate(x-5,y-5,w+10,h+10)
OF.util.meter(x,y,w,h,math.max(0,kit.fuel/kit.FUEL),{r=90,g=180,b=255},
{r=40,g=40,b=40})
return true
end
kit.OURS={}
for _,ct in ipairs({kit.ACT_DRILL_IN,kit.ACT_DRILL_UNDER,kit.ACT_DRILL_UP,kit.ACT_HOVER})do
kit.OURS[ct]=true
end
kit.room=nil
function kit.forget_all()
kit.live={}
kit.seen={}
kit.pop={}
kit.hole={}
kit.jets={}
kit.packs={}
kit.wears={}
kit.bowserShare=0
kit.charging=nil
end
function kit.watch_room()
local dp=gNetworkPlayers[0]
if dp==nil then return false end
local room=(dp.currLevelNum or 0)*100+(dp.currAreaIndex or 0)
if kit.room~=nil and kit.room~=room then
kit.room=room
kit.forget_all()
return true
end
kit.room=room
return false
end
hook_event(HOOK_MARIO_UPDATE,function(m)
if m==nil then return end
local cN=m.playerIndex or 0
if cN==0 then
kit.watch_room()
kit.local_frame(m)
kit.jet_scroll(kit.clock)
end
kit.pack_place(m,cN)
local bJ=m.action
if kit.OURS[bJ]or kit.OURS[kit.seen[cN]or 0]then
kit.watch(m)
else
kit.seen[cN]=bJ
end
end)
function kit.lob_bar()
local share=kit.charge_share()
if share==nil then return false end
if kit.aiming(gMarioStates[0])then return false end
if OF.util.menu_has_screen()or djui_hud_get_screen_width==nil then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local width,height=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local w,h=120,8
local x,y=width*0.5-w*0.5,height*0.80
if OF.util.asks(OF.hud,"labelled_bar")then
OF.hud.labelled_bar(x,y,w,share,"target",OF.lang.t("Throw"),{h=h})
return true
end
OF.util.plate(x-5,y-5,w+10,h+10)
OF.util.meter(x,y,w,h,share,OF.util.gold(),{r=40,g=40,b=40})
return true
end
hook_event(HOOK_ON_HUD_RENDER,function()
kit.fuel_bar()
kit.lob_bar()
if kit.plus~=nil and type(kit.plus.rewind_bar)=="function"then
if type(OF.hud_reset_params)=="function"then OF.hud_reset_params()end
kit.plus.rewind_bar()
end
end,{group="FREE"})
function kit.refuse_grab(m,o,a8)
if o==nil or a8~=INTERACT_GRABBABLE then return true end
if not OF.util.asks(OF.shooter,"lobbed")then return true end
if OF.shooter.lobbed(o)~=nil then return false end
return true
end
if HOOK_ALLOW_INTERACT~=nil then
hook_event(HOOK_ALLOW_INTERACT,function(m,o,a9)
if kit.refuse_grab(m,o,a9)==false then return false end
end)
end
hook_event(HOOK_ON_LEVEL_INIT,function()
kit.forget_all()
end)
function kit.ready()return kit.worn_frame~=nil end
