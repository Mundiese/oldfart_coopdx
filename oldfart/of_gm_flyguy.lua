OF=OF or{}
local G="bouncing"
local ae="out"
local ag=25
local am={"the_plate","bowser1","bowser2","bowser3","desert_cage"}
local bU,bi=260,700
local aL,bH,bt=1100,45,1700
local aU=3
local bI=1.0
local bV=600
local bJ,bK=4,20
local bC={230,390,560}
local aM,bL=150,420
local aV,bW=5,10
local BOB=40
local ca=2.0
local aC=1.5
local aW,bj=70*aC,60*aC
local bk=37
local aD=56
local bu=1.0
local aq=5
local aj=0x2000
local bX=30
local bw=3.0
local aN=600
local aE="fgclaim"
local bx=0.4
local bl="flyguy_seg8_anims_08011A64"
local b3={"ofM_FgFlies","ofM_FgFlies2","ofM_FgFlies3"}
local aX="ofM_FgAt"
local bD="ofM_FgGot"
local aY="ofM_FgTo"
local bM={"ofM_FgAt","ofM_FgGot","ofM_FgTo"}
local cg=160
local bh=20
local aZ=23000
local bg=3
local P={}
local aF=0
local av=false
local T={}
local O={}
local N=false
local ak={}
local aw=nil
local drawn={}
local asked={}
local ah={}
local al=-99
local aS=nil
local X=nil
local aa=false
local aJ=-1
local a_=false
local chain=0
local J={}
OF.gamemodes.hook("flyguy",HOOK_ON_LEVEL_INIT,function()
drawn={}
end)
local cc="0123456789abcdefghijklmnopqrstuvwxyz"
local function ai(n,width)
n=math.floor(n)
if n<0 then n=0 end
local out=""
for _=1,width do
local d=n%36
out=string.sub(cc,d+1,d+1)..out
n=math.floor(n/36)
end
return out
end
local function R(text)
return tonumber(text,36)or 0
end
local aG=1000003.0
local function ab(a,b,cr)
local n=(a*7919.0+b*104729.0+(cr or 0)*15485863.0)%aG
if n<0 then n=n+aG end
n=(n*n+7777.0)%aG
n=(n*1103.0+b*31.0+a)%aG
return n/aG
end
local function a0(players)
return math.min(aL+bH*math.max((players or 0)-4,0),bt)
end
local function ba(players)
return math.min(bJ+math.max(players or 0,1),bK)
end
local function aA()
local value=gGlobalSyncTable[aY]
if type(value)~="number"or value<=0 then return ag end
return value
end
local function bb(bN)
local row=gPlayerSyncTable[bN]
return math.floor((row~=nil and tonumber(row.ofScore))or 0)
end
local function ax()
return OF.gamemodes.with_role(G)
end
local bd,ad=nil,nil
local function field()
local at=gGlobalSyncTable[aX]
if type(at)~="string"then return nil end
if at~=bd then
bd=at
local key,_,_,r,x,y,z=string.match(at,
"^(%S+) (%-?%d+) (%-?%d+) (%d+) (%-?%d+) (%-?%d+) (%-?%d+)$")
ad=key~=nil and{key=key,x=tonumber(x),y=tonumber(y),z=tonumber(z),
r=tonumber(r)or aL}or nil
end
if ad==nil then return nil end
return{key=ad.key,x=ad.x,y=ad.y,z=ad.z,r=ad.r}
end
local function aK(bO)
local at=gGlobalSyncTable[aX]
local cs=gNetworkPlayers[bO or 0]
if type(at)~="string"or cs==nil then return false end
local _,level,area=string.match(at,"^(%S+) (%-?%d+) (%-?%d+)")
return level~=nil and cs.currLevelNum==tonumber(level)
and cs.currAreaIndex==tonumber(area)
end
local function bn(g,t,f)
local b5=math.max(t-g.born,0)
local a=g.phase+g.dir*b5/g.turn*2*math.pi
local x=g.cx+math.sin(a)*g.orbit
local z=g.cz+math.cos(a)*g.orbit
local y=f.y+g.high+math.sin(b5*2.1+g.phase)*BOB
return x,y,z,a+g.dir*math.pi/2
end
local function bo(g,f)
return ai(g.id%1296,2)
..ai((g.alive and 2 or 0)+(g.dir>0 and 1 or 0),1)
..ai(g.cx-f.x+aZ,3)..ai(g.cz-f.z+aZ,3)
..ai(g.orbit,2)..ai(g.high,2)..ai(g.turn,1)
..ai(math.floor((g.phase%(2*math.pi))/(2*math.pi)*1296+0.5)%1296,2)
..ai(g.born*10,3)..ai(0,1)
end
local function a1(e,f)
if#e~=bh then return nil end
local cB=R(string.sub(e,3,3))
return{id=R(string.sub(e,1,2)),
alive=cB>=2,dir=(cB%2==1)and 1 or-1,
cx=R(string.sub(e,4,6))-aZ+f.x,
cz=R(string.sub(e,7,9))-aZ+f.z,
orbit=R(string.sub(e,10,11)),
high=R(string.sub(e,12,13)),
turn=math.max(R(string.sub(e,14,14)),1),
phase=R(string.sub(e,15,16))/1296*2*math.pi,
born=R(string.sub(e,17,19))/10}
end
local function a2(cC)
local b6={}
for id in pairs(cC)do b6[#b6+1]=id end
table.sort(b6)
return b6
end
local function aO()
local f=field()
if f==nil then return end
local parts={}
for _,id in ipairs(a2(P))do parts[#parts+1]=bo(P[id],f)end
local cd=OF.util.chunk_parts(parts,cg)or{}
for index,key in ipairs(b3)do OF.util.publish(key,cd[index])end
end
local function U()
local out={}
for g=0,15 do
out[#out+1]=ai(math.min(T[g]or 0,1295),2)..ai(math.min(O[g]or 0,35),1)
end
OF.util.publish(bD,table.concat(out))
end
local function bf(aP)
local text=gGlobalSyncTable[bD]
if type(text)~="string"or aP==nil then return 0,0 end
local at=aP*3+1
if#text<at+2 then return 0,0 end
return R(string.sub(text,at,at+1)),R(string.sub(text,at+2,at+2))
end
local function aH(bz)
local got=bf(bz)
return got
end
local function ay(bA)
local _,falls=bf(bA)
return falls
end
local function ce()
local f=field()
if f==nil then return end
local text=OF.util.joined(b3)
if text==aw then return end
aw=text
local cf={}
for i=1,#text-bh+1,bh do
local g=a1(string.sub(text,i,i+bh-1),f)
if g~=nil then ak[g.id]=g cf[g.id]=true end
end
for id in pairs(ak)do if not cf[id]then ak[id]=nil end end
end
local function a3(g,t,f)
local k=math.floor(t*10)
local a=ab(g.id,k,1)*2*math.pi
g.orbit=math.floor(aM+(bL-aM)*ab(g.id,k,2))
local ch=math.max(f.r-g.orbit-aW,0)
local out=math.sqrt(ab(g.id,k,3))*ch
g.cx,g.cz=f.x+math.sin(a)*out,f.z+math.cos(a)*out
g.high=bC[math.floor(ab(g.id,k,4)*#bC)+1]
g.turn=math.floor(aV+(bW-aV)*ab(g.id,k,5))
g.phase=ab(g.id,k,6)*2*math.pi
g.dir=ab(g.id,k,7)<0.5 and-1 or 1
g.born=t
g.alive=true
av=true
end
local function ci(ao,delta)
if ao==nil then return end
T[ao]=math.max((T[ao]or 0)+delta,0)
U()
end
local function bY(t)
if not OF.util.is_host()then return end
local f=field()
if f==nil then return end
aF=aF+1
for _,g in pairs(P)do
if not g.alive and t>=(g.back or 0)then a3(g,t,f)end
end
if av and aF%bg==0 then
av=false
aO()
end
end
local function a4(bZ,b_,what,b0)
if not OF.util.is_host()then return false,"Only the host."end
local current=OF.gamemodes.current()
if current==nil or current.key~="flyguy"or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
return false,"No round."
end
local f=field()
local li=tonumber(bZ)or-1
local np=gNetworkPlayers[li]
local m=gMarioStates[li]
if f==nil or np==nil or m==nil or m.pos==nil then return false,"Nobody."end
if not aK(li)then return false,"Not here."end
local t=OF.gamemodes.since_start()
if tonumber(what)==2 then
if OF.gamemodes.role(li)~=G then return false,"Not bouncing."end
J[np.globalIndex]=0
O[np.globalIndex]=math.min((O[np.globalIndex]or 0)+1,aU)
U()
return true
end
if OF.gamemodes.role(li)~=G then return false,"Not bouncing."end
local g=P[tonumber(b_)or-1]
if g==nil or not g.alive then return false,"Already stomped."end
local x,y,z=bn(g,t,f)
if(m.pos.x-x)^2+(m.pos.z-z)^2+(m.pos.y-y)^2>aN*aN then
return false,"Not near it."
end
local bE=math.floor(tonumber(b0)or 1)
local gi=np.globalIndex
return OF.gamemodes.contest("fg"..tostring(b_),gi,OF.net.claim_stamp(),function(a5)
if not g.alive then return end
g.alive=false
g.back=OF.gamemodes.since_start()+ca
av=true
local link=1
if a5==gi and bE>1 then
link=math.min(bE,(J[a5]or 0)+1,aq)
end
J[a5]=link
ci(a5,link)
end)
end
local a6=false
local function ap()
if a6 then return end
if not OF.util.asks(OF.net,"register_action")then return end
a6=true
OF.net.register_action(aE,"round_move",a4)
end
local function az(o)
if o==nil or o.activeFlags==0 then return true end
return OF.util.asks(OF.util,"owns")and not OF.util.owns(o)
end
local function bp(o)
if not az(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function aI()
for id,o in pairs(drawn)do bp(o)drawn[id]=nil end
end
local function ct(o)
local b7=gObjectAnimations~=nil and gObjectAnimations[bl]or nil
if b7==nil then return end
o.oAnimations=b7
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,0,1.0)
end
local function cu(x,y,z)
OF.util.optional("spawn_non_sync_object",nil,id_bhvStarKeyCollectionPuffSpawner,
E_MODEL_NONE,x,y,z,nil)
end
local function cv(t,f)
for id,g in pairs(ak)do
local was=ah[id]
ah[id]=g.alive
local o=drawn[id]
if not g.alive then
if was==true and not az(o)then
cu(o.oPosX,o.oPosY,o.oPosZ)
OF.gamemodes.round_sound_from(o,SOUND_OBJ_ENEMY_DEFEAT_SHRINK)
end
bp(o)
drawn[id]=nil
else
local x,y,z,heading=bn(g,t,f)
if az(o)then
o=OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_FLYGUY,x,y,z,nil)
drawn[id]=o
if o~=nil then ct(o)end
end
if o~=nil then
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw=math.floor(heading*32768/math.pi)%65536
o.oFaceAnglePitch,o.oFaceAngleRoll=0,0
OF.util.optional("obj_scale",nil,o,aC)
end
end
end
for id,o in pairs(drawn)do
if ak[id]==nil then bp(o)drawn[id]=nil ah[id]=nil end
end
end
local function aT()
return OF.gamemodes.state()==OF.gamemodes.ACTIVE
and OF.gamemodes.role(0)==G and OF.util.can_play(0)
end
local function cm(id,what,t,link)
local key=tostring(id)..":"..tostring(what)
if asked[key]~=nil and t-asked[key]<bx then return false end
asked[key]=t
ap()
if OF.util.asks(OF.net,"host_does")then
OF.net.host_claims(aE,id,what,link~=nil and tostring(link)or nil)
return true
end
return false
end
local function bB(t)
if not aT()then
aS=nil
return
end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local was=aS
aS=m.pos.y
for _,id in ipairs(a2(ak))do
local g=ak[id]
local o=drawn[id]
if g.alive and not az(o)then
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
local b8=aW+bk
local top=o.oPosY+bj*0.4
local bF=was~=nil and was>=top and m.pos.y<top and m.pos.y+160>o.oPosY
if dx*dx+dz*dz<b8*b8
and((m.pos.y+160>o.oPosY and m.pos.y<o.oPosY+bj)or bF)then
if(m.vel.y or 0)<0 and(m.pos.y>top or bF)then
m.vel.y=aD
if ACT_DOUBLE_JUMP~=nil then set_mario_action(m,ACT_DOUBLE_JUMP,0)end
m.vel.y=aD
aa=true
chain=math.min(chain+1,aq)
cm(id,1,t,chain)
if chain>=2 and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.fill("CHAIN x@",tostring(chain)),nil,
{quiet=true})
end
OF.gamemodes.round_sound_throttled("fgstomp",3,SOUND_OBJ_STOMPED,nil)
return
elseif t-al>bu then
al=t
if atan2s~=nil then m.faceAngle.y=atan2s(dz,dx)end
m.forwardVel=-24
m.vel.y=20
if ACT_BACKWARD_AIR_KB~=nil then set_mario_action(m,ACT_BACKWARD_AIR_KB,0)end
aa=true
OF.gamemodes.cue("bad")
return
end
end
end
end
end
local function aQ(m,f)
local cj=OF.gamemodes.RING_WALL_INSET or 5
return OF.util.wall_in(m,f.x,f.z,math.max(0,f.r-cj-1))
end
local function bq(m,f,cD)
local _=cD
if aa then return false end
return aQ(m,f)
end
local function br(t,f)
if not aT()then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
if X~=nil then
if t-X>=bI then
X=nil
local cE=gNetworkPlayers[0]
local a=((cE~=nil and cE.globalIndex or 0)/16)*2*math.pi
OF.net.snap_to(f.x+math.sin(a)*200,f.y+bV,f.z+math.cos(a)*200,nil)
if ACT_FREEFALL~=nil then set_mario_action(m,ACT_FREEFALL,0)end
end
return
end
local cn=m.action~=nil and(m.action&ACT_FLAG_AIR)~=0
bq(m,f,cn)
if cn or m.pos.y>f.y+30 then return end
local dx,dz=m.pos.x-f.x,m.pos.z-f.z
local b1=aa
aa=false
if dx*dx+dz*dz>f.r*f.r and not b1 then
aQ(m,f)
dx,dz=m.pos.x-f.x,m.pos.z-f.z
end
if dx*dx+dz*dz<=f.r*f.r then
local high=m.controller~=nil and(m.controller.buttonDown&A_BUTTON)~=0
local co=high and ACT_TRIPLE_JUMP or ACT_DOUBLE_JUMP
if co~=nil then set_mario_action(m,co,0)end
aa=true
chain=0
OF.gamemodes.round_sound_throttled("fgboing",6,SOUND_GENERAL_BOING1,nil)
return
end
X=t
chain=0
cm("f",2,t)
OF.gamemodes.cue("bad")
if OF.util.asks(OF.hud,"banner")then
local cF=gNetworkPlayers[0]
local left=cF~=nil and(aU-ay(cF.globalIndex)-1)or 0
if left>0 then
OF.hud.banner("out",OF.lang.t("FALL"),
OF.lang.plural(left,"1 fall left","@ falls left"),{quiet=true})
end
end
end
local function aR()
if not aT()or X~=nil then return false end
local m=gMarioStates[0]
if m==nil or m.faceAngle==nil then return false end
local b9=m.action
if b9==nil or(b9~=ACT_DOUBLE_JUMP and b9~=ACT_TRIPLE_JUMP and b9~=ACT_FREEFALL)then
return false
end
local cp=tonumber(m.intendedMag)or 0
if cp<=0 then return false end
local want=math.floor(tonumber(m.intendedYaw)or 0)%65536
local face=math.floor(m.faceAngle.y or 0)%65536
local diff=(want-face+32768)%65536-32768
if diff>aj then diff=aj elseif diff<-aj then diff=-aj end
face=(face+diff)%65536
if face>=32768 then face=face-65536 end
m.faceAngle.y=face
local bG=m.forwardVel or 0
local b2=m.vel
if b2~=nil and type(b2.x)=="number"and type(b2.z)=="number"then
local ck=b2.x*sins(face)+b2.z*coss(face)
bG=math.max(0,math.min(bG,ck))
end
local top=bX*math.min(cp,32)/32
if bG<top then bG=math.min(bG+bw,top)end
m.forwardVel=bG
return true
end
local mode={
key="flyguy",
name="Fly Guy Stomp",
blurb="bounce on the trampoline and stomp the Fly Guys",
how="The middle of the floor is a trampoline: land to bounce.\n"
.."Hold A on landing for a high bounce. Steer with the stick.\n"
.."Come down on top of a Fly Guy and it is yours.\n"
.."Chain stomps before you land: each is worth one more.\n"
.."Touch one any other way and it throws you back.\n"
.."Bounce off the edge: a fall. Three falls and you are out.\n"
.."First to the target wins, or the most at the clock.",
aims={[G]="Come down on the Fly Guys - and stay on the trampoline."},
minPlayers=2,
maps=am,
room={rules={interactions=PLAYER_INTERACTIONS_NONE}},
target={name="points to win",
asks="How many points win the round",
default=ag,min=5,max=50,step=5},
defaultLimit=150,
saysOut=true,
lensRole=ae,
music=SEQ_LEVEL_SLIDE,
teams=false,
studio={tint={150,170,200}},
}
mode.radius_for=a0
mode.flies_for=ba
mode.fly_at=bn
mode.pack_fly=bo
mode.unpack_fly=a1
mode.got_of=aH
mode.falls_of=ay
mode.host_claim=a4
mode.steer_frame=aR
mode.rim_wall=bq
function mode.launch(on)aa=on==true end
mode.CHAIN_MOST=aq
mode.PLACE_ORDER=am
function mode.setup(players,cb)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
OF.util.publish(aY,cb.target or ag)
end
local function bP()
if not OF.util.asks(OF.arena,"find")then return nil end
local cw=gNetworkPlayers[0]
if cw==nil then return nil end
for _,bs in ipairs(am)do
local place=OF.arena.find(bs)
if place~=nil and place.level~=nil and place.level==cw.currLevelNum
and(place.area or 1)==(cw.currAreaIndex or 1)then
return bs
end
end
return nil
end
local function a7()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then
P,av={},false
else
P,av,T,O={},false,{},{}
end
end
local function aB()
local key=bP()
if key==nil then
N=true
return false
end
local at=OF.util.asks(OF.mgkit,"arena_measure")and OF.mgkit.arena_measure()or nil
if at==nil or at.reach<=0 then
N=true
return false
end
N=false
local cG=gNetworkPlayers[0]
local players=#ax()
local r=math.max(bi,math.min(a0(players),at.reach-bU))
OF.util.publish(aX,string.format("%s %.0f %.0f %.0f %.0f %.0f %.0f",key,cG.currLevelNum,
cG.currAreaIndex,r,at.x,at.y,at.z))
return true
end
local function a8()
local players=#ax()
U()
local f=field()
for id=1,ba(players)do
local g={id=id}
P[id]=g
a3(g,id*0.1,f)
g.born=0
end
aO()
end
function mode.pin()
a7()
if aB()then a8()end
end
mode.leadPin={
keys=function()return{aX}end,
run=function()aB()end,
facts=function()
local cx={noroom=N and 1 or nil}
N=false
return cx
end,
take=function(f)
a7()
N=f.noroom~=nil or field()==nil
if not N then a8()end
end,
}
local function b4(f)
if a_ then return end
local cH=gNetworkPlayers[0]
if cH==nil or OF.gamemodes.role(0)~=G then return end
a_=true
local a=(cH.globalIndex or 0)/16*2*math.pi
local x,z=f.x+math.sin(a)*f.r*0.5,f.z+math.cos(a)*f.r*0.5
local yaw=math.atan(f.x-x,f.z-z)
OF.net.snap_to(x,f.y+10,z,math.floor(yaw/math.pi*32768)%65536)
OF.util.camera_behind_soon()
end
function mode.on_start()
ak,aw,asked,ah={},nil,{},{}
al,X,aJ,a_=-99,nil,-1,false
chain,J=0,{}
aI()
ap()
end
function mode.bank(bQ)
local cI=gNetworkPlayers[bQ]
if cI==nil then return nil end
local g=cI.globalIndex
return{got=T[g]or 0,falls=O[g]or 0}
end
function mode.rejoin(bR,kept)
if not OF.util.is_host()then return false end
local cJ=gNetworkPlayers[bR]
if cJ==nil then return false end
local g=cJ.globalIndex
T[g]=type(kept)=="table"and tonumber(kept.got)or 0
O[g]=type(kept)=="table"and tonumber(kept.falls)or 0
J[g]=nil
U()
return true
end
mode.got_of=function(g)return aH(g)end
function mode.chain_bound(g,cq)
if cq~=nil then J[g]=cq end
return J[g]
end
function mode.late_join(a9)
OF.gamemodes.set_role(a9,G)
local cy=gNetworkPlayers[a9]
if OF.util.is_host()and cy~=nil then
T[cy.globalIndex],O[cy.globalIndex]=0,0
U()
end
return G
end
mode.seat={
score="none",
take=function(bS)
local g=OF.gamemodes.global_of(bS)
if g~=nil then T[g],O[g],J[g]=nil,nil,nil end
return nil
end,
}
function mode.fly_clock()
if OF.util.asks(OF.gamemodes,"hazard_time")then return OF.gamemodes.hazard_time()end
return OF.gamemodes.since_start()
end
function mode.scenery()
local f=field()
if OF.gamemodes.state()==OF.gamemodes.OFF or f==nil
or not aK(0)or not OF.util.round_screen()then
aI()
return
end
local t=mode.fly_clock()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then b4(f)end
ce()
cv(t,f)
bB(t)
br(t,f)
aR()
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local cz=gNetworkPlayers[0]
if cz==nil then return end
local role=OF.gamemodes.role(0)
if role~=G and role~=ae then return end
local got=aH(cz.globalIndex)
if got~=bb(0)then
if got>bb(0)and aJ>=0 then OF.gamemodes.cue("good")end
OF.util.publish_row(0,"ofScore",got)
end
aJ=got
if role==G and ay(cz.globalIndex)>=aU then
OF.gamemodes.set_role(0,ae)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if N then
OF.gamemodes.abandon("Fly Guy Stomp is played in a round arena.")
return
end
bY(OF.gamemodes.since_start())
local target=aA()
local bT=0
local f=field()
for _,entry in ipairs(OF.gamemodes.with_role(G))do
bT=bT+1
local cA,cl=entry.localIndex,entry.np
local m=gMarioStates[cA]
if f~=nil and cl~=nil and m~=nil and m.pos~=nil and J[cl.globalIndex]~=nil
and(cA==0 or cl.currPositionValid~=false)and aK(cA)and m.pos.y<=f.y+30
and(m.action==nil or(m.action&ACT_FLAG_AIR)==0)then
J[cl.globalIndex]=nil
end
local got=entry.np~=nil and aH(entry.np.globalIndex)or 0
if got>=target then
OF.gamemodes.finish("@ reached @ points and won.",entry.np.name,entry.np.name,
tostring(got))
return
end
end
if bT==0 then mode.on_timeout()end
end
function mode.still_winnable()
return#ax()+#OF.gamemodes.with_role(ae)>=2
end
function mode.terms()
return OF.lang.fill("first to @ points, or most at the clock",tostring(aA()))
end
function mode.on_timeout()
local everybody={}
for _,entry in ipairs(ax())do everybody[#everybody+1]=entry end
for _,entry in ipairs(OF.gamemodes.with_role(ae))do everybody[#everybody+1]=entry end
local best,names=OF.gamemodes.best_of(everybody,
function(entry)return entry.np~=nil and aH(entry.np.globalIndex)or 0 end)
if best==nil or best<=0 then
OF.gamemodes.finish("Nobody stomped a Fly Guy.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill((best==1 and"Time - a draw at 1 point."or"Time - a draw at @ points."),tostring(best)))
else
OF.gamemodes.finish("@ won - the most points.",names[1],names[1])
end
end
function mode.hud()
local f=field()
if f==nil then return end
if not aK(0)then
OF.gamemodes.away_banner("The trampoline is somewhere else")
return
end
local cK=gNetworkPlayers[0]
local role=OF.gamemodes.role(0)
if role==ae then
OF.gamemodes.out_banner("Three falls")
return
end
if role==G and cK~=nil then
local left=aU-ay(cK.globalIndex)
if OF.util.asks(OF.hud,"state_line")then
if left==1 then
OF.hud.state_line("last",OF.lang.t("Last fall"),{prio=60,tone="warn"})
else
OF.hud.state_line("falls",nil,{prio=50,icons=mode.fall_icons(left)})
end
end
OF.util.legend({OF.lang.t("Land on the trampoline - you bounce"),
OF.lang.t("A held as you land - the high bounce"),
OF.lang.t("Come down on a Fly Guy to stomp it")})
end
local r,g,b=OF.util.round_tone("cold")
OF.util.zone_ring(f,f.r,48,4,r,g,b,220,"edge")
end
function mode.fall_icons(left)
local items={}
for i=1,aU do
items[i]={icon="pip",tone="ink",empty=i>(left or 0)}
end
return items
end
function mode.out_cause()return OF.lang.t("Three falls")end
mode.boardTitle="Points"
function mode.cleanup()
aI()
if OF.util.is_host()then
for _,key in ipairs(b3)do OF.util.publish(key,nil)end
for _,key in ipairs(bM)do OF.util.publish(key,nil)end
end
P,av,T,O,N={},false,{},{},false
ak,aw,asked,ah={},nil,{},{}
al,X,aJ,a_=-99,nil,-1,false
chain,J=0,{}
return true
end
function mode.pauseControls()
return OF.pause.walking({jump=OF.lang.t("Jump - hold on landing for a high bounce")})
end
mode.contract={
syncKeys={"ofM_FgAt","ofM_FgFlies","ofM_FgFlies2","ofM_FgFlies3","ofM_FgGot",
"ofM_FgTo"},
leaves=function(_,_)end,
endStats={},
controls={},
rules="Bounce on the trampoline and stomp the Fly Guys - chained stomps are worth more. The most points wins.",
}
OF.gamemodes.register(mode)
