OF=OF or{}
OF.engine=OF.engine or{}
local engine=OF.engine
engine.FILES={
car={lo="sound/of_engine_car_lo.ogg",mid="sound/of_engine_car_mid.ogg",
hi="sound/of_engine_car_hi.ogg",far="sound/of_engine_car_far.ogg"},
plane={lo="sound/of_engine_plane_lo.ogg",mid="sound/of_engine_plane_mid.ogg",
hi="sound/of_engine_plane_hi.ogg",far="sound/of_engine_plane_far.ogg"},
logs={lo="sound/of_engine_logs_lo.ogg",mid="sound/of_engine_logs_mid.ogg",
hi="sound/of_engine_logs_hi.ogg"},
tank={lo="sound/of_engine_tank_lo.ogg",mid="sound/of_engine_tank_mid.ogg",
hi="sound/of_engine_tank_hi.ogg",far="sound/of_engine_tank_far.ogg"},
gunship={lo="sound/of_engine_gunship_lo.ogg",mid="sound/of_engine_gunship_mid.ogg",
hi="sound/of_engine_gunship_hi.ogg",far="sound/of_engine_gunship_far.ogg"},
}
engine.LAYERS={"lo","mid","hi"}
engine.KINDS={
car={idle=900,top=4800,at={lo=1000,mid=2500,hi=4200,far=2500},
volume=0.3,near=500,far=6000},
plane={idle=1200,top=3200,at={lo=1300,mid=2200,hi=3000,far=2200},
volume=0.55,near=700,far=9000},
logs={idle=300,top=3000,at={lo=500,mid=1200,hi=2100,far=1200},
volume=0.4,near=2200,far=6000},
tank={idle=600,top=2200,at={lo=700,mid=1400,hi=2000,far=1400},
volume=0.55,near=600,far=7000},
gunship={idle=700,top=1500,at={lo=800,mid=1100,hi=1400,far=1100},
volume=0.7,near=2500,far=16000},
}
engine.KIND_ORDER={"car","plane","logs","tank","gunship"}
engine.STREAMS_MOST=8
engine.RISE,engine.FALL=0.14,0.07
engine.LEVEL_EASE=0.25
engine.FREE_AFTER=300
engine.COAST,engine.GAS=0.62,0.38
local T={}
local R={}
local N={}
local failed={}
local tick=0
local function P(v,lo,hi)
if v<lo then return lo end
if v>hi then return hi end
return v
end
local function ak(path)
return(string.gsub(path,"^sound/",""))
end
function engine.feed(kind,ab,share,ad,x,y,z)
if engine.KINDS[kind]==nil or ab==nil then return false end
local key=kind..ab
local f=T[key]
if f==nil then
f={}
T[key]=f
end
f.kind,f.seat=kind,ab
f.share=P(tonumber(share)or 0,0,1)
f.throttle=P(tonumber(ad)or 0,0,1)
f.x,f.y,f.z=x or 0,y or 0,z or 0
f.at=tick
return true
end
function engine.rpm_for(kind,share,ae)
local K=engine.KINDS[kind]
local t=P(0.85*share+0.15*ae,0,1)
return K.idle+(K.top-K.idle)*t
end
function engine.weights(kind,X)
local at=engine.KINDS[kind].at
if X<=at.lo then return 1,0,0 end
if X>=at.hi then return 0,0,1 end
if X<=at.mid then
local t=(X-at.lo)/(at.mid-at.lo)*math.pi/2
return math.cos(t),math.sin(t),0
end
local t=(X-at.mid)/(at.hi-at.mid)*math.pi/2
return 0,math.cos(t),math.sin(t)
end
function engine.distance_gain(kind,al,x,y,z)
if al==0 then return 1 end
local K=engine.KINDS[kind]
local L=gLakituState
local p=L~=nil and L.pos or nil
if p==nil then
local m=gMarioStates[0]
p=m~=nil and m.pos or nil
end
if p==nil then return 0 end
local d=math.sqrt((x-p.x)^2+(y-p.y)^2+(z-p.z)^2)
local g=1-P((d-K.near)/(K.far-K.near),0,1)
return g*g
end
local function aa(kind)
if type(audio_stream_load)~="function"then return nil end
if failed[kind]~=nil and tick-failed[kind]<300 then return nil end
local v={streams={},level={},rate={},quiet=0}
for name,path in pairs(engine.FILES[kind])do
local ok,O=pcall(audio_stream_load,ak(path))
if not ok or O==nil then
failed[kind]=tick
for _,h in pairs(v.streams)do pcall(audio_stream_destroy,h)end
return nil
end
v.streams[name]=O
v.level[name]=0
v.rate[name]=1
pcall(audio_stream_set_looping,O,true)
if MOD_AUDIO_CHANNEL_SFX~=nil and type(audio_stream_set_volume_channel)=="function"then
pcall(audio_stream_set_volume_channel,O,MOD_AUDIO_CHANNEL_SFX)
end
pcall(audio_stream_play,O,true,0)
end
failed[kind]=nil
return v
end
function engine.free_kind(kind)
local v=N[kind]
if v==nil then return false end
for _,h in pairs(v.streams)do
if type(audio_stream_stop)=="function"then pcall(audio_stream_stop,h)end
if type(audio_stream_destroy)=="function"then pcall(audio_stream_destroy,h)end
end
N[kind]=nil
return true
end
function engine.stop_all(why)
local _=why
for _,kind in ipairs(engine.KIND_ORDER)do engine.free_kind(kind)end
T,R={},{}
return true
end
function engine.holding()
return next(N)~=nil
end
local function G(v,name,level,rate)
local h=v.streams[name]
if h==nil then return end
local now=v.level[name]or 0
now=now+(level-now)*engine.LEVEL_EASE
if level==0 and now<0.002 then now=0 end
if math.abs(now-(v.level[name]or 0))>0.0005 or(now==0 and v.level[name]~=0)then
v.level[name]=now
pcall(audio_stream_set_volume,h,now)
end
if math.abs(rate-(v.rate[name]or 1))>0.002 and type(audio_stream_set_frequency)=="function"then
v.rate[name]=rate
pcall(audio_stream_set_frequency,h,rate)
end
end
local function ag(kind)
local K=engine.KINDS[kind]
local first,J=nil,nil
for key,f in pairs(T)do
if f.kind==kind then
if tick-f.at>2 then
T[key],R[key]=nil,nil
else
local want=engine.rpm_for(kind,f.share,f.throttle)
local r=R[key]or want
r=r+(want-r)*(want>r and engine.RISE or engine.FALL)
R[key]=r
f.rpm=r
f.gain=engine.distance_gain(kind,f.seat,f.x,f.y,f.z)
if f.gain>0.01 then
if first==nil or f.gain>first.gain then
first,J=f,first
elseif J==nil or f.gain>J.gain then
J=f
end
end
end
end
end
local v=N[kind]
if first==nil then
if v==nil then return end
v.quiet=v.quiet+1
for name in pairs(v.streams)do G(v,name,0,v.rate[name]or 1)end
if v.quiet>=engine.FREE_AFTER then engine.free_kind(kind)end
return
end
if v==nil then
local ah,want=0,0
for _,other in pairs(N)do
for _ in pairs(other.streams)do ah=ah+1 end
end
for _ in pairs(engine.FILES[kind])do want=want+1 end
if ah+want>engine.STREAMS_MOST then return end
v=aa(kind)
if v==nil then return end
N[kind]=v
end
v.quiet=0
local base=K.volume*(engine.COAST+engine.GAS*first.throttle)
local a,b,c=engine.weights(kind,first.rpm)
G(v,"lo",base*first.gain*a,first.rpm/K.at.lo)
G(v,"mid",base*first.gain*b,first.rpm/K.at.mid)
G(v,"hi",base*first.gain*c,first.rpm/K.at.hi)
if J~=nil then
local lvl=K.volume*(engine.COAST+engine.GAS*J.throttle)*J.gain
G(v,"far",lvl,J.rpm/K.at.far)
else
G(v,"far",0,v.rate.far or 1)
end
end
function engine.frame()
tick=tick+1
for _,kind in ipairs(engine.KIND_ORDER)do ag(kind)end
end
function engine.debug()
return{fed=T,rpms=R,voices=N,tick=tick}
end
function engine.heard_here(U)
if type(U)~="number"or U<=0 then return true end
local np,me=gNetworkPlayers[U],gNetworkPlayers[0]
if np==nil or me==nil or not np.connected then return false end
if np.currLevelNum~=me.currLevelNum or np.currAreaIndex~=me.currAreaIndex then return false end
local am=OF.groups
if am~=nil and type(am.hides_body)=="function"and am.hides_body(U)then return false end
return true
end
local ai=engine.feed
function engine.feed(kind,aj,...)
if aj~=nil and not engine.heard_here(aj)then return false end
return ai(kind,aj,...)
end
hook_event(HOOK_UPDATE,function()engine.frame()end)
hook_event(HOOK_ON_LEVEL_INIT,function()engine.stop_all("level")end)
function engine.ready()return true end
