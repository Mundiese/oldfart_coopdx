OF=OF or{}
OF.forgehaz=OF.forgehaz or{}
local fh=OF.forgehaz
fh.io={
engine=function(name)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
return type(fn)=="function"and fn or nil
end,
world_sound=function(name,x,y,z)return OF.util.world_sound(name,x,y,z)end,
play_file=function(file,at,volume)
local MP=OF.mappacks
if MP==nil or type(MP.play)~="function"then return false end
return MP.play(file,at,volume)
end,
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
id_of=function(o)return OF.spawner.ident(o)end,
props=function(o,cW,b0)
local cB=OF.forgeprops
if cB==nil then return nil end
return cB.watch(o,cW,b0)
end,
soc_build=function()return OF.spawner.soc_build(fh.io.engine("load_static_object_collision"))end,
line_place=function(o)
local S=OF.spawner
return S.line_riding(o)==true and S.line_place(o)or nil
end,
line_pose=function(o)
local S=OF.spawner
if S~=nil and type(S.line_pose)=="function"then return S.line_pose(o)end
return nil
end,
onoff=function()return OF.forgeix.onoff(0)end,
run_time=function(t,dp)return OF.forgeix.run_time(t,dp)end,
editing=function()return OF.forge~=nil and OF.forge.open==true end,
god=function()
local ch=OF.cheats
return ch~=nil and type(ch.is_on)=="function"
and((type(ch.god_on)=="function"and ch.god_on())or ch.is_on("godmode")or ch.is_on("noclip"))
end,
set_alight=function(m)
local dq=OF.powerups
return dq~=nil and type(dq.set_alight)=="function"and dq.set_alight(m)==true
end,
wound=function(m,n)
local dr=OF.powerups
if dr==nil or type(dr.wound)~="function"then return false end
dr.wound(m,n)
return true
end,
ix=function()return OF.forgeix end,
fires=function(o,k,x,y,z,yaw,cs)
return OF.util.asks(OF.forgewithin,"fires")and OF.forgewithin.fires(o,k,x,y,z,yaw,cs)
end,
send_pop=function(id,k)
local data={ofp=fh.PACKET_POP,id=id,k=k}
if OF.util.asks(OF.spawner,"mover_stamp_room")then data=OF.spawner.mover_stamp_room(data)end
OF.util.send_all(data)
end,
in_my_room=function(data)
return not OF.util.asks(OF.spawner,"mover_in_my_room")or OF.spawner.mover_in_my_room(data)
end,
riding=function(m)return OF.util.asks(OF.rides,"riding")and OF.rides.riding(m)end,
}
local floor,aJ,aY,aZ,pi=math.floor,math.sin,math.cos,math.sqrt,math.pi
fh.CELL=200.0
fh.FLAME_STEP=75.0
fh.BALL_R=95.0
fh.BLASTER_H=200.0
fh.MUZZLE_Y=100.0
fh.SAW_R=100.0
fh.SAW_BITE=6.0
fh.BUMPER_R=110.0
fh.BUMPER_H=150.0
fh.LENGTHS={3,4,5,6,8,10,12}
fh.REACHES={3,4,5,6}
fh.TRACKS={2,4,6,8,10,12}
fh.FAR=7000
fh.FLAME_GROW=2
fh.FLAME_R=10*fh.FLAME_GROW
fh.FLAME_HIT=30+fh.FLAME_R
fh.FLAME_DROP=fh.FLAME_R
fh.SPIKE_HIT=fh.BALL_R+30
fh.MARIO_R,fh.MARIO_H=37,160
fh.MUZZLE_Z=132
fh.NEAR_FIRE=3000
fh.SHOTS=6
fh.BULLET_HIT=70
fh.BURN_AGAIN=45
fh.PACKET_POP="fhpop"
fh.MODELS={
pivot="of_fh_pivot_geo",firebar="of_fh_firebar_geo",anchor="of_fh_anchor_geo",
spike="of_fh_spike_geo",blaster="of_fh_blaster_geo",bullet="of_fh_bullet_geo",
saw="of_fh_saw_geo",
sawpost="of_fh_sawpost_geo",bumper="of_fh_bumper_geo",
flm3_0="of_fh_flm3_0_geo",flm3_1="of_fh_flm3_1_geo",flm4_0="of_fh_flm4_0_geo",
flm4_1="of_fh_flm4_1_geo",flm5_0="of_fh_flm5_0_geo",flm5_1="of_fh_flm5_1_geo",
flm6_0="of_fh_flm6_0_geo",flm6_1="of_fh_flm6_1_geo",flm8_0="of_fh_flm8_0_geo",
flm8_1="of_fh_flm8_1_geo",flm10_0="of_fh_flm10_0_geo",flm10_1="of_fh_flm10_1_geo",
flm12_0="of_fh_flm12_0_geo",flm12_1="of_fh_flm12_1_geo",
sball3="of_fh_sball3_geo",sball4="of_fh_sball4_geo",sball5="of_fh_sball5_geo",
sball6="of_fh_sball6_geo",
track2="of_fh_track2_geo",track4="of_fh_track4_geo",track6="of_fh_track6_geo",
track8="of_fh_track8_geo",track10="of_fh_track10_geo",track12="of_fh_track12_geo",
}
fh.COLS={block="of_fb_block_col",blaster="of_fh_blaster_col"}
fh.SOUNDS={
burn="sound/of_fh_burn.ogg",clank="sound/of_fh_clank.ogg",
boom="sound/of_fh_boom.ogg",zap="sound/of_fh_zap.ogg",buzz="sound/of_fh_buzz.ogg",
}
local function at_load(name,...)
local fn=fh.io.engine(name)
if fn==nil then return nil end
local ok,a,b=pcall(fn,...)
if not ok then return nil end
return a,b
end
local function engine(name)return fh.io.engine(name)end
local function O(value,flag)
if value==nil or flag==nil or flag==0 then return false end
return floor(value/flag)%2==1
end
local function aE(value,flag)
if flag==nil or flag==0 then return value end
value=value or 0
if O(value,flag)then return value end
return value+flag
end
local function bE(list,b1,loop,name)
if fh.io.hook~=nil then return fh.io.hook(list,b1,loop,name)end
return at_load("hook_behavior",nil,list,false,b1,loop,name)
end
local aS,aA=engine("get_network_area_timer"),engine("get_global_timer")
local cM,aB=engine("obj_scale"),engine("obj_scale_xyz")
local function aK()
return aS~=nil and(aS()or 0)or 0
end
local function G()
return aA~=nil and(aA()or 0)or 0
end
local function ap(a)return a*pi/0x8000 end
local function aT(a)
a=floor(a)%0x10000
return a>=0x8000 and a-0x10000 or a
end
local a_={}
function fh.model(key)
if key=="vflame"then return E_MODEL_RED_FLAME end
local id=a_[key]
if id~=nil then return id or nil end
local name=fh.MODELS[key]
local got=name~=nil and at_load("smlua_model_util_get_id",name)or nil
if type(got)~="number"or(E_MODEL_ERROR_MODEL~=nil and got==E_MODEL_ERROR_MODEL)then got=false end
a_[key]=got
return got or nil
end
local bf={}
function fh.col(key)
local c=bf[key]
if c~=nil then return c or nil end
c=at_load("smlua_collision_util_get",fh.COLS[key])or false
bf[key]=c
return c or nil
end
local ae={}
fh.VANILLA={cannon="SOUND_OBJ_POUNDING_CANNON",boing="SOUND_ACTION_BOUNCE_OFF_OBJECT"}
function fh.sound(key,x,y,z,volume)
if fh.VANILLA[key]~=nil then return fh.io.world_sound(fh.VANILLA[key],x,y,z)end
if fh.SOUNDS[key]==nil then return false end
local t=G()
if ae[key]~=nil and t-ae[key]<4 and t>=ae[key]then return false end
ae[key]=t
return fh.io.play_file(fh.SOUNDS[key],{x=x or 0,y=y or 0,z=z or 0},volume or 1.0)
end
function fh.rotate(x,y,z,pitch,yaw,b2)
local b3,cx=aJ(ap(pitch)),aY(ap(pitch))
local sy,cy=aJ(ap(yaw)),aY(ap(yaw))
local sz,cz=aJ(ap(b2)),aY(ap(b2))
return x*(cy*cz+b3*sy*sz)+y*(-cy*sz+b3*sy*cz)+z*(cx*sy),
x*(cx*sz)+y*(cx*cz)-z*b3,
x*(-sy*cz+b3*cy*sz)+y*(sy*sz+b3*cy*cz)+z*(cx*cy)
end
local function aF(o)
local s=o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale or nil
return s~=nil and(s.x or 1)or 1,s~=nil and(s.y or 1)or 1
end
local function ay()return GRAPH_RENDER_INVISIBLE or 0x10 end
local function aw(o,on)
if o==nil then return end
local aP=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if aP==nil then return end
local has=O(aP.flags or 0,ay())
if on and not has then aP.flags=(aP.flags or 0)+ay()end
if not on and has then aP.flags=aP.flags-ay()end
end
local function degrees(n,step)
local out={}
for i=0,n-1 do out[#out+1]={i,tostring(i*step).." degrees"}end
return out
end
local function halfsecs(list,bF)
local out={}
for _,v in ipairs(list)do
local word=v==0 and bF or((v%2==0)and string.format("%.0f s",v/2)or string.format("%.1f s",v/2))
out[#out+1]={v,word}
end
return out
end
local bL={id="oo",name="ON/OFF switch",def=0,
help="always, or only while the lobby's ON/OFF switch stands at ON or at OFF",
steps={{0,"Ignores it"},{1,"Only on ON"},{2,"Only on OFF"}}}
local bk={id="oo",name="ON/OFF switch",def=0,
help="always moving, or moving only while the lobby's ON/OFF switch stands at ON or at OFF",
steps={{0,"Ignores it"},{1,"Moves on ON"},{2,"Moves on OFF"}}}
fh.SCHEMA={
firebar={
{id="len",name="Length",def=8,help="flames on each arm",
steps={{3,"3 flames"},{4,"4 flames"},{5,"5 flames"},{6,"6 flames"},{8,"8 flames"},
{10,"10 flames"},{12,"12 flames"},{14,"14 flames"},{16,"16 flames"}}},
{id="spd",name="Speed",def=2,help="how fast it turns",
steps={{1,"Slow"},{2,"Medium"},{3,"Fast"},{4,"Very fast"}}},
{id="dir",name="Turns",def=0,help="which way round",
steps={{0,"Clockwise"},{1,"Anticlockwise"}}},
{id="arm",name="Arms",def=1,help="arms spread evenly round the block",
steps={{1,"One"},{2,"Two"},{3,"Three"},{4,"Four"}}},
{id="pln",name="Plane",def=0,help="sweeping the floor, or wheeling up and over",
steps={{0,"Flat"},{1,"Upright"}}},
{id="ph",name="Start angle",def=0,help="where the arm stands when the clock starts - set two apart",
steps=degrees(24,15)},
bL,
},
spike={
{id="rch",name="Reach",def=4,help="the chain's length",
steps={{3,"3 blocks"},{4,"4 blocks"},{5,"5 blocks"},{6,"6 blocks"}}},
{id="mot",name="Swing",def=0,help="back and forth, or all the way round",
steps={{0,"Pendulum"},{1,"Full circle"}}},
{id="spd",name="Speed",def=2,help="how fast it swings",
steps={{1,"Slow"},{2,"Medium"},{3,"Fast"}}},
{id="arc",name="Swing width",def=120,help="a pendulum's whole swing",
steps={{60,"60 degrees"},{90,"90 degrees"},{120,"120 degrees"},{150,"150 degrees"},
{180,"180 degrees"}}},
{id="pln",name="Plane",def=0,help="swinging across its face, or round it flat",
steps={{0,"Upright"},{1,"Flat"}}},
{id="dir",name="Turns",def=0,help="which way a full circle goes",
steps={{0,"Clockwise"},{1,"Anticlockwise"}}},
{id="ph",name="Start angle",def=0,help="where it is when the clock starts",
steps=degrees(24,15)},
bk,
},
blaster={
{id="dly",name="Fires every",def=4,help="the time between two bullets",
steps={{3,"3 s"},{4,"4 s"},{5,"5 s"},{6,"6 s"},{8,"8 s"},{10,"10 s"}}},
{id="spd",name="Bullet speed",def=2,help="how fast a bullet flies",
steps={{1,"Slow"},{2,"Medium"},{3,"Fast"}}},
{id="rng",name="Range",def=20,help="how far a bullet flies before it bursts (a wall stops it sooner)",
steps={{10,"10 blocks"},{20,"20 blocks"},{30,"30 blocks"},{40,"40 blocks"}}},
{id="nr",name="Fires",def=1,help="only with a player within fifteen blocks, or always",
steps={{1,"When someone is near"},{0,"Always"}}},
{id="ph",name="Start delay",def=0,help="set two blasters apart",
steps=halfsecs({0,1,2,3,4,5,6,8,10},"None")},
bL,
},
saw={
{id="spd",name="Spin",def=2,help="how fast it spins where it stands",
steps={{1,"Slow"},{2,"Medium"},{3,"Fast"}}},
{id="sz",name="Blade",def=0,help="the blade's size",
steps={{0,"Small"},{1,"Big"}}},
},
bumper={
{id="pow",name="Strength",def=2,help="how far it throws",
steps={{1,"Soft"},{2,"Normal"},{3,"Strong"}}},
{id="lft",name="Lift",def=0,help="how high it throws",
steps={{0,"Low"},{1,"High"}}},
{id="ens",name="Bounces",def=1,help="players only, or enemies and things too",
steps={{1,"Players and things"},{0,"Players only"}}},
},
}
fh.SPEED={
firebar={[1]=1.6,[2]=2.6,[3]=4.0,[4]=6.0},
spike={[1]=0.55,[2]=0.85,[3]=1.3},
bullet={[1]=18,[2]=26,[3]=36},
saw={[1]=6,[2]=10,[3]=16},
}
local aj={}
fh.recs=aj
fh.BHV={}
local aL=0
local function bG(o)
if o==nil then return end
o.oFlags=aE(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oIntangibleTimer=-1
o.oInteractType=0
o.oOpacity=255
end
local function aG(bM,b4,k)
return k~=nil and k.activeFlags~=0 and bM.kidTag~=nil and bM.kidTag[b4]~=nil
and k.oAction==bM.kidTag[b4]and k.oBehParams==bM.id
end
fh.kid_ours=aG
local function bH(o)
local aM=aj[floor(tonumber(o.oBehParams)or-1)]
local bl=floor(tonumber(o.oBehParams2ndByte)or 0)
if aM==nil or aM.kidTag==nil or aM.kidTag[bl]~=o.oAction or G()-(aM.seen or-99)>3 then
at_load("obj_mark_for_deletion",o)
if aM~=nil and aM.kidTag~=nil and aM.kidTag[bl]==o.oAction then
aM.kids[bl],aM.kidTag[bl]=nil,nil
end
end
end
fh.KID_BHV=bE(OBJ_LIST_DEFAULT or 4,bG,bH,"of fh part")
local function bY(o)
o.oFlags=aE(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oIntangibleTimer=-1
o.oInteractType=0
o.oOpacity=255
end
local function bZ(o)
local t=floor(tonumber(o.oTimer)or 0)
local b5=floor(tonumber(o.oBehParams2ndByte)or 16)
local big=(tonumber(o.oBehParams)or 100)/100
o.oAnimState=floor(t/2)
at_load("obj_scale",o,big*(1+t*0.09))
o.oOpacity=math.max(0,floor(255*(1-t/b5)))
o.oPosY=o.oPosY+(o.oVelY or 0)
if t>=b5 then at_load("obj_mark_for_deletion",o)end
end
fh.FX_BHV=bE(OBJ_LIST_UNIMPORTANT or 8,bY,bZ,"of fh burst")
function fh.fx(model,x,y,z,size,cN,cO)
if fh.FX_BHV==nil or model==nil then return nil end
local o=fh.io.spawn_local(fh.FX_BHV,model,x,y,z)
if o==nil then return nil end
o.oBehParams=floor((size or 1)*100)
o.oBehParams2ndByte=cN or 16
o.oVelY=cO or 0
return o
end
function fh.burst(x,y,z)
fh.fx(E_MODEL_EXPLOSION,x,y,z,1.6,16,0)
fh.fx(E_MODEL_SMOKE,x,y+40,z,2.2,24,3)
fh.sound("boom",x,y,z)
end
local function bN(ad,ak,al,x,y,z)
ad.kids=ad.kids or{}
ad.kidTag=ad.kidTag or{}
ad.kidModel=ad.kidModel or{}
ad.kidAt=ad.kidAt or{}
local k=ad.kids[ak]
if k~=nil and not aG(ad,ak,k)then
ad.kids[ak],k=nil,nil
end
if k==nil then
local model=fh.model(al)
if model==nil or fh.KID_BHV==nil then return nil end
k=fh.io.spawn_local(fh.KID_BHV,model,x,y,z)
if k==nil then return nil end
aL=aL%0x7FFF0000+1
k.oBehParams=ad.id
k.oBehParams2ndByte=ak
k.oAction=aL
ad.kids[ak],ad.kidTag[ak],ad.kidModel[ak]=k,aL,al
fh.kidsMade=(fh.kidsMade or 0)+1
elseif ad.kidModel[ak]~=al then
local model=fh.model(al)
if model~=nil then
fh.io.set_model(k,model)
ad.kidModel[ak]=al
end
end
local at=ad.kidAt[ak]
if at==nil or at[1]~=x or at[2]~=y or at[3]~=z or at[4]~=k then
k.oPosX,k.oPosY,k.oPosZ=x,y,z
ad.kidAt[ak]={x,y,z,k}
end
return k
end
local function ab(bO,b6,k,hidden,sx,b7,b8)
bO.kidState=bO.kidState or{}
local st=bO.kidState[b6]
if st==nil or st.k~=k then
st={k=k}
bO.kidState[b6]=st
end
if st.hidden~=hidden then
aw(k,hidden)
st.hidden=hidden
end
b7,b8=b7 or sx,b8 or sx
if sx~=nil and(st.sx~=sx or st.sy~=b7 or st.sz~=b8)then
if aB~=nil then aB(k,sx,b7,b8)end
st.sx,st.sy,st.sz=sx,b7,b8
end
end
local function a0(bt,bn)
if bt.kids==nil then return end
local k=bt.kids[bn]
if aG(bt,bn,k)then at_load("obj_mark_for_deletion",k)end
bt.kids[bn],bt.kidTag[bn]=nil,nil
end
local function ag(bP,on,from)
if bP.allHidden==on and from==nil then return end
for b9,k in pairs(bP.kids or{})do
if b9>=(from or 0)and k.activeFlags~=0 then ab(bP,b9,k,on)end
end
if from==nil then bP.allHidden=on end
end
local function T(cC,from)
for ca in pairs(cC.kids or{})do
if ca>=from then a0(cC,ca)end
end
end
local function R(o,aN)
local f=G()
if aN.scaleAt==nil or aN.fresh or f-aN.scaleAt>=8 or f<aN.scaleAt then
aN.scaleAt=f
aN.scX,aN.scY=aF(o)
end
return aN.scX,aN.scY
end
local function aq(o,kind)
local id=fh.io.id_of(o)
if id==0 then return nil end
local am=aj[id]
if am==nil or am.kind~=kind then
if am~=nil then T(am,0)end
am={kind=kind,id=id}
aj[id]=am
end
am.o=o
am.seen=G()
local bQ=fh.io.props(o,am,fh.SCHEMA[kind])
if bQ~=nil then
am.fresh=bQ
elseif am.props==nil then
am.props={}
for _,s in ipairs(fh.SCHEMA[kind])do am.props[s.id]=s.def end
am.fresh=true
end
return am
end
fh.rec_of=aq
local function a1(o,ct)
local far=fh.FAR+(ct or 0)
local L=gLakituState
local c=L~=nil and L.pos or nil
if c~=nil and(c.x-o.oPosX)^2+(c.y-o.oPosY)^2+(c.z-o.oPosZ)^2<far*far then return true end
local m=gMarioStates[0]
return m~=nil and(m.pos.x-o.oPosX)^2+(m.pos.y-o.oPosY)^2+(m.pos.z-o.oPosZ)^2<far*far
end
local function near(o,bR,aC)
if aC==nil then return a1(o,bR)end
local f=G()
if aC.nearAt==nil or f-aC.nearAt>=4 or f<aC.nearAt then
aC.nearAt=f-(aC.id%4)
aC.isNear=a1(o,bR)
if aC.isNear then aC.allHidden=nil end
end
return aC.isNear
end
local function aH(o,N,cb)
if N.tracked then
if N.soc~=nil and fh.io.alive(N.soc)then at_load("remove_static_object_collision",N.soc)end
N.soc=nil
return
end
if N.soc~=nil and not N.fresh and(G()+N.id)%8~=0 then return end
local x,y,z,yaw=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw
local cX,cY=aF(o)
if N.soc~=nil and(not fh.io.alive(N.soc)or N.sx~=x or N.sy~=y or N.sz~=z
or N.syaw~=yaw or N.sscale~=cX or N.sscaleY~=cY)then
if fh.io.alive(N.soc)then at_load("remove_static_object_collision",N.soc)end
N.soc=nil
end
if N.soc==nil then
local col=fh.col(cb)
if col==nil then return end
o.collisionData=col
N.soc=fh.io.soc_build()
N.sx,N.sy,N.sz,N.syaw,N.sscale,N.sscaleY=x,y,z,yaw,cX,cY
end
end
local function ao(o,bS)
local phase=fh.io.line_place(o)
bS.tracked=phase~=nil
local a2=phase=="gone"
if a2~=(bS.trackGone==true)then
bS.trackGone=a2
aw(o,a2)
ag(bS,a2)
end
return not a2
end
fh.on_track=ao
local function ah(o,cD,key)
if cD.wore==key then return end
local id=fh.model(key)
if id==nil then return end
fh.io.set_model(o,id)
cD.wore=key
end
local function U(oo)
if oo==nil or oo==0 then return true end
local on=fh.io.onoff()
return(oo==1 and on)or(oo==2 and not on)
end
fh.switched_on=U
fh.hits=0
fh.lastHit=nil
local bu=-1000
local bT,a3=-1,false
function fh.may_hurt(m)
if m==nil or m.playerIndex~=0 or m.pos==nil then return false end
local f=G()
if f==bT and(m.invincTimer or 0)<=0 then return a3 end
bT=f
a3=fh.may_hurt_now(m)
return a3
end
function fh.may_hurt_now(m)
if(m.health or 0)<=0xFF then return false end
if(m.invincTimer or 0)>0 then return false end
local cE=m.action or 0
if O(cE,ACT_FLAG_INTANGIBLE or 0x10000000)then return false end
if O(cE,ACT_FLAG_INVULNERABLE or 0x20000)then return false end
if O(m.flags or 0,MARIO_METAL_CAP or 0x4)or O(m.flags or 0,MARIO_VANISH_CAP or 0x2)then
return false
end
if fh.io.editing()then return false end
if fh.io.god()then return false end
return true
end
local function aI(dt,du,tx,tz)
return floor(math.atan(tx-dt,tz-du)*0x8000/pi)
end
function fh.hurt(m,cc,bw,dv,dw,why)
if not fh.may_hurt(m)then return false end
if cc=="fire"then
if G()-bu<fh.BURN_AGAIN then return false end
bu=G()
local cZ=fh.io.set_alight(m)==true
if not cZ then
fh.io.wound(m,1)
m.invincTimer=30
end
fh.sound("burn",m.pos.x,m.pos.y,m.pos.z)
else
if not fh.io.wound(m,bw or 1)then
m.hurtCounter=math.min(250,(m.hurtCounter or 0)+4*(bw or 1))
end
m.invincTimer=30
local away=aI(dv or m.pos.x,dw or m.pos.z,m.pos.x,m.pos.z)
m.faceAngle.y=aT(away+0x8000)
local bo=cc=="heavy"
local cF=bo and ACT_HARD_BACKWARD_AIR_KB or ACT_BACKWARD_AIR_KB
if cF~=nil then at_load("set_mario_action",m,cF,0)end
m.forwardVel=bo and-36 or-22
m.vel.y=bo and 34 or 22
local cG=_G.SOUND_MARIO_ATTACKED
if cG~=nil and m.marioObj~=nil and m.marioObj.header~=nil then
at_load("play_sound",cG,m.marioObj.header.gfx.cameraToObject)
end
end
fh.hits=fh.hits+1
fh.lastHit={how=cc,why=why,at=G()}
return true
end
local function az(m,x,y,z,r)
local dx,dz=m.pos.x-x,m.pos.z-z
local reach=r+fh.MARIO_R
if dx*dx+dz*dz>reach*reach then return false end
local lo,hi=m.pos.y+fh.MARIO_R,m.pos.y+fh.MARIO_H-fh.MARIO_R
local dA=y<lo and lo or(y>hi and hi or y)
return dx*dx+dz*dz+(dA-y)^2<=reach*reach
end
fh.touches=az
fh.ENEMY_EVERY=2
fh.FAR_ENEMY_EVERY=4
fh.enemyHits=0
local function bg(e)
local h=tonumber(e.hitboxHeight)or 100
if h<=0 then h=100 end
local r=tonumber(e.hitboxRadius)or 50
if r<=0 then r=50 elseif r>150 then r=150 end
return e.oPosX,e.oPosY+h/2-(tonumber(e.hitboxDownOffset)or 0),e.oPosZ,r
end
fh.body_of=bg
local function X(cd,c_,dB,dC,dD,reach,test,kind)
local ix=fh.io.ix()
local n=0
ix.near(cd,dB,dC,dD,reach+150,function(e)
local ex,ey,ez,er=bg(e)
if test(ex,ey,ez,er)and ix.hit(e,c_,kind)then n=n+1 end
end,{bodies=ix.ENEMY,dy=reach+250})
fh.enemyHits=fh.enemyHits+n
return n
end
fh.hit_enemies=X
local function ax(c0,ce,cf,dE,dF,dG,reach)
local f=G()+(c0.id or 0)
if ce then return f%fh.ENEMY_EVERY==0 end
if f%fh.FAR_ENEMY_EVERY~=0 then return false end
local c1=fh.io.ix()
return c1.any_near(cf,dE,dF,dG,reach+150,{bodies=c1.ENEMY,dy=reach+250})
end
function fh.angle(p,t)
local c2=fh.SPEED.firebar[p.spd]or 2.6
local dir=p.dir==1 and-1 or 1
return floor((p.ph or 0)*15*0x10000/360+dir*c2*t*0x10000/360)%0x10000
end
fh.FLAME_SCALE=0.75*fh.FLAME_GROW
fh.FLAME_SLOT=32
function fh.upright(o,p)
return(floor(tonumber(o~=nil and o.oBehParams2ndByte or 0)or 0)%0x100)==1 or(p~=nil and p.pln==1)
end
function fh.rigid(o)
if o==nil then return false end
local cg=aj[fh.io.id_of(o)]
return cg~=nil and cg.kind=="firebar"and cg.o==o
end
local function aV(o)
local aa=aq(o,"firebar")
if aa==nil then return end
if not ao(o,aa)then return end
ah(o,aa,"pivot")
aH(o,aa,"block")
local p=aa.props
local bI=math.max(1,math.min(4,p.arm or 1))
if aa.fresh then T(aa,0)end
o.oGraphYOffset=0
o.oInteractStatus,o.oHealth,o.oForwardVel=0,0,0
o.oVelX,o.oVelY,o.oVelZ=0,0,0
o.oOpacity=255
local s,c3=R(o,aa)
local reach=(fh.FLAME_STEP*(p.len or 8)+fh.FLAME_HIT+20)*s
local a4=near(o,reach,aa)
if not a4 then ag(aa,true)end
if U(p.oo)and ax(aa,a4,"fire",o.oPosX,o.oPosY,o.oPosZ,reach)then
fh.firebar_enemies(o,p,s,c3,bI,aK())
end
if not a4 then return end
local on=U(p.oo)
if aa.wasOn~=nil and aa.wasOn~=on and on then fh.sound("burn",o.oPosX,o.oPosY,o.oPosZ,0.6)end
aa.wasOn=on
local t=aK()
local base=fh.angle(p,t)
local cu,cP,cv=o.oPosX,o.oPosY+fh.CELL/2*c3,o.oPosZ
local m=gMarioStates[0]
local test=on and m~=nil and fh.may_hurt(m)
and(m.pos.x-cu)^2+(m.pos.z-cv)^2<(reach+200)^2 and math.abs(m.pos.y-cP)<reach+200
aa.angle=base
local c4=math.min(fh.FLAME_SLOT-1,p.len or 8)
local cQ=floor(G()/2)%8
aa.billboard=aa.billboard or{}
for a=0,bI-1 do
local cH=(base+floor(a*0x10000/bI))%0x10000
local pitch,yaw=0,cH
if fh.upright(o,p)then pitch,yaw=cH,o.oFaceAngleYaw or 0 end
local ux,uy,uz=fh.rotate(0,0,1,pitch,yaw,0)
for i=1,c4 do
local bp=a*fh.FLAME_SLOT+i
local r=fh.FLAME_STEP*i*s
local k=bN(aa,bp,"vflame",cu+ux*r,cP+uy*r-fh.FLAME_DROP*s,cv+uz*r)
if k~=nil then
if aa.billboard[bp]~=k then
aa.billboard[bp]=k
at_load("obj_set_billboard",k)
end
k.oAnimState=(cQ+i)%8
ab(aa,bp,k,not on,fh.FLAME_SCALE*s)
end
end
if test then
local dx,dy,dz=fh.rotate(0,0,1,pitch,yaw,0)
for i=1,p.len or 8 do
local r=fh.FLAME_STEP*i*s
if az(m,cu+dx*r,cP+dy*r,cv+dz*r,fh.FLAME_HIT*s)then
fh.hurt(m,"fire",1,cu,cv,"firebar")
test=false
break
end
end
end
end
end
function fh.firebar_enemies(o,p,s,dH,ci,t)
local c5,c6,c7=o.oPosX,o.oPosY+fh.CELL/2*dH,o.oPosZ
local base=fh.angle(p,t)
local cI=p.len or 8
local reach=(fh.FLAME_STEP*cI+fh.FLAME_HIT+20)*s
local bJ={}
for a=0,ci-1 do
local cJ=(base+floor(a*0x10000/ci))%0x10000
local pitch,yaw=0,cJ
if fh.upright(o,p)then pitch,yaw=cJ,o.oFaceAngleYaw or 0 end
local dx,dy,dz=fh.rotate(0,0,1,pitch,yaw,0)
bJ[#bJ+1]={dx,dy,dz}
end
return X("fire","fire",c5,c6,c7,reach,function(dI,dJ,dK,dL)
local hr=fh.FLAME_HIT*s+dL
for _,d in ipairs(bJ)do
for i=1,cI do
local r=fh.FLAME_STEP*i*s
local qx,qy,qz=c5+d[1]*r-dI,c6+d[2]*r-dJ,c7+d[3]*r-dK
if qx*qx+qy*qy+qz*qz<hr*hr then return true end
end
end
return false
end,"firebar")
end
function fh.fire_points(fn)
local t=aK()
local now=G()
for _,bx in pairs(aj)do
local o=bx.o
if o~=nil and o.activeFlags~=0 and now-(bx.seen or-99)<5 then
local p=bx.props or{}
if bx.kind=="firebar"and U(p.oo)then
local s,dM=R(o,bx)
local cj=math.max(1,math.min(4,p.arm or 1))
local dN,dO,dP=o.oPosX,o.oPosY+fh.CELL/2*dM,o.oPosZ
local base=fh.angle(p,t)
for a=0,cj-1 do
local cK=(base+floor(a*0x10000/cj))%0x10000
local pitch,yaw=0,cK
if fh.upright(o,p)then pitch,yaw=cK,o.oFaceAngleYaw or 0 end
local dx,dy,dz=fh.rotate(0,0,1,pitch,yaw,0)
for i=1,p.len or 8 do
local r=fh.FLAME_STEP*i*s
if fn(dN+dx*r,dO+dy*r,dP+dz*r,fh.FLAME_HIT*s)==true then return end
end
end
end
end
end
end
function fh.swing(p,t,b_)
local w=fh.SPEED.spike[p.spd]or 0.85
local ph=(p.ph or 0)*15*pi/180
local a
if p.mot==1 then
local dir=p.dir==1 and-1 or 1
a=ph+dir*w*1.6*t/30
else
local amp=(p.arc or 120)/2*pi/180
a=amp*aJ(w*2.2*t/30+ph)
end
local cL=floor(a*0x8000/pi)%0x10000
if p.pln==1 then
return-0x4000,cL,0
end
return 0,b_ or 0,cL
end
local function bb(o)
local av=aq(o,"spike")
if av==nil then return end
if not ao(o,av)then return end
ah(o,av,"anchor")
aH(o,av,"block")
local p=av.props
local s,c8=R(o,av)
local reach=fh.CELL*(p.rch or 4)*s
local a5=near(o,reach,av)
if not a5 then ag(av,true)end
local t=fh.io.run_time(aK(),p.oo)
av.runT=t
if ax(av,a5,"hit",o.oPosX,o.oPosY,o.oPosZ,reach)then fh.spike_enemies(o,p,s,c8,t)end
if not a5 then return end
local pitch,yaw,ck=fh.swing(p,t,o.oFaceAngleYaw or 0)
local c9,da,db=o.oPosX,o.oPosY+fh.CELL/2*c8,o.oPosZ
local k=bN(av,0,"sball"..(p.rch or 4),c9,da,db)
if k~=nil then
k.oFaceAnglePitch,k.oFaceAngleYaw,k.oFaceAngleRoll=aT(pitch),aT(yaw),aT(ck)
ab(av,0,k,false,s)
end
local dx,dy,dz=fh.rotate(0,-1,0,pitch,yaw,ck)
local cw,by,cA=c9+dx*reach,da+dy*reach,db+dz*reach
av.ball={x=cw,y=by,z=cA}
local m=gMarioStates[0]
if m~=nil and fh.may_hurt(m)and az(m,cw,by,cA,fh.SPIKE_HIT*s)then
if fh.hurt(m,"heavy",2,cw,cA,"spike")then fh.sound("clank",cw,by,cA)end
end
end
function fh.spike_enemies(o,p,s,dQ,t)
local reach=fh.CELL*(p.rch or 4)*s
local pitch,yaw,cR=fh.swing(p,t,o.oFaceAngleYaw or 0)
local dR,dS,dT=o.oPosX,o.oPosY+fh.CELL/2*dQ,o.oPosZ
local dx,dy,dz=fh.rotate(0,-1,0,pitch,yaw,cR)
local dc,by,dd=dR+dx*reach,dS+dy*reach,dT+dz*reach
local de=fh.SPIKE_HIT*s
return X("hit","hit",dc,by,dd,de,function(dU,dV,dW,dX)
return(dc-dU)^2+(by-dV)^2+(dd-dW)^2<(de+dX)^2
end,"spike")
end
local function bz(o,bU,s)
if bU.line==nil or bU.lineKey==nil then return false end
if(G()+bU.id)%16~=0 then return true end
local k=bU.lineKey
return k[1]==o.oPosX and k[2]==o.oPosY and k[3]==o.oPosZ and k[4]==o.oFaceAngleYaw and k[5]==s
end
local function a6(o,aU,p)
local s,dY=R(o,aU)
if bz(o,aU,s)then return aU.line end
local key={o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw,s}
local yaw=o.oFaceAngleYaw or 0
local dx,dz=aJ(ap(yaw)),aY(ap(yaw))
local mx,df,mz=o.oPosX+dx*fh.MUZZLE_Z*s,o.oPosY+fh.MUZZLE_Y*dY,o.oPosZ+dz*fh.MUZZLE_Z*s
local aX=(p.rng or 20)*fh.CELL
local cl=aX
local bA=at_load("collision_find_surface_on_ray",mx,df,mz,dx*aX,0,dz*aX)
if bA~=nil and bA.surface~=nil and bA.hitPos~=nil then
cl=math.min(aX,aZ((bA.hitPos.x-mx)^2+(bA.hitPos.z-mz)^2))
aU.wall=true
else
aU.wall=false
end
aU.line={x=mx,y=df,z=mz,dx=dx,dz=dz,dist=math.max(0,cl-40),yaw=yaw}
aU.lineKey=key
return aU.line
end
local function a7(o)
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local np=gNetworkPlayers[i]
if m~=nil and np~=nil and np.connected and(i==0 or np.currAreaSyncValid~=false)then
local d=(m.pos.x-o.oPosX)^2+(m.pos.y-o.oPosY)^2+(m.pos.z-o.oPosZ)^2
if d<fh.NEAR_FIRE*fh.NEAR_FIRE then return true end
end
end
return false
end
local function aW(o)
local J=aq(o,"blaster")
if J==nil then return end
if not ao(o,J)then return end
ah(o,J,"blaster")
aH(o,J,"blaster")
local p=J.props
if J.fresh then
J.lineKey=nil
J.fired,J.popped={},{}
end
J.fired=J.fired or{}
J.popped=J.popped or{}
local line=a6(o,J,p)
if not near(o,line.dist,J)then
ag(J,true)
return
end
local s=R(o,J)
local a8=math.max(30,(p.dly or 4)*30)
local speed=fh.SPEED.bullet[p.spd]or 26
local bK=math.max(1,floor(line.dist/speed))
local t=aK()-(p.ph or 0)*15
local on=U(p.oo)
local cm=floor(t/a8)
local first=floor((t-bK)/a8)
local m=gMarioStates[0]
local used={}
for k=first,cm do
local bh=t-k*a8
if bh>=0 and bh<=bK then
if J.fired[k]==nil then
J.fired[k]=on and(p.nr==0 or a7(o))
if J.fired[k]and fh.io.fires(o,k,line.x+line.dx*40,line.y-40,line.z+line.dz*40,line.yaw,bh<=1)then
J.fired[k]=false
end
if J.fired[k]and bh<=1 then
fh.sound("cannon",line.x,line.y,line.z)
fh.fx(E_MODEL_SMOKE,line.x+line.dx*30,line.y,line.z+line.dz*30,1.6,18,1)
end
end
local bq=k%fh.SHOTS
if J.fired[k]and not J.popped[k]then
local d=speed*bh
local bB,by,bC=line.x+line.dx*d,line.y,line.z+line.dz*d
if bh>=bK then
J.popped[k]=true
fh.burst(bB,by,bC)
else
used[bq]=true
local b=bN(J,bq,"bullet",bB,by,bC)
if b~=nil then
b.oFaceAngleYaw,b.oFaceAnglePitch,b.oFaceAngleRoll=aT(line.yaw),0,0
ab(J,bq,b,false,s)
end
if(G()+bq)%2==0 and X("blast","blast",bB,by,bC,fh.BULLET_HIT*s,
function(dZ,d_,d0,d1)
return(bB-dZ)^2+(by-d_)^2+(bC-d0)^2<(fh.BULLET_HIT*s+d1)^2
end,"blaster")>0 then
J.popped[k]=true
fh.burst(bB,by,bC)
fh.pop_send(J.id,k)
elseif m~=nil and az(m,bB,by,bC,fh.BULLET_HIT*s)then
local bV=m.pos.y>by+20*s and(m.vel.y or 0)<0
if bV or fh.may_hurt(m)then
J.popped[k]=true
fh.burst(bB,by,bC)
fh.pop_send(J.id,k)
if bV then
m.vel.y=42
at_load("set_mario_action",m,ACT_DOUBLE_JUMP or ACT_JUMP,0)
m.vel.y=46
fh.stomps=(fh.stomps or 0)+1
else
fh.hurt(m,"heavy",2,bB-line.dx*80,bC-line.dz*80,"blaster")
end
end
end
end
end
end
end
for br=0,fh.SHOTS-1 do
if not used[br]and J.kids~=nil and J.kids[br]~=nil then ab(J,br,J.kids[br],true)end
end
if(cm%16)==0 then
for k in pairs(J.fired)do if k<first-2 then J.fired[k],J.popped[k]=nil,nil end end
end
end
function fh.pop_send(id,k)fh.io.send_pop(id,k)end
function fh.pop_heard(data)
if type(data)~="table"then return false end
if not fh.io.in_my_room(data)then return false end
local aO=aj[floor(tonumber(data.id)or 0)]
if aO==nil or aO.kind~="blaster"then return false end
local k=floor(tonumber(data.k)or 0)
aO.popped=aO.popped or{}
if aO.popped[k]then return true end
aO.popped[k]=true
local b=aO.kids~=nil and aO.kids[k%fh.SHOTS]or nil
if b~=nil and b.activeFlags~=0 then
fh.burst(b.oPosX,b.oPosY,b.oPosZ)
ab(aO,k%fh.SHOTS,b,true)
end
fh.popsHeard=(fh.popsHeard or 0)+1
return true
end
function fh.saw_y(p)
return fh.SAW_R*((p~=nil and p.sz==1)and 1.5 or 1)-fh.SAW_BITE
end
function fh.saw_blade(o,p,s,eb,run)
local x,y,z,vx,vy,vz=fh.io.line_pose(o)
if x==nil then
return o.oPosX,o.oPosY+fh.saw_y(p)*s,o.oPosZ,o.oFaceAngleYaw or 0,0
end
local h=aZ(vx*vx+vz*vz)
local yaw=h>0.3 and floor(math.atan(vx,vz)*0x8000/pi)or(o.oFaceAngleYaw or 0)
return x,y+fh.saw_y(p)*s,z,yaw,aZ(vx*vx+vy*vy+vz*vz)
end
fh.SAW_SPIN={[1]=0x0900,[2]=0x0D00,[3]=0x1400}
local function bD(o)
local ai=aq(o,"saw")
if ai==nil then return end
ah(o,ai,"sawpost")
local p=ai.props
if ai.fresh then a0(ai,1)end
local s,dg=R(o,ai)
local a9=near(o,0,ai)
if not a9 then ag(ai,true)end
local cn,co,cp,yaw,speed=fh.saw_blade(o,p,s,dg)
aw(o,not fh.io.editing())
if ax(ai,a9,"hit",cn,co,cp,fh.SAW_R*1.5*s)then
fh.saw_enemies(o,p,s,dg)
end
if not a9 then return end
local fx,fz=aJ(ap(yaw)),aY(ap(yaw))
local big=p.sz==1 and 1.5 or 1
local d3=fh.SAW_R*big*s
if speed>0.3 then
ai.spin=((ai.spin or 0)+floor(speed/math.max(1,d3)*0x8000/pi))%0x10000
else
ai.spin=((ai.spin or 0)+(fh.SAW_SPIN[p.spd or 2]or 0x0D00))%0x10000
end
local b=bN(ai,0,"saw",cn,co,cp)
if b~=nil then
b.oFaceAnglePitch,b.oFaceAngleYaw,b.oFaceAngleRoll=aT(ai.spin),aT(yaw),0
ab(ai,0,b,false,s*big)
end
ai.blade={x=cn,y=co,z=cp}
local m=gMarioStates[0]
if m==nil or not fh.may_hurt(m)then return end
local dx,dz=m.pos.x-cn,m.pos.z-cp
if dx*dx+dz*dz>(d3+200)^2 then return end
local cS=dx*fz-dz*fx
local bW=dx*fx+dz*fz
local my=co
if my<m.pos.y+30 then my=m.pos.y+30 elseif my>m.pos.y+130 then my=m.pos.y+130 end
if math.abs(cS)<fh.MARIO_R+10 and bW*bW+(my-co)^2<(d3+20)^2 then
fh.hurt(m,"heavy",2,cn,cp,"saw")
end
end
function fh.saw_enemies(o,p,s,d4)
local dh,di,dj=fh.saw_blade(o,p,s,d4)
local ea=fh.SAW_R*(p.sz==1 and 1.5 or 1)*s
return X("hit","hit",dh,di,dj,ea,function(d5,d6,d7,d8)
return(dh-d5)^2+(di-d6)^2+(dj-d7)^2<(ea+d8)^2
end,"saw")
end
fh.BUMP={[1]={40,26},[2]={58,34},[3]={84,46}}
fh.BUMP_AGAIN=12
local aQ={}
fh.BUMP_BODIES={EN=true,EO=true,CA=true,IT=true}
local function ba(o)
local P=aq(o,"bumper")
if P==nil then return end
if not ao(o,P)then return end
ah(o,P,"bumper")
o.oIntangibleTimer=-1
local p=P.props
if(P.squash or 0)<=0 or P.base==nil then P.base=(R(o,P))end
local s=P.base
aQ[P.id]=P
if not near(o,0,P)then return end
local d9,H=fh.BUMPER_R*s,fh.BUMPER_H*s
local cq=(d9+fh.MARIO_R+6)^2
local f=G()
local bi=false
local cT=(f+P.id)%3==0 and(MAX_PLAYERS or 16)-1 or 0
for i=0,cT do
local m=gMarioStates[i]
local dl=i==0 and true or gNetworkPlayers[i]
if m~=nil and dl~=nil and(i==0 or dl.connected)then
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
if dx*dx+dz*dz<cq and m.pos.y<o.oPosY+H and m.pos.y+fh.MARIO_H>o.oPosY then
bi=true
if i==0 then fh.bump_me(m,o,P,p)end
end
end
end
if bi and(P.squash or 0)<=0 then
P.squash=12
fh.sound("boing",o.oPosX,o.oPosY+H/2,o.oPosZ)
end
if(P.squash or 0)>0 then
P.squash=P.squash-1
local k=aJ(pi*(12-P.squash)/12)
local bj=o.header.gfx
bj.scale.x,bj.scale.y,bj.scale.z=s*(1+0.14*k),s*(1-0.22*k),s*(1+0.14*k)
if P.squash==0 then bj.scale.x,bj.scale.y,bj.scale.z=s,s,s end
end
if p.ens~=0 and(f+P.id)%3==0 then
local dm=fh.BUMP[p.pow]or fh.BUMP[2]
local cU=fh.io.ix()
cU.near("bounce",o.oPosX,o.oPosY+H/2,o.oPosZ,d9+120,function(t,cV)
local dx,dz=t.oPosX-o.oPosX,t.oPosZ-o.oPosZ
local d2=dx*dx+dz*dz
local r=d9+(tonumber(t.hitboxRadius)or 50)
if d2<r*r and t.oPosY<o.oPosY+H and t.oPosY+80>o.oPosY then
local yaw=aI(o.oPosX,o.oPosZ,t.oPosX,t.oPosZ)
if cU.contact("bounce",t,cV,dm[2]*(p.lft==1 and 1.5 or 1),dm[1]*0.6,yaw)then
local n=aZ(d2)>0.01 and aZ(d2)or 1
local push=(r-n)+4
cU.push(t,dx/n*push,dz/n*push,"bumper")
fh.thingsBounced=(fh.thingsBounced or 0)+1
P.squash=math.max(P.squash or 0,6)
end
end
end,{bodies=fh.BUMP_BODIES,dy=H+80})
end
end
function fh.bump_me(m,o,bX,p)
if m.playerIndex~=0 then return false end
local t=G()
if bX.bumpAt~=nil and t-bX.bumpAt<fh.BUMP_AGAIN and t>=bX.bumpAt then return false end
local cr=m.action or 0
if O(cr,ACT_FLAG_INTANGIBLE or 0x10000000)then return false end
if O(cr,ACT_FLAG_RIDING_SHELL or 0x4000000)then return false end
if O(cr,ACT_FLAG_SWIMMING or 0x2000)then return false end
if fh.io.riding(m)then return false end
bX.bumpAt=t
local pw=fh.BUMP[p.pow]or fh.BUMP[2]
local away=aI(o.oPosX,o.oPosZ,m.pos.x,m.pos.z)
local s=aF(o)
local r=fh.BUMPER_R*s+fh.MARIO_R+8
m.pos.x,m.pos.z=o.oPosX+aJ(ap(away))*r,o.oPosZ+aY(ap(away))*r
m.faceAngle.y=aT(away)
at_load("set_mario_action",m,ACT_JUMP,0)
m.forwardVel=pw[1]
m.vel.y=pw[2]*(p.lft==1 and 1.6 or 1)
m.vel.x,m.vel.z=aJ(ap(away))*pw[1],aY(ap(away))*pw[1]
fh.bumps=(fh.bumps or 0)+1
return true
end
local function bs(o)
if o==nil then return end
o.oFlags=aE(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oInteractType=0
o.oIntangibleTimer=-1
o.oCollisionDistance=1000
o.oDrawingDistance=20000
o.oOpacity=255
end
fh.FRAMES={firebar=aV,spike=bb,blaster=aW,
saw=bD,bumper=ba}
for _,kind in ipairs({"firebar","spike","blaster","saw","bumper"})do
local list=(kind=="firebar"or kind=="spike"or kind=="blaster")and(OBJ_LIST_SURFACE or 9)
or(OBJ_LIST_DEFAULT or 4)
local fn=fh.FRAMES[kind]
fh.BHV[kind]=bE(list,bs,function(o)fn(o)end,"of fh "..kind)
end
fh.ROWS={
{key="fhfirebar",name="Fire Bar",kind="firebar",model="firebar",snap=true,
tags="fire flame bar spinning rotate burn upright vertical",src="fire",
variants={{"flat",0},{"upright",1}},
help="a block with arms of flames turning round it; length, speed, arms and plane on its sheet"},
{key="fhspike",name="Spike Ball",kind="spike",model="spike",snap=true,
tags="spike ball chain swing pendulum",src="hit",
help="a spiked ball on a chain, swinging or circling - jumping on it does not help"},
{key="fhblaster",name="Blaster",kind="blaster",model="blaster",snap=true,
tags="cannon bullet shoot blaster",src="hit blast",
help="a cannon firing bullets straight ahead on its beat; stomp a bullet to beat it"},
{key="fhsaw",name="Track Saw",kind="saw",model="sawpost",ground=true,
tags="saw blade grinder track spin line",src="hit",
help="a spinning blade: it spins where it stands, or rolls along a line drawn with the Forge's path hand"},
{key="fhbumper",name="Bumper",kind="bumper",model="bumper",ground=true,
tags="bumper bounce pinball rubber",src="bounce",
help="throws whoever touches it away - and enemies and things too"},
}
function fh.forget()
for id in pairs(aj)do aj[id]=nil end
for id in pairs(aQ)do aQ[id]=nil end
ae={}
end
fh.kids_drop_from=T
if type(OF.packet_kind)=="function"then
OF.packet_kind(fh.PACKET_POP,{fields={id="int",k="int",l="int?",a="int?"}},fh.pop_heard)
end
function fh.ghost_look(entry)
local kind=entry~=nil and fh.KIND_OF~=nil and fh.KIND_OF[entry.key]or nil
if kind==nil then return nil end
local p={}
for _,sc in ipairs(fh.SCHEMA[kind]or{})do p[sc.id]=sc.def end
local function m(key)return function()return fh.model(key)end end
local parts={}
if kind=="firebar"then
for i=1,math.min(fh.FLAME_SLOT-1,p.len or 8)do
parts[#parts+1]={model=m("vflame"),billboard=true,scale=fh.FLAME_SCALE,
y=fh.CELL/2-fh.FLAME_DROP,z=fh.FLAME_STEP*i,fields={oAnimState=i%8}}
end
return{model=fh.model("pivot"),parts=parts}
elseif kind=="spike"then
parts[1]={model=m("sball"..(p.rch or 4)),y=fh.CELL/2}
return{model=fh.model("anchor"),parts=parts}
elseif kind=="saw"then
parts[1]={model=m("saw"),y=fh.saw_y(p),scale=p.sz==1 and 1.5 or 1}
return{model=fh.model("sawpost"),parts=parts}
end
return{model=fh.model(kind),parts=parts}
end
function fh.add_rows()
local S=OF.spawner
if S==nil or not OF.util.asks(S,"add_row")then return 0 end
local n=0
for _,r in ipairs(fh.ROWS)do
local bhv=fh.BHV[r.kind]
local model=fh.model(r.model)
if bhv~=nil and model~=nil then
local row={key=r.key,name=r.name,bhv=bhv,model=model,family="hazards",tags=r.tags,
body="TH",src=r.src,help=r.help,props=fh.SCHEMA[r.kind],ghost_look=fh.ghost_look}
fh.KIND_OF=fh.KIND_OF or{}
fh.KIND_OF[r.key]=r.kind
if r.snap then
row.square=true
row.snap=fh.CELL
end
if r.ground then row.ground=true end
if r.variants~=nil then
row.variants={}
for _,v in ipairs(r.variants)do row.variants[#row.variants+1]={name=v[1],value=v[2],model=model}end
end
if S.add_row(row)then n=n+1 end
end
end
fh.rowsAdded=n
return n
end
hook_event(HOOK_ON_MODS_LOADED,function()
if fh.rowsAdded==nil then fh.add_rows()end
local cat=OF.forgecat
if cat~=nil and type(cat.adopt)=="function"then
for _,r in ipairs(fh.ROWS)do
local row=OF.spawner.find(r.key)
if row~=nil and row.family~=nil then cat.adopt(row)end
end
end
end,{group="FREE",lend="of_forgehaz.lua"})
do
local aR=0
local bd=function(dn)T(dn,0)end
hook_event(HOOK_UPDATE,function()
aR=aR+1
if aR%((OF.spawner or{}).SOC_SWEEP_EVERY or 6)~=0 then return end
if OF.util.asks(OF.spawner,"soc_sweep")then OF.spawner.soc_sweep(aj,bd)end
end,{group="FREE",lend="of_forgehaz.lua"})
end
hook_event(HOOK_ON_LEVEL_INIT,function()fh.forget()end,{group="FREE",lend="of_forgehaz.lua"})
function fh.census()
local out={}
for id,aD in pairs(aj)do
if aD.o~=nil and aD.o.activeFlags~=0 and G()-(aD.seen or-99)<5 then
out[#out+1]={id=id,kind=aD.kind,props=aD.props,angle=aD.angle,ball=aD.ball,
blade=aD.blade,burning=aD.burning,line=aD.line}
end
end
table.sort(out,function(a,b)return a.id<b.id end)
return out
end
function fh.ready()
return fh.BHV.firebar~=nil and fh.KID_BHV~=nil and type(fh.census)=="function"
end
