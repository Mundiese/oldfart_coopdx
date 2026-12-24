local aF=OF.bind("find_water_level")
OF=OF or{}
OF.lostlakitu=OF.lostlakitu or{}
local G=OF.lostlakitu
local K={}
G.K=K
K.KEY="lostlakitu"
K.ROLE="player"
K.STATE="ofM_LlS"
K.BOOK="ofM_LlBook"
K.ANSWER="ofM_LlR"
K.PACKET_PLACE,K.PACKET_GUESS="llplace","llguess"
K.INTRO=3
K.REVEAL=9
K.RUSH=15
K.GRACE=1
K.LOOK_TIMES={normal=60,short=30,long=120}
K.PLACE_COUNTS={five=5,three=3,eight=8}
K.MOST,K.FULL,K.SPREAD,K.SHARP=5000,150,0.03,1.7
K.RUN_PER_S=32*30
function G.run_seconds(d)
return string.format("%.1f",(tonumber(d)or 0)/K.RUN_PER_S)
end
K.D_LEAST=4000
K.OPEN_SKY=1200
K.APART,K.FROM_SPAWN,K.JITTER=1500,800,250
K.SPOTS_ASKED=32
K.EYE=160
K.PITCH_LOW,K.PITCH_HIGH=-35,50
K.FOVS={45,28,16}
K.TURN=0x240
K.TILT=2.2
K.DRAG_YAW,K.DRAG_TILT=22,0.11
K.RAY=3000
K.OPEN_LOOK,K.OPEN_SOME,K.OPEN_DIRS,K.TREE_NEAR,K.TREE_R=1500,700,4,350,180
K.WANDER=1200
K.RISE,K.RISE_BACK=3000,1400
K.MAP_ZOOMS={0.8,1.4,2.4,4}
K.CURSOR_PX=9
K.PIN_AGAIN=18
K.CODE="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
K.OFFSET=16384
K.HIDE_BITS={
HUD_DISPLAY_FLAG_LIVES or 0x0001,HUD_DISPLAY_FLAG_COIN_COUNT or 0x0002,
HUD_DISPLAY_FLAG_STAR_COUNT or 0x0004,HUD_DISPLAY_FLAG_CAMERA_AND_POWER or 0x0008,
HUD_DISPLAY_FLAG_KEYS or 0x0010,HUD_DISPLAY_FLAG_TIMER or 0x0040,
HUD_DISPLAY_FLAG_CAMERA or 0x0080,HUD_DISPLAY_FLAG_POWER or 0x0100,
}
local ad={
look={pad="STICK",mouse="left",key="Move"},
zoom={pad="L+R",padText="L/R",mouse="scroll",key="L+R"},
map={pad="Y",key="Y"},
pin={pad="A",mouse="left",key="Jump"},
guess={pad="Z",key="Crouch"},
close={pad="B",key="Punch"},
cursor={pad="STICK",key="Move"},
pan={pad="STICK",mouse="right",key="Move"},
}
G.KEYS=ad
local function U()return OF.gamemodes.since_start()or 0 end
local function ai()return OF.util.optional("get_global_timer",0)or 0 end
local function R()
local dX=gNetworkPlayers[0]
return dX~=nil and dX.globalIndex or nil
end
local function aB(g)
local li=OF.util.local_from_global(g)
local dY=li~=nil and gNetworkPlayers[li]or nil
return dY~=nil and dY.name or"?"
end
G.name_of=aB
local function ae()
local c4=OF.gamemodes.current()
return c4~=nil and c4.key==K.KEY and OF.gamemodes.state()==OF.gamemodes.ACTIVE
end
local function T(eJ)return OF.gamemodes.role(eJ or 0)==K.ROLE end
local function opt(name)return OF.gamemodes.option_now(name)end
local function X()return K.LOOK_TIMES[opt("time")or"normal"]or 60 end
local function bf()return K.PLACE_COUNTS[opt("places")or"five"]or 5 end
local function O()return opt("view")or"look"end
local function cl()return(opt("rush")or"on")=="on"end
G.look_seconds,G.place_count,G.view_kind=X,bf,O
function G.points(d,D)
if type(d)~="number"then return 0 end
if d<=K.FULL then return K.MOST end
D=math.max(K.D_LEAST,tonumber(D)or K.D_LEAST)
local f=(d-K.FULL)/D/K.SPREAD
return math.floor(K.MOST*math.exp(-(f^K.SHARP))+0.5)
end
function G.distance(eK,eM,x,z)
return math.sqrt((eK-x)^2+(eM-z)^2)
end
local function aT(v,n)
v=math.max(0,math.min(64^n-1,math.floor(v+0.5)))
local out={}
for i=n,1,-1 do
local d=math.floor(v/64^(i-1))%64
out[#out+1]=string.sub(K.CODE,d+1,d+1)
end
return table.concat(out)
end
local function aU(text,at,n)
local v=0
for i=0,n-1 do
local d=string.find(K.CODE,string.sub(text,at+i,at+i),1,true)
if d==nil then return nil end
v=v*64+(d-1)
end
return v
end
G.enc,G.dec=aT,aU
function G.pack(s)
local guessed={}
for g in pairs(s.guessed or{})do guessed[#guessed+1]=tostring(g)end
table.sort(guessed)
return table.concat({s.phase or"-",tostring(s.n or 0),tostring(s.of or 0),
string.format("%.0f",s.deadline or 0),s.rush and"1"or"0",table.concat(guessed,","),
s.best or"",s.first~=nil and tostring(s.first)or""},";")
end
function G.unpack(text)
if type(text)~="string"or text==""then return nil end
local f={}
for part in string.gmatch(text..";","([^;]*);")do f[#f+1]=part end
if#f<8 then return nil end
local s={phase=f[1],n=tonumber(f[2])or 0,of=tonumber(f[3])or 0,
deadline=tonumber(f[4])or 0,rush=f[5]=="1",guessed={},count=0,best=f[7],
first=tonumber(f[8])}
for x in string.gmatch(f[6],"[^,]+")do
local g=tonumber(x)
if g~=nil then s.guessed[g]=true;s.count=s.count+1 end
end
return s
end
local cache={text=nil,s=nil}
function G.state()
local text=gGlobalSyncTable[K.STATE]
if cache.text~=text then cache={text=text,s=G.unpack(text)}end
return cache.s
end
function G.pack_reveal(n,x,z,dr)
local out={aT(n,1),aT(x+K.OFFSET,3),aT(z+K.OFFSET,3)}
for _,p in ipairs(dr)do
out[#out+1]=aT(p.g,1)..aT(p.x+K.OFFSET,3)..aT(p.z+K.OFFSET,3)..aT(p.pts,3)
end
return table.concat(out)
end
function G.unpack_reveal(text)
if type(text)~="string"or#text<7 then return nil end
local r={n=aU(text,1,1),x=(aU(text,2,3)or 0)-K.OFFSET,z=(aU(text,5,3)or 0)-K.OFFSET,
pins={}}
local at=8
while at+9<=#text do
local g,x,z,c5=aU(text,at,1),aU(text,at+1,3),aU(text,at+4,3),aU(text,at+7,3)
if g==nil or x==nil or z==nil or c5==nil then break end
r.pins[#r.pins+1]={g=g,x=x-K.OFFSET,z=z-K.OFFSET,pts=c5}
at=at+10
end
return r
end
local aM={text=nil,r=nil}
function G.answer()
local text=gGlobalSyncTable[K.ANSWER]
if aM.text~=text then aM={text=text,r=G.unpack_reveal(text)}end
return aM.r
end
function G.book_get(text,g)
if type(text)~="string"then return 0 end
local v=string.match(","..text,","..tostring(g)..":(%-?%d+)")
return tonumber(v)or 0
end
local function aj(g)return G.book_get(gGlobalSyncTable[K.BOOK],g)end
local M={key=nil,s=nil,ready=false,phase=nil,at=0,water={},runs=nil,n=0}
G.M=M
local function cm()
local dt=gNetworkPlayers[0]
if dt==nil then return nil end
return string.format("%.0f:%.0f",dt.currLevelNum or 0,dt.currAreaIndex or 0)
end
function G.map_forget()
M.key,M.s,M.ready,M.phase,M.at,M.water,M.runs,M.n=nil,nil,false,nil,0,{},nil,0
M.lite,M.liteN=nil,0
end
K.EDGE,K.WATER=6,7
local function N()
return(OF.markers~=nil and OF.markers.MAP~=nil and OF.markers.MAP.CELL)or 160
end
G.cell=N
local function a3(du,eN,cn)
local out,n={},0
local open={}
for j=0,eN-1 do
local a4={}
local al,from=0,0
for i=0,du do
local c=i<du and cn(j*du+i+1)or 0
if c~=al then
if al~=0 then
local key=from*65536+(i-1)*8+al
local at=open[key]
if at~=nil then
out[at+2]=j
else
out[n+1],out[n+2],out[n+3],out[n+4],out[n+5]=j,j,from,i-1,al
at=n
n=n+5
end
a4[key]=at
end
al,from=c,i
end
end
open=a4
end
return out,n
end
local function bp()
local s=M.s
local nx,ny,H,E=s.nx,s.ny,s.h,s.e or{}
local hs={}
for b3=1,nx*ny do
if H[b3]and not E[b3]and not M.water[b3]then hs[#hs+1]=H[b3]end
end
table.sort(hs)
M.yRef=hs[math.max(1,math.floor(#hs/2))]or 0
local cv={}
for b=1,4 do cv[b]=hs[math.max(1,math.floor(#hs*b/5))]or 0 end
local function band(h)
local out=1
for b=1,4 do if h>cv[b]then out=b+1 end end
return out
end
M.runs,M.n=a3(nx,ny,function(cw)
local h=H[cw]
if not h then return 0 end
if M.water[cw]then return K.WATER end
if E[cw]then return K.EDGE end
return band(h)
end)
M.lite,M.liteN=a3(nx,ny,function(c6)
local h=H[c6]
if not h then return 0 end
if M.water[c6]then return K.WATER end
return band(h)
end)
M.minX,M.minZ=s.minI*N(),s.minJ*N()
M.w,M.h=nx*N(),ny*N()
M.diag=math.sqrt(M.w*M.w+M.h*M.h)
M.ready=true
end
function G.map_step()
local key=cm()
if key==nil or not OF.util.asks(OF.markers,"survey")then return false end
if M.key~=key then
G.map_forget()
M.key=key
M.s=OF.markers.survey(key)
M.phase="floors"
end
if M.ready then return true end
if M.phase=="floors"then
if OF.markers.survey_step(M.s)then
if M.s.nx==nil then
M.ready,M.runs,M.n,M.lite,M.liteN,M.diag=true,{},0,{},0,0
return true
end
M.phase,M.at="water",0
end
return false
end
local s=M.s
local total=s.nx*s.ny
local C=N()
local budget=500
while budget>0 and M.at<total do
local c7=M.at+1
local h=s.h[c7]
if h then
local i,j=M.at%s.nx,math.floor(M.at/s.nx)
local x,z=(s.minI+i+0.5)*C,(s.minJ+j+0.5)*C
local w=aF(x,z)
if type(w)=="number"and w>h+40 and w>-10000 then M.water[c7]=true end
budget=budget-1
end
M.at=M.at+1
end
if M.at>=total then bp()end
return M.ready
end
local H={s=nil}
G.H=H
local function bR(n)
return math.random(0,math.max(1,n)-1)
end
local function ak()
if H.s~=nil then OF.util.publish(K.STATE,G.pack(H.s))end
end
local function am()
local parts={}
for g,p in pairs(H.book or{})do parts[#parts+1]=string.format("%.0f:%.0f",g,p)end
table.sort(parts)
OF.util.publish(K.BOOK,table.concat(parts,","))
end
local function aN(bq)
local a=math.random()*2*math.pi
local r=math.random()*K.JITTER
local x,z=bq.x+math.sin(a)*r,bq.z+math.cos(a)*r
local h=OF.util.optional("find_floor_height",-11000,x,bq.y+200,z)
if type(h)~="number"or h<=-10000 or math.abs(h-bq.y)>120 then return nil end
local w=OF.util.optional("find_water_level",nil,x,z)
if type(w)=="number"and w>h+40 and w>-10000 then return nil end
return{x=x,y=h,z=z}
end
local function br(x,y,z,yaw,cN)
local dv,sz=math.sin(yaw*math.pi/0x8000),math.cos(yaw*math.pi/0x8000)
local open=K.RAY
local c8=OF.util.binding("collision_find_surface_on_ray")
if c8~=nil then
local ok,a5=pcall(c8,x,y,z,dv*K.RAY,0,sz*K.RAY)
if ok and a5~=nil and a5.surface~=nil and a5.hitPos~=nil then
open=G.distance(a5.hitPos.x,a5.hitPos.z,x,z)
end
end
for _,t in ipairs(cN or{})do
local dZ,d_=t.x-x,t.z-z
local bs=dZ*dv+d_*sz
if bs>0 and bs<open and math.abs(dZ*sz-d_*dv)<K.TREE_R then open=bs end
end
return open
end
local function ao()
local out={}
if type(id_bhvTree)~="number"then return out end
local o=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvTree)
while o~=nil and#out<200 do
out[#out+1]={x=o.oPosX,z=o.oPosZ}
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)
end
return out
end
G.course_trees=ao
function G.view_of(at,b4,cO)
local list,some={},0
local base=bR(0x10000)
for k=0,7 do
local yaw=(base+k*0x2000)%0x10000
local open=br(at.x,at.y+K.EYE,at.z,yaw,b4)
if open>=K.OPEN_SOME then some=some+1 end
list[#list+1]={yaw=yaw,open=open}
end
table.sort(list,function(a,b)return a.open>b.open end)
for _,t in ipairs(b4 or{})do
if G.distance(t.x,t.z,at.x,at.z)<K.TREE_NEAR then return list,false end
end
local good=list[1].open>=K.OPEN_LOOK and(cO or some>=K.OPEN_DIRS)
return list,good
end
local function bg(dw,fixed,list)
list=list or G.view_of(dw,ao())
if fixed then return list[1].yaw end
local n=1
while n<3 and list[n+1]~=nil and list[n+1].open>=K.OPEN_LOOK do n=n+1 end
return list[bR(n)+1].yaw
end
function G.choose_places(want,spawn)
local dA=gNetworkPlayers[0]
if dA==nil or not OF.util.asks(OF.gamemodes,"derived_spots")then return nil end
local spots=OF.gamemodes.derived_spots({level=dA.currLevelNum,area=dA.currAreaIndex},
K.SPOTS_ASKED)
if type(spots)~="table"or#spots==0 then return nil end
local P={}
for _,dB in ipairs(spots)do P[#P+1]={x=dB.x,y=dB.y,z=dB.z}end
for i=#P,2,-1 do
local j=bR(i)+1
P[i],P[j]=P[j],P[i]
end
local open,a6={},{}
for _,co in ipairs(P)do
local cz=OF.util.optional("find_ceil_height",nil,co.x,co.y+80,co.z)
if type(cz)~="number"or cz>co.y+K.OPEN_SKY then
open[#open+1]=co
else
a6[#a6+1]=co
end
end
if#open>=want then
P=open
else
P=open
for _,eO in ipairs(a6)do P[#P+1]=eO end
end
local chosen={}
local bt,away=K.APART,K.FROM_SPAWN
local b5=ao()
for pass=1,8 do
for _,sp in ipairs(P)do
if#chosen>=want then break end
local ok=not sp.used
if ok and spawn~=nil and G.distance(sp.x,sp.z,spawn.x,spawn.z)<away then ok=false end
if ok then
for _,c in ipairs(chosen)do
if G.distance(sp.x,sp.z,c.x,c.z)<bt then ok=false break end
end
end
if ok then
local b6=pass>5
if sp.view==nil or(b6 and not sp.viewOk)then
sp.at,sp.view,sp.viewOk=nil,nil,false
for _,at in ipairs({aN(sp),{x=sp.x,y=sp.y,z=sp.z}})do
local list,good=G.view_of(at,b5,b6)
if good then sp.at,sp.view,sp.viewOk=at,list,true break end
sp.view=sp.view or list
end
end
ok=sp.viewOk
end
if ok then
sp.used=true
chosen[#chosen+1]=sp
end
end
if#chosen>=want then break end
bt,away=bt*0.7,away*0.6
end
local k=1
while#chosen<want and#P>0 do
chosen[#chosen+1]=P[(k-1)%#P+1]
k=k+1
end
local out={}
local fixed=O()=="fixed"
for i,bS in ipairs(chosen)do
local at=bS.at or aN(bS)or{x=bS.x,y=bS.y,z=bS.z}
out[i]={x=math.floor(at.x+0.5),y=math.floor(at.y+0.5),z=math.floor(at.z+0.5),
yaw=bg(at,fixed,bS.at~=nil and bS.view or G.view_of(at,b5))}
end
return out
end
function G.course_size()
if M.ready and(M.diag or 0)>0 then return M.diag end
local bu,bT,bU,bV=nil,nil,nil,nil
for _,p in ipairs(H.places or{})do
bu,bT=math.min(bu or p.x,p.x),math.max(bT or p.x,p.x)
bU,bV=math.min(bU or p.z,p.z),math.max(bV or p.z,p.z)
end
if bu==nil then return K.D_LEAST end
return G.distance(bu,bU,bT,bV)+4000
end
function G.deal_place(d0,n)
if not OF.util.is_host()then return end
local p=H.places~=nil and H.places[n]or nil
if p==nil then return end
local b7=gNetworkPlayers[0]
local lv,ar=b7~=nil and b7.currLevelNum or 0,b7~=nil and b7.currAreaIndex or 1
if H.room~=nil and OF.gamemodes.room_by_lead()then lv,ar=H.room.lv,H.room.ar end
local data={ofp=K.PACKET_PLACE,n=n,x=p.x,y=p.y,z=p.z,yaw=p.yaw,lv=lv,ar=ar}
local function one(i)
if i==0 then G.hear_place(data)return end
OF.util.send_to_player(i,OF.packet_stamp({ofp=data.ofp,n=data.n,x=data.x,y=data.y,
z=data.z,yaw=data.yaw,lv=data.lv,ar=data.ar}))
end
if d0~=nil then one(d0)return end
for _,entry in ipairs(OF.util.connected_players())do one(entry.localIndex)end
end
local function av()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do
local g=entry.np.globalIndex
if(H.missed[g]or 0)<2 then list[#list+1]=g end
end
return list
end
G.waited_for=av
function G.host_next_place()
local s=H.s
s.n=s.n+1
if s.n>s.of then
G.host_finish()
return
end
s.phase="I"
s.deadline=U()+K.INTRO
s.rush,s.first=false,nil
s.guessed={}
H.guesses={}
OF.util.publish(K.ANSWER,nil)
ak()
G.deal_place(nil,s.n)
end
function G.host_look()
local s=H.s
s.phase="L"
s.deadline=U()+X()
ak()
end
function G.host_guess(g,n,x,z)
local s=H.s
if s==nil or s.phase~="L"or n~=s.n or H.guesses[g]~=nil then return false end
local d1=OF.util.local_from_global(g)
if d1==nil or not T(d1)then return false end
if U()>s.deadline+K.GRACE then return false end
H.guesses[g]={x=math.floor(x+0.5),z=math.floor(z+0.5)}
s.guessed[g]=true
H.missed[g]=0
if cl()and not s.rush and s.deadline-U()>K.RUSH then
s.rush,s.first=true,g
s.deadline=U()+K.RUSH
end
ak()
return true
end
function G.host_reveal()
local s=H.s
local p=H.places[s.n]
local D=G.course_size()
H.lastD=D
local bw={}
for _,g in ipairs(av())do
if H.guesses[g]==nil then H.missed[g]=(H.missed[g]or 0)+1 end
end
for g,aY in pairs(H.guesses)do
local d=G.distance(aY.x,aY.z,p.x,p.z)
local c9=G.points(d,D)
H.book[g]=(H.book[g]or 0)+c9
bw[#bw+1]={g=g,x=aY.x,z=aY.z,pts=c9}
if H.best==nil or d<H.best.d then H.best={g=g,d=d,n=s.n}end
end
table.sort(bw,function(a,b)return a.pts>b.pts or(a.pts==b.pts and a.g<b.g)end)
if H.best~=nil then s.best=string.format("%.0f:%.0f:%.0f",H.best.g,H.best.d,H.best.n)end
s.phase="R"
s.deadline=U()+K.REVEAL
am()
OF.util.publish(K.ANSWER,G.pack_reveal(s.n,p.x,p.z,bw))
ak()
end
function G.host_finish()
local s=H.s
s.phase="-"
ak()
local best,names=OF.gamemodes.best_of(OF.gamemodes.with_role(K.ROLE),function(entry)
return aj(entry.np.globalIndex)
end)
if best==nil or best<=0 then
OF.gamemodes.finish("Lakitu stays lost - nobody found him.")
elseif#names>1 then
OF.gamemodes.finish("Lakitu is found - a draw at @ points.",nil,best)
else
OF.gamemodes.finish("@ found Lakitu best - @ points.",names[1],names[1],best)
end
end
OF.packet_kind(K.PACKET_GUESS,{round=true,fields={g="gi",n="int",x="int",z="int"}},
function(data)
if not OF.util.is_host()or OF.gamemodes.current()~=G.mode then return end
local _,a7=OF.util.asked_by(data)
if a7==nil or a7~=data.g then return end
G.host_guess(a7,data.n,data.x,data.z)
end)
OF.packet_kind(K.PACKET_PLACE,{round=true,fields={n="int",x="int",y="int",z="int",
yaw="int",lv="int",ar="int"}},function(data)
if OF.gamemodes.current()~=G.mode or not OF.util.from_host(data)then return end
G.hear_place(data)
end)
local S={
place=nil,yaw=0,pitch=0,fov=1,mapOpen=false,pin=nil,sent=nil,cur=nil,
zoom=1,viewX=nil,viewZ=nil,mouseWas=0,dragFrom=nil,panFrom=nil,mouseOn=false,
cam=false,lens=false,hidden=false,dpad=false,lastN=-1,saidN=-1,bannerN=-1,
revealAt=nil,mapBox=nil,miniBox=nil,guessBox=nil,lastPad=0,
}
G.S=S
function G.hear_place(data)
S.place={n=data.n,x=data.x,y=data.y,z=data.z,yaw=data.yaw,lv=data.lv,ar=data.ar}
S.yaw,S.pitch,S.fov=data.yaw,O()=="fixed"and-4 or 0,1
S.pin,S.sent,S.mapOpen,S.cur=nil,nil,false,nil
S.zoom,S.viewX,S.viewZ=1,nil,nil
S.dragFrom,S.panFrom=nil,nil
end
local function aa()
local s=G.state()
if s==nil or S.place==nil or S.pin==nil or S.sent==S.place.n then return end
if s.phase~="L"or s.n~=S.place.n then return end
local g=R()
if g==nil then return end
S.sent=S.place.n
local x,z=math.floor(S.pin.x+0.5),math.floor(S.pin.z+0.5)
if OF.util.is_host()then
G.host_guess(g,S.place.n,x,z)
else
OF.util.send_to_host(OF.packet_stamp({ofp=K.PACKET_GUESS,g=g,n=S.place.n,x=x,z=z}))
end
if OF.sounds~=nil and type(OF.sounds.ui)=="function"then OF.sounds.ui("confirm")end
S.mapOpen=false
end
G.send_guess=aa
local mode={
key="lostlakitu",
ownBody=function(eP)return OF.gamemodes.role(eP)==K.ROLE end,
name="Lost Lakitu",
blurb="Lakitu sends a picture from somewhere in the course - pin the spot on the map",
how="A view from somewhere in the course, and nothing else on the screen.\n"
.."Look round it with the stick (or drag the mouse); L and R zoom.\n"
.."Y opens the map - A or a click pins the spot, Z sends the guess.\n"
.."A pin within a Mario's length scores 5000; a wrong area, next to none.\n"
.."Once the first guess is in, everybody else has 15 seconds.\n"
.."Most points after every place wins.",
aims={[K.ROLE]="Look round, then pin the spot on the map - the nearer, the more points."},
controls={"Stick - look round","R - zoom in","L - zoom out","Y - the map","A - pin the spot",
"Z - send the guess"},
minPlayers=1,
maps={},
mainCourses=true,
vanillaOnly=true,
roomsOut={
{level=LEVEL_CCM,area=2},{level=LEVEL_TTM,area=2},
{level=LEVEL_JRB,area=2},{level=LEVEL_DDD,area=1},
{level=LEVEL_LLL,area=2},{level=LEVEL_SL,area=2},{level=LEVEL_SSL,area=2},
},
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
noNametags=true,
marking={players=false},
enemiesIgnore=true,
inertStarsAndCaps=true,
noDozing=true,
spectate_rules={lobby="board",deadChat="dead",predict=false},
resultsBy="score",
fixedCamera=true,
idleExempt=true,
hearsAll=true,
defaultLimit=380,
music=SEQ_LEVEL_WATER,
teams=false,
options={
{key="places",name="Places",
help="how many places one round shows",
choices={
{key="five",name="five",help="about six minutes"},
{key="three",name="three",help="a quick round"},
{key="eight",name="eight",help="the long tour"},
}},
{key="time",name="Time to guess",
help="how long each place is shown",
choices={
{key="normal",name="60 seconds",help="the usual"},
{key="short",name="30 seconds",help="a quick eye"},
{key="long",name="2 minutes",help="time to study it"},
}},
{key="view",name="View",
help="what you may do at the place",
choices={
{key="look",name="look around",help="turn and zoom, standing still"},
{key="fixed",name="fixed",help="one picture, no turning, no zoom"},
{key="wander",name="wander",help="walk a little way round the spot"},
}},
{key="rush",name="After the first guess",
help="whether the first guess hurries everybody else",
choices={
{key="on",name="15 seconds left",help="the rest hurry"},
{key="off",name="the full time",help="nobody is hurried"},
}},
},
}
G.mode=mode
mode.contract={
syncKeys={"ofM_LlBook","ofM_LlR","ofM_LlS"},
late="play",
leaves=function()end,
death="none",
world="course",
afk=false,
endStats={"Lakitu points","Closest pin"},
controls={
{button="Stick",text="look round (or drag the mouse); on the map: the cursor"},
{button="L + R",text="zoom the view or the map"},
{button="Y",text="open or close the map"},
{button="A",text="pin the spot on the map (or left click)"},
{button="Z",text="send your guess"},
{button="B",text="close the map"},
},
rules="Lakitu sends a view from somewhere in the course. Look round it, open the map and pin "
.."where you think he is, then send the guess - once the first guess is in, everybody else "
.."has 15 seconds. A pin within a Mario's length scores 5000; the further off, the fewer: "
.."the wrong corner of a course scores next to nothing. The map shows the course from "
.."straight above. Most points over every place wins.",
}
function mode.end_stat(key,bx)
local dC=gNetworkPlayers[bx]
if dC==nil then return nil end
if key=="Lakitu points"then return aj(dC.globalIndex)end
if key=="Closest pin"then
local d=S.closest~=nil and S.closest[dC.globalIndex]or nil
if d==nil then return"-"end
return OF.lang.fill("@ s",G.run_seconds(d))
end
return nil
end
function G.round_seconds(places,dD)
return math.floor((places or 5)*(K.INTRO+(dD or 60)+K.REVEAL+1)+15)
end
function mode.setup(players,bj)
H.book,H.missed,H.guesses,H.best,H.places,H.lastD={},{},{},nil,nil,nil
H.measureTries=0
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE)
H.book[entry.np.globalIndex]=0
end
local places=K.PLACE_COUNTS[OF.gamemodes.option_showing(K.KEY,"places")or"five"]or 5
H.s={phase="-",n=0,of=places,deadline=0,rush=false,guessed={},best=""}
OF.util.publish(K.ANSWER,nil)
am()
ak()
H.ownClock=bj==nil or tonumber(bj.limit)==nil
if H.ownClock then
local dE=K.LOOK_TIMES[OF.gamemodes.option_showing(K.KEY,"time")or"normal"]or 60
OF.gamemodes.set_round_clock(G.round_seconds(places,dE))
end
end
function mode.pin()
if OF.util.is_host()and H.s~=nil then
if H.ownClock then OF.gamemodes.set_round_clock(G.round_seconds(H.s.of,X()))end
H.places=nil
H.measureTries=0
H.roomSaid,H.room=nil,nil
local m=gMarioStates[0]
H.spawn=m~=nil and{x=m.pos.x,z=m.pos.z}or nil
end
end
G.LEAD_MOST=24
G.lead={want=nil,places=nil}
mode.leadPin={
keys={},
give=function()return{want=H.s~=nil and H.s.of or nil}end,
given=function(c)G.lead.want=tonumber(c.want)end,
run=function()
local m=gMarioStates[0]
local spawn=m~=nil and{x=m.pos.x,z=m.pos.z}or nil
G.lead.places=G.choose_places(G.lead.want or 5,spawn)
end,
facts=function()
local list,out=G.lead.places,{}
G.lead.places,G.lead.want=nil,nil
local np=gNetworkPlayers[0]
out.lv,out.ar=np~=nil and np.currLevelNum or nil,np~=nil and np.currAreaIndex or nil
if list==nil then
out.none=1
return out
end
for i,p in ipairs(list)do
if i>G.LEAD_MOST then break end
out["p"..i]=string.format("%.0f %.0f %.0f %.0f",p.x,p.y,p.z,math.floor(tonumber(p.yaw)or 0))
end
out.pn=math.min(#list,G.LEAD_MOST)
return out
end,
take=function(f)
if H.s==nil then return end
if H.ownClock then OF.gamemodes.set_round_clock(G.round_seconds(H.s.of,X()))end
H.places,H.measureTries,H.spawn=nil,0,nil
local list={}
for i=1,math.min(tonumber(f.pn)or 0,G.LEAD_MOST)do
local x,y,z,yaw=string.match(tostring(f["p"..i]or""),"^(%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+)$")
if x~=nil then
list[#list+1]={x=tonumber(x),y=tonumber(y),z=tonumber(z),yaw=tonumber(yaw)}
end
end
H.roomSaid=true
H.room=tonumber(f.lv)~=nil and{lv=tonumber(f.lv),ar=tonumber(f.ar)or 1}or nil
if#list>0 then
H.places=list
H.nextAt=U()+1
end
end,
}
local function aO()
if G.top_light~=nil then G.top_light(false)end
S.place,S.pin,S.sent,S.cur,S.mapOpen=nil,nil,nil,nil,false
S.top,S.topLive,S.lastMapBox=nil,false,nil
S.closest,S.closestN={},nil
S.zoom,S.viewX,S.viewZ,S.fov=1,nil,nil,1
S.dragFrom,S.panFrom,S.revealAt=nil,nil,nil
S.lastN,S.saidN,S.bannerN,S.rushN=-1,-1,-1,-1
cache={text=nil,s=nil}
aM={text=nil,r=nil}
end
mode.forget=aO
G.forget=aO
mode.seat={
score="none",
take=function(bz)
local g=OF.gamemodes.global_of(bz)
if g~=nil and H.book~=nil then
H.book[g]=nil
H.missed[g]=nil
if H.guesses~=nil then H.guesses[g]=nil end
end
return nil
end,
}
function mode.on_start()
aO()
OF.util.publish_row(0,"ofScore",0)
end
function mode.late_join(aw)
OF.gamemodes.set_role(aw,K.ROLE)
if OF.util.is_host()and H.s~=nil then
local g=OF.gamemodes.global_of(aw)
if g~=nil and H.book[g]==nil then
H.book[g]=0
am()
end
if(H.s.phase=="I"or H.s.phase=="L")and H.places~=nil then G.deal_place(aw,H.s.n)end
end
return K.ROLE
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or H.s==nil then return end
local s,now=H.s,U()
if H.places==nil then
if not(H.roomSaid and OF.gamemodes.room_by_lead())then
H.places=G.choose_places(s.of,H.spawn)
end
if H.places==nil then
H.measureTries=(H.measureTries or 0)+1
if H.measureTries>90 then
OF.gamemodes.abandon("Lost Lakitu found no ground to stand on in this course.")
end
return
end
H.nextAt=now+1
end
if s.phase=="-"then
if H.nextAt~=nil and now>=H.nextAt then
H.nextAt=nil
G.host_next_place()
end
return
end
if s.phase=="I"then
if now>=s.deadline then G.host_look()end
elseif s.phase=="L"then
local list=av()
local all=#list>0
for _,g in ipairs(list)do if not s.guessed[g]then all=false end end
if all or now>=s.deadline+K.GRACE then G.host_reveal()end
elseif s.phase=="R"then
if now>=s.deadline then G.host_next_place()end
end
end
function mode.on_timeout()
local best,names=OF.gamemodes.best_of(OF.gamemodes.with_role(K.ROLE),function(entry)
return aj(entry.np.globalIndex)
end)
if best==nil or best<=0 then OF.gamemodes.finish("Time - Lakitu stays lost.")
elseif#names>1 then OF.gamemodes.finish("Time - a draw at @ points.",nil,best)
else OF.gamemodes.finish("@ found Lakitu best - @ points.",names[1],names[1],best)end
end
function mode.still_winnable()return true end
function mode.terms()
local n=K.PLACE_COUNTS[OF.gamemodes.option_showing(K.KEY,"places")or"five"]or 5
return OF.lang.fill("@ places - pin each on the map; the nearer, the more points",n)
end
function mode.standing(bA)
local d2=gNetworkPlayers[bA]
if d2==nil then return""end
return tostring(aj(d2.globalIndex))
end
local aV=GRAPH_RENDER_INVISIBLE or 0x10
function G.hide_bodies(m)
if m==nil or not ae()then return false end
if m.playerIndex==0 and O()=="wander"then return false end
if not T(m.playerIndex)then return false end
local bL=m.marioObj
if bL==nil or bL.header==nil or bL.header.gfx==nil or bL.header.gfx.node==nil then return false end
local bW=bL.header.gfx.node
if not OF.util.has_flag(bW.flags or 0,aV)then bW.flags=OF.util.add_flag(bW.flags or 0,aV)end
return true
end
OF.gamemodes.hook(G.mode,HOOK_MARIO_UPDATE,function(m)G.hide_bodies(m)end)
local function ap(s)
if s==nil or S.place==nil or s.n~=S.place.n then return nil end
local dF=gNetworkPlayers[0]
if dF==nil or dF.currLevelNum~=S.place.lv or dF.currAreaIndex~=S.place.ar then return nil end
return S.place
end
G.place_now=ap
local function bh()
local bX=math.floor(tonumber(OF.util.optional("djui_hud_get_mouse_buttons_down",0))or 0)
local aP=0
for _,b in ipairs({L_MOUSE_BUTTON or 1,R_MOUSE_BUTTON or 4,M_MOUSE_BUTTON or 2})do
if OF.util.has_flag(bX,b)and not OF.util.has_flag(S.mouseWas,b)then aP=aP+b end
end
S.mouseWas=bX
local cP=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))
local cQ=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))
if cP~=nil and(cP<-100 or cQ==nil or cQ<-100)then cP,cQ=nil,nil end
return bX,aP,cP,cQ
end
local function ax(on)
if S.mouseOn==on then return end
S.mouseOn=on
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse(K.KEY,on)end
end
local function a8(on,d3)
if not OF.util.asks(OF.modifiers,"lens_fov")then return end
if on then
OF.modifiers.lens_fov(true,d3,K.KEY)
S.lens=true
elseif S.lens then
OF.modifiers.lens_fov(false,nil,K.KEY)
S.lens=false
end
end
local function a9(on)
if S.hidden==on then return end
S.hidden=on
for _,bit in ipairs(K.HIDE_BITS)do OF.util.hud_hide(bit,K.KEY,on)end
end
local function ag(b)
if not M.ready or M.w==nil or M.w<=0 then return nil end
local k0=math.min(b.w/M.w,b.h/M.h)
local k=k0*(K.MAP_ZOOMS[S.zoom]or 1)
local bB,bC=b.w/2/k,b.h/2/k
local cR=S.viewX or(M.minX+M.w/2)
local cS=S.viewZ or(M.minZ+M.h/2)
if bB*2<M.w then cR=math.max(M.minX+bB,math.min(M.minX+M.w-bB,cR))
else cR=M.minX+M.w/2 end
if bC*2<M.h then cS=math.max(M.minZ+bC,math.min(M.minZ+M.h-bC,cS))
else cS=M.minZ+M.h/2 end
return{k=k,cx=cR,cz=cS,x=b.x,y=b.y,w=b.w,h=b.h}
end
G.map_view=ag
local function J(v,x,z)return v.x+v.w/2+(x-v.cx)*v.k,v.y+v.h/2+(z-v.cz)*v.k end
local function aG(v,eQ,eR)return v.cx+(eQ-v.x-v.w/2)/v.k,v.cz+(eR-v.y-v.h/2)/v.k end
G.to_screen,G.to_world=J,aG
K.TOP_FOV=80
K.TOP_TILT=0.004
K.TOP_BRIGHT=1.7
function G.top_view(b,dG,cA)
local v=ag(b)
if v==nil or dG==nil or cA==nil or cA<=0 then return nil end
local half=math.tan(math.rad(K.TOP_FOV)/2)
local yg=M.yRef or 0
local high=(cA/2)/v.k/half
local d4=v.cx+(dG/2-(v.x+v.w/2))/v.k
local d5=v.cz+(cA/2-(v.y+v.h/2))/v.k
local top=S.top or{}
top.px,top.py,top.pz=d4,yg+high,d5+high*K.TOP_TILT
top.fx,top.fy,top.fz=d4,yg,d5
top.sw,top.sh,top.half=dG,cA,half
S.top=top
return top
end
local function aH(x,z)
local sv=M.s
if sv~=nil and sv.h~=nil and sv.nx~=nil then
local C=N()
local i,j=math.floor(x/C)-sv.minI,math.floor(z/C)-sv.minJ
if i>=0 and j>=0 and i<sv.nx and j<sv.ny then
local h=sv.h[j*sv.nx+i+1]
if type(h)=="number"then return h end
end
end
return M.yRef or 0
end
G.ground_y=aH
local aZ,ba={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.top_screen(x,z)
if S.top==nil or not OF.util.asks(OF.util,"world_screen")then return nil end
aZ.x,aZ.y,aZ.z=x,aH(x,z),z
if not OF.util.world_screen(aZ,ba)then return nil end
return ba.x,ba.y
end
function G.top_world(d6,d7)
local t=S.top
if t==nil then return nil end
local fx,fy,fz=t.fx-t.px,t.fy-t.py,t.fz-t.pz
local fl=math.sqrt(fx*fx+fy*fy+fz*fz)
fx,fy,fz=fx/fl,fy/fl,fz/fl
local rx,ry,rz=-fz,0,fx
local rl=math.sqrt(rx*rx+rz*rz)
if rl<1e-6 then return nil end
rx,rz=rx/rl,rz/rl
local ux,uy,uz=ry*fz-rz*fy,rz*fx-rx*fz,rx*fy-ry*fx
local dH=(d6-t.sw/2)/(t.sh/2)*t.half
local dI=-(d7-t.sh/2)/(t.sh/2)*t.half
local dx,dy,dz=fx+rx*dH+ux*dI,fy+ry*dH+uy*dI,fz+rz*dH+uz*dI
if dy>=-1e-6 then return nil end
local y=M.yRef or 0
local x,z
for _=1,3 do
local k=(y-t.py)/dy
x,z=t.px+dx*k,t.pz+dz*k
y=aH(x,z)
end
for _=1,4 do
local qx,qy=G.top_screen(x,z)
if qx==nil then break end
local ex,ey=d6-qx,d7-qy
if ex*ex+ey*ey<0.25 then break end
local d8,eS=G.top_screen(x+50,z)
local d9,by=G.top_screen(x,z+50)
if d8==nil or d9==nil then break end
local da,db,dc,dd=(d8-qx)/50,(eS-qy)/50,(d9-qx)/50,(by-qy)/50
local cB=da*dd-dc*db
if math.abs(cB)<1e-9 then break end
x=x+(dd*ex-dc*ey)/cB
z=z+(-db*ex+da*ey)/cB
end
return x,z
end
function G.top_on()
return S.top~=nil and S.topLive==true
end
local function inside(b,x,y)return b~=nil and x~=nil and y~=nil and x>=b.x and x<b.x+b.w and y>=b.y and y<b.y+b.h end
local function ui(name)
if OF.sounds~=nil and type(OF.sounds.ui)=="function"then OF.sounds.ui(name)end
end
local function bk(x,z)
S.pin={x=x,z=z}
ui("select")
end
local function aI(step,ea,eb,v)
local was=S.zoom
S.zoom=math.max(1,math.min(#K.MAP_ZOOMS,S.zoom+step))
if S.zoom==was or v==nil then return end
local eT,eU=aG(v,ea,eb)
local k=v.k/(K.MAP_ZOOMS[was]or 1)*(K.MAP_ZOOMS[S.zoom]or 1)
S.viewX=eT-(ea-v.x-v.w/2)/k
S.viewZ=eU-(eb-v.y-v.h/2)/k
end
function G.pick_world(v,ec,ed)
if G.top_on()then
local x,z=G.top_world(ec,ed)
if x~=nil then return x,z end
end
return aG(v,ec,ed)
end
local function aW(c,a_,cC,cp,mx,my,guessed)
local b=S.mapBox
local v=b~=nil and ag(b)or nil
if v==nil then return end
if S.cur==nil then
S.cur=S.pin~=nil and{x=S.pin.x,z=S.pin.z}or{x=v.cx,z=v.cz}
end
local aC=inside(b,mx,my)
local moved=mx~=nil and S.mouseAt~=nil and(math.abs(mx-S.mouseAt.x)+math.abs(my-S.mouseAt.y))>2
if mx~=nil then S.mouseAt={x=mx,y=my}end
local ee,ef=c.stickX or 0,c.stickY or 0
if math.abs(ee)>8 or math.abs(ef)>8 then
local step=K.CURSOR_PX/v.k
S.cur.x=S.cur.x+ee/64*step
S.cur.z=S.cur.z-ef/64*step
S.cur.x=math.max(M.minX,math.min(M.minX+M.w,S.cur.x))
S.cur.z=math.max(M.minZ,math.min(M.minZ+M.h,S.cur.z))
S.lastPad=ai()
local cT,py=J(v,S.cur.x,S.cur.z)
local b8,b9=v.w*0.12,v.h*0.12
if cT<v.x+b8 or cT>v.x+v.w-b8 or py<v.y+b9 or py>v.y+v.h-b9 then
S.viewX=(S.viewX or v.cx)+(cT<v.x+b8 and-step or(cT>v.x+v.w-b8 and step or 0))
S.viewZ=(S.viewZ or v.cz)+(py<v.y+b9 and-step or(py>v.y+v.h-b9 and step or 0))
end
elseif aC and moved and S.panFrom==nil then
S.cur.x,S.cur.z=G.pick_world(v,mx,my)
S.lastPad=0
end
local de,df=J(v,S.cur.x,S.cur.z)
if a_(R_TRIG)then aI(1,de,df,v)end
if a_(L_TRIG)then aI(-1,de,df,v)end
local ca=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
if ca~=0 and aC then aI(ca>0 and 1 or-1,mx,my,ag(b))end
local dg=R_MOUSE_BUTTON or 4
if OF.util.has_flag(cC,dg)and aC then
if S.panFrom==nil then S.panFrom={x=mx,y=my,vx=v.cx,vz=v.cz}end
S.viewX=S.panFrom.vx-(mx-S.panFrom.x)/v.k
S.viewZ=S.panFrom.vz-(my-S.panFrom.y)/v.k
else
S.panFrom=nil
end
if guessed then return end
local eg=L_MOUSE_BUTTON or 1
if OF.util.has_flag(cp,eg)then
if inside(S.guessBox,mx,my)and S.pin~=nil then aa()return end
if aC then
local eV,eW=G.pick_world(v,mx,my)
bk(eV,eW)
elseif not inside(S.mapPlate,mx,my)then
S.mapOpen=false
ui("close")
end
return
end
if a_(A_BUTTON)and not OF.util.has_flag(cC,dg)then
if S.pin~=nil then
local eX,py=J(v,S.pin.x,S.pin.z)
local eY,eZ=J(v,S.cur.x,S.cur.z)
if math.abs(eX-eY)+math.abs(py-eZ)<=K.PIN_AGAIN then aa()return end
end
bk(S.cur.x,S.cur.z)
end
if a_(Z_TRIG)and S.pin~=nil then aa()end
end
local function bD(c,cb,dJ,dW,dK,eh)
if O()=="fixed"then return end
local sx,sy=c.stickX or 0,c.stickY or 0
local ei,ej=c.extStickX or 0,c.extStickY or 0
if math.abs(ei)>math.abs(sx)then sx=ei end
if math.abs(ej)>math.abs(sy)then sy=ej end
local cU=c.buttonDown or 0
if OF.util.has_flag(cU,L_CBUTTONS or 0x0002)then sx=-64 end
if OF.util.has_flag(cU,R_CBUTTONS or 0x0001)then sx=64 end
if OF.util.has_flag(cU,U_CBUTTONS or 0x0008)then sy=64 end
if OF.util.has_flag(cU,D_CBUTTONS or 0x0004)then sy=-64 end
if OF.util.asks(OF.camfeel,"sign_x")then sx=sx*OF.camfeel.sign_x()end
if OF.util.asks(OF.camfeel,"sign_y")then sy=sy*OF.camfeel.sign_y()end
local function cc(v)
if math.abs(v)<8 then return 0 end
local t=math.max(-1,math.min(1,v/64))
return t*math.abs(t)
end
local bE=(K.FOVS[S.fov]or 45)/45
S.yaw=(S.yaw-cc(sx)*K.TURN*bE)%0x10000
S.pitch=math.max(K.PITCH_LOW,math.min(K.PITCH_HIGH,S.pitch+cc(sy)*K.TILT*bE))
local ek=L_MOUSE_BUTTON or 1
if OF.util.has_flag(dJ,ek)and dK~=nil then
if S.dragFrom~=nil then
S.yaw=(S.yaw-(dK-S.dragFrom.x)*K.DRAG_YAW*bE)%0x10000
S.pitch=math.max(K.PITCH_LOW,math.min(K.PITCH_HIGH,S.pitch+(eh-S.dragFrom.y)*K.DRAG_TILT*bE))
end
S.dragFrom={x=dK,y=eh}
else
S.dragFrom=nil
end
local cd=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
if cb(R_TRIG)or cd>0 then S.fov=math.min(#K.FOVS,S.fov+1)end
if cb(L_TRIG)or cd<0 then S.fov=math.max(1,S.fov-1)end
end
function mode.before_mario_update(m)
if m.playerIndex~=0 or not ae()or not T(0)then return end
local c=m.controller
local s=G.state()
local p=ap(s)
if c==nil or s==nil then return end
local bb=O()=="wander"
if p~=nil then
if not bb or s.phase=="R"then
m.pos.x,m.pos.y,m.pos.z=p.x,p.y,p.z
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
if m.action~=ACT_IDLE then set_mario_action(m,ACT_IDLE,0)end
else
local d=G.distance(m.pos.x,m.pos.z,p.x,p.z)
if d>K.WANDER then
m.pos.x=p.x+(m.pos.x-p.x)*K.WANDER/d
m.pos.z=p.z+(m.pos.z-p.z)*K.WANDER/d
m.vel.x,m.vel.z,m.forwardVel=0,0,math.min(m.forwardVel or 0,0)
end
if m.pos.y<p.y-1500 then
m.pos.x,m.pos.y,m.pos.z=p.x,p.y,p.z
m.vel.y=0
end
end
m.invincTimer=math.max(m.invincTimer or 0,2)
m.health=math.max(m.health or 0x880,0x880)
end
if(s.phase=="I"or s.phase=="L")and OF.util.asks(OF.input,"hold_dpad")then
OF.input.hold_dpad(K.KEY,true)
end
local cq=c.buttonPressed or 0
local function aD(b)return OF.util.has_flag(cq,b)end
local cr=p~=nil and(s.phase=="I"or s.phase=="L")
if cr then
ax(true)
local bd,ay,cV,cW=bh()
local g=R()
local guessed=(g~=nil and s.guessed[g])or S.sent==p.n
if aD(Y_BUTTON or 0x0040)then
S.mapOpen=not S.mapOpen
S.cur,S.panFrom=nil,nil
ui(S.mapOpen and"open"or"close")
elseif S.mapOpen and aD(B_BUTTON)and not OF.util.has_flag(bd,L_MOUSE_BUTTON or 1)then
S.mapOpen=false
ui("close")
elseif not S.mapOpen and OF.util.has_flag(ay,L_MOUSE_BUTTON or 1)and inside(S.miniBox,cV,cW)then
S.mapOpen=true
S.cur=nil
ui("open")
elseif S.mapOpen and s.phase=="L"then
aW(c,aD,bd,ay,cV,cW,guessed)
elseif S.mapOpen then
aW(c,aD,bd,ay,cV,cW,true)
elseif not bb then
if aD(A_BUTTON)and not OF.util.has_flag(bd,R_MOUSE_BUTTON or 4)and s.phase=="L"and not guessed then
S.mapOpen=true
S.cur=nil
ui("open")
else
bD(c,aD,bd,ay,cV,cW)
end
end
if bb and not S.mapOpen then return end
else
ax(false)
S.mapOpen=false
end
if OF.util.asks(OF.input,"freeze")then
OF.input.freeze(m)
else
c.stickX,c.stickY,c.stickMag=0,0,0
end
end
function mode.update()
if not ae()then return end
local s=G.state()
if s==nil then return end
local g=R()
if g~=nil then
local dh=aj(g)
local row=gPlayerSyncTable[0]
if row~=nil and tonumber(row.ofScore)~=dh then OF.util.publish_row(0,"ofScore",dh)end
end
if s.phase=="R"then
local r=G.answer()
if r~=nil and r.n~=nil and S.closestN~=r.n then
S.closestN=r.n
S.closest=S.closest or{}
for _,bM in ipairs(r.pins)do
local d=G.distance(bM.x,bM.z,r.x,r.z)
if S.closest[bM.g]==nil or d<S.closest[bM.g]then S.closest[bM.g]=d end
end
end
end
if s.phase=="L"and S.pin~=nil and S.place~=nil and S.sent~=S.place.n
and s.deadline-U()<0.6 then
aa()
end
if s.phase=="L"and S.saidN~=s.n then
S.saidN=s.n
OF.gamemodes.cue("chime",nil,"llplace")
end
if s.phase=="L"then
OF.gamemodes.cue("tick",nil,nil,math.max(0,math.ceil(s.deadline-U())))
if s.rush and S.rushN~=s.n then
S.rushN=s.n
if s.first~=g and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("roundstate",OF.lang.t("HURRY"),
OF.lang.fill("@ has guessed - @ seconds left",aB(s.first or-1),K.RUSH))
end
end
end
end
function G.top_light(on)
on=on==true
if(S.topLit==true)==on then return end
local mods=OF.modifiers
if SHADER_FLAG_BRIGHTNESS==nil or not OF.util.asks(mods,"look_over")or not OF.util.asks(mods,"look")then return end
S.topLit=on
if not on then
mods.look_over(nil)
return
end
local out,bN={},1.0
for _,pair in ipairs(mods.look()or{})do
if pair[1]==SHADER_FLAG_BRIGHTNESS then bN=pair[2]or 1.0 else out[#out+1]={pair[1],pair[2]}end
end
out[#out+1]={SHADER_FLAG_BRIGHTNESS,math.max(0.2,bN)*K.TOP_BRIGHT}
mods.look_over(out)
end
function G.hold_camera()
local st=gLakituState
local s=G.state()
local p=ap(s)
local bY=OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()
local cD=O()=="wander"
local want=st~=nil and p~=nil and ae()and T(0)and not bY
and not(OF.util.asks(OF.util,"round_screen")and not OF.util.round_screen())
and not(cD and(s.phase=="I"or s.phase=="L"))
if not want then
S.topLive=false
G.top_light(false)
if S.cam then
S.cam=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(K.KEY)end
end
a8(false)
return
end
if not S.cam and OF.util.asks(OF.util,"lend_free_cam")then
OF.util.lend_free_cam(K.KEY)
S.cam=true
end
local px,py,pz,cX,cY,cZ
if s.phase=="R"then
S.topLive=false
G.top_light(false)
if S.revealAt==nil then S.revealAt=ai()end
local t=math.min(1,(ai()-S.revealAt)/60)
t=t*t*(3-2*t)
local dL=K.EYE+t*K.RISE
local yaw=S.yaw*math.pi/0x8000
local back=40+t*K.RISE_BACK
px,py,pz=p.x-math.sin(yaw)*back,p.y+dL,p.z-math.cos(yaw)*back
local ce=(1-t)*400
cX,cY,cZ=p.x+math.sin(yaw)*ce,p.y+K.EYE*(1-t),p.z+math.cos(yaw)*ce
a8(false)
else
S.revealAt=nil
local top=nil
if S.mapOpen and M.ready and S.lastMapBox~=nil and S.screen~=nil then
top=G.top_view(S.lastMapBox,S.screen[1],S.screen[2])
end
S.topLive=top~=nil
G.top_light(S.topLive)
if top~=nil then
px,py,pz,cX,cY,cZ=top.px,top.py,top.pz,top.fx,top.fy,top.fz
a8(true,K.TOP_FOV)
else
local yaw=S.yaw*math.pi/0x8000
local bF=math.rad(S.pitch)
px,py,pz=p.x,p.y+K.EYE,p.z
cX=px+math.sin(yaw)*math.cos(bF)*400
cY=py+math.sin(bF)*400
cZ=pz+math.cos(yaw)*math.cos(bF)*400
a8(true,K.FOVS[S.fov]or 45)
end
end
for _,v in ipairs({st.pos,st.curPos,st.goalPos})do v.x,v.y,v.z=px,py,pz end
for _,v in ipairs({st.focus,st.curFocus,st.goalFocus})do v.x,v.y,v.z=cX,cY,cZ end
st.posHSpeed,st.posVSpeed,st.focHSpeed,st.focVSpeed=0,0,0,0
end
function mode.scenery()
if not ae()then
local di=OF.gamemodes.current()
if di~=nil and di.key==K.KEY and OF.gamemodes.state()==OF.gamemodes.COUNTDOWN then G.map_step()end
return
end
a9(T(0))
G.map_step()
G.hold_camera()
end
local function H_()return OF.hud end
local function tw(text,token)return H_().ink_width(text,token or"body")end
local function ah(list,x,el,size,cE)
local cs=H_()
local dj=cs.glyph_set()
local at=x
for i,bG in ipairs(list)do
if i>1 then at=at+cs.S.s4 end
local gw=cs.glyph_width(bG[1],size,dj)
if cE~=false then cs.glyph(bG[1],at,el-size/2,size,255,dj)end
at=at+gw+cs.S.s2
local lw=tw(bG[2],"body")
if cE~=false then cs.text_mid(bG[2],at,el,"body","ink",235)end
at=at+lw
end
return at-x
end
local function az(x,y,w,h)
if OF.util.asks(OF.util,"in_round_corner")and OF.util.in_round_corner(x,y,w,h)then
local eo=djui_hud_get_screen_height()
local _,top=OF.util.round_meter_box(djui_hud_get_screen_width(),eo)
return math.floor(top-2*eo/240-h-1)
end
return y
end
local function bl(a,b,t)
local f=math.floor
return{f(a[1]+(b[1]-a[1])*t+0.5),f(a[2]+(b[2]-a[2])*t+0.5),f(a[3]+(b[3]-a[3])*t+0.5)}
end
local function cF()
local C=H_().C
local base,top=C.plateHi,C.ink2
return{
bl(base,top,0.10),bl(base,top,0.26),bl(base,top,0.42),bl(base,top,0.58),bl(base,top,0.74),
C.ink,bl(C.plate,C.info,0.6),
}
end
function G.draw_map(b,cG)
local ep=H_()
local v=ag(b)
ep.rect(b.x,b.y,b.w,b.h,"shade",200)
if v==nil then
ep.text_in(OF.lang.t("Drawing the map..."),b.x,b.y,b.w,b.h,"body","mute",255)
return nil
end
local e_=cF()
local C=N()
local cH=C*v.k
local runs,n=M.runs,M.n
if cH<3 then runs,n=M.lite,M.liteN end
local eq=math.floor((v.cz-v.h/2/v.k-M.minZ)/C)
local er=math.ceil((v.cz+v.h/2/v.k-M.minZ)/C)
local dl,dm,dn,dp=b.x,b.x+b.w,b.y,b.y+b.h
local cf=cG~=nil and cG.alpha or 255
local floor=math.floor
local cI=-1
for r=1,n,5 do
local j0,j1=runs[r],runs[r+1]
if j1>=eq and j0<=er then
local _,ya=J(v,0,M.minZ+j0*C)
local _,yb=J(v,0,M.minZ+(j1+1)*C)
local xa=J(v,M.minX+runs[r+2]*C,0)
local xb=J(v,M.minX+(runs[r+3]+1)*C,0)
xa,xb,ya,yb=floor(xa),floor(xb),floor(ya),floor(yb)
if xa<dl then xa=dl end
if xb>dm then xb=dm end
if ya<dn then ya=dn end
if yb>dp then yb=dp end
if xb>xa and yb>ya then
local cg=runs[r+4]
if cg~=cI then
local c=e_[cg]
djui_hud_set_color(c[1],c[2],c[3],cg==K.EDGE and floor(cf*0.55)or cf)
cI=cg
end
djui_hud_render_rect(xa,ya,xb-xa,yb-ya)
end
end
end
djui_hud_set_color(255,255,255,255)
return v
end
local function aJ(x,y,r,g,b,size,a0)
local e0=H_()
size=size or 14
a0=math.floor(a0 or 255)
djui_hud_set_rotation(0x2000,0.5,0.5)
djui_hud_set_color(20,20,20,a0 or 255)
djui_hud_render_rect(x-size/2-2,y-size/2-2,size+4,size+4)
djui_hud_set_color(r,g,b,a0 or 255)
djui_hud_render_rect(x-size/2,y-size/2,size,size)
e0.unrotate()
djui_hud_set_color(255,255,255,255)
end
local function bO(x,y,size)
local cJ=H_()
local r=size*0.75
if djui_hud_render_line~=nil then
local c=cJ.C.accent
djui_hud_set_color(20,20,20,230)
for k=0,23 do
local es,et=k/24*2*math.pi,(k+1)/24*2*math.pi
djui_hud_render_line(x+math.sin(es)*(r+1),y+math.cos(es)*(r+1),
x+math.sin(et)*(r+1),y+math.cos(et)*(r+1),5)
end
djui_hud_set_color(c[1],c[2],c[3],255)
for k=0,23 do
local eu,ev=k/24*2*math.pi,(k+1)/24*2*math.pi
djui_hud_render_line(x+math.sin(eu)*r,y+math.cos(eu)*r,x+math.sin(ev)*r,y+math.cos(ev)*r,3)
end
cJ.unrotate()
end
local tex=OF.util.asks(cJ,"icon_texture")and cJ.icon_texture("lakitu")or nil
if tex~=nil and djui_hud_render_texture~=nil then
local w=tonumber(tex.width)or 16
local k=size/w
djui_hud_set_color(255,255,255,255)
djui_hud_render_texture(tex,x-w*k/2,y-w*k/2,k,k)
else
cJ.diamond(x,y,size*0.6,"accent",255)
end
djui_hud_set_color(255,255,255,255)
end
local function aq(g)
local ew=OF.util.local_from_global(g)
if ew~=nil and OF.util.asks(OF.markers,"radar_colour")then return OF.markers.radar_colour(ew)end
return 255,255,255
end
local function aE()
return OF.gamemodes.with_role(K.ROLE)
end
local function bi(s,left,g)
local of=OF.lang.fill("@ of @",s.n,s.of)
if s.phase=="I"then return OF.lang.fill("Place @ - get ready",of),nil,"accent"end
if s.phase=="L"then
local counted=OF.lang.fill("@ of @",s.count,#aE())
local bP=string.format("%.0f:%02.0f",math.floor(left/60),left%60)
if s.rush then return OF.lang.fill("Place @ - hurry, @ guessed",of,counted),bP,"warn"end
return OF.lang.fill("Place @ - @ guessed",of,counted),bP,"accent"
end
if s.phase=="R"then return OF.lang.fill("Place @ - the answer",of),nil,"accent"end
return OF.lang.t("Where is Lakitu?"),nil,"accent"
end
function mode.hud()
if not ae()then return end
local s=G.state()
local bQ=H_()
if s==nil or bQ==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local sw,sh=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local u=math.min(sw/1920,sh/1080)
local g=R()
local p=ap(s)
local left=math.max(0,math.ceil(s.deadline-U()))
S.mapBox,S.miniBox,S.guessBox,S.mapPlate=nil,nil,nil,nil
S.screen=S.screen or{}
S.screen[1],S.screen[2]=sw,sh
if S.mapOpen and G.top_on()and S.lastMapBox~=nil and s.phase~="R"then
local b=S.lastMapBox
bQ.rect(0,0,sw,b.y,"shade",245)
bQ.rect(0,b.y+b.h,sw,sh-b.y-b.h,"shade",245)
bQ.rect(0,b.y,b.x,b.h,"shade",245)
bQ.rect(b.x+b.w,b.y,sw-b.x-b.w,b.h,"shade",245)
end
if p==nil and T(0)then
bQ.rect(0,0,sw,sh,"shade",255)
end
local text,cK,dM=bi(s,left,g)
bQ.state_line("llplace",text,{prio=70,tone=dM,figure=cK,
urgent=s.phase=="L"and left<=10})
if s.phase=="I"and S.bannerN~=s.n then
S.bannerN=s.n
bQ.banner("roundstate",OF.lang.fill("PLACE @ OF @",s.n,s.of),OF.lang.t("Where is Lakitu?"),{quiet=true})
end
if s.phase=="R"then
G.hud_answer(s,sw,sh,u,g)
return
end
local a1=OF.gamemodes.score_board(K.ROLE,function(e1)
local ez=gNetworkPlayers[e1]
return ez~=nil and aj(ez.globalIndex)or 0
end,function(score,entry)
local eA=gNetworkPlayers[entry.localIndex]
local mark=(eA~=nil and s.guessed[eA.globalIndex])and" *"or""
return tostring(score)..mark
end)
if OF.util.asks(OF.gamemodes,"board_cap")then
a1=OF.gamemodes.board_cap(a1,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
if#a1>0 then
OF.util.board(sw*0.03,sh*0.24,OF.lang.t("Lakitu points"),a1,{width=200,column=150})
end
if p==nil or not T(0)then return end
local guessed=(g~=nil and s.guessed[g])or S.sent==p.n
if S.mapOpen then
G.hud_map(s,sw,sh,u,guessed)
else
G.hud_mini(s,sw,sh,u,guessed)
end
G.hud_controls(s,sw,sh,u,guessed)
end
function G.hud_mini(s,e2,e3,u,guessed)
local dN=H_()
local aQ=math.floor(260*u)
local pad=math.max(6,math.floor(10*u))
local w,h=aQ,aQ
if M.ready and(M.w or 0)>0 then
local bH=M.w/M.h
if bH>1 then h=math.floor(aQ/bH)else w=math.floor(aQ*bH)end
h,w=math.max(h,math.floor(aQ*0.55)),math.max(w,math.floor(aQ*0.55))
end
local aK=math.max(16,math.floor(26*u))
local x=math.floor(e2-dN.MARGIN-w-2*pad)
local y=math.floor(e3-dN.MARGIN-h-3*pad-aK)
y=az(x,y,w+2*pad,h+3*pad+aK)
dN.plate(x,y,w+2*pad,h+3*pad+aK,{alpha=0.94,strip="accent"})
local b={x=x+pad,y=y+pad,w=w,h=h}
S.miniBox={x=x,y=y,w=w+2*pad,h=h+3*pad+aK}
local dO,vx,vz=S.zoom,S.viewX,S.viewZ
S.zoom,S.viewX,S.viewZ=1,nil,nil
local v=G.draw_map(b,{alpha=235})
if v~=nil and S.pin~=nil then
local e4,py=J(v,S.pin.x,S.pin.z)
local r,gg,e5=aq(R()or 0)
aJ(e4,py,r,gg,e5,math.max(8,math.floor(10*u)))
end
S.zoom,S.viewX,S.viewZ=dO,vx,vz
local label=guessed and OF.lang.t("Guess sent")or OF.lang.t("Map")
local ch={{ad.map,label}}
local hw=ah(ch,0,0,aK,false)
ah(ch,x+math.floor((w+2*pad-hw)/2),y+h+2*pad+aK/2,aK)
end
local function aA(eB,c_)
local dP=H_()
local top=math.floor(c_*0.11)
local bottom=c_-dP.MARGIN
local bI=eB-dP.MARGIN
if OF.util.roundMeterCorner and OF.util.asks(OF.util,"round_meter_box")then
local bZ=OF.util.round_meter_box(eB,c_)
bI=math.min(bI,math.floor(bZ-2*c_/240)-dP.S.s2)
end
return top,bottom,bI
end
G.right_column=aA
local function bn(e6,e7,pad,dQ,bJ)
local top,bottom,c0=aA(e6,e7)
local aR=bottom-top-dQ-2*pad
local w,h=bJ,aR
if M.ready and(M.w or 0)>0 then
local bK=M.w/M.h
if bJ/aR>bK then w=math.floor(aR*bK)else h=math.floor(bJ/bK)end
w,h=math.max(w,math.floor(aR*0.6)),math.max(h,math.floor(aR*0.6))
w,h=math.min(w,bJ),math.min(h,aR)
end
return w,h,top,bottom,c0
end
function G.hud_map(s,eC,e8,u,guessed)
local HD=H_()
local pad=math.max(8,math.floor(14*u))
local aL=math.max(16,math.floor(30*u))
local b_=aL+2*pad
local a2
if guessed then
a2={{ad.close,OF.lang.t("Close")}}
else
a2={{ad.pin,OF.lang.t("Pin")},{ad.zoom,OF.lang.t("Zoom")},{ad.close,OF.lang.t("Close")}}
end
local e9=ah(a2,0,0,aL,false)
local word=guessed and OF.lang.t("Guess sent - waiting for the others")or OF.lang.t("GUESS")
local ct=guessed and math.floor(tw(word,"body")+pad)
or math.floor(tw(word,"heading")+HD.glyph_width(ad.guess,aL)+HD.S.s2+2*pad)
local w,h,top,bottom,c1=bn(eC,e8,pad,b_,math.floor(eC*0.56))
local pw=math.max(w+2*pad,e9+ct+4*pad)
local ph=h+2*pad+b_
local x=math.floor(c1-pw)
local y=math.floor(top+(bottom-top-ph)/2)
S.mapPlate={x=x,y=y,w=pw,h=ph}
local b={x=x+math.floor((pw-w)/2),y=y+pad,w=w,h=h}
S.mapBox=b
local was=S.lastMapBox
if was==nil or was.x~=b.x or was.y~=b.y or was.w~=b.w or was.h~=b.h then S.lastMapBox=b end
local v
local top=G.top_on()
if top then
local dR={alpha=0.97,strip="accent"}
HD.plate(x,y,pw,b.y-y,dR)
HD.plate(x,b.y+b.h,pw,y+ph-b.y-b.h,{alpha=0.97})
HD.rect(x,b.y,b.x-x,b.h,"plate",247)
HD.rect(b.x+b.w,b.y,x+pw-b.x-b.w,b.h,"plate",247)
v=ag(b)
else
HD.plate(x,y,pw,ph,{alpha=0.97,strip="accent"})
v=G.draw_map(b)
end
local function cL(wx,wz)
if top then return G.top_screen(wx,wz)end
return J(v,wx,wz)
end
if v~=nil then
local g=R()or 0
local r,fa,fc=aq(g)
if S.pin~=nil then
local dS,py=cL(S.pin.x,S.pin.z)
if dS~=nil and inside(b,dS,py)then aJ(dS,py,r,fa,fc,math.floor(16*u+4))end
end
if S.cur~=nil and not guessed and ai()-(S.lastPad or 0)<90 then
local cx,cy=cL(S.cur.x,S.cur.z)
if cx==nil then cx,cy=-1000,-1000 end
if inside(b,cx,cy)then
local aX=math.floor(14*u+4)
HD.rect(cx-aX,cy-1,aX*2,3,"outline",220)
HD.rect(cx-1,cy-aX,3,aX*2,"outline",220)
HD.rect(cx-aX+1,cy,aX*2-2,1,"ink",255)
HD.rect(cx,cy-aX+1,1,aX*2-2,"ink",255)
end
end
if S.zoom>1 then
HD.text(string.format("x%.1f",K.MAP_ZOOMS[S.zoom]),b.x+pad,b.y+pad,"body","ink2",230)
end
end
local b0=y+pad+h+pad
local fh=b_-pad
ah(a2,x+pad,b0+fh/2,aL)
S.guessBox=nil
if guessed then
HD.text_mid(word,x+pw-pad-ct,b0+fh/2,"body","good",255)
else
local cM=x+pw-pad-ct
local live=S.pin~=nil
local fd=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))
local fe=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))
local box={x=cM,y=b0,w=ct,h=fh}
local hot=live and inside(box,fd,fe)
HD.rect(cM,b0,ct,fh,live and(hot and"accent"or"plateHi")or"shade",live and 255 or 150)
if live then HD.rect(cM,b0+fh-3,ct,3,"accent",255)end
HD.glyph(ad.guess,cM+pad,b0+fh/2-aL/2,aL,live and 255 or 120)
HD.text_mid(word,cM+pad+HD.glyph_width(ad.guess,aL)+HD.S.s2,b0+fh/2,
"heading",hot and"edgeInk"or(live and"ink"or"mute"),255)
S.guessBox=box
end
end
function G.hud_controls(s,dT,ff,u,guessed)
if S.mapOpen then return end
local cu=H_()
local b1=math.max(16,math.floor(28*u))
local pad=math.max(8,math.floor(12*u))
local ab={}
local kind=O()
if kind=="look"then
ab[#ab+1]={ad.look,OF.lang.t("Look")}
local b2=S.fov>1 and OF.lang.fill("Zoom x@",string.format("%.1f",45/(K.FOVS[S.fov]or 45)))
or OF.lang.t("Zoom")
ab[#ab+1]={ad.zoom,b2}
elseif kind=="wander"then
ab[#ab+1]={ad.cursor,OF.lang.t("Walk")}
end
if not guessed and s.phase=="L"then ab[#ab+1]={ad.map,OF.lang.t("Map and guess")}end
if#ab==0 then return end
local fg=ah(ab,0,0,b1,false)
local w,h=fg+2*pad,b1+2*pad
local x=math.floor((dT-w)/2)
local y=az(x,math.floor(ff-cu.MARGIN-h),w,h)
cu.plate(x,y,w,h,{alpha=0.9,strip="accent"})
ah(ab,x+pad,y+h/2,b1)
if guessed then
local word=OF.lang.t("Guess sent - waiting for the others")
local ww=tw(word,"body")+2*pad
cu.plate(math.floor((dT-ww)/2),y-h-cu.S.s2,ww,h,{alpha=0.9,strip="good"})
cu.text_mid(word,math.floor((dT-ww)/2)+pad,y-h-cu.S.s2+h/2,"body","good",255)
end
end
function G.hud_answer(s,dU,c2,u,g)
local aS=H_()
local r=G.answer()
if r==nil or r.n~=s.n then return end
local rows={}
for _,bo in ipairs(r.pins)do
local fi=OF.util.local_from_global(bo.g)
local d=G.distance(bo.x,bo.z,r.x,r.z)
rows[#rows+1]={name=aB(bo.g),score=bo.pts,localIndex=fi,
right=OF.lang.fill("@ off  +@",string.format("%.0f",d),bo.pts)}
end
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do
local found=false
for _,eD in ipairs(r.pins)do if eD.g==entry.np.globalIndex then found=true end end
if not found then
rows[#rows+1]={name=entry.np.name,score=0,localIndex=entry.localIndex,
right=OF.lang.t("no guess")}
end
end
if OF.util.asks(OF.gamemodes,"board_cap")then rows=OF.gamemodes.board_cap(rows,OF.gamemodes.SIDE_BOARD_ROWS or 16)end
if#rows>0 then
OF.util.board(dU*0.03,c2*0.24,OF.lang.fill("Place @ of @",s.n,s.of),rows,{width=260,column=210})
end
local mine=nil
for _,dq in ipairs(r.pins)do if dq.g==g then mine=dq end end
if S.lastN~=s.n then
S.lastN=s.n
if mine~=nil then OF.gamemodes.cue(mine.pts>=3500 and"good"or"chime",nil,"llanswer")end
end
local pad=math.max(8,math.floor(14*u))
S.resultTop=nil
if mine~=nil or T(0)then
local big=mine~=nil and OF.lang.fill("+@ POINTS",mine.pts)or OF.lang.t("NO GUESS")
local ci=mine~=nil
and OF.lang.fill("Your pin was @ s away at a run.",G.run_seconds(G.distance(mine.x,mine.z,r.x,r.z)))
or OF.lang.t("No pin, no points.")
local w=math.floor(math.max(tw(big,"title"),tw(ci,"body"))+4*pad)
local h=math.floor(96*u+2*pad)
local x=aS.MARGIN
local y=math.floor(c2-aS.MARGIN-h)
S.resultTop=y
aS.plate(x,y,w,h,{alpha=0.95,strip=mine~=nil and"accent"or"bad"})
aS.text_centred(big,x+w/2,y+pad+30*u,"title",mine~=nil and"accent"or"bad",255)
aS.text_centred(ci,x+w/2,y+h-pad-14*u,"body","ink",235)
end
local t=S.revealAt~=nil and math.min(1,math.max(0,(ai()-S.revealAt-45)/15))or 1
if t<=0 then return end
local w,h,top,bottom,c3=bn(dU,c2,pad,0,math.floor(dU*0.5))
local eE,eF=w+2*pad,h+2*pad
local x=math.floor(c3-eE)
local y=math.floor(top+(bottom-top-eF)/2)
aS.plate(x,y,eE,eF,{alpha=0.97*t,strip="accent"})
local b={x=x+pad,y=y+pad,w=w,h=h}
local dV,fj,fk=S.zoom,S.viewX,S.viewZ
S.zoom,S.viewX,S.viewZ=1,nil,nil
local v=G.draw_map(b,{alpha=255*t})
if v~=nil then
local eG,eH=J(v,r.x,r.z)
for _,cj in ipairs(r.pins)do
local fm,py=J(v,cj.x,cj.z)
local fo,fp,fq=aq(cj.g)
aS.line(fm,py,eG,eH,cj.g==g and 3 or 2,{fo,fp,fq},230*t)
end
for _,ck in ipairs(r.pins)do
local fs,py=J(v,ck.x,ck.z)
local ft,fu,fv=aq(ck.g)
aJ(fs,py,ft,fu,fv,math.floor((ck.g==g and 16 or 12)*u+4),255*t)
end
bO(eG,eH,math.floor(34*u+8))
end
S.zoom,S.viewX,S.viewZ=dV,fj,fk
if s.n>=s.of and s.best~=nil and s.best~=""then
local eI,fw=string.match(s.best,"^(%d+):(%d+)")
if eI~=nil then
local line=OF.lang.fill("Closest of the round: @ - @ s away at a run",aB(tonumber(eI)),
G.run_seconds(tonumber(fw)))
local fB=math.floor(tw(line,"body")+2*pad)
local lh=math.floor(36*u+8)
local ly=math.floor((S.resultTop or(c2-aS.MARGIN))-aS.S.s2-lh)
aS.plate(aS.MARGIN,ly,fB,lh,{alpha=0.95*t,strip="accent"})
aS.text_mid(line,aS.MARGIN+pad,ly+lh/2,"body","accent",255*t)
end
end
end
function mode.cleanup()
ax(false)
a8(false)
a9(false)
if S.cam then
S.cam=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(K.KEY)end
end
if OF.util.is_host()then
OF.util.publish(K.STATE,nil)
OF.util.publish(K.BOOK,nil)
OF.util.publish(K.ANSWER,nil)
H.s,H.places=nil,nil
end
aO()
G.map_forget()
return true
end
OF.gamemodes.register(mode)
