OF=OF or{}
local J="in the fight"
local ay="out"
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local eJ=ACT_FLAG_STATIONARY or(1<<9)
local ep=ACT_FLAG_AIR or(1<<11)
local cL=ACT_FLAG_ATTACKING or(1<<23)
local ae=999
local bu={
punch={d=8,bkb=10,kbg=100},
kick={d=12,bkb=20,kbg=80},
jumpkick={d=12,bkb=22,kbg=85},
dive={d=10,bkb=25,kbg=75},
slidekick={d=11,bkb=30,kbg=70},
pound={d=16,bkb=25,kbg=75},
poundland={d=8,bkb=40,kbg=40},
bomb={d=20,bkb=60,kbg=80,away=true},
fthrow={d=8,bkb=60,kbg=60,angle=40},
bthrow={d=11,bkb=65,kbg=75,angle=42},
uthrow={d=7,bkb=70,kbg=50,angle=88},
dthrow={d=6,bkb=55,kbg=30,angle=72},
hammer={d=12,bkb=50,kbg=80,angle=65},
}
local dF=0.7
local cX=200
local d6=2500
local dG=40
local bE=38
local aK=60
local bw=88
local cM=0.22
local bY=1.25
local bZ=8
local bx=25
local fT=1.5
local eq=512
local cY={most=19,accel=1.9}
local bf=90
local a7={three=3,one=1,two=2,four=4,five=5}
local aS=3
local bP={auto=2,two=2,three=3,five=5,seven=7}
local a_=2
local aM=3072
local aT=aM+1000
local bz=3000
local b_={
[LEVEL_BOWSER_1]={x=0,z=0,y=307},
[LEVEL_BOWSER_2]={x=0,z=0,y=1229,lava=true,lavaY=-1023},
[LEVEL_BOWSER_3]={x=0,z=0,y=307},
}
local dM=300
local cl=400
local a8={}
function OF.gm_ko_lava_line(level)
local box=b_[level]
if box==nil or not box.lava then return nil end
if a8[level]~=nil then return a8[level]end
local h=OF.util.optional("find_floor_height",nil,box.x+aM+600,box.y+200,box.z)
if(type(h)~="number"or h<-10000 or h>box.y)and box.lavaY~=nil then h=box.lavaY end
if type(h)~="number"or h<-10000 or h>box.y then return nil end
local line=math.min(h+dM,box.y-cl)
a8[level]=line
return line
end
function OF.gm_ko_forget_lava()a8={}end
OF.gamemodes.hook("knockout",HOOK_ON_LEVEL_INIT,function()a8={}end)
local a9=2500
local bF=2.5
local cm={["4"]=400,["1"]=100,["2"]=200,["3"]=300,["5"]=500,
["7"]=750,["9"]=999}
local bQ=400
local db=20
local b0=20
local cn={hi=120,mid=60,max=200}
local co=120
local b1={hi=70,mid=40,max=120}
local b2=70
local cu=0x4000
local bV=-0x8000
local cf=0
local bC=0
local bG=260
local bi=1600
local cg={
[LEVEL_BOWSER_1]=true,
[LEVEL_BOWSER_2]=true,
[LEVEL_BOWSER_3]=true,
}
OF.gm_ko_lanes={
{key="castle_grounds:1",level=LEVEL_CASTLE_GROUNDS,area=1,name="Castle Grounds",shape="flat",
z=-6500,y=2904,x0=-2550,x1=2550,side=-1,camFar=4600,floor=5125,
left=-3550,right=3550,top=5904,bottom=2189,
solid={-2550,2550},
spawns={0,2905,-250,2905,250,2904,-500,2906,500,2904,-750,2907,750,2904,-1000,2907,1000,2904,-1250,2908,1250,2904,-1500,2908,1500,2904,-1750,2909,1750,2904,-2000,2910},
items={-2100,2910,-1500,2908,-900,2907,-300,2905,300,2904,900,2904,1500,2904,2100,2904}},
{key="castle_courtyard:1",level=LEVEL_CASTLE_COURTYARD,area=1,name="Castle Courtyard",shape="flat",
z=-3500,y=0,x0=-1325,x1=1325,side=1,camFar=1600,floor=2675,
left=-2325,right=2325,top=3000,bottom=-400,
solid={-1325,1325},
spawns={0,0,-250,0,250,0,-500,0,500,0,-750,20,750,20,-1000,0,1000,1,-125,0,125,0,-375,0,375,0,-625,0,625,0,-875,20},
items={-1050,0,-750,20,-450,0,-150,0,150,0,450,0,750,20,1050,0}},
{key="bob:1",level=LEVEL_BOB,area=1,name="Bob-omb Battlefield",shape="edges",
z=-5600,y=4293,x0=1300,x1=4825,side=1,camFar=4600,floor=3550,
left=300,right=5825,top=7293,bottom=3892,
solid={1300,4825},
spawns={3050,4293,3300,4293,2800,4293,3550,4293,2550,4293,3800,4294,2300,4293,4050,4294,2050,4293,4300,4294,1800,4293,4550,4294,1550,4293,3175,4293,2925,4293,3425,4293},
items={1650,4293,2050,4293,2450,4293,2850,4293,3275,4293,3675,4293,4075,4294,4475,4294}},
{key="wf:1",level=LEVEL_WF,area=1,name="Whomp's Fortress",shape="edges",
z=-500,y=3584,x0=-1000,x1=1525,side=1,camFar=4600,floor=2550,
left=-2000,right=2525,top=6584,bottom=3184,
solid={-1000,1525},
spawns={250,3584,500,3584,0,3584,750,3584,-250,3584,1000,3584,-500,3584,1250,3584,-750,3584,375,3584,125,3584,625,3584,-125,3584,875,3584,-375,3584,1125,3584},
items={-725,3584,-450,3584,-150,3584,125,3584,400,3584,675,3584,975,3584,1250,3584}},
{key="jrb:1",level=LEVEL_JRB,area=1,name="Jolly Roger Bay",shape="gaps",
z=7100,y=1536,x0=425,x1=3775,side=-1,camFar=3700,floor=2875,
left=-575,right=4775,top=4536,bottom=1136,
solid={425,2925,3450,3775},
spawns={2100,1536,1850,1536,2350,1536,1600,1536,2600,1536,1350,1536,1100,1536,850,1536,600,1536,3600,1536,1975,1536,2225,1536,1725,1536,2475,1536,1475,1536,2725,1536},
items={700,1536,1000,1536,1275,1536,1550,1536,1850,1536,2125,1536,2400,1536,2700,1536}},
{key="ccm:1",level=LEVEL_CCM,area=1,name="Cool, Cool Mountain",shape="edges",
z=5300,y=-4607,x0=775,x1=4825,side=1,camFar=4600,floor=4075,
left=-225,right=5825,top=-1607,bottom=-5007,
solid={775,4825},
spawns={2800,-4607,2550,-4607,3050,-4607,2300,-4607,3300,-4607,2050,-4607,3550,-4607,1800,-4607,3800,-4607,1550,-4607,4050,-4607,1300,-4607,4300,-4607,1050,-4607,4550,-4607,2675,-4607},
items={1150,-4607,1625,-4607,2100,-4607,2575,-4607,3025,-4607,3500,-4607,3975,-4607,4450,-4607}},
{key="bbh:1",level=LEVEL_BBH,area=1,name="Big Boo's Haunt",shape="edges",
z=200,y=3277,x0=-1725,x1=3050,side=1,camFar=4600,floor=4800,
left=-2725,right=4050,top=6277,bottom=2877,
solid={-1725,3050},
spawns={650,3277,900,3277,400,3277,1150,3277,150,3277,1400,3277,-100,3277,1650,3277,-350,3277,1900,3277,-600,3277,2150,3277,-850,3277,2400,3277,-1100,3277,2650,3277},
items={-1300,3277,-750,3277,-175,3277,375,3277,950,3277,1500,3277,2075,3277,2625,3277}},
{key="sl:1",level=LEVEL_SL,area=1,name="Snowman's Land",shape="edges",
z=-2100,y=1536,x0=900,x1=3375,side=-1,camFar=4600,floor=2500,
left=-100,right=4375,top=4536,bottom=1136,
solid={900,3375},
spawns={2125,1536,2375,1536,1875,1536,2625,1536,1625,1536,2875,1536,1375,1536,3125,1540,1125,1536,2250,1536,2000,1536,2500,1536,1750,1536,2750,1536,1500,1536,3000,1536},
items={1175,1536,1450,1536,1725,1536,2000,1536,2275,1536,2550,1536,2825,1536,3100,1537}},
{key="wdw:1",level=LEVEL_WDW,area=1,name="Wet-Dry World",shape="edges",
z=4600,y=0,x0=-3825,x1=3375,side=1,camFar=4600,floor=7225,
left=-4825,right=4375,top=3000,bottom=-400,
solid={-3825,3375},
spawns={-225,0,-475,0,25,0,-725,0,275,0,-975,0,525,0,-1225,0,775,0,-1475,0,1025,0,-1725,0,1275,0,-1975,0,1525,0,-2225,0},
items={-3250,0,-2400,0,-1525,0,-650,0,200,0,1075,0,1950,0,2800,0}},
{key="ttm:1",level=LEVEL_TTM,area=1,name="Tall, Tall Mountain",shape="edges",
z=6200,y=-4420,x0=-1300,x1=1925,side=1,camFar=4600,floor=3250,
left=-2300,right=2925,top=-1420,bottom=-4904,
solid={-1300,1925},
spawns={300,-4414,550,-4407,50,-4418,800,-4442,-200,-4422,1050,-4422,-450,-4441,1300,-4397,-700,-4459,1550,-4372,-950,-4478,425,-4410,175,-4416,675,-4424,-75,-4419,925,-4434},
items={-975,-4480,-600,-4452,-250,-4426,125,-4417,500,-4406,875,-4439,1225,-4404,1600,-4367}},
{key="thi:1",level=LEVEL_THI,area=1,name="Tiny-Huge Island (huge)",shape="edges",
z=4000,y=-511,x0=-5350,x1=-1175,side=1,camFar=4600,floor=4200,
left=-6350,right=-175,top=2489,bottom=-911,
solid={-5350,-1175},
spawns={-3275,-511,-3025,-511,-3525,-511,-2775,-511,-3775,-511,-2525,-511,-4025,-511,-2275,-511,-4275,-511,-2025,-511,-4525,-511,-1775,-511,-4775,-511,-1525,-511,-5025,-511,-3150,-511},
items={-4975,-511,-4475,-511,-4000,-511,-3500,-511,-3025,-511,-2525,-511,-2050,-511,-1550,-511}},
}
OF.gm_ko_lanes_out={
{level=LEVEL_CASTLE,area=1,why="no camera side clear of walls far enough"},
{level=LEVEL_CASTLE,area=2,why="no lane with all three blast lines open (a wall shuts the left blast line off at x=-2250)"},
{level=LEVEL_CASTLE,area=3,why="no lane with all three blast lines open (a wall shuts the left blast line off at x=2600)"},
{level=LEVEL_JRB,area=2,why="no long straight stretch of floor at one height"},
{level=LEVEL_CCM,area=2,why="no long straight stretch of floor at one height"},
{level=LEVEL_HMC,area=1,why="no lane with all three blast lines open (a wall shuts the left blast line off at x=-3600)"},
{level=LEVEL_LLL,area=1,why="the only long enough floor is not drawn (a camera or boundary floor)"},
{level=LEVEL_LLL,area=2,why="no long straight stretch of floor at one height"},
{level=LEVEL_SSL,area=1,why="no lane with all three blast lines open (a wall shuts the left blast line off at x=-6625)"},
{level=LEVEL_SSL,area=2,why="no lane with all three blast lines open (a wall shuts the left blast line off at x=-2775)"},
{level=LEVEL_DDD,area=1,why="every long enough floor is under or beside water"},
{level=LEVEL_SL,area=2,why="no long straight stretch of floor at one height"},
{level=LEVEL_TTM,area=2,why="no long straight stretch of floor at one height"},
{level=LEVEL_THI,area=2,why="no long straight stretch of floor at one height"},
{level=LEVEL_THI,area=3,why="no camera side clear of walls far enough"},
{level=LEVEL_TTC,area=1,why="no camera side clear of walls far enough"},
{level=LEVEL_RR,area=1,why="the only long enough floor is not drawn (a camera or boundary floor)"},
}
local O={cache={}}
function O.pairs_of(cp)
local out={}
for i=1,#(cp or{})-1,2 do
table.insert(out,{x=cp[i],y=cp[i+1]})
end
return out
end
function O.of(level,area)
if level==nil then return nil end
area=area or 1
local key=tostring(level)..":"..tostring(area)
local fU=O.cache[key]
if fU~=nil then return fU or nil end
local stage=false
local box=b_[level]
if box~=nil and cg[level]and area==1 then
stage={
level=level,area=1,x=box.x,y=box.y,z=box.z,
x0=box.x-aM,x1=box.x+aM,
left=box.x-aT,right=box.x+aT,
top=box.y+bz,wrapBottom=box.y-a9,
lava=box.lava,side=1,lane=false,
}
elseif OF.util.asks(OF.venues,"at")and OF.venues.at(level,area)~=nil then
local key=OF.venues.at(level,area)
local layout=OF.venues.LAYOUTS~=nil and OF.venues.LAYOUTS[key]or nil
local cb=layout~=nil and layout.blast or nil
local e_=(cb~=nil and cb)or(layout~=nil and(layout.world
or(layout.spawns~=nil and layout.spawns[1])))or{x=0,y=0,z=0}
local eU,fJ,gq=e_.x or 0,e_.y or 0,e_.z or 0
local rim=cb~=nil and cb.rim or nil
if rim==nil and OF.util.asks(OF.ring,"plate_radius")then
rim=OF.ring.plate_radius({x=eU,y=fJ,z=gq},8000)
end
if rim==nil or rim<=0 then return nil end
local stage={
level=level,area=area,x=eU,y=fJ,z=gq,
x0=eU-rim,x1=eU+rim,
left=eU-rim-(aT-aM),right=eU+rim+(aT-aM),
top=fJ+((cb~=nil and cb.top)or bz),wrapBottom=fJ-a9,
side=1,lane=false,venue=true,
}
O.cache[key]=nil
O.cache[tostring(level)..":"..tostring(area)]=stage
return stage
else
for _,row in ipairs(OF.gm_ko_lanes or{})do
if row.level==level and(row.area or 1)==area then
stage={
level=level,area=area,name=row.name,shape=row.shape,
x=math.floor((row.x0+row.x1)/2),y=row.y,z=row.z,
x0=row.x0,x1=row.x1,left=row.left,right=row.right,
top=row.top,koBottom=row.bottom,wrapBottom=row.bottom,
side=row.side or 1,camFar=row.camFar,lane=true,
solid=O.pairs_of(row.solid),spawns=O.pairs_of(row.spawns),
items=O.pairs_of(row.items),
}
break
end
end
end
O.cache[key]=stage
return stage or nil
end
function O.here()
local f5=gNetworkPlayers[0]
if f5==nil then return nil end
return O.of(f5.currLevelNum,f5.currAreaIndex or 1)
end
function O.z()
local stage=O.here()
return stage~=nil and stage.z or cf
end
function O.spawn(stage,f6,count)
local points=stage.spawns
if points==nil or#points==0 then return nil end
count=math.max(1,math.min(count,#points))
local row={}
for i=1,count do row[i]=points[i]end
table.sort(row,function(a,b)return a.x<b.x end)
return row[(f6%count)+1]
end
function OF.gm_ko_stage(level,area)
return O.of(level,area)
end
local aw="ofKoPct"
local cv="ofKoKOs"
local cq="ofKoFall"
local N=0
local aa=0
local bD=0
local dK=0
local al=0
local aD=-1
local aN=0
local bo=0
OF.gm_ko_claim={keep=4,list={}}
local ag=false
local T=0
local ba=0
local ai=0
local aO=nil
local aj
local aV
local bA
local aP
local aQ
local aY
local bb
local br
local aA
local bl
local a1=nil
local aE={}
local a2=false
local c5=false
local bj=90
local aR=0
local aJ="ofM_KoSD"
local function d7()
return OF.gamemodes.role(0)==ay
end
local function parts(f7,...)
local list=OF.gm_ko_parts
if type(list)~="table"then return nil end
for _,part in ipairs(list)do
local fn=part[f7]
if type(fn)=="function"then
local e0=fn(...)
if e0~=nil then return e0 end
end
end
return nil
end
local function az(f8,...)
local list=OF.gm_ko_parts
if type(list)~="table"then return nil end
local scale=nil
for _,part in ipairs(list)do
local fn=part[f8]
if type(fn)=="function"then
local e1=tonumber(fn(...))
if e1~=nil then scale=(scale or 1)*e1 end
end
end
return scale
end
OF.gm_ko_parts_scale=az
local function a3()
return OF.gamemodes.option_is("rule","turbo")
end
local function aL()
return a3()or OF.gamemodes.option_is("rule","hp")
end
local function a4()
return OF.gamemodes.option_is("rule","coin")
end
local function X()
return OF.gamemodes.option_is("rule","stock")or aL()
end
local function cr()
if not a3()then
return b1[OF.gamemodes.option_now("kb")or"hi"]
or b2
end
return cn[OF.gamemodes.option_now("kb")or"hi"]
or co
end
OF.gm_ko_hit_at=cr
function OF.gm_ko_launch_now(dc,kind,d8)
if aL()then return OF.gm_ko_launch(cr(),kind,d8)end
return OF.gm_ko_launch(dc,kind,d8)
end
local function cZ()
return cm[OF.gamemodes.option_now("hp")or"4"]or bQ
end
local function a0()
local e2=OF.gamemodes.option_now("e")or"auto"
if e2=="wr"then return true end
if e2=="bz"then return false end
return a3()
end
local function aI()
return a7[OF.gamemodes.option_now("lv")or"three"]
or aS
end
local function am()
return math.max(0,aI()-bD)
end
local function bH(count)
local e3=OF.gamemodes.option_now("min")or"auto"
if e3=="auto"then
if X()then return 5 end
count=count or#OF.gamemodes.participants()
return count>=5 and 3 or 2
end
return bP[e3]or a_
end
OF.gm_ko_minutes_wanted=bH
local function bR()
return true
end
local function cw()
return O.here()~=nil
end
local function ap()
return bR()and cw()
end
function OF.gm_ko_along_line(vx,vz,fK)
vx=tonumber(vx)or 0
vz=tonumber(vz)or 0
local fV=math.sqrt(vx*vx+vz*vz)
if fV<=0 then return 0,0 end
local er=1
if vx<0 then
er=-1
elseif vx==0 and(tonumber(fK)or 0)<0 then
er=-1
end
return er*fV,0
end
function OF.gm_ko_spawn_x(b3,count)
b3=math.floor(tonumber(b3)or 0)
count=math.floor(tonumber(count)or 1)
if count<1 then count=1 end
if b3<0 then b3=0 end
if b3>count-1 then b3=count-1 end
local stage=O.here()
local point=stage~=nil and O.spawn(stage,b3,count)or nil
if point~=nil then return point.x,point.y end
local fW=(stage~=nil and stage.venue==true and type(stage.x)=="number")
and stage.x or bC
if count==1 then return fW end
local e4=bG
local d9=bi/(count-1)
if e4>d9 then e4=d9 end
return fW+(b3-(count-1)/2)*e4
end
local function cx()
local out={}
local es={}
for level in pairs(cg)do es[level]=true end
for _,row in ipairs(OF.gm_ko_lanes or{})do es[row.level]=true end
for level in pairs(es)do table.insert(out,level)end
table.sort(out)
return out
end
function OF.gm_ko_flat()
return{asked=bR(),stage=cw(),on=ap(),
cameraYaw=cu,seedYaw=bV,
lineZ=O.z(),lineX=bC,stageNow=O.here(),
gap=bG,spread=bi,
measured=cx()}
end
local function aU(dN)
local row=gPlayerSyncTable[dN]
local et=row~=nil and row[aw]or 0
if type(et)~="number"or et<0 then return 0 end
return math.floor(math.min(et,ae))
end
local function dd(dO)
local row=gPlayerSyncTable[dO]
local eu=row~=nil and row[cv]or 0
if type(eu)~="number"or eu<0 then return 0 end
return math.floor(eu)
end
local function ab(dP)
local row=gPlayerSyncTable[dP]
local e5=OF.util.row_score(row)
if type(e5)~="number"then return 0 end
return e5
end
local function a5(gr)
local left=cZ()-(tonumber(gr)or 0)*bF
if left<=0 then return 0 end
return math.ceil(left)
end
local function dQ(dR)
return a5(aU(dR))
end
local function cN(hp)
return(tonumber(hp)or 0)/bF
end
local ch={}
local function cy(gs,w)
if gs~=nil then ch[gs]=200/(w+100)end
end
cy(CT_MARIO or 0,100)
cy(CT_LUIGI or 1,96)
cy(CT_TOAD or 2,84)
cy(CT_WALUIGI or 3,93)
cy(CT_WARIO or 4,116)
function OF.gm_ko_weight_of(gE)
return ch[gE]or 1
end
function OF.gm_ko_weight()
local scale=tonumber(az("weight_scale"))or 1
if OF.gamemodes.option_now("w")=="off"then return scale end
local f9=gNetworkPlayers[0]
if f9==nil then return scale end
return OF.gm_ko_weight_of(tonumber(f9.overrideModelIndex)or f9.modelIndex)*scale
end
function OF.gm_ko_start_percent()
if aL()then return 0 end
local e6=OF.gamemodes.option_now("p")
if e6=="1"then return 100 end
if e6=="3"then return 300 end
return 0
end
function OF.gm_ko_move(kind)
return bu[kind]or bu.punch
end
function OF.gm_ko_kb(kind,de,e7,e8)
local move=OF.gm_ko_move(kind)
local p=tonumber(de)or 0
if p<0 then p=0 end
if p>ae then p=ae end
local d=tonumber(e8)or move.d
local w=tonumber(e7)or 1
if move.set~=nil then p,d=10,move.set end
local ga=((p/10+p*d/20)*w*1.4+18)*move.kbg/100+move.bkb
if ga>d6 then ga=d6 end
return ga
end
function OF.gm_ko_speed(gF)
local speed=dF*(tonumber(gF)or 0)
if speed>cX then speed=cX end
if speed<0 then speed=0 end
return speed
end
function OF.gm_ko_launch(df,kind,e9,fa)
return OF.gm_ko_speed(OF.gm_ko_kb(kind,df,e9,fa))
end
function OF.gm_ko_hitstun(gG)
return math.floor((tonumber(gG)or 0)*cM)
end
function OF.gm_ko_angle(kind,fc,ev)
local move=OF.gm_ko_move(kind)
if move.angle~=nil then return move.angle end
if not ev then return dG end
fc=tonumber(fc)or 0
if fc<aK then return nil end
if fc>=bw then return bE end
return bE*(fc-aK)/(bw-aK)
end
function OF.gm_ko_forget_deal()
c5=false
aa=0
end
function OF.gm_ko_state()
return{percent=N,stocks=aa,kos=dK,grace=al,
hitBy=aD,hitAgo=aN,fallSeq=bo,
hp=aL()and a5(N)or nil,
turboLeft=ai,turboFrom=aO,
hitstun=T,lastKb=ba,
lastEdge=a1,wraps=a0()}
end
OF.KO_VANILLA_ROOMS=false
local mode={
lobbyRules={interactions=PLAYER_INTERACTIONS_PVP,knockback=bx,
bubble=0},
key="knockout",
hearsAll=true,
name="Knock Out",
noLeaderMark=true,
blurb="the more you have taken, the further the next one sends you",
blurbTeams="the more you have taken, the further the next one sends you "
.."- your side's KOs and stocks are pooled",
how="No health is lost - the percentage is the damage.\n"
.."The higher your percent, the further a hit throws you.\n"
.."Past any edge - a side, the top or the bottom - is a KO.\n"
.."On stocks the last one left wins; on time, most KOs.\n"
.."On turbo, hit points drain; a landed hit cancels.\n"
.."X, Y or stick up jumps again in the air; B + stick: specials.\n"
.."Stick and A together, held: charged strike, any way.\n"
.."Z shields on the ground, dodges in the air; A grabs items.",
aims={[J]="Raise their percent, then knock them off the stage."},
minPlayers=2,
maps=OF.KO_VANILLA_ROOMS and{"bowser1","bowser2","bowser3"}or{},
fallbackRooms={"bowser1","bowser2","bowser3"},
mainCourses=OF.KO_VANILLA_ROOMS,
levelsIn=(function()
local out={}
if not OF.KO_VANILLA_ROOMS then return out end
for _,row in ipairs(OF.gm_ko_lanes or{})do
if row.level==LEVEL_CASTLE or row.level==LEVEL_CASTLE_GROUNDS
or row.level==LEVEL_CASTLE_COURTYARD then
table.insert(out,{level=row.level,area=row.area})
end
end
return out
end)(),
roomsOut=OF.gm_ko_lanes_out or{},
roomsNote="Knock Out is played on its own three stages (Anvil Peak, Sunken Colonnade, Pagoda Roofs): each has the blast zone and the side-on line built in. The game's own levels (the Bowser arenas, The Plate, the courses) are not offered.",
room={sweep={"cannons","enemies","hazards","bosses","spawners","projectiles"}},
music=SEQ_LEVEL_BOSS_KOOPA,
mods="view=2",
teams=true,
fourSides=true,
sidesStages={anvil=4},
saysOut=true,
defaultLimit=120,
options={
{key="rule",name="How the round is decided",
help="what a KO is worth: a life spent, or a point scored",
choices={
{key="time",name="time",
help="a KO is a point; a fall costs one; most points wins"},
{key="stock",name="stocks",
help="the same lives each; the last one left wins"},
{key="turbo",name="turbo",
help="hit points per stock; a landed hit cancels into the next"},
{key="coin",name="coins",
help="a hit knocks coins out; a KO costs half; most coins wins"},
{key="hp",name="stamina",
help="hit points per stock; empty or off the stage costs one"},
}},
{key="hp",name="Hit points each stock",
shownIf={rule={"turbo","hp"}},
help="only read on turbo and stamina; empty costs a stock",
choices={
{key="4",name="400 hit points",
help="twenty-odd clean hits to empty"},
{key="1",name="100 hit points",
help="a handful of hits - fast and brutal"},
{key="2",name="200 hit points"},
{key="3",name="300 hit points"},
{key="5",name="500 hit points"},
{key="7",name="750 hit points"},
{key="9",name="999 hit points",
help="the display's own ceiling - a long war"},
}},
{key="lv",name="How many stocks each",
shownIf={rule={"stock","turbo","hp"}},
help="only read on a stock round; the original's one to five",
choices={
{key="three",name="three stocks",
help="the original's own default; what most rounds want"},
{key="one",name="one stock",
help="sudden death - the first clean exchange settles it"},
{key="two",name="two stocks",
help="one mistake forgiven rather than two"},
{key="four",name="four stocks",
help="a long round for a small lobby"},
{key="five",name="five stocks",
help="the original's own top stop - a war of attrition"},
}},
{key="min",name="How long the round runs",
help="the clock on a timed round; a backstop on a stock one",
choices={
{key="auto",name="auto",
help="2 min on time up to four, 3 from five; 5 on stocks"},
{key="two",name="two minutes",
help="the classic time battle - at a killing percent by the end"},
{key="three",name="three minutes"},
{key="five",name="five minutes",
help="a long round, for a small lobby"},
{key="seven",name="seven minutes",
help="the length Ultimate's own rules use"},
}},
{key="kb",name="Knockback on hit-point rules",
help="turbo and stamina: the same throw at any hit points",
shownIf={rule={"turbo","hp"}},
choices={
{key="hi",name="high",
help="fighters cross the edges often"},
{key="mid",name="medium",
help="a fight that stays on the stage longer"},
{key="max",name="wild",
help="the strongest throw this mode has"},
}},
{key="e",name="The edges of the stage",
help="what crossing the box around the stage does",
choices={
{key="auto",name="blast zones, wrap on turbo",
help="the usual pairing - pick one below to force it"},
{key="bz",name="blast zones",
help="past any side, the top or the bottom is a KO"},
{key="wr",name="wrap around",
help="out one side, in the other - unless a hit threw you out"},
}},
{key="w",name="Heavier characters fly less",
help="each character's own weight; small next to the percent",
choices={
{key="on",name="yes - by character",
help="Wario flies least, Toad furthest"},
{key="off",name="no - everybody flies alike",
help="every character thrown the same"},
}},
{key="sg",name="The stage underfoot",
help="what the floor of the stage does",
choices={
{key="s",name="solid",help="the stage as built"},
{key="r",name="rubber",help="every landing throws you back up"},
}},
{key="i",name="Items",
help="dropped at random on the stage for anybody to grab",
choices={
{key="m",name="medium",
help="about one every ten to twenty seconds for four players"},
{key="l",name="low",
help="a rare item - worth fighting for"},
{key="h",name="high",
help="a steady stream of them"},
{key="n",name="off",
help="the bare fight - nothing but fists"},
}},
{key="z",name="Everybody's size",
help="Special Knock Out: giant hits harder, tiny flies further",
choices={
{key="n",name="as they are"},
{key="g",name="giant",mods="giant=1",
help="everybody big; every hit does half as much again"},
{key="t",name="tiny",mods="tiny=1",
help="everybody small; every hit throws half as far again"},
}},
{key="b",name="Everybody's body",
help="Special Knock Out: a cap everybody wears all round",
choices={
{key="n",name="as they are"},
{key="m",name="metal",
help="hits harder and flies less - heavy as a Metal Cap"},
}},
{key="s",name="Everybody's status",
help="Special Knock Out: one more thing true of every fighter",
choices={
{key="n",name="none"},
{key="b",name="bunny",mods="quick=1",
help="quicker on foot and every jump higher"},
{key="f",name="flower",
help="a flower on every head - percent climbs every second"},
{key="w",name="wing cap",
help="A held floats you down, A again lifts you"},
}},
{key="g",name="Gravity",
help="Special Knock Out: how hard everybody falls",
choices={
{key="n",name="normal"},
{key="l",name="light",mods="lowgrav=1",
help="everybody hangs in the air"},
{key="h",name="heavy",mods="lowgrav=4",
help="everybody drops like a stone"},
}},
{key="v",name="Speed",
help="Special Knock Out: how fast everybody moves",
choices={
{key="n",name="normal"},
{key="f",name="fast",mods="quick=2"},
{key="s",name="slow",mods="quick=4"},
}},
{key="p",name="Everybody starts at",
help="the percent each stock begins on",
shownIf={rule={"time","stock","coin"}},
choices={
{key="0",name="0%"},
{key="1",name="100%",
help="every exchange already dangerous"},
{key="3",name="300%",
help="Super Sudden Death - the first clean hit is a KO"},
}},
{key="c",name="Camera",
help="Special Knock Out: how the stage is watched",
choices={
{key="n",name="follows the fight"},
{key="f",name="fixed",
help="the whole stage at once, never moving"},
{key="a",name="angled",
help="looking down on the stage from higher up"},
}},
{key="t",name="Teammates",
help="only read in sides: friendly hits and shared stocks",
shownIf=function()
local modes=OF.gamemodes
return modes.wantSides==true
end,
choices={
{key="n",name="cannot hit each other",
help="teammates pass through each other's hits"},
{key="a",name="team attack",
help="teammates hit each other for half"},
{key="s",name="share stocks",
help="out? A and B together borrow a teammate's stock"},
{key="b",name="both",
help="team attack, and stocks shared"},
}},
{key="d",name="Shield and dodges",
help="Z standing shields; flick the stick from it to dodge",
choices={
{key="y",name="on"},
{key="n",name="off",
help="Z crouches and ground pounds, as before"},
}},
{key="vamp",name="Vampire",
help="what landing a hit does for you",
choices={
{key="off",name="off",
help="a hit takes nothing off your percent"},
{key="on",name="on",
help="a landed hit takes a little percent off"},
}},
{key="rag",name="Knocked players go limp",
help="a hit throws the player as a ragdoll",
choices={
{key="off",name="no",
help="the game's own tumble, as this mode shipped"},
{key="on",name="yes - a ragdoll",
help="launched players fly limp and get up where they land"},
}},
{key="replay",name="Replay at the end",
help="the seconds before the round was decided, again",
choices={
{key="short",name="the last three seconds",
help="played inside the ending - no extra wait"},
{key="long",name="the last six seconds",
help="the ending waits three seconds more"},
{key="off",name="no replay",
help="the winner's line over the world, as before"},
}},
},
}
function mode.may_attack(dg,ea)
if OF.kohit~=nil and OF.kohit.asking then return nil end
if OF.gamemodes.state()==OF.gamemodes.ACTIVE and dg~=nil and ea~=nil then
return false
end
return parts("may_attack",dg,ea)
end
function mode.friendlyFire()
local fd=OF.gamemodes.option_now("t")
return fd=="a"or fd=="b"
end
function mode.ragdollOnKnock()
return OF.gamemodes.option_now("rag")=="on"
end
function mode.terms()
local dh=""
local rule=OF.gamemodes.option_showing("knockout","rule")
if rule=="turbo"then
local gb=OF.gamemodes.option_showing("knockout","hp")
return OF.lang.fill("turbo - @ hit points, @ stocks each",
tostring(cm[gb]or bQ),
tostring(a7[OF.gamemodes.option_showing("knockout","lv")]
or aS))..dh
end
if rule=="hp"then
local gc=OF.gamemodes.option_showing("knockout","hp")
return OF.lang.fill("stamina - @ hit points, @ stocks each",
tostring(cm[gc]or bQ),
tostring(a7[OF.gamemodes.option_showing("knockout","lv")]
or aS))..dh
end
if rule=="stock"then
local gd=OF.gamemodes.option_showing("knockout","lv")
return OF.lang.fill("@ stocks each",
tostring(a7[gd]or aS))..dh
end
local fe=OF.gamemodes.option_showing("knockout","min")
if rule=="coin"then
return OF.lang.fill("most coins in @ minutes",
tostring(bP[fe]or a_))..dh
end
return OF.lang.fill("most KOs in @ minutes",
tostring(bP[fe]or a_))..dh
end
function mode.setup(players,eV)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,J)
end
OF.util.report(OF.rules.lend("interactions","knockout",
PLAYER_INTERACTIONS_PVP))
OF.util.report(OF.rules.lend("knockback","knockout",bx))
OF.util.report(OF.rules.lend("bubble","knockout",0))
if gGlobalSyncTable[aJ]~=nil and gGlobalSyncTable[aJ]~=""then
OF.util.publish(aJ,"")
end
if tonumber(eV.limit)==nil then
OF.gamemodes.set_round_clock(bH(#players)*60)
end
end
function mode.late_join(fL)
if bA()then return ay end
return J
end
local function b4()
local cz=nil
for _,entry in ipairs(OF.gamemodes.with_role(J))do
local i=entry.localIndex
if i~=0 and OF.gamemodes.in_contention(i)then
local n=ab(i)
if n>0 and(cz==nil or n<cz)then cz=n end
end
end
return cz
end
local function ci(late)
c5=true
bD=0
if late and X()then
local eb=b4()
if eb~=nil then bD=math.max(0,aI()-eb)end
end
aa=X()and am()or 0
aR=bR()and bj or 0
if OF.gamemodes.role(0)~=J then return end
N=OF.gm_ko_start_percent()
OF.util.publish_row(0,aw,N)
OF.util.publish_row(0,cv,0)
OF.util.publish_row(0,"ofScore",X()and aa or 0)
end
function mode.death_place(cA)
local ge=gNetworkPlayers[0]
if ge==nil then return nil end
local level=cA~=nil and cA.level or ge.currLevelNum
local area=cA~=nil and cA.area or ge.currAreaIndex
local stage=O.of(level,area)
if stage==nil or not stage.lane then return nil end
local gf,count=O.my_slot()
local point=O.spawn(stage,gf or 0,math.max(1,count))
if point==nil then return nil end
return{level=level,area=area,x=point.x,y=point.y,z=stage.z}
end
function mode.on_start()
N=0
dK=0
al=0
aD=-1
aN=0
bo=0
OF.gm_ko_claim.list={}
ag=false
T=0
ba=0
ai=0
aO=nil
a1=nil
aE={}
a2=(tonumber(OF.gamemodes.since_start())or 99)<=5
ci()
parts("on_start")
end
function mode.cleanup()
OF.rules.give_back("interactions","knockout")
OF.rules.give_back("knockback","knockout")
OF.rules.give_back("bubble","knockout")
N=0
aa=0
bD=0
dK=0
al=0
aD=-1
aN=0
bo=0
OF.gm_ko_claim.list={}
ag=false
T=0
ba=0
ai=0
aO=nil
a1=nil
if bl~=nil then bl()end
if aV~=nil then aV()end
if aP~=nil then aP()end
parts("cleanup")
c5=false
aR=0
aE={}
a2=false
end
local cj=0x880
local function cO()
if OF.gamemodes.role(0)~=J then return end
if not OF.util.can_play(0)then return end
local m=gMarioStates[0]
if m==nil then return end
if(m.health or 0)<cj then m.health=cj end
m.hurtCounter=0
if m.pos~=nil then m.peakHeight=m.pos.y end
end
local function c2(m)
if m==nil or OF.act.of(m)==nil then return end
if not OF.util.has_flag(m.action,ACT_FLAG_AIR)then return end
if(m.knockbackTimer or 0)~=0 then return end
local ec=(tonumber(m.intendedMag)or 0)/32
if ec<=0 then return end
if ec>1 then ec=1 end
local ff=(m.intendedYaw or 0)-(m.faceAngle.y or 0)
local cc=ec*coss(ff)
local v=m.forwardVel or 0
local target=cY.most*cc
local fX=v-1.5*cc
local fg=0
if math.abs(fX)>=0.35 then fg=((fX>0)==(cc>0))and-0.35 or 0.35 end
local engine=1.5*math.abs(cc)+fg
local dS=math.max(0,cY.accel-engine)
if cc>0 then
if v<target then v=math.min(target,v+dS)
elseif v>target then v=math.max(target,v-2)end
elseif cc<0 then
if v<-15 then dS=dS+2 end
if v>target then v=math.max(target,v-dS)
elseif v<target then v=math.min(target,v+2)end
end
m.forwardVel=v
m.faceAngle.y=m.faceAngle.y+eq*ec*sins(ff)
end
local function cB(m)
if OF.util.asks(OF.input,"poll")then OF.input.poll(m)end
OF.input.take(m,L_CBUTTONS)
OF.input.take(m,R_CBUTTONS)
local stage=O.here()
OF.util.centre_romhack_camera((stage~=nil and stage.side==-1)and 0 or bV)
end
local function cd(m)
local c=m.controller
if c==nil then return end
if OF.util.menu_has_screen()then return end
c.stickY=0
local x=tonumber(c.stickX)or 0
if x<0 then x=-x end
c.stickMag=x
end
local function bW(m)
local z=O.z()
if m.pos~=nil then m.pos.z=z end
if m.vel~=nil then m.vel.z=0 end
m.slideVelZ=0
if m.marioObj~=nil then
m.marioObj.oPosZ=z
if m.marioObj.header~=nil and m.marioObj.header.gfx~=nil
and m.marioObj.header.gfx.pos~=nil then
m.marioObj.header.gfx.pos.z=z
end
end
end
function O.my_slot()
local gg=gNetworkPlayers[0]
if gg==nil or type(gg.globalIndex)~="number"then return nil,0 end
local order={}
for _,entry in ipairs(OF.util.connected_players())do
local other=gNetworkPlayers[entry.localIndex]
if other~=nil and type(other.globalIndex)=="number"then
table.insert(order,other.globalIndex)
end
end
table.sort(order)
order=OF.gamemodes.turned(order)
local fh=0
for at,dH in ipairs(order)do
if dH==gg.globalIndex then fh=at-1 end
end
return fh,#order
end
function O.venue_stand_y(m,stage,x,z)
local key=OF.util.asks(OF.venues,"at")and OF.venues.at(stage.level,stage.area)or nil
local near=key~=nil and OF.util.asks(OF.venues,"stand_near")
and OF.venues.stand_near(key,x,z,450)or nil
local base=near~=nil and near.y or m.pos.y
local engine=OF.util.optional("find_floor_height",nil,x,base+160,z)
local fi=gLevelValues~=nil and tonumber(gLevelValues.floorLowerLimit)or-11000
if type(engine)=="number"and engine>fi+1
and(near==nil or math.abs(engine-near.y)<=450)then
return engine
end
return near~=nil and near.y or nil
end
local function bk()
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local fj,count=O.my_slot()
if fj==nil then return end
local x,y=OF.gm_ko_spawn_x(fj,count)
local stage=O.here()
if y==nil and stage~=nil and stage.venue==true then
y=O.venue_stand_y(m,stage,x,stage.z)
end
m.pos.x=x
if y~=nil then
m.pos.y=y
if m.vel~=nil then m.vel.y=0 end
m.peakHeight=y
end
m.pos.z=O.z()
if m.vel~=nil then m.vel.x,m.vel.z=0,0 end
m.forwardVel=0
bW(m)
end
function OF.gm_ko_start_mark()
bk()
end
local c_=0x0800
local aF=0.4142
local aB=1600
local bg=aT
local ed=700
local b5=500
local b6=0.12
local c3=0.06
local di,dj=0.3,0.3
local dl,dm=0.8,0.3
local ah=nil
local bn=false
local function cC()
local w=tonumber(OF.util.optional("djui_hud_get_screen_width",0))or 0
local h=tonumber(OF.util.optional("djui_hud_get_screen_height",0))or 0
if w<=0 or h<=0 then return 16/9 end
return w/h
end
local function bs(aspect,ew,eK)
local dn=(ew or bg)/(aF*aspect)
if eK~=nil and dn>eK then dn=eK end
if eK~=nil and dn<aB then dn=aB end
return dn
end
function OF.gm_ko_frame(points,bI,aspect,stage)
aspect=tonumber(aspect)or 16/9
bI=tonumber(bI)or 0
local dT=stage~=nil and(stage.left+stage.right)/2 or 0
local dp=stage~=nil and(stage.right-stage.left)/2 or bg
local cs,cP,cQ,cR=nil,nil,nil,nil
for _,p in ipairs(points or{})do
local x,y=tonumber(p.x),tonumber(p.y)
if x~=nil and y~=nil then
cs=cs==nil and x or math.min(cs,x)
cP=cP==nil and x or math.max(cP,x)
cQ=cQ==nil and y or math.min(cQ,y)
cR=cR==nil and y or math.max(cR,y)
end
end
if cs==nil then
cs,cP,cQ,cR=0,0,bI,bI
end
local fM=(cP-cs)/2+ed
local fN=(cR-cQ)/2+b5
local cS=math.max(fM/(aF*aspect),
fN/aF)
local fY=bs(aspect,dp,stage~=nil and stage.camFar or nil)
if cS<aB then cS=aB end
if cS>fY then cS=fY end
local c0=cS*aF*aspect
local fk=(cs+cP)/2
local room=dp-c0
if room<0 then room=0 end
if fk>dT+room then fk=dT+room end
if fk<dT-room then fk=dT-room end
local gh=(cQ+cR)/2+b5/2
if gh<bI then gh=bI end
return fk,gh,cS,c0
end
local function dU()
local out={}
local gt=gNetworkPlayers[0]
if gt==nil then return out end
for _,entry in ipairs(OF.gamemodes.with_role(J))do
local m=gMarioStates[entry.localIndex]
local gH=gNetworkPlayers[entry.localIndex]
if m~=nil and m.pos~=nil and gH~=nil
and(entry.localIndex==0 or OF.groups.beside(entry.localIndex))
and OF.util.optional("is_player_active",1,m)~=0
and not(OF.util.asks(OF.kofeel,"leaving")and OF.kofeel.leaving(m))then
table.insert(out,{x=m.pos.x,y=m.pos.y})
end
end
return out
end
bl=function()
if not bn then return false end
bn=false
ah=nil
local s=gLakituState
if s==nil then return false end
s.posHSpeed,s.posVSpeed=di,dj
s.focHSpeed,s.focVSpeed=dl,dm
OF.util.optional("skip_camera_interpolation",nil)
return true
end
local function bp(eM,x,y,z)
if eM==nil then return end
eM.x,eM.y,eM.z=x,y,z
end
local function bJ()
local s=gLakituState
local gu=gNetworkPlayers[0]
local box=gu~=nil and O.here()or nil
local want=s~=nil and s.pos~=nil and box~=nil
and OF.gamemodes.state()==OF.gamemodes.ACTIVE
and OF.gamemodes.role(0)==J and OF.util.can_play(0)
and ap()and OF.util.hands_on()==nil
if not want then
bl()
return
end
local aspect=cC()
local gi,gj,ex=OF.gm_ko_frame(dU(),box.y,aspect,box)
local style=OF.gamemodes.option_now("c")
local dV=c_
if style=="f"then
gi,gj=(box.left+box.right)/2,box.y+b5
ex=bs(aspect,(box.right-box.left)/2,box.camFar)
elseif style=="a"then
dV=c_*3
end
if ah==nil then
ah={x=gi,y=gj,dist=ex}
OF.util.optional("skip_camera_interpolation",nil)
else
ah.x=ah.x+(gi-ah.x)*b6
ah.y=ah.y+(gj-ah.y)*b6
ah.dist=ah.dist+(ex-ah.dist)*c3
end
local fx,fy,fz=ah.x,ah.y,box.z
local bK=ah.dist
if OF.kofeel~=nil and type(OF.kofeel.ko_zoom)=="function"then
local zx,zy,k=OF.kofeel.ko_zoom()
if zx~=nil and k>0 then
fx,fy=fx+(zx-fx)*k,fy+(zy-fy)*k
bK=bK+(aB*OF.kofeel.KO_ZOOM_NEAR-bK)*k
end
end
local px=fx
local py=fy+bK*sins(dV)
local pz=fz+(box.side or 1)*bK*coss(dV)
bp(s.pos,px,py,pz)
bp(s.curPos,px,py,pz)
bp(s.goalPos,px,py,pz)
bp(s.focus,fx,fy,fz)
bp(s.curFocus,fx,fy,fz)
bp(s.goalFocus,fx,fy,fz)
s.posHSpeed,s.posVSpeed=0,0
s.focHSpeed,s.focVSpeed=0,0
s.yaw=atan2s(pz-fz,px-fx)
bn=true
end
function OF.gm_ko_camera()
return{driving=bn,
x=ah and ah.x or nil,y=ah and ah.y or nil,
dist=ah and ah.dist or nil,
minDist=aB,maxDist=bs(cC()),
side=(O.here()or{}).side,
viewHalf=bg,sideLine=aT,
topLine=bz,dropLine=a9}
end
local aG={}
local aW={}
local function bq(ground,fl,backward)
if ground==nil or fl==nil then return end
aG[ground]=fl
if backward then aW[ground]=true aW[fl]=true end
end
bq(ACT_SOFT_BACKWARD_GROUND_KB,ACT_BACKWARD_AIR_KB,true)
bq(ACT_BACKWARD_GROUND_KB,ACT_BACKWARD_AIR_KB,true)
bq(ACT_HARD_BACKWARD_GROUND_KB,ACT_HARD_BACKWARD_AIR_KB,true)
bq(ACT_SOFT_FORWARD_GROUND_KB,ACT_FORWARD_AIR_KB,false)
bq(ACT_FORWARD_GROUND_KB,ACT_FORWARD_AIR_KB,false)
bq(ACT_HARD_FORWARD_GROUND_KB,ACT_HARD_FORWARD_AIR_KB,false)
if ACT_BACKWARD_AIR_KB~=nil then aW[ACT_BACKWARD_AIR_KB]=true end
if ACT_HARD_BACKWARD_AIR_KB~=nil then aW[ACT_HARD_BACKWARD_AIR_KB]=true end
function OF.gm_ko_hit_of(aH)
if aH==nil then return"punch",bu.punch.d end
local kind=OF.gm_ko_attack_kind(OF.act.of(aH),aH.actionArg)
if bu[kind]==nil then
kind=OF.util.has_flag(aH.flags or 0,MARIO_KICKING or 0x00200000)
and"kick"or"punch"
end
local cT=parts("hit_kind",aH,kind)
if cT~=nil and bu[cT]~=nil then kind=cT end
local d=bu[kind].d
if OF.util.asks(OF.kokit,"state_of")and OF.kokit.mine(OF.act.of(aH))then
d=OF.kokit.damage_of(aH,OF.kokit.state_of(aH),kind)
return kind,d
end
if OF.util.has_flag(aH.flags or 0,MARIO_METAL_CAP or 0x00000004)then
d=d*bY
end
return kind,d
end
aA=function(a6,R,kind,dq,ee)
if R==nil or R.vel==nil or a6==nil then return nil end
if OF.util.has_flag(R.action or 0,ACT_FLAG_SWIMMING or 0x00002000)
or OF.util.has_flag(R.action or 0,ACT_FLAG_METAL_WATER or 0x00004000)then
return nil
end
local move=OF.gm_ko_move(kind)
local ef=OF.gm_ko_weight()
local fm
if aL()then
fm=OF.gm_ko_kb(kind,cr(),ef,ee)
else
fm=OF.gm_ko_kb(kind,dq,ef,ee)
end
local speed=OF.gm_ko_speed(fm)
local yaw=0
if a6.faceAngle~=nil then yaw=a6.faceAngle.y or 0 end
if move.away and R.pos~=nil and a6.pos~=nil then
local dx=R.pos.x-a6.pos.x
local dz=R.pos.z-a6.pos.z
if dx*dx+dz*dz>1 then yaw=atan2s(dz,dx)end
end
local gv=aG[OF.act.of(R)]
local eW=R.pos~=nil and R.floorHeight~=nil and R.pos.y<=R.floorHeight+4
local fO=OF.util.asks(OF.kohit,"struck_action")and OF.kohit.struck_action(OF.act.of(R))
local ey=gv~=nil or eW
or(not fO and not OF.util.has_flag(R.action or 0,ACT_FLAG_AIR))
local eN=OF.gm_ko_angle(kind,fm,ey)
local across,up=speed,0
if eN~=nil then
local r=math.rad(eN)
across,up=speed*math.cos(r),speed*math.sin(r)
end
R.vel.x=across*sins(yaw)
R.vel.z=across*coss(yaw)
R.vel.y=up
R.slideVelX,R.slideVelZ=R.vel.x,R.vel.z
R.forwardVel=aW[OF.act.of(R)]and-across or across
if move.turn and R.faceAngle~=nil then
local dW=(R.faceAngle.y or 0)+0x8000
if dW>0x7FFF then dW=dW-0x10000 end
R.faceAngle.y=dW
end
return fm
end
local function c4(aq,P,fI)
if aq==nil or aq.marioObj==nil then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if P~=nil and P.playerIndex==0
and OF.gamemodes.role(0)==J
and al<=0 then
local kind,bt=OF.gm_ko_hit_of(aq)
bt=bt*(tonumber(az("damage_scale",aq,P))or 1)
bt=bt*(tonumber(az("taken_scale",kind))or 1)
N=math.min(ae,N+bt)
OF.util.publish_row(0,aw,N)
local fo=aA(aq,P,kind,N,bt)
if fo==nil then
local scale=1+N/100
if P.vel~=nil then
P.vel.x=P.vel.x*scale
P.vel.y=P.vel.y*scale
P.vel.z=P.vel.z*scale
end
P.forwardVel=(P.forwardVel or 0)*scale
P.slideVelX=(P.slideVelX or 0)*scale
P.slideVelZ=(P.slideVelZ or 0)*scale
else
T=OF.gm_ko_hitstun(fo)
ba=fo
end
if ap()and P.vel~=nil then
local dX=0
if P.pos~=nil and aq.pos~=nil then
dX=P.pos.x-aq.pos.x
end
local gI,gJ=OF.gm_ko_along_line(P.vel.x,P.vel.z,
dX)
P.vel.x,P.vel.z=gI,gJ
local sx,sz=OF.gm_ko_along_line(P.slideVelX,
P.slideVelZ,dX)
P.slideVelX,P.slideVelZ=sx,sz
end
local fP=gNetworkPlayers[aq.playerIndex]
if fP~=nil and fP.connected and type(fP.globalIndex)=="number"then
aD=fP.globalIndex
aN=0
end
parts("hit_taken",bt,aD)
if fo~=nil and OF.util.asks(OF.kohit,"launch")then OF.kohit.launch(P,fo)end
if aL()and a5(N)<=0 then
aj(P,"hp")
end
end
if a3()and aq.playerIndex==0
and OF.gamemodes.role(0)==J then
ai=b0
aO=OF.gm_ko_attack_kind(OF.act.of(aq),aq.actionArg)
end
end
OF.gamemodes.hook("knockout",HOOK_ON_PVP_ATTACK,c4)
local function bL()
ag=true
bo=bo+1
local b7=aD
local gw=gNetworkPlayers[0]
if gw~=nil and b7==gw.globalIndex then b7=-1 end
local function ez(sub)
if not OF.util.asks(OF.hud,"banner")then return nil end
local title=b7==-1 and OF.lang.t("SELF-DESTRUCT")or OF.lang.t("KO'D")
return OF.hud.banner("out",title,sub,{quiet=true})
end
local cU=OF.gm_ko_claim
cU.list[#cU.list+1]=tostring(b7)..":"..tostring(bo)
while#cU.list>cU.keep do table.remove(cU.list,1)end
OF.util.publish_row(0,cq,table.concat(cU.list," "))
N=OF.gm_ko_start_percent()
aD=-1
aN=0
al=bf
T=0
OF.util.publish_row(0,aw,N)
OF.gamemodes.give_full_health()
parts("stock_lost",b7)
if a4()then
local fp=math.max(0,ab(0))
local fq=math.min(100,math.floor(fp/2))
OF.util.publish_row(0,"ofScore",fp-fq)
ez(OF.lang.plural(fq,"1 coin gone","@ coins gone"))
if bA()then
OF.gamemodes.set_role(0,ay)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
end
return
end
if not X()then
OF.util.publish_row(0,"ofScore",ab(0)-1)
ez(OF.lang.t("A fall costs a point"))
if bA()then
OF.gamemodes.set_role(0,ay)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
end
return
end
bD=bD+1
aa=am()
OF.util.publish_row(0,"ofScore",aa)
if aa>0 then
ez(OF.lang.plural(aa,"1 stock left","@ stocks left"))
OF.gamemodes.cue("bad")
return
end
OF.gamemodes.set_role(0,ay)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
end
function OF.gm_ko_edge(x,y,z,level,area)
local box=O.of(level,area)
if box==nil then return nil end
x,y,z=tonumber(x)or 0,tonumber(y)or 0,tonumber(z)or 0
local up=nil
local bottom=OF.gm_ko_lava_line(level)or box.wrapBottom
if box.lane then bottom=box.koBottom end
if y>box.top then
up="top"
elseif bottom~=nil and y<bottom then
up="bottom"
end
local dr=nil
if x>box.right then
dr="right"
elseif x<box.left then
dr="left"
end
if up~=nil and dr~=nil then return up.."-"..dr end
return up or dr
end
local function cD()
local gk=gNetworkPlayers[0]
if gk==nil then return nil,nil end
return O.here(),gk.currLevelNum,gk.currAreaIndex
end
aj=function(m,edge)
if ag or al>0 then return false end
if OF.util.asks(OF.kofeel,"ko_show")and OF.kofeel.ko_show(m,edge)then return true end
a1=edge
if OF.util.asks(OF.gamemodes,"mark_died_inside")then
OF.gamemodes.mark_died_inside()
end
bL()
local left=OF.util.optional("level_trigger_warp",0,m,WARP_OP_WARP_FLOOR)
if left==20 and OF.gamemodes.hears_round()
and not(OF.kofeel~=nil and OF.kofeel.me.finishing)then
play_character_sound(m,CHAR_SOUND_WAAAOOOW)
end
if left~=0 and ACT_DISAPPEARED~=nil and m~=nil then
set_mario_action(m,ACT_DISAPPEARED,0)
end
return true
end
local function ck(m,edge,box)
if m==nil or m.pos==nil or box==nil then return end
a1=edge
local left,right=box.left,box.right
local top,bottom=box.top,box.wrapBottom or(box.y-a9)
local width,fs=right-left,top-bottom
if m.pos.x>right then
m.pos.x=m.pos.x-width
elseif m.pos.x<left then
m.pos.x=m.pos.x+width
end
if m.pos.y>top then
m.pos.y=m.pos.y-fs
elseif m.pos.y<bottom then
m.pos.y=m.pos.y+fs
elseif edge=="bottom"then
m.pos.y=top-1
end
m.peakHeight=m.pos.y
if m.marioObj~=nil then
m.marioObj.oPosX,m.marioObj.oPosY,m.marioObj.oPosZ=
m.pos.x,m.pos.y,m.pos.z
if m.marioObj.header~=nil and m.marioObj.header.gfx~=nil
and m.marioObj.header.gfx.pos~=nil then
local g=m.marioObj.header.gfx.pos
g.x,g.y,g.z=m.pos.x,m.pos.y,m.pos.z
end
end
end
local function bM(m,edge,box)
if box~=nil and box.lane and box.wrapBottom==nil
and string.find(edge,"top",1,true)~=nil then
aj(m,edge)
return"ko"
end
if not a0()then
aj(m,edge)
return"ko"
end
if aL()then
ck(m,edge,box)
N=math.min(ae,N+cN(db))
OF.util.publish_row(0,aw,N)
if a5(N)<=0 then
aj(m,edge)
return"ko"
end
return"wrap"
end
if(m.knockbackTimer or 0)>0 then
aj(m,edge)
return"ko"
end
ck(m,edge,box)
return"wrap"
end
local function cE(m)
if m==nil or m.pos==nil then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if ag then return end
local box,level,area=cD()
if box==nil then return end
local edge=OF.gm_ko_edge(m.pos.x,m.pos.y,m.pos.z,level,area)
if edge==nil then return end
if edge=="bottom"and not a0()and not box.lane
and OF.gm_ko_lava_line(level)==nil then
return
end
bM(m,edge,box)
end
local function eA(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=J then return end
if not OF.util.can_play(0)then return end
if ag then return end
local box=cD()
if a0()and box~=nil then
if m.vel~=nil and(m.vel.y or 0)>0 then return false end
if bM(m,"bottom",box)=="wrap"then return false end
return
end
if al>0 then return end
a1="bottom"
bL()
end
OF.gamemodes.hook("knockout",HOOK_ON_DEATH,eA)
local function bN(m)
if not ag then return end
if m==nil or OF.act.of(m)==nil then return end
if OF.util.has_flag(m.action,ACT_FLAG_AIR)then return end
ag=false
end
function OF.gm_ko_falls(ft)
local out={}
if type(ft)~="string"then return out end
for k,c in string.gmatch(ft,"(-?%d+):(%d+)")do
out[#out+1]={killer=tonumber(k),count=tonumber(c)}
end
return out
end
function OF.gm_ko_credit(before,now)
before,now=tonumber(before)or 0,tonumber(now)or 0
if now<=before then return 0 end
return now-before
end
local function cF()
local np=gNetworkPlayers[0]
if np==nil or type(np.globalIndex)~="number"then return end
for _,entry in ipairs(OF.util.connected_players())do
local who=entry.localIndex
if who~=0 then
local row=gPlayerSyncTable[who]
local dY=row~=nil and row[cq]or nil
if a2 and(type(dY)~="string"or dY=="")then aE[who]=0 end
if type(dY)=="string"then
local falls=OF.gm_ko_falls(dY)
local dt=falls[#falls]
local count=dt~=nil and dt.count or nil
if count~=nil and aE[who]~=nil and count<aE[who]then aE[who]=0 end
if count~=nil then
local before=aE[who]
if before==nil then
aE[who]=count
elseif count>before then
aE[who]=count
local bd,du=0,0
for _,fu in ipairs(falls)do
if fu.count>before then
du=du+1
if fu.killer==np.globalIndex then bd=bd+1 end
end
end
local dv=OF.gm_ko_credit(before,count)-du
if dv>0 and dt.killer==np.globalIndex then
bd=bd+dv
end
local eg=bd>0 and np.globalIndex or nil
local own=OF.teams.in_play()and OF.teams.same(0,who)
if eg==np.globalIndex and own then
if not X()and not a4()then
OF.util.publish_row(0,"ofScore",ab(0)-bd)
end
elseif eg==np.globalIndex then
dK=dK+bd
OF.util.publish_row(0,cv,dK)
if not X()and not a4()then
OF.util.publish_row(0,"ofScore",
ab(0)+bd)
end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("KO!"),nil,{tone="good"})
end
OF.gamemodes.cue("good")
end
end
end
end
end
end
end
function mode.update()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then cO()end
if d7()then return end
if OF.gamemodes.role(0)~=J then return end
if not c5 then ci(true)end
if X()then
aa=am()
if ab(0)~=aa then OF.util.publish_row(0,"ofScore",aa)end
end
local m=gMarioStates[0]
if m==nil then return end
if aR>0 then
aR=aR-1
if ap()then
aR=0
bk()
elseif aR==0 then
OF.notify.show("This stage has not been measured - no line to fight on",
"warn",6)
end
end
parts("update",m)
c2(m)
bN(m)
OF.gm_ko_credit_landed(m)
if ap()then bW(m)end
cE(m)
end
function OF.gm_ko_attack_kind(aC,c1)
if aC==ACT_PUNCHING or aC==ACT_MOVE_PUNCHING then
if(tonumber(c1)or 0)>=6 then return"kick"end
return"punch"
end
if aC==ACT_JUMP_KICK then return"jumpkick"end
local kit=OF.kokit
if aC~=nil and kit~=nil and kit.mine(aC)then
local id=kit.unpack(c1)
local mv=kit.LIST[id]
return mv~=nil and mv.key or tostring(aC)
end
if aC==ACT_DIVE or aC==ACT_DIVE_SLIDE then return"dive"end
if aC==ACT_GROUND_POUND then return"pound"end
if aC==ACT_GROUND_POUND_LAND then return"poundland"end
if aC==ACT_SLIDE_KICK or aC==ACT_SLIDE_KICK_SLIDE then
return"slidekick"
end
return tostring(aC)
end
local function cG(m)
if ai<=0 then return end
ai=ai-1
if(m.knockbackTimer or 0)~=0 then
ai=0
return
end
end
local ad={}
for _,fZ in ipairs({ACT_BACKWARD_AIR_KB,ACT_FORWARD_AIR_KB,
ACT_HARD_BACKWARD_AIR_KB,ACT_HARD_FORWARD_AIR_KB})do
if fZ~=nil then ad[fZ]=true end
end
OF.gm_ko_air_kb_actions=ad
function OF.gm_ko_credit_landed(m)
if m==nil or OF.act.of(m)==nil or aD==-1 then return false end
if OF.util.has_flag(m.action,ACT_FLAG_AIR)then return false end
if T>0 or ad[OF.act.of(m)]or aG[OF.act.of(m)]~=nil then return false end
if OF.util.has_flag(m.action,ACT_FLAG_INTANGIBLE or 0x80000000)then return false end
aD=-1
aN=0
return true
end
local U
local function bX(m)
if T<=0 then
if OF.kofeel~=nil then OF.kofeel.tumble_frame(m)end
return false
end
if not ad[OF.act.of(m)]then
T=0
return false
end
if OF.util.asks(OF.kohit,"holds")and OF.kohit.holds(m)then return false end
T=T-1
if T>0 then return false end
if OF.util.asks(OF.kohit,"hitstun_over")and OF.kohit.hitstun_over(m)then
if U~=nil then U()end
return true
end
if OF.util.asks(OF.kofeel,"keep_tumbling")and OF.kofeel.keep_tumbling(m,ba)then
if U~=nil then U()end
return true
end
local fQ,vy,fR=m.vel.x or 0,m.vel.y or 0,m.vel.z or 0
local across=math.sqrt(fQ*fQ+fR*fR)
if across>1 then m.faceAngle.y=atan2s(fR,fQ)end
set_mario_action(m,ACT_FREEFALL,0)
m.forwardVel=across
m.vel.x,m.vel.y,m.vel.z=fQ,vy,fR
if U~=nil then U()end
return true
end
do
local MV={
MOVE_STICK=40,
KO_NEUTRAL=24,
KO_FLICK=4,
}
local ms={
airJumpUsed=false,
upUsed=false,
spinUsed=false,
sideUsed=false,
helpless=false,
stickUpAway=99,
wasUp=false,
}
U=function()
ms.sideUsed=false
ms.airJumpUsed=false
ms.upUsed=false
ms.spinUsed=false
ms.helpless=false
end
local function cH(gx)
return OF.util.asks(OF.kokit,"mine")and OF.kokit.mine(gx)
end
local bh={}
for _,f_ in ipairs({ACT_JUMP,ACT_DOUBLE_JUMP,ACT_TRIPLE_JUMP,
ACT_FREEFALL,ACT_SIDE_FLIP,ACT_BACKFLIP,
ACT_LONG_JUMP,ACT_WALL_KICK_AIR})do
if f_~=nil then bh[f_]=true end
end
local function fv(m)
local dw=OF.act.of(m)or 0
if T>0 or ad[dw]or aG[dw]~=nil then
return true
end
if cH(dw)then return true end
if OF.util.has_flag(dw,cL)then return true end
if m.heldObj~=nil then return true end
if OF.util.has_flag(dw,ACT_FLAG_SWIMMING or 0x00002000)then return true end
if OF.util.has_flag(dw,ACT_FLAG_INTANGIBLE or 0x80000000)then return true end
local group=dw&(ACT_GROUP_MASK or 0x1C0)
if group==(ACT_GROUP_CUTSCENE or 0x100)
or group==(ACT_GROUP_AUTOMATIC or 0x140)then
return true
end
return false
end
local function eh(m,gK,gL)
local ei=0
if m.area~=nil and m.area.camera~=nil then ei=m.area.camera.yaw or 0 end
return atan2s(-gL,gK)+ei
end
br=function(m)
local c=m.controller
if c==nil or OF.act.of(m)==nil then return nil end
local gM=tonumber(c.stickX)or 0
local sy=tonumber(c.stickY)or 0
if math.abs(sy)<MV.KO_NEUTRAL then ms.stickUpAway=0
elseif ms.stickUpAway<99 then ms.stickUpAway=ms.stickUpAway+1 end
local eO=sy>=MV.MOVE_STICK and sy>=math.abs(gM)
local ej=eO and not ms.wasUp and ms.stickUpAway<=MV.KO_FLICK
ms.wasUp=eO
local fw=OF.util.has_flag(m.action,ep)
if not fw and not aG[OF.act.of(m)]then U()end
if ms.helpless and fw then
if OF.util.asks(OF.input,"poll")then OF.input.poll(m)end
OF.input.take(m,B_BUTTON)
OF.input.take(m,Z_TRIG)
if OF.util.has_flag(c.buttonPressed or 0,A_BUTTON)then
c.buttonPressed=c.buttonPressed-A_BUTTON
end
return nil
end
if fv(m)then return nil end
if ap()and ej then
local group=m.action&(ACT_GROUP_MASK or 0x1C0)
if fw then
if not ms.airJumpUsed and bh[OF.act.of(m)]then
ms.airJumpUsed=true
set_mario_action(m,ACT_DOUBLE_JUMP,0)
return ACT_DOUBLE_JUMP
end
elseif group==(ACT_GROUP_STATIONARY or 0)
or group==(ACT_GROUP_MOVING or 0x40)then
if OF.util.asks(OF.kokit,"jump")then
OF.kokit.squatTap=true
OF.kokit.jump(m)
return OF.act.of(m)
end
set_mario_action(m,ACT_JUMP,0)
return ACT_JUMP
end
end
return nil
end
function OF.gm_ko_note_stick(m)
local c=m.controller
local gN=c~=nil and(tonumber(c.stickX)or 0)or 0
local gl=c~=nil and(tonumber(c.stickY)or 0)or 0
ms.stickVert=0
if math.abs(gl)>=MV.MOVE_STICK and math.abs(gl)>=math.abs(gN)then
ms.stickVert=gl>0 and 1 or-1
end
end
function OF.gm_ko_plain_b(m)
if(ms.stickVert or 0)~=0 then return false end
if m~=nil and cH(OF.act.of(m)or 0)then return false end
return true
end
aV=function()
U()
ms.stickUpAway=99
return true
end
function OF.gm_ko_busy(m)return fv(m)end
function OF.gm_ko_helpless()return ms.helpless==true end
function OF.gm_ko_set_helpless(on)ms.helpless=on==true end
function OF.gm_ko_stick_yaw(m,gO,gP)return eh(m,gO,gP)end
function OF.gm_ko_side_used()return ms.sideUsed==true end
function OF.gm_ko_spend_side()ms.sideUsed=true end
local eP={up="upUsed",spin="spinUsed",side="sideUsed",air="airJumpUsed"}
function OF.gm_ko_spent(what)
local key=eP[what]
return key~=nil and ms[key]==true
end
function OF.gm_ko_spend(what)
local key=eP[what]
if key~=nil then ms[key]=true end
end
function OF.gm_ko_air_jump(m)
if m==nil or ms.airJumpUsed or not bh[OF.act.of(m)or 0]then return false end
ms.airJumpUsed=true
set_mario_action(m,ACT_DOUBLE_JUMP,0)
return true
end
function OF.gm_ko_moveset()
local kit=OF.kokit or{}
return{ground=kit.ACT_GROUND,dash=kit.ACT_DASH,air=kit.ACT_AIR,
airJumpUsed=ms.airJumpUsed,upUsed=ms.upUsed,
spinUsed=ms.spinUsed,helpless=ms.helpless}
end
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=J then return end
if not OF.util.can_play(0)then return end
cG(m)
bX(m)
OF.gm_ko_note_stick(m)
if not parts("before_moveset",m)then br(m)end
if not ap()then return end
cB(m)
cd(m)
end
do
local bS,dZ=0,30
mode.leadPin={
keys={},
eye=function()
bS=bS+1
if bS<dZ or not OF.util.asks(OF.koitems,"void_on_list")then return end
bS=0
for _,serial in ipairs(OF.koitems.void_on_list())do
OF.gamemodes.lead_tell("void",{s=serial})
end
end,
heard=function(tag,eQ)
if tag=="bombs"and OF.koitems~=nil then
OF.koitems.toldBombs=math.max(0,math.floor(tonumber(eQ.n)or 0))
elseif tag=="void"and OF.util.asks(OF.koitems,"host_drop")then
OF.koitems.host_drop(tonumber(eQ.s))
end
end,
}
end
local ct=30
local bB=0
function mode.scenery()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE and not OF.util.is_host()
and OF.gamemodes.room_by_global()~=nil and OF.gamemodes.asks_the_room()
and OF.util.asks(OF.koitems,"bombs")then
bB=bB+1
if bB>=ct then
bB=0
OF.gamemodes.lead_tell("bombs",{n=#OF.koitems.bombs()})
end
end
if al>0 then al=al-1 end
if aD>=0 then aN=aN+1 end
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then
cF()
aQ()
aY()
OF.gm_ko_bombs_frame()
end
bJ()
parts("scenery")
end
local function bT()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(J))do
if OF.gamemodes.in_contention(entry.localIndex)then
table.insert(list,entry)
end
end
return list
end
do
local SD={
SD_PERCENT=300,
SD_SECONDS=60,
SD_BOMBS_AFTER=20*30,
SD_BOMB_EVERY=25,
SD_BOMB_MOST=6,
SD_BOMB_LEAD=12,
SD_BOMB_SPREAD=120,
SD_BOMB_LIFE=450,
SD_BOMB_MARK=0x4F460200,
SD_KEY=aJ,
}
local sd={
seen=false,
frames=0,
bombWait=0,
}
local function bO()
local eB=gGlobalSyncTable[SD.SD_KEY]
if type(eB)~="string"or eB==""then return nil end
local f0,any={},false
for g in string.gmatch(eB,"%d+")do
f0[tonumber(g)]=true
any=true
end
if not any then return nil end
return f0
end
bA=function()
return bO()~=nil
end
mode.sd_tied=function()
return bO()or{}
end
bb=function(ek)
if OF.teams.in_play()or aL()then return false end
local eC={}
for _,entry in ipairs(OF.gamemodes.with_role(J))do
if ab(entry.localIndex)==ek and OF.util.can_play(entry.localIndex)
and entry.np~=nil and type(entry.np.globalIndex)=="number"then
table.insert(eC,tostring(entry.np.globalIndex))
end
end
if#eC<2 then return false end
OF.util.publish(aJ,table.concat(eC,","))
OF.gamemodes.set_round_clock((gGlobalSyncTable.ofGmLimit or 0)+SD.SD_SECONDS)
OF.groups.toast("MODE","Sudden death! The tied fight on at 300%, one life","warn",5)
return true
end
aQ=function()
if bO()==nil then
sd.seen=false
sd.frames=0
return false
end
sd.frames=sd.frames+1
if sd.seen then return false end
sd.seen=true
if OF.gamemodes.role(0)~=J then return false end
local gy=gNetworkPlayers[0]
if gy~=nil and bO()[gy.globalIndex]then
N=SD.SD_PERCENT
OF.util.publish_row(0,aw,N)
if X()then
bD=aI()-1
aa=am()
OF.util.publish_row(0,"ofScore",aa)
end
OF.notify.show("Sudden death - 300%, one life","warn",5)
else
OF.gamemodes.set_role(0,ay)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
OF.notify.show("Sudden death - the tied players fight it out","info",5)
end
return true
end
local function bU()
local found={}
if id_bhvBobomb==nil then return found end
local o=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvBobomb)
local guard=0
while o~=nil and guard<512 do
guard=guard+1
local ok,mark=pcall(function()return o.oBehParams end)
if ok and mark==SD.SD_BOMB_MARK then table.insert(found,o)end
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)
end
return found
end
local function cV()
local eD=0
for _,o in ipairs(bU())do
OF.util.optional("obj_mark_for_deletion",nil,o)
eD=eD+1
end
return eD
end
function OF.gm_ko_bomb_spot(m,eX,eY)
if m==nil or m.pos==nil then return nil end
local f1=m.vel or{x=0,z=0}
local x=m.pos.x+(f1.x or 0)*SD.SD_BOMB_LEAD+(eX or 0)
local z=m.pos.z+(f1.z or 0)*SD.SD_BOMB_LEAD+(eY or 0)
if ap()then z=O.z()end
if not OF.util.asks(OF.modifiers,"rain_floor")then return nil end
local ground=OF.modifiers.rain_floor(x,z,m)
if ground==nil then return nil end
return x,ground,z
end
aY=function()
if not bA()then return false end
for _,o in ipairs(bU())do
local fB,f2=o.oHeldState,o.oTimer
if(fB==nil or fB==0)and type(f2)=="number"and f2>SD.SD_BOMB_LIFE then
OF.util.optional("obj_mark_for_deletion",nil,o)
end
end
if sd.frames<SD.SD_BOMBS_AFTER then return false end
if sd.bombWait>0 then
sd.bombWait=sd.bombWait-1
return false
end
sd.bombWait=SD.SD_BOMB_EVERY
if not OF.util.asks(OF.modifiers,"bomb_mine_to_drop")
or not OF.modifiers.bomb_mine_to_drop()then return false end
if#bU()>=SD.SD_BOMB_MOST then return false end
local me=gNetworkPlayers[0]
local targets={}
for _,entry in ipairs(OF.gamemodes.with_role(J))do
local gQ=entry.np
local m=gMarioStates[entry.localIndex]
if gQ~=nil and me~=nil and m~=nil and m.pos~=nil
and(entry.localIndex==0 or OF.groups.beside(entry.localIndex))then
table.insert(targets,m)
end
end
if#targets==0 then return false end
local m=targets[OF.util.random_int(1,#targets)]
local x,ground,z=OF.gm_ko_bomb_spot(m,
OF.util.random_int(-SD.SD_BOMB_SPREAD,SD.SD_BOMB_SPREAD),
OF.util.random_int(-SD.SD_BOMB_SPREAD,SD.SD_BOMB_SPREAD))
if x==nil then return false end
local fC=OF.modifiers.bomb_drop(x,ground,z)
if fC==nil then return false end
local made=OF.util.optional("spawn_sync_object",nil,
id_bhvBobomb,E_MODEL_BLACK_BOBOMB,x,ground+fC,z,
OF.util.spawn_setup(function(o)
o.oBehParams=SD.SD_BOMB_MARK
o.oAction=BOBOMB_ACT_LAUNCHED
o.oVelY=0
o.oForwardVel=0
end))
return made~=nil
end
local function dA(o)
if o==nil then return end
local ok,mark=pcall(function()return o.oBehParams end)
if not ok or mark~=SD.SD_BOMB_MARK then return end
local eE=nil
if OF.util.asks(OF.modifiers,"bomb_drop")then
eE=OF.modifiers.bomb_drop(o.oPosX,o.oPosY,o.oPosZ)
end
if eE==nil then
OF.util.optional("obj_mark_for_deletion",nil,o)
return
end
o.oPosY=o.oPosY+eE
o.oAction=BOBOMB_ACT_LAUNCHED
o.oVelY=0
o.oForwardVel=0
end
if id_bhvBobomb~=nil then
at_load("hook_behavior",id_bhvBobomb,OBJ_LIST_DESTRUCTIVE or 2,false,
dA,nil)
end
local function cI(o)
local by=tonumber(parts("blame",o))
local me=gNetworkPlayers[0]
if by==nil or by<0 or(me~=nil and by==me.globalIndex)then return nil end
if not OF.teams.in_play()or OF.util.local_from_global==nil then return nil end
local li=OF.util.local_from_global(by)
if li==nil or li==0 or gMarioStates[li]==nil then return nil end
if not OF.teams.same(li,0)then return nil end
return li
end
local function b8(m,o,dB)
if m==nil or m.playerIndex~=0 or o==nil then return end
if dB~=(INTERACT_DAMAGE or(1<<3))then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if id_bhvExplosion==nil
or OF.util.optional("obj_has_behavior_id",0,o,id_bhvExplosion)~=1 then
return
end
local gz=cI(o)
if gz~=nil and OF.teams.refuses_hit(gMarioStates[gz],m)then return false end
end
OF.gamemodes.hook("knockout",HOOK_ALLOW_INTERACT,b8)
local function dI(m,o,dC,d_)
if m==nil or m.playerIndex~=0 or o==nil then return end
if d_~=true then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=J or al>0 then return end
if dC~=(INTERACT_DAMAGE or(1<<3))then return end
if id_bhvExplosion==nil
or OF.util.optional("obj_has_behavior_id",0,o,id_bhvExplosion)~=1 then
return
end
if aG[OF.act.of(m)]==nil and not ad[OF.act.of(m)]then return end
local d=bu.bomb.d*(tonumber(az("taken_scale","bomb"))or 1)
if cI(o)~=nil then d=d*(tonumber(OF.korules and OF.korules.TEAM_DAMAGE)or 0.5)end
N=math.min(ae,N+d)
OF.util.publish_row(0,aw,N)
local blast={pos={x=o.oPosX or 0,y=o.oPosY or 0,z=o.oPosZ or 0},
faceAngle={y=0},flags=0}
local fD=aA(blast,m,"bomb",N,d)
if fD~=nil then
T=OF.gm_ko_hitstun(fD)
ba=fD
end
local by=tonumber(parts("blame",o))
local me=gNetworkPlayers[0]
if by~=nil and by>=0 and(me==nil or by~=me.globalIndex)then
aD=by
aN=0
end
parts("hit_taken",d,aD)
if aL()and a5(N)<=0 then aj(m,"hp")end
if ap()and m.vel~=nil then
local gA,gB=OF.gm_ko_along_line(m.vel.x,m.vel.z,m.pos.x-blast.pos.x)
m.vel.x,m.vel.z=gA,gB
m.slideVelX,m.slideVelZ=gA,gB
end
if fD~=nil and OF.util.asks(OF.kohit,"struck")then OF.kohit.struck(m,fD,OF.kohit.lag_of(d))end
end
OF.gamemodes.hook("knockout",HOOK_ON_INTERACT,dI)
local cJ,el=110,20
local ao={}
function OF.gm_ko_bombs_frame()
if id_bhvBobomb==nil then return 0 end
local gm=ap()
local m=gMarioStates[0]
local mine=m~=nil and m.pos~=nil and OF.gamemodes.role(0)==J
and OF.util.can_play(0)and al<=0
local cW=nil
if m~=nil and ACT_PICKING_UP~=nil and m.action==ACT_PICKING_UP then
cW=m.usedObj
end
local d0=0
local fE={}
local o=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvBobomb)
local guard=0
while o~=nil and guard<256 do
guard=guard+1
fE[o]=true
local dL=cW~=nil and o==cW
local eF=(o.oHeldState or 0)~=0 or dL
if gm and not eF then
o.oPosZ=O.z()
local yaw=o.oMoveAngleYaw or 0
local eR=math.sin(yaw*math.pi/0x8000)>=0 and 0x4000 or-0x4000
o.oMoveAngleYaw,o.oFaceAngleYaw=eR,eR
end
if dL or(eF and o.heldByPlayerIndex==0)then
ao[o]=0
elseif ao[o]~=nil then
ao[o]=ao[o]+1
end
if mine and not eF and o.oAction~=(BOBOMB_ACT_EXPLODE or 3)
and(ao[o]==nil or ao[o]>el)then
local dx,dy,dz=m.pos.x-o.oPosX,m.pos.y-o.oPosY,m.pos.z-o.oPosZ
if dx*dx+dz*dz<=cJ*cJ and math.abs(dy)<=160 then
o.oAction=BOBOMB_ACT_EXPLODE or 3
d0=d0+1
end
end
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)
end
for k in pairs(ao)do
if not fE[k]then ao[k]=nil end
end
return d0
end
function OF.gm_ko_sudden_death()
return{on=bA(),list=bO(),frames=sd.frames,
bombs=#bU(),seen=sd.seen,
rain=aY,enter=aQ}
end
aP=function()
sd.seen=false
sd.frames=0
sd.bombWait=0
cV()
if OF.util.is_host()and gGlobalSyncTable[SD.SD_KEY]~=nil
and gGlobalSyncTable[SD.SD_KEY]~=""then
OF.util.publish(aJ,"")
end
end
end
function mode.host_update()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then parts("host_update")end
if bA()and not OF.teams.in_play()then
local gn,left=mode.sd_tied(),{}
for _,entry in ipairs(bT())do
if entry.np~=nil and gn[entry.np.globalIndex]then table.insert(left,entry)end
end
if#left==1 then
OF.gamemodes.finish("@ won the sudden death.",
left[1].np.name,left[1].np.name)
elseif#left==0 then
OF.gamemodes.finish(OF.gamemodes.NO_CONTEST)
end
return
end
if not X()then return end
if OF.teams.in_play()then
local eG=OF.teams.last_side_standing(function(cK)
return OF.gamemodes.role(cK)==J
and OF.gamemodes.in_contention(cK)
end)
if eG~=nil then
OF.gamemodes.finish(OF.teams.survival_text(eG),
OF.gamemodes.team_winner(eG))
end
return
end
local left=bT()
if#left==1 then
OF.gamemodes.finish("@ won.",
left[1].np.name,left[1].np.name)
return
end
if#left==0 then
OF.gamemodes.finish(OF.gamemodes.NO_CONTEST)
end
end
function OF.gm_ko_tiebreak(eZ,fS,eo)
local best,out=nil,{}
for _,e in ipairs(eZ or{})do
local k=fS(e.localIndex)or 0
if best==nil or k>best then best,out=k,{e}
elseif k==best then out[#out+1]=e end
end
if#out<=1 then return out end
local low,c6=nil,{}
for _,e in ipairs(out)do
local p=math.floor(eo(e.localIndex)or 0)
if low==nil or p<low then low,c6=p,{e}
elseif p==low then c6[#c6+1]=e end
end
return c6
end
function mode.on_timeout()
if OF.teams.in_play()then
local fF=OF.teams.leader()
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner(fF))
return
end
if bA()then
local left=bT()
if#left==1 then
OF.gamemodes.finish("@ won the sudden death.",
left[1].np.name,left[1].np.name)
else
OF.gamemodes.finish("Sudden death ran out - a draw.")
end
return
end
local ak,names=OF.gamemodes.best_of(
OF.gamemodes.with_role(J),
function(entry)return ab(entry.localIndex)end)
if ak~=nil and#names>1 then
local eH={}
for _,entry in ipairs(OF.gamemodes.with_role(J))do
if ab(entry.localIndex)==ak then eH[#eH+1]=entry end
end
local kept=OF.gm_ko_tiebreak(eH,function(gR)
local row=gPlayerSyncTable[gR]
return tonumber(row~=nil and row[cv]or 0)or 0
end,aU)
if#kept==1 and kept[1].np~=nil then
OF.gamemodes.finish("@ won the tie on KOs and damage.",kept[1].np.name,kept[1].np.name)
return
end
end
if ak==nil then
OF.gamemodes.finish(OF.gamemodes.NO_CONTEST)
elseif#names>1 then
if bb(ak)then return end
OF.gamemodes.finish("Time - a draw at @ each.",nil,ak)
elseif X()then
OF.gamemodes.finish(ak==1 and"@ won with 1 stock."or"@ won with @ stocks.",
names[1],names[1],ak)
elseif a4()then
OF.gamemodes.finish(ak==1 and"@ wins with 1 coin."or"@ wins with @ coins.",
names[1],names[1],ak)
else
OF.gamemodes.finish(ak==1 and"@ wins on 1 point."or"@ wins on @ points.",
names[1],names[1],ak)
end
end
function mode.standing(d1)
if OF.gamemodes.role(d1)==ay then return"OUT"end
return nil
end
local dD=250
local b9={x=0,y=0,z=0}
local dJ={x=0,y=0,z=0}
function OF.gm_ko_percent_here(who)
return who==0 or OF.groups.beside(who)
end
local function ce()
for _,entry in ipairs(OF.gamemodes.with_role(J))do
local who=entry.localIndex
local m=gMarioStates[who]
local gS=gNetworkPlayers[who]
if m~=nil and m.pos~=nil and gS~=nil and OF.gm_ko_percent_here(who)then
local at=dJ
at.x,at.y,at.z=m.pos.x,m.pos.y+dD,m.pos.z
if OF.util.world_screen(at,b9)then
local r,g,b=255,255,255
if who==0 then r,g,b=255,215,0 end
local label=tostring(aU(who)).."%"
if aL()then
label=OF.lang.fill("@ HP",tostring(dQ(who)))
end
OF.util.world_label(b9.x,b9.y,
label,1.0,r,g,b,255)
end
end
end
end
function OF.gm_ko_board()
local eS=OF.gamemodes.score_board(J,ab,
function(_,entry)
if aL()then
return OF.lang.fill("@ HP",tostring(dQ(entry.localIndex)))
.."   "..tostring(dd(entry.localIndex))
end
if a4()then
return tostring(aU(entry.localIndex)).."%   "
..tostring(math.max(0,ab(entry.localIndex)))
end
return tostring(aU(entry.localIndex)).."%   "
..tostring(dd(entry.localIndex))
end)
for _,entry in ipairs(OF.gamemodes.score_board(ay,ab,
function(_,out)
return OF.lang.t("OUT").."   "..tostring(dd(out.localIndex))
end))do
table.insert(eS,entry)
end
return eS
end
local ax={x=0,y=0,z=0}
local aX={x=0,y=0,z=0}
local c7,c8,c9,da=255,70,60,150
local function ca()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if a0()then return false end
local box=cD()
if box==nil then return false end
local left,right=box.left,box.right
local top=box.top
local low=box.koBottom or box.wrapBottom or(box.y-a9)
if ap()then
local z=box.z
ax.x,ax.y,ax.z=left,low,z
aX.x,aX.y,aX.z=left,top,z
OF.util.world_line(ax,aX,3,c7,c8,c9,da)
ax.x,aX.x=right,right
OF.util.world_line(ax,aX,3,c7,c8,c9,da)
ax.x,ax.y,aX.x,aX.y=left,top,right,top
OF.util.world_line(ax,aX,3,c7,c8,c9,da)
if box.lane and box.koBottom~=nil then
ax.x,ax.y,aX.x,aX.y=left,low,right,low
OF.util.world_line(ax,aX,3,c7,c8,c9,da)
end
return true
end
return false
end
function OF.gm_ko_box_drawn()
return ca()
end
function mode.controls_lines()
return parts("controls")
end
function mode.hud()
ca()
ce()
if d7()then
OF.gamemodes.out_banner(nil,parts("out_offer"))
return
end
local eT=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
if al>0 then
eT("safe",OF.lang.t("Safe"),{prio=60,tone="good"})
end
local under=parts("under_line")
if under~=nil then
eT("part",under,{prio=20,tone="ink2"})
end
parts("hud")
end
function mode.cluster()
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then return nil end
if not OF.util.asks(OF.gamemodes,"ffa_cluster")then return nil end
return OF.gamemodes.ffa_cluster(mode)
end
function mode.out_cause()return"That was your last stock"end
mode.presets={
{key="classic",name="Classic",help="the usual round",sets={}},
{key="stock",name="Classic stock",help="three stocks, seven minutes",
sets={rule="stock",lv="three",min="seven"}},
{key="time2",name="Time 2 min",help="most points in two minutes",
sets={rule="time",min="two"}},
{key="sudden",name="Sudden death",help="one stock, everybody at 300%",
sets={rule="stock",lv="one",p="3"}},
{key="turbo",name="Turbo",help="hit points, and a hit cancels into the next",
sets={rule="turbo"}},
{key="stamina",name="Stamina",help="hit points each stock",
sets={rule="hp"}},
}
do
local api={
mode=mode,
MOVES=bu,
ROLE_FIGHT=J,
ROLE_OUT=ay,
PCT_KEY=aw,
LINE_Z=cf,
LINE_X=bC,
RIM=aM,
}
function api.fighting()
return OF.gamemodes.current()==mode
and OF.gamemodes.state()==OF.gamemodes.ACTIVE
and OF.gamemodes.role(0)==J and OF.util.can_play(0)
end
function api.plain_b(m)return OF.gm_ko_plain_b(m)end
function api.percent()return N end
function api.grace()return al end
api.RESPAWN_GRACE=bf
function api.set_grace(frames)
al=math.max(0,math.floor(tonumber(frames)or 0))
return al
end
function api.hitstun()return T end
function api.last_kb()return ba end
function api.hp_of(d2)return dQ(d2)end
function api.hp_full()return cZ()end
function api.knock_out(m,edge)return aj(m,edge)end
api.FALL_KEY=cq
api.BLAST_TOP=bz
function api.add_hitstun(n)
if T>0 then T=T+math.max(0,math.floor(tonumber(n)or 0))end
return T
end
function api.clear_hitstun()T=0 end
function api.air_kb(f3)return f3~=nil and ad[f3]==true end
function api.ground_kb(f4)return f4~=nil and aG[f4]~=nil end
api.METAL_DAMAGE=bY
function api.damage_scale(eI,fG)
return tonumber(az("damage_scale",eI,fG))or 1
end
function api.landed(dE,kind)
if dE==nil or dE.playerIndex~=0 then return false end
if OF.gamemodes.role(0)~=J then return false end
if a3()then
ai=b0
aO=kind
end
if al<=0 and OF.gamemodes.current()==mode
and OF.gamemodes.state()==OF.gamemodes.ACTIVE
and OF.gamemodes.option_now("vamp")=="on"then
N=math.max(0,N-bZ)
OF.util.publish_row(0,aw,N)
end
return true
end
function api.turbo_open()return ai>0 end
function api.turbo_from()return aO end
function api.turbo_spend()
ai=0
aO=nil
end
function api.on_hp()return aL()end
function api.on_coins()return a4()end
function api.on_stocks()return X()end
function api.on_turbo()return a3()end
function api.flat_on()return ap()end
function api.stocks_left()return am()end
function api.box()return cD()end
function api.stage_of(level,area)return O.of(level,area)end
function api.score_of(d3)return ab(d3)end
function api.percent_of(d4)return aU(d4)end
function api.set_score(n)
OF.util.publish_row(0,"ofScore",math.max(0,math.floor(tonumber(n)or 0)))
end
function api.set_percent(p)
p=tonumber(p)or 0
if p<0 then p=0 end
if p>ae then p=ae end
N=p
OF.util.publish_row(0,aw,math.floor(N))
if aL()and a5(N)<=0 and aj~=nil then
aj(gMarioStates[0],"hp")
end
return N
end
function api.take_hit(from,kind,av,aZ,judged)
local m=gMarioStates[0]
if m==nil or m.vel==nil or not api.fighting()or al>0 then return nil end
if from==nil then from={pos=m.pos,faceAngle={y=0},flags=0}end
local fH=false
if not judged then
local by=tonumber(aZ)
local me=gNetworkPlayers[0]
local gp=by~=nil and by>=0 and(me==nil or by~=me.globalIndex)
and OF.util.local_from_global~=nil and OF.util.local_from_global(by)or nil
local them=gp~=nil and gMarioStates[gp]or nil
if them~=nil and OF.teams.in_play()and OF.teams.same(gp,0)then
if OF.teams.refuses_hit(them,m)then return nil end
fH=true
end
end
if parts("blocks",kind,av,from)then return nil end
av=tonumber(av)or OF.gm_ko_move(kind).d
if fH then av=av*(tonumber(OF.korules and OF.korules.TEAM_DAMAGE)or 0.5)end
av=av*(tonumber(az("taken_scale",kind))or 1)
N=math.min(ae,N+av)
OF.util.publish_row(0,aw,math.floor(N))
local kb=aA(from,m,kind,N,av)
if kb~=nil then
T=OF.gm_ko_hitstun(kb)
ba=kb
end
if ap()and from.pos~=nil then
local gC,gD=OF.gm_ko_along_line(m.vel.x,m.vel.z,m.pos.x-from.pos.x)
m.vel.x,m.vel.z=gC,gD
m.slideVelX,m.slideVelZ=gC,gD
end
local me=gNetworkPlayers[0]
aZ=tonumber(aZ)
if aZ~=nil and aZ>=0 and(me==nil or aZ~=me.globalIndex)then
aD=aZ
aN=0
end
parts("hit_taken",av,aD)
if not judged and kb~=nil and OF.util.asks(OF.kohit,"struck")then
OF.kohit.struck(m,kb,av>0 and OF.kohit.lag_of(av)or 0)
if OF.util.asks(OF.kohit,"feel")then OF.kohit.feel(m,{x=m.pos.x,y=m.pos.y+80,z=m.pos.z},av,false)end
if av>=12 then
OF.util.optional("set_camera_shake_from_hit",nil,av>=18 and(SHAKE_LARGE_DAMAGE or 5)or(SHAKE_MED_DAMAGE or 4))
end
end
if aL()and a5(N)<=0 then aj(m,"hp")end
return kb or 0
end
function api.lend_stock()
if not X()or am()<2 then return false end
bD=bD+1
aa=am()
OF.util.publish_row(0,"ofScore",aa)
return true
end
function api.borrow_stock()
if not X()or OF.gamemodes.role(0)~=ay then return false end
bD=aI()-1
aa=am()
N=OF.gm_ko_start_percent()
al=bf
aD,aN,T=-1,0,0
ag=false
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then
OF.spectate.stop()
end
OF.gamemodes.set_role(0,J)
OF.util.publish_row(0,"ofGmTime",0)
OF.util.publish_row(0,aw,N)
OF.util.publish_row(0,"ofScore",aa)
aR=bj
return true
end
OF.gm_ko_api=api
end
mode.options=mode.options or{}
mode.options[#mode.options+1]=OF.gamemodes.SIDES_ROW
OF.gamemodes.options_changed()
function mode.may_bank(d5)
if not X()then return true end
local left=OF.util.row_score(gPlayerSyncTable[d5])
if type(left)=="number"and left<aI()then return false end
return true
end
mode.contract={
syncKeys={"ofM_KoSD"},
death="fake",
respawn="own",
late="watch",
leaves=function(i,why)return i,why end,
endStats={"Score","Falls"},
controls={
{button="B",text="Attack"},
{button="A",text="Jump"},
{button="Z",text="Shield"},
},
rules="Damage is a percentage: the higher yours, the further a hit throws you. Past any edge is a KO. On stocks the last one left wins; on time, most KOs.",
}
function mode.end_stat(key,i)
if key=="Score"then return OF.util.score(i)end
if key=="Falls"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
