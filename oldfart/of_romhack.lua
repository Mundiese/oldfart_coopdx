OF=OF or{}
OF.romhack=OF.romhack or{}
local G=OF.romhack
G.WORD="romhack"G.fake=G.fake or nil
local ae=nil
local X={}
function G.forget_scan()ae=nil end
function G.declares(text)if type(text)~="string"then return false end
for token in string.gmatch(text,"[^%s]+")do
if string.lower(token)==G.WORD then return true end
end
return false
end
local function R(v)if OF.is_object~=nil then return OF.is_object(v)end
return v~=nil
end
function G.scan()if G.fake~=nil then
return{active=G.fake.active==true,name=G.fake.name,own=-2,description=G.fake.description}end
if ae~=nil then return ae end
local out={active=false,name=nil,own=-2}
local mods=gActiveMods
if R(mods)then
for index=0,63 do
local mod=mods[index]if R(mod)and type(mod.name)=="string"then
if OF.is_own_name~=nil and OF.is_own_name(mod.name)then out.own=index end
if G.declares(mod.incompatible)and not out.active then
out.active=true
out.description=type(mod.description)=="string"and mod.description or nil
out.name=OF.util~=nil and type(OF.util.plain)=="function"and OF.util.plain(mod.name)or mod.name
end
end
end
ae=out
end
return out
end
local N=nil
function G.foreign_gamemode()if G.fake~=nil then return G.fake.gamemode end
if N~=nil then return N or nil end
local mods=gActiveMods
if not R(mods)then return nil end
local found=false
for index=0,63 do
local mod=mods[index]if R(mod)and type(mod.name)=="string"and type(mod.incompatible)=="string"and not(OF.is_own_name~=nil and OF.is_own_name(mod.name))then
local aG,aH=false,false
for token in string.gmatch(mod.incompatible,"[^%s]+")do
local w=string.lower(token)if w=="gamemode"then aG=true end
if w==G.WORD then aH=true end
end
if aG and not aH and not found then
found=OF.util~=nil and type(OF.util.plain)=="function"and OF.util.plain(mod.name)or mod.name
end
end
end
N=found
return found or nil
end
function G.rounds_refused()
local other=G.foreign_gamemode()if other==nil then return nil end
if OF.util.asks(OF.lang,"fill")then
return OF.lang.fill("Rounds are off: @ runs its own game modes in this lobby.",other)end
return"Rounds are off: "..other.." runs its own game modes in this lobby."end
function G.pinned_refusal(mode,level)
local bo=OF.groups
local by=bo~=nil and bo.pinnedBy or nil
if by==nil then return nil end
local a0=bo.pinnedLevel
local where=G.level_name(a0)or(type(get_level_name)=="function"and get_level_name(G.course_of(a0)or 0,a0,1))or OF.lang.t("its level")if type(bo.pinned_place)~="function"or bo.pinned_place()==nil then
return OF.lang.fill("Rounds are off: @ holds everyone in @, where no round can be played apart.",by,where)end
if mode==nil then
if level==a0 then return nil end
return OF.lang.fill("A run outside @ is not possible while @ holds everyone there.",where,by)end
local M=OF.gamemodes
if M~=nil and type(M.hack_ready)=="function"and M.hack_ready(mode)then return nil end
return OF.lang.fill("@ needs its own map - not possible while @.",
OF.lang.t(mode.name or mode.key or""),OF.lang.fill("@ holds everyone in @",by,where))end
local aj=false
hook_event(HOOK_UPDATE,function()if aj then return end
if not R(gActiveMods)then return end
aj=true
local why=G.rounds_refused()if why~=nil and OF.util.asks(OF.util,"is_host")and OF.util.is_host()and OF.util.asks(OF.notify,"show")then
OF.notify.show("@ Everything else of the mod menu works.","info",10,why)end
end)G.PULLED_FRAMES=150
local J={level=nil,frame=0,arrived=nil}
local ad=false
local T=0
function G.travel_asked(level)if not G.active()then return end
J.level,J.frame,J.arrived=tonumber(level),T,nil
end
hook_event(HOOK_UPDATE,function()T=T+1 end)hook_event(HOOK_ON_WARP,function()if J.level==nil then return end
local bp=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if bp==nil then return end
local here=G.level_of(bp.currLevelNum)if J.arrived==nil then
if here==G.level_of(J.level)then J.arrived=T end
if T-J.frame>G.PULLED_FRAMES*4 then J.level=nil end
return
end
if here~=G.level_of(J.level)and T-J.arrived<=G.PULLED_FRAMES then
ad=true
end
J.level=nil
end)
function G.story_held()return ad end
function G.story_note()if not ad then return nil end
local name=G.name()or"This romhack"if OF.util.asks(OF.lang,"fill")then
return OF.lang.fill("@ keeps everybody in its story: it sends a traveller back to where the story is.",name)end
return name.." keeps everybody in its story: it sends a traveller back to where the story is."end
function G.active()return G.scan().active==true
end
function G.name()return G.scan().name
end
function G.vanilla(level)if type(level)~="number"then return true end
level=G.level_of(level)if G.studio_edited(level)then return false end
local baked=G.studio_level(level)if baked~=nil and baked.baked==true then return true end
if not G.active()then return true end
if level>=(LEVEL_COUNT or 39)then return true end
return G.engine_vanilla(level)end
function G.engine_vanilla(level)if type(level)~="number"or level>=(LEVEL_COUNT or 39)then return true end
local a1=X[level]if a1~=nil then return a1 end
local aC=true
if type(level_is_vanilla_level)=="function"then
local ok,v=pcall(level_is_vanilla_level,level)if ok and v==false then aC=false end
end
X[level]=aC
return aC
end
function G.level_of(level)
local g=OF.groups
if type(level)~="number"or g==nil or type(g.vanilla_of)~="function"then return level end
local ok,v=pcall(g.vanilla_of,level)return ok and type(v)=="number"and v or level
end
local aa={}
local function ab(level)
local a6=rawget(_G,"OldfartStudioHub")if type(a6)~="table"or type(a6.hacks)~="table"then return nil end
local course=G.course_of(level)if course==nil then return nil end
local hide,any={},false
for _,hack in ipairs(a6.hacks)do
if type(hack)=="table"then
for _,list in ipairs({hack.objects,hack.stars})do
for _,r in ipairs(type(list)=="table"and list or{})do
if type(r)=="table"and r.c==course then any=true end
end
end
for _,r in ipairs(type(hack.hide)=="table"and hack.hide or{})do
if type(r)=="table"and r.c==course then any=true;hide[#hide+1]=r end
end
end
end
if not any then return nil end
return{key="hub",objects=true,geometry=false,areas={},hide=hide}end
function G.studio_level(level)if type(level)~="number"then return nil end
local a7=rawget(_G,"OldfartStudioHub")if type(a7)~="table"then return nil end
local row=type(a7.levels)=="table"and a7.levels[level]or nil
if type(row)=="table"then
if row.hide==nil then
local hub=ab(level)row.hide=hub~=nil and hub.hide or{}if hub~=nil then row.objects=true end
end
return row
end
if aa[level]==nil then aa[level]=ab(level)or false end
return aa[level]or nil
end
function G.studio_entry(level)
local aO=rawget(_G,"OldfartStudioHub")if type(level)~="number"or type(aO)~="table"then return nil end
level=G.level_of(level)
local kind=nil
local word=G.slug()
local aP=word~=nil and type(aO.entryFor)=="table"and aO.entryFor[word]or nil
if type(aP)=="table"then kind=aP[level]end
if kind==nil and type(aO.entry)=="table"then kind=aO.entry[level]end
return(kind=="course"or kind=="secret")and kind or nil
end
function G.studio_edited(level)
local row=G.studio_level(level)return row~=nil and(row.geometry==true or row.objects==true)end
function G.geometry_vanilla(level)if type(level)~="number"then return true end
level=G.level_of(level)
local row=G.studio_level(level)if row~=nil and row.geometry==true then return false end
if row~=nil then return G.active()==false or G.engine_vanilla(level)or row.baked==true end
return G.vanilla(level)end
function G.objects_vanilla(level)if type(level)~="number"then return true end
level=G.level_of(level)
local row=G.studio_level(level)if row~=nil and row.objects==true then return false end
if row~=nil then return G.active()==false or G.engine_vanilla(level)or row.baked==true end
return G.vanilla(level)end
function G.place_word(level)if type(level)~="number"or G.vanilla(level)then return nil end
return G.slug()or"studio"end
function G.has_area(level,area)if type(level)~="number"or type(area)~="number"or G.vanilla(level)then return true end
local a8=G.scan_level(G.level_of(level))if a8==nil then return true end
return a8.areas[area]==true
end
function G.all_vanilla(levels)for _,level in ipairs(levels or{})do
if not G.vanilla(level)then return false end
end
return true
end
function G.tidy(name)if type(name)~="string"then return nil end
name=name:gsub("^%s*%d+%s+",""):gsub("^%s+",""):gsub("%s+$","")if name==""then return nil end
if string.upper(name)~=name then return name end
local out=string.lower(name):gsub("(%a)([%w']*)",function(first,rest)return string.upper(first)..rest
end)out=out:gsub("%-(%u)",function(c)return"-"..string.lower(c)end)return out
end
function G.studio(course)if type(course)~="number"then return nil end
local a9=rawget(_G,"OldfartStudioHub")or _G.OldfartStudioHub
if type(a9)~="table"or type(a9.hacks)~="table"then return nil end
for _,hack in ipairs(a9.hacks)do
local row=type(hack)=="table"and type(hack.courses)=="table"and hack.courses[course]or nil
if type(row)=="table"then return row end
end
return nil
end
function G.course_name(course)if type(course)~="number"then return nil end
local studio=G.studio(course)if studio~=nil and type(studio.plain)=="string"and studio.plain~=""then return studio.plain end
if studio~=nil and type(studio.name)=="string"and studio.name~=""then
local bj=OF.util~=nil and type(OF.util.plain)=="function"and OF.util.plain(studio.name)or studio.name
return bj
end
if G.fake~=nil then
return G.fake.courses~=nil and G.fake.courses[course]or nil
end
if not G.active()then return nil end
if type(smlua_text_utils_course_name_mod_index)~="function"or type(smlua_text_utils_course_name_get)~="function"then return nil end
local a3,by=pcall(smlua_text_utils_course_name_mod_index,course)if not a3 or type(by)~="number"or by<0 then return nil end
if by==G.scan().own then
local kept=OF.util.asks(OF.roundbrief,"original_course")and OF.roundbrief.original_course(course)or nil
return kept~=nil and G.tidy(kept)or nil
end
local ok,name=pcall(smlua_text_utils_course_name_get,course)if not ok then return nil end
return G.tidy(name)end
function G.course_of(level)if type(level)~="number"then return nil end
for _,entry in ipairs(OF.COURSES or{})do
if entry.level==level then return entry.num end
end
if type(get_level_course_num)~="function"then return nil end
local ok,course=pcall(get_level_course_num,level)if ok and type(course)=="number"and course>0 then return course end
return nil
end
function G.level_name(level,area)if G.vanilla(level)then return nil end
local name=G.course_name(G.course_of(level))if name==nil then return nil end
if type(area)=="number"and area>1 then
if OF.util.asks(OF.lang,"fill")then return OF.lang.fill("@ - area @",name,area)end
return name.." - area "..area
end
return name
end
function G.place_ok(level)if G.vanilla(level)then return true end
return false,"needs the original level (a romhack replaced it)"end
G.TABLES={"COURSE_GROUND","ACT_OBJECTS"}
local function av(a,b)return math.abs((tonumber(a)or 0)-(tonumber(b)or 0))<2 end
function G.studio_rows(level,rows)
local studio=G.studio_level(level)if studio==nil or type(studio.areas)~="table"then return rows end
local out={}for _,row in ipairs(rows or{})do
local area=studio.areas[row.area or 1]
local edit=nil
for _,e in ipairs(type(area)=="table"and area.edits or{})do
if e.kind=="object"and av(e.x,row.x)and av(e.y,row.y)and av(e.z,row.z)and(e.p==nil or e.p==row.params)then
edit=e
break
end
end
for _,h in ipairs(studio.hide or{})do
if h.area==(row.area or 1)and h.bhv==row.bhv and av(h.x,row.x)and av(h.z,row.z)and math.abs((tonumber(h.y)or 0)-(tonumber(row.y)or 0))<60 then
local aW={}for _,a in ipairs(row.acts or{})do
if math.floor((tonumber(h.acts)or 63)/(2^(a-1)))%2==1 then aW[#aW+1]=a end
end
local copy={}for k,v in pairs(row)do copy[k]=v end
copy.acts=aW
row=copy
end
end
if edit==nil then
out[#out+1]=row
elseif not edit.del then
local copy={}for k,v in pairs(row)do copy[k]=v end
if edit.nx~=nil then copy.x,copy.y,copy.z=edit.nx,edit.ny,edit.nz end
if edit.ry~=nil then
copy.pitch,copy.yaw,copy.roll=edit.rx or 0,edit.ry,edit.rz or 0
end
if edit.np~=nil then copy.params=edit.np end
copy.src="studio:"..tostring(studio.key or"")out[#out+1]=copy
end
end
return out
end
local function am()
local ba=rawget(_G,"OldfartStudioHub")return type(ba)=="table"and type(ba.levels)=="table"and next(ba.levels)~=nil
end
function G.prune()if not G.active()and not am()then return 0 end
local aJ=0
local function strip(t,aK)if type(t)~="table"then return end
local levels={}for level in pairs(t)do
if type(level)=="number"then levels[#levels+1]=level end
end
table.sort(levels)for _,level in ipairs(levels)do
local bb=G.studio_level(level)if aK and bb~=nil and(G.engine_vanilla(level)or bb.baked==true)then
t[level]=G.studio_rows(level,t[level])elseif not G.vanilla(level)then
t[level]=nil
aJ=aJ+1
end
end
end
for _,name in ipairs(G.TABLES)do strip(OF[name],name=="ACT_OBJECTS")end
local modes=OF.gamemodes
if modes~=nil then
strip(modes.SURVEYED)strip(modes.SURVEY_SUGGESTED)end
G.pruned=(G.pruned or 0)+aJ
return aJ
end
local ah=false
local function aw()if ah then return end
if G.fake==nil and not R(gActiveMods)then return end
ah=true
aa={}G.prune()end
hook_event(HOOK_ON_MODS_LOADED,aw)hook_event(HOOK_ON_LEVEL_INIT,aw)
function G.shuffle_ok()if G.fake==nil and not G.active()then return true end
local levels={LEVEL_CASTLE_GROUNDS,LEVEL_CASTLE,LEVEL_CASTLE_COURTYARD}for _,entry in ipairs(OF.COURSES or{})do levels[#levels+1]=entry.level end
return G.all_vanilla(levels)end
G.ARRIVAL_BHVS={"id_bhvSpinAirborneWarp","id_bhvAirborneWarp","id_bhvInstantActiveWarp","id_bhvSwimmingWarp","id_bhvSpinAirborneCircleWarp","id_bhvFlyingWarp",}G.WARP_BHVS={"id_bhvSpinAirborneWarp","id_bhvAirborneWarp","id_bhvInstantActiveWarp","id_bhvSwimmingWarp","id_bhvSpinAirborneCircleWarp","id_bhvFlyingWarp","id_bhvFadingWarp","id_bhvWarpPipe","id_bhvWarp","id_bhvDeathWarp","id_bhvPaintingStarCollectWarp","id_bhvPaintingDeathWarp","id_bhvAirborneStarCollectWarp","id_bhvAirborneDeathWarp","id_bhvLaunchStarCollectWarp","id_bhvLaunchDeathWarp","id_bhvHardAirKnockBackWarp",}G.STAR_BHVS={"id_bhvStar","id_bhvHiddenStar","id_bhvHiddenRedCoinStar","id_bhvBowserCourseRedCoinStar","id_bhvStarSpawnCoordinates","id_bhvKingBobomb","id_bhvWhompKingBoss","id_bhvKoopa","id_bhvBigBully","id_bhvBigBullyWithMinions","id_bhvBigChillBully","id_bhvEyerokBoss","id_bhvWigglerHead","id_bhvKlepto","id_bhvMrI","id_bhvBalconyBigBoo","id_bhvGhostHuntBigBoo","id_bhvMerryGoRoundBigBoo","id_bhvMantaRay","id_bhvUnagi","id_bhvTuxiesMother","id_bhvRacingPenguin","id_bhvSnowmansBottom","id_bhvUkiki","id_bhvTreasureChestsJrb","id_bhvTreasureChests","id_bhvJetStreamRingSpawner","id_bhvBigBoulderGenerator","id_bhvFireSpitter","id_bhvGoombaTripletSpawner","id_bhvHoot","id_bhvBobombBuddy","id_bhvCcmTouchedStarSpawn","id_bhvWaterLevelDiamond","id_bhvLllTiltingInvertedPyramid",}
local function aD(names)
local out={}for _,name in ipairs(names)do
local id=rawget(_G,name)if type(id)=="number"then out[id]=true end
end
return out
end
local function al(arg)return math.floor((tonumber(arg)or 0)/65536)%256 end
local function aX(arg)return math.floor((tonumber(arg)or 0)/16777216)%256 end
local U={}
local ai=nil
local function aQ(aR,a4,aY,aS)if ai~=nil then ai(aR,a4,aY,aS)end
end
local function aT()if OF.compat~=nil and type(OF.compat.level_parse)=="function"then
return OF.compat.level_parse()end
return type(level_script_parse)=="function"and level_script_parse or nil
end
function G.scan_level(level)if type(level)~="number"then return nil end
local a2=U[level]if a2~=nil then return a2 or nil end
U[level]=false
local parse=aT()if parse==nil then return nil end
local a5,bl,star=aD(G.ARRIVAL_BHVS),aD(G.WARP_BHVS),aD(G.STAR_BHVS)
local box=rawget(_G,"id_bhvExclamationBox")
local out={areas={},warps={},mask=0}
local area=1
local aZ=0
local function aE(index)if index>=0 and index<=7 and math.floor(out.mask/(2^index))%2==0 then
out.mask=out.mask+math.floor(2^index)end
end
local function object(bhv,arg)if type(bhv)~="number"then return end
if bl[bhv]then
local list=out.warps[area]if list==nil then list={};out.warps[area]=list end
list[#list+1]={node=al(arg),arrival=a5[bhv]==true}end
if star[bhv]then aE(aX(arg))end
if box~=nil and bhv==box then
local ao=al(arg)if ao>=8 and ao<=14 then aE(ao-8)end
end
end
ai=function(ak,ay,aF,aA)aZ=aZ+1
if type(ak)=="number"then
area=ak
out.areas[ak]=true
end
if type(ay)=="table"then object(ay.behavior,ay.behaviorArg)end
if type(aF)=="table"and type(aA)=="table"then
for index,bhv in pairs(aF)do object(bhv,aA[index])end
end
end
local ok=pcall(parse,level,aQ)ai=nil
if not ok or aZ==0 or next(out.areas)==nil then return nil end
U[level]=out
return out
end
function G.entry_of(level)
local aL=G.scan_level(level)if aL==nil then return nil end
local ax={}for index in pairs(aL.areas)do ax[#ax+1]=index end
table.sort(ax)for _,index in ipairs(ax)do
for _,w in ipairs(aL.warps[index]or{})do
if w.node==0x0A then return{level=level,area=index,node=0x0A}end
end
end
for _,index in ipairs(ax)do
for _,w in ipairs(aL.warps[index]or{})do
if w.arrival then return{level=level,area=index,node=w.node}end
end
end
return nil
end
function G.popcount(az)
local n=0
az=math.floor(tonumber(az)or 0)while az>0 do
n=n+az%2
az=math.floor(az/2)end
return n
end
function G.star_mask(course)if type(course)~="number"or course<1 or course>15 then return nil end
if G.fake==nil and not G.active()then return nil end
if type(get_level_num_from_course_num)~="function"then return nil end
local ok,level=pcall(get_level_num_from_course_num,course)if not ok or type(level)~="number"then return nil end
local a_=G.scan_level(level)if a_==nil or a_.mask==0 then return nil end
local aM=a_.mask
local coins=100
if gLevelValues~=nil and type(gLevelValues.coinsRequiredForCoinStar)=="number"then
coins=gLevelValues.coinsRequiredForCoinStar
end
if coins>0 and math.floor(aM/64)%2==0 then aM=aM+64 end
return aM
end
function G.is_hub(level)if type(level)~="number"then return false end
if level==LEVEL_CASTLE or level==LEVEL_CASTLE_GROUNDS or level==LEVEL_CASTLE_COURTYARD then
return true
end
if type(get_level_course_num)~="function"then return false end
local ok,course=pcall(get_level_course_num,level)return ok and course==0
end
local O=nil
function G.layout()if O~=nil then return O end
local out={ok=false,courses={}}if aT()==nil or type(get_level_num_from_course_num)~="function"then
out.reason="This romhack's castle cannot be read, so the entrances stay where they are."O=out
return out
end
local levels={}for course=1,15 do
local ok,level=pcall(get_level_num_from_course_num,course)if ok and type(level)=="number"and level>0 and not levels[level]then
levels[level]=true
local entry=G.entry_of(level)
local bd=G.star_mask(course)if entry~=nil and bd~=nil then
out.courses[#out.courses+1]={course=course,level=level,entry=entry,stars=G.popcount(bd)}end
end
end
if#out.courses<2 then
out.reason="This romhack's courses cannot be read, so the entrances stay where they are."else
out.ok=true
end
O=out
return out
end
function G.slug()if not G.active()then return nil end
local name=string.lower(tostring(G.name()or"")):gsub("[^%w]","")if name==""then name="hack"end
return string.sub(name,1,10)end
function G.credits(width,most)
local out={}
local text=G.active()and G.scan().description or nil
if type(text)~="string"then return out end
if OF.util~=nil and type(OF.util.plain)=="function"then text=OF.util.plain(text)end
width,most=math.max(12,tonumber(width)or 60),math.max(1,tonumber(most)or 4)
local cut=false
for raw in(text.."\n"):gmatch("([^\n]*)\n")do
local line=raw:gsub("%s+"," "):gsub("^ ",""):gsub(" $","")while line~=""do
if#out>=most then cut=true;break end
local piece=line
if#piece>width then
local at=piece:sub(1,width+1):match("^.*() ")or(width+1)if at<2 then at=width+1 end
piece,line=line:sub(1,at-1),line:sub(at):gsub("^ ","")else
line=""end
out[#out+1]=piece
end
if cut then break end
end
if cut and out[#out]~=nil then out[#out]=out[#out].." ..."end
return out
end
G.LIFE_FLOOR=1
function G.hold_a_life(m)if m==nil or m.playerIndex~=0 then return false end
if not G.active()then return false end
local modes=OF.gamemodes
if modes==nil or type(modes.is_running)~="function"or not modes.is_running()then return false end
local bs=OF.groups
if bs~=nil and type(bs.round_here)=="function"and not bs.round_here()then return false end
if type(m.numLives)~="number"or m.numLives>=G.LIFE_FLOOR then return false end
m.numLives=G.LIFE_FLOOR
return true
end
hook_event(HOOK_MARIO_UPDATE,G.hold_a_life,OF.LOCAL_MARIO)G.SNAP_FRAMES=45
G.snapshots=G.snapshots or{}
local P=nil
local aN={"of ","of_","studio_","ofs_"}
local function ap(name)if type(name)~="string"then return true end
local low=string.lower(name)for _,p in ipairs(aN)do
if string.sub(low,1,#p)==p then return false end
end
if string.find(low,"fart",1,true)~=nil and string.find(low,"modmenu",1,true)~=nil then return false end
return low~="bhvmario"end
local function bf(a)return math.floor(((tonumber(a)or 0)%65536)*360/65536+0.5)%360 end
local function aB(area)
local out={}
local aq=area~=nil and area.objectSpawnInfos or nil
local guard=0
while aq~=nil and guard<2000 do
guard=guard+1
out[#out+1]={x=aq.startPos.x,y=aq.startPos.y,z=aq.startPos.z,p=aq.behaviorArg}aq=aq.next
end
return out
end
function G.snapshot_now()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local m=gMarioStates~=nil and gMarioStates[0]or nil
if np==nil or m==nil then return nil end
local level,area,bg=np.currLevelNum,np.currAreaIndex,np.currActNum
local word=G.place_word(level)if word==nil or level~=G.level_of(level)or bg<0 or bg>6 then return nil end
local spawns=aB(m.area)
local rows={}for _,list in ipairs({OBJ_LIST_GENACTOR,OBJ_LIST_PUSHABLE,OBJ_LIST_LEVEL,OBJ_LIST_SURFACE,OBJ_LIST_POLELIKE,OBJ_LIST_DEFAULT,OBJ_LIST_DESTRUCTIVE})do
local o=list~=nil and obj_get_first(list)or nil
local guard=0
while o~=nil and guard<1500 do
guard=guard+1
local id=get_id_from_behavior(o.behavior)
local name=id~=nil and get_behavior_name_from_id(id)or nil
local model=obj_get_model_id_extended~=nil and obj_get_model_id_extended(o)or nil
if id~=nil and ap(name)and model~=nil and model~=(E_MODEL_NONE or 0)and o.activeFlags~=0 then
local from=(tonumber(o.respawnInfoType)or 0)~=0 and"script"or"lua"if from=="lua"then
for _,s in ipairs(spawns)do
if math.abs(s.x-o.oHomeX)<2 and math.abs(s.y-o.oHomeY)<2 and math.abs(s.z-o.oHomeZ)<2
and(s.p==o.oBehParams)then
from="script"break
end
end
end
rows[#rows+1]={bhv=id,name=name,model=model,x=o.oHomeX,y=o.oHomeY,z=o.oHomeZ,pitch=bf(o.oFaceAnglePitch),yaw=bf(o.oFaceAngleYaw),roll=bf(o.oFaceAngleRoll),params=o.oBehParams or 0,from=from,area=area}end
o=obj_get_next(o)end
end
local ag=G.snapshots[word]or{}G.snapshots[word]=ag
ag[level]=ag[level]or{}ag[level][area]=ag[level][area]or{}ag[level][area][bg]=rows
return rows
end
hook_event(HOOK_ON_LEVEL_INIT,function()P=G.SNAP_FRAMES end)hook_event(HOOK_ON_WARP,function()P=G.SNAP_FRAMES end)hook_event(HOOK_UPDATE,function()if P==nil then return end
P=P-1
if P>0 then return end
P=nil
local bq=gNetworkPlayers[0]if bq==nil or G.place_word(bq.currLevelNum)==nil then return end
pcall(G.snapshot_now)end)
function G.snapshot_rows(level,br,area)
local word=G.place_word(level)
local aU=word~=nil and G.snapshots[word]or nil
local aI=aU~=nil and aU[G.level_of(level)]or nil
local aV=aI~=nil and aI[area or 1]or nil
return aV~=nil and aV[br]or nil
end
function G.catalogue()
local out,bh={},{}
local word=G.slug()or"studio"for level,bi in pairs(G.snapshots[word]or{})do
for _,bk in pairs(bi)do
for _,rows in pairs(bk)do
for _,r in ipairs(rows)do
local key=tostring(r.bhv)..":"..tostring(r.model)
local row=bh[key]if row==nil then
local bn=type(r.name)=="string"and r.name:gsub("^bhv","")or tostring(r.bhv)row={bhv=r.bhv,model=r.model,name=bn,levels={},from=r.from}bh[key]=row
out[#out+1]=row
end
row.levels[level]=true
end
end
end
end
table.sort(out,function(a,b)return a.name<b.name end)return out
end
function G.forget()ae=nil
X={}U={}O=nil
G.fake=nil
ah=false
aa={}N=nil
ad=false
J.level=nil
G.snapshots={}return true
end
