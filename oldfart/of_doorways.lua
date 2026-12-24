local bI=OF.bind("get_global_timer",0)
OF=OF or{}
OF.doorways=OF.doorways or{}
local G=OF.doorways
G.KEY="ofDoors"
local aH="ofDoorMine"G.MINE_KEY=aH
local ck="doorways"
local aP="doorwayrooms"
local bD="doorwaysOpen"
local N=50
G.MAX=4
G.MINE_MAX=2
local bf={{r=120,g=190,b=255},{r=255,g=170,b=90},{r=150,g=255,b=150},{r=235,g=140,b=255},}
local bg={{r=255,g=235,b=110},{r=240,g=240,b=240},}
local b9={{name="you stop at the far end"},{name="half your speed comes with you",carry=0.5},{name="all of your speed comes with you",carry=1},{name="your speed and your fall, both",carry=1,fall=true},{name="you come out twice as fast",carry=2,fall=true},{name="faster every trip",carry=1,fall=true,chain=0.4},{name="it reverses - you come out backwards",carry=-1},}
local R=96
local d0=90
local dC=3
local da={{name="at your feet"},{name="a short throw",units=1200},{name="across the room",units=4000},{name="as far as you can see",units=12000},}
local db={{name="narrow",units=90},{name="a doorway",units=150},{name="wide",units=240},{name="a gate",units=360},}
local dc={{name="off - the menu and chat only"},{name="the Warp gun is a Powerups row"},}
local dD={{name="the way you were looking"},{name="the way you are moving",along="speed"},{name="along the doorway",along="out"},{name="back the way you came",along="back"},}
local dd={{name="the ring and its name",column=true,label=true},{name="the ring, no name",column=true},{name="the name only",label=true},{name="hidden - the host only",hostOnly=true},{name="who is on the other side",column=true,label=true,watch=true},}G.LADDERS={{key="carried",name="What your speed does",help="what you carry in is what you carry out, or none of it",steps=b9,plain=4},{key="reach",name="How far you can place one",help="the menu rows only - the gun's own cursor has no end",steps=da,plain=1},{key="width",name="How wide an opening is",help="a gate nobody can miss, or a slot you have to aim at",steps=db,plain=2},{key="chord",name="Drawing the gun",help="retired - the Warp gun is a Powerups row",steps=dc,plain=2,retired=true},{key="facing",name="Which way you face",help="your speed turns with you, so a doorway can bend a run",steps=dD,plain=1},{key="sight",name="What a doorway shows",help="all the way down to one only the host can see",steps=dd,plain=1},}G.BY_KEY={}for _,d1 in ipairs(G.LADDERS)do
G.BY_KEY[d1.key]=d1
end
function G.width()
local cB=G.BY_KEY.width
local step=cB.steps[G.step("width")]or cB.steps[cB.plain]return step.units
end
function G.look()
local bh=G.BY_KEY.sight
local step=bh.steps[G.step("sight")]or bh.steps[bh.plain]if step.hostOnly then
if not OF.util.is_host()then return nil end
return bh.steps[bh.plain]end
return step
end
function G.own_look()
local bi=G.BY_KEY.sight
local step=bi.steps[G.step("sight")]or bi.steps[bi.plain]if step.hostOnly then return bi.steps[bi.plain]end
return step
end
local fY=60
local fZ=200
local function dE()return G.width()*3
end
local J=160
G.CEIL_PROBE=80
G.FLOOR_SNAP=100
local aw=-10000
G.NAME_MAX=10
local bu="~"
local T=";"
local hN="/"
local cC="."G.FAR_ACT_MOST=6
function G.is_far(pair)if pair==nil or pair.level2==nil or pair.area2==nil then return false end
return pair.level2~=pair.level or pair.area2~=pair.area
end
G.cross=G.is_far
local function cl(which)if which==2 or which=="b"then return 2 end
return 1
end
function G.end_room(pair,which)if pair==nil then return nil end
if cl(which)==2 then
return pair.level2 or pair.level,pair.area2 or pair.area,pair.act2 or 0,pair.yaw2
end
return pair.level,pair.area,pair.act1 or 0,pair.yaw1
end
function G.end_pos(pair,which)if pair==nil then return nil end
if cl(which)==2 then return pair.bx,pair.by,pair.bz end
return pair.ax,pair.ay,pair.az
end
function G.end_here(pair,which)
local gg=gNetworkPlayers[0]if gg==nil or pair==nil then return false end
local level,area=G.end_room(pair,which)return gg.currLevelNum==level and gg.currAreaIndex==area
end
local ca="ofDoorsFar"G.FAR_KEY=ca
local bj="doorwaysFar"
function G.far_on()return gGlobalSyncTable[ca]~=false
end
local function ey(yaw)if type(yaw)~="number"then return nil end
return math.floor(((yaw%65536)+128)/256)%256
end
local function aA(cD)cD=math.floor(tonumber(cD)or 0)if cD<0 then cD=0 end
if cD>G.FAR_ACT_MOST then cD=G.FAR_ACT_MOST end
return cD
end
local function cm(area,eV,yaw)
local text=string.format("%.0f",area)eV=aA(eV)
local step=ey(yaw)if eV~=0 or step~=nil then
text=text..cC..string.format("%.0f",eV)end
if step~=nil then text=text..cC..string.format("%.0f",step)end
return text
end
local bP=0x8000
local dF=0x7FFF
local function whole(value,low,high)if type(value)~="number"or value~=value then return nil end
if value<low or value>high then return nil end
return math.tointeger(value)end
local function ai(value)return type(value)=="number"and value>=-bP and value<=bP
end
local function a_(text)
local level=whole(tonumber(text),1,dF)if level==nil then return nil end
if level>=(LEVEL_COUNT or 39)and level<N then return nil end
return level
end
local function cn(text)return whole(tonumber(text),0,(MAX_AREAS or 16)-1)end
local function cE(token)
local parts={}for piece in string.gmatch(token..cC,"([^"..cC.."]*)%"..cC)do
parts[#parts+1]=piece
end
local area=cn(parts[1])if area==nil or#parts>3 then return nil end
local fC=0
if parts[2]~=nil then
fC=tonumber(parts[2])if fC==nil then return nil end
end
local yaw=nil
if parts[3]~=nil then
local step=whole(tonumber(parts[3]),0,255)if step==nil then return nil end
yaw=step*256
end
return area,aA(fC),yaw
end
local function dG(a0,bk)if type(a0)~="string"or type(bk)~="string"then return nil end
local la,lb=string.match(a0,"^([^/]*)/([^/]*)$")
local gh,hj=string.match(bk,"^([^/]*)/([^/]*)$")if la==nil and gh==nil then
local level,area=a_(a0),cn(bk)if level==nil or area==nil then return nil end
return{level=level,area=area,level2=level,area2=area,act1=0,act2=0}end
if la==nil or gh==nil then return nil end
local level,d2=a_(la),a_(lb)if level==nil or d2==nil then return nil end
local area,gi,gj=cE(gh)
local eW,gk,gl=cE(hj)if area==nil or eW==nil then return nil end
return{level=level,area=area,level2=d2,area2=eW,act1=gi,act2=gk,yaw1=gj,yaw2=gl}end
local de={"index","mine","yours","owner","level","area","level2","area2","act1","act2","yaw1","yaw2","far","ax","ay","az","bx","by","bz"}
local function aB(pair,name)
local out={name=name or pair.name}for _,field in ipairs(de)do out[field]=pair[field]end
return out
end
local function bJ(pair)
local a1=string.format("%.0f",pair.level)
local co=string.format("%.0f",pair.area)if G.is_far(pair)then
a1=a1.."/"..string.format("%.0f",pair.level2)co=cm(pair.area,pair.act1,pair.yaw1).."/"..cm(pair.area2,pair.act2,pair.yaw2)end
return table.concat({a1,co,string.format("%.0f",pair.ax),string.format("%.0f",pair.ay),string.format("%.0f",pair.az),string.format("%.0f",pair.bx),string.format("%.0f",pair.by),string.format("%.0f",pair.bz),pair.name,},bu)end
local function a2(text)if type(text)~="string"or text==""then return nil end
local fields={}
local rest=text
for _=1,8 do
local at=string.find(rest,bu,1,true)if at==nil then return nil end
table.insert(fields,string.sub(rest,1,at-1))rest=string.sub(rest,at+1)end
local rooms=dG(fields[1],fields[2])if rooms==nil then return nil end
local pair={level=rooms.level,area=rooms.area,level2=rooms.level2,area2=rooms.area2,act1=rooms.act1,act2=rooms.act2,yaw1=rooms.yaw1,yaw2=rooms.yaw2,ax=tonumber(fields[3]),ay=tonumber(fields[4]),az=tonumber(fields[5]),bx=tonumber(fields[6]),by=tonumber(fields[7]),bz=tonumber(fields[8]),name=rest,}if pair.level==nil or pair.area==nil or pair.name==""then return nil end
if not(ai(pair.ax)and ai(pair.ay)and ai(pair.az))then return nil end
if not(ai(pair.bx)and ai(pair.by)and ai(pair.bz))then return nil end
pair.far=G.is_far(pair)return pair
end
local function a3(f_,list,steps)steps=steps or G.steps()
local header={f_ and"1"or"0"}for _,d3 in ipairs(G.LADDERS)do
header[#header+1]=string.format("%.0f",steps[d3.key]or d3.plain)end
local parts={table.concat(header,bu)}for _,pair in ipairs(list)do table.insert(parts,bJ(pair))end
return table.concat(parts,T)end
function G.header_width()return 1+#G.LADDERS*2
end
local function cp(list)
local parts={}for _,pair in ipairs(list)do parts[#parts+1]=bJ(pair)end
return table.concat(parts,T)end
local function bd(level)if type(level)~="number"or level<N then return""end
local fD=OF.util.optional("smlua_level_util_get_info",nil,level)if fD==nil then return""end
local short=tostring(fD.shortName or"")if string.find(short,T,1,true)~=nil then return""end
if string.find(short,"|",1,true)~=nil then return""end
return short
end
local function bl(short)if short==nil or short==""then return nil end
local fE=OF.util.optional("smlua_level_util_get_info_from_short_name",nil,short)if fE==nil then return nil end
local found=tonumber(fE.levelNum)if found==nil or found<N then return nil end
return math.floor(found)end
G.lost=0
function G.restore(cF,rooms)G.lost=0
if type(cF)~="string"or cF==""then return""end
local bn={}for piece in string.gmatch(tostring(rooms or"")..T,"([^"..T.."]*)"..T)do
bn[#bn+1]=piece
end
local parts,index={},0
for piece in string.gmatch(cF..T,"([^"..T.."]*)"..T)do
if#parts==0 then
parts[1]=piece
else
index=index+1
local pair=a2(piece)if pair==nil then
G.lost=G.lost+1
elseif pair.level<N
and pair.level2<N then
parts[#parts+1]=piece
else
local cG,d4=string.match(bn[index]or"","^([^|]*)|(.*)$")if cG==nil then cG,d4=bn[index],bn[index]end
local level,bo=pair.level,pair.level2
local same=pair.level2==pair.level
if level>=N then level=bl(cG)end
if same then
bo=level
elseif bo>=N then
bo=bl(d4)end
if level==nil or bo==nil then
G.lost=G.lost+1
else
pair.level,pair.level2=level,bo
parts[#parts+1]=bJ(pair)end
end
end
end
local cH=table.concat(parts,T)while#parts>1 and#cH>OF.util.publish_limit()do
table.remove(parts)G.lost=G.lost+1
cH=table.concat(parts,T)end
return cH
end
local a4=nil
local aj={}
local aQ=true
local az={}
local function df(piece)
local fields={}for part in string.gmatch(piece..bu,"([^"..bu.."]*)"..bu)do
fields[#fields+1]=part
end
aQ=(fields[1]or"1")~="0"for index,cI in ipairs(G.LADDERS)do
local want=tonumber(fields[index+1])if type(want)~="number"or want<1 or want>#cI.steps then
want=cI.plain
end
az[cI.key]=math.floor(want)end
end
local function parse()
local aU=gGlobalSyncTable[G.KEY]if type(aU)~="string"then aU=""end
if aU==a4 then return end
a4=aU
G.listVersion=(G.listVersion or 0)+1
aj={}aQ=true
for _,d5 in ipairs(G.LADDERS)do
az[d5.key]=d5.plain
end
if aU==""then return end
local first=true
for piece in string.gmatch(aU..T,"([^"..T.."]*)"..T)do
if first then
df(piece)first=false
else
local pair=a2(piece)if pair~=nil and#aj<G.MAX then
pair.index=#aj+1
table.insert(aj,pair)end
end
end
end
local function rows()parse()return aj
end
function G.list()parse()
local out={}for index,pair in ipairs(aj)do
out[index]=aB(pair)end
return out
end
local ak={}
local al={}
local aC={}
local function d6(name)
local text=OF.util.plain(name)if type(text)~="string"then return""end
if#text>G.NAME_MAX then text=string.sub(text,1,G.NAME_MAX)end
return text
end
local function cb(d7,bQ)
local out={}if d7==""then return out end
for piece in string.gmatch(d7..T,"([^"..T.."]*)"..T)do
local pair=a2(piece)if pair~=nil then
local name=d6(pair.name)if name==""then pair=nil else pair=aB(pair,name)end
end
if pair~=nil and#out<G.MINE_MAX then
pair.index=#out+1
pair.mine=true
pair.owner=bQ
pair.yours=(bQ==0)table.insert(out,pair)end
end
return out
end
local ez={}
local fa={}
function G.seat_may_own(index)if G.held_for_round()then return true end
if index==0 then
return G.warp_in_hand()or OF.perms.can("doorway_own")end
if OF.perms.tier(index)>=OF.perms.required("doorway_own",index)then return true end
if OF.util.asks(OF.cheats,"worn_set")then
local gb=OF.cheats.worn_set(index)if gb~=nil and gb.warpgun~=nil then return true end
end
return OF.util.asks(OF.cheats,"room_on")and OF.cheats.room_on("warpgun")==true
end
G.LICENCE_EVERY=30
local bE,cq,bp={},{},nil
local function a5()
local changed=false
local dH=ez
for index in pairs(dH)do dH[index]=nil end
local now=bI()or 0
local eA=bp~=now
bp=now
for _,entry in ipairs(OF.util.connected_players())do
local index=entry.localIndex
dH[index]=true
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[index]or nil
local ao=row~=nil and row[aH]or nil
if type(ao)~="string"then ao=""end
if index~=0 and ao~=""then
local f0=ao~=bE[index]or(eA and(now+index)%G.LICENCE_EVERY==0)if f0 then
bE[index]=ao
cq[index]=G.seat_may_own(index)end
if not cq[index]then ao=""end
end
if ao~=ak[index]then
ak[index]=ao
al[index]=cb(ao,index)changed=true
end
end
for index in pairs(ak)do
if not dH[index]then
ak[index]=nil
al[index]=nil
changed=true
end
end
if not changed then return end
G.listVersion=(G.listVersion or 0)+1
aC={}for index=0,MAX_PLAYERS-1 do
local list=al[index]if list~=nil then
for _,pair in ipairs(list)do
table.insert(aC,pair)end
end
end
end
local function bK()a5()return aC
end
local function fc()a5()return al[0]or fa
end
function G.own_list()
local out={}for index,pair in ipairs(fc())do
out[index]=aB(pair)out[index].mine,out[index].yours=true,true
end
return out
end
function G.all_own_list()
local out={}for index,pair in ipairs(bK())do
out[index]=aB(pair)out[index].mine=true
end
return out
end
function G.armed()parse()return aQ
end
function G.step(key)parse()
local d8=G.BY_KEY[key]if d8==nil then return 1 end
return az[key]or d8.plain
end
function G.steps()parse()
local out={}for _,cJ in ipairs(G.LADDERS)do
out[cJ.key]=az[cJ.key]or cJ.plain
end
return out
end
function G.step_name(key)
local bR=G.BY_KEY[key]if bR==nil then return""end
local step=bR.steps[G.step(key)]or bR.steps[bR.plain]return step.name
end
function G.held_for_round()return not OF.groups.free_here()end
function G.live()return G.armed()and not G.held_for_round()end
function G.colour(index)
local entry=bf[((math.floor(index or 1)-1)%#bf)+1]return entry.r,entry.g,entry.b
end
function G.own_colour(index)
local entry=bg[((math.floor(index or 1)-1)%#bg)+1]return entry.r,entry.g,entry.b
end
function G.pair_colour(pair)if pair==nil then return 255,255,255 end
if pair.mine then return G.own_colour(pair.index)end
return G.colour(pair.index)end
function G.find_own(name)
local bS=string.lower(tostring(name or""))if bS==""then return nil end
for _,pair in ipairs(G.own_list())do
if string.lower(pair.name)==bS then return pair end
end
for _,pair in ipairs(G.own_list())do
if string.sub(string.lower(pair.name),1,#bS)==bS then return pair end
end
return nil
end
function G.find(name)
local bT=string.lower(tostring(name or""))if bT==""then return nil end
for _,pair in ipairs(G.list())do
if string.lower(pair.name)==bT then return pair end
end
for _,pair in ipairs(G.list())do
if string.sub(string.lower(pair.name),1,#bT)==bT then return pair end
end
return nil
end
function G.place_of(pair)if pair==nil then return""end
local text=OF.util.level_name(pair.level,pair.area)if G.is_far(pair)then
text=text.." -> "..OF.util.level_name(pair.level2,pair.area2)end
return text
end
function G.is_here(pair)return G.end_here(pair,1)or G.end_here(pair,2)end
function G.far_count(pair,which)
local level,area=G.end_room(pair,which)if level==nil then return 0 end
local count=0
for i=0,MAX_PLAYERS-1 do
local f1=gNetworkPlayers[i]if f1~=nil and f1.connected and f1.currLevelNum==level
and f1.currAreaIndex==area then
count=count+1
end
end
return count
end
function G.beyond(pair,x,y,z)if pair==nil then return 0 end
local hk=(x-pair.ax)^2+(y-pair.ay)^2+(z-pair.az)^2
local hl=(x-pair.bx)^2+(y-pair.by)^2+(z-pair.bz)^2
local gI,gJ,gK=pair.bx,pair.by,pair.bz
if hk>hl then gI,gJ,gK=pair.ax,pair.ay,pair.az end
local dI=G.width()if type(dI)~="number"then return 0 end
local me=gNetworkPlayers[0]if me==nil then return 0 end
local count=0
for i=0,MAX_PLAYERS-1 do
local f2=gNetworkPlayers[i]
local m=gMarioStates[i]if f2~=nil and m~=nil and m.pos~=nil and f2.connected
and f2.currLevelNum==pair.level
and f2.currAreaIndex==pair.area
and OF.groups.seen_here(i)then
local ox,oy,oz=m.pos.x-gI,m.pos.y-gJ,m.pos.z-gK
if(ox*ox+oy*oy+oz*oz)<=dI*dI then
count=count+1
end
end
end
return count
end
function G.describe(pair)if pair==nil then return""end
local text=G.place_of(pair)if G.is_here(pair)then
text=text..", "..OF.lang.t("in this level")end
return text
end
function G.may_change()if not OF.perms.can("waypoint_save")then
return false,"Your rank cannot do that.","waypoint_save"end
if not OF.util.is_host()then
return false,"Only the host can change the doorways."end
return true
end
function G.may_change_own()if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(0)then
return false,"Not while you are held."end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)then
return false,"Not while you are watching somebody."end
if G.warp_in_hand()then return true end
if not OF.perms.can("doorway_own")then
return false,"Your rank cannot place doorways of your own.","doorway_own"end
return true
end
function G.warp_in_hand()return OF.util.asks(OF.cheats,"is_on")and OF.cheats.is_on("warpgun")==true
end
function G.survey()if G.may_change()then return"room"end
local ok,why,fd=G.may_change_own()if ok then return"mine"end
return nil,why,fd
end
local function d9(pair)if G.held_for_round()then
return false,"Not while a round is running."end
if pair~=nil and pair.mine and pair.yours then
if not OF.perms.can("doorway_own")then
return false,"Your rank cannot use doorways of your own."end
return true
end
local tier=OF.util.asks(OF.perms,"my_tier")and OF.perms.my_tier()or nil
if type(tier)=="number"and OF.TIER~=nil and tier<(OF.TIER.NORMAL or 10)then
return false,"Your rank cannot use doorways."end
return true
end
local function am(f3,list,steps)
local ea=a3(f3,list,steps)
OF.util.publish(G.KEY,ea)
OF.util.store(ck,ea)
local cK,any={},false
for _,pair in ipairs(list)do
local short=bd(pair.level)if G.is_far(pair)then
local other=bd(pair.level2)if short~=""or other~=""then short=short.."|"..other end
end
if short~=""then any=true end
cK[#cK+1]=short
end
if any then
OF.util.store(aP,table.concat(cK,T))else
OF.util.clear(aP)end
end
local function ap(list)return OF.util.publish_row(0,aH,cp(list))end
local function ae(which)if which=="mine"then return G.own_list()end
return G.list()end
local function bU(which)if which=="mine"then return G.MINE_MAX end
return G.MAX
end
local function aR(which,list)
local cL
if which=="mine"then
cL=cp(list)else
cL=a3(G.armed(),list)end
return#cL<=OF.util.publish_limit()end
local function ax(which,list)if which=="mine"then return ap(list)end
return am(G.armed(),list)end
local function aM(which)if which=="mine"then
return"You already have as many doorways of your own as you can carry."end
return"This level already has as many doorways as it can hold."end
function G.reset_options()if not OF.util.is_host()then return false end
local steps,moved=G.steps(),false
for _,bV in ipairs(G.LADDERS)do
if steps[bV.key]~=bV.plain then moved=true end
steps[bV.key]=bV.plain
end
if moved then am(G.armed(),G.list(),steps)end
if not G.far_on()then
OF.util.publish(ca,true)
OF.util.store(bj,"1")moved=true
end
return moved
end
function G.set_step(key,want)
local ok,why,fe=G.may_change()if not ok then return false,why,fe end
local cM=G.BY_KEY[key]if cM==nil then return false,"There is no such doorway setting."end
want=math.floor(tonumber(want)or 0)if want<1 then want=1 end
if want>#cM.steps then want=#cM.steps end
local steps=G.steps()steps[key]=want
am(G.armed(),G.list(),steps)return true
end
function G.next_step(key)
local eb=G.BY_KEY[key]if eb==nil then return false,"There is no such doorway setting."end
local want=G.step(key)+1
if want>#eb.steps then want=1 end
return G.set_step(key,want)end
G.pending=nil
local function aD(name)
local text=OF.util.plain(tostring(name or""))text=string.gsub(text,"%"..T,",")text=string.match(text,"^%s*(.-)%s*$")or""if#text>G.NAME_MAX then
text=string.sub(text,1,G.NAME_MAX)end
return text
end
function G.suggested_name(which)
local gL=gNetworkPlayers[0]
local number=#ae(which or G.survey()or"room")+1
local room=aD(gL~=nil and OF.util.level_name(gL.currLevelNum)or"")
local dJ=" "..number
if room==""then return"Door"..dJ end
if#room+#dJ>G.NAME_MAX then
room=string.sub(room,1,math.max(1,G.NAME_MAX-#dJ))end
return room..dJ
end
G.END_LIFT_MAX=1000
function G.hangs_high(x,y,z)
local floor=OF.util.optional("find_floor_height",nil,x,y+J,z)if type(floor)~="number"or floor<=aw then return false end
return y-floor>G.END_LIFT_MAX
end
function G.landing(x,y,z)
local floor=OF.util.optional("find_floor_height",nil,x,y+J,z)if type(floor)~="number"or floor<=aw then
return nil,"That doorway has no floor at the other end."end
local bW=y
if bW<floor then bW=floor end
local dK=OF.util.optional("find_ceil_height",nil,x,floor+G.CEIL_PROBE,z)if type(dK)=="number"then
if dK-floor<J then
return nil,"That doorway comes out inside a wall."end
if bW>dK-J then bW=dK-J end
end
return bW
end
local function bq(which,eB,x,y,z)
local gc=dE()
local ec={}for _,pair in ipairs(G.all_own_list())do
if not pair.yours then table.insert(ec,pair)end
end
local ff={{"room",G.list()},{"mine",G.own_list()},{"others",ec}}for _,entry in ipairs(ff)do
for _,pair in ipairs(entry[2])do
if not(entry[1]==which and pair.name==eB)then
for ed=1,2 do
if G.end_here(pair,ed)then
local hm,hn,ho=G.end_pos(pair,ed)
local dx,dy,dz=x-hm,y-hn,z-ho
if dx*dx+dy*dy+dz*dz<gc*gc then return true end
end
end
end
end
end
return false
end
local function cc()if OF.util.asks(OF.venues,"selecting")then return true end
if OF.util.asks(OF.music,"star_select_up")and OF.music.star_select_up()then
return true
end
return false
end
local cr={}
function G.entry_known(level,area)if type(level)~="number"or type(area)~="number"then return nil end
return cr[string.format("%.0f:%.0f",level,area)]end
function G.far_why_here()
local np=gNetworkPlayers[0]if np==nil then return"Nothing to place from here."end
if cc()then return"Not while a star select is open."end
if LEVEL_ENDING~=nil and np.currLevelNum==LEVEL_ENDING then
return"No way into this part of the level from another level."end
if OF.groups.private_act(np.currActNum)then
return"Not in a round's own copy of a level."end
if OF.util.asks(OF.net,"entrance_into_here")then
local open=OF.net.entrance_into_here(np.currLevelNum,np.currAreaIndex)==true
cr[string.format("%.0f:%.0f",np.currLevelNum,np.currAreaIndex)]=open
if not open then
return"No way into this part of the level from another level."end
end
return nil
end
local function eC(m)
local cN=gLakituState
if cN~=nil and cN.pos~=nil and cN.focus~=nil then
local dx,dz=cN.focus.x-cN.pos.x,cN.focus.z-cN.pos.z
if dx*dx+dz*dz>=1 then return atan2s(dz,dx)end
end
if m~=nil and m.faceAngle~=nil then return m.faceAngle.y end
return nil
end
local function aI(m,gm,x,y,z)return{level=gm.currLevelNum,area=gm.currAreaIndex,act=aA(gm.currActNum),yaw=eC(m),x=x,y=y,z=z,farWhy=G.far_why_here()}end
local function fF(pair,which)
local level,area,gM,yaw=G.end_room(pair,which)
local x,y,z=G.end_pos(pair,which)return{level=level,area=area,act=gM,yaw=yaw,x=x,y=y,z=z}end
local function aJ(one,two)if not G.far_on()then
return"Doorways between levels are switched off, so both ends have to be in the same level."end
if G.held_for_round()then return"Not while a round is running."end
for _,dL in ipairs({one,two})do
if dL.farWhy~=nil then return dL.farWhy end
if G.entry_known(dL.level,dL.area)==false then
return"No way into that part of the level from another level."end
end
return nil
end
local function join(name,one,two)
local pair={name=name,level=one.level,area=one.area,level2=two.level,area2=two.area,ax=one.x,ay=one.y,az=one.z,bx=two.x,by=two.y,bz=two.z,act1=0,act2=0,far=false}if G.is_far(pair)then
pair.act1,pair.act2=aA(one.act),aA(two.act)pair.yaw1,pair.yaw2=one.yaw,two.yaw
pair.far=true
end
return pair
end
local function a6(half,gN)return half.level~=gN.currLevelNum or half.area~=gN.currAreaIndex
end
function G.place(name)
local which,why,fg=G.survey()if which==nil then return false,why,fg end
local m=gMarioStates[0]
local f4=gNetworkPlayers[0]if m==nil or f4==nil then return false,"Nothing to place from here."end
name=aD(name)if name==""then return false,"Give the doorway a name."end
local list=ae(which)
local a7=nil
for index,pair in ipairs(list)do
if pair.name==name then a7=index end
end
local aa=G.pending
if aa~=nil and(aa.name~=name or(aa.survey or"room")~=which)then
aa=nil
end
if aa==nil then
if a7==nil and#list>=bU(which)then
return false,aM(which)end
local _,dl=G.landing(m.pos.x,m.pos.y,m.pos.z)if dl~=nil then return false,dl end
if bq(which,name,m.pos.x,m.pos.y,m.pos.z)then
return false,"That is too close to a doorway already here."end
local first=aI(m,f4,m.pos.x,m.pos.y,m.pos.z)first.name,first.survey=name,which
G.pending=first
return true,"One end is down. Walk to the other and place it again."end
local here=aI(m,f4,m.pos.x,m.pos.y,m.pos.z)if a6(aa,f4)then
local ee=aJ(aa,here)if ee~=nil then return false,ee end
else
local dx=m.pos.x-aa.x
local dy=m.pos.y-aa.y
local dz=m.pos.z-aa.z
local gd=dE()if dx*dx+dy*dy+dz*dz<gd*gd then
return false,"Those two ends are too close together to be a doorway."end
end
local _,dm=G.landing(m.pos.x,m.pos.y,m.pos.z)if dm~=nil then return false,dm end
if bq(which,name,m.pos.x,m.pos.y,m.pos.z)then
return false,"That is too close to a doorway already here."end
local pair=join(name,aa,here)if a7~=nil then list[a7]=pair else table.insert(list,pair)end
if not aR(which,list)then
return false,"There is no room on the wire for another doorway."end
ax(which,list)G.pending=nil
return true,"The doorway is open."end
G.CEILING_NORMAL=-0.5
G.HANG_GAP=2
function G.aim_at(cO,br)
local m=gMarioStates[0]if m==nil or m.pos==nil then return nil,nil,nil,"Nothing to place from here."end
local eX=cO~=nil
if cO==nil then
local cP=G.BY_KEY.reach
local step=cP.steps[G.step("reach")]or cP.steps[cP.plain]cO=step.units
end
if cO==nil then return m.pos.x,m.pos.y,m.pos.z end
local aV=gLakituState
if type(br)=="table"and type(br[1])=="number"then
aV={pos={x=br[1],y=br[2],z=br[3]},focus={x=br[1]+br[4],y=br[2]+br[5],z=br[3]+br[6]}}end
if aV==nil or aV.pos==nil or aV.focus==nil then
if eX then return nil,nil,nil,"There is no camera to aim along."end
return m.pos.x,m.pos.y,m.pos.z
end
local dx=aV.focus.x-aV.pos.x
local dy=aV.focus.y-aV.pos.y
local dz=aV.focus.z-aV.pos.z
local length=math.sqrt(dx*dx+dy*dy+dz*dz)if length<1 then
if eX then return nil,nil,nil,"There is no camera to aim along."end
return m.pos.x,m.pos.y,m.pos.z
end
dx,dy,dz=dx/length,dy/length,dz/length
local cQ=OF.util.optional("collision_find_surface_on_ray",nil,aV.pos.x,aV.pos.y,aV.pos.z,dx*cO,dy*cO,dz*cO)if cQ==nil or cQ.surface==nil or cQ.hitPos==nil then
return nil,nil,nil,"Nothing in sight to put a doorway on."end
local hx,hy,hz=cQ.hitPos.x,cQ.hitPos.y,cQ.hitPos.z
local normal=cQ.surface.normal
local ny=normal~=nil and tonumber(normal.y)or 0
local cR=G.width()*0.5
if ny<G.CEILING_NORMAL then
local eD=math.sqrt(dx*dx+dz*dz)
local gO,gP=0,0
if eD>0.0001 then gO,gP=dx/eD*cR,dz/eD*cR end
return hx-gO,hy-J-G.HANG_GAP,hz-gP,nil,true
end
local x=hx-dx*cR
local y=hy-dy*cR
local z=hz-dz*cR
local floor=OF.util.optional("find_floor_height",nil,x,y+J,z)if type(floor)=="number"and floor>aw and y-floor<J then
y=floor
end
return x,y,z
end
G.hand=nil
function G.hand_name(which)which=which or G.survey()or"room"
local list=ae(which)
local wanted=G.hand
if wanted~=nil then
if G.pending~=nil and G.pending.name==wanted
and(G.pending.survey or"room")==which then
return wanted
end
for _,pair in ipairs(list)do
if pair.name==wanted and G.is_here(pair)then return wanted end
end
G.hand=nil
end
if G.pending~=nil and(G.pending.survey or"room")==which then
return G.pending.name
end
for _,pair in ipairs(list)do
if G.is_here(pair)then return pair.name end
end
return G.suggested_name(which)end
function G.step_hand()
local which=G.survey()or"room"
local here={}for _,pair in ipairs(ae(which))do
if G.is_here(pair)then here[#here+1]=pair.name end
end
if#here==0 then return false end
local now=G.hand_name(which)for index,name in ipairs(here)do
if name==now then
G.hand=here[index+1]return true
end
end
G.hand=here[1]return true
end
function G.put_end(which,name,gQ,gR)
local survey,why,fh=G.survey()if survey==nil then return false,why,fh end
local m=gMarioStates[0]
local fi=gNetworkPlayers[0]if m==nil or fi==nil then return false,"Nothing to place from here."end
if which~="a"and which~="b"then which="a"end
name=aD(name or"")if name==""then name=G.hand_name(survey)end
if name==""then return false,"Give the doorway a name."end
local x,y,z,fG=G.aim_at(gQ,gR)if x==nil then return false,fG or"Nothing in sight to put a doorway on."end
local eY,fj=G.landing(x,y,z)if eY==nil then return false,fj end
y=eY
local list=ae(survey)
local a8=nil
for index,pair in ipairs(list)do
if pair.name==name then a8=index end
end
if bq(survey,name,x,y,z)then
return false,"That is too close to a doorway already here."end
local eZ=dE()if a8~=nil then
local pair=list[a8]
local here=aI(m,fi,x,y,z)
local kept=fF(pair,(which=="a")and 2 or 1)if a6(kept,fi)then
local ef=aJ(kept,here)if ef~=nil then return false,ef end
else
local dx,dy,dz=x-kept.x,y-kept.y,z-kept.z
if dx*dx+dy*dy+dz*dz<eZ*eZ then
return false,"Those two ends are too close together to be a doorway."end
end
local moved
if which=="a"then
moved=join(pair.name,here,kept)else
moved=join(pair.name,kept,here)end
list[a8]=moved
if not aR(survey,list)then
return false,"There is no room on the wire to move that end."end
ax(survey,list)G.hand=name
if G.hangs_high(x,y,z)then
return true,"That end has moved. It hangs high: the way out is a drop."end
return true,"That end has moved."end
local half=G.pending
if half~=nil and(half.name~=name or(half.survey or"room")~=survey)then
half=nil
end
local cs=nil
if half~=nil then cs=half.which or"a"end
if half==nil or cs==which then
if#list>=bU(survey)then
return false,aM(survey)end
local first=aI(m,fi,x,y,z)first.name,first.which,first.survey=name,which,survey
G.pending=first
G.hand=name
if G.hangs_high(x,y,z)then
return true,"One end is down, high over the ground. Put the other one down to open it."end
return true,"One end is down. Put the other one down to open it."end
local here=aI(m,fi,x,y,z)if a6(half,fi)then
local eg=aJ(half,here)if eg~=nil then return false,eg end
else
local dx,dy,dz=x-half.x,y-half.y,z-half.z
if dx*dx+dy*dy+dz*dz<eZ*eZ then
return false,"Those two ends are too close together to be a doorway."end
end
local pair
if which=="a"then pair=join(name,here,half)else pair=join(name,half,here)end
list[#list+1]=pair
if not aR(survey,list)then
return false,"There is no room on the wire for another doorway."end
ax(survey,list)G.pending=nil
G.hand=name
if G.hangs_high(x,y,z)then
return true,"The doorway is open. This end hangs high: the way out is a drop."end
return true,"The doorway is open."end
function G.remove(name)
local ok,why,fk=G.may_change()if not ok then return false,why,fk end
local wanted=G.find(name)if wanted==nil then return false,"There is no doorway by that name."end
local kept={}for _,pair in ipairs(G.list())do
if pair.name~=wanted.name then table.insert(kept,pair)end
end
am(G.armed(),kept)if G.pending~=nil and G.pending.name==wanted.name
and(G.pending.survey or"room")=="room"then
G.pending=nil
end
return true
end
function G.remove_own(name)
local ok,why,fl=G.may_change_own()if not ok then return false,why,fl end
local wanted=G.find_own(name)if wanted==nil then return false,"You have no doorway by that name."end
local kept={}for _,pair in ipairs(G.own_list())do
if pair.name~=wanted.name then table.insert(kept,pair)end
end
ap(kept)if G.pending~=nil and G.pending.name==wanted.name
and G.pending.survey=="mine"then
G.pending=nil
end
return true
end
function G.clear_own()
local ok,why,fm=G.may_change_own()if not ok then return false,why,fm end
ap({})if G.pending~=nil and G.pending.survey=="mine"then
G.pending=nil
end
return true
end
function G.rename(from,to)
local ok,why,fo=G.may_change()if not ok then return false,why,fo end
to=aD(to)if to==""then return false,"Give the doorway a name."end
local wanted=G.find(from)if wanted==nil then
local half=G.pending
if half==nil
or string.lower(half.name)~=string.lower(tostring(from or""))then
return false,"There is no doorway by that name."end
for _,pair in ipairs(G.list())do
if pair.name==to then
return false,"There is already a doorway called that."end
end
G.pending={name=to,level=half.level,area=half.area,x=half.x,y=half.y,z=half.z,which=half.which,survey=half.survey,act=half.act,yaw=half.yaw,farWhy=half.farWhy}if G.hand==half.name then G.hand=to end
OF.actionlog.by_hand(OF.util.presser(0),
OF.lang.fill("renamed a doorway: @",to),half.name,to)return true,OF.lang.fill("That doorway is called @ now.",to)end
local list=G.list()for _,pair in ipairs(list)do
if pair.name==to and pair.index~=wanted.index then
return false,"There is already a doorway called that."end
end
local edited={}for _,pair in ipairs(list)do
if pair.index==wanted.index then
table.insert(edited,aB(pair,to))else
table.insert(edited,pair)end
end
if#a3(G.armed(),edited)>OF.util.publish_limit()then
return false,"There is no room on the wire for a name that long."end
am(G.armed(),edited)
local half=G.pending
if half~=nil and half.name==wanted.name then
G.pending={name=to,level=half.level,area=half.area,x=half.x,y=half.y,z=half.z,which=half.which,survey=half.survey,act=half.act,yaw=half.yaw,farWhy=half.farWhy}end
if G.hand==wanted.name then G.hand=to end
OF.actionlog.by_hand(OF.util.presser(0),
OF.lang.fill("renamed a doorway: @",to),wanted.name,to)return true,OF.lang.fill("That doorway is called @ now.",to)end
function G.clear()
local ok,why,fp=G.may_change()if not ok then return false,why,fp end
am(G.armed(),{})G.pending=nil
return true
end
function G.set_armed(value)
local ok,why,fq=G.may_change()if not ok then return false,why,fq end
am(value==true,G.list())if OF.util.is_host()then OF.util.store(bD,value==true and"1"or"0")end
return true
end
function G.set_far(value)
local ok,why,fs=G.may_change()if not ok then return false,why,fs end
value=value==true
OF.util.publish("ofDoorsFar",value)
OF.util.store(bj,value and"1"or"0")return true,value and"Doorways between levels are on."or"Doorways between levels are off."end
function G.cancel()if G.pending==nil then return false,"There is no half-placed doorway."end
G.pending=nil
return true,"The half-placed doorway is gone."end
function G.own_anywhere()if gPlayerSyncTable==nil then return false end
for _,entry in ipairs(OF.util.connected_players())do
local row=gPlayerSyncTable[entry.localIndex]
local eh=row~=nil and row[aH]or nil
if type(eh)=="string"and eh~=""then return true end
end
return false
end
function G.put_armed(value)if not OF.util.is_host()then return false end
value=value==true
if#G.list()==0 and not G.own_anywhere()then return false end
if G.armed()==value then return false end
am(value,G.list())return true
end
local O={}
local P={}
local bF=-1
local ct={}
local function X(ge)for key in pairs(ge)do ge[key]=nil end
end
local ab=0
local aW=nil
local a9=nil
local aK=nil
local dM=ACT_FLAG_INTANGIBLE or 0x00001000
local function gn(m)if OF.util.has_flag(m.action or 0,dM)then return true end
if ACT_BUBBLED~=nil and m.action==ACT_BUBBLED then return true end
if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(0)then return true end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)then return true end
return false
end
local eE=37
local dn={0,80,160}
local function dg(x,y,z,hp,gS,hq,wide)
local dx,dz=x-hp,z-hq
wide=wide+eE
if dx*dx+dz*dz>wide*wide then return false end
local low,high=gS-fY,gS+fZ
for i=1,#dn do
local at=y+dn[i]if at>low and at<high then return true end
end
return false
end
local function dp(pair,which)
local level,area=G.end_room(pair,which)
local x,y,z=G.end_pos(pair,which)return string.format("%s%.0f:%.0f:%.0f:%.0f:%.0f",pair.mine and("m"..(pair.owner or 0))or"",level,area,x,y,z)end
local function ag(x,y,z,gT,was)
local cS,dq,gU,gV,gW,ei,ej=nil,nil,nil,nil,nil,nil,nil
local gp=gNetworkPlayers[0]if gp==nil then return nil end
local ek,eF=gp.currLevelNum,gp.currAreaIndex
local wide=G.width()for pass=1,2 do
local list=(pass==1)and rows()or bK()for _,pair in ipairs(list)do
for which=1,2 do
local level,area=pair.level,pair.area
if which==2 then
level,area=pair.level2 or level,pair.area2 or area
end
if level==ek and area==eF then
local hr,hs,ht=G.end_pos(pair,which)if dg(x,y,z,hr,hs,ht,wide)then
local key=dp(pair,which)gT[key]=true
if cS==nil and(was==nil or not was[key])then
cS,dq,ej=key,pair,which
gU,gV,gW=G.end_pos(pair,3-which)ei=dp(pair,3-which)end
end
end
end
end
end
return cS,dq,gU,gV,gW,ei,ej
end
local bw,bx,bz=nil,nil,nil
local el=1500
local bX=16
local cu={}
local function cT(dN,e_,e0,x,y,z,was)if dN==nil then return nil end
local dx,dy,dz=x-dN,y-e_,z-e0
local fH=math.sqrt(dx*dx+dy*dy+dz*dz)
local wide=G.width()if fH<=wide or fH>el then return nil end
local steps=math.ceil(fH/(wide*0.5))if steps>bX then steps=bX end
for i=1,steps-1 do
local at=i/steps
X(cu)
local key,pair,hu,hv,hw,fI,eG=ag(dN+dx*at,e_+dy*at,e0+dz*at,cu,was)if key~=nil then return key,pair,hu,hv,hw,fI,eG end
end
return nil
end
function G.end_at(x,y,z)X(ct)return ag(x,y,z,ct,nil)end
local function bY(why)
OF.util.report(false,why)end
local function say(ok,why,ft)if not OF.util.report(ok,why,ft)then return false end
if type(why)=="string"and why~=""then
OF.notify.show(why,"good",4)end
return true
end
local bs=0x8000
G.gun={drawn=false,which=nil,at=nil}G.CURSOR_GUN_RETIRED=true
local ba="doorwayGun"
local function U(m)if m==nil or m.action==nil then return false end
if ACT_FLAG_ALLOW_FIRST_PERSON==nil then return false end
return OF.util.has_flag(m.action,ACT_FLAG_ALLOW_FIRST_PERSON)end
local function aL(mode)if type(mode)~="number"then return nil end
if mode==CAMERA_MODE_NEWCAM or mode==CAMERA_MODE_NONE then return nil end
return mode
end
local function bB(mode)gLakituState.mode=mode
end
function G.key_taken_by(button)if button==nil then return nil end
if OF.util.asks(OF.input,"opener")and OF.input.opener()==button then
return"the menu"end
if OF.util.asks(OF.input,"wheel_button")and OF.input.wheel_button()==button then
return"the emote wheel"end
local A=OF.arms
if A~=nil and type(A.free_gun)=="function"and type(A.binds)=="function"and A.free_gun()~=nil then
local _,reload=A.binds()if reload==button then return"the gun's reload"end
end
return nil
end
function G.draw_key()
local cU=G.BY_KEY.chord
local step=cU.steps[G.step("chord")]or cU.steps[cU.plain]return step.draw,step.held,G.key_taken_by(step.draw)end
function G.gun_switched_off()if G.held_for_round()then
return true,"Not during a round - it owns the level."end
local which,why,fu=G.survey()if which==nil then return true,why,fu end
local key,_,taken=G.draw_key()if key~=nil and taken~=nil then
return true,OF.lang.fill("That key belongs to @.",taken)end
return false
end
function G.holster()
local dr=G.gun
if not dr.drawn then return false end
dr.drawn=false
dr.which=nil
dr.at=nil
local m=gMarioStates[0]
local camera=m~=nil and m.area~=nil and m.area.camera or nil
local was=dr.wasMode
dr.wasMode=nil
if m~=nil and m.action==ACT_FIRST_PERSON then
OF.util.optional("update_mario_sound_and_camera",nil,m)set_mario_action(m,ACT_IDLE,0)elseif m~=nil and U(m)then
set_mario_action(m,ACT_FIRST_PERSON,0)
OF.util.optional("update_mario_sound_and_camera",nil,m)set_mario_action(m,ACT_IDLE,0)end
if camera~=nil and camera.mode==CAMERA_MODE_C_UP
and type(was)=="number"and was~=CAMERA_MODE_NEWCAM
and was~=CAMERA_MODE_C_UP and was~=CAMERA_MODE_NONE then
OF.util.optional("set_camera_mode",nil,camera,was,1)end
OF.util.return_free_cam(ba)
OF.util.leave_mode("gun")return true
end
function G.draw_gun()
local eo=G.gun
if G.CURSOR_GUN_RETIRED then
return false,"The Warp gun is a Powerups row now - switch it on there or on the Warp gun page."end
if eo.drawn then return false,"The doorway gun is already in your hand."end
local off,fJ,dO=G.gun_switched_off()if off then return false,fJ,dO end
local m=gMarioStates[0]if m==nil or m.pos==nil then return false,"Nothing to place from here."end
if not U(m)then
return false,"Stand still on the ground to draw the doorway gun."end
if OF.util.asks(OF.rules,"refuses_camera")and OF.rules.refuses_camera(CAMERA_MODE_C_UP)then
return false,"The lobby's camera rule will not allow first person."end
if OF.util.asks(OF.modifiers,"camera_mode_refused")and OF.modifiers.camera_mode_refused(CAMERA_MODE_C_UP)then
return false,"A modifier has the camera locked."end
if OF.util.asks(OF.cheats,"hover_takes")and(OF.cheats.hover_takes(L_TRIG)or OF.cheats.hover_takes(R_TRIG))then
return false,"Hover is on that trigger - switch it off to use the gun."end
local fv,why=OF.util.enter_mode("gun")if not fv then return false,why end
local camera=m.area~=nil and m.area.camera or nil
if camera==nil then
OF.util.leave_mode("gun")return false,"There is no camera to aim along."end
if OF.util.binding("update_mario_sound_and_camera")==nil then
OF.util.leave_mode("gun")return false,"The gun cannot be put away again on this build."end
local gq=OF.util.lend_free_cam(ba)
local ah=nil
if gLakituState~=nil and type(gLakituState.mode)=="number"then
ah=gLakituState.mode
elseif type(camera.mode)=="number"then
ah=camera.mode
end
if ah==CAMERA_MODE_NEWCAM and gq==true and gLakituState~=nil
and OF.util.optional("camera_config_is_free_cam_enabled",nil)==false
then
local seed=CAMERA_MODE_CLOSE
if aL(camera.defMode)~=nil then
seed=camera.defMode
end
if aL(gLakituState.defMode)~=nil then
seed=gLakituState.defMode
end
if pcall(bB,seed)and type(gLakituState.mode)=="number"then
ah=gLakituState.mode
end
end
if type(ah)~="number"or ah==CAMERA_MODE_NEWCAM then
OF.util.return_free_cam(ba)
OF.util.leave_mode("gun")return false,"The free camera will not stand down for the gun."end
camera.mode=ah
eo.wasMode=ah
eo.drawn=true
eo.which=nil
eo.at=nil
set_mario_action(m,ACT_FIRST_PERSON,0)return true,"The doorway gun is in your hand. L is the first opening, R the second."end
function G.toggle_gun()if G.gun.drawn then
G.holster()return true,"The doorway gun is away."end
return G.draw_gun()end
function G.mode_live()return G.gun.drawn==true
end
function G.mode_suspend()if not G.gun.drawn then return false end
G.holster()return true
end
function G.mode_resume()return G.draw_gun()==true
end
function G.warp_shot(which,gX,hA,hB,dx,dy,dz)if not G.warp_in_hand()then return false,"The Warp gun is not in your hand."end
if which~="a"and which~="b"then which="a"end
if type(gX)~="number"or type(dx)~="number"then return false,"There is no aim to shoot along."end
return G.put_end(which,nil,bs,{gX,hA,hB,dx,dy,dz})end
function G.fire(which)
local gY=G.gun
if not gY.drawn then return false,"The doorway gun is not in your hand."end
if which~="a"and which~="b"then
return false,"Hold L for the first opening or hold R for the second."end
return G.put_end(which,nil,bs)end
local function dh()
local x,y,z=G.aim_at(bs)if x==nil then
G.gun.at=nil
return
end
local at=G.gun.at
if at==nil then
at={x=0,y=0,z=0}G.gun.at=at
end
at.x,at.y,at.z=x,y,z
end
local function pad(m)
local cv=G.gun
local bL=G.draw_key()if bL==nil then G.holster()return end
if OF.panel~=nil and OF.panel.open then G.holster()return end
if OF.util.menu_has_screen()then G.holster()return end
if OF.forge~=nil and OF.forge.open then G.holster()return end
if not OF.util.asks(OF.input,"poll")then G.holster()return end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then
G.holster()return
end
if G.key_taken_by(bL)~=nil then
G.holster()return
end
if m.controller==nil then G.holster()return end
local fw=OF.util.has_flag(m.controller.buttonDown or 0,bL)if not fw and not cv.drawn then return end
if G.survey()==nil then
G.holster()return
end
if cv.drawn and G.gun_switched_off()then
G.holster()return
end
OF.input.poll(m)
local cw=OF.util.asks(OF.powerups,"PEARL_CHORD_HOLD")and OF.powerups.PEARL_CHORD_HOLD or nil
local dP=OF.util.asks(OF.powerups,"PEARL_CHORD_PRESS")and OF.powerups.PEARL_CHORD_PRESS or nil
local cV=cw~=nil and dP==bL
and OF.input.held(cw)if not cV and OF.util.asks(OF.quickslots,"claims")then
cV=OF.quickslots.claims(bL)end
if OF.input.pressed(bL)and not cV then
say(G.toggle_gun())
OF.input.take(m,bL)if not cv.drawn then return end
end
if not cv.drawn then return end
if m.action~=ACT_FIRST_PERSON then
if not U(m)then
G.holster()return
end
set_mario_action(m,ACT_FIRST_PERSON,0)end
if OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
if OF.input.held(L_TRIG)then
cv.which="a"elseif OF.input.held(R_TRIG)then
cv.which="b"else
cv.which=nil
end
dh()
local gr=OF.input.pressed(A_BUTTON)and A_BUTTON
or(OF.input.pressed(B_BUTTON)and B_BUTTON or nil)if gr~=nil then
say(G.fire(cv.which))end
OF.input.take(m,A_BUTTON)
OF.input.take(m,B_BUTTON)end
local function bZ(f5)return((math.floor(f5)+0x8000)%0x10000)-0x8000
end
local function eH(m,pair,gZ,hC,g_)
local cW=G.BY_KEY.facing
local step=cW.steps[G.step("facing")]or cW.steps[cW.plain]
local dQ=step.along
if dQ==nil or pair==nil then return nil end
if dQ=="speed"then
local gs,gt=m.vel.x or 0,m.vel.z or 0
if gs*gs+gt*gt<1 then return nil end
return bZ(atan2s(gt,gs))end
local g0,g1=pair.ax,pair.az
if gZ==pair.ax and hC==pair.ay and g_==pair.az then
g0,g1=pair.bx,pair.bz
end
local dx,dz=gZ-g0,g_-g1
if dQ=="back"then dx,dz=-dx,-dz end
if dx*dx+dz*dz<1 then return nil end
return bZ(atan2s(dz,dx))end
local function aS(m)if m==nil or m.playerIndex~=0 or m.pos==nil then return end
aK=nil
local e1,f6,f7=bw,bx,bz
bw,bx,bz=m.pos.x,m.pos.y,m.pos.z
pad(m)if not G.armed()then
X(P)ag(m.pos.x,m.pos.y,m.pos.z,P,nil)O,P=P,O
return
end
parse()a5()
local version=G.listVersion or 0
if e1==nil or version~=bF then
bF=version
X(P)ag(m.pos.x,m.pos.y,m.pos.z,P,nil)O,P=P,O
return
end
X(P)
local key,pair,tx,ty,tz,ep,cX=ag(m.pos.x,m.pos.y,m.pos.z,P,O)if key==nil then
key,pair,tx,ty,tz,ep,cX=cT(e1,f6,f7,m.pos.x,m.pos.y,m.pos.z,O)end
O,P=P,O
if key==nil then return end
if gn(m)then return end
local fx,why=d9(pair)if not fx then bY(why)return end
if G.is_far(pair)then
if G.unseen_here()then return end
if not G.far_on()then
bY("Doorways between levels are switched off.")return
end
local fy,cY=G.cross_far(pair,cX or 1,m)if not fy and type(cY)=="string"and cY~=""then
bY(cY)end
return
end
local e2,fz=G.landing(tx,ty,tz)if e2==nil then bY(fz)return end
aK={x=tx,y=e2,z=tz,key=ep,yaw=eH(m,pair,tx,ty,tz)}end
local function dt(m,b_)if b_==nil then return 0,0,0,0 end
local fK=(m.vel.x or 0)*b_.h
local fL=(m.vel.z or 0)*b_.h
local vy=(m.vel.y or 0)*b_.v
local eq=(m.forwardVel or 0)*b_.h
local eI=math.sqrt(fK*fK+fL*fL)if eI>R then
fK,fL=fK*R/eI,fL*R/eI
end
if vy>R then vy=R end
if vy<-R then vy=-R end
if eq>R then eq=R end
if eq<-R then eq=-R end
return fK,vy,fL,eq
end
local function cx()
local cZ=G.BY_KEY.carried
local step=cZ.steps[G.step("carried")]or cZ.steps[cZ.plain]if step.carry==nil then return nil end
local h=step.carry
if step.chain~=nil then h=h*(1+step.chain*ab)end
return{h=h,v=step.fall and 1 or 0}end
local function b0()
local now=OF.util.optional("get_global_timer",0)if type(now)~="number"then now=0 end
local e3=a4
if aW==nil or now-aW>d0 or now<aW
or e3~=a9 then
ab=0
elseif ab<dC then
ab=ab+1
end
aW=now
a9=e3
end
function G.chain()return ab
end
local function aT(m,ay,f8)
local aq=m.marioObj
m.pos.x,m.pos.y,m.pos.z=ay.x,ay.y,ay.z
local vx,gu,vz,fM
if ay.stash~=nil then
vx,gu,vz,fM=ay.stash[1],ay.stash[2],ay.stash[3],ay.stash[4]else
vx,gu,vz,fM=dt(m,f8)end
if ay.yaw~=nil then
local turn=bZ(ay.yaw-m.faceAngle.y)
local eJ=math.sqrt(vx*vx+vz*vz)if turn~=0 and eJ>0 then
local heading=bZ(atan2s(vz,vx)+turn)vx,vz=eJ*sins(heading),eJ*coss(heading)end
m.faceAngle.y=ay.yaw
end
m.vel.x,m.vel.y,m.vel.z=vx,gu,vz
m.forwardVel=fM
if type(ay.floor)=="number"then
m.floorHeight=ay.floor
else
m.floorHeight=OF.util.optional("find_floor_height",m.pos.y,m.pos.x,m.pos.y+J,m.pos.z)end
local bM=m.pos.y
if type(m.floorHeight)=="number"and m.pos.y<m.floorHeight then
m.pos.y=m.floorHeight
bM=m.floorHeight
end
m.ceilHeight=OF.util.optional("find_ceil_height",bM+J,m.pos.x,bM+G.CEIL_PROBE,m.pos.z)m.waterLevel=OF.util.optional("find_water_level",aw,m.pos.x,m.pos.z)if type(m.ceilHeight)=="number"and m.pos.y>m.ceilHeight-J then
local b1=m.ceilHeight-J
if type(m.floorHeight)=="number"and m.floorHeight>aw
and b1<m.floorHeight then
b1=m.floorHeight
end
if b1<m.pos.y then m.pos.y=b1 end
end
m.peakHeight=m.pos.y
m.quicksandDepth=0
if m.area~=nil and m.area.camera~=nil then
OF.util.optional("soft_reset_camera",nil,m.area.camera)end
if aq==nil then return end
local c_=aq.header~=nil and aq.header.gfx or nil
if c_~=nil then
vec3f_copy(c_.pos,m.pos)if c_.angle~=nil then c_.angle.y=m.faceAngle.y end
end
aq.oPosX,aq.oPosY,aq.oPosZ=m.pos.x,m.pos.y,m.pos.z
aq.oVelX,aq.oVelY,aq.oVelZ=m.vel.x,m.vel.y,m.vel.z
local bA=(c_~=nil and c_.angle~=nil)and c_.angle or m.faceAngle
aq.oFaceAnglePitch,aq.oFaceAngleYaw,aq.oFaceAngleRoll=bA.x,bA.y,bA.z
aq.oMoveAnglePitch,aq.oMoveAngleYaw,aq.oMoveAngleRoll=bA.x,bA.y,bA.z
if m.angleVel~=nil then
aq.oAngleVelPitch,aq.oAngleVelYaw,aq.oAngleVelRoll=m.angleVel.x,m.angleVel.y,m.angleVel.z
end
OF.util.skip_interpolation(aq)end
function G.put_at(m,x,y,z,gv)return G.put_on(m,x,y,z,gv)end
function G.resolve_floor(eK,engine)
local er=-11000
if rawget(_G,"gLevelValues")~=nil and tonumber(gLevelValues.floorLowerLimit)then
er=tonumber(gLevelValues.floorLowerLimit)end
local e=nil
if type(engine)=="number"and engine>er+1 then e=engine end
if type(eK)=="number"then
if e~=nil and math.abs(e-eK)<=G.FLOOR_SNAP then return e,"engine"end
return eK,e==nil and"layout"or"layout-disagrees"end
if e~=nil then return e,"engine"end
return nil,"none"end
G.SETTLE_WALL,G.SETTLE_BODY,G.SETTLE_CHEST=52,40,60
function G.settle_spot(x,y,z)
local nx,nz=x,z
if type(obj_get_first)=="function"and type(obj_get_next)=="function"and OBJ_LIST_POLELIKE~=nil then
local o,n=obj_get_first(OBJ_LIST_POLELIKE),0
while o~=nil and n<256 do
n=n+1
local r=(tonumber(o.hitboxRadius)or 0)if r>0 and o.activeFlags~=0 and type(o.oPosX)=="number"and math.abs((tonumber(o.oPosY)or y)-y)<300 then
local want=r+G.SETTLE_BODY
local dx,dz=nx-o.oPosX,nz-o.oPosZ
local d=math.sqrt(dx*dx+dz*dz)if d<want then
if d<1 then dx,dz,d=1,0,1 end
nx,nz=o.oPosX+dx/d*(want+1),o.oPosZ+dz/d*(want+1)end
end
o=obj_get_next(o)end
end
local b2=G.SETTLE_WALL
for _=1,2 do
local f9,ga=0,0
for k=0,7 do
local a=k*0x2000
local dx,dz=sins(a),coss(a)
local c0=OF.util.optional("collision_find_surface_on_ray",nil,nx,y+G.SETTLE_CHEST,nz,dx*b2,0,dz*b2)if c0~=nil and c0.surface~=nil and c0.hitPos~=nil
and(c0.surface.normal==nil or math.abs(c0.surface.normal.y or 0)<0.5)then
local g2,g3=c0.hitPos.x-nx,c0.hitPos.z-nz
local d=math.sqrt(g2*g2+g3*g3)if d<b2 then f9,ga=f9-dx*(b2-d),ga-dz*(b2-d)end
end
end
if f9==0 and ga==0 then break end
nx,nz=nx+f9,nz+ga
end
if nx==x and nz==z then return x,z,false end
local before=OF.util.optional("find_floor_height",nil,x,y+J,z)
local after=OF.util.optional("find_floor_height",nil,nx,y+J,nz)if type(before)~="number"or type(after)~="number"or after<=aw
or math.abs(after-before)>G.FLOOR_SNAP then
return x,z,false
end
return nx,nz,true
end
function G.put_on(m,x,y,z,cd)if m==nil or m.pos==nil then return false end
if type(x)~="number"or type(y)~="number"or type(z)~="number"then
return false
end
cd=cd or{}
local du=false
if cd.settle~=false then x,z,du=G.settle_spot(x,y,z)end
local bN=cd.floor
if bN==nil and cd.venue~=false
and OF.util.asks(OF.venues,"floor_known")then
bN=OF.venues.floor_known(x,z,y)end
local engine=OF.util.optional("find_floor_height",nil,x,(type(bN)=="number"and bN or y)+J,z)
local top,source=G.resolve_floor(bN,engine)
local eM={floor=top,source=source,engine=engine,hint=bN,settled=du}
local eN={x=x,y=y,z=z}if top~=nil then
eN.floor=top
if type(bN)=="number"or y<top then eN.y=top end
elseif cd.strict then
return false,eM
end
aT(m,eN)if m.playerIndex==0 and m.pos~=nil then
bw,bx,bz=m.pos.x,m.pos.y,m.pos.z
end
eM.y=m.pos.y
return true,eM
end
G.cross_far=G.cross_far or function(_,_,_)return false,"Doorways to another level are not built into this game yet."end
function G.far_carry(m)if m==nil or m.vel==nil then return 0,0,0,0 end
b0()return dt(m,cx())end
local bt=false
function G.hold_chain()bt=true
end
function G.land_far(m,x,y,z,aE,yaw,c1)if m==nil or m.pos==nil then return false end
if type(x)~="number"or type(y)~="number"or type(z)~="number"then
return false
end
c1=c1 or{}
local bO=c1.floor
if bO==nil and c1.venue~=false
and OF.util.asks(OF.venues,"floor_known")then
bO=OF.venues.floor_known(x,z,y)end
local engine=OF.util.optional("find_floor_height",nil,x,(type(bO)=="number"and bO or y)+J,z)
local top,source=G.resolve_floor(bO,engine)
local eO={floor=top,source=source,engine=engine,hint=bO}if top==nil and c1.strict then return false,eO end
local eP={x=x,y=y,z=z,yaw=yaw,floor=top}if top~=nil and(type(bO)=="number"or y<top)then eP.y=top end
if type(aE)=="table"then
eP.stash={tonumber(aE.vx)or tonumber(aE[1])or 0,tonumber(aE.vy)or tonumber(aE[2])or 0,tonumber(aE.vz)or tonumber(aE[3])or 0,tonumber(aE.fwd)or tonumber(aE[4])or 0}end
aT(m,eP)if m.playerIndex==0 then
X(O)ag(m.pos.x,m.pos.y,m.pos.z,O,nil)bw,bx,bz=m.pos.x,m.pos.y,m.pos.z
end
eO.y=m.pos.y
return true,eO
end
function G.drop_unlicensed()
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[0]or nil
local es=row~=nil and row[aH]or nil
if type(es)~="string"or es==""then return false end
if G.seat_may_own(0)then return false end
ap({})if G.pending~=nil and G.pending.survey=="mine"then G.pending=nil end
OF.notify.show("Your warps went with the Warp gun","info",4)return true
end
local function b3(m)if m==nil or m.playerIndex~=0 then return end
G.drop_unlicensed()
local fN=aK
if fN==nil then return end
aK=nil
b0()aT(m,fN,cx())X(O)ag(m.pos.x,m.pos.y,m.pos.z,O,nil)bw,bx,bz=m.pos.x,m.pos.y,m.pos.z
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,aS,OF.LOCAL_MARIO)hook_event(HOOK_MARIO_UPDATE,b3,OF.LOCAL_MARIO)hook_event(HOOK_ON_LEVEL_INIT,function()X(O)aK=nil
bw,bx,bz=nil,nil,nil
G.holster()if bt then
bt=false
return
end
ab=0
aW=nil
a9=nil
end)
local b4=320
local aF=0.42
local et=9000
local world={x=0,y=0,z=0}
local c2={x=0,y=0,z=0}
local cy={alpha=255}
local function project(x,y,z)world.x,world.y,world.z=x,y,z
if not OF.util.world_screen(world,c2)then return nil end
return c2.x,c2.y
end
G.RING_POINTS=36
G.RING_ALIVE=150
G.RING_TALL=1.6
G.RING_INNER=0.8
G.RING_SPIN,G.RING_BREATH=0.09,0.07
function G.ring_size(width)
local rx=math.max(45,(tonumber(width)or G.width())*0.5)return rx,rx*G.RING_TALL
end
local function dR(x,y,z,g4,ry,t,scale,ux,uz)
local c,s=math.cos(t),math.sin(t)return x+ux*g4*scale*c,y+ry+ry*scale*s,z+uz*g4*scale*c
end
local function cz(x,z)
local g5,g6=x,z-1
if gLakituState~=nil and gLakituState.pos~=nil then
g5,g6=gLakituState.pos.x,gLakituState.pos.z
end
local dx,dz=x-g5,z-g6
local fO=math.sqrt(dx*dx+dz*dz)if fO<1 then return 1,0 end
return-dz/fO,dx/fO
end
G.RING_WAVE={base=0.82,depth=0.18,speed=0.11,step=0.55}G.RING_OUTLINE=0.6
G.RING_STROKE={min=3,max=8,share=0.3}
local aX,aY={},{}
local function bG(x1,y1,x2,y2,width)if djui_hud_render_line~=nil then
local fP=width*0.5
djui_hud_render_line(x1,y1-fP,x2,y2-fP,width)return
end
djui_hud_render_rect((x1+x2)*0.5-width*0.5,(y1+y2)*0.5-width*0.5,width,width)end
function G.draw_ring(x,y,z,r,g,b,dS,width)
local hD,g7=G.ring_size(width)
local hE,hF=cz(x,z)
local n=G.RING_POINTS
local drawn=0
local now=OF.util.optional("get_global_timer",0)or 0
local e4=dS>=G.RING_ALIVE
local fQ=e4 and math.sin(now*G.RING_BREATH)*0.06 or 0
local W=G.RING_WAVE
local byte=OF.util.byte
G.ringOnScreen=false
for pass=1,2 do
local scale=pass==1 and 1 or(G.RING_INNER+fQ)
local gw=pass==1 and 1 or 0.35
local any,eQ,aN=false,0,0
for i=0,n do
local t=(i/n)*math.pi*2
local sx,sy=project(dR(x,y,z,hD,g7,t,scale,hE,hF))aX[i],aY[i]=sx or false,sy or false
if sx~=nil then
any=true
local g8,py=aX[i-1],aY[i-1]if i>0 and g8 then
eQ=eQ+math.sqrt((sx-g8)^2+(sy-py)^2)aN=aN+1
end
end
end
if any and pass==1 then G.ringOnScreen=true end
if aN>0 then
local S=G.RING_STROKE
local b5=math.max(S.min,math.min(S.max,eQ/aN*S.share))if pass==2 then b5=math.max(2,b5*0.6)end
if pass==1 then
djui_hud_set_color(12,12,16,byte(dS*G.RING_OUTLINE))for i=1,n do
local g9,ha=aX[i-1],aX[i]if g9 and ha then bG(g9,aY[i-1],ha,aY[i],b5+4)end
end
end
for i=1,n do
local hb,hc=aX[i-1],aX[i]if hb and hc then
local k,band=1,0
if e4 then
local turn=pass==1 and 1 or-1
k=W.base+W.depth*math.sin(now*W.speed*turn-i*W.step)
local at=((i/n)-(now*G.RING_SPIN*turn/(2*math.pi)))%1
band=math.max(0,1-math.min(at,1-at)*8)end
djui_hud_set_color(byte(r+(255-r)*band*0.7),byte(g+(255-g)*band*0.7),byte(b+(255-b)*band*0.7),byte(dS*gw*k))bG(hb,aY[i-1],hc,aY[i],b5)if pass==1 then drawn=drawn+1 end
end
end
end
end
if djui_hud_set_rotation~=nil then djui_hud_set_rotation(0,0,0)end
local gx,gy=project(x,y+g7*2,z)return gx,gy,drawn
end
local function gz(x,y,z)if gLakituState==nil or gLakituState.pos==nil then return true end
if not OF.util.asks(OF.markers,"clear_line_front")then return true end
return OF.markers.clear_line_front(gLakituState.pos.x,gLakituState.pos.y,gLakituState.pos.z,x,y+b4*0.5,z)==true
end
G.SIGHT_LIFT=30
local eR={{0,1},{0,1.9},{0,0.15},{0.9,1},{-0.9,1},{0.64,1.64},{-0.64,1.64},{0.64,0.36},{-0.64,0.36},{0.34,1.85},{-0.34,1.85},{0.34,0.15},{-0.34,0.15},{0.86,1.4},{-0.86,1.4},{0.86,0.6},{-0.86,0.6}}
function G.ring_in_sight(x,y,z)
local hd,hG=G.ring_size()
local hH,hI=cz(x,z)
local he,hf,hg=x,y,z
if gLakituState~=nil and gLakituState.pos~=nil then
he,hf,hg=gLakituState.pos.x,gLakituState.pos.y,gLakituState.pos.z
end
local c3=false
for _,p in ipairs(eR)do
local px,py,pz=x+hH*hd*p[1],y+hG*p[2],z+hI*hd*p[1]
local dx,dy,dz=he-px,hf-py,hg-pz
local fR=math.sqrt(dx*dx+dy*dy+dz*dz)if fR>1 then
local k=math.min(G.SIGHT_LIFT,fR*0.5)/fR
px,py,pz=px+dx*k,py+dy*k,pz+dz*k
end
if project(px,py,pz)~=nil then
c3=true
if gz(px,py-b4*0.5,pz)then return true,true end
end
end
return false,c3
end
G.GHOST=0.38
G.ALPHA_FLOOR={ghost=56,closed=84}
local function c4(pair,x,y,z,cA,dT)
local fB,eS=G.ring_in_sight(x,y,z)if not eS then return end
if not fB then
if dT.column then
local r,g,b=G.pair_colour(pair)G.draw_ring(x,y,z,r,g,b,math.max(G.ALPHA_FLOOR.ghost,math.min(G.RING_ALIVE-1,math.floor(cA*G.GHOST))))end
return
end
local r,g,b=G.pair_colour(pair)
local c5,dU=nil,nil
if dT.column then
c5,dU=G.draw_ring(x,y,z,r,g,b,cA)else
local _,hJ=G.ring_size()c5,dU=project(x,y+hJ*2,z)end
if c5==nil then return end
if not dT.label then return end
local written=pair.name
if pair.far then
local other=G.end_here(pair,1)and 2 or 1
local level,area=G.end_room(pair,other)written=pair.name.." -> "..OF.util.level_name(level,area)
local there=G.far_count(pair,other)if there>0 then
written=written.." ("..OF.lang.fill("@ there",tostring(there))..")"end
elseif dT.watch then
local dv=G.beyond(pair,x,y,z)if dv>0 then
written=pair.name.." ("..tostring(dv)..")"end
end
local width,height=OF.util.text_size(written,aF)cy.alpha=cA
OF.util.plate(c5-width*0.5-4,dU-height-10,width+8,height+4,cy)
OF.util.text(written,c5-width*0.5,dU-height-8,aF,r,g,b,cA)end
G.draw_end=c4
local function bb(pair,x,y,z,me,e5,gA)
local dx,dy,dz=x-me.pos.x,y-me.pos.y,z-me.pos.z
local off=math.sqrt(dx*dx+dy*dy+dz*dz)
local near=1-math.max(0,math.min(1,off/et))
local b6=math.floor((110+145*near)*(e5 and 1 or 0.34))if e5 then b6=math.max(G.RING_ALIVE,b6)else b6=math.max(G.ALPHA_FLOOR.closed,math.min(G.RING_ALIVE-1,b6))end
c4(pair,x,y,z,b6,gA)end
local function b7()
local which=G.survey()or"room"
local list=ae(which)
local name=G.hand_name(which)for _,pair in ipairs(list)do
if pair.name==name then return G.pair_colour(pair)end
end
if which=="mine"then return G.own_colour(#list+1)end
return G.colour(#list+1)end
local function di(at,r,g,b)
local gB,gC=G.draw_ring(at.x,at.y,at.z,r,g,b,230)return gB,gC
end
local function dV()
local gf=G.gun
if gf.which=="a"then
return"Placing the first opening - press A or B to fire"elseif gf.which=="b"then
return"Placing the second opening - press A or B to fire"end
return"Hold L for the first opening, hold R for the second"end
function G.gun_view()
local b8=G.gun
if b8==nil or not b8.drawn then return nil end
local r,g,b=b7()
local eu=OF.util.say_buttons(OF.lang.t(dV()))if b8.at==nil then
eu=OF.lang.t("Nothing in sight - the cursor has run off the map")end
local c6=nil
if b8.at~=nil then
local _,hK=G.ring_size()
local hh,hL=project(b8.at.x,b8.at.y+hK*2,b8.at.z)if hh~=nil then c6={x=hh,y=hL}end
end
return{which=b8.which,at=b8.at,r=r,g=g,b=b,name=G.hand_name(),legend=eu,screen=c6}end
local function dW()
local e6=G.gun
if not e6.drawn then return false end
local r,g,b=b7()
local fS,gD=nil,nil
if e6.at~=nil then fS,gD=di(e6.at,r,g,b)end
local width=OF.util.optional("djui_hud_get_screen_width",nil)
local height=OF.util.optional("djui_hud_get_screen_height",nil)if type(width)~="number"or type(height)~="number"then return true end
if fS~=nil and e6.which~=nil then
G.gun_hud(G.gun_view(),width,height)else
G.gun_hud(G.gun_view(),width,height,true)end
return true
end
function G.gun_hud(ad,width,height,fT)
local H=OF.hud
if ad==nil or H==nil then return false end
local c7={ad.r or 255,ad.g or 255,ad.b or 255}if type(H.accent_lift)=="function"then c7=H.accent_lift(c7)end
if not fT and ad.screen~=nil and ad.which~=nil and ad.name~=nil and ad.name~=""then
local tw=H.ink_width(ad.name,"body")
local _,_,gE=H.cap("body",1,ad.name)
local w,h=tw+H.S.s3*2,gE+H.S.s2*2
local x,y=math.floor(ad.screen.x-w/2),math.floor(ad.screen.y-h-6)H.plate(x,y,w,h,{alpha=1,lit=true})H.rect(x,y+h-2,w,2,c7,255)H.name_mid(ad.name,ad.screen.x,y+h/2-1,"body",c7,255,"center")end
if ad.legend~=nil and ad.legend~=""then
local hM=H.ink_width(ad.legend,"body")
local _,_,gF=H.cap("body",1,ad.legend)
local w,h=hM+H.S.s4*2+4,gF+H.S.s3*2
local x,y=math.floor(width/2-w/2),math.floor(height*0.72)H.plate(x,y,w,h,{alpha=1,strip=c7})H.text_mid(ad.legend,width/2+2,y+h/2,"body","ink",255,"center")end
return true
end
local function bH(g)
local gH=OF.groups
if gH==nil or not g or type(gH.mine)~="function"or type(gH.has_list)~="function"then return false end
return gH.mine()==gH.FREE and gH.has_list(g)end
function G.unseen_here()if OF.util.asks(OF.venues,"selecting")then return true end
if OF.util.asks(OF.music,"star_select_up")and OF.music.star_select_up()then return true end
if OF.util.asks(OF.gamemodes,"is_open")and OF.gamemodes.is_open()and not bH(OF.groups~=nil and OF.groups.MODE)and OF.util.asks(OF.gamemodes,"can_play")and OF.gamemodes.can_play(0)then
return true
end
if OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()and not bH(OF.groups~=nil and OF.groups.RUN)and OF.util.asks(OF.speedrun,"run_excluded")and not OF.speedrun.run_excluded(0)then
return true
end
return false
end
local function bC()
local half=G.pending
local gG=gNetworkPlayers[0]if half==nil or gG==nil then return false end
if half.level==gG.currLevelNum and half.area==gG.currAreaIndex then return false end
if not G.far_on()then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
local text=OF.lang.fill("One end of '@' is in @ - put the other one down, or /door cancel",half.name,OF.util.level_name(half.level,half.area))
local width,height=OF.util.text_size(text,aF)
local x=djui_hud_get_screen_width()*0.5-width*0.5
local y=24
OF.util.plate(x-4,y-2,width+8,height+4,{alpha=200})
OF.util.text(text,x,y,aF,255,235,110,220)return true
end
local function fU()
local me=gMarioStates[0]if me==nil or me.pos==nil then return end
if OF.util.menu_has_screen()then return end
if G.unseen_here()then return end
local list=rows()
local mine=bK()
local ce=bC()if G.gun.drawn then
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)ce=dW()or ce
end
if#list==0 and#mine==0 then return end
local dX=G.look()
local dw=G.own_look()if dX==nil and#mine==0 then return end
if not ce then
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)end
local dY=G.live()
local c8=dY and G.far_on()if dX~=nil then
for _,pair in ipairs(list)do
local fV=dY
if pair.far then fV=c8 end
if G.end_here(pair,1)then
bb(pair,pair.ax,pair.ay,pair.az,me,fV,dX)end
if G.end_here(pair,2)then
bb(pair,pair.bx,pair.by,pair.bz,me,fV,dX)end
end
end
for _,pair in ipairs(mine)do
local fW=dY
if pair.far then fW=c8 end
if G.end_here(pair,1)then
bb(pair,pair.ax,pair.ay,pair.az,me,fW,dw)end
if G.end_here(pair,2)then
bb(pair,pair.bx,pair.by,pair.bz,me,fW,dw)end
end
end
hook_event(HOOK_ON_HUD_RENDER,fU,{group="any"})hook_event(HOOK_ON_MODS_LOADED,function()if not OF.util.is_host()then return end
local cf=OF.store.load(bj,"")if cf=="0"or cf=="1"then
OF.util.publish("ofDoorsFar",cf=="1")end
local av=OF.store.load(ck,"")
local kept=OF.store.load(bD,"")if kept=="0"or kept=="1"then
if av==nil or av==""then av=a3(kept=="1",{})end
local was=string.sub(av,1,1)if(was=="1"or was=="0")and was~=kept then
av=kept..string.sub(av,2)end
end
if av==nil or av==""then return end
local rooms=OF.store.load(aP,"")
local ev=G.restore(av,rooms)if ev~=""then OF.util.publish(G.KEY,ev)end
end)hook_chat_command("door","name <doorway> <new name> | far on|off | cancel - rename a doorway, switch doorways between levels, drop a half-placed end",
function(hi)
local eT=OF.util.plain(hi or"")
local aG=string.match(eT,"^[Ff][Aa][Rr]%s+(%a+)%s*$")if aG~=nil then
aG=string.lower(aG)if aG~="on"and aG~="off"then
return true,OF.lang.t("Say 'far on' or 'far off'.")end
say(G.set_far(aG=="on"))return true
end
if string.match(eT,"^%s*[Cc][Aa][Nn][Cc][Ee][Ll]%s*$")~=nil then
say(G.cancel())return true
end
local from,to=string.match(eT,"^[Nn][Aa][Mm][Ee]%s+(%S+)%s+(.+)$")if from==nil then
return true,OF.lang.t("Say 'name', the doorway, then what to call it. The rest is on Travel, Waypoints.")end
say(G.rename(from,to))return true
end)
function G.build_page(panel)
local rows={}if panel==nil or panel.label_row==nil or panel.host_row==nil then
return rows
end
local which=G.survey()or"room"
local list=(which=="mine")and G.own_list()or G.list()
local most=(which=="mine")and G.MINE_MAX or G.MAX
local here=0
for _,pair in ipairs(list)do
if G.is_here(pair)then here=here+1 end
end
table.insert(rows,panel.with_help(panel.label_row(OF.lang.t("Two openings. Walk into either and you are at the other.")),
OF.lang.t("in one level it is a step; in two levels it is a load")))if G.far_on()then
table.insert(rows,panel.with_help(panel.label_row(OF.lang.t("Between two levels: put one end, travel, put the other end there.")),
OF.lang.t("the half-placed end waits in its level until the second press, wherever you are")))end
if G.held_for_round()then
table.insert(rows,panel.label_row(OF.lang.t("A round has the lobby - nothing crosses until it ends.")))elseif not G.armed()then
table.insert(rows,panel.label_row(OF.lang.t("The doorways are closed. Nothing crosses until they are opened.")))end
table.insert(rows,panel.with_help(panel.label_row(OF.lang.fill((which=="mine")and"Your own doorways in this level: @ of @"or"Doorways in this level: @ of @",tostring(here),tostring(most))),
OF.lang.t("the ceiling is per level, so another level starts empty")))if(G.lost or 0)>0 then
table.insert(rows,panel.label_row(OF.lang.fill("@ doorway(s) are gone: their level is not in this game.",tostring(G.lost))))end
local dA=G.step("reach")>1
local first=dA and"+ Put the first end where you are looking"or"+ Put the first end at your feet"
local fX=dA and"+ Put the second end where you are looking"or"+ Put the second end at your feet"
local function aO(text,r,g,b,ew)if G.survey()=="mine"and panel.gated_row~=nil then
return panel.gated_row("doorway_own",text,r,g,b,ew)end
return panel.host_row("waypoint_save",text,r,g,b,ew)end
local hand=G.hand_name(G.survey())table.insert(rows,panel.with_help(aO(OF.lang.t(first),120,255,120,
function()say(G.put_end("a"))end),
OF.lang.fill("the doorway being built or moved is '@'",hand)))table.insert(rows,panel.with_help(aO(OF.lang.t(fX),120,255,120,function()say(G.put_end("b"))end),
OF.lang.fill("the other end of '@' - both ends make one crossing",hand)))if here>0 and panel.with_right~=nil then
table.insert(rows,panel.with_right(aO(OF.lang.t("Those two rows work on"),255,215,0,
function()G.step_hand()end),hand))end
for _,aZ in ipairs(G.LADDERS)do
if not aZ.retired then
local key=aZ.key
local step=G.step(key)
local built=panel.with_help(panel.host_row("waypoint_save",
OF.lang.t(aZ.name)..": "..OF.lang.t(G.step_name(key)),255,255,255,
function()OF.util.report(G.next_step(key))end,panel.ask_host~=nil and panel.ask_host(G.STEP_ACTION,key,step%#aZ.steps+1)or nil),
OF.lang.t(aZ.help))if panel.with_slider~=nil then
built=panel.with_slider(built,step-1,#aZ.steps-1,
function(wanted)if OF.util.is_host()then
OF.util.report(G.set_step(key,wanted+1))else
OF.util.report(OF.net.cohost_does(G.STEP_ACTION,key,wanted+1))end
end)end
table.insert(rows,built)end
end
if OF.util.asks(OF.cheats,"entry_row")and OF.util.asks(OF.cheats,"find")then
local entry=OF.cheats.find("warpgun")if entry~=nil then
local dj=not OF.groups.free_here()table.insert(rows,OF.cheats.entry_row(panel,entry,dj))table.insert(rows,panel.with_help(panel.label_row(OF.util.say_buttons(OF.lang.t("In hand: R puts a warp, the next shot its twin; L aims"),true)),
OF.lang.t("the gun's plate says which warp the next shot puts - cyan the first, amber the second")))end
end
local _,eU,dB=G.draw_key()if eU~=nil then
table.insert(rows,panel.with_help(aO(OF.lang.t(G.gun.drawn and"+ Put the doorway gun away"or"+ Draw the doorway gun"),255,215,0,function()say(G.toggle_gun())end),
OF.lang.fill("the same on @, which puts it away again",eU)))table.insert(rows,panel.with_help(panel.label_row(OF.util.say_buttons(OF.lang.t("In hand: hold L for the first opening or hold R for the second, press A or B to fire"),true)),
OF.lang.t("the gun places an end wherever you are aiming")))
local ex=OF.util.mode_notice("gun")if ex~=nil then table.insert(rows,panel.label_row(ex))end
if dB~=nil then
table.insert(rows,panel.label_row(OF.lang.fill("@ belongs to @ - step the key above and the pad works too",eU,OF.lang.t(dB))))end
end
table.insert(rows,panel.with_help(panel.label_row(OF.lang.t("Rename one from chat: /door name <old> <new name>")),
OF.lang.t("a menu row cannot take a typed name, so chat does it")))table.insert(rows,panel.back_row())return rows
end
G.STEP_ACTION="doorstep"G.ARM_ACTION="doorarm"G.GONE_ACTION="doorgone"G.FAR_ACTION="doorfar"hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.asks(OF.net,"register_cohost_action")then
OF.net.register_cohost_action(G.STEP_ACTION,"waypoint_save",
function(_,key,want)return G.set_step(tostring(key),want)end)
OF.net.register_cohost_action(G.ARM_ACTION,"waypoint_save",
function(_,x)return G.set_armed(x=="on")end)
OF.net.register_cohost_action(G.GONE_ACTION,"waypoint_save",
function(_,_,_,z)return G.remove(tostring(z or""))end)
OF.net.register_cohost_action(G.FAR_ACTION,"waypoint_save",
function(_,x)return G.set_far(x=="on")end)end
local panel=OF.panel
if panel==nil or type(panel.PAGES)~="table"then return end
if panel.PAGES.doorways==nil then
panel.PAGES.doorways={title="Warp gun",tab="travel",up="waypoints",build=function()return G.build_page(panel)end,}end
end)
function G.build_rows(panel)
local rows={}if panel==nil or panel.row==nil or panel.header_row==nil then
return rows
end
local list=G.list()
local mine=G.may_change()table.insert(rows,panel.header_row(OF.lang.t("Doorways")))
local _,cg=G.draw_key()
local c9=panel.row(OF.lang.t("Warp gun - two warps, one walk..."),255,255,255,function()panel.go("doorways")end)if panel.with_right~=nil then
c9=panel.with_right(c9,cg~=nil and OF.lang.fill("@ draws it",cg)or nil)end
if panel.with_help~=nil then
c9=panel.with_help(c9,cg~=nil
and OF.lang.fill("@ draws it and puts it away - L and R are the two openings, A or B fires",cg)or OF.lang.t("the room's doorway rules - the gun itself is under Powerups"))end
table.insert(rows,c9)if cg~=nil and panel.label_row~=nil then
table.insert(rows,panel.label_row(OF.lang.fill("On the pad: @ draws the gun, L or R picks the opening, A or B fires",cg),170,190,215))end
if#list>0 and panel.host_row~=nil then
local e7=G.armed()table.insert(rows,panel.with_help(panel.host_row("waypoint_save",panel.tick(e7,OF.lang.t("Doorways are open")),255,215,0,function()say(G.set_armed(not G.armed()))end,panel.ask_host~=nil and panel.ask_host(G.ARM_ACTION,e7 and"off"or"on")or nil),
OF.lang.t("closed, every doorway stays placed and nothing crosses")))end
if panel.host_row~=nil then
local e8=G.far_on()table.insert(rows,panel.with_help(panel.host_row("waypoint_save",panel.tick(e8,OF.lang.t("Doorways between levels")),255,215,0,function()say(G.set_far(not G.far_on()))end,panel.ask_host~=nil and panel.ask_host(G.FAR_ACTION,e8 and"off"or"on")or nil),
OF.lang.t("off, a doorway to another level stays placed and nothing crosses it")))end
if G.pending~=nil then
local half=G.pending
table.insert(rows,panel.with_help(panel.row(OF.lang.fill("Drop the half-placed doorway '@'",half.name),255,160,160,
function()say(G.cancel())end),
OF.lang.fill("its one end is in @ - /door cancel does the same",
OF.util.level_name(half.level,half.area))))end
if panel.host_row~=nil then
local ch=G.pending
local text=OF.lang.t("+ Put a doorway end here")if ch~=nil then
text=OF.lang.fill("+ Finish the doorway '@' here",ch.name)end
table.insert(rows,panel.with_help(panel.host_row("waypoint_save",text,120,255,120,
function()say(G.place(G.pending~=nil
and G.pending.name or G.suggested_name()))end),OF.lang.t(ch~=nil
and"the other end, where you stand - in this level or another - joined from now on"or"one end where you stand - the next press puts the other, here or in another level")))end
for _,pair in ipairs(list)do
local r,g,b=G.colour(pair.index)
local name=pair.name
local text=OF.lang.fill("Take away '@'",name).."   ("..G.place_of(pair)..")"
local dZ=function()say(G.remove(name))end
local built
if not mine then
built=panel.host_row("waypoint_save",text,r,g,b,dZ,panel.ask_host~=nil and panel.ask_host(G.GONE_ACTION,nil,nil,name)or nil)elseif panel.confirm_row~=nil then
built=panel.confirm_row("deldoor"..name,text,r,g,b,dZ)else
built=panel.row(text,r,g,b,dZ)end
if panel.with_help~=nil then
built=panel.with_help(built,
OF.lang.fill("rename it from chat: /door name @ <new name>",name))end
table.insert(rows,built)end
local ci=G.own_list()
local d_=G.may_change_own()if(d_ or#ci>0)and panel.gated_row~=nil then
if panel.sub_header_row~=nil then
table.insert(rows,panel.sub_header_row(OF.lang.t("Your own doorways")))end
if panel.label_row~=nil then
table.insert(rows,panel.label_row(OF.lang.fill("Everybody sees these and everybody walks through them - @ at a time",G.MINE_MAX),170,190,215))end
if G.survey()=="mine"then
local half=G.pending
local text=OF.lang.t("+ Put one of your own here")if half~=nil and half.survey=="mine"then
text=OF.lang.fill("+ Finish your doorway '@' here",half.name)end
table.insert(rows,panel.gated_row("doorway_own",text,255,235,110,function()
local cj=G.pending
say(G.place((cj~=nil and cj.survey=="mine")and cj.name or G.suggested_name("mine")))end))end
for _,pair in ipairs(ci)do
local r,g,b=G.own_colour(pair.index)
local name=pair.name
local text=OF.lang.fill("Take away your '@'",name).."   ("..G.place_of(pair)..")"
local e9=function()say(G.remove_own(name))end
if panel.gated_confirm_row~=nil then
table.insert(rows,panel.gated_confirm_row("doorway_own","delowndoor"..name,text,r,g,b,e9))else
table.insert(rows,panel.gated_row("doorway_own",text,r,g,b,e9))end
end
if#ci>1 and panel.gated_confirm_row~=nil then
table.insert(rows,panel.gated_confirm_row("doorway_own","delownall",OF.lang.t("Take away all of your own doorways"),255,160,160,function()say(G.clear_own())end))end
end
return rows
end
