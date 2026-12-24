OF=OF or{}
OF.gamemodes=OF.gamemodes or{}

local modes=OF.gamemodes

function modes.now_s()
if clock_elapsed_f64~=nil then return clock_elapsed_f64()end
return clock_elapsed()
end

modes.OFF=0
modes.COUNTDOWN=1
modes.ACTIVE=2
modes.RESULTS=3

modes.LOBBY=5

modes.MOMENT=4

local COUNTDOWN_FRAMES=5*30

local RESULTS_FRAMES=5*30

local GO_HOLD_MAX=10*30

local goHoldFrames=0

modes.holdSince={}
function modes.hold_wall_over(key,frames,cap)
local now=modes.now_s()
if(frames or 0)<=0 or modes.holdSince[key]==nil then
modes.holdSince[key]=now
return false
end
return now-modes.holdSince[key]>=(cap or 0)/30
end

local MOMENT_FRAMES=3*30

modes.LIST={}
modes.BY_KEY={}

modes.arenaChoice=nil

function modes.cycle_arena()
if OF.arena==nil then return end
local places=OF.arena.PLACES
if modes.arenaChoice==nil then
modes.arenaChoice=places[1].key
return
end
for index,place in ipairs(places)do
if place.key==modes.arenaChoice then
local nextPlace=places[index+1]
modes.arenaChoice=nextPlace~=nil and nextPlace.key or nil
return
end
end
modes.arenaChoice=nil
end

local engine_cycle_arena=modes.cycle_arena

function modes.cycle_arena()
engine_cycle_arena()
if modes.arenaChoice~=nil then modes.levelChoice=nil end
end

function modes.arena_label()
if modes.arenaChoice==nil then return"where we are"end
if OF.arena==nil then return"where we are"end
return OF.arena.name_of(modes.arenaChoice)or"where we are"
end

modes.levelChoice=nil

modes.targetChoice={}

local function sentence_case(text)
if type(text)~="string"or text==""then return text end
return string.upper(string.sub(text,1,1))..string.sub(text,2)
end

function modes.target_asks(mode)
if mode==nil or mode.target==nil then return nil end
local asks=mode.target.asks
if asks~=nil and asks~=""then return OF.lang.t(asks)end
return sentence_case(OF.lang.t(mode.target.name))
end

function modes.target_for(key)
local mode=modes.BY_KEY[key]
if mode==nil or mode.target==nil then return nil end
local chosen=modes.targetChoice[key]
if type(chosen)=="number"then return chosen end
return mode.target.default
end

function modes.round_to(value,step)
step=step or 1
return math.floor(value/step+0.5)*step
end
function modes.auto_target(mode,players,options)
local fallback=mode~=nil and mode.target~=nil and mode.target.default or 0
local given=math.floor(tonumber(options~=nil and options.target or fallback)or fallback)
if mode==nil or mode.target==nil or type(mode.target.auto)~="function"then
return given
end
if modes.targetChoice[mode.key]~=nil then return given end
if options~=nil and options.targetNamed then return given end
local n=#(players or{})
local teams=OF.teams~=nil and type(OF.teams.in_play)=="function"
and OF.teams.in_play()==true
local value=mode.target.auto(math.max(1,n),teams,teams and math.ceil(n/2)or n)
if type(value)~="number"then return given end
return math.floor(value)
end

function modes.set_target(key,value)
if not OF.perms.can_set_up()then
return false,"Your rank cannot do that.","speedrun"
end
local held=modes.setup_locked(false)
if held~=nil then return false,held end
local mode=modes.BY_KEY[key]
if mode==nil then return false,"No such game mode."end
if mode.target==nil then
return false,OF.lang.fill("@ has no target to change.",OF.lang.t(mode.name))
end

value=math.floor(tonumber(value)or 0)
local low,high=mode.target.min or 1,mode.target.max or 999
if value<low or value>high then

return false,OF.lang.fill("@ takes @.",OF.lang.t(mode.name),
OF.lang.fill("@ to @",tostring(low),tostring(high)))
end

modes.targetChoice[key]=value
return true
end

function modes.set_target_auto(key)
if not OF.perms.can_set_up()then
return false,"Your rank cannot do that.","speedrun"
end
local held=modes.setup_locked(false)
if held~=nil then return false,held end
local mode=modes.BY_KEY[key]
if mode==nil or mode.target==nil then return false,"No such game mode."end
modes.targetChoice[key]=nil
return true
end

function modes.target_is_auto(key)
local mode=modes.BY_KEY[key]
return mode~=nil and mode.target~=nil and type(mode.target.auto)=="function"
and modes.targetChoice[key]==nil
end

function modes.target_auto_now(mode)
if mode==nil or mode.target==nil or type(mode.target.auto)~="function"then return nil end
local n=math.max(1,#modes.participants())
local teams=false
if mode.teams and modes.sides_wanted(mode)then
local need=OF.util.asks(OF.teams,"min_room")and OF.teams.min_room(mode)or 4
teams=n>=need
end
local ok,value=pcall(mode.target.auto,n,teams,teams and math.ceil(n/2)or n)
if not ok or type(value)~="number"then return nil end
return math.floor(value)
end

function modes.target_is_clock(mode)
if mode==nil or mode.target==nil then return false end
if mode.target.clock~=nil then return mode.target.clock==true end
return mode.target.name=="seconds on the clock"
end

function modes.target_value_text(mode,value)
if value==nil then return""end
if modes.target_is_clock(mode)then return modes.clock(value)end
return tostring(value)
end

function modes.target_text(mode)
if mode==nil or mode.target==nil then return""end
if modes.target_is_auto(mode.key)then
local now=modes.target_auto_now(mode)
if now~=nil then
return OF.lang.fill("auto (@)",modes.target_value_text(mode,now))
end
return OF.lang.t("auto")
end
return modes.target_value_text(mode,modes.target_for(mode.key))
end

function modes.target_help(mode)
if mode==nil or mode.target==nil then return""end
if type(mode.target.help)=="string"and mode.target.help~=""then return mode.target.help end
if type(mode.target.auto)=="function"then
return"auto fits it to the lobby - press to pick a number, and round again for auto"
end
return"what the round plays to - press to step it"
end

function modes.step_target(key)
local mode=modes.BY_KEY[key]
if mode==nil or mode.target==nil then return false end
local step=mode.target.step or 1
local low,high=mode.target.min or step,mode.target.max or 999
local hasAuto=type(mode.target.auto)=="function"
if hasAuto and modes.targetChoice[key]==nil then
return modes.set_target(key,low)
end
local next=(modes.target_for(key)or mode.target.default)+step
if next>high then
if hasAuto then return modes.set_target_auto(key)end
next=low
end
return modes.set_target(key,next)
end

function modes.target_slider(mode)
if mode==nil or mode.target==nil then return nil end
local step=mode.target.step or 1
local low,high=mode.target.min or step,mode.target.max or 999
if step<=0 or high<low then return nil end
local hasAuto=type(mode.target.auto)=="function"
local base=hasAuto and 1 or 0
local last=base+math.floor((high-low)/step)
if hasAuto and modes.targetChoice[mode.key]==nil then return 0,last end
local now=modes.target_for(mode.key)or mode.target.default or low
local at=base+math.floor((now-low)/step+0.5)
return OF.util.clamp(at,base,last),last
end

function modes.target_stop_value(mode,stop)
if mode==nil or mode.target==nil then return nil end
local step=mode.target.step or 1
local low,high=mode.target.min or step,mode.target.max or 999
local base=type(mode.target.auto)=="function"and 1 or 0
if stop<base then return nil end
return math.min(high,low+(stop-base)*step)
end
function modes.set_target_stop(key,stop)
local mode=modes.BY_KEY[key]
if mode==nil or mode.target==nil then return false,"No such game mode."end
local value=modes.target_stop_value(mode,stop)
if value==nil then return modes.set_target_auto(key)end
return modes.set_target(key,value)
end

function modes.with_target()
local list={}
for _,mode in ipairs(modes.LIST)do
if mode.target~=nil then table.insert(list,mode)end
end
return list
end

modes.optionChoice={}

function modes.option_first(option)
if option==nil or option.choices==nil then return nil end
if option.default~=nil then
for _,choice in ipairs(option.choices)do
if choice.key==option.default then return choice end
end
end
return option.choices[1]
end

modes.OPTS_KEY="ofGmOpts"
function modes.place_option(mode)
if mode==nil or type(mode.placeOption)~="string"then return nil end
return modes.option_entry(mode,mode.placeOption)
end

function modes.options_of(mode)
if mode==nil or type(mode.options)~="table"then return{}end
return mode.options
end

function modes.option_entry(mode,optKey)
for _,option in ipairs(modes.options_of(mode))do
if option.key==optKey then return option end
end
return nil
end

function modes.option_pick(modeKey,optKey)
local mode=modes.BY_KEY[modeKey]
local option=modes.option_entry(mode,optKey)
if option==nil then return nil end
local chosen=modes.optionChoice[modeKey]~=nil
and modes.optionChoice[modeKey][optKey]or nil
for _,choice in ipairs(option.choices)do
if choice.key==chosen then return chosen end
end

local alias=option.aliases~=nil and chosen~=nil and option.aliases[chosen]or nil
if alias~=nil then return alias end
return modes.option_first(option).key
end

function modes.option_choice(modeKey,optKey)
local mode=modes.BY_KEY[modeKey]
local option=modes.option_entry(mode,optKey)
if option==nil then return nil end
local picked=modes.option_pick(modeKey,optKey)
for _,choice in ipairs(option.choices)do
if choice.key==picked then return choice end
end
return modes.option_first(option)
end

function modes.set_option(modeKey,optKey,value)

if not OF.perms.can_set_up()then
return false,"Your rank cannot do that.","speedrun"
end
local mode=modes.BY_KEY[modeKey]
if mode==nil then return false,"No such game mode."end
local place=modes.place_option(mode)
local held=modes.setup_locked(place~=nil and place.key==optKey)
if held~=nil then return false,held end
local option=modes.option_entry(mode,optKey)
if option==nil then
return false,OF.lang.fill("@ has no such setting.",OF.lang.t(mode.name))
end
for _,choice in ipairs(option.choices)do
if choice.key==value then
modes.optionChoice[modeKey]=modes.optionChoice[modeKey]or{}
modes.optionChoice[modeKey][optKey]=value
return true
end
end
return false,OF.lang.fill("@ cannot be played that way.",
OF.lang.t(option.name))
end

function modes.step_option(modeKey,optKey)
local mode=modes.BY_KEY[modeKey]
local option=modes.option_entry(mode,optKey)
if option==nil then return false end
local picked=modes.option_pick(modeKey,optKey)

local function offered(choice)
if type(choice.offeredIf)~="function"then return true end
local ok,yes=pcall(choice.offeredIf,mode)
return ok and yes~=false
end
for index,choice in ipairs(option.choices)do
if choice.key==picked then
for step=1,#option.choices do
local next=option.choices[((index-1+step)%#option.choices)+1]
if next==modes.option_first(option)or offered(next)then
return modes.set_option(modeKey,optKey,next.key)
end
end
end
end
return modes.set_option(modeKey,optKey,modes.option_first(option).key)
end

modes.SIDES_BY_ROLE={manhunt=true,turncoat=true,sardines=true,megarampage=true,infected=true}

function modes.option_offered(mode,option,choice)
if option==nil or choice==nil then return false end
if choice==modes.option_first(option)or type(choice.offeredIf)~="function"then return true end
local ok,yes=pcall(choice.offeredIf,mode)
return ok and yes~=false
end

modes.OPTION_SLIDER_FROM=5
function modes.option_slider(mode,option)
if mode==nil or option==nil or type(option.choices)~="table"then return nil end
local stops={}
for _,choice in ipairs(option.choices)do
if modes.option_offered(mode,option,choice)then stops[#stops+1]=choice end
end
if#stops<modes.OPTION_SLIDER_FROM then return nil end
local picked=modes.option_pick(mode.key,option.key)
for i,choice in ipairs(stops)do
if choice.key==picked then return i-1,stops end
end
return 0,stops
end

function modes.shown_by(mode,rule)
if rule==nil or mode==nil then return true end
local function pick(optKey)return modes.option_pick(mode.key,optKey)end
if type(rule)=="function"then
local ok,shown=pcall(rule,pick,mode)
return not ok or shown~=false
end
if type(rule)~="table"then return true end
for optKey,want in pairs(rule)do
local now=pick(optKey)
if type(want)=="table"then
local any=false
for _,value in ipairs(want)do
if value==now then any=true end
end
if not any then return false end
elseif now~=want then
return false
end
end
return true
end

function modes.option_shown(mode,option)
if option==nil then return true end

if mode~=nil and type(mode.row_shown)=="function"then
local ok,said=pcall(mode.row_shown,option,function(optKey)return modes.option_pick(mode.key,optKey)end)
if ok and said==false then return false end
end
return modes.shown_by(mode,option.shownIf)
end

function modes.target_shown(mode)
return mode~=nil and mode.target~=nil and modes.shown_by(mode,mode.target.shownIf)
end

function modes.preset_shown(mode,preset)
return type(preset)=="table"and modes.shown_by(mode,preset.shownIf)
end

function modes.presets_shown(mode)
local list={}
if mode==nil or type(mode.presets)~="table"then return list end
for _,preset in ipairs(mode.presets)do
if modes.preset_shown(mode,preset)then list[#list+1]=preset end
end
return list
end

modes.PRESET_SPARES={speed=true,grav=true,jump=true,fps=true,replay=true,killcam=true}
function modes.preset_owns(preset,option)
if option==nil then return false end
local sets=type(preset)=="table"and preset.sets or{}
return sets[option.key]~=nil or not modes.PRESET_SPARES[option.key]
end

function modes.preset_matches(mode,preset)
if mode==nil or type(preset)~="table"then return false end
local sets=preset.sets or{}
for _,option in ipairs(modes.options_of(mode))do
local want=sets[option.key]or modes.option_first(option).key
if option.key~=mode.placeOption and modes.preset_owns(preset,option)
and modes.option_pick(mode.key,option.key)~=want then
return false
end
end
if mode.target~=nil then
local want=sets.target
local chosen=modes.targetChoice[mode.key]
if want==nil or want=="auto"then

if chosen~=nil and(type(mode.target.auto)=="function"
or chosen~=mode.target.default)then
return false
end
elseif chosen~=tonumber(want)then
return false
end
end
return true
end

function modes.preset_now(key)
local mode=modes.BY_KEY[key]
if mode==nil or type(mode.presets)~="table"then return nil end
for _,preset in ipairs(modes.presets_shown(mode))do
if modes.preset_matches(mode,preset)then return preset end
end
return nil
end

function modes.apply_preset(key,presetKey)
if not OF.perms.can_set_up()then
return false,"Your rank cannot do that.","speedrun"
end
local held=modes.setup_locked(false)
if held~=nil then return false,held end
local mode=modes.BY_KEY[key]
if mode==nil or type(mode.presets)~="table"then return false,"No such game mode."end
local preset=nil
for _,entry in ipairs(modes.presets_shown(mode))do
if entry.key==presetKey then preset=entry end
end
if preset==nil then return false,"No such way to play it."end
local sets=preset.sets or{}
for _,option in ipairs(modes.options_of(mode))do
if option.key~=mode.placeOption and modes.preset_owns(preset,option)then
local ok,why=modes.set_option(key,option.key,sets[option.key]or modes.option_first(option).key)
if not ok then return false,why end
end
end
if mode.target~=nil then
if sets.target==nil or sets.target=="auto"then
modes.targetChoice[key]=nil
else
local ok,why=modes.set_target(key,sets.target)
if not ok then return false,why end
end
end
return true
end

function modes.step_preset(key)
local mode=modes.BY_KEY[key]
local list=modes.presets_shown(mode)
if mode==nil or#list==0 then
return false,"No such game mode."
end
local now=modes.preset_now(key)
local nextIndex=1
for index,preset in ipairs(list)do
if preset==now then nextIndex=index%#list+1 end
end
return modes.apply_preset(key,list[nextIndex].key)
end

modes.SETTING_POPS={
{name="Weapons...",help="the guns, the throwables and the sprint, for everybody this round",
keys={"loadout","bolt","nade","nut","run"},lead="loadout",id="weapons"},
}
function modes.gather_setting_pops(mode,settings)
local panel=OF.panel
local groups={}
for _,g in ipairs(modes.SETTING_POPS)do groups[#groups+1]=g end
for _,g in ipairs(type(mode.settingPops)=="table"and mode.settingPops or{})do groups[#groups+1]=g end
for _,g in ipairs(groups)do
local matchers,leadRow={},nil
for _,optKey in ipairs(g.keys)do
local want="gamemode:"..optKey
matchers[#matchers+1]=function(r)return r.key==want end
end
for _,r in ipairs(settings)do
for _,optKey in ipairs(g.keys)do
if r.key=="gamemode:"..optKey then
r.popKeeps=true
if optKey==g.lead then leadRow=r end
end
end
end
local before=#settings
settings=panel.pop_gather(settings,matchers,OF.lang.t(g.name),OF.lang.t(g.help))
if#settings<before then
for _,r in ipairs(settings)do
if type(r.pop)=="table"and r.key==nil and OF.util.plain(tostring(r.text))==OF.lang.t(g.name)then
local right=type(g.right)=="function"and g.right(mode)or(leadRow and leadRow.right)or nil
if right~=nil then panel.with_right(r,right)end
panel.with_key(r,"gamemode:pop:"..tostring(g.id or g.name))
end
end
end
end
return settings
end

function modes.with_options()
local list={}
for _,mode in ipairs(modes.LIST)do
if#modes.options_of(mode)>0 then table.insert(list,mode)end
end
return list
end

function modes.pack_options(modeKey)
local mode=modes.BY_KEY[modeKey]
local pieces={}
for _,option in ipairs(modes.options_of(mode))do
local picked=modes.option_pick(modeKey,option.key)
if picked~=modes.option_first(option).key then
table.insert(pieces,option.key.."="..picked)
end
end
return table.concat(pieces,";")
end

local optsRaw=nil
local optsParsed={}

local function parsed_options()
local text=gGlobalSyncTable[modes.OPTS_KEY]
if type(text)~="string"then text=""end
if text~=optsRaw then
optsRaw=text
optsParsed={}
for piece in string.gmatch(text,"[^;]+")do
local name,value=string.match(piece,"^([^=]+)=(.+)$")
if name~=nil then optsParsed[name]=value end
end
end
return optsParsed
end

modes.optionsGen=0
function modes.options_changed()
modes.optionsGen=modes.optionsGen+1
end
do
local nowKept={}

modes.optionNowStats={hits=0,mismatches=0}
local function option_now_read(mode,optKey)
local option=modes.option_entry(mode,optKey)
if option==nil then return nil end
local said=parsed_options()[optKey]
for _,choice in ipairs(option.choices)do
if choice.key==said then return said end
end

local alias=option.aliases~=nil and said~=nil and option.aliases[said]or nil
if alias~=nil then return alias end
return modes.option_first(option).key
end
function modes.option_now(optKey)
local mode=modes.current()
local raw=gGlobalSyncTable[modes.OPTS_KEY]
local kept=nowKept[optKey]
if kept~=nil and kept.mode==mode and kept.raw==raw and kept.gen==modes.optionsGen then
local stats=modes.optionNowStats
stats.hits=stats.hits+1
if OF.util.passMemoProbe and option_now_read(mode,optKey)~=kept.ans then
stats.mismatches=stats.mismatches+1
end
return kept.ans
end
local gen=modes.optionsGen
local ans=option_now_read(mode,optKey)
if optKey~=nil then
if kept==nil then
kept={}
nowKept[optKey]=kept
end
kept.mode,kept.raw,kept.gen,kept.ans=mode,raw,gen,ans
end
return ans
end
end

function modes.settle_option(optKey,value)
if not OF.util.is_host()or type(optKey)~="string"or type(value)~="string"then return nil end
local text=gGlobalSyncTable[modes.OPTS_KEY]
if type(text)~="string"then text=""end
local said=string.match(";"..text,";"..optKey.."=([^;]*)")
if said~=nil and said~="auto"then return said end
local kept={}
for piece in string.gmatch(text,"[^;]+")do
if string.sub(piece,1,#optKey+1)~=optKey.."="then kept[#kept+1]=piece end
end
kept[#kept+1]=optKey.."="..value
OF.util.publish(modes.OPTS_KEY,table.concat(kept,";"))
return value
end

function modes.option_is(optKey,value)
return modes.option_now(optKey)==value
end

function modes.option_showing(modeKey,optKey)
local current=modes.current()
if current~=nil and current.key==modeKey
and modes.state()~=modes.OFF then
local said=modes.option_now(optKey)
if said~=nil then return said end
end
return modes.option_pick(modeKey,optKey)
end

function modes.set_level(entry)
if entry~=nil and modes.setup_locked(true)~=nil then return false end
if entry==nil then
modes.levelChoice=nil
return true
end
if entry.level==nil then return false end
modes.levelChoice={
level=entry.level,
area=entry.area or 1,
act=entry.act or 1,
name=entry.name or"somewhere",
}
modes.arenaChoice=nil
return true
end

function modes.find_level(text)
local needle=string.lower(text or"")
if needle==""then return nil end
if not OF.util.asks(OF.util,"level_groups")then return nil end

local best=nil
for _,group in ipairs(OF.util.level_groups())do
for _,entry in ipairs(OF.util.levels_in_group(group))do
local name=string.lower(entry.name or"")
if name==needle then return entry end

if string.find(name,needle,1,true)~=nil then
if best==nil or#name<#(best.name or"")then best=entry end
end
end
end
return best
end

function modes.level_label()
if modes.levelChoice==nil then return"where we are"end
return modes.levelChoice.name
end

modes.MAP_KINDS={"arenas","anywhere","own","surveyed","none"}

local KIND_WORDS={}
for _,kind in ipairs(modes.MAP_KINDS)do KIND_WORDS[kind]=true end

modes.ARENA_SET={
"bowser1","bowser2","bowser3",

"desert_cage","ice_donut","the_plate",
"wmotr","aquarium","cotmc","tower",
}

modes.TILE_ARENAS={
"bowser1","bowser2","bowser3",
"desert_cage","ice_donut","the_plate",
"wmotr","tower",
}

modes.NO_ROUND_HERE={}

function modes.round_refused_here(level)
if level==nil then return nil end
return modes.NO_ROUND_HERE[level]
end

modes.LEVEL_DRESS={}
if LEVEL_SA~=nil then modes.LEVEL_DRESS[LEVEL_SA]="water=5,softland=1"end
if LEVEL_COTMC~=nil then modes.LEVEL_DRESS[LEVEL_COTMC]="water=5,softland=1"end

function modes.level_dress(level)
if level==nil then return nil end
return modes.LEVEL_DRESS[level]
end

function modes.fold_dress(base,extra)
base=type(base)=="string"and base or""
if type(extra)~="string"or extra==""then return base end
local have={}
for piece in string.gmatch(base,"[^,]+")do have[piece]=true end
local out=base
for piece in string.gmatch(extra,"[^,]+")do
if not have[piece]then
out=(out=="")and piece or(out..","..piece)
have[piece]=true
end
end
return out
end

function modes.round_level_for(mode,arenaKey,place,np)
if arenaKey~=nil and arenaKey~=""then
local room=OF.util.asks(OF.arena,"find")and OF.arena.find(arenaKey)or nil
return type(room)=="table"and room.level or nil
end
if type(place)=="table"and place.level~=nil then return place.level end
if mode==nil or modes.owns_its_place(mode)then return nil end
np=np or(gNetworkPlayers~=nil and gNetworkPlayers[0]or nil)
if np==nil then return nil end
local here=np.currLevelNum
if here==nil or here==0 then return nil end
return here
end

modes.LEVELS_OFF={LEVEL_JRB,LEVEL_DDD}
modes.LEVELS_OFF_KEPT_BY={prophunt=true,hideseek=true}

modes.SHOOTER_LEVELS_OFF={LEVEL_WDW}
function modes.shooter_level_off(modeKey,level)
local family=modes.FIRSTPERSON_MODES
if type(family)~="table"or not family[modeKey]then return false end
for _,out in ipairs(modes.SHOOTER_LEVELS_OFF)do
if out~=nil and out==level then return true end
end
return false
end

function modes.level_off(modeKey,level)
if level==nil or modeKey==nil then return false end
if modes.shooter_level_off(modeKey,level)then return true end
if modes.LEVELS_OFF_KEPT_BY[modes.maps_key(modeKey)]then return false end
for _,out in ipairs(modes.LEVELS_OFF)do
if out~=nil and out==level then return true end
end
return false
end

modes.ROOMS_OFF={{level=LEVEL_THI,area=3}}

modes.VENUES_OFF={littlemoon=true}

function modes.venue_off(place)
return type(place)=="table"and place.key~=nil and modes.VENUES_OFF[place.key]==true
end

function modes.room_off(level,area)
if level==nil then return false end
for _,out in ipairs(modes.ROOMS_OFF)do
if out.level==level and(out.area or 1)==(area or 1)then return true end
end
return false
end

function modes.room_out(modeKey,level,area,arenaKey)
if modes.level_off(modeKey,level)then return true end
if modes.room_off(level,area)then return true end
local mode=modeKey~=nil and modes.BY_KEY~=nil and modes.BY_KEY[modeKey]
or nil
if mode==nil or type(mode.roomsOut)~="table"then return false end
for _,out in ipairs(mode.roomsOut)do
if type(out)=="string"then
if arenaKey~=nil and out==arenaKey then return true end
if level~=nil and arenaKey==nil
and OF.util.asks(OF.arena,"find")then
local row=OF.arena.find(out)
if row~=nil and row.level~=nil and row.level==level
and(row.area or 1)==(area or 1)then
return true
end
end
elseif type(out)=="table"and level~=nil
and out.level==level and(out.area or 1)==(area or 1)then
return true
end
end
return false
end

function modes.hack_ready(mode)
if mode==nil or mode.hackOk~=true then return false end
if mode.openCourses==true and modes.maps_of(mode)=="surveyed"then
return mode.key~=nil and modes.BY_KEY[mode.key]==mode and modes.plays_open(mode.key)
end
return true
end

function modes.hack_levels(modeKey,first)
local out={}
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil
if mode==nil or OF.LEVELS==nil or modes.owns_its_place(mode)then return out end
if modes.maps_of(mode)~="surveyed"or not modes.hack_ready(mode)then return out end
if not(OF.util.asks(OF.romhack,"active")and OF.romhack.active())then return out end
for _,entry in ipairs(OF.LEVELS)do
local area=entry.area or 1
if entry.group=="Courses"and not OF.romhack.vanilla(entry.level)
and modes.round_refused_here(entry.level)==nil
and not modes.level_off(modeKey,entry.level)then
table.insert(out,{
level=entry.level,area=area,
act=entry.act or 1,name=entry.name,hack=true,
})
if first then return out end
end
end
return out
end

function modes.hack_allows(mode,level)
if modes.hack_ready(mode)then return true end
if not OF.util.asks(OF.romhack,"place_ok")then return true end
return OF.romhack.place_ok(level)==true
end

function modes.course_levels(modeKey,first)
local out={}
if OF.LEVELS==nil then return out end

local mode=modeKey~=nil and modes.BY_KEY~=nil and modes.BY_KEY[modeKey]or nil
local extra={}
for _,room in ipairs((mode~=nil and mode.levelsIn)or{})do
if type(room)=="table"and room.level~=nil then
extra[tostring(room.level)..":"..tostring(room.area or 1)]=true
end
end

local coursesToo=mode==nil or mode.levelsOnly~=true
for _,entry in ipairs(OF.LEVELS)do
if((coursesToo and entry.group=="Courses")
or extra[tostring(entry.level)..":"..tostring(entry.area or 1)])
and modes.round_refused_here(entry.level)==nil
and modes.hack_allows(mode,entry.level)
and not modes.room_out(modeKey,entry.level,entry.area or 1)then
table.insert(out,{
level=entry.level,area=entry.area or 1,
act=entry.act or 1,name=entry.name,
})
if first then return out end
end
end
return out
end

function modes.takes_main_courses(modeKey)
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil
if mode==nil then return false end
if modes.owns_its_place(mode)then return false end
return mode.mainCourses==true
end

function modes.our_map_levels(modeKey)
local out={}
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil
if mode==nil or type(mode.ourMaps)~="table"or modes.owns_its_place(mode)then return out end
if not OF.util.asks(OF.util,"modemap_union")or not OF.util.asks(OF.arena,"find")then
return out
end
local wanted={}
for _,key in ipairs(mode.ourMaps)do wanted[key]=true end
local function built_for(entry)
local place=entry.key~=nil and OF.arena.find(entry.key)or nil
for _,key in ipairs((place~=nil and place.suits)or{})do
if wanted[key]then return true end
end
return false
end
local seen={}
for _,entry in ipairs(OF.util.modemap_union())do
local at=tostring(entry.level)..":"..tostring(entry.area or 1)
if not seen[at]and built_for(entry)and modes.accepts_level(modeKey,entry)then
seen[at]=true
table.insert(out,{level=entry.level,area=entry.area or 1,
act=entry.act or 1,name=entry.name})
end
end
return out
end

function modes.plays_open(modeKey)
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil
if mode==nil or mode.openCourses~=true then return false end
if modes.owns_its_place(mode)then return false end
return not modes.sides_wanted(mode)
end

function modes.nowhere_to_play(modeKey)
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil

if mode~=nil and not modes.owns_its_place(mode)and modes.pack_maps_missing(modeKey)
and not modes.has_offered_place(modeKey)then
return OF.lang.t(OF.mappacks.MAP_REASON)
end

if mode~=nil and not modes.owns_its_place(mode)and OF.util.asks(OF.mappacks,"switched_off_for")
and not modes.has_offered_place(modeKey)then
local _,keys=modes.maps_of(mode)
if OF.mappacks.switched_off_for(modeKey,keys)then return OF.lang.t(OF.mappacks.OVERRIDE_REASON)end
end

if mode~=nil and type(mode.studioTracksOnly)=="string"
and not modes.has_offered_place(modeKey)then
return OF.lang.t(mode.studioTracksOnly)
end
if mode==nil or modes.owns_its_place(mode)then return nil end
if modes.has_offered_place(modeKey)then return nil end
local kind=modes.maps_of(mode)
if kind=="surveyed"then

if OF.util.asks(OF.romhack,"active")and OF.romhack.active()then
local np=modes.anchor_np()
local _,why=OF.romhack.place_ok(np~=nil and np.currLevelNum or nil)
return OF.lang.t(why or"needs the original level (a romhack replaced it)")
end
return OF.lang.t("Nowhere has been surveyed for this yet.")
end

if kind=="anywhere"then
local np=modes.anchor_np()
if np==nil or np.currLevelNum==nil or np.currLevelNum==0 then return nil end
if modes.accepts_level(modeKey,{level=np.currLevelNum,
area=np.currAreaIndex or 1})then
return nil
end
return OF.lang.t("This mode is not played on this map - pick one of its maps.")
end

return nil
end

function modes.open_need(players)
local count=math.max(1,math.min(tonumber(players)or MAX_PLAYERS,
MAX_PLAYERS))
return count+math.ceil(count/2)
end

function modes.open_players()
if not OF.util.asks(OF.util,"connected_players")then return MAX_PLAYERS end
return math.max(1,#OF.util.connected_players())
end

function modes.course_ground(level,area)
local byLevel=OF.COURSE_GROUND~=nil and OF.COURSE_GROUND[level]or nil
local packed=byLevel~=nil and byLevel[area or 1]or nil
if type(packed)~="string"then return{}end
return modes.unpack_points(packed)
end

do
local countOf={}
function modes.course_ground_count(level,area)
local byLevel=OF.COURSE_GROUND~=nil and OF.COURSE_GROUND[level]or nil
local packed=byLevel~=nil and byLevel[area or 1]or nil
if type(packed)~="string"then return 0 end
local count=countOf[packed]
if count==nil then
count=#modes.unpack_points(packed)
countOf[packed]=count
end
return count
end
end

function modes.open_levels(players,modeKey,first)
local out={}
if OF.LEVELS==nil then return out end
local need=modes.open_need(players or modes.open_players())
for _,entry in ipairs(OF.LEVELS)do
local area=entry.area or 1
if modes.round_refused_here(entry.level)==nil
and modes.course_ground_count(entry.level,area)>=need
and not modes.room_out(modeKey,entry.level,area)then
table.insert(out,{
level=entry.level,area=area,
act=entry.act or 1,name=entry.name,
})
if first then return out end
end
end

for _,entry in ipairs(modes.hack_levels(modeKey,first))do
table.insert(out,entry)
if first then return out end
end
return out
end

function modes.owns_its_place(mode)
if mode==nil then return false end
return mode.startPlace~=nil or mode.wholeGame==true
or mode.noArena==true
end

function modes.maps_of(mode)
if mode==nil then return"anywhere",nil end
local declared=mode.maps
if type(declared)=="table"then

local lead=declared[1]
if type(lead)=="string"and KIND_WORDS[lead]then
local keys={}
for index=2,#declared do
table.insert(keys,declared[index])
end
return lead,keys
end
return"arenas",declared
end
if declared=="own"then return"own",nil end
if declared=="arenas"then return"arenas",nil end
if declared=="surveyed"then return"surveyed",nil end
if declared=="none"then return"none",nil end
return"anywhere",nil
end

function modes.is_destination(level,area)
if OF.LEVELS==nil then return true end
for _,entry in ipairs(OF.LEVELS)do
if entry.level==level and(entry.area or 1)==(area or 1)then
return true
end
end
return false
end

function modes.surveyed_levels(modeKey,first)
local mode=modes.BY_KEY[modeKey]

if mode==nil or mode.studioTracksOnly~=nil then return{}end
local wanted=mode.surveyKeys
if type(wanted)~="table"or#wanted==0 then return{}end

local takenOut={}
for _,room in ipairs(mode.surveyOut or{})do
if type(room)=="table"and room.level~=nil then
takenOut[tostring(room.level)..":"
..tostring(room.area or 1)]=true
end
end

local rooms={}
for _,source in ipairs({modes.SURVEYED,modes.SURVEY_SUGGESTED or{}})do
for level,areas in pairs(source)do
rooms[level]=rooms[level]or{}
for area in pairs(areas)do
rooms[level][area]=modes.survey_set(level,area)
end
end
end
local out={}
for level,areas in pairs(rooms)do
for area,keys in pairs(areas)do

if type(keys)=="table"
and modes.round_refused_here(level)==nil
and modes.is_destination(level,area)
and not modes.level_off(modeKey,level)
and not modes.room_off(level,area)
and not takenOut[tostring(level)..":"..tostring(area)]then
local all=true
for _,key in ipairs(wanted)do
local held=keys[key]
if key=="points"then
if type(held)~="table"or#held<3 then all=false end
elseif type(held)~="table"then
all=false
end
end
if all then
table.insert(out,{
level=level,area=area,act=1,

name=OF.util.level_name(level,area)
or("Level "..tostring(level)),
})
if first then return out end
end
end
end
end

table.sort(out,function(a,b)
if a.name~=b.name then return a.name<b.name end
return a.area<b.area
end)

for _,entry in ipairs(modes.plays_open(modeKey)and{}or modes.hack_levels(modeKey,first))do
table.insert(out,entry)
if first then return out end
end

local also=modes.maps_also(modeKey)
if also~=nil then
local have={}
for _,entry in ipairs(out)do
have[tostring(entry.level)..":"..tostring(entry.area or 1)]=true
end
local more=modes.plays_open(also)and modes.open_levels(nil,also)or modes.surveyed_levels(also)
for _,entry in ipairs(more)do
local key=tostring(entry.level)..":"..tostring(entry.area or 1)
if not have[key]and not takenOut[key]and not modes.level_off(modeKey,entry.level)
and modes.also_holds(modes.survey_set(entry.level,entry.area or 1),modeKey)then
have[key]=true
table.insert(out,{level=entry.level,area=entry.area or 1,act=1,
name=entry.name})
if first then return out end
end
end
end
return out
end

function modes.studio_race_venue(place)
if place==nil or place.venue~=true then return false end
local layouts=OF.venues~=nil and OF.venues.LAYOUTS or nil
local layout=type(layouts)=="table"and layouts[place.key]or nil
if type(layout)~="table"then return false end

if layout.studioTrack==true then return true end
for _,row in ipairs(type(layout.markers)=="table"and layout.markers or{})do
if type(row)=="table"and row[1]==1 then return true end
end
return false
end

function modes.venue_offerable(place)
if place==nil or place.venue~=true then return true end
local layouts=OF.venues~=nil and OF.venues.LAYOUTS or nil
local layout=type(layouts)=="table"and layouts[place.key]or nil
if type(layout)~="table"or layout.faults~=0 then return false end

if OF.util.asks(OF.venues,"standable")and not OF.venues.standable(place.key)then return false end
return true
end

function modes.maps_key(modeKey)
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil
local from=mode~=nil and mode.mapsFrom or nil
if type(from)=="string"and modes.BY_KEY[from]~=nil then return from end
return modeKey
end

function modes.maps_also(modeKey)
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil
local also=mode~=nil and mode.mapsAlso or nil
if type(also)=="function"then
local ok,said=pcall(also)
also=ok and said or nil
end
if type(also)=="string"and also~=modeKey and modes.BY_KEY[also]~=nil then return also end
return nil
end

function modes.also_holds(set,modeKey)
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil
if type(set)~="table"or mode==nil then return false end
local all=true
for _,key in ipairs(type(mode.surveyKeys)=="table"and mode.surveyKeys or{})do
if type(set[key])~="table"then all=false end
end
if all then return true end
local points=set.points
return type(points)=="table"and#points>=2
end

function modes.also_fits(place,modeKey)
if type(place)~="table"then return false end
local layouts=OF.venues~=nil and OF.venues.LAYOUTS or nil
local layout=type(layouts)=="table"and layouts[place.key]or nil
local survey=type(layout)=="table"and layout.survey or nil
return modes.also_holds(survey,modeKey)
end

local function kept_off(place,modeKey,plain)
if modeKey==nil or place==nil then return false end

local also=not plain and modes.maps_also(modeKey)or nil
if also~=nil and not kept_off(place,also,true)and modes.also_fits(place,modeKey)then
local named=false
for _,key in ipairs(place.notFor or{})do
if key==modeKey then named=true end
end
if not named then return false end
end
modeKey=modes.maps_key(modeKey)
if not modes.venue_offerable(place)then return true end
if modes.venue_off(place)then return true end
for _,key in ipairs(place.notFor or{})do
if key==modeKey then return true end
end

if type(place.onlyFor)=="table"then
for _,key in ipairs(place.onlyFor)do
if key==modeKey then return false end
end
return true
end

if modes.venue_by_family(place)then
return not modes.venue_fits(place,modeKey)
end
return false
end

modes.VENUE_FAMILIES={
shooter={"shooter","oitc","gungame","infected","rocketarena","wanted","assassins","laststanding",
"crown","coinrush","greendemon","bank","bounty",

"fuserush"},
objective={"ctf","oneflag","domination","koth","football","volleyball",
"copsandrobbers","dodgeball",

"frosttag",

"fastbreak",

"icehockey",

"golf",

"tennis",

"beaconwar",

"railhaul"},
knockoff={"sumo","knockout","bumperballs","chompfever","drumroll","megarampage",
"hotpotato","deflect"},
race={"shellrace","shellbattle","downhill","line","flood",

"skytumble",

"plunge",

"skyrally"},
hide={"hideseek","sardines","prophunt","manhunt","rabbitchase",
"hideballoon"},
party={"bombsaway","bombxing","booksquirm","lavaleave","hotrope","blizzard",
"blast","glassbridge","spots","blastgrid",
"bombsort","flyguy","lakitu","hexheat","lasttile",

"wallrush"},
course={"onoffclimb","silverfive","course"},
}

modes.NO_VENUE={football=true,volleyball=true}

function modes.venue_family_of(modeKey)
local mode=modes.BY_KEY[modeKey]
if mode~=nil and type(mode.venueFamily)=="string"then return mode.venueFamily end
for family,keys in pairs(modes.VENUE_FAMILIES)do
for _,key in ipairs(keys)do
if key==modeKey then return family end
end
end
return nil
end

function modes.venue_by_family(place)
return type(place)=="table"and place.venue==true
and type(place.onlyFor)~="table"and type(place.notFor)=="table"
end

function modes.venue_fits(place,modeKey)
if not modes.venue_by_family(place)then return false end
local mode=modes.BY_KEY[modeKey]
if mode==nil or modes.NO_VENUE[modeKey]then return false end
if modes.venue_family_of(modeKey)~=(place.family or"shooter")then return false end
local kind=modes.maps_of(mode)
if kind=="own"or kind=="none"then return false end
local layouts=OF.venues~=nil and OF.venues.LAYOUTS or nil
local layout=type(layouts)=="table"and layouts[place.key]or nil
local survey=type(layout)=="table"and type(layout.survey)=="table"
and layout.survey or{}
for _,name in ipairs(type(mode.surveyKeys)=="table"and mode.surveyKeys or{})do
if name~="points"then
local rows=survey[name]
if type(rows)~="table"or#rows==0 then return false end
end
end
return true
end

function modes.offered_to_nobody(place)
if type(place)~="table"or place.level==nil then return false end
if not OF.util.asks(OF.arena,"find")then return false end
for _,row in ipairs(OF.arena.PLACES or{})do

local level=row.level
if level~=nil and level==place.level
and(row.area or 1)==(place.area or 1)
and type(row.onlyFor)=="table"and#row.onlyFor==0 then
return true
end
end
return false
end

modes.KIT_MARKS={"ctfRed","ctfBlue","sdSiteA","sdSiteB","triRed","triBlue","triGreen"}

function modes.kit_map(place)
if type(place)~="table"or place.venue~=true then return false end
local layouts=OF.venues~=nil and OF.venues.LAYOUTS or nil
local layout=type(layouts)=="table"and layouts[place.key]or nil
local survey=type(layout)=="table"and layout.survey or nil
if type(survey)~="table"then return false end
for _,name in ipairs(modes.KIT_MARKS)do
if type(survey[name])~="table"or#survey[name]==0 then return false end
end
return true
end

function modes.venue_names(place,modeKey)
if place==nil or modeKey==nil or place.venue~=true then return false end

local mode=modes.BY_KEY[modeKey]
if mode~=nil and mode.noVenues==true then return false end

if mode~=nil and mode.ownMapsOnly==true then
local only,mine,mixed=place.onlyFor,false,false
if type(only)~="table"then return false end
for _,k in ipairs(only)do
if k==modeKey then
mine=true
elseif type(mode.ownMapsShare)~="table"or mode.ownMapsShare[k]~=true then
mixed=true
end
end
return mine and(not mixed or modes.kit_map(place))
end

local also=modes.maps_also(modeKey)
if also~=nil and modes.venue_names(place,also)and modes.also_fits(place,modeKey)then
return true
end
modeKey=modes.maps_key(modeKey)

if modes.venue_by_family(place)then
return modes.venue_fits(place,modeKey)and not kept_off(place,modeKey)
end
if type(place.onlyFor)~="table"then return false end
for _,key in ipairs(place.onlyFor)do
if key==modeKey then return true end
end
return false
end

function modes.pack_maps_missing(modeKey)
local MP=OF.mappacks
if not OF.util.asks(MP,"lacks_maps")or not MP.lacks_maps()then return false end
local mode=modes.BY_KEY[modeKey]
local kind=modes.maps_of(mode)
if mode==nil or kind=="own"or kind=="none"or kind=="anywhere"then return false end
return#modes.rooms_for(modeKey)==0
end

function modes.rooms_for(modeKey,usable)
local mode=modes.BY_KEY[modeKey]
local kind,keys=modes.maps_of(mode)
if kind=="own"or kind=="none"then return{}end
if not OF.util.asks(OF.arena,"find")then return{}end
local studioOnly=mode~=nil and mode.studioTracksOnly~=nil

if kind=="surveyed"and(keys==nil or#keys==0)then keys={}end

local wanted=nil
if keys~=nil then
wanted={}
for _,key in ipairs(keys)do wanted[key]=true end
end

local found=false
local out={}
for _,place in ipairs(OF.arena.PLACES or{})do

if(wanted==nil or wanted[place.key]or modes.venue_names(place,modeKey))
and not(OF.util.asks(OF.mappacks,"gone")and OF.mappacks.gone(place))
and(type(place.onlyModes)~="table"or place.onlyModes[modeKey]==true)
and modes.round_refused_here(place.level)==nil
and not kept_off(place,modeKey)
and not modes.room_out(modeKey,place.level,place.area or 1,
place.key)
and(not studioOnly or modes.studio_race_venue(place))then
if usable==nil then
table.insert(out,place)
elseif usable(place)then
return{place}
else
found=true
end
end
end

if#out==0 and not found and mode~=nil and type(mode.fallbackRooms)=="table"
and keys~=nil then
local again={}
for _,key in ipairs(mode.fallbackRooms)do again[key]=true end
for _,place in ipairs(OF.arena.PLACES or{})do
if again[place.key]and place.hidden~=true
and(type(place.onlyModes)~="table"or place.onlyModes[modeKey]==true)
and modes.round_refused_here(place.level)==nil
and not kept_off(place,modeKey)
and not modes.room_out(modeKey,place.level,place.area or 1,place.key)
and(usable==nil or usable(place))then
table.insert(out,place)
if usable~=nil then return out end
end
end
end
return out
end

function modes.takes_any_level(modeKey)
return(modes.maps_of(modes.BY_KEY[modeKey]))=="anywhere"
end

function modes.accepts_arena(modeKey,arenaKey)
if arenaKey==nil or arenaKey==""then return true end
if modeKey==nil or modes.BY_KEY[modeKey]==nil then return true end
for _,room in ipairs(modes.rooms_for(modeKey))do
if room.key==arenaKey then return true end
end
return false
end

function modes.vanilla_ok(mode,level)
if mode==nil or mode.vanillaOnly~=true or type(level)~="number"then return true end
return level>=0 and level<(LEVEL_COUNT or 39)
end

function modes.accepts_level(modeKey,place)
if place==nil or place.level==nil then return true end

local pin=OF.util.asks(OF.groups,"pinned_place")and OF.groups.pinned_place()or nil
if pin~=nil then
return place.level==pin.level and modes.hack_ready(modeKey~=nil and modes.BY_KEY[modeKey]or nil)
end

if modes.round_refused_here(place.level)~=nil then return false end
if modes.room_off(place.level,place.area or 1)then return false end
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil
if mode==nil then return true end
if not modes.vanilla_ok(mode,place.level)then return false end

if modes.maps_of(mode)=="surveyed"and not modes.hack_allows(mode,place.level)then
return false
end

if modes.offered_to_nobody(place)then return false end

for _,room in ipairs((OF.arena and OF.arena.PLACES)or{})do
if room.venue==true and room.level==place.level
and(not modes.venue_offerable(room)or modes.venue_off(room))then
return false
end
end

if modes.takes_any_level(modeKey)then
return not modes.room_out(modeKey,place.level,place.area or 1)
end

if modes.takes_main_courses(modeKey)then
for _,entry in ipairs(modes.course_levels(modeKey))do
if entry.level==place.level
and(entry.area or 1)==(place.area or 1)then
return true
end
end
end

local list=nil
if modes.plays_open(modeKey)then
list=modes.open_levels(nil,modeKey)
elseif modes.maps_of(mode)=="surveyed"then
list=modes.surveyed_levels(modeKey)
end
for _,entry in ipairs(list or{})do
if entry.level==place.level
and(entry.area or 1)==(place.area or 1)then
return true
end
end

return modes.open_pick_kept(modeKey,place)
end

function modes.open_pick_kept(modeKey,place)
if place==nil or place.level==nil or not modes.plays_open(modeKey)then
return false
end
local held=modes.levelChoice
if held==nil or held.level~=place.level
or(held.area or 1)~=(place.area or 1)then
return false
end
for _,entry in ipairs(modes.open_levels(1,modeKey))do
if entry.level==place.level
and(entry.area or 1)==(place.area or 1)then
return true
end
end
return false
end

function modes.open_pick_outgrown(modeKey,place)
if not modes.open_pick_kept(modeKey,place)then return false end
for _,entry in ipairs(modes.open_levels(nil,modeKey))do
if entry.level==place.level
and(entry.area or 1)==(place.area or 1)then
return false
end
end
return true
end

function modes.place_for(modeKey)
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil
local arenaKey=modes.arenaChoice
local place=modes.levelChoice
if arenaKey==""then arenaKey=nil end
if place~=nil and place.level==nil then place=nil end

if mode==nil then
if arenaKey~=nil then return"arena",arenaKey end
if place~=nil then return"level",place end
return nil
end

if modes.owns_its_place(mode)then return nil end

if arenaKey~=nil then
if modes.accepts_arena(modeKey,arenaKey)then return"arena",arenaKey end
return nil
end

if place~=nil then
if modes.accepts_level(modeKey,place)then return"level",place end
return nil
end

return nil
end

function modes.place_label(modeKey)
local what,value=modes.place_for(modeKey)
if what==nil then what,value=modes.default_place(modeKey)end
if what=="level"then
return(value~=nil and value.name)or"where we are"
end
if what=="arena"then
if OF.arena==nil then return"where we are"end
return OF.arena.name_of(value)or"where we are"
end
return"where we are"
end

function modes.place_adrift(modeKey)
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil
if mode==nil then return nil end
if modes.place_for(modeKey)~=nil then return nil end
if modes.arenaChoice~=nil and modes.arenaChoice~=""then
return modes.arena_label()
end
if modes.levelChoice~=nil then return modes.level_label()end
return nil
end

function modes.offered_places(modeKey)
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil
if mode==nil then return{}end
local kind=modes.maps_of(mode)

local out={}

if modes.plays_open(modeKey)then
for _,entry in ipairs(modes.open_levels(nil,modeKey))do
table.insert(out,{what="level",value=entry,
level=entry.level,area=entry.area or 1})
end
elseif kind=="surveyed"then
for _,entry in ipairs(modes.surveyed_levels(modeKey))do
table.insert(out,{what="level",value=entry,
level=entry.level,area=entry.area or 1})
end
end

if modes.takes_main_courses(modeKey)then
for _,entry in ipairs(modes.main_courses_listed(modeKey))do
table.insert(out,{what="level",value=entry,
level=entry.level,area=entry.area or 1})
end
end

for _,room in ipairs(modes.rooms_for(modeKey))do
if modes.room_offerable(room)then
table.insert(out,{what="arena",value=room.key,
level=room.level,area=room.area or 1})
end
end
if mode.vanillaOnly==true then
for index=#out,1,-1 do
if not modes.vanilla_ok(mode,out[index].level)then table.remove(out,index)end
end
end
return out
end

function modes.main_courses_listed(modeKey)
local courses=modes.course_levels(modeKey)
if not modes.plays_open(modeKey)then return courses end
local wide={}
for _,entry in ipairs(modes.open_levels(nil,modeKey))do
wide[tostring(entry.level)..":"..tostring(entry.area or 1)]=true
end
local out={}
for _,entry in ipairs(courses)do
if not wide[tostring(entry.level)..":"..tostring(entry.area or 1)]then
out[#out+1]=entry
end
end
return out
end

function modes.room_offerable(room)
local missing=OF.util.asks(OF.arena,"custom_missing")
and OF.arena.custom_missing(room)or nil

if room.level~=nil and OF.util.asks(OF.romhack,"vanilla")
and not OF.romhack.vanilla(room.level)then
return false
end
return missing==nil and room.level~=nil
end

function modes.has_offered_place(modeKey)
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil
if mode==nil then return false end
if modes.plays_open(modeKey)then
if#modes.open_levels(nil,modeKey,true)>0 then return true end
elseif modes.maps_of(mode)=="surveyed"then
if#modes.surveyed_levels(modeKey,true)>0 then return true end
end
if modes.takes_main_courses(modeKey)
and#modes.course_levels(modeKey,true)>0 then
return true
end
for _,room in ipairs(modes.rooms_for(modeKey,modes.room_offerable))do
if modes.room_offerable(room)then return true end
end
return false
end

function modes.default_place(modeKey)
local mode=modeKey~=nil and modes.BY_KEY[modeKey]or nil
if mode==nil then return nil end
if modes.owns_its_place(mode)then return nil end

local offered={}
for _,entry in ipairs(modes.offered_places(modeKey))do

if not(mode.noSweep==true and entry.what=="arena")then
table.insert(offered,entry)
end
end
if#offered==0 then return nil end

return offered[1].what,offered[1].value,false
end

modes.placeDoor="gamemodes"
function modes.place_door()
local page=modes.placeDoor
if page==nil or page==""then return"gamemodes"end
return page
end

do
modes.CONTRACT_REQUIRED=true
modes.contractFaults={}

local function any_string(v)return type(v)=="string"and v~=""end
local CONTRACT_KEYS={
group=function(v)return v=="MODE"or v=="RUN"end,
late=function(v)
return v=="play"or v=="watch"
or(type(v)=="string"and string.match(v,"^role:[%w_]+$")~=nil)
end,
leaves=function(v)return type(v)=="function"end,
death=function(v)return v=="fake"or v=="engine"or v=="none"end,

respawn=function(v)
return v=="team"or v=="base"or v=="ffa"or v=="world"or v=="own"
end,
world=function(v)return v=="hub"or v=="course"or v=="venue"or v=="forge"end,
forge=function(v)return v==false or v=="map"end,
emotes=function(v)return v=="wheel"or v=="off"or v=="figure"end,
face=function(v)return v=="camera"end,
victory=function(v)return v=="stand"or v=="sit"or v=="off"or v=="figure"end,
endStats=function(v)
if type(v)~="table"or#v>3 then return false end
for k,s in pairs(v)do
if type(k)~="number"or not any_string(s)then return false end
end
return true
end,
nameTag=function(v)return v=="engine"or v=="own"or v=="off"end,
nameTagDraw=function(v)return type(v)=="function"end,
controls=function(v)
if type(v)~="table"then return false end
for k,row in pairs(v)do
if type(k)~="number"or type(row)~="table"or not any_string(row.button)
or not any_string(row.text)then
return false
end
end
return true
end,
rules=any_string,
afk=function(v)return v==false or(type(v)=="number"and v>=10)end,
teamScore=function(v)return type(v)=="boolean"end,

syncKeys=function(v)
if type(v)~="table"then return false end
for _,key in ipairs(v)do
if type(key)~="string"or string.match(key,"^ofM_[%w_]+$")==nil then return false end
end
return true
end,
}
modes.CONTRACT_KEYS=CONTRACT_KEYS

modes.OWN_DESIGN={orbfeast=true,coilclash=true,neonwake=true,patchwork=true}
modes.FIGURE={noodlebrawl=true}
modes.FLAT={knockout=true,swingback=true,noodlebrawl=true}
modes.SEATED_WIN={lastspark=true,crookedhand=true,tabletop=true}

local function noop_leaves()end

function modes.contract_value(mode,key)
if mode==nil then return nil end
local c=type(mode.contract)=="table"and mode.contract or nil
if c~=nil and c[key]~=nil then return c[key]end
local k=mode.key
if key=="group"then return"MODE"end
if key=="late"then
if type(mode.late_join)=="function"and not modes.refuses_latecomers(k)then return"play"end
return"watch"
end
if key=="leaves"then return noop_leaves end
if key=="death"then
if type(mode.death_place)=="function"then return"fake"end
return"engine"
end
if key=="respawn"then
if type(mode.death_place)=="function"then return"own"end
return"world"
end
if key=="forge"then return false end
if key=="emotes"then
if modes.OWN_DESIGN[k]then return"off"end
if modes.FIGURE[k]then return"figure"end
return"wheel"
end
if key=="face"then return modes.FLAT[k]and"camera"or nil end
if key=="victory"then
if modes.OWN_DESIGN[k]then return"off"end
if modes.SEATED_WIN[k]then return"sit"end
if modes.FIGURE[k]then return"figure"end
return"stand"
end
if key=="nameTag"then return"engine"end
if key=="afk"then
if mode.idleExempt==true or(OF.idle~=nil and type(OF.idle.IDLE_EXEMPT)=="table"
and OF.idle.IDLE_EXEMPT[k])then
return false
end
return 180
end
if key=="teamScore"then return mode.teams==true end
return nil
end

function modes.check_contract(mode)
if type(mode)~="table"or not any_string(mode.key)then return false,"no key"end
local c=mode.contract
if c==nil then
if modes.CONTRACT_REQUIRED then return false,"no contract"end
return true
end
if type(c)~="table"then return false,"contract is not a table"end
for key,value in pairs(c)do
local test=CONTRACT_KEYS[key]
if test==nil then return false,"unknown contract key '"..tostring(key).."'"end
local ok,fine=pcall(test,value)
if not ok or not fine then
return false,"contract key '"..tostring(key).."' has a value it cannot take"
end
end
if c.leaves==nil and modes.CONTRACT_REQUIRED then return false,"contract has no leaves()"end
if c.nameTag=="own"and type(c.nameTagDraw)~="function"then
return false,"nameTag 'own' without nameTagDraw"
end
return true
end

function modes.hook(mode,hookType,fn,seat,opts)
local key=type(mode)=="table"and mode.key or mode
local group="MODE"
if type(mode)=="table"and modes.contract_value(mode,"group")=="RUN"then group="RUN"end

if hookType==HOOK_ON_MODS_LOADED then return hook_event(hookType,fn,{group="any",seat=seat})end
local scope={group=group,mode=key,seat=seat}
if type(opts)=="table"then
scope.route,scope.busy,scope.busyOf,scope.when=opts.route,opts.busy,opts.busyOf,opts.when
end
return hook_event(hookType,fn,scope)
end

function modes.player_left(info)
if not OF.util.is_host()or type(info)~="table"then return false end
if OF.groups==nil or info.group~=OF.groups.MODE then return false end
local mode=modes.current()
if mode==nil or modes.state()==modes.OFF then return false end
local fn=modes.contract_value(mode,"leaves")
local heard=false
if type(fn)=="function"and fn~=noop_leaves then
OF.util.report(pcall(fn,info.localIndex,info.why))
heard=true
end

if modes.flow_left(info.localIndex,info.why)then heard=true end
return heard
end

end

function modes.every_seat(fn)
for i=0,(MAX_PLAYERS or 16)-1 do fn(i)end
end

modes.syncOwner=modes.syncOwner or{}
function modes.publish(key,value)
if type(key)~="string"or modes.syncOwner[key]==nil then
if OF.groups~=nil and type(OF.groups.fault)=="function"then
OF.groups.fault("undeclared mode sync key",tostring(key))
end
return false
end

local util=OF.util
return util.publish(key,value)
end

function modes.set_round_clock(total)
return OF.util.publish("ofGmLimit",total)
end

function modes.register(mode)

local fine,why=modes.check_contract(mode)
if not fine then
local key=type(mode)=="table"and tostring(mode.key)or"?"
modes.contractFaults[key]=why
if OF.groups~=nil and type(OF.groups.fault)=="function"then
OF.groups.fault("mode contract refused",key..": "..tostring(why))
end

local log=rawget(_G,"log_to_console")
if type(log)=="function"then
pcall(log,"Oldfart: game mode '"..key.."' not registered - "..tostring(why))
end
return false
end
table.insert(modes.LIST,mode)
modes.BY_KEY[mode.key]=mode

local declared=type(mode.contract)=="table"and mode.contract.syncKeys or nil
for _,key in ipairs(type(declared)=="table"and declared or{})do
modes.syncOwner[key]=modes.syncOwner[key]or mode.key
end

if modes.attach_mutators~=nil then modes.attach_mutators(mode)end

local ghostRace=OF.ghostlook~=nil and OF.ghostlook.race or nil
if ghostRace~=nil then ghostRace.adopt(mode)end

if modes.solo_adopt~=nil then modes.solo_adopt(mode)end

if modes.attach_firstperson~=nil then modes.attach_firstperson(mode)end

if modes.attach_world~=nil then modes.attach_world(mode)end
end

modes.WATER_RULES={
hide={fins=1,drysuit=1},
chase={fins=1},
}

modes.FAST_SWIM={
turncoat=true,
manhunt=true,copsandrobbers=true,hideseek=true,
prophunt=true,hideballoon=true,sardines=true,
wanted=true,shooter=true,oitc=true,gungame=true,rocketarena=true,snd=true,
bounty=true,domination=true,koth=true,rabbitchase=true,
ctf=true,oneflag=true,bossrush=true,line=true,silverfive=true,
greendemon=true,flood=true,camohunt=true,frosttag=true,fuserush=true,
}
modes.FAST_ELEVATORS={
turncoat=true,
manhunt=true,copsandrobbers=true,hideseek=true,
prophunt=true,hideballoon=true,sardines=true,
wanted=true,shooter=true,oitc=true,gungame=true,rocketarena=true,snd=true,
bounty=true,domination=true,koth=true,rabbitchase=true,
ctf=true,oneflag=true,bossrush=true,line=true,silverfive=true,
greendemon=true,flood=true,shellbattle=true,camohunt=true,frosttag=true,
fuserush=true,
}

function modes.fast_swim_for(mode)
return mode~=nil and modes.FAST_SWIM[mode.key]==true
end

function modes.fast_elevators_on()
local key=gGlobalSyncTable.ofGmKey
if key==nil or not modes.FAST_ELEVATORS[key]then return false end

return modes.is_running()and modes.round_holds_me()
end

modes.FIXED_ELEVATOR_STAGE={hideseek=2}

function modes.elevator_stage()
local key=gGlobalSyncTable.ofGmKey
if key==nil then return 0 end
local stage=modes.FIXED_ELEVATOR_STAGE[key]
if stage==nil or not modes.is_running()or not modes.round_holds_me()then return 0 end
return stage
end

function modes.water_rule(kind,given)
local out={}
for key,rung in pairs(given or{})do out[key]=rung end
for key,rung in pairs(modes.WATER_RULES[kind]or{})do
if out[key]==nil then out[key]=rung end
end
return out
end

do
local bubblesHeld={}

function modes.quiet_bubbles(m,quiet)
if m==nil or m.marioObj==nil then return false end
local seat=m.playerIndex or 0
local active=ACTIVE_PARTICLE_BUBBLE or 0x20
local flags=m.marioObj.oActiveParticleFlags or 0
if quiet then
if not OF.util.has_flag(flags,active)then
m.marioObj.oActiveParticleFlags=flags+active
end
local particle=PARTICLE_BUBBLE or 0x20
local own=m.particleFlags or 0
if OF.util.has_flag(own,particle)then
m.particleFlags=own-particle
end
bubblesHeld[seat]=true
return true
end
if bubblesHeld[seat]then
bubblesHeld[seat]=nil
if OF.util.has_flag(flags,active)then
m.marioObj.oActiveParticleFlags=flags-active
end
end
return false
end
end

modes.GROUPS={

{name="Catch somebody",
help="somebody hunts, somebody runs - and being caught changes who you are",
keys={"hotpotato","manhunt",
"copsandrobbers",

"frosttag",

"turncoat",

"megarampage",

"lakitu",

"assassins",

"wanted"}},

{name="Hide from them",
help="one side hides, the other looks - being found is being caught",
keys={"hideseek","prophunt","hideballoon",
"sardines",

"camohunt"}},

{name="Fight it out",
help="fists, a bump, a bomb or a trail - putting the others down is the round",
keys={"laststanding","sumo","bumperballs","knockout",

"blastgrid",

"neonwake",

"orbfeast","coilclash",

"patchwork",

"balloonbrawl",

"beaconwar"}},

{name="Guns up",
help="aim and fire - a rifle, a rocket, a tank or a plane",
keys={"shooter","oitc","rocketarena",

"gungame",

"infected",

"fuserush",

"snd",

"bounty",

"horde",

"swarmblaster",

"skyaces"}},

{name="Hold your ground",
help="a place or a thing, and the clock runs for as long as it is yours",
keys={"koth","domination","crown",

"railhaul"}},

{name="Play the ball, ride the board",
help="a ball or a board - how it comes down is the score",

keys={"football",

"volleyball",

"dodgeball",

"fastbreak",

"icehockey",

"golf",

"tennis",

"downhill"}},

{name="Behind the wheel",
help="a car of your own - race it, battle in it or play the ball with it",
keys={"shellrace","shellbattle",

"turbosoccer",

"breakthrough","rimrush","shellpuck"}},

{name="Something to carry",
help="something has to be moved, and where it ends up is the point",
keys={"coinrush","bank",

"rabbitchase",

"ctf","oneflag",

"bombsort"}},

{name="Get to the end",
help="there is an end, and getting there is the whole round",
keys={"line","bossrush",

"silverfive",

"onoffclimb",

"vaultline",

"teeter",

"trapline",

"tethertower",

"glassbridge",

"skytumble",

"plunge",

"skyrally"}},

{name="Dodge what is loose in it",
help="something loose moves on its own, and it is not a player",
keys={"chompfever","lavaleave","bombsaway","hotrope",
"booksquirm","greendemon",

"wallrush",

"blizzard",

"bombxing"}},

{name="Answer the call",
help="one moment decides it - a call, a swing or a guess",
keys={"deflect",
"hexheat",

"molepatch",

"lastspark",

"crookedhand",

"tabletop",

"giltframe",

"inkrelay",

"plankpanic",

"lostlakitu",

"swingback",

"noodlebrawl",

"splitsecond"}},

{name="The round is the enemy",
help="nobody is hunting you - the level, the music or the caller is",

keys={"drumroll","spots","flood","lasttile",
"blast",

"flyguy"}},
}

modes.UNGROUPED="Everything else"
function modes.grouped()
local where={}
for index,group in ipairs(modes.GROUPS)do
for _,key in ipairs(group.keys)do where[key]=index end
end

local buckets={}
for index=1,#modes.GROUPS do buckets[index]={}end
local rest={}

for _,mode in ipairs(modes.LIST)do
local index=where[mode.key]
if index==nil then
table.insert(rest,mode)
else
table.insert(buckets[index],mode)
end
end

local out={}
for index,group in ipairs(modes.GROUPS)do
if#buckets[index]>0 then

table.insert(out,{name=group.name,help=group.help,
modes=buckets[index]})
end
end
if#rest>0 then
table.insert(out,{name=modes.UNGROUPED,
help="registered after the families were written, "
.."and nobody has sorted them yet",
modes=rest})
end
return out
end

modes.RECENT_KEY="modes_recent"
modes.RECENT_MOST=8

function modes.recent_played()
if modes.recentList==nil then
modes.recentList={}
local text=OF.util.asks(OF.util,"stored")and OF.util.stored(modes.RECENT_KEY)or nil
for key in string.gmatch(tostring(text or""),"[%w_]+")do
if#modes.recentList<modes.RECENT_MOST then table.insert(modes.recentList,key)end
end
end
return modes.recentList
end

function modes.note_played(key)
if type(key)~="string"or key==""or modes.BY_KEY[key]==nil then return false end
local list=modes.recent_played()
if list[1]==key then return true end
for i=#list,1,-1 do
if list[i]==key then table.remove(list,i)end
end
table.insert(list,1,key)
while#list>modes.RECENT_MOST do table.remove(list)end
if OF.util.asks(OF.util,"store_soon")then OF.util.store_soon(modes.RECENT_KEY,table.concat(list," "))
elseif OF.util.asks(OF.util,"store")then OF.util.store(modes.RECENT_KEY,table.concat(list," "))end
return true
end

function modes.pinned_keys()
local out={}
local pins=OF.shortcuts~=nil and OF.shortcuts.pins or nil
if type(pins)~="table"or#pins==0 then return out end
local byName={}
for _,mode in ipairs(modes.LIST)do
local shown=OF.lang.t(mode.name)
byName[OF.util.row_key(shown.."...")]=mode.key
byName[OF.util.row_key(shown)]=mode.key
end
for _,e in ipairs(pins)do
local key=e.page=="gamemodes"and byName[e.id]or nil
if key~=nil then out[#out+1]=key end
end
return out
end

function modes.sorted(how)
local rest,names={},{}
for _,mode in ipairs(modes.LIST)do
rest[#rest+1]=mode
names[mode]=string.lower(OF.util.plain(OF.lang.t(mode.name)))
end
table.sort(rest,function(a,b)
if names[a]~=names[b]then return names[a]<names[b]end
return a.key<b.key
end)
local first=nil
if how=="recent"then first=modes.recent_played()
elseif how=="fav"then first=modes.pinned_keys()end
if first==nil or#first==0 then return rest,0 end
local out,taken={},{}
for _,key in ipairs(first)do
local mode=modes.BY_KEY[key]
if mode~=nil and not taken[key]then
taken[key]=true
out[#out+1]=mode
end
end
local lead=#out
for _,mode in ipairs(rest)do
if not taken[mode.key]then out[#out+1]=mode end
end
return out,lead
end

function modes.tabletop_games()
local TT=OF.ttcore
if TT==nil or type(TT.GAME_LIST)~="table"or type(TT.GAMES)~="table"then return 0 end
local n=0
for _,key in ipairs(TT.GAME_LIST)do
local def=TT.GAMES[key]
if def~=nil and not(type(def.venues)=="table"and def.venues.mode==false)then n=n+1 end
end
return n
end

modes.MUTATOR_SPEED={
key="speed",name="Movement speed",
help="how fast everybody moves on foot, this round",
choices={
{key="normal",name="normal",
help="the usual speed"},
{key="fast",name="brisk",mods="quick=1",
help="a little quicker on foot"},
{key="faster",name="fast",mods="quick=2",
help="clearly quicker - still steerable"},
},
}

modes.MUTATOR_JUMP={
key="jump",name="Jump height",
help="how high everybody in the lobby jumps, this round",
choices={
{key="normal",name="normal",
help="the usual jumps"},

{key="high",name="high",
help="every jump is the triple jump's own height, from standing"},
},
}

modes.MUTATOR_GRAV={
key="grav",name="Gravity",
help="how the lobby comes back down, this round",
choices={
{key="normal",name="normal",
help="the usual gravity"},

{key="low",name="low",mods="lowgrav=2",
help="floaty - you come down slowly"},
{key="heavy",name="heavy",mods="lowgrav=4",
help="you come down faster and jump a little shorter"},
},
}

do

local function jump_grant_triples()
if modes.option_now("jump")=="high"then return 1 end
return nil
end

local MUTATOR_FAMILIES={["Guns up"]=true,["Fight it out"]=true,
["Hold your ground"]=true}

local MUTATOR_ALSO={assassins=true,wanted=true}

local MUTATOR_EXCLUDE={rocketarena=true}

MUTATOR_EXCLUDE.shellbattle=true

MUTATOR_EXCLUDE.bombsort=true

MUTATOR_EXCLUDE.knockout=true

MUTATOR_EXCLUDE.snd=true
MUTATOR_EXCLUDE.blastgrid=true
MUTATOR_EXCLUDE.bumperballs=true

MUTATOR_EXCLUDE.neonwake=true

MUTATOR_EXCLUDE.orbfeast=true
MUTATOR_EXCLUDE.coilclash=true
MUTATOR_EXCLUDE.patchwork=true

MUTATOR_EXCLUDE.teeter=true
MUTATOR_EXCLUDE.swarmblaster=true

MUTATOR_EXCLUDE.plankpanic=true
modes.MUTATOR_EXCLUDE=MUTATOR_EXCLUDE

local function in_mutator_family(modeKey)
if MUTATOR_ALSO[modeKey]then return true end
for _,group in ipairs(modes.GROUPS)do
if MUTATOR_FAMILIES[group.name]then
for _,key in ipairs(group.keys)do
if key==modeKey then return true end
end
end
end
return false
end

function modes.attach_mutators(mode)
if mode==nil or mode.key==nil then return end
if MUTATOR_EXCLUDE[mode.key]then return end
if not in_mutator_family(mode.key)then return end

mode.options=mode.options or{}
table.insert(mode.options,modes.mutator_for(mode,modes.MUTATOR_SPEED))
table.insert(mode.options,modes.mutator_for(mode,modes.MUTATOR_GRAV))
table.insert(mode.options,modes.mutator_for(mode,modes.MUTATOR_JUMP))
modes.options_changed()

mode.cheatsGiven=mode.cheatsGiven or{}
mode.cheatsGiven.triples=jump_grant_triples
end

modes.FIRSTPERSON_MODES={shooter=true,bounty=true,snd=true,domination=true,
oitc=true,gungame=true,rocketarena=true,turncoat=true,horde=true,
fuserush=true,infected=true,

ctf=true,oneflag=true}
modes.FIRSTPERSON_ROW={
key="fps",name="Camera",
help="how everybody in the round sees the fight",
choices={
{key="first",name="first person",mods="view=5",
help="through your own eyes, the weapon in hand"},
{key="third",name="third person",
help="over the shoulder, your whole character in view"},
},
}

modes.FIRSTPERSON_ON="first"
modes.AIM_ON_L={shooter=true,bounty=true,snd=true,domination=true,oitc=true,gungame=true,
rocketarena=true,turncoat=true,horde=true,fuserush=true,ctf=true,oneflag=true,
infected=true}

function modes.attach_firstperson(mode)
if mode==nil or not modes.FIRSTPERSON_MODES[mode.key]then return end
if mode.forcedFirstPerson==true then return end
mode.options=mode.options or{}

for at,row in ipairs(mode.options)do
if row==modes.FIRSTPERSON_ROW then
if at>1 then
table.remove(mode.options,at)
table.insert(mode.options,1,row)
modes.options_changed()
end
return
end
end

table.insert(mode.options,1,modes.FIRSTPERSON_ROW)
modes.options_changed()
end

modes.WORLD_MODES={hideseek=true,sardines=true}
modes.MUTATOR_WORLD={
key="world",name="World size",
help="the whole level bigger or smaller, this round",
choices={
{key="normal",name="unchanged",help="the level as it was built"},

{key="h",name="half",scale="h",help="half its size"},
{key="hh",name="half again",scale="hh",help="one and a half times its size"},
{key="two",name="twice",scale="two",help="twice its size - more places to hide"},
{key="four",name="four times",scale="four",
help="four times its size - a long way to look"},
},
aliases={q="h"},
}
function modes.attach_world(mode)
if mode==nil or not modes.WORLD_MODES[mode.key]then return end
mode.options=mode.options or{}
for _,row in ipairs(mode.options)do
if row==modes.MUTATOR_WORLD then return end
end
table.insert(mode.options,modes.MUTATOR_WORLD)
modes.options_changed()
end

function modes.round_world_scale()
if not modes.is_running()then return nil end
local mode=modes.current()
if mode==nil or not modes.WORLD_MODES[mode.key]then return nil end
local pick=modes.option_now("world")
for _,choice in ipairs(modes.MUTATOR_WORLD.choices)do
if choice.key==pick then return choice.scale end
end
return nil
end

function modes.mutator_for(mode,option)
local out=type(mode.mutatorsOut)=="table"and mode.mutatorsOut[option.key]or nil
if type(out)~="table"or#out==0 then return option end
local gone={}
for _,key in ipairs(out)do gone[key]=true end
local copy={key=option.key,name=option.name,help=option.help,choices={}}
for index,choice in ipairs(option.choices)do
if index==1 or not gone[choice.key]then table.insert(copy.choices,choice)end
end
modes.options_changed()
return copy
end
end

function modes.rules_for(mode)
if mode==nil then return nil end
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()
and mode.blurbTeams~=nil and mode.blurbTeams~=""then
return mode.blurbTeams
end
return mode.blurb
end

function modes.terms()
local mode=modes.current()
local list={}
if mode==nil then return list end

if type(mode.terms)=="function"then
local ok,extra=pcall(mode.terms)
if ok and type(extra)=="string"and extra~=""then
table.insert(list,extra)
end
end

local limit=gGlobalSyncTable.ofGmLimit or 0
if limit>0 and not mode.countsUp then

local own=nil
if type(mode.terms_clock)=="function"then
local ok,said=pcall(mode.terms_clock)
if ok and type(said)=="string"and said~=""then own=said end
end
table.insert(list,own or modes.clock(limit))
end

return list
end

modes.finalPass=false
function modes.last_update()
local mode=modes.current()
if mode==nil or type(mode.update)~="function"then return false end
if not OF.util.can_play(0)then return false end
modes.finalPass=true
OF.util.pass_memo_bump()
local ok=pcall(mode.update)
modes.finalPass=false
OF.util.pass_memo_bump()
return ok
end

modes.sceneryGone=false
function modes.state()
if modes.sceneryGone then return modes.OFF end
if modes.finalPass then return modes.ACTIVE end
local raw=gGlobalSyncTable.ofGmState or modes.OFF

if modes.goneEarly~=nil and raw==modes.COUNTDOWN
and modes.goneEarly==OF.packet_round()then
return modes.ACTIVE
end
return raw
end

function modes.current()
local key=gGlobalSyncTable.ofGmKey
if key==nil or key==""then return nil end
return modes.BY_KEY[key]
end

function modes.is_running()
local state=modes.state()
return state==modes.COUNTDOWN or state==modes.ACTIVE
end

function modes.hides_alive(mode)
mode=mode or modes.current()
if mode==nil or mode.hidesAlive~=true then return false end
return modes.is_running()
end

function modes.announce_held()
if not modes.is_running()then return nil end
local mode=modes.current()
if mode==nil or mode.noAnnounce~=true then return nil end
return OF.lang.fill("Announcements are off during @.",OF.lang.t(mode.name or""))
end

function modes.is_waiting()
return modes.state()==modes.LOBBY
end

function modes.blind_now()
local mode=modes.current()
if mode==nil or type(mode.blind)~="function"then return false end
if modes.state()~=modes.ACTIVE then return false end
if not OF.util.can_play(0)then return false end
local ok,blind=pcall(mode.blind)
return ok and blind==true
end

function modes.draw_blind()
if not modes.blind_now()then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
if OF.util.asks(OF.hunt,"draw_curtain")then
OF.hunt.draw_curtain()
else

local screenWidth,screenHeight=djui_hud_get_screen_width(),djui_hud_get_screen_height()
OF.util.rect(0,0,screenWidth+2,screenHeight+2,0,0,0,255)
end
return true

end

function modes.all_acts(mode)
return type(mode)=="table"and mode.allActs~=false
end

function modes.is_open()
local state=modes.state()
return state==modes.LOBBY or state==modes.COUNTDOWN or state==modes.ACTIVE
end

function modes.is_over()
local state=modes.state()
return state==modes.MOMENT or state==modes.RESULTS
end

function modes.time_left()
local limit=gGlobalSyncTable.ofGmLimit or 0
if limit<=0 then return nil end
return math.max(0,limit-modes.elapsed())
end

function modes.round_seconds(fallback)
local secs=gGlobalSyncTable.ofGmSecs
if type(secs)=="number"and secs>0 then return secs end
if type(fallback)=="number"and fallback>0 then return fallback end
return nil
end

function modes.scale_clock(seconds,arenaKey,mode)
seconds=tonumber(seconds)or 0
if seconds<=0 then return 0 end

local scale=1
if OF.util.asks(OF.arena,"clock_of")then
scale=scale*(tonumber(OF.arena.clock_of(arenaKey))or 1)
end

return math.max(1,math.floor(seconds*scale+0.5))
end

function modes.overtime_seconds()
if modes.state()~=modes.ACTIVE then return nil end
local limit=gGlobalSyncTable.ofGmLimit or 0
if limit<=0 then return nil end
local elapsed=modes.elapsed()
if elapsed<=limit then return nil end
return elapsed-limit
end

modes.ELAPSED_EVERY=1
modes.elapsedSeen={v=nil,at=0}

function modes.elapsed_seen(raw)
local seen=modes.elapsedSeen
if seen.v~=raw then
seen.v=raw
seen.at=modes.now_s()
end
return seen
end

function modes.elapsed()
local raw=gGlobalSyncTable.ofGmElapsed
if type(raw)~="number"then return 0 end
local seen=modes.elapsed_seen(raw)
if modes.state()~=modes.ACTIVE then return raw end

local on=math.floor(math.max(0,modes.now_s()-seen.at))
return raw+math.min(on,modes.ELAPSED_EVERY-1)
end

function modes.since_start()
if modes.liveAt==nil then return modes.elapsed()end
local seconds=modes.now_s()-modes.liveAt
if seconds<0 then return modes.elapsed()end
return seconds
end

modes.HAZARD_KEEP,modes.HAZARD_SLEW,modes.HAZARD_SNAP,modes.HAZARD_FREE=20,0.1,0.5,6
modes.HAZARD_ONE_WAY_CAP,modes.HAZARD_HALF_FRAME=0.5,1/60
modes.hazardClock={origin=nil,target=nil,samples={},at=nil}

function modes.hazard_reset()
modes.hazardClock={origin=nil,target=nil,samples={},at=nil}
end

function modes.hazard_one_way()
if network_local_index_from_global==nil or gNetworkPlayers==nil then return 0 end
local hostLocal=network_local_index_from_global(0)
if type(hostLocal)~="number"or hostLocal<=0 then return 0 end
local np=gNetworkPlayers[hostLocal]
local ping=np~=nil and tonumber(np.ping)or 0
if ping==nil or ping<0 then ping=0 end
return math.min(ping/2000,modes.HAZARD_ONE_WAY_CAP)
end

function modes.hazard_note(elapsed)
if OF.util.is_host()or type(elapsed)~="number"or modes.state()~=modes.ACTIVE then return false end
local H=modes.hazardClock
local at=modes.elapsed_seen(elapsed).at
local list=H.samples

list[#list+1]=at-elapsed-modes.hazard_one_way()-modes.HAZARD_HALF_FRAME
if#list>modes.HAZARD_KEEP then table.remove(list,1)end
local sorted={}
for i=1,#list do sorted[i]=list[i]end
table.sort(sorted)
local cut=math.floor(#sorted/4)
local sum,n=0,0
for i=1+cut,#sorted-cut do sum,n=sum+sorted[i],n+1 end
H.target=sum/math.max(1,n)
return true
end

function modes.hazard_time()
if OF.util.is_host()or modes.liveAt==nil then return modes.since_start()end
local H=modes.hazardClock
local now=modes.now_s()
local target=H.target or modes.liveAt
local free=now-target<modes.HAZARD_FREE
if H.origin==nil or free or math.abs(H.origin-target)>modes.HAZARD_SNAP then
H.origin=target
else
local dt=H.at~=nil and math.max(0,math.min(0.5,now-H.at))or 0
local most=modes.HAZARD_SLEW*dt
H.origin=H.origin+math.max(-most,math.min(most,target-H.origin))
end
H.at=now
return math.max(0,now-H.origin)
end

modes.ORIGIN_SLACK=1.0

function modes.clock(seconds)
seconds=math.max(0,math.floor(seconds or 0))
return string.format("%.0f:%02.0f",math.floor(seconds/60),seconds%60)
end

function modes.can_play(localIndex)

return OF.util.can_play(localIndex,OF.speedrun and OF.speedrun.KIND_MODE or nil)
end

modes.AFK_OUT={
line={why="On red you hold still for at most three seconds. A minute "
.."of it is somebody who has stopped playing, and the round "
.."waits for every runner who could still reach the pole."},
shellrace={why="A lap race. There is no reason to stand still in one, "
.."and the round waits for everybody still running it."},
downhill={why="A skate session. Nobody stands still on a board, and a "
.."rider who has stopped skating is holding nothing up but the board."},
plunge={why="A race down five shafts. A faller never holds still a minute - a minute of it "
.."is somebody who has stopped; the clock on their shaft runs on without them."},
skyrally={why="A flying race. A flier never holds still - it flies on by itself - so a minute "
.."of no stick is somebody who has stopped; the round's clock runs on without them."},
skytumble={why="A race of orbs. A tilt is never held still a minute - a minute of it is "
.."somebody who has stopped; the stage's clock runs on without them."},
tethertower={why="A chained climb. A brace or a hoist holds still for seconds, "
.."never a minute - a minute of it is somebody who has stopped, and "
.."the chain they hold cannot climb without them; sat out, they leave "
.."the chain and the rest climb on."},
noodlebrawl={why="A brawl on floating platforms. Nobody stands still a minute with "
.."fists and guns flying - a minute of it is somebody who has stopped; "
.."sat out, the next round is dealt without them."},
swingback={why="A rally on a small court. Nobody stands still a minute with a ball "
.."coming back faster every hit - a minute of it is somebody who has "
.."stopped, and their court waits on them; sat out, the set goes on without them."},

}

do

local AFK_STILL_FRAMES=60*30

local AFK_MOVED=8

local stillAt={}
local stillFor={}

function modes.forget_still_counts()
stillAt={}
stillFor={}
end

local function watches_stillness()
if not modes.is_running()then return false end
local mode=modes.current()
return mode~=nil and modes.AFK_OUT[mode.key]~=nil
end

function modes.settle_stillness()
if not watches_stillness()then
if next(stillFor)~=nil then modes.forget_still_counts()end
return
end
if modes.state()~=modes.ACTIVE then return end
for _,entry in ipairs(OF.util.connected_players())do
local li=entry.localIndex
local m=gMarioStates[li]
if m~=nil and m.pos~=nil then
local was=stillAt[li]
if was==nil
or math.abs(m.pos.x-was.x)>AFK_MOVED
or math.abs(m.pos.y-was.y)>AFK_MOVED
or math.abs(m.pos.z-was.z)>AFK_MOVED then

if was==nil then
stillAt[li]={x=m.pos.x,y=m.pos.y,z=m.pos.z}
else
was.x,was.y,was.z=m.pos.x,m.pos.y,m.pos.z
end
stillFor[li]=0
else
stillFor[li]=(stillFor[li]or 0)+1
end
end
end
end

function modes.still_point(li)return stillAt[li]end

function modes.gone_still(localIndex)
if localIndex==nil then return false end
if not watches_stillness()then return false end
if modes.state()~=modes.ACTIVE then return false end
return(stillFor[localIndex]or 0)>=AFK_STILL_FRAMES
end

function modes.still_seconds(localIndex)
return math.floor((stillFor[localIndex]or 0)/30)
end

function modes.set_still_frames(localIndex,frames)
stillFor[localIndex]=frames
end

end

function modes.in_contention(localIndex)
if modes.gone_still(localIndex)then return false end
if OF.util.can_play(localIndex)then return true end
return OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(localIndex)
end

local participantCache=nil
local participantFrame=nil

function modes.forget_participants()
participantCache=nil
participantFrame=nil
end

function modes.participants()
local now=(get_global_timer~=nil)and get_global_timer()or nil
if participantCache~=nil and now~=nil and now==participantFrame then
return participantCache
end

local list={}
for _,entry in ipairs(OF.util.connected_players())do
if modes.can_play(entry.localIndex)then
table.insert(list,entry)
end
end

participantCache=list
participantFrame=now
return list
end

function modes.still_here()
local list={}
for _,entry in ipairs(OF.util.connected_players())do
if modes.role(entry.localIndex)==modes.WAITING then

elseif modes.can_play(entry.localIndex)or modes.is_out(entry.localIndex)then
table.insert(list,entry)
end
end
return list
end

function modes.still_loading()
local waiting=0
for _,entry in ipairs(modes.participants())do
if entry.np~=nil and entry.np.currAreaSyncValid==false then
waiting=waiting+1
end
end
return waiting
end

function modes.pins_on_players(mode)
if mode==nil then return false end
return mode.pinsOnPlayers==true
end

function modes.landed(list)
local out={}
for _,entry in ipairs(list or{})do
local li=entry.localIndex
local np=li~=nil and gNetworkPlayers[li]or nil
if np~=nil and np.connected~=false then
local fresh
if li==0 then
fresh=np.currAreaSyncValid==true
else
fresh=np.currPositionValid==true
end
if fresh then table.insert(out,entry)end
end
end
return out
end

function modes.still_loading_for(mode)

local self=(OF.util.asks(OF.groups,"mine")and OF.groups.mine()~=OF.groups.FREE
and not modes.arrived())and 1 or 0

local np=gNetworkPlayers[0]
local host=(np~=nil and np.currAreaSyncValid==false)and 1 or 0
return math.max(modes.still_loading(),self,host)
end

function modes.free_the_unloaded()
if not OF.util.is_host()then return 0 end
local freed=0
for _,entry in ipairs(modes.participants())do
local li=entry.localIndex
if li~=0 and entry.np~=nil and entry.np.currAreaSyncValid==false then
modes.set_role(li,modes.WAITING)
if OF.util.asks(OF.groups,"leave")then OF.groups.leave(li,"leave")end
freed=freed+1
end
end
if freed>0 then modes.forget_participants()end
return freed
end

function modes.reason_sitting_out(localIndex)

if OF.util.asks(OF.speedrun,"muted_out")and OF.speedrun.muted_out(localIndex)then
return"muted"
end
if OF.util.asks(OF.speedrun,"is_excluded")
and OF.speedrun.is_excluded(localIndex)then
return"sitting rounds out"
end
if OF.util.asks(OF.spectate,"is_spectating")
and OF.spectate.is_spectating(localIndex)then
return"watching somebody"
end
if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(localIndex)then
return"in jail"
end

if OF.util.asks(OF.idle,"left_out")and OF.idle.left_out(localIndex)then
return"away from the keyboard"
end

return"not taking part"
end

function modes.stepped_out(localIndex)
if modes.can_play(localIndex)then return false end
return modes.reason_sitting_out(localIndex)~="in jail"
end

function modes.sitting_out()
local list={}
for _,entry in ipairs(OF.util.connected_players())do
if not modes.can_play(entry.localIndex)then
table.insert(list,{
localIndex=entry.localIndex,
name=entry.np~=nil and entry.np.name or"",
why=modes.reason_sitting_out(entry.localIndex),
})
end
end
return list
end

function modes.say_who_is_sitting_out()
local out=modes.sitting_out()
if#out==0 then return 0 end
OF.util.chat(OF.lang.t(
"In the lobby but not in the count:"),"mode",{more=true})
for _,entry in ipairs(out)do
OF.util.chat(OF.lang.fill("@ - @",
OF.util.chat_name(entry.name),OF.lang.t(entry.why)),"mode",{more=true})
end
return#out
end

function modes.tally_goals(slot,total,scorer)
slot.by=slot.by or{}
if total<(slot.n or 0)then slot.by,slot.n={},0 end
if total>(slot.n or 0)then
if type(scorer)=="number"and scorer>=0 then slot.by[scorer]=(slot.by[scorer]or 0)+1 end
slot.n=total
end
end

function modes.tally_own(slot,localIndex)
local np=gNetworkPlayers[localIndex]
return tostring((np~=nil and slot.by~=nil and slot.by[np.globalIndex])or 0)
end

function modes.standing(localIndex)
if not modes.is_running()then return nil end
local role=modes.role(localIndex)
if role==nil or role==""then return nil end
if role==modes.WAITING then return"WAIT"end

local mode=modes.current()
if mode~=nil and mode.standing~=nil then
local said=mode.standing(localIndex)
if said~=nil and said~=""then return said end
end

local row=gPlayerSyncTable[localIndex]
local score=OF.util.row_score(row)
if type(score)~="number"or score<=0 then return nil end
if mode~=nil and mode.scoreIsTime then return tostring(score).."s"end
return tostring(score)
end

do
local function by_score(a,b)return a.score>b.score end

function modes.score_board(role,score_of,format)
local board={}
for _,entry in ipairs(modes.with_role(role,true))do
table.insert(board,{name=entry.np.name,score=score_of(entry.localIndex),
localIndex=entry.localIndex})
end
table.sort(board,by_score)

format=format or tostring
for _,entry in ipairs(board)do entry.right=format(entry.score,entry)end
return board
end
end

function modes.best_of(entries,valueOf,lowerWins,breakerOf)
local bestValue,names,tied=nil,{},{}
for _,entry in ipairs(entries or{})do
local value=valueOf(entry)
if type(value)=="number"then
local better=bestValue==nil
or(lowerWins and value<bestValue)
or(not lowerWins and value>bestValue)
if better then
bestValue=value
names={entry.np.name}
tied={entry}
elseif value==bestValue then
table.insert(names,entry.np.name)
table.insert(tied,entry)
end
end
end

if breakerOf~=nil and#tied>1 then
local bestRung,kept=nil,{}
for _,entry in ipairs(tied)do
local rung=breakerOf(entry)
if type(rung)=="number"then
if bestRung==nil or rung>bestRung then
bestRung=rung
kept={entry.np.name}
elseif rung==bestRung then
table.insert(kept,entry.np.name)
end
end
end

if#kept>0 and#kept<#names then names=kept end
end

table.sort(names)
return bestValue,names
end

function modes.with_role(role,keep_stepped_out)
local list={}
for _,entry in ipairs(OF.util.connected_players())do
if modes.role(entry.localIndex)==role
and(keep_stepped_out or not modes.stepped_out(entry.localIndex))then
table.insert(list,entry)
end
end
return list
end

function modes.roles_dealt()
local seen,list={},{}
for _,entry in ipairs(OF.util.connected_players())do
local role=modes.role(entry.localIndex)
if role~=nil and role~=""and seen[role]==nil then
seen[role]=true
table.insert(list,role)
end
end
table.sort(list)
return list
end

function modes.role_is_gone(role)
for _,entry in ipairs(OF.util.connected_players())do
if modes.role(entry.localIndex)==role
and modes.can_play(entry.localIndex)then
return false
end
end
return true
end

function modes.contending(role)
local list={}
for _,entry in ipairs(modes.with_role(role))do
if modes.in_contention(entry.localIndex)then
table.insert(list,entry)
end
end
return list
end

function modes.race_over(home,out,wanted)
if type(home)~="number"or home<=0 then return false end
if type(out)=="number"and out<=0 then return true end
return type(wanted)=="number"and home>=wanted
end

function modes.played()
local list={}
for _,entry in ipairs(OF.util.connected_players())do
local role=modes.role(entry.localIndex)
if role~=""and role~=modes.WAITING then
table.insert(list,entry)
end
end
return list
end

function modes.on_board(i)
local np=gNetworkPlayers[i]
if np==nil or not np.connected then return false end
local role=modes.role(i)
if role==""then return false end
return role==modes.WAITING or modes.can_play(i)or modes.is_out(i)
or(OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(i))==true
end

function modes.board_roster()
local list={}
for _,entry in ipairs(OF.util.connected_players())do
if modes.on_board(entry.localIndex)then table.insert(list,entry)end
end
return list
end

modes.WAITING="waiting for the next round"
modes.SEAT_SECONDS=120

modes.heldSeats={}

local SEATS_MAX=16

local KEEP_HOLDER="roundkeeps"
local seatIds={}

function modes.held_seat(id)
if type(id)~="string"then return nil end
return modes.heldSeats[id]
end

function modes.seats_held()
local held=0
for _ in pairs(modes.heldSeats)do held=held+1 end
return held
end

function modes.forget_seats()
modes.heldSeats={}
modes.dropGrace=nil

if modes.outBook~=nil then modes.outBook.round,modes.outBook.who=nil,{}end
end

function modes.remember_seat_id(localIndex)
if not OF.util.is_host()then return nil end
if localIndex==nil or localIndex==0 then return nil end
local id=OF.util.player_id(localIndex)
seatIds[localIndex]=id
return id
end

function modes.seat_id(localIndex)
return seatIds[localIndex]
end

local function split_score(recipients,amount)
local n=#recipients
local given={}
if n==0 or type(amount)~="number"or amount<=0 then return given end
local share=math.floor(amount/n)
local remainder=amount-share*n
for i,mateIndex in ipairs(recipients)do
local paid=share+(i<=remainder and 1 or 0)
if paid>0 then given[mateIndex]=paid end
end
return given
end

do
local PAID_KEY="ofGmPaid"
local PAID_MAX=999999

modes.escrow=modes.escrow or{stamp=nil,owed={}}
modes.paid=modes.paid or{stamp=nil,taken=0}

local function global_of(localIndex)
if localIndex==nil then return nil end
local np=gNetworkPlayers[localIndex]
if np==nil then return nil end
local g=np.globalIndex
if type(g)~="number"then return nil end
if g<0 or g>=MAX_PLAYERS then return nil end
return g
end

local function publish_escrow()
if not OF.util.is_host()then return false end
local stamp=modes.escrow.stamp
if stamp==nil then
OF.util.publish(PAID_KEY,nil)
return true
end
local who={}
for g in pairs(modes.escrow.owed)do table.insert(who,g)end
table.sort(who)
local parts={stamp}
for _,g in ipairs(who)do
local owed=modes.escrow.owed[g]
if owed~=nil and owed>0 then
table.insert(parts,tostring(g)..":"..tostring(owed))
end
end
OF.util.publish(PAID_KEY,table.concat(parts,";"))
return true
end

function modes.pay_escrow(globalIndex,amount)
if not OF.util.is_host()then return false end
if type(globalIndex)~="number"then return false end
if type(amount)~="number"or amount<=0 then return false end

if modes.escrow.stamp==nil then
modes.escrow.stamp=tostring(math.floor(clock_elapsed()))
modes.escrow.owed={}
end

local owed=(modes.escrow.owed[globalIndex]or 0)+math.floor(amount)
if owed>PAID_MAX then owed=PAID_MAX end
modes.escrow.owed[globalIndex]=owed
return publish_escrow()
end

function modes.drop_escrow(globalIndex)
if not OF.util.is_host()then return false end
if type(globalIndex)~="number"then return false end
if modes.escrow.owed[globalIndex]==nil then return false end
modes.escrow.owed[globalIndex]=nil
return publish_escrow()
end

function modes.forget_escrow()
modes.paid.stamp=nil
modes.paid.taken=0
if not OF.util.is_host()then return false end
modes.escrow.stamp=nil
modes.escrow.owed={}
OF.util.publish(PAID_KEY,nil)
return true
end

local function take_my_share()
local packed=gGlobalSyncTable[PAID_KEY]
if type(packed)~="string"or packed==""then return false end

local me=global_of(0)
if me==nil then return false end

local stamp=string.match(packed,"^([^;]*)")
if stamp==nil or stamp==""then return false end

local owed=0
for who,amount in string.gmatch(packed,";(%d+):(%d+)")do
if tonumber(who)==me then owed=tonumber(amount)or 0 end
end

if modes.paid.stamp~=stamp then
modes.paid.stamp=stamp
modes.paid.taken=0
end

local delta=owed-modes.paid.taken
if delta<=0 then return false end
modes.paid.taken=owed

local row=gPlayerSyncTable[0]
local current=OF.util.row_score(row)
OF.util.publish_row(0,"ofScore",current+delta)
return true
end

modes.take_my_share=take_my_share
modes.global_of=global_of

function modes.retake_after_start(before)
if type(before)~="number"or modes.paid.taken<=0 then return false end
local after=OF.util.row_score(gPlayerSyncTable[0])
if type(after)~="number"or after>=before then return false end
modes.paid.taken=0
return take_my_share()
end

function modes.owed_to(globalIndex)
if type(globalIndex)~="number"then return 0 end
local packed=gGlobalSyncTable[PAID_KEY]
if type(packed)~="string"or packed==""then return 0 end
for who,amount in string.gmatch(packed,";(%d+):(%d+)")do
if tonumber(who)==globalIndex then return tonumber(amount)or 0 end
end
return 0
end

hook_on_sync_table_change(gGlobalSyncTable,PAID_KEY,0,
function()
if OF.util.asks(OF.guard,"repair")and OF.guard.repair(PAID_KEY)then
return
end
take_my_share()
end)
end

function modes.bank_seat(localIndex,rejoined)
if not OF.util.is_host()then return nil end
if localIndex==nil or localIndex==0 then return nil end
if not modes.is_running()then return nil end

local key=gGlobalSyncTable.ofGmKey
if key==nil or key==""then return nil end

local role=modes.role(localIndex)
if role==""or role==modes.WAITING then return nil end

local id=seatIds[localIndex]
if type(id)~="string"or id==""then return nil end

if modes.heldSeats[id]~=nil then return nil end
if modes.seats_held()>=SEATS_MAX then return nil end

local np=gNetworkPlayers[localIndex]
local name=np~=nil and OF.util.name_safe(np.name or"")or nil
if name==nil or name==""then name=OF.lang.t("Somebody")end

local row=gPlayerSyncTable[localIndex]
local score=OF.util.row_score(row)
local team=OF.util.asks(OF.teams,"of")and OF.teams.of(localIndex)or""
local mode=modes.BY_KEY[key]
local mayBank=true
if mode~=nil and mode.may_bank~=nil then
local ok,answer=pcall(mode.may_bank,localIndex)
if not OF.util.report(ok,answer)then answer=true end
if answer==false then mayBank=false end
end

if not mayBank then
role="out"
score=0
end

if modes.seat_score_kind(mode)~="points"then score=0 end

local kept,keptRows=nil,nil
if mayBank and mode~=nil then
if mode.bank~=nil then
local ok,value=pcall(mode.bank,localIndex)
if OF.util.report(ok,value)then kept=value end
end
if type(mode.bank_rows)=="table"and row~=nil then
local owners=OF.guard~=nil and OF.guard.ROW_OWNER or nil
for _,rowKey in ipairs(mode.bank_rows)do
if type(rowKey)=="string"and(owners==nil or owners[rowKey]~="mine")
and row[rowKey]~=nil then
keptRows=keptRows or{}
keptRows[rowKey]=row[rowKey]
end
end
end
end

if not rejoined and team~=""and score>0 and OF.util.asks(OF.teams,"in_play")
and OF.teams.in_play()and OF.util.asks(OF.teams,"members")then
local mates={}
for _,entry in ipairs(OF.teams.members(team))do
if entry.localIndex~=localIndex then
table.insert(mates,entry.localIndex)
end
end
table.sort(mates)

if#mates>0 then
local given=split_score(mates,score)

local paid=0
for mateIndex,share in pairs(given)do
local mateGlobal=modes.global_of(mateIndex)
if mateGlobal~=nil and modes.pay_escrow(mateGlobal,share)then
paid=paid+share
end
end

if paid>0 then
modes.tell_round("@ left - their @ points go to their team",
"warn",5,name,tostring(paid))
score=score-paid
end
end
end

modes.heldSeats[id]={
name=name,
role=role,
key=key,
at=clock_elapsed(),
team=team,
score=score,
kept=kept,
rows=keptRows,
}

if rejoined then

elseif mayBank and modes.state()==modes.ACTIVE and modes.live_role(role)
and modes.REJOIN_DROP[modes.rejoin_told(mode)or""]~=nil then

modes.tell_round(modes.REJOIN_DROP[modes.rejoin_told(mode)],"warn",5,modes.heldSeats[id].name)
elseif mayBank then
modes.tell_round("@ dropped out - the round is holding their place",
"warn",5,modes.heldSeats[id].name)
else
modes.tell_round("@ dropped out - their round is already lost, not held",
"warn",5,modes.heldSeats[id].name)
end
return id
end

function modes.redeem_seat(localIndex)
if not OF.util.is_host()then return false end
if localIndex==nil or localIndex==0 then return false end
if not modes.is_running()then return false end

local id=seatIds[localIndex]
local seat=modes.held_seat(id)
if seat==nil then return false end

if seat.key~=gGlobalSyncTable.ofGmKey then
modes.heldSeats[id]=nil
return false
end

modes.heldSeats[id]=nil

if modes.state()==modes.ACTIVE and modes.book_entry(localIndex)~=nil then
return modes.deal_rejoin(localIndex)
end
modes.set_role(localIndex,seat.role)

if type(seat.rows)=="table"then
for rowKey,value in pairs(seat.rows)do
OF.util.publish_row(localIndex,rowKey,value)
end
end

if seat.team~=nil and seat.team~=""and OF.util.asks(OF.teams,"set_here")then
OF.teams.set_here(localIndex,seat.team)

if OF.util.asks(OF.teams,"even_out")then OF.teams.even_out()end
end

if seat.score~=nil and seat.score>0 then
local backGlobal=modes.global_of(localIndex)
if backGlobal~=nil then modes.pay_escrow(backGlobal,seat.score)end
end

local np=gNetworkPlayers[localIndex]
if np~=nil then
OF.notify.send_to(np.globalIndex,"Welcome back - you are @ again",
"good",6,seat.role)
end
modes.tell_round("@ is back, and so is their round","good",5,seat.name)

local mode=modes.current()
if mode~=nil and mode.rejoin~=nil then
local ok,err=pcall(mode.rejoin,localIndex,seat.kept)
OF.util.report(ok,err)
end

modes.seat_give(localIndex,seat.seatKept,"back")

return true
end

function modes.seat_contract(mode)
if mode==nil or type(mode.seat)~="table"then return nil end
return mode.seat
end

function modes.seat_score_kind(mode)
local seat=modes.seat_contract(mode)
local kind=seat~=nil and seat.score or nil
if kind=="lives"or kind=="rank"or kind=="none"then return kind end
return"points"
end

function modes.seat_take(localIndex)
if localIndex==nil or localIndex==0 or not modes.is_running()then return nil end
local seat=modes.seat_contract(modes.current())
if seat==nil or type(seat.take)~="function"then return nil end
local ok,kept=pcall(seat.take,localIndex)
if not OF.util.report(ok,kept)then return nil end
return kept
end

function modes.seat_give(localIndex,kept,door)
if not OF.util.is_host()or localIndex==nil then return false end
local seat=modes.seat_contract(modes.current())
if seat==nil or type(seat.give)~="function"then return false end
local ok,err=pcall(seat.give,localIndex,kept,door)
OF.util.report(ok,err)
return ok
end

modes.SEAT_BACK_KEY="ofSeatBack"
function modes.seat_stamp()
return tostring(gGlobalSyncTable.ofGmKey or"")..":"..tostring(gGlobalSyncTable.ofGmSeed or 0)
end

function modes.seat_send(localIndex,value)
if not OF.util.is_host()or localIndex==nil or value==nil then return false end
OF.util.publish_row(localIndex,modes.SEAT_BACK_KEY,modes.seat_stamp().."|"..tostring(value))
return true
end

function modes.seat_back(localIndex)
local row=gPlayerSyncTable[localIndex or 0]
local text=row~=nil and row[modes.SEAT_BACK_KEY]or nil
if type(text)~="string"then return nil end
local stamp,value=string.match(text,"^(.-)|(.*)$")
if stamp==nil or stamp~=modes.seat_stamp()then return nil end
return value
end

function modes.expire_seats()
local now=clock_elapsed()
local gone={}
for id,seat in pairs(modes.heldSeats)do
if now-(seat.at or now)>=modes.SEAT_SECONDS then
table.insert(gone,id)
end
end
for _,id in ipairs(gone)do

modes.heldSeats[id]=nil
end
return#gone
end

modes.GHOST_SILENT=1

modes.ghostOf={}
modes.ghostLeft={}

function modes.was_ghost(localIndex)
return modes.ghostLeft[localIndex]==true
end

function modes.find_ghost(localIndex)
local id=seatIds[localIndex]
if type(id)~="string"or id==""then return nil end
for j=1,MAX_PLAYERS-1 do
local np=gNetworkPlayers[j]
if j~=localIndex and seatIds[j]==id and np~=nil and np.connected then
local gap=OF.util.asks(OF.idle,"silent_for")and OF.idle.silent_for(j)or nil
if gap~=nil and gap>=modes.GHOST_SILENT then return j end
end
end
return nil
end

function modes.ghost_of(localIndex)
return modes.ghostOf[localIndex]
end

function modes.ghost_owner(leavingIndex)
for live,old in pairs(modes.ghostOf)do
if old==leavingIndex then return live end
end
return nil
end

function modes.forget_ghost_seat(localIndex)
modes.ghostOf[localIndex]=nil
for live,old in pairs(modes.ghostOf)do
if old==localIndex then modes.ghostOf[live]=nil end
end
end

modes.DROP_GRACE=30
modes.dropGrace=nil

function modes.grace_seat(side)
local key=gGlobalSyncTable.ofGmKey
local best=nil
for _,seat in pairs(modes.heldSeats)do
if seat.key==key and seat.role~="out"
and(side==nil or seat.team==side)
and(best==nil or(seat.at or 0)<(best.at or 0))then
best=seat
end
end
return best
end

function modes.hold_for_drop(side)
if not OF.util.is_host()then return false end
if(tonumber(modes.DROP_GRACE)or 0)<=0 then return false end
if modes.state()~=modes.ACTIVE then return false end
local now=clock_elapsed()
local g=modes.dropGrace
if g~=nil then return now<g.at end
local seat=modes.grace_seat(side)
if seat==nil then return false end
modes.dropGrace={at=now+modes.DROP_GRACE,name=seat.name,side=side}
modes.tell_round("Waiting @s for @ to come back","warn",6,
tostring(modes.DROP_GRACE),seat.name)
return true
end

function modes.drop_grace_tick()
local g=modes.dropGrace
if g==nil or g.side==nil then return false end
if not OF.util.asks(OF.teams,"hollow")then return false end
local gone=OF.teams.hollow()
if gone==nil or gone.key~=g.side then
modes.dropGrace=nil
return false
end
if clock_elapsed()>=g.at then
OF.teams.left(nil)
return true
end
return false
end

local function on_player_disconnected(m)
modes.forget_participants()
if m==nil then return end
local localIndex=m.playerIndex
if localIndex==nil or localIndex==0 then return end

local leaving=modes.global_of(localIndex)

modes.book_left(localIndex,seatIds[localIndex])

local live=modes.ghost_owner(localIndex)
local dropped=not OF.util.asks(OF.idle,"was_dropped")or OF.idle.was_dropped(localIndex)
local heldId=nil
if live~=nil and dropped then
heldId=modes.bank_seat(localIndex,true)
else
heldId=modes.bank_seat(localIndex)
end

local seatKept=modes.seat_take(localIndex)
if heldId~=nil and modes.heldSeats[heldId]~=nil then
modes.heldSeats[heldId].seatKept=seatKept
end
if leaving~=nil then modes.drop_escrow(leaving)end
modes.forget_ledger_seat(localIndex)
modes.forget_ghost_seat(localIndex)
if live~=nil and dropped then
modes.ghostOf[live]=nil
modes.ghostLeft[localIndex]=true
modes.redeem_seat(live)
end

seatIds[localIndex]=nil

if modes.claimsJudged~=nil then modes.claimsJudged[localIndex]=nil end
end

local function on_player_connected(m)
modes.forget_participants()

if not OF.util.is_host()then return end
if m==nil or m.playerIndex==0 then return end

modes.remember_seat_id(m.playerIndex)
modes.forget_ghost_seat(m.playerIndex)
modes.ghostLeft[m.playerIndex]=nil
modes.ghostOf[m.playerIndex]=modes.find_ghost(m.playerIndex)

modes.admit_late(m.playerIndex)
end

modes.outBook={round=nil,who={}}

local function out_book_round()
local key=gGlobalSyncTable.ofGmKey
if key==nil or key==""then return nil end
local round=tostring(key)..":"..tostring(gGlobalSyncTable.ofGmSeed or 0)
local mode=modes.BY_KEY~=nil and modes.BY_KEY[key]or nil
if mode~=nil and type(mode.subround)=="function"then
local ok,sub=pcall(mode.subround)
if ok and(type(sub)=="string"or type(sub)=="number")then round=round..":"..tostring(sub)end
end
return round
end

local function out_book()
local book=modes.outBook
local round=out_book_round()
if book.round~=round then
book.round=round
book.who={}
end
return book
end

local function out_entry_of(localIndex)
local np=gNetworkPlayers[localIndex]
if np==nil or not np.connected then return nil end
return{id=OF.util.player_id(localIndex),g=np.globalIndex}
end

local function same_person(entry,seen)
if entry.id~=nil and seen.id~=nil then return entry.id==seen.id end
return entry.g~=nil and entry.g==seen.g
end

function modes.note_the_out()
if not OF.util.is_host()or not modes.is_running()then return false end
local book=out_book()
if book.round==nil then return false end
local who=book.who
for i=0,MAX_PLAYERS-1 do
local role=modes.role(i)
if role~=""and role~=modes.WAITING then
local out=modes.OUT_ROLES[role]==true

if out or#who>0 then
local np=gNetworkPlayers[i]
if np~=nil and np.connected then
local id,g=OF.util.player_id(i),np.globalIndex
local found=nil
for n=1,#who do
local seen=who[n]
local same
if id~=nil and seen.id~=nil then same=id==seen.id
else same=g~=nil and g==seen.g end
if same then found=n break end
end
if out then
if found==nil then

who[#who+1]={id=id,g=g,byRound=true}
elseif id~=nil then

who[found].id=who[found].id or id
end
elseif found~=nil then
table.remove(who,found)
end
end
end
end
end
return true
end

function modes.booked_out(localIndex)
if not modes.is_running()then return false end
local book=out_book()
if book.round==nil then return false end
local entry=out_entry_of(localIndex)
if entry==nil then return false end
for _,seen in ipairs(book.who)do

if same_person(entry,seen)then return true,seen.at,seen.stepped==true end
end
return false
end

function modes.booked_by_tick(localIndex)
if not modes.is_running()then return false end
local book=out_book()
if book.round==nil then return false end
local entry=out_entry_of(localIndex)
if entry==nil then return false end
for _,seen in ipairs(book.who)do
if seen.stepped and same_person(entry,seen)then return true end
end
return false
end

function modes.out_word(key)
local row=modes.when_out(key)
if row~=nil and row.out=="none"then return modes.WAITING end
return"out"
end

function modes.deal_back_out(localIndex)
if not OF.util.is_host()or not modes.booked_out(localIndex)then return false end
return modes.deal_rejoin(localIndex)
end

function modes.step_out(localIndex,mode,quiet)
if not OF.util.is_host()then return false end
mode=mode or modes.current()
if mode==nil then return false end
local np=gNetworkPlayers[localIndex]
if np==nil or not np.connected then return false end
local book=out_book()
if book.round==nil then return false end
local already=modes.booked_out(localIndex)
if not already then

book.who[#book.who+1]={id=OF.util.player_id(localIndex),g=np.globalIndex,
at=modes.since_start(),stepped=true,
team=OF.util.asks(OF.teams,"of")and OF.teams.of(localIndex)or nil}
else

local entry=out_entry_of(localIndex)
for _,seen in ipairs(book.who)do
if entry~=nil and same_person(entry,seen)then seen.stepped=true end
end
end
modes.set_role(localIndex,modes.out_word(mode.key))

if not already and not quiet then
OF.notify.send_to(np.globalIndex,"You stepped out of @ - you are out until the next round",
"info",6,mode.name)
end
return true
end

function modes.note_the_stepped()
if not OF.util.is_host()or modes.state()~=modes.ACTIVE then return 0 end
local sr=OF.speedrun
if sr==nil or sr.chose_out==nil then return 0 end
local mode=modes.current()
if mode==nil then return 0 end
local kind=sr.KIND_MODE
local stepped=0
for i=0,MAX_PLAYERS-1 do
local role=modes.role(i)
if role~=""and role~=modes.WAITING and modes.OUT_ROLES[role]~=true
and sr.chose_out(i,kind)and modes.step_out(i,mode)then
stepped=stepped+1
end
end
return stepped
end

function modes.admit_late(localIndex)
if not OF.util.is_host()then return false end

if localIndex~=nil then modes.turn_kept(localIndex)end
if not modes.is_running()then return false end

local mode=modes.current()
if mode==nil then return false end

if localIndex==nil or not modes.can_play(localIndex)then return false end

if OF.teams~=nil then OF.teams.add_late(localIndex)end

if modes.redeem_seat(localIndex)then return true end

if modes.deal_back_out(localIndex)then return true end

local role=nil

local late=modes.flow(mode).late
if string.sub(late,1,5)=="role:"then
role=string.sub(late,6)
elseif modes.state()==modes.COUNTDOWN then

role=modes.countdown_role(mode,localIndex)
elseif late~="watch"and mode.late_join~=nil and modes.flow_late_open(mode)then
role=mode.late_join(localIndex)
end
if role==nil or role==""then role=modes.WAITING end
modes.set_role(localIndex,role)
modes.seat_give(localIndex,nil,"new")

local np=gNetworkPlayers[localIndex]
if np==nil then return true end

OF.notify.send_to(np.globalIndex,"@ - you are @","info",6,mode.name,role)
return true
end

function modes.plain_role(except)
local counts,best,bestN={},nil,0
for i=0,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
if i~=except and np~=nil and np.connected then
local role=modes.role(i)
if modes.live_role(role)then
local n=(counts[role]or 0)+1
counts[role]=n
if n>bestN then best,bestN=role,n end
end
end
end
return best
end
function modes.countdown_role(mode,localIndex)
local role=nil
if type(mode.countdown_join)=="function"then
role=mode.countdown_join(localIndex)
elseif mode.late_join~=nil then
role=mode.late_join(localIndex)
end
if not modes.live_role(role)then role=modes.plain_role(localIndex)end
return role
end

function modes.back_in(localIndex,old,new)
if old~=true or new==true then return false end
if not modes.is_running()then return false end

if modes.role(localIndex)~=""then
return OF.util.is_host()and modes.come_back(localIndex)or false
end

if localIndex==0 and modes.state()~=modes.COUNTDOWN then modes.note_round_seen(false)end

if OF.util.is_host()and modes.admit_late(localIndex)and OF.util.asks(OF.net,"field_to_joiner")then
OF.net.field_to_joiner(localIndex)
end
return true
end

function modes.rejoin_class(mode)
if mode==nil then mode=modes.current()end
if type(mode)=="string"then mode=modes.BY_KEY[mode]end
if type(mode)~="table"then return nil end
local c=modes.REJOIN[mode.key]

if c==nil then return"out"end
if c~="out"and type(mode.rejoin_out)=="function"then
local ok,yes=pcall(mode.rejoin_out)
if ok and yes==true then return"out"end
end
return c
end

function modes.book_entry(localIndex)
if not modes.is_running()then return nil end
local book=modes.outBook
if book.round==nil then return nil end
local entry=out_entry_of(localIndex)
if entry==nil then return nil end
for n,seen in ipairs(book.who)do
if same_person(entry,seen)then return seen,n end
end
return nil
end

function modes.book_left(localIndex,id)
if not OF.util.is_host()or modes.state()~=modes.ACTIVE then return false end
if not modes.live_role(modes.role(localIndex))then return false end
local np=gNetworkPlayers[localIndex]
if np==nil then return false end
local book=out_book()
if book.round==nil then return false end
if id==nil then id=OF.util.player_id(localIndex)end
local entry={id=id,g=np.globalIndex}
for _,seen in ipairs(book.who)do
if same_person(entry,seen)then return false end
end
book.who[#book.who+1]={id=id,g=np.globalIndex,at=modes.since_start(),stepped=true,
team=OF.util.asks(OF.teams,"of")and OF.teams.of(localIndex)or nil}
return true
end

modes.PACKET_ZERO="gmzero"
modes.zeroed=0
function modes.zero_mine()
local mode=modes.current()
if mode~=nil and type(mode.rejoin_fresh)=="function"then
OF.util.report(pcall(mode.rejoin_fresh))
end
OF.util.publish_row(0,"ofScore",0)
modes.zeroed=modes.zeroed+1
return true
end
function modes.zero_score(localIndex)
if not OF.util.is_host()then return false end
local score=OF.util.score(localIndex)
local T=OF.teams
local team=OF.util.asks(T,"of")and T.of(localIndex)or""
if score>0 and team~=""and OF.util.asks(T,"in_play")and T.in_play()and OF.util.asks(T,"members")then
local mates={}
for _,e in ipairs(T.members(team))do
if e.localIndex~=localIndex then mates[#mates+1]=e.localIndex end
end
table.sort(mates)
if#mates>0 then
for mate,share in pairs(split_score(mates,score))do
local g=modes.global_of(mate)
if g~=nil then modes.pay_escrow(g,share)end
end
end
end
if localIndex==0 then return modes.zero_mine()end
return OF.util.send_to_player(localIndex,OF.packet_stamp({ofp=modes.PACKET_ZERO}))==true
end
OF.packet_kind(modes.PACKET_ZERO,{round=true,fields={}},function(data)
if not OF.util.from_host(data)or modes.state()~=modes.ACTIVE then return false end
return modes.zero_mine()
end)

function modes.seat_clear(localIndex)
if not OF.util.is_host()or localIndex==nil or not modes.is_running()then return false end
local seat=modes.seat_contract(modes.current())
if seat==nil or type(seat.take)~="function"then return false end
return OF.util.report(pcall(seat.take,localIndex))
end

function modes.deal_rejoin(localIndex)
if not OF.util.is_host()or localIndex==nil then return false end
local mode=modes.current()
if mode==nil then return false end
local seen,at=modes.book_entry(localIndex)
if seen==nil then return false end
local np=gNetworkPlayers[localIndex]
local gi=np~=nil and np.globalIndex or nil
local cls=modes.rejoin_class(mode)
local role=nil
if seen.byRound or cls=="out"then
cls="out"
else
if not modes.can_play(localIndex)then return false end
if cls=="role"and type(mode.caught_role)=="function"then
local ok,r=pcall(mode.caught_role,localIndex)
if ok and type(r)=="string"and r~=""then role=r end
if role~=nil and not modes.live_role(role)then cls,role="out",nil end
end
end
if cls=="out"then
modes.set_role(localIndex,modes.out_word(mode.key))
modes.seat_give(localIndex,nil,"out")
if gi~=nil then
OF.notify.send_to(gi,seen.byRound and"@ - you are already out of this round"
or"You left @ - you watch it and play the next one","info",6,mode.name)
end
return true,"out"
end

table.remove(modes.outBook.who,at)
local T=OF.teams

local side=seen.team
if type(mode.rejoin_side)=="function"then
local ok,s=pcall(mode.rejoin_side,localIndex)
if ok and type(s)=="string"and s~=""then side=s end
end
if side~=nil and side~=""and OF.util.asks(T,"in_play")and T.in_play()
and OF.util.asks(T,"set_here")then
if T.of(localIndex)~=side then T.set_here(localIndex,side)end
if OF.util.asks(T,"even_out")then T.even_out()end
end
if cls=="zero"then

modes.seat_clear(localIndex)
if type(mode.rejoin_zero)=="function"then OF.util.report(pcall(mode.rejoin_zero,localIndex))end
end
if role==nil and mode.rejoin_role~=nil then
if type(mode.rejoin_role)=="function"then
local ok,r=pcall(mode.rejoin_role,localIndex)
if ok then role=r end
else
role=mode.rejoin_role
end
end
if role==nil and mode.late_join~=nil then
local ok,r=pcall(mode.late_join,localIndex)
if OF.util.report(ok,r)then role=r end
end
if type(role)~="string"or role==""then role=modes.WAITING end
modes.set_role(localIndex,role)
modes.seat_give(localIndex,nil,"new")
if cls=="zero"then modes.zero_score(localIndex)end
if gi~=nil then
if cls=="zero"then
OF.notify.send_to(gi,"Back in @ - your score starts again at 0","info",6,mode.name)
else
OF.notify.send_to(gi,"Back in @ - you are @","info",6,mode.name,role)
end
end
modes.forget_participants()
return true,cls
end

function modes.come_back(localIndex)
if not OF.util.is_host()or not modes.is_running()then return false end
local role=modes.role(localIndex)
if role==""then return modes.admit_late(localIndex)end
if modes.state()~=modes.ACTIVE or modes.live_role(role)then return false end
if not modes.booked_by_tick(localIndex)then return false end
return modes.deal_rejoin(localIndex)
end

modes.mine={round=nil,putOut=nil}
function modes.note_my_role(oldRole,newRole)
if not modes.is_running()then return end
local stamp=modes.seat_stamp()
if modes.live_role(newRole)then
modes.mine.round=stamp
if modes.mine.putOut==stamp then modes.mine.putOut=nil end
return
end
if modes.live_role(oldRole)and OF.util.asks(OF.groups,"mine")and OF.groups.mine()==OF.groups.MODE then
local sr=OF.speedrun
local ticked=sr~=nil and sr.chose_out~=nil and sr.chose_out(0,sr.KIND_MODE)
local O=OF.outseat
local left=O~=nil and(O.leftRound==true or O.afkOut==true)
if not ticked and not left then modes.mine.putOut=stamp end
end
end

function modes.my_rejoin()
if modes.state()~=modes.ACTIVE then return nil end
local stamp=modes.seat_stamp()
if modes.mine.round~=stamp then return nil end
if modes.live_role(modes.role(0))then return nil end
if modes.mine.putOut==stamp then return"out"end
return modes.rejoin_told()
end

function modes.rejoin_told(mode)
if mode==nil then mode=modes.current()end
if type(mode)=="string"then mode=modes.BY_KEY[mode]end
local c=modes.rejoin_class(mode)
if c=="role"and type(mode)=="table"and type(mode.caught_out)=="function"then
local ok,yes=pcall(mode.caught_out)
if ok and yes==true then return"out"end
end
return c
end

hook_event(HOOK_ON_PLAYER_CONNECTED,on_player_connected)
hook_event(HOOK_ON_PLAYER_DISCONNECTED,on_player_disconnected)

do
local wasLeftOut={}
hook_event(HOOK_UPDATE,function()
if not OF.util.is_host()then return end
if(get_global_timer~=nil and get_global_timer()or 0)%15~=0 then return end
if not modes.is_running()then
if next(wasLeftOut)~=nil then wasLeftOut={}end
return
end
if not OF.util.asks(OF.idle,"left_out")then return end
for _,entry in ipairs(OF.util.connected_players())do
local li=entry.localIndex
local out=OF.idle.left_out(li)==true
if wasLeftOut[li]and not out and modes.role(li)==""then

if OF.util.asks(OF.groups,"forgive_away")then OF.groups.forgive_away(li)end
if modes.admit_late(li)and OF.util.asks(OF.net,"field_to_joiner")then
OF.net.field_to_joiner(li)
end
end
wasLeftOut[li]=out
end
end)
end

for i=0,MAX_PLAYERS-1 do
for _,key in ipairs({"ofNoRace","ofSpectating"})do
hook_on_sync_table_change(gPlayerSyncTable[i],key,i,function(_,old,new)
if i==0 and OF.util.asks(OF.guard,"repair_mine")then
OF.guard.repair_mine(key)
end
modes.forget_participants()
if key=="ofNoRace"then modes.back_in(i,old,new)end
end)
end
end

for i=1,MAX_PLAYERS-1 do
hook_on_sync_table_change(gPlayerSyncTable[i],"ofJailed",i,
function(tag,oldVal,newVal)
if OF.util.asks(OF.jail,"repair_row")then
OF.jail.repair_row(i)
end
if newVal~=oldVal then modes.forget_participants()end
end)
end

function modes.role(localIndex)
local s=gPlayerSyncTable[localIndex]
if s==nil then return""end
local role=s.ofRole
if role==nil then return""end
return role
end

function modes.live_role(role)
return role~=nil and role~=""and role~=modes.WAITING and modes.OUT_ROLES[role]~=true
end

function modes.set_role(localIndex,role)
if not OF.util.is_host()then
if localIndex~=0 then return false end
local state=modes.state()
if state==modes.COUNTDOWN or state==modes.LOBBY then return false end
end
if modes.live_role(role)and modes.state()==modes.ACTIVE and modes.booked_by_tick~=nil
and modes.booked_by_tick(localIndex)then
return false
end
OF.util.publish_row(localIndex,"ofRole",role)
return true
end

function modes.my_role()
return modes.role(0)
end

local rotation=0

local lastWinner=nil

local lastDeal={}

modes.dealHistory={}

function modes.last_deal()
return lastDeal
end

function modes.note_deal(players)
lastDeal={}
for _,entry in ipairs(players or{})do lastDeal[#lastDeal+1]=entry.localIndex end
end

function modes.forget_rotation()
rotation=0
lastWinner=nil
modes.lastWinnerMode=nil
modes.lastItJob=nil
lastDeal={}
modes.dealHistory={}
end

function modes.last_winner()
return lastWinner
end

function modes.note_winner(globalIndex,modeKey)
lastWinner=globalIndex
modes.lastWinnerMode=globalIndex~=nil and modeKey or nil
end

modes.PAIR_FROM=6
function modes.fair_minority(players,wanted)
players=math.floor(tonumber(players)or 0)
wanted=math.max(1,math.floor(tonumber(wanted)or 1))
if players>=modes.PAIR_FROM and wanted<2 then wanted=2 end
return math.max(1,math.min(wanted,players-1))
end

function modes.it_job(mode)
mode=mode or modes.current()
local key=mode~=nil and mode.key or nil
if type(key)~="string"or key==""then return"it"end
return key..".it"
end

function modes.deal_it(players,count,toWinner,opts)
local picked={}
local total=#players
if total==0 then return picked end
if type(opts)=="string"then opts={job=opts}end
opts=type(opts)=="table"and opts or{}

lastDeal={}
for _,entry in ipairs(players)do
table.insert(lastDeal,entry.localIndex)
end

count=math.max(1,math.min(math.floor(count or 1),total))
local job=opts.job or modes.it_job()
modes.lastItJob=job

local taken=0
local pool=players

local bonus={}
for key,extra in pairs(opts.bonus or{})do bonus[key]=extra end
if toWinner then
local mode=modes.current()
if lastWinner~=nil and mode~=nil and modes.lastWinnerMode==mode.key then
for _,entry in ipairs(pool)do
if entry.np~=nil and entry.np.globalIndex==lastWinner then
local key=modes.deal_key(entry)
bonus[key]=(bonus[key]or 0)+OF.fair.WIN_BONUS
end
end
end

lastWinner=nil
end

if taken<count and#pool>0 then
modes.pick_fair(pool,count-taken,picked,0,modes.deal_history(job),rotation,{bonus=bonus})
end

if not opts.quiet then
local history=modes.deal_history(job)
local holders,sum,n={},0,0
for _,entry in ipairs(players)do
local key=modes.deal_key(entry)
sum,n=sum+(history.count[key]or 0),n+1
local np=entry.np or gNetworkPlayers[entry.localIndex]
if picked[entry.localIndex]and np~=nil then
holders[#holders+1]={np.globalIndex,history.count[key]or 0}
end
end
OF.fair.publish_brief(holders,n>0 and sum/n or 0)
end

rotation=rotation+1
return picked
end

do
local drawState=nil
modes.deal_draw=function()
if drawState==nil then
local seed=48271
if type(get_time)=="function"then
local ok,now=pcall(get_time)
if ok and type(now)=="number"then seed=math.floor(now*1000)end
end
drawState=seed%2147483647
if drawState<=0 then drawState=1 end
end
drawState=(drawState*48271)%2147483647
return drawState/2147483647
end
end

function modes.pick_fair(players,count,picked,taken,history,start,opts)
opts=type(opts)=="table"and opts or{}
local total=#players
start=start or 0
history.owed=history.owed or{}
local cands={}
for place=0,total-1 do
local entry=players[((start+place)%total)+1]
if entry~=nil and not picked[entry.localIndex]then
local key=modes.deal_key(entry)
cands[#cands+1]={entry=entry,place=place,key=key,draw=modes.deal_draw(),
owed=history.owed[key]or 0,bonus=opts.bonus~=nil and opts.bonus[key]or 0,
blocked=(history.number or 0)>0 and history.last[key]==history.number}
end
end
local need=count-(taken or 0)
if need>0 then
for _,one in ipairs(OF.fair.choose(cands,need,opts.profile or OF.fair.PUBLIC))do
picked[one.entry.localIndex]=true
end
end

local keys,got={},{}
for _,entry in ipairs(opts.over or players)do
local key=modes.deal_key(entry)
keys[#keys+1]=key
if picked[entry.localIndex]then got[key]=true end
end
OF.fair.settle(history,keys,got)
return picked
end

function modes.deal_history(job)
job=job or"it"
if job=="it"and modes.lastItJob~=nil then job=modes.lastItJob end
local history=modes.dealHistory[job]
if history==nil then
history={count={},last={},number=0,rotation=0,owed={},streak={},
seen={},share={},job=job}
modes.dealHistory[job]=history
end
return history
end

function modes.deal_fair(players,count,job,opts)
local picked={}
local total=#players
if total==0 then return picked end
count=math.max(1,math.min(math.floor(count or 1),total))
local history=modes.deal_history(job or"job")
modes.pick_fair(players,count,picked,0,history,history.rotation%total,opts)
history.rotation=history.rotation+1
return picked
end

function modes.deal_key(entry)

local id=entry.localIndex~=nil and(OF.util.asks(OF.fair,"person")
and OF.fair.person(entry.localIndex)or OF.util.player_id(entry.localIndex))
if id~=nil and id~=false then return id end
local np=entry.np
return"g"..tostring(np~=nil and np.globalIndex or entry.localIndex)
end

function modes.dealt_count(key,job)
return modes.deal_history(job).count[key]or 0
end

modes.forgedRoles=modes.forgedRoles or 0

local ROLE_GRACE_FRAMES=90
local roleGraceLeft=nil

local function put_the_role_back(localIndex)
modes.set_role(localIndex,"")
modes.forgedRoles=modes.forgedRoles+1
OF.guard.note(OF.lang.t("a role handed out with no round running"))
end

function modes.settle_role_grace()
if roleGraceLeft==nil then return end

if modes.state()~=modes.OFF then
roleGraceLeft=nil
return
end
roleGraceLeft=roleGraceLeft-1
if roleGraceLeft>0 then return end
roleGraceLeft=nil

if OF.util.is_host()then return end
local row=gPlayerSyncTable[0]
if row==nil then return end
local role=row.ofRole
if role==nil or role==""then return end
put_the_role_back(0)
end

function modes.forget_role_grace()
roleGraceLeft=nil
end

function modes.repair_role(localIndex)
if modes.state()~=modes.OFF then return false end
if localIndex~=0 and not OF.util.is_host()then return false end

local row=gPlayerSyncTable[localIndex]
if row==nil then return false end
local role=row.ofRole
if role==nil or role==""then return false end

if localIndex==0 and not OF.util.is_host()then
roleGraceLeft=ROLE_GRACE_FRAMES
return false
end

put_the_role_back(localIndex)
return true
end

for i=0,MAX_PLAYERS-1 do
hook_on_sync_table_change(gPlayerSyncTable[i],"ofRole",i,
function(_,oldRole,newRole)
if modes.repair_role(i)then return end

if oldRole~=newRole then modes.hear_role(i,oldRole,newRole)end

if i==0 and oldRole~=newRole then modes.note_my_role(oldRole,newRole)end
end)
end

function modes.marked_place()
local mode=modes.current()
if mode==nil or mode.place==nil then return nil end
if not modes.is_running()then return nil end
return mode.place()
end

function modes.may_attack(attacker,victim)
if not modes.is_running()then return true end
if attacker~=nil
and modes.left_out_of_this_round(attacker.playerIndex)then
return false
end
if victim~=nil
and modes.left_out_of_this_round(victim.playerIndex)then
return false
end

if(victim~=nil and modes.is_down(victim.playerIndex))
or(attacker~=nil and modes.is_down(attacker.playerIndex))then
return false
end
local mode=modes.current()
if mode==nil or mode.may_attack==nil then return true end
return mode.may_attack(attacker,victim)~=false
end

function modes.marked_player(localIndex)
local mode=modes.current()
if mode==nil or mode.marked_player==nil then return nil end
if not modes.is_running()then return nil end
return mode.marked_player(localIndex)
end

function modes.reset_mode_settings(modeKey)
if not OF.perms.can_set_up()then return false,"Your rank cannot do that.","speedrun"end
local mode=modes.BY_KEY[modeKey]
if mode==nil then return false,"No such game mode."end
modes.optionChoice[modeKey]=nil
modes.targetChoice[modeKey]=nil
if OF.mapvote~=nil and type(OF.mapvote.wantVote)=="table"then OF.mapvote.wantVote[modeKey]=nil end
if OF.util.asks(OF.notify,"show")then
OF.notify.show("@'s settings are back to how it ships.","info",4,OF.lang.t(mode.name))
end
return true
end
function modes.reset_all_mode_settings()
if not OF.perms.can_set_up()then return false,"Your rank cannot do that.","speedrun"end
for _,mode in ipairs(modes.LIST)do
modes.optionChoice[mode.key]=nil
modes.targetChoice[mode.key]=nil
if OF.mapvote~=nil and type(OF.mapvote.wantVote)=="table"then OF.mapvote.wantVote[mode.key]=nil end
end
if OF.util.asks(OF.notify,"show")then
OF.notify.show("Every game mode's settings are back to how they ship.","info",4)
end
return true
end

function modes.reset_options()
local moved=modes.arenaChoice~=nil or modes.levelChoice~=nil
modes.arenaChoice,modes.levelChoice=nil,nil
return moved
end

function modes.marker_occluded(kind)
local mode=modes.current()
if mode==nil or mode.marker_occluded==nil then return nil end
if not modes.is_running()then return nil end
return mode.marker_occluded(kind)
end

local function local_state_seen_by(np)
if np==nil then return nil end
local was=OF.util.optional("lag_compensation_get_local_state",nil,np)
if was==nil or was.pos==nil then return nil end
return was
end

modes.local_state_seen_by=local_state_seen_by

modes.RELAY_FRESH=30
local function seen_now(index,np)
if index==0 then return true end
if np.currPositionValid then return true end
local at=modes.relayedAt~=nil and modes.relayedAt[index]or nil
if at==nil or get_global_timer==nil then return false end
return get_global_timer()-at<=modes.RELAY_FRESH
end
modes.seen_now=seen_now

function modes.distance(aIndex,bIndex)
local na,nb=gNetworkPlayers[aIndex],gNetworkPlayers[bIndex]
if na==nil or nb==nil then return nil end
if na.currLevelNum~=nb.currLevelNum then return nil end
if na.currAreaIndex~=nb.currAreaIndex then return nil end
if not seen_now(aIndex,na)or not seen_now(bIndex,nb)then return nil end

local ma,mb=gMarioStates[aIndex],gMarioStates[bIndex]
if ma==nil or mb==nil then return nil end

if aIndex==0 and bIndex~=0 then
ma=local_state_seen_by(nb)or ma
end

local dx=ma.pos.x-mb.pos.x
local dy=ma.pos.y-mb.pos.y
local dz=ma.pos.z-mb.pos.z
return math.sqrt(dx*dx+dy*dy+dz*dz)
end

local TAG_MOVES={}
do
local named={
ACT_JUMP_KICK,
ACT_GROUND_POUND,ACT_GROUND_POUND_LAND,
ACT_PUNCHING,ACT_MOVE_PUNCHING,ACT_WATER_PUNCH,
ACT_DIVE,ACT_DIVE_SLIDE,
ACT_SLIDE_KICK,ACT_SLIDE_KICK_SLIDE,

ACT_FORWARD_ROLLOUT,ACT_BACKWARD_ROLLOUT,
}

for index=1,12 do
if named[index]~=nil then TAG_MOVES[named[index]]=true end
end
end

modes.TAG_MOVES=TAG_MOVES

local ON_A_POLE={}
do
local named={
ACT_HOLDING_POLE,ACT_CLIMBING_POLE,ACT_GRAB_POLE_SLOW,
ACT_GRAB_POLE_FAST,ACT_TOP_OF_POLE,ACT_TOP_OF_POLE_TRANSITION,
}
for index=1,6 do
if named[index]~=nil then ON_A_POLE[named[index]]=true end
end
end

modes.CANNOT_ATTACK={}
do
local CANNOT_ATTACK=modes.CANNOT_ATTACK
local named={
ACT_FLYING,ACT_SHOT_FROM_CANNON,ACT_FLYING_TRIPLE_JUMP,
ACT_BUTT_SLIDE,ACT_STOMACH_SLIDE,ACT_HOLD_BUTT_SLIDE,
ACT_HOLD_STOMACH_SLIDE,ACT_BUTT_SLIDE_AIR,ACT_HOLD_BUTT_SLIDE_AIR,
ACT_CROUCH_SLIDE,
ACT_START_HANGING,ACT_HANGING,ACT_HANG_MOVING,ACT_LEDGE_GRAB,
ACT_LEDGE_CLIMB_SLOW_1,ACT_LEDGE_CLIMB_SLOW_2,ACT_LEDGE_CLIMB_FAST,
ACT_RIDING_SHELL_GROUND,ACT_RIDING_SHELL_JUMP,ACT_RIDING_SHELL_FALL,
}
for index=1,20 do
if named[index]~=nil then CANNOT_ATTACK[named[index]]=true end
end
end

modes.TAG_MOVES=TAG_MOVES
modes.ON_A_POLE=ON_A_POLE

local function feet_are_wet(m)
if m==nil then return false end
if OF.util.asks(OF.cheats,"hover_wet")then return OF.cheats.hover_wet(m)end
if ACT_FLAG_SWIMMING==nil then return false end
return OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)
end

do
local function tag_kind(m)
if m==nil then return nil end
local action=m.action or 0
if TAG_MOVES[action]then return"attack"end
if ON_A_POLE[action]or modes.CANNOT_ATTACK[action]then return"contact"end
if feet_are_wet(m)then return"contact"end
return nil
end
modes.tag_kind=tag_kind

local function tag_move_now(m)
return tag_kind(m)~=nil
end

modes.TAG_GRACE=10
modes.tagSeenAt={}
local tagFrame=0

function modes.note_tag_moves()
tagFrame=tagFrame+1
for i=0,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
if np~=nil and np.connected and tag_move_now(gMarioStates[i])then
modes.tagSeenAt[i]=tagFrame
end
end
end

function modes.tag_move(taggerLocal)
local m=gMarioStates[taggerLocal]
if m==nil then return false end
if tag_move_now(m)then return true end
local seen=modes.tagSeenAt[taggerLocal]
return seen~=nil and tagFrame-seen<=modes.TAG_GRACE
end

modes.CLAIM_SLACK=2.5
function modes.tag_lands(taggerLocal,targetLocal,reach,distance)
if taggerLocal==nil or targetLocal==nil or taggerLocal==targetLocal then
return false
end
if taggerLocal~=0 and targetLocal~=0 then return false end
local nt,ng=gNetworkPlayers[taggerLocal],gNetworkPlayers[targetLocal]
if nt==nil or ng==nil then return false end
if nt.currActNum~=ng.currActNum then return false end
if distance==nil then
if targetLocal==0 then
distance=modes.distance(0,taggerLocal)
else
distance=modes.distance(targetLocal,0)
end
end
if distance==nil or reach==nil then return false end
if distance<reach and modes.tag_move(taggerLocal)then return true end
if targetLocal==0 and distance<reach*modes.CLAIM_SLACK
and modes.hit_claimed(taggerLocal)then
return true
end
return false
end

modes.PACKET_HIT="gmhit"
modes.HIT_CLAIM_FRAMES=15
modes.hitClaimAt={}
local claimSentAt={}

function modes.send_hit_claim(victimLocal)
if type(victimLocal)~="number"or victimLocal<=0 then return false end
local np=gNetworkPlayers[victimLocal]
local me=gNetworkPlayers[0]
if np==nil or not np.connected or me==nil then return false end

local last=claimSentAt[victimLocal]
if last~=nil and tagFrame-last<5 then return false end
claimSentAt[victimLocal]=tagFrame

return OF.util.send_to_player(victimLocal,OF.packet_stamp({
ofp=modes.PACKET_HIT,g=me.globalIndex,v=np.globalIndex}))==true
end

function modes.receive_hit_claim(data)
if type(data)~="table"or data.ofp~=modes.PACKET_HIT then return false end
local me=gNetworkPlayers[0]
if me==nil or tonumber(data.v)~=me.globalIndex then return false end
local li=OF.util.local_from_global(tonumber(data.g)or-1)
if li==nil or li<=0 then return false end
modes.hitClaimAt[li]=tagFrame
return true
end

function modes.hit_claimed(attackerLocal)
local at=modes.hitClaimAt[attackerLocal]
return at~=nil and tagFrame-at<=modes.HIT_CLAIM_FRAMES
end

function modes.forget_hit_claims()
modes.hitClaimAt={}
claimSentAt={}
modes.tagSeenAt={}
if modes.forget_contact_tags~=nil then modes.forget_contact_tags()end
end

function modes.note_engine_hit(attackerLocal)
if type(attackerLocal)~="number"or attackerLocal<=0 then return false end
modes.hitClaimAt[attackerLocal]=tagFrame
return true
end
end

function modes.untaggable(localIndex)
local m=gMarioStates[localIndex or 0]
if m==nil or ACT_IN_CANNON==nil then return false end
return m.action==ACT_IN_CANNON
end

local hostPhaseTimer=0

local REPIN_FRAMES=30
local repinIn=nil

modes.lobbyState={held=nil}

function modes.room_moving()
if not OF.util.is_host()then return false end
if modes.state()~=modes.ACTIVE then return false end

if OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()then return false end
repinIn=-1
return true
end

hook_event(HOOK_ON_LEVEL_INIT,function()
if repinIn==-1 then repinIn=REPIN_FRAMES end
end)

local OVERTIME_MAX=60*30

modes.OVERTIME_MAX=OVERTIME_MAX

local NOWIN_FRAMES=20

local nowinFrames=0

function modes.nowin_frames()
if not OF.util.is_host()then return 0 end
return nowinFrames
end

function modes.forget_nowin()
nowinFrames=0
end

local SETTLE_FRAMES=30

local settleFrames=0

function modes.settle_frames()
if not OF.util.is_host()then return 0 end
return settleFrames
end

function modes.forget_settle()
settleFrames=0
end

local function cap_can_draw(mode)

return mode.resultsBy~="splits"
end

modes.CAP_DEFAULTS={

{"symmetric",function(mode)return mode.symmetric==true end},

{"teamCount",function(mode)return modes.can_have_sides(mode)and 2 or 1 end},

{"hasObjective",function(mode)return mode.target~=nil end},
{"canDraw",cap_can_draw},

{"overtime",function(mode)
return mode.symmetric==true and mode.overtime~=nil
end},

{"tiebreak",cap_can_draw},

{"noTags",function(mode)return mode.caps~=nil and mode.caps.noTags==true end},
}

function modes.caps(mode)
local out={}
for _,entry in ipairs(modes.CAP_DEFAULTS)do
local name,derive=entry[1],entry[2]
local declared=nil
if type(mode)=="table"and type(mode.caps)=="table"then
declared=mode.caps[name]
end
if declared~=nil then
out[name]=declared
elseif type(mode)=="table"then
out[name]=derive(mode)
else
out[name]=false
end
end
return out
end

modes.OVERTIME=5

function modes.phase()
local state=modes.state()
if state==modes.ACTIVE and modes.overtime_seconds()~=nil then
return modes.OVERTIME
end
return state
end

modes.LADDER={
{key="lead",name="time in front"},
{key="first",name="getting in front first",lower=true},
}

function modes.rung_name(key)
for _,rung in ipairs(modes.LADDER)do
if rung.key==key then return rung.name end
end
return""
end

modes.tiebreakOff={}

function modes.tiebreak_on(key)
return modes.tiebreakOff[key]~=true
end

function modes.tie_row_shown(mode)
if mode==nil or not modes.caps(mode).tiebreak then return false end
if type(mode.catchers)=="table"then return false end
return true
end

modes.MAPVOTE_ACTION="modemapvote"
modes.SIDES_ACTION="modesides"
modes.TIEBREAK_ACTION="modetiebreak"
function modes.target_of(want,now)
if want=="on"then return true end
if want=="off"then return false end
return not now
end

modes.LOCK_MAP,modes.LOCK_SET="x.mappick","x.modeset"
function modes.setup_row(feature,text,r,g,b,action,ask)
local panel=OF.panel
local lockKey=modes.LOCK_SET
if feature=="mappick"then feature,lockKey="speedrun",modes.LOCK_MAP end
local built
if not OF.perms.can_set_up()then
built=panel.gated_row(feature,text,r,g,b,action)
else
local press=action
if ask~=nil and not OF.util.is_host()then press=ask end
built=panel.row(text,r,g,b,press)
built.feature=feature
end
return panel.lock_gate(lockKey,built)
end

function modes.setup_locked(map)
return OF.perms.lock_says(map and modes.LOCK_MAP or modes.LOCK_SET)
end

function modes.ask_setup(name,x,y,z)
return function()
return OF.util.report(OF.net.setup_does(name,x,y,z))
end
end

function modes.tell_cohosts(name,value,except)
if OF.util.asks(OF.panel,"tell_cohosts")then
return OF.panel.tell_cohosts(name,value,nil,except)
end
return 0
end

hook_event(HOOK_ON_MODS_LOADED,function()

if modes.iso_settle_soon~=nil then modes.iso_settle_soon(60,true)end
if not OF.util.asks(OF.net,"register_setup_action")then return end
OF.net.register_setup_action(modes.MAPVOTE_ACTION,function(asker,key,want)
key=tostring(key or"")
if modes.BY_KEY==nil or modes.BY_KEY[key]==nil then
return false,"No such game mode."
end
local ok,why=OF.mapvote.set_wanted(key,
modes.target_of(want,OF.mapvote.wanted(key)))
if not ok then return false,why end
local value=key.."="..(OF.mapvote.wanted(key)and"on"or"off")
modes.tell_cohosts(modes.MAPVOTE_ACTION,value,asker)
return true,nil,value
end,function(value)
local key,on=string.match(value,"^([%w_]+)=(%a+)$")
if key~=nil then OF.mapvote.wantVote[key]=(on=="on")or nil end
end)
OF.net.register_setup_action(modes.SIDES_ACTION,function(asker,want)
local ok,why=modes.set_sides(modes.target_of(want,modes.wantSides))
if not ok then return false,why end
local value=modes.wantSides and"on"or"off"
modes.tell_cohosts(modes.SIDES_ACTION,value,asker)
return true,nil,value
end,function(value)modes.wantSides=value=="on"end)
OF.net.register_setup_action(modes.TIEBREAK_ACTION,function(asker,key,want)
key=tostring(key or"")
if modes.BY_KEY==nil or modes.BY_KEY[key]==nil then
return false,"No such game mode."
end
local ok,why=modes.set_tiebreak(modes.target_of(want,modes.tiebreak_on(key)),key)
if not ok then return false,why end
local value=key.."="..(modes.tiebreak_on(key)and"on"or"off")
modes.tell_cohosts(modes.TIEBREAK_ACTION,value,asker)
return true,nil,value
end,function(value)
local key,on=string.match(value,"^([%w_]+)=(%a+)$")
if key~=nil then modes.tiebreakOff[key]=(on~="on")or nil end
end)

if OF.panel~=nil and type(OF.panel.COHOST_NOW)=="table"then
OF.panel.COHOST_NOW[modes.SIDES_ACTION]=function()
return{modes.wantSides and"on"or"off"}
end
OF.panel.COHOST_NOW[modes.TIEBREAK_ACTION]=function()
local out={}
for key in pairs(modes.tiebreakOff)do out[#out+1]=key.."=off"end
return out
end
end
end)

function modes.set_tiebreak(on,key)
if not OF.perms.can_set_up()then
return false,"Your rank cannot do that.","speedrun"
end
local held=modes.setup_locked(false)
if held~=nil then return false,held end
if not OF.util.is_host()then
return false,"Only the host decides how a level round ends."
end
if key==nil then
local running=modes.current()
key=running~=nil and running.key
or(OF.panel~=nil and OF.panel.modeKey)or nil
end
if key==nil or modes.BY_KEY[key]==nil then return false,"No such game mode."end
modes.tiebreakOff[key]=(on~=true)or nil
return true
end

modes.wantSides=false

function modes.set_sides(on)
if not OF.perms.can_set_up()then
return false,"Your rank cannot do that.","speedrun"
end
local held=modes.setup_locked(false)
if held~=nil then return false,held end
if not OF.util.is_host()then
return false,"Only the host decides whether a round has sides."
end
modes.wantSides=(on==true)
return true
end

function modes.sides_wanted(mode)
if not modes.can_have_sides(mode)then return false end

if OF.util.asks(OF.teams,"by_nature")and OF.teams.by_nature(mode)then
return true
end
return modes.wantSides==true
end

function modes.can_have_sides(mode)
if type(mode)~="table"then return false end
return mode.teams~=nil and mode.teams~=false
end

function modes.sides_effect(mode)
if not modes.can_have_sides(mode)then return nil end
local said=mode.blurbTeams
if type(said)~="string"or said==""then return nil end
return said
end

function modes.sides_capable()
local out={}
for _,mode in ipairs(modes.LIST)do
if modes.can_have_sides(mode)then table.insert(out,mode)end
end
return out
end

local ledger=nil
local ledgerSecond=-1

local ledgerSaw=false

local function forget_ledger()
ledger=nil
ledgerSecond=-1
ledgerSaw=false
end

modes.forget_ledger=forget_ledger

function modes.forget_ledger_seat(localIndex)
if ledger==nil or type(localIndex)~="number"then return false end
ledger[localIndex]=nil
return true
end

function modes.ledger_lead(key)
local held=ledger~=nil and ledger[key]or nil
return held~=nil and held.lead or nil
end

local function standing_now(mode)
if type(mode)=="table"and mode.ledger_standing~=nil then
local ok,list=pcall(mode.ledger_standing)
if ok and type(list)=="table"and#list>0 then return list end
end

if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then
local list={}
for _,team in ipairs(OF.teams.LIST)do
table.insert(list,{key="t:"..team.key,
score=OF.teams.score(team.key)})
end
return list
end

local list={}
for _,entry in ipairs(modes.played())do
local row=gPlayerSyncTable[entry.localIndex]
table.insert(list,{key=entry.localIndex,
score=OF.util.row_score(row)})
end
return list
end

local function sample_standing(second)
if not OF.util.is_host()then return end
if second==ledgerSecond then return end
ledgerSecond=second
if ledger==nil then ledger={}end

local list=standing_now(modes.current())

local best,leader,tied=nil,nil,false
for _,entry in ipairs(list)do
if type(entry.score)=="number"then
local held=ledger[entry.key]
if held==nil then
held={lead=0,first=nil}
ledger[entry.key]=held
end
if best==nil or entry.score>best then
best,leader,tied=entry.score,entry.key,false
elseif entry.score==best then
tied=true
end
end
end

if leader==nil or tied then return end
local held=ledger[leader]
held.lead=held.lead+1
ledgerSaw=true
if held.first==nil then held.first=second end
end

local function rung_value(key,party)
if key=="lead"then
local held=ledger~=nil and ledger[party.key]or nil
return held~=nil and held.lead or 0
end
if key=="first"then
local held=ledger~=nil and ledger[party.key]or nil

return held~=nil and held.first or nil
end

return nil
end

local function climb(rung,parties)
local best,kept,runnerUp=nil,{},nil
for _,party in ipairs(parties)do
local value=rung_value(rung.key,party)
if type(value)=="number"then
local better=best==nil
or(rung.lower and value<best)
or(not rung.lower and value>best)
if better then
if best~=nil then runnerUp=best end
best,kept=value,{party}
elseif value==best then
table.insert(kept,party)
elseif runnerUp==nil
or(rung.lower and value<runnerUp)
or(not rung.lower and value>runnerUp)then
runnerUp=value
end
end
end

if#kept~=1 then return nil end
return kept[1],best,runnerUp
end

function modes.same_job()
local mode=modes.current()
if mode~=nil and modes.caps(mode).symmetric then return true end

local seen=nil
for _,entry in ipairs(modes.played())do
local role=modes.role(entry.localIndex)
if role~=""and role~=modes.WAITING then
if seen==nil then
seen=role
elseif role~=seen then
return false
end
end
end
return true
end

modes.TIME_UP="Time!"
modes.LAST_OUT="Nobody made it - @ won by going out last."
modes.FORFEIT="Forfeit - @ is the only one left."
modes.NO_CONTEST="No contest - nobody was left to finish it."
modes.ENDINGS={
[modes.TIME_UP]={name="time",draw=true},
[modes.LAST_OUT]={name="last one out",draw=false},
[modes.FORFEIT]={name="forfeit",draw=false},
[modes.NO_CONTEST]={name="no contest",draw=false},
}

function modes.ending_of(text)
if type(text)~="string"then return nil end
local ending=modes.ENDINGS[text]
return ending~=nil and ending.name or nil
end

function modes.is_draw(text)
if type(text)~="string"then return false end

local ending=modes.ENDINGS[text]
if ending~=nil then return ending.draw end

return string.find(string.lower(text),"%f[%a]draw%f[%A]")~=nil
end

local function tied_parties()
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then
local best,kept=nil,{}
for _,team in ipairs(OF.teams.LIST)do
local score=OF.teams.score(team.key)
if best==nil or score>best then
best,kept=score,{team}
elseif score==best then
table.insert(kept,team)
end
end
if#kept<2 then return{}end
local parties={}
for _,team in ipairs(kept)do
table.insert(parties,{key="t:"..team.key,name=OF.teams.side_name(team.key),
team=team.key})
end
return parties
end

local played=modes.played()
local _,names=modes.best_of(played,function(entry)
local row=gPlayerSyncTable[entry.localIndex]
return OF.util.row_score(row)
end)
if#names<2 then return{}end

local parties={}
for _,entry in ipairs(played)do
for _,name in ipairs(names)do
if entry.np.name==name then
table.insert(parties,{key=entry.localIndex,
name=entry.np.name})
end
end
end
return parties
end

function modes.settle_draw()
if not OF.util.is_host()then return nil end

local mode=modes.current()
if mode==nil or not modes.caps(mode).tiebreak then return nil end
if not modes.tiebreak_on(mode.key)then return nil end
if not modes.same_job()then return nil end

if not ledgerSaw then return nil end

local parties=tied_parties()
if#parties<2 then return nil end

for _,rung in ipairs(modes.LADDER)do
local won,best,runnerUp=climb(rung,parties)
if won~=nil then
local figures=tostring(best)
if runnerUp~=nil then
figures=figures.."-"..tostring(runnerUp)
end
local winner=won.name
if won.team~=nil then winner={team=won.team}end
return winner,rung.key,won.name,figures
end
end
return nil
end

modes.PACKET_ASK="gmask"
local lobbyArenaWas=nil

local function ask_host(go,key)
local packet={ofp=modes.PACKET_ASK,go=go}

if key~=nil and key~=""then packet.key=key end

local what,chosen=modes.place_for(key)
if what=="arena"then
packet.arena=chosen
elseif what=="level"then
packet.lvl=chosen.level
packet.ar=chosen.area or 1
packet.act=chosen.act or 1
end
return OF.util.send_to_host(packet)
end

function modes.tell_to(token,message,kind,seconds,value,second)
if not OF.util.is_host()then return 0 end
if OF.util.asks(OF.notify,"hushes")and OF.notify.hushes(OF.notify.KINDS[kind]and kind or"info")then
return 0
end
if OF.util.asks(OF.groups,"toast")then
return OF.groups.toast(token,message,kind,seconds,value,second)
end
return modes.tell_round(message,kind,seconds,value,second)
end
function modes.tell_round(message,kind,seconds,value,second)
return modes.tell_to("MODE",message,kind,seconds,value,second)
end
function modes.tell_lobby(message,kind,seconds,value,second)
return modes.tell_to("VOTE",message,kind,seconds,value,second)
end

do
local function seat_is_away(entry)
local row=gPlayerSyncTable[entry.localIndex]
return row~=nil and row.ofIdle==true
end

function modes.deal_list(players)
local kept,away={},{}
for _,entry in ipairs(players or{})do
if seat_is_away(entry)then
away[#away+1]=entry
else
kept[#kept+1]=entry
end
end
return kept,away
end

function modes.seat_the_away(away)
for _,entry in ipairs(away or{})do
modes.set_role(entry.localIndex,modes.WAITING)
end
if#(away or{})>0 then modes.forget_participants()end
end

function modes.drop_the_away()
if not OF.util.is_host()then return 0 end
local state=modes.state()
if state~=modes.ACTIVE and state~=modes.COUNTDOWN then return 0 end
local dropped=0
for _,entry in ipairs(OF.util.connected_players())do
local li=entry.localIndex
local role=modes.role(li)
local np=entry.np or gNetworkPlayers[li]
local dealt=role~=nil and role~=""and role~=modes.WAITING
and not modes.OUT_ROLES[role]
if dealt and seat_is_away(entry)then
modes.set_role(li,modes.WAITING)
modes.forget_participants()
dropped=dropped+1
if OF.util.asks(OF.notify,"send_all")and np~=nil and np.name~=nil then
modes.tell_round("@ is away - out of this round.","info",4,np.name)
end
end
end
return dropped
end
end

function modes.deal_round(mode,players,options,arenaKey,askedLimit)
options=options or{}
local away
players,away=modes.deal_list(players)

if mode.odd_out~=nil then
local at=mode.odd_out(players)
local odd=at~=nil and players[at]or nil
if odd~=nil then
table.remove(players,at)
away[#away+1]=odd
local np=gNetworkPlayers[odd.localIndex]
if np~=nil and OF.util.asks(OF.notify,"send_to")then
OF.notify.send_to(np.globalIndex,"@ - @","info",8,mode.name,
"You are the odd one out - this is a 1v1 game, so you stay out of this round.")
end
end
end

if OF.util.asks(OF.groups,"enter")then OF.groups.enter(OF.groups.MODE,players)end
if mode.setup~=nil then modes.outside_call(mode,mode.setup,players,options)end
modes.seat_the_away(away)

if askedLimit==nil then
OF.util.publish("ofGmLimit",
modes.scale_clock(gGlobalSyncTable.ofGmLimit,arenaKey,mode))
end

OF.util.publish("ofGmSecs",gGlobalSyncTable.ofGmLimit or 0)
end

function modes.start_busy(askerLocal)
if askerLocal==nil or not modes.is_open()then return nil end
return OF.lang.t("A round is running - stop it first.")
end

function modes.lock_refusal(key,options)
if type(options)=="table"and options.session==true then return nil end
return OF.perms.lock_says("m."..tostring(key))
end

function modes.start_round(key,options,askerLocal)
local held=OF.util.asks(OF.rules,"hold_dress")and OF.rules.hold_dress()
if not held then return modes.start_round_now(key,options,askerLocal)end
local result=table.pack(pcall(modes.start_round_now,key,options,askerLocal))
OF.rules.send_dress()
if not result[1]then error(result[2],0)end
return table.unpack(result,2,result.n)
end

function modes.start_round_now(key,options,askerLocal)
if OF.wireWatch then OF.wire_mark("a round started")end
local locked=modes.lock_refusal(key,options)
if locked~=nil then return false,locked end

local refused=OF.util.asks(OF.romhack,"rounds_refused")and OF.romhack.rounds_refused()or nil
if refused~=nil then return false,refused end

local pinnedWhy=OF.util.asks(OF.romhack,"pinned_refusal")
and OF.romhack.pinned_refusal(modes.BY_KEY[key])or nil
if pinnedWhy~=nil then return false,pinnedWhy end
if not OF.perms.can("mode_start")then
return false,"Your rank cannot do that.","mode_start"
end

local mode=modes.BY_KEY[key]
if mode==nil then return false,"No such game mode."end

if type(mode.starts_as)=="function"then
local ok,other=pcall(mode.starts_as,options)
if ok and type(other)=="string"and other~=key and modes.BY_KEY[other]~=nil
and type(modes.BY_KEY[other].starts_as)~="function"then
return modes.start_round(other,options,askerLocal)
end
end

if OF.util.asks(OF.mapvote,"running")and OF.mapvote.running()
and not(type(options)=="table"and options.voted==true)then
return false,OF.lang.t("The lobby is voting for the map.")
end

local busy=modes.start_busy(askerLocal)
if busy~=nil then return false,busy end

local players=modes.participants()
if#players<1 then

modes.say_who_is_sitting_out()
return false,OF.lang.fill("That mode needs at least @ players.",mode.minPlayers or 2)
end

if mode.playable_here~=nil then
local asked,able,why=modes.as_anchor(mode.playable_here)
if asked and not able then
return false,why or OF.lang.t("That mode cannot be played here.")
end
end
local nowhere=modes.nowhere_to_play(key)
if nowhere~=nil then return false,nowhere end

if not OF.util.is_host()then
if not ask_host("start",key)then
return false,"No host to ask yet - try again in a second."
end
return true,"asked"
end

options=options or{}

local pinPlace=OF.util.asks(OF.groups,"pinned_place")and OF.groups.pinned_place()or nil
if pinPlace~=nil then
options.place=pinPlace
options.arena=nil
end

modes.roundMods=options.mods or mode.mods or""
if type(mode.options)=="table"then
for _,option in ipairs(mode.options)do
local picked=modes.option_pick(mode.key,option.key)
if options.mods~=nil and option~=modes.FIRSTPERSON_ROW then picked=nil end

if type(mode.row_shown)=="function"and not modes.option_shown(mode,option)then picked=nil end
for _,choice in ipairs(option.choices or{})do
if picked~=nil and choice.key==picked and type(choice.mods)=="string"
and choice.mods~=""then
if modes.roundMods==""then
modes.roundMods=choice.mods
else
modes.roundMods=modes.roundMods..","..choice.mods
end
end
end
end
end

if modes.is_open()or modes.is_over()then
modes.stop(true)
end

if OF.util.asks(OF.mapvote,"takes_over")
and OF.mapvote.takes_over(key,options)then
return true,OF.lang.t("The lobby is voting for the map.")
end

modes.forget_participants()
players=modes.participants()

local waits=#players<modes.round_need(mode)

if waits then modes.say_who_is_sitting_out()end

if OF.net~=nil then OF.net.roundField=nil end

local arenaKey=options.arena
if arenaKey==nil or arenaKey==""then arenaKey=modes.arenaChoice end

lobbyArenaWas={
clear=gGlobalSyncTable.ofArenaClear==true,
place=gGlobalSyncTable.ofArenaPlace or"",
keys=OF.util.asks(OF.arena,"armed_set")and OF.arena.armed_set()or{},
}

if mode.noArena or mode.noSweep==true then
if arenaKey~=nil and arenaKey~=""then
if mode.noArena then
OF.notify.show("@ needs its own levels - playing without an arena.",
"info",6,OF.lang.t(mode.name))
else
OF.notify.show("@ plays the level as it stands - no arena sweep.",
"info",6,OF.lang.t(mode.name))
end
end
arenaKey=nil
if OF.arena~=nil then OF.arena.close()end
end

if arenaKey~=nil and arenaKey~=""and not modes.owns_its_place(mode)
and not modes.accepts_arena(key,arenaKey)then
OF.notify.show("@ does not go to @ - playing the first map on its list.",
"info",6,OF.lang.t(mode.name),
OF.util.asks(OF.arena,"name_of")
and(OF.arena.name_of(arenaKey)or arenaKey)or arenaKey)
arenaKey=nil
end

local place=options.place or modes.levelChoice
if place~=nil and mode.noArena then
OF.notify.show("@ needs its own levels - playing where it wants.",
"info",6,OF.lang.t(mode.name))
place=nil
end

if place~=nil and not modes.owns_its_place(mode)
and not modes.accepts_level(key,place)then
OF.notify.show("@ does not go to @ - playing the first map on its list.",
"info",6,OF.lang.t(mode.name),
OF.lang.t(place.name or"there"))
place=nil
end

if place~=nil and modes.open_pick_outgrown(key,place)then
OF.notify.show("@ is small for this many players - everybody still gets a place.",
"info",6,OF.lang.t(place.name or"there"))
end

if(arenaKey==nil or arenaKey=="")and place==nil then
local what,chosen=modes.default_place(key)
if what=="arena"then
arenaKey=chosen
elseif what=="level"then
place={level=chosen.level,area=chosen.area or 1,
act=chosen.act or 1,name=chosen.name}
end
if what~=nil then
local named=what=="arena"
and(OF.util.asks(OF.arena,"name_of")
and(OF.arena.name_of(chosen)or chosen)or chosen)
or OF.lang.t(chosen.name or"there")

if OF.util.is_host()and OF.util.asks(OF.groups,"toast")then
OF.groups.toast("VOTE","@ had nothing picked - playing @, the first on its list.",
"info",6,OF.lang.t(mode.name),named)
else
OF.notify.show("@ had nothing picked - playing @, the first on its list.",
"info",6,OF.lang.t(mode.name),named)
end
end
end

if arenaKey~=nil and arenaKey~=""and OF.arena~=nil then

local opened,why=OF.arena.open(arenaKey,true,true,true)
if not opened then
OF.notify.show("Arena: @","warn",6,
why or OF.lang.t("could not open it."))
end

local room=OF.util.asks(OF.arena,"find")and OF.arena.find(arenaKey)
local dress=type(room)=="table"and room.mods or nil
if type(dress)=="string"and dress~=""then
if modes.roundMods==nil or modes.roundMods==""then
modes.roundMods=dress
else
modes.roundMods=modes.roundMods..","..dress
end
end
elseif OF.arena~=nil then

OF.arena.close()
end

if mode.startPlace~=nil then
if place~=nil or(arenaKey~=nil and arenaKey~="")then
OF.notify.show("@ is played across the whole game - starting where it starts.",
"info",6,OF.lang.t(mode.name))
end
if arenaKey~=nil and arenaKey~=""and OF.arena~=nil then
OF.arena.close()
end
arenaKey=nil
place={level=mode.startPlace.level,
area=mode.startPlace.area or 1,
act=mode.startPlace.act or 1}
end

modes.roundMods=modes.fold_dress(modes.roundMods,
modes.level_dress(modes.round_level_for(mode,arenaKey,place,
modes.anchor_np())))

if place==nil and(arenaKey==nil or arenaKey=="")then
place=modes.lead_room(mode)
end

if place~=nil and arenaKey==nil and OF.util.asks(OF.net,"warp_the_round")then
local moved,why=OF.net.warp_the_round(place.level,place.area or 1,
place.act or 1,place.lead)
if not moved then
OF.notify.show("Could not send the lobby there: @","warn",6,
why or OF.lang.t("no"))
end
end

for i=0,MAX_PLAYERS-1 do
modes.set_role(i,"")
end

if options.target~=nil then options.targetNamed=true end
if options.target==nil then options.target=modes.target_for(key)end

OF.util.publish("ofGmKey",key)

OF.util.publish(modes.OPTS_KEY,modes.pack_options(key))

local askedLimit=tonumber(options.limit)
OF.util.publish("ofGmLimit",askedLimit or mode.defaultLimit or 0)

OF.util.publish("ofGmSeed",OF.util.random_int(1,999999))

OF.fair.clear_round()
modes.musterCentre,modes.contests=nil,{}
OF.util.publish("ofGmElapsed",0)

OF.util.publish("ofGmCount",(not waits)and math.ceil(modes.countdown_frames(mode)/30)or nil)
OF.util.publish("ofGmWinner","")
modes.publish_final(true)
OF.util.publish("ofGmState",waits and modes.LOBBY or modes.COUNTDOWN)
hostPhaseTimer=0

modes.overtimeFrames=0

modes.forget_nowin()

modes.forget_settle()

goHoldFrames=0
modes.screenHeld=0
modes.turnMisses={}

forget_ledger()

repinIn=nil

OF.util.publish("ofGmPlace",nil)

if OF.teams~=nil then
OF.teams.begin((modes.sides_wanted(mode)and not waits)and mode or nil,
(modes.deal_list(players)),{arena=arenaKey,place=place})
end

local heldForRound={}
if OF.util.asks(OF.rules,"lobby_value")then
for _,ruleKey in ipairs(modes.ROUND_RULE_KEYS)do
if modes.keeps_rule(mode.key,ruleKey)then
heldForRound[ruleKey]=OF.rules.lobby_value(ruleKey)
end
end
end

if OF.util.asks(OF.modeworld,"round_began")then OF.modeworld.round_began()end

local putBack={}
for _,ruleKey in ipairs(modes.ROUND_RULE_KEYS)do
local wanted=heldForRound[ruleKey]
if wanted~=nil and OF.util.asks(OF.rules,"lend_many")
and OF.rules.value(ruleKey)~=wanted then
table.insert(putBack,{key=ruleKey,value=wanted})
end
end
if#putBack>0 then
OF.util.report(OF.rules.lend_many(putBack,KEEP_HOLDER))
end

modes.take_the_room(mode)

if mode.noNametags and OF.util.asks(OF.rules,"lend")then
OF.util.report(OF.rules.lend("nametags",KEEP_HOLDER,0))
end

if modes.all_acts(mode)and OF.util.asks(OF.rules,"lend")then
OF.util.report(OF.rules.lend("allstars",KEEP_HOLDER,1))
end

modes.lobbyState.held={options=options,arenaKey=arenaKey,
askedLimit=askedLimit,place=place,opened=waits}
if not waits then

if not OF.util.report(pcall(modes.deal_round,mode,players,options,
arenaKey,askedLimit))then
if OF.record_fault~=nil then OF.record_fault("mode "..tostring(key)..".setup","dealing the round failed")end

modes.stop(true)
return false
end
else
modes.lend_lobby_rules(mode)

if type(mode.waiting_room)=="function"then
OF.util.report(pcall(modes.outside_call,mode,mode.waiting_room,options,arenaKey))
end
end

if mode.music~=nil then OF.music.take_over(mode.music)end

if askerLocal~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(askerLocal,
OF.lang.fill("started @",OF.lang.t(mode.name)))
end
OF.actionlog.by_hand(OF.util.presser(askerLocal),
OF.lang.fill("started the round: @",OF.lang.t(mode.name)))
return true
end

modes.startingLead=nil

modes.voteLead=nil

modes.seriesLead=nil

function modes.series_lead()
if modes.seriesLead==nil then return nil end
local running=OF.util.asks(OF.rounds,"is_running")and OF.rounds.is_running()
if not running then return nil end
local li=OF.util.local_from_global(modes.seriesLead)
if li==nil or not OF.net.may_lead(li)then return nil end
return li
end

function modes.start(key,options,askerLocal)

local foreign=OF.util.asks(OF.romhack,"rounds_refused")and OF.romhack.rounds_refused()or nil
if foreign~=nil then
if OF.util.asks(OF.notify,"show")then OF.notify.show(foreign,"warn",6)end
return false,foreign
end

if not OF.util.is_host()or not OF.util.asks(OF.net,"pick_lead")then
return modes.start_round(key,options,askerLocal)
end
local voted=type(options)=="table"and options.voted==true
local lead=nil
if askerLocal==nil and voted and modes.voteLead~=nil then
local was=OF.util.local_from_global(modes.voteLead)
if was~=nil and OF.net.may_lead(was)then lead=was end
end
if lead==nil and askerLocal==nil then lead=modes.series_lead()end
if lead==nil then lead=OF.net.pick_lead(askerLocal)end
local outer=modes.startingLead
modes.startingLead=lead

local asked={}
if type(options)=="table"then for k,v in pairs(options)do asked[k]=v end end
local result=table.pack(pcall(modes.start_round,key,options,askerLocal))
modes.startingLead=outer
if not result[1]then error(result[2],0)end
if result[2]==true then
if modes.state()~=modes.OFF then
OF.net.set_round_lead(lead)
modes.voteLead=nil

modes.lastStart={key=key,options=asked}
elseif lead~=nil and gNetworkPlayers[lead]~=nil then

modes.voteLead=gNetworkPlayers[lead].globalIndex
end
end
return table.unpack(result,2,result.n)
end

function modes.lead_room(mode)
if not OF.util.is_host()then return nil end
local lead=modes.startingLead
if lead==nil or lead==0 then return nil end
if mode==nil or mode.wholeGame or modes.owns_its_place(mode)
or not modes.publishes_place(mode)then
return nil
end
local np=gNetworkPlayers[lead]
if np==nil or not np.connected or np.currLevelNum==nil or np.currLevelNum==0 then
return nil
end

local away=false
for _,entry in ipairs(OF.util.connected_players())do
local other=entry.np
if entry.localIndex~=lead and OF.net.may_lead(entry.localIndex)
and(other.currLevelNum~=np.currLevelNum
or other.currAreaIndex~=np.currAreaIndex)then
away=true
end
end
if not away then return nil end
return{level=np.currLevelNum,area=np.currAreaIndex or 1,
act=np.currActNum or 1,lead=lead}
end

local end_round
do

function modes.asks_mode(mode,name)
if mode==nil or type(mode[name])~="function"or not OF.util.is_host()then return false end
local ok,said=pcall(mode[name])
return ok and said==true
end

function modes.round_need(mode)
mode=mode or modes.current()
if modes.asks_mode(mode,"alone_ok")then return 1 end
local need=(mode~=nil and mode.minPlayers)or 2
return math.max(1,need)
end

function modes.keep_need(mode)
mode=mode or modes.current()
local need=modes.round_need(mode)
local keep=mode~=nil and tonumber(mode.keepPlayers)or nil
if keep~=nil then need=math.min(need,math.max(1,math.floor(keep)))end
return need
end

function modes.in_series()
return OF.util.asks(OF.rounds,"is_running")and OF.rounds.is_running()==true
end

function modes.waits_again()
if modes.in_series()then return true end
local held=modes.lobbyState.held
return held~=nil and held.opened==true
end

function modes.lobby_count()
return#modes.participants()
end

function modes.lobby_place(mode)
if modes.round_place()~=nil then return false end
if not modes.publishes_place(mode)then return false end
local held=modes.lobbyState.held or{}
local place=held.place
if place~=nil and(held.arenaKey==nil or held.arenaKey=="")then
return modes.publish_place(place.level,place.area or 1,place.act or 1)
end

if held.arenaKey~=nil and held.arenaKey~=""then
for _,room in ipairs((OF.arena and OF.arena.PLACES)or{})do
if room.key==held.arenaKey and room.level~=nil then
return modes.publish_place(room.level,room.area or 1,room.act or 1)
end
end
return false
end
local np=modes.anchor_np()
if np==nil or np.currLevelNum==nil or np.currLevelNum==0 then return false end

if not modes.owns_its_place(mode)and not modes.accepts_level(mode.key,
{level=np.currLevelNum,area=np.currAreaIndex or 1})then
return false
end
return modes.publish_place(np.currLevelNum,np.currAreaIndex,np.currActNum)
end

function modes.lobby_tick(mode)
if not OF.util.is_host()or not modes.is_waiting()then return false end
mode=mode or modes.current()
if mode==nil then return false end
modes.lobby_place(mode)
local count=modes.lobby_count()
if count>=modes.round_need(mode)then
return modes.lobby_go(mode)
end
return false
end

function modes.lobby_go(mode)
if not OF.util.is_host()then return false end
mode=mode or modes.current()
if mode==nil then return false end
modes.forget_participants()
local players=modes.participants()
local held=modes.lobbyState.held or{}
for i=0,MAX_PLAYERS-1 do
modes.set_role(i,"")
end
OF.util.publish("ofGmLimit",held.askedLimit or mode.defaultLimit or 0)
OF.util.publish("ofGmSeed",OF.util.random_int(1,999999))

OF.fair.clear_round()
modes.musterCentre,modes.contests=nil,{}
OF.util.publish("ofGmElapsed",0)
OF.util.publish("ofGmCount",math.ceil(modes.countdown_frames(mode)/30))
OF.util.publish("ofGmWinner","")
modes.publish_final(true)
OF.util.publish("ofGmPlace",nil)
OF.util.publish("ofGmState",modes.COUNTDOWN)
hostPhaseTimer=0
modes.overtimeFrames=0
modes.forget_nowin()
modes.forget_settle()
goHoldFrames=0
modes.screenHeld=0
modes.turnMisses={}
forget_ledger()
repinIn=nil
modes.go_pin_reset()
if OF.teams~=nil then
OF.teams.begin(modes.sides_wanted(mode)and mode or nil,(modes.deal_list(players)),
{arena=held.arenaKey,place=held.place})
end

local dealt=OF.util.report(pcall(modes.deal_round,mode,players,
held.options or{},held.arenaKey,held.askedLimit))
if not dealt then
modes.stop(true)
return false
end

local place=held.place
if place~=nil and(held.arenaKey==nil or held.arenaKey=="")
and OF.util.asks(OF.net,"warp_the_round")then
local moved,why=OF.net.warp_the_round(place.level,place.area or 1,
place.act or 1,place.lead)
if not moved then
OF.notify.show("Could not send the lobby there: @","warn",6,
why or OF.lang.t("no"))
end
end
return true
end

function modes.back_to_lobby(mode)
if not OF.util.is_host()then return false end
mode=mode or modes.current()
if mode==nil then return false end
for i=0,MAX_PLAYERS-1 do
modes.set_role(i,"")
end
OF.util.publish("ofGmCount",nil)
OF.util.publish("ofGmElapsed",0)
OF.util.publish("ofGmWinner","")
modes.publish_final(true)
OF.util.publish("ofGmState",modes.LOBBY)

modes.tell_lobby("Too few players for @ - waiting for more",
"warn",6,mode.name)
hostPhaseTimer=0
modes.overtimeFrames=0
modes.forget_nowin()
modes.forget_settle()
goHoldFrames=0
modes.screenHeld=0
modes.turnMisses={}
forget_ledger()
repinIn=nil
modes.go_pin_reset()
if OF.teams~=nil then OF.teams.begin(nil,{})end

modes.lend_lobby_rules(mode)
return true
end

function modes.lobby_rules_of(mode)
local given=mode~=nil and mode.lobbyRules or nil
if type(given)=="function"then given=given(mode)end
local list={}
if type(given)~="table"then return list end
for key,value in pairs(given)do
if type(key)=="string"then
list[#list+1]={key=key,value=value}
elseif type(value)=="table"and value.key~=nil then
list[#list+1]={key=value.key,value=value.value}
end
end
table.sort(list,function(a,b)return tostring(a.key)<tostring(b.key)end)
return list
end

function modes.lend_lobby_rules(mode)
if not OF.util.is_host()then return false end
local list=modes.lobby_rules_of(mode)
if#list==0 or not OF.util.asks(OF.rules,"lend_many")then return false end
return OF.util.report(OF.rules.lend_many(list,mode.key))
end

function modes.lobby_line(mode)
mode=mode or modes.current()
return OF.lang.fill("Waiting for players - @",
tostring(modes.lobby_count()).."/"..tostring((mode~=nil and mode.minPlayers)or 2))
end

function modes.lobby_join_row(panel)
if not modes.is_waiting()then return nil end
if not(OF.util.asks(OF.outseat,"sitting_out")and OF.outseat.sitting_out())then
return nil
end
local mode=modes.current()
if mode==nil then return nil end
local row=panel.row(OF.lang.fill("Join @",OF.lang.t(mode.name)).."  "
..tostring(modes.lobby_count()).."/"..tostring(mode.minPlayers or 2),
140,255,160,function()
if OF.util.report(OF.outseat.set_sitting_out(false))then panel.close()end
end)
if OF.util.asks(panel,"with_pulse")then row=panel.with_pulse(row,true)end
return panel.with_help(row,"a round is waiting for players - this stops you sitting rounds out")
end

local WINNER_FIELD="\31"
local PACK_MAX=256

local function pack_result(parts)
local packed=table.concat(parts,WINNER_FIELD)
if#packed<=PACK_MAX then return packed end

for i=5,#parts do parts[i]=""end
packed=table.concat(parts,WINNER_FIELD)
if#packed<=PACK_MAX then return packed end

local room=PACK_MAX-(#packed-#parts[2])
if room>4 then
parts[2]=parts[2]:sub(1,room-3).."..."
else
parts[2]=""
end
return table.concat(parts,WINNER_FIELD)
end

modes.FINAL_KEYS={"ofGmFinal","ofGmFinal2"}
modes.FINAL_WIDTH=200

function modes.pack_final()
local parts={}
for _,entry in ipairs(modes.played())do
local row=gPlayerSyncTable[entry.localIndex]
local np=entry.np
if row~=nil and np~=nil then
local out=modes.OUT_ROLES[modes.role(entry.localIndex)]==true
local time=tonumber(row.ofGmTime)or 0
local score=OF.util.row_score(row)
if not OF.finite(time)then time=0 end

if out and time<=0 then
local _,at=modes.booked_out(entry.localIndex)
time=tonumber(at)or modes.since_start()or 0
end
if not OF.finite(score)then score=0 end
parts[#parts+1]=string.format("%.0f.%.0f.%.0f.%.0f;",np.globalIndex,out and 1 or 0,
math.floor(time*10+0.5),math.floor(score))
end
end
return OF.util.chunk_parts(parts,modes.FINAL_WIDTH)or{}
end

function modes.publish_final(clear)
local chunks=clear and{}or modes.pack_final()
for index,key in ipairs(modes.FINAL_KEYS)do
OF.util.publish(key,chunks[index])
end
end

do
local finalText,finalRead=nil,{}

function modes.final_of(localIndex)
if not modes.is_over()then return nil end
local text=OF.util.joined(modes.FINAL_KEYS)
if text==""then return nil end
if text~=finalText then
finalText,finalRead=text,{}
for gi,out,time,score in string.gmatch(text,"(%d+)%.(%d)%.(%-?%d+)%.(%-?%d+);")do
finalRead[tonumber(gi)]={out=out=="1",time=tonumber(time)/10,
score=tonumber(score)}
end
end
local np=gNetworkPlayers[localIndex]
if np==nil then return nil end
return finalRead[np.globalIndex]
end
end

function end_round(text,winner,a,b,why)
if not OF.util.is_host()then return false end

if modes.is_waiting()then return false end

if modes.state()~=modes.ACTIVE then return false end

local who=""
if winner==modes.ROOM_LOST then

who=modes.LOST_MARK
elseif type(winner)=="table"and winner.team~=nil then
who="t:"..tostring(winner.team)
elseif type(winner)=="table"and winner.names~=nil then

local found={}
for _,name in ipairs(winner.names)do
local at,several=nil,false
for i=0,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
if np~=nil and np.connected and np.name==name then
if at~=nil then several=true end
at=i
end
end
if at~=nil and not several then
table.insert(found,tostring(gNetworkPlayers[at].globalIndex))
end
end
who=table.concat(found,",")
elseif type(winner)=="string"and winner~=""then

local found,several=nil,false
for i=0,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
if np~=nil and np.connected and np.name==winner then
if found~=nil then several=true end
found=i
end
end
if found~=nil and not several then
who=tostring(gNetworkPlayers[found].globalIndex)
end
end

local wonIn=modes.current()
modes.note_winner(tonumber(who),wonIn~=nil and wonIn.key or nil)

modes.publish_final(false)

if modes.state()==modes.ACTIVE and(modes.lastSecondSaid or 0)>0 then
OF.util.publish("ofGmElapsed",modes.lastSecondSaid)
end
OF.util.publish("ofGmWinner",pack_result({
text or"",tostring(a or""),tostring(b or""),who,
(why~=nil and why.rung)or"",
(why~=nil and why.name)or"",
(why~=nil and why.figures)or""}))

OF.util.publish("ofGmState",modes.MOMENT)
hostPhaseTimer=0

if OF.util.asks(OF.actionlog,"auto")then
local said=OF.util.plain(OF.lang.fill(OF.lang.t(tostring(text or"")),tostring(a or""),tostring(b or"")))
local name=wonIn~=nil and OF.lang.t(wonIn.name or wonIn.key or"")or""
OF.actionlog.auto(said~=""and OF.lang.fill("the round ended: @ - @",name,said)
or OF.lang.fill("the round ended: @",name))
end
return true
end

modes.finishHold=nil
function modes.finish_grace()
local slowest=0
for _,entry in ipairs(modes.participants())do
local np=gNetworkPlayers[entry.localIndex]
local ping=np~=nil and tonumber(np.ping)or 0
if entry.localIndex~=0 and ping>slowest then slowest=ping end
end
return math.min(15,math.floor(slowest/1000*30/2))
end

function modes.finish_held()
local mode=modes.current()
if mode==nil or mode.resultsBy~="survival"then return false end
if not OF.util.is_host()or modes.state()~=modes.ACTIVE then return false end
local grace=modes.finish_grace()
if grace<=0 then return false end
local now=get_global_timer~=nil and get_global_timer()or 0
local hold=modes.finishHold
if hold==nil or now-hold.last>1 then
modes.finishHold={at=now,last=now}
return true
end
hold.last=now
return now-hold.at<grace
end

function modes.finish(text,winner,a,b)

if not OF.util.is_host()and modes.hand_mode~=nil and modes.hand_mode()and modes.room_hand()then
return modes.room_finish(text,winner,a,b)
end

if modes.solo_refuses~=nil and modes.solo_refuses(text)then return end
if modes.finish_held()then return end
modes.finishHold=nil

if OF.wireWatch then OF.wire_mark("a round ended")end

local why=nil
if(winner==nil or winner=="")and modes.is_draw(text)then
local won,rung,name,figures=modes.settle_draw()
if won~=nil then
winner=won
why={rung=rung,name=name,figures=figures}
end
end

if not end_round(text,winner,a,b,why)then return end

OF.stats.record_round(winner)

if OF.util.asks(OF.standings,"record")then OF.standings.record()end
end

function modes.abandon(text,a,b)

if not OF.util.is_host()and modes.hand_mode~=nil and modes.hand_mode()and modes.room_hand()then
return modes.lead_send(0,modes.current().key,{},{l=text,a=a,b=b},"@abn")==true
end

return end_round(text,nil,a,b)
end

modes.ROOM_LOST={}
modes.LOST_MARK="-"
function modes.finish_coop(text,won,a,b)
local fin=OF.util.is_host()and modes.finish or modes.room_finish
if not won then return fin(text,modes.ROOM_LOST,a,b)end
local names={}
for _,entry in ipairs(modes.played())do
if entry.np~=nil then names[#names+1]=entry.np.name end
end
if#names==0 then return fin(text,nil,a,b)end
return fin(text,{names=names},a,b)
end

function modes.room_lost()
local packed=gGlobalSyncTable.ofGmWinner or""
if packed==""then return false end
local parts={}
for piece in string.gmatch(packed..WINNER_FIELD,"([^"..WINNER_FIELD.."]*)"..WINNER_FIELD)do
parts[#parts+1]=piece
end
return parts[4]==modes.LOST_MARK
end

modes.VERDICT_WORD={forfeit="FORFEIT",["no contest"]="NO CONTEST"}
function modes.verdict()
local mode=modes.current()
local role=modes.my_role()
local played=role~=""and role~=modes.WAITING
local line=modes.winner_line()
local kind,word="draw",nil
local ending=modes.ending_now()
local said=ending~=nil and modes.VERDICT_WORD[ending]or nil
if said~=nil then
kind,word="roundend",OF.lang.t(said)
local rest=string.match(line,"^.-%s+%-%s+(.+)$")
if rest~=nil then line=string.upper(string.sub(rest,1,1))..string.sub(rest,2)end
return kind,word,line
end
if modes.room_lost()then
if played then return"loss",nil,line end
return"roundend",OF.lang.t("ROUND OVER"),line
end

local sides=OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()
if mode~=nil and mode.resultsBy=="survival"and played and not sides then

local crowned=modes.crowned()
if modes.survived(0)and crowned~=nil and not crowned[0]then
kind="loss"
elseif modes.survived(0)then
if modes.shared_is_draw(mode)and modes.winner_count(crowned)>1 then
kind="draw"
else
kind,word="win",OF.lang.t("YOU WON")
end
else
kind,word="loss",OF.lang.t("YOU ARE OUT")
end
elseif played then
if modes.won(0)then
kind=(not sides and modes.shared_is_draw(mode)and#modes.winners()>1)and"draw"or"win"
elseif#modes.winners()>0 or modes.winning_side()~=nil then kind="loss"end
end
if line==""and word==nil then
kind=nil
elseif not played then
kind,word="roundend",OF.lang.t("ROUND OVER")
end
return kind,word,line
end

function modes.shared_is_draw(mode)
if mode==nil or mode.coop==true then return false end
local r=modes.FLOW~=nil and modes.FLOW[mode.key]or nil
if r~=nil and type(r.roles)=="table"and r.roles.odd~=nil then return false end
return true
end

function modes.shared_draw()
if not modes.is_over()then return false end
local mode=modes.current()
if not modes.shared_is_draw(mode)then return false end
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then return false end
if mode.resultsBy=="survival"then return modes.winner_count(modes.crowned())>1 end
return#modes.winners()>1
end

function modes.winner_count(crowned)
local n=0
if crowned~=nil then
for _ in pairs(crowned)do n=n+1 end
return n
end
for _,entry in ipairs(modes.played())do
if modes.survived(entry.localIndex)then n=n+1 end
end
return n
end

local WINNER_NAME_LETTERS=20

function modes.winner_line()
local packed=gGlobalSyncTable.ofGmWinner or""
if packed==""then return""end

local parts={}
for piece in string.gmatch(packed..WINNER_FIELD,"([^"..WINNER_FIELD.."]*)"
..WINNER_FIELD)do
table.insert(parts,piece)
end
if parts[1]==nil or parts[1]==""then return""end

local line=OF.lang.fill(parts[1],
(parts[2]~=""and OF.util.shorten(parts[2],WINNER_NAME_LETTERS)or nil),
(parts[3]~=""and OF.util.shorten(parts[3],WINNER_NAME_LETTERS)or nil))
return modes.name_the_winners(line)
end

modes.WINNERS_NAMED=3
function modes.name_the_winners(line)
local list=modes.winners()
if#list<2 then return line end
local names={}
for _,li in ipairs(list)do
local np=gNetworkPlayers[li]
if np~=nil and np.name~=nil and np.name~=""then

if string.find(line,np.name,1,true)~=nil then return line end
if OF.util.plain(np.name)~=""
and string.find(line,OF.util.plain(np.name),1,true)~=nil then return line end

names[#names+1]=OF.util.name_closed(np.name,WINNER_NAME_LETTERS)
end
end
if#names<2 then return line end
local said
if#names>modes.WINNERS_NAMED then
local shown={}
for i=1,modes.WINNERS_NAMED do shown[i]=names[i]end
said=OF.lang.fill("@ and @",table.concat(shown,", "),
OF.lang.fill("@ more",tostring(#names-modes.WINNERS_NAMED)))
else
local head={}
for i=1,#names-1 do head[i]=names[i]end
said=OF.lang.fill("@ and @",table.concat(head,", "),names[#names])
end
local bare=string.gsub(line,"[%.!]+%s*$","")
return bare.." - "..said.."."
end

function modes.ending_now()
local packed=gGlobalSyncTable.ofGmWinner or""
if packed==""then return nil end
return modes.ending_of(packed:match("^([^"..WINNER_FIELD.."]*)"))
end

function modes.decided_line()
local packed=gGlobalSyncTable.ofGmWinner or""
if packed==""then return""end

local parts={}
for piece in string.gmatch(packed..WINNER_FIELD,"([^"..WINNER_FIELD.."]*)"
..WINNER_FIELD)do
table.insert(parts,piece)
end
local rung,name,figures=parts[5],parts[6],parts[7]
if rung==nil or rung==""or name==nil or name==""then return""end

local on=OF.lang.t(modes.rung_name(rung))
if on==""then return""end
if figures~=nil and figures~=""then on=on.." ("..figures..")"end
return OF.lang.fill("@ takes it on @",name,on)
end

function modes.i_won()
return modes.won(0)
end

function modes.won(localIndex)
localIndex=localIndex or 0
local packed=gGlobalSyncTable.ofGmWinner or""
if packed==""then return false end

local parts={}
for piece in string.gmatch(packed..WINNER_FIELD,"([^"..WINNER_FIELD.."]*)"
..WINNER_FIELD)do
table.insert(parts,piece)
end
local who=parts[4]
if who==nil or who==""then return false end

local side=who:match("^t:(.+)$")
if side~=nil then
if not OF.util.asks(OF.teams,"of")then return false end
return OF.teams.of(localIndex)==side
end

local np=gNetworkPlayers[localIndex]
if np==nil then return false end

local mine=tostring(np.globalIndex)
for piece in(who..","):gmatch("([^,]*),")do
if piece==mine then return true end
end
return false
end

function modes.winners()
local packed=gGlobalSyncTable.ofGmWinner or""
if packed==""then return{}end

local parts={}
for piece in string.gmatch(packed..WINNER_FIELD,"([^"..WINNER_FIELD.."]*)"
..WINNER_FIELD)do
table.insert(parts,piece)
end
local who=parts[4]
if who==nil or who==""or who:match("^t:")then return{}end

local list={}
for piece in(who..","):gmatch("([^,]*),")do
local globalIndex=tonumber(piece)
if globalIndex~=nil then
local localIndex=OF.util.local_from_global(globalIndex)

if localIndex~=nil then table.insert(list,localIndex)end
end
end
return list
end

function modes.winning_side()
local packed=gGlobalSyncTable.ofGmWinner or""
if packed==""then return nil end

local parts={}
for piece in string.gmatch(packed..WINNER_FIELD,"([^"..WINNER_FIELD.."]*)"
..WINNER_FIELD)do
table.insert(parts,piece)
end
local who=parts[4]
if who==nil or who==""then return nil end
return who:match("^t:(.+)$")
end

function modes.team_winner(team)
if team==nil or team==false then return nil end
return{team=team.key}
end

function modes.round_mods()
if modes.state()==modes.OFF then return""end
return modes.roundMods or""
end

function modes.stop(quiet,askerLocal)
if OF.util.asks(OF.transition,"begin")and modes.is_running()then OF.transition.begin("mode end","Back to","the lobby")end
if OF.wireWatch then OF.wire_mark("a round was stopped")end

local byPerson=quiet~=true and(askerLocal==nil or askerLocal==0)
if byPerson and not OF.perms.can("end_round")then return false end
if modes.state()==modes.OFF then return false end

modes.stopByHand=quiet~=true

if not OF.util.is_host()then
return ask_host("stop",nil)
end

OF.fair.reveal_round()
OF.util.publish("ofGmState",modes.OFF)
OF.util.publish("ofGmCount",nil)
OF.util.publish("ofGmKey","")

OF.util.publish("ofGmPlace",nil)

OF.util.publish(modes.OPTS_KEY,nil)

OF.util.publish("ofGmSecs",nil)

modes.hand_the_room_back()

if OF.arena~=nil then OF.arena.close()end

if lobbyArenaWas~=nil then
local was=lobbyArenaWas
lobbyArenaWas=nil
if OF.arena~=nil and OF.util.asks(OF.arena,"arm")then
local wanted={}
for _,option in ipairs(OF.arena.OPTIONS or{})do
if was.keys[option.key]then table.insert(wanted,option.key)end
end
OF.arena.arm(was.clear,wanted,was.place)
end
end

if OF.teams~=nil then OF.teams.clear_all()end

if OF.util.asks(OF.modeworld,"round_ended")then OF.modeworld.round_ended()end

for i=0,MAX_PLAYERS-1 do
modes.set_role(i,"")
end

if quiet then return true end

modes.tell_round("The round was stopped","warn")

if askerLocal~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(askerLocal,OF.lang.t("stopped the round"))
end
OF.actionlog.by_hand(OF.util.presser(askerLocal),
OF.lang.t("stopped the round"))
return true
end

modes.ROTATION={}

local rotateAt={}

function modes.rotation_for(key)
local mode=modes.BY_KEY[key]
if mode==nil then return{}end
if mode.startPlace~=nil or mode.wholeGame==true or mode.noArena==true then
return{}
end

local allowed={}
for _,room in ipairs(modes.rooms_for(key))do allowed[room.key]=true end

local list={}
local seen={}
local function take(placeKey)
if type(placeKey)~="string"or seen[placeKey]then return end
if not allowed[placeKey]then return end
if not OF.util.asks(OF.arena,"find")then return end
if OF.arena.find(placeKey)==nil then return end
seen[placeKey]=true
table.insert(list,placeKey)
end

local hand=modes.ROTATION[key]
if type(hand)=="table"then
for _,placeKey in ipairs(hand)do take(placeKey)end
if#list>0 then return list end
end

if OF.util.asks(OF.arena,"for_mode")then
for _,placeKey in ipairs(OF.arena.for_mode(key))do take(placeKey)end
end

if#list==0 and OF.arena~=nil then
for _,place in ipairs(OF.arena.PLACES or{})do take(place.key)end
end
return list
end

function modes.next_place(key)
local list=modes.rotation_for(key)
if#list==0 then return nil end
local at=(rotateAt[key]or 0)+1
if at>#list then at=1 end
rotateAt[key]=at
return list[at]
end

local rotateLevelAt={}

function modes.next_level(key)
local mode=modes.BY_KEY[key]
if mode==nil or modes.maps_of(mode)~="surveyed"then return nil end

local list=modes.plays_open(key)and modes.open_levels(nil,key)
or modes.surveyed_levels(key)
if#list==0 then return nil end
local at=(rotateLevelAt[key]or 0)+1
if at>#list then at=1 end
rotateLevelAt[key]=at
return list[at]
end

end

modes.FAULT_BUDGET=90
modes.FAULTED="Stopped - this round's mode kept failing."
modes.faults={streak=0,total=0,last=nil}

function modes.group_of(mode)
local G=OF.groups
if G==nil then return nil end
if modes.contract_value(mode,"group")=="RUN"then return G.RUN end
return G.MODE
end

function modes.outside_call(mode,fn,...)
local G=OF.groups
if G==nil or type(G.mine)~="function"or type(OF.run_muted)~="function"then return fn(...)end
local g=modes.group_of(mode)
if g==nil or G.mine()==g then return fn(...)end
return OF.run_muted(g==G.RUN and"RUN"or"MODE",fn,...)
end
function modes.outside_cleanup(mode,fn,...)
local G=OF.groups
if G==nil or type(G.mine)~="function"or type(OF.run_muted_hand_back)~="function"then return fn(...)end
local g=modes.group_of(mode)
if g==nil or G.mine()==g then return fn(...)end
return OF.run_muted_hand_back(g==G.RUN and"RUN"or"MODE",fn,...)
end

function modes.call(mode,name,...)
local fn=mode~=nil and mode[name]or nil
if type(fn)~="function"then return true end
local G=OF.groups
local was=G~=nil and G.spawnFor or nil
if G~=nil then G.spawnFor=modes.group_of(mode)end
local ok,a,b,c=pcall(modes.outside_call,mode,fn,...)
if G~=nil then G.spawnFor=was end
if ok then return true,a,b,c end
local label="mode "..tostring(mode.key).."."..tostring(name)
modes.faults.total=modes.faults.total+1
modes.faults.last=label
if OF.record_fault~=nil then OF.record_fault(label,a)end
return false,a
end

modes.ROUND_CEILING_FREE=30*60*30
modes.CEILING_SAID="This round has run far past its time - ending it."
function modes.round_ceiling()
local limit=tonumber(gGlobalSyncTable.ofGmLimit)or 0
if limit<=0 then return modes.ROUND_CEILING_FREE end
return math.max(limit*3,limit+5*60)*30
end

function modes.past_ceiling(frames)
return(frames or 0)>=modes.round_ceiling()
end

function modes.clear_round_keys(mode)
if mode==nil or type(mode.roundKeys)~="table"then return 0 end
if not OF.util.is_host()then return 0 end
local cleared=0
for _,key in ipairs(mode.roundKeys)do
if gGlobalSyncTable[key]~=nil then
OF.util.publish(key,nil)
cleared=cleared+1
end
end
return cleared
end

modes.fairStill={}
function modes.fair_afk_update(mode)
local afk=mode~=nil and mode.fairAfk or nil
if type(afk)~="table"or(afk.role==nil and type(afk.holders)~="function")then return false end
if modes.state()~=modes.ACTIVE then modes.fairStill={}return false end
if type(afk.ready)=="function"and not afk.ready()then modes.fairStill={}return false end
local limit=math.floor(OF.fair.AFK_SWAP_SECONDS*30)

local holders,others={},{}
if type(afk.holders)=="function"then
local held={}
for _,entry in ipairs(afk.holders()or{})do
holders[#holders+1]=entry
held[entry.localIndex]=true
end
for _,entry in ipairs(modes.participants())do
if not held[entry.localIndex]and(type(afk.may_take)~="function"or afk.may_take(entry.localIndex))then
others[#others+1]=entry
end
end
else
for _,entry in ipairs(modes.participants())do
local li=entry.localIndex
if modes.role(li)==afk.role then holders[#holders+1]=entry
elseif(afk.back==nil or modes.role(li)==afk.back)
and(type(afk.may_take)~="function"or afk.may_take(li))then
others[#others+1]=entry
end
end
end

local seen={}
local function note_still(entry)
local np=entry.np or gNetworkPlayers[entry.localIndex]
local m=gMarioStates[entry.localIndex]
if np==nil or m==nil or m.pos==nil then return nil end
local gi=np.globalIndex
seen[gi]=true
local was=modes.fairStill[gi]
local yaw=m.faceAngle~=nil and m.faceAngle.y or 0
if was==nil then
was={x=m.pos.x,y=m.pos.y,z=m.pos.z,yaw=yaw,action=m.action,frames=0}
modes.fairStill[gi]=was
return was,np,m,true
end
if math.abs(was.x-m.pos.x)+math.abs(was.y-m.pos.y)+math.abs(was.z-m.pos.z)>2
or was.yaw~=yaw or was.action~=m.action then
was.x,was.y,was.z,was.yaw,was.action,was.frames=m.pos.x,m.pos.y,m.pos.z,yaw,m.action,0
return was,np,m,true
end
was.frames=was.frames+1
return was,np,m,false
end
for _,other in ipairs(others)do note_still(other)end
for _,entry in ipairs(holders)do
local li=entry.localIndex
local was,np,_,moved=note_still(entry)
if was~=nil then
local gi=np.globalIndex
if not moved then
if was.frames>=limit and#others>0 then
local pool={}
for _,other in ipairs(others)do
local still=other.np~=nil and modes.fairStill[other.np.globalIndex]or nil
if still==nil or still.frames<limit then pool[#pool+1]=other end
end
if#pool>0 then
local job=afk.job or modes.it_job(mode)
for newLi in pairs(modes.deal_fair(pool,1,job))do
if type(afk.swap)=="function"then
local ok,err=pcall(afk.swap,li,newLi)
if not ok then OF.util.report(false,err)end
else
local theirs=modes.role(newLi)
modes.set_role(newLi,afk.role)
modes.set_role(li,afk.back or theirs)
end
if type(afk.swapped)=="function"then pcall(afk.swapped,li,newLi)end
local newNp=gNetworkPlayers[newLi]
if OF.util.asks(OF.notify,"send_all")and newNp~=nil and np.name~=nil then
modes.tell_round("@ stood still too long - @ takes over.","info",4,
np.name,newNp.name)
end
end
modes.fairStill[gi]=nil
return true
end
end
end
end
end
for gi in pairs(modes.fairStill)do
if not seen[gi]then modes.fairStill[gi]=nil end
end
return false
end

modes.CONTEST_REWIND=0.15
modes.contests={}

function modes.contest(key,globalIndex,stamp,award)

local judge=OF.util.is_host()or(modes.asks_the_room~=nil and modes.asks_the_room())
if not judge or key==nil or type(award)~="function"then return false,"No contest."end
local now=modes.since_start()
local at=tonumber(stamp)
if at==nil or not OF.finite(at)or at>now then at=now end
if at<now-modes.CONTEST_REWIND then at=now-modes.CONTEST_REWIND end
local c=modes.contests[key]
if c~=nil and c.claims[globalIndex]then return true end
local draw=OF.secret.private_roll()
if c==nil then
c={claims={},best=globalIndex,at=at,draw=draw,award=award}
modes.contests[key]=c
elseif at<c.at or(at==c.at and draw<c.draw)then
c.best,c.at,c.draw,c.award=globalIndex,at,draw,award
end
c.claims[globalIndex]=at

if modes.CONTEST_REWIND<=0 then modes.settle_contests()end
return true
end

function modes.settle_contests()
local now=modes.since_start()

for key,c in pairs(modes.contests)do
if now>=c.at+modes.CONTEST_REWIND then
modes.contests[key]=nil
local ok,err=pcall(c.award,c.best)
if not ok then OF.util.report(false,err)end
end
end
end

modes.homeSeen={round=nil,at={}}
function modes.first_home(entries,reached,useStamp)
local book=modes.homeSeen
local round=modes.round_seed()
if book.round~=round then book.round,book.at=round,{}end
local now=modes.since_start()
local best,home=nil,nil
for _,entry in ipairs(entries or{})do
local np=entry.np
if np~=nil and reached(entry)then
local key=np.globalIndex
local seen=book.at[key]
if seen==nil then
seen=now
book.at[key]=seen
end
local at=seen
if useStamp~=false then
local row=gPlayerSyncTable[entry.localIndex]
local stamp=tonumber(row~=nil and row.ofGmTime or nil)
if stamp~=nil and OF.finite(stamp)and stamp<seen then
at=math.max(stamp,seen-modes.CONTEST_REWIND)
end
end
if best==nil or at<best then
best,home=at,{entry}
elseif at==best then
home[#home+1]=entry
end
else
local np2=entry.np
if np2~=nil then book.at[np2.globalIndex]=nil end
end
end
if best==nil or now<best+modes.CONTEST_REWIND then return nil end
return home
end

function modes.stamp_home()
OF.util.publish_row(0,"ofGmTime",modes.since_start())
end

function modes.finish_home(home,line,together,...)
if home==nil or#home==0 then return false end

if#home==1 then
local np=home[1].np
modes.room_finish(line,np.name,np.name,...)
return true
end
local names={}
for _,entry in ipairs(home)do names[#names+1]=entry.np.name end
modes.room_finish(together,{names=names},tostring(#names),...)
return true
end

modes.HOST_AWAY="@ is played with the host in its level - the host is elsewhere."
function modes.host_step(mode)

if mode~=nil and mode.hostInRoom==true and modes.state()==modes.ACTIVE
and modes.host_outside_room()then
modes.abandon(modes.HOST_AWAY,mode.name)
return true
end
modes.settle_contests()
modes.fair_afk_update(mode)

modes.note_own_trail()
modes.judging=true

local ran=true
if modes.room_hand(mode)then ran=modes.call(mode,"host_update")end
if mode~=nil and mode.host_keep~=nil then modes.call(mode,"host_keep")end
modes.judging=false
if ran then
modes.faults.streak=0
return false
end
modes.faults.streak=modes.faults.streak+1
if modes.faults.streak<modes.FAULT_BUDGET then return false end
modes.faults.streak=0
modes.abandon(modes.FAULTED)
return true
end

modes.SCREEN_HOLD_MAX=4*30
modes.screenHeld=0
function modes.screens_up()
if not OF.util.asks(OF.transition,"any_up")then return false end
local others={}
for _,e in ipairs(modes.participants())do
if e.localIndex~=0 then others[#others+1]=e end
end
return OF.transition.any_up(others)
end

local function host_update()
if not OF.util.is_host()then return end
local state=modes.state()
if state==modes.OFF then return end

local mode=modes.current()
if mode==nil then return end

hostPhaseTimer=hostPhaseTimer+1

modes.expire_seats()

modes.note_the_out()

modes.note_the_stepped()

if modes.is_waiting()then
modes.lobby_tick(mode)
return
end

modes.drop_the_away()

modes.redeal_update()

if state==modes.COUNTDOWN then

if modes.waits_again()and modes.lobby_count()<modes.round_need(mode)then
modes.back_to_lobby(mode)
return
end

local held=false
local waiting=0

local scheduled=modes.goClock~=nil

if not scheduled and modes.screens_up()and(modes.screenHeld or 0)<modes.SCREEN_HOLD_MAX
and not modes.hold_wall_over("screen",modes.screenHeld or 0,modes.SCREEN_HOLD_MAX)then
modes.screenHeld=(modes.screenHeld or 0)+1
hostPhaseTimer=hostPhaseTimer-1
end
local frames=modes.round_count_frames(mode)
local goDue=hostPhaseTimer+modes.GO_LEAD_FRAMES>=frames
if not scheduled and goDue then
waiting=modes.still_loading_for(mode)
if waiting>0 then
local wallOver=modes.hold_wall_over("go",goHoldFrames,GO_HOLD_MAX)
if goHoldFrames<GO_HOLD_MAX and not wallOver then
goHoldFrames=goHoldFrames+1
held=true
elseif goHoldFrames<=GO_HOLD_MAX then

goHoldFrames=GO_HOLD_MAX+1
modes.free_the_unloaded()
modes.tell_round(
"Somebody is still loading - starting anyway.",
"warn",5)
end
end
end

if not scheduled and not held and goDue and not modes.go_pin(mode)then
held=true
if waiting<1 then waiting=1 end
end

local seconds=math.max(1,
math.ceil((frames-hostPhaseTimer)/30))
if held then seconds=-waiting end
if gGlobalSyncTable.ofGmCount~=seconds then
OF.util.publish("ofGmCount",seconds)
end

if not scheduled and not held and goDue then
modes.goClock=modes.now_s()+modes.GO_LEAD_FRAMES/30

OF.groups.send("MODE",OF.packet_stamp({ofp=modes.PACKET_GO,
f=modes.GO_LEAD_FRAMES}))
end

if modes.go_due()then

local mode=modes.current()
modes.go_pin_reset()

local np=modes.anchor_np()
if np~=nil and modes.publishes_place(mode)then
modes.publish_place(np.currLevelNum,np.currAreaIndex,
np.currActNum)
end

OF.util.publish("ofGmState",modes.ACTIVE)
OF.util.publish("ofGmElapsed",0)
OF.util.publish("ofGmCount",nil)
hostPhaseTimer=0
modes.lastSecondSaid=0

modes.hostLiveAt=modes.goClock

goHoldFrames=0
end

elseif state==modes.ACTIVE then

if modes.hostLiveAt~=nil then
hostPhaseTimer=math.max(0,
math.floor((modes.now_s()-modes.hostLiveAt)*30))
end

local second=math.floor(hostPhaseTimer/30)
if second>(modes.lastSecondSaid or 0)then
modes.lastSecondSaid=second

local limit=gGlobalSyncTable.ofGmLimit or 0
if second%modes.ELAPSED_EVERY==0 or second==limit then
OF.util.publish("ofGmElapsed",second)
end

sample_standing(second)

if second==1 and OF.util.asks(OF.teams,"say_held_note")then
OF.teams.say_held_note()
end
end

if repinIn~=nil and repinIn>0 then
repinIn=repinIn-1
if repinIn==0 then
repinIn=nil
modes.pin_round(mode)
local np=modes.anchor_np()
if np~=nil and modes.publishes_place(mode)then
modes.publish_place(np.currLevelNum,np.currAreaIndex,
np.currActNum)
end
end
end

if modes.drop_grace_tick()then return end
local playing=modes.still_here()
if#playing<modes.keep_need(mode)then

if modes.hold_for_drop(nil)then return end

if modes.in_series()then
modes.back_to_lobby(mode)
return
end
if#playing==1 then
modes.abandon(modes.FORFEIT,playing[1].np.name)
else
modes.abandon(modes.NO_CONTEST)
end
return
elseif modes.dropGrace~=nil and modes.dropGrace.side==nil then
modes.dropGrace=nil
end

modes.room_by_watch(mode)
if modes.host_step(mode)then return end

if mode.still_winnable~=nil then
local ok,answer=pcall(mode.still_winnable)

if not OF.util.report(ok,answer)then answer=true end
if answer==false then
nowinFrames=nowinFrames+1
else
nowinFrames=0
end
else
nowinFrames=0
end

if nowinFrames>=NOWIN_FRAMES then

local wasHeld=modes.finishHold~=nil
nowinFrames=0

if not wasHeld then
modes.tell_round("Nothing left to win - settling it now.",
"warn",5)
end

if mode.on_timeout==nil or not modes.call(mode,"on_timeout")then
modes.finish(modes.TIME_UP)
end
if modes.finishHold~=nil then nowinFrames=NOWIN_FRAMES end
return
end

local stillIn=0
for _,entry in ipairs(playing)do
if not modes.is_out(entry.localIndex)then stillIn=stillIn+1 end
end

if mode.ownRounds==true then stillIn=math.max(stillIn,1)end

if stillIn==0 then
settleFrames=settleFrames+1
else
settleFrames=0
end

if settleFrames>=SETTLE_FRAMES then
settleFrames=0
local board=modes.survival_board()
local first=board[1]
if first~=nil and type(first.name)=="string"
and first.name~=""then
modes.finish(modes.LAST_OUT,first.name,first.name)

if modes.finishHold~=nil then settleFrames=SETTLE_FRAMES end
else

modes.abandon(modes.NO_CONTEST)
end
return
end

if modes.past_ceiling(hostPhaseTimer)and not modes.asks_mode(mode,"endless")then
modes.tell_round(modes.CEILING_SAID,"warn",5)
modes.finish(modes.TIME_UP)
return
end

local limit=gGlobalSyncTable.ofGmLimit or 0
if limit>0 and hostPhaseTimer>=limit*30 then

if mode.symmetric and mode.overtime~=nil and mode.overtime()then
modes.overtimeFrames=(modes.overtimeFrames or 0)+1
if modes.overtimeFrames<OVERTIME_MAX then

return
end
end
modes.overtimeFrames=0

if mode.on_timeout==nil or not modes.call(mode,"on_timeout")then

modes.finish(modes.TIME_UP)
end
end

elseif state==modes.MOMENT then

local held=0
if OF.util.asks(OF.replay,"extra_frames")then
held=OF.replay.extra_frames()
end
if hostPhaseTimer>=MOMENT_FRAMES+held then
OF.util.publish("ofGmState",modes.RESULTS)
hostPhaseTimer=0
end

elseif state==modes.RESULTS then
if hostPhaseTimer>=RESULTS_FRAMES then

modes.stop(true)
end
end
end

local STILL_RADIUS=300

local STILL_SHOWN=50*30

modes.CAMPING_ACTIONS={}
do
local list={ACT_IN_CANNON,ACT_VERTICAL_WIND,ACT_BUBBLED,
ACT_START_SLEEPING,ACT_SLEEPING}
for i=1,5 do
if list[i]~=nil then modes.CAMPING_ACTIONS[list[i]]=true end
end
end

local CAMPING_FREEZE=2

local stillFrames=0
local stillAt=nil
local stillSaid=0

local function stop_showing()
stillFrames=0
stillAt=nil
stillSaid=0
local row=gPlayerSyncTable[0]
if row~=nil and row.ofStill~=nil then
OF.util.publish_row(0,"ofStill",nil)
end
end

modes.forget_stillness=stop_showing

function modes.still_frames()
return stillFrames
end

function modes.is_showing(localIndex)
local row=gPlayerSyncTable[localIndex or 0]
return row~=nil and row.ofStill==true
end

function modes.is_camping(m)
m=m or gMarioStates[0]
if m==nil then return false end
if(m.freeze or 0)>=CAMPING_FREEZE then return true end
return modes.CAMPING_ACTIONS[m.action or 0]==true
end

local function stall_update()
local mode=modes.current()

if mode==nil or mode.stallRole==nil
or modes.my_role()~=mode.stallRole then
stop_showing()
return
end

local here=modes.here_place(0)
if here==nil then return end

local sameRoom=modes.in_place_room(stillAt)
local gone=modes.distance_to_place(stillAt)
if not sameRoom
or((gone==nil or gone>STILL_RADIUS)and not modes.is_camping())then

stop_showing()
stillAt=here
return
end

stillFrames=stillFrames+1

if stillFrames>=STILL_SHOWN and stillSaid<3 then
stillSaid=3
OF.util.publish_row(0,"ofStill",true)
end
end

local VOID_FRAMES=3*30

modes.VOID_FRAMES=VOID_FRAMES

local OUTSIDE_ACTION="gmoutside"
local voidFrames=0
local voidTold=false

modes.outsideSeen=modes.outsideSeen or 0

local function forget_void()
voidFrames=0
voidTold=false
end

modes.forget_void=forget_void

function modes.void_frames()
return voidFrames
end

function modes.outside_seen()
return modes.outsideSeen
end

function modes.forget_outside_seen()
modes.outsideSeen=0
end

local function nothing_underneath()
local m=gMarioStates[0]
if m==nil or m.pos==nil then return false end
local under=OF.util.optional("find_floor_height",nil,
m.pos.x,m.pos.y,m.pos.z)
if type(under)~="number"then return false end

local void=-11000

if OF.is_object(gLevelValues)
and type(gLevelValues.floorLowerLimit)=="number"then
void=gLevelValues.floorLowerLimit
end
return under<=void
end

local function void_update()
local mode=modes.current()

if mode==nil or mode.stallRole==nil
or modes.my_role()~=mode.stallRole then
forget_void()
return
end

if not nothing_underneath()then
forget_void()
return
end

voidFrames=voidFrames+1
if voidFrames<VOID_FRAMES then return end

if voidTold then return end
voidTold=true
OF.util.report(OF.net.host_does(OUTSIDE_ACTION))
end

local netRegistered=false

local function register_with_of_net()
if netRegistered then return end
if OF.net==nil then return end
netRegistered=true

if OF.util.asks(OF.net,"on_arrival")then
OF.net.on_arrival("round clock origin",modes.settle_round_origin)
end

if not OF.util.asks(OF.net,"register_action")then return end

OF.net.register_action(OUTSIDE_ACTION,"round_move",function(fromLocal)

if not OF.util.is_host()then return false,"Only the host."end
local np=gNetworkPlayers[fromLocal]
if np==nil then return false,"Nobody is there."end
modes.outsideSeen=modes.outsideSeen+1

OF.notify.show("@ is outside the level - nobody can reach them",
"warn",8,np.name)
return true
end)
end

local lensHeld=false

function modes.lens_out()
return lensHeld
end

local function drop_lens()
if not lensHeld then return end
lensHeld=false
if OF.util.asks(OF.modifiers,"lens_fov")then OF.modifiers.lens_fov(false)end
end

modes.drop_lens=drop_lens

local function lens_update(m)
local mode=modes.current()
if mode==nil or mode.lensRole==nil
or modes.state()~=modes.ACTIVE
or modes.my_role()~=mode.lensRole
or not OF.util.can_play(0)then
drop_lens()
return
end

if OF.util.menu_has_screen()then
drop_lens()
return
end
if OF.util.asks(OF.forge,"open")and OF.forge.open then
drop_lens()
return
end

local down=OF.util.has_flag(m.controller~=nil and m.controller.buttonDown or 0,
L_TRIG)
if not down then
drop_lens()
return
end

if not lensHeld then
lensHeld=true

if OF.util.asks(OF.modifiers,"lens_fov")then OF.modifiers.lens_fov(true)end
end

OF.input.hold(m)
end

modes.lens_update=lens_update

local fieldFrom=nil
function modes.note_field_warp(toLevel)
local np=gNetworkPlayers[0]
if np==nil or np.currLevelNum==nil or np.currLevelNum==0 then return false end
fieldFrom={level=np.currLevelNum,area=np.currAreaIndex or 1,
act=np.currActNum or 1,to=toLevel,
at=get_global_timer~=nil and get_global_timer()or 0}
return true
end

function modes.run_on_start(mode)
if modes.behindAtGo then
modes.behindAtGo=false
OF.util.camera_behind_soon()
end
local scoreBefore=OF.util.row_score(gPlayerSyncTable[0])
if mode~=nil and mode.on_start~=nil then

if OF.groups.outside_round()
and OF.util.asks(OF.notify,"hush")then
OF.notify.hush(true)
local ok,err=pcall(modes.outside_call,mode,mode.on_start)
OF.notify.hush(false)
if not ok then error(err,0)end
elseif OF.util.asks(OF.notify,"hush_start")then

OF.notify.hush_start(true)
local ok,err=pcall(mode.on_start)
OF.notify.hush_start(false)
if not ok then error(err,0)end
else
mode.on_start()
end
modes.retake_after_start(scoreBefore)
end
end

function modes.arrived()

if OF.util.asks(OF.transition,"active")and OF.transition.active()then return false end
if not OF.util.asks(OF.groups,"arrived")then return true end
return OF.groups.arrived()==true
end

function modes.everyone_arrived()
if not modes.arrived()then return false end
if not OF.util.is_host()then return true end
local G=OF.groups
if not OF.util.asks(G,"of")then return true end
local me=gNetworkPlayers[0]
if me==nil then return true end
local mine=G.vanilla_of(me.currLevelNum)

local cur=modes.current()
local together=not(cur~=nil and cur.holdsPerRunner==true)
for _,entry in ipairs(modes.participants())do
if entry.localIndex~=0 and G.of(entry.localIndex)==G.MODE and entry.np~=nil then
if entry.np.currAreaSyncValid==false or entry.np.currLevelSyncValid==false
or(together and G.vanilla_of(entry.np.currLevelNum)~=mine)then
return false
end

if OF.util.asks(OF.transition,"any_up")and OF.transition.any_up({entry})then
return false
end
end
end
return true
end

modes.START_OWED_MAX=300
modes.startOwed=nil
function modes.owed_start()
local owed=modes.startOwed
if owed==nil then return false end
if modes.current()~=owed.mode then
modes.startOwed=nil
return false
end
owed.frames=owed.frames+1
if not modes.everyone_arrived()and owed.frames<modes.START_OWED_MAX then return false end
modes.startOwed=nil
OF.util.report(pcall(modes.run_on_start,owed.mode))
return true
end

local function local_update()

modes.go_check()

OF.fair.watch()

if next(modes.contests)~=nil and not OF.util.is_host()then modes.settle_contests()end

if modes.state()==modes.LOBBY then
local waiting=modes.current()
if waiting~=nil and waiting.lobby_update~=nil and OF.util.can_play(0)then
modes.call(waiting,"lobby_update")
end
return
end
if modes.state()~=modes.ACTIVE then return end
if modes.startOwed~=nil then modes.owed_start()end

local role=modes.my_role()
if role==""or role==modes.WAITING then return end

if not OF.util.can_play(0)then return end

if not modes.arrived()then return end

if modes.startOwed~=nil then return end

local mode=modes.current()

if mode~=nil then modes.call(mode,"update")end
stall_update()
void_update()
end

local waitingGhost=false

do
local sawTheRound=false

function modes.in_this_round()
return sawTheRound
end

function modes.note_round_seen(seen)
sawTheRound=seen==true
end

function modes.left_out_of_this_round(localIndex)
if localIndex==nil then return false end

if not modes.refuses_latecomers()then return false end
if not modes.is_running()then return false end

if OF.util.asks(OF.groups,"of")and OF.groups.of(localIndex)==OF.groups.FREE then return false end
if localIndex==0 then return not sawTheRound end
return modes.role(localIndex)==modes.WAITING
end
end

local function sitting_rounds_out()
return OF.util.asks(OF.speedrun,"is_excluded")
and OF.speedrun.is_excluded(0)
end

local function on_before_mario_update(m)
if m.playerIndex~=0 then return end

modes.settle_health(m)

modes.fake_respawn_step(m)

modes.down_step(m)

modes.lobby_step(m)

if OF.util.asks(OF.input,"shooter_keys")then OF.input.shooter_keys(m)end

if not modes.is_running()then return end

if OF.groups~=nil and type(OF.groups.round_here)=="function"and not OF.groups.round_here()then
if waitingGhost then
waitingGhost=false
modes.set_ghost(false)
end

drop_lens()
return
end

modes.dismount_refused_shell(m)

lens_update(m)

modes.rejoin_update()

modes.remember_standing(m)

modes.face_open_on_arrival(m)

modes.ring_wall(m)

modes.ring_look()

modes.walk_on_from_door(m)

modes.settle_tower(m)
modes.settle_muster(m)
modes.settle_opening(m)

modes.settle_respawn(m)

local mode=modes.current()

if modes.state()==modes.COUNTDOWN
and OF.util.can_play(0)
and not(mode~=nil and mode.roamOnCountdown)then
OF.input.hold(m)
end

local role=modes.my_role()
local heldHere=not OF.util.asks(OF.groups,"mine")or OF.groups.mine()~=OF.groups.FREE
if modes.state()==modes.ACTIVE and heldHere
and(role==""or role==modes.WAITING)
and not sitting_rounds_out()
and not modes.left_out_of_this_round(0)then
waitingGhost=true
modes.set_ghost(true)
elseif waitingGhost then
waitingGhost=false
modes.set_ghost(false)
end

if mode~=nil and mode.noDozing==true and modes.state()==modes.ACTIVE
and OF.util.can_play(0)and role~=modes.WAITING then
OF.util.keep_awake(m)
end

modes.settle_ghost()

if mode~=nil and mode.before_mario_update~=nil then mode.before_mario_update(m)end
end

local lastMode=nil

local roomCameFrom=nil

modes.MY_ROUND_KEYS={"ofScore","ofGmTime","ofHpGrab","ofSplits",

"ofBrHit",

"ofCrownTo","ofCrownGave","ofCrownDied",

"ofSpotsClaim",

"ofMhDied","ofMhCard",

"ofRollAim",

"ofKoPct","ofKoKOs","ofKoFall",

"ofKoGrab","ofKoUse","ofKoShare",

"ofKoRev"}

modes.ROUND_ROW_PER_FRAME=5

local roundRowQueue={}
local roundRowCount=0

function modes.drain_round_row(most)
local row=gPlayerSyncTable[0]
local done=0
for _,key in ipairs(modes.MY_ROUND_KEYS)do
if roundRowCount<=0 or done>=(most or modes.ROUND_ROW_PER_FRAME)then break end
local was=roundRowQueue[key]
if was~=nil then
roundRowQueue[key]=nil
roundRowCount=roundRowCount-1
if row~=nil and row[key]==was then
OF.util.publish_row(0,key,OF.util.PLAYER_ROW_DEFAULTS[key])
done=done+1
end
end
end
return done
end

function modes.round_row_pending()
return roundRowCount
end

local function clear_my_round_row()
local row=gPlayerSyncTable[0]
if row==nil then return 0 end

for key in pairs(roundRowQueue)do roundRowQueue[key]=nil end
roundRowCount=0
for _,key in ipairs(modes.MY_ROUND_KEYS)do
local now=row[key]
local default=OF.util.PLAYER_ROW_DEFAULTS[key]
if default==""then default=nil end
if now~=nil and now~=default then
roundRowQueue[key]=now
roundRowCount=roundRowCount+1
end
end
return modes.drain_round_row()
end

modes.clear_my_round_row=clear_my_round_row

local GO_FRAMES=30
modes.goFrames=0

local PLACE_KEY="ofGmPlace"
local function pack_place(level,area,act,also)
local names={}
for _,other in ipairs(also or{})do
table.insert(names,tostring(other))
end
return table.concat({
tostring(level),tostring(area or 1),tostring(act or 1),
table.concat(names,","),
},"|")
end

do
local placeText,placeParsed=nil,nil
function modes.round_place()
local packed=gGlobalSyncTable[PLACE_KEY]
if packed==placeText and placeText~=nil then return placeParsed end
placeText,placeParsed=packed,modes.parse_place(packed)
return placeParsed
end
end

function modes.parse_place(packed)
if type(packed)~="string"or packed==""then return nil end
local fields={}
for field in string.gmatch(packed.."|","([^|]*)|")do
table.insert(fields,field)
end
local level=tonumber(fields[1])
if level==nil then return nil end
local also={}
for name in string.gmatch(fields[4]or"","[^,]+")do
local other=tonumber(name)
if other~=nil then table.insert(also,other)end
end
return{
level=level,
area=tonumber(fields[2])or 1,
act=tonumber(fields[3])or 1,
also=also,
}
end

function modes.publish_place(level,area,act,also)
if not OF.util.is_host()then return false end
if level==nil then return false end
OF.util.publish(PLACE_KEY,pack_place(level,area,act,also))
return modes.hold_here(level,area,act,also)
end

function modes.publishes_place(mode)
if mode==nil then return true end
return not(mode.wholeGame==true or mode.holdsPerRunner==true)
end

function modes.adopt_place()
local place=modes.round_place()
if place==nil then return false end
return modes.hold_here(place.level,place.area,place.act,place.also)
end

local function hand_the_round_back(alsoTheRoom)
local mode=lastMode
lastMode=nil

if mode~=nil and mode.cleanup~=nil then
OF.util.report(pcall(modes.outside_cleanup,mode,mode.cleanup))
end

modes.clear_round_keys(mode)

if OF.ring~=nil and type(OF.ring.clear)=="function"then OF.ring.clear("mode")end

if OF.util.asks(OF.net,"forget_pending_warp")then
OF.net.forget_pending_warp()
end

if not alsoTheRoom then return end

local cameFrom=roomCameFrom
roomCameFrom=nil

if cameFrom~=nil and mode~=nil and modes.publishes_place(mode)
and(not modes.owns_its_place(mode)or mode.walksBack==true)then
local np=gNetworkPlayers[0]

local rosterHome=OF.util.asks(OF.groups,"owns_return")and OF.groups.owns_return()
if np~=nil and np.currLevelNum~=cameFrom.level and not rosterHome then
OF.net.warp_local(cameFrom.level,cameFrom.area,cameFrom.act)
end
end

if OF.util.asks(OF.modeworld,"settle_rules")then
OF.modeworld.settle_rules()
end

if OF.util.asks(OF.modifiers,"resync")then OF.modifiers.resync()end
end

function modes.settle_ending()
local state=modes.state()

if lastMode~=nil then
if state==modes.OFF then
hand_the_round_back(true)
else
local now=modes.current()
if now~=nil and now~=lastMode then
hand_the_round_back(false)
lastMode=now
end
end
elseif modes.is_open()then

lastMode=modes.current()

if lastMode~=nil and state==modes.ACTIVE and type(lastMode.on_start)=="function"then
local hush=OF.util.asks(OF.notify,"hush")
if hush then OF.notify.hush(true)end
local before=OF.util.row_score(gPlayerSyncTable[0])
local ok,err=pcall(lastMode.on_start)
if hush then OF.notify.hush(false)end
OF.util.report(ok,err)
modes.retake_after_start(before)
modes.count_my_death(true)
end
end

if state~=modes.ACTIVE and state~=modes.LOBBY and modes.roundLevel~=nil then
modes.forget_hold()
end
end

function modes.lobby_step(m)
if not modes.is_waiting()then
modes.lobbyState.saidKey,modes.lobbyState.saidCount,modes.lobbyState.wasIn=nil,nil,false

if modes.state()~=modes.COUNTDOWN then modes.waitPlace=nil end
return false
end
local mode=modes.current()
if mode==nil then return false end
modes.waitPlace=modes.round_place()
if OF.util.can_play(0)then
if not modes.lobbyState.wasIn and roomCameFrom==nil and modes.roundLevel~=nil then
local here=gNetworkPlayers[0]
if here~=nil and here.currLevelNum~=nil and here.currLevelNum~=0
and not modes.holds_level(here.currLevelNum)then
roomCameFrom={level=here.currLevelNum,
area=here.currAreaIndex or 1,
act=here.currActNum or 1}
end
end
modes.lobbyState.wasIn=true

local moved=modes.rejoin_update()
modes.remember_standing(m)
return moved
end
modes.lobbyState.wasIn=false
if roomCameFrom~=nil and OF.util.asks(OF.outseat,"in_round_room")
and OF.outseat.in_round_room()==false then
roomCameFrom=nil
end
if not(OF.util.asks(OF.speedrun,"is_excluded")and OF.speedrun.is_excluded(0))then
return false
end
local count=modes.lobby_count()
if modes.lobbyState.saidKey==mode.key and count<=(modes.lobbyState.saidCount or 0)then return false end
modes.lobbyState.saidKey,modes.lobbyState.saidCount=mode.key,count
return modes.say_lobby_invite(mode,count)
end

function modes.say_lobby_invite(mode,count)
mode=mode or modes.current()
if mode==nil then return false end
local who=OF.util.asks(OF.net,"round_lead")and OF.net.round_lead()or nil
if who==nil then
local first=modes.participants()[1]
who=first~=nil and first.localIndex or nil
end
local np=who~=nil and gNetworkPlayers[who]or nil
if np==nil or not np.connected then return false end

if not OF.util.asks(OF.actionlog,"record")then return false end
local line=OF.util.plain(tostring(np.name)).." "
..OF.lang.fill("is waiting in @ - @",OF.lang.t(mode.name),
tostring(count or modes.lobby_count()).."/"..tostring(mode.minPlayers or 2))
OF.actionlog.record(line,OF.lang.t(OF.actionlog.BY_THE_ROOM or"the room"))
return true
end

function modes.lobby_way_back()
if not modes.is_waiting()then return nil end
local back=roomCameFrom
if back==nil then return nil end
if OF.util.asks(OF.outseat,"in_round_room")
and OF.outseat.in_round_room(back.level)~=false then
return nil
end
roomCameFrom=nil
return{level=back.level,area=back.area or 1}
end

function modes.came_from()
local back=roomCameFrom
if back==nil then return nil end
return{level=back.level,area=back.area or 1,act=back.act or 1}
end

modes.winnerOwed=false
function modes.say_the_winner(winner)
modes.winnerOwed=false

if OF.util.asks(OF.chatlog,"add_notice")then
OF.chatlog.add_notice(winner)
end

local decided=modes.decided_line()
if decided~=""and OF.util.asks(OF.chatlog,"add_notice")then
OF.chatlog.add_notice(decided)
end

if modes.i_won()then
local side=modes.winning_side()
local colour=nil
if side~=nil and OF.util.asks(OF.teams,"find")then
local team=OF.teams.find(side)
if team~=nil then
colour={r=team.r,g=team.g,b=team.b}
end
end
if side~=nil and OF.util.asks(OF.celebrate,"team_win")then
OF.celebrate.team_win(colour)
else
OF.celebrate.win()
end

local won=modes.current()
local how=won~=nil and modes.contract_value(won,"victory")or"stand"
if(how=="stand"or how=="figure")and OF.util.asks(OF.emotes,"owe_win_dance")then
OF.emotes.owe_win_dance()
end
end

if OF.util.asks(OF.celebrate,"star_over")and OF.util.round_screen()then
for _,localIndex in ipairs(modes.winners())do
OF.celebrate.star_over(localIndex)
end
end

end

function modes.settle_winner()
if not modes.winnerOwed then return false end
if modes.state()~=modes.RESULTS then
modes.winnerOwed=false
return false
end
local winner=modes.winner_line()
if winner==""then return false end
modes.say_the_winner(winner)
return true
end

local function on_state_changed(tag,oldVal,newVal)

if newVal==oldVal then return end

if oldVal==modes.ACTIVE and newVal~=modes.ACTIVE then modes.last_update()end

local mode=modes.current()
if mode~=nil and newVal~=modes.OFF then

local restarted=(oldVal==modes.MOMENT or oldVal==modes.RESULTS)
and(newVal==modes.COUNTDOWN or newVal==modes.LOBBY)
if lastMode~=nil and(lastMode~=mode or restarted)then
hand_the_round_back(false)
end
lastMode=mode
end

modes.reset_countdown_pulse()

modes.forget_the_hold()

if newVal==modes.COUNTDOWN or newVal==modes.LOBBY then
modes.note_round_seen(true)
end
modes.hear_the_state(oldVal,newVal)

modes.forget_stillness()

modes.forget_void()

modes.forget_escrow()

if newVal==modes.COUNTDOWN or newVal==modes.OFF or newVal==modes.LOBBY then
clear_my_round_row()
OF.util.legend_forget()

modes.liveAt=nil

modes.goClock=nil
modes.hostLiveAt=nil
modes.lastSecondSaid=0

modes.forget_seats()
end

if newVal==modes.COUNTDOWN or newVal==modes.LOBBY then
modes.note_round_seen(true)
end

if(newVal==modes.COUNTDOWN or newVal==modes.ACTIVE)and modes.in_this_round()then
modes.note_played(gGlobalSyncTable.ofGmKey)
end
if newVal==modes.OFF then
modes.note_round_seen(false)

if OF.util.asks(OF.util,"coin_lead_sweep")then OF.util.coin_lead_sweep()end
if OF.util.asks(OF.net,"lead_settle")then OF.net.lead_settle()end

modes.lead_forget()
end

modes.forget_still_counts()

local reopened=(oldVal==modes.LOBBY or oldVal==modes.ACTIVE
or oldVal==modes.COUNTDOWN)and roomCameFrom~=nil
if newVal==modes.COUNTDOWN or newVal==modes.LOBBY then
modes.forget_health_claim()

if newVal==modes.COUNTDOWN and modes.hears_round()
and OF.util.asks(OF.notify,"clear_for_card")then
OF.notify.clear_for_card()
end

local here=gNetworkPlayers[0]
if reopened then

elseif here~=nil and here.currLevelNum~=nil and here.currLevelNum~=0
and OF.util.can_play(0)then
roomCameFrom={level=here.currLevelNum,
area=here.currAreaIndex or 1,
act=here.currActNum or 1}

local f=fieldFrom
local now=get_global_timer~=nil and get_global_timer()or 0
if f~=nil and f.to==here.currLevelNum and f.level~=here.currLevelNum
and now-f.at<=300 then
roomCameFrom.level,roomCameFrom.area,roomCameFrom.act=f.level,f.area,f.act
end
fieldFrom=nil
else
roomCameFrom=nil
end

local opening=modes.opening()
if opening~=nil and opening.heal then modes.give_full_health()end

modes.forget_muster()
end

if newVal==modes.ACTIVE then

if oldVal==modes.COUNTDOWN and modes.elapsedSeen~=nil then
modes.elapsedSeen.v=nil
end

if modes.goClock~=nil then
modes.liveAt=math.min(modes.goClock,modes.now_s())
else
modes.liveAt=modes.now_s()
end
modes.hazard_reset()

local live=modes.current()
if not modes.adopt_place()and modes.publishes_place(live)then
local np=gNetworkPlayers[0]
if np~=nil then
modes.hold_here(np.currLevelNum,np.currAreaIndex,np.currActNum)
end
end

modes.sound_go()

modes.goFrames=(flowing or(live~=nil and live.ownGo))and 0 or GO_FRAMES

if not flowing and OF.util.asks(OF.music,"fanfare")and modes.hears_round()then
OF.music.fanfare("start")
end
modes.startOwed=nil
if mode~=nil and mode.on_start~=nil and not modes.everyone_arrived()then

modes.startOwed={mode=mode,frames=0}
else
modes.run_on_start(mode)
end
modes.count_my_death(true)
elseif newVal==modes.RESULTS then

if modes.hears_round()then
play_transition(WARP_TRANSITION_FADE_FROM_STAR,modes.RESULTS_IRIS,0,0,0)
end
modes.resultsSince=OF.hud~=nil and type(OF.hud.now)=="function"and OF.hud.now()or nil

local winner=modes.winner_line()
if winner~=""then
modes.say_the_winner(winner)
else
modes.winnerOwed=true
end

local mode=modes.current()
if mode~=nil and mode.print_board~=nil then mode.print_board()end
elseif newVal==modes.OFF then
hand_the_round_back(true)
end

if newVal~=modes.ACTIVE then
modes.set_ghost(false)

waitingGhost=false

modes.forget_ghost()

drop_lens()

modes.drop_tokens()

if OF.util.asks(OF.slots,"sweep_round")and newVal==modes.OFF then
OF.slots.sweep_round()
end

modes.forget_hold()
end

if newVal==modes.LOBBY then
if oldVal==modes.ACTIVE or oldVal==modes.COUNTDOWN then
hand_the_round_back(false)
lastMode=modes.current()
if OF.util.asks(OF.util,"coin_lead_sweep")then OF.util.coin_lead_sweep()end
modes.lead_forget()
end
modes.adopt_place()
end
end

hook_event(HOOK_ON_MODS_LOADED,function()
if not OF.util.is_host()then return end
if not OF.util.asks(OF.guard,"remember")then return end
if OF.guard.owned~=nil and OF.guard.owned.ofGmState then return end
if gGlobalSyncTable.ofGmState~=nil then return end
OF.guard.remember("ofGmState",nil)
end)

modes.PACKET_GO="gmgo"
modes.GO_LEAD_FRAMES=12
modes.GO_LEAD_CAP=0.15
modes.goneEarly=nil
modes.goClock=nil

modes.GO_SLACK=0.5/30
function modes.go_due()
return modes.goClock~=nil and modes.now_s()>=modes.goClock-modes.GO_SLACK
end
modes.lastSecondSaid=0

function modes.host_one_way()
if network_local_index_from_global==nil or gNetworkPlayers==nil then return 0 end
local hostLocal=network_local_index_from_global(0)
if type(hostLocal)~="number"or hostLocal<=0 then return 0 end
local np=gNetworkPlayers[hostLocal]
local ping=np~=nil and tonumber(np.ping)or 0
if ping==nil or ping<0 then ping=0 end
return math.min(ping/2000,modes.GO_LEAD_CAP)
end

function modes.hear_go(data)
if not OF.util.from_host(data)then return false end
if(gGlobalSyncTable.ofGmState or modes.OFF)~=modes.COUNTDOWN then return false end
if modes.goneEarly~=nil or modes.goClock~=nil then return false end
if data.f==nil then

modes.goneEarly=OF.packet_round()
OF.util.pass_memo_bump()
on_state_changed(nil,modes.COUNTDOWN,modes.ACTIVE)
return true
end
local frames=math.max(0,math.min(90,data.f))
modes.goClock=modes.now_s()+frames/30-modes.host_one_way()
return true
end
OF.packet_kind(modes.PACKET_GO,{round=true,fields={f="int?"}},modes.hear_go)

function modes.go_check()
if OF.util.is_host()then return false end
if modes.goClock==nil or modes.goneEarly~=nil then return false end
if(gGlobalSyncTable.ofGmState or modes.OFF)~=modes.COUNTDOWN then return false end
if not modes.go_due()then return false end
modes.goneEarly=OF.packet_round()
OF.util.pass_memo_bump()
on_state_changed(nil,modes.COUNTDOWN,modes.ACTIVE)
return true
end

hook_on_sync_table_change(gGlobalSyncTable,"ofGmState",0,
function(tag,oldVal,newVal)
if OF.util.asks(OF.guard,"repair")and OF.guard.repair("ofGmState")then
return
end
if modes.goneEarly~=nil then
local early=modes.goneEarly
modes.goneEarly=nil
OF.util.pass_memo_bump()

if oldVal==modes.COUNTDOWN and newVal==modes.ACTIVE
and early==OF.packet_round()then
return
end
end
on_state_changed(tag,oldVal,newVal)

if newVal==modes.OFF and oldVal~=modes.OFF and modes.iso_settle_soon~=nil then
modes.iso_settle_soon(15,true)
end
end)

hook_on_sync_table_change(gGlobalSyncTable,PLACE_KEY,0,
function(tag,oldVal,newVal)
if OF.util.asks(OF.guard,"repair")and OF.guard.repair(PLACE_KEY)then
return
end

if newVal==oldVal then return end
if newVal==nil or newVal==""then return end

if not modes.is_open()then return end
modes.adopt_place()
end)

local function settle_round_origin()
if not modes.is_running()then return false end

local elapsed=gGlobalSyncTable.ofGmElapsed
if type(elapsed)~="number"then return false end
if elapsed<0 then return false end

local now=modes.elapsed_seen(elapsed).at
local said=now-elapsed
local mine=modes.liveAt
if mine~=nil and said>=mine
and(now-mine)<=elapsed+1+modes.ORIGIN_SLACK then
return false
end
modes.liveAt=said
return true
end

modes.settle_round_origin=settle_round_origin

local ghosting=false

function modes.is_ghost()
return ghosting
end

function modes.set_ghost(on)
if gMarioStates[0]==nil then return false end

if on and OF.util.asks(OF.outseat,"plays_free")and OF.outseat.plays_free()then
on=false
end

if on then
ghosting=true
return OF.util.intangible("ghost",true)
end

if not ghosting then return false end
ghosting=false
OF.util.intangible("ghost",false)
return true
end

hook_event(HOOK_ALLOW_HAZARD_SURFACE,function(m)
if m==nil or m.playerIndex~=0 then return end
if not modes.is_running()then return end
if not modes.is_ghost()then return end
return false
end,{group="MODE"})

local FULL_HEALTH=0x880

local ONE_WEDGE=0x100

local HEALTH_CLAIM_FRAMES=300

local healthClaim={owed=0,fill=false}

function modes.give_full_health()
healthClaim.owed=HEALTH_CLAIM_FRAMES
healthClaim.fill=true
return true
end

function modes.owes_health()
return healthClaim.owed>0
end

function modes.forget_health_claim()
healthClaim.owed=0
healthClaim.fill=false
end

function modes.put_back_body(m,refill)
if m==nil or m.playerIndex~=0 then return false end
if m.pos~=nil then m.peakHeight=m.pos.y end
m.squishTimer=0
if refill then modes.give_full_health()end
return true
end

modes.HEALTH_AWAY={}
for _,name in ipairs({"ACT_DEATH_EXIT","ACT_UNUSED_DEATH_EXIT","ACT_FALLING_DEATH_EXIT",
"ACT_SPECIAL_DEATH_EXIT","ACT_DEATH_EXIT_LAND","ACT_DISAPPEARED","ACT_BUBBLED",
"ACT_STANDING_DEATH","ACT_DEATH_ON_BACK","ACT_DEATH_ON_STOMACH","ACT_QUICKSAND_DEATH",
"ACT_ELECTROCUTION","ACT_SUFFOCATION","ACT_DROWNING","ACT_WATER_DEATH",
"ACT_EATEN_BY_BUBBA"})do
local id=_G[name]
if type(id)=="number"then modes.HEALTH_AWAY[id]=true end
end

modes.HEALTH_EXITS={}
for _,name in ipairs({"ACT_DEATH_EXIT","ACT_UNUSED_DEATH_EXIT","ACT_FALLING_DEATH_EXIT",
"ACT_SPECIAL_DEATH_EXIT","ACT_DEATH_EXIT_LAND"})do
local id=_G[name]
if type(id)=="number"then modes.HEALTH_EXITS[id]=true end
end

function modes.health_home(m)
if m==nil then return false end
if modes.HEALTH_AWAY[m.action or 0]then return false end
if(m.health or 0)<ONE_WEDGE then return false end

if modes.owed_throw_back~=nil and modes.owed_throw_back()~=nil then return false end
if modes.fake_death_owed~=nil and modes.fake_death_owed()~=nil then return false end
return true
end

function modes.settle_health(m)
if healthClaim.owed<=0 then

if m~=nil and modes.HEALTH_EXITS[m.action or 0]and modes.is_running()
and OF.groups~=nil and type(OF.groups.round_here)=="function"
and OF.groups.round_here(true)and OF.util.can_play(0)then
modes.give_full_health()
end
return
end
healthClaim.owed=healthClaim.owed-1
if m==nil then return end

if not modes.health_home(m)then
healthClaim.fill=true
return
end

if healthClaim.fill then
healthClaim.fill=false

m.health=FULL_HEALTH
m.hurtCounter=0
m.healCounter=0
end

if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then

m.peakHeight=m.pos.y
return
end

healthClaim.owed=0
end

hook_event(HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end

if OF.groups~=nil and type(OF.groups.round_here)=="function"and not OF.groups.round_here(true)then return end

if not modes.is_running()then
if modes.is_waiting()and modes.roundLevel~=nil then
modes.mark_died_inside()
end
return
end

modes.mark_died_inside()

if not OF.util.can_play(0)then return end
modes.give_full_health()

if modes.state()==modes.ACTIVE and modes.fake_death_owed()==nil then modes.count_my_death()end

return modes.fake_death(m)
end)

function modes.sides_offered(n)
return function(mode)
if mode==nil or not OF.util.asks(OF.teams,"sides_for")then return false end
if OF.teams.sides_for(mode.key)<n then return false end
return#modes.participants()>=n*OF.teams.min_per_side(mode)
end
end

modes.SIDES_ROW={
key="sides",name="Sides",
help="how many sides, when the round is played in sides",
choices={
{key="two",name="two",
help="red against blue"},
{key="three",name="three",
help="red, blue and green - where map and lobby hold three",
offeredIf=modes.sides_offered(3)},
{key="four",name="four",
help="red, blue, green, yellow - where map and lobby hold four",
offeredIf=modes.sides_offered(4)},
},

shownIf=function(_,mode)
return mode~=nil and OF.util.asks(OF.teams,"sides_for")
and modes.sides_wanted(mode)
and OF.teams.sides_for(mode.key)>=3
end}
modes.FOUR_SIDES_ROW=modes.SIDES_ROW

modes.OPENING={
inkrelay={heal=true,gather=false,grace=false,safe=true,
why="Nothing in the round hurts a Mario: it is written, painted and shown. "
.."Everybody is held at their easel of the ring, then in the show's crowd."},
lostlakitu={heal=true,gather=false,grace=false,safe=true,
why="Nothing in the round touches a Mario: every body is held at the place, "
.."undrawn and passed by, while the players look and pin it on the map."},
giltframe={heal=true,gather=false,grace=false,safe=true,
why="Nothing in the round hurts a Mario: it is painted and guessed. "
.."Everybody is held at an easel or a guessing spot of the attic."},
plankpanic={heal=true,gather=false,grace=false,safe=true,
why="Nothing in the loft hurts a Mario: a falling tower is planks on "
.."the floor and a lost point. Every player is held at their own seat "
.."round their tower by the round (`mode.before_mario_update`)."},
lastspark={heal=true,gather=false,grace=false,safe=true,
why="Nothing at the table hurts a Mario: a heart at the table is the "
.."round's own count, and a live shell only throws the body back for "
.."a moment. Every seated player is held at their own seat by the "
.."round (`mode.before_mario_update`)."},
tabletop={heal=true,gather=false,grace=false,safe=true,
why="Nothing at the tables hurts a Mario: a lost game is points, never "
.."health. Every seated player is held at their own seat by the table "
.."framework (of_ttcore.lua); a bye or a watcher stands on The Plate."},
crookedhand={heal=true,gather=false,grace=false,safe=true,
why="Nothing at the tables hurts a Mario: a bang is the round's own "
.."knockout and only slumps the body on its stool. Every seated "
.."player is held at their own seat by the round "
.."(`mode.before_mario_update`)."},
splitsecond={heal=true,gather=false,grace=false,safe=true,
why="Every call puts each player on the new stage's start itself (`snap_to_start`) "
.."and heals them; a hit from a shell or a blast knocks back, never kills, and a "
.."fall lands on the catch net."},
molepatch={heal=true,gather=true,grace=false,safe=true,
why="Nothing in the round hurts a Mario: a mole is hit, never hits "
.."back, and a Bob-omb in a hole throws the body that hit it without "
.."taking any health. Everybody is gathered in the middle of the "
.."arena, inside the ring round the holes."},
snd={heal=true,gather=false,grace=true,safe=false,
sides=true,
why="Two sides on their own spawns, and each round puts them back "
.."there behind its own three-second count. Grace, so the first "
.."shot cannot land before anybody has moved."},

oneflag={heal=true,gather=false,grace=true,safe=false,
sides=true,
why="Capture the Flag's opening: the sides ring their two bases, and the "
.."flag at the defenders' base. Grace, so a run at the "
.."flag cannot be decided on the start frame."},

rabbitchase={heal=true,gather=false,grace=true,safe=true,
why="Everybody opens on a spawn point of their own (`spreadOpening`) so the first rabbit is "
.."not a free point for whoever spawned beside it, grace so a "
.."punch cannot land before GO. Safe: a punch drops a penguin or "
.."nudges a rival, never kills."},
bombsort={heal=true,gather=false,grace=true,safe=true,
why="Every player is put on a ring round the middle by the mode "
.."itself (`place_me`), facing it, so nobody starts on a pen or "
.."on the first Bob-omb. Grace so a punch cannot land before GO. "
.."Safe: a blast throws you back, it never kills."},
trapline={heal=true,gather=false,grace=false,safe=true,
why="Everybody is put on the start line by the mode itself (`TL.hold`). "
.."Nobody can touch anybody - interactions are none - so a grace would "
.."stop nothing. Safe: a trap or a fall puts a runner out of the run by "
.."the mode's own test, never by the meter."},
tethertower={heal=true,gather=false,grace=false,safe=true,
why="Every chain is put at the foot of the tower, or on its checkpoint, "
.."by the mode itself (`TW.put_back`). Nobody can touch anybody - the "
.."round writes interactions to none - and nothing hurts: a fall or a "
.."drag on the chain costs height, never health."},
noodlebrawl={heal=true,gather=false,grace=false,safe=true,
why="Every player is put on their spot on the stage by the mode itself "
.."(`place_me`), the stages float over the arena. Bodies pass through each "
.."other - the round writes interactions to none - and nothing hurts but the "
.."round's own blows, which the mode counts itself (`nb.hear_hit`)."},
swingback={heal=true,gather=false,grace=false,safe=true,
why="Every player is put in their seat on their court by the mode itself "
.."(`place_me`), the courts float closed over the arena. Nobody can touch "
.."anybody - the round writes interactions to none - and nothing hurts "
.."but the ball, which the mode counts itself."},
onoffclimb={heal=true,gather=false,grace=false,safe=true,
why="Everybody is put round the foot of the spiral by the mode itself "
.."(`place_me`). Nobody can touch anybody - the round writes "
.."interactions to none - so a grace would stop nothing. Safe: a "
.."fall off a step is a walk back to the bottom, never a death."},
vaultline={heal=true,gather=false,grace=false,safe=true,
why="Everybody is put on the start pad by the mode itself (`start_spot`). "
.."Nobody can touch anybody - the round writes interactions to none - "
.."so a grace would stop nothing. Safe: a fall is caught under the "
.."course and put back on the last checkpoint."},
lakitu={heal=true,gather=false,grace=false,safe=true,
why="Every runner is put on a ring round the middle by the mode "
.."itself (`place_me`) and the Lakitu rides above them. Nobody "
.."can touch anybody - the round writes interactions to none - so "
.."a grace would stop nothing. Safe: a Spiny throws you back and "
.."pays the thrower, it never costs a life of the game's."},
flyguy={heal=true,gather=false,grace=false,safe=true,
why="Every player is put on a ring halfway out on the trampoline by "
.."the mode itself (`place_me`). Nobody can touch anybody - the "
.."round writes interactions to none - so a grace would stop "
.."nothing. Safe: a fall costs one of three falls, never a life "
.."of the game's."},
megarampage={heal=true,gather=false,grace=false,safe=true,
why="Every player is put on a ring halfway out by the mode itself "
.."(`place_me`), and the first giant only grows three seconds "
.."after GO, so nothing is decided by where anybody spawned. "
.."Nobody can touch anybody but the giant's feet, and a crush is "
.."the mode's own - a grace would stop nothing. Safe: flattened is "
.."a point to the giant, never a death."},

bank={heal=true,gather=false,grace=false,safe=true,
rows=true,
why="Collection. The coins are already spread over the room and the "
.."bank is pinned where the round lands, so nothing is decided in "
.."the first three seconds - and dying is only a walk back."},
bossrush={heal=true,gather=false,grace=false,safe=false,
healAt=true,
why="Every runner walks into their own copy of their own boss arena, "
.."so there is nobody to gather to and nobody to be shoved by. The "
.."meter is handed back after each boss instead."},

shooter={heal=true,gather=false,grace=true,safe=true,
why="One shot kills. Everybody opens on a spawn point of their "
.."own, spread over the course, healed and graced, and the round "
.."starts when the count does."},
bounty={heal=true,gather=false,grace=true,safe=true,
why="Team Deathmatch's opening: each side opens round its own "
.."point, healed and graced, so the first shot is a decision "
.."rather than whoever stood nearest at the count."},
coinrush={heal=true,gather=false,grace=false,safe=true,
rows=true,
why="Collection. The rain falls over the whole room, so there is no "
.."start line to share, and nobody is carrying anything worth "
.."robbing in the first three seconds."},

crown={heal=true,gather=true,grace=false,safe=false,
why="The ball is dealt before GO and taken by punching whoever "
.."carries it. No grace: three seconds nobody can hit the first "
.."carrier is three free seconds of score for one player, and the "
.."gather already puts every hunter a few steps from them."},
football={heal=true,gather=false,grace=true,safe=true,
sides=true,
why="Two sides, two halves: each side opens in its own half "
.."(`side_place`), every player on a spot of the side's formation "
.."(`side_slot`), where a kickoff starts, turned to the other goal "
.."with the camera behind them. The grace is the gather's window: "
.."the spots are dealt the frame the pitch is pinned. Safe all round "
.."(nobody should be able to die - health held full "
.."whatever the pitch or a lobby rule does); a pit or a hazard on "
.."a host-made pitch still sends you back to your spot."},

turbosoccer={heal=true,gather=false,grace=false,safe=true,
sides=false,
why="Cars, not runners: every kickoff the mode puts each car on its "
.."side's spot (the game's own kickoff places, `P.kickoff_spots`) "
.."and holds it for the 3-2-1, so a gather would only be undone. "
.."Safe all round - a car is wrecked and back in three seconds, "
.."a Mario is never hurt."},

breakthrough={heal=true,gather=false,grace=false,safe=true,
sides=false,
why="Cars, not runners: every kickoff the mode puts each car on its "
.."side's spot (the game's own kickoff places, `P.kickoff_spots`) "
.."and holds it for the 3-2-1, so a gather would only be undone. "
.."Safe all round - a car is wrecked and back in three seconds, "
.."a Mario is never hurt."},
rimrush={heal=true,gather=false,grace=false,safe=true,
sides=false,
why="Cars, not runners: every kickoff the mode puts each car on its "
.."side's spot (the game's own kickoff places, `P.kickoff_spots`) "
.."and holds it for the 3-2-1, so a gather would only be undone. "
.."Safe all round - a car is wrecked and back in three seconds, "
.."a Mario is never hurt."},
shellpuck={heal=true,gather=false,grace=false,safe=true,
sides=false,
why="Cars, not runners: every kickoff the mode puts each car on its "
.."side's spot (the game's own kickoff places, `P.kickoff_spots`) "
.."and holds it for the 3-2-1, so a gather would only be undone. "
.."Safe all round - a car is wrecked and back in three seconds, "
.."a Mario is never hurt."},
tennis={heal=true,gather=false,grace=false,safe=true,
why="Every player is stood on his own court's spot by the round "
.."itself (`TN.place`), again at every serve; a waiter on the "
.."terrace bench. Nothing on a court hurts."},
golf={heal=true,gather=false,grace=false,safe=true,
why="Everybody is stood behind their own ball on the tee by the "
.."round itself (`GF.start_hole`), at every hole. Nothing in it "
.."hurts - a ball in the water costs a stroke, never health."},
icehockey={heal=true,gather=false,grace=false,safe=true,
why="Two sides on a rink: every player is stood on a spot of the "
.."side's own half by the round itself (`HK.spot_for`), again at "
.."every faceoff. Nothing in it hurts - a check throws you, it "
.."never takes health."},
fastbreak={heal=true,gather=false,grace=false,safe=true,
why="Two sides on a basketball court: every player is stood on a "
.."spot of the side's own half by the round itself (`FB.spot_for`), "
.."again at every break when the ends switch. Nothing in it hurts - "
.."bodies are screens and a punch is a swipe at the ball."},
dodgeball={heal=true,gather=false,grace=false,safe=true,
why="Two sides, two halves of a court and a line between them: every "
.."player is stood on a spot of the side's own half by the round "
.."itself (`DB.spot_for`), facing the line. Nothing in it hurts - a "
.."ball puts you out, the meter never does - so there is no grace."},
volleyball={heal=true,gather=false,grace=true,safe=true,
sides=true,
why="Two sides, two halves of a court with a net between them: each "
.."side opens in its own half (`side_place`), every player on a "
.."spot of the side's rows (`side_slot`), facing the net. Safe all "
.."round, as Football: nobody can be hurt on a court."},

beaconwar={heal=true,gather=false,grace=true,safe=false,
sides=true,
why="Two to four sides, a base island each, 12000 from the middle: every "
.."side opens on its own plaza (`side_place`), never in one ring. "
.."Never safe - the fight is the round - but the beacons sleep for "
.."the first half minute (`BW.WAKE`)."},
ctf={heal=true,gather=false,grace=true,safe=false,
sides=true,
why="Two sides, two bases, so the gather is two rings rather than "
.."one - gathering the whole lobby onto the host would put both "
.."flags in one place, which is why `gather` is false and `sides` "
.."is not. The grace stands, because a base rush that lands on the "
.."start frame is the same fault."},

railhaul={heal=true,gather=false,grace=false,safe=true,
sides=true,
why="Two sides, a spawn room each: every side opens in its own "
.."first spawn room (`side_place`), the rooms that move up with "
.."the cart, and the round itself puts each player there again "
.."(`RH.place_me`) at each half's setup and at every respawn; the "
.."attackers' doors stay shut until the setup ends."},
domination={heal=true,gather=false,grace=true,safe=false,
sides=true,
why="A gather onto the host would collapse the triangle onto one "
.."player, which is why `gather` is false. With two sides there are "
.."two rings instead: red opens on point one and blue on point two, "
.."and point three belongs to nobody because it is the one both "
.."have to walk to."},
flood={heal=true,gather=false,grace=true,safe=false,
sides=true,
why="The host walked a start at the bottom of every course this is "
.."played in, and the round opens on it. One ring rather than two, "
.."because the mode has no sides and every climber shares the one "
.."bottom - which is the same shape Red Light, Green Light's start "
.."line has. Not gathered onto the host: the water starts below "
.."the lowest player, so a ring drawn round whoever happens to be "
.."hosting would take the mode's own measurement off one person's "
.."feet, wherever they were standing. Where nothing was walked - "
.."the three arenas, a round played where the lobby already "
.."stands - `side_place` answers nil and the opening is what it "
.."has always been."},
lasttile={heal=true,gather=false,grace=true,safe=false,
why="The tile stack is built above the room and everybody is dropped "
.."onto it; a gather would put the whole lobby on one tile and "
.."take the floor out from under all of them at once."},
hexheat={heal=true,gather=false,grace=false,safe=true,
why="Everybody starts in the middle of the board, which is a place "
.."the mode puts them rather than a ring anybody is gathered into "
.."- and gathering them onto the host would put the whole lobby on "
.."one platform with six about to sink. No grace, because nothing "
.."here is a swing: what takes you is a floor going away. Safe all "
.."round, and that is the point - dying is not how this round ends "
.."anybody, falling is, and a death on the way down would take the "
.."fall away from the thing it belongs to."},
glassbridge={heal=true,gather=false,grace=false,safe=true,
why="Everybody starts on the near end of the bridge, which is a place "
.."the mode puts them rather than a ring anybody is gathered into. "
.."No grace, because nothing here is a swing. Safe all round: what "
.."takes you is a pane that breaks, and a death on the way down "
.."would take the fall away from the step it belongs to."},
hideseek={heal=true,gather=false,grace=false,safe=false,
rows=true,
why="Hiding is the mode and a gather is a line-up. A catch is a "
.."distance rather than a swing, so a grace would look like "
.."protection and stop nothing."},
hotpotato={heal=true,gather=true,grace=false,safe=false,
why="No geometry, and a round that starts with the lobby spread over "
.."a level is a round of running. The pass is a distance though, "
.."so a grace would be a lie - the fuse is this mode's own clock."},
koth={heal=true,gather=true,grace=true,safe=false,
why="Reported from play: this mode and Musical Spots did not gather "
.."at all - \"koth und musical spots gathern nicht richtig bzw. "
.."garnicht\". The row that refused it said a gather onto the host "
.."would draw the circle round one player, and that reason was "
.."written when there was no gather to reason about: with one, the "
.."centre of mass IS the ring's centre and every player is the same "
.."short walk from it, which is a fairer opening than the scatter it "
.."replaces rather than a worse one. A level somebody surveyed keeps "
.."its own hill either way (`gamemodes.surveyed`), so there the ring "
.."is only a shared start line."},
oitc={heal=true,gather=false,grace=true,safe=true,
why="One round each and no reload - Deathmatch's opening: a spawn "
.."point each, spread over the course, and the grace."},
infected={heal=true,gather=false,grace=true,safe=true,
why="Deathmatch's opening: a spawn point each, spread over the course, "
.."and nobody can be hurt until the first zombies are picked (`mode.arms_scale`)."},
gungame={heal=true,gather=false,grace=true,safe=true,
why="Everybody on the pistol - Deathmatch's opening: a spawn point "
.."each, spread over the course, and the grace."},
fuserush={heal=true,gather=false,grace=true,safe=true,
why="Deathmatch's opening: a spawn point each (or each side round "
.."its own), spread over the course, healed and graced, and no "
.."fuse is lit before the first kill."},

rocketarena={heal=true,gather=false,grace=true,safe=false,
why="Deathmatch's opening - a spawn point each, and the grace - "
.."but never safe: a rocket's damage is the meter itself."},
blastgrid={heal=true,gather=false,grace=false,safe=true,
why="Every player is put on a start cell of their own when the field "
.."stands - a gather would pile the lobby into the blocks. No "
.."grace: nothing can reach anybody before the first fuse burns "
.."down. Safe: a flame is the only thing that ends anybody, judged "
.."by the round, and the meter is held full."},
shellbattle={heal=true,gather=false,grace=false,safe=true,
why="Every rider is put on a point of their own at GO, facing the "
.."middle, already on the shell - so no gather. No grace: nobody "
.."holds a bomb at GO and the fighting rule is never borrowed. "
.."Safe, because the ride treats lava and water as road and a "
.."fall is a Lakitu and a balloon, never a death."},
silverfive={heal=true,gather=false,grace=false,safe=true,
why="A race to stars of your own - each player opens on a spawn point "
.."of their own (`spreadOpening`), so nobody starts on top "
.."of their first five. Nobody can touch anybody - the round writes "
.."interactions to none - so a grace would stop nothing. Safe: a "
.."fall costs time, never the round."},
wanted={heal=true,gather=false,grace=true,safe=true,
why="Everybody opens on a spawn point of their own (`spreadOpening`) so the first name is "
.."not a free point for whoever spawned beside it, grace so a "
.."punch cannot land before GO. Safe: a punch is a point, never a "
.."kill."},
copsandrobbers={heal=true,gather=false,grace=true,safe=true,
sides=true,
why="Two sides starting apart, Capture the Flag's reason; grace so "
.."a cop landing beside a robber cannot hold them before anybody "
.."moved. Safe: a touch is a hold here, never a kill."},
frosttag={heal=true,gather=false,grace=true,safe=true,
sides=true,
why="Two sides starting apart, Cops and Robbers' opening: grace so a "
.."touch in the first seconds freezes nobody (the host also refuses "
.."one before two seconds). Safe: a touch is ice, never a hurt."},
assassins={heal=true,gather=true,grace=true,safe=false,
why="A brawl in one arena, Sumo and Bounty's opening: the grace "
.."stops the opening scrum spending a contract nobody has "
.."worked out yet. Never safe - being hit is the whole round."},
greendemon={heal=true,gather=false,grace=false,safe=true,
rows=true,
why="The 1-UPs are loose from GO and wake three seconds later, so "
.."nobody is caught on the start frame whatever the warp did. "
.."Nobody can touch anybody, so there is no swing to grace "
.."against, and the meter is held because a 1-UP is the only "
.."thing that puts anybody out."},
laststanding={heal=true,gather=true,grace=true,safe=false,
why="Three lives, fists on, no geometry at all: punched off a ledge "
.."on the start frame is a third of a round for nothing. Never "
.."safe - losing lives is the mode."},
line={heal=true,gather=false,grace=false,safe=false,
sides=true,
why="A run needs a start line everybody shares, and gathering onto "
.."the *host* would hand them the finish - which is why `gather` is "
.."false and stays false. `sides` here is one ring rather than two: "
.."the mode has no sides, so every runner shares the one place the "
.."host walked to. Nobody can touch anybody in it either: the light "
.."is the whole hazard."},
drumroll={heal=true,gather=false,grace=false,safe=true,
why="The mode sets everybody down itself - fifteen along the crest in "
.."one row and the sixteenth on his podium - so a ring round the "
.."host would be a place the round takes away again on the frame "
.."after it, and this is one of the modes that measures its own "
.."geometry off where the lobby is standing. No grace, because "
.."nothing here is a swing: the round writes interactions to nought "
.."and what takes you is a surface turning under your feet. Safe all "
.."round for Octagon Heat's reason - falling is how this round ends "
.."anybody, and a death on the way down would take the fall away "
.."from the thing it belongs to."},
manhunt={heal=true,gather=false,grace=false,safe=false,
why="The Runner is meant to have distance the moment they can move, "
.."and the Hunters are already held blind for fifteen seconds or "
.."more - which is a grace, and a longer one than this. Not safe: a "
.."Runner's death is the game's own, a respawn with a full meter."},
turncoat={heal=true,gather=false,grace=false,safe=false,
why="No line-up: everybody spreads out while it gets ready, and "
.."preparing is the grace - no roles are dealt and no gun hurts "
.."anybody until it ends (`mode.arms_scale`)."},
plunge={heal=true,gather=false,grace=false,safe=true,
why="Every faller is put on a spot of the first shaft's deck by the round itself "
.."(`PL.deck_spot`), so no gather; safe, because nothing in a shaft hurts: a touch "
.."is the shaft's top again."},
skyrally={heal=true,gather=false,grace=false,safe=true,
why="Every flier is held on its own spot over the launch deck by the round itself "
.."(`SR.start_spot`), so no gather; safe, because nothing in the sky hurts: a wall "
.."or the ground bounces the flier off."},
skytumble={heal=true,gather=false,grace=false,safe=true,
why="Every orb is put on its own spot of the course's start grid by the round itself "
.."(`ST.put_back`), so no gather; safe, because nothing can hurt an orb."},
downhill={heal=true,gather=false,grace=false,safe=true,rows=true,
why="Everybody drops in from the park's own spawns - no line-up, a "
.."session has no start line. No grace: nobody can touch anybody's "
.."score. Safe, because a bail costs a combo and nothing else."},
shellrace={heal=true,gather=true,grace=false,safe=true,
why="A race, so everybody has to start from the same place - and the "
.."gather is pole position, where the mode lays its four-column "
.."grid. No grace: the fighting rule is never borrowed and items "
.."only fly after GO. Safe, because the ride is immune to lava "
.."and water anyway and a fall is a Lakitu, never a death."},

wallrush={heal=true,gather=false,grace=false,safe=true,
why="Everybody is stood on a lane of their own at the start line, so "
.."there is no gather. No grace, because nobody can touch anybody. "
.."Safe, because the only things that take anybody out are a wall "
.."carrying them off the back and a gap in the belt."},
booksquirm={heal=true,gather=true,grace=false,safe=true,
why="Everybody is put in the same box, so the gather is the box - "
.."and it is built over the point the host walked. No grace, "
.."because nobody can touch anybody: the fighting rule is never "
.."borrowed here. Safe, because the only things that take "
.."anybody out of this round are a block and the open side, and "
.."a round decided by a hazard is not this round."},
spots={heal=true,gather=true,grace=true,safe=false,
why="The other half of the same report. The circles are laid on the "
.."centre of mass so that nobody starts inside one, and a gather "
.."keeps that: the ring of circles is drawn well out round the "
.."gathered pile and the pile is a tight one, so every player starts "
.."the same walk from every circle and none of them starts in one. "
.."A surveyed centre is unchanged."},
knockout={heal=true,gather=true,grace=true,safe=false,
why="A brawl on a stage whose edge is the whole ending, so the "
.."opening scrum must not be able to throw somebody off it before "
.."anybody has moved. The meter is handed back because this round "
.."never spends it - the percentage is the damage."},
sumo={heal=true,gather=true,grace=true,safe=false,
why="The round the report is about. The ring is pinned where the "
.."host stands, so gathering to the host is gathering into the "
.."ring - and three seconds of nobody being able to shove is what "
.."stops one player kicking the pile out on frame one."},
horde={heal=true,gather=true,grace=false,safe=false,
why="Everybody on one side, starting together: the first break is "
.."the grace - no zombie is out until the host has scanned the "
.."place and the first round begins."},

balloonbrawl={heal=true,gather=true,grace=true,safe=true,
why="Nothing in the round hurts a Mario: a stomp or a punch pops a "
.."balloon, never a body, and interactions only bump. The chains "
.."start full and every chain is safe for its first second and a "
.."half (`K.GUARD`, of_gm_balloonbrawl)."},
orbfeast={heal=true,gather=false,grace=false,safe=true,
why="Nothing in the round hurts a Mario: an orb is swallowed, not "
.."struck, and comes back small. Everybody starts on the mode's own "
.."ring, one slot each, so there is no gather; a fresh orb's own "
.."shield is the round's grace."},
coilclash={heal=true,gather=false,grace=false,safe=true,
why="Nothing in the round hurts a Mario: a coil that runs into "
.."another is out of its length, not its health. Everybody starts "
.."on the mode's own ring heading round it, so there is no gather; "
.."a fresh coil's own shield is the round's grace."},
patchwork={heal=true,gather=false,grace=false,safe=true,
why="Nothing in the round hurts a Mario: an unpicked patch is out of "
.."its cloth, not its health. Everybody starts on the mode's own "
.."ring on a patch of their own, so there is no gather; a fresh "
.."patch is the round's grace."},
teeter={heal=true,gather=false,grace=false,safe=true,
why="Nothing in the round hurts a Mario: a builder rides a cloud "
.."beside the tower and only bricks fall. Everybody is put on the "
.."cloud of the tower the round dealt them, so there is no gather."},
swarmblaster={heal=true,gather=false,grace=true,safe=false,
why="The swarm takes lives, not health: a touch is a life and a "
.."guard. The first wave comes after a break of its own, which is "
.."the round's grace; everybody starts in the yard's middle."},
neonwake={heal=true,gather=false,grace=false,safe=true,
why="Nothing in the round hurts: the walls of light put a rider out "
.."the frame they are touched, and the meter is never what decides "
.."it. The riders start on the mode's own spawn ring, so there is "
.."no gather and no shove to wait out."},
bumperballs={heal=true,gather=true,grace=true,safe=true,
why="Solid bodies and no attack, so the only force in the round is "
.."somebody's own weight - and there is no window here at all: "
.."the shore counts the frame it is crossed. A pile shoving each "
.."other on frame one would put somebody in the sea before "
.."anybody had chosen anything, and three seconds of nobody being "
.."able to push is exactly what stops it. Safe, because falling is "
.."how this round ends anybody and a drowning on the way down "
.."would take the loss away from the sea it belongs to."},
bombxing={heal=true,gather=true,grace=false,safe=true,
why="Nobody can touch anybody - the round writes interactions to "
.."none - so a grace would stop nothing. The first Bob-ombs walk in "
.."from the edge with a fuse of three seconds at the least, which "
.."is the opening's breath. Safe: a blast is the only thing that "
.."puts anybody out, and the round holds health full."},

blizzard={heal=true,gather=true,grace=true,safe=true,
why="Nobody can touch anybody - the round writes interactions to "
.."none - and what puts you out is a snowball, which is the "
.."mode's own test. So the grace is the mode's as well as ours: "
.."everybody flickers for the opening seconds and the mode judges "
.."no snowball while they do, so a gathered pile is never hit as "
.."one by the first throws. Safe: a snowball is the only thing "
.."that puts anybody out, and the round holds health full so "
.."nothing else takes the loss away from it."},
bombsaway={heal=true,gather=true,grace=false,safe=true,
why="Nobody can touch anybody - the round writes interactions to "
.."none - so there is no swing for a grace to stop and a grace "
.."would be a lie about what takes you. What takes you is a shell, "
.."and a shell is aimed at the ground rather than at a player, so "
.."a gathered pile is denser ground rather than a target. Safe, "
.."for Octagon Heat's reason: the blast and the shore are how this "
.."round ends anybody, and a drowning would take the loss away "
.."from the thing it belongs to."},
deflect={heal=true,gather=true,grace=false,safe=true,
why="Nobody can touch anybody, so nothing here is a swing at a "
.."person and a grace would stop nothing: the flame is sent from "
.."the middle and hangs there for three seconds, telegraphed, "
.."before it moves, which is the opening's own grace already. "
.."Safe, because the flame and the edge are how this round takes "
.."a life - a burn in the lava would take it away from them."},
chompfever={heal=true,gather=true,grace=false,safe=true,
why="Nobody can touch anybody, so nothing here is a swing and a "
.."grace would stop nothing: what takes you is a Chain Chomp, "
.."which is this mode's own proximity test rather than damage. "
.."The pile a gather makes is a pile the first charge has to cross "
.."and the countdown has already let everybody out of. Safe, "
.."because touching the Chomp and stepping off are how this round "
.."ends anybody - a burn in the lava underneath would take the "
.."loss away from the edge it belongs to."},
lavaleave={heal=true,gather=true,grace=false,safe=true,
why="Nobody can touch anybody, so nothing here is a swing. The "
.."fireballs are loose on the rock from the first frame and a "
.."grace does not hold them off, because they are the mode's own "
.."test rather than damage - which is also why the gather is safe "
.."to take: the rock is pinned on the host and a gather is what "
.."puts everybody on it. Safe for the reason the other three are, "
.."and the lava under this one is the plainest case of it."},

hotrope={heal=true,gather=false,grace=true,safe=true,
why="Nobody can touch anybody, and what takes you is a rope - this "
.."mode's own angle test rather than damage - so the grace is the "
.."mode's as well as ours: everybody flickers for the opening "
.."seconds and the rope burns nobody while they do. The gather is "
.."off because the pinned point is the centre and the centre is "
.."where the rope is overhead longest. Safe, because the rope and "
.."the edge are how this round ends anybody, and a burn in a party "
.."arena's own floor would take the loss away from the rope it "
.."belongs to."},

blast={heal=true,gather=false,grace=false,safe=true,
why="A row of switches and a queue, and the round itself puts each "
.."player at one or the other as the turn goes round. A gather "
.."would be undone on the first turn and nobody can touch anybody, "
.."so both would be furniture. "
.."Safe is the one that earns its place: the round is decided by a "
.."press, and the four arenas all have a way down into lava, so "
.."without it a player can be bubbled out of a turn order they are "
.."still in for a reason the round does not own."},

camohunt={heal=true,gather=false,grace=false,safe=true,
rows=true,
why="Hide and Seek's opening, as Prop Hunt's: the painting time is "
.."the hiders spreading into the level, which a gather would undo. "
.."The seekers wait behind the curtain, so there is nothing to "
.."grace; and safe, because a block is intangible in its own "
.."action and is found by a shot, never by a fall or an enemy."},
prophunt={heal=true,gather=false,grace=false,safe=false,
rows=true,
why="Hide and Seek's opening, because it is Hide and Seek's hunt: a "
.."gather is a line-up and this round is the hiders spreading into "
.."the furniture, which the scatter already pays for. The catch is "
.."a close attack rather than a swing to be graced, and a hider "
.."keeps a person's body and can be hit - which is the mode's own "
.."promise on its page, so safe would be the framework taking it "
.."back."},

hideballoon={heal=true,gather=true,grace=true,safe=true,
why="Everybody has to walk and jump to place a balloon well, so a "
.."gather and a healed, graced start keep the hide phase about "
.."finding a spot rather than about whoever spawned readiest."},
sardines={heal=true,gather=false,grace=false,safe=true,
why="The hider is dealt before anybody can know where they will "
.."run, and the whole point is that the castle swallows that "
.."one person whole - gathering the lobby onto the host or "
.."racing the first three seconds decides nothing about a hunt "
.."this size. Hide and Seek's own row for the same reason."},
}

function modes.opening(key)
if key==nil then
local mode=modes.current()
if mode==nil then return nil end
key=mode.key
end
if type(key)~="string"then return nil end
return modes.OPENING[key]
end

local GRACE_SECONDS=3

modes.GRACE_SECONDS=GRACE_SECONDS

local GRACE_INVINC=30

function modes.grace_left()
local opening=modes.opening()
if opening==nil or not opening.grace then return 0 end

local state=modes.state()
if state==modes.COUNTDOWN then return GRACE_SECONDS end
if state~=modes.ACTIVE then return 0 end
if modes.liveAt==nil then return 0 end

local left=GRACE_SECONDS-(modes.now_s()-modes.liveAt)
if left<=0 then return 0 end
return left
end

function modes.in_grace()
return modes.grace_left()>0
end

local MUSTER_RADIUS=260

function modes.muster_radius()
local mode=modes.current()
if mode~=nil and type(mode.musterRadius)=="function"then
local ok,r=pcall(mode.musterRadius)
if ok and type(r)=="number"and r>0 then return r end
end
return MUSTER_RADIUS
end

local MUSTER_AT=3

local MUSTER_DROP=400

local mustered=false

local musterWhy=nil

function modes.forget_muster()
modes.contests={}
mustered=false
musterWhy=nil
modes.musterTries=0
modes.musterCentre=nil
modes.forget_tower()
end

function modes.muster_centre(ax,ay,az,level,area,anchorGlobal)
local round=OF.packet_round()
local kept=modes.musterCentre

if kept~=nil and kept.round==round and(anchorGlobal==nil or kept.anchor==anchorGlobal)
and(level==nil or kept.level==level)then
return kept
end
if type(ax)~="number"or type(az)~="number"then return nil end

local where=modes.round_place()
if where~=nil and(level~=where.level or(area~=nil and area~=where.area))then return nil end
if gNetworkPlayers[0]~=nil and gNetworkPlayers[0].currAreaSyncValid==false and level==gNetworkPlayers[0].currLevelNum then
return nil
end

local me=gNetworkPlayers[0]
if me==nil or me.currLevelNum~=level or(area~=nil and me.currAreaIndex~=area)then return nil end
local under=OF.util.optional("find_floor_height",nil,ax,ay+160,az)
if not modes.floor_ok(under)then return nil end

ay=under
local first=modes.round_seed()%8
local cx,cz=ax,az
local onRing=false
for step=0,7 do
local angle=2*math.pi*((first+step)%8)/8
local x=ax+math.sin(angle)*modes.muster_radius()
local z=az+math.cos(angle)*modes.muster_radius()
local f=OF.util.optional("find_floor_height",nil,x,ay+160,z)
if type(f)=="number"and f>=ay-MUSTER_DROP and f<=ay+160 then
cx,cz,onRing=x,z,true
ay=f
break
end
end

local turn=onRing and math.atan(ax-cx,az-cz)or 0
modes.musterCentre={x=cx,y=ay,z=cz,level=level,area=area,round=round,
turn=turn,onRing=onRing,anchor=anchorGlobal}
return modes.musterCentre
end

modes.TOWER_TOP={
level=LEVEL_TOTWC,area=1,
x=0,y=-2047,z=10,
radius=700,
}

function modes.tower_spot(place,count)
local top=modes.TOWER_TOP
count=math.max(1,math.floor(tonumber(count)or 1))
place=math.max(1,math.floor(tonumber(place)or 1))
local angle=math.pi/16+2*math.pi*(place-1)/count
local x=top.x+math.sin(angle)*top.radius
local z=top.z+math.cos(angle)*top.radius
local yaw=atan2s~=nil and atan2s(top.z-z,top.x-x)or 0
local spot={x=x,y=top.y,z=z,yaw=yaw}
if OF.util.asks(OF.warp,"land_spot")then
spot=OF.warp.land_spot(spot)or spot
end
return spot
end

do
local towerArrival=0
local towerSettled=-1

function modes.forget_tower()
towerSettled=-1
end

hook_event(HOOK_ON_LEVEL_INIT,function()
towerArrival=towerArrival+1
end)

local function tower_is_the_map()
local mode=modes.current()
if mode==nil then return false end
if modes.owns_its_place(mode)or modes.maps_of(mode)=="own"then
return false
end
local place=modes.round_place()
if place~=nil and place.level~=LEVEL_TOTWC then return false end
return true
end
modes.tower_is_the_map=tower_is_the_map

function modes.settle_tower(m)
if m==nil or m.playerIndex~=0 or m.pos==nil then return false end
if not modes.round_holds_me()then return false end
if LEVEL_TOTWC==nil then return false end
if towerSettled==towerArrival then return false end
if not modes.is_running()then return false end
local np=gNetworkPlayers[0]
if np==nil or np.currLevelNum~=LEVEL_TOTWC
or np.currAreaIndex~=modes.TOWER_TOP.area then
return false
end
if np.currAreaSyncValid==false then return false end
if not OF.util.can_play(0)then return false end
if not tower_is_the_map()then return false end

local order={}
for _,entry in ipairs(modes.participants())do
if entry.np~=nil then table.insert(order,entry.np.globalIndex)end
end
table.sort(order)
local mine=network_global_index_from_local(0)
local place=#order+1
for index,globalIndex in ipairs(order)do
if globalIndex==mine then place=index end
end
local spot=modes.tower_spot(place,math.max(#order,place))

local floorY=OF.util.optional("find_floor_height",nil,
spot.x,spot.y+300,spot.z)
if type(floorY)~="number"or math.abs(floorY-spot.y)>200 then
local top=modes.TOWER_TOP
spot={x=top.x,y=top.y,z=top.z+200,yaw=spot.yaw}
else
spot.y=floorY
end

if not OF.util.asks(OF.doorways,"put_at")then return false end
OF.doorways.put_at(m,spot.x,spot.y,spot.z)
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.peakHeight=spot.y
if m.faceAngle~=nil then m.faceAngle.y=spot.yaw end

OF.util.camera_behind_soon()
if ACT_IDLE~=nil then set_mario_action(m,ACT_IDLE,0)end
towerSettled=towerArrival
return true
end
end

function modes.in_muster_window()
local state=modes.state()
if state==modes.COUNTDOWN then
return(gGlobalSyncTable.ofGmCount or 99)<=MUSTER_AT
end
if state~=modes.ACTIVE then return false end
local opening=modes.opening()
if opening==nil or not opening.grace then return false end
return modes.in_grace()
end

function modes.muster_slot(globalIndex,others)
local count=#(others or{})
if count<=0 then return nil end
for place,other in ipairs(others)do
if other==globalIndex then return place,count end
end
return nil
end

function modes.round_seed()
local seed=tonumber(gGlobalSyncTable.ofGmSeed)
if seed==nil or seed<0 then return 0 end
return math.floor(seed)
end

function modes.turned(list,salt)
local n=#list
if n<2 then return list end
local turn=(modes.round_seed()+(salt or 0))%n
if turn==0 then return list end
local out={}
for i=1,n do out[i]=list[((i-1+turn)%n)+1]end
return out
end

function modes.tie_draw(globalIndex,salt)
local x=(modes.round_seed()*2654435761+(tonumber(globalIndex)or 0)*40503
+(tonumber(salt)or 0)*97+12345)%4294967296
x=(x~(x>>15))*2246822519%4294967296
return x~(x>>13)
end

function modes.muster_order(anchorGlobal)
local list={}
for _,entry in ipairs(modes.participants())do
local np=entry.np
if np~=nil and np.globalIndex~=anchorGlobal then
table.insert(list,np.globalIndex)
end
end
table.sort(list)

local n=#list
if n>1 then
local turn=modes.round_seed()%n
if turn>0 then
local turned={}
for i=1,n do turned[i]=list[((i-1+turn)%n)+1]end
list=turned
end
end

if OF.util.asks(OF.teams,"count")and OF.teams.count()>2 and OF.teams.in_play()then
local bySide,rest={},{}
for _,team in ipairs(OF.teams.LIST)do bySide[team.key]={}end
for _,globalIndex in ipairs(list)do
local li=OF.util.local_from_global(globalIndex)
local side=li~=nil and OF.teams.of(li)or nil
if side~=nil and bySide[side]~=nil then
table.insert(bySide[side],globalIndex)
else
table.insert(rest,globalIndex)
end
end
local woven={}
for i=1,n do
for _,team in ipairs(OF.teams.LIST)do
local one=bySide[team.key][i]
if one~=nil then woven[#woven+1]=one end
end
end
for _,one in ipairs(rest)do woven[#woven+1]=one end
list=woven
end
return list
end

function modes.side_homes_on(mode)
mode=mode or modes.current()
return mode~=nil and mode.sideHomes==true
and OF.util.asks(OF.teams,"count")and OF.teams.count()>2
and OF.teams.in_play()
end

function modes.side_spots(side,mode)
if not modes.side_homes_on(mode)or side==nil then return nil end
local place=modes.round_place()or modes.here_place(0)
if place==nil then return nil end
local spots=OF.teams.side_spots(side,place)
if spots==nil then return nil end
for _,spot in ipairs(spots)do
spot.level,spot.area=place.level,place.area
end
return spots
end

function modes.side_home(side,mode)
local spots=modes.side_spots(side,mode)
return spots~=nil and spots[1]or nil
end

function modes.side_muster()
local mode=modes.current()
if mode==nil then return nil end
local homes=modes.side_homes_on(mode)
if type(mode.side_place)~="function"and not homes then return nil end

local mine=nil
if OF.util.asks(OF.teams,"of")then
mine=OF.teams.of(0)
if mine==""then mine=nil end
end

local at=homes and modes.side_home(mine,mode)or nil
if at==nil and type(mode.side_place)=="function"then at=mode.side_place(mine)end
if type(at)~="table"or type(at.x)~="number"
or type(at.y)~="number"or type(at.z)~="number"then
return nil
end

if not homes then at=modes.spawn_zone(mine,at,mode)or at end

local order={}
for _,entry in ipairs(modes.participants())do
local np=entry.np
local theirs=nil
if OF.util.asks(OF.teams,"of")then
theirs=OF.teams.of(entry.localIndex)
if theirs==""then theirs=nil end
end
if np~=nil and theirs==mine then
table.insert(order,np.globalIndex)
end
end
table.sort(order)

if mine~=nil and OF.teams.find(mine)~=nil then
local zone,group=modes.team_split(mine,at,order,mode)
if zone~=nil then return zone,group,mine end
end
return at,order,mine
end

function modes.say_muster_missed()
if musterWhy==nil then return false end
local why=musterWhy
musterWhy=nil
if not OF.util.asks(OF.notify,"show")then return false end
OF.notify.show(why,"warn",5)
return true
end

do
local function host_plays()
local hostLocal=OF.util.local_from_global(0)
if hostLocal==nil then return false,nil end
return OF.groups.plays(hostLocal),hostLocal
end
modes.muster_host_plays=host_plays

function modes.muster_anchor()
local where=modes.round_place()
local hostIn,hostLocal=host_plays()
if where==nil then
if hostIn then return 0,hostLocal end
local best,bestLocal=nil,nil
for _,entry in ipairs(modes.participants())do
local np=entry.np
local globalIndex=np~=nil and np.globalIndex or nil
if globalIndex~=nil and globalIndex~=0
and np.currAreaSyncValid~=false
and(best==nil or globalIndex<best)then
best,bestLocal=globalIndex,OF.util.local_from_global(globalIndex)
end
end
return best,bestLocal
end

local function stands_there(globalIndex)
local at=OF.util.local_from_global(globalIndex)
local np=at~=nil and gNetworkPlayers[at]or nil
if np==nil then return nil end
if np.currLevelNum~=where.level then return nil end
if np.currAreaIndex~=where.area then return nil end
if np.currAreaSyncValid==false then return nil end
return at
end

local host=hostIn and stands_there(0)or nil
if host~=nil then return 0,host end

local best,bestLocal=nil,nil
for _,entry in ipairs(modes.participants())do
local np=entry.np
local globalIndex=np~=nil and np.globalIndex or nil
if globalIndex~=nil and(best==nil or globalIndex<best)then
local at=stands_there(globalIndex)
if at~=nil then best,bestLocal=globalIndex,at end
end
end
return best,bestLocal
end
end

modes.MUSTER_RADII={1,0.8,0.6,1.2,0.4,1.5}
modes.MUSTER_PROBE_WAIT=45
modes.musterTries=0

function modes.muster_venue()
if not OF.util.asks(OF.venues,"wanted")then return nil end
local key=OF.venues.wanted()
if key==nil then return nil end
local layout=OF.venues.LAYOUTS~=nil and OF.venues.LAYOUTS[key]or nil
if layout==nil then return nil end
local place=modes.round_place()
if place~=nil and OF.venues.at(place.level,place.area)~=key then return nil end
return key
end

modes.wallProbe={x=0,y=0,z=0}
function modes.wall_clear(x,y,z)
if type(resolve_and_return_wall_collisions)~="function"then return true end
local probe=modes.wallProbe
probe.x,probe.y,probe.z=x,y,z
local ok,wall=pcall(resolve_and_return_wall_collisions,probe,30,50)
return not(ok and wall~=nil)
end

function modes.near_spot(key,cx,cz,slot)
if key==nil or not OF.util.asks(OF.venues,"stand_ranked")then return nil end
local list=OF.venues.stand_ranked(key,cx,cz,1e9)
if#list==0 then return nil end
local pick=list[((slot-1)%#list)+1]
return pick.x,pick.y,pick.z,"near"
end

function modes.floor_ok(f)
local lowest=gLevelValues~=nil and tonumber(gLevelValues.floorLowerLimit)or-11000
return type(f)=="number"and f>lowest+1
end

function modes.ring_spot(cx,cy,cz,slot,count,key,base,turn)
local radius=base or MUSTER_RADIUS
turn=turn or 0

if OF.util.on_planet()then
local angle=turn+(2*math.pi*(slot-1))/math.max(count,1)
local x,y,z=OF.gravplanet.around(cx,cy,cz,angle,radius,2)
return x,y,z,"ring"
end
if key==nil then

local angle=turn+(2*math.pi*(slot-1))/math.max(count,1)
local x=cx+math.sin(angle)*radius
local z=cz+math.cos(angle)*radius
local f=OF.util.optional("find_floor_height",nil,x,cy+160,z)
if type(f)=="number"and f>=cy-MUSTER_DROP then return x,cy,z,"ring"end
return nil,nil,nil,"none"
end

local function spot(x,z)
local f=OF.util.optional("find_floor_height",nil,x,cy+160,z)
if not modes.floor_ok(f)then return nil end
if math.abs(f-cy)<=60 and modes.wall_clear(x,f,z)then return f end
return nil
end

if not modes.floor_ok(OF.util.optional("find_floor_height",nil,cx,cy+160,cz))then
return nil,nil,nil,"probe"
end
local function primary(s)
local angle=turn+(2*math.pi*(s-1))/math.max(count,1)
return cx+math.sin(angle)*radius,cz+math.cos(angle)*radius
end
local x,z=primary(slot)
local y=spot(x,z)
if y~=nil then return x,y,z,"ring"end

local rank=1
for s=1,count do
if s~=slot then
local ox,oz=primary(s)
if spot(ox,oz)==nil and s<slot then rank=rank+1 end
end
end
local found=0
for _,k in ipairs(modes.MUSTER_RADII)do
if k~=1 then
for j=0,15 do
local a=(j+0.5)*math.pi/8
local ax,az=cx+math.sin(a)*radius*k,cz+math.cos(a)*radius*k
local ay=spot(ax,az)
if ay~=nil then
found=found+1
if found==rank then return ax,ay,az,"ring-alt"end
end
end
end
end

for _,r in ipairs({50,100})do
for j=0,7 do
local a=j*math.pi/4
local ax,az=cx+math.sin(a)*r,cz+math.cos(a)*r
local f=OF.util.optional("find_floor_height",nil,ax,cy+160,az)
if modes.floor_ok(f)and math.abs(f-cy)<=20 then
found=found+1
if found==rank then return ax,f,az,"ring-tight"end
end
end
end
return nil,nil,nil,"none"
end

function modes.venue_row_place(key)
local mode=modes.current()
local catchers=mode~=nil and type(mode.catchers)=="table"and mode.catchers or nil
local near,far={},{}
local mine=network_global_index_from_local(0)
local mineIsCatcher,mineKnown=false,catchers==nil
for _,entry in ipairs(modes.participants())do
if entry.np~=nil then
local role=catchers~=nil and modes.role(entry.localIndex)or nil
local catching=role~=nil and catchers[role]==true
if entry.np.globalIndex==mine then
mineIsCatcher=catching
mineKnown=mineKnown or(role~=nil and role~="")
end
table.insert(catching and far or near,entry.np.globalIndex)
end
end
if not mineKnown then return false end
table.sort(near)
table.sort(far)
local list=mineIsCatcher and far or near
local slot=nil
for index,globalIndex in ipairs(list)do
if globalIndex==mine then slot=index end
end
if slot==nil then return nil end
if not mineIsCatcher then return slot,slot-1 end

local rows=OF.util.asks(OF.venues,"ordered_spawns")and#OF.venues.ordered_spawns(key)or 0
if rows<=1 then return slot,slot-1 end
return slot,math.max(#near,rows-slot)
end

function modes.settle_venue_rows(m)
if m==nil or m.pos==nil then return false end
local key=modes.muster_venue()
if key==nil then return false end
local np=gNetworkPlayers[0]
if np==nil or np.currAreaSyncValid==false then return false end
local slot,place=modes.venue_row_place(key)
if slot==false then return false end
if slot==nil then mustered=true;return false end
local row=OF.venues.spread_row(key,place)
if row==nil then mustered=true;return false end
local probe=OF.util.optional("find_floor_height",nil,row.x,row.y+160,row.z)
if not modes.floor_ok(probe)then
modes.musterTries=(modes.musterTries or 0)+1
if modes.musterTries<modes.MUSTER_PROBE_WAIT then return false end
end
if not OF.util.asks(OF.doorways,"put_at")then return false end
OF.doorways.put_at(m,row.x,row.y,row.z,{floor=row.y})
if m.faceAngle~=nil and type(row.yaw)=="number"then
m.faceAngle.y=OF.venues.to_angle(row.yaw)
m.intendedYaw=m.faceAngle.y
end
OF.util.camera_behind_soon()
mustered=true
return true
end

function modes.settle_muster(m)
if mustered then return false end
local opening=modes.opening()
if opening==nil then return false end
if not opening.gather and not opening.sides and not opening.rows then return false end
if not modes.in_muster_window()then

if musterWhy~=nil then mustered=true end
modes.say_muster_missed()
return false
end
if not OF.util.can_play(0)then return false end

if not modes.live_role(modes.role(0))then return false end

if opening.sides then return modes.settle_side_muster(m)end

if opening.gather and modes.side_homes_on()
and modes.side_home(OF.teams.of(0))~=nil then
return modes.settle_side_muster(m)
end
if opening.rows and not opening.gather then

if modes.muster_venue()==nil then
mustered=true
return false
end
return modes.settle_venue_rows(m)
end

local anchorGlobal,anchor=modes.muster_anchor()
if anchorGlobal==nil or anchor==nil then
musterWhy="The round had nowhere to gather everybody to."
return false
end

if anchor==0 then

local me,mine=gMarioStates[0],gNetworkPlayers[0]
if me==nil or me.pos==nil or mine==nil then return false end
if modes.muster_centre(me.pos.x,me.pos.y,me.pos.z,mine.currLevelNum,mine.currAreaIndex,0)==nil then
return false
end
mustered=true
return false
end

local hm,hnp=gMarioStates[anchor],gNetworkPlayers[anchor]
local np=gNetworkPlayers[0]
if hm==nil or hm.pos==nil or hnp==nil or np==nil then return false end
if m==nil or m.pos==nil then return false end

if np.currLevelNum~=hnp.currLevelNum
or np.currAreaIndex~=hnp.currAreaIndex then
musterWhy="The round started before you landed, so you are not in the ring."
return false
end
if np.currAreaSyncValid==false then
musterWhy="Your level was still loading when the round gathered."
return false
end

if hnp.currAreaSyncValid==false then
musterWhy="The round gathered before the middle of it had landed."
return false
end

if hnp.currActNum~=np.currActNum or not modes.seen_now(anchor,hnp)then
musterWhy="The round gathered before the middle of it had landed."
return false
end

local others=modes.muster_order(anchorGlobal)
local place,count=modes.muster_slot(network_global_index_from_local(0),
others)
if place==nil then
mustered=true
modes.say_muster_missed()
return false
end

local centre=modes.muster_centre(hm.pos.x,hm.pos.y,hm.pos.z,hnp.currLevelNum,hnp.currAreaIndex,anchorGlobal)
local mx,mz,turn=hm.pos.x,hm.pos.z,0
if centre~=nil and centre.onRing then
mx,mz,turn=centre.x,centre.z,centre.turn
place,count=place+1,count+1
end

local venue=modes.muster_venue()
local x,spotY,z=nil,hm.pos.y,nil
if venue~=nil then
local base=OF.util.optional("find_floor_height",nil,
hm.pos.x,hm.pos.y+160,hm.pos.z)

if OF.util.on_planet()then base=hm.pos.y end
if not modes.floor_ok(base)or math.abs(base-hm.pos.y)>400 then
base=OF.venues.floor_known(hm.pos.x,hm.pos.z,hm.pos.y,venue)
end
if base==nil then
modes.musterTries=(modes.musterTries or 0)+1
if modes.musterTries<modes.MUSTER_PROBE_WAIT then
musterWhy="The map's floor had not answered when the round gathered."
return false
end

local row=OF.venues.spread_row(venue,place)
if row==nil then return false end
x,spotY,z=row.x,row.y,row.z
else
local ox,oy,oz,why=modes.ring_spot(mx,base,mz,
place,count,venue,modes.muster_radius(),turn)
if ox==nil and why=="probe"then
modes.musterTries=(modes.musterTries or 0)+1
if modes.musterTries<modes.MUSTER_PROBE_WAIT then
musterWhy="The map's floor had not answered when the round gathered."
return false
end
end
if ox==nil then
local row=OF.venues.spread_row(venue,place)
if row~=nil then ox,oy,oz=row.x,row.y,row.z end
end
if ox~=nil then x,spotY,z=ox,oy,oz end
end
end
if x==nil then
local angle=turn+(2*math.pi*(place-1))/count
x=mx+math.sin(angle)*modes.muster_radius()
z=mz+math.cos(angle)*modes.muster_radius()

local floorY=OF.util.optional("find_floor_height",nil,
x,hm.pos.y+160,z)
if(type(floorY)~="number"or floorY<hm.pos.y-MUSTER_DROP)and centre~=nil and centre.onRing then

local back=(2*math.pi*(place-2))/math.max(count-1,1)
x=hm.pos.x+math.sin(back)*MUSTER_RADIUS
z=hm.pos.z+math.cos(back)*MUSTER_RADIUS
floorY=OF.util.optional("find_floor_height",nil,x,hm.pos.y+160,z)
end
if type(floorY)~="number"or floorY<hm.pos.y-MUSTER_DROP then
x,z=hm.pos.x,hm.pos.z
end
spotY=hm.pos.y
end

if not OF.util.asks(OF.doorways,"put_at")then return false end
OF.doorways.put_at(m,x,spotY,z)

if m.faceAngle~=nil and atan2s~=nil then

m.faceAngle.y=OF.util.yaw_toward(x,spotY,z,mx,OF.util.on_planet()and hm.pos.y or spotY,mz)
or atan2s(mz-z,mx-x)
m.intendedYaw=m.faceAngle.y
end

OF.util.camera_behind_soon()

mustered=true
return true
end

function modes.settle_side_muster(m)
if m==nil or m.pos==nil then return false end

local at,order=modes.side_muster()

if at==nil then return false end

local np=gNetworkPlayers[0]
if np==nil then return false end

if type(at.level)=="number"and np.currLevelNum~=at.level then
return false
end
if type(at.area)=="number"and np.currAreaIndex~=at.area then
return false
end
if np.currAreaSyncValid==false then return false end

local place,count=modes.muster_slot(network_global_index_from_local(0),
order)
if place==nil then
mustered=true
return false
end

local turn=0
if at.lookX~=nil and at.lookZ~=nil then
turn=math.atan(at.lookX-at.x,at.lookZ-at.z)
end
local angle=turn+(2*math.pi*(place-1))/count
local x=at.x+math.sin(angle)*MUSTER_RADIUS
local z=at.z+math.cos(angle)*MUSTER_RADIUS

local lookX,lookZ=at.lookX or at.x,at.lookZ or at.z

local mode=modes.current()
if mode~=nil and type(mode.side_slot)=="function"then
local _,_,mine=modes.side_muster()
local ok,spot=pcall(mode.side_slot,mine,place,count)
if ok and type(spot)=="table"and type(spot.x)=="number"
and type(spot.z)=="number"then
x,z=spot.x,spot.z
lookX,lookZ=spot.faceX or at.x,spot.faceZ or at.z
elseif not ok then
OF.util.report(false,spot)
end
end

local spotY=at.y
local venue=(mode==nil or type(mode.side_slot)~="function")
and modes.muster_venue()or nil
if OF.util.on_planet()then

x,spotY,z=modes.ring_spot(at.x,at.y,at.z,place,count)
elseif venue~=nil then

local ox,oy,oz,why=modes.ring_spot(at.x,at.y,at.z,place,count,venue,nil,turn)
if ox==nil and why=="probe"then
modes.musterTries=(modes.musterTries or 0)+1
if modes.musterTries<modes.MUSTER_PROBE_WAIT then
musterWhy="The map's floor had not answered when the round gathered."
return false
end
end
if ox==nil then ox,oy,oz=modes.near_spot(venue,at.x,at.z,place)end
if ox~=nil then
x,spotY,z=ox,oy,oz
else
x,z=at.x,at.z
end
else
local floorY=OF.util.optional("find_floor_height",nil,x,at.y+160,z)
if type(floorY)~="number"or floorY<at.y-MUSTER_DROP then
x,z=at.x,at.z
end
end

if not OF.util.asks(OF.doorways,"put_at")then return false end
OF.doorways.put_at(m,x,spotY,z)

if m.faceAngle~=nil and atan2s~=nil then

m.faceAngle.y=OF.util.yaw_toward(x,spotY,z,lookX,at.y or spotY,lookZ)
or atan2s(lookZ-z,lookX-x)
m.intendedYaw=m.faceAngle.y
end

OF.util.camera_behind_soon()
modes.behindAtGo=true

mustered=true
return true
end

function modes.settle_opening(m)
if m==nil then return false end
if not modes.is_running()then return false end
if not modes.round_holds_me()then return false end
if not OF.util.can_play(0)then return false end

local opening=modes.opening()
if opening==nil then return false end

local did=false

if opening.grace and modes.in_grace()then

local want=math.min(GRACE_INVINC,math.ceil(modes.grace_left()*30))
if(m.invincTimer or 0)<want then
m.invincTimer=want
end

m.hurtCounter=0
did=true
end

if opening.safe then
if(m.health or 0)<FULL_HEALTH then m.health=FULL_HEALTH end
m.hurtCounter=0

if m.pos~=nil then m.peakHeight=m.pos.y end
did=true
end

return did
end

function modes.heal_checkpoint()
local opening=modes.opening()
if opening==nil or not opening.healAt then return false end
return modes.give_full_health()
end

function modes.opening_line(modeKey)
local row=modes.opening(modeKey)
local opener,allRound={},{}
if row~=nil then
if row.gather then
table.insert(opener,OF.lang.t("everybody gathered first"))
end

if row.sides then
table.insert(opener,
OF.lang.t("everybody put where their round starts"))
end
if row.grace then
table.insert(opener,OF.lang.fill(
"@ seconds where nobody can be hit",tostring(GRACE_SECONDS)))
end
if row.safe then
table.insert(allRound,OF.lang.t("no dying all round"))
end
if row.healAt then
table.insert(allRound,OF.lang.t("healed at every checkpoint"))
end
end

local said=#opener>0
and OF.lang.fill("Opens with: @",table.concat(opener,", "))
or OF.lang.t("Opens with: GO, and you are playing")
if#allRound==0 then return said end
return said.." - "..table.concat(allRound,", ")
end

modes.ROUND_RULE_KEYS={"interactions","knockback","bounce"}

modes.ROUND_RULES={
inkrelay={keep={},
why="Nobody moves: the round holds every body at its easel or in the show's "
.."crowd, so a lobby's movement dials would change nothing but the look."},
lostlakitu={keep={},
why="Nobody moves but the eye: the round holds every body at the place (or "
.."on a short leash round it), so a lobby's movement dials change nothing."},
giltframe={keep={},
why="Nobody moves: the round holds every body at its easel or its spot, "
.."so a lobby's movement dials would change nothing but the look."},
plankpanic={keep={},
why="Seated players do not move; a hand on a plank is the whole game. A "
.."lobby's speed, jump or gravity dial has nothing to act on and would "
.."only fight the seat that holds them."},
lastspark={keep={},
why="Seated players do not move and onlookers stand behind the stools; a "
.."lobby's speed, jump or gravity dial has nothing to act on and "
.."would only fight the seat that holds them."},
tabletop={keep={},
why="Seated players do not move and a bye only watches; a lobby's speed, "
.."jump or gravity dial has nothing to act on and would only fight the "
.."seat that holds them."},
crookedhand={keep={},
why="Seated players do not move and onlookers stand behind the stools; a "
.."lobby's speed, jump or gravity dial has nothing to act on and "
.."would only fight the seat that holds them."},
splitsecond={keep={},
why="Every microgame is measured for a Mario's own moves - a wall-kick chimney, a "
.."long-jump gap, a step's height; a lobby's speed, jump or gravity dial would make "
.."every stage another game."},
molepatch={keep={},
why="The holes are spaced for a Mario's own run and the reach of a "
.."punch or a ground pound is the whole judgement; a lobby's speed, "
.."jump or gravity dial would make every mole another game."},
snd={keep={},
why="A run to a site against a rifle. Everything the lobby could "
.."lend is a way to a site the defenders cannot cover."},

oneflag={keep={},
why="Capture the Flag's reason: one carry, stopped by standing in the "
.."way. A borrowed rule is a route no defender can stand on."},

rabbitchase={keep={},
why="A chase across a course's ground. "
.."Every rule the lobby lends changes how a rabbit is run down."},
bombsort={keep={},
why="Carrying and throwing on a flat floor - every rule the lobby "
.."lends (jumps, speed, gravity) changes how far a Bob-omb flies."},
trapline={keep={},
why="Runs and jumps over a course the players build - every rule the "
.."lobby lends (gravity, jump height, speed) changes which gaps a part "
.."leaves open, and it changes them for everybody."},
tethertower={keep={},
why="Links of one length, a tower whose gaps are measured against one "
.."jump and two links - every rule the lobby lends (gravity, jump "
.."height, speed) changes which gap a chain can cross."},
noodlebrawl={keep={},
why="Platforms measured against one jump and one air jump, on one line - "
.."gravity, jump height or speed lent by the lobby would change which ledge "
.."a figure can reach and how far a blow carries it."},
swingback={keep={},
why="A closed court measured against one jump and one air jump, a ball on "
.."an exact line - gravity, jump height or speed lent by the lobby would "
.."change which ball a player can reach, and a bounce off the world's "
.."edge is no part of a closed box."},
onoffclimb={keep={},
why="Jumps from step to step at a fixed rise - every rule the lobby "
.."lends (gravity, jump height) changes which steps can be reached."},
vaultline={keep={},
why="Every gap on the course is measured against the plain jump and "
.."the round's own moves - a rule the lobby lends (gravity, jump "
.."height) would change which pads can be reached."},
lakitu={keep={},
why="Jumps up into a cloud at a fixed height - every rule the lobby "
.."lends (gravity, jump height) changes who can reach it."},
flyguy={keep={},
why="The bounce is the engine's double and triple jump - every rule "
.."the lobby lends (gravity, jump height) changes how high it "
.."throws you and which Fly Guys you can reach."},
megarampage={keep={},
why="A chase on a flat floor - every rule the lobby lends (speed, "
.."jumps, the size of a player) changes who the giant can reach."},

bank={keep={},
why="The vault is one object in one room and a coin only counts once "
.."it is carried home, so the errand is a measured walk. A runner "
.."who crosses the room off its own edge at half again their speed "
.."is walking a shorter errand than anybody else."},
bossrush={keep={},
why="Every runner is alone in their own copy of their own boss "
.."arena, so nothing the lobby says about two players touching can "
.."reach this round. The one thing that could is a bounce off the "
.."arena's edge mid-fight, which is the difference between a boss "
.."beaten and a boss outrun."},

shooter={keep={},
why="A death has to be a death rather than a float, so the round "
.."holds Bubble on death off and gives it back at the end. "
.."Everything else the lobby is playing under is left alone."},
bounty={keep={},
why="Deathmatch's reason, and one more: a death has to be a death "
.."rather than a float, so Bubble on death is held off, and the "
.."water does not mend the meter, because a pool is not a place "
.."to wait out a fight over a tag. Both are given back at the end."},
coinrush={keep={},
why="Collection over the one room the rain is pinned to. A player "
.."who can cross it by bouncing off the world's edge is collecting "
.."faster than anybody who runs, and a shower nobody can outrun is "
.."the only thing this round has to be fair about."},
crown={keep={},
why="The crown is taken with a fist and kept by staying out of "
.."reach. Both halves of that are measured in how far a hit throws "
.."and where the floor stops, so both belong to the round rather "
.."than to the session's settings."},
football={keep={},
why="The ball is the only thing anybody touches, and every rule the "
.."lobby lends changes how far somebody runs or jumps at it - "
.."CTF's and Domination's answer about the same two-sided shape."},
turbosoccer={keep={},
why="The car is the player: every lobby rule about how far a Mario "
.."runs, jumps or falls is a rule about a body that does not move "
.."in this round, and none of them may change the car's physics."},

breakthrough={keep={},
why="The car is the player: every lobby rule about how far a Mario "
.."runs, jumps or falls is a rule about a body that does not move "
.."in this round, and none of them may change the car's physics."},
rimrush={keep={},
why="The car is the player: every lobby rule about how far a Mario "
.."runs, jumps or falls is a rule about a body that does not move "
.."in this round, and none of them may change the car's physics."},
shellpuck={keep={},
why="The car is the player: every lobby rule about how far a Mario "
.."runs, jumps or falls is a rule about a body that does not move "
.."in this round, and none of them may change the car's physics."},
tennis={keep={},
why="The run on court is the round's own movement (its speed, the "
.."charge's walk, the sprint) and the ball's flight is its own; a "
.."lobby dial changes nothing a player is judged on."},
golf={keep={},
why="The course was laid for a Mario's own walk between shots, and "
.."the ball's flight is the round's own; a lobby dial changes "
.."nothing a golfer is judged on, and none is kept."},
icehockey={keep={},
why="The skate is the round's own movement (its push, its glide and "
.."its top speed): a lobby's speed, jump or gravity dial would be a "
.."rule about a walk nobody makes on the ice."},
fastbreak={keep={},
why="The court was sized for a Mario's own run and jump: the rim at "
.."300 is a running jump's reach, so a lobby's speed, jump or "
.."gravity dial would make every dunk and every block another game."},
dodgeball={keep={},
why="The round stands every player on their own half and holds them "
.."inside its lines; a lobby's speed, jump or gravity dial would "
.."change the throws and the dodges the court was sized for."},
volleyball={keep={},
why="The ball is the only thing anybody touches, and every rule the "
.."lobby lends changes how high somebody jumps at it - Football's "
.."answer about the same two-sided shape."},
beaconwar={keep={},
why="A brawl over the void: how far a hit throws is the round itself (the "
.."room lends heavy knockback), so a lobby's knockback, speed or jump "
.."dial would decide who falls - not the fight."},
ctf={keep={},
why="Two bases and a carry between them, defended by standing in the "
.."way. A flag runner who leaves the world and is turned back into "
.."it has taken a route no defender can stand on."},
railhaul={keep={},
why="The cart moves for whoever stands at it. Everything the lobby "
.."could lend is a way of not standing there, the one thing the "
.."round reads."},
domination={keep={},
why="Three points held by standing on them. Everything the lobby "
.."could lend this round is a way of not being where you are "
.."standing, which is the one thing the scoring reads."},
flood={keep={},
why="The water is a height and climbing above it is the whole round. "
.."A bounce off the world's edge is a way up that no ledge in the "
.."level offers, and the level's ledges are what everybody else is "
.."racing."},
lasttile={keep={},
why="The floor is a stack of tiles taken away one at a time and "
.."everything under it is a fall. This round is about the floor "
.."rather than about the players, so the floor has to be the only "
.."thing in it that decides anybody."},
hexheat={keep={},
why="Seven platforms over a drop, and the whole of the round is "
.."whether you were standing on the right one when the music "
.."stopped. A knockback that shoves somebody off the colour they "
.."reached decides a call that was already answered, and bouncy "
.."bounds under a board that sinks is a way of not falling when "
.."falling is the rule."},
glassbridge={keep={},
why="Two panes over a drop, and the whole of the round is which one "
.."you chose. A knockback that throws somebody off the pane they "
.."chose decides a guess they already made, and bouncy bounds "
.."under the glass is a way of not falling when falling is the rule."},
hideseek={keep={},
why="Hiding is not decided by the edge of the world. This is the one "
.."round played across the whole game rather than inside a "
.."measured level, but the original never offers a way back from "
.."stepping off it either - it uses the game's own death planes, "
.."the way every course does outside a round, and a hider who "
.."finds one is out rather than returned to be walked into."},
hotpotato={keep={},
why="The fuse is the clock and the pass is a distance. A shove that "
.."throws further than the pass reaches turns a hand-off into a "
.."game of catch that nobody can be caught holding."},
koth={keep={},
why="A circle to stand in, and every rule in this matrix is a way of "
.."moving somebody out of a circle they are standing in. There is "
.."nothing left for the lobby to lend that this round would "
.."survive."},
oitc={keep={},
why="A death has to be a death, so Bubble on death is held off "
.."for the round and handed back after it."},
infected={keep={},
why="A death is the turn, so a death has to be a death: Bubble on death "
.."is held off for the round and handed back after it; a zombie's speed and "
.."jump are the round's own."},
gungame={keep={},
why="A kill is the next gun, so a death has to be a death: Bubble "
.."on death is held off for the round and handed back after it."},
fuserush={keep={},
why="A fuse that burns out is a death, so a death has to be a death: "
.."Bubble on death is held off for the round and handed back after it."},
rocketarena={keep={},
why="Death has to be a death, Deathmatch's ruling - the bubble is "
.."held off and handed back."},
blastgrid={keep={},
why="The field is measured in cells against an ordinary run and "
.."jump: a lent speed, jump or gravity changes how far a player "
.."gets out of a cross before it burns."},
shellbattle={keep={},
why="A battle ridden on a shell, with the ride's own speed and jump. "
.."Anything the lobby set about how a body moves, hits or falls "
.."would be a rule the shell does not read or an edge one rider "
.."has over the rest - Turbo Racer's own answer."},
silverfive={keep={},
why="A race of routes over a course's own points. "
.."Every rule the lobby lends changes the run being raced."},
wanted={keep={},
why="A chase across a course's ground. "
.."Nothing the lobby set survives a punch thrown for a point."},
copsandrobbers={keep={},
why="A chase across a course's ground, not its bounds."},
frosttag={keep={},
why="A chase across a course's ground, not its bounds - and a frozen "
.."player stands still, so nothing the lobby lends may move them."},
assassins={keep={},
why="What is this lobby set to fight with - Sumo and Bounty's "
.."question. Nothing the lobby set survives a contract punch."},
greendemon={keep={},
why="Nobody may touch anybody - a shove into a 1-UP would be a "
.."catch somebody else made for you - and the chase is measured "
.."against a vanilla run. Everything flattens to vanilla."},
laststanding={keep={},
why="Three lives, and the lives are spent by being thrown off "
.."something. The dial that decides how far a hit throws is the "
.."dial that decides how many rounds the session gets, which is "
.."not a decision a leftover lobby setting should be making."},
line={keep={},
why="Nobody can touch anybody: the light is the whole hazard, so "
.."none of the three could reach this round today. It flattens "
.."them anyway rather than being excused on those grounds - a mode "
.."that grows a way for players to touch each other next month "
.."would inherit the lobby's dial in silence."},
drumroll={keep={},
why="One log over one arena, and the round writes interactions to "
.."nought itself so that fifteen can stand shoulder to shoulder "
.."along its crest. Bouncy bounds is a way back up that the log "
.."does not offer - the fall past the line under it is the whole of "
.."being out - and knockback is a shove in a round where the only "
.."thing allowed to move anybody is the surface they are standing "
.."on."},
manhunt={keep={},
why="One runs with the whole game and the Hunters are held fifteen "
.."seconds or more behind. Nothing in the chase is measured off the "
.."edge of the world: the game's own death planes take a Runner who "
.."steps off it, and the game's own respawn brings them back."},
turncoat={keep={},
why="A house game played on the house's own rules: every rule the "
.."lobby lends would be one more thing a traitor could use."},
plunge={keep={},
why="The fall runs on the round's own action at its own speed and drift (of_gm_plunge.lua): "
.."a borrowed speed, jump or gravity rule would change every shaft's timing."},
skyrally={keep={},
why="The flight runs on the round's own action at the planes' own speed (of_gm_skyrally.lua): "
.."a borrowed speed, jump or gravity rule would change nothing or make one flier faster."},
skytumble={keep={},
why="The orb rolls by its own physics (of_glassorb.lua): a borrowed speed, jump or "
.."gravity rule would move nothing - or move the character out of the orb."},
downhill={keep={},
why="Tricks are the score and air is what they are made of: a borrowed "
.."jump, speed or gravity rule would be a trick nobody else can land."},
shellrace={keep={},
why="A race ridden on a shell, with its own speed rules - coins, "
.."boosts and items. A ride that gains half again its speed off the "
.."world's edge is a time nobody else on the track can answer, and "
.."the fighting rule is never borrowed here in the first place."},
wallrush={keep={},
why="Every gap, wall and slot is sized to Mario's own jumps at the "
.."belt's speed: a lobby's speed, jump or gravity dial would make "
.."a gap a step or a slot out of reach."},
booksquirm={keep={},
why="A floor four cells across with a row of blocks coming down on "
.."it. Anything that changes how far a step goes changes which "
.."cell is reachable, and the fighting rule is never borrowed "
.."here in the first place."},
spots={keep={},
why="One circle too few when the music stops. Being pushed out of "
.."the circle you reached first is the single thing this round "
.."must never let a leftover lobby setting decide."},
knockout={keep={},
why="Every one of the three is written by this mode's own `setup`, "
.."which runs after the flattening and wins: fighting on, the "
.."game's own normal knockback because the percentage curve is "
.."multiplied onto it, and bubbling off because a bubbled player "
.."has not left the stage and a stock round would never end. "
.."Keeping any of the lobby's would be keeping a number this "
.."mode's whole curve is measured against."},
sumo={keep={},
why="The ring is the mode and outside it is out. Every rule in this "
.."matrix is a way of leaving a ring, which is why this round "
.."takes all three at the game's own numbers and keeps none of the "
.."session's."},
horde={keep={},
why="A co-op round against the horde with the shooters' health: "
.."nobody can hurt a team-mate, so the lobby's fighting rules have "
.."nothing to do here."},

balloonbrawl={keep={},
why="A stomp is judged against a balloon's height: a lobby's jump "
.."or gravity dial would decide who can reach a chain, and its "
.."speed who can catch one. All of them are given back at the end."},
orbfeast={keep={},
why="The round rolls its own action at a speed set by the orb's mass, "
.."and interactions are off: a lobby's speed, jump or gravity dial "
.."would change a chase the masses were sized against."},
coilclash={keep={},
why="The round slithers its own action at its own speed and turn "
.."rate, and interactions are off: a lobby's speed, jump or gravity "
.."dial would change a chase the coils were sized against."},
patchwork={keep={},
why="The round rides its own action at its own speed and turn rate "
.."over squares sized to them, and interactions are off: a lobby's "
.."speed, jump or gravity dial would change every loop's reach."},
teeter={keep={},
why="A builder stands on the round's own cloud and only steers a "
.."brick: no speed, jump or gravity dial reaches anything the "
.."round measures."},
swarmblaster={keep={},
why="The round runs its own action at its own speeds, dash and "
.."fire rate, and interactions are off: a lobby's dial would change "
.."a stand the waves were sized against."},
neonwake={keep={},
why="The round rides its own board actions at its own speeds, and "
.."interactions are off: a lobby's speed, jump or gravity dial would "
.."change a ride the turns and the walls were sized against."},
bumperballs={keep={},
why="The round declares its own interactions - solid bodies that "
.."cannot damage - and that is the whole feel of it, so a "
.."lobby's dial has nothing left to lend. The knockback dial is "
.."the one that would decide the mode outright: every knock here "
.."is meant to be your own weight, and a session left at silly "
.."turns the first touch of the round into the sea."},
bombxing={keep={},
why="Staying out of a blast is running, and a chaser's speed is set "
.."as a share of an ordinary run. Every rule the lobby lends "
.."changes the run the Bob-ombs were measured against."},
blizzard={keep={},
why="Dodging is running and jumping on a slick floor, and every rule "
.."the lobby lends changes one of the two - a speed, a jump, a "
.."gravity. The throws are aimed at where a normal runner will be, "
.."so the round's own feet are part of the aim."},
bombsaway={keep={},
why="Nobody can touch anybody - the round writes interactions to "
.."none - so two of the three could not reach it today. It "
.."flattens all three anyway, for Red Light, Green Light's reason: "
.."a mode that grows a way for players to touch each other next "
.."month would inherit the session's dial in silence. The bounce "
.."is live now, and it is a way back onto an island whose shore is "
.."the whole round."},
deflect={keep={},
why="One open floor and one flame on it. A bounce off the world's "
.."edge is a way off the floor the flame cannot follow, and the "
.."other two cannot reach a round that writes interactions to "
.."none - flattened rather than excused, for Shell Shower's reason."},
chompfever={keep={},
why="A platform over lava with a hazard loose on it, and the "
.."platform narrows all round. A bounce off the world's edge is a "
.."way back onto a floor that is being taken away, which is the "
.."one thing this round is about; the other two cannot reach a "
.."round that writes interactions to none, and are flattened "
.."rather than excused on those grounds."},
lavaleave={keep={},
why="The rock is the floor and the fireballs are the round, and "
.."neither is decided by the edge of the world. A player put back "
.."into the level by the lobby's bouncy bounds has taken a route "
.."off the plateau that the plateau does not offer - and the other "
.."two are flattened for Shell Shower's reason rather than excused "
.."because nothing can reach them today."},

hotrope={keep={},
why="One still floor with one hazard turning over it, and the "
.."hazard is answered by a jump. A bounce off the world's edge is "
.."a way back onto a floor whose edge is half the loss, and any "
.."dial that touches jump height would decide the round outright - "
.."the height of a jump is the whole of the skill here, which is "
.."the original's own one button. The third cannot reach a round "
.."that writes interactions to none, and is flattened for Bombs "
.."Away's reason rather than excused."},

blast={keep={},
why="The round is standing on a switch in a row: a bounce or a "
.."knock would move somebody off the switch they chose or onto "
.."one they did not, so all three are flattened - Red Light, Green "
.."Light's argument, and since package E gave the round a body it "
.."is the reason rather than a precaution."},
camohunt={keep={},
why="A block drives on its own and is painted to match the walls; "
.."every lobby rule about how a Mario moves or bounces changes "
.."nothing a hider needs and only hands a seeker a way to cross "
.."the level faster than the hunt was set for."},
prophunt={keep={},

why="This is one course at a time, a measured place rather than the "
.."whole game, and a prop bounced back into the level has moved - "
.."which is the one thing a prop must not do."},

hideballoon={keep={},
why="Hiding and hunting are both a walk across the course's own "
.."ground, not a physics puzzle - nothing the lobby could lend "
.."this round changes where a balloon is or how close somebody "
.."has walked to it."},
sardines={keep={},
why="A find is a touch, not a race across the world's edge, and "
.."the whole castle is already the round's own arena - nothing "
.."the lobby could lend changes what standing next to somebody "
.."means."},
}

function modes.round_rules(key)
if type(key)~="string"then return nil end
return modes.ROUND_RULES[key]
end

function modes.keeps_rule(modeKey,ruleKey)
local row=modes.round_rules(modeKey)
if row==nil or type(row.keep)~="table"then return false end
for _,kept in ipairs(row.keep)do
if kept==ruleKey then return true end
end
return false
end

function modes.kept_rules(modeKey)
local out={}
for _,ruleKey in ipairs(modes.ROUND_RULE_KEYS)do
if modes.keeps_rule(modeKey,ruleKey)then table.insert(out,ruleKey)end
end
return out
end

function modes.kept_rules_line(modeKey)
local kept=modes.kept_rules(modeKey)
if#kept==0 then
return OF.lang.t("The lobby's own settings are set aside for this round")
end
local names={}
for _,ruleKey in ipairs(kept)do

local entry=OF.util.asks(OF.rules,"find")and OF.rules.find(ruleKey)
table.insert(names,OF.lang.t(
type(entry)=="table"and entry.name or ruleKey))
end
return OF.lang.fill("The lobby keeps: @",table.concat(names,", "))
end

local ROOM_HOLDER="round"
local roomRulesHeld=nil
local roomSweepWas=nil

function modes.room_wants(mode)
local out={rules={},sweep={}}
local room=type(mode)=="table"and mode.room or nil
if type(room)~="table"then return out end

if type(room.rules)=="table"and OF.util.asks(OF.rules,"find")then
for _,entry in ipairs(OF.rules.LIST or{})do
local value=room.rules[entry.key]
if value~=nil then
table.insert(out.rules,{key=entry.key,value=value})
end
end
end

if type(room.sweep)=="table"and OF.arena~=nil then
local asked={}
for _,key in ipairs(room.sweep)do asked[key]=true end
for _,option in ipairs(OF.arena.OPTIONS or{})do
if asked[option.key]then table.insert(out.sweep,option.key)end
end
end

return out
end

function modes.room_unknown()
local bad={}
for _,mode in ipairs(modes.LIST or{})do
local room=type(mode.room)=="table"and mode.room or nil
if room~=nil then
for key in pairs(type(room.rules)=="table"and room.rules or{})do
local entry=OF.util.asks(OF.rules,"find")and OF.rules.find(key)
if type(entry)~="table"then
table.insert(bad,mode.key..".rules."..tostring(key))
end
end
for _,key in ipairs(type(room.sweep)=="table"and room.sweep or{})do
local known=OF.arena~=nil and OF.arena.OPTION_BY_KEY or{}
if known[key]==nil then
table.insert(bad,mode.key..".sweep."..tostring(key))
end
end
end
end
table.sort(bad)
return bad
end

function modes.take_the_room(mode)
if not OF.util.is_host()then return false end

local wants=modes.room_wants(mode)
if#wants.rules==0 and#wants.sweep==0 then return false end

if#wants.rules>0 and OF.util.asks(OF.rules,"lend_many")then
roomRulesHeld={}
for _,want in ipairs(wants.rules)do
table.insert(roomRulesHeld,want.key)
end
OF.util.report(OF.rules.lend_many(wants.rules,ROOM_HOLDER))
end

if#wants.sweep>0 and OF.util.asks(OF.arena,"arm")then

local armed=OF.arena.armed_set()
roomSweepWas={
clear=gGlobalSyncTable.ofArenaClear==true,
place=gGlobalSyncTable.ofArenaPlace or"",
keys={},
}
local asked={}
for _,key in ipairs(wants.sweep)do asked[key]=true end
local wanted,grew={},false
for _,option in ipairs(OF.arena.OPTIONS)do
local on=armed[option.key]==true
if on then roomSweepWas.keys[option.key]=true end
if on or asked[option.key]then
table.insert(wanted,option.key)
if not on then grew=true end
end
end

if grew then
OF.arena.arm(true,wanted,roomSweepWas.place)
end
end

return true
end

function modes.hand_the_room_back()
if not OF.util.is_host()then return false end

local gave=false

if roomRulesHeld~=nil then
local held=roomRulesHeld

roomRulesHeld=nil
if OF.util.asks(OF.rules,"give_back")then
for _,key in ipairs(held)do
OF.util.report(OF.rules.give_back(key,ROOM_HOLDER))
end
end
gave=true
end

if roomSweepWas~=nil then
local was=roomSweepWas
roomSweepWas=nil
if OF.util.asks(OF.arena,"arm")then
local armed=OF.arena.armed_set()
local wanted,moved={},false
for _,option in ipairs(OF.arena.OPTIONS)do
local back=was.keys[option.key]==true
if back then table.insert(wanted,option.key)end
if back~=(armed[option.key]==true)then moved=true end
end
if moved or(gGlobalSyncTable.ofArenaClear==true)~=was.clear then
OF.arena.arm(was.clear,wanted,was.place)
end
end
gave=true
end

return gave
end

function modes.refuses_shell_rides(localIndex)
if not modes.is_running()then return false end
local mode=modes.current()
if mode==nil or mode.shellRides==true then return false end
return OF.groups.plays(localIndex or 0)
end

hook_event(HOOK_ALLOW_INTERACT,function(m,_,interactType)
if m==nil or m.playerIndex~=0 then return end
if interactType~=INTERACT_KOOPA_SHELL then return end
if modes.refuses_shell_rides(0)then return false end
end,{group="MODE"})

function modes.is_vanilla_shell_ride(action)
if action==nil then return false end
return(ACT_RIDING_SHELL_GROUND~=nil and action==ACT_RIDING_SHELL_GROUND)
or(ACT_RIDING_SHELL_JUMP~=nil and action==ACT_RIDING_SHELL_JUMP)
or(ACT_RIDING_SHELL_FALL~=nil and action==ACT_RIDING_SHELL_FALL)
end

function modes.dismount_refused_shell(m)
if m==nil or m.playerIndex~=0 then return false end
if not modes.is_vanilla_shell_ride(m.action)then return false end
if not modes.refuses_shell_rides(0)then return false end
if type(mario_stop_riding_object)=="function"then
mario_stop_riding_object(m)
end
set_mario_action(m,ACT_FREEFALL,0)
return true
end

function modes.refuses_player_solidity()
if not modes.is_running()then return false end
if OF.groups~=nil and type(OF.groups.round_here)=="function"and not OF.groups.round_here()then return false end
local mode=modes.current()

return mode~=nil and mode.bonking~=true
end

function modes.sides_pass_through(a,b)
if a==nil or b==nil or a==b then return false end
if not modes.is_running()then return false end
local mode=modes.current()
if mode==nil or mode.solidAcrossSides~=true then return false end

if modes.is_out(a)or modes.is_out(b)then return true end
local roleA=modes.role(a)
return roleA~=""and roleA==modes.role(b)
end

do
local function player_of_object(o)
if o==nil then return nil end
for _,entry in ipairs(OF.util.connected_players())do
local other=gMarioStates[entry.localIndex]
if other~=nil and other.marioObj~=nil and other.marioObj==o then
return entry.localIndex
end
end
return nil
end

hook_event(HOOK_ALLOW_INTERACT,function(m,o,interactType)
if m==nil or interactType~=INTERACT_PLAYER then return end

if modes.sides_pass_through(m.playerIndex,player_of_object(o))then return false end
if m.playerIndex~=0 then return end
if modes.refuses_player_solidity()then return false end

if not modes.is_running()or not modes.refuses_latecomers()then return end
if modes.left_out_of_this_round(0)then return false end
if modes.left_out_of_this_round(player_of_object(o))then return false end
end,{group="MODE"})
end

modes.tokens=modes.tokens or{}

modes.tokenModel=modes.tokenModel or{}
modes.tokenBorn=modes.tokenBorn or{}

local function token_node_key(o)
local h=o.header
local g=h~=nil and h.gfx or nil
local c=g~=nil and g.sharedChild or nil
if c==nil then return nil end
return c._pointer
end

function modes.show_token(name,model,at,spin,behaviour,animate)
if name==nil or at==nil then return nil end

local m=gMarioStates[0]
if m==nil or m.marioObj==nil then return nil end

if modes.state()~=modes.OFF and not modes.hears_round()then
modes.hide_token(name)
return nil
end

local token=modes.tokens[name]

if token~=nil and token.activeFlags~=0 and model~=nil then
local seen=modes.tokenModel[name]
local node=token_node_key(token)
if seen==nil or seen.model~=model or seen.node~=node then
if OF.util.optional("obj_has_model_extended",1,token,model)==0 then
OF.slots.set_model(token,model)
node=token_node_key(token)
end
modes.tokenModel[name]={model=model,node=node}
end
end

if(token==nil or token.activeFlags==0)and type(model)~="number"then
return nil
end
if token==nil or token.activeFlags==0 then
token=OF.slots.spawn_non_sync(
behaviour or id_bhvStaticObject,model,
at.x,at.y,at.z,nil)
modes.tokens[name]=token
modes.tokenModel[name]=nil

modes.tokenBorn[name]=token~=nil and model or nil

if token~=nil then
token.oFaceAnglePitch=0
token.oFaceAngleYaw=0
token.oFaceAngleRoll=0
end
end
if token==nil then return nil end

token.oPosX,token.oPosY,token.oPosZ=at.x,at.y,at.z

if spin~=nil then
token.oFaceAngleYaw=(token.oFaceAngleYaw or 0)+spin
end
if animate then
if not OF.util.has_flag(token.header.gfx.node.flags or 0,GRAPH_RENDER_BILLBOARD)then
OF.util.optional("obj_set_billboard",nil,token)
end
token.oAnimState=((token.oAnimState or 0)+1)%0x10000
end
return token
end

function modes.hide_token(name)
local token=modes.tokens[name]
if token==nil then return false end
if token.activeFlags~=nil then token.activeFlags=0 end
modes.tokens[name]=nil
modes.tokenFree[name]=nil
return true
end

hook_event(HOOK_ON_LEVEL_INIT,function()

if modes.iso_settle_soon~=nil then modes.iso_settle_soon(30,false)end
if modes.tokens==nil then return end
for name in pairs(modes.tokens)do modes.tokens[name]=nil end
end)

OF.areaForgets=OF.areaForgets or{}
OF.areaForgets["round tokens"]=function()
if modes.tokens==nil then return end
for name in pairs(modes.tokens)do modes.tokens[name]=nil end
end

function modes.drop_tokens()
local any=false
for name in pairs(modes.tokens)do
if modes.hide_token(name)then any=true end
end
return any
end

function modes.here_place(localIndex)
local index=localIndex or 0

local centre=index==0 and modes.musterCentre or nil
if index==0 and modes.is_running()then

local opening=modes.opening()
if opening~=nil and opening.gather and not opening.sides
and not modes.side_homes_on()then

local anchor=modes.round_anchor()or 0
local anchorGlobal=gNetworkPlayers[anchor]~=nil and gNetworkPlayers[anchor].globalIndex or nil
local am,anp=anchor~=nil and gMarioStates[anchor]or nil,anchor~=nil and gNetworkPlayers[anchor]or nil

if centre~=nil and centre.round==OF.packet_round()and centre.anchor==anchorGlobal
and anp~=nil and centre.level==anp.currLevelNum and centre.area==anp.currAreaIndex then

elseif am~=nil and am.pos~=nil and anp~=nil and anp.currAreaSyncValid~=false then
centre=modes.muster_centre(am.pos.x,am.pos.y,am.pos.z,anp.currLevelNum,anp.currAreaIndex,
anchorGlobal)
else
centre=nil
end
end
end
if centre~=nil and centre.onRing and centre.round==OF.packet_round()and modes.is_running()then
return{x=centre.x,y=centre.y,z=centre.z,level=centre.level,area=centre.area}
end
if index==0 then
local anchor=modes.round_anchor()
if anchor~=nil then index=anchor end
end
local m=gMarioStates[index]
local np=gNetworkPlayers[index]
if m==nil or np==nil or m.pos==nil then return nil end
return{
x=m.pos.x,y=m.pos.y,z=m.pos.z,
level=np.currLevelNum,area=np.currAreaIndex,
}
end

function modes.in_my_room(localIndex)
local index=modes.round_anchor()or 0
local here=gNetworkPlayers[index]
if here==nil then return false end
local np=gNetworkPlayers[localIndex or 0]
if np==nil then return false end
return np.currLevelNum==here.currLevelNum and np.currAreaIndex==here.currAreaIndex
end

function modes.round_anchor()
if not OF.util.is_host()then return nil end

if modes.inAnchorView then return nil end
if modes.state()==modes.OFF then
local starting=modes.startingLead
if starting~=nil and starting~=0 then return starting end
return nil
end
local lead=OF.util.asks(OF.net,"round_lead")and OF.net.round_lead()or nil
if lead~=nil and OF.groups.plays(lead)then
if lead==0 then return nil end
return lead
end
if OF.groups.plays(0)then return nil end
local best,bestGlobal=nil,nil
for i=1,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
if np~=nil and np.connected and OF.groups.plays(i)then
if bestGlobal==nil or np.globalIndex<bestGlobal then
best,bestGlobal=i,np.globalIndex
end
end
end
return best
end

do
modes.CAM_WALLS_HOLDER="gamemodes-walls"
local camWallsLent=false

function modes.settle_cam_walls()
local want=modes.state()~=modes.OFF and not OF.groups.affects(0)
if want==camWallsLent then return false end
local util=OF.util
if want then
util.lend_setting("cam.collision",modes.CAM_WALLS_HOLDER,
"camera_config_is_collision_enabled","camera_config_enable_collisions",true)
util.lend_setting("cam.romhackCollision",modes.CAM_WALLS_HOLDER,
"camera_romhack_get_collisions","camera_romhack_set_collisions",1)
else
util.return_setting("cam.collision",modes.CAM_WALLS_HOLDER)
util.return_setting("cam.romhackCollision",modes.CAM_WALLS_HOLDER)
end
camWallsLent=want
return true
end
end

modes.PACKET_TAG="gmtag"
function modes.hand_tag(aLocal,vLocal)
local mode=modes.current()
if mode==nil or type(mode.on_tag)~="function"then return false end
if modes.state()~=modes.ACTIVE then return false end
if aLocal==nil or vLocal==nil or aLocal==vLocal then return false end
local ok=pcall(mode.on_tag,aLocal,vLocal)
return ok
end

function modes.on_pvp_attack(attacker,victim)
if attacker==nil or victim==nil then return false end

if victim.playerIndex==0 and attacker.playerIndex~=nil
and attacker.playerIndex~=0 and modes.state()==modes.ACTIVE then
modes.note_engine_hit(attacker.playerIndex)
end
local mode=modes.current()
if mode==nil or type(mode.on_tag)~="function"then return false end
if modes.state()~=modes.ACTIVE then return false end
local a,v=attacker.playerIndex,victim.playerIndex
if a==nil or v==nil or a==v then return false end

if a~=0 and v~=0 then return false end
if OF.util.is_host()then
modes.tagStamp=modes.since_start()
local handed=modes.hand_tag(a,v)
modes.tagStamp=nil
return handed
end
local na,nv=gNetworkPlayers[a],gNetworkPlayers[v]
if na==nil or nv==nil then return false end

return OF.util.send_to_host(OF.packet_stamp({
ofp=modes.PACKET_TAG,a=na.globalIndex,v=nv.globalIndex,t=modes.since_start()}))==true
end

function modes.tag_stamp()
return modes.tagStamp
end

modes.PACKET_CLAIM="gmclaim"
modes.PACKET_CLAIM_ACK="gmclack"
modes.CLAIM_RESEND=20
modes.CLAIM_TRIES=4
modes.claimsOut={}
modes.claimSeq=0
modes.claimsJudged={}

modes.NEAR="near"
modes.NEAR_EVERY=10
modes.NEAR_FRESH=20
modes.NEAR_SLACK=2.5
modes.nearAt={}
modes.nearSaidAt=nil

function modes.say_near()
if OF.util.is_host()then return false end
local now=get_global_timer~=nil and get_global_timer()or 0
if modes.nearSaidAt~=nil and now-modes.nearSaidAt<modes.NEAR_EVERY then return false end
modes.nearSaidAt=now
return modes.claim(modes.NEAR)
end

function modes.near_fresh(localIndex)
local at=modes.nearAt[localIndex]
if at==nil or localIndex==0 then return false end
local now=get_global_timer~=nil and get_global_timer()or 0
return now-at<=modes.NEAR_FRESH
end

function modes.reach_for(localIndex,reach)
if modes.near_fresh(localIndex)then return reach*modes.NEAR_SLACK end
return reach
end

function modes.claim(what)
if type(what)~="string"or what==""then return false end
local mode=modes.current()
if mode==nil or(type(mode.on_claim)~="function"and what~=modes.NEAR)then return false end
if modes.state()~=modes.ACTIVE then return false end
if OF.util.is_host()then
local ok,said=pcall(mode.on_claim,0,what)
return ok and said==true
end
local me=gNetworkPlayers[0]
if me==nil then return false end

if what==modes.NEAR then
return OF.util.send_to_host(OF.packet_stamp({ofp=modes.PACKET_CLAIM,
g=me.globalIndex,w=what}))==true
end
modes.claimSeq=modes.claimSeq+1
local data=OF.packet_stamp({ofp=modes.PACKET_CLAIM,g=me.globalIndex,
w=what,n=modes.claimSeq})
modes.claimsOut[modes.claimSeq]={data=data,wait=0,tries=1}
return OF.util.send_to_host(data)==true
end

function modes.claim_frame()
local sent=0
if next(modes.claimsOut)==nil then return 0 end
if OF.util.is_host()or modes.state()~=modes.ACTIVE then
modes.claimsOut={}
return 0
end
local hostLocal=OF.util.local_from_global(0)
local np=hostLocal~=nil and gNetworkPlayers[hostLocal]or nil
local gap=math.max(modes.CLAIM_RESEND,
math.ceil((np~=nil and tonumber(np.ping)or 0)/1000*30*1.5))
for n,out in pairs(modes.claimsOut)do
if out.data.r~=OF.packet_round()then
modes.claimsOut[n]=nil
else
out.wait=out.wait+1
if out.wait>=gap then
if out.tries>=modes.CLAIM_TRIES then
modes.claimsOut[n]=nil
else
out.wait,out.tries=0,out.tries+1
OF.util.send_to_host(out.data)
sent=sent+1
end
end
end
end
return sent
end

function modes.receive_claim_ack(data)
if not OF.util.from_host(data)then return false end
local n=tonumber(data.n)
if n==nil or modes.claimsOut[n]==nil then return false end
modes.claimsOut[n]=nil
return true
end

function modes.forget_claims()
modes.claimsOut={}
modes.claimsJudged={}
modes.nearAt={}
end

function modes.receive_claim(data,sender)
if type(data)~="table"or data.ofp~=modes.PACKET_CLAIM then return false end
if not OF.util.is_host()then return false end
local li=sender
if type(li)~="number"or li<=0 or type(data.w)~="string"then return false end
local n=tonumber(data.n)
local judged=modes.claimsJudged[li]
if n~=nil and judged~=nil and judged[n]~=nil then
OF.util.send_to_player(li,{ofp=modes.PACKET_CLAIM_ACK,n=n})
return judged[n]
end
local mode=modes.current()
if modes.state()~=modes.ACTIVE or mode==nil then return false end

local info={n=n,stale=false}
if n~=nil and judged~=nil and type(judged.top)=="number"and n<judged.top then info.stale=true end
local ok,said=true,true
if data.w==modes.NEAR then
modes.nearAt[li]=get_global_timer~=nil and get_global_timer()or 0
elseif type(mode.on_claim)=="function"then
ok,said=pcall(mode.on_claim,li,data.w,info)
else
return false
end
local answer=ok and said==true
if n~=nil then
if judged==nil then
judged={}
modes.claimsJudged[li]=judged
end
if type(judged.top)~="number"or n>judged.top then judged.top=n end
judged[n]=answer
OF.util.send_to_player(li,{ofp=modes.PACKET_CLAIM_ACK,n=n})
end
return answer
end

modes.TAG_FAR=2000
function modes.tag_plausible(aLocal,vLocal)
local na,nv=gNetworkPlayers[aLocal],gNetworkPlayers[vLocal]
if na==nil or nv==nil or not na.connected or not nv.connected then return false end
if na.currLevelNum~=nv.currLevelNum or na.currAreaIndex~=nv.currAreaIndex
or na.currActNum~=nv.currActNum then
return false
end
local d=modes.distance(aLocal,vLocal)
return d==nil or d<=modes.TAG_FAR
end

function modes.receive_tag(data,sender)
if type(data)~="table"or data.ofp~=modes.PACKET_TAG then return false end
if not OF.util.is_host()then return false end
local a=OF.util.local_from_global(tonumber(data.a)or-1)
local v=OF.util.local_from_global(tonumber(data.v)or-1)
if a==nil or v==nil then return false end
if type(sender)~="number"or(sender~=a and sender~=v)then return false end
if sender==a and not modes.tag_plausible(a,v)then return false end
local stamp=tonumber(data.t)
modes.tagStamp=(stamp~=nil and OF.finite(stamp))and stamp or nil
local handed=modes.hand_tag(a,v)
modes.tagStamp=nil
return handed
end

hook_event(HOOK_ON_PVP_ATTACK,function(attacker,victim)
modes.on_pvp_attack(attacker,victim)
end,{group="MODE"})

modes.CONTACT_REACH=150
modes.CONTACT_EVERY=15
do
local contactSaidAt={}
function modes.forget_contact_tags()
contactSaidAt={}
end
function modes.contact_tags()
local mode=modes.current()
if mode==nil or type(mode.on_tag)~="function"then return 0 end
if modes.state()~=modes.ACTIVE then return 0 end
if not OF.util.can_play(0)then return 0 end
local reach=tonumber(mode.tagReach)or modes.CONTACT_REACH
local now=get_global_timer~=nil and get_global_timer()or 0
local told=0
for i=1,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
if np~=nil and np.connected and modes.tag_kind(gMarioStates[i])=="contact"
and modes.tag_lands(i,0,reach)
and(contactSaidAt[i]==nil or now-contactSaidAt[i]>=modes.CONTACT_EVERY)then
contactSaidAt[i]=now
if OF.util.is_host()then
modes.hand_tag(i,0)
else
local me=gNetworkPlayers[0]
OF.util.send_to_host(OF.packet_stamp({ofp=modes.PACKET_TAG,
a=np.globalIndex,v=me.globalIndex}))
end
told=told+1
end
end
return told
end
end

modes.RING_FREE={sumo=true,bumperballs=true,koth=true}
modes.RING_WALLED={chompfever=true,bombxing=true,bombsaway=true,
hotrope=true,lavaleave=true}

modes.RING_WALL_INSET=5

modes.quickDoors=true
modes.quickDoorCuts=0
modes.QUICK_WARP_AT=16
modes.STAR_DOOR_WALK=15
modes.DOOR_THROUGH=200
modes.STAR_THROUGH=100
modes.KEY_NEAR=300
modes.KEY_ON_FRAMES=3
modes.keyCutLeft=0

function modes.quick_doors_here()
if not modes.quickDoors or modes.state()~=modes.ACTIVE then return false end

return OF.groups.has_list(OF.groups.MODE)and OF.groups.mine()==OF.groups.MODE
end

do
local WARP_FLAG=4

local function past(m,door,yaw)
return(m.pos.x-door.oPosX)*sins(yaw)+(m.pos.z-door.oPosZ)*coss(yaw)
end

local function hand_back(m,yaw)
m.faceAngle.y=yaw
set_mario_action(m,ACT_IDLE,0)
modes.quickDoorCuts=modes.quickDoorCuts+1
return true
end

function modes.put_keys_away()
if id_bhvBowserKeyUnlockDoor==nil or obj_get_first_with_behavior_id==nil then return 0 end
local gone=0
local key=obj_get_first_with_behavior_id(id_bhvBowserKeyUnlockDoor)
while key~=nil do
local nextKey=obj_get_next_with_same_behavior_id(key)
local held=false
for i=0,MAX_PLAYERS-1 do
local other=gMarioStates[i]
if other~=nil and other.pos~=nil and other.action==ACT_UNLOCKING_KEY_DOOR then
local dx,dz=other.pos.x-key.oPosX,other.pos.z-key.oPosZ
if dx*dx+dz*dz<modes.KEY_NEAR*modes.KEY_NEAR then held=true end
end
end
if not held then
obj_mark_for_deletion(key)
gone=gone+1
end
key=nextKey
end
return gone
end

function modes.quick_door(m)
if m==nil or m.playerIndex~=0 or m.pos==nil then return false end
if not modes.quick_doors_here()then return false end
local action,timer=m.action,m.actionTimer or 0
local door=m.usedObj

if modes.keyCutLeft>0 then
modes.keyCutLeft=modes.keyCutLeft-1
if(action==ACT_WALKING or action==ACT_DECELERATING)and door~=nil
and type(door.oPosX)=="number"and OF.util.has_flag(door.oInteractType,INTERACT_WARP_DOOR)then
modes.keyCutLeft=0
local turn=((door.oMoveAngleYaw or 0)
-atan2s(door.oPosZ-m.pos.z,door.oPosX-m.pos.x))%0x10000
local arg=(turn<=0x4000 or turn>=0xC000)and 1 or 2
m.interactObj=door
set_mario_action(m,arg==1 and ACT_PULLING_DOOR or ACT_PUSHING_DOOR,arg+WARP_FLAG)
modes.quickDoorCuts=modes.quickDoorCuts+1
return true
end
end
if ACT_WARP_DOOR_SPAWN~=nil and action==ACT_WARP_DOOR_SPAWN then
if(m.actionState or 0)<1 then return false end
set_mario_action(m,ACT_IDLE,0)
modes.quickDoorCuts=modes.quickDoorCuts+1
return true
end
if ACT_UNLOCKING_KEY_DOOR~=nil and action==ACT_UNLOCKING_KEY_DOOR then
local gfx=m.marioObj~=nil and m.marioObj.header.gfx or nil
local info=gfx~=nil and gfx.animInfo or nil
local anim=info~=nil and info.curAnim or nil
if timer<1 or anim==nil or(anim.loopEnd or 0)<2 then return false end
if info.animFrame+2>=anim.loopEnd then return false end

info.animFrame=anim.loopEnd-2
info.animFrameAccelAssist=(anim.loopEnd-2)<<16
OF.util.optional("play_sound",nil,SOUND_GENERAL_DOOR_TURN_KEY,gfx.cameraToObject)
modes.keyCutLeft=modes.KEY_ON_FRAMES
modes.quickDoorCuts=modes.quickDoorCuts+1
return true
end
if door==nil or type(door.oPosX)~="number"then return false end
local arg=m.actionArg or 0
if action==ACT_PULLING_DOOR or action==ACT_PUSHING_DOOR then
if(arg&WARP_FLAG)~=0 then
if timer<1 or timer>=modes.QUICK_WARP_AT then return false end
m.actionTimer=modes.QUICK_WARP_AT
modes.quickDoorCuts=modes.quickDoorCuts+1
return true
end

local yaw=(door.oMoveAngleYaw or 0)+((arg&2)~=0 and 0x8000 or 0)
if past(m,door,yaw)<modes.DOOR_THROUGH then return false end
return hand_back(m,yaw)
end
if ACT_ENTERING_STAR_DOOR~=nil and action==ACT_ENTERING_STAR_DOOR then
if timer>=1 and timer<modes.STAR_DOOR_WALK then
m.actionTimer=modes.STAR_DOOR_WALK
modes.quickDoorCuts=modes.quickDoorCuts+1
return true
end
local yaw=(door.oMoveAngleYaw or 0)+((arg&2)~=0 and 0x8000 or 0)
if timer<modes.STAR_DOOR_WALK or past(m,door,yaw)<modes.STAR_THROUGH then return false end
return hand_back(m,yaw)
end
return false
end
end

modes.KEY_SWEEP_AFTER=150
modes.keySweepLeft=0
function modes.walk_on_from_door(m)
local cut=modes.quick_door(m)
if m~=nil and m.playerIndex==0 and modes.quick_doors_here()then
if ACT_UNLOCKING_KEY_DOOR~=nil then
for i=0,MAX_PLAYERS-1 do
local other=gMarioStates[i]
if other~=nil and other.action==ACT_UNLOCKING_KEY_DOOR then
modes.keySweepLeft=modes.KEY_SWEEP_AFTER
break
end
end
end
if modes.keySweepLeft>0 then
modes.keySweepLeft=modes.keySweepLeft-1
modes.put_keys_away()
end
end
return cut
end

function modes.arena_ring()
local mode=modes.current()
if mode==nil or modes.RING_FREE[mode.key]then return nil end
if type(mode.arenaRing)=="function"then
local ok,at=pcall(mode.arenaRing)
if ok and type(at)=="table"and type(at.x)=="number"
and type(at.z)=="number"and type(at.r)=="number"then
return at
end
return nil
end
if modes.RING_WALLED[mode.key]and OF.ring~=nil
and type(OF.ring.at)=="function"and type(OF.ring.radius)=="function"then
local at=OF.ring.at()
if at==nil then return nil end
at.r=OF.ring.radius()
return at
end
return nil
end

modes.RING_LOOK_WALLED={blizzard=true}
modes.RING_LOOK_EDGE={sumo=true,bumperballs=true}
modes.RING_LOOK_STEP=25
function modes.ring_look_spec()
local state=modes.state()
if state~=modes.ACTIVE and state~=modes.COUNTDOWN then return nil end
local mode=modes.current()
if mode==nil or OF.ring==nil or type(OF.ring.set)~="function"then return nil end
if OF.util.asks(OF.util,"round_screen")and not OF.util.round_screen()then return nil end
local at,look=nil,nil

if modes.RING_LOOK_EDGE[mode.key]or(type(mode.ringEdge)=="function"and mode.ringEdge()==true)then
if type(OF.ring.at)=="function"and type(OF.ring.radius)=="function"then
at=OF.ring.at()
if at~=nil then at.r=OF.ring.radius()end
end
look="edge"
elseif type(mode.ringLook)=="function"then
local ok,got=pcall(mode.ringLook)
if ok and type(got)=="table"and type(got.x)=="number"and type(got.z)=="number"then at=got end

look=(at~=nil and at.look=="edge")and"edge"or"wall"
else
at=modes.arena_ring()
if at==nil and modes.RING_LOOK_WALLED[mode.key]and type(OF.ring.at)=="function"then
at=OF.ring.at()
if at~=nil then at.r=OF.ring.radius()end
end
look="wall"
end
if at==nil or type(at.r)~="number"or at.r<=0 then return nil end
local np=gNetworkPlayers[0]
if np==nil then return nil end
if at.level~=nil and np.currLevelNum~=at.level then return nil end
if at.area~=nil and np.currAreaIndex~=at.area then return nil end
local step=modes.RING_LOOK_STEP
local r=math.max(step,math.floor(at.r/step+0.5)*step)

local shape=(at.shape=="square")and"square"or nil
return{x=at.x,y=at.y or 0,z=at.z,r=r,role=look,mode=look,scope="mode",shape=shape,
lift=type(at.lift)=="number"and at.lift or nil}
end

function modes.ring_look()
if OF.ring==nil or type(OF.ring.set)~="function"then return nil end
local spec=modes.ring_look_spec()
if spec==nil then
if OF.ring.get("mode")~=nil then OF.ring.clear("mode")end
return nil
end
return OF.ring.set("mode",spec)
end

function modes.ring_wall(m)
if m==nil or m.playerIndex~=0 then return false end
if modes.state()~=modes.ACTIVE then return false end
if not OF.groups.plays(0)then return false end
if modes.is_out(0)then return false end
local at=modes.arena_ring()
if at==nil then return false end
local np=gNetworkPlayers[0]
if np==nil then return false end
if at.level~=nil and np.currLevelNum~=at.level then return false end
if at.area~=nil and np.currAreaIndex~=at.area then return false end
return OF.util.wall_in(m,at.x,at.z,math.max(0,at.r-modes.RING_WALL_INSET))
end

function modes.as_anchor(fn,...)
local anchor=modes.round_anchor()
if anchor==nil then return pcall(fn,...)end

local realM,realN,realP=gMarioStates,gNetworkPlayers,gPlayerSyncTable
local function view(real)
return setmetatable({},{__index=function(_,i)
if i==0 then return real[anchor]end
if i==anchor then return real[0]end
return real[i]
end})
end
gMarioStates,gNetworkPlayers=view(realM),view(realN)
if realP~=nil then gPlayerSyncTable=view(realP)end
modes.inAnchorView=true
OF.util.viewSwapped=true
local result=table.pack(pcall(fn,...))
modes.inAnchorView=false
OF.util.viewSwapped=nil
gMarioStates,gNetworkPlayers,gPlayerSyncTable=realM,realN,realP
return table.unpack(result,1,result.n)
end

function modes.anchor_np()
local anchor=modes.round_anchor()
return gNetworkPlayers[anchor or 0]
end

do
modes.ROOM_BY_KEY="ofGmRoomBy"
modes.PACKET_LEAD_RUN="gmlrun"
modes.PACKET_LEAD_SAYS="gmlsays"
modes.PACKET_LEAD_HAND="gmlhand"
modes.LEAD_PIN_WAIT=150

modes.LEAD_PIN_TRIES=4
modes.LEAD_LOAD_MOST=900
modes.PIN_FAILED_TEXT="The round's room could not be measured - round ended."
modes.LEAD_PART_BYTES=2000
modes.LEAD_PART_PAIRS=60
modes.ROOM_WATCH_EVERY=30

local ask=nil
local askSerial=0
local goPin=nil
local askTries=0
local job=nil
local watchTick=0

local function lead_same_room(a,b)
return a~=nil and b~=nil and a.currLevelNum==b.currLevelNum
and a.currAreaIndex==b.currAreaIndex and a.currActNum==b.currActNum
end

function modes.room_by_global()
local g=gGlobalSyncTable[modes.ROOM_BY_KEY]
if type(g)~="number"then return nil end
return g
end

function modes.asks_the_room()
local g=modes.room_by_global()
if g==nil then return OF.util.is_host()end
if OF.util.is_host()then return false end
local me=gNetworkPlayers[0]
return me~=nil and me.globalIndex==g
end

function modes.room_by_lead()
return OF.util.is_host()and modes.room_by_global()~=nil
end

function modes.lead_for_pin(mode)
if not OF.util.is_host()then return nil end
if mode==nil or type(mode.leadPin)~="table"then return nil end
local lead=OF.util.asks(OF.net,"round_lead")and OF.net.round_lead()or nil
if lead==nil or lead==0 then return nil end
if not OF.groups.plays(lead)then return nil end
local np=gNetworkPlayers[lead]
if np==nil or not np.connected then return nil end
if lead_same_room(np,gNetworkPlayers[0])then return nil end
return lead
end

function modes.host_outside_room()
if not OF.util.is_host()then return false end
local lead=OF.util.asks(OF.net,"round_lead")and OF.net.round_lead()or nil
if lead==nil or lead==0 then return false end
if not OF.groups.plays(lead)then return false end
local np=gNetworkPlayers[lead]
if np==nil or not np.connected then return false end
return not lead_same_room(np,gNetworkPlayers[0])
end

local function set_room_by(g)
if gGlobalSyncTable[modes.ROOM_BY_KEY]~=g then
OF.util.publish(modes.ROOM_BY_KEY,g)
end
end

function modes.pin_round(mode)
if not OF.util.is_host()then return"done"end
if mode==nil or(mode.pin==nil and mode.leadPin==nil)then return"done"end
local lead=modes.lead_for_pin(mode)
if lead~=nil and mode.pin==nil then

ask=nil
set_room_by(gNetworkPlayers[lead].globalIndex)
if modes.hand_mode(mode)then
modes.hand_give(gNetworkPlayers[lead].globalIndex,modes.hand_start_text(mode),true)
end
return"done"
end
if lead~=nil then
askSerial=askSerial%30000+1
local g=gNetworkPlayers[lead].globalIndex
ask={serial=askSerial,lead=g,key=mode.key,frames=0,
done=false,parts={}}
set_room_by(g)
if modes.hand_mode(mode)then modes.hand_give(g,modes.hand_start_text(mode),true)end
local data={ofp=modes.PACKET_LEAD_RUN,s=askSerial,mk=mode.key}
local lp=mode.leadPin
if type(lp.give)=="function"then
local ok,ctx=pcall(lp.give)
if ok and type(ctx)=="table"then
for k,v in pairs(ctx)do data["c_"..tostring(k)]=v end
end
end

OF.util.report(OF.util.send_to_player(lead,data))
return"asked"
end
ask=nil
set_room_by(nil)
if mode.pin~=nil then OF.util.report(modes.as_anchor(mode.pin))end
return"done"
end

modes.goWaited=0
function modes.go_pin(mode)
if mode==nil or(mode.pin==nil and mode.leadPin==nil)then return true end
if goPin==nil then

local wallOver=modes.hold_wall_over("arrive",modes.goWaited,modes.START_OWED_MAX)
modes.goWaited=modes.goWaited+1
if modes.goWaited<=modes.START_OWED_MAX and not wallOver and not modes.everyone_arrived()then
return false
end
askTries=1
goPin=modes.pin_round(mode)
return goPin=="done"
end
if goPin=="done"then return true end
if goPin=="failed"then return false end
if ask==nil or ask.done then
goPin="done"
return true
end
local askOver=modes.hold_wall_over("leadpin",ask.frames,modes.LEAD_PIN_WAIT)
ask.frames=ask.frames+1
if ask.frames<=modes.LEAD_PIN_WAIT and not askOver then return false end
ask=nil

if modes.lead_for_pin(mode)~=nil and askTries<modes.LEAD_PIN_TRIES then
askTries=askTries+1
goPin=modes.pin_round(mode)
return goPin=="done"
end
set_room_by(nil)
if modes.host_away_from_round()then

goPin="failed"
modes.pinFailed=(modes.pinFailed or 0)+1
modes.tell_round(modes.PIN_FAILED_TEXT,"warn",5)
modes.stop(true)
return false
end
OF.util.report(modes.as_anchor(mode.pin))
goPin="done"
return true
end

function modes.host_away_from_round()
if not OF.util.is_host()then return false end
if OF.groups.plays(0)then return false end
local me=gNetworkPlayers[0]
local away=false
for i=1,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
if np~=nil and np.connected and OF.groups.plays(i)then
if lead_same_room(np,me)then return false end
away=true
end
end
return away
end

function modes.go_pin_reset()
goPin=nil
askTries=1
modes.goWaited=0
end

function modes.lead_pin_state()
if ask==nil then return nil end
return{serial=ask.serial,lead=ask.lead,key=ask.key,
done=ask.done,frames=ask.frames}
end

function modes.lead_forget()
ask,job,goPin=nil,nil,nil
askTries=1
if modes.hand_reset~=nil then modes.hand_reset()end
if OF.util.is_host()and gGlobalSyncTable[modes.ROOM_BY_KEY]~=nil then
OF.util.publish(modes.ROOM_BY_KEY,nil)
end
end

local function run_held(fn,...)
local util=OF.util
local outer=util.publishHeld
local held={}
util.publishHeld=held
local result=table.pack(pcall(fn,...))
util.publishHeld=outer
return held,result
end

local function value_size(v)
if type(v)=="string"then return#v+3 end
return 10
end

local function says_part(parts,serial,key,tag)
local part={ofp=modes.PACKET_LEAD_SAYS,s=serial,mk=key,t=tag}
parts[#parts+1]=part
return part
end

function modes.lead_send(serial,key,held,facts,tag)
local parts={}
local cur,bytes,n=says_part(parts,serial,key,tag),60,0
for _,entry in ipairs(held or{})do
local size=#tostring(entry.key)+value_size(entry.value)+12
if n>0 and(bytes+size>modes.LEAD_PART_BYTES
or n*2>=modes.LEAD_PART_PAIRS)then
cur,bytes,n=says_part(parts,serial,key,tag),60,0
end
n=n+1
cur.n=n
cur["k"..n]=entry.key
if entry.value==nil or entry.value==""then
cur["z"..n]=1
else
cur["v"..n]=entry.value
end
bytes=bytes+size
end
for k,v in pairs(facts or{})do
if v~=nil and v~=""then
local size=#tostring(k)+value_size(v)+8
if bytes+size>modes.LEAD_PART_BYTES then
cur,bytes=says_part(parts,serial,key,tag),60
end
cur["f_"..tostring(k)]=v
bytes=bytes+size
end
end
local sent=true
for index,part in ipairs(parts)do
part.p,part.pn=index,#parts
if OF.util.send_to_host(part)~=true then sent=false end
end
return sent,#parts
end

function modes.receive_lead_run(data)
if type(data)~="table"or data.ofp~=modes.PACKET_LEAD_RUN then return false end
if OF.util.is_host()or not OF.util.from_host(data)then return false end
if not(OF.util.asks(OF.net,"is_round_lead")and OF.net.is_round_lead(0))then
return false
end
local mode=modes.current()
if mode==nil or mode.key~=data.mk or type(mode.leadPin)~="table"then
return false
end
if modes.state()==modes.OFF then return false end
local ctx={}
for k,v in pairs(data)do
if type(k)=="string"and k:sub(1,2)=="c_"then ctx[k:sub(3)]=v end
end
job={serial=tonumber(data.s)or 0,key=mode.key,frames=0,
ctx=ctx,started=false,held={}}
modes.lead_job_frame()
return true
end

function modes.lead_job_frame()
if job==nil then return false end
local mode=modes.current()
if mode==nil or mode.key~=job.key or modes.state()==modes.OFF
or type(mode.leadPin)~="table"then
job=nil
return false
end

local me=gNetworkPlayers[0]
if me==nil or me.currAreaSyncValid~=true or not modes.arrived()then
job.loading=(job.loading or 0)+1
if job.loading>modes.LEAD_LOAD_MOST then job=nil end
return false
end
job.frames=job.frames+1
if job.frames>modes.LEAD_PIN_WAIT then
job=nil
return false
end
local lp=mode.leadPin
local finished=true
local held,result
if not job.started then
job.started=true
if type(lp.given)=="function"then pcall(lp.given,job.ctx)end
held,result=run_held(lp.run or mode.pin)
if type(lp.step)=="function"then finished=false end
else
held,result=run_held(lp.step)
finished=(not result[1])or result[2]==true
end
for _,entry in ipairs(held)do job.held[#job.held+1]=entry end

if not result[1]then finished=true end
if not finished then return false end
local facts=nil
if type(lp.facts)=="function"then
local ok,f=pcall(lp.facts)
if ok and type(f)=="table"then facts=f end
end
modes.lead_send(job.serial,job.key,job.held,facts)
job=nil
return true
end

function modes.room_publish(fn,...)
if OF.util.is_host()or not modes.asks_the_room()then return fn(...)end
local mode=modes.current()
if mode==nil then return nil end
local held,result=run_held(fn,...)
if#held>0 then modes.lead_send(0,mode.key,held,nil)end
if not result[1]then error(result[2],0)end
return table.unpack(result,2,result.n)
end

function modes.lead_tell(tag,facts)
if OF.util.is_host()or not modes.asks_the_room()then return false end
local mode=modes.current()
if mode==nil then return false end
return modes.lead_send(0,mode.key,{},facts,tag)==true
end

local function allowed_keys(mode)
local set={}
local lp=mode~=nil and mode.leadPin or nil
local list=type(lp)=="table"and lp.keys or nil

if type(list)=="function"then list=list()end
for _,key in ipairs(type(list)=="table"and list or{})do
set[key]=true
end
return set
end

local function facts_of(data,into)
for k,v in pairs(data)do
if type(k)=="string"and k:sub(1,2)=="f_"then into[k:sub(3)]=v end
end
return into
end

local function publish_part(mode,data,allowed)
local count=0
for i=1,math.min(tonumber(data.n)or 0,modes.LEAD_PART_PAIRS)do
local k=data["k"..i]
if type(k)=="string"and allowed[k]then
local v=data["v"..i]
if data["z"..i]~=nil then v=nil end
OF.util.publish(k,v)
count=count+1
end
end
return count
end

function modes.receive_lead_says(data,sender)
if type(data)~="table"or data.ofp~=modes.PACKET_LEAD_SAYS then return 0 end
if not OF.util.is_host()then return 0 end
if type(sender)~="number"or sender<=0 then return 0 end
local np=gNetworkPlayers[sender]
if np==nil or not np.connected then return 0 end
local mode=modes.current()
if mode==nil or mode.key~=data.mk or type(mode.leadPin)~="table"then return 0 end
if modes.state()==modes.OFF then return 0 end
if modes.room_by_global()~=np.globalIndex then return 0 end

if type(data.t)=="string"and string.sub(data.t,1,1)=="@"and modes.hand_said~=nil
and modes.hand_said(mode,data)then
return 0
end
local lp=mode.leadPin
local allowed=allowed_keys(mode)
local serial=tonumber(data.s)or 0
if serial==0 then
local count=publish_part(mode,data,allowed)
if type(data.t)=="string"and type(lp.heard)=="function"then
pcall(lp.heard,data.t,facts_of(data,{}))
end
return count
end
if ask==nil or ask.done or ask.serial~=serial or ask.lead~=np.globalIndex then
return 0
end
local p,pn=tonumber(data.p)or 1,tonumber(data.pn)or 1
if p<1 or p>pn or pn>16 then return 0 end
ask.parts[p]=data
for i=1,pn do
if ask.parts[i]==nil then return 0 end
end
local count,facts=0,{}
for i=1,pn do
count=count+publish_part(mode,ask.parts[i],allowed)
facts_of(ask.parts[i],facts)
end
ask.done=true
ask.parts={}
if type(lp.take)=="function"then
pcall(lp.take,facts)
end
return count
end

function modes.hand_to_room(tag,fields)
if not OF.util.is_host()then return false end
local g=modes.room_by_global()
local mode=modes.current()
if g==nil or mode==nil then return false end
local li=OF.util.local_from_global(g)
if li==nil or li<=0 then return false end
local data={ofp=modes.PACKET_LEAD_HAND,mk=mode.key,t=tag}
for k,v in pairs(fields or{})do data["f_"..tostring(k)]=v end
return OF.util.send_to_player(li,data)==true
end

function modes.receive_lead_hand(data)
if type(data)~="table"or data.ofp~=modes.PACKET_LEAD_HAND then return false end
if OF.util.is_host()or not OF.util.from_host(data)then return false end

if type(data.t)=="string"and string.sub(data.t,1,1)=="@"then
local cur=modes.current()
if cur~=nil and cur.key==data.mk and modes.hand_heard~=nil then modes.hand_heard(data)end
return true
end
if not modes.asks_the_room()then return false end
local mode=modes.current()
if mode==nil or mode.key~=data.mk or type(mode.leadPin)~="table"then return false end
if type(mode.leadPin.handed)~="function"then return false end

if modes.hand_mode~=nil and modes.hand_mode(mode)then
if not modes.room_hand(mode)then return false end
modes.hand_run(mode.leadPin.handed,data.t,facts_of(data,{}))
return true
end
local ok=pcall(mode.leadPin.handed,data.t,facts_of(data,{}))
return ok
end

function modes.room_by_watch(mode)
if not OF.util.is_host()then return false end
watchTick=watchTick+1
if watchTick<modes.ROOM_WATCH_EVERY then return false end
watchTick=0
if modes.hand_mode~=nil and modes.hand_mode(mode)then return modes.hand_watch(mode)end

if type(mode)=="table"and type(mode.leadPin)=="table"and type(mode.leadPin.eye)=="function"then
local to=modes.hand_target()
if to==modes.room_by_global()then return false end
set_room_by(to)
return true
end
local g=modes.room_by_global()
if g==nil or mode==nil then return false end
local lead=OF.util.asks(OF.net,"round_lead")and OF.net.round_lead()or nil
local leadG=lead~=nil and gNetworkPlayers[lead]~=nil
and gNetworkPlayers[lead].globalIndex or nil
if leadG==g then return false end

if type(mode.leadPin)=="table"and mode.leadPin.handover=="repin"then
modes.pin_round(mode)
return true
end
local np=lead~=nil and gNetworkPlayers[lead]or nil
if np~=nil and lead~=0 and not lead_same_room(np,gNetworkPlayers[0])then
set_room_by(leadG)
else
set_room_by(nil)
end
return true
end

modes.HAND_SNAP_WAIT=90
modes.HAND_GIVE_WAIT=3
modes.HAND_FIELD=250
modes.HAND_FIELDS=8
modes.HAND_PARTS_MOST=120
modes.HAND_RESEND=60

modes.hand={sent={},stopped=false,inbox=nil,ready=nil,wait=0,
moving=nil,serial=0,clockOff=0,moves=0,backup=nil,bakAt=0}
local hand=modes.hand

function modes.hand_mode(mode)
mode=mode or modes.current()
return mode~=nil and type(mode.leadPin)=="table"and mode.leadPin.hand==true
end

function modes.room_hand(mode)
mode=mode or modes.current()
if not modes.hand_mode(mode)then return OF.util.is_host()end
if hand.stopped or not modes.asks_the_room()then return false end
if OF.util.is_host()then return true end
return hand.ready~=nil and hand.ready==modes.room_by_global()
end

function modes.room_now()
return(OF.util.optional("get_global_timer",0)or 0)+hand.clockOff
end

local function pack_into(v,out,seen,depth)
local t=type(v)
if t=="number"then
if v~=v or v==math.huge or v==-math.huge then out[#out+1]="n"
elseif math.type(v)=="integer"then out[#out+1]="i"..tostring(v)..";"
else out[#out+1]=string.format("f%.17g;",v)end
elseif t=="string"then out[#out+1]="s"..#v..":"..v
elseif t=="boolean"then out[#out+1]=v and"T"or"F"
elseif t=="table"and not seen[v]and depth<16 then
seen[v]=true
out[#out+1]="{"
for k,x in pairs(v)do
local kt,xt=type(k),type(x)
if(kt=="string"or kt=="number")and(xt=="number"or xt=="string"
or xt=="boolean"or(xt=="table"and not seen[x]))then
pack_into(k,out,seen,depth+1)
pack_into(x,out,seen,depth+1)
end
end
out[#out+1]="}"
else
out[#out+1]="n"
end
end

function modes.hand_pack(v)
local out={}
pack_into(v,out,{},0)
return table.concat(out)
end

local function unpack_at(s,at)
local c=string.sub(s,at,at)
if c=="n"then return nil,at+1 end
if c=="T"then return true,at+1 end
if c=="F"then return false,at+1 end
if c=="i"or c=="f"then
local stop=string.find(s,";",at,true)
local v=tonumber(string.sub(s,at+1,stop-1))
if c=="i"then v=math.tointeger(v)or v end
return v,stop+1
end
if c=="s"then
local colon=string.find(s,":",at,true)
local len=tonumber(string.sub(s,at+1,colon-1))
return string.sub(s,colon+1,colon+len),colon+len+1
end
if c=="{"then
local t={}
at=at+1
while string.sub(s,at,at)~="}"do
if at>#s then error("cut short")end
local k,x
k,at=unpack_at(s,at)
x,at=unpack_at(s,at)
if k~=nil then t[k]=x end
end
return t,at+1
end
error("bad mark "..tostring(c))
end

function modes.hand_unpack(s)
if type(s)~="string"or s==""then return nil end
local ok,v=pcall(unpack_at,s,1)
if ok then return v end
return nil
end

local function hand_text(mode,backup)
local lp=mode.leadPin
if type(lp.save)~="function"then return nil end
local ok,state=pcall(lp.save)
if not ok or type(state)~="table"then
OF.util.report(ok,state)
return nil
end
local text=modes.hand_pack({now=modes.room_now(),state=state,backup=backup or nil})
if#text>modes.HAND_FIELD*modes.HAND_FIELDS*modes.HAND_PARTS_MOST then return nil end
return text
end

local function chunks(text)
local list={}
if text==nil then return list end
local size=modes.HAND_FIELD
for at=1,#text,size do
local part=list[#list]
if part==nil or#part>=modes.HAND_FIELDS then
part={}
list[#list+1]=part
end
part[#part+1]=string.sub(text,at,at+size-1)
end
return list
end

local function put_fields(data,part)
for i,field in ipairs(part)do data["d"..i]=field end
data.dn=#part
return data
end

local function get_fields(data)
local n=tonumber(data.dn)or 0
if n<1 or n>modes.HAND_FIELDS then return nil end
local out={}
for i=1,n do
if type(data["d"..i])~="string"then return nil end
out[i]=data["d"..i]
end
return table.concat(out)
end

function modes.hand_load(mode,text)
local lp=mode.leadPin
local box=modes.hand_unpack(text)
if type(box)=="table"and type(box.state)=="table"and type(lp.load)=="function"then
if type(box.now)=="number"then
hand.clockOff=box.now-(OF.util.optional("get_global_timer",0)or 0)
end
local how=(box.start and"start")or(box.backup and"backup")or nil
OF.util.report(pcall(lp.load,box.state,how))
return"loaded"
end
if type(lp.adopt)=="function"then OF.util.report(pcall(lp.adopt))end
return"adopted"
end

local function hand_give(g,text,fresh)
local li=g~=nil and OF.util.local_from_global(g)or nil
local mode=modes.current()
if li==nil or li<=0 or mode==nil then return false end
hand.serial=hand.serial%30000+1
local parts=chunks(text)
if#parts==0 then
return OF.util.send_to_player(li,{ofp=modes.PACKET_LEAD_HAND,mk=mode.key,t="@hand",
g=g,hs=hand.serial,pn=0,fr=fresh and 1 or 0})==true
end
for index,part in ipairs(parts)do
OF.util.send_to_player(li,put_fields({ofp=modes.PACKET_LEAD_HAND,mk=mode.key,t="@hand",
g=g,hs=hand.serial,p=index,pn=#parts,fr=fresh and 1 or 0},part))
end
return true
end
modes.hand_give=hand_give

function modes.hand_start_text(mode)
local lp=mode~=nil and mode.leadPin or nil
if type(lp)~="table"or type(lp.start)~="function"then return nil end
local ok,state=pcall(lp.start)
if not ok or type(state)~="table"then
OF.util.report(ok,state)
return nil
end
local text=modes.hand_pack({now=modes.room_now(),state=state,start=true})
if#text>modes.HAND_FIELD*modes.HAND_FIELDS*modes.HAND_PARTS_MOST then return nil end

hand.backup={text=text,at=OF.util.optional("get_global_timer",0)or 0}
return text
end

function modes.hand_target()
local lead=OF.util.asks(OF.net,"round_lead")and OF.net.round_lead()or nil
if lead==nil or lead==0 or not OF.groups.plays(lead)then return nil end
local np=gNetworkPlayers[lead]
if np==nil or not np.connected then return nil end
if OF.groups.plays(0)and lead_same_room(np,gNetworkPlayers[0])then return nil end
return np.globalIndex
end

function modes.hand_move(mode,to)
local from=modes.room_by_global()
if from==to or hand.moving~=nil then return false end
hand.moves=hand.moves+1
if from==nil then
local text=hand_text(mode)
set_room_by(to)
hand_give(to,text,false)
return true
end
local fli=OF.util.local_from_global(from)
local fnp=fli~=nil and gNetworkPlayers[fli]or nil
if fli~=nil and fli>0 and fnp~=nil and fnp.connected then
hand.moving={to=to,from=from,watches=0}
OF.util.send_to_player(fli,{ofp=modes.PACKET_LEAD_HAND,mk=mode.key,t="@give"})
return true
end
set_room_by(to)
local text=modes.hand_backup_text()
if to==nil then modes.hand_load(mode,text)else hand_give(to,text,false)end
return true
end

function modes.hand_backup_text()
local b=hand.backup
if b==nil then return nil end
local box=modes.hand_unpack(b.text)
if type(box)~="table"or type(box.now)~="number"then return nil end
box.now=box.now+((OF.util.optional("get_global_timer",0)or 0)-b.at)
box.backup=true
return modes.hand_pack(box)
end

local function hand_arrived(mode,text)
local mv=hand.moving
if mv==nil then return false end
hand.moving=nil
set_room_by(mv.to)
text=text or modes.hand_backup_text()
if mv.to==nil then modes.hand_load(mode,text)else hand_give(mv.to,text,false)end
return true
end

function modes.hand_watch(mode)
local mv=hand.moving
if mv~=nil then
mv.watches=mv.watches+1
local fli=OF.util.local_from_global(mv.from)
local gone=fli==nil or gNetworkPlayers[fli]==nil or not gNetworkPlayers[fli].connected
if gone or mv.watches>modes.HAND_GIVE_WAIT then hand_arrived(mode,nil)end
return true
end
local to=modes.hand_target()
if to==modes.room_by_global()then return false end
return modes.hand_move(mode,to)
end

function modes.hand_run(fn,...)
local mode=modes.current()
if mode==nil then return nil end
local held,result=run_held(fn,...)
local now=OF.util.optional("get_global_timer",0)or 0
local out={}
for _,entry in ipairs(held)do
local v=entry.value
if v==""then v=nil end
local last=hand.sent[entry.key]
local there=gGlobalSyncTable[entry.key]
if there==""then there=nil end
if last==nil or last.v~=v or(there~=v and now-last.at>modes.HAND_RESEND)then
hand.sent[entry.key]={v=v,at=now}
out[#out+1]=entry
end
end
if#out>0 then modes.lead_send(0,mode.key,out,nil)end
if not result[1]then OF.util.report(false,result[2])end
return table.unpack(result,2,result.n)
end

function modes.room_key(key)
if OF.util.is_host()or hand.ready==nil or not modes.asks_the_room()then return gGlobalSyncTable[key]end
local held=OF.util.publishHeld
if held~=nil then
for i=#held,1,-1 do
if held[i].key==key then
local v=held[i].value
if v==""then return nil end
return v
end
end
end
local last=hand.sent[key]
if last~=nil then return last.v end
return gGlobalSyncTable[key]
end

local function hand_reset()
hand.sent,hand.stopped,hand.inbox,hand.ready,hand.wait,hand.moving={},false,nil,nil,0,nil
hand.backup,hand.bakAt=nil,0
end
modes.hand_reset=hand_reset

function modes.hand_frame()
local mode=modes.current()
if OF.util.is_host()or not modes.hand_mode(mode)or modes.state()==modes.OFF then
if hand.ready~=nil or hand.stopped then hand_reset()end
return false
end
local g=modes.room_by_global()
local me=gNetworkPlayers[0]
if me==nil or g~=me.globalIndex then
hand.ready,hand.stopped,hand.wait,hand.sent=nil,false,0,{}
return false
end
if hand.stopped then return false end
if hand.ready~=g then
local box=hand.inbox
if box~=nil and box.g==g and box.done then
if box.fresh then
hand.clockOff=0

if box.text~=nil then modes.hand_load(mode,box.text)end
else
modes.hand_load(mode,box.text)
end
else
hand.wait=hand.wait+1
if hand.wait<modes.HAND_SNAP_WAIT then return false end
modes.hand_load(mode,nil)
end
hand.ready,hand.inbox,hand.wait,hand.sent=g,nil,0,{}
end
if modes.state()~=modes.ACTIVE then return false end
modes.hand_run(function()modes.call(mode,"host_update")end)
local every=tonumber(mode.leadPin.backup)
if every~=nil and every>0 then
hand.bakAt=hand.bakAt+1
if hand.bakAt>=every then
hand.bakAt=0
local parts=chunks(hand_text(mode,true))
for index,part in ipairs(parts)do
OF.util.send_to_host(put_fields({ofp=modes.PACKET_LEAD_SAYS,s=0,mk=mode.key,t="@bak",
p=index,pn=#parts},part))
end
end
end
return true
end

function modes.hand_heard(data)
if data.t=="@hand"then
local me=gNetworkPlayers[0]
if me==nil or data.g~=me.globalIndex then return true end
local box=hand.inbox
if box==nil or box.serial~=data.hs then
box={serial=data.hs,g=data.g,parts={},done=false,fresh=data.fr==1}
hand.inbox=box

hand.ready=nil
end
local pn=tonumber(data.pn)or 0
if pn<=0 then
box.done=true
return true
end
local p=tonumber(data.p)or 0
local d=get_fields(data)
if p<1 or p>pn or pn>modes.HAND_PARTS_MOST or d==nil then return true end
box.parts[p]=d
for i=1,pn do
if box.parts[i]==nil then return true end
end
box.text,box.parts,box.done=table.concat(box.parts),{},true
return true
end
if data.t=="@give"then
local mode=modes.current()
if mode==nil or not modes.hand_mode(mode)or not modes.room_hand(mode)then return true end
local parts=chunks(hand_text(mode))
for index,part in ipairs(parts)do
OF.util.send_to_host(put_fields({ofp=modes.PACKET_LEAD_SAYS,s=0,mk=mode.key,t="@snap",
p=index,pn=#parts},part))
end
if#parts==0 then
OF.util.send_to_host({ofp=modes.PACKET_LEAD_SAYS,s=0,mk=mode.key,t="@snap",pn=0})
end

hand.stopped=true
return true
end
return false
end

local snapIn={parts={}}
local bakIn={parts={}}
function modes.hand_said(mode,data)
local t=data.t
if t=="@bak"then
local pn,p,d=tonumber(data.pn)or 0,tonumber(data.p)or 0,get_fields(data)
if p<1 or p>pn or pn>modes.HAND_PARTS_MOST or d==nil then return true end
if p==1 then bakIn.parts={}end
bakIn.parts[p]=d
for i=1,pn do
if bakIn.parts[i]==nil then return true end
end
hand.backup={text=table.concat(bakIn.parts),at=OF.util.optional("get_global_timer",0)or 0}
bakIn.parts={}
return true
end
if t=="@why"then
if OF.util.asks(OF.util,"tell_asker")then OF.util.tell_asker(tonumber(data.f_g),data.f_w)end
return true
end
if t=="@snap"then
local pn=tonumber(data.pn)or 0
if pn<=0 then
snapIn.parts={}
hand_arrived(mode,nil)
return true
end
local p=tonumber(data.p)or 0
local d=get_fields(data)
if p<1 or p>pn or pn>modes.HAND_PARTS_MOST or d==nil then return true end
snapIn.parts[p]=d
for i=1,pn do
if snapIn.parts[i]==nil then return true end
end
local text=table.concat(snapIn.parts)
snapIn.parts={}
hand_arrived(mode,text)
return true
end
if t=="@str"then
local n=tonumber(data.n)or 0
local parts={}
for i=1,math.min(n,32)do
if type(data["x"..i])~="string"then return true end
parts[i]=data["x"..i]
end

local per=nil
if n>0 and type(mode.leadPin.fan)=="function"then
local ok,f=pcall(mode.leadPin.fan,data.k,table.concat(parts))
if ok and type(f)=="function"then per=f end
end
if type(data.k)=="string"then modes.stream_send(data.k,n>0 and parts or nil,per)end
return true
end
if t=="@rel"then
local allowed=false
local relays=mode.leadPin.relays
if type(relays)=="function"then relays=relays()end
for _,ofp in ipairs(relays or{})do
if ofp==data.ro then allowed=true end
end
if not allowed then return true end
local out=facts_of(data,{})
out.ofp=data.ro

if data.ra==1 then
local to=mode.leadPin.relayTo
for i=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[i]
if np~=nil and np.connected and np.globalIndex~=modes.room_by_global()
and(type(to)~="function"or to(data.ro,i,out)==true)then
if i==0 then
local kind=OF.packets.kinds[data.ro]
if kind~=nil and OF.packet_valid(out,kind.spec)then
modes.roomLocal=out
OF.util.report(pcall(kind.handler,out))
modes.roomLocal=nil
end
else
local copy={}
for k,v in pairs(out)do copy[k]=v end
OF.util.send_to_player(i,copy,data.ru==1)
end
end
end
return true
end
local li=OF.util.local_from_global(tonumber(data.rg)or-1)
if li==nil then return true end
if li==0 then

local kind=OF.packets.kinds[data.ro]
if kind~=nil and OF.packet_valid(out,kind.spec)then
modes.roomLocal=out
OF.util.report(pcall(kind.handler,out))
modes.roomLocal=nil
end
return true
end
OF.util.send_to_player(li,out,data.ru==1)
return true
end
if t=="@abn"then
if type(data.f_l)=="string"then modes.abandon(data.f_l,data.f_a,data.f_b)end
return true
end
if t=="@fin"then
local who=modes.hand_unpack(data.f_w)
if type(who)=="table"and who.roomLost==true then who=modes.ROOM_LOST end
if type(data.f_l)=="string"then modes.finish(data.f_l,who,data.f_a,data.f_b)end
return true
end
return false
end

function modes.room_send(li,data,unreliable)
if OF.util.is_host()then return OF.util.send_to_player(li,data,unreliable)end
local mode=modes.current()
local np=gNetworkPlayers[li or-1]
if mode==nil or np==nil or li==0 or not modes.asks_the_room()then return false end
local out={ofp=modes.PACKET_LEAD_SAYS,s=0,mk=mode.key,t="@rel",
rg=np.globalIndex,ro=data.ofp,ru=unreliable and 1 or nil}
for k,v in pairs(data)do
if k~="ofp"and k~="pk"and k~="from"then out["f_"..tostring(k)]=v end
end
return OF.util.send_to_host(out,unreliable)==true
end

function modes.room_send_all(data,unreliable)
if OF.util.is_host()then return false end
local mode=modes.current()
if mode==nil or not modes.room_hand(mode)then return false end
local out={ofp=modes.PACKET_LEAD_SAYS,s=0,mk=mode.key,t="@rel",ra=1,
ro=data.ofp,ru=unreliable and 1 or nil}
for k,v in pairs(data)do
if k~="ofp"and k~="pk"and k~="from"then out["f_"..tostring(k)]=v end
end
return OF.util.send_to_host(out,unreliable)==true
end

function modes.from_room(data)
if OF.util.from_host(data)then return true end
return OF.util.is_host()and data~=nil and modes.roomLocal==data
end

function modes.hand_refill(dst,src,keep)
if type(dst)~="table"then return dst end
for k in pairs(dst)do
if keep==nil or not keep[k]then dst[k]=nil end
end
for k,v in pairs(type(src)=="table"and src or{})do
if keep==nil or not keep[k]then dst[k]=v end
end
return dst
end

function modes.eye_frame()
local mode=modes.current()
if mode==nil or type(mode.leadPin)~="table"or type(mode.leadPin.eye)~="function"then return false end
if OF.util.is_host()or modes.hand_mode(mode)or modes.state()~=modes.ACTIVE then return false end
if modes.room_by_global()==nil or not modes.asks_the_room()then return false end
OF.util.report(pcall(mode.leadPin.eye))
return true
end

function modes.room_run(fn,...)
if OF.util.is_host()then return fn(...)end
return modes.hand_run(fn,...)
end

function modes.room_refuse(gi,why)
if gi==nil or why==nil then return false end
if OF.util.is_host()then
return OF.util.asks(OF.util,"tell_asker")and OF.util.tell_asker(gi,why)or false
end
return modes.lead_tell("@why",{g=gi,w=tostring(why)})
end

function modes.room_finish(text,winner,a,b)
if OF.util.is_host()then return modes.finish(text,winner,a,b)end
local mode=modes.current()
if mode==nil or not modes.room_hand(mode)then return false end

if winner==modes.ROOM_LOST then winner={roomLost=true}end
return modes.lead_send(0,mode.key,{},{l=text,w=winner~=nil and modes.hand_pack(winner)or nil,
a=a,b=b},"@fin")==true
end

function modes.hand_stream(key,value)
local mode=modes.current()
if mode==nil or not modes.room_hand(mode)then return false end
local parts=type(value)=="table"and value or{value}
if value==""then parts={}end
local joined=(value~=nil and#parts>0)and table.concat(parts)or nil
modes.streams[key]=joined
local data={ofp=modes.PACKET_LEAD_SAYS,s=0,mk=mode.key,t="@str",k=key,
n=joined~=nil and#parts or 0}
if joined~=nil then
for index,part in ipairs(parts)do data["x"..index]=part end
end
return OF.util.send_to_host(data,joined~=nil)==true
end
end

do
modes.PACKET_RELAY="gmrelay"
modes.RELAY_EVERY=3

modes.WIRE_MAX_RATE=10
local relayTick=0
modes.relayedAt={}

local function same_room(a,b)
return a~=nil and b~=nil
and a.currLevelNum==b.currLevelNum
and a.currAreaIndex==b.currAreaIndex
and a.currActNum==b.currActNum
end

function modes.relay_wanted()
if OF.util.is_host()then return nil end
if modes.state()==modes.OFF then return nil end
if not OF.groups.plays(0)then return nil end
local me=gNetworkPlayers[0]
local hostLocal=OF.util.local_from_global(0)
if me==nil or hostLocal==nil or hostLocal<=0 then return nil end
if not me.currAreaSyncValid then return nil end
if same_room(me,gNetworkPlayers[hostLocal])then return nil end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return nil end
return{
ofp=modes.PACKET_RELAY,
g=me.globalIndex,
x=math.floor(m.pos.x),y=math.floor(m.pos.y),z=math.floor(m.pos.z),
yaw=m.faceAngle~=nil and m.faceAngle.y or 0,
a=m.action or 0,
v=math.floor((m.forwardVel or 0)*10)/10,
},hostLocal
end

function modes.relay_frame()

if OF.util.is_host()then return modes.relay_host_to_hand()end
relayTick=relayTick+1
if relayTick<modes.RELAY_EVERY then return false end
relayTick=0
local data,hostLocal=modes.relay_wanted()
if data==nil then return false end

if modes.STREAM_BYTES and OF.util.asks(OF.traffic,"relay_send")
and OF.traffic.relay_send(hostLocal,data)then
return true
end

return OF.util.send_to_host(data,true)==true
end

modes.PACKET_STREAM="gmstream"
modes.streams={}
modes.streamSeq={}
modes.streamSeen={}

modes.STREAM_BYTES=true
modes.streamCodecs={}
modes.streamCodecIds={}

function modes.stream_codec(key,id,codec)
if type(key)~="string"or type(id)~="number"or type(codec)~="table"then return false end
local entry={id=id,key=key,pack=codec.pack,unpack=codec.unpack}
if entry.pack==nil then
local rows,fields=codec.rows,codec.fields
entry.pack=function(text)return OF.traffic.text_pack(text,rows,fields)end
entry.unpack=function(bytes,at,last)
return OF.traffic.text_unpack(bytes,at,rows,fields,last)
end
end
modes.streamCodecs[key]=entry
modes.streamCodecIds[id]=entry
return true
end

function modes.stream_body(key,joined)
local codec=modes.streamCodecs[key]
if codec==nil or not modes.STREAM_BYTES or joined==nil then return nil end
local T=OF.traffic
if T==nil or T.can_bytes==nil or not T.can_bytes()then return nil end
local ok,body=pcall(codec.pack,joined)
if not ok or type(body)~="string"then return nil end
local ok2,back=pcall(codec.unpack,body,1,#body)
if not ok2 or back~=joined then return nil end
return body
end

function modes.forget_streams()
modes.streams={}
modes.streamSeen={}
end

function modes.stream_send(key,value,per)

if not OF.util.is_host()then return modes.hand_stream~=nil and modes.hand_stream(key,value)or false end
local parts=type(value)=="table"and value or{value}
if value==""then parts={}end
local joined=(value~=nil and#parts>0)and table.concat(parts)or nil
modes.streams[key]=joined
modes.streamSeq[key]=(modes.streamSeq[key]or 0)+1
local seq=modes.streamSeq[key]
local sent=0
local body=modes.stream_body(key,joined)
local codec=body~=nil and modes.streamCodecs[key]or nil
for i=1,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
if np~=nil and np.connected
and(joined==nil or OF.groups.hears("MODE",i))then
local own=(joined~=nil and per~=nil)and per(i,body)or nil
local gParts=own~=nil and own.parts or parts
local gBody=own~=nil and own.body or body
if codec~=nil and gBody~=nil and OF.traffic.stream_bytes(i,codec.id,seq,gBody)then
sent=sent+1
else
local data=OF.packet_stamp({ofp=modes.PACKET_STREAM,k=key,
n=joined~=nil and#gParts or 0,s=seq})
if joined~=nil then
for index,part in ipairs(gParts)do data["t"..index]=part end
end
if OF.util.send_to_player(i,data,joined~=nil)then sent=sent+1 end
end
end
end
return true,sent
end

function modes.stream_read(key)
return modes.streams[key]
end

local function stream_stale(key,seq)
local seen=modes.streamSeen[key]
return seq~=nil and seen~=nil and seq<=seen and seen-seq<1000
end

function modes.stream_receive(data)
if type(data)~="table"or data.ofp~=modes.PACKET_STREAM then return false end
if type(data.k)~="string"then return false end
if not OF.util.from_host(data)then return false end
local seq=tonumber(data.s)
if stream_stale(data.k,seq)then return false end
local n=tonumber(data.n)or 0
local parts={}
for index=1,n do
local part=data["t"..index]
if type(part)~="string"then return false end
parts[index]=part
end
if seq~=nil then modes.streamSeen[data.k]=seq end
if n<=0 then
modes.streams[data.k]=nil
return true
end
modes.streams[data.k]=table.concat(parts)
return true
end

function modes.stream_receive_bytes(id,seq,bytes,at,last)
if OF.util.is_host()then return false end
local codec=modes.streamCodecIds[id]
if codec==nil then return false end
if stream_stale(codec.key,seq)then return true end
local text=codec.unpack(bytes,at,last)
if type(text)~="string"or text==""then return false end
modes.streamSeen[codec.key]=seq
modes.streams[codec.key]=text
return true
end

function modes.relay_number(value,most)
local n=tonumber(value)
if not OF.finite(n)or math.abs(n)>most then return nil end
return n
end

local function hand_local()
if modes.hand_mode==nil or not modes.hand_mode()or modes.state()==modes.OFF then return nil end
local g=modes.room_by_global()
local li=g~=nil and OF.util.local_from_global(g)or nil
local np=li~=nil and li>0 and gNetworkPlayers[li]or nil
if np==nil or not np.connected then return nil end
return li,np
end

local function body_of(li)
local np,m=gNetworkPlayers[li],gMarioStates[li]
if np==nil or m==nil or m.pos==nil then return nil end
return{ofp=modes.PACKET_RELAY,g=np.globalIndex,
x=math.floor(m.pos.x),y=math.floor(m.pos.y),z=math.floor(m.pos.z),
yaw=m.faceAngle~=nil and m.faceAngle.y or 0,a=m.action or 0,
v=math.floor((m.forwardVel or 0)*10)/10}
end

local handTick=0
function modes.relay_host_to_hand()
local hli,hnp=hand_local()
if hli==nil then return false end
handTick=handTick+1
if handTick<modes.RELAY_EVERY then return false end
handTick=0
local me=gNetworkPlayers[0]
for li=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[li]
if li~=hli and np~=nil and np.connected and OF.groups.plays(li)and not same_room(np,hnp)
and(li==0 or same_room(np,me))then
local data=body_of(li)
if data~=nil then OF.util.send_to_player(hli,data,true)end
end
end
return true
end

local function relay_write(m,data)

local x,y,z=modes.relay_number(data.x,1e6),modes.relay_number(data.y,1e6),modes.relay_number(data.z,1e6)
if x==nil or y==nil or z==nil then return false end
m.pos.x,m.pos.y,m.pos.z=x,y,z
local yaw=modes.relay_number(data.yaw,65536)
if m.faceAngle~=nil and yaw~=nil then
m.faceAngle.y=math.floor(yaw)
end
local act=modes.relay_number(data.a,0xFFFFFFFF)
if act~=nil and act>=0 then m.action=math.floor(act)end
local v=modes.relay_number(data.v,1000)
if v~=nil then m.forwardVel=v end
return true
end

function modes.relay_for_hand(data)
if not OF.util.from_host(data)or not modes.asks_the_room()then return false end
local li=OF.util.local_from_global(tonumber(data.g)or-1)
if li==nil or li<=0 then return false end
local np=gNetworkPlayers[li]
if np==nil or not np.connected or same_room(np,gNetworkPlayers[0])then return false end
local m=gMarioStates[li]
if m==nil or m.pos==nil then return false end
return relay_write(m,data)
end

function modes.relay_receive(data,sender)
if type(data)~="table"or data.ofp~=modes.PACKET_RELAY then return false end
if not OF.util.is_host()then return modes.relay_for_hand(data)end
local li=sender
if type(li)~="number"or li<=0 then return false end
local np=gNetworkPlayers[li]
if np==nil or not np.connected then return false end
if same_room(np,gNetworkPlayers[0])then return false end
if not OF.groups.plays(li)then return false end
local m=gMarioStates[li]
if m==nil or m.pos==nil then return false end
if not relay_write(m,data)then return false end
modes.relayedAt[li]=get_global_timer~=nil and get_global_timer()or 0

local hli,hnp=hand_local()
if hli~=nil and hli~=li and not same_room(np,hnp)then
local body=body_of(li)
if body~=nil then OF.util.send_to_player(hli,body,true)end
end
return true
end
end

function modes.in_place_room(spot,localIndex)
if type(spot)~="table"or spot.x==nil then return false end
local np=gNetworkPlayers[localIndex or 0]
if np==nil then return false end
if spot.level~=nil and np.currLevelNum~=spot.level then return false end
if spot.area~=nil and np.currAreaIndex~=spot.area then return false end
return true
end

modes.SURVEYED={

[LEVEL_BBH]={
[1]={
ctfRed={x=666,y=-204,z=5304,yaw=180},
ctfBlue={x=609,y=-204,z=-3020,yaw=4},
points={
{x=666,y=-204,z=5304,yaw=180},
{x=609,y=-204,z=-3020,yaw=4},
{x=-143,y=1741,z=810,yaw=90},
},
lineStart={x=666,y=-204,z=5304,yaw=180},
lineFinish={x=-143,y=1741,z=810,yaw=90},
musicalSpot={x=666,y=-204,z=5304,yaw=180},
floodStart={x=678,y=-204,z=4201,yaw=181},

floodGoal={x=500,y=2867,z=1000,yaw=0},
},
},

[LEVEL_BOB]={
[1]={
ctfRed={x=3714,y=768,z=6216,yaw=227},
ctfBlue={x=-5967,y=1024,z=-1388,yaw=63},
points={
{x=3714,y=768,z=6216,yaw=227},
{x=-5967,y=1024,z=-1388,yaw=63},
{x=2919,y=4293,z=-5015,yaw=312},
},

lineStart={x=-4599,y=0,z=5598,yaw=89},

lineFinish={x=2919,y=4293,z=-5015,yaw=312},
musicalSpot={x=2919,y=4293,z=-5015,yaw=312},

hill={x=3112,y=4293,z=-5050,yaw=301},

island={x=4406,y=3072,z=1215,yaw=359,noSpawn=true},

floodStart={x=-4599,y=0,z=5598,yaw=89},
floodGoal={x=3101,y=4293,z=-4715,yaw=10},
},
},

[LEVEL_BITDW]={
[1]={
ctfRed={x=-7443,y=-3153,z=3886,yaw=90},
ctfBlue={x=3042,y=1024,z=454,yaw=290},
points={
{x=-7443,y=-3153,z=3886,yaw=90},
{x=3042,y=1024,z=454,yaw=290},
{x=-2404,y=-1433,z=3682,yaw=90},
},
lineStart={x=-7443,y=-3153,z=3886,yaw=90},

lineFinish={x=5811,y=2765,z=4,yaw=270},
floodStart={x=-7480,y=-3153,z=3885,yaw=88},
floodGoal={x=5811,y=2765,z=4,yaw=270},
},
},

[LEVEL_BITFS]={
[1]={
ctfRed={x=3629,y=-2764,z=280,yaw=90},
ctfBlue={x=-1835,y=1331,z=-471,yaw=84},
points={
{x=3629,y=-2764,z=280,yaw=90},
{x=-1835,y=1331,z=-471,yaw=84},
{x=3731,y=4403,z=87,yaw=269},
},

lineStart={x=-7519,y=-2764,z=0,yaw=90},
lineFinish={x=3731,y=4403,z=87,yaw=269},
floodStart={x=-7519,y=-2764,z=0,yaw=90},
floodGoal={x=4213,y=4403,z=102,yaw=273},
},
},

[LEVEL_BITS]={
[1]={
floodStart={x=-7039,y=-4812,z=4,yaw=90},
floodGoal={x=346,y=6447,z=-5316,yaw=359},

lineStart={x=-7039,y=-4812,z=4,yaw=90},
lineFinish={x=346,y=6447,z=-5316,yaw=359},
},
},

[LEVEL_CASTLE_GROUNDS]={
[1]={
ctfRed={x=-6403,y=331,z=-587,yaw=51},
ctfBlue={x=-1439,y=260,z=4625,yaw=178},
points={
{x=-6403,y=331,z=-587,yaw=51},
{x=-1439,y=260,z=4625,yaw=178},
{x=3,y=906,z=-1250,yaw=356},

{x=5590,y=373,z=-1933,yaw=326},
},
lineStart={x=-6403,y=331,z=-587,yaw=51},
lineFinish={x=5590,y=373,z=-1933,yaw=326},
musicalSpot={x=-1439,y=260,z=4625,yaw=178},
},
},

[LEVEL_COTMC]={
[1]={
ctfRed={x=-4322,y=20,z=-65,yaw=81},
ctfBlue={x=286,y=266,z=-5324,yaw=359},
points={
{x=-4322,y=20,z=-65,yaw=81},
{x=286,y=266,z=-5324,yaw=359},
{x=379,y=109,z=-1317,yaw=188},
},
lineStart={x=-4322,y=20,z=-65,yaw=81},
lineFinish={x=286,y=266,z=-5324,yaw=359},
},
},

[LEVEL_CCM]={
[1]={
ctfRed={x=-1475,y=2560,z=-2203,yaw=104},
ctfBlue={x=-5446,y=-1740,z=3619,yaw=126},
points={
{x=-1475,y=2560,z=-2203,yaw=104},
{x=-5446,y=-1740,z=3619,yaw=126},
{x=3013,y=-818,z=601,yaw=304},
},

lineStart={x=4638,y=-4607,z=3077,yaw=287},
lineFinish={x=-1231,y=2560,z=-2479,yaw=82},
musicalSpot={x=4638,y=-4607,z=3077,yaw=287},
floodStart={x=4363,y=-4607,z=3845,yaw=228},
floodGoal={x=-1231,y=2560,z=-2479,yaw=82},
},

[2]={
floodStart={x=-6502,y=-5836,z=-6937,yaw=6},
floodGoal={x=-5720,y=6656,z=-6143,yaw=90},

lineStart={x=-5720,y=6656,z=-6143,yaw=90},
lineFinish={x=-6502,y=-5836,z=-6937,yaw=6},
},
},

[LEVEL_DDD]={
[2]={
ctfRed={x=1547,y=110,z=4273,yaw=48},
ctfBlue={x=6295,y=110,z=4352,yaw=272},
points={
{x=1547,y=110,z=4273,yaw=48},
{x=6295,y=110,z=4352,yaw=272},
{x=3904,y=571,z=1231,yaw=359},
},
lineStart={x=1547,y=110,z=4273,yaw=48},
lineFinish={x=3899,y=571,z=-1187,yaw=358},
},
},

[LEVEL_HMC]={
[1]={
ctfRed={x=-7514,y=2161,z=7475,yaw=134},
ctfBlue={x=-2849,y=1843,z=-6441,yaw=232},
points={
{x=-7514,y=2161,z=7475,yaw=134},
{x=-2849,y=1843,z=-6441,yaw=232},
{x=6500,y=0,z=5128,yaw=242},
},
lineStart={x=-7514,y=2161,z=7475,yaw=134},
lineFinish={x=-2849,y=1843,z=-6441,yaw=232},
musicalSpot={x=6500,y=0,z=5128,yaw=242},

floodStart={x=2400,y=-767,z=-1600,yaw=270},
floodGoal={x=-6400,y=2458,z=-1600,yaw=270},
},
},

[LEVEL_JRB]={
[1]={
ctfRed={x=-6388,y=1126,z=208,yaw=49},
ctfBlue={x=1466,y=1536,z=6938,yaw=233},
points={
{x=-6388,y=1126,z=208,yaw=49},
{x=1466,y=1536,z=6938,yaw=233},
{x=5606,y=-2966,z=-6761,yaw=331},
},
lineStart={x=-6388,y=1126,z=208,yaw=49},
lineFinish={x=1466,y=1536,z=6938,yaw=233},
},
},

[LEVEL_LLL]={
[1]={
ctfRed={x=1111,y=154,z=6228,yaw=214},
ctfBlue={x=3860,y=307,z=-5658,yaw=0},
points={
{x=1111,y=154,z=6228,yaw=214},
{x=-1,y=768,z=-6758,yaw=358},
{x=6631,y=154,z=-3057,yaw=274},
},
lineStart={x=1111,y=154,z=6228,yaw=214},
lineFinish={x=3860,y=307,z=-5658,yaw=0},
},

[2]={
floodStart={x=-1526,y=97,z=615,yaw=147},
floodGoal={x=2221,y=3539,z=-1433,yaw=219},

cvrCell={x=-1526,y=97,z=615,yaw=147},

lineStart={x=-1526,y=97,z=615,yaw=147},
lineFinish={x=2221,y=3539,z=-1433,yaw=219},
},
},

[LEVEL_PSS]={
[1]={
ctfRed={x=4766,y=6144,z=-5647,yaw=271},
ctfBlue={x=-6378,y=-4587,z=4640,yaw=182},
points={
{x=4766,y=6144,z=-5647,yaw=271},
{x=-6378,y=-4587,z=4640,yaw=182},
{x=1883,y=-1482,z=-471,yaw=179},
},
lineStart={x=4766,y=6144,z=-5647,yaw=271},
lineFinish={x=-6378,y=-4587,z=4640,yaw=182},
musicalSpot={x=4766,y=6144,z=-5647,yaw=271},

floodStart={x=-6381,y=-4587,z=4726,yaw=183},
floodGoal={x=4629,y=6144,z=-5637,yaw=270},
},
},

[LEVEL_RR]={
[1]={
ctfRed={x=-2517,y=-1782,z=418,yaw=109},
ctfBlue={x=-1952,y=-4598,z=6672,yaw=120},
points={
{x=-2517,y=-1782,z=418,yaw=109},
{x=-1952,y=-4598,z=6672,yaw=120},
{x=613,y=-1116,z=-3434,yaw=2},
},

lineStart={x=2641,y=-1833,z=2074,yaw=310},
lineFinish={x=-4500,y=1648,z=-100,yaw=270},
musicalSpot={x=-4826,y=3072,z=-5322,yaw=51},
floodStart={x=2641,y=-1833,z=2074,yaw=310},
floodGoal={x=-4500,y=1648,z=-100,yaw=270},
},
},

[LEVEL_SSL]={
[1]={
ctfRed={x=4169,y=0,z=6780,yaw=207},
ctfBlue={x=-6238,y=0,z=-4239,yaw=50},
points={
{x=4169,y=0,z=6780,yaw=207},
{x=-6238,y=0,z=-4239,yaw=50},
{x=-2142,y=0,z=2910,yaw=134},
},
lineStart={x=4169,y=0,z=6780,yaw=207},
lineFinish={x=-6238,y=0,z=-4239,yaw=50},
},

[2]={
floodStart={x=0,y=0,z=5800,yaw=180},
floodGoal={x=500,y=4815,z=-500,yaw=180},
},
},

[LEVEL_SL]={
[1]={
ctfRed={x=2286,y=1024,z=4924,yaw=192},
ctfBlue={x=-4228,y=1090,z=-4533,yaw=39},
points={
{x=2286,y=1024,z=4924,yaw=192},
{x=-4228,y=1090,z=-4533,yaw=39},
{x=2435,y=1536,z=-2527,yaw=326},
},

lineStart={x=5300,y=1024,z=443,yaw=270},
lineFinish={x=-397,y=4352,z=732,yaw=340},
musicalSpot={x=2286,y=1024,z=4924,yaw=192},

floodStart={x=3183,y=1024,z=3551,yaw=193},
floodGoal={x=-397,y=4352,z=732,yaw=340},
},
},

[LEVEL_TTM]={
[1]={
ctfRed={x=91,y=-4332,z=5748,yaw=146},
ctfBlue={x=2069,y=-1548,z=2955,yaw=350},
points={
{x=91,y=-4332,z=5748,yaw=146},
{x=2069,y=-1548,z=2955,yaw=350},
{x=1104,y=2309,z=331,yaw=1},
},
lineStart={x=91,y=-4332,z=5748,yaw=146},
lineFinish={x=1104,y=2309,z=331,yaw=1},
musicalSpot={x=-2778,y=-2154,z=3004,yaw=180},
floodStart={x=105,y=-4332,z=5708,yaw=118},
floodGoal={x=1083,y=2309,z=277,yaw=88},
},
},

[LEVEL_TTC]={
[1]={
ctfRed={x=1311,y=-4822,z=390,yaw=253},
ctfBlue={x=1072,y=-19,z=1095,yaw=227},
points={
{x=1311,y=-4822,z=390,yaw=253},
{x=1072,y=-19,z=1095,yaw=227},
{x=-1286,y=-992,z=-950,yaw=41},
},
lineStart={x=1311,y=-4822,z=390,yaw=253},

lineFinish={x=33,y=6011,z=-1286,yaw=60},
musicalSpot={x=1072,y=-19,z=1095,yaw=227},
floodStart={x=1413,y=-4822,z=212,yaw=198},
floodGoal={x=33,y=6011,z=-1286,yaw=60},
},
},

[LEVEL_THI]={
[1]={
ctfRed={x=-6172,y=-2047,z=-4142,yaw=9},
ctfBlue={x=6500,y=-2559,z=4834,yaw=231},
points={
{x=-6172,y=-2047,z=-4142,yaw=9},
{x=6500,y=-2559,z=4834,yaw=231},
{x=1916,y=-2047,z=-5133,yaw=83},
},
lineStart={x=-6835,y=-2969,z=6770,yaw=100},

lineFinish={x=2581,y=3226,z=-2652,yaw=1},
musicalSpot={x=-6835,y=-2969,z=6770,yaw=100},
floodStart={x=6497,y=-2559,z=5009,yaw=180},
floodGoal={x=2581,y=3226,z=-2652,yaw=1},
},
},

[LEVEL_TOTWC]={
[1]={
musicalSpot={x=1,y=-1940,z=9,yaw=89},
},
},

[LEVEL_VCUTM]={
[1]={
ctfRed={x=-6037,y=-3276,z=1240,yaw=89},
ctfBlue={x=4507,y=0,z=-5544,yaw=270},
points={
{x=-6037,y=-3276,z=1240,yaw=89},
{x=4507,y=0,z=-5544,yaw=270},
{x=-2096,y=-2457,z=-5639,yaw=89},
},

lineStart={x=-6143,y=5734,z=-6143,yaw=0},
lineFinish={x=4507,y=0,z=-5544,yaw=270},
},
},

[LEVEL_WDW]={
[1]={
ctfRed={x=2172,y=0,z=3678,yaw=232},
ctfBlue={x=58,y=2304,z=-2532,yaw=3},
points={
{x=2172,y=0,z=3678,yaw=232},
{x=58,y=2304,z=-2532,yaw=3},
{x=-3271,y=1152,z=675,yaw=119},
},
lineStart={x=2172,y=0,z=3678,yaw=232},

lineFinish={x=-217,y=3840,z=65,yaw=194},
musicalSpot={x=3479,y=0,z=-1174,yaw=318},

floodStart={x=2084,y=0,z=3636,yaw=225},
floodGoal={x=-217,y=3840,z=65,yaw=194},
},
},

[LEVEL_WF]={
[1]={
ctfRed={x=3696,y=256,z=4899,yaw=214},
ctfBlue={x=3140,y=1075,z=-3515,yaw=357},
points={
{x=3696,y=256,z=4899,yaw=214},
{x=3140,y=1075,z=-3515,yaw=357},
{x=-1438,y=2560,z=-1837,yaw=41},
},
lineStart={x=3696,y=256,z=4899,yaw=214},

lineFinish={x=63,y=3584,z=211,yaw=196},

musicalSpot={x=3140,y=1075,z=-3515,yaw=13},
floodStart={x=3071,y=256,z=4843,yaw=153},
floodGoal={x=63,y=3584,z=211,yaw=196},

floodGoalTower={x=300,y=5376,z=0,yaw=0},
},
},
}

modes.SURVEY_SUGGESTED={

[LEVEL_CCM]={
[1]={
ctfRed={x=2825,y=-4607,z=5550,yaw=158,conf="medium",
src="decomp floor search, bottom snowfield north end, on measured floor"},
ctfBlue={x=4800,y=-4607,z=700,yaw=338,conf="medium",
src="decomp floor search, bottom snowfield south end, on measured floor"},
},
},

[LEVEL_CASTLE_COURTYARD]={
[1]={
ctfRed={x=-2980,y=20,z=330,yaw=90,conf="high",
src="macro_wooden_signpost (-3180, 20, 330), on measured floor"},
ctfBlue={x=2980,y=20,z=330,yaw=270,conf="high",
src="macro_wooden_signpost (3180, 20, 330), on measured floor"},
points={
{x=-2980,y=20,z=330,yaw=90,conf="high",
src="macro_wooden_signpost (-3180, 20, 330), on measured floor"},
{x=2980,y=20,z=330,yaw=270,conf="high",
src="macro_wooden_signpost (3180, 20, 330), on measured floor"},
{x=0,y=0,z=-3400,yaw=0,conf="high",
src="on the mirror line, 200 before macro_wooden_signpost (300, 0, -3600), on measured floor"},
},
musicalSpot={x=-14,y=0,z=-201,yaw=179,conf="high",
src="MARIO_POS"},
},
},
}

function modes.home_level(level)
if level~=nil and OF.groups~=nil and type(OF.groups.vanilla_of)=="function"then
return OF.groups.vanilla_of(level)
end
return level
end

function modes.survey_set(level,area)
level=modes.home_level(level)
local host=modes.SURVEYED[level]~=nil and modes.SURVEYED[level][area]or nil
local ours=modes.SURVEY_SUGGESTED~=nil
and modes.SURVEY_SUGGESTED[level]~=nil
and modes.SURVEY_SUGGESTED[level][area]or nil
if host==nil and ours==nil then return nil end
local set={}
for key,value in pairs(host or{})do set[key]=value end
for key,value in pairs(ours or{})do set[key]=value end
return set
end

function modes.survey_source(level,area,key)
level=modes.home_level(level)
local ours=modes.SURVEY_SUGGESTED~=nil
and modes.SURVEY_SUGGESTED[level]~=nil
and modes.SURVEY_SUGGESTED[level][area]or nil
if ours~=nil and ours[key]~=nil then return"suggested"end
local host=modes.SURVEYED[level]~=nil and modes.SURVEYED[level][area]or nil
if host~=nil and host[key]~=nil then return"host"end
return nil
end

function modes.venue_survey(place)
if type(place)~="table"or not OF.util.asks(OF.venues,"survey_for")then
return nil
end
return OF.venues.survey_for(place.level,place.area)
end

function modes.surveyed(place,key,goal)
if type(place)~="table"or key==nil then return nil end
local set=modes.venue_survey(place)
if set==nil then set=modes.survey_set(place.level,place.area)end
if set==nil then return nil end
local found=set[key]
if found==nil or found.noSpawn then return nil end

if goal~=true and modes.spot_refused~=nil and type(found.x)=="number"
and modes.spot_refused(found,place.level,place.area)then return nil end

if OF.util.asks(OF.warp,"land_spot")then
return OF.warp.land_spot({x=found.x,y=found.y,z=found.z,
yaw=found.yaw})
end
return{x=found.x,y=found.y,z=found.z,yaw=found.yaw}
end

function modes.surveyed_list(place,key,want)
if type(place)~="table"or key==nil then return nil end
local out={}
local set=modes.venue_survey(place)
or modes.survey_set(place.level,place.area)
local found=set~=nil and set[key]or nil
if type(found)=="table"then
for _,spot in ipairs(found)do

if not spot.noSpawn and not(modes.spot_refused~=nil
and modes.spot_refused(spot,place.level,place.area))then
local one={x=spot.x,y=spot.y,z=spot.z,yaw=spot.yaw}
if OF.util.asks(OF.warp,"land_spot")then
one=OF.warp.land_spot(one)
end
out[#out+1]=one
end
end
end
if type(want)=="number"and#out<want then
local more=modes.derived_spots(place,want-#out,out)
for _,spot in ipairs(more or{})do table.insert(out,spot)end
local current=modes.current()
if#out<want and current~=nil and current.openCourses==true then
out=modes.fill_round(out,want)
end
end
if out[1]==nil then return nil end
return out
end

do
local DERIVE={
DROP=400,
LIFT=100,
FLAT=0.8,
WADE=100,
HEADROOM=200,
WALL_CLEAR=80,
TRUNK_CLEAR=60,
SPACING=300,
MOST=800,
FILL_GAP=200,
FILL_RADII={400,250},

LISTS={"OBJ_LIST_DESTRUCTIVE","OBJ_LIST_GENACTOR","OBJ_LIST_PUSHABLE",
"OBJ_LIST_LEVEL","OBJ_LIST_DEFAULT","OBJ_LIST_SURFACE",
"OBJ_LIST_POLELIKE","OBJ_LIST_SPAWNER"},
}

local derivedSeen={}

local function derived_candidates()
local list={}
local np=gNetworkPlayers[0]
if np~=nil then
for _,spot in ipairs(modes.course_ground(np.currLevelNum,
np.currAreaIndex))do
local one={x=spot.x,y=spot.y,z=spot.z}
if OF.util.asks(OF.warp,"land_spot")then
one=OF.warp.land_spot(one)
end
table.insert(list,one)
end
end
local m=gMarioStates[0]
local area=m~=nil and m.area or nil
local info=area~=nil and area.objectSpawnInfos or nil
while info~=nil and#list<DERIVE.MOST do
local at=info.startPos
if at~=nil then
local one={x=at.x,y=at.y,z=at.z}
if OF.util.asks(OF.warp,"land_spot")then
one=OF.warp.land_spot(one)
end
table.insert(list,one)
end
info=info.next
end
local first=OF.util.binding("obj_get_first")
local nextOf=OF.util.binding("obj_get_next")
if first==nil or nextOf==nil then return list end
local ours=COOP_OBJ_FLAG_LUA or 0x2
for _,name in ipairs(DERIVE.LISTS)do
local listId=_G[name]
local o=listId~=nil and first(listId)or nil
while o~=nil and#list<DERIVE.MOST do
if o.activeFlags~=0 and not OF.util.has_flag(o.coopFlags,ours)then
local one
if o.setHome~=nil and o.setHome~=0 then
one={x=o.oHomeX,y=o.oHomeY,z=o.oHomeZ}
else
one={x=o.oPosX,y=o.oPosY,z=o.oPosZ}
end

if name=="OBJ_LIST_POLELIKE"and(tonumber(o.hitboxRadius)or 0)>0 then
local out=o.hitboxRadius+DERIVE.TRUNK_CLEAR+20
local yaw=tonumber(o.oFaceAngleYaw)or 0
one.x,one.z=one.x+sins(yaw)*out,one.z+coss(yaw)*out
end
table.insert(list,one)
end
o=nextOf(o)
end
end
return list
end

function modes.in_a_trunk(x,y,z)
local first=OF.util.binding("obj_get_first")
local nextOf=OF.util.binding("obj_get_next")
if first==nil or nextOf==nil or OBJ_LIST_POLELIKE==nil then return false end
local o,n=first(OBJ_LIST_POLELIKE),0
while o~=nil and n<256 do
n=n+1
local r=tonumber(o.hitboxRadius)or 0
if r>0 and o.activeFlags~=0 and type(o.oPosX)=="number"
and(type(y)~="number"or math.abs((tonumber(o.oPosY)or y)-y)<300)then
local want=r+DERIVE.TRUNK_CLEAR
if(x-o.oPosX)^2+(z-o.oPosZ)^2<want*want then return true end
end
o=nextOf(o)
end
return false
end

local function derived_ground(spot)
local findFloor=OF.util.binding("find_floor")
if findFloor==nil or type(spot.y)~="number"then return nil,"no floor query"end
local ok,height,floor=pcall(findFloor,spot.x,spot.y+DERIVE.LIFT,spot.z)
if not ok or floor==nil or type(height)~="number"then return nil,"void"end
local np=gNetworkPlayers[0]
if np~=nil and modes.kept_out(np.currLevelNum,spot.x,height,spot.z,np.currAreaIndex)then
return nil,"kept out"
end
if spot.y-height>DERIVE.DROP then return nil,"in the air"end
if modes.in_a_trunk(spot.x,height,spot.z)then return nil,"in a trunk"end
if floor.object~=nil then return nil,"a platform"end
if OF.util.asks(OF.ground,"leanable")and not OF.ground.leanable(floor.type)then
return nil,"hazard floor"
end
if floor.normal==nil or(floor.normal.y or 0)<DERIVE.FLAT then
return nil,"a slope"
end
local water=OF.util.optional("find_water_level",nil,spot.x,spot.z)
if type(water)=="number"and water>height+DERIVE.WADE then
return nil,"under water"
end
local ceiling=OF.util.optional("find_ceil_height",nil,spot.x,height+80,spot.z)
if type(ceiling)=="number"and ceiling-height<DERIVE.HEADROOM then
return nil,"no headroom"
end

if collision_find_surface_on_ray~=nil then
for _,d in ipairs({{1,0},{-1,0},{0,1},{0,-1}})do
local info=collision_find_surface_on_ray(spot.x,height+60,spot.z,
d[1]*DERIVE.WALL_CLEAR,0,d[2]*DERIVE.WALL_CLEAR)
local surf=info~=nil and info.surface or nil
if surf~=nil and surf.normal~=nil and math.abs(surf.normal.y or 0)<0.3 then
return nil,"against a wall"
end
end
end
return{x=spot.x,y=height,z=spot.z,yaw=0}
end

modes.DERIVE_KEEP_OUT={
[LEVEL_CASTLE_GROUNDS or-1]={below=-400,
circles={{x=2384,z=1961,r=450}}},
[LEVEL_TTM or-1]={circles={{x=7300,z=1300,r=700,area=1}}},
[LEVEL_WF or-1]={circles={{x=3462,z=-3314,r=300,area=1},
{x=3462,z=-1545,r=320,area=1}}},

[LEVEL_CCM or-1]={circles={{x=-2500,z=-2550,r=1150,area=1,low=-2800,high=-700}}},
}

modes.KEEP_OUT_ROWS={
[LEVEL_CASTLE or-1]={[1]={low=200,high=900,rows={
{-2450,-2350,2275,3625},{-2350,-2250,2275,3725},{-2250,-2150,2275,3825},
{-2150,-2050,2275,3925},{-2050,-1950,2275,4025},{-1950,-1850,2275,4125},
{-1850,-1750,2275,4225},{-1750,-1650,3425,4325},{-1650,-1550,3525,4425},
{-1550,-1450,3625,4525},{-1450,-1350,3725,4625},{-1350,-1250,3825,4725},
{-1250,-1150,3925,4825},{-1150,-1050,4025,4775},{-1050,-950,4125,4675},
{-950,-850,4225,4575},{-850,-750,4325,4475},{-550,150,4325,4725},
{350,450,4325,4475},{450,550,4225,4575},{550,650,4125,4675},
{650,750,4025,4775},{750,850,3925,4825},{850,950,3825,4725},
{950,1050,3725,4625},{1050,1150,3625,4525},{1150,1250,3525,4425},
{1250,1350,3425,4325},{1350,1450,2275,4225},{1450,1550,2275,4125},
{1550,1650,2275,4025},{1650,1750,2275,3925},{1750,1850,2275,3825},
{1850,1950,2275,3725},{1950,2050,2275,3625},
}}},
}
function modes.kept_out(level,x,y,z,area)
if type(x)~="number"or type(z)~="number"then return false end
level=modes.home_level(level)
local rooms=level~=nil and modes.KEEP_OUT_ROWS[level]or nil
local band=rooms~=nil and rooms[area or 1]or nil
if band~=nil and(type(y)~="number"or(y>=band.low and y<=band.high))then
for _,r in ipairs(band.rows)do
if z>=r[1]and z<r[2]and x>=r[3]and x<=r[4]then return true end
end
end
local rule=level~=nil and modes.DERIVE_KEEP_OUT[level]or nil
if rule==nil then return false end
if rule.below~=nil and type(y)=="number"and y<rule.below then return true end
for _,c in ipairs(rule.circles or{})do
if(c.area==nil or area==nil or c.area==area)
and(type(y)~="number"or((c.low==nil or y>=c.low)and(c.high==nil or y<=c.high)))
and(x-c.x)^2+(z-c.z)^2<=c.r*c.r then return true end
end
return false
end

function modes.spot_refused(spot,level,area)
if type(spot)~="table"or type(spot.x)~="number"or type(spot.z)~="number"then return true end
if modes.kept_out(level,spot.x,spot.y,spot.z,area)then return true end
local np=gNetworkPlayers[0]
if np==nil or np.currLevelNum~=level or(area~=nil and np.currAreaIndex~=area)then return false end

if modes.in_a_trunk(spot.x,spot.y,spot.z)then return true end
if type(spot.y)~="number"then return false end
local findFloor=OF.util.binding("find_floor")
if findFloor==nil then return false end
local ok,height,floor=pcall(findFloor,spot.x,spot.y+DERIVE.LIFT,spot.z)

if not ok or floor==nil or type(height)~="number"then return false end
if math.abs(height-spot.y)>DERIVE.LIFT then return false end

if floor.type==(SURFACE_CLOSE_CAMERA or 0x000B)then return false end
if OF.util.asks(OF.ground,"leanable")and not OF.ground.leanable(floor.type)then return true end
return false
end
function modes.spots_allowed(list,level,area)
local out={}
for _,spot in ipairs(list or{})do
if not modes.spot_refused(spot,level,area)then out[#out+1]=spot end
end
return out
end

modes.WAYS_OUT={"id_bhvCannonClosed","id_bhvCannon","id_bhvDoor","id_bhvDoorWarp",
"id_bhvStarDoor","id_bhvWarpPipe","id_bhvWarp","id_bhvFadingWarp",
"id_bhvSwimmingWarp","id_bhvInstantActiveWarp","id_bhvCastleFloorTrap",
"id_bhvSpinAirborneWarp","id_bhvAirborneWarp","id_bhvDeathWarp"}
local WAY_OUT_CLEAR=400
function modes.ways_out_here()
local holes={}
local first=OF.util.binding("obj_get_first_with_behavior_id")
local nextOf=OF.util.binding("obj_get_next_with_same_behavior_id")
if first==nil or nextOf==nil then return holes end
for _,name in ipairs(modes.WAYS_OUT)do
local id=_G[name]
local o=id~=nil and first(id)or nil
while o~=nil do
if o.activeFlags~=0 then
holes[#holes+1]={x=o.oPosX,z=o.oPosZ}
end
o=nextOf(o)
end
end
return holes
end
function modes.near_way_out(holes,x,z)
for _,h in ipairs(holes or{})do
if(x-h.x)^2+(z-h.z)^2<=WAY_OUT_CLEAR*WAY_OUT_CLEAR then return true end
end
return false
end

local function derived_gap(a,b)
local dx,dy,dz=a.x-b.x,a.y-b.y,a.z-b.z
return dx*dx+dy*dy+dz*dz
end

function modes.derived_spots(place,want,seeds)
if type(place)~="table"then return nil,nil end
local key=tostring(place.level)..":"..tostring(place.area)
if not modes.in_place_room({x=0,level=place.level,area=place.area})then
return nil,derivedSeen[key]
end

local ground={}
local cells={}
local holes=modes.ways_out_here()
for _,spot in ipairs(derived_candidates())do
local stood=derived_ground(spot)
if stood~=nil and modes.near_way_out(holes,stood.x,stood.z)then stood=nil end
if stood~=nil then
local cell=math.floor(stood.x/100)..":"..math.floor(stood.y/100)
..":"..math.floor(stood.z/100)
if not cells[cell]then
cells[cell]=true
table.insert(ground,stood)
end
end
end

local seeded=0
local near={}
for _,seed in ipairs(seeds or{})do
if type(seed)=="table"and type(seed.x)=="number"then
seeded=seeded+1
for index,spot in ipairs(ground)do
local gap=derived_gap(spot,seed)
if near[index]==nil or gap<near[index]then near[index]=gap end
end
end
end
local opening=seeded==0
if opening and ground[1]~=nil then

local cx,cz=0,0
for _,spot in ipairs(ground)do cx,cz=cx+spot.x,cz+spot.z end
cx,cz=cx/#ground,cz/#ground
for index,spot in ipairs(ground)do
near[index]=(spot.x-cx)^2+(spot.z-cz)^2
end
end
local floorGap=DERIVE.SPACING*DERIVE.SPACING
local picks,gaps={},{}
while true do
local at=nil
for index=1,#ground do
if near[index]~=nil and(at==nil or near[index]>near[at])then
at=index
end
end
if at==nil then break end
if opening and picks[1]==nil then

gaps[1]=math.huge
else
if near[at]<floorGap then break end

gaps[#picks+1]=math.sqrt(near[at])
end
local pick=ground[at]
table.insert(picks,pick)
near[at]=nil
for index=1,#ground do
if near[index]~=nil then
local gap=derived_gap(ground[index],pick)
if(opening and#picks==1)or gap<near[index]then
near[index]=gap
end
end
end
end

derivedSeen[key]={found=#ground,room=#picks,gaps=gaps,
seeded=seeded}
local out={}
for index=1,math.min(want or 0,#picks)do
local pick=picks[index]
out[index]={x=pick.x,y=pick.y,z=pick.z,yaw=pick.yaw}
end
local rating=derivedSeen[key]
return out,{found=rating.found,room=rating.room,seeded=seeded,
gaps={table.unpack(gaps)}}
end

function modes.fill_round(list,want)
local out={}
for index,spot in ipairs(list or{})do out[index]=spot end
if type(want)~="number"then return out end
local clear=DERIVE.FILL_GAP*DERIVE.FILL_GAP
for _,radius in ipairs(DERIVE.FILL_RADII)do
local anchor=1
while#out<want and out[anchor]~=nil do
local from=out[anchor]
for bearing=0,7 do
if#out>=want then break end
local angle=bearing*math.pi/4
local stood=derived_ground({
x=from.x+radius*math.cos(angle),y=from.y,
z=from.z+radius*math.sin(angle)})
local free=stood~=nil
for _,taken in ipairs(out)do
if free and derived_gap(stood,taken)<clear then
free=false
end
end
if free then table.insert(out,stood)end
end
anchor=anchor+1
end
end
return out
end
end

do

local POINT_LOW=-32768
local POINT_SPAN=65535
local DIGITS=64

local ALPHABET=
"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local VALUE_OF={}
for index=1,#ALPHABET do
VALUE_OF[ALPHABET:sub(index,index)]=index-1
end

local function pack_axis(value,out)
local whole=math.floor(OF.util.clamp(
(tonumber(value)or 0)-POINT_LOW,0,POINT_SPAN)+0.5)
local d1=math.floor(whole/(DIGITS*DIGITS))%DIGITS
local d2=math.floor(whole/DIGITS)%DIGITS
local d3=whole%DIGITS
table.insert(out,ALPHABET:sub(d1+1,d1+1))
table.insert(out,ALPHABET:sub(d2+1,d2+1))
table.insert(out,ALPHABET:sub(d3+1,d3+1))
end

function modes.pack_points(list)
if type(list)~="table"then return""end
local out={}
for _,spot in ipairs(list)do
if type(spot)=="table"and type(spot.x)=="number"
and type(spot.y)=="number"and type(spot.z)=="number"then
pack_axis(spot.x,out)
pack_axis(spot.y,out)
pack_axis(spot.z,out)
end
end
return table.concat(out)
end

local function unpack_axis(str,at)
local d1=VALUE_OF[str:sub(at,at)]
local d2=VALUE_OF[str:sub(at+1,at+1)]
local d3=VALUE_OF[str:sub(at+2,at+2)]
if d1==nil or d2==nil or d3==nil then return nil end
return(d1*DIGITS*DIGITS+d2*DIGITS+d3)+POINT_LOW
end

function modes.unpack_points(str)
local out={}
if type(str)~="string"then return out end
local at=1
while at+8<=#str do
local x=unpack_axis(str,at)
local y=unpack_axis(str,at+3)
local z=unpack_axis(str,at+6)
if x==nil or y==nil or z==nil then break end
table.insert(out,{x=x,y=y,z=z})
at=at+9
end
return out
end
end

modes.PLACE_HEIGHT=600

modes.JUDGE_TRAIL=16
modes.JUDGE_MOST=4
modes.ownTrail={}
modes.ownTrailAt=0
modes.judging=false

function modes.judge_lag_frames()
local delays={}
for i=1,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
local ping=np~=nil and np.connected and tonumber(np.ping)or nil
if ping~=nil and ping>0 and ping<1000 then delays[#delays+1]=ping/2 end
end
if#delays==0 then return 0 end
table.sort(delays)
local median=delays[math.floor((#delays+1)/2)]

return math.max(0,math.min(modes.JUDGE_MOST,modes.JUDGE_TRAIL-1,math.floor(median/(1000/30))))
end

function modes.note_own_trail()
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
modes.ownTrailAt=modes.ownTrailAt%modes.JUDGE_TRAIL+1
local slot=modes.ownTrail[modes.ownTrailAt]
if slot==nil then
slot={}
modes.ownTrail[modes.ownTrailAt]=slot
end
slot.x,slot.y,slot.z=m.pos.x,m.pos.y,m.pos.z
end

function modes.judge_pos(localIndex)
local m=gMarioStates[localIndex or 0]
if m==nil or m.pos==nil then return nil end
if(localIndex or 0)~=0 or not modes.judging or not OF.util.is_host()then return m.pos end
local lag=modes.judge_lag_frames()
if lag<=0 or modes.ownTrailAt==0 then return m.pos end
local at=(modes.ownTrailAt-lag-1)%modes.JUDGE_TRAIL+1
return modes.ownTrail[at]or m.pos
end

function modes.distance_to_place(spot,localIndex)
if not modes.in_place_room(spot,localIndex)then return nil end
local pos=modes.judge_pos(localIndex or 0)
if pos==nil then return nil end
if OF.util.on_planet()then
local across,over=OF.util.place_gap(pos.x,pos.y,pos.z,spot.x or 0,spot.y or 0,spot.z or 0)
if across==math.huge or math.abs(over)>(spot.height or modes.PLACE_HEIGHT)then return nil end
return across
end
local dy=math.abs(pos.y-(spot.y or 0))
if dy>(spot.height or modes.PLACE_HEIGHT)then return nil end
local dx=pos.x-(spot.x or 0)
local dz=pos.z-(spot.z or 0)
return math.sqrt(dx*dx+dz*dz)
end

function modes.at_place(spot,radius,localIndex)
local distance=modes.distance_to_place(spot,localIndex)
if distance==nil then return false end
return distance<=(radius or 0)
end

function modes.mark_place(name,model,spot,spin)
if not modes.in_place_room(spot)then
modes.hide_token(name)
return nil
end
return modes.show_token(name,model,spot,spin)
end

function modes.flag_token(name,at,spin)
local token=modes.show_token(name,E_MODEL_KOOPA_FLAG,at,spin,
id_bhvKoopaFlag)
if token~=nil then
token.oInteractType=0
token.oIntangibleTimer=-1
token.oTimer=0
end
return token
end

modes.TEAM_FLAG_MODEL="of_tflag_geo"
modes.TEAM_FLAG_COLOURS={"white","red","blue","green","yellow"}
modes.TEAM_FLAG_WHITE={r=236,g=236,b=228}
modes.TEAM_FLAG_WAVE=30
modes.TEAM_FLAG_WIND=0x2000
modes.TEAM_FLAG_DRIFT=0x0180

function modes.team_flag_colour(side)
for index,key in ipairs(modes.TEAM_FLAG_COLOURS)do
if key==side then return index-1 end
end
return 0
end

function modes.team_flag_seed(name)
local seed=0
for i=1,#(name or"")do seed=(seed*31+string.byte(name,i))%9973 end
return seed
end

function modes.team_flag_case(side,frame)
local wave=modes.TEAM_FLAG_WAVE
return modes.team_flag_colour(side)*wave+math.floor(frame or 0)%wave
end

local teamFlagModel=nil
function modes.forget_flag_model()teamFlagModel=nil end
function modes.team_flag_model()
if teamFlagModel==nil then
local id=OF.util.optional("smlua_model_util_get_id",nil,modes.TEAM_FLAG_MODEL)
teamFlagModel=(type(id)=="number"and id~=(E_MODEL_ERROR_MODEL or-1))and id or false
end
return teamFlagModel or nil
end

function modes.team_flag(name,at,side)
local model=modes.team_flag_model()
if model==nil then return modes.flag_token(name,at)end
local token=modes.show_token(name,model,at,nil,id_bhvStaticObject)
if token~=nil then
token.oInteractType=0
token.oIntangibleTimer=-1
local t=(OF.util.optional("get_global_timer",0)or 0)+modes.team_flag_seed(name)
token.oAnimState=modes.team_flag_case(side,t)
token.oFaceAnglePitch,token.oFaceAngleRoll=0,0
token.oFaceAngleYaw=math.floor(modes.TEAM_FLAG_WIND
+math.sin(t*2*math.pi/210)*modes.TEAM_FLAG_DRIFT)%0x10000
end
return token
end

function modes.mark_flag(name,at,spin,side)
if not modes.in_place_room(at)then
modes.hide_token(name)
return nil
end
if side~=nil then return modes.team_flag(name,at,side)end
return modes.flag_token(name,at,spin)
end

modes.BOBOMB_ANIMS="bobomb_seg8_anims_0802396C"
modes.BOBOMB_WALK,modes.BOBOMB_CARRIED=0,1

do

local obj_init_animation_with_accel_and_sound=OF.bind("obj_init_animation_with_accel_and_sound")
function modes.pose_bobomb(token,anim,rate)
if token==nil then return nil end
local flag=OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1
if not OF.util.has_flag(token.oFlags or 0,flag)then
token.oFlags=(token.oFlags or 0)+flag
end
if token.oAnimations==nil then
local anims=gObjectAnimations~=nil and gObjectAnimations[modes.BOBOMB_ANIMS]or nil
if anims~=nil then
token.oAnimations=anims
OF.util.optional("obj_scale",nil,token,1.0)
end
end
if token.oAnimations~=nil then
obj_init_animation_with_accel_and_sound(
token,anim or modes.BOBOMB_WALK,rate or 1.0)
end
token.oFaceAnglePitch=0
token.oFaceAngleRoll=0
return token
end
end

function modes.is_out(localIndex)
if not modes.is_running()then return false end
return modes.OUT_ROLES[modes.role(localIndex)]==true
end

function modes.survived(localIndex)
return modes.OUT_ROLES[modes.role(localIndex)]~=true
end

modes.URGENT_SECONDS=10
modes.LOUD_SECONDS=5

function modes.has_deadline()
local mode=modes.current()
if mode==nil or mode.countsUp then return false end
return(gGlobalSyncTable.ofGmLimit or 0)>0
end

local function left_after(elapsed)
local limit=gGlobalSyncTable.ofGmLimit or 0
if limit<=0 then return nil end
return math.max(0,limit-(elapsed or 0))
end

hook_on_sync_table_change(gGlobalSyncTable,"ofGmCount",0,
function(tag,oldVal,newVal)

if OF.util.asks(OF.guard,"repair")and OF.guard.repair("ofGmCount")then return end
if newVal==oldVal then return end

if type(newVal)~="number"or newVal<1 then return end

modes.hear_the_count(newVal)
end)

hook_on_sync_table_change(gGlobalSyncTable,"ofGmElapsed",0,
function(tag,oldVal,newVal)

if OF.util.asks(OF.guard,"repair")and OF.guard.repair("ofGmElapsed")then return end
if newVal==oldVal then return end

modes.elapsed_seen(newVal)

if modes.is_running()and type(newVal)=="number"
and modes.liveAt~=nil then
settle_round_origin()
end

modes.hazard_note(newVal)

if modes.state()~=modes.ACTIVE then return end
if not modes.has_deadline()then return end

modes.hear_the_clock(left_after(newVal))
end)

local holdSpoken=nil

function modes.forget_the_hold()
holdSpoken=nil
end

function modes.count_the_hold(left)
if type(left)~="number"then
holdSpoken=nil
return nil
end
left=math.floor(left)
local was=holdSpoken
holdSpoken=left

if was==nil or left==was then return nil end
if left<=0 then

if was<=0 then return nil end
return modes.release()
end

if left>modes.LOUD_SECONDS then return nil end
return modes.round_sound(modes.count_sound(left))
end

do

function modes.hears_round()
if modes.state()==modes.OFF then return false end

return OF.groups.of(0)==OF.groups.MODE
end

function modes.round_sound(sound)
if sound==nil then return nil end
if not modes.hears_round()then return nil end
OF.sounds.play(sound)
return sound
end

function modes.round_sound_from(obj,sound)
if sound==nil then return nil end
if not modes.hears_round()then return nil end

if OF.util.asks(OF.sounds,"play_from")then
OF.sounds.play_from(obj,sound)
else
OF.sounds.play(sound)
end
return sound
end

modes.HEAR_ALL_BITS=(SOUND_NO_VOLUME_LOSS or 0x1000000)|(SOUND_NO_PRIORITY_LOSS or 0x4000000)
function modes.hears_all(mode)
if mode==nil then return false end
local h=mode.hearsAll
if type(h)=="function"then
local ok,yes=pcall(h)
return ok and yes==true
end
return h==true
end
function modes.hears_all_now()
if modes.state()==modes.OFF then return false end
if not modes.hears_all(modes.current())then return false end
return modes.hears_round()
end
function modes.hears_all_bits(soundBits)
if type(soundBits)~="number"then return nil end
if(soundBits&modes.HEAR_ALL_BITS)==modes.HEAR_ALL_BITS then return nil end
if not modes.hears_all_now()then return nil end
return soundBits|modes.HEAR_ALL_BITS
end

function modes.hears_all_list()
local out={}
for _,mode in ipairs(modes.LIST or{})do
if mode.hearsAll==true or type(mode.hearsAll)=="function"then out[#out+1]=mode.key end
end
table.sort(out)
return out
end

modes.soundFrame=0
local soundLast={}

function modes.round_sound_throttled(key,gap,sound,obj)
if sound==nil or key==nil then return nil end
local last=soundLast[key]
if last~=nil and modes.soundFrame-last<(gap or 15)then return nil end
local played
if obj~=nil then
played=modes.round_sound_from(obj,sound)
else
played=modes.round_sound(sound)
end
if played~=nil then soundLast[key]=modes.soundFrame end
return played
end

modes.CLIMB_SECONDS=3
function modes.count_sound(seconds)
if type(seconds)~="number"or seconds<1 then return nil end
seconds=math.floor(seconds)
if seconds>modes.CLIMB_SECONDS then return OF.sounds.COUNT end
if SOUND_MENU_COLLECT_RED_COIN==nil then return OF.sounds.COUNT end

local rung=8-seconds+1
return SOUND_MENU_COLLECT_RED_COIN+((8-rung)<<16)
end

local heldCount=nil

modes.LAND_FRAMES=15
local sinceLanded=999
function modes.ears_settling()
if sinceLanded<modes.LAND_FRAMES then return true end
local np=gNetworkPlayers[0]
if np~=nil and np.currAreaSyncValid==false then return true end
local net=OF.net
if net~=nil and(net.pendingWarp~=nil or net.pendingTarget~=nil
or net.pendingPos~=nil)then
return true
end

local G=OF.groups
if OF.util.asks(G,"arrived")and OF.util.asks(G,"mine")
and G.mine()~=G.FREE and not G.arrived()then
return true
end
return false
end

function modes.hear_the_count(seconds)
if modes.state()==modes.OFF or modes.ears_settling()then
heldCount=seconds
return nil
end
heldCount=nil

local played=modes.round_sound(modes.count_sound(seconds))
if played==nil then heldCount=seconds end
return played
end

function modes.hear_the_held_count()
if sinceLanded<999 then sinceLanded=sinceLanded+1 end
if heldCount==nil or modes.state()~=modes.COUNTDOWN then return nil end
if modes.ears_settling()then return nil end
local now=tonumber(gGlobalSyncTable.ofGmCount)
heldCount=nil
if now==nil or now<1 then return nil end
local played=modes.round_sound(modes.count_sound(now))

if played==nil then heldCount=now end
return played
end

function modes.landed_now()
sinceLanded=0
end
hook_event(HOOK_ON_LEVEL_INIT,function()modes.landed_now()end)
hook_event(HOOK_UPDATE,function()modes.hear_the_held_count()end)

function modes.sound_go()
local a=modes.round_sound(OF.sounds.GO)
local b=modes.round_sound(OF.sounds.SHOT)
return a or b
end

local released=false
function modes.release()
if released then return nil end
if not modes.is_running()then return nil end
released=true
return modes.round_sound(OF.sounds.SHOT)
end

local clockLeft=nil
local finished=false

function modes.clock_sound(left)
if type(left)~="number"or left<1 then return nil end
if left>modes.URGENT_SECONDS then return nil end
if left<=modes.LOUD_SECONDS then return OF.sounds.CLOCK_LAST end
return OF.sounds.CLOCK
end

function modes.hear_the_clock(left)
if modes.state()~=modes.ACTIVE or not modes.has_deadline()then
clockLeft=nil
return nil
end
clockLeft=left
if left==nil or left>0 or finished then return nil end
finished=true
return modes.round_sound(OF.sounds.FINISH)
end

function modes.hear_the_end(oldState,newState)
if oldState~=modes.ACTIVE then return nil end
if newState~=modes.MOMENT and newState~=modes.RESULTS then return nil end
if finished then return nil end
finished=true
return modes.round_sound(OF.sounds.FINISH)
end

modes.CUE_GAP=15
modes.CUES={
hazard="WARN",good="GOT_ONE",bad="CAUGHT",
out="POOF",chime="CHIME",

go="GO",
}
function modes.cue(kind,obj,key,left)
if kind=="tick"then return modes.tick_down(left)end
local name=modes.CUES[kind]
if name==nil then return nil end
local sound=OF.sounds[name]
if sound==nil then return nil end
return modes.round_sound_throttled(key or("cue:"..kind),
modes.CUE_GAP,sound,obj)
end

function modes.tick_down(left)
if modes.state()~=modes.ACTIVE then return nil end
return modes.round_sound(modes.clock_sound(left))
end

function modes.round_sounds_update()
modes.soundFrame=modes.soundFrame+1
if modes.state()~=modes.ACTIVE then return nil end
if not modes.has_deadline()then return nil end
local left=modes.time_left()
if left~=clockLeft then modes.hear_the_clock(left)end
return modes.round_sound(modes.clock_sound(clockLeft))
end

modes.OUT_GAP=10
modes.CHIME_GAP=45
modes.TAGGER_RANGE=1200

local function in_my_room(localIndex)
local here,there=gNetworkPlayers[0],gNetworkPlayers[localIndex]
if here==nil or there==nil or not there.connected then return false end
return there.currLevelNum==here.currLevelNum
and there.currAreaIndex==here.currAreaIndex
and there.currActNum==here.currActNum
end

function modes.catcher_of(victim)
local mode=modes.current()
if mode==nil or type(mode.catchers)~="table"then return nil end
local best,bestDistance=nil,modes.TAGGER_RANGE
for i=0,MAX_PLAYERS-1 do
if i~=victim and mode.catchers[modes.role(i)]==true
and in_my_room(i)then
local distance=modes.distance(i,victim)
if distance~=nil and distance<=bestDistance then
best,bestDistance=i,distance
end
end
end
return best
end

function modes.is_catch(oldRole,newRole)
if oldRole==nil or oldRole==""or oldRole==modes.WAITING then
return false
end
if modes.OUT_ROLES[oldRole]==true then return false end
if modes.OUT_ROLES[newRole]==true then return true end
local mode=modes.current()
local catchers=mode~=nil and mode.catchers or nil
return type(catchers)=="table"and catchers[newRole]==true
and catchers[oldRole]~=true
end

function modes.hear_role(localIndex,oldRole,newRole)
if not modes.is_running()then return nil end
if not modes.is_catch(oldRole,newRole)then return nil end
if not modes.hears_round()then return nil end
local played={}
local m=gMarioStates[localIndex]
if m~=nil and in_my_room(localIndex)then
played.where=modes.round_sound_throttled("out"..localIndex,
modes.OUT_GAP,OF.sounds.POOF,m.marioObj)
end
local tagger=modes.catcher_of(localIndex)
if localIndex==0 then
played.mine=modes.round_sound(OF.sounds.CAUGHT)
elseif tagger==0 then
played.mine=modes.round_sound(OF.sounds.GOT_ONE)
else
local mode=modes.current()
if mode~=nil and mode.catchChime==true then
played.chime=modes.round_sound_throttled("chime",
modes.CHIME_GAP,OF.sounds.CHIME)
end
end
return played
end

local sideSeen=nil
function modes.hear_sides(red,blue,...)
local now=nil
if type(red)=="table"then
now={}
for key,value in pairs(red)do
if type(value)=="number"then now[key]=value end
end
elseif type(red)=="number"and type(blue)=="number"then
now={red=red,blue=blue}
local more={...}
local all=OF.util.asks(OF.teams,"count")and OF.teams.ALL or{}
for index=3,#all do
if type(more[index-2])=="number"then now[all[index].key]=more[index-2]end
end
end
if modes.state()~=modes.ACTIVE or now==nil then
sideSeen=nil
return nil
end
local was=sideSeen
sideSeen=now
if was==nil then return nil end
local scored=nil
local order=OF.util.asks(OF.teams,"count")and OF.teams.ALL
or{{key="red"},{key="blue"}}
for _,team in ipairs(order)do
local key=team.key
if scored==nil and now[key]~=nil and was[key]~=nil and now[key]>was[key]then
scored=key
end
end
if scored==nil then return nil end
local mine=OF.util.asks(OF.teams,"of")and OF.teams.of(0)or""
if mine==scored then return modes.round_sound(OF.sounds.GOT_ONE)end
if mine~=nil and mine~=""then return modes.round_sound(OF.sounds.CAUGHT)end
return modes.round_sound(OF.sounds.CHIME)
end

function modes.forget_round_sounds()
released=false
clockLeft=nil
finished=false
soundLast={}
sideSeen=nil
end

function modes.hear_the_state(oldState,newState)
if newState==modes.OFF or newState==modes.COUNTDOWN then modes.forget_streams()end
modes.hear_the_end(oldState,newState)
modes.forget_round_sounds()

if modes.forget_watch~=nil then modes.forget_watch()end

modes.forget_hit_claims()

if newState==modes.OFF or newState==modes.COUNTDOWN then modes.forget_claims()end
local held=heldCount
heldCount=nil
if newState==modes.COUNTDOWN and held~=nil
and gGlobalSyncTable.ofGmCount==held then

if modes.ears_settling()then
heldCount=held
return nil
end

local played=modes.round_sound(modes.count_sound(held))
if played==nil then heldCount=held end
return played
end
return nil
end
end

local countdownDigit=nil
local countdownPhase=0

local PULSE_FROM=3

function modes.reset_countdown_pulse()
countdownDigit=nil
countdownPhase=0
modes.cardFrames=nil
end

modes.COUNT_PHASE_MAX=29
function modes.count_held()
if not OF.util.asks(OF.transition,"any_up")then return false end
for _,e in ipairs(modes.participants())do
local np=e.np

if np~=nil and np.globalIndex~=0 and OF.transition.any_up({e})then return true end
end
return false
end

function modes.round_count_frames(mode)
local kept=modes.cardFrames
local key=mode~=nil and mode.key or""
if kept~=nil and kept.key==key then return kept.frames end
local frames=modes.countdown_frames(mode)
modes.cardFrames={key=key,frames=frames}
return frames
end

function modes.countdown_pulse()
return countdownDigit,countdownPhase
end

modes.INTRO={since=nil,last=nil}

local function intro_age()
local now=OF.hud.now()
local st=modes.INTRO
if st.last==nil or now-st.last>2 then st.since=now end
st.last=now
return now-(st.since or now)
end

function modes.rules_hint()
return{{"pause",OF.lang.t("Controls & rules")}}
end

function modes.fair_brief_line()
local brief=OF.util.asks(OF.fair,"brief")and OF.fair.brief()or nil
if brief==nil or#brief.order==0 then return nil end
local parts={}
for i,gi in ipairs(brief.order)do
if i>4 then
parts[#parts+1]=OF.lang.fill("and @ more",tostring(#brief.order-4))
break
end
local li=OF.util.local_from_global(gi)
local np=li~=nil and gNetworkPlayers[li]or nil
if np~=nil and np.name~=nil then
parts[#parts+1]=OF.lang.fill("@, @ time this session",OF.util.display_name(np.name),
OF.fair.ordinal(brief.holders[gi]or 0))
end
end
if#parts==0 then return nil end
local first=OF.util.local_from_global(brief.order[1])
local role=first~=nil and modes.role(first)or""
local head=role~=""and(OF.lang.t(role)..": ")or""
return head..table.concat(parts,"; ").." - "..OF.lang.fill("lobby average @",
string.format("%.1f",brief.average))
end

function modes.you_line(role)
if role==nil then role=modes.my_role()end
local side=nil
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()
and OF.util.asks(OF.teams,"name_of")then
local name=OF.teams.name_of(0)
if type(name)=="string"and name~=""then side=OF.lang.t(name)end
end
if type(role)=="string"and role~=""then
local you=OF.lang.fill("You are @",OF.lang.t(role))
if side~=nil and string.lower(side)~=string.lower(OF.lang.t(role))then
return OF.lang.fill("@ - @",you,side)
end
return you
end
if side~=nil then return OF.lang.fill("You are on @",side)end
return nil
end

function modes.intro_card(mode,seconds)
local rules=modes.rules_for(mode)
local aim=modes.aim_line()
local role=modes.my_role()

local card={name=OF.lang.t(mode.name),rules={},notes={},tone="accent"}
card.round=modes.you_line(role)
local blurb=(rules~=nil and rules~="")and OF.lang.t(rules)or nil
if aim~=nil and aim~=""and aim~=rules then
card.objective=OF.lang.t(aim)
if blurb~=nil then
table.insert(card.rules,blurb)
table.insert(card.notes,blurb)
end
else
card.objective=blurb or""
end

card.what=card.objective
local terms=modes.terms()
if#terms>0 then
card.win=table.concat(terms,"   -   ")
table.insert(card.rules,card.win)
end
local fairLine=modes.fair_brief_line()
if fairLine~=nil then
table.insert(card.rules,fairLine)
table.insert(card.notes,fairLine)
end
local total=math.max(math.ceil(modes.round_count_frames(mode)/30),tonumber(seconds)or 0)
if type(seconds)=="number"and seconds>=1 then
card.left=OF.util.clamp((seconds-countdownPhase/30)/total,0,1)
card.count={n=seconds,frac=OF.util.clamp(countdownPhase/30,0,1)}

card.hints=modes.rules_hint()
end
return card
end

modes.CARD_OFF_FRAMES=30
function modes.card_seconds(mode)
if mode~=nil and tonumber(mode.centreCount)~=nil then return COUNTDOWN_FRAMES/30 end
if OF.util.asks(OF.rounds,"card_now")then return OF.rounds.card_now()end
return COUNTDOWN_FRAMES/30
end
function modes.card_off(mode)
if mode~=nil and tonumber(mode.countdownSeconds)~=nil then return false end
return modes.card_seconds(mode)<=0
end
function modes.countdown_frames(mode)
local own=mode~=nil and tonumber(mode.countdownSeconds)or nil
if own~=nil then return math.floor(OF.util.clamp(own,3,15))*30 end
local secs=modes.card_seconds(mode)
if secs<=0 then return modes.CARD_OFF_FRAMES end
return math.floor(secs)*30
end

function modes.draw_round_card(mode,card,age)
card.below=modes.countdown_controls_room(mode)
local plate=modes.countdown_plate_room(mode)
if plate~=nil then card.below=(card.below or 0)+plate end
if OF.hud.intro_card(card,age)then
modes.countdown_controls(mode,age,modes.countdown_plate(mode,age))
return true
end
return false
end

local function render_countdown()

local mode=modes.current()
local seconds=gGlobalSyncTable.ofGmCount
or math.ceil(modes.round_count_frames(mode)/30)

if type(seconds)=="number"and seconds>=1 then
if seconds~=countdownDigit then
countdownDigit=seconds
countdownPhase=0
elseif countdownPhase<modes.COUNT_PHASE_MAX and not modes.count_held()then
countdownPhase=countdownPhase+1
end
end

if mode~=nil and modes.card_off(mode)then return end
if mode~=nil then

local centre=tonumber(mode.centreCount)
if centre~=nil and type(seconds)=="number"and seconds>=1 and seconds<=centre then
modes.draw_count_title(OF.lang.t(mode.name))
modes.draw_count_digit(seconds,countdownPhase)
return
end
local card=modes.intro_card(mode,seconds)
if centre~=nil then card.count=nil end
modes.draw_round_card(mode,card,intro_age())
return
end
if type(seconds)~="number"or seconds<1 then return end
modes.draw_count_digit(seconds,countdownPhase)
end

modes.LATE_CARD={round=nil,drawn=0,frames=90,out=12,shade=0.45}
function modes.late_card_due(mode)

if modes.in_this_round()then return false end
if mode==nil or mode.lateCard==false then return false end
local seed=tonumber(gGlobalSyncTable.ofGmSeed)
if seed==nil or seed<=0 then return false end
local stamp=modes.seat_stamp()
local L=modes.LATE_CARD
if L.round~=stamp then
L.round,L.drawn=stamp,0
end
return L.drawn<L.frames+L.out
end
function modes.late_card(mode)
if not modes.late_card_due(mode)then return false end

local held=modes.holding()
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if held~=nil and held.level~=nil and me~=nil and me.currLevelNum~=held.level then
return false
end
local L=modes.LATE_CARD
local H=OF.hud
local age=L.drawn
if age>=L.frames then
age=H.MOTION.base*(1-(age-L.frames)/L.out)
end
local card=modes.intro_card(mode,nil)
card.shade=L.shade
L.drawn=L.drawn+1
return modes.draw_round_card(mode,card,age)
end

modes.countdownControls=nil

local cdList={key=nil,set=nil,list=nil}
function modes.countdown_list(mode)
local P=OF.pause
local set=OF.util.asks(OF.hud,"glyph_set")and OF.hud.glyph_set()or nil
local key=mode~=nil and mode.key or nil
if cdList.list==nil or cdList.key~=key or cdList.set~=set then
cdList.key,cdList.set,cdList.list=key,set,P.mode_controls(mode)
end
return cdList.list
end
function modes.countdown_controls_room(mode)
local H,P=OF.hud,OF.pause
if H==nil or P==nil or not OF.util.asks(P,"controls_height")then return nil end
local list=modes.countdown_list(mode)
if type(list)~="table"or#list==0 then return nil end
return P.controls_height(#list,2,list,620)+P.MODE.gap
end

function modes.countdown_plate_room(mode)
if mode==nil or type(mode.countdown_plate_room)~="function"then return nil end
local ok,h=pcall(mode.countdown_plate_room)
if not ok or type(h)~="number"or h<=0 then return nil end
return h+((OF.pause~=nil and OF.pause.MODE~=nil and OF.pause.MODE.gap)or 12)
end
function modes.countdown_plate(mode,age)
local room=modes.countdown_plate_room(mode)
local H=OF.hud
local card=H~=nil and H.state~=nil and H.state.intro or nil
if room==nil or card==nil or type(mode.countdown_plate)~="function"then return 0 end
local gap=(OF.pause~=nil and OF.pause.MODE~=nil and OF.pause.MODE.gap)or 12
local k=H.ease.out_cubic(H.progress(age or 0,12,H.MOTION.base))
local ok=pcall(mode.countdown_plate,card.x,card.y+card.h+gap,card.w,k)
return ok and room or 0
end
function modes.countdown_controls(mode,age,above)
modes.countdownControls=nil
local H,P=OF.hud,OF.pause
if H==nil or P==nil or not OF.util.asks(P,"draw_controls")then return nil end
local card=H.state~=nil and H.state.intro or nil
if card==nil then return nil end
local list=modes.countdown_list(mode)
if type(list)~="table"or#list==0 then return nil end
local _,sh=H.screen()
local gap=P.MODE.gap
local y=card.y+card.h+gap+(above or 0)
local cols,ch=2,P.controls_height(#list,2,list,card.w)
while cols<4 and y+ch>sh-H.MARGIN and cols<#list do
cols=cols+1
ch=P.controls_height(#list,cols,list,card.w)
end
local foot=sh-H.MARGIN-ch
if y>foot then y=foot end
if y<card.y+card.h+gap/2+(above or 0)then return nil end
local k=H.ease.out_cubic(H.progress(age or 0,12,H.MOTION.base))
P.draw_controls(card.x,y,card.w,list,k,cols)
modes.countdownControls={x=card.x,y=y,w=card.w,h=ch,count=#list,cols=cols}
return modes.countdownControls
end

function modes.draw_count_digit(seconds,phase,cardBottom)
if type(seconds)~="number"or seconds<1 then return false end
return OF.hud.countdown(seconds,OF.util.clamp((phase or 0)/30,0,1))
end

function modes.draw_count_title(title)
if type(title)~="string"or title==""then return nil end
local H=OF.hud
local sw,sh=H.screen()
local _,cy=H.countdown_centre()
local _,_,capH=H.cap("title",1,title)
local plateH=capH+H.S.s4*2
local plateW=H.ink_width(title,"title")+H.S.s6*2
local top=cy-H.COUNT_RING-24-plateH

if type(modes.stateLineY)=="number"and type(H.state_line_height)=="function"then
top=math.max(top,modes.stateLineY+H.state_line_height()+H.S.s2)
end

local arms=OF.arms
local card=arms~=nil and type(arms.picker_frame)=="function"and arms.picker_frame()or nil
if card~=nil and top+plateH>card.y-H.S.s1 then
top=card.y-H.S.s1-plateH
local floor=type(modes.stateLineY)=="number"and modes.stateLineY or H.MARGIN
if top<floor then return nil end
end
modes.countTitleAt=top
H.plate(sw/2-plateW/2,top,plateW,plateH,{strip="gold"})
H.text_mid(title,sw/2,top+plateH/2,"title","gold",255,"center")
return top+plateH
end

local function render_go()
if(modes.goFrames or 0)<=0 then return end
modes.goFrames=modes.goFrames-1
OF.hud.go(GO_FRAMES-1-modes.goFrames)
end

function modes.aim_line()
local mode=modes.current()
if mode==nil then return""end

local role=modes.my_role()
if mode.aims~=nil and role~=""and mode.aims[role]~=nil then
return mode.aims[role]
end

if role==""or role==modes.WAITING then return""end
return modes.rules_for(mode)or""
end

local STANDING_NAME_ROOM=120

local STANDING_GAP="   -   "
function modes.standing_line()
local mode=modes.current()
if mode==nil then return""end
if mode.resultsBy=="survival"then return""end

if mode.placesOnBoard then return""end

local board=modes.finishing_order()
if board==nil or#board<2 then return""end

local place=nil
for index,row in ipairs(board)do
if row.localIndex==0 then
place=index
break
end
end
if place==nil then return""end
if not OF.util.asks(OF.stats,"ordinal")then return""end

if place==1 then

local gap=math.floor((board[1].score or 0)-(board[2].score or 0))
return OF.lang.fill("@ of @",OF.stats.ordinal(place),tostring(#board))
..STANDING_GAP
..OF.lang.fill("@ ahead",tostring(gap)),true
end

local leader=board[1]

local name=OF.util.name_safe(leader.name)
return OF.lang.fill("@ of @",OF.stats.ordinal(place),tostring(#board))
..STANDING_GAP
..OF.lang.fill("@ leads on @",name,
tostring(math.floor(leader.score or 0))),false
end

function modes.paused()
return OF.util.optional("is_game_paused",false)==true
end

local STRIP_SCALE=0.7
local STRIP_PAUSED_SCALE=0.95

local STRIP_MARGIN=40

local function strip_fit(lines,wanted)
local room=djui_hud_get_screen_width()-STRIP_MARGIN
if room<=0 then return STRIP_SCALE end

local widest=0
for _,line in ipairs(lines)do

local face=OF.util.title_face(line.text)
local width=OF.util.in_font(face,function()
return OF.util.text_size(line.text,OF.util.hud_scale(face,1.0))
end)
if width>widest then widest=width end
end
if widest<=0 then return wanted end

local fits=room/widest
if fits>=wanted then return wanted end
if fits<STRIP_SCALE then return STRIP_SCALE end
return fits
end

function modes.strip_lines(withAim,chipSaysWaiting)
local lines={}

if gGlobalSyncTable.ofGmState==modes.LOBBY then
local waiting=modes.current()
if not chipSaysWaiting then
table.insert(lines,{text=modes.lobby_line(waiting),
r=230,g=190,b=120})
end
end

local count=gGlobalSyncTable.ofGmCount
if gGlobalSyncTable.ofGmState==modes.COUNTDOWN
and type(count)=="number"and count<=0 then

local text=OF.lang.t("Waiting for every player to finish loading")
table.insert(lines,{text=text,r=230,g=190,b=120})
end

local current=modes.current()
if withAim and not(current~=nil and current.aimInLine==true)
and modes.paused()then
local aim=modes.aim_line()
if aim~=""then
table.insert(lines,{text=OF.lang.t(aim),
r=200,g=200,b=200})
end
end

local standing,leading="",false
if modes.paused()then standing,leading=modes.standing_line()end
if standing~=""then
local line={text=standing,r=225,g=225,b=225}
if leading then
local gold=OF.util.gold()
line.r,line.g,line.b=gold.r,gold.g,gold.b
end
table.insert(lines,line)
end

local scale=STRIP_SCALE
if modes.paused()then scale=strip_fit(lines,STRIP_PAUSED_SCALE)end
for _,line in ipairs(lines)do line.scale=scale end
return lines,scale
end

modes.CLUSTER_SEEN={}

function modes.side_cluster(score_of,target)
if not(OF.util.asks(OF.teams,"in_play")and OF.teams.in_play())then return nil end
if type(score_of)~="function"then return nil end
local mine=OF.teams.of(0)
local other=mine=="blue"and"red"or"blue"
if mine~="red"and mine~="blue"then mine,other="red","blue"end

if OF.util.asks(OF.teams,"count")and OF.teams.count()>2 then
local ok0=OF.teams.find(OF.teams.of(0))~=nil
mine=ok0 and OF.teams.of(0)or OF.teams.LIST[1].key
other=nil
local best=nil
for _,team in ipairs(OF.teams.LIST)do
if team.key~=mine then
local ok,score=pcall(score_of,team.key)
score=(ok and tonumber(score))or 0
if best==nil or score>best then best,other=score,team.key end
end
end
end
local now=OF.hud.now()
local out={}

if OF.util.asks(OF.teams,"count")and OF.teams.count()>2 then
out.all={}
for _,team in ipairs(OF.teams.LIST)do
local ok,score=pcall(score_of,team.key)
out.all[#out.all+1]={
key=team.key,score=(ok and tonumber(score))or 0,
colour={team.r,team.g,team.b},
shape=OF.hud.TEAM_GLYPH~=nil and OF.hud.TEAM_GLYPH[team.key]or"circle",
mine=team.key==mine,
}
end
end
for index,key in ipairs({mine,other})do
local team=OF.teams.find(key)
local ok,score=pcall(score_of,key)
score=(ok and tonumber(score))or 0
local seen=modes.CLUSTER_SEEN[key]
if seen==nil or score<seen.score then
seen={score=score,at=nil}
modes.CLUSTER_SEEN[key]=seen
elseif score>seen.score then
seen.score,seen.at=score,now
end
local side={
label=string.upper(OF.lang.t(OF.teams.side_name(key))),
score=score,
target=tonumber(target),
colour=team~=nil and{team.r,team.g,team.b}or OF.hud.C.ink,

key=key,
shape=(OF.hud.TEAM_GLYPH~=nil and OF.hud.TEAM_GLYPH[key])
or(key=="red"and"circle"or"square"),
}
local flash=seen.at~=nil and(now-seen.at)or nil
if index==1 then out.left,out.leftFlash=side,flash
else out.right,out.rightFlash=side,flash end
end
return out
end

function modes.waiting_header(mode)
mode=mode or modes.current()
if mode==nil then return nil end
return OF.hud.header(OF.lang.t(mode.name),modes.lobby_line(mode),modes.rules_hint(),
function(h,w)return OF.util.hud_claim(h,6,w)end)
end

do

modes.STATE_PRIO={out=20,watching=10}

modes.BANNER_RULES={leadGap=90,quiet=150,resultAt=30,mvpAt=45}

function modes.state_word(id,text,opts)
local H=OF.hud
if id==nil or H==nil or type(H.state_line)~="function"then return false end
return H.state_line(id,text,opts)==true
end

function modes.state_case(text)
if type(text)~="string"or text==""then return text end
local lower=string.lower(text)
return string.upper(string.sub(lower,1,1))..string.sub(lower,2)
end

function modes.ask_state_words(mode)
if mode==nil or type(mode.state_word)~="function"then return 0 end
local ok,text,opts=pcall(mode.state_word,modes.my_role())
if not ok or text==nil then return 0 end
if type(text)=="table"then
local count=0
for index,entry in ipairs(text)do
if type(entry)=="table"
and modes.state_word(entry.id or("mode"..index),entry.text,entry)then
count=count+1
end
end
return count
end
if type(opts)~="table"then opts={}end
return modes.state_word(opts.id or"mode",text,opts)and 1 or 0
end

function modes.out_plate_up()
local H=OF.hud
local b=H~=nil and H.state~=nil and H.state.banner or nil
return b~=nil and b.kind=="out"and b.phase~="done"
end

function modes.framework_states()
if modes.state()~=modes.ACTIVE then return end
local P=modes.STATE_PRIO
local mode=modes.current()
local role=modes.role(0)
if modes.OUT_ROLES[role]==true and modes.out_plate_up()then

elseif modes.OUT_ROLES[role]==true then
local word=mode~=nil and type(mode.outWord)=="string"and mode.outWord or"Out"
modes.state_word("out",modes.state_case(OF.lang.t(word)),
{prio=P.out,tone="mute",colour=true})
elseif role==""and not OF.util.can_play(0)
and not(OF.util.asks(OF.outseat,"sitting_out")and OF.outseat.sitting_out())then
modes.state_word("out",OF.lang.t("Sitting out"),{prio=P.out,tone="mute",colour=true})
end
local S=OF.spectate
if S~=nil and S.target~=nil and network_local_index_from_global~=nil then
local who=network_local_index_from_global(S.target)
local np=who~=nil and gNetworkPlayers[who]or nil
if np~=nil and np.connected and who~=0 then
modes.state_word("watching",OF.lang.fill("Watching @",
OF.util.shorten(OF.util.name_safe(np.name or""),12)),{prio=P.watching})
end
end
end

modes.stateLineY=nil

modes.stateLineFault=nil

function modes.draw_state_line()
local H=OF.hud
if H==nil or type(H.state_line_draw)~="function"then return nil end
local y=modes.stateLineY
modes.stateLineY=nil
modes.framework_states()
modes.ask_state_words(modes.current())
local bottom=nil

if y~=nil then
local ok,drawn=pcall(H.state_line_draw,y)
if ok then
bottom=drawn
else
modes.stateLineFault=drawn
end
end
if type(H.banner_draw)=="function"then H.banner_draw()end
return bottom
end

function modes.round_target(mode)
mode=mode or modes.current()
if mode==nil or type(mode.target_now)~="function"then return nil end
local ok,value=pcall(mode.target_now)
value=ok and tonumber(value)or nil
if value~=nil and value>0 then return value end
return nil
end

function modes.side_still_in(key)
local count=0
for _,entry in ipairs(modes.played())do
if OF.teams.of(entry.localIndex)==key
and modes.OUT_ROLES[modes.role(entry.localIndex)]~=true then
count=count+1
end
end
return count
end

function modes.live_role_count()
local first,count=nil,0
for _,entry in ipairs(modes.played())do
local role=modes.role(entry.localIndex)
if role~=""and role~=modes.WAITING and modes.OUT_ROLES[role]~=true then
if first==nil then
first,count=role,1
elseif role~=first then
return 2
end
end
end
return count
end

modes.FFA_CLUSTER={}
function modes.ffa_cluster(mode)
local out=modes.FFA_CLUSTER
local board=modes.podium()
local me,rank,shared=nil,nil,nil

local places=modes.board_places(board,{})
for index,row in ipairs(board)do
if row.localIndex==0 then me,rank,shared=row,index,places[index]end
end
local function plate(row,label)

return{label=label or OF.util.name_safe(row.name or""),
score=row.score or 0,localIndex=row.localIndex}
end
if me~=nil then
out.you=plate(me,OF.hud.ordinal(shared or rank))
out.leader=board[rank==1 and 2 or 1]~=nil and plate(board[rank==1 and 2 or 1])or nil
elseif#board>0 then

out.you=plate(board[1],OF.hud.ordinal(1))
out.leader=board[2]~=nil and plate(board[2])or nil
else
out.you={label=OF.lang.t("YOU"),score=OF.util.score(0),
localIndex=0}
out.leader=nil
end
local top,second=board[1],board[2]
out.leaderIndex=nil
if top~=nil and(second==nil or(top.score or 0)>(second.score or 0))then
out.leaderIndex=top.localIndex
end
out.target=modes.round_target(mode)
out.left,out.right=nil,nil
return out
end

function modes.still_in_role(mode,role)
if modes.OUT_ROLES[role]==true then return false end
if mode~=nil and type(mode.notInTheRace)=="table"and mode.notInTheRace[role]==true then return false end
return true
end

function modes.default_cluster(mode)
if mode==nil or mode.cluster==false then return nil end

if type(mode.catchers)=="table"then return nil end
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then
if mode.resultsBy=="survival"then
return modes.side_cluster(modes.side_still_in,nil)
end
local score_of=type(mode.side_score)=="function"and mode.side_score or OF.teams.score
return modes.side_cluster(score_of,modes.round_target(mode))
end
if mode.resultsBy=="splits"or mode.countsUp or mode.placesOnBoard then return nil end
if modes.live_role_count()>=2 then return nil end

if modes.hides_alive(mode)then return nil end
if mode.resultsBy=="survival"then
local still=0
for _,entry in ipairs(modes.played())do
if modes.still_in_role(mode,modes.role(entry.localIndex))then still=still+1 end
end
local out=modes.FFA_CLUSTER

local now=OF.lang.current()
local you=modes.stillInRow
if you==nil or modes.stillInLang~=now then
you={label=OF.lang.t("STILL IN"),score=0}
modes.stillInRow,modes.stillInLang=you,now
end
you.score=still
out.you=you
out.leader,out.leaderIndex,out.target,out.left,out.right=nil,nil,nil,nil,nil
return out
end
if mode.target==nil and mode.keepsScore~=true then return nil end
if mode.target~=nil and mode.target.clock==true and mode.keepsScore~=true then return nil end
return modes.ffa_cluster(mode)
end

function modes.cluster_for(mode)
if mode==nil then return nil end
if type(mode.cluster)=="function"then
local ok,got=pcall(mode.cluster)
if ok and type(got)=="table"then return got end
end
return modes.default_cluster(mode)
end

function modes.roles_differ(mode)
mode=mode or modes.current()
if mode~=nil and mode.rolesDiffer~=nil then return mode.rolesDiffer==true end
return modes.live_role_count()>=2
end

function modes.role_noun(role,mode)
mode=mode or modes.current()
if type(role)~="string"or role==""then return""end
local said=nil
if mode~=nil and type(mode.roleNoun)=="table"then
said=mode.roleNoun[role]
elseif mode~=nil and type(mode.roleNoun)=="function"then
local ok,noun=pcall(mode.roleNoun,role)
if ok then said=noun end
end
if type(said)=="string"and said~=""then return OF.lang.t(said)end
local word=OF.lang.t(role)
word=string.gsub(word,"^[Aa]n? ","")
word=string.gsub(word,"^[Tt]he ","")
return string.upper(string.sub(word,1,1))..string.sub(word,2)
end

function modes.role_badge_word()
local role=modes.my_role()
if role==""or role==modes.WAITING or modes.OUT_ROLES[role]==true then return nil end
if not modes.roles_differ()then return nil end
local noun=modes.role_noun(role)
if noun==""then return nil end
return noun
end

function modes.finish_word(mode)
if mode~=nil and type(mode.finishWord)=="string"and mode.finishWord~=""then
return OF.lang.t(mode.finishWord)
end
if mode~=nil and(mode.countsUp or mode.resultsBy=="splits")then return OF.lang.t("FINISHED")end
return OF.lang.t("FINISH!")
end

local function side_word(key)
return string.upper(OF.lang.t(OF.teams.side_name(key)))
end

function modes.score_sub(red,blue,all)

if type(all)=="table"and#all>2 then
local parts={}
for _,side in ipairs(all)do
parts[#parts+1]=side_word(side.key).." "..tostring(side.score or 0)
end
return table.concat(parts," - ")
end
return side_word("red").." "..tostring(red or 0).." - "..tostring(blue or 0)
.." "..side_word("blue")
end

modes.WATCH={}

function modes.role_banner(mode,old,new)
local H=OF.hud
if old==nil or old==""or old==modes.WAITING or old==new then return nil end
if modes.OUT_ROLES[old]==true then return nil end
if modes.OUT_ROLES[new]==true then
local cause=nil
if mode~=nil and type(mode.out_cause)=="function"then
local ok,said=pcall(mode.out_cause)
if ok and type(said)=="string"and said~=""then cause=OF.lang.t(said)end
end
local word=mode~=nil and type(mode.outWord)=="string"and OF.lang.t(mode.outWord)or nil
return H.banner("out",word,cause)
end
if new==""or new==modes.WAITING then return nil end
if mode~=nil and(mode.roleBanner==false
or(mode.resultsBy=="survival"and mode.sideRoles~=true))then
return nil
end
return H.banner("role",OF.lang.fill("YOU ARE @",string.upper(modes.role_noun(new,mode))))
end

function modes.watch_sides(mode,st,now,early)
local H=OF.hud
local W=modes.WATCH
local R=modes.BANNER_RULES
local L,Rt=st.left,st.right
local mine=OF.teams.of(0)
local onSide=OF.teams.find(mine)~=nil
local function side_of(key)
if not onSide then return nil end
return key==mine and"us"or"them"
end
if mode.resultsBy=="survival"then return end
W.scores=W.scores or{}
local red=L.key=="red"and L.score or Rt.score
local blue=L.key=="blue"and L.score or Rt.score
for _,s in ipairs({L,Rt})do
local was=W.scores[s.key]
if was~=nil and(s.score or 0)>was and type(mode.pointBanner)=="string"then
H.banner("point",OF.lang.t(mode.pointBanner),modes.score_sub(red,blue,st.all),
{side=side_of(s.key)})
end
W.scores[s.key]=s.score or 0
end
local leader=nil
if(L.score or 0)>(Rt.score or 0)then leader=L.key
elseif(Rt.score or 0)>(L.score or 0)then leader=Rt.key end
if leader~=nil then
if W.lead~=nil and leader~=W.lead and not early
and now-(W.leadAt or-100000)>=R.leadGap then
local side=side_of(leader)
local word=(side=="us"and OF.lang.t("WE LEAD"))
or(side=="them"and OF.lang.t("THEY LEAD"))
or OF.lang.fill("@ LEADS",side_word(leader))
H.banner("lead",word,modes.score_sub(red,blue,st.all),{side=side})
W.leadAt=now
end
W.lead=leader
end
local target=tonumber(L.target)or tonumber(Rt.target)
if target~=nil and target>1 and not mode.noMatchPoint then
W.said=W.said or{}
for _,s in ipairs({L,Rt})do
local other=s==L and Rt or L
if(s.score or 0)==target-1 and(other.score or 0)<target then
st.match=s.key
if not W.said["mp:"..s.key]then
W.said["mp:"..s.key]=true
H.banner("matchpoint",nil,OF.lang.fill("@ needs 1",
modes.state_case(side_word(s.key))),{tone=s.colour})
end
end
end
end
end

function modes.watch_ffa(mode,st,now,early)
local H=OF.hud
local W=modes.WATCH
local R=modes.BANNER_RULES
local leader=st.leaderIndex
if leader~=nil then
if W.lead~=nil and leader~=W.lead and not early
and now-(W.leadAt or-100000)>=R.leadGap then
local np=gNetworkPlayers[leader]

local word=leader==0 and OF.lang.t("YOU LEAD")
or OF.lang.fill("@ LEADS",OF.util.name_safe(np~=nil and np.name or""))
H.banner("lead",word,nil,{side=leader==0 and"us"or"them"})
W.leadAt=now
W.swapAt=now
end
W.lead=leader
end
if W.swapAt~=nil then st.leadSwap=now-W.swapAt end
local target=tonumber(st.target)
if leader~=nil and target~=nil and target>1 and not mode.noMatchPoint then
local top=leader==0 and st.you or st.leader
if leader~=0 and st.you~=nil and st.you.localIndex==leader then top=st.you end
if top~=nil and(top.score or 0)==target-1 then
W.said=W.said or{}
if not W.said["mp:"..leader]then
W.said["mp:"..leader]=true
local np=gNetworkPlayers[leader]
H.banner("matchpoint",nil,leader==0 and OF.lang.t("You need 1")
or OF.lang.fill("@ needs 1",OF.util.name_safe(np~=nil and np.name or"")))
end
end
end
end

function modes.watch_side_switch(mode)
local W=modes.WATCH
local side=OF.util.asks(OF.teams,"of")and OF.teams.of(0)or nil
if side==nil or OF.teams.find(side)==nil then
W.side,W.job=nil,nil
return nil
end
local job=nil
if type(mode.side_job)=="function"then
local ok,said=pcall(mode.side_job,0)
if ok and type(said)=="string"and said~=""then job=said end
end
local said=nil
if W.side~=nil and(side~=W.side or(job~=nil and W.job~=nil and job~=W.job))then
local sub=job~=nil and OF.lang.fill("You @ now",OF.lang.t(job))
or OF.lang.fill("You are @ now",OF.lang.t(OF.teams.side_name(side)))
said=OF.hud.banner("sideswitch",nil,sub)
end
W.side,W.job=side,job
return said
end

function modes.watch_last(mode)
local H=OF.hud
local W=modes.WATCH

if modes.hides_alive(mode)then return end
local played=modes.played()
if mode.resultsBy=="survival"and type(mode.catchers)~="table"then
local still,names=0,{}
for _,entry in ipairs(played)do
if modes.still_in_role(mode,modes.role(entry.localIndex))then
still=still+1
names[#names+1]=OF.util.name_safe(entry.np.name or"")
end
end
if W.still~=nil and W.still>2 and still==2 then
local marked=not OF.util.asks(OF.markers,"players_marked")or OF.markers.players_marked()
H.banner("eliminated",OF.lang.t(mode.lastTwoWord or"LAST 2"),
marked and table.concat(names," - ")or nil)
end
W.still=still
elseif type(mode.catchers)=="table"then
local prey=0
for _,entry in ipairs(played)do
local role=modes.role(entry.localIndex)
if role~=""and role~=modes.WAITING and modes.OUT_ROLES[role]~=true
and mode.catchers[role]~=true then
prey=prey+1
end
end
if W.prey~=nil and W.prey>1 and prey==1 then
H.banner("eliminated",OF.lang.t(mode.lastWord or"LAST ONE"))
end
W.prey=prey
end
end

function modes.watch_banners(mode,st,now)
local H=OF.hud
if mode==nil or H==nil or type(H.banner)~="function"then return end
local W=modes.WATCH

if W.key~=mode.key or W.startAt==nil then
for name in pairs(W)do W[name]=nil end
W.key,W.startAt=mode.key,now
end
local early=now-W.startAt<modes.BANNER_RULES.quiet

if modes.overtime_seconds()~=nil then
if not W.overtime then
W.overtime=true
H.banner("overtime",mode.overtimeWord and OF.lang.t(mode.overtimeWord)or nil,
mode.overtimeSub and OF.lang.t(mode.overtimeSub)or nil)
end
end
local role=modes.role(0)
if W.role~=nil and role~=W.role then modes.role_banner(mode,W.role,role)end
W.role=role
modes.watch_side_switch(mode)
if st.left~=nil and st.right~=nil and st.left.key~=nil and st.right.key~=nil then
modes.watch_sides(mode,st,now,early)
elseif st.you~=nil and mode.resultsBy~="survival"then
modes.watch_ffa(mode,st,now,early)
end
modes.watch_last(mode)
end

function modes.forget_watch()
for name in pairs(modes.WATCH)do modes.WATCH[name]=nil end
end

function modes.ending_banners(kind,word,sub,age)
local H=OF.hud
if H==nil or type(H.banner)~="function"then return false end
local E=modes.ENDING
if E.finishFor~=E.since then
E.finishFor,E.resultFor=E.since,nil

local now=type(H.now)=="function"and H.now()or 0
H.banner("finish",modes.finish_word(modes.current()),nil,{now=now-1})
end
local R=modes.BANNER_RULES
if kind~=nil and age>=R.resultAt and E.resultFor~=E.since then
E.resultFor=E.since
local band=({win="win",loss="lose",draw="draw",roundend="roundend"})[kind]or"draw"
local quiet=band=="win"and modes.i_won()
and OF.util.asks(OF.celebrate,"showing")and OF.celebrate.showing()==true
H.banner(band,word,sub,{hold=MOMENT_FRAMES-R.resultAt,quiet=quiet})
end
return true
end
end

local function render_bar(waiting)
local mode=modes.current()
if mode==nil then return end
local H=OF.hud

if waiting then
modes.waiting_header(mode)
H.feed_draw(nil,math.max(H.MARGIN,OF.util.counters_bottom(select(2,H.screen()))+8))
H.callout_draw()
return
end
local st={}
local over=modes.overtime_seconds()
if over~=nil then
st.overtime=true
elseif mode.countsUp then
st.timer,st.countUp=modes.elapsed(),true
else
st.timer=modes.time_left()
end

if over==nil and type(mode.clock_face)=="function"then
local ok,face=pcall(mode.clock_face)
if ok and type(face)=="table"then
st.timer,st.countUp=tonumber(face.timer),nil
st.clockText,st.clockTone,st.clockTint=face.text,face.tone,face.tint
end
end

local sides=modes.cluster_for(mode)
if sides~=nil then
st.left,st.right,st.you,st.leader,st.target=
sides.left,sides.right,sides.you,sides.leader,sides.target
st.leftFlash,st.rightFlash=sides.leftFlash,sides.rightFlash
st.match,st.leaderIndex=sides.match,sides.leaderIndex

st.all=sides.all
end

modes.watch_banners(mode,st,H.now())

local W=modes.WATCH
if W.startAt~=nil then
local age=H.now()-W.startAt
st.enterAge=age>=0 and age or nil
st.clockCalls=age>=modes.BANNER_RULES.quiet and mode.noClockCalls~=true
and st.clockText==nil and st.countUp~=true
and(type(mode.clock_face)~="function"or mode.clockCalls==true)
end
local L=H.cluster_layout(st)
local wide=L.chipW
if st.left~=nil then
wide=L.chipW+2*(L.sideW+H.SIDE_GAP)
if type(st.all)=="table"and#st.all>2 then
local cw=H.side_strip_card(st.all)
wide=math.max(wide,#st.all*cw+(#st.all-1)*H.SIDE_STRIP.gap)
end
elseif st.you~=nil then wide=L.chipW+2*(L.ffaW+H.SIDE_GAP)end
local tall=H.CHIP_H+((st.left~=nil and((st.left.target or 0)>0
or(st.right.target or 0)>0))and 14 or 0)
+((st.you~=nil and(st.target or 0)>0)and 8 or 0)
+((type(st.all)=="table"and#st.all>2)and(H.side_strip_height(st.all)+4)or 0)

local gap=6
local lineH=type(H.state_line_height)=="function"and H.state_line_height()or 0

local ownTop=nil
if type(mode.own_top)=="function"then
local ok,at=pcall(mode.own_top)
ownTop=ok and tonumber(at)or nil
end
if ownTop~=nil then
local claimed=OF.util.hud_claim(math.max(0,ownTop-H.MARGIN)+gap+lineH,0,wide)
st.top=claimed
modes.stateLineY=math.max(claimed,ownTop)+gap
else
st.top=OF.util.hud_claim(tall+gap+lineH,0,wide)
local bottom=H.top_cluster(st)
modes.stateLineY=math.max(st.top+tall,bottom or 0)+gap
end

local over=modes.overtime_seconds()
if over~=nil then
local left=1-math.min(1,(over*30)/OVERTIME_MAX)
local barW=L.chipW-16
H.rect(L.chipX+8,st.top+H.CHIP_H-5,barW,2,H.C.plate,180)
H.rect(L.chipX+8,st.top+H.CHIP_H-5,barW*left,2,"warn",255)
modes.overtimeLeft=left
else
modes.overtimeLeft=nil
end

local noun=modes.role_badge_word()
if noun~=nil then

local sw=H.screen()
local room=(sw-wide)/2-H.MARGIN-H.S.s4-(H.S.s3*2+3)

if H.ink_width(noun,"body")<=room then
H.role_badge(noun,"accent")
else
local ph=H.role_badge_height()
local y=OF.util.hud_claim(ph,4)

local claims=OF.util.hudClaims
if type(claims)=="table"and claims[#claims]~=nil then claims[#claims].left=0 end
H.role_badge(H.fit(noun,"body",sw/2-H.MARGIN*2),"accent",y)
end
end

local unders=modes.strip_lines(true,false)
if#unders>0 then
local head=table.remove(unders,1)
local opts={accent=OF.GOLD,exact=modes.paused()}
if#unders>0 then opts.under=unders end
OF.util.banner(head.text,head.scale,head.r,head.g,head.b,255,opts)
end

local _,sh=H.screen()
H.feed_draw(nil,math.max(H.MARGIN,OF.util.counters_bottom(sh)+8))
H.callout_draw()
end

do
local function by_score_then_name(a,b)

if(a.won==true)~=(b.won==true)then return a.won==true end
if a.score~=b.score then return a.score>b.score end
return a.name<b.name
end

local podiumRow={}
local podiumScore={}

function modes.podium()

local played=modes.played()
local any=false
for index,entry in ipairs(played)do
local final=modes.final_of(entry.localIndex)
local score=final~=nil and final.score
or OF.util.score(entry.localIndex)
if score>0 then any=true end
podiumScore[index]=score
end
if not any then return{}end

local crowned=modes.crowned()
local list={}
for index,entry in ipairs(played)do
local localIndex=entry.localIndex
local row=podiumRow[localIndex]
if row==nil then
row={}
podiumRow[localIndex]=row
end
row.localIndex=localIndex
row.name=entry.np.name
row.score=podiumScore[index]
row.won=crowned~=nil and crowned[localIndex]==true or nil
list[index]=row
end

table.sort(list,by_score_then_name)
return list
end
end

do
local function by_lasted(a,b)

if(a.won==true)~=(b.won==true)then return a.won==true end
if a.lasted~=b.lasted then return a.lasted>b.lasted end

local aHome=a.home or math.huge
local bHome=b.home or math.huge
if aHome~=bHome then return aHome<bHome end
return a.name<b.name
end

local crownedFor,crownedSet=nil,nil
function modes.crowned()
if not modes.is_over()then return nil end
local packed=gGlobalSyncTable.ofGmWinner or""
if packed~=crownedFor then
crownedFor,crownedSet=packed,nil
for _,li in ipairs(modes.winners())do
crownedSet=crownedSet or{}
crownedSet[li]=true
end
end
return crownedSet
end

function modes.survival_board()
local board={}
local any=false
local crowned=modes.crowned()

for _,entry in ipairs(modes.played())do
local role=modes.role(entry.localIndex)
local time=gPlayerSyncTable[entry.localIndex].ofGmTime or 0
local out=modes.OUT_ROLES[role]==true

local final=modes.final_of(entry.localIndex)
if final~=nil then time,out=final.time,final.out end
if out and time>0 then any=true end

local home=nil
if not out and time>0 then
home=time
any=true
end

table.insert(board,{
localIndex=entry.localIndex,
name=entry.np.name,

lasted=out and time or math.huge,
home=home,
out=out,

won=crowned~=nil and crowned[entry.localIndex]==true or nil,
beaten=crowned~=nil and not out and crowned[entry.localIndex]~=true or nil,
})
end

if not any then return{}end

table.sort(board,by_lasted)
return board
end
end

modes.OUT_ROLES={out=true}

do
local function no_column()return""end
local function splits_column(entry)return entry.right end
local function survival_column(entry)

if entry.home~=nil then return modes.clock(entry.home)end

if not entry.out then
if entry.beaten then return"-"end
return modes.shared_draw()and OF.lang.t("DRAW")or OF.lang.t("winner")
end
return modes.clock(entry.lasted)
end
local function score_column(entry)return tostring(entry.score)end

function modes.finishing_order()
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then
return{},no_column
end

local mode=modes.current()
if mode~=nil and(mode.resultsBy=="splits"or mode.boardOwn==true)and mode.board~=nil then

return mode.board(),splits_column
end
if mode~=nil and mode.resultsBy=="survival"then
return modes.survival_board(),survival_column
end
return modes.podium(),score_column
end

local levelRows,levelList={},{}
local function level_draw_column(entry)
if entry.won then return OF.lang.t("DRAW")end
return score_column(entry)
end
local function by_won_then_name(a,b)
if a.won~=b.won then return a.won end
return a.name<b.name
end
function modes.results_board()
local board,right=modes.finishing_order()
if#board>0 or(OF.util.asks(OF.teams,"in_play")and OF.teams.in_play())then return board,right end
local won={}
for _,li in ipairs(modes.winners())do won[li]=true end
for i=#levelList,1,-1 do levelList[i]=nil end
for _,entry in ipairs(modes.played())do
local li=entry.localIndex
local row=levelRows[li]
if row==nil then
row={}
levelRows[li]=row
end
row.localIndex,row.name,row.score,row.won=li,entry.np.name,0,won[li]==true
levelList[#levelList+1]=row
end
table.sort(levelList,by_won_then_name)

local mode=modes.current()
if mode~=nil and mode.resultsBy=="survival"and modes.shared_draw()then return levelList,level_draw_column end
return levelList,score_column
end
end

function modes.same_place(a,b)
if a==nil or b==nil then return false end
if a.score~=nil or b.score~=nil then return a.score==b.score end
if a.lasted~=nil or b.lasted~=nil then
return a.lasted==b.lasted and a.home==b.home and(a.out==true)==(b.out==true)
end
return false
end

function modes.board_places(board,winners)
local places={}
local won={}
for _,localIndex in ipairs(winners or modes.winners())do won[localIndex]=true end
for index,entry in ipairs(board or{})do
if type(entry.place)=="number"then
places[index]=entry.place
elseif entry.lasted~=nil and won[entry.localIndex]then
places[index]=1
elseif entry.won==true and won[entry.localIndex]and(index==1 or places[index-1]==1)then

places[index]=1
elseif index>1 and modes.same_place(board[index-1],entry)
and not(won[board[index-1].localIndex]and not won[entry.localIndex])then

places[index]=places[index-1]
else
places[index]=index
end
end
return places
end

modes.ENDING={since=nil,last=nil,resultsAt=nil}

modes.MVP_FRAMES=45

modes.MVP_AT=0.62

function modes.ending_age()
local now=OF.hud.now()
local st=modes.ENDING
if st.last==nil or now-st.last>2 then
st.since,st.resultsAt=now,nil
end
st.last=now
return now-st.since
end

function modes.results_age()
modes.ending_age()
local st=modes.ENDING
local now=OF.hud.now()
if st.resultsAt==nil then st.resultsAt=now end
return now-st.resultsAt
end

modes.RESULTS_HEADLINE_AT=0.32

local function render_moment()
local mode=modes.current()
local text=nil
local kind="draw"
local word=nil

kind,word,text=modes.verdict()
local age=modes.ending_age()
local sub=text or""
local decided=modes.decided_line()
if decided~=""then sub=(sub~=""and(sub.." - ")or"")..decided end

modes.ending_banners(kind,word,sub,age)
OF.hud.banner_draw()

if age>=modes.BANNER_RULES.mvpAt then
local board,right=modes.results_board()
local top=board[1]
if top~=nil and modes.top_tied(board)then top=nil end
if top~=nil then
OF.hud.cue_once("mvp"..tostring(modes.ENDING.since),"mvp")
OF.hud.mvp({name=top.name,stat=right(top),localIndex=top.localIndex},
age-modes.BANNER_RULES.mvpAt,
{y=modes.MVP_AT})
end
end
end

local RESULT_ROWS={}

local RESULT_BOARD={podium=true,columns={""}}

do
local REACH={word="",n=0,sub=nil}
function modes.reach_of(board)
local mode=modes.current()
if mode==nil or type(mode.reach)~="function"then return nil end
local ok,n,word=pcall(mode.reach)
n=ok and math.floor(tonumber(n)or 0)or 0
if n<=0 then return nil end
REACH.n,REACH.word=n,OF.lang.t(word or"Round")
local total,any=0,false
for _,entry in ipairs(board or{})do
local v=tonumber(entry.score)
if v~=nil then total,any=total+v,true end
end
REACH.sub=any and OF.lang.fill("Score @",tostring(math.floor(total)))or nil
return REACH
end
end

function modes.board_sub()
local H=OF.hud
if H~=nil and type(H.band_area)=="function"and H.band_area()~=nil then return""end
if modes.top_tied()then return OF.lang.t("A tie - first place is shared")end
return modes.winner_line()
end

function modes.top_tied(board)
board=board or modes.results_board()
if board==nil or#board<2 then return false end
local places=modes.board_places(board)
return places[1]==1 and places[2]==1
end

modes.TEAM_RESULT_SIDES={}
function modes.team_sides()
local sides=modes.TEAM_RESULT_SIDES
for index=#sides,1,-1 do sides[index]=nil end
local winner=modes.winning_side()
local cur=modes.current()
local cluster=nil
for index=1,modes.side_lists()do
local rows,title,colour=modes.side_list(index)
local side={label=title,rows={}}
if type(colour)=="table"and colour.r~=nil then
side.colour={colour.r,colour.g,colour.b}
if colour.key~=nil and OF.util.asks(OF.teams,"score")then

if cluster==nil and cur~=nil then
local okC,got=pcall(modes.cluster_for,cur)
cluster=okC and got or false
end
local total=tonumber(modes.side_total(cur,colour.key,cluster or nil))
side.score=total or OF.teams.score(colour.key)
side.winner=winner~=nil and colour.key==winner
end
end
for j,row in ipairs(rows or{})do
side.rows[j]={name=row.name,score=row.right or"",out=row.out,
you=row.localIndex==0,localIndex=row.localIndex}
end
sides[#sides+1]=side
end
return sides
end

function modes.team_results(left,age)
local mode=modes.current()
local sides=modes.team_sides()
if#sides==0 then return 0 end

local won=false
for _,side in ipairs(sides)do if side.winner then won=true end end
local _,_,_,_,xs=OF.hud.team_board(sides,{
title=mode~=nil and OF.lang.t(mode.name)or"",
sub=won and""or modes.board_sub(),
key="teams"..tostring(modes.ENDING.resultsAt),
minX=left,
},age)
modes.sideResultsX=xs or{}
return#sides
end

modes.RESULTS_IRIS=16
modes.resultsSince=nil
function modes.results_wait()
local since=modes.resultsSince
if since==nil or OF.hud==nil or type(OF.hud.now)~="function"then return false end
local age=OF.hud.now()-since
return age>=0 and age<modes.RESULTS_IRIS
end

do
local endTiles={{},{},{}}
function modes.end_tiles(mode,localIndex)
if mode==nil or localIndex==nil or type(mode.end_stat)~="function"then return nil end
local keys=modes.contract_value(mode,"endStats")
if type(keys)~="table"or#keys==0 then return nil end
local n=0
for i=1,math.min(3,#keys)do
local ok,fig=pcall(mode.end_stat,keys[i],localIndex)
if ok and fig~=nil then
n=n+1
endTiles[n][1],endTiles[n][2]=tostring(fig),OF.lang.t(keys[i])
end
end
for i=n+1,3 do endTiles[i][1],endTiles[i][2]=nil,nil end
if n==0 then return nil end
return endTiles
end
end

function modes.board_stat(key,localIndex)
if localIndex==nil then return nil end
local board=modes.results_board()
for index,entry in ipairs(board or{})do
if entry.localIndex==localIndex then
if key=="Score"then return entry.score end
if key=="Time"then
local at=entry.home or entry.lasted
if at~=nil then return modes.clock(at)end

if type(entry.right)=="string"and entry.right~=""then return entry.right end
return nil
end
if key=="Place"then
local place=modes.board_places(board)[index]
return place~=nil and("#"..tostring(place))or nil
end
return nil
end
end
return nil
end

local function render_results()
local H=OF.hud
if modes.results_wait()then
modes.ending_age()
return
end
local screenWidth=djui_hud_get_screen_width()

local left=0
if OF.util.asks(OF.standings,"results_board")then
local title,standing,sx,sy=OF.standings.results_board()
if title~=nil then
local bx,_,bw=OF.util.board_box(sx,sy,title,standing,nil)
left=bx+bw+16
end
end

local board,right=modes.results_board()
local shown=modes.results_age()
H.banner_draw()

local own=modes.current()
if own~=nil and type(own.results_card)=="function"then
local ok,drawn=pcall(own.results_card,left,shown)
if OF.util.report(ok,drawn)and drawn then return end
end

if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then
modes.team_results(left,shown)
return
end
if#board==0 then return end

local rows=RESULT_ROWS
local count=#board

local places=modes.board_places(board)
for place=1,count do
local entry=board[place]
local row=rows[place]
if row==nil then
row={}
rows[place]=row
end
row.name=entry.name
row.score=right(entry)
row.you=entry.localIndex==0
row.out=false
row.localIndex=entry.localIndex
row.place=places[place]
end
for place=#rows,count+1,-1 do rows[place]=nil end
local mode=modes.current()
RESULT_BOARD.title=mode~=nil and OF.lang.t(mode.name)or""
RESULT_BOARD.sub=modes.board_sub()
RESULT_BOARD.minX=left
RESULT_BOARD.reach=modes.reach_of(board)
RESULT_BOARD.mvpTiles=modes.end_tiles(mode,board[1]and board[1].localIndex or nil)
RESULT_BOARD.noMvp=modes.top_tied(board)

RESULT_BOARD.reveal="up"
RESULT_BOARD.key="results"..tostring(modes.ENDING.resultsAt)
H.scoreboard(rows,RESULT_BOARD,shown)
end

local function render_strip()
if modes.state()==modes.ACTIVE then return end

local lines=modes.strip_lines(false)
if#lines==0 then return end

local head=table.remove(lines,1)
local opts={accent=OF.GOLD,exact=modes.paused()}
if#lines>0 then opts.under=lines end
OF.util.banner(head.text,head.scale,head.r,head.g,head.b,255,opts)
end

local function render_out()
if modes.state()~=modes.ACTIVE then return end

if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then
return
end

local mode=modes.current()
if mode~=nil and mode.saysOut==true then return end

local now=get_global_timer~=nil and get_global_timer()or 0
if modes.role(0)=="out"and modes.outSaidAt~=nil and now-modes.outSaidAt<=1 then return end

return
end

function modes.out_banner(word,offer)
modes.outSaidAt=get_global_timer~=nil and get_global_timer()or 0
if modes.out_plate_up()then return false end
return modes.state_word("out",modes.state_case(OF.lang.t(word or"Out")),
{prio=modes.STATE_PRIO.out,tone="mute",colour=true})
end

function modes.away_banner(text)
return OF.util.round_line(OF.lang.t(text),"line","dim")
end

do
local SIDE_X,SIDE_Y=0.03,0.24
local sideOpts={scale=0.85,columns=1}
local sideRows={}
local sideLists={}
local sideTitles={}
local sideColours={}
local sideTotals={}
local listCount=0

local function list_rows(index)
local rows=sideRows[index]
if rows==nil then
rows={}
sideRows[index]=rows
end
return rows
end

local function put_row(rows,count,entry,right)
local row=rows[count]
if row==nil then
row={}
rows[count]=row
end
row.localIndex=entry.localIndex
row.name=entry.np.name
row.right=right
row.score=OF.util.score(entry.localIndex)
row.place=nil
row.out=false
return row
end

local function trim(rows,count)
for index=#rows,count+1,-1 do rows[index]=nil end
end

local role_groups,role_heading

local function by_standing(a,b)
if a.score~=b.score then return a.score>b.score end
return a.name<b.name
end

local function by_in_then_score(a,b)
if a.out~=b.out then return not a.out end
return by_standing(a,b)
end

local groupPool,groups={},{}
local function by_size(a,b)
if a.count~=b.count then return a.count<b.count end
return a.role<b.role
end
function role_groups(played)
for index=#groups,1,-1 do groups[index]=nil end
for _,entry in ipairs(played)do
local role=modes.role(entry.localIndex)
if role~=""and modes.OUT_ROLES[role]~=true then
local found=nil
for _,group in ipairs(groups)do
if group.role==role then found=group end
end
if found==nil then
found=groupPool[#groups+1]
if found==nil then
found={}
groupPool[#groups+1]=found
end
found.role,found.count=role,0
groups[#groups+1]=found
end
found.count=found.count+1
end
end

if#groups>1 then table.sort(groups,by_size)end
return groups
end

function role_heading(role)

local playing=modes.current()
if playing~=nil and type(playing.sideTitle)=="function"then
local said=playing.sideTitle(role)
if type(said)=="string"and said~=""then return OF.lang.t(said)end
end
local word=OF.lang.t(role)
return word:sub(1,1):upper()..word:sub(2)
end

local OUT_GREY={grey=true}

local function add_list(title,rows,colour)
listCount=listCount+1
sideLists[listCount]=rows
sideTitles[listCount]=title
sideColours[listCount]=colour or false
sideTotals[listCount]=false
end

function modes.role_paint(mode,localIndex)
if mode==nil or type(mode.paint)~="function"or localIndex==nil then
return nil
end
local ok,colour=pcall(mode.paint,localIndex)
if not ok or type(colour)~="table"or colour.r==nil then return nil end
return colour
end

function modes.side_total(mode,key,cluster)

if type(cluster)=="table"then
for _,side in ipairs(cluster.all or{})do
if side.key==key and type(side.score)=="number"then return tostring(side.score)end
end
for _,side in ipairs({cluster.left,cluster.right})do
if type(side)=="table"and side.key==key and type(side.score)=="number"then
return tostring(side.score)
end
end
end
local ok,total
if mode~=nil and mode.resultsBy=="survival"then
ok,total=pcall(modes.side_still_in,key)
elseif mode~=nil and type(mode.side_score)=="function"then
ok,total=pcall(mode.side_score,key)
else
ok,total=pcall(OF.teams.score,key)
end
if not ok or type(total)~="number"then return false end
return tostring(math.floor(total+0.5))
end

modes.playersSaid={count=nil,lang=nil,text=nil}
function modes.side_lists()
listCount=0
local mode=modes.current()
if mode==nil then return 0 end
if mode.sideBoard==false and not modes.is_waiting()then return 0 end

local waiting=modes.is_waiting()

local played=waiting and modes.participants()
or(modes.is_running()and modes.board_roster()or modes.played())
if#played==0 then return 0 end

if waiting then
local rows=list_rows(1)
local count=0
for _,entry in ipairs(played)do
count=count+1
put_row(rows,count,entry,"")
end
trim(rows,count)
table.sort(rows,by_standing)
add_list(OF.lang.fill("Waiting (@)",tostring(count).."/"
..tostring(mode.minPlayers or 2)),rows)
return listCount
end

if type(mode.sidePlain)=="function"then
local ok,plain=pcall(mode.sidePlain)
if ok and plain==true then
local rows=list_rows(1)
local count=0
for _,entry in ipairs(played)do
count=count+1
put_row(rows,count,entry,nil)
end
trim(rows,count)
table.sort(rows,function(a,b)return a.name<b.name end)

local said,lang=modes.playersSaid,OF.lang.current()
if said.count~=count or said.lang~=lang then
said.count,said.lang,said.text=count,lang,OF.lang.fill("Players (@)",count)
end
add_list(said.text,rows)
return listCount
end
end

if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then
local okC,cluster=pcall(modes.cluster_for,mode)
if not okC then cluster=nil end
for sideIndex,team in ipairs(OF.teams.LIST)do
local rows=list_rows(sideIndex)
local count=0
for _,entry in ipairs(played)do
if OF.teams.of(entry.localIndex)==team.key then
count=count+1

put_row(rows,count,entry,modes.standing(entry.localIndex)or"0")
end
end
trim(rows,count)
table.sort(rows,by_standing)
if count>0 then

local heading=nil
if type(mode.sideHeading)=="function"then
local ok,said=pcall(mode.sideHeading,team.key,count)
if ok and type(said)=="string"and said~=""then heading=said end
end
add_list(heading or OF.lang.fill("@ (@)",OF.lang.t(OF.teams.side_name(team.key)),count),
rows,team)
sideTotals[listCount]=modes.side_total(mode,team.key,cluster)
end
end
return listCount
end

local groups=waiting and{}or role_groups(played)
if#groups>=2 and(mode.resultsBy~="survival"or mode.sideRoles==true)then
for index,group in ipairs(groups)do
local rows=list_rows(index)
local count=0
for _,entry in ipairs(played)do
if modes.role(entry.localIndex)==group.role then
count=count+1
put_row(rows,count,entry,modes.standing(entry.localIndex)or"")
end
end
trim(rows,count)
table.sort(rows,by_standing)

local same=true
for index=2,count do
if rows[index].right~=rows[1].right then same=false end
end
if same then
for index=1,count do rows[index].right=nil end
end

add_list(OF.lang.fill("@ (@)",role_heading(group.role),count),rows,
modes.role_paint(mode,rows[1]and rows[1].localIndex))
end
local outRows=list_rows(#groups+1)
local outCount=0
for _,entry in ipairs(played)do
if modes.OUT_ROLES[modes.role(entry.localIndex)]==true then
outCount=outCount+1
put_row(outRows,outCount,entry,nil).out=true
end
end
trim(outRows,outCount)
if outCount>0 then
table.sort(outRows,by_standing)
add_list(OF.lang.fill("Out (@)",outCount),outRows,OUT_GREY)
end
return listCount
end

if mode.resultsBy=="survival"and not waiting then
local rows=list_rows(1)
local n,count,inCount=0,0,0
for _,entry in ipairs(played)do
n=n+1
local role=modes.role(entry.localIndex)
local out=modes.OUT_ROLES[role]==true
local row=put_row(rows,n,entry,
out and OF.lang.t("out")or modes.standing(entry.localIndex))
row.out=out

if out or modes.still_in_role(mode,role)then count=count+1 end
if not out and modes.still_in_role(mode,role)then inCount=inCount+1 end
end
trim(rows,n)
if n>1 then table.sort(rows,by_in_then_score)end
add_list(OF.lang.fill("Still in: @ of @",inCount,count),rows,OUT_GREY)
return listCount
end

local rows=list_rows(1)
local count=0
for _,entry in ipairs(played)do
count=count+1
put_row(rows,count,entry,modes.standing(entry.localIndex)or"")
end
trim(rows,count)
table.sort(rows,by_standing)
for place,row in ipairs(rows)do row.place=place end

local heading=mode.boardTitle or(mode.target~=nil and mode.target.unit)or"Standings"
add_list(waiting and OF.lang.fill("Waiting (@)",count)or OF.lang.t(heading),rows)
return listCount
end

modes.SIDE_BOARD_ROWS=16
local cappedRows={}
function modes.board_cap(rows,most,into)
if rows==nil or#rows<=most then return rows end
local mine=nil
for index,row in ipairs(rows)do
if row.localIndex==0 then mine=index end
end

local out=into or cappedRows
for index=#out,1,-1 do out[index]=nil end
for index=1,most do out[index]=rows[index]end
if mine~=nil and mine>most then out[most]=rows[mine]end
return out
end

modes.cappedSides={}

function modes.side_list(index)
return sideLists[index],sideTitles[index],sideColours[index]or nil
end

local rowColour,rowList=nil,nil
local function side_colour()return rowColour.r,rowColour.g,rowColour.b end
local function out_colour(index)
local row=rowList~=nil and rowList[index]or nil
if row~=nil and row.out then return 150,150,150 end
return OF.util.name_colour()
end

modes.sideEnd=nil

function modes.side_bottom()
return modes.sideEnd
end

local function side_layout()

if OF.util.asks(OF.scoreboard,"showing")and OF.scoreboard.showing()then
return nil
end

if modes.blind_now()then return nil end
local live=modes.state()==modes.ACTIVE and not modes.paused()
local lists=modes.side_lists()
if lists==0 then return nil end

if live then
for index=1,lists do
local into=modes.cappedSides[index]or{}
modes.cappedSides[index]=into
sideLists[index]=modes.board_cap(sideLists[index],modes.SIDE_BOARD_ROWS,into)
end
end

local x=djui_hud_get_screen_width()*SIDE_X
local y=djui_hud_get_screen_height()*SIDE_Y
local total=0
for index=1,lists do total=total+#sideLists[index]end

local playing=modes.current()
sideOpts.wide=playing~=nil and tonumber(playing.boardWide)or nil

sideOpts.share=playing~=nil and tonumber(playing.boardShare)or nil
local from=y
local widest=0
for _=1,2 do
sideOpts.scale,sideOpts.columns=OF.util.board_fit(total+lists,lists,
y-5,OF.util.board_bottom()-18*lists)
widest=0
for index=1,lists do
sideOpts.titleRight=sideTotals[index]or nil
widest=math.max(widest,select(9,OF.util.board_measure(y,
sideTitles[index],sideLists[index],sideOpts)))
end
sideOpts.titleRight=nil
local moved=OF.util.board_top(x,from,widest)
if moved==y then break end
y=moved
end
return lists,x,y,widest
end

local function board_under_card()
if OF.arms~=nil and type(OF.arms.picking)=="function"and OF.arms.picking()==true then return true end

local mode=modes.current()
return mode~=nil and type(mode.card_up)=="function"and mode.card_up()==true
end

modes.renderPass,modes.sidePass,modes.sideLaid=0,-1,{}
local function side_layout_once()
local laid=modes.sideLaid
if modes.sidePass==modes.renderPass then
return laid.lists,laid.x,laid.y,laid.widest
end
local lists,x,y,widest=side_layout()
laid.lists,laid.x,laid.y,laid.widest=lists,x,y,widest
modes.sidePass=modes.renderPass
modes.sideLayouts=(modes.sideLayouts or 0)+1
return lists,x,y,widest
end

function modes.side_board_right()
if board_under_card()then return nil end
local lists,x,_,widest=side_layout_once()
if lists==nil then return nil end
return x+widest+16
end

function modes.side_board()
modes.sideEnd=nil
if board_under_card()then return false end
local lists,x,y=side_layout_once()

modes.sidePass=-1
if lists==nil then return false end

for index=1,lists do
local colour=sideColours[index]
if colour==OUT_GREY then
rowList=sideLists[index]
sideOpts.colour,sideOpts.titleColour=out_colour,nil
elseif colour then
rowColour=colour
sideOpts.colour,sideOpts.titleColour=side_colour,colour
else
sideOpts.colour,sideOpts.titleColour=nil,nil
end
sideOpts.titleRight=sideTotals[index]or nil
y=OF.util.board(x,y,sideTitles[index],sideLists[index],sideOpts)+8
end
sideOpts.colour,sideOpts.titleColour,sideOpts.titleRight=nil,nil,nil
modes.sideEnd=y
return true
end
end

modes.UNDERLAY_STATES={[modes.COUNTDOWN]=true,[modes.ACTIVE]=true,[modes.MOMENT]=true,
[modes.RESULTS]=true}

modes.underlayPass=-1
function modes.draw_underlay(state)
if not modes.UNDERLAY_STATES[state]or modes.underlayPass==modes.renderPass then return false end
local under=modes.current()
if under==nil or under.underlay==nil then return false end
modes.underlayPass=modes.renderPass
OF.util.report(pcall(under.underlay))
return true
end
local function render()
modes.renderPass=modes.renderPass+1
local state=modes.state()

modes.draw_blind()

modes.draw_underlay(state)
if OF.util.menu_has_screen()then return end

djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)

if state==modes.OFF then
return
end

if OF.groups.outside_round()then
return
end

modes.draw_underlay(state)
if state~=modes.LOBBY then render_strip()end
render_out()

if state==modes.LOBBY then

render_bar(true)
local replaying=OF.util.asks(OF.replay,"playing")and OF.replay.playing()~=nil
if not replaying then pcall(modes.side_board)end
elseif state==modes.COUNTDOWN then
render_countdown()
elseif state==modes.ACTIVE then
render_bar(false)
local mode=modes.current()
local boards=OF.util.boardsDrawn or 0

local replaying=OF.util.asks(OF.replay,"playing")
and OF.replay.playing()~=nil
if mode~=nil and mode.hud~=nil and not replaying then modes.mode_hud(mode)end
if not replaying then modes.own_tags_hud()end

if not replaying and OF.ghostlook~=nil and OF.util.asks(OF.ghostlook.race,"hud")then pcall(OF.ghostlook.race.hud)end

if mode~=nil and(mode.quickChat==true or(OF.util.asks(OF.quickchat,"side_round")
and OF.quickchat.side_round()))and OF.util.asks(OF.quickchat,"render")then
OF.quickchat.render()
end

modes.render_respawn_wait()

if(OF.util.boardsDrawn or 0)==boards and not replaying
and not(mode~=nil and mode.ownSideList==true)then
modes.side_board()
end

modes.draw_state_line()

modes.late_card(mode)

render_go()
elseif state==modes.MOMENT then
render_moment()

if OF.util.asks(OF.hud,"feed_draw")and OF.util.asks(OF.hud,"screen")then
local _,sh=OF.hud.screen()
OF.hud.feed_draw(nil,math.max(OF.hud.MARGIN or 8,OF.util.counters_bottom(sh)+8))
end
elseif state==modes.RESULTS then
render_results()
end

if state==modes.MOMENT or state==modes.RESULTS then
local cur=modes.current()
if cur~=nil and type(cur.after_hud)=="function"then
OF.util.report(pcall(cur.after_hud,state))
end
end

if OF.util.asks(OF.replay,"hud")then OF.replay.hud()end
end

modes.PODIUM_HOLDER="ending"
modes.PODIUM_BITS={}
for _,name in ipairs({"HUD_DISPLAY_FLAG_LIVES","HUD_DISPLAY_FLAG_COIN_COUNT",
"HUD_DISPLAY_FLAG_STAR_COUNT","HUD_DISPLAY_FLAG_CAMERA_AND_POWER",
"HUD_DISPLAY_FLAG_CAMERA","HUD_DISPLAY_FLAG_POWER",
"HUD_DISPLAY_FLAG_TIMER","HUD_DISPLAY_FLAG_KEYS"})do
local value=_G[name]
if type(value)=="number"then table.insert(modes.PODIUM_BITS,value)end
end
modes.podiumHeld=false

function modes.ending_shown()
local state=modes.state()
if(state==modes.MOMENT or state==modes.RESULTS)and modes.hears_round()then
return true
end
local run=OF.speedrun

local G=OF.groups
return run~=nil and run.RESULTS~=nil
and gGlobalSyncTable.ofRunState==run.RESULTS
and(G==nil or type(G.in_run)~="function"or G.in_run())
end

function modes.hold_the_ending_hud()
local wanted=modes.ending_shown()
if not wanted and not modes.podiumHeld then return false end
modes.podiumHeld=wanted
for _,bit in ipairs(modes.PODIUM_BITS)do
OF.util.hud_hide(bit,modes.PODIUM_HOLDER,wanted)
end
return wanted
end

local function scenery_update()

if modes.round_row_pending()>0 then modes.drain_round_row()end

modes.settle_stillness()

modes.settle_ending()

modes.settle_winner()

modes.settle_role_grace()

modes.relay_frame()

modes.lead_job_frame()

modes.hand_frame()

modes.eye_frame()

modes.note_tag_moves()
modes.contact_tags()

modes.claim_frame()

modes.settle_cam_walls()

modes.round_sounds_update()
modes.hold_the_ending_hud()

modes.picks_frame()
if modes.state()==modes.OFF then modes.stand_tokens()return end

if modes.state()==modes.LOBBY then modes.stand_tokens()return end
local mode=modes.current()

if mode~=nil and mode.scenery~=nil and OF.groups~=nil then
if OF.groups.mine()==modes.group_of(mode)then
modes.sceneryShown=mode.key
modes.call(mode,"scenery")
elseif modes.sceneryShown==mode.key then
modes.sceneryShown=nil
modes.sceneryGone=true
OF.util.pass_memo_bump()
modes.call(mode,"scenery")
modes.sceneryGone=false
OF.util.pass_memo_bump()
end
end
modes.stand_tokens()
end

modes.tokenUp={}

modes.tokenFree=modes.tokenFree or{}
function modes.pose_free(name)
if name~=nil then modes.tokenFree[name]=true end
end
function modes.stand_tokens()
if not OF.util.on_planet()then
if next(modes.tokenUp)~=nil then modes.tokenUp={}end
return
end
local GP,M=OF.gravplanet,OF.gravaxes
for name,token in pairs(modes.tokens)do
if modes.tokenFree[name]then
modes.tokenUp[name]=nil
elseif token~=nil and token.activeFlags~=nil and token.activeFlags~=0 then
local rec=modes.tokenUp[name]
local p,y,r=token.oFaceAnglePitch or 0,token.oFaceAngleYaw or 0,token.oFaceAngleRoll or 0
local yaw=y
if rec~=nil and rec.o==token and p==rec.p and r==rec.r then yaw=rec.yaw+(y-rec.y)end
yaw=M.s16(yaw)
GP.stand_on(token,token.oPosX,token.oPosY,token.oPosZ,0,yaw)
if rec==nil then
rec={}
modes.tokenUp[name]=rec
end
rec.o,rec.yaw=token,yaw
rec.p,rec.y,rec.r=token.oFaceAnglePitch,token.oFaceAngleYaw,token.oFaceAngleRoll
else
modes.tokenUp[name]=nil
end
end
end

function modes.round_holds_me()
local G=OF.groups
if G==nil or type(G.of)~="function"or type(G.has_list)~="function"then return true end
local mine,mg=G.of(0),G.MODE
local mode=modes.current()
if mode~=nil and modes.contract_value(mode,"group")=="RUN"then mg=G.RUN end

return mine==mg or(mine==G.FREE and not G.has_list(mg))
end

hook_event(HOOK_UPDATE,register_with_of_net)
hook_event(HOOK_UPDATE,host_update)
hook_event(HOOK_UPDATE,local_update)
hook_event(HOOK_UPDATE,scenery_update)

function modes.may_leave_level()

if OF.groups~=nil and type(OF.groups.round_here)=="function"and not OF.groups.round_here(true)then
return true
end

if modes.is_waiting()then
if modes.strandedFrom then return true end
local waiting=modes.current()
if waiting~=nil and waiting.wholeGame then return true end
return not OF.util.can_play(0)
end
if not modes.is_running()then return true end

if modes.strandedFrom then return true end

local playing=modes.current()
if playing~=nil and playing.wholeGame then return true end

local role=modes.my_role()
if role==""or role==modes.WAITING then return true end
if not OF.util.can_play(0)then return true end

if modes.is_out(0)then return true end

return false
end

function modes.whole_exit_lock()
local mode=modes.current()
if mode==nil or mode.wholeGame~=true or not modes.is_running()then return nil end
if modes.state()~=modes.ACTIVE or not OF.util.can_play(0)or modes.is_out(0)then return nil end
if type(mode.exitLock)=="function"then
local ok,why=pcall(mode.exitLock)
return ok and why or nil
end
local role=modes.my_role()
if role==nil or role==""or role==modes.WAITING then return nil end
local mine=gNetworkPlayers[0]
if mine==nil then return nil end
for i=1,MAX_PLAYERS-1 do
local np=gNetworkPlayers[i]
if np~=nil and np.connected and np.currLevelNum==mine.currLevelNum
and modes.in_contention(i)and not modes.is_out(i)then
local other=modes.role(i)
if other~=nil and other~=""and other~=role and other~=modes.WAITING then
return"opponent"
end
end
end
return nil
end

modes.roundLevel=nil

local function also_list(held)
local list={}
for other in pairs((held or{}).also or{})do table.insert(list,other)end
return list
end

local function warp_back(held,level,area)
if level==nil or level==held.level then
return OF.net.warp_local(held.level,area,held.act,also_list(held))
end
local also={held.level}
for other in pairs(held.also or{})do
if other~=level then table.insert(also,other)end
end
local went=OF.net.warp_local(level,area,held.act,also)
modes.hold_here(held.level,held.area,held.act,also_list(held))
return went
end

local REJOIN_GRACE=90
local REJOIN_TRIES=4

local insideBefore=false

local returnTo=nil

local heldOutFor=0
local rejoinTries=0

modes.strandedFrom=false

local throwBack=nil

local throwBackLevel=nil

function modes.owed_throw_back()
return throwBack
end

function modes.rejoin_update()
local held=modes.roundLevel
if held==nil or modes.strandedFrom then
heldOutFor=0
return false
end
if modes.may_leave_level()then
heldOutFor=0
return false
end

local np=gNetworkPlayers[0]

if np==nil or np.currLevelNum==nil or np.currLevelNum==0 then
heldOutFor=0
return false
end

if throwBack~=nil then
local area=throwBack
local level=throwBackLevel or held.level
throwBack,throwBackLevel=nil,nil

if returnTo~=nil then returnTo.warped=true end
if warp_back(held,level,area)then
heldOutFor=0
return true
end

if returnTo~=nil and returnTo.landing then returnTo=nil end
if returnTo~=nil then returnTo.warped=nil end

modes.hold_here(held.level,held.area,held.act,also_list(held))

insideBefore=false
end

if modes.holds_level(np.currLevelNum)then
heldOutFor=0
rejoinTries=0

insideBefore=true
return false
end

heldOutFor=heldOutFor+1

local grace=insideBefore and 0 or REJOIN_GRACE
if heldOutFor<grace then return false end
heldOutFor=0

local aimed=held.area
if insideBefore then
insideBefore=false
local spot=modes.return_spot(held.level)
if spot~=nil then
aimed=spot.area
returnTo={area=spot.area,x=spot.x,y=spot.y,z=spot.z}
end
end

rejoinTries=rejoinTries+1
if rejoinTries>REJOIN_TRIES then
modes.strandedFrom=true
OF.notify.show("The round's level will not let you in.","bad",6)

OF.notify.show(
"Type /sitout to sit rounds out.",
"info",7)
return false
end

if rejoinTries==1 then
OF.notify.show("Taking you to the round","info",4)
end
if OF.net.warp_local(held.level,aimed,held.act,also_list(held))then
return true
end

returnTo=nil
if aimed~=held.area then
modes.hold_here(held.level,held.area,held.act,also_list(held))
OF.net.warp_local(held.level,held.area,held.act,also_list(held))
end
return true
end

local stoodAt=nil

local escapes=0
local settledFor=0
local SETTLED=90
local ESCAPES_BEFORE_GIVING_UP=2

local diedInside=false

local diedAt=nil

function modes.mark_died_inside()
diedInside=true

diedAt=nil
if stoodAt~=nil then
diedAt={level=stoodAt.level,area=stoodAt.area,
x=stoodAt.x,y=stoodAt.y,z=stoodAt.z}
else

local m=gMarioStates[0]
local np=gNetworkPlayers[0]
if m~=nil and m.pos~=nil and np~=nil then
diedAt={level=np.currLevelNum,area=np.currAreaIndex,
x=m.pos.x,y=m.pos.y,z=m.pos.z}
end
end
return true
end

function modes.died_inside()
return diedInside
end

function modes.died_at()
if diedAt==nil then return nil end
return{level=diedAt.level,area=diedAt.area,
x=diedAt.x,y=diedAt.y,z=diedAt.z}
end

function modes.death_spot(level)
if not diedInside then return nil end

if not modes.is_running()then return nil end

local mode=modes.current()
if mode==nil or type(mode.death_place)~="function"then return nil end

if not OF.util.can_play(0)then return nil end

local ok,at=pcall(mode.death_place,modes.died_at())
if not ok then
OF.util.report(false,at)
return nil
end
if type(at)~="table"then return nil end
if type(at.x)~="number"or type(at.y)~="number"
or type(at.z)~="number"then
return nil
end

if at.level~=nil and at.level~=level then return nil end

local held=modes.roundLevel
local area=at.area
if type(area)~="number"then
area=held~=nil and held.area or 1
end

local yaw=type(at.faceYaw)=="number"and(math.floor(at.faceYaw)%0x10000)or nil
return{area=area,x=at.x,y=at.y,z=at.z,yaw=yaw}
end

do
local fakeOwed=nil
modes.fakeDeaths=0

function modes.forget_fake_death()
fakeOwed=nil
end

function modes.fake_death_owed()
return fakeOwed
end

function modes.fakes_death()
if modes.state()~=modes.ACTIVE then return false end
local mode=modes.current()
if mode==nil or modes.contract_value(mode,"death")~="fake"then return false end
if not OF.util.can_play(0)then return false end
local G=OF.groups
if G~=nil and type(G.mine)=="function"and G.mine()~=G.MODE then return false end
return true
end

local function room_spot(at,level)
if type(at)~="table"or type(at.x)~="number"or type(at.y)~="number"
or type(at.z)~="number"then
return nil
end
if at.level~=nil and at.level~=level then return nil end
local area=at.area
if type(area)~="number"then
local held=modes.roundLevel
area=held~=nil and held.area or 1
end
return{area=area,x=at.x,y=at.y,z=at.z,yaw=at.yaw}
end

modes.FFA_WANT=16
function modes.ffa_respawn(from)
if OF.util.asks(OF.shooter,"ffa_respawn_point")then
local ok,at=pcall(OF.shooter.ffa_respawn_point)
if ok and type(at)=="table"and type(at.x)=="number"then return at end
end
local here=modes.here_place(0)
if here==nil then return nil end
local ok,list=pcall(modes.surveyed_list,here,"points",modes.FFA_WANT)
if not ok or type(list)~="table"or list[2]==nil then return nil end
local ranked=modes.rank_spawns(list,{enemies=modes.spawn_bodies(nil,here),from=from})
local free=0
for _,r in ipairs(ranked)do
if not r.busy then free=free+1 end
end
local pool=math.max(1,math.floor((free>0 and free or#ranked)/2))
local pick=ranked[math.random(1,pool)]
if pick==nil or type(pick.spot)~="table"then return nil end
local s=pick.spot
return{x=s.x,y=s.y,z=s.z,level=here.level,area=here.area}
end

function modes.respawn_spot(level)
local spot=modes.death_spot(level)
if spot~=nil then return spot end
if not modes.is_running()or not OF.util.can_play(0)then return nil end
local mode=modes.current()
local rule=modes.contract_value(mode,"respawn")
local from=modes.died_at()
local sides=OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()
local at=nil
if(rule=="team"or rule=="base")and sides then
local ok,got=pcall(modes.team_respawn,OF.teams.of(0),from,mode)
if ok then at=got end
end
if at==nil and(rule=="ffa"or((rule=="team"or rule=="base")and not sides))then
local ok,got=pcall(modes.ffa_respawn,from)
if ok then at=got end
end
return room_spot(at,level)
end

modes.DEATH_ACTIONS={}
for _,name in ipairs({"ACT_STANDING_DEATH","ACT_DEATH_ON_BACK","ACT_DEATH_ON_STOMACH",
"ACT_QUICKSAND_DEATH","ACT_ELECTROCUTION","ACT_SUFFOCATION","ACT_DROWNING",
"ACT_WATER_DEATH","ACT_EATEN_BY_BUBBA","ACT_DEATH_EXIT","ACT_FALLING_DEATH_EXIT",
"ACT_SPECIAL_DEATH_EXIT"})do
local id=_G[name]
if type(id)=="number"then modes.DEATH_ACTIONS[id]=true end
end

local downMine=false

function modes.is_down(localIndex)
if type(localIndex)~="number"then return false end
if localIndex==0 and fakeOwed~=nil then return true end
local m=gMarioStates[localIndex]
if m~=nil and modes.DEATH_ACTIONS[m.action or 0]==true then return true end
local row=gPlayerSyncTable[localIndex]
return row~=nil and tonumber(row.ofDown)==1
end

function modes.mark_down()
if downMine then return end
downMine=true
OF.util.publish_row(0,"ofDown",1)
end

function modes.down_step(m)
if m==nil or m.playerIndex~=0 then return end
local down=modes.state()==modes.ACTIVE
and(fakeOwed~=nil or modes.DEATH_ACTIONS[m.action or 0]==true)
if down==downMine then return end
downMine=down
OF.util.publish_row(0,"ofDown",down and 1 or 0)
end

function modes.fake_death(m)
if m==nil or m.playerIndex~=0 then return nil end
if fakeOwed~=nil then return false end
if not modes.fakes_death()then return nil end
local np=gNetworkPlayers[0]
if np==nil then return nil end

local spot=modes.respawn_spot(np.currLevelNum)
if spot==nil then
local entry=modes.roundEntry
if entry~=nil and(entry.level==np.currLevelNum
or(OF.util.asks(OF.groups,"vanilla_of")
and OF.groups.vanilla_of(entry.level)==OF.groups.vanilla_of(np.currLevelNum)))then
spot=entry
end
end
if spot==nil or(spot.area~=nil and spot.area~=np.currAreaIndex)then return nil end
fakeOwed={x=spot.x,y=spot.y,z=spot.z,yaw=spot.yaw,frames=2,
level=np.currLevelNum,area=np.currAreaIndex}
return false
end

function modes.count_my_death(reset)
local row=gPlayerSyncTable[0]
if row==nil then return 0 end
local was=tonumber(row.ofGmDeaths)or 0
local n=reset and 0 or(was+1)

if n~=was then OF.util.publish_row(0,"ofGmDeaths",n)end
return n
end

function modes.deaths_of(localIndex)
local row=type(localIndex)=="number"and gPlayerSyncTable[localIndex]or nil
return row~=nil and math.floor(tonumber(row.ofGmDeaths)or 0)or 0
end

function modes.fake_respawn_step(m)
local owed=fakeOwed
if owed==nil or m==nil or m.playerIndex~=0 then return false end
local np=gNetworkPlayers[0]
if np==nil or np.currLevelNum~=owed.level or np.currAreaIndex~=owed.area
or not modes.is_running()or not modes.round_holds_me()then
fakeOwed=nil
return false
end
owed.frames=owed.frames-1
if owed.frames>0 then return false end
fakeOwed=nil

local dying=(OF.util.asks(OF.replay,"dying")and OF.replay.dying(m))
or(m.health or 0)<0x100
or(m.floor~=nil and SURFACE_DEATH_PLANE~=nil and m.floor.type==SURFACE_DEATH_PLANE
and m.pos.y<(m.floorHeight or 0)+2048)
or(ACT_EATEN_BY_BUBBA~=nil and m.action==ACT_EATEN_BY_BUBBA)
if not dying then return false end
local placed=false
if OF.util.asks(OF.doorways,"put_at")then
placed=OF.doorways.put_at(m,owed.x,owed.y,owed.z)==true
end
if not placed then
m.pos.x,m.pos.y,m.pos.z=owed.x,owed.y,owed.z
end
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
if owed.yaw~=nil and m.faceAngle~=nil then
local yaw=owed.yaw
if yaw>=0x8000 then yaw=yaw-0x10000 end
m.faceAngle.y=yaw
end
m.health,m.hurtCounter,m.healCounter=0x880,0,0
m.quicksandDepth=0
m.squishTimer=0
if m.marioObj~=nil and m.marioObj.header~=nil and m.marioObj.header.gfx~=nil then

local node=m.marioObj.header.gfx.node
node.flags=OF.util.add_flag(node.flags,GRAPH_RENDER_ACTIVE or 1)
end
local floor=OF.util.optional("find_floor_height",nil,m.pos.x,m.pos.y+100,m.pos.z)
local onFloor=type(floor)=="number"and m.pos.y-floor<4
OF.util.optional("set_mario_action",nil,m,onFloor and ACT_IDLE or ACT_FREEFALL,0)
m.invincTimer=math.max(m.invincTimer or 0,30)
OF.util.optional("soft_reset_camera",nil,m.area~=nil and m.area.camera or nil)

if owed.yaw~=nil then OF.util.camera_behind_soon()end
modes.give_full_health()
modes.fakeDeaths=modes.fakeDeaths+1
return true
end
end

do

modes.FLANK_KEYS={red="flankRed",blue="flankBlue"}

modes.FLANK_FRESH=1200

modes.FLANK_ZONES={
snd={take=false,
why="Nobody comes back inside a round: every round starts each side "
.."at its own spawn, and a flank would be a second home the bomb "
.."sites were never measured from."},
beaconwar={take=false,
why="A side comes back at its own beacon's plaza or not at all - the beacon "
.."is the respawn, and a flank home would be a second one nobody can break."},
ctf={take=true,
why="The base captures nothing - a capture needs the enemy flag in "
.."hand and your own at home - so coming back at the flank is a "
.."second way into the fight, and the flag stays on its stand."},
oneflag={take=true,
why="The bases are where the flag stands and where it is carried to, "
.."not a thing to stand on; a flank spawn is a second road to the "
.."defenders' base."},
shooter={take=true,
why="Team Deathmatch: two spawn sides keep a winning side from "
.."camping the one place the other comes back to."},
rocketarena={take=true,
why="Deathmatch's team spawns, so Deathmatch's reason."},
fuserush={take=true,
why="Team Deathmatch's spawns: two sides keep a winning side from "
.."camping the one place the other comes back to."},
bounty={take=true,
why="Kill Confirmed is Team Deathmatch with tags: two spawn sides "
.."keep a winning side from camping the one place the other "
.."comes back to, and its tags with it."},

railhaul={take=false,
why="Each side comes back in its own spawn room, which moves up with "
.."every checkpoint; a flank is the map's own, not a spawn."},
domination={take=false,
why="The sides open on points one and two, as the originals "
.."do (each side near its home flag, never split), "
.."and a death comes back only to a point the side holds - a "
.."flank would be a place to arrive from that no point pays for."},
football={take=false,
why="A kickoff formation in the side's own half; a flank is not "
.."on the pitch."},
turbosoccer={take=false,
why="Kickoff places on the side's own half, the game's own; a flank "
.."is not on the field."},

breakthrough={take=false,
why="Kickoff places on the side's own half, the game's own; a flank "
.."is not on the field."},
rimrush={take=false,
why="Kickoff places on the side's own half, the game's own; a flank "
.."is not on the field."},
shellpuck={take=false,
why="Kickoff places on the side's own half, the game's own; a flank "
.."is not on the field."},
golf={take=false,
why="Everybody's ball is on the same tee; there is no flank."},
tennis={take=false,
why="Spots on each court's own half, by the serve; a flank is not "
.."on a court."},
icehockey={take=false,
why="Spots on the side's own half of the rink, as Basketball; a "
.."flank is not on the ice."},
fastbreak={take=false,
why="Spots on the side's own half of the court, as Dodgeball; a "
.."flank is not on the court."},
dodgeball={take=false,
why="Spots on the side's own half of the court, as Volleyball; a "
.."flank is not on the court."},
volleyball={take=false,
why="Rows on the side's own half of the court, as Football."},
copsandrobbers={take=false,
why="The sides are roles: the cops start at the cell they guard."},
frosttag={take=false,
why="The sides are roles and start at the survey's two ends; nobody "
.."respawns on the other side's flank."},
line={take=false,why="No sides: one shared start line."},
flood={take=false,why="No sides: one shared start at the bottom."},
downhill={take=false,why="A session drops in anywhere: the park's own spawns."},
plunge={take=false,why="A touch is the top of the same shaft; a flank would skip it."},
skyrally={take=false,why="No sides: one shared launch deck."},
skytumble={take=false,why="A fall puts the orb back at its last gate; a flank would skip gates."},
shellrace={take=false,why="No sides: one shared start grid."},
}

function modes.flank_capable(key)
local row=key~=nil and modes.FLANK_ZONES[key]or nil
return row~=nil and row.take==true
end

local function a_place(at)
return type(at)=="table"and type(at.x)=="number"
and type(at.y)=="number"and type(at.z)=="number"
end

function modes.team_home(side,mode)
mode=mode or modes.current()
if mode==nil then return nil end

local zone=modes.side_home(side,mode)
if zone~=nil then return zone end
local fn=mode.team_home
if type(fn)~="function"then fn=mode.side_place end
if type(fn)~="function"then return nil end
local ok,at=pcall(fn,side)
if not ok then
OF.util.report(false,at)
return nil
end
if not a_place(at)then return nil end
return at
end

function modes.flank_zone(side,home,mode)
mode=mode or modes.current()
if mode==nil or not modes.flank_capable(mode.key)then return nil end

if OF.util.asks(OF.teams,"count")and OF.teams.count()>2 then return nil end
local key=modes.FLANK_KEYS[side]
if key==nil then return nil end
local place=nil
if type(home)=="table"and type(home.level)=="number"then
place={level=home.level,
area=type(home.area)=="number"and home.area or 1}
else
place=modes.round_place()or modes.here_place(0)
end
if place==nil then return nil end
local list=modes.surveyed_list(place,key)
local first=list~=nil and list[1]or nil
if not a_place(first)then return nil end
return{x=first.x,y=first.y,z=first.z,yaw=first.yaw,
level=type(home)=="table"and home.level or nil,
area=type(home)=="table"and home.area or nil,
flank=true}
end

modes.SPAWN_ZONE_REACH=3600
function modes.spawn_zone(side,home,mode)
mode=mode or modes.current()
if mode==nil or mode.spawnZones~=true or not a_place(home)then return nil end
if side~="red"and side~="blue"then return nil end
if OF.util.asks(OF.teams,"count")and OF.teams.count()>2 then return nil end
if OF.util.on_planet()then return nil end
local other=modes.team_home(side=="red"and"blue"or"red",mode)
if not a_place(other)then return nil end
local place=type(home.level)=="number"
and{level=home.level,area=type(home.area)=="number"and home.area or 1}
or(modes.round_place()or modes.here_place(0))
if place==nil or modes.venue_survey(place)==nil then return nil end
local list=modes.surveyed_list(place,"points")
if list==nil then return nil end
local reach2=modes.SPAWN_ZONE_REACH*modes.SPAWN_ZONE_REACH
local mx,mz=(home.x+other.x)/2,(home.z+other.z)/2
local spots,sx,sy,sz={},0,0,0
for _,p in ipairs(list)do
local dh=(p.x-home.x)^2+(p.z-home.z)^2
local do2=(p.x-other.x)^2+(p.z-other.z)^2
if dh<do2 and dh<=reach2 then
local yaw=(atan2s~=nil and(math.abs(mx-p.x)>1e-6 or math.abs(mz-p.z)>1e-6))
and atan2s(mz-p.z,mx-p.x)or nil
spots[#spots+1]={x=p.x,y=p.y,z=p.z,faceYaw=yaw,
level=home.level,area=home.area}
sx,sy,sz=sx+p.x,sy+p.y,sz+p.z
end
end
if#spots<2 then return nil end
local n=#spots
return{x=sx/n,y=sy/n,z=sz/n,lookX=mx,lookZ=mz,
level=home.level,area=home.area,spots=spots,zone=true}
end

modes.DROP_FALL=3000
local UNSAFE_DROP={}
for _,name in ipairs({"SURFACE_DEATH_PLANE","SURFACE_BURNING","SURFACE_INSTANT_QUICKSAND",
"SURFACE_INSTANT_MOVING_QUICKSAND","SURFACE_DEEP_QUICKSAND","SURFACE_DEEP_MOVING_QUICKSAND",
"SURFACE_QUICKSAND","SURFACE_MOVING_QUICKSAND"})do
if _G[name]~=nil then UNSAFE_DROP[_G[name]]=true end
end
function modes.reachable_drop(spot)
if not a_place(spot)then return nil end

local gx,gy,gz=OF.util.planet_ground(spot.x,spot.y,spot.z,2)
if gx~=nil then return{x=gx,y=gy,z=gz}end
local f=OF.util.optional("find_floor_height",nil,spot.x,spot.y+100,spot.z)
if type(f)~="number"or f<-10000 or spot.y-f>modes.DROP_FALL then return nil end
local surf=OF.util.optional("collision_find_floor",nil,spot.x,f+80,spot.z)
if surf~=nil and UNSAFE_DROP[surf.type]then return nil end
return{x=spot.x,y=math.min(spot.y,f),z=spot.z}
end

function modes.team_spawns(side,mode)
mode=mode or modes.current()
if side~=nil and mode~=nil and mode.spawnFlips==true
and OF.util.asks(OF.teams,"zone_of")then
side=OF.teams.zone_of(side)
end
return modes.zone_spawns(side,mode)
end

function modes.zone_spawns(side,mode)

local zone=modes.side_spots(side,mode)
if zone~=nil then return zone end
local home=modes.team_home(side,mode)

if home==nil then return modes.pair_spots(side,mode)end

local spawnZone=modes.spawn_zone(side,home,mode)
if spawnZone~=nil then return spawnZone.spots end
local flank=modes.flank_zone(side,home,mode)
if flank==nil then return{home}end
return{home,flank}
end

modes.pairKept=nil
function modes.pair_probe(cy)
return function(x,z)
local f=OF.util.optional("find_floor_height",nil,x,cy+300,z)
if not modes.floor_ok(f)or math.abs(f-cy)>300 then return nil end

local floor=OF.util.optional("collision_find_floor",nil,x,cy+300,z)
local kind=floor~=nil and floor.type or nil
if kind~=nil and(kind==SURFACE_BURNING or kind==SURFACE_DEATH_PLANE
or kind==SURFACE_INSTANT_QUICKSAND or kind==SURFACE_INSTANT_MOVING_QUICKSAND
or kind==SURFACE_VERTICAL_WIND)then
return nil
end
return f
end
end

function modes.pair_spots(side,mode)
mode=mode or modes.current()
if mode==nil or mode.spawnFlips~=true or side==nil then return nil end
local T=OF.teams
if not OF.util.asks(T,"pair_zones")or not T.in_play()then return nil end
local sides=T.count()
local index=nil
for i,team in ipairs(T.LIST)do
if team.key==side then index=i end
end
if index==nil then return nil end
local place=modes.round_place()or modes.here_place(0)
if place==nil or type(place.level)~="number"then return nil end
local area=place.area or 1
local round=OF.packet_round~=nil and OF.packet_round()or 0
local kept=modes.pairKept
if kept==nil or kept.round~=round or kept.level~=place.level or kept.area~=area
or kept.mode~=mode.key or kept.sides~=sides then
local zones=nil
local key=OF.util.asks(OF.venues,"at")and OF.venues.at(place.level,area)or nil
local pool=nil
if key~=nil then pool=T.venue_pool(key)end
if pool==nil then pool=T.level_pool({level=place.level,area=area})end
local found=nil
if sides==2 then
found=T.pair_zones(pool)
else

found={}
for k=1,sides do
found[k]=T.side_spots(T.LIST[k].key,{level=place.level,area=area})
if found[k]==nil then found=nil break end
end
key=nil
end
if found~=nil then
zones={}
for k=1,sides do
zones[k]={}
for i,spot in ipairs(found[k])do
local one={x=spot.x,y=spot.y,z=spot.z,yaw=spot.yaw}
if key~=nil and OF.util.asks(OF.warp,"land_spot")then one=OF.warp.land_spot(one)end
one.level,one.area=place.level,area
zones[k][i]=one
end
end
else
local centre=modes.musterCentre
if centre~=nil and centre.level==place.level then
found=T.pair_ring(centre.x,centre.y,centre.z,modes.pair_probe(centre.y),sides)
if found~=nil then
zones=found
for k=1,sides do
for _,one in ipairs(zones[k])do one.level,one.area=place.level,area end
end
end
end
end
if zones==nil then return nil end
kept={round=round,level=place.level,area=area,mode=mode.key,sides=sides,
zones=zones}
modes.pairKept=kept
end
local out={}
for i,spot in ipairs(kept.zones[index])do
out[i]={x=spot.x,y=spot.y,z=spot.z,yaw=spot.yaw,level=spot.level,area=spot.area}
end
return out
end

function modes.side_death_place(from,mode)
if not OF.util.asks(OF.teams,"in_play")or not OF.teams.in_play()then return nil end
return modes.team_respawn(OF.teams.of(0),from,mode)
end

modes.TEAM_SPAWN={HOME_BIAS=250,PRESS_RADIUS=2000,PRESS_COST=700,ROAM_WANT=16}

function modes.team_roams(mode)
mode=mode or modes.current()
local rule=mode~=nil and modes.spawn_rule(mode.key)or nil
return rule~=nil and rule.family=="slayer"
end

function modes.home_pressed(zones,ctx)
local r2=modes.TEAM_SPAWN.PRESS_RADIUS*modes.TEAM_SPAWN.PRESS_RADIUS
local enemies,mates=0,0
for _,zone in ipairs(zones or{})do
for _,eye in ipairs(ctx.enemies or{})do
local dx,dy,dz=eye.x-zone.x,eye.y-zone.y,eye.z-zone.z
if dx*dx+dy*dy+dz*dz<r2 then enemies=enemies+1 end
end
for _,mate in ipairs(ctx.allies or{})do
local dx,dy,dz=mate.x-zone.x,mate.y-zone.y,mate.z-zone.z
if dx*dx+dy*dy+dz*dz<r2 then mates=mates+1 end
end
end
return enemies>=1 and enemies>mates
end

function modes.team_pool(zones,from)
local pool={}
for _,zone in ipairs(zones or{})do pool[#pool+1]=zone end
local here=modes.here_place(0)
if here==nil then return pool end
local ok,list=pcall(modes.surveyed_list,here,"points",modes.TEAM_SPAWN.ROAM_WANT)
if not ok or type(list)~="table"then return pool end
local fresh2=modes.FLANK_FRESH*modes.FLANK_FRESH
for _,spot in ipairs(list)do
local stale=false
if a_place(from)then
local dx,dy,dz=from.x-spot.x,from.y-spot.y,from.z-spot.z
stale=dx*dx+dy*dy+dz*dz<fresh2
end
if not stale and a_place(spot)then
pool[#pool+1]={x=spot.x,y=spot.y,z=spot.z,yaw=spot.yaw,
level=here.level,area=here.area,roam=true}
end
end
return pool
end

function modes.team_roam_respawn(side,from,mode,zones)
local ctx=modes.spawn_context(side,from,mode)
local pool=modes.team_pool(zones,from)
if pool[1]==nil then return nil end
local pressed=modes.home_pressed(zones,ctx)
local T=modes.TEAM_SPAWN
local best,bestScore=nil,nil
for index,spot in ipairs(pool)do
local score=modes.spawn_score(spot,ctx)
if not spot.roam then
score=score+(pressed and-T.PRESS_COST or T.HOME_BIAS)
end

score=score-index*0.001
if bestScore==nil or score>bestScore then best,bestScore=spot,score end
end
return best,pressed
end

function modes.besieged_swap(side,from,mode,zones)
mode=mode or modes.current()
if mode==nil or modes.contract_value(mode,"respawn")~="team"then return nil end
if zones==nil or zones[1]==nil then return nil end
if not OF.util.asks(OF.teams,"count")or OF.teams.count()~=2 then return nil end
local ctx=modes.spawn_context(side,from,mode)
if not modes.home_pressed(zones,ctx)then return nil end
for _,team in ipairs(OF.teams.LIST or{})do
if team.key~=side then
local theirs=modes.team_spawns(team.key,mode)
if theirs~=nil and theirs[1]~=nil and not modes.home_pressed(theirs,ctx)then
return theirs[1]
end
end
end
return nil
end

function modes.team_respawn(side,from,mode)
local zones=modes.team_spawns(side,mode)
if zones==nil then return nil end
if modes.team_roams(mode)then
local pick=modes.team_roam_respawn(side,from,mode,zones)
if pick~=nil then return pick end
end
local swap=modes.besieged_swap(side,from,mode,zones)
if swap~=nil then return swap end
if zones[2]==nil then return zones[1]end
local open={}
for _,zone in ipairs(zones)do
local fresh=false
if a_place(from)then
local dx,dy,dz=from.x-zone.x,from.y-zone.y,from.z-zone.z
fresh=dx*dx+dy*dy+dz*dz
<modes.FLANK_FRESH*modes.FLANK_FRESH
end
if not fresh then table.insert(open,zone)end
end
if open[1]==nil then return zones[1]end
if open[2]==nil then return open[1]end

local ctx=modes.spawn_context(side,from,mode)
local clear={}
for _,zone in ipairs(open)do
local ok=true
for _,eye in ipairs(ctx.enemies or{})do
local dx,dy,dz=eye.x-zone.x,eye.y-zone.y,eye.z-zone.z
if dx*dx+dy*dy+dz*dz<modes.SPAWN_CLEAR*modes.SPAWN_CLEAR
or modes.spawn_seen(eye,zone)then
ok=false
break
end
end
if ok then table.insert(clear,zone)end
end
if clear[1]~=nil then open=clear end
if open[2]==nil then return open[1]end

return modes.pick_spawn(open,ctx)
end
modes.SPAWN_CLEAR=1000

function modes.team_split(side,home,order,mode)
if home==nil then return nil end
local flank=modes.flank_zone(side,home,mode)
if flank==nil then return nil end
if order==nil then
order={}
for _,entry in ipairs(modes.participants())do
if entry.np~=nil and OF.util.asks(OF.teams,"of")
and OF.teams.of(entry.localIndex)==side then
table.insert(order,entry.np.globalIndex)
end
end
table.sort(order)
end
local zones={home,flank}
local groups={{},{}}
local turn=modes.round_seed()%2
local np=gNetworkPlayers[0]
local mine=np~=nil and np.globalIndex or nil
local myZone=nil
for index,globalIndex in ipairs(order)do
local zone=((index-1+turn)%2)+1
table.insert(groups[zone],globalIndex)
if globalIndex==mine then myZone=zone end
end
if myZone==nil then return nil end
return zones[myZone],groups[myZone]
end
end

do

modes.SPAWN_SCORE={
base=1000,

enemy=1600,enemyRadius=3000,

sight=900,sightRange=6000,sightHeight=700,

ally=250,allyRadius=2000,allyCount=3,

death=600,deathRadius=1500,

objective=600,objectiveRange=8000,
}

local sp={W=modes.SPAWN_SCORE,respawn={hold=0,protect=0},
swings={},phase=0}

function sp.spot_ok(at)
return type(at)=="table"and type(at.x)=="number"
and type(at.y)=="number"and type(at.z)=="number"
end

function sp.gap_sq(a,b)
local dx,dy,dz=a.x-b.x,a.y-b.y,a.z-b.z
return dx*dx+dy*dy+dz*dz
end

function modes.spawn_seen(eye,spot)
local dx,dy,dz=spot.x-eye.x,spot.y-eye.y,spot.z-eye.z
if dx*dx+dy*dy+dz*dz>sp.W.sightRange*sp.W.sightRange then return false end
local hit=OF.util.optional("collision_find_surface_on_ray",nil,
eye.x,eye.y+120,eye.z,dx,dy-20,dz)
if hit==nil then return math.abs(dy)<=sp.W.sightHeight end

return hit.surface==nil
end

function modes.spawn_bodies(side,room)
local enemies,allies={},{}
local teamed=side~=nil and OF.util.asks(OF.teams,"of")
for _,entry in ipairs(modes.participants())do
local li=entry.localIndex
local m=gMarioStates[li]
local np=entry.np or gNetworkPlayers[li]
if li~=0 and m~=nil and m.pos~=nil and np~=nil
and(room==nil or room.level==nil or np.currLevelNum==room.level)
and(room==nil or room.area==nil or np.currAreaIndex==room.area)
and(type(m.health)~="number"or m.health>0xff)
and OF.util.optional("is_player_active",1,m)~=0 then
local at={x=m.pos.x,y=m.pos.y,z=m.pos.z}
if not teamed then
table.insert(enemies,at)
else
local theirs=OF.teams.of(li)
if theirs==side then
table.insert(allies,at)
elseif OF.teams.find(theirs)~=nil then
table.insert(enemies,at)
end
end
end
end
return enemies,allies
end

function modes.spawn_context(side,from,mode,room)
mode=mode or modes.current()
if room==nil and sp.spot_ok(from)then
room={level=from.level,area=from.area}
end
local enemies,allies=modes.spawn_bodies(side,room)
local focus=nil
if mode~=nil and type(mode.spawn_focus)=="function"then
local ok,at=pcall(mode.spawn_focus,side)
if ok and sp.spot_ok(at)then focus=at end
end
return{side=side,from=sp.spot_ok(from)and from or nil,
enemies=enemies,allies=allies,focus=focus}
end

function modes.spawn_score(spot,ctx)
if not sp.spot_ok(spot)then return-math.huge end
ctx=ctx or{}
local score=sp.W.base
for _,eye in ipairs(ctx.enemies or{})do
local d=math.sqrt(sp.gap_sq(eye,spot))
if d<sp.W.enemyRadius then
score=score-sp.W.enemy*(1-d/sp.W.enemyRadius)
end
if d<sp.W.sightRange and modes.spawn_seen(eye,spot)then
score=score-sp.W.sight*(1-d/sp.W.sightRange)
end
end
local near=0
for _,mate in ipairs(ctx.allies or{})do
local d=math.sqrt(sp.gap_sq(mate,spot))
if d<sp.W.allyRadius and near<sp.W.allyCount then
near=near+1
score=score+sp.W.ally*(1-d/sp.W.allyRadius)
end
end
if ctx.from~=nil and not ctx.noDeath then
local d=math.sqrt(sp.gap_sq(ctx.from,spot))
if d<sp.W.deathRadius then
score=score-sp.W.death*(1-d/sp.W.deathRadius)
end
end
if ctx.focus~=nil then
local d=math.sqrt(sp.gap_sq(ctx.focus,spot))
if d<sp.W.objectiveRange then
score=score+sp.W.objective*(1-d/sp.W.objectiveRange)
end
end
return score
end

modes.SPAWN_BUSY=220
modes.SPAWN_BUSY_UP=300
function modes.spawn_bodies_here()
local out={}
local me=gNetworkPlayers[0]
if me==nil then return out end
for i=1,MAX_PLAYERS-1 do
local np,m=gNetworkPlayers[i],gMarioStates[i]
if np~=nil and np.connected and m~=nil and m.pos~=nil
and np.currLevelNum==me.currLevelNum and np.currAreaIndex==me.currAreaIndex
and OF.util.optional("is_player_active",0,m)~=0 then
out[#out+1]={x=m.pos.x,y=m.pos.y,z=m.pos.z}
end
end
return out
end
function modes.spot_busy(spot,bodies)
if not sp.spot_ok(spot)then return false end
local r2=modes.SPAWN_BUSY*modes.SPAWN_BUSY
for _,b in ipairs(bodies or modes.spawn_bodies_here())do
local dx,dz=b.x-spot.x,b.z-spot.z
if dx*dx+dz*dz<r2 and math.abs(b.y-spot.y)<modes.SPAWN_BUSY_UP then
return true
end
end
return false
end

function modes.rank_spawns(list,ctx,tie)
local ranked={}
local bodies=(ctx or{}).bodies or modes.spawn_bodies_here()
for index,spot in ipairs(list or{})do
if sp.spot_ok(spot)then
local gap=math.huge
for _,eye in ipairs((ctx or{}).enemies or{})do
local g=sp.gap_sq(eye,spot)
if g<gap then gap=g end
end
local second=gap
if type(tie)=="function"then second=tie(spot)end
table.insert(ranked,{spot=spot,score=modes.spawn_score(spot,ctx),
second=second,at=index,
busy=modes.spot_busy(spot,bodies)})
end
end
table.sort(ranked,function(a,b)
if a.busy~=b.busy then return b.busy end
if a.score~=b.score then return a.score>b.score end
if a.second~=b.second then return a.second>b.second end
return a.at<b.at
end)
return ranked
end

function modes.pick_spawn(list,ctx,tie)
local ranked=modes.rank_spawns(list,ctx,tie)
return ranked[1]and ranked[1].spot or nil
end

modes.SPAWN_WAIT_PROTECT=90
modes.SPAWN_RULES={
snd={family="rounds",wait=0,protect=0,
why="Round-based tactical shooters: no respawn inside a round; "
.."everybody starts the next one at the side's spawn."},
beaconwar={family="flag",wait=5,protect=90,
why="Bed-and-base brawlers: a short wait at the base while the beacon stands "
.."(an attack must be able to land), a moment of protection on the plaza."},
ctf={family="flag",wait=3,protect=90,
why="Arena shooters: Capture the Flag respawns slower than Slayer so an "
.."attack can land; three seconds of protection at the base, so nobody is spawn-camped."},
oneflag={family="flag",wait=3,protect=90,
why="Capture the Flag's numbers: the defence gets the time to "
.."stop a run, and the base cannot be camped."},
railhaul={family="sides",wait=3,protect=90,
why="Hero shooters' escort rounds: a short wait - longer for the defence "
.."(`waitFor`, set by the round) - then the side's spawn room, which "
.."moves up with every checkpoint; three seconds of protection there."},
domination={family="zones",wait=0,protect=30,
why="Military shooters: quick respawn near a held flag; one second of "
.."protection because a held point can be under attack."},
shooter={family="slayer",wait=0,protect=0,own=true,
why="Slayer respawns at once (the arena shooters: 5 s with the death); the "
.."mode's own 2 s protection, broken by firing - the arena shooters' and Knock Out's."},
rocketarena={family="slayer",wait=0,protect=0,own=true,
why="Deathmatch's numbers: the mode's own 2 s protection."},
koth={family="zones",wait=0,protect=30,
why="The arena shooters' Team King respawns at once in the side's own part of "
.."the map (TM1 1028: sides' home zones); a second of protection, "
.."the kart racers', so a camped zone cannot farm the fresh spawn."},
bounty={family="slayer",wait=0,protect=0,own=true,
why="Kill Confirmed respawns at once; Deathmatch's "
.."kit gives the 2 s protection, broken by firing."},
oitc={family="slayer",wait=0,protect=0,own=true,
why="Deathmatch's numbers: the mode's own 2 s protection."},
infected={family="slayer",wait=0,protect=0,own=true,
why="Infected respawns at once (a survivor comes back a zombie); Deathmatch's kit "
.."gives the 2 s protection, broken by firing."},
gungame={family="slayer",wait=0,protect=0,own=true,
why="Gun Game respawns at once; Deathmatch's kit "
.."gives the 2 s protection, broken by firing."},
fuserush={family="slayer",wait=0,protect=0,own=true,
why="Fuse Rush respawns at once, on a free point or the side's; "
.."Deathmatch's kit gives the 2 s protection, broken by firing."},
knockout={family="stage",wait=0,protect=0,own=true,
why="Knock Out's revival: back on the stage at once, on the lane's own "
.."spawn row (an arena's origin), with the mode's own three "
.."seconds of respawn invincibility (RESPAWN_GRACE)."},

laststanding={family="sides",wait=0,protect=0,own=true,
why="A life lost in sides comes back in the side's own half, which "
.."swaps with the other when it is camped (the military shooters' flip); "
.."the mode's own respawn grace protects the fresh spawn."},
crown={family="sides",wait=0,protect=30,
why="A death in sides comes back in the side's half, swapped when "
.."camped; the kart racers' second of protection so nobody is punched "
.."on arrival."},
bank={family="sides",wait=0,protect=30,
why="The Crown's numbers: back in the side's half, a second of "
.."protection for whatever is still in the pocket."},
coinrush={family="sides",wait=0,protect=30,
why="The Crown's numbers, for the same reason."},
hideballoon={family="ffa",wait=0,protect=0,
why="Nobody fights for a spawn: the free-for-all points only keep "
.."a respawn away from the others."},
shellbattle={family="battle",wait=0,protect=0,own=true,
why="Kart battle: Lakitu's carry and the mode's own frames "
.."of protection after it."},
football={family="formation",wait=0,protect=0,
why="A kickoff formation; nobody is shot at."},
turbosoccer={family="formation",wait=0,protect=0,own=true,
why="A kickoff formation, and a wrecked car comes back on its own "
.."side's respawn spot after the mode's own three seconds."},

breakthrough={family="formation",wait=0,protect=0,own=true,
why="A kickoff formation, and a wrecked car comes back on its own "
.."side's respawn spot after the mode's own three seconds."},
rimrush={family="formation",wait=0,protect=0,own=true,
why="A kickoff formation, and a wrecked car comes back on its own "
.."side's respawn spot after the mode's own three seconds."},
shellpuck={family="formation",wait=0,protect=0,own=true,
why="A kickoff formation, and a wrecked car comes back on its own "
.."side's respawn spot after the mode's own three seconds."},
golf={family="formation",wait=0,protect=0,
why="Everybody on the tee, again at every hole; nobody is shot at "
.."and nobody respawns."},
tennis={family="formation",wait=0,protect=0,
why="Spots on the courts, again at every serve; nobody is shot at "
.."and nobody respawns."},
icehockey={family="formation",wait=0,protect=0,
why="Spots on the rink, again at every faceoff; nobody is shot at "
.."and nobody respawns."},
fastbreak={family="formation",wait=0,protect=0,
why="Spots on the court, again at every break; nobody is shot at "
.."and nobody respawns."},
dodgeball={family="formation",wait=0,protect=0,
why="Spots on the court, and nobody respawns: a player who is hit "
.."walks to the back zone and plays on from there."},
volleyball={family="formation",wait=0,protect=0,
why="Rows on the court; nobody is shot at."},
copsandrobbers={family="roles",wait=0,protect=0,
why="The sides are roles: a caught robber goes to the cell, not to "
.."a spawn, and the cops start at the cell they guard."},
frosttag={family="roles",wait=0,protect=0,
why="The sides are roles and nobody dies in the round: a frozen player "
.."stays where the touch found them, and a thawed one is safe for "
.."three seconds by the round's own rule."},
line={family="race",wait=0,protect=0,
why="Red Light comes back to its start line; nothing to protect."},
plunge={family="race",wait=0,protect=0,
why="A touch is back at the shaft's top at once, under half a second of fade."},
skyrally={family="race",wait=0,protect=0,
why="Nothing in the sky hurts; a death is somebody else's doing, back over the deck at once."},
skytumble={family="race",wait=0,protect=0,
why="Tilt-ball racers: a fall is back at the last gate at once, half a second held."},
downhill={family="race",wait=0,protect=0,
why="A bail gets back on the board where it fell; nothing to protect."},
flood={family="race",wait=0,protect=0,
why="A climb comes back to its start; nothing to protect."},
vaultline={family="race",wait=0,protect=0,
why="A run comes back on its last checkpoint; nothing to protect."},
shellrace={family="race",wait=0,protect=0,
why="A race comes back to its grid; nothing to protect."},

trapline={family="race",wait=0,protect=0,
why="Party platformers: a fall ends that run and stands you back on "
.."the start line at once; nothing to protect."},
}

function modes.spawn_rule(key)
return key~=nil and modes.SPAWN_RULES[key]or nil
end

for _,action in ipairs({ACT_PUNCHING,ACT_MOVE_PUNCHING,ACT_JUMP_KICK,
ACT_DIVE,ACT_SLIDE_KICK,ACT_SLIDE_KICK_SLIDE,ACT_GROUND_POUND})do
if action~=nil then sp.swings[action]=true end
end

function modes.note_respawn()
sp.respawn.hold,sp.respawn.protect=0,0
if not modes.is_running()or modes.state()~=modes.ACTIVE then return false end
if not OF.util.can_play(0)then return false end
local mode=modes.current()
local rule=mode~=nil and modes.spawn_rule(mode.key)or nil
if rule==nil or rule.own then return false end

local wait=rule.wait or 0
if type(rule.waitFor)=="function"then
local ok,w=pcall(rule.waitFor)
if ok and type(w)=="number"then wait=w end
end
sp.respawn.hold=math.max(0,math.floor(wait*30))
local protect=math.max(0,math.floor(rule.protect or 0))

if sp.respawn.hold>0 then protect=math.max(protect,modes.SPAWN_WAIT_PROTECT)end
sp.respawn.protect=protect
return sp.respawn.hold>0 or sp.respawn.protect>0
end

function modes.end_protection()
sp.respawn.protect=0
end

function modes.respawn_left()
return sp.respawn.hold,sp.respawn.protect
end

function modes.forget_respawn()
sp.respawn.hold,sp.respawn.protect=0,0
end

function modes.settle_respawn(m)
if m==nil then return false end
if sp.respawn.hold<=0 and sp.respawn.protect<=0 then return false end
if modes.state()~=modes.ACTIVE or not OF.util.can_play(0)or not modes.round_holds_me()then
modes.forget_respawn()
return false
end
if sp.respawn.hold>0 then
sp.respawn.hold=sp.respawn.hold-1
OF.input.hold(m)
if(m.invincTimer or 0)<2 then m.invincTimer=2 end
m.hurtCounter=0
return true
end
if sp.swings[m.action or 0]then
sp.respawn.protect=0
m.invincTimer=0
return false
end
sp.respawn.protect=sp.respawn.protect-1
if(m.invincTimer or 0)<2 then m.invincTimer=2 end
return true
end

function modes.render_respawn_wait()
if sp.respawn.hold<=0 then sp.digit=nil return false end
local seconds=math.ceil(sp.respawn.hold/30)
if seconds~=sp.digit then sp.digit,sp.phase=seconds,0
else sp.phase=sp.phase+1 end
return modes.draw_count_digit(seconds,sp.phase,nil)
end
end

local HELD_BY_SOMETHING_ELSE=ACT_FLAG_INTANGIBLE or 0x00001000

local IN_THE_AIR=ACT_FLAG_AIR or 0x00000800

local function could_be_left_here(m)
if m==nil or m.pos==nil then return false end
if OF.util.has_flag(m.action or 0,HELD_BY_SOMETHING_ELSE)then return false end
if OF.util.has_flag(m.action or 0,IN_THE_AIR)then return false end
if ACT_BUBBLED~=nil and m.action==ACT_BUBBLED then return false end

if m.floor==nil then return false end

if SURFACE_BURNING~=nil and m.floor.type==SURFACE_BURNING then return false end
return true
end

function modes.may_be_remembered(m)
return could_be_left_here(m)
end

local eject={}
do

local entering=nil

eject.PAINTING_LO=SURFACE_PAINTING_WARP_D3 or 0xD3
eject.PAINTING_HI=eject.PAINTING_LO+0x2C
eject.WARP_FLOOR=SURFACE_WARP or 0x32

eject.LOOK_UP_FLOOR=SURFACE_LOOK_UP_WARP or 0x2F

eject.DOOR_ACTIONS={}
eject.SWALLOWED={}
for _,row in ipairs({
{ACT_PULLING_DOOR,"door"},{ACT_PUSHING_DOOR,"door"},
{ACT_ENTERING_STAR_DOOR,"door"},{ACT_UNLOCKING_KEY_DOOR,"door"},
{ACT_UNLOCKING_STAR_DOOR,"door"},
{ACT_DISAPPEARED,"swallow"},{ACT_TELEPORT_FADE_OUT,"swallow"},
})do
if row[1]~=nil then
if row[2]=="door"then eject.DOOR_ACTIONS[row[1]]=true
else eject.SWALLOWED[row[1]]=true end
end
end

eject.DOOR_OUT=200
eject.PAINTING_OUT=300
eject.HOLE_RISE=300

eject.LAUNCH_UP=24
eject.LAUNCH_FORWARD=16

eject.WARP_GRACE=30

eject.OBJ_NEAR=800

eject.FULL_HEALTH=0x880

eject.LOOP_FRAMES=60
eject.landedAt=nil

function eject.has_bhv(o,id)
if o==nil or id==nil or type(obj_has_behavior_id)~="function"then return false end
return obj_has_behavior_id(o,id)~=0
end

function eject.door_near(m)
if m==nil or m.marioObj==nil or m.pos==nil then return nil end
for _,id in ipairs({id_bhvDoor,id_bhvDoorWarp,id_bhvStarDoor})do
if id~=nil then
local o=OF.util.optional("obj_get_nearest_object_with_behavior_id",nil,m.marioObj,id)
if o~=nil and type(o.oPosX)=="number"then
local dx,dz=m.pos.x-o.oPosX,m.pos.z-(o.oPosZ or 0)
if dx*dx+dz*dz<=400*400 then return o end
end
end
end
return nil
end

function eject.is_door(o)
return eject.has_bhv(o,id_bhvDoor)or eject.has_bhv(o,id_bhvDoorWarp)
or eject.has_bhv(o,id_bhvStarDoor)
end

eject.exiting=false
function eject.instead_of_saving(m,action)
if not eject.exiting or m==nil or m.playerIndex~=0 then return nil end
if action==ACT_EXIT_AIRBORNE then return nil end
eject.exiting=false
if action==ACT_EXIT_LAND_SAVE_DIALOG then return ACT_IDLE end
return nil
end

modes.FOREIGN_INSTEAD={
[ACT_GROUP_STATIONARY or 0x000]=ACT_IDLE,
[ACT_GROUP_MOVING or 0x040]=ACT_WALKING,
[ACT_GROUP_AIRBORNE or 0x080]=ACT_FREEFALL,
[ACT_GROUP_SUBMERGED or 0x0C0]=ACT_WATER_IDLE,
}
function modes.foreign_action(m,action)
if m==nil or m.playerIndex~=0 or type(action)~="number"then return nil end
local custom=ACT_FLAG_CUSTOM_ACTION or(1<<30)
if(action&custom)==0 or(OF.OWN_ACTIONS~=nil and OF.OWN_ACTIONS[action])then return nil end
if not(OF.groups~=nil and type(OF.groups.round_here)=="function"and OF.groups.round_here())then
return nil
end
return modes.FOREIGN_INSTEAD[action&(ACT_GROUP_MASK or 0x1C0)]
end

modes.SOLO_KEYS={
trapline=true,downhill=true,hexheat=true,lasttile=true,lavaleave=true,spots=true,
blizzard=true,bombsaway=true,booksquirm=true,fuserush=true,wallrush=true,
hotrope=true,drumroll=true,chompfever=true,coinrush=true,silverfive=true,
}
function modes.solo_adopt(mode)
if type(mode)~="table"or not modes.SOLO_KEYS[mode.key]then return false end
if(tonumber(mode.minPlayers)or 2)<=1 or mode.soloOk then return false end
mode.soloOk=true
local own=mode.alone_ok
mode.alone_ok=function()
if type(own)=="function"and own()==true then return true end
return true
end
if mode.resultsBy=="survival"then
local hu=mode.host_update
mode.host_update=function(...)
if modes.solo_tick(mode)then return end
if hu~=nil then return hu(...)end
end
end
return true
end

function modes.solo_one(mode)
mode=mode or modes.current()
if mode==nil or not mode.soloOk or not modes.is_running()then return nil end
local here=modes.still_here()
if#here~=1 then return nil end
return here[1]
end
function modes.solo_refuses(text)
local mode=modes.current()
if mode==nil or mode.resultsBy~="survival"or text~="@ won."then return false end
local one=modes.solo_one(mode)
return one~=nil and not modes.is_out(one.localIndex)
end
function modes.solo_tick(mode)
if modes.state()~=modes.ACTIVE then return false end
local one=modes.solo_one(mode)
if one==nil or not modes.is_out(one.localIndex)then return false end
local secs=math.max(0,math.floor(tonumber(modes.since_start())or 0))
local np=one.np or gNetworkPlayers[one.localIndex]
local name=np~=nil and np.name or"?"
local R=OF.records
if secs>0 and R~=nil and type(R.offer)=="function"then
pcall(R.offer,"m."..tostring(mode.key)..".solo","h",OF.lang.fill("@: alone, longest",OF.lang.t(mode.name or mode.key)),
secs,OF.util.player_id(one.localIndex),name,OF.util.asks(R,"char_of")and R.char_of(one.localIndex)or nil,
OF.util.asks(R,"today")and R.today()or nil,1)
if OF.util.asks(R,"flush")then pcall(R.flush)end
end
modes.soloLasted=secs
modes.finish("@ lasted @.",nil,name,string.format("%d:%02d",secs//60,secs%60))
return true
end

local function quick_here()
local G=OF.groups
return not(G~=nil and type(G.round_here)=="function")or G.round_here()==true
end
modes.QUICK_EXIT_SECONDS=15
modes.quickExit=nil
function modes.arm_quick_exit()
local mode=modes.current()
local np=gNetworkPlayers[0]
if mode==nil or mode.quickExit~=true or np==nil or not quick_here()then
modes.quickExit=nil
return false
end
modes.quickExit={level=np.currLevelNum,area=np.currAreaIndex,at=modes.now_s()}
return true
end
function modes.quick_exit_landing(m,action)
local q=modes.quickExit
if q==nil or m==nil or m.playerIndex~=0 then return nil end
if modes.now_s()-q.at>modes.QUICK_EXIT_SECONDS or not modes.is_running()or not quick_here()then
modes.quickExit=nil
return nil
end
local np=gNetworkPlayers[0]
if np==nil or(np.currLevelNum==q.level and np.currAreaIndex==q.area)then return nil end
if action==ACT_DEATH_EXIT_LAND or action==ACT_EXIT_LAND_SAVE_DIALOG then
modes.quickExit=nil
return ACT_IDLE
end
return nil
end
hook_event(HOOK_BEFORE_SET_MARIO_ACTION,function(m,action)
local instead=eject.instead_of_saving(m,action)
if instead~=nil then return instead end
instead=modes.quick_exit_landing(m,action)
if instead~=nil then return instead end
return modes.foreign_action(m,action)
end)

function eject.read(m,np)
if m==nil or m.pos==nil then return nil end
local level,area=np.currLevelNum,np.currAreaIndex or 1
local action=m.action or 0
local yaw=m.faceAngle~=nil and(m.faceAngle.y or 0)or 0

local floorType=m.floor~=nil and m.floor.type or nil
if type(floorType)=="number"then
if floorType>=eject.PAINTING_LO and floorType<=eject.PAINTING_HI then
return{kind="painting",level=level,area=area,
x=m.pos.x,y=m.pos.y,z=m.pos.z,yaw=yaw}
end
if floorType==eject.WARP_FLOOR or floorType==eject.LOOK_UP_FLOOR then
return{kind=floorType==eject.WARP_FLOOR and"hole"or"lookup",
level=level,area=area,
x=m.pos.x,y=m.pos.y,z=m.pos.z,yaw=yaw}
end
end

local o=m.usedObj
if o==nil or type(o.oPosX)~="number"then return nil end
if not(eject.DOOR_ACTIONS[action]or eject.SWALLOWED[action])then return nil end
local dx,dz=m.pos.x-o.oPosX,m.pos.z-(o.oPosZ or 0)
if dx*dx+dz*dz>eject.OBJ_NEAR*eject.OBJ_NEAR then return nil end
local kind
if eject.is_door(o)or eject.DOOR_ACTIONS[action]then
kind="door"
elseif eject.has_bhv(o,id_bhvWarpPipe)then
kind="pipe"
else
kind="warp"
end
return{kind=kind,level=level,area=area,
x=o.oPosX,y=o.oPosY or m.pos.y,z=o.oPosZ or m.pos.z,
objYaw=o.oFaceAngleYaw or o.oMoveAngleYaw or 0,
marioX=m.pos.x,marioZ=m.pos.z,yaw=yaw}
end

function eject.note(m,np)
local now=eject.read(m,np)
if now~=nil then

if entering~=nil and entering.kind=="painting"and now.kind~="painting"then
return
end

if entering~=nil and entering.kind==now.kind then
now.fromX,now.fromZ=entering.fromX,entering.fromZ
else
now.fromX,now.fromZ=now.marioX or now.x,now.marioZ or now.z
end
entering=now
return
end
if could_be_left_here(m)then entering=nil end
end

function eject.take()
local was=entering
entering=nil
return was
end

function eject.forget()entering=nil end

function eject.unit(x,z)
local len=math.sqrt(x*x+z*z)
if len<1 then return nil end
return x/len,z/len
end

function eject.at_edge(place,entrance,near)
place.x,place.y,place.z=near.x,near.y,near.z
local ax,az=eject.unit(near.x-entrance.x,near.z-entrance.z)
if ax~=nil then
place.yaw=atan2s(az,ax)%0x10000
else
place.yaw=((near.yaw or 0)+0x8000)%0x10000
end
place.how="stand"
return place
end

function eject.land(m,how)
if how=="launch"and ACT_EXIT_AIRBORNE~=nil and ACT_EXIT_LAND_SAVE_DIALOG~=nil then

m.faceAngle.y=((m.faceAngle.y or 0)+0x8000)%0x10000
if m.faceAngle.y>=0x8000 then m.faceAngle.y=m.faceAngle.y-0x10000 end
eject.exiting=true
set_mario_action(m,ACT_EXIT_AIRBORNE,0)
elseif how=="launch"then
set_mario_action(m,ACT_FREEFALL,0)
m.vel.y=eject.LAUNCH_UP
OF.util.optional("mario_set_forward_vel",nil,m,eject.LAUNCH_FORWARD)
elseif how=="pipe"and ACT_EMERGE_FROM_PIPE~=nil then
set_mario_action(m,ACT_EMERGE_FROM_PIPE,0)
elseif how=="door"and ACT_WARP_DOOR_SPAWN~=nil and eject.door_near(m)~=nil
and(not OF.util.asks(OF.warp,"door_draws_at")
or OF.warp.door_draws_at(eject.door_near(m),m.pos.x,m.pos.y,m.pos.z))then

m.usedObj=eject.door_near(m)
set_mario_action(m,ACT_WARP_DOOR_SPAWN,1)
else
set_mario_action(m,ACT_IDLE,0)
OF.util.optional("mario_set_forward_vel",nil,m,0)
end
m.skipWarpInteractionsTimer=eject.WARP_GRACE
m.health=eject.FULL_HEALTH
m.hurtCounter=0
m.healCounter=0
end
end

modes.CASTLE_WAYS_OUT={}
do
local function out(from,area,to,how,spot)
if type(from)~="number"or type(to)~="number"then return end
table.insert(modes.CASTLE_WAYS_OUT,
{from=from,area=area,to=to,how=how,spot=spot})
end
local C,G,Y=LEVEL_CASTLE,LEVEL_CASTLE_GROUNDS,LEVEL_CASTLE_COURTYARD

out(C,1,LEVEL_BOB,"painting")
out(C,1,LEVEL_CCM,"painting")
out(C,1,LEVEL_WF,"painting")
out(C,1,LEVEL_JRB,"painting")
out(C,1,LEVEL_PSS,"warp")
out(C,1,LEVEL_BITDW,"warp",{x=-4664,y=717,z=-3475,yaw=0x2000})
out(C,1,LEVEL_SA,"warp")
out(C,1,LEVEL_TOTWC,"lookup")

out(C,2,LEVEL_WDW,"painting")
out(C,2,LEVEL_THI,"painting")
out(C,2,LEVEL_TTM,"painting")
out(C,2,LEVEL_TTC,"painting")
out(C,2,LEVEL_SL,"painting")
out(C,2,LEVEL_RR,"hole")
out(C,2,LEVEL_WMOTR,"warp")
out(C,2,LEVEL_BITS,"warp")

out(C,3,LEVEL_LLL,"painting")
out(C,3,LEVEL_SSL,"painting")
out(C,3,LEVEL_HMC,"hole")
out(C,3,LEVEL_DDD,"painting")
out(C,3,LEVEL_BITFS,"warp")

out(G,1,LEVEL_VCUTM,"warp")

out(Y,1,LEVEL_BBH,"cage")
end

function modes.castle_way_out(from,area,to)
for _,row in ipairs(modes.CASTLE_WAYS_OUT)do
if row.from==from and row.area==area and row.to==to then return row end
end
return nil
end

function modes.eject_place(entrance,spot,to)
if type(entrance)~="table"or entrance.level==nil then return nil end
local near=nil
if spot~=nil and spot.level==entrance.level and spot.area==entrance.area then
near=spot
end
local place={level=entrance.level,area=entrance.area,landing=true}

local row=modes.castle_way_out(entrance.level,entrance.area,to)
if row~=nil and row.spot~=nil then
place.x,place.y,place.z=row.spot.x,row.spot.y,row.spot.z
place.yaw=row.spot.yaw%0x10000
place.how="stand"
return place
end

if entrance.kind=="painting"then

if near~=nil and math.abs((entrance.y or 0)-near.y)>eject.HOLE_RISE then
return eject.at_edge(place,entrance,near)
end

local nx,nz
if near~=nil then nx,nz=eject.unit(near.x-entrance.x,near.z-entrance.z)end
if nx==nil then nx,nz=-sins(entrance.yaw or 0),-coss(entrance.yaw or 0)end
place.x=entrance.x+nx*eject.PAINTING_OUT
place.z=entrance.z+nz*eject.PAINTING_OUT
place.y=entrance.y
place.yaw=atan2s(nz,nx)%0x10000
place.how="launch"
return place
end

if entrance.kind=="door"then

local yaw=entrance.objYaw or 0
local nx,nz=sins(yaw),coss(yaw)
local fx,fz=entrance.fromX,entrance.fromZ
if near~=nil then fx,fz=near.x,near.z end
local side=1
if fx~=nil and fz~=nil
and((fx-entrance.x)*nx+(fz-entrance.z)*nz)<0 then
side=-1
end
nx,nz=nx*side,nz*side
place.x=entrance.x+nx*eject.DOOR_OUT
place.z=entrance.z+nz*eject.DOOR_OUT
place.y=near~=nil and near.y or entrance.y
place.yaw=atan2s(nz,nx)%0x10000
place.how="door"
return place
end

if entrance.kind=="pipe"then

place.x,place.y,place.z=entrance.x,entrance.y,entrance.z
place.yaw=(entrance.yaw or 0)%0x10000
place.how="pipe"
return place
end

if near==nil then return nil end
return eject.at_edge(place,entrance,near)
end

modes.ARRIVE_JUMP,modes.ARRIVE_CLEAR,modes.ARRIVE_STEP,modes.ARRIVE_EYE=400,700,0x1555,120
modes.ARRIVE_WINDOW,modes.ARRIVE_CLEAR_BEHIND=60,260
modes.arriveAt=nil
function modes.open_heading(x,y,z,yaw,clear)
clear=clear or modes.ARRIVE_CLEAR
local R=OF.replay
local eyeY=y+modes.ARRIVE_EYE
local blockers=(R~=nil and type(R.sight_blockers)=="function")and R.sight_blockers(x,eyeY,z,clear,true)or nil
local best,bestFree=nil,-1
for n=0,12 do
local turn=(n==0)and 0 or(((n+1)//2)*modes.ARRIVE_STEP*((n%2==1)and 1 or-1))
local h=(yaw+turn)%0x10000
if h>=0x8000 then h=h-0x10000 end
local dx,dz=sins(h),coss(h)
local free
if R~=nil and type(R.sight_free)=="function"then
free=R.sight_free(x,eyeY,z,dx*clear,0,dz*clear,blockers)
else
free=clear
local hit=OF.util.optional("collision_find_surface_on_ray",nil,x,eyeY,z,
dx*clear,0,dz*clear)
if hit~=nil and hit.surface~=nil and hit.hitPos~=nil then
local hx,hz=hit.hitPos.x-x,hit.hitPos.z-z
free=math.sqrt(hx*hx+hz*hz)
end
end
if free>=clear-1 then return h,free end
if free>bestFree then best,bestFree=h,free end
end
return best,bestFree
end
function modes.face_open_on_arrival(m)
if m==nil or m.pos==nil or m.faceAngle==nil then return nil end
local was=modes.arriveAt
local here=modes.arriveAt or{}
modes.arriveAt=here
local jumped=was~=nil and was.x~=nil
and((m.pos.x-was.x)^2+(m.pos.y-was.y)^2+(m.pos.z-was.z)^2)>modes.ARRIVE_JUMP^2
here.x,here.y,here.z=m.pos.x,m.pos.y,m.pos.z
local fp=OF.util.optional("get_first_person_enabled",false)==true
local fpWas=here.fp
here.fp=fp
if jumped then
here.window=modes.ARRIVE_WINDOW
elseif(here.window or 0)>0 then
here.window=here.window-1

if not(fp and fpWas==false)then return nil end
here.window=0
else
return nil
end

local h=modes.open_heading(m.pos.x,m.pos.y,m.pos.z,m.faceAngle.y,
(not fp)and modes.ARRIVE_CLEAR_BEHIND or nil)
if h==nil or h==m.faceAngle.y then return nil end
m.faceAngle.y=h
if m.marioObj~=nil and m.marioObj.header~=nil and m.marioObj.header.gfx~=nil
and m.marioObj.header.gfx.angle~=nil then
m.marioObj.header.gfx.angle.y=h
end
if fp then

local cam=gFirstPersonCamera
if cam~=nil and cam.yaw~=nil then cam.yaw=(h+0x10000)%0x10000-0x8000 end
elseif OF.util.asks(OF.util,"camera_behind_soon")then

OF.util.camera_behind_soon()
end
return h
end

do

local stoodKept={}
function modes.remember_standing(m)
if modes.roundLevel==nil or not modes.round_holds_me()then
stoodAt=nil
settledFor=0
return false
end

local np=gNetworkPlayers[0]
if np==nil or not modes.holds_level(np.currLevelNum)then
settledFor=0
return false
end

if returnTo~=nil then
if m==nil or m.marioObj==nil then return false end

if returnTo.landing and not returnTo.landed then return false end
local want=returnTo
returnTo=nil
eject.forget()
if want.level~=nil and np.currLevelNum~=want.level then return true end
if want.landing and np.currAreaIndex==want.area
and OF.util.asks(OF.doorways,"put_at")then

local yaw=want.yaw or 0
if yaw>=0x8000 then yaw=yaw-0x10000 end
m.faceAngle.y=yaw
OF.doorways.put_at(m,want.x,want.y,want.z)
eject.land(m,want.how)
eject.landedAt=OF.util.optional("get_global_timer",0)or 0
if m.marioObj.header~=nil and m.marioObj.header.gfx~=nil
and m.marioObj.header.gfx.angle~=nil then
m.marioObj.header.gfx.angle.y=yaw
end
return true
end
if np.currAreaIndex==want.area
and OF.util.asks(OF.doorways,"put_at")then

OF.doorways.put_at(m,want.x,want.y,want.z)
if want.yaw~=nil and m.faceAngle~=nil then
local yaw=want.yaw
if yaw>=0x8000 then yaw=yaw-0x10000 end
m.faceAngle.y=yaw
if m.marioObj~=nil and m.marioObj.header~=nil
and m.marioObj.header.gfx~=nil and m.marioObj.header.gfx.angle~=nil then
m.marioObj.header.gfx.angle.y=yaw
end
end
end
return true
end

eject.note(m,np)
if not could_be_left_here(m)then return false end

if diedInside then modes.note_respawn()end
diedInside=false
diedAt=nil

local s=stoodKept
s.level,s.area=np.currLevelNum,np.currAreaIndex
s.x,s.y,s.z=m.pos.x,m.pos.y,m.pos.z
s.yaw=m.faceAngle~=nil and((m.faceAngle.y or 0)%0x10000)or nil
stoodAt=s

local heldNow=modes.roundLevel
local inRound=heldNow==nil or heldNow.level==nil or np.currLevelNum==heldNow.level
or(OF.util.asks(OF.groups,"vanilla_of")
and OF.groups.vanilla_of(np.currLevelNum)==OF.groups.vanilla_of(heldNow.level))
or(type(heldNow.also)=="table"and heldNow.also[np.currLevelNum]~=nil)
if modes.roundEntry==nil and modes.is_running()and modes.arrived()and inRound then
modes.roundEntry={level=stoodAt.level,area=stoodAt.area,
x=stoodAt.x,y=stoodAt.y,z=stoodAt.z,yaw=stoodAt.yaw}
end

settledFor=settledFor+1
if settledFor>=SETTLED then escapes=0 end
return true
end
end

function modes.return_spot(level)

if diedInside then return modes.death_spot(level)end
if stoodAt==nil then return nil end
if stoodAt.level~=level then return nil end
if escapes>ESCAPES_BEFORE_GIVING_UP then return nil end

local s=stoodAt
return{level=s.level,area=s.area,x=s.x,y=s.y,z=s.z,yaw=s.yaw}
end

function modes.hold_here(level,area,act,alsoLevels)
if level==nil then return false end

local widened=alsoLevels
if OF.util.asks(OF.modeworld,"castle_also")then
local playing=modes.current()
widened=OF.modeworld.castle_also(
playing~=nil and playing.key or nil,level,alsoLevels)
end

local also={}
for _,other in ipairs(widened or{})do also[other]=true end

local was=modes.roundLevel
if was==nil or was.level~=level then insideBefore=false end
modes.roundLevel={
level=level,area=area or 1,act=act or 1,also=also,
}
return true
end

function modes.restate_hold(level,area,act,alsoLevels)
if modes.roundLevel==nil then return false end
if OF.groups~=nil and type(OF.groups.round_here)=="function"and not OF.groups.round_here(true)then
return false
end
return modes.hold_here(level,area,act,alsoLevels)
end

function modes.rejoin_hold()
if not modes.is_open()then return false end
return modes.adopt_place()
end

function modes.settle_place()
if modes.roundLevel~=nil then return modes.roundLevel end
if modes.state()~=modes.COUNTDOWN then return nil end
if modes.waitPlace~=nil then return modes.waitPlace end
if OF.util.asks(OF.groups,"mate_place")then return OF.groups.mate_place()end
return nil
end

function modes.holds_level(level)
local held=modes.roundLevel
if held==nil then return true end
if level==nil or level==held.level then return true end

if OF.util.asks(OF.groups,"vanilla_of")then
local v=OF.groups.vanilla_of(level)
if v==OF.groups.vanilla_of(held.level)then return true end
if held.also[v]==true then return true end
end
return held.also[level]==true
end

modes.INTERIORS={}
do
local function interior(level,area,how)
if type(level)~="number"then return end
modes.INTERIORS[level]=modes.INTERIORS[level]or{}
modes.INTERIORS[level][area]=how or true
end
interior(LEVEL_JRB,2)
interior(LEVEL_SSL,2)
interior(LEVEL_SL,2)
interior(LEVEL_THI,3,"door")
interior(LEVEL_LLL,2)
end

function modes.interior_by_door(level,area)
local rooms=modes.INTERIORS[level or-1]
return rooms~=nil and rooms[area or 1]=="door"
end

function modes.leaves_interior(level,area)
local held=modes.roundLevel
if held==nil or level~=held.level then return false end
local rooms=modes.INTERIORS[held.level]
if rooms==nil or rooms[held.area or 1]==nil then return false end
if modes.one_space(held.level)then return false end
return area~=nil and area~=(held.area or 1)
end

function modes.one_space(level)
if level==nil then return false end

if OF.util.asks(OF.romhack,"vanilla")and not OF.romhack.vanilla(level)then return false end
local now=modes.current()
return now~=nil and type(now.oneSpace)=="table"
and now.oneSpace[level]==true
end

function modes.owe_passage(area,spot)
if modes.roundLevel==nil or area==nil then return false end
throwBack=area
throwBackLevel=nil
returnTo=spot~=nil and{
area=area,x=spot.x,y=spot.y,z=spot.z,
}or nil
return true
end

function modes.forget_hold()
modes.roundLevel=nil
modes.roundEntry=nil
modes.forget_fake_death()

stoodAt=nil
returnTo=nil
escapes=0
settledFor=0

diedInside=false
diedAt=nil

heldOutFor=0
rejoinTries=0

insideBefore=false
modes.strandedFrom=false

throwBack=nil
throwBackLevel=nil
eject.forget()
eject.landedAt=nil
end

function modes.holding()
return modes.roundLevel
end

modes.RESPAWN_OPEN=4
function modes.quick_respawn_open()
if not diedInside or not modes.is_running()then return false end
local mode=modes.current()
local rule=mode~=nil and modes.spawn_rule(mode.key)or nil
if rule==nil or rule.family~="slayer"or(rule.wait or 0)>0 then return false end
OF.util.optional("play_transition",nil,WARP_TRANSITION_FADE_FROM_COLOR or 0,
modes.RESPAWN_OPEN,0,0,0)
return true
end

hook_event(HOOK_ON_WARP,function(warpType,levelNum,areaIdx,nodeId,warpArg)
modes.quick_respawn_open()
local held=modes.roundLevel
if held==nil then return end

if returnTo~=nil and returnTo.warped and modes.holds_level(levelNum)then
returnTo.landed=true
end
if modes.may_leave_level()then return end

if modes.leaves_interior(levelNum,areaIdx)then
OF.notify.show("You are in a round - back you go.","warn",4)
if not diedInside then escapes=escapes+1 end
settledFor=0
local spot=modes.return_spot(held.level)
returnTo=(spot~=nil and spot.area==held.area)and{
area=spot.area,x=spot.x,y=spot.y,z=spot.z,
}or nil

if modes.interior_by_door(held.level,held.area)then returnTo=nil end
throwBack=held.area
throwBackLevel=nil
return
end
if modes.holds_level(levelNum)then return end

OF.notify.show("You are in a round - back you go.","warn",4)

local entrance=eject.take()
if entrance~=nil and eject.landedAt~=nil
and(OF.util.optional("get_global_timer",0)or 0)-eject.landedAt>eject.LOOP_FRAMES then
escapes=0
end
if not diedInside then escapes=escapes+1 end
settledFor=0

if not diedInside and entrance~=nil and escapes<=ESCAPES_BEFORE_GIVING_UP then
local place=modes.eject_place(entrance,stoodAt,levelNum)
if place~=nil and modes.holds_level(place.level)then
returnTo=place
throwBack=place.area
throwBackLevel=place.level
return
end
end

local spot=modes.return_spot(held.level)

if spot==nil and not diedInside and stoodAt~=nil
and stoodAt.level~=held.level and modes.holds_level(stoodAt.level)
and escapes<=ESCAPES_BEFORE_GIVING_UP then
returnTo={
level=stoodAt.level,area=stoodAt.area,landing=true,how="stand",
x=stoodAt.x,y=stoodAt.y,z=stoodAt.z,
yaw=((stoodAt.yaw or 0)+0x8000)%0x10000,
}
throwBack=stoodAt.area
throwBackLevel=stoodAt.level
return
end
returnTo=spot and{
area=spot.area,x=spot.x,y=spot.y,z=spot.z,
yaw=spot.yaw~=nil and((spot.yaw+0x8000)%0x10000)or nil,
}or nil

throwBack=spot and spot.area or held.area
end)

hook_event(HOOK_ON_PAUSE_EXIT,function(usedExitToCastle)
if modes.may_leave_level()then

if modes.whole_exit_lock()==nil then

if modes.is_running()and OF.util.can_play(0)then modes.arm_quick_exit()end
return
end

local mode=modes.current()
local said=mode~=nil and type(mode.exitBanner)=="function"and mode.exitBanner()==true
if not said then
OF.notify.show("You cannot leave the course right now.","bad",5)
end
return false
end

OF.notify.show("You are in a round - leaving would put you out of reach.",
"bad",6)
OF.notify.show("Type /sitout to sit rounds out, then leave.",
"info",7)
return false
end)

hook_event(HOOK_BEFORE_MARIO_UPDATE,on_before_mario_update,OF.LOCAL_MARIO)

hook_event(HOOK_ON_HUD_RENDER,render,{group="VOTE"})

local function short_reason(why)

local text=OF.lang.t("not here")
if why~=nil then text=OF.lang.t(tostring(why))end
return text:match("^[^.]+")or text
end

function modes.can_start_here(mode,count)
if mode==nil then return false,"No such game mode."end

local foreign=OF.util.asks(OF.romhack,"rounds_refused")and OF.romhack.rounds_refused()or nil
if foreign~=nil then return false,foreign end

local pinnedWhy=OF.util.asks(OF.romhack,"pinned_refusal")and OF.romhack.pinned_refusal(mode)or nil
if pinnedWhy~=nil then return false,pinnedWhy end

local locked=OF.perms.lock_says("m."..tostring(mode.key))
if locked~=nil then return false,locked end

if modes.pack_maps_missing(mode.key)then
local nowhere=modes.nowhere_to_play(mode.key)
if nowhere~=nil then return false,nowhere end
end

local need=modes.asks_mode(mode,"alone_ok")and 1 or(mode.minPlayers or 2)
if(count or#modes.participants())<need then
return false,OF.lang.fill("needs @ players",need)
end

if mode.playable_here~=nil then
local able,why=mode.playable_here()
if not able then return false,why or OF.lang.t("not here")end
end
local nowhere=modes.nowhere_to_play(mode.key)
if nowhere~=nil then return false,nowhere end
return true
end

function modes.can_open_here(mode)
if mode==nil then return false,"No such game mode."end

local busy=modes.start_busy(0)
if busy~=nil then return false,busy end
if#modes.participants()<1 then
return false,OF.lang.fill("needs @ players",mode.minPlayers or 2)
end
if mode.playable_here~=nil then
local able,why=mode.playable_here()
if not able then return false,why or OF.lang.t("not here")end
end
local nowhere=modes.nowhere_to_play(mode.key)
if nowhere~=nil then return false,nowhere end
return true
end

function modes.build_mode_page(panel)
local key=panel.modeKey
local mode=key~=nil and modes.BY_KEY[key]or nil
if mode==nil then
return{panel.label_row(OF.lang.t("No such game mode.")),
panel.back_row("gamemodes")}
end

local rows={panel.with_help(panel.header_row(OF.lang.t(mode.name)),
"what this round is, and the press that starts it")}

local sides=OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()
local blurb=(sides and mode.blurbTeams)or mode.blurb
if blurb~=nil and blurb~=""then
table.insert(rows,panel.label_row(OF.lang.t(blurb)))
end

local startAt=#rows+1

table.insert(rows,panel.with_help(
panel.header_row(OF.lang.t("Maps")),
"the arena or the level this one runs in"))

if modes.owns_its_place(mode)and modes.place_option(mode)~=nil then
local choice=modes.option_choice(key,mode.placeOption)

local placeHelp=modes.place_option(mode).help
if type(placeHelp)~="string"or placeHelp==""then placeHelp="where this one is played"end
table.insert(rows,panel.with_key(panel.with_help(panel.with_right(
modes.setup_row("mappick",OF.lang.t("Pick where..."),
255,255,255,function()
modes.placeDoor="gamemode"
panel.go("playin")
end),
OF.lang.t(choice~=nil and choice.name or"")),
placeHelp),"gamemode:where"))
elseif modes.owns_its_place(mode)then
table.insert(rows,panel.label_row(
OF.lang.t("This one brings its own levels")))
else

table.insert(rows,panel.with_key(panel.with_help(panel.with_right(
modes.setup_row("mappick",OF.lang.t("Pick where..."),
255,255,255,function()
modes.placeDoor="gamemode"
panel.go("playin")
end),

modes.place_option(mode)~=nil
and OF.lang.t((modes.option_choice(key,mode.placeOption)or{}).name or"")
or modes.place_label(key)),
modes.place_option(mode)~=nil and(modes.place_option(mode).help or"where this one is played")
or modes.takes_any_level(key)
and"the fight rooms, or any level in the game"
or(modes.takes_main_courses(key)and#(select(2,modes.maps_of(mode))or{})==0)
and"one of the game's courses"
or"where this one is played - a fight room or where the lobby is now"),
"gamemode:where"))
end

if not modes.owns_its_place(mode)or type(mode.votePlaces)=="function"then

table.insert(rows,panel.with_key(panel.with_help(
modes.setup_row("mappick",
panel.tick(OF.util.asks(OF.mapvote,"wanted")
and OF.mapvote.wanted(key)or false,
OF.lang.t("Vote for the map")),
255,220,120,function()
if not OF.util.asks(OF.mapvote,"set_wanted")then return end

local ok,why,feature=OF.mapvote.set_wanted(key,
not OF.mapvote.wanted(key))
if ok then
modes.tell_cohosts(modes.MAPVOTE_ACTION,
key.."="..(OF.mapvote.wanted(key)and"on"or"off"))
end
OF.util.report(ok,why,feature)
end,modes.ask_setup(modes.MAPVOTE_ACTION,key,
(OF.util.asks(OF.mapvote,"wanted")and OF.mapvote.wanted(key))and"off"or"on")),
"the lobby jumps into one of three paintings to choose"),
"gamemode:mapvote"))
end

if type(panel.pop_gather)=="function"then
local whereRight,voting=nil,false
for _,r in ipairs(rows)do
if r.key=="gamemode:where"then whereRight=r.right end
if r.key=="gamemode:mapvote"then
voting=OF.util.asks(OF.mapvote,"wanted")and OF.mapvote.wanted(key)or false
end
end
local before=#rows
rows=panel.pop_gather(rows,{
function(r)return r.key=="gamemode:where"end,
function(r)return r.key=="gamemode:mapvote"end,
},OF.lang.t("Map..."),OF.lang.t("where this one is played, or the lobby votes on it"))
if#rows<before then
for _,r in ipairs(rows)do
if type(r.pop)=="table"and OF.util.plain(tostring(r.text))==OF.lang.t("Map...")then
r.right=voting and OF.lang.t("the lobby votes")or whereRight
r.key="gamemode:map"
end
end
end
end

local settings={}

local sidesFact=nil
if mode.teams then
local minRoom=OF.util.asks(OF.teams,"min_room")
and OF.teams.min_room(mode)or 4
if#modes.participants()<minRoom then
sidesFact=OF.lang.fill(
"Sides need @ players - this one plays as a free-for-all",
tostring(minRoom))
elseif OF.util.asks(OF.teams,"by_nature")
and OF.teams.by_nature(mode)then

sidesFact=OF.lang.t("Always two sides - it is a team game")
else

table.insert(settings,panel.with_key(panel.with_help(
modes.setup_row("speedrun",
panel.tick(modes.wantSides,OF.lang.t("Teams")),
255,220,120,function()

local ok,why,feature=modes.set_sides(not modes.wantSides)
if ok then
modes.tell_cohosts(modes.SIDES_ACTION,modes.wantSides and"on"or"off")
end
OF.util.report(ok,why,feature)
end,modes.ask_setup(modes.SIDES_ACTION,modes.wantSides and"off"or"on")),

OF.lang.fill("with sides: @",modes.sides_effect(mode))),
"gamemode:sides"))
end
else

if mode.catchers~=nil or modes.SIDES_BY_ROLE[mode.key]then
sidesFact=OF.lang.t("Sides by role - the round deals them")
else
sidesFact=OF.lang.t("No sides - everybody for themselves")
end
end

if#modes.presets_shown(mode)>0 then
local now=modes.preset_now(key)
local items={}
for _,preset in ipairs(modes.presets_shown(mode))do
local presetKey=preset.key
items[#items+1]=panel.with_key(panel.with_help(
modes.setup_row("speedrun",OF.lang.t(preset.name),255,220,120,function()
local ok,why,feature=modes.apply_preset(key,presetKey)
OF.util.report(ok,why,feature)
end),OF.lang.t(preset.help or"")),"gamemode:preset:"..presetKey)
end
local built=panel.pop_row(OF.lang.t("Play it as..."),items,255,220,120)
table.insert(settings,panel.with_key(panel.with_help(panel.with_right(built,
now~=nil and OF.lang.t(now.name)or OF.lang.t("custom")),
OF.lang.t("a named way to play it - it sets this mode's own rows, the rest stay")),
"gamemode:preset"))
end

if mode.target~=nil and modes.target_shown(mode)then

local built=panel.with_right(
modes.setup_row("speedrun",modes.target_asks(mode),
255,220,120,function()
modes.step_target(key)
end),
modes.target_text(mode))
local at,steps=modes.target_slider(mode)
if steps~=nil and steps>=2 then
built=panel.with_slider(built,at,steps,function(wanted)
OF.util.report(modes.set_target_stop(key,wanted))
end)
end
table.insert(settings,panel.with_key(panel.with_help(built,
modes.target_help(mode)),
"gamemode:target"))
end

if modes.tie_row_shown(mode)then
table.insert(settings,panel.with_key(panel.with_help(panel.with_right(
modes.setup_row("speedrun",OF.lang.t("A tied round"),
255,220,120,function()
local ok,why,feature=modes.set_tiebreak(not modes.tiebreak_on(key),key)
if ok then
modes.tell_cohosts(modes.TIEBREAK_ACTION,
key.."="..(modes.tiebreak_on(key)and"on"or"off"))
end
OF.util.report(ok,why,feature)
end,modes.ask_setup(modes.TIEBREAK_ACTION,key,
modes.tiebreak_on(key)and"off"or"on")),
modes.tiebreak_on(key)and OF.lang.t("settled")
or OF.lang.t("left as a draw")),
"time in front, then who got in front first - a draw when "
.."both are level"),
"gamemode:tiebreak"))
end

local options=modes.options_of(mode)

local mine=type(mode.build_rows)=="function"and mode.build_rows(panel)or{}
local fpsRow=nil
for _,option in ipairs(options)do
local optKey=option.key
local choice=modes.option_choice(key,optKey)

if optKey~=mode.placeOption and modes.option_shown(mode,option)then
local optRow=panel.with_right(
modes.setup_row("speedrun",OF.lang.t(option.name),
255,220,120,function()

local ok,why,feature=modes.step_option(key,optKey)
OF.util.report(ok,why,feature)
end),
OF.lang.t(choice~=nil and choice.name or""))

local optAt,optStops=modes.option_slider(mode,option)
if optStops~=nil then
optRow=panel.with_slider(optRow,optAt,#optStops-1,function(wanted)
local pick=optStops[wanted+1]
if pick==nil then return end
OF.util.report(modes.set_option(key,optKey,pick.key))
end)
end
table.insert(settings,panel.with_key(panel.with_help(optRow,

OF.lang.t((choice~=nil and choice.help)or option.help or"")),
"gamemode:"..optKey))

if option==modes.FIRSTPERSON_ROW then fpsRow=table.remove(settings)end
end
end
for _,built in ipairs(mine)do
table.insert(settings,built)
end
if fpsRow~=nil then table.insert(settings,1,fpsRow)end
settings=modes.gather_setting_pops(mode,settings)

if#settings>0 then
table.insert(settings,panel.with_help(modes.setup_row("speedrun",
OF.lang.t("Reset this mode's settings"),255,140,90,function()
OF.util.report(modes.reset_mode_settings(key))
end),"every setting on this page back to how the mode ships"))
end
if#settings>0 then
table.insert(rows,panel.with_help(
panel.header_row(OF.lang.t("Settings")),
"what a host can change about this one before it starts"))
for _,built in ipairs(settings)do
table.insert(rows,built)
end
end

table.insert(rows,panel.with_help(
panel.header_row(OF.lang.t("The session's board")),
"who is winning this one so far, and how much of it the lobby has played"))

local board=OF.util.asks(OF.stats,"mode_board")
and OF.stats.mode_board(key)or nil

if board==nil then

table.insert(rows,panel.label_row(
OF.lang.t("The host keeps this board - ask them.")))
elseif#board==0 then

table.insert(rows,panel.label_row(
OF.lang.fill("No rounds of @ have been played this session.",
OF.lang.t(mode.name))))
table.insert(rows,panel.label_row(
OF.lang.t("The board fills as the lobby plays it.")))
else
local shown=0
for place,entry in ipairs(board)do
if place>OF.stats.MODE_BOARD_ROWS then break end
shown=place

table.insert(rows,panel.with_right(
panel.label_row(tostring(place)..". "
..tostring(entry.name or"")),
OF.lang.fill("@ win(s) in @ round(s)",
entry.wins,entry.rounds)))
end

if#board>shown then
table.insert(rows,panel.label_row(OF.lang.fill(
"And @ more have played it this session.",
tostring(#board-shown))))
end
end

if OF.util.asks(OF.records,"mode_rows")then OF.records.mode_rows(panel,rows,key)end

local plays={}
if mode.how~=nil and mode.how~=""then
for line in string.gmatch(mode.how,"[^\n]+")do
table.insert(plays,panel.label_row(OF.input.button_text(OF.lang.t(line))))
end
end

if mode.terms~=nil then
local ok,said=pcall(mode.terms)
if ok and said~=nil and said~=""then
table.insert(plays,panel.label_row(
OF.lang.fill("Ends on: @",said)))
end
end

local least=mode.soloOk and 1 or mode.minPlayers or 2
table.insert(plays,panel.label_row(least<=1 and OF.lang.t("Playable alone")
or OF.lang.fill("Needs @ player(s)",tostring(least))))
if sidesFact~=nil then
table.insert(plays,panel.label_row(sidesFact))
end

table.insert(plays,panel.label_row(modes.opening_line(key)))

table.insert(plays,panel.label_row(modes.kept_rules_line(key)))

local caps=modes.caps(mode)
if caps.overtime then
table.insert(plays,panel.label_row(
OF.lang.t("Runs overtime while the side behind can still score")))
end

if not caps.tiebreak and mode.resultsBy=="splits"then
table.insert(plays,panel.label_row(
OF.lang.t("A race - the clock decides it, never a draw")))
end

table.insert(rows,panel.with_help(
panel.header_row(OF.lang.t("How it plays")),
"what this mode does, in the words its own author wrote"))
for _,built in ipairs(plays)do
table.insert(rows,built)
end

local able,why=modes.can_open_here(mode)
if not able then

local cannot=panel.label_row(short_reason(why))
cannot.walk=true
table.insert(rows,panel.rest_row(panel.with_help(cannot,
"cannot start as the lobby stands - the reason is on the row")))
else

table.insert(rows,panel.rest_row(panel.with_help(panel.with_tone(panel.gated_row("mode_start",
OF.lang.fill("Start @",OF.lang.t(mode.name)),
140,255,160,function()

local seedBefore=gGlobalSyncTable.ofGmSeed
if OF.util.report(modes.start(key,nil,0))then
if OF.util.asks(panel,"started_mode")then panel.started_mode(key,seedBefore)end
panel.close()
end
end),"go"),
"warps everybody in, deals the roles and runs the countdown")))
end

if#rows>startAt then
local last=table.remove(rows)
table.insert(rows,startAt,last)
end

table.insert(rows,panel.back_row("gamemodes"))
return rows
end

function modes.build_where_page(panel)
local key=panel.modeKey
local mode=key~=nil and modes.BY_KEY[key]or nil
local rows={}

local placeOption=mode~=nil and modes.place_option(mode)or nil
if placeOption~=nil then
table.insert(rows,panel.header_row(OF.lang.fill("@ is played in",
OF.lang.t(mode.name))))
local picked=modes.option_pick(key,placeOption.key)
for _,choice in ipairs(placeOption.choices)do
local on=choice.key==picked
local built=panel.with_key(panel.with_help(
modes.setup_row("mappick",panel.tick(on,OF.lang.t(choice.name)),
255,255,255,function()
local ok,why,feature=modes.set_option(key,
placeOption.key,choice.key)
OF.util.report(ok,why,feature)
panel.go(modes.placeDoor)
end),OF.lang.t(choice.help or"")),
"placeopt:"..placeOption.key..":"..choice.key)

local own=type(choice.card)=="table"and choice.card or nil
if choice.level~=nil or own~=nil then
built.mapCard={name=OF.lang.t(choice.name),level=choice.level,area=choice.area,on=on,
art=own and own.art,tone=own and own.tone,tags=own and own.tags and OF.lang.t(own.tags)}
end
table.insert(rows,built)
end
table.insert(rows,panel.back_row())
return rows
end
if mode~=nil and modes.owns_its_place(mode)then
table.insert(rows,panel.label_row(
OF.lang.fill("@ brings its own levels.",OF.lang.t(mode.name))))
table.insert(rows,panel.back_row())
return rows
end

table.insert(rows,panel.with_right(panel.label_row(
mode~=nil
and OF.lang.fill("@ is played in",OF.lang.t(mode.name))
or OF.lang.t("The next round is played in")),
modes.place_label(key)))

local adrift=modes.place_adrift(key)
if adrift~=nil then
table.insert(rows,panel.label_row(OF.lang.fill(
"@ was picked for another mode and this one does not go there.",
OF.lang.t(adrift))))
end

local kind=modes.maps_of(mode)

local tickWhat,tickValue=modes.place_for(key)
if tickWhat==nil then tickWhat,tickValue=modes.default_place(key)end
local function level_row(entry,why)
local on=tickWhat=="level"and type(tickValue)=="table"
and tickValue.level==entry.level
and(tickValue.area or 1)==(entry.area or 1)
local built=panel.with_key(panel.with_help(
modes.setup_row("mappick",
panel.tick(on,entry.name),255,255,255,function()

if not on then modes.set_level(entry)end
panel.go(modes.placeDoor)
end),why),"playin:lv"..tostring(entry.level)
.."a"..tostring(entry.area or 1))

built.mapCard={name=entry.name,level=entry.level,area=entry.area,on=on}
return built
end

local hackWhy=OF.lang.t("a course of this romhack - places come from the level and the players")
local function wide_rows()
local players=modes.open_players()
table.insert(rows,panel.header_row(OF.lang.t(
"Courses big enough for everybody here")))
local why=OF.lang.t(
"a course whose own ground holds everybody here, a place each")
for _,entry in ipairs(modes.open_levels(players,key))do
table.insert(rows,level_row(entry,entry.hack and hackWhy or why))
end

local held=modes.levelChoice
if held~=nil and modes.open_pick_outgrown(key,held)then
table.insert(rows,level_row(held,OF.lang.t(
"picked before more joined - small for everybody, still a place each")))
end
end
local wideUnderDoor=modes.plays_open(key)and modes.takes_any_level(key)
if modes.plays_open(key)and not wideUnderDoor then
wide_rows()
elseif kind=="surveyed"then
local walked=modes.surveyed_levels(key)
if#walked==0 then
table.insert(rows,panel.label_row(
OF.lang.t("Nowhere has been surveyed for this yet.")))
else
table.insert(rows,panel.header_row(
OF.lang.t("The levels it has places in")))
end

local why=OF.lang.t(
"a level he walked, with this mode's places written down in it")
for _,entry in ipairs(walked)do
table.insert(rows,level_row(entry,entry.hack and hackWhy or why))
end
end

if modes.takes_any_level(key)then
table.insert(rows,panel.header_row(OF.lang.t("Anywhere in the game")))

local held=modes.levelChoice
if held~=nil and modes.accepts_level(key,held)then
local drawn=false
if modes.takes_main_courses(key)then
for _,entry in ipairs(modes.course_levels(key))do
if entry.level==held.level
and(entry.area or 1)==(held.area or 1)then
drawn=true
end
end
end
for _,entry in ipairs(modes.our_map_levels(key))do
if entry.level==held.level
and(entry.area or 1)==(held.area or 1)then
drawn=true
end
end
if wideUnderDoor then
for _,entry in ipairs(modes.open_levels(nil,key))do
if entry.level==held.level
and(entry.area or 1)==(held.area or 1)then
drawn=true
end
end
end
if not drawn then
table.insert(rows,panel.with_key(panel.with_help(
modes.setup_row("mappick",
panel.tick(true,modes.level_label()),
255,255,255,function()

panel.go(modes.placeDoor)
end),
"picked through the door below - another map moves the tick"),
"playin:picked"))
end
end

table.insert(rows,panel.with_key(panel.with_help(panel.with_right(
modes.setup_row("mappick",OF.lang.t("Pick a level..."),
255,255,255,function()
panel.levelMode="round"
panel.go("groups")
end),
modes.levelChoice~=nil and modes.level_label()or""),
"every course, every secret and every place the lobby has marked"),
"playin:level"))
end

if wideUnderDoor then wide_rows()end
if modes.takes_main_courses(key)then
local courses=modes.main_courses_listed(key)
if#courses>0 then
table.insert(rows,panel.header_row(
OF.lang.t("The main courses")))
end

local why=OF.lang.t("one of the fifteen courses, and this mode is at home in any of them")
for _,entry in ipairs(courses)do
table.insert(rows,level_row(entry,why))
end
end

local ours=modes.our_map_levels(key)
if#ours>0 then
table.insert(rows,panel.header_row(OF.lang.t("Our maps")))
local why=OF.lang.t("a map built for the game modes, played from its own spawns")
for _,entry in ipairs(ours)do
table.insert(rows,level_row(entry,why))
end
end

if kind=="none"then
table.insert(rows,panel.label_row(
OF.lang.t("Its own list of levels is still being built.")))
end

local rooms=modes.rooms_for(key)
if#rooms>0 then
table.insert(rows,panel.header_row(OF.lang.t("The fight rooms")))
end

if mode~=nil and type(mode.roomsNote)=="string"
and mode.roomsNote~=""then
table.insert(rows,panel.label_row(OF.lang.t(mode.roomsNote)))
end

local suits={}
if OF.util.asks(OF.arena,"for_mode")and key~=nil then
for _,placeKey in ipairs(OF.arena.for_mode(key))do suits[placeKey]=true end
end

for _,place in ipairs(rooms)do
local placeKey=place.key

local tried=OF.util.asks(OF.arena,"custom_missing")
and OF.arena.custom_missing(place)or nil
if tried~=nil then

local named=panel.label_row(place.name)
named.walk=true
table.insert(rows,panel.with_help(named,
"a level you exported yourself, and this machine has not got it"))
else
local on=tickWhat=="arena"and tickValue==placeKey

local why=place.blurb
if suits[placeKey]and why~=nil and why~=""then
why=OF.lang.fill("@ - and it is one this mode suits",why)
end
local built=panel.with_key(panel.with_help(
modes.setup_row("mappick",panel.tick(on,place.name),
255,255,255,function()

if modes.arenaChoice~=placeKey then
modes.arenaChoice=placeKey
modes.levelChoice=nil
end
panel.go(modes.placeDoor)
end),
why),"playin:"..placeKey)

built.mapCard={name=place.name,level=place.level,area=place.area,on=on,art=place.art}
table.insert(rows,built)
end
end

local picked=modes.place_for(key)~=nil
local hasDefault=modes.default_place(key)~=nil
if not hasDefault then
table.insert(rows,panel.header_row(OF.lang.t("Or nowhere in particular")))
table.insert(rows,panel.with_key(panel.with_help(
modes.setup_row("mappick",
panel.tick(not picked,OF.lang.t("Wherever the lobby is standing")),
255,255,255,function()
modes.arenaChoice=nil
modes.levelChoice=nil
panel.go(modes.placeDoor)
end),
"no warp at all - the round starts in whatever level the lobby is in"),
"playin:here"))
end

table.insert(rows,panel.back_row())
return rows
end

modes.LATE={
inkrelay={join="play",
why="An arrival is a guest (`mode.late_join`): no album of their own and no "
.."page of anybody's - the chains are dealt - but they watch the ring and "
.."star their favourites in the show, which is sent to them as they land."},
lostlakitu={join="play",
why="An arrival is dealt the place up now and guesses from it on; the points "
.."start at nought (`mode.late_join`)."},
giltframe={join="play",
why="An arrival guesses from the turn they land in (`mode.late_join` sends "
.."them the picture so far); they never paint this round."},
plankpanic={join="play",
why="A tower is anybody's turn to come: an arrival takes a seat at the "
.."tower with the fewest players and waits for their move "
.."(`mode.late_join`)."},
lastspark={join="watch",
why="The table was dealt at GO and every heart at it was earned; an "
.."arrival watches from behind the stools and bets on who loses the "
.."next heart (`mode.late_join`)."},
tabletop={join="play",
why="The tables were dealt at GO and a game under way is never joined; an "
.."arrival watches and is dealt in at the next round with nought points "
.."(`mode.late_join`)."},
crookedhand={join="watch",
why="The tables were dealt at GO and every pull at them was earned; an "
.."arrival watches from behind the stools and bets on who goes "
.."under the gun next (`mode.late_join`)."},
splitsecond={join="play",
why="Points: a latecomer plays from the next call with nought points. Hearts: before "
.."the first call with a full set, after it as a ghost (`mode.late_join`)."},
molepatch={join="play",
why="Nobody is out and every mole is anybody's; an arrival starts at "
.."nought among the rest (`mode.late_join`)."},
snd={join="play",
why="A latecomer joins the thinner side and watches until the next "
.."round deals them in - nobody arrives in the middle of a round."},

oneflag={join="play",
why="Put on the thinner side first; nobody carries anything at the "
.."start, so an arrival is as far from scoring as everybody else."},

rabbitchase={join="play",
why="A latecomer chases from nought - the ledger's entry for their "
.."seat starts at nought, never at the last occupant's catches."},
bombsort={join="play",
why="A latecomer sorts from nought - the ledger's entry for their "
.."seat starts at nought."},
trapline={join="play",
why="A latecomer joins the next crate: the run under way is the "
.."others', the next one is theirs too (`mode.late_join`)."},
tethertower={join="play",
why="A latecomer is linked into the chain with the fewest players and "
.."put on that chain's checkpoint (`mode.late_join`, `TW.seat_arrival`)."},
noodlebrawl={join="play",
why="A latecomer watches the whole stage and is dealt into the next round "
.."(`mode.late_join`, `nb.start_round`): rounds are short, and a round "
.."half fought is not a fair first second."},
swingback={join="play",
why="A latecomer waits on the bench and is dealt into the next set "
.."(`mode.late_join`, `sb.start_set`): a set already at speed is not a "
.."fair first second."},
onoffclimb={join="play",
why="A latecomer climbs from the floor - their row starts at step "
.."nought, and the switch is theirs like everybody's."},
vaultline={join="play",
why="A latecomer runs from the start pad on the clock already running - "
.."their row starts at no flags."},
lakitu={join="play",
why="A latecomer runs from nought points - the ledger's entry for "
.."their seat starts at nought - and may take the cloud like anybody."},
flyguy={join="watch",
why="Three falls and out: a latecomer with three fresh falls would "
.."outlast the field, so they watch (FLOW 1215, host 15.12 Q2)."},
megarampage={join="play",
why="A latecomer runs from nought and joins the turns still to come "
.."- the ledger's entry for their seat starts at nought."},

bank={join="play",
why="The coins are spread over the room and the bank is where the "
.."round left it, so an arrival starts on nought like everybody "
.."did and has less time to spend it in."},
bossrush={join="play",
why="A latecomer is put on the stage the round has reached, in a "
.."copy of it that is theirs alone, and every boss they did not "
.."fight is a split they will never have."},
shooter={join="play",
why="The score is kills and everybody respawns anyway, so a "
.."latecomer walks into the same round everybody else is in - "
.."behind on the count and with every minute left to spend."},
bounty={join="play",
why="Everybody respawns and the score is the side's confirms, so a "
.."latecomer joins the thinner side and walks into the same fight "
.."- nothing banked to arrive in front of."},
coinrush={join="play",
why="The rain falls for everybody and the tally starts at nought on "
.."the machine that arrived, so a late start is a shorter round "
.."rather than a better one."},
crown={join="play",
why="They arrive as a hunter with no crown, which is the side of "
.."this round that is behind by definition."},
football={join="play",
why="The score is the side's and the ball is published, so an "
.."arrival is one more player on the thinner side from their "
.."first frame - nothing is theirs to catch up on."},
turbosoccer={join="play",
why="The score is the side's and every car starts from a kickoff or "
.."a respawn spot, so an arrival is one more car on the thinner "
.."side - Football's reason."},

breakthrough={join="play",
why="The score is the side's and every car starts from a kickoff or "
.."a respawn spot, so an arrival is one more car on the thinner "
.."side - Football's reason."},
rimrush={join="play",
why="The score is the side's and every car starts from a kickoff or "
.."a respawn spot, so an arrival is one more car on the thinner "
.."side - Football's reason."},
shellpuck={join="play",
why="The score is the side's and every car starts from a kickoff or "
.."a respawn spot, so an arrival is one more car on the thinner "
.."side - Football's reason."},
tennis={join="play",
why="The ladder takes an arrival at its foot: he waits on the "
.."terrace and plays from the next ladder round's deal."},
golf={join="play",
why="Every ball is its owner's and every hole starts from its tee, "
.."so an arrival plays the hole they walk in on from the tee; the "
.."holes already played score them nothing."},
icehockey={join="play",
why="The score is the side's and the puck is published, so an "
.."arrival is one more skater on the thinner side from their first "
.."frame - Basketball's reason."},
fastbreak={join="play",
why="The score is the side's and the ball is published, so an "
.."arrival is one more body on the thinner side from their first "
.."frame - Volleyball's reason."},
dodgeball={join="watch",
why="The halves were dealt at the start and every player still on "
.."one has dodged every ball so far; an arrival would be a fresh "
.."body nobody has had a throw at."},
volleyball={join="play",
why="The score is the side's and the ball is published, so an "
.."arrival is one more player on the thinner side from their "
.."first frame - Football's reason."},
beaconwar={join="watch",
why="The sides and their beacons are dealt at the start and a death after a "
.."broken beacon is final; an arrival on a side would be a life its side "
.."never had. They watch and play the next war."},
ctf={join="play",
why="They are put on a side before the mode is asked, and a fighter "
.."who has carried no flag is the weakest thing on it."},
railhaul={join="play",
why="An arrival joins the thinner side, takes its role this half "
.."and starts in its spawn room; the cart is where it is."},
domination={join="play",
why="The three points are held rather than won, so an arrival owns "
.."none of them and the seconds they missed are already counted."},

flood={join="watch",
why="Late enough in a round there is no hard part left to walk into. "
.."The arrival is landed at the surveyed start, which is a fixed "
.."point on the level floor, and the water only ever rises - so "
.."after enough minutes they are put down under a plate they can "
.."see coming and cannot climb into. A death with a delay on it."},
lasttile={join="watch",
why="The floor is whatever is left of the floor. An arrival is "
.."dropped onto tiles other people spent the round not falling "
.."through, and this is the one mode that already said so in its "
.."own file - which is now belt and braces rather than a "
.."duplicate: this row is what the framework acts on, and the "
.."mode's own refusal still stands behind a row edited by "
.."mistake."},
hexheat={join="watch",
why="The window shortens every call and never lengthens, so an "
.."arrival is dropped into a round already at its fastest with no "
.."idea which colour is which. They watch this one and play the "
.."next, which is a shorter wait here than in most: a board that "
.."has reached its floor is minutes from its last call."},
glassbridge={join="watch",
why="The queue was dealt when the round went live and the glass behind "
.."the leader is already known, so an arrival would be dropped at "
.."the back of a line with nothing left to learn. They watch this "
.."one and step first in a later one."},
hideseek={join="play",
why="They arrive as a seeker, and a seeker who has not been looking "
.."is the side of this round with the least in hand."},
hotpotato={join="watch",
why="Out is out here, and the fuse is on whoever is nearest when it "
.."runs down. Somebody who walks in at four seconds has dodged the "
.."whole round without dodging anything."},
koth={join="watch",
why="A latecomer became a new player of a "
.."round that was down to one against one and kept it from "
.."ending without ever reaching the hill. They watch this one."},
oitc={join="watch",
why="Lives are spent over the round: a latecomer with a fresh set "
.."would be unfair, so they watch (FLOW 1215, host 15.12 Q2)."},
infected={join="play",
why="Before the first zombies are picked an arrival is one more survivor; "
.."after it, a zombie (`mode.late_join`), MW2's own rule."},
gungame={join="play",
why="They arrive on the lowest gun anybody still in holds, never "
.."ahead of a player who has climbed the whole round."},
fuserush={join="play",
why="The score is kills and everybody respawns, with no fuse lit: "
.."Deathmatch's reason."},
rocketarena={join="play",
why="The score is kills and everybody respawns - Deathmatch's reason."},
blastgrid={join="watch",
why="Every start cell was dealt at the opening and the field is "
.."built round them; an arrival has no cell and has outlasted no "
.."blast."},
shellbattle={join="play",
why="Points and a respawn, so an arrival starts on nought with a "
.."full set of balloons - a Lakitu drops them on the point "
.."furthest from everybody, and nobody is a lap behind in a "
.."battle."},
silverfive={join="play",
why="A latecomer gets five silver stars of their own and starts on "
.."nought gold - nobody else's race is touched."},
wanted={join="play",
why="A latecomer hunts the next name and joins the poster's "
.."rotation, having been wanted the least."},
copsandrobbers={join="play",
why="Arrives a robber; the dealt cops stay exactly as dealt."},
frosttag={join="play",
why="Arrives on the thinner side (a runner in the chase), free and "
.."unfrozen: a latecomer cannot be ahead of anybody on ice."},
assassins={join="play",
why="A late arrival is spliced into an edge of the ring and both "
.."neighbours are re-dealt the same instant."},
greendemon={join="watch",
why="The 1-UPs are already loose and a pack may have grown. "
.."Somebody walking in fresh with none of them after them is "
.."the round handed to whoever joined last."},
laststanding={join="watch",
why="Three lives each. Walking in with all three against a lobby that "
.."is down to one is the round handed to whoever joined last."},
line={join="watch",
why="Not about the arrival's chances, which the course does not care "
.."about, but about the round ending: it is over when nobody is "
.."left who could still reach the flagpole, so a stream of "
.."arrivals refills the list it is waiting on and the round never "
.."closes."},
drumroll={join="watch",
why="The log is already turning and the slots along its crest were "
.."dealt at GO. Somebody dropped onto a surface at full spin is not "
.."late for the round, they are a fall with their name on it - and "
.."the mode already says so in its own file, where `late_join` hands "
.."an arrival the out role rather than a place in the row."},
manhunt={join="play",
why="They arrive as a Hunter, never as the Runner, and the Runner's "
.."head start has already been spent."},
turncoat={join="play",
why="An arrival during preparing is dealt in with everybody; one "
.."during the hunt would be a free innocent everybody could trust, "
.."so they watch until the next round of the series deals them in "
.."(`late_join`, TURN 1104)."},
plunge={join="play",
why="Every faller's shafts and clock are their own; an arrival starts on the first deck."},
skyrally={join="play",
why="Every flier's rings and clock are their own; an arrival launches from the deck with "
.."its own time from its own launch, and has less of the round left."},
skytumble={join="play",
why="Every stage starts from its grid; an arrival races the stage in play from the "
.."start (or the next one), and the points are per stage."},
downhill={join="play",
why="Every rider's combos are their own; an arrival drops in and simply "
.."has less of the session left."},
shellrace={join="watch",
why="A race has a grid. Somebody who walks in mid-race would start "
.."a lap behind for ever and in everybody's way, so they watch - "
.."ghosted, free to look round - and the next race deals them in."},

wallrush={join="watch",
why="The lanes are dealt at the start line at GO; somebody who walks "
.."in halfway lands on a belt at full speed with a wall on its way."},
booksquirm={join="watch",
why="A box that holds sixteen and a row that lands every couple of "
.."seconds. Somebody who walks in halfway is standing wherever "
.."they were put with a row already on its way down, which is an "
.."arrival put out by the first thing that happens to them."},
spots={join="watch",
why="The number of circles was laid against the number of players at "
.."the start. One more body chasing the same circles changes who "
.."goes out, for everybody who was already here."},
knockout={join="watch",
why="Stocks and percent are spent over the round: a latecomer on "
.."nought percent and a full stock would be the strongest player "
.."in it, so they watch (FLOW 1215, host 15.12 Q2)."},
sumo={join="watch",
why="The ring is pinned where the round started and out is out. A "
.."body that arrives inside it can shove a survivor over the edge "
.."without ever having survived anything itself."},
horde={join="play",
why="One more pair of hands is no advantage against the horde: an "
.."arrival watches until the next wave starts, then plays with the "
.."start points (`mode.late_join`, of_gm_horde)."},

balloonbrawl={join="play",
why="Under points an empty chain refills, so an arrival plays with "
.."three balloons; under last one floating it is a shrinking set "
.."of survivors and an arrival watches (`mode.late_join`)."},
orbfeast={join="play",
why="Everybody who is swallowed comes back as the smallest orb on the "
.."field. An arrival starts exactly there, which is an advantage "
.."over nobody (`mode.late_join`, of_gm_orbfeast)."},
coilclash={join="play",
why="Everybody who runs into a coil comes back as the shortest coil "
.."on the field. An arrival starts exactly there, which is an "
.."advantage over nobody (`mode.late_join`, of_gm_coilclash)."},
patchwork={join="play",
why="An arrival starts on a fresh patch at a fair square, as everybody "
.."unpicked does; with bots on, the smallest bot makes room "
.."(`mode.late_join`, of_gm_patchwork)."},
teeter={join="play",
why="An arrival is seated at the tower with the fewest builders and "
.."takes its turns there; the tower is the team's, not the "
.."arrival's (`mode.late_join`, of_gm_teeter)."},
swarmblaster={join="play",
why="The yard is held together and the score is one: an arrival "
.."joins with the round's lives and adds to nobody's harm "
.."(`mode.late_join`, of_gm_swarmblaster)."},
neonwake={join="watch",
why="Every rider still riding has outridden every wall so far. An "
.."arrival dropped onto the floor has outridden none of them, and "
.."would lay a fresh wall across the riders who have."},
bumperballs={join="watch",
why="The island narrows all round and there is no way back off the "
.."shore. A body dropped onto what is left of it can shove a "
.."survivor into the sea without ever having survived anything "
.."itself, which is Sumo's objection on a smaller island."},
bombxing={join="watch",
why="The number of Bob-ombs grows with the clock, and everybody "
.."still up has outlasted every one so far. An arrival has "
.."outlasted none of them."},
blizzard={join="watch",
why="The throw rate follows the players still up, and everybody "
.."still up has dodged every throw so far. An arrival has dodged "
.."none of it."},
bombsaway={join="watch",
why="The island never narrows here, so the arrival's own chances are "
.."not the objection - the shelling is. Every player still "
.."standing has spent the whole round under the same fall rate, "
.."and somebody who walks in at ten seconds has dodged all of it "
.."without dodging anything."},
deflect={join="watch",
why="The flame only gets faster, and everybody still up has earned "
.."the speed it is at by parrying their way to it. An arrival "
.."dropped in could be chosen on their first frame by a flame "
.."already past anything they have seen."},
chompfever={join="watch",
why="The platform narrows as the round runs and again each time "
.."somebody goes out, and the Chomps do not thin with it. An "
.."arrival is put down on whatever floor is left, among a hazard "
.."that has been getting closer for minutes, which is a fall with "
.."their name on it rather than a late start."},
lavaleave={join="watch",
why="The fireballs split and never stop splitting, so the round only "
.."ever gets more crowded. Somebody dropped onto the rock late is "
.."dropped into the worst of it with no idea which way anything is "
.."moving, and the survivors earned that crowd by outlasting the "
.."quiet half nobody can join for."},

hotrope={join="watch",
why="The rope never stops climbing, so every player still up has "
.."answered a slower rope than the next turn will be. Somebody "
.."dropped onto the floor late is handed the fastest rope in the "
.."round with no sight of how it got there, and the survivors "
.."earned it by riding the slow half nobody can join for."},

blast={join="watch",
why="The draw is one position in a turn order of however many are "
.."still in, so every player left has already survived a longer "
.."row than the next one will be. An arrival dealt into a short "
.."row is handed the best odds in the match for having missed it, "
.."and the cycle they walked into was dealt without them."},
camohunt={join="play",
why="They arrive as a seeker and never as a block, which is "
.."`hunt.late_join`'s own judgement, as in Prop Hunt: a joiner "
.."handed a blank block would be handed one in a round whose "
.."painting is already over."},
prophunt={join="play",
why="They arrive as a seeker and never as a prop, which is "
.."`hunt.late_join`'s own judgement rather than this mode's - a "
.."joiner handed a disguise would be handed one in a round whose "
.."hiding is already over. A seeker who has not been looking is "
.."the side of this round with the least in hand."},

hideballoon={join="play",
why="A latecomer gets the same auto-lock everybody else gets at "
.."the hide deadline - a balloon at wherever they land - and "
.."full hunting rights for whatever is left of the clock."},
sardines={join="play",
why="They arrive seeking - the hider was dealt before they could "
.."know where to run, so a latecomer is exactly the side of "
.."this round with the least in hand. Hide and Seek's own row, "
.."same reason."},
}

function modes.late(key)
if key==nil then
local mode=modes.current()
if mode==nil then return nil end
key=mode.key
end
if type(key)~="string"then return nil end
return modes.LATE[key]
end

function modes.takes_latecomers(key)
local row=modes.late(key)
return row~=nil and row.join=="play"
end

function modes.refuses_latecomers(key)
local cur=nil
if key==nil then
cur=modes.current()
key=cur~=nil and cur.key or nil
end
if key~=nil and modes.state()==modes.COUNTDOWN then
cur=cur or modes.current()
if cur~=nil and cur.key==key then return false end
end
if key~=nil and modes.FLOW~=nil and modes.FLOW[key]~=nil then
local cur=modes.current()
if cur~=nil and cur.key==key then return not modes.flow_late_open(cur)end
return modes.FLOW[key].late=="watch"
end
return modes.refuses_by_contract(key)
end

function modes.refuses_by_contract(key)
local declared=modes.BY_KEY[key]
if declared~=nil and type(declared.contract)=="table"and declared.contract.late~=nil then
return declared.contract.late=="watch"
end
local row=modes.late(key)
return row~=nil and row.join=="watch"
end

modes.FLOW_LATE={play=true,team=true,next=true,watch=true}
modes.FLOW_LEAVES={drop=true,turn=true,side=true}
modes.FLOW_REDEAL={countdown=true,hiding=true,own=true}
modes.TEAM_CLOSE_SECONDS=60
modes.AFK_ROUND_SECONDS=60

do
local SEEK={odd="a seeker",from="a hider"}
local HIDE_STILL={secs=60,still={"a hider"}}
local function row(late,leaves,afk,roles,redeal,why)
return{late=late,leaves=leaves,afk=afk,roles=roles,redeal=redeal,why=why}
end
modes.FLOW={

hideseek=row("play","drop",HIDE_STILL,SEEK,"hiding",
"A latecomer seeks (`late_join`); a seeker who leaves before the release is replaced by a hider."),
prophunt=row("play","drop",HIDE_STILL,SEEK,"hiding",
"Hide and Seek's rules on props: a still prop is hiding, a still seeker is away."),
camohunt=row("play","drop",HIDE_STILL,SEEK,"hiding",
"Hide and Seek's rules in paint: a still hider is camouflage, a still seeker is away."),
sardines=row("play","drop",HIDE_STILL,{odd="a hider",from="a seeker"},"hiding",
"The tin is the one hider; if it leaves before the search starts a seeker becomes the tin."),
hideballoon=row("play","drop",false,false,false,
"Everybody hides a balloon and hunts the others': standing guard is play."),

manhunt=row("play","drop",60,{odd="the runner",from="hunting"},"countdown",
"A latecomer hunts; a Runner who leaves before GO is replaced, after GO the Hunters win."),
copsandrobbers=row("play","drop",{secs=60,still={"robber"}},
{odd="cop",from="robber"},"countdown",
"A latecomer is a robber; robbers may lie low, a still cop is away; cops refilled until GO."),
frosttag=row("play","drop",{secs=60,still={"blues"}},
{odd="reds",from="blues"},"countdown",
"A frozen runner cannot move, so runners may stand; a chaser who leaves before GO is replaced."),
lakitu=row("play","drop",60,{own="lakitu"},"own",
"The cloud is the mode's: dealt by the ledger, handed on when its rider leaves."),
hotpotato=row("watch","drop",60,{own="bomb"},"own",
"Elimination by blasts: a latecomer watches; a carrier who leaves hands the bomb on."),
crown=row("play","drop",60,{own="crown"},"own",
"A latecomer hunts with no crown; a crown whose holder leaves goes back into play."),
wanted=row("play","drop",60,{own="wanted"},"own",
"A latecomer hunts; the Wanted mark moves on when its holder leaves."),
assassins=row("play","drop",60,{own="target"},"own",
"A latecomer is spliced into the ring; a leaver's hunter inherits the leaver's target."),
turncoat=row("play","drop",60,{own="traitor"},false,
"Joining only in the prep; the traitors are secret, so a leaver's role is never redealt."),
blast=row("watch","drop",60,{own="roulette"},"own",
"Elimination: a latecomer watches; the roulette seat is the mode's and passes on."),
drumroll=row("watch","turn",60,{own="turn"},"own",
"Elimination in turns: a latecomer watches; a leaver's turn passes on."),
molepatch=row("play","drop",60,{own="hammer"},"own",
"Nobody is out; the hammer is dealt by the ledger and handed on when its holder leaves."),
megarampage=row("play","drop",60,{own="giant"},"own",
"A latecomer runs from nought; the giants are dealt by the ledger turn by turn."),
giltframe=row("play","turn","turns",{own="painter"},"own",
"A latecomer guesses; painters rotate by who painted least; a leaving painter's turn ends."),

knockout=row("watch","drop",60,false,false,
"Stocks and percent are spent over the round: a latecomer watches (host 15.12 Q2)."),
oitc=row("watch","drop",60,false,false,
"Lives are spent over the round: a latecomer watches (host 15.12 Q2)."),
flyguy=row("watch","drop",60,false,false,
"Three falls and out: a latecomer with three fresh falls would outlast the field; watches."),
shellbattle=row("play","drop",60,false,false,
"Points and a respawn: a latecomer starts on nought with a set of balloons; Classic deals them out (`late_join`)."),
laststanding=row("watch","drop",60,false,false,"Last one standing: a latecomer watches."),
balloonbrawl=row("play","drop",60,false,false,
"The points rule takes a latecomer at nought; the last-standing rule deals them out (`late_join`)."),
rocketarena=row("play","drop",60,false,false,
"Kills: a latecomer plays from nought; the arena rule deals them out (`late_join`)."),
skyaces=row("play","drop",60,false,false,
"Dogfight respawns; Last Ace deals a latecomer one life, behind everybody."),
blastgrid=row("watch","drop",60,false,false,"Elimination: a latecomer watches."),
blizzard=row("watch","drop",60,false,false,"Elimination: a latecomer watches."),
bombsaway=row("watch","drop",60,false,false,"Elimination: a latecomer watches."),
bombxing=row("watch","drop",60,false,false,"Elimination: a latecomer watches."),
booksquirm=row("watch","drop",60,false,false,"Elimination: a latecomer watches."),
bumperballs=row("watch","drop",60,false,false,"Knocked off is out: a latecomer watches."),
chompfever=row("watch","drop",60,false,false,"Elimination: a latecomer watches."),
deflect=row("watch","drop",60,false,false,"Lives: a latecomer watches."),
flood=row("watch","drop",60,false,false,"Drowned is out: a latecomer watches."),
glassbridge=row("watch","drop",60,false,false,
"The panes already tried are known: a latecomer would walk the safe path; watches."),
greendemon=row("watch","drop",60,false,false,"Caught is out: a latecomer watches."),
hexheat=row("watch","drop",60,false,false,"Fallen is out: a latecomer watches."),
hotrope=row("watch","drop",60,false,false,"Elimination: a latecomer watches."),
koth=row("watch","drop",60,false,false,"The hill's time is earned from GO: a latecomer watches."),
lasttile=row("watch","drop",60,false,false,"Fallen is out: a latecomer watches."),
lavaleave=row("watch","drop",60,false,false,"Elimination: a latecomer watches."),
line=row("watch","drop",60,false,false,"A race already under way: a latecomer watches."),
neonwake=row("watch","drop",60,false,false,"Crashed is out: a latecomer watches."),
shellrace=row("watch","drop",60,false,false,"A race already under way: a latecomer watches."),
spots=row("watch","drop",60,false,false,"Elimination: a latecomer watches."),
sumo=row("watch","drop",60,false,false,"Pushed off is out: a latecomer watches."),
wallrush=row("watch","drop",60,false,false,"Elimination: a latecomer watches."),

beaconwar=row("watch","side",60,false,false,"Sides are set at GO and fighters are out when hit: watches."),
dodgeball=row("watch","side",60,false,false,"Hit is out to the back line: a latecomer watches."),
snd=row("next","side",60,false,false,
"A latecomer joins the thinner side and is dealt in at the next round of the match."),
bounty=row("team","side",60,false,false,"The thinner side, until the last minute."),
breakthrough=row("team","side",60,false,false,"The thinner side, until the last minute."),
rimrush=row("team","side",60,false,false,"The thinner side, until the last minute."),
shellpuck=row("team","side",60,false,false,"The thinner side, until the last minute."),
turbosoccer=row("team","side",60,false,false,"The thinner side, until the last minute."),
ctf=row("team","side",60,false,false,"The thinner side, until the last minute."),
domination=row("team","side",60,false,false,"The thinner side, until the last minute."),
fastbreak=row("team","side",60,false,false,"The thinner side, until the last minute."),
football=row("team","side",60,{own="keeper"},"own",
"The thinner side, until the last minute; the keeper is dealt by the ledger."),
icehockey=row("team","side",60,false,false,"The thinner side, until the last minute."),
oneflag=row("team","side",60,false,false,"The thinner side, until the last minute."),
railhaul=row("team","side",60,false,false,"The thinner side, until the last minute."),
volleyball=row("team","side",60,{own="server"},"own",
"The thinner side, until the last minute; the server is dealt by the ledger."),

bank=row("play","drop",60,false,false,"Coins from nought on a shorter clock: open."),
bombsort=row("play","drop",60,false,false,"Sorting from nought: open."),
bossrush=row("play","drop",60,false,false,"Co-op on the stage the round has reached: open."),
coilclash=row("play","drop",60,false,false,"A new coil from nought: open."),
coinrush=row("play","drop",60,false,false,"Coins from nought on a shorter clock: open."),
downhill=row("play","drop",60,false,false,"A run from the top, scored alone: open."),
fuserush=row("play","drop",60,false,false,"Co-op against the fuse: open."),
golf=row("play","drop",60,false,false,"Strokes from the next hole: open."),
gungame=row("play","drop",60,false,false,"The first weapon again, behind everybody: open."),
infected=row("play","drop",60,{own="zombie"},"own",
"A survivor before the release, a zombie after; zombies who all leave are dealt again (`inf.host_deal`)."),
horde=row("play","drop",60,false,false,"Co-op waves: open, from nought."),
inkrelay=row("play","drop",false,false,false,
"A guest who stars favourites; the chains are dealt. Drawing still is the game."),
lostlakitu=row("play","drop",false,false,false,
"Everybody looks and guesses: looking around without moving is the game."),
onoffclimb=row("play","drop",60,false,false,"From the floor: open."),
orbfeast=row("play","drop",60,false,false,"A new orb from nought: open."),
patchwork=row("play","drop",60,false,false,"A new patch from nought: open."),
plunge=row("play","drop",60,false,false,"From the start: open."),
rabbitchase=row("play","drop",60,false,false,"Catches from nought: open."),
shooter=row("play","drop",60,false,false,"Kills, everybody respawns: open."),
silverfive=row("play","drop",60,false,false,"Racing from nought: open."),
skyrally=row("play","drop",60,false,false,"Rings from the deck, own clock: open."),
skytumble=row("play","drop",60,false,false,"Laps from the start: open."),
splitsecond=row("play","drop",60,false,false,
"Points from the next call; hearts only before the first call (`late_join`)."),
swarmblaster=row("play","drop",60,false,false,"Co-op waves: open, from nought."),
teeter=row("play","drop",60,false,false,"The tower with the fewest players: open."),
tethertower=row("play","drop",60,false,false,"The chain with the fewest players: open."),
trapline=row("next","drop",60,false,false,"A latecomer runs from the next crate."),
vaultline=row("play","drop",60,false,false,"From the start pad on the running clock: open."),
noodlebrawl=row("next","drop",60,false,false,"Benched until the next round of the match."),
swingback=row("next","drop",60,false,false,"Benched until the next set."),

tabletop=row("next","turn","turns",false,false,
"Between games, never mid-hand: dealt in at the next game with nought points."),
lastspark=row("role:out","turn","turns",false,false,
"The table was dealt at GO; a latecomer watches and bets."),
crookedhand=row("role:out","turn","turns",false,false,
"The table was dealt at GO; a latecomer watches and bets."),
plankpanic=row("play","turn","turns",false,false,
"A seat at the tower with the fewest players, waiting for the next move."),
tennis=row("play","turn","turns",false,false,
"The ladder's foot; a waiter sits a ladder round out on the terrace."),
}

modes.FLOW_RUN={
level=row("watch","drop",60,false,false,"One level on one clock: watch until the next run."),
star=row("watch","drop",60,false,false,"One star on one clock: watch until the next run."),
stars=row("watch","drop",60,false,false,"A star count on one clock: watch until the next run."),
}
end

modes.REJOIN={

blast="out",blastgrid="out",blizzard="out",bombsaway="out",bombxing="out",
booksquirm="out",bumperballs="out",chompfever="out",deflect="out",drumroll="out",
flood="out",flyguy="out",glassbridge="out",greendemon="out",hexheat="out",
hotpotato="out",hotrope="out",knockout="out",lasttile="out",laststanding="out",
lavaleave="out",line="out",neonwake="out",oitc="out",spots="out",sumo="out",
wallrush="out",assassins="out",lastspark="out",
crookedhand="out",noodlebrawl="out",swingback="out",

trapline="out",shellrace="out",bossrush="out",plunge="out",vaultline="out",
skytumble="out",skyrally="out",

beaconwar="out",dodgeball="out",snd="out",

hideseek="role",prophunt="role",camohunt="role",sardines="role",
manhunt="role",frosttag="role",infected="role",

copsandrobbers="role",

turncoat="out",

bank="zero",bombsort="zero",coilclash="zero",coinrush="zero",
crown="zero",downhill="zero",fuserush="zero",golf="zero",gungame="zero",
horde="zero",inkrelay="zero",koth="zero",lakitu="zero",megarampage="zero",
molepatch="zero",onoffclimb="zero",orbfeast="zero",
patchwork="zero",rabbitchase="zero",shooter="zero",silverfive="zero",
splitsecond="zero",swarmblaster="zero",teeter="zero",
tethertower="zero",wanted="zero",tabletop="zero",

giltframe="zero",lostlakitu="zero",hideballoon="zero",
plankpanic="zero",tennis="zero",balloonbrawl="zero",rocketarena="zero",
skyaces="zero",shellbattle="zero",

bounty="zero",breakthrough="zero",rimrush="zero",shellpuck="zero",
turbosoccer="zero",ctf="zero",domination="zero",fastbreak="zero",football="zero",
icehockey="zero",oneflag="zero",railhaul="zero",volleyball="zero",
}
modes.REJOIN_CLASSES={out=true,role=true,zero=true}

modes.REJOIN_DROP={
out="@ dropped out - back, they watch the rest of this round",
role="@ dropped out - back, they join the seeking side",
zero="@ dropped out - back, their score starts at 0",
}

function modes.rejoin_sides(key)
local r=modes.FLOW[key]
return r~=nil and r.leaves=="side"
end

function modes.flow_row_fault(r)
if type(r)~="table"then return"no row"end
local late=r.late
if not(modes.FLOW_LATE[late]or(type(late)=="string"and string.match(late,"^role:[%w_]+$")))then
return"late"
end
if not modes.FLOW_LEAVES[r.leaves]then return"leaves"end
local afk=r.afk
local afkOk=afk==false or afk=="turns"or(type(afk)=="number"and afk>=10)
or(type(afk)=="table"and type(afk.secs)=="number"and type(afk.still)=="table")
if not afkOk then return"afk"end
local roles=r.roles
local rolesOk=roles==false or(type(roles)=="table"
and((type(roles.odd)=="string"and type(roles.from)=="string")or type(roles.own)=="string"))
if not rolesOk then return"roles"end
if r.redeal~=false and not modes.FLOW_REDEAL[r.redeal]then return"redeal"end
if type(roles)=="table"and roles.odd~=nil and(r.redeal~="countdown"and r.redeal~="hiding")then
return"redeal"
end
if type(roles)=="table"and roles.own~=nil and r.redeal~="own"and r.redeal~=false then
return"redeal"
end
if roles==false and r.redeal~=false then return"redeal"end
if type(r.why)~="string"or r.why==""then return"why"end
return nil
end

function modes.flow(mode)
if mode==nil then mode=modes.current()end
if type(mode)=="string"then mode=modes.BY_KEY[mode]or{key=mode}end
if type(mode)~="table"then return nil end
local r=modes.FLOW[mode.key]
if r~=nil then return r end
local c=type(mode.contract)=="table"and mode.contract or{}
local late=c.late
if late==nil then late=(mode.late_join~=nil and not modes.refuses_by_contract(mode.key))and"play"or"watch"end
local afk=c.afk

if afk==nil then
if mode.idleExempt==true then afk=false else afk=modes.AFK_ROUND_SECONDS end
end
return{late=late,leaves="drop",afk=afk,roles=false,redeal=false,why="no row"}
end

function modes.flow_afk(mode,role)
local r=modes.flow(mode)
if r==nil then return modes.AFK_ROUND_SECONDS end
local afk=r.afk
if afk==false or afk=="turns"then return false end
if type(afk)=="number"then return afk end
if type(afk)=="table"then
for _,still in ipairs(afk.still or{})do
if still==role then return false end
end
return tonumber(afk.secs)or modes.AFK_ROUND_SECONDS
end
return modes.AFK_ROUND_SECONDS
end

do
local function done(by,why)return{by=by,why=why}end
local OUT,TIME="out","time"
modes.DONE={
hideseek=done({OUT,TIME},"A found hider is out and watches."),
prophunt=false,camohunt=false,sardines=false,hideballoon=false,
manhunt=done({TIME},"The runner who took the Grand Star is home."),
copsandrobbers=false,frosttag=false,lakitu=false,
hotpotato=done({OUT,TIME},"Blasted is out and watches."),
crown=done({OUT},"Cut is out and watches."),
wanted=false,
assassins=done({OUT,TIME},"Assassinated is out and watches."),
turncoat=done({OUT,TIME},"The dead watch the round."),
blast=done({OUT,TIME},"Blasted is out and watches."),
drumroll=done({OUT,TIME},"Dropped is out and watches."),
molepatch=done({OUT},"A hammer's hit puts a mole out."),
megarampage=false,giltframe=false,
knockout=done({OUT,TIME},"Out of stocks is out and watches."),
oitc=done({OUT,TIME},"Out of lives is out and watches."),
flyguy=done({OUT,TIME},"Three falls and out."),
shellbattle=done({OUT},"Out of balloons is out and watches."),
laststanding=done({OUT,TIME},"Out is out and watches."),
balloonbrawl=done({OUT,TIME},"Out of balloons is out and watches."),
rocketarena=done({OUT,TIME},"Out of lives is out and watches."),
skyaces=done({OUT,TIME},"Shot down for good is out and watches."),
blastgrid=done({OUT,TIME},"Blasted is out and watches."),
blizzard=done({OUT,TIME},"The ring's out (`ring.go_out`)."),
bombsaway=done({OUT,TIME},"The ring's out (`ring.go_out`)."),
bombxing=done({OUT,TIME},"The ring's out (`ring.go_out`)."),
booksquirm=done({OUT,TIME},"The ring's out (`ring.go_out`)."),
bumperballs=done({OUT,TIME},"The ring's out (`ring.go_out`)."),
chompfever=done({OUT,TIME},"The ring's out (`ring.go_out`)."),
deflect=done({OUT,TIME},"Out of lives is out and watches."),
flood=done({OUT,TIME,"role:safe"},"Safe at the top waits for the rest; drowned is out."),
glassbridge=done({OUT,TIME,"role:across"},"Across waits for the rest; fallen is out."),
greendemon=done({OUT,TIME},"Caught is out and watches."),
hexheat=done({OUT,TIME},"Fallen is out and watches."),
hotrope=done({OUT,TIME},"The ring's out (`ring.go_out`)."),
koth=false,
lasttile=done({OUT,TIME},"Fallen is out and watches."),
lavaleave=done({OUT,TIME},"The ring's out (`ring.go_out`)."),
line=done({OUT,TIME,"role:home"},"Home waits at the line for the rest; caught moving is out."),
neonwake=done({OUT,TIME},"Crashed is out and watches."),
shellrace=done({OUT,TIME,"role:home"},"Home past the line waits for the rest (every cup, Grand Prix too)."),
spots=done({OUT},"Left without a spot is out and watches."),
sumo=done({OUT,TIME},"Pushed off is out and watches."),
wallrush=done({OUT,TIME},"The ring's out (`ring.go_out`)."),
beaconwar=done({OUT,TIME},"Hit is out and watches."),
dodgeball=false,
snd=done({OUT},"Dead until the next round of the match."),
bounty=false,breakthrough=false,rimrush=false,shellpuck=false,turbosoccer=false,
ctf=false,domination=false,fastbreak=false,football=false,icehockey=false,
oneflag=false,railhaul=false,volleyball=false,
bank=done({TIME},"The target banked wins and ends the round (`modes.first_home`)."),
bombsort=false,
bossrush=done({TIME},"The last stage cleared waits for the rest."),
coilclash=false,coinrush=false,
downhill=done({"own"},"Copy That: a skater who spelled the word is out."),
fuserush=false,
golf=done({"own"},"A ball in the cup (or picked up) waits for the hole to close."),
gungame=false,infected=false,
horde=done({OUT},"Dead waits for the next wave."),
inkrelay=false,lostlakitu=false,
onoffclimb=done({TIME},"At the star waits for the rest."),
orbfeast=done({TIME},"The goal size reached wins and ends the round (`modes.first_home`)."),
patchwork=false,
plunge=done({TIME,"role:home"},"Home at the bottom waits for the rest."),
rabbitchase=false,shooter=false,
silverfive=done({TIME},"The gold stars banked win the round."),
skyrally=done({TIME,"role:home"},"Home through the goal ring flies on and waits for the rest."),
skytumble=done({"own"},"Home through the goal ring (the host's kept finish) waits for the rest."),
splitsecond=false,
swarmblaster=false,teeter=false,
tethertower=done({TIME},"At the crown waits for the rest."),
trapline=done({OUT,"role:home"},"Home through the course waits for the next crate; trapped is out."),
vaultline=done({TIME,"role:home"},"At the goal flag waits for the rest."),
noodlebrawl=done({OUT},"Out of the set watches until the next."),
swingback=done({OUT,TIME},"Out of the set watches until the next."),
tabletop=done({OUT},"Out of the game watches the table."),
lastspark=done({OUT,TIME},"Bust watches and bets."),
crookedhand=done({OUT,TIME},"Bust watches and bets."),
plankpanic=done({"role:out of the stack"},"Toppled watches and sends gusts."),
tennis=false,
}
end

function modes.done_row_fault(r)
if r==false then return nil end
if type(r)~="table"or type(r.by)~="table"or#r.by==0 then return"by"end
for _,s in ipairs(r.by)do
if s~="out"and s~="time"and s~="own"and not(type(s)=="string"and s:match("^role:.+"))then
return"signal "..tostring(s)
end
end
if type(r.why)~="string"or r.why==""then return"why"end
return nil
end

function modes.player_done(localIndex)
localIndex=localIndex or 0
if not modes.is_running()then return false end
if modes.is_out(localIndex)then return true end
local mode=modes.current()
local r=mode~=nil and modes.DONE[mode.key]or nil
if type(r)=="table"and type(r.by)=="table"then
local role=modes.role(localIndex)
for _,s in ipairs(r.by)do
if s=="own"and type(mode.player_done)=="function"then
local ok,yes=pcall(mode.player_done,localIndex)
if ok and yes==true then return true end
elseif type(s)=="string"and role~=nil and s=="role:"..tostring(role)then
return true
end
end
end

if mode~=nil and type(mode.afk_waits)=="function"then
local ok,yes=pcall(mode.afk_waits,localIndex)
if ok and yes==true then return true end
end
local row=gPlayerSyncTable[localIndex]
return row~=nil and(tonumber(row.ofGmTime)or 0)>0
end

function modes.flow_late_open(mode)
local r=modes.flow(mode)
if r==nil then return false end
if r.late=="watch"then return false end
if r.late=="team"then
local left=modes.time_left()
if left~=nil and left<=modes.TEAM_CLOSE_SECONDS then return false end
end
return true
end

modes.FLOW_LEAVE_WHY={sitout=true,afk=true,leave=true,kick=true,busy=true}
function modes.flow_left(localIndex,why)
if not OF.util.is_host()or localIndex==nil then return false end

modes.turn_kept(localIndex)
if not modes.FLOW_LEAVE_WHY[why or""]then return false end
local np=gNetworkPlayers[localIndex]
if np==nil or not np.connected then return false end
local role=modes.role(localIndex)
if not modes.live_role(role)then return false end
local state=modes.state()
if state==modes.COUNTDOWN then
modes.set_role(localIndex,nil)
modes.forget_participants()
return true
end
if state==modes.ACTIVE then return modes.step_out(localIndex,nil,true)end
return false
end

modes.redeal={seen=nil,key=nil,moved=0,frame=nil}
do
local function left_the_round(li)
local np=gNetworkPlayers[li]
if np==nil or not np.connected then return true end
local G=OF.groups
if G~=nil and type(G.of)=="function"and type(G.has_list)=="function"
and G.has_list(G.MODE)and G.of(li)~=G.MODE then
return true
end
if modes.stepped_out(li)or modes.booked_out(li)then return true end
local row=gPlayerSyncTable[li]
return row~=nil and row.ofIdle==true
end
modes.left_the_round=left_the_round

function modes.redeal_open(mode,r)
if r==nil or type(r.roles)~="table"or r.roles.odd==nil then return false end
local state=modes.state()
if state==modes.COUNTDOWN then return true end
if r.redeal~="hiding"or state~=modes.ACTIVE then return false end
local spec=mode~=nil and mode.headStart or nil
if type(spec)~="table"or type(spec.left)~="function"then return false end
local ok,left=pcall(spec.left)
return ok and(tonumber(left)or 0)>0
end

function modes.redeal_update()
local R=modes.redeal
local frame=get_global_timer~=nil and get_global_timer()or nil
if frame~=nil and R.frame==frame then return 0 end
R.frame=frame
if not OF.util.is_host()then return 0 end
local mode=modes.current()
local r=mode~=nil and modes.flow(mode)or nil
local open=modes.redeal_open(mode,r)
if not open or R.key~=mode.key then
R.seen,R.key=nil,open and mode.key or nil
if not open then return 0 end
end
local odd,from=r.roles.odd,r.roles.from
local now,pool,holders={},{},0
for _,entry in ipairs(OF.util.connected_players())do
local li=entry.localIndex
local np=entry.np or gNetworkPlayers[li]
local role=modes.role(li)
if not left_the_round(li)then
if role==odd then
holders=holders+1
if np~=nil and type(np.globalIndex)=="number"then now[np.globalIndex]=true end
elseif role==from and modes.can_play(li)then
pool[#pool+1]=entry
end
end
end
local leavers={}
for gi,name in pairs(R.seen or{})do
if not now[gi]then
local li=OF.util.local_from_global(gi)
if li==nil or left_the_round(li)then leavers[#leavers+1]=name end
end
end

if#leavers==0 and holders==0 and R.seen~=nil and next(R.seen)==nil then
leavers[1]=(tostring(odd):gsub("^%l",string.upper))
end
local moved=0
if#leavers>0 then
table.sort(leavers)
local spec=type(mode.headStart)=="table"and mode.headStart or{}
for n=1,#leavers do
local fromLeft=#pool-1
if fromLeft<1 or(holders>0 and holders+1>fromLeft)then break end
local li=nil
for picked in pairs(modes.deal_fair(pool,1,modes.it_job(mode)))do li=picked end
if li==nil then break end
for at,entry in ipairs(pool)do
if entry.localIndex==li then table.remove(pool,at)break end
end
modes.set_role(li,odd)
holders=holders+1
if type(spec.taken)=="function"then OF.util.report(pcall(spec.taken,li))end
if type(mode.redealt)=="function"then OF.util.report(pcall(mode.redealt,li,odd))end
local np=gNetworkPlayers[li]
if np~=nil and type(np.globalIndex)=="number"then now[np.globalIndex]=true end
if np~=nil then
modes.tell_round(spec.said or"@ left before the start - @ takes the role.",
"info",5,leavers[n]or"?",np.name or"?")
end
moved=moved+1
end
if moved>0 then modes.forget_participants()end
end

local seen={}
for gi in pairs(now)do
local li=OF.util.local_from_global(gi)
local np=li~=nil and gNetworkPlayers[li]or nil
seen[gi]=(R.seen~=nil and R.seen[gi])or(np~=nil and np.name)or"?"
end
R.seen=seen
R.moved=R.moved+moved
return moved
end
end

modes.TURN_AWAY=2
modes.turnMisses={}
function modes.turn_kept(localIndex)
local np=localIndex~=nil and gNetworkPlayers[localIndex]or nil
if np~=nil then modes.turnMisses[np.globalIndex]=nil end
end
function modes.turn_missed(localIndex)
if not OF.util.is_host()or localIndex==nil then return false end
local np=gNetworkPlayers[localIndex]
if np==nil or not np.connected then return false end
local gi=np.globalIndex
local n=(modes.turnMisses[gi]or 0)+1
modes.turnMisses[gi]=n
if n<modes.TURN_AWAY then return false end
modes.turnMisses[gi]=nil
if not modes.is_running()then return false end
if OF.util.asks(OF.notify,"send_to")then
OF.notify.send_to(gi,"You were away - out of this round until the next one","info",6)
end
if OF.util.asks(OF.groups,"leave")and OF.groups.leave(localIndex,"afk")~=nil then return true end
return modes.flow_left(localIndex,"afk")
end

modes.WHEN_OUT={
inkrelay={out="none",
why="Nobody is out: a page nobody delivered is filled and the album goes on."},
lostlakitu={out="none",
why="Nobody is out: a pin far off is only fewer points."},
giltframe={out="none",
why="Nobody is out: a missed guess is only points somebody else took."},
plankpanic={out="watch",
why="With \"After a fall: out\", whoever toppled a tower watches the "
.."towers still standing and holds a gust to send at one of them."},
lastspark={out="watch",
why="A player with no hearts left stays slumped on their stool and bets "
.."on who loses the next heart - the bets won keep them in the "
.."round."},
tabletop={out="none",
why="Nobody is out: a lost game is only points, and the next round deals "
.."everybody again (a bye watches one round)."},
crookedhand={out="watch",
why="A player knocked out stays slumped on their stool, watches any "
.."table and bets on who goes under the gun next - the bets won "
.."keep them in the round."},
splitsecond={out="none",
why="Nobody is put out of the stage: out of hearts is a ghost, who plays every call "
.."on the same stage for Boo points."},
molepatch={out="none",
why="Nobody is out: a missed mole is only a point somebody else took."},

snd={out="watch",
why="A death is out until the next round: the camera of a teammate "
.."still up, first person, and back with everybody at the next count."},

oneflag={out="none",
why="A death drops the flag where you stood; both sides keep every "
.."player they started with."},

rabbitchase={out="none",
why="A catch is a point and a punch drops a penguin - nobody is ever "
.."put out of Rabbit Chase."},
bombsort={out="none",
why="A blast throws you back and a wrong pen costs a point - nobody "
.."is ever put out of Bomb Sort."},
trapline={out="watch",
why="A trap or a fall puts a runner out of that run only: the camera "
.."goes to the runner nearest the flag, and the next crate deals them "
.."back in."},
tethertower={out="none",
why="Nobody is put out of Tether Tower: a fall is height lost, and a "
.."chain on the floor starts again at its checkpoint."},
noodlebrawl={out="watch",
why="Out of a round is out of one round: the body lies where it fell, the "
.."lens shows the whole stage, and the next round deals everybody in again."},
swingback={out="watch",
why="Out of a set is out of one set: the bench under the court, the lens "
.."still on it, and the next set deals everybody in again. A ghost on the "
.."court would stand in a 2D picture the ball flies through."},
onoffclimb={out="none",
why="Nobody is put out of Spiral to the Star: a fall is a walk back to the "
.."bottom of the spiral."},
vaultline={out="none",
why="Nobody is put out of Gravity Parcour: a fall or a death comes back on the "
.."last checkpoint, and home is the end of a run, not an out."},
lakitu={out="none",
why="Nobody is put out of Lakitu's Cloud: a Spiny throws you back and "
.."pays the thrower, and the cloud only ever changes hands."},
flyguy={out="ghost",
why="Three falls and you are out: the framework's ghost, free to "
.."watch the trampoline - your stomps still count at the clock."},
megarampage={out="none",
why="Flattened is a point to the giant and a few seconds as a "
.."pancake - nobody is ever put out of Mega Rampage."},

bank={out="none",
why="Nobody is out of a collecting round. A death is a walk back to "
.."the coins, and the bank is where it always was."},

bossrush={out="watch",
why="A runner who cannot beat a boss is conceded the stage and moved "
.."to the next one - the course would rather carry everybody than "
.."leave anybody behind it. With Damageless on a hit is out: the "
.."camera moves onto a clean runner still running (the spectate seat) "
.."until the next round."},
shooter={out="none",
why="A death is a respawn rather than an exit - the bubble is held "
.."off and the round puts you back, so there is no state to be in "
.."but playing."},
bounty={out="none",
why="A death is a respawn rather than an exit: it drops a tag and "
.."puts you back at your side's point, so there is no state to be "
.."in but playing."},
coinrush={out="none",
why="The rain falls on everybody until the clock runs out. A round "
.."nobody can lose has nobody to put out."},
crown={out="none",
why="Losing the crown is losing a lead, not losing the round: the "
.."player it was punched off is a hunter again a frame later. "
.."With the knockout on, a cut player floats as a ghost."},
football={out="none",
why="Nobody can hit anybody and a death is a walk back from your "
.."own half, so nobody is ever out of a match."},
turbosoccer={out="none",
why="A wrecked car is back in three seconds and a goal is the "
.."side's: nobody is ever out of a match."},

breakthrough={out="none",
why="A wrecked car is back in three seconds and a goal is the "
.."side's: nobody is ever out of a match."},
rimrush={out="none",
why="A wrecked car is back in three seconds and a goal is the "
.."side's: nobody is ever out of a match."},
shellpuck={out="none",
why="A wrecked car is back in three seconds and a goal is the "
.."side's: nobody is ever out of a match."},
tennis={out="none",
why="A match lost moves you down the ladder; nobody is out of the "
.."round."},
golf={out="none",
why="A ball picked up on the limit scores nothing on that hole and "
.."the golfer tees off on the next: nobody is out of the round."},
icehockey={out="none",
why="A check throws you and you skate on: a goal is the side's, "
.."never a player's loss."},
fastbreak={out="none",
why="Nobody can hit anybody and nobody falls off a court: a basket "
.."is the side's, never a player's loss."},
dodgeball={out="none",
why="Nobody leaves the round: a player who is hit throws on from the "
.."back zone, and a hit from there brings them back in."},
volleyball={out="none",
why="Nobody can hit anybody and nobody can fall off a court: a "
.."point lost is the side's, never a player's."},
ctf={out="none",
why="Being put down costs a carry and a few seconds on the floor. "
.."Both sides keep every player they started with."},
railhaul={out="none",
why="A death sends you back to your side's spawn room; nobody ever "
.."stops being on a side."},
domination={out="none",
why="The points are held rather than won and a death only takes you "
.."off one of them, so nobody ever stops being on a side."},
flood={out="ghost",
why="The water is the hazard and a ghost is refused it, so somebody "
.."the flood took can swim about in the level it is filling and "
.."watch it fill. Sitting in a camera above a rising tide is the "
.."same picture with the player taken out of it."},
lasttile={out="ghost",
why="They went through the floor, which is as far from the round as "
.."this mod can put anybody - so the body is what brings them back "
.."into the lobby. Nothing they can do from under a burning stack "
.."reaches the people still on it."},
hexheat={out="ghost",
why="The board is the whole of what there is to look at and it is "
.."shrinking. Walking the dead platforms is a better seat than any "
.."camera, and a ghost cannot stand on a colour to claim it."},
glassbridge={out="watch",
why="The out player is set down on the floor under the glass, and "
.."the seat is the spectator camera. Not a ghost: a ghost that "
.."could reach the bridge would walk the good panes ahead of the "
.."people still choosing, and the glass is made of not knowing."},
hideseek={out="watch",
why="A found hider who can walk is a found hider who can walk to "
.."where the next one is hiding, and the seeker only has to notice "
.."them doing it. This round is made of information, so the "
.."framework guarantees no body here and leaves what a caught "
.."player keeps to the mode that dealt the roles."},
hotpotato={out="ghost",
why="Already how this one plays and the row is where the reason "
.."lives: the bomb cannot be passed to somebody who cannot be "
.."touched, so an out player walking with the pack costs the round "
.."nothing and is the best view of it in the level."},
koth={out="none",
why="The hill pays by the second to whoever is on it. A death is a "
.."walk back up."},
knockout={out="ghost",
why="Stocks spent is the earliest anybody goes out here and the round "
.."can run for minutes after it. The fists are off for a ghost in "
.."both directions, which is the whole of what being out has to "
.."mean in a round decided by hitting people - and the mode puts "
.."them in the spectator seat besides, so watching the finish is "
.."the default rather than a row somebody has to find."},
oitc={out="ghost",
why="Lives run out and you watch the rest - Last One Standing's "
.."seat on D-pad left."},
infected={out="none",
why="A death is the turn: a survivor comes back a zombie, a zombie a zombie - "
.."nobody leaves the round."},
gungame={out="none",
why="A death is a respawn on the same gun, never an exit - "
.."Deathmatch's answer."},
fuserush={out="none",
why="A death - a shot or a burnt-out fuse - is a respawn, never an "
.."exit: Deathmatch's answer."},
rocketarena={out="none",
why="A death is a respawn, never an exit - Deathmatch's answer."},
blastgrid={out="ghost",
why="Out players take turns on the wall, four at a time, throwing "
.."Bob-ombs in (the series' revenge); the rest are ghosts waiting "
.."their turn, free to move and unable to block a corridor."},
shellbattle={out="ghost",
why="Nobody is out on the default rule - an emptied rider loses "
.."half their points and comes back. With \"When you run out\" "
.."set to out, the out ride on as Bob-omb ghosts: a body that "
.."cannot be hurt and is free to move, and the mode lets one "
.."touch pop a living rider's balloon (MK64's rule)."},
silverfive={out="none",
why="A race nobody is put out of: a fall costs the run back, never "
.."a seat."},
wanted={out="none",
why="A punch is a point to the puncher, never a seat - nobody is "
.."ever put out of Most Wanted."},
frosttag={out="none",
why="A frozen player is on ice, still in the round - the ice is the "
.."mode's own thing, not the framework's out seat."},
copsandrobbers={out="none",
why="A held robber is in the cell, still in the round - the cell "
.."is the mode's own thing, not the framework's out seat."},
assassins={out="ghost",
why="Out is the earliest anybody goes and the ring plays on for "
.."minutes - Last One Standing's shape."},
greendemon={out="ghost",
why="Caught is the earliest anybody goes out and the chase can "
.."run for minutes after it. A ghost cannot be caught and "
.."cannot block anybody, so what is left is to watch."},
beaconwar={out="ghost",
why="A death after your beacon broke is final and the war runs on for "
.."minutes: a ghost over the plateau, free to watch from anywhere, "
.."and the seat on D-pad left."},
laststanding={out="ghost",
why="Three lives spent is the earliest anybody goes out here and the "
.."round can run for minutes after it. The fists are off for a "
.."ghost in both directions, so the only thing they can still do "
.."is be there among them."},
drumroll={out="ghost",
why="They are off the log and set down under it, and the log is the "
.."whole of what there is to look at. A ghost cannot be shoved back "
.."onto it and cannot shove anybody off it, so walking about "
.."underneath is the best seat in the level and costs the round "
.."nothing."},
line={out="ghost",
why="Moving on red is the one mistake this round punishes, and under "
.."the option that puts you out it costs the whole of it. A body "
.."that can walk back down the course is the difference between "
.."being out and being gone."},
manhunt={out="none",
why="The Runner being tagged is the ending and a death is only a "
.."respawn. A Hunter is never out, and a hunt whose Runner leaves "
.."is abandoned rather than survived."},
turncoat={out="watch",
why="The dead watch and talk to each other: a dead line is hidden "
.."on every living screen, and the mode keeps the decision about "
.."what the dead may see."},
plunge={out="none",
why="Nobody is put out: a touch costs the time back to the shaft's top."},
skyrally={out="none",
why="Nobody is put out: a bump costs speed, never a ring."},
skytumble={out="none",
why="Nobody is put out: a fall costs the time back to the last gate."},
downhill={out="none",
why="Nobody is put out: a bail costs a combo and the board is back "
.."under the rider at once, so points are the only thing anybody can lose."},
shellrace={out="watch",
why="In a normal race nobody is put out: a hit costs speed and coins and "
.."a fall is a Lakitu back onto the road. With Race type set to "
.."knockout the last places go out at each checkpoint and spectate "
.."the leader - never a ghost on the road among the riders still in."},

wallrush={out="ghost",
why="Out on one wall while the rest still run the same walls: "
.."watching from beside them is most of what is left."},
booksquirm={out="ghost",
why="You misread one square and the rest of them are still reading "
.."the same rows. Watching somebody find the cell that caught you "
.."is most of what is left of the round, and it is better watched "
.."from beside them than from a camera."},
spots={out="ghost",
why="One circle fewer every round, so the last four are quick and "
.."the first player out waits through all of them. A ghost cannot "
.."stand in a circle or crowd one, which is the whole of what "
.."would have to be true for a body to matter here."},
sumo={out="ghost",
why="Shoved out of the ring, and a ghost cannot shove or be shoved - "
.."the ghost pair is what `resolve_player_collision` refuses. So "
.."the ring is safe from them and they get to stand at the edge of "
.."it, which is where anybody knocked out of a bout wants to be."},
horde={out="ghost",
why="A player who bled out watches a team-mate as a ghost and is "
.."back in at the start of the next wave."},

balloonbrawl={out="ghost",
why="Under last one floating an empty chain is out and the round "
.."goes on for minutes. A ghost has no chain to pop and pops none, "
.."so the platforms are the best seat; under points nobody is out."},
orbfeast={out="none",
why="Nobody is out: a swallowed orb is back, small, two and a half "
.."seconds later."},
coilclash={out="none",
why="Nobody is out: a coil that ran into another is back, short, "
.."three seconds later."},
patchwork={out="none",
why="Nobody is out: an unpicked patch is back, small, three seconds "
.."later."},
teeter={out="none",
why="Nobody is out: a tower out of lives stands still, and its "
.."builders watch the others from their clouds."},
swarmblaster={out="ghost",
why="A player out of lives watches the stand as a ghost and is back "
.."in with one life when the next wave starts."},
neonwake={out="ghost",
why="A crashed rider's body standing in the arena would be a thing "
.."nobody can hit and everybody rides through. A ghost watches the "
.."trails close in, which is the best seat in this round."},
bumperballs={out="ghost",
why="In the sea, and the round above the water goes on for minutes. "
.."A ghost cannot push or be pushed - the ghost pair is what "
.."`resolve_player_collision` refuses - so the island is safe from "
.."them and they get to walk the shore they were knocked off, "
.."which is the best seat there is on a round about an edge."},
bombxing={out="ghost",
why="A chaser picks the nearest player still up, so a body left "
.."standing would draw nothing and shelter nobody. A ghost watches "
.."the rest dodge."},
blizzard={out="ghost",
why="A hit player is out of the throwers' picks at once, and a body "
.."standing about would be a decoy the snowballs never aim at - "
.."the round writes interactions to none anyway. A ghost watches "
.."the rest dodge."},
bombsaway={out="ghost",
why="The island never narrows, so being out here lasts the longest "
.."of the four. Nothing a body could do from the water reaches the "
.."people still on the island - the round writes interactions to "
.."none anyway - and watching the shelling from under it is a "
.."better view of this round than a camera above it."},
deflect={out="ghost",
why="Taken by the flame, and it carries on after whoever is left. "
.."A ghost is never chosen and cannot stand between the flame and "
.."anybody, so walking the arena costs the round nothing and is "
.."the closest seat there is to the next parry."},
chompfever={out="ghost",
why="Touched the Chomp or stepped off, and the platform carries on "
.."narrowing for whoever is left. A ghost cannot be charged at and "
.."cannot stand in the way of a charge, so walking the lava "
.."underneath costs the round nothing and is where the whole of it "
.."is visible at once."},
lavaleave={out="ghost",
why="Off the rock, and the fireballs go on splitting above it for as "
.."long as anybody is still up there. A ghost is not something a "
.."fireball can be steered into and is not something anybody can "
.."be steered into, which is the whole of what being out has to "
.."mean in a round where the hazard is the only thing moving."},

hotrope={out="ghost",
why="Missed the jump, and the rope goes on turning for whoever is "
.."left. A ghost is not something a rope can be steered into and "
.."is not something anybody can be steered into, which is the "
.."whole of what being out has to mean in a round where one "
.."hazard reaches everybody in turn."},

blast={out="ghost",
why="Found the live detonator, and the row goes round without you "
.."for as many cycles as there are players left - which is most of "
.."the match for the first one out. There is nothing a ghost "
.."cannot do here that a body could, because the round is a press "
.."rather than a place, so the body is purely the way back into "
.."the lobby while it finishes."},
camohunt={out="watch",
why="Only under the stop that puts a found block out at all: a found "
.."block knows where the others are, and a body that can walk is a "
.."body a seeker can follow. What a found hider keeps is the "
.."hunt's, as in Prop Hunt."},
prophunt={out="watch",
why="Only under the stop that puts a found prop out at all, and the "
.."framework guarantees no body for it: a prop that has been found "
.."and can still walk is a walk to wherever the next one is "
.."standing, with a seeker only having to follow. This round is "
.."made of information, so what a found hider keeps is left to the "
.."hunt that dealt the roles."},

hideballoon={out="none",
why="Nobody is ever eliminated - finding balloons is the whole "
.."round, for everybody, the whole time."},
sardines={out="none",
why="Being found is joining the tin, not leaving the round - you "
.."keep your body and wait it out, silently, still part of it. "
.."The only player the round ever calls done is the clock's "
.."own loser, and the round ends there rather than benching "
.."them."},
}

function modes.when_out(key)
if key==nil then
local mode=modes.current()
if mode==nil then return nil end
key=mode.key
end
if type(key)~="string"then return nil end
return modes.WHEN_OUT[key]
end

function modes.ghosts(key)
local row=modes.when_out(key)
return row~=nil and row.out=="ghost"
end

local ghosting=false

function modes.ghosting()
return ghosting
end

function modes.forget_ghost()
ghosting=false
end

function modes.settle_ghost()
local want=modes.state()==modes.ACTIVE
and modes.is_out(0)
and modes.ghosts()
if want then
ghosting=true
modes.set_ghost(true)
elseif ghosting then
ghosting=false
modes.set_ghost(false)
end
end

function modes.speedrun_stop_row(panel)
local run=OF.speedrun
if not(OF.util.asks(run,"state")and OF.util.asks(run,"stop"))then return nil end
if run.state()==run.OFF then return nil end

local built=panel.gated_row("end_round",
OF.lang.t("Stop the speedrun"),255,140,90,
function()
run.stop(false,0)
panel.close()
end)
if OF.util.asks(panel,"with_tone")then built=panel.with_tone(built,"danger")end
return panel.with_help(built,"ends the speedrun only - a game mode round keeps going")
end

function modes.build_page(panel)
local rows={}

local wantModes=false

local foreign=OF.util.asks(OF.romhack,"rounds_refused")and OF.romhack.rounds_refused()or nil
if foreign~=nil then table.insert(rows,panel.label_row(foreign))end

if modes.is_open()then
local mode=modes.current()

local runningRow=panel.label_row(OF.lang.fill("Running: @",
OF.lang.t(mode and mode.name or"a round")))
if modes.is_waiting()then
runningRow=panel.label_row(OF.lang.fill("@ - @",
OF.lang.t(mode and mode.name or"a round"),modes.lobby_line(mode)))
end
if OF.util.asks(panel,"with_pulse")then
runningRow=panel.with_pulse(runningRow,true)
end
table.insert(rows,runningRow)

if modes.is_waiting()then
local join=modes.lobby_join_row(panel)
if join~=nil then table.insert(rows,join)end
end

local late=OF.util.asks(OF.outseat,"join_running_row")and OF.outseat.join_running_row(panel)or nil
if late~=nil then table.insert(rows,late)end

local out=OF.util.asks(OF.outseat,"leave_round_row")and OF.outseat.leave_round_row(panel)or nil
if out~=nil then table.insert(rows,out)end
table.insert(rows,panel.with_help(panel.gated_row("end_round",
OF.lang.t("Stop the round"),255,140,90,
function()

if not OF.util.report(modes.stop(false,0))then return end
panel.close()
end),
"ends it now - the lobby is handed back everything the round borrowed"))
local speedStop=modes.speedrun_stop_row(panel)
if speedStop~=nil then table.insert(rows,speedStop)end

local who=OF.util.asks(OF.whoplays,"list_door")and OF.whoplays.list_door(panel)
if who then table.insert(rows,who)end
else

if OF.util.asks(OF.rounds,"is_running")and OF.rounds.is_running()then
local who=OF.util.asks(OF.whoplays,"list_door")and OF.whoplays.list_door(panel)
if who then table.insert(rows,who)end
end
local speedStop=modes.speedrun_stop_row(panel)
if speedStop~=nil then table.insert(rows,speedStop)end
wantModes=true
end

if OF.util.asks(OF.rounds,"build_page")then
local queued=OF.util.asks(OF.rounds,"count")and OF.rounds.count()or 0
local queueRuns=OF.util.asks(OF.rounds,"is_running")
and OF.rounds.is_running()or false

local queueRow=panel.with_tone(panel.as_door(panel.gated_row("speedrun",

(queueRuns and OF.util.asks(OF.playlist,"always_on")and OF.playlist.always_on())
and OF.lang.t("Round queue: around the clock")
or queueRuns
and OF.lang.fill("Round queue: running, @ to go",queued)
or OF.lang.fill("Round queue (@ lined up)...",queued),
255,255,255,function()panel.go("queue")end)),"key")

if OF.util.asks(panel,"live")then
queueRow=panel.with_pulse(queueRow,
panel.live("queue","rotation","tournament"))
elseif queueRow~=nil and queueRuns then
queueRow.pulse=true
end
table.insert(rows,panel.with_help(queueRow,
"line up several rounds and the lobby plays them one after another"))
end

if OF.util.asks(OF.rounds,"card_row")then
table.insert(rows,OF.rounds.card_row(panel))
end

if wantModes then
table.insert(rows,panel.label_row(
OF.lang.t("Everybody joins unless they sat out.")))

for _,key in ipairs(OF.EXPECTED_MODES or{})do
if modes.BY_KEY[key]==nil then

local missing=panel.label_row(
OF.lang.fill("@ - did not load",key))
missing.walk=true
table.insert(rows,panel.with_help(missing,
"this build ships the mode and its file threw on the way in"))
end
end
end

if wantModes then

local inRoom=#modes.participants()

local sort=OF.util.asks(panel,"mode_sort")and panel.mode_sort()or"kind"
local sortRow=OF.util.asks(panel,"mode_sort_row")and panel.mode_sort_row()or nil
if sortRow~=nil then table.insert(rows,sortRow)end
local groups
if sort=="kind"then
groups=modes.grouped()
else
local list,lead=modes.sorted(sort)
groups={{modes=list,lead=lead}}
end
for _,group in ipairs(groups)do

if group.name~=nil then
table.insert(rows,panel.with_help(
panel.header_row(OF.lang.t(group.name)),group.help))
end
for at,mode in ipairs(group.modes)do
local key=mode.key

if(group.lead or 0)>0 and at==group.lead+1 then
table.insert(rows,panel.label_row(OF.lang.t("Everything else, A-Z")))
end

local able,why=modes.can_start_here(mode,inRoom)

local row=panel.door_for_either("speedrun","mode_start",
OF.lang.t(mode.name).."...",
255,255,255,function()
panel.modeKey=key
panel.go("gamemode")
end)
local packWhy=OF.util.asks(OF.mappacks,"is_pack_reason")
and OF.mappacks.is_pack_reason(why)and why or nil
if packWhy~=nil and row.action~=nil then

row.r,row.g,row.b=150,150,150
row.packNeeds=packWhy
row=panel.with_right(row,packWhy)
elseif OF.perms.locked("m."..key)and row.action~=nil then

row.r,row.g,row.b=150,150,150
row.lockedBy="m."..key
row=panel.with_right(row,OF.lang.t("LOCKED"))
elseif not able then row=panel.with_right(row,short_reason(why))end
table.insert(rows,panel.with_help(row,mode.blurb))
end
end
end

table.insert(rows,panel.back_row())
return rows
end

modes.PACKET_PICKS="gmpicks"
modes.PICKS_EVERY=10
modes.PICKS_MAX=6
modes.PLACE_PICK="@"
do

local P={said={},walk=0,rev={},seen={}}

function P.word_ok(text)
return type(text)=="string"and text~=""and#text<=48
and string.match(text,"^[%w_%.%-]+$")~=nil
end

function modes.pack_picks(modeKey)
local parts={}
local opts=modes.optionChoice[modeKey]
if type(opts)=="table"then
local keys={}
for k in pairs(opts)do keys[#keys+1]=k end
table.sort(keys)
for _,k in ipairs(keys)do
local v=opts[k]
if P.word_ok(k)and P.word_ok(v)then parts[#parts+1]=k.."="..v end
end
end
local target=modes.targetChoice[modeKey]
if type(target)=="number"then
parts[#parts+1]="#="..tostring(math.floor(target))
end
local vote=OF.mapvote~=nil and type(OF.mapvote.wantVote)=="table"
and OF.mapvote.wantVote[modeKey]==true
if vote then parts[#parts+1]="!=1"end
return table.concat(parts,",")
end

function modes.unpack_picks(modeKey,text)
local mode=modes.BY_KEY[modeKey]
if mode==nil or type(text)~="string"then return false end
local opts,target,vote={},nil,false
for piece in string.gmatch(text,"[^,]+")do
local k,v=string.match(piece,"^([^=]+)=(.+)$")
if k=="#"then
target=tonumber(v)
elseif k=="!"then
vote=v=="1"
elseif k~=nil then
local option=modes.option_entry(mode,k)
if option~=nil then
for _,choice in ipairs(option.choices)do
if choice.key==v then opts[k]=v end
end
end
end
end
modes.optionChoice[modeKey]=next(opts)~=nil and opts or nil
if mode.target~=nil and target~=nil then
target=math.floor(target)
local low,high=mode.target.min or 1,mode.target.max or 999
if target>=low and target<=high then
modes.targetChoice[modeKey]=target
end
elseif mode.target~=nil then
modes.targetChoice[modeKey]=nil
end
if OF.mapvote~=nil and type(OF.mapvote.wantVote)=="table"then
OF.mapvote.wantVote[modeKey]=vote or nil
end
return true
end

function modes.pack_place()
if type(modes.arenaChoice)=="string"and P.word_ok(modes.arenaChoice)then
return"a"..modes.arenaChoice
end
local lv=modes.levelChoice
if type(lv)=="table"and type(lv.level)=="number"then
local text=string.format("l%.0f.%.0f.%.0f",lv.level,tonumber(lv.area)or 1,
tonumber(lv.act)or 1)
return text
end
return""
end

function modes.unpack_place(text,name)
if type(text)~="string"then return false end
if text==""then
modes.arenaChoice,modes.levelChoice=nil,nil
return true
end
local key=string.match(text,"^a(.+)$")
if key~=nil then
if not P.word_ok(key)then return false end
if OF.util.asks(OF.arena,"find")and OF.arena.find(key)==nil then return false end
modes.arenaChoice,modes.levelChoice=key,nil
return true
end

local level,area,act=string.match(text,"^l(%-?%d+)%.(%d+)%.(%d+)%.?%d*$")
if level==nil then return false end
modes.set_level({level=tonumber(level),area=tonumber(area),act=tonumber(act),
name=(type(name)=="string"and name~="")and name or OF.lang.t("their pick")})
return true
end

function P.parse(text)
local t={}
for piece in string.gmatch(text or"","[^,]+")do
local k,v=string.match(piece,"^([^=]+)=(.*)$")
if k~=nil then t[k]=v end
end
return t
end

function P.delta(was,now)
local a,b,parts=P.parse(was),P.parse(now),{}
for k,v in pairs(b)do
if a[k]~=v then parts[#parts+1]=k.."="..v end
end
for k in pairs(a)do
if b[k]==nil then parts[#parts+1]=k.."="end
end
table.sort(parts)
return table.concat(parts,",")
end

function P.merge(text,delta)
local t=P.parse(text)
for k,v in pairs(P.parse(delta))do
if v==""then t[k]=nil else t[k]=v end
end
local parts={}
for k,v in pairs(t)do parts[#parts+1]=k.."="..v end
table.sort(parts)
return table.concat(parts,",")
end

function P.send(key,text,name)
local packet={ofp=modes.PACKET_PICKS,m=key,p=text~=""and text or"-"}
if type(name)=="string"and name~=""then packet.nm=string.sub(name,1,64)end
if OF.util.is_host()then
P.rev[key]=(P.rev[key]or 0)+1
packet.v=P.rev[key]
return OF.groups.send("VOTE",packet)>=0
end
if key~=modes.PLACE_PICK then
local delta=P.delta(P.said[key]or"",text)
if delta==""then return true end
packet.p,packet.d=delta,1
end
return OF.util.send_to_host(packet)
end

function P.current(key)
if key==modes.PLACE_PICK then return modes.pack_place()end
if modes.optionChoice[key]==nil and modes.targetChoice[key]==nil
and(OF.mapvote==nil or type(OF.mapvote.wantVote)~="table"
or OF.mapvote.wantVote[key]==nil)then
return""
end
return modes.pack_picks(key)
end

function P.may_say(key)
if OF.util.is_host()then return true end
if not OF.util.asks(OF.perms,"can")then return false end

return OF.perms.can_set_up()
end

function modes.picks_frame(force)
P.walk=P.walk+1
if not force and P.walk%modes.PICKS_EVERY~=0 then return 0 end
local sent=0
local list=modes.LIST
for i=0,#list do
local key=i==0 and modes.PLACE_PICK or list[i].key
local now=P.current(key)
if now~=(P.said[key]or"")then
if not P.may_say(key)then
P.said[key]=now
elseif sent<modes.PICKS_MAX then
local name=key==modes.PLACE_PICK and modes.levelChoice~=nil
and modes.levelChoice.name or nil
P.send(key,now,name)
P.said[key]=now
sent=sent+1
end
end
end
return sent
end

function modes.picks_forget_said()
P.said={}
end

function P.apply(data)
local key,text=data.m,data.p
if text=="-"then text=""end
if key==modes.PLACE_PICK then return modes.unpack_place(text,data.nm)end
if data.d==1 then text=P.merge(P.current(key),text)end
return modes.unpack_picks(key,text)
end

function P.answer(data)
local key=data.m
local rev=data.v
if type(rev)=="number"then
if P.seen[key]~=nil and rev<=P.seen[key]then return false end
P.seen[key]=rev
end
local now=P.current(key)
local unsaid=now~=(P.said[key]or"")
if key==modes.PLACE_PICK then
if unsaid then
P.said[key]=data.p=="-"and""or data.p
return true
end
local ok=P.apply(data)
if ok then P.said[key]=P.current(key)end
return ok
end
local mine=unsaid and P.delta(P.said[key]or"",now)or nil
local ok=P.apply(data)
if not ok then return false end
P.said[key]=P.current(key)
if mine~=nil then modes.unpack_picks(key,P.merge(P.said[key],mine))end
return true
end

function modes.receive_picks(data)
if type(data)~="table"then return false end
if OF.util.is_host()then
local asker=OF.util.asked_by(data)
if asker==nil then return false end

if not OF.perms.can_set_up(asker)then
return false
end
return P.apply(data)
end
if not OF.util.from_host(data)then return false end
return P.answer(data)
end
end

hook_event(HOOK_ON_PLAYER_CONNECTED,function()
if OF.util.is_host()then modes.picks_forget_said()end
end)

do
OF.packet_kind(modes.PACKET_RELAY,{fields={g="gi?",x="finite",y="finite",
z="finite",yaw="int?",a="int?",v="finite?"}},
function(data)modes.relay_receive(data,OF.util.asked_by(data))end)
OF.packet_kind(modes.PACKET_HIT,{round=true,fields={g="gi",v="gi"}},
modes.receive_hit_claim)
OF.packet_kind(modes.PACKET_STREAM,{round=true,fields={k="str",n="int",s="int?"}},
modes.stream_receive)
OF.packet_kind(modes.PACKET_TAG,{round=true,fields={a="gi",v="gi"}},
function(data)modes.receive_tag(data,OF.util.asked_by(data))end)
OF.packet_kind(modes.PACKET_CLAIM,{round=true,fields={g="gi?",w="str",n="int?"}},
function(data)modes.receive_claim(data,OF.util.asked_by(data))end)
OF.packet_kind(modes.PACKET_CLAIM_ACK,{fields={n="int"}},modes.receive_claim_ack)
OF.packet_kind(modes.PACKET_PICKS,{fields={m="str",p="str",nm="str?",
d="int?",v="int?"}},
modes.receive_picks)
end

local function on_packet_receive(data)
if data==nil then return end

if data.ofp==OF.util.PACKET_RAIN then
if OF.util.from_host(data)then OF.util.receive_rain(data)end
return
end

if data.ofp==modes.PACKET_LEAD_RUN then
modes.receive_lead_run(data)
return
end
if data.ofp==modes.PACKET_LEAD_HAND then
modes.receive_lead_hand(data)
return
end
if data.ofp==modes.PACKET_LEAD_SAYS then
modes.receive_lead_says(data,OF.util.asked_by(data))
return
end
if data.ofp~=modes.PACKET_ASK then return end
if not OF.util.is_host()then return end

local asker,askerGlobal=OF.util.asked_by(data)
if asker==nil then return end

local wanted=data.go=="stop"and"end_round"or(data.go=="start"and"mode_start"or"speedrun")
if OF.perms.tier(asker)<OF.perms.required(wanted,asker)then
OF.notify.send_to(askerGlobal,"Your rank cannot do that.","bad",5)
return
end

if data.go=="stop"then
if not modes.stop(false,asker)then
OF.notify.send_to(askerGlobal,"Nothing running.","warn",4)
end
return
end
if data.go~="start"then return end
if type(data.key)~="string"then return end

local function whole(n,optional)
if n==nil then return optional==true end
return type(n)=="number"and OF.finite(n)and n==math.floor(n)and math.abs(n)<65536
end
if type(data.arena)=="string"then
if OF.util.asks(OF.arena,"find")and OF.arena.find(data.arena)==nil then return end
modes.arenaChoice=data.arena
modes.levelChoice=nil
elseif data.lvl~=nil then
if not(whole(data.lvl)and whole(data.ar,true)and whole(data.act,true))then return end
modes.set_level({level=data.lvl,area=data.ar,act=data.act,
name=OF.lang.t("their pick")})
end

local ok,reason=modes.start(data.key,nil,asker)
if not ok then
OF.notify.send_to(askerGlobal,reason or"That would not start.","bad",5)
return
end
end

hook_event(HOOK_ON_PACKET_RECEIVE,on_packet_receive)

hook_chat_command("nonstop",
"- one mode all night: the Round queue with that mode and start over",function()
OF.util.chat(OF.lang.t("Use the Round queue: put one mode in and pick start over."))
return true
end)

modes.ISO=modes.ISO or{rows={},order={},held=nil,inside=false,
pending=0,pendingEdge=false,faults=0,settles=0,edges=0}

function modes.isolate(name,row)
if type(name)~="string"or type(row)~="table"then return false end
local iso=modes.ISO
if iso.rows[name]==nil then iso.order[#iso.order+1]=name end
iso.rows[name]=row
return true
end

local function iso_each(field,...)
local iso=modes.ISO
local out={}
for _,name in ipairs(iso.order)do
local row=iso.rows[name]
local fn=row~=nil and row[field]or nil
if type(fn)=="function"then
local ok,answer=pcall(fn,...)
if ok then
out[name]=answer
else
iso.faults=iso.faults+1
iso.lastFault=name.."."..field..": "..tostring(answer)
end
end
end
return out
end

local function iso_give(held,why)
local iso=modes.ISO
for _,name in ipairs(iso.order)do
local row=iso.rows[name]
if row~=nil and type(row.give)=="function"then
local ok,err=pcall(row.give,held[name],why)
if not ok then
iso.faults=iso.faults+1
iso.lastFault=name..".give: "..tostring(err)
end
end
end
end

function modes.iso_enter()
local iso=modes.ISO
iso.held=iso_each("take")
iso_each("clear")
iso.edges=iso.edges+1
return true
end

function modes.iso_leave(why)
local iso=modes.ISO
local held=iso.held or{}
iso.held=nil
iso_give(held,why or"edge")
modes.iso_settle(true)
iso.edges=iso.edges+1
return true
end

function modes.iso_settle(edge)
local said=iso_each("settle",edge==true)
modes.ISO.settles=modes.ISO.settles+1
for _,moved in pairs(said)do
if moved then return true end
end
return false
end

function modes.iso_inside()
if OF.groups.plays(0)then return true end

local G=OF.groups
if G~=nil and type(G.mine)=="function"then
if G.mine()~=G.FREE then return true end
if type(G.returning)=="function"and G.returning()then return true end
end
return false
end

function modes.iso_frame()
local iso=modes.ISO
local now=modes.iso_inside()
if now~=iso.inside then
iso.inside=now
if now then modes.iso_enter()else modes.iso_leave("edge")end
return true
end

if now then iso_each("hold")end
if iso.pending>0 then
iso.pending=iso.pending-1
if iso.pending==0 and not now then
modes.iso_settle(iso.pendingEdge)
iso.pendingEdge=false
end
end
return false
end

function modes.iso_settle_soon(frames,edge)
local iso=modes.ISO
iso.pending=math.max(1,math.floor(tonumber(frames)or 1))
iso.pendingEdge=iso.pendingEdge or edge==true
return true
end

function modes.reset_after_rounds()
if modes.iso_inside()then return false end
return modes.iso_settle(true)
end

function modes.eyes_wanted()
local mods=OF.modifiers

local P=OF.pause
local own=P~=nil and P.viewWanted
if mods==nil or mods.setting==nil then return own==true end
if type(mods.level)=="function"and mods.level("view")>0 then
return mods.setting("view","eyes",false)==true
end
if own~=nil then return own==true end
return mods.setting("view","eyes",false)==true
end

do
local function eyes_on()
return gFirstPersonCamera~=nil and gFirstPersonCamera.enabled==true
end

local function set_eyes(on)
return OF.util.optional("set_first_person_enabled",nil,on==true)
end

modes.isolate("eyes",{

take=function()
local mods,replay=OF.modifiers,OF.replay
local foreign=eyes_on()
and(mods==nil or mods.eyesHeld==nil)
and(replay==nil or replay.fpsHeld==nil)
modes.ISO.foreignEyes=foreign
return{fp=eyes_on(),foreign=foreign}
end,
give=function(snap)
if snap~=nil and snap.foreign==true and not eyes_on()then set_eyes(true)end
end,
settle=function()
if modes.iso_inside()then return end
local want=modes.eyes_wanted()
local replay=OF.replay

if replay~=nil and replay.fpsHeld~=nil then
if not want then replay.fpsHeld=nil return true end
return false
end
if want then return false end
if modes.ISO.foreignEyes==true then return false end
local mods=OF.modifiers
local moved=mods~=nil and mods.eyesHeld~=nil
if mods~=nil then mods.eyesHeld=nil end
if eyes_on()then set_eyes(false)moved=true end
return moved
end,
})
end

modes.isolate("music",{
clear=function()
local music=OF.music
if music==nil then return end
if music.hush~=nil then music.hush(false)end
if music.refresh~=nil then music.refresh()end
if music.apply_volume_now~=nil then music.apply_volume_now()end
end,
settle=function(edge)
local music=OF.music
if music==nil then return end
local moved=false
if not modes.iso_inside()and music.hush~=nil then moved=music.hush(false)end
if edge and music.refresh~=nil then music.refresh()end
if edge and music.apply_volume_now~=nil then music.apply_volume_now()end
return moved
end,
})

modes.isolate("light",{
clear=function()
local mods=OF.modifiers
if mods~=nil and mods.settle_lighting~=nil then mods.settle_lighting(true)end
end,
settle=function(edge)
local mods=OF.modifiers
if mods~=nil and mods.settle_lighting~=nil then return mods.settle_lighting(edge)end
return false
end,
})

function modes.round_hud_holders()

local out={[modes.PODIUM_HOLDER or"ending"]=true,bank=true,manhunt=true,coinrush=true}
local replay=OF.replay
if replay~=nil and replay.HUD_HOLDER~=nil
and(replay.playing==nil or replay.playing()==nil)then
out[replay.HUD_HOLDER]=true
end
return out
end

modes.HUD_CORE={}
for _,name in ipairs({"HUD_DISPLAY_FLAG_LIVES","HUD_DISPLAY_FLAG_STAR_COUNT",
"HUD_DISPLAY_FLAG_CAMERA_AND_POWER"})do
local value=_G[name]
if type(value)=="number"then modes.HUD_CORE[#modes.HUD_CORE+1]=value end
end

function modes.hud_settle(edge)
if modes.iso_inside()then return 0 end
local util=OF.util
local moved=0
if modes.state()==modes.OFF and type(util.hudHeldBy)=="table"then

for who in pairs(modes.round_hud_holders())do
if type(util.hud_release)=="function"then moved=moved+util.hud_release(who)end
end
end
local mods=OF.modifiers
if mods~=nil and mods.settle_hud~=nil then mods.settle_hud()end
if not edge or HUD_DISPLAY_FLAGS==nil then return moved end
local m=gMarioStates[0]
if m==nil or util.action_group(m.action)==util.action_group(ACT_GROUP_CUTSCENE)then
return moved
end
local flags=util.optional("hud_get_value",nil,HUD_DISPLAY_FLAGS)
if type(flags)~="number"then return moved end
local out=flags
for _,bit in ipairs(modes.HUD_CORE)do
local holders=util.hudHeldBy~=nil and util.hudHeldBy[bit]or nil
if(holders==nil or next(holders)==nil)and not util.has_flag(out,bit)then
out=out+bit
end
end
if out~=flags then
util.optional("hud_set_value",nil,HUD_DISPLAY_FLAGS,out)
moved=moved+1
end
return moved
end

modes.isolate("hud",{settle=function(edge)return modes.hud_settle(edge)>0 end})

modes.isolate("triple",{
take=function()
local m=gMarioStates[0]
return{v=m~=nil and m.specialTripleJump or 0}
end,
hold=function()
local m=gMarioStates[0]
if m~=nil and m.specialTripleJump~=nil and m.specialTripleJump~=0 then
OF.powerups.set_triple_byte(m,0)
end
end,
give=function(snap)
local m=gMarioStates[0]
if m~=nil and snap~=nil and(tonumber(snap.v)or 0)~=0 then
OF.powerups.set_triple_byte(m,snap.v)
end
end,
})

modes.isolate("world",{
settle=function(edge)
if not edge or modes.iso_inside()then return end
local rules,mods=OF.rules,OF.modifiers
if rules~=nil and rules.apply~=nil then rules.apply()end
if mods~=nil and mods.sync_world~=nil then mods.sync_world()end
end,
})

function modes.own_tag_step()
local T=OF.tags
return T~=nil and type(T.own_forced)=="function"and T.own_forced()==true
end

function modes.lobby_list_step()
if not OF.util.is_host()or not modes.is_waiting()then return false end
local G=OF.groups
if G==nil or not OF.util.asks(G,"enter")then return false end
local players=modes.participants()
if#players==0 then return false end
if not G.has_list(G.MODE)then
G.enter(G.MODE,players)
return true
end
local moved=false
for _,entry in ipairs(players)do
local li=entry.localIndex
if li~=nil and G.of(li)==G.FREE and not G.is_busy(li)then
G.admit(li,G.MODE,G.PLAY)
moved=true
end
end
return moved
end

function modes.sides_board_wanted(mode)
if mode==nil or mode.ownSideBoard==true then return false end
return OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()==true
end

do
local function no_board(_,y)return y end
function modes.mode_hud(mode)
if mode==nil or mode.hud==nil then return end
if not modes.sides_board_wanted(mode)then
mode.hud()
return
end
local real=OF.util.board
OF.util.board=no_board
local ok,err=pcall(mode.hud)
OF.util.board=real
if not ok then error(err,0)end
end
end

function modes.own_tags_hud()
local mode=modes.current()
if mode==nil or modes.contract_value(mode,"nameTag")~="own"then return end
local draw=modes.contract_value(mode,"nameTagDraw")
if type(draw)~="function"then return end
for i=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[i]
if np~=nil and np.connected and OF.util.asks(OF.groups,"same_world")and OF.groups.same_world(i)then pcall(draw,i)end
end
end

hook_event(HOOK_ON_MODS_LOADED,function()
if OF.util.asks(OF.groups,"on")then OF.groups.on("left",modes.player_left)end
end)

hook_event(HOOK_UPDATE,function()
if(get_global_timer()or 0)%5==0 then modes.lobby_list_step()end
end)

modes.LAVA_THROWS=4
modes.LAVA_STAND_FRAMES=45
modes.LAVA_LIFT=200
local lava={throws=0,stood=0,thrown=false,safe=nil,health=nil}
local BOWSER_ARENAS={}
local function bowser_arena(level)
if next(BOWSER_ARENAS)==nil then
for _,l in ipairs({LEVEL_BOWSER_1,LEVEL_BOWSER_2,LEVEL_BOWSER_3})do
if l~=nil then BOWSER_ARENAS[l]=true end
end
end
return level~=nil and BOWSER_ARENAS[level]==true
end
local function burning(floor)
return floor~=nil and SURFACE_BURNING~=nil and floor.type==SURFACE_BURNING
end

local lavaSafeKept={}
function modes.forget_lava()
lava.throws,lava.stood,lava.thrown,lava.safe,lava.health=0,0,false,nil,nil
end
local function lava_live()
if modes.state()~=modes.ACTIVE then return false end
return OF.util.asks(OF.groups,"plays")and OF.groups.plays(0)==true
end

function modes.spares_life()
if OF.util.asks(modes,"is_ghost")and modes.is_ghost()==true then return true end
local opening=OF.util.asks(modes,"opening")and modes.opening()or nil
if opening==nil then return false end
if opening.safe==true then return true end
return opening.grace==true and OF.util.asks(modes,"in_grace")and modes.in_grace()==true
end
function modes.lava_loop_level(level)
return LEVEL_BOWSER_2~=nil and level==LEVEL_BOWSER_2
end
function modes.lava_spot(m)
local np=gNetworkPlayers[0]
local level=np~=nil and np.currLevelNum or nil
local info=m~=nil and m.spawnInfo or nil
local start=info~=nil and info.startPos or nil
local spawn=nil
if start~=nil and type(start.x)=="number"then spawn={x=start.x,y=start.y,z=start.z}end
if bowser_arena(level)and spawn~=nil then return spawn end
if np~=nil and OF.util.asks(modes,"return_spot")then
local spot=modes.return_spot(level)
if spot~=nil and(spot.area==nil or spot.area==np.currAreaIndex)and type(spot.x)=="number"then
return spot
end
end
local safe=lava.safe
if safe~=nil and np~=nil and safe.level==level and safe.area==np.currAreaIndex then return safe end
return spawn
end
function modes.lift_out_of_lava(m)
local spot=modes.lava_spot(m)
lava.throws,lava.stood,lava.thrown,lava.health=0,0,false,nil
if spot==nil then return false end
if not OF.util.place_player(0,spot.x,spot.y+modes.LAVA_LIFT,spot.z)then return false end
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.hurtCounter=0
if ACT_FREEFALL~=nil then set_mario_action(m,ACT_FREEFALL,0)end
return true
end
function modes.lava_step(m)
if m==nil or m.playerIndex~=0 or m.pos==nil then return false end
if not lava_live()then
if lava.throws~=0 or lava.stood~=0 or lava.safe~=nil then modes.forget_lava()end
return false
end
local np=gNetworkPlayers[0]
local airborne=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x00000800)
local onFloor=not airborne and m.floor~=nil and(m.pos.y-(m.floorHeight or m.pos.y))<10
if onFloor and not burning(m.floor)then
lava.throws,lava.stood,lava.health=0,0,nil
if np~=nil then

local safe=lava.safe or lavaSafeKept
safe.level,safe.area,safe.x,safe.y,safe.z=np.currLevelNum,np.currAreaIndex,m.pos.x,m.pos.y,m.pos.z
lava.safe=safe
end
end
local firework=OF.powerups~=nil and OF.powerups.FIREWORK_ARG~=nil
and(m.actionArg or 0)==OF.powerups.FIREWORK_ARG
local thrown=ACT_LAVA_BOOST~=nil and m.action==ACT_LAVA_BOOST and not firework
local held=false
if thrown and not lava.thrown then
lava.throws=lava.throws+1
local health=m.health or 0
held=lava.health~=nil and health>=lava.health
lava.health=health
end
lava.thrown=thrown
local metal=MARIO_METAL_CAP~=nil and OF.util.has_flag(m.flags or 0,MARIO_METAL_CAP)
if onFloor and burning(m.floor)and not thrown and not metal then
lava.stood=lava.stood+1
else
lava.stood=0
end
local spared=lava.throws>=1 and modes.spares_life()
local ghost=lava.stood>=1 and OF.util.asks(modes,"is_ghost")and modes.is_ghost()==true
local level=np~=nil and np.currLevelNum or nil
if not modes.lava_loop_level(level)then return false end
if lava.throws>=modes.LAVA_THROWS or held or spared or ghost or lava.stood>=modes.LAVA_STAND_FRAMES then
return modes.lift_out_of_lava(m)
end
return false
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)
if m==nil or m.playerIndex~=0 then return end
modes.lava_step(m)
end,OF.LOCAL_MARIO)

function modes.ready()
return true
end
