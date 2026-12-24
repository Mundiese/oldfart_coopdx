local ak=OF.bind("network_global_index_from_local",0)
OF=OF or{}
OF.gadgets=OF.gadgets or{}
local G=OF.gadgets
G.HOOK="hook"G.CRAWLBOMB="crawlbomb"G.NUT="nut"G.BOOM="boom"G.KIND_CHU=1
G.KIND_BOOM=2
G.KIND_TIP=3
G.HOOK_REACH={7020,16380}G.HOOK_SPEED=60
G.HOOK_SPEED_MAX=240
G.HOOK_FLIGHT=60
G.HOOK_ARRIVE=90
G.HOOK_ARRIVE_PLAYER=150
G.HOOK_SPARE=30
G.HOOK_MAX_FRAMES=100
G.HOOK_STUCK=6
G.HOOK_WALL_NEAR=150
G.HOOK_LEDGE_NEAR=400
G.HOOK_SKIM=10
G.HOOK_SLACK=50
G.HOOK_LIFT=0.27
G.HOOK_CHEST=80
G.HOOK_HOP=20
G.HOOK_CATCH=100
G.PULL_IMMUNE=90
G.HOOK_POLE_MARGIN=50
G.HOOK_ARRIVE_POLE=20
G.HOOK_HEAD=160
G.HOOK_ARRIVE_CEIL=40
G.HOOK_ITEM_CATCH=90
G.HOOK_REEL_NEAR=50
G.ITEM_KINDS={"id_bhvYellowCoin","id_bhvSingleCoinGetsSpawned","id_bhvRedCoin","id_bhvMovingYellowCoin","id_bhvMovingBlueCoin","id_bhvBlueCoinJumping","id_bhvBlueCoinSliding","id_bhv1Up","id_bhv1upWalking",}G.LINK_GAP=300
G.LINKS=16
G.LINKS_CROWDED=4
G.CROWD=8
G.CRAWLBOMB_LIFE=180
G.CRAWLBOMB_SPEED=24
G.CRAWLBOMB_REACH=120
G.CRAWLBOMB_AHEAD=80
G.CRAWLBOMB_DROP=400
G.NUT_AHEAD=300
G.NUT_RADIUS=600
G.NUT_STUN=60
G.NUT_IMMUNE=90
G.NUT_WHITE=45
G.NUT_FADE=15
G.NUT_FLASH_RADIUS=1200
G.NUT_POP=9
G.NUT_POP_RADIUS=1200
G.NUT_POP_PEAK=0.85
G.NUT_POP_AWAY=0.35
G.NUT_FUSE=24
G.NUT_FUSES_MOST=16
G.NUT_FUSE_MODEL="E_MODEL_YELLOW_SPHERE"G.NUT_FUSE_SCALE=0.3
G.NUT_FUSE_PULSE=0.45
G.BANG_GEO="of_wpn_flashbang_geo"G.BANG_SCALE=0.42
G.BANG_PULSE=0.5
function G.bang_model()if G.bangId==nil then
local id=OF.util.optional("smlua_model_util_get_id",nil,G.BANG_GEO)G.bangId=type(id)=="number"and id or false
end
if G.bangId then return G.bangId,G.BANG_SCALE,G.BANG_PULSE end
return _G[G.NUT_FUSE_MODEL],G.NUT_FUSE_SCALE,G.NUT_FUSE_PULSE
end
G.NUT_FUSE_BEAT=6
G.NUT_COOLDOWN=150
G.NUT_COOLDOWN_ROUND=90
G.BOOM_SPEED=54
G.BOOM_OUT=60
G.BOOM_CATCH=120
G.BOOM_HIT=120
G.BOOM_LIFE=180
G.BOOM_CARRY=8
G.BOOM_TURN_FAR=600
G.BOOM_TURN_RATE=0.0017
G.BOOM_TURN_MIN=0.12
G.BOOM_CONE=0x1C00
G.BOOM_KNOCK=-24
G.BOOM_KNOCK_UP=20
G.BOOM_STUN=45
G.FETCH_KINDS={"id_bhvYellowCoin","id_bhvSingleCoinGetsSpawned","id_bhvRedCoin","id_bhvMovingYellowCoin","id_bhvMovingBlueCoin","id_bhvBlueCoinJumping","id_bhvBlueCoinSliding","id_bhvCoinFormationSpawn","id_bhvHiddenBlueCoin","id_bhv1Up","id_bhv1upWalking","id_bhv1upRunningAway","id_bhv1upSliding","id_bhv1upJumpOnApproach","id_bhvStar","id_bhvSpawnedStar","id_bhvSpawnedStarNoLevelExit","id_bhvStarSpawnCoordinates",}G.JAR_ENEMY_MOST=120
G.MODEL_CHU="E_MODEL_BLACK_BOBOMB"G.MODEL_BOOM="E_MODEL_KOOPA_SHELL"G.GEO_BOOM="of_boomerang_geo"G.MODEL_TIP="E_MODEL_METALLIC_BALL"G.MODEL_LINK="E_MODEL_METALLIC_BALL"G.MODEL_FLASH="E_MODEL_SPARKLES"G.PACKET="zel"
local function mine()return ak(0)or 0
end
local function normalise(x,y,z)
local l=math.sqrt(x*x+y*y+z*z)if l<0.0001 then return 0,0,0,0 end
return x/l,y/l,z/l,l
end
local function aa(hj,hk,hl,hm,by,hn)
local dx,dy,dz=hm-hj,by-hk,hn-hl
return math.sqrt(dx*dx+dy*dy+dz*dz)end
function G.window_point(m,x,y,z,cn)if OF.util.on_planet()then
if not cn and OF.util.asks(OF.gravplanet,"window_point")then
return OF.gravplanet.window_point(m,x,y,z)end
return x,y,z
end
local f=G.owner_frame(m~=nil and m.playerIndex or nil)if f==0 or not OF.util.asks(OF.gravcollide,"active_for")or not OF.gravcollide.active_for(m)then
return x,y,z
end
return OF.gravaxes.to_local(f,x,y,z)end
function G.owner_frame(fY)if fY==nil or OF.util.on_planet()then return 0 end
return OF.util.thrower_frame(fY)end
function G.frame_vec(c7,x,y,z)if c7==nil or c7==0 then return x,y,z end
return OF.gravaxes.to_world(c7,x,y,z)end
local function T(m)
local eO,eP,eQ=0,1,0
if OF.util.on_planet()and OF.util.asks(OF.gravplanet,"body_up")then
eO,eP,eQ=OF.gravplanet.body_up(m.playerIndex or 0)else
eO,eP,eQ=G.frame_vec(G.owner_frame(m.playerIndex),0,1,0)end
local h=G.HOOK_CHEST
return m.pos.x+eO*h,m.pos.y+eP*h,m.pos.z+eQ*h
end
G.chest=T
local function P(fZ)if fZ==nil or gNetworkPlayers==nil then return false end
local np,me=gNetworkPlayers[fZ],gNetworkPlayers[0]if np==nil or me==nil or not np.connected then return false end
return np.currLevelNum==me.currLevelNum
and np.currAreaIndex==me.currAreaIndex
end
G.RAY_PRECISION=3
G.RAY_CELL=1024
function G.cast(f_,f0,f1,dx,dy,dz)
local length=math.sqrt(dx*dx+dy*dy+dz*dz)if length<0.001 then return nil end
local a5=(length+G.RAY_CELL/G.RAY_PRECISION+1)/length
local bq=OF.util.optional("collision_find_surface_on_ray",nil,f_,f0,f1,dx*a5,dy*a5,dz*a5,G.RAY_PRECISION)if bq==nil or bq.surface==nil or bq.hitPos==nil then return nil end
local f2,f3,f4=bq.hitPos.x,bq.hitPos.y,bq.hitPos.z
if(f2-f_)*dx+(f3-f0)*dy+(f4-f1)*dz>length*length+0.5 then
return nil
end
local s=bq.surface
local n=s.normal or{x=0,y=1,z=0}return{x=f2,y=f3,z=f4,nx=n.x or 0,ny=n.y or 0,nz=n.z or 0,type=s.type or 0,obj=s.object,}end
local c8={"SURFACE_DEATH_PLANE","SURFACE_BURNING","SURFACE_INSTANT_QUICKSAND","SURFACE_INSTANT_MOVING_QUICKSAND","SURFACE_DEEP_QUICKSAND","SURFACE_DEEP_MOVING_QUICKSAND","SURFACE_VERTICAL_WIND",}
function G.deadly(bF)for _,name in ipairs(c8)do
local v=_G[name]if type(v)=="number"and v==bF then return true end
end
return false
end
G.HOOK_WALL_LOW=-0.2
G.HOOK_WALL_HIGH=0.7
function G.hook_kind(bK)if bK==nil or G.deadly(bK.type)then return nil end
if bK.ny>G.HOOK_WALL_HIGH then
if bK.obj~=nil then return"top"end
return nil
end
if bK.ny>=G.HOOK_WALL_LOW then return"wall"end
if type(SURFACE_HANGABLE)=="number"and bK.type==SURFACE_HANGABLE then
return"hang"end
return"ceiling"end
G.CAM_REST_PITCH=0x05B0
G.AIM_FAN_STEP=0x80
G.AIM_FAN_TOP=0x0700
function G.true_aim(m)if m==nil or m.controller==nil or not OF.util.asks(OF.shooter,"weapon_of")then
return false
end
local ok,shape=pcall(OF.shooter.weapon_of,0)return ok and shape~=nil
and OF.util.has_flag(m.controller.buttonDown or 0,L_TRIG)end
local function co(f5,f6,f7,ho,hp,cB,hq,hr,hs,bU)
local c=math.cos(cB)
local dx,dy,dz=ho*c,math.sin(cB),hp*c
local own=(hq-f5)*dx+(hr-f6)*dy+(hs-f7)*dz
if own<0 then own=0 end
local f8,f9,ga=f5+dx*own,f6+dy*own,f7+dz*own
return dx,dy,dz,f8,f9,ga,G.cast(f8,f9,ga,dx*bU,dy*bU,dz*bU)end
function G.aim(m,al)
local cx,cy,cz=T(m)al=(type(al)=="number"and al>0)and al or G.HOOK_REACH[1]if G.true_aim(m)and OF.util.asks(OF.shooter,"throw_aim")then
local gb,ht,hu=OF.shooter.throw_aim(m,al)if gb~=nil then
local hv,hw,hA,l=normalise(gb-cx,ht-cy,hu-cz)if l>1 then return cx,cy,cz,hv,hw,hA,l end
end
end
local eR,gc,gd,dx,dy,dz=nil,nil,nil,nil,nil,nil
if OF.util.asks(OF.util,"view_axis")then
eR,gc,gd,dx,dy,dz=OF.util.view_axis()end
local bV=dx~=nil and math.sqrt(dx*dx+dz*dz)or 0
if eR==nil or bV<0.01 then
local yaw=m.faceAngle.y
return cx,cy,cz,sins(yaw),0,coss(yaw),al
end
local hB,hC=dx/bV,dz/bV
local c9=math.atan(dy,bV)
local first=nil
local bW=0
while bW<=G.AIM_FAN_TOP do
local d1=math.max(-1.4,math.min(1.4,c9+bW*math.pi/0x8000))
local ev,ew,ex,hD,hE,hF,bL=co(eR,gc,gd,hB,hC,d1,cx,cy,cz,al)
local px,py,pz
if bL~=nil then
px,py,pz=bL.x,bL.y,bL.z
else
px,py,pz=hD+ev*al,hE+ew*al,hF+ex*al
end
local eS,eT,eU,l=normalise(px-cx,py-cy,pz-cz)if l<1 then eS,eT,eU,l=ev,ew,ex,al end
if first==nil then first={eS,eT,eU,l}end
if bL==nil or bL.ny<=G.HOOK_WALL_HIGH then
return cx,cy,cz,eS,eT,eU,l
end
bW=bW+G.AIM_FAN_STEP
end
return cx,cy,cz,first[1],first[2],first[3],first[4]end
function G.stands_down(eV,tool)if OF.groups.affects(eV)then return false end
if OF.util.asks(OF.rules,"rounds_keep_handouts")and OF.rules.rounds_keep_handouts()then
return false
end
local ge=eV~=nil and gNetworkPlayers~=nil and gNetworkPlayers[eV]or nil
if tool~=nil and ge~=nil and G.mode_hands(ge.globalIndex,tool)then
return false
end
return true
end
function G.pvp_allowed()if OF.util.asks(OF.powerups,"room_is_fighting")then
return OF.powerups.room_is_fighting()==true
end
if gServerSettings==nil or PLAYER_INTERACTIONS_NONE==nil then return true end
return gServerSettings.playerInteractions~=PLAYER_INTERACTIONS_NONE
end
G.modeHands=G.modeHands or{}
function G.hand_out(tool,fn)if type(tool)~="string"then return false end
if fn~=nil and type(fn)~="function"then return false end
G.modeHands[tool]=fn
return true
end
function G.mode_hands(aO,tool)
local fn=G.modeHands[tool or""]if fn==nil or aO==nil then return false end
local ok,eW=pcall(fn,aO)return ok and eW==true
end
G.ROW_OF={hook="grapplehook",crawlbomb="crawlbomb",nut="flashbang",boom="boomerang"}
function G.may_use(aP,tool)if G.mode_hands(aP,tool)then return true end
local row=G.ROW_OF[tool or""]if row==nil or not OF.util.asks(OF.powerups,"carried_by")then return false end
for _,key in ipairs(OF.powerups.carried_by(aP))do
if key==row then return true end
end
return false
end
G.live=G.live or{}G.links=G.links or{}
local function ae(o)
local gi=(o.oBehParams or 0)-1
if gi<0 then return nil,nil end
return gi,OF.util.local_from_global(gi)end
local function b4(o)
local chain=G.links[o]if chain~=nil then
for _,link in ipairs(chain)do
OF.util.optional("obj_mark_for_deletion",nil,link)end
end
G.links[o]=nil
G.live[o]=nil
end
function G.remove(o)if o==nil then return end
b4(o)
OF.util.optional("obj_mark_for_deletion",nil,o)end
function G.blast(x,y,z,hG)if G.stands_down(hG,G.CRAWLBOMB)then
OF.util.optional("spawn_mist_particles",nil)return false
end
local bhv,model=id_bhvExplosion,E_MODEL_EXPLOSION
if type(bhv)~="number"then return false end
local o=OF.slots.spawn_non_sync(bhv,model,x,y+60,z,nil)return o~=nil
end
function G.crawl(J)
local speed=G.CRAWLBOMB_SPEED
local ux,uy,uz=J.ux,J.uy,J.uz
local ground=G.cast(J.x+ux*6,J.y+uy*6,J.z+uz*6,-ux*18,-uy*18,-uz*18)if ground~=nil then
J.ux,J.uy,J.uz=normalise(ground.nx,ground.ny,ground.nz)if J.ux==0 and J.uy==0 and J.uz==0 then
J.ux,J.uy,J.uz=ux,uy,uz
end
if G.deadly(ground.type)then return false end
J.x,J.y,J.z=ground.x+J.ux,ground.y+J.uy,ground.z+J.uz
local d=J.fx*J.ux+J.fy*J.uy+J.fz*J.uz
local hH,hI,hJ,l=normalise(J.fx-J.ux*d,J.fy-J.uy*d,J.fz-J.uz*d)if l>0 then J.fx,J.fy,J.fz=hH,hI,hJ end
local wall=G.cast(J.x+J.ux*6,J.y+J.uy*6,J.z+J.uz*6,J.fx*speed*2,J.fy*speed*2,J.fz*speed*2)if wall~=nil then
if G.deadly(wall.type)then return false end
local nx,ny,nz=normalise(wall.nx,wall.ny,wall.nz)
local ey,eA,eB=J.ux,J.uy,J.uz
local k=ey*nx+eA*ny+eB*nz
local hK,hL,hM,hN=normalise(ey-nx*k,eA-ny*k,eB-nz*k)if hN==0 then return false end
J.ux,J.uy,J.uz=nx,ny,nz
J.fx,J.fy,J.fz=hK,hL,hM
J.x,J.y,J.z=wall.x+nx*2,wall.y+ny*2,wall.z+nz*2
else
J.x=J.x+J.fx*speed
J.y=J.y+J.fy*speed
J.z=J.z+J.fz*speed
end
return true
end
local back=G.cast(J.x-ux*12,J.y-uy*12,J.z-uz*12,-J.fx*speed*3,-J.fy*speed*3,-J.fz*speed*3)if back==nil or G.deadly(back.type)then return false end
local gf,gg,gh=normalise(back.nx,back.ny,back.nz)J.fx,J.fy,J.fz=-ux,-uy,-uz
J.ux,J.uy,J.uz=gf,gg,gh
J.x,J.y,J.z=back.x+gf*2,back.y+gg*2,back.z+gh*2
return true
end
function G.body_within(m,x,y,z,bX)if OF.util.asks(OF.powerups,"body_apart")then
return OF.powerups.body_apart(m,x,y,z)<bX*bX
end
return aa(x,y,z,m.pos.x,m.pos.y+80,m.pos.z)<bX
end
local function aq(x,y,z,d2,b5,skip)if gMarioStates==nil then return nil end
for da=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[da]
local eX=gNetworkPlayers~=nil and gNetworkPlayers[da]or nil
if m~=nil and m.pos~=nil and eX~=nil and eX.connected
and eX.globalIndex~=b5 and(skip==nil or not skip[da])and P(da)and G.body_within(m,x,y,z,d2)then
return da,m
end
end
return nil
end
G.player_within=aq
local function b6(o,am)
local bM=ae(o)
local gj=am.age
if gj>G.CRAWLBOMB_LIFE then return false end
local gk=aq(am.x,am.y,am.z,G.CRAWLBOMB_REACH,bM)if gk~=nil and(bM==mine()or gk==0)then
am.touched=true
return false
end
if not G.crawl(am)then return false end
o.oPosX,o.oPosY,o.oPosZ=am.x,am.y,am.z
local db=math.sqrt(am.fx*am.fx+am.fz*am.fz)if db>0.01 then
o.oFaceAngleYaw=OF.util.optional("atan2s",0,am.fz,am.fx)or 0
else
o.oFaceAngleYaw=OF.util.optional("atan2s",0,-am.uz,-am.ux)or 0
end
o.oFaceAnglePitch=OF.util.optional("atan2s",0,db,-am.fy)or 0
o.oFaceAngleRoll=0
o.oMoveAngleYaw=o.oFaceAngleYaw
local d3=OF.gravplanet
if OF.util.on_planet()and OF.util.asks(d3,"stand_on")and OF.util.asks(d3,"unchart_vec")then
local hO,_,hP=d3.unchart_vec(am.x,am.y,am.z,am.fx,am.fy,am.fz)d3.stand_on(o,am.x,am.y,am.z,0,OF.util.optional("atan2s",0,hP,hO)or 0)elseif(am.rep or 0)~=0 then
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=G.stand_basis(am)o.oMoveAngleYaw=o.oFaceAngleYaw
end
return true
end
function G.stand_basis(cV)
local eY,eZ,e_,fx,fy,fz=cV.ux,cV.uy,cV.uz,cV.fx,cV.fy,cV.fz
return OF.gravaxes.basis_to_euler(eZ*fz-e_*fy,e_*fx-eY*fz,eY*fy-eZ*fx,eY,eZ,e_,fx,fy,fz)end
local function bG(yaw,cW,cp)
local gl=((cW-yaw+0x8000)%0x10000)-0x8000
return math.floor(yaw+gl*cp)%0x10000
end
local function bY(o,N)
local bN,ay=ae(o)if N.age>G.BOOM_LIFE or ay==nil then return false end
if N.age>=G.BOOM_OUT then N.back=true end
local owner=gMarioStates[ay]
local tx,ty,tz
if N.back then
if owner==nil or owner.pos==nil then return false end
tx,ty,tz=T(owner)elseif N.target~=nil then
local eC=OF.util.local_from_global(N.target)
local tm=eC~=nil and gMarioStates[eC]or nil
if tm~=nil and tm.pos~=nil then
tx,ty,tz=T(tm)end
end
local b7=N.planet and OF.gravplanet or nil
if tx~=nil and b7~=nil and OF.util.on_planet()then
if owner~=nil and N.back then
local hQ,by,hR=OF.gravplanet.body_up(ay)tx,ty,tz=owner.pos.x+hQ*G.HOOK_CHEST,owner.pos.y+by*G.HOOK_CHEST,owner.pos.z+hR*G.HOOK_CHEST
end
end
if tx~=nil then
local d=aa(N.x,N.y,N.z,tx,ty,tz)if N.back and d<G.BOOM_CATCH then return false end
local ai=(G.BOOM_TURN_FAR-d)*G.BOOM_TURN_RATE
if ai<G.BOOM_TURN_MIN then ai=G.BOOM_TURN_MIN end
if N.back and ai<0.35 then ai=0.35 end
if ai>1 then ai=1 end
local lx,ly,lz=tx-N.x,ty-N.y,tz-N.z
if b7~=nil then lx,ly,lz=b7.unchart_vec(N.x,N.y,N.z,lx,ly,lz)elseif(N.rep or 0)~=0 then lx,ly,lz=OF.gravaxes.to_local(N.rep,lx,ly,lz)end
local want=OF.util.optional("atan2s",N.yaw,lz,lx)or N.yaw
N.yaw=bG(N.yaw,want,ai)N.vy=math.max(-G.BOOM_SPEED,math.min(G.BOOM_SPEED,ly*0.3))end
local dx=sins(N.yaw)*G.BOOM_SPEED
local dz=coss(N.yaw)*G.BOOM_SPEED
local cq=N.yaw
if b7~=nil then
local wy
dx,wy,dz=b7.chart_vec(N.x,N.y,N.z,dx,N.vy,dz)N.wy=wy
elseif(N.rep or 0)~=0 then
dx,N.wy,dz=OF.gravaxes.to_world(N.rep,dx,N.vy,dz)end
local dy=(b7~=nil or(N.rep or 0)~=0)and N.wy or N.vy
local wall=(not N.back)and G.cast(N.x,N.y,N.z,dx,dy,dz)or nil
if wall~=nil then
N.back=true
else
local hS,hT,hU=N.x,N.y,N.z
N.x,N.y,N.z=N.x+dx,N.y+dy,N.z+dz
if b7~=nil then N.yaw=b7.reheading(hS,hT,hU,N.x,N.y,N.z,cq)end
end
local e0,m=aq(N.x,N.y,N.z,G.BOOM_HIT,bN,N.hit)if e0~=nil then
N.hit[e0]=true
N.back=true
if e0==0 then G.struck(m,ay,N.yaw)end
end
if not G.stands_down(ay,G.BOOM)then G.stun_enemies(N)end
if bN==mine()then G.fetch(N)end
o.oPosX,o.oPosY,o.oPosZ=N.x,N.y,N.z
o.oFaceAngleYaw=((o.oFaceAngleYaw or 0)+0x2000)%0x10000
o.oMoveAngleYaw=N.yaw
if OF.util.asks(OF.throws,"own_size")then
local want=OF.throws.own_size(gMarioStates[ay],"boom")
local dc=o.header~=nil and o.header.gfx or nil
if dc~=nil and dc.scale~=nil and dc.scale.x~=want then
OF.util.optional("obj_scale",nil,o,want)end
end
return true
end
G.boomHitAt=G.boomHitAt or nil
function G.struck(m,dd,yaw)if m==nil then return false end
if G.stands_down(dd,G.BOOM)then return false end
if not G.pvp_allowed()then return false end
if OF.util.asks(OF.powerups,"ball_may_touch")and not OF.powerups.ball_may_touch(m)then
return false
end
local d4=m.pos.x-sins(yaw)*100
local d5=m.pos.z-coss(yaw)*100
if OF.util.asks(OF.kit,"fly")then
OF.kit.fly(m,d4,d5,G.BOOM_PUSH,G.BOOM_LIFT,G.BOOM_WEDGES)else
if m.faceAngle~=nil then m.faceAngle.y=(yaw+0x8000)%0x10000 end
set_mario_action(m,ACT_BACKWARD_AIR_KB,0)end
G.dizzy(m.pos.x,m.pos.y,m.pos.z)
OF.sounds.play(SOUND_ACTION_HIT_2 or SOUND_ACTION_HIT)return true
end
G.BOOM_PUSH=30
G.BOOM_LIFT=30
G.BOOM_WEDGES=1
function G.dizzy(x,y,z)if id_bhvSparkleSpawn==nil and id_bhvSparkle==nil then return false end
OF.slots.spawn_non_sync(id_bhvSparkleSpawn or id_bhvSparkle,_G[G.MODEL_FLASH],x,y+190,z,nil)return true
end
function G.stun_enemies(br)if not OF.util.asks(OF.powerups,"each_enemy")then return 0 end
br.stunned=br.stunned or{}
local de=0
OF.powerups.each_enemy(function(o)if br.stunned[o]then return end
if OF.powerups.touches(o,br.x,br.y,br.z,G.BOOM_HIT*0.5)then
br.stunned[o]=true
if OF.powerups.may_hit_enemy(o)and type(ATTACK_KICK_OR_TRIP)=="number"then
OF.powerups.strike(o,ATTACK_KICK_OR_TRIP)end
de=de+1
G.dizzy(o.oPosX or br.x,o.oPosY or br.y,o.oPosZ or br.z)br.back=true
end
end)return de
end
local aG=nil
local az=nil
function G.fetch_kinds()if az~=nil then return az end
az={}for _,name in ipairs(G.FETCH_KINDS)do
if type(_G[name])=="number"then table.insert(az,_G[name])end
end
return az
end
G.BLUE_COIN_SHOWN=2
function G.fetchable(o)if o==nil or o.activeFlags==0 then return false end
if id_bhvHiddenBlueCoin~=nil and obj_has_behavior_id~=nil
and obj_has_behavior_id(o,id_bhvHiddenBlueCoin)==1 then
return o.oAction==G.BLUE_COIN_SHOWN
end
return true
end
function G.fetch(aV)if aV.coins==nil then aV.coins={}end
if#aV.coins<G.BOOM_CARRY and obj_get_first_with_behavior_id~=nil then
if aG==nil then aG=G.fetch_kinds()end
for _,kind in ipairs(aG)do
local coin=obj_get_first_with_behavior_id(kind)while coin~=nil and#aV.coins<G.BOOM_CARRY do
if G.fetchable(coin)and aa(aV.x,aV.y,aV.z,coin.oPosX or 0,coin.oPosY or 0,coin.oPosZ or 0)<G.BOOM_HIT then
local taken=false
for _,c in ipairs(aV.coins)do if c==coin then taken=true end end
if not taken then table.insert(aV.coins,coin)end
end
coin=obj_get_next_with_same_behavior_id(coin)end
end
end
for _,coin in ipairs(aV.coins)do
if coin.activeFlags~=0 then
coin.oPosX,coin.oPosY,coin.oPosZ=aV.x,aV.y,aV.z
coin.oVelY=0
end
end
return#aV.coins
end
local function b8(o,ah)
local _,bO=ae(o)if bO==nil then return false end
local owner=gMarioStates[bO]if owner==nil or owner.pos==nil then return false end
if ah.age>G.HOOK_MAX_FRAMES+10 then return false end
if ah.reel~=nil then
local ad=ah.reel
if ad.activeFlags==0 then return false end
local d6,e1,d7=T(owner)
local d=aa(ad.oPosX,ad.oPosY,ad.oPosZ,d6,e1,d7)if d<=G.HOOK_SPEED+G.HOOK_REEL_NEAR then
ad.oPosX,ad.oPosY,ad.oPosZ=d6,owner.pos.y+40,d7
return false
end
local k=G.HOOK_SPEED/d
ad.oPosX=ad.oPosX+(d6-ad.oPosX)*k
ad.oPosY=ad.oPosY+(e1-ad.oPosY)*k
ad.oPosZ=ad.oPosZ+(d7-ad.oPosZ)*k
ad.oVelY=0
ah.x,ah.y,ah.z=ad.oPosX,ad.oPosY,ad.oPosZ
o.oPosX,o.oPosY,o.oPosZ=ah.x,ah.y,ah.z
G.draw_chain(o,d6,e1,d7,ah.x,ah.y,ah.z)return true
end
if ah.victim~=nil then
local eD=OF.util.local_from_global(ah.victim)
local vm=eD~=nil and gMarioStates[eD]or nil
if vm==nil or vm.pos==nil then return false end
ah.x,ah.y,ah.z=T(vm)if aa(owner.pos.x,owner.pos.y,owner.pos.z,vm.pos.x,vm.pos.y,vm.pos.z)<G.HOOK_ARRIVE_PLAYER+30 and ah.age>2 then
return false
end
elseif ah.age>2 and aa(ah.x,ah.y,ah.z,T(owner))<G.HOOK_ARRIVE+40 then
return false
elseif not ah.miss and ah.age>2 and G.ACT_HOOK~=nil
and OF.act.of(owner)~=G.ACT_HOOK then
return false
elseif ah.miss and ah.age>8 then
return false
end
o.oPosX,o.oPosY,o.oPosZ=ah.x,ah.y,ah.z
local hV,hW,hX=T(owner)G.draw_chain(o,hV,hW,hX,ah.x,ah.y,ah.z)return true
end
G.tipsOut=0
function G.draw_chain(o,d8,d9,ea,gm,by,gn,gp)
local most=G.tipsOut>G.CROWD and G.LINKS_CROWDED or G.LINKS
local want=math.max(2,math.min(most,math.ceil(aa(d8,d9,ea,gm,by,gn)/(gp or G.LINK_GAP))))
local chain=G.links[o]if chain==nil then chain={};G.links[o]=chain end
local bhv=G.BEHAVIOUR
local model=_G[G.MODEL_LINK]while#chain<want and type(bhv)=="number"and type(model)=="number"do
local link=OF.slots.spawn_non_sync(bhv,model,d8,d9,ea,function(l)l.oBehParams2ndByte=0
end)if link==nil then break end
OF.util.optional("obj_scale",nil,link,0.3)table.insert(chain,link)end
while#chain>want do
OF.util.optional("obj_mark_for_deletion",nil,table.remove(chain))end
for i,link in ipairs(chain)do
local t=i/(#chain+1)link.oPosX=d8+(gm-d8)*t
link.oPosY=d9+(by-d9)*t
link.oPosZ=ea+(gn-ea)*t
end
return#chain
end
local function aw(o)
local df=OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1
if not OF.util.has_flag(o.oFlags or 0,df)then
o.oFlags=(o.oFlags or 0)+df
end
end
local function ap(o)aw(o)
local kind=o.oBehParams2ndByte or 0
if kind==0 then return end
local st={kind=kind,age=0,x=o.oPosX or 0,y=o.oPosY or 0,z=o.oPosZ or 0,yaw=o.oMoveAngleYaw or 0,vy=0,hit={},}
local _,cX=ae(o)st.rep=G.owner_frame(cX)if kind==G.KIND_CHU then
st.ux,st.uy,st.uz=G.frame_vec(st.rep,0,1,0)st.fx,st.fy,st.fz=G.frame_vec(st.rep,sins(st.yaw),0,coss(st.yaw))
local e2=OF.gravplanet
if OF.util.on_planet()and OF.util.asks(e2,"chart_vec")then
st.ux,st.uy,st.uz=e2.up_at(st.x,st.y,st.z)st.fx,st.fy,st.fz=e2.chart_vec(st.x,st.y,st.z,st.fx,0,st.fz)end
if gObjectAnimations~=nil and gObjectAnimations.bobomb_seg8_anims_0802396C~=nil then
o.oAnimations=gObjectAnimations.bobomb_seg8_anims_0802396C
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,0,1.0)end
elseif kind==G.KIND_BOOM then
local target=o.oHealth or 0
st.target=target>0 and(target-1)or nil
st.vy=o.oVelY or 0
local gq=OF.gravplanet
if OF.util.on_planet()and OF.util.asks(gq,"unchart_vec")then
local hY,hZ,h_=gq.unchart_vec(st.x,st.y,st.z,sins(st.yaw)*G.BOOM_SPEED,st.vy,coss(st.yaw)*G.BOOM_SPEED)st.planet=true
st.yaw=OF.util.optional("atan2s",st.yaw,h_,hY)or st.yaw
st.vy=hZ
elseif st.rep~=0 then
local h0,h1,h2=OF.gravaxes.to_local(st.rep,sins(st.yaw)*G.BOOM_SPEED,st.vy,coss(st.yaw)*G.BOOM_SPEED)st.yaw=OF.util.optional("atan2s",st.yaw,h2,h0)or st.yaw
st.vy=math.max(-G.BOOM_SPEED,math.min(G.BOOM_SPEED,h1))end
elseif kind==G.KIND_TIP then
local b9=o.oHealth or 0
st.victim=b9>0 and(b9-1)or nil
st.miss=(o.oAnimState or 0)==1
elseif kind==G.KIND_CHOMP or kind==G.KIND_FLAIL then
st.vy=o.oVelY or 0
if G.dress_chomp~=nil then G.dress_chomp(o)end
end
G.live[o]=st
end
function G.tool_loop(o)aw(o)
local kind=o.oBehParams2ndByte or 0
if kind==0 then return end
local aD=G.live[o]if aD==nil then
ap(o)aD=G.live[o]if aD==nil then return end
end
aD.age=aD.age+1
local ax
if kind==G.KIND_CHU then
ax=b6(o,aD)if not ax then
local bP,cY=ae(o)G.blast(aD.x,aD.y,aD.z,cY)if aD.touched and bP~=nil then
G.send({k="crawlbomb",o=bP,x=math.floor(aD.x),y=math.floor(aD.y),z=math.floor(aD.z)})end
end
elseif kind==G.KIND_BOOM then
ax=bY(o,aD)elseif kind==G.KIND_TIP then
ax=b8(o,aD)elseif kind==G.KIND_CHOMP then
ax=G.chomp_frame(o,aD)elseif kind==G.KIND_FLAIL then
ax=G.flail_frame(o,aD)elseif kind==G.KIND_PUFF then
ax=G.puff_frame(o,aD)elseif kind==G.KIND_WIND then
ax=G.wind_frame(o,aD)end
if not ax then G.remove(o)end
end
if type(hook_behavior)=="function"and G.BEHAVIOUR==nil then
G.BEHAVIOUR=hook_behavior(nil,OBJ_LIST_DEFAULT,false,ap,G.tool_loop,"of tool")end
local function O(kind,aH,x,y,z,yaw,eb,e3,climb)
local bhv=G.BEHAVIOUR
local model=type(aH)=="number"and aH or _G[aH]if type(bhv)~="number"or type(model)~="number"then return nil end
local me=mine()
local o=OF.slots.spawn_lobby(bhv,model,x,y,z,function(o)o.oIntangibleTimer=-1
o.oMoveAngleYaw=yaw
o.oFaceAngleYaw=yaw
o.oBehParams=me+1
o.oBehParams2ndByte=kind
o.oHealth=eb or 0
o.oAnimState=e3 and 1 or 0
o.oVelY=climb or 0
end)if o~=nil then ap(o)end
return o
end
function G.one_alive(kind)
local me=mine()for o,h3 in pairs(G.live)do
if h3.kind==kind and(o.oBehParams or 0)-1==me
and o.activeFlags~=0 then
return true
end
end
return false
end
G.flight=G.flight or nil
G.pulledAt=-9999
G.clock=0
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
if G.ACT_HOOK==nil and type(ACT_GROUP_AIRBORNE)=="number"and type(ACT_FLAG_AIR)=="number"then
G.ACT_HOOK=at_load("allocate_shared_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR)end
function G.act_hook(m)if m.playerIndex~=nil and m.playerIndex~=0 then
OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_AIRBORNE_ON_STOMACH
or MARIO_ANIM_FORWARD_SPINNING or 0)
local vy=m.vel.y
perform_air_step(m,0)m.vel.y=vy
return false
end
local f=G.flight
if f==nil then
set_mario_action(m,ACT_FREEFALL,0)return false
end
f.frames=f.frames+1
if f.follow~=nil then
local e4=OF.util.local_from_global(f.follow)
local them=e4~=nil and gMarioStates[e4]or nil
if them==nil or them.pos==nil or not P(e4)then
G.land(m)return false
end
f.x,f.y,f.z=them.pos.x,them.pos.y,them.pos.z
end
if f.obj~=nil then
local gr,h4,h5=G.object_point(f)if gr==nil then
G.flight=nil
set_mario_action(m,ACT_FREEFALL,0)return false
end
f.x,f.y,f.z=gr,h4,h5
if f.riding then return G.ride(m,f)end
end
local h6,e5,h7=G.window_point(m,f.x,f.y,f.z)
local ground=m.floorHeight
if type(ground)=="number"and e5<ground+G.HOOK_SKIM then
e5=ground+G.HOOK_SKIM
end
local dx,dy,dz=h6-m.pos.x,e5-m.pos.y,h7-m.pos.z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)if f.obj~=nil and not f.onTop and d<f.arrive+G.HOOK_WALL_NEAR then
f.riding,f.frames=true,0
return G.ride(m,f)end
if d<f.arrive or f.frames>(f.limit or G.HOOK_MAX_FRAMES)then
G.land(m)return false
end
if f.best==nil or d<f.best-1 then
f.best,f.still=d,0
else
f.still=(f.still or 0)+1
if f.still>=G.HOOK_STUCK then
G.land(m)return false
end
end
local s=math.min(f.speed or G.HOOK_SPEED,d)/d
m.vel.x,m.vel.y,m.vel.z=dx*s,dy*s,dz*s
m.forwardVel=f.speed or G.HOOK_SPEED
m.faceAngle.y=OF.util.optional("atan2s",m.faceAngle.y,dz,dx)or m.faceAngle.y
OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_AIRBORNE_ON_STOMACH
or MARIO_ANIM_FORWARD_SPINNING or 0)
local near=d<G.HOOK_LEDGE_NEAR
local step=perform_air_step(m,near and(AIR_STEP_CHECK_LEDGE_GRAB or 0)or 0)if step==AIR_STEP_GRABBED_LEDGE and ACT_LEDGE_GRAB~=nil then
G.flight=nil
set_mario_action(m,ACT_LEDGE_GRAB,0)return false
end
if step==AIR_STEP_LANDED and d<f.arrive+G.HOOK_WALL_NEAR then
G.flight=nil
set_mario_action(m,ACT_FREEFALL_LAND,0)return false
end
if(step==AIR_STEP_HIT_WALL and d<f.arrive+G.HOOK_WALL_NEAR)or step==AIR_STEP_HIT_LAVA_WALL then
G.land(m)return false
end
return false
end
function G.ride(m,f)if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then
local o=f.obj
G.flight=nil
m.vel.y=42+math.max(0,(o~=nil and o.oVelY)or 0)m.forwardVel=16
set_mario_action(m,ACT_JUMP,0)return false
end
if OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED)or f.frames>G.HOOK_RIDE_MOST then
G.flight=nil
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
set_mario_action(m,ACT_FREEFALL,0)return false
end
m.pos.x,m.pos.y,m.pos.z=G.window_point(m,f.x,f.y,f.z,true)m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_HANG_ON_OWL or MARIO_ANIM_HANG_ON_CEILING or 0)return false
end
function G.land(m)
local f=G.flight
G.flight=nil
local ba=rawget(_G,"ACT_START_HANGING")if f~=nil and f.hang and type(ba)=="number"then
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
set_mario_action(m,ba,0)return true
end
if f~=nil and f.ceiling then
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
set_mario_action(m,ACT_FREEFALL,0)return true
end
m.vel.y=G.HOOK_HOP
m.forwardVel=8
set_mario_action(m,ACT_FREEFALL,0)if f~=nil and f.wallN~=nil and f.obj==nil then
local cr=math.sqrt(f.wallN.x*f.wallN.x+f.wallN.z*f.wallN.z)if cr>0.01 then
G.wallKick={nx=f.wallN.x/cr,nz=f.wallN.z/cr,px=f.wallN.px,pz=f.wallN.pz,frames=0}end
end
return true
end
G.WALL_KICK_REACH=80
G.WALL_KICK_FRAMES=45
G.wallKick=nil
function G.wall_kick_step(m)
local k=G.wallKick
if k==nil or m==nil then return false end
k.frames=k.frames+1
local cs=m.action==ACT_FREEFALL or m.action==ACT_JUMP
or m.action==ACT_DOUBLE_JUMP or m.action==ACT_WALL_KICK_AIR
if not cs or k.frames>G.WALL_KICK_FRAMES then
G.wallKick=nil
return false
end
local away=(m.pos.x-k.px)*k.nx+(m.pos.z-k.pz)*k.nz
if away>G.WALL_KICK_REACH or away<-10 then return false end
if not OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then return false end
G.wallKick=nil
m.faceAngle.y=OF.util.optional("atan2s",m.faceAngle.y,k.nz,k.nx)or m.faceAngle.y
m.vel.y=52
set_mario_action(m,ACT_WALL_KICK_AIR,0)return true
end
if G.ACT_HOOK~=nil then
at_load("hook_mario_action",G.ACT_HOOK,{every_frame=G.act_hook})end
G.HOOK_RIDE_MOST=300
function G.on_object(o,x,y,z)if o==nil or o.oPosX==nil then return nil end
local yaw=(o.oFaceAngleYaw or 0)*math.pi/0x8000
local dx,dy,dz=x-o.oPosX,y-o.oPosY,z-o.oPosZ
local c,sn=math.cos(-yaw),math.sin(-yaw)return{obj=o,ox=dx*c+dz*sn,oy=dy,oz=-dx*sn+dz*c}end
function G.object_point(f)
local o=f~=nil and f.obj or nil
if o==nil or(o.activeFlags or 0)==0 then return nil end
local yaw=(o.oFaceAngleYaw or 0)*math.pi/0x8000
local c,gs=math.cos(yaw),math.sin(yaw)return o.oPosX+f.ox*c+f.oz*gs,o.oPosY+f.oy,o.oPosZ-f.ox*gs+f.oz*c
end
function G.fly(m,x,y,z,dg,dh)if m==nil or G.ACT_HOOK==nil then return false end
local d=m.pos~=nil and aa(m.pos.x,m.pos.y,m.pos.z,x,y,z)or 0
local speed=math.max(G.HOOK_SPEED,math.min(G.HOOK_SPEED_MAX,d/G.HOOK_FLIGHT))G.flight={x=x,y=y,z=z,frames=0,arrive=dg or G.HOOK_ARRIVE,speed=speed,limit=math.min(G.HOOK_MAX_FRAMES,math.ceil(d/speed)+G.HOOK_SPARE)}if dh~=nil and dh.follow~=nil then G.flight.limit=G.HOOK_MAX_FRAMES end
for k,v in pairs(dh or{})do G.flight[k]=v end
set_mario_action(m,G.ACT_HOOK,0)return true
end
local function bs(gt,gu,gv,gw,gx,gy,gz,py,gA)
local t=(gz-gt)*gw+(py-gu)*gx+(gA-gv)*gy
local h8,h9,ia=gt+gw*t,gu+gx*t,gv+gy*t
return t,math.sqrt((gz-h8)^2+(gA-ia)^2),math.abs(py-h9)end
G.HOOK_CATCH_HIGH=250
function G.player_on_line(e6,e7,e8,yaw,e9,fa,gB,gC)if fa==nil then fa,gB,gC=sins(yaw),0,coss(yaw)end
local me=mine()
local best,bl=nil,nil
for fc=1,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[fc]
local ec=gNetworkPlayers[fc]if m~=nil and m.pos~=nil and ec~=nil and ec.connected
and ec.globalIndex~=me and P(fc)then
local gD,py,gE=T(m)
local t,across,high=bs(e6,e7,e8,fa,gB,gC,gD,py,gE)if t>0 and t<=e9 and(bl==nil or t<bl)and across<G.HOOK_CATCH and high<G.HOOK_CATCH_HIGH
and G.cast(e6,e7,e8,(gD-e6)*0.95,(py-e7)*0.95,(gE-e8)*0.95)==nil then
best,bl=ec.globalIndex,t
end
end
end
return best,bl
end
function G.pole_on_line(gF,ib,gG,ed,ic,ee,fd)if obj_get_first==nil or OBJ_LIST_POLELIKE==nil then return nil end
local best,bn,cC=nil,nil,nil
local o=obj_get_first(OBJ_LIST_POLELIKE)
local guard=0
while o~=nil and guard<256 do
guard=guard+1
if o.activeFlags~=0 and o.oInteractType==INTERACT_POLE then
local di=ed*ed+ee*ee
local t,across=-1,math.huge
if di>0.000001 then
t=((o.oPosX-gF)*ed+(o.oPosZ-gG)*ee)/di
local ie,ig=gF+ed*t,gG+ee*t
across=math.sqrt((o.oPosX-ie)^2+(o.oPosZ-ig)^2)end
local y=ib+ic*t
local bottom=(o.oPosY or 0)-(o.hitboxDownOffset or 0)
local top=bottom+(o.hitboxHeight or 0)if t>0 and t<=fd and(bn==nil or t<bn)and across<(o.hitboxRadius or 0)+G.HOOK_POLE_MARGIN
and y>=bottom and y<=top then
best,bn,cC=o,t,y
end
end
o=obj_get_next(o)end
return best,bn,cC
end
local aA=nil
function G.item_on_line(ih,ii,ij,ik,il,im,fe)if obj_get_first_with_behavior_id==nil then return nil end
if aA==nil then
aA={}for _,name in ipairs(G.ITEM_KINDS)do
if type(_G[name])=="number"then table.insert(aA,_G[name])end
end
end
local best,bo=nil,nil
for _,kind in ipairs(aA)do
local o=obj_get_first_with_behavior_id(kind)while o~=nil do
if o.activeFlags~=0 then
local t,across,high=bs(ih,ii,ij,ik,il,im,o.oPosX or 0,o.oPosY or 0,o.oPosZ or 0)if t>0 and t<=fe and(bo==nil or t<bo)and math.sqrt(across*across+high*high)<G.HOOK_ITEM_CATCH then
best,bo=o,t
end
end
o=obj_get_next_with_same_behavior_id(o)end
end
return best,bo
end
function G.hook_reach(ct)if type(ct)=="table"then
local n=tonumber(ct.reach)or G.HOOK_REACH[1]return math.max(100,math.min(n,G.HOOK_REACH[1]))end
return G.HOOK_REACH[ct or 1]or G.HOOK_REACH[1]end
function G.fire_hook(m,ff)if m==nil or m.pos==nil then return false end
if G.flight~=nil then return false,"Already on the chain."end
local aE=G.hook_reach(ff)
local sx,sy,sz,cZ,dj,c_=G.aim(m,aE)
local yaw=OF.util.optional("atan2s",m.faceAngle.y,c_,cZ)or m.faceAngle.y
aE=aE+G.HOOK_SLACK
local dx,dy,dz=cZ*aE,dj*aE,c_*aE
local U=G.cast(sx,sy,sz,dx,dy,dz)
local aQ=aE
if U~=nil then aQ=aa(sx,sy,sz,U.x,U.y,U.z)end
local aI,bQ=G.player_on_line(sx,sy,sz,yaw,aQ,cZ,dj,c_)
local bt,cD,cE=G.pole_on_line(sx,sy,sz,cZ,dj,c_,aQ)
local bu,cF=G.item_on_line(sx,sy,sz,cZ,dj,c_,aQ)
local a6=math.min(bQ or math.huge,cD or math.huge,cF or math.huge)if aI~=nil and bQ==a6 then
local eE=OF.util.local_from_global(aI)if not G.stands_down(eE,G.HOOK)then
local ef=gMarioStates[eE]
local vx,io,vz=T(ef)O(G.KIND_TIP,G.MODEL_TIP,vx,io,vz,yaw,aI+1)
OF.sounds.play(SOUND_ACTION_SPIN)if G.pvp_allowed()then
G.send({k="pull",v=aI})else
G.fly(m,ef.pos.x,ef.pos.y,ef.pos.z,G.HOOK_ARRIVE_PLAYER,{follow=aI})end
return true
end
end
if bt~=nil and cD==a6 then
O(G.KIND_TIP,G.MODEL_TIP,bt.oPosX,cE,bt.oPosZ,yaw,0)G.fly(m,bt.oPosX,cE-G.HOOK_CHEST,bt.oPosZ,G.HOOK_ARRIVE_POLE,{pole=true})
OF.sounds.play(SOUND_ACTION_SPIN)return true
end
if bu~=nil and cF==a6 then
local dl=O(G.KIND_TIP,G.MODEL_TIP,bu.oPosX,bu.oPosY,bu.oPosZ,yaw,0,true)if dl~=nil and G.live[dl]~=nil then G.live[dl].reel=bu end
OF.sounds.play(SOUND_ACTION_SPIN)return true
end
local kind=G.hook_kind(U)if kind=="wall"then
local fg,fh,fi=U.x+U.nx*30,U.y+U.ny*30,U.z+U.nz*30
O(G.KIND_TIP,G.MODEL_TIP,fg,fh,fi,yaw,0)
local eF=G.on_object(U.obj,fg,fh-G.HOOK_CHEST,fi)or{}eF.wallN={x=U.nx,z=U.nz,px=U.x,pz=U.z}G.fly(m,fg,fh-G.HOOK_CHEST,fi,nil,eF)
OF.sounds.play(SOUND_ACTION_SPIN)return true
elseif kind=="top"then
O(G.KIND_TIP,G.MODEL_TIP,U.x,U.y+10,U.z,yaw,0)
local eG=G.on_object(U.obj,U.x,U.y+G.HOOK_SKIM,U.z)or{}eG.onTop=true
G.fly(m,U.x,U.y+G.HOOK_SKIM,U.z,nil,eG)
OF.sounds.play(SOUND_ACTION_SPIN)return true
elseif kind~=nil then
O(G.KIND_TIP,G.MODEL_TIP,U.x,U.y-10,U.z,yaw,0)
local dm=G.on_object(U.obj,U.x,U.y-G.HOOK_HEAD,U.z)or{}dm.ceiling,dm.hang=true,kind=="hang"G.fly(m,U.x,U.y-G.HOOK_HEAD,U.z,G.HOOK_ARRIVE_CEIL,dm)
OF.sounds.play(SOUND_ACTION_SPIN)return true
end
local ip,iq,ir=sx+cZ*aQ,sy+dj*aQ,sz+c_*aQ
O(G.KIND_TIP,G.MODEL_TIP,ip,iq,ir,yaw,0,true)
OF.sounds.play(SOUND_GENERAL_METAL_POUND)return false,"Nothing to hook."end
function G.pulled(bZ)
local m=gMarioStates[0]if m==nil or m.pos==nil then return false end
local dn=OF.util.local_from_global(bZ)if dn==nil or dn==0 or not P(dn)then return false end
if G.stands_down(dn,G.HOOK)then return false end
if not G.pvp_allowed()then return false end
if G.clock-G.pulledAt<G.PULL_IMMUNE then return false end
local from=gMarioStates[dn]if from==nil or from.pos==nil then return false end
G.pulledAt=G.clock
return G.fly(m,from.pos.x,from.pos.y,from.pos.z,G.HOOK_ARRIVE_PLAYER)end
function G.set_chu(m)if m==nil or m.pos==nil then return false end
if G.one_alive(G.KIND_CHU)then return false,"One is still crawling."end
local yaw=m.faceAngle.y
local x=m.pos.x+sins(yaw)*G.CRAWLBOMB_AHEAD
local z=m.pos.z+coss(yaw)*G.CRAWLBOMB_AHEAD
local floor
if OF.util.on_planet()and OF.util.asks(OF.gravplanet,"up_at")then
local y
x,y,z=OF.util.lean_point(m.playerIndex or 0,x,m.pos.y,z)
local fj,fk,fl=OF.gravplanet.up_at(x,y,z)
local d=G.CRAWLBOMB_DROP
floor=G.cast(x+fj*100,y+fk*100,z+fl*100,-fj*d,-fk*d,-fl*d)if floor~=nil and not G.deadly(floor.type)then
local o=O(G.KIND_CHU,G.MODEL_CHU,floor.x+fj,floor.y+fk,floor.z+fl,yaw,0)if o~=nil then OF.sounds.play(SOUND_OBJ_BOBOMB_WALK)end
return o~=nil
end
elseif G.owner_frame(m.playerIndex or 0)~=0 then
local f=G.owner_frame(m.playerIndex or 0)
local iu,iv,iw=G.frame_vec(f,sins(yaw)*G.CRAWLBOMB_AHEAD,100,coss(yaw)*G.CRAWLBOMB_AHEAD)
local dx,dy,dz=G.frame_vec(f,0,-G.CRAWLBOMB_DROP,0)
local ix,iy,iz=G.frame_vec(f,0,1,0)floor=G.cast(m.pos.x+iu,m.pos.y+iv,m.pos.z+iw,dx,dy,dz)if floor~=nil and not G.deadly(floor.type)then
local o=O(G.KIND_CHU,G.MODEL_CHU,floor.x+ix,floor.y+iy,floor.z+iz,yaw,0)if o~=nil then OF.sounds.play(SOUND_OBJ_BOBOMB_WALK)end
return o~=nil
end
else
floor=G.cast(x,m.pos.y+100,z,0,-G.CRAWLBOMB_DROP,0)end
if floor==nil or G.deadly(floor.type)then
return false,"Nothing to set it down on."end
local o=O(G.KIND_CHU,G.MODEL_CHU,floor.x,floor.y+1,floor.z,yaw,0)if o~=nil then OF.sounds.play(SOUND_OBJ_BOBOMB_WALK)end
return o~=nil
end
G.nutAt=-9999
G.flashedAt=-9999
G.white=0
G.pop=0
G.popPeak=0
function G.nut_cooldown()if G.mode_hands(mine(),G.NUT)then return G.NUT_COOLDOWN_ROUND end
return G.NUT_COOLDOWN
end
function G.throw_nut(m,ag,cG)if m==nil or m.pos==nil then return false end
if G.clock-G.nutAt<G.nut_cooldown()then return false,"Too soon."end
ag=(type(ag)=="number"and ag>0)and ag or G.NUT_AHEAD
local eg,fm,eh=T(m)
local x,y,z
if cG==true and OF.util.asks(OF.shooter,"throw_aim")then
x,y,z=OF.shooter.throw_aim(m,ag)elseif cG==nil then
local _,_,_,iA,iB,iC=G.aim(m,ag)x,y,z=eg+iA*ag,fm+iB*ag,eh+iC*ag
end
if x==nil and OF.util.on_planet()and OF.util.asks(OF.gravplanet,"up_at")then
local yaw=m.faceAngle.y
x,y,z=OF.util.lean_point(m.playerIndex or 0,m.pos.x+sins(yaw)*ag,m.pos.y+20,m.pos.z+coss(yaw)*ag)
local gH,iD,iE,_,iF,iG,iH=OF.gravplanet.ground_point(x,y,z)if gH~=nil then x,y,z=gH+iF*20,iD+iG*20,iE+iH*20 end
end
if x==nil then
local yaw=m.faceAngle.y
x,y,z=eg+sins(yaw)*ag,m.pos.y+20,eh+coss(yaw)*ag
local ground=G.cast(x,y,z,0,-G.CRAWLBOMB_DROP,0)if ground~=nil then y=ground.y+20 end
end
local cH=G.cast(eg,fm,eh,x-eg,y-fm,z-eh)if cH~=nil then x,y,z=cH.x,cH.y+10,cH.z end
G.nutAt=G.clock
G.land_nut(mine(),x,y,z)G.send({k="nut",x=math.floor(x),y=math.floor(y),z=math.floor(z)})return true
end
G.fuses={}
function G.land_nut(aW,x,y,z)
local fo=OF.util.local_from_global(aW)if fo==nil or not P(fo)then return false end
if#G.fuses>=G.NUT_FUSES_MOST then
local first=table.remove(G.fuses,1)G.fuse_out(first)end
local aR={from=aW,x=x,y=y,z=z,left=G.NUT_FUSE}
local model,size,ei=G.bang_model()aR.size,aR.pulse=size,ei
if type(id_bhvStaticObject)=="number"and type(model)=="number"then
aR.o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(o)
OF.util.optional("obj_scale",nil,o,size)end)end
if G.nut_flight(aR,fo)then
if OF.util.asks(OF.sounds,"play_from")and type(SOUND_ACTION_THROW)=="number"then
OF.sounds.play_from(aR.o,SOUND_ACTION_THROW)end
elseif OF.util.asks(OF.sounds,"play_from")then
OF.sounds.play_from(aR.o,SOUND_AIR_BOBOMB_LIT_FUSE)end
table.insert(G.fuses,aR)return true
end
G.NUT_FLY_SPEED,G.NUT_FLY_MIN,G.NUT_FLY_MOST=55,8,26
G.NUT_FLY_SPIN=0x1400
function G.nut_hand(gI)
local m=gMarioStates[gI]if m==nil or m.pos==nil then return nil end
if gI==0 and OF.util.asks(OF.shooter,"fp_hand")then
local gJ,iI,iJ=OF.shooter.fp_hand(m)if gJ~=nil then return gJ,iI,iJ end
end
local hx=OF.util.optional("get_hand_foot_pos_x",nil,m,0)
local gK=OF.util.optional("get_hand_foot_pos_y",nil,m,0)
local hz=OF.util.optional("get_hand_foot_pos_z",nil,m,0)if type(hx)=="number"and type(gK)=="number"and type(hz)=="number"and math.abs(hx-m.pos.x)+math.abs(hz-m.pos.z)<300 then
return hx,gK,hz
end
return T(m)end
function G.nut_flight(bw,iK)
local fp,gL,gM=G.nut_hand(iK)if fp==nil then return false end
local dx,dy,dz=bw.x-fp,bw.y-gL,bw.z-gM
local dp=math.sqrt(dx*dx+dy*dy+dz*dz)if dp<60 then return false end
local n=math.floor(OF.util.clamp(dp/G.NUT_FLY_SPEED,G.NUT_FLY_MIN,G.NUT_FLY_MOST)+0.5)bw.fly={sx=fp,sy=gL,sz=gM,n=n,t=0,arc=OF.util.clamp(math.sqrt(dx*dx+dz*dz)*0.16,30,240),yaw=math.floor(math.atan(dx,dz)*0x8000/math.pi)&0xFFFF}G.nut_fly_step(bw,0)return true
end
function G.nut_fly_step(bx,t)
local f=bx.fly
if f==nil then return false end
local u=math.min(1,t/f.n)
local x=f.sx+(bx.x-f.sx)*u
local y=f.sy+(bx.y-f.sy)*u
local z=f.sz+(bx.z-f.sz)*u
local gN,gO,gP=0,1,0
if OF.util.on_planet()and OF.util.asks(OF.gravplanet,"up_at")then gN,gO,gP=OF.gravplanet.up_at(x,y,z)end
local cu=f.arc*4*u*(1-u)x,y,z=x+gN*cu,y+gO*cu,z+gP*cu
local o=bx.o
if OF.util.owns(o)then
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oMoveAngleYaw=f.yaw,f.yaw
o.oFaceAnglePitch=u<1 and((t*G.NUT_FLY_SPIN)&0xFFFF)or 0
local ca=o.header~=nil and o.header.gfx or nil
if ca~=nil and ca.pos~=nil then ca.pos.x,ca.pos.y,ca.pos.z=x,y,z end
end
return u<1
end
function G.fuse_out(aS)if OF.util.owns(aS.o)then
OF.util.optional("obj_mark_for_deletion",nil,aS.o)end
aS.o=nil
return G.flash(aS.from,aS.x,aS.y,aS.z)end
function G.fuse_tick()
local index=1
while index<=#G.fuses do
local ab=G.fuses[index]if ab.fly~=nil then
ab.fly.t=ab.fly.t+1
if not G.nut_fly_step(ab,ab.fly.t)then
ab.fly=nil
if OF.util.asks(OF.sounds,"play_from")then
OF.sounds.play_from(ab.o,SOUND_ACTION_METAL_LANDING or SOUND_AIR_BOBOMB_LIT_FUSE)end
end
else
ab.left=ab.left-1
end
if ab.fly~=nil then
index=index+1
elseif ab.left<=0 then
table.remove(G.fuses,index)G.fuse_out(ab)else
local beat=ab.left%G.NUT_FUSE_BEAT==0
if OF.util.owns(ab.o)then
OF.util.optional("obj_scale",nil,ab.o,beat and(ab.pulse or G.NUT_FUSE_PULSE)or(ab.size or G.NUT_FUSE_SCALE))end
if beat then
OF.slots.spawn_non_sync(id_bhvSparkle or id_bhvSparkleSpawn,_G[G.MODEL_FLASH],ab.x,ab.y+20,ab.z,nil)if OF.util.asks(OF.sounds,"play_from")then OF.sounds.play_from(ab.o,SOUND_AIR_BOBOMB_LIT_FUSE)end
end
index=index+1
end
end
end
G.EARS={path="sound/of_tinnitus.ogg",frames=96,duck=35,least=0.15}G.ears={left=0,k=0,ducked=false}
function G.ring_ears(k)k=OF.util.clamp(tonumber(k)or 0,0,1)
local E,c0=G.EARS,G.ears
if k<E.least then return false end
if c0.left>0 and k<=c0.k then return false end
c0.k,c0.left=k,math.floor(E.frames*(0.4+0.6*k))if G.earsSample==nil then
local ok,h=false,nil
if type(audio_sample_load)=="function"then ok,h=pcall(audio_sample_load,E.path)end
G.earsSample=(ok and h)or false
end
local m=gMarioStates[0]
local at=(gLakituState~=nil and gLakituState.pos~=nil)and gLakituState.pos or(m~=nil and m.pos or nil)if G.earsSample and type(audio_sample_play)=="function"and at~=nil then
pcall(audio_sample_play,G.earsSample,{x=at.x,y=at.y,z=at.z},k)end
if not c0.ducked and type(seq_player_lower_volume)=="function"then
pcall(seq_player_lower_volume,SEQ_PLAYER_LEVEL or 0,8,E.duck)c0.ducked=true
end
return true
end
function G.ears_tick(now)
local cb=G.ears
if cb.left>0 then cb.left=cb.left-1 end
if(cb.left<=0 or now==true)and cb.ducked then
if type(seq_player_unlower_volume)=="function"then pcall(seq_player_unlower_volume,SEQ_PLAYER_LEVEL or 0,40)end
cb.ducked=false
end
if now==true then cb.left,cb.k=0,0 end
end
function G.flash(aX,x,y,z)
local c1=OF.util.local_from_global(aX)if c1==nil or not P(c1)then return false end
OF.slots.spawn_non_sync(id_bhvSparkleSpawn or id_bhvSparkle,_G[G.MODEL_FLASH],x,y,z,nil)
OF.sounds.play(SOUND_GENERAL_BOWSER_BOMB_EXPLOSION or SOUND_OBJ_BULLY_EXPLODE)
local m=gMarioStates[0]if m==nil or m.pos==nil then return false end
if c1~=0 and G.stands_down(c1,G.NUT)then return false end
local bb=G.mode_hands(aX,G.NUT)
local bd=G.mode_hands(mine(),G.NUT)if c1~=0 and bb and not bd then return false end
local fq,hy,fs=T(m)
local d=aa(fq,hy,fs,x,y,z)if d>math.max(G.NUT_FLASH_RADIUS,G.NUT_POP_RADIUS)then return false end
if G.cast(fq,hy,fs,(x-fq)*0.95,(y-hy)*0.95,(z-fs)*0.95)~=nil then
return false
end
local out={x=0,y=0,z=0}
local dq=OF.util.optional("djui_hud_world_pos_to_screen_pos",false,{x=x,y=y,z=z},out)==true
if dq and d<=G.NUT_FLASH_RADIUS then
G.white=G.NUT_WHITE
G.ring_ears(1)elseif d<=G.NUT_POP_RADIUS then
local cv=G.NUT_POP_PEAK*(1-d/G.NUT_POP_RADIUS)*G.NUT_POP_AWAY
if G.pop<=0 or cv>G.popPeak then G.popPeak=cv end
G.pop=G.NUT_POP
G.ring_ears(cv/G.NUT_POP_PEAK)end
if c1==0 or d>G.NUT_RADIUS then return false end
if G.clock-G.flashedAt<G.NUT_IMMUNE then return false end
if not(bb and bd)and not G.pvp_allowed()then return false end
G.flashedAt=G.clock
if OF.util.asks(OF.powerups,"freeze")then
OF.powerups.freeze(m,G.NUT_STUN/OF.powerups.FREEZE_FRAMES)end
return true
end
function G.white_alpha()
local a=0
if G.white>0 then
a=math.min(255,math.floor(255*G.white/G.NUT_FADE))end
if G.pop>0 then
a=math.max(a,math.floor(255*G.popPeak*G.pop/G.NUT_POP))end
return a
end
function G.draw_white()
local a=G.white_alpha()if a<=0 then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
OF.util.rect(0,0,djui_hud_get_screen_width(),djui_hud_get_screen_height(),255,255,255,a)return true
end
function G.swing_boomerang(m)if m==nil or m.pos==nil then return false end
if not OF.util.asks(OF.throws,"start")then return G.throw_boomerang(m)end
if G.one_alive(G.KIND_BOOM)then return false,"It is still out."end
return OF.throws.start(m,"boom","boom",function(at)return G.throw_boomerang(m,at)end)end
local aB=nil
function G.boom_model()if aB==nil then
aB=G.MODEL_BOOM
if OF.util.optional("mod_file_exists",false,"actors/"..G.GEO_BOOM..".bin")then
local id=OF.util.optional("smlua_model_util_get_id",nil,G.GEO_BOOM)if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then aB=id end
end
end
return aB
end
function G.throw_boomerang(m,at)if m==nil or m.pos==nil then return false end
if G.one_alive(G.KIND_BOOM)then return false,"It is still out."end
local _,_,_,dr,ft,dt=G.aim(m,G.BOOM_SPEED*G.BOOM_OUT)
local yaw=OF.util.optional("atan2s",m.faceAngle.y,dt,dr)or m.faceAngle.y
local du=math.sqrt(dr*dr+dt*dt)
local climb=du>0.001 and G.BOOM_SPEED*ft/du or 0
climb=math.max(-G.BOOM_SPEED,math.min(G.BOOM_SPEED,climb))
local target,b_=0,nil
for fu=1,(MAX_PLAYERS or 16)-1 do
local them=gMarioStates[fu]
local fv=gNetworkPlayers[fu]if them~=nil and them.pos~=nil and fv~=nil and fv.connected
and P(fu)then
local d=aa(m.pos.x,m.pos.y,m.pos.z,them.pos.x,them.pos.y,them.pos.z)
local at=OF.util.optional("atan2s",0,them.pos.z-m.pos.z,them.pos.x-m.pos.x)or 0
local off=math.abs(((at-yaw+0x8000)%0x10000)-0x8000)if d<G.BOOM_SPEED*G.BOOM_OUT and off<G.BOOM_CONE
and(b_==nil or d<b_)then
target,b_=fv.globalIndex+1,d
end
end
end
local ej,by,ek=m.pos.x+sins(yaw)*30,m.pos.y+G.HOOK_CHEST,m.pos.z+coss(yaw)*30
if OF.util.on_planet()and OF.util.asks(OF.gravplanet,"body_up")then
local iL,iM,iN=OF.gravplanet.body_up(m.playerIndex or 0)ej=m.pos.x+iL*G.HOOK_CHEST+dr*30
by=m.pos.y+iM*G.HOOK_CHEST+ft*30
ek=m.pos.z+iN*G.HOOK_CHEST+dt*30
elseif G.owner_frame(m.playerIndex or 0)~=0 then
local iO,iP,iQ=G.frame_vec(G.owner_frame(m.playerIndex or 0),0,1,0)ej=m.pos.x+iO*G.HOOK_CHEST+dr*30
by=m.pos.y+iP*G.HOOK_CHEST+ft*30
ek=m.pos.z+iQ*G.HOOK_CHEST+dt*30
end
if type(at)=="table"and at.x~=nil then ej,by,ek=at.x,at.y,at.z end
local o=O(G.KIND_BOOM,G.boom_model(),ej,by,ek,yaw,target,nil,climb)if o~=nil then OF.sounds.play(SOUND_ACTION_THROW)end
return o~=nil
end
G.JAR="jar"G.CHOMP="chomp"G.BOOTS="boots"G.KIND_CHOMP=4
G.KIND_FLAIL=5
G.ROW_OF.jar="suctionjar"G.ROW_OF.chomp="chompchain"G.ROW_OF.boots="dashboots"G.JAR_REACH=900
G.JAR_CONE=0x1555
G.JAR_PULL=28
G.JAR_MOUTH=120
G.JAR_AHEAD=100
G.JAR_HOLD=60
G.JAR_IMMUNE=90
G.JAR_WALK=10
G.JAR_TURN=0x400
G.JAR_CHARGE={60,120}G.JAR_BLOW=8
G.JAR_RECOIL=-20
G.JAR_SPIT=70
G.JAR_SPIT_UP=32
G.JAR_GUST=30
G.JAR_GUST_UP=20
G.JAR_GUST_MORE=14
G.JAR_SUCK=0
G.JAR_BLOWING=1
G.JAR_SINK=-8
G.JAR_FLOAT=1.5
G.JAR_BLOW_UP=12
G.JAR_PUFF_EVERY=3
G.JAR_PUFF_SPEED=36
G.JAR_PUFFS=10
G.JAR_BURST=8
G.JAR_PUFF_LIFE=24
G.JAR_MODEL_RADIUS=22
G.JAR_WIND_UNIT=100
G.MODEL_PUFF="E_MODEL_WHITE_PARTICLE_SMALL"G.PUFF_SCALE=1.6
G.KIND_PUFF=7
G.CHOMP_ORBIT=250
G.CHOMP_SPIN=0x0C00
G.CHOMP_HIT=160
G.CHOMP_IMMUNE=60
G.CHOMP_SLOW=19
G.CHOMP_SPEED=60
G.CHOMP_LIFT=5
G.CHOMP_FLOAT=0.5
G.CHOMP_FALL=5.5
G.CHOMP_FALL_MOST=150
G.CHOMP_OUT=20
G.CHOMP_HOME=30
G.CHOMP_KNOCK=-36
G.CHOMP_KNOCK_UP=30
G.CHOMP_THROWN_KNOCK=-52
G.CHOMP_THROWN_UP=42
G.CHOMP_SCALE=0.6
G.MODEL_CHOMP="E_MODEL_CHAIN_CHOMP"G.DASH_CHARGE=15
G.DASH_SPEED=64
G.DASH_MOST=150
G.DASH_BONK=-16
G.DASH_TREE=300
G.DASH_TREE_REST=1800
G.DASH_CHARGING=0
G.DASH_RUNNING=1
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}table.insert(OF.SLOT_NEEDS,function()return{_G[G.MODEL_CHOMP]}end)if G.ACT_JAR==nil and type(ACT_GROUP_MOVING)=="number"and type(ACT_FLAG_MOVING)=="number"then
G.ACT_JAR=at_load("allocate_shared_action",ACT_GROUP_MOVING|ACT_FLAG_MOVING)end
if G.ACT_JAR_AIR==nil and type(ACT_GROUP_AIRBORNE)=="number"and type(ACT_FLAG_AIR)=="number"then
G.ACT_JAR_AIR=at_load("allocate_shared_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR)end
if G.ACT_JARRED==nil and type(ACT_GROUP_AIRBORNE)=="number"and type(ACT_FLAG_AIR)=="number"then
G.ACT_JARRED=at_load("allocate_shared_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR)end
if G.ACT_DASH==nil and type(ACT_GROUP_MOVING)=="number"and type(ACT_FLAG_MOVING)=="number"and type(ACT_FLAG_ATTACKING)=="number"then
G.ACT_DASH=at_load("allocate_mario_action",ACT_GROUP_MOVING|ACT_FLAG_MOVING|ACT_FLAG_ATTACKING)end
function G.still_mine(tool)return G.may_use(mine(),tool)end
function G.may_move_me(m,aJ,tool)if m==nil or aJ==nil or aJ==0 then return false end
if not P(aJ)then return false end
local gQ=gNetworkPlayers[aJ]if gQ==nil or not G.may_use(gQ.globalIndex,tool)then return false end
if G.stands_down(aJ,tool)then return false end
if not G.pvp_allowed()then return false end
if OF.util.asks(OF.powerups,"ball_may_touch")and not OF.powerups.ball_may_touch(m)then
return false
end
return true
end
function G.mouth_of(them)
local yaw=them.faceAngle.y
return them.pos.x+sins(yaw)*G.JAR_AHEAD,them.pos.y+G.HOOK_CHEST,them.pos.z+coss(yaw)*G.JAR_AHEAD
end
function G.in_cone(them,gR,py,gS,el,fw)
local iR,iS,iT=G.mouth_of(them)
local d=aa(iR,iS,iT,gR,py,gS)if d>(el or G.JAR_REACH)then return nil end
if d<G.JAR_MOUTH then return d end
local at=OF.util.optional("atan2s",0,gS-them.pos.z,gR-them.pos.x)or 0
local off=math.abs(((at-them.faceAngle.y+0x8000)%0x10000)-0x8000)if off>(fw or G.JAR_CONE)then return nil end
return d
end
local function bf(cI)if cI>=G.JAR_CHARGE[2]then return 2 end
if cI>=G.JAR_CHARGE[1]then return 1 end
return 0
end
G.charge_of=bf
function G.is_jar(bz)return bz~=nil and(bz==G.ACT_JAR or bz==G.ACT_JAR_AIR)end
function G.start_jar(m)if m==nil or G.ACT_JAR==nil then return false end
local eH=type(ACT_FLAG_AIR)=="number"and OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)if eH and G.ACT_JAR_AIR==nil then return false,"The jar needs the ground."end
set_mario_action(m,eH and G.ACT_JAR_AIR or G.ACT_JAR,0)m.actionState=G.JAR_SUCK
m.actionTimer=0
m.actionArg=0
OF.sounds.play(SOUND_AIR_BLOW_WIND)return true
end
function G.jar_coins(m)if obj_get_first_with_behavior_id==nil then return 0 end
local gT,gU,gV=G.mouth_of(m)
local moved=0
for _,kind in ipairs(G.fetch_kinds())do
local coin=obj_get_first_with_behavior_id(kind)while coin~=nil do
local d=G.fetchable(coin)and G.in_cone(m,coin.oPosX or 0,coin.oPosY or 0,coin.oPosZ or 0)or nil
if d~=nil and d>1 then
local k=math.min(G.JAR_PULL,d)/d
coin.oPosX=coin.oPosX+(gT-coin.oPosX)*k
coin.oPosY=coin.oPosY+(gU-coin.oPosY)*k
coin.oPosZ=coin.oPosZ+(gV-coin.oPosZ)*k
coin.oVelY=0
moved=moved+1
end
coin=obj_get_next_with_same_behavior_id(coin)end
end
moved=moved+G.jar_enemies(m,gT,gU,gV)return moved
end
function G.jar_enemies(m,iU,iV,iW)if not OF.util.asks(OF.powerups,"each_enemy")then return 0 end
if G.stands_down(0,G.JAR)then return 0 end
local aK=0
OF.powerups.each_enemy(function(o)if OF.powerups.is_boss(o)or not OF.powerups.may_hit_enemy(o)then return end
if(tonumber(o.hitboxRadius)or 0)>G.JAR_ENEMY_MOST
or(tonumber(o.hitboxHeight)or 0)>G.JAR_ENEMY_MOST then
return
end
if(tonumber(o.oHeldState)or 0)~=0 then return end
if G.jarHeld[o]~=nil then return end
local d=G.in_cone(m,o.oPosX or 0,o.oPosY or 0,o.oPosZ or 0)if d==nil then return end
if d<=G.JAR_MOUTH then
G.jarHeld[o]={t=0}aK=aK+1
return
end
local k=math.min(G.JAR_PULL,d)/d
o.oPosX=o.oPosX+(iU-o.oPosX)*k
o.oPosY=o.oPosY+(iV-o.oPosY)*k
o.oPosZ=o.oPosZ+(iW-o.oPosZ)*k
aK=aK+1
end)return aK
end
G.jarHeld=G.jarHeld or{}
function G.jar_hold_enemies(m)if next(G.jarHeld)==nil then return 0 end
local gW,gX,gY=G.mouth_of(m)
local bg=G.jarProps~=nil and G.jarProps[m.playerIndex or 0]or nil
if bg~=nil and bg.mouthX~=nil then
gW,gX,gY=bg.mouthX-bg.fx*10,bg.mouthY-bg.fy*10+20,bg.mouthZ-bg.fz*10
end
local n=0
for o,fB in pairs(G.jarHeld)do
if o.activeFlags==0 then
G.jarHeld[o]=nil
else
fB.t=fB.t+1
o.oPosX,o.oPosY,o.oPosZ=gW,gX-20,gY
o.oVelY,o.oForwardVel=0,0
o.oIntangibleTimer=2
n=n+1
if fB.t>G.JAR_HOLD then G.jar_spit_enemies(m,0,o)end
end
end
return n
end
function G.jar_spit_enemies(m,dv,only)
local n=0
local yaw=(m~=nil and m.faceAngle~=nil)and m.faceAngle.y or 0
for o,_ in pairs(G.jarHeld)do
if only==nil or o==only then
G.jarHeld[o]=nil
if o.activeFlags~=0 then
local more=(dv or 0)*G.JAR_GUST_MORE
o.oMoveAngleYaw=yaw
o.oFaceAngleYaw=yaw
o.oForwardVel=G.JAR_SPIT+more
o.oVelY=G.JAR_SPIT_UP
o.oVelX=sins(yaw)*o.oForwardVel
o.oVelZ=coss(yaw)*o.oForwardVel
o.oIntangibleTimer=10
n=n+1
end
end
end
return n
end
local function bA(m,gZ)if gZ then
local step=perform_air_step(m,0)if step==AIR_STEP_LANDED then
m.vel.y=0
set_mario_action(m,G.ACT_JAR,0)end
return true
end
if perform_ground_step(m)==GROUND_STEP_LEFT_GROUND then
if G.ACT_JAR_AIR==nil then
set_mario_action(m,ACT_FREEFALL,0)return false
end
set_mario_action(m,G.ACT_JAR_AIR,0)end
return true
end
function G.act_jar(m)
local aY=OF.act.of(m)==G.ACT_JAR_AIR
G.jar_puffs(m)G.jar_winds(m)if m.playerIndex~=nil and m.playerIndex~=0 then
if G.jar_look(m)==nil and not G.jar_clip_worn(m)then
OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_FIRST_PERSON or 0)end
if aY then perform_air_step(m,0)else perform_ground_step(m)end
return false
end
local cJ,cK,arg,cc=m.actionState,m.actionTimer,m.actionArg,OF.act.of(m)m.actionTimer=(m.actionTimer or 0)+1
if not G.still_mine(G.JAR)then
set_mario_action(m,aY and ACT_FREEFALL or ACT_IDLE,0)return false
end
if aY then
m.vel.y=math.max(G.JAR_SINK,(m.vel.y or 0)-G.JAR_FLOAT)end
if m.actionState==G.JAR_BLOWING then
local bh=m.actionTimer<=G.JAR_BLOW
mario_set_forward_vel(m,bh and G.JAR_RECOIL or 0)if aY and m.actionTimer==1 then m.vel.y=G.JAR_BLOW_UP end
local b0=bA(m,aY)if b0 and OF.act.of(m)~=cc and G.is_jar(OF.act.of(m))then
m.actionState,m.actionArg,m.actionTimer=cJ,arg,(cK or 0)+1
end
G.jar_look(m)
local done=m.actionTimer>=G.jar_blow_frames(m)if b0 and not bh and not aY and(OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)or OF.util.has_flag(m.input or 0,INPUT_NONZERO_ANALOG or 0x0001))then
done=true
end
if b0 and done then
mario_set_forward_vel(m,0)set_mario_action(m,OF.act.of(m)==G.ACT_JAR_AIR and ACT_FREEFALL or ACT_IDLE,0)end
return false
end
if G.b_refused()then
set_mario_action(m,aY and ACT_FREEFALL or ACT_IDLE,0)return false
end
local fC=G.use_down(m)if not fC then
m.actionArg=bf(m.actionTimer)m.actionState=G.JAR_BLOWING
m.actionTimer=0
OF.sounds.play(SOUND_AIR_BLOW_WIND)G.jar_spit_enemies(m,m.actionArg)return false
end
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then
set_mario_action(m,ACT_JUMP,0)return false
end
local dw=math.min(32,m.intendedMag or 0)if dw>1 then
m.faceAngle.y=OF.util.optional("approach_s16_symmetric",nil,m.faceAngle.y,m.intendedYaw or m.faceAngle.y,G.JAR_TURN)or m.faceAngle.y
end
mario_set_forward_vel(m,G.JAR_WALK*dw/32)if G.jar_look(m)==nil and not G.jar_clip_worn(m)then
OF.util.optional("set_mario_animation",nil,m,(dw>1 and not aY and MARIO_ANIM_TIPTOE or MARIO_ANIM_FIRST_PERSON)or 0)end
if not bA(m,aY)then return false end
if OF.act.of(m)~=cc and G.is_jar(OF.act.of(m))then
m.actionState,m.actionArg,m.actionTimer=cJ,arg,(cK or 0)+1
end
G.jar_coins(m)G.jar_hold_enemies(m)return false
end
function G.puffs_out(owner)
local n=0
for o,iX in pairs(G.live)do
if iX.kind==G.KIND_PUFF and(o.oBehParams or 0)-1==owner
and o.activeFlags~=0 then
n=n+1
end
end
return n
end
function G.jar_puffs(them)if them==nil or them.pos==nil or not G.is_jar(OF.act.of(them))then return 0 end
local bhv,model=G.BEHAVIOUR,_G[G.MODEL_PUFF]if type(bhv)~="number"or type(model)~="number"then return 0 end
local iY=them.playerIndex or 0
local g_=gNetworkPlayers[iY]
local owner=g_~=nil and g_.globalIndex or 0
local out=G.puffs_out(owner)
local yaw=them.faceAngle.y
local g0,g1,g2=G.mouth_of(them)
local made=0
local function dA(x,y,z,fD,turn)if out+made>=G.JAR_PUFFS+G.JAR_BURST then return end
local o=OF.slots.spawn_non_sync(bhv,model,x,y,z,function(p)p.oBehParams=owner+1
p.oBehParams2ndByte=G.KIND_PUFF
p.oAnimState=fD and 1 or 0
p.oMoveAngleYaw=(yaw+(turn or 0))%0x10000
p.oIntangibleTimer=-1
end)if o~=nil then
OF.util.optional("obj_scale",nil,o,G.PUFF_SCALE)ap(o)made=made+1
end
end
if them.actionState==G.JAR_BLOWING then
if(them.actionTimer or 0)<=1 then
for i=1,G.JAR_BURST do
local turn=math.floor((i-(G.JAR_BURST+1)/2)*G.JAR_CONE*2/G.JAR_BURST)dA(g0,g1,g2,true,turn)end
end
elseif(them.actionTimer or 0)%G.JAR_PUFF_EVERY==0 and out<G.JAR_PUFFS then
local turn=math.floor(((them.actionTimer or 0)*0x0F3D)%(G.JAR_CONE*2))-G.JAR_CONE
local a=(yaw+turn)%0x10000
local eI=G.JAR_REACH*0.8
dA(g0+sins(a)*eI,g1+((them.actionTimer or 0)%5-2)*30,g2+coss(a)*eI,false,0)end
return made
end
function G.puff_frame(o,aL)
local _,bR=ae(o)
local them=bR~=nil and gMarioStates[bR]or nil
local function done()return false end
if them==nil or them.pos==nil or aL.age>G.JAR_PUFF_LIFE then return done()end
if(o.oAnimState or 0)==1 then
aL.x=aL.x+sins(o.oMoveAngleYaw or 0)*G.JAR_PUFF_SPEED
aL.z=aL.z+coss(o.oMoveAngleYaw or 0)*G.JAR_PUFF_SPEED
else
if not G.is_jar(OF.act.of(them))then return done()end
local jx,jy,jz=G.jar_mouth_seen(them)
local d=aa(aL.x,aL.y,aL.z,jx,jy,jz)if d<=G.JAR_PUFF_SPEED then return done()end
local iZ,i_,i0=G.swirl(aL.x-jx,aL.y-jy,aL.z-jz,them.faceAngle.y,G.JAR_SWIRL)
local k=(d-G.JAR_PUFF_SPEED)/d
aL.x,aL.y,aL.z=jx+iZ*k,jy+i_*k,jz+i0*k
end
o.oPosX,o.oPosY,o.oPosZ=aL.x,aL.y,aL.z
return true
end
G.JAR_GEO="of_jar_geo"G.JAR_WIND_GEO="of_jar_wind_geo"G.JAR_SIZE={[0]=11,[1]=11,[2]=7,[3]=11,[4]=13}G.JAR_GRIP=6
G.JAR_GRIP_OF={[2]=22}G.JAR_LIP=27.5
G.JAR_CLIPS={suck="of_zl_jar_suck",walk="of_zl_jar_walk",air="of_zl_jar_air",blow="of_zl_jar_blow"}G.JAR_POP={0.35,0.7,1.02,1.08,1.04,1.0}G.JAR_PUT_AWAY_AT=13
G.JAR_PUT_AWAY=4
G.JAR_STRIDE=72
G.JAR_WINDS=8
G.JAR_WIND_EVERY=2
G.JAR_WIND_SPEED=42
G.KIND_WIND=8
G.JAR_SHRINK_MOST=0.35
G.JAR_SHRINK_HELD=0.12
G.JAR_GROW=8
G.jarProps=G.jarProps or{}G.shrunk=G.shrunk or{}
local av,aT,aM=false,nil,nil
function G.jar_models()if not av then
av=true
local function load(geo)if not OF.util.optional("mod_file_exists",false,"actors/"..geo..".bin")then return nil end
local id=OF.util.optional("smlua_model_util_get_id",nil,geo)if type(id)~="number"or id==E_MODEL_ERROR_MODEL then return nil end
return id
end
aT,aM=load(G.JAR_GEO),load(G.JAR_WIND_GEO)end
return aT,aM
end
function G.forget_jar_models()av,aT,aM=false,nil,nil end
function G.jar_size_for(i1)
local m=gMarioStates~=nil and gMarioStates[i1 or 0]or nil
local i2=m~=nil and m.character~=nil and tonumber(m.character.type)or 0
return G.JAR_SIZE[i2 or 0]or G.JAR_SIZE[0]end
function G.jar_clip(m,cL)
local A=OF.anim
local name
if m.actionState==G.JAR_BLOWING then
name=G.JAR_CLIPS.blow
elseif OF.act.of(m)==G.ACT_JAR_AIR then
name=G.JAR_CLIPS.air
elseif math.abs(m.forwardVel or 0)>1 then
name=G.JAR_CLIPS.walk
else
name=G.JAR_CLIPS.suck
end
local row=A~=nil and A.CLIPS~=nil and A.CLIPS[A.cut_for(m,name)]or nil
if row==nil then return name,0,nil end
local n=row.frames
local f
if name==G.JAR_CLIPS.blow then
f=math.min(m.actionTimer or 0,n-1)elseif name==G.JAR_CLIPS.walk then
cL.phase=((cL.phase or 0)+math.abs(m.forwardVel or 0)/G.JAR_STRIDE*n)%n
f=math.floor(cL.phase)else
f=(cL.age or 0)%n
end
return name,f,row
end
function G.jar_look(m)if m==nil or m.pos==nil then return nil end
local fE=m.playerIndex or 0
local aj=G.jarProps[fE]if aj==nil then
aj={age=0}G.jarProps[fE]=aj
end
aj.age=aj.age+1
local A,fX=OF.anim,OF.throws
if A==nil or type(A.wear)~="function"or fX==nil or type(fX.hand_world)~="function"then
return nil
end
local name,f,row=G.jar_clip(m,aj)if row==nil then return nil end
A.wear(m,name,f)if type(A.dress)=="function"then A.dress(m,row,f)end
local g3=m.character~=nil and tonumber(m.character.type)or 0
local list=row.fists~=nil and row.fists[(g3 or 0)+1]or nil
if(list==nil or list[1]==nil)and row.fists~=nil then
for _,l in ipairs(row.fists)do
if l[1]~=nil then list=l break end
end
end
local h=list~=nil and list[f+1]or nil
if h==nil then return nil end
local rx,ry,rz=fX.hand_world(m,{h[1],h[2],h[3]})
local i3,i4,i5=fX.hand_world(m,{h[4],h[5],h[6]})
local jF,i6,ez=fX.body_axes(m)
local r=G.jar_size_for(fE)
local k=G.JAR_POP[math.min(aj.age,#G.JAR_POP)]if m.actionState==G.JAR_BLOWING and f>G.JAR_PUT_AWAY_AT then
k=k*math.max(0.02,(G.JAR_PUT_AWAY_AT+G.JAR_PUT_AWAY-f)/G.JAR_PUT_AWAY)end
local s=r/G.JAR_MODEL_RADIUS
local cw=(G.JAR_GRIP_OF[g3 or 0]or G.JAR_GRIP)*s
local dB=(rx+i3)*0.5+ez[1]*cw
local dC=(ry+i4)*0.5+ez[2]*cw
local dD=(rz+i5)*0.5+ez[3]*cw
aj.x,aj.y,aj.z=dB,dC,dD
aj.fx,aj.fy,aj.fz=ez[1],ez[2],ez[3]
local dE=G.JAR_LIP*s*k
aj.mouthX,aj.mouthY,aj.mouthZ=dB+ez[1]*dE,dC+ez[2]*dE,dD+ez[3]*dE
local model=G.jar_models()if type(model)~="number"or type(id_bhvStaticObject)~="number"then return nil end
if not OF.util.owns(aj.o)then
aj.o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,dB,dC,dD)if aj.o==nil then return nil end
end
local o=aj.o
local cM,yaw,dF=fX.turn_of(ez,i6)o.oPosX,o.oPosY,o.oPosZ=dB,dC,dD
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=cM,yaw,dF
OF.util.optional("obj_scale",nil,o,math.max(0.01,s*k))
local bB=o.header~=nil and o.header.gfx or nil
if bB~=nil then
bB.pos.x,bB.pos.y,bB.pos.z=dB,dC,dD
bB.angle.x,bB.angle.y,bB.angle.z=cM,yaw,dF
end
return o
end
function G.jar_clip_worn(m)
local A=OF.anim
local dG=A~=nil and A.wornBy~=nil and A.wornBy[m.playerIndex or 0]or nil
return type(dG)=="string"and dG:sub(1,9)=="of_zl_jar"end
function G.jar_blow_frames(m)
local A=OF.anim
local name=G.JAR_CLIPS.blow
local row=A~=nil and A.CLIPS~=nil and A.CLIPS[A.cut_for(m,name)]or nil
if row==nil then return G.JAR_BLOW end
return math.max(G.JAR_BLOW,row.frames)end
function G.jar_mouth_seen(them)
local cd=them~=nil and G.jarProps[them.playerIndex or 0]or nil
if cd~=nil and cd.mouthX~=nil then return cd.mouthX,cd.mouthY,cd.mouthZ end
return G.mouth_of(them)end
function G.jar_put_away()for g4,eJ in pairs(G.jarProps)do
local m=gMarioStates[g4]if m==nil or not G.is_jar(OF.act.of(m))then
if OF.util.owns(eJ.o)then
OF.util.optional("obj_mark_for_deletion",nil,eJ.o)end
G.jarProps[g4]=nil
if m~=nil and OF.util.asks(OF.anim,"let_go")then OF.anim.let_go(m)end
end
end
end
function G.jar_winds(them)
local _,model=G.jar_models()
local bhv=G.BEHAVIOUR
if type(model)~="number"or type(bhv)~="number"then return 0 end
local i7=them.playerIndex or 0
local g5=gNetworkPlayers[i7]
local owner=g5~=nil and g5.globalIndex or 0
local out=0
for _,g6 in pairs(G.live)do
if g6.kind==G.KIND_WIND and g6.owner==owner then out=out+1 end
end
local ce,cf,cg=G.jar_mouth_seen(them)
local yaw=them.faceAngle.y
local made=0
local function dH(x,y,z,fF,turn,fG)if out+made>=G.JAR_WINDS*2 then return end
local o=OF.slots.spawn_non_sync(bhv,model,x,y,z,function(p)p.oBehParams=owner+1
p.oBehParams2ndByte=G.KIND_WIND
p.oAnimState=fF and 1 or 0
p.oMoveAngleYaw=(yaw+(turn or 0))%0x10000
p.oMoveAnglePitch=fG or 0
p.oIntangibleTimer=-1
end)if o~=nil then
ap(o)
local g7=G.live[o]if g7~=nil then g7.owner=owner end
made=made+1
end
end
local t=them.actionTimer or 0
if them.actionState==G.JAR_BLOWING then
if t<=1 then
for i=1,G.JAR_WINDS do
local turn=math.floor((i-(G.JAR_WINDS+1)/2)*G.JAR_CONE*2/G.JAR_WINDS)dH(ce,cf,cg,true,turn,((i*0x0700)%0x1400)-0x0A00)end
end
elseif t%G.JAR_WIND_EVERY==0 and out<G.JAR_WINDS then
local turn=math.floor((t*0x0B3D)%(G.JAR_CONE*2))-G.JAR_CONE
local a=(yaw+turn)%0x10000
local eK=G.JAR_REACH*(0.35+0.5*((t*7)%10)/10)dH(ce+sins(a)*eK,cf+((t*3)%7-3)*22,cg+coss(a)*eK,false,0,0)end
return made
end
function G.wind_frame(o,aU)
local _,bS=ae(o)
local them=bS~=nil and gMarioStates[bS]or nil
if them==nil or them.pos==nil or aU.age>G.JAR_PUFF_LIFE then return false end
local dx,dy,dz
local k
if(o.oAnimState or 0)==1 then
local yaw,cA=o.oMoveAngleYaw or 0,o.oMoveAnglePitch or 0
local speed=G.JAR_WIND_SPEED*1.8
dx,dy,dz=sins(yaw)*coss(cA)*speed,sins(cA)*speed,coss(yaw)*coss(cA)*speed
k=1.1*(1-aU.age/G.JAR_PUFF_LIFE)if aU.age>G.JAR_PUFF_LIFE/2 then return false end
else
if not G.is_jar(OF.act.of(them))or them.actionState==G.JAR_BLOWING then return false end
local dI,dJ,dK=G.jar_mouth_seen(them)
local fH,fI,fJ=dI-aU.x,dJ-aU.y,dK-aU.z
local d=math.sqrt(fH*fH+fI*fI+fJ*fJ)if d<=G.JAR_WIND_SPEED then return false end
local speed=G.JAR_WIND_SPEED*(1+0.8*math.max(0,1-d/G.JAR_REACH))dx,dy,dz=fH/d*speed,fI/d*speed,fJ/d*speed
k=math.min(1.2,d/260)end
aU.x,aU.y,aU.z=aU.x+dx,aU.y+dy,aU.z+dz
o.oPosX,o.oPosY,o.oPosZ=aU.x,aU.y,aU.z
local fK=math.sqrt(dx*dx+dz*dz)o.oFaceAngleYaw=OF.util.optional("atan2s",0,dz,dx)or 0
o.oFaceAnglePitch=-(OF.util.optional("atan2s",0,fK,dy)or 0)
OF.util.optional("obj_scale_xyz",nil,o,1,1,math.max(0.05,k))return true
end
function G.jar_shrink(them,stamp)if not OF.util.asks(OF.powerups,"each_enemy")then return 0 end
local dL,dM,dN=G.jar_mouth_seen(them)
local n=0
OF.powerups.each_enemy(function(o)if OF.powerups.is_boss(o)then return end
if(tonumber(o.hitboxRadius)or 0)>G.JAR_ENEMY_MOST
or(tonumber(o.hitboxHeight)or 0)>G.JAR_ENEMY_MOST then
return
end
local d=G.in_cone(them,o.oPosX or 0,o.oPosY or 0,o.oPosZ or 0)if d==nil then return end
local bi=o.header~=nil and o.header.gfx or nil
if bi==nil or bi.scale==nil then return end
local aZ=G.shrunk[o]if aZ==nil then
aZ={sx=bi.scale.x,sy=bi.scale.y,sz=bi.scale.z}G.shrunk[o]=aZ
end
local near=aa(o.oPosX or 0,o.oPosY or 0,o.oPosZ or 0,dL,dM,dN)
local k
if near<=G.JAR_MOUTH*0.75 then
k=G.JAR_SHRINK_HELD
else
k=G.JAR_SHRINK_MOST+(1-G.JAR_SHRINK_MOST)*math.min(1,near/G.JAR_REACH)end
aZ.k,aZ.at,aZ.grow=k,stamp,nil
bi.scale.x,bi.scale.y,bi.scale.z=aZ.sx*k,aZ.sy*k,aZ.sz*k
n=n+1
end)return n
end
function G.jar_visuals()
local stamp=(G.visualFrame or 0)+1
G.visualFrame=stamp
for i8=0,(MAX_PLAYERS or 16)-1 do
local them=gMarioStates[i8]if them~=nil and them.pos~=nil and G.is_jar(OF.act.of(them))and them.actionState~=G.JAR_BLOWING then
G.jar_shrink(them,stamp)end
end
for o,a_ in pairs(G.shrunk)do
local cN=o.activeFlags~=0 and o.header~=nil and o.header.gfx or nil
if cN==nil then
G.shrunk[o]=nil
elseif a_.at~=stamp then
a_.grow=(a_.grow or 0)+1
local t=math.min(1,a_.grow/G.JAR_GROW)
local k=a_.k+(1-a_.k)*(1-(1-t)*(1-t))+math.sin(t*math.pi)*0.12
if t>=1 then
k=1
G.shrunk[o]=nil
end
cN.scale.x,cN.scale.y,cN.scale.z=a_.sx*k,a_.sy*k,a_.sz*k
end
end
G.jar_put_away()end
G.JAR_BODY_HELD=0.85
G.JAR_BODY_MOST=0.85
G.JAR_BODY_IN=6
G.jarBody=G.jarBody or{}
local bC,aC=nil,{}
function G.jar_pulled()
local stamp=OF.util.optional("get_global_timer",0)or 0
if bC==stamp then return aC end
bC,aC=stamp,{}for fL=0,(MAX_PLAYERS or 16)-1 do
local them=gMarioStates[fL]if them~=nil and them.pos~=nil and G.is_jar(OF.act.of(them))and them.actionState~=G.JAR_BLOWING and P(fL)then
local best,a0=nil,nil
for cO=0,(MAX_PLAYERS or 16)-1 do
local other=gMarioStates[cO]if cO~=fL and other~=nil and other.pos~=nil and P(cO)and OF.act.of(other)~=G.ACT_JARRED then
local d=G.in_cone(them,T(other))if d~=nil and(a0==nil or d<a0)then best,a0=cO,d end
end
end
if best~=nil and(aC[best]==nil or a0<aC[best])then aC[best]=a0 end
end
end
return aC
end
function G.jar_body_shape(m)if m==nil or m.playerIndex==nil then return 1 end
if next(G.jarBody)==nil and next(G.jarProps)==nil
and(G.ACT_JARRED==nil or OF.act.of(m)~=G.ACT_JARRED)then
return 1
end
local dO=m.playerIndex
local X=G.jarBody[dO]
local stamp=OF.util.optional("get_global_timer",0)or 0
if X~=nil and X.at==stamp then return X.k end
local want=nil
if G.ACT_JARRED~=nil and OF.act.of(m)==G.ACT_JARRED then
X=X or{k=1}X.held=(X.held or 0)+1
local from=X.from or X.k or 1
X.from=from
local t=math.min(1,X.held/G.JAR_BODY_IN)want=from+(G.JAR_BODY_HELD-from)*(1-(1-t)*(1-t))else
local d=next(G.jarProps)~=nil and G.jar_pulled()[dO]or nil
if d~=nil then
X=X or{k=1}want=G.JAR_BODY_MOST+(1-G.JAR_BODY_MOST)*math.min(1,d/G.JAR_REACH)end
end
if want~=nil then
if want>=1 then want=1 end
X.k,X.grow,X.base,X.at=want,nil,nil,stamp
if OF.act.of(m)~=G.ACT_JARRED then X.held,X.from=nil,nil end
G.jarBody[dO]=X
return want
end
if X==nil then return 1 end
if(X.base or X.k or 1)>=0.999 then
G.jarBody[dO]=nil
return 1
end
X.held,X.from=nil,nil
X.base=X.base or X.k
X.grow=(X.grow or 0)+1
local t=math.min(1,X.grow/G.JAR_GROW)
local k=X.base+(1-X.base)*(1-(1-t)*(1-t))+math.sin(t*math.pi)*0.12
if t>=1 then
G.jarBody[dO]=nil
return 1
end
X.k,X.at=k,stamp
return k
end
hook_event(HOOK_ON_PLAY_MODE_UPDATE,function()if next(G.jarProps)==nil and next(G.shrunk)==nil then return nil end
G.jar_visuals()return nil
end)G.JAR_SWIRL=0x0900
function G.swirl(x,y,z,yaw,cP)
local eo,ep=sins(yaw),coss(yaw)
local c,s=coss(cP),sins(cP)
local eM=x*eo+z*ep
local i9,ja,jb=-ep*y,ep*x-eo*z,eo*y
return x*c+i9*s+eo*eM*(1-c),y*c+ja*s,z*c+jb*s+ep*eM*(1-c)end
G.jarredBy=nil
G.jarredAt=-9999
G.JAR_HOLD_GAP=55
G.JAR_HOLD_LIFT=20
function G.jar_hold_point(them,k)
local yaw=them.faceAngle.y
local cQ=G.JAR_AHEAD+G.JAR_HOLD_GAP*(k or 1)return them.pos.x+sins(yaw)*cQ,them.pos.y+G.JAR_HOLD_LIFT,them.pos.z+coss(yaw)*cQ
end
G.JAR_HOLDER_NEAR=450
function G.jar_holder(m)if m==nil or m.pos==nil then return nil end
if(m.playerIndex or 0)==0 then
local fM=G.jarredBy~=nil and OF.util.local_from_global(G.jarredBy)or nil
return fM~=nil and gMarioStates[fM]or nil,fM
end
local best,ch,cR=nil,nil,G.JAR_HOLDER_NEAR*G.JAR_HOLDER_NEAR
for eq=0,(MAX_PLAYERS or 16)-1 do
local them=gMarioStates[eq]if eq~=m.playerIndex and them~=nil and them.pos~=nil and G.is_jar(OF.act.of(them))and them.actionState~=G.JAR_BLOWING and P(eq)then
local dx,dy,dz=them.pos.x-m.pos.x,them.pos.y-m.pos.y,them.pos.z-m.pos.z
local d=dx*dx+dy*dy+dz*dz
if d<cR then best,ch,cR=them,eq,d end
end
end
return best,ch
end
local function bj(m,them,k)
local o=m.marioObj
local bD=o~=nil and o.header~=nil and o.header.gfx or nil
if bD==nil or bD.pos==nil then return end
local x,y,z=G.jar_hold_point(them,k)bD.pos.x,bD.pos.y,bD.pos.z=x,y,z
if bD.angle~=nil then bD.angle.y=(them.faceAngle.y+0x8000)&0xFFFF end
end
function G.act_jarred(m)
OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_AIRBORNE_ON_STOMACH
or MARIO_ANIM_FORWARD_SPINNING or 0)
local k=G.jarBody[m.playerIndex or 0]~=nil and G.jarBody[m.playerIndex or 0].k or 1
if m.playerIndex~=nil and m.playerIndex~=0 then
local ci=G.jar_holder(m)if ci~=nil then bj(m,ci,k)end
return false
end
m.actionTimer=(m.actionTimer or 0)+1
local them,jc=G.jar_holder(m)if them==nil or them.pos==nil or not P(jc)or not G.is_jar(OF.act.of(them))or m.actionTimer>G.JAR_HOLD then
return G.let_go_of_me(m,nil)end
if them.actionState==G.JAR_BLOWING then
return G.let_go_of_me(m,them)end
m.pos.x,m.pos.y,m.pos.z=G.jar_hold_point(them,k)m.faceAngle.y=(them.faceAngle.y+0x8000)&0xFFFF
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
bj(m,them,k)return false
end
function G.let_go_of_me(m,a7)G.jarredBy=nil
G.jarredAt=G.clock
if a7~=nil then
local cj=math.max(0,math.min(2,a7.actionArg or 0))m.faceAngle.y=a7.faceAngle.y
m.forwardVel=G.JAR_SPIT+G.JAR_GUST_MORE*cj
m.vel.y=G.JAR_SPIT_UP+G.JAR_GUST_MORE*cj/2
set_mario_action(m,ACT_THROWN_FORWARD,0)return true
end
m.forwardVel=0
set_mario_action(m,ACT_FREEFALL,0)return false
end
G.jarBlown=G.jarBlown or{}
function G.jar_frame(m)if m==nil or m.pos==nil or G.ACT_JAR==nil then return false end
if OF.act.of(m)==G.ACT_JARRED then return false end
local b1=false
for li=1,(MAX_PLAYERS or 16)-1 do
local them=gMarioStates[li]if them~=nil and them.pos~=nil and G.is_jar(OF.act.of(them))then
if them.actionState==G.JAR_BLOWING then
if not G.jarBlown[li]then
G.jarBlown[li]=true
if G.gusted(m,li,them)then b1=true end
end
else
G.jarBlown[li]=nil
if G.pulled_by_jar(m,li,them)then b1=true end
end
else
G.jarBlown[li]=nil
end
end
return b1
end
local function a1(them,jd)
local er=gMarioStates[0]
local dP=G.in_cone(them,T(er))if dP==nil then return nil end
for dQ=1,(MAX_PLAYERS or 16)-1 do
local other=gMarioStates[dQ]if dQ~=jd and other~=nil and other.pos~=nil and P(dQ)then
local d=G.in_cone(them,T(other))if d~=nil and d<dP then return nil end
end
end
return dP
end
function G.pulled_by_jar(m,fN,them)if G.clock-G.jarredAt<G.JAR_IMMUNE then return false end
if not G.may_move_me(m,fN,G.JAR)then return false end
local d=a1(them,fN)if d==nil then return false end
local fO,fP,fQ=G.mouth_of(them)
local g8,g9,ha=T(m)if G.cast(fO,fP,fQ,g8-fO,g9-fP,ha-fQ)~=nil then return false end
if d<G.JAR_MOUTH and G.ACT_JARRED~=nil then
G.jarredBy=gNetworkPlayers[fN].globalIndex
set_mario_action(m,G.ACT_JARRED,0)m.actionTimer=0
OF.sounds.play(SOUND_ACTION_SPIN)return true
end
local k=math.min(G.JAR_PULL,d)/d
m.pos.x=m.pos.x+(fO-g8)*k
m.pos.z=m.pos.z+(fQ-ha)*k
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0)then
m.pos.y=m.pos.y+(fP-g9)*k
end
return true
end
function G.gusted(m,je,them)if G.clock-G.jarredAt<G.JAR_IMMUNE then return false end
if not G.may_move_me(m,je,G.JAR)then return false end
local es=G.JAR_REACH+300*(them.actionArg or 0)
local mx,my,mz=T(m)if G.in_cone(them,mx,my,mz,es)==nil then
return false
end
local ck=math.max(0,math.min(2,them.actionArg or 0))G.jarredAt=G.clock
local away=OF.util.optional("atan2s",0,m.pos.z-them.pos.z,m.pos.x-them.pos.x)or 0
m.faceAngle.y=(away+0x8000)%0x10000
m.forwardVel=-(G.JAR_GUST+G.JAR_GUST_MORE*ck)m.vel.y=G.JAR_GUST_UP+G.JAR_GUST_MORE*ck/2
set_mario_action(m,ACT_BACKWARD_AIR_KB,0)return true
end
function G.own_of(kind)
local me=mine()for o,hb in pairs(G.live)do
if hb.kind==kind and(o.oBehParams or 0)-1==me and o.activeFlags~=0 then
return o,hb
end
end
return nil
end
function G.swing_chomp(m)if m==nil or m.pos==nil then return false end
if G.one_alive(G.KIND_FLAIL)then return false,"It is still out."end
local cS=G.own_of(G.KIND_CHOMP)if cS==nil then
local jf,jg,jh=T(m)
local o=O(G.KIND_CHOMP,G.MODEL_CHOMP,jf,jg,jh,m.faceAngle.y,0)if o~=nil then OF.sounds.play(SOUND_GENERAL_CHAIN_CHOMP2)end
return o~=nil
end
local yaw=m.faceAngle.y
local climb=G.CHOMP_LIFT
G.remove(cS)
local ji,jj,jk=G.frame_vec(G.owner_frame(m.playerIndex or 0),sins(yaw)*60,G.HOOK_CHEST,coss(yaw)*60)
local o=O(G.KIND_FLAIL,G.MODEL_CHOMP,m.pos.x+ji,m.pos.y+jj,m.pos.z+jk,yaw,0,nil,climb)if o~=nil then OF.sounds.play(SOUND_ACTION_THROW)end
return o~=nil
end
local function bH(o)
OF.util.optional("obj_scale",nil,o,G.CHOMP_SCALE)if gObjectAnimations~=nil and gObjectAnimations.chain_chomp_seg6_anims_06025178~=nil then
o.oAnimations=gObjectAnimations.chain_chomp_seg6_anims_06025178
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,0,1.0)end
end
G.dress_chomp=bH
function G.chomp_stale(o,jl)
local dR=o.oBehParams or 0
for other,dS in pairs(G.live)do
if other~=o and other.activeFlags~=0 and(other.oBehParams or 0)==dR then
if dS.kind==G.KIND_FLAIL then return true end
if dS.kind==G.KIND_CHOMP and(dS.age or 0)<(jl.age or 0)then return true end
end
end
return false
end
local function bI(o,a2)
local c2,a8=ae(o)if a8==nil or not G.may_use(c2,G.CHOMP)then return false end
if G.chomp_stale(o,a2)then return false end
local owner=gMarioStates[a8]if owner==nil or owner.pos==nil then return false end
local a=(a2.yaw+a2.age*G.CHOMP_SPIN)%0x10000
local jm,jn,jo=T(owner)
local ox,oy,oz=sins(a)*G.CHOMP_ORBIT,0,coss(a)*G.CHOMP_ORBIT
if OF.util.on_planet()and OF.util.asks(OF.gravplanet,"chart_vec")then
ox,oy,oz=OF.gravplanet.chart_vec(owner.pos.x,owner.pos.y,owner.pos.z,ox,oy,oz)else
ox,oy,oz=G.frame_vec(a2.rep,ox,oy,oz)end
a2.x,a2.y,a2.z=jm+ox,jn+oy,jo+oz
o.oPosX,o.oPosY,o.oPosZ=a2.x,a2.y,a2.z
o.oFaceAngleYaw=(a+0x4000)%0x10000
o.oMoveAngleYaw=o.oFaceAngleYaw
local jp,jq,jr=T(owner)G.draw_chain(o,jp,jq,jr,a2.x,a2.y,a2.z)G.chomp_bites(o,a2,a8,false)return true
end
G.chomp_frame=bI
local function bJ(o,R)
local c3,a9=ae(o)if a9==nil or not G.may_use(c3,G.CHOMP)then return false end
local owner=gMarioStates[a9]if owner==nil or owner.pos==nil then return false end
local hc,hd,he=T(owner)if R.homeFrom==nil then
if R.age>G.CHOMP_OUT then
R.vy=math.max(-G.CHOMP_FALL_MOST,R.vy-G.CHOMP_FALL)else
R.vy=R.vy-G.CHOMP_FLOAT
end
local dx,dz=sins(R.yaw)*G.CHOMP_SPEED,coss(R.yaw)*G.CHOMP_SPEED
local dy=R.vy
local GP=OF.util.on_planet()and OF.gravplanet or nil
if GP~=nil and not OF.util.asks(GP,"chart_vec")then GP=nil end
if GP~=nil then dx,dy,dz=GP.chart_vec(R.x,R.y,R.z,dx,dy,dz)else dx,dy,dz=G.frame_vec(R.rep,dx,dy,dz)end
local wall=G.cast(R.x,R.y,R.z,dx,dy,dz)if wall==nil and GP~=nil and OF.util.asks(GP,"ground_point")then
local hf,js,jt,_,ju,jv,jw=GP.ground_point(R.x+dx,R.y+dy,R.z+dz)if hf~=nil and(R.x+dx-hf)*ju+(R.y+dy-js)*jv+(R.z+dz-jt)*jw<0 then
wall=true
end
end
if wall~=nil or R.age>G.CHOMP_OUT*2 then
R.homeFrom={R.x,R.y,R.z,R.age}if OF.util.asks(OF.sounds,"play_from")then OF.sounds.play_from(o,SOUND_GENERAL_CHAIN_CHOMP2)end
else
local jA,jB,jC=R.x,R.y,R.z
R.x,R.y,R.z=R.x+dx,R.y+dy,R.z+dz
if GP~=nil then R.yaw=GP.reheading(jA,jB,jC,R.x,R.y,R.z,R.yaw)end
end
else
local t=(R.age-R.homeFrom[4])/G.CHOMP_HOME
if t>=1 then return false end
R.x=R.homeFrom[1]+(hc-R.homeFrom[1])*t
R.y=R.homeFrom[2]+(hd-R.homeFrom[2])*t
R.z=R.homeFrom[3]+(he-R.homeFrom[3])*t
end
o.oPosX,o.oPosY,o.oPosZ=R.x,R.y,R.z
o.oFaceAngleYaw=R.yaw
G.draw_chain(o,hc,hd,he,R.x,R.y,R.z)G.chomp_bites(o,R,a9,true)return true
end
G.flail_frame=bJ
G.bitAt=G.bitAt or{}
function G.chomp_bites(o,dT,aN,cl)if aN==0 then return false end
local m=gMarioStates[0]if m==nil or m.pos==nil then return false end
if aa(dT.x,dT.y,dT.z,T(m))>G.CHOMP_HIT then
return false
end
if G.clock-(G.bitAt[aN]or-9999)<G.CHOMP_IMMUNE then return false end
if not G.may_move_me(m,aN,G.CHOMP)then return false end
G.bitAt[aN]=G.clock
local away=OF.util.optional("atan2s",0,m.pos.z-dT.z,m.pos.x-dT.x)or 0
m.faceAngle.y=(away+0x8000)%0x10000
m.forwardVel=cl and G.CHOMP_THROWN_KNOCK or G.CHOMP_KNOCK
m.vel.y=cl and G.CHOMP_THROWN_UP or G.CHOMP_KNOCK_UP
set_mario_action(m,ACT_BACKWARD_AIR_KB,0)
OF.sounds.play(SOUND_GENERAL_CHAIN_CHOMP2)return true
end
function G.chomp_weighs(m)if m==nil or G.own_of(G.KIND_CHOMP)==nil then return false end
if type(ACT_FLAG_AIR)=="number"and OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)then
return false
end
if(m.forwardVel or 0)>G.CHOMP_SLOW then
m.forwardVel=G.CHOMP_SLOW
return true
end
return false
end
function G.start_dash(m)if m==nil or G.ACT_DASH==nil then return false end
if type(ACT_FLAG_AIR)=="number"and OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)then
return false,"The boots need the ground."end
set_mario_action(m,G.ACT_DASH,0)m.actionState=G.DASH_CHARGING
m.actionTimer=0
mario_set_forward_vel(m,0)return true
end
function G.dash_anim(m)
local speed=math.abs(tonumber(m.forwardVel)or 0)if m.actionState==G.DASH_CHARGING then
speed=G.DASH_SPEED*math.min(1,(m.actionTimer or 0)/G.DASH_CHARGE)end
local cT=math.floor(math.max(speed,4)/4*0x10000)if set_character_anim_with_accel~=nil and CHAR_ANIM_RUNNING~=nil then
set_character_anim_with_accel(m,CHAR_ANIM_RUNNING,cT)else
OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_RUNNING or 0)end
return cT
end
function G.act_dash(m)G.dash_anim(m)if m.playerIndex~=nil and m.playerIndex~=0 then
perform_ground_step(m)return false
end
m.actionTimer=(m.actionTimer or 0)+1
if not G.still_mine(G.BOOTS)then
set_mario_action(m,ACT_IDLE,0)return false
end
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_DUST)if m.actionState==G.DASH_CHARGING then
local fR=G.use_down(m)if not fR then
set_mario_action(m,ACT_IDLE,0)return false
end
mario_set_forward_vel(m,0)perform_ground_step(m)if m.actionTimer>=G.DASH_CHARGE then
m.actionState=G.DASH_RUNNING
m.actionTimer=0
OF.sounds.play(SOUND_ACTION_SPIN)end
return false
end
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then
set_mario_action(m,ACT_LONG_JUMP,0)return false
end
local c4=(m.intendedMag or 0)>24 and math.abs(((m.intendedYaw or 0)-m.faceAngle.y+0x8000)%0x10000-0x8000)>0x6000
if OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED)or c4
or m.actionTimer>G.DASH_MOST then
set_mario_action(m,ACT_BRAKING,0)return false
end
mario_set_forward_vel(m,G.DASH_SPEED)
local step=perform_ground_step(m)if step==GROUND_STEP_LEFT_GROUND then
set_mario_action(m,ACT_FREEFALL,0)elseif step==GROUND_STEP_HIT_WALL then
G.bonk(m)end
return false
end
G.treeCoins=G.treeCoins or{}
function G.bonk(m)mario_set_forward_vel(m,G.DASH_BONK)set_mario_action(m,ACT_BACKWARD_GROUND_KB,0)
OF.util.optional("set_camera_shake_from_hit",nil,SHAKE_SMALL_DAMAGE or 3)
OF.sounds.play(SOUND_ACTION_BONK)
local tree=type(id_bhvTree)=="number"and m.marioObj~=nil
and obj_get_nearest_object_with_behavior_id(m.marioObj,id_bhvTree)or nil
if tree==nil or aa(tree.oPosX,0,tree.oPosZ,m.pos.x,0,m.pos.z)>G.DASH_TREE then
return false
end
local key=math.floor(tree.oPosX)..","..math.floor(tree.oPosZ)if G.clock-(G.treeCoins[key]or-99999)<G.DASH_TREE_REST then return false end
local bhv,model=id_bhvSingleCoinGetsSpawned,E_MODEL_YELLOW_COIN
if type(bhv)~="number"or type(model)~="number"then return false end
local coin=OF.slots.spawn_non_sync(bhv,model,tree.oPosX,tree.oPosY+400,tree.oPosZ,nil)if coin==nil then return false end
G.treeCoins[key]=G.clock
return true
end
if G.ACT_JAR~=nil then
at_load("hook_mario_action",G.ACT_JAR,{every_frame=G.act_jar})end
if G.ACT_JAR_AIR~=nil then
at_load("hook_mario_action",G.ACT_JAR_AIR,{every_frame=G.act_jar})end
if G.ACT_JARRED~=nil then
at_load("hook_mario_action",G.ACT_JARRED,{every_frame=G.act_jarred})end
if G.ACT_DASH~=nil then
at_load("hook_mario_action",G.ACT_DASH,{every_frame=G.act_dash})end
function G.b_refused()return OF.util.asks(OF.powerups,"b_refused")and OF.powerups.b_refused()==true
end
function G.use_down(m)if m==nil or m.controller==nil or G.b_refused()then return false end
if OF.util.asks(OF.powerups,"use_down")then return OF.powerups.use_down(m)==true end
return OF.util.has_flag(m.controller.buttonDown or 0,B_BUTTON)end
function G.use(m,tool,fS)if G.b_refused()then return false,"The forge has B."end
if tool==G.HOOK then return G.fire_hook(m,fS)end
if tool==G.CRAWLBOMB then return G.set_chu(m)end
if tool==G.NUT then return G.throw_nut(m)end
if tool==G.BOOM then return G.swing_boomerang(m)end
if tool==G.JAR then return G.start_jar(m)end
if tool==G.CHOMP then return G.swing_chomp(m)end
if tool==G.BOOTS then return G.start_dash(m)end
return false
end
G.throw=G.use
function G.send(dU)dU.ofp=G.PACKET
if OF.util.is_host()then
return G.relay(mine(),dU)end
return OF.util.send_to_host(dU)end
local c5={nut="nut",pull="hook",crawlbomb="crawlbomb"}
function G.chu_went_off(bT,x,y,z)for o,jD in pairs(G.live)do
if jD.kind==G.KIND_CHU and(o.oBehParams or 0)-1==bT
and o.activeFlags~=0 then
G.remove(o)G.blast(x,y,z,OF.util.local_from_global(bT))return true
end
end
return false
end
function G.relay(who,ao)if not OF.util.is_host()then return false end
local tool=c5[ao.k or""]
local b2=ao.k=="crawlbomb"and ao.o or who
if tool==nil or type(b2)~="number"or not G.may_use(b2,tool)then
return false
end
if ao.k=="crawlbomb"then
if who~=mine()then G.chu_went_off(b2,ao.x or 0,ao.y or 0,ao.z or 0)end
OF.util.tell_all({ofp=G.PACKET,k="crawlbomb",gi=who,o=b2,x=ao.x,y=ao.y,z=ao.z})return true
end
if ao.k=="nut"then
if who~=mine()then G.land_nut(who,ao.x or 0,ao.y or 0,ao.z or 0)end
OF.util.tell_all({ofp=G.PACKET,k="nut",gi=who,x=ao.x,y=ao.y,z=ao.z})return true
end
local dV=OF.util.local_from_global(ao.v)if dV==nil then return false end
if dV==0 then return G.pulled(who)end
return OF.util.send_to_player(dV,{ofp=G.PACKET,k="pull",gi=who})end
local function bk(data)if data==nil or data.ofp~=G.PACKET then return end
if OF.util.is_host()then
if not OF.util.asks(OF.pass,"owner")then return end
local who=OF.pass.owner(data.pk)if who==nil then return end
G.relay(who,data)return
end
if not OF.util.from_host_effect(data)then return end
if data.gi==mine()then return end
if data.k=="nut"then
G.land_nut(data.gi,data.x or 0,data.y or 0,data.z or 0)elseif data.k=="crawlbomb"and type(data.o)=="number"then
G.chu_went_off(data.o,data.x or 0,data.y or 0,data.z or 0)elseif data.k=="pull"then
G.pulled(data.gi)end
end
G.on_packet=bk
hook_event(HOOK_ON_PACKET_RECEIVE,bk)hook_event(HOOK_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 then return end
G.clock=G.clock+1
G.fuse_tick()if G.white>0 then G.white=G.white-1 end
if G.pop>0 then G.pop=G.pop-1 end
G.ears_tick()if G.flight~=nil and OF.act.of(m)~=G.ACT_HOOK then G.flight=nil end
if G.jarredBy~=nil and OF.act.of(m)~=G.ACT_JARRED then G.jarredBy=nil end
if next(G.jarHeld)~=nil and not G.is_jar(OF.act.of(m))then G.jar_spit_enemies(m,0)end
G.wall_kick_step(m)G.jar_frame(m)G.chomp_weighs(m)
local out,bE=0,nil
for o,jE in pairs(G.live)do
if o.activeFlags==0 then
bE=bE or{}table.insert(bE,o)elseif jE.kind==G.KIND_TIP then
out=out+1
end
end
if bE~=nil then for _,o in ipairs(bE)do b4(o)end end
G.tipsOut=out
end,OF.LOCAL_MARIO)G.AIMED_ROWS={"grapplehook","boomerang"}G.AIMED_WITH_L={"shovegrenade","grenade","flashbang","molotov","stickybomb","remotecharge","smokeshell","whirlwell"}G.DOT=4
G.DOT_READY={255,60,60}G.CATCH_EVERY=3
G.catchAt,G.catchSaid=-1,false
function G.would_catch(m,tool,fT)if m==nil or m.pos==nil then return false end
if tool==G.HOOK then
local aF=G.hook_reach(fT)
local c6,dW,dX,dY,et,dZ=G.aim(m,aF)if c6==nil then return false end
aF=aF+G.HOOK_SLACK
local cm=G.cast(c6,dW,dX,dY*aF,et*aF,dZ*aF)
local b3=aF
if cm~=nil then b3=aa(c6,dW,dX,cm.x,cm.y,cm.z)end
local yaw=OF.util.optional("atan2s",m.faceAngle.y,dZ,dY)or m.faceAngle.y
if G.player_on_line(c6,dW,dX,yaw,b3,dY,et,dZ)~=nil then return true end
if G.pole_on_line(c6,dW,dX,dY,et,dZ,b3)~=nil then return true end
if G.item_on_line(c6,dW,dX,dY,et,dZ,b3)~=nil then return true end
return G.hook_kind(cm)~=nil
elseif tool==G.BOOM then
local a3=G.BOOM_SPEED*G.BOOM_OUT
local eu,fU,fV,hg,hh,hi=G.aim(m,a3)if eu==nil then return false end
local cU=G.cast(eu,fU,fV,hg*a3,hh*a3,hi*a3)
local d_=a3
if cU~=nil then d_=aa(eu,fU,fV,cU.x,cU.y,cU.z)end
return G.item_on_line(eu,fU,fV,hg,hh,hi,d_)~=nil
end
return false
end
function G.dot_ready(m)
local eN=OF.powerups
if eN==nil or type(eN.carries)~="function"then return false end
local tick=OF.util.optional("get_global_timer",0)or 0
if G.catchAt>=0 and tick>=G.catchAt and tick-G.catchAt<G.CATCH_EVERY then
return G.catchSaid
end
G.catchAt=tick
local a4=false
if eN.carries("grapplehook")then
local d0=type(eN.slot_of)=="function"and eN.slot_of("grapplehook")or nil
local fW=d0~=nil and eN.carriedStep~=nil and tonumber(eN.carriedStep[d0])or 1
a4=G.would_catch(m,G.HOOK,fW)end
if not a4 and eN.carries("boomerang")then
a4=G.would_catch(m,G.BOOM)end
G.catchSaid=a4
return a4
end
function G.draw_aim()if not OF.util.asks(OF.powerups,"carries")then return false end
local bp=false
for _,key in ipairs(G.AIMED_ROWS)do
if OF.powerups.carries(key)then bp=true end
end
local m=gMarioStates[0]if not bp and m~=nil and m.controller~=nil
and OF.util.has_flag(m.controller.buttonDown or 0,L_TRIG or 0x0020)then
for _,key in ipairs(G.AIMED_WITH_L)do
if OF.powerups.carries(key)then bp=true end
end
end
if not bp or djui_hud_get_screen_width==nil then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local w,h=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local half=G.DOT/2
if G.dot_ready(gMarioStates[0])then
local red=G.DOT_READY
djui_hud_set_color(red[1],red[2],red[3],235)else
djui_hud_set_color(255,255,255,215)end
djui_hud_render_rect(math.floor(w/2-half),math.floor(h/2-half),G.DOT,G.DOT)return true
end
hook_event(HOOK_ON_HUD_RENDER,function()if OF.util.menu_has_screen()then return end
G.draw_white()G.draw_aim()end,{group="FREE"})
function G.forget_room()G.ears_tick(true)G.live={}G.jarHeld={}G.jarProps={}G.shrunk={}G.links={}G.flight=nil
G.jarredBy=nil
G.jarBlown={}G.bitAt={}G.fuses={}end
hook_event(HOOK_ON_LEVEL_INIT,function()G.forget_room()end)
OF.areaForgets=OF.areaForgets or{}
OF.areaForgets["gadgets"]=function()G.forget_room()end
function G.ready()return G.use~=nil end
