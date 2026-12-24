OF=OF or{}
OF.forgereact=OF.forgereact or{}
local G=OF.forgereact
local floor=math.floor
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,a,b=pcall(fn,...)
if not ok then return nil end
return a,b
end
local function X()return OF.util.optional("get_global_timer",0)or 0 end
local fb,U=OF.forgemaker,OF.forgestate
G.SPIKE_LEN=70
G.SPIKE_REACH=60
G.CHAIN_FRAMES=9
G.BLAST_REACH=340
G.FUSE_LEFT=90
G.FIRE_EVERY=4
G.FIRE_MOST=48
G.WATER_EVERY=4
G.WIND_EVERY=2
G.TWISTER_REACH=520
G.LIST_EVERY=8
G.NEAR=6000
G.MODELS={
fe_ice="of_fe_ice_geo",
fe_spike="of_fe_spike_geo",
fe_oosr_out="of_fe_oosr_out_geo",fe_oosr_in="of_fe_oosr_in_geo",
fe_oosb_out="of_fe_oosb_out_geo",fe_oosb_in="of_fe_oosb_in_geo",
fe_sand="of_fe_sand_geo",fe_sanddeep="of_fe_sanddeep_geo",fe_sandx="of_fe_sandx_geo",
fe_lava="of_fe_lava_geo",
fe_iceshard="of_fe_iceshard_geo",
fe_coin="of_fe_coin_geo",fe_drop="of_fe_drop_geo",fe_steam="of_fe_steam_geo",
}
G.COLS={
fe_ice="of_fe_ice_col",fe_sand0="of_fe_sand0_col",fe_sand1="of_fe_sand1_col",
fe_sand2="of_fe_sand2_col",fe_sand3="of_fe_sand3_col",fe_lava="of_fe_lava_col",
}
G.SOUNDS={fe_melt="sound/of_fe_melt.ogg",fe_shatter="sound/of_fe_shatter.ogg",fe_spike=false,
fe_thaw="SOUND_GENERAL_FLAME_OUT"}
G.FLAMES={"id_bhvFlamethrowerFlame","id_bhvFlame","id_bhvSmallPiranhaFlame","id_bhvFlyguyFlame",
"id_bhvBouncingFireballFlame","id_bhvFlameBouncing","id_bhvFlameLargeBurningOut",
"id_bhvFlameMovingForwardGrowing","id_bhvFlameFloatingLanding","id_bhvLllRotatingHexFlame"}
G.FLAME_R=70
G.stats={chained=0,lit=0,burnt=0,melted=0,shattered=0,floated=0,sunk=0,spun=0,
donuts=0,crushed=0,spiked=0,blasts=0,firePoints=0}
G.LOOKS={}
G.LOOKS.ice=function(bq,flags)
if U.has(flags,U.SPENT)then return nil,false end
return"fe_ice",true
end
G.LOOKS.frozen=function(br,flags)
if U.has(flags,U.SHOWN)or U.has(flags,U.SPENT)then return nil,false end
return"fe_ice",true
end
G.LOOKS.spike=function()return"fe_spike",true end
function G.spikes_out(a4)
local on=fb.io.onoff_on()
if a4.byte==1 then return not on end
return on
end
G.LOOKS.oospike=function(aW)
local band=aW.byte==1 and"b"or"r"
return"fe_oos"..band..(G.spikes_out(aW)and"_out"or"_in"),true
end
G.SAND_INSTANT=3
G.LOOKS.sand=function(aX)
if aX.byte==G.SAND_INSTANT then return"fe_sandx",true end
return aX.byte==2 and"fe_sanddeep"or"fe_sand",true
end
G.LOOKS.lava=function()return"fe_lava",true end
function G.setup(kind,ay,byte)
if kind=="ice"then
ay.colKey="fe_ice"
elseif kind=="oospike"then
ay.byte=byte==1 and 1 or 0
elseif kind=="sand"then
ay.byte=(byte==1 or byte==2 or byte==G.SAND_INSTANT)and byte or 0
ay.colKey="fe_sand"..ay.byte
elseif kind=="lava"then
ay.colKey="fe_lava"
end
end
G.ICE_SHATTERS={blast=true,crush=true}
function G.element_plan(kind,aH,flags)
if kind=="ice"then
if U.has(flags,U.SPENT)then return nil end
if aH=="fire"then return{melt="U"}end
if G.ICE_SHATTERS[aH]then return{shatter=true}end
return nil
elseif kind=="frozen"then
if U.has(flags,U.SHOWN)or U.has(flags,U.SPENT)then return nil end
if aH=="fire"then return{melt="R",thaw=true}end
return nil
elseif kind=="oospike"then
if aH=="below"then return{bump=true}end
end
return nil
end
function G.spike_touch_at(px,py,pz,ox,oy,oz,s,ag)
local half=fb.CELL*0.5*s
local bk,bl=ox-half-ag,ox+half+ag
local z0,bn=oz-half-ag,oz+half+ag
local y0,y1=oy-20,oy+fb.CELL*s+ag
if px<bk or px>bl or pz<z0 or pz>bn then return false end
return py+150>y0 and py<y1
end
local function ix()return OF.forgeix end
local function aO(o)
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oIntangibleTimer=-1
o.oInteractType=0
end
local function aP(o)
local t=o.oTimer or 0
o.oPosX,o.oPosY,o.oPosZ=o.oPosX+o.oVelX,o.oPosY+o.oVelY,o.oPosZ+o.oVelZ
if o.oAction==1 then
o.oVelY=o.oVelY-2.4
if t>22 then OF.util.optional("obj_mark_for_deletion",nil,o)end
else
o.oVelY=o.oVelY*0.94
OF.util.optional("obj_scale",nil,o,(o.oHomeY~=0 and o.oHomeY or 1)*(1+t*0.05))
o.oOpacity=math.max(0,255-t*9)
if t>28 then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
end
G.FX_BHV=at_load("hook_behavior",nil,OBJ_LIST_UNIMPORTANT or 8,false,aO,aP,"of fe fx")
function G.melt_fx(x,y,z,s,aF)
s=s or 1
local aQ,aI=fb.model("fe_drop"),fb.model("fe_steam")
if G.FX_BHV~=nil and aI~=nil then
for i=0,3 do
local a=i*0x4000+0x2000
local o=OF.slots.spawn_non_sync(G.FX_BHV,aI,x+sins(a)*50*s,y+(80+i*30)*s,
z+coss(a)*50*s,nil)
if o~=nil then
o.oAction,o.oVelX,o.oVelY,o.oVelZ=0,sins(a)*1.5,4+i,coss(a)*1.5
o.oHomeY=s*(0.8+0.15*i)
OF.util.optional("obj_scale",nil,o,o.oHomeY)
end
end
end
if G.FX_BHV~=nil and aQ~=nil then
for i=0,7 do
local a=i*0x2000
local o=OF.slots.spawn_non_sync(G.FX_BHV,aQ,x+sins(a)*70*s,y+(40+(i%3)*50)*s,
z+coss(a)*70*s,nil)
if o~=nil then
o.oAction,o.oVelX,o.oVelY,o.oVelZ=1,sins(a)*5,10+(i%3)*4,coss(a)*5
end
end
end
fb.sound(aF or"fe_melt",x,y,z)
end
local am,ah=U.SPENT,U.SHOWN
local function has(flags,bit)return U.has(flags,bit)end
local function ai(o,a5,op,aG)
local s=select(2,fb.scale_of(o))
fb.break_block(o,a5,false,false,false,op)
G.melt_fx(o.oPosX,o.oPosY,o.oPosZ,s,aG)
G.stats.melted=G.stats.melted+1
end
fb.add_kind("ice",{
models=G.MODELS,sounds=G.SOUNDS,
cols={fe_ice=G.COLS.fe_ice},
setup=function(a6,byte)G.setup("ice",a6,byte)end,
look=G.LOOKS.ice,
hit=function(o,aY,a7,flags)
local plan=G.element_plan("ice",a7,flags)
if plan==nil then return false end
if plan.melt~=nil then
ai(o,aY,plan.melt)
return true
end
fb.break_block(o,aY,"fe_iceshard","fe_shatter")
G.stats.shattered=G.stats.shattered+1
return true
end,
changed=function(o,bs,was,flags,s)
if has(flags,am)and not has(was,am)then
if has(flags,ah)then
G.melt_fx(o.oPosX,o.oPosY,o.oPosZ,s)
else
fb.shards(o.oPosX,o.oPosY,o.oPosZ,s,false,"fe_iceshard")
fb.sound("fe_shatter",o.oPosX,o.oPosY,o.oPosZ)
end
end
end,
})
local aA={}
local function aB(o)
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oInteractType=INTERACT_COIN or 0x10
o.oDamageOrCoinValue=1
o.hitboxRadius,o.hitboxHeight,o.hitboxDownOffset=100,64,0
o.oIntangibleTimer=-1
o.oAnimState=0
OF.util.optional("obj_set_billboard",nil,o)
end
local function aC(o)
local aa=fb.recs[floor(tonumber(o.oBehParams)or-1)]
if aa==nil or aa.kind~="frozen"or aa.o==nil or aa.o.activeFlags==0 then
OF.util.optional("obj_mark_for_deletion",nil,o)
return
end
local flags=U.flags(aa.token or"")
if has(flags,am)then
OF.util.optional("obj_mark_for_deletion",nil,o)
return
end
aa.coinSeen=fb.frame
if not has(flags,ah)then
o.oIntangibleTimer,o.oAnimState=-1,0
o.oInteractStatus=0
local b=aa.o
local s=select(2,fb.scale_of(b))
o.oPosX,o.oPosY,o.oPosZ=b.oPosX,b.oPosY+fb.CELL*0.5*s-32,b.oPosZ
return
end
o.oIntangibleTimer=0
o.oAnimState=(o.oAnimState+1)%8
if OF.util.has_flag(floor(tonumber(o.oInteractStatus)or 0),INT_STATUS_INTERACTED or 0x8000)then
aa.predicted=fb.frame
if aa.token~=nil then U.ask(aa.token,"S")end
OF.util.optional("spawn_sparkle_particles",nil,2,50,140,0)
OF.util.optional("obj_mark_for_deletion",nil,o)
end
end
aA.bhv=at_load("hook_behavior",nil,OBJ_LIST_LEVEL or 6,false,aB,aC,"of fe coin")
G.COIN_BHV=aA.bhv
fb.add_kind("frozen",{
look=G.LOOKS.frozen,
hit=function(o,a8,a9,flags)
local plan=G.element_plan("frozen",a9,flags)
if plan==nil then return false end
ai(o,a8,plan.melt,plan.thaw and"fe_thaw"or nil)
return true
end,
changed=function(o,bt,was,flags,s)
if has(flags,ah)and not has(was,ah)then G.melt_fx(o.oPosX,o.oPosY,o.oPosZ,s,"fe_thaw")end
end,
frame=function(o,aJ,flags)
if has(flags,am)then return false end
if aA.bhv~=nil and E_MODEL_YELLOW_COIN~=nil and(aJ.coinSeen==nil or fb.frame-aJ.coinSeen>3)then
aJ.coinSeen=fb.frame
local s=select(2,fb.scale_of(o))
local c=OF.slots.spawn_non_sync(aA.bhv,E_MODEL_YELLOW_COIN,o.oPosX,
o.oPosY+fb.CELL*0.5*s-32,o.oPosZ,nil)
if c~=nil then c.oBehParams=aJ.id end
end
return has(flags,ah)
end,
})
fb.add_kind("spike",{
look=G.LOOKS.spike,
hit=function()return false end,
})
local aD=G.spikes_out
fb.add_kind("oospike",{
setup=function(ba,byte)G.setup("oospike",ba,byte)end,
look=G.LOOKS.oospike,
hit=function(o,bb,bd,flags)
local plan=G.element_plan("oospike",bd,flags)
if plan==nil then return false end
fb.bump_block(o,bb,true)
return true
end,
})
fb.add_kind("sand",{
setup=function(bf,byte)G.setup("sand",bf,byte)end,
cols={fe_sand0=G.COLS.fe_sand0,fe_sand1=G.COLS.fe_sand1,fe_sand2=G.COLS.fe_sand2,
fe_sand3=G.COLS.fe_sand3},
look=G.LOOKS.sand,
hit=function()return false end,
})
fb.add_kind("lava",{
setup=function(bg,byte)G.setup("lava",bg,byte)end,
cols={fe_lava=G.COLS.fe_lava},
look=G.LOOKS.lava,
hit=function()return false end,
})
local mine={spike={},oospike={},ice={},frozen={},lava={},at=-99,any=false}
G.mine=mine
local function R()
if fb.frame-mine.at<G.LIST_EVERY then return end
mine.at=fb.frame
for _,k in ipairs({"spike","oospike","ice","frozen","lava"})do mine[k]={}end
local any=false
for _,aK in pairs(fb.recs)do
local list=mine[aK.kind]
if list~=nil and aK.o~=nil and aK.o.activeFlags~=0 and type(list)=="table"then
list[#list+1]=aK
any=true
end
end
mine.any=any
end
G.count_blocks=R
local N=_G.BOBOMB_ACT_EXPLODE or 3
local ao=_G.BOBOMB_ACT_CHASE_MARIO or 2
local O={}
G.pending=O
local function ap(o)
local id=floor(tonumber(o.oSyncID)or 0)
if floor(tonumber(o.oAction)or 0)==N or id==0 or O[id]~=nil then return true end
if(tonumber(o.oHeldState)or 0)~=0 then return false end
O[id]={o=o,at=X()+G.CHAIN_FRAMES}
o.oBobombFuseLit=1
return true
end
local function ab(o)
if floor(tonumber(o.oAction)or 0)==N then return true end
if(tonumber(o.oBobombFuseLit)or 0)==1 then return true end
o.oBobombFuseLit=1
o.oBobombFuseTimer=math.max(tonumber(o.oBobombFuseTimer)or 0,151-G.FUSE_LEFT)
if floor(tonumber(o.oAction)or 0)==0 then o.oAction=ao end
OF.util.optional("network_send_object",nil,o,true)
G.stats.lit=G.stats.lit+1
return true
end
G.bobomb_fire=ab
local function aq()
if next(O)==nil then return end
local now=X()
for id,p in pairs(O)do
local o=p.o
if o.activeFlags==0 or floor(tonumber(o.oSyncID)or 0)~=id then
O[id]=nil
elseif now>=p.at then
O[id]=nil
if ix().owns(o)and floor(tonumber(o.oAction)or 0)~=N then
o.oAction=N
OF.util.optional("network_send_object",nil,o,true)
G.stats.chained=G.stats.chained+1
end
end
end
end
local J={}
local function av()
local bhv=_G.id_bhvExplosion
if bhv==nil then return end
local o=obj_get_first_with_behavior_id(bhv)
local guard=0
local I=ix()
while o~=nil and guard<16 do
guard=guard+1
local x,y,z=o.oPosX,o.oPosY,o.oPosZ
local aj=o.activeFlags~=0 and(tonumber(o.oTimer)or 0)<4
if aj then
local now=X()
for i=#J,1,-1 do
local r=J[i]
if now-r[4]>20 then
table.remove(J,i)
elseif aj and math.abs(r[1]-x)<40 and math.abs(r[2]-y)<40 and math.abs(r[3]-z)<40 then
aj=false
end
end
if aj then J[#J+1]={x,y,z,now}end
end
if aj then
G.stats.blasts=G.stats.blasts+1
I.near("blast",x,y,z,G.BLAST_REACH,function(b)
I.hit(b,"blast","explosion")
end,{dy=G.BLAST_REACH})
end
o=obj_get_next_with_same_behavior_id(o)
end
end
local ad={}
local function T(x,y,z,r,aR)
if#ad>=G.FIRE_MOST then return true end
ad[#ad+1]={x,y,z,r,aR}
return false
end
local function P(x,z)
local m=gMarioStates[0]
return m~=nil and(m.pos.x-x)^2+(m.pos.z-z)^2<G.NEAR*G.NEAR
end
local function aw()
for i=#ad,1,-1 do ad[i]=nil end
local a2=OF.forgehaz
if a2~=nil and type(a2.fire_points)=="function"then
a2.fire_points(function(x,y,z,r)return T(x,y,z,r,false)end)
end
for _,name in ipairs(G.FLAMES)do
local bhv=_G[name]
if bhv~=nil then
local o=obj_get_first_with_behavior_id(bhv)
local guard=0
while o~=nil and guard<12 do
guard=guard+1
if o.activeFlags~=0 and P(o.oPosX,o.oPosZ)then
if T(o.oPosX,o.oPosY+30,o.oPosZ,G.FLAME_R,true)then return end
end
o=obj_get_next_with_same_behavior_id(o)
end
end
end
local mo=OF.molotov
local az=mo~=nil and mo.state~=nil and mo.state.patches or nil
if type(az)=="table"then
for _,p in ipairs(az)do
if p.x~=nil and P(p.x,p.z)then
if T(p.x,(p.y or 0)+40,p.z,(p.r or 260)*0.8,true)then return end
end
end
end
for _,aZ in ipairs(mine.lava)do
local o=aZ.o
if o~=nil and o.activeFlags~=0 and aZ.solid and P(o.oPosX,o.oPosZ)then
local s=select(2,fb.scale_of(o))
if T(o.oPosX,o.oPosY+fb.CELL*s+20,o.oPosZ,110*s,true)then return end
end
end
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
if m~=nil and m.marioObj~=nil and i<16 then
local aS=m.action or 0
if(aS==ACT_BURNING_GROUND or aS==ACT_BURNING_JUMP or aS==ACT_BURNING_FALL)
and(i==0 or(gNetworkPlayers[i]~=nil and gNetworkPlayers[i].connected))then
if T(m.pos.x,m.pos.y+80,m.pos.z,90,true)then return end
end
end
end
end
local aU={ice=true,frozen=true}
local function ak()
R()
aw()
G.stats.firePoints=#ad
if#ad==0 then return end
local I=ix()
local aE=OF.util.asks(OF.slots,"area_authority")and OF.slots.area_authority()==0
if aE and(#mine.ice>0 or#mine.frozen>0)then
for _,p in ipairs(ad)do
local x,y,z,r=p[1],p[2],p[3],p[4]
local any=false
for _,k in ipairs({"ice","frozen"})do
for _,a_ in ipairs(mine[k])do
local o=a_.o
if o~=nil and a_.solid and math.abs(o.oPosX-x)<200+r and math.abs(o.oPosZ-z)<200+r then
any=true
end
end
end
if any then
I.hit_blocks(x,y,z,r+20,"fire",function(b,bh)return not aU[bh.kind]end)
end
end
end
local done={}
for _,p in ipairs(ad)do
if p[5]then
I.near("fire",p[1],p[2],p[3],p[4]+40,function(b)
if done[b]then return end
done[b]=true
if I.owns(b)then
if I.hit(b,"fire","flame")then G.stats.burnt=G.stats.burnt+1 end
elseif _G.id_bhvBobomb~=nil and obj_has_behavior_id(b,id_bhvBobomb)~=0 then
b.oBobombFuseLit=1
if(tonumber(b.oBobombFuseTimer)or 0)>140 then b.oBobombFuseTimer=140 end
end
end,{dy=p[4]+120,all=true})
end
end
end
G.fire_frame=ak
G.points=ad
G.FLOATS={CA=true,RI=true}
local function ae()
local fp=OF.forgeplay
local aT=fp~=nil and fp.poolsWet or nil
if type(aT)~="table"or next(aT)==nil then return end
local I=ix()
for a3,b in pairs(aT)do
if a3.activeFlags~=0 then
local x0,z0,x1,z1,bottom,top=b[1],b[2],b[3],b[4],b[5],b[6]
local cx,cz=(x0+x1)/2,(z0+z1)/2
if P(cx,cz)then
local r=math.sqrt((x1-x0)^2+(z1-z0)^2)/2
I.near("water",cx,(bottom+top)/2,cz,r,function(o,aL)
if o.oPosX<x0 or o.oPosX>x1 or o.oPosZ<z0 or o.oPosZ>z1 then return end
if o.oPosY>top or o.oPosY<bottom-50 then return end
if aL.family=="water"then return end
if G.FLOATS[aL.body]then
local want=top-30
if o.oPosY<want then
local vy=math.min(14,(want-o.oPosY)*0.12+2)
if I.contact("water",o,aL,vy)then G.stats.floated=G.stats.floated+1 end
end
elseif I.contact("water",o,aL,-6)then
G.stats.sunk=G.stats.sunk+1
end
end,{dy=(top-bottom)/2+100})
end
end
end
end
G.water_frame=ae
local function al()
local bhv=_G.id_bhvTweester
if bhv==nil then return end
local o=obj_get_first_with_behavior_id(bhv)
local guard=0
local I=ix()
while o~=nil and guard<8 do
guard=guard+1
local scale=o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale.y or 0
if o.activeFlags~=0 and floor(tonumber(o.oAction)or 0)==1 and scale>0.4
and P(o.oPosX,o.oPosZ)then
local tx,ty,tz=o.oPosX,o.oPosY,o.oPosZ
local aM=G.TWISTER_REACH*math.min(1,scale)
I.near("wind",tx,ty+300,tz,aM,function(b,a0)
local dx,dz=b.oPosX-tx,b.oPosZ-tz
local d=math.sqrt(dx*dx+dz*dz)
if d<1 then d=1 end
local spin=22*(1-d/(aM+1))+6
local bo,bp=-dz/d*spin-dx/d*4,dx/d*spin-dz/d*4
I.contact("wind",b,a0,bo,bp)
if b.oPosY<ty+900 then I.contact("wind",b,a0,nil,nil,18)end
G.stats.spun=G.stats.spun+1
end,{dy=900})
end
o=obj_get_next_with_same_behavior_id(o)
end
end
G.wind_frame=al
function G.on_landing(e)
local bhv=_G.id_bhvDonutPlatform
if e==nil or bhv==nil then return end
local I=ix()
local d=obj_get_first_with_behavior_id(bhv)
local guard=0
while d~=nil and guard<64 do
guard=guard+1
if d.activeFlags~=0 and math.abs(d.oPosX-e.x)<170 and math.abs(d.oPosZ-e.z)<170
and d.oPosY<=e.y+20 and d.oPosY>e.y-320 and(tonumber(d.oGravity)or 0)==0 then
if I.owns(d)then
d.oGravity=-0.1
OF.util.optional("network_send_object",nil,d,true)
G.stats.donuts=G.stats.donuts+1
end
end
d=obj_get_next_with_same_behavior_id(d)
end
end
local function ax(m,o,s,aV)
return G.spike_touch_at(m.pos.x,m.pos.y,m.pos.z,o.oPosX,o.oPosY,o.oPosZ,s,aV)
end
function G.mario_frame(m)
if m==nil or m.playerIndex~=0 then return end
if mine.any and(#mine.spike>0 or#mine.oospike>0)then
local fh=OF.forgehaz
if fh~=nil and type(fh.hurt)=="function"and fh.may_hurt(m)then
for _,list in ipairs({mine.spike,mine.oospike})do
for _,aN in ipairs(list)do
local o=aN.o
if o~=nil and o.activeFlags~=0 and aN.solid and(aN.kind=="spike"or aD(aN))then
local s=select(2,fb.scale_of(o))
if ax(m,o,s,G.SPIKE_REACH*s)then
if fh.hurt(m,"hit",1,o.oPosX,o.oPosZ,"spike")then
G.stats.spiked=G.stats.spiked+1
end
return
end
end
end
end
end
end
local bi=OF.powerups
if fb.frame%2==0 and bi~=nil and type(bi.mega_on)=="function"and bi.mega_on()and next(fb.recs)~=nil then
local k=(bi.MEGA~=nil and bi.MEGA.scale)or 3
ix().hit_blocks(m.pos.x,m.pos.y+60*k,m.pos.z,45*k,"crush")
end
end
function G.on_onoff(e)
if e~=nil and e.channel~=nil and e.channel~=0 then return end
R()
local m=gMarioStates[0]
if m==nil then return end
for _,bj in ipairs(mine.oospike)do
local o=bj.o
if o~=nil and o.activeFlags~=0 and(o.oPosX-m.pos.x)^2+(o.oPosZ-m.pos.z)^2<3000*3000 then
fb.sound("fe_spike",o.oPosX,o.oPosY,o.oPosZ,0.9)
return
end
end
end
function G.frame_tick()
local f=fb.frame
aq()
av()
if f%G.FIRE_EVERY==1 then ak()end
if f%G.WATER_EVERY==2 then ae()end
if f%G.WIND_EVERY==1 then al()end
if f%G.LIST_EVERY==3 then R()end
end
hook_event(HOOK_UPDATE,function()G.frame_tick()end,{group="FREE",lend="of_forgereact.lua"})
hook_event(HOOK_MARIO_UPDATE,function(m)G.mario_frame(m)end,{group="FREE",lend="of_forgereact.lua"})
hook_event(HOOK_ON_LEVEL_INIT,function()
for id in pairs(O)do O[id]=nil end
mine.at=-99
end,{group="FREE",lend="of_forgereact.lua"})
G.ROWS={
{key="feice",name="Ice Block",kind="ice",model="fe_ice",tags="ice frozen slippery melt",
help="slippery to stand on; fire melts it, a blast or a Thwomp shatters it"},
{key="fefrozen",name="Frozen Coin",kind="frozen",model="fe_ice",tags="ice frozen coin melt",
help="a coin in ice: melt it with fire, and the coin is free for whoever gets there first"},
{key="fespike",name="Spike Block",kind="spike",model="fe_spike",tags="spike trap hurt",
help="hurts whoever touches it, from any side"},
{key="feoospike",name="ON/OFF Spike Block",kind="oospike",model="fe_oosr_out",
tags="spike trap onoff switch red blue",
help="its spikes come out on ON (red band) or on OFF (blue band); in, it is a plain block",
variants={{name="spikes on ON",value=0},{name="spikes on OFF",value=1}}},
{key="fesand",name="Quicksand Block",kind="sand",model="fe_sand",tags="sand quicksand sink floor",
help="the game's quicksand on top: shallow slows you, sinking pulls you in, deep swallows you",
variants={{name="shallow",value=0},{name="sinking",value=1},{name="deep",value=2}}},
{key="fesandx",name="Instant Quicksand",kind="sand",model="fe_sandx",variant=3,
tags="sand quicksand instant sink swallow death trap floor",
help="the game's instant quicksand: whoever steps or lands on it is sucked in at once"},
{key="felava",name="Lava Block",kind="lava",model="fe_lava",tags="lava fire burn hot floor",
src="fire",help="burns whoever steps on it; melts ice next to it and lights a Bob-omb's fuse"},
}
function G.ghost_look()return{parts={}}end
function G.add_rows()
local S=OF.spawner
if S==nil or not OF.util.asks(S,"add_row")then return 0 end
local n=0
for _,r in ipairs(G.ROWS)do
local bhv=fb.BHV[r.kind]
local model=fb.model(r.model)
if bhv~=nil and model~=nil then
local row={key=r.key,name=r.name,bhv=bhv,model=model,square=true,snap=fb.CELL,
family="maker",tags=r.tags,body="BL",src=r.src,help=r.help,
variants=r.variants,variant=r.variant,on_take_down=G.forget_piece,ghost_look=G.ghost_look}
if S.add_row(row)then n=n+1 end
end
end
G.rowsAdded=n
return n
end
function G.forget_piece(o)
if o==nil then return end
local a1=U.token(o.oPosX,o.oPosY,o.oPosZ)
if U.flags(a1)~=0 then U.ask(a1,"O")end
end
hook_event(HOOK_ON_MODS_LOADED,function()
if G.rowsAdded==nil then G.add_rows()end
local cat=OF.forgecat
if cat~=nil and type(cat.adopt)=="function"then
for _,r in ipairs(G.ROWS)do
local row=OF.spawner.find(r.key)
if row~=nil and row.family~=nil then cat.adopt(row)end
end
end
local I=OF.forgeix
if I~=nil and type(I.on)=="function"then
I.on("landing",G.on_landing,"forgereact")
I.on("onoff",G.on_onoff,"forgereact")
I.react("id_bhvBobomb","blast",ap)
I.react("id_bhvBobomb","fire",ab)
end
end,{group="FREE",lend="of_forgereact.lua"})
function G.ready()
return fb.BHV.ice~=nil and type(G.frame_tick)=="function"
end
