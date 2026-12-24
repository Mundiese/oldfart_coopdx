OF=OF or{}
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}
table.insert(OF.SLOT_NEEDS,function()return{E_MODEL_CHAIN_CHOMP}end)
OF.ring=OF.ring or{}
OF.PARTY_ARENAS=OF.PARTY_ARENAS or{
"bowser1","bowser2","bowser3","the_plate",
}
local bx=400
local az=1300
local aj=2000
local aI=1.5
local R=1.0
local aN=120*R
local ae=100
local aA=37
local bi,a6=160,100
local aB=75
local T=30
local a7=12
local a8=30
local a9=8
local aW=80
local ba=90
local N,ak,aa,O,ab=0,1,2,3,4
local G=24
local av=4
local bp=4
local al={one=1,two=2,three=3,four=4}
local function aO(players,pick)
local fixed=al[pick]
if fixed~=nil then return fixed end
return math.max(1,math.min(av,math.ceil((players or 1)/bp)))
end
local function aH()
return OF.gamemodes.option_showing("chompfever","chomps")or"crowd"
end
local ah="ofChompAt"
if type(OF.gamemodes.stream_codec)=="function"then
OF.gamemodes.stream_codec(ah,3,{rows=";",fields=" "})
end
local aP=10
local J={}
OF.gamemodes.hook("chompfever",HOOK_ON_LEVEL_INIT,function()
for i in pairs(J)do J[i]=nil end
end)
local aC=nil
local P={}
local aX={}
local aq=0
local function aJ(x,z,at)
local y=OF.util.optional("find_floor_height",nil,x,at.y+400,z)
if type(y)~="number"or y<at.y-600 then return at.y end
return y
end
local function a0(x,z,at)
local r=math.max(60,(OF.ring.radius()or 300)-aW)
local dx,dz=x-at.x,z-at.z
local d=math.sqrt(dx*dx+dz*dz)
if d<=r then return x,z,false end
return at.x+dx/d*r,at.z+dz/d*r,true
end
local function aD()
for i=#aX,1,-1 do aX[i]=nil end
aq=0
end
local red={}
local function bq()
for k=0,G-1 do red[k]=nil end
end
local function bj(x,z,at)
local aZ=math.atan(z-at.z,x-at.x)
if aZ<0 then aZ=aZ+2*math.pi end
return math.floor(aZ/(2*math.pi)*G)%G
end
local function a1(s,x,z)
return math.floor(math.atan(x-s.x,z-s.z)*32768/math.pi)%65536
end
local function br(count,at)
aD()
bq()
local r=(OF.ring.radius()or 300)*0.35
for i=1,count do
local a=(i-1)/count*2*math.pi+0.4
local s={x=at.x+math.sin(a)*r,z=at.z+math.cos(a)*r,
vx=0,vz=0,phase=N,
left=T+(i-1)*10,yaw=0,spun=0}
s.yaw=a1(s,at.x,at.z)
aX[i]=s
end
end
local function ag(index,at)
local taken={}
for i,s in ipairs(aX)do
if i~=index and s.target~=nil then taken[s.target]=true end
end
local free,any={},{}
for _,entry in ipairs(OF.ring.pushable())do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil
and OF.gamemodes.distance_to_place(at,entry.localIndex)~=nil then
table.insert(any,entry.localIndex)
if not taken[entry.localIndex]then table.insert(free,entry.localIndex)end
end
end
local bz=#free>0 and free or any
if#bz==0 then return nil end
return bz[math.random(1,#bz)]
end
local function ap(s,at)
local m=s.target~=nil and gMarioStates[s.target]or nil
if m~=nil and m.pos~=nil then
local dx,dz=m.pos.x-s.x,m.pos.z-s.z
if dx*dx+dz*dz>50*50 then s.yaw=a1(s,m.pos.x,m.pos.z)end
elseif at~=nil then
s.yaw=a1(s,at.x,at.z)
end
end
local function aE(s,at)
local w=s.yaw*math.pi/32768
s.vx,s.vz=math.sin(w)*aB,math.cos(w)*aB
s.phase,s.left=aa,ba
end
local function bA(index,at)
local s=aX[index]
s.left=s.left-1
local changed=false
if s.phase==N then
s.vx,s.vz=0,0
if s.target==nil then s.target=ag(index,at)end
s.yaw=(s.yaw+math.floor(65536/T))%65536
s.spun=(s.spun or 0)+math.floor(65536/T)
if s.left<=0 then
s.target=s.target or ag(index,at)
ap(s,at)
s.phase,s.left,changed=ak,a7,true
end
elseif s.phase==ak then
s.vx,s.vz=0,0
if s.left<=0 then
aE(s,at)
changed=true
end
elseif s.phase==ab then
s.vx,s.vz=0,0
if s.left<=0 then
ap(s,at)
aE(s,at)
changed=true
end
elseif s.phase==O then
s.vx,s.vz=0,0
if s.left<=0 then
if s.hit~=nil then red[s.hit]=true end
s.hit=nil
s.target=ag(index,at)
s.spun=0
s.phase,s.left,changed=N,T,true
end
end
local bS
s.x,s.z,bS=a0(s.x+s.vx,s.z+s.vz,at)
if s.phase==aa and(bS or s.left<=0)then
s.vx,s.vz=0,0
local k=bj(s.x,s.z,at)
if red[k]then
s.target=ag(index,at)
s.phase,s.left=ab,a9
ap(s,at)
else
s.hit=k
s.phase,s.left=O,a8
end
changed=true
end
return changed
end
local ai={}
local aF=0
local function bH()
local digits={}
for bs=0,G/4-1 do
local v=0
for bit=0,3 do
if red[bs*4+bit]then v=v+2^bit end
end
digits[G/4-bs]=string.format("%x",math.floor(v))
end
return table.concat(digits)
end
local function a2()
for i=#ai,1,-1 do ai[i]=nil end
aF=(aF+1)%1000
ai[1]=string.format("%.0f",aF)..":"..bH()
for i,s in ipairs(aX)do
ai[i+1]=string.format("%.0f %.0f %.0f %.0f %.0f %.0f",s.x,s.z,
s.vx*10,s.vz*10,s.phase,s.yaw)
end
return table.concat(ai,";")
end
local bg="(%-?%d+)"
local bX="^"..bg.." "..bg.." "..bg.." "..bg.." "..bg
.." "..bg.."$"
local aw=0
local bk=2*aP
local am={}
local aQ=10
local aR=SOUND_GENERAL_CHAIN_CHOMP1
local a3=SOUND_GENERAL_CHAIN_CHOMP2
local bl=SOUND_OBJ_THWOMP
local bb=SOUND_GENERAL_WALL_EXPLOSION
local bn=SOUND_OBJ2_PIRANHA_PLANT_BITE
local function bd(index,was,now)
local bE=J[index]
if bE~=nil and bE.activeFlags==0 then bE=nil end
local sound=nil
if now==aa then
sound=a3
elseif now==O then
sound=bl
elseif was==O and now==N then
sound=bb
elseif now==ab then
sound=aR
end
if sound==nil then return nil end
return OF.gamemodes.round_sound_throttled("chomp"..index..":"..now,4,sound,bE)
end
local bB=ae*R+150
local function a4(c)
if c.phase~=ak and c.phase~=ab then return nil end
if c.yaw==nil or OF.ring.am_out()or not OF.util.can_play(0)then return nil end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return nil end
local a=c.yaw*math.pi/32768
local dx,dz=m.pos.x-c.x,m.pos.z-c.z
local bP=dx*math.sin(a)+dz*math.cos(a)
local aside=math.abs(dx*math.cos(a)-dz*math.sin(a))
if bP<=0 or aside>bB then return nil end
return OF.gamemodes.cue("hazard",nil,"chompaim")
end
local function bW(text)
aC=text
aw=0
local n=0
local bJ=string.match(text or"","^%d+:(%x+)")
for k=0,G-1 do am[k]=nil end
if bJ~=nil then
local value=tonumber(bJ,16)or 0
for k=0,G-1 do
if OF.util.has_flag(value,math.floor(2^k))then am[k]=true end
end
end
for part in string.gmatch(text or"","[^;]+")do
local x,z,vx,vz,phase,yaw=string.match(part,bX)
if x~=nil and n<av then
n=n+1
local c=P[n]or{}
local was=c.phase
c.x,c.z=tonumber(x),tonumber(z)
c.vx,c.vz=tonumber(vx)/10,tonumber(vz)/10
c.phase=tonumber(phase)
c.yaw=tonumber(yaw)
P[n]=c
if was~=nil and was~=c.phase then
bd(n,was,c.phase)
a4(c)
end
end
end
for i=#P,n+1,-1 do P[i]=nil end
end
local function bQ(at)
local text=OF.gamemodes.stream_read(ah)
if type(text)~="string"then text=nil end
if text~=aC then
bW(text)
return
end
aw=aw+1
if aw>bk then return end
for _,c in ipairs(P)do
c.x,c.z=a0(c.x+c.vx,c.z+c.vz,at)
if c.phase==N and c.yaw~=nil then
c.yaw=(c.yaw+math.floor(65536/T))%65536
end
end
end
local function aL(index,at)
local c=P[index]
if c==nil then return nil end
return c.x,aJ(c.x,c.z,at),c.z
end
local function bf(at)
if at==nil then return end
bQ(at)
for index,c in ipairs(P)do
local x,y,z=aL(index,at)
local ad=J[index]
if ad==nil or ad.activeFlags==0 then
ad=OF.slots.spawn_non_sync(
id_bhvStaticObject,E_MODEL_CHAIN_CHOMP,x,y,z,nil,true)
J[index]=ad
if ad~=nil then
OF.util.optional("obj_scale",nil,ad,R)
ad.oGraphYOffset=aN
if gObjectAnimations~=nil
and gObjectAnimations.chain_chomp_seg6_anims_06025178~=nil then
ad.oAnimations=gObjectAnimations.chain_chomp_seg6_anims_06025178
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,
ad,0,1.0)
end
end
end
if ad~=nil then
ad.oPosX,ad.oPosY,ad.oPosZ=x,y,z
if c.yaw~=nil then
ad.oFaceAngleYaw=math.floor(c.yaw)
ad.oMoveAngleYaw=ad.oFaceAngleYaw
end
if c.phase==O then
ad.oPosY=y+math.abs(math.sin(OF.gamemodes.since_start()*20))*15
end
if c.phase==N then
OF.gamemodes.round_sound_throttled("chompspin"..index,
aQ,aR,ad)
end
end
end
for index=#P+1,av do
local bT=J[index]
if OF.util.owns(bT)then
OF.util.optional("obj_mark_for_deletion",nil,bT)
end
J[index]=nil
end
end
local function ao()
for index,bU in pairs(J)do
if OF.util.owns(bU)then
OF.util.optional("obj_mark_for_deletion",nil,bU)
end
J[index]=nil
end
aC=nil
for i=#P,1,-1 do P[i]=nil end
for k=0,G-1 do am[k]=nil end
end
local function bh(index,at)
local aK=J[index]
if aK~=nil and aK.activeFlags~=0 then
local scale=R
if aK.header~=nil and aK.header.gfx~=nil and aK.header.gfx.scale~=nil then
scale=aK.header.gfx.scale.x or scale
end
return aK.oPosX,aK.oPosY+(aK.oGraphYOffset or 0),aK.oPosZ,
ae*scale
end
local x,y,z=aL(index,at)
if x==nil then return nil end
return x,y+aN,z,ae*R
end
local function a5(m,bZ,cy,cz,r)
local bK=m.pos.y
local bL=bi
if m.action~=nil and(m.action&ACT_FLAG_SHORT_HITBOX)~=0 then bL=a6 end
local bR=math.max(bK,math.min(bK+bL,cy))
local dx,dy,dz=m.pos.x-bZ,bR-cy,m.pos.z-cz
local bF=r+aA
return dx*dx+dy*dy+dz*dz<=bF*bF
end
local function aM(m,at,t)
if m==nil or m.pos==nil then return false end
if t<aI then return false end
for index=1,#P do
local cx,b_,b0,r=bh(index,at)
if cx~=nil and a5(m,cx,b_,b0,r)then return true end
end
return false
end
local function bI(m,at)
if at==nil or m==nil or m.pos==nil then return false end
return m.pos.y<at.y-bx
end
local bC="out"
local mode={
key="chompfever",
caps={tiebreak=false},
resultsBy="survival",
name="Chomp Chase",
blurb="Chain Chomps are loose on the platform - last one on it wins",
how="A platform over lava, with Chain Chomps loose on it.\n"
.."Each one spins, picks somebody, charges to the edge.\n"
.."It is stunned where it hits; that part turns red.\n"
.."Off a red part it turns at once and charges again.\n"
.."Touch one and you are out - no second chance.\n"
.."No jumping: step aside from a charge.\n"
.."Step past the edge and you have seconds to get back.\n"
.."Slide off below it and that is out too, on the spot.\n"
.."The platform narrows a little as the round runs,\n"
.."and more each time somebody goes out.\n"
.."How many Chomps are loose is set below.\n"
.."Last one on the platform wins.\n"
.."On the clock, everybody still standing on it.",
minPlayers=2,
maps={"bowser1","bowser2","bowser3","the_plate","desert_cage","aquarium"},
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=90,
saysOut=true,
lensRole=bC,
music=SEQ_LEVEL_BOSS_KOOPA,
target={name="platform width",
asks="Platform width",
shownIf=function()return false end,
default=az,
min=600,max=aj,step=100},
out_cause=function()return OF.ring.cause and OF.ring.cause()or nil end,
options={
{key="size",name="Platform size",
help="how big the platform starts - it grows with the lobby",
choices={
{key="normal",name="normal",help="the usual platform, grown for a big lobby"},
{key="snug",name="snug",help="a smaller platform - less room to dodge"},
{key="roomy",name="roomy",help="a bigger platform - more room to run"},
}},
{key="chomps",name="Chain Chomps",
help="one Chomp thins sixteen fast; more Chomps fixes that",
choices={
{key="crowd",name="for the lobby",
help="one per four players: sixteen meet four"},
{key="one",name="one",
help="the original count - plenty for a small lobby"},
{key="two",name="two",
help="a fuller lobby, still space to breathe"},
{key="three",name="three",
help="a full platform, nowhere quiet for long"},
{key="four",name="four",
help="sixteen players and nowhere is safe for long"},
}},
},
}
function mode.setup(players,aV)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,OF.ring.ROLE_IN)
end
local named=aV~=nil and(aV.targetNamed
or(OF.gamemodes.targetChoice~=nil and OF.gamemodes.targetChoice[mode.key]~=nil))
if named then
OF.ring.set_opening(OF.ring.opening_for(aV.target,#players,aj))
else
OF.ring.set_opening(mode.size_opening(OF.gamemodes.option_now("size"),#players))
end
end
mode.SIZE_SCALE={normal=1,snug=0.8,roomy=1.25}
function mode.size_opening(pick,count)
local base=math.floor(az*(mode.SIZE_SCALE[pick]or 1)+0.5)
return OF.ring.opening_for(base,count,aj)
end
function mode.pin()
OF.ring.pin()
end
function mode.on_start()
OF.ring.on_start()
aD()
ao()
end
function mode.takes_crouch(m)
if m==nil or m.playerIndex~=0 then return false end
if OF.gamemodes.current()~=mode then return false end
local bG=OF.gamemodes.state()
if bG~=OF.gamemodes.ACTIVE and bG~=OF.gamemodes.COUNTDOWN then return false end
return OF.gamemodes.role(0)==OF.ring.ROLE_IN
end
function mode.before_mario_update(m)
if OF.util.round_screen()then
bf(OF.ring.at())
else
ao()
end
OF.ring.tick_window()
if OF.ring.am_out()then OF.ring.watch_frame(m)end
if mode.takes_crouch(m)then OF.input.take(m,Z_TRIG)end
end
function mode.update()
if OF.ring.am_out()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
local at=OF.ring.at()
if at==nil then return end
local m=gMarioStates[0]
if m~=nil then
if(m.health or 0)<0x880 then m.health=0x880 end
m.hurtCounter=0
if m.pos~=nil then m.peakHeight=m.pos.y end
end
local t=OF.gamemodes.since_start()
if aM(m,at,t)then
OF.gamemodes.round_sound(bn)
OF.ring.go_out("Rammed by the Chain Chomp")
return
end
if bI(m,at)then
OF.ring.go_out("Off the edge")
return
end
if OF.ring.timed_out(0)then
OF.ring.go_out("Off the platform")
end
end
local function ay()
if OF.util.asks(OF.ring,"pushable")then return#OF.ring.pushable()end
return#OF.ring.still_in()
end
mode.round_players=ay
local function bo()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local at=OF.ring.at()
if at==nil then return end
if#aX==0 then
local players=ay()
br(aO(players,OF.gamemodes.option_now("chomps")),at)
OF.gamemodes.stream_send(ah,a2())
return
end
if OF.gamemodes.since_start()<aI then return end
local changed=false
for index=1,#aX do
if bA(index,at)then changed=true end
end
aq=aq+1
if changed or aq>=aP then
aq=0
OF.gamemodes.stream_send(ah,a2())
end
end
function mode.host_update()
OF.ring.close_frame()
bo()
local ending,who=OF.ring.verdict()
if ending==OF.ring.LAST_ONE then
OF.gamemodes.finish("@ won.",who.np.name,
who.np.name)
elseif ending==OF.ring.NOBODY_PUSHABLE then
OF.gamemodes.abandon("Nobody left on the platform to threaten.")
elseif ending==OF.ring.RING_EMPTY then
OF.gamemodes.finish("Everybody went out.")
end
end
mode.symmetric=true
function mode.overtime()
return OF.ring.overtime(15)
end
function mode.on_timeout()
local U=OF.ring.pushable()
if#U==1 then
OF.gamemodes.finish("@ won.",U[1].np.name,
U[1].np.name)
return
end
if#U==0 then
OF.gamemodes.finish("Nobody won.")
return
end
local names={}
for _,entry in ipairs(U)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#U==1 and"Time - 1 player won."or"Time - @ players won.",
{names=names},tostring(#U))
end
function mode.cleanup()
ao()
if OF.util.is_host()then OF.gamemodes.stream_send(ah,nil)end
aD()
OF.ring.let_go()
end
function mode.terms()
local pick=aH()
if al[pick]==nil then
return OF.lang.t("last on the platform, a Chomp per four players")
end
return OF.lang.plural(al[pick],"last one on the platform, 1 Chain Chomp",
"last one on the platform, @ Chain Chomps")
end
function mode.chomp_position(index)
local at=OF.ring.at()
if at==nil then return nil end
return aL(index,at)
end
function mode.chomp_state(index)
local c=P[index]
if c==nil then return nil end
return c.phase,c.vx,c.vz,c.yaw
end
mode.PHASES={spin=N,tell=ak,charge=aa,
stun=O,turn=ab}
mode.STRETCHES=G
mode.EDGE_KEEP=aW
mode.BALL_RADIUS=ae
mode.MARIO_RADIUS=aA
function mode.ball(index)
local at=OF.ring.at()
if at==nil then return nil end
return bh(index,at)
end
function mode.red_stretches()
local list={}
for k=0,G-1 do
if am[k]then table.insert(list,k)end
end
return list
end
function mode.break_the_ring()
for k=0,G-1 do red[k]=true end
end
function mode.chomp_count()
return#P
end
mode.chomps_for=aO
function mode.standing(aS)
if OF.gamemodes.role(aS)==OF.ring.ROLE_OUT then return"OUT"end
if not OF.util.can_play(aS)then return"AWAY"end
return nil
end
local bt={pts={}}
local X={}
local ax=0
local function aT(at,aG,i)
local c=bt
if c.x~=at.x or c.y~=at.y or c.z~=at.z or c.r~=aG then
c.x,c.y,c.z,c.r,c.pts=at.x,at.y,at.z,aG,{}
end
local p=c.pts[i]
if p==nil then
local a=i/(G*3)*2*math.pi
p={x=at.x+math.cos(a)*aG,y=mode.edge_y(at,a,aG),
z=at.z+math.sin(a)*aG}
c.pts[i]=p
end
return p
end
local function aU(p,bY,b1,b2,b3,b4,b5)
if p.pass~=ax then
p.pass,p.shot=ax,false
p.d=bY~=nil and(p.x-bY)*b3+(p.y-b1)*b4+(p.z-b2)*b5 or nil
end
return p
end
local function aY(p)
if not p.shot then
p.shot=true
p.sx,p.sy=OF.util.project_seen(nil,p.x,p.y,p.z)
end
end
function mode.hud()
local at=OF.ring.at()
if at~=nil then
local bu=OF.ring.radius()
local ex,ey,ez,fx,fy,fz=OF.util.view_axis()
X.ex,X.ey,X.ez,X.fx,X.fy,X.fz=ex,ey,ez,fx,fy,fz
ax=ax+1
local n=G*3
for k=0,G-1 do
if am[k]then
for part=0,2 do
local a=aU(aT(at,bu,k*3+part),ex,ey,ez,fx,fy,fz)
local b=aU(aT(at,bu,(k*3+part+1)%n),ex,ey,ez,fx,fy,fz)
if a.d==nil or a.d>0 or b.d>0 then
aY(a)
aY(b)
OF.util.stroke_screen(X,a.d,b.d,a.sx,a.sy,b.sx,b.sy,7,255,40,40,255)
end
end
end
end
end
if OF.ring.am_out()then
OF.gamemodes.out_banner()
return
end
local over=OF.ring.margin(0)
if over==nil then
OF.gamemodes.away_banner("You are not in the platform's area")
return
end
local left=OF.ring.window_left(0)
if left~=nil and OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("back",OF.lang.t("Back in"),{prio=85,tone="warn",
urgent=true,figure=math.max(1,math.ceil(left))})
end
end
local a_=nil
local function bD()
if a_==nil then
a_={}
for _,bV in ipairs({ACT_JUMP,ACT_DOUBLE_JUMP,ACT_TRIPLE_JUMP,
ACT_LONG_JUMP,ACT_BACKFLIP,ACT_SIDE_FLIP,
ACT_STEEP_JUMP,ACT_HOLD_JUMP,ACT_WALL_KICK_AIR,
ACT_SPECIAL_TRIPLE_JUMP,ACT_FORWARD_ROLLOUT,
ACT_BACKWARD_ROLLOUT,
ACT_DIVE})do
if bV~=nil then a_[bV]=true end
end
end
return a_
end
local bw=1
function mode.edge_y(at,a,bM)
local r=(bM or 0)*0.96
return aJ(at.x+math.cos(a)*r,at.z+math.sin(a)*r,at)+4
end
function mode.instead_of_jump(m,bN)
if m==nil or m.playerIndex~=0 then return nil end
if not bD()[bN]then return nil end
if OF.gamemodes.current()~=mode then return nil end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
if OF.gamemodes.role(0)~=OF.ring.ROLE_IN then return nil end
return bw
end
OF.gamemodes.hook("chompfever",HOOK_BEFORE_SET_MARIO_ACTION,function(m,bO)
return mode.instead_of_jump(m,bO)
end)
function mode.pauseControls()
return OF.pause.walking({jump=false,crouch=false})
end
mode.contract={
leaves=function(_,_)end,
endStats={},
controls={},
rules="Keep clear of the charging Chain Chomps; off the platform and you are out. The last one up wins.",
}
OF.gamemodes.register(mode)
