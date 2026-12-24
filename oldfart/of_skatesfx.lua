OF=OF or{}
OF.skatesfx=OF.skatesfx or{}
local G=OF.skatesfx
G.TERRAIN=3
G.NEAREST=6
G.VOICE_GAP=24
G.HEAVY_FALL=-62
G.BIG_POP=58
G.GRIND_LOOP={rail="SOUND_MOVING_SLIDE_DOWN_POLE",hubba="SOUND_MOVING_SLIDE_DOWN_POLE",coping="SOUND_MOVING_SLIDE_DOWN_POLE",ledge="terrain_slide",wood="SOUND_MOVING_SLIDE_DOWN_TREE"}G.GRIND_HIT={rail="SOUND_ACTION_METAL_LANDING",hubba="SOUND_ACTION_METAL_LANDING",coping="SOUND_ACTION_METAL_LANDING",ledge="terrain_landing",wood="SOUND_GENERAL_BOX_LANDING"}
local function R(name)
local v=rawget(_G,name)if type(v)=="number"then return v end
return nil
end
local function P(name)
local b=R(name)if b==nil then return nil end
return b+(G.TERRAIN<<16)end
G.terrain=P
local aq={terrain_jump="SOUND_ACTION_TERRAIN_JUMP",terrain_landing="SOUND_ACTION_TERRAIN_LANDING",terrain_step="SOUND_ACTION_TERRAIN_STEP",terrain_heavy="SOUND_ACTION_TERRAIN_HEAVY_LANDING",terrain_body="SOUND_ACTION_TERRAIN_BODY_HIT_GROUND",terrain_slide="SOUND_MOVING_TERRAIN_SLIDE",terrain_roll="SOUND_MOVING_TERRAIN_RIDING_SHELL",}
local function T(name)if aq[name]~=nil then return P(aq[name])end
return R(name)end
G.resolve=T
local function U(m)
local o=m~=nil and m.marioObj or nil
if o==nil or o.header==nil or o.header.gfx==nil then return nil end
return o.header.gfx.cameraToObject
end
G.VOLUME_SPAN=1800
function G.play(m,name,al,volume)
local b=T(name)
local at=U(m)if b==nil or at==nil then return false end
if volume~=nil and volume<1 then
local x,y,z=at.x or 0,at.y or 0,at.z or 0
local aw=math.sqrt(x*x+y*y+z*z)
local aA=(1-math.max(0,volume))*G.VOLUME_SPAN
if aw<1 then at={x=0,y=0,z=-aA}else
local k=(aw+aA)/aw
at={x=x*k,y=y*k,z=z*k}end
end
if al~=nil and math.abs(al-1)>1e-3 and type(play_sound_with_freq_scale)=="function"then
pcall(play_sound_with_freq_scale,b,at,al)elseif type(play_sound)=="function"then
pcall(play_sound,b,at)else
return false
end
G.last=name
return true
end
function G.ui(name,am,ab)
local b=R(name)if b==nil then return false end
if ab~=nil and ab>0 then b=b+(ab<<16)end
local at=rawget(_G,"gGlobalSoundSource")if at==nil then return false end
if am~=nil and math.abs(am-1)>1e-3 and type(play_sound_with_freq_scale)=="function"then
pcall(play_sound_with_freq_scale,b,at,am)elseif type(play_sound)=="function"then
pcall(play_sound,b,at)end
G.lastUi=name
return true
end
function G.voice(m,which)
local s=G.seat(m)
local id=rawget(_G,which)if id==nil or type(play_character_sound)~="function"then return false end
if G.clock-(s.voiceAt or-1000)<G.VOICE_GAP then return false end
s.voiceAt=G.clock
pcall(play_character_sound,m,id)return true
end
G.later={}
function G.after(frames,m,name,aB,volume)G.later[#G.later+1]={at=G.clock+frames,index=m.playerIndex or 0,name=name,freq=aB,volume=volume}end
local function aj()
local keep={}for _,l in ipairs(G.later)do
if l.at<=G.clock then
local m=gMarioStates[l.index]if m~=nil then G.play(m,l.name,l.freq,l.volume)end
else
keep[#keep+1]=l
end
end
G.later=keep
end
G.RECIPES={push={{"terrain_step",0,0.92,0.85}},pop={{"terrain_jump",0,1.0},{"SOUND_GENERAL_BOX_LANDING",1,1.35,0.55}},land={{"terrain_landing",0,1.0},{"SOUND_GENERAL_BOX_LANDING",0,1.15,0.8}},land_heavy={{"terrain_heavy",0,1.0},{"SOUND_GENERAL_BOX_LANDING",1,0.95}},flip={{"SOUND_GENERAL_SWISH_AIR",0,1.2,0.8}},spin={{"SOUND_ACTION_SPIN",0,1.0,0.7}},grab={{"SOUND_ACTION_KEY_SWISH",0,1.0,0.8}},kickturn={{"terrain_step",0,1.1,0.8},{"SOUND_GENERAL_BOX_LANDING",2,1.5,0.45}},knock={{"SOUND_ACTION_BONK",0,1.0,0.8}},bail={{"terrain_body",0,1.0},{"SOUND_GENERAL_BOX_LANDING",8,1.2,0.9},{"SOUND_GENERAL_BOX_LANDING_2",16,1.4,0.7}},remount={{"terrain_step",0,1.0,0.8},{"SOUND_GENERAL_BOX_LANDING",3,1.3,0.6}},splash={{"SOUND_OBJ_DIVING_INTO_WATER",0,1.0}},}
function G.recipe(m,key)
local r=G.RECIPES[key]if r==nil or m==nil then return false end
for _,N in ipairs(r)do
if(N[2]or 0)<=0 then G.play(m,N[1],N[3],N[4])else G.after(N[2],m,N[1],N[3],N[4])end
end
return true
end
G.seats=G.seats or{}
function G.seat(m)
local i=m.playerIndex or 0
local s=G.seats[i]if s==nil then
s={}G.seats[i]=s
end
return s
end
function G.line_kind(m)
local L=OF.skatelines
if L==nil or type(L.here)~="function"then return"rail"end
local lines=L.here()if lines==nil or lines.near==nil then return"rail"end
local B=OF.boardride
local best,ad="rail",nil
for _,i in ipairs(lines.near(m.pos.x,m.pos.z).idx or{})do
local s=lines[i]
local _t,aE,py,aF,d=B.on_segment(s,m.pos.x,m.pos.z)d=d+math.abs(py-m.pos.y)if ad==nil or d<ad then best,ad=s[7]or"rail",d end
end
return best
end
local function loop(b,ax,aC)if b==nil then return end
if type(play_sound_with_freq_scale)=="function"then pcall(play_sound_with_freq_scale,b,ax,aC or 1)else pcall(play_sound,b,ax)end
end
local function ae(m)return math.sqrt((m.vel.x or 0)^2+(m.vel.z or 0)^2)end
function G.rider(m,near)
local B=OF.boardride
local s=G.seat(m)
local O,arg=m.action,m.actionArg or 0
local was=s.act
local bits=B.BITS
if was~=O then
if O==B.AIR and(was==B.GROUND or was==B.GRIND)then
G.recipe(m,"pop")if(m.vel.y or 0)>G.BIG_POP then G.voice(m,"CHAR_SOUND_YAH_WAH_HOO")end
elseif O==B.GROUND and was==B.AIR then
G.recipe(m,(s.vy or 0)<G.HEAVY_FALL and"land_heavy"or"land")if B.has(arg,bits.sketchy)then G.voice(m,"CHAR_SOUND_WHOA")end
elseif O==B.GRIND then
s.lineKind=G.line_kind(m)G.play(m,G.GRIND_HIT[s.lineKind]or"SOUND_ACTION_METAL_LANDING",1.0)G.play(m,"SOUND_GENERAL_BOX_LANDING",1.25,0.6)elseif O==B.BAIL then
G.recipe(m,"bail")
local hard=(m.actionState or 0)>30
local why=was==B.GRIND and"CHAR_SOUND_DOH"or(hard and"CHAR_SOUND_ATTACKED"or"CHAR_SOUND_OOOF")G.voice(m,why)elseif O==B.GROUND and was==B.BAIL then
G.recipe(m,"remount")end
s.act=O
s.spun,s.lastYaw=0,m.faceAngle.y or 0
s.tumbled,s.lastPitch,s.lastRoll=0,m.faceAngle.x or 0,m.faceAngle.z or 0
end
if O==B.AIR then
local ag=B.flip_of(arg)
local X=B.flip_times(arg)
local ak=(m.actionState or 0)%256
if ag~=0 and(s.flip~=ag or(s.flipTimes or 1)<X or s.flipAt~=ak)then
G.recipe(m,"flip")if(s.flipTimes or 1)<X and s.flip==ag then
G.play(m,"SOUND_GENERAL_SWISH_AIR",1.2+0.15*X,0.8)end
end
local ao=B.grab_of(arg)if ao~=0 and s.grab~=ao then G.recipe(m,"grab")end
s.flip,s.flipTimes,s.grab,s.flipAt=ag,X,ao,ak
local ah,ap=m.faceAngle.x or 0,m.faceAngle.z or 0
s.tumbled=(s.tumbled or 0)+math.abs(B.wrap(ah-(s.lastPitch or ah)))+math.abs(B.wrap(ap-(s.lastRoll or ap)))s.lastPitch,s.lastRoll=ah,ap
if s.tumbled>=0x8000 then
s.tumbled=s.tumbled-0x8000
G.recipe(m,"spin")end
local yaw=m.faceAngle.y or 0
s.spun=(s.spun or 0)+math.abs(B.wrap(yaw-(s.lastYaw or yaw)))s.lastYaw=yaw
if s.spun>=0x10000 then
s.spun=s.spun-0x10000
G.recipe(m,"spin")end
s.vy=m.vel.y or 0
else
s.flip,s.flipTimes,s.grab=0,1,0
end
if O==B.GROUND then
local phase=m.actionState or 0
local ay=B.P.PUSH_KICK[1]if B.has(arg,bits.push)and phase>=ay and(s.phase or 0)<ay then G.recipe(m,"push")end
s.phase=B.has(arg,bits.push)and phase or 0
local aa=B.has(arg,bits.kickturn)if aa and not s.kicking then G.recipe(m,"kickturn")end
s.kicking=aa
end
if not near then return end
local ai=U(m)if ai==nil or type(play_sound)~="function"then return end
local v=O==B.GRIND and ae(m)or(m.forwardVel or 0)if O==B.GROUND and v>2 and not B.has(arg,bits.kickturn)then
loop(P("SOUND_MOVING_TERRAIN_RIDING_SHELL"),ai,G.roll_pitch(v))if(B.has(arg,bits.brake)or B.has(arg,bits.powerslide))and v>6 then
loop(P("SOUND_MOVING_TERRAIN_SLIDE"),ai,0.9+0.2*math.min(1,v/50))end
elseif O==B.GRIND and v>1 then
local name=G.GRIND_LOOP[s.lineKind or"rail"]or"SOUND_MOVING_SLIDE_DOWN_POLE"loop(T(name),ai,0.9+0.3*math.min(1,v/60))end
end
function G.roll_pitch(v)return 0.8+0.5*math.min(1,math.max(0,v or 0)/70)end
local function av(m)
local at=U(m)if at==nil then return 1e18 end
return(at.x or 0)^2+(at.y or 0)^2+(at.z or 0)^2
end
G.clock=G.clock or 0
local J={}
function G.frame_all()
local B=OF.boardride
if B==nil or B.riding==nil then return end
G.clock=G.clock+1
for k=#J,1,-1 do J[k]=nil end
for index=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[index]
local np=gNetworkPlayers~=nil and gNetworkPlayers[index]or nil
if m~=nil and np~=nil and np.connected and B.riding(m)then
J[#J+1]=m
elseif G.seats[index]~=nil then
G.seats[index]=nil
end
end
if#J>G.NEAREST then
table.sort(J,function(a,b)if a.playerIndex==0 then return true end
if b.playerIndex==0 then return false end
return av(a)<av(b)end)end
for k,m in ipairs(J)do G.rider(m,k<=G.NEAREST)end
aj()end
function G.cue(kind,data)data=data or{}
local m=gMarioStates[0]if kind=="trick"then
local aD=math.max(1,data.mult or 1)return G.ui("SOUND_MENU_MESSAGE_APPEAR",math.min(1.6,1+0.04*(aD-1)))elseif kind=="bank"then
local az=data.paid or 0
if az>=20000 then
G.ui("SOUND_MENU_STAR_SOUND")if m~=nil then G.voice(m,"CHAR_SOUND_YAHOO")end
return true
elseif az>=5000 then
return G.ui("SOUND_GENERAL2_RIGHT_ANSWER")end
return G.ui("SOUND_GENERAL_COIN")elseif kind=="lost"then
return G.ui("SOUND_MENU_CAMERA_BUZZ")elseif kind=="special_ready"then
return G.ui("SOUND_GENERAL_SHORT_STAR")elseif kind=="special"then
if m~=nil then G.voice(m,"CHAR_SOUND_YAHOO_WAHA_YIPPEE")end
return true
elseif kind=="gap"then
return G.ui("SOUND_MENU_COLLECT_SECRET")elseif kind=="letter"then
return G.ui("SOUND_MENU_COLLECT_RED_COIN",nil,math.max(0,math.min(7,(data.n or 1)-1)))elseif kind=="word"then
return G.ui("SOUND_GENERAL2_STAR_APPEARS")elseif kind=="balance"then
return G.ui("SOUND_GENERAL2_SWITCH_TICK_FAST",1.0+0.3*math.min(1,data.edge or 0))elseif kind=="water"then
if m~=nil then
G.recipe(m,"splash")G.voice(m,"CHAR_SOUND_WAAAOOOW")end
return true
elseif kind=="fell"then
if m~=nil then G.voice(m,"CHAR_SOUND_WAAAOOOW")end
return true
elseif kind=="knock"then
if m~=nil then G.recipe(m,"knock")end
return true
end
return false
end
function G.ready()return type(G.frame_all)=="function"and type(G.cue)=="function"end
