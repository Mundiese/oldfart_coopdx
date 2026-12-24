local aN="on"
local aA="out"
local aO="ofM_HexAt"
local X="ofM_HexLevel"
local ad="ofM_HexArea"
local aR="ofM_HexGone"
local ao=170
local d4=40
local a_=36
local cH=math.sqrt(3)
local a4=ao*cH
local aB=a_*a4
local ab=aB/(2*math.pi)
local bC=3
local b7=12
local T={0,-ab,0}
local P={12000,-aB/2}
local bd=3*a4
local aS="lasttile_drum"
local cA=420
local cI=0
local b8=900
local cm=70
local b0=45
local ax={
usual=b0,
snap=30,
steady=75,
slow=120,
}
local aj="usual"
local function aL()
local dH=ax[OF.gamemodes.option_now("fuse")or aj]
return dH or ax[aj]
end
function OF.gm_lasttile_fuse()
return aL()
end
local bf=60
local bP=60
local b1=320
local aT=2
local ay=6
local al=4
local bJ=36
local function bQ(q,r)
return 1.5*ao*r,a4*(q+r/2)
end
local function cn(fq,fr)
local fs=-fq-fr
local q,r,s=math.floor(fq+0.5),math.floor(fr+0.5),math.floor(fs+0.5)
local d_,d0,ds=math.abs(q-fq),math.abs(r-fr),math.abs(s-fs)
if d_>d0 and d_>ds then q=-r-s elseif d0>ds then r=-q-s end
return q,r
end
local function bR(x,z)
local fr=x/(1.5*ao)
local d6=z/a4-fr/2
return cn(d6,fr)
end
local function cB(q,r)
return(math.abs(q)+math.abs(r)+math.abs(q+r))/2
end
local function cC(di,bj)
local list,of={},{}
for d=di,bj do
for r=-bj,bj do
for q=-bj,bj do
if cB(q,r)==d then
local x,z=bQ(q,r)
list[#list+1]={q=q,r=r,x=x,z=z,d=d}
of[q..","..r]=#list
end
end
end
end
return{cells=list,of=of}
end
local a0={
plate=cC(0,4),
ring=cC(2,5),
core=cC(0,3),
}
local aC={cells={},of={}}
for _,r in ipairs({0,1,-1,2,-2,3,-3})do
for q=0,a_-1 do
if(q+2*r)%b7~=0 then
local x,s=bQ(q,r)
s=s%aB
aC.cells[#aC.cells+1]={q=q,r=r,x=x,s=s}
aC.of[q..","..r]=#aC.cells
end
end
end
local LAYOUTS={
lt_stack={shapes={"plate"},sky="pastell",colours="stack"},
lt_halo={shapes={"ring","core"},sky="abendgold",colours="stack"},
lt_drum={drum=true,sky="abendgold"},
}
local aP="lt_stack"
local a7={"lt_stack","lt_halo","lt_drum"}
local bu={"lemon","tangerine","coral","orchid","sky","mint"}
local cJ,c6,b9=0,1,2
local b4="ABCDEFGHIJKLMNOPQRSTUVWXYZa"
local J=nil
local aa=nil
local R=nil
local O=nil
local U=nil
local a8=0
local bk=5*30
local N=nil
local aD=nil
local bw=nil
local ae=nil
local ag=nil
local ai=nil
local a5=false
local aH=nil
local ca=90
local function bl()
local m=gMarioStates[0]
if ai==nil or m==nil or m.pos==nil then return false end
local dx,dy,dz=m.pos.x-ai[1],m.pos.y-ai[2],m.pos.z-ai[3]
return dx*dx+dy*dy+dz*dz<=400*400
end
local ap=nil
local aI=0
local am=0
local b2=90
local aQ=4
OF.gamemodes.hook("lasttile",HOOK_ON_LEVEL_INIT,function()
N=nil
aD=nil
ae=nil
end)
local mode={
key="lasttile",
caps={tiebreak=false},
contract={
syncKeys={"ofM_HexArea","ofM_HexAt","ofM_HexGone","ofM_HexLevel"},
late="watch",
death="engine",
leaves=function(_,_)end,
endStats={"Time"},
controls={},
rules="The tiles light up and fall away under your feet - keep moving. The last one standing wins.",
},
resultsBy="survival",
name="Last Tile",
blurb="the floor goes out under your feet - be the last one on it",
how="Floors of hexagon tiles hang over nothing.\n"
.."A tile you touch lights up white and falls away.\n"
.."Drop through the last floor and you are out.\n"
.."Arrive part way through and you watch instead.\n"
.."Last player still on a tile wins.",
minPlayers=2,
pinsOnPlayers=false,
maps=a7,
noVenues=true,
saysOut=true,
room={sweep={"cannons"}},
defaultLimit=180,
teams=false,
music=SEQ_EVENT_BOSS,
target={name="layers",
asks="Layers",
help="how many floors are stacked under you (the drum has one)",
default=al,
min=aT,max=ay,step=1},
options={
{key="fuse",name="Tile fuse",
help="the gap between reading the floor and running it",
choices={
{key="usual",name="normal",
help="a second and a half - long enough to cross a tile"},
{key="snap",name="short",
help="one second - as short as it goes"},
{key="steady",name="long",
help="two and a half seconds - for a first meeting"},
{key="slow",name="very long",
help="four seconds - a floor that outlasts a crowd"},
}},
},
}
mode.seat={
take=function(cb)
local g=OF.gamemodes.global_of(cb)
if g~=nil and U~=nil then U[g]=nil end
return nil
end,
}
local function aE()
return OF.gamemodes.with_role(aN,true)
end
local function av()
local list={}
for _,entry in ipairs(aE())do
if OF.gamemodes.in_contention(entry.localIndex)then
table.insert(list,entry)
end
end
return list
end
local function bn()
return OF.gamemodes.role(0)==aA
end
local function aU(at,dj)
if at.drum then return aC end
local list=at.def.shapes
local c0=at.layers-dj
return a0[list[c0%#list+1]]
end
local function co(cp)
local key,layers=string.match(cp,"^(lt_%a+) (%d+)$")
if key==nil or LAYOUTS[key]==nil then return nil end
layers=tonumber(layers)
local c7=LAYOUTS[key]
if c7.drum then layers=1 end
if layers<1 or layers>ay then return nil end
local at={key=key,def=c7,drum=c7.drum==true,layers=layers,packed=cp}
at.count={}
for cK=1,layers do at.count[cK]=#aU(at,cK).cells end
return at
end
local cq,cr=nil,nil
local function G()
local bo=gGlobalSyncTable[aO]
if type(bo)~="string"then return nil end
if bo~=cq then cq,cr=bo,co(bo)end
return cr
end
local function grid()
local dI=gNetworkPlayers[0]
if dI==nil then return nil end
if gGlobalSyncTable[X]~=dI.currLevelNum then return nil end
if gGlobalSyncTable[ad]~=dI.currAreaIndex then return nil end
return G()
end
local function aq(at,dl)
return cI-(at.layers-dl)*b8
end
local function bg(at,cL,dJ)
local c=aU(at,cL).cells[dJ]
if c==nil then return nil end
if at.drum then
local turn=c.s/ab
return c.x,T[2]+ab*math.cos(turn),T[3]+ab*math.sin(turn),
math.floor(turn*32768/math.pi+0.5)&0xFFFF
end
return c.x,aq(at,cL),c.z,0
end
local function aV(x,y,z)
local dy,dz=y-T[2],z-T[3]
local turn=math.atan(dz,dy)
if turn<0 then turn=turn+2*math.pi end
return turn*ab,math.sqrt(dy*dy+dz*dz)
end
local function bx(at,dm,x,y,z)
if at.drum then
local s=aV(x,y,z)
local q,r=bR(x,s)
return aC.of[(q%a_)..","..r]
end
local q,r=bR(x,z)
return aU(at,dm).of[q..","..r]
end
local function aW(at,x,y,z)
if at.drum then
local _,rr=aV(x,y,z)
local over=rr-ab
if over>=-bf and over<=bP then return 1 end
return nil
end
for cM=at.layers,1,-1 do
local top=aq(at,cM)
if y>=top-bf and y<=top+bP then return cM end
end
return nil
end
local function b3(at,y)
if at.drum then return 1 end
for cN=at.layers,1,-1 do
local top=aq(at,cN)
if y>=top-bf and y<=top+b1 then return cN end
end
for cO=at.layers,1,-1 do
if aq(at,cO)<=y then return cO end
end
return 1
end
local function bD(at,c1)
local out={}
for cP=1,at.layers do
local n=at.count[cP]
for first=1,n,3 do
local v=0
for k=2,0,-1 do
v=v*3+((first+k<=n)and c1(cP,first+k)or cJ)
end
out[#out+1]=string.sub(b4,v+1,v+1)
end
end
return table.concat(out)
end
local function a9(at)
local total=0
for dn=1,at.layers do total=total+math.ceil(at.count[dn]/3)end
return total
end
local cs,bS,bT=nil,nil,nil
local function aJ(at)
local text=gGlobalSyncTable[aR]
if at==cs and text==bS then return bT end
local rows={}
local ok=type(text)=="string"and#text==a9(at)
local cQ=1
for cR=1,at.layers do
local row={}
local n=at.count[cR]
for first=1,n,3 do
local v=0
if ok then
v=(string.find(b4,string.sub(text,cQ,cQ),1,true)or 1)-1
end
cQ=cQ+1
for k=0,2 do
if first+k<=n then row[first+k]=v%3 end
v=v//3
end
end
rows[cR]=row
end
cs,bS,bT=at,text,rows
return rows
end
local function cc(at)
local rows=aJ(at)
local count=0
for cS=1,at.layers do
for dK=1,at.count[cS]do
if rows[cS][dK]~=b9 then count=count+1 end
end
end
return count
end
local function aF()
local want=OF.gamemodes.target_for(mode.key)or al
return OF.util.clamp(math.floor(want),aT,ay)
end
local function cd()
local at=G()
if at~=nil then return at.layers,at end
return aF(),nil
end
local function aw(b5)
local d7=OF.gamemodes
local c8=d7.lobbyState~=nil and d7.lobbyState.held or nil
local asked={b5~=nil and b5.arena or false,c8~=nil and c8.arenaKey or false,
d7.arenaChoice or false}
for dL=1,3 do
local key=asked[dL]
if type(key)=="string"and LAYOUTS[key]~=nil then return key end
end
return aP
end
local function ah(at)
J,aa={},{}
U,a8={},OF.util.optional("get_global_timer",0)or 0
for cT=1,at.layers do
J[cT]={}
aa[cT]={}
end
end
local function ak(at)
OF.util.publish(aR,bD(at,function(cU,c9)
if aa[cU][c9]then return b9 end
if J[cU][c9]~=nil then return c6 end
return cJ
end))
end
function mode.setup(players,bz)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,aN)
end
R=OF.util.clamp(math.floor(tonumber(bz~=nil
and bz.target)or OF.gamemodes.target_for(mode.key)
or al),aT,ay)
O=aw(bz)
OF.util.publish(aO,O.." "..tostring(R))
local at=G()
if at~=nil then
ah(at)
ak(at)
end
local place=OF.util.asks(OF.arena,"find_walk")and OF.arena.find_walk(O)or nil
if place~=nil and type(place.level)=="number"then
OF.util.publish(X,place.level)
OF.util.publish(ad,place.area or 1)
end
end
function mode.waiting_room(c2)
R=aF()
O=aw(c2)
OF.util.publish(aO,O.." "..tostring(R))
local at=G()
if at~=nil then
ah(at)
ak(at)
end
local place=OF.util.asks(OF.arena,"find_walk")and OF.arena.find_walk(O)or nil
if place~=nil and type(place.level)=="number"then
OF.util.publish(X,place.level)
OF.util.publish(ad,place.area or 1)
end
return at~=nil
end
function mode.pin()
local dM=gNetworkPlayers[0]
if dM==nil then return end
local at=G()
if at==nil then
OF.util.publish(aO,(O or aP).." "..tostring(R or aF()))
at=G()
if at==nil then return end
end
ah(at)
ak(at)
OF.util.publish(X,dM.currLevelNum)
OF.util.publish(ad,dM.currAreaIndex)
end
mode.leadPin={
keys={aO,X,ad,aR},
give=function()return{layers=R,layout=O}end,
given=function(cV)
R=tonumber(cV.layers)or R
if type(cV.layout)=="string"and LAYOUTS[cV.layout]~=nil then O=cV.layout end
end,
facts=function()
local at=G()
local dN={layers=at~=nil and at.layers or nil}
J,aa=nil,nil
return dN
end,
take=function(dp)
local at=G()
if at~=nil and tonumber(dp.layers)~=nil then
ah(at)
U=nil
local rows=aJ(at)
for ce=1,at.layers do
for da,v in pairs(rows[ce]or{})do
if v==b9 then aa[ce][da]=true
elseif v==c6 then J[ce][da]=aL()end
end
end
end
end,
}
function mode.on_start()
if not bl()then ag=nil end
ap=nil
aI=0
aH=OF.util.optional("get_global_timer",0)or 0
a5=false
end
function mode.late_join(dq)
return aA
end
function mode.terms()
local frames=ax[OF.gamemodes.option_showing(mode.key,"fuse")
or aj]or ax[aj]
local layers,at=cd()
if at~=nil and at.drum then
return OF.lang.fill("the last one on the drum - @s a tile",string.format("%.1f",frames/30))
end
return OF.lang.fill("the last one on a tile - @ layers, @s a tile",
tostring(layers),string.format("%.1f",frames/30))
end
function mode.standing(az)
if OF.gamemodes.role(az)==aA then return"OUT"end
if not OF.util.can_play(az)then return"AWAY"end
local at=grid()
local dO=gNetworkPlayers[az]
local m=gMarioStates[az]
if at==nil or dO==nil or m==nil or m.pos==nil then return nil end
if gGlobalSyncTable[X]~=dO.currLevelNum then return nil end
if gGlobalSyncTable[ad]~=dO.currAreaIndex then return nil end
if at.drum then return nil end
return"L"..tostring(b3(at,m.pos.y))
end
local bh=setmetatable({},{__mode="k"})
local models={}
local bU=nil
local function model(name)
if models[name]==nil then
local id=OF.util.optional("smlua_model_util_get_id",nil,name)
if id==E_MODEL_ERROR_MODEL then id=nil end
models[name]=id or false
end
return models[name]or nil
end
local function c3()
if bU==nil then
bU=OF.util.optional("smlua_collision_util_get",nil,"of_lt_hex_col")or false
end
return bU or nil
end
local function bE(at,dr,dC,db)
if at.drum then
if dC then return model("of_lt_drum_lit_geo")end
local c=db~=nil and aC.cells[db]or nil
return model((c~=nil and c.r%2~=0)and"of_lt_drum_ink_geo"or"of_lt_drum_teal_geo")
end
if dC then return model("of_lt_hex_lit_geo")end
local c4=at.layers-dr
return model("of_lt_hex_"..bu[c4%#bu+1].."_geo")
end
local bF,aK=nil,0
local function ct()
local now=OF.util.optional("get_global_timer",0)or 0
if now~=bF then bF,aK=now,bJ end
if aK<=0 then return false end
aK=aK-1
return true
end
local function cu(o)
o.oFlags=(OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1)|(OBJ_FLAG_ACTIVE_FROM_AFAR or 0)
o.oIntangibleTimer=-1
o.oDrawingDistance=20000
o.oCollisionDistance=20000
end
local function cv(o)
local t=bh[o]
if t==nil then
OF.util.optional("obj_mark_for_deletion",nil,o)
return
end
local dD=o.header~=nil and o.header.gfx or nil
if dD~=nil then dD.skipInViewCheck=true end
if t.colLoaded or not ct()then return end
t.colLoaded=true
local col=c3()
if col==nil then return end
o.collisionData=col
local px,py,pz,dt=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAnglePitch
local du=OF.gravplanet
if du~=nil then du.loadingCollision="drawn"end
for _,at in ipairs(t.solid)do
o.oPosX,o.oPosY,o.oPosZ=at[1],at[2],at[3]
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=0,0,0
OF.util.optional("obj_build_transform_from_pos_and_angle",nil,o,0x06,0x12)
local h=OF.util.optional("load_static_object_collision",nil)
if h~=nil then t.handles[#t.handles+1]=h end
end
if du~=nil then du.loadingCollision=false end
o.oPosX,o.oPosY,o.oPosZ,o.oFaceAnglePitch=px,py,pz,dt
OF.util.optional("obj_build_transform_from_pos_and_angle",nil,o,0x06,0x12)
end
local bi=nil
if type(hook_behavior)=="function"then
local ok,id=pcall(hook_behavior,nil,OBJ_LIST_SURFACE or 9,false,cu,cv,"of last tile")
if ok then bi=id end
end
local function bG(at,d5,dP,x,y,z)
if not at.drum then return{{x,y,z}}end
local c=aC.cells[dP]
local list={{c.x,P[1],P[2]+c.s}}
if c.s<bd then list[#list+1]={c.x,P[1],P[2]+c.s+aB}end
if c.s>aB-bd then list[#list+1]={c.x,P[1],P[2]+c.s-aB}end
return list
end
local function bH(cf)
local t=bh[cf]
if t~=nil then
for i,h in ipairs(t.handles)do
if OF.util.alive(h)then OF.util.optional("remove_static_object_collision",nil,h)end
t.handles[i]=nil
end
bh[cf]=nil
end
if OF.util.owns(cf)then OF.util.optional("obj_mark_for_deletion",nil,cf)end
end
local function ba()
return{key="drum",name="Orbit Drum",tube=true,c={T[1],T[2],T[3]},
r=ab,bench={P[1],P[2]},props={}}
end
local function bI(i)
return OF.gamemodes.role(i)==aA
end
local function cg()
local c5=OF.gravplanet
if c5==nil or type(c5.stand_tube)~="function"then return end
if c5.on and c5.set==aS then return end
c5.stand_tube(aS,ba())
c5.free_body=bI
end
local function cw()
local GP=OF.gravplanet
if GP==nil then return end
if GP.free_body==bI then GP.free_body=nil end
if GP.set==aS then GP.take()end
if GP.SETS~=nil then GP.SETS[aS]=nil end
end
local function build(at)
N,ae={},{}
aD=at.packed
bw=aI
if bi==nil or not OF.util.asks(OF.slots,"spawn_non_sync")then return end
for aX=at.layers,1,-1 do
N[aX],ae[aX]={},{}
for ch=1,at.count[aX]do
local dQ=bE(at,aX,false,ch)
local x,y,z,cW=bg(at,aX,ch)
local t={solid=bG(at,aX,ch,x,y,z),handles={},loaded=false}
local o=OF.slots.spawn_non_sync(bi,dQ or(E_MODEL_NONE or 0),x,y,z,function(n)
bh[n]=t
n.oFaceAnglePitch,n.oFaceAngleYaw,n.oFaceAngleRoll=cW,0,0
n.oMoveAnglePitch,n.oMoveAngleYaw,n.oMoveAngleRoll=0,0,0
end)
if o~=nil then
bh[o]=t
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=cW,0,0
end
N[aX][ch]=o
end
end
end
local function a1()
if N~=nil then
for _,row in pairs(N)do
for dR,dS in pairs(row)do
bH(dS)
row[dR]=nil
end
end
end
N,aD,ae=nil,nil,nil
cw()
end
local function bp(at)
if N==nil then return end
local rows=aJ(at)
local b6=bE(at,1,true)
for bK=1,at.layers do
local mine,dc=N[bK],ae[bK]
if mine~=nil then
for bV=1,at.count[bK]do
local a2=mine[bV]
local cX=rows[bK][bV]
if a2~=nil and cX==b9 then
if OF.util.owns(a2)and bw~=nil and aI-bw>1 then
OF.gamemodes.round_sound_throttled("lasttile",aQ,
SOUND_GENERAL_DONUT_PLATFORM_EXPLOSION,a2)
end
bH(a2)
mine[bV]=nil
elseif a2~=nil and cX==c6 and not dc[bV]then
dc[bV]=true
if OF.util.owns(a2)and b6~=nil then
OF.slots.set_model(a2,b6)
OF.gamemodes.round_sound_throttled("lasttilelit",aQ,
SOUND_GENERAL_SWISH_AIR_2,a2)
end
end
end
end
end
end
local function aM(at)
local list={}
if at.drum then
for dT,c in ipairs(aC.cells)do
if c.r==0 then list[#list+1]={cell=dT,a=c.s}end
end
else
local top=aU(at,at.layers)
local dd=top==a0.ring and 4 or 3
for dU,c in ipairs(top.cells)do
if c.d==dd then list[#list+1]={cell=dU,a=math.atan(c.z,c.x)}end
end
end
table.sort(list,function(a,b)return a.a<b.a end)
return list
end
local function cD()
local dE=gNetworkPlayers[0]
if dE==nil then return 1,1 end
local mine,count=1,0
for _,entry in ipairs(aE())do
local d1=gNetworkPlayers[entry.localIndex]
if d1~=nil then
count=count+1
if d1.globalIndex<dE.globalIndex then mine=mine+1 end
end
end
return mine,math.max(count,mine)
end
local function bb(at)
if ag==at.packed then return end
if OF.gamemodes.role(0)~=aN or not OF.util.asks(OF.net,"snap_to")then
ag=at.packed
return
end
local list=aM(at)
if#list==0 then return end
local place,count=cD()
local pick=list[math.floor((place-1)*#list/count)+1]or list[1]
local x,y,z,dv=bg(at,at.layers,pick.cell)
if x==nil then return end
if at.drum then
local turn=dv*math.pi/32768
y,z=y+100*math.cos(turn),z+100*math.sin(turn)
OF.net.snap_to(x,y,z,0)
else
local face=OF.util.optional("atan2s",0,-z,-x)or 0
y=y+100
OF.net.snap_to(x,y,z,face)
end
ai={x,y,z,aI}
a5=false
aH=OF.util.optional("get_global_timer",0)or 0
OF.util.camera_behind_soon()
ag=at.packed
end
local function dw(at)
if at.drum then return bC*1.5*ao+1500,T[2],T[3],-0x4000 end
return 0,cI+500,-(5.5*a4+900),0
end
local bq=125
local function bA()
if gLakituState==nil or gLakituState.pos==nil then return end
if OF.util.asks(OF.camera,"active")and OF.camera.active()then return end
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then return end
if gLakituState.mode==(CAMERA_MODE_NEWCAM or 0x12)then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local floor=tonumber(m.floorHeight)
if floor==nil then return end
local want=floor+bq
if(tonumber(gLakituState.pos.y)or 0)<want then gLakituState.pos.y=want end
end
local function aG()
local s=OF.gamemodes.state()
return s==OF.gamemodes.ACTIVE or s==OF.gamemodes.COUNTDOWN
end
local function cx()
if N==nil then return false end
for _,row in pairs(N)do
for _,dV in pairs(row)do
local t=bh[dV]
if t~=nil and not t.colLoaded then return false end
end
end
return true
end
local function br(at)
if OF.gamemodes.role(0)~=aN or not OF.util.can_play(0)then return end
if OF.util.asks(OF.gamemodes,"arrived")and not OF.gamemodes.arrived()then return end
if ag==at.packed and ai~=nil and aI-ai[4]>20 and not bl()then
ag=nil
end
if ag~=at.packed and cx()then bb(at)end
end
function mode.scenery()
if not aG()and not OF.gamemodes.is_waiting()then return end
aI=aI+1
local at=grid()
if at==nil or not OF.util.round_screen()or OF.gamemodes.sceneryGone then
if aD~=nil then a1()end
return
end
if aD~=at.packed then
a1()
build(at)
end
if at.drum then cg()end
bp(at)
if OF.gamemodes.state()==OF.gamemodes.COUNTDOWN then br(at)end
end
function mode.update()
if not aG()then return end
local at=grid()
if at==nil then
ag=nil
return
end
bb(at)
if not at.drum then bA()end
if bn()or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
if not a5 then
if aW(at,m.pos.x,m.pos.y,m.pos.z)~=nil then
a5=true
elseif aH~=nil and(OF.util.optional("get_global_timer",0)or 0)-aH<ca then
return
end
end
local out
if at.drum then
local _,rr=aV(m.pos.x,m.pos.y,m.pos.z)
out=rr<ab-cA
else
local bL=aW(at,m.pos.x,m.pos.y,m.pos.z)
if bL~=nil then
if ap~=nil and bL<ap and bL==1 then
OF.gamemodes.cue("hazard",nil,"hxbottom")
end
ap=bL
end
out=m.pos.y<aq(at,1)-cm
end
if out then
OF.gamemodes.set_role(0,aA)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
end
end
function mode.before_mario_update(m)
if not bn()then
if m~=nil and m.playerIndex==0 then OF.gm_lasttile.perchCam=false end
return
end
OF.gamemodes.set_ghost(true)
local at=grid()
if at==nil or m==nil or m.playerIndex~=0 or m.pos==nil then return end
local x,y,z,yaw=dw(at)
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.y=yaw
OF.gm_lasttile.perch_camera(at,m)
end
local aY={packed=nil,set=nil}
local function cy(at)
if aY.packed~=at.packed then
local dF={}
for _,s in ipairs(aM(at))do dF[s.cell]=true end
aY.packed,aY.set=at.packed,dF
end
return aY.set
end
local function de(at,d8,dA,dW)
if U==nil then return true end
local g=d8.globalIndex
if U[g]then return true end
local now=OF.util.optional("get_global_timer",0)or 0
if(dA==at.layers and cy(at)[dW])or now-a8>bk then
U[g]=true
return true
end
return false
end
local ci=160
local bs={}
for _,name in ipairs({"ACT_LEDGE_GRAB","ACT_LEDGE_CLIMB_SLOW_1","ACT_LEDGE_CLIMB_SLOW_2",
"ACT_LEDGE_CLIMB_DOWN","ACT_LEDGE_CLIMB_FAST"})do
if type(_G[name])=="number"then bs[_G[name]]=true end
end
local function cz(at,m)
if not at.drum and bs[m.action or 0]then return m.pos.y+ci end
return m.pos.y
end
local function df(at)
local changed=false
for _,entry in ipairs(av())do
local np=gNetworkPlayers[entry.localIndex]
local m=gMarioStates[entry.localIndex]
if np~=nil and m~=nil and m.pos~=nil
and np.currLevelNum==gGlobalSyncTable[X]
and np.currAreaIndex==gGlobalSyncTable[ad]then
local p=m.pos
local y=cz(at,m)
local aZ=aW(at,p.x,y,p.z)
local bW=aZ~=nil and bx(at,aZ,p.x,y,p.z)or nil
if bW~=nil and J[aZ]~=nil
and not aa[aZ][bW]and J[aZ][bW]==nil and de(at,np,aZ,bW)then
J[aZ][bW]=aL()
changed=true
end
end
end
for cY=1,at.layers do
local bM=J[cY]
if bM~=nil then
for cE,left in pairs(bM)do
if left<=1 then
bM[cE]=nil
aa[cY][cE]=true
changed=true
else
bM[cE]=left-1
end
end
end
end
if changed then ak(at)end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if J==nil then return end
local at=grid()
if at==nil and OF.gamemodes.room_by_lead()then at=G()end
if at==nil then
am=am+1
if am>=b2 then
am=0
OF.gamemodes.abandon("The host is not in the arena - the floor cannot burn.")
end
return
end
am=0
if#J~=at.layers then ah(at)end
df(at)
local left=av()
if#left<=1 and#OF.gamemodes.still_here()>1 then
if#left==1 then
OF.gamemodes.finish("@ won.",left[1].np.name,left[1].np.name)
elseif#aE()>0 then
OF.gamemodes.abandon(OF.gamemodes.NO_CONTEST)
else
OF.gamemodes.finish("The floor took everybody.")
end
end
end
function mode.on_timeout()
local left=av()
if#left==0 then
OF.gamemodes.finish("The floor took everybody.")
else
local names={}
for _,entry in ipairs(left)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#left==1 and"Time - 1 player won."or"Time - @ players won.",{names=names},
tostring(#left))
end
end
function mode.cleanup()
a1()
if bn()then
OF.gamemodes.set_ghost(false)
if OF.gamemodes.state()~=OF.gamemodes.OFF then OF.gamemodes.set_role(0,aN)end
end
if OF.util.is_host()then
OF.util.publish(aO,nil)
OF.util.publish(X,nil)
OF.util.publish(ad,nil)
OF.util.publish(aR,nil)
end
J,aa,U=nil,nil,nil
ag,ap,ai=nil,nil,nil
am=0
R,O=nil,nil
aI=0
end
function mode.tiles_left()
local at=G()
return at~=nil and cc(at)or nil
end
function mode.out_cause()return OF.lang.t("Through the floor")end
function mode.sky_dome()
local at=grid()
return at~=nil and at.def.sky or nil
end
function mode.hud()
if bn()then
OF.gamemodes.out_banner()
return
end
if grid()==nil then
OF.gamemodes.away_banner("The floor is somewhere else")
end
end
local bt={
lemon={238,196,58},tangerine={236,132,60},coral={226,88,104},
orchid={178,104,206},sky={78,150,228},mint={66,190,150},
teal={52,176,188},ink={72,96,200},
}
local function bX(d9,ea,rr,cF,dB,k)
djui_hud_set_color(math.floor(cF[1]*k),math.floor(cF[2]*k),math.floor(cF[3]*k),dB)
local w,h=rr,rr*cH
for turn=0,2 do
djui_hud_set_rotation(math.floor(turn*65536/6+0.5),0.5,0.5)
djui_hud_render_rect(d9-w/2,ea-h/2,w,h)
end
djui_hud_set_rotation(0,0,0)
end
local function bY(key,x,y,w,h,cZ)
local H=OF.hud
if H==nil or type(H.art)~="function"or djui_hud_render_texture_tile==nil then return false end
local tex=H.art("of_lt_pic_"..string.sub(key,4))
if tex==nil then return false end
local pw,ph=256,144
djui_hud_set_color(24,22,40,cZ)
djui_hud_render_rect(x,y,w,h)
local tw,th=w,w*ph/pw
if th>h then th,tw=h,h*pw/ph end
local restore=djui_hud_get_filter~=nil and djui_hud_get_filter()or nil
if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
djui_hud_set_color(255,255,255,cZ)
djui_hud_render_texture_tile(tex,x+(w-tw)/2,y+(h-th)/2,tw*ph/(pw*pw),th/ph,0,0,pw,ph)
if djui_hud_set_filter~=nil and restore~=nil then djui_hud_set_filter(restore)end
return true
end
local function bZ(key)
return function(x,y,w,h,a6,card)
if djui_hud_render_rect==nil or djui_hud_set_rotation==nil then return false end
a6=math.floor(a6 or 255)
if bY(key,x,y,w,h,a6)then return true end
djui_hud_set_color(24,22,40,a6)
djui_hud_render_rect(x,y,w,h)
local dG=LAYOUTS[key]
local d2,d3=x+w/2,y+h/2
if dG.drum then
local dg=bC*1.5*ao+ao
local scale=math.min(w/(2*dg),h/(2*ab))*0.9
for _,c in ipairs(aC.cells)do
local turn=c.s/ab
local cj=math.cos(turn)
if cj>0.1 then
bX(d2+c.x*scale,d3-math.sin(turn)*ab*scale,
ao*scale*(0.5+0.44*cj),bt[(c.r%2==0)and"teal"or"ink"],
a6,0.4+0.6*cj)
end
end
return true
end
local shapes=dG.shapes
local ck=0
for _,name in ipairs(shapes)do
for _,c in ipairs(a0[name].cells)do ck=math.max(ck,math.abs(c.x),math.abs(c.z))end
end
local scale=math.min(w,h)*0.42/(ck+ao)
for bN=1,0,-1 do
local name=shapes[bN%#shapes+1]
local dX=bt[bu[bN+1]]
local off=bN*math.min(w,h)*0.06
for _,c in ipairs(a0[name].cells)do
bX(d2+c.x*scale+off,d3+c.z*scale+off,ao*scale*0.94,dX,a6,
bN==0 and 1 or 0.55)
end
end
return true
end
end
OF.hud=OF.hud or{}
OF.hud.CARD_ART=OF.hud.CARD_ART or{}
for _,key in ipairs(a7)do
OF.hud.CARD_ART["of_lt_card_"..string.sub(key,4)]=bZ(key)
end
OF.gm_lasttile={
HEX_R=ao,HEX_W=a4,DRUM_R=ab,DRUM_C=aB,DRUM=aC,SHAPES=a0,
LAYOUTS=LAYOUTS,BENCH=P,AXIS=T,PAD=bd,
hex_xz=bQ,hex_of=bR,cell_at=bx,cell_pos=bg,pack_rows=bD,
gone_rows=aJ,letters_for=a9,published_grid=G,
start_cells=aM,solids_of=bG,drum_planet=ba,layout_picked=aw,
PLACE_MOST=bk,
}
OF.gm_lasttile.books=function()return J,aa end
OF.gm_lasttile.burn=df
local a3=225
OF.gm_lasttile.PERCH_CAM_UP=a3
OF.gm_lasttile.perchCam=false
function OF.gm_lasttile.perch_camera(at,m)
local LT=OF.gm_lasttile
if at==nil or not at.drum then return false end
local L=gLakituState
if L==nil or L.mode==(CAMERA_MODE_ROM_HACK or 0x13)or L.mode==(CAMERA_MODE_NEWCAM or 0x12)then
return false
end
if OF.util.asks(OF.camera,"active")and OF.camera.active()then return false end
local c_=false
if not LT.perchCam then
LT.perchCam=true
c_=OF.util.camera_behind_soon()==true
end
local c=m~=nil and m.area~=nil and m.area.camera or nil
if c~=nil and c.pos~=nil and m.pos~=nil then
local want=m.pos.y+a3
if c.pos.y<want then c.pos.y=want end
if L.goalPos~=nil and L.goalPos.y<want then L.goalPos.y=want end
if L.pos~=nil and L.pos.y<want then L.pos.y=want end
end
return c_
end
function OF.gm_lasttile.debug(bO,cG)
local n,b_,bB,dh=0,0,0,0
for l,row in pairs(N or{})do
for c,dY in pairs(row)do
local t=bh[dY]
if t~=nil then
n=n+1
if t.colLoaded then b_=b_+1 end
bB=bB+#t.handles
if ae~=nil and ae[l]~=nil and ae[l][c]then dh=dh+1 end
end
end
end
local one=nil
if bO~=nil and cG~=nil then
local dZ=N~=nil and N[bO]~=nil and N[bO][cG]or nil
one=dZ==nil and"gone"or((ae[bO]or{})[cG]and"lit"or"standing")
end
return n,b_,bB,dh,one
end
OF.gm_lasttile.cell_here=function(x,y,z)
local at=grid()
if at==nil then return nil end
local cl=aW(at,x,y,z)
return cl,cl~=nil and bx(at,cl,x,y,z)or nil,at
end
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
