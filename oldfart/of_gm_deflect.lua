OF=OF or{}
OF.PARTY_ARENAS=OF.PARTY_ARENAS or{
"bowser1","bowser2","bowser3","the_plate",
}
local bg="ofM_DfAt"
local aR="ofDfBall"
if type(OF.gamemodes.stream_codec)=="function"then
OF.gamemodes.stream_codec(aR,1,{rows=";",fields=" "})
end
local aE="ofDfParry"
local bz="ofDfHit"
local al="ofDfLives"
local aL="in"
local aA="out"
local G=4
local U,ad,aB,a9=0,1,2,3
local ba,bG,cw=0,1,2
local O=360
local bh=360
local bH=90
local bA=60
local bi=80
local b9=90
local aS=45
local bZ=90
local b_=400
local b0=6
local cl=0.10
local b1=0.004
local cJ=250
local aY=150
local bj=30
local bk=3
local cx=400
local cy=math.pi/3
local ca=300
local a7={steady=40,gentle=34,fierce=52}
local cb={tenth=0.10,twentieth=0.05,fifth=0.20}
local bO={half=15,third=10,most=22}
local cc={one=1,two=2,three=3,four=4}
local bl={one=1,two=2,three=3}
local function aM(cC,key,first)
return cC[OF.gamemodes.option_now(key)or first]or cC[first]
end
local function a8()return aM(a7,"speed","steady")end
local function bn()return aM(cb,"gain","tenth")end
local function bP()return aM(bO,"window","half")end
local function aJ()return aM(bl,"lives","one")end
local tick=0
local ax={}
for b=1,G do
ax[b]={phase=U,x=0,y=0,z=0,dx=0,dy=0,dz=1,
speed=0,target=-1,serial=0,why=ba,
wait=0,chase=0,free=0,hold=0,gap=0}
end
local aT={}
local bB={}
local am=0
local T=false
local aF=0
local bC={}
local J={}
for b=1,G do
J[b]={
prev={x=0,y=0,z=0,gap=0},
cur={x=0,y=0,z=0,gap=0},
phase=U,target=-1,serial=0,speed=0,why=ba,
arrived=0,span=bk,
}
end
local aG=nil
local ao={}
local aU={}
local drawn={}
for b=1,G do drawn[b]={x=0,y=0,z=0,gap=0,live=false}end
local ae=nil
local aw=false
local aj=0
local bo=0
local judged={}
local az={}
local aN={}
local aH=1
local bQ=0
local out=false
local aZ=nil
local aK={}
local ag,a_=nil,-9999
local aO=0
local function bD()
aO=aO+1
for s=0,(MAX_PLAYERS or 16)-1 do
local role=OF.gamemodes.role(s)
if role==aA and aK[s]~=aA then
ag,a_=s,aO
end
aK[s]=role
end
end
local bp,bq,br,aI,bb={},{},{},{},{}
for k=1,ca*G do
bp[k],bq[k],br[k],aI[k],bb[k]=0,0,0,0,0
end
local function cD()
return OF.gamemodes.role(0)==aL
end
local function aC()
return OF.gamemodes.with_role(aL)
end
local bR,a5=nil,nil
local function cm()
local text=gGlobalSyncTable[bg]
if type(text)~="string"or text==""then return nil end
if text~=bR then
local level,area,x,y,z=text:match(
"^(%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+)$")
bR=text
if level==nil then
a5=nil
else
a5={level=tonumber(level),area=tonumber(area),
x=tonumber(x),y=tonumber(y),z=tonumber(z)}
end
end
return a5
end
local b2=5*30
local aP=0
local function ap(aV,at)
if OF.gamemodes.role(aV)~=aL then return false end
if not OF.gamemodes.in_contention(aV)then return false end
return OF.gamemodes.distance_to_place(at,aV)~=nil
end
local function b7(yaw)
local a=(yaw or 0)/65536*2*math.pi
return math.sin(a),math.cos(a)
end
local function a0(left)
if left<2 then return 0 end
local c1=OF.gamemodes.option_now("balls")or"one"
local n=c1=="auto"and math.min(4,math.ceil(left/5))
or aM(cc,"balls","one")
return math.max(1,math.min(n,left-1))
end
local cn={}
local function bs()
local parts=cn
for b=1,G do
local s=ax[b]
parts[b]=string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",
s.phase,s.serial,s.target,s.x,s.y,s.z,
math.floor(s.speed*10+0.5),s.gap,s.why)
end
return table.concat(parts,";")
end
local function cz()
OF.gamemodes.stream_send(aR,bs())
am=0
T=false
end
local bt="(%-?%d+)"
local dg="^"..bt.." "..bt.." "..bt.." "..bt.." "..bt
.." "..bt.." "..bt.." "..bt.." "..bt.."$"
local function c2(text)
aG=text
local b=0
for part in string.gmatch(text or"","[^;]+")do
b=b+1
if b>G then break end
local h=J[b]
local phase,serial,target,x,y,z,speed,co,why=part:match(dg)
if phase~=nil then
phase,serial=tonumber(phase),tonumber(serial)
x,y,z,co=tonumber(x),tonumber(y),tonumber(z),tonumber(co)
local c3=h.phase==U or phase==ad
local cV=serial~=h.serial
if c3 then
h.prev.x,h.prev.y,h.prev.z,h.prev.gap=x,y,z,co
else
h.prev.x,h.prev.y,h.prev.z=h.cur.x,h.cur.y,h.cur.z
h.prev.gap=cV and co or h.cur.gap
end
h.cur.x,h.cur.y,h.cur.z,h.cur.gap=x,y,z,co
h.span=OF.util.clamp(tick-h.arrived,1,15)
h.arrived=tick
h.phase,h.serial,h.target=phase,serial,tonumber(target)
h.speed=tonumber(speed)/10
h.why=tonumber(why)
end
end
for rest=b+1,G do J[rest].phase=U end
end
local function cp(b)
local h=J[b]
local u=OF.util.clamp((tick-h.arrived)/h.span,0,1)
local p,c=h.prev,h.cur
return p.x+(c.x-p.x)*u,p.y+(c.y-p.y)*u,
p.z+(c.z-p.z)*u,p.gap+(c.gap-p.gap)*u
end
local function cq()
local np=gNetworkPlayers[0]
return np~=nil and np.globalIndex or-2
end
local function N(b)
local h=J[b]
return(h.phase==aB or h.phase==a9 or h.phase==ad)
and h.target==cq()
end
local function b8(cE,ox,oy,oz)
if cE==nil then return false end
if cE<=O then return true end
local cN=math.sqrt(ox*ox+oy*oy+oz*oz)
if cN<1 then return false end
local across=cE*math.sqrt(ox*ox+oz*oz)/cN
local cO=cE*math.abs(oy)/cN
return across<=O and cO<=bh
end
local function a1(b)
local m=gMarioStates[0]
local c0=drawn[b].gap
if m==nil or m.pos==nil then return c0<=O end
local x,y,z=cp(b)
return b8(c0,x-m.pos.x,y-(m.pos.y+bi),z-m.pos.z)
end
local function ak(b)
local h=J[b]
if h.phase~=aB and h.phase~=a9 then return math.huge end
return drawn[b].gap/math.max(h.speed,1)
end
local function bK(b)
local d=drawn[b]
local x,y,z,cr=cp(b)
d.x,d.y,d.z,d.gap=x,y,z,cr
d.live=J[b].phase~=U
if not d.live or J[b].phase==ad or not N(b)then
return d
end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return d end
local dh,di,dj=m.pos.x,m.pos.y+bi,m.pos.z
local c4,c5,c6=x-dh,y-di,z-dj
local cF=math.sqrt(c4*c4+c5*c5+c6*c6)
if cF<1 then return d end
local w=OF.util.clamp((1500-cr)/1000,0,1)
local rx,ry,rz=dh+c4/cF*cr,di+c5/cF*cr,dj+c6/cF*cr
d.x,d.y,d.z=x+(rx-x)*w,y+(ry-y)*w,z+(rz-z)*w
return d
end
local function ab(cd)
local m=gMarioStates[cd]
if m==nil or m.pos==nil then return nil end
return m.pos.x,m.pos.y+bi,m.pos.z
end
local function aQ(b,g)
for other=1,G do
if other~=b and ax[other].phase~=U and ax[other].target==g then
return true
end
end
return false
end
local function ah(b,at)
local best,bS,cG,ce=nil,nil,nil,nil
for _,entry in ipairs(aC())do
local cW=entry.localIndex
if ap(cW,at)then
local g=network_global_index_from_local(cW)
if aQ(b,g)then
ce=ce or cW
else
local when=aT[g]or-1
local cP=bB[g]or g
if best==nil or when<bS
or(when==bS and cP<cG)then
best,bS,cG=cW,when,cP
end
end
end
end
return best or ce
end
local function aD(b,at,a2,yaw)
local dI,dJ=b7(yaw)
local px,_,pz=ab(a2)
if px==nil then return ah(b,at)end
local bd,bT,bE,bU=nil,nil,nil,nil
local cf=nil
for _,entry in ipairs(aC())do
local cA=entry.localIndex
if cA~=a2 and ap(cA,at)then
local g=network_global_index_from_local(cA)
if aQ(b,g)then
cf=cf or cA
else
local dK,_,dL=ab(cA)
local c7,c8=dK-px,dL-pz
local cg=math.sqrt(c7*c7+c8*c8)
local bN=0
if cg>1 then
local dl=OF.util.clamp((c7*dI+c8*dJ)/cg,-1,1)
bN=math.acos(dl)
end
if bN<=cy and(bd==nil or cg<bT)then
bd,bT=cA,cg
end
if bE==nil or bN<bU then
bE,bU=cA,bN
end
end
end
end
return bd or bE or cf
end
local function choose(b,cX,why)
local s=ax[b]
local g=cX~=nil and network_global_index_from_local(cX)or-1
s.target=g
s.serial=s.serial+1
s.why=why
s.chase=0
s.hold=0
local c9,ty,tz=nil,nil,nil
if cX~=nil then c9,ty,tz=ab(cX)end
if c9~=nil then
local dm,dn,dp=c9-s.x,ty-s.y,tz-s.z
s.gap=math.sqrt(dm*dm+dn*dn+dp*dp)
else
s.gap=O*10
end
if g>=0 then aT[g]=tick end
T=true
end
local function P(b,at,cY)
local s=ax[b]
s.phase=ad
s.x,s.y,s.z=at.x,at.y+b_,at.z
local was=s.speed
if OF.gamemodes.since_start()>=120 and type(was)=="number"and was>0 then
s.speed=math.min(math.max(was,a8())*(1+bn()),aY)
else
s.speed=a8()
end
s.wait=cY
s.free=0
s.gap=0
choose(b,ah(b,at),ba)
end
local function bF(s)
return cl+b1*s.chase
end
local b3=300
local bL=-10000
function OF.gm_deflect_keep_up(x,y,z)
if OF.gamemodes.host_outside_room()then return y end
local floor=OF.util.optional("find_floor_height",nil,x,y+b3,z)
if type(floor)~="number"or floor<=bL then return y end
if y<floor+bi then return floor+bi end
return y
end
local function cZ(s,dM)
local da,dq,dr=ab(dM)
if da==nil then return end
local db,dc,dd=da-s.x,dq-s.y,dr-s.z
local bf=math.sqrt(db*db+dc*dc+dd*dd)
s.gap=bf
if bf<=bA then
s.phase=a9
s.hold=0
s.x,s.y,s.z,s.gap=da,dq,dr,0
T=true
return
end
local wx,wy,wz=db/bf,dc/bf,dd/bf
if s.free>0 then
s.free=s.free-1
elseif bf<=cJ then
s.dx,s.dy,s.dz=wx,wy,wz
else
local dt=OF.util.clamp(s.dx*wx+s.dy*wy+s.dz*wz,-1,1)
local cH=math.acos(dt)
local allow=bF(s)
local k=cH<=allow and 1 or allow/cH
local nx=s.dx+(wx-s.dx)*k
local ny=s.dy+(wy-s.dy)*k
local nz=s.dz+(wz-s.dz)*k
local n=math.sqrt(nx*nx+ny*ny+nz*nz)
if n<0.001 then nx,ny,nz,n=wx,wy,wz,1 end
s.dx,s.dy,s.dz=nx/n,ny/n,nz/n
end
local step=math.min(s.speed,bf)
s.x,s.y,s.z=s.x+s.dx*step,s.y+s.dy*step,s.z+s.dz*step
s.y=OF.gm_deflect_keep_up(s.x,s.y,s.z)
s.chase=s.chase+1
end
local function bV(de,key,b)
local row=gPlayerSyncTable[de]
local text=row~=nil and row[key]or nil
if type(text)~="string"then return nil end
local R=bC[de]
if R==nil then
R={parry=nil,hit=nil,p={},h={},pYaw=0,
pCount=0,hCount=0}
bC[de]=R
end
if key==aE then
if R.parry~=text then
R.parry=text
local n=0
for v in string.gmatch(text,"%-?%d+")do
n=n+1
R.p[n]=tonumber(v)or 0
end
R.pYaw=n>0 and R.p[n]or 0
R.pCount=n-1
end
if b>(R.pCount or 0)then return 0,R.pYaw end
return R.p[b],R.pYaw
end
if R.hit~=text then
R.hit=text
local n=0
for v in string.gmatch(text,"%d+")do
n=n+1
R.h[n]=tonumber(v)or 0
end
R.hCount=n
end
if b>(R.hCount or 0)then return 0 end
return R.h[b]
end
local function cK(b,du)
local s=ax[b]
local p,yaw=bV(du,aE,b)
if p==s.serial then return"parry",yaw end
if bV(du,bz,b)==s.serial then return"hit"end
return nil
end
local function cs(b,at,wanted)
local s=ax[b]
if s.phase==U then
if b<=wanted then P(b,at,aS)end
return
end
local li=s.target>=0 and OF.util.local_from_global(s.target)or nil
if li==nil or not ap(li,at)then
if b>wanted then
s.phase,s.target=U,-1
T=true
return
end
choose(b,ah(b,at),cw)
if s.phase==a9 then s.phase,s.free=aB,0 end
if s.target<0 then return end
li=OF.util.local_from_global(s.target)
if li==nil then return end
end
local cQ,yaw=cK(b,li)
if cQ=="parry"then
local dv,_,dN=ab(li)
local fx,fz=b7(yaw)
s.dx,s.dy,s.dz=fx,0,fz
if dv~=nil and s.phase==a9 then
s.x,s.z=dv+fx*bA,dN+fz*bA
end
s.speed=math.min(s.speed*(1+bn()),aY)
s.phase=aB
s.free=b0
choose(b,aD(b,at,li,yaw),bG)
return
elseif cQ=="hit"then
if b>wanted then
s.phase,s.target=U,-1
T=true
else
P(b,at,aS)
end
return
end
if s.phase==ad then
s.wait=s.wait-1
local tx,dw,dA=ab(li)
if tx~=nil then
local dB,dC,dD=tx-s.x,dw-s.y,dA-s.z
s.gap=math.sqrt(dB*dB+dC*dC+dD*dD)
end
if s.wait<=0 then
s.phase=aB
if tx~=nil and s.gap>0 then
s.dx,s.dy,s.dz=(tx-s.x)/s.gap,(dw-s.y)/s.gap,
(dA-s.z)/s.gap
end
T=true
end
elseif s.phase==aB then
cZ(s,li)
elseif s.phase==a9 then
local dE,dO,dP=ab(li)
if dE~=nil then s.x,s.y,s.z=dE,dO,dP end
s.gap=0
s.hold=s.hold+1
if s.hold>b9 then P(b,at,aS)end
end
end
local mode={
key="deflect",
caps={tiebreak=false},
resultsBy="survival",
name="Deflect",
blurb="a flame hunts one player at a time - punch it back",
how="A flame hunts one player at a time, faster every time.\n"
.."Punch or kick it back and it turns on somebody else.\n"
.."It goes to whoever is nearest the way you face.\n"
.."Swing early and your next swing waits a second.\n"
.."A touch costs a life. Last one standing wins.",
aims={
[aL]="When the flame comes for you, punch it as it arrives.",
},
minPlayers=2,
maps=OF.PARTY_ARENAS,
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=180,
teams=false,
lensRole=aA,
music=SEQ_LEVEL_BOSS_KOOPA_FINAL,
options={
{key="speed",name="Flame speed",
help="its speed when it is sent from the middle",
choices={
{key="steady",name="normal",
help="a little quicker than Mario at a sprint"},
{key="gentle",name="gentle",
help="only just faster than a run - for a first meeting"},
{key="fierce",name="fierce",
help="much faster than a run - the first swing counts"},
}},
{key="gain",name="Speed-up per parry",
help="how much faster the flame goes after every parry",
choices={
{key="tenth",name="normal",
help="a tenth faster each hit - long rallies end in a blur"},
{key="twentieth",name="gentle",
help="a twentieth faster each hit - long rallies stay readable"},
{key="fifth",name="steep",
help="a fifth faster each time - twice as fast in three"},
}},
{key="window",name="Parry window",
help="the time a punch or kick can meet the flame",
choices={
{key="half",name="normal",
help="half a second, the original's window"},
{key="third",name="tight",
help="a third of a second - for a lobby that parries well"},
{key="most",name="wide",
help="most of a second - forgiving, for a first evening"},
}},
{key="balls",name="Flames",
help="more flames for a big lobby",
choices={
{key="one",name="one",
help="a single hunter, whatever the lobby holds"},
{key="auto",name="auto",
help="one flame for every five left, up to four"},
{key="two",name="two",
help="two at once, one again for the last two"},
{key="three",name="three",
help="for a lobby of eight or more"},
{key="four",name="four",
help="for a full lobby of twelve to sixteen"},
}},
{key="lives",name="Lives",
help="how many touches of the flame put you out",
choices={
{key="one",name="one life",
help="one touch and you are out"},
{key="two",name="two lives",
help="the first touch is a warning"},
{key="three",name="three lives",
help="a longer round for a smaller lobby"},
}},
{key="replay",name="Replay at the end",
help="the seconds before the round was decided, again",
choices={
{key="short",name="the last three seconds",
help="played inside the ending - no extra wait"},
{key="long",name="the last six seconds",
help="the ending waits three seconds more"},
{key="off",name="no replay",
help="the winner's line over the world, as before"},
}},
},
presets={
{key="classic",name="Classic",help="the usual round",sets={}},
{key="beginner",name="Beginner",help="a gentle flame, a wide window, two lives",
sets={speed="gentle",gain="twentieth",window="most",lives="two"}},
{key="pro",name="Pro",help="a fierce flame, a steep climb, a tight window",
sets={speed="fierce",gain="fifth",window="third"}},
},
}
function mode.replayDecider()
if ag==nil or aO-a_>300 then return nil end
return ag
end
local function b4(ch)
local dF=gNetworkPlayers[ch]
if dF==nil then return nil end
for b=1,G do
local h=J[b]
if h.phase~=U and h.target==dF.globalIndex then
return true,ak(b)<30
end
end
return nil
end
function mode.setup(players,df)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,aL)
end
end
local cB=-10000
function mode.pin()
local here=OF.gamemodes.here_place(0)
if here==nil then return end
local y=here.y
local floor=OF.util.optional("find_floor_height",nil,
here.x,here.y+100,here.z)
if type(floor)=="number"and floor>cB then y=floor end
OF.util.publish(bg,string.format("%.0f %.0f %.0f %.0f %.0f",
here.level,here.area,here.x,y,here.z))
end
mode.leadPin={keys={bg}}
local function bu()
OF.util.publish_row(0,aE,"0 0 0 0 0")
OF.util.publish_row(0,bz,"0 0 0 0")
end
function mode.on_start()
tick=0
aP=0
ae,aw,aj=nil,false,0
bQ=0
out=false
aG=nil
for b=1,G do
judged[b],az[b],aN[b]=0,0,0
J[b].phase,J[b].serial,J[b].target=U,0,-1
end
aH=aJ()
bu()
OF.util.publish_row(0,al,cD()and aH or 0)
if OF.util.is_host()then
aF=(aF+1000)%900000
for b=1,G do
ax[b].phase,ax[b].target,ax[b].serial=U,-1,aF
end
aT={}
bB={}
for _,entry in ipairs(aC())do
local g=network_global_index_from_local(entry.localIndex)
if g~=nil then bB[g]=OF.util.random()end
end
bC={}
am=0
T=true
end
aZ=nil
end
local function cR(text)
if out then return end
out=true
OF.gamemodes.set_role(0,aA)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
aZ=text
end
local function bI(text)
aH=math.max(aH-1,0)
OF.util.publish_row(0,al,aH)
if aH<=0 then
cR(text)
return
end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("HIT"),
OF.lang.plural(aH,"1 life left","@ lives left"),{quiet=true})
end
OF.gamemodes.cue("bad")
end
local function bM(yaw)
OF.util.publish_row(0,aE,string.format("%.0f %.0f %.0f %.0f %.0f",
az[1],az[2],az[3],az[4],yaw))
end
local function b5()
OF.util.publish_row(0,bz,string.format("%.0f %.0f %.0f %.0f",
aN[1],aN[2],aN[3],aN[4]))
end
local X=nil
local aa=nil
local function ci()
if X==nil then
X,aa={},{}
for _,dG in ipairs({ACT_PUNCHING,ACT_MOVE_PUNCHING,ACT_JUMP_KICK,
ACT_SLIDE_KICK,ACT_DIVE})do
X[dG]=true
end
aa[ACT_PUNCHING]=true
aa[ACT_MOVE_PUNCHING]=true
end
return X,aa
end
local function c_(m)
local cS,cL=ci()
local cI=m.action
local cM=cS[cI]==true and cI~=bo
local again=cL[cI]==true and m.controller~=nil
and OF.util.has_flag(m.controller.buttonPressed or 0,B_BUTTON)
bo=cI
return cM or again
end
local function a3()
for b=1,G do
if N(b)then return true end
end
return false
end
function mode.update()
bD()
if out or not cD()then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local at=cm()
if(m.health or 0)<0x880 then m.health=0x880 end
m.hurtCounter=0
if at~=nil and m.pos.y<at.y-cx then
bI("Off the edge")
if not out and OF.util.asks(OF.net,"snap_to")then
OF.net.snap_to(at.x,at.y+60,at.z,nil)
OF.util.camera_behind_soon()
end
return
end
if c_(m)and tick>=aj then
ae=tick
aw=a3()
end
local ct=bP()
local live=ae~=nil and tick-ae<=ct
for b=1,G do
local h=J[b]
if N(b)and h.phase~=ad and judged[b]~=h.serial then
local dH=drawn[b].gap
if live and a1(b)then
judged[b]=h.serial
az[b]=h.serial
bM(m.faceAngle.y)
ae=nil
live=false
OF.gamemodes.cue("good")
elseif dH<=bH then
judged[b]=h.serial
aN[b]=h.serial
b5()
bI("The flame got you")
if out then return end
end
end
end
if ae~=nil and tick-ae>ct then
if aw or a3()then aj=tick+bj end
ae=nil
end
end
function mode.host_update()
local at=cm()
if at==nil then return end
local left=aC()
if#left<=1 then
if#left==1 then
local name=left[1].np.name
OF.gamemodes.finish("@ won.",name,name)
else
OF.gamemodes.finish("Everybody went out.")
end
return
end
local aq=0
for _,entry in ipairs(left)do
if ap(entry.localIndex,at)then aq=aq+1 end
end
if aq==0 then
OF.gamemodes.abandon("Nobody left in the arena for the flame to chase.")
return
end
if aq==1 then
aP=aP+1
if aP>=b2 then
for _,entry in ipairs(left)do
if ap(entry.localIndex,at)then
local name=entry.np.name
OF.gamemodes.finish("@ won.",name,name)
return
end
end
end
else
aP=0
end
local wanted=a0(aq)
for b=1,G do
if ax[b].phase==U and b<=wanted and ax[b].serial==aF
and b==1 then
P(b,at,bZ)
else
cs(b,at,wanted)
end
end
am=am+1
if T or am>=bk then cz()end
end
function mode.on_timeout()
local left=aC()
local a6={}
for _,entry in ipairs(left)do
if OF.gamemodes.in_contention(entry.localIndex)then a6[#a6+1]=entry end
end
if#a6>0 then left=a6 end
if#left==1 then
OF.gamemodes.finish("@ won.",left[1].np.name,
left[1].np.name)
return
end
if#left==0 then
OF.gamemodes.finish("Everybody went out.")
return
end
local names={}
for _,entry in ipairs(left)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#left==1 and"Time - 1 player won."or"Time - @ players won.",{names=names},
tostring(#left))
end
local function aW(b,index)
return(b-1)*ca+(index%ca)+1
end
local function bW()
if not OF.util.asks(OF.replay,"recording")or not OF.replay.recording()then
return
end
local index=OF.replay.written()
for b=1,G do
local k=aW(b,index)
local d=drawn[b]
aI[k]=d.live and 1 or 0
bp[k],bq[k],br[k]=d.x,d.y,d.z
bb[k]=(N(b)or ak(b)<30)and 1 or 0
end
end
local function b6()
if not OF.util.asks(OF.replay,"playing")or OF.replay.playing()~="end"then
return nil
end
if OF.util.asks(OF.replay,"shown")then
local at=OF.replay.shown()
if at~=nil then return math.floor(at)end
end
local play=OF.replay.play
if play==nil then return nil end
return(play.from or 0)+math.max((play.t or 1)-1,0)
end
local function cu(b,x,y,z)
local bX=OF.util.handle_obj(ao[b])
if bX==nil then
bX=OF.util.optional("spawn_non_sync_object",nil,
id_bhvStaticObject,E_MODEL_BLUE_FLAME,x,y,z,nil)
ao[b]=OF.util.handle(bX,id_bhvStaticObject)
if bX~=nil then
OF.util.optional("obj_set_billboard",nil,bX)
bX.oAnimState=0
aU[b]=E_MODEL_BLUE_FLAME
end
end
return bX
end
local function ay(b)
OF.util.handle_drop(ao[b])
ao[b]=nil
end
local function bw(b,x,y,z,red,speed)
local bJ=cu(b,x,y,z)
if bJ==nil then return end
bJ.oPosX,bJ.oPosY,bJ.oPosZ=x,y,z
bJ.oAnimState=(bJ.oAnimState+1)%8
local want=red and E_MODEL_RED_FLAME or E_MODEL_BLUE_FLAME
if aU[b]~=want then
OF.util.optional("obj_set_model_extended",nil,bJ,want)
aU[b]=want
end
OF.util.optional("obj_scale",nil,bJ,
OF.util.clamp(3+((speed or 40)-40)/50,3,5))
end
local function cj(bx)
if bx>60 then return nil end
return math.max(2,math.floor(bx/4))
end
local ai={}
for b=1,G do ai[b]=0 end
function mode.scenery()
tick=tick+1
if not OF.util.round_screen()then
for b=1,G do ay(b)end
return
end
local text=OF.gamemodes.stream_read(aR)
if type(text)=="string"and text~=aG then c2(text)end
local bY=b6()
for b=1,G do
local d=bK(b)
local h=J[b]
if bY~=nil then
local k=aW(b,bY)
if aI[k]==1 then
bw(b,bp[k],bq[k],br[k],bb[k]==1,h.speed)
else
ay(b)
end
elseif d.live then
local mine=N(b)
bw(b,d.x,d.y,d.z,mine or ak(b)<30,h.speed)
if h.serial~=ai[b]then
if h.why==bG and ai[b]~=0 then
OF.gamemodes.round_sound_from(OF.util.handle_obj(ao[b]),SOUND_OBJ_FLAME_BLOWN)
end
if mine and not out then
OF.gamemodes.cue("hazard")
end
ai[b]=h.serial
end
if mine and not out then
local every=cj(ak(b))
if every~=nil and tick-bQ>=every then
bQ=tick
OF.gamemodes.round_sound(SOUND_MENU_CHANGE_SELECT)
end
end
else
ay(b)
end
end
bW()
end
function mode.hud()
local m=gMarioStates[0]
local mine=nil
for b=1,G do
if N(b)then mine=b end
end
if mine~=nil and not out and m~=nil and m.pos~=nil then
local inside=a1(mine)and J[mine].phase~=ad
local cT={x=m.pos.x,y=m.pos.y+10,z=m.pos.z}
if inside then
OF.util.zone_ring(cT,O,32,3,255,70,50,230)
else
OF.util.zone_ring(cT,O,32,2,255,255,255,150)
end
if OF.util.asks(OF.hud,"state_line")then
if tick<aj then
OF.hud.state_line("early",OF.lang.t("Too early"),{prio=90,tone="bad"})
end
OF.hud.state_line("mine",OF.lang.t("It's on you"),{prio=85,tone="bad",urgent=true})
end
end
end
function mode.out_cause()return aZ end
function mode.cleanup()
for b=1,G do ay(b)end
if OF.util.is_host()then
OF.util.publish(bg,nil)
OF.gamemodes.stream_send(aR,nil)
for b=1,G do ax[b].phase,ax[b].target=U,-1 end
end
bu()
OF.util.publish_row(0,al,0)
for b=1,G do
J[b].phase,J[b].target=U,-1
ai[b]=0
end
aG=nil
bR,a5=nil,nil
out=false
aK={}
ag,a_=nil,-9999
aO=0
end
function mode.terms()
local pick=OF.gamemodes.option_showing("deflect","lives")or"one"
local n=bl[pick]or 1
return OF.lang.fill("last one standing, @ each",
n==1 and"one life"or(tostring(n).." lives"))
end
function mode.standing(aX)
if OF.gamemodes.role(aX)==aA then return"OUT"end
if not OF.util.can_play(aX)then return"AWAY"end
local row=gPlayerSyncTable[aX]
local n=row~=nil and row[al]or nil
if type(n)=="number"and aJ()>1 then return tostring(n)end
return nil
end
mode.sim=ax
mode.heard=J
mode.drawn=drawn
mode.pack_balls=bs
mode.next_after_parry=aD
mode.balls_wanted=a0
mode.PARRY_REACH=O
mode.PARRY_TALL=bh
mode.in_ring=b8
mode.HIT_REACH=bH
mode.WHIFF_LOCK=bj
mode.TOP_SPEED=aY
mode.SPEED_STOPS=a7
mode.phases={GONE=U,WAITING=ad,FLYING=aB,HOLD=a9}
function mode.lives_left()return aH end
function mode.trail_at(b,index)
local k=aW(b,index)
return aI[k]==1,bp[k],bq[k],br[k]
end
local a4={}
local av={}
function mode.targets(cU)
local _=cU
for i=#av,1,-1 do av[i]=nil end
for _,entry in ipairs(OF.util.connected_players())do
local index=entry.localIndex
if index~=0 then
local after,cv=b4(index)
if after then
local t=a4[index]or{label="target",priority=75,
compass="offscreen"}
a4[index]=t
t.id="flame:"..tostring(index)
t.player=index
t.tone=cv and{255,70,50}or{255,170,70}
t.urgent=cv
av[#av+1]=t
end
end
end
return av
end
function mode.pauseControls()
return OF.pause.walking({attack=OF.lang.t("Punch the flame back")})
end
function mode.may_bank(ck)
local row=gPlayerSyncTable[ck]
local left=row~=nil and tonumber(row[al])or nil
if left~=nil and left<aJ()then return false end
return true
end
mode.contract={
syncKeys={"ofM_DfAt"},
leaves=function(_,_)end,
endStats={},
controls={},
rules="Punch or kick the flame back as it arrives, or it takes you out. The last player standing wins.",
}
OF.gamemodes.register(mode)
