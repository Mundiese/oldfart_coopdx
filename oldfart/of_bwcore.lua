OF=OF or{}
OF.bwcore=OF.bwcore or{}
local BW=OF.bwcore
BW.GEO={
baseR=12000,baseIsle=2400,centreR=3400,plateau=1800,plateauY=600,
sideAt=7600,sideIsle=1800,sideY=-200,shrineZ=1000,shrineY=160,
skyX=1000,skyY=600,
}
local ab=BW.GEO
BW.BASE_OF={blue=0,green=1,red=2,yellow=3}
BW.SIDE_AT={[0]="blue",[1]="green",[2]="red",[3]="yellow"}
function BW.turn(x,z,k)
for _=1,(k or 0)%4 do x,z=z,-x end
return x,z
end
BW.SPOTS={{-450,900},{-150,900},{150,900},{450,900},
{-450,600},{-150,600},{150,600},{450,600}}
function BW.spawn(k,ak)
local s=BW.SPOTS[((ak or 0)%#BW.SPOTS)+1]
local x,z=BW.turn(s[1],ab.baseR-s[2],k)
return{x=x,y=20,z=z,yaw=math.floor(((180+90*k)%360)*65536/360)}
end
function BW.beacon_at(k)
local x,z=BW.turn(0,ab.baseR+ab.shrineZ,k)
return{x=x,y=ab.shrineY,z=z}
end
function BW.base_at(k)
local x,z=BW.turn(0,ab.baseR,k)
return{x=x,y=0,z=z}
end
BW.PLACES={}
for k=0,3 do
local x,z=BW.turn(ab.sideAt,ab.sideAt,k)
BW.PLACES[#BW.PLACES+1]={x=x,y=ab.sideY+40,z=z,centre=false}
end
BW.PLACES[#BW.PLACES+1]={x=-500,y=ab.plateauY+40,z=0,centre=true}
BW.PLACES[#BW.PLACES+1]={x=500,y=ab.plateauY+40,z=0,centre=true}
BW.WATCH={x=0,y=ab.plateauY+20,z=0}
BW.KINDS={
{key="heart",letter="h",name="Heart",text="Full health"},
{key="anchor",letter="a",name="Anchor",text="Hits barely move you",secs=25},
{key="fury",letter="f",name="Fury",text="Your hits throw much further",secs=20},
{key="ward",letter="w",name="Ward",text="Your beacon takes a shield"},
}
BW.KIND={}
for i,kind in ipairs(BW.KINDS)do
kind.index=i
BW.KIND[kind.key]=kind
BW.KIND[kind.letter]=kind
end
BW.POOL_SIDE={{"heart",50},{"anchor",30},{"fury",20}}
BW.POOL_CENTRE={{"fury",45},{"ward",35},{"anchor",20}}
BW.SIDE_FIRST,BW.SIDE_EVERY=20,30
BW.CENTRE_FIRST,BW.CENTRE_EVERY=45,45
BW.FURY_THROW,BW.ANCHOR_THROW=1.6,0.5
BW.BEACON_HP,BW.WARD,BW.SHIELD_MOST=30,10,20
BW.WAKE=30
BW.HIT_GAP=0.3
BW.CREDIT=10
BW.SD_CHOICES={12,8,16}
BW.SD_TAIL=240
local function ao(al)
al.seed=(al.seed*1103515245+12345)%2147483648
return al.seed
end
function BW.new(sides,P)
P=P or{}
local ah={now=0,sides={},beacon={},spot={},buff={},stat={},lastHit={},
sd=false,sdAt=tonumber(P.sd)or BW.SD_CHOICES[1]*60,
seed=math.floor(tonumber(P.seed)or 1)%2147483648}
for _,key in ipairs(sides or{})do
local k=BW.BASE_OF[key]
if k~=nil then
ah.sides[k]=key
ah.beacon[k]={hp=BW.BEACON_HP,shield=0,by=nil}
end
end
for i,place in ipairs(BW.PLACES)do
ah.spot[i]={kind=nil,at=place.centre and BW.CENTRE_FIRST or BW.SIDE_FIRST}
end
return ah
end
local function am(av,ad)
local R=ao(av)%100
for _,row in ipairs(ad)do
if R<row[2]then return row[1]end
R=R-row[2]
end
return ad[1][1]
end
function BW.tick(T,now)
T.now=now
local changed={}
for i,s in ipairs(T.spot)do
if s.kind==nil and now>=s.at then
s.kind=am(T,BW.PLACES[i].centre and BW.POOL_CENTRE or BW.POOL_SIDE)
changed.items=true
end
end
if not T.sd and now>=T.sdAt then
T.sd=true
for _,b in pairs(T.beacon)do
if b.hp>0 then b.hp,b.shield,b.by=0,0,"crumbled"end
end
changed.sd,changed.beacons=true,true
end
return changed
end
function BW.beacon_up(aw,key)
local k=BW.BASE_OF[key or""]
local b=k~=nil and aw.beacon[k]or nil
return b~=nil and b.hp>0
end
local function G(ap,g)
local s=ap.stat[g]
if s==nil then
s={f=0,b=0,k=0,p=0}
ap.stat[g]=s
end
return s
end
BW.stat_of=G
function BW.take(U,g,side,i,now)
local s=U.spot[tonumber(i)or-1]
if s==nil then return nil,"no such place"end
if s.kind==nil then return nil,"nothing there"end
if BW.BASE_OF[side or""]==nil or U.sides[BW.BASE_OF[side]]~=side then return nil,"no side"end
local kind=BW.KIND[s.kind]
if kind.key=="ward"then
local b=U.beacon[BW.BASE_OF[side]]
if b==nil or b.hp<=0 then return nil,"your beacon is gone"end
if b.shield>=BW.SHIELD_MOST then return nil,"your beacon is shielded to the full"end
b.shield=math.min(BW.SHIELD_MOST,b.shield+BW.WARD)
elseif kind.secs~=nil then
local X=U.buff[g]or{}
U.buff[g]=X
X[kind.key]=math.max(X[kind.key]or 0,now)+kind.secs
end
s.kind=nil
s.at=now+(BW.PLACES[i].centre and BW.CENTRE_EVERY or BW.SIDE_EVERY)
G(U,g).p=G(U,g).p+1
return kind.key
end
function BW.hit(st,g,side,k,now)
k=tonumber(k)
local b=k~=nil and st.beacon[k]or nil
if b==nil then return nil,"no beacon there"end
if b.hp<=0 then return nil,"already broken"end
if st.sides[k]==side then return nil,"your own beacon"end
if BW.BASE_OF[side or""]==nil or st.sides[BW.BASE_OF[side]]~=side then return nil,"no side"end
if now<BW.WAKE then return nil,"the beacons are sealed"end
local ae=st.lastHit[g]
if ae~=nil and now-ae<BW.HIT_GAP then return nil,"too fast"end
st.lastHit[g]=now
if b.shield>0 then
b.shield=b.shield-1
return"shield"
end
b.hp=b.hp-1
if b.hp>0 then return"hit"end
b.by=g
G(st,g).b=G(st,g).b+1
return"broken"
end
function BW.died(aq,g,N,ai)
if N~=nil and N~=g and N>=0 and N<16 then
local s=G(aq,N)
s.k=s.k+1
if ai then s.f=s.f+1 end
end
G(aq,g)
end
function BW.buffed(aa,g,key,now)
local b=aa~=nil and aa[g]or nil
return b~=nil and(b[key]or 0)>now
end
local aj="0123456789abcdefghijklmnopqrstuvwxyz"
local function O(n,width)
n=math.min(36^width-1,math.max(0,math.floor(n or 0)))
local out=""
for _=1,width do
local d=n%36
out=string.sub(aj,d+1,d+1)..out
n=(n-d)/36
end
return out
end
local function J(text)
local n=0
for c in string.gmatch(text or"",".")do
local d=string.find(aj,c,1,true)
if d==nil then return nil end
n=n*36+d-1
end
return n
end
BW.b36,BW.unb36=O,J
function BW.pack_beacons(ax)
local parts={}
for k=0,3 do
local b=ax.beacon[k]
if b==nil then
parts[#parts+1]="----"
else
local by="0"
if b.by=="crumbled"then by="z"elseif type(b.by)=="number"then by=O(b.by+1,1)end
parts[#parts+1]=O(b.hp,2)..O(b.shield,1)..by
end
end
return table.concat(parts)
end
function BW.read_beacons(text)
local out={}
if type(text)~="string"or#text~=16 then return out end
for k=0,3 do
local piece=string.sub(text,k*4+1,k*4+4)
if piece~="----"then
local hp,sh=J(string.sub(piece,1,2)),J(string.sub(piece,3,3))
local ag=string.sub(piece,4,4)
local by=nil
if ag=="z"then by="crumbled"elseif ag~="0"then by=(J(ag)or 1)-1 end
if hp~=nil and sh~=nil then out[k]={hp=hp,shield=sh,by=by}end
end
end
return out
end
function BW.pack_items(ay)
local parts={}
for i=1,#BW.PLACES do
local s=ay.spot[i]
parts[#parts+1]=(s~=nil and s.kind~=nil)and BW.KIND[s.kind].letter or"."
end
return table.concat(parts)
end
function BW.read_items(text)
local out={}
for i=1,#BW.PLACES do
local c=type(text)=="string"and string.sub(text,i,i)or""
local kind=BW.KIND[c]
if kind~=nil and kind.letter==c then out[i]=kind.key end
end
return out
end
function BW.pack_buffs(az)
local parts={}
for g=0,15 do
local b=az.buff[g]or{}
parts[#parts+1]=O(math.ceil(b.anchor or 0),3)..O(math.ceil(b.fury or 0),3)
end
return table.concat(parts)
end
function BW.read_buffs(text)
local out={}
if type(text)~="string"or#text~=96 then return out end
for g=0,15 do
local a=J(string.sub(text,g*6+1,g*6+3))or 0
local f=J(string.sub(text,g*6+4,g*6+6))or 0
if a>0 or f>0 then out[g]={anchor=a,fury=f}end
end
return out
end
function BW.pack_stats(aA)
local parts={}
for g=0,15 do
local s=aA.stat[g]or{}
parts[#parts+1]=O(s.f or 0,2)..O(s.b or 0,2)..O(s.k or 0,2)..O(s.p or 0,2)
end
return table.concat(parts)
end
function BW.read_stats(text)
local out={}
if type(text)~="string"or#text~=128 then return out end
for g=0,15 do
local at=g*8
out[g]={f=J(string.sub(text,at+1,at+2))or 0,b=J(string.sub(text,at+3,at+4))or 0,
k=J(string.sub(text,at+5,at+6))or 0,p=J(string.sub(text,at+7,at+8))or 0}
end
return out
end
function BW.ready()return true end
