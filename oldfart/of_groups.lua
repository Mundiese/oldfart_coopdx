OF=OF or{}
OF.groups=OF.groups or{}
local groups=OF.groups
groups.FREE=0
groups.MODE=1
groups.RUN=2
groups.NAMES={[0]="FREE",[1]="MODE",[2]="RUN"}groups.PRACTICE=4
groups.NAMES[4]="PRACTICE"groups.PLAY="PLAY"groups.WAIT="WAIT"groups.WATCH="WATCH"groups.ROLE_OF_CODE={p="PLAY",w="WAIT",s="WATCH"}groups.CODE_OF_ROLE={PLAY="p",WAIT="w",WATCH="s"}groups.LIST_KEY={[1]="ofGM",[2]="ofGR",[4]="ofGP"}groups.ACTS_PER_INSTANCE=6
groups.CREDITS_ACT=99
groups.MODE_INSTANCE=40
groups.RUN_INSTANCES={}for k=6,24 do
if k~=16 then groups.RUN_INSTANCES[#groups.RUN_INSTANCES+1]=k end
end
groups.SUB_INSTANCES={}for k=25,39 do groups.SUB_INSTANCES[#groups.SUB_INSTANCES+1]=k end
groups.SUB_INSTANCES[#groups.SUB_INSTANCES+1]=41
groups.APART={[1]=false,[2]=true,[4]=true}
function groups.act_of(k,a)a=math.floor(tonumber(a)or 1)if a<1 or a>groups.ACTS_PER_INSTANCE then a=1 end
return math.floor(k)*groups.ACTS_PER_INSTANCE+a
end
groups.HUB_CLONES={{vanilla=LEVEL_CASTLE_GROUNDS,entry="level_of_hub_grounds_entry",name="Castle Grounds",short="of_hub_grounds",reach=25000,echo={0x08,0x08,0x08},node=0x04},{vanilla=LEVEL_CASTLE,entry="level_of_hub_inside_entry",name="Castle",short="of_hub_inside",reach=20000,echo={0x20,0x20,0x30},node=0x01},{vanilla=LEVEL_CASTLE_COURTYARD,entry="level_of_hub_courtyard_entry",name="Castle Courtyard",short="of_hub_courtyard",reach=20000,echo={0x08,0x08,0x08},node=0x01},}
local ax={}
local ad={}
local aM={}for _,row in ipairs(groups.HUB_CLONES)do
if row.vanilla~=nil then aM[row.vanilla]=row end
end
local bD=0x0A
local aI={}for _,name in ipairs({"LEVEL_BOB","LEVEL_WF","LEVEL_JRB","LEVEL_CCM","LEVEL_BBH","LEVEL_HMC","LEVEL_LLL","LEVEL_SSL","LEVEL_DDD","LEVEL_SL","LEVEL_WDW","LEVEL_TTM","LEVEL_THI","LEVEL_TTC","LEVEL_RR"})do
local level=_G[name]if type(level)=="number"then aI[level]=true end
end
local ae=50
local aT=15
groups.ALIAS_COURSES={{short="bob",level="LEVEL_BOB",course="COURSE_BOB",reach=15000,echo={0x08,0x08,0x08}},{short="wf",level="LEVEL_WF",course="COURSE_WF",reach=13000,echo={0x08,0x08,0x08}},{short="jrb",level="LEVEL_JRB",course="COURSE_JRB",reach=20000,echo={0x10,0x18,0x18}},{short="ccm",level="LEVEL_CCM",course="COURSE_CCM",reach=17000,echo={0x10,0x38,0x38}},{short="bbh",level="LEVEL_BBH",course="COURSE_BBH",reach=28000,echo={0x28,0x28,0x28}},{short="hmc",level="LEVEL_HMC",course="COURSE_HMC",reach=16000,echo={0x28,0x28,0x28}},{short="lll",level="LEVEL_LLL",course="COURSE_LLL",reach=22000,echo={0x08,0x30,0x30}},{short="ssl",level="LEVEL_SSL",course="COURSE_SSL",reach=15000,echo={0x08,0x30,0x30}},{short="ddd",level="LEVEL_DDD",course="COURSE_DDD",reach=17000,echo={0x10,0x20,0x20}},{short="sl",level="LEVEL_SL",course="COURSE_SL",reach=14000,echo={0x10,0x28,0x28}},{short="wdw",level="LEVEL_WDW",course="COURSE_WDW",reach=17000,echo={0x10,0x18,0x18}},{short="ttm",level="LEVEL_TTM",course="COURSE_TTM",reach=15000,echo={0x08,0x08,0x08}},{short="thi",level="LEVEL_THI",course="COURSE_THI",reach=20000,echo={0x0c,0x0c,0x20}},{short="ttc",level="LEVEL_TTC",course="COURSE_TTC",reach=18000,echo={0x18,0x18,0x18}},{short="rr",level="LEVEL_RR",course="COURSE_RR",reach=20000,echo={0x20,0x20,0x20}},}
local bI={}
local b9={}
function groups.register_clones()for _,row in ipairs(groups.HUB_CLONES)do
if row.level==nil and row.vanilla~=nil then
local have=true
if type(mod_file_exists)=="function"then
local ok,eh=pcall(mod_file_exists,"levels/"..row.entry..".lvl")if ok and eh==false then have=false end
end
if have and type(level_register)=="function"then
local ok,number=pcall(level_register,row.entry,COURSE_NONE or 0,row.name,row.short,row.reach,row.echo[1],row.echo[2],row.echo[3])number=ok and tonumber(number)or nil
if number~=nil and number>=ae then
row.level=math.floor(number)ax[row.vanilla]=row.level
ad[row.level]=row.vanilla
aM[row.level]=row
end
end
end
end
groups.register_aliases()end
function groups.register_aliases()if type(level_register)~="function"then return end
for _,row in ipairs(groups.ALIAS_COURSES)do
local vanilla=_G[row.level]
local course=_G[row.course]if type(vanilla)=="number"and bI[vanilla]==nil then
local name=row.short
if type(get_level_name)=="function"then
local ok,ck=pcall(get_level_name,course or 0,vanilla,1)if ok and type(ck)=="string"and ck~=""then name=ck end
end
local ei={}for dZ=1,groups.ACTS_PER_INSTANCE do
local entry="level_of_al_"..row.short..dZ.."_entry"
local have=true
if type(mod_file_exists)=="function"then
local ok,ej=pcall(mod_file_exists,"levels/"..entry..".lvl")if ok and ej==false then have=false end
end
if have then
local ok,number=pcall(level_register,entry,course or 0,name,"of_al_"..row.short..dZ,row.reach,row.echo[1],row.echo[2],row.echo[3])number=ok and tonumber(number)or nil
if number~=nil and number>=ae then
number=math.floor(number)ei[dZ]=number
ad[number]=vanilla
b9[number]=dZ
end
end
end
bI[vanilla]=ei
end
end
end
function groups.alias_of(level,a)
local ek=bI[groups.vanilla_of(level)]return ek~=nil and ek[math.floor(tonumber(a)or 1)]or nil
end
function groups.is_alias(level)return level~=nil and b9[level]~=nil
end
groups.faults=groups.faults or{}groups.faultCount=groups.faultCount or 0
local c6=48
function groups.fault(key,detail)if groups.faults[key]~=nil then
groups.faults[key].n=groups.faults[key].n+1
return false
end
if groups.faultCount>=c6 then return false end
groups.faultCount=groups.faultCount+1
groups.faults[key]={n=1,detail=tostring(detail or"")}print("[groups] "..key..(detail~=nil and(": "..tostring(detail))or""))return true
end
local function cl()
local owner={}
local function c7(list,who)for _,k in ipairs(list or{})do
if type(k)~="number"or k<1 or k%1~=0
or groups.act_of(k,groups.ACTS_PER_INSTANCE)>255 then
groups.fault("instance table",who.." names instance "..tostring(k))elseif k==(groups.CREDITS_ACT-1)//groups.ACTS_PER_INSTANCE then
groups.fault("instance table",who.." names the credits act's instance "..k)elseif owner[k]~=nil then
groups.fault("instance table","instance "..k.." is "..owner[k].."'s and "..who.."'s")else
owner[k]=who
end
end
end
c7({groups.MODE_INSTANCE},"MODE")c7(groups.RUN_INSTANCES,"RUN")c7(groups.SUB_INSTANCES,"SUB")end
function groups.decode(raw)if type(raw)~="string"or raw==""then return nil end
local serial,fX,el=string.match(raw,"^(%d+)|(%d+)|(.*)$")if serial==nil then return nil end
local list={serial=tonumber(serial),act=tonumber(fX),members={},order={},inst={}}list.pin=tonumber(string.match(el,"~(%d+)"))for gA,code,k in string.gmatch(el,"(%d+):(%a)(%d*)")do
local index=tonumber(gA)
local role=groups.ROLE_OF_CODE[code]if index~=nil and role~=nil and index>=0 and index<(MAX_PLAYERS or 16)and list.members[index]==nil then
list.members[index]=role
list.order[#list.order+1]=index
list.inst[index]=tonumber(k)end
end
return list
end
function groups.encode(serial,fY,d8,fj)
local parts={}if tonumber(fj)~=nil then parts[#parts+1]=string.format("~%.0f",math.floor(tonumber(fj)))end
for _,entry in ipairs(d8 or{})do
local code=groups.CODE_OF_ROLE[entry.role or groups.PLAY]if code~=nil and type(entry.gi)=="number"then
local k=tonumber(entry.inst)parts[#parts+1]=string.format("%.0f:%s",math.floor(entry.gi),code)..(k~=nil and string.format("%.0f",math.floor(k))or"")end
end
return string.format("%.0f|%.0f|%s",math.floor(tonumber(serial)or 0),math.floor(tonumber(fY)or 0),table.concat(parts,","))end
local cache={[1]={raw=false},[2]={raw=false},[4]={raw=false}}
local function P(g)
local cm=cache[g]if cm==nil then return nil end
local key=groups.LIST_KEY[g]
local raw=nil
if gGlobalSyncTable~=nil then raw=gGlobalSyncTable[key]end
if type(raw)~="string"then raw=""end
if cm.raw~=raw then
cm.raw=raw
cm.list=groups.decode(raw)end
return cm.list
end
local function aU(i)
local fp=gNetworkPlayers[i or 0]if fp==nil or not fp.connected then return nil end
return fp.globalIndex
end
local T=nil
local frame=0
local bR,bE,cS,cT,bS,cU={},-1,nil,nil,nil,nil
local a4
function groups.of(i)i=i or 0
local sync=gGlobalSyncTable
local rm=sync~=nil and sync.ofGM or nil
local rr=sync~=nil and sync.ofGR or nil
local rp=sync~=nil and sync.ofGP or nil
if bE~=frame or cS~=rm or cT~=rr or bS~=T or cU~=rp then
for k in pairs(bR)do bR[k]=nil end
bE,cS,cT,bS,cU=frame,rm,rr,T,rp
end
local g=bR[i]if g==nil then
g=a4(i)bR[i]=g
end
return g
end
a4=function(i)
local gi=aU(i or 0)if gi==nil then return groups.FREE end
local mode=P(groups.MODE)
local g=groups.FREE
local list=nil
if mode~=nil and mode.members[gi]~=nil then
g,list=groups.MODE,mode
else
local run=P(groups.RUN)if run~=nil and run.members[gi]~=nil then
g,list=groups.RUN,run
else
local dK=P(groups.PRACTICE)if dK~=nil and dK.members[gi]~=nil then g,list=groups.PRACTICE,dK end
end
end
if g~=groups.FREE and(i or 0)==0 and T~=nil
and T.g==g and T.serial==list.serial then
return groups.FREE
end
return g
end
function groups.has_list(g)
local list=P(g)return list~=nil and#list.order>0
end
function groups.mine()return groups.of(0)end
function groups.role(i)
local g=groups.of(i)if g==groups.FREE or g==groups.PRACTICE then return nil end
local list=P(g)return list~=nil and list.members[aU(i or 0)]or nil
end
function groups.inst_of(i,g)g=g or groups.of(i)if g==groups.FREE then return nil end
local list=P(g)
local fZ=aU(i or 0)if list==nil or fZ==nil then return nil end
return list.inst[fZ]end
function groups.same(i,j)return groups.of(i)==groups.of(j or 0)end
function groups.same_world(i)if i==nil or i==0 then return true end
local a,b=gNetworkPlayers[0],gNetworkPlayers[i]if b==nil or not b.connected or not b.currPositionValid then return false end
if not groups.same(i,0)then return false end
return a.currCourseNum==b.currCourseNum and a.currActNum==b.currActNum
and a.currLevelNum==b.currLevelNum and a.currAreaIndex==b.currAreaIndex
end
function groups.audience(g)
local out={}for i=0,(MAX_PLAYERS or 16)-1 do
local f_=gNetworkPlayers[i]if f_~=nil and f_.connected and groups.of(i)==g then out[#out+1]=i end
end
return out
end
function groups.serial(g)
local list=P(g)return list~=nil and list.serial or 0
end
groups.KEY_OWNER={ofRoundRules="MODE",ofRoundMods="MODE",ofSideZones="MODE",ofTeamCount="MODE",ofTeamsOn="MODE",ofTeamRound="MODE",ofHzKit="MODE",ofHzMeter="MODE",ofHzWin="MODE",ofHzWorld="MODE",ofHzWorld2="MODE",ofHzWorks="MODE",ofRunRules="RUN",ofArenaClear="ROUND",ofArenaEnemies="ROUND",ofArenaHazards="ROUND",ofArenaPlace="ROUND",ofArenaSweep="ROUND",ofUndoWarp="ROUND",ofBoardTonight="ROUND",ofBoardTonight2="ROUND",ofStandings="ROUND",}
function groups.key_owner(key)if type(key)~="string"then return nil end
local named=groups.KEY_OWNER[key]if named~=nil then return named end
if string.sub(key,1,4)=="ofM_"or string.sub(key,1,4)=="ofGm"or key=="ofGM"then return"MODE"end
if string.sub(key,1,5)=="ofRun"or string.sub(key,1,4)=="ofSr"or key=="ofGR"then return"RUN"end
local eo=string.match(key,"^ofTt[ABC](%d+)$")if eo~=nil and tonumber(eo)>=9 then return"MODE"end
return"FREE"end
groups.HOLD_KEY="ofLock"
function groups.held()
local v=nil
if gGlobalSyncTable~=nil then v=gGlobalSyncTable[groups.HOLD_KEY]end
return v~=nil and v~=false and v~=""end
local aV=groups.FREE
function groups.free_here()return groups.mine()==groups.FREE and aV==groups.FREE
and not groups.held()and not groups.returning()end
function groups.free_rules()return groups.mine()==groups.FREE and aV==groups.FREE and not groups.held()end
function groups.saw_group(g)if g==aV then return end
aV=g
if OF.modifiers~=nil and type(OF.modifiers.force_moved)=="function"then OF.modifiers.force_moved()end
end
function groups.affects(i)if not groups.free_here()then return false end
return i==nil or i==0 or groups.of(i)==groups.FREE
end
function groups.forge_here()if groups.free_here()then return true end
local g=groups.mine()if g==groups.FREE then return false end
local modes=OF.gamemodes
local mode=modes~=nil and modes.current~=nil and modes.current()or nil
local c=type(mode)=="table"and mode.contract or nil
return type(c)=="table"and c.forge=="map"end
local function O(_,mode)return groups.forge_here()or(mode~=nil and mode.forgeThings==true)end
local function ap(modes)
local M=OF.modifiers
if M~=nil and type(M.round_text)=="function"and(M.round_text()or"")~=""then return true end
return modes.round_mods~=nil and(modes.round_mods()or"")~=""end
groups.LENDS={["of_modifiers.lua"]=ap,["of_floorwater.lua"]=ap,["of_rules.lua"]=function()
local rules=OF.rules
return rules~=nil and rules.round_dress~=nil and(rules.round_dress()or"")~=""end,["of_cheats.lua"]=function(_,mode)
local cn=OF.cheats
if type(mode.cheatsGiven)=="table"and next(mode.cheatsGiven)~=nil then return true end
return cn~=nil and type(cn.ALL_ROUNDS)=="table"and next(cn.ALL_ROUNDS)~=nil
end,["of_forge.lua"]=function(_,mode)return groups.forge_here()or(mode~=nil and mode.forgePreviews==true)end,["of_kartitems.lua"]=function(modes,mode)if mode==nil then return false end
if mode.kartItems==true or mode.paintsModels==true then return true end
return ap(modes)end,["of_moves.lua"]=function(_,mode)return mode.movesGiven~=nil end,["of_gravity.lua"]=function(modes,mode)return mode.forgeThings==true or ap(modes)end,["of_forgebounce.lua"]=O,["of_forgecoins.lua"]=O,["of_forgegizmo.lua"]=O,["of_forgehaz.lua"]=O,["of_forgeix.lua"]=O,["of_forgemaker.lua"]=O,["of_forgemount.lua"]=O,["of_forgephys.lua"]=O,["of_forgeplay.lua"]=O,["of_forgeprops.lua"]=O,["of_forgereact.lua"]=O,["of_forgerides.lua"]=O,["of_forgetravel.lua"]=O,["of_forgewithin.lua"]=O,["of_costumes.lua"]=function(_,mode)return type(mode.dress)=="function"end,["of_music.lua"]=function()return true end,["of_powerups.lua"]=function(_,mode)return mode.roundKills==true or mode.iceRound==true end,["of_hats.lua"]=function(_,mode)return mode.key=="horde"end,["of_chain.lua"]=function(_,mode)return mode.chainRound==true end,["of_looks.lua"]=function()return true end,["of_reserve.lua"]=function(_,mode)return mode.reserveRound==true end,}groups.RUN_LENDS={["of_music.lua"]=function()return true end,["of_reserve.lua"]=function()return true end,["of_cheats.lua"]=function()
local fq=OF.speedrun
return fq~=nil and type(fq.GRANTS)=="table"and next(fq.GRANTS)~=nil
end,}
function groups.lends(file)if groups.mine()==groups.RUN then
local t=groups.RUN_LENDS[file]if t==nil then return false end
local ok,yes=pcall(t)return ok and yes==true
end
if groups.mine()~=groups.MODE then return false end
local modes=OF.gamemodes
local mode=modes~=nil and modes.current~=nil and modes.current()or nil
local test=groups.LENDS[file]if type(mode)~="table"or test==nil then return false end
local ok,yes=pcall(test,modes,mode)return ok and yes==true
end
function groups.in_mode()return groups.mine()==groups.MODE end
function groups.in_run()return groups.mine()==groups.RUN end
function groups.busy()if groups.warping~=nil and groups.warping()then return true end
if groups.has_list(groups.MODE)or groups.has_list(groups.RUN)then return true end
local modes,bJ=OF.gamemodes,OF.speedrun
if modes~=nil and modes.state~=nil and modes.state()~=modes.OFF then return true end
return bJ~=nil and bJ.is_running~=nil and bJ.is_running()==true
end
function groups.is_clone(level)return level~=nil and ad[level]~=nil
end
function groups.vanilla_of(level)if level==nil then return nil end
return ad[level]or level
end
function groups.clone_of(level)if level==nil then return nil end
return ax[level]end
function groups.add_clone(level,vanilla)level,vanilla=tonumber(level),tonumber(vanilla)if level==nil or vanilla==nil or aM[vanilla]==nil then return false end
ad[level]=vanilla
return true
end
local function aj(level)return level~=nil and level~=LEVEL_CASTLE and ad[level]==LEVEL_CASTLE
end
local bF={}
local function di(level)
local d_=bF[level]if d_~=nil then return d_ end
local course=nil
if type(get_level_course_num)=="function"then
local ok,dj=pcall(get_level_course_num,level)if ok and type(dj)=="number"then course=dj end
end
if course==nil then course=aI[level]and 1 or 0 end
bF[level]=course
return course
end
function groups.kind_of(level)if type(level)~="number"then return"none"end
local v=groups.vanilla_of(level)if aM[v]~=nil and(v==LEVEL_CASTLE_GROUNDS or v==LEVEL_CASTLE
or v==LEVEL_CASTLE_COURTYARD)then
return"hub"end
if v>=ae then return"custom"end
if v==LEVEL_ENDING then return"none"end
local course=di(v)if course>=1 and course<=aT then return"course"end
if course>aT then return"secret"end
return"none"end
function groups.content_act(d0,level)d0=tonumber(d0)or 0
if level==nil then
local f0=gNetworkPlayers[0]level=f0~=nil and f0.currLevelNum or nil
end
if level~=nil and groups.kind_of(level)~="course"then return 0 end
if d0<=0 then return 0 end
return((math.floor(d0)-1)%groups.ACTS_PER_INSTANCE)+1
end
function groups.instance_of_act(d1)d1=tonumber(d1)or 0
if d1<=0 then return 0 end
return(math.floor(d1)-1)//groups.ACTS_PER_INSTANCE
end
function groups.instance_for(g,i)if g==nil or g==groups.FREE then return 0 end
if not groups.APART[g]then return groups.MODE_INSTANCE end
i=i or 0
local own=groups.inst_of(i,g)if g==groups.PRACTICE then return own end
if i==0 and groups.role(0)~=groups.PLAY then
local co=OF.spectate
local target=co~=nil and co.target or nil
local d9=target~=nil and type(network_local_index_from_global)=="function"and network_local_index_from_global(target)or nil
if d9~=nil and d9>=0 and gNetworkPlayers[d9]~=nil and gNetworkPlayers[d9].connected
and groups.of(d9)==g then
local dl=groups.inst_of(d9,g)if dl~=nil then return dl end
end
end
return own
end
function groups.sub_instance(i)if groups.of(i or 0)~=groups.MODE then return nil end
local list=P(groups.MODE)
local f1=aU(i or 0)if list==nil or f1==nil then return nil end
local dL=0
for _,index in ipairs(list.order)do
if list.members[index]==groups.PLAY then dL=dL+1 end
if index==f1 then
if list.members[index]~=groups.PLAY then return nil end
return groups.SUB_INSTANCES[dL]end
end
return nil
end
function groups.instance_act(g,i)if g==nil or g==groups.FREE then return 0 end
local k=groups.instance_for(g,i)if k==nil then return nil end
return groups.act_of(k,1)end
function groups.world_for(level,c8,g,i)level=tonumber(level)if level==nil then return nil,"no level"end
local v=groups.vanilla_of(level)
local kind=groups.kind_of(v)if kind=="none"then return nil,"not a place"end
local a=tonumber(c8)or 1
if a<1 or a>6 then a=1 end
a=math.floor(a)if g==nil or g==groups.FREE then
if kind=="course"then return v,a end
return v,0
end
local k=groups.instance_for(g,i)if k==nil then return nil,"no world left for this player"end
if kind=="hub"then
local cj=type(groups.hubFor)=="function"and groups.hubFor(v,g)or nil
cj=cj or ax[v]if cj==nil then return nil,"the castle copy is not loaded"end
return cj,groups.act_of(k,1)end
if kind=="course"then
local fk=groups.act_of(k,a)
local d2=groups.alias_of(v,a)if d2==nil then
groups.fault("no alias",string.format("level %.0f act %.0f",v,a))return v,fk
end
return d2,fk
end
return v,groups.act_of(k,1)end
local function here()
local fs=gNetworkPlayers[0]return fs.currLevelNum,fs.currActNum,fs.currAreaIndex
end
groups.rewriters=groups.rewriters or{}groups.listeners=groups.listeners or{warp={}}
function groups.add_rewriter(name,fn,f2)if type(fn)~="function"then return false end
groups.rewriters[#groups.rewriters+1]={name=tostring(name),fn=fn,set=f2 or{[groups.FREE]=true}}return true
end
function groups.on(d3,fn)if type(fn)~="function"then return false end
local list=groups.listeners[d3]if list==nil then
list={}groups.listeners[d3]=list
end
list[#list+1]=fn
return true
end
local function aZ(d4,ft)for _,fn in ipairs(groups.listeners[d4]or{})do
local ok,f3=pcall(fn,ft)if not ok then groups.fault("listener threw on "..d4,f3)end
end
end
local function rewrite(g,dm,ca,cp,cq,dM,arg)
local cN=groups.vanilla_of(dm)for _,r in ipairs(groups.rewriters)do
if r.set[g]then
local ok,out=pcall(r.fn,cN,ca,cp,cq,dM,arg,g)if not ok then
groups.fault("rewriter "..r.name.." threw",out)elseif type(out)=="table"and type(out.destLevel)=="number"and type(out.destArea)=="number"and type(out.destWarpNode)=="number"then
return out.destLevel,out.destArea,out.destWarpNode,r.name
end
end
end
return ca,cp,cq,nil
end
local G=nil
local a_=-100000
local a5=nil
frame=0
local ai=-1
local aQ=nil
local aC=300
local ak=nil
groups.ARRIVE_DEDUPE=150
groups.dupes=0
groups.REPEAT_WHY={respawn=true,death=true,mode=true,["own copy"]=true,["sub-instance"]=true,hold=true,["practice star"]=true}
function groups.repeat_ok(why)if groups.REPEAT_WHY[why or""]then return true end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m~=nil and((m.health or 0x880)<0x100)then return true end
local gm=OF.gamemodes
if gm~=nil and type(gm.fake_death_owed)=="function"and gm.fake_death_owed()~=nil then return true end
if OF.replay~=nil and type(OF.replay.dying)=="function"and m~=nil then
local ok,d=pcall(OF.replay.dying,m)if ok and d then return true end
end
return false
end
local function ay()if G~=nil and frame-G.frame<aC then return true end
return ai==frame
end
function groups.warping()return ay()end
function groups.forget_warp()G=nil
end
local function aR(level)
local row=aM[groups.vanilla_of(level)]if row~=nil then return row.node end
return bD
end
groups.BRIDGE={[LEVEL_CASTLE]={[1]={bridge=0x1E,nodes={[0x00]=true,[0x01]=true,[0x02]=true}},[3]={bridge=0x00,nodes={[0x02]=true}},},[LEVEL_CASTLE_GROUNDS]={[1]={bridge=0x04,nodes={[0x00]=true,[0x01]=true,[0x02]=true}},},[LEVEL_CASTLE_COURTYARD]={[1]={bridge=0x0A,nodes={[0x01]=true}},},}
local function dp(level,area,fu)
local rows=groups.BRIDGE[groups.vanilla_of(level)]
local row=rows~=nil and rows[area]or nil
if row~=nil and row.nodes[fu]then return row.bridge end
return nil
end
local X=nil
local bf=false
function groups.hack_entry(vanilla)
local rh=OF.romhack
if rh==nil or type(rh.active)~="function"or not rh.active()or type(rh.entry_of)~="function"then
return nil
end
local ok,entry=pcall(rh.entry_of,vanilla)if ok and type(entry)=="table"and type(entry.node)=="number"then return entry end
return nil
end
groups.creditsHold=nil
groups.CREDITS_FIRST_LEVEL=LEVEL_CASTLE_GROUNDS or 16
groups.CREDITS_HOLD_MAX=300
function groups.in_credits_now()
local e3=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if e3==nil then return false end
if e3.currActNum==groups.CREDITS_ACT then return true end
if LEVEL_ENDING~=nil and e3.currLevelNum==LEVEL_ENDING then return true end
return OF.util.asks(OF.warp,"land_credits")and OF.warp.land_credits()==true
and OF.util.asks(OF.warp,"land_level_next")and OF.warp.land_level_next()==e3.currLevelNum
end
groups.creditsPassing=false
function groups.hold_for_credits(go)if groups.creditsPassing or not groups.in_credits_now()then return false end
local ep=groups.creditsHold
if ep~=nil then
ep.go=go
return true
end
local fv=gNetworkPlayers[0]groups.creditsHold={go=go,frame=frame,fired=false,skipWas=nil,skipSaved=false,level=fv.currLevelNum,area=fv.currAreaIndex,act=fv.currActNum}return true
end
local function ag(c9)if c9.skipSaved and gLevelValues~=nil then gLevelValues.skipCreditsAt=c9.skipWas end
c9.skipWas,c9.skipSaved=nil,false
end
local function cr(dN)
local e4=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if e4==nil then return false end
return e4.currLevelNum~=dN.level or e4.currAreaIndex~=dN.area
or(dN.act==groups.CREDITS_ACT and e4.currActNum~=groups.CREDITS_ACT)end
function groups.credits_hold_step()
local av=groups.creditsHold
if av==nil then return false end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if cr(av)then
if m==nil or m.area==nil or ay()then
if frame-av.frame>groups.CREDITS_HOLD_MAX then
ag(av)groups.creditsHold=nil
pcall(av.go)end
return false
end
ag(av)groups.creditsHold=nil
if OF.util.asks(OF.warp,"forget_refusal")then OF.warp.forget_refusal()end
pcall(av.go)return true
end
if frame-av.frame>groups.CREDITS_HOLD_MAX then
ag(av)groups.creditsHold=nil
groups.creditsPassing=true
pcall(av.go)groups.creditsPassing=false
return false
end
if av.fired or m==nil or gLevelValues==nil or WARP_OP_CREDITS_START==nil then return false end
av.skipWas,av.skipSaved=gLevelValues.skipCreditsAt,true
gLevelValues.skipCreditsAt=groups.CREDITS_FIRST_LEVEL
if groups.trigger_warp(m,WARP_OP_CREDITS_START)==0 then
ag(av)else
av.fired,av.firedAt=true,frame
if OF.util.asks(OF.warp,"land_warp_seen")then
OF.warp.land_warp_seen(gLevelValues.entryLevel,nil,1)end
end
return false
end
local function bg(level,area,cs,bh,why,arg)if type(warp_to_warpnode)~="function"then return false end
if groups.hold_for_credits(function()return bg(level,area,cs,bh,why,arg)end)then
return true
end
local dq=bh
local bT=dp(level,area,bh)if bT~=nil then bh=bT end
local ok,bt=pcall(warp_to_warpnode,level,area,cs,bh)
local cV="node"if not(ok and bt)then
local row=aM[level]if row~=nil and ad[level]~=nil then
ok,bt=pcall(warp_to_warpnode,level,1,cs,row.node)cV="safe node"if ok and bt then area,bh=1,row.node end
local entry=groups.hack_entry(ad[level])if not(ok and bt)and entry~=nil then
ok,bt=pcall(warp_to_warpnode,level,entry.area,cs,entry.node)cV="hack entry"if ok and bt then area,bh=entry.area,entry.node end
end
elseif type(warp_to_level)=="function"then
ok,bt=pcall(warp_to_level,level,area,cs)cV="entry"end
end
if not(ok and bt)then
groups.fault("no way into "..tostring(level),string.format("area %s node %s act %s (%s)",tostring(area),tostring(bh),tostring(cs),tostring(why)))return false
end
if cV~="node"then
groups.fault("entered "..tostring(level).." by its "..cV,string.format("node %s missing (%s)",tostring(bh),tostring(why)))end
G={frame=frame,level=level,area=area,act=cs,node=dq,why=why}if bT~=nil and cV=="node"then G.bridge,G.arg=bT,arg end
groups.lastIssue=G
return true
end
function groups.warp(level,area,bi,bK,why)level=tonumber(level)if level==nil then return false,"no level"end
area=tonumber(area)or 1
if OF.util.asks(OF.transition,"begin")then OF.transition.begin("warp",nil,nil,why)end
if type(groups.beforeWarp)=="function"then
local e5,fw=pcall(groups.beforeWarp,level,area,bi,bK,why)if e5 and fw==true then return true,"deferred"end
end
local target,ct=groups.world_for(level,bi,groups.mine(),0)if target==nil and groups.kind_of(groups.vanilla_of(level))=="hub"and ax[groups.vanilla_of(level)]==nil then
target,ct=groups.vanilla_of(level),0
end
if target==nil then return false,ct end
bK=tonumber(bK)or aR(target)if G~=nil and frame-G.frame<aC and G.level==target
and G.act==ct and G.area==area then
groups.dupes=groups.dupes+1
return true,"under way"end
local dr,ea=here()if why~="return"and not groups.repeat_ok(why)and ak~=nil
and frame-ak.frame<groups.ARRIVE_DEDUPE
and ak.level==target and ak.act==ct and ak.area==area
and dr==target and ea==ct then
groups.dupes=groups.dupes+1
return true,"already there"end
if ay()then
aQ={level=level,area=area,contentAct=bi,node=bK,why=why,frame=frame}return true,"deferred"end
if not bg(target,area,ct,bK,why)then return false,"no such warp node"end
aZ("warp",{group=groups.mine(),how="mod",why=why,destLevel=level,destArea=area,destNode=bK,toLevel=target,toArea=area,toNode=bK,toAct=ct})return true
end
function groups.engine_warp(level,area,f4)if type(warp_to_level)~="function"then return false end
if OF.util.asks(OF.warp,"land_warp_seen")then OF.warp.land_warp_seen(level,nil,area)end
local went=groups.engine_warp_door(level,area,f4)if not went and OF.util.asks(OF.warp,"forget_refusal")then OF.warp.forget_refusal()end
return went
end
function groups.engine_warp_door(level,area,eq)if groups.hold_for_credits(function()return groups.engine_warp(level,area,eq)end)then return true end
if(level==LEVEL_CASTLE or level==LEVEL_CASTLE_COURTYARD)and type(warp_to_warpnode)=="function"and type(level_is_vanilla_level)=="function"and level_is_vanilla_level(level)==false then
local fx=(level==LEVEL_CASTLE and area==3)and 0x00 or 0x01
return warp_to_warpnode(level,area,eq,fx)==true
end
return warp_to_level(level,area,eq)==true
end
function groups.engine_node_warp(level,area,fl,er)if type(warp_to_warpnode)~="function"then return false end
if groups.hold_for_credits(function()return groups.engine_node_warp(level,area,fl,er)end)then
return true
end
return warp_to_warpnode(level,area,fl,er)==true
end
function groups.trigger_warp(m,op)if type(level_trigger_warp)~="function"or m==nil or op==nil then return 0 end
return level_trigger_warp(m,op)end
function groups.exit_to_castle(level,area,fy,arg)if type(initiate_warp)~="function"then return false end
initiate_warp(level,area,fy,arg)return true
end
groups.entryActChooser=groups.entryActChooser or nil
function groups.mode_content_act(level)if groups.mine()~=groups.MODE then return nil end
local modes=OF.gamemodes
local mode=modes~=nil and type(modes.current)=="function"and modes.current()or nil
local es=type(mode)=="table"and mode.contentActs or nil
local d5=type(es)=="table"and tonumber(es[groups.vanilla_of(level)])or nil
if d5~=nil and d5>=1 and d5<=groups.ACTS_PER_INSTANCE then return math.floor(d5)end
return nil
end
function groups.entry_act(level,g)if g==groups.MODE then
local named=groups.mode_content_act(level)if named~=nil then return named end
end
local cW=groups.entryActChooser
if type(cW)=="function"then
local ok,cX=pcall(cW,level,g)cX=ok and tonumber(cX)or nil
if cX~=nil and cX>=1 and cX<=6 then return math.floor(cX)end
end
return 1
end
local function e6(bu,bL,bj,arg)if bf then return nil,nil end
local g=groups.mine()
local N,az,ao=here()
local J={group=g,fromLevel=N,fromArea=ao,fromAct=az,destLevel=bu,destArea=bL,destNode=bj,arg=arg,toLevel=bu,toArea=bL,toNode=bj,toAct=nil,how="vanilla"}if bj>=(WARP_NODE_CREDITS_MIN or 0xF8)then
J.how="credits"return nil,J
end
local dt,da,dn,by=rewrite(g,N,bu,bL,bj,ao,arg)J.rewriter=by
J.toLevel,J.toArea,J.toNode=dt,da,dn
local rewritten=by~=nil
local out=nil
if rewritten then
out={destLevel=dt,destArea=da,destWarpNode=dn}J.how="rewritten"end
if g==groups.FREE then
if groups.kind_of(N)=="course"and az>groups.ACTS_PER_INSTANCE
and groups.vanilla_of(dt)==N and not rewritten then
local real=groups.content_act(az,N)if bg(N,da,real,dn,"free out of an alias",arg)then
J.how,J.toAct="free-out",real
return nil,J
end
end
local fz=groups.vanilla_of(dt)if groups.kind_of(fz)=="course"and fz~=groups.vanilla_of(N)and groups.kind_of(N)=="hub"and not groups.is_clone(N)and type(groups.freeEntryHold)=="function"then
local et,cu=pcall(groups.freeEntryHold,fz,da,dn,N,ao)if et and type(cu)=="table"then
J.how="held for the star select"J.toLevel,J.toArea,J.toNode=cu.destLevel,cu.destArea,cu.destWarpNode
return cu,J
end
end
if not groups.is_clone(N)and not groups.is_clone(dt)then
return out,J
end
local v=groups.vanilla_of(dt)J.toLevel=v
if groups.kind_of(v)=="hub"then
J.toAct=0
if bg(v,da,0,dn,"free out of a clone",arg)then
J.how="free-out"return nil,J
end
end
J.how="free-out-vanilla"return{destLevel=v,destArea=da,destWarpNode=dn},J
end
local v=groups.vanilla_of(dt)
local kind=groups.kind_of(v)if kind=="none"then return out,J end
if kind=="course"and v~=groups.vanilla_of(N)and type(groups.entryHold)=="function"then
local eu,cv=pcall(groups.entryHold,v,g,da,dn,N,ao)if eu and type(cv)=="table"then
J.how="held for the star select"J.toLevel,J.toArea,J.toNode=cv.destLevel,cv.destArea,cv.destWarpNode
return cv,J
end
end
local b2=1
if kind=="course"then
if v==groups.vanilla_of(N)and groups.content_act(az,N)>0 then
b2=groups.content_act(az,N)else
b2=groups.entry_act(v,g)end
end
local target,cY=groups.world_for(v,b2,g,0)if target==nil then
groups.fault("no world for a warp",tostring(cY))if kind=="hub"and ax[v]==nil then
J.how="vanilla, no copy"return out,J
end
J.how="held"J.toLevel,J.toArea,J.toNode=N,ao,dn
return{destLevel=N,destArea=ao,destWarpNode=dn},J
end
J.toLevel,J.toAct=target,cY
local d6=arg==(WARP_ARG_EXIT_COURSE or-1)if groups.is_alias(target)and v==N and cY==az and not d6 then
J.how=rewritten and"rewritten"or"same world"return out,J
end
if target==N and cY==az and not d6 then
if dt==target then
J.how=rewritten and"rewritten"or"same world"return out,J
end
J.how="same world, clone number"return{destLevel=target,destArea=da,destWarpNode=dn},J
end
if bg(target,da,cY,dn,"warp",arg)then
J.how="dynos"J.toArea,J.toNode=G.area,G.node
return nil,J
end
groups.fault("warp held",string.format("l%.0f a%.0f n%.0f act %.0f",target,da,dn,cY))J.how="held"J.toLevel,J.toArea,J.toNode,J.toAct=N,ao,dn,az
return{destLevel=N,destArea=ao,destWarpNode=dn},J
end
groups.lastWarp=nil
groups.warpCount=0
hook_event(HOOK_BEFORE_WARP,function(du,dO,cw,arg)a_=frame
if bf then return nil end
local ok,out,dP=pcall(e6,du,dO,cw,arg)if not ok then
groups.fault("warp routing threw",out)return nil
end
groups.warpCount=groups.warpCount+1
groups.lastWarp=dP
if dP~=nil then aZ("warp",dP)end
return out
end)hook_event(HOOK_ON_WARP,function(_,level,area)groups.loads=(groups.loads or 0)+1
local cZ=G==nil and frame-a_>groups.FOREIGN_FRAMES
if cZ and groups.mine()~=groups.FREE then
a5=frame
end
if cZ and OF.util.asks(OF.warp,"land_built_blind")and OF.warp.land_built_blind(level,area)then
groups.blindAt={level=level,area=area,frame=frame}end
if G~=nil then
ak={level=G.level,area=G.area,act=G.act,frame=frame}end
if G~=nil and G.bridge~=nil then
X={level=G.level,area=G.area,node=G.node,frame=frame,arg=G.arg}end
G=nil
ai=frame
end)
local function cO()if X==nil then return end
local f5=gNetworkPlayers[0]if f5.currLevelNum~=X.level or f5.currAreaIndex~=X.area then
if frame-X.frame>90 then
groups.fault("bridged arrival never settled",string.format("l%.0f a%.0f n%.0f",X.level,X.area,X.node))X=nil
end
return
end
local b=X
X=nil
if type(initiate_warp)~="function"then return end
bf=true
local ok,f6=pcall(initiate_warp,b.level,b.area,b.node,b.arg or 0)bf=false
if not ok then groups.fault("bridge warp threw",f6)end
end
local bw={}hook_event(HOOK_ON_LEVEL_INIT,function()ai=frame
bw={}groups.rooms_reset()groups.castle_cam_reset()end)
local function cP()
local fB=gNetworkPlayers[0]if fB==nil or not aj(fB.currLevelNum)then return end
if type(get_instant_warp)~="function"then return end
local need=70
local lv=gLevelValues
if lv~=nil and type(lv.infiniteStairsRequirement)=="number"then need=lv.infiniteStairsRequirement end
local count=0
if type(save_file_get_total_star_count)=="function"then
local file=type(get_current_save_file_num)=="function"and get_current_save_file_num()or 1
count=save_file_get_total_star_count(file-1,(COURSE_MIN or 1)-1,(COURSE_MAX or 25)-1)end
local off=count>=need
local area=fB.currAreaIndex
local kept=bw[area]if kept==nil then
kept={}bw[area]=kept
end
for index=0,3 do
local w=get_instant_warp(index)if w~=nil then
if kept[index]==nil and w.id~=0 then kept[index]=w.id end
if off then
if w.id~=0 then w.id=0 end
elseif w.id==0 and kept[index]~=nil then
w.id=kept[index]end
end
end
end
do
local b3={"bhvBooInCastle","bhvBooWithCage","bhvBookSwitch","bhvBookendSpawn","bhvBreakableBox","bhvCameraLakitu","bhvClockHourHand","bhvCoffin","bhvCoffinSpawner","bhvCoinInsideBoo","bhvDorrie","bhvFlame","bhvFlamethrowerFlame","bhvFlyGuy","bhvFlyingBookend","bhvGhostHuntBigBoo","bhvGhostHuntBoo","bhvHauntedBookshelfManager","bhvHauntedChair","bhvHmcElevatorPlatform","bhvMadPiano","bhvMrI","bhvMrIBody","bhvMrIParticle","bhvPlatformOnTrack","bhvRedCoin","bhvScuttlebug","bhvSnufit","bhvSnufitBalls","bhvStar","bhvSwoop","bhvToadMessage","bhvTrackBall","bhvYellowCoin","bhvTemporaryYellowCoin","bhvCoinFormationSpawn","bhvDecorativePendulum",}
local a6=nil
local al={}
local here=false
groups.roomsOff=false
groups.roomsFiled=0
local function bM()if a6~=nil then return a6 end
a6={}for _,name in ipairs(b3)do
local id=rawget(_G,"id_"..name)if id~=nil then a6[id]=true end
end
return a6
end
local ev={}
local function c_(o)
local id=o.behavior~=nil and get_id_from_behavior(o.behavior)or nil
if id==nil then return false end
local bk=ev[id]if bk~=nil then return bk end
bk=bM()[id]==true
if not bk and type(obj_has_behavior_id)=="function"then
for f7 in pairs(bM())do
if obj_has_behavior_id(o,f7)~=0 then bk=true break end
end
end
ev[id]=bk
return bk
end
function groups.file_room(o)if o==nil or o.oRoom~=-1 or type(find_floor)~="function"then return false end
local height,floor=find_floor(o.oPosX,o.oPosY,o.oPosZ)if floor==nil then return false end
local room=floor.room
if room==0 then
local _,under=find_floor(o.oPosX,(height or o.oPosY)-100,o.oPosZ)if under==nil then return false end
room=under.room
end
o.oRoom=room
groups.roomsFiled=groups.roomsFiled+1
return true
end
function groups.rooms_load(o)if not here or o==nil or groups.roomsOff then return end
if c_(o)then al[#al+1]=o end
end
local bU=0
local function sweep()for id in pairs(bM())do
local o=obj_get_first_with_behavior_id(id)while o~=nil do
if o.oRoom==-1 then al[#al+1]=o end
o=obj_get_next_with_same_behavior_id(o)end
end
end
function groups.rooms_step()
local f8=gNetworkPlayers[0]here=f8~=nil and aj(f8.currLevelNum)if bU>0 then
bU=bU-1
if here and not groups.roomsOff then sweep()end
end
if#al==0 then return end
if not here or groups.roomsOff then
al={}return
end
local keep={}for i=1,#al do
local o=al[i]if o.activeFlags~=0 and c_(o)then
if(o.oTimer or 0)<1 then
keep[#keep+1]=o
else
groups.file_room(o)end
end
end
al=keep
end
function groups.rooms_reset()al={}bU=2
local f9=gNetworkPlayers[0]here=f9~=nil and aj(f9.currLevelNum)end
end
hook_event(HOOK_ON_OBJECT_LOAD,function(o)groups.rooms_load(o)end)do
local ab,aL,a0,bG,cx=1,2,3,4,5
local cy={{1,ab,-1100,657,-1346,300,150,300,0},{1,aL,-1099,657,-803,300,150,300,0},{1,ab,-2304,-264,-4072,140,150,140,0},{1,ab,-2304,145,-1344,140,150,140,0},{1,aL,-2304,145,-802,140,150,140,0},{1,ab,2816,1200,-256,100,100,100,0},{1,ab,256,-161,-4226,140,150,140,0},{1,ab,256,145,-1344,140,150,140,0},{1,aL,256,145,-802,140,150,140,0},{1,ab,-1023,44,-4870,140,150,140,0},{1,ab,-459,145,-1020,140,150,140,0x6000},{1,aL,-85,145,-627,140,150,140,0},{1,ab,-1589,145,-1020,140,150,140,-0x6000},{1,aL,-1963,145,-627,140,150,140,0},{1,a0,-2838,657,-1659,200,150,150,0x2000},{1,bG,-2319,512,-1266,300,150,300,0x2000},{1,ab,844,759,-1657,40,150,40,-0x2000},{1,aL,442,759,-1292,140,150,140,-0x2000},{2,cx,-1000,657,1740,200,300,200,0},{2,cx,-996,1348,1814,200,300,200,0},{2,ab,-946,657,2721,50,150,50,0},{2,ab,-996,1348,907,50,150,50,0},{2,ab,-997,1348,1450,140,150,140,0},{1,ab,-4942,452,-461,140,150,140,0x4000},{1,ab,-3393,350,-793,140,150,140,0x4000},{1,aL,-2851,350,-792,140,150,140,0x4000},{1,aL,803,350,-228,140,150,140,-0x4000},{1,ab,1345,350,-229,140,150,140,0x4000},{1,ab,-946,-929,622,300,150,300,0},}
local aq={-577,143,1443}
local bV,bl,bH=CAMERA_MODE_CLOSE or 4,CAMERA_MODE_FIXED or 13,CAMERA_MODE_SPIRAL_STAIRS or 17
groups.camOff=false
groups.camLifted=0
groups.camLast=nil
function groups.castle_cam_inside(t,x,y,z)
local rx,ry,rz=t[3]-x,t[4]-y,t[5]-z
local a=(t[9]or 0)*math.pi/0x8000
local s,c=math.sin(a),math.cos(a)
local px,pz=rz*s+rx*c,rz*c-rx*s
return-t[6]<px and px<t[6]and-t[7]<ry and ry<t[7]and-t[8]<pz and pz<t[8]end
local function put(c,mode)c.mode=mode
if gLakituState~=nil then gLakituState.mode=mode end
end
local function fC(c,bn)if bn==ab or bn==a0 then
if c.mode~=bV then put(c,bV)end
if bn==a0 then c.doorStatus=DOOR_ENTER_LOBBY or 2 end
elseif bn==aL or bn==bG then
if c.mode~=bl and type(set_camera_mode_fixed)=="function"then
set_camera_mode_fixed(c,aq[1],aq[2],aq[3])put(c,bl)end
elseif bn==cx then
if c.mode~=bH then set_camera_mode(c,bH,20)end
end
groups.camLast=bn
end
local function fD()if type(camera_get_romhack_override)~="function"then return end
local now=camera_get_romhack_override()if now==(RCO_ALL or 0)or now==(RCO_ALL_EXCEPT_BOWSER or 1)then
camera_set_romhack_override(RCO_DISABLE or 5)groups.camLifted=groups.camLifted+1
end
end
function groups.castle_cam_reset()groups.camLast=nil
end
function groups.castle_cam_step()if groups.camOff then return end
local ew,m=gNetworkPlayers[0],gMarioStates[0]if ew==nil or m==nil then return end
if groups.is_clone(ew.currLevelNum)and groups.kind_of(ew.currLevelNum)=="hub"then fD()end
if not aj(ew.currLevelNum)then return end
local c=m.area~=nil and m.area.camera or nil
if c==nil or(c.cutscene or 0)~=0 then return end
if type(camera_is_frozen)=="function"and camera_is_frozen()then return end
if c.mode==(CAMERA_MODE_ROM_HACK or 0x13)or c.mode==(CAMERA_MODE_NEWCAM or 0x12)then return end
if c.mode==(CAMERA_MODE_BEHIND_MARIO or 3)or c.mode==(CAMERA_MODE_WATER_SURFACE or 8)or c.mode==(CAMERA_MODE_INSIDE_CANNON or 10)or(m.action&(ACT_FLAG_METAL_WATER or 0x4000))~=0 then
return
end
local area=ew.currAreaIndex
if area==1 and c.mode==bl and type(set_camera_mode_fixed)=="function"then
set_camera_mode_fixed(c,aq[1],aq[2],aq[3])end
local x,y,z=m.pos.x,m.pos.y,m.pos.z
for i=1,#cy do
local t=cy[i]if t[1]==area and groups.castle_cam_inside(t,x,y,z)then fC(c,t[2])end
end
end
end
local aD=false
local aJ=false
local function bs()if gBehaviorValues~=nil and gBehaviorValues.dialogs~=nil then
return gBehaviorValues.dialogs.CastleEnterDialog
end
return DIALOG_021 or 21
end
local function a1()
local intro=gServerSettings~=nil and gServerSettings.skipIntro==0
local dv=true
if type(save_file_get_flags)=="function"then
local ok,flags=pcall(save_file_get_flags)if ok and type(flags)=="number"then dv=flags%2==1 end
end
aD=intro and not dv
end
function groups.never_entered()return aD
end
local bo=false
hook_event(HOOK_ON_SET_MARIO_ACTION,function(m)if m.playerIndex~=0 then return end
if m.action==ACT_READING_AUTOMATIC_DIALOG and m.actionArg==bs()then
aJ=true
return
end
if aJ and m.prevAction==ACT_READING_AUTOMATIC_DIALOG then
aJ=false
aD=false
return
end
if not aD then return end
if m.prevAction~=ACT_WARP_DOOR_SPAWN or m.action~=ACT_IDLE then return end
if not aj(gNetworkPlayers[0].currLevelNum)then return end
bo=true
end)hook_event(HOOK_MARIO_UPDATE,function(m)if not bo then return end
bo=false
if m.action~=ACT_IDLE or not aj(gNetworkPlayers[0].currLevelNum)then return end
set_mario_action(m,ACT_READING_AUTOMATIC_DIALOG,bs())end,OF.LOCAL_MARIO)
local aa=0
function groups.audit()
local mode,run=P(groups.MODE),P(groups.RUN)if mode~=nil and run~=nil then
for ga in pairs(mode.members)do
if run.members[ga]~=nil then groups.fault("on two lists","global index "..ga)end
end
end
local ex=P(groups.PRACTICE)if ex~=nil then
for fE in pairs(ex.members)do
if(mode~=nil and mode.members[fE]~=nil)or(run~=nil and run.members[fE]~=nil)then
groups.fault("on two lists","practice, global index "..fE)end
end
end
local eb=gNetworkPlayers[0]if eb==nil or not eb.currLevelSyncValid or not eb.currAreaSyncValid or ay()then
aa=0
return
end
local g=groups.mine()
local level,a7=eb.currLevelNum,eb.currActNum
if g==groups.FREE then
if groups.lastReturn~=nil and frame-groups.lastReturn.frame<300 then return end
local copy=groups.is_clone(level)
local dQ=groups.kind_of(level)=="course"and a7>groups.ACTS_PER_INSTANCE
if not copy and not dQ then
aa=0
return
end
aa=aa+1
if aa<10 then return end
aa=0
groups.fault(copy and"FREE in a castle copy"or"FREE on an instance act","level "..level.." act "..a7)groups.warp(groups.vanilla_of(level),eb.currAreaIndex or 1,groups.content_act(a7,level),nil,"return")return
end
if a7==groups.CREDITS_ACT or a7>255 then groups.fault("instance on act "..a7)end
local target,want=groups.world_for(level,groups.content_act(a7,level),g,0)if target~=nil and groups.is_alias(target)then target=groups.vanilla_of(target)end
if target~=nil and target==level and want~=a7 and g==groups.MODE
and groups.own_act(groups.content_act(a7,level),0)==a7 then
want=a7
end
if target~=nil and(target~=level or want~=a7)then
aa=aa+1
if aa>=10 then
groups.fault(groups.NAMES[g].." player not on their instance",string.format("l%.0f act %.0f, wants l%.0f act %.0f",level,a7,target,want))end
else
aa=0
end
end
groups.PACKET_LEAVE="grpleave"groups.LEAVE_WHY={sitout=true,afk=true,disconnect=true,ended=true,kick=true,leave=true,busy=true,pinned=true}groups.PACKET_BUSY="grpbusy"
local am={}
local bW={}
local function cb()
local on=next(am)~=nil
if type(network_is_server)=="function"and network_is_server()then return end
if OF.util~=nil and type(OF.util.send_to_host)=="function"then
OF.util.send_to_host({ofp=groups.PACKET_BUSY,on=on and 1 or 0})end
end
function groups.set_busy(reason)am[tostring(reason or"busy")]=true
OF.util.pass_memo_bump()cb()return true
end
function groups.clear_busy(reason)if reason==nil then am={}else am[tostring(reason)]=nil end
OF.util.pass_memo_bump()cb()return true
end
function groups.is_busy(i)i=i or 0
if groups.of(i)==groups.PRACTICE then return true end
if i==0 and next(am)~=nil then return true end
local fF=gNetworkPlayers[i]if i~=0 and fF~=nil and fF.connected and bW[fF.globalIndex]then return true end
local ey=OF.cabinet
return ey~=nil and type(ey.sits_out)=="function"and ey.sits_out(i)==true
end
function groups.note_busy(gB,on)
local gb=gNetworkPlayers[gB or-1]if gb==nil then return false end
bW[gb.globalIndex]=on==true or nil
OF.util.pass_memo_bump()return true
end
groups.END_GRACE=6
groups.SETTLE_FRAMES=75
local function host()return type(network_is_server)=="function"and network_is_server()==true
end
local function asks(t,name)return t~=nil and type(t[name])=="function"end
local function cg(g)
local fG=OF.speedrun
if fG==nil then return nil end
if g==groups.RUN then return fG.KIND_RUN end
return fG.KIND_MODE
end
local function R(i,g)if g==groups.PRACTICE then return false end
local gc=OF.speedrun
if not asks(gc,"is_excluded")then return false end
return gc.is_excluded(i,cg(g))==true
end
local function aN()
local modes=OF.gamemodes
return modes~=nil and asks(modes,"state")and modes.state()~=modes.OFF
end
local function a8()
local gd=OF.speedrun
return asks(gd,"is_running")and gd.is_running()==true
end
local function bX(i)if OF.util~=nil and asks(OF.util,"player_id")then
local ok,id=pcall(OF.util.player_id,i)if ok and id~=nil then return tostring(id)end
end
local fH=gNetworkPlayers[i]return fH~=nil and(tostring(fH.name).."#"..tostring(fH.globalIndex))or nil
end
local function bN(fI)if fI==nil or type(network_local_index_from_global)~="function"then return nil end
local ez=network_local_index_from_global(fI)if ez==nil or ez<0 or ez>=(MAX_PLAYERS or 16)then return nil end
local fJ=gNetworkPlayers[ez]if fJ==nil or not fJ.connected or fJ.globalIndex~=fI then return nil end
return ez
end
local ah={[1]=0,[2]=0,[4]=0}
local bx={[1]=nil,[2]=nil}
local a2={[1]={},[2]={},[4]={}}
local a9={[1]=0,[2]=0}
local function bp(g)
local list=P(g)
local out={}if list==nil then return out end
for _,fK in ipairs(list.order)do
out[#out+1]={gi=fK,role=list.members[fK],inst=list.inst[fK]}end
return out
end
local function write(g,serial,c0)
local value=""if#c0>0 then
local ge=groups.act_of(g==groups.MODE and groups.MODE_INSTANCE or groups.RUN_INSTANCES[1],1)value=groups.encode(serial,ge,c0,groups.pinnedLevel)end
if OF.util==nil or not asks(OF.util,"publish")then return end
if g==groups.MODE then
OF.util.publish("ofGM",value)elseif g==groups.PRACTICE then
OF.util.publish("ofGP",value)else
OF.util.publish("ofGR",value)end
groups.writes=(groups.writes or 0)+1
end
local function aK(ec)
local used={}for _,e in ipairs(ec)do if e.inst~=nil then used[e.inst]=true end end
for _,g in ipairs({groups.RUN,groups.PRACTICE})do
local list=P(g)if list~=nil then
for _,k in pairs(list.inst)do used[k]=true end
end
end
for _,k in ipairs(groups.RUN_INSTANCES)do
if not used[k]then return k end
end
return nil
end
function groups.held_for(i)
local fL=gNetworkPlayers[i or 0]if fL==nil or not fL.connected then return nil end
for g=1,2 do
if bx[g]~=nil and bx[g][fL.globalIndex]then return g end
end
if groups.of(i)==groups.FREE and not groups.is_busy(i)then
local eA=OF.mapvote
local eB=asks(eA,"running")and eA.running()==true
if(eB or(aN()and not groups.has_list(groups.MODE)))and not R(i,groups.MODE)then
return groups.MODE
end
if a8()and not groups.has_list(groups.RUN)and not R(i,groups.RUN)then
return groups.RUN
end
end
return nil
end
function groups.refuses(i,kind)
local eC=OF.speedrun
if eC==nil or kind==nil then return false end
if(kind==eC.KIND_RUN or kind==eC.KIND_MODE)and groups.is_busy(i)then return true end
local g=groups.of(i)if kind==eC.KIND_RUN then
if g==groups.MODE then return true end
return groups.held_for(i)==groups.MODE
end
if kind==eC.KIND_MODE then return g==groups.RUN or groups.held_for(i)==groups.RUN end
return false
end
function groups.enter(g,players,dR)if not host()or(g~=groups.MODE and g~=groups.RUN)then return{}end
dR=dR or{}
local other=g==groups.MODE and groups.RUN or groups.MODE
local cc=P(other)
local ba,eD,cz={},{},{}for _,p in ipairs(players or{})do
local eE=type(p)=="table"and(p.localIndex or p.li)or p
local e7=type(eE)=="number"and gNetworkPlayers[eE]or nil
if e7~=nil and e7.connected and not eD[e7.globalIndex]then
local e8=e7.globalIndex
eD[e8]=true
local ed=cc~=nil and cc.members[e8]~=nil
local dS=g==groups.RUN and groups.held_for(eE)==groups.MODE
if not ed and not dS and not groups.is_busy(eE)then
local e={gi=e8,role=dR.role or groups.PLAY}if groups.APART[g]then
e.inst=aK(ba)if e.inst==nil then
groups.fault("no instance left","global index "..e8)e=nil
end
end
if e~=nil then
ba[#ba+1]=e
cz[#cz+1]=eE
end
end
end
end
ah[g]=(math.max(ah[g],groups.serial(g))%999999)+1
a2[g]={}a9[g]=0
if g==groups.MODE then bx[groups.MODE]=nil end
OF.util.pass_memo_bump()write(g,ah[g],ba)aZ("listed",{group=g,serial=ah[g],count=#ba})return cz
end
function groups.admit(i,g,role)if not host()or(g~=groups.MODE and g~=groups.RUN)then return false end
local eF=gNetworkPlayers[i or 0]if eF==nil or not eF.connected then return false end
if not groups.has_list(g)then return false end
local other=g==groups.MODE and groups.RUN or groups.MODE
local cd=P(other)if cd~=nil and cd.members[eF.globalIndex]~=nil then return false end
if g==groups.RUN and groups.held_for(i)==groups.MODE then return false end
if groups.is_busy(i)then return false end
role=groups.CODE_OF_ROLE[role or""]~=nil and role or groups.WATCH
local aO=bp(g)for _,e in ipairs(aO)do
if e.gi==eF.globalIndex then
if e.role==role then return true end
e.role=role
write(g,groups.serial(g),aO)return true
end
end
local e={gi=eF.globalIndex,role=role}if groups.APART[g]then
e.inst=aK(aO)if e.inst==nil then return false end
end
aO[#aO+1]=e
write(g,groups.serial(g),aO)aZ("admitted",{group=g,localIndex=i,role=role})return true
end
function groups.leave(i,why,e9)if not host()then return nil end
if e9==nil then
local gf=gNetworkPlayers[i or 0]if gf==nil then return nil end
e9=gf.globalIndex
end
why=groups.LEAVE_WHY[why]and why or"leave"for _,g in ipairs({groups.MODE,groups.RUN,groups.PRACTICE})do
local b4=bp(g)for at,e in ipairs(b4)do
if e.gi==e9 then
table.remove(b4,at)
local id=i~=nil and bX(i)or nil
if id~=nil then a2[g][id]={serial=groups.serial(g),why=why}end
write(g,groups.serial(g),b4)aZ("left",{group=g,localIndex=i,globalIndex=e9,why=why})if why=="pinned"then
local gg=gNetworkPlayers[i or 0]groups.note_pinned(gg~=nil and groups.vanilla_of(gg.currLevelNum)or nil)end
return g
end
end
end
return nil
end
function groups.leave_me(why)
local g=groups.mine()if g==groups.FREE then return false end
why=groups.LEAVE_WHY[why]and why or"leave"T={g=g,serial=groups.serial(g),why=why}
OF.util.pass_memo_bump()if host()then
groups.leave(0,why)elseif OF.util~=nil and asks(OF.util,"send_to_host")then
OF.util.send_to_host({ofp=groups.PACKET_LEAVE,why=why,grp=g,ser=groups.serial(g)})end
return true
end
function groups.end_round(g)if not host()or(g~=groups.MODE and g~=groups.RUN)then return false end
local had=groups.has_list(g)a2[g]={}a9[g]=0
if had then
write(g,groups.serial(g),{})aZ("ended",{group=g})end
return had
end
function groups.reserve(list,g)if not host()then return false end
g=g or groups.MODE
if list==nil then
bx[g]=nil
OF.util.pass_memo_bump()return true
end
local fm={}for _,gC in ipairs(list)do
local fM=gNetworkPlayers[gC]if fM~=nil and fM.connected then fm[fM.globalIndex]=true end
end
bx[g]=fm
OF.util.pass_memo_bump()return true
end
function groups.vote_audience()
local out={}for i=0,(MAX_PLAYERS or 16)-1 do
local gh=gNetworkPlayers[i]if gh~=nil and gh.connected and not R(i,groups.MODE)and groups.of(i)~=groups.RUN and not groups.is_busy(i)then
out[#out+1]=i
end
end
return out
end
local function bz(i)
local modes=OF.gamemodes
if modes==nil or not asks(modes,"role")then return nil end
local role=modes.role(i)if role==nil or role==""then return nil end
if role==modes.WAITING then return groups.WAIT end
if type(modes.OUT_ROLES)=="table"and modes.OUT_ROLES[role]==true then return groups.WATCH end
return groups.PLAY
end
groups.PACKET_JOIN="grpjoin"
function groups.may_join(g)if g~=groups.MODE and g~=groups.RUN then return false end
if groups.mine()~=groups.FREE or not groups.has_list(g)then return false end
if R(0,g)or groups.is_busy(0)then return false end
if g==groups.MODE then
local modes=OF.gamemodes
if not aN()or not asks(modes,"current")then return false end
if modes.state()~=modes.ACTIVE and modes.state()~=modes.COUNTDOWN then return false end
local mode=modes.current()if mode==nil then return false end
if asks(modes,"refuses_latecomers")and modes.refuses_latecomers(mode.key)and not(asks(modes,"my_rejoin")and modes.my_rejoin()~=nil)then return false end
return true
end
local eG=OF.speedrun
return a8()and asks(eG,"state")and(eG.state()==eG.COUNTDOWN or eG.state()==eG.ACTIVE)end
local function bA(li,g)
local gj=gNetworkPlayers[li]if gj==nil or not gj.connected or groups.of(li)~=groups.FREE then return false end
if R(li,g)or groups.is_busy(li)then return false end
local id=bX(li)if id~=nil then a2[g][id]=nil end
if g==groups.RUN then return groups.admit(li,groups.RUN,groups.WATCH)end
local modes=OF.gamemodes
if asks(modes,"come_back")then
pcall(modes.come_back,li)elseif asks(modes,"role")and modes.role(li)==""and asks(modes,"admit_late")then
pcall(modes.admit_late,li)end
local role=bz(li)if role==nil then return false end
local cA=groups.admit(li,groups.MODE,role)if cA and OF.net~=nil and asks(OF.net,"field_to_joiner")then OF.net.field_to_joiner(li)end
return cA
end
function groups.forgive_away(gD)if not host()then return false end
local id=bX(gD)if id==nil then return false end
local was=a2[groups.MODE][id]if was==nil or was.why~="afk"then return false end
a2[groups.MODE][id]=nil
return true
end
function groups.round_mate()
local function eH(i)return i~=nil and i~=0 and groups.of(i)==groups.MODE and groups.role(i)==groups.PLAY
end
local eI=OF.net~=nil and asks(OF.net,"round_lead")and OF.net.round_lead()or nil
if eH(eI)then return eI end
local best,bq=nil,nil
for i=1,MAX_PLAYERS-1 do
local fa=gNetworkPlayers[i]if fa~=nil and fa.connected and eH(i)and(bq==nil or fa.globalIndex<bq)then
best,bq=i,fa.globalIndex
end
end
return best
end
function groups.mate_place()
local fN=groups.round_mate()
local np=fN~=nil and gNetworkPlayers[fN]or nil
if np==nil or type(np.currLevelNum)~="number"or np.currLevelNum==0 then return nil end
if groups.kind_of(np.currLevelNum)=="none"and not groups.is_clone(np.currLevelNum)then return nil end
return{level=np.currLevelNum,area=np.currAreaIndex or 1,act=np.currActNum or 1,mate=fN}end
function groups.ask_join(g)if not groups.may_join(g)then return false,"There is nothing to join right now."end
if T~=nil and T.g==g then T=nil end
OF.util.pass_memo_bump()if host()then return bA(0,g)end
if OF.util~=nil and asks(OF.util,"send_to_host")then
if OF.util.send_to_host({ofp=groups.PACKET_JOIN,grp=g})then return true end
end
return false,"No host to ask yet - try again in a second."end
groups.PACKET_PRACTICE="grpprac"
function groups.practice_enter(eJ)if not host()then return false,"not the host"end
local eK=gNetworkPlayers[eJ or 0]if eK==nil or not eK.connected then return false,"nobody there"end
if groups.of(eJ)~=groups.FREE then return false,"already in a group"end
if groups.is_busy(eJ)or groups.held_for(eJ)~=nil then return false,"busy"end
local aP=bp(groups.PRACTICE)for _,e in ipairs(aP)do
if e.gi==eK.globalIndex then return true end
end
local k=aK(aP)if k==nil then
groups.fault("no instance left","practice, global index "..eK.globalIndex)return false,"no world left"end
aP[#aP+1]={gi=eK.globalIndex,role=groups.PLAY,inst=k}
local serial=groups.serial(groups.PRACTICE)if#aP==1 or serial==0 then
ah[groups.PRACTICE]=(math.max(ah[groups.PRACTICE],serial)%999999)+1
serial=ah[groups.PRACTICE]end
a2[groups.PRACTICE]={}
OF.util.pass_memo_bump()write(groups.PRACTICE,serial,aP)aZ("admitted",{group=groups.PRACTICE,localIndex=eJ,role=groups.PLAY})return true
end
function groups.ask_practice()if groups.mine()~=groups.FREE then return false,"Leave the round or the run first."end
if groups.is_busy(0)then return false,"Stand up first."end
if host()then
local ok,why=groups.practice_enter(0)if not ok then return false,"No practice world for you right now ("..tostring(why)..")."end
return true
end
if OF.util~=nil and asks(OF.util,"send_to_host")then
if OF.util.send_to_host({ofp=groups.PACKET_PRACTICE})then return true end
end
return false,"No host to ask yet - try again in a second."end
local function bB(data)if data==nil or data.ofp~=groups.PACKET_PRACTICE or not host()then return end
local fc=nil
if OF.util~=nil and asks(OF.util,"asked_by")then fc=OF.util.asked_by(data)end
if fc==nil or fc==0 then return end
groups.practice_enter(fc)end
local function b5(data)if data==nil or data.ofp~=groups.PACKET_JOIN or not host()then return end
local fd=nil
if OF.util~=nil and asks(OF.util,"asked_by")then fd=OF.util.asked_by(data)end
local g=tonumber(data.grp)if fd==nil or fd==0 or(g~=groups.MODE and g~=groups.RUN)then return end
bA(fd,g)end
local function bY(data)if data==nil or data.ofp~=groups.PACKET_LEAVE or not host()then return end
local eM=nil
if OF.util~=nil and asks(OF.util,"asked_by")then eM=OF.util.asked_by(data)end
if eM==nil or eM==0 then return end
local g=groups.of(eM)if g==groups.FREE or tonumber(data.grp)~=g or tonumber(data.ser)~=groups.serial(g)then return end
groups.leave(eM,data.why)end
local function b6(data)if data==nil or data.ofp~=groups.PACKET_BUSY or not host()then return end
local fe=nil
if OF.util~=nil and asks(OF.util,"asked_by")then fe=OF.util.asked_by(data)end
if fe==nil or fe==0 then return end
groups.note_busy(fe,tonumber(data.on)==1)end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)bY(data)b5(data)b6(data)bB(data)end)hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)if not host()or m==nil then return end
local gk=gNetworkPlayers[m.playerIndex]if gk==nil then return end
groups.leave(m.playerIndex,"disconnect",gk.globalIndex)groups.note_busy(m.playerIndex,false)end)
local function cB(g,i)
local id=bX(i)
local was=id~=nil and a2[g][id]or nil
if was==nil or was.serial~=groups.serial(g)then return false end
return was.why=="afk"or was.why=="kick"or was.why=="leave"or was.why=="busy"end
local function away(i)
local db=OF.idle
if asks(db,"left_out")and db.left_out(i)then return true end
return asks(db,"is_idle")and db.is_idle(i)==true
end
local aW={}
local function dw()for g=1,2 do
if groups.has_list(g)then
local on=(g==groups.MODE and aN())or(g==groups.RUN and a8())if on then a9[g]=0 else a9[g]=a9[g]+1 end
if a9[g]>=groups.END_GRACE then
groups.end_round(g)else
local list,n=P(g),0
if list~=nil then
for _,gE in ipairs(list.order)do
n=n+1
aW[n]=gE
end
end
for k=#aW,n+1,-1 do aW[k]=nil end
for k=1,n do
local gl=aW[k]
local fO=bN(gl)if fO==nil then
groups.leave(nil,"disconnect",gl)elseif R(fO,g)then
groups.leave(fO,"sitout")end
end
end
end
end
local eN=P(groups.PRACTICE)if eN~=nil then
for _,gn in ipairs(eN.order)do
if bN(gn)==nil then
groups.leave(nil,"disconnect",gn)break
end
end
end
for g=1,2 do
if groups.has_list(g)then
for i=0,(MAX_PLAYERS or 16)-1 do
local gp=gNetworkPlayers[i]if gp~=nil and gp.connected and groups.of(i)==groups.FREE and groups.is_busy(i)then
local id=bX(i)
local was=id~=nil and a2[g][id]or nil
if id~=nil and(was==nil or was.serial~=groups.serial(g))then
a2[g][id]={serial=groups.serial(g),why="busy"}end
end
end
end
end
if aN()and groups.has_list(groups.MODE)then
local mode=P(groups.MODE)
local run=P(groups.RUN)for i=0,(MAX_PLAYERS or 16)-1 do
local ff=gNetworkPlayers[i]if ff~=nil and ff.connected then
local want=bz(i)
local dA=mode~=nil and mode.members[ff.globalIndex]or nil
if want~=nil and dA~=want and not(run~=nil and run.members[ff.globalIndex])and not R(i,groups.MODE)and not cB(groups.MODE,i)and not(dA==nil and away(i))then
groups.admit(i,groups.MODE,want)end
end
end
end
if a8()and groups.has_list(groups.RUN)then
local sr=OF.speedrun
local live=sr~=nil and asks(sr,"state")and(sr.state()==sr.COUNTDOWN or sr.state()==sr.ACTIVE)if live then
for i=0,(MAX_PLAYERS or 16)-1 do
local gq=gNetworkPlayers[i]if gq~=nil and gq.connected and groups.of(i)==groups.FREE
and not R(i,groups.RUN)and groups.held_for(i)==nil
and not cB(groups.RUN,i)and not away(i)then
groups.admit(i,groups.RUN,groups.WATCH)end
end
end
end
local eO=OF.mapvote
if asks(eO,"running")and eO.running()then
if bx[groups.MODE]==nil then
local list={}for i=0,(MAX_PLAYERS or 16)-1 do
local gr=gNetworkPlayers[i]if gr~=nil and gr.connected and not R(i,groups.MODE)and groups.of(i)~=groups.RUN and not groups.is_busy(i)then
list[#list+1]=i
end
end
groups.reserve(list,groups.MODE)end
elseif bx[groups.MODE]~=nil then
bx[groups.MODE]=nil
OF.util.pass_memo_bump()end
end
local was={g=groups.FREE,serial=0,role=nil}
local bO=nil
local cC=nil
local U=nil
local aE=nil
groups.lastReturn=nil
local function aX(force)
local ee=gNetworkPlayers[0]
local m=gMarioStates[0]if ee==nil or m==nil or not ee.currLevelSyncValid or not ee.currAreaSyncValid or ay()then return end
local level,eP=ee.currLevelNum,ee.currActNum
local kind=groups.kind_of(level)if kind=="none"or groups.is_clone(level)then return end
if kind=="course"and(eP<1 or eP>groups.ACTS_PER_INSTANCE)then return end
if not force and bO~=nil and((aN()and not R(0,groups.MODE))or(a8()and not R(0,groups.RUN)))then
return
end
if asks(OF.spectate,"is_active")and OF.spectate.is_active()then return end
bO={level=level,area=ee.currAreaIndex,act=kind=="course"and eP or 0,x=m.pos.x,y=m.pos.y,z=m.pos.z,yaw=m.faceAngle.y}end
local function ch(h)if h==nil or type(h.level)~="number"then return false end
if groups.kind_of(h.level)=="none"then return false end
if h.level>=ae and type(smlua_level_util_get_info)=="function"then
local ok,fP=pcall(smlua_level_util_get_info,h.level)if not ok or fP==nil then return false end
end
return true
end
groups.RETURN_WAIT=300
local aY=nil
local function cD()aY=nil
if OF.modifiers~=nil and type(OF.modifiers.force_moved)=="function"then OF.modifiers.force_moved()end
return false
end
function groups.returning()
local r=aY
if r==nil then return false end
if frame>r.till then return cD()end
local fg=gNetworkPlayers[0]if aE==nil and fg~=nil and fg.currAreaSyncValid and not ay()and(r.level==nil or(fg.currLevelNum==r.level and fg.currActNum==r.act))then
return cD()end
return true
end
function groups.return_place()
local h=cC
cC=nil
U=nil
local dB=h==nil
if dB then h={level=LEVEL_CASTLE_GROUNDS,area=1,act=0}end
if asks(OF.spectate,"is_active")and OF.spectate.is_active()then
OF.spectate.home=nil
if asks(OF.spectate,"stop")then pcall(OF.spectate.stop)end
end
local eQ=dB and"spawn"or"warp"if not ch(h)then
h={level=LEVEL_CASTLE_GROUNDS,area=1,act=0}eQ="spawn"end
local fh=gNetworkPlayers[0]
local target,c1=groups.world_for(h.level,h.act,groups.FREE,0)groups.lastReturn={how=eQ,level=h.level,area=h.area,act=c1,x=h.x,y=h.y,z=h.z,frame=frame}if fh~=nil and target==fh.currLevelNum and c1==fh.currActNum and h.area==fh.currAreaIndex
and h.x~=nil then
aE={level=target,area=h.area,act=c1,x=h.x,y=h.y,z=h.z,yaw=h.yaw,frames=300}aY={level=target,act=c1,till=frame+groups.RETURN_WAIT}aZ("returned",groups.lastReturn)return"here"end
local ok=groups.warp(h.level,h.area,h.act,nil,"return")if not ok then return nil end
aY={level=target,act=c1,till=frame+groups.RETURN_WAIT}if h.x~=nil then
aE={level=target,area=h.area,act=c1,x=h.x,y=h.y,z=h.z,yaw=h.yaw,frames=300}end
aZ("returned",groups.lastReturn)return eQ
end
function groups.takes_warp(level,area,ce)level=tonumber(level)if level==nil or groups.mine()==groups.FREE then return nil end
local kind=groups.kind_of(level)if kind=="none"then return nil end
ce=tonumber(ce)or 0
if groups.mine()==groups.MODE and ce>groups.ACTS_PER_INSTANCE then
local k=groups.sub_instance(0)if k~=nil and math.floor((ce-1)/groups.ACTS_PER_INSTANCE)==k then
return groups.warp_own(level,area,((ce-1)%groups.ACTS_PER_INSTANCE)+1,nil,"own copy")==true
end
end
if groups.mine()==groups.MODE and ce>groups.ACTS_PER_INSTANCE and ce<=22 then
local k=groups.sub_instance(0)if k~=nil then
local v=groups.vanilla_of(level)
local target=v
if kind=="hub"then target=ax[v]or v end
if kind=="course"then target=groups.alias_of(v,1)or v end
local fQ=aR(target)if ay()then return false end
local ok=bg(target,tonumber(area)or 1,groups.act_of(k,1),fQ,"sub-instance")return ok==true
end
end
local bb=kind=="course"and groups.content_act(ce,groups.vanilla_of(level))or 1
if bb<1 then bb=1 end
if kind=="course"then bb=groups.mode_content_act(level)or bb end
local ok=groups.warp(groups.vanilla_of(level),area,bb,nil,"net")return ok==true
end
function groups.own_act(dc,i)
local k=groups.sub_instance(i or 0)if k==nil then return nil end
local a=math.floor(tonumber(dc)or 1)if a<1 or a>groups.ACTS_PER_INSTANCE then a=1 end
return groups.act_of(k,a)end
function groups.warp_own(level,area,dd,dT,why)level=tonumber(level)if level==nil or groups.mine()~=groups.MODE then return false,"not in a round"end
local eR=groups.own_act(dd,0)if eR==nil then return false,"no copy of its own"end
local kind=groups.kind_of(level)
local v=groups.vanilla_of(level)
local target=v
if kind=="hub"then target=ax[v]or v end
if kind=="course"then target=groups.alias_of(v,groups.content_act(eR,v))or v end
dT=tonumber(dT)or aR(target)if ay()then return false,"busy"end
if not bg(target,tonumber(area)or 1,eR,dT,why or"own copy")then return false,"no such warp node"end
return true
end
function groups.home()return cC
end
local function dC()if aE==nil then return end
aE.frames=aE.frames-1
if aE.frames<=0 then aE=nil return end
local eS=gNetworkPlayers[0]if eS==nil or not eS.currAreaSyncValid or ay()then return end
if groups.vanilla_of(eS.currLevelNum)~=groups.vanilla_of(aE.level)or eS.currAreaIndex~=aE.area
or eS.currActNum~=aE.act then
return
end
local s=aE
aE=nil
if type(find_floor_height)=="function"and find_floor_height(s.x,s.y+160,s.z)<-10000 then return end
local m=gMarioStates[0]if OF.util~=nil and asks(OF.util,"place_player")then
OF.util.place_player(0,s.x,s.y,s.z)else
m.pos.x,m.pos.y,m.pos.z=s.x,s.y,s.z
end
if s.yaw~=nil and m.faceAngle~=nil then m.faceAngle.y=s.yaw end
end
local aF=nil
groups.EXPECT_FRAMES=30*60*5
groups.EXPECT_IDLE=90
groups.ARRIVE_FRAMES=10
groups.expected=0
function groups.expect_entry(level,area,gs,why,g)level=tonumber(level)if level==nil then return false end
if groups.mine()~=groups.FREE then
U=nil
return false
end
aF={level=level,area=tonumber(area)or 1,act=tonumber(gs)or 1,why=why or"field",frame=frame,idle=0,g=(g==groups.MODE or g==groups.RUN)and g or nil}groups.expected=groups.expected+1
return true
end
function groups.expecting()return aF
end
local function a3(g)
local e=aF
if e==nil then return end
if g~=groups.FREE then
aF=nil
if g==groups.PRACTICE or(e.g~=nil and g~=e.g)then return end
U=nil
if OF.net~=nil and asks(OF.net,"warp_local")then
OF.net.warp_local(e.level,e.area,e.act)else
groups.takes_warp(e.level,e.area,e.act)end
return
end
if R(0,e.g or groups.MODE)then
aF=nil
return
end
if aN()or a8()then e.idle=0 else e.idle=e.idle+1 end
if e.idle>groups.EXPECT_IDLE or frame-e.frame>groups.EXPECT_FRAMES then aF=nil end
end
groups.expect_step=a3
local function aG()
local dU=gNetworkPlayers[0]if dU==nil then return false end
if groups.is_clone(dU.currLevelNum)or(tonumber(dU.currActNum)or 0)>groups.ACTS_PER_INSTANCE then
return true
end
local level=groups.vanilla_of(dU.currLevelNum)if groups.kind_of(level)=="none"then return true end
local ok,target,want=pcall(groups.world_for,level,groups.content_act(dU.currActNum,dU.currLevelNum),groups.mine(),0)if not ok or target==nil then return true end
return groups.vanilla_of(target)==level and want==dU.currActNum
end
function groups.arrived()if aF~=nil or aQ~=nil or X~=nil or ay()then return false end
if G~=nil and frame-G.frame<aC then return false end
if type(groups.hopPending)=="function"and groups.hopPending()then return false end
if groups.mine()~=groups.FREE and U~=nil and not aG()then return false end
local fR=gNetworkPlayers[0]if fR==nil or fR.currLevelSyncValid==false or fR.currAreaSyncValid==false then return false end
return ai<0 or frame-ai>=groups.ARRIVE_FRAMES
end
function groups.owns_return()if groups.mine()~=groups.FREE or aF~=nil then return true end
if groups.returning()then return true end
local r=groups.lastReturn
return r~=nil and frame-(r.frame or-100000)<groups.RETURN_WAIT*2
end
local function cQ()if U==nil then return end
if frame-U.frame<groups.SETTLE_FRAMES then return end
local ef=gNetworkPlayers[0]
local m=gMarioStates[0]if ef==nil or not ef.currLevelSyncValid or not ef.currAreaSyncValid or ay()then return end
local g=groups.mine()if g==groups.FREE then
U=nil
return
end
local level,fo=ef.currLevelNum,ef.currActNum
if groups.kind_of(level)=="none"then
U.tries=(U.tries or 0)+1
if U.tries>40 then U=nil else U.frame=frame-groups.SETTLE_FRAMES+15 end
return
end
local dD=groups.round_mate()
local cE=dD~=nil and gNetworkPlayers[dD]or nil
local eT=asks(OF.net,"is_round_lead")and OF.net.is_round_lead(0)and groups.role(0)==groups.PLAY
local dV=eT or(cE~=nil and cE.currLevelNum~=nil
and groups.vanilla_of(cE.currLevelNum)==groups.vanilla_of(level))if g==groups.MODE and not aG()and(U.waits or 0)<2 and not dV
and not(OF.gamemodes~=nil and asks(OF.gamemodes,"settle_place")and OF.gamemodes.settle_place()~=nil)then
U.waits=(U.waits or 0)+1
U.frame=frame
return
end
U=nil
local aA=groups.content_act(fo,level)
local area=ef.currAreaIndex
local cF=true
if g==groups.MODE and OF.gamemodes~=nil and asks(OF.gamemodes,"settle_place")then
local aS=OF.gamemodes.settle_place()
local c2=aS~=nil and type(aS.level)=="number"and groups.content_act(tonumber(aS.act)or 0,aS.level)or 0
if aS~=nil and type(aS.level)=="number"and(groups.vanilla_of(aS.level)~=groups.vanilla_of(level)or(groups.kind_of(level)=="course"and c2>=1 and c2~=aA))then
level=groups.vanilla_of(aS.level)aA=tonumber(aS.act)or 1
if groups.kind_of(level)=="course"then
aA=groups.content_act(aA,aS.level)or 1
if aA<1 then aA=1 end
end
area=tonumber(aS.area)or 1
cF=false
end
end
local target,want=groups.world_for(level,aA,g,0)if target==nil then return end
local here=groups.is_alias(target)and groups.vanilla_of(target)or target
if cF and here==level and want==fo then return end
if cF then
aE={level=target,area=area,act=want,x=m.pos.x,y=m.pos.y,z=m.pos.z,yaw=m.faceAngle.y,frames=300}end
groups.settled=(groups.settled or 0)+1
groups.warp(groups.vanilla_of(level),area,aA,nil,"settle")end
local function b7()
local br=OF.spectate
if not asks(br,"start")or(asks(br,"is_active")and br.is_active())then return end
local list=P(groups.RUN)if list==nil then return end
for _,fS in ipairs(list.order)do
if list.members[fS]==groups.PLAY and bN(fS)~=nil then
pcall(br.start,fS)return
end
end
end
local c3=false
local cG=false
local function dE()
local eU=OF.cabinet
local cH=eU~=nil and type(eU.sits_out)=="function"and eU.sits_out(0)==true
if cH==cG then return end
cG=cH
if cH then groups.set_busy("seat")else groups.clear_busy("seat")end
end
local function dF()dE()
local now=groups.is_busy(0)if c3 and not now and OF.actionlog~=nil and asks(OF.actionlog,"record")then
if groups.may_join(groups.MODE)then
OF.actionlog.record("A game mode is running - join it in the Modes tab")elseif groups.may_join(groups.RUN)then
OF.actionlog.record("A run is going - watch it in the Modes tab")end
end
c3=now
end
groups.FOREIGN_FRAMES=90
groups.PIN_WINDOW=1800
groups.PIN_PULLS=3
groups.pinnedBy=nil
local aH={}
local function dW()
local fi=OF.romhack
local name=asks(fi,"active")and fi.active()and asks(fi,"name")and fi.name()or nil
if type(name)~="string"or name==""then name=OF.lang.t("A mod in this lobby")end
return name
end
function groups.pinned_place()if groups.pinnedBy==nil or groups.pinnedLevel==nil then return nil end
if groups.kind_of(groups.pinnedLevel)~="course"then return nil end
return{level=groups.pinnedLevel,area=1,act=1,pinned=true}end
function groups.pinned_list(g)
local list=P(g)return list~=nil and list.pin~=nil
end
function groups.note_pinned(level)if not host()or groups.pinnedBy~=nil then return false end
groups.pinnedBy=dW()groups.pinnedLevel=tonumber(level)or groups.pinnedLevel
if OF.gamemodes~=nil and asks(OF.gamemodes,"stop")and asks(OF.gamemodes,"state")and OF.gamemodes.state()~=0 then
pcall(OF.gamemodes.stop,true)end
if OF.speedrun~=nil and asks(OF.speedrun,"is_running")and OF.speedrun.is_running()then
pcall(OF.speedrun.stop,true)end
groups.end_round(groups.MODE)groups.end_round(groups.RUN)if groups.pinned_place()~=nil then
groups.toast_lobby(OF.lang.fill("@ keeps every player in its own level: rounds are played there now, and a mode that needs its own map waits.",groups.pinnedBy),"warn",8)else
groups.toast_lobby(OF.lang.fill("Rounds are off: @ holds everyone in its castle, where no round can be played apart.",groups.pinnedBy),"warn",8)end
return true
end
local function bZ()
local b=groups.blindAt
if b==nil then return end
if ay()and frame-b.frame<300 then return end
groups.blindAt=nil
local fT=gNetworkPlayers[0]if fT==nil or fT.currLevelNum~=b.level or ay()then return end
a_=frame
groups.blindEntries=(groups.blindEntries or 0)+1
groups.engine_warp(b.level,b.area,fT.currActNum or 1)end
groups.blind_step=bZ
local function dX(g)if a5==nil then return end
local eV=gNetworkPlayers[0]if g==groups.FREE then
a5=nil
return
end
if eV==nil or not eV.currLevelSyncValid or not eV.currAreaSyncValid or ay()then
if frame-a5>300 then a5=nil end
return
end
a5=nil
if aG()then return end
if aH.level~=eV.currLevelNum then aH={level=eV.currLevelNum}end
aH[#aH+1]=frame
while#aH>0 and frame-aH[1]>groups.PIN_WINDOW do table.remove(aH,1)end
if#aH<groups.PIN_PULLS then return end
local cI=aH.level
aH={}groups.pinned=(groups.pinned or 0)+1
if host()then groups.pinnedLevel=groups.vanilla_of(cI)end
groups.leave_me("pinned")if host()then groups.note_pinned(groups.vanilla_of(cI))end
end
local function de()
local gt=gNetworkPlayers[0]if gt==nil then return end
if frame%10==0 then dF()end
if T~=nil then
local list=P(T.g)if list==nil or list.members[gt.globalIndex]==nil or list.serial~=T.serial
or(T.why=="sitout"and not R(0,T.g))then
T=nil
OF.util.pass_memo_bump()end
end
local g=groups.mine()
local role=groups.role(0)bZ()dX(g)g=groups.mine()if g==groups.FREE then
if frame%10==0 then aX()end
else
if R(0,g)then
groups.leave_me("sitout")g,role=groups.mine(),nil
elseif next(am)~=nil and was.g==groups.FREE then
groups.leave_me("busy")g,role=groups.mine(),nil
end
end
if was.g==groups.FREE and g~=groups.FREE then
if g==groups.PRACTICE then aX(true)end
cC=bO
U={frame=frame}if g==groups.MODE and OF.gamemodes~=nil and asks(OF.gamemodes,"rejoin_hold")then
pcall(OF.gamemodes.rejoin_hold)end
if g==groups.MODE and OF.outseat~=nil and asks(OF.outseat,"back_in_round")then
OF.outseat.back_in_round()end
aZ("entered",{group=g,role=role,home=cC})a3(g)elseif aF~=nil then
a3(g)elseif was.g~=groups.FREE and g==groups.FREE then
groups.return_place()end
if g==groups.RUN and role==groups.WATCH and was.role~=groups.WATCH then
U=U or{frame=frame}groups.watchSoon=frame+groups.SETTLE_FRAMES+30
end
if groups.watchSoon~=nil and frame>=groups.watchSoon then
groups.watchSoon=nil
if groups.mine()==groups.RUN and groups.role(0)==groups.WATCH then b7()end
end
was={g=g,serial=g~=groups.FREE and groups.serial(g)or 0,role=role}groups.saw_group(g)cQ()dC()end
local cJ={}
local function cR()
local moved=false
for i=0,MAX_PLAYERS-1 do
local fU=gNetworkPlayers[i]
local gu=fU~=nil and fU.connected and fU.globalIndex or false
if cJ[i]~=gu then
cJ[i]=gu
moved=true
end
end
return moved
end
hook_event(HOOK_UPDATE,function()frame=frame+1
if cR()then
OF.util.pass_memo_bump()groups.seatBumps=(groups.seatBumps or 0)+1
end
cO()cP()groups.rooms_step()groups.castle_cam_step()if groups.creditsHold~=nil then groups.credits_hold_step()end
local ok,eW=pcall(de)if not ok then groups.fault("roster step threw",eW)end
if host()and frame%5==0 then
ok,eW=pcall(dw)if not ok then groups.fault("host roster step threw",eW)end
end
if aQ~=nil and not ay()then
local d=aQ
aQ=nil
groups.warp(d.level,d.area,d.contentAct,d.node,d.why)end
if frame%15==0 then groups.audit()end
end)
local aw={[0]="FREE",[1]="MODE",[2]="RUN",FREE="FREE",MODE="MODE",RUN="RUN",ROUND="ROUND",VOTE="VOTE"}
function groups.vote_sees(i)
local eX=OF.mapvote
local eY=asks(eX,"running")and eX.running()==true
if not eY and groups.has_list(groups.MODE)then return false end
for _,gF in ipairs(groups.vote_audience())do
if gF==(i or 0)then return true end
end
return false
end
function groups.audience_of(token)
local t=aw[token]if t=="FREE"then return groups.audience(groups.FREE)end
if t=="MODE"then return groups.audience(groups.MODE)end
if t=="RUN"then return groups.audience(groups.RUN)end
local out,eZ={},{}
local function add(list)for _,fV in ipairs(list)do
if not eZ[fV]then eZ[fV]=true;out[#out+1]=fV end
end
end
add(groups.audience(groups.MODE))if t=="ROUND"then add(groups.audience(groups.RUN))end
if t=="VOTE"then add(groups.vote_audience())end
return out
end
function groups.hears(token,i)i=i or 0
for _,gG in ipairs(groups.audience_of(token))do
if gG==i then return true end
end
return false
end
local bP={}
function groups.was_in(token)
local t=aw[token]if t=="ROUND"then return groups.was_in("MODE")or groups.was_in("RUN")end
if t=="VOTE"then return groups.was_in("MODE")or groups.vote_sees(0)end
if t=="FREE"or t==nil then return true end
local g=t=="MODE"and groups.MODE or groups.RUN
return bP[g]~=nil and bP[g]==groups.serial(g)end
local function bQ(token,fn,...)if asks(OF,"run_owned")then return OF.run_owned(token,fn,...)end
return fn(...)end
function groups.send(token,data,df)if type(data)~="table"or aw[token]==nil then return 0 end
local cK=OF.util
if cK==nil then return 0 end
return bQ(aw[token],function()if host()and asks(cK,"send_to_player")then
local dY=0
for _,gv in ipairs(groups.audience_of(token))do
if gv>0 then
local copy={}for k,v in pairs(data)do copy[k]=v end
if cK.send_to_player(gv,copy,df)then dY=dY+1 end
end
end
return dY
end
if asks(cK,"send_all")then return cK.send_all(data)and 1 or 0 end
return 0
end)end
function groups.send_to(i,data,token)if not host()or type(data)~="table"or OF.util==nil then return false end
token=aw[token]or aw[groups.of(i)]if token~="FREE"and not groups.hears(token,i)then return false end
return bQ(token,function()return OF.util.send_to_player(i,data)end)end
function groups.toast(token,c4,kind,seconds,value,dG)
local b_=OF.notify
if b_==nil or aw[token]==nil then return 0 end
local cL=0
bQ(aw[token],function()for _,gw in ipairs(groups.audience_of(token))do
if gw==0 then
b_.show(c4,kind,seconds,value,dG)cL=cL+1
elseif host()and asks(b_,"send_to")then
local gx=gNetworkPlayers[gw]if gx~=nil and b_.send_to(gx.globalIndex,c4,kind,seconds,value,dG)then
cL=cL+1
end
end
end
end)return cL
end
function groups.toast_lobby(c5,kind,seconds,value,dH)
local b0=OF.notify
if b0==nil or not asks(b0,"send_all")then return 0 end
if type(OF.unowned)=="function"then
return OF.unowned(b0.send_all,c5,kind,seconds,value,dH)end
return b0.send_all(c5,kind,seconds,value,dH)end
groups.PACKET_FEED="grpfeed"
function groups.feed(token,dg,what,e_,target)
local cM=OF.notify
if cM==nil or aw[token]==nil or what==nil or what==""then return 0 end
local e0=gNetworkPlayers[dg or 0]
local actor=e0~=nil and e0.connected and e0.globalIndex or nil
local name=e0~=nil and tostring(e0.name or"")or""
local dI=target~=nil and gNetworkPlayers[target]or nil
local tg=dI~=nil and dI.connected and dI.globalIndex or nil
local tn=dI~=nil and OF.util.plain(tostring(dI.name or""))or nil
if groups.hears(token,0)and asks(cM,"line_add")then
cM.line_add(actor,name,what,e_,true,tg,tn)end
if not host()then return 1 end
return 1+groups.send(token,{ofp=groups.PACKET_FEED,who=actor,n=OF.util.plain(name),w=OF.util.plain(tostring(what)),t=e_,tg=tg,tn=tn})end
local function b8(data)if data==nil or data.ofp~=groups.PACKET_FEED then return end
if OF.util~=nil and asks(OF.util,"from_host_effect")and not OF.util.from_host_effect(data)then return end
local bC=OF.notify
if bC==nil or not asks(bC,"line_add")then return end
local fW=bC.LINE_TONES~=nil and bC.LINE_TONES[data.t]~=nil and data.t or nil
bC.line_add(tonumber(data.who),tostring(data.n or""),tostring(data.w or""),fW,true,tonumber(data.tg),data.tn~=nil and tostring(data.tn)or nil)end
groups.CHAT_PREFIX={[1]="[GAME MODE]",[2]="[SPEEDRUN]"}groups.CHAT_PREFIX_COLOUR={[1]="\\#ffb060\\",[2]="\\#a0ffa0\\"}
function groups.chat_prefix(i)return groups.CHAT_PREFIX[groups.of(i)]end
function groups.chat_line(i,eg)
local g=groups.of(i)
local dJ=groups.CHAT_PREFIX[g]if dJ==nil then return nil end
local gy=gNetworkPlayers[i]if gy==nil then return nil end
local e1=type(network_get_player_text_color_string)=="function"and network_get_player_text_color_string(i)or""return groups.CHAT_PREFIX_COLOUR[g]..dJ.." "..tostring(e1 or"")..tostring(gy.name or"").."\\#dcdcdc\\: "..tostring(eg or"")end
groups.PACKET_SAY="grpsay"
function groups.say(token,line)if line==nil or line==""or aw[token]==nil then return 0 end
local g=aw[token]=="RUN"and groups.RUN or groups.MODE
local function show(text)if OF.util~=nil and asks(OF.util,"chat")then OF.util.chat(groups.CHAT_PREFIX[g].." "..text,"mode")end
end
local dh=0
if groups.hears(token,0)then show(line);dh=1 end
if host()then dh=dh+groups.send(token,{ofp=groups.PACKET_SAY,l=tostring(line),g=g})end
return dh
end
local function ci(data)if data==nil or data.ofp~=groups.PACKET_SAY then return end
if OF.util~=nil and asks(OF.util,"from_host_effect")and not OF.util.from_host_effect(data)then return end
local g=data.g==groups.RUN and groups.RUN or groups.MODE
OF.util.chat(groups.CHAT_PREFIX[g].." "..OF.util.plain(tostring(data.l or"")),"mode")end
function groups.sound(token,bits,gz,cf)if aw[token]==nil or not groups.hears(token,0)then return false end
if cf~=nil and not groups.same_world(cf)then return false end
play_sound(bits,gz or gGlobalSoundSource)return true
end
groups.START_LINES={[1]="A game mode started: @",[2]="A speedrun started",}
local function bd()
local e2=OF.actionlog
return e2~=nil and e2.BY_THE_ROOM~=nil and OF.lang.t(e2.BY_THE_ROOM)or nil
end
function groups.log_start(token,text)
local d7=OF.actionlog
if d7==nil or not asks(d7,"record")or text==nil or text==""then return false end
local ok=true
if asks(OF,"unowned")then OF.unowned(function()ok=d7.record(text,bd())end)else ok=d7.record(text,bd())end
return ok~=false
end
local aB={}
local function b1()for g=1,2 do
if groups.has_list(g)then
local s=groups.serial(g)if aB[g]==nil then
aB[g]=s
elseif aB[g]~=s then
aB[g]=s
local text=groups.START_LINES[g]if g==groups.MODE then
local modes=OF.gamemodes
local mode=asks(modes,"current")and modes.current()or nil
local name=type(mode)=="table"and mode.name or nil
text=OF.lang.fill(text,name~=nil and OF.lang.t(name)or OF.lang.t("a game mode"))end
groups.log_start(g,text)end
elseif aB[g]==nil then
aB[g]=groups.serial(g)end
end
end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)b8(data)ci(data)end)hook_event(HOOK_UPDATE,function()
local g=groups.mine()if g~=groups.FREE then bP[g]=groups.serial(g)end
b1()end)cl()groups.register_clones()a1()
function groups.ready()return true
end
