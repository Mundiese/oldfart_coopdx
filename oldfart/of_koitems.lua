local P=OF.bind("obj_get_first_with_behavior_id")
OF=OF or{}
OF.koitems=OF.koitems or{}
local items=OF.koitems
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}table.insert(OF.SLOT_NEEDS,function()return{E_MODEL_HEART,E_MODEL_RED_COIN,E_MODEL_EXCLAMATION_BOX,E_MODEL_MARIOS_METAL_CAP,E_MODEL_MARIOS_WING_CAP,E_MODEL_AMP,E_MODEL_BLACK_BOBOMB,E_MODEL_BLUE_COIN,E_MODEL_BREAKABLE_BOX_SMALL,E_MODEL_STAR,E_MODEL_METALLIC_BALL}end)items.LIST_KEY="ofKoItems"items.GRAB_KEY="ofKoGrab"items.USE_KEY="ofKoUse"items.RATE={l={lo=600,hi=900},m={lo=300,hi=600},h={lo=150,hi=300},}
local ah={}
function items.sprite_model(geo)if geo==nil then return nil end
local id=ah[geo]if id==nil then
id=false
if OF.util.optional("mod_file_exists",false,"actors/"..geo..".bin")then
local got=OF.util.optional("smlua_model_util_get_id",nil,geo)if type(got)=="number"and got~=E_MODEL_ERROR_MODEL then id=got end
end
ah[geo]=id
end
return id or nil
end
function items.forget_sprites()ah={}end
items.HAMMER_GEO="of_hammer_geo"items.HAMMER_SCALE=1.9
items.HAMMER_STAND_IN_SCALE=0.6
function items.hammer_model()
local id=items.sprite_model(items.HAMMER_GEO)if id~=nil then return id,items.HAMMER_SCALE end
return E_MODEL_METALLIC_BALL,items.HAMMER_STAND_IN_SCALE
end
items.KINDS={{key="b",name="Bob-omb",weight=4},{key="h",name="Heart",weight=1,flat=true,model=function()return E_MODEL_HEART end,scale=1.0,heal=100},{key="t",name="Tomato",weight=2,flat=true,coinFrames=true,sprite="of_ko_tomato_geo",spriteScale=0.9,model=function()return E_MODEL_RED_COIN end,scale=1.2,heal=60},{key="p",name="Quake Block",weight=2,sprite="of_ko_quake_geo",spriteScale=0.9,model=function()return E_MODEL_EXCLAMATION_BOX end,scale=0.5,anim=3},{key="m",name="Metal Cap",weight=2,model=function()return E_MODEL_MARIOS_METAL_CAP end,scale=1.6,frames=600},{key="w",name="Wing Cap",weight=2,model=function()return E_MODEL_MARIOS_WING_CAP end,scale=1.6,frames=360},{key="l",name="Lightning",weight=1,flat=true,sprite="of_ko_bolt_geo",spriteScale=0.9,model=function()return E_MODEL_AMP end,scale=0.6,frames=400},{key="s",name="Star",weight=1,model=function()return E_MODEL_STAR end,scale=0.8,frames=320},{key="r",name="Hammer",weight=1,model=function()return(items.hammer_model())end,scaleOf=function()return select(2,items.hammer_model())end,frames=320},{key="o",name="Blue Coin",weight=3,flat=true,coinFrames=true,model=function()return E_MODEL_BLUE_COIN end,scale=1.2,heal=20},{key="c",name="Crate",weight=2,model=function()return E_MODEL_BREAKABLE_BOX_SMALL end,scale=1.0,crate=2},}items.BY_KEY={}for _,kind in ipairs(items.KINDS)do items.BY_KEY[kind.key]=kind end
items.LIST_MOST=12
items.LIFE=900
items.BOMB_ON_LIST=30
items.BOMB_MARK=0x4F470100
items.REACH=140
items.REACH_UP=180
items.PICK_BUTTON=A_BUTTON or 0x8000
items.ITEM_SAMPLE="sound/of_ko_item.aiff"items.ITEM_VOLUME=1.0
items.GRAB_SAMPLE=items.ITEM_SAMPLE
items.GRAB_VOLUME=items.ITEM_VOLUME
items.FIGHTER_GRAB_VOICE=CHAR_SOUND_HRMM
items.SOUNDS={items.ITEM_SAMPLE}
function items.pickup_sound(m)if m==nil or m.pos==nil then return false end
local mp=OF.mappacks
if mp~=nil and type(mp.play)=="function"and mp.play(items.ITEM_SAMPLE,{x=m.pos.x,y=m.pos.y,z=m.pos.z},items.ITEM_VOLUME)then
return true
end
local source=m.marioObj~=nil and m.marioObj.header~=nil
and m.marioObj.header.gfx~=nil and m.marioObj.header.gfx.cameraToObject or nil
if SOUND_MENU_STAR_SOUND~=nil and source~=nil then
OF.util.optional("play_sound",nil,SOUND_MENU_STAR_SOUND,source)end
return false
end
items.grab_sound=items.pickup_sound
function items.fighter_grab_sound(m)if m==nil then return false end
OF.util.optional("play_character_sound",nil,m,items.FIGHTER_GRAB_VOICE)return true
end
items.SPARKLES=PARTICLE_SPARKLES or(1<<3)items.FLAIR={h="SOUND_GENERAL_HEART_SPIN",t="SOUND_GENERAL_HEART_SPIN",o="SOUND_GENERAL_COIN",m="SOUND_MENU_POWER_METER",w="SOUND_MENU_POWER_METER",s="SOUND_MENU_STAR_SOUND",l="SOUND_GENERAL_BIG_POUND",r="SOUND_GENERAL_BIG_POUND",p="SOUND_GENERAL_BIG_POUND",}
function items.pickup_flair(m,key)if m==nil then return false end
m.particleFlags=(m.particleFlags or 0)|items.SPARKLES
local name=items.FLAIR[key]
local id=name~=nil and rawget(_G,name)or nil
if id~=nil and OF.util.asks(OF.gamemodes,"round_sound")then
OF.gamemodes.round_sound(id)end
return true
end
items.BOMB_TOUCH=110
items.BOMB_SAFE=20
items.LIFT=50
items.BOB=12
items.SPIN=0x300
items.SPREAD=0.75
items.FLOOR_BELOW=800
items.FLOOR_ABOVE=1400
items.POW_REACH=2500
items.HOVER_FALL=12
items.HOVER_BOOST=30
items.HOVER_BOOSTS=3
items.LIGHTNING_DAMAGE=1.5
items.HAMMER_BALL=6
function items.crowd(n)n=math.max(1,tonumber(n)or 1)return math.sqrt(n/4)end
function items.cap(n)n=math.max(1,tonumber(n)or 1)return 2+math.ceil(n/3)end
function items.wait_for(aZ,n,aA)
local rate=items.RATE[aZ]if rate==nil then return nil end
aA=tonumber(aA)if aA==nil then aA=OF.util.random_int(rate.lo,rate.hi)end
return math.max(1,math.floor(aA/items.crowd(n)))end
function items.pick(aB,aH)
local total=0
for _,kind in ipairs(items.KINDS)do
if not(aH and kind.crate)then total=total+kind.weight end
end
aB=tonumber(aB)or OF.util.random_int(1,total)for _,kind in ipairs(items.KINDS)do
if not(aH and kind.crate)then
if aB<=kind.weight then return kind.key end
aB=aB-kind.weight
end
end
return items.KINDS[1].key
end
function items.pack(list)
local pieces={}for _,it in ipairs(list or{})do
table.insert(pieces,string.format("%.0f,%s,%.0f,%.0f",it.serial,it.kind,math.floor(it.x),math.floor(it.z)))end
return table.concat(pieces,";")end
function items.unpack(text)
local out={}if type(text)~="string"then return out end
for serial,kind,x,z in string.gmatch(text,"(%d+),(%a),(-?%d+),(-?%d+)")do
if items.BY_KEY[kind]~=nil then
table.insert(out,{serial=tonumber(serial),kind=kind,x=tonumber(x),z=tonumber(z)})end
end
return out
end
local U,R=nil,{}
function items.standing()
local text=gGlobalSyncTable[items.LIST_KEY]if text~=U or R==nil then
U,R=text,items.unpack(text)end
return R
end
local function api()return OF.gm_ko_api
end
local function aC(key)return OF.gamemodes.option_now(key)end
function items.floor_at(x,z,box)if box==nil then return nil end
local y=OF.util.optional("find_floor_height",nil,x,box.y+items.FLOOR_ABOVE,z)if type(y)~="number"then return nil end
if y<box.y-items.FLOOR_BELOW or y>box.y+items.FLOOR_ABOVE then return nil end
return y
end
function items.spot(box,tries)
local a=api()if box==nil or a==nil then return nil end
if box.items~=nil and#box.items>0 then
local at=box.items[OF.util.random_int(1,#box.items)]return at.x,box.z
end
local half=math.floor(a.RIM*items.SPREAD)
local here=a.box()~=nil
for _=1,(tries or 8)do
local x=box.x+OF.util.random_int(-half,half)
local z=box.z or a.LINE_Z
if not here or items.floor_at(x,z,box)~=nil then return x,z end
end
return nil
end
local host={list={},serial=0,wait=nil,age={},seenGrab={}}
local function aD()
local a=api()if a==nil then return{}end
return OF.gamemodes.with_role(a.ROLE_FIGHT)end
function items.bombs()
local found={}if id_bhvBobomb==nil then return found end
local o=P(id_bhvBobomb)
local guard=0
while o~=nil and guard<512 do
guard=guard+1
local ok,params=pcall(function()return o.oBehParams end)if ok and type(params)=="number"and math.floor(params/256)==math.floor(items.BOMB_MARK/256)then
table.insert(found,o)end
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)end
return found
end
items.toldBombs=0
function items.room_bombs()if OF.util.asks(OF.gamemodes,"room_by_lead")and OF.gamemodes.room_by_lead()then
return items.toldBombs
end
return#items.bombs()end
local function X()
OF.util.publish(items.LIST_KEY,items.pack(host.list))end
function items.void_on_list()
local out={}
local box=items.round_box()if box==nil then return out end
for _,it in ipairs(items.unpack(gGlobalSyncTable[items.LIST_KEY]))do
if it.kind~="b"and items.floor_at(it.x,it.z,box)==nil then out[#out+1]=it.serial end
end
return out
end
function items.host_drop(serial)for i=#host.list,1,-1 do
if host.list[i].serial==serial then
table.remove(host.list,i)host.age[serial]=nil
X()return true
end
end
return false
end
function items.host_step()
local a=api()if a==nil then return false end
local aS=aC("i")if items.RATE[aS]==nil then
if#host.list>0 then
host.list={}X()end
return false
end
local changed=false
local aK=gGlobalSyncTable[items.LIST_KEY]if type(aK)~="string"then aK=""end
if aK~=items.pack(host.list)then host.list=items.unpack(aK)end
for _,entry in ipairs(OF.util.connected_players())do
local row=gPlayerSyncTable[entry.localIndex]
local aL=row~=nil and row[items.GRAB_KEY]or 0
if type(aL)=="number"and aL~=(host.seenGrab[entry.localIndex]or 0)then
host.seenGrab[entry.localIndex]=aL
for i=#host.list,1,-1 do
if host.list[i].serial==aL then
local was=table.remove(host.list,i)changed=true
local kind=items.BY_KEY[was.kind]for k=1,(kind~=nil and kind.crate or 0)do
if#host.list>=items.LIST_MOST then break end
host.serial=host.serial%255+1
table.insert(host.list,{serial=host.serial,kind=items.pick(nil,true),x=was.x+(k-1.5)*2*items.REACH,z=was.z})host.age[host.serial]=0
end
end
end
end
end
for i=#host.list,1,-1 do
local it=host.list[i]host.age[it.serial]=(host.age[it.serial]or 0)+1
local a_=it.kind=="b"and items.BOMB_ON_LIST or items.LIFE
if host.age[it.serial]>a_ then
table.remove(host.list,i)host.age[it.serial]=nil
changed=true
end
end
local n=#aD()if host.wait==nil then host.wait=items.wait_for(aS,n)end
host.wait=host.wait-1
if host.wait<=0 then
host.wait=items.wait_for(aS,n)
local live=0
for _,it in ipairs(host.list)do
if it.kind~="b"then live=live+1 end
end
live=live+items.room_bombs()
local box=items.round_box()if live<items.cap(n)and#host.list<items.LIST_MOST and box~=nil then
local x,z=items.spot(box)if x~=nil then
host.serial=host.serial%255+1
table.insert(host.list,{serial=host.serial,kind=items.pick(),x=x,z=z})host.age[host.serial]=0
changed=true
end
end
end
if changed then X()end
return changed
end
function items.round_box()
local a=api()if a==nil then return nil end
local mine=a.box()if mine~=nil then return mine end
for _,entry in ipairs(aD())do
local box=entry.np~=nil
and items.box_of(entry.np.currLevelNum,entry.np.currAreaIndex)or nil
if box~=nil then return box end
end
return nil
end
function items.box_of(level,area)
local a=api()if a==nil or not OF.util.asks(a,"stage_of")then return nil end
return a.stage_of(level,area)end
local pictures={}
local taken={}
local aj={}
local N={}
local ak={}
local T={}
local function ay(list)
local now={}for _,it in ipairs(list)do
local s=it.serial
now[s]=true
if not T[s]then
taken[s],aj[s],N[s],ak[s]=nil,nil,nil,nil
end
end
T=now
end
local G={kind=nil,left=0}
local ab=0
local al={}
local am=0
local function aa(serial)
local p=pictures[serial]pictures[serial]=nil
if p==nil then return end
if OF.util.asks(OF.shooter,"still_ours")and OF.shooter.still_ours(p.obj,id_bhvStaticObject,p.model)then
OF.util.optional("obj_mark_for_deletion",nil,p.obj)end
end
local function ap()
local a6=gNetworkPlayers[0]return a6~=nil and a6.globalIndex or 0
end
local function az(p)if p==nil then return false end
if not OF.util.asks(OF.shooter,"still_ours")then
return OF.util.alive(p.obj)and p.obj.activeFlags~=0
end
return OF.shooter.still_ours(p.obj,id_bhvStaticObject,p.model)end
function items.draw()
local a=api()
local box=a~=nil and a.box()or nil
local wanted={}
local aE=items.standing()ay(aE)if box~=nil and aC("i")~="n"then
for _,it in ipairs(aE)do
local kind=items.BY_KEY[it.kind]if it.kind=="b"then
if not aj[it.serial]and OF.util.asks(OF.modifiers,"bomb_mine_to_drop")and OF.modifiers.bomb_mine_to_drop()then
aj[it.serial]=true
items.drop_bomb(it,box)end
elseif not taken[it.serial]and kind~=nil and kind.model~=nil then
local y=items.floor_at(it.x,it.z,box)if y~=nil then
wanted[it.serial]=true
local p=pictures[it.serial]
local ao=items.look_of(kind)
local model=ao.model
if not az(p)and model~=nil then
local a7=OF.slots.spawn_non_sync(id_bhvStaticObject,model,it.x,y+items.LIFT,it.z,function(o)o.oOpacity=255
o.globalPlayerIndex=ap()if ao.anim~=nil then o.oAnimState=ao.anim end
OF.util.optional("obj_scale",nil,o,ao.scale)if ao.flat then OF.util.optional("obj_set_billboard",nil,o)end
end,true)p={obj=a7,model=model,kind=it.kind,x=it.x,y=y,z=it.z}pictures[it.serial]=p
end
if p~=nil and p.obj~=nil and OF.util.alive(p.obj)then
p.obj.oOpacity=255
if ao.flat then
OF.util.optional("obj_set_billboard",nil,p.obj)if ao.coinFrames then p.obj.oAnimState=am%8 end
else
p.obj.oFaceAngleYaw=(am*items.SPIN)%0x10000
end
p.obj.oPosY=y+items.LIFT+items.BOB*math.sin(am/10)end
end
end
end
end
for serial in pairs(pictures)do
if not wanted[serial]then aa(serial)end
end
return wanted
end
function items.look_of(kind)
local aN=items.sprite_model(kind.sprite)if aN~=nil then
return{model=aN,scale=kind.spriteScale or 1,flat=true}end
local scale=kind.scale or 1
if kind.scaleOf~=nil then scale=kind.scaleOf()end
local model=kind.model~=nil and kind.model()or nil
local a0=kind.flat or(model~=nil and OF.util.asks(OF.slots,"sprite_kind")and OF.slots.sprite_kind(model)~=nil)or nil
return{model=model,scale=scale,flat=a0,coinFrames=kind.coinFrames,anim=kind.anim}end
function items.drop_bomb(it,box)
local y=items.floor_at(it.x,it.z,box)if y==nil then return nil end
return OF.slots.spawn_sync(id_bhvBobomb,E_MODEL_BLACK_BOBOMB,it.x,y+20,it.z,
function(o)o.oBehParams=items.BOMB_MARK+(it.serial%256)end)end
function items.watch_bombs()for _,o in ipairs(items.bombs())do
local serial=(o.oBehParams or 0)%256
local aF=o.oHeldState==(HELD_HELD or 1)if aF then
local np=gNetworkPlayers[o.heldByPlayerIndex or 0]if np~=nil and type(np.globalIndex)=="number"then
N[serial]=np.globalIndex
end
elseif not ak[serial]and o.oAction==(BOBOMB_ACT_LAUNCHED or 1)and N[serial]==nil then
local best,aW=nil,300*300
for _,entry in ipairs(OF.util.connected_players())do
local m=gMarioStates[entry.localIndex]if m~=nil and m.pos~=nil then
local dx,dy,dz=m.pos.x-o.oPosX,m.pos.y-o.oPosY,m.pos.z-o.oPosZ
local d=dx*dx+dy*dy+dz*dz
if d<aW and entry.np~=nil then best,aW=entry.np.globalIndex,d end
end
end
N[serial]=best
end
ak[serial]=aF
if not aF and(o.oTimer or 0)>items.LIFE and o.oAction~=(BOBOMB_ACT_LAUNCHED or 1)then
OF.util.optional("obj_mark_for_deletion",nil,o)end
end
end
function items.blame_of(av)if av==nil then return nil end
local ok,aO=pcall(function()return av.parentObj end)if not ok or aO==nil then return nil end
local a8,params=pcall(function()return aO.oBehParams end)if not a8 or type(params)~="number"then return nil end
if math.floor(params/256)~=math.floor(items.BOMB_MARK/256)then return nil end
return N[params%256]end
local function aw()
local a9=gNetworkPlayers[0]return a9~=nil and a9.globalIndex or nil
end
local function aT(kind)
OF.notify.show("@ picked up","good",3,kind.name)
OF.gamemodes.cue("good",nil,"smashitem")end
function items.apply(key)
local a=api()
local kind=items.BY_KEY[key]
local m=gMarioStates[0]if a==nil or kind==nil or m==nil then return false end
if kind.heal~=nil then
local off=kind.heal
if a.on_hp()then off=kind.heal/2.5 end
a.set_percent(a.percent()-off)elseif key=="p"or key=="l"then
ab=ab+1
OF.util.publish_row(0,items.USE_KEY,key..":"..tostring(ab))if key=="p"then
items.quake_feel(m)items.quake_targets(m)end
elseif kind.crate~=nil then
OF.gamemodes.round_sound(SOUND_GENERAL_BREAK_BOX)elseif key=="m"or key=="w"or key=="s"or key=="r"then
if G.kind~=nil and items.end_held~=nil then items.end_held(m)end
G.kind,G.left=key,kind.frames
if(key=="m"or key=="w")and OF.util.asks(OF.korules,"wear")then
OF.korules.wear(m,key=="m"and MARIO_METAL_CAP or MARIO_WING_CAP)end
if key=="w"then items.boostsLeft=items.HOVER_BOOSTS end
if key=="s"then
ab=ab+1
OF.util.publish_row(0,items.USE_KEY,key..":"..tostring(ab))end
end
aT(kind)items.pickup_flair(m,key)return true
end
function items.grab_with_a(m)if m==nil or m.controller==nil or m.pos==nil then return nil end
if not OF.util.has_flag(m.controller.buttonPressed or 0,items.PICK_BUTTON)then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)or m.heldObj~=nil then return nil end
local what=nil
if items.touch(m)~=nil then
what="item"else
for _,o in ipairs(items.bombs())do
if o.oHeldState==(HELD_FREE or 0)then
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
if dx*dx+dz*dz<=items.REACH*items.REACH
and math.abs(m.pos.y-o.oPosY)<=items.REACH_UP then
m.interactObj,m.usedObj=o,o
set_mario_action(m,ACT_PICKING_UP,0)if items.grab_sound(m)and MARIO_MARIO_SOUND_PLAYED~=nil then
m.flags=(m.flags or 0)|MARIO_MARIO_SOUND_PLAYED
end
what="bomb"break
end
end
end
end
if what~=nil then
m.controller.buttonPressed=m.controller.buttonPressed-items.PICK_BUTTON
end
return what
end
function items.touch(m)
local a=api()if a==nil or m==nil or m.pos==nil then return nil end
for serial,p in pairs(pictures)do
if not taken[serial]then
local dx,dz=m.pos.x-p.x,m.pos.z-p.z
local dy=m.pos.y-(p.y+items.LIFT)if dx*dx+dz*dz<=items.REACH*items.REACH
and math.abs(dy)<=items.REACH_UP then
taken[serial]=true
aa(serial)
OF.util.publish_row(0,items.GRAB_KEY,serial)items.pickup_sound(m)items.apply(p.kind)return serial
end
end
end
return nil
end
local function ae(m)
local was=G.kind
G.kind,G.left=nil,0
if was==nil or not OF.util.asks(OF.korules,"unwear")then return end
if was=="m"and not OF.korules.metal_row()then
OF.korules.unwear(m,MARIO_METAL_CAP)elseif was=="w"and not OF.korules.wing_row()then
OF.korules.unwear(m,MARIO_WING_CAP)end
end
items.end_held=ae
local ad={}
function items.power_of(i)if i==0 then
if(G.kind=="s"or G.kind=="r")and G.left>0 then return G.kind end
return nil
end
local p=ad[i]if p~=nil and p.left>0 then return p.kind end
return nil
end
local J=0
local function ag()if J<=0 then return end
J=0
if OF.util.asks(OF.cheats,"end_timed_size")then OF.cheats.end_timed_size()end
end
function items.read_uses(m)
local a=api()
local me=aw()for _,entry in ipairs(OF.util.connected_players())do
local who=entry.localIndex
if who~=0 then
local row=gPlayerSyncTable[who]
local aq=row~=nil and row[items.USE_KEY]or""if aq==nil then aq=""end
if type(aq)=="string"then
local first=al[who]==nil
if aq~=al[who]then
al[who]=aq
local key=string.match(aq,"^(%a):%d+$")if not first and key=="s"then
ad[who]={kind=key,left=items.BY_KEY[key].frames}end
if not first and key~=nil and a~=nil and a.fighting()then
local aM=gMarioStates[who]
local by=entry.np~=nil and entry.np.globalIndex or nil
if key=="p"then
items.quake_feel(aM)items.pow_on_me(m,aM,by)elseif key=="l"and not(aM~=nil and OF.util.asks(OF.teams,"refuses_hit")and OF.teams.refuses_hit(aM,m))then
items.bolt_on_me(m)end
end
end
end
end
end
return me
end
function items.pow_on_me(m,aU,by)
local a=api()if a==nil or m==nil or aU==nil or aU.pos==nil or m.pos==nil then return false end
OF.gamemodes.cue("hazard",nil,"smashpow")
local kind="pow"if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x00000800)and m.pos.y>(m.floorHeight or-20000)+40 then
kind="pow_air"end
return a.take_hit({pos=aU.pos,faceAngle={y=0},flags=0},kind,nil,by)~=nil
end
function items.quake_feel(bi)
OF.util.optional("set_environmental_camera_shake",nil,SHAKE_ENV_EXPLOSION or 7)
OF.util.optional("set_camera_shake_from_hit",nil,SHAKE_LARGE_DAMAGE or 5)for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local ba=gNetworkPlayers[i]if m~=nil and ba~=nil and ba.connected and(i==0 or OF.groups.beside(i))then
m.particleFlags=(m.particleFlags or 0)|(PARTICLE_MIST_CIRCLE or 0)|(PARTICLE_TRIANGLE or 0)|(PARTICLE_HORIZONTAL_STAR or 0)end
end
if OF.util.asks(OF.gamemodes,"round_sound")then
OF.gamemodes.round_sound(SOUND_GENERAL_BIG_POUND or SOUND_ACTION_HIT_3)if SOUND_OBJ_THWOMP~=nil then OF.gamemodes.round_sound(SOUND_OBJ_THWOMP)end
end
return true
end
function items.quake_targets(a1)
local list=OF.util.asks(OF.kohit,"actors")and OF.kohit.actors()or nil
local a=api()
local mode=a~=nil and a.mode or nil
if list==nil or a1==nil or mode==nil or type(mode.ko_hit_actor)~="function"then return 0 end
local n=0
for _,t in ipairs(list)do
local floor=OF.util.optional("find_floor_height",nil,t.x,t.y+100,t.z)
local kind=(type(floor)=="number"and t.y>floor+40)and"pow_air"or"pow"
local row=a.MOVES[kind]
local bb,a2=pcall(mode.ko_hit_actor,t.id,row~=nil and row.d or 10,kind,{pos={x=t.x,y=t.y,z=t.z},faceAngle={y=0},flags=0},{x=t.x,y=t.y+20,z=t.z})if bb and a2 then n=n+1 end
end
return n
end
function items.hovering()if G.kind=="w"and G.left>0 then return true end
return OF.util.asks(OF.korules,"wing_row")and OF.korules.wing_row()end
function items.hover_boost(m)if m==nil or m.controller==nil or m.vel==nil or not items.hovering()then return false end
local bd=m.action or 0
if not OF.util.has_flag(bd,ACT_FLAG_AIR or 0x800)then
items.boostsLeft=items.HOVER_BOOSTS
return false
end
local aX=(X_BUTTON or 0x0040)|(Y_BUTTON or 0x0080)
local aI=tonumber(m.controller.buttonPressed)or 0
if(aI&aX)==0 then return false end
local moves=OF.util.asks(OF,"gm_ko_moveset")and OF.gm_ko_moveset()or nil
if moves==nil or not moves.airJumpUsed or moves.helpless then return false end
local a=api()if a~=nil and a.hitstun()>0 then return false end
if(items.boostsLeft or 0)<=0 then return false end
items.boostsLeft=items.boostsLeft-1
m.vel.y=math.max(m.vel.y,items.HOVER_BOOST)m.controller.buttonPressed=aI&~aX
return true
end
function items.hover_fall(m)if m==nil or m.vel==nil or m.controller==nil or not items.hovering()then return false end
local aY=m.action or 0
if not OF.util.has_flag(aY,ACT_FLAG_AIR or 0x800)then return false end
if(m.knockbackTimer or 0)~=0 or aY==ACT_GROUND_POUND then return false end
if OF.util.has_flag(aY,ACT_FLAG_INTANGIBLE or 0x1000)then return false end
local a=api()if a~=nil and a.hitstun()>0 then return false end
local a3=(tonumber(m.controller.buttonDown)or 0)&((A_BUTTON or 0x8000)|(X_BUTTON or 0x0040)|(Y_BUTTON or 0x0080))if a3==0 then return false end
if m.vel.y>=-items.HOVER_FALL then return false end
m.vel.y=-items.HOVER_FALL
return true
end
function items.bolt_on_me(m)if not OF.util.asks(OF.cheats,"timed_size")then return false end
J=items.BY_KEY.l.frames
OF.cheats.timed_size(0.45,J,"mode")
OF.gamemodes.cue("hazard",nil,"smashbolt")return true
end
local function here(i)if i==0 then return true end
local bf,me=gNetworkPlayers[i],gNetworkPlayers[0]if bf==nil or me==nil or not bf.connected then return false end
return OF.groups.beside(i)end
function items.draw_powers()for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]if items.power_of(i)=="s"and m~=nil and here(i)then
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_SPARKLES or(1<<3))end
end
end
function items.hammer_held()return G.kind=="r"and G.left>0
end
function items.hammer_release(m)if not items.hammer_held()or m==nil then return false end
local bj=OF.powerups
if not OF.util.asks(bj,"throw_ball")then return false end
local ok=bj.throw_ball(m,items.HAMMER_BALL)==true
if ok and OF.util.asks(OF.gamemodes,"round_sound_from")and m.marioObj~=nil then
OF.gamemodes.round_sound_from(m.marioObj,SOUND_ACTION_THROW or SOUND_ACTION_HIT)end
return ok
end
local ai={}
function items.hammers_on_targets()
local list=OF.util.asks(OF.kohit,"actors")and OF.kohit.actors()or nil
local bh=OF.powerups
if list==nil or bh==nil or bh.BALLS==nil then return 0 end
local bhv=_G[bh.BALL_BEHAVIOUR or""]if type(bhv)~="number"then return 0 end
local mine=aw()
local a=api()
local mode=a~=nil and a.mode or nil
if mine==nil or mode==nil or type(mode.ko_hit_actor)~="function"then return 0 end
local n=0
local O=OF.util.optional("obj_get_first_with_behavior_id",nil,bhv)
local aV=0
while O~=nil and aV<64 do
aV=aV+1
local kind=bh.BALLS[O.oBehParams2ndByte or 0]
local key=tostring(O.oSyncID or 0)..":"..tostring(O.oBehParams or 0)if kind~=nil and kind.arc and O.activeFlags~=0 and(O.oBehParams or 0)-1==mine
and not ai[key]then
for _,t in ipairs(list)do
local dx,dz=(O.oPosX or 0)-t.x,(O.oPosZ or 0)-t.z
local r=(t.radius or 37)+60
local y=O.oPosY or 0
if dx*dx+dz*dz<=r*r and y>=t.y-40 and y<=t.y+(t.tall or 160)+40 then
ai[key]=true
local from={pos={x=O.oPosX,y=y,z=O.oPosZ},faceAngle={y=tonumber(O.oMoveAngleYaw)or 0},flags=0}
local at={x=O.oPosX,y=y,z=O.oPosZ}
local bg,a4=pcall(mode.ko_hit_actor,t.id,a.MOVES.hammer.d,"hammer",from,at)if bg and a4 then
n=n+1
if OF.util.asks(OF.kohit,"feel")then OF.kohit.feel(nil,at,a.MOVES.hammer.d,false)end
end
break
end
end
end
O=OF.util.optional("obj_get_next_with_same_behavior_id",nil,O)end
return n
end
function items.hammer_on_me(m,aG,kind,aJ)
local a=api()if a==nil or kind==nil or not kind.arc or aG==nil then return nil end
if OF.gamemodes.current()~=a.mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
return nil
end
local from=OF.util.optional("network_local_index_from_global",nil,aJ)if type(from)~="number"or OF.gamemodes.role(from)~=a.ROLE_FIGHT then return nil end
if not a.fighting()then return false end
local yaw=tonumber(aG.oMoveAngleYaw)or 0
return a.take_hit({pos={x=aG.oPosX or 0,y=aG.oPosY or 0,z=aG.oPosZ or 0},faceAngle={y=yaw},flags=0},"hammer",nil,aJ)~=nil
end
OF.powerups=OF.powerups or{}
OF.powerups.BALL_DOORS=OF.powerups.BALL_DOORS or{}table.insert(OF.powerups.BALL_DOORS,items.hammer_on_me)
local part={}
OF.gm_ko_parts=OF.gm_ko_parts or{}table.insert(OF.gm_ko_parts,part)
local function ax()
local a=api()if a==nil or a.MOVES==nil then return end
a.MOVES.pow={d=10,bkb=60,kbg=50,angle=90}a.MOVES.pow_air={d=6,bkb=0,kbg=0,angle=90}end
function part.host_update()ax()items.host_step()return nil
end
function part.scenery()ax()am=am+1
for i,p in pairs(ad)do
p.left=p.left-1
if p.left<=0 then ad[i]=nil end
end
items.draw_powers()items.draw()items.watch_bombs()
local m=gMarioStates[0]items.read_uses(m)if J>0 then
J=J-1
if J<=0 then ag()end
end
return nil
end
function part.before_moveset(m)
local a=api()if a==nil or not a.fighting()then return nil end
items.hover_boost(m)if aC("i")=="n"then return nil end
items.grab_with_a(m)return nil
end
function part.update(m)
local a=api()if a==nil or not a.fighting()then return nil end
if G.kind~=nil then
G.left=G.left-1
if m~=nil and G.left%4==0 then
m.particleFlags=(m.particleFlags or 0)|items.SPARKLES
end
if G.left<=0 then ae(m)end
end
items.hover_fall(m)items.hammers_on_targets()return nil
end
function part.taken_scale()if J>0 then return items.LIGHTNING_DAMAGE end
return nil
end
function part.may_attack(a5,aP)if aP~=nil and items.power_of(aP.playerIndex)=="s"then return false end
return nil
end
function part.blocks(kind)if items.power_of(0)~="s"then return nil end
if type(kind)=="string"and string.match(kind,"throw$")then return nil end
return true
end
function part.weight_scale()if J>0 then return 1.5 end
return nil
end
function part.blame(aQ)return items.blame_of(aQ)end
function part.under_line()if G.kind~=nil and G.left>0 then
if G.kind=="w"then
return OF.lang.fill("Wing Cap: hold A to float, @ lift(s) - @ s",tostring(items.boostsLeft or 0),tostring(math.ceil(G.left/30)))end
return OF.lang.fill("@ - @ s",OF.lang.t(items.BY_KEY[G.kind].name),tostring(math.ceil(G.left/30)))end
if J>0 then
return OF.lang.fill("Struck by lightning - @ s",tostring(math.ceil(J/30)))end
return nil
end
function part.stock_lost()
local m=gMarioStates[0]ae(m)ag()return nil
end
local function aR()ad={}ai={}items.boostsLeft=items.HOVER_BOOSTS
for serial in pairs(pictures)do aa(serial)end
pictures,taken,aj,N,ak,al={},{},{},{},{},{}T,U,R={},nil,{}host.list,host.serial,host.wait,host.age,host.seenGrab={},0,nil,{},{}am=0
end
function part.on_start()if OF.mappacks~=nil and type(OF.mappacks.prefetch_rows)=="function"then OF.mappacks.prefetch_rows(items.SOUNDS)end
aR()G.kind,G.left=nil,0
J=0
return nil
end
function part.cleanup()
local m=gMarioStates[0]ae(m)ag()for _,o in ipairs(items.bombs())do
OF.util.optional("obj_mark_for_deletion",nil,o)end
aR()if OF.util.is_host()and gGlobalSyncTable[items.LIST_KEY]~=nil
and gGlobalSyncTable[items.LIST_KEY]~=""then
OF.util.publish(items.LIST_KEY,"")end
return nil
end
hook_event(HOOK_ON_LEVEL_INIT,function()pictures={}end)
function items.state()
local n=0
for _ in pairs(pictures)do n=n+1 end
return{pictures=n,held=G.kind,left=G.left,shrunk=J,hostList=host.list,hostWait=host.wait,taken=taken,lastHolder=N}end
function items.ready()return items.host_step~=nil and items.draw~=nil and items.apply~=nil
end
