OF=OF or{}
OF.hzrimeholt=OF.hzrimeholt or{}
local N=OF.hzrimeholt
N.DATA={
key="rimeholt",start="hall",
rooms={
{key="hall",name="Valley Station hall",y=0,rects={{100,2000,-2600,-1000}},holes={{720,1280,-2600,-2320},{1100,1500,-1440,-1260},{1500,1900,-1440,-1260},{1760,2000,-2600,-2360}},raised={}},
{key="bay",name="the gondola bay",y=0,rects={{2000,3400,-2600,-2000}},holes={{3110,3420,-2630,-2400}},raised={}},
{key="lamp",name="Lamp Room",y=0,rects={{-800,0,-2600,-1000}},holes={{-800,-520,-2600,-1960},{-540,-60,-1240,-1000},{-800,-560,-1340,-1100}},raised={}},
{key="engine",name="Engine House",y=0,rects={{-2600,-900,-2600,-1000}},holes={{-2300,-1300,-1320,-1000},{-2430,-1070,-1970,-1630},{-1190,-910,-2600,-2160},{-2600,-2320,-2600,-2320}},raised={}},
{key="gallery",name="the wheel's gallery",y=600,rects={{-2600,-900,-2600,-1000}},holes={{-2300,-1200,-2280,-1320},{-2300,-1300,-1320,-1000}},raised={}},
{key="rental",name="Ski Rental",y=0,rects={{-2600,-1000,-800,400}},holes={{-1840,-1160,120,400},{-2540,-2180,210,430},{-2240,-1880,210,430},{-2040,-1560,-340,-60}},raised={}},
{key="street",name="Village Street",y=0,rects={{-800,2800,-800,400}},holes={{50,750,-800,-300},{1250,1950,-800,-300},{1460,1740,110,310},{1960,2340,-830,-670}},raised={}},
{key="square",name="the fountain square",y=0,rects={{-800,1200,400,1800}},holes={{-700,0,1100,1700},{150,950,550,1350},{410,790,1460,1640}},raised={}},
{key="chapel",name="the chapel yard",y=0,rects={{1200,2800,400,1800}},holes={{1200,1650,1200,1750},{1700,2500,900,1700},{2620,2800,360,840},{1660,2540,860,1740},{1210,1640,1210,1740}},raised={}},
{key="chalet",name="Chalet Edelweiss",y=0,rects={{-600,-100,1200,1600}},holes={{-490,-210,1310,1540},{-630,-440,1460,1630}},raised={}},
{key="summit_bay",name="the summit platform",y=3000,rects={{6100,6900,-2600,-2000}},holes={{6110,6490,-2600,-2420}},raised={}},
{key="dining",name="Summit Restaurant",y=3000,rects={{7100,8200,-2600,-1000}},holes={{7120,7420,-2300,-1300},{7560,8040,-2640,-2420},{7510,7790,-2010,-1790},{7860,8140,-2010,-1790},{7510,7790,-1560,-1340},{7860,8140,-1560,-1340}},raised={}},
{key="kitchen",name="the kitchen",y=3000,rects={{8300,9300,-2600,-1000}},holes={{8310,8690,-2640,-2410},{8510,8990,-1840,-1560},{8760,8890,-2640,-2210},{8810,8940,-2290,-2160},{9160,9340,-2290,-2160},{9160,9330,-2630,-2260}},raised={}},
{key="lounge",name="the panorama lounge",y=3600,rects={{7100,9300,-2600,-1000}},holes={{7120,7420,-2300,-1300},{8160,8440,-1340,-1080},{8560,8840,-1340,-1080},{8960,9240,-1340,-1080}},raised={}},
{key="deck",name="Observation Deck",y=3000,rects={{7000,9040,-800,560}},holes={{7710,7890,260,440}},raised={}},
{key="ridge",name="the ridge",y=3000,rects={{9040,10000,-800,560}},holes={{9410,9690,-190,90}},raised={}},
{key="hut",name="Ski Hut",y=3000,rects={{6000,6800,-600,400}},holes={{6210,6650,-630,-350},{6210,6650,-190,90},{6610,6830,-630,-410}},raised={}},
},
passages={
{"hall","street",840,1160,-1050,-750,0,"street"},
{"street","rental",-1050,-750,-460,-140,0,"rental"},
{"rental","engine",-1310,-990,-1050,-750,0,"gear"},
{"hall","lamp",-50,150,-1960,-1640,0,"lamp"},
{"lamp","engine",-950,-750,-1660,-1340,0,"engine"},
{"square","chalet",-480,-220,1050,1250,0,false},
{"summit_bay","dining",6850,7150,-2460,-2140,3000,false},
{"dining","kitchen",8150,8350,-1700,-1300,3000,false},
{"dining","deck",7540,7860,-1050,-750,3000,"deck"},
{"deck","hut",6750,7050,-260,60,3000,"hut"},
{"hall","bay",1960,2040,-2600,-2000,0,false},
{"street","square",-800,1200,360,440,0,false},
{"street","chapel",1200,2800,360,440,0,false},
{"square","chapel",1160,1240,400,1800,0,false},
{"deck","ridge",9000,9080,-800,560,3000,false},
},
stairs={
{key="gallery",rect={-2300,-1300,-1320,-1000},rises="-x",y0=0,y1=600,below="engine",above="gallery",door=false,gate=false},
{key="lounge",rect={7120,7420,-2300,-1300},rises="-z",y0=3000,y1=3600,below="dining",above="lounge",door=false,gate=false},
},
windows={
{"hall",500,0,-2600,0,500,0,-3100,"yard",200,400,60,450},
{"hall",1500,0,-2600,0,1500,0,-3100,"yard",200,400,60,450},
{"hall",400,0,-1000,32768,400,0,-500,"yard",200,400,60,450},
{"hall",1600,0,-1000,32768,1600,0,-500,"yard",200,400,60,450},
{"engine",-2200,0,-2600,0,-2200,0,-3100,"yard",200,400,60,450},
{"engine",-1300,0,-2600,0,-1300,0,-3100,"yard",200,400,60,450},
{"rental",-2600,0,-470,16384,-3100,0,-470,"yard",200,400,60,450},
{"rental",-2600,0,280,16384,-3100,0,280,"yard",200,400,60,450},
{"street",2800,0,-250,49152,3300,0,-250,"pen",200,400,60,450},
{"square",200,0,1800,32768,200,0,2300,"pen",200,400,60,450},
{"chapel",2800,0,1200,49152,3300,0,1200,"pen",200,400,60,450},
{"dining",7500,3000,-2600,0,7500,3000,-3100,"yard",200,400,60,450},
{"kitchen",8900,3000,-2600,0,8900,3000,-3100,"yard",200,400,60,450},
{"kitchen",9300,3000,-1700,49152,9800,3000,-1700,"yard",200,400,60,450},
{"hut",6000,3000,-350,16384,5500,3000,-350,"yard",200,400,60,450},
{"hut",6400,3000,400,32768,6400,3000,900,"yard",200,400,60,450},
},
entries={
{"bay_roof","bay","ceiling",2700,0,-2300,0,1050},
{"lamp_vent","lamp","vent",-400,0,-2200,0,500},
{"engine_vent_w","engine","vent",-2450,0,-1200,23775,500},
{"engine_vent_n","engine","vent",-1500,0,-2450,61706,500},
{"rental_vent","rental","vent",-1450,0,-500,56543,500},
{"street_rise_w","street","riser",-350,0,0,17918,500},
{"street_rise_m","street","riser",1000,0,100,32768,500},
{"street_rise_e","street","riser",2350,0,-150,48766,500},
{"square_rise","square","riser",-250,0,650,8192,500},
{"square_eave","square","ceiling",100,0,1450,29865,700},
{"chapel_rise","chapel","riser",1500,0,650,8740,500},
{"chapel_eave","chapel","ceiling",1425,0,1110,16565,700},
{"dining_vent","dining","vent",7900,3000,-2250,60247,500},
{"kitchen_vent","kitchen","vent",8700,3000,-1400,30213,500},
{"lounge_fall","lounge","ceiling",8800,3600,-2200,55285,500},
{"deck_climb_w","deck","riser",7450,3000,500,32768,500},
{"deck_climb_m","deck","riser",8150,3000,500,32768,500},
{"deck_climb_e","deck","riser",8750,3000,500,32768,500},
{"ridge_drift_a","ridge","riser",9280,3000,-500,5876,500},
{"ridge_drift_b","ridge","riser",9800,3000,-450,58197,500},
{"ridge_drift_c","ridge","riser",9280,3000,250,26766,500},
{"ridge_drift_d","ridge","riser",9800,3000,250,39525,500},
},
doors={
{"street","Station doors","hall","street",750,"door",800,1200,0,400,-1000,-800},
{"rental","Ski Rental door","street","rental",1000,"door",-1000,-800,0,400,-500,-100},
{"gear","Gear store rubble","rental","engine",1750,"debris",-1300,-1000,0,300,-1000,-800},
{"lamp","Lamp Room door","hall","lamp",1500,"door",0,100,0,400,-2000,-1600},
{"engine","Engine House door","lamp","engine",2000,"door",-900,-800,0,400,-1700,-1300},
{"deck","Deck doors","dining","deck",1000,"door",7500,7900,3000,3400,-1000,-800},
{"hut","Ski Hut door","deck","hut",1250,"door",6800,7000,3000,3400,-300,100},
},
buys={
{"hall_mp","hall",110,230,-1300,90,"mpistol",800},
{"street_sg","street",2400,230,-790,0,"shotgun",900},
{"square_ar","square",-790,230,950,90,"ar",1200},
{"rental_smg","rental",-1010,230,150,270,"smg",1000},
{"engine_db","engine",-2590,230,-1650,90,"dbarrel",1000},
{"dining_burst","dining",8190,3230,-2200,270,"burst",1400},
{"kitchen_dmr","kitchen",9290,3230,-1250,270,"dmr",1600},
},
box={
{"square","square",1050,0,1650,180},
{"rental","rental",-2300,0,-100,90},
{"dining","dining",7400,3000,-2450,0},
{"deck","deck",8550,3000,-650,0},
{"hut","hut",6600,3000,250,270},
},
spots={
{"perk_iron","engine",-2450,0,-2000,90},
{"perk_mend","street",2650,0,150,270},
{"perk_quick","rental",-1100,0,0,270},
{"perk_stride","dining",8100,3000,-2450,0},
{"perk_fall","deck",7150,3000,-650,90},
{"bench","kitchen",9100,3000,-2450,270},
{"ammo_all","deck",8250,3000,-680,0},
},
lamps={
{500,1100,-2200},
{1500,1100,-2200},
{500,1100,-1400},
{1500,1100,-1400},
{2700,1100,-2300},
{-400,500,-2200},
{-400,500,-1400},
{-2450,500,-2450},
{-1050,500,-1150},
{-1750,1100,-2450},
{-2200,500,-300},
{-1400,500,200},
{6500,4100,-2300},
{7500,3500,-1500},
{7900,3500,-2000},
{8800,3500,-1800},
{8800,3500,-1200},
{7700,4100,-1800},
{8900,4100,-1500},
{6400,3500,-100},
},
covers={
{-2800,3600,-2800,-800,1100},
{-2800,-800,-800,600,500},
{-760,60,1040,1760,1100},
{1200,1650,1200,1750,600},
{1650,2550,850,1750,700},
{5900,7100,-2800,-800,4100},
{7100,9500,-2800,-800,4100},
{5800,7000,-800,600,3500},
},
spawns={
{500,0,-2150},
{750,0,-2150},
{1000,0,-2150},
{1250,0,-2150},
{500,0,-1900},
{750,0,-1900},
{1000,0,-1900},
{1250,0,-1900},
{500,0,-1700},
{750,0,-1700},
{1000,0,-1700},
{1250,0,-1700},
{500,0,-1500},
{750,0,-1500},
{1000,0,-1500},
{1250,0,-1500},
},
power={-1750,0,-1450},turbine={-1750,450,-1800},
kit={bench="bench",perk_fall="perk_fall",perk_iron="perk_iron",perk_mend="perk_mend",perk_quick="perk_quick",perk_stride="perk_stride"},
weather="snow",
power_room="engine",
lifts={{"bay","summit_bay","gondola"}},
gondola={cabin={700,600,460},cable=960,call=600,doors=90,frames=660,gates={{2400,2900,-2000,-1960,0},{6250,6750,-2000,-1960,3000}},path={{2650,0},{3650,0},{5450,3000},{6500,3000}},pits={{2100,3400,-1960,-1000,-200},{6100,6900,-1960,-1000,2800}},tower={4650,2666.7},wheel={-1750,450,-1800,540},z=-1640},
islands={summit={5800,10050,-2800,1050},summit_y=2600,valley={-2800,3600,-2800,2000}},
}
local G=N
local D=G.DATA
G.STATE_KEY="ofHzGondola"
G.DOOR_OPEN_FRAMES=30
G.ISLAND_EMPTY=8*30
G.GUST_MIN,G.GUST_MAX,G.GUST_WARN,G.GUST_FRAMES=20*30,40*30,45,45
G.GUST_PUSH=2.0
G.SCALE=0.25
G.SCAN_EVERY=5
G.WINDY={7000,10000,-800,600}
G.GUST_WAYS={{0.25,0.97},{-0.3,0.95},{0.6,0.8},{-0.6,0.8}}
local function J()
if type(get_network_area_timer)=="function"then return math.floor(tonumber(get_network_area_timer())or 0)end
return 0
end
G.now=J
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,v=pcall(fn,...)
if ok then return v end
return nil
end
local function model(name)return at_load("smlua_model_util_get_id",name)end
G.MODELS={
cabin=model("of_hzrh_cabin_geo"),door=model("of_hzrh_door_geo"),gate=model("of_hzrh_gate_geo"),
wheel=model("of_hzrh_wheel_geo"),cable=model("of_hzrh_cable_geo"),
}
local O=D~=nil and D.gondola or nil
local ad,total={},0
if O~=nil then
for i=1,#O.path-1 do
local a,b=O.path[i],O.path[i+1]
local aN=math.sqrt((b[1]-a[1])^2+(b[2]-a[2])^2)
ad[#ad+1]={a=a,b=b,len=aN,from=total}
total=total+aN
end
end
G.PATH_LENGTH=total
function G.path_at(s)
if O==nil then return 0,0 end
local d=math.max(0,math.min(1,s))*total
for _,leg in ipairs(ad)do
if d<=leg.from+leg.len or leg==ad[#ad]then
local k=leg.len>0 and(d-leg.from)/leg.len or 0
k=math.max(0,math.min(1,k))
return leg.a[1]+(leg.b[1]-leg.a[1])*k,leg.a[2]+(leg.b[2]-leg.a[2])*k
end
end
return O.path[#O.path][1],O.path[#O.path][2]
end
function G.unpack(text)
local v={station=0,start=-1,frames=0,gust=-1,way=1}
if type(text)~="string"or text==""then return v end
local f={}
for part in string.gmatch(text,"[^,]+")do f[#f+1]=tonumber(part)end
v.station=(f[1]==1)and 1 or 0
v.start=f[2]or-1
v.frames=f[3]or 0
v.gust=f[4]or-1
v.way=math.max(1,math.min(#G.GUST_WAYS,math.floor(f[5]or 1)))
return v
end
function G.pack(v)
return string.format("%.0f,%.0f,%.0f,%.0f,%.0f",v.station,v.start,v.frames,v.gust,v.way)
end
function G.cabin_at(v,t)
local ends={0,1}
if v.start<0 then
local x,y=G.path_at(ends[v.station+1])
return x,y,1,v.station,false
end
local doors=O~=nil and O.doors or 90
local k=t-v.start
if k<doors then
local x,y=G.path_at(ends[v.station+1])
return x,y,1-math.max(0,k)/doors,v.station,false
end
if k<doors+v.frames then
local u=(k-doors)/math.max(1,v.frames)
local s=u*u*(3-2*u)
if v.station==1 then s=1-s end
local x,y=G.path_at(s)
return x,y,0,nil,true
end
local x,y=G.path_at(ends[2-v.station])
local open=math.min(1,(k-doors-v.frames)/G.DOOR_OPEN_FRAMES)
return x,y,open,1-v.station,false
end
function G.in_cabin(a0,aU,x,y,z)
if O==nil then return false end
local w,d=O.cabin[1]/2,O.cabin[2]/2
return math.abs(x-a0)<=w and math.abs(z-O.z)<=d and y>=aU-30 and y<=aU+O.cabin[3]
end
function G.island_of(x,y,z)
local I=D~=nil and D.islands or nil
if I~=nil and y>=I.summit_y then return"summit"end
return"valley"
end
local H={text=nil,v=G.unpack(nil),inside={},seen={valley=0,summit=0},scanAt=0,
roll=12345}
G.host=H
local function az(n)
H.roll=(H.roll*1103515245+12345)%2147483648
return math.floor(H.roll/65536)%n
end
local function ab()
local text=G.pack(H.v)
if text~=H.text then
H.text=text
OF.util.publish(G.STATE_KEY,text)
end
end
local function U()
local W=OF.hzworld
return W~=nil and type(W.view)=="function"and W.view().power==true
end
function G.depart(call)
local v=H.v
if v.start>=0 or O==nil then return false end
v.start=J()
v.frames=call and O.call or O.frames
ab()
return true
end
local function X()
local out={}
if OF.horde==nil then return out end
for _,e in ipairs(OF.horde.roster())do
local m=gMarioStates[e.localIndex]
if m~=nil and m.pos~=nil and OF.horde.targetable(e.localIndex)then
out[#out+1]={li=e.localIndex,x=m.pos.x,y=m.pos.y,z=m.pos.z}
end
end
return out
end
G.standing=X
function G.host_frame()
local now=J()
local v=H.v
if v.start>=0 and now-v.start>=(O.doors+v.frames+G.DOOR_OPEN_FRAMES)then
v.station,v.start,v.frames=1-v.station,-1,0
H.inside,H.quiet={},true
ab()
end
if v.gust<0 or now>v.gust+G.GUST_FRAMES+30 then
v.gust=now+G.GUST_MIN+az(G.GUST_MAX-G.GUST_MIN)
v.way=az(#G.GUST_WAYS)+1
ab()
end
if now-H.scanAt<G.SCAN_EVERY and now>=H.scanAt then return end
H.scanAt=now
local aV,aW,_,at,moving=G.cabin_at(v,now)
local list=X()
for _,p in ipairs(list)do
if moving and G.in_cabin(aV,aW,p.x,p.y,p.z)then
H.seen[v.station==0 and"summit"or"valley"]=now
else
H.seen[G.island_of(p.x,p.y,p.z)]=now
end
end
if v.start<0 and at~=nil then
local inside={}
local fresh=false
for _,p in ipairs(list)do
if G.in_cabin(aV,aW,p.x,p.y,p.z)then
inside[p.li]=true
if not H.inside[p.li]then fresh=true end
end
end
H.inside=inside
if H.quiet then
H.quiet=false
elseif fresh and U()then
G.depart(false)
end
end
end
function G.no_walk(x,y,z)
if O==nil then return false end
for _,pit in ipairs(O.pits)do
if x>=pit[1]and x<=pit[2]and z>=pit[3]and z<=pit[4]then return true end
end
return false
end
function G.island_far(x,y,z)
if not OF.gamemodes.room_hand()then return false end
local aP=H.seen[G.island_of(x,y,z)]or 0
return J()-aP>G.ISLAND_EMPTY
end
local function R()
local w,d,h=O.cabin[1]/2+20,O.cabin[2]/2+15,O.cabin[3]
local aw=250
return{
{-w,w,-46,0,-d,d},
{-w,w,0,h,d-30,d},
{-w,-w+30,0,h,-d,d-30},
{w-30,w,0,h,-d,d-30},
{-w+30,-aw,0,h,-d,-d+30},
{aw,w-30,0,h,-d,-d+30},
{-aw,aw,420,h,-d,-d+30},
{-w,w,h,h+30,-d,d},
}
end
G.cabin_parts=R
local V={built=false,parts={},leaves={},gates={},gateSolids={},cabin=nil,wheel=nil,
cable=nil,spin=0,lastX=nil,lastY=nil,rode=false,warned=-1,hummed=0,text=nil,
view=G.unpack(nil),api=nil}
G.view_state=V
function G.view()
local text=gGlobalSyncTable[G.STATE_KEY]
if text~=V.text then
V.text=text
V.view=G.unpack(text)
end
return V.view
end
local function ai(o)
o.oFlags=(o.oFlags or 0)|(OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)|(OBJ_FLAG_COMPUTE_DIST_TO_MARIO or 0)
o.collisionData=at_load("smlua_collision_util_get","of_ak_box_col")
o.oCollisionDistance=2500
o.oIntangibleTimer=-1
end
local function aj(o)
if o.oAction~=0 then return end
OF.util.optional("obj_build_transform_from_pos_and_angle",nil,o,0x06,0x12)
OF.util.optional("load_object_collision_model",nil)
end
if type(hook_behavior)=="function"then
G.MOVER_BHV=hook_behavior(nil,OBJ_LIST_SURFACE,false,ai,aj,"of hz rimeholt cabin")
end
local function T(x0,x1,y0,y1,z0,z1)
if G.MOVER_BHV==nil or OF.slots==nil then return nil end
local o=OF.slots.spawn_non_sync(G.MOVER_BHV,E_MODEL_NONE or 0,(x0+x1)/2,y0,(z0+z1)/2,
function(o)o.oAction=0 end)
if o~=nil then
OF.util.optional("obj_scale_xyz",nil,o,(x1-x0)/200,(y1-y0)/200,(z1-z0)/200)
end
return o
end
local function P(o)
if OF.util~=nil and type(OF.util.owns)=="function"then return OF.util.owns(o)end
return o~=nil and o.activeFlags~=nil and o.activeFlags~=0
end
local function ah(o,x,y,z)
if not P(o)then return end
local vx,vy,vz=x-o.oPosX,y-o.oPosY,z-o.oPosZ
if vx*vx+vy*vy+vz*vz>150*150 then vx,vy,vz=0,0,0 end
o.oVelX,o.oVelY,o.oVelZ=vx,vy,vz
o.oPosX,o.oPosY,o.oPosZ=x,y,z
end
local function build(api)
if O==nil or V.built then return end
V.built,V.api=true,api
local x,y=G.path_at(0)
for i,p in ipairs(R())do
V.parts[i]={o=T(x+p[1],x+p[2],y+p[3],y+p[4],O.z+p[5],O.z+p[6]),p=p}
end
for aQ=1,2 do
V.leaves[aQ]={o=T(-125,125,0,O.cabin[3],-6,6),
pic=api.spawn(G.MODELS.door,x,y,O.z)}
end
V.cabin=api.spawn(G.MODELS.cabin,x,y,O.z)
for i,gt in ipairs(O.gates)do
local gx=(gt[1]+gt[2])/2
V.gates[i]=api.spawn(G.MODELS.gate,gx,gt[5],(gt[3]+gt[4])/2)
api.put(V.gates[i],gx,gt[5],(gt[3]+gt[4])/2,0,0,0,G.SCALE)
V.gateSolids[i]=nil
end
local wh=O.wheel
V.wheel=api.spawn(G.MODELS.wheel,wh[1],wh[2],wh[3])
V.cable=api.spawn(G.MODELS.cable,0,0,0)
api.put(V.cable,0,0,0,0,0,0,G.SCALE)
end
local function clear()
for _,part in ipairs(V.parts)do
if P(part.o)then OF.util.optional("obj_mark_for_deletion",nil,part.o)end
end
for _,aA in ipairs(V.leaves)do
if P(aA.o)then OF.util.optional("obj_mark_for_deletion",nil,aA.o)end
end
for i=1,2 do
if P(V.gateSolids[i])then OF.util.optional("obj_mark_for_deletion",nil,V.gateSolids[i])end
end
V.parts,V.leaves,V.gates,V.gateSolids={},{},{},{}
V.cabin,V.wheel,V.cable,V.built,V.rode=nil,nil,nil,false,false
end
local function ak(at,api)
for i,ay in ipairs(O.gates)do
local av=at~=i-1
if av and not P(V.gateSolids[i])then
V.gateSolids[i]=api.solid(ay[1],ay[2],ay[5],ay[5]+900,ay[3],ay[4])
elseif not av and P(V.gateSolids[i])then
OF.util.optional("obj_mark_for_deletion",nil,V.gateSolids[i])
V.gateSolids[i]=nil
end
api.show(V.gates[i],av)
end
end
function G.rides(was,moving,open,inside)
if moving and inside then return true end
if not moving and(open or 0)>=1 then return false end
return was==true
end
local function aB(m,aX,aY,moving,v)
local p=m.pos
local here=nil
if moving and V.rode and not G.in_cabin(aX,aY,p.x,p.y,p.z)then
here={aX,aY+10,O.z}
end
if here==nil then
for i,pit in ipairs(O.pits)do
if p.x>=pit[1]and p.x<=pit[2]and p.z>=pit[3]and p.z<=pit[4]and p.y<pit[5]+120 then
local aI=O.gates[i]
here={(aI[1]+aI[2])/2,aI[5],aI[3]-200}
end
end
end
if here==nil and not moving then
local I=D.islands
local aa=p.x>I.summit[1]-400
local aC=aa and O.gates[2][5]or O.gates[1][5]
local aJ=aa and p.z>560
if p.y<aC-450 and not aJ then
local aK=O.gates[aa and 2 or 1]
here={(aK[1]+aK[2])/2,aK[5],aK[3]-200}
end
end
if here~=nil then
p.x,p.y,p.z=here[1],here[2],here[3]
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
end
end
local function wind(m,v,now)
if v.gust<0 then return end
local p=m.pos
local aZ=G.WINDY
local aD=p.x>=aZ[1]and p.x<=aZ[2]and p.z>=aZ[3]and p.z<=aZ[4]and p.y>D.islands.summit_y
if not aD then return end
if now>=v.gust-G.GUST_WARN and now<v.gust and V.warned~=v.gust then
V.warned=v.gust
if OF.horde~=nil then OF.horde.sound(SOUND_ENV_WIND2 or SOUND_ENV_WIND1 or 0)end
end
local k=now-v.gust
local step=math.max(1,math.min(6,now-(V.windAt or now-1)))
V.windAt=now
if k>=0 and k<G.GUST_FRAMES then
local aE=G.GUST_PUSH*1.5*math.sin(math.pi*k/G.GUST_FRAMES)*step
local way=G.GUST_WAYS[v.way]
p.x=p.x+way[1]*aE
p.z=p.z+way[2]*aE
end
end
G.wind=wind
function G.gusting(now)
local v=G.view()
now=now or J()
return v.gust>=0 and now>=v.gust-G.GUST_WARN and now<v.gust+G.GUST_FRAMES
end
local function frame(aF,aq,spin,speed)
if O==nil or not V.built then return end
local api=V.api
local v=G.view()
local now=J()
local cx,cy,open,at,moving=G.cabin_at(v,now)
for _,part in ipairs(V.parts)do
local p=part.p
ah(part.o,cx+(p[1]+p[2])/2,cy+p[3],O.z+(p[5]+p[6])/2)
end
local d=O.cabin[2]/2+15
local aL=240*math.max(0,math.min(1,open))
for aR,aG in ipairs(V.leaves)do
local sx=aR==1 and-1 or 1
local lx=cx+sx*(125+aL)
ah(aG.o,lx,cy,O.z-d-9)
api.put(aG.pic,lx,cy,O.z-d-9,0,0,0,G.SCALE)
end
api.put(V.cabin,cx,cy,O.z,0,0,0,G.SCALE)
ak(at,api)
local turn=(speed or 0)*0.35+(moving and 180 or 0)*(aF~=nil and aF.power and 1 or 0)
V.spin=(V.spin+turn)%0x10000
local aS=O.wheel
api.put(V.wheel,aS[1],aS[2],aS[3],0,0,math.floor(V.spin),G.SCALE)
if moving and aq-V.hummed>=60 and P(V.cabin)then
V.hummed=aq
OF.gamemodes.round_sound_from(V.cabin,SOUND_ENV_ELEVATOR1 or SOUND_GENERAL_ELEVATOR_MOVE)
end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
V.rode=G.rides(V.rode,moving,open,G.in_cabin(cx,cy,m.pos.x,m.pos.y,m.pos.z))
aB(m,cx,cy,moving,v)
wind(m,v,now)
end
local function uses(add)
if O==nil then return end
for i,aM in ipairs(O.gates)do
local a1,gy,gz=(aM[1]+aM[2])/2,aM[5],aM[3]-150
add({key="rh_call_"..i,x=a1,y=gy,z=gz,reach=320,
shows=function()
local _,_,_,at,moving=G.cabin_at(G.view(),J())
return at~=i-1 or moving
end,
prompt=function()
if not(OF.hzworld.view().power)then return OF.lang.t("The gondola needs the power")end
local v=G.view()
if v.start>=0 then return OF.lang.t("The gondola is on its way")end
return OF.lang.t("Y - call the gondola")
end,
use=function(gi)
if not U()then return false,"The gondola needs the power."end
local v=H.v
if v.start>=0 then return false,"The gondola is on its way."end
if v.station==i-1 then return false,"It is here."end
return G.depart(true)
end})
end
add({key="rh_ride",x=0,y=-10000,z=0,reach=260,
shows=function()
local v=G.view()
local a2,a3,_,at=G.cabin_at(v,J())
local m=gMarioStates[0]
return v.start<0 and at~=nil and m~=nil and G.in_cabin(a2,a3,m.pos.x,m.pos.y,m.pos.z)
end,
prompt=function()
if not(OF.hzworld.view().power)then return OF.lang.t("The gondola needs the power")end
return OF.lang.t("Y - ride the gondola")
end,
use=function(a8)
if not U()then return false,"The gondola needs the power."end
return G.depart(false)
end})
end
local function al()
local ax=OF.horde~=nil and OF.horde.USES~=nil and OF.horde.USES["rh_ride"]or nil
if ax==nil then return end
local a4,a5=G.cabin_at(G.view(),J())
ax.x,ax.y,ax.z=a4,a5,O.z
end
function N.hand_save()
return{v=H.v,seen=H.seen,roll=H.roll,inside=H.inside,scanAt=H.scanAt}
end
function N.hand_load(t)
if type(t.v)=="table"then H.v=t.v end
H.seen=t.seen or H.seen
H.roll,H.inside,H.scanAt,H.text=t.roll or H.roll,t.inside or{},t.scanAt or 0,nil
return true
end
local function am()
if O==nil then return end
G.host_frame()
end
local function ao()
if OF.util.is_host()and gGlobalSyncTable[G.STATE_KEY]~=nil then OF.util.publish(G.STATE_KEY,nil)end
H.text,H.v,H.inside=nil,G.unpack(nil),{}
H.seen={valley=J(),summit=J()}
clear()
end
local function ap()
local s=gLakituState
local y=(s~=nil and s.pos~=nil)and s.pos.y or(gMarioStates[0]~=nil and gMarioStates[0].pos.y or 0)
if D~=nil and D.islands~=nil and y>D.islands.summit_y then return"blizzard"end
return"snow"
end
N.world={
own_rotor=true,
build=build,
clear=clear,
frame=function(aT,aH,spin,speed)
al()
frame(aT,aH,spin,speed)
end,
host_frame=am,
uses=uses,
stand_down=ao,
weather_at=ap,
island_far=G.island_far,
no_walk=G.no_walk,
}
function G.counts()
local up,down,ae=0,0,0
local v=G.view()
local a6,a7,_,_,moving=G.cabin_at(v,J())
for _,p in ipairs(X())do
if moving and G.in_cabin(a6,a7,p.x,p.y,p.z)then ae=ae+1
elseif G.island_of(p.x,p.y,p.z)=="summit"then up=up+1
else down=down+1 end
end
return up,down,ae
end
if OF.horde~=nil and OF.horde.HUD_PARTS~=nil then
table.insert(OF.horde.HUD_PARTS,function(aO,sw,sh)
local W=OF.hzworld
if W==nil or D==nil or W.KEY~=D.key or not W.standing()or not W.live()then return end
local up,down,ag=G.counts()
if(up>0 and down>0)or ag>0 then
local text=OF.lang.fill("Summit @ - Valley @",up,down)
if ag>0 then text=text.."  "..OF.lang.fill("(@ riding)",ag)end
aO.text_centred(text,sw/2,74,"caption","accent",230)
end
local m=gMarioStates[0]
if m~=nil and m.pos~=nil and G.gusting()and m.pos.y>D.islands.summit_y then
local a_=G.WINDY
if m.pos.x>=a_[1]and m.pos.x<=a_[2]and m.pos.z>=a_[3]and m.pos.z<=a_[4]then
aO.text_centred(OF.lang.t("A gust!"),sw/2,sh*0.3,"body","bad",220)
end
end
end)
end
function N.ready()
return N.DATA~=nil and N.world~=nil
end
