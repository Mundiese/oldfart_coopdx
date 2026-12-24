OF=OF or{}
OF.ring=OF.ring or{}
OF.PARTY_ARENAS=OF.PARTY_ARENAS or{
"bowser1","bowser2","bowser3","the_plate",
}
local a5="in"
local aE="out"
local ap=1000
local U=1600
local bp=400
local X=6
local bq={0,0,0,8,18,28}
local aI=0.9
local a7=180
local aW=1.0
local a2=1.6
local aa,a3=2.0,5.0
local aX=0.5
local aq=0.6
local bi=1.2
local ab=1.7
local bX=450
local bj=700
local aR=180
local aA=10
local bC=120
local ak=120
local ad=300
local bk=40
local bl=170
local br=0.5
local a8=250
local bn=0.1
local aJ=60
local aK=0.6
local aB=0.35
local am="snowman_seg5_anims_0500D118"
local aL,a9=0,1
local aM=7/30
local ba=0.6
local av=24
local bs={15,32,48,62,74,84}
local G="ofBzThrows"
local aC=8
local ae=7
OF.gamemodes.stream_codec(G,ae,{rows=";",fields=" "})
local bb=2.5
local aF=1.4
local aY=0.8
local bN=SURFACE_CLASS_VERY_SLIPPERY or 0x0014
local aw={}
local ax=1
local T=1
local aS={}
local P={}
local al=nil
local balls,ag,N={},{},{}
local aN={}
local aZ,a_={},{}
OF.gamemodes.hook("blizzard",HOOK_ON_LEVEL_INIT,function()
balls,ag,N,aN={},{},{},{}
end)
local aj=1000003.0
local function ah(a,b,bU)
local n=(a*7919.0+b*104729.0+(bU or 0)*15485863.0)%aj
if n<0 then n=n+aj end
n=(n*n+7777.0)%aj
n=(n*1103.0+b*31.0+a)%aj
n=(n*n+12345.0)%aj
return n/aj
end
local function ai(k,at,r)
local a=(k-1)*2*math.pi/X
local out=r*aI
return at.x+math.sin(a)*out,at.y,at.z+math.cos(a)*out
end
local function R(r)
return math.max(200,r*aI-a7)
end
local function a6(m,at,r)
if at==nil or r==nil then return false end
return OF.util.wall_in(m,at.x,at.z,R(r))
end
local function aD(t)
return math.min(math.max(t or 0,0)/aJ,1)
end
local function aO(k,id,up,t)
local base=aa+(a3-aa)*ah(k,id,3)
local bO=math.max(up or 0,4)/4
local bP=1+aK*aD(t)
return math.max(base/bO/bP,aX)
end
local function O(bw)
local base=bw.giant and ab or bi
return base/(1+aB*aD(bw.rel))
end
local function aT(az,t,at,r)
local sx,sy,sz=ai(az.k,at,r)
sy=sy+aR
local bE=O(az)
local arc=az.giant and bj or bX
local u=(t-az.rel)/bE
if u<=0 then return sx,sy,sz,u end
local v=math.min(u,1)
local x=sx+(az.x-sx)*v
local z=sz+(az.z-sz)*v
local y=sy+(at.y-sy)*v+arc*4*v*(1-v)
return x,y,z,u
end
local function hits(bd,m,t,at,r)
if m==nil or m.pos==nil then return false end
local x,y,z,u=aT(bd,t,at,r)
local bF=O(bd)
if u<br or u>1+bn/bF then return false end
local bf=bd.giant and ad or ak
local dx,dz=m.pos.x-x,m.pos.z-z
if dx*dx+dz*dz>bf*bf then return false end
return y>=m.pos.y-bk and y<=m.pos.y+bl+bf*0.5
end
local function pack(list)
local parts={}
for _,w in ipairs(list)do
parts[#parts+1]=string.format("%.0f %.0f %.0f %.0f %.0f %.0f",
w.id,w.k,w.rel*10,w.x,w.z,w.giant and 1 or 0)
end
return table.concat(parts,";")
end
local function ao(text)
local list={}
if type(text)~="string"then return list end
for entry in string.gmatch(text,"[^;]+")do
local n={}
for word in string.gmatch(entry,"%S+")do n[#n+1]=tonumber(word)end
if#n>=6 and n[1]~=nil then
list[#list+1]={id=n[1],k=n[2]or 1,rel=(n[3]or 0)/10,
x=n[4]or 0,z=n[5]or 0,giant=n[6]==1}
end
end
return list
end
local function bG()
local bt=OF.gamemodes.stream_read(G)
if bt==al then return end
al=bt
for _,w in ipairs(ao(bt))do
if P[w.id]==nil then P[w.id]=w end
end
end
local function bg(t)
for id,w in pairs(P)do
if t>w.rel+ab+1 then P[id]=nil end
end
end
local function targets()
local list={}
for _,entry in ipairs(OF.ring.pushable())do
if entry.np~=nil then list[#list+1]=entry end
end
table.sort(list,function(a,b)return a.np.globalIndex<b.np.globalIndex end)
return list
end
local function bx(k,bQ,t,at,r,list)
if#list==0 then return end
local id=ax
ax=ax+1
local who=list[math.floor(ah(id,k,1)*#list)+1]or list[1]
local m=gMarioStates[who.localIndex]
if m==nil or m.pos==nil then return end
local bz=ah(id,k,2)*2*math.pi
local off=math.sqrt(ah(id,k,4))*bC
local x=m.pos.x+(m.vel~=nil and m.vel.x or 0)*aA+math.sin(bz)*off
local z=m.pos.z+(m.vel~=nil and m.vel.z or 0)*aA+math.cos(bz)*off
local kr=R(r)
local dx,dz=x-at.x,z-at.z
local away=math.sqrt(dx*dx+dz*dz)
if away>kr and away>0 then
x,z=at.x+dx/away*kr,at.z+dz/away*kr
end
aS[#aS+1]={id=id,k=k,rel=t+aq,x=x,z=z,giant=bQ}
while#aS>aC do table.remove(aS,1)end
OF.gamemodes.stream_send(G,pack(aS))
end
local function a4()
if not OF.util.is_host()then return end
aw,ax,T,aS={},1,1,{}
end
local function bh(t)
if not OF.util.is_host()then return end
local at,r=OF.ring.at(),OF.ring.radius()
if at==nil or r==nil then return end
local list=targets()
for k=1,X do
if aw[k]==nil then
aw[k]=bq[k]+ah(k,0,5)*aa
end
if t>=aw[k]then
bx(k,false,t,at,r,list)
aw[k]=t+aO(k,ax,#list,t)
end
end
local g=bs[T]
if g~=nil and t>=g then
T=T+1
bx(((T-1)%X)+1,true,t,at,r,list)
end
end
local function a0(o)
if o==nil or o.activeFlags==0 then return true end
return OF.util.asks(OF.util,"owns")and not OF.util.owns(o)
end
local function aU(o)
if not a0(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function ay()
for id,o in pairs(balls)do aU(o)balls[id]=nil end
for id,o in pairs(ag)do aU(o)ag[id]=nil end
for k,o in pairs(N)do aU(o)N[k]=nil end
aN={}
aZ,a_={},{}
end
local function spawn(model,x,y,z)
return OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,nil)
end
local function bV(o)
local bA=gObjectAnimations~=nil and gObjectAnimations[am]or nil
if bA==nil then return end
o.oAnimations=bA
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,aL,1.0)
end
local function bo(fx,fz,tx,tz)
return math.floor(math.atan(tx-fx,tz-fz)*32768/math.pi)%65536
end
local function bW(t,at,r)
local a1={}
for _,w in pairs(P)do
local bH=O(w)
if t>=w.rel-aq and t<=w.rel+bH then
local was=a1[w.k]
if was==nil or w.id>was.id then a1[w.k]=w end
end
end
for k=1,X do
local x,y,z=ai(k,at,r)
local o=N[k]
if t>=bq[k]then
if a0(o)then
o=spawn(E_MODEL_MR_BLIZZARD,x,y,z)
N[k]=o
if o~=nil then bV(o)end
end
if o~=nil then
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oGraphYOffset=av
local w=a1[k]
if o.oAnimations~=nil then
local bu=w~=nil and t>=w.rel-aM
and t<=w.rel+ba
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,
o,bu and a9 or aL,1.0)
end
o.oFaceAngleYaw=w~=nil and bo(x,z,w.x,w.z)
or bo(x,z,at.x,at.z)
OF.util.optional("obj_scale",nil,o,
(w~=nil and w.giant)and a2 or aW)
end
elseif not a0(o)then
aU(o)
N[k]=nil
end
end
local m=gMarioStates[0]
local mine=m~=nil and m.pos~=nil and not OF.ring.am_out()
and OF.util.can_play(0)
for id,w in pairs(P)do
if mine and not a_[id]and t>=w.rel-aq and t<w.rel then
a_[id]=true
local bB=(w.giant and ad or ak)+a8
local dx,dz=m.pos.x-w.x,m.pos.z-w.z
if dx*dx+dz*dz<=bB*bB then
OF.gamemodes.cue("hazard",nil,"bzaim")
end
end
if not aZ[id]and t>=w.rel and t<w.rel+O(w)then
aZ[id]=true
OF.gamemodes.round_sound_throttled("bzthrow"..tostring(w.k),6,
SOUND_OBJ2_SCUTTLEBUG_ALERT,N[w.k])
end
end
for id,w in pairs(P)do
local x,y,z,u=aT(w,t,at,r)
local live=u>-aq/O(w)and u<1
if live then
local o=balls[id]
if a0(o)then
o=spawn(w.giant and E_MODEL_CCM_SNOWMAN_HEAD or E_MODEL_WHITE_PARTICLE,
x,y,z)
balls[id]=o
if o~=nil and not w.giant then
OF.util.optional("obj_set_billboard",nil,o)
end
end
if o~=nil then
o.oPosX,o.oPosY,o.oPosZ=x,y,z
OF.util.optional("obj_scale",nil,o,
w.giant and aF or bb)
end
if u>0 and E_MODEL_WATER_BOMB_SHADOW~=nil then
local s=ag[id]
if a0(s)then
s=spawn(E_MODEL_WATER_BOMB_SHADOW,x,y,z)
ag[id]=s
end
if s~=nil then
s.oPosX,s.oPosY,s.oPosZ=x,y,z
OF.util.optional("obj_scale",nil,s,
aY*(w.giant and 2.5 or 1))
end
end
else
aU(balls[id])
aU(ag[id])
balls[id],ag[id]=nil,nil
if u>=1 and not aN[id]then
aN[id]=true
OF.gamemodes.round_sound_throttled("bzland",3,
w.giant and SOUND_OBJ_SNOWMAN_EXPLODE or SOUND_OBJ_SNOW_SAND1,nil)
end
end
end
end
local mode={
iceRound=true,
key="blizzard",
resultsBy="survival",
name="Snowman Stakeout",
blurb="snowballs lobbed by Mr. Blizzards - one hit and you are out",
aims={[a5]="Dodge every snowball - one hit and you are out."},
how="Mr. Blizzards stand round the arena and lob snowballs.\n"
.."Each throw aims a little ahead of somebody.\n"
.."A snowball's shadow on the floor shows where it lands.\n"
.."One hit and you are out. A jump clears a landing ball.\n"
.."The floor is slick: stopping takes a while.\n"
.."The ring holds you in; the Mr. Blizzards stand outside it.\n"
.."More wake as it runs, and now and then a giant one.\n"
.."The last one standing wins at once; at the buzzer, everybody still standing.",
minPlayers=2,
maps=OF.PARTY_ARENAS,
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=90,
saysOut=true,
lensRole=aE,
music=SEQ_LEVEL_SNOW,
target={name="arena width",
asks="Arena width",
shownIf=function()return false end,
default=ap,
min=600,max=U,step=100},
out_cause=function()return OF.ring.cause and OF.ring.cause()or nil end,
options={
{key="size",name="Arena size",
help="how big the arena starts - it grows with the lobby",
choices={
{key="normal",name="normal",help="the usual arena, grown for a big lobby"},
{key="snug",name="snug",help="a smaller arena - less room to dodge"},
{key="roomy",name="roomy",help="a bigger arena - more room to run"},
}},
{key="floor",name="The floor",
help="how the arena feels under your feet",
choices={
{key="ice",name="slick",
help="stopping takes a while, as in the original"},
{key="grip",name="ordinary",
help="you stop where you let go"},
}},
},
}
function mode.setup(players,aV)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,a5)
end
local named=aV~=nil and(aV.targetNamed
or(OF.gamemodes.targetChoice~=nil and OF.gamemodes.targetChoice[mode.key]~=nil))
if named then
OF.ring.set_opening(OF.ring.opening_for(aV.target,#players,U))
else
OF.ring.set_opening(mode.size_opening(OF.gamemodes.option_now("size"),#players))
end
end
mode.SIZE_SCALE={normal=1,snug=0.8,roomy=1.25}
function mode.size_opening(pick,count)
local base=math.floor(ap*(mode.SIZE_SCALE[pick]or 1)+0.5)
return OF.ring.opening_for(base,count,U)
end
function mode.pin()
OF.ring.pin()
end
mode.FREEZE_FRAMES=60
local aG={}
function mode.freeze_me(m)
if m==nil then return false end
m.freeze=mode.FREEZE_FRAMES
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
OF.gamemodes.round_sound_from(m.marioObj,SOUND_GENERAL_BREAK_BOX)
return true
end
local function shared()
return OF.util.asks(OF.powerups,"ice_block")and OF.util.asks(OF.powerups,"ice_break")
end
local function bI(i,m,bD)
local bT=aG[i]
if bT==nil then return end
aG[i]=nil
if shared()then
local bR=OF.util.asks(OF.gamemodes,"hears_round")and not OF.gamemodes.hears_round()
OF.powerups.ice_break(bT,bD,bR)
end
if m~=nil and OF.util.asks(OF.powerups,"ice_light")then OF.powerups.ice_light(m,false)end
end
function mode.draw_ice()
for i=0,MAX_PLAYERS-1 do
local m=gMarioStates[i]
local np=gNetworkPlayers[i]
local bJ=m~=nil and np~=nil and np.connected and OF.groups.same_world(i)
and OF.gamemodes.role(i)==aE and(tonumber(m.freeze)or 0)>0
local aP=aG[i]
if not bJ then
if aP~=nil then bI(i,m,true)end
else
if aP==nil then
local bK=m.marioObj~=nil and m.marioObj.header.gfx.animInfo or nil
aP={frame=bK~=nil and bK.animFrame or nil,age=0}
aG[i]=aP
end
if OF.util.asks(OF.powerups,"ice_light")then OF.powerups.ice_light(m,true)end
local bL=m.marioObj~=nil and m.marioObj.header.gfx.animInfo or nil
if bL~=nil and aP.frame~=nil then bL.animFrame=aP.frame end
if shared()then
local size=OF.powerups.ice_size_for(i)
OF.powerups.ice_block(aP,m.pos.x,m.pos.y,m.pos.z,size[1],size[2])
end
aP.o=aP.shell
end
end
end
function mode.iced()return aG end
local function aH()
for i in pairs(aG)do bI(i,gMarioStates[i],false)end
aG={}
end
function mode.on_start()
OF.ring.on_start()
aH()
a4()
P,al={},nil
ay()
end
function mode.scenery()
local at,r=OF.ring.at(),OF.ring.radius()
if at==nil or r==nil or OF.gamemodes.state()~=OF.gamemodes.ACTIVE
or not OF.util.round_screen()then
ay()
aH()
return
end
local t=OF.gamemodes.since_start()
bG()
bg(t)
bW(t,at,r)
mode.draw_ice()
end
function mode.before_mario_update(m)
OF.ring.tick_window()
if OF.ring.am_out()then
OF.ring.watch_frame(m)
end
end
function mode.update()
if OF.ring.am_out()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
local at,r=OF.ring.at(),OF.ring.radius()
if at==nil or r==nil then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
if(m.health or 0)<0x880 then m.health=0x880 end
m.hurtCounter=0
m.peakHeight=m.pos.y
local t=OF.gamemodes.since_start()
local bM=OF.gamemodes.in_grace()
for _,w in pairs(P)do
if not bM and hits(w,m,t,at,r)then
OF.ring.go_out("Hit by a snowball")
mode.freeze_me(m)
return
end
end
a6(m,at,r)
if m.pos.y<at.y-bp then
OF.ring.go_out("Off the edge")
return
end
if OF.ring.timed_out(0)then
OF.ring.go_out("Off the arena")
end
end
function mode.host_update()
bh(OF.gamemodes.since_start())
local ending,who=OF.ring.verdict()
if ending==OF.ring.LAST_ONE then
OF.gamemodes.finish("@ won.",who.np.name,who.np.name)
elseif ending==OF.ring.NOBODY_PUSHABLE then
OF.gamemodes.abandon("Nobody left on the arena to throw at.")
elseif ending==OF.ring.RING_EMPTY then
OF.gamemodes.finish("The snowballs got everybody.")
end
end
function mode.on_timeout()
local J=OF.ring.pushable()
if#J==1 then
OF.gamemodes.finish("@ won.",J[1].np.name,J[1].np.name)
return
end
if#J==0 then
OF.gamemodes.finish("Nobody won.")
return
end
local names={}
for _,entry in ipairs(J)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#J==1 and"Time - 1 player won."or"Time - @ players won.",
{names=names},tostring(#J))
end
function mode.cleanup()
ay()
aH()
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
if m~=nil and(tonumber(m.freeze)or 0)>0 then m.freeze=0 end
P,al={},nil
if OF.util.is_host()then OF.gamemodes.stream_send(G,nil)end
OF.ring.let_go()
end
function mode.terms()
return OF.lang.fill("survive on a @ arena, @",
OF.lang.t(OF.gamemodes.option_showing("blizzard","size")or"normal"),
OF.gamemodes.option_showing("blizzard","floor")=="grip"
and"ordinary floor"or"slick floor")
end
function mode.standing(aQ)
if OF.gamemodes.role(aQ)==aE then return"OUT"end
if not OF.util.can_play(aQ)then return"AWAY"end
return nil
end
function mode.hud()
if OF.ring.am_out()then
OF.gamemodes.out_banner()
return
end
end
function mode.floor_class(m)
if m==nil or m.playerIndex~=0 then return nil end
local current=OF.gamemodes.current and OF.gamemodes.current()or nil
if current~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
if OF.gamemodes.option_now("floor")=="grip"then return nil end
if OF.ring.am_out()then return nil end
return bN
end
OF.gamemodes.hook("blizzard",HOOK_MARIO_OVERRIDE_FLOOR_CLASS,function(m,bS)
return mode.floor_class(m)
end)
mode.ball_at=aT
mode.hits=hits
mode.period_for=aO
mode.flight_of=O
function mode.statues()
return N
end
mode.thrower_spot=ai
mode.keep_radius=R
function mode.ringLook()
local at,r=OF.ring.at(),OF.ring.radius()
if at==nil or r==nil then return nil end
at.r=R(r)
return at
end
mode.keep_in=a6
function mode.heard()
return P
end
function mode.wire(text)
return ao(text)
end
function mode.wire_text()
return OF.gamemodes.stream_read(G)
end
mode.THROWS_KEY,mode.THROWS_STREAM_ID=G,ae
function mode.numbers()
return{throwers=X,wake=bq,flight=bi,
giantFlight=ab,hit=ak,windup=aq,
anims=am,tempoFull=aJ,throwMost=aK,
flightMost=aB,throwLead=aM,stand=av,
wireThrows=aC}
end
function mode.may_bank()
return false
end
mode.contract={
leaves=function(_,_)end,
endStats={},
controls={
{button="Stick",text="run"},
{button="A",text="jump"},
},
rules="Dodge the Mr. Blizzards' snowballs - one hit and you are out. The last one standing wins at once; at the buzzer, everybody still standing.",
}
OF.gamemodes.register(mode)
