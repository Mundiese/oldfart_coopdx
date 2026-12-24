OF=OF or{}
OF.forgeix=OF.forgeix or{}
local G=OF.forgeix
local floor,bx=math.floor,math.sqrt
local function engine(name)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]return type(fn)=="function"and fn or nil
end
local ab=engine("get_global_timer")
local ao=engine("get_network_area_timer")
local R=engine("obj_get_first_with_behavior_id")
local aA=engine("obj_get_next_with_same_behavior_id")
local function O()return ab~=nil and(ab()or 0)or 0 end
function G.clock()return ao~=nil and(ao()or 0)or 0 end
G.REFILE=10
G.MARGIN=400
G.WALK_MOST=200
G.HIT_AGAIN=20
G.MOVING={EN=true,EO=true,BO=true,CA=true,IT=true,RI=true}G.FILED={EN=true,EO=true,BO=true,CA=true,IT=true,RI=true,BL=true}G.ENEMY={EN=true,EO=true}G.stats={filed=0,asks=0,contacts={},refused=0,events={},last={}}
local T=engine("sync_object_is_owned_locally")
function G.owns(o)if o==nil then return false end
local a9=floor(tonumber(o.oSyncID)or 0)if a9==0 then return true end
if T~=nil and T(a9)then return true end
return OF.util.asks(OF.slots,"delete_authority")and OF.slots.delete_authority(o)==0
end
G.LEVEL_OWN={{bhv="id_bhvOneCoin",body="IT"},{bhv="id_bhvCoinFormationSpawn",body="IT"},{bhv="id_bhvSingleCoinGetsSpawned",body="IT"},{bhv="id_bhvBreakableBox",body="CA",ix="ride bounce belt blast fire wind hit"},{bhv="id_bhvBreakableBoxSmall",body="CA"},}
local function aJ(a8)
local s={}for w in string.gmatch(a8 or"","%S+")do s[w]=true end
return s
end
function G.mask(br,bits)
local cat=OF.forgecat
bits=bits or(cat~=nil and cat.EFFECT_BIT)or{}
local n=0
for name,on in pairs(br or{})do
local b=bits[name]if on and b~=nil then n=n+2^b end
end
return floor(n)end
G.BY_BHV={}
local ax,P={},-1
local function build()
local S,cat=OF.spawner,OF.forgecat
local n=(S~=nil and type(S.LIST)=="table")and#S.LIST or 0
if n==P then return ax end
P=n
local by,list={},{}if S~=nil and cat~=nil and type(cat.of)=="function"then
for _,row in ipairs(S.LIST or{})do
local b=row.bhv
if b~=nil and by[b]==nil then
local aV=cat.of(row.key)if aV~=nil then
if row.ix==nil and type(cat.stamp)=="function"then cat.stamp(row)end
local t={bhv=b,key=row.key,rec=aV,family=aV.family}by[b]=t
list[#list+1]=t
end
end
end
for _,l in ipairs(G.LEVEL_OWN)do
local b=_G[l.bhv]if b~=nil and by[b]==nil then
local fx=aJ(cat.CLASSES~=nil and cat.CLASSES[l.body]or"")if l.ix~=nil then fx=aJ(l.ix)end
local bs={key=nil,body=l.body,ix=fx,src={},family="level"}
local t={bhv=b,rec=bs,family="level"}by[b]=t
list[#list+1]=t
end
end
end
G.BY_BHV,ax=by,list
return list
end
G.build=build
function G.forget()P=-1 end
function G.of_bhv(bhv)build()
local t=G.BY_BHV[bhv]return t~=nil and t.rec or nil
end
local ap={}
local ay=setmetatable({},{__mode="k"})
local function aE(ai)if ai==nil then return"*"end
local k=ay[ai]if k==nil then
local names={}for name,on in pairs(ai)do if on then names[#names+1]=name end end
table.sort(names)k=table.concat(names,",")ay[ai]=k
end
return k
end
function G.receivers(aK,aj,skip,tag)
local list=build()
local key=aK.."|"..aE(aj).."|"..tostring(tag or"")
local c=ap[key]if c~=nil and c.n==P then return c.out end
local out={}for _,t in ipairs(list)do
local aW=t.rec.body
if t.rec.ix[aK]and(aj==nil and G.MOVING[aW]or aj~=nil and aj[aW])and(skip==nil or not skip(t))then
out[#out+1]=t
end
end
ap[key]={n=P,out=out}return out
end
local ak=engine("obj_has_behavior_id")
function G.receives_obj(o,aX,aY)if o==nil or ak==nil then return false end
for _,t in ipairs(G.receivers(aX,aY))do
if t.family~="maker"and ak(o,t.bhv)~=0 then return true,t.rec end
end
return false
end
function G.each(aZ,fn,a_,tag)if R==nil then return end
for _,t in ipairs(G.receivers(aZ,a_,nil,tag))do
local o=R(t.bhv)
local guard=0
while o~=nil and guard<G.WALK_MOST do
guard=guard+1
if o.activeFlags~=0 and fn(o,t.rec)==true then return end
o=aA(o)end
end
end
local grid={at=nil,cells={},recs={},counts={},keys=0}G.grid=grid
local function aq()
local F=OF.forge
return(F~=nil and tonumber(F.AIM_CELL))or 1000
end
local function aL(cx,cz)return(cx+32768)*65536+(cz+32768)end
local function file(now)
local aU=grid
if aU.keys>4096 then
aU.cells,aU.recs,aU.counts,aU.keys={},{},{},0
else
for k in pairs(aU.counts)do aU.counts[k]=0 end
end
local cells,a0,counts=aU.cells,aU.recs,aU.counts
local a1=aq()if R~=nil then
for _,t in ipairs(build())do
if G.FILED[t.rec.body]and t.family~="maker"then
local o=R(t.bhv)
local guard=0
while o~=nil and guard<G.WALK_MOST do
guard=guard+1
if o.activeFlags~=0 then
local k=aL(floor((o.oPosX or 0)/a1),floor((o.oPosZ or 0)/a1))
local aQ=cells[k]if aQ==nil then
aQ={}cells[k],a0[k]=aQ,{}aU.keys=aU.keys+1
end
local n=(counts[k]or 0)+1
counts[k]=n
aQ[n],a0[k][n]=o,t.rec
end
o=aA(o)end
end
end
end
aU.at=now
G.stats.filed=G.stats.filed+1
end
function G.refile()grid.at=nil end
function G.near(a2,x,y,z,r,fn,al)
local now=O()
local bq=grid
if bq.at==nil or now<bq.at or now-bq.at>=G.REFILE then file(now)end
G.stats.asks=G.stats.asks+1
local aO=aq()
local aF=math.ceil((r+G.MARGIN)/aO)
local ba,bb=floor(x/aO),floor(z/aO)
local dy=(al~=nil and al.dy)or r
local aM=al~=nil and al.bodies or nil
local all=al~=nil and al.all==true
local r2=r*r
local X=0
for bz=ba-aF,ba+aF do
for bA=bb-aF,bb+aF do
local k=aL(bz,bA)
local n=bq.counts[k]if n~=nil and n>0 then
local bt,bk=bq.cells[k],bq.recs[k]for i=1,n do
local o,a3=bt[i],bk[i]if o.activeFlags~=0 and a3.ix[a2]and(aM==nil or aM[a3.body])then
local bd,bf=(o.oPosX or 0)-x,(o.oPosZ or 0)-z
local d2=bd*bd+bf*bf
if d2<r2 and math.abs((o.oPosY or 0)-y)<dy and(all or G.owns(o))then
X=X+1
if fn(o,a3,d2)==true then return X end
end
end
end
end
end
end
return X
end
function G.any_near(a4,x,y,z,r,bl)
local found=false
G.near(a4,x,y,z,r,function()found=true return true end,bl)return found
end
local function count(kind)
local c=G.stats.contacts
c[kind]=(c[kind]or 0)+1
end
function G.bounce(o,vy,vh,yaw,top)if not G.owns(o)then G.stats.refused=G.stats.refused+1 return false end
o.oPosY=(top or o.oPosY)+4
o.oVelY=vy
if vh~=nil then
o.oForwardVel=vh
if yaw~=nil then o.oMoveAngleYaw=floor(yaw)%0x10000 end
end
count("bounce")return true
end
function G.push(o,dx,dz,kind)if not G.owns(o)then G.stats.refused=G.stats.refused+1 return false end
o.oPosX,o.oPosZ=o.oPosX+dx,o.oPosZ+dz
count(kind or"push")return true
end
function G.lift(o,bB,dy,kind)if not G.owns(o)then G.stats.refused=G.stats.refused+1 return false end
o.oVelY=math.max(tonumber(o.oVelY)or 0,bB)o.oPosY=o.oPosY+(dy or 0)count(kind or"lift")return true
end
function G.carry(o,dx,dy,dz,aG)if not G.owns(o)then G.stats.refused=G.stats.refused+1 return false end
o.oPosX,o.oPosY,o.oPosZ=o.oPosX+dx,o.oPosY+(dy or 0),o.oPosZ+dz
if aG~=nil and aG~=0 then
o.oFaceAngleYaw=floor((o.oFaceAngleYaw or 0)+aG)%0x10000
o.oMoveAngleYaw=floor((o.oMoveAngleYaw or 0)+aG)%0x10000
end
count("carry")return true
end
G.CARRY_REACH=1200
local U=engine("apply_platform_displacement")
function G.carry_riders(p,dy)if p==nil then return 0 end
local vx,vz=tonumber(p.oVelX)or 0,tonumber(p.oVelZ)or 0
local aR=(p.oAngleVelYaw or 0)~=0 or(p.oAngleVelPitch or 0)~=0 or(p.oAngleVelRoll or 0)~=0
dy=tonumber(dy)or 0
if vx==0 and vz==0 and not aR and dy>=0 then return 0 end
local px,py,pz=p.oPosX,p.oPosY,p.oPosZ
local n=0
G.near("ride",px,py,pz,G.CARRY_REACH,function(o)
local f=o.oFloor
local under=f~=nil and f.object or nil
if under==nil or under.oPosX~=px or under.oPosY~=py or under.oPosZ~=pz then return end
if math.abs((o.oPosY or 0)-(tonumber(o.oFloorHeight)or-1e9))>8 then return end
local x,y,z=o.oPosX,o.oPosY,o.oPosZ
local rx,ry,rz=0,0,0
if aR and U~=nil then
p.oVelX,p.oVelZ=0,0
U(o,p)rx,ry,rz=o.oPosX-x,o.oPosY-y,o.oPosZ-z
o.oPosX,o.oPosY,o.oPosZ=x,y,z
p.oVelX,p.oVelZ=vx,vz
end
if G.carry(o,vx+rx,ry+(dy<0 and dy or 0),vz+rz,p.oAngleVelYaw)then n=n+1 end
end,{dy=700})return n
end
G.PLATFORMS={"id_bhvSeesawPlatform","id_bhvTTCElevator","id_bhvAnotherElavator","id_bhvArrowLift","id_bhvWfElevatorTowerPlatform","id_bhvRrElevatorPlatform"}
local ad={}
function G.platform_frame(o)
local key=floor(tonumber(o.oHomeX)or 0)..":"..floor(tonumber(o.oHomeY)or 0)..":"..floor(tonumber(o.oHomeZ)or 0)
local was=ad[key]
local y=o.oPosY
ad[key]=y
G.carry_riders(o,was~=nil and y-was or 0)end
do
local aB,aS,aN=engine("hook_behavior"),engine("get_behavior_from_id"),engine("get_object_list_from_behavior")if aB~=nil and aS~=nil and aN~=nil then
for _,name in ipairs(G.PLATFORMS)do
local id=_G[name]
local script=id~=nil and aS(id)or nil
if script~=nil then aB(id,aN(script),false,nil,G.platform_frame)end
end
end
end
G.PLACE_STEP=150
function G.place(o,x,y,z)
local dx,dy,dz=x-(o.oPosX or 0),y-(o.oPosY or 0),z-(o.oPosZ or 0)if dx*dx+dy*dy+dz*dz<=G.PLACE_STEP*G.PLACE_STEP then
o.oVelX,o.oVelY,o.oVelZ=dx,dy,dz
else
o.oVelX,o.oVelY,o.oVelZ=0,0,0
end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oForwardVel=0
count("place")return true
end
G.ATTACK={below="ATTACK_FROM_BELOW",pow="ATTACK_FROM_BELOW",kick="ATTACK_KICK_OR_TRIP",shell="ATTACK_KICK_OR_TRIP",blast="ATTACK_KICK_OR_TRIP",fire="ATTACK_KICK_OR_TRIP",hit="ATTACK_KICK_OR_TRIP",cannon="ATTACK_KICK_OR_TRIP",}
local am={ATTACK_FROM_BELOW=6,ATTACK_KICK_OR_TRIP=2}
local aa=setmetatable({},{__mode="k"})
local aw={}G.REACT=aw
function G.react(aC,bg,fn)
local list=aw[bg]if list==nil then
list={}aw[bg]=list
end
for _,r in ipairs(list)do
if r.bhv==aC then
r.fn=fn
return
end
end
list[#list+1]={bhv=aC,fn=fn}end
local function ah(text)
local aH=G.stats.last
aH[#aH+1]=text
if#aH>8 then table.remove(aH,1)end
end
function G.hit(o,ae,kind)if not G.owns(o)then
G.stats.refused=G.stats.refused+1
ah("!"..tostring(kind or ae)..":"..tostring(floor(tonumber(o.oSyncID)or 0)))return false
end
local f=O()
local was=aa[o]if was~=nil and was.how==ae and f-was.at<G.HIT_AGAIN and f>=was.at then return false end
aa[o]={how=ae,at=f}
local aD=aw[ae]if aD~=nil and ak~=nil then
for _,r in ipairs(aD)do
local bhv=_G[r.bhv]if bhv~=nil and ak(o,bhv)~=0 then
if r.fn(o,ae,kind)==true then
count(kind or ae)ah(tostring(kind or ae).."~"..tostring(floor(tonumber(o.oSyncID)or 0)))return true
end
break
end
end
end
local name=G.ATTACK[ae]or"ATTACK_KICK_OR_TRIP"
local a5=tonumber(_G[name])or am[name]or 2
o.oInteractStatus=a5+(INT_STATUS_INTERACTED or 0x8000)+(INT_STATUS_WAS_ATTACKED or 0x4000)count(kind or ae)ah(tostring(kind or ae)..":"..tostring(floor(tonumber(o.oSyncID)or 0)))return true
end
function G.contact(kind,o,bh,a,b,c,d)if o==nil or o.activeFlags==0 then return false end
if bh~=nil and not bh.ix[kind]then return false end
if kind=="bounce"then return G.bounce(o,a,b,c,d)end
if kind=="belt"then return G.push(o,a,b,"belt")end
if kind=="wind"then
if c~=nil then return G.lift(o,c,2,"wind")end
return G.push(o,a,b,"wind")end
if kind=="ride"then return G.carry(o,a,b,c,d)end
if kind=="water"then return G.lift(o,a or 4,0,"water")end
if kind=="pow"or kind=="blast"or kind=="fire"or kind=="hit"then
return G.hit(o,a or kind,kind)end
return false
end
function G.touch(kind,x,y,z,r,bn,a,b,c,d)
local n=0
G.near(kind,x,y,z,r,function(o,bu)if G.contact(kind,o,bu,a,b,c,d)then n=n+1 end
end,bn)return n
end
function G.hit_blocks(x,y,z,r,bi,a6)
local fb=OF.forgemaker
if fb==nil or type(fb.blocks_near)~="function"then return 0 end
local n=0
fb.blocks_near(x,y,z,r,function(blk,bj)if(a6==nil or not a6(blk,bj))and fb.hit(blk,bj,bi)then n=n+1 end
end)if n>0 then count("block_"..tostring(bi))end
return n
end
OF.forgestate=OF.forgestate or{}G.state=OF.forgestate
local aI={}
function G.on(kind,fn,name)
local list=aI[kind]if list==nil then
list={}aI[kind]=list
end
if name~=nil then
for _,s in ipairs(list)do
if s.name==name then
s.fn=fn
return
end
end
end
list[#list+1]={fn=fn,name=name}end
function G.emit(kind,e)
local bw=G.stats.events
bw[kind]=(bw[kind]or 0)+1
local list=aI[kind]if list==nil then return 0 end
for _,s in ipairs(list)do s.fn(e)end
return#list
end
function G.listeners(kind)
local list=aI[kind]return list~=nil and#list or 0
end
function G.onoff(channel)
local S=OF.spawner
if S==nil or type(S.onoff_is_on)~="function"then return true end
return S.onoff_is_on(channel or 0)==true
end
local function ag(channel)
local S=OF.spawner
if S==nil or type(S.onoff_count)~="function"then return 0 end
return S.onoff_count(channel or 0)end
function G.stamp_time(n,at,base,t)if n==nil or n<=0 or t<at then return nil end
return base+((n%2==0)and(t-at)or 0)end
function G.stamp_next(e,c,t,live)
local old=G.stamp_time(e.ooN,e.ooAt,e.ooBase,t)if old==nil then
local aP=live and((c-1)%2==0)or(not live and c%2==0)old=aP and t or 0
end
return t,old
end
local av={area=nil,at=-1000}
local J={count=nil,at=-1000,due=nil}
function G.run_time(t,oo)if oo==nil or oo==0 then return t end
local bo=OF.forgestate
av.at=O()
local e=(bo~=nil and type(bo.event)=="function")and bo.event()or nil
local aT=e~=nil and G.stamp_time(e.ooN,e.ooAt,e.ooBase,t)or nil
if aT==nil then aT=G.onoff(0)and t or 0 end
if oo==1 then return aT end
return t-aT
end
local function az(now)if now-av.at>90 then return end
local fs=OF.forgestate
if fs==nil or type(fs.event)~="function"or type(fs.ask_event)~="function"then return end
local c=ag(0)
local e=fs.event()if c==0 or e.ooN==c then
J.due=nil
return
end
if J.count~=c then
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local bp=np~=nil and((np.globalIndex or 0)%4)or 0
J.count,J.due=c,now+bp*3
J.live=J.liveCount==c
end
if J.due~=nil and now>=J.due and now-J.at>=30 then
J.at=now
fs.ask_event("oo",c,G.clock(),J.live and 1 or 0)end
end
local N={onoff={},area=nil,powN=nil,resetN=nil,p=false}G.seen=N
function G.pump()
local now=O()for ch=0,1 do
local c=ag(ch)
local was=N.onoff[ch]if was~=nil and c~=was then
if ch==0 then J.liveCount=c end
G.emit("onoff",{channel=ch,on=c%2==0,count=c})end
N.onoff[ch]=c
end
local a7=OF.forgestate
if a7~=nil and type(a7.event)=="function"and a7.view~=nil then
local e=a7.event()
local area=a7.view.area
if area~=N.area or N.powN==nil then
N.area,N.powN,N.resetN=area,e.powN,e.resetN
else
if e.powN~=N.powN then
N.powN=e.powN
if e.powN>0 then G.emit("pow",{x=e.powX,y=e.powY,z=e.powZ,n=e.powN,ev=e})end
end
if e.resetN~=N.resetN then
N.resetN=e.resetN
G.emit("reset",{n=e.resetN})end
end
local fb=OF.forgemaker
local p=fb~=nil and type(fb.p_left)=="function"and fb.p_left()>0 or false
if p~=N.p then
N.p=p
G.emit("pswitch",{on=p})end
end
az(now)end
hook_event(HOOK_UPDATE,function()G.pump()end,{group="FREE",lend="of_forgeix.lua"})hook_event(HOOK_ON_LEVEL_INIT,function()grid.at=nil
N.area,N.powN,N.resetN=nil,nil,nil
N.p=false
for k in pairs(aa)do aa[k]=nil end
end,{group="FREE",lend="of_forgeix.lua"})hook_event(HOOK_ON_MODS_LOADED,function()G.forget()G.stamp_all()end,{group="FREE",lend="of_forgeix.lua"})
function G.stamp_all()
local S,cat=OF.spawner,OF.forgecat
if S==nil or cat==nil or type(cat.stamp)~="function"then return 0,0 end
local ok,missing=0,0
for _,row in ipairs(S.LIST or{})do
if cat.stamp(row)then ok=ok+1 else missing=missing+1 end
end
return ok,missing
end
function G.census()build()
local c=G.stats.contacts
local parts={}for k,v in pairs(c)do parts[#parts+1]=k.."="..v end
table.sort(parts)
local ev={}for k,v in pairs(G.stats.events)do ev[#ev+1]=k.."="..v end
table.sort(ev)return{receivers=#ax,filed=G.stats.filed,asks=G.stats.asks,refused=G.stats.refused,contacts=table.concat(parts," "),events=table.concat(ev," "),last=table.concat(G.stats.last," ")}end
function G.ready()return type(G.contact)=="function"and type(G.pump)=="function"and type(G.census)=="function"end
