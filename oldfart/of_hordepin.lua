OF=OF or{}
OF.hordepin=OF.hordepin or{}
local G=OF.hordepin
local AI=OF.hordeai
G.TURN,G.HIT,G.GETUP=15,20,26
G.TAPS,G.TAPS_IN,G.FREE_REACH=6,60,160
G.EYE_DROP=70
G.CLIP,G.GETUP_CLIP="of_hz_pinned","of_hz_getup"
local function O()return OF.gamemodes.room_now()end
local J=nil
if type(allocate_mario_action)=="function"then
local ok,id=pcall(allocate_mario_action,(ACT_GROUP_AUTOMATIC or 0x1C0)|(ACT_FLAG_STATIONARY or 0x200)|(ACT_FLAG_SHORT_HITBOX or 0x8000)|(ACT_FLAG_ALLOW_FIRST_PERSON or 0x4000000))if ok then J=id end
end
G.ACT=J
local N={pinned=nil,face=0,clawAt=0,taps={},bWas=false,askedAt=-99,poseAt={},poseOf={},mode=nil,doors=nil,turn=nil,style=nil,row=nil,fall=nil}G.state=N
G.STYLES=G.STYLES or{}
local function aa(row)if row==nil or row.pinStyle==nil or row.pinStyle==0 then return nil end
return G.STYLES[row.pinStyle]end
G.style_of=aa
local function am()
local ay=gNetworkPlayers[0]return ay~=nil and ay.globalIndex or 0
end
local function R(name,...)
local d=N.doors
local f=d~=nil and d[name]or nil
if type(f)~="function"then return nil end
local ok,v=pcall(f,...)if ok then return v end
return nil
end
function G.holds(m)m=m or gMarioStates[0]if J==nil or m==nil or m.playerIndex~=0 or m.action~=J then return false end
local S=N.pinned~=nil and N.style or nil
if S~=nil and S.fire then return false end
return true
end
function G.pinned(li)
local m=gMarioStates[li or 0]return J~=nil and m~=nil and m.action==J and(m.actionState or 0)==0
end
function G.pinner_row(aA)
local data=AI.latest()for _,z in ipairs(data.list or{})do
if z.state==AI.PIN and z.pinGi==aA then return z end
end
return nil
end
local function aq(v)return((math.floor(v)+0x8000)%0x10000)-0x8000 end
local function ao(m,row)
local now=O()
local dx,dz=row.x-m.pos.x,row.z-m.pos.z
N.face=math.floor(math.atan(dx,dz)*0x8000/math.pi)%0x10000
N.pinned={id=row.id,at=now}N.clawAt,N.taps=now,{}N.style,N.row,N.fall=aa(row),row,nil
if N.style~=nil and type(N.style.face)=="function"then
local ok,yaw=pcall(N.style.face,m,row)if ok and type(yaw)=="number"then N.face=math.floor(yaw)%0x10000 end
end
m.faceAngle.y=N.face
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
set_mario_action(m,J,0)
local ap=gFirstPersonCamera
if ap~=nil and ap.yaw~=nil then N.turn={from=ap.yaw,pitch=ap.pitch or 0,at=now}end
R("hurt",G.HIT,row.x,row.z)
OF.util.optional("play_sound",nil,SOUND_MARIO_ATTACKED or SOUND_MARIO_OOOF,m.marioObj~=nil
and m.marioObj.header.gfx.cameraToObject or gGlobalSoundSource)end
function G.frame()
local m=gMarioStates[0]if m==nil or m.pos==nil or J==nil then return end
local now=O()
local gi=am()
local row=G.pinner_row(gi)
local ae=R("alive")==true
if row~=nil and ae and N.pinned==nil and m.action~=J then ao(m,row)end
if N.pinned~=nil and(row==nil or not ae or row.id~=N.pinned.id)then
local S,ax=N.style,N.row
N.pinned,N.turn,N.style,N.row=nil,nil,nil,nil
if m.action==J and(m.actionState or 0)==0 then
m.actionState,m.actionTimer=1,0
end
if S~=nil and type(S.release)=="function"then pcall(S.release,m,ax,N)end
end
if N.pinned~=nil then
N.row=row
local S=N.style
local av=now-N.pinned.at
local aj=(N.doors~=nil and N.doors.dps)or AI.PIN_DPS
if S~=nil and type(S.dps)=="function"then
local ok,n=pcall(S.dps,row,av)if ok and type(n)=="number"then aj=n end
end
if now-N.clawAt>=30 then
N.clawAt=now
if aj>0 then
R("hurt",aj,row.x,row.z)
OF.util.optional("play_sound",nil,SOUND_ACTION_HIT_2 or SOUND_GENERAL_SWISH_AIR,gGlobalSoundSource)end
end
local pad=m.controller
local ah=pad~=nil and OF.util.has_flag(pad.buttonDown or 0,B_BUTTON or 0x4000)or false
if ah and not N.bWas and S~=nil and type(S.self_cut)=="function"and S.self_cut(av)==true
and now-N.askedAt>10 then
N.askedAt=now
R("ask_free",gi)elseif ah and not N.bWas and R("self_free")==true then
table.insert(N.taps,now)while#N.taps>G.TAPS do table.remove(N.taps,1)end
if#N.taps>=G.TAPS and now-N.taps[1]<=G.TAPS_IN and now-N.askedAt>10 then
N.askedAt=now
N.taps={}R("ask_free",gi)end
end
N.bWas=ah
G.turn_view(now)return
end
local pad=m.controller
local ak=pad~=nil and OF.util.has_flag(pad.buttonDown or 0,B_BUTTON or 0x4000)or false
if ak and not N.bWas and ae and now-N.askedAt>10 then
local ag=G.near_pinned(m)if ag~=nil then
N.askedAt=now
R("ask_free",ag)end
end
N.bWas=ak
end
function G.near_pinned(m)
local al=G.FREE_REACH*G.FREE_REACH
for i=1,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[i]
local o=gMarioStates[i]if np~=nil and np.connected and o~=nil and o.pos~=nil and G.pinned(i)then
local dx,dy,dz=o.pos.x-m.pos.x,o.pos.y-m.pos.y,o.pos.z-m.pos.z
if dx*dx+dz*dz<=al and math.abs(dy)<200 then return np.globalIndex end
end
end
return nil
end
function G.turn_view(now)
local fp=gFirstPersonCamera
N.viewAt,N.viewOn=now,fp~=nil and fp.enabled==true
if fp==nil or fp.enabled~=true then return end
fp.crouch=(N.style~=nil and N.style.eye)or G.EYE_DROP
local t=N.turn
if t==nil then return end
local k=math.min(1,(now-t.at)/G.TURN)k=1-(1-k)*(1-k)
local want=(N.face+0x8000)%0x10000
fp.yaw=aq(t.from+aq(want-t.from)*k)fp.pitch=math.floor(t.pitch+(0-t.pitch)*k)if k>=1 then N.turn=nil end
end
local function T(m)
local S=N.style
if m.playerIndex~=0 or N.pinned==nil or S==nil or type(S.place)~="function"or N.row==nil then
return false
end
local ok,x,y,z=pcall(S.place,m,N.row,O()-N.pinned.at,N)if not ok or x==nil then return false end
local dx,dy,dz=x-m.pos.x,y-m.pos.y,z-m.pos.z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
local step=S.pull or 8
if d>step then dx,dy,dz=dx/d*step,dy/d*step,dz/d*step end
m.pos.x,m.pos.y,m.pos.z=m.pos.x+dx,m.pos.y+dy,m.pos.z+dz
m.vel.y=0
return true
end
G.styled_place=T
local function ab(m)m.vel.x,m.vel.z,m.forwardVel=0,0,0
m.slideVelX,m.slideVelZ=0,0
local U=tonumber(m.floorHeight)
local X=true
if T(m)then
X=false
elseif U~=nil and U>-10000 and m.pos.y>U then
m.vel.y=math.max((m.vel.y or 0)-4,-75)m.pos.y=math.max(U,m.pos.y+m.vel.y)X=m.pos.y<=U+1
else
m.vel.y=0
end
if m.playerIndex==0 then
m.faceAngle.y=N.face
if(m.actionState or 0)==0 and N.pinned==nil then m.actionState,m.actionTimer=1,0 end
if N.fall~=nil and X and(m.actionState or 0)==1 then
local f=N.fall
N.fall=nil
if type(f.land)=="function"then pcall(f.land,m,f)end
end
end
if m.marioObj~=nil then m.marioObj.header.gfx.angle.y=m.faceAngle.y end
if X or(m.actionState or 0)==0 then m.actionTimer=(m.actionTimer or 0)+1 end
if(m.actionState or 0)==1 and m.actionTimer>=G.GETUP and m.playerIndex==0 then
return set_mario_action(m,ACT_IDLE or 0x0C400201,0)end
return 0
end
G.act_pinned=ab
if J~=nil and type(hook_mario_action)=="function"then
pcall(hook_mario_action,J,{every_frame=ab})end
function G.pose(m)if m==nil or J==nil then return end
local i=m.playerIndex or 0
if m.action~=J then
if N.poseOf[i]~=nil then
N.poseOf[i],N.poseAt[i]=nil,nil
if OF.util.asks(OF.anim,"let_go")then OF.anim.let_go(m)end
end
return
end
local st=(m.actionState or 0)==0 and 0 or 1
local now=O()if N.poseOf[i]~=st then N.poseOf[i],N.poseAt[i]=st,now end
local f=now-(N.poseAt[i]or now)if not OF.util.asks(OF.anim,"mode_wear")then return end
if st==0 then
local S=aa(G.pinner_row(gNetworkPlayers[i]~=nil and gNetworkPlayers[i].globalIndex or-1))if S~=nil and type(S.clip)=="function"then
local ok,name,frame=pcall(S.clip,m,f,nil)if ok and type(name)=="string"then
OF.anim.mode_wear(m,name,frame or 0)return
end
end
OF.anim.mode_wear(m,G.CLIP,(f+i*7)%40)else
OF.anim.mode_wear(m,G.GETUP_CLIP,math.min(G.GETUP-1,f))end
end
G.BAR={176,96,196}
function G.hud(ad,sw,sh)if N.pinned==nil or ad==nil then return end
local now=O()
local alone=R("self_free")==true
local a=math.floor(70+40*math.sin(now*0.3))
local e=math.floor(sh*0.08)
local c=G.BAR
OF.util.rect(0,0,sw,e,c[1]*0.4,c[2]*0.2,c[3]*0.4,a)
OF.util.rect(0,sh-e,sw,e,c[1]*0.4,c[2]*0.2,c[3]*0.4,a)
local y=sh*0.68
local S=N.style
if S~=nil and type(S.self_cut)=="function"and S.self_cut(now-N.pinned.at)==true then
if type(ad.text_centred)=="function"then
ad.text_centred(OF.lang.fill("@ - stab at it now","B"),sw/2,y,"body","warn",250)end
return
end
if not alone then
if type(ad.text_centred)=="function"then
ad.text_centred(S~=nil and S.text~=nil and OF.lang.t(S.text)or OF.lang.t("PINNED - a team-mate can free you"),sw/2,y,"body","bad",240)end
return
end
if type(ad.text_centred)=="function"then
ad.text_centred(OF.lang.fill("Tap @ to break free","B"),sw/2,y,"body","bad",240)end
local n=0
for _,at in ipairs(N.taps)do if now-at<=G.TAPS_IN then n=n+1 end end
local w,aw=26,8
local total=G.TAPS*w+(G.TAPS-1)*aw
local x0=sw/2-total/2
for k=1,G.TAPS do
local x=x0+(k-1)*(w+aw)
OF.util.rect(x,y+28,w,12,20,14,24,200)if k<=n then OF.util.rect(x+2,y+30,w-4,8,c[1],c[2],c[3],255)end
end
end
function G.stand_down()N.pinned,N.turn,N.taps,N.style,N.row,N.fall=nil,nil,{},nil,nil,nil
local m=gMarioStates[0]if m~=nil and J~=nil and m.action==J then
set_mario_action(m,ACT_IDLE or 0x0C400201,0)end
end
G.ATTACHED=G.ATTACHED or{}
function G.attach(key,ai)if type(key)~="string"or type(ai)~="table"or G.ATTACHED[key]then return false end
G.ATTACHED[key]=ai
if OF.gamemodes~=nil and type(OF.gamemodes.hook)=="function"and HOOK_MARIO_UPDATE~=nil then
OF.gamemodes.hook(key,HOOK_MARIO_UPDATE,function(m)G.pose(m)end)end
return true
end
function G.use(key)N.mode,N.doors=key,G.ATTACHED[key]end
local P=OF.horde
if P~=nil and type(P.plug)=="function"then
G.attach("horde",{alive=function()return P.life(0)=="a"end,hurt=function(d,x,z)return P.swiped(d,x,z)end,self_free=function()return P.pin_alone()end,ask_free=function(aB)return OF.net.host_does(P.ASK,"free",aB)end,})P.plug("pin",{frame=function()if N.mode~="horde"then G.use("horde")end
G.frame()end,hud=function(az,aC,aD)G.hud(az,aC,aD)end,stand_down=function()G.stand_down()end,})end
function G.ready()return type(G.frame)=="function"and type(G.attach)=="function"end
