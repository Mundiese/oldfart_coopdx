OF=OF or{}
OF.hzworld=OF.hzworld or{}
local W=OF.hzworld
W.MAPS=W.MAPS or{}
W.WORLDS=W.WORLDS or{}
for _,src in ipairs({OF.hzvesper,OF.hzgloam,OF.hzrimeholt})do
if src~=nil and src.DATA~=nil then
W.MAPS[src.DATA.key]=src.DATA
if src.world~=nil then W.WORLDS[src.DATA.key]=src.world end
end
end
local D=W.MAPS.vespergrand
function W.map_here(key)return OF.mappacks.has(key or W.KEY)end
W.KEY="vespergrand"
W.STATE_KEY="ofHzWorld"
W.PACKET_GIVE="hzgive"
W.MODEL_SCALE=0.25
local function ao(name,...)
local world=W.WORLDS[W.KEY]
local fn=world~=nil and world[name]or nil
if type(fn)~="function"then return nil end
return fn(...)
end
W.map_hook=ao
function W.island_far(x,y,z)
return ao("island_far",x,y,z)==true
end
function W.no_walk(x,y,z)
return ao("no_walk",x,y,z)==true
end
W.CELL=160
W.INSET=25
W.DOOR_SCALE_FROM=4
W.WALL_SHARE=0.6
W.BOX_PRICE,W.BARGAIN_PRICE=900,75
W.IDLE,W.ROLL,W.OFFER,W.LEAVE,W.LAND,W.FADE=0,1,2,3,4,5
W.ROLL_FRAMES,W.OFFER_FRAMES,W.LEAVE_FRAMES,W.LAND_FRAMES=120,240,120,45
W.FADE_FRAMES=40
W.JESTER_FROM,W.JESTER_TO=4,12
W.DROP_FIRST,W.DROP_GROW,W.DROP_ROUND=1800,1.15,1.06
W.DROPS_A_ROUND,W.DROPS_ON_GROUND=4,2
W.DROP_LIFE,W.DROP_BLINK=25*30,5*30
W.BUFF_FRAMES=30*30
W.PICK_REACH=95
local function now()
return OF.gamemodes.room_now()
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,v=pcall(fn,...)
if ok then return v end
return nil
end
local function model(name)
return at_load("smlua_model_util_get_id",name)
end
local function b5(d)
return math.floor((d or 0)*65536/360)%0x10000
end
W.BOX_POOL=W.BOX_POOL or{}
W.boxKeysOf,W.boxKeys,W.boxKeysMade=nil,nil,0
function W.box_keys()
if W.boxKeys==nil or W.boxKeysOf~=W.BOX_POOL then
local keys={}
for k in pairs(W.BOX_POOL)do keys[#keys+1]=k end
table.sort(keys)
W.boxKeys,W.boxKeysOf=keys,W.BOX_POOL
W.boxKeysMade=W.boxKeysMade+1
end
return W.boxKeys
end
function W.add_box_gun(dX,cU,bG)
if type(dX)~="string"then return false end
W.boxKeys=nil
bG=bG or{}
W.BOX_POOL[dX]={weight=math.max(0,tonumber(cU)or 10),power=bG.power==true,
unique=bG.unique==true}
return true
end
for _,g in ipairs({{"mpistol",12},{"smg",12},{"ar",12},{"shotgun",12},{"lmg",8},
{"hmg",6},{"sniper",8}})do
if W.BOX_POOL[g[1]]==nil then W.add_box_gun(g[1],g[2])end
end
W.EXTRA_WALLS=W.EXTRA_WALLS or{}
function W.add_wall(b6)
if type(b6)~="table"or type(b6.key)~="string"or type(b6.gun)~="string"then return false end
W.EXTRA_WALLS[b6.key]=b6
return true
end
function W.spot(key)
for _,s in ipairs(D~=nil and D.spots or{})do
if s[1]==key then return{x=s[3],y=s[4],z=s[5],yaw=s[6],room=s[2]}end
end
return nil
end
W.HOOKS=W.HOOKS or{}
function W.on(bH,fn)
W.HOOKS[bH]=W.HOOKS[bH]or{}
table.insert(W.HOOKS[bH],fn)
end
local function aC(dB,a,b)
for _,fn in ipairs(W.HOOKS[dB]or{})do pcall(fn,a,b)end
end
local function inside(r,x,z)
return x>=r[1]and x<=r[2]and z>=r[3]and z<=r[4]
end
local function ak(a,b)return-math.floor(-a/b)end
function W.build_graph(data)
local C,a9=W.CELL,W.INSET
local nodes,at,links={},{},{}
local bj={}
local function add(x,y,z,room,ef,key)
key=key or(x..":"..z..":"..y)
if at[key]~=nil then return at[key]end
nodes[#nodes+1]={id=#nodes+1,x=x,y=y,z=z,room=room}
at[key]=#nodes
bj[#nodes]=ef
return#nodes
end
local function ci(level,x,z)
for _,room in ipairs(data.rooms)do
if room.y==level then
local b7=false
for _,r in ipairs(room.rects)do if inside(r,x,z)then b7=true end end
if b7 then
local cv=false
for _,h in ipairs(room.holes)do if inside(h,x,z)then cv=true end end
if not cv then return room.key,nil end
end
end
end
for _,p in ipairs(data.passages)do
if p[7]==level and inside({p[3],p[4],p[5],p[6]},x,z)then return p[1],p[8]or nil end
end
return nil,nil
end
local aD={}
for _,room in ipairs(data.rooms)do
for _,r in ipairs(room.rects)do
for fL=ak(r[1]+a9,C),math.floor((r[2]-a9)/C)do
for fM=ak(r[3]+a9,C),math.floor((r[4]-a9)/C)do
local x,z=fL*C,fM*C
local cw=false
for _,h in ipairs(room.holes)do if inside(h,x,z)then cw=true end end
if not cw then
local y=room.y
for _,rr in ipairs(room.raised)do
if inside(rr,x,z)then y=room.y+rr[5]end
end
local i=add(x,y,z,room.key,nil,x..":"..z..":"..room.y)
aD[i]=room.y
end
end
end
end
end
for _,p in ipairs(data.passages)do
for e_=ak(p[3],C),math.floor(p[4]/C)do
for e0=ak(p[5],C),math.floor(p[6]/C)do
local i=add(e_*C,p[7],e0*C,p[1],p[8]or nil,(e_*C)..":"..(e0*C)..":"..p[7])
aD[i]=p[7]
end
end
end
local order={}
for key,i in pairs(at)do order[#order+1]={key=key,i=i}end
table.sort(order,function(a,b)return a.i<b.i end)
for _,e in ipairs(order)do
local n=nodes[e.i]
local level=aD[e.i]
if level~=nil then
for _,d in ipairs({{C,0},{0,C}})do
local j=at[(n.x+d[1])..":"..(n.z+d[2])..":"..level]
if j~=nil and math.abs(nodes[j].y-n.y)<=90 then
local cj=bj[e.i]or bj[j]
local ok=true
for _,t in ipairs({0.25,0.5,0.75})do
local room,pd=ci(level,n.x+d[1]*t,n.z+d[2]*t)
if room==nil then ok=false break end
cj=cj or pd
end
if ok then links[#links+1]={e.i,j,cj}end
end
end
end
end
for _,s in ipairs(data.stairs)do
local r=s.rect
local bk=s.rises=="-z"or s.rises=="+z"
local lo,hi=r[1],r[2]
local col
if bk then
lo,hi=r[3],r[4]
col=math.floor((r[1]+r[2])/2/C+0.5)*C
else
col=math.floor((r[3]+r[4])/2/C+0.5)*C
end
local chain={}
for c=ak(lo,C),math.floor(hi/C)do
local u=c*C
local eg=(s.rises=="-z"or s.rises=="-x")and(hi-u)/(hi-lo)or(u-lo)/(hi-lo)
local y=s.y0+(s.y1-s.y0)*eg
local x,z=col,u
if not bk then x,z=u,col end
chain[#chain+1]=add(x,y,z,s.below,nil,"stair:"..s.key..":"..c)
end
for k=1,#chain-1 do links[#links+1]={chain[k],chain[k+1],nil}end
local cV,top,cW,cX=chain[1],chain[#chain],-1,1
if s.rises=="-z"or s.rises=="-x"then cV,top,cW,cX=chain[#chain],chain[1],1,-1 end
for _,e in ipairs({{cV,s.y0,cW,"foot"},{top,s.y1,cX,"top"}})do
local n=nodes[e[1]]
for k=1,3 do
local x,z=n.x,n.z
if bk then z=z+e[3]*k*C else x=x+e[3]*k*C end
local j=at[x..":"..z..":"..e[2]]
if j~=nil then
links[#links+1]={e[1],j,(s.gate==e[4])and s.door or nil}
break
end
end
end
end
return{nodes=nodes,links=links}
end
local S={open={},power=false,box=nil,extra={},drops={},buffs={},fx={n=0,kind=""},
bought={},held={},nextId=1,roundDrops=0,roll=1,round=0,dirty=false,game=nil,
text=nil,earned=0,need=1800,cycle={},boxMoved=false,fund={}}
W.host=S
local function ax(n)
S.roll=(S.roll*1103515245+12345)%2147483648
return math.floor(S.roll/65536)%n
end
local function aE(key)
for _,d in ipairs(D~=nil and D.doors or{})do
if d[1]==key then return d end
end
return nil
end
function W.rooms_open(open)
open=open or S.open
local aq={[D.start]=true}
local changed=true
while changed do
changed=false
local function join(a,b,ck)
if ck~=nil and ck~=false and not open[ck]then return end
if aq[a]and not aq[b]then aq[b]=true changed=true end
if aq[b]and not aq[a]then aq[a]=true changed=true end
end
for _,p in ipairs(D.passages)do join(p[1],p[2],p[8])end
for _,s in ipairs(D.stairs)do join(s.below,s.above,s.door)end
for _,d in ipairs(D.doors)do join(d[3],d[4],d[1])end
if D.lifts~=nil and(S.power or W.view().power)then
for _,l in ipairs(D.lifts)do join(l[1],l[2],nil)end
end
end
return aq
end
W.ACTIVE_HOPS,W.ACTIVE_EVERY,W.ACTIVE_WIDEN=1,15,90
W.activeRooms=nil
local a0={at=-999,noneFrom=nil}
function W.rooms_at(x,y,z)
local out={}
for _,r in ipairs(D.rooms)do
if y>=r.y-150 and y<r.y+450 then
for _,bI in ipairs(r.rects)do
if x>=bI[1]and x<=bI[2]and z>=bI[3]and z<=bI[4]then
out[#out+1]=r.key
break
end
end
end
end
for _,cY in ipairs(D.stairs)do
local bJ=cY.rect
if x>=bJ[1]and x<=bJ[2]and z>=bJ[3]and z<=bJ[4]and y>=cY.y0-100 and y<=cY.y1+100 then
out[#out+1]=cY.below
out[#out+1]=cY.above
end
end
return out
end
function W.rooms_active(points,eh,open)
open=open or S.open
local bK=W.rooms_open(open)
local ay={}
for _,p in ipairs(points)do
for _,room in ipairs(W.rooms_at(p.x,p.y,p.z))do
if bK[room]then ay[room]=true end
end
end
for _=1,eh or W.ACTIVE_HOPS do
local before={}
for room in pairs(ay)do before[room]=true end
local function cZ(a,b,cl)
if cl~=nil and cl~=false and not open[cl]then return end
if before[a]and bK[b]then ay[b]=true end
if before[b]and bK[a]then ay[a]=true end
end
for _,p in ipairs(D.passages)do cZ(p[1],p[2],p[8])end
for _,ei in ipairs(D.stairs)do cZ(ei.below,ei.above,ei.door)end
for _,d in ipairs(D.doors)do cZ(d[3],d[4],d[1])end
end
return ay
end
function W.active_reset()
W.activeRooms,a0.at,a0.noneFrom=nil,-999,nil
end
local function aK(rooms)
for _,w in ipairs(D.windows)do if rooms[w[1]]then return true end end
for _,e in ipairs(D.entries or{})do if rooms[e[2]]then return true end end
return false
end
function W.active_frame()
local t=now()
if t-a0.at<W.ACTIVE_EVERY then return W.activeRooms end
a0.at=t
local points={}
for _,entry in ipairs(OF.horde.roster())do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil and OF.horde.targetable(entry.localIndex)then
points[#points+1]={x=m.pos.x,y=m.pos.y,z=m.pos.z}
end
end
local rooms=W.rooms_active(points,W.ACTIVE_HOPS)
if aK(rooms)then
a0.noneFrom=nil
W.activeRooms=rooms
return rooms
end
a0.noneFrom=a0.noneFrom or t
local b8=t-a0.noneFrom
if b8>=W.ACTIVE_WIDEN then
local wider=W.rooms_active(points,W.ACTIVE_HOPS+1)
if b8<2*W.ACTIVE_WIDEN and aK(wider)then
W.activeRooms=wider
else
W.activeRooms=nil
end
else
W.activeRooms=rooms
end
return W.activeRooms
end
function W.room_live(room)
if W.rooms_open()[room]~=true then return false end
return W.activeRooms==nil or W.activeRooms[room]==true
end
W.STATE_KEY2="ofHzWorld2"
local dC={o=true,p=true,b=true,e=true,u=true}
function W.pack(fN)
local dD,ground=W.pack_split(fN)
return dD..";"..ground
end
function W.pack_split(st)
st=st or S
local bL={}
for _,d in ipairs(D.doors)do
if st.open[d[1]]then bL[#bL+1]=d[1]end
end
local parts={"o="..table.concat(bL,"."),"p="..(st.power and 1 or 0)}
local ba={}
for _,d in ipairs(D.doors)do
local cm=st.fund~=nil and st.fund[d[1]]or nil
if cm~=nil and cm>0 and not st.open[d[1]]then ba[#ba+1]=d[1]..":"..math.floor(cm)end
end
if#ba>0 then parts[#parts+1]="u="..table.concat(ba,",")end
local b=st.box
if b~=nil then
parts[#parts+1]="b="..table.concat({math.floor(b.spot),math.floor(b.phase),
math.floor(math.max(0,b.left or 0)),b.gun or"-",math.floor(b.by or-1),math.floor(b.id or 0)},".")
end
local spots={}
for ej in pairs(st.extra or{})do spots[#spots+1]=ej end
table.sort(spots)
local bb={}
for _,c_ in ipairs(spots)do
local e=st.extra[c_]
bb[#bb+1]=table.concat({math.floor(c_),math.floor(e.phase),math.floor(math.max(0,e.left or 0)),
e.gun or"-",math.floor(e.by or-1),math.floor(e.id or 0)},".")
end
if#bb>0 then parts[#parts+1]="e="..table.concat(bb,",")end
local bM={}
local cx={}
for id in pairs(st.drops)do cx[#cx+1]=id end
table.sort(cx)
for _,id in ipairs(cx)do
local d=st.drops[id]
bM[#bM+1]=table.concat({math.floor(id),d.kind,math.floor(d.x),math.floor(d.y),
math.floor(d.z),math.floor(math.max(0,d.left))},":")
end
parts[#parts+1]="d="..table.concat(bM,",")
local bN={}
local bd={}
for kind in pairs(st.buffs)do bd[#bd+1]=kind end
table.sort(bd)
for _,kind in ipairs(bd)do
if st.buffs[kind]>0 then bN[#bN+1]=kind..":"..math.floor(st.buffs[kind])end
end
parts[#parts+1]="f="..table.concat(bN,",")
parts[#parts+1]="x="..st.fx.n.."."..(st.fx.kind~=""and st.fx.kind or"-")
local cy,ground={},{}
for _,part in ipairs(parts)do
local into=dC[string.sub(part,1,1)]and cy or ground
into[#into+1]=part
end
return table.concat(cy,";"),table.concat(ground,";")
end
function W.unpack(text)
local v={open={},power=false,box=nil,extra={},drops={},buffs={},fx={n=0,kind=""},
fund={}}
if type(text)~="string"or text==""then return v end
for part in string.gmatch(text,"[^;]+")do
local k,az=string.match(part,"^(%a)=(.*)$")
if k=="o"then
for ek in string.gmatch(az,"[^%.]+")do v.open[ek]=true end
elseif k=="u"then
for el,eo in string.gmatch(az,"([%w_]+):(%d+)")do v.fund[el]=tonumber(eo)end
elseif k=="p"then
v.power=az=="1"
elseif k=="b"then
local c0,phase,left,dY,by,id=string.match(az,"^(%d+)%.(%d+)%.(%d+)%.([^%.]+)%.(%-?%d+)%.(%d+)$")
if c0~=nil then
v.box={spot=tonumber(c0),phase=tonumber(phase),left=tonumber(left),
gun=dY~="-"and dY or nil,by=tonumber(by),id=tonumber(id)}
end
elseif k=="e"then
for row in string.gmatch(az,"[^,]+")do
local cn,phase,left,dZ,by,id=string.match(row,"^(%d+)%.(%d+)%.(%d+)%.([^%.]+)%.(%-?%d+)%.(%d+)$")
if cn~=nil then
v.extra[tonumber(cn)]={spot=tonumber(cn),phase=tonumber(phase),left=tonumber(left),
gun=dZ~="-"and dZ or nil,by=tonumber(by),id=tonumber(id)}
end
end
elseif k=="d"then
for row in string.gmatch(az,"[^,]+")do
local id,kind,x,y,z,left=string.match(row,"^(%d+):(%a+):(%-?%d+):(%-?%d+):(%-?%d+):(%d+)$")
if id~=nil then
v.drops[tonumber(id)]={kind=kind,x=tonumber(x),y=tonumber(y),z=tonumber(z),
left=tonumber(left)}
end
end
elseif k=="f"then
for row in string.gmatch(az,"[^,]+")do
local kind,left=string.match(row,"^(%a+):(%d+)$")
if kind~=nil then v.buffs[kind]=tonumber(left)end
end
elseif k=="x"then
local n,kind=string.match(az,"^(%d+)%.(.+)$")
if n~=nil then v.fx={n=tonumber(n),kind=kind~="-"and kind or""}end
end
end
return v
end
local function aa()
if not OF.gamemodes.room_hand()then return end
local cz,ground=W.pack_split(S)
local text=cz..";"..ground
if text~=S.text then
S.text=text
OF.util.publish(W.STATE_KEY,cz)
OF.util.publish(W.STATE_KEY2,ground)
end
end
W.publish=aa
function W.standing()
if OF.venues==nil or OF.venues.built~=W.KEY then return false end
local fK=OF.groups
return fK==nil or type(fK.mine)~="function"or fK.mine()~=fK.FREE
end
function W.anchor_key()
local modes=OF.gamemodes
if modes==nil or not OF.util.asks(modes,"round_anchor")or not modes.is_running()then return nil end
local anchor=modes.round_anchor()
local np=anchor~=nil and anchor~=0 and gNetworkPlayers[anchor]or nil
if np==nil or OF.venues==nil or type(OF.venues.at)~="function"then return nil end
return(OF.venues.at(np.currLevelNum,np.currAreaIndex or 1))
end
function W.here()
if W.standing()then return true end
return OF.gamemodes.room_hand()and W.KEY~=nil and W.anchor_key()==W.KEY
end
function W.live()
if OF.horde==nil or type(OF.horde.running)~="function"or not OF.horde.running()then return false end
return OF.gamemodes.state()==OF.gamemodes.ACTIVE and W.here()
end
local function players()
if OF.horde==nil then return 1 end
return math.max(1,#OF.horde.roster())
end
function W.door_price(base,count)
count=count or players()
local k=math.max(1,(count/W.DOOR_SCALE_FROM)^0.7)
return math.floor(base*k/50+0.5)*50
end
local V={text=nil,ground=nil,view=W.unpack(nil),seenAt=0}
function W.view()
local text=gGlobalSyncTable[W.STATE_KEY]
local ground=gGlobalSyncTable[W.STATE_KEY2]
if text~=V.text or ground~=V.ground then
V.text,V.ground=text,ground
local whole=text
if type(ground)=="string"and ground~=""then
whole=(type(text)=="string"and text~="")and(text..";"..ground)or ground
end
V.view=W.unpack(whole)
V.seenAt=now()
end
return V.view,V.seenAt
end
W.KIT={perk_iron="perk_foyer",perk_mend="perk_lounge",perk_quick="perk_ballroom",
perk_fall="perk_service",perk_stride="perk_turbine",bench="bench"}
function W.kit_spots()
local out={}
for kit,ep in pairs(D~=nil and D.kit or W.KIT)do
local s=W.spot(ep)
if s~=nil then out[kit]={x=s.x,y=s.y,z=s.z,yaw=b5(s.yaw)}end
end
return out
end
W.graph=nil
W.graphs={}
local function bl(d)
local place=OF.arena~=nil and OF.util.asks(OF.arena,"find")and OF.arena.find(d.key)or nil
local aL=W.graphs[d.key]
if aL==nil then
aL=W.build_graph(d)
W.graphs[d.key]=aL
end
local nodes,links={},{}
for _,n in ipairs(aL.nodes)do nodes[#nodes+1]={id=n.id,x=n.x,y=n.y,z=n.z}end
for _,l in ipairs(aL.links)do links[#links+1]={l[1],l[2],l[3]}end
local aT={}
for _,w in ipairs(d.windows)do
aT[#aT+1]={x=w[2],y=w[3],z=w[4],yaw=w[5],out={x=w[6],y=w[7],z=w[8]},
zone=w[1],depth=w[10],width=w[11],sill=w[12],head=w[13]}
end
local aU={}
for _,e in ipairs(d.entries or{})do
aU[#aU+1]={key=e[1],room=e[2],kind=e[3],x=e[4],y=e[5],z=e[6],yaw=e[7],
top=e[8]}
end
local was=D
D=d
local kit=W.kit_spots()
D=was
return OF.hordemaps.register(d.key,{
level=place~=nil and place.level or nil,area=1,
nodes=nodes,links=links,windows=aT,entries=aU,kit=kit,
entry_live=function(index)
local e=d.entries~=nil and d.entries[index]or nil
if e==nil or D~=d then return false end
return W.room_live(e[2])
end,
doorOpen=function(key)return S.open[key]==true end,
window_live=function(index)
local w=d.windows[index]
if w==nil or D~=d then return false end
return W.room_live(w[1])
end,
})
end
function W.register()
if OF.hordemaps==nil then return false end
local keys={}
for key in pairs(W.MAPS)do keys[#keys+1]=key end
table.sort(keys)
local any=false
for _,key in ipairs(keys)do
if W.map_here(key)and bl(W.MAPS[key])then any=true end
end
W.graph=W.graphs[W.KEY]
return any
end
local function give(e1,d_,share)
if not OF.gamemodes.room_hand()then return false end
local li=OF.util.local_from_global(e1)
if li==nil then return false end
if li==0 then
W.receive(d_,share)
return true
end
return OF.gamemodes.room_send(li,OF.packet_stamp({ofp=W.PACKET_GIVE,v=e1,g=d_,s=share}))
end
function W.receive(c1,share)
local H=OF.horde
if H==nil then return false end
if c1=="*"then
return H.refill(nil,1)
end
if(share or-1)<0 then
if H.give_gun(c1)then
H.sound(SOUND_GENERAL_COIN_SPURT or SOUND_MENU_CLICK_FILE_SELECT)
return true
end
return false
end
H.sound(SOUND_GENERAL_COIN or SOUND_MENU_CLICK_FILE_SELECT)
return H.refill(c1,share)
end
OF.packet_kind(W.PACKET_GIVE,{round=true,fields={v="gi",g="str",s="finite"}},function(data)
if not OF.gamemodes.from_room(data)then return end
local e2=gNetworkPlayers[0]
if e2==nil or data.v~=e2.globalIndex then return end
W.receive(data.g,data.s)
end)
local function a1(key,fO)
if S.open[key]then return false end
S.open[key]=true
S.dirty=true
aC("door_open",key,fO)
return true
end
W.DOOR_CHUNK=250
function W.door_chunk(cA,count)
count=count or players()
if count<=1 then return cA end
return math.max(W.DOOR_CHUNK,math.floor(cA/4/50+0.5)*50)
end
function W.buy_door(e3,key)
local d=aE(key)
if d==nil or S.open[key]then return false,"It is open."end
if d[6]=="electric"then return false,"It needs the power."end
if d[6]=="powered"and not S.power then return false,"It needs the power."end
local bO=W.door_price(d[5])
S.fund=S.fund or{}
local bn=S.fund[key]or 0
local c2=math.min(W.door_chunk(bO),bO-bn)
if c2>0 and not OF.horde.spend(e3,c2,"door")then return false,"Not enough points."end
bn=bn+math.max(0,c2)
S.fund[key]=bn
S.dirty=true
if bn>=bO then
S.fund[key]=nil
a1(key,e3)
end
aa()
return true
end
local function aV(fP,e4)
local b=S.bought[fP]
return b~=nil and b[e4]or nil
end
function W.buy_wall(gi,wall,eq)
if wall.power and not S.power then return false,"It needs the power."end
if eq then
local dE=W.ammo_price(wall)
if not OF.horde.spend(gi,dE,"ammo")then return false,"Not enough points."end
S.bought[gi]=S.bought[gi]or{}
local _,round=OF.horde.state()
local share=aV(gi,wall.gun)==round and 1 or W.WALL_SHARE
S.bought[gi][wall.gun]=round
give(gi,wall.gun,share)
return true
end
if not OF.horde.spend(gi,wall.price,"wall")then return false,"Not enough points."end
give(gi,wall.gun,-1)
return true
end
function W.power_on()
if not W.here()then
local _,round=OF.horde.state()
return(round or 0)>=6
end
return W.view().power==true
end
function W.pull_lever(e5)
if S.power then return false,"The power is on."end
S.power=true
for _,d in ipairs(D.doors)do
if d[6]=="electric"then a1(d[1],e5)end
end
if OF.util.asks(OF.modifiers,"set_round_level")then OF.modifiers.set_round_level("dark",0)end
aC("power_on",e5)
aa()
return true
end
local function a2(cO)
local out={}
for i,s in ipairs(D.box)do
if s[1]~="roof"or cO then out[#out+1]=i end
end
return out
end
function W.box_price()
return(S.buffs.bargain or 0)>0 and W.BARGAIN_PRICE or W.BOX_PRICE
end
function W.pick_gun(c3,power,er,n)
local keys={}
for e6 in pairs(c3)do keys[#keys+1]=e6 end
table.sort(keys)
local list,total={},0
for _,cB in ipairs(keys)do
local e=c3[cB]
local dF=OF.arms==nil or OF.arms.WEAPONS==nil or OF.arms.WEAPONS[cB]~=nil
if dF and e.weight>0 and(power or not e.power)and not(e.unique and er[cB]~=nil)then
list[#list+1]={gun=cB,w=e.weight}
total=total+e.weight
end
end
if total<=0 then return nil end
local co=(n or 0)%total
for _,e in ipairs(list)do
if co<e.w then return e.gun end
co=co-e.w
end
return list[#list].gun
end
local function a3(es)
S.box={spot=es,phase=W.IDLE,left=0,gun=nil,by=-1,id=(S.box and S.box.id or 0),
uses=0,leaveAfter=W.JESTER_FROM+ax(W.JESTER_TO-W.JESTER_FROM+1),price=0}
end
function W.use_box(cP,c4)
local b=S.box
if c4~=nil then b=S.extra[c4]end
if b==nil then return false end
if b.phase==W.OFFER then
if b.by~=cP then return false,"Someone else's roll."end
local cC=b.gun
if cC~=nil then
local c5=W.BOX_POOL[cC]
if c5~=nil and c5.unique then S.held[cC]=cP end
give(cP,cC,-1)
end
b.phase,b.left,b.gun=W.IDLE,0,nil
aa()
return true
end
if b.phase~=W.IDLE then return false,"The crate is busy."end
local cD=W.box_price()
if not OF.horde.spend(cP,cD,"box")then return false,"Not enough points."end
b.uses=b.uses+1
b.id=(b.id%9999)+1
b.by,b.price=cP,cD
b.phase,b.left=W.ROLL,W.ROLL_FRAMES
b.uses=b.uses or 0
if b~=S.box then b.leaveAfter=1e9 end
if b.uses>=(b.leaveAfter or 1e9)and(S.buffs.bargain or 0)<=0 then
b.gun="jester"
else
local et=OF.hordearms
if et~=nil and type(et.box_pick)=="function"then
local ok,e7=pcall(et.box_pick,ax(100000)/100000,{})
b.gun=ok and e7 or nil
end
if b.gun==nil then b.gun=W.pick_gun(W.BOX_POOL,S.power,S.held,ax(100000))end
end
aC("box_roll",cP,b.gun)
aa()
return true
end
local function bo(b)
if b==nil or b.phase==W.IDLE then return false end
b.left=b.left-1
if b.left>0 then return false end
if b.phase==W.ROLL then
if b.gun=="jester"then
OF.horde.award(b.by,b.price,"refund")
b.phase,b.left=W.LEAVE,W.LEAVE_FRAMES
else
b.phase,b.left=W.OFFER,W.OFFER_FRAMES
end
elseif b.phase==W.OFFER then
b.phase,b.left,b.gun=W.IDLE,0,nil
elseif b.phase==W.LEAVE then
local spots=a2(false)
local aA={}
for _,i in ipairs(spots)do if i~=b.spot then aA[#aA+1]=i end end
local id=b.id
S.boxMoved=true
a3(aA[ax(#aA)+1]or b.spot)
S.box.id=id
S.box.phase,S.box.left=W.LAND,W.LAND_FRAMES
elseif b.phase==W.LAND then
b.phase,b.left=W.IDLE,0
elseif b.phase==W.FADE then
b.gone=true
end
return true
end
function W.bargain_crates()
local on=(S.buffs.bargain or 0)>0
local changed=false
if on then
for _,bp in ipairs(a2(true))do
if S.extra[bp]==nil and(S.box==nil or S.box.spot~=bp)then
S.extra[bp]={spot=bp,phase=W.LAND,left=W.LAND_FRAMES,gun=nil,by=-1,
id=bp*1000+ax(900),uses=0,leaveAfter=1e9,price=0}
changed=true
end
end
else
for _,b in pairs(S.extra)do
if b.phase==W.IDLE then
b.phase,b.left=W.FADE,W.FADE_FRAMES
changed=true
end
end
end
for eu,b in pairs(S.extra)do
if bo(b)then changed=true end
if b.gone then
S.extra[eu]=nil
changed=true
end
end
return changed
end
local function b9()
local changed=bo(S.box)
if W.bargain_crates()then changed=true end
if changed then aa()end
end
W.POWERUPS=W.POWERUPS or{}
W.POWERUP_ORDER=W.POWERUP_ORDER or{}
function W.add_powerup(kind,d0)
if type(kind)~="string"or type(d0)~="table"then return false end
if W.POWERUPS[kind]==nil then table.insert(W.POWERUP_ORDER,kind)end
W.POWERUPS[kind]=d0
return true
end
local function ap(fn)
for _,entry in ipairs(OF.horde.roster())do fn(entry.np.globalIndex,entry.localIndex)end
end
W.add_powerup("sweep",{name="Clean Sweep",weight=16,apply=function()
local list=OF.hordeai.host~=nil and OF.hordeai.host.list or{}
for i=#list,1,-1 do
local z=list[i]
local kind=OF.hordeai.KINDS[z.kind]
if z.state~=OF.hordeai.DEAD and not(kind~=nil and kind.special and z.hp>z.maxHp*0.5)
and not(kind~=nil and kind.boss)then
OF.hordeai.damage(z.id,z.hp+1,nil,"chest",1,false)
end
end
ap(function(fQ)OF.horde.award(fQ,400,"powerup")end)
end})
W.add_powerup("double",{name="Double Pay",weight=22,buff=true})
W.add_powerup("onetouch",{name="One-Touch",weight=16,buff=true})
W.add_powerup("bargain",{name="Bargain Hour",weight=10,buff=true})
W.add_powerup("hammer",{name="Hammer & Nails",weight=22,apply=function()
for i in ipairs(OF.hordemaps.windows()or{})do OF.hordeai.set_boards(i,OF.hordemaps.BOARDS)end
ap(function(fR)OF.horde.award(fR,200,"powerup")end)
end})
W.add_powerup("belts",{name="Full Belts",weight=6,apply=function()
ap(function(fS)give(fS,"*",1)end)
end})
W.add_powerup("tinker",{name="Tinker's Token",weight=0,apply=function(e8)
local ha=OF.hordearms
if e8~=nil and ha~=nil and type(ha.give_token)=="function"then ha.give_token(e8)end
end})
function W.drop_powerup(kind,x,y,z)
if not OF.gamemodes.room_hand()or W.POWERUPS[kind]==nil then return nil end
local id=S.nextId
S.nextId=(S.nextId%999)+1
S.drops[id]={kind=kind,x=x,y=y,z=z,left=W.DROP_LIFE}
OF.horde.add_use(W.pickup_def(id,x,y,z))
aa()
return id
end
local function bP()
local al={}
for _,kind in ipairs(W.POWERUP_ORDER)do al[#al+1]=kind end
for i=#al,2,-1 do
local j=ax(i)+1
al[i],al[j]=al[j],al[i]
end
for _,kind in ipairs(al)do S.cycle[#S.cycle+1]=kind end
end
function W.next_drop(round,cQ)
for pass=1,2 do
for i,kind in ipairs(S.cycle)do
if W.drop_allowed(kind,round,cQ)then
table.remove(S.cycle,i)
return kind
end
end
if pass==1 and#S.cycle<#W.POWERUP_ORDER then bP()end
end
return nil
end
function W.drop_allowed(kind,round,cR)
local d1=W.POWERUPS[kind]
if d1~=nil and d1.weight==0 then return false end
if kind=="belts"and((round or 0)<=3 or cR)then return false end
if kind=="bargain"and not(S.power or S.boxMoved)then return false end
return W.POWERUPS[kind]~=nil
end
OF.horde.on("points",function(fT,delta,why)
local _=fT
if not W.here()or type(delta)~="number"or delta<=0 then return end
if why=="refund"or why=="powerup"then return end
S.earned=S.earned+delta
end)
function W.take_powerup(id,e9)
local d=S.drops[id]
if d==nil then return false end
S.drops[id]=nil
OF.horde.remove_use("pu_"..id)
local c6=W.POWERUPS[d.kind]
if c6.buff then S.buffs[d.kind]=W.BUFF_FRAMES end
if type(c6.apply)=="function"then pcall(c6.apply,e9)end
S.fx={n=(S.fx.n%999)+1,kind=d.kind}
aC("powerup",d.kind,e9)
aa()
return true
end
function W.pickup_def(id,x,y,z)
return{key="pu_"..id,x=x or 0,y=y or 0,z=z or 0,reach=W.PICK_REACH+40,
shows=function()return false end,
prompt=function()return""end,
use=function(fU)return W.take_powerup(id,fU)end,
pickup=id}
end
local function bz()
local changed=false
for id,d in pairs(S.drops)do
d.left=d.left-1
if d.left<=0 then
S.drops[id]=nil
OF.horde.remove_use("pu_"..id)
changed=true
end
end
for kind,left in pairs(S.buffs)do
if left>0 then
S.buffs[kind]=left-1
if S.buffs[kind]<=0 then changed=true end
end
end
if changed or(now()%30==0 and(next(S.drops)~=nil or next(S.buffs)~=nil))then aa()end
end
table.insert(OF.horde.PAY_SCALES,function(gP,n,why)
if(S.buffs.double or 0)>0 and W.here()then return 2 end
return 1
end)
table.insert(OF.hordeai.DAMAGE_SCALES,function(fa)
if(S.buffs.onetouch or 0)>0 and W.here()then
local kind=OF.hordeai.KINDS[fa.kind]
if kind~=nil and kind.noOneTouch then return 1 end
return 1000
end
return 1
end)
OF.horde.on("zombie_killed",function(gQ,a4)
if not W.here()or a4==nil then return end
local HK=OF.hordekinds
if HK~=nil and type(HK.special_now)=="function"and HK.special_now()~=nil then
local _,_,left=OF.horde.state()
if(left or 0)==0 and OF.hordeai.alive_count()<=1 then
W.drop_powerup("belts",a4.x,a4.y,a4.z)
return
end
end
if a4.byTrap then return end
if S.roundDrops>=W.DROPS_A_ROUND then return end
local aF=0
for _ in pairs(S.drops)do aF=aF+1 end
if aF>=W.DROPS_ON_GROUND then return end
if S.earned<S.need then return end
local cS=HK~=nil and type(HK.special_now)=="function"and HK.special_now()~=nil
local kind=W.next_drop(S.round,cS)
if kind==nil then return end
S.earned,S.need=0,math.floor(S.need*W.DROP_GROW+0.5)
S.roundDrops=S.roundDrops+1
W.drop_powerup(kind,a4.x,a4.y,a4.z)
end)
OF.horde.on("round_start",function(round)
S.roundDrops,S.round=0,round or 0
if(round or 0)>1 then S.need=math.floor(S.need*W.DROP_ROUND+0.5)end
end)
OF.horde.on("player_dead",function(fV)
for fc,c7 in pairs(S.held)do
if c7==fV then S.held[fc]=nil end
end
end)
local bQ={}
local function av()
local fd=gNetworkPlayers[0]
return fd~=nil and fd.globalIndex or-1
end
local function bq(fe)
local A=OF.arms
if A==nil or A.state==nil or A.state.slots==nil then return false end
for _,ev in ipairs(A.state.slots)do
if ev.key==fe then return true end
end
return false
end
local function aG(d2)
local w=OF.arms~=nil and OF.arms.WEAPONS~=nil and OF.arms.WEAPONS[d2]or nil
return w~=nil and OF.lang.t(w.name)or d2
end
local function bB(name,...)
local ew=OF.hordearms
if ew==nil or type(ew[name])~="function"then return nil end
local ok,v=pcall(ew[name],...)
return ok and v or nil
end
function W.ammo_price(wall)
return bB("ammo_price",wall.gun,false)or math.floor(wall.price/2)
end
function W.walls()
local out={}
for _,b in ipairs(D.buys)do
out[#out+1]={key=b[1],x=b[3],y=b[4],z=b[5],yaw=b[6],gun=b[7],
price=bB("wall_price",b[7])or b[8],power=b[7]=="lmg"}
end
local keys={}
for key in pairs(W.EXTRA_WALLS)do keys[#keys+1]=key end
table.sort(keys)
for _,key in ipairs(keys)do out[#out+1]=W.EXTRA_WALLS[key]end
return out
end
local function ae(x,z,yaw,out)
return x+math.sin(math.rad(yaw))*out,z+math.cos(math.rad(yaw))*out
end
local function add(d3)
bQ[#bQ+1]=d3.key
OF.horde.add_use(d3)
end
function W.add_uses()
W.remove_uses()
for _,d in ipairs(D.doors)do
local key,name,base,kind=d[1],d[2],d[5],d[6]
add({key="door_"..key,x=(d[7]+d[8])/2,y=d[9],z=(d[11]+d[12])/2,reach=300,
shows=function()return not W.view().open[key]end,
prompt=function()
if kind=="electric"then return OF.lang.t("It needs the power")end
if kind=="powered"and not W.view().power then return OF.lang.t("It needs the power")end
local aM=W.door_price(base)
local bR=W.view().fund[key]or 0
local d4=math.min(W.door_chunk(aM),aM-bR)
if d4>=aM-bR then return OF.lang.fill("Y - @ (@)",OF.lang.t(name),aM-bR)end
return OF.lang.fill("Y - @ (@)",OF.lang.t(name),tostring(d4).." of "..tostring(aM-bR))
end,
use=function(fW)return W.buy_door(fW,key)end})
end
for _,wall in ipairs(W.walls())do
local x,z=ae(wall.x,wall.z,wall.yaw,90)
local w=wall
local HA=OF.hordearms
local eA=HA~=nil and HA.GUNS~=nil and HA.GUNS[w.gun]~=nil and HA.GUNS[w.gun].item==true
add({key="wall_"..w.key.."_a",x=x,y=w.y-230,z=z,reach=150,
shows=function()return bq(w.gun)and not eA end,
prompt=function()
if w.power and not W.view().power then return OF.lang.t("It needs the power")end
return OF.lang.fill("Y - ammo (@)",W.ammo_price(w))
end,
use=function(fX)return W.buy_wall(fX,w,true)end})
add({key="wall_"..w.key.."_g",x=x,y=w.y-230,z=z,reach=150,
shows=function()return not bq(w.gun)end,
prompt=function()
if w.power and not W.view().power then return OF.lang.t("It needs the power")end
return OF.lang.fill("Y - @ (@)",aG(w.gun),w.price)
end,
use=function(fY)return W.buy_wall(fY,w,false)end})
end
local p=D.power
add({key="power",x=p[1],y=p[2],z=p[3]+60,reach=160,
shows=function()return not W.view().power end,
prompt=function()return OF.lang.t("Y - turn the power on")end,
use=function(fZ)return W.pull_lever(fZ)end})
add({key="box",x=0,y=0,z=0,reach=170,
shows=function()
local b=W.view().box
if b==nil then return false end
return b.phase==W.IDLE or(b.phase==W.OFFER and b.by==av())
end,
prompt=function()
local v=W.view()
local b=v.box
if b~=nil and b.phase==W.OFFER then return OF.lang.fill("Y - take the @",aG(b.gun))end
local dG=(v.buffs.bargain or 0)>0 and W.BARGAIN_PRICE or W.BOX_PRICE
return OF.lang.fill("Y - the Curio Crate (@)",dG)
end,
use=function(f_)return W.use_box(f_)end})
for i,bS in ipairs(D.box)do
local f0,f1=ae(bS[3],bS[5],bS[6],110)
add({key="box_x"..i,x=f0,y=bS[4],z=f1,reach=170,
shows=function()
local b=W.view().extra[i]
if b==nil then return false end
return b.phase==W.IDLE or(b.phase==W.OFFER and b.by==av())
end,
prompt=function()
local b=W.view().extra[i]
if b~=nil and b.phase==W.OFFER then return OF.lang.fill("Y - take the @",aG(b.gun))end
return OF.lang.fill("Y - the Curio Crate (@)",W.BARGAIN_PRICE)
end,
use=function(f2)return W.use_box(f2,i)end})
end
W.box_use=OF.horde.USES["box"]
W.works_uses(add)
ao("uses",add)
end
function W.remove_uses()
for _,key in ipairs(bQ)do OF.horde.remove_use(key)end
for key in pairs(OF.horde.USES or{})do
if string.sub(key,1,3)=="pu_"then OF.horde.remove_use(key)end
end
bQ={}
W.box_use=nil
end
W.MODELS={
crate=model("of_hz_crate_geo"),lid=model("of_hz_lid_geo"),beam=model("of_hz_beam_geo"),
jester=model("of_hz_jester_geo"),lever=model("of_hz_lever_geo"),handle=model("of_hz_handle_geo"),
rotor=model("of_hz_rotor_geo"),lampOff=model("of_hz_lamp_off_geo"),lampOn=model("of_hz_lamp_on_geo"),
chalkAny=model("of_hz_chalk_any_geo"),
leaf=model("of_blk_doordouble_geo"),plank=model("of_blk_darkplanks_geo"),crateBlk=model("of_blk_crate_geo"),
beamBlk=model("of_blk_beamdark_geo"),shutter=model("of_blk_steelcorrugated_geo"),
carousel=model("of_hz_gf_carousel_geo"),carouselLit=model("of_hz_gf_carousel_lit_geo"),
wheel=model("of_hz_gf_wheel_geo"),wheelLit=model("of_hz_gf_wheel_lit_geo"),
cabin=model("of_hz_gf_cabin_geo"),stand=model("of_hz_gf_stand_geo"),
stringOff=model("of_hz_gf_string_geo"),stringOn=model("of_hz_gf_string_lit_geo"),
}
W.LAMP_LOOKS={
string={off="stringOff",on="stringOn",scale=1.0},
hang={off="lampOff",on="lampOn",scale=1.4},
work={off="lampOff",on="lampOn",scale=1.4},
}
W.RIDE_TURN={carousel=600,wheel=1800}
W.RIDE_SPINUP=0.01
W.WHEEL_CABINS,W.WHEEL_R=12,1150
W.TOKENS={}
for _,kind in ipairs({"sweep","double","onetouch","bargain","hammer","belts","tinker"})do
W.TOKENS[kind]=model("of_hz_pu_"..kind.."_geo")
end
W.CHALK={}
for _,d5 in ipairs({"pistol","mpistol","smg","ar","lmg","hmg","shotgun","sniper","pike","cleaver"})do
W.CHALK[d5]=model("of_hz_chalk_"..d5.."_geo")
end
local aw={}
local function am(cE)
if aw[cE]==nil then aw[cE]=model("of_wpn_"..tostring(cE).."_geo")or false end
return aw[cE]or nil
end
local T={built=false,all={},doors={},lamps={},walls={},tokens={},crate=nil,lid=nil,
beam=nil,show=nil,jester=nil,lever=nil,handle=nil,rotor=nil,powerAt=nil,boxSeen=nil,
fxSeen=0,spin=0,rotorSpeed=0,tokenSeen={},rides={}}
W.props=T
local function ag(o)
if OF.util~=nil and type(OF.util.owns)=="function"then return OF.util.owns(o)end
return o~=nil and o.activeFlags~=nil and o.activeFlags~=0
end
local function spawn(m,x,y,z)
if m==nil or OF.slots==nil then return nil end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,m,x,y,z,function(o)
o.oIntangibleTimer=-1
o.oInteractType=0
o.oCollisionDistance=0
end)
if o~=nil then T.all[#T.all+1]=o end
return o
end
local function put(o,x,y,z,cF,yaw,c8,sx,f3,f4)
if not ag(o)then return end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=cF or 0,yaw or 0,c8 or 0
local aN=o.header.gfx
aN.pos.x,aN.pos.y,aN.pos.z=x,y,z
aN.angle.x,aN.angle.y,aN.angle.z=cF or 0,yaw or 0,c8 or 0
aN.scale.x,aN.scale.y,aN.scale.z=sx or 1,f3 or sx or 1,f4 or sx or 1
end
local function show(o,on)
if not ag(o)then return end
local cp=o.header.gfx.node
local flags=tonumber(cp.flags)or 0
local aO=GRAPH_RENDER_ACTIVE or 1
if on and not OF.util.has_flag(flags,aO)then cp.flags=flags|aO end
if not on and OF.util.has_flag(flags,aO)then cp.flags=flags&~aO end
end
local function ah(o,m)
if ag(o)and m~=nil and OF.slots~=nil then OF.slots.set_model(o,m)end
end
local bT="of_ak_box_col"
local function bU(o)
o.oFlags=(o.oFlags or 0)|(OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
o.collisionData=at_load("smlua_collision_util_get",bT)
o.oCollisionDistance=1200
o.oIntangibleTimer=-1
end
local function bV(o)
if o.oAction==0 then OF.util.optional("load_object_collision_model",nil)end
end
if type(hook_behavior)=="function"then
W.SOLID_BHV=hook_behavior(nil,OBJ_LIST_SURFACE,false,bU,bV,"of hz door solid")
end
W.DEBRIS_TOP=560
local function solid(ff,fg,fh,f5,z0,fi)
if W.SOLID_BHV==nil or OF.slots==nil then return nil end
local o=OF.slots.spawn_non_sync(W.SOLID_BHV,E_MODEL_NONE or 0,(ff+fg)/2,fh,(z0+fi)/2,function(o)
o.oAction=0
end)
if o~=nil then
OF.util.optional("obj_scale_xyz",nil,o,(fg-ff)/200,(f5-fh)/200,(fi-z0)/200)
T.all[#T.all+1]=o
end
return o
end
local function bW(d)
local key,kind=d[1],d[6]
local x0,x1,y0,y1,z0,z1=d[7],d[8],d[9],d[10],d[11],d[12]
local c9=(x1-x0)>=(z1-z0)
local top=y1
if kind=="debris"then
top=y0+W.DEBRIS_TOP
local bX=OF.util.optional("find_ceil_height",nil,(x0+x1)/2,y0+80,(z0+z1)/2)
if type(bX)=="number"and bX>y1 and bX<y0+W.DEBRIS_TOP then top=bX end
end
local br={key=key,kind=kind,box={x0,x1,y0,y1,z0,z1},alongX=c9,parts={},
solid=solid(x0,x1,y0,top,z0,z1),t=0,openAt=nil,seeds={}}
if kind=="door"or kind=="powered"then
for eB=1,2 do br.parts[eB]=spawn(W.MODELS.leaf,(x0+x1)/2,y0,(z0+z1)/2)end
elseif kind=="electric"then
br.parts[1]=spawn(W.MODELS.shutter,(x0+x1)/2,y0,(z0+z1)/2)
else
local seed=0
for c in string.gmatch(key,".")do seed=(seed*31+string.byte(c))%9973 end
for i=1,6 do
local m=(i%3==0)and W.MODELS.crateBlk or((i%3==1)and W.MODELS.beamBlk or W.MODELS.plank)
br.parts[i]=spawn(m,(x0+x1)/2,y0,(z0+z1)/2)
br.seeds[i]=(seed*(i+3))%997
end
end
T.doors[key]=br
end
local function da(lx,lz,yaw)
local c,s=math.cos(yaw*math.pi/0x8000),math.sin(yaw*math.pi/0x8000)
return lx*c+lz*s,-lx*s+lz*c
end
local function ca(O,open,frame)
local b=O.box
local dH,dI,db,f6,z0,dJ=b[1],b[2],b[3],b[4],b[5],b[6]
local w=O.alongX and(dI-dH)or(dJ-z0)
local bf=O.alongX and(dJ-z0)or(dI-dH)
local h=f6-db
if open and O.openAt==nil then
O.openAt=frame
if ag(O.solid)then O.solid.oAction=1 end
if ag(O.parts[1])then
OF.gamemodes.round_sound_from(O.parts[1],O.kind=="debris"and(SOUND_GENERAL_BREAK_BOX or 0)
or(O.kind=="electric"and(SOUND_GENERAL_ELEVATOR_MOVE_2 or 0)or(SOUND_GENERAL_OPEN_WOOD_DOOR or 0)))
end
end
local t=0
if O.openAt~=nil then t=math.min(1,(frame-O.openAt)/24)end
local aH=1-(1-t)*(1-t)
local dK,dL=(dH+dI)/2,(z0+dJ)/2
if O.kind=="door"or O.kind=="powered"then
local base=O.alongX and 0 or 0x4000
local a=math.floor(aH*0x3800)
local cb=O.alongX and{dH,dL}or{dK,dJ}
local cc=O.alongX and{dI,dL}or{dK,z0}
local ox,oz=da(w/4,0,base+a)
put(O.parts[1],cb[1]+ox,db,cb[2]+oz,0,base+a,0,(w/2-6)/200,h/200,
bf*0.35/200)
ox,oz=da(-w/4,0,base-a)
put(O.parts[2],cc[1]+ox,db,cc[2]+oz,0,base-a,0,(w/2-6)/200,h/200,
bf*0.35/200)
elseif O.kind=="electric"then
local base=O.alongX and 0 or 0x4000
put(O.parts[1],dK,db+h*aH,dL,0,base,0,w/200,math.max(0.01,h*(1-aH))/200,
bf*0.5/200)
else
for i,o in ipairs(O.parts)do
local s=O.seeds[i]or i*37
local u=((s%100)/100-0.5)*0.8
local fj,fk=u*w,((s%7)/7-0.5)*bf*0.6
local px,pz=dK+(O.alongX and fj or fk),dL+(O.alongX and fk or fj)
local cG=(i-1)%3
local py=db+cG*h/3.2-aH*(cG*h/3.2)-aH*30
local yaw=(s*977)%0x10000
local dc=math.floor(aH*((s%2==0)and 0x3000 or-0x3000))
local sz=(1-aH)
if i%3==0 then
put(o,px,py,pz,dc,yaw,0,0.55*sz,0.55*sz,0.55*sz)
else
put(o,px,py+10,pz,0,yaw,dc+0x0800,w*0.55/200*sz,0.18*sz,0.2*sz)
end
end
end
if t>=1 then
for _,o in ipairs(O.parts)do show(o,false)end
if ag(O.solid)then
OF.util.optional("obj_mark_for_deletion",nil,O.solid)
O.solid=nil
end
end
end
W.WALL_GUN_SCALE=1.5
W.CHALK_TRACED=120
function W.wall_gun_span(fl)
local row=OF.shooter~=nil and OF.shooter.MODELS~=nil and OF.shooter.MODELS[fl]or nil
if row==nil or type(row.muzzleZ)~="number"or type(row.rear)~="number"then return 0,0 end
local k=W.WALL_GUN_SCALE
return(row.muzzleZ-row.rear)*k,(row.muzzleZ+row.rear)/2*k
end
local function bY(wall)
local yaw=b5(wall.yaw)
local long,d6=W.wall_gun_span(wall.gun)
local x,z=ae(wall.x,wall.z,wall.yaw,3)
local cH=spawn(W.CHALK[wall.gun]or W.MODELS.chalkAny,x,wall.y,z)
local f7=W.MODEL_SCALE*math.max(1,long/W.CHALK_TRACED)
put(cH,x,wall.y,z,0,yaw,0,f7)
local gx,gz=ae(wall.x,wall.z,wall.yaw,18)
local dd=(wall.yaw or 0)+90
gx,gz=gx-math.sin(math.rad(dd))*d6,gz-math.cos(math.rad(dd))*d6
local d7=spawn(am(wall.gun),gx,wall.y-4,gz)
put(d7,gx,wall.y-4,gz,0,(yaw+0x4000)%0x10000,0,W.MODEL_SCALE*W.WALL_GUN_SCALE)
T.walls[#T.walls+1]={wall=wall,chalk=cH,gun=d7}
end
function W.build_props()
if T.built or D==nil then return false end
T.built=true
for _,d in ipairs(D.doors)do bW(d)end
for i,l in ipairs(D.lamps)do
local cq=W.LAMP_LOOKS[l[5]or"hang"]or W.LAMP_LOOKS.hang
local o=spawn(W.MODELS[cq.off],l[1],l[2],l[3])
local yaw=b5(l[4]or 0)
put(o,l[1],l[2],l[3],0,yaw,0,W.MODEL_SCALE*cq.scale)
T.lamps[i]={o=o,x=l[1],y=l[2],z=l[3],on=false,yaw=yaw,look=cq}
end
for i,r in ipairs(D.rides or{})do
local R={kind=r[1],x=r[2],y=r[3],z=r[4],yaw=b5(r[5]or 0),spin=0,speed=0,
lit=false,cabins={}}
if R.kind=="carousel"then
R.o=spawn(W.MODELS.carousel,R.x,R.y,R.z)
elseif R.kind=="wheel"then
R.stand=spawn(W.MODELS.stand,R.x,R.y,R.z)
put(R.stand,R.x,R.y,R.z,0,R.yaw,0,W.MODEL_SCALE)
R.o=spawn(W.MODELS.wheel,R.x,R.y,R.z)
for c=1,W.WHEEL_CABINS do R.cabins[c]=spawn(W.MODELS.cabin,R.x,R.y,R.z)end
end
T.rides[i]=R
end
for _,wall in ipairs(W.walls())do bY(wall)end
local p,t=D.power,D.turbine
T.lever=spawn(W.MODELS.lever,p[1],p[2],p[3])
put(T.lever,p[1],p[2],p[3],0,0,0,W.MODEL_SCALE*1.5)
T.handle=spawn(W.MODELS.handle,p[1],p[2]+195,p[3]+42)
if W.WORLDS[W.KEY]==nil or W.WORLDS[W.KEY].own_rotor~=true then
T.rotor=spawn(W.MODELS.rotor,t[1],t[2]+330,t[3])
end
ao("build",{spawn=spawn,put=put,show=show,solid=solid,alive=ag,set_model=ah})
T.crate=spawn(W.MODELS.crate,0,-10000,0)
T.lid=spawn(W.MODELS.lid,0,-10000,0)
T.beam=spawn(W.MODELS.beam,0,-10000,0)
T.show=spawn(am("smg"),0,-10000,0)
T.jester=spawn(W.MODELS.jester,0,-10000,0)
return true
end
function W.clear_props()
for _,o in ipairs(T.all)do
if ag(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
T.all,T.doors,T.lamps,T.walls,T.tokens,T.rides={},{},{},{},{},{}
T.crate,T.lid,T.beam,T.show,T.jester,T.lever,T.handle,T.rotor=nil,nil,nil,nil,nil,nil,nil,nil
T.built,T.powerAt,T.boxSeen,T.spin,T.rotorSpeed=false,nil,nil,0,0
T.extraSets={}
T.tokenSeen={}
W.works_clear()
ao("clear")
return true
end
local function aP(b,X,frame)
if b==nil or D.box[b.spot]==nil then
for _,o in ipairs({X.crate,X.lid,X.beam,X.show,X.jester})do show(o,false)end
return
end
local s=D.box[b.spot]
local x,y,z,yaw=s[3],s[4],s[5],b5(s[6])
local key=b.spot..":"..b.phase..":"..b.id
if X.boxSeen~=key then
X.boxSeen,X.boxAt=key,frame
if b.phase==W.ROLL then OF.gamemodes.round_sound_from(X.crate,SOUND_GENERAL_OPEN_CHEST or SOUND_MENU_CLICK_FILE_SELECT)end
if b.phase==W.LEAVE then
local o=X.crate
local eC=o~=nil and OF.util.asks(OF.hordeshow,"voice_at")
and OF.hordeshow.voice_at("moan",o.oPosX,o.oPosY+100,o.oPosZ,1,true)
if not eC then OF.gamemodes.round_sound_from(X.crate,SOUND_GENERAL_VANISH_SFX)end
end
if b.phase==W.LAND then OF.gamemodes.round_sound_from(X.crate,SOUND_GENERAL_BIG_POUND or SOUND_GENERAL_VANISH_SFX)end
end
local ad=frame-(X.boxAt or frame)
local aW,spin,size,aX=0,0,1,0
if b.phase==W.ROLL or b.phase==W.OFFER then aX=math.min(1,ad/10)end
if b.phase==W.FADE then
local k=math.min(1,ad/W.FADE_FRAMES)
aW,size=-k*k*90,math.max(0.05,1-k*0.7)
elseif b.phase==W.LEAVE then
aX=ad<70 and math.min(1,ad/8)or math.max(0,1-(ad-70)/6)
if ad>76 then
local k=(ad-76)/(W.LEAVE_FRAMES-76)
aW,spin,size=k*k*420,math.floor(k*k*0x30000),math.max(0.05,1-k*0.9)
end
elseif b.phase==W.LAND then
local k=math.min(1,ad/20)
aW=(1-k)*(1-k)*600
if k>=1 then aW=math.abs(math.sin((ad-20)*0.5))*20*math.max(0,1-(ad-20)/20)end
end
local sc=W.MODEL_SCALE*size
put(X.crate,x,y+aW,z,0,(yaw+spin)%0x10000,0,sc)
local f8,f9=da(0,-48*size,(yaw+spin)%0x10000)
put(X.lid,x+f8,y+aW+84*size,z+f9,-math.floor(aX*0x3400),(yaw+spin)%0x10000,0,sc)
show(X.crate,true)
show(X.lid,true)
put(X.beam,x,y,z,0,(frame*40)%0x10000,0,W.MODEL_SCALE)
show(X.beam,(b.phase~=W.LEAVE or ad<76)and b.phase~=W.FADE)
if b.phase==W.ROLL and b.gun~="jester"or b.phase==W.OFFER then
local de=b.gun
if b.phase==W.ROLL then
local keys=W.box_keys()
local step=math.floor(ad/(3+ad/30))
if ad<W.ROLL_FRAMES-20 and#keys>0 then de=keys[((step+b.id*7)%#keys)+1]end
end
local m=am(de)
if m~=nil then ah(X.show,m)end
local eD=b.phase==W.ROLL and math.min(1,ad/60)*70 or 70-math.min(1,ad/W.OFFER_FRAMES)*40
put(X.show,x,y+95+eD,z,0,(yaw+0x4000+(b.phase==W.ROLL and frame*300 or 0))%0x10000,0,
W.MODEL_SCALE*1.6)
show(X.show,de~=nil)
else
show(X.show,false)
end
if(b.phase==W.ROLL and b.gun=="jester"and ad>50)or(b.phase==W.LEAVE and ad<72)then
local k=b.phase==W.ROLL and math.min(1,(ad-50)/8)or 1
if b.phase==W.LEAVE and ad>60 then k=math.max(0,1-(ad-60)/10)end
local fm=math.sin(frame*0.6)*0x600*k
local over=k<1 and k*1.25 or(1+math.sin(ad*0.4)*0.04)
put(X.jester,x,y+70,z,0,yaw,math.floor(fm),W.MODEL_SCALE*1.4*math.max(0.01,over))
show(X.jester,true)
else
show(X.jester,false)
end
end
local function cr(v,fo,frame)
aP(v.box,T,frame)
T.extraSets=T.extraSets or{}
for df,b in pairs(v.extra or{})do
local cI=T.extraSets[df]
if cI==nil then
cI={crate=spawn(W.MODELS.crate,0,-10000,0),lid=spawn(W.MODELS.lid,0,-10000,0),
beam=spawn(W.MODELS.beam,0,-10000,0),show=spawn(am("smg"),0,-10000,0)}
T.extraSets[df]=cI
end
aP(b,cI,frame)
end
for eE,cJ in pairs(T.extraSets)do
if(v.extra or{})[eE]==nil then
for _,o in ipairs({cJ.crate,cJ.lid,cJ.beam,cJ.show})do show(o,false)end
end
end
end
local function bZ(v,frame)
local p=D.power
if v.power and T.powerAt==nil then
T.powerAt=frame
OF.gamemodes.round_sound_from(T.lever,SOUND_GENERAL_BIG_CLOCK or SOUND_GENERAL_SWITCH_DOOR_OPEN)
end
local eF=T.powerAt~=nil and math.min(1,(frame-T.powerAt)/8)or 0
put(T.handle,p[1],p[2]+195,p[3]+42,math.floor(eF*0x3400),0,0,W.MODEL_SCALE*1.5)
local target=v.power and 900 or 0
T.rotorSpeed=T.rotorSpeed+(target-T.rotorSpeed)*0.012
T.spin=(T.spin+T.rotorSpeed)%0x10000
local t=D.turbine
put(T.rotor,t[1],t[2]+318,t[3],0,math.floor(T.spin),0x4000,W.MODEL_SCALE)
if v.power and frame%90==0 and ag(T.rotor)then
OF.gamemodes.round_sound_from(T.rotor,SOUND_ENV_ELEVATOR1 or SOUND_GENERAL_ELEVATOR_MOVE)
end
for _,l in ipairs(T.lamps)do
local on=false
if T.powerAt~=nil then
local dx,dy,dz=l.x-t[1],l.y-t[2],l.z-t[3]
local at=T.powerAt+20+math.floor(math.sqrt(dx*dx+dy*dy+dz*dz)/45)
local k=frame-at
on=k>=0 and not(k==2 or k==3 or k==7)
end
if on~=l.on then
l.on=on
local cs=l.look or W.LAMP_LOOKS.hang
ah(l.o,on and W.MODELS[cs.on]or W.MODELS[cs.off])
put(l.o,l.x,l.y,l.z,0,l.yaw or 0,0,W.MODEL_SCALE*cs.scale)
end
end
W.pose_rides(v.power,T.powerAt,frame)
end
function W.ride_angle(eG)
return eG.spin*2*math.pi/0x10000
end
function W.pose_rides(power,bC,frame)
local t=D~=nil and D.turbine or nil
for _,N in ipairs(T.rides)do
local turn=W.RIDE_TURN[N.kind]or 600
local target=power and(0x10000/turn)or 0
N.speed=N.speed+(target-N.speed)*W.RIDE_SPINUP
if math.abs(N.speed)<0.5 and not power then N.speed=0 end
N.spin=(N.spin+N.speed)%0x10000
local cd=false
if bC~=nil and t~=nil then
local dx,dz=N.x-t[1],N.z-t[3]
cd=frame>=bC+20+math.floor(math.sqrt(dx*dx+dz*dz)/45)
end
if cd~=N.lit then
N.lit=cd
if N.kind=="carousel"then
ah(N.o,cd and W.MODELS.carouselLit or W.MODELS.carousel)
else
ah(N.o,cd and W.MODELS.wheelLit or W.MODELS.wheel)
end
end
if N.kind=="carousel"then
put(N.o,N.x,N.y,N.z,0,(N.yaw-math.floor(N.spin))%0x10000,0,W.MODEL_SCALE)
else
put(N.o,N.x,N.y,N.z,0,N.yaw,math.floor(N.spin),W.MODEL_SCALE)
local ga=W.ride_angle(N)
for c,o in ipairs(N.cabins)do
local a=ga+2*math.pi*(c-1)/#N.cabins
put(o,N.x+math.cos(a)*W.WHEEL_R,N.y+math.sin(a)*W.WHEEL_R,N.z,0,N.yaw,0,
W.MODEL_SCALE)
end
end
end
end
local function bA(v,dg,frame)
local dh={}
for id,d in pairs(v.drops)do
dh[id]=true
local bs=T.tokens[id]
if bs==nil then
bs={o=spawn(W.TOKENS[d.kind]or W.TOKENS.belts,d.x,d.y+40,d.z),at=frame}
T.tokens[id]=bs
OF.gamemodes.round_sound_from(bs.o,SOUND_GENERAL_COLLECT_1UP or SOUND_MENU_STAR_SOUND)
end
local left=d.left-(frame-dg)
local bob=math.sin((frame+id*13)*0.08)*10
local eH=math.min(1,(frame-bs.at)/12)
put(bs.o,d.x,d.y+46+bob,d.z,0,(frame*500+id*4000)%0x10000,0,W.MODEL_SCALE*1.2*eH)
show(bs.o,left>W.DROP_BLINK or(frame//4)%2==0)
end
for id,d8 in pairs(T.tokens)do
if not dh[id]then
if ag(d8.o)then OF.util.optional("obj_mark_for_deletion",nil,d8.o)end
T.tokens[id]=nil
T.tokenSeen[id]=nil
end
end
local m=gMarioStates[0]
if m==nil or m.pos==nil or not OF.horde.targetable(0)then return end
for id,d in pairs(v.drops)do
local dx,dz=d.x-m.pos.x,d.z-m.pos.z
if not T.tokenSeen[id]and dx*dx+dz*dz<W.PICK_REACH*W.PICK_REACH and math.abs(d.y-m.pos.y)<200 then
T.tokenSeen[id]=true
if OF.gamemodes.room_hand()then
local gb=gNetworkPlayers[0]
OF.gamemodes.room_run(W.take_powerup,id,gb.globalIndex)
else
OF.util.report(OF.net.host_does(OF.horde.ASK,"use","pu_"..id))
end
end
end
end
local function a8(v)
if OF.gamemodes.room_hand()then return end
for id,d in pairs(v.drops)do
if OF.horde.USES["pu_"..id]==nil then OF.horde.add_use(W.pickup_def(id,d.x,d.y,d.z))end
end
for key,d9 in pairs(OF.horde.USES)do
if d9.pickup~=nil and v.drops[d9.pickup]==nil then OF.horde.remove_use(key)end
end
end
local function b_()
S.open,S.power,S.drops,S.buffs,S.bought,S.held,S.extra={},false,{},{},{},{},{}
S.fund={}
S.fx,S.nextId,S.roundDrops,S.text={n=0,kind=""},1,0,nil
S.earned,S.need,S.cycle,S.boxMoved=0,W.DROP_FIRST,{},false
S.roll=((OF.packet_round~=nil and OF.packet_round()or 1)*7919+17)%2147483648
a3(ax(2)+1)
aa()
W.works_reset()
W.works_publish()
end
function W.hand_save()
local works={}
for k,v in pairs(W.works)do works[k]=v end
works.said=nil
local eI={}
for k,v in pairs(S)do eI[k]=v end
eI.text=nil
return{s=eI,wk=works}
end
function W.hand_load(t,fp)
if type(t.s)=="table"then OF.gamemodes.hand_refill(S,t.s)end
if type(t.wk)=="table"then OF.gamemodes.hand_refill(W.works,t.wk)end
S.text,W.works.said=nil,nil
if fp=="backup"then
local v=W.view()
if type(v)=="table"then
S.open,S.fund,S.power=v.open or S.open or{},v.fund or S.fund or{},v.power==true
end
end
S.open,S.fund,S.drops,S.buffs=S.open or{},S.fund or{},S.drops or{},S.buffs or{}
return true
end
function W.host_frame()
if not OF.gamemodes.room_hand()then return end
W.active_frame()
b9()
bz()
W.works_host()
ao("host_frame")
end
local aj=false
function W.use(key)
local d=W.MAPS[key]
if d==nil then return false end
if d==D then return true end
if T.built or aj then W.stand_down()end
aj=false
W.active_reset()
D=d
W.KEY=key
W.graph=W.graphs[key]
return true
end
function W.pick()
local built=OF.venues~=nil and OF.venues.built or nil
if built==nil and OF.util.is_host()then built=W.anchor_key()end
if built~=nil and built~=W.KEY and W.MAPS[built]~=nil then W.use(built)end
return W.KEY
end
function W.update()
W.pick()
if D==nil then return end
local live=W.live()
if not live then
W.active_reset()
if aj then W.stand_down()end
aj=false
return
end
local bt=W.standing()
if not aj then
aj=true
if OF.util.is_host()or OF.gamemodes.asks_the_room()then OF.gamemodes.room_run(b_)end
W.add_uses()
end
if bt and not T.built then W.build_props()end
if OF.gamemodes.room_hand()then OF.gamemodes.room_run(W.host_frame)end
local v,ce=W.view()
local frame=now()
local cK=OF.horde.USES["box"]
if cK~=nil and v.box~=nil and D.box[v.box.spot]~=nil then
local s=D.box[v.box.spot]
local gc,gd=ae(s[3],s[5],s[6],110)
cK.x,cK.y,cK.z=gc,s[4],gd
end
if not bt then return end
a8(v)
for key,eJ in pairs(T.doors)do ca(eJ,v.open[key]==true,frame)end
cr(v,ce,frame)
bZ(v,frame)
bA(v,ce,frame)
W.works_frame()
ao("frame",v,frame,T.spin,T.rotorSpeed)
if v.fx.n~=T.fxSeen then
if T.fxSeen~=0 or v.fx.n==1 then
local pu=W.POWERUPS[v.fx.kind]
if pu~=nil then
local dM=OF.hordeshow~=nil and type(OF.hordeshow.announce_powerup)=="function"
and OF.hordeshow.announce_powerup(v.fx.kind)==true
if not dM then
OF.horde.sound(SOUND_MENU_STAR_SOUND or SOUND_GENERAL_COLLECT_1UP)
if OF.util.asks(OF.notify,"show")then OF.notify.show(OF.lang.t(pu.name),"good")end
end
T.flashAt,T.flashKind=frame,v.fx.kind
end
end
T.fxSeen=v.fx.n
end
end
function W.stand_down()
W.clear_props()
W.remove_uses()
if OF.util.is_host()and(gGlobalSyncTable[W.STATE_KEY]~=nil or gGlobalSyncTable[W.STATE_KEY2]~=nil)then
OF.util.publish(W.STATE_KEY,nil)
OF.util.publish(W.STATE_KEY2,nil)
S.text=nil
end
if OF.util.is_host()and gGlobalSyncTable[W.WORKS_KEY]~=nil then
OF.util.publish(W.WORKS_KEY,nil)
W.works.said=nil
end
W.weather_off()
ao("stand_down")
return true
end
local a5={double={255,214,80},onetouch={255,80,80},bargain={110,220,255}}
table.insert(OF.horde.HUD_PARTS,function(fq,ge,gf)
if not W.standing()then return end
local v=W.view()
if next(v.fund)==nil then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
for _,d in ipairs(D.doors)do
local ct=v.fund[d[1]]
if ct~=nil and not v.open[d[1]]then
local dx,dz=(d[7]+d[8])/2-m.pos.x,(d[11]+d[12])/2-m.pos.z
if dx*dx+dz*dz<=300*300 and math.abs(d[9]-m.pos.y)<250 then
local cL=W.door_price(d[5])
local w=220
fq.meter(ge/2-w/2,gf*0.68+18,w,ct/math.max(1,cL),"accent",
{figure=tostring(ct).." / "..tostring(cL)})
return
end
end
end
end)
table.insert(OF.horde.HUD_PARTS,function(fs,sw,sh)
if not W.standing()then return end
local v,cf=W.view()
local frame=now()
local aQ={}
for kind,left in pairs(v.buffs)do
if left-(frame-cf)>0 then aQ[#aQ+1]=kind end
end
table.sort(aQ)
local wide=150
local gg=sw/2-(#aQ*(wide+12)-12)/2
for i,kind in ipairs(aQ)do
local left=v.buffs[kind]-(frame-cf)
local ft=W.POWERUPS[kind]
local c=a5[kind]or{240,240,240}
local x,y=gg+(i-1)*(wide+12),sh-150
local dN=left<150 and(frame//6)%2==0
OF.util.rect(x,y,wide,26,12,12,16,170)
OF.util.rect(x+3,y+20,(wide-6)*math.max(0,left/W.BUFF_FRAMES),3,c[1],c[2],c[3],230)
if not dN and ft~=nil then
fs.text_centred(OF.lang.t(ft.name),x+wide/2,y+9,"caption","ink",255)
end
end
if T.flashAt~=nil and frame-T.flashAt<12 then
local c=a5[T.flashKind]or{255,255,255}
OF.util.rect(0,0,sw,sh,c[1],c[2],c[3],math.floor(90*(1-(frame-T.flashAt)/12)))
end
end)
W.WX={RAIN=150,STORM=190,SNOW=220,DRIZZLE=70,REACH=1500,ABOVE=900,BELOW=350,RAYS=10}
local U={drops={},kind=nil,eye=nil,indoors=false,fog=nil,envfx=false,rays=0}
W.wx=U
function W.covered(x,y,z,di)
for _,c in ipairs(di or(D~=nil and D.covers)or{})do
if x>=c[1]and x<=c[2]and z>=c[3]and z<=c[4]and y<c[5]then return true end
end
return false
end
local function ea()
local s=gLakituState
if s~=nil and s.pos~=nil then return s.pos.x,s.pos.y,s.pos.z end
local m=gMarioStates[0]
if m~=nil and m.pos~=nil then return m.pos.x,m.pos.y+120,m.pos.z end
return nil
end
function W.weather_kind()
local C=OF.celebrate
local k=C~=nil and type(C.weather)=="function"and C.weather()or nil
if k=="rain"or k=="storm"then return k end
if OF.modifiers~=nil and type(OF.modifiers.level)=="function"then
local ok,dj=pcall(OF.modifiers.level,"snow")
if ok and dj==1 then return"snow"end
if ok and dj==2 then return"blizzard"end
end
if D~=nil and D.weather=="drizzle"and W.standing()then return"drizzle"end
if D~=nil and D.weather=="snow"and W.standing()then return ao("weather_at")or"snow"end
return nil
end
local aY={seed=12345}
local function bg()
aY.seed=(aY.seed*1103515245+12345)%2147483648
return(aY.seed%100000)/100000
end
local function ai(d,gh,eK,gj,eM,dO)
for _=1,4 do
local a,r=bg()*math.pi*2,math.sqrt(bg())*W.WX.REACH
local x,z=gh+math.cos(a)*r,gj+math.sin(a)*r
local y=eK-W.WX.BELOW+bg()*(W.WX.ABOVE+W.WX.BELOW)
if not dO then y=eK+W.WX.ABOVE end
if not W.covered(x,y,z)then
d.x,d.y,d.z=x,y,z
local floor=OF.util.optional("find_floor_height",nil,x,y,z)
d.floor=(type(floor)=="number"and floor>-11000)and floor or(eK-2000)
for _,c in ipairs(D.covers)do
if x>=c[1]and x<=c[2]and z>=c[3]and z<=c[4]and c[5]<y and c[5]>d.floor then
d.floor=c[5]+100
end
end
d.seen=nil
d.splash=0
d.drift=eM and(bg()*2-1)or 0
return true
end
end
d.y,d.floor,d.splash,d.seen=-100000,-100000,0,false
return false
end
local function eN(dP,dQ,dR,d)
local bD=OF.util.optional("collision_find_surface_on_ray",nil,dP,dQ,dR,d.x-dP,d.y-dQ,d.z-dR)
if bD==nil or bD.surface==nil or bD.hitPos==nil then return true end
local hx,hy,hz=bD.hitPos.x-dP,bD.hitPos.y-dQ,bD.hitPos.z-dR
local fx,fy,fz=d.x-dP,d.y-dQ,d.z-dR
return hx*hx+hy*hy+hz*hz>=(fx*fx+fy*fy+fz*fz)-400
end
function W.weather_frame()
if D==nil or not W.standing()then
W.weather_off()
return
end
local ex,ey,ez=ea()
if ex==nil then return end
U.indoors=W.covered(ex,ey,ez)
local kind=W.weather_kind()
if kind=="snow"or kind=="blizzard"then
if OF.util.asks(OF.modifiers,"envfx_hold")then OF.modifiers.envfx_hold(true)end
U.envfx=true
elseif U.envfx then
U.envfx=false
if OF.util.asks(OF.modifiers,"envfx_hold")then OF.modifiers.envfx_hold(false)end
end
if kind~=U.kind then U.kind,U.drops=kind,{}end
if kind==nil then return end
local aI=kind=="snow"or kind=="blizzard"
local want=(kind=="storm"and W.WX.STORM)or(kind=="rain"and W.WX.RAIN)
or(kind=="drizzle"and W.WX.DRIZZLE)
or(kind=="blizzard"and W.WX.STORM)or W.WX.SNOW
while#U.drops<want do
local d={}
ai(d,ex,ey,ez,aI,true)
U.drops[#U.drops+1]=d
end
local eO=aI and(kind=="blizzard"and 9 or 5)or(kind=="storm"and 62 or(kind=="drizzle"and 40 or 48))
local eP=kind=="storm"and 9 or(kind=="blizzard"and 10 or 0)
U.rays=0
for _,d in ipairs(U.drops)do
if d.y<-90000 then
ai(d,ex,ey,ez,aI,true)
elseif d.splash>0 then
d.splash=d.splash-1
if d.splash==0 then ai(d,ex,ey,ez,aI,false)end
else
d.y=d.y-eO
d.x=d.x+eP+(aI and math.sin((d.y+d.drift*500)*0.01)*2 or 0)
local dx,dz=d.x-ex,d.z-ez
if d.y<=d.floor then
d.y=d.floor
d.splash=aI and 1 or 5
elseif dx*dx+dz*dz>W.WX.REACH*W.WX.REACH or d.y<ey-W.WX.BELOW*2 then
ai(d,ex,ey,ez,aI,false)
end
end
if d.seen==nil and U.rays<W.WX.RAYS and d.y>-90000 then
U.rays=U.rays+1
d.seen=eN(ex,ey,ez,d)
end
end
if W.live()and OF.util.asks(OF.modifiers,"set_fog")and OF.util.asks(OF.modifiers,"round_level")
and OF.modifiers.round_level("fog")>0 then
local target=U.indoors and 0.12 or 0.5
U.fog=U.fog==nil and target or(U.fog+(target-U.fog)*0.04)
if U.fogSet==nil or math.abs(U.fogSet-U.fog)>0.01 then
U.fogSet=U.fog
OF.modifiers.set_fog(U.fog)
end
end
end
function W.weather_off()
if U.envfx then
U.envfx=false
if OF.util.asks(OF.modifiers,"envfx_hold")then OF.modifiers.envfx_hold(false)end
end
U.drops,U.kind,U.fog,U.fogSet={},nil,nil,nil
end
local dl={}
local WP,WQ={x=0,y=0,z=0},{x=0,y=0,z=0}
local function at(t,x,y,z)t.x,t.y,t.z=x,y,z;return t end
W.weatherPoints={WP,WQ}
function W.weather_draw()
if U.kind==nil or#U.drops==0 or not W.standing()then return end
local m=gMarioStates[0]
if m==nil or m.marioObj==nil then return end
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local dm=U.kind=="snow"or U.kind=="blizzard"
local long=U.kind=="storm"and 70 or(U.kind=="drizzle"and 34 or 52)
local eQ=U.kind=="storm"and 10 or 0
local a,b={x=0,y=0,z=0},{x=0,y=0,z=0}
local fu,gk,gl=ea()
if fu==nil then return end
for _,d in ipairs(U.drops)do
if d.seen and d.y>-90000 then
if d.splash>0 and not dm then
if OF.util.world_screen(at(WP,d.x,d.y+2,d.z),a)then
djui_hud_set_color(200,215,235,70+d.splash*14)
djui_hud_render_rect(a.x-5,a.y-1,10,2)
end
elseif dm then
if OF.util.world_screen(at(WP,d.x,d.y,d.z),a)then
local eb,ec,ed=d.x-fu,d.y-gk,d.z-gl
local eR=math.sqrt(eb*eb+ec*ec+ed*ed)
local size=math.max(2.5,math.min(9,4200/math.max(1,eR)))
if size>4.5 then
djui_hud_set_color(235,242,255,70)
djui_hud_render_rect(a.x-size,a.y-size,size*2,size*2)
end
djui_hud_set_color(248,250,255,230)
djui_hud_render_rect(a.x-size/2,a.y-size/2,size,size)
end
elseif OF.util.world_screen(at(WP,d.x,d.y,d.z),a)
and OF.util.world_screen(at(WQ,d.x-eQ,d.y+long,d.z),b)then
djui_hud_set_color(190,205,230,120)
djui_hud_render_line(a.x,a.y,b.x,b.y,1.5)
end
end
end
local C=OF.celebrate
if C~=nil and type(C.flash_alpha)=="function"then
local bh=C.flash_alpha()
if bh>0 then
if U.indoors then bh=math.floor(bh*0.3)end
djui_hud_set_color(255,255,255,bh)
djui_hud_render_rect(0,0,djui_hud_get_screen_width(),djui_hud_get_screen_height())
end
end
dl.drawn=true
end
do
local C=OF.celebrate or{}
OF.celebrate=C
local before=C.roofed
C.roofed=function()
if W.standing()then return true end
return type(before)=="function"and before()==true
end
local a6=C.muffled
C.muffled=function()
if W.standing()and U.indoors then return true end
return type(a6)=="function"and a6()==true
end
end
hook_event(HOOK_ON_MODS_LOADED,function()W.register()end)
hook_event(HOOK_UPDATE,function()
W.update()
W.weather_frame()
end)
hook_event(HOOK_ON_HUD_RENDER,function()W.weather_draw()end,{group="MODE"})
W.WORKS_KEY="ofHzWorks"
W.WORKS_MAPS={vespergrand=true}
function W.works_here()return W.WORKS_MAPS[W.KEY]==true end
W.TRAPS={
{key="steam",name="Steam Valve",use={-900,-600,-600},zone={-950,-470,-1450,-350,-600},
prop={-948,-470,-600}},
{key="chandelier",name="Chandelier",use={-900,0,-620},zone={-560,-20,-1220,-680,0},
prop={-290,470,-950}},
}
W.TRAP_PRICE,W.TRAP_ON,W.TRAP_COOL,W.TRAP_EVERY,W.TRAP_STING=900,20*30,50*30,10,8
W.TRAP_READY,W.TRAP_RUN,W.TRAP_COOLING=0,1,2
W.BANK_FROM,W.BANK_STEP,W.BANK_FEE,W.BANK_AT=6,500,50,{-350,0,1330}
W.PART_SPOTS={
{"dining",-2100,0,1300},{"kitchen",-1200,0,-1600},{"lounge",1150,0,1300},
{"ballroom",-2100,600,-1700},{"laundry",2100,-600,-1700},{"guest",1250,600,-1700},
}
W.PARTS={"plank","beam","lantern"}
W.WARD_FRAMES,W.WARD_CHARGES,W.WARD_REACH=30*30,3,150
W.QUEST_LAMPS={{"dining",-1300,0,1150,150},{"theatre",600,80,-1500,70},{"lounge",1600,0,500,230}}
W.QUEST_ORDER={2,1,3}
W.SIGN_AT={650,300,-335}
W.STAGE={-800,800,-1800,-1300,80}
W.BELL_AT,W.REEL_AT,W.PROJECTOR_AT={600,80,-1700},{-600,80,-1650},{0,600,-560}
W.HOLD_FRAMES,W.HOLD_EMPTY=60*30,5*30
W.Q_POWER,W.Q_LAMPS,W.Q_STAGE,W.Q_HOLD,W.Q_REEL,W.Q_DONE=0,1,2,3,4,5
local G={traps={},bank=0,spots={},where={},built=false,holder=-1,charges=0,wards={},
step=0,lit={},hold=0,empty=0,reel=-1,free={},wave={n=0},said=nil}
W.works=G
function W.works_reset()
G.traps,G.bank,G.spots,G.where,G.built,G.holder,G.charges,G.wards={},0,{},{},false,-1,0,{}
G.step,G.lit,G.hold,G.empty,G.reel,G.free,G.wave,G.said=0,{},0,0,-1,{},{n=0},nil
for i=1,#W.TRAPS do G.traps[i]={phase=W.TRAP_READY,left=0}end
local aJ={}
for i=1,#W.PART_SPOTS do aJ[i]=i end
for i=#aJ,2,-1 do
local j=ax(i)+1
aJ[i],aJ[j]=aJ[j],aJ[i]
end
for p=1,#W.PARTS do G.spots[p],G.where[p]=aJ[p],0 end
end
function W.works_pack(wk)
wk=wk or G
local t={}
for i=1,#W.TRAPS do
local fv=wk.traps[i]or{phase=0,left=0}
t[i]=math.floor(fv.phase).."."..math.ceil(math.max(0,fv.left)/30)
end
local spots,where={},{}
for p=1,#W.PARTS do
spots[p]=tostring(wk.spots[p]or 0)
where[p]=tostring(wk.where[p]or 0)
end
local b0={}
local keys={}
for eS in pairs(wk.wards)do keys[#keys+1]=eS end
table.sort(keys)
for _,dn in ipairs(keys)do b0[#b0+1]=dn.."."..math.ceil(math.max(0,wk.wards[dn])/30)end
local cM={}
for _,i in ipairs(wk.lit)do cM[#cM+1]=tostring(i)end
return table.concat({"t="..table.concat(t,","),"k="..math.floor(wk.bank),
"u="..table.concat(spots,".")..":"..table.concat(where,".")..":"..(wk.built and 1 or 0)..":"
..math.floor(wk.holder).."."..math.floor(wk.charges),
"w="..table.concat(b0,","),
"q="..math.floor(wk.step).."."..(#cM>0 and table.concat(cM,"")or"0").."."
..math.ceil(math.max(0,wk.hold)/30).."."..math.floor(wk.reel)
.."."..(wk.holdStill and 0 or 1),
"g="..math.floor(wk.wave.n).."."..math.floor(wk.wave.x or 0).."."..math.floor(wk.wave.y or 0).."."
..math.floor(wk.wave.z or 0)},";")
end
function W.works_unpack(text)
local v={traps={},bank=0,spots={},where={},built=false,holder=-1,charges=0,wards={},
step=0,lit={},hold=0,reel=-1,wave={n=0}}
for i=1,#W.TRAPS do v.traps[i]={phase=0,left=0}end
if type(text)~="string"then return v end
for part in string.gmatch(text,"[^;]+")do
local k,aZ=string.match(part,"^(%a)=(.*)$")
if k=="t"then
local i=0
for ph,fw in string.gmatch(aZ,"(%d+)%.(%d+)")do
i=i+1
v.traps[i]={phase=tonumber(ph),left=tonumber(fw)*30}
end
elseif k=="k"then
v.bank=tonumber(aZ)or 0
elseif k=="u"then
local spots,where,built,dp,cT=string.match(aZ,"^([%d%.]+):([%-%d%.]+):(%d):(%-?%d+)%.(%d+)$")
if spots~=nil then
for n in string.gmatch(spots,"%d+")do v.spots[#v.spots+1]=tonumber(n)end
for n in string.gmatch(where,"%-?%d+")do v.where[#v.where+1]=tonumber(n)end
v.built,v.holder,v.charges=built=="1",tonumber(dp),tonumber(cT)
end
elseif k=="w"then
for eT,fB in string.gmatch(aZ,"([%w_]+)%.(%d+)")do v.wards[eT]=tonumber(fB)*30 end
elseif k=="q"then
local step,ee,eU,eV,runs=string.match(aZ,"^(%d+)%.(%d+)%.(%d+)%.(%-?%d+)%.?(%d?)$")
if step~=nil then
v.step,v.hold,v.reel=tonumber(step),tonumber(eU)*30,tonumber(eV)
v.holdStill=runs=="0"
if ee~="0"then for c in string.gmatch(ee,"%d")do v.lit[#v.lit+1]=tonumber(c)end end
end
elseif k=="g"then
local n,x,y,z=string.match(aZ,"^(%d+)%.(%-?%d+)%.(%-?%d+)%.(%-?%d+)$")
if n~=nil then v.wave={n=tonumber(n),x=tonumber(x),y=tonumber(y),z=tonumber(z)}end
end
end
return v
end
local function J()
if not OF.gamemodes.room_hand()then return end
local text=W.works_pack(G)
if text~=G.said then
G.said=text
OF.util.publish(W.WORKS_KEY,text)
end
end
W.works_publish=J
local WV={text=nil,view=nil,at=0}
function W.works_view()
local text=gGlobalSyncTable[W.WORKS_KEY]
if text~=WV.text or WV.view==nil then
WV.text,WV.view,WV.at=text,W.works_unpack(text),now()
end
return WV.view,WV.at
end
function W.in_trap(i,x,y,z)
local a_=W.TRAPS[i]~=nil and W.TRAPS[i].zone or nil
if a_==nil then return false end
return x>=a_[1]and x<=a_[2]and z>=a_[3]and z<=a_[4]and math.abs(y-a_[5])<250
end
function W.start_trap(gm,i)
local dS=G.traps[i]
if dS==nil then return false end
if not S.power then return false,"It needs the power."end
if dS.phase~=W.TRAP_READY then return false,"It is not ready."end
if not OF.horde.spend(gm,W.TRAP_PRICE,"trap")then return false,"Not enough points."end
dS.phase,dS.left=W.TRAP_RUN,W.TRAP_ON
J()
return true
end
function W.bank_on()
return players()>=W.BANK_FROM
end
function W.bank_deposit(gn)
if not W.bank_on()then return false,"Nothing to use."end
if not OF.horde.spend(gn,W.BANK_STEP,"bank")then return false,"Not enough points."end
G.bank=G.bank+W.BANK_STEP
J()
return true
end
function W.bank_withdraw(gp)
if not W.bank_on()then return false,"Nothing to use."end
if G.bank<W.BANK_STEP then return false,"The strongbox is empty."end
G.bank=G.bank-W.BANK_STEP
OF.horde.award(gp,W.BANK_STEP-W.BANK_FEE,"refund")
J()
return true
end
function W.take_part(fC,p)
if G.where[p]~=0 then return false,"Somebody has it."end
for q=1,#W.PARTS do
if G.where[q]==fC+1 then return false,"You carry a part already."end
end
G.where[p]=fC+1
J()
return true
end
function W.bench_part(eW)
if G.built then return false,"The ward is built."end
local dq=false
for p=1,#W.PARTS do
if G.where[p]==eW+1 then G.where[p],dq=-1,true end
end
if not dq then return false,"Bring a part."end
local all=true
for p=1,#W.PARTS do
if G.where[p]~=-1 then all=false end
end
if all then
G.built,G.holder,G.charges=true,eW,W.WARD_CHARGES
aC("ward_built",eW)
end
J()
return true
end
function W.set_ward(gq,dr)
if not G.built or G.holder~=gq or G.charges<=0 then return false,"You carry no ward."end
if G.wards[dr]~=nil then return false,"A ward stands here."end
G.wards[dr]=W.WARD_FRAMES
G.charges=G.charges-1
if G.charges<=0 then G.holder=-1 end
J()
return true
end
function W.light_lamp(gr,i)
local _=gr
if G.step~=W.Q_LAMPS then return false,"Nothing happens."end
for _,done in ipairs(G.lit)do
if done==i then return false,"It is lit."end
end
G.lit[#G.lit+1]=i
for at,done in ipairs(G.lit)do
if W.QUEST_ORDER[at]~=done then
G.lit={}
aC("lamps_out")
J()
return true
end
end
if#G.lit==#W.QUEST_ORDER then G.step=W.Q_STAGE end
J()
return true
end
function W.ring_bell(gs)
local _=gs
if G.step~=W.Q_STAGE then return false,"Nothing happens."end
G.step,G.hold,G.empty=W.Q_HOLD,W.HOLD_FRAMES,0
J()
return true
end
function W.take_reel(gt)
if G.step~=W.Q_REEL or G.reel~=-1 then return false,"Nothing to take."end
G.reel=gt
J()
return true
end
function W.thread_reel(fD)
if G.step~=W.Q_REEL or G.reel~=fD then return false,"Bring the reel."end
G.step,G.reel=W.Q_DONE,-1
for _,entry in ipairs(OF.horde.roster())do
if OF.horde.targetable(entry.localIndex)then G.free[entry.np.globalIndex]=true end
end
aC("quest_done",fD)
J()
return true
end
function W.take_free_tonic(fE)
if G.free[fE]then
G.free[fE]=nil
return true
end
return false
end
function W.quest_done()
if not W.works_here()then return false end
return G.step==W.Q_DONE or W.works_view().step==W.Q_DONE
end
function W.wave_at(x,y,z)
G.wave={n=(G.wave.n%999)+1,x=x,y=y,z=z}
J()
return G.wave.n
end
local function bu(x,y,z)
local s=W.STAGE
return x>=s[1]and x<=s[2]and z>=s[3]and z<=s[4]and math.abs(y-s[5])<120
end
W.on_stage=bu
function W.works_host()
if not W.works_here()then return end
local changed=false
local list=OF.hordeai.host~=nil and OF.hordeai.host.list or{}
for i,tr in ipairs(G.traps)do
if tr.phase~=W.TRAP_READY then
tr.left=tr.left-1
if tr.phase==W.TRAP_RUN and tr.left%W.TRAP_EVERY==0 then
for _,aR in ipairs(list)do
if aR.state~=OF.hordeai.DEAD and OF.hordeai.can_hit(aR.state,aR.t)
and W.in_trap(i,aR.x,aR.y,aR.z)then
aR.byTrap=true
OF.hordeai.damage(aR.id,aR.hp+1,nil,"chest",1,false)
end
end
end
if tr.left<=0 then
if tr.phase==W.TRAP_RUN then tr.phase,tr.left=W.TRAP_COOLING,W.TRAP_COOL
else tr.phase,tr.left=W.TRAP_READY,0 end
changed=true
end
end
end
local blocks={}
for b1,left in pairs(G.wards)do
G.wards[b1]=left-1
if G.wards[b1]<=0 then
G.wards[b1]=nil
changed=true
else
local d=aE(b1)
if d~=nil then blocks[#blocks+1]={x=(d[7]+d[8])/2,z=(d[11]+d[12])/2,r=W.WARD_REACH}end
end
end
OF.hordeai.WARDS=blocks
if G.step==W.Q_POWER and S.power then
G.step=W.Q_LAMPS
changed=true
end
if G.step==W.Q_HOLD then
local bE=false
for _,entry in ipairs(OF.horde.roster())do
local m=gMarioStates[entry.localIndex]
if OF.horde.targetable(entry.localIndex)and m~=nil and bu(m.pos.x,m.pos.y,m.pos.z)then
bE=true
end
end
local phase=OF.horde.state()
local runs=bE and phase==OF.horde.ACTIVE
if runs then
G.hold,G.empty=G.hold-1,0
else
G.empty=G.empty+1
end
if G.holdStill~=(not runs)then G.holdStill,changed=not runs,true end
if G.hold<=0 then
G.step,G.reel=W.Q_REEL,-1
changed=true
elseif G.empty>=W.HOLD_EMPTY then
G.step=W.Q_STAGE
changed=true
end
end
for p=1,#W.PARTS do
local bF=(G.where[p]or 0)>0 and G.where[p]-1 or nil
if bF~=nil and not W.player_standing(bF)then
G.where[p]=0
changed=true
end
end
if G.reel>=0 and not W.player_standing(G.reel)then G.reel,changed=-1,true end
if G.holder>=0 and not W.player_standing(G.holder)then G.holder,changed=-1,true end
local running=next(G.wards)~=nil or G.step==W.Q_HOLD
for _,gu in ipairs(G.traps)do if gu.phase~=W.TRAP_READY then running=true end end
if changed or(running and now()%30==0)then J()end
end
function W.player_standing(gv)
local fF=OF.util.local_from_global(gv)
return fF~=nil and OF.horde.targetable(fF)
end
local function bw(v)
local gw=av()
for p=1,#W.PARTS do
if v.where[p]==gw+1 then return p end
end
return nil
end
function W.works_uses(ab)
if not W.works_here()then return end
for i,dT in ipairs(W.TRAPS)do
local u=dT.use
ab({key="trap_"..dT.key,x=u[1],y=u[2],z=u[3],reach=150,
prompt=function()
local t=W.works_view().traps[i]
if not W.view().power then return OF.lang.t("It needs the power")end
if t.phase~=W.TRAP_READY then return OF.lang.fill("@ - ready in @ s",OF.lang.t(dT.name),tostring(
math.max(0,math.ceil(t.left/30))+(t.phase==W.TRAP_RUN and W.TRAP_COOL//30 or 0)))end
return OF.lang.fill("Y - @ (@)",OF.lang.t(dT.name),W.TRAP_PRICE)
end,
use=function(gy)return W.start_trap(gy,i)end})
end
local b=W.BANK_AT
ab({key="bank_in",x=b[1]-80,y=b[2],z=b[3]-60,reach=70,
shows=function()return players()>=W.BANK_FROM end,
prompt=function()return OF.lang.fill("Y - deposit @ (strongbox: @)",W.BANK_STEP,W.works_view().bank)end,
use=function(gA)return W.bank_deposit(gA)end})
ab({key="bank_out",x=b[1]+80,y=b[2],z=b[3]-60,reach=70,
shows=function()return players()>=W.BANK_FROM end,
prompt=function()
return OF.lang.fill("Y - withdraw @ (fee @)",W.BANK_STEP,OF.lang.fill("@, strongbox: @",W.BANK_FEE,
W.works_view().bank))
end,
use=function(gB)return W.bank_withdraw(gB)end})
for p=1,#W.PARTS do
ab({key="part_"..p,x=0,y=-10000,z=0,reach=120,
shows=function()return W.works_view().where[p]==0 end,
prompt=function()return OF.lang.fill("Y - take the @",OF.lang.t(W.PARTS[p]))end,
use=function(gC)return W.take_part(gC,p)end})
end
local bi=W.spot("bench")
if bi~=nil then
ab({key="ward_bench",x=bi.x,y=bi.y,z=bi.z,reach=190,
shows=function()
local v=W.works_view()
return not v.built and bw(v)~=nil
end,
prompt=function()return OF.lang.t("Y - put the part on the bench")end,
use=function(gD)return W.bench_part(gD)end})
end
for _,d in ipairs(D.doors)do
local key=d[1]
ab({key="ward_"..key,x=(d[7]+d[8])/2,y=d[9],z=(d[11]+d[12])/2,reach=260,
shows=function()
local v=W.works_view()
return v.built and v.holder==av()and v.charges>0 and v.wards[key]==nil and W.view().open[key]
end,
prompt=function()return OF.lang.fill("Y - set the ward here (@ left)",W.works_view().charges)end,
use=function(gE)return W.set_ward(gE,key)end})
end
for i,l in ipairs(W.QUEST_LAMPS)do
ab({key="qlamp_"..i,x=l[2],y=l[3],z=l[4],reach=140,
shows=function()
local v=W.works_view()
if v.step~=W.Q_LAMPS then return false end
for _,done in ipairs(v.lit)do if done==i then return false end end
return true
end,
prompt=function()return OF.lang.t("Y - light the lamp")end,
use=function(gF)return W.light_lamp(gF,i)end})
end
ab({key="qbell",x=W.BELL_AT[1],y=W.BELL_AT[2],z=W.BELL_AT[3],reach=130,
shows=function()return W.works_view().step==W.Q_STAGE end,
prompt=function()return OF.lang.t("Y - ring the bell (hold the stage for a minute)")end,
use=function(gG)return W.ring_bell(gG)end})
ab({key="qreel",x=W.REEL_AT[1],y=W.REEL_AT[2],z=W.REEL_AT[3],reach=130,
shows=function()
local v=W.works_view()
return v.step==W.Q_REEL and v.reel==-1
end,
prompt=function()return OF.lang.t("Y - take the reel")end,
use=function(gH)return W.take_reel(gH)end})
ab({key="qprojector",x=W.PROJECTOR_AT[1],y=W.PROJECTOR_AT[2],z=W.PROJECTOR_AT[3],reach=160,
shows=function()
local v=W.works_view()
return v.step==W.Q_REEL and v.reel==av()
end,
prompt=function()return OF.lang.t("Y - thread the reel")end,
use=function(gI)return W.thread_reel(gI)end})
end
W.WORKS_MODELS={pipes=model("of_blk_brasspipes_geo"),wheel=W.MODELS.rotor,lampOn=W.MODELS.lampOn,
lampOff=W.MODELS.lampOff,beam=W.MODELS.beamBlk,plank=W.MODELS.plank,box=W.MODELS.lever}
local P={built=false,traps={},parts={},ward={},wardsDrawn={},lamps={},sign={},bank={},
reel=nil,bell=nil,waveSeen=0,sawStep=0,stungAt=-99,steamAt=0}
W.works_props=P
local function dU(d)return math.floor(d*65536/360)%0x10000 end
local function a7(p)
if p==1 then return W.WORKS_MODELS.plank,0.9,0.12,0.2,0 end
if p==2 then return W.WORKS_MODELS.beam,0.15,0.15,0.85,0 end
return W.WORKS_MODELS.lampOn,W.MODEL_SCALE*1.4,W.MODEL_SCALE*1.4,W.MODEL_SCALE*1.4,0
end
function W.works_build()
if P.built or D==nil then return false end
P.built=true
local M=W.WORKS_MODELS
local s=W.TRAPS[1].prop
P.traps[1]={pipe=spawn(M.pipes,s[1],s[2]+40,s[3]),wheel=spawn(M.wheel,s[1]+22,s[2]+160,s[3]),
spin=0}
put(P.traps[1].pipe,s[1],s[2]+40,s[3]-160,0,0,0,0.12,0.12,1.6)
local c=W.TRAPS[2].prop
local fG={wheel=spawn(M.wheel,c[1],c[2],c[3]),chain=spawn(M.beam,c[1],c[2],c[3]),lamps={},
y=c[2],vy=0}
for i=1,7 do fG.lamps[i]=spawn(M.lampOn,c[1],c[2],c[3])end
P.traps[2]=fG
local b=W.BANK_AT
P.bank.o=spawn(M.box,b[1],b[2],b[3])
put(P.bank.o,b[1],b[2],b[3],0,dU(180),0,W.MODEL_SCALE*1.8)
for p=1,#W.PARTS do
local m=a7(p)
P.parts[p]=spawn(m,0,-10000,0)
end
for i=1,W.WARD_CHARGES do
P.ward[i]={plank=spawn(M.plank,0,-10000,0),beamA=spawn(M.beam,0,-10000,0),
beamB=spawn(M.beam,0,-10000,0),lamp=spawn(M.lampOn,0,-10000,0),door=nil}
end
for i,l in ipairs(W.QUEST_LAMPS)do
local top=l[3]+380
P.lamps[i]={off=spawn(M.lampOff,l[2],top,l[4]),on=spawn(M.lampOn,l[2],-10000,l[4]),
chain=spawn(M.beam,l[2],top,l[4])}
put(P.lamps[i].chain,l[2],top+20,l[4],0,0,0,0.02,(60+l[5])/200,0.02)
end
local sg=W.SIGN_AT
P.sign.beam=spawn(M.beam,sg[1],sg[2],sg[3])
put(P.sign.beam,sg[1],sg[2],sg[3],0,0,0,1.3,0.12,0.12)
for i,l in ipairs(W.QUEST_LAMPS)do
local x=sg[1]+(i-2)*80
local bx=l[5]*0.4
local o=spawn(M.lampOff,x,sg[2]-bx,sg[3]+20)
put(o,x,sg[2]-bx,sg[3]+20,0,0,0,W.MODEL_SCALE*0.7)
local chain=spawn(M.beam,x,sg[2]-bx,sg[3]+20)
put(chain,x,sg[2]-bx,sg[3]+20,0,0,0,0.012,bx/200,0.012)
P.sign[#P.sign+1]=o
end
P.reel=spawn(M.wheel,0,-10000,0)
P.bell=spawn(M.box,W.BELL_AT[1],W.BELL_AT[2],W.BELL_AT[3])
put(P.bell,W.BELL_AT[1],W.BELL_AT[2],W.BELL_AT[3],0,0,0,W.MODEL_SCALE*1.1)
return true
end
function W.works_clear()
P.built,P.traps,P.parts,P.ward,P.wardsDrawn,P.lamps,P.sign,P.bank=false,{},{},{},{},{},{},{}
P.reel,P.bell,P.waveSeen,P.sawStep=nil,nil,0,0
OF.hordeai.WARDS={}
end
local function aS(x,y,z)
if OF.slots==nil or id_bhvWhitePuffExplosion==nil then return end
OF.slots.spawn_non_sync(id_bhvWhitePuffExplosion,E_MODEL_SMOKE or E_MODEL_NONE,x,y,z,nil)
end
local function b2(wv,frame)
local aB=P.traps[1]
if aB~=nil then
local t=wv.traps[1]
local s=W.TRAPS[1].prop
local on=t.phase==W.TRAP_RUN
aB.spin=(aB.spin or 0)+(on and 0x500 or 0)
put(aB.wheel,s[1]+22,s[2]+160,s[3],aB.spin,0,0,W.MODEL_SCALE*0.09)
if on and frame%3==0 then
local z=W.TRAPS[1].zone
local gJ=z[1]+30+(frame*37%math.floor(z[2]-z[1]-60))
local gK=z[3]+(frame*53%math.floor(z[4]-z[3]))
aS(gJ,z[5]+30+(frame%5)*25,gK)
if frame%24==0 then OF.gamemodes.round_sound_from(aB.wheel,SOUND_OBJ_FLAME_BLOWN or 0)end
end
end
local ch=P.traps[2]
if ch~=nil then
local t=wv.traps[2]
local c=W.TRAPS[2].prop
local floor=W.TRAPS[2].zone[5]+30
local want
if t.phase==W.TRAP_RUN then
want=floor
elseif t.phase==W.TRAP_COOLING then
want=floor+(c[2]-floor)*math.min(1,1-(t.left/W.TRAP_COOL)+0.15)
else
want=c[2]
end
if want<ch.y then
ch.vy=ch.vy-4
ch.y=math.max(want,ch.y+ch.vy)
if ch.y<=floor and not ch.down then
ch.down=true
OF.gamemodes.round_sound_from(ch.wheel,SOUND_GENERAL_BIG_POUND or 0)
OF.util.optional("set_camera_shake_from_point",nil,SHAKE_POS_MEDIUM or 2,c[1],floor,c[3])
OF.gamemodes.round_sound_from(ch.wheel,SOUND_GENERAL_BREAK_BOX or 0)
end
else
ch.vy=0
ch.y=ch.y+(want-ch.y)*0.05
if want>floor+5 then ch.down=false end
end
local dt=(t.phase==W.TRAP_RUN and ch.down)and 0x500 or 0
put(ch.wheel,c[1],ch.y,c[3],0x4000,0,dt,W.MODEL_SCALE*0.37)
local top=600
put(ch.chain,c[1],ch.y,c[3],0,0,0,0.03,math.max(0.01,(top-ch.y)/200),0.03)
for i=1,6 do
local a=i*math.pi/3
put(ch.lamps[i],c[1]+math.cos(a)*105,ch.y+40,c[3]+math.sin(a)*105,0,0,dt,
W.MODEL_SCALE*1.1)
end
put(ch.lamps[7],c[1],ch.y+20,c[3],0,0,0,W.MODEL_SCALE*1.6)
if t.phase==W.TRAP_RUN and ch.down and frame%4==0 and OF.util.asks(OF.foes,"flame")then
local a=(frame*0.7)%(2*math.pi)
OF.foes.flame(c[1]+math.cos(a)*120,floor+10,c[3]+math.sin(a)*120,24,0.8,1.2,false)
end
end
local m=gMarioStates[0]
if m~=nil and m.pos~=nil and OF.horde.life(0)=="a"and frame-P.stungAt>=30 then
for i=1,#W.TRAPS do
if wv.traps[i].phase==W.TRAP_RUN and W.in_trap(i,m.pos.x,m.pos.y,m.pos.z)then
P.stungAt=frame
OF.horde.swiped(W.TRAP_STING,m.pos.x,m.pos.z)
break
end
end
end
end
local function b3(wv,frame)
for p=1,#W.PARTS do
local o=P.parts[p]
local where=wv.where[p]or 0
local _,fH,sy,fI=a7(p)
local cN=OF.horde.USES["part_"..p]
if where==0 and wv.spots[p]~=nil and W.PART_SPOTS[wv.spots[p]]~=nil then
local s=W.PART_SPOTS[wv.spots[p]]
local bob=math.sin((frame+p*20)*0.08)*4
put(o,s[2],s[3]+20+bob,s[4],0,(frame*120+p*9000)%0x10000,0,fH,sy,fI)
show(o,true)
if cN~=nil then cN.x,cN.y,cN.z=s[2],s[3],s[4]end
elseif where>0 then
local eX=OF.util.local_from_global(where-1)
local m=eX~=nil and gMarioStates[eX]or nil
if m~=nil and m.pos~=nil and eX~=0 then
local yaw=m.faceAngle~=nil and m.faceAngle.y or 0
local gL,gM=-math.sin(yaw*math.pi/0x8000)*30,-math.cos(yaw*math.pi/0x8000)*30
put(o,m.pos.x+gL,m.pos.y+90,m.pos.z+gM,0x1800,yaw,0,fH*0.6,sy*0.6,fI*0.6)
show(o,true)
else
show(o,false)
end
else
show(o,false)
end
end
local keys={}
for eY in pairs(wv.wards)do keys[#keys+1]=eY end
table.sort(keys)
for i=1,W.WARD_CHARGES do
local w=P.ward[i]
local d=keys[i]~=nil and aE(keys[i])or nil
if w~=nil then
if d~=nil then
local x,z=(d[7]+d[8])/2,(d[11]+d[12])/2
local y=d[9]
local du=(d[8]-d[7])>=(d[12]-d[11])
local yaw=du and 0 or 0x4000
local left=wv.wards[keys[i]]or 0
local dV=left<150 and(frame//5)%2==0
put(w.plank,x,y+70,z,0,yaw,0,1.0,0.12,0.08)
put(w.beamA,x,y+60,z,0,yaw,0x1C00,0.08,0.75,0.08)
put(w.beamB,x,y+60,z,0,yaw,-0x1C00,0.08,0.75,0.08)
put(w.lamp,x,y+250,z,0,0,0,W.MODEL_SCALE*1.4)
for _,o in ipairs({w.plank,w.beamA,w.beamB})do show(o,true)end
show(w.lamp,not dV)
if P.wardsDrawn[keys[i]]==nil then
P.wardsDrawn[keys[i]]=true
OF.gamemodes.round_sound_from(w.plank,SOUND_GENERAL_POUND_WOOD_POST or 0)
end
else
for _,o in ipairs({w.plank,w.beamA,w.beamB,w.lamp})do show(o,false)end
end
end
end
for dv in pairs(P.wardsDrawn)do if wv.wards[dv]==nil then P.wardsDrawn[dv]=nil end end
end
local function b4(wv,frame)
for i,l in ipairs(W.QUEST_LAMPS)do
local cu=P.lamps[i]
local dw=wv.step>W.Q_LAMPS
for _,done in ipairs(wv.lit)do if done==i then dw=true end end
if cu~=nil then
local top=l[3]+380-l[5]
local dA=math.sin((frame+i*40)*0.05)*0x120
put(cu.off,l[2],dw and-10000 or top,l[4],0,0,dA,W.MODEL_SCALE*1.5)
put(cu.on,l[2],dw and top or-10000,l[4],0,0,dA,W.MODEL_SCALE*1.5)
end
end
if wv.step~=P.sawStep then
if P.sawStep~=0 and wv.step>P.sawStep and OF.util.asks(OF.hordeshow,"announce")then
local lines={[W.Q_STAGE]="the lamps burn - something waits on the stage",
[W.Q_HOLD]="hold the stage",[W.Q_REEL]="the reel - to the projector",
[W.Q_DONE]="the film runs - the next tonic is on the house"}
if lines[wv.step]~=nil then OF.hordeshow.announce(OF.lang.t("The Vesper Grand"),OF.lang.t(lines[wv.step]),"accent")end
OF.horde.sound(SOUND_GENERAL_COLLECT_1UP or 0)
end
P.sawStep=wv.step
end
local o=P.reel
if o~=nil then
if wv.step==W.Q_REEL and wv.reel==-1 then
put(o,W.REEL_AT[1],W.REEL_AT[2]+40,W.REEL_AT[3],0,(frame*200)%0x10000,0,W.MODEL_SCALE*0.13)
show(o,true)
elseif wv.step==W.Q_REEL and wv.reel>=0 then
local eZ=OF.util.local_from_global(wv.reel)
local m=eZ~=nil and gMarioStates[eZ]or nil
if m~=nil and m.pos~=nil and eZ~=0 then
put(o,m.pos.x,m.pos.y+110,m.pos.z,0,m.faceAngle.y,0,W.MODEL_SCALE*0.1)
show(o,true)
else
show(o,false)
end
elseif wv.step==W.Q_DONE then
put(o,W.PROJECTOR_AT[1],W.PROJECTOR_AT[2]+120,W.PROJECTOR_AT[3],0,0,0,W.MODEL_SCALE*0.13)
o.header.gfx.angle.x=(frame*300)%0x10000
show(o,true)
else
show(o,false)
end
end
end
local function cg(wv)
if wv.wave.n==P.waveSeen then return end
local first=P.waveSeen==0 and wv.wave.n~=1
P.waveSeen=wv.wave.n
if first or wv.wave.x==nil then return end
local x,y,z=wv.wave.x,wv.wave.y,wv.wave.z
if OF.util.asks(OF.foes,"wave")then
OF.foes.wave(x,y,z,30,26,16,1.2,0)
OF.foes.wave(x,y,z,10,18,22,0.6,0)
end
if OF.util.asks(OF.foes,"mark")then OF.foes.mark(x,y,z,380,20,0)end
OF.util.optional("set_camera_shake_from_point",nil,SHAKE_POS_LARGE or 3,x,y,z)
OF.util.optional("play_sound",nil,SOUND_GENERAL_BIG_POUND or 0,gGlobalSoundSource)
for i=0,7 do
local a=i*math.pi/4
aS(x+math.cos(a)*200,y+10,z+math.sin(a)*200)
end
end
function W.works_frame()
local wv=W.works_view()
if W.works_here()then
if not P.built then W.works_build()end
local frame=now()
b2(wv,frame)
b3(wv,frame)
b4(wv,frame)
end
cg(wv)
end
function W.hold_left(wv,at)
local dW=wv.holdStill and 0 or(now()-(at or now()))
return math.max(0,math.ceil((wv.hold-dW)/30))
end
table.insert(OF.horde.HUD_PARTS,function(fJ,gN,gO)
if not W.standing()or not W.live()or not W.works_here()then return end
local wv,at=W.works_view()
local lines={}
local p=bw(wv)
if p~=nil then lines[#lines+1]=OF.lang.fill("Carrying the @ - to the Tinker's Bench",OF.lang.t(W.PARTS[p]))end
if wv.built and wv.holder==av()and wv.charges>0 then
lines[#lines+1]=OF.lang.fill("The ward: @ left - set it in a doorway",wv.charges)
end
if wv.step==W.Q_HOLD then
lines[#lines+1]=OF.lang.fill("Hold the stage: @ s",W.hold_left(wv,at))
end
if wv.step==W.Q_REEL and wv.reel==av()then lines[#lines+1]=OF.lang.t("The reel - up to the projector")end
for i,text in ipairs(lines)do
fJ.text_centred(text,gN/2,gO-210-(i-1)*22,"caption","accent",235)
end
end)
function W.ready()return D~=nil end
