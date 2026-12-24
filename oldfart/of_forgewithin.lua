OF=OF or{}
OF.forgewithin=OF.forgewithin or{}
local G=OF.forgewithin
local floor,bZ,a1,bb=math.floor,math.sqrt,math.abs,math.sin
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,a=pcall(fn,...)if not ok then return nil end
return a
end
local aI=_G.obj_get_field_s32
local am=_G.get_global_timer
local function N()return am~=nil and(am()or 0)or 0 end
local function ag()return OF.forge~=nil and OF.forge.open==true end
G.FIRST_MORE=24
G.MORE={"betakey","betashell","blizzard","bookend","box","bub","bubba","chainchomp","chair","charbox","chillbully","coins","firepiranha","heaveho","homingamp","keyboo","klepto","lakitu","mips","moneybag","montymole","mrI","penguin","piano","piranha","pokey","redcoin","skeeter","snufit","spindrift","swoop","thwomp","uwshell","waterbomb","whomp","yoshi","crazybox","ukiki",}G.NOT_INSIDE={wpnpickup="a weapon pickup is a power-up",["1up"]="a container's 1-Up is the running one",metalcap="a cap is a power-up",vanishcap="a cap is a power-up",["1upslide"]="a container's 1-Up is the running one",hidden1up="a container's 1-Up is the running one",trigger1up="a trigger stands where its 1-Up waits",hiddenblue="shown by a blue coin switch, not by a container",runbluecoin="a container gives coins",buddy="a talker stands where it is put",toad="a talker stands where it is put",fwoosh="a cloud circling the place it was put",sushi="swims in water only"}G.NOT_HOOKED={bowser="the fight's end",finalbowser="the fight's end",buddy="a talker",toad="a talker",fwoosh="a cloud nothing beats",sushi="nothing beats the shark",ukiki="hit, it only drops the cap"}G.RETIRED={keyboo=true,uwshell=true}G.KEY="betakey"
local fb=OF.forgemaker or{}fb.CONTENTS=fb.CONTENTS or{}fb.CONTENT_AT=fb.CONTENT_AT or{}for i,key in ipairs(G.MORE)do
local id=G.FIRST_MORE+i-1
if fb.CONTENT_AT[id]==nil and not G.RETIRED[key]then
local c={id=id,key=key}fb.CONTENTS[#fb.CONTENTS+1]=c
fb.CONTENT_AT[id]=c
end
end
G.CONTENT_OF_KEY={}for _,c in ipairs(fb.CONTENTS)do
if c.coin==nil and G.CONTENT_OF_KEY[c.key]==nil then G.CONTENT_OF_KEY[c.key]=c.id end
end
G.CONTENT_OF_KEY.coin=1
G.CONTENT_OF_KEY["1up"]=3
function G.content_name(c)if c==nil then return"nothing"end
if c.name~=nil then return c.name end
local row=OF.util.asks(OF.spawner,"find")and OF.spawner.find(c.key)or nil
return row~=nil and row.name or c.key
end
G.ORDER={"ct","cn","wg","pc","mg","ky","rd"}G.SET={ct={name="Holds",help="what comes out of it - when it is hit, broken, climbed, touched or beaten"},cn={name="How many",help="how many of what it holds come out",steps={{1,"one"},{2,"two"},{3,"three"},{5,"five"},{8,"eight"}},def=1},wg={name="Wings",help="it hops and flaps its wings",steps={{0,"none"},{1,"winged"}}},pc={name="Parachute",help="it floats down slowly whenever it falls",steps={{0,"none"},{1,"a parachute"}}},mg={name="Mega",help="twice its size, its hitbox with it",steps={{0,"its own size"},{1,"Mega"}}},ky={name="Key",help="it carries a key and drops it when it is beaten",steps={{0,"no key"},{1,"carries a key"}}},rd={name="Rides",help="it stands on whatever is under it and goes where that goes (a tower)",steps={{0,"stands alone"},{1,"on what is under it"}}},}G.MEGA=2.0
G.MOST_OUT=8
G.COINS_MOST=20
G.CLAIM_WAIT=6
G.PIPE_EVERY=150
G.PIPE_ALIVE=3
G.HOP_EVERY=40
G.RIDE_GAP=12
G.HOP_VY=34
G.CHUTE_VY=-7
G.WALK_EVERY=20
G.ICON_REACH=3000
G.CONTAINERS={fbq="block",fbbrick="block",fbkaizo="block",fjnote="below",tree="climb",fcflag="touch",warppipe="pipe",fhblaster="fires",exclam="dies",box="dies",smallbox="dies",}G.HOOKED={amp="id_bhvCirclingAmp",betashell="id_bhvBetaHoldableObject",bigbully="id_bhvBigBully",bigchill="id_bhvBigChillBully",blizzard="id_bhvMrBlizzard",bobomb="id_bhvBobomb",boo="id_bhvBoo",bookend="id_bhvFlyingBookend",bowling="id_bhvBowlingBall",box="id_bhvBreakableBox",bub="id_bhvBub",bubba="id_bhvBubba",bulletbill="id_bhvBulletBill",bully="id_bhvSmallBully",chainchomp="id_bhvChainChomp",chair="id_bhvHauntedChair",chillbully="id_bhvSmallChillBully",chuckya="id_bhvChuckya",clam="id_bhvClamShell",exclam="id_bhvExclamationBox",firepiranha="id_bhvFirePiranhaPlant",flyguy="id_bhvFlyGuy",goomba="id_bhvGoomba",heaveho="id_bhvHeaveHo",homingamp="id_bhvHomingAmp",kingbobomb="id_bhvKingBobomb",klepto="id_bhvKlepto",koopa="id_bhvKoopa",lakitu="id_bhvEnemyLakitu",metalbox="id_bhvPushableMetalBox",mips="id_bhvMips",moneybag="id_bhvMoneybagHidden",montymole="id_bhvMontyMoleHole",mrI="id_bhvMrI",penguin="id_bhvSmallPenguin",piano="id_bhvMadPiano",piranha="id_bhvPiranhaPlant",pokey="id_bhvPokey",scuttlebug="id_bhvScuttlebug",shell="id_bhvKoopaShell",skeeter="id_bhvSkeeter",smallbox="id_bhvBreakableBoxSmall",snufit="id_bhvSnufit",spindrift="id_bhvSpindrift",spiny="id_bhvSpiny",swoop="id_bhvSwoop",thwomp="id_bhvThwomp",unagi="id_bhvUnagi",waterbomb="id_bhvWaterBomb",whomp="id_bhvSmallWhomp",crazybox="id_bhvJumpingBox",whompking="id_bhvWhompKingBoss",wiggler="id_bhvWigglerHead",yoshi="id_bhvYoshi",}G.DIES={EN=true,BO=true,CA=true}
local function aJ(key)
local cat=OF.forgecat
local a2=OF.util.asks(cat,"of")and cat.of(key)or nil
local out={}if a2==nil then return out end
local a3=G.HOOKED[key]~=nil
local br=G.CONTAINERS[key]if br~=nil or(a3 and G.DIES[a2.body])then
out.ct,out.cn=true,true
end
if a3 and G.DIES[a2.body]then
local ix=a2.ix or{}if ix.winged and a2.body=="EN"then out.wg=true end
if ix.parachute then out.pc=true end
if ix.mega then out.mg=true end
if ix.key then out.ky=true end
if ix.stack then out.rd=true end
end
return out
end
G.wants_of=aJ
local function setting(id)
local d=G.SET[id]
local s={id=id,name=d.name,help=d.help,def=d.def or 0,fw=true}if id=="ct"then
local steps={{0,"nothing"}}for _,c in ipairs(fb.CONTENTS)do
local row=c.coin==nil and OF.spawner.find(c.key)or nil
if c.same==nil and(c.coin~=nil or row~=nil)then steps[#steps+1]={c.id,G.content_name(c)}end
end
s.steps=steps
else
s.steps=d.steps
end
return s
end
G.composed={}
function G.compose()
local S,aq=OF.spawner,OF.forgeprops
if not OF.util.asks(S,"find")or not OF.util.asks(aq,"register")then return 0 end
local aX,keys={},{}for _,row in ipairs(S.LIST or{})do
local w=aJ(row.key)if next(w)~=nil and row.bhv~=nil then
keys[#keys+1]=row
local u=aX[row.bhv]or{}for id in pairs(w)do u[id]=true end
aX[row.bhv]=u
end
end
local n=0
for _,row in ipairs(keys)do
local want=aX[row.bhv]
local aj=aq.SCHEMA[row.key]or row.props or{}
local have={}for _,s in ipairs(aj)do have[s.id]=true end
local added=false
for _,id in ipairs(G.ORDER)do
if want[id]and not have[id]and#aj<aq.MOST then
aj[#aj+1]=setting(id)added=true
end
end
if added or aq.SCHEMA[row.key]==nil then
if aq.register(row.key,aj)then
G.composed[row.key]=true
n=n+1
end
end
end
G.composedCount=n
return n
end
local function O(o)
local bd=OF.forgeprops
local aK=OF.util.asks(bd,"schema_of")and bd.schema_of(o)or nil
if aK==nil then return nil end
for _,s in ipairs(aK)do if s.fw then return aK end end
return nil
end
G.schema_of=O
local function has(a4,id)if a4==nil then return false end
for _,s in ipairs(a4)do if s.id==id then return true end end
return false
end
G.has=has
local ah=setmetatable({},{__mode="k"})G.recs=ah
G.stats={tracked=0,claims=0,drops=0,released=0,hops=0,rides=0,pipes=0,fired=0}
local aY=OF.forgeprops~=nil and OF.forgeprops.FIELD or 0x8A
local bQ=OF.forgeprops~=nil and OF.forgeprops.MARK or 0x4F5072
local function aa(o)return aI~=nil and aI(o,aY)==bQ
end
local function P(o)
local aL=ah[o]
local bI=floor(tonumber(o.oSyncID)or 0)if aL~=nil and aL.sid==bI and aL.schema~=nil then return aL end
local a5=O(o)if a5==nil then
ah[o]=nil
return nil
end
aL={o=o,sid=bI,schema=a5,vis={},wake=0,key=OF.forgeprops.key_of(o)}ah[o]=aL
G.stats.tracked=G.stats.tracked+1
return aL
end
G.rec_of=P
local function R(o,bt)
OF.forgeprops.watch(o,bt,bt.schema)return bt.props
end
function G.contents_of(o)if o==nil or not aa(o)then return 0,1,0 end
local bJ=P(o)if bJ==nil then return 0,1,0 end
local p=R(o,bJ)return p.ct or 0,p.cn or 1,p.ky or 0
end
function G.block_content(o,byte)
local ct,cn=G.contents_of(o)if ct>0 and fb.CONTENT_AT[ct]~=nil then return ct,cn end
if byte~=nil and fb.CONTENT_AT[byte]~=nil then return byte,1 end
return 0,1
end
function G.release(b_,b0,ky,x,y,z,yaw,bu)
local S=OF.spawner
if not OF.util.asks(S,"spawn_at")then return 0 end
local c=fb.CONTENT_AT[b_ or 0]
local n=math.max(1,floor(tonumber(b0)or 1))
local made=0
S.releasing=true
if c~=nil and c.coin~=nil then
local coins=math.min(G.COINS_MOST,c.coin*n)
local m=gMarioStates[0]for i=1,coins do
if bu and m~=nil and OF.util.asks(fb,"coins_to_me")then
fb.coins_to_me(1)made=made+1
elseif bu and m~=nil and id_bhvYellowCoin~=nil then
if OF.slots.spawn_non_sync(id_bhvYellowCoin,E_MODEL_YELLOW_COIN,m.pos.x,m.pos.y+60,m.pos.z,nil)~=nil then
made=made+1
end
else
local a=i*0x10000/coins
local ok,o=pcall(S.spawn_at,"coin",x+sins(a)*60,y+40,z+coss(a)*60,yaw)if ok and o~=nil then made=made+1 end
end
end
elseif c~=nil then
for i=1,math.min(G.MOST_OUT,n)do
local a=(i-1)*0x10000/n
local r=n>1 and 70 or 0
local o
if OF.util.asks(fb,"spawn_content")then
o=fb.spawn_content(c,x+sins(a)*r,y,z+coss(a)*r,yaw)S.releasing=true
else
local ok,got=pcall(S.spawn_at,c.key,x+sins(a)*r,y,z+coss(a)*r,yaw)o=ok and got or nil
end
if o~=nil then made=made+1 end
end
end
if(ky or 0)==1 then
local ok,o=pcall(S.spawn_at,G.KEY,x,y+60,z,yaw)if ok and o~=nil then made=made+1 end
end
S.releasing=false
G.stats.released=G.stats.released+made
return made
end
local function av(o,bw)
local fs=OF.forgestate
if not OF.util.asks(fs,"token")then return true end
local bK=fs.token(o.oPosX,o.oPosY,o.oPosZ)if fs.has(fs.flags(bK),fs.SPENT)then return false end
if bw.askedAt~=nil and N()-bw.askedAt<90 then return false end
bw.askedAt=N()fs.ask(bK,"U")return true
end
function G.below(o,top)if o==nil or not aa(o)then return false end
local bx=P(o)if bx==nil then return false end
local p=R(o,bx)if(p.ct or 0)==0 or not av(o,bx)then return false end
return G.release(p.ct,p.cn,0,o.oPosX,top or(o.oPosY+200),o.oPosZ,o.oFaceAngleYaw,true)>0
end
function G.touched(o)if o==nil or not aa(o)then return false end
local bL=P(o)if bL==nil then return false end
local p=R(o,bL)if(p.ct or 0)==0 then return false end
return G.release(p.ct,p.cn,0,o.oPosX,o.oPosY+80,o.oPosZ,o.oFaceAngleYaw,true)>0
end
function G.fires(o,bz,x,y,z,yaw,bE)
local bU=G.contents_of(o)if bU==0 then return false end
local aw=P(o)if aw==nil then return false end
if aw.lastShot==bz then return true end
aw.lastShot=bz
if not bE or not OF.forgeix.owns(o)then return true end
aw.out=aw.out or{}
local aG={}for _,t in ipairs(aw.out)do if t.activeFlags~=0 then aG[#aG+1]=t end end
aw.out=aG
if#aG>=G.PIPE_ALIVE then return true end
local S=OF.spawner
local c=fb.CONTENT_AT[bU]if c==nil then return true end
S.releasing=true
local ok,t=pcall(S.spawn_at,c.coin~=nil and"coin"or c.key,x,y,z,yaw)S.releasing=false
if ok and t~=nil then
aw.out[#aw.out+1]=t
if OF.forgeix.owns(t)then
t.oMoveAngleYaw=floor(yaw or 0)%0x10000
t.oForwardVel=34
t.oVelY=12
end
G.stats.fired=G.stats.fired+1
end
return true
end
G.PACKET="fwdrop"
local X={}G.claims=X
local function aC()
local bV=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
return bV~=nil and floor(tonumber(bV.globalIndex)or 0)or 0
end
local function ax(id,g,d)
local c=X[id]if c==nil then
c={at=N(),best=g,ct=d.ct,cn=d.cn,ky=d.ky,x=d.x,y=d.y,z=d.z,yaw=d.yaw}X[id]=c
elseif g<c.best then
c.best=g
end
return c
end
function G.authority()
local bf=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if bf==nil then return 0 end
local best=floor(tonumber(bf.globalIndex)or 0)for _,e in ipairs(OF.util.connected_players())do
local np=e.np
if np~=nil and np.currLevelNum==bf.currLevelNum and np.currAreaIndex==bf.currAreaIndex
and type(np.globalIndex)=="number"and np.globalIndex<best then
best=np.globalIndex
end
end
return best
end
G.dropLog={}
function G.died(o,bA)
local p=R(o,bA)bA.dead=true
if(p.ct or 0)==0 and(p.ky or 0)==0 then return false end
local d={ct=p.ct or 0,cn=p.cn or 1,ky=p.ky or 0,x=o.oPosX,y=o.oPosY+20,z=o.oPosZ,yaw=floor(o.oFaceAngleYaw or 0)%0x10000}
local id=floor(tonumber(bA.sid)or 0)if id==0 then
G.release(d.ct,d.cn,d.ky,d.x,d.y,d.z,d.yaw,false)return true
end
local me=aC()
local c=ax(id,me,d)if not c.mine then
c.ct,c.cn,c.ky,c.x,c.y,c.z,c.yaw=d.ct,d.cn,d.ky,d.x,d.y,d.z,d.yaw
end
c.mine=true
local data={ofp=G.PACKET,id=id,g=me,ct=d.ct,cn=d.cn,ky=d.ky,x=floor(d.x),y=floor(d.y),z=floor(d.z),yaw=d.yaw}if OF.util.asks(OF.spawner,"mover_stamp_room")then data=OF.spawner.mover_stamp_room(data)end
OF.util.send_all(data)G.stats.claims=G.stats.claims+1
return true
end
function G.hear_claim(data)if type(data)~="table"then return false end
if OF.util.asks(OF.spawner,"mover_in_my_room")and not OF.spawner.mover_in_my_room(data)then return false end
local id=floor(tonumber(data.id)or 0)if id<=0 then return false end
ax(id,floor(tonumber(data.g)or 99),data)return true
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET,{fields={id="int",g="int",ct="int",cn="int",ky="int",x="int",y="int",z="int",yaw="int",l="int?",a="int?"}},G.hear_claim)end
function G.claims_due()
local now=N()
local me=aC()for id,c in pairs(X)do
if now-c.at>=G.CLAIM_WAIT then
local F=OF.forge
local bg=OF.util.asks(F,"gone_recent")and F.gone_recent(id)and now-c.at<G.CLAIM_WAIT+60
if not c.done and not bg and G.authority()==me then
c.done=true
local made=G.release(c.ct,c.cn,c.ky,c.x,c.y,c.z,c.yaw,false)G.stats.drops=G.stats.drops+1
local bh=G.dropLog
bh[#bh+1]=string.format("%.0f:ct%.0f/cn%.0f/ky%.0f/mine%s/made%.0f",id,c.ct or 0,c.cn or 1,c.ky or 0,tostring(c.mine==true),made)if#bh>8 then table.remove(bh,1)end
end
if not bg then c.done=true end
if now-c.at>300 then X[id]=nil end
end
end
end
G.MODELS={wingr="of_fw_wingr_geo",wingl="of_fw_wingl_geo",chute="of_fw_chute_geo",key="of_fw_key_geo"}
local aM={}
function G.model(key)
local id=aM[key]if id~=nil then return id or nil end
local name=G.MODELS[key]
local got=name~=nil and at_load("smlua_model_util_get_id",name)or nil
if type(got)~="number"or(E_MODEL_ERROR_MODEL~=nil and got==E_MODEL_ERROR_MODEL)then got=false end
aM[key]=got
return got or nil
end
function G.content_model(c)if c==nil then return nil end
if c.coin~=nil then return E_MODEL_YELLOW_COIN end
local row=OF.spawner.find(c.key)
local model=row~=nil and row.model or nil
if type(model)~="number"then return nil end
if OF.util.asks(OF.forgelook,"safe_model")then model=OF.forgelook.safe_model(model)or model end
return model
end
local ak,aD,aE,aA,aN=1,2,3,4,5
local function ad(p)
local h=math.max(40,tonumber(p.hitboxHeight)or 0)
local r=math.max(30,tonumber(p.hitboxRadius)or 0)
local s=p.header~=nil and p.header.gfx~=nil and p.header.gfx.scale~=nil and p.header.gfx.scale.y or 1
if h<=40 and s>0 then h=40*s end
return h,r
end
local function a8(o)o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)o.oIntangibleTimer=-1
o.oInteractType=0
end
local function a9(o)
local p=o.parentObj
local kind=floor(tonumber(o.oBehParams)or 0)
local ay=p~=nil and p~=o and p.activeFlags~=0 and ah[p]or nil
if ay==nil or ay.vis==nil or ay.vis[kind]~=o then
OF.util.optional("obj_mark_for_deletion",nil,o)return
end
local h,r=ad(p)
local yaw=floor(p.oFaceAngleYaw or 0)
local t=N()
local cy,sy=coss(yaw),sins(yaw)if kind==ak or kind==aD then
local ba=kind==ak and 1 or-1
local ox,oy,oz=ba*r*0.40,h*0.62,-r*0.22
o.oPosX=p.oPosX+ox*cy+oz*sy
o.oPosY=p.oPosY+oy
o.oPosZ=p.oPosZ-ox*sy+oz*cy
local bM=(tonumber(p.oVelY)or 0)~=0
local beat=bb(t*(bM and 0.62 or 0.22)+ba*0.1)o.oFaceAngleYaw=yaw%0x10000
o.oFaceAnglePitch=0
o.oFaceAngleRoll=floor(ba*(0x0400+beat*(bM and 0x1A00 or 0x0A00)))%0x10000
local k=math.max(0.45,math.min(3.2,r/62))
OF.util.optional("obj_scale",nil,o,k)elseif kind==aE then
local open=ay.chuteOpen==true
ay.chuteK=math.max(0,math.min(1,(ay.chuteK or 0)+(open and 0.12 or-0.08)))
local k=ay.chuteK
o.oPosX,o.oPosY,o.oPosZ=p.oPosX,p.oPosY+h*0.9,p.oPosZ
o.oFaceAngleYaw=yaw%0x10000
o.oFaceAngleRoll=floor(bb(t*0.07)*0x0500)%0x10000
local bR=math.max(0.5,math.min(2.6,r/60))if k<=0.01 then
OF.util.optional("obj_scale",nil,o,0.01)else
OF.util.optional("obj_scale_xyz",nil,o,bR*(0.4+0.6*k),bR*k,bR*(0.4+0.6*k))end
elseif kind==aA then
o.oPosX,o.oPosY,o.oPosZ=p.oPosX,p.oPosY+h+50+8*bb(t*0.09),p.oPosZ
o.oFaceAngleYaw=(t*0x300)%0x10000
elseif kind==aN then
if not ag()then
ay.vis[kind]=nil
OF.util.optional("obj_mark_for_deletion",nil,o)return
end
local up=(ay.vis[aA]~=nil)and 130 or 70
o.oPosX,o.oPosY,o.oPosZ=p.oPosX,p.oPosY+h+up+10*bb(t*0.1),p.oPosZ
o.oFaceAngleYaw=(t*0x200)%0x10000
end
end
G.KID_BHV=at_load("hook_behavior",nil,OBJ_LIST_UNIMPORTANT or 8,false,a8,a9,"of fw kid")
local function bB(k,o,kind)return k~=nil and k.activeFlags~=0 and k.parentObj==o
and floor(tonumber(k.oBehParams)or-1)==kind
and OF.util.optional("obj_has_behavior_id",0,k,G.KID_BHV)~=0
end
G.ours=bB
local function ab(o,ao,kind,on,model,scale)
local have=ao.vis[kind]if have~=nil and not bB(have,o,kind)then
ao.vis[kind],have=nil,nil
elseif have~=nil and model~=nil and ao.visModel~=nil and ao.visModel[kind]~=model then
OF.util.optional("obj_mark_for_deletion",nil,have)ao.vis[kind],have=nil,nil
end
if not on then
if have~=nil then
OF.util.optional("obj_mark_for_deletion",nil,have)ao.vis[kind]=nil
end
return nil
end
if have~=nil or G.KID_BHV==nil or model==nil then return have end
local k=OF.slots.spawn_non_sync(G.KID_BHV,model,o.oPosX,o.oPosY,o.oPosZ,function(n)n.oBehParams=kind
n.parentObj=o
end)if k==nil then return nil end
k.parentObj=o
k.oBehParams=kind
if scale~=nil then OF.util.optional("obj_scale",nil,k,scale)end
ao.vis[kind]=k
ao.visModel=ao.visModel or{}ao.visModel[kind]=model
return k
end
local function bi(o,aF,p)ab(o,aF,ak,(p.wg or 0)==1,G.model("wingr"))ab(o,aF,aD,(p.wg or 0)==1,G.model("wingl"))ab(o,aF,aE,(p.pc or 0)==1,G.model("chute"),0.01)
local aO=(p.ky or 0)==1 and G.model("key")or nil
ab(o,aF,aA,aO~=nil,aO,1.3)
local c=fb.CONTENT_AT[p.ct or 0]
local near=false
if ag()and c~=nil and G.CONTAINERS[aF.key or""]~="block"then
local bj=gLakituState~=nil and gLakituState.pos or nil
near=bj~=nil and(bj.x-o.oPosX)^2+(bj.y-o.oPosY)^2+(bj.z-o.oPosZ)^2<G.ICON_REACH^2
end
local aZ=ab(o,aF,aN,near,near and G.content_model(c)or nil,c~=nil and c.coin~=nil and 0.8 or 0.45)if aZ~=nil and aF.iconDressed~=aZ and c~=nil and c.coin==nil then
aF.iconDressed=aZ
if OF.util.asks(OF.forge,"dress_like_pet")then
OF.forge.dress_like_pet(aZ,(OF.spawner.find(c.key)or{}).model)end
end
end
local HB={"hitboxRadius","hitboxHeight","hurtboxRadius","hurtboxHeight","hitboxDownOffset"}
local function bS(o,U,on)
local bN=o.header~=nil and o.header.gfx or nil
if bN==nil then return end
local sc=bN.scale
if not on then
if U.megaBase~=nil then
local b=U.megaBase
if a1(sc.x-U.megaSet)<1e-3 then sc.x,sc.y,sc.z=b[1],b[2],b[3]end
if U.hbBase~=nil and a1((o.hitboxRadius or 0)-U.hbSet)<1e-3 then
for i,f in ipairs(HB)do o[f]=U.hbBase[i]end
end
U.megaBase,U.hbBase=nil,nil
end
return
end
local k=G.MEGA
if U.megaBase==nil or a1(sc.x-U.megaSet)>1e-3 then U.megaBase={sc.x,sc.y,sc.z}end
local b=U.megaBase
sc.x,sc.y,sc.z=b[1]*k,b[2]*k,b[3]*k
U.megaSet=sc.x
if U.hbBase==nil or a1((o.hitboxRadius or 0)-U.hbSet)>1e-3 then
local hb={}for i,f in ipairs(HB)do hb[i]=tonumber(o[f])or 0 end
U.hbBase=hb
end
for i,f in ipairs(HB)do o[f]=U.hbBase[i]*k end
U.hbSet=o.hitboxRadius or 0
end
local function ap(o)
local flags=floor(tonumber(o.oMoveFlags)or 0)if OBJ_MOVE_ON_GROUND~=nil and OF.util.has_flag(flags,OBJ_MOVE_ON_GROUND)then return true end
if OBJ_MOVE_LANDED~=nil and OF.util.has_flag(flags,OBJ_MOVE_LANDED)then return true end
return a1((o.oPosY or 0)-(o.oFloorHeight or-20000))<10 and(tonumber(o.oVelY)or 0)<=0
end
local function bT(o,az)
local b1=OF.forgeix
local base=az.base
if base~=nil and(base.activeFlags==0 or base==o or base.oSyncID~=az.baseSid)then base,az.base=nil,nil end
if base==nil and(az.baseAsked==nil or N()-az.baseAsked>15)then
az.baseAsked=N()
local best,bk=nil,-1e9
local bl=OF.forgeix.owns(o)and 160 or 360
local row=OF.spawner.find(az.key or"")
local b=row~=nil and row.bhv~=nil and at_load("obj_get_first_with_behavior_id",row.bhv)or nil
local guard=0
while b~=nil and guard<200 do
guard=guard+1
if b~=o and b.activeFlags~=0 then
local dx,dz,dy=b.oPosX-o.oPosX,b.oPosZ-o.oPosZ,o.oPosY-b.oPosY
local bW=ah[b]if dx*dx+dz*dz<bl*bl and dy>-20 and dy<600 and b.oPosY>bk
and(bW==nil or bW.base~=o)then
best,bk=b,b.oPosY
end
end
b=at_load("obj_get_next_with_same_behavior_id",b)end
az.base,az.baseSid=best,best~=nil and best.oSyncID or nil
base=best
end
if base==nil then return end
local h=ad(base)+G.RIDE_GAP
local tx,ty,tz=base.oPosX,base.oPosY+h,base.oPosZ
if b1.carry(o,tx-o.oPosX,ty-o.oPosY,tz-o.oPosZ,0)then
o.oVelY=0
G.stats.rides=G.stats.rides+1
else
o.oPosX,o.oPosY,o.oPosZ=tx,ty,tz
o.oVelY=0
end
end
local al=setmetatable({},{__mode="k"})G.holders=al
G.IDLE_EVERY=16
G.UNMARKED_EVERY=32
local tick=0
local function aT(bO,p)return(p.ct or 0)==0 and(p.ky or 0)==0 and(p.wg or 0)==0 and(p.pc or 0)==0
and(p.mg or 0)==0 and(p.rd or 0)==0 and bO.megaBase==nil and next(bO.vis)==nil
end
local function after(o)
local J=ah[o]if J~=nil and J.wake>tick then return end
if not aa(o)then
if J==nil or not J.unmarked then
ah[o]={unmarked=true,wake=tick+G.UNMARKED_EVERY}else
J.wake=tick+G.UNMARKED_EVERY
end
return
end
if not(o.activeFlags==0 and J~=nil and J.schema~=nil)then J=P(o)end
if J==nil then return end
local p=R(o,J)if o.activeFlags==0 then
local F=OF.forge
local taken=J.liveAtEnd==false
or(OF.util.asks(F,"gone_recent")and F.gone_recent(floor(tonumber(J.sid)or 0)))if not J.dead and not taken then G.died(o,J)end
if not J.dead and(p.rd or 0)==1 then
G.stats.riderEnd=string.format("t%.0f/act%.0f/hp%.0f/int%.0f/taken%s/par%s",tick,floor(tonumber(o.oAction)or-1),floor(tonumber(o.oHealth)or-1),floor(tonumber(o.oInteractStatus)or 0),tostring(taken),tostring(o.parentObj==o))end
J.dead=true
return
end
if aT(J,p)then
J.wake=tick+G.IDLE_EVERY
return
end
J.wake=0
J.n=(J.n or 0)+1
if(p.ct or 0)>0 or(p.ky or 0)>0 then
al[o]=J
if J.liveAtEnd==nil then J.liveAtEnd=true end
end
if(p.mg or 0)==1 or J.megaBase~=nil then bS(o,J,(p.mg or 0)==1)end
if(p.rd or 0)==1 then bT(o,J)end
local bF=OF.forgeix
if(p.wg or 0)==1 and(p.rd or 0)==0 then
local beat=floor((bF.clock()+J.sid)/G.HOP_EVERY)if beat~=J.hopBeat and ap(o)and bF.owns(o)then
J.hopBeat=beat
if bF.lift(o,G.HOP_VY*((p.mg or 0)==1 and 1.3 or 1),2,"winged")then
G.stats.hops=G.stats.hops+1
G.stats.hopBeat=beat
end
end
end
if(p.pc or 0)==1 then
local aU=(tonumber(o.oVelY)or 0)<-2 and not ap(o)J.chuteOpen=aU or(J.chuteOpen and not ap(o))if aU then bF.lift(o,G.CHUTE_VY,0,"chute")end
end
if J.dressedAt==nil or N()-J.dressedAt>=G.WALK_EVERY or J.propsStamp~=J.dressedStamp then
J.dressedAt,J.dressedStamp=N(),J.propsStamp
bi(o,J,p)end
end
G.after=after
G.installed={}do
local bC={}
local keys={}for key in pairs(G.HOOKED)do keys[#keys+1]=key end
table.sort(keys)for _,key in ipairs(keys)do
local name=G.HOOKED[key]
local bhv=_G[name]if bhv~=nil and not bC[name]then
bC[name]=true
local script=at_load("get_behavior_from_id",bhv)
local list=script~=nil and at_load("get_object_list_from_behavior",script)or nil
for _,e in ipairs((OF.enemies or{}).ROSTER or{})do
if e.bhv==bhv and e.list~=nil then list=e.list end
end
if list~=nil and at_load("hook_behavior",bhv,list,false,nil,after)~=nil then
G.installed[#G.installed+1]=name
end
end
end
end
G.walked={}
local aP,aQ=-1000,-1
local function a6()
local out={}for key,aV in pairs(G.CONTAINERS)do
if aV~="dies"and aV~="block"then
local row=OF.spawner.find(key)if row~=nil and row.bhv~=nil then out[#out+1]=row.bhv end
end
end
return out
end
function G.walk()
local bn=OF.forgeprops
aP=N()aQ=(bn.sent or 0)+(bn.heard or 0)G.bhvs=G.bhvs or a6()
local list={}for _,bhv in ipairs(G.bhvs)do
local o=at_load("obj_get_first_with_behavior_id",bhv)
local guard=0
while o~=nil and guard<200 do
guard=guard+1
if o.activeFlags~=0 and aa(o)then
local bo=P(o)if bo~=nil then
local p=R(o,bo)if not aT(bo,p)then bi(o,bo,p)end
if(p.ct or 0)>0 then list[#list+1]=o end
end
end
o=at_load("obj_get_next_with_same_behavior_id",o)end
end
G.walked=list
end
local function aS()
local m=gMarioStates[0]if m==nil or ACT_FLAG_ON_POLE==nil or not OF.util.has_flag(m.action or 0,ACT_FLAG_ON_POLE)then return end
local t=m.usedObj
if t==nil or t.activeFlags==0 or not aa(t)then return end
local bp=P(t)if bp==nil or G.CONTAINERS[bp.key or""]~="climb"then return end
local p=R(t,bp)if(p.ct or 0)==0 or not av(t,bp)then return end
local h=math.max(400,tonumber(t.hitboxHeight)or 0)G.release(p.ct,p.cn,0,t.oPosX+80,t.oPosY+h,t.oPosZ,t.oFaceAngleYaw,true)end
local function bG()if ag()then return end
local now=N()for _,o in ipairs(G.walked)do
local ae=o.activeFlags~=0 and ah[o]or nil
if ae~=nil and G.CONTAINERS[ae.key or""]=="pipe"and OF.forgeix.owns(o)then
if ae.pipeAt==nil then ae.pipeAt=now-G.PIPE_EVERY+45 end
if now-ae.pipeAt>=G.PIPE_EVERY then
ae.pipeAt=now
ae.out=ae.out or{}
local aH={}for _,t in ipairs(ae.out)do if t.activeFlags~=0 then aH[#aH+1]=t end end
ae.out=aH
local p=ae.props or{}
local c=fb.CONTENT_AT[p.ct or 0]if c~=nil and#aH<G.PIPE_ALIVE then
local h=math.max(160,tonumber(o.hitboxHeight)or 0)
local S=OF.spawner
S.releasing=true
local ok,t=pcall(S.spawn_at,c.coin~=nil and"coin"or c.key,o.oPosX,o.oPosY+h+20,o.oPosZ,o.oFaceAngleYaw)S.releasing=false
if ok and t~=nil then
ae.out[#ae.out+1]=t
if OF.forgeix.owns(t)then t.oVelY=30 end
G.stats.pipes=G.stats.pipes+1
end
end
end
end
end
end
hook_event(HOOK_UPDATE,function()tick=tick+1
G.tick=tick
for o,bX in pairs(al)do
local live=o.activeFlags~=0
bX.liveAtEnd=live
if not live then al[o]=nil end
end
if next(X)~=nil then G.claims_due()end
local a_=OF.forgeprops
if not OF.util.asks(a_,"watch")then return end
local now=N()if now-aP>=G.WALK_EVERY or(a_.sent or 0)+(a_.heard or 0)~=aQ then G.walk()end
aS()if#G.walked>0 then bG()end
end,{group="FREE",lend="of_forgewithin.lua"})hook_event(HOOK_ON_MODS_LOADED,function()G.compose()end,{group="FREE",lend="of_forgewithin.lua"})hook_event(HOOK_ON_LEVEL_INIT,function()if G.composedCount==nil or G.composedCount==0 then G.compose()end
for id in pairs(X)do X[id]=nil end
G.walked={}aP=-1000
end,{group="FREE",lend="of_forgewithin.lua"})G.GESTURE_R=150
G.GESTURE_UP=500
function G.under(aR)
local F=OF.forge
if aR==nil or F==nil then return nil end
local best,bq=nil,math.huge
for _,e in ipairs(F.placed or{})do
local t=e.object
if t~=nil and t~=aR and t.activeFlags~=0 and aa(t)and O(t)~=nil then
local dx,dz=t.oPosX-aR.oPosX,t.oPosZ-aR.oPosZ
local dy=aR.oPosY-t.oPosY
local _,r=ad(t)
local d2=dx*dx+dz*dz
if dy>-60 and dy<G.GESTURE_UP and d2<(G.GESTURE_R+r)^2 and d2<bq then
best,bq=t,d2
end
end
end
return best
end
G.pending=nil
function G.gesture()
local F=OF.forge
if F==nil or F.held==nil then return false end
if OF.util.asks(F,"foreign_held")and F.foreign_held()then return false end
local target=G.under(F.held)if target==nil then return false end
local bY=OF.panel
if not OF.util.asks(bY,"show")then return false end
G.pending={held=F.held,key=F.heldKey,target=target}if not bY.open then bY.show()end
if not bY.open then
G.pending=nil
return false
end
bY.go("forgewithin")
OF.sounds.ui("select",OF.sounds.PICK)return true
end
local function T()
local g=G.pending
local F=OF.forge
return g~=nil and F~=nil and F.held==g.held and g.held.activeFlags~=0 and g.target.activeFlags~=0
end
local function ai()G.pending=nil
if OF.util.asks(OF.panel,"close")and OF.panel.open then OF.panel.close()end
end
function G.put_inside()if not T()then return false,"Hold a thing over another first."end
local g=G.pending
local id=G.CONTENT_OF_KEY[g.key or""]if id==nil then return false,"That one cannot go inside a thing."end
if not has(O(g.target),"ct")then return false,"Nothing can go inside that one."end
local ok,why=OF.forgeprops.set(g.target,"ct",id)if not ok then return false,why end
OF.forge.delete_held()ai()return true
end
function G.ride_on()if not T()then return false,"Hold a thing over another first."end
local g=G.pending
local aB,target=g.held,g.target
if not has(O(aB),"rd")then return false,"That one cannot ride on a thing."end
local h=ad(target)+G.RIDE_GAP
aB.oPosX,aB.oPosY,aB.oPosZ=target.oPosX,target.oPosY+h,target.oPosZ
OF.forge.drop()
local ok,why=OF.forgeprops.set(aB,"rd",1)
local hr=P(aB)if hr~=nil then hr.base,hr.baseSid=target,target.oSyncID end
ai()if not ok then return false,why end
return true
end
function G.toggle(id)if not T()then return false,"Hold a thing over another first."end
local t=G.pending.target
if not has(O(t),id)then return false,"That one cannot have that."end
local bP=P(t)
local p=bP~=nil and R(t,bP)or{}return OF.forgeprops.set(t,id,(p[id]or 0)==1 and 0 or 1)end
function G.just_drop()
local ok=T()ai()if ok then OF.forge.drop()end
return true
end
local bs={{"wg","Give it wings","Take its wings off"},{"mg","Make it Mega","Back to its own size"},{"pc","Give it a parachute","Take its parachute off"},{"ky","It carries a key","It carries no key"},}
function G.build_page(panel)
local rows={}if not T()then
table.insert(rows,panel.info_row(OF.lang.t("Hold a thing over another and press B"),
OF.lang.t("put it inside, give it wings, make it Mega, ride on it")))table.insert(rows,panel.back_row())return rows
end
local g=G.pending
local aW=OF.spawner.find(g.key or"")
local a0=P(g.target)
local bD=a0~=nil and OF.spawner.find(a0.key or"")or nil
local bH=OF.lang.t(bD~=nil and bD.name or"that one")table.insert(rows,panel.header_row(OF.lang.fill("@ over @",OF.lang.t(aW~=nil and aW.name or"it"),bH)))
local a7=O(g.target)
local p=a0~=nil and R(g.target,a0)or{}if has(a7,"ct")and G.CONTENT_OF_KEY[g.key or""]~=nil then
local now=fb.CONTENT_AT[p.ct or 0]table.insert(rows,panel.with_help(panel.gated_row("spawn_object",OF.lang.t("Put it inside"),255,230,140,
function()OF.util.report(G.put_inside())end),
OF.lang.fill("it comes out when that one is hit, broken or beaten (now: @)",OF.lang.t(G.content_name(now)))))end
if has(O(g.held),"rd")then
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",OF.lang.t("Ride on it"),200,255,200,
function()OF.util.report(G.ride_on())end),OF.lang.t("put it down on top - it goes where that one goes")))end
for _,t in ipairs(bs)do
if has(a7,t[1])then
local on=(p[t[1]]or 0)==1
local id=t[1]table.insert(rows,panel.with_help(panel.gated_row("spawn_object",OF.lang.t(on and t[3]or t[2]),255,255,255,function()OF.util.report(G.toggle(id))end),OF.lang.t(G.SET[id].help)))end
end
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",OF.lang.t("Just put it down"),220,220,220,
function()OF.util.report(G.just_drop())end),OF.lang.t("put down where it is, nothing changed")))table.insert(rows,panel.back_row())return rows
end
function G.ready()return type(G.release)=="function"and type(G.gesture)=="function"and G.KID_BHV~=nil
end
