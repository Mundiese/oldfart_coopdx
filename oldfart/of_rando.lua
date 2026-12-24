OF=OF or{}
OF.rando=OF.rando or{}
local G=OF.rando
local aq="ofRando"
local ae=nil
local O=nil
local function ab(co)return(1103515245*co+12345)%2147483648
end
local function ag(key)
local mixed=0
for index=1,#key do
mixed=(mixed*131+string.byte(key,index))%2147483648
end
local aF=(G.draw_seed()*1103515+mixed)%2147483648
aF=ab(aF)return function(bg)if bg==nil or bg<1 then return 1 end
aF=ab(aF)return(aF%bg)+1
end
end
local function av(list,cu)for index=#list,2,-1 do
local pick=cu(index)list[index],list[pick]=list[pick],list[index]end
return list
end
local function a7(seed,key)if type(seed)~="number"or seed<=0 then return nil end
local mixed=0
for index=1,#key do
mixed=(mixed*131+string.byte(key,index))%2147483648
end
local aG=(seed*1103515+mixed)%2147483648
aG=ab(aG)return function(bh)if bh==nil or bh<1 then return 1 end
aG=ab(aG)return(aG%bh)+1
end
end
local function R(key)return a7(G.room_seed(),key)end
local function here()
local cv=gNetworkPlayers and gNetworkPlayers[0]if cv==nil then return nil,nil end
return cv.currLevelNum,cv.currAreaIndex
end
local function aL()
local current=rawget(_G,"gCurrLevelNum")if type(current)=="number"and current>0 then return current end
return(here())end
function G.THREE_STOPS(bZ)return{{value="keep",name=bZ},{value="level",name="Drawn for each level"},{value="entry",name="Drawn on every entry"},}end
G.OLD_STOPS={sky={drawn="level"},hour={drawn="level"},texshuffle={on="level",off="keep"},music={courses="level",any="level"},instruments={drawn="level",off="keep"},}G.ENTRY_KEY="ofRandoEntries"
local X={}
local U={}
local T=nil
function G.shared_entries()
local out={}
local text=gGlobalSyncTable~=nil and gGlobalSyncTable[G.ENTRY_KEY]or nil
if type(text)~="string"then return out end
for level,n in text:gmatch("(%-?%d+):(%d+)")do
out[tonumber(level)]=tonumber(n)end
return out
end
local function ay(counts)
local levels={}for level in pairs(counts)do levels[#levels+1]=level end
table.sort(levels)
local parts={}for _,level in ipairs(levels)do
parts[#parts+1]=tostring(level)..":"..tostring(counts[level])end
return table.concat(parts,",")end
G.pack_entries=ay
function G.others_in(level)if gNetworkPlayers==nil then return false end
for index=1,(MAX_PLAYERS or 16)-1 do
local cw=gNetworkPlayers[index]if cw~=nil and cw.connected and cw.currLevelNum==level then
return true
end
end
return false
end
local aM,J=-9999,nil
local function bR()return OF.util.optional("get_global_timer",0)or 0
end
function G.count_entry(level)if type(level)~="number"then return 0 end
U={}if level==T and X[level]~=nil then return X[level]end
T=level
local n=G.shared_entries()[level]or 0
J=n
aM=bR()if not G.others_in(level)then n=n+1 end
X[level]=n
return n
end
G.ENTRY_SETTLE=30
function G.entry_tick()if T==nil or J==nil then return false end
if bR()-aM>G.ENTRY_SETTLE then
J=nil
return false
end
local now=G.shared_entries()[T]or 0
if now==J or now==X[T]then return false end
J=now
X[T]=now
G.layer_changed()return true
end
local aa={}
local ah=false
function G.forget_entries()X={}U={}T=nil
J=nil
aa={}ah=false
if type(OF.util)=="table"and type(OF.util.is_host)=="function"and OF.util.is_host()and gGlobalSyncTable~=nil
and gGlobalSyncTable[G.ENTRY_KEY]~=nil
and gGlobalSyncTable[G.ENTRY_KEY]~=""then
OF.util.publish(G.ENTRY_KEY,"")end
end
function G.watch_entries()if not OF.util.is_host()then return false end
if not G.draws_every_entry()then
aa,ah={},false
return false
end
local now={}for index=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[index]if np~=nil and np.connected and type(np.currLevelNum)=="number"and np.currLevelNum>0 then
now[index]=np.currLevelNum
end
end
if not ah then
aa,ah=now,true
return false
end
local bp={}for index,level in pairs(now)do
if aa[index]==level then bp[level]=true end
end
local counts,bq=nil,{}for index,level in pairs(now)do
if aa[index]~=level and not bp[level]and not bq[level]then
counts=counts or G.shared_entries()counts[level]=(counts[level]or 0)+1
bq[level]=true
end
end
aa=now
if counts==nil then return false end
OF.util.publish(G.ENTRY_KEY,ay(counts))return true
end
local function br(seed,key,cp)
local mixed=0
for index=1,#key do
mixed=(mixed*131+string.byte(key,index))%2147483648
end
local bi=ab((seed*1103515+mixed)%2147483648)bi=ab(bi)return(bi//32768)%cp+1
end
function G.here_draw(key,aW)if type(aW)~="number"or aW<1 then return nil end
if G.stands_down()then return nil end
local level=aL()if level==nil then return nil end
local n=X[level]if n==nil then
n=G.shared_entries()[level]or 0
X[level]=n
end
local b0=key..":"..tostring(level)..":"..n..":"..aW
local bS=U[b0]if bS~=nil then return bS or nil end
local aX=false
if G.view_on()then
local choice=G.view_choice_row(key)
local seed=G.room_seed()if choice~=nil and seed~=nil and choice.value~="keep"then
local az=key..":"..tostring(level)if choice.value=="entry"then az=az..":"..n end
aX=br(seed,az,aW)end
end
U[b0]=aX
return aX or nil
end
G.LAYER_OF={night="sky",sun="hour",bank="instruments"}
function G.layer_level(aY)
local bd=G.LAYER_OF[aY]if bd==nil then return nil end
if not OF.util.asks(OF.modifiers,"step_count")then return nil end
local entry=OF.modifiers.BY_KEY~=nil and OF.modifiers.BY_KEY[aY]or nil
if entry==nil then return nil end
local steps=OF.modifiers.step_count(entry)
local level=G.here_draw(bd,steps)if level==nil or not G.may_deal_mod(aY,level)then return nil end
return level
end
function G.layer_seed()return G.here_draw("texshuffle",2147483000)end
function G.layer_track(base)
local list=OF.music~=nil and OF.music.SHUFFLED or nil
if type(list)~="table"or#list==0 then return nil end
local bT=false
for _,seq in ipairs(list)do
if seq==base then bT=true end
end
if not bT then return nil end
local pick=G.here_draw("music",#list)if pick==nil then return nil end
return list[pick]end
function G.layer_changed()U={}if OF.util.asks(OF.modifiers,"sync_world")then OF.modifiers.sync_world()end
if OF.util.asks(OF.music,"replay_level")then OF.music.replay_level()end
end
local ak={"id_bhvRedCoin","id_bhvYellowCoin","id_bhvOneCoin","id_bhvHiddenBlueCoin","id_bhv1Up",}
local aZ=300
local bC=1200
local aN=60
local P=350
G.SCATTER_REACH=P
local aU=4
local function a8()
local a_={}if OF.util.binding("obj_get_first_with_behavior_id")==nil then return a_ end
if OF.util.binding("obj_get_next_with_same_behavior_id")==nil then return a_ end
for _,name in ipairs(ak)do
local id=_G[name]if type(id)=="number"then
local object=obj_get_first_with_behavior_id(id)
local bD=0
while object~=nil and bD<10000 do
bD=bD+1
local x,y,z=object.oPosX,object.oPosY,object.oPosZ
if type(x)=="number"and type(y)=="number"and type(z)=="number"then
a_[#a_+1]={x=x,y=y,z=z}end
object=obj_get_next_with_same_behavior_id(object)end
end
end
return a_
end
local function aO(point)
local floor=OF.util.optional("find_floor_height",nil,point.x,point.y+aZ,point.z)if type(floor)~="number"then return nil end
if point.y-floor>bC then return nil end
if floor>point.y+aZ then return nil end
return floor
end
local function a9()
local out={}for _,point in ipairs(a8())do
local floor=aO(point)if floor~=nil then
out[#out+1]={x=point.x,y=math.max(point.y,floor+aN),z=point.z}end
end
return out
end
local function a0(point,b1)
local a1=nil
for _=1,aU do
local dx=b1(P*2+1)-P-1
local dz=b1(P*2+1)-P-1
if a1==nil then
local try={x=point.x+dx,y=point.y,z=point.z+dz}
local floor=aO(try)if floor~=nil then
a1={x=try.x,y=floor+aN,z=try.z}end
end
end
return a1 or point
end
local aw=nil
local N={}
function G.note_moved(object)if object==nil then return end
N[#N+1]={obj=object,kind="place",gen=OF.roomGen,x=object.oPosX,y=object.oPosY,z=object.oPosZ,hx=object.oHomeX,hy=object.oHomeY,hz=object.oHomeZ}end
function G.note_dealt(object)if object==nil then return end
N[#N+1]={obj=object,kind="warp",gen=OF.roomGen,params=object.oBehParams,second=object.oBehParams2ndByte}end
function G.undo_here()
local back=0
for index=#N,1,-1 do
local one=N[index]
local o=one.obj
if o~=nil and one.gen==OF.roomGen and(o.activeFlags or 0)~=0 then
if one.kind=="place"then
o.oPosX,o.oPosY,o.oPosZ=one.x,one.y,one.z
o.oHomeX,o.oHomeY,o.oHomeZ=one.hx,one.hy,one.hz
else
o.oBehParams=one.params
o.oBehParams2ndByte=one.second
end
back=back+1
end
end
N={}return back
end
function G.forget_here()N={}end
function G.place_here(aP,aQ)
local level,area=here()if level==nil then return 0 end
if not aP and not aQ then return 0 end
local bj=a9()if#bj==0 then return 0 end
local moved=0
local tag=tostring(level)..":"..tostring(area)if aP and type(id_bhvStar)=="number"and OF.util.binding("obj_get_first_with_behavior_id")~=nil then
local b2=R("star:"..tag)if b2~=nil then
local star=obj_get_first_with_behavior_id(id_bhvStar)
local bE=0
while star~=nil and bE<10000 do
bE=bE+1
local point=bj[b2(#bj)]G.note_moved(star)star.oPosX,star.oPosY,star.oPosZ=point.x,point.y,point.z
star.oHomeX,star.oHomeY,star.oHomeZ=point.x,point.y,point.z
moved=moved+1
star=obj_get_next_with_same_behavior_id(star)end
end
end
if aQ then
local bF=R("coin:"..tag)if bF~=nil then
local places={}for index,point in ipairs(bj)do places[index]=point end
av(places,bF)
local at=0
for _,name in ipairs(ak)do
local id=_G[name]if type(id)=="number"then
local object=obj_get_first_with_behavior_id(id)
local bG=0
while object~=nil and bG<10000 do
bG=bG+1
at=at+1
local point=a0(places[((at-1)%#places)+1],bF)G.note_moved(object)object.oPosX,object.oPosY,object.oPosZ=point.x,point.y,point.z
object.oHomeX,object.oHomeY,object.oHomeZ=point.x,point.y,point.z
moved=moved+1
object=obj_get_next_with_same_behavior_id(object)end
end
end
end
end
aw=tag
return moved
end
local aA=nil
local aB=nil
local function al(constant,bs)
local level,area=here()if level==nil then return 0 end
local id=_G[constant]if type(id)~="number"then return 0 end
if OF.util.binding("obj_get_first_with_behavior_id")==nil then return 0 end
if OF.util.binding("obj_get_next_with_same_behavior_id")==nil then return 0 end
local found,nodes={},{}
local one=obj_get_first_with_behavior_id(id)
local bH=0
while one~=nil and bH<10000 do
bH=bH+1
local params=one.oBehParams
if type(params)=="number"then
found[#found+1]=one
nodes[#nodes+1]=math.floor(params/65536)%256
end
one=obj_get_next_with_same_behavior_id(one)end
if#found<2 then return 0 end
local b3=R(bs..":"..tostring(level)..":"..tostring(area))if b3==nil then return 0 end
av(nodes,b3)for index,object in ipairs(found)do
local params=object.oBehParams
G.note_dealt(object)
local was=math.floor(params/65536)%256
object.oBehParams=params-was*65536+nodes[index]*65536
object.oBehParams2ndByte=nodes[index]end
return#found
end
function G.shuffle_doors_here()
local level,area=here()if level==nil then return 0 end
local bU=al("id_bhvDoorWarp","door")if bU>0 then
aA=tostring(level)..":"..tostring(area)end
return bU
end
function G.shuffle_pipes_here()
local level,area=here()if level==nil then return 0 end
local bV=al("id_bhvWarpPipe","pipe")if bV>0 then
aB=tostring(level)..":"..tostring(area)end
return bV
end
local aC=nil
G.BOX_FIRST_SHUFFLED=3
G.CAP_BOX_FLAGS={[0]=SAVE_FLAG_HAVE_WING_CAP or 0x2,[1]=SAVE_FLAG_HAVE_METAL_CAP or 0x4,[2]=SAVE_FLAG_HAVE_VANISH_CAP or 0x8,}
function G.box_may_move(byte)if type(byte)~="number"then return false end
if byte>=G.BOX_FIRST_SHUFFLED then return true end
local b4=G.CAP_BOX_FLAGS[byte]if b4==nil then return false end
if OF.util.binding("save_file_get_flags")==nil then return false end
return OF.util.has_flag(save_file_get_flags()or 0,b4)==true
end
function G.shuffle_boxes_here()
local level,area=here()if level==nil then return 0 end
local id=_G["id_bhvExclamationBox"]if type(id)~="number"then return 0 end
if OF.util.binding("obj_get_first_with_behavior_id")==nil then return 0 end
if OF.util.binding("obj_get_next_with_same_behavior_id")==nil then return 0 end
local found={}
local one=obj_get_first_with_behavior_id(id)
local bI=0
while one~=nil and bI<10000 do
bI=bI+1
local byte=one.oBehParams2ndByte
local b5=type(one.oBehParams)=="number"and math.floor(one.oBehParams/16777216)%256~=0
if G.box_may_move(byte)or(b5 and type(byte)=="number"and byte<3)then
found[#found+1]=one
end
one=obj_get_next_with_same_behavior_id(one)end
if#found<2 then return 0 end
table.sort(found,function(a,b)if a.oHomeX~=b.oHomeX then return a.oHomeX<b.oHomeX end
if a.oHomeZ~=b.oHomeZ then return a.oHomeZ<b.oHomeZ end
return a.oHomeY<b.oHomeY
end)
local b6=R("box:"..tostring(level)..":"..tostring(area))if b6==nil then return 0 end
local bytes={}for index,box in ipairs(found)do bytes[index]=box.oBehParams2ndByte end
av(bytes,b6)for index,box in ipairs(found)do
G.note_dealt(box)
local params=box.oBehParams
if type(params)=="number"then
local was=math.floor(params/65536)%256
box.oBehParams=params-was*65536+bytes[index]*65536
end
box.oBehParams2ndByte=bytes[index]end
aC=tostring(level)..":"..tostring(area)return#found
end
G.HAND_NEVER={gravityswap=true,carousel=true,lava=true,invertwater=true,autograv=true}G.RULE_LIMITS={oneway=0,steep=0,overhang=0,shoulders=0,gas=2,sting=6}
function G.may_deal_mod(key,level)if type(level)~="number"or level<=0 then return true end
return not G.HAND_NEVER[key]end
function G.may_deal_rule(key,step)if type(step)~="number"or step<=1 then return true end
local bk=G.RULE_LIMITS[key]if bk==nil then return true end
return bk>=2 and step<=bk
end
local function aR(key,step)if not G.may_deal_rule(key,step)then return false end
return OF.rules.set_step(key,step)end
G.deal_rule=aR
G.SECTIONS={{name="The way in",keys={"entrances","paintings","exits","doorways","pipes","castlenumbers"},help="where the castle's paintings, doors and pipes come out"},{name="The world",keys={"world","enemies","boxes","sky","hour","texshuffle"},help="what stands in it, lives in it, is in its boxes or overhead"},{name="The save file",keys={"stars","doors","caps"},help="what the host's file says is done already - for real"},{name="The soundtrack",keys={"music","instruments"},help="the tracks and the instruments"},}G.KNOBS={{key="stars",name="Stars to begin with",blurb="the host's real save file - there is no backup",choices={{value="keep",name="Leave the file alone"},{value="none",name="Wipe to zero"},{value="all",name="Every one"},},apply=function(value)if value=="keep"then return true end
if not OF.util.asks(OF.save,"set_all_stars")then return false end
return OF.save.set_all_stars(value=="all")end,},{key="doors",name="Castle doors",blurb="applied after the stars, which write these themselves",choices={{value="keep",name="As the file has them"},{value="open",name="All unlocked"},{value="shut",name="All locked"},},apply=function(value)if value=="keep"then return true end
if not OF.util.asks(OF.save,"set_flags")then return false end
return OF.save.set_flags(OF.save.DOOR_FLAGS,value=="open")end,},{key="caps",name="Cap switches",blurb="the three coloured switches, on or off together",choices={{value="keep",name="As the file has them"},{value="on",name="All pressed"},{value="off",name="All unpressed"},},apply=function(value)if value=="keep"then return true end
if not OF.util.asks(OF.save,"set_flags")then return false end
return OF.save.set_flags(OF.save.CAP_FLAGS,value=="on")end,},{key="world",name="Where the stars and coins stand",blurb="stars take another authored spot; coins scatter near one",choices={{value="keep",name="As the game placed them"},{value="stars",name="Stars move",stars=true},{value="coins",name="Stars and coins move",stars=true,coins=true},},apply=function(value,choice)if value=="keep"then return true end
G.place_here(choice.stars,choice.coins)return true
end,},{key="entrances",name="Where the entrances lead",blurb="a drawn castle number - every painting and door moves",choices={{value="keep",name="As the castle has them"},{value="drawn",name="A drawn castle"},{value="off",name="Put the castle back"},{value="never",name="A castle that never settles"},},apply=function(value)if value=="keep"then return true end
if value=="off"then
if not OF.util.asks(OF.shuffle,"off")then return false end
return OF.shuffle.off()end
if not OF.util.asks(OF.shuffle,"roll")then return false end
local b7,b8=G.publish_shape()if not b7 then return false,b8 end
local cx=ag("entrances")
local ok,why=OF.shuffle.roll(cx(9000)+999)if not ok then return ok,why end
if value~="never"then return true end
if not OF.util.asks(OF.shuffle,"drift")then return false end
return OF.shuffle.drift(true)end,},{key="doorways",name="Where the castle's doors lead",blurb="the castle's warp doors - no other level has one",choices={{value="keep",name="As the castle has them"},{value="drawn",name="Drawn, door by door"},},apply=function(value)if value=="keep"then return true end
G.shuffle_doors_here()return true
end,},{key="sky",name="What the sky is",blurb="one of the engine's skies, for each level or entry",layer="night",choices=G.THREE_STOPS("Each level's own"),apply=function()return true end,},{key="music",name="What the levels play",blurb="a course theme drawn for each level, or for each entry",choices=G.THREE_STOPS("As the game has it"),apply=function()return true end,},{key="enemies",name="What the level's enemies are",blurb="one drawn creature all run; a dress, so courses still end",choices={{value="keep",name="The course's own"},{value="dress",name="One drawn creature, everywhere"},{value="temper",name="A drawn creature, in a drawn temper",temper=true},},apply=function(value,choice)if value=="keep"then return true end
if not OF.util.asks(OF.enemies,"set_step")then return false end
local rows=OF.enemies.BY_KEY or{}
local bW=rows.dress
local steps=bW~=nil and bW.steps or nil
if steps==nil or#steps<2 then return false end
local b9=ag("enemies")if not OF.enemies.set_step("dress",b9(#steps-1)+1,true)then
return false
end
if not choice.temper then return true end
local bt=rows.temper
local bl=bt~=nil and bt.steps or nil
if bl==nil or#bl<2 then return true end
OF.enemies.set_step("temper",b9(#bl),true)return true
end,},{key="boxes",name="What the boxes are filled with",blurb="each level's own boxes, contents shuffled among them",choices={{value="keep",name="Whatever the course put in them"},{value="drawn",name="Shuffled within each level"},},apply=function(value)if value=="keep"then return true end
G.shuffle_boxes_here()return true
end,},{key="pipes",name="Where the pipes come out",blurb="Tiny-Huge Island's warp pipes - the only level with two",choices={{value="keep",name="As the level has them"},{value="drawn",name="Drawn, pipe by pipe"},},apply=function(value)if value=="keep"then return true end
G.shuffle_pipes_here()return true
end,},{key="hour",name="What hour it is",blurb="where the light comes from, for each level or entry",layer="sun",choices=G.THREE_STOPS("Each level's own"),apply=function()return true end,},{key="texshuffle",name="Texture shuffle",blurb="the game's textures swapped, for each level or entry",choices=G.THREE_STOPS("As the game has them"),apply=function()return true end,},{key="paintings",name="What the paintings say",blurb="a name under each painting - true, missing or a lie",choices={{value="keep",name="Where they lead",labels=0},{value="blind",name="Nothing",labels=1},{value="lies",name="A lie",labels=2},},apply=function()return G.shape_and_castle()end,},{key="castlenumbers",name="The castle's numbers",blurb="the coin star",rules={"coinstar"},choices={{value="keep",name="As the lobby has them"},{value="drawn",name="Drawn"},},apply=function(value,choice)if value=="keep"then return true end
if not OF.util.asks(OF.rules,"set_step")then return false end
local cy=ag("castlenumbers")
local a2=0
for _,key in ipairs(G.knob("castlenumbers").rules)do
local entry=OF.rules.find(key)
local steps=entry~=nil and OF.rules.step_count(entry)or 0
if steps>=2 and aR(key,cy(steps))then
a2=a2+1
end
end
return a2>0
end,},{key="instruments",name="The instruments",blurb="one drawn soundfont, drawn for each level or each entry",layer="bank",choices=G.THREE_STOPS("As each track has them"),apply=function()return true end,},{key="exits",name="Where a course lets you out",blurb="back out of your painting, or out of a third one",choices={{value="keep",name="The painting you took",exits=0},{value="third",name="A third painting",exits=1},},apply=function()return G.shape_and_castle()end,},}
function G.castle_numbers()
local out={}if not OF.util.asks(OF.rules,"find")then return out end
for _,key in ipairs(G.knob("castlenumbers").rules)do
local entry=OF.rules.find(key)if entry~=nil then
local now=OF.rules.value(key)
local cz=OF.util.asks(OF.rules,"option_name")and OF.rules.option_name(entry,now)or nil
out[#out+1]={name=entry.name,value=cz or tostring(now)}end
end
return out
end
function G.publish_shape()if not OF.util.asks(OF.shuffle,"set_shape")then return false end
local ca=3
if OF.util.asks(OF.shuffle,"pool_entries")and type(OF.shuffle.POOLS)=="table"then
ca=#OF.shuffle.POOLS-1
end
local cb=(G.choice_row("paintings")or{}).labels or 0
local cq=(G.choice_row("exits")or{}).exits or 0
return OF.shuffle.set_shape(ca,cb,cq)end
function G.shape_and_castle()
local cc,why=G.publish_shape()if not cc then return false,why end
if not OF.util.asks(OF.shuffle,"is_on")or OF.shuffle.is_on()then return true end
if not OF.util.asks(OF.shuffle,"roll")then return false end
local cA=ag("entrances")return OF.shuffle.roll(cA(9000)+999)end
function G.knob(key)for _,entry in ipairs(G.KNOBS)do
if entry.key==key then return entry end
end
return nil
end
function G.default(key)
local cd=G.knob(key)if cd==nil then return nil end
return cd.choices[1].value
end
function G.choice(key)
local bJ=G.knob(key)if bJ==nil then return nil end
local aH=OF.util.stored(aq.."."..key,"")for _,choice in ipairs(bJ.choices)do
if choice.value==aH then return aH end
end
local old=G.OLD_STOPS[key]if old~=nil and old[aH]~=nil then return old[aH]end
return bJ.choices[1].value
end
function G.choice_row(key)
local bK=G.knob(key)if bK==nil then return nil end
local want=G.choice(key)for _,choice in ipairs(bK.choices)do
if choice.value==want then return choice end
end
return bK.choices[1]end
function G.set(key,value)
local ce=G.knob(key)if ce==nil then return false,"No such setting."end
for _,choice in ipairs(ce.choices)do
if choice.value==value then
U={}return OF.util.store(aq.."."..key,value)end
end
return false,"No such setting."end
function G.cycle(key)
local a3=G.knob(key)if a3==nil then return false,"No such setting."end
local want=G.choice(key)
local ok,why=nil,nil
for index,choice in ipairs(a3.choices)do
if choice.value==want then
local b_=a3.choices[index+1]or a3.choices[1]ok,why=G.set(key,b_.value)break
end
end
if ok==nil then ok,why=G.set(key,a3.choices[1].value)end
if ok then
G.apply_live(key)if G.is_on()then G.refresh_here()end
end
return ok,why
end
function G.apply_live(key)if not G.is_on()then return false end
local bL=G.knob(key)if bL==nil then return false end
local choice=G.choice_row(key)if choice==nil or choice.value==bL.choices[1].value then return false end
if key=="world"or key=="doorways"or key=="pipes"or key=="boxes"then
G.settle_now()return true
end
if not OF.util.is_host()or ae==nil then return false end
if G.PAGE_KEEPS[key]then return false end
ae.applied[key]=true
return bL.apply(choice.value,choice)==true
end
function G.reset()
local any=false
for _,cf in ipairs(G.KNOBS)do
if G.set(cf.key,cf.choices[1].value)then any=true end
end
G.forget_seed()
OF.util.store(aq..".room","")G.forget_entries()if OF.util.is_host()and gGlobalSyncTable[G.VIEW_KEY]~=nil then
OF.util.publish(G.VIEW_KEY,nil)end
return any
end
G.PAGE_KEEPS={stars=true,doors=true,caps=true,}
local ba={"stars","doors","caps","music","entrances","doorways","pipes","world","enemies","boxes","sky","hour","texshuffle","instruments","paintings","exits","castlenumbers",}
local bu=aq..".on"
function G.is_on()return OF.util.stored(bu,"")=="1"end
local function a4(on)
OF.util.store(bu,on and"1"or"")G.forget_entries()end
function G.capture()
local h={applied={}}if OF.util.asks(OF.save,"reading")then h.save=OF.save.reading()end
if OF.util.asks(OF.rules,"snapshot")then h.rules=OF.rules.snapshot()end
if OF.util.asks(OF.enemies,"text")then h.enemies=OF.enemies.text()end
if OF.util.asks(OF.shuffle,"capture")then h.castle=OF.shuffle.capture()end
return h
end
function G.give_back(h)if type(h)~="table"or not OF.util.is_host()then return 0 end
local a=h.applied or{}
local function did(...)for _,key in ipairs({...})do if a[key]then return true end end
return false
end
local back=0
local function count(ok)if ok then back=back+1 end end
if did("stars","doors","caps")and h.save~=nil
and OF.util.asks(OF.save,"world_give_back")then
count(OF.save.world_give_back(h.save))end
if did("castlenumbers")and h.rules~=nil
and OF.util.asks(OF.rules,"publish_text")then
count(OF.rules.publish_text(OF.rules.restore_text(h.rules)))end
if did("enemies")and h.enemies~=nil and OF.util.asks(OF.enemies,"put_text")then
count(OF.enemies.put_text(h.enemies))end
if did("entrances","paintings","exits")and h.castle~=nil and OF.util.asks(OF.shuffle,"put_back")then
count(OF.shuffle.put_back(h.castle))end
return back
end
function G.set_on(on)if on then
if G.is_on()and ae~=nil then return true end
return G.roll()end
local back=0
if ae~=nil then back=G.give_back(ae)end
ae=nil
G.forget_seed()back=back+G.undo_here()G.forget_dealt()a4(false)G.publish_view()G.layer_changed()return true,back
end
function G.toggle()return G.set_on(not G.is_on())end
function G.roll(cg)
local bM=type(cg)=="table"and cg.skipFile==true
if not OF.groups.free_here()then
return false,"a round or a run owns where everybody is standing"end
if not OF.util.is_host()then
return false,OF.lang.t("The host sets up the run.")end
if not OF.perms.can("chaos")then
return false,OF.lang.t("That is above your rank.")end
local bw=false
if ae==nil then
ae=G.capture()bw=true
end
local done,refused=0,{}for _,key in ipairs(ba)do
local bn=G.knob(key)if bn~=nil then
local choice=G.choice_row(key)if bM and(key=="stars"or key=="doors"or key=="caps")then
choice=nil
end
if choice~=nil and choice.value~=bn.choices[1].value then
ae.applied[key]=true
local ok=bn.apply(choice.value,choice)if ok then
done=done+1
else
refused[#refused+1]=bn.name
end
end
end
end
if done==0 and#refused==0 then
if bw then ae=nil end
return false,OF.lang.t("No row below is set - choose one, then tick the Randomizer.")end
a4(true)G.settle_now()G.publish_view()G.layer_changed()if#refused>0 then
return false,OF.lang.fill("@ of the run could not be set up",table.concat(refused,", "))end
OF.actionlog.by_hand(OF.util.presser(0),
OF.lang.fill("set up a seeded run: castle @, draw @",tostring(G.seed()),tostring(G.draw_seed())))return true
end
function G.forget_seed()O=nil
OF.util.store(aq..".draw","")end
function G.seed()if OF.util.asks(OF.shuffle,"seed")then return OF.shuffle.seed()end
return 0
end
function G.draw_seed()if O==nil then
local kept=tonumber(OF.util.stored(aq..".draw",""))if type(kept)=="number"and kept>0 then O=math.floor(kept)end
end
if O~=nil and O>0 then return O end
local now=(OF.util.optional("get_time",0)or 0)+math.floor(((OF.util.optional("get_global_timer",0)or 0))%100000)O=(ab(now)%9000)+1000
OF.util.store(aq..".draw",tostring(O))return O
end
function G.room_seed()if OF.util.is_host()then return G.draw_seed()end
local text=gGlobalSyncTable[G.VIEW_KEY]if type(text)~="string"then return nil end
local ch=string.match(text,"%-(%w+)$")
local seed=ch~=nil and OF.rules.from36(ch)or nil
if type(seed)~="number"or seed<=0 then return nil end
return seed
end
G.ACTION="rando"G.VIEW_KEY="ofRandoView"
function G.view_text()
local out=G.is_on()and"1"or"0"for _,ci in ipairs(G.KNOBS)do
local want,at=G.choice(ci.key),1
for index,choice in ipairs(ci.choices)do
if choice.value==want then at=index end
end
out=out..OF.rules.to36(at,1)end
return out.."-"..OF.rules.to36(G.draw_seed(),3)end
function G.publish_view()if not OF.util.is_host()then return false end
local text=G.view_text()if gGlobalSyncTable[G.VIEW_KEY]==text then return false end
OF.util.publish(G.VIEW_KEY,text)return true
end
local function bx()
local text=gGlobalSyncTable[G.VIEW_KEY]if OF.util.is_host()or type(text)~="string"or#text<1 then return nil end
return text
end
function G.view_on()if OF.util.is_host()then return G.is_on()end
local text=bx()if text==nil then return false end
return string.sub(text,1,1)=="1"end
function G.view_choice_row(key)
local text=bx()if text==nil then return G.choice_row(key)end
for index,bN in ipairs(G.KNOBS)do
if bN.key==key then
local at=OF.rules.from36(string.sub(text,index+1,index+1))or 1
return bN.choices[at]or bN.choices[1]end
end
return nil
end
function G.view_next_at(key)
local bO=G.knob(key)if bO==nil then return nil end
local cr=G.view_choice_row(key)for index,choice in ipairs(bO.choices)do
if choice==cr then
return bO.choices[index+1]~=nil and index+1 or 1
end
end
return nil
end
function G.set_at(key,index)
local cj=G.knob(key)if cj==nil or index==nil then return false,"No such setting."end
local choice=cj.choices[math.floor(index)]if choice==nil then return false,"No such setting."end
local ok,why=G.set(key,choice.value)if ok then
G.apply_live(key)if G.is_on()then G.refresh_here()end
end
return ok,why
end
function G.press(what,arg,bo)if bo==nil and not OF.perms.can("chaos")then
return false,"Your rank cannot do that.","chaos"end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
local bP,aI=tostring(what),tostring(arg or"")if what=="toggle"then
bP,aI=G.view_on()and"off"or"on",""elseif what=="cycle"then
local at=G.view_next_at(tostring(arg))if at~=nil then bP,aI="set",tostring(arg).."="..at end
end
return OF.net.host_does(G.ACTION,tonumber(arg)or 0,nil,bP..":"..aI)end
return false,"No host to ask yet - try again in a second."end
local ok,why
if what=="on"or what=="off"then
ok,why=G.set_on(what=="on")elseif what=="set"then
local key,at=string.match(tostring(arg),"^([%w_]+)=(%d+)$")ok,why=G.set_at(key,tonumber(at))elseif what=="toggle"then
ok,why=G.toggle()elseif what=="reset"then
ok,why=G.reset()if not ok then why="Every setting is already its default."end
elseif what=="cycle"then
ok,why=G.cycle(tostring(arg))else
return false,"No such press."end
G.publish_view()return ok,why
end
hook_event(HOOK_ON_MODS_LOADED,function()if not OF.util.asks(OF.net,"register_action")then return end
OF.net.register_action(G.ACTION,"chaos",function(bz,_,_,z)if not OF.util.is_host()then return false,"Only the host."end
local what,arg=string.match(tostring(z or""),"^(%a+):(.*)$")if what==nil then return false,"No such press."end
return G.press(what,arg,bz)end)end,{group="FREE"})
function G.refresh_here()G.undo_here()G.forget_dealt()if G.view_on()then G.settle_now()end
G.layer_changed()return true
end
local am=0
local ax=nil
local ad,ai=0,0
function G.resume_needed()return OF.util.is_host()and G.is_on()and ae==nil
end
function G.resume()if not G.resume_needed()then return true end
local ok=G.roll({skipFile=true})return ok==true and ae~=nil
end
hook_event(HOOK_UPDATE,function()if OF.util.is_host()and ad<6 and G.resume_needed()then
ai=ai+1
if ai>=(ad==0 and 90 or 120)then
ai=0
ad=ad+1
G.resume()end
end
if not OF.util.is_host()then
local text=gGlobalSyncTable[G.VIEW_KEY]if text~=ax then
local cs=ax~=nil and string.sub(ax,1,1)=="1"ax=text
if cs~=G.view_on()then G.forget_entries()end
G.refresh_here()end
return
end
am=am+1
if am<60 then return end
am=0
G.publish_view()end,{group="FREE"})
function G.build_page(panel)
local rows={}rows[#rows+1]=panel.label_row(OF.lang.t("Everything here is drawn by the run. Chosen settings live on their own pages."))
local on=G.view_on()
local r,g,b=255,255,255
if on then r,g,b=OF.util.gold().r,OF.util.gold().g,OF.util.gold().b end
rows[#rows+1]=panel.with_help(panel.gated_row("chaos",panel.tick(on,OF.lang.t("Randomizer")),r,g,b,function()
OF.util.report(G.press("toggle"))end),
OF.lang.t("on sets up every ticked row below; off puts all of it back"))rows[#rows+1]=panel.with_help(panel.gated_confirm_row("chaos","randoreset",
OF.lang.t("Reset this page"),200,200,200,
function()OF.util.report(G.press("reset"))end),
OF.lang.t("unticks every row here - what a run already did stays done"))
local function aS(aJ)
local choice=G.view_choice_row(aJ.key)
local key=aJ.key
local drawn=choice~=nil and choice~=aJ.choices[1]
local built=panel.gated_row("chaos",panel.tick(drawn,OF.lang.t(aJ.name)),255,255,255,function()
OF.util.report(G.press("cycle",key))end)built=panel.level_right(built,drawn,choice~=nil and OF.lang.t(choice.name)or nil)if aJ.blurb~=nil then
built=panel.with_help(built,OF.lang.t(aJ.blurb))end
rows[#rows+1]=built
if key=="castlenumbers"and drawn then
for _,line in ipairs(G.castle_numbers())do
rows[#rows+1]=panel.with_help(panel.label_row(
OF.lang.fill("@: @",OF.lang.t(line.name),OF.lang.t(line.value))),
OF.lang.t("as the lobby rules have it now"))end
end
end
local bA={}for _,aK in ipairs(G.SECTIONS)do
local mine={}for _,key in ipairs(aK.keys)do
local ck=G.knob(key)if ck~=nil then table.insert(mine,ck)end
end
if#mine>0 then
rows[#rows+1]=panel.with_help(panel.header_row(OF.lang.t(aK.name)),aK.help)for _,cl in ipairs(mine)do
bA[cl.key]=true
aS(cl)end
end
end
local rest={}for _,cm in ipairs(G.KNOBS)do
if not bA[cm.key]then table.insert(rest,cm)end
end
if#rest>0 then
rows[#rows+1]=panel.header_row(OF.lang.t("Everything else"))for _,cB in ipairs(rest)do aS(cB)end
end
if OF.util.is_host()and OF.util.asks(OF.shuffle,"spoiler")and OF.shuffle.is_on()then
rows[#rows+1]=panel.header_row(OF.lang.t("Behind the paintings"))rows[#rows+1]=panel.with_help(panel.row(panel.tick(G.spoiling,OF.lang.t("Show where every entrance leads")),255,255,255,function()G.spoiling=not G.spoiling end),
OF.lang.t("only on your screen - the lobby is not told"))if G.spoiling then
for _,line in ipairs(OF.shuffle.spoiler())do
rows[#rows+1]=panel.label_row(OF.lang.fill("@ - @",
OF.lang.t(line.from),OF.lang.t(line.to)))end
end
end
rows[#rows+1]=panel.back_row("fun")return rows
end
G.spoiling=false
function G.chat(cE)
local text=string.lower(tostring(cE or""))
local bB=(text=="start"or text=="go"or text=="roll")
local bf=(text=="off"or text=="stop")if bB or bf then
if bB and G.view_on()then
return true,OF.lang.t("The run is already on.")end
if bf and not G.view_on()then
return true,OF.lang.t("The run is not on.")end
OF.util.report(G.press("toggle"))return true
end
return true,OF.lang.t("Say 'start' or 'off'.")end
hook_chat_command("rando","- set up the run on the Randomizer page with 'start', put it all back with 'off'",
function(cF)return G.chat(cF)end)
local aE=150
local function aD(cn,x,z)
local y=OF.util.optional("find_floor_height",nil,x,cn.oPosY+100,z)if type(y)~="number"then return false end
local bottom=-11000
if gLevelValues~=nil and type(gLevelValues.floorLowerLimit)=="number"then
bottom=gLevelValues.floorLowerLimit
end
return y>bottom+1 and math.abs(y-cn.oPosY)<=aE
end
local ao={[1]={{y=512,z=-1074,walk=1},{y=-1074,z=922,walk=-1}},[2]={{y=512,z=3021,walk=-1}},[3]={{y=-1074,z=922,walk=1}},}G.CASTLE_DOORWAYS=ao
local function bb(bQ)
local cC=gNetworkPlayers[0]if cC==nil or LEVEL_CASTLE==nil or cC.currLevelNum~=LEVEL_CASTLE then
return nil
end
local list=ao[cC.currAreaIndex]if list==nil then return nil end
if math.abs((bQ.oPosX or 0)+1023)>200 then return nil end
for _,one in ipairs(list)do
if math.abs((bQ.oPosY or 0)-one.y)<60
and math.abs((bQ.oPosZ or 0)-one.z)<60 then
return one.walk
end
end
return nil
end
function G.door_side(m)if m==nil or m.playerIndex~=0 then return false end
if ACT_WARP_DOOR_SPAWN==nil or m.action~=ACT_WARP_DOOR_SPAWN then return false end
if(m.actionState or 0)~=0 then return false end
local a5=G.view_choice_row("doorways")if not G.view_on()or a5==nil or a5.value=="keep"then return false end
if G.stands_down()then return false end
local aj=m.usedObj
if aj==nil or m.pos==nil then return false end
local walk=bb(aj)if walk~=nil then
if(m.pos.z-aj.oPosZ)*walk>0 then return false end
m.pos.x=aj.oPosX
m.pos.z=aj.oPosZ+300*walk
m.faceAngle.y=(walk>0)and 0 or-32768
local yaw=aj.oMoveAngleYaw or aj.oFaceAngleYaw or 0
local ct=math.cos(yaw*math.pi/32768)*walk>0
local arg=m.actionArg or 0
m.actionArg=arg-(arg%4)+(ct and 1 or 2)return true
end
if aD(aj,m.pos.x,m.pos.z)then return false end
local ox,oz=2*aj.oPosX-m.pos.x,2*aj.oPosZ-m.pos.z
if not aD(aj,ox,oz)then return false end
m.pos.x,m.pos.z=ox,oz
local yaw=(m.faceAngle.y or 0)+0x8000
if yaw>32767 then yaw=yaw-65536 end
m.faceAngle.y=yaw
local arg=m.actionArg or 0
if arg%2==1 then m.actionArg=arg-1 else m.actionArg=arg+1 end
return true
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,G.door_side,{group="FREE",seat=OF.LOCAL_MARIO})
local ap=0
local aV=20
hook_event(HOOK_ON_LEVEL_INIT,function()ap=aV
aw=nil
aA=nil
aB=nil
aC=nil
G.forget_here()G.count_entry(aL())if G.draws_every_entry()then G.layer_changed()end
end,{group="FREE"})hook_event(HOOK_UPDATE,function()G.watch_entries()G.entry_tick()end,{group="FREE"})
function G.draws_every_entry()if not G.view_on()then return false end
for _,cD in ipairs(G.KNOBS)do
local row=G.view_choice_row(cD.key)if row~=nil and row.value=="entry"then return true end
end
return false
end
function G.settle_now()ap=1
end
function G.forget_dealt()aw=nil
aA=nil
aB=nil
aC=nil
end
function G.stands_down()return not OF.groups.free_here()end
local aT=false
function G.round_edge()
local now=G.stands_down()if now==aT then return false end
aT=now
if now then
G.undo_here()G.forget_dealt()else
G.settle_now()end
return true
end
hook_event(HOOK_UPDATE,function()G.round_edge()if ap<=0 then return end
ap=ap-1
if ap>0 then return end
if not G.view_on()then return end
if G.stands_down()then return end
local level,area=here()if level==nil then return end
local tag=tostring(level)..":"..tostring(area)
local choice=G.view_choice_row("world")if choice~=nil and choice.value~="keep"and aw~=tag then
G.place_here(choice.stars,choice.coins)end
local a6=G.view_choice_row("doorways")if a6~=nil and a6.value~="keep"and aA~=tag then
G.shuffle_doors_here()end
local bX=G.view_choice_row("pipes")if bX~=nil and bX.value~="keep"and aB~=tag then
G.shuffle_pipes_here()end
local bY=G.view_choice_row("boxes")if bY~=nil and bY.value~="keep"and aC~=tag then
G.shuffle_boxes_here()end
end)
function G.ready()return true
end
