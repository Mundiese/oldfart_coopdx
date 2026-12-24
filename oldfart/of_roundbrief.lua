OF=OF or{}
OF.roundbrief=OF.roundbrief or{}
local brief=OF.roundbrief
brief.EVERY=15
brief.MOST=30
local J=15
local G=nil
local written=nil
local frames=0
local function T()
local mod=OF.own_mod~=nil and OF.own_mod()or nil
if mod==nil then return nil end
return mod.index
end
local function ad(text)if#text<=brief.MOST then return text end
return string.sub(text,1,brief.MOST-3).."..."end
local function ap(seconds)seconds=math.max(0,math.floor(seconds))
local ab=math.floor(seconds/60)
local rest=seconds-ab*60
return string.format("%.0f:%s%.0f",ab,rest<10 and"0"or"",rest)end
function brief.act_line()
local modes=OF.gamemodes
if modes==nil then return""end
if modes.state~=nil and modes.COUNTDOWN~=nil
and modes.state()==modes.COUNTDOWN then
return"about to start"end
local parts={}
local role=modes.my_role~=nil and modes.my_role()or""if role~=""and role~=modes.WAITING then table.insert(parts,role)end
local left=modes.time_left~=nil and modes.time_left()or nil
if left~=nil then table.insert(parts,ap(left).." left")end
if#parts==0 then return"the round is on"end
return ad(table.concat(parts," - "))end
local function N()
local ay=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local course=ay~=nil and ay.currCourseNum or nil
if type(course)~="number"then return nil end
if course<1 or course>(COURSE_MAX or 25)then return nil end
return course
end
function brief.wanted()
local modes=OF.gamemodes
if modes==nil or modes.is_running==nil or not modes.is_running()then
return brief.chosen_wanted()end
if not(OF.groups.plays(0))then
return brief.chosen_wanted()end
local mode=modes.current~=nil and modes.current()or nil
if mode==nil or type(mode.name)~="string"then return nil end
local course=N()if course==nil then return nil end
return course,ad(mode.name),brief.act_line()end
brief.CHOSEN_WAIT=30*30
brief.chosen=nil
function brief.choose(level,course,star,name)if type(level)~="number"or type(course)~="number"or course<1 or course>J then
brief.chosen=nil
return false
end
if type(name)~="string"or name==""then name=brief.star_name(course,star)end
if type(name)~="string"or name==""then
brief.chosen=nil
return false
end
brief.chosen={level=level,course=course,star=star,name=ad(name),arrived=false,frame=get_global_timer~=nil and get_global_timer()or 0}return true
end
local function aa(text)
local out,ae={},false
for i=1,#text do
local b=string.byte(text,i)if b>=65 and b<=90 then
if ae then b=b+32 else ae=true end
elseif b<48 and b~=39 then
ae=false
end
out[i]=string.char(b)end
return table.concat(out)end
function brief.star_name(course,star)
local kept=brief.original_star(course,star)if kept~=nil then return aa(kept)end
if get_star_name==nil then return nil end
local ok,name=pcall(get_star_name,course,star)if ok and type(name)=="string"then return name end
return nil
end
function brief.chosen_star()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local course=N()if np==nil or course==nil or course>J then return nil end
local groups=OF.groups
if groups~=nil and groups.mine~=nil and groups.mine()==groups.RUN then
local ag=groups.content_act~=nil and groups.content_act(np.currActNum,np.currLevelNum)or nil
if type(ag)=="number"and ag>=1 and ag<=6 then return ag end
return nil
end
local c=brief.chosen
if c==nil or np.currLevelNum~=c.level or course~=c.course then return nil end
return tonumber(c.star)end
function brief.chosen_wanted()
local aq=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local course=N()if aq==nil then return nil end
local groups=OF.groups
if groups~=nil and groups.mine~=nil and groups.mine()==groups.RUN then
brief.chosen=nil
if course==nil or course>J or groups.content_act==nil then return nil end
local ah=groups.content_act(aq.currActNum,aq.currLevelNum)if type(ah)~="number"or ah<1 or ah>6 then return nil end
local name=brief.star_name(course,ah)if type(name)~="string"or name==""then return nil end
return course,nil,ad(name)end
local c=brief.chosen
if c==nil then return nil end
if aq.currLevelNum~=c.level or course~=c.course then
local now=get_global_timer~=nil and get_global_timer()or 0
if c.arrived or now-c.frame>brief.CHOSEN_WAIT then brief.chosen=nil end
return nil
end
c.arrived=true
return course,nil,c.name
end
local O={course={},act={}}brief.foreign=O
local function U(aj,ai,R,...)
local X=OF.util.optional
local name=X(aj,nil,...)
local owner=X(ai,-1,...)
local ak=T()if type(owner)=="number"and owner>=0 and owner~=ak and type(name)=="string"then
O[R.kind][R.key]={name=name,owner=owner}elseif owner==ak and O[R.kind][R.key]~=nil then
local was=O[R.kind][R.key]return was.name,was.owner
end
return name,owner
end
function brief.original_course(course)
local was=O.course[course]return was~=nil and was.name or nil
end
local function keep(course)
local name,owner=U("smlua_text_utils_course_name_get","smlua_text_utils_course_name_mod_index",{kind="course",key=course},course)G={course=course,name=name,owner=owner,acts={},withActs=course<=J,courseWritten=false,}if not G.withActs then return end
for al=1,6 do
local an,aA=U("smlua_text_utils_act_name_get","smlua_text_utils_act_name_mod_index",{kind="act",key=course*8+al},course,al)G.acts[al]={name=an,owner=aA}end
end
local function P(owner,name,write,av,...)
local ax=T()if type(owner)=="number"and owner>=0 and owner~=ax
and type(name)=="string"then
local am={...}table.insert(am,name)
OF.util.optional(write,nil,table.unpack(am))else
OF.util.optional(av,nil,...)end
end
function brief.hand_back()if G==nil then return false end
local course=G.course
if G.courseWritten then
P(G.owner,G.name,"smlua_text_utils_course_name_replace","smlua_text_utils_course_name_reset",course)end
for aw=1,G.withActs and 6 or 0 do
local kept=G.acts[aw]P(kept.owner,kept.name,"smlua_text_utils_act_name_replace","smlua_text_utils_act_name_reset",course,aw)end
G,written=nil,nil
return true
end
local function write(course,name,ao)if G==nil then keep(course)end
if name~=nil and(written==nil or written.name~=name)then
OF.util.optional("smlua_text_utils_course_name_replace",nil,course,name)G.courseWritten=true
elseif name==nil and G.courseWritten then
P(G.owner,G.name,"smlua_text_utils_course_name_replace","smlua_text_utils_course_name_reset",course)G.courseWritten=false
end
if G.withActs and(written==nil or written.act~=ao)then
for n=1,6 do
OF.util.optional("smlua_text_utils_act_name_replace",nil,course,n,ao)end
end
written={course=course,name=name,act=ao}end
function brief.update()
local course,name,az=brief.wanted()if course==nil then
brief.hand_back()return
end
if G~=nil and G.course~=course then brief.hand_back()end
write(course,name,az)end
function brief.watch()frames=frames+1
if frames<brief.EVERY then return end
frames=0
brief.update()end
function brief.original_star(course,star)if G==nil or G.course~=course or not G.withActs then return nil end
local kept=G.acts[star]if kept==nil or type(kept.name)~="string"or kept.name==""then return nil end
return kept.name
end
hook_event(HOOK_UPDATE,function()brief.watch()end)
