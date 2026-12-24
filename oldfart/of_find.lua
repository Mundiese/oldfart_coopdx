OF=OF or{}
OF.find=OF.find or{}
local find=OF.find
find.SHOWN=12
find.KEPT=6
find.STALE=900
local aB="of_find"
local aL=900
find.ALIASES={["knockback"]="kb shove push punch bump hit force melee",["players touch"]="collide collision solid ghost clip pass pvp fight fighting attack damage friendly fire",["name tag"]="nametag label name over head",["bubble"]="death die respawn",["moon"]="fly flight jump cheat",["speed"]="fast slow quick run",["ban"]="block remove out",["kick"]="boot remove out disconnect",["disconnect"]="kick boot eject remove out throw drop",["emote"]="dance taunt gesture pose celebrate",["god mode"]="invincible invulnerable immortal untouchable",["invisible"]="invisibility hidden hide unseen",["field of view"]="zoom fov camera distance view far near fisheye wide lens",["moves"]="controls editor",["reset everything"]="vanilla default undo revert restore normal start over fresh",["reset every cheat"]="cheats reset cheats",["reset hats, costumes, rides and doorways"]="players and fun reset players",["take down every enemy placed"]="enemy spawner reset spawner",["take down every level's build"]="reset forge",["reset one page"]="one feature reset feature",["gather"]="summon bring call fetch pull everyone here",["mute"]="silence quiet shut gag chat",["jail"]="prison cell timeout punish",["rank"]="role tier permission trust admin vip promote",["permission"]="rank role allow deny gate",["spectate"]="watch follow camera observe",["waypoint"]="bookmark place saved spot warp",["doorway"]="portal gate link pair entrance exit walk through door",["blast"]="explosive explode explosion boom punch kick fist",["weapon"]="sniper rifle gun guns pistol shotgun smg lmg wonder zombies shoot",["travel"]="warp teleport tp send move go level course",["level"]="map course stage world warp",["arena"]="map room stage battle field",["sweep"]="clear clean wipe empty remove delete purge npc",["costume"]="skin model character dress look face",["notices"]="theme colour color palette style accent welcome arrive arrival join joins leave",["music"]="song track sound audio tune",["star"]="power star collect shine",["coin"]="money cash currency",["round"]="match game queue plan",["game mode"]="minigame party",["seek"]="seekers hunt hunter finder",["hider"]="caught catch tagged hiding headstart",["circle"]="chairs seats musical",["lives"]="stock",["call pace"]="tighten faster quicker",["round ends when"]="runners home finish",["fuse"]="bomb explode countdown",["grapple"]="hook chain claw rope",["suction jar"]="gust vacuum hoover",["capture the flag"]="ctf",["king of the hill"]="koth",["win the round"]="target goal limit score",["modifier"]="mutator chaos rule twist",["powerup"]="item cap pickup buff",["vote"]="poll ballot ask room choose",["shortcut"]="favourite favorite quick recent often",["hide"]="invisible vanish cloak",["size"]="scale big small giant tiny",["timer"]="clock countdown stopwatch time",["sound"]="audio volume noise music",["entrances lead"]="shuffle randomize randomise randomizer scramble ".."castle painting paintings seed entrance rearrange",["one death"]="linked chained shared sharing",["everybody"]="everyone",["mark"]="marker markers label labels",["lobby"]="room",}find.PAGE_ALIASES={rules="settings server options lobby pvp fighting",perms="rank role admin trust permission promote demote",order="moderation admin discipline punish away afk idle gone automatic actions what the mod does on its own stuck",filter="censor swear profanity language words blocked",record="stats statistics history seen joined played record",client="personal me myself own local",practice="checkpoint savepoint training",controls="buttons pad input binding key rapid repeat autofire turbo",moves="moveset custom input body speed momentum how everybody moves",travel="warp teleport level map course go",quick="favourite favorite recent shortcut often",find="search look up where",chance="dice luck surprise twist",rando="random randomize randomise randomizer shuffle scramble seed ".."run setup roll draw session evening plan schedule night",active="on enabled running switched what is active",chatlog="chat said history messages",together="pact share health bar together rope tie carry pair partner",actionlog="audit who did what history moderation",room="lobby rules settings changes silly toys extras play fun",["roommods"]="what else is loaded",save="file star editor progress",shapes="appearance avatar shape shapes look drawn silhouette ".."nametag name tag flat paper stretched",doto="punish action do zap crowd control powerup mischief",world="gravity scale size flip stretch squash ".."bigger smaller wide tall deep world physics ".."swap upside down ceiling wall walls walk on walls ".."sideways turn the world twist",enemies="goomba koopa bobomb monster mob behaviour behavior respawn ".."aggro course difficulty dress",harsh="hard difficulty challenge punishing lava coins damage camera shake horizon jank ".."hardcore permadeath",doorways="portal portals gun shoot link pair teleport opening ".."warp door momentum",}find.entries=nil
find.builtAt=nil
find.builtFor=nil
find.builds=0
find.word=nil
find.results=nil
find.recent=find.recent or{}find.cameFrom=nil
local ak=false
local al=false
local a5=false
local function aD()if a5 then return end
a5=true
find.load()end
function find.remember_word(word)word=tostring(word or"")if word==""then return end
aD()for index,had in ipairs(find.recent)do
if had==word then table.remove(find.recent,index)break end
end
table.insert(find.recent,1,word)while#find.recent>find.KEPT do
table.remove(find.recent,#find.recent)end
find.save()end
function find.forget_words()find.recent={}find.save()return true
end
function find.save()
local text=""for _,word in ipairs(find.recent)do
local record=#word.." "..word
if#text+#record>aL then break end
text=text..record
end
OF.util.store(aB,text)end
function find.load()find.recent={}if OF.store.load==nil then return end
local text=OF.store.load(aB,"")if text==nil or text==""then return end
local at=1
while at<=#text do
local length,after=string.match(text,"^(%d+) ()",at)if length==nil then break end
length=tonumber(length)
local word=string.sub(text,after,after+length-1)if#word<length then break end
table.insert(find.recent,word)at=after+length
end
end
local function stamp()
local players=0
if OF.util.asks(OF.util,"connected_players")then
players=#OF.util.connected_players()end
local level,area=0,0
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me~=nil then
level=me.currLevelNum or 0
area=me.currAreaIndex or 0
end
local tier=0
if OF.util.asks(OF.perms,"my_tier")then tier=OF.perms.my_tier()or 0 end
local aU=0
if OF.panel~=nil and type(OF.panel.PAGES)=="table"then
for _ in pairs(OF.panel.PAGES)do aU=aU+1 end
end
return table.concat({tostring(players),tostring(level),tostring(area),tostring(tier),tostring(aU),tostring(gGlobalSyncTable~=nil and gGlobalSyncTable.ofGmState or""),tostring(gGlobalSyncTable~=nil and gGlobalSyncTable.ofGmMode or""),},"/")end
find.SKIP_ROWS={chatlog=true,actionlog=true,reports=true,search=true,quick=true,find=true,active=true,}
function find.value_of(built)if built==nil then return nil end
local text=OF.util.plain(tostring(built.text or""))
local tick=string.match(text,"^%[([xX%s%-])%]")if tick=="x"or tick=="X"then return OF.lang.t("on")end
if tick==" "then return OF.lang.t("off")end
if tick=="-"then return OF.lang.t("some")end
local value=string.match(text,"^.-: (.*)$")if value~=nil and value~=""then return value end
local aV=built.right
if aV~=nil and aV~=""then return OF.util.plain(tostring(aV))end
return nil
end
local aM={"","s","es","d","ed","n","ing"}
local function X(aW,bD)
local at=1
while true do
local from,to=string.find(aW,bD,at,true)if from==nil then return false end
local before=from>1 and string.sub(aW,from-1,from-1)or""if string.find(before,"%w")==nil then
local rest=string.match(string.sub(aW,to+1),"^%w*")for _,cg in ipairs(aM)do
if rest==cg then return true end
end
end
at=from+1
end
end
find.alias_reaches=X
local function J(page,aX)
local ap=find.PAGE_ALIASES[page]or""for bE,bR in pairs(find.ALIASES)do
if X(aX,bE)then
ap=ap.." "..bR
end
end
local am=string.gsub(aX,"[%s%p]","")if am~=""and am~=aX then
ap=ap.." "..am
end
return string.lower(ap)end
local bS=48
local function aP(steps,keep)
local parts={}for _,step in ipairs(steps)do
if step~=""and parts[#parts]~=step then
table.insert(parts,step)end
end
while keep~=nil and#parts>keep do table.remove(parts,1)end
return table.concat(parts," / ")end
local function P(aE,heading,bT)return aP({#aE>0 and aE[#aE]or"",bT or"",heading or""},2)end
local function U(bF,heading,bU)
local steps={}for _,bV in ipairs(bF)do table.insert(steps,bV)end
table.insert(steps,bU or"")table.insert(steps,heading or"")return aP(steps)end
function find.row_name(built)if built==nil then return nil,nil end
local aF=OF.panel.stable_key(built)
local name=aF~=nil
and string.match(aF,"^%s*(.-)%s*$")or nil
if built.key~=nil and built.key~=""then
local text=OF.util.plain(tostring(built.text or""))text=string.gsub(text,"^%[[xX%s%-]%]%s*","")
local bg=string.match(text,"^(.-): ")if bg~=nil and bg~=""then text=bg end
if text~=""then name=text end
end
return name,aF
end
find.EXCLUDED={heading="a section title - what is under it is the destination",exit="the Back row",page="the whole page's rows are events, or copies of rows that live ".."elsewhere - see find.SKIP_ROWS",unnamed="a spacer - a row with no text at all",unpicked="a page that reads a selection, drawn with none - its rows are ".."indexed under each selection instead",prose="a sentence the cursor cannot rest on - the page explaining ".."itself rather than a row to land on",twice="a second row on this page under a name already indexed",grid="a grid row - each of its cells is indexed by its own name, and ".."the jump lands on the row with the cell picked (find.cells_of)",}
local function refusal(built)return built.hostOnly==true or built.needs~=nil
end
function find.why_skipped(aQ,built,taken,ci)if built==nil then return"unnamed",nil end
if find.SKIP_ROWS[aQ]then return"page",nil end
if built.shortcut==true then return"page",nil end
if ci==nil and OF.panel~=nil and OF.panel.PAGES~=nil
and find.selections_of(OF.panel.PAGES[aQ])~=nil then
return"unpicked",nil
end
if built.heading then return"heading",nil end
if built.exit==true then return"exit",nil end
if built.grid~=nil then return"grid",nil end
local name=find.row_name(built)if name==nil or name==""then return"unnamed",nil end
if#name>bS and built.action==nil and not refusal(built)then
return"prose",name
end
if taken~=nil and taken[name]==true then return"twice",name end
return nil,name
end
local function aG(b6)
local sweep=b6~=nil and b6.selections or nil
if type(sweep)~="table"then return nil end
if type(sweep.held)~="function"or type(sweep.pick)~="function"or type(sweep.list)~="function"then
return nil
end
return sweep
end
find.selections_of=aG
find.AIMLESS={aim="who a press on Do something to them goes to - it moves the ".."aim line, the boxes and the rank, and never a row's name",levelMode="who a destination is for - it moves the aim line and not the ".."list under it",pickMode="who the ticked page is acting for - the aim line again, and ".."not the rows",banLength="how long the next ban runs - it writes the length into the ".."ban row's label, which is why that row carries a key",modReason="what a ban says on the tin - a right-hand column, never a ".."row's name",opacity="how see-through the panel is drawn - a number in a column ".."on one page",confirm="a press half made - both the open and the close clear it, so ".."no index is built over one",permRankView="which rank the ladder page is showing - every stop lists ".."the same permissions, only the headers and the right column move",gateMemo="a cache of the gate answers for one build - a row asks the ".."same rank chain without it and reads the same",}
function find.selection_name(sweep,b7)if sweep==nil or b7==nil then return nil end
if type(sweep.name)~="function"then return nil end
local ok,got=pcall(sweep.name,b7)if not ok or got==nil then return nil end
got=string.match(OF.util.plain(tostring(got)),"^%s*(.-)%s*$")if got==""then return nil end
return got
end
function find.cells_of(built)
local out={}if built==nil or built.grid==nil then return out end
local a6=OF.panel.stable_key(built)if a6==nil then return out end
for col,bG in ipairs(built.grid.cells)do
local name=string.match(OF.util.plain(tostring(bG.name or"")),"^%s*(.-)%s*$")if name~=nil and name~=""then
out[#out+1]={name=name,key=a6.."#cell"..tostring(col),pressable=bG.action~=nil and built.action~=nil}end
end
return out
end
local function aY(out,key,aR)
local G=OF.panel.trail(key)
local title=OF.lang.t(aR.title)table.insert(out,{kind="page",page=key,name=title,lname=string.lower(title),value=nil,where=table.concat(G," / "),trail=table.concat(G," / "),words=J(key,string.lower(title)),pressable=true,prose=false,})if type(aR.findAlso)=="function"then
local ok,names=pcall(aR.findAlso)if ok and type(names)=="table"then
for _,bW in ipairs(names)do
local name=OF.lang.t(tostring(bW))table.insert(out,{kind="page",page=key,name=name,lname=string.lower(name),value=nil,where=table.concat(G," / "),trail=table.concat(G," / "),words=J(key,string.lower(name)),pressable=true,prose=false,})end
end
end
if find.SKIP_ROWS[key]then return end
if aR.build==nil then return end
local found,order={},{}
local sweep=aG(aR)
local function aS(a7)
local bu,bw=OF.panel.page,OF.panel.rows
local ok,rows=pcall(aR.build)
OF.panel.page,OF.panel.rows=bu,bw
if not ok or type(rows)~="table"then return end
local ag=find.selection_name(sweep,a7)
local heading=nil
for _,built in ipairs(rows)do
if built.heading then
heading=OF.util.plain(tostring(built.text or""))elseif built.grid~=nil then
for _,aH in ipairs(find.cells_of(built))do
if found[aH.name]==nil then
found[aH.name]={key=aH.key,value=nil,where=P(G,heading,ag),trail=U(G,heading,ag),pressable=aH.pressable,prose=false,sel=a7,heading=heading,}table.insert(order,aH.name)end
end
else
local why,name=find.why_skipped(key,built,nil,a7)if why==nil then
local at=found[name]if at==nil then
local _,bH=find.row_name(built)found[name]={key=bH,value=find.value_of(built),where=P(G,heading,ag),trail=U(G,heading,ag),pressable=built.action~=nil,prose=built.action==nil and built.walk~=true
and not refusal(built),sel=a7,heading=heading,}table.insert(order,name)end
end
if type(built.pop)=="table"then
for _,it in ipairs(built.pop)do
local aa,bX=find.row_name(it)if aa~=nil and aa~=""and found[aa]==nil then
found[aa]={key=bX,value=nil,where=P(G,heading,ag),trail=U(G,heading,ag),pressable=it.action~=nil,prose=false,sel=a7,heading=heading,}table.insert(order,aa)end
end
end
end
end
end
if sweep~=nil then
local bI,was=pcall(sweep.held)
local bJ,list=pcall(sweep.list)if bJ and type(list)=="table"then
for _,b8 in ipairs(list)do
if pcall(sweep.pick,b8)then aS(b8)end
end
end
if bI then pcall(sweep.pick,was)end
else
aS(nil)end
for _,name in ipairs(order)do
local at=found[name]
local bk=string.lower(name)table.insert(out,{kind="row",page=key,key=at.key,sel=at.sel,name=name,lname=bk,value=at.value,where=at.where,trail=at.trail,words=J(key,bk),pressable=at.pressable,prose=at.prose,heading=at.heading,})end
end
function find.index()if not OF.util.asks(OF.panel,"trail")or type(OF.panel.PAGES)~="table"then
return{}end
local now=OF.util.optional("get_global_timer",0)or 0
local mark=stamp()
local bY=find.entries~=nil
and find.builtFor==mark
and find.builtAt~=nil
and now>=find.builtAt
and(now-find.builtAt)<find.STALE
if bY then return find.entries end
if ak then return find.entries or{}end
ak=true
find.builds=find.builds+1
local out={}for key,cj in pairs(OF.panel.PAGES)do
if key~="main"then
local ok=pcall(aY,out,key,cj)if not ok then
out=out
end
end
end
ak=false
find.entries=out
find.builtAt=now
find.builtFor=mark
return out
end
function find.forget_index()find.entries=nil
find.builtAt=nil
find.builtFor=nil
return true
end
local R=4
local a8=7
local function aq(word)if#word<R then return 0 end
if#word<a8 then return 1 end
return 2
end
local function ao(a,b,bl)if a==b then return 0 end
local la,lb=#a,#b
if la>lb then a,b,la,lb=b,a,lb,la end
if lb-la>bl then return bl+1 end
local aI={}for j=0,lb do aI[j]=j end
for i=1,la do
local bK={[0]=i}
local best=i
local cn=string.byte(a,i)for j=1,lb do
local step=aI[j-1]if cn~=string.byte(b,j)then step=step+1 end
local up=aI[j]+1
if up<step then step=up end
local left=bK[j-1]+1
if left<step then step=left end
bK[j]=step
if step<best then best=step end
end
if best>bl then return bl+1 end
aI=bK
end
return aI[lb]end
local function aN(entry,word)
local a9=aq(word)if a9==0 then return 0 end
local best=0
for had in string.gmatch(entry.lname,"[%w]+")do
if#had>=R then
local b9=ao(word,had,a9)if b9<=a9 then
local got=30-8*b9
if got>best then best=got end
end
end
end
if entry.words~=nil and entry.words~=""then
for had in string.gmatch(entry.words,"[%w]+")do
if#had>=R then
local ca=ao(word,had,a9)if ca<=a9 then
local got=20-8*ca
if got>best then best=got end
end
end
end
end
return best
end
OF.find_word_gap=ao
local function aZ(entry,word,bZ)
local best=0
local name=entry.lname
if name==word then
best=100
elseif string.sub(name,1,#word)==word then
best=70
elseif string.find(name,"%f[%w]"..word:gsub("(%W)","%%%1"))~=nil then
best=55
elseif string.find(name,word,1,true)~=nil then
best=35
end
if best<60 and entry.words~=""then
for bn in string.gmatch(entry.words,"%S+")do
if bn==word then
local bo=entry.kind=="page"and 66 or 60
if best<bo then best=bo end
elseif string.sub(bn,1,#word)==word then
if best<45 then best=45 end
end
end
end
if best==0 and string.find(string.lower(entry.where),word,1,true)~=nil then
best=12
end
if best==0 and bZ then best=aN(entry,word)end
if best>0 and entry.kind=="page"then best=best+5 end
return best
end
local aC=3
local function aO(entry,a_,all,whole,b_)
local total=0
for _,word in ipairs(a_)do
local got=aZ(entry,word,b_)if got==0 and all then return 0 end
total=total+got
end
if#a_>1 and whole~=nil and entry.lname==whole then
local exact=(entry.kind=="page"and 105 or 100)*#a_
if exact>total then total=exact end
end
if total>0 and entry.prose==true then
total=math.floor(total/aC)end
return total
end
function find.words_of(b0)
local bp={}for word in string.gmatch(string.lower(tostring(b0 or"")),"%S+")do
table.insert(bp,word)end
return bp
end
function find.match(b1)
local a0=find.words_of(b1)if#a0==0 then return{}end
local bx=find.index()
local out={}
local whole=table.concat(a0," ")
local guessed=false
for _,pass in ipairs({{true,false},{false,false},{true,true},{false,true}})do
out={}for _,entry in ipairs(bx)do
local score=aO(entry,a0,pass[1],whole,pass[2])if score>0 then
table.insert(out,{entry=entry,score=score})end
end
if#out>0 then
guessed=pass[2]break
end
end
table.sort(out,function(a,b)if a.score~=b.score then return a.score>b.score end
if(a.entry.kind=="page")~=(b.entry.kind=="page")then
return a.entry.kind=="page"end
if#a.entry.lname~=#b.entry.lname then
return#a.entry.lname<#b.entry.lname
end
if a.entry.lname~=b.entry.lname then
return a.entry.lname<b.entry.lname
end
return tostring(a.entry.page)<tostring(b.entry.page)end)
local ba={}for _,ch in ipairs(out)do table.insert(ba,ch.entry)end
return ba,guessed
end
local function bz(page)
local tab=OF.panel.tab_of(page)for _,entry in ipairs(OF.panel.TABS or{})do
if entry.key==tab then return entry.page end
end
return"players"end
function find.open_with(b2)if not find.open()then return false end
find.run(b2)return true
end
function find.open()if not OF.util.asks(OF.panel,"go")then return false end
local cb=OF.panel.PAGES~=nil and OF.panel.PAGES.find or nil
if cb==nil then return false end
local from=OF.panel.page
if from~=nil and from~="find"and OF.panel.PAGES[from]~=nil then
if#OF.panel.trail(from)>2 then from=bz(from)end
find.cameFrom=from
cb.up=from
end
OF.panel.go("find")return true
end
local function ab(key)return(string.gsub(tostring(key),"%(%d+[^()]*%)","()"))end
find.countless=ab
local function ad(key)
local bh=string.match(tostring(key),"^(.-)%s%s+%S")if bh==nil or bh==""then return nil end
return bh
end
find.valueless=ad
function find.section_of(rows,at)if type(rows)~="table"then return nil end
for index=at,1,-1 do
local built=rows[index]if type(built)=="table"and built.heading==true then
local ax=OF.panel.heading_of(built)if ax==nil then ax=tostring(built.text or"")end
ax=OF.util.plain(ax)if ax==""then return nil end
return ax
end
end
return nil
end
function find.row_at(rows,key,heading)if type(rows)~="table"or key==nil or key==""then return nil end
if heading~=nil then heading=OF.util.plain(tostring(heading))end
local first,mine=nil,nil
for index,built in ipairs(rows)do
if not built.heading and built.exit~=true
and OF.panel.stable_key(built)==key then
if first==nil then first=index end
if heading~=nil and mine==nil
and find.section_of(rows,index)==heading then
mine=index
end
end
end
if mine~=nil then return mine end
if first~=nil then return first end
local want=ab(key)if want~=key then
for index,built in ipairs(rows)do
if not built.heading and built.exit~=true then
local had=OF.panel.stable_key(built)if had~=nil and ab(had)==want then return index end
end
end
end
local bL=ad(key)if bL~=nil then
local only,hits=nil,0
for index,built in ipairs(rows)do
if not built.heading and built.exit~=true then
local had=OF.panel.stable_key(built)if had~=nil and ad(had)==bL then
hits=hits+1
only=index
end
end
end
if hits==1 then return only end
end
local best,at=nil,nil
for index,built in ipairs(rows)do
local b3=built.action==nil and built.altAction==nil
and built.slider==nil
and(built.right==nil or built.right=="")if b3 and not built.heading and built.exit~=true then
local had=OF.panel.stable_key(built)if had~=nil and#had>0 and#had<#key
and string.sub(key,1,#had)==had
and(best==nil or#had>#best)then
best,at=had,index
end
end
end
return at
end
local function av(rows,at)if type(OF.panel.is_stop)~="function"then return at end
if OF.panel.is_stop(rows[at])then return at end
for index=at-1,1,-1 do
local built=rows[index]if built.heading then
if OF.panel.is_stop(built)then return index end
return at
end
if built.exit~=true and OF.panel.is_stop(built)then return index end
end
return at
end
find.resting_at=av
find.GONE="That row has gone since you searched - this is its page."find.gone=nil
find.landed=nil
local function a1(rows)if OF.util.asks(OF.panel,"first_stop")then
return OF.panel.first_stop(rows)end
for index,built in ipairs(rows or{})do
if OF.panel.is_stop(built)then return index end
end
return nil
end
local function bi(key)find.gone=key
if OF.util.asks(OF.notify,"show")then
OF.notify.show(find.GONE,"warn")end
end
local function ay(sweep,cc,key)
local bM,was=pcall(sweep.held)
local bN,list=pcall(sweep.list)
local only,hits=nil,0
if bN and type(list)=="table"and cc.build~=nil then
for _,cd in ipairs(list)do
if pcall(sweep.pick,cd)then
local bA,bB=OF.panel.page,OF.panel.rows
local ok,rows=pcall(cc.build)
OF.panel.page,OF.panel.rows=bA,bB
if ok and type(rows)=="table"and find.row_at(rows,key)~=nil then
hits=hits+1
only=cd
end
end
end
end
if bM then pcall(sweep.pick,was)end
if hits==1 then return only end
return nil
end
function find.jump(page,key,bb,heading)if not OF.util.asks(OF.panel,"go")then return false end
if OF.panel.PAGES==nil or OF.panel.PAGES[page]==nil then return false end
if OF.util.asks(OF.panel,"page_is_open")and not OF.panel.page_is_open(page)then
OF.notify.show("That part of the menu is closed until the round ends","warn",4)return false
end
find.gone=nil
local sweep=find.selections_of(OF.panel.PAGES[page])if sweep~=nil and bb==nil and key~=nil and key~=""then
bb=ay(sweep,OF.panel.PAGES[page],key)end
if bb~=nil and sweep~=nil then pcall(sweep.pick,bb)end
local bq=sweep~=nil and bb==nil
if type(OF.panel.folded)=="table"then
local bd=tostring(page).."\31"for folded in pairs(OF.panel.folded)do
if type(folded)=="string"and string.sub(folded,1,#bd)==bd then
OF.panel.folded[folded]=nil
end
end
end
if type(OF.panel.foldSeen)=="table"then OF.panel.foldSeen[page]=true end
local ah=nil
if type(key)=="string"then
local base,col=string.match(key,"^(.*)#cell(%d+)$")if base~=nil then key,ah=base,tonumber(col)end
end
if key~=nil and key~=""and not bq then
OF.panel.landed={page=page,key=key,heading=heading}else
OF.panel.landed=nil
end
OF.panel.go(page)if key~=nil and key~=""and not bq
and type(OF.panel.rows)=="table"then
local at=find.row_at(OF.panel.rows,key,heading)if at~=nil then
OF.panel.cursor=av(OF.panel.rows,at)find.landed=page
local N=OF.panel.rows[OF.panel.cursor]if ah~=nil and N~=nil and N.grid~=nil
and OF.util.asks(OF.panel,"grid_select")then
OF.panel.grid_select(N,ah)if N.grid.live then
OF.panel.liveLand={id=OF.panel.row_identity(N),col=ah}end
end
elseif OF.util.asks(OF.panel,"pop_land")and OF.panel.pop_land(OF.panel.rows,key,OF.panel.stable_key)then
find.landed=page
else
local top=a1(OF.panel.rows)if top~=nil then OF.panel.cursor=top end
bi(key)end
end
return true
end
function find.run(b4)
local a2=tostring(b4 or"")
local az,guessed=find.match(a2)find.word=a2
find.results=az
find.guessed=guessed==true
if#az>0 and not find.guessed then find.remember_word(a2)end
find.open()return az
end
local a3=22
function find.result_label(entry)
local name=entry.name
local value=entry.value
if entry.kind~="row"then return name end
if value==nil or value==""then return name end
if string.lower(value)==entry.lname then return name end
if#value>a3 then return name end
return name..": "..value
end
local function a4(panel,entry,b5)
local label=find.result_label(entry)
local ai=entry.pressable and 255 or 150
local built
if b5 then
built=panel.row(label,ai,math.floor(ai*0.86),math.floor(ai*0.47),function()find.jump(entry.page,entry.key,entry.sel,entry.heading)end)else
built=panel.row(label,ai,ai,ai,function()find.jump(entry.page,entry.key,entry.sel,entry.heading)end)end
built=panel.with_right(built,entry.where)built=panel.with_help(built,entry.trail)built.match=find.word
if find.word~=nil then built.hitWords=OF.panel.filter_words(find.word)end
built.smallRight=true
return panel.with_key(built,"find\31"..tostring(entry.page).."\31"..tostring(entry.sel or"").."\31"..tostring(entry.key or entry.name))end
local function bO(panel,text,help,r,g,b)return panel.info_row(text,help,r,g,b)end
local function aj(panel,rows)table.insert(rows,bO(panel,OF.lang.t("Type /find and a word in chat - the matches land here, pressable."),
OF.lang.t("every row in the menu, by name, wherever it lives")))table.insert(rows,bO(panel,OF.lang.t("/f is the same word, for when you are in a hurry."),
OF.lang.t("two names, one search")))aD()if#find.recent>0 then
table.insert(rows,panel.header_row(OF.lang.t("What you looked for")))for _,word in ipairs(find.recent)do
local built=panel.row(word,255,220,120,function()find.run(word)end)table.insert(rows,panel.with_help(built,
OF.lang.t("search for this word again")))end
table.insert(rows,panel.with_help(panel.row(OF.lang.t("Forget these"),180,180,180,
function()OF.util.report(find.forget_words())end),
OF.lang.t("drops the words above - only this machine ever had them")))end
local function named(entry)
local exact,only,br=nil,nil,true
for _,ae in ipairs(find.entries or{})do
if ae.kind=="row"and ae.page==entry.page
and ae.key==entry.key and ae.name~=nil then
if exact==nil and ae.sel==entry.sel then
exact=ae.name
end
if only==nil then only=ae.name
elseif only~=ae.name then br=false end
end
end
if exact~=nil then return exact end
if br and only~=nil then return only end
return entry.key
end
if OF.util.asks(OF.quick,"top")then
local top=OF.quick.top()if#top>0 then
table.insert(rows,panel.header_row(OF.lang.t("What you reach for")))for _,entry in ipairs(top)do
local bP=panel.PAGES[entry.page]if bP~=nil then
local where=OF.lang.t(bP.title)
local bs=find.selection_name(find.selections_of(bP),entry.sel)if bs~=nil then where=where.." / "..bs end
local built=panel.row(named(entry),255,255,255,
function()find.jump(entry.page,entry.key,entry.sel)end)built=panel.with_right(built,where)table.insert(rows,panel.with_help(built,table.concat(panel.trail(entry.page)," / ")))end
end
end
end
return rows
end
local function bf(panel)
local rows={}if find.word==nil or find.word==""then
aj(panel,rows)else
local T=find.results or{}if#T==0 then
table.insert(rows,panel.label_row(
OF.lang.fill("Nothing matches '@'.",find.word)))table.insert(rows,panel.label_row(OF.lang.t("Try a shorter word - half of one is usually enough.")))aj(panel,rows)else
local aJ=find.guessed==true
if aJ then
table.insert(rows,panel.label_row(OF.lang.fill("Nothing matches '@' - these are guesses",find.word),255,220,120))else
table.insert(rows,panel.label_row(OF.lang.fill("@ in the menu match '@'",tostring(#T),find.word)))end
local aw,groups,order=0,{},{}for _,entry in ipairs(T)do
if aw>=find.SHOWN then break end
local tab=OF.util.asks(panel,"tab_of")and panel.tab_of(entry.page)or 0
if groups[tab]==nil then
groups[tab]={}order[#order+1]=tab
end
table.insert(groups[tab],entry)aw=aw+1
end
local aK={}for _,ce in ipairs(panel.TABS or{})do aK[ce.key]=ce end
for _,tab in ipairs(order)do
local cf=aK[tab]if#order>1 and cf~=nil and OF.util.asks(panel,"sub_header_row")then
table.insert(rows,panel.with_help(panel.sub_header_row(OF.lang.t(cf.name)),
OF.lang.t("the matches on this tab")))end
for _,entry in ipairs(groups[tab])do
table.insert(rows,a4(panel,entry,aJ))end
end
if#T>aw then
table.insert(rows,panel.label_row(OF.lang.fill("@ more - a longer word narrows it.",tostring(#T-aw))))end
if OF.util.asks(OF.panel,"search")then
table.insert(rows,panel.with_help(panel.row(
OF.lang.t("Show the rows themselves..."),255,220,120,
function()
local word=find.word
if word==nil or word==""then return end
pcall(OF.panel.search,word)
OF.panel.go("search")end),
OF.lang.t("the same matches as real rows, pressable where they stand")))end
end
end
table.insert(rows,panel.back_row("client"))return rows
end
function find.build_page(panel)if al then
return{panel.label_row(OF.lang.t("Searching..."))}end
al=true
local ok,rows=pcall(bf,panel)al=false
if not ok or type(rows)~="table"then
return{panel.label_row(OF.lang.t("The search could not be drawn.")),panel.back_row("client"),}end
return rows
end
function find.tab_root_row(panel)if panel==nil or panel.page==nil or panel.page=="find"then return nil end
local bt={}for _,tab in ipairs(panel.TABS or{})do bt[tab.page]=true end
if not bt[panel.page]then return nil end
local built=panel.with_tone(panel.row(OF.lang.t("Find anything..."),255,220,120,
function()find.open()end),"key")built=panel.with_right(built,"/find")built=panel.with_help(built,OF.lang.t("type /find and a word in chat - the matches land on a page you can press"))built.outside=true
return panel.with_key(built,"findanything")end
local function aT()return OF.panel~=nil and OF.panel.open==true
end
function find.say(bC,role)return OF.util.chat(bC,role,{now=true})end
function find.chat(O)O=O or""if OF.util.asks(OF.soundeditui,"wants_chat")and OF.soundeditui.wants_chat()then
return OF.soundeditui.find_chat(O)end
if OF.util.asks(OF.texeditui,"wants_chat")and OF.texeditui.wants_chat()then
return OF.texeditui.find_chat(O)end
if OF.util.asks(OF.forgecat,"wants_chat")and OF.forgecat.wants_chat()then
return OF.forgecat.find_chat(O)end
if OF.util.asks(OF.perms,"can")and not OF.perms.can("panel")then
local bQ=OF.lang.t("Your rank cannot open the mod menu.")if OF.util.asks(OF.perms,"required")and OF.util.asks(OF.perms,"tier_name")then
local needs=OF.perms.required("panel")if needs<OF.TIER.HOST then
bQ=OF.lang.fill("The mod menu opens at @ - ask the host for it.",
OF.lang.t(OF.perms.tier_name(needs)))end
end
find.say(bQ,"warn")return true
end
local cm=OF.panel
if OF.util.asks(cm,"filters_here")and cm.filters_here()then
if O==""then
if cm.clear_filter()then
find.say(OF.lang.t("Search cleared"))return true
end
else
local hits=cm.set_filter(O)find.word=string.lower(O)find.say(OF.lang.fill("@ on this page match '@'.",tostring(hits),O),hits==0 and"warn"or nil)return true
end
end
if O==""then
find.word=nil
find.results=nil
if not find.open()then
find.say(OF.lang.t("The menu did not load."),"warn")return true
end
aD()
local bj
if#find.recent>0 then
bj=aT()and OF.lang.t("What you looked for is in front of you.")or OF.lang.t("Open the menu - what you looked for is on it.")else
bj=OF.lang.t("Say what to look for: /find knockback")end
find.say(bj)return true
end
local aA=find.run(O)if#aA==0 then
find.say(OF.lang.fill("Nothing in the menu matches '@'.",O),"warn")find.say(OF.lang.t("Try a shorter word - half of one is usually enough."),nil,{more=true})return true
end
if aT()then
find.say(OF.lang.fill("@ in the menu match '@' - they are in front of you.",tostring(#aA),O))else
find.say(OF.lang.fill("@ in the menu match '@' - open the mod menu to see them.",tostring(#aA),O))end
return true
end
hook_chat_command("find","<words> - find any row in the menu and go to it; with the Forge open, filter its spawn grid",
function(ck)return find.chat(ck)end)hook_chat_command("f","<words> - find any row in the menu and go to it; with the Forge open, filter its spawn grid",
function(cl)return find.chat(cl)end)
function find.ready()return true
end
