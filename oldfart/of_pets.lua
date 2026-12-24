OF=OF or{}
OF.pets=OF.pets or{}
local G=OF.pets
local aj="ofPet"G.ROW_KEY=aj
local aM="pet"G.STORE_KEY=aM
local ae="fun_self"G.CATALOGUE={{key="goomba",group="enemies",name="Goomba",model=E_MODEL_GOOMBA,anims="goomba_seg8_anims_0801DA4C",walk=0,idle=0,walkRate=0.12,idleAccel=1.0,scale=0.8},{key="buddy",group="friends",name="Bob-omb Buddy",model=E_MODEL_BOBOMB_BUDDY,anims="bobomb_seg8_anims_0802396C",walk=0,idle=0,walkRate=0.1,idleAccel=0.5,scale=0.7},{key="koopa",group="friends",name="Koopa",model=E_MODEL_KOOPA_WITHOUT_SHELL,anims="koopa_seg6_anims_06011364",walk=3,idle=7,walkRate=0.09,idleAccel=1.0,scale=0.9},{key="chuckya",group="enemies",name="Chuckya",model=E_MODEL_CHUCKYA,anims="chuckya_seg8_anims_0800C070",walk=4,idle=4,walkRate=0.08,idleAccel=0.4,scale=0.8},{key="penguin",group="friends",name="Baby penguin",model=E_MODEL_PENGUIN,anims="penguin_seg5_anims_05008B74",walk=0,idle=3,walkRate=0.1,idleAccel=1.0,scale=1.0},{key="yoshi",group="friends",name="Yoshi",model=E_MODEL_YOSHI,anims="yoshi_seg5_anims_05024100",walk=1,idle=0,walkRate=0.08,idleAccel=1.0,scale=0.5},{key="mips",group="friends",name="Mips",model=E_MODEL_MIPS,anims="mips_seg6_anims_06015634",walk=1,idle=0,walkRate=0.07,idleAccel=1.0,scale=0.8},{key="scuttlebug",group="enemies",name="Scuttlebug",model=E_MODEL_SCUTTLEBUG,anims="scuttlebug_seg6_anims_06015064",walk=0,idle=0,walkRate=0.1,idleAccel=0.3,scale=0.5},{key="ukiki",group="friends",name="Ukiki",model=E_MODEL_UKIKI,anims="ukiki_seg5_anims_05015784",walk=0,idle=9,walkRate=0.07,idleAccel=1.0,scale=0.8},{key="chomp",group="enemies",name="Chain Chomp",model=E_MODEL_CHAIN_CHOMP,anims="chain_chomp_seg6_anims_06025178",walk=0,idle=0,walkRate=0.05,idleAccel=0.6,scale=0.45,hop=true,lift=120},{key="boo",group="air",name="Boo",model=E_MODEL_BOO,scale=0.55,fly=true,hover=90,wobble=true},{key="klepto",group="air",name="Klepto",model=E_MODEL_KLEPTO,anims="klepto_seg5_anims_05008CFC",walk=0,idle=0,walkRate=0.03,idleAccel=1.0,scale=0.38,fly=true,hover=170},{key="hoot",group="air",name="Hoot",model=E_MODEL_HOOT,anims="hoot_seg5_anims_05005768",walk=0,idle=0,walkRate=0.03,idleAccel=1.0,scale=0.45,fly=true,hover=160},{key="bird",group="air",name="Bird",model=E_MODEL_BIRDS,anims="birds_seg5_anims_050009E8",walk=0,idle=0,walkRate=0.03,idleAccel=1.0,scale=0.7,fly=true,hover=150},{key="butterfly",group="air",name="Butterfly",model=E_MODEL_BUTTERFLY,anims="butterfly_seg3_anims_030056B0",walk=0,idle=0,walkRate=0.03,idleAccel=1.0,scale=1.65,fly=true,hover=120},{key="fish",group="water",name="Fish",model=E_MODEL_FISH,anims="blue_fish_seg3_anims_0301C2B0",walk=0,idle=0,walkRate=0.05,idleAccel=1.0,scale=0.9,fly=true,hover=110},{key="toad",group="friends",name="Toad",model=E_MODEL_TOAD,anims="toad_seg6_anims_0600FB58",walk=6,idle=6,walkRate=0.05,idleAccel=1.0,scale=0.9},{key="peach",group="friends",name="Princess Peach",model=E_MODEL_PEACH,anims="peach_seg5_anims_0501C41C",walk=11,idle=11,walkRate=0.05,idleAccel=1.0,scale=0.85},{key="moneybags",group="friends",name="Moneybags",model=E_MODEL_MONEYBAG,anims="moneybag_seg6_anims_06005E5C",walk=0,idle=0,walkRate=0.08,idleAccel=0.5,scale=0.6,hop=true},{key="bobomb",group="enemies",name="Black Bob-omb",model=E_MODEL_BLACK_BOBOMB,anims="bobomb_seg8_anims_0802396C",walk=0,idle=0,walkRate=0.1,idleAccel=0.5,scale=0.7},{key="shelledkoopa",group="enemies",name="Shelled Koopa",model=E_MODEL_KOOPA_WITH_SHELL,anims="koopa_seg6_anims_06011364",walk=9,idle=9,walkRate=0.09,idleAccel=0.99,scale=0.9},{key="bully",group="enemies",name="Bully",model=E_MODEL_BULLY,anims="bully_seg5_anims_0500470C",walk=0,idle=0,walkRate=0.07,idleAccel=0.4,scale=0.55},{key="spiny",group="enemies",name="Spiny",model=E_MODEL_SPINY,anims="spiny_seg5_anims_05016EAC",walk=0,idle=0,walkRate=0.1,idleAccel=0.5,scale=0.7,lift=-17},{key="montymole",group="enemies",name="Monty Mole",model=E_MODEL_MONTY_MOLE,anims="monty_mole_seg5_anims_05007248",walk=1,idle=1,walkRate=0.06,idleAccel=0.6,scale=0.7},{key="piranha",group="enemies",name="Piranha Plant",model=E_MODEL_PIRANHA_PLANT,anims="piranha_plant_seg6_anims_0601C31C",walk=8,idle=8,walkRate=0.05,idleAccel=0.7,scale=0.35},{key="thwomp",group="enemies",name="Thwomp",model=E_MODEL_THWOMP,still=true,scale=0.3,hop=true},{key="whomp",group="enemies",name="Whomp",model=E_MODEL_WHOMP,anims="whomp_seg6_anims_06020A04",walk=0,idle=0,walkRate=0.05,idleAccel=0.4,scale=0.4,noShadow=true,shadow=200},{key="heaveho",group="enemies",name="Heave-Ho",model=E_MODEL_HEAVE_HO,anims="heave_ho_seg5_anims_0501534C",walk=0,idle=2,walkRate=0.1,idleAccel=1.0,scale=0.7},{key="madpiano",group="enemies",name="Mad Piano",model=E_MODEL_MAD_PIANO,anims="mad_piano_seg5_anims_05009B14",walk=1,idle=0,walkRate=0.06,idleAccel=0.5,scale=0.35,hop=true},{key="chair",group="enemies",name="Haunted Chair",model=E_MODEL_HAUNTED_CHAIR,anims="chair_seg5_anims_05005784",walk=0,idle=0,walkRate=0.06,idleAccel=0.4,scale=0.47,hop=true},{key="pokey",group="enemies",name="Pokey",model=E_MODEL_POKEY_HEAD,still=true,scale=1.5,hop=true,lift=22},{key="spindrift",group="enemies",name="Spindrift",model=E_MODEL_SPINDRIFT,anims="spindrift_seg5_anims_05002D68",walk=0,idle=0,walkRate=0.08,idleAccel=0.5,scale=0.6},{key="blizzard",group="enemies",name="Mr. Blizzard",model=E_MODEL_MR_BLIZZARD,anims="snowman_seg5_anims_0500D118",walk=0,idle=0,walkRate=0.06,idleAccel=0.5,scale=0.4},{key="skeeter",group="enemies",name="Skeeter",model=E_MODEL_SKEETER,anims="skeeter_seg6_anims_06007DE0",walk=2,idle=0,walkRate=0.08,idleAccel=0.5,scale=0.6},{key="bowser",group="bosses",name="Bowser",model=E_MODEL_BOWSER,anims="bowser_seg6_anims_06057690",walk=13,idle=12,walkRate=0.06,idleAccel=1.0,scale=0.22},{key="kingbobomb",group="bosses",name="King Bob-omb",model=E_MODEL_KING_BOBOMB,anims="king_bobomb_seg5_anims_0500FE30",walk=2,idle=11,walkRate=0.06,idleAccel=1.0,scale=0.35},{key="bigbully",group="bosses",name="Big Bully",model=E_MODEL_BULLY_BOSS,anims="bully_seg5_anims_0500470C",walk=0,idle=0,walkRate=0.05,idleAccel=0.4,scale=0.5},{key="wiggler",group="bosses",name="Wiggler",model=E_MODEL_WIGGLER_HEAD,anims="wiggler_seg5_anims_0500EC8C",walk=0,idle=0,walkRate=0.05,idleAccel=0.5,scale=1.2},{key="eyerok",group="bosses",name="Eyerok's hand",model=E_MODEL_EYEROK_LEFT_HAND,anims="eyerok_seg5_anims_050116E4",walk=2,idle=2,walkRate=0.04,idleAccel=1.0,scale=0.25,fly=true,hover=90},{key="dorrie",group="bosses",name="Dorrie",model=E_MODEL_DORRIE,anims="dorrie_seg6_anims_0600F638",walk=1,idle=1,walkRate=0.03,idleAccel=0.7,scale=0.12,lift=400},{key="amp",group="air",name="Amp",model=E_MODEL_AMP,anims="amp_seg8_anims_08004034",walk=0,idle=0,walkRate=0.05,idleAccel=1.0,scale=0.7,fly=true,hover=90},{key="flyguy",group="air",name="Fly Guy",model=E_MODEL_FLYGUY,anims="flyguy_seg8_anims_08011A64",walk=0,idle=0,walkRate=0.03,idleAccel=1.0,scale=0.6,fly=true,hover=130},{key="bulletbill",group="air",name="Bullet Bill",model=E_MODEL_BULLET_BILL,still=true,scale=0.25,fly=true,hover=100},{key="swoop",group="air",name="Swoop",model=E_MODEL_SWOOP,anims="swoop_seg6_anims_060070D0",walk=0,idle=0,walkRate=0.03,idleAccel=1.5,scale=0.6,fly=true,hover=120},{key="snufit",group="air",name="Snufit",model=E_MODEL_SNUFIT,still=true,scale=0.8,fly=true,hover=110,fields={oSnufitBodyScale=1000}},{key="fwoosh",group="air",name="Fwoosh",model=E_MODEL_FWOOSH,still=true,scale=0.6,fly=true,hover=100,cloud=true},{key="bigboo",group="air",name="Big Boo",model=E_MODEL_BOO,scale=1.2,fly=true,hover=130,wobble=true},{key="cheepcheep",group="water",name="Bub",model=E_MODEL_BUB,anims="bub_seg6_anims_06012354",walk=0,idle=0,walkRate=0.05,idleAccel=1.0,scale=0.82,fly=true,hover=90},{key="cyanfish",group="water",name="Cyan fish",model=E_MODEL_CYAN_FISH,anims="cyan_fish_seg6_anims_0600E264",walk=0,idle=0,walkRate=0.05,idleAccel=1.0,scale=0.9,fly=true,hover=100},{key="shark",group="water",name="Shark",model=E_MODEL_SUSHI,anims="sushi_seg5_anims_0500AE54",walk=0,idle=0,walkRate=0.03,idleAccel=1.0,scale=0.25,fly=true,hover=110},{key="manta",group="water",name="Manta ray",model=E_MODEL_MANTA_RAY,anims="manta_seg5_anims_05008EB4",walk=0,idle=0,walkRate=0.03,idleAccel=1.0,scale=0.3,fly=true,hover=120},}G.GROUPS={{key="friends",name="Friends"},{key="enemies",name="Enemies"},{key="bosses",name="Bosses and giants"},{key="air",name="In the air"},{key="water",name="In the water"},}G.BY_KEY={}for at,entry in ipairs(G.CATALOGUE)do
entry.seq=at
G.BY_KEY[entry.key]=entry
end
G.OWN_PREFIX="of_pet_"
function G.own_geo(entry)return G.OWN_PREFIX..tostring(entry and entry.key).."_geo"end
local aB={}
function G.model_of(entry)if entry==nil then return nil end
local cd=aB[entry.key]if cd~=nil then return cd end
local id=entry.model
local geo=G.own_geo(entry)if OF.util.optional("mod_file_exists",false,"actors/"..geo..".bin")then
local found=OF.util.optional("smlua_model_util_get_id",nil,geo)if type(found)=="number"and found~=E_MODEL_ERROR_MODEL then id=found end
end
aB[entry.key]=id
return id
end
function G.has_own_model(entry)
local id=G.model_of(entry)return id~=nil and entry~=nil and id~=entry.model
end
function G.forget_models()for k in pairs(aB)do aB[k]=nil end
end
local U={}G.saidWaiting=U
function G.say_waiting(entry)if entry==nil or U[entry.key]then return false end
U[entry.key]=true
if OF.util.asks(OF.notify,"show")then
OF.notify.show("@ cannot be drawn here - it comes back in the next course","warn",5,entry.name)end
return true
end
function G.count()return#G.CATALOGUE
end
G.SLOTS=2
local a1=G.SLOTS
local b4=";"
function G.read_row(raw)
local keys={}if type(raw)~="string"or raw==""then return keys end
for part in string.gmatch(raw,"[^;]+")do
if G.BY_KEY[part]~=nil then
local cn=false
for _,one in ipairs(keys)do
if one==part then cn=true end
end
if not cn and#keys<a1 then keys[#keys+1]=part end
end
end
return keys
end
function G.write_row(keys)return table.concat(keys,b4)end
local bn,aX,aN={},{},{}
local function aO(O)
local s=gPlayerSyncTable[O]
local raw=s~=nil and s[aj]or nil
if raw==nil then raw=""end
if bn[O]~=raw then
bn[O]=raw
local keys=G.read_row(raw)aX[O]=keys[1]~=nil and G.BY_KEY[keys[1]]or false
aN[O]=keys[2]~=nil and G.BY_KEY[keys[2]]or false
end
return aX[O]or nil,aN[O]or nil
end
function G.chosen(bI)
local first=aO(bI)return first
end
function G.chosen_all(bJ)
local first,bU=aO(bJ)
local list={}if first~=nil then list[1]=first end
if bU~=nil then list[#list+1]=bU end
return list
end
function G.slot_of(bK,key)
local first,bV=aO(bK)if first~=nil and first.key==key then return 1 end
if bV~=nil and bV.key==key then return 2 end
return nil
end
function G.name_of(bL)
local first,co=aO(bL)if first==nil then return nil end
if co==nil then return first.name end
return first.name.." +1"end
function G.round_hides(bM)return not OF.groups.affects(bM)end
function G.in_force_slot(a2,cp)
local first,cq=aO(a2)
local entry=cp==2 and cq or(cp==1 and first or nil)if entry==nil then return nil end
if G.round_hides(a2)then return nil end
return entry
end
local function ak(keys)
local row=G.write_row(keys)
OF.util.publish_row(0,aj,row)
OF.util.store(aM,row)end
function G.set(key,aP)if key~=nil and G.BY_KEY[key]==nil then
return false,"There is no pet by that name."end
if aP~=nil and G.BY_KEY[aP]==nil then
return false,"There is no pet by that name."end
if not OF.perms.can(ae)then
return false,"Your rank cannot do that.",ae
end
local keys={}if key~=nil then keys[1]=key end
if key~=nil and aP~=nil and aP~=key then keys[2]=aP end
ak(keys)return true
end
function G.toggle(key)if key==nil or G.BY_KEY[key]==nil then
return false,"There is no pet by that name."end
if not OF.perms.can(ae)then
return false,"Your rank cannot do that.",ae
end
local keys=G.read_row(gPlayerSyncTable[0][aj])
local at=nil
for cE,one in ipairs(keys)do
if one==key then at=cE end
end
if at~=nil then
table.remove(keys,at)elseif#keys<a1 then
keys[#keys+1]=key
else
keys[a1]=key
end
ak(keys)return true
end
function G.random_key(bF,bG)
local count=#G.CATALOGUE
if count==0 then return nil end
if count==1 then return G.CATALOGUE[1].key end
for _=1,8 do
local pick=G.CATALOGUE[math.random(count)]if pick.key~=bF and pick.key~=bG then return pick.key end
end
local pick=G.CATALOGUE[math.random(count)]while pick.key==bF or pick.key==bG do
pick=G.CATALOGUE[(pick.seq%count)+1]end
return pick.key
end
local aw=32
local aC=40
local bW=150
local aD=1400
local bo=600
local bp=90
local cr=8
G.RING,G.CRUMB_STEP,G.GAP=aw,aC,bW
G.TELEPORT=aD
local aV=MAX_PLAYERS*a1
G.COUNT=aV
local a3,a4,a5={},{},{}for n=0,aV*aw-1 do
a3[n],a4[n],a5[n]=0,0,0
end
local written,cursor={},{}
local bs,bt,bu={},{},{}
local ax,ag,ay,N={},{},{},{}
local aa,aE={},{}
local P={}
local bw={}for n=0,aV-1 do
written[n],cursor[n]=0,0
bs[n],bt[n],bu[n]=0,0,0
ax[n],ag[n],ay[n],N[n]=0,0,0,0
aa[n],aE[n]=0,0
P[n]=0
bw[n]={pos={x=0,y=0,z=0},faceAngle={y=0}}end
local function bq(n)if n<MAX_PLAYERS then return gMarioStates[n]end
local f,first=bw[n],n-MAX_PLAYERS
f.pos.x,f.pos.y,f.pos.z=ax[first],ag[first],ay[first]f.faceAngle.y=N[first]return f
end
local function a6(i,x,y,z)
local at=i*aw+(written[i]%aw)a3[at],a4[at],a5[at]=x,y,z
written[i]=written[i]+1
if cursor[i]<written[i]-aw then cursor[i]=written[i]-aw end
end
local function bN(i,m)
local yaw=m.faceAngle.y
ax[i]=m.pos.x-sins(yaw)*bW
ay[i]=m.pos.z-coss(yaw)*bW
ag[i]=m.pos.y
N[i]=yaw
aa[i]=0
P[i]=0
written[i],cursor[i]=0,0
a6(i,m.pos.x,m.pos.y,m.pos.z)cursor[i]=written[i]bs[i],bt[i],bu[i]=m.pos.x,m.pos.y,m.pos.z
end
G.heel=bN
local function record(i,m)
local x,y,z=m.pos.x,m.pos.y,m.pos.z
local dx,dy,dz=x-bs[i],y-bt[i],z-bu[i]bs[i],bt[i],bu[i]=x,y,z
if dx*dx+dy*dy+dz*dz>bo*bo then
bN(i,m)return
end
local bx=i*aw+((written[i]-1)%aw)
local ex,ey,ez=x-a3[bx],y-a4[bx],z-a5[bx]if ex*ex+ey*ey+ez*ez>=aC*aC then
a6(i,x,y,z)end
end
local function turn(from,to,step)
local d=(to-from)%0x10000
if d>0x8000 then d=d-0x10000 end
if d>step then d=step elseif d<-step then d=-step end
return(from+d)%0x10000
end
local bO,b5=4,75
local function bX(i,entry)if entry.fly then P[i]=0 return end
local x,y,z=ax[i],ag[i],ay[i]
local floor=find_floor_height(x,y+100,z)if floor==nil or floor<=-10000 then P[i]=0 return end
if y<=floor then
ag[i],P[i]=floor,0
return
end
P[i]=math.min(P[i]+bO,b5)y=y-P[i]if y<=floor then y,P[i]=floor,0 end
ag[i]=y
end
G.settle=bX
local aQ={}
function G.follow_gravity(i,o,a7)
local cN,A=OF.gravity,OF.gravaxes
if cN==nil or A==nil or type(cN.dir_of)~="function"or a7==nil then return false end
local dir=cN.dir_of(a7.playerIndex or i)if dir==nil or dir==0 then
if aQ[i]then
o.oFaceAnglePitch,o.oFaceAngleRoll=0,0
aQ[i]=nil
end
return false
end
local bP=A.AXES[dir]if bP==nil then return false end
local cz,yaw,cF=A.world_euler(bP[1],bP[2],bP[3],0,N[i]or 0,0)o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=cz,yaw,cF
if dir==1 and a7.pos~=nil then o.oPosY=a7.pos.y end
aQ[i]=true
return true
end
local function walk(i,m,entry)
local ox,oy,oz=m.pos.x,m.pos.y,m.pos.z
local x,y,z=ax[i],ag[i],ay[i]
local dx,dz=ox-x,oz-z
local ce=math.sqrt(dx*dx+dz*dz)if ce>aD or math.abs(oy-y)>aD then
bN(i,m)return 0
end
if ce<=bW then
aa[i]=0
if ce>1 then N[i]=turn(N[i],atan2s(dz,dx),0x600)end
cursor[i]=written[i]bX(i,entry)return 0
end
local want=(ce-bW)*0.3
if want>bp then want=bp end
local speed=aa[i]+(want-aa[i])*0.35
aa[i]=speed
local budget=speed
local moved=0
local heading=N[i]for _=1,4 do
if budget<=0 then break end
local tx,ty,tz
if cursor[i]<written[i]then
local at=i*aw+(cursor[i]%aw)tx,ty,tz=a3[at],a4[at],a5[at]else
tx,ty,tz=ox,oy,oz
end
local sx,sy,sz=tx-x,ty-y,tz-z
local bH=math.sqrt(sx*sx+sz*sz)if bH>0.01 then heading=atan2s(sz,sx)end
if bH<=budget or bH<cr then
x,y,z=tx,ty,tz
budget=budget-bH
moved=moved+bH
if cursor[i]<written[i]then
cursor[i]=cursor[i]+1
else
break
end
else
local f=budget/bH
x,y,z=x+sx*f,y+sy*f,z+sz*f
moved=moved+budget
budget=0
end
end
if not entry.fly then
local floor=find_floor_height(x,y+100,z)if floor~=nil and floor>-10000 and y<floor then y=floor end
end
ax[i],ag[i],ay[i]=x,y,z
P[i]=0
N[i]=turn(N[i],heading,0x1000)return moved
end
G.walk=walk
local objects={}
local R={}G.objects=objects
local J=GRAPH_RENDER_INVISIBLE or 0x10
local function bz(o)if o==nil then return end
o.oInteractType=0
o.oIntangibleTimer=-1
o.oCollisionDistance=0
o.oAnimState=0
o.oFlags=OF.util.add_flag(o.oFlags or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE)end
local aR=255
local function cf(o,entry)obj_scale(o,entry.scale)o.oOpacity=aR
if entry.noShadow and o.header~=nil and o.header.gfx~=nil then
o.header.gfx.shadowInvisible=true
end
if entry.fields~=nil then
for name,value in pairs(entry.fields)do o[name]=value end
end
if entry.anims~=nil and gObjectAnimations~=nil then
local cg=gObjectAnimations[entry.anims]if cg~=nil then
o.oAnimations=cg
obj_init_animation_with_accel_and_sound(o,entry.idle,entry.idleAccel)end
end
end
function G.dress_as(o,key,scale)
local entry=G.BY_KEY[key]if o==nil or entry==nil then return nil end
cf(o,entry)if scale~=nil then obj_scale(o,scale)end
return entry
end
function G.step_as(o,key,moved)
local entry=G.BY_KEY[key]if o==nil or entry==nil then return end
if o.oOpacity~=aR then o.oOpacity=aR end
if entry.anims==nil then return end
if(moved or 0)>0.5 then
local a8=moved*entry.walkRate
if a8<0.5 then a8=0.5 elseif a8>3 then a8=3 end
obj_init_animation_with_accel_and_sound(o,entry.walk,a8)else
obj_init_animation_with_accel_and_sound(o,entry.idle,entry.idleAccel)end
end
local aS={}G.shades=aS
G.SHADE_MODEL=E_MODEL_WATER_BOMB_SHADOW
G.SHADE_WIDTH=160
local function bi(i)
local h=aS[i]aS[i]=nil
if h~=nil then OF.util.handle_drop(h)end
end
function G.shade(i,o,entry)if o==nil or entry==nil or entry.shadow==nil or G.SHADE_MODEL==nil then
bi(i)return nil
end
local s=OF.util.handle_obj(aS[i])if s==nil then
s=OF.slots.spawn_non_sync(id_bhvStaticObject,G.SHADE_MODEL,o.oPosX,o.oPosY,o.oPosZ,nil)aS[i]=s~=nil and OF.util.handle(s,id_bhvStaticObject)or nil
if s==nil then return nil end
end
s.oPosX,s.oPosY,s.oPosZ=o.oPosX,o.oPosY,o.oPosZ
obj_scale(s,entry.scale*entry.shadow/G.SHADE_WIDTH)return s
end
local a9={}G.puffs=a9
G.PUFF_MODEL=E_MODEL_MIST
G.PUFF_HEIGHTS={11,8,12,8,9}G.PUFF_FACE_HEIGHT=9
G.PUFF_RADIUS=25
local function bA(i)
local list=a9[i]a9[i]=nil
if list==nil then return end
for _,h in pairs(list)do
if h~=nil then OF.util.handle_drop(h)end
end
end
function G.cloud(i,o,entry,cA)if o==nil or entry==nil or not entry.cloud or G.PUFF_MODEL==nil then
bA(i)return nil
end
local list=a9[i]or{}a9[i]=list
local size=entry.scale
local ba=G.PUFF_RADIUS*size
local yaw=o.oFaceAngleYaw or 0
local cO=o.oPosX-ba*sins(yaw)
local cP=o.oPosZ-ba*coss(yaw)
local base=o.oPosY-G.PUFF_FACE_HEIGHT*size
for n=1,#G.PUFF_HEIGHTS do
local p=OF.util.handle_obj(list[n])if p==nil then
p=OF.slots.spawn_non_sync(id_bhvStaticObject,G.PUFF_MODEL,o.oPosX,o.oPosY,o.oPosZ,nil)list[n]=p~=nil and OF.util.handle(p,id_bhvStaticObject)or nil
if p~=nil then OF.util.optional("obj_set_billboard",nil,p)end
end
if p~=nil then
local ch=yaw+0x10000//5*n
local bB=2*coss(0x800*(cA or 0)+0x4000*n)*size
p.oPosX=cO+ba*sins(ch)+bB
p.oPosY=base+G.PUFF_HEIGHTS[n]*size+bB
p.oPosZ=cP+ba*coss(ch)+bB
obj_scale(p,size)end
end
return list
end
local function bj(i)
local o=objects[i]objects[i]=nil
R[i]=nil
if G.lunges~=nil then G.lunges[i]=nil end
if OF.util.owns(o)then obj_mark_for_deletion(o)end
bi(i)bA(i)end
G.drop=bj
local function aF()for n=0,aV-1 do
local o=objects[n]if o~=nil and o.activeFlags~=0 and G.BEHAVIOUR~=nil
and obj_has_behavior_id(o,G.BEHAVIOUR)~=0 then
obj_mark_for_deletion(o)end
objects[n]=nil
R[n]=nil
if G.lunges~=nil then G.lunges[n]=nil end
bi(n)bA(n)written[n],cursor[n]=0,0
end
for k in pairs(U)do U[k]=nil end
G.forget_models()end
G.forget_all=aF
local function az(i)
local np=gNetworkPlayers[i]if np==nil or not np.connected then return false end
local m=gMarioStates[i]if m==nil or m.marioObj==nil then return false end
if is_player_active(m)==0 then return false end
if OF.util.asks(OF.possess,"hides_from_world")and OF.possess.hides_from_world(i)then
return false
end
local me=gNetworkPlayers[0]if me~=nil and np.currLevelNum~=me.currLevelNum then return false end
if me~=nil and np.currAreaIndex~=me.currAreaIndex then return false end
return true
end
G.should_have=az
function G.room_ready()return OF.util.asks(OF.slots,"room_ready")and OF.slots.room_ready()end
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}table.insert(OF.SLOT_NEEDS,function()
local out={}for _,entry in ipairs(G.CATALOGUE)do
if not G.has_own_model(entry)then out[#out+1]=entry end
end
return out
end)table.insert(OF.SLOT_NEEDS,function()return{G.SHADE_MODEL,G.PUFF_MODEL}end)
local function aT()
local cB=G.room_ready()for n=0,aV-1 do
local i=n%MAX_PLAYERS
local b6=n<MAX_PLAYERS and 1 or 2
local entry=G.in_force_slot(i,b6)
local want=entry~=nil and az(i)
local have=objects[n]if have~=nil and have.activeFlags==0 then
objects[n]=nil
R[n]=nil
have=nil
end
if have~=nil and entry~=nil and R[n]~=entry.key then
bj(n)have=nil
end
if want and have==nil and cB then
local aU=bq(n)if b6==2 and objects[i]==nil then
aU=nil
end
local model=G.model_of(entry)if aU~=nil and model==entry.model
and OF.util.asks(OF.slots,"would_misfile")and OF.slots.would_misfile(entry.model)then
aU=nil
G.waiting=(G.waiting or 0)+1
G.say_waiting(entry)end
if aU~=nil then
bN(n,aU)
local o=OF.slots.spawn_non_sync(G.BEHAVIOUR,model,ax[n],ag[n],ay[n],bz)if o~=nil then
o.globalPlayerIndex=network_global_index_from_local(i)o.oAction=b6
cf(o,entry)o.oFaceAngleYaw=N[n]o.oMoveAngleYaw=N[n]objects[n]=o
R[n]=entry.key
end
end
elseif not want and have~=nil then
bj(n)end
end
end
G.keep_in_step=aT
G.MODEL_CHECK_EVERY=30
function G.worn_model(o,model)
local now=OF.util.optional("obj_get_model_id_extended",nil,o)if now~=nil and now~=model and now==E_MODEL_ERROR_MODEL
and OF.util.optional("obj_has_model_extended",1,o,E_MODEL_ERROR_MODEL)==0 then
return model
end
return now
end
local function b7(o)if o==nil then return end
local owner=OF.util.local_from_global(o.globalPlayerIndex)
local i=owner~=nil and(owner+(o.oAction==2 and MAX_PLAYERS or 0))or nil
if i==nil or objects[i]~=o then
obj_mark_for_deletion(o)return
end
local entry=G.BY_KEY[R[i]]
local m=gMarioStates[owner]if entry==nil or m==nil or m.marioObj==nil then
bj(i)return
end
local bC=bq(i)if o.oOpacity~=aR then o.oOpacity=aR end
if entry.noShadow and not o.header.gfx.shadowInvisible then
o.header.gfx.shadowInvisible=true
end
if(aE[i]%G.MODEL_CHECK_EVERY)==0 then
local model=G.model_of(entry)
local now=G.worn_model(o,model)if now~=nil and now~=model
and not(model==entry.model and OF.util.asks(OF.slots,"would_misfile")and OF.slots.would_misfile(entry.model))then
OF.slots.set_model(o,model)G.remodelled=(G.remodelled or 0)+1
end
end
record(i,bC)
local moved=walk(i,bC,entry)
local bb=aE[i]+1
aE[i]=bb
local y=ag[i]if entry.fly then
y=y+(entry.hover or 100)+sins((bb*0x300)+i*0x1800)*10
else
if entry.lift then y=y+entry.lift*entry.scale end
if entry.hop and moved>0.5 then
y=y+math.abs(sins(bb*0x900))*40
end
end
local dx,dy,dz=G.lunge_offset(i)o.oPosX,o.oPosY,o.oPosZ=ax[i]+dx,y+dy,ay[i]+dz
o.oFaceAngleYaw=N[i]o.oMoveAngleYaw=N[i]G.follow_gravity(i,o,bC)G.shade(i,o,entry)G.cloud(i,o,entry,bb)if entry.anims~=nil then
if moved>0.5 then
local bd=moved*entry.walkRate
if bd<0.5 then bd=0.5 elseif bd>3 then bd=3 end
obj_init_animation_with_accel_and_sound(o,entry.walk,bd)else
obj_init_animation_with_accel_and_sound(o,entry.idle,entry.idleAccel)end
end
if entry.wobble then
local cs=sins(bb*0x400)*0.08
local s=entry.scale
obj_scale_xyz(o,s+cs*s,s-cs*s,s+cs*s)end
local flags=o.header.gfx.node.flags
local aY=OF.util.has_flag(m.marioObj.header.gfx.node.flags,J)
local br=OF.util.has_flag(flags,J)if aY and not br then
o.header.gfx.node.flags=flags+J
elseif br and not aY then
o.header.gfx.node.flags=flags-J
end
end
G.BEHAVIOUR=hook_behavior(nil,OBJ_LIST_DEFAULT,false,bz,b7,"of pet")hook_event(HOOK_UPDATE,aT)hook_event(HOOK_ON_LEVEL_INIT,aF)hook_event(HOOK_ON_SYNC_VALID,aF)hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)if m==nil then return end
bj(m.playerIndex)bj(m.playerIndex+MAX_PLAYERS)end)
function G.restore_saved(again)
local bD=OF.store.load(aM)if bD==nil or bD==""then return end
local keys=G.read_row(bD)if#keys==0 then return end
if not OF.perms.can(ae)then return end
G.lift_for(aj,again)
OF.util.publish_row(0,aj,G.write_row(keys))end
function G.lift_for(key,again)if OF.util.is_host()then return false end
if not OF.util.asks(OF.hats,"lift_own_counter")then return false end
OF.hats.lift_own_counter(key)if again then OF.util.publish_row(0,key,"")end
return true
end
hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.asks(OF.net,"on_fenced")then
OF.net.on_fenced("saved pet",function()G.restore_saved(false)end)
OF.net.on_fenced("saved pet name",function()G.restore_name(false)end)return
end
G.restore_saved(false)if OF.util.asks(OF.net,"on_arrival")then
OF.net.on_arrival("saved pet",function()G.restore_saved(true)end)
OF.net.on_arrival("saved pet name",function()G.restore_name(true)end)end
end)G.PREY={id_bhvGoomba,id_bhvBobomb,id_bhvSmallBully,id_bhvSmallChillBully,id_bhvSpiny,id_bhvScuttlebug,id_bhvSkeeter,id_bhvSnufit,id_bhvSwoop,id_bhvMontyMole,id_bhvFlyGuy,id_bhvBulletBill,id_bhvBub,id_bhvMrBlizzard,id_bhvSpindrift,id_bhvFlyingBookend,id_bhvMoneybag,}G.PREY_SET={}for _,id in ipairs(G.PREY)do
if id~=nil then G.PREY_SET[id]=true end
end
G.EAT_KEY="ofPetEat"G.EAT_ACTION="peteat"G.PACKET_EAT_ASK="petEatAsk"G.PACKET_EAT="petEat"G.EAT_REACH=400
G.EAT_SNAP=250
G.EAT_GAP=90
G.EAT_LOOK_EVERY=10
G.EAT_LUNGE=8
G.lunges={}
local a_,al={},{}
local ab=0
function G.eat_on()return gGlobalSyncTable[G.EAT_KEY]=="1"end
function G.eat_allowed()if not G.eat_on()then return false end
if not OF.groups.free_here()then
return false
end
return true
end
function G.reset_options()if not OF.util.is_host()or not G.eat_on()then return false end
OF.util.publish(G.EAT_KEY,nil)return true
end
function G.reset_mine()if#G.chosen_all(0)==0 then return false end
ak({})return true
end
function G.set_eat(on,bQ)if bQ==nil and not OF.perms.can("spawn_object")then
return false,"Your rank cannot do that.","spawn_object"end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.EAT_ACTION,on and 1 or 0,nil,nil)end
return false,"No host to ask yet - try again in a second."end
OF.util.publish(G.EAT_KEY,on and"1"or nil)return true,on and"Pets eat enemies now."or"Pets leave enemies alone."end
function G.is_prey(o)if o==nil or o.activeFlags==nil or o.activeFlags==0 then return false end
local bY=false
for _,id in ipairs(G.PREY)do
if OF.util.optional("obj_has_behavior_id",0,o,id)~=0 then
bY=true
break
end
end
if not bY then return false end
local arena=OF.arena
if arena~=nil then
if arena.is_hushed~=nil and arena.is_hushed(o)then return false end
if arena.in_use~=nil and arena.in_use(o)then return false end
end
return true
end
function G.nearest_prey(x,y,z,ci)if obj_get_first_with_behavior_id==nil then return nil end
local best,cj=nil,ci*ci
for _,id in ipairs(G.PREY)do
local o=obj_get_first_with_behavior_id(id)
local b8=0
while o~=nil and b8<200 do
b8=b8+1
if G.is_prey(o)then
local dx,dy,dz=o.oPosX-x,o.oPosY-y,o.oPosZ-z
local d=dx*dx+dy*dy+dz*dz
if d<cj then best,cj=o,d end
end
o=obj_get_next_with_same_behavior_id(o)end
end
return best
end
function G.lunge_offset(n)
local l=G.lunges[n]if l==nil then return 0,0,0 end
l.t=l.t+1
local half=G.EAT_LUNGE/2
if l.t>=G.EAT_LUNGE then
G.lunges[n]=nil
return 0,0,0
end
local bR=l.t<=half and(l.t/half)or((G.EAT_LUNGE-l.t)/half)return(l.x-ax[n])*bR,(l.y-ag[n])*bR,(l.z-ay[n])*bR
end
function G.eat_here(ah,cG,x,y,z)if ah==nil or type(x)~="number"or type(y)~="number"or type(z)~="number"then return false end
if not G.eat_allowed()then return false end
if not az(ah)then return false end
local m=gMarioStates[ah]if m==nil or m.pos==nil then return false end
local cI,cJ=m.pos.x-x,m.pos.z-z
if cI*cI+cJ*cJ>(G.EAT_REACH+aD)^2 then return false end
local am=G.nearest_prey(x,y,z,G.EAT_SNAP)if am==nil then return false end
local arena=OF.arena
if arena==nil or arena.hush==nil or not arena.hush(am)then return false end
local n=ah+((cG==2)and MAX_PLAYERS or 0)G.lunges[n]={x=am.oPosX,y=am.oPosY,z=am.oPosZ,t=0}if OF.slots~=nil and(id_bhvBlackSmokeUpward or id_bhvStarKeyCollectionPuffSpawner)~=nil then
OF.slots.spawn_non_sync(id_bhvBlackSmokeUpward or id_bhvStarKeyCollectionPuffSpawner,E_MODEL_NONE or 0,am.oPosX,am.oPosY+40,am.oPosZ,nil)end
if am.header~=nil and am.header.gfx~=nil then
OF.util.optional("play_sound",nil,SOUND_GENERAL_CHAIN_CHOMP2,am.header.gfx.cameraToObject)end
G.eaten=(G.eaten or 0)+1
return true
end
function G.host_eat(ai,bk,x,y,z)if not OF.util.is_host()then return false end
if not G.eat_allowed()then return false end
bk=(bk==2)and 2 or 1
if G.in_force_slot(ai,bk)==nil then return false end
local cK=gNetworkPlayers[ai]if cK==nil then return false end
local key=ai*2+bk
local now=ab
if al[key]~=nil and now-al[key]<G.EAT_GAP then
return false
end
al[key]=now
OF.util.tell_all({ofp=G.PACKET_EAT,g=cK.globalIndex,s=bk,x=x,y=y,z=z})G.eat_here(ai,bk,x,y,z)return true
end
function G.hunt()ab=ab+1
if(ab%G.EAT_LOOK_EVERY)~=0 then return false end
if not G.eat_allowed()then return false end
local asked=false
for b9=1,a1 do
local n=(b9==2)and MAX_PLAYERS or 0
local o=objects[n]if o~=nil and o.activeFlags~=0 and G.lunges[n]==nil
and(a_[n]==nil or ab-a_[n]>=G.EAT_GAP)then
local a0=G.nearest_prey(ax[n],ag[n],ay[n],G.EAT_REACH)if a0~=nil then
a_[n]=ab
if OF.util.is_host()then
G.host_eat(0,b9,a0.oPosX,a0.oPosY,a0.oPosZ)else
OF.util.send_to_host({ofp=G.PACKET_EAT_ASK,s=b9,x=a0.oPosX,y=a0.oPosY,z=a0.oPosZ})end
asked=true
end
end
end
return asked
end
hook_event(HOOK_UPDATE,G.hunt)
local function aL(data)if type(data)~="table"then return end
if data.ofp==G.PACKET_EAT_ASK then
if not OF.util.is_host()then return end
local ck=OF.util.asked_by(data)if ck==nil then return end
G.host_eat(ck,tonumber(data.s),tonumber(data.x),tonumber(data.y),tonumber(data.z))return
end
if data.ofp==G.PACKET_EAT then
if not OF.util.from_host_effect(data)then return end
local owner=OF.util.local_from_global(tonumber(data.g))G.eat_here(owner,tonumber(data.s),tonumber(data.x),tonumber(data.y),tonumber(data.z))end
end
G.on_eat_packet=aL
hook_event(HOOK_ON_PACKET_RECEIVE,aL)hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.asks(OF.net,"register_action")then
OF.net.register_action(G.EAT_ACTION,"spawn_object",function(bZ,x)return G.set_eat(tonumber(x)==1,bZ)end)end
end)
local ad="ofPetName"G.NAME_KEY=ad
local T="petname"G.NAME_STORE_KEY=T
local aG=16
G.NAME_MAX=aG
G.PACKET_ASK_CLEAR_NAME="petClrNameAsk"G.PACKET_CLEAR_NAME="petClrName"
local function ct(text)return(string.gsub(tostring(text or""),"^%s*(.-)%s*$","%1"))end
local aH="|"
function G.named(bS,cH)
local s=gPlayerSyncTable[bS]if s==nil then return""end
local name=s[ad]if type(name)~="string"then return""end
local cut=string.find(name,aH,1,true)
local part
if cH==2 then
if cut==nil then return""end
part=string.sub(name,cut+1)elseif cut==nil then
part=name
else
part=string.sub(name,1,cut-1)end
if#part>G.NAME_MAX then return""end
return part
end
local function bf(first,bE)if bE==nil or bE==""then return first end
return first..aH..bE
end
local function b_(row)for part in string.gmatch(row..aH,"(.-)"..aH)do
if#part>aG then return false end
end
return true
end
local function cl(aI)if OF.util.is_host_player(aI)then return true end
return OF.perms.tier(aI)>=OF.perms.required("mute",aI)end
function G.set_name(text,ca)ca=ca==2 and 2 or 1
if not OF.perms.can(ae)then
return false,"Your rank cannot do that.",ae
end
if OF.util.asks(OF.mute,"is_muted")and OF.mute.is_muted(0)then
return false,"You are muted - you cannot rename your pet."end
if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(0)then
return false,"You are jailed - you cannot rename your pet."end
text=ct(string.gsub(string.gsub(OF.util.plain(tostring(text or"")),"%c"," "),"|","/"))if#text>aG then
return false,OF.lang.fill("A pet's name is @ characters at most.",aG)end
if text~=""and OF.util.asks(OF.filter,"blocks")then
local word=OF.filter.blocks(text)
local cb=word~=nil
if cb and OF.util.asks(OF.trouble,"would")then
local cL=gNetworkPlayers[0]cb=OF.trouble.would("filter","would have hidden a pet name from @ ('@')",cL~=nil and OF.util.plain(cL.name)or"?",OF.util.plain(word))end
if cb then
return false,OF.lang.fill("That name is on the lobby filter ('@').",
OF.util.plain(word))end
end
local row
if ca==2 then
row=bf(G.named(0,1),text)else
row=bf(text,G.named(0,2))end
OF.util.publish_row(0,ad,row)
OF.util.store(T,row)return true
end
function G.clear_name(aJ)if aJ==0 then
return false,"Use /pet name to clear your own."end
if not cl(0)then
return false,"Your rank cannot do that."end
local aZ=network_global_index_from_local(aJ)if aZ==nil then return false,"They are not here."end
if not OF.util.is_host()then
OF.util.send_to_host({ofp=G.PACKET_ASK_CLEAR_NAME,who=aZ})return true,"Asked the host."end
if not OF.util.send_to_player(aJ,{ofp=G.PACKET_CLEAR_NAME})then
return false,"They are not here to tell."end
return true
end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if data==nil or data.ofp~=G.PACKET_CLEAR_NAME then return end
if not OF.util.from_host(data)then return end
OF.util.publish_row(0,ad,"")
OF.util.store(T,"")if OF.util.asks(OF.notify,"show")then
OF.notify.show("A moderator cleared your pet's name","info",5)end
end)
local function aW(data)if data==nil or data.ofp~=G.PACKET_ASK_CLEAR_NAME then return end
if not OF.util.is_host()then return end
local bT,aA=OF.util.asked_by(data)if bT==nil then return end
if not cl(bT)then
OF.util.tell_asker(aA,"Your rank cannot do that.")return
end
local target=OF.util.local_from_global(data.who)
local may,cu=OF.util.may_act_on(bT,target)if not may then
OF.util.tell_asker(aA,cu)return
end
local ok,why=G.clear_name(target)if not ok then OF.util.tell_asker(aA,why)end
end
hook_event(HOOK_ON_PACKET_RECEIVE,aW)
function G.chat_pet(cv)cv=ct(cv or"")
local word,rest=string.match(cv,"^(%S*)%s*(.*)$")word=string.lower(word or"")if word==""or word=="help"then
OF.util.chat(OF.lang.t("/pet name <text> - name your pet, blank clears it. /pet name2 <text> - the one behind it. /pet clearname <player> - a moderator clears theirs."))return true
end
if word=="name"then
OF.util.report(G.set_name(rest,1))return true
end
if word=="name2"then
OF.util.report(G.set_name(rest,2))return true
end
if word=="clearname"then
local target=OF.util.find_player_by_name(rest)if target==nil then
OF.util.report(false,"Clear whose pet's name? /pet clearname <player>")return true
end
OF.util.report(G.clear_name(target))return true
end
OF.util.chat(OF.lang.t("/pet name <text>, or /pet clearname <player>."))return true
end
hook_chat_command("pet","name <text> - name your pet, blank clears it; name2 <text> - name the second one; clearname <player> - a moderator clears theirs",
function(cM)return G.chat_pet(cM or"")end)
function G.restore_name(again)
local bg=OF.store.load(T)if bg==nil or bg==""then return end
if not b_(bg)then return end
if not OF.perms.can(ae)then return end
G.lift_for(ad,again)
OF.util.publish_row(0,ad,bg)end
hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.asks(OF.net,"on_fenced")then return end
G.restore_name(false)end)
local X=1600
local b0=130
local bh=0.7
local ao=60
local aq={x=0,y=0,z=0}
local aK={x=0,y=0,z=0}
local function b1(o,entry,name)if OF.util.has_flag(o.header.gfx.node.flags,J)then return end
local b2=gLakituState
local cc=X
if b2~=nil and b2.pos~=nil then
local dx,dy,dz=o.oPosX-b2.pos.x,o.oPosY-b2.pos.y,o.oPosZ-b2.pos.z
cc=math.sqrt(dx*dx+dy*dy+dz*dz)end
if cc>=X then return end
local cC=1-cc/X
local cD=math.floor(ao+(255-ao)*cC)aq.x=o.oPosX
aq.y=o.oPosY+b0*(entry.scale or 1)aq.z=o.oPosZ
if not OF.util.world_screen(aq,aK)then return end
local width=OF.util.width(name,bh)
OF.util.text(name,aK.x-width*0.5,aK.y,bh,255,255,255,cD)end
hook_event(HOOK_ON_HUD_RENDER,function()if OF.util.menu_has_screen()then return end
local cm=false
for n=0,aV-1 do
local o=objects[n]if o~=nil and o.activeFlags~=0 then
local name=G.named(n%MAX_PLAYERS,n<MAX_PLAYERS and 1 or 2)if name~=""then
local entry=G.BY_KEY[R[n]]if entry~=nil then
if not cm then
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)cm=true
end
b1(o,entry,name)end
end
end
end
end,{group="FREE"})hook_event(HOOK_ON_MODS_LOADED,function()
local panel=OF.panel
if panel==nil or type(panel.PAGES)~="table"then return end
if panel.PAGES.pets==nil then
panel.PAGES.pets={title="Pets",tab="room",up="shapes",build=function()return G.build_page(panel)end,}end
end)
function G.build_page(panel)
local rows={}
local all=G.chosen_all(0)
local now=G.chosen(0)if now~=nil then
local names=all[2]~=nil and(now.name.." + "..all[2].name)or now.name
rows[#rows+1]=panel.with_help(panel.label_row(OF.lang.fill("Following you: @",names)),all[2]~=nil and OF.lang.t("everybody sees them walk behind you, in a line")or OF.lang.t("everybody sees it walk behind you"))rows[#rows+1]=panel.with_help(panel.gated_row(ae,all[2]~=nil and OF.lang.t("Send them home")or OF.lang.t("Send it home"),255,200,120,
function()OF.util.report(G.set(nil))end),
OF.lang.t("nothing follows you any more"))if G.round_hides(0)then
rows[#rows+1]=panel.label_row(OF.lang.t("A round is on, so it waits until the round ends."))end
else
rows[#rows+1]=panel.label_row(OF.lang.t("Nothing follows you - pick up to two below."))end
local cw,cx=G.named(0,1),G.named(0,2)
local ap=now and now.key or nil
local av=all[2]and all[2].key or nil
local function list(bl)
local items={}
local here=bl==1 and ap or av
local function pick(key)if bl==1 then
if key==nil then return G.set(av)end
return G.set(key,key~=av and av or nil)end
if ap==nil or key==nil then return G.set(ap or key)end
if key==ap then return G.set(key)end
return G.set(ap,key)end
items[#items+1]=panel.gated_row(ae,OF.lang.t("none"),255,200,120,
function()OF.util.report(pick(nil))end)for _,group in ipairs(G.GROUPS)do
for _,entry in ipairs(G.CATALOGUE)do
if entry.group==group.key then
local key=entry.key
items[#items+1]=panel.with_help(panel.gated_row(ae,entry.name,255,255,255,
function()OF.util.report(pick(key))end),
OF.lang.fill("@ - @",OF.lang.t(group.name),entry.fly and OF.lang.t("flies along behind you")or OF.lang.t("walks along behind you")))end
end
end
local name=bl==1 and cw or cx
local built=panel.pop_row(bl==1 and OF.lang.t("Pet...")or OF.lang.t("Second pet..."),items)built=panel.with_right(built,here and G.BY_KEY[here]and G.BY_KEY[here].name or OF.lang.t("none"))built.key=bl==1 and"pets:first"or"pets:second"return panel.with_help(built,OF.lang.fill("name: @ - type /pet @ <text> in chat",name~=""and name or OF.lang.t("(none)"),bl==1 and"name"or"name2"))end
rows[#rows+1]=list(1)rows[#rows+1]=list(2)rows[#rows+1]=panel.with_help(panel.gated_row(ae,OF.lang.t("Surprise me"),120,255,120,
function()
OF.util.report(G.set(G.random_key(now and now.key,all[2]and all[2].key)))end),
OF.lang.fill("one of the @, and never one you have",G.count()))
local cy=G.eat_on()
local b3=panel.with_help(panel.gated_row("spawn_object",panel.tick(cy,OF.lang.t("Pets eat enemies")),255,255,255,
function()OF.util.report(G.set_eat(not cy))end),
OF.lang.t("a pet eats small enemies near it, never in a round"))rows[#rows+1]=b3
rows[#rows+1]=panel.back_row("shapes")panel.all_for_me(rows)b3.mine=nil
return rows
end
