OF=OF or{}
OF.forgegizmo=OF.forgegizmo or{}
local fg=OF.forgegizmo
fg.io={
engine=function(name)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
return type(fn)=="function"and fn or nil
end,
play_file=function(file,at,volume)
local MP=OF.mappacks
if MP==nil or type(MP.play)~="function"then return false end
return MP.play(file,at,volume)
end,
package=function(name)return OF[name]end,
spawn_local=function(bhv,model,x,y,z)
if not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
local o=OF.slots.spawn_non_sync(bhv,model,x,y,z,nil)
if OF.util.asks(OF.slots,"keep_through_round")then OF.slots.keep_through_round(o)end
return o
end,
set_model=function(o,id)
if OF.util.asks(OF.slots,"set_model")then OF.slots.set_model(o,id)else obj_set_model_extended(o,id)end
end,
alive=function(o)return OF.util.alive(o)end,
id_of=function(o)return math.floor(tonumber(o.oSyncID)or 0)end,
props=function(o,dg,cs)
local dN=OF.forgeprops
if dN==nil or type(dN.watch)~="function"then return nil end
return dN.watch(o,dg,cs)
end,
soc_build=function()return OF.spawner.soc_build(fg.io.engine("load_static_object_collision"))end,
ix=function()return OF.forgeix end,
line_riding=function(o)return OF.spawner.line_riding(o)end,
line_place=function(o)return OF.spawner.line_place(o)end,
line_pose_of=function(o,at)return OF.spawner.line_pose_of(o,at)end,
p_left=function()
local FB=OF.forgemaker
return FB~=nil and type(FB.p_left)=="function"and FB.p_left()or 0
end,
maker_event=function()
local fs=OF.forgestate
return fs~=nil and type(fs.event)=="function"and fs.event()or nil
end,
psw_frames=function()return(OF.forgemaker or{}).PSW_FRAMES or 300 end,
}
local floor,eb,ct,ad,ah,pi=math.floor,math.abs,math.sqrt,math.sin,math.cos,math.pi
local function engine(name)return fg.io.engine(name)end
local function aj(value,flag)
if value==nil or flag==nil or flag==0 then return false end
return floor(value/flag)%2==1
end
local function ak(value,flag)
if flag==nil or flag==0 then return value end
value=value or 0
if aj(value,flag)then return value end
return value+flag
end
local function at_load(name,...)
local fn=engine(name)
if fn==nil then return nil end
local ok,a,b=pcall(fn,...)
if not ok then return nil end
return a,b
end
local function b1(list,cu,loop,name)
if fg.io.hook~=nil then return fg.io.hook(list,cu,loop,name)end
return at_load("hook_behavior",nil,list,false,cu,loop,name)
end
local a2,aM=engine("get_network_area_timer"),engine("get_global_timer")
local aN=engine("obj_scale_xyz")
local function bA()return a2~=nil and floor(a2()or 0)or 0 end
local function bM()return aM~=nil and(aM()or 0)or 0 end
local function a3(a)return floor(a)%0x10000 end
local function aO(a)return(a or 0)*pi/0x8000 end
fg.CELL=200.0
fg.HALF=fg.CELL/2
fg.CLAW_HEAD=96.0
fg.CLAW_CABLE=100.0
fg.CLAW_MOUNT=24.0
fg.ICICLE_LEN=170.0
fg.CANNON_MUZZLE=150.0
fg.BALL_R=46.0
fg.VINES={3,5,8}
fg.CLAW_REACH=92
fg.CLAW_AGAIN=24
fg.CLAW_TAKE=170
fg.HIT_EVERY=2
fg.SCAN=30
fg.ICE_SHAKE=18
fg.ICE_FALL_MOST=90
fg.ICE_UNDER=150
fg.ICE_SEE=2600
fg.ICE_REGROW=12
fg.WARN=90
fg.FAR=6000
fg.MODELS={
claw="of_fg_claw_geo",clawmount="of_fg_clawmount_geo",clawcable="of_fg_clawcable_geo",
clawopen="of_fg_clawopen_geo",clawshut="of_fg_clawshut_geo",
icicle="of_fg_icicle_geo",icemount="of_fg_icemount_geo",icebody="of_fg_icebody_geo",
iceshard="of_fg_iceshard_geo",
cannon="of_fg_cannon_geo",cannonbase="of_fg_cannonbase_geo",barrel="of_fg_barrel_geo",
ball="of_fg_ball_geo",
vine3="of_fg_vine3_geo",vine5="of_fg_vine5_geo",vine8="of_fg_vine8_geo",
vine3b="of_fg_vine3b_geo",vine5b="of_fg_vine5b_geo",vine8b="of_fg_vine8b_geo",
vineroot="of_fg_vineroot_geo",vinetip="of_fg_vinetip_geo",
timed="of_fg_timed_geo",timedg="of_fg_timedg_geo",timedi="of_fg_timedi_geo",
timedig="of_fg_timedig_geo",
}
fg.COLS={block="of_fg_block_col"}
fg.SOUNDS={grab="sound/of_fg_grab.ogg",shatter="sound/of_fg_shatter.ogg"}
local bb={}
function fg.model(key)
local id=bb[key]
if id~=nil then return id or nil end
local name=fg.MODELS[key]
local got=name~=nil and at_load("smlua_model_util_get_id",name)or nil
if type(got)~="number"or(E_MODEL_ERROR_MODEL~=nil and got==E_MODEL_ERROR_MODEL)then got=false end
bb[key]=got
return got or nil
end
local br={}
function fg.col(key)
local c=br[key]
if c~=nil then return c or nil end
c=at_load("smlua_collision_util_get",fg.COLS[key])or false
br[key]=c
return c or nil
end
local ap={}
function fg.sound(key,x,y,z,volume)
if fg.SOUNDS[key]==nil then return false end
local t=bM()
if ap[key]~=nil and t-ap[key]<4 and t>=ap[key]then return false end
ap[key]=t
return fg.io.play_file(fg.SOUNDS[key],{x=x or 0,y=y or 0,z=z or 0},volume or 1.0)
end
local function aP(file,key,x,y,z,volume)
local mod=fg.io.package(file)
if mod~=nil and type(mod.sound)=="function"then return mod.sound(key,x,y,z,volume)end
return false
end
function fg.rotate(x,y,z,pitch,yaw,cv)
local cw,cV=ad(aO(pitch)),ah(aO(pitch))
local cx,cy=ad(aO(yaw)),ah(aO(yaw))
local sz,cz=ad(aO(cv)),ah(aO(cv))
return x*(cy*cz+cw*cx*sz)+y*(-cy*sz+cw*cx*cz)+z*(cV*cx),
x*(cV*sz)+y*(cV*cz)-z*cw,
x*(-cx*cz+cw*cy*sz)+y*(cx*sz+cw*cy*cz)+z*(cV*cy)
end
local cA=fg.rotate
local function halfsecs(list,b2)
local out={}
for _,v in ipairs(list)do
local word=v==0 and b2 or((v%2==0)and string.format("%d s",v//2)or string.format("%.1f s",v/2))
out[#out+1]={v,word}
end
return out
end
local bB={id="oo",name="ON/OFF switch",def=0,
help="always, or only while the lobby's ON/OFF switch stands at ON or at OFF",
steps={{0,"Ignores it"},{1,"Only on ON"},{2,"Only on OFF"}}}
fg.SCHEMA={
claw={
{id="len",name="Cable",def=3,help="how far the jaws hang under the mount",
steps={{2,"2 blocks"},{3,"3 blocks"},{4,"4 blocks"},{5,"5 blocks"}}},
{id="drp",name="Lets go",def=0,help="when it drops what it holds (a player lets go with A)",
steps=halfsecs({0,6,12,20,40},"Never")},
},
icicle={
{id="rg",name="Grows back",def=6,help="how soon a fallen icicle is back",
steps=halfsecs({0,4,6,10,20},"Never")},
},
cannon={
{id="aim",name="Aims",def=2,help="eight ways round, in the plane it faces",
steps={{0,"Up"},{1,"Up ahead"},{2,"Ahead"},{3,"Down ahead"},{4,"Down"},
{5,"Down behind"},{6,"Behind"},{7,"Up behind"}}},
{id="dly",name="Fires every",def=3,help="the time between two balls",
steps={{2,"2 s"},{3,"3 s"},{4,"4 s"},{6,"6 s"}}},
{id="spd",name="Ball speed",def=2,help="how fast a ball flies",
steps={{1,"Slow"},{2,"Medium"},{3,"Fast"}}},
{id="rng",name="Range",def=20,help="how far a ball flies (a wall stops it sooner)",
steps={{10,"10 blocks"},{20,"20 blocks"},{30,"30 blocks"}}},
{id="ph",name="Start delay",def=0,help="set two cannons apart",
steps=halfsecs({0,1,2,3,4,6},"None")},
bB,
},
timed={
{id="lst",name="Lasts",def=0,help="how long after the P switch is pressed",
steps={{0,"As long as the P switch"},{10,"5 s"},{20,"10 s"},{30,"15 s"},{40,"20 s"}}},
},
}
local b3={}
local ab={}
fg.recs=ab
fg.BHV={}
local a4={}
fg.frame=0
fg.stats={grabs=0,holds=0,lets=0,rams=0,falls=0,shatters=0,shots=0,balls=0,
hits=0,blocks=0,throws=0,bounces=0,hurts=0}
local aT=0
local function bs(o)return floor(tonumber(o.oBehParams2ndByte)or 0)%0x100 end
local function O(o)
local a5=ab[floor(tonumber(o.oSyncID)or 0)]
if a5~=nil and a5.scaled and a5.bsx~=nil then return a5.bsx,a5.bsy end
local s=o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale or nil
local dh,di=s~=nil and(s.x or 1)or 1,s~=nil and(s.y or 1)or 1
if a5~=nil then a5.bsx,a5.bsy=dh,di end
return dh,di
end
local function cW(o,cB,kx,ky,kz)
local cX,dj=O(o)
local s=o.header.gfx.scale
if kx==1 and ky==1 and kz==1 then
if cB.scaled then s.x,s.y,s.z=cX,dj,cX end
cB.scaled=false
return
end
cB.scaled=true
s.x,s.y,s.z=cX*kx,dj*ky,cX*kz
end
local function aH()return GRAPH_RENDER_INVISIBLE or 0x10 end
local function aA(o,on)
local a0=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if a0==nil then return end
local has=aj(a0.flags or 0,aH())
if on and not has then a0.flags=(a0.flags or 0)+aH()end
if not on and has then a0.flags=a0.flags-aH()end
end
local function aq(o,c2,key)
if c2.modelKey==key then return end
local id=fg.model(key)
if id==nil then return end
fg.io.set_model(o,id)
c2.modelKey=key
end
local function c8(o,x,y,z)
local yaw=aO(o.oFaceAngleYaw)
local dx,dz=x-o.oPosX,z-o.oPosZ
local s,c=ad(yaw),ah(yaw)
return dx*c-dz*s,y-o.oPosY,dx*s+dz*c
end
local function aB(bN)
if bN.soc~=nil and fg.io.alive(bN.soc)then at_load("remove_static_object_collision",bN.soc)end
bN.soc,bN.socOn=nil,nil
end
local function bd(o,X,cC,on)
local x,y,z,yaw=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw
local dl,dm=O(o)
if X.soc~=nil and(not fg.io.alive(X.soc)or X.sx~=x or X.sy~=y or X.sz~=z
or X.syaw~=yaw or X.sscale~=dl or X.sscaleY~=dm)then
aB(X)
end
if X.soc==nil then
if not on then return end
local col=fg.col(cC)
if col==nil then return end
o.collisionData=col
X.soc=fg.io.soc_build()
X.socOn=true
X.sx,X.sy,X.sz,X.syaw,X.sscale,X.sscaleY=x,y,z,yaw,dl,dm
end
if X.soc~=nil and X.socOn~=on then
at_load("toggle_static_object_collision",X.soc,on)
X.socOn=on
end
end
local function ay(o,kind)
local id=fg.io.id_of(o)
if id==0 then return nil end
local ai=ab[id]
if ai==nil or ai.kind~=kind then
ai={kind=kind,id=id,state=0,squash=0}
ab[id]=ai
end
ai.o=o
ai.byte=bs(o)
ai.seen=fg.frame
local bf=fg.SCHEMA[kind]
if bf~=nil then
local cd=fg.io.props(o,ai,bf)
if cd~=nil then
ai.fresh=cd
elseif ai.props==nil then
ai.props={}
for _,s in ipairs(bf)do ai.props[s.id]=s.def end
ai.fresh=true
else
ai.fresh=false
end
else
ai.props=ai.props or b3
end
return ai
end
function fg.kind_of(o)
if o==nil or type(obj_has_behavior_id)~="function"then return nil end
for bhv,kind in pairs(a4)do
if obj_has_behavior_id(o,bhv)~=0 then return kind end
end
return nil
end
local function cD(m)return aj(m.action or 0,ACT_FLAG_AIR or 0x800)end
local function bn(fn)
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local np=gNetworkPlayers[i]
if m~=nil and np~=nil and np.connected and m.marioObj~=nil and(i==0 or np.currAreaSyncValid~=false)then
if fn(m,i)then return end
end
end
end
local function ag(x,y,z,r)
local L=gLakituState
local c=L~=nil and L.pos or nil
if c==nil then return true end
return(c.x-x)^2+(c.y-y)^2+(c.z-z)^2<r*r
end
local function near(o,cY)
local r=fg.FAR+(cY or 0)
if ag(o.oPosX,o.oPosY,o.oPosZ,r)then return true end
local m=gMarioStates[0]
return m~=nil and(m.pos.x-o.oPosX)^2+(m.pos.z-o.oPosZ)^2<r*r
end
local function b4(o)
if o==nil then return end
o.oFlags=ak(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oIntangibleTimer=-1
o.oInteractType=0
o.oOpacity=255
end
local function aC(ce,cE,k)
return k~=nil and k.activeFlags~=0 and ce.kidTag~=nil and ce.kidTag[cE]~=nil
and k.oAction==ce.kidTag[cE]and k.oBehParams==ce.id
end
fg.kid_ours=aC
local function b5(o)
local aU=ab[floor(tonumber(o.oBehParams)or-1)]
local bC=floor(tonumber(o.oBehParams2ndByte)or 0)
if aU==nil or aU.kidTag==nil or aU.kidTag[bC]~=o.oAction or fg.frame-(aU.seen or-99)>3 then
at_load("obj_mark_for_deletion",o)
if aU~=nil and aU.kidTag~=nil and aU.kidTag[bC]==o.oAction then
aU.kids[bC],aU.kidTag[bC]=nil,nil
end
end
end
fg.KID_BHV=b1(OBJ_LIST_DEFAULT or 4,b4,b5,"of fg part")
local function a6(ae,av,al,x,y,z)
ae.kids=ae.kids or{}
ae.kidTag=ae.kidTag or{}
ae.kidModel=ae.kidModel or{}
ae.kidState=ae.kidState or{}
local k=ae.kids[av]
if k~=nil and not aC(ae,av,k)then
ae.kids[av],k=nil,nil
end
if k==nil then
local model=fg.model(al)
if model==nil or fg.KID_BHV==nil then return nil end
k=fg.io.spawn_local(fg.KID_BHV,model,x,y,z)
if k==nil then return nil end
aT=aT%0x7FFF0000+1
k.oBehParams=ae.id
k.oBehParams2ndByte=av
k.oAction=aT
ae.kids[av],ae.kidTag[av],ae.kidModel[av]=k,aT,al
ae.kidState[av]=nil
elseif ae.kidModel[av]~=al then
local model=fg.model(al)
if model~=nil then
fg.io.set_model(k,model)
ae.kidModel[av]=al
end
end
k.oPosX,k.oPosY,k.oPosZ=x,y,z
return k
end
local function U(c3,cF,k,hidden,cp,cG,cH)
local st=c3.kidState[cF]
if st==nil or st.k~=k then
st={k=k}
c3.kidState[cF]=st
end
if st.hidden~=hidden then
aA(k,hidden)
st.hidden=hidden
end
cG,cH=cG or cp,cH or cp
if cp~=nil and(st.sx~=cp or st.sy~=cG or st.sz~=cH)then
if aN~=nil then aN(k,cp,cG,cH)end
st.sx,st.sy,st.sz=cp,cG,cH
end
end
local function am(cf,b6)
local k=cf.kids~=nil and cf.kids[b6]or nil
if aC(cf,b6,k)then U(cf,b6,k,true)end
end
local function aI(cg)
for b7,k in pairs(cg.kids or{})do
if aC(cg,b7,k)then at_load("obj_mark_for_deletion",k)end
cg.kids[b7],cg.kidTag[b7]=nil,nil
end
end
local function R(k,pitch,yaw,c9)
k.oFaceAnglePitch,k.oFaceAngleYaw,k.oFaceAngleRoll=a3(pitch),a3(yaw),a3(c9)
end
local function bO(o)
o.oFlags=ak(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oIntangibleTimer=-1
end
local function bP(o)
o.oVelY=(o.oVelY or 0)-3
o.oPosX,o.oPosY,o.oPosZ=o.oPosX+(o.oVelX or 0),o.oPosY+o.oVelY,o.oPosZ+(o.oVelZ or 0)
o.oFaceAnglePitch=(o.oFaceAnglePitch+0x900)%0x10000
o.oFaceAngleRoll=(o.oFaceAngleRoll+0x700)%0x10000
if(o.oTimer or 0)>30 then at_load("obj_mark_for_deletion",o)end
end
fg.CHIP_BHV=b1(OBJ_LIST_UNIMPORTANT or 8,bO,bP,"of fg chip")
local function chips(b8,x,y,z,n,size,bQ)
local model=fg.model(b8)
if model==nil or fg.CHIP_BHV==nil then return end
if not ag(x,y,z,5000)then return end
for i=0,n-1 do
local a=i*2*pi/n+0.4
local c=fg.io.spawn_local(fg.CHIP_BHV,model,x+ad(a)*20,y+20,z+ah(a)*20)
if c~=nil then
c.oVelX,c.oVelZ,c.oVelY=ad(a)*bQ,ah(a)*bQ,14+(i%3)*5
c.oFaceAngleYaw=a3(a*0x8000/pi)
at_load("obj_scale",c,size*(0.7+(i%3)*0.2))
end
end
end
local function cI(m,cJ,fx,fz,why)
local FH=fg.io.package("forgehaz")
if FH==nil or type(FH.hurt)~="function"then return false end
if FH.hurt(m,"heavy",cJ or 2,fx,fz,why)then
fg.stats.hurts=fg.stats.hurts+1
return true
end
return false
end
local function bg(m)
local da=fg.io.package("forgehaz")
return da~=nil and type(da.may_hurt)=="function"and da.may_hurt(m)==true
end
local function bt(m,x,y,z,r)
local dx,dz=m.pos.x-x,m.pos.z-z
local reach=r+37
if dx*dx+dz*dz>reach*reach then return false end
local lo,hi=m.pos.y+37,m.pos.y+160-37
local dO=y<lo and lo or(y>hi and hi or y)
return dx*dx+dz*dz+(dO-y)^2<=reach*reach
end
fg.touches=bt
local function aw(dn,x,y,z,r,kind)
local ix=fg.io.ix()
local n=0
ix.near("hit",x,y,z,r+150,function(e)
local h=tonumber(e.hitboxHeight)or 100
local er=math.min(150,math.max(30,tonumber(e.hitboxRadius)or 50))
local ey=e.oPosY+(h>0 and h or 100)/2-(tonumber(e.hitboxDownOffset)or 0)
if(e.oPosX-x)^2+(ey-y)^2+(e.oPosZ-z)^2<(r+er)^2 and ix.hit(e,dn,kind)then n=n+1 end
end,{bodies=ix.ENEMY,dy=r+250})
fg.stats.hits=fg.stats.hits+n
return n
end
fg.hit_enemies=aw
local function b9(o,c4)
if not fg.io.line_riding(o)then
c4.tracked=false
return nil
end
local phase=fg.io.line_place(o)
c4.tracked=phase~=nil
return phase
end
fg.CLAW_G=4.0
fg.CLAW_DAMP_RIDDEN=0.997
fg.CLAW_DAMP_FREE=0.95
fg.CLAW_MOST=1.3
fg.CLAW_HEAD_UP=140
local function aD(o,af,as)
local lx,ly,lz=ad(as),-ah(af)*ah(as),ad(af)*ah(as)
local yaw=aO(o.oFaceAngleYaw or 0)
return lx*ah(yaw)+lz*ad(yaw),ly,-lx*ad(yaw)+lz*ah(yaw)
end
local function ax(o,p,ch)
local _,dP=O(o)
local L=(p.len or 3)*fg.CELL*dP
local dp,py,dq=o.oPosX,o.oPosY+L,o.oPosZ
local dx,dy,dz=aD(o,ch~=nil and ch.af or 0,ch~=nil and ch.as or 0)
return dp,py,dq,dp+dx*L,py+dy*L,dq+dz*L,L
end
fg.claw_points=ax
local function aV(o,T,L,aW)
T.af,T.as,T.wf,T.ws=T.af or 0,T.as or 0,T.wf or 0,T.ws or 0
local k=fg.CLAW_G/math.max(50,L)
T.wf=(T.wf-k*ad(T.af))*(aW and fg.CLAW_DAMP_RIDDEN or fg.CLAW_DAMP_FREE)
T.ws=(T.ws-k*ad(T.as))*(aW and fg.CLAW_DAMP_RIDDEN or fg.CLAW_DAMP_FREE)
T.af=math.max(-fg.CLAW_MOST,math.min(fg.CLAW_MOST,T.af+T.wf))
T.as=math.max(-fg.CLAW_MOST,math.min(fg.CLAW_MOST,T.as+T.ws))
if not aW and math.abs(T.af)<0.002 and math.abs(T.wf)<0.0005 then T.af,T.wf=0,0 end
if not aW and math.abs(T.as)<0.002 and math.abs(T.ws)<0.0005 then T.as,T.ws=0,0 end
end
local function bR(o,ci,L,dr,dt)
local yaw=aO(o.oFaceAngleYaw or 0)
local vf=dr*ad(yaw)+dt*ah(yaw)
local vs=dr*ah(yaw)-dt*ad(yaw)
ci.wf=(ci.wf or 0)+vf/math.max(50,L)
ci.ws=(ci.ws or 0)+vs/math.max(50,L)
end
local function bo(o,bu,L,x,y,z)
local dQ,py,dR=o.oPosX,o.oPosY+L,o.oPosZ
local yaw=aO(o.oFaceAngleYaw or 0)
local wx,dS,wz=(x-dQ)/L,(y-py)/L,(z-dR)/L
local dT=wx*ah(yaw)-wz*ad(yaw)
local dU=wx*ad(yaw)+wz*ah(yaw)
local as=math.asin(math.max(-1,math.min(1,dT)))
local af=math.atan(dU,math.max(0.01,-dS))
bu.wf,bu.ws=af-(bu.af or 0),as-(bu.as or 0)
bu.af,bu.as=af,as
end
local N={}
fg.clawOf=N
fg.clawAgain={}
local function bS(o,bT,p)
local dV=fg.io.ix()
local _,du=O(o)
local best,dv=nil,fg.CLAW_TAKE*fg.CLAW_TAKE
dV.near("claw",o.oPosX,o.oPosY,o.oPosZ,fg.CLAW_TAKE+200,function(x)
local hx=tonumber(x.oHomeX)or x.oPosX
local hy=tonumber(x.oHomeY)or x.oPosY
local hz=tonumber(x.oHomeZ)or x.oPosZ
local d=(hx-o.oPosX)^2+(hz-o.oPosZ)^2
if d<dv and hy<o.oPosY+80*du and hy>o.oPosY-320*du then best,dv=x,d end
end,{all=true,dy=600})
if best==nil then
bT.held=nil
return
end
local id=floor(tonumber(best.oSyncID)or 0)
if bT.held==nil or bT.held.id~=id then
local h=tonumber(best.hitboxHeight)or 100
bT.held={id=id,o=best,hang=math.min(110,math.max(40,(h>0 and h or 100)*0.55))}
else
bT.held.o=best
end
end
local function bD(o)
local J=ay(o,"claw")
if J==nil then return end
local p=J.props
aA(o,true)
if not near(o,(p.len or 3)*fg.CELL)then
for s=0,2 do am(J,s)end
return
end
local _,_,_,dw,dA,dB,L=ax(o,p,J)
local aX=nil
for i=1,(MAX_PLAYERS or 16)-1 do
local mi=gMarioStates[i]
if mi~=nil and fg.ACT_CLAW~=nil and mi.action==fg.ACT_CLAW and N[i]==J.id then aX=mi end
end
if N[0]==J.id then
aV(o,J,L,true)
elseif aX~=nil then
local dx,dy,dz=aD(o,J.af or 0,J.as or 0)
bo(o,J,L,aX.pos.x-dx*fg.CLAW_HEAD_UP,aX.pos.y-dy*fg.CLAW_HEAD_UP,
aX.pos.z-dz*fg.CLAW_HEAD_UP)
else
aV(o,J,L,false)
end
local px,py,pz,gx,gy,gz=ax(o,p,J)
J.grip={x=gx,y=gy,z=gz,vx=gx-dw,vy=gy-dA,vz=gz-dB,a=J.af or 0}
local bU=(p.drp or 0)>0 and(p.drp*15)or nil
local bE=bU~=nil and bA()>=bU
if not bE and(J.scanAt==nil or fg.frame-J.scanAt>=fg.SCAN or J.fresh)then
J.scanAt=fg.frame
bS(o,J,p)
end
local h=J.held
if h~=nil and(bE or h.o==nil or h.o.activeFlags==0 or floor(tonumber(h.o.oSyncID)or 0)~=h.id)then
if bE and h.o~=nil and h.o.activeFlags~=0 then fg.stats.lets=fg.stats.lets+1 end
J.held,h=nil,nil
J.let=true
end
if h~=nil then
fg.io.ix().place(h.o,gx,gy-h.hang,gz)
h.o.oFaceAngleYaw=o.oFaceAngleYaw
fg.stats.holds=fg.stats.holds+1
end
local holding=h~=nil
for _,c in pairs(N)do
if c==J.id then holding=true end
end
local _,sy=O(o)
local yaw=o.oFaceAngleYaw or 0
local pitch=floor(-(J.af or 0)*0x8000/pi)
local cK=floor((J.as or 0)*0x8000/pi)
local cL=a6(J,0,"clawmount",px,py,pz)
if cL~=nil then
R(cL,0,yaw,0)
U(J,0,cL,false,sy)
end
local ca=math.max(10,L-fg.CLAW_HEAD*sy-fg.CLAW_MOUNT*sy)
local dW,my,dX=px,py-fg.CLAW_MOUNT*sy,pz
local cM=a6(J,1,"clawcable",dW,my,dX)
if cM~=nil then
R(cM,pitch,yaw,cK)
U(J,1,cM,false,sy,ca/fg.CLAW_CABLE,sy)
end
local ex,dY,ez=gx-(gx-px)*fg.CLAW_HEAD*sy/L,gy-(gy-py)*fg.CLAW_HEAD*sy/L,
gz-(gz-pz)*fg.CLAW_HEAD*sy/L
local cb=a6(J,2,holding and"clawshut"or"clawopen",ex,dY,ez)
if cb~=nil then
R(cb,pitch,yaw,cK)
U(J,2,cb,false,sy)
end
if holding~=J.wasHolding then
if holding then fg.sound("grab",gx,gy,gz,0.9)end
J.wasHolding=holding
end
local m=gMarioStates[0]
if m~=nil and h==nil and N[0]==nil and fg.ACT_CLAW~=nil and cD(m)
and fg.frame>=(fg.clawAgain[J.id]or-1)and m.action~=fg.ACT_CLAW then
local dZ,d_,d0=m.pos.x,m.pos.y+fg.CLAW_HEAD_UP,m.pos.z
local r=fg.CLAW_REACH*sy
if(dZ-gx)^2+(d_-gy)^2+(d0-gz)^2<r*r then
N[0]=J.id
fg.stats.grabs=fg.stats.grabs+1
bR(o,J,L,m.vel.x or 0,m.vel.z or 0)
set_mario_action(m,fg.ACT_CLAW,0)
fg.sound("grab",gx,gy,gz,1.0)
end
end
end
fg.handFit={}
local function az(m)
local i=m.playerIndex or 0
if i==0 then
local dC=N[0]~=nil and ab[N[0]]or nil
return dC
end
local cj,dD=nil,500*500
for _,r in pairs(ab)do
if r.kind=="claw"and r.grip~=nil and fg.frame-(r.seen or 0)<3 then
local d=(r.grip.x-m.pos.x)^2+(r.grip.y-m.pos.y-150)^2+(r.grip.z-m.pos.z)^2
if d<dD then cj,dD=r,d end
end
end
N[i]=cj~=nil and cj.id or nil
return cj
end
local function a7(m)
local cN=CHAR_ANIM_IDLE_HEAD_CENTER or CHAR_ANIM_FIRST_PERSON or 0xC3
if engine("set_character_animation")~=nil then set_character_animation(m,cN)
else at_load("set_mario_animation",m,cN)end
end
local function bh(m)
if m==nil then return 0 end
a7(m)
m.actionTimer=(m.actionTimer or 0)+1
if m.playerIndex~=0 then return 0 end
local aQ=az(m)
if aQ==nil or aQ.grip==nil or aQ.o==nil or not fg.io.alive(aQ.o)then
N[0]=nil
set_mario_action(m,ACT_FREEFALL,0)
return 0
end
local g=aQ.grip
local dx,dy,dz=aD(aQ.o,aQ.af or 0,aQ.as or 0)
m.pos.x,m.pos.y,m.pos.z=g.x+dx*fg.CLAW_HEAD_UP,g.y+dy*fg.CLAW_HEAD_UP,g.z+dz*fg.CLAW_HEAD_UP
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.y=aQ.o.oFaceAngleYaw or 0
m.peakHeight=m.pos.y
local c=m.controller
local bw=c~=nil and(c.buttonPressed or 0)or 0
local jump=aj(bw,A_BUTTON or 0x8000)
local cZ=aj(bw,Z_TRIG or 0x2000)
if(jump or cZ)and(m.actionTimer or 0)>6 then
N[0]=nil
fg.clawAgain[aQ.id]=fg.frame+fg.CLAW_AGAIN
fg.stats.lets=fg.stats.lets+1
set_mario_action(m,ACT_FREEFALL,0)
local vx,vz=g.vx,g.vz
local hs=ct(vx*vx+vz*vz)
if hs>2 then m.faceAngle.y=a3(math.atan(vx,vz)*0x8000/pi)end
m.forwardVel=hs
m.vel.x,m.vel.z=vx,vz
m.vel.y=(jump and 34 or 0)+g.vy
m.peakHeight=m.pos.y
fg.last={from=m.pos.y,at=fg.frame,hs=hs}
end
return 0
end
local function a8(m)
if fg.ACT_CLAW==nil or m.action~=fg.ACT_CLAW then return end
local i=m.playerIndex or 0
local aJ=az(m)
if aJ==nil or aJ.grip==nil or aJ.o==nil or not fg.io.alive(aJ.o)then return end
a7(m)
local g=aJ.grip
local bx=m.marioObj.header.gfx
local dx,dy,dz=aD(aJ.o,aJ.af or 0,aJ.as or 0)
bx.pos.x,bx.pos.y,bx.pos.z=g.x+dx*fg.CLAW_HEAD_UP,g.y+dy*fg.CLAW_HEAD_UP,g.z+dz*fg.CLAW_HEAD_UP
bx.angle.x=a3(floor(-(aJ.af or 0)*0x8000/pi))
bx.angle.y=a3(aJ.o.oFaceAngleYaw or 0)
bx.angle.z=a3(floor((aJ.as or 0)*0x8000/pi))
end
fg.claw_look=a8
fg.act_claw=bh
fg.ACT_CLAW=at_load("allocate_mario_action",
(ACT_GROUP_AIRBORNE or 0x080)|(ACT_FLAG_AIR or 0x800)|(ACT_FLAG_MOVING or 0x400))
if fg.ACT_CLAW~=nil then at_load("hook_mario_action",fg.ACT_CLAW,{every_frame=bh})end
local function bi(o)
local G=ay(o,"icicle")
if G==nil then return end
local p=G.props
aq(o,G,"icemount")
local sx,dE=O(o)
local ck=fg.ICICLE_LEN*dE
local now=fg.frame
local fixed=G.byte==1
if G.state==0 and not fixed then
bn(function(m)
local dy=o.oPosY-m.pos.y
if dy>0 and dy<fg.ICE_SEE and(m.pos.x-o.oPosX)^2+(m.pos.z-o.oPosZ)^2<(fg.ICE_UNDER*sx)^2 then
G.state,G.at=1,now
return true
end
return false
end)
elseif G.state==1 and now-G.at>=fg.ICE_SHAKE then
G.state,G.at,G.y,G.vy=2,now,o.oPosY,0
G.floorY=at_load("find_floor_height",o.oPosX,o.oPosY-ck,o.oPosZ)or-11000
fg.stats.falls=fg.stats.falls+1
elseif G.state==2 then
G.vy=math.max(-75,G.vy-4)
G.y=G.y+G.vy
if G.y-ck<=G.floorY or now-G.at>fg.ICE_FALL_MOST then
G.state,G.at=3,now
local ty=math.max(G.floorY,G.y-ck)
chips("iceshard",o.oPosX,ty,o.oPosZ,7,sx,7)
fg.sound("shatter",o.oPosX,ty,o.oPosZ,1.0)
fg.stats.shatters=fg.stats.shatters+1
end
elseif G.state==3 then
local rg=(p.rg or 6)*15
if rg>0 and now-G.at>=rg then
G.state,G.at=4,now
local FJ=fg.io.package("forgebounce")
if FJ~=nil and type(FJ.comeback_sound)=="function"then FJ.comeback_sound(o.oPosX,o.oPosY,o.oPosZ)end
end
elseif G.state==4 and now-G.at>=fg.ICE_REGROW then
G.state=0
end
local y=G.state==2 and G.y or o.oPosY
local bV,bW=o.oPosX,o.oPosZ
if G.state==1 then
bV=bV+ad(now*2.7)*5*sx
bW=bW+ah(now*3.1)*5*sx
end
local b=a6(G,0,"icebody",bV,y,bW)
if b~=nil then
R(b,0,o.oFaceAngleYaw or 0,0)
local k=1
if G.state==4 then
local db=fg.io.package("forgebounce")
k=(db~=nil and type(db.comeback_k)=="function")and db.comeback_k(now-G.at)
or math.max(0.05,(now-G.at)/fg.ICE_REGROW)
end
U(G,0,b,G.state==3,sx*k,dE*k,sx*k)
end
if G.state==3 or G.state==4 then return end
local bF=y-ck*0.8
local m=gMarioStates[0]
if m~=nil and bg(m)then
local mx,dF=m.pos.x-bV,m.pos.z-bW
local across=30*sx+37
if mx*mx+dF*dF<across*across and m.pos.y<y and m.pos.y+160>bF then
cI(m,G.state==2 and 2 or 1,bV,bW,"icicle")
if G.state==2 then
G.state,G.at=3,now
chips("iceshard",bV,bF,bW,7,sx,7)
fg.sound("shatter",bV,bF,bW,1.0)
end
end
end
if G.state==2 and(now+G.id)%fg.HIT_EVERY==0 then aw("hit",bV,bF,bW,60*sx,"icicle")end
end
fg.BALL_SPEED={[1]=18,[2]=28,[3]=40}
fg.SHOTS=4
local function aL(c5)
local a=(c5 or 2)*pi/4
return 0,ah(a),ad(a),floor((c5 or 2)*0x2000)
end
fg.aim_dir=aL
local function bX(o,p,ec,cq)
local _,d1=O(o)
local d2=O(o)
local yaw=o.oFaceAngleYaw or 0
local dG,dH,dI=o.oPosX,o.oPosY+fg.HALF*d1,o.oPosZ
if cq then
local x,y,z=fg.io.line_pose_of(o,ec)
if x~=nil then dG,dH,dI=x,y,z end
end
local d3,d4,d5=aL(p.aim)
local dJ,wy,dK=cA(d3,d4,d5,0,yaw,0)
local mz=fg.CANNON_MUZZLE*d2
return dG+dJ*mz,dH+wy*mz,dI+dK*mz,dJ,wy,dK
end
local function bj(o)
local aa=ay(o,"cannon")
if aa==nil then return end
local p=aa.props
local phase=b9(o,aa)
local bG=phase=="gone"
aA(o,bG)
aq(o,aa,"cannonbase")
if aa.tracked then
aB(aa)
local col=fg.col("block")
if col~=nil and not bG then
o.collisionData=col
if type(load_object_collision_model)=="function"then load_object_collision_model()end
end
else
bd(o,aa,"block",true)
end
if aa.fresh then aa.shots={}end
aa.shots=aa.shots or{}
local cr,d6=O(o)
local yaw=o.oFaceAngleYaw or 0
local ed,ee,ef,pitch=aL(p.aim)
local bY=near(o,(p.rng or 20)*fg.CELL)
local d7,d8,d9=o.oPosX,o.oPosY+fg.HALF*d6,o.oPosZ
local dc=a6(aa,0,"barrel",d7,d8,d9)
if dc~=nil then
R(dc,pitch,yaw,0)
U(aa,0,dc,bG or not bY,cr)
end
if not bY then
for s=1,fg.SHOTS do am(aa,s)end
return
end
local aY=math.max(30,(p.dly or 3)*30)
local speed=(fg.BALL_SPEED[p.spd or 2]or 28)*cr
local aE=(p.rng or 20)*fg.CELL
local cO=floor(aE/speed)
local T0=(p.ph or 0)*15
local t=bA()-T0
local dd,first=floor(t/aY),floor((t-cO)/aY)
local used={}
local m=gMarioStates[0]
local mine=fg.io.ix().owns(o)
for k=first,dd do
local bk=t-k*aY
local P=aa.shots[k]
if bk>=0 and bk<=cO and P==nil then
local on=true
if(p.oo or 0)==1 then on=fg.io.ix().onoff(0)elseif(p.oo or 0)==2 then on=not fg.io.ix().onoff(0)end
local cP,cQ,cR,dx,dy,dz=bX(o,p,k*aY+T0,aa.tracked)
local cc=aE
local bz=at_load("collision_find_surface_on_ray",cP,cQ,cR,dx*aE,dy*aE,dz*aE)
if bz~=nil and bz.surface~=nil and bz.hitPos~=nil then
cc=math.min(aE,ct((bz.hitPos.x-cP)^2+(bz.hitPos.y-cQ)^2+(bz.hitPos.z-cR)^2))
end
P={on=on and not bG,x=cP,y=cQ,z=cR,dx=dx,dy=dy,dz=dz,
life=math.max(1,floor(math.max(0,cc-fg.BALL_R)/speed)),wall=cc<aE}
aa.shots[k]=P
if P.on and bk<=1 then
aP("forgehaz","cannon",cP,cQ,cR,0.9)
fg.stats.shots=fg.stats.shots+1
local de=fg.io.package("forgehaz")
if de~=nil and type(de.fx)=="function"then de.fx(E_MODEL_SMOKE,cP+dx*30,cQ+dy*30,cR+dz*30,1.4,16,1)end
end
end
if P~=nil and P.on and not P.done and bk>=0 then
local bH=(k%fg.SHOTS)+1
local d=speed*math.min(bk,P.life)
local bZ,by,b_=P.x+P.dx*d,P.y+P.dy*d,P.z+P.dz*d
if bk>=P.life then
P.done=true
if P.wall and mine then
local n=fg.io.ix().hit_blocks(bZ+P.dx*60,by+P.dy*60,b_+P.dz*60,130,"blast")
n=n+fg.io.ix().touch("blast",bZ,by,b_,160,nil,"cannon")
fg.stats.blocks=fg.stats.blocks+n
end
local df=fg.io.package("forgehaz")
if df~=nil and type(df.fx)=="function"and ag(bZ,by,b_,5000)then
df.fx(E_MODEL_SMOKE,bZ,by,b_,1.8,18,2)
end
else
used[bH]=true
local b=a6(aa,bH,"ball",bZ,by,b_)
if b~=nil then
R(b,(bk*0x600)%0x10000,yaw,0)
U(aa,bH,b,false,cr)
end
fg.stats.balls=fg.stats.balls+1
if(fg.frame+bH)%fg.HIT_EVERY==0 then aw("hit",bZ,by,b_,fg.BALL_R*cr,"cannon")end
if m~=nil and bt(m,bZ,by,b_,fg.BALL_R*cr)then
local c_=m.pos.y>by+10*cr and(m.vel.y or 0)<0
if c_ then
set_mario_action(m,ACT_DOUBLE_JUMP or ACT_JUMP,0)
m.vel.y=46
P.stomped=true
elseif bg(m)then
cI(m,2,bZ-P.dx*80,b_-P.dz*80,"cannon")
end
end
end
end
end
for s=1,fg.SHOTS do
if not used[s]then am(aa,s)end
end
for k in pairs(aa.shots)do
if k<first-1 then aa.shots[k]=nil end
end
end
local function aS(o)
local n=fg.VINES[(bs(o)%#fg.VINES)+1]or 3
return n
end
local function b0(o)
o.oFlags=ak(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oInteractType=INTERACT_POLE or 0x40
o.hitboxRadius=80
o.hitboxHeight=aS(o)*fg.CELL
o.oIntangibleTimer=0
o.oDrawingDistance=20000
end
fg.VINE_MEET=30
fg.VINE_LOOK=15
local function aF(v)
local _,ea=O(v)
return v.oPosY+aS(v)*fg.CELL*ea
end
local function aZ(o,ao)
if ao.nbAt~=nil and fg.frame-ao.nbAt<fg.VINE_LOOK and ao.nbX==o.oPosX and ao.nbY==o.oPosY
and ao.nbZ==o.oPosZ then
return ao.below,ao.above,ao.stackH
end
ao.nbAt,ao.nbX,ao.nbY,ao.nbZ=fg.frame,o.oPosX,o.oPosY,o.oPosZ
local a9={}
for _,r in pairs(ab)do
if r.kind=="vine"and r.o~=nil and r.o.activeFlags~=0 and fg.frame-(r.seen or-99)<30 then
a9[#a9+1]=r.o
end
end
local function aK(lo,hi)
return math.abs(hi.oPosX-lo.oPosX)<fg.VINE_MEET and math.abs(hi.oPosZ-lo.oPosZ)<fg.VINE_MEET
and math.abs(hi.oPosY-aF(lo))<fg.VINE_MEET
end
local bI,bJ=false,false
for _,v in ipairs(a9)do
if v~=o and aK(v,o)then bI=true end
if v~=o and aK(o,v)then bJ=true end
end
local h,cS,guard=aF(o)-o.oPosY,o,0
while guard<16 do
guard=guard+1
local cl=nil
for _,v in ipairs(a9)do
if v~=cS and aK(cS,v)then cl=v break end
end
if cl==nil then break end
h=aF(cl)-o.oPosY
cS=cl
end
ao.below,ao.above,ao.stackH=bI,bJ,h
return bI,bJ,h
end
local function bK(o)
local a_=ay(o,"vine")
if a_==nil then return end
local n=aS(o)
local ba,cm,cT=aZ(o,a_)
local bl=ba or cm
aq(o,a_,"vine"..n..(bl and"b"or""))
local _,dL=O(o)
if bl and not ba then
local k=a6(a_,0,"vineroot",o.oPosX,o.oPosY,o.oPosZ)
if k~=nil then R(k,0,o.oFaceAngleYaw or 0,0)U(a_,0,k,false,dL)end
else
am(a_,0)
end
if bl and not cm then
local k=a6(a_,1,"vinetip",o.oPosX,aF(o),o.oPosZ)
if k~=nil then R(k,0,o.oFaceAngleYaw or 0,0)U(a_,1,k,false,dL)end
else
am(a_,1)
end
local h=ba and 0 or cT
if ba then
o.oIntangibleTimer=-1
return
end
o.oIntangibleTimer=0
if o.hitboxHeight~=h then o.hitboxHeight=h end
if o.oInteractType~=(INTERACT_POLE or 0x40)then o.oInteractType=INTERACT_POLE or 0x40 end
at_load("bhv_pole_base_loop")
end
function fg.timed_left(p)
local c6=(p~=nil and p.lst or 0)*15
if c6<=0 then return fg.io.p_left()end
local e=fg.io.maker_event()
if e==nil or(e.pswEnd or 0)<=0 then return 0 end
local start=e.pswEnd-fg.io.psw_frames()
local now=bA()
if now<start-30 then return 0 end
return math.max(0,start+c6-now)
end
local function bp(o)
local aR=ay(o,"timed")
if aR==nil then return end
local left=fg.timed_left(aR.props)
local c7=aR.byte==1
local solid=(left>0)~=c7
local warn=left>0 and left<=fg.WARN
local cn=solid
if warn and(floor(left/6)%2==0)then cn=not solid end
aq(o,aR,(c7 and"timedi"or"timed")..(cn and""or"g"))
bd(o,aR,"block",solid)
if warn and(aR.props==nil or(aR.props.lst or 0)>0)and floor(left/30)~=aR.tick then
aR.tick=floor(left/30)
if ag(o.oPosX,o.oPosY,o.oPosZ,2500)and(fg.tickAt or-9)~=fg.frame then
fg.tickAt=fg.frame
aP("forgebounce","tick",o.oPosX,o.oPosY,o.oPosZ,0.7)
end
end
aR.solid=solid
end
local function bL(o)
o.oFlags=ak(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oFlags=ak(o.oFlags,OBJ_FLAG_COMPUTE_DIST_TO_MARIO or 0x40)
o.oCollisionDistance=1200
o.oDrawingDistance=20000
end
local cU={claw=bD,icicle=bi,cannon=bj,
vine=bK,timed=bp}
local c0={claw=OBJ_LIST_DEFAULT or 8,vine=OBJ_LIST_POLELIKE or 10}
local c1={vine=b0}
for _,kind in ipairs({"claw","icicle","cannon","vine","timed"})do
local frame=cU[kind]
local bhv=b1(c0[kind]or OBJ_LIST_SURFACE or 9,c1[kind]or bL,
function(o)frame(o)end,"of fg "..kind)
fg.BHV[kind]=bhv
if bhv~=nil then a4[bhv]=kind end
end
function fg.update()
fg.frame=fg.frame+1
end
function fg.mario_update(m)
if m==nil or next(ab)==nil then return end
a8(m)
if m.playerIndex~=0 then return end
if N[0]~=nil and m.action~=fg.ACT_CLAW then
fg.clawAgain[N[0]]=fg.frame+fg.CLAW_AGAIN
N[0]=nil
end
end
function fg.forget()
for id in pairs(ab)do ab[id]=nil end
for i in pairs(N)do N[i]=nil end
fg.clawAgain,fg.handFit,fg.drawnAt={},{},{}
end
fg.soc_drop,fg.kids_drop=aB,aI
fg.ROWS={
{key="fgclaw",name="Swinging Claw",kind="claw",model="claw",body="TH",src="claw",
tags="claw crane hook swing grab hold carry",
help="swings on its cable and holds what is put under its jaws; jump into it to swing along, A lets go"},
{key="fgicicle",name="Icicle",kind="icicle",model="icicle",body="TH",src="hit",
tags="icicle ice fall drop trap winter",
help="the falling kind drops when somebody passes under it, bursts and grows back",
variants={{"falls when someone passes under",0,"icicle"},{"fixed: never falls",1,"icicle"}}},
{key="fgcannon",name="Ball Cannon",kind="cannon",model="cannon",body="TH",src="hit blast",
tags="cannon ball shoot fire aim track",
help="fires iron balls on its beat in one of eight directions; put it on a track and it fires as it rides"},
{key="fgvine",name="Vine",kind="vine",model="vine5",body="TH",
tags="vine climb pole plant beanstalk stack",
help="jump onto it and climb, the way you climb a pole",
variants={{"3 blocks tall",0,"vine3"},{"5 blocks tall",1,"vine5"},{"8 blocks tall",2,"vine8"}}},
{key="fgtimed",name="P Box",kind="timed",model="timed",body="BL",
tags="p box timed timer p switch block appear vanish blue",
help="solid while the P switch runs (or as long as set); the inverted one is gone for that while",
variants={{"there while the P switch runs",0,"timed"},{"inverted: gone while the P switch runs",1,"timedi"}}},
}
hook_event(HOOK_UPDATE,fg.update,{group="FREE",lend="of_forgegizmo.lua"})
hook_event(HOOK_MARIO_UPDATE,fg.mario_update,{group="FREE",lend="of_forgegizmo.lua"})
do
local a1=0
local bq=function(dM)aI(dM)end
hook_event(HOOK_UPDATE,function()
a1=a1+1
if a1%((OF.spawner or{}).SOC_SWEEP_EVERY or 6)~=0 then return end
if OF.util.asks(OF.spawner,"soc_sweep")then OF.spawner.soc_sweep(ab,bq)end
end,{group="FREE",lend="of_forgegizmo.lua"})
end
hook_event(HOOK_ON_LEVEL_INIT,function()fg.forget()end,{group="FREE",lend="of_forgegizmo.lua"})
hook_event(HOOK_ON_OBJECT_UNLOAD,function(o)
if o==nil then return end
local id=floor(tonumber(o.oSyncID)or 0)
local co=id~=0 and ab[id]or nil
if co~=nil and co.o~=nil and fg.kind_of(o)~=nil then
aB(co)
aI(co)
ab[id]=nil
end
end,{group="FREE",lend="of_forgegizmo.lua"})
function fg.ghost_look(entry)
local kind=entry~=nil and fg.KIND_OF~=nil and fg.KIND_OF[entry.key]or nil
if kind==nil then return nil end
local p={}
for _,sc in ipairs(fg.SCHEMA[kind]or{})do p[sc.id]=sc.def end
local function m(key)return function()return fg.model(key)end end
if kind=="claw"then
local L=(p.len or 3)*fg.CELL
return{model=E_MODEL_NONE,parts={
{model=m("clawmount"),y=L},
{model=m("clawcable"),y=L-fg.CLAW_MOUNT,
scaleY=math.max(10,L-fg.CLAW_HEAD-fg.CLAW_MOUNT)/fg.CLAW_CABLE},
{model=m("clawopen"),y=fg.CLAW_HEAD},
}}
elseif kind=="icicle"then
return{model=fg.model("icemount"),parts={{model=m("icebody")}}}
elseif kind=="cannon"then
local _,_,_,pitch=aL(p.aim)
return{model=fg.model("cannonbase"),parts={{model=m("barrel"),y=fg.HALF,pitch=pitch}}}
end
return{parts={}}
end
function fg.add_rows()
local S=OF.spawner
if S==nil or not OF.util.asks(S,"add_row")then return 0 end
local n=0
for _,r in ipairs(fg.ROWS)do
local bhv=fg.BHV[r.kind]
local model=fg.model(r.model)
if bhv~=nil and model~=nil then
local variants=nil
if r.variants~=nil then
variants={}
for _,v in ipairs(r.variants)do
variants[#variants+1]={name=v[1],value=v[2],model=fg.model(v[3])or model}
end
end
local row={key=r.key,name=r.name,bhv=bhv,model=model,square=true,snap=fg.CELL,
family="gizmos",tags=r.tags,body=r.body,src=r.src,ix=r.ix,help=r.help,variants=variants,
props=fg.SCHEMA[r.kind],ghost_look=fg.ghost_look}
fg.KIND_OF=fg.KIND_OF or{}
fg.KIND_OF[r.key]=r.kind
if S.add_row(row)then n=n+1 end
end
end
fg.rowsAdded=n
return n
end
hook_event(HOOK_ON_MODS_LOADED,function()
if fg.rowsAdded==nil then fg.add_rows()end
local cat=OF.forgecat
if cat~=nil and type(cat.adopt)=="function"then
for _,r in ipairs(fg.ROWS)do
local row=OF.spawner.find(r.key)
if row~=nil and row.family~=nil then cat.adopt(row)end
end
end
end,{group="FREE",lend="of_forgegizmo.lua"})
function fg.census()
local out={}
for id,aG in pairs(ab)do
if aG.o~=nil and fg.io.alive(aG.o)and fg.frame-(aG.seen or 0)<5 then
out[#out+1]={id=id,kind=aG.kind,state=aG.state,grip=aG.grip,tip=aG.tip,
held=aG.held~=nil and aG.held.id or nil,active=aG.active,solid=aG.solid,
tracked=aG.tracked}
end
end
table.sort(out,function(a,b)return a.id<b.id end)
return out
end
function fg.ready()
return fg.BHV.claw~=nil and type(fg.claw_points)=="function"
end
