OF=OF or{}
OF.bingo=OF.bingo or{}
local G=OF.bingo
local N=5
local aA=N*N
local function stream(seed)
local bn=math.floor(seed)%2147483648
return function(n)bn=(1664525*bn+1013904223)%4294967296
return math.floor(bn/65536)%n
end
end
local function aC(bQ)
local list={0,1,2,3,4}for i=N,2,-1 do
local j=bQ(i)+1
list[i],list[j]=list[j],list[i]end
return list
end
function G.square(seed)
local a0=stream(seed)
local cE=aC(a0)
local one=aC(a0)
local bX={}for y=0,N-1 do
for x=0,N-1 do
bX[y*N+x+1]=5*cE[((x+3*y)%N)+1]+one[((3*x+y)%N)+1]end
end
return bX
end
G.EASY={"Collect 30 coins in one level","Get a star in Bob-omb Battlefield","Get a star in Whomp's Fortress","Ride a Koopa Shell","Get the Wing Cap","Break open a box","Get a Bob-omb Buddy to open a cannon","Collect 8 red coins anywhere","Read three signs in three different places","Get a star in a level before touching a coin","Bounce off three Goombas without landing","Do a triple jump","Do a backflip","Do a long jump","Do a side flip","Dive head first","Do a ground pound","Pick something up","Crawl somewhere","Throw a punch","Grab on to a pole","Collect a red coin","Get a 1-Up","Wall-kick off something","Slide down on your stomach","Get to the top of a pole","Collect 3 red coins anywhere","Visit two different courses","Read a sign","Collect 5 red coins anywhere","Visit three different courses","Read two signs in two different places","Get two stars since this card was dealt","Survive a long fall",}G.MEDIUM={"Do a slide kick","Bounce off a Spindrift or a Fly Guy","Get blown straight up by a wind","Collect 16 red coins anywhere","Get three stars in one visit to a level","Get a star in Jolly Roger Bay","Get a star in Cool, Cool Mountain","Get 100 coins in one level","Come up out of the water in the Metal Cap","Beat a Boo","Get a star in Hazy Maze Cave","Get two stars in one visit to a level","Get a star in Lethal Lava Land","Get a star in Shifting Sand Land","Win a race against another player to a star","Get the Vanish Cap","Get a star in Dire, Dire Docks","Get the Metal Cap","Climb into a cannon","Get caught in a tornado","Get pulled into a whirlpool","Get blown off your feet","Catch fire","Swim through a water ring","Get picked up and thrown","Collect a blue coin","Collect 50 coins in one level","Visit four different courses","Collect 70 coins in one level","Get three stars since this card was dealt","Visit six different courses","Read five signs in five different places","Swim for fifteen seconds without surfacing",}G.HARD={"Hang from a ceiling","Die in five different ways","Get ten stars since this card was dealt","Survive a sky-high fall","Swim for a full minute without surfacing","Beat Bowser in the Dark World","Get a star in Tick Tock Clock","Get a star in Rainbow Ride","Get all 8 red coins in one visit to a level","Get a star in Wet-Dry World","Get a star in Snowman's Land","Get a star in Tall, Tall Mountain","Die in three different ways","Get a star in Tiny-Huge Island","Beat Bowser in the Fire Sea","Get 100 coins in a course for the first time","Get a star nobody else in the lobby got tonight","Ride the owl","Wear the Wing Cap, Metal Cap and Vanish Cap","Get five stars since this card was dealt","Walk the sea bed in the Metal Cap","Swim for thirty seconds without surfacing","Survive a big fall","Visit eight different courses","Die in seven different ways","Collect 24 red coins anywhere","Get fifteen stars since this card was dealt","Get four stars in one visit to a level","Survive a huge fall","Swim for ninety seconds without surfacing","Visit twelve different courses",}
local CLASSES={G.EASY,G.MEDIUM,G.HARD}G.BY_HAND={["Bounce off three Goombas without landing"]="the engine reports a stomp exactly as it reports being stomped on",["Come up out of the water in the Metal Cap"]="the cap is a flag, and where the water ends is a judgement about the level",["Beat a Boo"]="the Boo is gone before anything can be asked which enemy it was",["Win a race against another player to a star"]="two machines, and neither one of them saw the other one's star",["Beat Bowser in the Dark World"]="the key is a star to the engine; which Bowser it came off is not",["Beat Bowser in the Fire Sea"]="the same as the floor above: a key is a star, and it says whose nowhere",["Get 100 coins in a course for the first time"]="the save file knows, and reading somebody's save to tick a square is not on",["Get a star nobody else in the lobby got tonight"]="a claim about the lobby, from a machine that only knows about itself",}G.MODES={{key="mixed",name="Mixed",blurb="the usual card"},{key="gentle",name="Gentle",blurb="nothing on it takes a whole session"},{key="hard",name="Hard",blurb="every square is a job"},{key="watched",name="Watched",blurb="only squares the mod ticks for you"},}G.MODE_KEY="ofBingoMode"
function G.mode()
local value=gGlobalSyncTable[G.MODE_KEY]if type(value)~="string"then return"mixed"end
for _,entry in ipairs(G.MODES)do
if entry.key==value then return value end
end
return"mixed"end
function G.mode_entry(key)for _,entry in ipairs(G.MODES)do
if entry.key==(key or G.mode())then return entry end
end
return G.MODES[1]end
local function aD(mode)if mode=="gentle"then
return{G.EASY,G.EASY,G.MEDIUM}end
if mode=="hard"then
return{G.MEDIUM,G.HARD,G.HARD}end
if mode=="watched"then
local out={{},{},{}}for index,cF in ipairs(CLASSES)do
local into=out[index]
local n=0
for _,text in ipairs(cF)do
if G.watched(text)then
n=n+1
into[n]=text
end
end
end
local total=#out[1]+#out[2]+#out[3]if total<aA then return CLASSES end
return out
end
return CLASSES
end
G.classes_for=aD
function G.class_of(value)if value<8 then return 1 end
if value<17 then return 2 end
return 3
end
local ay,az,aj=nil,nil,nil
G.CAP_GOALS={["Get the Wing Cap"]=true,["Get the Metal Cap"]=true,["Get the Vanish Cap"]=true,["Wear the Wing Cap, Metal Cap and Vanish Cap"]=true,["Come up out of the water in the Metal Cap"]=true,["Walk the sea bed in the Metal Cap"]=true,}
function G.goals(seed,mode,aE)
local wanted=mode or G.mode()
local bh=wanted..(aE==true and" without caps"or"")if aj~=nil and ay==seed and az==bh then
return aj
end
local square=G.square(seed)
local bR=stream(seed+7919)
local used={}
local out={}
local classes=aD(wanted)for b7=1,aA do
local class=G.class_of(square[b7])
local ag=nil
for _,order in ipairs({class,1,2,3})do
local bo=classes[order]
local start=bR(#bo)for step=0,#bo-1 do
local text=bo[((start+step)%#bo)+1]if not used[text]and not(aE==true and G.CAP_GOALS[text])then
ag=text
break
end
end
if ag~=nil then break end
end
if ag==nil then
for _,b8 in ipairs(classes)do
if b8[1]~=nil then ag=b8[1]break end
end
end
if ag==nil then ag=G.EASY[1]end
used[ag]=true
out[b7]=ag
end
ay,az,aj=seed,bh,out
return out
end
local function bg()ay,az,aj=nil,nil,nil
end
local b9={fall={ACT_DEATH_ON_STOMACH,ACT_DEATH_ON_BACK},drowned={ACT_DROWNING,ACT_WATER_DEATH},crushed={ACT_SUFFOCATION},quicksand={ACT_QUICKSAND_DEATH},shocked={ACT_ELECTROCUTION},eaten={ACT_EATEN_BY_BUBBA},enemy={ACT_STANDING_DEATH},}
local a1={}for name,b2 in pairs(b9)do
for _,bE in ipairs(b2)do
if bE~=nil then a1[bE]=name end
end
end
function G.death_cause(bF)if type(bF)~="number"then return nil end
return a1[bF]or"the void"end
local ao={}
local aV={}
local ap={}
local R=0
local function aF()return{actions={},touched={},signs={},courses={},red=0,redHere=0,blue=0,stars=0,starsHere=0,coinsHere=0,lives=nil,gotLife=false,level=nil,airTop=nil,fall=0,swim=0,swimBest=0,}end
local J=aF()
function G.stands_down()return not OF.groups.free_here()end
local function aM()return G.running()and not G.stands_down()end
function G.cause_count()
local count=0
for _ in pairs(ao)do count=count+1 end
return count
end
function G.tally()return J
end
local function O(cS)
local n=0
for _ in pairs(cS or{})do n=n+1 end
return n
end
G.count_of=O
function G.forget_causes()ao={}aV={}ap={}R=0
J=aF()bg()end
hook_event(HOOK_ON_DEATH,function(m)if m==nil or m.playerIndex~=0 then return end
if not aM()then return end
local bY=G.death_cause(m.action)if bY~=nil then ao[bY]=true end
end)
local bS={["Get the Wing Cap"]=MARIO_WING_CAP,["Get the Vanish Cap"]=MARIO_VANISH_CAP,["Get the Metal Cap"]=MARIO_METAL_CAP,}
local cv={["Do a triple jump"]={ACT_TRIPLE_JUMP},["Do a backflip"]={ACT_BACKFLIP},["Do a long jump"]={ACT_LONG_JUMP},["Do a side flip"]={ACT_SIDE_FLIP},["Dive head first"]={ACT_DIVE},["Do a ground pound"]={ACT_GROUND_POUND},["Crawl somewhere"]={ACT_CRAWLING},["Throw a punch"]={ACT_PUNCHING,ACT_MOVE_PUNCHING,ACT_WATER_PUNCH},["Pick something up"]={ACT_PICKING_UP},["Grab on to a pole"]={ACT_HOLDING_POLE},["Ride a Koopa Shell"]={ACT_RIDING_SHELL_GROUND,ACT_RIDING_SHELL_FALL},["Walk the sea bed in the Metal Cap"]={ACT_METAL_WATER_WALKING},["Get picked up and thrown"]={ACT_THROWN_FORWARD,ACT_THROWN_BACKWARD},["Wall-kick off something"]={ACT_WALL_KICK_AIR},["Slide down on your stomach"]={ACT_STOMACH_SLIDE},["Do a slide kick"]={ACT_SLIDE_KICK},["Bounce off a Spindrift or a Fly Guy"]={ACT_TWIRLING},["Get to the top of a pole"]={ACT_TOP_OF_POLE},["Hang from a ceiling"]={ACT_HANGING},["Get blown straight up by a wind"]={ACT_VERTICAL_WIND},}
local a2={["Break open a box"]=INTERACT_BREAKABLE,["Climb into a cannon"]=INTERACT_CANNON_BASE,["Get caught in a tornado"]=INTERACT_TORNADO,["Get pulled into a whirlpool"]=INTERACT_WHIRLPOOL,["Get blown off your feet"]=INTERACT_STRONG_WIND,["Catch fire"]=INTERACT_FLAME,["Ride the owl"]=INTERACT_HOOT,}
local bi={["Swim through a water ring"]=INTERACT_WATER_RING,}
function G.most_coins()return R
end
function G.stars_in(bG)return aV[bG]==true
end
local function bp(o)
local np=gNetworkPlayers[0]
local level=np~=nil and np.currLevelNum or 0
if o==nil or type(o.oPosX)~="number"or type(o.oPosZ)~="number"then
return string.format("%.0f:n%.0f",level,O(J.signs)+1)end
return string.format("%.0f:%.0f:%.0f",level,math.floor(o.oPosX/50),math.floor(o.oPosZ/50))end
local aG=INT_SUBTYPE_NPC
local function bH(o)if o==nil or aG==nil then return false end
return OF.util.has_flag(o.oInteractionSubtype,aG)end
local function aW(o)if o==nil then return false end
return OF.util.optional("obj_has_behavior_id",0,o,id_bhvBobombBuddyOpensCannon)~=0
end
hook_event(HOOK_ON_INTERACT,function(m,o,T,ok)if m==nil or m.playerIndex~=0 then return end
if not aM()then return end
if T==INTERACT_STAR_OR_KEY and ok~=false then
J.stars=J.stars+1
J.starsHere=J.starsHere+1
if J.coinsHere==0 then J.touched["cleanstar"]=true end
local cT=gNetworkPlayers[0]if cT==nil then return end
local course=OF.util.course_of_level(cT.currLevelNum)if course~=nil and course>0 then aV[course]=true end
return
end
if T==INTERACT_COIN then
J.coinsHere=J.coinsHere+1
local worth=o~=nil and o.oDamageOrCoinValue or 1
if type(worth)~="number"then worth=1 end
if worth==2 then
J.red=J.red+1
J.redHere=J.redHere+1
elseif worth>=5 then
J.blue=J.blue+1
end
return
end
if T==INTERACT_TEXT and ok~=false then
if aW(o)then
J.touched["cannon"]=true
return
end
if bH(o)then return end
J.signs[bp(o)]=true
return
end
for _,want in pairs(a2)do
if T==want and ok~=false then J.touched[want]=true end
end
for _,want in pairs(bi)do
if T==want then J.touched[want]=true end
end
end)hook_event(HOOK_ON_SET_MARIO_ACTION,function(m)if m==nil or m.playerIndex~=0 then return end
if not aM()then return end
if type(m.action)~="number"then return end
J.actions[m.action]=true
end)
local aq=false
local aa=0
local ab={}
local function aQ(m)aq=false
J.lives=nil
J.airTop=nil
J.swim=0
aa=type(m.numCoins)=="number"and m.numCoins or 0
ab={}for text,ca in pairs(bS)do
if ca~=nil and OF.util.has_flag(m.flags,ca)then ab[text]=true end
end
end
hook_event(HOOK_UPDATE,function()if not G.running()then
aq,aa=false,0
if next(ab)~=nil then ab={}end
return
end
if G.stands_down()then
aq=true
return
end
local m=gMarioStates[0]if m==nil then return end
if aq then aQ(m)end
if type(m.numCoins)=="number"then
if m.numCoins<aa then aa=0 end
if m.numCoins-aa>R then
R=m.numCoins-aa
end
end
for text,bT in pairs(bS)do
local on=bT~=nil and OF.util.has_flag(m.flags,bT)if not on then ab[text]=nil end
if on and not ab[text]and not OF.util.intangible_borrowed(bT)then
ap[text]=true
end
end
local cU=gNetworkPlayers[0]
local level=cU~=nil and cU.currLevelNum or nil
if level~=nil and level~=J.level then
J.level=level
J.starsHere=0
J.coinsHere=0
J.redHere=0
local course=OF.util.course_of_level(level)if course~=nil and course>0 then J.courses[course]=true end
end
if type(m.numLives)=="number"then
if J.lives==nil or m.numLives<J.lives then
J.lives=m.numLives
elseif m.numLives>J.lives then
J.lives=m.numLives
J.gotLife=true
end
end
local bU=OF.util.has_flag(m.action,ACT_FLAG_AIR)
local y=m.pos~=nil and m.pos.y or nil
if type(y)=="number"then
if bU then
if J.airTop==nil or y>J.airTop then J.airTop=y end
elseif J.airTop~=nil then
local cb=J.airTop-y
if cb>J.fall then J.fall=cb end
J.airTop=nil
end
end
if OF.util.has_flag(m.action,ACT_FLAG_SWIMMING)then
J.swim=J.swim+1
if J.swim>J.swimBest then J.swimBest=J.swim end
else
J.swim=0
end
end)G.AUTO={["Die in three different ways"]=function()return G.cause_count()>=3 end,["Collect 30 coins in one level"]=function()return R>=30 end,["Collect 50 coins in one level"]=function()return R>=50 end,["Get 100 coins in one level"]=function()return R>=100 end,["Collect a red coin"]=function()return J.red>=1 end,["Collect a blue coin"]=function()return J.blue>=1 end,["Collect 8 red coins anywhere"]=function()return J.red>=8 end,["Get all 8 red coins in one visit to a level"]=function()return J.redHere>=8 end,["Get a 1-Up"]=function()return J.gotLife end,["Get five stars since this card was dealt"]=function()return J.stars>=5 end,["Get two stars in one visit to a level"]=function()return J.starsHere>=2 end,["Get a star in a level before touching a coin"]=
function()return J.touched["cleanstar"]==true end,["Get a Bob-omb Buddy to open a cannon"]=
function()return J.touched["cannon"]==true end,["Read three signs in three different places"]=
function()return O(J.signs)>=3 end,["Visit four different courses"]=function()return O(J.courses)>=4 end,["Visit eight different courses"]=function()return O(J.courses)>=8 end,["Wear the Wing Cap, Metal Cap and Vanish Cap"]=function()return O(ap)>=3 end,["Survive a big fall"]=function()return J.fall>=4000 end,["Swim for thirty seconds without surfacing"]=
function()return J.swimBest>=900 end,["Collect 3 red coins anywhere"]=function()return J.red>=3 end,["Collect 16 red coins anywhere"]=function()return J.red>=16 end,["Visit two different courses"]=function()return O(J.courses)>=2 end,["Read a sign"]=function()return O(J.signs)>=1 end,["Get three stars in one visit to a level"]=
function()return J.starsHere>=3 end,["Get ten stars since this card was dealt"]=function()return J.stars>=10 end,["Die in five different ways"]=function()return G.cause_count()>=5 end,["Survive a sky-high fall"]=function()return J.fall>=8000 end,["Swim for a full minute without surfacing"]=
function()return J.swimBest>=1800 end,["Collect 5 red coins anywhere"]=function()return J.red>=5 end,["Collect 24 red coins anywhere"]=function()return J.red>=24 end,["Visit three different courses"]=function()return O(J.courses)>=3 end,["Visit six different courses"]=function()return O(J.courses)>=6 end,["Visit twelve different courses"]=function()return O(J.courses)>=12 end,["Read two signs in two different places"]=
function()return O(J.signs)>=2 end,["Read five signs in five different places"]=
function()return O(J.signs)>=5 end,["Get two stars since this card was dealt"]=function()return J.stars>=2 end,["Get three stars since this card was dealt"]=function()return J.stars>=3 end,["Get fifteen stars since this card was dealt"]=function()return J.stars>=15 end,["Get four stars in one visit to a level"]=
function()return J.starsHere>=4 end,["Collect 70 coins in one level"]=function()return R>=70 end,["Survive a long fall"]=function()return J.fall>=2000 end,["Survive a huge fall"]=function()return J.fall>=6000 end,["Swim for fifteen seconds without surfacing"]=
function()return J.swimBest>=450 end,["Swim for ninety seconds without surfacing"]=
function()return J.swimBest>=2700 end,["Die in seven different ways"]=function()return G.cause_count()>=7 end,}for text,c0 in pairs(bS)do
G.AUTO[text]=function()return ap[text]==true end
end
for text,b3 in pairs(cv)do
local wanted=b3
G.AUTO[text]=function()for _,bI in ipairs(wanted)do
if bI~=nil and J.actions[bI]==true then return true end
end
return false
end
end
for text,a3 in pairs(a2)do
local want=a3
G.AUTO[text]=function()return J.touched[want]==true end
end
for text,a4 in pairs(bi)do
local want=a4
G.AUTO[text]=function()return J.touched[want]==true end
end
local aH={}
function G.watcher_for(text)if type(text)~="string"then return nil end
local bJ=G.AUTO[text]if bJ~=nil then return bJ end
local kept=aH[text]if kept~=nil then return kept end
local course=string.match(text,"^Get a star in (.+)$")if course==nil then return nil end
for _,entry in ipairs(OF.COURSES or{})do
if entry.name==course then
local cV=entry.num
local made=function()return G.stars_in(cV)end
aH[text]=made
return made
end
end
return nil
end
function G.shown(text)
local out=OF.lang.t(text)if type(text)~="string"or not OF.util.asks(OF.romhack,"course_name")then return out end
local course=string.match(text,"^Get a star in (.+)$")if course==nil then return out end
for _,entry in ipairs(OF.COURSES or{})do
if entry.name==course then
local a5=OF.romhack.course_name(entry.num)if a5~=nil and a5~=course then
return OF.lang.fill("Get a star in @",a5)end
return out
end
end
return out
end
function G.watched(text)return G.watcher_for(text)~=nil
end
local function aR(cG)return 2^(cG-1)end
function G.marks(bq)
local row=gPlayerSyncTable[bq or 0]
local value=row~=nil and row.ofBingoMarks or 0
if type(value)~="number"or value<0 then return 0 end
return math.floor(value)end
function G.marked(br,bs)if type(br)~="number"or br<1 or br>aA then return false end
return math.floor(G.marks(bs)/aR(br))%2==1
end
function G.mark(aN)if not G.running()then return false,"No card - ask the host for one."end
if G.stands_down()then return false end
if type(aN)~="number"or aN<1 or aN>aA then return false end
local aS=G.marks(0)if G.marked(aN,0)then
local bj=G.watcher_for(G.goals(G.seed())[aN])if bj~=nil and bj()then
return false,"The mod watched you do that one - it stays ticked."end
aS=aS-aR(aN)else
aS=aS+aR(aN)end
OF.util.publish_row(0,"ofBingoMarks",aS)
OF.sounds.play(OF.sounds.PICK)return true
end
local a_=(function()
local lines={}for y=0,N-1 do
local row,col={},{}for x=0,N-1 do
row[x+1]=y*N+x+1
col[x+1]=x*N+y+1
end
lines[y*2+1]=row
lines[y*2+2]=col
end
local cc,up={},{}for i=0,N-1 do
cc[i+1]=i*N+i+1
up[i+1]=i*N+(N-1-i)+1
end
lines[N*2+1]=cc
lines[N*2+2]=up
return lines
end)()G.LINES=a_
function G.line_count()return#a_
end
function G.line_of(bt)for _,line in ipairs(a_)do
local all=true
for _,cH in ipairs(line)do
if not G.marked(cH,bt)then
all=false
break
end
end
if all then return line end
end
return nil
end
function G.seed()
local value=gGlobalSyncTable.ofBingoSeed
if type(value)~="number"or not(value>0)or value>=2147483648
or value~=math.floor(value)then
return nil
end
return value
end
function G.running()return G.seed()~=nil
end
local function ad()if G.marks(0)~=0 then
OF.util.publish_row(0,"ofBingoMarks",nil)end
G.forget_causes()G.forget_flashes()end
G.clear_my_marks=ad
local aI={}
local function ah(key)
local now=gGlobalSyncTable[key]if aI[key]==now then return false end
aI[key]=now
return true
end
G.card_changed=ah
hook_on_sync_table_change(gGlobalSyncTable,"ofBingoSeed",0,function(tag,cd,ce)if OF.util.asks(OF.guard,"repair")and OF.guard.repair("ofBingoSeed")then
return
end
if ce==cd then return end
if not ah("ofBingoSeed")then return end
ad()end)hook_on_sync_table_change(gGlobalSyncTable,G.MODE_KEY,"mixed",function(tag,cf,cg)if OF.util.asks(OF.guard,"repair")and OF.guard.repair(G.MODE_KEY)then
return
end
if cg==cf then return end
if not ah(G.MODE_KEY)then return end
ad()end)G.DECK_ACTION="bingodeck"G.DEAL_ACTION="bingodeal"G.STOP_ACTION="bingostop"
function G.can_ask_host()if OF.util.is_host()then return true end
if not OF.util.asks(OF.net,"host_does")then return false end
local ch=OF.util.local_from_global(0)return ch~=nil and ch>0
end
function G.set_mode(key,av)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
local entry=nil
for _,candidate in ipairs(G.MODES)do
if candidate.key==key then entry=candidate end
end
if entry==nil then return false,"No such deck."end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.DECK_ACTION,entry.key)end
return false,"No host to ask yet - try again in a second."end
OF.util.publish(G.MODE_KEY,entry.key)
OF.notify.send_all("The bingo deck is now @","info",4,entry.name)if av~=nil and OF.util.asks(OF.notify,"credit")then
OF.notify.credit(av,
OF.lang.fill("bingo deck: @",OF.lang.t(entry.name)))end
OF.actionlog.by_hand(OF.util.presser(av),
OF.lang.fill("set the bingo deck: @",OF.lang.t(entry.name)))return true
end
function G.cycle_mode(bu)
local current=G.mode()
local at=1
for i,entry in ipairs(G.MODES)do
if entry.key==current then at=i end
end
at=at+1
if at>#G.MODES then at=1 end
return G.set_mode(G.MODES[at].key,bu)end
function G.start(aw)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.DEAL_ACTION)end
return false,"No host to ask yet - try again in a second."end
local now=OF.util.optional("get_global_timer",1)or 1
OF.util.publish("ofBingoSeed",math.floor(now)%2147483647+1)
OF.notify.send_all("A new bingo card is dealt","good",5)if aw~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(aw,OF.lang.t("dealt a bingo card"))end
OF.actionlog.by_hand(OF.util.presser(aw),
OF.lang.t("dealt a new bingo card"))return true
end
function G.stop()if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.STOP_ACTION)end
return false,"No host to ask yet - try again in a second."end
OF.util.publish("ofBingoSeed",nil)return true
end
hook_event(HOOK_ON_MODS_LOADED,function()if OF.net==nil or OF.net.register_action==nil then return end
OF.net.register_action(G.DECK_ACTION,"speedrun",function(cw,key)if not OF.util.is_host()then return false,"Only the host."end
return G.set_mode(tostring(key or""),cw)end)
OF.net.register_action(G.DEAL_ACTION,"speedrun",function(cz)if not OF.util.is_host()then return false,"Only the host."end
return G.start(cz)end)
OF.net.register_action(G.STOP_ACTION,"speedrun",function()if not OF.util.is_host()then return false,"Only the host."end
return G.stop()end)end)
function G.build_page(panel)
local rows={}
local function a6()
local entry=G.mode_entry()
local row=panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Deck"),255,255,255,
function()OF.util.report(G.cycle_mode(0))end),
OF.lang.t(entry.blurb))row.right=OF.lang.t(entry.name)return panel.with_key(row,"bingo:deck")end
local function aJ()return panel.label_row(
OF.lang.t("Waiting for the host - these are the host's to run."))end
if not G.running()then
table.insert(rows,panel.label_row(
OF.lang.t("No card. One board for the lobby, twenty-five things to do.")))if not G.can_ask_host()then table.insert(rows,aJ())end
table.insert(rows,a6())table.insert(rows,panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Deal a card"),255,255,255,
function()OF.util.report(G.start(0))end),"deals the lobby twenty-five goals out of the deck chosen above"))table.insert(rows,panel.back_row("fun"))return rows
end
local bw=G.goals(G.seed())
local line=G.line_of(0)if line~=nil then
table.insert(rows,panel.label_row(OF.lang.t("You have a line.")))end
table.insert(rows,panel.label_row(OF.lang.t("(watched) ticks itself. (yours) is yours to tick.")))for y=0,N-1 do
table.insert(rows,panel.header_row(
OF.lang.fill("Row @",tostring(y+1))))for x=0,N-1 do
local aO=y*N+x+1
local done=G.marked(aO,0)
local r,g,b=255,255,255
if done then
local bV=OF.util.gold()r,g,b=bV.r,bV.g,bV.b
end
local text=OF.lang.fill("@. @",tostring(aO),G.shown(bw[aO]))if G.watched(bw[aO])then
text=text.."  "..OF.lang.t("(watched)")else
text=text.."  "..OF.lang.t("(yours)")end
local built=panel.row(panel.tick(done,text),r,g,b,function()OF.util.report(G.mark(aO))end)
local why=G.BY_HAND[bw[aO]]if why~=nil then built=panel.with_help(built,why)end
table.insert(rows,panel.with_key(built,"bingo:"..aO))end
end
table.insert(rows,panel.header_row(OF.lang.t("The card itself")))table.insert(rows,panel.with_key(panel.with_help(panel.row(panel.tick(not G.hud_hidden(),OF.lang.t("Card on screen")),255,255,255,
function()OF.util.report(G.set_hud_hidden(not G.hud_hidden()))end),"the small card in the corner while you play - yours alone, nobody else's"),"bingo:hud"))table.insert(rows,panel.with_key(panel.with_help(panel.row(panel.tick(G.board_open(),
OF.lang.t("The whole card, with the goals on it")),255,255,255,
function()OF.util.report(G.toggle_board())end),
OF.lang.t("close the menu to read it - every square, and who has taken it")),"bingo:board"))if not G.can_ask_host()then table.insert(rows,aJ())end
table.insert(rows,a6())table.insert(rows,panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Deal a new card"),255,255,255,
function()OF.util.report(G.start(0))end),"throws the card away and deals the lobby twenty-five fresh goals"))table.insert(rows,panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Put the card away"),255,140,90,
function()OF.util.report(G.stop())end),"ends it for the whole lobby - nothing about the card is kept"))table.insert(rows,panel.back_row("fun"))return rows
end
local c1=26
local cI=3
local a7="of_bingo_hud"
local hidden=nil
function G.hud_hidden()if hidden==nil then
hidden=OF.util.stored(a7,"")=="1"end
return hidden
end
function G.set_hud_hidden(value)hidden=value==true
OF.util.store(a7,hidden and"1"or"0")return true
end
local U=false
function G.board_open()return U
end
function G.set_board_open(value)U=value==true and G.running()return true
end
function G.toggle_board()if not G.running()then
return false,"No card - ask the host for one."end
U=not U
OF.sounds.play(OF.sounds.PICK)return true
end
function G.holders(cJ)
local list={}if not G.running()then return list end
for _,entry in ipairs(OF.util.connected_players())do
if G.marked(cJ,entry.localIndex)then
table.insert(list,entry)end
end
return list
end
function G.score_of(bx)
local n=0
for cK=1,aA do
if G.marked(cK,bx)then n=n+1 end
end
return n
end
local function cL(text,scale,room,most)
local lines={}if type(text)~="string"or text==""then return lines end
local count=0
local line=nil
for word in string.gmatch(text,"%S+")do
local candidate=line==nil and word or(line.." "..word)if line~=nil and OF.util.width(candidate,scale)>room then
count=count+1
lines[count]=line
if count>=most then
lines[count]=OF.util.fit(line.." "..word,scale,room)return lines
end
line=word
else
line=candidate
end
end
if line~=nil and count<most then
count=count+1
lines[count]=line
end
return lines
end
local ai=45
local ae={}
function G.flash_left(cM)return ae[cM]or 0
end
local function cA(cN)ae[cN]=ai
end
local function a8()for ci,left in pairs(ae)do
if left<=1 then
ae[ci]=nil
else
ae[ci]=left-1
end
end
end
function G.forget_flashes()ae={}end
local a9=0.80
local ba=0.72
local aY=0.055
local bz=0.0043
local ak=4
G.CARD_LINES=ak
local function bA()
local cj=math.min(djui_hud_get_screen_width()*a9,djui_hud_get_screen_height()*ba)
local bB=cj/(N+(N-1)*aY)return cj,bB,bB*aY,bB*0.09,bB*bz
end
function G.card_lines(text)
local _,cO,_,pad,scale=bA()return OF.util.in_font(FONT_NORMAL,function()return cL(G.shown(text),scale,cO-pad*2,ak)end)end
local aB,aT={},{}
local function aK()for k in pairs(aB)do aB[k]=nil end
local line=G.line_of(0)if line~=nil then
for _,at in ipairs(line)do aB[at]=true end
end
return aB
end
local function bW(text,scale,room)
local key=text.."\0"..math.floor(scale*1000).."\0"..math.floor(room)
local bK=aT[key]if bK==nil then
bK={}
OF.edge.wrap(text,scale,room,bK,ak)aT[key]=bK
end
return bK
end
local aZ={}
local function ax(cP)
local c=aZ[cP]if c==nil then
c={}aZ[cP]=c
end
c[1],c[2],c[3]=OF.util.player_color(cP)c[1],c[2],c[3]=c[1]or 255,c[2]or 255,c[3]or 255
return c
end
function G.draw_cut_board()
local C,E=OF.edge,OF.edgeend
local u,c5,sh=C.unit()C.begin(1,u)E.slab(1060,u,1)
local ck=G.mode_entry()C.text(E.UP(ck.name).."  -  "..E.NUM(G.score_of(0)).." "..E.UP("of 25"),96*u,28*u,0.42*u,C.ACC,1)E.headline_under(E.UP("Bingo"),96*u,58*u,u,1,1.3,360,6)
local P,bk=150*u,8*u
local room=sh-40*u-232*u
if 5*P+4*bk>room then
local k=room/(5*P+4*bk)P,bk=P*k,bk*k
end
local left,top=96*u,232*u
local cl=aK()
local bZ=G.goals(G.seed())
local bL=0.27*u*P/(150*u)for y=0,N-1 do
for x=0,N-1 do
local at=y*N+x+1
local cx=left+x*(P+bk)
local cy=top+y*(P+bk)
local al=G.holders(at)
local mine=G.marked(at,0)
local bM=G.flash_left(at)if bM>0 then
C.rect(cx-6*u,cy-6*u,P+12*u,P+12*u,C.PAPER,bM/ai)end
local cm,cn=C.CELL,C.PAPER
if mine or#al>0 then cm=C.LIT end
if mine then cn=C.MUTE end
C.rect(cx,cy,P,P,cm,0.95)
local pad=12*u*P/(150*u)C.text(E.NUM(at),cx+pad,cy+pad,bL*0.9,cn,0.6)
local lines=bW(G.shown(bZ[at]),bL,P-2*pad)
local ty=cy+pad+30*bL/0.27
for i=1,#lines do
C.text(lines[i],cx+pad,ty,bL,cn,1)ty=ty+26*bL/0.27
end
if mine then
local sp=P*0.43
local sx,sy=cx+P-pad*0.4-sp,cy+P-pad*0.4-sp-6*u
C.quad("splat",sx,sy,sp,sp,cl[at]and C.HOT or C.ACC,1)C.quad("tick",sx+sp*0.22,sy+sp*0.22,sp*0.56,sp*0.56,C.INK,1)end
if#al>0 then
local bN=4*u
local pw=(P-pad*2-bN*(#al-1))/#al
for i,entry in ipairs(al)do
C.rect(cx+pad+(i-1)*(pw+bN),cy+P-pad*0.7,pw,5*u,ax(entry.localIndex),1)end
elseif G.watched(bZ[at])then
C.rect(cx+pad,cy+P-pad*0.7,P-2*pad,4*u,C.ACC,0.7)end
end
end
local roster=OF.util.connected_players()
local c2=C.GRID
local b4,cB=c2.CX*u,c2.CW*u
local co=52*u
local h=168*u+#roster*co+24*u
local cW=G.cut_top(sh,h,u)
local cC=C.card(b4,cW,cB,h,u,1,E.UP(ck.name),E.UP("Lines"))
local ry=cC
for _,entry in ipairs(roster)do
local li=entry.localIndex
local cR=c2.CP*u
C.rect(b4+cR,ry,cB-2*cR,44*u,C.INK,1)C.rect(b4+cR,ry,8*u,44*u,ax(li),1)
local cX=gNetworkPlayers[li]
local score=E.NUM(G.score_of(li)).." / 25"
local cY=C.text_cap_right(score,b4+cB-cR-16*u,ry+22*u,0.40*u,C.ACC,1)
local nx=b4+cR+24*u
C.name_cap(E.SHOWN(cX~=nil and cX.name or""),nx,ry+22*u,0.44*u,li==0 and C.ACC or C.PAPER,1,b4+cB-cR-cY-40*u-nx)ry=ry+co
end
E.mark("bingo",nil)C.finish()end
function G.cut_top(c3,h,u)return math.max(40*u,math.min(232*u,c3-40*u-h))end
G.CORNER_GOALS=3
G.CORNER_CELL=48
function G.next_goals(aU)
local best,bb=nil,-1
for _,line in ipairs(a_)do
local have,open=0,0
for _,cQ in ipairs(line)do
if G.marked(cQ,aU or 0)then have=have+1 else open=open+1 end
end
if open>0 and have>bb then best,bb=line,have end
end
local out={}for _,cp in ipairs(best or{})do
if not G.marked(cp,aU or 0)and#out<G.CORNER_GOALS then out[#out+1]=cp end
end
return out
end
local aL={}G.cornerDrawn={x=0,y=0,w=0,h=0,at=nil}
function G.corner_rect()
local r=G.cornerDrawn
local now=get_global_timer~=nil and get_global_timer()or 0
if r.at==nil or now-r.at>2 or now<r.at then return nil end
return r
end
function G.draw_cut_corner()
local C,E=OF.edge,OF.edgeend
local u,sw,c4=C.unit()C.begin(1,u)
local X,cq=G.CORNER_CELL*u,5*u
local aP=N*X+(N-1)*cq
local b_=G.goals(G.seed())
local next=G.next_goals(0)
local cr=0.36*u
local bC=C.reflow~=nil and C.reflow(24*u,cr)or 24*u
local blocks,bd={},0
for i,at in ipairs(next)do
local list=aL[i]if list==nil then list={}aL[i]=list end
C.wrap(G.shown(b_[at]or""),cr,aP-36*u,list,2)blocks[i]=list
bd=bd+#list*bC+8*u
end
local b0=#next>0 and 40*u or 0
local cD=44*u
local total=56*u+aP+b0+bd+cD
local left=sw-aP-40*u
local top=math.max(16*u+56*u,(c4-total)*0.5+56*u)E.panel(left-16*u,top-56*u,aP+32*u,total,u,1)
local cZ=G.cornerDrawn
cZ.x,cZ.y,cZ.w,cZ.h=left-16*u,top-56*u,aP+32*u,total
cZ.at=get_global_timer~=nil and get_global_timer()or 0
C.text_cap(E.UP("Bingo"),left,top-26*u,0.44*u,C.ACC,1)
local cs=G.mode_entry()if cs.key~="mixed"then
C.text_cap_right(E.UP(cs.name),left+aP,top-26*u,0.30*u,C.PAPER,0.85)end
local bO=aK()for y=0,N-1 do
for x=0,N-1 do
local at=y*N+x+1
local b5=left+x*(X+cq)
local b6=top+y*(X+cq)
local bP=G.flash_left(at)if bP>0 then
C.rect(b5-3*u,b6-3*u,X+6*u,X+6*u,C.PAPER,bP/ai)end
local mine=G.marked(at,0)if bO[at]then C.rect(b5-2*u,b6-2*u,X+4*u,X+4*u,C.PAPER,1)end
C.rect(b5,b6,X,X,mine and C.ACC or C.CELL,0.95)C.text_ink(E.NUM(at),b5+X/2,b6+X/2,0.34*u,mine and C.INK or C.PAPER,(mine or bO[at])and 1 or 0.8)if not mine and G.watched(b_[at])then
C.rect(b5+4*u,b6+X-5*u,X-8*u,3*u,C.ACC,0.7)end
if not mine and#G.holders(at)>0 then
C.rect(b5+X-8*u,b6+4*u,4*u,4*u,C.PAPER,0.85)end
end
end
local y=top+aP+14*u
if#next>0 then
C.text_cap(E.UP("Next for a line"),left,y+14*u,0.34*u,C.ACC,1)y=y+b0
for i,at in ipairs(next)do
C.text_cap(E.NUM(at),left,y+12*u,0.30*u,C.ACC,1)for j,line in ipairs(blocks[i])do
C.text_cap(line,left+36*u,y+12*u+(j-1)*bC,cr,C.PAPER,1)end
y=y+#blocks[i]*bC+8*u
end
end
C.text_cap(E.UP("The whole card: Modes tab - Bingo"),left,y+18*u,0.34*u,C.PAPER,0.85)E.mark("bingocorner",nil)C.finish()end
local function ct()if not G.running()or G.stands_down()then
U=false
return
end
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)if U then
G.draw_cut_board()return
end
if G.hud_hidden()then return end
G.draw_cut_corner()end
hook_event(HOOK_ON_HUD_RENDER,ct,{group="FREE"})
local am=false
function G.forget_line()am=false
end
local function bf()
local b1=G.goals(G.seed())
local bD=G.marks(0)
local went,count={},0
local cu=nil
for aX=1,aA do
local bl=G.watcher_for(b1[aX])if bl~=nil and not G.marked(aX,0)and bl()then
bD=bD+aR(aX)count=count+1
went[count]=string.format("%.0f",aX)cu=b1[aX]cA(aX)end
end
if count==0 then return end
OF.util.publish_row(0,"ofBingoMarks",bD)
OF.sounds.play(OF.sounds.PICK)if count==1 then
OF.notify.show("Bingo - @","good",5,cu)else
OF.notify.show("Bingo - squares @ went","good",5,table.concat(went,", "))end
end
hook_event(HOOK_UPDATE,function()if not G.running()then
am=false
return
end
if G.stands_down()then return end
a8()bf()
local line=G.line_of(0)if line==nil then
am=false
return
end
if am then return end
am=true
local c_=gNetworkPlayers[0]
OF.notify.show("@ has a bingo line!","good",5,
OF.util.name_safe(c_~=nil and c_.name or"Somebody"))end)
