OF=OF or{}
OF.cabinet=OF.cabinet or{}
local G=OF.cabinet
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
G.FLAGS=(ACT_GROUP_AUTOMATIC or 0)|(ACT_FLAG_STATIONARY or 0)|(ACT_FLAG_INTANGIBLE or(1<<12))|(ACT_FLAG_INVULNERABLE or(1<<17))G.LIST={}G.ACTS={}
function G.new_action()return at_load("allocate_shared_action",(ACT_GROUP_AUTOMATIC or 0)|(ACT_FLAG_STATIONARY or 0)|(ACT_FLAG_INTANGIBLE or(1<<12))|(ACT_FLAG_INVULNERABLE or(1<<17)))end
function G.register(aw)if type(aw)~="table"or type(aw.key)~="string"or aw.act==nil then return false end
G.LIST[aw.key]=aw
G.ACTS[aw.act]=aw
return true
end
function G.at(i)
local m=gMarioStates[i or 0]if m==nil then return false end
return G.ACTS[OF.act.of(m)or 0]~=nil
end
function G.of(i)
local m=gMarioStates[i or 0]if m==nil then return nil end
return G.ACTS[OF.act.of(m)or 0]end
G.GOD_INVINC=2
G.HEALTH=0x880
function G.hold_god(m)if m==nil or m.playerIndex~=0 or not G.at(0)then return false end
m.invincTimer=G.GOD_INVINC
m.hurtCounter=0
if(m.health or 0)<G.HEALTH then m.health=G.HEALTH end
m.healCounter=0
m.peakHeight=m.pos.y
m.squishTimer=0
return true
end
function G.veto(m)if m~=nil and m.playerIndex==0 and G.at(0)then return false end
return nil
end
G.SOUND_FAR=2500
local P={}
local function sample(path)
local bh=P[path]if bh~=nil then return bh or nil end
local mp=OF.mappacks
if mp==nil or type(mp.audio)~="function"then return nil end
local ax,bJ=mp.audio(path,false)if ax~=nil then P[path]=ax return ax end
if bJ~="pending"then P[path]=false end
return nil
end
G.sample=sample
function G.prefetch(rows)
local b_=OF.mappacks
if rows==nil or b_==nil or type(b_.prefetch_rows)~="function"then return false end
return b_.prefetch_rows(rows)end
function G.play_at(row,x,y,z,o)if row==nil then return false end
local s=gLakituState
if s~=nil and s.pos~=nil and x~=nil then
local dx,dy,dz=s.pos.x-x,s.pos.y-y,s.pos.z-z
if dx*dx+dy*dy+dz*dz>G.SOUND_FAR*G.SOUND_FAR then return false end
end
if row.file~=nil and x~=nil then
local ay=sample(row.file)if ay~=nil and type(audio_sample_play)=="function"then
if pcall(audio_sample_play,ay,{x=x,y=y,z=z},row.gain or 1)then return true end
elseif ay==nil and P[row.file]==nil then
local b0=OF.mappacks
if b0~=nil and type(b0.play)=="function"and b0.play(row.file,{x=x,y=y,z=z},row.gain or 1)then return true end
end
end
local id=row.fallback~=nil and _G[row.fallback]or nil
if id==nil then return false end
local ch=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.cameraToObject or nil
OF.util.optional("play_sound",nil,id,ch or gGlobalSoundSource)return true
end
function G.sound_bits(names,bK)
local v=0
for k,name in ipairs(names)do
if bK[name]then v=v+(1<<(k-1))end
end
return v
end
function G.each_sound(names,bits,fn)bits=math.floor(tonumber(bits)or 0)if bits<=0 then return 0 end
local n=0
for k,name in ipairs(names)do
if(bits>>(k-1))&1==1 then
fn(name)n=n+1
end
end
return n
end
function G.frame(x,y,w,h,title,a2,bQ)
local C=OF.edge
if C==nil or type(C.unit)~="function"then return nil end
local u,sw,sh=C.unit()if(bQ or 0)>0 then C.rect(0,0,sw,sh,C.INK,bQ)end
local e=10*u
C.rect(x-e-6*u,y-e-6*u,w+2*e+12*u,h+2*e+12*u,C.ACC,1)C.rect(x-e,y-e,w+2*e,h+2*e,{18,16,30},1)if title~=nil and title~=""then
local tw=C.width(title,0.5*u)
local b1=type(C.chip_fill)=="function"and C.chip_fill(C.HOT)or C.HOT
C.para(x+w/2-tw/2-28*u,y-e-46*u,tw+56*u,40*u,12*u,b1,1)G.say(title,x+w/2,y-e-26*u,0.5*u,C.PAPER,1,"center")end
if a2~=nil and type(C.keybar)=="function"then C.keybar(a2,u,sw,sh,1)end
return C
end
G.protectors=G.protectors or{}G.sitters=G.sitters or{}
function G.protector(fn)if type(fn)~="function"then return false end
G.protectors[#G.protectors+1]=fn
return true
end
function G.sitter(fn)if type(fn)~="function"then return false end
G.sitters[#G.sitters+1]=fn
return true
end
function G.protected(i)
local m=gMarioStates[i or 0]if m~=nil and G.ACTS[OF.act.of(m)or 0]~=nil then return true end
if G.protectors[1]==nil then return false end
for _,fn in ipairs(G.protectors)do
local ok,b2=pcall(fn,i or 0)if ok and b2 then return true end
end
return false
end
function G.sits_out(i)if G.protected(i)then return true end
if G.sitters[1]==nil then return false end
for _,fn in ipairs(G.sitters)do
local ok,inside=pcall(fn,i or 0)if ok and inside then return true end
end
return false
end
function G.moderated(i)
local ci=OF.jail
if ci~=nil and type(ci.is_jailed)=="function"and ci.is_jailed(i or 0)then return true end
if(i or 0)==0 and ci~=nil and ci.active==true then return true end
return false
end
G.passing=false
function G.open_door()if G.passing then return true end
if not G.protected(0)then return true end
if G.moderated(0)then return true end
if OF.util.optional("is_game_paused",false)==true then return true end
return false
end
G.refused=G.refused or{}
function G.door(what)if G.open_door()then return true end
G.refused[what or"?"]=(G.refused[what or"?"]or 0)+1
G.lastRefused=what
return false
end
function G.let(fn,...)
local was=G.passing
G.passing=true
local ok,a,b=pcall(fn,...)G.passing=was
if not ok then return nil end
return a,b
end
G.WARPS={"warp_to_level","warp_to_warpnode","warp_to_start_level","warp_restart_level","initiate_warp","level_trigger_warp","warp_exit_level","warp_to_castle"}G.wrapped=G.wrapped or{}
OF.shadowed=OF.shadowed or{}for _,name in ipairs(G.WARPS)do
local fn=OF.shadowed[name]or _G[name]if type(fn)=="function"and G.wrapped[name]==nil then
G.wrapped[name]=fn
local bi=function(...)if not G.door("warp")then return false end
return fn(...)end
OF.shadowed[name]=bi
_ENV[name]=bi
end
end
function G.action_door(m,bj)if m==nil or m.playerIndex~=0 then return nil end
if not G.protected(0)then return nil end
if G.ACTS[bj or 0]~=nil then return nil end
if G.door("action")then return nil end
return 1
end
function G.hold_size(m)if m==nil or m.playerIndex~=0 or not G.protected(0)then return false end
local o=m.marioObj
if o==nil or o.header==nil or o.header.gfx==nil then return false end
local s=o.header.gfx.scale
if s~=nil and(s.x~=1 or s.y~=1 or s.z~=1)then
s.x,s.y,s.z=1,1,1
G.refused.size=(G.refused.size or 0)+1
end
return true
end
G.GAMES=G.GAMES or{}G.ORDER=G.ORDER or{}G.COL="of_cab_col"G.REACH=150
G.FRONT=62
G.SCREEN_Y=150
G.SCREEN_W,G.SCREEN_H=58,44
G.SCREEN_Z=23
G.STREAM_EVERY=3
G.WATCH_NEAR=900
G.ATTRACT_NEAR=1400
G.IDLE_FRAMES=0
G.PACKET_STREAM="cbS"G.PACKET_HI="cbHi"G.HI_MOST=10
G.HI_NAME=12
local floor,min,ag,ah,bk=math.floor,math.min,math.max,math.abs,math.sqrt
local function J()return get_global_timer~=nil and get_global_timer()or 0 end
local function cI(o)return o==nil or o.activeFlags==0 end
local function a_(o)if o==nil then return end
o.oInteractType=0
o.oIntangibleTimer=-1
o.oDrawingDistance=20000
o.oCollisionDistance=1000
o.collisionData=at_load("smlua_collision_util_get",G.COL)end
G.HALL_FROM=99999
G.SOLID_NEAR=1000
G.SOLID_EVERY=6
G.SOLID_SLACK=450
G.SOLID_KINDS={}G.solids={}G.solidSer={}G.solidAt=-1
G.solidCount=0
local ad={}
local function aG(name)if name==nil then return nil end
if ad[name]==nil then ad[name]=at_load("smlua_collision_util_get",name)or false end
return ad[name]or nil
end
local function aH(o)if o==nil then return end
o.oInteractType=0
o.oIntangibleTimer=-1
end
local function aI(o)if o==nil or o.collisionData==nil then return end
OF.util.optional("obj_build_transform_from_pos_and_angle",nil,o,O_POS_INDEX or 6,O_FACE_ANGLE_INDEX or 18)if type(load_object_collision_model)=="function"then load_object_collision_model()end
end
G.SOLID_BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,aH,aI,"of cab solid")
function G.solid_kind(bhv,near,col,skip,scale)if bhv==nil or col==nil then return false end
for _,k in ipairs(G.SOLID_KINDS)do if k.bhv==bhv then return false end end
G.SOLID_KINDS[#G.SOLID_KINDS+1]={bhv=bhv,near=near or G.SOLID_NEAR,col=col,skip=skip,scale=scale,n=#G.SOLID_KINDS+1}return true
end
local function U(p,bR)return p~=nil and p.activeFlags~=0
and(OF.util.optional("obj_has_behavior_id",0,p,G.SOLID_BHV)or 0)~=0
and(bR==nil or OF.util.ser==nil or OF.util.ser(p)==bR)end
G.solid_alive=U
local function aJ(key)
local p,bS=G.solids[key],G.solidSer[key]G.solids[key],G.solidSer[key]=nil,nil
if U(p,bS)then OF.util.drop_own(p,bS)end
end
local function aq(key,o,mesh,scale)
local p
if OF.util.asks(OF.slots,"spawn_non_sync")then
p=OF.slots.spawn_non_sync(G.SOLID_BHV,E_MODEL_NONE or 0,o.oPosX,o.oPosY,o.oPosZ,nil)else
p=OF.util.own(OF.util.optional("spawn_non_sync_object",nil,G.SOLID_BHV,E_MODEL_NONE or 0,o.oPosX,o.oPosY,o.oPosZ,nil),G.SOLID_BHV)end
if p==nil then return nil end
if OF.util.asks(OF.slots,"keep_through_round")then OF.slots.keep_through_round(p)end
p.oFaceAngleYaw,p.oFaceAnglePitch,p.oFaceAngleRoll=o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll
p.oMoveAngleYaw=o.oFaceAngleYaw
local g=o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale or nil
if scale~=nil then
OF.util.optional("obj_scale",nil,p,scale)elseif g~=nil then
OF.util.optional("obj_scale_xyz",nil,p,g.x,g.y,g.z)end
p.oCollisionDistance=o.oCollisionDistance
p.collisionData=mesh
G.solids[key]=p
G.solidSer[key]=OF.util.ser~=nil and OF.util.ser(p)or nil
return p
end
G.solid_put=aq
G.SOLID_ROSTER=120
G.solidRoster,G.rosterAt={},-1
function G.solid_roster()
local list={}for _,k in ipairs(G.SOLID_KINDS)do
local r=k.near+G.SOLID_SLACK
local o=OF.util.optional("obj_get_first_with_behavior_id",nil,k.bhv)while o~=nil do
if o.activeFlags~=0 and(k.skip==nil or not k.skip(o))then
local x,z=o.oPosX,o.oPosZ
list[#list+1]={o=o,x=x,z=z,r2=r*r,kind=k,key=(k.n*100000+floor(x)+50000)*100000+floor(z)+50000}end
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)end
end
G.solidRoster=list
return list
end
function G.solid_dirty()G.rosterDirty=true end
function G.solid_frame()if G.SOLID_BHV==nil or#G.SOLID_KINDS==0 then return false end
local f=J()if f-G.solidAt<G.SOLID_EVERY and f>=G.solidAt then return false end
G.solidAt=f
if G.rosterDirty or f-G.rosterAt>=G.SOLID_ROSTER or f<G.rosterAt then
G.rosterDirty=nil
G.rosterAt=f
G.solid_roster()end
local m=gMarioStates[0]if m==nil then return false end
local mx,mz=m.pos.x,m.pos.z
local want=nil
for _,b in ipairs(G.solidRoster)do
local dx,dz=b.x-mx,b.z-mz
if dx*dx+dz*dz<b.r2 then
local o,k=b.o,b.kind
if o.activeFlags~=0 and(OF.util.optional("obj_has_behavior_id",0,o,k.bhv)or 0)~=0
and o.oPosX==b.x and o.oPosZ==b.z then
want=want or{}want[b.key]=true
local p=G.solids[b.key]if not U(p,G.solidSer[b.key])then
G.solids[b.key],G.solidSer[b.key]=nil,nil
local name=k.col
if type(name)=="function"then name=name(o)end
local mesh=aG(name)if mesh~=nil then aq(b.key,o,mesh,k.scale)end
end
end
end
end
local count=0
for key in pairs(G.solids)do
if want==nil or not want[key]then aJ(key)else count=count+1 end
end
G.solidCount=count
return true
end
function G.forget_solids()G.solids,G.solidSer={},{}G.solidRoster,G.rosterAt={},-1
G.solidAt=-1
end
function G.game(N)if type(N)~="table"or type(N.key)~="string"or G.GAMES[N.key]~=nil then return nil end
N.act=G.new_action()N.bhv=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,a_,nil,"of cab "..N.key)G.solid_kind(N.bhv,G.SOLID_NEAR,G.COL,function(o)return(o.oBehParams or 0)>G.HALL_FROM end)N.sounds=N.sounds or{}N.sound_names=N.sound_names or{}N.hints=N.hints or{}N.rate=N.rate or 2000
G.GAMES[N.key]=N
G.ORDER[#G.ORDER+1]=N.key
if N.act~=nil then
G.register({key=N.key,act=N.act,name=N.name})
local function aP(m)return G.act_frame(m,N)end
at_load("hook_mario_action",N.act,{every_frame=aP})end
return N
end
local aK={}
function G.cabinets(aC)
local frame=J()
local s=aK[aC.key]if s~=nil and frame-s.at<10 and frame>=s.at then return s.list end
s={at=frame,list={}}aK[aC.key]=s
if aC.bhv==nil then return s.list end
local o=OF.util.optional("obj_get_first_with_behavior_id",nil,aC.bhv)while o~=nil do
if o.activeFlags~=0 then
local id=tonumber(o.oSyncID)or 0
if id==0 and(o.oBehParams or 0)>G.HALL_FROM then id=o.oBehParams end
s.list[#s.list+1]={o=o,id=id,x=o.oPosX,y=o.oPosY,z=o.oPosZ,yaw=o.oFaceAngleYaw or 0,def=aC}end
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)end
if#s.list>0 then
G.prefetch(aC.sounds)G.prefetch(G.COMMON_SOUNDS)end
return s.list
end
function G.forget_scans()aK={}end
function G.cabinet_by_id(cj,id)for _,t in ipairs(G.cabinets(cj))do if t.id==id then return t end end
return nil
end
function G.to_world(t,lx,ly,lz)
local s,c=math.sin((t.yaw or 0)*math.pi/0x8000),math.cos((t.yaw or 0)*math.pi/0x8000)return t.x+lx*c+lz*s,t.y+ly,t.z-lx*s+lz*c
end
function G.front_of(t)
local x,y,z=G.to_world(t,0,0,G.FRONT)return x,y,z,((t.yaw or 0)+0x8000)%0x10000
end
local function O(i,w)
local bl=OF.machines
return bl~=nil and type(bl.is_dropped)=="function"and bl.is_dropped(i,w)end
function G.player_of(bn,id)if id==nil or id==0 or bn.act==nil then return nil end
for i=0,(MAX_PLAYERS or 16)-1 do
local m,np=gMarioStates[i],gNetworkPlayers[i]if m~=nil and np~=nil and np.connected and OF.act.of(m)==bn.act and(m.actionArg or 0)==id
and not O(i,"c"..bn.key..":"..tostring(id))then
if i==0 or(np.currLevelNum==gNetworkPlayers[0].currLevelNum
and np.currAreaIndex==gNetworkPlayers[0].currAreaIndex)then
return i
end
end
end
return nil
end
local function a0()return OF.groups.plays(0)==true
end
function G.in_reach(m)if m==nil or a0()then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0x2000)then return nil end
if OF.util.action_group(m.action or 0)==OF.util.action_group(ACT_GROUP_AUTOMATIC or 0)then return nil end
if m.heldObj~=nil then return nil end
if OF.forge~=nil and OF.forge.open==true then return nil end
local best,ck=nil,G.REACH*G.REACH
for _,key in ipairs(G.ORDER)do
local bo=G.GAMES[key]if bo.act~=nil then
for _,t in ipairs(G.cabinets(bo))do
local fx,cJ,fz=G.front_of(t)if ah(m.pos.y-cJ)<120 and G.player_of(bo,t.id)==nil then
local d=(m.pos.x-fx)^2+(m.pos.z-fz)^2
if d<ck then best,ck=t,d end
end
end
end
end
return best
end
local me=nil
G.me=function()return me end
local function seed()return(J()*7919+(gNetworkPlayers[0]and gNetworkPlayers[0].globalIndex or 0))%2147483647 end
function G.start(m,t)
local a3=t.def
me={def=a3,id=t.id,G=a3.new(seed(),t),from={x=m.pos.x,y=m.pos.y,z=m.pos.z},ease=0,pending={},openAt=0,lastInput=J(),reported=false,overAt=nil,x0=t.x,z0=t.z,yaw0=t.yaw}G.let(set_mario_action,m,a3.act,t.id)G.play(a3,"coin",t)return true
end
local function a1(m)if m==nil or me==nil then return end
local x,y,z=me.from.x,me.from.y,me.from.z
local fy=OF.util.optional("find_floor_height",nil,x,y+100,z)if fy==nil or fy<-10000 then
fy=OF.util.optional("find_floor_height",nil,m.pos.x,m.pos.y+100,m.pos.z)x,z=m.pos.x,m.pos.z
end
if fy~=nil and fy>-10000 then
m.pos.x,m.pos.y,m.pos.z=x,fy,z
end
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
end
function G.stop(m,why)if me==nil then return false end
G.report_score()
local bp=me.def
if why=="gone"or why=="moved"or why=="idle"then a1(m)end
if why=="idle"and OF.util.asks(OF.notify,"show")then
OF.notify.show("Stepped off the cabinet - a minute without input","info",5)end
me=nil
if m~=nil and bp.act~=nil and OF.act.of(m)==bp.act then
G.let(set_mario_action,m,ACT_IDLE or 0x0C400201,0)end
G.send_stream(bp,nil)return true
end
local ae={x=0,y=0}
local function ai(c)
local R,ao=c.buttonDown or 0,c.buttonPressed or 0
local has=OF.util.has_flag
local sx,sy=(c.stickX or 0)/64,(c.stickY or 0)/64
sx,sy=ag(-1,min(1,sx)),ag(-1,min(1,sy))
local up=sy>0.5 or has(R,U_JPAD or 0x0800)
local dn=sy<-0.5 or has(R,D_JPAD or 0x0400)
local lf=sx<-0.5 or has(R,L_JPAD or 0x0200)
local b3=sx>0.5 or has(R,R_JPAD or 0x0100)
local ba=(c.extStickX or 0)/64
local bb=(c.extStickY or 0)/64
if has(R,L_CBUTTONS or 0x0002)then ba=ba-1 end
if has(R,R_CBUTTONS or 0x0001)then ba=ba+1 end
if has(R,U_CBUTTONS or 0x0008)then bb=bb+1 end
if has(R,D_CBUTTONS or 0x0004)then bb=bb-1 end
local input={x=sx,y=sy,up=up,down=dn,left=lf,right=b3,pu=up and not ae.up,pd=dn and not ae.down,pl=lf and not ae.left,pr=b3 and not ae.right,a=has(R,A_BUTTON or 0x8000),b=has(R,B_BUTTON or 0x4000),ap=has(ao,A_BUTTON or 0x8000),bp=has(ao,B_BUTTON or 0x4000),zp=has(ao,Z_TRIG or 0x2000),ax=ag(-1,min(1,ba)),ay=ag(-1,min(1,bb)),}ae.up,ae.down,ae.left,ae.right=up,dn,lf,b3
input.any=(R~=0)or ah(sx)>0.15 or ah(sy)>0.15 or ah(ba)>0.15 or ah(bb)>0.15
return input
end
G.read_input=ai
function G.idle_tick(aL,any)
local frame=J()if any or aL.lastInput==nil then aL.lastInput=frame end
if(G.IDLE_FRAMES or 0)<=0 then return false end
return frame-aL.lastInput>=G.IDLE_FRAMES
end
local az={A_BUTTON,B_BUTTON,L_TRIG,R_TRIG,Z_TRIG,X_BUTTON,U_JPAD,D_JPAD,L_JPAD,R_JPAD}
function G.mario_frame(m)if m==nil or m.playerIndex~=0 then return false end
local c=m.controller
if c==nil then return false end
local aM=Y_BUTTON or 0x0080
if me==nil then
if not OF.util.has_flag(c.buttonPressed or 0,aM)then return false end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then return false end
local t=G.in_reach(m)if t==nil then return false end
if OF.util.asks(OF.input,"take")then OF.input.take(m,aM)end
return G.start(m,t)end
local aa=me.def
if me.audit then return false end
if OF.act.of(m)~=aa.act then
G.report_score()me=nil
return false
end
if G.moderated(0)then return G.stop(m,"moderation")end
local t=G.cabinet_by_id(aa,me.id)if t==nil then return G.stop(m,"gone")end
if ah(t.x-me.x0)>4 or ah(t.z-me.z0)>4 or t.yaw~=me.yaw0 then return G.stop(m,"moved")end
for i=1,(MAX_PLAYERS or 16)-1 do
local o,b4=gMarioStates[i],gNetworkPlayers[i]if o~=nil and b4~=nil and b4.connected and OF.act.of(o)==aa.act and(o.actionArg or 0)==me.id
and not O(i,"c"..aa.key..":"..tostring(me.id))and b4.globalIndex<(gNetworkPlayers[0].globalIndex or 0)then
return G.stop(m,"taken")end
end
local aD=c.buttonPressed or 0
if OF.util.has_flag(aD,aM)then
if OF.util.asks(OF.input,"take")then OF.input.take(m,aM)end
return G.stop(m,"y")end
local input=ai(c)if G.idle_tick(me,input.any)then return G.stop(m,"idle")end
local bH=me.G
if bH.over then
me.overAt=me.overAt or J()if(input.ap or OF.util.has_flag(aD,START_BUTTON or 0x1000))and J()-me.overAt>20 then
G.report_score()me.G,me.reported,me.overAt,me.place=aa.new(seed(),t),false,nil,nil
G.play(aa,"coin",t)bH=me.G
end
else
bH.heard={}aa.step(bH,input,t)for name in pairs(bH.heard or{})do
G.play(aa,name,t)me.pending[name]=true
end
if bH.over then G.report_score()end
end
local cK,cL,cM,face=G.front_of(t)me.ease=min(1,me.ease+0.2)m.pos.x=me.from.x+(cK-me.from.x)*me.ease
m.pos.z=me.from.z+(cM-me.from.z)*me.ease
m.pos.y=cL
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.x,m.faceAngle.z=0,0
m.faceAngle.y=face>=0x8000 and face-0x10000 or face
m.actionArg=me.id
if OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
if OF.util.asks(OF.input,"hold_dpad")then OF.input.hold_dpad("cabinet",true)end
if OF.util.asks(OF.input,"take")then
for _,b in ipairs(az)do
if b~=nil then OF.input.take(m,b)end
end
end
if OF.util.asks(OF.input,"lock_movement")then OF.input.lock_movement(m)end
c.stickX,c.stickY,c.stickMag=0,0,0
local a4
if bH.over then a4=J()%15==0
elseif type(aa.stream_now)=="function"then a4=aa.stream_now(bH,J())else a4=(bH.frames or 0)%(aa.stream_every or G.STREAM_EVERY)==0 end
if a4 then G.send_stream(aa,bH)end
return true
end
function G.act_frame(m,cl)if m==nil then return 0 end
if m.playerIndex~=0 then
local t=G.cabinet_by_id(cl,m.actionArg or 0)if t~=nil then
local cN,cO,cP,face=G.front_of(t)m.pos.x,m.pos.y,m.pos.z=cN,cO,cP
m.faceAngle.y=face>=0x8000 and face-0x10000 or face
end
m.vel.x,m.vel.y,m.vel.z=0,0,0
end
OF.util.optional("set_mario_animation",nil,m,CHAR_ANIM_FIRST_PERSON or CHAR_ANIM_IDLE_HEAD_CENTER or 0)
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil then
local aE=o.header.gfx
aE.pos.x,aE.pos.y,aE.pos.z=m.pos.x,m.pos.y,m.pos.z
aE.angle.x,aE.angle.y,aE.angle.z=0,m.faceAngle.y,0
end
return 0
end
function G.geometry_allowed(m)if m==nil then return nil end
local bT=G.of(m.playerIndex or 0)if bT~=nil and G.GAMES[bT.key]~=nil then return false end
return nil
end
G.COMMON_SOUNDS={coin={file="sound/of_cab_coin.ogg",gain=0.9,fallback="SOUND_GENERAL_COIN"},over={file="sound/of_cab_over.ogg",gain=0.9,fallback="SOUND_MENU_CAMERA_BUZZ"},best={file="sound/of_cab_best.ogg",gain=1.0,fallback="SOUND_MENU_STAR_SOUND"},}
function G.play(cm,name,t)
local row=cm.sounds[name]or G.COMMON_SOUNDS[name]if row==nil or t==nil then return false end
local x,y,z=G.to_world(t,0,G.SCREEN_Y,G.SCREEN_Z)return G.play_at(row,x,y,z,t.o)end
local function aj(a5)if a5.allSounds==nil then
local list={}for _,n in ipairs(a5.sound_names)do list[#list+1]=n end
list[#list+1]="coin"list[#list+1]="over"list[#list+1]="best"a5.allSounds=list
end
return a5.allSounds
end
G.views={}
function G.send_stream(aQ,cQ)
local data
local cn=gNetworkPlayers[0]if cQ==nil then
data={ofp=G.PACKET_STREAM,k=aQ.key,id=0,s="-",sc=0,sn=0}else
if me==nil then return end
local sn=G.sound_bits(aj(aQ),me.pending or{})for k in pairs(me.pending or{})do me.pending[k]=nil end
local ok,word=pcall(aQ.enc,aQ.pic(cQ))data={ofp=G.PACKET_STREAM,k=aQ.key,id=me.id,s=ok and tostring(word)or"-",sc=floor(cQ.score or 0),sn=sn}end
data.from=cn~=nil and cn.globalIndex or 0
data.t=J()%1000000
if OF.util.asks(OF.util,"send_area_unreliable")then OF.util.send_area_unreliable(data)end
end
function G.hear_stream(data)
local ab=G.GAMES[data.k or""]if ab==nil then return end
local li=OF.util.local_from_global(data.from)if li==nil or li==0 then return end
if data.id==0 then
for key,v in pairs(G.views)do if v.who==li then G.views[key]=nil end end
return
end
local m=gMarioStates[li]if m==nil or OF.act.of(m)~=ab.act or(m.actionArg or 0)~=data.id then return end
if O(li,"c"..ab.key..":"..tostring(data.id))then return end
local ok,bI=pcall(ab.dec,data.s or"")if not ok or bI==nil then return end
bI.score=data.sc or bI.score
local key=ab.key..":"..data.id
local was=G.views[key]
local T=(was~=nil and was.who==li and was.buf~=nil)and was.buf or{}
local aA=floor(tonumber(data.t)or J())if#T>0 and(aA<T[#T].t-300 or aA>T[#T].t+300)then T={}end
if#T==0 or aA>T[#T].t then
T[#T+1]={t=aA,P=bI}while#T>G.PLAYOUT_MOST do table.remove(T,1)end
end
G.views[key]={P=bI,who=li,at=J(),buf=T}
local a6=OF.machines
if a6~=nil and type(a6.track_put)=="function"then
if#T==1 then a6.track_drop("cabclk"..key)end
a6.track_put("cabclk"..key,aA,0,0,0,0)end
local MC=OF.machines
if type(ab.smooth)=="table"and MC~=nil and type(MC.track_put)=="function"then
local old=G.lastP~=nil and G.lastP[key]or nil
G.lastP=G.lastP or{}G.lastP[key]=bI
local cut=old~=nil and type(ab.smooth_cut)=="function"and ab.smooth_cut(bI,old)for gi,group in ipairs(ab.smooth)do
local tk="cab"..key..":"..gi
if cut or old==nil then MC.track_drop(tk)end
MC.track_put(tk,data.t,tonumber(bI[group[1]])or 0,tonumber(bI[group[2]or""])or 0,tonumber(bI[group[3]or""])or 0,0)end
end
if(data.sn or 0)>0 then
local t=G.cabinet_by_id(ab,data.id)if t~=nil then G.each_sound(aj(ab),data.sn,function(name)G.play(ab,name,t)end)end
end
end
function G.view_smooth(a7,id)
local cR,who=G.view_of(a7,id)if cR==nil or type(a7.smooth)~="table"or OF.machines==nil then return cR,who end
local key=a7.key..":"..tostring(id)
local out={}for k,v in pairs(cR)do out[k]=v end
for cS,group in ipairs(a7.smooth)do
local a,b,c=OF.machines.track_at("cab"..key..":"..cS)if a~=nil then
out[group[1]]=a
if group[2]~=nil then out[group[2]]=b end
if group[3]~=nil then out[group[3]]=c end
end
end
return out,who
end
G.PLAYOUT_MOST=8
function G.view_of(bq,id)
local key=bq.key..":"..tostring(id)
local v=G.views[key]if v==nil then return nil end
local now=J()if now-v.at>90 then return nil end
local cH,bU=v.P,now-v.at
local aR=OF.machines
local ak=v.buf
if ak~=nil and#ak>1 and aR~=nil and type(aR.track_at)=="function"then
aR.track_at("cabclk"..key)
local S=aR.tracks~=nil and aR.tracks["cabclk"..key]or nil
local rt=S~=nil and S.rt or nil
if rt~=nil then
local pick,aF=ak[1],nil
for i=2,#ak do if ak[i].t<=rt then pick=ak[i]end end
for i=1,#ak do if aF==nil and ak[i].t>pick.t then aF=ak[i]end end
cH,bU=pick.P,ag(0,rt-pick.t)if type(bq.blend)=="function"and aF~=nil and rt>pick.t and aF.t-pick.t<=G.BLEND_GAP then
local bV=aF.t-pick.t
local ok,B=pcall(bq.blend,pick.P,aF.P,min(1,(rt-pick.t)/bV),bV)if ok and type(B)=="table"then cH=B end
end
end
end
cH.age=bU
return cH,v.who
end
G.BLEND_GAP=12
function G.copy_pic(A)
local out={}for k,v in pairs(A)do out[k]=v end
return out
end
function G.blend_list(la,lb,u,a8)if type(la)~="table"then return la end
if type(lb)~="table"or#lb==0 then return la end
local out,used={},{}
local r2=a8*a8
for i,a in ipairs(la)do
local best,co=nil,r2
for j,b in ipairs(lb)do
if not used[j]then
local d=(b.x-a.x)^2+(b.y-a.y)^2
if d<=co then best,co=j,d end
end
end
local c={}for k,v in pairs(a)do c[k]=v end
if best~=nil then
used[best]=true
local b=lb[best]c.x,c.y=a.x+(b.x-a.x)*u,a.y+(b.y-a.y)*u
end
out[i]=c
end
return out
end
G.HI_STORE="cabhi_"G.HI_ALL,G.HI_DAY="ofCbA","ofCbD"G.HI_KEYS={snake={"ofCbAsnake","ofCbDsnake"},bricks={"ofCbAbricks","ofCbDbricks"},neon={"ofCbAneon","ofCbDneon"},paddle={"ofCbApaddle","ofCbDpaddle"},pinball={"ofCbApinball","ofCbDpinball"},billiards={"ofCbAbilliards","ofCbDbilliards"},bowling={"ofCbAbowling","ofCbDbowling"},darts={"ofCbAdarts","ofCbDdarts"},hoops={"ofCbAhoops","ofCbDhoops"},volley={"ofCbAvolley","ofCbDvolley"},prism={"ofCbAprism","ofCbDprism"},}G.HALL_LISTS={"billiards","bowling","darts","hoops"}
function G.hi_keys(key)
local pair=G.HI_KEYS[key]if pair~=nil then return pair[1],pair[2]end
return G.HI_ALL..tostring(key),G.HI_DAY..tostring(key)end
local function al()
local now=OF.util.asks(OF.jail,"now")and OF.jail.now()or 0
if now<=0 then now=tonumber(OF.util.optional("get_time",0))or 0 end
return floor(now/86400)end
G.today=al
local function parse(text)
local out={}if type(text)~="string"then return out end
for score,name in string.gmatch(text,"(%d+):([^|]*)")do
out[#out+1]={score=tonumber(score),name=name}end
return out
end
local function pack(list)
local parts={}for k,e in ipairs(list)do
if k>G.HI_MOST then break end
parts[#parts+1]=string.format("%.0f:%s",e.score,e.name)end
return table.concat(parts,"|")end
G.parse_list,G.pack_list=parse,pack
function G.hi_lists(key)
local br,bs=G.hi_keys(key)
local all=gGlobalSyncTable~=nil and gGlobalSyncTable[br]or nil
local cp=gGlobalSyncTable~=nil and gGlobalSyncTable[bs]or nil
return parse(all),parse(cp)end
local function aS(key)
local text=OF.util.asks(OF.util,"stored")and OF.util.stored(G.HI_STORE..key,"")or""
local cq,all,cT=string.match(tostring(text or""),"^(%d*)#([^#]*)#(.*)$")return tonumber(cq)or 0,parse(all),parse(cT)end
local function aT(list,score,name)list[#list+1]={score=score,name=name,new=true}table.sort(list,function(a,b)if a.score~=b.score then return a.score>b.score end
return(a.new and 1 or 0)<(b.new and 1 or 0)end)
local place=nil
for k,e in ipairs(list)do if e.new then place=k end e.new=nil end
while#list>G.HI_MOST do table.remove(list)end
if place~=nil and place>G.HI_MOST then place=nil end
return place
end
function G.publish_lists(key)if not OF.util.is_host()then return false end
local cr,all,cs=aS(key)if cr~=al()then cs={}end
local bt,bu=G.hi_keys(key)
OF.util.publish(bt,pack(all))
OF.util.publish(bu,pack(cs))return true
end
function G.hear_hi(data,bL)if not OF.util.is_host()then return false end
local bw=bL
if bw==nil then bw=OF.util.asked_by(data)end
if bw==nil then return false end
local cU=gNetworkPlayers[bw]
local key=tostring(data.k or"")
local bW=G.GAMES[key]
local rate=bW~=nil and bW.rate or(key=="pinball"and(OF.pinball and OF.pinball.HI_RATE or 4000))or nil
if cU==nil or rate==nil then return false end
local score,b5=floor(tonumber(data.score)or 0),floor(tonumber(data.secs)or 0)if score<=0 or score>9999999 or score>(b5+5)*rate then return false end
return G.host_hi(key,bw,score)end
function G.host_hi(key,cV,score)if not OF.util.is_host()then return false end
local b6=gNetworkPlayers[cV or-1]score=floor(tonumber(score)or 0)if b6==nil or score<=0 or score>9999999 then return false end
local name=OF.util.plain and OF.util.plain(b6.name or"?")or(b6.name or"?")name=tostring(name):gsub("[|:#]",""):sub(1,G.HI_NAME)
local ct,all,td=aS(key)
local now=al()if ct~=now then td={}end
local pa=aT(all,score,name)
local pd=aT(td,score,name)if OF.util.asks(OF.util,"store")then
OF.util.store(G.HI_STORE..key,string.format("%.0f#%s#%s",now,pack(all),pack(td)))end
local bx,bz=G.hi_keys(key)
OF.util.publish(bx,pack(all))
OF.util.publish(bz,pack(td))G.lastHi={key=key,score=score,name=name,all=pa,day=pd}return true,pa,pd
end
function G.report(key,score,b7)score=floor(tonumber(score)or 0)if score<=0 then return false end
local data={ofp=G.PACKET_HI,k=key,score=score,secs=floor(tonumber(b7)or 0)}if OF.util.is_host()then return G.hear_hi(data,0)end
OF.util.send_to_host(data)return true
end
function G.report_score()if me==nil or me.reported or(me.G.score or 0)<=0 then return end
me.reported=true
local all=G.hi_lists(me.def.key)
local best=all[1]if best==nil or me.G.score>best.score then
local t=G.cabinet_by_id(me.def,me.id)if t~=nil then G.play(me.def,"best",t)end
end
if me.G.over then
local t=G.cabinet_by_id(me.def,me.id)if t~=nil then G.play(me.def,"over",t)end
end
me.scoreSent=me.G.score
G.report(me.def.key,me.G.score,floor((me.G.frames or 0)/30))end
local av=nil
function G.day_watch()if not OF.util.is_host()then return end
local d=al()if d==av then return end
av=d
for _,key in ipairs(G.ORDER)do G.publish_lists(key)end
G.publish_lists("pinball")for _,key in ipairs(G.HALL_LISTS)do G.publish_lists(key)end
end
function G.tidy_today()
local list={}if not OF.util.is_host()then return list end
local now=al()for key,value in pairs(OF.store.load_all()or{})do
if string.sub(key,1,#G.HI_STORE)==G.HI_STORE then
local aU,all,cu=string.match(tostring(value or""),"^(%d*)#([^#]*)#(.*)$")aU=tonumber(aU)or 0
if cu~=nil and cu~=""and aU~=now then
list[#list+1]={keys={key},at=aU*86400,rewrite={[key]=string.format("%.0f#%s#",aU,all)}}end
end
end
return list
end
G.INK={screen={6,6,14},bezel={22,20,34},glow={120,255,220},gold={255,206,80},cyan={80,230,255},pink={255,80,190},lime={150,255,90},white={244,241,234},dim={120,116,140},red={255,70,80},violet={168,110,255},orange={255,150,60},}
local function fmt(n)
local s=tostring(floor(n or 0))
local out=s:reverse():gsub("(%d%d%d)","%1,"):reverse()if out:sub(1,1)==","then out=out:sub(2)end
return out
end
G.fmt=fmt
function G.line(C,b8,b9,cW,cX,w,c,a)
local dx,dy=cW-b8,cX-b9
local bX=bk(dx*dx+dy*dy)if bX<0.5 then return end
C.rotate(-math.deg(math.atan(dy,dx)),b8,b9)C.rect(b8,b9-w/2,bX,w,c,a)C.unrotate()end
function G.neon(C,cv,cw,x1,y1,w,c,a)G.line(C,cv,cw,x1,y1,w*2.8,c,0.30*a)G.line(C,cv,cw,x1,y1,w,{min(255,c[1]+90),min(255,c[2]+90),min(255,c[3]+90)},a)end
function G.dot(C,x,y,r,c,a)C.quad("glow",x-r*2.2,y-r*2.2,r*4.4,r*4.4,c,0.45*a)C.quad("disc",x-r,y-r,2*r,2*r,c,a)end
function G.glass(C,x,y,w,h,a,ca)
local I=G.INK
C.rect(x,y,w,h,I.screen,a)
local t=ca or I.violet
C.quad("glow",x-w*0.2,y-h*0.3,w*1.4,h*1.6,t,0.10*a)
local lines=floor(h/6)for k=0,lines-1,2 do C.rect(x,y+k*(h/lines),w,ag(1,h/lines*0.35),{0,0,0},0.18*a)end
end
function G.plate(C,x,y,w,h,a)
local H=OF.hud
if H~=nil and type(H.plate)=="function"then
H.plate(x,y,w,h,{alpha=(a or 1)*(C.k or 1),strip="accent"})return
end
C.rect(x,y,w,h,C.INK,0.92*(a or 1))end
function G.strip(C,u,key,score,x,y,w,a)
local all=G.hi_lists(key)
local best=all[1]
local I=G.INK
local h=40*u
G.plate(C,x,y,w,h,a)C.rect(x,y+h-3*u,w,3*u,C.ACC,a)G.say(fmt(score),x+16*u,y+h/2,0.42*u,I.white,a)
local ap,aV=best and best.score or 0,best and best.name or"-"
local aW=score>ap and score>0
if aW then ap,aV=score,OF.lang.t("YOU")end
local word=OF.lang.fill("HI @ @",fmt(ap),aV)
local bM=aW and(J()%20<10)and I.gold or I.cyan
G.say(word,x+w-16*u,y+h/2,0.36*u,bM,a,"right")end
function G.board(C,u,key,x,y,w,h,a,tab,mine)
local all,cx=G.hi_lists(key)
local list=tab==2 and cx or all
local I=G.INK
G.plate(C,x,y,w,h,a)
local aN=52*u
local cb={OF.lang.t("ALL TIME"),OF.lang.t("TODAY")}for k=1,2 do
local tx=x+(k-1)*w/2
local on=k==tab
C.rect(tx+4*u,y+4*u,w/2-8*u,aN-8*u,on and C.ACC or I.bezel,a)G.say(cb[k],tx+w/4,y+aN/2,0.34*u,on and C.INK or I.dim,a,"center")end
local row=(h-aN-10*u)/G.HI_MOST
local s=min(0.36*u,row/70)for k=1,G.HI_MOST do
local e=list[k]
local ry=y+aN+(k-1)*row+row/2
local aX=mine~=nil and e~=nil and mine.score==e.score and mine.name==e.name
local c=k==1 and I.gold or(k<=3 and I.cyan or I.white)if aX then
local on=J()%16<10
C.rect(x+6*u,ry-row/2+2*u,w-12*u,row-4*u,C.ACC,on and 0.85*a or 0.35*a)c=C.INK
end
G.say(string.format("%.0f",k),x+18*u,ry,s,aX and C.INK or I.dim,a,nil,"row")if e~=nil then
G.say(e.name,x+64*u,ry,s,c,a,nil,"row")G.say(fmt(e.score),x+w-18*u,ry,s,c,a,"right","row")else
G.say("- - -",x+64*u,ry,s,I.dim,0.6*a,nil,"row")end
end
end
function G.rand(cY)cY.r=((cY.r or 1)*1103515245+12345)%2147483648
return cY.r/2147483648
end
local aY="0123456789abcdefghijklmnopqrstuvwxyz"
function G.b36(n,width)n=ag(0,floor(n or 0))
local out=""for _=1,width do
local d=n%36
out=aY:sub(d+1,d+1)..out
n=floor(n/36)end
return out
end
function G.unb36(text)
local n=0
for k=1,#(text or"")do
local d=aY:find(text:sub(k,k),1,true)if d==nil then return 0 end
n=n*36+d-1
end
return n
end
G.VIEW={top=92,side=380,gap=40,margin=60}G.OVER_HINTS={{key="A",label="Play again"},{key="Y",label="Step off"}}G.ROW_K=2.1
G.HEAD_K=2.4
function G.say(text,x,cy,scale,c,a,aO,kind)
local H=OF.hud
text=tostring(text or"")if text==""then return 0 end
if H~=nil and type(H.text_mid)=="function"and H.TYPE~=nil then
local token=kind=="row"and"row"or"heading"
local cc=(scale or 0.4)/H.TYPE[token].scale*(kind=="row"and G.ROW_K or G.HEAD_K)return H.text_mid(text,x,cy,token,c,floor(255*ag(0,min(1,(a or 1)*(OF.edge.k or 1)))),aO or"left",cc)end
local C=OF.edge
if aO=="center"then x=x-C.width(text,scale)/2 elseif aO=="right"then x=x-C.width(text,scale)end
return C.text_cap(text,x,cy,scale,c,a)end
G.HUD_HOLDER="cabinet"G.hudHeld=false
function G.hold_game_hud(on)on=on==true
if on==G.hudHeld then return on end
G.hudHeld=on
if not OF.util.asks(OF.util,"hud_hide")then return on end
for _,name in ipairs({"HUD_DISPLAY_FLAG_LIVES","HUD_DISPLAY_FLAG_COIN_COUNT","HUD_DISPLAY_FLAG_STAR_COUNT","HUD_DISPLAY_FLAG_CAMERA_AND_POWER","HUD_DISPLAY_FLAG_CAMERA","HUD_DISPLAY_FLAG_POWER","HUD_DISPLAY_FLAG_KEYS","HUD_DISPLAY_FLAG_TIMER"})do
if type(_G[name])=="number"then OF.util.hud_hide(_G[name],G.HUD_HOLDER,on)end
end
return on
end
function G.overlay()G.hold_game_hud(me~=nil)if me==nil then return false end
if OF.util.menu_has_screen()then return false end
local C=OF.edge
if C==nil or type(C.unit)~="function"then return false end
local X=me.def
djui_hud_set_resolution(RESOLUTION_DJUI)
local u,cz,cZ=C.unit()me.openAt=(me.openAt or 0)+1
local a=min(1,me.openAt/8)
local V=G.VIEW
local bA=cZ-(V.top+76+40+50)*u
local bB=cz-2*(V.side+V.gap+V.margin)*u
local k=min(bA/X.H,bB/X.W)
local fw,fh=X.W*k,X.H*k
local x0=cz/2-fw/2
local y0=V.top*u+(1-a)*30*u
C.begin(a,u)G.frame(x0,y0,fw,fh,OF.lang.t(X.title or X.name),me.G.over and G.OVER_HINTS or X.hints,0.72)G.strip(C,u,X.key,me.G.score or 0,x0,y0+fh+26*u,fw,a)G.glass(C,x0,y0,fw,fh,a,X.tint)X.draw(C,X.pic(me.G),x0,y0,fw,fh,a,true)
local bC=min(V.side*u,x0-V.gap*u-V.margin*u)if me.G.over then
local bN,cA=min(fw*0.8,560*u),fh*0.86
local cd,by=x0+fw/2-bN/2,y0+fh*0.07
G.plate(C,cd-8*u,by-60*u,bN+16*u,cA+76*u,a)
local word=OF.lang.t("GAME OVER")G.say(word,cd+bN/2,by-30*u,0.6*u,G.INK.pink,a,"center")
local tab=(floor((J()-(me.overAt or 0))/150)%2)+1
local mine={score=me.G.score,name=OF.util.plain and OF.util.plain(gNetworkPlayers[0].name or""):gsub("[|:#]",""):sub(1,G.HI_NAME)or""}G.board(C,u,X.key,cd,by,bN,cA,a,tab,mine)elseif bC>200*u then
G.board(C,u,X.key,x0+fw+V.gap*u,y0,bC,min(fh,620*u),0.9*a,(floor(J()/240)%2)+1,nil)end
C.finish()return true
end
local function project(x,y,z)
local out={x=0,y=0,z=0}if type(djui_hud_world_pos_to_screen_pos)~="function"then return nil end
local ok,on=pcall(djui_hud_world_pos_to_screen_pos,{x=x,y=y,z=z},out)if not ok or not on then return nil end
return out.x,out.y
end
local aB,am=-1,{}
function G.played()
local f=J()if f==aB then return am end
aB=f
local list=am
for k=#list,1,-1 do list[k]=nil end
local bD=gNetworkPlayers[0]for i=1,(MAX_PLAYERS or 16)-1 do
local m,bO=gMarioStates[i],gNetworkPlayers[i]
local bY=m~=nil and G.ACTS[OF.act.of(m)or 0]or nil
local a9=bY~=nil and G.GAMES[bY.key]or nil
if a9~=nil and bO~=nil and bO.connected and bD~=nil
and bO.currLevelNum==bD.currLevelNum and bO.currAreaIndex==bD.currAreaIndex
and not O(i,"c"..a9.key..":"..tostring(m.actionArg or 0))then
local t=G.cabinet_by_id(a9,m.actionArg or 0)if t~=nil then list[#list+1]={t=t,def=a9,i=i}end
end
end
return list
end
function G.world_screens()
local C=OF.edge
if C==nil or type(C.unit)~="function"then return false end
local s=gLakituState
if s==nil or s.pos==nil then return false end
local list=nil
for _,e in ipairs(G.played())do
local t=e.t
local c_,c0,c1=G.to_world(t,0,G.SCREEN_Y,G.SCREEN_Z)
local dx,dy,dz=s.pos.x-c_,s.pos.y-c0,s.pos.z-c1
local d=dx*dx+dy*dy+dz*dz
local c2,_,c3=G.to_world(t,0,0,1)if d<G.ATTRACT_NEAR*G.ATTRACT_NEAR and(c2-t.x)*dx+(c3-t.z)*dz>0 then
list=list or{}list[#list+1]={t=t,d=d}end
end
if list==nil or OF.util.menu_has_screen()then return false end
if#list>1 then table.sort(list,function(p,q)return p.d>q.d end)end
djui_hud_set_resolution(RESOLUTION_DJUI)
local u,c4,c5=C.unit()
local drawn=0
C.begin(1,u)for _,e in ipairs(list)do
local t,bE=e.t,e.t.def
local db=G.view_smooth(bE,t.id)if db~=nil then
local c6,c7,c8=G.to_world(t,-G.SCREEN_W/2,G.SCREEN_Y+G.SCREEN_H/2,G.SCREEN_Z)
local rx,c9,rz=G.to_world(t,G.SCREEN_W/2,G.SCREEN_Y-G.SCREEN_H/2,G.SCREEN_Z)
local ce,cB=project(c6,c7,c8)
local cf,by=project(rx,c9,rz)if ce~=nil and cf~=nil then
local cC,cD=min(ce,cf),min(cB,by)
local w,h=ah(cf-ce),ah(by-cB)if w>12 and h>8 and w<c4 and h<c5 then
local bF=ag(0,min(1,(G.ATTRACT_NEAR-bk(e.d))/300))G.glass(C,cC,cD,w,h,bF,bE.tint)bE.draw(C,db,cC,cD,w,h,bF,false)drawn=drawn+1
end
end
end
end
C.finish()return drawn>0
end
function G.watch_overlay()if me~=nil or OF.util.menu_has_screen()then return false end
local C=OF.edge
if C==nil or type(C.unit)~="function"then return false end
local m=gMarioStates[0]if m==nil or m.pos==nil then return false end
local best,cE,bdef=nil,G.WATCH_NEAR*G.WATCH_NEAR,nil
for _,e in ipairs(G.played())do
local t,bZ=e.t,e.def
local d=(t.x-m.pos.x)^2+(t.z-m.pos.z)^2
if d<cE and G.view_of(bZ,t.id)~=nil then best,cE,bdef=t,d,bZ end
end
if best==nil then return false end
local dc,who=G.view_smooth(bdef,best.id)djui_hud_set_resolution(RESOLUTION_DJUI)
local u,da,cF=C.unit()
local bP=0.30*cF
local bd=bP*bdef.W/bdef.H
local bf,bg=da-bd-60*u,cF*0.30
C.begin(1,u)
local cG=who~=nil and gNetworkPlayers[who]or nil
G.plate(C,bf-12*u,bg-64*u,bd+24*u,bP+76*u,1)C.rect(bf-12*u,bg-64*u,bd+24*u,6*u,C.ACC,1)if cG~=nil then G.say(cG.name or"?",bf,bg-34*u,0.34*u,C.PAPER,1)end
G.say(fmt(dc.score or 0),bf+bd,bg-34*u,0.38*u,G.INK.gold,1,"right")G.glass(C,bf,bg,bd,bP,1,bdef.tint)bdef.draw(C,dc,bf,bg,bd,bP,1,false)C.finish()return true
end
function G.use_label(m)if me~=nil then return nil end
local t=G.in_reach(m)if t==nil then return nil end
return{x=t.x,y=t.y+40,z=t.z,word="Play"}end
function G.audit_show(key,over)
local aZ=key~=nil and G.GAMES[key]or nil
if aZ==nil then me=nil return false end
local cg=aZ.new(12345,nil)for _=1,90 do cg.heard={}aZ.step(cg,aZ.bot(cg),nil)end
if over then cg.over,cg.score=true,ag(cg.score,700)end
me={def=aZ,id=1,G=cg,from={x=0,y=0,z=0},ease=1,pending={},openAt=20,lastInput=J(),reported=true,overAt=J()-30,audit=true}return true
end
function G.forget()G.views={}G.forget_scans()G.forget_solids()me=nil
return true
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_STREAM,{fields={k="str",id="int",s="str",sc="int",sn="int",from="gi",t="int?"}},G.hear_stream)
OF.packet_kind(G.PACKET_HI,{fields={k="str",score="int",secs="int"}},
function(data)G.hear_hi(data,nil)end)end
hook_event(HOOK_MARIO_UPDATE,function(m)G.hold_god(m)G.hold_size(m)end,OF.LOCAL_MARIO)hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)G.mario_frame(m)end,OF.LOCAL_MARIO)hook_event(HOOK_BEFORE_SET_MARIO_ACTION,function(m,bG)return G.action_door(m,bG)end)at_load("hook_event",HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,G.geometry_allowed)hook_event(HOOK_UPDATE,function()G.solid_frame()G.day_watch()end)G.HUD_SHARED=G.HUD_SHARED or{}
function G.hud_share(fn)if type(fn)=="function"then table.insert(G.HUD_SHARED,fn)end
end
function G.hud_frame()if OF.util.menu_has_screen()then
G.hold_game_hud(me~=nil)return
end
G.world_screens()if not G.overlay()then G.watch_overlay()end
for _,fn in ipairs(G.HUD_SHARED)do
if type(OF.hud_reset_params)=="function"then OF.hud_reset_params()end
fn()end
end
hook_event(HOOK_ON_LEVEL_INIT,function()G.forget()end)hook_event(HOOK_ON_DEATH,function(m)return G.veto(m)end)hook_event(HOOK_ALLOW_HAZARD_SURFACE,function(m)return G.veto(m)end)
function G.ready()return true
end
