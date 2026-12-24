OF=OF or{}
OF.forgephys=OF.forgephys or{}
local G=OF.forgephys
local floor,bf,ae,aq,a9=math.floor,math.sqrt,math.sin,math.cos,math.atan
local pi=math.pi
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,a,b=pcall(fn,...)if not ok then return nil end
return a,b
end
G.CAGE=200.0
G.MODELS={bstand="of_fm_bstand_geo",cage="of_fm_cage_geo"}G.COLS={cage="of_fm_cage_col"}G.STRING_GEO="of_bb_string_geo"
local aJ={}
function G.model(key)
local id=aJ[key]if id~=nil then return id or nil end
local name=G.MODELS[key]or key
local got=at_load("smlua_model_util_get_id",name)if type(got)~="number"or(E_MODEL_ERROR_MODEL~=nil and got==E_MODEL_ERROR_MODEL)then got=false end
aJ[key]=got
return got or nil
end
local aR={}
function G.col(key)
local c=aR[key]if c~=nil then return c or nil end
c=at_load("smlua_collision_util_get",G.COLS[key])or false
aR[key]=c
return c or nil
end
G.frame=0
G.stats={taken=0,tiedSelf=0,tiedThing=0,tiedPlayer=0,popped=0,lifted=0,spawned=0,rested=0,crowded=0,pools=0,ranges=0}
local aa=OF.bind("get_network_area_timer")
local function ad()return aa()or G.frame
end
local function bW(o)return o~=nil and OF.util.alive(o)and o.activeFlags~=0 end
local function ag(o)if o~=nil and OF.util.owns(o)then obj_mark_for_deletion(o)end end
local function bg(dx,dz)return floor(a9(dx,dz)*0x8000/pi)end
local function bh(a)return(tonumber(a)or 0)*pi/0x8000 end
local function bd(m,b)return m.controller~=nil and OF.util.has_flag(m.controller.buttonPressed or 0,b)end
local function ah()return GRAPH_RENDER_INVISIBLE or 0x10 end
local function bt(o,on)
local aC=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if aC==nil then return end
local has=OF.util.has_flag(aC.flags or 0,ah())if on and not has then aC.flags=(aC.flags or 0)+ah()end
if not on and has then aC.flags=aC.flags-ah()end
end
local function a_(o)o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)o.oDrawingDistance=20000
o.oIntangibleTimer=-1
end
G.PART=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 8,false,a_,function(o)end,"of fx part")
local function aj(model,x,y,z)if model==nil or G.PART==nil then return nil end
local o=at_load("spawn_non_sync_object",G.PART,model,x or 0,y or 0,z or 0,nil)if o~=nil and OF.util.own~=nil then OF.util.own(o,G.PART)end
return o
end
local function put(o,x,y,z,bu,yaw,bH,sx,sy,sz)if o==nil then return end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=floor(bu or 0),floor(yaw or 0),floor(bH or 0)
local g=o.header.gfx
g.pos.x,g.pos.y,g.pos.z=x,y,z
g.angle.x,g.angle.y,g.angle.z=o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll
g.scale.x,g.scale.y,g.scale.z=sx or 1,sy or sx or 1,sz or sx or 1
end
local function av(o)o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)o.oInteractType=0
o.oIntangibleTimer=-1
o.oDrawingDistance=20000
o.oCollisionDistance=600
end
local function aF(id)id=floor(tonumber(id)or 0)if id<=0 then return nil end
local o=OF.util.optional("sync_object_get_object",nil,id)if o~=nil and o.activeFlags~=0 then return o end
return nil
end
local function aw(i)
local bN=gNetworkPlayers[i]return bN~=nil and bN.globalIndex or i
end
local function bs(gi)for i=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[i]if np~=nil and np.connected and np.globalIndex==gi then return i end
end
return nil
end
G.ROW="ofFxBln"G.MOST_SELF=4
G.MOST_THINGS=4
G.LIFT=2.0
G.CEILING=2000
G.THING_LIFE=2700
G.TIE_REACH=200
G.COLOURS={"red","white","blue","green","yellow","orange","purple","pink","cyan","brown"}
function G.lift_of(n)n=math.max(0,math.min(G.MOST_SELF,floor(tonumber(n)or 0)))return n*G.LIFT
end
function G.row_parse(text)
local out={hand=nil,self={},things={}}if type(text)~="string"or text==""then return out end
for field in text:gmatch("[^;]+")do
local k,rest=field:sub(1,1),field:sub(2)if k=="h"then
out.hand=tonumber(rest)elseif k=="s"then
for c in rest:gmatch("%d")do
if#out.self<G.MOST_SELF then out.self[#out.self+1]=tonumber(c)end
end
elseif k=="o"then
local id,bX,t0,y0=rest:match("^(%d+):(%d+):(%-?%d+):(%-?%d+)$")if id~=nil and#out.things<G.MOST_THINGS then
local ak={}for c in bX:gmatch("%d")do
if#ak<G.MOST_SELF then ak[#ak+1]=tonumber(c)end
end
out.things[#out.things+1]={id=tonumber(id),colours=ak,t0=tonumber(t0),y0=tonumber(y0)}end
end
end
return out
end
function G.row_text(st)
local parts={}if st.hand~=nil then parts[#parts+1]="h"..floor(st.hand)end
if#st.self>0 then parts[#parts+1]="s"..table.concat(st.self)end
for _,t in ipairs(st.things)do
parts[#parts+1]="o"..floor(t.id)..":"..table.concat(t.colours)..":"..floor(t.t0)..":"..floor(t.y0)end
return table.concat(parts,";")end
local aK={}
local function aL(i)
local s=gPlayerSyncTable~=nil and gPlayerSyncTable[i]or nil
local text=s~=nil and s[G.ROW]or""if type(text)~="string"then text=""end
local c=aK[i]if c==nil or c.text~=text then
c={text=text,st=G.row_parse(text)}aK[i]=c
end
return c.st
end
G.row_of=aL
G.mine={hand=nil,self={},things={}}
local function N()
local text=G.row_text(G.mine)
local s=gPlayerSyncTable~=nil and gPlayerSyncTable[0]or nil
if s==nil or s[G.ROW]==text then return end
if OF.util.asks(OF.util,"publish_row")then OF.util.publish_row(0,G.ROW,text)else s[G.ROW]=text end
end
G.publish=N
function G.thing_rise(n,dt)dt=math.max(0,dt)if n<=1 then return 30+ae(dt*0.05)*8*math.min(1,dt/40)end
local speed=n==2 and 1.2 or n==3 and 3.0 or 4.5
local top=n==2 and 400 or G.CEILING
local h=math.min(top,dt*speed)if h>=top then h=top+ae(dt*0.04)*20 end
return h
end
local aD=nil
local function bI()if aD~=nil then return aD end
aD={}for _,n in ipairs({"id_bhvPushableMetalBox","id_bhvBreakableBox","id_bhvBreakableBoxSmall","id_bhvJumpingBox","id_bhvGoomba","id_bhvKoopa","id_bhvBobomb","id_bhvChuckya","id_bhvSmallBully","id_bhvSpiny","id_bhvScuttlebug","id_bhvSkeeter","id_bhvHeaveHo","id_bhvMrBlizzard","id_bhvSnufit"})do
if type(_G[n])=="number"then aD[#aD+1]=_G[n]end
end
return aD
end
local function ax(m)
local a=bh(m.faceAngle.y)
local bE,fz=m.pos.x+ae(a)*90,m.pos.z+aq(a)*90
local best,bw,kind=nil,G.TIE_REACH*G.TIE_REACH,nil
for i=1,(MAX_PLAYERS or 16)-1 do
local o=gMarioStates[i]
local bO=gNetworkPlayers[i]if o~=nil and bO~=nil and bO.connected and o.marioObj~=nil then
local d=(o.pos.x-bE)^2+(o.pos.z-fz)^2
if d<bw and math.abs(o.pos.y-m.pos.y)<200 then best,bw,kind=i,d,"player"end
end
end
local bx=m.marioObj
for _,bhv in ipairs(bI())do
local o=OF.util.optional("obj_get_nearest_object_with_behavior_id",nil,bx,bhv)if o~=nil and o.activeFlags~=0 and(tonumber(o.oSyncID)or 0)>0 then
local d=(o.oPosX-bE)^2+(o.oPosZ-fz)^2
if d<bw and math.abs(o.oPosY-m.pos.y)<260 then best,bw,kind=o,d,"thing"end
end
end
return best,kind
end
G.tie_target=ax
G.PACKET_TIE,G.PACKET_POP="fxbtie","fxbpop"
local function bi(data)if OF.util.asks(OF.spawner,"mover_stamp_room")then data=OF.spawner.mover_stamp_room(data)end
OF.util.send_all(data)end
function G.tie(m,target,kind)
local me=G.mine
if me.hand==nil then return false end
local c=me.hand
if kind=="player"then
bi({ofp=G.PACKET_TIE,to=aw(target),c=c})G.stats.tiedPlayer=G.stats.tiedPlayer+1
elseif kind=="thing"then
local id=floor(tonumber(target.oSyncID)or 0)
local found=nil
for _,t in ipairs(me.things)do if t.id==id then found=t end end
if found==nil then
if#me.things>=G.MOST_THINGS then table.remove(me.things,1)end
found={id=id,colours={},t0=ad(),y0=floor(target.oPosY)}me.things[#me.things+1]=found
end
if#found.colours>=G.MOST_SELF then return false end
found.colours[#found.colours+1]=c
if#found.colours>1 then
found.t0,found.y0=ad(),floor(target.oPosY)end
G.stats.tiedThing=G.stats.tiedThing+1
else
if#me.self>=G.MOST_SELF then return false end
me.self[#me.self+1]=c
if#me.self==1 then G.tieY=m.pos.y end
G.stats.tiedSelf=G.stats.tiedSelf+1
end
me.hand=nil
N()return true
end
function G.pop_self(m,k)
local me=G.mine
if#me.self==0 then return false end
table.remove(me.self,k or#me.self)G.stats.popped=G.stats.popped+1
OF.util.optional("play_sound",nil,SOUND_GENERAL_BALLOON_POP or SOUND_OBJ_DEFAULT_DEATH,m.marioObj.header.gfx.cameraToObject)N()return true
end
local function a0(data)if type(data)~="table"then return false end
if OF.util.asks(OF.spawner,"mover_in_my_room")and not OF.spawner.mover_in_my_room(data)then return false end
if floor(tonumber(data.to)or-1)~=aw(0)then return false end
G.stats.heard=(G.stats.heard or 0)+1
local me=G.mine
if#me.self>=G.MOST_SELF then return true end
me.self[#me.self+1]=floor(tonumber(data.c)or 1)%10
if#me.self==1 and gMarioStates[0]~=nil then G.tieY=gMarioStates[0].pos.y end
N()return true
end
local function aG(data)if type(data)~="table"then return false end
if floor(tonumber(data.to)or-1)~=aw(0)then return false end
local me=G.mine
local id=floor(tonumber(data.id)or 0)if id==0 then
if#me.self>0 then G.pop_self(gMarioStates[0])end
else
for i,t in ipairs(me.things)do
if t.id==id and#t.colours>0 then
table.remove(t.colours)if#t.colours==0 then table.remove(me.things,i)end
G.stats.popped=G.stats.popped+1
N()break
end
end
end
return true
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_TIE,{fields={to="gi",c="int",l="int?",a="int?"}},a0)
OF.packet_kind(G.PACKET_POP,{fields={to="gi",id="int",l="int?",a="int?"}},aG)end
local function aS(m)
local me=G.mine
local n=#me.self
if n==0 then return end
local bj=tonumber(m.hurtCounter)or 0
if bj>0 and(G.hurtSeen or 0)==0 then G.pop_self(m)end
G.hurtSeen=bj
if m.health~=nil and m.health<0x100 then
me.self={}N()return
end
n=#me.self
if n==0 then return end
local bP=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
local bJ=G.lift_of(n)if not bP then
local a4=OF.util.has_flag(m.action or 0,ACT_FLAG_STATIONARY or 0x200)or OF.util.has_flag(m.action or 0,ACT_FLAG_MOVING or 0x400)if n>=3 and a4 then
m.vel.y=8
set_mario_action(m,ACT_FREEFALL,0)G.tieY=G.tieY or m.pos.y
end
return
end
local vy=(m.vel.y or 0)+bJ
if n>=2 then vy=vy*0.94 end
vy=math.max(-22+n*4,math.min(vy,12))if G.tieY~=nil and m.pos.y>G.tieY+G.CEILING then vy=math.min(vy,2)-0.8 end
m.vel.y=vy
m.peakHeight=m.pos.y
G.stats.lifted=G.stats.lifted+1
end
local T={}G.lifted=T
local function aM()
local now=ad()for k in pairs(T)do T[k]=nil end
for i=0,(MAX_PLAYERS or 16)-1 do
local bQ=gNetworkPlayers[i]if bQ~=nil and bQ.connected then
local bY=i==0 and G.mine or aL(i)for _,t in ipairs(bY.things)do
local o=aF(t.id)if o~=nil and#t.colours>0 then
local y=t.y0+G.thing_rise(#t.colours,now-t.t0)o.oPosY=y
o.oVelY=0
if o.header~=nil then o.header.gfx.pos.y=y end
T[#T+1]={o=o,t=t,owner=i}end
end
end
end
local me=G.mine
local changed=false
for i=#me.things,1,-1 do
local t=me.things[i]if now-t.t0>G.THING_LIFE or aF(t.id)==nil and G.frame>60 then
table.remove(me.things,i)changed=true
end
end
if changed then N()end
end
local O={}
local P=nil
local function aN()if P==nil then
P=false
if OF.util.optional("mod_file_exists",false,"actors/"..G.STRING_GEO..".bin")then
local id=OF.util.optional("smlua_model_util_get_id",nil,G.STRING_GEO)if type(id)=="number"then P=id end
end
end
return P or nil
end
local function aH(c)
local B=OF.ball
if B~=nil and type(B.balloon_model)=="function"then
return B.balloon_model(G.COLOURS[(c or 0)%10+1])end
return nil
end
local function R(key,al,bz,bA,bB,bR,bk)
local b=O[key]if b==nil then
b={links={}}O[key]=b
end
b.seen=G.frame
local n=#al
for k=1,math.max(n,#b.links)do
local l=b.links[k]if k>n then
if l~=nil then
ag(l.o)ag(l.s)b.links[k]=nil
end
else
local bl=(k-(n+1)/2)*34
local bK=ae(G.frame*0.07+k*1.7+bk)*10
local rx,ry,rz=bz+bl+bK,bA+bR+(k%2)*16,bB+aq(G.frame*0.05+k+bk)*10
if l==nil or l.c~=al[k]or not OF.util.owns(l.o)then
if l~=nil then
ag(l.o)ag(l.s)end
local model=aH(al[k])l={x=rx,y=ry,z=rz,vx=0,vy=0,vz=0,c=al[k],o=aj(model,rx,ry,rz),s=aj(aN(),bz,bA,bB)}b.links[k]=l
end
l.vx=(l.vx+(rx-l.x)*0.08)*0.86
l.vy=(l.vy+(ry-l.y)*0.08)*0.86
l.vz=(l.vz+(rz-l.z)*0.08)*0.86
l.x,l.y,l.z=l.x+l.vx,l.y+l.vy,l.z+l.vz
put(l.o,l.x,l.y+40,l.z,0,(G.frame*0x60+k*0x3000)%0x10000,0)if l.s~=nil then
local dx,dy,dz=l.x-bz,l.y-bA,l.z-bB
local h=bf(dx*dx+dz*dz)
local d=bf(dx*dx+dy*dy+dz*dz)put(l.s,bz,bA,bB,-floor(a9(dy,h)*0x8000/pi),bg(dx,dz),0,1,1,d/100)end
end
end
end
local function ay(key)
local b=O[key]if b==nil then return end
for _,l in pairs(b.links)do
ag(l.o)ag(l.s)end
O[key]=nil
end
local function aI()for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local bS=gNetworkPlayers[i]if m~=nil and bS~=nil and bS.connected and m.marioObj~=nil then
local bC=i==0 and G.mine or aL(i)
local a=bh(m.faceAngle.y)if#bC.self>0 then
R("p"..i,bC.self,m.pos.x-ae(a)*18,m.pos.y+70,m.pos.z-aq(a)*18,150,i)end
if bC.hand~=nil then
local hx,hz=m.pos.x+ae(a-pi/2)*30+ae(a)*20,m.pos.z+aq(a-pi/2)*30+aq(a)*20
R("h"..i,{bC.hand},hx,m.pos.y+90,hz,110,i+3)end
end
end
for k,l in ipairs(T)do
local o=l.o
R("o"..l.t.id,l.t.colours,o.oPosX,o.oPosY+60,o.oPosZ,140,k)end
for key,b in pairs(O)do
if b.seen~=G.frame then ay(key)end
end
end
local function aT(m)if G.frame-(G.popAt or-99)<10 then return end
local a1=OF.util.has_flag(m.action or 0,ACT_FLAG_ATTACKING or 0x800000)
local aE=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)and(m.vel.y or 0)<0
if not a1 and not aE then return end
for key,b in pairs(O)do
local owner,id=nil,0
local kk,rest=key:sub(1,1),key:sub(2)if kk=="p"and tonumber(rest)~=0 then owner=tonumber(rest)end
if kk=="o"then
id=tonumber(rest)or 0
for _,l in ipairs(T)do if l.t.id==id then owner=l.owner end end
end
if owner~=nil then
for _,l in pairs(b.links)do
local dx,dy,dz=l.x-m.pos.x,l.y+40-(m.pos.y+(aE and 0 or 80)),l.z-m.pos.z
if dx*dx+dz*dz<55*55 and math.abs(dy)<60 then
G.popAt=G.frame
if owner==0 then
aG({to=aw(0),id=id})else
bi({ofp=G.PACKET_POP,to=aw(owner),id=id})end
if aE then m.vel.y=36 end
G.stats.popped=G.stats.popped+1
return
end
end
end
end
end
local stands=setmetatable({},{__mode="k"})
local function aQ(o)
local model=G.model("bstand")
local r=stands[o]if r==nil then
r={}stands[o]=r
if model~=nil then obj_set_model_extended(o,model)end
end
local first=floor(tonumber(o.oBehParams2ndByte)or 0)%10
local cs={}for k=0,4 do cs[#cs+1]=(first+k*2)%10 end
R("st"..floor(tonumber(o.oSyncID)or 0),cs,o.oPosX,o.oPosY+124,o.oPosZ,110,floor(tonumber(o.oSyncID)or 0)%7)end
function G.stand_door(m)if G.mine.hand~=nil or#G.mine.self>=G.MOST_SELF then return nil end
local bhv=G.BHV.stand
if bhv==nil then return nil end
local o=OF.util.optional("obj_get_nearest_object_with_behavior_id",nil,m.marioObj,bhv)if o==nil then return nil end
local d=(o.oPosX-m.pos.x)^2+(o.oPosZ-m.pos.z)^2
if d>190*190 or math.abs(o.oPosY-m.pos.y)>160 then return nil end
return{o=o,x=o.oPosX,y=o.oPosY,z=o.oPosZ}end
function G.stand_take(m,a5)if a5==nil or a5.o==nil then return false end
local first=floor(tonumber(a5.o.oBehParams2ndByte)or 0)%10
G.mine.hand=(first+(G.stats.taken%5)*2)%10
G.stats.taken=G.stats.taken+1
N()return false
end
local function aU(m)
local me=G.mine
local bF=OF.rides
if me.hand~=nil then
if bd(m,B_BUTTON)then
local target,kind=ax(m)if target~=nil then
G.tie(m,target,kind)if OF.util.asks(OF.input,"take")then OF.input.take(m,B_BUTTON)end
end
elseif bF~=nil and bF.y_now(m)then
G.tie(m,nil,"self")bF.y_take(m)end
elseif#me.self>0 and bF~=nil and bF.y_now(m)and bF.of(m)==nil then
local r=bF.nearest(m)if r==nil then
G.pop_self(m)bF.y_take(m)end
end
end
G.CAGE_KINDS={"goomba","bobomb","koopa","boo","spiny","chuckya","scuttlebug","flyguy","bully","skeeter","snufit","swoop","pokey","blizzard","amp"}G.CAGE_NAMES={"Goombas","Bob-ombs","Koopas","Boos","Spinies","Chuckyas","Scuttlebugs","Fly Guys","Bullies","Skeeters","Snufits","Swoops","Pokeys","Mr. Blizzards","Amps"}G.CAGE_MOST=64
do
local steps={{0,"as it was put down"}}for i,name in ipairs(G.CAGE_NAMES)do steps[#steps+1]={i,name}end
G.CAGE_PROPS={{id="k",name="Enemy",def=0,help="what it brings out",steps=steps},{id="m",name="Most alive",def=4,help="its own enemies alive at once",steps={{1,"1"},{2,"2"},{3,"3"},{4,"4"},{5,"5"},{6,"6"},{8,"8"}}},{id="d",name="Every",def=10,help="the time between two spawns (a quarter either way at random)",steps={{5,"5 s"},{10,"10 s"},{15,"15 s"},{20,"20 s"},{30,"30 s"},{45,"45 s"},{60,"60 s"}}},{id="w",name="Wakes within",def=16,help="it sleeps until a player is this near",steps={{8,"8 blocks"},{12,"12 blocks"},{16,"16 blocks"},{24,"24 blocks"},{32,"32 blocks"}}},{id="r",name="Spawn radius",def=2,help="how far from the cage they appear",steps={{1,"1 block"},{2,"2 blocks"},{3,"3 blocks"},{4,"4 blocks"}}},{id="n",name="Wave",def=1,help="how many come out at once",steps={{1,"1"},{2,"2"},{3,"3"},{4,"4"}}},{id="c",name="Crowd limit",def=12,help="it rests while this many enemies of any kind are within its wake range",steps={{0,"none"},{4,"4"},{8,"8"},{12,"12"},{16,"16"},{24,"24"}}},{id="on",name="Runs",def=0,help="always, or only while the level's ON/OFF switch is ON or OFF",steps={{0,"always"},{1,"while ON"},{2,"while OFF"}}},}end
local U=setmetatable({},{__mode="k"})G.cageRecs=U
function G.cage_is_mine(o)
local bL=OF.groups
if bL~=nil and type(bL.mine)=="function"and(bL.mine()~=bL.FREE
or(type(bL.round_here)=="function"and bL.round_here()))then return false end
if bL==nil and OF.gamemodes~=nil and type(OF.gamemodes.is_running)=="function"and OF.gamemodes.is_running()then
return false
end
local S=OF.slots
if S~=nil and type(S.area_authority)=="function"then return S.area_authority()==0 end
return OF.util.is_host()end
function G.cage_init(o)if o==nil then return false end
local model=G.model("cage")if model==nil then return false end
av(o)obj_set_model_extended(o,model)o.oCollisionDistance=600
return true
end
G.CAGE_PET={goomba="goomba",bobomb="bobomb",koopa="shelledkoopa",boo="boo",spiny="spiny",chuckya="chuckya"}
function G.cage_figure(key,row)
local bT=OF.pets
local entry=bT~=nil and bT.BY_KEY~=nil and bT.BY_KEY[G.CAGE_PET[key]or key]or nil
if entry~=nil and type(bT.model_of)=="function"then
local id=bT.model_of(entry)if id~=nil then return id end
end
return row~=nil and row.model or nil
end
local function a2(o,p)
local k=p~=nil and p.k or 0
if k~=nil and k>0 and G.CAGE_KINDS[k]~=nil then return G.CAGE_KINDS[k]end
local bD=OF.spawner~=nil and OF.spawner.SPAWNER_KINDS or{}
local kind=bD[floor(tonumber(o.oBehParams2ndByte)or 0)]return kind~=nil and kind.key or"goomba"end
local function aV(bG)
local az={}for _,k in ipairs(bG.kids or{})do
local ko=k.o
if ko.activeFlags~=0 and ko.oSyncID==k.id
and(k.bhv==nil or OF.util.optional("obj_has_behavior_id",1,ko,k.bhv)~=0)then
az[#az+1]=k
end
end
bG.kids=az
return az
end
local function aW()
local n=0
for _,bU in pairs(U)do n=n+#(bU.kids or{})end
return n
end
local function ai(x,y,z,aX)
local n=0
local o=OF.util.optional("obj_get_first",nil,OBJ_LIST_GENACTOR or 3)
local guard=0
while o~=nil and guard<400 do
guard=guard+1
if o.activeFlags~=0 and(o.oInteractType or 0)~=0 then
local d=(o.oPosX-x)^2+(o.oPosZ-z)^2
if d<aX*aX and math.abs(o.oPosY-y)<aX then n=n+1 end
end
o=OF.util.optional("obj_get_next",nil,o)end
return n
end
G.enemies_near=ai
local X={}
local function am(x,y,z)
local model=E_MODEL_RED_FLAME
if model==nil then return end
for k=1,6 do
local a=k/6*2*pi
local f=aj(model,x+aq(a)*40,y+20,z+ae(a)*40)if f~=nil then X[#X+1]={o=f,life=0,a=a,x=x,y=y,z=z}end
end
end
local function aO()for i=#X,1,-1 do
local f=X[i]f.life=f.life+1
if f.life>24 or not OF.util.owns(f.o)then
ag(f.o)table.remove(X,i)else
local r=40+f.life*2.5
put(f.o,f.x+aq(f.a)*r,f.y+20+f.life*4,f.z+ae(f.a)*r,0,0,0,2.2*(1-f.life/26))end
end
end
function G.cage_step(o)if o==nil then return"none"end
local J=U[o]if J==nil then
J={kids={},t=0,due=nil}U[o]=J
end
local b4=OF.forgeprops
if b4~=nil then b4.watch(o,J,G.CAGE_PROPS)end
local p=J.props or{}
local col=G.col("cage")if col~=nil then
o.collisionData=col
OF.util.optional("load_object_collision_model",nil)end
local key=a2(o,p)
local row=OF.spawner~=nil and OF.util.asks(OF.spawner,"find")and OF.spawner.find(key)or nil
local a3=G.cage_figure(key,row)if a3~=nil then
if not OF.util.owns(J.inside)or J.insideKey~=key then
ag(J.inside)J.inside=aj(a3,o.oPosX,o.oPosY+40,o.oPosZ)J.insideKey=key
end
put(J.inside,o.oPosX,o.oPosY+36,o.oPosZ,0,(G.frame*0x180)%0x10000,0,0.35)end
if not G.cage_is_mine(o)then return"asleep"end
J.t=J.t+1
if J.t%30~=0 then return"wait"end
local on=p.on or 0
if on~=0 and OF.forgeix~=nil and OF.util.asks(OF.forgeix,"onoff")then
local bn=OF.forgeix.onoff(1)if(on==1 and not bn)or(on==2 and bn)then return"off"end
end
local a6=(p.w or 16)*200
local ba=false
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]if m~=nil and m.marioObj~=nil and is_player_active(m)~=0 then
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
if dx*dx+dz*dz<a6*a6 then ba=true break end
end
end
if not ba then
J.due=nil
return"asleep"end
local every=(p.d or 10)*30
if J.due==nil then
local bo=math.random()*0.5+0.75
J.due=J.t+floor(every*bo)end
if J.t<J.due then return"wait"end
J.due=nil
local ab=aV(J)if#ab>=(p.m or 4)then return"full"end
if aW()>=G.CAGE_MOST then return"full"end
if(p.c or 12)>0 and ai(o.oPosX,o.oPosY,o.oPosZ,a6)>=(p.c or 12)then
G.stats.crowded=G.stats.crowded+1
return"crowded"end
local bp=(p.r or 2)*200
local made=0
for w=1,(p.n or 1)do
if#ab>=(p.m or 4)then break end
local a=(#ab+w+(get_global_timer~=nil and get_global_timer()or 0))*2.4
local x,z=o.oPosX+aq(a)*bp,o.oPosZ+ae(a)*bp
local fy=OF.util.optional("find_floor_height",nil,x,o.oPosY+300,z)if type(fy)=="number"and fy>o.oPosY-600 then
local bq,entry=OF.spawner.spawn_at(key,x,fy+20,z,o.oFaceAngleYaw)if bq~=nil then
ab[#ab+1]={o=bq,id=bq.oSyncID,bhv=entry~=nil and entry.bhv or nil}made=made+1
am(x,fy,z)end
end
end
J.kids=ab
if made==0 then return"full"end
G.stats.spawned=G.stats.spawned+made
am(o.oPosX,o.oPosY+160,o.oPosZ)return"spawned"end
function G.channel_strength(bZ)
local L=OF.logic
local C=L~=nil and L.circuit or nil
if C==nil or type(C.here)~="function"then return 0 end
local r=C.here()
local best=0
for a,kind in pairs(r.kinds or{})do
local k=C.KINDS[kind]if k~=nil and k.id=="sender"and floor(tonumber((r.set or{})[a])or 1)==bZ then
best=math.max(best,floor(tonumber((r.values or{})[a])or 0))end
end
return best
end
local aA=setmetatable({},{__mode="k"})
function G.pool_share(o,bM)
local b_=bM-2
local want=0.25+0.75*math.min(15,G.channel_strength(b_))/15
local aB=aA[o]if aB==nil then aB=want end
aB=aB+(want-aB)*0.025
if math.abs(want-aB)<0.002 then aB=want end
aA[o]=aB
G.stats.pools=G.stats.pools+1
return aB
end
local function ao(x,y,z,r,cr,cg,cb,a)
OF.util.world_ring({x=x,y=y,z=z},r,32,2,cr,cg,cb,a or 150)end
local function line(x1,y1,z1,x2,y2,z2,b0,b1,b2,a)
OF.util.world_line({x=x1,y=y1,z=z1},{x=x2,y=y2,z=z2},2,b0,b1,b2,a or 160)end
function G.draw_ranges()
local F=OF.forge
if F==nil or F.open~=true then return 0 end
local m=gMarioStates[0]if m==nil then return 0 end
local near=6500
local drawn=0
local function aY(o)return o~=nil and o.activeFlags~=0 and(o.oPosX-m.pos.x)^2+(o.oPosZ-m.pos.z)^2<near*near
end
local fh=OF.forgehaz
if fh~=nil and fh.recs~=nil then
for _,aP in pairs(fh.recs)do
local o,p=aP.o,aP.props or{}if aY(o)then
local x,y,z,yaw=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw or 0
local a=bh(yaw)if aP.kind=="firebar"then
ao(x,y+fh.CELL/2,z,(tonumber(p.len)or 6)*fh.FLAME_STEP+fh.FLAME_HIT,255,120,40)elseif aP.kind=="spike"then
ao(x,y+fh.CELL/2,z,(tonumber(p.rch)or 4)*fh.CELL+fh.BALL_R,255,80,80)elseif aP.kind=="saw"then
ao(x,y+fh.saw_y(p),z,fh.SAW_R*(p.sz==1 and 1.5 or 1)+40,255,200,60)elseif aP.kind=="blaster"then
local L=(p.rng or 20)*fh.CELL
line(x,y+fh.MUZZLE_Y,z,x+ae(a)*L,y+fh.MUZZLE_Y,z+aq(a)*L,230,230,230)elseif aP.kind=="bumper"then
ao(x,y+20,z,fh.BUMPER_R+120,120,200,255)end
drawn=drawn+1
end
end
end
local ft=OF.forgetravel
if ft~=nil and ft.recs~=nil then
for _,br in pairs(ft.recs)do
local o=br.o
if br.kind=="fan"and aY(o)then
local p=br.props or{}
local bb=(tonumber(p.rch)or 7)*(ft.CELL or 200)line(o.oPosX,o.oPosY,o.oPosZ,o.oPosX,o.oPosY+bb,o.oPosZ,150,230,255)ao(o.oPosX,o.oPosY+bb,o.oPosZ,160,150,230,255)drawn=drawn+1
end
end
end
for o,bV in pairs(U)do
if aY(o)then
local p=bV.props or{}ao(o.oPosX,o.oPosY+10,o.oPosZ,(p.w or 16)*200,200,90,255,110)ao(o.oPosX,o.oPosY+10,o.oPosZ,(p.r or 2)*200,255,90,200,170)drawn=drawn+1
end
end
G.stats.ranges=drawn
return drawn
end
G.BHV={}
local function aZ(o)av(o)end
G.BHV.stand=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 8,false,aZ,function(o)aQ(o)end,"of fx stand")G.ROWS={{key="fxballoons",name="Balloon Stand",bhv="stand",model="bstand",family="fun",tags="balloon balloons lift float tie",body="TH",help="Y takes a balloon: B ties it to what is in front of you, Y to yourself - each one lifts",variants={{"red, blue, yellow ...",0},{"white, green, orange ...",1},{"blue, yellow, purple ...",2}}},}
function G.ghost_look()return{parts={}}end
function G.add_rows()
local S=OF.spawner
if S==nil or not OF.util.asks(S,"add_row")then return 0 end
local n=0
for _,r in ipairs(G.ROWS)do
local bhv=G.BHV[r.bhv]
local model=G.model(r.model)if bhv~=nil and model~=nil then
local variants=nil
if r.variants~=nil then
variants={}for _,v in ipairs(r.variants)do variants[#variants+1]={name=v[1],value=v[2],model=model}end
end
local row={key=r.key,name=r.name,bhv=bhv,model=model,family=r.family,tags=r.tags,body=r.body,help=r.help,variants=variants,ghost_look=G.ghost_look}if S.add_row(row)then
n=n+1
if S.SIZELESS~=nil then S.SIZELESS[r.key]=true end
end
end
end
local a7=OF.util.asks(S,"find")and S.find("cage")or nil
local cm=G.model("cage")if a7~=nil and cm~=nil then
a7.model=cm
for _,v in ipairs(a7.variants or{})do v.model=cm end
for _,e in ipairs(S.NATIVE_SCALE or{})do
if e.bhv==S.CAGEFX then e.scale=1.0 end
end
if OF.util.asks(OF.forgeprops,"register")then OF.forgeprops.register("cage",G.CAGE_PROPS)end
end
local ap=OF.util.asks(S,"find")and S.find("poolblock")or nil
if ap~=nil and ap.variants~=nil and not G.poolLooks then
G.poolLooks=true
local model=ap.variants[1]~=nil and ap.variants[1].model or ap.model
for ch=1,3 do
ap.variants[#ap.variants+1]={name="rises with Sender channel "..ch,value=2+ch,model=model}end
end
G.rowsAdded=n
return n
end
local function a8(row)
local b3=OF.rides
if b3~=nil and type(b3.register)=="function"then
b3.register(row)else
OF.rides=OF.rides or{}
OF.rides.queue=OF.rides.queue or{}table.insert(OF.rides.queue,row)end
end
a8({key="fxballoons",word="Take a balloon",up=260,door=function(m)return G.stand_door(m)end,enter=function(m,d)return G.stand_take(m,d)end,ride_label=function(m)if m==nil or m.playerIndex~=0 then return nil end
if G.mine.hand~=nil then return{word="Tie it on",glyph="use"}end
if#G.mine.self>0 and(OF.rides==nil or OF.rides.of(m)==nil)then
return{word="Pop a balloon",glyph="use"}end
return nil
end})hook_event(HOOK_UPDATE,function()G.frame=G.frame+1
aM()aI()aO()end,{group="FREE",lend="of_forgephys.lua"})hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 then return end
aU(m)aS(m)aT(m)end,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_forgephys.lua"})hook_event(HOOK_ON_HUD_RENDER,function()if OF.util.menu_has_screen()then return end
G.draw_ranges()end,{group="FREE",lend="of_forgephys.lua"})hook_event(HOOK_ON_LEVEL_INIT,function()for key in pairs(O)do ay(key)end
for i=#X,1,-1 do table.remove(X,i)end
if G.mine.hand~=nil or#G.mine.things>0 or#G.mine.self>0 then
G.mine={hand=nil,self={},things={}}N()end
end,{group="FREE",lend="of_forgephys.lua"})hook_event(HOOK_ON_MODS_LOADED,function()if G.rowsAdded==nil then G.add_rows()end
end,{group="FREE",lend="of_forgephys.lua"})
function G.ready()return type(G.cage_step)=="function"and type(G.lift_of)=="function"and type(G.draw_ranges)=="function"end
