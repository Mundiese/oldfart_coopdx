OF=OF or{}
OF.hats=OF.hats or{}
local G=OF.hats
local R="ofHat"
G.ROW_KEY=R
G.SLOTS=2
local J=G.SLOTS
local bo=";"
local aq="[^;]+"
local a8="-"
G.NONE=a8
local bp="ofRoomHats"
G.ROOM_KEY=bp
local ae="ofRoomHatFit"
G.ROOM_FIT_KEY=ae
local aU="hat"
local aj=0x4F
G.HEAD_MARK=aj
local ca=62
local b5=1.0
local av=46
G.STACK_LIFT=av
local aA,aB,ak=-32,96,8
local aC,aD,al=-60,60,15
local am,ao,ag=-60,60,15
G.LIFT_STEPS=(aB-aA)//ak
G.TILT_STEPS=(aD-aC)//al
G.PITCH_STEPS=(ao-am)//ag
G.PITCH_WORDS={
[-60]="Right back off the head",
[-45]="Well back",
[-30]="Pushed back",
[-15]="Back a touch",
[0]="Level",
[15]="Forward a touch",
[30]="Down over the brow",
[45]="Well down over the eyes",
[60]="Right down over the eyes",
}
function G.pitch_word(degrees)
degrees=tonumber(degrees)or 0
local word=G.PITCH_WORDS[degrees]
if word==nil then return tostring(degrees)end
return OF.lang.t(word)
end
local cu="hatfit"
local function N(value,low,high,step)
value=tonumber(value)
if value==nil then return 0 end
value=math.floor(value/step+0.5)*step
if value<low then return low end
if value>high then return high end
return value
end
local ab={}
local ad={}
local T={}
local P={}
for cC=1,J do
ab[cC],ad[cC],T[cC]=0,0,0
P[cC]={}
end
local cD={"lift","tilt","pitch"}
G.DIALS=cD
local ah={
lift={aA,aB,ak},
tilt={aC,aD,al},
pitch={am,ao,ag},
}
local cE="="
G.REST=cE
local function aE(text)
if text==cE then return 0,true end
if text~=nil and string.match(text,"^-?%d+$")~=nil then
return tonumber(text),false
end
return nil,false
end
local function cb(raw)
if raw==nil or raw==""then return nil,0,0,0 end
raw=tostring(raw)
local key,dI,dJ,dv=
string.match(raw,"^([^|]+)|([^|]+)|([^|]+)|([^|]+)$")
if key==nil then
key,dI,dJ=string.match(raw,"^([^|]+)|([^|]+)|([^|]+)$")
dv="0"
end
if key==nil then return raw,0,0,0 end
local l,ey=aE(dI)
local t,ez=aE(dJ)
local p,eA=aE(dv)
if l==nil or t==nil or p==nil then return raw,0,0,0 end
return key,N(l,aA,aB,ak),
N(t,aC,aD,al),
N(p,am,ao,ag),ey,ez,eA
end
local function b1(key,cc,cd,bE,rest)
if key==nil or key==""then return""end
cc=cc or 0
cd=cd or 0
bE=bE or 0
rest=rest or{}
local function part(value,dK)
if dK and value==0 then return cE end
return tostring(value)
end
local dC=rest.lift or rest.tilt or rest.pitch
if cc==0 and cd==0 and bE==0 and not dC then return key end
if bE==0 and not rest.pitch then
return key.."|"..part(cc,rest.lift).."|"..part(cd,rest.tilt)
end
return key.."|"..part(cc,rest.lift).."|"..part(cd,rest.tilt)
.."|"..part(bE,rest.pitch)
end
G.read_fit=cb
G.write_fit=b1
local bT,aw={},0
G.rowParses=0
local a_
local function a3(raw,bq)
if raw==nil or raw==""then return nil,0,0,0 end
bq=bq or 1
if bq<1 or bq>J then return nil,0,0,0 end
local text=tostring(raw)
local a9=bT[text]
if a9==nil then
if aw>=64 then bT,aw={},0 end
a9={}
bT[text]=a9
aw=aw+1
end
local got=a9[bq]
if got==nil then
local k,l,t,p,eB,eC,eD=a_(text,bq)
got={k,l,t,p,eB,eC,eD}
a9[bq]=got
end
return got[1],got[2],got[3],got[4],got[5],got[6],got[7]
end
a_=function(raw,d8)
G.rowParses=G.rowParses+1
local at=1
for part in string.gmatch(tostring(raw),aq)do
if at==d8 then return cb(part)end
at=at+1
if at>J then break end
end
return nil,0,0,0
end
local function aa(raw)
local out={}
for d9=1,J do
local key,ea,eb,d3,lr,tr,pr=a3(raw,d9)
if key==nil or key==""then break end
out[#out+1]={key=key,lift=ea,tilt=eb,pitch=d3,
rest=(lr or tr or pr)and{lift=lr,tilt=tr,pitch=pr}or nil}
end
return out
end
local function ap(dD)
local parts={}
for ec=1,J do
local one=dD[ec]
local text=(one~=nil)and b1(one.key,one.lift,one.tilt,
one.pitch,one.rest)or""
if text==""then break end
parts[#parts+1]=text
end
return table.concat(parts,bo)
end
G.read_row=a3
G.write_row=ap
local c6={
{
key="caps",name="Caps you wear",
blurb="every cap the game has, worn in your own colours",
items={
{key="cap",name="Cap",model=E_MODEL_MARIOS_CAP},
{key="wingcap",name="Wing cap",model=E_MODEL_MARIOS_WING_CAP},
{key="metalcap",name="Metal cap",model=E_MODEL_MARIOS_METAL_CAP},
{key="wingmetal",name="Winged metal cap",model=E_MODEL_MARIOS_WINGED_METAL_CAP},
{key="luigicap",name="Luigi's cap",model=E_MODEL_LUIGIS_CAP},
{key="luigiwing",name="Luigi's wing cap",model=E_MODEL_LUIGIS_WING_CAP},
{key="luigimetal",name="Luigi's metal cap",model=E_MODEL_LUIGIS_METAL_CAP},
{key="luigiwingmetal",name="Luigi's winged metal cap",
model=E_MODEL_LUIGIS_WINGED_METAL_CAP},
{key="toadcap",name="Toad's cap",model=E_MODEL_TOADS_CAP,
scale=0.90},
{key="toadwing",name="Toad's wing cap",model=E_MODEL_TOADS_WING_CAP,
scale=0.90},
{key="toadmetal",name="Toad's metal cap",model=E_MODEL_TOADS_METAL_CAP,
scale=0.90},
{key="waluigicap",name="Waluigi's cap",model=E_MODEL_WALUIGIS_CAP},
{key="waluigiwing",name="Waluigi's wing cap",
model=E_MODEL_WALUIGIS_WING_CAP},
{key="waluigimetal",name="Waluigi's metal cap",
model=E_MODEL_WALUIGIS_METAL_CAP},
{key="waluigiwingmetal",name="Waluigi's winged metal cap",
model=E_MODEL_WALUIGIS_WINGED_METAL_CAP},
{key="wariocap",name="Wario's cap",model=E_MODEL_WARIOS_CAP},
{key="wariowing",name="Wario's wing cap",model=E_MODEL_WARIOS_WING_CAP},
{key="wariometal",name="Wario's metal cap",model=E_MODEL_WARIOS_METAL_CAP},
{key="wariowingmetal",name="Wario's winged metal cap",
model=E_MODEL_WARIOS_WINGED_METAL_CAP},
},
},
{
key="heroes",name="Heroes",
blurb="the five of them, head-high, moving the way you move",
items={
{key="hmario",name="Mario",model=E_MODEL_MARIO,
scale=0.38,lift=64,mimic=true},
{key="hluigi",name="Luigi",model=E_MODEL_LUIGI,
scale=0.38,lift=64,mimic=true},
{key="htoad",name="Toad",model=E_MODEL_TOAD_PLAYER,
scale=0.38,lift=64,mimic=true},
{key="hwaluigi",name="Waluigi",model=E_MODEL_WALUIGI,
scale=0.38,lift=64,mimic=true},
{key="hwario",name="Wario",model=E_MODEL_WARIO,
scale=0.38,lift=64,mimic=true},
},
},
{
key="helmets",name="Helmets",
blurb="shells and domes - worn on the head, not balanced on it",
items={
{key="shell",name="Shell",model=E_MODEL_KOOPA_SHELL,
scale=0.72,lift=54},
{key="spiky",name="Spiked shell",model=E_MODEL_SPINY_BALL,
scale=0.60,lift=56},
{key="bubble",name="Bubble",model=E_MODEL_WATER_BOMB,
scale=0.42,lift=58},
{key="clam",name="Clam shell",model=E_MODEL_CLAM_SHELL,
scale=0.55,lift=54},
{key="snufit",name="Snufit mask",model=E_MODEL_SNUFIT,
scale=0.50,lift=58},
},
},
{
key="over",name="Over your head",
blurb="marks, not hats - they float rather than sit",
items={
{key="star",name="Star",model=E_MODEL_STAR,
scale=0.80,lift=118},
{key="dizzy",name="Seeing stars",model=E_MODEL_CARTOON_STAR,
scale=0.90,lift=104},
{key="ghoststar",name="Ghost star",model=E_MODEL_TRANSPARENT_STAR,
scale=0.80,lift=118},
{key="boo",name="Boo",model=E_MODEL_BOO,
scale=0.45,lift=132},
{key="key",name="Key",model=E_MODEL_BOWSER_KEY,
scale=0.55,lift=112},
{key="ring",name="Water ring",model=E_MODEL_WATER_RING,
scale=0.75,lift=116},
},
},
{
key="silly",name="Silly",
blurb="a stretch, and they know it",
items={
{key="crate",name="Small crate",model=E_MODEL_BREAKABLE_BOX_SMALL,
scale=0.50,lift=62},
{key="sack",name="Money bag",model=E_MODEL_MONEYBAG,
scale=0.60,lift=60},
{key="metalbox",name="Metal box",model=E_MODEL_METAL_BOX,
scale=0.42,lift=64},
{key="exbox",name="Question box",model=E_MODEL_EXCLAMATION_BOX,
scale=0.45,lift=66},
{key="thwomp",name="Thwomp",model=E_MODEL_THWOMP,
scale=0.30,lift=70},
{key="book",name="Book",model=E_MODEL_BOOKEND,
scale=0.85,lift=58},
{key="chestlid",name="Chest lid",model=E_MODEL_TREASURE_CHEST_LID,
scale=0.50,lift=56},
{key="cannon",name="Cannon barrel",model=E_MODEL_CANNON_BARREL,
scale=0.35,lift=60},
{key="chair",name="Haunted chair",model=E_MODEL_HAUNTED_CHAIR,
scale=0.45,lift=60},
{key="spring",name="Springboard",model=E_MODEL_TRAMPOLINE,
scale=0.32,lift=58},
{key="cannonbase",name="Cannon base",model=E_MODEL_CANNON_BASE,
scale=0.30,lift=58},
},
},
{
key="creatures",name="Creatures",
blurb="something small, sitting on your head",
items={
{key="goomba",name="Goomba",model=E_MODEL_GOOMBA,
scale=0.45,lift=60},
{key="bobomb",name="Bob-omb",model=E_MODEL_BLACK_BOBOMB,
scale=0.55,lift=58},
{key="buddy",name="Bob-omb Buddy",model=E_MODEL_BOBOMB_BUDDY,
scale=0.55,lift=58},
{key="spiny",name="Spiny",model=E_MODEL_SPINY,
scale=0.45,lift=58},
{key="monty",name="Monty Mole",model=E_MODEL_MONTY_MOLE,
scale=0.50,lift=58},
{key="ukiki",name="Ukiki",model=E_MODEL_UKIKI,
scale=0.45,lift=58},
{key="mips",name="Mips",model=E_MODEL_MIPS,
scale=0.48,lift=58},
{key="penguin",name="Baby penguin",model=E_MODEL_PENGUIN,
scale=0.34,lift=60},
{key="spindrift",name="Spindrift",model=E_MODEL_SPINDRIFT,
scale=0.38,lift=60},
{key="swoop",name="Swoop",model=E_MODEL_SWOOP,
scale=0.55,lift=66},
{key="scuttle",name="Scuttlebug",model=E_MODEL_SCUTTLEBUG,
scale=0.40,lift=58},
{key="amp",name="Amp",model=E_MODEL_AMP,
scale=0.48,lift=66},
{key="flyguy",name="Fly Guy",model=E_MODEL_FLYGUY,
scale=0.34,lift=68},
{key="blizzard",name="Mr. Blizzard",model=E_MODEL_MR_BLIZZARD,
scale=0.28,lift=60},
},
},
{
key="absurd",name="Far too big",
blurb="a boss, or a piece of the level, shrunk until it fits",
items={
{key="whomp",name="Whomp",model=E_MODEL_WHOMP,
scale=0.22,lift=64},
{key="chuckya",name="Chuckya",model=E_MODEL_CHUCKYA,
scale=0.30,lift=62},
{key="bully",name="Bully",model=E_MODEL_BULLY,
scale=0.32,lift=60},
{key="piano",name="Mad Piano",model=E_MODEL_MAD_PIANO,
scale=0.24,lift=62},
{key="lakitu",name="Lakitu",model=E_MODEL_LAKITU,
scale=0.28,lift=70},
{key="klepto",name="Klepto",model=E_MODEL_KLEPTO,
scale=0.24,lift=70},
{key="hoot",name="Hoot",model=E_MODEL_HOOT,
scale=0.26,lift=72},
{key="bullet",name="Bullet Bill",model=E_MODEL_BULLET_BILL,
scale=0.20,lift=62},
{key="manta",name="Manta ray",model=E_MODEL_MANTA_RAY,
scale=0.18,lift=66},
{key="sushi",name="Sushi",model=E_MODEL_SUSHI,
scale=0.20,lift=64},
{key="unagi",name="Unagi",model=E_MODEL_UNAGI,
scale=0.14,lift=62},
{key="koopa",name="Koopa",model=E_MODEL_KOOPA_WITH_SHELL,
scale=0.30,lift=60},
{key="wiggler",name="Wiggler's head",model=E_MODEL_WIGGLER_HEAD,
scale=0.28,lift=62},
{key="chest",name="Treasure chest",model=E_MODEL_TREASURE_CHEST_BASE,
scale=0.26,lift=58},
},
},
}
G.GROUPS={}
G.BY_KEY={}
G.LIST={}
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}
table.insert(OF.SLOT_NEEDS,function()return G.LIST end)
for _,group in ipairs(c6)do
local kept={}
for _,aS in ipairs(group.items)do
if type(aS.model)=="number"and aS.model>0 then
aS.group=group.key
aS.lift=aS.lift or ca
aS.scale=aS.scale or b5
kept[#kept+1]=aS
G.BY_KEY[aS.key]=aS
G.LIST[#G.LIST+1]=aS
end
end
if#kept>0 then
G.GROUPS[#G.GROUPS+1]={
key=group.key,name=group.name,blurb=group.blurb,items=kept,
}
end
end
G.GRANT_ITEMS=G.GRANT_ITEMS or{}
G.GRANTERS=G.GRANTERS or{}
function G.item(key)
if key==nil then return nil end
return G.BY_KEY[key]or G.GRANT_ITEMS[key]
end
function G.granted(cF)
for _,dE in ipairs(G.GRANTERS)do
local key=dE(cF)
if key~=nil and G.GRANT_ITEMS[key]~=nil then return key end
end
return nil
end
function G.drawn(a4,ce)
ce=ce or 1
local key=G.worn(a4,ce)
if#G.GRANTERS==0 then return key end
local bU=G.granted(a4)
if bU==nil then return key end
if ce==1 then return key or bU end
if ce==2 then
if G.worn(a4,1)==nil then return nil end
return bU
end
return key
end
function G.count()
return#G.LIST
end
function G.group_of(key)
for _,group in ipairs(G.GROUPS)do
if group.key==key then return group end
end
return nil
end
function G.find(text)
if text==nil then return nil end
local bF=string.lower(tostring(text))
if bF==""then return nil end
if G.BY_KEY[bF]~=nil then return G.BY_KEY[bF]end
for _,dL in ipairs(G.LIST)do
if string.lower(dL.name)==bF then return dL end
end
return nil
end
function G.random_key(bg)
local n=#G.LIST
if n==0 then return nil end
local taken={}
if type(bg)=="table"then
for _,key in ipairs(bg)do taken[key]=true end
elseif bg~=nil then
taken[bg]=true
end
local free=0
for _,ed in ipairs(G.LIST)do
if not taken[ed.key]then free=free+1 end
end
if free==0 then return G.LIST[math.random(n)].key end
for _=1,12 do
local key=G.LIST[math.random(n)].key
if not taken[key]then return key end
end
local want=math.random(free)
for _,dM in ipairs(G.LIST)do
if not taken[dM.key]then
want=want-1
if want<=0 then return dM.key end
end
end
return G.LIST[math.random(n)].key
end
function G.room_row()
local row=gGlobalSyncTable[bp]
if row==nil then return""end
return tostring(row)
end
function G.room_keys()
local out={}
for _,one in ipairs(aa(G.room_row()))do
if G.BY_KEY[one.key]~=nil then out[#out+1]=one.key end
end
return out
end
function G.room_on(key)
if key==nil then return false end
for _,one in ipairs(G.room_keys())do
if one==key then return true end
end
return false
end
function G.room_any()
return#G.room_keys()>0
end
function G.room_fit(dd)
dd=dd or 1
local text=gGlobalSyncTable[ae]
if type(text)~="string"or text==""then return 0,0,0 end
local at=1
for part in string.gmatch(text,aq)do
if at==dd then
local l,t,p=string.match(part,"^(-?%d+),(-?%d+),(-?%d+)$")
if l==nil then return 0,0,0 end
return N(l,aA,aB,ak),
N(t,aC,aD,al),
N(p,am,ao,ag)
end
at=at+1
end
return 0,0,0
end
function G.room_fit_of(dial,ee)
local l,t,p=G.room_fit(ee)
if dial=="lift"then return l end
if dial=="tilt"then return t end
return p
end
local function aK(ef)
local parts,any={},false
for dN=1,J do
local one=ef[dN]or{0,0,0}
if one[1]~=0 or one[2]~=0 or one[3]~=0 then any=true end
parts[dN]=one[1]..","..one[2]..","..one[3]
end
if not any then return""end
return table.concat(parts,bo)
end
local a0=false
local function ax()
if a0 then return end
if not OF.util.asks(OF.net,"register_action")then return end
a0=true
OF.net.register_action("roomhats","costume_other",
function(_,_,_,row)
if not OF.util.is_host()then return false,"Only the host."end
return G.write_room(tostring(row or""))
end)
OF.net.register_action("roomhatfit","costume_other",
function(_,_,_,text)
if not OF.util.is_host()then return false,"Only the host."end
local dO,index,value=string.match(tostring(text or""),
"^(%d+)/(%d+)/(-?%d+)$")
if dO~=nil then
return G.write_room_fit_part(tonumber(dO),tonumber(index),tonumber(value))
end
return G.write_room_fit(tostring(text or""))
end)
end
function G.write_room(row)
local bh={}
for _,one in ipairs(aa(row or""))do
if G.BY_KEY[one.key]~=nil and#bh<J then
bh[#bh+1]={key=one.key,lift=0,tilt=0,
pitch=0}
end
end
if not OF.util.publish(bp,ap(bh))then
return false,"The lobby would not take that."
end
return true
end
function G.set_room(row)
if not OF.perms.can("costume_other")then
return false,"Your rank cannot set the lobby's hats. ("
..OF.perms.tier_name(OF.perms.required("costume_other")).."+)"
end
ax()
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("roomhats",0,0,row or"")
end
if not OF.util.is_host()then
return false,"No host to ask yet - try again in a second."
end
return G.write_room(row)
end
function G.write_room_fit(text)
local dP={}
local at=1
for part in string.gmatch(tostring(text or""),aq)do
if at>J then break end
local l,t,p=string.match(part,"^(-?%d+),(-?%d+),(-?%d+)$")
dP[at]={N(l,aA,aB,ak),
N(t,aC,aD,al),
N(p,am,ao,ag)}
at=at+1
end
if not OF.util.publish(ae,aK(dP))then
return false,"The lobby would not take that."
end
return true
end
function G.write_room_fit_part(cG,index,value)
if cG==nil or cG<1 or cG>J or index==nil or index<1 or index>3 then
return false,"There is no such setting."
end
local de={}
for one=1,J do
local l,t,p=G.room_fit(one)
de[one]={l,t,p}
end
local b7=ah[index==1 and"lift"or(index==2 and"tilt"or"pitch")]
if b7==nil then return false,"There is no such setting."end
de[cG][index]=N(value or 0,b7[1],b7[2],b7[3])
if not OF.util.publish(ae,aK(de))then
return false,"The lobby would not take that."
end
return true
end
function G.set_room_fit_part(dial,value,br)
if not OF.perms.can("costume_other")then
return false,"Your rank cannot set how the lobby wears its hats. ("
..OF.perms.tier_name(OF.perms.required("costume_other")).."+)"
end
br=br or 1
if br<1 or br>J or ah[dial]==nil then
return false,"There is no such setting."
end
local cH={}
for one=1,J do
local l,t,p=G.room_fit(one)
cH[one]={l,t,p}
end
local cI=ah[dial]
local index=(dial=="lift")and 1 or((dial=="tilt")and 2 or 3)
cH[br][index]=N(value or 0,cI[1],cI[2],cI[3])
local text=aK(cH)
ax()
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("roomhatfit",0,0,
br.."/"..index.."/"..cH[br][index])
end
if not OF.util.is_host()then
return false,"No host to ask yet - try again in a second."
end
return G.write_room_fit(text)
end
function G.press_room(key)
if key==nil or G.BY_KEY[key]==nil then
return false,"There is no hat by that name."
end
local keys=G.room_keys()
local at=nil
for eg,one in ipairs(keys)do
if one==key then at=eg end
end
if at~=nil then
table.remove(keys,at)
elseif#keys<J then
keys[#keys+1]=key
else
keys[J]=key
end
local cv={}
for eh,one in ipairs(keys)do
cv[eh]={key=one,lift=0,tilt=0,pitch=0}
end
return G.set_room(ap(cv))
end
function G.clear_room()
return G.set_room("")
end
function G.room_fit_any()
local text=gGlobalSyncTable[ae]
return type(text)=="string"and text~=""
end
function G.clear_room_fit()
if not OF.util.is_host()then return false end
return G.write_room_fit("")
end
function G.settled_row(row)
if row==nil or row==""then return nil end
row=tostring(row)
local bs=G.room_keys()
if row==a8 then
if#bs==0 then return nil end
return a8
end
local mine=aa(row)
if#mine~=#bs then return row end
for at=1,#mine do
local one=mine[at]
if one.key~=bs[at]then return row end
if one.lift~=0 or one.tilt~=0 or one.pitch~=0 then return row end
if one.rest~=nil then return row end
end
return nil
end
function G.worn(cJ,ei)
local s=gPlayerSyncTable[cJ]
if s==nil then return nil end
local raw=s[R]
if raw==nil or raw==""then raw=G.room_row()end
local key=a3(raw,ei or 1)
if key==nil or key==""then return nil end
if G.BY_KEY[key]==nil then return nil end
return key
end
function G.mine_choice(cK)
local s=gPlayerSyncTable[cK]
if s==nil then return nil end
local raw=s[R]
if raw==nil or raw==""then return nil end
return G.settled_row(raw)
end
function G.mine_state(bG,key)
if G.mine_choice(bG)==nil then return nil end
if G.slot_of_key(bG,key)~=nil then return true end
if G.room_on(key)then return false end
return nil
end
function G.worn_all(cL)
local out={}
for ej=1,J do
local key=G.worn(cL,ej)
if key==nil then break end
out[#out+1]=key
end
return out
end
function G.fit(cM,cN)
local s=gPlayerSyncTable[cM]
if s==nil then return 0,0,0 end
cN=cN or 1
local rl,rt,rp=G.room_fit(cN)
local raw=s[R]
if raw==nil or raw==""then return rl,rt,rp end
local key,df,dg,cO,eE,eF,eG=a3(raw,cN)
if key==nil then return 0,0,0 end
if df==0 and not eE then df=rl end
if dg==0 and not eF then dg=rt end
if cO==0 and not eG then cO=rp end
return df,dg,cO
end
function G.my_fit(cf)
cf=cf or 1
return ab[cf]or 0,ad[cf]or 0,T[cf]or 0
end
local function cg(dial,dh)
if dial=="lift"then return ab[dh]or 0 end
if dial=="tilt"then return ad[dh]or 0 end
return T[dh]or 0
end
function G.my_fit_state(dial,ch)
ch=ch or 1
if cg(dial,ch)~=0 then return true end
if P[ch]~=nil and P[ch][dial]then return false end
return nil
end
function G.fit_in_force(dial,ci)
ci=ci or 1
if G.my_fit_state(dial,ci)~=nil then return cg(dial,ci)end
return G.room_fit_of(dial,ci)
end
function G.name_worn(cP,ek)
local key=G.worn(cP,ek)
if key==nil then return nil end
return G.BY_KEY[key].name
end
function G.head_is_covered(cQ)
if not OF.util.asks(OF.costumes,"head_is_covered")then return false end
return OF.costumes.head_is_covered(cQ)==true
end
local function ba(di,dw)
if di==nil then return nil end
if dw>12 then return nil end
local first=di
local at=di
while at~=nil do
if at.type==GRAPH_NODE_TYPE_ROTATION then
local child=at.children
if child~=nil and child.type==GRAPH_NODE_TYPE_ANIMATED_PART then
local check=child.children
if check~=nil and check.type==GRAPH_NODE_TYPE_DISPLAY_LIST then
check=check.next
end
if check~=nil and check.type==GRAPH_NODE_TYPE_ANIMATED_PART then
return check
end
end
end
if at.children~=nil then
local found=ba(at.children,dw+1)
if found~=nil then return found end
end
at=at.next
if at==nil or at==first then break end
end
return nil
end
local aQ={}
G.find_head=function(ct)return ba(ct,0)end
local bt={}
local function cR(x)return x._pointer end
function G.node_key(dj)
if dj==nil then return nil end
local ok,p=pcall(cR,dj)
if ok and p~=nil then return p end
return dj
end
G.headSeen=bt
local aV={}
local ai={}
G.headMat=aQ
local bk=-1
local bH=nil
local function a1()
local frame=get_global_timer()
if bH~=nil and bk==frame then return bH end
local m=gMarioStates[0]
if m==nil or m.area==nil or m.area.camera==nil then return nil end
if m.area.camera.mtx==nil then return nil end
local out=gMat4Zero()
mtxf_inverse(out,m.area.camera.mtx)
bH=out
bk=frame
return bH
end
G.camera_inverse=a1
function G.unscale(out)
local W=OF.warp
if out==nil or W==nil or type(W.picture_scaled)~="function"or type(W.land_drawn_at)~="function"then
return false
end
if W.land_drawn_at()~=get_global_timer()then return false end
local on,fx,fy,fz=W.picture_scaled()
if not on then return false end
out.m00,out.m01,out.m02=out.m00*fx,out.m01*fy,out.m02*fz
out.m10,out.m11,out.m12=out.m10*fx,out.m11*fy,out.m12*fz
out.m20,out.m21,out.m22=out.m20*fx,out.m21*fy,out.m22*fz
out.m30,out.m31,out.m32=out.m30*fx,out.m31*fy,out.m32*fz
return true
end
function G.head_pos(body)
local p=body.headPos
local x,y,z=p.x,p.y,p.z
local W=OF.warp
if W==nil or type(W.picture_scaled)~="function"or type(W.land_drawn_at)~="function"
or type(W.reach_counter)~="function"then
return x,y,z
end
local now=get_global_timer()
if body.updateHeadPosTime~=now or W.land_drawn_at()~=now then return x,y,z end
if type(W.land_read_at)=="function"and W.land_read_at()==now then return x,y,z end
local on,eH,eI,eJ=W.picture_scaled()
if not on then return x,y,z end
local ux,eK,eM=W.reach_counter(eH,eI,eJ)
if ux==nil then return x,y,z end
return x*ux,y*eK,z*eM
end
local function bV(bb,b6)
if bb==nil then return end
local byte=bb.hookProcess
if byte~=aj and(OF.ragdoll==nil or byte~=OF.ragdoll.MARK)then return end
if byte~=aj then
local dQ=bt[G.node_key(bb)]
if dQ==nil or dQ<get_global_timer()-1 then return end
end
local d6=geo_get_current_object~=nil and geo_get_current_object()or nil
if d6~=nil and d6.oBehParams==0x484F5244 then return end
local m=geo_get_mario_state()
if m==nil then return end
if OF.util.flag(m.marioBodyState.mirrorMario)==1 then return end
local cw=a1()
if cw==nil then return end
local out=aQ[m.playerIndex]or gMat4Zero()
mtxf_mul(out,gMatStack[b6],cw)
G.unscale(out)
aQ[m.playerIndex]=out
aV[m.playerIndex]=get_global_timer()
end
local mine={}
local dF={}
local dR={}
local c7={}
local U={mine,dR}
local aW={dF,c7}
G.objects=mine
G.slot_objects=U
local function cx(o,cS)
for dS=1,J do
if U[dS][cS]==o then return dS end
end
return nil
end
local function cj(o)
if o==nil then return end
o.oInteractType=0
o.oIntangibleTimer=-1
o.oCollisionDistance=0
o.oAnimState=0
o.hookRender=1
end
local function bW(X,cT)
if cT==nil then
local any=false
for one=1,J do
if bW(X,one)then any=true end
end
return any
end
local o=U[cT][X]
U[cT][X]=nil
aW[cT][X]=nil
local dT=true
for one=1,J do
if U[one][X]~=nil then dT=false end
end
if dT then
aQ[X]=nil
aV[X]=nil
ai[X]=nil
end
if o==nil then return false end
if OF.util.owns(o)then obj_mark_for_deletion(o)end
return true
end
G.drop=bW
local function aL()
for i=0,MAX_PLAYERS-1 do
for dU=1,J do
U[dU][i]=nil
aW[dU][i]=nil
end
aQ[i]=nil
aV[i]=nil
ai[i]=nil
end
end
G.forget_all=aL
OF.areaForgets=OF.areaForgets or{}
OF.areaForgets["hats"]=aL
function G.round_hides(cU)
return not OF.groups.affects(cU)
end
function G.in_force(bI,el)
local key=G.drawn(bI,el or 1)
if key==nil then return nil end
if G.round_hides(bI)then return nil end
return key
end
local function aX(aM,eo)
if G.in_force(aM,eo or 1)==nil then return false end
local np=gNetworkPlayers[aM]
if np==nil or not np.connected then return false end
local m=gMarioStates[aM]
if m==nil or m.marioObj==nil then return false end
if is_player_active(m)==0 then return false end
if OF.util.asks(OF.possess,"hides_from_world")
and OF.possess.hides_from_world(aM)then
return false
end
local me=gNetworkPlayers[0]
if me~=nil and np.currAreaIndex~=me.currAreaIndex then return false end
if me~=nil and np.currLevelNum~=me.currLevelNum then return false end
return true
end
G.should_wear=aX
local function bd()
for i=0,MAX_PLAYERS-1 do
for bX=1,J do
local objects,keys=U[bX],aW[bX]
local key=G.drawn(i,bX)
local want=key~=nil and aX(i,bX)
local have=objects[i]
if have~=nil and have.activeFlags==0 then
objects[i]=nil
keys[i]=nil
have=nil
end
if have~=nil and key~=nil and keys[i]~=key then
bW(i,bX)
have=nil
end
if want and have==nil then
local entry=G.item(key)
local m=gMarioStates[i]
local o=OF.slots.spawn_non_sync(G.BEHAVIOUR,entry.model,
m.pos.x,m.pos.y,m.pos.z,cj)
if o~=nil then
o.globalPlayerIndex=network_global_index_from_local(i)
objects[i]=o
keys[i]=key
end
elseif not want and have~=nil then
bW(i,bX)
end
end
end
end
G.keep_in_step=bd
local function dl(o)
if o==nil then return end
local i=OF.util.local_from_global(o.globalPlayerIndex)
local ck=(i~=nil)and cx(o,i)or nil
if i==nil or ck==nil or not aX(i,ck)then
obj_mark_for_deletion(o)
if i~=nil and ck~=nil then bW(i,ck)end
return
end
local m=gMarioStates[i]
local cV=m.marioObj.header.gfx
local dm=o.header.gfx
dm.node.flags=cV.node.flags
o.oOpacity=255
if(m.marioBodyState.modelState&MODEL_STATE_NOISE_ALPHA)~=0 then
o.oOpacity=128
end
local dG=aW[ck][i]
local entry=G.item(dG)
if entry~=nil and entry.mimic and cV.animInfo~=nil
and dm.animInfo~=nil then
local from,to=cV.animInfo,dm.animInfo
to.curAnim=from.curAnim
to.animID=from.animID
to.animFrame=from.animFrame
to.animFrameAccelAssist=from.animFrameAccelAssist
to.animAccel=from.animAccel
to.animYTrans=from.animYTrans
to.animTimer=from.animTimer
end
if o.hookRender~=1 then o.hookRender=1 end
local bu=ba(cV.sharedChild,0)
if bu~=nil then bt[G.node_key(bu)]=get_global_timer()end
if bu==nil then
ai[i]=nil
elseif bu.hookProcess==0 then
bu.hookProcess=aj
ai[i]=nil
elseif bu.hookProcess~=aj
and(OF.ragdoll==nil or bu.hookProcess~=OF.ragdoll.MARK)then
ai[i]=true
else
ai[i]=nil
end
end
local cW=2
local function ay(bJ)
local d7=aQ[bJ]
if d7==nil then return nil end
local when=aV[bJ]or-1
if get_global_timer()-when>cW then return nil end
return d7
end
G.fresh_matrix=ay
local function a7(aI,into)
if aI==nil then return nil end
local out=into or{}
out.m00,out.m01,out.m02,out.m03=aI.m20,aI.m21,aI.m22,aI.m23
out.m10,out.m11,out.m12,out.m13=aI.m00,aI.m01,aI.m02,aI.m03
out.m20,out.m21,out.m22,out.m23=aI.m10,aI.m11,aI.m12,aI.m13
out.m30,out.m31,out.m32,out.m33=aI.m30,aI.m31,aI.m32,aI.m33
return out
end
G.bone_to_model=a7
local function bl(b2)
local ev,uy,uz=b2.m10,b2.m11,b2.m12
local scale=math.sqrt(ev*ev+uy*uy+uz*uz)
if scale<0.0001 then return nil end
local sx=-b2.m21/scale
if sx>1 then sx=1 elseif sx<-1 then sx=-1 end
local d4=radians_to_sm64(math.asin(sx))
local yaw=radians_to_sm64(math.atan(b2.m20,b2.m22))
local ep=radians_to_sm64(math.atan(b2.m01,b2.m11))
return d4,yaw,ep,scale
end
G.angles_from=bl
local function bK(degrees)
if degrees==nil or degrees==0 then return 0 end
local b8=math.floor(degrees*65536/360+0.5)%65536
if b8>=32768 then b8=b8-65536 end
return b8
end
local function bL(bi)
bi=bi%65536
if bi>=32768 then bi=bi-65536 end
return bi
end
local function b3(o)
if o==nil then return end
if obj_has_behavior_id(o,G.BEHAVIOUR)==0 then return end
local i=OF.util.local_from_global(o.globalPlayerIndex)
if i==nil then return end
local bw=cx(o,i)
if bw==nil then return end
local key=G.drawn(i,bw)
if key==nil then return end
local entry=G.item(key)
local m=gMarioStates[i]
if m==nil or m.marioObj==nil then return end
local bY,cy,cl=0,0,0
if G.GRANT_ITEMS[key]==nil then bY,cy,cl=G.fit(i,bw)end
local cm=bK(cy)
local bZ=bK(cl)
local O=o.header.gfx
local b_=m.marioObj.header.gfx
local worn=entry.scale*(b_.scale.y~=0 and b_.scale.y or 1)
O.scale.x=worn
O.scale.y=worn
O.scale.z=worn
G.modelScratch=G.modelScratch or{}
local b4=a7(ay(i),G.modelScratch)
if b4~=nil then
local bj,yaw,cn,scale=bl(b4)
if bj~=nil then
O.angle.x=bj
O.angle.y=yaw
O.angle.z=cn
local b0=entry.lift+bY+av*(bw-1)
if entry.liftOf~=nil then
local eq=gNetworkPlayers[i]
local ew=eq~=nil and(eq.overrideModelIndex or eq.modelIndex)or nil
b0=(ew~=nil and entry.liftOf[ew]or entry.lift)+av*(bw-1)
end
if OF.util.asks(OF.charselect,"size_ratio")then
b0=b0*OF.charselect.size_ratio(i)
end
O.pos.x=b4.m30+b0*b4.m10/scale*worn
O.pos.y=b4.m31+b0*b4.m11/scale*worn
O.pos.z=b4.m32+b0*b4.m12/scale*worn
cn=bL(cn+cm)
O.angle.z=cn
bj=bL(bj+bZ)
O.angle.x=bj
o.oPosX,o.oPosY,o.oPosZ=O.pos.x,O.pos.y,O.pos.z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=bj,yaw,cn
return
end
end
local body=m.marioBodyState
local stamp=body~=nil and body.updateHeadPosTime or nil
if type(stamp)=="number"and body.headPos~=nil
and get_global_timer()-stamp<=cW then
local hx,hy,hz=G.head_pos(body)
local eN,eO,eP=OF.util.lean_vec(i,0,(entry.lift+bY+av*(bw-1))*worn,0)
O.pos.x=hx+eN
O.pos.y=hy+eO
O.pos.z=hz+eP
else
local er=(m.marioObj.hitboxHeight*worn)+av*(bw-1)*worn
local eQ,eR,eS=OF.util.lean_vec(i,0,er,0)
O.pos.x=b_.pos.x+eQ
O.pos.y=b_.pos.y+eR
O.pos.z=b_.pos.z+eS
end
O.angle.x=bZ
O.angle.z=cm
O.angle.y=b_.angle.y
if OF.util.on_planet()or OF.util.lean_frame(i)~=nil then
O.angle.x,O.angle.y,O.angle.z=OF.util.lean_angles(i,bZ,m.faceAngle.y,cm)
end
o.oPosX,o.oPosY,o.oPosZ=O.pos.x,O.pos.y,O.pos.z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=
O.angle.x,O.angle.y,O.angle.z
end
G.place_hat=b3
function G.on_the_head(bM)
if ai[bM]then return false end
return ay(bM)~=nil
end
function G.sits_on_a_head(bN)
if ay(bN)~=nil then return true end
local m=gMarioStates[bN]
local body=m~=nil and m.marioBodyState or nil
local stamp=body~=nil and body.updateHeadPosTime or nil
if type(stamp)~="number"or body.headPos==nil then return false end
return get_global_timer()-stamp<=cW
end
G.PACKET_SET="hatset"
G.PACKET_ASK="hatask"
function G.slot_of_key(cX,key)
if key==nil then return nil end
for dV=1,J do
if G.worn(cX,dV)==key then return dV end
end
return nil
end
function G.free_slot(cY)
for dW=1,J do
if G.worn(cY,dW)==nil then return dW end
end
return nil
end
local function cZ(dH,dn)
table.remove(dH,dn)
for one=dn,J-1 do
ab[one],ad[one],T[one]=
ab[one+1],ad[one+1],T[one+1]
end
ab[J],ad[J],T[J]=0,0,0
for one=dn,J-1 do P[one]=P[one+1]or{}end
P[J]={}
end
local function bO()
local raw=gPlayerSyncTable[0]~=nil and gPlayerSyncTable[0][R]
or nil
if raw==a8 then return{}end
if raw~=nil and raw~=""then return aa(raw)end
return aa(G.room_row())
end
local function bf(key,aT)
aT=aT or 1
local aR=bO()
if key==nil then
if aR[aT]~=nil then cZ(aR,aT)end
else
if aT>#aR+1 then aT=#aR+1 end
aR[aT]={key=key,lift=ab[aT],tilt=ad[aT],
pitch=T[aT],rest=P[aT]}
end
local row=ap(aR)
if row==""then row=a8 end
row=G.settled_row(row)or""
OF.util.publish_row(0,R,row)
OF.util.store(aU,row)
end
local function c8()
local parts={}
local rest=function(dX,dial,value)
if value==0 and P[dX]~=nil and P[dX][dial]then return cE end
return tostring(value)
end
for bx=1,J do
parts[bx]=rest(bx,"lift",ab[bx])..","
..rest(bx,"tilt",ad[bx])..","
..rest(bx,"pitch",T[bx])
end
return table.concat(parts,bo)
end
local function aN(dial,value,dp)
if dial=="lift"then ab[dp]=value
elseif dial=="tilt"then ad[dp]=value
else T[dp]=value end
end
local function aH(dial,value,a5)
local c_=ah[dial]
value=N(value,c_[1],c_[2],c_[3])
local room=G.room_fit_of(dial,a5)
P[a5]=P[a5]or{}
if value==room then
aN(dial,0,a5)
P[a5][dial]=nil
elseif value==0 then
aN(dial,0,a5)
P[a5][dial]=true
else
aN(dial,value,a5)
P[a5][dial]=nil
end
end
local aY
function G.set_fit(es,et,d5,bz)
if not OF.perms.can("fun_self")then
return false,"Your rank cannot do that.","fun_self"
end
bz=bz or 1
if bz<1 or bz>J then return false,"There is no such slot."end
aH("lift",es,bz)
aH("tilt",et,bz)
aH("pitch",d5,bz)
return aY()
end
function G.set_fit_part(dial,value,bA)
if not OF.perms.can("fun_self")then
return false,"Your rank cannot do that.","fun_self"
end
bA=bA or 1
if bA<1 or bA>J or ah[dial]==nil then
return false,"There is no such setting."
end
if value==nil then
aN(dial,0,bA)
P[bA][dial]=nil
else
aH(dial,value,bA)
end
return aY()
end
aY=function()
OF.util.store(cu,c8())
local aF=bO()
for one=1,#aF do
aF[one].lift=ab[one]
aF[one].tilt=ad[one]
aF[one].pitch=T[one]
aF[one].rest=P[one]
end
if#aF==0 then return true end
OF.util.publish_row(0,R,G.settled_row(ap(aF))or"")
return true
end
function G.pitch_now_word(eu)
return G.pitch_word(T[eu or 1])
end
function G.set(a6,key,bB)
if key~=nil and G.BY_KEY[key]==nil then
return false,"There is no hat by that name."
end
bB=bB or 1
if bB<1 or bB>J then return false,"There is no such slot."end
if a6==0 then
if not OF.perms.can("fun_self")then
return false,"Your rank cannot do that.","fun_self"
end
bf(key,bB)
return true
end
if not OF.perms.can("costume_other")then
return false,"Your rank cannot do that.","costume_other"
end
local bn=network_global_index_from_local(a6)
if bn==nil then return false,"They are not here."end
if not OF.util.is_host()then
OF.util.send_to_host({
ofp=G.PACKET_ASK,
who=bn,
off=(key==nil)and 1 or 0,
key=key or"off",
slot=bB,
})
return true,"Asked the host."
end
if not OF.util.send_to_player(a6,{
ofp=G.PACKET_SET,
off=(key==nil)and 1 or 0,
key=key or"off",
slot=bB,
})then
return false,"They are not here to tell."
end
return true
end
function G.forget_mine()
OF.util.publish_row(0,R,"")
OF.util.store(aU,"")
return true
end
function G.anyone_chose()
for index=0,MAX_PLAYERS-1 do
local ex=gNetworkPlayers[index]
if ex~=nil and ex.connected
and G.mine_choice(index)~=nil then
return true
end
end
return false
end
local function c0(data)
if data==nil or data.ofp~=G.PACKET_SET then return end
if not OF.util.from_host(data)then return end
if data.clear==1 then
G.forget_mine()
return
end
local key=data.key
if data.off==1 then key=nil end
if key~=nil and G.BY_KEY[key]==nil then return end
local dq=tonumber(data.slot)or 1
if dq<1 or dq>J then return end
bf(key,dq)
if key==nil then
OF.notify.show("The host took your hat off","info",5)
else
OF.notify.show("The host put a @ on you","info",5,
G.BY_KEY[key].name)
end
end
local function c1(data)
if data==nil or data.ofp~=G.PACKET_ASK then return end
if not OF.util.is_host()then return end
local b9,aZ=OF.util.asked_by(data)
if b9==nil then return end
if OF.perms.tier(b9)<OF.perms.required("costume_other",b9)then
OF.notify.send_to(aZ,"Your rank cannot do that.","bad",5)
return
end
local target=OF.util.local_from_global(data.who)
local may,dY=OF.util.may_act_on(b9,target)
if not may then
OF.util.tell_asker(aZ,dY)
return
end
local key=data.key
if data.off==1 then key=nil end
local ok,why=G.set(target,key,tonumber(data.slot)or 1)
if not ok then OF.util.tell_asker(aZ,why)end
end
G.BEHAVIOUR=hook_behavior(nil,OBJ_LIST_DEFAULT,false,cj,dl,
"of hat")
hook_event(HOOK_UPDATE,bd,{group="FREE",lend="of_hats.lua"})
hook_event(HOOK_ON_GEO_PROCESS,bV,{group="FREE",lend="of_hats.lua",route={marks=function()
return{aj,OF.ragdoll~=nil and OF.ragdoll.MARK or nil}
end}})
hook_event(HOOK_ON_OBJECT_RENDER,b3,{group="FREE",lend="of_hats.lua",route="other"})
hook_event(HOOK_ON_PACKET_RECEIVE,c0,{group="FREE"})
hook_event(HOOK_ON_PACKET_RECEIVE,c1,{group="FREE"})
hook_event(HOOK_ON_LEVEL_INIT,aL,{group="FREE"})
hook_event(HOOK_ON_SYNC_VALID,aL,{group="FREE"})
function G.on_leave(m)
if m==nil then return end
bW(m.playerIndex)
end
hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)G.on_leave(m)end,{group="FREE"})
function G.lift_own_counter(key)
if type(rawget)~="function"or type(rawset)~="function"then return false end
local row=gPlayerSyncTable[0]
if row==nil then return false end
local ok,seq=pcall(rawget,row,"_seq")
if not ok or type(seq)~="table"then return false end
local now=tonumber(OF.util.optional("get_time",0))or 0
if now<=0 then return false end
local want=math.floor(now)*1024
if(tonumber(rawget(seq,key))or 0)>=want then return false end
rawset(seq,key,want)
return true
end
function G.restore_saved()
local dZ=OF.store.load(cu,"")
if dZ~=nil and dZ~=""then
local bC=1
for part in string.gmatch(tostring(dZ),aq)do
if bC>J then break end
local dr,d_,dA=
string.match(part,"^([^,]+),([^,]+),([^,]+)$")
if dr==nil then
dr,d_=string.match(part,"^([^,]+),([^,]+)$")
dA="0"
end
local l,eT=aE(dr)
local t,eU=aE(d_)
local p,eV=aE(dA)
ab[bC]=N(l,aA,aB,ak)
ad[bC]=N(t,aC,aD,al)
T[bC]=N(p,am,ao,ag)
P[bC]={lift=eT or nil,tilt=eU or nil,pitch=eV or nil}
bC=bC+1
end
end
local bP=OF.store.load(aU,"")
if bP==nil or bP==""then return end
if not OF.perms.can("fun_self")then return end
if bP==a8 then
if not OF.util.is_host()then G.lift_own_counter(R)end
OF.util.publish_row(0,R,G.settled_row(a8)or"")
return
end
local a2={}
for _,one in ipairs(aa(bP))do
if G.BY_KEY[one.key]~=nil and#a2<J then
local co=#a2+1
ab[co],ad[co],T[co]=one.lift,one.tilt,
one.pitch
P[co]=one.rest or{}
a2[co]=one
end
end
if#a2==0 then return end
if not OF.util.is_host()then G.lift_own_counter(R)end
OF.util.publish_row(0,R,
G.settled_row(ap(a2))or"")
end
function G.restore_on_arrival()
local cp=OF.store.load(aU,"")
if cp==nil or cp==""or cp==a8 then return end
if not OF.perms.can("fun_self")then return end
G.lift_own_counter(R)
OF.util.publish_row(0,R,"")
G.restore_saved()
end
hook_event(HOOK_ON_MODS_LOADED,function()
if OF.util.asks(OF.net,"on_fenced")then
OF.net.on_fenced("saved hat",G.restore_saved)
return
end
G.restore_saved()
if OF.util.asks(OF.net,"on_arrival")then
OF.net.on_arrival("saved hat",G.restore_on_arrival)
end
end,{group="FREE"})
local az="costume_other"
local aJ="fun_self"
local function cq(panel,built)
panel.all_for_me({built})
return built
end
local function bQ(key)
local already=G.slot_of_key(0,key)
if already~=nil then
OF.util.report(G.set(0,nil,already))
return
end
OF.util.report(G.set(0,key,G.free_slot(0)or G.SLOTS))
end
local c9={
{dial="lift",name="Height",
help="up and down the head's own axis, so it leans with you"},
{dial="tilt",name="Tilt",
help="a jaunty angle, kept through a dive and a ground pound"},
{dial="pitch",name="Front to back",
help="right dials it down over the eyes, left pushes it back off the forehead"},
}
local function cr(dial,value)
if dial=="pitch"then return G.pitch_word(value)end
if dial=="lift"then return(value>0 and"+"or"")..tostring(value)end
return tostring(value)
end
local function dt(panel,rows,aG)
for _,spec in ipairs(c9)do
local dial=spec.dial
local c2=ah[dial]
local low,high,step=c2[1],c2[2],c2[3]
local steps=(high-low)//step
local dB=step
local room=G.room_fit_of(dial,aG)
local bR=room~=0
local bD=G.my_fit_state(dial,aG)
local cz=G.fit_in_force(dial,aG)
local built=panel.two_box({
lobbyOn=bR,
mineBox=panel.mine_shown(bD,bR),
name=OF.lang.t(spec.name),
lobbyNeed=az,
mineNeed=aJ,
r=200,g=200,b=255,
onLobby=function()
OF.util.report(G.set_room_fit_part(dial,
bR and 0 or dB,aG))
end,
onMine=function()
local want=panel.next_mine(bD,bR)
if want==true then
OF.util.report(G.set_fit_part(dial,dB,aG))
elseif want==false then
OF.util.report(G.set_fit_part(dial,0,aG))
else
OF.util.report(G.set_fit_part(dial,nil,aG))
end
panel.mark_dirty()
end,
})
local bS=bD~=nil
local da,cA=nil,nil
if room~=0 or bS or dial=="pitch"then
da,cA=panel.two_box_column(cr(dial,room),
bS and cr(dial,cz)or nil,bS)
end
built=panel.level_right(built,true,da)
built.rightMine=cA
built=panel.two_slider(built,{
steps=steps,room=(room-low)//step,
mine=bS and((cz-low)//step)or nil,
mayRoom=panel.may(az),mayMine=panel.may(aJ),
setRoom=function(wanted)
OF.util.report(G.set_room_fit_part(dial,low+wanted*step,aG))
end,
setMine=function(wanted)
OF.util.report(G.set_fit_part(dial,low+wanted*step,aG))
end,
clearMine=function()
OF.util.report(G.set_fit_part(dial,nil,aG))
panel.mark_dirty()
end,
})
rows[#rows+1]=panel.with_help(built,OF.lang.t(spec.help))
end
local db,dc,c3=G.my_fit(aG)
local cB=db~=0 or dc~=0 or c3~=0
for _,dial in ipairs(cD)do
if G.my_fit_state(dial,aG)~=nil then cB=true end
end
if cB then
rows[#rows+1]=cq(panel,panel.gated_row("fun_self",
OF.lang.t("Straighten it"),255,200,120,function()
for _,dial in ipairs(cD)do
OF.util.report(G.set_fit_part(dial,nil,aG))
end
end))
end
end
function G.build_page(panel)
local rows={}
local aO=0
local aP=G.worn_all(aO)
local worn=aP[1]~=nil and G.BY_KEY[aP[1]].name or nil
local du=G.mine_choice(aO)~=nil
if worn~=nil then
local names={}
for at,key in ipairs(aP)do names[at]=G.BY_KEY[key].name end
local c4
if#names>1 then
c4=OF.lang.fill("Wearing: @, with @ on top",names[1],names[2])
else
c4=OF.lang.fill("Wearing: @",names[1])
end
rows[#rows+1]=panel.with_help(
panel.label_row(du and c4
or OF.lang.fill("@ - the lobby's",c4)),
OF.lang.t("what is on that head right now"))
for at=#aP,1,-1 do
local d0=at
rows[#rows+1]=cq(panel,panel.with_help(
panel.gated_row(aJ,
(#aP>1)
and OF.lang.fill("Take off the @",names[d0])
or OF.lang.t("Take it off"),
255,200,120,function()
OF.util.report(G.set(0,nil,d0))
end),
(#aP>1)
and OF.lang.t("the other one stays where it is")
or OF.lang.t("leaves your head bare, whatever the lobby "
.."is wearing")))
end
else
rows[#rows+1]=panel.with_help(
panel.label_row(OF.lang.t("Wearing: nothing.")),
OF.lang.t("what is on that head right now"))
end
if worn~=nil and G.head_is_covered(aO)
and not G.sits_on_a_head(aO)then
rows[#rows+1]=panel.label_row(OF.lang.t(
"That model has no head, so it floats just above."))
end
if worn~=nil and G.round_hides()then
rows[#rows+1]=panel.label_row(OF.lang.t(
"A round is on, so it is off until the round ends."))
end
if worn~=nil then
for d1=1,#aP do
if#aP>1 then
rows[#rows+1]=panel.header_row(
OF.lang.fill("How the @ sits",
G.BY_KEY[aP[d1]].name))
end
dt(panel,rows,d1)
end
end
rows[#rows+1]=panel.header_row(OF.lang.t("Pick one"))
rows[#rows+1]=panel.with_help(panel.two_box({
boxes=false,
name=OF.lang.t("Surprise me"),
lobbyNeed=az,
mineNeed=aJ,
r=120,g=255,b=120,
onLobby=function()
OF.util.report(G.press_room(G.random_key(G.room_keys())))
end,
onMine=function()
local pick=G.random_key(G.worn_all(0))
if pick~=nil then bQ(pick)end
end,
}),OF.lang.fill("one of the @, and never the one already on",
G.count()))
if G.room_any()then
rows[#rows+1]=panel.with_help(
panel.gated_row(az,
OF.lang.t("Take the lobby's hats off everybody"),
255,200,120,function()
OF.util.report(G.clear_room())
end),
OF.lang.t("everybody following the lobby is bare-headed again"))
end
for _,group in ipairs(G.GROUPS)do
rows[#rows+1]=panel.with_help(
panel.with_right(
panel.row(group.name.."...",255,255,255,function()
panel.hatGroup=group.key
panel.go("hatset")
end),
tostring(#group.items)),
group.blurb)
end
rows[#rows+1]=panel.back_row("fun")
return rows
end
hook_event(HOOK_ON_MODS_LOADED,function()
local panel=OF.panel
if panel==nil or type(panel.PAGES)~="table"then return end
if panel.PAGES.hats==nil then
panel.PAGES.hats={
title="Hats",tab="room",up="shapes",fold=false,
build=function()return G.build_page(panel)end,
}
end
if panel.PAGES.hatset==nil then
panel.PAGES.hatset={
title="Pick a hat",tab="room",up="hats",
build=function()return G.build_group_page(panel)end,
}
end
end,{group="FREE"})
function G.build_group_page(panel)
local group=G.group_of(panel.hatGroup)or G.GROUPS[1]
local rows={}
if group==nil then
rows[#rows+1]=panel.label_row(OF.lang.t("This build has no hats to offer."))
rows[#rows+1]=panel.back_row("hats")
return rows
end
rows[#rows+1]=panel.with_help(
panel.label_row(OF.lang.fill("@ - @",group.name,group.blurb)),
OF.lang.t("left box the lobby, right box you - and yours wins"))
local full=G.free_slot(0)==nil
for _,cs in ipairs(group.items)do
local room=G.room_on(cs.key)
local c5=G.mine_state(0,cs.key)
local built=panel.two_box({
lobbyOn=room,
mineBox=panel.mine_shown(c5,room),
name=cs.name,
lobbyNeed=az,
mineNeed=aJ,
r=255,g=255,b=255,
onLobby=function()OF.util.report(G.press_room(cs.key))end,
onMine=function()bQ(cs.key)end,
})
local d2=panel.mine_marked(c5)
rows[#rows+1]=panel.with_help(
panel.level_right(built,d2,OF.lang.t("(yours)")),
(c5==true)and OF.lang.t("Z takes it back off again")
or(full and OF.lang.t("two is the most one head holds, so "
.."this replaces the top one")
or OF.lang.t("the whole lobby with A, your own head with Z")))
end
rows[#rows+1]=panel.back_row("hats")
return rows
end
