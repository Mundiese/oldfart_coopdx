OF=OF or{}
OF.shuffle=OF.shuffle or{}
local G=OF.shuffle
G.SEED_KEY="ofShuffleSeed"
function G.seed()
local value=gGlobalSyncTable[G.SEED_KEY]if type(value)~="number"then return 0 end
return value
end
function G.is_on()return G.seed()>0
end
function G.stands_down()return not OF.groups.free_here()end
local function T(cG)return(1103515245*cG+12345)%2147483648
end
local function bu(seed)
local map={}if seed<=0 then return map end
local order={}for _,course in ipairs(OF.COURSES or{})do
table.insert(order,course.level)end
local bw=seed%2147483648
for index=#order,2,-1 do
bw=T(bw)
local pick=(bw%(index-1))+1
order[index],order[pick]=order[pick],order[index]end
for index,course in ipairs(OF.COURSES or{})do
map[course.level]=order[index]end
return map
end
local N={[LEVEL_CASTLE]=true}
local bN={[LEVEL_CASTLE_COURTYARD]=true}
local cv={[LEVEL_CASTLE_GROUNDS]=true}
local function J(level,area,cU,cV)return{level=level,area=area,win=cU,die=cV}end
G.ENTRANCES={{key="bob",level=LEVEL_BOB,kind="course",floor=1,from=N,exit=J(LEVEL_CASTLE,1,0x32,0x64),painting="bob_painting"},{key="wf",level=LEVEL_WF,kind="course",floor=1,from=N,exit=J(LEVEL_CASTLE,1,0x34,0x66),painting="wf_painting"},{key="jrb",level=LEVEL_JRB,kind="course",floor=1,from=N,exit=J(LEVEL_CASTLE,1,0x35,0x67),painting="jrb_painting"},{key="ccm",level=LEVEL_CCM,kind="course",floor=1,from=N,exit=J(LEVEL_CASTLE,1,0x33,0x65),painting="ccm_painting"},{key="bbh",level=LEVEL_BBH,kind="course",floor=1,from=bN,exit=J(LEVEL_CASTLE_COURTYARD,1,0x0A,0x0B)},{key="hmc",level=LEVEL_HMC,kind="course",floor=2,from=N,exit=J(LEVEL_CASTLE,3,0x34,0x66),painting="hmc_painting"},{key="lll",level=LEVEL_LLL,kind="course",floor=2,from=N,exit=J(LEVEL_CASTLE,3,0x32,0x64),painting="lll_painting"},{key="ssl",level=LEVEL_SSL,kind="course",floor=2,from=N,exit=J(LEVEL_CASTLE,3,0x33,0x65),painting="ssl_painting"},{key="ddd",level=LEVEL_DDD,kind="course",floor=2,from=N,exit=J(LEVEL_CASTLE,3,0x35,0x67),painting="ddd_painting"},{key="sl",level=LEVEL_SL,kind="course",floor=3,from=N,exit=J(LEVEL_CASTLE,2,0x36,0x68),painting="sl_painting"},{key="wdw",level=LEVEL_WDW,kind="course",floor=3,from=N,exit=J(LEVEL_CASTLE,2,0x32,0x64),painting="wdw_painting"},{key="ttm",level=LEVEL_TTM,kind="course",floor=3,from=N,exit=J(LEVEL_CASTLE,2,0x34,0x66),painting="ttm_painting"},{key="thi",level=LEVEL_THI,area=1,kind="course",floor=3,from=N,exit=J(LEVEL_CASTLE,2,0x37,0x69),painting="thi_huge_painting",name="Tiny-Huge Island (huge)"},{key="ttc",level=LEVEL_TTC,kind="course",floor=3,from=N,exit=J(LEVEL_CASTLE,2,0x35,0x67),painting="ttc_painting"},{key="rr",level=LEVEL_RR,kind="course",floor=3,from=N,exit=J(LEVEL_CASTLE,2,0x3A,0x6C),at={2,-3412,2816,5886}},{key="thitiny",level=LEVEL_THI,area=2,kind="course",floor=3,from=N,split=true,exit=J(LEVEL_CASTLE,2,0x33,0x65),painting="thi_tiny_painting",name="Tiny-Huge Island (tiny)"},{key="pss",level=LEVEL_PSS,kind="secret",floor=1,from=N,exit=J(LEVEL_CASTLE,1,0x26,0x23),at={1,2013,768,-2014}},{key="sa",level=LEVEL_SA,kind="secret",floor=1,from=N,exit=J(LEVEL_CASTLE,1,0x27,0x28),at={1,1963,819,1280}},{key="totwc",level=LEVEL_TOTWC,kind="secret",floor=1,from=N,exit=J(LEVEL_CASTLE,1,0x26,0x23)},{key="moat",level=LEVEL_VCUTM,kind="secret",floor=1,from=cv,exit=J(LEVEL_CASTLE_GROUNDS,1,0x08,0x06),at={1,-3379,-815,-2025}},{key="cotmc",level=LEVEL_COTMC,kind="secret",floor=2,from={[LEVEL_HMC]=true},exit=J(LEVEL_CASTLE,3,0x34,0x66)},{key="wmotr",level=LEVEL_WMOTR,kind="secret",floor=3,from=N,exit=J(LEVEL_CASTLE,2,0x38,0x6D),at={2,3002,2816,5886}},{key="bitdw",level=LEVEL_BITDW,kind="bowser",floor=1,from=N,exit=J(LEVEL_CASTLE,1,nil,0x25),at={1,-5513,512,-4324}},{key="bitfs",level=LEVEL_BITFS,kind="bowser",floor=2,from=N,exit=J(LEVEL_CASTLE,3,nil,0x68),at={3,4147,-1280,1997}},{key="bits",level=LEVEL_BITS,kind="bowser",floor=3,from=N,exit=J(LEVEL_CASTLE,2,nil,0x6B),at={2,-230,4813,-3352}},}G.BY_KEY={}for _,entry in ipairs(G.ENTRANCES)do
G.BY_KEY[entry.key]=entry
entry.from=entry.from or N
end
function G.entrance_name(entry)if entry==nil then return"Unknown"end
if entry.name~=nil then return entry.name end
return OF.util.level_name(entry.level)end
G.SHORT={thi="Tiny-Huge (huge)",thitiny="Tiny-Huge (tiny)",pss="The secret slide",sa="The secret aquarium",totwc="The Wing Cap tower",moat="The Vanish Cap moat",cotmc="The Metal Cap cavern",wmotr="Over the rainbow",bitdw="Bowser: Dark World",bitfs="Bowser: Fire Sea",bits="Bowser: the Sky",}
function G.short_name(entry)if entry~=nil and G.SHORT[entry.key]~=nil then
return G.SHORT[entry.key]end
return G.entrance_name(entry)end
G.POOLS={{name="The courses"},{name="The courses, Tiny-Huge Island's two paintings apart"},{name="The courses and the secret stages"},{name="Everything, Bowser's stages too"},}G.LABELS={"truth","blind","lies"}G.SHAPE_KEY="ofShuffleShape"G.EXITS={"back","third"}
local function shape()
local value=gGlobalSyncTable[G.SHAPE_KEY]if type(value)~="number"or value<0 then return 0,0,0,0 end
value=math.floor(value)
local b1=value%10
local bb=math.floor(value/10)%10
local bx=math.floor(value/100)%10
if b1>#G.POOLS-1 then b1=0 end
if bb>#G.LABELS-1 then bb=0 end
if bx>#G.EXITS-1 then bx=0 end
return b1,bb,bx
end
function G.pool()local cO=shape();return cO end
function G.labels()
local _,cw=shape()return G.LABELS[cw+1]end
function G.exits()
local _,_,cH=shape()return G.EXITS[cH+1]end
function G.set_shape(bd,aB,aO)if not OF.util.is_host()then return false,"Only the host."end
if G.stands_down()then
return false,"A round or a run has the castle out on loan."end
bd=math.floor(tonumber(bd)or 0)aB=math.floor(tonumber(aB)or 0)aO=math.floor(tonumber(aO)or 0)if bd<0 or bd>#G.POOLS-1 then return false,"No such draw."end
if aB<0 or aB>#G.LABELS-1 then return false,"No such draw."end
if aO<0 or aO>#G.EXITS-1 then return false,"No such draw."end
OF.util.publish(G.SHAPE_KEY,bd+10*aB+100*aO)return true
end
G.KINDS_POOL=100
G.KIND_BITS={course=1,secret=2,bowser=4}G.DOORS_BIT=8
local function aX(value,bit)return math.floor((tonumber(value)or 0)/bit)%2==1
end
G.has_bit=aX
function G.kinds_of(bz)bz=tonumber(bz)or 0
if bz<G.KINDS_POOL then return nil end
return bz-G.KINDS_POOL
end
local function U(bA)
local list={}
local ci=G.kinds_of(bA)for _,entry in ipairs(G.ENTRANCES)do
local kind=entry.kind
local wanted
if ci~=nil then
local bit=G.KIND_BITS[kind]wanted=bit~=nil and aX(ci,bit)else
wanted=(kind=="course"and(not entry.split or bA>=1))or(kind=="secret"and bA>=2)or(kind=="bowser"and bA>=3)end
if wanted then list[#list+1]=entry end
end
return list
end
G.pool_entries=U
local function bp(list,cI)for index,entry in ipairs(list)do
local to=cI[index]if entry.key=="bob"and to.kind~="course"then return false end
if entry.key=="cotmc"and to.level==LEVEL_HMC then return false end
if entry.key=="bitfs"and to.level==LEVEL_DDD then return false end
if to.kind=="bowser"and entry.floor<to.floor then return false end
end
return true
end
local function a4(seed,b2)
local list=U(b2)
local aP=(seed*7+b2)%2147483648
for _=1,200 do
local order={}for index=1,#list do order[index]=index end
for index=#order,2,-1 do
aP=T(aP)
local pick=(aP%(index-1))+1
order[index],order[pick]=order[pick],order[index]end
local bB={}for index=1,#list do bB[index]=list[order[index]]end
if bp(list,bB)then
local cj={}for index,entry in ipairs(list)do cj[entry.key]=bB[index]end
return cj
end
aP=T(aP+1)end
if b2>1 then return a4(seed,1)end
return{}end
G.REGIONS={"G","A","U","B","C"}
local aC={[1]="A",[2]="B",[3]="U"}G.DOORS={{key="front",region="G",out={level=LEVEL_CASTLE_GROUNDS,area=1,nodes={0x00,0x01}},back={level=LEVEL_CASTLE,area=1,nodes={0x00,0x01}}},{key="yard",region="C",out={level=LEVEL_CASTLE_COURTYARD,area=1,nodes={0x01}},back={level=LEVEL_CASTLE,area=1,nodes={0x02}}},{key="up",region="U",lock=2,out={level=LEVEL_CASTLE,area=2,nodes={0x00,0x01}},back={level=LEVEL_CASTLE,area=1,nodes={0x03,0x04}}},{key="down",region="B",lock=1,out={level=LEVEL_CASTLE,area=3,nodes={0x00,0x01}},back={level=LEVEL_CASTLE,area=1,nodes={0x05,0x06}}},}
local bf={G={level=LEVEL_CASTLE_GROUNDS,area=1},C={level=LEVEL_CASTLE_COURTYARD,area=1},U={level=LEVEL_CASTLE,area=2},B={level=LEVEL_CASTLE,area=3},}
local function aK(ck,target)for key,to in pairs(ck)do
if to==target then return G.BY_KEY[key]end
end
if ck[target.key]==nil then return target end
return nil
end
local function aD(entry,cl,cm)if entry==nil then return nil end
if entry.from[LEVEL_CASTLE_GROUNDS]then return"G"end
if entry.from[LEVEL_CASTLE_COURTYARD]then return"C"end
if entry.from[LEVEL_CASTLE]then return aC[entry.floor]or"A"end
if(cm or 0)<3 and entry.from[LEVEL_HMC]then
return aD(aK(cl,G.BY_KEY.hmc),cl,(cm or 0)+1)end
return aC[entry.floor]or"A"end
G.region_of=aD
function G.finishable(a7,bO)a7=a7 or{}
local aH,keys={G=true,A=true},{}
local function al(key)
local stage=G.BY_KEY[key]return aD(aK(a7,stage),a7)end
local cx,cy=al("bitdw"),al("bitfs")
local changed=true
while changed do
changed=false
for _,bC in ipairs(G.DOORS)do
local to=(bO~=nil and bO[bC.key])or bC.region
if not aH[to]and(bC.lock==nil or keys[bC.lock])then
aH[to]=true
changed=true
end
end
if cx~=nil and aH[cx]and not keys[1]then keys[1]=true;changed=true end
if cy~=nil and aH[cy]and not keys[2]then keys[2]=true;changed=true end
end
for _,region in ipairs(G.REGIONS)do
if not aH[region]then return false end
end
local cn=al("bits")return keys[1]==true and keys[2]==true and cn~=nil and aH[cn]==true
end
local function aM(list,cJ)
local co={}for index,entry in ipairs(list)do
local to=cJ[index]if entry.key=="bob"and to.kind~="course"then return false end
if entry.key=="cotmc"and to.level==LEVEL_HMC then return false end
if entry.key=="bitfs"and to.level==LEVEL_DDD then return false end
if to.key=="bits"and entry.floor<=1 then return false end
co[entry.key]=to
end
return G.finishable(co,nil)end
local function bD(seed,cp)
local list=U(G.KINDS_POOL+cp)if#list<2 then return{}end
local aQ=(seed*7+G.KINDS_POOL+cp)%2147483648
for _=1,200 do
local order={}for index=1,#list do order[index]=index end
for index=#order,2,-1 do
aQ=T(aQ)
local pick=((aQ//65536)%(index-1))+1
order[index],order[pick]=order[pick],order[index]end
local bE={}for index=1,#list do bE[index]=list[order[index]]end
if aM(list,bE)then
local cq={}for index,entry in ipairs(list)do cq[entry.key]=bE[index]end
return cq
end
aQ=T(aQ+1)end
return{}end
function G.deal_doors(seed,cK)
local a8=G.DOORS
local aR=(seed*13+G.DOORS_BIT)%2147483648
for _=1,200 do
local order={}for index=1,#a8 do order[index]=index end
for index=#order,2,-1 do
aR=T(aR)
local pick=((aR//65536)%(index-1))+1
order[index],order[pick]=order[pick],order[index]end
local to,regions={},{}for index,cz in ipairs(a8)do
to[cz.key]=a8[order[index]]regions[cz.key]=a8[order[index]].region
end
if G.finishable(cK,regions)then return to end
aR=T(aR+1)end
return{}end
local function av(seed,b3)if seed<=0 then return{}end
local cr=G.kinds_of(b3)if cr~=nil then
local aE=cr%G.DOORS_BIT
if aE==G.KIND_BITS.course then return av(seed,0)end
if aE==0 then return{}end
return bD(seed,aE)end
if b3<=0 then
local aY={}for _,entry in ipairs(G.ENTRANCES)do
if entry.kind=="course"and not entry.split then
aY[entry.level]=entry
end
end
local aS={}for from,to in pairs(bu(seed))do
local entry=aY[from]if entry~=nil then aS[entry.key]=aY[to]end
end
if aS.thi~=nil then aS.thitiny=aS.thi end
return aS
end
return a4(seed,b3)end
local aw={seed=-1,pool=-1,byKey={}}
function G.deal_with(seed,b4)if aw.seed~=seed or aw.pool~=b4 then
aw={seed=seed,pool=b4,byKey=av(seed,b4)}end
return aw.byKey
end
function G.deal()return G.deal_with(G.seed(),G.pool())end
G.RACE_POOL=0
function G.race_pool(a9)a9=math.floor(tonumber(a9)or 0)if a9==G.KIND_BITS.course then return G.RACE_POOL end
return G.KINDS_POOL+a9
end
function G.in_force()if not G.vanilla_castle()then
local layout,why=G.hack_layout()if layout==nil then
G.tell_off(why)return 0,0,"back"end
end
local race=0
if OF.util.asks(OF.speedrun,"rando_seed")then race=OF.speedrun.rando_seed()or 0 end
if race>0 then
local bF=G.KIND_BITS.course
if OF.util.asks(OF.speedrun,"rando_kinds")then
bF=OF.speedrun.rando_kinds()or bF
end
return race,G.race_pool(bF),"back"end
if not G.is_on()or G.stands_down()then return 0,0,"back"end
return G.seed(),G.pool(),G.exits()end
function G.map()
local map={}if not G.vanilla_castle()then
for from,to in pairs(G.hack_deal(G.seed()))do map[from]=to.level end
return map
end
for key,to in pairs(G.deal())do
local entry=G.BY_KEY[key]if entry~=nil and not entry.split then map[entry.level]=to.level end
end
return map
end
function G.behind(b5)
local to=G.map()[b5]if to==nil then return nil end
return OF.util.level_name(to)end
function G.spoiler()
local rows={}if not G.vanilla_castle()then
local layout=G.hack_layout()
local map=G.hack_deal(G.seed())for _,c in ipairs(layout~=nil and layout.courses or{})do
local to=map[c.level]if to~=nil then
rows[#rows+1]={from=OF.util.course_name(c.course),to=OF.util.course_name(to.course)}end
end
return rows
end
local cL=G.deal()for _,entry in ipairs(U(G.pool()))do
local to=cL[entry.key]if to~=nil then
rows[#rows+1]={from=G.short_name(entry),to=G.short_name(to)}end
end
return rows
end
local function bq(here,bP,b6,cP)for _,entry in ipairs(G.ENTRANCES)do
if entry.level==bP and entry.from[here]then
if entry.area==nil or cP==0 then
if not entry.split then return entry end
elseif entry.area==b6 then
return entry
end
end
end
return nil
end
local O=nil
function G.entered()return O end
function G.forget_entered()O=nil end
local function bQ(here,bR,b7,aF)for _,entry in ipairs(G.ENTRANCES)do
local exit=entry.exit
if entry.level==here and exit.level==bR and exit.area==b7 then
if exit.win~=nil and aF==exit.win then return"win"end
if aF==exit.die then return"die"end
end
end
return nil
end
local function bg(level)return level==LEVEL_CASTLE or level==LEVEL_CASTLE_GROUNDS
or level==LEVEL_CASTLE_COURTYARD
end
function G.redirect(here,ab,am,ad,bh,arg)
local seed,aZ,cM=G.in_force()if seed<=0 then
O=nil
return nil
end
if not G.vanilla_castle()then
return G.hack_redirect(seed,here,bh,ab,am,ad)end
local cs=G.kinds_of(aZ)if cs~=nil and aX(cs,G.DOORS_BIT)then
local cA=G.door_redirect(seed,aZ,here,bh,ab,am,ad,arg)if cA~=nil then return cA end
end
local from=bq(here,ab,am,aZ)if from~=nil then
local to=G.deal_with(seed,aZ)[from.key]if to==nil or to==from then return nil end
local area=1
if aZ>=1 and to.area~=nil then area=to.area end
O={to=to.level,toKey=to.key,exit=from.exit}return{destLevel=to.level,destArea=area,destWarpNode=0x0A}end
if O~=nil and bg(ab)then
local was=O
O=nil
if here~=was.to then return nil end
local kind=bQ(here,ab,am,ad)if kind==nil then return nil end
local exit=was.exit
if cM=="third"and was.toKey~=nil then
local bG=G.deal_with(seed,aZ)[was.toKey]if bG~=nil and bG.exit~=nil then exit=bG.exit end
end
local b8=exit.die
if kind=="win"and exit.win~=nil then b8=exit.win end
if exit.level==ab and exit.area==am and b8==ad then
return nil
end
return{destLevel=exit.level,destArea=exit.area,destWarpNode=b8}end
return nil
end
function G.vanilla_castle()if not OF.util.asks(OF.romhack,"shuffle_ok")then return true end
return OF.romhack.shuffle_ok()==true
end
function G.hack_layout()if G.vanilla_castle()then return nil end
if not OF.util.asks(OF.romhack,"layout")then
return nil,"This romhack's castle cannot be read, so the entrances stay where they are."end
local layout=OF.romhack.layout()if not layout.ok then return nil,layout.reason end
return layout
end
local aq={seed=-1,layout=nil,map={}}
function G.hack_deal(seed)seed=math.floor(tonumber(seed)or 0)
local layout=G.hack_layout()if seed<=0 or layout==nil then return{}end
if aq.seed==seed and aq.layout==layout then return aq.map end
local groups,counts={},{}for _,c in ipairs(layout.courses)do
if groups[c.stars]==nil then
groups[c.stars]={}counts[#counts+1]=c.stars
end
local g=groups[c.stars]g[#g+1]=c
end
table.sort(counts)
local map={}
local bH=(seed*11+7)%2147483648
for _,n in ipairs(counts)do
local group=groups[n]table.sort(group,function(a,b)return a.course<b.course end)
local order={}for index=1,#group do order[index]=index end
for index=#order,2,-1 do
bH=T(bH)
local pick=((bH//65536)%(index-1))+1
order[index],order[pick]=order[pick],order[index]end
for index,c in ipairs(group)do map[c.level]=group[order[index]]end
end
aq={seed=seed,layout=layout,map=map}return map
end
function G.back_spot(level,area)
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.area==nil or m.pos==nil then return nil end
local bi=m.area.warpNodes
local best,aN=nil,nil
for _=1,64 do
if bi==nil then break end
local o=bi.object
local w=bi.node
if o~=nil and w~=nil then
local dx,dy,dz=o.oPosX-m.pos.x,o.oPosY-m.pos.y,o.oPosZ-m.pos.z
local d=dx*dx+dy*dy+dz*dz
if aN==nil or d<aN then best,aN=w.id,d end
end
bi=bi.next
end
if best==nil then return nil end
return{level=level,area=area or 1,node=best}end
function G.hack_redirect(seed,here,b9,ag,ca,bj)
local rh=OF.romhack
if rh.is_hub(here)then
if rh.is_hub(ag)then return nil end
local to=G.hack_deal(seed)[ag]if to==nil or to.level==ag then
O=nil
return nil
end
O={hack=true,to=to.level,back=G.back_spot(here,b9)}
local e=to.entry
return{destLevel=e.level,destArea=e.area,destWarpNode=e.node}end
if O~=nil and O.hack and rh.is_hub(ag)then
local was=O
O=nil
local b=was.back
if here~=was.to or b==nil then return nil end
if b.level==ag and b.area==ca and b.node==bj then return nil end
return{destLevel=b.level,destArea=b.area,destWarpNode=b.node}end
return nil
end
local a_=false
function G.tell_off(why)if a_ or G.seed()<=0 then return false end
a_=true
OF.util.chat(why or"The entrances stay where they are on this romhack.","warn")return true
end
function G.forget_told()a_=false end
local ax={seed=-1,pool=-1,to={}}
function G.doors_with(seed,cb)if ax.seed~=seed or ax.pool~=cb then
ax={seed=seed,pool=cb,to=G.deal_doors(seed,G.deal_with(seed,cb))}end
return ax.to
end
local function bs(nodes,cQ)for index,value in ipairs(nodes)do
if value==cQ then return index end
end
return nil
end
function G.door_redirect(seed,cR,here,ay,a5,bk,aG,arg)if arg~=nil and math.floor((tonumber(arg)or 0)/4)%2~=1 then return nil end
local to=G.doors_with(seed,cR)if next(to)==nil then return nil end
for _,cc in ipairs(G.DOORS)do
local out=cc.out
if here==LEVEL_CASTLE and(ay==nil or ay==1)and a5==out.level and bk==out.area then
local cB=bs(out.nodes,aG)
local aT=to[cc.key]if cB~=nil and aT~=nil and aT~=cc then
local nodes=aT.out.nodes
return{destLevel=aT.out.level,destArea=aT.out.area,destWarpNode=nodes[math.min(cB,#nodes)]}end
end
end
for _,bI in ipairs(G.DOORS)do
local place=bf[bI.region]
local back=bI.back
if place~=nil and here==place.level and(ay==nil or ay==place.area)and a5==back.level and bk==back.area then
local cC=bs(back.nodes,aG)if cC~=nil then
for _,from in ipairs(G.DOORS)do
if to[from.key]==bI and from~=bI then
local nodes=from.back.nodes
return{destLevel=from.back.level,destArea=from.back.area,destWarpNode=nodes[math.min(cC,#nodes)]}end
end
end
end
end
return nil
end
local aL=0.5
local aU=5000
local aj={x=0,y=0,z=0}
local P={x=0,y=0,z=0}
function G.painting_middle(painting)if painting==nil then return nil end
local size=painting.size or 614
local half=size*0.5
local yaw=math.rad(painting.yaw or 0)return painting.posX+half*math.cos(yaw),painting.posY+half,painting.posZ-half*math.sin(yaw)end
function G.drawn_at(x,y,z)if not OF.util.asks(OF.warp,"picture_scaled")then return x,y,z end
local scaled,fx,fy,fz=OF.warp.picture_scaled()if not scaled then return x,y,z end
return x*fx,y*fy,z*fz
end
function G.plates()
local ao={}if not G.is_on()or G.stands_down()then return ao end
if not G.vanilla_castle()then return ao end
local bS=G.labels()if bS=="blind"then return ao end
local cS=gNetworkPlayers[0]if cS==nil then return ao end
local here=cS.currLevelNum
local area=cS.currAreaIndex
local ct=G.deal()if bS=="lies"then
ct=av((G.seed()%9000)+1001,G.pool())end
for _,entry in ipairs(U(3))do
local to=ct[entry.key]if to~=nil and entry.from~=nil and entry.from[here]==true then
local x,y,z=nil,nil,nil
if entry.painting~=nil and gPaintingValues~=nil and here==LEVEL_CASTLE then
local painting=gPaintingValues[entry.painting]if painting~=nil and painting.posX~=nil
and G.PAINTING_AREA[entry.painting]==area then
x,y,z=G.painting_middle(painting)end
elseif entry.at~=nil and entry.at[1]==area then
x,y,z=entry.at[2],entry.at[3]+160,entry.at[4]end
if x~=nil then
x,y,z=G.drawn_at(x,y,z)ao[#ao+1]={entry=entry,x=x,y=y,z=z,text=G.entrance_name(to)}end
end
end
return ao
end
G.PAINTING_AREA={bob_painting=1,ccm_painting=1,wf_painting=1,jrb_painting=1,wdw_painting=2,thi_tiny_painting=2,ttm_painting=2,ttc_painting=2,sl_painting=2,thi_huge_painting=2,lll_painting=3,ssl_painting=3,hmc_painting=3,ddd_painting=3,}
local function a6()if not G.is_on()then return end
if OF.util.menu_has_screen()then return end
local me=gMarioStates[0]if me==nil or me.pos==nil then return end
local bT=G.plates()if#bT==0 then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)for _,plate in ipairs(bT)do
local dx,dy,dz=plate.x-me.pos.x,plate.y-me.pos.y,plate.z-me.pos.z
local off=math.sqrt(dx*dx+dy*dy+dz*dz)if off<aU then
aj.x,aj.y,aj.z=plate.x,plate.y,plate.z
if OF.util.world_screen(aj,P)then
local ba=math.floor(255*(1-off/aU))
local H=OF.hud
if H~=nil and type(H.plate)=="function"and type(H.measure)=="function"and type(H.menu_text_mid)=="function"then
local w,h=(H.measure(plate.text,"caption")or 0)+16,22
H.plate(P.x-w*0.5,P.y-h*0.5,w,h,{alpha=ba/255,lit=true})H.menu_text_mid(plate.text,P.x,P.y,"caption","gold",ba,"center")else
local width,height=OF.util.text_size(plate.text,aL)
OF.util.plate(P.x-width*0.5-4,P.y-height*0.5-2,width+8,height+4,{alpha=ba})
OF.util.text(plate.text,P.x-width*0.5,P.y-height*0.5,aL,255,230,120,ba)end
end
end
end
end
hook_event(HOOK_ON_HUD_RENDER,a6,{group="FREE"})G.FACES={}for _,key in ipairs({"bob","ccm","wf","jrb","lll","ssl","wdw","ttm","ttc","sl"})do
G.FACES[key]={top="of_pnt_"..key.."_top",bottom="of_pnt_"..key.."_bottom",env="of_pnt_"..key.."_env"}end
for _,pair in ipairs({{"bbh","bbh"},{"hmc","hmc"},{"ddd","ddd"},{"rr","rr"},{"pss","pss"},{"sa","sa"},{"totwc","wc"},{"moat","vc"},{"cotmc","cotmc"},{"wmotr","wmotr"},{"bitdw","bitdw"},{"bitfs","bitfs"},{"bits","bits"},{"thi","thihuge"},{"thitiny","thitiny"},})do
local br,a0=pair[1],pair[2]G.FACES[br]={top="of_pnt_"..a0.."_top",bottom="of_pnt_"..a0.."_bottom",env="of_pnt_"..a0.."_env"}end
G.FACE_TARGETS={bob=COURSE_BOB,ccm=COURSE_CCM,wf=COURSE_WF,jrb=COURSE_JRB,lll=COURSE_LLL,ssl=COURSE_SSL,wdw=COURSE_WDW,ttm=COURSE_TTM,ttc=COURSE_TTC,sl=COURSE_SL,}G.ENV_TARGETS={hmc="inside_castle_seg7_texture_07016800",ddd="inside_castle_seg7_texture_07017000",}G.HIDDEN_FACES={ssl=COURSE_SSL,sl=COURSE_SL}
function G.hidden_faces_wanted()if not OF.util.asks(OF.rules,"value")then return false end
return OF.rules.value("hiddenfaces")==1
end
function G.painting_swap_on()return OF.util.asks(OF.modifiers,"is_on")and OF.modifiers.is_on("paintswap")==true
end
function G.own_faces()
local own={}
local function cd(key)own[key]={key=key}end
for key in pairs(G.FACE_TARGETS)do cd(key)end
for key in pairs(G.ENV_TARGETS)do cd(key)end
for _,key in pairs(G.SPLIT_PAINTINGS)do cd(key)end
return own
end
function G.faces()
local out={}G.splitWanted={}if G.stands_down()then return out end
if not G.vanilla_castle()then return out end
local cW=gNetworkPlayers[0]if cW==nil or cW.currLevelNum~=LEVEL_CASTLE then return out end
if OF.util==nil or type(OF.util.PAINTINGS)~="table"then return out end
local aI=nil
local ce=G.painting_swap_on()if G.is_on()then
local bU=G.labels()if bU=="blind"then return out end
aI=G.deal()if bU=="lies"then
aI=av((G.seed()%9000)+1001,G.pool())end
local bJ=aI
if ce then
bJ=G.own_faces()for key,to in pairs(aI)do bJ[key]=to end
end
G.dealt_faces(bJ,out,G.splitWanted,ce)elseif ce then
G.dealt_faces(G.own_faces(),out,G.splitWanted,true)end
if G.hidden_faces_wanted()then
for key,course in pairs(G.HIDDEN_FACES)do
local to=aI~=nil and aI[key]or nil
local aV=OF.util.PAINTINGS[course]
local face=G.FACES[key]if aV~=nil and face~=nil and out[aV.top]==nil
and(to==nil or to.key==key)then
out[aV.top]=face.top
out[aV.bottom]=face.bottom
end
end
end
return out
end
function G.vanilla_key(a1)
local cZ=OF.util
if cZ==nil or cZ.VANILLA_ART_BY_KEY==nil or cZ.VANILLA_ART_BY_KEY[a1 or""]==nil then return nil end
if cZ.vanilla_painting(a1)==nil then return nil end
return a1
end
function G.face_infos(bt)
local vk=G.vanilla_key(bt)if vk~=nil then
local bV=OF.util.PAINTINGS[OF.util.VANILLA_ART_BY_KEY[vk]]
local bottom=OF.retint.copy(bV.bottom)
local top=OF.retint.copy(bV.top)if bottom~=nil and top~=nil then return bottom,top,OF.util.vanilla_painting(vk)end
end
local face=G.FACES[bt]if face==nil then return nil end
return face.bottom,face.top,face.env
end
function G.dealt_faces(bK,out,split,bW)for key,target in pairs(G.ENV_TARGETS)do
local to=bK[key]
local face=to~=nil and G.FACES[to.key]or nil
if face~=nil and(to.key~=key or bW==true)then
local _,_,cX=G.face_infos(to.key)out[target]=cX or face.env
end
end
for key,course in pairs(G.FACE_TARGETS)do
local to=bK[key]
local bl=OF.util.PAINTINGS[course]if to~=nil and bl~=nil then
local face=G.FACES[to.key]
local cT=to.key==key and G.vanilla_key(key)~=nil
if face~=nil and(to.key~=key or bW==true)and not cT then
local bottom,top=G.face_infos(to.key)out[bl.top]=top
out[bl.bottom]=bottom
end
end
end
if split~=nil then
for field,key in pairs(G.SPLIT_PAINTINGS)do
local to=bK[key]if to~=nil and G.FACES[to.key]~=nil and G.vanilla_key(to.key)~="thi"then
split[field]=to.key
end
end
end
return out
end
G.SPLIT_PAINTINGS={thi_huge_painting="thi",thi_tiny_painting="thitiny"}
local X,ai={},{}
local function aJ(field)
local bX=gPaintingValues
local painting=bX~=nil and bX[field]or nil
if painting==nil then return nil end
local cu=painting.textureArray
if cu==nil then return nil end
return cu
end
function G.split_face(field,a2)
local az=aJ(field)if az==nil then return false end
if a2==nil then
local kept=ai[field]if kept~=nil then
az[1],az[2]=kept[1],kept[2]end
X[field]=nil
return true
end
local aA,bL=G.face_infos(a2)if aA==nil then return false end
local bottom=type(aA)=="table"and aA or get_texture_info(aA)
local top=type(bL)=="table"and bL or get_texture_info(bL)if bottom==nil or top==nil or bottom.texture==nil or top.texture==nil then
return false
end
if ai[field]==nil then
ai[field]={az[1],az[2]}end
az[1],az[2]=bottom.texture,top.texture
X[field]=a2
return true
end
function G.split_faces_off()for field in pairs(X)do G.split_face(field,nil)end
X={}end
local R={}
function G.show_faces(force)
local wanted=G.faces()
local changed=0
for target,cN in pairs(R)do
if wanted[target]==nil then
OF.retint.claim("paintings",target,nil)R[target]=nil
changed=changed+1
elseif wanted[target]~=cN then
R[target]=nil
end
end
for target,aa in pairs(wanted)do
if force==true or R[target]~=aa then
local cD=type(aa)=="table"and aa or get_texture_info(aa)if cD~=nil then
OF.retint.claim("paintings",target,cD,force==true)R[target]=aa
changed=changed+1
end
end
end
local split=G.splitWanted or{}for field in pairs(X)do
if split[field]==nil then
G.split_face(field,nil)changed=changed+1
end
end
for field,key in pairs(split)do
if(force==true or X[field]~=key)and G.split_face(field,key)then
changed=changed+1
end
end
return changed
end
function G.hide_faces()for target in pairs(R)do OF.retint.claim("paintings",target,nil)end
R={}G.split_faces_off()end
local ae=0
local bn=nil
function G.face_tick()
local cE=G.stands_down()if cE~=bn then
bn=cE
ae=0
return G.show_faces(true)end
ae=ae+1
if ae<15 then return end
ae=0
G.show_faces()end
hook_event(HOOK_ON_EXIT,function()G.hide_faces()end,{group="FREE"})
function G.faces_now()ae=0
return G.show_faces(true)end
hook_event(HOOK_ON_LEVEL_INIT,function()G.faces_now()end,{group="FREE"})hook_event(HOOK_ON_WARP,function()G.faces_now()end,{group="FREE"})
local function aW(avoid)
local now=(OF.util.optional("get_time",0)or 0)+math.floor(((OF.util.optional("get_global_timer",0)or 0))%100000)
local seed=(T(now)%9000)+1000
if avoid~=nil and seed==avoid then
seed=(T(seed)%9000)+1000
end
return seed
end
local ap=false
local ak={}
function G.drifting()return ap end
local function ah(on)ap=on and true or false
ak={}if ap then G.watch_seats()end
end
function G.drift(on)if not OF.util.is_host()then return false,"Only the host."end
if not OF.groups.free_here()then
return false,"A round or a run has the castle out on loan."end
ah(on)return true
end
local function bM(np)if np==nil or not np.connected then return nil end
local level,area=np.currLevelNum,np.currAreaIndex
if type(level)~="number"or type(area)~="number"then return nil end
if level<=0 then return nil end
return tostring(level)..":"..tostring(area)end
function G.watch_seats()
local moved=false
for index=0,(MAX_PLAYERS or 16)-1 do
local cY=gNetworkPlayers[index]
local place=bM(cY)if place==nil then
ak[index]=nil
elseif ak[index]==nil then
ak[index]=place
elseif ak[index]~=place then
ak[index]=place
if cY.currLevelNum~=LEVEL_CASTLE then moved=true end
end
end
return moved
end
local function cF()
local seed=G.seed()if seed<=0 then return false end
if not OF.groups.free_here()then return false end
OF.util.publish(G.SEED_KEY,aW(seed))return true
end
function G.drift_tick()if not ap then return false end
if not OF.util.is_host()then return false end
if not G.watch_seats()then return false end
return cF()end
hook_event(HOOK_UPDATE,function()G.drift_tick()G.face_tick()end,{group="FREE"})
function G.roll(wanted)if not OF.util.is_host()then return false,"Only the host."end
if not OF.groups.free_here()then
return false,"A round or a run has the castle out on loan."end
local seed=tonumber(wanted)if seed==nil then seed=aW()end
seed=math.floor(seed)if seed<1 then return false,"A seed is a number above zero."end
if not G.vanilla_castle()then
local layout,why=G.hack_layout()if layout==nil then return false,why end
end
ah(false)
OF.util.publish(G.SEED_KEY,seed)return true
end
function G.borrow_seed(seed)if not OF.util.is_host()then return false end
seed=math.floor(tonumber(seed)or 0)if seed<0 then return false end
if G.seed()==seed then return false end
OF.util.publish(G.SEED_KEY,seed)return true
end
function G.capture()
local bY=gGlobalSyncTable[G.SHAPE_KEY]return{seed=G.seed(),shape=(type(bY)=="number")and bY or 0,drift=ap==true}end
function G.put_back(a3)if not OF.util.is_host()then return false end
if type(a3)~="table"then return false end
ah(false)O=nil
local bZ=gGlobalSyncTable[G.SHAPE_KEY]if(type(bZ)=="number"and bZ or 0)~=(a3.shape or 0)then
OF.util.publish(G.SHAPE_KEY,a3.shape or 0)end
if G.seed()~=(a3.seed or 0)then
OF.util.publish(G.SEED_KEY,a3.seed or 0)end
if a3.drift then ah(true)end
return true
end
function G.off()if not OF.util.is_host()then return false,"Only the host."end
if not OF.groups.free_here()then
return false,"A round or a run has the castle out on loan."end
ah(false)O=nil
OF.util.publish(G.SEED_KEY,0)
local b_=gGlobalSyncTable[G.SHAPE_KEY]if type(b_)=="number"and b_~=0 then
OF.util.publish(G.SHAPE_KEY,0)end
return true
end
local function cf(here,b0,cg,bo,ch,arg,group)if group~=OF.groups.FREE then
local race=0
if OF.util.asks(OF.speedrun,"rando_seed")then race=OF.speedrun.rando_seed()or 0 end
if race<=0 then return nil end
end
return G.redirect(here,b0,cg,bo,ch,arg)end
if OF.groups~=nil and type(OF.groups.add_rewriter)=="function"then
OF.groups.add_rewriter("shuffle",cf,{[OF.groups.FREE]=true,[OF.groups.RUN]=true})end
