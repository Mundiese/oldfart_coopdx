OF=OF or{}
OF.spray=OF.spray or{}
local G=OF.spray
G.KEY="spray"G.MODEL_RADIUS=50
G.CARRIER="of_spray_tag_geo"G.PATTERNS={{key="tag1",name="Tag 1"},{key="tag2",name="Tag 2"},{key="tag3",name="Tag 3"},}G.GRID=16
G.TAG_STORE="sprayPx"G.PALETTE={[1]="own",[2]={24,22,28},[3]={250,250,246},[4]={226,46,46},[5]={250,140,30},[6]={252,220,40},[7]={70,200,70},[8]={30,170,160},[9]={50,110,230},[10]={140,70,210},[11]={250,120,180},[12]={130,80,40},[13]={150,150,156},[14]={70,70,78},[15]={150,220,255},}G.SIZE_STORE="spraySize"G.SIZES={{name="normal",units=120},{name="big",units=240}}G.SIZE=120
G.LIFT=3
G.REACH=700
G.WALL_REACH=300
G.WALL_FROM=80
G.LOBBY_MAX=64
G.SLOTS=80
G.GAP=40
G.FADE=20
G.ALPHA=230
G.HOST_REACH=1600
G.MARK=0x53505200
G.ASK="spray_ask"G.ADD="spray_add"G.DROP="spray_drop"G.CLEAR="spray_clear"G.CLEAR_ACTION="sprayclear"G.WIPE_ACTION="spraywipe"G.CLEAR_RANK="spray_clear"G.OPTS_KEY="ofSprayOpts"G.OPTS_ACTION="sprayopt"G.OPTS={{key="each",name="How many each",start=2,help="how many marks one player may have up at once",steps={"four","eight","twelve"},counts={4,8,12}},{key="last",name="How long they last",start=1,help="when a mark fades by itself",steps={"until pushed out","five minutes","one minute"},frames={false,30*300,30*60}},}G.PATTERN_STORE="sprayTag"G.BUTTON_STORE="sprayKey"G.BUTTONS={{name="D-pad left",button=L_JPAD or 0x0200,glyph={pad="DPAD",padText="<",key="D<"}},{name="X",button=X_BUTTON or 0x0040,glyph={pad="X",key="X"}},{name="Y",button=Y_BUTTON or 0x0080,glyph={pad="Y",key="Y"}},{name="D-pad right",button=R_JPAD or 0x0100,glyph={pad="DPAD",padText=">",key="D>"}},}
local eI=MAX_PLAYERS or 16
function G.opt(key)
local text=gGlobalSyncTable[G.OPTS_KEY]if type(text)~="string"then text=""end
for index,row in ipairs(G.OPTS)do
if row.key==key then
local step=tonumber(string.sub(text,index,index))or row.start or 1
if step<1 or step>#row.steps then step=row.start or 1 end
return step
end
end
return 1
end
local function ai()return OF.modifiers~=nil and OF.modifiers.ROW_RANK or"twists"end
function G.set_opt(key,step,bR)if bR==nil and not OF.perms.can(ai())then
return false,"Your rank cannot do that."end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.OPTS_ACTION,tonumber(step),nil,tostring(key))end
return false,"No host to ask yet - try again in a second."end
local digits,found={},false
for index,row in ipairs(G.OPTS)do
local now=G.opt(row.key)if row.key==key then
now=math.floor(tonumber(step)or row.start or 1)if now<1 or now>#row.steps then now=row.start or 1 end
found=true
end
digits[index]=tostring(now)end
if not found then return false,"No such setting."end
OF.util.publish(G.OPTS_KEY,table.concat(digits))return true
end
function G.each()
local row=G.OPTS[1]return math.min(row.counts[G.opt("each")]or 8,G.LOBBY_MAX)end
function G.lasts()
local row=G.OPTS[2]return row.frames[G.opt("last")]or false
end
function G.reset_mine()
local moved=false
for bS=1,G.WHEEL_SLOTS do
if G.wheel_pattern(bS)~=bS then
moved=G.set_wheel_pattern(bS,bS)or moved
end
end
if G.my_pattern()~=1 then
moved=(G.set_pattern(1)~=false)or moved
end
if G.my_mode~=nil and G.my_mode()~=1 then
moved=(G.set_mode(1)~=false)or moved
end
if G.my_size()~=1 then moved=G.set_size(1)or moved end
if G.ground_index()~=1 then moved=G.set_ground_index(1)or moved end
if G.ground_size()~=2 then moved=G.set_ground_size(2)or moved end
return moved
end
function G.reset_page()
local lobby=true
if OF.modifiers~=nil and OF.util.asks(OF.modifiers,"reset_keys")then
lobby=OF.modifiers.reset_keys({G.KEY})end
if OF.perms.can(ai())then
for _,row in ipairs(G.OPTS)do
if G.opt(row.key)~=(row.start or 1)then G.set_opt(row.key,row.start or 1)end
end
else
lobby=false
end
G.reset_mine()if G.my_button_index()~=1 then G.set_button(1)end
if lobby then return true,"Spray paint: the lobby's back to its defaults, your own settings too."end
return true,"Spray paint: your own settings back - the lobby's ask a higher rank."end
local bf={{"................","................","...222....222...","..21112..21112..",".21111122111112.",".21311111111112.",".21111111111112.",".21111111111112.","..211111111112..","...2111111112...","....21111112....",".....211112.....","......2112......",".......22.......","................","................"},{".......22.......","......2112......","......2112......",".....211112.....","2222221111222222","2111111111111112",".21111311111112.","..211111111112..","...2111111112...","...2111221112...","..211122221112..","..21122..22112..",".2112......2112.",".222........222.","................","................"},{"........2222....",".......21112....","......21112.....",".....21112......","....21112.......","...211112222....","..2111111112....","...22221112.....","......21112.....",".....21112......","....2112........","...2112.........","..212...........","..22............","................","................"},}
local function ae(dN)
local d2=bf[dN]or bf[1]
local out={}for row=1,G.GRID do
local line=d2[row]or""for col=1,G.GRID do
local cF=string.sub(line,col,col)if cF==" "then cF="1"end
out[#out+1]=(cF=="1"or cF=="2"or cF=="3")and cF or"0"end
end
return table.concat(out)end
G.starter_px=ae
function G.valid_px(dO)return type(dO)=="string"and#dO==G.GRID*G.GRID and string.find(dO,"[^0-9a-f]")==nil
end
function G.tag_px(n)n=math.max(1,math.min(#G.PATTERNS,math.floor(tonumber(n)or 1)))
local a=OF.util.asks(OF.util,"stored")and OF.util.stored(G.TAG_STORE..n.."a")or nil
local b=OF.util.asks(OF.util,"stored")and OF.util.stored(G.TAG_STORE..n.."b")or nil
local d3=(type(a)=="string"and type(b)=="string")and(a..b)or nil
if G.valid_px(d3)then return d3 end
return ae(n)end
function G.set_tag_px(n,px)n=math.max(1,math.min(#G.PATTERNS,math.floor(tonumber(n)or 1)))if not G.valid_px(px)then return false end
local half=#px//2
OF.util.store_soon(G.TAG_STORE..n.."a",string.sub(px,1,half))
OF.util.store_soon(G.TAG_STORE..n.."b",string.sub(px,half+1))G.tagVersion=(G.tagVersion or 0)+1
return true
end
function G.my_size()
local n=OF.util.stored_integer(G.SIZE_STORE,1)or 1
if n<1 or n>#G.SIZES then n=1 end
return n
end
function G.set_size(n)n=math.floor(tonumber(n)or 1)if n<1 or n>#G.SIZES then n=1 end
OF.util.store_integer(G.SIZE_STORE,n)return true
end
G.RECTS_MOST=128
function G.rects(d4)
local dP=G.GRID
local open,out={},{}for y=0,dP-1 do
local runs={}
local x=0
while x<dP do
local c=tonumber(string.sub(d4,y*dP+x+1,y*dP+x+1),16)or 0
local x1=x+1
while x1<dP and(tonumber(string.sub(d4,y*dP+x1+1,y*dP+x1+1),16)or 0)==c do x1=x1+1 end
if c~=0 then runs[#runs+1]={x,x1,c}end
x=x1
end
local cp={}for _,r in ipairs(runs)do
local key=r[1]..":"..r[2]..":"..r[3]
local bg=open[key]if bg~=nil then
bg[4]=y+1
else
bg={r[1],y,r[2],y+1,r[3]}out[#out+1]=bg
end
cp[key]=bg
end
open=cp
end
while#out>G.RECTS_MOST do table.remove(out)end
return out
end
function G.my_pattern()
local n=OF.util.stored_integer(G.PATTERN_STORE,1)or 1
if n<1 or n>#G.PATTERNS then n=1 end
return n
end
function G.set_pattern(n)n=math.floor(tonumber(n)or 1)if n<1 or n>#G.PATTERNS then n=1 end
OF.util.store_integer(G.PATTERN_STORE,n)G.lastPattern=nil
return true
end
G.WHEEL_SLOTS=3
G.WHEEL_STORE="sprayTagWheel"G.HOLD_FRAMES=8
G.WHEEL_OPEN_FRAMES=6
G.lastPattern=nil
G.wheel={tracking=false,held=0,open=false,choice=nil,phase=0,lit={}}
function G.wheel_pattern(bT)
local n=OF.util.stored_integer(G.WHEEL_STORE..tostring(bT),bT)or bT
if n<1 or n>#G.PATTERNS then n=((bT-1)%#G.PATTERNS)+1 end
return n
end
function G.set_wheel_pattern(bh,n)bh=math.floor(tonumber(bh)or 0)if bh<1 or bh>G.WHEEL_SLOTS then return false end
n=math.floor(tonumber(n)or 1)if n<1 or n>#G.PATTERNS then n=1 end
OF.util.store_integer(G.WHEEL_STORE..tostring(bh),n)return true
end
function G.tap_pattern()
local n=G.lastPattern
if type(n)=="number"and n>=1 and n<=#G.PATTERNS then return n end
return G.my_pattern()end
G.STICK_DEAD=30
function G.sector(cO,cP)
local x,y=cO or 0,cP or 0
if(x*x+y*y)<(G.STICK_DEAD*G.STICK_DEAD)then return nil end
local cq=2*math.pi/G.WHEEL_SLOTS
local index=math.floor((math.atan(x,y)+cq/2)/cq)%G.WHEEL_SLOTS
return index+1
end
function G.close_wheel()
local w=G.wheel
w.tracking,w.held,w.open,w.choice,w.phase=false,0,false,nil,0
end
function G.step_wheel_ramps()
local w=G.wheel
if w.open then
if w.phase<G.WHEEL_OPEN_FRAMES then w.phase=w.phase+1 end
elseif w.phase>0 then
w.phase=w.phase-1
end
for ch=1,G.WHEEL_SLOTS do
local at=w.lit[ch]or 0
if w.choice==ch and w.open then at=math.min(4,at+1)else at=math.max(0,at-1)end
w.lit[ch]=at
end
end
function G.my_button_index()
local n=OF.util.stored_integer(G.BUTTON_STORE,1)or 1
if n<1 or n>#G.BUTTONS then n=1 end
return n
end
function G.set_button(n)n=math.floor(tonumber(n)or 1)if n<1 or n>#G.BUTTONS then n=1 end
OF.util.store_integer(G.BUTTON_STORE,n)return true
end
function G.button_taken(index)
local entry=G.BUTTONS[index or G.my_button_index()]if entry==nil then return nil end
if entry.name=="X"and OF.util.asks(OF.moves,"stop")then
local cQ=OF.moves.stop("dash")if cQ~=nil and cQ.speed~=nil then return"the air dash"end
end
if entry.name=="Y"and OF.util.asks(OF.ragdoll,"switched_on")and OF.ragdoll.switched_on()then
return"the ragdoll"end
return nil
end
function G.may_spray()
local aA=OF.modifiers
if aA==nil or type(aA.in_force)~="function"then
return false,"Spray paint is not loaded.",true
end
if(aA.in_force(G.KEY)or 0)<=0 then
if OF.groups.plays(0)then
return false,"Not while a round has you.",true
end
return false,"Spray paint is off for you.",true
end
if OF.groups.plays(0)then
return false,"Not while a round has you.",true
end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)then
return false,"Not while you are watching.",true
end
if not OF.perms.can("spray")then
return false,"Your rank cannot spray."end
return true
end
local function bi(cG)return math.floor(cG*32768/math.pi+0.5)end
function G.angles(nx,ny,nz,cR)
local h=math.sqrt(nx*nx+nz*nz)if h<0.05 then
local yaw=((cR or 0)+0x8000)%0x10000
if ny<0 then return 0x8000,yaw end
return 0,yaw
end
return bi(math.atan(h,ny)),bi(math.atan(nx,nz))%0x10000
end
function G.is_wall(b5)if b5==nil or b5.surface==nil or b5.hitPos==nil then return false end
local n=b5.surface.normal
if n==nil or b5.surface.object~=nil then return false end
return math.abs(n.y or 0)<0.5
end
function G.wall_ahead(m)if m==nil or m.pos==nil or m.faceAngle==nil then return nil end
local yaw=(m.faceAngle.y or 0)*math.pi/32768
local fx,fz=math.sin(yaw),math.cos(yaw)
local dv=OF.util.optional("collision_find_surface_on_ray",nil,m.pos.x,m.pos.y+G.WALL_FROM,m.pos.z,fx*G.WALL_REACH,0,fz*G.WALL_REACH)if not G.is_wall(dv)then return nil end
return dv
end
function G.aim(m)m=m or gMarioStates[0]if m==nil or m.pos==nil then return nil,"Nothing to spray from here."end
local aj=gLakituState
if aj==nil or aj.pos==nil or aj.focus==nil then
return nil,"There is no camera to aim along."end
local dx=aj.focus.x-aj.pos.x
local dy=aj.focus.y-aj.pos.y
local dz=aj.focus.z-aj.pos.z
local length=math.sqrt(dx*dx+dy*dy+dz*dz)if length<1 then return nil,"There is no camera to aim along."end
dx,dy,dz=dx/length,dy/length,dz/length
local ex,ey,ez=aj.pos.x-m.pos.x,aj.pos.y-m.pos.y,aj.pos.z-m.pos.z
local cS=math.sqrt(ex*ex+ey*ey+ez*ez)+G.REACH
local aU=OF.util.optional("collision_find_surface_on_ray",nil,aj.pos.x,aj.pos.y,aj.pos.z,dx*cS,dy*cS,dz*cS)if not G.is_wall(aU)then
local cr=G.wall_ahead(m)if cr~=nil then aU=cr end
end
if aU==nil or aU.surface==nil or aU.hitPos==nil then
return nil,"Nothing in reach to spray on."end
local hx,hy,hz=aU.hitPos.x,aU.hitPos.y,aU.hitPos.z
local bM=aU.surface
local n=bM.normal
if n==nil then return nil,"Nothing in reach to spray on."end
local d5,d6,d7=n.x or 0,n.y or 0,n.z or 0
if bM.object~=nil then
return nil,"Sprays stick to the level itself, not to things that move."end
local gx,gy,gz=hx-m.pos.x,hy-m.pos.y,hz-m.pos.z
if gx*gx+gy*gy+gz*gz>G.REACH*G.REACH then
return nil,"That is out of reach."end
local dd,yaw=G.angles(d5,d6,d7,m.faceAngle~=nil and m.faceAngle.y or 0)return{x=hx+d5*G.LIFT,y=hy+d6*G.LIFT,z=hz+d7*G.LIFT,p=dd,yw=yaw,}end
local J={}
local aV=1
local aB=-9999
local ad={}
local aQ={}
function G.records()return J
end
function G.count(aL)
local n=0
for _,dw in ipairs(J)do
if dw.fading==nil and(aL==nil or dw.o==aL)then
n=n+1
end
end
return n
end
local function O()return OF.util.optional("get_global_timer",0)or 0
end
local cH={level=nil,area=nil,act=nil,world=nil,text=nil}G.roomKeyBuilt=0
function G.room_key(level,area,cT,world)
local k=cH
if k.text~=nil and k.level==level and k.area==area and k.act==cT and k.world==world then
return k.text
end
k.level,k.area,k.act,k.world=level,area,cT,world
k.text=tostring(level).."/"..tostring(area).."/"..tostring(cT).."/"..tostring(world or"-")G.roomKeyBuilt=G.roomKeyBuilt+1
return k.text
end
function G.world_code(raw)if OF.util.asks(OF.warp,"code")then
local code=OF.warp.code(raw==true)if type(code)=="string"and code~=""then return code end
end
return"-"end
function G.here()
local de=gNetworkPlayers[0]if de==nil then return nil end
return G.room_key(de.currLevelNum,de.currAreaIndex,de.currActNum,G.world_code())end
local function find(id)for index,dA in ipairs(J)do
if dA.id==id then return dA,index end
end
return nil
end
local function b6()for cU=0,G.SLOTS-1 do
if not aQ[cU]then return cU end
end
return nil
end
local function ay(cV)
local o=cV.obj
cV.obj=nil
if o~=nil and o.activeFlags~=0 and o.oBehParams==G.MARK+(cV.slot or-1)then
OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function bj(cW,index)ay(cW)if cW.slot~=nil then aQ[cW.slot]=nil end
table.remove(J,index)end
function G.apply_add(az,cs)if type(az)~="table"or tonumber(az.id)==nil then return false end
if find(az.id)~=nil then return false end
local bU=b6()if bU==nil then
local bk=J[1]if bk==nil then return false end
bU=bk.slot
bj(bk,1)end
az.slot=bU
aQ[bU]=true
az.shown=cs and G.FADE or 0
az.fading=nil
table.insert(J,az)aV=math.max(aV,az.id+1)if not cs and az.room==G.here()then
OF.util.optional("play_sound",nil,SOUND_GENERAL_FLAME_OUT or 0,{x=az.x,y=az.y,z=az.z})end
return true
end
function G.apply_drop(id)
local cX=find(tonumber(id))if cX==nil or cX.fading~=nil then return false end
cX.fading=G.FADE
return true
end
function G.apply_clear(aM)
local n=0
for _,cY in ipairs(J)do
if cY.fading==nil and(aM==nil or cY.o==aM)then
cY.fading=G.FADE
n=n+1
end
end
return n
end
function G.forget_all()for index=#J,1,-1 do bj(J[index],index)end
aB=-9999
ad={}aV=1
end
local function a3(al,df)return{ofp=G.ADD,i=al.id,o=al.o,k=al.room,x=math.floor(al.x+0.5),y=math.floor(al.y+0.5),z=math.floor(al.z+0.5),p=al.p,w=al.yw,t=al.t,r=al.r,g=al.g,b=al.b,q=df and 1 or 0,px=al.px,sz=al.sz,}end
local function aw(v,fallback)v=tonumber(v)if v==nil or v~=v then return fallback end
return math.max(0,math.min(255,math.floor(v)))end
local function bl(v)v=tonumber(v)if v==nil or v~=v or v==math.huge or v==-math.huge then return 0 end
return(math.floor(v)+32768)%65536-32768
end
local function aR(v)v=tonumber(v)if v==nil or v~=v or math.abs(v)>65536 then return 0 end
return v
end
local function a4(data)
local id=tonumber(data.i)if id==nil or id~=id or type(data.k)~="string"then return nil end
local t=tonumber(data.t)if t==nil or t~=t then t=1 end
return{id=id,o=tonumber(data.o)or 0,room=data.k,x=aR(data.x),y=aR(data.y),z=aR(data.z),p=bl(data.p),yw=bl(data.w),t=math.max(1,math.min(#G.PATTERNS,math.floor(t))),r=aw(data.r,255),g=aw(data.g,255),b=aw(data.b,255),px=G.valid_px(data.px)and data.px or ae(1),sz=math.max(1,math.min(#G.SIZES,math.floor(tonumber(data.sz)or 1))),}end
local function aC(id)if not OF.util.is_host()then return false end
if G.apply_drop(id)then
OF.util.tell_all({ofp=G.DROP,i=id})return true
end
return false
end
function G.host_evict(aN)
local each=G.each()while G.count(aN)>each do
local bn=nil
for _,cZ in ipairs(J)do
if cZ.fading==nil and cZ.o==aN then bn=cZ;break end
end
if bn==nil or not aC(bn.id)then break end
end
while G.count()>G.LOBBY_MAX do
local bo=nil
for _,dB in ipairs(J)do
if dB.fading==nil then bo=dB;break end
end
if bo==nil or not aC(bo.id)then break end
end
end
function G.host_sees(cI)
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if cI==nil or me==nil then return false end
if cI==me then return true end
return cI.currAreaSyncValid~=false and cI.currLevelNum==me.currLevelNum
and cI.currAreaIndex==me.currAreaIndex and cI.currActNum==me.currActNum
end
function G.host_take(R,ap)if not OF.util.is_host()then return false,"Only the host."end
if type(ap)~="table"then return false,"That spray did not arrive whole."end
local np=gNetworkPlayers[R]if np==nil or not np.connected then return false,"They have left."end
if OF.perms.tier(R)<OF.perms.required("spray",R)then
return false,"Your rank cannot spray."end
if OF.groups.plays(R)then
return false,"Not while a round has you."end
local now=O()
local dQ=ad[np.globalIndex]or-9999
if now-dQ<G.GAP-2 then return false,nil end
local m=gMarioStates[R]
local x,y,z=tonumber(ap.x),tonumber(ap.y),tonumber(ap.z)if m==nil or x==nil or y==nil or z==nil then
return false,"That spray did not arrive whole."end
if x~=x or y~=y or z~=z or math.abs(x)>65536 or math.abs(y)>65536 or math.abs(z)>65536 then
return false,"That spray did not arrive whole."end
if G.host_sees(np)then
local d8,d9,ea=x-m.pos.x,y-m.pos.y,z-m.pos.z
local d=d8*d8+d9*d9+ea*ea
if not(d<=G.HOST_REACH*G.HOST_REACH)then
return false,"That is out of reach."end
end
local here=G.room_key(np.currLevelNum,np.currAreaIndex,np.currActNum,G.world_code(true))if ap.k~=here then return false,nil end
ad[np.globalIndex]=now
local c_=a4({i=aV,o=np.globalIndex,k=here,x=x,y=y,z=z,p=ap.p,w=ap.w,t=ap.t,r=ap.r,g=ap.g,b=ap.b,px=ap.px,sz=ap.sz,})c_.born=now
G.apply_add(c_,false)
OF.util.tell_all(a3(c_,false))G.host_evict(np.globalIndex)return true
end
function G.host_expire()if not OF.util.is_host()then return 0 end
local ct=G.lasts()if not ct then return 0 end
local now,n=O(),0
for _,cu in ipairs(J)do
if cu.fading==nil and cu.born~=nil and now-cu.born>=ct then
if aC(cu.id)then n=n+1 end
end
end
return n
end
function G.host_clear(aO)if not OF.util.is_host()then return false,"Only the host."end
local n=G.apply_clear(aO)
OF.util.tell_all({ofp=G.CLEAR,o=aO})if n==0 then return true,"There were no sprays to clear."end
return true
end
function G.send_list(bV)if not OF.util.is_host()then return 0 end
local n=0
for _,dC in ipairs(J)do
if dC.fading==nil then
local dR=OF.util.send_to_player(bV,a3(dC,true))if dR then n=n+1 end
end
end
return n
end
function G.my_colour()
local dg=gNetworkPlayers[0]
local get=network_player_get_override_palette_color_channel
if dg~=nil and type(get)=="function"then
local part=CAP or 6
local eb,r=pcall(get,dg,part,0)
local ec,g=pcall(get,dg,part,1)
local ed,b=pcall(get,dg,part,2)if eb and ec and ed and type(r)=="number"and type(g)=="number"and type(b)=="number"then
return r,g,b
end
end
return OF.util.player_color(0)end
function G.press(m,a1)m=m or gMarioStates[0]
local ok,why=G.may_spray()if not ok then return false,why end
local now=O()if now-aB<G.GAP then return false,nil end
local bN,c0=G.aim(m)if bN==nil then return false,c0 end
aB=now
local r,g,b=G.my_colour()
local b7={ofp=G.ASK,k=G.here(),x=math.floor(bN.x+0.5),y=math.floor(bN.y+0.5),z=math.floor(bN.z+0.5),p=bN.p,w=bN.yw,t=a1 or G.tap_pattern(),r=r,g=g,b=b,}b7.px=G.tag_px(b7.t)b7.sz=G.my_size()if a1~=nil then G.lastPattern=a1 end
if OF.util.is_host()then
return G.host_take(0,b7)end
if not OF.util.send_to_host(b7)then
return false,"No host to ask yet - try again in a second."end
return true
end
G.MODE_STORE="sprayMode"G.MODES={{key="mark",name="your mark"},{key="ground",name="the ground"}}G.GROUND_RANK="spawn_object"G.GROUND_STORE="sprayGround"G.GROUND_OWN_STORE="sprayGroundOwn"G.GROUND_SIZE_STORE="sprayGroundSize"G.GROUND_PACE=8
G.GROUND_MIX=0.85
G.GROUND_SOFT=0.4
G.GROUND_SIZES={{name="small",units=160},{name="normal",units=260},{name="big",units=400}}G.GROUND_COLOURS={{key="green",name="Green",rgb={80,152,60}},{key="white",name="White",rgb={238,240,246}},{key="yellow",name="Yellow",rgb={224,198,120}},{key="grey",name="Grey",rgb={130,130,136}},{key="brown",name="Brown",rgb={114,84,58}},{key="lightblue",name="Light blue",rgb={170,214,242}},{key="blue",name="Blue",rgb={52,104,214}},{key="red",name="Red",rgb={208,56,50}},{key="orange",name="Orange",rgb={236,138,44}},{key="pink",name="Pink",rgb={238,92,168}},{key="purple",name="Purple",rgb={132,78,190}},{key="black",name="Black",rgb={34,34,38}},{key="own",name="Your own",own=true},}
local function am(store,most,fallback)
local n=OF.util.stored_integer(store,fallback)or fallback
if n<1 or n>most then n=fallback end
return n
end
function G.my_mode()return am(G.MODE_STORE,#G.MODES,1)end
function G.set_mode(n)n=math.floor(tonumber(n)or 1)if n<1 or n>#G.MODES then n=1 end
OF.util.store_integer(G.MODE_STORE,n)G.close_wheel()return true
end
function G.ground_mode()return G.MODES[G.my_mode()].key=="ground"end
function G.ground_size()return am(G.GROUND_SIZE_STORE,#G.GROUND_SIZES,2)end
function G.set_ground_size(n)n=math.floor(tonumber(n)or 2)if n<1 or n>#G.GROUND_SIZES then n=2 end
OF.util.store_integer(G.GROUND_SIZE_STORE,n)return true
end
function G.ground_index()return am(G.GROUND_STORE,#G.GROUND_COLOURS,1)end
function G.set_ground_index(n)n=math.floor(tonumber(n)or 1)if n<1 or n>#G.GROUND_COLOURS then n=1 end
OF.util.store_integer(G.GROUND_STORE,n)return true
end
function G.ground_named(key)for i,c in ipairs(G.GROUND_COLOURS)do if c.key==key then return i end end
return nil
end
function G.ground_own()
local aD=OF.util.stored_integer(G.GROUND_OWN_STORE,-1)or-1
if aD<0 or aD>0xFFFFFF then return G.my_colour()end
return(aD>>16)&255,(aD>>8)&255,aD&255
end
function G.set_ground_own(r,g,b)
local function byte(v)return math.max(0,math.min(255,math.floor((tonumber(v)or 0)+0.5)))end
OF.util.store_integer(G.GROUND_OWN_STORE,(byte(r)<<16)|(byte(g)<<8)|byte(b))return true
end
function G.ground_colour()
local c=G.GROUND_COLOURS[G.ground_index()]if c.own then
local r,g,b=G.ground_own()return r,g,b,c
end
return c.rgb[1],c.rgb[2],c.rgb[3],c
end
function G.may_paint_ground()
local ok,why,dh=G.may_spray()if not ok then return false,why,dh end
if not OF.perms.can(G.GROUND_RANK)then
return false,"Your rank cannot paint the ground."end
local d1=OF.terrain
if d1==nil or type(d1.paint)~="function"or type(d1.ready)~="function"or not d1.ready()then
return false,"The ground cannot be painted here."end
if type(d1.door_open)=="function"and not d1.door_open()then
return false,"The ground can be painted in the free-play world only."end
return true
end
local bp=-9999
function G.paint_ground(m)m=m or gMarioStates[0]
local ok,why=G.may_paint_ground()if not ok then return false,why end
local now=O()if now-bp<G.GROUND_PACE then return false,nil end
local cv,c1=G.aim(m)if cv==nil then return false,c1 end
bp=now
local r,g,b=G.ground_colour()
local done,refused=OF.terrain.paint(cv.x,cv.y,cv.z,G.GROUND_SIZES[G.ground_size()].units,{r,g,b},{mix=G.GROUND_MIX,soft=G.GROUND_SOFT})if done==false then
return false,refused=="round"and"The ground can be painted in the free-play world only."or"The ground refused that stroke."end
local ff=OF.util.asks(OF.terrain,"_")and OF.terrain._.undo or nil
local join=ff~=nil and ff.JOIN or 45
if now-(G.groundStrokeAt or-9999)>join and OF.util.asks(OF.zoneworld,"remember")then
OF.zoneworld.remember()end
G.groundStrokeAt=now
G.groundShown=now
return true
end
G.GROUND_RING_FRAMES=30
local aE={x=0,y=0,z=0}
function G.draw_ground_cursor()if not G.ground_mode()or OF.util.world_ring==nil then return false end
local now=O()
local bW=G.groundShown
if bW==nil or now-bW>G.GROUND_RING_FRAMES then return false end
if OF.util.menu_has_screen()then return false end
local cw=G.aim(gMarioStates[0])if cw==nil then return false end
local r,g,b=G.ground_colour()
local left=1-(now-bW)/G.GROUND_RING_FRAMES
local di=0.8+0.2*math.sin(now*0.25)aE.x,aE.y,aE.z=cw.x,cw.y+4,cw.z
local cx=G.GROUND_SIZES[G.ground_size()].units
OF.util.world_ring(aE,cx,40,4,20,20,24,math.floor(150*left))
OF.util.world_ring(aE,cx,40,2,r,g,b,math.floor(235*left*di))return true
end
function G.read_ground_button(m,pad,entry,dS)G.close_wheel()if not dS then return false end
if OF.util.has_flag(pad.buttonDown or 0,Z_TRIG or 0x2000)then return false end
G.groundShown=O()
local cJ=OF.util.has_flag(pad.buttonPressed or 0,entry.button)
local ok,why=G.paint_ground(m)if not ok and why~=nil and cJ and OF.util.asks(OF.notify,"show")then
OF.notify.show(why,"warn",3)end
return ok
end
G.gwheel={open=false,hue=0,sat=0,val=1,from=nil,latch=true}
function G.hsv(h,s,v)h=(h%1)*6
local i=math.floor(h)
local f=h-i
local p,q,t=v*(1-s),v*(1-s*f),v*(1-s*(1-f))
local r,g,b
if i==0 then r,g,b=v,t,p
elseif i==1 then r,g,b=q,v,p
elseif i==2 then r,g,b=p,v,t
elseif i==3 then r,g,b=p,q,v
elseif i==4 then r,g,b=t,p,v
else r,g,b=v,p,q end
return math.floor(r*255+0.5),math.floor(g*255+0.5),math.floor(b*255+0.5)end
function G.to_hsv(r,g,b)r,g,b=r/255,g/255,b/255
local hi,lo=math.max(r,g,b),math.min(r,g,b)
local d=hi-lo
local h=0
if d>0 then
if hi==r then h=((g-b)/d)%6
elseif hi==g then h=(b-r)/d+2
else h=(r-g)/d+4 end
h=h/6
end
return h%1,hi>0 and d/hi or 0,hi
end
function G.open_ground_wheel()
local W=G.gwheel
local r,g,b=G.ground_own()if not OF.util.asks(OF.cwheel,"start")then return false end
OF.cwheel.start(W,r,g,b,{title=OF.lang.t("Your own ground colour")})W.open=true
if OF.panel~=nil and OF.panel.open and type(OF.panel.close)=="function"then OF.panel.close()end
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("spray",true)end
return true
end
function G.close_ground_wheel(keep)
local W=G.gwheel
if not W.open then return false end
W.open=false
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("spray",false)end
if keep~=false then
local r,g,b=G.hsv(W.hue,W.sat,W.val)G.set_ground_own(r,g,b)if OF.util.asks(OF.cwheel,"remember")then OF.cwheel.remember(r,g,b)end
local own=G.ground_named("own")if own~=nil then G.set_ground_index(own)end
if OF.util.asks(OF.notify,"show")then
OF.notify.show("Your own ground colour is kept.","good",3)end
end
return true
end
function G.ground_wheel_input(m)
local W=G.gwheel
if m==nil or m.controller==nil or not OF.util.asks(OF.cwheel,"input")then return end
local b8=OF.cwheel.input(W,m)if b8=="keep"then G.close_ground_wheel(true)elseif b8=="back"then G.close_ground_wheel(false)end
end
function G.draw_ground_wheel()
local W=G.gwheel
if OF.hud==nil or not W.open or not OF.util.asks(OF.cwheel,"draw")then return false end
return OF.cwheel.draw(W)end
local ao=false
local models=nil
function G.models()if ao then return models end
ao=true
if not OF.util.optional("mod_file_exists",false,"actors/"..G.CARRIER..".bin")then return nil end
local id=OF.util.optional("smlua_model_util_get_id",nil,G.CARRIER)if type(id)~="number"or id==E_MODEL_ERROR_MODEL then return nil end
models={}for index=1,#G.PATTERNS do models[index]=id end
return models
end
function G.forget_models()ao=false
models=nil
end
local bq={}
local br={}G.TAG_CMDS=2+math.ceil(128/8)*9+2
local function T(part)return OF.util.optional("gfx_get_from_name",nil,"of_spray_tag_"..part)end
local bO={}
local function bJ(c2,c)
local b9=G.PALETTE[c]if b9=="own"or b9==nil then return c2.r or 255,c2.g or 255,c2.b or 255 end
return b9[1],b9[2],b9[3]end
function G.build_slot(dD,eO,dE)
local aW=G.rects(dD.px or ae(1))
local ee=G.MODEL_RADIUS
local bX=2*ee/G.GRID
local v=dE
local bY=0
for _,q in ipairs(aW)do
local r,g,b=bJ(dD,q[5])
local ef,eg=-ee+q[1]*bX,-ee+q[3]*bX
local z0,z1=-ee+q[2]*bX,-ee+q[4]*bX
for _,c in ipairs({{ef,z0},{eg,z0},{eg,z1},{ef,z1}})do
v.x,v.y,v.z=c[1],0,c[2]v.tu,v.tv=0,0
v.r,v.g,v.b,v.a,v.flag=r,g,b,255,0
bY=bY+1
if bY<#aW*4 then v=vtx_get_next_vertex(v)end
end
end
local dF,ca=T("mat"),T("revert")if dF==nil or ca==nil then return false end
local at=0
local function cmd(...)gfx_set_command(gfx_get_command(eO,at),...)at=at+1
end
cmd("gsSPDisplayList(%g)",dF)cmd("gsDPSetEnvColor(%i, %i, %i, %i)",255,255,255,0)
local ci=dE
local done=0
while done<#aW do
local n=math.min(8,#aW-done)cmd("gsSPVertex(%v, %i, %i)",ci,n*4,0)for k=0,n-1 do
local o=k*4
cmd("gsSP2Triangles(%i, %i, %i, %i, %i, %i, %i, %i)",o,o+1,o+2,0,o,o+2,o+3,0)end
done=done+n
if done<#aW then
for _=1,n*4 do ci=vtx_get_next_vertex(ci)end
end
end
cmd("gsSPDisplayList(%g)",ca)cmd("gsSPEndDisplayList()")while at<G.TAG_CMDS do cmd("gsDPNoOp()")end
return true
end
function G.slot_list(cy,bZ)if gfx_create==nil or gfx_set_command==nil or gfx_get_command==nil or vtx_create==nil then
return nil
end
local aF=cy.slot
local dl=bq[aF]if dl==nil then
local name="of_spray_tagdl_"..tostring(aF)dl=OF.util.optional("gfx_get_from_name",nil,name)or gfx_create(name,G.TAG_CMDS)if dl==nil then return nil end
bq[aF]=dl
if OF.util.asks(OF.terrain,"budget")then OF.terrain.budget.take("spray","dl",1)end
end
local cb=bO[aF]if cb==nil then
local name="of_spray_tagvx_"..tostring(aF)cb=OF.util.optional("vtx_get_from_name",nil,name)or vtx_create(name,G.RECTS_MOST*4)if cb==nil then return nil end
bO[aF]=cb
end
local says=br[aF]if says==nil or says.id~=cy.id then
if not G.build_slot(cy,dl,cb)then return nil end
says={id=cy.id,alpha=-1}br[aF]=says
end
if says.alpha~=bZ then
gfx_set_command(gfx_get_command(dl,1),"gsDPSetEnvColor(%i, %i, %i, %i)",255,255,255,bZ)says.alpha=bZ
end
return dl
end
function G.alpha_of(c3)
local share=math.min(c3.shown or 0,G.FADE)/G.FADE
if c3.fading~=nil then share=math.min(share,c3.fading/G.FADE)end
return math.floor(G.ALPHA*share+0.5)end
local function bs(dG)
local o=dG.obj
return o~=nil and o.activeFlags~=0 and o.oBehParams==G.MARK+dG.slot
end
local function place(aP,bt)
local id=bt[aP.t]or bt[1]if id==nil then return nil end
local size=(G.SIZES[aP.sz or 1]or G.SIZES[1]).units
local scale=size/(2*G.MODEL_RADIUS)
local spawn=OF.util.asks(OF.slots,"spawn_non_sync")and OF.slots.spawn_non_sync
or spawn_non_sync_object
if spawn==nil then return nil end
local o=spawn(id_bhvStaticObject,id,aP.x,aP.y,aP.z,function(a5)a5.oFaceAnglePitch,a5.oFaceAngleYaw,a5.oFaceAngleRoll=aP.p,aP.yw,0
a5.oMoveAnglePitch,a5.oMoveAngleYaw=aP.p,aP.yw
a5.oBehParams=G.MARK+aP.slot
a5.hookRender=1
OF.util.optional("obj_scale",nil,a5,scale)end)return o
end
function G.drawn_here()if not OF.groups.affects(0)then return false end
return true
end
function G.frame()for index=#J,1,-1 do
local bu=J[index]bu.shown=math.min((bu.shown or 0)+1,G.FADE)if bu.fading~=nil then
bu.fading=bu.fading-1
if bu.fading<=0 then bj(bu,index)end
end
end
local here=G.here()
local drawn=G.drawn_here()
local bw=drawn and G.models()or nil
local bx=0
for _,bz in ipairs(J)do
if bw~=nil and bz.room==here then
if not bs(bz)then bz.obj=place(bz,bw)end
if bz.obj~=nil then bx=bx+1 end
elseif bz.obj~=nil then
ay(bz)end
end
return bx
end
local aG={}
local function a6(o)
local dH=o.header~=nil and o.header.gfx or nil
local root=dH~=nil and dH.sharedChild or nil
if root==nil then return nil end
local want=GRAPH_NODE_TYPE_DISPLAY_LIST or 0x01B
local bA,b_=root,0
while bA~=nil and b_<4 do
if bA.type==want then
return OF.util.optional("cast_graph_node",nil,bA)end
bA=bA.children
b_=b_+1
end
return nil
end
function G.on_render(o)if o==nil then return false end
if G.paint_render(o)then return true end
local cj=(o.oBehParams or 0)-G.MARK
if cj<0 or cj>=G.SLOTS then return false end
local cz=nil
for _,one in ipairs(J)do
if one.slot==cj then cz=one;break end
end
if cz==nil then return false end
local eh=G.slot_list(cz,G.alpha_of(cz))if eh==nil then return false end
local key="tag"
local bB=aG[key]if bB==nil then
bB=a6(o)aG[key]=bB
end
if bB==nil then return false end
bB.displayList=eh
return true
end
G.PAINT={most=40,life=900,fade=30,size=64,alpha=235,lift=2,past=30,mark=0x50414900,rim=12,drops=3}G.splats={}
local a7,bC,a8={},{},{}
function G.colour_of(aX)
local dj=gNetworkPlayers~=nil and gNetworkPlayers[aX]or nil
local get=network_player_get_override_palette_color_channel
if dj~=nil and type(get)=="function"then
local part=CAP or 6
local ei,r=pcall(get,dj,part,0)
local ej,g=pcall(get,dj,part,1)
local ek,b=pcall(get,dj,part,2)if ei and ej and ek and type(r)=="number"and type(g)=="number"and type(b)=="number"then
return r,g,b
end
end
return OF.util.player_color(aX or 0)end
function G.splat_shape(n)
local dT={{1.0,0.78,0.92,0.7,1.0,0.86,0.66,0.95,0.8,1.0,0.72,0.9},{0.85,1.0,0.7,0.92,0.8,1.0,0.9,0.62,0.95,0.75,1.0,0.82},{0.92,0.7,1.0,0.84,0.66,0.96,1.0,0.78,0.7,0.98,0.86,0.74},}
local dm={{{0.1,1.35,0.16},{0.45,1.25,0.11},{0.72,1.45,0.13}},{{0.2,1.4,0.14},{0.55,1.3,0.1},{0.9,1.25,0.15}},{{0.05,1.3,0.12},{0.38,1.5,0.15},{0.66,1.3,0.1}},}n=((math.floor(n or 1)-1)%3)+1
return dT[n],dm[n]end
G.PAINT_CMDS=16
G.PAINT_VERTS=1+12+3*4
function G.paint_list(bD,b0)if gfx_create==nil or gfx_set_command==nil or gfx_get_command==nil or vtx_create==nil then
return nil
end
local aH=bD.slot
local ck=a7[aH]if ck==nil then
local name="of_paint_dl_"..tostring(aH)ck=OF.util.optional("gfx_get_from_name",nil,name)or gfx_create(name,G.PAINT_CMDS)if ck==nil then return nil end
a7[aH]=ck
end
local bP=bC[aH]if bP==nil then
local name="of_paint_vx_"..tostring(aH)bP=OF.util.optional("vtx_get_from_name",nil,name)or vtx_create(name,G.PAINT_VERTS)if bP==nil then return nil end
bC[aH]=bP
end
local says=a8[aH]if says==nil or says.id~=bD.id then
local dI,cc=T("mat"),T("revert")if dI==nil or cc==nil then return nil end
local rim,dn=G.splat_shape(bD.shape)
local el=G.MODEL_RADIUS*0.62
local v=bP
local function put(x,z,k)v.x,v.y,v.z=x,0,z
v.tu,v.tv=0,0
v.r,v.g,v.b,v.a,v.flag=math.floor(bD.r*k),math.floor(bD.g*k),math.floor(bD.b*k),255,0
v=vtx_get_next_vertex(v)end
put(0,0,1)
local n=G.PAINT.rim
for i=1,n do
local a=(i-1)/n*2*math.pi
put(math.cos(a)*el*rim[i],math.sin(a)*el*rim[i],0.82)end
for _,d in ipairs(dn)do
local a=d[1]*2*math.pi
local dp,dq,h=math.cos(a)*el*d[2],math.sin(a)*el*d[2],el*d[3]put(dp-h,dq-h,0.9)put(dp+h,dq-h,0.9)put(dp+h,dq+h,0.9)put(dp-h,dq+h,0.9)end
local at=0
local function cmd(...)gfx_set_command(gfx_get_command(ck,at),...)at=at+1
end
cmd("gsSPDisplayList(%g)",dI)cmd("gsDPSetEnvColor(%i, %i, %i, %i)",255,255,255,0)cmd("gsSPVertex(%v, %i, %i)",bP,G.PAINT_VERTS,0)for i=1,n,2 do
local eP,eQ=i,i%n+1
local eR,eS=i+1,(i+1)%n+1
cmd("gsSP2Triangles(%i, %i, %i, %i, %i, %i, %i, %i)",0,eQ,eP,0,0,eS,eR,0)end
for k=0,2 do
local o=1+n+k*4
cmd("gsSP2Triangles(%i, %i, %i, %i, %i, %i, %i, %i)",o,o+2,o+1,0,o,o+3,o+2,0)end
cmd("gsSPDisplayList(%g)",cc)cmd("gsSPEndDisplayList()")while at<G.PAINT_CMDS do cmd("gsDPNoOp()")end
says={id=bD.id,alpha=-1}a8[aH]=says
end
if says.alpha~=b0 then
gfx_set_command(gfx_get_command(ck,1),"gsDPSetEnvColor(%i, %i, %i, %i)",255,255,255,b0)says.alpha=b0
end
return ck
end
function G.splat_at(eo,ep,eq,eT,by,eU)
local dx,dy,dz=eT-eo,by-ep,eU-eq
local l=math.sqrt(dx*dx+dy*dy+dz*dz)if not(l>1)then return nil end
local ux,uy,uz=dx/l,dy/l,dz/l
local from=math.max(0,l-200)
local eV,eW,sz=eo+ux*from,ep+uy*from,eq+uz*from
local cl=l-from+G.PAINT.past
local aY=OF.util.optional("collision_find_surface_on_ray",nil,eV,eW,sz,ux*cl,uy*cl,uz*cl)if aY==nil or aY.surface==nil or aY.hitPos==nil or aY.surface.normal==nil then return nil end
if aY.surface.object~=nil then return nil end
local n=aY.surface.normal
local dr,yaw=G.angles(n.x,n.y,n.z,OF.util.optional("atan2s",0,uz,ux))
local L=G.PAINT.lift
return aY.hitPos.x+n.x*L,aY.hitPos.y+n.y*L,aY.hitPos.z+n.z*L,dr,yaw
end
G.paintNext=1
function G.paint_splat(bK,w,er,eX,eY,es,by,eZ)
local cm=OF.arms
if type(w)~="number"or cm==nil or cm.INDEX==nil or cm.INDEX.paint~=w then return nil end
if type(er)~="number"or type(es)~="number"then return nil end
if not G.drawn_here()then return nil end
local x,y,z,dt,yaw=G.splat_at(er,eX,eY,es,by,eZ)if x==nil then return nil end
local li=OF.util.local_from_global(bK)
local r,g,b
if li~=nil then r,g,b=G.colour_of(li)end
local list=G.splats
if#list>=G.PAINT.most then
local old=table.remove(list,1)if OF.util.owns(old.obj)then OF.util.optional("obj_mark_for_deletion",nil,old.obj)end
end
local used={}for _,one in ipairs(list)do used[one.slot]=true end
local b1=0
while used[b1]do b1=b1+1 end
local dJ={id=G.paintNext,slot=b1,x=x,y=y,z=z,p=dt,yw=yaw,r=r or 255,g=g or 255,b=b or 255,age=0,room=G.here(),shape=(math.floor(math.abs(x)+math.abs(z))%3)+1}G.paintNext=G.paintNext+1
list[#list+1]=dJ
return dJ
end
function G.paint_alpha(dK)
local eJ=G.PAINT
local k=math.min(1,(dK.age+1)/4)
local left=eJ.life-dK.age
if left<eJ.fade then k=math.min(k,math.max(0,left)/eJ.fade)end
return math.floor(eJ.alpha*k+0.5)end
function G.paint_frame()
local list=G.splats
if#list==0 then return 0 end
local here=G.here()
local bE=G.drawn_here()and G.models()or nil
local aI=0
for index=#list,1,-1 do
local P=list[index]P.age=P.age+1
local cA=P.obj~=nil and P.obj.activeFlags~=0 and P.obj.oBehParams==G.PAINT.mark+P.slot
if P.age>=G.PAINT.life or bE==nil or P.room~=here then
if cA then OF.util.optional("obj_mark_for_deletion",nil,P.obj)end
P.obj=nil
if P.age>=G.PAINT.life then table.remove(list,index)end
elseif not cA then
local spawn=OF.util.asks(OF.slots,"spawn_non_sync")and OF.slots.spawn_non_sync or spawn_non_sync_object
local scale=G.PAINT.size/(2*G.MODEL_RADIUS*0.62)P.obj=spawn~=nil and spawn(id_bhvStaticObject,bE[1],P.x,P.y,P.z,function(a9)a9.oFaceAnglePitch,a9.oFaceAngleYaw,a9.oFaceAngleRoll=P.p,P.yw,0
a9.oMoveAnglePitch,a9.oMoveAngleYaw=P.p,P.yw
a9.oBehParams=G.PAINT.mark+P.slot
a9.hookRender=1
OF.util.optional("obj_scale",nil,a9,scale)end)or nil
if P.obj~=nil then aI=aI+1 end
else
aI=aI+1
end
end
return aI
end
function G.paint_render(o)
local cn=(o.oBehParams or 0)-G.PAINT.mark
if cn<0 or cn>=G.PAINT.most then return false end
local cB=nil
for _,one in ipairs(G.splats)do
if one.slot==cn then cB=one;break end
end
if cB==nil then return false end
local et=G.paint_list(cB,G.paint_alpha(cB))if et==nil then return false end
local bF=aG.paint
if bF==nil then
bF=a6(o)aG.paint=bF
end
if bF==nil then return false end
bF.displayList=et
return true
end
function G.paint_forget()G.splats={}aG.paint=nil
end
hook_event(HOOK_ON_LEVEL_INIT,function()G.paint_forget()end)hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if type(data)~="table"then return end
if data.ofp==G.ASK then
if not OF.util.is_host()then return end
local cC,bL=OF.util.asked_by(data)if cC==nil then return end
local ok,why=G.host_take(cC,data)if not ok and why~=nil then OF.util.tell_asker(bL,why)end
return
end
if data.ofp==G.ADD then
if not OF.util.from_host(data)then return end
local dL=a4(data)if dL~=nil then G.apply_add(dL,tonumber(data.q)==1)end
return
end
if data.ofp==G.DROP then
if not OF.util.from_host(data)then return end
G.apply_drop(data.i)return
end
if data.ofp==G.CLEAR then
if not OF.util.from_host(data)then return end
G.apply_clear(tonumber(data.o))end
end)if OF.net~=nil and type(OF.net.on_joiner)=="function"then
OF.net.on_joiner("sprays",function(_,b2)G.send_list(b2)end)end
function G.on_leave(m)if m==nil or not OF.util.is_host()then return 0 end
local eu=gNetworkPlayers[m.playerIndex]
local gi=eu~=nil and tonumber(eu.globalIndex)or nil
if gi==nil then return 0 end
local before=G.count(gi)if before>0 then G.host_clear(gi)end
return before
end
hook_event(HOOK_ON_PLAYER_DISCONNECTED,G.on_leave)G.keyArmed=true
function G.read_button(m)if m==nil or m.playerIndex~=0 then return false end
local w=G.wheel
if OF.util.menu_has_screen()then
G.keyArmed=false
G.close_wheel()return false
end
local entry=G.BUTTONS[G.my_button_index()]
local pad=m.controller
local co=entry~=nil and pad~=nil and OF.util.has_flag(pad.buttonDown or 0,entry.button)if not G.keyArmed then
if not co then G.keyArmed=true end
return false
end
local _,_,du=G.may_spray()if du or G.button_taken()~=nil or entry==nil or pad==nil then
G.close_wheel()return false
end
if G.ground_mode()then return G.read_ground_button(m,pad,entry,co)end
if not w.tracking then
if not OF.util.has_flag(pad.buttonPressed or 0,entry.button)then return false end
if OF.util.has_flag(pad.buttonDown or 0,Z_TRIG or 0x2000)then return false end
w.tracking,w.held,w.choice=true,0,nil
return false
end
if co then
w.held=w.held+1
if w.held>=G.HOLD_FRAMES then
if not w.open and OF.sounds~=nil then OF.sounds.ui("wheel_open",OF.sounds.OPEN)end
w.open=true
end
if w.open then
local bb=G.sector(pad.stickX,pad.stickY)if bb~=nil and bb~=w.choice and OF.sounds~=nil then
OF.sounds.ui("wheel_tick",OF.sounds.MOVE)end
if bb~=nil then w.choice=bb end
if OF.util.asks(OF.input,"claim")then
local c4=not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x00000800)and not OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0x00002000)
OF.input.claim(m,{entry.button},c4 and"dead"or true)end
end
return false
end
local cK,choice=w.open,w.choice
w.tracking,w.held,w.open=false,0,false
local bQ=nil
if cK and choice~=nil then bQ=G.wheel_pattern(choice)end
local ok,why=G.press(m,bQ)if not ok and why~=nil and OF.util.asks(OF.notify,"show")then
OF.notify.show(why,"warn",3)end
return ok
end
G.DPAD_DIR={["<"]="left",[">"]="right",["^"]="up",["v"]="down"}G.SLOT_PAD=16
G.SLOT_DOT=12
G.SLOT_GAP=10
G.HUB_GLYPH=22
G.SLOT_SPACE=14
G.HINT_AIMED="Let go to spray it"G.HINT_AGAIN="Let go to spray again"G.runsKept={}
function G.tag_runs(n)
local version=G.tagVersion or 0
local kept=G.runsKept[n]if kept~=nil and kept.version==version then return kept.runs end
local ev=G.tag_px(n)
local dU,runs=G.GRID,{}for y=0,dU-1 do
local x=0
while x<dU do
local v=tonumber(string.sub(ev,y*dU+x+1,y*dU+x+1),16)or 0
local bG=1
while x+bG<dU and(tonumber(string.sub(ev,y*dU+x+bG+1,y*dU+x+bG+1),16)or 0)==v do
bG=bG+1
end
if v~=0 then runs[#runs+1]={x,y,bG,v}end
x=x+bG
end
end
G.runsKept[n]={version=version,runs=runs}return runs
end
local ag={0,0,0}
local aZ={}
local function a_(n)
local fn=aZ[n]if fn~=nil then return fn end
fn=function(C,x,y,size,a)
local runs=G.tag_runs(n)
local b3=size/G.GRID
local r,g,b=G.my_colour()for i=1,#runs do
local run=runs[i]
local c5=G.PALETTE[run[4]]
local c=c5
if c5=="own"or c5==nil then
ag[1],ag[2],ag[3]=r,g,b
c=ag
end
C.rect(x+run[1]*b3,y+run[2]*b3,run[3]*b3+0.5,b3+0.5,c,a)end
end
aZ[n]=fn
return fn
end
G.preview_of=a_
function G.draw_wheel_cut(w,c6)
local H=OF.edgehud
local WS=H.wheel_reset(G.WHEEL_SLOTS)for aS=1,G.WHEEL_SLOTS do
local n=G.wheel_pattern(aS)
local word=OF.lang.t(G.PATTERNS[n].name)WS.names[aS]=word
WS.glyphs[aS]=H.num(aS)if WS.previews~=nil then WS.previews[aS]=a_(n)end
WS.lit[aS]=(w.lit[aS]or 0)/4
end
local cD=w.choice~=nil
WS.kicker=(OF.lang.t("Spray"))WS.title=(OF.lang.t(G.PATTERNS[cD and G.wheel_pattern(w.choice)or G.tap_pattern()].name))WS.sub=OF.lang.t(cD and G.HINT_AIMED or G.HINT_AGAIN)WS.sel,WS.fade,WS.open,WS.wash=w.choice,c6,c6,w.open==true
WS.numbers=false
return H.wheel(WS)end
function G.draw_wheel()if G.painter.open then
return G.draw_painter()end
if G.gwheel.open then return G.draw_ground_wheel()end
G.draw_ground_cursor()
local w=G.wheel
if w.phase<=0 or OF.hud==nil then return false end
if OF.util.menu_has_screen()then return false end
local ew=OF.hud
local e_,e0=ew.screen()
local short=math.min(e_,e0)
local dV=w.phase/G.WHEEL_OPEN_FRAMES
return G.draw_wheel_cut(w,dV)end
function G.update()if(O()%30)==0 then G.host_expire()end
G.frame()G.paint_frame()end
function G.note()
local n=G.count()if n==0 then return nil end
return OF.lang.fill("@ up",tostring(n))end
local function cd()if not OF.perms.can("spray_clear")then return false,"Your rank cannot do that.","spray_clear"end
if OF.util.is_host()then return G.host_clear(nil)end
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.CLEAR_ACTION,0,nil,nil)end
return false,"No host to ask yet - try again in a second."end
G.clear_all=cd
local function ba()if OF.util.is_host()then
return G.host_clear(network_global_index_from_local(0))end
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.WIPE_ACTION,0,nil,nil)end
return false,"No host to ask yet - try again in a second."end
G.wipe_mine=ba
function G.button_name()
local entry=G.BUTTONS[G.my_button_index()]return entry~=nil and entry.name or G.BUTTONS[1].name
end
function G.build_page(panel)
local rows={}
local aa=OF.modifiers
if panel.page_reset_row~=nil then
table.insert(rows,panel.page_reset_row("spray",G.reset_page,
OF.lang.t("the switch, your size, button, brush, colour and wheel and the lobby's limits back to ".."how they ship - your drawn tags stay, everybody else keeps their own")))end
table.insert(rows,panel.label_row(OF.lang.fill("Press @ to spray your mark where you aim.",G.button_name())))
local entry=aa~=nil and aa.BY_KEY[G.KEY]or nil
if entry~=nil then table.insert(rows,aa.two_box_row(panel,entry))end
if aa~=nil and aa.round_holds()then
table.insert(rows,panel.label_row(
OF.lang.t("A round has these - sprays come back after it.")))end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Your mark")),
OF.lang.t("three tags of your own, drawn here and kept on this machine; colour 1 is your cap's")))
local mine=G.my_pattern()
local U=panel.row(OF.lang.t("Your pattern"),255,255,255,function()G.set_pattern(mine%#G.PATTERNS+1)end)U=panel.with_right(U,OF.lang.t(G.PATTERNS[mine].name))U=panel.with_slider(U,mine-1,#G.PATTERNS-1,function(wanted)G.set_pattern(wanted+1)end)table.insert(rows,panel.with_help(U,OF.lang.t("a tap sprays this - hold the key for your wheel")))
local bd={}for n=1,#G.PATTERNS do
table.insert(bd,panel.with_help(panel.row(OF.lang.fill("+ Draw @",OF.lang.t(G.PATTERNS[n].name)),120,255,120,function()G.open_painter(n)end),
OF.lang.t("your own picture, kept on this machine - A paints, Y keeps it")))end
if#bd>1 and type(panel.pop_row)=="function"then
table.insert(rows,panel.with_help(panel.pop_row(OF.lang.t("Draw a tag..."),bd),
OF.lang.t("paint one of your three tags - kept on this machine")))else
for _,r in ipairs(bd)do table.insert(rows,r)end
end
local size=G.my_size()
local aq=panel.row(OF.lang.t("Spray size"),255,255,255,function()G.set_size(size%#G.SIZES+1)end)aq=panel.with_right(aq,OF.lang.t(G.SIZES[size].name))aq=panel.with_slider(aq,size-1,#G.SIZES-1,function(wanted)G.set_size(wanted+1)end)table.insert(rows,panel.with_help(aq,OF.lang.t("how big your marks are sprayed - big is a mural")))table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Your spray wheel")),
OF.lang.t("hold the key, point with the stick, let go to spray")))
local button=G.my_button_index()
local aJ=panel.row(OF.lang.t("Your button"),255,255,255,function()G.set_button(button%#G.BUTTONS+1)end)aJ=panel.with_right(aJ,G.BUTTONS[button].name)table.insert(rows,panel.with_help(aJ,OF.lang.t("which button sprays")))
local taken=G.button_taken()if taken~=nil then
table.insert(rows,panel.label_row(OF.lang.fill("@ is taken while @ is on.",G.button_name(),OF.lang.t(taken))))end
table.insert(rows,panel.with_help(panel.row(OF.lang.t("Wipe my own sprays"),255,255,255,function()OF.util.report(ba())end),
OF.lang.t("every mark of yours, gone from every screen")))table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("The ground")),
OF.lang.t("paint the level's floor and walls where you aim - colour only, in free play")))
local mode=G.my_mode()
local av=panel.row(OF.lang.t("The key sprays"),255,255,255,function()G.set_mode(mode%#G.MODES+1)end)av=panel.with_right(av,OF.lang.t(G.MODES[mode].name))av=panel.with_slider(av,mode-1,#G.MODES-1,function(wanted)G.set_mode(wanted+1)end)table.insert(rows,panel.with_help(av,
OF.lang.t("what your spray button puts down - hold it to paint a stroke on the ground")))
local bH=G.ground_index()
local e1,e2,e3=G.ground_colour()
local ab=panel.row(OF.lang.t("Ground colour"),e1,e2,e3,function()G.set_ground_index(bH%#G.GROUND_COLOURS+1)end)ab=panel.with_right(ab,OF.lang.t(G.GROUND_COLOURS[bH].name))ab=panel.with_slider(ab,bH-1,#G.GROUND_COLOURS-1,function(wanted)G.set_ground_index(wanted+1)end)table.insert(rows,panel.with_help(ab,OF.lang.t("the colour a dab leaves - paint, and nothing but paint")))table.insert(rows,panel.with_help(panel.row(OF.lang.t("+ Pick your own colour"),120,255,120,function()G.open_ground_wheel()end),
OF.lang.t("a colour wheel - what you keep becomes Your own on the row above")))
local b4=G.ground_size()
local ak=panel.row(OF.lang.t("Brush size"),255,255,255,function()G.set_ground_size(b4%#G.GROUND_SIZES+1)end)ak=panel.with_right(ak,OF.lang.t(G.GROUND_SIZES[b4].name))ak=panel.with_slider(ak,b4-1,#G.GROUND_SIZES-1,function(wanted)G.set_ground_size(wanted+1)end)table.insert(rows,panel.with_help(ak,OF.lang.t("how wide one dab of ground paint is")))if not OF.perms.can(G.GROUND_RANK)then
table.insert(rows,panel.label_row(OF.lang.t("Painting the ground asks the Forge's rank.")))end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("For the lobby")),
OF.lang.t("how many marks each player may have up, and for how long")))table.insert(rows,panel.with_help(panel.with_right(panel.gated_confirm_row(G.CLEAR_RANK,G.CLEAR_ACTION,
OF.lang.t("Clear every spray"),255,140,90,
function()OF.util.report(G.clear_all())end),tostring(G.count())),
OF.lang.t("every mark in the lobby, on every screen - players spray with their own key")))for _,row in ipairs(G.OPTS)do
local key=row.key
local step=G.opt(key)
local built=panel.gated_row(ai(),OF.lang.t(row.name),255,255,255,
function()
OF.util.report(G.set_opt(key,step%#row.steps+1))end)built=panel.with_right(built,OF.lang.t(row.steps[step]))if panel.may(ai())then
built=panel.with_slider(built,step-1,#row.steps-1,function(wanted)
OF.util.report(G.set_opt(key,wanted+1))end)else
built=panel.with_slider(built,step-1,#row.steps-1,nil)end
table.insert(rows,panel.with_help(built,OF.lang.t(row.help)))end
table.insert(rows,panel.back_row())return rows
end
hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.asks(OF.net,"register_action")then
OF.net.register_action(G.OPTS_ACTION,ai(),
function(ce,x,_,z)if not OF.util.is_host()then return false,"Only the host."end
return G.set_opt(tostring(z),tonumber(x),ce)end)
OF.net.register_action(G.CLEAR_ACTION,"spray_clear",function()return G.host_clear(nil)end)
OF.net.register_action(G.WIPE_ACTION,"spray",function(cf)
local eA=gNetworkPlayers[cf or 0]if eA==nil then return false,"They have left."end
return G.host_clear(eA.globalIndex)end)end
local panel=OF.panel
if panel~=nil and type(panel.PAGES)=="table"and panel.PAGES.spray==nil then
panel.PAGES.spray={title="Spray paint",tab="room",up="room",build=function()return G.build_page(panel)end,}end
end)hook_event(HOOK_UPDATE,G.update)hook_event(HOOK_ON_OBJECT_RENDER,G.on_render,{route="other"})hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or(m.playerIndex or 0)~=0 then return end
if G.painter.open then
G.painter_input(m)return
end
if G.gwheel.open then G.ground_wheel_input(m)return end
G.read_button(m)G.step_wheel_ramps()end,{seat=OF.LOCAL_MARIO,pad=true})G.painter={open=false,slot=1,px=nil,x=8,y=8,colour=1,undo={},redo={},stickWas=false,mouseWas=0,latchY=false,tool="brush",size=1,colour2=3,stroking=false,mirror=false}G.UNDO_MOST=24
G.TOOLS={"brush","rubber","fill"}G.TOOL_WORDS={brush="Brush",rubber="Rubber",fill="Fill"}G.BRUSHES={{d=1},{d=2},{d=3},{d=3,round=true}}
function G.open_painter(dW)
local cL=G.painter
cL.open,cL.slot=true,math.max(1,math.min(#G.PATTERNS,math.floor(tonumber(dW)or 1)))cL.px={}
local eB=G.tag_px(cL.slot)for i=1,#eB do cL.px[i]=tonumber(string.sub(eB,i,i),16)or 0 end
cL.x,cL.y,cL.undo,cL.latchY,cL.stickWas=G.GRID//2,G.GRID//2,{},true,false
cL.redo={}cL.stroking,cL.mouseAt=false,nil
if OF.panel~=nil and OF.panel.open and type(OF.panel.close)=="function"then OF.panel.close()end
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("spray",true)end
return true
end
function G.painter_text()
local fk=G.painter
local out={}for i=1,G.GRID*G.GRID do out[i]=string.format("%x",fk.px[i]or 0)end
return table.concat(out)end
function G.close_painter(keep)
local eK=G.painter
if not eK.open then return false end
if keep~=false then G.set_tag_px(eK.slot,G.painter_text())end
eK.open=false
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("spray",false)end
if OF.util.asks(OF.notify,"show")and keep~=false then
OF.notify.show(OF.lang.fill("@ kept - your next spray of it carries it.",OF.lang.t(G.PATTERNS[eK.slot].name)),"good",3)end
return true
end
local function ah(x,y)return y*G.GRID+x+1 end
local function aT()
local eC=G.painter
local copy={}for i,v in ipairs(eC.px)do copy[i]=v end
eC.redo=eC.redo or{}
OF.canvas.snap_push(eC.undo,eC.redo,copy,G.UNDO_MOST)end
function G.mirror_x(x)return G.GRID-1-x end
function G.paint_cell(c)
local eM=G.painter
local i=ah(eM.x,eM.y)if eM.px[i]==c then return false end
aT()eM.px[i]=c
return true
end
local function flood(e4,e5,from,c)
local fg=G.painter
local fh=G.GRID
local X,n={{e4,e5}},0
while#X>0 do
local x,y=table.unpack(table.remove(X))if x>=0 and y>=0 and x<fh and y<fh and fg.px[ah(x,y)]==from then
fg.px[ah(x,y)]=c
n=n+1
X[#X+1]={x+1,y};X[#X+1]={x-1,y}X[#X+1]={x,y+1};X[#X+1]={x,y-1}end
end
return n
end
function G.fill_at(c)
local dX=G.painter
local eD=G.mirror_x(dX.x)
local n,kept=0,false
for k=1,(dX.mirror and eD~=dX.x)and 2 or 1 do
local x=k==1 and dX.x or eD
local from=dX.px[ah(x,dX.y)]if from~=c then
if not kept then aT()kept=true end
n=n+flood(x,dX.y,from,c)end
end
return n
end
function G.footprint(e6,e7,each)
local b=G.BRUSHES[G.painter.size]or G.BRUSHES[1]
local d,fi=b.d,G.GRID
local x0,y0=e6-(d-1)//2,e7-(d-1)//2
local dM,eE=d/2,0.8*(d/2)^2
for y=y0,y0+d-1 do
for x=x0,x0+d-1 do
local inside=not b.round or d<=2 or((x-x0+0.5-dM)^2+(y-y0+0.5-dM)^2<=eE)if inside and x>=0 and y>=0 and x<fi and y<fi then each(x,y)end
end
end
end
function G.dab()
local c7=G.painter
local c=c7.tool=="rubber"and 0 or c7.colour
local changed=false
local function put(x,y)
local i=ah(x,y)if c7.px[i]~=c then
if not changed and not c7.stroking then aT()end
changed=true
c7.px[i]=c
end
end
G.footprint(c7.x,c7.y,put)if c7.mirror then
G.footprint(c7.x,c7.y,function(x,y)put(G.mirror_x(x),y)end)end
if changed then c7.stroking=true end
return changed
end
function G.step_tool(by)
local e8=G.painter
local n=#G.TOOLS
local at=1
for i,t in ipairs(G.TOOLS)do if t==e8.tool then at=i end end
e8.tool=G.TOOLS[(at-1+by)%n+1]return e8.tool
end
function G.step_size(by)
local e9=G.painter
e9.size=math.max(1,math.min(#G.BRUSHES,(e9.size or 1)+by))return e9.size
end
function G.swap_colours()
local eF=G.painter
eF.colour,eF.colour2=eF.colour2 or 3,eF.colour
return eF.colour
end
function G.take_colour()
local eN=G.painter
return OF.canvas.pick(eN,eN.px,eN.x,eN.y,G.GRID,G.GRID,#G.PALETTE)end
function G.tray(id)
local eG=G.painter
if id==nil then return false end
if id=="brush"or id=="rubber"or id=="fill"then eG.tool=id
elseif id=="undo"then G.undo()elseif id=="redo"then G.redo()elseif id=="mirror"then eG.mirror=not eG.mirror
elseif id=="done"then G.close_painter(true)elseif id=="swap"then G.swap_colours()elseif type(id)=="string"and string.sub(id,1,4)=="size"then
eG.size=math.max(1,math.min(#G.BRUSHES,tonumber(string.sub(id,5))or 1))elseif type(id)=="string"and string.sub(id,1,6)=="colour"then
local k=tonumber(string.sub(id,7))if k~=nil and G.PALETTE[k]~=nil then eG.colour=k end
else
return false
end
return true
end
function G.undo()
local dY=G.painter
dY.redo=dY.redo or{}
local c8=OF.canvas.snap_step(dY.undo,dY.redo,dY.px)if c8==nil then return false end
dY.px=c8
dY.stroking=false
return true
end
function G.redo()
local dZ=G.painter
dZ.redo=dZ.redo or{}
local c9=OF.canvas.snap_step(dZ.redo,dZ.undo,dZ.px)if c9==nil then return false end
dZ.px=c9
dZ.stroking=false
return true
end
function G.step_colour(by)
local fa=G.painter
fa.colour=(fa.colour-1+by)%#G.PALETTE+1
return fa.colour
end
function G.painter_box(fc,fd)return OF.edgegrid.painter_box(fc,fd)end
function G.painter_input(m)
local ax=G.painter
local c=m.controller
if c==nil then return end
local cM,da=c.buttonPressed or 0,c.buttonDown or 0
local sx,sy=c.stickX or 0,c.stickY or 0
local function N(b)return OF.util.has_flag(cM,b)end
if ax.latchY and not OF.util.has_flag(da,Y_BUTTON)then ax.latchY=false end
local db=math.abs(sx)>50 or math.abs(sy)>50
if db and not ax.stickWas then
if math.abs(sx)>=math.abs(sy)then ax.x=ax.x+(sx>0 and 1 or-1)else ax.y=ax.y+(sy>0 and-1 or 1)end
end
ax.stickWas=db
if N(U_JPAD or 0x0800)then ax.y=ax.y-1 end
if N(D_JPAD or 0x0400)then ax.y=ax.y+1 end
local bI=OF.util.asks(OF.input,"arrows_are_keys")and OF.input.arrows_are_keys(m)if bI then
if N(U_CBUTTONS or 0x0008)then ax.y=ax.y-1 end
if N(D_CBUTTONS or 0x0004)then ax.y=ax.y+1 end
else
if N(U_CBUTTONS or 0x0008)then G.step_size(1)end
if N(D_CBUTTONS or 0x0004)then G.step_size(-1)end
if N(L_CBUTTONS or 0x0002)then G.swap_colours()end
if N(R_CBUTTONS or 0x0001)then ax.mirror=not ax.mirror end
end
local a0=math.floor(tonumber(OF.util.optional("djui_hud_get_mouse_buttons_down",0))or 0)
local aK=0
for _,b in ipairs({L_MOUSE_BUTTON or 1,R_MOUSE_BUTTON or 4})do
if OF.util.has_flag(a0,b)and not OF.util.has_flag(ax.mouseWas,b)then aK=aK+b end
end
ax.mouseWas=a0
local mx=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))
local my=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))
local a2=false
local moved=mx~=nil and my~=nil and ax.mouseAt~=nil
and(math.abs(mx-ax.mouseAt[1])>0.5 or math.abs(my-ax.mouseAt[2])>0.5)if mx~=nil and my~=nil then ax.mouseAt=ax.mouseAt or{};ax.mouseAt[1],ax.mouseAt[2]=mx,my end
if mx~=nil and my~=nil and OF.hud~=nil and(a0~=0 or moved)then
local sw,sh=OF.hud.screen()
local fe,by,dc=G.painter_box(sw,sh)
local d_,d0=math.floor((mx-fe)/dc),math.floor((my-by)/dc)if d_>=0 and d0>=0 and d_<G.GRID and d0<G.GRID then
ax.x,ax.y=d_,d0
a2=a0~=0
elseif OF.util.has_flag(aK,L_MOUSE_BUTTON or 1)and OF.edgegrid~=nil then
local id=type(OF.edgegrid.painter_tray_at)=="function"and OF.edgegrid.painter_tray_at(mx,my,sw,sh,#G.PALETTE)or nil
if id~=nil then
G.tray(id)if not ax.open then return end
elseif type(OF.edgegrid.painter_swatch_at)=="function"then
local pick=OF.edgegrid.painter_swatch_at(mx,my,sw,sh,#G.PALETTE)if pick~=nil then ax.colour=pick end
end
end
end
ax.x=math.max(0,math.min(G.GRID-1,ax.x))ax.y=math.max(0,math.min(G.GRID-1,ax.y))
local cg=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
if N(L_JPAD or 0x0200)or cg<0 or(bI and N(L_CBUTTONS or 0x0002))then G.step_colour(-1)end
if N(R_JPAD or 0x0100)or cg>0 or(bI and N(R_CBUTTONS or 0x0001))then G.step_colour(1)end
if N(L_TRIG)then G.redo()end
if N(R_TRIG)then G.step_tool(1)end
local cE=OF.util.has_flag(da,A_BUTTON)or(a2 and OF.util.has_flag(a0,L_MOUSE_BUTTON or 1))if ax.tool=="fill"then
if N(A_BUTTON)or(a2 and OF.util.has_flag(aK,L_MOUSE_BUTTON or 1))then G.fill_at(ax.colour)end
elseif cE then
G.dab()end
if not cE then ax.stroking=false end
if N(X_BUTTON)or OF.util.has_flag(aK,R_MOUSE_BUTTON or 4)then G.take_colour()end
if N(Z_TRIG)then G.undo()end
local cN=(N(Y_BUTTON)and not ax.latchY)or N(B_BUTTON)if OF.util.asks(OF.input,"lock_movement")then OF.input.lock_movement(m)end
if OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
if OF.util.asks(OF.input,"take")then
for _,b in ipairs({A_BUTTON,B_BUTTON,X_BUTTON,Y_BUTTON,Z_TRIG,L_TRIG,R_TRIG,U_JPAD or 0x0800,D_JPAD or 0x0400,L_JPAD or 0x0200,R_JPAD or 0x0100,U_CBUTTONS or 0x0008,D_CBUTTONS or 0x0004,L_CBUTTONS or 0x0002,R_CBUTTONS or 0x0001})do
OF.input.take(m,b)end
end
if cN then G.close_painter(true)end
end
function G.draw_painter()
local eH=OF.hud
local fj=G.painter
if eH==nil or not fj.open then return false end
return OF.edgegrid.paint_board(G,fj,ah)end
function G.ready()return true
end
