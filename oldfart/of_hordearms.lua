OF=OF or{}
OF.hordearms=OF.hordearms or{}
local G=OF.hordearms
G.KIT_KEY="ofHzKit"G.PERK_KEY="ofHzPerk"G.PACKET_UP="hzup"G.PACKET_FX="hzfx"G.MODEL_SCALE=0.25
G.GUNS={pistol={wall=500,role="the start"},mpistol={wall=800,box=5,role="a fast sidearm"},revolver={wall=750,box=6,role="the cheap headshot gun"},shotgun={wall=900,box=6,role="close crowds"},dbarrel={wall=1000,box=6,role="the early crowd gun"},smg={wall=1000,box=6,role="the early spray"},drumsmg={wall=1200,box=8,role="the long spray"},ar={wall=1200,box=8,role="every range"},burst={wall=1400,box=8,role="the aimer's rifle"},dmr={wall=1600,box=6,role="reach and heads"},autoshot={box=8,role="the late crowd killer"},lmg={box=8,role="holds a corridor"},hmg={box=6,role="the heavy hitter"},sniper={box=4,role="one big shot"},starshot={box=4,from=2,wonder=true,role="a star that bursts"},gale={box=2,from=4,power=true,wonder=true,role="sweeps the room"},arc={box=2,from=4,power=true,wonder=true,role="lightning that jumps"},pike={wall=900,box=6,role="the cheap reach, through two"},quarrel={box=5,role="the silent bolt"},mortar={box=5,from=3,role="a shell into the crowd"},jacks={box=6,role="two at once"},rime={box=2,from=4,power=true,wonder=true,role="frost that breaks them"},cleaver={wall=1500,item=true,role="the blade that kills"},buddy={box=4,from=2,item=true,role="the toy they follow"},}
function G.wall_guns()
local out={}for key,g in pairs(G.GUNS)do
if g.wall~=nil then out[#out+1]=key end
end
table.sort(out,function(a,b)if G.GUNS[a].wall~=G.GUNS[b].wall then return G.GUNS[a].wall<G.GUNS[b].wall end
return a<b
end)return out
end
function G.wall_price(key)
local g=G.GUNS[key or""]return g~=nil and g.wall or nil
end
function G.ammo_price(key,av)
local aA=G.wall_price(key)if aA==nil or G.GUNS[key].item then return nil end
if av then return G.UP_AMMO_PRICE end
return math.floor(aA/2/10+0.5)*10
end
function G.power_on()
local world=OF.hzworld
if world~=nil and type(world.power_on)=="function"then
local ok,on=pcall(world.power_on)return ok and on==true
end
local _,round=OF.horde.state()return(round or 0)>=6
end
function G.box_pick(a2,have)have=have or{}
local a3=G.wonders_held()
local _,round=OF.horde.state()
local power=G.power_on()
local keys,total={},0
for key,g in pairs(G.GUNS)do
local base=OF.arms.base_of(key)if g.box~=nil and not have[key]and not have[base]and not have["up_"..key]and(g.from or 0)<=(round or 0)and(not g.power or power)and not(g.wonder and a3[key])then
keys[#keys+1]=key
total=total+g.box
end
end
table.sort(keys)if total<=0 then return"pistol"end
local at=math.max(0,math.min(0.999999,a2 or 0))*total
for _,key in ipairs(keys)do
at=at-G.GUNS[key].box
if at<0 then return key end
end
return keys[#keys]end
function G.gun_up_of(ab)
local row=gPlayerSyncTable[ab]~=nil and gPlayerSyncTable[ab][OF.arms.HUD_KEY]or nil
if type(row)~="string"then return nil end
local w=tonumber(string.match(row,"^%S+ %S+ %S+ (%d+)$"))return w~=nil and OF.arms.ORDER[w]or nil
end
function G.wonders_held()
local out={}for _,entry in ipairs(OF.horde.roster())do
local key=OF.arms.base_of(G.gun_up_of(entry.localIndex))if key~=nil and G.GUNS[key]~=nil and G.GUNS[key].wonder then out[key]=true end
end
return out
end
G.STAR_RADIUS,G.STAR_SPLASH,G.STAR_SELF=220,600,10
G.GALE_LEN,G.GALE_COS,G.GALE_KILL,G.GALE_HEAVY=900,math.cos(math.rad(20)),9000,1500
G.ARC_JUMPS,G.ARC_REACH,G.ARC_FIRST,G.ARC_FALL=6,400,5000,0.85
G.FROST_LEN,G.FROST_COS,G.FROST_DAMAGE=700,math.cos(math.rad(16)),30
G.HIT_MOST=12000
local function R(list,id)for _,t in ipairs(list)do
if t.id==id then return t end
end
return nil
end
local function ad(t)return t.x,t.y+(t.tall or 160)*0.55,t.z end
local function aR(id)
local p=OF.hordeai.puppets[id]
local kind=p~=nil and OF.hordeai.KIND_BY_ID[p.kind or 1]or nil
return kind~=nil and kind.heavy==true
end
function G.wonder(kind,O,ex,ey,ez,dx,dy,dz,ak,aw)
local list=OF.hordeai.shot_targets()or{}
local up=aw~=nil and OF.arms.WEAPONS[aw.key]~=nil and OF.arms.WEAPONS[aw.key].upgraded
local k=up and 2 or 1
local T={}if kind=="star"then
local first=O~=nil and R(list,O)or nil
local cx,cy,cz
if first~=nil then cx,cy,cz=ad(first)else
cx,cy,cz=ex+dx*ak,ey+dy*ak,ez+dz*ak
end
local r=G.STAR_RADIUS*(up and 1.3 or 1)for _,t in ipairs(list)do
local x,y,z=ad(t)
local d=math.sqrt((x-cx)^2+(y-cy)^2+(z-cz)^2)if d<=r and t.id~=O then
OF.hordeai.note_hit(t.id,G.STAR_SPLASH*k*(1-0.5*d/r),"chest",1,false)end
end
local m=gMarioStates[0]if m~=nil and m.pos~=nil and math.sqrt((m.pos.x-cx)^2+(m.pos.y+80-cy)^2+(m.pos.z-cz)^2)<r then
OF.arms.hurt_self(G.STAR_SELF,OF.lang.t("Your own star"))end
T[1]={cx,cy,cz}elseif kind=="gale"then
local a_=G.GALE_LEN*(up and 1.25 or 1)for _,t in ipairs(list)do
local x,y,z=ad(t)
local px,py,pz=x-ex,y-ey,z-ez
local aB=px*dx+py*dy+pz*dz
local d=math.sqrt(px*px+py*py+pz*pz)if aB>0 and d<=a_ and aB/math.max(1,d)>=G.GALE_COS then
local h=aR(t.id)
OF.hordeai.note_hit(t.id,h and G.GALE_HEAVY*k or G.GALE_KILL,h and"gale"or"chest",1,false)end
end
for i=1,4 do
local a=a_*i/4
T[#T+1]={ex+dx*a,ey+dy*a-40,ez+dz*a}end
elseif kind=="rime"then
local a0=G.FROST_LEN*(up and 1.25 or 1)for _,t in ipairs(list)do
local x,y,z=ad(t)
local a4,py,a5=x-ex,y-ey,z-ez
local aC=a4*dx+py*dy+a5*dz
local d=math.sqrt(a4*a4+py*py+a5*a5)if aC>0 and d<=a0 and aC/math.max(1,d)>=G.FROST_COS then
OF.hordeai.note_hit(t.id,G.FROST_DAMAGE*k,"frost",up and 2 or 1,false)end
end
local st=G.state
st.mistAt=(st.mistAt or 0)+1
if st.mistAt%3==0 then
local a=a0*(0.3+0.2*(st.mistAt%2))G.sparkle(ex+dx*a,ey+dy*a-30,ez+dz*a,0.6)end
return T
elseif kind=="arc"then
local first=O~=nil and R(list,O)or nil
if first~=nil then
local ap={[first.id]=true}
local at=first
local x0,y0,z0=ad(first)T[1]={x0,y0,z0}
local aI=G.ARC_FIRST*k
for _=1,G.ARC_JUMPS+(up and 3 or 0)do
local best,al=nil,nil
local br,bs,bt=ad(at)for _,t in ipairs(list)do
if not ap[t.id]then
local x,y,z=ad(t)
local d=math.sqrt((x-br)^2+(y-bs)^2+(z-bt)^2)if d<=G.ARC_REACH and(al==nil or d<al)then best,al=t,d end
end
end
if best==nil then break end
aI=aI*G.ARC_FALL
ap[best.id]=true
OF.hordeai.note_hit(best.id,aI,"chest",1,false)
local x,y,z=ad(best)T[#T+1]={x,y,z}at=best
end
end
end
G.fx(kind,T)if#T>0 and OF.util.asks(OF.util,"send_all_unreliable")then
local parts={}for _,p in ipairs(T)do
parts[#parts+1]=string.format("%.0f,%.0f,%.0f",p[1],p[2],p[3])end
OF.util.send_all_unreliable(OF.packet_stamp({ofp=G.PACKET_FX,k=kind,p=table.concat(parts,";")}))end
return T
end
local function X(x,y,z,s)if OF.slots==nil or type(OF.slots.spawn_non_sync)~="function"then return end
OF.slots.spawn_non_sync(id_bhvSparkleSpawn,E_MODEL_SPARKLES or E_MODEL_NONE,x,y,z,function(o)
OF.util.optional("obj_scale",nil,o,s or 1)end)end
G.sparkle=X
function G.fx(kind,aJ)
local F=OF.foes
for i,p in ipairs(aJ or{})do
local x,y,z=p[1],p[2],p[3]if kind=="star"then
X(x,y,z,1.6)if F~=nil and F.wave~=nil then F.wave(x,y-60,z,30,18,12,0.6,1)end
OF.util.optional("play_sound",nil,SOUND_GENERAL_STAR_APPEARS,gGlobalSoundSource)elseif kind=="gale"then
if F~=nil and F.wave~=nil then F.wave(x,y,z,20+i*15,10,10,0.8,0)end
elseif kind=="rime"then
if F~=nil and F.fx~=nil and F.FX_MODEL~=nil and F.FX_MODEL.spike~=nil then
for s=1,5 do
local a=s*2*math.pi/5
F.fx(F.FX_SPIKE,F.FX_MODEL.spike,x+math.sin(a)*34,y,z+math.cos(a)*34,
OF.hordeai.FREEZE_FRAMES,0.7,1,function(f)f.oFaceAngleYaw=(s*13107)&0xFFFF end)end
end
OF.hordeai.ice(x,y,z,90)X(x,y+90,z,1.2)
OF.util.optional("play_sound",nil,SOUND_OBJ_FLAME_BLOWN,gGlobalSoundSource)elseif kind=="buddy"then
G.buddy_picture(aJ)break
elseif kind=="arc"then
if F~=nil and F.fx~=nil and F.FX_MODEL~=nil and F.FX_MODEL.bolt~=nil then
F.fx(F.FX_BOLT,F.FX_MODEL.bolt,x,y-90,z,8,0.8,2)end
if F~=nil and F.flame~=nil then F.flame(x,y-90,z,14,1.2,1,true)end
end
end
if kind=="arc"and#(aJ or{})>1 then
OF.util.optional("play_sound",nil,SOUND_GENERAL_EXPLOSION6,gGlobalSoundSource)end
return true
end
OF.packet_kind(G.PACKET_FX,{round=true,fields={k="str",p="str"}},function(data)if not(OF.horde.running and OF.horde.running())then return end
if data.k~="star"and data.k~="gale"and data.k~="arc"and data.k~="rime"and data.k~="buddy"then
return
end
local aD={}for x,y,z in string.gmatch(data.p,"(%-?%d+),(%-?%d+),(%-?%d+)")do
if#aD<12 then aD[#aD+1]={tonumber(x),tonumber(y),tonumber(z)}end
end
G.fx(data.k,aD)end)G.PERKS={{key="iron",letter="i",name="Ironbark Tonic",price=2400,tone="red",what="a swipe takes 40 % less"},{key="mend",letter="m",name="Mender's Draught",price=1300,tone="green",what="revive team-mates twice as fast"},{key="quick",letter="q",name="Quickhand Cordial",price=2800,tone="yellow",what="reload in half the time"},{key="fall",letter="f",name="Hammerfall Bitters",price=1900,tone="warn",what="every gun fires a quarter faster"},{key="stride",letter="s",name="Longstride Elixir",price=1700,tone="blue",what="sprint twice as long"},}G.PERK_BY={}for _,p in ipairs(G.PERKS)do G.PERK_BY[p.key]=p;G.PERK_BY[p.letter]=p end
G.PERKS_MOST=4
G.BENCH_PRICE,G.UP_AMMO_PRICE=4500,1500
G.BENCH_NAME="Tinker's Bench"G.IRON_SWIPE=0.6
G.MEND_REVIVE=0.5
G.QUICK_RELOAD=0.5
G.FALL_RATE=0.8
G.STRIDE_SPRINT=2
local A={perks={},objs={},kitSaid=nil,kitAt=nil,models={},windUsed=false,upAt=nil,perkSeen={},cleaver=false,buddies=0,buddyPics={},buddyMine={},tokens={}}G.state=A
function G.perks_table()
local out={}
local text=gGlobalSyncTable[G.PERK_KEY]if type(text)~="string"then return out end
for bu,letters in string.gmatch(text,"(%d+):(%a*)")do out[tonumber(bu)]=letters end
return out
end
local function ag()
local np=gNetworkPlayers[0]return np~=nil and np.globalIndex or-1
end
function G.has(key,bw)
local p=G.PERK_BY[key or""]if p==nil then return false end
local letters=G.perks_table()[bw or ag()]or""return string.find(letters,p.letter,1,true)~=nil
end
local function J()
local aE={}for bx,letters in pairs(A.perks)do
if letters~=""then aE[#aE+1]=bx end
end
table.sort(aE)
local parts={}for _,ba in ipairs(aE)do parts[#parts+1]=ba..":"..A.perks[ba]end
OF.util.publish(G.PERK_KEY,table.concat(parts,","))end
function G.buy_perk(aS,key)
local p=G.PERK_BY[key or""]if p==nil then return false,"Nothing to buy."end
local letters=A.perks[aS]or""if string.find(letters,p.letter,1,true)~=nil then return false,"You already drank it."end
if#letters>=G.PERKS_MOST then return false,"You cannot hold another tonic."end
local free=OF.util.asks(OF.hzworld,"take_free_tonic")and OF.hzworld.take_free_tonic(aS)if not free and not OF.horde.spend(aS,p.price,"perk")then return false,"Not enough points."end
A.perks[aS]=letters..p.letter
J()return true
end
function G.lose_perks(bb)if A.perks[bb]==nil then return false end
A.perks[bb]=nil
J()return true
end
function G.bench_use(gi)if not OF.gamemodes.room_hand()then return false end
local token=(A.tokens[gi]or 0)>0
if not token and not G.power_on()then return false,"The bench needs the power."end
local li=OF.util.local_from_global(gi)
local key=li~=nil and G.gun_up_of(li)or nil
local w=key~=nil and OF.arms.WEAPONS[key]or nil
if w==nil then return false,"Hold the gun to upgrade."end
if w.upgraded then return false,"That gun is upgraded already."end
if OF.arms.WEAPONS["up_"..key]==nil then return false,"That gun cannot be upgraded."end
if token then
A.tokens[gi]=A.tokens[gi]-1
elseif not OF.horde.spend(gi,G.BENCH_PRICE,"bench")then
return false,"Not enough points."end
if li==0 then
G.take_upgrade(OF.arms.INDEX[key])else
OF.gamemodes.room_send(li,OF.packet_stamp({ofp=G.PACKET_UP,w=OF.arms.INDEX[key]}))end
return true
end
function G.give_token(aT)if not OF.gamemodes.room_hand()or aT==nil then return nil end
local aU=OF.util.local_from_global(aT)
local key=aU~=nil and G.gun_up_of(aU)or nil
local w=key~=nil and OF.arms.WEAPONS[key]or nil
if w~=nil and not w.upgraded and OF.arms.WEAPONS["up_"..key]~=nil then
if aU==0 then
G.take_upgrade(OF.arms.INDEX[key])else
OF.gamemodes.room_send(aU,OF.packet_stamp({ofp=G.PACKET_UP,w=OF.arms.INDEX[key]}))end
return"up"end
A.tokens[aT]=(A.tokens[aT]or 0)+1
return"kept"end
function G.take_upgrade(aK)
local key=OF.arms.ORDER[tonumber(aK)or 0]
local up=key~=nil and OF.arms.WEAPONS["up_"..key]or nil
local S=OF.arms.state
if up==nil or S==nil or S.slots==nil then return false end
for index,a6 in ipairs(S.slots)do
if a6.key==key then
S.slots[index]={key="up_"..key,mag=up.mag,spare=up.spare}S.reloadAt=nil
if S.left~=nil then S.left.reloadAt=nil end
A.upAt=OF.gamemodes.room_now()if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("role",OF.lang.t(up.name),OF.lang.fill("@ - upgraded",OF.lang.t(OF.arms.WEAPONS[key].name)),{tone="accent"})end
OF.util.optional("play_sound",nil,SOUND_MENU_STAR_SOUND,gGlobalSoundSource)return true
end
end
return false
end
OF.packet_kind(G.PACKET_UP,{round=true,fields={w="int"}},function(data)if not OF.gamemodes.from_room(data)then return end
G.take_upgrade(data.w)end)G.KIT={"perk_iron","perk_mend","perk_quick","perk_fall","perk_stride","bench"}G.KIT_APART=520
function G.place_kit()
local list={}
local aL=OF.hordemaps.authored_here()if aL~=nil and type(aL.kit)=="table"then
for index,name in ipairs(G.KIT)do
local s=aL.kit[name]if type(s)=="table"then
list[#list+1]={index,s.x or s[1],s.y or s[2],s.z or s[3],s.yaw or s[4]or 0}end
end
return list
end
local ai={}for _,w in ipairs(OF.hordemaps.windows()or{})do
if w.cell~=nil then ai[w.cell]=true end
end
local ax={}for index=1,OF.hordemaps.cell_count()do
local c=OF.hordemaps.cell(index)if c~=nil and(c.d or 0)>=3 and(c.d or 0)<=8 and not ai[index]then ax[#ax+1]=index end
end
for kind=1,#G.KIT do
local best,U=nil,nil
for _,index in ipairs(ax)do
local c=OF.hordemaps.cell(index)
local near=nil
for _,p in ipairs(list)do
local d=(c.x-p[2])^2+(c.z-p[4])^2
if near==nil or d<near then near=d end
end
local score=(near or 1e9)-math.abs((c.d or 0)-5)*1000-index*0.001
if near==nil or near>=G.KIT_APART*G.KIT_APART then
if U==nil or score>U then best,U=index,score end
end
end
if best==nil then break end
local c=OF.hordemaps.cell(best)
local yaw=0
for _,other in ipairs(c.links or{})do
local o=OF.hordemaps.cell(other)if o~=nil and(o.d or 0)<(c.d or 0)then
yaw=math.floor(math.atan(o.x-c.x,o.z-c.z)*0x8000/math.pi)%0x10000
break
end
end
list[#list+1]={kind,c.x,c.y,c.z,yaw}end
return list
end
function G.pack_kit(list)
local parts={}for _,p in ipairs(list)do
parts[#parts+1]=string.format("%.0f,%.0f,%.0f,%.0f,%.0f",p[1],p[2],p[3],p[4],p[5])end
return table.concat(parts,";")end
function G.unpack_kit(text)
local out={}if type(text)~="string"then return out end
for k,x,y,z,yaw in string.gmatch(text,"(%d+),(%-?%d+),(%-?%d+),(%-?%d+),(%d+)")do
out[#out+1]={tonumber(k),tonumber(x),tonumber(y),tonumber(z),tonumber(yaw)}end
return out
end
local function am(kind)
local name=G.KIT[kind]if name=="bench"then
return function()
local _,aM=OF.arms.weapon()
local w=aM~=nil and OF.arms.WEAPONS[aM.key]or nil
if w~=nil and w.upgraded then return OF.lang.t("The gun is upgraded already")end
if not G.power_on()then return OF.lang.fill("@ - needs the power",OF.lang.t(G.BENCH_NAME))end
return OF.lang.fill("Press @ - upgrade the gun @","Y",tostring(G.BENCH_PRICE))end
end
local p=G.PERK_BY[string.sub(name,6)]return function()if G.has(p.key)then return OF.lang.fill("@ - drunk",OF.lang.t(p.name))end
return OF.lang.fill("Press @ - @","Y",OF.lang.fill("@ @",OF.lang.t(p.name),tostring(p.price)))end
end
function G.register_uses(list)for _,p in ipairs(list)do
local kind=p[1]
local name=G.KIT[kind]if name~=nil then
OF.horde.add_use({key="zc_"..name,x=p[2],y=p[3],z=p[4],reach=160,prompt=am(kind),use=function(bd)if name=="bench"then return G.bench_use(bd)end
return G.buy_perk(bd,string.sub(name,6))end})end
end
end
function G.unregister_uses()for _,name in ipairs(G.KIT)do OF.horde.remove_use("zc_"..name)end
end
local function ay(name)if A.models[name]==nil then
local geo="of_hz_"..name.."_geo"
local id=false
if OF.util.optional("mod_file_exists",false,"actors/"..geo..".bin")then
local got=OF.util.optional("smlua_model_util_get_id",nil,geo)if type(got)=="number"and got~=E_MODEL_ERROR_MODEL then id=got end
end
A.models[name]=id
end
return A.models[name]or nil
end
local function P()for i=#A.objs,1,-1 do
local o=A.objs[i]if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
A.objs[i]=nil
end
end
local function az()
local text=gGlobalSyncTable[G.KIT_KEY]if type(text)~="string"or text==""then
if#A.objs>0 then P()end
if A.kitSaid~=nil then G.unregister_uses()end
A.kitSaid=nil
return
end
local aN=false
for _,o in ipairs(A.objs)do if not OF.util.owns(o)then aN=true end end
if text==A.kitSaid and not aN then return end
P()A.kitSaid=text
local list=G.unpack_kit(text)if not OF.gamemodes.room_hand()then G.register_uses(list)end
if OF.slots==nil or type(OF.slots.spawn_non_sync)~="function"then return end
for _,p in ipairs(list)do
local model=ay(G.KIT[p[1]]or"")if model~=nil then
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,p[2],p[3],p[4],function(o)o.oFaceAngleYaw,o.oMoveAngleYaw=p[5],p[5]
OF.util.optional("obj_scale",nil,o,G.MODEL_SCALE)end)if o~=nil then A.objs[#A.objs+1]=o end
end
end
end
G.WIND_NAME="Second Wind"G.WIND_REACH,G.WIND_SHIELD,G.WIND_DAMAGE=320,90,400
function G.save_down()if A.windUsed then return false end
if#OF.horde.roster()~=1 then return false end
A.windUsed=true
if OF.util.asks(OF.arms,"set_health")then OF.arms.set_health(OF.arms.HEALTH)end
if OF.horde.me~=nil then
OF.horde.me.shieldTo=(OF.gamemodes.room_now())+G.WIND_SHIELD
end
local m=gMarioStates[0]if m~=nil and m.pos~=nil then
for _,t in ipairs(OF.hordeai.shot_targets()or{})do
local dx,dz=t.x-m.pos.x,t.z-m.pos.z
if dx*dx+dz*dz<=G.WIND_REACH*G.WIND_REACH and math.abs(t.y-m.pos.y)<300 then
OF.hordeai.note_hit(t.id,G.WIND_DAMAGE,"chest",1,false)end
end
if OF.util.asks(OF.foes,"wave")then OF.foes.wave(m.pos.x,m.pos.y,m.pos.z,40,22,14,1,1)end
end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("role",OF.lang.t(G.WIND_NAME),OF.lang.t("once a game - make it count"),{tone="good"})end
OF.util.optional("play_sound",nil,SOUND_GENERAL_COLLECT_1UP,gGlobalSoundSource)return true
end
G.CLEAVER_SCALE=4
G.BUDDY_MOST,G.BUDDY_FRAMES,G.BUDDY_RADIUS,G.BUDDY_DAMAGE=3,180,380,2400
G.BUDDY_BUTTON=L_JPAD or 0x0200
G.BUDDY_SPEED,G.BUDDY_LIFT,G.BUDDY_FALL=22,26,2.2
G.BUDDY_SCALE=0.32
G.ITEM_NAMES={cleaver="Cleaver",buddy="Wind-up Buddy"}
function G.froze(ah)if ah==nil then return false end
local bf={{ah.x,ah.y,ah.z}}G.fx("rime",bf)if OF.util.asks(OF.util,"send_all_unreliable")then
OF.util.send_all_unreliable(OF.packet_stamp({ofp=G.PACKET_FX,k="rime",p=string.format("%.0f,%.0f,%.0f",ah.x,ah.y,ah.z)}))end
return true
end
if OF.hordeai~=nil then OF.hordeai.on_freeze=G.froze end
function G.give_item(key)
local g=G.GUNS[key or""]if g==nil or not g.item then return nil end
if key=="cleaver"then
if A.cleaver then return false end
A.cleaver=true
elseif key=="buddy"then
if(A.buddies or 0)>=G.BUDDY_MOST then return false end
A.buddies=(A.buddies or 0)+1
end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("role",OF.lang.t(G.ITEM_NAMES[key]),
OF.lang.t(key=="cleaver"and"your knife is a cleaver now"or"D-pad left - throw it to draw them off"),{tone="accent"})end
OF.util.optional("play_sound",nil,SOUND_GENERAL_COIN_SPURT or SOUND_MENU_CLICK_FILE_SELECT,gGlobalSoundSource)return true
end
function G.knife_kind()return A.cleaver and"cleaver"or nil
end
function G.knife_scale()return A.cleaver and G.CLEAVER_SCALE or 1
end
function G.buddy_landing(x,y,z,yaw)
local vx,vz=math.sin(yaw*math.pi/0x8000)*G.BUDDY_SPEED,math.cos(yaw*math.pi/0x8000)*G.BUDDY_SPEED
local vy=G.BUDDY_LIFT
for i=1,90 do
local nx,ny,nz=x+vx,y+vy,z+vz
local wall=OF.util.optional("collision_find_surface_on_ray",nil,x,y,z,vx,vy,vz)if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
vx,vz=0,0
nx,nz=x,z
end
local floor=OF.util.optional("find_floor_height",nil,nx,ny+40,nz)if type(floor)=="number"and floor>-10000 and ny<=floor and vy<0 then
return nx,floor,nz,i
end
x,y,z,vy=nx,ny,nz,vy-G.BUDDY_FALL
end
return x,y,z,90
end
function G.throw_buddy(m)if(A.buddies or 0)<=0 or m==nil or m.pos==nil then return false end
A.buddies=A.buddies-1
local function go(at)
local x,y,z=m.pos.x,m.pos.y+60,m.pos.z
if type(at)=="table"and at.x~=nil then x,y,z=at.x,at.y,at.z end
local lx,ly,lz,frames=G.buddy_landing(x,y,z,m.faceAngle.y or 0)
local bg={{x,y,z},{lx,ly,lz},{frames,0,0}}A.buddyMine[#A.buddyMine+1]={x=lx,y=ly,z=lz,at=(OF.gamemodes.room_now())+frames+G.BUDDY_FRAMES}G.fx("buddy",bg)if OF.util.asks(OF.util,"send_all_unreliable")then
OF.util.send_all_unreliable(OF.packet_stamp({ofp=G.PACKET_FX,k="buddy",p=string.format("%.0f,%.0f,%.0f;%.0f,%.0f,%.0f;%.0f,0,0",x,y,z,lx,ly,lz,frames)}))end
return true
end
if OF.util.asks(OF.throws,"start")then
local ok=OF.throws.start(m,"nade_lob","buddy",go)if ok~=false then return true end
end
return go(nil)end
function G.buddy_picture(aO)
local a,b,n=aO[1],aO[2],aO[3]if a==nil or b==nil then return false end
local frames=math.max(2,math.min(90,math.floor((n~=nil and n[1])or 20)))if OF.gamemodes.room_hand()then
OF.hordeai.add_lure(b[1],b[2],b[3],frames+G.BUDDY_FRAMES)end
if#A.buddyPics>=8 then return false end
A.buddyPics[#A.buddyPics+1]={ax=a[1],ay=a[2],az=a[3],bx=b[1],by=b[2],bz=b[3],fly=frames,t=0,o=nil}return true
end
local function aa()if A.buddyModel==nil then
local got=OF.util.optional("smlua_model_util_get_id",nil,"of_wpn_buddy_geo")A.buddyModel=(type(got)=="number"and got~=E_MODEL_ERROR_MODEL)and got or false
end
return A.buddyModel or nil
end
function G.buddy_frame()
local now=OF.gamemodes.room_now()for i=#A.buddyPics,1,-1 do
local b=A.buddyPics[i]b.t=b.t+1
if(not OF.util.owns(b.o))and aa()~=nil and OF.slots~=nil
and type(OF.slots.spawn_non_sync)=="function"then
b.o=OF.slots.spawn_non_sync(id_bhvStaticObject,aa(),b.ax,b.ay,b.az,function(o)
OF.util.optional("obj_scale",nil,o,G.BUDDY_SCALE)end)end
local x,y,z,yaw
if b.t<=b.fly then
local u=b.t/b.fly
x,z=b.ax+(b.bx-b.ax)*u,b.az+(b.bz-b.az)*u
y=b.ay+(b.by-b.ay)*u+math.sin(u*math.pi)*60
yaw=math.floor(math.atan(b.bx-b.ax,b.bz-b.az)*0x8000/math.pi)+b.t*0x1400
else
local w=b.t-b.fly
local spin=w*(w>G.BUDDY_FRAMES-60 and 0.16 or 0.08)x,y,z=b.bx+math.sin(spin)*26,b.by+math.abs(math.sin(w*0.5))*3,b.bz+math.cos(spin)*26
yaw=math.floor((spin+math.pi/2)*0x8000/math.pi)if w%(w>G.BUDDY_FRAMES-60 and 6 or 14)==0 then
OF.util.optional("play_sound",nil,SOUND_GENERAL2_SWITCH_TICK_FAST,gGlobalSoundSource)end
if w%45==1 then OF.util.optional("play_sound",nil,SOUND_GENERAL_BIG_CLOCK or SOUND_GENERAL2_SWITCH_TICK_FAST,gGlobalSoundSource)end
end
if OF.util.owns(b.o)then
local o=b.o
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw=yaw&0xFFFF
o.oFaceAngleRoll=math.floor(math.sin(b.t*0.5)*0x600)
local g=o.header.gfx
g.pos.x,g.pos.y,g.pos.z=x,y,z
g.angle.y,g.angle.z=o.oFaceAngleYaw,o.oFaceAngleRoll
end
if b.t>=b.fly+G.BUDDY_FRAMES then
if OF.util.owns(b.o)then OF.util.optional("obj_mark_for_deletion",nil,b.o)end
table.remove(A.buddyPics,i)if OF.util.asks(OF.arms,"boom_picture")then OF.arms.boom_picture(b.bx,b.by,b.bz)end
end
end
for i=#A.buddyMine,1,-1 do
local b=A.buddyMine[i]if now>=b.at then
table.remove(A.buddyMine,i)for _,t in ipairs(OF.hordeai.shot_targets()or{})do
local x,y,z=ad(t)
local d=math.sqrt((x-b.x)^2+(y-b.y-60)^2+(z-b.z)^2)if d<=G.BUDDY_RADIUS then
OF.hordeai.note_hit(t.id,G.BUDDY_DAMAGE*(1-0.5*d/G.BUDDY_RADIUS),"chest",1,false)end
end
end
end
end
function G.work_buddy(m)if(A.buddies or 0)<=0 or m==nil or OF.horde.life(0)~="a"then return false end
if OF.util.menu_has_screen()then return false end
if not(OF.util.asks(OF.arms,"pad_edge")and OF.arms.pad_edge(G.BUDDY_BUTTON))then return false end
return G.throw_buddy(m)end
function G.swipe_scale()return G.has("iron")and G.IRON_SWIPE or 1
end
function G.revive_scale(bz)return G.has("mend",bz)and G.MEND_REVIVE or 1
end
local mode=OF.horde.mode
if mode~=nil then
mode.arms_wonder=function(kind,aH,bA,bB,bC,dx,dy,dz,aV,a7)if not OF.horde.running()or OF.horde.gun_down()then return nil end
return G.wonder(kind,aH,bA,bB,bC,dx,dy,dz,aV,a7)end
mode.arms_reload_scale=function()return G.has("quick")and G.QUICK_RELOAD or 1 end
mode.arms_rate_scale=function()return G.has("fall")and G.FALL_RATE or 1 end
mode.arms_sprint_scale=function()return G.has("stride")and G.STRIDE_SPRINT or 1 end
end
G.METER_KEY="ofHzMeter"G.METER_FULL,G.METER_KNIFE,G.METER_SPECIAL,G.METER_EVERY=40,2,5,15
G.POUND_RADIUS,G.POUND_HP,G.POUND_PAY,G.POUND_LIFT=380,3,0.5,46
G.POUND_BUTTON=B_BUTTON or 0x4000
local M={meter={},said=nil,saidAt=-99,pounding=nil,leap=nil,sentAt=-99}G.meters=M
function G.meter_add(aW,a1,aX)if aW==nil or a1==nil then return 0 end
local kind=OF.hordeai.KINDS[a1.kind or"walker"]
local n=(kind~=nil and kind.key~="walker"and kind.id~=nil and kind.id>=10)and G.METER_SPECIAL
or(aX and G.METER_KNIFE or 1)M.meter[aW]=math.min(G.METER_FULL,(M.meter[aW]or 0)+n)return M.meter[aW]end
function G.meter_text()
local aF={}for bD,n in pairs(M.meter)do if n>0 then aF[#aF+1]=bD end end
table.sort(aF)
local parts={}for _,bh in ipairs(aF)do parts[#parts+1]=bh..":"..math.floor(M.meter[bh])end
return table.concat(parts,",")end
function G.meter_of(bi)if OF.gamemodes.room_hand()then return M.meter[bi]or 0 end
local text=gGlobalSyncTable[G.METER_KEY]if type(text)~="string"then return 0 end
local v=string.match(text,"%f[%d]"..tostring(bi)..":(%d+)")return tonumber(v)or 0
end
local function N(force)
local t=OF.gamemodes.room_now()if not force and t-M.saidAt<G.METER_EVERY then return end
local text=G.meter_text()if text~=M.said then
M.said,M.saidAt=text,t
OF.util.publish(G.METER_KEY,text)end
end
function G.forget_seat(aP)if not OF.gamemodes.room_hand()or aP==nil then return false end
if A.perks[aP]~=nil then
A.perks[aP]=nil
J()end
if M.meter[aP]~=nil then
M.meter[aP]=nil
N(true)end
return true
end
OF.horde.on("zombie_killed",function(bj,bk,a8,aY)
local _=a8
if M.pounding==bj then return end
G.meter_add(bj,bk,aY)end)table.insert(OF.horde.PAY_SCALES,function(bE,n,why)
local _=n
if M.pounding~=nil and M.pounding==bE and why~="refund"then return G.POUND_PAY end
return 1
end)
function G.pound(aZ,x,y,z)if not OF.gamemodes.room_hand()or(M.meter[aZ]or 0)<G.METER_FULL then return false,"Not charged."end
M.meter[aZ]=0
local _,round=OF.horde.state()
local bl=math.floor(OF.horde.hp_for(round)*G.POUND_HP)M.pounding=aZ
local n=0
for _,aq in ipairs(OF.hordeai.host~=nil and OF.hordeai.host.list or{})do
local dx,dz=aq.x-x,aq.z-z
if aq.state~=OF.hordeai.DEAD and dx*dx+dz*dz<=G.POUND_RADIUS*G.POUND_RADIUS
and math.abs(aq.y-y)<300 then
if OF.hordeai.damage(aq.id,bl,aZ,"chest",1,false)~=nil then n=n+1 end
end
end
M.pounding=nil
if OF.util.asks(OF.hzworld,"wave_at")then OF.hzworld.wave_at(x,y,z)end
N(true)return true
end
function G.work_pound(m)if m==nil or m.playerIndex~=0 or OF.horde.life(0)~="a"then
M.leap=nil
return false
end
local t=OF.gamemodes.room_now()if M.leap~=nil then
M.leap.t=M.leap.t+1
if m.action==ACT_GROUND_POUND_LAND or(M.leap.pounding and(m.action&(ACT_FLAG_AIR or 0x800))==0)then
M.leap=nil
if t-M.sentAt>30 then
M.sentAt=t
OF.util.report(OF.net.host_does(OF.horde.ASK,"pound",0))end
return true
end
if not M.leap.pounding and(m.vel.y<10 or M.leap.t>=14)then
M.leap.pounding=true
set_mario_action(m,ACT_GROUND_POUND,0)end
if M.leap.t>90 then M.leap=nil end
return true
end
local pad=m.controller
if pad==nil or G.meter_of(ag())<G.METER_FULL then return false end
if not OF.util.has_flag(pad.buttonDown or 0,OF.horde.USE)then return false end
if not OF.util.has_flag(pad.buttonPressed or 0,G.POUND_BUTTON)then return false end
M.leap={t=0,pounding=false}set_mario_action(m,ACT_JUMP,0)m.vel.y=G.POUND_LIFT
return true
end
function G.pounding_now()return M.leap~=nil
end
G.POUND_DROP=52
function G.pound_hud(aj,bF,bG)
local _=bF
local n=G.meter_of(ag())
local x,y=aj.MARGIN,bG-aj.MARGIN-44-G.POUND_DROP
local w=220
local full=n>=G.METER_FULL
local aG=full and((OF.gamemodes.room_now())//10)%2==0
local bn=math.floor(100*math.min(1,n/G.METER_FULL))
local aQ=full and OF.lang.t("Y + B - shockwave")or OF.lang.fill("Shockwave charging @%",tostring(bn))if type(aj.labelled_bar)=="function"then
aj.labelled_bar(x,y,w,math.min(1,n/G.METER_FULL),(full and not aG)and"accent"or"ink2",aQ,{h=6})return
end
aj.rect(x,y,w*math.min(1,n/G.METER_FULL),4,full and"accent"or"ink2",230)aj.text(aQ,x,y-22,"caption",(full and not aG)and"accent"or"ink",255,"left")end
function G.hand_save()return{perks=A.perks,tokens=A.tokens,windUsed=A.windUsed,cleaver=A.cleaver,kitAt=A.kitAt~=nil,meter=M.meter,pounding=M.pounding,leap=M.leap}end
function G.hand_load(t)A.perks,A.tokens=t.perks or{},t.tokens or{}A.windUsed,A.cleaver=t.windUsed==true,t.cleaver==true
A.kitAt=t.kitAt and 0 or nil
M.meter,M.pounding,M.leap=t.meter or{},t.pounding,t.leap
M.said,M.saidAt=nil,-99
return true
end
function G.host_frame()if not OF.gamemodes.room_hand()then return end
local phase=OF.horde.state()if phase~=OF.horde.SCAN and A.kitAt==nil then
A.kitAt=OF.gamemodes.room_now()
local list=G.place_kit()G.register_uses(list)
OF.util.publish(G.KIT_KEY,G.pack_kit(list))end
for _,entry in ipairs(OF.horde.roster())do
local a9=OF.horde.life(entry.localIndex)
local bo=entry.np.globalIndex
if a9~="a"and A.perks[bo]~=nil then G.lose_perks(bo)end
end
N(false)end
local function ao()
local now=G.perks_table()for bp,letters in pairs(now)do
local was=A.perkSeen[bp]or""if#letters>#was then
local bH=OF.util.local_from_global(bp)if bH==0 then
local p=G.PERK_BY[string.sub(letters,-1)]if p~=nil and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("role",OF.lang.t(p.name),OF.lang.t(p.what),{tone="good"})end
end
OF.util.optional("play_sound",nil,SOUND_GENERAL_HEART_SPIN,gGlobalSoundSource)end
end
A.perkSeen=now
end
function G.frame()az()ao()G.work_buddy(gMarioStates[0])G.buddy_frame()G.work_pound(gMarioStates[0])
local w=OF.arms.weapon()
local t=OF.gamemodes.room_now()if w~=nil and w.upgraded and t%24==0 and OF.horde.life(0)=="a"and OF.util.asks(OF.shooter,"muzzle_tip")then
local x,y,z=OF.shooter.muzzle_tip(gMarioStates[0])if type(x)=="number"then X(x,y,z,0.35)end
end
end
function G.hud(ae,sw,sh,phase)
local _=sw
if phase==OF.horde.OVER or OF.horde.life(0)~="a"then return end
local letters=G.perks_table()[ag()]or""
local x,y=ae.MARGIN,sh-ae.MARGIN-44-40
for i=1,#letters do
local p=G.PERK_BY[string.sub(letters,i,i)]if p~=nil then
ae.rect(x,y,26,26,"plate",220)ae.rect(x+2,y+2,22,22,p.tone,230)ae.text(string.upper(p.letter),x+13,y+3,"body","ink",255,"center")x=x+30
end
end
G.pound_hud(ae,sw,sh)if(A.buddies or 0)>0 then
local label=OF.lang.fill("D-pad left - Buddy x@",tostring(A.buddies))ae.rect(x,y,160,26,"plate",220)ae.text(label,x+80,y+3,"body","accent",255,"center")end
end
function G.stand_down()P()G.unregister_uses()A.kitSaid,A.kitAt,A.windUsed,A.upAt=nil,nil,false,nil
A.perks,A.perkSeen,A.tokens={},{},{}for _,b in ipairs(A.buddyPics)do
if OF.util.owns(b.o)then OF.util.optional("obj_mark_for_deletion",nil,b.o)end
end
A.cleaver,A.buddies,A.buddyPics,A.buddyMine=false,0,{},{}M.meter,M.said,M.saidAt,M.pounding,M.leap={},nil,-99,nil,nil
if OF.util.is_host()then
if gGlobalSyncTable[G.METER_KEY]~=nil then OF.util.publish(G.METER_KEY,nil)end
if gGlobalSyncTable[G.KIT_KEY]~=nil then OF.util.publish(G.KIT_KEY,nil)end
if gGlobalSyncTable[G.PERK_KEY]~=nil then OF.util.publish(G.PERK_KEY,nil)end
end
end
if OF.hordeai~=nil then OF.hordeai.HIT_MOST=math.max(OF.hordeai.HIT_MOST or 0,G.HIT_MOST)end
OF.horde.plug("arsenal",{frame=function()G.frame()end,host_frame=function()G.host_frame()end,hud=function(bq,bI,bJ,phase)G.hud(bq,bI,bJ,phase)end,stand_down=function()G.stand_down()end,save_down=function()return G.save_down()end,swipe_scale=function()return G.swipe_scale()end,revive_scale=function(bK)return G.revive_scale(bK)end,give_item=function(key)return G.give_item(key)end,knife_kind=function()return G.knife_kind()end,knife_scale=function()return G.knife_scale()end,})
function G.ready()return type(G.frame)=="function"and type(G.box_pick)=="function"end
