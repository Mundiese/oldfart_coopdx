OF=OF or{}
OF.slagpit=OF.slagpit or{}
local S=OF.slagpit
function S.map_here()
return OF.mappacks~=nil and type(OF.mappacks.has)=="function"and OF.mappacks.has(S.KEY)
end
S.KEY="slagpit"
S.CORE_R=2600
S.MOAT_R=3400
S.MOAT_Y=-200
S.RIM_R=4200
S.TRENCH_R=4770
S.EDGE_R=3600
S.TRENCH_LAVA=-400
S.MOAT_LAVA=-260
S.FLOOD_DY=100
S.FLOOD_FRAMES=90
S.PILLAR_R=1800
S.PILLAR_HALF=175
S.BRIDGE_HALF=200
S.STACK_TOP=240
S.BOSS={x=0,y=0,z=0,yaw=0}
S.PILLARS={}
S.BRIDGES={0,60,120,180,240,300}
S.MELT={2,5}
S.SPAWNS={
{x=-1340,y=0,z=3490,yaw=159},
{x=-970,y=0,z=3610,yaw=165},
{x=-590,y=0,z=3690,yaw=171},
{x=-200,y=0,z=3730,yaw=177},
{x=200,y=0,z=3730,yaw=183},
{x=590,y=0,z=3690,yaw=189},
{x=970,y=0,z=3610,yaw=195},
{x=1340,y=0,z=3490,yaw=201},
{x=-1320,y=0,z=3770,yaw=161},
{x=-950,y=0,z=3880,yaw=166},
{x=-570,y=0,z=3950,yaw=172},
{x=-190,y=0,z=3990,yaw=177},
{x=190,y=0,z=3990,yaw=183},
{x=570,y=0,z=3950,yaw=188},
{x=950,y=0,z=3880,yaw=194},
{x=1320,y=0,z=3770,yaw=199},
}
S.BOXES={
{x0=2030,x1=2310,z0=380,z1=780,y0=0,y1=240,name="ingot stack"},
{x0=-780,x1=-380,z0=-2310,z1=-2030,y0=0,y1=240,name="ingot stack"},
{x0=-1790,x1=-1390,z0=1450,z1=1730,y0=0,y1=240,name="ingot stack"},
{x0=-450,x1=450,z0=-3950,z1=-2850,y0=860,y1=900,name="gantry"},
{x0=3650,x1=4150,z0=-450,z1=450,y0=0,y1=220,name="quench tank"},
{x0=-4150,x1=-3650,z0=-450,z1=450,y0=0,y1=220,name="quench tank"},
}
S.GANTRY={x0=-450,x1=450,z0=-3950,z1=-2850,top=900,ladderX=0,ladderZ=-4070}
S.HAZARDS={
trench="the lava trench round the rim (r 4200-4770, lava at -400), a rail along its edge",
moat="the slag moat (r 2600-3400, floor -200): walkable, floods with lava from phase 3",
melt="bridges 2 and 5 (60 and 240 degrees) molten from phase 2: they burn as lava",
}
S.phase=0
S.melted=false
S.flooded=false
S.objects={}
S.frame=0
function S.polar(r,deg)
local a=math.rad(deg)
return r*math.sin(a),r*math.cos(a)
end
for _,p in ipairs(S.PILLARS)do
p.x,p.z=S.polar(S.PILLAR_R,p.deg)
end
S.COVER={}
for _,p in ipairs(S.PILLARS)do
S.COVER[#S.COVER+1]={kind="pillar",x=p.x,z=p.z,r=S.PILLAR_HALF,y0=0,y1=p.top}
end
for _,b in ipairs(S.BOXES)do
S.COVER[#S.COVER+1]={kind="box",x0=b.x0,x1=b.x1,z0=b.z0,z1=b.z1,y0=b.y0,y1=b.y1,
name=b.name}
end
function S.here()
local v=OF.venues
return v~=nil and v.built==S.KEY and S.map_here()
end
function S.covered(ax,ay,az,bx,by,bz)
local best=nil
local dx,dy,dz=bx-ax,by-ay,bz-az
for _,c in ipairs(S.COVER)do
local t=nil
if c.kind=="pillar"then
local fx,fz=ax-c.x,az-c.z
local qa=dx*dx+dz*dz
if qa>1e-6 then
local qb=2*(fx*dx+fz*dz)
local qc=fx*fx+fz*fz-c.r*c.r
local P=qb*qb-4*qa*qc
if P>=0 then
local s=(-qb-math.sqrt(P))/(2*qa)
if s<0 and qc<=0 then s=0 end
if s>=0 and s<=1 then
local y=ay+dy*s
if y>=c.y0 and y<=c.y1 then t=s end
end
end
end
else
local X,t1=0,1
local ok=true
for _,O in ipairs({{ax,dx,c.x0,c.x1},{ay,dy,c.y0,c.y1},{az,dz,c.z0,c.z1}})do
local o,d,lo,hi=O[1],O[2],O[3],O[4]
if math.abs(d)<1e-6 then
if o<lo or o>hi then ok=false end
else
local R,T=(lo-o)/d,(hi-o)/d
if R>T then R,T=T,R end
if R>X then X=R end
if T<t1 then t1=T end
if X>t1 then ok=false end
end
end
if ok then t=X end
end
if t~=nil and(best==nil or t<best)then best=t end
end
return best~=nil,best
end
function S.bridge_at(x,z)
local r=math.sqrt(x*x+z*z)
if r<S.CORE_R-20 or r>S.MOAT_R+20 then return nil end
for i,deg in ipairs(S.BRIDGES)do
local a=math.rad(deg)
local aa=x*math.sin(a)+z*math.cos(a)
local ad=x*math.cos(a)-z*math.sin(a)
if aa>0 and math.abs(ad)<=S.BRIDGE_HALF then return i end
end
return nil
end
function S.melting(i)
if not S.melted then return false end
for _,k in ipairs(S.MELT)do if k==i then return true end end
return false
end
S.MELT_LISTS={}
for _,i in ipairs(S.MELT)do S.MELT_LISTS[#S.MELT_LISTS+1]="of_slagpit_bake_x_sg_melt"..i end
local function G(on)
local v=OF.venues
if v==nil or type(v.dress_gate)~="function"then return 0 end
local n=0
for _,name in ipairs(S.MELT_LISTS)do
if on then n=n+v.dress_gate(name,nil)else n=n+v.dress_gate(nil,{name})end
end
return n
end
local function J(on)
local sc=OF.scaler
if sc==nil or type(sc.lava_to)~="function"then return false end
return sc.lava_to(on and S.FLOOD_DY or 0,on and S.FLOOD_FRAMES or 45)
end
function S.set_phase(p)
p=tonumber(p)or 0
if not S.here()then p=0 end
S.phase=p
local N,flood=p>=2,p>=3
if N~=S.melted then
S.melted=N
G(N)
end
if flood~=S.flooded then
S.flooded=flood
J(flood)
end
end
function S.burn(m)
if not S.melted or m==nil or m.playerIndex~=0 then return false end
local has=OF.util.has_flag
if has(m.action,ACT_FLAG_AIR)or m.pos.y>40 or m.pos.y<-20 then return false end
local i=S.bridge_at(m.pos.x,m.pos.z)
if i==nil or not S.melting(i)then return false end
if m.action==ACT_LAVA_BOOST or(m.invincTimer or 0)>0 then return false end
if not has(m.flags,MARIO_METAL_CAP)then
m.hurtCounter=m.hurtCounter+(has(m.flags,MARIO_CAP_ON_HEAD)and 12 or 18)
end
drop_and_set_mario_action(m,ACT_LAVA_BOOST,0)
return true
end
S.KIND_FLAME,S.KIND_SMOKE,S.KIND_STEAM,S.KIND_EMBER,S.KIND_SPARK=1,2,3,4,5
S.FURNACES={150,180,210}
S.BRAZIERS={32,75,158,202,285,328}
S.BRAZIER_R,S.BRAZIER_Y=3720,360
S.CHIMNEYS={{x=-2900,z=-6600,top=6300},{x=500,z=-6900,top=7600},
{x=3000,z=-6450,top=5900}}
S.LADLE={x=-1005,z=-4200}
local function ab(o)
o.oFlags=(OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1)|(OBJ_FLAG_ACTIVE_FROM_AFAR or 0)
o.oIntangibleTimer=-1
o.oDrawingDistance=20000
end
function S.loop(o)
if not S.here()then
obj_mark_for_deletion(o)
return
end
local kind=o.oBehParams2ndByte or 0
local t=(o.oTimer or 0)+(o.oHealth or 0)*37
if kind==S.KIND_FLAME then
o.oAnimState=(o.oAnimState or 0)+1
obj_scale(o,(o.oFriction or 4)*(1+0.12*math.sin(t*0.37)))
elseif kind==S.KIND_SMOKE or kind==S.KIND_STEAM then
local U=kind==S.KIND_SMOKE and 150 or 90
local k=(t%U)/U
local ae=kind==S.KIND_SMOKE and 1600 or 520
o.oPosY=o.oHomeY+ae*k
o.oPosX=o.oHomeX+(kind==S.KIND_SMOKE and 500*k or 40*math.sin(t*0.05))
obj_scale(o,(o.oFriction or 4)*(0.6+1.4*k))
o.oOpacity=math.floor(200*(1-k)*math.min(1,k*6))
elseif kind==S.KIND_EMBER then
local k=(t%70)/70
o.oPosY=o.oHomeY+1300*k
o.oPosX=o.oHomeX+90*math.sin(t*0.09)
o.oPosZ=o.oHomeZ+90*math.cos(t*0.07)
obj_scale(o,0.9*(1-k)+0.15)
o.oAnimState=(o.oAnimState or 0)+1
elseif kind==S.KIND_SPARK then
local k=(t%24)/24
o.oPosY=o.oHomeY+160*k
obj_scale(o,1.4-k)
o.oAnimState=(o.oAnimState or 0)+1
end
end
if type(hook_behavior)=="function"then
S.BHV=hook_behavior(nil,OBJ_LIST_UNIMPORTANT,false,ab,S.loop,"of slag pit dressing")
end
local function put(kind,model,x,y,z,size,tag)
if S.BHV==nil or model==nil or type(spawn_non_sync_object)~="function"then return nil end
local sl=OF.slots
local spawn=(sl~=nil and type(sl.spawn_non_sync)=="function")and sl.spawn_non_sync or spawn_non_sync_object
return spawn(S.BHV,model,x,y,z,function(o)
o.oBehParams2ndByte=kind
o.oFriction=size or 1
o.oHealth=tag or 0
o.oHomeX,o.oHomeY,o.oHomeZ=x,y,z
end)
end
function S.dress()
local list={}
local function add(o)if o~=nil then list[#list+1]=o end end
for k,deg in ipairs(S.FURNACES)do
local x,z=S.polar(S.TRENCH_R-90,deg)
add(put(S.KIND_FLAME,E_MODEL_RED_FLAME,x,200,z,9,k))
local ex,ez=S.polar(S.TRENCH_R-300,deg)
add(put(S.KIND_EMBER,E_MODEL_RED_FLAME,ex,S.TRENCH_LAVA,ez,1,k*3))
end
for k,deg in ipairs(S.BRAZIERS)do
local x,z=S.polar(S.BRAZIER_R,deg)
add(put(S.KIND_FLAME,E_MODEL_RED_FLAME,x,S.BRAZIER_Y,z,4,k))
end
for k,c in ipairs(S.CHIMNEYS)do
for j=0,1 do
add(put(S.KIND_SMOKE,E_MODEL_SMOKE,c.x,c.top+40,c.z,9,k*2+j*2))
end
end
for k,deg in ipairs({90,270})do
local x,z=S.polar(3900,deg)
for j=0,1 do
add(put(S.KIND_STEAM,E_MODEL_MIST,x+(j-0.5)*200,190,z,5,k+j*3))
end
end
for k,deg in ipairs({20,100,135,235,300})do
local x,z=S.polar((S.RIM_R+S.TRENCH_R)/2,deg)
add(put(S.KIND_EMBER,E_MODEL_RED_FLAME,x,S.TRENCH_LAVA,z,1,k*5))
end
add(put(S.KIND_SPARK,E_MODEL_SPARKLES,S.LADLE.x,S.TRENCH_LAVA+10,S.LADLE.z,2,1))
S.objects=list
S.objectsGen=OF.roomGen
return#list
end
function S.mine(o)
return o~=nil and o.activeFlags~=0 and S.BHV~=nil and obj_has_behavior_id(o,S.BHV)==1
end
function S.dressed()
if#S.objects==0 or S.objectsGen~=OF.roomGen then return false end
for _,o in ipairs(S.objects)do
if not S.mine(o)then return false end
end
return true
end
function S.tick()
S.frame=S.frame+1
local here=S.here()
if not here then
if S.phase~=0 or S.melted or S.flooded then S.set_phase(0)end
if next(S.objects)~=nil then S.objects={}end
return
end
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me~=nil and me.currAreaSyncValid==false then return end
if S.melted and gMarioStates~=nil then S.burn(gMarioStates[0])end
if S.frame%30==0 and not S.dressed()then
if S.objectsGen==OF.roomGen then
for _,o in ipairs(S.objects)do
if OF.util.owns(o)and S.mine(o)then obj_mark_for_deletion(o)end
end
end
S.dress()
end
end
if type(hook_event)=="function"then hook_event(HOOK_UPDATE,S.tick,{group="FREE"})end
function S.ready()return true end
