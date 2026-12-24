OF=OF or{}
OF.shootmove=OF.shootmove or{}
local G=OF.shootmove
G.MODES={shooter=true,turncoat=true,oitc=true,bounty=true,rocketarena=true,snd=true,
fuserush=true}
G.MANTLE_MIN,G.MANTLE_MAX,G.LOW_TOP=45,230,120
G.MANTLE_REACH,G.MANTLE_ONTO,G.MANTLE_HEAD,G.VAULT_THIN=80,30,150,70
G.AIR_REACH=150
G.DIVE_EVERY=45
G.DIVE_UP,G.DIVE_ADD=20,15
G.KNIFE_FRAMES,G.KNIFE_HIT=18,6
G.KNIFE_WINDOW=4
G.KNIFE_REACH,G.LUNGE_REACH,G.KNIFE_CONE=140,300,0.7
G.KNIFE_EVERY=24
G.KNIFE_TAP=6
G.KNIFE_SLOP=110
G.PACKET_KNIFE="s2knife"
G.MOUSE_KNIFE=type(M_MOUSE_BUTTON)=="number"and M_MOUSE_BUTTON or 2
local function N()
return OF.util.optional("get_global_timer",0)or 0
end
local function has(v,b)return(v or 0)&(b or 0)~=0 end
local function ao(v)return((math.floor(v)+0x8000)&0xFFFF)-0x8000 end
local S={diveAt=-9999,diving=false,mantle=nil,knife=nil,knifeReady=0,
boost=false,objs={},walked={},mouseWas=0,fromVictim={}}
G.state=S
function G.mode_on(aN)
if aN==nil then return false end
if aN.shooterMoves==false then return false end
return aN.shooterMoves==true or G.MODES[aN.key]==true
end
function G.live(m)
local modes=OF.gamemodes
if modes==nil or type(modes.current)~="function"then return false end
local aY=OF.util.asks(modes,"is_waiting")and modes.is_waiting()
if modes.state()~=modes.ACTIVE and not aY then return false end
if not G.mode_on(modes.current())then return false end
if OF.groups.plays(0)==false then return false end
if not OF.util.can_play(0)then return false end
if modes.is_out(0)then return false end
m=m or gMarioStates[0]
return m~=nil
end
local function aB(bn)
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.ACTIVE then return false end
if not G.mode_on(modes.current())then return false end
return OF.util.can_play(bn)
end
local aO={}
do
local function sub(name,into)
local a,b=_G[name],_G[into]
if type(a)=="number"and type(b)=="number"then aO[a]=b end
end
sub("ACT_DOUBLE_JUMP","ACT_JUMP")
sub("ACT_TRIPLE_JUMP","ACT_JUMP")
sub("ACT_SPECIAL_TRIPLE_JUMP","ACT_JUMP")
sub("ACT_FLYING_TRIPLE_JUMP","ACT_JUMP")
sub("ACT_BACKFLIP","ACT_JUMP")
sub("ACT_SIDE_FLIP","ACT_JUMP")
sub("ACT_LONG_JUMP","ACT_JUMP")
sub("ACT_WALL_KICK_AIR","ACT_FREEFALL")
sub("ACT_GROUND_POUND","ACT_FREEFALL")
sub("ACT_JUMP_KICK","ACT_FREEFALL")
sub("ACT_DIVE","ACT_FREEFALL")
sub("ACT_FORWARD_ROLLOUT","ACT_FREEFALL")
sub("ACT_BACKWARD_ROLLOUT","ACT_FREEFALL")
sub("ACT_PUNCHING","ACT_IDLE")
sub("ACT_MOVE_PUNCHING","ACT_WALKING")
sub("ACT_SLIDE_KICK","ACT_WALKING")
sub("ACT_SLIDE_KICK_SLIDE","ACT_WALKING")
end
G.SUB=aO
local ap={}
for _,name in ipairs({"ACT_TRIPLE_JUMP","ACT_SPECIAL_TRIPLE_JUMP","ACT_FLYING_TRIPLE_JUMP"})do
if type(_G[name])=="number"then ap[_G[name]]=true end
end
function G.substitute(m,U)
if m==nil or m.playerIndex~=0 or not G.live(m)then return nil end
if U==ACT_DIVE and S.diving then return nil end
if U==ACT_GROUND_POUND and OF.util.asks(OF.hordearms,"pounding_now")and OF.hordearms.pounding_now()then
return nil
end
if U==ACT_DIVE_SLIDE and OF.util.asks(OF.arms,"lie_down")and OF.arms.ACT_PRONE~=nil then
OF.arms.lie_down(m,m.forwardVel or 0,true)
return OF.arms.ACT_PRONE
end
if U==ACT_LEDGE_GRAB and G.ACT_MANTLE~=nil then
local aP=G.find_ledge(m,true)
if aP~=nil then
S.mantle=aP
return G.ACT_MANTLE
end
end
local into=aO[U]
if into~=nil and ap[U]and OF.util.asks(OF.cheats,"is_on")and OF.cheats.is_on("triples")then
S.boost=true
end
return into
end
hook_event(HOOK_BEFORE_SET_MARIO_ACTION,function(m,a0)
return G.substitute(m,a0)
end)
local function aQ(x,y,z,dx,dy,dz)
local aa=OF.util.optional("collision_find_surface_on_ray",nil,x,y,z,dx,dy,dz)
if aa==nil or aa.surface==nil or aa.hitPos==nil then return nil end
return aa.hitPos.x,aa.hitPos.y,aa.hitPos.z,aa.surface
end
function G.find_ledge(m,a1)
if m==nil or m.pos==nil then return nil end
local yaw=m.faceAngle.y
if(m.intendedMag or 0)>8 and m.intendedYaw~=nil then
local d=math.abs(ao(m.intendedYaw-yaw))
if d<0x2000 or a1 then yaw=m.intendedYaw end
end
local dx,dz=sins(yaw),coss(yaw)
local x,y,z=m.pos.x,m.pos.y,m.pos.z
local hx,_,hz,ae=aQ(x,y+30,z,dx*G.MANTLE_REACH,0,dz*G.MANTLE_REACH)
if hx==nil then
hx,_,hz,ae=aQ(x,y+90,z,dx*G.MANTLE_REACH,0,dz*G.MANTLE_REACH)
end
if hx==nil or ae==nil or ae.normal==nil then return nil end
if math.abs(tonumber(ae.normal.y)or 0)>0.3 then return nil end
local nx,nz=tonumber(ae.normal.x)or 0,tonumber(ae.normal.z)or 0
if nx*dx+nz*dz>-0.55 then return nil end
local wall=math.sqrt((hx-x)^2+(hz-z)^2)
local aR=a1 and G.AIR_REACH or G.MANTLE_MAX
local tx,tz=hx+dx*G.MANTLE_ONTO,hz+dz*G.MANTLE_ONTO
local top=OF.util.optional("find_floor_height",nil,tx,y+aR+20,tz)
if type(top)~="number"or top<-10000 then return nil end
local h=top-y
if h<G.MANTLE_MIN or h>aR then return nil end
if a1 and h>G.MANTLE_MAX then return nil end
local a2=OF.util.optional("find_ceil_height",nil,tx,top+10,tz)
if type(a2)=="number"and a2-top<G.MANTLE_HEAD then return nil end
if aQ(x,top+40,z,dx*(wall+G.MANTLE_ONTO),0,dz*(wall+G.MANTLE_ONTO))~=nil then
return nil
end
local out={x=tx,y=top,z=tz,h=h,yaw=ao(yaw),wall=wall,
sx=x,sy=y,sz=z,low=h<=G.LOW_TOP,vault=false}
local a3=OF.util.asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
if a3~=nil and type(a3.mantle_refused)=="function"then
local ok,no=pcall(a3.mantle_refused,m,tx,top,tz)
if ok and no==true then return nil end
end
if out.low then
local fx,fz=hx+dx*(G.VAULT_THIN+40),hz+dz*(G.VAULT_THIN+40)
local aS=OF.util.optional("find_floor_height",nil,fx,top+20,fz)
local aC=OF.util.optional("find_floor_height",nil,hx+dx*G.VAULT_THIN,
top+20,hz+dz*G.VAULT_THIN)
if type(aS)=="number"and aS>-10000 and aS<top-60 and type(aC)=="number"
and aC<top-30 and aQ(tx,top+40,tz,dx*80,0,dz*80)==nil then
out.vault,out.far=true,aS
end
end
return out
end
G.PATH={
high={n=26,h=180,rise={{0,0},{3,0},{7,85},{15,140},{21,180},{25,180}},
fwd={{0,0},{7,0},{15,8},{21,34},{25,34}}},
low={n=16,h=80,rise={{0,0},{3,0},{9,90},{12,80},{15,80}},
fwd={{0,0},{3,0},{9,22},{12,34},{15,34}}},
}
G.HANDS_ON=7
G.VAULT_OFF=9
local function ag(keys,f)
for i=1,#keys-1 do
local a,b=keys[i],keys[i+1]
if f>=a[1]and f<=b[1]then
local t=(f-a[1])/(b[1]-a[1])
t=t*t*(3-2*t)
return a[2]+(b[2]-a[2])*t
end
end
return keys[#keys][2]
end
G.along=ag
function G.mantle_at(ml,f)
local bB=ml.low and G.PATH.low or G.PATH.high
local aH=ag(bB.rise,f)
local a4=bB.h
local h=ml.h
local y
if ml.low then
y=aH*h/a4
elseif f>=G.HANDS_ON then
y=aH+(h-a4)
else
local at=ag(bB.rise,G.HANDS_ON)
y=aH*math.max(0,at+h-a4)/at
end
local onto=math.max(1,ml.wall+G.MANTLE_ONTO)
local fw=ag(bB.fwd,f)/34*onto
return ml.sx+sins(ml.yaw)*fw,ml.sy+y,ml.sz+coss(ml.yaw)*fw
end
local J=nil
local X=nil
if type(allocate_mario_action)=="function"then
local ok,id=pcall(allocate_mario_action,(ACT_GROUP_AUTOMATIC or 0x1C0)
|(ACT_FLAG_ALLOW_FIRST_PERSON or 0x4000000))
if ok then J=id end
ok,id=pcall(allocate_mario_action,(ACT_GROUP_MOVING or 0x040)|(ACT_FLAG_MOVING or 0x400)
|(ACT_FLAG_ALLOW_FIRST_PERSON or 0x4000000))
if ok then X=id end
end
G.ACT_MANTLE,G.ACT_LUNGE=J,X
local function al(m,f,low)
local name=low and"of_mv_mantle_low"or"of_mv_mantle"
if OF.util.asks(OF.anim,"wear")then OF.anim.wear(m,name,f)end
end
local function av(m)
local arg=m.actionArg or 0
local low=arg&0x100~=0
if m.playerIndex==0 and S.mantle~=nil then
low=S.mantle.low==true
local P0=low and G.PATH.low or G.PATH.high
m.actionArg=P0.n|(low and 0x100 or 0)|(S.mantle.vault and 0x200 or 0)
end
local bD=low and G.PATH.low or G.PATH.high
local t=m.actionTimer or 0
m.actionTimer=t+1
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
local f=math.min(bD.n-1,t)
al(m,f,low)
if m.playerIndex~=0 then
return 0
end
local aZ=S.mantle
if aZ==nil then return set_mario_action(m,ACT_FREEFALL or 0x0100088C,0)end
local x,y,z=G.mantle_at(aZ,f)
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.faceAngle.y=aZ.yaw
if m.marioObj~=nil then m.marioObj.header.gfx.angle.y=aZ.yaw end
if aZ.vault and f>=G.VAULT_OFF then
S.mantle=nil
m.forwardVel=22
m.vel.y=6
return set_mario_action(m,ACT_FREEFALL or 0x0100088C,0)
end
if t>=bD.n-1 then
S.mantle=nil
m.pos.y=aZ.y
return set_mario_action(m,ACT_IDLE or 0x0C400201,0)
end
return 0
end
if J~=nil then
hook_mario_action(J,{every_frame=av})
end
function G.start_mantle(m,ab)
if J==nil or ab==nil then return false end
S.mantle=ab
local bE=ab.low and G.PATH.low or G.PATH.high
local arg=bE.n|(ab.low and 0x100 or 0)|(ab.vault and 0x200 or 0)
if OF.anim~=nil and type(OF.anim.let_go)=="function"then OF.anim.let_go(m)end
set_mario_action(m,J,arg)
return true
end
function G.stows(m)
return m~=nil and J~=nil and m.action==J
end
local a5={}
for _,name in ipairs({"ACT_JUMP","ACT_FREEFALL","ACT_AIR_HIT_WALL"})do
if type(_G[name])=="number"then a5[_G[name]]=true end
end
function G.try_dive(m)
if m==nil or m.playerIndex~=0 or not G.live(m)then return false end
if not(OF.util.asks(OF.shooter,"sprinting")and OF.shooter.sprinting())then return false end
local now=N()
if now-S.diveAt<G.DIVE_EVERY then return false end
if m.action~=ACT_WALKING then return false end
S.diveAt=now
S.diving=true
m.vel.y=G.DIVE_UP
m.forwardVel=math.min(48,(m.forwardVel or 0)+G.DIVE_ADD)
set_mario_action(m,ACT_DIVE,1)
S.diving=false
return true
end
function G.knife_blocked(m)
local aT=OF.gamemodes.current()
if aT==nil or aT.knifeOff==true then return true end
if OF.util.menu_has_screen()then return true end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then return true end
if OF.util.asks(OF.arms,"picking")and OF.arms.picking()then return true end
local bC=OF.turncoatgear~=nil and OF.turncoatgear.state or nil
if bC~=nil and(bC.open or bC.placing~=nil)then return true end
if type(aT.prompt_now)=="function"then
local ok,bo=pcall(aT.prompt_now)
if ok and bo~=nil then return true end
end
if OF.util.asks(OF.shooter,"actions_held")and OF.shooter.actions_held(m)then return true end
local a=m.action or 0
if(J~=nil and a==J)or(OF.arms~=nil and a==OF.arms.ACT_PRONE)then return true end
if OF.util.has_flag(a,ACT_FLAG_SWIMMING or 0)or OF.util.has_flag(a,ACT_FLAG_HANGING or 0)then
return true
end
return false
end
function G.knifing()
local k=S.knife
return k~=nil and N()-k.at<G.KNIFE_FRAMES
end
function G.knife_frame()
local k=S.knife
if k==nil then return nil end
local f=N()-k.at
if f>=G.KNIFE_FRAMES then return nil end
return f
end
function G.target(m,bf,yaw)
local best,aw=nil,bf
local bw,bx=sins(yaw),coss(yaw)
for _,entry in ipairs(OF.util.connected_players())do
local ax=entry.localIndex
local o=gMarioStates[ax]
if ax~=0 and o~=nil and o.pos~=nil and OF.util.in_fight(ax)
and not(OF.teams.in_play()and OF.teams.same(0,ax))
and OF.util.action_group(o.action)~=OF.util.action_group(ACT_GROUP_CUTSCENE)then
local dx,dy,dz=o.pos.x-m.pos.x,o.pos.y-m.pos.y,o.pos.z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
if d<aw and math.abs(dy)<150 and(d<40 or(dx*bw+dz*bx)/d>G.KNIFE_CONE)then
best,aw=entry,d
end
end
end
return best,aw
end
function G.knife_press(m)
m=m or gMarioStates[0]
if m==nil or not G.live(m)or G.knife_blocked(m)then return false end
local now=N()
if now<S.knifeReady then return false end
S.knifeReady=now+G.KNIFE_EVERY
local yaw=m.faceAngle.y
if OF.util.asks(OF.arms,"view_yaw")then yaw=OF.arms.view_yaw()or yaw end
local entry,d=G.target(m,G.LUNGE_REACH,yaw)
S.knife={at=now,hit=false,lunge=nil}
if OF.util.asks(OF.arms,"stop_reload")then OF.arms.stop_reload()
elseif OF.util.asks(OF.arms,"state")then OF.arms.state.reloadAt=nil end
if m.marioObj~=nil then
OF.util.optional("play_sound",nil,SOUND_ACTION_THROW or 0,m.marioObj.header.gfx.cameraToObject)
end
local at=nil
if entry==nil then
local a6=OF.gamemodes.current()
if a6~=nil and type(a6.knife_lunge_target)=="function"then
local ok,bp,_,bq=pcall(a6.knife_lunge_target,m,G.LUNGE_REACH,yaw)
if ok and type(bp)=="number"and type(bq)=="number"then
local bj,bk=bp-m.pos.x,bq-m.pos.z
at,d={x=bp,z=bq},math.sqrt(bj*bj+bk*bk)
end
end
end
if(entry~=nil or at~=nil)and d>G.KNIFE_REACH*0.8 and X~=nil then
local g=OF.util.action_group(m.action)
if g==OF.util.action_group(ACT_GROUP_MOVING or 0x040)
or g==OF.util.action_group(ACT_GROUP_STATIONARY or 0)then
S.knife.lunge=entry~=nil and entry.localIndex or nil
S.knife.lungeAt=at
set_mario_action(m,X,0)
end
end
return true
end
function G.knife_tap(m)
return G.knife_press(m)
end
G.LUNGE_FRAMES,G.LUNGE_TOP=6,64
local function aD(m)
local t=m.actionTimer or 0
m.actionTimer=t+1
local yaw=m.faceAngle.y
local speed=G.LUNGE_TOP*(1-t/(G.LUNGE_FRAMES+2))
if m.playerIndex==0 then
local k=S.knife
local o=k~=nil and k.lunge~=nil and gMarioStates[k.lunge]or nil
local to=o~=nil and o.pos or(k~=nil and k.lungeAt)or nil
if to~=nil then
local dx,dz=to.x-m.pos.x,to.z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
yaw=ao(math.atan(dx,dz)*0x8000/math.pi)
speed=math.max(0,math.min(speed,d-G.KNIFE_REACH*0.6))
end
m.faceAngle.y=yaw
end
m.forwardVel=speed
m.vel.x,m.vel.z=speed*sins(yaw),speed*coss(yaw)
m.slideVelX,m.slideVelZ=m.vel.x,m.vel.z
local step=perform_ground_step(m)
if step==(GROUND_STEP_LEFT_GROUND or 0)then
return set_mario_action(m,ACT_FREEFALL or 0x0100088C,0)
end
if m.marioObj~=nil then m.marioObj.header.gfx.angle.y=yaw end
set_mario_animation(m,MARIO_ANIM_RUNNING or 0x72)
if t>=G.LUNGE_FRAMES then
return set_mario_action(m,(m.intendedMag or 0)>2 and ACT_WALKING or ACT_IDLE,0)
end
return 0
end
if X~=nil then
hook_mario_action(X,{every_frame=aD})
end
function G.knife_strike(m)
local yaw=m.faceAngle.y
if OF.util.asks(OF.panes,"melee")then
pcall(OF.panes.melee,m.pos.x,m.pos.y,m.pos.z,OF.util.asks(OF.arms,"view_yaw")and OF.arms.view_yaw()
or yaw,G.KNIFE_REACH)
end
if(S.knife==nil or(S.knife.lunge==nil and S.knife.lungeAt==nil))and OF.util.asks(OF.arms,"view_yaw")then
yaw=OF.arms.view_yaw()or yaw
end
local ah=OF.gamemodes.current()
if ah~=nil and type(ah.knife_actor)=="function"then
local ok,bz=pcall(ah.knife_actor,m,G.KNIFE_REACH,yaw)
if ok and bz==true then
if OF.util.asks(OF.arms,"state")then
OF.arms.state.mark={at=N(),kind="body"}
if OF.util.asks(OF.arms,"play")then OF.arms.play("hit",nil,1)end
end
return true
end
if ah.armsNoPlayers==true then return false end
end
local entry=G.target(m,G.KNIFE_REACH,yaw)
if entry==nil or entry.np==nil then return false end
if ah~=nil and type(ah.arms_outgoing)=="function"then
local ok,f=pcall(ah.arms_outgoing,entry.localIndex)
if ok and f==0 then return true end
end
OF.util.send_to_player(entry.localIndex,OF.packet_stamp({ofp=G.PACKET_KNIFE,
k=network_global_index_from_local(0),v=entry.np.globalIndex,
x=math.floor(m.pos.x+0.5),y=math.floor(m.pos.y+0.5),z=math.floor(m.pos.z+0.5),
t=OF.util.asks(OF.arms,"round_frame")and OF.arms.round_frame()or 0,
s=G.knife_sharp()and 1 or nil}),false,{plain=true})
if OF.util.asks(OF.arms,"state")then
OF.arms.state.mark={at=N(),kind="body"}
if OF.util.asks(OF.arms,"play")then OF.arms.play("hit",nil,1)end
end
if OF.util.asks(OF.looks,"flash_player")then OF.looks.flash_player(entry.localIndex)end
return true
end
function G.knife_sharp()
local aU=OF.gamemodes.current()
if aU==nil or type(aU.knife_sharp)~="function"or aU.knifeSharpDamage==nil then return false end
local ok,yes=pcall(aU.knife_sharp)
return ok and yes==true
end
function G.knife_damage(data)
local aE=OF.gamemodes.current()
if data~=nil and data.s==1 and aE~=nil and type(aE.knife_sharp)=="function"then
local sharp=tonumber(aE.knifeSharpDamage)
if sharp~=nil then return sharp end
end
local d=aE~=nil and tonumber(aE.knifeDamage)or nil
return d or 1000
end
G.STAB_FROM,G.STAB_SPEED,G.STAB_PING_MS=400,64,500
function G.stab_from_ok(data,aF)
local km=gMarioStates[aF]
if km==nil or km.pos==nil then return true end
local np=gNetworkPlayers[aF]
local ay=np~=nil and tonumber(np.ping)or 0
if ay==nil or ay<0 then ay=0 end
local frames=math.ceil(math.min(ay,G.STAB_PING_MS)/1000*30)+4
local room=G.STAB_FROM+G.STAB_SPEED*frames
local dx,dy,dz=km.pos.x-data.x,km.pos.y-data.y,km.pos.z-data.z
return dx*dx+dy*dy+dz*dz<=room*room
end
function G.hear_knife(data)
local me=gNetworkPlayers[0]
if me==nil or data.v~=me.globalIndex then return false end
local m=gMarioStates[0]
if not G.live(m)then return false end
local round=OF.gamemodes.current()
if round~=nil and round.armsNoPlayers==true then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then return false end
if(m.invincTimer or 0)>0 then return false end
local P=OF.util.local_from_global(data.k)
if P==nil or P==0 then return false end
if OF.teams.in_play()and OF.teams.same(0,P)then return false end
if OF.util.asks(OF.arms,"lobby_harm_ok")and not OF.arms.lobby_harm_ok()then return false end
local now=N()
if now-(S.fromVictim[data.k]or-999)<G.KNIFE_FRAMES then return false end
if not G.stab_from_ok(data,P)then return false end
local speed=math.sqrt((m.vel.x or 0)^2+(m.vel.z or 0)^2)
local aV=G.KNIFE_REACH+G.KNIFE_SLOP+speed*3
local function near(p)
local dx,dz=p.x-data.x,p.z-data.z
return dx*dx+dz*dz<=aV*aV and math.abs(p.y-data.y)<200
end
local ok=near(m.pos)
if not ok and OF.util.asks(OF.arms,"trail_at")then
local bA=gNetworkPlayers[P]
local br=bA~=nil and tonumber(bA.ping)or 0
local was=OF.arms.trail_at(math.min(br or 0,200)/1000*30)
if was~=nil then ok=near(was)end
end
if not ok then return false end
S.fromVictim[data.k]=now
local a7=OF.gamemodes.current()
if a7~=nil and type(a7.knife_hit)=="function"then
local good,bs=pcall(a7.knife_hit,P,data)
return good and bs~=false
end
if OF.util.asks(OF.arms,"live")and OF.arms.live()and OF.util.asks(OF.arms,"take_knife")then
return OF.arms.take_knife(data,P,G.knife_damage(data))
end
if OF.util.asks(OF.shooter,"hear_kill")then
return OF.shooter.hear_kill({k=data.k,v=data.v,m=1,c="knife"})==true
end
return false
end
OF.packet_kind(G.PACKET_KNIFE,{round=true,
fields={k="gi",v="gi",x="int",y="int",z="int",t="int?",s="int?"}},G.hear_knife)
G.BLADE={{0,40,30},{4,70,40},{6,-6,-6},{9,-24,-40},{13,30,10},{17,40,30}}
G.BLADE_FROM,G.BLADE_TO=1,16
G.KNIFE_SCALE=0.25
G.SHARP_SCALE=1.25
local function ai(f)
local B=G.BLADE
for i=1,#B-1 do
local a,b=B[i],B[i+1]
if f>=a[1]and f<=b[1]then
local t=(f-a[1])/(b[1]-a[1])
t=t*t*(3-2*t)
return a[2]+(b[2]-a[2])*t,a[3]+(b[3]-a[3])*t
end
end
return B[#B][2],B[#B][3]
end
G.blade_at=ai
G.BLADES={knife="of_wpn_knife_geo",cleaver="of_wpn_cleaver_geo"}
function G.blade_kind()
local a8=OF.util.asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
if a8==nil or type(a8.knife_kind)~="function"then return"knife"end
local ok,kind=pcall(a8.knife_kind)
return(ok and G.BLADES[kind or""]~=nil)and kind or"knife"
end
local R={}
local function am(kind)
kind=G.BLADES[kind or""]~=nil and kind or"knife"
if R[kind]==nil then
local id=OF.util.optional("smlua_model_util_get_id",nil,G.BLADES[kind])
R[kind]=(type(id)=="number"and id~=E_MODEL_ERROR_MODEL)and id or false
end
return R[kind]or nil
end
local function aj(aI)
local o=S.objs[aI]
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
S.objs[aI],S.walked[aI]=nil,nil
end
local function aJ(aK)
if aK==0 then return G.knife_frame()end
local W=OF.wpnanim
if W==nil or W.DOING==nil or W.DOING.knife==nil or type(W.cam_state)~="function"then return nil end
local cs=W.cam_state(aK)
if cs==nil or cs.headRotation==nil then return nil end
local az=W.unpack(cs.headRotation.z)
if az~=W.DOING.knife and az~=W.DOING.cleave then return nil end
local st=W.seat_state~=nil and W.seat_state(aK)or nil
return st~=nil and st.prog or 0,az==W.DOING.cleave and"cleaver"or"knife"
end
G.REMOTE_SCALE=1.2
S.swingF=S.swingF or{}
function G.swing_heard(a9,m,f)
local was=S.swingF[a9]
S.swingF[a9]=f
if f==nil or(was~=nil and f>=was)then return false end
local mo=m~=nil and m.marioObj or nil
if mo==nil or mo.header==nil or mo.header.gfx==nil then return false end
OF.util.optional("play_sound",nil,SOUND_ACTION_THROW or 0,mo.header.gfx.cameraToObject)
return true
end
function G.place_knife(m)
local O=m.playerIndex or 0
local f,kind=nil,"knife"
if O==0 then
if G.live(m)then f,kind=G.knife_frame(),G.blade_kind()end
elseif aB(O)then
f,kind=aJ(O)
G.swing_heard(O,m,f)
end
if f==nil or f<G.BLADE_FROM or f>G.BLADE_TO then
if S.objs[O]~=nil then aj(O)end
return false
end
local model=am(kind)
if model==nil then return false end
if S.objs[O]~=nil and S.bladeOf~=nil and S.bladeOf[O]~=model then aj(O)end
S.bladeOf=S.bladeOf or{}
S.bladeOf[O]=model
local aA,turn=ai(f)
local fp=O==0 and OF.util.asks(OF.shooter,"fps_on")and OF.shooter.fps_on()
local x,y,z,yaw
if fp then
local ex,ey,ez,dx,dy,dz=OF.util.view_axis()
if ex==nil then return false end
local h=math.sqrt(dx*dx+dz*dz)
if h<0.01 then return false end
local rx,rz=-dz/h,dx/h
local u=f/G.KNIFE_FRAMES
local side=14-26*u
local up=-10+8*math.sin(math.pi*u)
x,y,z=ex+dx*34+rx*side,ey+dy*34+up,ez+dz*34+rz*side
yaw=ao(math.atan(dx,dz)*0x8000/math.pi+turn*0x10000/360*0.5)
aA=aA*0.5+math.deg(math.asin(math.max(-1,math.min(1,dy))))
else
local bg=OF.util.optional("get_hand_foot_pos_x",nil,m,1)
local hy=OF.util.optional("get_hand_foot_pos_y",nil,m,1)
local bh=OF.util.optional("get_hand_foot_pos_z",nil,m,1)
if type(bg)~="number"or type(hy)~="number"or type(bh)~="number"then return false end
local was=S.walked[O]
if was~=nil then bg,hy,bh=bg+m.pos.x-was[1],hy+m.pos.y-was[2],bh+m.pos.z-was[3]end
S.walked[O]={m.pos.x,m.pos.y,m.pos.z}
local bt=m.marioObj~=nil and m.marioObj.header.gfx.angle.y or m.faceAngle.y
yaw=ao(bt+turn*0x10000/360)
x,y,z=bg,hy,bh
end
local o=S.objs[O]
if not OF.util.owns(o)then
o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,nil)
if o==nil then return false end
S.objs[O]=o
end
OF.util.optional("obj_scale",nil,o,G.KNIFE_SCALE*((O==0 and G.knife_sharp())and G.SHARP_SCALE or 1)
*(O~=0 and G.REMOTE_SCALE or 1))
local bl=ao(-aA*0x10000/360)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw,bl,0
local aq=o.header.gfx
aq.pos.x,aq.pos.y,aq.pos.z=x,y,z
aq.angle.x,aq.angle.y,aq.angle.z=bl,yaw,0
return true
end
function G.before(m)
if m==nil or m.playerIndex~=0 or m.controller==nil then return end
if not G.live(m)then
S.knife,S.mantle,S.boost=nil,nil,false
return
end
local pad=m.controller
local A,B,Z=A_BUTTON or 0x8000,B_BUTTON or 0x4000,Z_TRIG or 0x2000
local T=OF.arms
local edge=function(b)
if T~=nil and T.pad_edge~=nil then return T.pad_edge(b)end
return has(pad.buttonPressed,b)
end
local bi=OF.util.asks(OF.shooter,"flash_live")and OF.shooter.flash_live()
local ba=OF.gamemodes.current()
local bu=ba~=nil and type(ba.b_claimed)=="function"and ba.b_claimed()
local ad=OF.util.optional("djui_hud_get_mouse_buttons_down",0)or 0
if type(ad)~="number"then ad=0 end
local aG=has(ad,G.MOUSE_KNIFE)and not has(S.mouseWas,G.MOUSE_KNIFE)
local ak=has(ad,type(R_MOUSE_BUTTON)=="number"and R_MOUSE_BUTTON or 4)
S.mouseWas=ad
if aG or(not bi and not bu and edge(B)and not(T~=nil and T.fire_held~=nil and T.fire_held()
and not(T.pad_held~=nil and T.pad_held(B))))then
G.knife_press(m)
end
local take=OF.util.asks(OF.input,"take")
if take then OF.input.take(m,B)end
if take and OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then OF.input.take(m,Z)end
if edge(A)and not ak and S.mantle==nil and J~=nil and m.action~=J then
local g=OF.util.action_group(m.action)
local a_=g==OF.util.action_group(ACT_GROUP_STATIONARY or 0)
or g==OF.util.action_group(ACT_GROUP_MOVING or 0x040)
if a_ and(T==nil or m.action~=T.ACT_PRONE)then
local aW=G.find_ledge(m,false)
if aW~=nil and G.start_mantle(m,aW)then
if take then OF.input.take(m,A)end
end
end
end
if a5[m.action]and not ak and has(pad.buttonDown,A)and(m.intendedMag or 0)>16
and J~=nil then
local aX=G.find_ledge(m,true)
if aX~=nil then G.start_mantle(m,aX)end
end
end
function G.after(m)
if m==nil then return end
G.place_knife(m)
local A=OF.anim
local bb=A~=nil and A.wornBy~=nil and A.wornBy[m.playerIndex or 0]or nil
if bb~=nil and m.action~=J and string.find(bb,"of_mv_mantle",1,true)==1 then
A.let_go(m)
end
if m.playerIndex==0 and S.mantle~=nil and m.action~=J then S.mantle=nil end
if m.playerIndex~=0 or not G.live(m)then return end
local into=aO[m.action]
if into~=nil and not(m.action==ACT_DIVE and(N()-S.diveAt)<30)then
set_mario_action(m,into,0)
end
if S.boost then
S.boost=false
if m.action==ACT_JUMP and(m.vel.y or 0)<69 then m.vel.y=69 end
end
local f=G.knife_frame()
if f~=nil and f>=G.KNIFE_HIT and S.knife~=nil and not S.knife.hit then
local bd=G.knife_strike(m)==true
if bd or f>=G.KNIFE_HIT+G.KNIFE_WINDOW-1 then S.knife.hit=true end
end
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)
if m~=nil and m.playerIndex==0 then G.before(m)end
end,OF.LOCAL_MARIO)
hook_event(HOOK_MARIO_UPDATE,function(m)G.after(m)end)
hook_event(HOOK_ON_LEVEL_INIT,function()
S.objs,S.walked={},{}
S.knife,S.mantle=nil,nil
end)
G.SAME_AREA_WARP=WARP_TYPE_SAME_AREA or 3
function G.warped(aL)
if aL==G.SAME_AREA_WARP then return false end
S.objs,S.walked={},{}
return true
end
hook_event(HOOK_ON_WARP,function(aM)G.warped(aM)end)
function G.ready()
return type(G.live)=="function"and type(G.substitute)=="function"
end
