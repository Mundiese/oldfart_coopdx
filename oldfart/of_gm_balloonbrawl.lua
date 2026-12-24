OF=OF or{}
OF.balloonbrawl=OF.balloonbrawl or{}
local G=OF.balloonbrawl
local K={}
G.K=K
K.KEY="balloonbrawl"
K.ROLE="floating"
K.ROLE_OUT="out"
K.AT_KEY="ofM_BbField"
K.ROW="ofBb"
K.CLAIM="ofBbClaim"
K.START=3
K.GUARD=45
K.REFILL=90
K.CLAIM_GAP=8
K.REACH=900
K.FALL=1200
K.ANCHOR_BACK,K.ANCHOR_UP=30,70
K.LINK_BACK,K.LINK_UP=78,22
K.FIRST_BACK,K.FIRST_UP=40,30
K.SPRING,K.DRAG,K.SLACK=0.07,0.84,1.15
K.SWAY=14
K.BALLOON_SCALE=1.25
K.MIDDLE=40*K.BALLOON_SCALE
K.RADIUS=30*K.BALLOON_SCALE
K.STOMP_SIDE,K.STOMP_OVER=38,34
K.BOUNCE=40
K.HIT_AHEAD,K.HIT_UP,K.HIT_REACH=70,70,75
K.BODY_HEIGHT,K.PLATE_THICK=160,52
K.LOW_TOP,K.HIGH_TOP=300,560
K.PLATFORMS={
{a=0,out=0,top=K.HIGH_TOP,scale=1.0},
}
for k=0,5 do
K.PLATFORMS[#K.PLATFORMS+1]={a=k*60,out=1100,top=K.LOW_TOP,scale=1.0}
end
K.STRING_GEO="of_bb_string_geo"
K.STRING_LEN=100
K.MAPS={"bowser1","bowser2","bowser3","the_plate","desert_cage","ice_donut"}
function G.venue_here(key)return OF.mappacks.has(key)end
K.VENUES={"lanternring","mosaic","hardwood","dodgecourt","rimcourt","sentrysquare",
"pinwheel","bramblewick","clockspring","kelpglass","cinderhold"}
K.PLAYABLE={}
for _,key in ipairs(K.MAPS)do K.PLAYABLE[#K.PLAYABLE+1]=key end
for _,key in ipairs(K.VENUES)do K.PLAYABLE[#K.PLAYABLE+1]=key end
K.LEFT_OUT={
igloo="a maze of ice walls round an entry tunnel - no floor a chain can run (the rig: no middle platform fits)",
volcano="ledges round a lava pit - nowhere to stand two chains",
pyramid="ramps down into a sand pit, amps and a Goomba spawner",
wigglercave="off every game mode's rotation",
the_stadium="Football's alone",
the_stadium2="Volleyball's alone",
empty="The Tiles - the host struck it for this mode (142)",
tiles_sand="a ground of The Tiles, no round's arena (144)",
tiles_grass="a ground of The Tiles, no round's arena (144)",
tiles_stone="a ground of The Tiles, no round's arena (144)",
tiles_snow="a ground of The Tiles, no round's arena (144)",
empty2="The Void - no floor at all",
the_studio="the green screen - no round but Blast Grid (the host, 02.10)",
littlemoon="a planet: its pull is to its middle - a chain hanging by world up and a fall measured down cannot stand on it",
tower="a square of floor too small for sixteen chains (the rig: 1300 of floor, two platforms fit)",
wmotr="islands too far apart to walk between",
cotmc="one long cave with a current through it",
aquarium="a glass box full of water - a chain cannot float under water (the rig: 400 of floor)",
ship="under water above the deck",
anvil="Knock Out's stage: its own plates at 360 and 760, one-way, and Smash's camera",
colonnade="Knock Out's stage: its own one-way plates and Smash's camera",
pagoda="Knock Out's stage: its own one-way plates and Smash's camera",
marigoldbay="a race track - a lap, not a floor",
ochremesa="a race track - a lap, not a floor",
afterhours="a race track - a lap, not a floor",
whitecrown="a race track - a lap, not a floor",
cometcrown="a race track in the sky - a lap, not a floor",
colosseum="a shooter arena 11800 across, walls and a hypogeum - the chains lost in it",
tramyard="Shred Session's skate park - bowls, ramps and rails, 18000 across",
glacierrink="an ice rink 6000 x 10000 - nobody stands still under a chain on ice",
shatterdome="Turbo Breakthrough's octagon, 10800 across",
turbodome="Supersonic Soccer's field, 8192 x 10240",
highwind="Teeter Tower's pads, 1400 apart in the air",
vespergrand="Zombies' map of four storeys",
wardenrest="Vorhelm's arena, on no mode's picker (`onlyFor = {}`)",
cloverlinks="Golf's course (286), six holes over grass",
dunemere="Golf's seaside course (M5), six holes over dunes",
cragspire="Golf's mountain course (M5), six holes over crags and a gorge",
frostbowl="Ice Hockey's rink (286), boards round the ice",
felledgrove="Liorah's glade (307), a boss's ring",
hollowloom="Skarnith's closed chamber, a boss's ring",
coinpalace="the Coin Palace (429), the lobby's games hall - everybody in it sits rounds out",
}
K.PLATFORM_OUT,K.PLATFORM_LEAST,K.PLATFORM_SHARE=1100,450,0.55
K.SPOKE_STEP,K.SPOKE_REACH,K.SPOKE_DROP=100,4000,200
K.CLEAR_UNDER,K.CLEAR_OVER,K.HALF,K.REACH_DROP=120,420,160,120
K.SLIDE_STEP=80
local ay=K.PLAYABLE
G.PLACE_ORDER=ay
K.IS_MAP={}
for _,key in ipairs(K.MAPS)do K.IS_MAP[key]=true end
function G.frames()
return(OF.gamemodes.since_start()or 0)*30
end
local function a3(a)return math.sin((a or 0)*math.pi/0x8000)end
local function a4(a)return math.cos((a or 0)*math.pi/0x8000)end
if OF.ball~=nil and type(OF.ball.resolve_at_load)=="function"then
OF.ball.resolve_at_load({K.STRING_GEO})
end
local X=nil
local function aJ()
if X==nil then
X=false
if OF.util.optional("mod_file_exists",false,"actors/"..K.STRING_GEO..".bin")then
local id=OF.util.optional("smlua_model_util_get_id",nil,K.STRING_GEO)
if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then X=id end
end
end
return X or nil
end
function G.parse(text)
local out={n=0,by=-1,serial=0,kind="-",guard=false}
if type(text)~="string"then return out end
local n,by,serial,kind,guard=string.match(text,"^(%d+),(%-?%d+),(%d+),([%a%-]),([01])$")
if n==nil then return out end
out.n,out.by,out.serial=tonumber(n),tonumber(by),tonumber(serial)
out.kind,out.guard=kind,guard=="1"
return out
end
function G.pack(s)
return string.format("%.0f,%.0f,%.0f,%s,%.0f",math.max(0,math.min(9,s.n or 0)),s.by or-1,
(s.serial or 0)%100000,s.kind or"-",s.guard and 1 or 0)
end
local ak={}
local function ae(al)
local row=gPlayerSyncTable[al]
local text=row~=nil and row[K.ROW]or nil
local c=ak[al]
if c~=nil and c.text==text then return c.s end
local s=G.parse(text)
ak[al]={text=text,s=s}
return s
end
G.row_of=ae
function G.pops_of(aS)
return math.floor(OF.util.row_score(gPlayerSyncTable[aS])or 0)
end
local aa={text=nil,field=nil}
function G.field()
local at=gGlobalSyncTable[K.AT_KEY]
if type(at)~="string"then return nil end
if aa.text==at then return aa.field end
local key,x,y,z,out,bt,level,area,rule,bz=string.match(at,
"^(%S+) (%-?%d+) (%-?%d+) (%-?%d+) (%d+):?(%d*) (%-?%d+) (%-?%d+) (%a+) ?(%a*)$")
local f=nil
if key~=nil then
f={key=key,x=tonumber(x),y=tonumber(y),z=tonumber(z),out=tonumber(out),
reach=tonumber(bt),level=tonumber(level),area=tonumber(area),rule=rule,text=at,
void=bz=="void"}
end
aa.text,aa.field=at,f
return f
end
local function aF(f,aT)
local np=gNetworkPlayers[aT or 0]
return f~=nil and np~=nil and np.currLevelNum==f.level and np.currAreaIndex==f.area
end
local U={}
G.chains=U
local function aQ(m,k,t,bA)
local yaw=m.faceAngle.y or 0
local bJ,bK=-a3(yaw),-a4(yaw)
local back=K.FIRST_BACK+K.LINK_BACK*k
local up=K.FIRST_UP+K.LINK_UP*k
local bj=K.SWAY*math.sin(t*0.11+k*1.3+bA)
return m.pos.x+bJ*back+bK*bj,
m.pos.y+K.ANCHOR_UP+up,
m.pos.z+bK*back-bJ*bj
end
function G.step_chain(am,m,t)
local c=U[am]
local yaw=m.faceAngle.y or 0
local bB=m.pos.x-a3(yaw)*K.ANCHOR_BACK
local bC=m.pos.y+K.ANCHOR_UP
local bD=m.pos.z-a4(yaw)*K.ANCHOR_BACK
local bk=am*0.7
local bb=c==nil
if c~=nil then
local dx,dy,dz=bB-c.ax,bC-c.ay,bD-c.az
bb=dx*dx+dy*dy+dz*dz>800*800
end
if bb then
c={links={}}
U[am]=c
for k=1,K.START do
local x,y,z=aQ(m,k-1,t,bk)
c.links[k]={x=x,y=y,z=z,vx=0,vy=0,vz=0}
end
end
c.ax,c.ay,c.az=bB,bC,bD
local px,py,pz=bB,bC,bD
for k=1,K.START do
local l=c.links[k]
local rx,ry,rz=aQ(m,k-1,t,bk)
l.vx=(l.vx+(rx-l.x)*K.SPRING)*K.DRAG
l.vy=(l.vy+(ry-l.y)*K.SPRING)*K.DRAG
l.vz=(l.vz+(rz-l.z)*K.SPRING)*K.DRAG
l.x,l.y,l.z=l.x+l.vx,l.y+l.vy,l.z+l.vz
local most=(k==1)and math.sqrt((K.FIRST_BACK-K.ANCHOR_BACK)^2+K.FIRST_UP^2)+30
or math.sqrt(K.LINK_BACK^2+K.LINK_UP^2)
most=most*K.SLACK
local dx,dy,dz=l.x-px,l.y-py,l.z-pz
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d>most and d>0 then
local s=most/d
l.x,l.y,l.z=px+dx*s,py+dy*s,pz+dz*s
end
px,py,pz=l.x,l.y,l.z
end
return c
end
function G.middle(l)
return l.x,l.y+K.MIDDLE,l.z
end
local me={n=0,by=-1,serial=0,kind="-",guardT=0,emptyT=0,
seq=0,claimT=-100,pops=0,said=nil,fellAt=nil,dealt=false}
G.me=me
local N={}
local R={}
local ab={}
G.pending=ab
function G.seen_of(i)return R[i],N[i]end
local function ai()
local text=G.pack({n=me.n,by=me.by,serial=me.serial,kind=me.kind,
guard=me.guardT>0})
if text~=me.said then
me.said=text
OF.util.publish_row(0,K.ROW,text)
end
end
local function ad(aU)
return OF.gamemodes.role(aU)==K.ROLE
end
local function az(x,y,z)
if OF.util.asks(OF.celebrate,"puff")then OF.celebrate.puff(x,y,z)end
if OF.util.asks(OF.gamemodes,"round_sound")then
OF.gamemodes.round_sound(SOUND_GENERAL_BALLOON_POP or SOUND_OBJ_DEFAULT_DEATH or 0)
end
end
function G.lose(a5,kind)
if me.n<=0 or me.guardT>0 then return false end
local c=U[0]
local l=c~=nil and c.links[me.n]or nil
if l~=nil then az(G.middle(l))end
me.n=me.n-1
me.by,me.kind,me.serial=a5 or-1,kind or"f",me.serial+1
me.guardT=K.GUARD
if me.n<=0 then
local f=G.field()
if f~=nil and f.rule=="points"then
me.emptyT=K.REFILL
OF.gamemodes.cue("bad")
else
if G.void_on(f)then G.void_out()end
OF.gamemodes.set_role(0,K.ROLE_OUT)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("NO BALLOONS"),OF.lang.t("Watch the rest float"))
end
end
else
OF.gamemodes.cue("bad")
end
ai()
return true
end
function G.take_claim(aO,aK,kind)
if not ad(0)then return false end
local m,p=gMarioStates[0],gMarioStates[aO]
if m==nil or p==nil or m.pos==nil or p.pos==nil then return false end
local dx,dy,dz=p.pos.x-m.pos.x,p.pos.y-m.pos.y,p.pos.z-m.pos.z
if dx*dx+dy*dy+dz*dz>K.REACH*K.REACH then return false end
return G.lose(aK,kind)
end
local function bl(kind)
me.pops=me.pops+1
OF.util.publish_row(0,"ofScore",me.pops)
if kind=="s"and me.n<K.START and ad(0)then
me.n=me.n+1
me.emptyT=0
ai()
OF.gamemodes.cue("good")
end
end
local function aZ()
local bL=gNetworkPlayers[0]
return bL~=nil and bL.globalIndex or nil
end
function G.read_rows()
local mine=aZ()
local function bn(i)
local bM=gNetworkPlayers[i]
return bM==nil or not bM.connected
end
for i in pairs(N)do if bn(i)then N[i]=nil end end
for i in pairs(R)do if bn(i)then R[i]=nil end end
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
if i~=0 and entry.np~=nil then
local row=gPlayerSyncTable[i]
local aA=row~=nil and row[K.CLAIM]or nil
if N[i]==nil then
N[i]=aA or false
elseif(aA or false)~=N[i]then
N[i]=aA or false
if type(aA)=="string"then
local v,_,_,kind=string.match(aA,"^(%d+):(%d+):(%d+):(%a)$")
if mine~=nil and tonumber(v)==mine then
G.take_claim(i,entry.np.globalIndex,kind)
end
end
end
local s=ae(i)
if R[i]~=s.serial then
local first=R[i]==nil
R[i]=s.serial
if not first and mine~=nil and s.by==mine and ab[entry.np.globalIndex]~=nil then
ab[entry.np.globalIndex]=nil
bl(s.kind)
end
if not first and s.by~=mine then
local c=U[i]
local l=c~=nil and c.links[s.n+1]or nil
if l~=nil then az(G.middle(l))end
end
end
end
end
end
function G.touch(m,bh,t)
if m==nil or m.pos==nil then return nil end
local bN=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or(1<<11))
local a6=OF.gamemodes.tag_kind~=nil and OF.gamemodes.tag_kind(m)=="attack"
local yaw=m.faceAngle.y or 0
local hx=m.pos.x+a3(yaw)*K.HIT_AHEAD
local hy=m.pos.y+K.HIT_UP
local hz=m.pos.z+a4(yaw)*K.HIT_AHEAD
for _,v in ipairs(bh)do
local c=U[v.localIndex]
if c~=nil then
for k=1,math.min(v.n,K.START)do
local x,y,z=G.middle(c.links[k])
local dx,dz=m.pos.x-x,m.pos.z-z
if bN and(m.vel.y or 0)<0 then
local bo=K.RADIUS+K.STOMP_SIDE
if dx*dx+dz*dz<bo*bo and m.pos.y>=y-K.RADIUS*0.2
and m.pos.y<=y+K.RADIUS+K.STOMP_OVER then
return"s",v.localIndex,k
end
end
if a6 then
local ex,ey,ez=hx-x,hy-y,hz-z
local bd=K.HIT_REACH+K.RADIUS
local vm=gMarioStates[v.localIndex]
local a_=true
if vm~=nil and vm.pos~=nil then
local bO,by,bP=hx-vm.pos.x,hy-(vm.pos.y+80),hz-vm.pos.z
a_=ex*ex+ey*ey+ez*ez<bO*bO+by*by+bP*bP
end
if a_ and ex*ex+ey*ey+ez*ez<bd*bd then
return"h",v.localIndex,k
end
end
end
end
end
return nil
end
local function aL(m)
if m.action==ACT_GROUND_POUND then set_mario_action(m,ACT_DOUBLE_JUMP,0)end
m.vel.y=K.BOUNCE
OF.gamemodes.round_sound_from(m.marioObj,SOUND_ACTION_BOUNCE_OFF_OBJECT or 0)
end
local drawn={}
local ag,ah={},{}
for i=0,(MAX_PLAYERS or 16)-1 do
ag[i],ah[i]={},{}
for k=1,K.START do
ag[i][k]="bbBal"..i.."_"..k
ah[i][k]="bbStr"..i.."_"..k
end
end
local a7={scale=K.BALLOON_SCALE,standInScale=2}
local ao={x=0,y=0,z=0}
local function ap(i)
for k=1,K.START do
OF.ball.balloon_hide(ag[i][k])
OF.gamemodes.hide_token(ah[i][k])
end
drawn[i]=nil
end
local function aP(name,x0,y0,z0,x1,y1,z1)
local model=aJ()
if model==nil then return end
local dx,dy,dz=x1-x0,y1-y0,z1-z0
local a8=math.sqrt(dx*dx+dz*dz)
local bx=math.sqrt(a8*a8+dy*dy)
if bx<1 then return end
ao.x,ao.y,ao.z=x0,y0,z0
local token=OF.gamemodes.show_token(name,model,ao)
if token==nil then return end
token.oFaceAngleYaw=math.floor(math.atan(dx,dz)/math.pi*0x8000)
token.oFaceAnglePitch=-math.floor(math.atan(dy,a8)/math.pi*0x8000)
OF.util.optional("obj_scale_xyz",nil,token,1,1,bx/K.STRING_LEN)
end
function G.draw_chain(i,n,bu)
local c=U[i]
if c==nil then return end
local bp=OF.ball.balloon_colour(i)
local bQ,py,bR=c.ax,c.ay,c.az
for k=1,K.START do
local l=c.links[k]
if k<=n and not bu then
OF.ball.balloon_draw(ag[i][k],l,bp,a7)
aP(ah[i][k],bQ,py,bR,l.x,l.y,l.z)
else
OF.ball.balloon_hide(ag[i][k])
OF.gamemodes.hide_token(ah[i][k])
end
bQ,py,bR=l.x,l.y,l.z
end
drawn[i]=true
end
local built,aq={},nil
local function P()
for _,o in ipairs(built)do
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
built,aq={},nil
end
G.clear_platforms=P
function G.platform_clear(x,top,z)
local ground=nil
for _,d in ipairs({{0,0},{1,1},{1,-1},{-1,1},{-1,-1}})do
local bS,bT=x+d[1]*K.HALF,z+d[2]*K.HALF
local under=OF.util.optional("find_floor_height",nil,bS,top+K.CLEAR_OVER,bT)
if type(under)=="number"and under>top-K.CLEAR_UNDER then return false,nil end
local over=OF.util.optional("find_ceil_height",nil,bS,top-K.CLEAR_UNDER,bT)
if type(over)=="number"and over<top+K.CLEAR_OVER then return false,nil end
if d[1]==0 then
ground=(type(under)=="number"and under>gLevelValues.floorLowerLimit)and under or nil
end
end
return true,ground
end
function G.platform_spots(f)
local out={}
local here=OF.gamemodes.here_place~=nil and OF.gamemodes.here_place(0)or nil
local starts=here~=nil and OF.gamemodes.surveyed_list(here,"sbStart",1)or nil
if starts~=nil and#starts>0 then return out end
local high=nil
for _,p in ipairs(K.PLATFORMS)do
local a=math.rad(p.a)
local y=f.y+p.top
if p.out==0 then
local clear,ground=G.platform_clear(f.x,y,f.z)
if clear and ground~=nil and ground>=f.y-K.REACH_DROP then
high={x=f.x,y=y,z=f.z,scale=p.scale,r=0}
end
else
local want=f.out or p.out
local most=math.max(want,(f.reach or want)-K.HALF)
local tries={want}
for k=1,40 do
local aR,a0=want+k*K.SLIDE_STEP,want-k*K.SLIDE_STEP
if aR<=most then tries[#tries+1]=aR end
if a0>=K.PLATFORM_LEAST*0.6 then tries[#tries+1]=a0 end
end
for _,r in ipairs(tries)do
local x,z=f.x+math.sin(a)*r,f.z+math.cos(a)*r
local clear,ground=G.platform_clear(x,y,z)
if clear and ground~=nil and ground>=f.y-K.REACH_DROP then
out[#out+1]={x=x,y=y,z=z,scale=p.scale,r=r}
break
end
end
end
end
if high~=nil then table.insert(out,1,high)end
return out
end
local J={text=nil,spots=nil}
K.VOID_UP,K.VOID_RINGS,K.VOID_ZONE_UNDER=2600,{{640,6,0},{1300,12,15}},320
function G.void_spots(f)
for bE=0,6 do
local base=f.y+K.VOID_UP+bE*400
local out,ok={},true
local top=base+K.HIGH_TOP
local clear=G.platform_clear(f.x,top,f.z)
if not clear then ok=false end
out[1]={x=f.x,y=top,z=f.z,scale=1.0,r=0}
for _,aG in ipairs(K.VOID_RINGS)do
for k=0,aG[2]-1 do
if not ok then break end
local a=math.rad(aG[3]+k*360/aG[2])
local x,z=f.x+math.sin(a)*aG[1],f.z+math.cos(a)*aG[1]
local c=G.platform_clear(x,base+K.LOW_TOP,z)
if not c then ok=false break end
out[#out+1]={x=x,y=base+K.LOW_TOP,z=z,scale=1.0,r=aG[1]}
end
end
if ok then return out,base end
end
return nil
end
function G.void_on(f)
return f~=nil and f.void==true and G.spots_for(f)~=nil and J.base~=nil
end
function G.void_zone(f)
return(J.base or f.y)+K.LOW_TOP-K.PLATE_THICK-K.VOID_ZONE_UNDER
end
function G.spots_for(f)
if J.text~=f.text or J.spots==nil then
J.text,J.base=f.text,nil
local spots,base
if f.void then spots,base=G.void_spots(f)end
if spots~=nil then
J.spots,J.base=spots,base
else
J.spots=G.platform_spots(f)
end
end
return J.spots
end
local function aB(f)
if aq==f.text then return end
P()
local bhv=OF.spawner~=nil and OF.spawner.STAGE or nil
if bhv==nil or E_MODEL_CHECKERBOARD_PLATFORM==nil then return end
for _,s in ipairs(G.spots_for(f))do
local o=OF.slots.spawn_non_sync(bhv,E_MODEL_CHECKERBOARD_PLATFORM,s.x,
s.y-26*s.scale,s.z,function(bU)bU.oBehParams=0 end)
if o~=nil then OF.util.optional("obj_scale",nil,o,s.scale)end
built[#built+1]=o
end
aq=f.text
end
OF.gamemodes.hook("balloonbrawl",HOOK_ON_LEVEL_INIT,function()built,aq={},nil end)
K.VOID_FALLS,K.VOID_GRACE=3,45
local aH=false
local function a1(f,pick)
local spots=G.spots_for(f)
if pick~=nil then return spots[pick]end
local best,bF=nil,nil
local first=#spots>1 and 2 or 1
for k=first,#spots do
local sp=spots[k]
local aV=0
for i=1,(MAX_PLAYERS or 16)-1 do
local o,bV=gMarioStates[i],gNetworkPlayers[i]
if o~=nil and bV~=nil and bV.connected and ad(i)and o.pos~=nil then
local dx,dz=o.pos.x-sp.x,o.pos.z-sp.z
if dx*dx+dz*dz<420*420 and math.abs(o.pos.y-sp.y)<400 then aV=aV+1 end
end
end
local score=aV*1000+math.random(0,99)
if bF==nil or score<bF then best,bF=sp,score end
end
return best
end
function G.void_land(m,f,pick)
local bw=a1(f,pick)
if bw==nil or m==nil then return false end
m.pos.x,m.pos.y,m.pos.z=bw.x,bw.y+6,bw.z
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then
set_mario_action(m,ACT_FREEFALL or m.action,0)
end
OF.gamemodes.put_back_body(m,false)
me.voidGrace=K.VOID_GRACE
me.voidIn=true
return true
end
function G.void_out()
local m=gMarioStates[0]
local f=G.field()
if m==nil or f==nil then return false end
local dx,dz=m.pos.x-f.x,m.pos.z-f.z
local bf=math.sqrt(dx*dx+dz*dz)
if bf<1 then dx,dz,bf=1,0,1 end
m.vel.x,m.vel.z,m.vel.y,m.forwardVel=dx/bf*22,dz/bf*22,18,0
aH=true
local bW=OF.ragdoll
local a9=false
if bW~=nil and OF.util.asks(bW,"start")then
a9=bW.start(m,true)==true
if a9 and bW.body~=nil then bW.body.corpse=true end
end
aH=false
return a9
end
function G.void_frame(m,f)
if me.voidGrace~=nil and me.voidGrace>0 then me.voidGrace=me.voidGrace-1 end
if not me.voidIn then
if#built>0 then
local bX=gNetworkPlayers[0]
local n=#G.spots_for(f)
G.void_land(m,f,2+((bX~=nil and bX.globalIndex or 0)%math.max(1,n-1)))
end
return
end
if me.n<=0 or me.voidGrace>0 or m.action==(OF.ragdoll~=nil and OF.ragdoll.ACTION or-1)then return end
if m.pos.y<G.void_zone(f)then
me.falls=(me.falls or 0)+1
if me.falls>=K.VOID_FALLS and G.lose(-1,"fall")then me.falls=0 end
if me.n>0 then G.void_land(m,f)end
if OF.util.asks(OF.gamemodes,"round_sound")then
OF.gamemodes.round_sound(SOUND_MARIO_WAAAOOOW or SOUND_ACTION_HIT_3)
end
end
end
local mode={
key="balloonbrawl",
name="Balloon Brawl",
blurb="three balloons on a string behind you - land on the others'",
how="Three balloons trail behind you on a string.\n"
.."Land on somebody else's balloon to pop it - and steal it.\n"
.."A punch, a kick or a dive through one pops it too.\n"
.."No balloons left and you are out.\n"
.."Last one floating wins; on the clock, the most balloons.",
aims={[K.ROLE]="Pop the others' balloons - keep your own."},
minPlayers=2,
maps=K.MAPS,
room={rules={interactions=PLAYER_INTERACTIONS_SOLID}},
resultsBy="survival",
saysOut=true,
lensRole=K.ROLE_OUT,
outWord="NO BALLOONS",
defaultLimit=180,
music=SEQ_LEVEL_SLIDE,
teams=false,
options={
{key="rule",name="An empty chain",
help="what losing your last balloon does",
choices={
{key="last",name="last one floating",
help="no balloons and you are out - the last chain wins"},
{key="points",name="points",
help="an empty chain refills after three seconds - most pops wins"},
}},
{key="void",name="Floor",
help="the arena, or platforms floating in the sky with nothing under them",
choices={
{key="arena",name="the arena",
help="the platforms with the ground still under them, as always"},
{key="void",name="the void",
help="platforms in the sky, ringed: a fall puts you back, every third costs a balloon"},
}},
},
}
G.mode=mode
function mode.ragdollOnKnock()return aH end
function mode.setup(players)
for _,entry in ipairs(players)do OF.gamemodes.set_role(entry.localIndex,K.ROLE)end
end
local function aW()
if not OF.util.asks(OF.arena,"find")then return nil end
local bG=gNetworkPlayers[0]
if bG==nil then return nil end
for _,key in ipairs(ay)do
local place=OF.arena.find(key)
if place~=nil and(K.IS_MAP[key]or G.venue_here(key))
and place.level==bG.currLevelNum and(place.area or 1)==(bG.currAreaIndex or 1)then
return key
end
end
return nil
end
function G.floor_reach(at)
local av=nil
for k=0,15 do
local a=k*math.pi/8
local aX=0
for d=K.SPOKE_STEP,K.SPOKE_REACH,K.SPOKE_STEP do
local y=OF.util.optional("find_floor_height",nil,at.x+math.sin(a)*d,at.y+300,
at.z+math.cos(a)*d)
if type(y)=="number"and y>=at.y-K.SPOKE_DROP then aX=d end
end
if av==nil or aX<av then av=aX end
end
return av or 0
end
function G.measure(key)
local here=OF.gamemodes.here_place(0)
if here==nil then return nil end
local at={x=here.x,y=here.y,z=here.z}
if type(OF.ring_venue_centre)=="function"then
local a2=OF.ring_venue_centre(at)
if a2~=nil then at=a2 end
end
local bg=G.floor_reach(at)
local out=math.max(K.PLATFORM_LEAST,math.min(K.PLATFORM_OUT,math.floor(bg*K.PLATFORM_SHARE)))
return{key=key,x=at.x,y=at.y,z=at.z,out=out,reach=bg}
end
local T=false
function mode.pin()
local key=aW()
T=key==nil
if key==nil then return end
local bY=gNetworkPlayers[0]
local f=G.measure(key)
if f==nil then
T=true
return
end
local rule=OF.gamemodes.option_now("rule")=="points"and"points"or"last"
local bH=OF.gamemodes.option_now("void")=="void"and" void"or""
OF.util.publish(K.AT_KEY,string.format("%s %.0f %.0f %.0f %.0f:%.0f %.0f %.0f %s%s",key,f.x,f.y,f.z,f.out,
f.reach or f.out,bY.currLevelNum,bY.currAreaIndex,rule,bH))
end
mode.leadPin={
keys={K.AT_KEY},
facts=function()return{noroom=T and 1 or nil}end,
take=function(f)T=f.noroom~=nil end,
}
local function aM()
me.n,me.by,me.serial,me.kind,me.guardT,me.emptyT=0,-1,0,"-",0,0
me.seq,me.claimT,me.pops,me.said,me.fellAt,me.dealt=0,-100,0,nil,nil,false
me.falls,me.voidIn,me.voidGrace=0,false,0
for k in pairs(N)do N[k]=nil end
for k in pairs(R)do R[k]=nil end
for k in pairs(ab)do ab[k]=nil end
for k in pairs(ak)do ak[k]=nil end
end
G.forget=aM
local function aw()
me.n,me.guardT,me.emptyT,me.dealt=K.START,K.GUARD,0,true
ai()
end
function mode.rejoin_fresh()
me.pops=0
end
function mode.on_start()
aM()
if ad(0)then
aw()
OF.util.publish_row(0,"ofScore",0)
end
end
local function aI()
if me.dealt then return false end
aw()
return true
end
G.deal_late=aI
function mode.rejoin_out()
local f=G.field()
return not(f~=nil and f.rule=="points")
end
function mode.late_join(aC)
local f=G.field()
if f~=nil and f.rule=="points"then
OF.gamemodes.set_role(aC,K.ROLE)
return K.ROLE
end
OF.gamemodes.set_role(aC,K.ROLE_OUT)
return K.ROLE_OUT
end
local O,aD={},{}
local function bi()
for k=#O,1,-1 do O[k]=nil end
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do
local i=entry.localIndex
if i~=0 then
local s=ae(i)
if s.n>0 and not s.guard and OF.groups.same_world(i)then
local v=aD[#O+1]or{}
aD[#O+1]=v
v.localIndex,v.n=i,s.n
O[#O+1]=v
end
end
end
return O
end
function mode.update()
local f=G.field()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or f==nil or not aF(f,0)then return end
local t=G.frames()
G.read_rows()
if not ad(0)then return end
aI()
local m=gMarioStates[0]
if me.guardT>0 then
me.guardT=me.guardT-1
if me.guardT==0 then ai()end
end
if me.n<=0 and me.emptyT>0 then
me.emptyT=me.emptyT-1
if me.emptyT==0 then aw()end
end
local ba=G.void_on(f)
if ba then G.void_frame(m,f)end
if not ba and m.pos.y<f.y-K.FALL then
if me.fellAt==nil then
me.fellAt=t
end
elseif not ba and me.fellAt~=nil and(m.floorHeight or-20000)>f.y-100 then
me.fellAt=nil
end
if t-me.claimT<K.CLAIM_GAP then return end
local kind,bq=G.touch(m,bi(),t)
if kind==nil then return end
local bI=gNetworkPlayers[bq]
if bI==nil then return end
me.claimT=t
me.seq=me.seq+1
ab[bI.globalIndex]=t
OF.util.publish_row(0,K.CLAIM,string.format("%.0f:%.0f:%.0f:%s",bI.globalIndex,1,me.seq%1000,kind))
if kind=="s"then aL(m)end
end
function mode.scenery()
local f=G.field()
if OF.gamemodes.state()==OF.gamemodes.OFF or f==nil or not aF(f,0)
or not OF.util.round_screen()then
P()
for i in pairs(drawn)do ap(i)end
return
end
aB(f)
local t=G.frames()
for i=0,(MAX_PLAYERS or 16)-1 do
local bZ=gNetworkPlayers[i]
local m=gMarioStates[i]
local live=bZ~=nil and bZ.connected and ad(i)and(i==0 or OF.groups.same_world(i))
and m~=nil and m.pos~=nil
if live then
G.step_chain(i,m,t)
local n,guard=me.n,me.guardT>0
if i~=0 then
local s=ae(i)
n,guard=s.n,s.guard
end
G.draw_chain(i,n,guard and(t%6)<3)
elseif drawn[i]then
ap(i)
end
end
end
local function aN()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do
if OF.gamemodes.in_contention(entry.localIndex)then list[#list+1]=entry end
end
return list
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if T then
OF.gamemodes.abandon("Balloon Brawl is played in its arenas - pick one on its map list.")
return
end
local f=G.field()
if f==nil or f.rule=="points"then return end
local left=aN()
if#left==1 and#OF.gamemodes.still_here()>1 and left[1].np~=nil then
OF.gamemodes.finish("@ won - the only balloons left.",left[1].np.name,left[1].np.name)
elseif#left==0 then
OF.gamemodes.finish("Every balloon popped at once.")
end
end
function mode.still_winnable()
return#OF.gamemodes.with_role(K.ROLE)>=1
end
function mode.terms()
local f=G.field()
if f~=nil and f.rule=="points"then return OF.lang.t("pop balloons - most pops wins")end
return OF.lang.t("keep a balloon - last one floating wins")
end
function mode.on_timeout()
local f=G.field()
local points=f~=nil and f.rule=="points"
local list=points and OF.gamemodes.with_role(K.ROLE)or aN()
local best,names=OF.gamemodes.best_of(list,function(entry)
local br=G.pops_of(entry.localIndex)
if points then return br end
return ae(entry.localIndex).n*100+br
end)
if best==nil or best<=0 then
OF.gamemodes.finish("Nobody popped a balloon.")
elseif#names>1 then
OF.gamemodes.finish("Time - a draw.")
elseif points then
OF.gamemodes.finish("@ won with @ pops.",names[1],names[1],best)
else
OF.gamemodes.finish("@ won - the most balloons at the clock.",names[1],names[1])
end
end
function mode.standing(aE)
if OF.gamemodes.role(aE)==K.ROLE_OUT then return"OUT"end
if not OF.util.can_play(aE)then return"AWAY"end
return nil
end
local aj,ax=nil,-100
function mode.board()
local now=G.frames()
if aj~=nil and now-ax<10 and now>=ax then return aj end
ax=now
local rows={}
for _,role in ipairs({K.ROLE,K.ROLE_OUT})do
for _,entry in ipairs(OF.gamemodes.with_role(role))do
local i=entry.localIndex
local n=role==K.ROLE and(i==0 and me.n or ae(i).n)or 0
local bs=G.pops_of(i)
rows[#rows+1]={localIndex=i,name=entry.np.name,balloons=n,
right=OF.lang.fill("@ up, @ popped",tostring(n),tostring(bs)),value=n*100+bs}
end
end
table.sort(rows,function(a,b)
if a.value~=b.value then return a.value>b.value end
return a.localIndex<b.localIndex
end)
aj=rows
return rows
end
function mode.kit_icons()
local items={}
for k=1,K.START do items[#items+1]={icon="balloon",tone="bad",empty=k>me.n}end
return items
end
function G.legend_lines()
return{
OF.lang.t("Land on a balloon - pop it and steal it"),
OF.lang.t("B or a kick through a balloon - pop it"),
}
end
mode.controls_lines=G.legend_lines
function mode.hud()
local f=G.field()
if f==nil then return end
if not aF(f,0)then
OF.gamemodes.away_banner("The brawl is somewhere else")
return
end
if OF.gamemodes.role(0)==K.ROLE_OUT then
OF.gamemodes.out_banner()
elseif OF.util.asks(OF.hud,"state_line")then
if me.n<=0 and me.emptyT>0 then
OF.hud.state_line("refill",OF.lang.fill("New balloons in @",tostring(math.ceil(me.emptyT/30))),
{prio=60,tone="warn"})
elseif me.guardT>0 then
OF.hud.state_line("safe",OF.lang.t("Safe"),{prio=60,tone="good"})
elseif G.void_on(f)and(me.falls or 0)>0 then
OF.hud.state_line("falls",OF.lang.fill("Falls to the next balloon: @",tostring(K.VOID_FALLS-(me.falls or 0))),
{prio=55,tone="warn"})
end
OF.hud.state_line("kit",nil,{prio=50,icons=mode.kit_icons()})
OF.util.legend(G.legend_lines())
end
local rows=mode.board()
if#rows>0 then
if OF.util.asks(OF.gamemodes,"board_cap")then
rows=OF.gamemodes.board_cap(rows,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(djui_hud_get_screen_width()*0.03,djui_hud_get_screen_height()*0.24,
OF.lang.t("Balloons"),rows,{column=130})
end
end
function mode.cleanup()
P()
for i in pairs(drawn)do ap(i)end
for i in pairs(U)do U[i]=nil end
aM()
aj,ax=nil,-100
OF.util.publish_row(0,K.ROW,nil)
OF.util.publish_row(0,K.CLAIM,nil)
if OF.util.is_host()then OF.util.publish(K.AT_KEY,nil)end
T=false
return true
end
mode.roundKeys={K.AT_KEY}
function mode.may_bank(aY)
local f=G.field()
if f==nil or f.rule=="points"then return true end
return ae(aY).n>=K.START
end
mode.contract={
syncKeys={"ofM_BbField"},
leaves=function(_,_)end,
endStats={},
controls={
{button="A",text="jump - land on a balloon to pop it"},
{button="B",text="punch or kick a balloon"},
{button="Stick",text="run"},
},
rules="Pop the others' balloons and steal them; no balloons left and you are out. The last one floating wins.",
}
OF.gamemodes.register(mode)
