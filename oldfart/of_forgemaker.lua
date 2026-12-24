local am=OF.bind("get_network_area_timer",0)
OF=OF or{}
OF.forgemaker=OF.forgemaker or{}
OF.forgestate=OF.forgestate or{}
local fb=OF.forgemaker
local G=OF.forgestate
local floor=math.floor
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,a,b=pcall(fn,...)
if not ok then return nil end
return a,b
end
local function br()
return OF.util.optional("get_global_timer",0)or 0
end
G.io={
read=function(key)return gGlobalSyncTable[key]end,
publish=function(key,text)OF.util.publish(key,text)end,
ask=function(action,area,text)
if not OF.util.asks(OF.net,"host_does")then return false end
return OF.net.host_does(action,area,text)
end,
is_host=function()return OF.util.is_host()end,
now=br,
oo_current=function(c)return c==OF.spawner.onoff_count(0)end,
oo_stamp=function(e,c,t,live)return OF.forgeix.stamp_next(e,c,t,live)end,
}
local floor=math.floor
local function a3(v,bit)
return floor((tonumber(v)or 0)/bit)%2==1
end
local function ah(v,bit)
v=tonumber(v)or 0
if a3(v,bit)then return v end
return v+bit
end
G.PARTS=5
G.PER_PART=30
G.MAX=G.PARTS*G.PER_PART
G.LATTICE=32
G.SPENT,G.SHOWN=1,2
G.REGROW=30
G.HIT_SETTLE=10
G.ACTION,G.EVENT,G.RESET="fstate","fsevent","fsreset"
local bU="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local a4={}
for i=1,64 do a4[string.sub(bU,i,i)]=i-1 end
local function ct(n,width)
local out={}
for i=width,1,-1 do
local d=n%64
out[i]=string.sub(bU,d+1,d+1)
n=floor(n/64)
end
return table.concat(out)
end
local function bN(text)
local n=0
for i=1,#text do
local d=a4[string.sub(text,i,i)]
if d==nil then return nil end
n=n*64+d
end
return n
end
function G.token(x,y,z)
local function axis(v)
v=floor((tonumber(v)or 0)+0.5)
local q=floor((v+32768)/G.LATTICE)
if q<0 then q=0 elseif q>2047 then q=2047 end
return q
end
return ct((axis(x)*2048+axis(y))*2048+axis(z),6)
end
function G.valid_token(t)
return type(t)=="string"and#t==6 and bN(t)~=nil
end
function G.area_here()
local cK=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if cK==nil then return nil end
return tostring(floor(tonumber(cK.currLevelNum)or 0)).."a"..tostring(floor(tonumber(cK.currAreaIndex)or 0))
end
function G.valid_area(a)
return type(a)=="string"and string.match(a,"^%-?%d+a%d+$")~=nil and#a<=12
end
function G.part_key(area,n)return"ofFs"..area.."n"..n end
function G.event_key(area)return"ofFe"..area end
function G.count(flags)
return floor((tonumber(flags)or 0)/4)%16
end
function G.has(flags,bit)
return a3(flags,bit)
end
local R={area=nil,texts={},map={},ev=nil,evText=nil,serial=0}
G.view=R
local function ao(text)
local e={pswEnd=0,pswN=0,powN=0,powX=0,powY=0,powZ=0,resetN=0,ooN=0,ooAt=0,ooBase=0}
if type(text)=="string"then
local a={}
for v in string.gmatch(text,"[^,]+")do a[#a+1]=tonumber(v)or 0 end
e.pswEnd,e.pswN,e.powN=a[1]or 0,a[2]or 0,a[3]or 0
e.powX,e.powY,e.powZ,e.resetN=a[4]or 0,a[5]or 0,a[6]or 0,a[7]or 0
e.ooN,e.ooAt,e.ooBase=a[8]or 0,a[9]or 0,a[10]or 0
end
return e
end
function G.refresh()
local area=G.area_here()
local changed=false
if area~=R.area then
R.area,R.texts,R.map,R.evText=area,{},{},false
changed=true
end
if area==nil then return changed end
local aD=false
for n=1,G.PARTS do
local text=G.io.read(G.part_key(area,n))
if type(text)~="string"then text=""end
if R.texts[n]~=text then
R.texts[n]=text
aD=true
end
end
if aD then
local map={}
for n=1,G.PARTS do
local text=R.texts[n]
for i=1,#text-7,8 do
local cV=string.sub(text,i,i+5)
local flags=bN(string.sub(text,i+6,i+7))
if flags~=nil then map[cV]=flags end
end
end
R.map=map
changed=true
end
local ev=G.io.read(G.event_key(area))
if type(ev)~="string"then ev=""end
if ev~=R.evText then
R.evText=ev
R.ev=ao(ev)
changed=true
end
if changed then R.serial=R.serial+1 end
return changed
end
function G.flags(token)
return R.map[token]or 0
end
function G.event()
return R.ev or ao(nil)
end
function G.ask(token,op)
local area=G.area_here()
if area==nil or not G.valid_token(token)then return false end
return G.io.ask(G.ACTION,area,token..tostring(op))
end
function G.ask_event(kind,a,b,c)
local area=G.area_here()
if area==nil then return false end
local tail=kind
if a~=nil then tail=tail..","..floor(tonumber(a)or 0)end
if b~=nil then tail=tail..","..floor(tonumber(b)or 0)end
if c~=nil then tail=tail..","..floor(tonumber(c)or 0)end
return G.io.ask(G.EVENT,area,tail)
end
local aO={}
G.book=aO
local function bn(area)
local a=aO[area]
if a==nil then
a={map={},at={},regrow={},ev={pswEnd=0,pswN=0,powN=0,powX=0,powY=0,powZ=0,
resetN=0,ooN=0,ooAt=0,ooBase=0},n=0}
local old=ao(G.io.read(G.event_key(area)))
a.ev=old
for n=1,G.PARTS do
local text=G.io.read(G.part_key(area,n))
if type(text)=="string"then
for i=1,#text-7,8 do
local f=bN(string.sub(text,i+6,i+7))
if f~=nil then a.map[string.sub(text,i,i+5)]=f end
end
end
end
aO[area]=a
end
return a
end
local function X(area)
local a=aO[area]
if a==nil then return end
local bs={}
for t in pairs(a.map)do bs[#bs+1]=t end
table.sort(bs)
local n=0
for p=1,G.PARTS do
local out={}
for i=1,G.PER_PART do
local t=bs[(p-1)*G.PER_PART+i]
if t==nil then break end
out[#out+1]=t..ct(a.map[t]%4096,2)
n=n+1
end
local text=string.sub(table.concat(out),1,240)
G.io.publish(G.part_key(area,p),text~=""and text or nil)
end
a.n=n
end
local function az(area)
local a=aO[area]
if a==nil then return end
local e=a.ev
G.io.publish(G.event_key(area),string.format("%d,%d,%d,%d,%d,%d,%d,%d,%d,%d",e.pswEnd,e.pswN,e.powN,
e.powX,e.powY,e.powZ,e.resetN,e.ooN or 0,e.ooAt or 0,e.ooBase or 0))
end
function G.host_apply(area,text)
if not G.io.is_host()then return false,"Only the host."end
if not G.valid_area(area)or type(text)~="string"then return false,"No such piece."end
local aH,op=string.sub(text,1,6),string.sub(text,7,7)
local arg=tonumber(string.sub(text,8))or 0
if not G.valid_token(aH)then return false,"No such piece."end
local a=bn(area)
local was=a.map[aH]
if was==nil and op~="O"then
local n=0
for _ in pairs(a.map)do n=n+1 end
if n>=G.MAX then return false,"This area remembers enough already - reset its Maker blocks."end
end
local f=was or 0
local now=G.io.now()
if op=="S"then
f=ah(f,G.SPENT)
elseif op=="G"then
f=ah(f,G.SPENT)
a.regrow[aH]=now+G.REGROW*30
elseif op=="R"then
f=ah(f,G.SHOWN)
elseif op=="U"then
f=ah(ah(f,G.SHOWN),G.SPENT)
elseif op=="C"then
if a.at[aH]~=nil and now-a.at[aH]<G.HIT_SETTLE then return false,"settling"end
if G.has(f,G.SPENT)then return false,"spent"end
a.at[aH]=now
local c=G.count(f)+1
if c>15 then c=15 end
f=f-G.count(f)*4+c*4
if arg>0 and c>=arg then f=ah(f,G.SPENT)end
elseif op=="O"then
if was==nil then return true end
a.map[aH],a.at[aH],a.regrow[aH]=nil,nil,nil
X(area)
return true
else
return false,"No such change."
end
if f==was then return true end
a.map[aH]=f
X(area)
return true
end
function G.host_event(area,text)
if not G.io.is_host()then return false,"Only the host."end
if not G.valid_area(area)or type(text)~="string"then return false,"No such area."end
local parts={}
for v in string.gmatch(text,"[^,]+")do parts[#parts+1]=v end
local kind=parts[1]
local a=bn(area)
local e=a.ev
if kind=="psw"then
local t=floor(tonumber(parts[2])or 0)
e.pswEnd=t+fb.PSW_FRAMES
e.pswN=e.pswN+1
elseif kind=="pow"then
local px,py,pz=floor(tonumber(parts[2])or 0),floor(tonumber(parts[3])or 0),
floor(tonumber(parts[4])or 0)
local now=G.io.now()
if e.powAt~=nil and now>=e.powAt and now-e.powAt<20
and(px-e.powX)^2+(py-e.powY)^2+(pz-e.powZ)^2<250*250 then
return true
end
e.powAt=now
e.powN=e.powN+1
e.powX,e.powY,e.powZ=px,py,pz
elseif kind=="oo"then
local c,t=floor(tonumber(parts[2])or 0),floor(tonumber(parts[3])or 0)
local live=parts[4]=="1"
if c<=0 or not G.io.oo_current(c)then return false,"stale"end
if e.ooN==c then return true end
e.ooAt,e.ooBase=G.io.oo_stamp(e,c,t,live)
e.ooN=c
elseif kind=="reset"then
a.map,a.at,a.regrow={},{},{}
e.pswEnd=0
e.resetN=e.resetN+1
X(area)
else
return false,"No such event."
end
az(area)
return true
end
local function aA(area)
if gNetworkPlayers==nil then return true end
for i=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[i]
if np~=nil and np.connected then
local here=tostring(floor(tonumber(np.currLevelNum)or 0)).."a"
..tostring(floor(tonumber(np.currAreaIndex)or 0))
if here==area then return true end
end
end
return false
end
G.area_occupied=aA
function G.host_tick()
if not G.io.is_host()then return end
local now=G.io.now()
for area,a in pairs(aO)do
if not aA(area)and(next(a.map)~=nil or(a.ev.pswEnd or 0)~=0)then
a.map,a.at,a.regrow={},{},{}
a.ev.pswEnd=0
X(area)
az(area)
end
local bV=false
for cu,cW in pairs(a.regrow)do
if now>=cW then
a.regrow[cu]=nil
a.map[cu]=nil
bV=true
end
end
if bV then X(area)end
end
end
function G.reset_here()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that.","spawn_object"end
local area=G.area_here()
if area==nil or not OF.util.asks(OF.net,"host_does")then return false,"No host to ask yet - try again in a second."end
local ok=OF.net.host_does(G.RESET,area)
if ok then return true,"Maker blocks here are back as built"end
return false,"No host to ask yet - try again in a second."
end
function G.count_here()
local n=0
for _ in pairs(R.map)do n=n+1 end
return n
end
fb.CELL=200
fb.PSW_H=64
fb.PSW_PRESSED=24
fb.PSW_SECONDS=15
fb.PSW_FRAMES=fb.PSW_SECONDS*30
fb.PSW_WARN=60
fb.POW_REACH=3000
fb.POW_USES=3
fb.CRACK_HITS=3
fb.TEN=10
fb.BUMP_FRAMES=10
fb.ICON_REACH=3000
fb.HIT_COOL=15
fb.MODELS={
q="of_fb_q_geo",used="of_fb_used_geo",brick="of_fb_brick_geo",
crack0="of_fb_crack0_geo",crack1="of_fb_crack1_geo",crack2="of_fb_crack2_geo",
on="of_fb_on_geo",off="of_fb_off_geo",pow="of_fb_pow_geo",
psw="of_fb_psw_geo",pswp="of_fb_pswp_geo",shard="of_fb_shard_geo",
ghost="of_fb_ghost_geo",ring="of_fb_ring_geo",
red="of_fb_red_geo",redg="of_fb_redg_geo",blue="of_fb_blue_geo",blueg="of_fb_blueg_geo",
}
fb.COLS={block="of_fb_block_col",psw="of_fb_psw_col"}
fb.SOUNDS={
bump=false,brk="SOUND_GENERAL_BREAK_BOX",onoff="SOUND_GENERAL_MOVING_PLATFORM_SWITCH",
pow="SOUND_GENERAL_BREAK_BOX",press="SOUND_GENERAL_ACTIVATE_CAP_SWITCH",
appear="SOUND_GENERAL_ACTIVATE_CAP_SWITCH",
}
fb.CONTENTS={
{id=1,key="coin",name="a coin",coin=1},
{id=2,key="coin",name="ten coins",coin=fb.TEN},
{id=3,key="1upwalk",name="a 1-Up"},
{id=4,key="heart",name="a spinning heart",up=110},
{id=5,key="fbpsw",name="a P switch"},
{id=6,key="fbpow",name="a POW block"},
{id=7,key="fjspring",name="a spring",look=2},
{id=8,key="shell",name="a Koopa shell",game=true},
{id=9,key="goomba",name="a Goomba"},
{id=10,key="koopa",name="a Koopa"},
{id=11,key="bobomb",name="a Bob-omb"},
{id=12,key="spiny",name="a Spiny"},
{id=13,key="wingcap",name="a wing cap"},
{id=14,key="bluecoin",name="a blue coin"},
{id=15,key="1upwalk",name="a running 1-Up",same=3},
{id=16,key="smallbox",name="a throwing box",anim=1},
{id=17,key="chuckya",name="a Chuckya"},
{id=18,key="scuttlebug",name="a Scuttlebug",front=true},
{id=19,key="flyguy",name="a Fly Guy"},
{id=20,key="boo",name="a Boo"},
{id=21,key="bully",name="a Bully",front=true},
{id=22,key="amp",name="an Amp"},
}
fb.CONTENT_AT={}
for _,c in ipairs(fb.CONTENTS)do fb.CONTENT_AT[c.id]=c end
fb.REGROWS=100
local a5={}
function fb.model(key)
local id=a5[key]
if id~=nil then return id or nil end
local name=fb.MODELS[key]
local got=name~=nil and at_load("smlua_model_util_get_id",name)or nil
if type(got)~="number"or(E_MODEL_ERROR_MODEL~=nil and got==E_MODEL_ERROR_MODEL)then got=false end
a5[key]=got
return got or nil
end
local bo={}
function fb.col(key)
local c=bo[key]
if c~=nil then return c or nil end
c=at_load("smlua_collision_util_get",fb.COLS[key])or false
bo[key]=c
return c or nil
end
function fb.sound(key,x,y,z,volume)
local name=fb.SOUNDS[key]
if not name then return false end
if string.sub(name,1,6)~="sound/"then return OF.util.world_sound(name,x,y,z)end
local MP=OF.mappacks
if MP==nil or type(MP.play)~="function"then return false end
local m=gMarioStates[0]
if x==nil and m~=nil then x,y,z=m.pos.x,m.pos.y,m.pos.z end
return MP.play(name,{x=x or 0,y=y or 0,z=z or 0},volume or 1.0)
end
local aa={}
fb.recs=aa
fb.epoch,fb.frame=1,0
fb.BHV={}
local aE={}
local aP=0
local function ab()fb.epoch=fb.epoch+1 end
fb.wake_all=ab
local function ak()return GRAPH_RENDER_INVISIBLE or 0x10 end
local function P(o,on)
local aQ=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if aQ==nil then return end
local has=OF.util.has_flag(aQ.flags or 0,ak())
if on and not has then aQ.flags=(aQ.flags or 0)+ak()end
if not on and has then aQ.flags=aQ.flags-ak()end
end
fb.set_hidden=P
local function aF(o,cv,key)
if cv.modelKey==key then return end
local id=fb.model(key)
if id==nil then return end
if OF.util.asks(OF.slots,"set_model")then OF.slots.set_model(o,id)else obj_set_model_extended(o,id)end
cv.modelKey=key
end
local function aj()
return OF.forge~=nil and OF.forge.open==true
end
local function N(o)
local s=o.header~=nil and o.header.gfx~=nil and o.header.gfx.scale or nil
return s~=nil and(s.x or 1)or 1,s~=nil and(s.y or 1)or 1
end
local function bp(o)
return floor(tonumber(o.oBehParams2ndByte)or 0)%0x100
end
local function bt(o)
o.oTimer=o.oTimer or 0
o.oPosX=o.oPosX+o.oVelX
o.oPosY=o.oPosY+o.oVelY
o.oPosZ=o.oPosZ+o.oVelZ
o.oVelY=o.oVelY-3.2
o.oFaceAnglePitch=(o.oFaceAnglePitch+o.oAngleVelPitch)%0x10000
o.oFaceAngleYaw=(o.oFaceAngleYaw+o.oAngleVelYaw)%0x10000
local t=o.oTimer
if t>24 then
local k=math.max(0.05,1-(t-24)/8)
OF.util.optional("obj_scale",nil,o,k*(o.oHomeY~=0 and o.oHomeY or 1))
end
if t>32 then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function ae(o)
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oIntangibleTimer=-1
o.oInteractType=0
end
fb.SHARD_BHV=at_load("hook_behavior",nil,OBJ_LIST_UNIMPORTANT or 8,false,ae,bt,"of fb shard")
function fb.shards(x,y,z,scale,cp,bO)
local id=fb.model(bO or"shard")
if id==nil or fb.SHARD_BHV==nil then return 0 end
local n=0
for i=0,5 do
local a=i*0x10000/6+0x1000
local o=OF.slots.spawn_non_sync(fb.SHARD_BHV,id,x+sins(a)*50*scale,y+(60+(i%2)*70)*scale,
z+coss(a)*50*scale,nil)
if o~=nil then
o.oVelX,o.oVelZ=sins(a)*(9+i%3*2),coss(a)*(9+i%3*2)
o.oVelY=28+(i%3)*6
o.oAngleVelPitch,o.oAngleVelYaw=0x900+i*0x180,0x700-i*0x200
o.oHomeY=scale*(cp and 1.1 or 1.0)
OF.util.optional("obj_scale",nil,o,o.oHomeY)
n=n+1
end
end
return n
end
local function a0(o)
local t=o.oTimer
o.oPosY=o.oHomeY+220*math.sin(math.min(1,t/14)*math.pi*0.5)-math.max(0,t-14)*6
o.oAnimState=floor(t/2)%8
if t>22 then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function a1(o)
ae(o)
o.oHomeY=o.oPosY
end
fb.COINRISE_BHV=at_load("hook_behavior",nil,OBJ_LIST_UNIMPORTANT or 8,false,a1,a0,"of fb coinrise")
function fb.coin_pop(x,y,z)
if fb.COINRISE_BHV==nil or E_MODEL_YELLOW_COIN==nil then return nil end
return OF.slots.spawn_non_sync(fb.COINRISE_BHV,E_MODEL_YELLOW_COIN,x,y,z,nil)
end
function fb.pow_home(o,aT)
if aT.hx~=nil then o.oPosX,o.oPosY,o.oPosZ=aT.hx,aT.hy,aT.hz end
o.oForwardVel,o.oVelX,o.oVelY,o.oVelZ=0,0,0,0
aT.away,aT.flying,aT.mine,aT.dropped=false,false,false,false
end
local function aK(o)return fb.pow_holder(o)end
function fb.pow_frame(o,O,flags,key)
O.sleepAt=nil
local cq=G.has(flags,G.SPENT)
local bE=OF.forge~=nil and OF.forge.held==o
local c2,sy=N(o)
o.hitboxRadius,o.hitboxHeight=fb.POW_HIT_R*c2,fb.POW_HIT_H*sy
o.oInteractType=INTERACT_GRABBABLE or 0x2
o.oInteractionSubtype=INT_SUBTYPE_KICKABLE or 0x100
if not O.away or bE then
O.away=false
O.hx,O.hy,O.hz=o.oPosX,o.oPosY,o.oPosZ
end
if cq then
o.oHeldState=0
o.oIntangibleTimer=-1
if O.away then fb.pow_home(o,O)end
return
end
local a6=floor(tonumber(o.oHeldState)or 0)
if a6==(HELD_HELD or 1)and aK(o)==nil then
o.oHeldState,a6=0,0
if O.holder~=nil and O.holder~=gMarioStates[0]and O.carried then
fb.pow_remote_throw(o,O,O.holder)
elseif O.away then
fb.pow_home(o,O)
end
O.holder=nil
end
if a6==(HELD_HELD or 1)then
O.holder=aK(o)
O.carried,O.away=true,true
OF.util.optional("cur_obj_disable_rendering",nil)
OF.util.optional("cur_obj_become_intangible",nil)
return
elseif a6==(HELD_THROWN or 2)then
OF.util.optional("cur_obj_get_thrown_or_placed",nil,40,20,1)
O.flying,O.mine,O.dropped,O.away=true,true,false,true
elseif a6==(HELD_DROPPED or 3)then
OF.util.optional("cur_obj_get_dropped",nil)
O.flying,O.mine,O.dropped,O.away=true,true,true,true
end
if O.carried then
O.carried=false
OF.util.optional("cur_obj_enable_rendering",nil)
OF.util.optional("cur_obj_become_tangible",nil)
end
o.oIntangibleTimer=0
if O.flying and not bE then
o.oGravity,o.oFriction,o.oBuoyancy=-2.5,0.99,1.4
OF.util.optional("cur_obj_update_floor_and_walls",nil)
OF.util.optional("cur_obj_move_standard",nil,78)
local f=floor(tonumber(o.oMoveFlags)or 0)
local bF=OF.util.has_flag(f,OBJ_MOVE_LANDED or 0x2)or OF.util.has_flag(f,OBJ_MOVE_ON_GROUND or 0x1)
local wall=OF.util.has_flag(f,OBJ_MOVE_HIT_WALL or 0x200)
if O.mine and not O.dropped and(bF or wall)then
O.flying=false
fb.hit(o,O,"throw")
return
elseif bF then
O.flying,O.mine=false,false
o.oForwardVel,o.oVelY=0,0
elseif o.oPosY<-10000 then
fb.pow_home(o,O)
end
end
local m=gMarioStates[0]
if m~=nil and(m.action==ACT_GROUND_POUND or m.action==ACT_GROUND_POUND_LAND)and m.heldObj==nil then
local top=o.oPosY+fb.CELL*sy
local r=o.hitboxRadius+50
if(m.pos.x-o.oPosX)^2+(m.pos.z-o.oPosZ)^2<r*r and m.pos.y>o.oPosY+20
and m.pos.y<top+160 then
fb.hit(o,O,"pound")
return
end
end
fb.read_hits(o,O,flags)
end
local function bG(o)
local t=o.oTimer
OF.util.optional("obj_scale_xyz",nil,o,1+t*2.2,1,1+t*2.2)
o.oOpacity=math.max(0,255-t*12)
if t>20 then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
fb.RING_BHV=at_load("hook_behavior",nil,OBJ_LIST_UNIMPORTANT or 8,false,ae,bG,"of fb ring")
local function bH(o)
local a7=aa[floor(tonumber(o.oBehParams)or-1)]
if a7==nil or a7.content~=o.oAction or not aj()or a7.iconOff or a7.key=="used"
or G.has(a7.seenFlags,G.SPENT)then
OF.util.optional("obj_mark_for_deletion",nil,o)
return
end
a7.iconSeen=fb.frame
local b=a7.o
if b==nil or b.activeFlags==0 then return end
local s=select(2,N(b))
o.oPosX,o.oPosZ=b.oPosX,b.oPosZ
o.oPosY=b.oPosY+(fb.CELL+40)*s+12*math.sin(fb.frame*0.1)
o.oFaceAngleYaw=(fb.frame*0x200)%0x10000
end
fb.ICON_BHV=at_load("hook_behavior",nil,OBJ_LIST_UNIMPORTANT or 8,false,ae,bH,"of fb icon")
local function aB(c)
if c==nil then return nil end
if c.coin~=nil then return E_MODEL_YELLOW_COIN end
local row=OF.spawner.find(c.key)
local model=row~=nil and row.model or nil
if type(model)~="number"then return nil end
if OF.util.asks(OF.forgelook,"safe_model")then model=OF.forgelook.safe_model(model)or model end
return model
end
fb.coinsDue=0
function fb.coins_to_me(n)
fb.coinsDue=math.min(40,fb.coinsDue+math.max(0,floor(tonumber(n)or 0)))
end
local function bh()
if fb.coinsDue<=0 then return end
local m=gMarioStates[0]
if m==nil or id_bhvYellowCoin==nil or E_MODEL_YELLOW_COIN==nil then fb.coinsDue=0 return end
fb.coinsDue=fb.coinsDue-1
OF.slots.spawn_non_sync(id_bhvYellowCoin,E_MODEL_YELLOW_COIN,m.pos.x,m.pos.y+60,m.pos.z,nil)
end
fb.GAME_MARK=0x4F470000
function fb.spawn_content(c,x,y,z,yaw)
local S=OF.spawner
if c==nil or S==nil then return nil end
S.releasing=true
if c.game then S.releaseParams=fb.GAME_MARK end
local ok,made
if c.look~=nil and OF.util.asks(S,"spawn_look")then
ok,made=true,S.spawn_look(c.key,c.look,x,y,z,yaw)
else
ok,made=pcall(S.spawn_at,c.key,x,y,z,yaw)
end
S.releasing,S.releaseParams=false,nil
return ok and made or nil
end
function fb.out_spot(c,o,s)
local x,z=o.oPosX,o.oPosZ
if c==nil or not c.front then return x,z end
local m=gMarioStates[0]
local yaw=o.oFaceAngleYaw or 0
if m~=nil then
local dx,dz=m.pos.x-x,m.pos.z-z
if dx*dx+dz*dz>40*40 then yaw=atan2s(dz,dx)else yaw=m.faceAngle.y end
end
local r=fb.CELL*0.5*(s or 1)+70
return x+sins(yaw)*r,z+coss(yaw)*r
end
function fb.release(bI,o)
local c=fb.CONTENT_AT[bI.content or 0]
if c==nil then return false end
local s=select(2,N(o))
local top=o.oPosY+fb.CELL*s
if c.coin~=nil then
fb.coins_to_me(fb.release_coins(bI.kind,c,bI.count))
return true
end
local x,z=fb.out_spot(c,o,s)
local W=OF.forgewithin
if(bI.count or 1)>1 and OF.util.asks(W,"release")then
return W.release(c.id,bI.count,0,x,top+4+(c.up or 0),z,o.oFaceAngleYaw,true)>0
end
return fb.spawn_content(c,x,top+4+(c.up or 0),z,o.oFaceAngleYaw)~=nil
end
fb.io=fb.io or{}
fb.io.onoff_on=function()return OF.forgeix.onoff(0)end
fb.io.call=function(name,...)return OF.util.optional(name,nil,...)end
fb.LOOK={}
local ap=fb.LOOK
ap.q=function(c9,flags)
local cr=G.has(flags,G.SPENT)
return cr and"used"or"q",true
end
ap.brick=function(cX,flags,p)
if G.has(flags,G.SHOWN)then return"used",true end
if G.has(flags,G.SPENT)then return nil,false end
if p and cX.content==0 then return nil,false end
return"brick",true
end
ap.crack=function(da,flags)
if G.has(flags,G.SPENT)then return nil,false end
local c=math.min(2,G.count(flags))
return"crack"..c,true
end
ap.onoff=function(db)
return fb.io.onoff_on()and"on"or"off",true
end
ap.pow=function(dc,flags)
if G.has(flags,G.SPENT)then return nil,false end
return"pow",false
end
ap.psw=function(dd,flags)
if G.has(flags,G.SPENT)then return"pswp",false end
return"psw",true
end
ap.kaizo=function(de,flags)
if G.has(flags,G.SHOWN)then return"used",true end
return nil,false
end
function fb.look_state(kind,cY,flags,p,open)
local b9=ap[kind]
if b9==nil then return nil,false end
local key,solid=b9(cY,flags,p)
if open and key==nil then key,solid="ghost",false end
if open and kind=="kaizo"and not G.has(flags,G.SHOWN)then key="ghost"end
return key,solid
end
fb.STRONG={pound=true,blast=true,shell=true,pow=true,crush=true}
local ca={pow=true,below=true,punch=true,blast=true,shell=true,pound=true,crush=true}
function fb.hit_plan(kind,aC,flags,content,count,b4,p)
if aC=="fire"then return nil end
content,count=content or 0,count or 1
local c=fb.CONTENT_AT[content]
local aL,bW=G.has(flags,G.SPENT),G.has(flags,G.SHOWN)
if kind=="q"then
if not ca[aC]then return nil end
local plan={bump="loud",riders=aC=="below"}
if aL then return plan end
plan.predicted=true
local coins=c~=nil and c.coin~=nil and math.min(15,c.coin*count)or 0
if coins>1 then
plan.release,plan.risecoin,plan.ask=true,true,"C"..coins
else
plan.release=c~=nil
plan.risecoin=c~=nil and c.coin~=nil
plan.ask="U"
end
return plan
elseif kind=="brick"then
if aL then return nil end
if bW then return{bump="soft"}end
if p and content==0 then return nil end
local plan={predicted=true,riders=aC=="below"}
if content>0 then
plan.bump,plan.release,plan.ask="loud",true,"R"
if c~=nil and c.coin~=nil then
plan.risecoin=true
local coins=math.min(15,c.coin*count)
if coins>1 and G.count(flags)+1<coins then plan.ask="C"..coins end
end
return plan
end
plan.smash,plan.ask="brick",b4 and"G"or"S"
return plan
elseif kind=="crack"then
if aL then return nil end
if fb.STRONG[aC]or G.count(flags)+1>=fb.CRACK_HITS then
return{predicted=true,smash="stone",ask="S"}
end
return{predicted=true,bump="soft",ask="C"..fb.CRACK_HITS}
elseif kind=="onoff"then
if aC=="pow"then return nil end
return{bump="loud",riders=aC=="below",onoff=true}
elseif kind=="pow"then
if aC=="pow"or aL then return nil end
return{predicted=true,pow=true,ask="S"}
elseif kind=="psw"then
if aC~="pound"and aC~="stomp"and aC~="crush"then return nil end
if aL then return nil end
return{predicted=true,press=true,ask="S",event="psw"}
elseif kind=="kaizo"then
if aC~="below"or bW then return nil end
return{predicted=true,appear=true,release=content>0,
risecoin=c~=nil and c.coin~=nil,ask="U"}
end
return nil
end
function fb.release_coins(kind,c,count)
if c==nil or c.coin==nil then return 0 end
if kind=="q"or kind=="brick"then return 1 end
return math.min(20,c.coin*(count or 1))
end
function fb.attack_how(aG,kind,my,oy,s)
if aG==(ATTACK_FROM_BELOW or 6)then return"below"end
if my==nil then return nil end
if aG==(ATTACK_GROUND_POUND_OR_TWIRL or 4)then
if my>=oy+fb.CELL*s-60 then return"pound"end
elseif aG==(ATTACK_PUNCH or 1)or aG==(ATTACK_KICK_OR_TRIP or 2)or aG==(ATTACK_FAST_ATTACK or 5)then
if kind=="pow"or my<oy+fb.CELL*s-40 then return"punch"end
end
return nil
end
function fb.kaizo_meets(mx,mz,bP,cL,ox,cZ,oz,c3)
local half=fb.CELL*0.5*c3
return math.abs(mx-ox)<half+20 and math.abs(mz-oz)<half+20
and bP<=cZ+8 and cL>=cZ-4
end
function fb.bump_offset(cM)
return 30*math.sin(math.pi*(fb.BUMP_FRAMES-cM)/fb.BUMP_FRAMES)
end
function fb.appear_offset(cb)
local k=1-cb/12
return-40*(1-k)
end
function fb.p_left_at(e,now)
if e==nil or(e.pswEnd or 0)<=0 then return 0 end
local left=e.pswEnd-(now or 0)
if left>fb.PSW_FRAMES+30 then return 0 end
return math.max(0,left)
end
function fb.p_hud(left,w)
local warn=left<=fb.PSW_WARN and math.floor(left/4)%2==0
local r,g,b=110,160,255
if warn then r,g,b=255,230,120 end
return{text=string.format("%.1f",left/30),x=w/2,y=78,scale=1.1,r=r,g=g,b=b,
rects={{w/2-70,102,140,6,18,26,60,200},
{w/2-70,102,140*math.min(1,left/fb.PSW_FRAMES),6,r,g,b,255}}}
end
fb.POW_SCALE=0.4
fb.POW_HIT_R,fb.POW_HIT_H=150,250
function fb.pow_holder(o)
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
if m~=nil and m.heldObj~=nil and m.heldObj==o then return m end
end
return nil
end
local bu={"ACT_THROWING","ACT_AIR_THROW","ACT_HEAVY_THROW","ACT_AIR_THROW_LAND"}
function fb.pow_remote_throw(o,bJ,m)
local p=m.marioBodyState~=nil and m.marioBodyState.heldObjLastPosition or nil
if p~=nil and(p.x~=0 or p.y~=0 or p.z~=0)then
o.oPosX,o.oPosY,o.oPosZ=p.x,p.y,p.z
else
o.oPosX,o.oPosY,o.oPosZ=m.pos.x,m.pos.y+60,m.pos.z
end
o.oMoveAngleYaw=m.faceAngle.y
o.oFaceAngleYaw=m.faceAngle.y
local a8=false
for _,name in ipairs(bu)do
if _G[name]~=nil and m.action==_G[name]then a8=true end
end
o.oForwardVel,o.oVelY=0,0
if a8 then
fb.io.call("cur_obj_get_thrown_or_placed",40,20,1)
else
fb.io.call("cur_obj_get_dropped")
end
bJ.flying,bJ.mine,bJ.dropped,bJ.away=true,false,not a8,true
fb.io.call("cur_obj_enable_rendering")
fb.io.call("cur_obj_become_tangible")
bJ.carried=false
end
local function ax(bK)
if bK.soc~=nil and OF.util.alive(bK.soc)then at_load("remove_static_object_collision",bK.soc)end
bK.soc,bK.socSolid=nil,nil
end
local function aJ(o,T,solid)
local x,y,z,yaw=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw
local sx,c_=N(o)
if T.soc~=nil and(not OF.util.alive(T.soc)or T.sx~=x or T.sy~=y or T.sz~=z
or T.syaw~=yaw or T.sscale~=sx or T.sscaleY~=c_)then
ax(T)
end
if T.soc==nil and solid then
local col=fb.col(T.colKey or(T.kind=="psw"and"psw"or"block"))
if col==nil then return end
o.collisionData=col
T.soc=OF.spawner.soc_build(at_load,"load_static_object_collision")
T.socSolid=true
T.sx,T.sy,T.sz,T.syaw,T.sscale,T.sscaleY=x,y,z,yaw,sx,c_
end
if T.soc~=nil and T.socSolid~=solid then
at_load("toggle_static_object_collision",T.soc,solid)
T.socSolid=solid
end
end
local function ay(o,aq)
local x,y,z=o.oPosX,o.oPosY,o.oPosZ
if aq.tracked then x,y,z=o.oHomeX,o.oHomeY,o.oHomeZ end
if aq.away then x,y,z=aq.hx,aq.hy,aq.hz end
if aq.tx~=x or aq.ty~=y or aq.tz~=z then
aq.tx,aq.ty,aq.tz=x,y,z
aq.token=G.token(x,y,z)
end
return aq.token
end
local function b5(o,kind)
aP=aP+1
local bX={kind=kind,id=OF.spawner.ident(o),slot=aP%8,content=0,seenFlags=nil,bump=0}
local byte=bp(o)
if kind=="q"or kind=="kaizo"or kind=="brick"then
if kind=="brick"then bX.regrows=byte==fb.REGROWS end
fb.contents_now(o,bX)
end
local cc=fb.KINDS[kind]
if cc~=nil and cc.setup~=nil then cc.setup(bX,byte,o)end
return bX
end
function fb.contents_now(o,bL)
local byte=bp(o)
local W=OF.forgewithin
if OF.util.asks(W,"block_content")then
bL.content,bL.count=W.block_content(o,byte)
else
bL.content,bL.count=fb.CONTENT_AT[byte]~=nil and byte or 0,1
end
bL.contentStamp=OF.util.asks(OF.forgeprops,"stamp")and OF.forgeprops.stamp(o)or 0
end
local function bi(o,U,first)
local token=ay(o,U)
local flags=G.flags(token)
local cw=fb.p_active()
local key,solid=fb.look_state(U.kind,U,flags,cw,false)
local was=U.seenFlags
U.seenFlags=flags
if was~=nil and was~=flags and not first then
local aU=U.predicted~=nil and fb.frame-U.predicted<90
local bQ=G.has(flags,G.SPENT)and not G.has(was,G.SPENT)
local s=select(2,N(o))
local cd=fb.KINDS[U.kind]
if not aU and cd~=nil then
if cd.changed~=nil then cd.changed(o,U,was,flags,s)end
elseif not aU then
local FJ=OF.forgebounce
if U.kind=="brick"and G.has(was,G.SPENT)and not G.has(flags,G.SPENT)then
U.grow=FJ~=nil and FJ.COMEBACK_FRAMES or 12
if FJ~=nil and type(FJ.comeback_sound)=="function"then
FJ.comeback_sound(o.oPosX,o.oPosY+fb.CELL*s,o.oPosZ)
end
elseif(U.kind=="brick"or U.kind=="crack"or U.kind=="pow")and bQ and key==nil then
fb.shards(o.oPosX,o.oPosY,o.oPosZ,s,U.kind=="crack")
fb.sound("brk",o.oPosX,o.oPosY,o.oPosZ)
elseif U.kind=="kaizo"and G.has(flags,G.SHOWN)and not G.has(was,G.SHOWN)then
U.appear=12
fb.sound("appear",o.oPosX,o.oPosY,o.oPosZ)
else
U.bump=fb.BUMP_FRAMES
fb.sound("bump",o.oPosX,o.oPosY,o.oPosZ,0.7)
end
local c=fb.CONTENT_AT[U.content or 0]
if c~=nil and c.coin~=nil then
fb.coin_pop(o.oPosX,o.oPosY+fb.CELL*s,o.oPosZ)
end
end
U.predicted=nil
end
if aj()then key,solid=fb.look_state(U.kind,U,flags,cw,true)end
U.key,U.solid=key,solid
return key,solid,flags
end
local function aI(o,kind)
local id=OF.spawner.ident(o)
if id==0 then return end
local J=aa[id]
if J==nil or J.kind~=kind then
J=b5(o,kind)
aa[id]=J
end
J.o=o
if J.growBase~=nil then
local g=o.header.gfx.scale
g.x,g.y,g.z=J.growBase[1],J.growBase[2],J.growBase[3]
J.growBase=nil
end
local av=OF.spawner.line_riding(o)==true
if av~=(J.tracked==true)then
J.tracked,J.sleepAt=av,nil
ax(J)
end
local c4,phase=o.oPosY,nil
if av then phase=OF.spawner.line_place(o)end
if not av and J.sleepAt==fb.epoch and J.bump<=0 and(J.appear or 0)<=0
and(fb.frame+J.slot)%8~=0 and(OF.forge==nil or OF.forge.held~=o)then
return
end
local first=J.seenFlags==nil
local cU=OF.forgeprops
if J.contentStamp~=nil and cU~=nil and cU.sent~=nil then
local bY=(cU.sent or 0)+(cU.heard or 0)
if J.contentEdits~=bY then
J.contentEdits=bY
if OF.util.asks(cU,"stamp")and cU.stamp(o)~=J.contentStamp then fb.contents_now(o,J)end
end
end
local key,solid,flags=bi(o,J,first)
if key~=nil then
aF(o,J,key)
P(o,false)
else
P(o,true)
end
if kind=="pow"then
ax(J)
fb.pow_frame(o,J,flags,key)
return
end
if av then
local bR=phase=="gone"
if bR then P(o,true)end
if solid and not bR then
local col=fb.col(J.kind=="psw"and"psw"or"block")
if col~=nil then
o.collisionData=col
OF.util.optional("obj_build_transform_from_pos_and_angle",nil,o,0x06,0x12)
OF.util.optional("load_object_collision_model",nil)
OF.forgeix.carry_riders(o,o.oPosY-c4)
end
end
if bR then solid=false end
else
aJ(o,J,solid)
end
o.oIntangibleTimer=(solid and kind~="kaizo"and kind~="psw")and 0 or-1
if J.bump>0 then
J.bump=J.bump-1
o.oGraphYOffset=fb.bump_offset(J.bump)
elseif(J.appear or 0)>0 then
J.appear=J.appear-1
o.oGraphYOffset=fb.appear_offset(J.appear)
else
o.oGraphYOffset=0
end
if aj()and(J.content or 0)>0 and key~=nil and key~="used"and fb.ICON_BHV~=nil
and(J.iconSeen==nil or fb.frame-J.iconSeen>3)and(J.iconTried==nil or fb.frame-J.iconTried>30)then
J.iconTried=fb.frame
local bZ=gLakituState~=nil and gLakituState.pos or nil
if bZ~=nil and(bZ.x-o.oPosX)^2+(bZ.y-o.oPosY)^2+(bZ.z-o.oPosZ)^2<fb.ICON_REACH^2 then
local c=fb.CONTENT_AT[J.content]
local model=aB(c)
if model~=nil then
local aR=OF.slots.spawn_non_sync(fb.ICON_BHV,model,o.oPosX,o.oPosY+240,o.oPosZ,nil)
if aR~=nil then
aR.oBehParams,aR.oAction=id,J.content
OF.util.optional("obj_scale",nil,aR,c.coin~=nil and 0.8 or(c.icon or 0.45))
if c.anim~=nil then aR.oAnimState=c.anim end
if OF.util.asks(OF.forge,"dress_like_pet")then OF.forge.dress_like_pet(aR,(OF.spawner.find(c.key)or{}).model)end
J.iconSeen=fb.frame
end
end
end
end
if kind=="brick"and fb.p_active()and not G.has(flags,G.SPENT)and not G.has(flags,G.SHOWN)
and J.content==0 and(J.pcoinSeen==nil or fb.frame-J.pcoinSeen>3)then
fb.spawn_pcoin(o,J)
end
fb.read_hits(o,J,flags)
local ce=fb.KINDS[kind]
local b_=ce~=nil and ce.frame~=nil and ce.frame(o,J,flags,key)==true
if(J.grow or 0)>0 then
local cf=OF.forgebounce
local total=cf~=nil and cf.COMEBACK_FRAMES or 12
local k=(cf~=nil and type(cf.comeback_k)=="function")and cf.comeback_k(total-J.grow)or 1
J.grow=J.grow-1
local g=o.header.gfx.scale
J.growBase={g.x,g.y,g.z}
g.x,g.y,g.z=g.x*k,g.y*k,g.z*k
b_=true
end
if J.bump<=0 and(J.appear or 0)<=0 and not fb.p_active()and not b_ then
J.sleepAt=fb.epoch
else
J.sleepAt=nil
end
end
local function ad(o)
if o==nil then return end
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oInteractType=INTERACT_BREAKABLE or 0x80000
o.hitboxRadius,o.hitboxHeight,o.hitboxDownOffset=118,264,12
o.oIntangibleTimer=0
o.oCollisionDistance=1000
o.oDrawingDistance=20000
o.oOpacity=255
end
local function bS(o)
ad(o)
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_HOLDABLE or 0x400)
o.oInteractType=INTERACT_GRABBABLE or 0x2
o.oInteractionSubtype=INT_SUBTYPE_KICKABLE or 0x100
o.oGravity,o.oFriction,o.oBuoyancy=-2.5,0.99,1.4
OF.util.optional("obj_scale",nil,o,fb.POW_SCALE)
end
local function bT(o)
ad(o)
o.oInteractType=0
o.oIntangibleTimer=-1
end
local function bw(o)
ad(o)
P(o,true)
end
fb.BLOCK_LIST=OBJ_LIST_LEVEL or 6
for _,kind in ipairs({"q","brick","crack","onoff","pow","psw","kaizo"})do
local bx=ad
if kind=="psw"then bx=bT elseif kind=="kaizo"then bx=bw
elseif kind=="pow"then bx=bS end
local bhv=at_load("hook_behavior",nil,fb.BLOCK_LIST,false,bx,
function(o)aI(o,kind)end,"of fb "..kind)
fb.BHV[kind]=bhv
if bhv~=nil then aE[bhv]=kind end
end
fb.KINDS={}
function fb.add_kind(kind,aV)
if type(kind)~="string"or type(aV)~="table"or type(aV.look)~="function"or ap[kind]~=nil then
return nil
end
for k,n in pairs(aV.models or{})do fb.MODELS[k]=n end
for k,n in pairs(aV.cols or{})do fb.COLS[k]=n end
for k,n in pairs(aV.sounds or{})do fb.SOUNDS[k]=n end
ap[kind]=aV.look
fb.KINDS[kind]=aV
local bhv=at_load("hook_behavior",nil,fb.BLOCK_LIST,false,aV.init or ad,
function(o)aI(o,kind)end,"of fb "..kind)
fb.BHV[kind]=bhv
if bhv~=nil then aE[bhv]=kind end
return bhv
end
fb.block_init=ad
function fb.kind_of(o)
if o==nil or type(obj_has_behavior_id)~="function"then return nil end
for bhv,kind in pairs(aE)do
if obj_has_behavior_id(o,bhv)~=0 then return kind end
end
return nil
end
function fb.owns(o)
return OF.forgeix.owns(o)
end
function fb.each_pow_target(fn)
OF.forgeix.each("pow",function(o,c0)fn(o,c0)end,nil,"fbpow")
end
local function bz(o)
local s=select(2,N(o))
local top=o.oPosY+fb.CELL*s
local cN=OF.forgeix
cN.near("hit",o.oPosX,top,o.oPosZ,120*s+20,function(x)
if x.oPosY>=top-60 then cN.hit(x,"below")end
end,{bodies=cN.ENEMY,dy=60})
end
function fb.hit(o,ag,cx)
if ag.lastHit~=nil and fb.frame-ag.lastHit<fb.HIT_COOL then return false end
ag.lastHit=fb.frame
local token=ay(o,ag)
local flags=G.flags(token)
local kind=ag.kind
local x,y,z=o.oPosX,o.oPosY,o.oPosZ
local s=select(2,N(o))
local function cO(cP)
ag.bump=fb.BUMP_FRAMES
ag.sleepAt=nil
fb.sound("bump",x,y,z,cP and 1.0 or 0.7)
end
local cy=fb.KINDS[kind]
if cy~=nil then return cy.hit(o,ag,cx,flags)==true end
local plan=fb.hit_plan(kind,cx,flags,ag.content,ag.count,ag.regrows,fb.p_active())
if plan==nil then return false end
if plan.predicted then ag.predicted=fb.frame end
if plan.bump~=nil then cO(plan.bump=="loud")end
if plan.riders then bz(o)end
if plan.smash~=nil then
P(o,true)
aJ(o,ag,false)
fb.shards(x,y,z,s,plan.smash=="stone")
fb.sound("brk",x,y,z)
end
if plan.pow then
fb.pow_now(x,y+fb.CELL*s*0.5,z)
P(o,true)
fb.shards(x,y,z,s,false)
end
if plan.press then
aF(o,ag,"pswp")
fb.sound("press",x,y,z)
end
if plan.appear then
ag.appear=12
ag.sleepAt=nil
fb.sound("appear",x,y,z)
aF(o,ag,"used")
P(o,false)
end
if plan.onoff then OF.spawner.press_onoff(0)end
if plan.release then fb.release(ag,o)end
if plan.risecoin then fb.coin_pop(x,y+fb.CELL*s,z)end
if plan.ask~=nil then G.ask(token,plan.ask)end
if plan.pow then fb.pow_home(o,ag)end
if plan.event=="psw"then G.ask_event("psw",OF.util.optional("get_network_area_timer",0)or 0)end
return true
end
function fb.bump_block(o,cz,cQ)
cz.bump=fb.BUMP_FRAMES
cz.sleepAt=nil
fb.sound("bump",o.oPosX,o.oPosY,o.oPosZ,cQ and 1.0 or 0.7)
end
function fb.break_block(o,cg,a9,ba,cs,op)
local s=select(2,N(o))
cg.predicted=fb.frame
P(o,true)
aJ(o,cg,false)
if a9~=false then fb.shards(o.oPosX,o.oPosY,o.oPosZ,s,cs,a9)end
if ba~=false then fb.sound(ba or"brk",o.oPosX,o.oPosY,o.oPosZ)end
G.ask(ay(o,cg),op or"S")
end
function fb.token_of(o,c1)return ay(o,c1)end
fb.scale_of=N
function fb.read_hits(o,cA,flags)
local st=floor(tonumber(o.oInteractStatus)or 0)
if st==0 then return end
o.oInteractStatus=0
if not OF.util.has_flag(st,INT_STATUS_WAS_ATTACKED or 0x4000)then return end
local m=gMarioStates[0]
local cB=fb.attack_how(st%0x100,cA.kind,m~=nil and m.pos.y or nil,o.oPosY,select(2,N(o)))
if cB~=nil then fb.hit(o,cA,cB)end
end
OF.add_interact("of_forgemaker.lua",function(m,o,ch)
if o==nil or m==nil then return nil end
local id=OF.spawner.ident(o)
local cC=aa[id]
if cC==nil then return nil end
if m.playerIndex~=0 then return false end
cC.sleepAt=nil
return nil
end,{group="FREE",lend="of_forgemaker.lua"})
local me={vy=0,air=false,poundLanded=false}
local function aM(o)
if o==nil then return nil end
local b0=aa[OF.spawner.ident(o)]
if b0~=nil and b0.o~=nil and b0.o.activeFlags~=0 then return b0 end
return nil
end
function fb.mario_frame(m)
if m==nil or m.playerIndex~=0 then return end
local b1=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
if b1 and(me.vy>0 or not me.air)and(m.vel.y or 0)<=0 and m.ceil~=nil and m.ceil.object~=nil
and(m.ceilHeight or 1e9)-(m.pos.y+160)<24 then
local ci=aM(m.ceil.object)
if ci~=nil then fb.hit(ci.o,ci,"below")end
end
if b1 and(m.vel.y or 0)>0 then fb.kaizo_check(m)end
if not b1 and me.air and m.floor~=nil and m.floor.object~=nil then
local bq=aM(m.floor.object)
if bq~=nil then
if bq.kind=="psw"then fb.hit(bq.o,bq,"stomp")end
if m.action==ACT_GROUND_POUND_LAND then fb.hit(bq.o,bq,"pound")end
end
end
me.vy,me.air=m.vel.y or 0,b1
end
function fb.kaizo_check(m)
local bb=m.pos.y+160-(m.vel.y or 0)
local cj=m.pos.y+160
for _,bd in pairs(aa)do
local o=bd.o
if bd.kind=="kaizo"and o~=nil and o.activeFlags~=0 and bd.key~="used"then
if fb.kaizo_meets(m.pos.x,m.pos.z,bb,cj,o.oPosX,o.oPosY,o.oPosZ,(N(o)))then
if fb.hit(o,bd,"below")then
m.pos.y=o.oPosY-161
m.vel.y=0
OF.util.optional("play_sound",nil,SOUND_ACTION_HIT_2 or SOUND_ACTION_BONK,
m.marioObj.header.gfx.cameraToObject)
end
end
elseif bd.kind=="pow"and o~=nil and o.activeFlags~=0 and not bd.away
and floor(tonumber(o.oHeldState)or 0)==0 then
if fb.kaizo_meets(m.pos.x,m.pos.z,bb,cj,o.oPosX,o.oPosY,o.oPosZ,(N(o)))then
if fb.hit(o,bd,"below")then
m.vel.y=0
OF.util.optional("play_sound",nil,SOUND_ACTION_HIT_2 or SOUND_ACTION_BONK,
m.marioObj.header.gfx.cameraToObject)
end
end
end
end
end
local function bj(x,y,z,r,fn)
for _,ck in pairs(aa)do
local o=ck.o
if o~=nil and o.activeFlags~=0 and ck.solid then
local c5,c6=N(o)
local c7=o.oPosY+fb.CELL*c6*0.5
local reach=r+fb.CELL*0.5*c5
if math.abs(o.oPosX-x)<reach and math.abs(o.oPosZ-z)<reach and math.abs(c7-y)<reach then
fn(o,ck)
end
end
end
end
fb.blocks_near=bj
local b6={"id_bhvThwomp","id_bhvThwomp2"}
local aw=2
local aW=setmetatable({},{__mode="k"})
local function bM(o)
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
if m~=nil and m.riddenObj==o then return i end
end
return nil
end
function fb.sources_frame()
local hb=OF.forgeix.hit_blocks
local al=OF.util.asks(OF.slots,"area_authority")and OF.slots.area_authority()==0
local c8=OF.forgeix
for _,name in ipairs(b6)do
local bhv=_G[name]
if bhv~=nil then
local o=obj_get_first_with_behavior_id(bhv)
local guard=0
while o~=nil and guard<16 do
guard=guard+1
local cD=floor(tonumber(o.oAction)or 0)
local was=aW[o]
aW[o]=cD
if o.activeFlags~=0 and was==aw and cD~=aw then
if al and next(aa)~=nil then hb(o.oPosX,o.oPosY-40,o.oPosZ,120,"crush")end
c8.emit("landing",{o=o,x=o.oPosX,y=o.oPosY,z=o.oPosZ,by="thwomp"})
end
o=obj_get_next_with_same_behavior_id(o)
end
end
end
if next(aa)==nil then return end
if id_bhvKoopaShell~=nil then
local o=obj_get_first_with_behavior_id(id_bhvKoopaShell)
local guard=0
while o~=nil and guard<32 do
guard=guard+1
local speed=math.abs(tonumber(o.oForwardVel)or 0)
local b2=bM(o)
if o.activeFlags~=0 and speed>8 and((b2==nil and al)or b2==0)then
hb(o.oPosX+sins(o.oMoveAngleYaw)*40,o.oPosY+40,o.oPosZ+coss(o.oMoveAngleYaw)*40,30,"shell")
end
o=obj_get_next_with_same_behavior_id(o)
end
end
if al and id_bhvExplosion~=nil then
local o=obj_get_first_with_behavior_id(id_bhvExplosion)
local guard=0
while o~=nil and guard<16 do
guard=guard+1
if o.activeFlags~=0 and(o.oTimer or 0)<3 then
hb(o.oPosX,o.oPosY,o.oPosZ,260,"blast")
end
o=obj_get_next_with_same_behavior_id(o)
end
end
if id_bhvBreakableBoxSmall~=nil then
local o=obj_get_first_with_behavior_id(id_bhvBreakableBoxSmall)
local guard=0
while o~=nil and guard<16 do
guard=guard+1
local cl=o.oHeldState==(HELD_THROWN or 2)or math.abs(tonumber(o.oForwardVel)or 0)>20
if o.activeFlags~=0 and cl and al then
hb(o.oPosX,o.oPosY+40,o.oPosZ,40,"shell")
end
o=obj_get_next_with_same_behavior_id(o)
end
end
end
function fb.pow_now(x,y,z)
G.ask_event("pow",x,y,z)
OF.forgeix.hit_blocks(x,y,z,fb.POW_REACH,"pow",function(b,cE)return cE.kind=="pow"or cE.kind=="onoff"end)
end
local ai={}
function fb.pow_seen(e)
if e~=nil and e.ev~=nil then e=e.ev end
local m=gMarioStates[0]
if m==nil then return end
local d2=(m.pos.x-e.powX)^2+(m.pos.z-e.powZ)^2
if d2<(fb.POW_REACH*2)^2 then
OF.util.optional("set_environmental_camera_shake",nil,SHAKE_ENV_EXPLOSION or 1)
end
fb.sound("pow",e.powX,e.powY,e.powZ)
if fb.RING_BHV~=nil and fb.model("ring")~=nil then
local cR=OF.util.optional("find_floor_height",e.powY,e.powX,e.powY+100,e.powZ)or e.powY
if cR<-10000 then cR=e.powY end
OF.slots.spawn_non_sync(fb.RING_BHV,fb.model("ring"),e.powX,cR+4,e.powZ,nil)
end
local cat=OF.forgecat
fb.powSeen,fb.powDefeats=(fb.powSeen or 0)+1,fb.powDefeats or 0
local cm=fb.POW_REACH*fb.POW_REACH
fb.each_pow_target(function(o,cn)
if(o.oPosX-e.powX)^2+(o.oPosZ-e.powZ)^2>=cm or math.abs(o.oPosY-e.powY)>=1500 then return end
local fy=OF.util.optional("find_floor_height",-11000,o.oPosX,o.oPosY+20,o.oPosZ)or-11000
if cn.body=="IT"then
if fy>-10000 and o.oPosY-fy>30 then ai[#ai+1]={o=o,vy=0,floor=fy}end
elseif(cn.body=="EN"or cn.body=="EO")and fy>-10000 and o.oPosY-fy<40 then
if OF.forgeix.hit(o,"pow")then fb.powDefeats=fb.powDefeats+1 end
end
end)
end
local function a2()
for i=#ai,1,-1 do
local f=ai[i]
local o=f.o
if o==nil or o.activeFlags==0 then
table.remove(ai,i)
else
f.vy=math.min(f.vy+3,50)
o.oPosY=o.oPosY-f.vy
if o.oPosY<=f.floor+10 then
o.oPosY=f.floor+10
table.remove(ai,i)
end
end
end
end
local psw={on=false,endAt=0,coins={},music=nil,ducked=false,lastTick=-1}
fb.psw=psw
function fb.p_left()
return fb.p_left_at(G.event(),am()or 0)
end
function fb.p_active()
return psw.on
end
local bA={bhv=nil}
local function bB(o)
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.oInteractType=INTERACT_COIN or 0x10
o.oDamageOrCoinValue=1
o.hitboxRadius,o.hitboxHeight,o.hitboxDownOffset=100,64,0
o.oIntangibleTimer=0
end
local function bC(o)
local aX=aa[floor(tonumber(o.oBehParams)or-1)]
if aX==nil or not psw.on or aX.o==nil or aX.o.activeFlags==0 then
OF.util.optional("obj_mark_for_deletion",nil,o)
return
end
local flags=G.flags(aX.token or"")
if G.has(flags,G.SPENT)then
OF.util.optional("obj_mark_for_deletion",nil,o)
return
end
aX.pcoinSeen=fb.frame
o.oAnimState=floor(fb.frame/2)%8
if OF.util.has_flag(floor(tonumber(o.oInteractStatus)or 0),INT_STATUS_INTERACTED or 0x8000)then
aX.predicted=fb.frame
if aX.token~=nil then G.ask(aX.token,"S")end
OF.util.optional("spawn_sparkle_particles",nil,2,50,140,0)
OF.util.optional("obj_mark_for_deletion",nil,o)
end
end
bA.bhv=at_load("hook_behavior",nil,OBJ_LIST_LEVEL or 6,false,bB,bC,"of fb pcoin")
function fb.spawn_pcoin(o,cF)
if bA.bhv==nil or E_MODEL_YELLOW_COIN==nil then return end
cF.pcoinSeen=fb.frame
local s=select(2,N(o))
local c=OF.slots.spawn_non_sync(bA.bhv,E_MODEL_YELLOW_COIN,o.oPosX,o.oPosY+fb.CELL*0.5*s-32,
o.oPosZ,nil)
if c~=nil then c.oBehParams=cF.id end
end
local function bk(o)
local entry=psw.coins[floor(tonumber(o.oBehParams)or-1)]
if entry==nil or not psw.on then
OF.util.optional("obj_mark_for_deletion",nil,o)
return
end
entry.seen=fb.frame
OF.util.optional("load_object_collision_model",nil)
end
local function bl(o)
ae(o)
o.collisionData=fb.col("block")
o.oCollisionDistance=600
end
fb.PBRICK_BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,bl,bk,"of fb pbrick")
local bD={IT=true}
local function aY(o,on)
P(o,on)
o.oIntangibleTimer=on and-1 or 0
end
local function b7()
psw.on=true
psw.coins={}
local n=0
OF.forgeix.each("pswitch",function(o)
if n>=240 then return true end
local cS=o.header.gfx.node
local visible=not OF.util.has_flag(cS.flags or 0,ak())
if visible and(tonumber(o.oIntangibleTimer)or 0)==0 then
n=n+1
psw.coins[n]={o=o,x=o.oPosX,y=o.oPosY,z=o.oPosZ,seen=nil}
aY(o,true)
end
end,bD,"fbpsw")
if not psw.ducked and type(seq_player_lower_volume)=="function"then
pcall(seq_player_lower_volume,SEQ_PLAYER_LEVEL or 0,20,20)
psw.ducked=true
end
ab()
end
local function bf()
psw.on=false
for _,entry in ipairs(psw.coins)do
local o=entry.o
if o~=nil and o.activeFlags~=0 and o.oPosX==entry.x and o.oPosY==entry.y and o.oPosZ==entry.z then
aY(o,false)
end
end
psw.coins={}
if psw.ducked and type(seq_player_unlower_volume)=="function"then
pcall(seq_player_unlower_volume,SEQ_PLAYER_LEVEL or 0,30)
end
psw.ducked=false
ab()
end
fb.p_stop=bf
function fb.on_pswitch(e)
if e.on and not psw.on then b7()end
if not e.on and psw.on then
bf()
OF.util.optional("play_sound",nil,SOUND_GENERAL2_SWITCH_TICK_SLOW or SOUND_GENERAL_SWITCH_DOOR_OPEN,
gMarioStates[0].marioObj.header.gfx.cameraToObject)
end
end
function fb.on_onoff(e)
if e.channel~=0 then return end
for _,b3 in pairs(aa)do
if b3.kind=="onoff"and b3.o~=nil and b3.o.activeFlags~=0 then b3.bump=6 end
end
local m=gMarioStates[0]
if m~=nil then fb.sound("onoff",m.pos.x,m.pos.y,m.pos.z,0.8)end
ab()
end
local function b8()
local left=fb.p_left()
if not psw.on then return end
ab()
for i,entry in ipairs(psw.coins)do
local o=entry.o
if o~=nil and o.activeFlags~=0 then
o.oIntangibleTimer=-1
if(entry.seen==nil or fb.frame-entry.seen>3)and fb.PBRICK_BHV~=nil and fb.model("brick")~=nil
and(entry.tried==nil or fb.frame-entry.tried>20)then
entry.tried=fb.frame
local b=OF.slots.spawn_non_sync(fb.PBRICK_BHV,fb.model("brick"),entry.x,entry.y-fb.CELL*0.5+32,
entry.z,nil)
if b~=nil then
b.oBehParams=i
entry.seen=fb.frame
end
end
end
end
local cT=floor(left/30)
local m=gMarioStates[0]
if m~=nil and m.marioObj~=nil and left>0 then
local tick=left>fb.PSW_WARN and(SOUND_GENERAL2_SWITCH_TICK_FAST or SOUND_GENERAL_SWITCH_TICK_FAST)
or(SOUND_GENERAL2_SWITCH_TICK_SLOW or SOUND_GENERAL2_SWITCH_TICK_FAST)
if tick~=nil then OF.util.optional("play_sound",nil,tick,m.marioObj.header.gfx.cameraToObject)end
end
psw.secs=cT
end
function fb.draw_hud()
if not psw.on then return end
if OF.util.menu_has_screen()then return end
if djui_hud_set_resolution~=nil then djui_hud_set_resolution(RESOLUTION_DJUI)end
local w=djui_hud_get_screen_width and djui_hud_get_screen_width()or 1280
local h=fb.p_hud(fb.p_left(),w)
OF.util.world_label(h.x,h.y,OF.lang.fill("P  @",h.text),h.scale,h.r,h.g,h.b,255)
for _,r in ipairs(h.rects)do
djui_hud_set_color(r[5],r[6],r[7],r[8])
djui_hud_render_rect(r[1],r[2],r[3],r[4])
end
end
local aZ=nil
local aN=0
local a_=0
function fb.frame_tick()
fb.frame=fb.frame+1
if G.refresh()then ab()end
local open=aj()
if open~=aZ then
aZ=open
ab()
end
b8()
bh()
a2()
if fb.frame>=a_ then
a_=fb.frame+2
fb.sources_frame()
end
if fb.frame>=aN then
aN=fb.frame+15
G.host_tick()
end
end
hook_event(HOOK_UPDATE,function()fb.frame_tick()end,{group="FREE",lend="of_forgemaker.lua"})
hook_event(HOOK_MARIO_UPDATE,function(m)fb.mario_frame(m)end,{group="FREE",lend="of_forgemaker.lua"})
hook_event(HOOK_ON_HUD_RENDER,function()fb.draw_hud()end,{group="FREE",lend="of_forgemaker.lua"})
do
local aS=0
hook_event(HOOK_UPDATE,function()
aS=aS+1
if aS%((OF.spawner or{}).SOC_SWEEP_EVERY or 6)~=0 then return end
if OF.util.asks(OF.spawner,"soc_sweep")then OF.spawner.soc_sweep(aa,nil)end
end,{group="FREE",lend="of_forgemaker.lua"})
end
hook_event(HOOK_ON_LEVEL_INIT,function()
for id,df in pairs(aa)do aa[id]=nil end
if psw.on then bf()end
ai={}
ab()
end,{group="FREE",lend="of_forgemaker.lua"})
hook_event(HOOK_ON_OBJECT_UNLOAD,function(o)
if o==nil then return end
local id=OF.spawner.ident(o)
local cG=id~=0 and aa[id]or nil
if cG~=nil and fb.kind_of(o)~=nil then
ax(cG)
aa[id]=nil
end
end,{group="FREE",lend="of_forgemaker.lua"})
local function variants_for(kind)
local out={}
local function add(name,value)out[#out+1]={name=name,value=value}end
if kind=="q"then
for _,c in ipairs(fb.CONTENTS)do
if c.name~=nil and c.same==nil and(c.coin~=nil or c.look~=nil or OF.spawner.find(c.key)~=nil or c.key=="fbpsw"or c.key=="fbpow")then
add(OF.lang.fill("holds @",c.name),c.id)
end
end
elseif kind=="brick"then
add("plain",0)
add("comes back after 30 s",fb.REGROWS)
add("hides a coin",1)
add("hides ten coins",2)
add("hides a 1-Up",3)
elseif kind=="kaizo"then
add("empty",0)
add("holds a coin",1)
add("holds a 1-Up",3)
end
return#out>0 and out or nil
end
local function bg(o)
if o==nil then return end
local co=G.token(o.oPosX,o.oPosY,o.oPosZ)
if OF.spawner.line_riding(o)then co=G.token(o.oHomeX,o.oHomeY,o.oHomeZ)end
if G.flags(co)~=0 then G.ask(co,"O")end
end
fb.ROWS={
{key="fbq",name="? Block",kind="q",model="q",tags="question prize container coin hit",
src="content",help="hit it from below - it gives what it holds, then stays used"},
{key="fbbrick",name="Brick Block",kind="brick",model="brick",tags="brick break smash container",
src="content",help="breaks to a hit from below, a punch, a pound or a blast; a coin under a P switch"},
{key="fbcrack",name="Cracked Block",kind="crack",model="crack0",tags="crack break wall blast",
help="three hits or one strong blow (a blast, a pound, a shell, a POW) and it is gone"},
{key="fbonoff",name="ON/OFF Block",kind="onoff",model="on",tags="switch onoff red blue toggle",
src="onoff",help="hit it to flip ON and OFF for the whole lobby: red blocks stand on ON, blue on OFF"},
{key="fbpow",name="POW Block",kind="pow",model="pow",tags="pow shake quake enemy",
src="pow",help="pick it up and throw it - where it lands, everything on the ground near it is knocked over and coins drop; a kick or a ground pound sets it off too"},
{key="fbpsw",name="P Switch",kind="psw",model="psw",tags="switch coin brick timer music",
src="pswitch",ix="-onoff",help="stomp it: bricks become coins and coins bricks for fifteen seconds"},
{key="fbkaizo",name="Hidden Block",kind="kaizo",model="used",tags="hidden invisible secret kaizo",
src="content",help="invisible until a head hits it from below; the Forge shows its outline"},
}
function fb.ghost_look(entry)
if entry==nil then return nil end
local parts={}
if entry.key=="fbq"or entry.key=="fbbrick"then
local S=OF.spawner
local v=S~=nil and type(S.chosen)=="function"and S.chosen(entry)or nil
local c=fb.CONTENT_AT[math.floor(tonumber(v~=nil and v.value or 0)or 0)]
local model=c~=nil and aB(c)or nil
if model~=nil then
parts[1]={model=model,y=240,scale=c.coin~=nil and 0.8 or(c.icon or 0.45),
fields=c.anim~=nil and{oAnimState=c.anim}or nil}
end
end
return{parts=parts}
end
function fb.add_rows()
local S=OF.spawner
if S==nil or not OF.util.asks(S,"add_row")then return 0 end
local n=0
for _,r in ipairs(fb.ROWS)do
local bhv=fb.BHV[r.kind]
local model=fb.model(r.model)
if bhv~=nil and model~=nil then
local row={key=r.key,name=r.name,bhv=bhv,model=model,square=true,snap=fb.CELL,
family="maker",tags=r.tags,body="BL",src=r.src,ix=r.ix,help=r.help,
variants=variants_for(r.kind),on_take_down=bg,ghost_look=fb.ghost_look}
if S.add_row(row)then n=n+1 end
end
end
fb.rowsAdded=n
return n
end
hook_event(HOOK_ON_MODS_LOADED,function()
if fb.rowsAdded==nil then fb.add_rows()end
local cat=OF.forgecat
if cat~=nil and type(cat.adopt)=="function"then
for _,r in ipairs(fb.ROWS)do
local row=OF.spawner.find(r.key)
if row~=nil and row.family~=nil then cat.adopt(row)end
end
end
local ix=OF.forgeix
if ix~=nil and type(ix.on)=="function"then
ix.on("pow",fb.pow_seen,"forgemaker")
ix.on("pswitch",fb.on_pswitch,"forgemaker")
ix.on("onoff",fb.on_onoff,"forgemaker")
end
if OF.util.asks(OF.net,"register_action")then
OF.net.register_action(G.ACTION,"round_move",function(cH,x,y)
return G.host_apply(tostring(x or""),tostring(y or""))
end)
OF.net.register_action(G.EVENT,"round_move",function(cI,x,y)
local text=tostring(y or"")
if string.sub(text,1,5)=="reset"then return false,"No such event."end
return G.host_event(tostring(x or""),text)
end)
OF.net.register_action(G.RESET,"spawn_object",function(cJ,x)
return G.host_event(tostring(x or""),"reset")
end)
end
end,{group="FREE",lend="of_forgemaker.lua"})
function fb.more_rows(panel,rows)
table.insert(rows,panel.with_right(panel.header_row(OF.lang.t("Maker blocks")),
OF.lang.fill("@ changed here",tostring(G.count_here()))))
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Reset Maker blocks here"),255,220,150,function()
OF.util.report(G.reset_here())
end),OF.lang.t("broken bricks, used ? blocks, found hidden blocks and the P switch back as built")))
end
function fb.ready()
return fb.BHV.q~=nil and type(G.refresh)=="function"
end
