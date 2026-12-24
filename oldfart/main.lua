-- name: \\#FF0\\Old\\#FFF\\fart's Mod Menu \\#F80\\v2.0.0
-- description: The ultimate host control mod menu for insanely fun, janky or challenging lobbies\n\n\\#8C9EFF\\Join our Discord: \\#FFF\\discord.gg/tpTCMPqgHT \\#DCDCDC\\(or type /dc)
-- incompatible: cheats nametags
-- pausable: true
OF=OF or{}

OF.GUARDED_LIBS={"math","string","table","utf8","coroutine"}
function OF.guard_libs(env,shared)
local copied=0
for _,name in ipairs(OF.GUARDED_LIBS)do
local lib=shared[name]
if type(lib)=="table"and(rawget(env,name)==nil or rawget(env,name)==lib)then
local own={}
for key,value in pairs(lib)do own[key]=value end
rawset(env,name,own)
copied=copied+1
end
end
return copied
end
if not OF.libsGuarded then
OF.libsGuarded=true
OF.guard_libs(_ENV,_G)
end

OF.shadowed=OF.shadowed or{}

OF.bound=OF.bound or{}
function OF.bind(name,fallback)
local fn=OF.shadowed[name]or _G[name]
if type(fn)~="function"then
OF.util=OF.util or{}
OF.util.missing=OF.util.missing or{}
OF.util.missing[name]=true
fn=function()return fallback end
OF.bound[name]=false
return fn
end
OF.bound[name]=fn
return fn
end

local fileKnown={}
function OF.file_known(path)
return type(path)=="string"and fileKnown[(path:gsub("\\","/"))]==true
end

local PACKED=""
if PACKED~=""and type(mod_file_exists)=="function"and type(get_mod_files)=="function"then
local folded,list={},{}
for geo in PACKED:gmatch("%S+")do
folded["actors/"..geo..".bin"]=true
fileKnown["actors/"..geo..".bin"]=true
list[#list+1]="actors/"..geo..".bin"
end
local loading=type(get_active_mod)=="function"and get_active_mod()or nil
local ours=loading~=nil and loading.relativePath or nil
local exists,files=mod_file_exists,get_mod_files
OF.shadowed.mod_file_exists=function(path)
if type(path)=="string"and folded[(path:gsub("\\","/"))]then return true end
return exists(path)
end
OF.shadowed.get_mod_files=function(mod,sub)
local got=(sub==nil)and files(mod)or files(mod,sub)
if type(got)=="table"and mod~=nil and ours~=nil and mod.relativePath==ours then
local s=type(sub)=="string"and(sub:gsub("\\","/"))or""
if s==""or s=="actors"or s=="actors/"then
for _,path in ipairs(list)do got[#got+1]=path end
end
end
return got
end
mod_file_exists,get_mod_files=OF.shadowed.mod_file_exists,OF.shadowed.get_mod_files
end

OF.OWN_ACTIONS=OF.OWN_ACTIONS or{}

OF.act=OF.act or{}
do
local A=OF.act
local LOW=0xFFFFFFFF
local INDEX=ACT_INDEX_MASK or 0x3F
local GROUP=ACT_GROUP_MASK or 0x1C0
local CUSTOM=ACT_FLAG_CUSTOM_ACTION or(1<<30)
A.SYNC_KEY="ofAct"
A.subs=A.subs or{}
A.byE=A.byE or{}
A.sharedE=A.sharedE or{}
A.used=A.used or{}
A.indexes=A.indexes or{}
A.full=A.full or{}
A.cur,A.prevK,A.pending=A.cur or{},A.prevK or{},A.pending or{}
A.committed=A.committed or{}
A.published=A.published or 0
A.hookedE=A.hookedE or{}
A.unresolved=A.unresolved or 0
A.calls=A.calls or{}
A.start=A.start or{}
A.former=A.former or{}
A.cls=A.cls or{}

local function say(text)
if type(log_to_console)=="function"then pcall(log_to_console,text)else print(text)end
end

local engine_allocate=allocate_mario_action
local function take(flags)
if type(flags)~="number"then return nil end
flags=math.tointeger(flags)or flags
local group=flags&GROUP
local base=((flags&LOW)&~INDEX)|CUSTOM
local held=A.indexes[group]
if held==nil then held={};A.indexes[group]=held end
for _,index in ipairs(held)do
if not A.used[base|index]then
A.used[base|index]=true
return base|index
end
end
if A.full[group]or type(engine_allocate)~="function"then return nil end
local ok,id=pcall(engine_allocate,flags)
if ok and type(id)=="number"and id~=0 and A.start[group]==nil then A.start[group]=id&INDEX end
if not ok or type(id)~="number"or id==0 then
A.full[group]=true
say("Oldfart: action group "..tostring(group>>6)
.." is full (every mod in the room shares its 64 ids); the moves of this mod that need a new id there are off")
return nil
end
held[#held+1]=id&INDEX
local word=base|(id&INDEX)
A.used[word]=true
return word
end

local AIRBORNE=ACT_GROUP_AIRBORNE or 0x080
local function former_class(group,n)
if group~=AIRBORNE or A.start[group]==nil then return 0 end
local index=A.start[group]+n
if index>=32 then return 2 end
if index>=24 then return 1 end
return 0
end
local function count(flags)
local group=flags&GROUP
local n=A.calls[group]or 0
A.calls[group]=n+1
return group,n
end
function A.allow_interact(m,_,kind)
if m==nil or m.action==nil then return nil end
local c=A.cls[m.action]
if c==nil then return nil end
if INTERACT_HOOT~=nil and kind==INTERACT_HOOT then return false end
if INTERACT_POLE~=nil and kind==INTERACT_POLE and c==2 then return false end
return nil
end
if type(hook_event)=="function"and HOOK_ALLOW_INTERACT~=nil then
hook_event(HOOK_ALLOW_INTERACT,function(m,o,kind)
return A.allow_interact(m,o,kind)
end)
end

function A.exclusive(flags)
if type(flags)~="number"then return nil end
flags=math.tointeger(flags)or flags
local group,n=count(flags)
local word=take(flags)
if word~=nil then
OF.OWN_ACTIONS[word]=true
local c=former_class(group,n)
if c>0 then A.cls[word]=c end
if group==AIRBORNE and A.start[group]~=nil then A.former[word]=A.start[group]+n end
end
return word
end

function A.shared(flags)
if type(flags)~="number"then return nil end
flags=math.tointeger(flags)or flags
local base=((flags&LOW)&~INDEX)|CUSTOM
local group,n=count(flags)

local key=base|(former_class(group,n)<<33)
local word=A.sharedE[key]
if word==nil then
word=take(flags)
if word==nil then return nil end

key=base|(former_class(group,n)<<33)
if A.sharedE[key]~=nil then
A.used[word]=nil
word=A.sharedE[key]
else
A.sharedE[key]=word
A.byE[word]={}
OF.OWN_ACTIONS[word]=true
local c=former_class(group,n)
if c>0 then A.cls[word]=c end
end
end
local k=#A.subs+1
local id=word|(k<<32)
A.subs[k]={E=word,V=id}
local list=A.byE[word]
list[#list+1]=k
OF.OWN_ACTIONS[id]=true
if group==AIRBORNE and A.start[group]~=nil then A.former[id]=A.start[group]+n end
return id
end

function A.engine(id)
if type(id)~="number"or id<=LOW then return id end
return id&LOW
end
local function sub_of(id)
if type(id)~="number"or id<=LOW then return nil end
local k=id>>32
if A.subs[k]~=nil then return k end
return nil
end
A.sub_of=sub_of

local function row_sub(i)
local rows=gPlayerSyncTable
local row=rows~=nil and rows[i]or nil
local k=row~=nil and row[A.SYNC_KEY]or nil
if type(k)~="number"then return nil end
return math.tointeger(k)
end

function A.resolve(i,word)
local list=A.byE[word]
if list==nil then return nil end
if#list==1 then return list[1]end
if i~=0 then
local k=row_sub(i)
if k~=nil and A.subs[k]~=nil and A.subs[k].E==word then return k end
end
local k=A.cur[i or 0]
if k~=nil and A.subs[k].E==word then return k end
return nil
end

function A.of(m)
if m==nil then return nil end
local a=m.action
if a==nil or A.byE[a]==nil then return a end
local k=A.resolve(m.playerIndex or 0,a)
if k==nil then return a end
return A.subs[k].V
end
function A.prev(m)
if m==nil then return nil end
local a=m.prevAction
if a==nil then return nil end
local list=A.byE[a]
if list==nil then return a end
if#list==1 then return A.subs[list[1]].V end
local k=A.prevK[m.playerIndex or 0]
if k~=nil and A.subs[k].E==a then return A.subs[k].V end
return a
end

function A.is(m,id)
return id~=nil and m~=nil and A.of(m)==id
end

function A.incoming(m,word)
if type(word)~="number"or A.byE[word]==nil then return word end
local i=m~=nil and m.playerIndex or 0
local pend=A.pending[i]
local k=pend~=nil and pend[word]or nil
if k==nil then
local list=A.byE[word]
if#list==1 then k=list[1]end
end
if k==nil then return word end
return A.subs[k].V
end

local function outgoing(m,id)
local k=sub_of(id)
if k==nil then return id end
local i=m~=nil and m.playerIndex or 0
local pend=A.pending[i]
if pend==nil then pend={};A.pending[i]=pend end
pend[A.subs[k].E]=k
return A.subs[k].E
end
A.outgoing=outgoing

local function publish(k)
if k==A.published then return end
local was=A.published
A.published=k
local util=OF.util
if util~=nil and type(util.publish_row)=="function"then

if util.publish_row(0,A.SYNC_KEY,k)==false then A.published=was end
elseif gPlayerSyncTable~=nil and gPlayerSyncTable[0]~=nil then
gPlayerSyncTable[0][A.SYNC_KEY]=k
end
end

function A.commit(m)
if m==nil then return end
local i=m.playerIndex or 0
local a=m.action
local pend=A.pending[i]
A.pending[i]=nil
local old=A.cur[i]
local k=nil
local list=A.byE[a]
if list~=nil then
k=pend~=nil and pend[a]or nil
if k==nil then
if#list==1 then k=list[1]
elseif old~=nil and A.subs[old].E==a then k=old end
end
end
A.prevK[i]=old
A.cur[i]=k
A.committed[i]=true
if i==0 then publish(k or 0)end
end
if type(hook_event)=="function"and HOOK_ON_SET_MARIO_ACTION~=nil then
hook_event(HOOK_ON_SET_MARIO_ACTION,function(m)
A.commit(m)
end)
end

local FALLBACK={
[ACT_GROUP_STATIONARY or 0x000]=ACT_IDLE,
[ACT_GROUP_MOVING or 0x040]=ACT_WALKING,
[ACT_GROUP_AIRBORNE or 0x080]=ACT_FREEFALL,
[ACT_GROUP_AUTOMATIC or 0x140]=ACT_FREEFALL,
[ACT_GROUP_OBJECT or 0x180]=ACT_IDLE,
}
function A.dispatch(word)
local function run(slot,m)
local a=m.action
local k
if math.type(a)=="integer"and a>LOW then k=sub_of(a)
else k=A.resolve(m.playerIndex or 0,word)end
if k==nil then
if slot~="every_frame"then return-1 end
A.unresolved=A.unresolved+1
if(m.playerIndex or 0)==0 then
local back=FALLBACK[word&GROUP]
if back~=nil then return set_mario_action(m,back,0)end
end
return false
end
local hooks=A.subs[k].hooks
local fn=hooks~=nil and hooks[slot]or nil
if fn==nil then return-1 end
return fn(m)
end
return{
every_frame=function(m)return run("every_frame",m)end,
gravity=function(m)return run("gravity",m)end,
}
end

local SETTERS={"set_mario_action","drop_and_set_mario_action","hurt_and_set_mario_action",
"set_jumping_action"}
for _,name in ipairs(SETTERS)do
local engine=_ENV[name]
if type(engine)=="function"then
local fn=function(m,action,...)
if action==nil then return 0 end
if m==nil then return engine(m,action,...)end
local i=m.playerIndex or 0
local was=m.action
A.committed[i]=false
local answer=engine(m,outgoing(m,action),...)

local pend=A.pending[i]
if not A.committed[i]and(pend~=nil or A.cur[i]~=nil)
and(m.action~=was or(pend~=nil and pend[m.action]~=nil))then
A.commit(m)
end
A.pending[i]=nil
return answer
end
_ENV[name]=fn
OF.shadowed[name]=fn
end
end

local STEPS={"common_air_action_step","common_air_knockback_step","common_landing_action",
"common_slide_action","common_slide_action_with_jump","check_common_landing_cancels",
"landing_step","stopping_step","begin_walking_action","check_fall_damage",
"check_fall_damage_or_get_stuck","quicksand_jump_land_action","set_triple_jump_action",
"slide_bonk","stomach_slide_action","animated_stationary_ground_step",
"check_common_hold_idle_cancels","mario_push_off_steep_floor"}
for _,name in ipairs(STEPS)do
local engine=_ENV[name]
if type(engine)=="function"then
local fn=function(m,...)
local any=false
for n=1,select("#",...)do
local v=select(n,...)
if math.type(v)=="integer"and v>LOW then any=true;break end
end
if not any then return engine(m,...)end
local args=table.pack(...)
local lua=false
for n=1,args.n do
local v=args[n]
if math.type(v)=="integer"and v>LOW then args[n]=outgoing(m,v);lua=true end
end
if not lua then return engine(m,...)end
local i=m~=nil and m.playerIndex or 0
local was=m~=nil and m.action or nil
A.committed[i]=false
local r1,r2=engine(m,table.unpack(args,1,args.n))
if m~=nil and not A.committed[i]and A.pending[i]~=nil
and(m.action~=was or A.pending[i][m.action]~=nil)then
A.commit(m)
end
A.pending[i]=nil
return r1,r2
end
_ENV[name]=fn
OF.shadowed[name]=fn
end
end

OF.shadowed.allocate_mario_action=A.exclusive
OF.shadowed.allocate_shared_action=A.shared
if type(allocate_mario_action)=="function"then allocate_mario_action=A.exclusive end
end

OF.MODEL_IDS=OF.MODEL_IDS or{}
OF.MODEL_ORDER=OF.MODEL_ORDER or{}
function OF.model_registry_names(paths)
local names,seen={},{}
for _,path in ipairs(paths or{})do
local p=type(path)=="string"and path:gsub("\\","/")or""
local name=p:match("^actors/([^/]+)%.bin$")
if name~=nil and not seen[name]then
seen[name]=true
names[#names+1]=name
end
end

table.sort(names,function(a,b)
local n=math.min(#a,#b)
for i=1,n do
local x,y=a:byte(i),b:byte(i)
if x~=y then return x<y end
end
return#a<#b
end)
return names
end
function OF.register_models_now(getId,paths)
local names=OF.model_registry_names(paths)
local ids,order={},{}
for _,name in ipairs(names)do
local id=getId(name)
ids[name]=id
order[#order+1]=name
end
OF.MODEL_IDS,OF.MODEL_ORDER=ids,order
return#order
end

local PACK_OWNED="of_ac130_geo@assets of_ac130_parked_geo@assets of_ac130_prop_geo@assets of_au_actuator_geo@assets of_au_actuator_on_geo@assets of_au_belt_geo@assets of_au_belt_on_geo@assets of_au_blade_disc_geo@assets of_au_blade_geo@assets of_au_booster_geo@assets of_au_booster_on_geo@assets of_au_button_cap_geo@assets of_au_button_geo@assets of_au_chip_and_geo@assets of_au_chip_and_on_geo@assets of_au_chip_compare_geo@assets of_au_chip_compare_on_geo@assets of_au_chip_counter_geo@assets of_au_chip_counter_on_geo@assets of_au_chip_delay_geo@assets of_au_chip_delay_on_geo@assets of_au_chip_latch_geo@assets of_au_chip_latch_on_geo@assets of_au_chip_not_geo@assets of_au_chip_not_on_geo@assets of_au_chip_or_geo@assets of_au_chip_or_on_geo@assets of_au_chip_pulse_geo@assets of_au_chip_pulse_on_geo@assets of_au_chip_toggle_geo@assets of_au_chip_toggle_on_geo@assets of_au_chip_window_geo@assets of_au_chip_window_on_geo@assets of_au_chip_xor_geo@assets of_au_chip_xor_on_geo@assets of_au_clock_geo@assets of_au_clock_hand_geo@assets of_au_crank_geo@assets of_au_crank_handle_geo@assets of_au_dart_bolt_geo@assets of_au_dart_geo@assets of_au_dart_on_geo@assets of_au_daylight_geo@assets of_au_daylight_on_geo@assets of_au_dispense_geo@assets of_au_fence_geo@assets of_au_fence_on_geo@assets of_au_gate_geo@assets of_au_gate_leaf_geo@assets of_au_lamp_geo@assets of_au_lamp_on_geo@assets of_au_lever_arm_geo@assets of_au_lever_geo@assets of_au_onoff_geo@assets of_au_onoff_on_geo@assets of_au_piston_geo@assets of_au_piston_head_geo@assets of_au_piston_rod_geo@assets of_au_plate2_geo@assets of_au_plate2_on_geo@assets of_au_plate_geo@assets of_au_plate_on_geo@assets of_au_power_geo@assets of_au_power_on_geo@assets of_au_receiver_geo@assets of_au_receiver_on_geo@assets of_au_sender_geo@assets of_au_sender_on_geo@assets of_au_sensor_geo@assets of_au_sensor_on_geo@assets of_au_sticky_head_geo@assets of_au_tone_geo@assets of_au_tone_on_geo@assets of_au_trip_geo@assets of_au_trip_on_geo@assets of_ba_beacon_amber_geo@assets of_ba_beacon_red_geo@assets of_ba_carousel_geo@assets of_ba_leaf_geo@assets of_ball_beach_geo@assets of_ball_bt0_geo@assets of_ball_bt_blue1_geo@assets of_ball_bt_blue2_geo@assets of_ball_bt_blue3_geo@assets of_ball_bt_red1_geo@assets of_ball_bt_red2_geo@assets of_ball_bt_red3_geo@assets of_ball_dodge_geo@assets of_ball_football_geo@assets of_ball_geo@assets of_ball_rim_geo@assets of_balloon_blue_geo@assets of_balloon_brown_geo@assets of_balloon_cyan_geo@assets of_balloon_geo@assets of_balloon_green_geo@assets of_balloon_orange_geo@assets of_balloon_pink_geo@assets of_balloon_purple_geo@assets of_balloon_white_geo@assets of_balloon_yellow_geo@assets of_bb_string_geo@assets of_blk_acacialog_geo@assets of_blk_adobe_geo@assets of_blk_adobebrick_geo@assets of_blk_adobewhite_geo@assets of_blk_adobeworn_geo@assets of_blk_arrowtile_geo@assets of_blk_ash_geo@assets of_blk_bamboolog_geo@assets of_blk_bannerblue_geo@assets of_blk_bannergreen_geo@assets of_blk_bannerred_geo@assets of_blk_banneryellow_geo@assets of_blk_barkacacia_geo@assets of_blk_barkbamboo_geo@assets of_blk_barkbirch_geo@assets of_blk_barkcherry_geo@assets of_blk_barkdark_geo@assets of_blk_barkghost_geo@assets of_blk_barkjungle_geo@assets of_blk_barkmangrove_geo@assets of_blk_barkmystic_geo@assets of_blk_barkoak_geo@assets of_blk_barkpine_geo@assets of_blk_barnaclerock_geo@assets of_blk_barrelside_geo@assets of_blk_barreltop_geo@assets of_blk_basaltbrick_geo@assets of_blk_basaltcolumns_geo@assets of_blk_basaltrough_geo@assets of_blk_basalttop_geo@assets of_blk_beamacacia_geo@assets of_blk_beambamboo_geo@assets of_blk_beambirch_geo@assets of_blk_beamcherry_geo@assets of_blk_beamdark_geo@assets of_blk_beamghost_geo@assets of_blk_beamjungle_geo@assets of_blk_beammangrove_geo@assets of_blk_beammystic_geo@assets of_blk_beamoak_geo@assets of_blk_beampale_geo@assets of_blk_birchlog_geo@assets of_blk_bounce_geo@assets of_blk_brasspipes_geo@assets of_blk_brbasket_geo@assets of_blk_brbasketyellow_geo@assets of_blk_brbrown_geo@assets of_blk_brbrownsmall_geo@assets of_blk_brclinker_geo@assets of_blk_brclinkersmall_geo@assets of_blk_brdark_geo@assets of_blk_brdarkcracked_geo@assets of_blk_brdarkcrackedsmall_geo@assets of_blk_brdarksmall_geo@assets of_blk_brickdarkgrey_geo@assets of_blk_brickenchanted_geo@assets of_blk_bricklightgrey_geo@assets of_blk_brickpyramid_geo@assets of_blk_brickscorched_geo@assets of_blk_brickscorchedsmall_geo@assets of_blk_bricktwocolored_geo@assets of_blk_brredcracked_geo@assets of_blk_brredcrackedsmall_geo@assets of_blk_brreddark_geo@assets of_blk_brreddarksmall_geo@assets of_blk_brredlight_geo@assets of_blk_brredlightsmall_geo@assets of_blk_brredmossy_geo@assets of_blk_brredmossysmall_geo@assets of_blk_brredsmall_geo@assets of_blk_brredworn_geo@assets of_blk_brredwornsmall_geo@assets of_blk_brsoldier_geo@assets of_blk_brstack_geo@assets of_blk_brstacksmall_geo@assets of_blk_brwhitesmall_geo@assets of_blk_bryellow_geo@assets of_blk_bryellowsmall_geo@assets of_blk_bryellowworn_geo@assets of_blk_bryellowwornsmall_geo@assets of_blk_canvasblue_geo@assets of_blk_canvasstripe_geo@assets of_blk_carpet_geo@assets of_blk_carpetblue_geo@assets of_blk_carpetgreen_geo@assets of_blk_carpetpurple_geo@assets of_blk_castleblue_geo@assets of_blk_castledark_geo@assets of_blk_castlegrey_geo@assets of_blk_castlelight_geo@assets of_blk_castlemossy_geo@assets of_blk_castlesand_geo@assets of_blk_castleworn_geo@assets of_blk_checkerrw_geo@assets of_blk_cherrylog_geo@assets of_blk_clothblue_geo@assets of_blk_clothgreen_geo@assets of_blk_clothpurple_geo@assets of_blk_clothred_geo@assets of_blk_clothyellow_geo@assets of_blk_cobble_geo@assets of_blk_cobblemossy_geo@assets of_blk_cobblewarm_geo@assets of_blk_cobbleworn_geo@assets of_blk_copperpatina_geo@assets of_blk_copperplate_geo@assets of_blk_crate_geo@assets of_blk_cratedark_geo@assets of_blk_crateslat_geo@assets of_blk_crumble_geo@assets of_blk_crystalamethyst_geo@assets of_blk_crystalblue_geo@assets of_blk_crystalrose_geo@assets of_blk_curbgranite_geo@assets of_blk_curbgrass_geo@assets of_blk_cutband_geo@assets of_blk_cutdark_geo@assets of_blk_cutfluted_geo@assets of_blk_cutlight_geo@assets of_blk_cutpanel_geo@assets of_blk_darklog_geo@assets of_blk_darkplanks_geo@assets of_blk_diamondplate_geo@assets of_blk_dirt_geo@assets of_blk_dirtdark_geo@assets of_blk_dirtpebbly_geo@assets of_blk_dirtred_geo@assets of_blk_doorarched_geo@assets of_blk_doorarchedtop_geo@assets of_blk_doordouble_geo@assets of_blk_doordoubletop_geo@assets of_blk_doorplank_geo@assets of_blk_doorplanktop_geo@assets of_blk_doorstudded_geo@assets of_blk_doorstuddedtop_geo@assets of_blk_fern_geo@assets of_blk_ferndark_geo@assets of_blk_flagcracked_geo@assets of_blk_flagmossy_geo@assets of_blk_flagslate_geo@assets of_blk_flagstone_geo@assets of_blk_flowersblue_geo@assets of_blk_flowersorange_geo@assets of_blk_flowerspink_geo@assets of_blk_flowerspurple_geo@assets of_blk_flowersred_geo@assets of_blk_flowerswhite_geo@assets of_blk_flowersyellow_geo@assets of_blk_frostedrock_geo@assets of_blk_ghostlog_geo@assets of_blk_glassblock_geo@assets of_blk_glassbreak_geo@assets of_blk_glowamber_geo@assets of_blk_glowblue_geo@assets of_blk_glowgreen_geo@assets of_blk_glowpink_geo@assets of_blk_goldplate_geo@assets of_blk_grass_geo@assets of_blk_grassblock_geo@assets of_blk_grasscliffcube_geo@assets of_blk_grassclover_geo@assets of_blk_grassdry_geo@assets of_blk_grassdrycube_geo@assets of_blk_grassflowers_geo@assets of_blk_grasslush_geo@assets of_blk_grasslushcube_geo@assets of_blk_grassteal_geo@assets of_blk_gravel_geo@assets of_blk_gravelbrown_geo@assets of_blk_gravelgrass_geo@assets of_blk_gravelred_geo@assets of_blk_gravelwhite_geo@assets of_blk_greenplanks_geo@assets of_blk_greystone_geo@assets of_blk_hatchedwood_geo@assets of_blk_hazardstripes_geo@assets of_blk_hedge_geo@assets of_blk_hexpaving_geo@assets of_blk_ice_geo@assets of_blk_icebrick_geo@assets of_blk_icecracked_geo@assets of_blk_icedeep_geo@assets of_blk_icepacked_geo@assets of_blk_jelly_geo@assets of_blk_junglelog_geo@assets of_blk_lanterncool_geo@assets of_blk_lanternwarm_geo@assets of_blk_lava_geo@assets of_blk_leaves_geo@assets of_blk_leavesautumn_geo@assets of_blk_leavesdark_geo@assets of_blk_lightswitch_geo@assets of_blk_logacaciatop_geo@assets of_blk_logbambootop_geo@assets of_blk_logbirchtop_geo@assets of_blk_logcherrytop_geo@assets of_blk_logdarktop_geo@assets of_blk_logghosttop_geo@assets of_blk_logjungletop_geo@assets of_blk_logmangrovetop_geo@assets of_blk_logmystictop_geo@assets of_blk_logoaktop_geo@assets of_blk_logpinetop_geo@assets of_blk_logstripacaciatop_geo@assets of_blk_logstripbambootop_geo@assets of_blk_logstripbirchtop_geo@assets of_blk_logstripcherrytop_geo@assets of_blk_logstripdarktop_geo@assets of_blk_logstripghosttop_geo@assets of_blk_logstripjungletop_geo@assets of_blk_logstripmangrovetop_geo@assets of_blk_logstripmystictop_geo@assets of_blk_logstripoaktop_geo@assets of_blk_logstrippinetop_geo@assets of_blk_magmacrust_geo@assets of_blk_mangrovelog_geo@assets of_blk_marbleblack_geo@assets of_blk_marblegreen_geo@assets of_blk_marblegreencalm_geo@assets of_blk_marblerose_geo@assets of_blk_marblewhitecalm_geo@assets of_blk_mosaicteal_geo@assets of_blk_moss_geo@assets of_blk_mossbright_geo@assets of_blk_mosscube_geo@assets of_blk_mossyrock_geo@assets of_blk_mud_geo@assets of_blk_mudcracked_geo@assets of_blk_mushroomsbrown_geo@assets of_blk_mushroomsred_geo@assets of_blk_mysticlog_geo@assets of_blk_oaklog_geo@assets of_blk_obsidian_geo@assets of_blk_obsidianbrick_geo@assets of_blk_oreamethyst_geo@assets of_blk_oreemerald_geo@assets of_blk_oregold_geo@assets of_blk_oreruby_geo@assets of_blk_oresapphire_geo@assets of_blk_path_geo@assets of_blk_pathgrass_geo@assets of_blk_pathgravel_geo@assets of_blk_pathstepping_geo@assets of_blk_pinelog_geo@assets of_blk_plastercream_geo@assets of_blk_plasterochre_geo@assets of_blk_plasterpink_geo@assets of_blk_plastersage_geo@assets of_blk_plasterwhite_geo@assets of_blk_poolblue_geo@assets of_blk_poolwhite_geo@assets of_blk_quaystone_geo@assets of_blk_quilt_geo@assets of_blk_railiron_geo@assets of_blk_railwood_geo@assets of_blk_redbrick_geo@assets of_blk_rfbarrel_geo@assets of_blk_rfclay_geo@assets of_blk_rfclaydark_geo@assets of_blk_rfclaymossy_geo@assets of_blk_rfclayorange_geo@assets of_blk_rfcopper_geo@assets of_blk_rfcopperbright_geo@assets of_blk_rfglazedblue_geo@assets of_blk_rfglazedgreen_geo@assets of_blk_rfmetal_geo@assets of_blk_rfpalm_geo@assets of_blk_rfpalmdry_geo@assets of_blk_rfpantile_geo@assets of_blk_rfshingle_geo@assets of_blk_rfshingleblack_geo@assets of_blk_rfshingleblue_geo@assets of_blk_rfshinglegreen_geo@assets of_blk_rfshinglegrey_geo@assets of_blk_rfshinglehoney_geo@assets of_blk_rfshinglepurple_geo@assets of_blk_rfshinglered_geo@assets of_blk_rfslate_geo@assets of_blk_rfslatedark_geo@assets of_blk_rfslatefish_geo@assets of_blk_rfslategreen_geo@assets of_blk_rfslatepurple_geo@assets of_blk_rfslateworn_geo@assets of_blk_rfthatch_geo@assets of_blk_rfthatchdark_geo@assets of_blk_rfthatchreed_geo@assets of_blk_rftin_geo@assets of_blk_rfverdigris_geo@assets of_blk_rivetedplate_geo@assets of_blk_rockboulder_geo@assets of_blk_rockbrown_geo@assets of_blk_rockdark_geo@assets of_blk_rockgrey_geo@assets of_blk_rubber_geo@assets of_blk_rugstriped_geo@assets of_blk_runestone_geo@assets of_blk_rustplate_geo@assets of_blk_sand_geo@assets of_blk_sandblock_geo@assets of_blk_sanddirtcube_geo@assets of_blk_sanddune_geo@assets of_blk_sandstone_geo@assets of_blk_sandstonecarved_geo@assets of_blk_sandstonecut_geo@assets of_blk_sandstonelayered_geo@assets of_blk_sandstonered_geo@assets of_blk_sandwet_geo@assets of_blk_sandwhite_geo@assets of_blk_sbblue_geo@assets of_blk_sbdark_geo@assets of_blk_sbgrey_geo@assets of_blk_sbgreycracked_geo@assets of_blk_sbgreymossy_geo@assets of_blk_sbgreyworn_geo@assets of_blk_sblarge_geo@assets of_blk_sbrustic_geo@assets of_blk_sbsmall_geo@assets of_blk_sbwarm_geo@assets of_blk_seawall_geo@assets of_blk_setts_geo@assets of_blk_shipplanks_geo@assets of_blk_shopgreen_geo@assets of_blk_shopred_geo@assets of_blk_shutgreen_geo@assets of_blk_shutred_geo@assets of_blk_signboard_geo@assets of_blk_signpainted_geo@assets of_blk_snowblock_geo@assets of_blk_snowbrick_geo@assets of_blk_snowcliffcube_geo@assets of_blk_snowdirty_geo@assets of_blk_snowfresh_geo@assets of_blk_snowpacked_geo@assets of_blk_snowridge_geo@assets of_blk_starpanel_geo@assets of_blk_steelcorrugated_geo@assets of_blk_steeldark_geo@assets of_blk_steelgrate_geo@assets of_blk_steelplate_geo@assets of_blk_steelvent_geo@assets of_blk_stone1_geo@assets of_blk_stone2_geo@assets of_blk_stripacacia_geo@assets of_blk_stripacacialog_geo@assets of_blk_stripbamboo_geo@assets of_blk_stripbamboolog_geo@assets of_blk_stripbirch_geo@assets of_blk_stripbirchlog_geo@assets of_blk_stripcherry_geo@assets of_blk_stripcherrylog_geo@assets of_blk_stripdark_geo@assets of_blk_stripdarklog_geo@assets of_blk_stripesrw_geo@assets of_blk_stripghost_geo@assets of_blk_stripghostlog_geo@assets of_blk_stripjungle_geo@assets of_blk_stripjunglelog_geo@assets of_blk_stripmangrove_geo@assets of_blk_stripmangrovelog_geo@assets of_blk_stripmystic_geo@assets of_blk_stripmysticlog_geo@assets of_blk_stripoak_geo@assets of_blk_stripoaklog_geo@assets of_blk_strippine_geo@assets of_blk_strippinelog_geo@assets of_blk_studdedsteel_geo@assets of_blk_target_geo@assets of_blk_teamblue_geo@assets of_blk_teamgreen_geo@assets of_blk_teamred_geo@assets of_blk_teamyellow_geo@assets of_blk_terracottasmall_geo@assets of_blk_tile1_geo@assets of_blk_tile2_geo@assets of_blk_tileglazedblue_geo@assets of_blk_tileglazedgreen_geo@assets of_blk_timberbrace_geo@assets of_blk_timbercross_geo@assets of_blk_timbergrid_geo@assets of_blk_timberherring_geo@assets of_blk_volcanicred_geo@assets of_blk_watersurface_geo@assets of_blk_wdacacia_geo@assets of_blk_wdacaciadoor_geo@assets of_blk_wdacaciadoortop_geo@assets of_blk_wdbamboo_geo@assets of_blk_wdbamboodoor_geo@assets of_blk_wdbamboodoortop_geo@assets of_blk_wdbirch_geo@assets of_blk_wdbirchdoor_geo@assets of_blk_wdbirchdoortop_geo@assets of_blk_wdcherry_geo@assets of_blk_wdcherrydoor_geo@assets of_blk_wdcherrydoortop_geo@assets of_blk_wddarkdoor_geo@assets of_blk_wddarkdoortop_geo@assets of_blk_wddeck_geo@assets of_blk_wddrift_geo@assets of_blk_wdghost_geo@assets of_blk_wdghostdoor_geo@assets of_blk_wdghostdoortop_geo@assets of_blk_wdjungle_geo@assets of_blk_wdjungledoor_geo@assets of_blk_wdjungledoortop_geo@assets of_blk_wdmangrove_geo@assets of_blk_wdmangrovedoor_geo@assets of_blk_wdmangrovedoortop_geo@assets of_blk_wdmystic_geo@assets of_blk_wdmysticdoor_geo@assets of_blk_wdmysticdoortop_geo@assets of_blk_wdoak_geo@assets of_blk_wdoakdoor_geo@assets of_blk_wdoakdoortop_geo@assets of_blk_wdoaklight_geo@assets of_blk_wdoakworn_geo@assets of_blk_wdpanel_geo@assets of_blk_wdpaneldark_geo@assets of_blk_wdparquet_geo@assets of_blk_wdpinedoor_geo@assets of_blk_wdpinedoortop_geo@assets of_blk_wdvert_geo@assets of_blk_wdvertblue_geo@assets of_blk_wdvertred_geo@assets of_blk_wetalgae_geo@assets of_blk_wetstone_geo@assets of_blk_whitemarble_geo@assets of_blk_whitestonebrick_geo@assets of_blk_winarched_geo@assets of_blk_wincottage_geo@assets of_blk_winround_geo@assets of_blk_winshop_geo@assets of_blk_winshutter_geo@assets of_blk_winstone_geo@assets of_blk_woodenplank1_geo@assets of_blk_woodenplank2_geo@assets of_blk_wool_geo@assets of_boomerang_geo@assets of_boomerang_held_geo@assets of_bt_crack_blue_geo@assets of_bt_crack_red_geo@assets of_bt_tile_blue_geo@assets of_bt_tile_open_geo@assets of_bt_tile_red_geo@assets of_cab_bricks_geo@assets of_cab_duel_geo@assets of_cab_gleam_geo@assets of_cab_neon_geo@assets of_cab_prism_geo@assets of_cab_snake_geo@assets of_cab_volley_geo@assets of_cbx_luigi_geo@assets of_cbx_mario_geo@assets of_cbx_toad_geo@assets of_cbx_waluigi_geo@assets of_cbx_wario_geo@assets of_cg_aimarrow_geo@assets of_cg_aimdot_geo@assets of_cg_ball_0_geo@assets of_cg_ball_10_geo@assets of_cg_ball_11_geo@assets of_cg_ball_12_geo@assets of_cg_ball_13_geo@assets of_cg_ball_14_geo@assets of_cg_ball_15_geo@assets of_cg_ball_1_geo@assets of_cg_ball_2_geo@assets of_cg_ball_3_geo@assets of_cg_ball_4_geo@assets of_cg_ball_5_geo@assets of_cg_ball_6_geo@assets of_cg_ball_7_geo@assets of_cg_ball_8_geo@assets of_cg_ball_9_geo@assets of_cg_bball_geo@assets of_cg_cue_geo@assets of_cg_dot_geo@assets of_cg_ghost_geo@assets of_cg_lane_geo@assets of_cg_pin_geo@assets of_cg_pool_geo@assets of_cg_prizes_geo@assets of_ch_body_geo@assets of_ckflag_geo@assets of_cm_cable_geo@assets of_cm_claw_bridge_geo@assets of_cm_claw_bulbs_a_geo@assets of_cm_claw_bulbs_b_geo@assets of_cm_claw_carriage_geo@assets of_cm_claw_geo@assets of_cm_claw_hub_geo@assets of_cm_claw_prong_geo@assets of_cm_kick_ball_geo@assets of_cm_kick_blue_geo@assets of_cm_kick_geo@assets of_cm_kick_red_geo@assets of_cm_kick_rod_geo@assets of_cm_puck_bulbs_a_geo@assets of_cm_puck_bulbs_b_geo@assets of_cm_puck_geo@assets of_cm_puck_mallet2_geo@assets of_cm_puck_mallet_geo@assets of_cm_puck_puck_geo@assets of_cm_roll_ball_geo@assets of_cm_roll_bulbs_a_geo@assets of_cm_roll_bulbs_b_geo@assets of_cm_roll_geo@assets of_cp_chase_geo@core of_cp_disco_geo@core of_cp_doorframe_geo@core of_cp_doorleaf_geo@core of_cp_lane_geo@core of_cp_pad_geo@core of_cp_star_geo@core of_cr_card_b_geo@assets of_cr_card_back_geo@assets of_cr_card_f_geo@assets of_cr_card_m_geo@assets of_cr_card_s_geo@assets of_cr_card_x_geo@assets of_cr_stand_geo@assets of_cs_ball_geo@assets of_cs_board_geo@assets of_cs_dart_geo@assets of_cs_digit0_geo@assets of_cs_digit1_geo@assets of_cs_digit2_geo@assets of_cs_digit3_geo@assets of_cs_digit4_geo@assets of_cs_digit5_geo@assets of_cs_digit6_geo@assets of_cs_digit7_geo@assets of_cs_digit8_geo@assets of_cs_digit9_geo@assets of_cs_hoop_bulbs_a_geo@assets of_cs_hoop_bulbs_b_geo@assets of_cs_hoop_geo@assets of_cs_rim_geo@assets of_cs_sight_geo@assets of_ct_ball_geo@assets of_ct_bowl_geo@assets of_ct_button_geo@assets of_ct_card_10c_geo@assets of_ct_card_10c_t_geo@assets of_ct_card_10d_geo@assets of_ct_card_10d_t_geo@assets of_ct_card_10h_geo@assets of_ct_card_10h_t_geo@assets of_ct_card_10s_geo@assets of_ct_card_10s_t_geo@assets of_ct_card_2c_geo@assets of_ct_card_2c_t_geo@assets of_ct_card_2d_geo@assets of_ct_card_2d_t_geo@assets of_ct_card_2h_geo@assets of_ct_card_2h_t_geo@assets of_ct_card_2s_geo@assets of_ct_card_2s_t_geo@assets of_ct_card_3c_geo@assets of_ct_card_3c_t_geo@assets of_ct_card_3d_geo@assets of_ct_card_3d_t_geo@assets of_ct_card_3h_geo@assets of_ct_card_3h_t_geo@assets of_ct_card_3s_geo@assets of_ct_card_3s_t_geo@assets of_ct_card_4c_geo@assets of_ct_card_4c_t_geo@assets of_ct_card_4d_geo@assets of_ct_card_4d_t_geo@assets of_ct_card_4h_geo@assets of_ct_card_4h_t_geo@assets of_ct_card_4s_geo@assets of_ct_card_4s_t_geo@assets of_ct_card_5c_geo@assets of_ct_card_5c_t_geo@assets of_ct_card_5d_geo@assets of_ct_card_5d_t_geo@assets of_ct_card_5h_geo@assets of_ct_card_5h_t_geo@assets of_ct_card_5s_geo@assets of_ct_card_5s_t_geo@assets of_ct_card_6c_geo@assets of_ct_card_6c_t_geo@assets of_ct_card_6d_geo@assets of_ct_card_6d_t_geo@assets of_ct_card_6h_geo@assets of_ct_card_6h_t_geo@assets of_ct_card_6s_geo@assets of_ct_card_6s_t_geo@assets of_ct_card_7c_geo@assets of_ct_card_7c_t_geo@assets of_ct_card_7d_geo@assets of_ct_card_7d_t_geo@assets of_ct_card_7h_geo@assets of_ct_card_7h_t_geo@assets of_ct_card_7s_geo@assets of_ct_card_7s_t_geo@assets of_ct_card_8c_geo@assets of_ct_card_8c_t_geo@assets of_ct_card_8d_geo@assets of_ct_card_8d_t_geo@assets of_ct_card_8h_geo@assets of_ct_card_8h_t_geo@assets of_ct_card_8s_geo@assets of_ct_card_8s_t_geo@assets of_ct_card_9c_geo@assets of_ct_card_9c_t_geo@assets of_ct_card_9d_geo@assets of_ct_card_9d_t_geo@assets of_ct_card_9h_geo@assets of_ct_card_9h_t_geo@assets of_ct_card_9s_geo@assets of_ct_card_9s_t_geo@assets of_ct_card_ac_geo@assets of_ct_card_ac_t_geo@assets of_ct_card_ad_geo@assets of_ct_card_ad_t_geo@assets of_ct_card_ah_geo@assets of_ct_card_ah_t_geo@assets of_ct_card_as_geo@assets of_ct_card_as_t_geo@assets of_ct_card_back_geo@assets of_ct_card_back_t_geo@assets of_ct_card_jc_geo@assets of_ct_card_jc_t_geo@assets of_ct_card_jd_geo@assets of_ct_card_jd_t_geo@assets of_ct_card_jh_geo@assets of_ct_card_jh_t_geo@assets of_ct_card_jk1_geo@assets of_ct_card_jk1_t_geo@assets of_ct_card_js_geo@assets of_ct_card_js_t_geo@assets of_ct_card_kc_geo@assets of_ct_card_kc_t_geo@assets of_ct_card_kd_geo@assets of_ct_card_kd_t_geo@assets of_ct_card_kh_geo@assets of_ct_card_kh_t_geo@assets of_ct_card_ks_geo@assets of_ct_card_ks_t_geo@assets of_ct_card_qc_geo@assets of_ct_card_qc_t_geo@assets of_ct_card_qd_geo@assets of_ct_card_qd_t_geo@assets of_ct_card_qh_geo@assets of_ct_card_qh_t_geo@assets of_ct_card_qs_geo@assets of_ct_card_qs_t_geo@assets of_ct_chips_b_geo@assets of_ct_chips_r_geo@assets of_ct_coins_geo@assets of_ct_felt_geo@assets of_ct_lamp_g_geo@assets of_ct_lamp_r_geo@assets of_ct_lamp_y_geo@assets of_ct_qc_b0_geo@assets of_ct_qc_b1_geo@assets of_ct_qc_b2_geo@assets of_ct_qc_b3_geo@assets of_ct_qc_b4_geo@assets of_ct_qc_b5_geo@assets of_ct_qc_b6_geo@assets of_ct_qc_b7_geo@assets of_ct_qc_b8_geo@assets of_ct_qc_b9_geo@assets of_ct_qc_back_geo@assets of_ct_qc_bd_geo@assets of_ct_qc_br_geo@assets of_ct_qc_bs_geo@assets of_ct_qc_g0_geo@assets of_ct_qc_g1_geo@assets of_ct_qc_g2_geo@assets of_ct_qc_g3_geo@assets of_ct_qc_g4_geo@assets of_ct_qc_g5_geo@assets of_ct_qc_g6_geo@assets of_ct_qc_g7_geo@assets of_ct_qc_g8_geo@assets of_ct_qc_g9_geo@assets of_ct_qc_gd_geo@assets of_ct_qc_gr_geo@assets of_ct_qc_gs_geo@assets of_ct_qc_r0_geo@assets of_ct_qc_r1_geo@assets of_ct_qc_r2_geo@assets of_ct_qc_r3_geo@assets of_ct_qc_r4_geo@assets of_ct_qc_r5_geo@assets of_ct_qc_r6_geo@assets of_ct_qc_r7_geo@assets of_ct_qc_r8_geo@assets of_ct_qc_r9_geo@assets of_ct_qc_rd_geo@assets of_ct_qc_rr_geo@assets of_ct_qc_rs_geo@assets of_ct_qc_w4_geo@assets of_ct_qc_w_geo@assets of_ct_qc_y0_geo@assets of_ct_qc_y1_geo@assets of_ct_qc_y2_geo@assets of_ct_qc_y3_geo@assets of_ct_qc_y4_geo@assets of_ct_qc_y5_geo@assets of_ct_qc_y6_geo@assets of_ct_qc_y7_geo@assets of_ct_qc_y8_geo@assets of_ct_qc_y9_geo@assets of_ct_qc_yd_geo@assets of_ct_qc_yr_geo@assets of_ct_qc_ys_geo@assets of_ct_rg_b01_geo@assets of_ct_rg_b02_geo@assets of_ct_rg_b03_geo@assets of_ct_rg_b04_geo@assets of_ct_rg_b05_geo@assets of_ct_rg_b06_geo@assets of_ct_rg_b07_geo@assets of_ct_rg_b08_geo@assets of_ct_rg_b09_geo@assets of_ct_rg_b10_geo@assets of_ct_rg_b11_geo@assets of_ct_rg_b12_geo@assets of_ct_rg_back_geo@assets of_ct_rg_g01_geo@assets of_ct_rg_g02_geo@assets of_ct_rg_g03_geo@assets of_ct_rg_g04_geo@assets of_ct_rg_g05_geo@assets of_ct_rg_g06_geo@assets of_ct_rg_g07_geo@assets of_ct_rg_g08_geo@assets of_ct_rg_g09_geo@assets of_ct_rg_g10_geo@assets of_ct_rg_g11_geo@assets of_ct_rg_g12_geo@assets of_ct_rg_r01_geo@assets of_ct_rg_r02_geo@assets of_ct_rg_r03_geo@assets of_ct_rg_r04_geo@assets of_ct_rg_r05_geo@assets of_ct_rg_r06_geo@assets of_ct_rg_r07_geo@assets of_ct_rg_r08_geo@assets of_ct_rg_r09_geo@assets of_ct_rg_r10_geo@assets of_ct_rg_r11_geo@assets of_ct_rg_r12_geo@assets of_ct_rg_s_geo@assets of_ct_rg_w_geo@assets of_ct_rg_y01_geo@assets of_ct_rg_y02_geo@assets of_ct_rg_y03_geo@assets of_ct_rg_y04_geo@assets of_ct_rg_y05_geo@assets of_ct_rg_y06_geo@assets of_ct_rg_y07_geo@assets of_ct_rg_y08_geo@assets of_ct_rg_y09_geo@assets of_ct_rg_y10_geo@assets of_ct_rg_y11_geo@assets of_ct_rg_y12_geo@assets of_ct_ru_b1_geo@assets of_ct_ru_b2_geo@assets of_ct_ru_b3_geo@assets of_ct_ru_b4_geo@assets of_ct_ru_b5_geo@assets of_ct_ru_b6_geo@assets of_ct_ru_b7_geo@assets of_ct_ru_b8_geo@assets of_ct_ru_b9_geo@assets of_ct_ru_back_geo@assets of_ct_ru_benc_geo@assets of_ct_ru_bgift_geo@assets of_ct_ru_bounce_geo@assets of_ct_ru_bsnz_geo@assets of_ct_ru_bstir_geo@assets of_ct_ru_btrd_geo@assets of_ct_ru_even_geo@assets of_ct_ru_g1_geo@assets of_ct_ru_g2_geo@assets of_ct_ru_g3_geo@assets of_ct_ru_g4_geo@assets of_ct_ru_g5_geo@assets of_ct_ru_g6_geo@assets of_ct_ru_g7_geo@assets of_ct_ru_g8_geo@assets of_ct_ru_g9_geo@assets of_ct_ru_genc_geo@assets of_ct_ru_ggift_geo@assets of_ct_ru_gsnz_geo@assets of_ct_ru_gstir_geo@assets of_ct_ru_gtrd_geo@assets of_ct_ru_k1_geo@assets of_ct_ru_k2_geo@assets of_ct_ru_k3_geo@assets of_ct_ru_k4_geo@assets of_ct_ru_k5_geo@assets of_ct_ru_k6_geo@assets of_ct_ru_k7_geo@assets of_ct_ru_k8_geo@assets of_ct_ru_k9_geo@assets of_ct_ru_notso_geo@assets of_ct_ru_r1_geo@assets of_ct_ru_r2_geo@assets of_ct_ru_r3_geo@assets of_ct_ru_r4_geo@assets of_ct_ru_r5_geo@assets of_ct_ru_r6_geo@assets of_ct_ru_r7_geo@assets of_ct_ru_r8_geo@assets of_ct_ru_r9_geo@assets of_ct_ru_rasp_geo@assets of_ct_ru_renc_geo@assets of_ct_ru_rgift_geo@assets of_ct_ru_rsnz_geo@assets of_ct_ru_rstir_geo@assets of_ct_ru_rtrd_geo@assets of_ct_ru_star4_geo@assets of_ct_ru_star_geo@assets of_ct_ru_y1_geo@assets of_ct_ru_y2_geo@assets of_ct_ru_y3_geo@assets of_ct_ru_y4_geo@assets of_ct_ru_y5_geo@assets of_ct_ru_y6_geo@assets of_ct_ru_y7_geo@assets of_ct_ru_y8_geo@assets of_ct_ru_y9_geo@assets of_ct_ru_yenc_geo@assets of_ct_ru_ygift_geo@assets of_ct_ru_ysnz_geo@assets of_ct_ru_ystir_geo@assets of_ct_ru_ytrd_geo@assets of_ct_rv_back_geo@assets of_ct_rv_bazaar_geo@assets of_ct_rv_belt_geo@assets of_ct_rv_calm_geo@assets of_ct_rv_fresh_geo@assets of_ct_rv_handdown_geo@assets of_ct_rv_level_geo@assets of_ct_rv_lights_geo@assets of_ct_rv_look_geo@assets of_ct_rv_open_geo@assets of_ct_rv_pairs_geo@assets of_ct_rv_pass_geo@assets of_ct_rv_purge_geo@assets of_ct_rv_rummage_geo@assets of_ct_rv_share_geo@assets of_ct_rv_show_geo@assets of_ct_rv_snow_geo@assets of_ct_rv_swap_geo@assets of_ct_rv_triple_geo@assets of_ct_rv_whirl_geo@assets of_ct_rv_wrap_geo@assets of_ct_sf_back_geo@assets of_ct_sf_bomb_geo@assets of_ct_sf_dodge_geo@assets of_ct_sf_dud_geo@assets of_ct_sf_halt_geo@assets of_ct_sf_pass2_geo@assets of_ct_sf_peek_geo@assets of_ct_sf_scramble_geo@assets of_ct_sf_snip_geo@assets of_ct_sf_swipe_geo@assets of_ct_shoe_geo@assets of_ct_stool_geo@assets of_ct_tw_01_geo@assets of_ct_tw_02_geo@assets of_ct_tw_03_geo@assets of_ct_tw_04_geo@assets of_ct_tw_05_geo@assets of_ct_tw_06_geo@assets of_ct_tw_07_geo@assets of_ct_tw_08_geo@assets of_ct_tw_09_geo@assets of_ct_tw_10_geo@assets of_ct_tw_11_geo@assets of_ct_tw_12_geo@assets of_ct_tw_back_geo@assets of_ct_tw_wild_geo@assets of_ct_wheel_geo@assets of_dr_drum_geo@assets of_drift_blue_geo@assets of_drift_orange_geo@assets of_drift_pink_geo@assets of_fb_blue_geo@assets of_fb_blueg_geo@assets of_fb_brick_geo@assets of_fb_crack0_geo@assets of_fb_crack1_geo@assets of_fb_crack2_geo@assets of_fb_ghost_geo@assets of_fb_off_geo@assets of_fb_on_geo@assets of_fb_pow_geo@assets of_fb_psw_geo@assets of_fb_pswp_geo@assets of_fb_q_geo@assets of_fb_red_geo@assets of_fb_redg_geo@assets of_fb_ring_geo@assets of_fb_shard_geo@assets of_fb_used_geo@assets of_fc_door_geo@assets of_fc_doorframe_geo@assets of_fc_key_geo@assets of_fc_keycoin_geo@assets of_fc_lock_geo@assets of_fc_mark_coin_geo@assets of_fc_mark_red_geo@assets of_fc_mark_star_geo@assets of_fe_coin_geo@assets of_fe_drop_geo@assets of_fe_ice_geo@assets of_fe_iceshard_geo@assets of_fe_lava_geo@assets of_fe_oosb_in_geo@assets of_fe_oosb_out_geo@assets of_fe_oosr_in_geo@assets of_fe_oosr_out_geo@assets of_fe_sand_geo@assets of_fe_sanddeep_geo@assets of_fe_sandx_geo@assets of_fe_spike_geo@assets of_fe_steam_geo@assets of_fg_ball_geo@assets of_fg_barrel_geo@assets of_fg_cannon_geo@assets of_fg_cannonbase_geo@assets of_fg_claw_geo@assets of_fg_clawcable_geo@assets of_fg_clawmount_geo@assets of_fg_clawopen_geo@assets of_fg_clawshut_geo@assets of_fg_icebody_geo@assets of_fg_icemount_geo@assets of_fg_iceshard_geo@assets of_fg_icicle_geo@assets of_fg_timed_geo@assets of_fg_timedg_geo@assets of_fg_timedi_geo@assets of_fg_timedig_geo@assets of_fg_vine3_geo@assets of_fg_vine3b_geo@assets of_fg_vine5_geo@assets of_fg_vine5b_geo@assets of_fg_vine8_geo@assets of_fg_vine8b_geo@assets of_fg_vineroot_geo@assets of_fg_vinetip_geo@assets of_fh_anchor_geo@assets of_fh_blaster_geo@assets of_fh_bullet_geo@assets of_fh_bumper_geo@assets of_fh_firebar_geo@assets of_fh_flm10_0_geo@assets of_fh_flm10_1_geo@assets of_fh_flm12_0_geo@assets of_fh_flm12_1_geo@assets of_fh_flm3_0_geo@assets of_fh_flm3_1_geo@assets of_fh_flm4_0_geo@assets of_fh_flm4_1_geo@assets of_fh_flm5_0_geo@assets of_fh_flm5_1_geo@assets of_fh_flm6_0_geo@assets of_fh_flm6_1_geo@assets of_fh_flm8_0_geo@assets of_fh_flm8_1_geo@assets of_fh_pivot_geo@assets of_fh_saw_geo@assets of_fh_sawpost_geo@assets of_fh_sball3_geo@assets of_fh_sball4_geo@assets of_fh_sball5_geo@assets of_fh_sball6_geo@assets of_fh_spike_geo@assets of_fh_track10_geo@assets of_fh_track12_geo@assets of_fh_track2_geo@assets of_fh_track4_geo@assets of_fh_track6_geo@assets of_fh_track8_geo@assets of_fj_beata_geo@assets of_fj_beatag_geo@assets of_fj_beatb_geo@assets of_fj_beatbg_geo@assets of_fj_chunk_geo@assets of_fj_crumble1_geo@assets of_fj_crumble_geo@assets of_fj_note_geo@assets of_fj_notesup_geo@assets of_fj_oneway_geo@assets of_fj_onewayarr_geo@assets of_fj_onewayfl_geo@assets of_fj_onewayfla_geo@assets of_fj_semi3_geo@assets of_fj_semi5_geo@assets of_fj_semi7_geo@assets of_fj_semicloud_geo@assets of_fj_semigird_geo@assets of_fj_semileaf_geo@assets of_fj_spring_geo@assets of_fj_springc_geo@assets of_fj_springs_geo@assets of_flood_plane_geo@assets of_fm_bstand_geo@assets of_fm_bus_door_geo@assets of_fm_bus_geo@assets of_fm_bus_hazard_geo@assets of_fm_bus_wheel_geo@assets of_fm_cage_geo@assets of_fm_yoshi_saddle_geo@assets of_fm_yoshi_stirrup_geo@assets of_fm_yoshi_strap_geo@assets of_foe_beam_geo@assets of_foe_blade_geo@assets of_foe_bolt_geo@assets of_foe_cocoon_geo@assets of_foe_crack_geo@assets of_foe_dancer_geo@assets of_foe_dbranch_geo@assets of_foe_dgblossom_geo@assets of_foe_dgfar_geo@assets of_foe_dgfern_geo@assets of_foe_dgherbs_geo@assets of_foe_dglily_geo@assets of_foe_dglilyr_geo@assets of_foe_dglog_geo@assets of_foe_dgoak_geo@assets of_foe_dgpetals_geo@assets of_foe_dgrocks_geo@assets of_foe_dgrot_geo@assets of_foe_dgshrub_geo@assets of_foe_dgshrubr_geo@assets of_foe_dgwillow_geo@assets of_foe_dmark_geo@assets of_foe_dpetal_geo@assets of_foe_dpod_geo@assets of_foe_droots_geo@assets of_foe_dsapling_geo@assets of_foe_dthorn_geo@assets of_foe_dtree_geo@assets of_foe_dvinewall_geo@assets of_foe_dwave_geo@assets of_foe_dwhirl_geo@assets of_foe_dwreath_geo@assets of_foe_eggsac_geo@assets of_foe_fill_geo@assets of_foe_hzaura_geo@assets of_foe_hzlod_geo@assets of_foe_hzwarden_geo@assets of_foe_knight_geo@assets of_foe_mark_geo@assets of_foe_mech_geo@assets of_foe_mechrocket_geo@assets of_foe_orb_geo@assets of_foe_pillar_geo@assets of_foe_ringcorner_geo@assets of_foe_ringedge_geo@assets of_foe_ringline_geo@assets of_foe_ringwall_geo@assets of_foe_slash_geo@assets of_foe_spider_geo@assets of_foe_spike_geo@assets of_foe_veil_geo@assets of_foe_wave_geo@assets of_foe_webball_geo@assets of_foe_webline_geo@assets of_fp_cat_arm_geo@assets of_fp_cat_base_geo@assets of_fp_cat_frame_geo@assets of_fp_cat_whole_geo@assets of_fp_cpipe_bend_geo@assets of_fp_cpipe_geo@assets of_fp_cpipe_mouth_geo@assets of_fp_cpipe_straight_geo@assets of_fp_cpipe_upright_geo@assets of_fp_flip_blue2_geo@assets of_fp_flip_blue2_ghost_geo@assets of_fp_flip_blue_geo@assets of_fp_flip_blue_ghost_geo@assets of_fp_flip_red2_geo@assets of_fp_flip_red2_ghost_geo@assets of_fp_flip_red_geo@assets of_fp_flip_red_ghost_geo@assets of_fp_gun_base_geo@assets of_fp_gun_geo@assets of_fp_gun_post_geo@assets of_fp_gun_whole_geo@assets of_fp_ice_chunk_geo@assets of_fp_ice_geo@assets of_fp_juke_geo@assets of_fp_juke_glow_geo@assets of_fp_snake_geo@assets of_fp_snake_head_geo@assets of_fp_star_geo@assets of_fp_star_glow_geo@assets of_fr_bike0_geo@assets of_fr_bike1_geo@assets of_fr_bike2_geo@assets of_fr_cable_geo@assets of_fr_carpet0_geo@assets of_fr_carpet1_geo@assets of_fr_cball_geo@assets of_fr_cbox_geo@assets of_fr_flare_geo@assets of_fr_peg_geo@assets of_fr_rail_geo@assets of_fr_railcap_geo@assets of_fr_railjoint_geo@assets of_fr_railpost_geo@assets of_fr_spark_geo@assets of_fr_wheel_geo@assets of_fr_zipanchor_geo@assets of_fr_ziptrolley_geo@assets of_ft_belt_1b_geo@assets of_ft_belt_1f_geo@assets of_ft_belt_2b_geo@assets of_ft_belt_2f_geo@assets of_ft_belt_3b_geo@assets of_ft_belt_3f_geo@assets of_ft_beltend_geo@assets of_ft_boost_geo@assets of_ft_cpipe_blue_geo@assets of_ft_cpipe_gold_geo@assets of_ft_cpipe_green_geo@assets of_ft_cpipe_mouth_blue_geo@assets of_ft_cpipe_mouth_gold_geo@assets of_ft_cpipe_mouth_green_geo@assets of_ft_cpipe_mouth_red_geo@assets of_ft_cpipe_red_geo@assets of_ft_cpipe_whole_blue_geo@assets of_ft_cpipe_whole_gold_geo@assets of_ft_cpipe_whole_green_geo@assets of_ft_cpipe_whole_red_geo@assets of_ft_fan_geo@assets of_ft_fanblade_geo@assets of_ft_fanside_geo@assets of_ft_gravarrdown_geo@assets of_ft_gravarre_geo@assets of_ft_gravarrn_geo@assets of_ft_gravarrs_geo@assets of_ft_gravarrup_geo@assets of_ft_gravarrw_geo@assets of_ft_gravdown_geo@assets of_ft_grave_geo@assets of_ft_gravn_geo@assets of_ft_gravs_geo@assets of_ft_gravup_geo@assets of_ft_gravw_geo@assets of_ft_junction_geo@assets of_ft_junctionarr_geo@assets of_ft_pipecap_geo@assets of_ft_pullstar_geo@assets of_ft_ring_geo@assets of_ft_ringup_geo@assets of_ft_warpbox_amber_geo@assets of_ft_warpbox_cyan_geo@assets of_ft_warpbox_lime_geo@assets of_ft_warpbox_magenta_geo@assets of_ft_warpbox_violet_geo@assets of_ft_warpbox_white_geo@assets of_ft_warpswirl_amber_geo@assets of_ft_warpswirl_cyan_geo@assets of_ft_warpswirl_lime_geo@assets of_ft_warpswirl_magenta_geo@assets of_ft_warpswirl_violet_geo@assets of_ft_warpswirl_white_geo@assets of_ft_wind_geo@assets of_fw_chute_geo@assets of_fw_key_geo@assets of_fw_wingl_geo@assets of_fw_wingr_geo@assets of_gas_plane_geo@assets of_gf_ball_1_geo@assets of_gf_ball_2_geo@assets of_gf_ball_3_geo@assets of_gf_ball_4_geo@assets of_gf_ball_5_geo@assets of_gf_ball_6_geo@assets of_gf_ball_7_geo@assets of_gf_ball_8_geo@assets of_gf_club_driver_geo@assets of_gf_club_iron_geo@assets of_gf_club_putter_geo@assets of_gf_club_wedge_geo@assets of_gf_easel_geo@assets of_gf_pot_geo@assets of_gf_tree_birch1_fade_geo@assets of_gf_tree_birch1_geo@assets of_gf_tree_birch2_fade_geo@assets of_gf_tree_birch2_geo@assets of_gf_tree_birch3_fade_geo@assets of_gf_tree_birch3_geo@assets of_gf_tree_bush1_fade_geo@assets of_gf_tree_bush1_geo@assets of_gf_tree_bush2_fade_geo@assets of_gf_tree_bush2_geo@assets of_gf_tree_bush3_fade_geo@assets of_gf_tree_bush3_geo@assets of_gf_tree_oak1_fade_geo@assets of_gf_tree_oak1_geo@assets of_gf_tree_oak2_fade_geo@assets of_gf_tree_oak2_geo@assets of_gf_tree_oak3_fade_geo@assets of_gf_tree_oak3_geo@assets of_gf_tree_oak4_fade_geo@assets of_gf_tree_oak4_geo@assets of_gf_tree_pine1_fade_geo@assets of_gf_tree_pine1_geo@assets of_gf_tree_pine2_fade_geo@assets of_gf_tree_pine2_geo@assets of_gf_tree_pine3_fade_geo@assets of_gf_tree_pine3_geo@assets of_glass_pane_geo@assets of_glass_wall_geo@assets of_grip_glider_geo@assets of_grip_riser_geo@assets of_hammer_geo@assets of_hk_lamp_geo@assets of_hk_puck_geo@assets of_hk_skate_geo@assets of_hk_stick_blue_geo@assets of_hk_stick_red_geo@assets of_hz_beam_geo@assets of_hz_bench_geo@assets of_hz_chalk_any_geo@assets of_hz_chalk_ar_geo@assets of_hz_chalk_cleaver_geo@assets of_hz_chalk_hmg_geo@assets of_hz_chalk_lmg_geo@assets of_hz_chalk_mpistol_geo@assets of_hz_chalk_pike_geo@assets of_hz_chalk_pistol_geo@assets of_hz_chalk_shotgun_geo@assets of_hz_chalk_smg_geo@assets of_hz_chalk_sniper_geo@assets of_hz_crate_geo@assets of_hz_fx_ring_geo@assets of_hz_fx_spore_geo@assets of_hz_gf_cabin_geo@assets of_hz_gf_carousel_geo@assets of_hz_gf_carousel_lit_geo@assets of_hz_gf_stand_geo@assets of_hz_gf_string_geo@assets of_hz_gf_string_lit_geo@assets of_hz_gf_wheel_geo@assets of_hz_gf_wheel_lit_geo@assets of_hz_handle_geo@assets of_hz_held_booth_geo@assets of_hz_held_hotel_geo@assets of_hz_held_skirack_geo@assets of_hz_jester_geo@assets of_hz_lamp_off_geo@assets of_hz_lamp_on_geo@assets of_hz_lava_geo@assets of_hz_lever_geo@assets of_hz_lid_geo@assets of_hz_part_hood_geo@assets of_hz_part_puffcap_geo@assets of_hz_part_throat_geo@assets of_hz_perk_fall_geo@assets of_hz_perk_iron_geo@assets of_hz_perk_mend_geo@assets of_hz_perk_quick_geo@assets of_hz_perk_stride_geo@assets of_hz_plank_geo@assets of_hz_pu_bargain_geo@assets of_hz_pu_belts_geo@assets of_hz_pu_double_geo@assets of_hz_pu_hammer_geo@assets of_hz_pu_onetouch_geo@assets of_hz_pu_sweep_geo@assets of_hz_pu_tinker_geo@assets of_hz_rotor_geo@assets of_hz_sand_geo@assets of_hzrh_cabin_geo@core of_hzrh_cable_geo@core of_hzrh_door_geo@core of_hzrh_gate_geo@core of_hzrh_wheel_geo@core of_ice_block_geo@assets of_jar_geo@assets of_jar_wind_geo@assets of_kit_capecloth_geo@assets of_kit_catears_geo@assets of_kit_cattail_geo@assets of_kit_cloud_geo@assets of_kit_ears_geo@assets of_kit_jet_geo@assets of_kit_jetpack_geo@assets of_kit_knot_geo@assets of_kit_rewind_geo@assets of_kit_rock_geo@assets of_kit_rope_geo@assets of_kit_ropepiece_geo@assets of_kit_spool_geo@assets of_kit_vaultpole_geo@assets of_kit_vine_geo@assets of_ko_bolt_geo@assets of_ko_quake_geo@assets of_ko_tomato_geo@assets of_lava_mt_1901_geo@assets of_lava_mt_1902_geo@assets of_lava_mt_1903_geo@assets of_lava_mt_2201_geo@assets of_lava_plane_geo@assets of_lk_bbh_tilting_floor_platform_geo@assets of_lk_bbh_tumbling_platform_geo@assets of_lk_bbh_tumbling_platform_part_geo@assets of_lk_beta_boo_key_geo@assets of_lk_big_chill_bully_geo@assets of_lk_bitdw_ferris_wheel_axle_geo@assets of_lk_bitdw_seesaw_platform_geo@assets of_lk_bitfs_blue_pole_geo@assets of_lk_bitfs_seesaw_platform_geo@assets of_lk_bitfs_sinking_cage_platform_geo@assets of_lk_bitfs_sinking_platforms_geo@assets of_lk_bitfs_stretching_platforms_geo@assets of_lk_bits_blue_platform_geo@assets of_lk_bits_octagonal_platform_geo@assets of_lk_bits_seesaw_platform_geo@assets of_lk_bits_tilting_w_platform_geo@assets of_lk_bits_warp_pipe_geo@assets of_lk_bob_seesaw_platform_geo@assets of_lk_bookend_geo@assets of_lk_bowser_2_tilting_arena_geo@assets of_lk_bowser_wave_geo@assets of_lk_bubba_geo@assets of_lk_cap_switch_geo@assets of_lk_castle_bowser_trap_geo@assets of_lk_chill_bully_geo@assets of_lk_clam_shell_geo@assets of_lk_ddd_pole_geo@assets of_lk_enemy_lakitu_geo@assets of_lk_hmc_elevator_platform_geo@assets of_lk_hmc_rolling_rock_geo@assets of_lk_jrb_falling_pillar_geo@assets of_lk_jrb_floating_platform_geo@assets of_lk_lll_moving_octagonal_mesh_platform_geo@assets of_lk_lll_rolling_log_geo@assets of_lk_lll_rotating_block_fire_bars_geo@assets of_lk_lll_rotating_hexagonal_ring_geo@assets of_lk_lll_sinking_rock_block_geo@assets of_lk_lll_tilting_square_platform_geo@assets of_lk_metallic_ball_geo@assets of_lk_mr_i_geo@assets of_lk_mr_i_iris_geo@assets of_lk_pokey_body_part_geo@assets of_lk_rr_donut_platform_geo@assets of_lk_rr_elevator_platform_geo@assets of_lk_rr_octagonal_platform_geo@assets of_lk_rr_rotating_bridge_platform_geo@assets of_lk_rr_seesaw_platform_geo@assets of_lk_rr_swinging_platform_geo@assets of_lk_sl_snow_triangle_geo@assets of_lk_spiny_ball_geo@assets of_lk_ssl_grindel_geo@assets of_lk_ssl_moving_pyramid_wall_geo@assets of_lk_ssl_spindel_geo@assets of_lk_treasure_chest_base_geo@assets of_lk_ttc_clock_hand_geo@assets of_lk_ttc_elevator_platform_geo@assets of_lk_ttc_large_gear_geo@assets of_lk_ttc_large_treadmill_geo@assets of_lk_ttc_pendulum_geo@assets of_lk_ttc_pit_block_geo@assets of_lk_ttc_pit_block_unused_geo@assets of_lk_ttc_push_block_geo@assets of_lk_ttc_rotating_cube_geo@assets of_lk_ttc_rotating_hexagon_geo@assets of_lk_ttc_rotating_prism_geo@assets of_lk_ttc_rotating_triangle_geo@assets of_lk_ttc_small_gear_geo@assets of_lk_ttc_small_treadmill_geo@assets of_lk_ttc_spinner_geo@assets of_lk_ttm_rolling_log_geo@assets of_lk_tweester_geo@assets of_lk_unagi_geo@assets of_lk_water_bomb_geo@assets of_lk_wdw_arrow_lift_geo@assets of_lk_wdw_square_floating_platform_geo@assets of_lk_wf_kickable_board_geo@assets of_lk_wiggler_body_geo@assets of_lk_yellow_sphere_geo@assets of_ls_barrel_geo@assets of_ls_blank_geo@assets of_ls_flash_geo@assets of_ls_item_c_geo@assets of_ls_item_f_geo@assets of_ls_item_m_geo@assets of_ls_item_p_geo@assets of_ls_item_r_geo@assets of_ls_item_s_geo@assets of_ls_item_t_geo@assets of_ls_item_t_lid_geo@assets of_ls_item_u_geo@assets of_ls_item_w_geo@assets of_ls_lamp_geo@assets of_ls_sawn_geo@assets of_ls_smoke_geo@assets of_ls_stool_geo@assets of_ls_table_geo@assets of_ls_turntable_geo@assets of_ls_turntable_r_geo@assets of_lt_drum_ink_geo@assets of_lt_drum_lit_geo@assets of_lt_drum_teal_geo@assets of_lt_hex_coral_geo@assets of_lt_hex_lemon_geo@assets of_lt_hex_lit_geo@assets of_lt_hex_mint_geo@assets of_lt_hex_orchid_geo@assets of_lt_hex_sky_geo@assets of_lt_hex_tangerine_geo@assets of_molotov_ember_geo@assets of_molotov_fire1_geo@assets of_molotov_fire2_geo@assets of_molotov_fire3_geo@assets of_molotov_fire4_geo@assets of_molotov_geo@assets of_molotov_scorch1_geo@assets of_molotov_scorch2_geo@assets of_molotov_scorch3_geo@assets of_molotov_scorch4_geo@assets of_molotov_shard_a_geo@assets of_molotov_shard_b_geo@assets of_molotov_shard_c_geo@assets of_moon_geo@core of_nb_stick_10_geo@assets of_nb_stick_11_geo@assets of_nb_stick_12_geo@assets of_nb_stick_13_geo@assets of_nb_stick_14_geo@assets of_nb_stick_15_geo@assets of_nb_stick_16_geo@assets of_nb_stick_1_geo@assets of_nb_stick_2_geo@assets of_nb_stick_3_geo@assets of_nb_stick_4_geo@assets of_nb_stick_5_geo@assets of_nb_stick_6_geo@assets of_nb_stick_7_geo@assets of_nb_stick_8_geo@assets of_nb_stick_9_geo@assets of_nk_back_geo@assets of_nk_orb_amber_geo@assets of_nk_orb_blue_geo@assets of_nk_orb_cyan_geo@assets of_nk_orb_green_geo@assets of_nk_orb_pink_geo@assets of_nk_orb_red_geo@assets of_nk_orb_white_geo@assets of_nk_strip_amber_geo@assets of_nk_strip_blue_geo@assets of_nk_strip_cyan_geo@assets of_nk_strip_green_geo@assets of_nk_strip_pink_geo@assets of_nk_strip_red_geo@assets of_nk_strip_white_geo@assets of_nw_bike_10_geo@assets of_nw_bike_11_geo@assets of_nw_bike_12_geo@assets of_nw_bike_13_geo@assets of_nw_bike_14_geo@assets of_nw_bike_15_geo@assets of_nw_bike_16_geo@assets of_nw_bike_1_geo@assets of_nw_bike_2_geo@assets of_nw_bike_3_geo@assets of_nw_bike_4_geo@assets of_nw_bike_5_geo@assets of_nw_bike_6_geo@assets of_nw_bike_7_geo@assets of_nw_bike_8_geo@assets of_nw_bike_9_geo@assets of_nw_floor_geo@assets of_panel_arrows_geo@assets of_pb_ball_geo@assets of_pb_bumper_geo@assets of_pb_flipper_geo@assets of_pb_lamp_geo@assets of_pb_plunger_geo@assets of_pb_spinner_geo@assets of_pb_table_geo@assets of_pb_target_geo@assets of_pearl_geo@assets of_pearl_wisp_geo@assets of_pet_amp_geo@assets of_pet_bigboo_geo@assets of_pet_bigbully_geo@assets of_pet_bird_geo@assets of_pet_blizzard_geo@assets of_pet_bobomb_geo@assets of_pet_boo_geo@assets of_pet_bowser_geo@assets of_pet_buddy_geo@assets of_pet_bulletbill_geo@assets of_pet_bully_geo@assets of_pet_butterfly_geo@assets of_pet_chair_geo@assets of_pet_cheepcheep_geo@assets of_pet_chomp_geo@assets of_pet_chuckya_geo@assets of_pet_cyanfish_geo@assets of_pet_dorrie_geo@assets of_pet_eyerok_geo@assets of_pet_fish_geo@assets of_pet_flyguy_geo@assets of_pet_fwoosh_geo@assets of_pet_goomba_geo@assets of_pet_heaveho_geo@assets of_pet_hoot_geo@assets of_pet_kingbobomb_geo@assets of_pet_klepto_geo@assets of_pet_koopa_geo@assets of_pet_madpiano_geo@assets of_pet_manta_geo@assets of_pet_mips_geo@assets of_pet_moneybags_geo@assets of_pet_montymole_geo@assets of_pet_mri_geo@assets of_pet_peach_geo@assets of_pet_penguin_geo@assets of_pet_piranha_geo@assets of_pet_pokey_geo@assets of_pet_scuttlebug_geo@assets of_pet_shark_geo@assets of_pet_shelledkoopa_geo@assets of_pet_skeeter_geo@assets of_pet_snufit_geo@assets of_pet_spindrift_geo@assets of_pet_spiny_geo@assets of_pet_swoop_geo@assets of_pet_thwomp_geo@assets of_pet_toad_geo@assets of_pet_ukiki_geo@assets of_pet_whomp_geo@assets of_pet_wiggler_geo@assets of_pet_yoshi_geo@assets of_pitch_line_geo@assets of_plane_blue_geo@assets of_plane_green_geo@assets of_plane_parked_geo@assets of_plane_prop_geo@assets of_plane_purple_geo@assets of_plane_red_geo@assets of_plane_silver_geo@assets of_plane_yellow_geo@assets of_pp_glow_geo@assets of_pp_hand_geo@assets of_pp_plank_blue_geo@assets of_pp_plank_gold_geo@assets of_pp_plank_green_geo@assets of_pp_plank_red_geo@assets of_pp_shade_geo@assets of_rh_cart_geo@assets of_ring_slot_01_geo@assets of_ring_slot_02_geo@assets of_ring_slot_03_geo@assets of_ring_slot_04_geo@assets of_ring_slot_05_geo@assets of_ring_slot_06_geo@assets of_ring_slot_07_geo@assets of_ring_slot_08_geo@assets of_ring_slot_09_geo@assets of_ring_slot_10_geo@assets of_ring_slot_11_geo@assets of_ring_slot_12_geo@assets of_ring_slot_13_geo@assets of_ring_slot_14_geo@assets of_ring_slot_15_geo@assets of_ring_slot_16_geo@assets of_rl_cab_geo@assets of_rl_lever_geo@assets of_rl_reel_geo@assets of_rl_top_shower_geo@assets of_rl_top_star_geo@assets of_shape_geo@assets of_sk_board_blue_geo@assets of_sk_board_green_geo@assets of_sk_board_orange_geo@assets of_sk_board_purple_geo@assets of_sk_board_red_geo@assets of_sk_board_yellow_geo@assets of_sky_abendgold_geo@assets of_sky_galaxie_geo@assets of_sky_gotik_geo@assets of_sky_mondhimmel_geo@assets of_sky_mondnacht_geo@assets of_sky_pastell_geo@assets of_sky_sturmgrau_geo@assets of_sky_tiefsee_geo@assets of_slp_plate_watersurface_geo@assets of_slp_uplate_watersurface_geo@assets of_sp_puck_geo@assets of_spray_tag_geo@assets of_star_backdrop_geo@assets of_stretch_geo@assets of_tank_hull_geo@assets of_tank_track0_geo@assets of_tank_track1_geo@assets of_tank_track2_geo@assets of_tank_track3_geo@assets of_tank_track4_geo@assets of_tank_track5_geo@assets of_tank_turret_geo@assets of_tank_whole_geo@assets of_tb_arm_geo@assets of_tb_disc_geo@assets of_tb_lift_geo@assets of_tb_orb_blue_geo@assets of_tb_orb_brown_geo@assets of_tb_orb_cyan_geo@assets of_tb_orb_green_geo@assets of_tb_orb_orange_geo@assets of_tb_orb_pink_geo@assets of_tb_orb_purple_geo@assets of_tb_orb_red_geo@assets of_tb_orb_white_geo@assets of_tb_orb_yellow_geo@assets of_tb_rock_geo@assets of_td_cart_geo@assets of_td_cartfull_geo@assets of_td_caster_geo@assets of_tflag_geo@assets of_tn_ball_geo@assets of_tn_machine_geo@assets of_tn_racket_blue_geo@assets of_tn_racket_green_geo@assets of_tn_racket_purple_geo@assets of_tn_racket_red_geo@assets of_tn_racket_yellow_geo@assets of_toy_cursor_geo@assets of_toy_ribbon_geo@assets of_toy_spikeegg_geo@assets of_triblock_geo@assets of_ts_beam_blue_geo@assets of_ts_beam_red_geo@assets of_ts_car_black_geo@assets of_ts_car_blue_geo@assets of_ts_car_cyan_geo@assets of_ts_car_green_geo@assets of_ts_car_orange_geo@assets of_ts_car_pink_geo@assets of_ts_car_purple_geo@assets of_ts_car_red_geo@assets of_ts_car_white_geo@assets of_ts_car_yellow_geo@assets of_ts_flame_geo@assets of_ts_pad_big_geo@assets of_ts_pad_big_off_geo@assets of_ts_pad_small_geo@assets of_ts_pad_small_off_geo@assets of_ts_trail_geo@assets of_ts_wheel_geo@assets of_tt_board8_geo@assets of_tt_boxfill_1_geo@assets of_tt_boxfill_2_geo@assets of_tt_boxfill_3_geo@assets of_tt_boxfill_4_geo@assets of_tt_c4disc_r_geo@assets of_tt_c4disc_y_geo@assets of_tt_c4frame_geo@assets of_tt_check_geo@assets of_tt_chess_b_b_geo@assets of_tt_chess_b_w_geo@assets of_tt_chess_k_b_geo@assets of_tt_chess_k_w_geo@assets of_tt_chess_n_b_geo@assets of_tt_chess_n_w_geo@assets of_tt_chess_p_b_geo@assets of_tt_chess_p_w_geo@assets of_tt_chess_q_b_geo@assets of_tt_chess_q_w_geo@assets of_tt_chess_r_b_geo@assets of_tt_chess_r_w_geo@assets of_tt_cup_geo@assets of_tt_cursor_geo@assets of_tt_deckblock_geo@assets of_tt_deckblock_t_geo@assets of_tt_die_ivory_geo@assets of_tt_die_red_geo@assets of_tt_dot_geo@assets of_tt_dotline_1_geo@assets of_tt_dotline_2_geo@assets of_tt_dotline_3_geo@assets of_tt_dotline_4_geo@assets of_tt_dotline_geo@assets of_tt_dotsboard5_geo@assets of_tt_dotsboard6_geo@assets of_tt_fleetgrid8_geo@assets of_tt_fleetgrid_geo@assets of_tt_fleetscreen8_geo@assets of_tt_fleetscreen_geo@assets of_tt_ghost_geo@assets of_tt_glint_geo@assets of_tt_goal_geo@assets of_tt_i0_geo@assets of_tt_i1_geo@assets of_tt_j0_geo@assets of_tt_j1_geo@assets of_tt_j2_geo@assets of_tt_j3_geo@assets of_tt_king_r_geo@assets of_tt_king_w_geo@assets of_tt_l0_geo@assets of_tt_l1_geo@assets of_tt_l2_geo@assets of_tt_l3_geo@assets of_tt_lastmove_geo@assets of_tt_man_r_geo@assets of_tt_man_w_geo@assets of_tt_mancala_geo@assets of_tt_mark_geo@assets of_tt_mem_00_geo@assets of_tt_mem_01_geo@assets of_tt_mem_02_geo@assets of_tt_mem_03_geo@assets of_tt_mem_04_geo@assets of_tt_mem_05_geo@assets of_tt_mem_06_geo@assets of_tt_mem_07_geo@assets of_tt_mem_08_geo@assets of_tt_mem_09_geo@assets of_tt_mem_10_geo@assets of_tt_mem_11_geo@assets of_tt_mem_12_geo@assets of_tt_mem_13_geo@assets of_tt_mem_14_geo@assets of_tt_mem_15_geo@assets of_tt_mem_16_geo@assets of_tt_mem_17_geo@assets of_tt_mem_18_geo@assets of_tt_mem_19_geo@assets of_tt_mem_20_geo@assets of_tt_mem_21_geo@assets of_tt_mem_22_geo@assets of_tt_mem_23_geo@assets of_tt_memtray6_geo@assets of_tt_memtray8_geo@assets of_tt_memtray_geo@assets of_tt_mill_b_geo@assets of_tt_mill_w_geo@assets of_tt_millboard_geo@assets of_tt_o0_geo@assets of_tt_o_geo@assets of_tt_peg_hit_geo@assets of_tt_peg_miss_geo@assets of_tt_pegrow_h10_geo@assets of_tt_pegrow_h11_geo@assets of_tt_pegrow_h12_geo@assets of_tt_pegrow_h13_geo@assets of_tt_pegrow_h14_geo@assets of_tt_pegrow_h15_geo@assets of_tt_pegrow_h16_geo@assets of_tt_pegrow_h17_geo@assets of_tt_pegrow_h18_geo@assets of_tt_pegrow_h19_geo@assets of_tt_pegrow_h1_geo@assets of_tt_pegrow_h20_geo@assets of_tt_pegrow_h21_geo@assets of_tt_pegrow_h22_geo@assets of_tt_pegrow_h23_geo@assets of_tt_pegrow_h24_geo@assets of_tt_pegrow_h25_geo@assets of_tt_pegrow_h26_geo@assets of_tt_pegrow_h27_geo@assets of_tt_pegrow_h28_geo@assets of_tt_pegrow_h29_geo@assets of_tt_pegrow_h2_geo@assets of_tt_pegrow_h30_geo@assets of_tt_pegrow_h31_geo@assets of_tt_pegrow_h3_geo@assets of_tt_pegrow_h4_geo@assets of_tt_pegrow_h5_geo@assets of_tt_pegrow_h6_geo@assets of_tt_pegrow_h7_geo@assets of_tt_pegrow_h8_geo@assets of_tt_pegrow_h9_geo@assets of_tt_pegrow_m10_geo@assets of_tt_pegrow_m11_geo@assets of_tt_pegrow_m12_geo@assets of_tt_pegrow_m13_geo@assets of_tt_pegrow_m14_geo@assets of_tt_pegrow_m15_geo@assets of_tt_pegrow_m16_geo@assets of_tt_pegrow_m17_geo@assets of_tt_pegrow_m18_geo@assets of_tt_pegrow_m19_geo@assets of_tt_pegrow_m1_geo@assets of_tt_pegrow_m20_geo@assets of_tt_pegrow_m21_geo@assets of_tt_pegrow_m22_geo@assets of_tt_pegrow_m23_geo@assets of_tt_pegrow_m24_geo@assets of_tt_pegrow_m25_geo@assets of_tt_pegrow_m26_geo@assets of_tt_pegrow_m27_geo@assets of_tt_pegrow_m28_geo@assets of_tt_pegrow_m29_geo@assets of_tt_pegrow_m2_geo@assets of_tt_pegrow_m30_geo@assets of_tt_pegrow_m31_geo@assets of_tt_pegrow_m3_geo@assets of_tt_pegrow_m4_geo@assets of_tt_pegrow_m5_geo@assets of_tt_pegrow_m6_geo@assets of_tt_pegrow_m7_geo@assets of_tt_pegrow_m8_geo@assets of_tt_pegrow_m9_geo@assets of_tt_qcblock_geo@assets of_tt_revboard_geo@assets of_tt_revdisc_geo@assets of_tt_rgblock_geo@assets of_tt_rublock_geo@assets of_tt_rvblock_geo@assets of_tt_s0_geo@assets of_tt_s1_geo@assets of_tt_seed_a_geo@assets of_tt_seed_b_geo@assets of_tt_seed_c_geo@assets of_tt_seed_d_geo@assets of_tt_sfblock_geo@assets of_tt_ship_2_geo@assets of_tt_ship_3a_geo@assets of_tt_ship_3b_geo@assets of_tt_ship_4_geo@assets of_tt_ship_5_geo@assets of_tt_splash_geo@assets of_tt_t0_geo@assets of_tt_t1_geo@assets of_tt_t2_geo@assets of_tt_t3_geo@assets of_tt_tray_geo@assets of_tt_tttboard9_geo@assets of_tt_tttboard_geo@assets of_tt_turnlamp_geo@assets of_tt_twblock_geo@assets of_tt_x_geo@assets of_tt_z0_geo@assets of_tt_z1_geo@assets of_turf_blue_geo@assets of_turf_red_geo@assets of_turncoat_ammo_geo@assets of_turncoat_jammer_geo@assets of_turncoat_lamp_fault_geo@assets of_turncoat_lamp_green_geo@assets of_turncoat_lamp_idle_geo@assets of_turncoat_lamp_red_geo@assets of_turncoat_lamp_scan_geo@assets of_turncoat_station_geo@assets of_turncoat_tester_geo@assets of_twbelt_geo@assets of_vg_lll_hex_mesh_geo@assets of_vg_lll_hex_platform_geo@assets of_vg_wf_bullet_cannon_geo@assets of_vg_wf_giant_pole_geo@assets of_vg_wf_large_bomp_geo@assets of_vg_wf_rotating_platform_geo@assets of_vg_wf_sliding_platform_geo@assets of_vg_wf_small_bomp_geo@assets of_vg_wf_tower_geo@assets of_vg_wf_wooden_platform_geo@assets of_warden_sky_geo@core of_wc_chair_geo@assets of_wc_full_geo@assets of_wc_wheel_geo@assets of_wh_beam_geo@assets of_wh_canister_geo@assets of_wh_charge_geo@assets of_wh_fan_geo@assets of_wh_haze10_geo@assets of_wh_haze11_geo@assets of_wh_haze12_geo@assets of_wh_haze1_geo@assets of_wh_haze2_geo@assets of_wh_haze3_geo@assets of_wh_haze4_geo@assets of_wh_haze5_geo@assets of_wh_haze6_geo@assets of_wh_haze7_geo@assets of_wh_haze8_geo@assets of_wh_haze9_geo@assets of_wh_orb_geo@assets of_wh_sticky_geo@assets of_wh_swirl_geo@assets of_wpn_ar_geo@assets of_wpn_arc_geo@assets of_wpn_autoshot_geo@assets of_wpn_blaster_geo@assets of_wpn_bolt_geo@assets of_wpn_buddy_geo@assets of_wpn_burst_geo@assets of_wpn_casing_geo@assets of_wpn_cleaver_geo@assets of_wpn_dbarrel_geo@assets of_wpn_dmr_geo@assets of_wpn_drumsmg_geo@assets of_wpn_flashbang_geo@assets of_wpn_flashlight_geo@assets of_wpn_gale_geo@assets of_wpn_glove_geo@assets of_wpn_gshell_geo@assets of_wpn_hand_open_l_geo@assets of_wpn_hand_open_r_geo@assets of_wpn_hand_torch_geo@assets of_wpn_hmg_geo@assets of_wpn_knife_geo@assets of_wpn_launcher_geo@assets of_wpn_lmg_geo@assets of_wpn_mine_geo@assets of_wpn_mortar_geo@assets of_wpn_mpistol_geo@assets of_wpn_paint_geo@assets of_wpn_pike_geo@assets of_wpn_pistol_geo@assets of_wpn_quarrel_geo@assets of_wpn_revolver_geo@assets of_wpn_rime_geo@assets of_wpn_shotgun_geo@assets of_wpn_shotshell_geo@assets of_wpn_smg_geo@assets of_wpn_sniper_geo@assets of_wpn_starshot_geo@assets of_wpn_torchbeam_geo@assets of_wpn_tracer_geo@assets of_wpn_warp_geo@assets of_wx_ash_geo@assets of_wx_fireflies_geo@assets of_wx_rain_geo@assets of_wx_sakura_geo@assets of_wx_snow_geo@assets place:afterhours@core place:amethysthollow@core place:anvil@core place:bloomhedgegardens@core place:bramblewick@core place:brinemark@core place:cinderbore@core place:cinderfoundry@core place:cinderhold@core place:clockspring@core place:clockworkplaza@core place:cloverlinks@core place:coinpalace@core place:colonnade@core place:colosseum@core place:cometcrown@core place:copperfall@core place:courtside@core place:cragspire@core place:dodgecourt@core place:dunemere@core place:felledgrove@core place:frostbowl@core place:frostgatefjord@core place:glacierrink@core place:gloamfield@core place:gplanternfall@core place:gporgan@core place:gprosepane@core place:gullwick@core place:halcyon@core place:hardwood@core place:highwind@core place:hollin@core place:hollowloom@core place:kelpglass@core place:kingsmoatkeeps@core place:lanternring@core place:littlemoon@core place:lotusterraces@core place:marigoldbay@core place:millbrookgreen@core place:mosaic@core place:nightglass@core place:ochremesa@core place:pagoda@core place:palmglass@core place:pinwheel@core place:plungewells@core place:rimcourt@core place:rimefall@core place:rimeholt@core place:rollaway@core place:saltwindquay@core place:sentrysquare@core place:shatterdome@core place:skyline@core place:slagpit@core place:starwake@core place:sunfall@core place:sunspire@core place:sunspiremesa@core place:tramyard@core place:turbodome@core place:vantage@core place:vespergrand@core place:wardenrest@core place:whitecrown@core place:wrenmere@core sound/of_cab_bb_brick.ogg@assets sound/of_cab_bb_clear.ogg@assets sound/of_cab_bb_launch.ogg@assets sound/of_cab_bb_lose.ogg@assets sound/of_cab_bb_metal.ogg@assets sound/of_cab_bb_paddle.ogg@assets sound/of_cab_bb_power.ogg@assets sound/of_cab_bb_wall.ogg@assets sound/of_cab_best.ogg@assets sound/of_cab_coin.ogg@assets sound/of_cab_ns_boom.ogg@assets sound/of_cab_ns_die.ogg@assets sound/of_cab_ns_nova.ogg@assets sound/of_cab_ns_shot.ogg@assets sound/of_cab_ns_spawn.ogg@assets sound/of_cab_ns_wave.ogg@assets sound/of_cab_over.ogg@assets sound/of_cab_pd_paddle.ogg@assets sound/of_cab_pd_point.ogg@assets sound/of_cab_pd_serve.ogg@assets sound/of_cab_pd_wall.ogg@assets sound/of_cab_sn_crash.ogg@assets sound/of_cab_sn_eat.ogg@assets sound/of_cab_sn_gold.ogg@assets sound/of_cab_sn_spawn.ogg@assets sound/of_cab_sn_turn.ogg@assets sound/of_cg_bowlroll.ogg@assets sound/of_cg_click.ogg@assets sound/of_cg_cue.ogg@assets sound/of_cg_pins.ogg@assets sound/of_cg_pocket.ogg@assets sound/of_cg_rack.ogg@assets sound/of_cg_rail.ogg@assets sound/of_cg_spare.ogg@assets sound/of_cg_strike.ogg@assets sound/of_cg_trade.ogg@assets sound/of_ckflag.aiff@assets sound/of_cm_bigcup.ogg@assets sound/of_cm_chute.ogg@assets sound/of_cm_cup.ogg@assets sound/of_cm_drop.ogg@assets sound/of_cm_goal.ogg@assets sound/of_cm_grab.ogg@assets sound/of_cm_gutter.ogg@assets sound/of_cm_hop.ogg@assets sound/of_cm_miss.ogg@assets sound/of_cm_over.ogg@assets sound/of_cm_puckhit.ogg@assets sound/of_cm_rail.ogg@assets sound/of_cm_roll.ogg@assets sound/of_cm_serve.ogg@assets sound/of_cm_whir.ogg@assets sound/of_cm_win.ogg@assets sound/of_cs_bull.ogg@assets sound/of_cs_buzzer.ogg@assets sound/of_cs_fanfare.ogg@assets sound/of_cs_glass.ogg@assets sound/of_cs_hit.ogg@assets sound/of_cs_net.ogg@assets sound/of_cs_rim.ogg@assets sound/of_cs_swish.ogg@assets sound/of_cs_throw.ogg@assets sound/of_cs_treble.ogg@assets sound/of_ct_ball.ogg@assets sound/of_ct_call.ogg@assets sound/of_ct_card.ogg@assets sound/of_ct_chips.ogg@assets sound/of_ct_dice.ogg@assets sound/of_ct_knock.ogg@assets sound/of_ct_shuffle.ogg@assets sound/of_ct_wheel.ogg@assets sound/of_ct_win.ogg@assets sound/of_fe_melt.ogg@assets sound/of_fe_shatter.ogg@assets sound/of_fg_grab.ogg@assets sound/of_fg_shatter.ogg@assets sound/of_fh_boom.ogg@assets sound/of_fh_burn.ogg@assets sound/of_fh_buzz.ogg@assets sound/of_fh_clank.ogg@assets sound/of_fh_zap.ogg@assets sound/of_fj_crack.ogg@assets sound/of_fj_crumble.ogg@assets sound/of_fj_regrow.ogg@assets sound/of_fj_spring.ogg@assets sound/of_fm_diesel.ogg@assets sound/of_fm_flutter.ogg@assets sound/of_fm_horn.ogg@assets sound/of_fm_pop.ogg@assets sound/of_fr_boom.ogg@assets sound/of_fr_engine.ogg@assets sound/of_fr_grind.ogg@assets sound/of_fr_whirr.ogg@assets sound/of_ft_click.ogg@assets sound/of_ft_grav.ogg@assets sound/of_glass_shatter.ogg@assets sound/of_ko_item.aiff@assets sound/of_lio_breath_in.ogg@assets sound/of_lio_cry.ogg@assets sound/of_lio_death.ogg@assets sound/of_lio_gasp.ogg@assets sound/of_lio_ha1.ogg@assets sound/of_lio_ha2.ogg@assets sound/of_lio_ha3.ogg@assets sound/of_lio_heavy.ogg@assets sound/of_lio_hum.ogg@assets sound/of_lio_hurt1.ogg@assets sound/of_lio_hurt2.ogg@assets sound/of_lio_hurt3.ogg@assets sound/of_lio_laugh.ogg@assets sound/of_lio_note.ogg@assets sound/of_lio_rise.ogg@assets sound/of_lio_scream.ogg@assets sound/of_lio_sigh.ogg@assets sound/of_lio_song.ogg@assets sound/of_lio_spin.ogg@assets sound/of_pb_bumper.ogg@assets sound/of_pb_flip.ogg@assets sound/of_pb_kick.ogg@assets sound/of_pb_lane.ogg@assets sound/of_pb_outlane.ogg@assets sound/of_pb_over.ogg@assets sound/of_pb_plunge.ogg@assets sound/of_pb_ramp.ogg@assets sound/of_pb_rampin.ogg@assets sound/of_pb_save.ogg@assets sound/of_pb_scoop.ogg@assets sound/of_pb_skill.ogg@assets sound/of_pb_sling.ogg@assets sound/of_pb_spin.ogg@assets sound/of_pb_target.ogg@assets sound/of_pb_tilt.ogg@assets sound/of_pb_warn.ogg@assets sound/of_rl_big.ogg@assets sound/of_rl_burst.ogg@assets sound/of_rl_fall.ogg@assets sound/of_rl_pull.ogg@assets sound/of_rl_spin.ogg@assets sound/of_rl_stop.ogg@assets sound/of_rl_swap.ogg@assets sound/of_rl_win.ogg@assets sound/of_zv_attack_1.mp3@assets sound/of_zv_attack_2.mp3@assets sound/of_zv_attack_3.mp3@assets sound/of_zv_bed_1.mp3@assets sound/of_zv_brute_attack_1.mp3@assets sound/of_zv_brute_death_1.mp3@assets sound/of_zv_brute_groan_1.mp3@assets sound/of_zv_brute_hurt_1.mp3@assets sound/of_zv_brute_sees_1.mp3@assets sound/of_zv_burst_1.mp3@assets sound/of_zv_burst_2.mp3@assets sound/of_zv_crawl_1.mp3@assets sound/of_zv_crawl_2.mp3@assets sound/of_zv_death_1.mp3@assets sound/of_zv_death_2.mp3@assets sound/of_zv_groan_1.mp3@assets sound/of_zv_groan_2.mp3@assets sound/of_zv_groan_3.mp3@assets sound/of_zv_hiss_1.mp3@assets sound/of_zv_hiss_2.mp3@assets sound/of_zv_hurt_1.mp3@assets sound/of_zv_hurt_2.mp3@assets sound/of_zv_moan_1.mp3@assets sound/of_zv_pounce_1.mp3@assets sound/of_zv_scream_1.mp3@assets sound/of_zv_scream_2.mp3@assets sound/of_zv_sees_1.mp3@assets sound/of_zv_sees_2.mp3@assets sound/of_zv_shriek_1.mp3@assets sound/of_zv_shriek_2.mp3@assets sound/of_zv_split_1.mp3@assets sound/of_zv_tear_1.mp3@assets sound/of_zv_tear_2.mp3@assets sound/of_zv_wheeze_1.mp3@assets sound/of_zv_wheeze_2.mp3@assets"
OF.PACK_OWNED,OF.PACKS_HERE=OF.PACK_OWNED or{},OF.PACKS_HERE or{}
for token in PACK_OWNED:gmatch("%S+")do
local name,pack=token:match("^(.+)@([%w_%-]+)$")
if name~=nil then OF.PACK_OWNED[name]=pack end
end
OF.PACK_KINDS={Asset="assets",Map="core"}
function OF.pack_identify(name)
if type(name)~="string"then return nil end
local plain=name:gsub("\\+#%x+\\+","")
local version,kind=plain:match("^Oldfart's Mod Menu v([%d%.]+) (%a+) Pack$")
if version==nil or OF.PACK_KINDS[kind]==nil then return nil end
return OF.PACK_KINDS[kind],version
end

function OF.pack_mods(active,own,early)
local out={}
if type(active)~="table"and type(active)~="userdata"then return out end
for i=0,511 do
local mod=active[i]
if mod==nil then break end
if own==nil or mod.relativePath~=own then
local id,version=OF.pack_identify(mod.name)
if id==nil and type(early)=="table"and type(early.packs)=="table"then
for pid,pack in pairs(early.packs)do
if type(pack)=="table"and pack.mod==mod.relativePath then id,version=pid,pack.version end
end
end
if id~=nil then out[#out+1]={mod=mod,id=id,version=version,index=i}end
end
end
return out
end
function OF.pack_actor_paths(paths,packs,files,ownVersion)
local out={}
for _,p in ipairs(paths or{})do out[#out+1]=p end
for _,pack in ipairs(packs or{})do
OF.PACKS_HERE[pack.id]=true
for _,p in ipairs(files(pack.mod,"actors")or{})do out[#out+1]=p end
if pack.version==ownVersion then
for name,owner in pairs(OF.PACK_OWNED)do
if owner==pack.id and not name:find("[/:]")then out[#out+1]="actors/"..name..".bin"end
end
end
end
return out
end
if type(smlua_model_util_get_id)=="function"and type(get_mod_files)=="function"
and type(get_active_mod)=="function"and get_active_mod()~=nil then
local own=get_active_mod()
OF.PACK_SCAN=OF.pack_mods(rawget(_G,"gActiveMods")or gActiveMods,own.relativePath,
rawget(_G,"OldfartMapPacks"))
OF.register_models_now(smlua_model_util_get_id,OF.pack_actor_paths(
get_mod_files(get_active_mod(),"actors"),OF.PACK_SCAN,get_mod_files,
(tostring(own.name):gsub("\\+#%x+\\+","")):match("v([%d%.]+)%s*$")))
end

function OF.publish_geo(name,fn)
local shared=rawget(_G,"OldfartGeo")
if type(shared)~="table"then
shared={}
_G.OldfartGeo=shared
end
shared[name]=fn
end

if type(smlua_model_util_get_id)=="function"then
local engine_id=smlua_model_util_get_id
OF.shadowed.smlua_model_util_get_id=function(name)
local id=OF.MODEL_IDS[name]
if id~=nil then return id end
local pack=OF.PACK_OWNED[name]
if pack~=nil and not OF.PACKS_HERE[pack]then return E_MODEL_ERROR_MODEL end
return engine_id(name)
end
smlua_model_util_get_id=OF.shadowed.smlua_model_util_get_id
end

if#(OF.PACK_SCAN or{})>0 and type(mod_file_exists)=="function"and type(get_mod_files)=="function"then
local in_pack,exists={},mod_file_exists
for _,pack in ipairs(OF.PACK_SCAN)do
for _,sub in ipairs({"actors","textures","levels"})do
for _,path in ipairs(get_mod_files(pack.mod,sub)or{})do in_pack[(path:gsub("\\","/"))]=true end
end
end

local own_version=(tostring(get_active_mod().name):gsub("\\+#%x+\\+","")):match("v([%d%.]+)%s*$")
for _,pack in ipairs(OF.PACK_SCAN)do
if pack.version==own_version then
for name,owner in pairs(OF.PACK_OWNED)do
if owner==pack.id and not name:find("[/:]")then in_pack["actors/"..name..".bin"]=true end
end
end
end
for path in pairs(in_pack)do fileKnown[path]=true end
OF.shadowed.mod_file_exists=function(path)
if type(path)=="string"and in_pack[(path:gsub("\\","/"))]then return true end
return exists(path)
end
mod_file_exists=OF.shadowed.mod_file_exists
end

OF.PACKS_MISSING=false
for _,owner in pairs(OF.PACK_OWNED)do
if not OF.PACKS_HERE[owner]then OF.PACKS_MISSING=true end
end
if OF.PACKS_MISSING and E_MODEL_ERROR_MODEL~=nil then
local blank=E_MODEL_NONE or 0
local function drawn(engine)
if type(engine)~="function"then return engine end
return function(behavior,model,...)
if model==E_MODEL_ERROR_MODEL and not OF.keepErrorModel then model=blank end
return engine(behavior,model,...)
end
end
OF.shadowed.spawn_sync_object=drawn(OF.shadowed.spawn_sync_object or spawn_sync_object)
OF.shadowed.spawn_non_sync_object=drawn(OF.shadowed.spawn_non_sync_object or spawn_non_sync_object)
spawn_sync_object=OF.shadowed.spawn_sync_object
spawn_non_sync_object=OF.shadowed.spawn_non_sync_object
local engine_set=OF.shadowed.obj_set_model_extended or obj_set_model_extended
if type(engine_set)=="function"then
OF.shadowed.obj_set_model_extended=function(o,model)
if model==E_MODEL_ERROR_MODEL and not OF.keepErrorModel then model=blank end
return engine_set(o,model)
end
obj_set_model_extended=OF.shadowed.obj_set_model_extended
end
end

do
local function noted(engine,name)
if type(engine)~="function"then return engine end
local wrapper
wrapper=function(behavior,...)
local now=rawget(_G,name)
local o
if now~=wrapper and type(now)=="function"and now~=OF.shadowed[name]then
o=now(behavior,...)
else
o=engine(behavior,...)
end
local U=OF.util
if o~=nil and U~=nil and U.own~=nil then U.own(o,behavior)end
return o
end
return wrapper
end
for _,name in ipairs({"spawn_sync_object","spawn_non_sync_object"})do
local engine=OF.shadowed[name]or rawget(_G,name)
local wrapped=noted(engine,name)
if OF.shadowed[name]~=nil then OF.shadowed[name]=wrapped end
if rawget(_G,name)~=nil then _G[name]=wrapped end
end
end

function OF.sync_read_through(t,syncMeta)
if type(t)~="table"or syncMeta==nil or getmetatable(t)~=syncMeta then return false end
local store=rawget(t,"_table")
if type(store)~="table"or type(syncMeta.__newindex)~="function"then return false end
setmetatable(t,{__index=store,__newindex=syncMeta.__newindex})
return true
end

do
local env=_ENV

if type(_G)=="table"and env~=_G and _SyncTable~=nil then
for _,k in ipairs({"pcall","type","math","pairs","ipairs","next","tonumber","tostring",
"select","table","string","rawget","rawset","setmetatable","getmetatable",
"_G","gNetworkPlayers","gMarioStates","gLakituState","MAX_PLAYERS",
"get_global_timer","network_is_server","obj_has_behavior_id","obj_get_first_with_behavior_id",
"network_global_index_from_local","network_local_index_from_global","clock_elapsed"})do
if rawget(env,k)==nil and _G[k]~=nil then rawset(env,k,_G[k])end
end
end
OF.syncFastTables=0
if OF.sync_read_through(gGlobalSyncTable,_SyncTable)then OF.syncFastTables=OF.syncFastTables+1 end
if gPlayerSyncTable~=nil then
for i=0,(MAX_PLAYERS or 16)-1 do
if OF.sync_read_through(gPlayerSyncTable[i],_SyncTable)then
OF.syncFastTables=OF.syncFastTables+1
end
end
end
end

OF.VERSION="2.0.0"
OF.DISCORD_LINK="https://discord.gg/tpTCMPqgHT"
_G.OldfartModMenu={version=OF.VERSION,warp=function(level,area,act)
if OF.net==nil or type(OF.net.warp_local)~="function"then return false end
return OF.net.warp_local(level,area,act)~=false
end}

function _G.OldfartModMenu.lay_thing(row)
local entry=OF.util.asks(OF.spawner,"find")and OF.spawner.find(row[1])or nil
if entry==nil or entry.bhv==nil or OF.venues==nil then return nil end
return OF.venues.lay_object(row,entry)
end

function _G.OldfartModMenu.water_add(id,x0,z0,x1,z1,top,bottom)
if OF.venues==nil or type(OF.venues.water_add)~="function"or id==nil then return false end
return OF.venues.water_add("ext:"..tostring(id),x0,z0,x1,z1,top,bottom)
end
function _G.OldfartModMenu.water_lift(id,top)
if OF.venues==nil or type(OF.venues.water_lift)~="function"or id==nil then return false end
return OF.venues.water_lift("ext:"..tostring(id),top)
end
function _G.OldfartModMenu.water_remove(id)
if OF.venues==nil or type(OF.venues.water_remove)~="function"or id==nil then return false end
return OF.venues.water_remove("ext:"..tostring(id))
end

function _G.OldfartModMenu.painting_select(level,area,node,x,y,z)
local bs=OF.bonusstars
if bs==nil or type(bs.painting_select)~="function"then return false end
return bs.painting_select(level,area,node,x,y,z)==true
end

function _G.OldfartModMenu.level_of(level)
if OF.groups==nil or type(OF.groups.vanilla_of)~="function"then return level end
return OF.groups.vanilla_of(level)or level
end

function _G.OldfartModMenu.sky()
if OF.skydome==nil or type(OF.skydome.player_sky)~="function"then return nil end
return OF.skydome.player_sky()
end

function _G.OldfartModMenu.extra_stars_here()
local bs=OF.bonusstars
if bs==nil or type(bs.free_here)~="function"then return true end
return bs.free_here()==true
end
function _G.OldfartModMenu.thing_near(row)
local entry=OF.util.asks(OF.spawner,"find")and OF.spawner.find(row[1])or nil
if entry==nil or entry.bhv==nil then return false end
local o=obj_get_first_with_behavior_id(entry.bhv)
while o~=nil do
local dx,dy,dz=o.oPosX-row[2],o.oPosY-row[3],o.oPosZ-row[4]
if dx*dx+dy*dy+dz*dz<3600 then return true end
o=obj_get_next_with_same_behavior_id(o)
end
return false
end
OF.LOBBY_NAME="oldfart"
OF.store=OF.store or{}
OF.fsb=OF.fsb or{}

do
local B=OF.fsb
B.WINDOW=900
B.URGENT_GAP=30
B.GIVE_UP_AFTER=3
B.BAD_HEADS={"MZ","\127ELF"}
B.owners=B.owners or{}
B.order=B.order or{}
B.marked=B.marked or{}
B.dirty=B.dirty or false
B.urgent=B.urgent or false
B.age=B.age or 0
B.tick=B.tick or 0
B.saves=B.saves or 0
B.calls=B.calls or 0
B.refusedFiles=B.refusedFiles or 0
B.costLast,B.costMost,B.costSum=B.costLast or 0,B.costMost or 0,B.costSum or 0
B.bytes=B.bytes or 0
B.why=B.why or{}

B.immediate=B.immediate or false

local function quiet(work)
local hide=_G.mod_fs_hide_errors
if type(hide)=="function"then pcall(hide,true)end
local ok,result=pcall(work)
if type(hide)=="function"then pcall(hide,false)end
if not ok then return nil end
return result
end
B.quiet=quiet

local function now()
local timer=_G.get_global_timer
if type(timer)=="function"then
local ok,t=pcall(timer)
if ok and type(t)=="number"then return t end
end
return B.tick
end
B.now=now

local function clock()
local f=_G.clock_elapsed_f64
if type(f)=="function"then
local ok,t=pcall(f)
if ok and type(t)=="number"then return t end
end
return nil
end

function B.fs(make)
local get=_G.mod_fs_get
if type(get)~="function"then return nil,"no ModFS in this build"end
local fs=quiet(function()return get()end)
if fs~=nil then return fs end
local lastError=_G.mod_fs_get_last_error
local err=type(lastError)=="function"and quiet(function()return lastError()end)or nil
if type(err)=="string"and err~=""then return nil,err end
if not make then return nil end
local create=_G.mod_fs_create
if type(create)~="function"then return nil,"no ModFS in this build"end
return quiet(function()return create()end)
end

function B.register(name,prepare,saved,refused)
if B.owners[name]==nil then B.order[#B.order+1]=name end
B.owners[name]={prepare=prepare,saved=saved,refused=refused}
return true
end

function B.mark(name,urgent)
B.marked[name]=true
if not B.dirty then B.dirty,B.age=true,0 end
if urgent then B.urgent=true end
if B.immediate and(B.refusals or 0)<B.GIVE_UP_AFTER then B.save("now",true)end
return true
end

function B.check(fs)
local n=tonumber(quiet(function()return fs.numFiles end))or 0
local i,gone=0,0
while i<n do
local path=quiet(function()return fs:get_filename(i)end)
local file=type(path)=="string"and quiet(function()return fs:get_file(path)end)or nil
local bad=false
if file~=nil and(tonumber(quiet(function()return file.size end))or 0)>=4 then
local text=quiet(function()return file.isText end)==true
if text then quiet(function()return file:set_text_mode(false)end)end
quiet(function()return file:rewind()end)
local head=quiet(function()return file:read_bytes(4)end)
if type(head)=="string"then
for _,h in ipairs(B.BAD_HEADS)do
if string.sub(head,1,#h)==h then bad=true end
end
end
if bad then

quiet(function()return file:rewind()end)
local size=tonumber(quiet(function()return file.size end))or 0
local all=quiet(function()return file:read_bytes(size)end)
bad=type(all)~="string"or string.find(all,"[%z\1-\8\14-\31\127]")~=nil
end
quiet(function()return file:rewind()end)
if text then quiet(function()return file:set_text_mode(true)end)end
end
if bad and quiet(function()return fs:delete_file(path)end)then
gone=gone+1
B.refusedFiles=B.refusedFiles+1
B.refusedLast=path
n=n-1
else
i=i+1
end
end
return gone
end

function B.save(why,force)
local t=now()
if not force and B.savedAt~=nil and B.savedAt==t then return false end
local fs,err=B.fs(true)
local marked=B.marked
B.marked={}
B.dirty,B.urgent,B.age=B.owing==true,false,0
local exit=why=="exit"
if fs==nil then
for _,name in ipairs(B.order)do
local o=B.owners[name]
if(marked[name]or exit)and o.refused~=nil then pcall(o.refused,err or"no file system")end
end
return false
end
local part,anything={},next(marked)~=nil
for _,name in ipairs(B.order)do
local o=B.owners[name]
if marked[name]or exit then
local wrote=nil
if o.prepare~=nil then
local ok,answer=pcall(o.prepare,fs)
if not ok then answer=false end
wrote=answer
end
if wrote==false then
if o.refused~=nil then pcall(o.refused,"could not write its files")end
elseif wrote==true or marked[name]then
part[name]=true
anything=true
end
end
end
if not anything then return false end
B.check(fs)
B.calls=B.calls+1
local began=clock()
local function write_out()return quiet(function()return fs:save()end)==true end
local saved=write_out()

local lastError=_G.mod_fs_get_last_error
local firstErr=(not saved and type(lastError)=="function")and quiet(function()return lastError()end)or nil
if not saved and not B.folderMade and(firstErr==nil or firstErr=="")then
B.folderMade=true
local ini=OF.store~=nil and OF.store.ini or nil
if ini~=nil and type(ini.save)=="function"and pcall(ini.save,OF.store.DIR_KEY,"1")then
saved=write_out()
end
end
local ended=clock()

local refusedWhy="the save was refused"
if not saved then
local err=type(lastError)=="function"and quiet(function()return lastError()end)or nil
if type(err)=="string"and err~=""then refusedWhy=refusedWhy..": "..err end
B.refusedWhy=refusedWhy
end
B.savedAt=t
B.why[why]=(B.why[why]or 0)+1
if began~=nil and ended~=nil then
B.costLast=(ended-began)*1000
B.costSum=B.costSum+B.costLast
if B.costLast>B.costMost then B.costMost=B.costLast end
end
B.bytes=tonumber(quiet(function()return fs.totalSize end))or B.bytes
for _,name in ipairs(B.order)do
local o=B.owners[name]
if part[name]then
if saved then
if o.saved~=nil then pcall(o.saved)end
else

B.marked[name]=true
B.dirty=true
if o.refused~=nil then pcall(o.refused,refusedWhy)end
end
end
end
if saved then
B.saves=B.saves+1
B.refusals=0
else
B.refusals=(B.refusals or 0)+1
end
return saved
end

function B.frame()
if not B.dirty then return false end
if B.owing then B.owing=B.spill()end
if next(B.marked)==nil then
if not B.owing then B.dirty=false end
return false
end
local age=B.age+1
B.age=age
B.tick=B.tick+1

if(B.refusals or 0)>=B.GIVE_UP_AFTER then return false end
if age>=B.WINDOW then return B.save("window")end
if B.urgent and(B.savedAt==nil or now()-B.savedAt>=B.URGENT_GAP)then
return B.save("urgent")
end
return false
end

function B.level()
if not B.dirty or next(B.marked)==nil then return false end
if(B.refusals or 0)>=B.GIVE_UP_AFTER then return false end
return B.save("level")
end

function B.exit()
return B.save("exit",true)
end

function B.summary()
local avg=B.calls>0 and B.costSum/B.calls or 0
local line=string.format("%.0f save(s), last %.1f ms, most %.1f ms, mean %.1f ms, %.1f MB",
B.saves,B.costLast,B.costMost,avg,B.bytes/1048576)
if B.refusedFiles>0 then
line=line.."; "..B.refusedFiles.." file(s) taken out before a save (would have emptied it): "
..tostring(B.refusedLast)
end
if B.refusedWhy~=nil then line=line.."; last refusal: "..B.refusedWhy end
return line
end
end

do
local S=OF.store
local B=OF.fsb
local NAMES={"save","save_bool","save_integer","save_number","load",
"load_bool","load_integer","load_number","load_all","exists","remove","clear"}

S.engine=S.engine or{}
S.ini=S.ini or{}
for _,name in ipairs(NAMES)do
if S.engine[name]==nil then S.engine[name]=_G["mod_storage_"..name]end
if S.ini[name]==nil then S.ini[name]=S.engine[name]end
end
local E=S.engine

S.FORM="ofstore1"
S.BIG_FORM="ofbulk1"
S.MARK="store/moved.txt"
S.LAYOUT="2"
S.BACK_KEY="ofstore_back"
S.DIR_KEY="ofstore_dir"
S.BROKE_KEY="ofstore_broke"
S.GONE_HEAD="ofgone_"
S.FILES={settings="store/settings.txt",people="store/people.txt",
moderation="store/moderation.txt",records="store/records.txt",
other="store/other.txt"}

S.ROUTES={
{"set_","settings"},
{"rank","people"},{"vip_","people"},{"perm","settings"},
{"ban_","moderation"},{"sent_","moderation"},{"warn","moderation"},
{"mute","moderation"},{"note","moderation"},
{"ofCoin","records"},{"ofMc","records"},{"ofPz","records"},
{"cabhi_","records"},{"coins_","records"},{"bonus_","records"},
}

S.LEVELS={["store/settings.txt"]=0,["store/moved.txt"]=0}
S.BIG_LEVEL=6
S.LEVEL=1
S.SPILL_PER_FRAME=1
S.MAX_TEXT=1024
S.EMG_HEAD="ofemg"
S.EMG_FORM="1"
S.EMG_TEXT=1000
S.EMG_MAX_KEYS=4096
S.EMG_ANCHOR=12

S.EMG_FILL=750
S.mode=S.mode or"ini"
S.stamp=S.stamp or 0
S.modStamp=S.modStamp or 0
S.saves=S.saves or 0
S.saveCalls=S.saveCalls or 0
S.cleared=S.cleared or 0
S.restored=S.restored or 0
S.fallbackRefused=S.fallbackRefused or 0

local GONE={}
local owe_wake
local st=S.state or{files={},pathOf={},moving=false,owed=nil,owedList=nil,
owedAt=1,dirty=false}
S.state=st

function S.on_fs()
return S.mode=="fs"
end

function S.quiet(work)
return B.quiet(work)
end
local quiet=S.quiet

function S.fs(make)
return B.fs(make)
end

local function escape(text)
return(string.gsub(text,"[\\\n\t\r]",function(c)
if c=="\\"then return"\\\\"elseif c=="\n"then return"\\n"
elseif c=="\t"then return"\\t"end
return"\\r"
end))
end

local function unescape(text)
if string.find(text,"\\",1,true)==nil then return text end
return(string.gsub(text,"\\(.)",function(c)
if c=="n"then return"\n"elseif c=="t"then return"\t"
elseif c=="r"then return"\r"end
return c
end))
end

function S.big_path(key)
if type(key)~="string"then return nil end
local head=string.sub(key,1,2)
if head=="fk"then
if key=="fkindex"then return"builds/index.txt"end
local room=string.match(key,"^fk(%w-a%d+)n$")or string.match(key,"^fk(%w-a%d+)p%d+$")
if room~=nil then return"builds/"..room..".txt"end
elseif head=="lw"then
if key=="lwrooms"then return"builds/index.txt"end
local room=string.match(key,"^lw(%w+a%d+)$")
if room~=nil then return"builds/"..room..".txt"end
elseif string.sub(key,1,10)=="rankaside_"then
return"ranks/set-aside.txt"
elseif string.sub(key,1,5)=="seen_"then
return"people/seen.txt"
end
return nil
end
local BIG_FIXED={"ranks/set-aside.txt","people/seen.txt"}

local function big(path)
return string.sub(path,1,7)=="builds/"or path=="ranks/set-aside.txt"or path=="people/seen.txt"
end
S.is_big=big

local function form_of(path)
if big(path)then return S.BIG_FORM end
return S.FORM
end

local function level_of(path)
local level=S.LEVELS[path]
if level~=nil then return level end
if big(path)then return S.BIG_LEVEL end
return S.LEVEL
end

function S.parse(text)
if type(text)~="string"then return nil end
local map,first={},true
for line in string.gmatch(text,"([^\n]*)\n?")do
if first then
if line~=S.FORM and line~=S.BIG_FORM then return nil end
first=false
elseif line~=""then
local key,value=string.match(line,"^([^\t]+)\t(.*)$")
if key~=nil then map[key]=unescape(value)end
end
end
if first then return nil end
return map
end

local function read_text(fs,path)
local file=quiet(function()return fs:get_file(path)end)
if file==nil then return nil end
quiet(function()return file:set_text_mode(true)end)
quiet(function()return file:rewind()end)
local text=quiet(function()return file:read_string()end)
return type(text)=="string"and text or""
end
S.read_text=read_text

local function write_text(fs,path,text)
local file=quiet(function()return fs:get_file(path)end)
if file==nil then file=quiet(function()return fs:create_file(path,true)end)end
if file==nil then return false end
quiet(function()return file:set_text_mode(true)end)
quiet(function()return file:set_compression(level_of(path))end)
quiet(function()return file:rewind()end)
local size=tonumber(quiet(function()return file.size end))or 0
if size>0 then quiet(function()return file:erase(size)end)end
quiet(function()return file:rewind()end)
return quiet(function()return file:write_string(text)end)==true
end

local function route(key)
local path=st.pathOf[key]
if path~=nil then return path end
path=S.big_path(key)
if path==nil then
path=S.FILES.other
for _,r in ipairs(S.ROUTES)do
if string.sub(key,1,#r[1])==r[1]then path=S.FILES[r[2]]break end
end
end
st.pathOf[key]=path
return path
end
S.route=route

local MODERATION={}
local function moderation_file(path)
return path==S.FILES.people or path==S.FILES.moderation
end

local file_of
local function settle_strays(path,f)
for key,value in pairs(f.map)do
local home=route(key)
if home~=path then
f.map[key]=nil
f.dirty=true
local h=file_of(home)
if h.map[key]==nil then
h.map[key]=value
h.dirty=true
end
st.dirty=true
end
end
end

file_of=function(path)
local f=st.files[path]
if f~=nil then return f end
f={map={},dirty=false,loaded=true}
st.files[path]=f
if S.mode=="fs"then
local text=st.raw~=nil and st.raw[path]or nil
if st.raw~=nil then st.raw[path]=nil end
if text==nil then
local fs=S.fs(false)
text=fs~=nil and read_text(fs,path)or nil
end
if text~=nil and text~=""then
local map=S.parse(text)
if map==nil then

f.broken=true
S.brokenFiles=(S.brokenFiles or 0)+1
else
f.map=map
end
end
S.loads=(S.loads or 0)+1
S.loadLog=S.loadLog or{}
S.loadLog[#S.loadLog+1]=path
if not f.broken then settle_strays(path,f)end
local waiting=st.afterLoad~=nil and st.afterLoad[path]or nil
if waiting~=nil then
st.afterLoad[path]=nil
for _,fn in ipairs(waiting)do pcall(fn)end
end
end
return f
end
S.file_of=file_of

function S.loaded(path)
return st.files[path]~=nil
end

st.afterLoad=st.afterLoad or{}
function S.after_load(name,fn)
local path=S.FILES[name]
if path==nil or type(fn)~="function"then return false end
if S.mode~="fs"or st.files[path]~=nil then
pcall(fn)
return true
end
local list=st.afterLoad[path]or{}
list[#list+1]=fn
st.afterLoad[path]=list
return true
end

local function every_path(fs)
local list={}
for _,path in pairs(S.FILES)do list[#list+1]=path end
for _,path in ipairs(BIG_FIXED)do list[#list+1]=path end
local seen={}
for _,path in ipairs(list)do seen[path]=true end
if fs~=nil then
local n=tonumber(quiet(function()return fs.numFiles end))or 0
for i=0,n-1 do
local name=quiet(function()return fs:get_filename(i)end)
if type(name)=="string"and string.sub(name,1,7)=="builds/"and not seen[name]then
seen[name]=true
list[#list+1]=name
end
end
end
for path in pairs(st.files)do
if not seen[path]then seen[path]=true list[#list+1]=path end
end
table.sort(list)
return list
end

function S.load_everything()
if S.mode~="fs"then return 0 end
local n=0
for _,path in ipairs(every_path(S.fs(false)))do
if st.files[path]==nil then file_of(path)n=n+1 end
end
return n
end

local function valid_key(key)
return type(key)=="string"and key~=""and#key<=S.MAX_TEXT
and string.find(key,"[%z\1-\31%[%]=\128-\255]")==nil
end
local function valid_value(value)
return type(value)=="string"and value~=""
and string.find(value,"[%z\1-\31\128-\255]")==nil
end
S.valid_key,S.valid_value=valid_key,valid_value

local function touch(path,f)
f.dirty=true
st.dirty=true
S.stamp=S.stamp+1
local urgent=moderation_file(path)
if urgent then S.modStamp=S.modStamp+1 end
B.mark("store",urgent)
end

local function owed(key)
local o=st.owed
if o==nil then return nil end
return o[key]
end
local function owe_drop(key)
local o=st.owed
if o~=nil and type(key)=="string"then o[key]=nil end
end

local function text_of(key)
if type(key)~="string"then return nil end
return file_of(route(key)).map[key]
end

function S.load(key,...)
if S.mode~="fs"then
local o=owed(key)
if o~=nil then
if o==GONE then return(...)end
return o
end
return S.ini.load(key,...)
end
local v=text_of(key)
if v==nil then return(...)end
return v
end

local function as_integer(text)
local digits=string.match(text,"^%s*([%+%-]?%d+)")
if digits==nil then return 0 end
return math.floor(tonumber(digits)or 0)
end

local function as_number(text)
local n=tonumber(text)
if n~=nil then return n end
local head=string.match(text,"^%s*([%+%-]?%d*%.?%d*[eE][%+%-]?%d+)")
or string.match(text,"^%s*([%+%-]?%d*%.?%d*)")
return tonumber(head or"")or 0
end

local function owed_or_fs(key)
local o=owed(key)
if o~=nil then return true,(o~=GONE)and o or nil end
return false,nil
end

function S.load_integer(key,...)
local v
if S.mode~="fs"then
local hit,text=owed_or_fs(key)
if not hit then return S.ini.load_integer(key,...)end
v=text
else
v=text_of(key)
end
if v==nil then
local d=...
if d==nil then return 0 end
return d
end
return as_integer(v)
end

function S.load_number(key,...)
local v
if S.mode~="fs"then
local hit,text=owed_or_fs(key)
if hit then
v=text
elseif S.ini.load_number~=nil then
return S.ini.load_number(key,...)
else

v=S.ini.load(key)
end
else
v=text_of(key)
end
if v==nil then
local d=...
if d==nil then return 0 end
return d
end
return as_number(v)
end

function S.load_bool(key,...)
local v
if S.mode~="fs"then
local hit,text=owed_or_fs(key)
if not hit then return S.ini.load_bool(key,...)end
v=text
else
v=text_of(key)
end
if v==nil then
local d=...
if d==nil then return false end
return d
end
return v=="true"
end

function S.exists(key,...)
if S.mode~="fs"then
local hit,text=owed_or_fs(key)
if not hit then return S.ini.exists(key,...)end
return text~=nil
end
return text_of(key)~=nil
end

function S.load_all(...)
if S.mode~="fs"then
local all=S.ini.load_all(...)
if st.owed==nil then return all end
local out={}
for key,text in pairs(all or{})do out[key]=text end
for key,o in pairs(st.owed)do
if o==GONE then out[key]=nil else out[key]=o end
end
return out
end
S.load_everything()
local out={}
for _,f in pairs(st.files)do
for key,text in pairs(f.map)do out[key]=text end
end
return out
end

function S.load_prefix(head)
head=tostring(head or"")
local out={}
if S.mode~="fs"then
for key,text in pairs(S.load_all()or{})do
if string.sub(key,1,#head)==head then out[key]=text end
end
return out
end
local paths={}
local function want(path)paths[path]=true end
local routed=false
for _,r in ipairs(S.ROUTES)do
local h=r[1]
if string.sub(head,1,#h)==h then
if not routed then want(S.FILES[r[2]])end
routed=true
elseif string.sub(h,1,#head)==head then
want(S.FILES[r[2]])
end
end
if not routed then want(S.FILES.other)end
local function under(h)return string.sub(head,1,#h)==h or string.sub(h,1,#head)==head end
if under("rankaside_")then want("ranks/set-aside.txt")end
if under("seen_")then want("people/seen.txt")end
if under("fk")or under("lw")then
for _,path in ipairs(every_path(S.fs(false)))do
if string.sub(path,1,7)=="builds/"then want(path)end
end
end
for path in pairs(paths)do
for key,text in pairs(file_of(path).map)do
if string.sub(key,1,#head)==head then out[key]=text end
end
end
return out
end

function S.load_file_keys(name)
local out={}
if S.mode~="fs"then
for key,text in pairs(S.load_all()or{})do out[key]=text end
return out
end
local path=S.FILES[name]
if path==nil then return out end
for key,text in pairs(file_of(path).map)do out[key]=text end
return out
end

function S.count()
local n=0
for _,f in pairs(st.files)do
for _ in pairs(f.map)do n=n+1 end
end
for _,text in pairs(st.raw or{})do
local _,lines=string.gsub(text,"\n","")
n=n+math.max(0,lines-1)
end
return n
end

function S.save(key,...)
if S.mode~="fs"then
owe_drop(key)
if S.goneKeys~=nil and S.goneKeys[key]then S.unmark(key)end
return S.ini.save(key,...)
end
local value=...
if type(value)=="number"then value=tostring(value)end
if not valid_key(key)or not valid_value(value)then return false end
local path=route(key)
local f=file_of(path)
if f.broken then return false end
if f.map[key]==value then return true end
f.map[key]=value
touch(path,f)
return true
end

function S.save_integer(key,...)
if S.mode~="fs"then
owe_drop(key)
if S.goneKeys~=nil and S.goneKeys[key]then S.unmark(key)end
return S.ini.save_integer(key,...)
end
local n=...
if type(n)~="number"then return false end
return S.save(key,string.format("%.0f",math.floor(n)))
end

function S.save_number(key,...)
if S.mode~="fs"then
owe_drop(key)
if S.goneKeys~=nil and S.goneKeys[key]then S.unmark(key)end
return S.ini.save_number(key,...)
end
local n=...
if type(n)~="number"then return false end
return S.save(key,string.format("%f",n))
end

function S.save_bool(key,...)
if S.mode~="fs"then
owe_drop(key)
if S.goneKeys~=nil and S.goneKeys[key]then S.unmark(key)end
return S.ini.save_bool(key,...)
end
local flag=...
return S.save(key,flag and"true"or"false")
end

function S.remove(key,...)
if S.mode~="fs"then
local o=owed(key)
owe_drop(key)
local done=S.ini.remove(key,...)
if S.copyInIni then S.tombstone(key)end

if o~=nil and o~=GONE then return true end
return done
end
if not valid_key(key)then return false end
local path=route(key)
local f=file_of(path)
if f.broken or f.map[key]==nil then return false end
f.map[key]=nil
touch(path,f)
return true
end

function S.clear(...)
if S.mode~="fs"then
st.owed,st.owedList=nil,nil
return S.ini.clear(...)
end
if OF.util~=nil and type(OF.util.forget_pending)=="function"then OF.util.forget_pending()end
S.load_everything()
local had=false
for path,f in pairs(st.files)do
if next(f.map)~=nil then had=true end
if not f.broken then
f.map={}
touch(path,f)
end
end
return had
end

for _,name in ipairs(NAMES)do _ENV["mod_storage_"..name]=S[name]end

local function serialize(path,map)
local out,n={form_of(path)},1
for key,value in pairs(map)do
n=n+1
out[n]=key.."\t"..escape(value)
end
return table.concat(out,"\n").."\n"
end

local function notify_fallback()
if OF.notify~=nil and type(OF.notify.show)=="function"then
pcall(OF.notify.show,"File storage would not save - settings stay in the save file","warn",8)
end
end

local function emergency_key(key)
return key==S.EMG_HEAD or string.sub(key,1,#S.EMG_HEAD+1)==S.EMG_HEAD.."_"
end
S.emergency_key=emergency_key

local function gone_key(key)
return string.sub(key,1,#S.GONE_HEAD)==S.GONE_HEAD
end
S.gone_key=gone_key
S.trimming=S.trimming or 0
function S.tombstone(key)
if(S.trimming or 0)>0 or type(key)~="string"or gone_key(key)or emergency_key(key)then return false end
if not moderation_file(route(key))or#key+#S.GONE_HEAD>S.MAX_TEXT then return false end
if type(S.ini.save)~="function"then return false end
S.goneKeys=S.goneKeys or{}
S.goneKeys[key]=true
return pcall(S.ini.save,S.GONE_HEAD..key,"1")
end

function S.unmark(key)
if S.goneKeys~=nil then S.goneKeys[key]=nil end
if type(S.ini.remove)=="function"then pcall(S.ini.remove,S.GONE_HEAD..key)end
end

function S.trim(work,...)
S.trimming=(S.trimming or 0)+1
local ok,a,b=pcall(work,...)
S.trimming=S.trimming-1
if not ok then error(a,0)end
return a,b
end

function S.fall_back(why,now)
S.why=why
local was=S.mode
if was=="fs"then pcall(S.load_everything)end
S.mode="ini"
if was~="fs"then return false end

S.copyInIni=S.emgChunks~=nil or nil
local ok,all=pcall(E.load_all)
if not ok or type(all)~="table"then all={}end
local values={}
for _,f in pairs(st.files)do
for key,value in pairs(f.map)do values[key]=value end
end
local list,owing={},{}
for key,value in pairs(values)do
if all[key]~=value then owing[key]=value;list[#list+1]=key end
end
for key in pairs(all)do
if values[key]==nil and key~=S.BACK_KEY and key~=S.DIR_KEY and key~=S.BROKE_KEY
and not emergency_key(key)and not gone_key(key)then
owing[key]=GONE
list[#list+1]=key
end
end
table.sort(list)
st.files,st.raw,st.dirty,st.moving={},nil,false,false
st.owed,st.owedList,st.owedAt=owing,list,1
if#list==0 then st.owed,st.owedList=nil,nil end
owe_wake()
if now then
while st.owed~=nil do S.spill_step()end
end
return true
end

function S.spill_step()
local list=st.owedList
if list==nil then return false end
local key=list[st.owedAt]
st.owedAt=st.owedAt+1
if key==nil then
st.owed,st.owedList=nil,nil
return false
end
local o=st.owed[key]
if o==nil then return true end
st.owed[key]=nil
local landed
if o==GONE then
S.ini.remove(key)
landed=true
elseif OF.util~=nil and type(OF.util.store)=="function"then
landed=OF.util.store(key,o)
else
landed=S.ini.save(key,o)
end
if landed==false then
S.fallbackRefused=S.fallbackRefused+1
S.fallbackRefusedKey=key
end
if list[st.owedAt]==nil then st.owed,st.owedList=nil,nil end
return true
end

B.spill=function()
if st.owed==nil then return false end
for _=1,S.SPILL_PER_FRAME do S.spill_step()end
return st.owed~=nil
end
owe_wake=function()
if st.owed~=nil then B.owing,B.dirty=true,true end
end

local function refused(why)
if S.mode~="fs"then return false end
S.fall_back(why,false)
if type(S.ini.save)=="function"then pcall(S.ini.save,S.BACK_KEY,"1")end
notify_fallback()
return false
end
S.refused=refused

local function prepare(fs)
if S.mode~="fs"or not st.dirty then return nil end
local wrote={}
for path,f in pairs(st.files)do
if(f.dirty or st.moving)and not f.broken then
local text
if next(f.map)==nil and big(path)then

if quiet(function()return fs:get_file(path)end)~=nil then
quiet(function()return fs:delete_file(path)end)
end
else
text=serialize(path,f.map)
if not write_text(fs,path,text)then refused("could not write "..path)return false end
wrote[path]=text
end
f.dirty=false
end
end
if st.moving or st.layoutOwed then
local mark=S.FORM.."\nmoved\t"..tostring(S.movedKeys or 0).."\nlayout\t"..S.LAYOUT.."\n"
if not write_text(fs,S.MARK,mark)then refused("could not write the mark")return false end
wrote[S.MARK]=mark
st.layoutOwed=false
end
if st.moving then
for path,text in pairs(wrote)do
if read_text(fs,path)~=text then refused("did not read back "..path)return false end
end
end
st.dirty=false
S.saveCalls=S.saveCalls+1
return true
end

local function saved()
if S.mode~="fs"then return end
if st.moving then
st.moving=false
if S.backed and type(S.ini.remove)=="function"then pcall(S.ini.remove,S.BACK_KEY)end

if S.overBroken and type(S.ini.remove)=="function"then pcall(S.ini.remove,S.BROKE_KEY)end
S.backed,S.overBroken=nil,nil
end
S.saves=S.saves+1
if OF.util~=nil then OF.util.storeWrites=(OF.util.storeWrites or 0)+1 end
end

B.register("store",prepare,saved,refused)

function S.flush()
if S.mode~="fs"or not st.dirty then return false end
B.mark("store")
return B.save("now",true)
end

function S.frame()
return B.frame()
end

local function emg_escape(text)
return(string.gsub(text,"[\\|=%c\127-\255]",function(c)
return string.format("\\%02X",string.byte(c))
end))
end
local function emg_unescape(text)
return(string.gsub(text,"\\(%x%x)",function(h)return string.char(tonumber(h,16))end))
end

local function hash(s)
local h=5381
for i=1,#s do h=(h*33+string.byte(s,i))%4294967296 end
return h
end
S.emg_hash=hash

local function now_seconds()
local f=_G.get_time
if type(f)=="function"then
local ok,t=pcall(f)
if ok and type(t)=="number"then return t end
end
return 0
end

function S.moderation_values()
local out={}
for _,path in ipairs({S.FILES.people,S.FILES.moderation})do
for key,value in pairs(file_of(path).map)do out[key]=value end
end
return out
end

local function stage_keys(values,stage,now)
local list={}
if stage==1 then
for key,value in pairs(values)do
if string.sub(key,1,5)=="sent_"then
local ends=tonumber(string.match(value,"^1|(%-?%d+)|"))
if ends~=nil and ends>0 and ends<now then list[#list+1]=key end
elseif string.sub(key,1,5)=="mute_"then
local ends=tonumber(string.match(value,"^2|%-?%d+|(%-?%d+)|"))
if ends~=nil and ends>0 and ends<now then list[#list+1]=key end
end
end
elseif stage==2 then
local dated={}
for key,value in pairs(values)do
if string.sub(key,1,5)=="warn_"or string.sub(key,1,5)=="note_"
or string.sub(key,1,6)=="noten_"then
local at=0
for n in string.gmatch(value,"%d%d%d%d%d%d%d%d%d%d+")do
local v=tonumber(n)or 0
if v>at then at=v end
end
dated[#dated+1]={key=key,at=at}
end
end
table.sort(dated,function(a,b)
if a.at~=b.at then return a.at<b.at end
return a.key<b.key
end)
for _,d in ipairs(dated)do list[#list+1]=d.key end
elseif stage==3 then
for key,value in pairs(values)do
if string.sub(key,1,8)=="rankend_"then
local ends=tonumber(value)
if ends~=nil and ends>0 and ends<now then
local id=string.sub(key,9)
list[#list+1]=key
list[#list+1]="rank_"..id
list[#list+1]="rankwho_"..id
end
end
end
table.sort(list)
end
return list
end
S.emg_stage_keys=stage_keys

local function chunk(values)
local keys={}
for key in pairs(values)do keys[#keys+1]=key end
table.sort(keys)
local chunks,open,n={},{},0
local function close()
if n>0 then chunks[#chunks+1]=table.concat(open)end
open,n={},0
end
for _,key in ipairs(keys)do
local entry=emg_escape(key).."="..emg_escape(values[key]).."|"
while#entry>0 do
local room=S.EMG_TEXT-n
if room<=0 then close()room=S.EMG_TEXT end
local piece=string.sub(entry,1,room)
open[#open+1]=piece
n=n+#piece
entry=string.sub(entry,#piece+1)
end
if n>=S.EMG_FILL and hash(key)%S.EMG_ANCHOR==0 then close()end
end
close()
return chunks
end
S.emg_chunk=chunk

local function unchunk(chunks)
local out={}
local stream=table.concat(chunks)
for entry in string.gmatch(stream,"([^|]*)|")do
local key,value=string.match(entry,"^([^=]*)=(.*)$")
if key~=nil and key~=""then out[emg_unescape(key)]=emg_unescape(value)end
end
return out
end
S.emg_unchunk=unchunk

function S.emergency_read(all)
local head=all[S.EMG_HEAD]
if type(head)~="string"then return nil end
local form,n,sum=string.match(head,"^(%d+)|(%d+)|(%d+)$")
n=tonumber(n)
if form~=S.EMG_FORM or n==nil then return nil end
local chunks={}
for i=1,n do
local c=all[S.EMG_HEAD.."_"..i]
if type(c)~="string"then return nil end
chunks[i]=c
end
if hash(table.concat(chunks))~=tonumber(sum)then return nil end
return unchunk(chunks),chunks
end

function S.emergency_write(force)
if S.mode~="fs"or type(S.ini.save)~="function"then return 0 end

if not force and(S.emgOtherKeys or 0)>0 then return 0 end
if not force and S.emgStamp==S.modStamp and S.emgChunks~=nil then return 0 end
local values=S.moderation_values()
local chunks=chunk(values)
local budget=S.EMG_MAX_KEYS-1-(S.emgOtherKeys or 0)
local trimmed={0,0,0}
local now=now_seconds()
local stage=1
while#chunks>budget and stage<=3 do
local drop=stage_keys(values,stage,now)
local i=1
while#chunks>budget and i<=#drop do

local step=math.max(1,(#drop-i+1)//10)
for k=i,math.min(#drop,i+step-1)do
if values[drop[k]]~=nil then
values[drop[k]]=nil
trimmed[stage]=trimmed[stage]+1
end
end
i=i+step
chunks=chunk(values)
end
stage=stage+1
end
S.emgTrimmed=trimmed
S.emgOver=#chunks>budget
if S.emgOver then

while#chunks>budget do chunks[#chunks]=nil end
end
local had=S.emgChunks or{}
local wrote=0
for i,c in ipairs(chunks)do
if had[i]~=c then
local ok,landed=pcall(S.ini.save,S.EMG_HEAD.."_"..i,c)
if ok and landed then wrote=wrote+1 else chunks.failed=true end
end
end
local head=S.EMG_FORM.."|"..#chunks.."|"..string.format("%.0f",hash(table.concat(chunks)))
if chunks.failed then

S.emgChunks,S.emgWrites=nil,(S.emgWrites or 0)+wrote
return wrote
end
if had.head~=head then
local ok,landed=pcall(S.ini.save,S.EMG_HEAD,head)
if ok and landed then wrote=wrote+1 end
end
chunks.head=head
S.emgChunks=chunks
S.emgStamp=S.modStamp
S.emgWrites=(S.emgWrites or 0)+wrote
return wrote
end

function S.emergency_summary()
local c=S.emgChunks
local line=c~=nil and(tostring(#c).." chunk(s)")or"none yet"
local t=S.emgTrimmed
if t~=nil and(t[1]+t[2]+t[3])>0 then
line=line..string.format("; over the save file's 4096 keys: left out %.0f expired jail(s)/mute(s), "
.."%.0f old warning(s) or note(s), %.0f expired timed rank key(s)",t[1],t[2],t[3])
end
if S.emgOver then line=line.."; STILL OVER: bans and permanent ranks cut at the end"end
if S.restored>0 then line=line.."; restored "..S.restored.." value(s) from it at this start"end
return line
end

function S.boot()
st.files,st.pathOf,st.raw={},{},nil
st.dirty,st.moving,st.layoutOwed=false,false,false
st.owed,st.owedList,st.owedAt=nil,nil,1
S.mode,S.why,S.movedKeys,S.backed,S.overBroken="ini",nil,nil,nil,nil
S.copyInIni=nil
S.emgChunks,S.emgStamp,S.emgOtherKeys,S.emgTrimmed,S.emgOver=nil,nil,0,nil,nil
S.loadLog,S.loads={},0
local okAll,all=false,nil
if type(E.load_all)=="function"then okAll,all=pcall(E.load_all)end
if not okAll or type(all)~="table"then all={}end
local copy,copyChunks=S.emergency_read(all)
local others=0
S.goneKeys=nil
for key in pairs(all)do
if not emergency_key(key)and key~=S.DIR_KEY then others=others+1 end
if type(key)=="string"and gone_key(key)then
S.goneKeys=S.goneKeys or{}
S.goneKeys[string.sub(key,#S.GONE_HEAD+1)]=true
end
end
local fs,err=S.fs(false)
if fs==nil and err~=nil and all[S.BROKE_KEY]~=nil and type(_G.mod_fs_create)=="function"then

fs=quiet(function()return _G.mod_fs_create()end)
if fs~=nil then err,S.overBroken=nil,true end
end
if fs==nil and err~=nil then
S.why=err

if _G.mod_fs_get~=nil and type(S.ini.save)=="function"then
pcall(S.ini.save,S.BACK_KEY,"1")
if all[S.BROKE_KEY]==nil then pcall(S.ini.save,S.BROKE_KEY,"1")end
end
S.copyInIni=copy~=nil or nil
if copy~=nil then
local list,owing={},{}
for key,value in pairs(copy)do

if all[key]==nil and all[S.GONE_HEAD..key]==nil then
owing[key]=value list[#list+1]=key
end
end
table.sort(list)
if#list>0 then
st.owed,st.owedList,st.owedAt=owing,list,1
owe_wake()
S.restored=#list
end
end
return false
end
local backed=all[S.BACK_KEY]~=nil
local markText=fs~=nil and read_text(fs,S.MARK)or nil
local mark=S.parse(markText)
if mark~=nil and mark.moved~=nil and not backed then

st.raw={}
for _,path in pairs(S.FILES)do
local text=read_text(fs,path)
if text~=nil and text~=""then
if S.parse(string.match(text,"^[^\n]*\n?"))==nil then
st.files,st.raw={},nil
S.why="unreadable "..path
return false
end
st.raw[path]=text
end
end
S.mode="fs"
file_of(S.FILES.settings)
if mark.layout~=S.LAYOUT then

for _,path in pairs(S.FILES)do file_of(path)end
for _,path in ipairs(BIG_FIXED)do file_of(path)end
st.layoutOwed,st.dirty=true,true
B.mark("store")
end

if copyChunks~=nil then
copyChunks.head=all[S.EMG_HEAD]
S.emgChunks=copyChunks
end
if others>0 and type(S.ini.clear)=="function"then
if pcall(S.ini.clear)then
S.cleared=S.cleared+1
S.emgChunks,S.goneKeys=nil,nil
S.emergency_write(true)
end
elseif S.emgChunks~=nil then
S.emgStamp=S.modStamp
end
return true
end

S.mode="fs"
local n=0
for key,value in pairs(all)do
if key~=S.BACK_KEY and key~=S.DIR_KEY and key~=S.BROKE_KEY and not emergency_key(key)
and type(key)=="string"and not gone_key(key)
and type(value)=="string"and value~=""then
local path=route(key)
file_of(path).map[key]=value
n=n+1
end
end
if copy~=nil then
local back=0
for key,value in pairs(copy)do
local f=file_of(route(key))

if f.map[key]==nil and all[S.GONE_HEAD..key]==nil then f.map[key]=value back=back+1 end
end
S.restored=back
end
for _,path in pairs(S.FILES)do file_of(path).dirty=true end
for _,f in pairs(st.files)do f.dirty=true end
S.emgOtherKeys=others
S.movedKeys,S.backed=n,backed or nil
st.dirty,st.moving=true,true
B.mark("store",true)
return true
end

function S.use_ini(why)
if S.mode=="fs"then return S.fall_back(why or"asked",true)end
S.why=why or"asked"
return false
end

function S.reset_state()
st.files,st.pathOf,st.raw={},{},nil
st.dirty,st.moving,st.layoutOwed=false,false,false
st.owed,st.owedList,st.owedAt=nil,nil,1
S.mode="ini"
B.marked,B.dirty,B.urgent,B.age,B.owing={},false,false,0,false
end

function S.exit()
local saved=B.exit()
S.emergency_write(false)
return saved
end

function S.level()
local saved=B.level()
S.emergency_write(false)
return saved
end

if not S.booted then
S.booted=true
local ok=pcall(S.boot)
if not ok then S.mode="ini"end
end
end

OF.SAVE_RENAMES={
version=2,
sweep=false,
modes={smash="knockout",ttt="turncoat",hexagone="lasttile",supersonic="turbosoccer",
logroll="drumroll"},
arenas={supersonicpark="turbodome"},

levelIds={cSupersonicPark="cTurboDome",of_supersonicpark="of_turbodome"},
powerups={hookshot="grapplehook",chu="crawlbomb",flashnut="flashbang",
gustjar="suctionjar",pegasus="dashboots",fludd="waterpack"},

options={rocketarena={pickups={quake3="timed"}}},

names={["Supersonic Park"]="Turbo Dome",["Supersonic Soccer"]="Turbo Soccer",
["Wanted!"]="Most Wanted",["Quake 3's way"]="timed and announced",
["Creeper"]="Fuse Walker",["Log Roll"]="Drum Roll"},
}
OF.savemig=OF.savemig or{}
do
local mig=OF.savemig
local R=OF.SAVE_RENAMES
mig.MARK="savemig"
mig.BACKUP="svm1."
mig.MADE="svm1._made"
mig.PART=1000
mig.EVENINGS=5

function mig.mode(k)return R.modes[k]or k end
function mig.arena(k)return R.arenas[k]or k end
function mig.powerup(k)return R.powerups[k]or k end

function mig.record_cat(cat)
if type(cat)~="string"then return cat end
local mode,rest=string.match(cat,"^m%.([%w_]+)(.*)$")
if mode==nil then return cat end
local place=string.match(rest,"^%.fast%.([%w_]+)$")
if place~=nil then rest=".fast."..mig.arena(place)end
return"m."..mig.mode(mode)..rest
end

function mig.text(text)
if type(text)~="string"then return text end
for old,new in pairs(R.names)do
local at=string.find(text,old,1,true)
while at~=nil do
text=string.sub(text,1,at-1)..new..string.sub(text,at+#old)
at=string.find(text,old,at+#new,true)
end
end
return text
end
mig.record_label=mig.text

local function level_ids(text)
for old,new in pairs(R.levelIds)do
local at=string.find(text,old,1,true)
while at~=nil do
text=string.sub(text,1,at-1)..new..string.sub(text,at+#old)
at=string.find(text,old,at+#new,true)
end
end
return text
end
mig.level_ids=level_ids

local function tokens(text,sep,map)
local out={}
for piece in string.gmatch(text,"[^"..sep.."]+")do out[#out+1]=map(piece)end
return table.concat(out,sep)
end
local function arena_list(text)return tokens(text,",",mig.arena)end

local function plan_row(row)
local mode,arena,rest=string.match(row,"^([^;]*);([^;]*)(.*)$")
if mode==nil then return row end
return mig.mode(mode)..";"..mig.arena(arena)..rest
end
local function plan(text)return tokens(text,"|",plan_row)end
local function evening(text)
local name,rest=string.match(text,"^([^|]*)|(.*)$")
if name==nil then return text end
return name.."|"..plan(rest)
end

local function powerup_piece(piece)
local key,tail=string.match(piece,"^([^=]+)(.*)$")
if key==nil then return piece end
return mig.powerup(key)..tail
end
local function powerup_line(text)return tokens(text,",",powerup_piece)end

local function mode_piece(piece)
local mode,opt,value=string.match(piece,"^([^:=]+):([^:=]+)=(.*)$")
if mode==nil then return piece end
mode=mig.mode(mode)
local map=(R.options[mode]or{})[opt]
return mode..":"..opt.."="..((map~=nil and map[value])or value)
end
local function mode_line(text)return tokens(text,",",mode_piece)end
local function slots(text)return tokens(text,",",mig.powerup)end
mig.rewrite={plan=plan,evening=evening,powerup_line=powerup_line,
mode_line=mode_line,slots=slots,arena_list=arena_list}

local function keep_read(all,key)
local head=all[key]
if type(head)~="string"then return nil end
local count,first=string.match(head,"^(%d+)|(.*)$")
count=tonumber(count)
if count==nil or count<1 then return nil end
local out={first}
for i=2,count do
local piece=all[key.."_"..i]
if type(piece)~="string"or piece==""then return nil end
out[#out+1]=piece
end
return table.concat(out),count
end
local function keep_split(key,text)
local list,count={},math.ceil(#text/mig.PART)
for i=1,count do
local piece=string.sub(text,(i-1)*mig.PART+1,i*mig.PART)
if i==1 then list[1]={key,count.."|"..piece}
else list[i]={key.."_"..i,piece}end
end
return list
end
mig.keep_read,mig.keep_split=keep_read,keep_split

local function backend()
local B={}
B.load_all=OF.store.load_all
B.save=OF.store.save
B.remove=OF.store.remove
B.load=OF.store.load
if type(B.load_all)~="function"or type(B.save)~="function"
or type(B.remove)~="function"or type(B.load)~="function"then
return nil
end
return B
end

function mig.run(force)
local B=backend()
if B==nil then return nil,"no storage"end
if not force and(tonumber(B.load(mig.MARK,"0"))or 0)>=R.version then return false end
local ok,all=pcall(B.load_all)
if not ok or type(all)~="table"then return nil,"unreadable"end
local count=0
for _ in pairs(all)do count=count+1 end
local rep={copied=0,rewritten=0,moved=0,refused=0,merged=0}
mig.report=rep
if count==0 then return false end
local made,failed={},false

local function put(key,value)
if B.save(key,value)then all[key]=value;return true end
return false
end

local function rewrite(key,value)
if value==all[key]then return end
local back=mig.BACKUP..key
if all[back]==nil and not put(back,all[key])then rep.refused=rep.refused+1 end
if put(key,value)then rep.rewritten=rep.rewritten+1
else rep.refused=rep.refused+1;failed=true end
end

local function carry(old,new,value,merge)
if all[new]~=nil then
if merge==nil then return end
local merged=merge(all[new],value)
if merged~=all[new]then
rewrite(new,merged)
rep.merged=rep.merged+1
end
return
end
if put(new,value)then
made[#made+1]=new
rep.copied=rep.copied+1
elseif B.remove(old)and(function()all[old]=nil;return put(new,value)end)()then
rep.moved=rep.moved+1
else
rep.refused=rep.refused+1;failed=true
end
end
local function merge_lists(have,came)
local out,seen={},{}
for _,list in ipairs({have,came})do
for k in string.gmatch(list,"[^,]+")do
if not seen[k]and#out<3 then seen[k]=true;out[#out+1]=k end
end
end
return table.concat(out,",")
end
local function merge_max(have,came)
local a,b=tonumber(have),tonumber(came)
if a==nil or b==nil then return have end
return tostring(math.max(a,b))
end
local function merge_or(have,came)
local a,b=math.floor(tonumber(have)or 0),math.floor(tonumber(came)or 0)
local out,bit=0,1
while a>0 or b>0 do
if a%2==1 or b%2==1 then out=out+bit end
a,b,bit=a//2,b//2,bit*2
end
return tostring(out)
end

local keys={}
for k in pairs(all)do keys[#keys+1]=k end
table.sort(keys)
for _,key in ipairs(keys)do
local value=all[key]
if type(value)=="string"and string.sub(key,1,#mig.BACKUP)~=mig.BACKUP then
local mode=string.match(key,"^arenafor_([%w_]+)$")
local lockM=string.match(key,"^lock_m%.([%w_]+)$")
local lockP=string.match(key,"^lock_p%.([%w_]+)$")
local coins=string.match(key,"^coins_([%w_]+)$")
local bonus=string.match(key,"^bonus_([%w_]+)$")

local trail,chunk=string.match(key,"^trail_([%a]+)(.*)$")
if trail~=nil and not(chunk==""or string.match(chunk,"^_%d+$"))then trail=nil end
if mode~=nil then
local list=arena_list(value)
if R.modes[mode]~=nil then
carry(key,"arenafor_"..R.modes[mode],list,merge_lists)
else
rewrite(key,list)
end
elseif lockM~=nil and R.modes[lockM]~=nil then
carry(key,"lock_m."..R.modes[lockM],value)
elseif lockP~=nil and R.powerups[lockP]~=nil then
carry(key,"lock_p."..R.powerups[lockP],value)
elseif coins~=nil and R.arenas[coins]~=nil then
carry(key,"coins_"..R.arenas[coins],value,merge_max)
elseif bonus~=nil and R.arenas[bonus]~=nil then
carry(key,"bonus_"..R.arenas[bonus],value,merge_or)
elseif trail~=nil and R.arenas[trail]~=nil then
carry(key,"trail_"..R.arenas[trail]..chunk,value)
elseif key=="trail_last"then
rewrite(key,mig.arena(value))
elseif key=="queue_plan"then
rewrite(key,plan(value))
elseif string.match(key,"^queue_evening%d+$")then
rewrite(key,evening(value))
elseif key=="quick_slots"then
rewrite(key,slots(value))
else

local newKey=level_ids(key)
local newValue=level_ids(value)
if newKey~=key then
carry(key,newKey,newValue)
elseif newValue~=value then
rewrite(key,newValue)
end
end
end
end

for _,line in ipairs({{"kp_powerups",powerup_line},{"kl_powerups",powerup_line},
{"kl_modes",mode_line}})do
local key,fn=line[1],line[2]
local text,had=keep_read(all,key)
if text~=nil then
local new=fn(text)
if new~=text then
for i=1,had do
local part=i==1 and key or(key.."_"..i)
if all[mig.BACKUP..part]==nil then put(mig.BACKUP..part,all[part])end
end
local list=keep_split(key,new)
for _,kv in ipairs(list)do rewrite(kv[1],kv[2])end
for i=#list+1,had do
B.remove(key.."_"..i);all[key.."_"..i]=nil
end
end
end
end
if#made>0 then
local was=all[mig.MADE]
local text=(was~=nil and was~="")and(was..","..table.concat(made,","))
or table.concat(made,",")

if#text>mig.PART then text=string.sub(text,1,mig.PART)end
put(mig.MADE,text)
end
if failed then return nil,"a write was refused"end
if not B.save(mig.MARK,tostring(R.version))then return nil,"marker refused"end
return true
end

function mig.revert()
local B=backend()
if B==nil then return false end
local all=B.load_all()or{}
local made=all[mig.MADE]
for key in string.gmatch(made or"","[^,]+")do B.remove(key)end
for key,value in pairs(all)do
if key~=mig.MADE and string.sub(key,1,#mig.BACKUP)==mig.BACKUP then
B.save(string.sub(key,#mig.BACKUP+1),value)
B.remove(key)
end
end
B.remove(mig.MADE)
B.remove(mig.MARK)
return true
end

function mig.is_leftover(key)
if not R.sweep or type(key)~="string"then return false end
if string.sub(key,1,#mig.BACKUP)==mig.BACKUP then return true end
local mode=string.match(key,"^arenafor_([%w_]+)$")or string.match(key,"^lock_m%.([%w_]+)$")
if mode~=nil and R.modes[mode]~=nil then return true end
local pw=string.match(key,"^lock_p%.([%w_]+)$")
if pw~=nil and R.powerups[pw]~=nil then return true end
local place=string.match(key,"^coins_([%w_]+)$")or string.match(key,"^bonus_([%w_]+)$")
or string.match(key,"^trail_(%a+)$")or string.match(key,"^trail_(%a+)_%d+$")
if place~=nil and R.arenas[place]~=nil then return true end
return level_ids(key)~=key
end

local ok,done,why=pcall(mig.run)
mig.ran=ok and done or false
mig.why=(not ok)and tostring(done)or why
end

OF.PREFIX="> "
OF.GOLD={r=255,g=255,b=0}

OF.BRAND={r=255,g=255,b=0}

OF.settings=OF.settings or{
showBanner=true,
announceJoins=true,
bannerSeconds=6,
}

OF.lang=OF.lang or{}

if OF.lang.t==nil then
function OF.lang.t(english)return english end
end
if OF.lang.get==nil then
function OF.lang.get(english)return english end
end

if OF.lang.fill==nil then
function OF.lang.fill(english,first,second)
local text=tostring(english)

local values={}
if first~=nil then values[#values+1]=first end
if second~=nil then values[#values+1]=second end
if#values==0 then return text end

local at=0
local filled=string.gsub(text,"@",function()
at=at+1
local value=values[at]
if value==nil then return"@"end
local written
if type(value)=="number"and value==math.floor(value)then
written=string.format("%.0f",value)
else
written=tostring(value)
end
local last,seek=nil,1
while true do
local from,to=string.find(written,"\\".."#%x*".."\\",seek)
if from==nil then break end
last=string.upper(string.sub(written,from,to))
seek=to+1
end

local close="\\".."#FFFFFFFF".."\\"
if last~=nil and last~=close then
written=written..close
end
return written
end,#values)
return filled
end
end
if OF.lang.holes==nil then
function OF.lang.holes(english)
if type(english)~="string"then return 0 end
local n=0
for _ in string.gmatch(english,"@")do n=n+1 end
return n
end
end

OF.gamemodes=OF.gamemodes or{}
OF.gamemodes.OFF=OF.gamemodes.OFF or 0
if OF.gamemodes.state==nil then
function OF.gamemodes.state()return OF.gamemodes.OFF end
end
if OF.gamemodes.is_running==nil then
function OF.gamemodes.is_running()return false end
end

OF.sounds=OF.sounds or{}
if OF.sounds.play==nil then function OF.sounds.play()end end

if OF.sounds.ui==nil then function OF.sounds.ui()return false end end
if OF.sounds.ui_press==nil then function OF.sounds.ui_press()return false end end

OF.perms=OF.perms or{}
if OF.perms.can==nil then
function OF.perms.can(feature)
return feature=="panel"or feature=="round_move"
or network_is_server()
end
end
if OF.perms.tier_name==nil then function OF.perms.tier_name()return"HOST"end end
if OF.perms.required==nil then function OF.perms.required()return 0 end end

OF.rng=OF.rng or{}
if OF.rng.int==nil then
function OF.rng.int(_,low,high)
if high==nil then low,high=1,low end
low,high=math.floor(low or 1),math.floor(high or 1)
if high<low then low,high=high,low end
return math.random(low,high)
end
end
if OF.rng.float==nil then function OF.rng.float()return math.random()end end

OF.COMMANDS=OF.COMMANDS or{}

local engine_hook_chat_command=hook_chat_command

function hook_chat_command(name,description,fn)
table.insert(OF.COMMANDS,{name=name,description=description or"",
fn=fn})
return engine_hook_chat_command(name,description,function(...)

if OF.util.asks(OF.util,"asks")and OF.util.asks(OF.jail,"chat_door")and not OF.jail.chat_door(name)then
return true
end

if OF.actionlog~=nil and type(OF.actionlog.command)=="function"then
pcall(OF.actionlog.command,name,(...))
end

if OF.util==nil or OF.util.answering==nil then return fn(...)end
return OF.util.answering(fn,...)
end)
end

function OF.command(name)
for _,entry in ipairs(OF.COMMANDS)do
if entry.name==name and entry.alias==nil then return entry end
end
return nil
end

OF.RANK_NORMAL="normal"
OF.RANK_CREW="crew"
OF.RANK_HOST="host"
local REAL=OF

local function keep_namespace()
local fixed=0

if OF~=REAL then

OF=REAL
fixed=fixed+1
REAL.namespaceRestored=(REAL.namespaceRestored or 0)+1
end

if type(OF.GOLD)~="table"or OF.GOLD.r==nil then
OF.GOLD={r=255,g=255,b=0}
fixed=fixed+1
end
if type(OF.BRAND)~="table"or OF.BRAND.r==nil then
OF.BRAND={r=255,g=255,b=0}
fixed=fixed+1
end
if type(OF.lang)~="table"or OF.lang.t==nil then

OF.lang=OF.lang or{}
if OF.lang.t==nil then
function OF.lang.t(english)return english end
function OF.lang.get(english)return english end
function OF.lang.fill(english,first,second)
local text=tostring(english)
local function put(value)
if value==nil then return end
text=string.gsub(text,"@",
(string.gsub(tostring(value),"%%","%%%%")),1)
end
put(first)
put(second)
return text
end
end
fixed=fixed+1
end

if fixed>0 then
OF.coloursRestored=(OF.coloursRestored or 0)+fixed
end
end

OF.keep_colours=keep_namespace
OF.keep_namespace=keep_namespace

hook_event(HOOK_UPDATE,function()
keep_namespace()
OF.updateFrames=(OF.updateFrames or 0)+1

if OF.wireWatch and OF.wire_roll then OF.wire_roll()end
end)

OF.hookErrors=OF.hookErrors or{}
OF.hookErrorCount=OF.hookErrorCount or 0

local engine_hook_event=hook_event

OF.raw_hook_event=engine_hook_event

local hookCounts={}

local hookNames={}
for name,value in pairs(_G)do
if type(name)=="string"and type(value)=="number"
and string.sub(name,1,5)=="HOOK_"then
hookNames[value]=name
end
end

local HOOK_FILE_MAP={
HOOK_ALLOW_FORCE_WATER_ACTION=[[
of_cheats.lua of_kitplus.lua of_modifiers.lua of_venues.lua
]],
HOOK_ALLOW_HAZARD_SURFACE=[[
of_cabinet.lua of_cheats.lua of_gamemodes.lua of_modifiers.lua
of_powerups.lua of_venues.lua
]],
HOOK_ALLOW_INTERACT=[[
of_enemies.lua of_forge.lua of_gamemodes.lua of_gamemodes.lua
of_gm_knockout.lua of_gravplayer.lua of_groups_run.lua of_kit.lua
of_knight.lua of_koshield.lua of_liorah.lua of_mech.lua of_moves.lua
of_powerups.lua of_ragdoll.lua of_rules.lua of_rules.lua of_save.lua
of_spawner.lua of_tas.lua of_teams.lua of_together.lua of_venues.lua
of_warp.lua
]],
HOOK_ALLOW_PVP_ATTACK=[[
of_gm_shellrace.lua of_groups_scope.lua of_rules.lua of_tas.lua
of_teams.lua
]],
HOOK_BEFORE_GEO_PROCESS=[[
of_forge.lua of_forge.lua of_gm_hotrope.lua of_gm_shellrace.lua
of_gm_wallrush.lua of_groups_run.lua of_kartitems.lua of_looks.lua
of_ragdoll.lua of_retint.lua of_stretch.lua of_venues.lua of_venues.lua
of_warp.lua
]],
HOOK_BEFORE_MARIO_UPDATE=[[
of_arms.lua of_arms.lua of_ball.lua of_boardride.lua of_cabinet.lua
of_camera.lua of_camera.lua of_camset.lua of_cheats.lua
of_colorwheel.lua of_doorways.lua of_emotes.lua of_forge.lua
of_forge.lua of_forgebounce.lua of_forgemount.lua of_forgephys.lua
of_forgeplay.lua of_forgerides.lua of_forgetravel.lua of_gamemodes.lua
of_gamemodes.lua of_gm_skyaces.lua of_gm_skytumble.lua
of_gm_tabletop.lua of_gm_turbosoccer.lua of_gravplanet.lua
of_gravplayer.lua of_ground.lua of_groups_practice.lua of_groups_run.lua
of_gunship.lua of_harsh.lua of_idle.lua of_input.lua of_jail.lua
of_kitmove.lua of_kohit.lua of_komoves.lua of_komoves.lua
of_levelfix.lua of_levelfix.lua of_levelfix.lua of_levelfix.lua
of_levelfix.lua of_lobbytalk.lua of_machines.lua of_mapvote.lua
of_modeworld.lua of_modifiers.lua of_modifiers.lua of_modifiers.lua
of_modifiers.lua of_modifiers.lua of_modifiers.lua of_modifiers.lua
of_modifiers.lua of_modifiers.lua of_modifiers.lua of_net.lua
of_outseat.lua of_panel.lua of_pause.lua of_pause.lua of_pinball.lua
of_portaljump.lua of_powerups.lua of_powerups.lua of_quickchat.lua
of_quickslots.lua of_ragdoll.lua of_rando.lua of_reels.lua of_replay.lua
of_rides.lua of_ridesmooth.lua of_rules.lua of_rules.lua
of_shellride.lua of_shellswim.lua of_shootmove.lua of_shortcuts.lua
of_soundeditui.lua of_spawner.lua of_spawner.lua of_spawner.lua
of_spawner.lua of_spectate.lua of_speedrun.lua of_spray.lua
of_studiocam.lua of_tank.lua of_tas.lua of_texeditui.lua of_together.lua
of_together.lua of_together.lua of_ttcore.lua of_turncoatgear.lua
of_unstick.lua of_util.lua of_venues.lua of_venues.lua of_venues.lua
of_vote.lua of_zoneworld.lua
]],
HOOK_BEFORE_PHYS_STEP=[[
main.lua of_cheats.lua of_cheats.lua of_cheats.lua of_floorwater.lua
of_gravstep.lua of_modifiers.lua of_powerups.lua of_util.lua
of_venues.lua of_warp.lua of_warp.lua
]],
HOOK_BEFORE_PLAY_MODE_UPDATE=[[
of_ridesmooth.lua
]],
HOOK_BEFORE_SET_MARIO_ACTION=[[
of_cabinet.lua of_cheats.lua of_gamemodes.lua of_gm_blastgrid.lua
of_gm_chompfever.lua of_gm_dodgeball.lua of_gm_drumroll.lua
of_gm_fastbreak.lua of_gm_icehockey.lua of_gm_noodlebrawl.lua
of_gm_shellrace.lua of_gm_swingback.lua of_kitmove.lua of_korules.lua
of_modeworld.lua of_modifiers.lua of_moves.lua of_rules.lua
of_shootmove.lua of_together.lua
]],
HOOK_BEFORE_WARP=[[
of_groups.lua
]],
HOOK_CHARACTER_SOUND=[[
of_cheats.lua of_gm_turncoat.lua of_modifiers.lua
]],
HOOK_MARIO_OVERRIDE_FLOOR_CLASS=[[
main.lua of_cheats.lua of_gm_blizzard.lua of_gravcollide.lua
of_knight.lua of_modifiers.lua
]],
HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS=[[
of_cabinet.lua of_catapult.lua of_cheats.lua of_floorwater.lua
of_forgeplay.lua of_gm_camohunt.lua of_gm_skyaces.lua of_gm_skyrally.lua
of_gm_turbosoccer.lua of_gravplanet.lua of_gravplayer.lua
of_machines.lua of_pinball.lua of_reels.lua of_spectate.lua of_tas.lua
of_venues.lua
]],
HOOK_MARIO_UPDATE=[[
of_anim.lua of_arms.lua of_ball.lua of_boardride.lua of_cabinet.lua
of_camera.lua of_camset.lua of_celebrate.lua of_chain.lua of_cheats.lua
of_corpse.lua of_costumes.lua of_costumes.lua of_doorways.lua
of_emotes.lua of_emotes.lua of_floorwater.lua of_forge.lua of_forge.lua
of_forgebounce.lua of_forgegizmo.lua of_forgemaker.lua of_forgemount.lua
of_forgereact.lua of_forgerides.lua of_gadgets.lua of_gm_blastgrid.lua
of_gm_blastgrid.lua of_gm_booksquirm.lua of_gm_bumperballs.lua
of_gm_camohunt.lua of_gm_course.lua of_gm_crookedhand.lua
of_gm_dodgeball.lua of_gm_fastbreak.lua of_gm_giltframe.lua
of_gm_hideseek.lua of_gm_horde.lua of_gm_inkrelay.lua
of_gm_lastspark.lua of_gm_lostlakitu.lua of_gm_manhunt.lua
of_gm_molepatch.lua of_gm_neonwake.lua of_gm_neonwake.lua
of_gm_noodlebrawl.lua of_gm_plankpanic.lua of_gm_plunge.lua
of_gm_prophunt.lua of_gm_shellbattle.lua of_gm_shellrace.lua
of_gm_shellrace.lua of_gm_shooter.lua of_gm_shooter.lua
of_gm_skyrally.lua of_gm_skytumble.lua of_gm_splitsecond.lua
of_gm_swingback.lua of_gm_wallrush.lua of_gravcam.lua of_gravplanet.lua
of_gravplayer.lua of_grips.lua of_groups.lua of_harsh.lua
of_hordepin.lua of_input.lua of_kit.lua of_kitmore.lua of_kitmove.lua
of_kitplus.lua of_kofeel.lua of_kohit.lua of_kokit.lua of_levelfix.lua
of_lobbytalk.lua of_looks.lua of_mc_billiards.lua of_modifiers.lua
of_modifiers.lua of_modifiers.lua of_modifiers.lua of_modifiers.lua
of_modifiers.lua of_modifiers.lua of_modifiers.lua of_modifiers.lua
of_moves.lua of_net.lua of_pause.lua of_pause.lua of_possess.lua
of_powerups.lua of_powerups.lua of_ragdoll.lua of_replay.lua
of_romhack.lua of_rules.lua of_rules.lua of_shellcart.lua
of_shellride.lua of_shellride.lua of_shellswim.lua of_shootmove.lua
of_spawner.lua of_spectate.lua of_tas.lua of_terrain_tricks.lua
of_throws.lua of_together.lua of_together.lua of_toys.lua of_ttcore.lua
of_util.lua of_util.lua of_venues.lua of_venues.lua of_venues.lua
of_warp.lua of_wpnanim.lua
]],
HOOK_MIRROR_MARIO_RENDER=[[
of_rules.lua
]],
HOOK_OBJECT_SET_MODEL=[[
of_slots.lua of_terrain_fx.lua
]],
HOOK_ON_ADD_SURFACE=[[
of_ground.lua of_scaler.lua of_terrain_col.lua of_warp.lua
]],
HOOK_ON_ATTACK_OBJECT=[[
of_cheats.lua of_cheats.lua of_enemies.lua of_gm_prophunt.lua
]],
HOOK_ON_CHAT_MESSAGE=[[
of_chatlog.lua of_filter.lua of_gm_giltframe.lua of_gm_inkrelay.lua
of_gm_turncoat.lua of_mute.lua of_onlook.lua of_welcome.lua
]],
HOOK_ON_CLEAR_AREAS=[[
of_ground.lua of_modifiers.lua of_terrain.lua of_warp.lua of_warp.lua
]],
HOOK_ON_COLLIDE_LEVEL_BOUNDS=[[
of_cheats.lua of_ground.lua
]],
HOOK_ON_DEATH=[[
of_arms.lua of_bingo.lua of_cabinet.lua of_charbox.lua of_cheats.lua
of_corpse.lua of_forgetravel.lua of_gamemodes.lua of_gm_beaconwar.lua
of_gm_bounty.lua of_gm_course.lua of_gm_crown.lua of_gm_downhill.lua
of_gm_frosttag.lua of_gm_fuserush.lua of_gm_gungame.lua
of_gm_infected.lua of_gm_knockout.lua of_gm_oitc.lua
of_gm_rocketarena.lua of_gm_shellbattle.lua of_gm_shellrace.lua
of_gm_shooter.lua of_gm_snd.lua of_gm_turncoat.lua of_gravity.lua
of_harsh.lua of_replay.lua of_spectate.lua of_speedrun.lua
of_warheads.lua of_warp.lua
]],
HOOK_ON_DIALOG=[[
of_cheats.lua of_groups_run.lua of_knight.lua of_modeworld.lua
]],
HOOK_ON_EXIT=[[
of_actionlog.lua of_forge.lua of_gm_flood.lua of_idle.lua
of_modifiers.lua of_modifiers.lua of_modifiers.lua of_records.lua
of_records.lua of_retint.lua of_shuffle.lua of_soundedit.lua
of_texedit.lua of_texshuffle.lua of_util.lua
]],
HOOK_ON_FIND_CEIL=[[
of_gravcollide.lua
]],
HOOK_ON_FIND_FLOOR=[[
of_gravcollide.lua
]],
HOOK_ON_FIND_POISON_GAS_LEVEL=[[
of_gm_flood.lua of_gravcollide.lua of_modifiers.lua of_warp.lua
]],
HOOK_ON_FIND_SURFACE_ON_RAY=[[
of_gravcollide.lua
]],
HOOK_ON_FIND_WALL_COLLISION=[[
of_gravcollide.lua
]],
HOOK_ON_FIND_WATER_LEVEL=[[
of_gm_flood.lua of_gravcollide.lua of_venues.lua of_warp.lua
]],
HOOK_ON_GEO_PROCESS=[[
of_charbox.lua of_corpse.lua of_forge.lua of_forge.lua of_gm_hotrope.lua
of_gm_shellrace.lua of_gm_wallrush.lua of_groups_run.lua of_hats.lua
of_hordedress.lua of_kartitems.lua of_kitmove.lua of_looks.lua
of_modifiers.lua of_ragdoll.lua of_retint.lua of_ttdraw.lua
of_venues.lua of_warp.lua
]],
HOOK_ON_GEO_PROCESS_CHILDREN=[[
of_ragdoll.lua of_warp.lua
]],
HOOK_ON_HUD_RENDER=[[
main.lua of_arms.lua of_bingo.lua of_camera.lua of_celebrate.lua
of_chain.lua of_chaos.lua of_cheats.lua of_coinpurse.lua
of_colorwheel.lua of_corpse.lua of_doorways.lua of_emotes.lua
of_floorwater.lua of_forge.lua of_forgeaids.lua of_forgecoins.lua
of_forgecoins.lua of_forgemaker.lua of_forgephys.lua of_forgetravel.lua
of_gadgets.lua of_gamemodes.lua of_gm_shooter.lua of_gm_shooter.lua
of_ground.lua of_groups_practice.lua of_groups_run.lua of_groups_run.lua
of_harsh.lua of_hzworld.lua of_jail.lua of_kit.lua of_knight.lua
of_kofeel.lua of_kohit.lua of_levelfix.lua of_lobbytalk.lua of_logic.lua
of_mapvote.lua of_markers.lua of_modifiers.lua of_moves.lua
of_notify.lua of_outseat.lua of_panel.lua of_pause.lua of_pets.lua
of_pointpick.lua of_powerups.lua of_quickslots.lua of_reserve.lua
of_rounds.lua of_rules.lua of_scoreboard.lua of_scoreboard.lua
of_shortcuts.lua of_shuffle.lua of_sign.lua of_soundeditui.lua
of_spawner.lua of_spectate.lua of_speedrun.lua of_split.lua
of_standings.lua of_studio.lua of_studiocam.lua of_tas.lua
of_texeditui.lua of_together.lua of_tournament.lua of_vote.lua
of_warp.lua of_welcome.lua
]],
HOOK_ON_HUD_RENDER_BEHIND=[[
of_forgeplay.lua of_gm_giltframe.lua of_gm_skyaces.lua of_gunship.lua
of_kitplus.lua of_modeworld.lua of_modifiers.lua of_palace.lua
of_speedrun.lua of_tags.lua of_tank.lua of_util.lua of_venues.lua
of_venues.lua
]],
HOOK_ON_INSTANT_WARP=[[
of_net.lua of_util.lua of_venues.lua of_warp.lua
]],
HOOK_ON_INTERACT=[[
of_bingo.lua of_cheats.lua of_cheats.lua of_cheats.lua of_cheats.lua
of_clones.lua of_enemies.lua of_gm_bank.lua of_gm_coinrush.lua
of_gm_course.lua of_gm_knockout.lua of_gm_manhunt.lua of_gravplayer.lua
of_groups_practice.lua of_groups_run.lua of_harsh.lua of_korules.lua
of_lobbytalk.lua of_looks.lua of_modifiers.lua of_powerups.lua
of_save.lua of_speedrun.lua of_split.lua
]],
HOOK_ON_INTERACTIONS=[[
of_gravplayer.lua
]],
HOOK_ON_LEVEL_INIT=[[
of_actionlog.lua of_anim.lua of_arena.lua of_arms.lua of_arms.lua
of_boardride.lua of_bonusstars.lua of_cabinet.lua of_celebrate.lua
of_charbox.lua of_cheats.lua of_cheats.lua of_colorwheel.lua
of_corpse.lua of_costumes.lua of_doorways.lua of_emotes.lua
of_enemies.lua of_engine.lua of_forge.lua of_forge.lua of_forge.lua
of_forge.lua of_forge.lua of_forge.lua of_forge.lua of_forge.lua
of_forge.lua of_forge.lua of_forgeaids.lua of_forgebounce.lua
of_forgecoins.lua of_forgegizmo.lua of_forgehaz.lua of_forgeix.lua
of_forgelook.lua of_forgemaker.lua of_forgemount.lua of_forgephys.lua
of_forgeplay.lua of_forgeprops.lua of_forgereact.lua of_forgerides.lua
of_forgetint.lua of_forgetravel.lua of_forgewithin.lua of_gadgets.lua
of_gamemodes.lua of_gamemodes.lua of_gamemodes.lua of_gamemodes.lua
of_ghostlook.lua of_gm_balloonbrawl.lua of_gm_bank.lua
of_gm_blastgrid.lua of_gm_blizzard.lua of_gm_bombsaway.lua
of_gm_bombsort.lua of_gm_bombxing.lua of_gm_booksquirm.lua
of_gm_chompfever.lua of_gm_coinrush.lua of_gm_course.lua
of_gm_course.lua of_gm_ctf.lua of_gm_drumroll.lua of_gm_flood.lua
of_gm_flood.lua of_gm_flyguy.lua of_gm_glassbridge.lua of_gm_hexheat.lua
of_gm_hotrope.lua of_gm_hotrope.lua of_gm_knockout.lua
of_gm_lasttile.lua of_gm_lavaleave.lua of_gm_line.lua
of_gm_onoffclimb.lua of_gm_rabbitchase.lua of_gm_rocketarena.lua
of_gm_shooter.lua of_gm_skyaces.lua of_gm_skyaces.lua of_gm_snd.lua
of_gm_snd.lua of_gm_splitsecond.lua of_gm_swarmblaster.lua
of_gm_teeter.lua of_gm_tethertower.lua of_gm_trapline.lua
of_gm_wallrush.lua of_gravcam.lua of_gravplanet.lua of_gravplayer.lua
of_grips.lua of_ground.lua of_groups.lua of_groups_run.lua of_guard.lua
of_gunship.lua of_harsh.lua of_hats.lua of_hits.lua of_idle.lua
of_kartitems.lua of_kit.lua of_kitmore.lua of_kitmove.lua of_kitplus.lua
of_koitems.lua of_koshield.lua of_logic.lua of_looks.lua of_machines.lua
of_mgkit.lua of_modeworld.lua of_modifiers.lua of_modifiers.lua
of_modifiers.lua of_modifiers.lua of_modifiers.lua of_modifiers.lua
of_modifiers.lua of_modifiers.lua of_modifiers.lua of_molotov.lua
of_moves.lua of_music.lua of_neonkit.lua of_net.lua of_noodle.lua
of_palace.lua of_persist.lua of_pets.lua of_pinball.lua
of_portaljump.lua of_possess.lua of_ragdoll.lua of_rando.lua
of_records.lua of_reels.lua of_reserve.lua of_reserve.lua of_retint.lua
of_ring.lua of_romhack.lua of_romhack.lua of_rules.lua of_rules.lua
of_save.lua of_shellride.lua of_shootmove.lua of_shuffle.lua
of_skydome.lua of_skydome.lua of_slots.lua of_soundeditui.lua
of_spawner.lua of_spawner.lua of_spawner.lua of_spawner.lua
of_spawner.lua of_spawner.lua of_spawner.lua of_spawner.lua
of_spawner.lua of_spawner.lua of_spawner.lua of_speedrun.lua
of_spray.lua of_stretch.lua of_studio.lua of_tables.lua of_tank.lua
of_tas.lua of_terrain.lua of_terrain_net.lua of_texedit.lua
of_texeditui.lua of_texshuffle.lua of_theme.lua of_throws.lua
of_together.lua of_toys.lua of_ttcore.lua of_ttmenu.lua
of_turncoatgear.lua of_unstick.lua of_util.lua of_util.lua of_util.lua
of_util.lua of_util.lua of_util.lua of_util.lua of_venues.lua
of_venues.lua of_warheads.lua of_warp.lua of_wpnanim.lua
of_zoneworld.lua
]],
HOOK_ON_MODS_LOADED=[[
main.lua main.lua main.lua main.lua of_actionlog.lua of_actionlog.lua
of_arena.lua of_bingo.lua of_camfeel.lua of_camset.lua of_catapult.lua
of_chaos.lua of_chaos.lua of_chaos.lua of_charselect.lua of_cheats.lua
of_clones.lua of_corpse.lua of_costumes.lua of_doorways.lua
of_doorways.lua of_enemies.lua of_filter.lua of_filter.lua of_forge.lua
of_forgebounce.lua of_forgecoins.lua of_forgegizmo.lua of_forgehaz.lua
of_forgeix.lua of_forgelook.lua of_forgemaker.lua of_forgemount.lua
of_forgephys.lua of_forgeplay.lua of_forgeprops.lua of_forgereact.lua
of_forgerides.lua of_forgetravel.lua of_forgewithin.lua of_gamemodes.lua
of_gamemodes.lua of_gamemodes.lua of_gm_horde.lua of_gravity.lua
of_gravplanet.lua of_gravplayer.lua of_harsh.lua of_hats.lua of_hats.lua
of_hzworld.lua of_lobbytalk.lua of_locks.lua of_logic.lua of_logic.lua
of_modifiers.lua of_modifiers.lua of_moves.lua of_net.lua of_onlook.lua
of_palace.lua of_panel.lua of_panel.lua of_panel.lua of_pass.lua
of_pause.lua of_perms.lua of_pets.lua of_pets.lua of_pets.lua
of_pets.lua of_powerups.lua of_rando.lua of_ranks.lua of_recent.lua
of_records.lua of_records.lua of_replay.lua of_romhack.lua of_rounds.lua
of_rounds.lua of_rules.lua of_save.lua of_sign.lua of_soundedit.lua
of_soundset.lua of_spawner.lua of_spawner.lua of_spawner.lua
of_spectate.lua of_speedrun.lua of_speedrun.lua of_spray.lua
of_stats.lua of_studio.lua of_texedit.lua of_theme.lua of_theme.lua
of_together.lua of_trouble.lua of_vote.lua of_waypoints.lua
of_whoplays.lua
]],
HOOK_ON_NAMETAGS_RENDER=[[
of_modeworld.lua of_spectate.lua of_tags.lua
]],
HOOK_ON_OBJECT_LOAD=[[
of_forgecoins.lua of_gm_flood.lua of_gm_hideseek.lua of_groups.lua
of_modifiers.lua of_spawner.lua of_util.lua of_warp.lua
]],
HOOK_ON_OBJECT_RENDER=[[
of_charbox.lua of_clones.lua of_corpse.lua of_costumes.lua
of_costumes.lua of_forge.lua of_forge.lua of_forgemount.lua
of_forgeplay.lua of_forgerides.lua of_ghostlook.lua
of_gm_turbosoccer.lua of_groups_scope.lua of_hats.lua of_hordeai.lua
of_hordedress.lua of_kitmove.lua of_kofeel.lua of_net.lua of_replay.lua
of_skydome.lua of_skydome.lua of_speedrun.lua of_spray.lua of_ttdraw.lua
]],
HOOK_ON_OBJECT_UNLOAD=[[
of_enemies.lua of_forge.lua of_forge.lua of_forgebounce.lua
of_forgegizmo.lua of_forgemaker.lua of_forgemount.lua of_forgerides.lua
of_forgetravel.lua of_gm_camohunt.lua of_ground.lua of_spawner.lua
of_spawner.lua of_spawner.lua of_spawner.lua of_stretch.lua of_util.lua
of_util.lua of_venues.lua
]],
HOOK_ON_PACKET_BYTESTRING_RECEIVE=[[
of_traffic.lua
]],
HOOK_ON_PACKET_RECEIVE=[[
of_actionlog.lua of_arena.lua of_ball.lua of_bonusstars.lua
of_cheats.lua of_cheats.lua of_corpse.lua of_corpse.lua of_costumes.lua
of_costumes.lua of_enemies.lua of_forge.lua of_forge.lua of_forge.lua
of_forge.lua of_forge.lua of_fresh.lua of_fresh.lua of_gadgets.lua
of_gamemodes.lua of_gm_assassins.lua of_gm_camohunt.lua
of_gm_football.lua of_gm_shellbattle.lua of_gm_shellrace.lua
of_gm_turbosoccer.lua of_gm_turbosoccer.lua of_gm_turbosoccer.lua
of_gm_turbosoccer.lua of_gm_turncoat.lua of_gm_volleyball.lua
of_groups.lua of_groups.lua of_groups_run.lua of_harsh.lua of_hats.lua
of_hats.lua of_idle.lua of_jail.lua of_lobbytalk.lua of_modifiers.lua
of_moves.lua of_music.lua of_mute.lua of_net.lua of_notify.lua
of_pass.lua of_persist.lua of_pets.lua of_pets.lua of_pets.lua
of_possess.lua of_possess.lua of_powerups.lua of_ragdoll.lua
of_recent.lua of_records.lua of_replay.lua of_rules.lua of_save.lua
of_save.lua of_spawner.lua of_spectate.lua of_speedrun.lua
of_speedrun.lua of_speedrun.lua of_speedrun.lua of_speedrun.lua
of_spray.lua of_studiocam.lua of_swap.lua of_theme.lua of_together.lua
of_together.lua of_trouble.lua of_vote.lua of_waypoints.lua
]],
HOOK_ON_PAUSE_EXIT=[[
of_gamemodes.lua of_gm_hideseek.lua
]],
HOOK_ON_PLAYER_CONNECTED=[[
main.lua of_arena.lua of_filter.lua of_gamemodes.lua of_gamemodes.lua
of_gravity.lua of_idle.lua of_notes.lua of_pass.lua of_sign.lua
of_syncaudit.lua of_trouble.lua of_util.lua of_vote.lua of_welcome.lua
]],
HOOK_ON_PLAYER_DISCONNECTED=[[
of_coinpurse.lua of_costumes.lua of_costumes.lua of_filter.lua
of_gamemodes.lua of_gravity.lua of_groups.lua of_hats.lua of_idle.lua
of_lobbytalk.lua of_machines.lua of_modifiers.lua of_pass.lua
of_pets.lua of_possess.lua of_spray.lua of_syncaudit.lua of_teams.lua
of_together.lua of_trouble.lua of_util.lua of_util.lua of_welcome.lua
]],
HOOK_ON_PLAY_MODE_UPDATE=[[
of_camfeel.lua of_camset.lua of_gadgets.lua of_gm_plunge.lua
of_gm_skyaces.lua of_gm_skytumble.lua of_gravcam.lua of_gravplanet.lua
of_gunship.lua of_modifiers.lua of_powerups.lua
]],
HOOK_ON_PLAY_SOUND=[[
of_modifiers.lua
]],
HOOK_ON_PVP_ATTACK=[[
of_gamemodes.lua of_gm_assassins.lua of_gm_bank.lua of_gm_beaconwar.lua
of_gm_coinrush.lua of_gm_crown.lua of_gm_knockout.lua of_gm_koth.lua
of_gm_laststanding.lua of_gm_oitc.lua of_modifiers.lua
]],
HOOK_ON_SCREEN_TRANSITION=[[
of_cheats.lua of_venues.lua
]],
HOOK_ON_SEQ_LOAD=[[
of_music.lua of_venues.lua
]],
HOOK_ON_SET_CAMERA_MODE=[[
of_cheats.lua of_gravcam.lua of_modifiers.lua
]],
HOOK_ON_SET_MARIO_ACTION=[[
of_bingo.lua of_forgeplay.lua of_gm_glassbridge.lua of_groups.lua
of_korules.lua of_moves.lua of_ragdoll.lua
]],
HOOK_ON_SYNC_VALID=[[
of_corpse.lua of_forge.lua of_hats.lua of_keep.lua of_net.lua
of_persist.lua of_pets.lua of_possess.lua of_presence.lua of_rules.lua
of_slots.lua
]],
HOOK_ON_WARP=[[
of_arms.lua of_arms.lua of_bonusstars.lua of_forgeplay.lua
of_gamemodes.lua of_gm_rocketarena.lua of_gm_shooter.lua of_gravcam.lua
of_gravplanet.lua of_gravplayer.lua of_groups.lua of_groups_run.lua
of_komoves.lua of_music.lua of_portaljump.lua of_ring.lua of_romhack.lua
of_romhack.lua of_shootmove.lua of_shuffle.lua of_spawner.lua
of_tank.lua of_throws.lua of_util.lua of_util.lua of_warp.lua
]],
HOOK_UPDATE=[[
of_arena.lua of_arms.lua of_arms.lua of_arms.lua of_ball.lua
of_bingo.lua of_bingo.lua of_bonusstars.lua of_cabinet.lua of_camera.lua
of_camfeel.lua of_camfeel.lua of_camset.lua of_celebrate.lua
of_chaos.lua of_chaos.lua of_charbox.lua of_chatlog.lua of_cheats.lua
of_clones.lua of_coinpurse.lua of_costumes.lua 
of_director.lua of_enemies.lua of_engine.lua of_filter.lua
of_floorwater.lua of_foes.lua of_forge.lua of_forge.lua of_forge.lua
of_forge.lua of_forge.lua of_forge.lua of_forge.lua of_forge.lua
of_forge.lua of_forge.lua of_forge.lua of_forge.lua of_forge.lua
of_forge.lua of_forge.lua of_forge.lua of_forgebounce.lua
of_forgebounce.lua of_forgecoins.lua of_forgecoins.lua of_forgegizmo.lua
of_forgegizmo.lua of_forgehaz.lua of_forgeix.lua of_forgelevels.lua
of_forgemaker.lua of_forgemaker.lua of_forgemount.lua of_forgephys.lua
of_forgeplay.lua of_forgereact.lua of_forgerides.lua of_forgetint.lua
of_forgetravel.lua of_forgetravel.lua of_forgewithin.lua of_fresh.lua
of_fresh.lua of_gamemodes.lua of_gamemodes.lua of_gamemodes.lua
of_gamemodes.lua of_gamemodes.lua of_gamemodes.lua of_gamemodes.lua
of_ghostlook.lua of_gm_camohunt.lua of_gm_course.lua of_gm_ctf.lua
of_gm_domination.lua of_gm_flood.lua of_gm_hideseek.lua
of_gm_hideseek.lua of_gm_hideseek.lua of_gm_infected.lua
of_gm_oneflag.lua of_gm_plankpanic.lua of_gm_railhaul.lua
of_gm_shellbattle.lua of_gm_shooter.lua of_gm_shooter.lua
of_gm_shooter.lua of_gm_shooter.lua of_gm_shooter.lua of_gm_skyaces.lua
of_gm_skyaces.lua of_gm_skyrally.lua of_gm_turbosoccer.lua
of_gm_turncoat.lua of_gravdoors.lua of_gravity.lua of_gravplanet.lua
of_ground.lua of_ground.lua of_ground.lua of_ground.lua of_ground.lua
of_ground.lua of_ground.lua of_groups.lua of_groups.lua
of_groups_practice.lua of_groups_run.lua of_groups_scope.lua
of_guard.lua of_gunship.lua of_harsh.lua of_harsh.lua of_harsh.lua
of_hats.lua of_hzworld.lua of_idle.lua of_idle.lua of_input.lua
of_jail.lua of_keep.lua of_kitmore.lua of_knight.lua of_kofeel.lua
of_kohit.lua of_komoves.lua of_liorah.lua of_lobbytalk.lua of_locks.lua
of_logic.lua of_looks.lua of_machines.lua of_mappacks.lua of_mapvote.lua
of_mech.lua of_modeworld.lua of_modifiers.lua of_modifiers.lua
of_modifiers.lua of_modifiers.lua of_modifiers.lua of_modifiers.lua
of_modifiers.lua of_modifiers.lua of_modifiers.lua of_modifiers.lua
of_modifiers.lua of_modifiers.lua of_modifiers.lua of_modifiers.lua
of_modifiers.lua of_modifiers.lua of_modifiers.lua of_modifiers.lua
of_modifiers.lua of_modifiers.lua of_modifiers.lua of_modifiers.lua
of_modifiers.lua of_modifiers.lua of_modifiers.lua of_modifiers.lua
of_modifiers.lua of_modifiers.lua of_modmenu.lua of_molotov.lua
of_music.lua of_mute.lua of_mute.lua of_mute.lua of_mute.lua of_net.lua
of_net.lua of_onlook.lua of_palace.lua of_panel.lua of_panel.lua
of_pass.lua of_pause.lua of_pause.lua of_pause.lua of_pause.lua
of_pets.lua of_pets.lua of_pinball.lua of_playchips.lua of_playlist.lua
of_possess.lua of_possess.lua of_powerups.lua of_presence.lua
of_rando.lua of_rando.lua of_rando.lua of_ranks.lua of_recent.lua
of_records.lua of_reels.lua of_renderguard.lua of_replay.lua
of_reserve.lua of_reserve.lua of_retint.lua of_ridesmooth.lua
of_ring.lua of_romhack.lua of_romhack.lua of_romhack.lua
of_roundbrief.lua of_rounds.lua of_rules.lua of_rules.lua of_rules.lua
of_rules.lua of_rules.lua of_rules.lua of_scaler.lua of_shellswim.lua
of_shuffle.lua of_sign.lua of_sign.lua of_skydome.lua of_skydome.lua
of_slagpit.lua of_slots.lua of_soundedit.lua of_soundset.lua
of_spawner.lua of_spawner.lua of_spawner.lua of_spawner.lua
of_spawner.lua of_spawner.lua of_spawner.lua of_spawner.lua
of_spectate.lua of_speedrun.lua of_speedrun.lua of_speedrun.lua
of_spider.lua of_split.lua of_spray.lua of_stats.lua of_stretch.lua
of_studio.lua of_studiocam.lua of_swap.lua of_swap.lua of_syncaudit.lua
of_tables.lua of_tags.lua of_tags.lua of_tank.lua of_tas.lua of_tas.lua
of_teams.lua of_teams.lua of_terrain.lua of_texedit.lua of_texscroll.lua
of_texshuffle.lua of_theme.lua of_together.lua of_tournament.lua
of_traffic.lua of_trouble.lua of_ttcore.lua of_turncoatgear.lua
of_uiedgeend.lua of_unstick.lua of_unstick.lua of_unstick.lua
of_util.lua of_util.lua of_util.lua of_util.lua of_venues.lua
of_venues.lua of_venues.lua of_vote.lua of_warden.lua of_warheads.lua
of_warp.lua of_warp.lua of_warp.lua of_welcome.lua of_welcome.lua
of_zoneworld.lua
]],
HOOK_USE_ACT_SELECT=[[
of_groups_run.lua
]],
}

local hookFiles={}
for hook,packed in pairs(HOOK_FILE_MAP)do
local list={}
for name in string.gmatch(packed,"%S+")do list[#list+1]=name end
hookFiles[hook]=list
end

function OF.hook_file(hookType,seq)
local list=hookFiles[hookNames[hookType]or""]
if list==nil then return nil end
return list[seq]
end

function OF.hook_said(message)
return(string.gsub(message,'%[string "[^"]*"%]:',"[...]:"))
end

function OF.hook_banner_line(text)
text=tostring(text or"")
local hook,file,line,rest=string.match(text,"^(%S+ #%d+) ([%w_]+%.lua): %[%.%.%.%]:(%d+): (.*)$")
if hook~=nil then

return"line "..line.." "..rest.." ("..hook..", registered by "..file..")"
end
hook,file,rest=string.match(text,"^(%S+ #%d+) ([%w_]+%.lua): (.*)$")
if hook~=nil then return file.." "..rest.." ("..hook..")"end
return text
end

local FANNED={
[HOOK_UPDATE]=true,
[HOOK_MARIO_UPDATE]=true,
[HOOK_BEFORE_MARIO_UPDATE]=true,
[HOOK_ON_LEVEL_INIT]=true,
[HOOK_ON_PLAYER_CONNECTED]=true,
[HOOK_ON_PLAYER_DISCONNECTED]=true,
[HOOK_ON_MODS_LOADED]=true,
[HOOK_ON_PACKET_RECEIVE]=true,

[HOOK_ON_INTERACT]=true,
[HOOK_ON_PVP_ATTACK]=true,
[HOOK_ON_SYNC_VALID]=true,
[HOOK_ON_HUD_RENDER]="reset",
[HOOK_ON_HUD_RENDER_BEHIND]="reset",

[HOOK_ON_OBJECT_RENDER]=true,
[HOOK_ON_FIND_WATER_LEVEL]="first",
[HOOK_ON_FIND_POISON_GAS_LEVEL]="first",

[HOOK_BEFORE_GEO_PROCESS]=true,
[HOOK_ON_GEO_PROCESS]=true,
[HOOK_ON_ADD_SURFACE]=true,
}

local ROUTED={}
do
local kinds={HOOK_ON_OBJECT_RENDER="body",HOOK_BEFORE_GEO_PROCESS="node",
HOOK_ON_GEO_PROCESS="node",HOOK_ON_ADD_SURFACE="surface"}
for name,kind in pairs(kinds)do
local t=_G[name]
if t~=nil then ROUTED[t]=kind end
end
end

local chains={}

local LAST_WORD={}
for name,kind in pairs({
HOOK_ALLOW_INTERACT="boolean",HOOK_ALLOW_PVP_ATTACK="boolean",
HOOK_ALLOW_HAZARD_SURFACE="boolean",HOOK_ALLOW_FORCE_WATER_ACTION="boolean",
HOOK_ON_SET_CAMERA_MODE="boolean",HOOK_ON_CHANGE_CAMERA_ANGLE="boolean",
HOOK_ON_DEATH="boolean",HOOK_ON_PAUSE_EXIT="boolean",
HOOK_ON_SCREEN_TRANSITION="boolean",HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS="boolean",
HOOK_BEFORE_SET_MARIO_ACTION="number",

HOOK_ON_CHAT_MESSAGE="boolean",
})do
local value=rawget(_G,name)
if type(value)=="number"then LAST_WORD[value]=kind end
end
OF.LAST_WORD=LAST_WORD

local lastSaid={}
OF.lastSaid=lastSaid
OF.lastWordClaimed=OF.lastWordClaimed or false

function OF.last_word_of(kind,value)
if kind=="boolean"then
if value==false then return false end
return nil
end
if type(value)==kind then return value end
return nil
end

function OF.claim_last_word()
if OF.lastWordClaimed then return 0 end
OF.lastWordClaimed=true
local claimed=0
for hookType,kind in pairs(LAST_WORD)do
local said=lastSaid[hookType]
if said~=nil and hookType==HOOK_ON_CHAT_MESSAGE then

engine_hook_event(hookType,function(m,message)
local value=said.value
said.value=nil
if value==false then return false end
local G=OF.groups
if m==nil or G==nil or type(G.chat_line)~="function"then return nil end
local ok,line=pcall(G.chat_line,m.playerIndex,message)
if not ok or type(line)~="string"then return nil end
play_sound(m.playerIndex==0 and SOUND_MENU_MESSAGE_DISAPPEAR or SOUND_MENU_MESSAGE_APPEAR,
gGlobalSoundSource)
djui_chat_message_create(line)
return false
end)
claimed=claimed+1
elseif said~=nil then
engine_hook_event(hookType,function()
local value=said.value
said.value=nil
return OF.last_word_of(kind,value)
end)
claimed=claimed+1
end
end
return claimed
end

local chainMoved={}

local chainGen={}

local walkFrame=0
local seatGap=true
function OF.seat_gap_refresh()
local gap=false
for s=1,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[s]
if np==nil or not np.connected then gap=true;break end
end
seatGap=gap
return gap
end

local walkers={}
OF.seatHandlers=OF.seatHandlers or{}
OF.seatReplaying=nil

local chainInfo=setmetatable({},{__mode="k"})

OF.LOCAL_MARIO="local"
OF.ALL_SEATS="all"
function OF.quiet_inactive_particles(m)
if m==nil or m.particleFlags==nil or m.particleFlags==0 then return false end
if type(is_player_active)~="function"then return false end
if is_player_active(m)~=0 then return false end
m.particleFlags=0
return true
end
local LOCAL_TYPES={[HOOK_MARIO_UPDATE]=true,[HOOK_BEFORE_MARIO_UPDATE]=true}

local padGate={down=0,pressed=0,masked=false,opened=0,mask=0,ballot=false}
OF.padGate=padGate
function padGate.open(m)
local I=OF.input
if I==nil or type(I.menu_has_pad)~="function"or m==nil or m.controller==nil then return false end
local menu=I.menu_has_pad()==true
local V=OF.vote
if not menu and(V==nil or type(V.pad_mask)~="function"or V.pad_mask()==0)then return false end
if type(I.poll)=="function"then I.poll(m)end
if not menu and(I.ballotMask or 0)==0 then return false end
padGate.mask=menu and(I.GATE_MASK or 0)or I.ballotMask
padGate.ballot=not menu
local c=m.controller
padGate.down,padGate.pressed,padGate.masked=c.buttonDown or 0,c.buttonPressed or 0,false
padGate.opened=padGate.opened+1
return true
end
function padGate.turn(m,owner)
local c=m.controller
if owner then
if padGate.masked then
c.buttonDown,c.buttonPressed=padGate.down,padGate.pressed
padGate.masked=false
end
elseif not padGate.masked then
local mask=~(padGate.mask or 0)
padGate.down,padGate.pressed=c.buttonDown or 0,c.buttonPressed or 0
c.buttonDown,c.buttonPressed=padGate.down&mask,padGate.pressed&mask
padGate.masked=true
end
end
function padGate.close(m)
local c=m.controller
if padGate.masked then c.buttonDown,c.buttonPressed=padGate.down,padGate.pressed end
padGate.masked=false
local I=OF.input
if type(I.take)=="function"then I.take(m,padGate.mask or 0)end
end

OF.HOOK_ERRORS_MAX=64
OF.HOOK_ERRORS_OVERFLOW="(more distinct errors than /ofdiag keeps)"
OF.HOOK_BANNER_FRAMES=300
OF.hookErrorAt=nil
local function error_now()
OF.hookErrorAt=type(get_global_timer)=="function"and get_global_timer()or 0
end
local function keep_error(key)
error_now()
if OF.hookErrors[key]==nil then
if OF.hookErrorCount>=OF.HOOK_ERRORS_MAX then key=OF.HOOK_ERRORS_OVERFLOW end
if OF.hookErrors[key]==nil then OF.hookErrorCount=OF.hookErrorCount+1 end
end
OF.hookErrors[key]=(OF.hookErrors[key]or 0)+1
end

local function record_throw(label,said)
keep_error(label..": "..OF.hook_said(tostring(said)))

local edge=OF.edge
if edge~=nil and edge.dirty then edge.reset_state()end
end

function OF.record_fault(label,said)
record_throw(tostring(label),said)
end

OF.QUARANTINE_AFTER=300
OF.QUARANTINE_EVERY=30
OF.quarantined=OF.quarantined or{}
local QUARANTINABLE={[HOOK_UPDATE]=true,[HOOK_MARIO_UPDATE]=true,
[HOOK_BEFORE_MARIO_UPDATE]=true,[HOOK_ON_HUD_RENDER]=true,
[HOOK_ON_HUD_RENDER_BEHIND]=true}

local function faulted(info,said)
record_throw(info.label,said)
info.streak=(info.streak or 0)+1
if info.rest==nil and info.streak>=OF.QUARANTINE_AFTER and QUARANTINABLE[info.hookType]then
info.rest=0
OF.quarantined[info.label]=true
end
end

local function due(info)
info.rest=info.rest+1
if info.rest<OF.QUARANTINE_EVERY then return false end
info.rest=0
return true
end

local function healed(info)
info.streak=nil
if info.rest~=nil then
info.rest=nil
OF.quarantined[info.label]=nil
end
end

function OF.hook_quarantined()
local list={}
for label in pairs(OF.quarantined)do list[#list+1]=label end
table.sort(list)
return list
end

local hudMoved=false
local HUD_SETTERS={"djui_hud_set_resolution","djui_hud_set_font","djui_hud_set_rotation",
"djui_hud_set_rotation_interpolated","djui_hud_set_text_alignment","djui_hud_set_color",
"djui_hud_set_text_color","djui_hud_set_filter","djui_hud_set_viewport","djui_hud_set_scissor",
"djui_hud_reset_color","djui_hud_reset_text_color","djui_hud_reset_viewport","djui_hud_reset_scissor"}
local hudWrappers={}
for _,name in ipairs(HUD_SETTERS)do
local real=_ENV[name]
if type(real)=="function"then
local wrapper=function(...)
hudMoved=true
return real(...)
end
hudWrappers[name]=wrapper
_ENV[name]=wrapper
end
end
local function hud_wrappers_in_place()
for name,wrapper in pairs(hudWrappers)do
if _ENV[name]~=wrapper then return false end
end
return true
end

function OF.hud_reset_params()
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
djui_hud_set_rotation(0,_G.ROTATION_PIVOT_X_LEFT or 0,_G.ROTATION_PIVOT_Y_TOP or 0)
local align=_G.djui_hud_set_text_alignment
if align~=nil then align(_G.TEXT_HALIGN_LEFT or 0,_G.TEXT_VALIGN_TOP or 0)end
local colour=_G.djui_hud_reset_color
if colour~=nil then colour()else djui_hud_set_color(255,255,255,255)end
local textColour=_G.djui_hud_reset_text_color
if textColour~=nil then textColour()end
djui_hud_set_filter(FILTER_NEAREST)
local viewport=_G.djui_hud_reset_viewport
if viewport~=nil then viewport()end
local scissor=_G.djui_hud_reset_scissor
if scissor~=nil then scissor()end
end

function OF.hook_chain(hookType)

chainMoved[hookType]=true
chainGen[hookType]=(chainGen[hookType]or 0)+1
return chains[hookType]
end

function OF.hook_slots()
local slots,subscribers=0,0
for hookType,count in pairs(hookCounts)do
subscribers=subscribers+count
slots=slots+(FANNED[hookType]and 1 or count)
end
return slots,subscribers
end

OF.packets=OF.packets or{}
OF.packets.kinds=OF.packets.kinds or{}
OF.packets.refused=OF.packets.refused or{}
OF.packets.routed=OF.packets.routed or 0

function OF.finite(x)
return type(x)=="number"and x==x and x~=math.huge and x~=-math.huge
end

function OF.packet_round()
local seed=gGlobalSyncTable~=nil and gGlobalSyncTable.ofGmSeed or nil
if type(seed)~="number"then return 0 end
return seed
end

function OF.packet_stamp(data)
if type(data)=="table"then data.r=OF.packet_round()end
return data
end

function OF.packet_kind(ofp,spec,handler)
if type(ofp)~="string"or type(handler)~="function"then return false end
OF.packets.kinds[ofp]={spec=spec or{},handler=handler}
return true
end

function OF.packet_field_ok(kind,value)
local optional=string.sub(kind,-1)=="?"
if optional then kind=string.sub(kind,1,-2)end
if value==nil then return optional end
if kind=="any"then return true end
if kind=="str"then return type(value)=="string"and#value>=1 and#value<=256 end
if kind=="bool"then return type(value)=="boolean"end
if not OF.finite(value)then return false end
if kind=="finite"then return true end
if math.floor(value)~=value then return false end
if kind=="int"then return true end
if kind=="gi"then return value>=0 and value<(MAX_PLAYERS or 16)end
return false
end

function OF.packet_valid(data,spec)
if type(data)~="table"then return false,"not a table"end
spec=spec or{}
if spec.round==true and data.r~=OF.packet_round()then
return false,"another round"
end
for name,kind in pairs(spec.fields or{})do
if not OF.packet_field_ok(kind,data[name])then return false,name end
end
return true
end

local GATE_SKIP={}
for _,name in ipairs({
"HOOK_ON_HUD_RENDER","HOOK_ON_HUD_RENDER_BEHIND","HOOK_ON_OBJECT_RENDER","HOOK_ON_NAMETAGS_RENDER",
"HOOK_MIRROR_MARIO_RENDER","HOOK_ON_GEO_PROCESS","HOOK_BEFORE_GEO_PROCESS","HOOK_ON_GEO_PROCESS_CHILDREN",
"HOOK_ALLOW_INTERACT","HOOK_ON_INTERACT","HOOK_ON_INTERACTIONS","HOOK_ALLOW_PVP_ATTACK","HOOK_ON_PVP_ATTACK",
"HOOK_ON_ATTACK_OBJECT","HOOK_ALLOW_HAZARD_SURFACE","HOOK_ALLOW_FORCE_WATER_ACTION",
"HOOK_BEFORE_SET_MARIO_ACTION","HOOK_ON_SET_MARIO_ACTION","HOOK_BEFORE_PHYS_STEP",
"HOOK_MARIO_OVERRIDE_PHYS_STEP_DEFACTO_SPEED","HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS",
"HOOK_MARIO_OVERRIDE_FLOOR_CLASS","HOOK_ON_COLLIDE_LEVEL_BOUNDS","HOOK_ON_SET_CAMERA_MODE",
"HOOK_ON_CHANGE_CAMERA_ANGLE","HOOK_ON_SCREEN_TRANSITION","HOOK_ON_DEATH","HOOK_ON_PAUSE_EXIT",
"HOOK_ON_DIALOG","HOOK_DIALOG_SOUND","HOOK_CHARACTER_SOUND","HOOK_ON_PLAY_SOUND","HOOK_ON_SEQ_LOAD",
"HOOK_GET_STAR_COLLECTION_DIALOG","HOOK_BEFORE_PLAY_MODE_UPDATE","HOOK_ON_PLAY_MODE_UPDATE",
"HOOK_USE_ACT_SELECT","HOOK_ON_FIND_WALL_COLLISION","HOOK_ON_FIND_CEIL","HOOK_ON_FIND_FLOOR",
"HOOK_ON_FIND_WATER_LEVEL","HOOK_ON_FIND_POISON_GAS_LEVEL","HOOK_ON_FIND_SURFACE_ON_RAY",
})do
local value=rawget(_G,name)
if type(value)=="number"then GATE_SKIP[value]=true end
end
OF.GATE_SKIP=GATE_SKIP

local GROUP_TOKEN={[0]="FREE",[1]="MODE",[2]="RUN",FREE="FREE",MODE="MODE",RUN="RUN",
ROUND="ROUND",VOTE="VOTE"}

local WIRE_OF={FREE=0,MODE=1,RUN=2,ROUND="R",VOTE="V"}
local TOKEN_OF_WIRE={[0]="FREE",[1]="MODE",[2]="RUN",R="ROUND",V="VOTE"}

function OF.mode_file(file)
return type(file)=="string"and string.sub(file,1,6)=="of_gm_"
end

function OF.scope_owner(scope,file)
if type(scope)=="table"and scope.group~=nil then
if scope.group=="any"then return nil end
return GROUP_TOKEN[scope.group]or"MODE"
end
if OF.mode_file(file)then return"MODE"end
return nil
end

local memoAt,memoMine,memoVote,memoMode=-1,nil,nil,false
function OF.group_member(token,mode)
if token==nil then return true end
if memoAt~=walkFrame then
memoAt,memoVote,memoMode=walkFrame,nil,false
local G=OF.groups
memoMine=(G~=nil and type(G.mine)=="function")and G.mine()or nil
end
local mine=memoMine

if mine==nil then return true end
local ok
if token=="FREE"then ok=mine==0
elseif token=="MODE"then ok=mine==1
elseif token=="RUN"then ok=mine==2

elseif token=="ROUND"then ok=mine==1 or mine==2
elseif token=="VOTE"then
if mine==1 then ok=true
else
if memoVote==nil then
local G=OF.groups
memoVote=type(G.vote_sees)=="function"and G.vote_sees(0)==true
end
ok=memoVote
end
else ok=true end
if ok and mode~=nil then
if memoMode==false then
local M=OF.gamemodes
local cur=(M~=nil and type(M.current)=="function")and M.current()or nil
memoMode=type(cur)=="table"and cur.key or nil
end
ok=memoMode==mode
end
return ok
end

local ownerNow,muteToken,muteDepth=nil,nil,0
function OF.hook_owner()return ownerNow end

function OF.output_muted(kind)
if muteDepth==0 then return false end
if kind=="restore"then
local G=OF.groups
if G~=nil and type(G.was_in)=="function"and G.was_in(muteToken)then return false end
end
return true
end

function OF.unowned(fn,...)
local o,t,d=ownerNow,muteToken,muteDepth
ownerNow,muteToken,muteDepth=nil,nil,0
local ok,a,b=pcall(fn,...)
ownerNow,muteToken,muteDepth=o,t,d
if not ok then error(a,0)end
return a,b
end

function OF.run_owned(token,fn,...)
local o=ownerNow
ownerNow=token
local ok,a,b,c=pcall(fn,...)
ownerNow=o
if not ok then error(a,0)end
return a,b,c
end

local function run_muted(token,fn,...)
local o,t,d=ownerNow,muteToken,muteDepth
ownerNow,muteToken,muteDepth=token,token,d+1
local ok,a,b,c=pcall(fn,...)
ownerNow,muteToken,muteDepth=o,t,d
if not ok then error(a,0)end
return a,b,c
end

OF.run_muted=run_muted

local handBack=false
function OF.run_muted_hand_back(token,fn,...)
local was=handBack
handBack=true
local ok,a,b,c=pcall(run_muted,token,fn,...)
handBack=was
if not ok then error(a,0)end
return a,b,c
end

local voteAt,voteUp=-1,false
local function vote_owns_screen()
if voteAt~=walkFrame then
voteAt=walkFrame
local V=OF.mapvote
voteUp=V~=nil and type(V.owns_pad)=="function"and V.owns_pad()==true
end
return voteUp
end

local lendAt,lendMemo=-1,{}
local function lent_here(file)
if file==nil then return false end
if lendAt~=walkFrame then

lendAt=walkFrame
for k in pairs(lendMemo)do lendMemo[k]=nil end
end
local v=lendMemo[file]
if v==nil then
local G=OF.groups
v=G~=nil and type(G.lends)=="function"and G.lends(file)==true
lendMemo[file]=v
end
return v
end

local MODE_GRACE=150
local liveAt,liveKey,goneAt=-1,nil,{}

local modeGen,graceEnd=0,math.huge
local function grace_next()
local e=math.huge
for _,g in pairs(goneAt)do
local last=g+MODE_GRACE
if last>=walkFrame and last<e then e=last end
end
graceEnd=e
end
local function live_refresh()
liveAt=walkFrame
local M=OF.gamemodes
local cur=(M~=nil and type(M.current)=="function")and M.current()or nil
local k=type(cur)=="table"and cur.key or nil
if k~=liveKey then
if liveKey~=nil then goneAt[liveKey]=walkFrame end
liveKey=k
modeGen=modeGen+1
grace_next()
elseif walkFrame>graceEnd then
modeGen=modeGen+1
grace_next()
end
end
function OF.mode_live(mode)
if liveAt~=walkFrame then live_refresh()end
if liveKey==mode then return true end
local gone=goneAt[mode]
return gone~=nil and walkFrame-gone<=MODE_GRACE
end

OF.features=OF.features or{}
function OF.feature(name,on)
local f=OF.features[name]
if f==nil then
f={name=name,on=on~=false}
OF.features[name]=f
end
return f
end
local everyNext={}
local function awake(info)
local w=info.when
if w~=nil and not w.on then return false end
local b=info.busy
if b~=nil and next(b)==nil then return false end
b=info.busyOf
if b~=nil then
local t=b[1][b[2]]
if t==nil or next(t)==nil then return false end
end
local mode=info.mode
if mode~=nil then
if liveAt~=walkFrame then live_refresh()end
if liveKey~=mode then
local gone=goneAt[mode]
if gone==nil or walkFrame-gone>MODE_GRACE then return false end
end
end
local every=info.every
if every~=nil and(walkFrame+info.phase)%every~=0 then return false end
return true
end
OF.hook_awake=awake

local function mode_awake(mode)
if liveKey==mode then return true end
local gone=goneAt[mode]
return gone~=nil and walkFrame-gone<=MODE_GRACE
end
local function guard_of(link,info)
local g=info.guard
if g==nil then
local s=info.sleep
g=function(...)
if OF.costWatch then return link(...)end
if not awake(s)then return nil end
if info.rest==nil or due(info)then
local ownerAt=ownerNow
local ok,said=pcall(info.call or info.fn,...)
if not ok then ownerNow=ownerAt;faulted(info,said)
elseif info.streak~=nil then healed(info)end
end
return nil
end
info.guard=g
end
return g
end

local function kept_fill(list,src,keep)
for i=#list,1,-1 do list[i]=nil end
local k=0
for i=1,#src do
local link=src[i]
local info=chainInfo[link]
if keep==nil or keep(info)then
local s=info~=nil and info.sleep or nil
if s==nil then
k=k+1
list[k]=link
elseif s.modeOnly then
if mode_awake(s.mode)then
k=k+1
list[k]=link
end
else
k=k+1
list[k]=guard_of(link,info)
end
end
end
return list
end

local function kept_list(hookType,src,st)
if liveAt~=walkFrame then live_refresh()end
local n=#src
local gen=chainGen[hookType]or 0
if n~=st.len or src~=st.src or src[1]~=st.first or src[n]~=st.last or gen~=st.gen
or modeGen~=st.mgen then
kept_fill(st.list,src,nil)
st.len,st.src,st.first,st.last,st.gen,st.mgen=n,src,src[1],src[n],gen,modeGen
end
return st.list
end
local function kept_state()return{list={},len=-1,gen=-1,mgen=-1}end

local seatAt,seatMemo=-1,{}

local memberAt,memberOf=-1,{}
local gatedOf={}
local function seat_in(token,i)
if token==nil or token=="VOTE"then return true end
if seatAt~=walkFrame then
seatAt=walkFrame
for k in pairs(seatMemo)do seatMemo[k]=nil end
end
local g=seatMemo[i]
if g==nil then
local G=OF.groups
if G==nil or type(G.of)~="function"then return true end
g=G.of(i)or 0
seatMemo[i]=g
end
if token=="FREE"then return g==0 end
if token=="MODE"then return g==1 end
if token=="RUN"then return g==2 end
if token=="ROUND"then return g~=0 end
return true
end
OF.seat_in=seat_in

local function group_gate(fn,token,mode,hookType,lend)
local skip=GATE_SKIP[hookType]==true
local mario=LOCAL_TYPES[hookType]==true
local isHud=hookType==HOOK_ON_HUD_RENDER or hookType==HOOK_ON_HUD_RENDER_BEHIND
local hud=token=="MODE"and isHud
if token~="FREE"then lend=nil end
return function(...)

if mode~=nil then
if liveAt~=walkFrame then live_refresh()end
if liveKey~=mode then
local gone=goneAt[mode]
if gone==nil or walkFrame-gone>MODE_GRACE then return nil end
end
end
local member=OF.group_member(token,mode)
if mario and member then
local m=...
if m~=nil and m.playerIndex~=0 and not seat_in(token,m.playerIndex)then return nil end
end
local lent=not member and lend~=nil and lent_here(lend)

if lent and mario then
local m=...
if m~=nil and m.playerIndex~=0 then
local G=OF.groups
local own=TOKEN_OF_WIRE[(G~=nil and type(G.mine)=="function")and G.mine()or 0]
if not seat_in(own,m.playerIndex)then lent=false end
end
end
if member or lent then

if(hud or(lent and isHud))and vote_owns_screen()then return nil end
local o=ownerNow

if member then
ownerNow=token
else
local G=OF.groups
ownerNow=TOKEN_OF_WIRE[(G~=nil and type(G.mine)=="function")and G.mine()or 0]or token
end

local a,b,c=fn(...)
ownerNow=o
return a,b,c
end
if skip then return nil end
if mario then
local m=...
if m~=nil and(m.playerIndex==0 or not seat_in(token,m.playerIndex))then return nil end
end
return run_muted(token,fn,...)
end
end
OF.group_gate=group_gate

local function settle_gated(hookType)
local list=gatedOf[hookType]
if list==nil then return end
if memberAt~=walkFrame then
memberAt=walkFrame
for k in pairs(memberOf)do memberOf[k]=nil end
end
for i=1,#list do
local info=list[i]
local token=info.gateToken
local member=memberOf[token]
if member==nil then
member=OF.group_member(token,nil)and true or false
memberOf[token]=member
end
info.call=member and info.fast or info.fn
end
end

OF.interactPlugins=OF.interactPlugins or{}
function OF.add_interact(file,fn,scope)
if type(fn)~="function"then return false end
local list=OF.interactPlugins
list[#list+1]={file=file,fn=fn,scope=scope,token=OF.scope_owner(scope,file)}
return true
end

local QUIET={}
do
local names={}
for k,v in pairs(_G)do
if type(k)=="string"and type(v)=="function"then names[#names+1]=k end
end
for _,k in ipairs(names)do
local kind=nil
if string.match(k,"^play_sound")or string.match(k,"^play_character_sound")
or k=="audio_sample_play"or k=="audio_stream_play"or k=="play_music"
or k=="play_secondary_music"or k=="djui_popup_create"or k=="djui_chat_message_create"
or k=="set_camera_mode"or k=="camera_freeze"or string.match(k,"^set_camera_.*shake")
or k=="set_environmental_camera_shake"or string.match(k,"^cutscene_object")then
kind="start"
elseif string.match(k,"^fadeout_")or k=="stop_background_music"or k=="camera_unfreeze"
or((string.match(k,"^camera_")or string.match(k,"^set_camera"))
and not string.match(k,"_get")and not string.match(k,"is_")and not string.match(k,"_config_"))then
kind="restore"
end
if kind~=nil then QUIET[k]=kind end
end
local ACTS={set_mario_action=true,drop_and_set_mario_action=true,
hurt_and_set_mario_action=true,set_jumping_action=true}
for k in pairs(ACTS)do
if type(_G[k])=="function"then QUIET[k]="own"end
end
for k,kind in pairs(QUIET)do

local real=(kind=="own"and OF.shadowed[k])or _G[k]
local wrapper
if kind=="own"then
wrapper=function(m,...)

if muteDepth>0 and m~=nil and m.playerIndex==0 and not(handBack and not OF.output_muted("restore"))then return 0 end
return real(m,...)
end
else
local inStub=false
wrapper=function(...)
if muteDepth>0 and OF.output_muted(kind)then return nil end

local now=rawget(_G,k)
if now~=real and now~=wrapper and not inStub and type(now)=="function"then
inStub=true
local ok,a,b,c=pcall(now,...)
inStub=false
if not ok then error(a,0)end
return a,b,c
end
return real(...)
end
end
_ENV[k]=wrapper

OF.shadowed[k]=wrapper
end
end
OF.QUIET=QUIET

local bodyBusyAt,bodyBusy=-1,false
local hidAt,hidMemo={},{}

local function bodies_busy()
if bodyBusyAt~=walkFrame then
bodyBusyAt=walkFrame
local G=OF.groups
bodyBusy=G~=nil and type(G.busy)=="function"and G.busy()==true
end
return bodyBusy
end
local function body_hidden(i)
if i==nil or i==0 or not bodies_busy()then return false end
if hidAt[i]==walkFrame then return hidMemo[i]end
local G=OF.groups
local h=type(G.hides_body)=="function"and G.hides_body(i)==true
hidAt[i],hidMemo[i]=walkFrame,h
return h
end
OF.body_hidden=body_hidden

OF.unseenSkips=OF.unseenSkips or{act=0,anim=0}
local unseenSkips=OF.unseenSkips

local function seat_of_body(o)
if o==nil or type(o)=="number"then return nil end
local gi=o.globalPlayerIndex
if type(gi)=="number"and type(network_local_index_from_global)=="function"then
local li=network_local_index_from_global(gi)
if li==nil or li<=0 then return nil end
local m=gMarioStates[li]
if m~=nil and m.marioObj==o then return li end
return nil
end
for s=1,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[s]
if m~=nil and m.marioObj==o then return s end
end
return nil
end

local function target_hidden(target,byObject)
if target==nil or not bodies_busy()then return false end
if byObject then
local s=seat_of_body(target)
return s~=nil and body_hidden(s)
end
local i=target.playerIndex
return i~=nil and i~=0 and body_hidden(i)
end
OF.body_target_hidden=target_hidden

local BODY_ANIMS={
set_mario_animation="m",set_mario_anim_with_accel="m",set_character_animation="m",
set_character_anim_with_accel="m",set_anim_to_frame="m",
smlua_anim_util_set_animation="o",
}
OF.BODY_ANIMS=BODY_ANIMS
for k,takes in pairs(BODY_ANIMS)do
local real=OF.shadowed[k]or _ENV[k]
if type(real)=="function"then
local byObject=takes=="o"
local fn=function(target,...)
if target_hidden(target,byObject)then
unseenSkips.anim=unseenSkips.anim+1
return 0
end
return real(target,...)
end
_ENV[k]=fn
OF.shadowed[k]=fn
end
end

function OF.output_refused(name,m)
if BODY_ANIMS[name]~=nil and target_hidden(m,BODY_ANIMS[name]=="o")then return true end
local kind=QUIET[name]
if kind==nil or muteDepth==0 then return false end
if kind=="own"then return m~=nil and m.playerIndex==0 and not(handBack and not OF.output_muted("restore"))end
return OF.output_muted(kind)
end

do
local function stamp(data)
if ownerNow==nil or type(data)~="table"or data.ofG~=nil then return end
local wire=WIRE_OF[ownerNow]
if wire==nil then return end
data.ofG=wire
if wire==1 or wire==2 then
local G=OF.groups
data.ofS=(G~=nil and type(G.serial)=="function")and G.serial(wire)or nil
end
end

OF.stamp_owner=stamp
local send,sendTo=_G.network_send,_G.network_send_to
if type(send)=="function"then
_ENV.network_send=function(reliable,data,...)stamp(data)return send(reliable,data,...)end
end
if type(sendTo)=="function"then
_ENV.network_send_to=function(i,reliable,data,...)stamp(data)return sendTo(i,reliable,data,...)end
end
end

OF.PACKET_HOLD_FRAMES=45
function OF.packet_muted(data)
if type(data)~="table"then return nil end
local token=TOKEN_OF_WIRE[data.ofG]
if token==nil then return nil end

memoAt=-1
if OF.group_member(token)then return nil end
if(data.ofG==1 or data.ofG==2)and type(data.ofS)=="number"then
local G=OF.groups
local known=(G~=nil and type(G.serial)=="function")and G.serial(data.ofG)or 0
if data.ofS>known then return"hold"end
end
return token
end
OF.run_muted=run_muted

OF.packets.REFUSED_MAX=96
OF.packets.REFUSED_OVERFLOW="(more distinct refusals than are kept)"
OF.packets.refusedKinds=OF.packets.refusedKinds or 0
local function packet_refused(key)
local refused=OF.packets.refused
if refused[key]==nil then
if OF.packets.refusedKinds>=OF.packets.REFUSED_MAX then key=OF.packets.REFUSED_OVERFLOW end
if refused[key]==nil then OF.packets.refusedKinds=OF.packets.refusedKinds+1 end
end
refused[key]=(refused[key]or 0)+1
end

function OF.packet_refuse(ofp,why)
packet_refused(tostring(ofp)..": "..tostring(why))
return false
end

function OF.packet_refusals()
local rows={}
for key,n in pairs(OF.packets.refused)do rows[#rows+1]={key,n}end
table.sort(rows,function(a,b)
if a[2]~=b[2]then return a[2]>b[2]end
return a[1]<b[1]
end)
local lines={}
for _,row in ipairs(rows)do lines[#lines+1]=row[1].." x"..tostring(row[2])end
return lines
end

function OF.packet_route(data)
if type(data)~="table"or type(data.ofp)~="string"then return false end
local kind=OF.packets.kinds[data.ofp]
if kind==nil then return false end
local ok,why=OF.packet_valid(data,kind.spec)
if not ok then
packet_refused(data.ofp..": "..tostring(why))
return true
end
OF.packets.routed=OF.packets.routed+1
local fine,err=pcall(kind.handler,data)
if not fine then
packet_refused(data.ofp..": threw "..OF.hook_said(tostring(err)))
end
return true
end

local heldPackets={}
local packetWalk=nil
local function release_held()
local keep={}
local list=heldPackets
heldPackets={}
for _,held in ipairs(list)do
local muted=OF.packet_muted(held.data)
if muted=="hold"and walkFrame-held.at<OF.PACKET_HOLD_FRAMES then
keep[#keep+1]=held
elseif packetWalk~=nil then
local token=muted
if token=="hold"then token=TOKEN_OF_WIRE[held.data.ofG]end
local ok,err
if token==nil then ok,err=pcall(packetWalk,held.data)
else ok,err=pcall(run_muted,token,packetWalk,held.data)end
if not ok then record_throw("held packet",err)end
end
end
for _,held in ipairs(heldPackets)do keep[#keep+1]=held end
heldPackets=keep
end

function hook_event(hookType,fn,scope)

if type(fn)~="function"then

local seq=(hookCounts[hookType]or 0)+1
local named=OF.hook_file(hookType,seq)
local key=(hookNames[hookType]or("hook "..tostring(hookType)))
.." #"..tostring(seq)
..(named and(" "..named)or"")
..": registered with "..type(fn)..", not a function"
if OF.hookErrors[key]==nil then
OF.hookErrorCount=OF.hookErrorCount+1
end
OF.hookErrors[key]=(OF.hookErrors[key]or 0)+1
error_now()
return 0
end

hookCounts[hookType]=(hookCounts[hookType]or 0)+1
local seq=hookCounts[hookType]

local named=OF.hook_file(hookType,seq)
local label=(hookNames[hookType]or("hook "..tostring(hookType)))
.." #"..seq
..(named and(" "..named)or"")

local seatScope=scope
local ownerMode=nil
if type(scope)=="table"then seatScope,ownerMode=scope.seat,scope.mode end
local owner=OF.scope_owner(scope,named)
local lend=type(scope)=="table"and type(scope.lend)=="string"and scope.lend or nil

local when,busy,busyOf,route,every=nil,nil,nil,nil,nil
if type(scope)=="table"then
when,busy,busyOf,route=scope.when,scope.busy,scope.busyOf,scope.route
if hookType==HOOK_UPDATE and type(scope.every)=="number"and scope.every>1 then every=scope.every end
end

local gateRaw,gateToken=nil,nil
if owner~=nil and ownerMode==nil and LOCAL_TYPES[hookType]==true then
gateRaw,gateToken=fn,owner
end
if owner~=nil then fn=group_gate(fn,owner,ownerMode,hookType,lend)end

if hookType==HOOK_BEFORE_SET_MARIO_ACTION and HOOK_BEFORE_SET_MARIO_ACTION~=nil then
local inner=fn
fn=function(m,action,...)
local answer=inner(m,OF.act.incoming(m,action),...)
if math.type(answer)=="integer"and answer>0xFFFFFFFF then
answer=OF.act.outgoing(m,answer)
end
return answer
end
end

local sleepInfo=nil
if when~=nil or busy~=nil or busyOf~=nil or ownerMode~=nil or every~=nil then
local phase=0
if every~=nil then
phase=everyNext[every]or 0
everyNext[every]=(phase+7)%every
end
sleepInfo={when=when,busy=busy,busyOf=busyOf,mode=ownerMode,every=every,phase=phase,
modeOnly=ownerMode~=nil and when==nil and busy==nil and busyOf==nil and every==nil}
end

local wrapped=function(...)
if sleepInfo~=nil and not awake(sleepInfo)then return nil end

if OF.costWatch then

local outer,outerScope=OF.hookNow,OF.hookScope
OF.hookNow,OF.hookScope=label,scope
local began=clock_elapsed_f64 and clock_elapsed_f64()or nil
local ownerAt=ownerNow
local ok,a,b,c=pcall(fn,...)
if not ok then ownerNow=ownerAt end
if began~=nil and clock_elapsed_f64 then
local spent=clock_elapsed_f64()-began

OF.costFrame=(OF.costFrame or 0)+spent
local was=OF.costOf[label]
if was==nil or spent>was then OF.costOf[label]=spent end
end
OF.hookNow,OF.hookScope=outer,outerScope

if OF.hookSeen~=nil then OF.hookSeen(label,hookType,ok,a,scope)end
if ok then return a,b,c end
record_throw(label,a)
return nil
end

local ownerAt=ownerNow
local ok,a,b,c=pcall(fn,...)
if ok then return a,b,c end

ownerNow=ownerAt
record_throw(label,a)
return nil
end

local word=LAST_WORD[hookType]
if word~=nil and not FANNED[hookType]then
local said=lastSaid[hookType]
if said==nil then
said={first=seq}
lastSaid[hookType]=said
end
local inner=wrapped
wrapped=function(...)
if seq==said.first then said.value=nil end
local a,b,c=inner(...)
if type(a)==word then said.value=a end
return a,b,c
end
end

if not FANNED[hookType]then return engine_hook_event(hookType,wrapped)end

local chain=chains[hookType]
if chain==nil then
chain={}
chains[hookType]=chain

if FANNED[hookType]=="reset"then

local passOf=hookType==HOOK_ON_HUD_RENDER

local phase=passOf and 2 or 1

local hudKept=kept_state()
local function hud_walk(watch,ownerAt,solo,trusted,...)

local list=solo==nil and kept_list(hookType,chain,hudKept)or chain
for i=1,#list do
if i>1 and(hudMoved or not trusted)then
OF.hud_reset_params()
hudMoved=false
end
local link=list[i]
local info=chainInfo[link]
if solo~=nil and(info==nil or info.fn~=solo)then

elseif solo~=nil and info.sleep~=nil and not awake(info.sleep)then

elseif info==nil or watch then
link(...)
elseif info.rest==nil or due(info)then
local ok,said=pcall(info.fn,...)
if not ok then ownerNow=ownerAt;faulted(info,said)
elseif info.streak~=nil then healed(info)end
end
end
end
engine_hook_event(hookType,function(...)
if passOf then OF.hudPass=(OF.hudPass or 0)+1 end
local ownerAt=ownerNow
local trusted=hud_wrappers_in_place()
local watch=OF.costWatch

local solo=OF.hudSoloFn~=nil and OF.hudSoloFn()or nil
hudMoved=false

local U=OF.util
local memo=U~=nil and U.pass_memo_open~=nil
if not memo then return hud_walk(watch,ownerAt,solo,trusted,...)end
U.pass_memo_open(phase)
local done,why=pcall(hud_walk,watch,ownerAt,solo,trusted,...)
U.pass_memo_close(phase)
if not done then error(why,0)end
end)
elseif FANNED[hookType]=="first"then

engine_hook_event(hookType,function(...)
local watch=OF.costWatch
local ownerAt=ownerNow
for i=1,#chain do
local link=chain[i]
local info=chainInfo[link]
local answer
if info==nil or watch then
answer=link(...)
else
local ok,said=pcall(info.fn,...)
if not ok then ownerNow=ownerAt;faulted(info,said)
else
answer=said
if info.streak~=nil then healed(info)end
end
end
if type(answer)=="number"then return answer end
end
return nil
end)
elseif LOCAL_TYPES[hookType]then

local remoteList,remoteLen,remoteFirst,remoteLast=nil,-1,nil,nil

local keptLocal,keptRemote=kept_state(),kept_state()
local settledAt=-1
local padGated=hookType==HOOK_BEFORE_MARIO_UPDATE
engine_hook_event(hookType,function(m,...)
local remote=m~=nil and m.playerIndex~=0
local ownerAt=ownerNow
local watch=OF.costWatch

local np=remote and gNetworkPlayers[m.playerIndex]or nil
if remote and(np==nil or not np.connected)then

for i=1,#chain do
local link=chain[i]
local info=chainInfo[link]
if info==nil then
link(m,...)
elseif info.allSeats and(info.sleep==nil or awake(info.sleep))then
if watch then
link(m,...)
elseif info.rest==nil or due(info)then
local ok,said=pcall(info.fn,m,...)
if not ok then ownerNow=ownerAt;faulted(info,said)
elseif info.streak~=nil then healed(info)end
end
end
end
else
local walk=chain
if remote then
local n=#chain
if n~=remoteLen or chainMoved[hookType]
or chain[1]~=remoteFirst or chain[n]~=remoteLast then

local list={}
for i=1,n do
local link=chain[i]
local info=chainInfo[link]
if info==nil or not info.localOnly then
list[#list+1]=link
end
end
remoteList,remoteLen=list,n
remoteFirst,remoteLast=chain[1],chain[n]
chainMoved[hookType]=nil
end
walk=remoteList
end

walk=kept_list(hookType,walk,walk==chain and keptLocal or keptRemote)
if settledAt~=walkFrame then
settledAt=walkFrame
settle_gated(hookType)
end

local gated=padGated and not remote and padGate.open(m)
for i=1,#walk do
local link=walk[i]
local info=chainInfo[link]
if gated then padGate.turn(m,info~=nil and(padGate.ballot
and info.ballot==true or not padGate.ballot and info.pad==true))end
if info==nil then
link(m,...)
elseif watch then
link(m,...)
elseif info.rest==nil or due(info)then
local ok,said=pcall(info.call,m,...)
if not ok then ownerNow=ownerAt;faulted(info,said)
elseif info.streak~=nil then healed(info)end
end
end
if gated then padGate.close(m)end
end

if hookType==HOOK_MARIO_UPDATE then OF.quiet_inactive_particles(m)end
end)
elseif ROUTED[hookType]~=nil then

local maxSeat=MAX_PLAYERS or 16

local routeKind=ROUTED[hookType]
local lists,allKey={},{}
local builtLen,builtFirst,builtLast,builtGen=-1,nil,nil,-1
local function admits(r,k1,k2)
if routeKind=="body"or routeKind=="surface"then return r==k1 end
local marks,types=r.marks,r.types

if type(marks)=="function"then marks=marks()end
if type(types)=="function"then types=types()end
if marks~=nil then
local hit=false
for j=1,#marks do if marks[j]==k2 then hit=true;break end end
if not hit then return false end
end
if types~=nil then
local hit=false
for j=1,#types do if types[j]==k1 then hit=true;break end end
if not hit then return false end
end
return true
end
local builtMode=-1
local function route_list(k1,k2)
if liveAt~=walkFrame then live_refresh()end
local n=#chain
if n~=builtLen or chain[1]~=builtFirst or chain[n]~=builtLast
or(chainGen[hookType]or 0)~=builtGen or modeGen~=builtMode then
for k in pairs(lists)do lists[k]=nil end
builtLen,builtFirst,builtLast=n,chain[1],chain[n]
builtGen,builtMode=chainGen[hookType]or 0,modeGen
end
local inner=lists[k1]
if inner==nil then
inner={}
lists[k1]=inner
end
local slot=k2==nil and allKey or k2
local list=inner[slot]
if list==nil then

list=kept_fill({},chain,function(info)
local r=info~=nil and info.route or nil
return r==nil or k1==allKey or admits(r,k1,k2)
end)
inner[slot]=list
end
return list
end
OF.routeLists=OF.routeLists or{}
OF.routeLists[hookType]=function()return lists end
local function route_walk(list,...)
local ownerAt=ownerNow
local watch=OF.costWatch
for i=1,#list do
local link=list[i]
local info=chainInfo[link]
if info==nil then
link(...)
elseif watch then
link(...)
elseif info.rest==nil or due(info)then
local ok,said=pcall(info.fn,...)
if not ok then ownerNow=ownerAt;faulted(info,said)
elseif info.streak~=nil then healed(info)end
end
end
end
if routeKind=="body"then
engine_hook_event(hookType,function(...)
local o=...
if o==nil then return route_walk(route_list(allKey),...)end
local seat=o.oBehParams
if type(seat)~="number"then return route_walk(route_list(allKey),...)end
local body=false
if seat>=1 and seat<=maxSeat then
local m=gMarioStates[seat-1]
body=m~=nil and m.marioObj==o
end
if body and seatGap and seat>=2 then
local np=gNetworkPlayers[seat-1]
if np~=nil and not np.connected then
OF.renderSkipped=(OF.renderSkipped or 0)+1

local ownerAt=ownerNow
local watch=OF.costWatch
for i=1,#chain do
local link=chain[i]
local info=chainInfo[link]
if info==nil then
link(...)
elseif info.allSeats then
if watch then
link(...)
elseif info.rest==nil or due(info)then
local ok,said=pcall(info.fn,...)
if not ok then ownerNow=ownerAt;faulted(info,said)
elseif info.streak~=nil then healed(info)end
end
end
end
return
end
end
return route_walk(route_list(body and"mario"or"other"),...)
end)
elseif routeKind=="surface"then
engine_hook_event(hookType,function(surface,dynamic,...)
return route_walk(route_list(dynamic and"dynamic"or"static"),surface,dynamic,...)
end)
else
engine_hook_event(hookType,function(...)
local node=...
if node==nil then return route_walk(route_list(allKey),...)end
return route_walk(route_list(node.type or-1,node.hookProcess or 0),...)
end)
end
elseif hookType==HOOK_ON_PACKET_RECEIVE then

local function walk(data,...)
if OF.packet_route(data)then return end
local ownerAt=ownerNow
local watch=OF.costWatch
for i=1,#chain do
local link=chain[i]
local info=chainInfo[link]
if info==nil or watch then
link(data,...)
else
local ok,said=pcall(info.fn,data,...)
if not ok then ownerNow=ownerAt;record_throw(info.label,said)end
end
end
end
packetWalk=walk

engine_hook_event(hookType,function(data,...)

local U=OF.util
if U~=nil and U.pass_memo_cut~=nil then U.pass_memo_cut()end

if type(data)=="table"and data.es~=nil and OF.net~=nil
and OF.net.event_seen~=nil and OF.net.event_seen(data)then return end
local muted=OF.packet_muted(data)
if muted==nil then return walk(data,...)end
if muted=="hold"then
if#heldPackets<64 then heldPackets[#heldPackets+1]={data=data,at=walkFrame}end
return
end
local ok,err=pcall(run_muted,muted,walk,data,...)
if not ok then record_throw("muted packet",err)end
end)
else
local ticks=hookType==HOOK_UPDATE

local rooms=hookType==HOOK_ON_LEVEL_INIT

local seats=hookType==HOOK_ON_PLAYER_CONNECTED or hookType==HOOK_ON_PLAYER_DISCONNECTED

local walkKept=kept_state()
OF.keptOf=OF.keptOf or{}
OF.keptOf[hookType]=walkKept
local function chain_walk(watch,ownerAt,...)
local list=kept_list(hookType,chain,walkKept)
for i=1,#list do
local link=list[i]
local info=chainInfo[link]
if info==nil or watch then
link(...)
elseif info.rest==nil or due(info)then
local ok,said=pcall(info.fn,...)
if not ok then ownerNow=ownerAt;faulted(info,said)
elseif info.streak~=nil then healed(info)end
end
end
end
local walk=function(...)
local watch=OF.costWatch
local ownerAt=ownerNow
if rooms then OF.roomGen=(OF.roomGen or 0)+1 end
if seats then
local cutU=OF.util
if cutU~=nil and cutU.pass_memo_cut~=nil then cutU.pass_memo_cut()end
end

local U=ticks and OF.util or nil
local memo=U~=nil and U.pass_memo_open~=nil
if ticks then
walkFrame=walkFrame+1
if walkFrame%30==1 then OF.seat_gap_refresh()end
if heldPackets[1]~=nil then
release_held()
if memo then U.pass_memo_cut()end
end
end
if not memo then return chain_walk(watch,ownerAt,...)end
U.pass_memo_open(3)
local done,why=pcall(chain_walk,watch,ownerAt,...)
U.pass_memo_close(3)
if not done then error(why,0)end
end
walkers[hookType]=walk
if hookType==HOOK_ON_PLAYER_CONNECTED or hookType==HOOK_ON_PLAYER_DISCONNECTED then
OF.seatHandlers[hookType]=chain
end
engine_hook_event(hookType,walk)
end
end
table.insert(chain,wrapped)
chainInfo[wrapped]={fn=fn,label=label,hookType=hookType,
gateRaw=gateRaw,gateToken=gateToken,
localOnly=seatScope==OF.LOCAL_MARIO and LOCAL_TYPES[hookType]==true,
allSeats=seatScope==OF.ALL_SEATS
and(LOCAL_TYPES[hookType]==true or hookType==HOOK_ON_OBJECT_RENDER),
owner=owner,sleep=sleepInfo,route=ROUTED[hookType]~=nil and route or nil,

pad=type(scope)=="table"and scope.pad==true or nil,

ballot=type(scope)=="table"and scope.ballot==true or nil}

local info=chainInfo[wrapped]
info.call=fn
if gateRaw~=nil then
local raw,token=gateRaw,gateToken
info.fast=function(m,...)
if m~=nil and m.playerIndex~=0 and not seat_in(token,m.playerIndex)then return nil end
local o=ownerNow
ownerNow=token
raw(m,...)
ownerNow=o
end
local list=gatedOf[hookType]
if list==nil then
list={}
gatedOf[hookType]=list
end
list[#list+1]=info
end
return 1
end

OF.shadowed.hook_event=hook_event

function OF.seat_replay(hookType,m)
if hookType~=HOOK_ON_PLAYER_CONNECTED and hookType~=HOOK_ON_PLAYER_DISCONNECTED then return false end
local walk=walkers[hookType]
if walk==nil or m==nil then return false end
local was=OF.seatReplaying
OF.seatReplaying=hookType
local ok,said=pcall(walk,m)
OF.seatReplaying=was
if not ok then record_throw("seat replay "..tostring(hookNames[hookType]or hookType),said)end
return ok
end

OF.costOf=OF.costOf or{}
OF.costWatch=OF.costWatch or nil

function OF.watch_cost(on)
OF.costWatch=(on==true)or nil
if not OF.costWatch then return false end
for key in pairs(OF.costOf)do OF.costOf[key]=nil end
return true
end

function OF.hook_costs(most)
local list={}
for name,seconds in pairs(OF.costOf)do
table.insert(list,{name=name,seconds=seconds})
end
table.sort(list,function(x,y)
if x.seconds~=y.seconds then return x.seconds>y.seconds end
return x.name<y.name
end)
while most~=nil and#list>most do table.remove(list)end
return list
end

function OF.hook_errors()
local list={}
for text,count in pairs(OF.hookErrors)do
table.insert(list,{text=text,count=count})
end
table.sort(list,function(x,y)
if x.count~=y.count then return x.count>y.count end
return x.text<y.text
end)
return list
end

OF.wireWatch=OF.wireWatch or nil
OF.wireSent=OF.wireSent or{}
OF.wireTried=OF.wireTried or{}
OF.wirePosted=OF.wirePosted or{}
OF.wireWorst=OF.wireWorst or{}
OF.wireMoments=OF.wireMoments or{}

OF.wireBytes=OF.wireBytes or{}

local WIRE_KEEP=6

local wireFrameSent,wireFrameTried,wireFramePosted=0,0,0
local wireLabel=nil

local wireBegan,wireFrames=nil,0
local wireTotalSent,wireTotalTried,wireTotalPosted=0,0,0
local wireTotalBytes=0

local function wire_fanout()
local n=0
for i=1,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if np~=nil and np.connected then n=n+1 end
end
return n
end

local function wire_bytes(name,bytes)
if bytes==nil or bytes<=0 then return end
wireTotalBytes=wireTotalBytes+bytes
OF.wireBytes[name]=(OF.wireBytes[name]or 0)+bytes
end

function OF.watch_wire(on)
OF.wireWatch=(on==true)or nil
for key in pairs(OF.wireSent)do OF.wireSent[key]=nil end
for key in pairs(OF.wireTried)do OF.wireTried[key]=nil end
for key in pairs(OF.wirePosted)do OF.wirePosted[key]=nil end
for key in pairs(OF.wireMoments)do OF.wireMoments[key]=nil end
for key in pairs(OF.wireBytes)do OF.wireBytes[key]=nil end
wireTotalBytes=0
while#OF.wireWorst>0 do table.remove(OF.wireWorst)end
wireFrameSent,wireFrameTried,wireFramePosted=0,0,0
wireLabel=nil
wireFrames,wireTotalSent,wireTotalTried,wireTotalPosted=0,0,0,0
wireBegan=OF.wireWatch and clock_elapsed_f64~=nil
and clock_elapsed_f64()or nil
return OF.wireWatch==true
end

function OF.note_sync(key,sent,value)
local name=tostring(key)
wireFrameTried=wireFrameTried+1
OF.wireTried[name]=(OF.wireTried[name]or 0)+1
if not sent then return end
wireFrameSent=wireFrameSent+1
OF.wireSent[name]=(OF.wireSent[name]or 0)+1
local size=OF.util~=nil and OF.util.lnt_size or nil
if size~=nil then
wire_bytes(name,(12+size(name)+size(value))*wire_fanout())
end
end

function OF.note_packet(kind,data,everybody)
local name=tostring(kind or"unnamed")
wireFramePosted=wireFramePosted+1
OF.wirePosted[name]=(OF.wirePosted[name]or 0)+1
if type(data)=="table"and OF.util.asks(OF.util,"packet_cost")then
local bytes=OF.util.packet_cost(data)
wire_bytes(name,everybody and bytes*wire_fanout()or bytes)
end
end

function OF.wire_mark(label)
if not OF.wireWatch then return false end
wireLabel=tostring(label)
return true
end

local function wire_roll()
wireFrames=wireFrames+1
wireTotalSent=wireTotalSent+wireFrameSent
wireTotalTried=wireTotalTried+wireFrameTried
wireTotalPosted=wireTotalPosted+wireFramePosted

if wireLabel~=nil then
local was=OF.wireMoments[wireLabel]
if was==nil then
OF.wireMoments[wireLabel]={sent=wireFrameSent,
tried=wireFrameTried,posted=wireFramePosted,times=1}
else
was.times=was.times+1
if wireFrameSent+wireFramePosted>was.sent+was.posted then
was.sent,was.tried,was.posted=
wireFrameSent,wireFrameTried,wireFramePosted
end
end
end

if wireFrameSent+wireFramePosted>0 then
table.insert(OF.wireWorst,{
sent=wireFrameSent,tried=wireFrameTried,
posted=wireFramePosted,label=wireLabel,
})
table.sort(OF.wireWorst,function(x,y)
local a=x.sent+x.posted
local b=y.sent+y.posted
if a~=b then return a>b end
return(x.tried or 0)>(y.tried or 0)
end)
while#OF.wireWorst>WIRE_KEEP do table.remove(OF.wireWorst)end
end

wireFrameSent,wireFrameTried,wireFramePosted=0,0,0
wireLabel=nil
end

OF.wire_roll=wire_roll

function OF.wire_keys(most)
local list={}
for name,sent in pairs(OF.wireSent)do
table.insert(list,{name=name,sent=sent,
tried=OF.wireTried[name]or sent})
end

for name,tried in pairs(OF.wireTried)do
if OF.wireSent[name]==nil then
table.insert(list,{name=name,sent=0,tried=tried})
end
end
table.sort(list,function(x,y)
if x.sent~=y.sent then return x.sent>y.sent end
if x.tried~=y.tried then return x.tried>y.tried end
return x.name<y.name
end)
while most~=nil and#list>most do table.remove(list)end
return list
end

function OF.wire_heaviest(most)
local list={}
for name,bytes in pairs(OF.wireBytes)do
table.insert(list,{name=name,bytes=bytes})
end
table.sort(list,function(x,y)
if x.bytes~=y.bytes then return x.bytes>y.bytes end
return x.name<y.name
end)
while most~=nil and#list>most do table.remove(list)end
return list
end

function OF.wire_moments()
local list={}
for name,entry in pairs(OF.wireMoments)do
table.insert(list,{name=name,sent=entry.sent,
tried=entry.tried,posted=entry.posted,times=entry.times})
end
table.sort(list,function(x,y)
local a,b=x.sent+x.posted,y.sent+y.posted
if a~=b then return a>b end
return x.name<y.name
end)
return list
end

function OF.wire_packets(most)
local list={}
for name,count in pairs(OF.wirePosted)do
table.insert(list,{name=name,count=count})
end
table.sort(list,function(x,y)
if x.count~=y.count then return x.count>y.count end
return x.name<y.name
end)
while most~=nil and#list>most do table.remove(list)end
return list
end

function OF.wire_rate()
local seconds=nil
if wireBegan~=nil and clock_elapsed_f64~=nil then
seconds=clock_elapsed_f64()-wireBegan
end
if seconds==nil or seconds<=0 then seconds=nil end
local peakSent,peakPosted=0,0
for _,entry in ipairs(OF.wireWorst)do
if entry.sent>peakSent then peakSent=entry.sent end
if entry.posted>peakPosted then peakPosted=entry.posted end
end
return{
frames=wireFrames,
seconds=seconds,
sent=wireTotalSent,tried=wireTotalTried,posted=wireTotalPosted,
sentPerSecond=seconds and(wireTotalSent/seconds)or nil,
bytes=wireTotalBytes,
bytesPerSecond=seconds and(wireTotalBytes/seconds)or nil,
postedPerSecond=seconds and(wireTotalPosted/seconds)or nil,
peakSent=peakSent,peakPosted=peakPosted,
}
end

local function sync_store(syncTable)
if syncTable==nil then return nil end
local inner=rawget(syncTable,"_table")
if type(inner)=="table"then return inner end
return nil
end

OF.sync_store=sync_store

function OF.wire_census()
local globals,rows,empty=0,0,0
local store=sync_store(gGlobalSyncTable)
if store~=nil then
for _ in pairs(store)do globals=globals+1 end
end
if gPlayerSyncTable~=nil then
for index=0,15 do
local row=sync_store(gPlayerSyncTable[index])
if row~=nil then
local held=0
for _ in pairs(row)do held=held+1 end
rows=rows+held
local np=gNetworkPlayers~=nil and gNetworkPlayers[index]or nil
if np==nil or not np.connected then empty=empty+held end
end
end
end
return globals,rows,empty
end

local record_throw=keep_error

local SKIPPED={}
local function caught(fn,label,onThrow,perFrame)
if type(fn)~="function"then return fn end
if not perFrame then
return function(...)
local ok,a,b,c=pcall(fn,...)
if ok then return a,b,c end
record_throw(label..": "..OF.hook_said(tostring(a)))
return onThrow
end
end
local info={label=label}
local streak=0
local call=fn

local function after_throw(...)
if info.rest~=nil and(...)==info.who and not due(info)then error(SKIPPED,0)end
local a,b,c=fn(...)
streak,call=0,fn
healed(info)
return a,b,c
end
return function(...)
local ok,a,b,c=pcall(call,...)
if ok then return a,b,c end
if a==SKIPPED then return onThrow end
record_throw(label..": "..OF.hook_said(tostring(a)))
info.who=...
streak,call=streak+1,after_throw
if info.rest==nil and streak>=OF.QUARANTINE_AFTER then
info.rest=0
OF.quarantined[label]=true
end
return onThrow
end
end

OF.hook_caught=caught

OF.TRIGGER_KEYS=OF.TRIGGER_KEYS or{}
function OF.trigger_key(field)
OF.TRIGGER_KEYS[field]=true
end

OF.syncReplaySkipped=0
OF.syncFirstSightAdopted=0

local function sync_label(tbl,field)
if gPlayerSyncTable~=nil then
for i=0,(MAX_PLAYERS or 16)-1 do
if gPlayerSyncTable[i]==tbl then
return"sync change "..tostring(field).."["..i.."]"
end
end
end
return"sync change "..tostring(field)
end

OF.syncChanges=0

OF.PASS_MEMO_KEYS={
ofNoRace=true,ofNoRun=true,ofSpectating=true,ofPermadead=true,
ofJailed=true,ofIdle=true,ofRole=true,
ofGmState=true,ofGmSeed=true,ofRunState=true,ofGM=true,ofGR=true,
ofMvCard=true,ofGmKey=true,ofGmOpts=true,
}

local function only_changes(field,fn)
if type(fn)~="function"then return fn end
local feedsMemo=OF.PASS_MEMO_KEYS[field]==true
return function(tag,oldVal,newVal,...)
if oldVal==newVal and type(newVal)~="table"then
OF.syncReplaySkipped=OF.syncReplaySkipped+1
return
end
if feedsMemo then
local U=OF.util
if U~=nil and U.pass_memo_bump~=nil then U.pass_memo_bump()end
end
OF.syncChanges=OF.syncChanges+1
if oldVal==nil and OF.TRIGGER_KEYS[field]then
OF.syncFirstSightAdopted=OF.syncFirstSightAdopted+1
return
end
return fn(tag,oldVal,newVal,...)
end
end
OF.sync_only_changes=only_changes

local engine_sync_change=hook_on_sync_table_change
function hook_on_sync_table_change(tbl,field,fallback,fn)
return engine_sync_change(tbl,field,fallback,
only_changes(field,caught(fn,sync_label(tbl,field),nil)))
end

OF.seqForgotten=0
function OF.forget_nil_seqs(row)
if row==nil then return 0 end
local seq=rawget(row,"_seq")
local store=sync_store(row)
if type(seq)~="table"or store==nil then return 0 end
local gone={}

for key in pairs(seq)do
local held=store[key]
if held==nil or held==""then gone[#gone+1]=key end
end
for _,key in ipairs(gone)do seq[key]=nil end
OF.seqForgotten=OF.seqForgotten+#gone
return#gone
end

hook_event(HOOK_ON_PLAYER_CONNECTED,function(m)
if m==nil or gPlayerSyncTable==nil then return end
if m.playerIndex==nil or m.playerIndex==0 then return end
OF.forget_nil_seqs(gPlayerSyncTable[m.playerIndex])
end)

local engine_mario_action=hook_mario_action
local function unseen_skips(fn,slot)
if type(fn)~="function"then return fn end
local skip=-1
if slot=="every_frame"then skip=false end
return function(m,...)
if m~=nil then
local i=m.playerIndex
if i~=nil and i~=0 and body_hidden(i)then
unseenSkips.act=unseenSkips.act+1
return skip
end
end
return fn(m,...)
end
end
OF.unseen_skips=unseen_skips
function hook_mario_action(action,spec,...)
if action==nil or action==0 then return nil end
local k=OF.act.sub_of(action)
if type(spec)=="function"then
if k~=nil then spec={every_frame=spec}
else
return engine_mario_action(action,
caught(unseen_skips(spec,"every_frame"),"action "..tostring(action),-1,true),...)
end
end
if type(spec)=="table"then
local wrapped={}
for name,fn in pairs(spec)do
wrapped[name]=caught(unseen_skips(fn,name),
"action "..tostring(action).." "..tostring(name),-1,true)
end
if k~=nil then
local sub=OF.act.subs[k]
sub.hooks=sub.hooks or{}
for name,fn in pairs(wrapped)do
if sub.hooks[name]==nil then sub.hooks[name]=fn end
end
if OF.act.hookedE[sub.E]then return 1 end
OF.act.hookedE[sub.E]=true
local dispatch=OF.act.dispatch(sub.E)
for name,fn in pairs(dispatch)do
dispatch[name]=caught(fn,"action "..tostring(sub.E).." "..name,-1)
end
return engine_mario_action(sub.E,dispatch,...)
end
return engine_mario_action(action,wrapped,...)
end
return engine_mario_action(action,spec,...)
end

OF.shadowed.hook_mario_action=hook_mario_action

local engine_behavior=hook_behavior

OF.raw_hook_behavior=engine_behavior
function hook_behavior(bhvId,objList,replace,initFn,loopFn,name)

local tag="behavior "..tostring(name or bhvId or"unnamed")
local id=engine_behavior(bhvId,objList,replace,
caught(initFn,tag.." init",nil),
caught(loopFn,tag.." loop",nil,true),name)

if bhvId==nil and type(id)=="number"then
OF.ownBhv=OF.ownBhv or{}
OF.ownBhv[id]=true
end

if bhvId~=nil and type(id)=="number"and id~=bhvId then
OF.bhvBase=OF.bhvBase or{}
OF.bhvBase[id]=bhvId
end
return id
end

OF.shadowed.hook_behavior=hook_behavior

local PARTS="actionlog.build_page cabinet.ready catapult.ready chain.ready canvas.ready neonkit.ready noodle.ready tablekit.ready tables.ready ttcore.ready ttdraw.ready ttmenu.ready tg_fourrow:tgfourrow.ready tg_chess:tgchess.ready tg_checkers:tgcheckers.ready tg_holdem:tgholdem.ready tg_toad21:tgtoad21.ready tg_maumau:tgmaumau.ready tg_bluffcall:tgbluffcall.ready tg_starwheel:tgstarwheel.ready tg_bombdice:tgbombdice.ready tg_fleet:tgfleet.ready tg_memory:tgmemory.ready coinpurse.ready cabinet_snake:cabsnake.ready cabinet_bricks:cabbricks.ready cabinet_neon:cabneon.ready cabinet_duel:cabduel.ready cabinet_gleam:cabgleam.ready cabinet_volley:cabvolley.ready cabinet_prism:cabprism.ready mgkit.ready turbomodes.ready pickgrid.pointer uiedgegrid:edgegrid.paint_board hordeai.stand_down hordearms.ready hordedress.ready hordekinds.ready hordepin.ready hordemaps.list_in_mode hzvesper.ready hzgloam.ready hzrimeholt.ready hzworld.ready hordeshow.ready hzwarden.ready anim.ready camfeel.pause_rows camset.ready soundset.ready quickslots.forget romhack.forget wpnanim.ready throws.ready foes.ready foes_reels:foes.reels_ready knight.ready liorah:dancer.ready warden.ready ring.ready rigid2d.ready pinball.ready palace.ready machines.ready mc_claw:claw.ready mc_rollball:rollball.ready mc_puck:puckrush.ready mc_billiards:billiards.ready mc_bowling:bowling.ready mc_prizes:prizes.ready mc_darts:darts.ready mc_hoops:hoops.ready mc_kicker:kicker.ready ballsim.ready actobjects.ready against:oneall.role_gone arena.sweep_rows arms.forget ball.ready bingo.forget_line camera carball:sscar.respawn_spot celebrate.watch_scores courseground.ready pointpick.ready texscroll.ready texshuffle.ready chaos.ready secret.ready quickchat.ready turncoatgear.ready charselect.restore_palette charbox.cap_unrender chatlog.clear cheats.build_rows director.ready clones.ready corpse.ready costumes.build_group_page warheads.ready playchips.ready reels.ready groups_run:runsave.ready groups_scope:groups.scope_ready groups_practice:practice.ready ghostlook.ready renderguard.ready bonusstars.ready molotov.ready tgboard.ready tg_mill:tgmill.ready tg_reversi:tgreversi.ready tg_ttt:tgttt.ready tg_dots:tgdots.ready tg_mancala:tgmancala.ready tgdice.ready tg_dicepoker:tgdicepoker.ready tg_starsheet:tgstarsheet.ready tg_war:tgwar.ready tg_president:tgpresident.ready tg_fivecard:tgfivecard.ready mech.ready spider.ready tg_quadcol:tgquad.ready tg_tower12:tgtower.ready tg_shortfuse:tgfuse.ready tg_tenrungs:tgrungs.ready tg_rumpus:tgrumpus.ready tg_romme:tgromme.ready tg_skat:tgskat.ready tg_doppelkopf:tgdoppel.ready tg_schwimmen:tgswim.ready tgdecks.ready loom.ready slagpit.ready tg_hearts:tghearts.ready tg_spades:tgspades.ready tg_gofish:tggofish.ready tg_solitaire:tgsolitaire.ready tg_baccarat:tgbaccarat.ready tg_maexchen:tgmaexchen.ready tg_plankpanic:tgplank.ready splitgames.ready bwcore.ready glassorb:tumble.ready botbrain.ready colorwheel:cwheel.draw_screen studiocam.playing campaths.ready soundlist.ready soundedit.reset_options soundeditui.ready panes.frame "
.."doorways.build_rows emotes.render_cut "
.."enemies.count engine.ready filter find.ready forge.wrap_logged_deeds forgecat.ready forgecoins.ready forgeix.ready forgemaker.ready forgebounce.ready forgehaz.ready forgetravel.ready forgeplay.ready forgeprops.ready forgelevels.ready fresh.run gamemodes.ready ground.ready guard.row_report guide.build_page forgerides.ready forgemount.ready forgephys.ready forgereact.ready forgegizmo.ready forgewithin.ready forgetint.mark retint.list_for "
.."texedit.reset_options texeditui.door_rows texlist.ready "
.."groups.ready gravaxes.ready gravcam.ready gravcollide.ready gravdoors.ready gravity.ready gravplanet.ready gravplayer.ready gravstep.ready "
.."harsh.report looks.forget portaljump.before_update hats.build_group_page "
.."hud.reveal_cues hudmenu:hud.menu_chips idle.ready keep.frame rng.shuffle compat.create_warp_node "
.."grips.ready input.aim_layer jail.chat_door kit.ready kitmore:kit.more_ready kitmove:kit.move_ready kitplus:kit.plus_ready toys:kit.toys_ready lang.plural ledger.build_entry_row levelfix.count lobbytalk logic.register modeworld.report locks.ready "
.."mappacks.ready mapvote.place_of markers.readout_rows moves.count "
.."modifiers.build_rows modmenu:settings.set_allow_save_edits music "
.."mute.chat_mute net.refuses_move notes.note_row "
.."notify.themed onlook.ready outseat.leave_hint panel.teleport_command panelskin.footer_keys pass.ready shortcuts.forget mapgrid.draw_made uisfx.rows pause.render perms.build_shields_page "
.."uiedge:edge.legend uiedgeend:edgeend.ready uiedgehud:edgehud.row uiedgemenu:edgemenu.install uiedgepause:edgepause.ready playlist.ready persist.ready pets.build_page possess.hides_from_world powerups.wing_speed_step "
.."presence.location quick.build_page ragdoll.ready rando.ready roundbrief.original_star ranks.build_who_page recent.build_reports_page "
.."replay.ready reserve.forget roommods rounds together.build_practice traffic.wrap_meter "
.."rules.rest_of save.edit_due scaler.ready scoreboard.ready "
.."records.add_to_spawner shuffle.off sign.summary skydome.ready slots.ready spawner.spawn spectate.toggle speedrun.build_star_page split.tally_width spray.ready stretch.lua_restarted studio.ready swap.ready tournament.ready "
.."shellcart.ready shellride.ready kartitems.ready rides.ready ridesmooth.ready forgelook.ready forgeaids.ready shellswim.ready floorwater.ready boardride.ready skatelines.ready skatesfx.ready shootmove.ready "
.."kofeel.ready kohit.ready koitems.ready kokit.ready komoves.ready korules.ready koshield.ready "
.."standings.ready stats.ready storm.ready syncaudit.diag_line tags.ready tank.ready hits.ready gunship.ready flat.stands_here tas.build_page teams.draw_sides terrain.ready_part terrain_col:terrain.col_ready terrain_dl:terrain.dl_ready terrain_net:terrain.net_ready terrain_ops:terrain.ops_ready terrain_sculpt:terrain.sculpt_ready terrain_fx:terrain.fx_ready terrain_tricks:terrain.tricks_ready theme.build_screen_page trouble.sidelined unstick.ready util.census_sites venues.ready vote "
.."warp.loaded waypoints.chat_save welcome.name_the_widgets whoplays.ready gadgets.ready zoneworld.ready"
local MODES="football rocketarena assassins bank booksquirm bounty coinrush shooter bossrush chompfever copsandrobbers crown ctf deflect domination flood glassbridge lasttile hexheat hideseek hotpotato hotrope koth laststanding lavaleave line drumroll manhunt blast bombsaway blizzard bombxing blastgrid bumperballs oitc prophunt greendemon shellrace silverfive knockout spots sumo wanted rabbitchase bombsort flyguy lakitu onoffclimb megarampage horde hideballoon sardines shellbattle downhill volleyball oneflag snd turbosoccer camohunt turncoat skyaces neonwake orbfeast coilclash patchwork gungame infected dodgeball teeter swarmblaster balloonbrawl breakthrough rimrush shellpuck fastbreak icehockey golf molepatch lastspark plankpanic giltframe inkrelay trapline tethertower crookedhand lostlakitu swingback noodlebrawl tennis tabletop splitsecond frosttag fuserush beaconwar railhaul skytumble vaultline wallrush plunge skyrally"
OF.SHIPPED_FILES=432

OF.MODES_SHARING_A_FILE={

breakthrough="of_turbomodes.lua",
rimrush="of_turbomodes.lua",
shellpuck="of_turbomodes.lua",
}

local function is_object(value)
local kind=type(value)
return kind=="userdata"or kind=="table"
end

OF.is_object=is_object

function OF.is_own_name(name)
if type(name)~="string"then return false end
local plain=string.lower((string.gsub(name,"\\+#%x+\\+","")))
return string.find(plain,"oldfart",1,true)~=nil
end

function OF.own_mod()
local mods=gActiveMods
if not is_object(mods)then return nil end

for index=0,63 do
local mod=mods[index]
if is_object(mod)and OF.is_own_name(mod.name)then
return mod
end
end
return nil
end

function OF.files_on_disk()
local mod=OF.own_mod()
if mod==nil then return nil end
local count=mod.fileCount
if type(count)~="number"or count<=0 then return nil end
return count
end

OF.EXPECTED_MODES={}
for key in string.gmatch(MODES,"%S+")do
table.insert(OF.EXPECTED_MODES,key)
end

local PART_NAMES={}
for part in string.gmatch(PARTS,"%S+")do

local file,rest=string.match(part,"^([%w_]+):(.+)$")
if rest==nil then rest=part end

local mod,fn=string.match(rest,"^([%w_]+)%.([%w_]+)$")
if mod==nil then mod,fn=rest,"build_page"end

if file==nil then file=mod end

table.insert(PART_NAMES,{file=file,mod=mod,fn=fn})
end

local function part_ok(entry)
local table_=OF[entry.mod]
return type(table_)=="table"and table_[entry.fn]~=nil
end

local function mode_ok(key)
local modes=OF.gamemodes
local registry=type(modes)=="table"and modes.BY_KEY or nil
return registry~=nil and registry[key]~=nil
end

function OF.all_parts()
local parts={}

for _,entry in ipairs(PART_NAMES)do
table.insert(parts,{
name=entry.file,kind="file",ok=part_ok(entry),
})
end

for _,key in ipairs(OF.EXPECTED_MODES)do
table.insert(parts,{name=key,kind="mode",ok=mode_ok(key)})
end

return parts
end

function OF.missing_parts()
local missing={}
for _,entry in ipairs(PART_NAMES)do
if not part_ok(entry)then
table.insert(missing,"of_"..entry.file..".lua")
end
end
for _,key in ipairs(OF.EXPECTED_MODES)do
if not mode_ok(key)then
table.insert(missing,"a gamemode ("..key..")")
end
end
return missing
end

local function say_load_report(text,role,opts)
if OF.util~=nil and type(OF.util.chat)=="function"then
return OF.util.chat(text,role,opts)
end
local plain=text
djui_chat_message_create(plain)
end

local function report_parts()
local missing=OF.missing_parts()
if#missing==0 then return end
say_load_report("oldfart's Lobby did not load fully: "
..table.concat(missing,", "),"warn")
say_load_report("Coop DX logged a script error for each."
.." Say so in the lobby - it explains what is not working.",nil,{more=true})
end

hook_event(HOOK_ON_MODS_LOADED,report_parts)

hook_event(HOOK_ON_MODS_LOADED,function()OF.claim_last_word()end)

hook_event(HOOK_MARIO_OVERRIDE_FLOOR_CLASS,function(m,floorClass)
local venues=OF.venues
if venues==nil or venues.swim_floor_class==nil then return nil end
return venues.swim_floor_class(m)
end)

hook_event(HOOK_BEFORE_PHYS_STEP,function(m,stepType,stepArg)
local venues=OF.venues
if venues==nil or venues.swim_shell_step==nil then return nil end
return venues.swim_shell_step(m,stepType,stepArg)
end)

hook_event(HOOK_ON_MODS_LOADED,function()
if not OF.util.asks(OF.util,"describe")then return end
OF.util.describe("rando",{"start","off"},
"the run")
end)

hook_event(HOOK_ON_MODS_LOADED,function()
if OF.net==nil or OF.net.register_action==nil then return end

OF.net.register_action("queuestart","speedrun",function(asker)
return OF.rounds.start(asker)
end)

OF.net.register_action("queuestop","end_round",function(asker)
return OF.rounds.stop(false,asker)
end)

OF.net.register_action("queueadd","speedrun",function(_,modeKey,arenaKey)
return OF.rounds.add(modeKey~=nil and tostring(modeKey)or nil,
arenaKey~=nil and tostring(arenaKey)or nil)
end)
OF.net.register_action("queuefill","speedrun",function(_,arenaKey)
return OF.rounds.fill_with_everything(
arenaKey~=nil and tostring(arenaKey)or nil)
end)
OF.net.register_action("queueclear","speedrun",function()
return OF.rounds.clear()
end)
OF.net.register_action("queuegap","speedrun",function(_,seconds)
return OF.rounds.set_breather(tonumber(seconds))
end)

OF.net.register_action("gmcard","speedrun",function(_,seconds)
return OF.rounds.set_card(tonumber(seconds))
end)
OF.net.register_action("queueloop","speedrun",function(_,on)
return OF.rounds.set_repeating(tonumber(on)==1)
end)

OF.net.register_action("queuepreset","speedrun",function(asker,key)
return OF.rounds.apply_preset(key,asker)
end)

OF.net.register_action("queuestar","speedrun",function(_,course,act)
return OF.rounds.add_star(tonumber(course),tonumber(act))
end)

OF.net.register_action("queueends","speedrun",function(asker,at)
local choice=OF.rounds.ENDS[tonumber(at)or 0]
if choice==nil then return false,"No such setting."end
return OF.rounds.set_ends(choice,asker)
end)
OF.net.register_action("votecancel","settings",function(asker)
return OF.vote.cancel(asker)
end)

OF.net.register_action("playlist","speedrun",function(asker,on)
return OF.playlist.set(tonumber(on)==1,asker)
end)

OF.net.register_action("votestart","vote",function(asker,kind,who,words)
return OF.vote.start_here(asker,kind,who,words)
end)

OF.net.register_action("modset","speedrun",function(asker,key,level)
return OF.modifiers.set_level_here(asker,key,level)
end)

OF.net.register_action("modclear","speedrun",function(asker)
return OF.modifiers.clear_here(asker)
end)

OF.net.register_action("vision","vision",function(asker,packed)
return OF.modifiers.set_vision_here(asker,tostring(packed))
end)

OF.net.register_action("rule","rules",function(asker,id,step)
return OF.rules.set_here(asker,tostring(id),tonumber(step))
end)

OF.net.register_action("show","vision",function(asker,key)
return OF.theme.show_for_room(asker,tostring(key))
end)

OF.net.register_action("shape","vision",function(asker,key)
return OF.theme.shape_for_room(asker,tostring(key))
end)

OF.net.register_action("music","music",function(asker,seq)
return OF.music.set_lobby_here(asker,seq)
end)

OF.net.register_action("musicvol","music",function(asker,percent)
return OF.music.set_volume_here(asker,tonumber(percent))
end)
OF.net.register_action("musicround","music",function(asker,policy)
return OF.music.set_rounds_here(asker,tostring(policy))
end)

OF.net.register_action("musicask","panel",function(asker,seq)
return OF.music.request_here(asker,seq)
end)

OF.net.register_action("harsh","rules",function(asker,key,step)
return OF.harsh.set_here(asker,tostring(key),tonumber(step))
end)
OF.net.register_action("harshclear","rules",function(asker)
return OF.harsh.clear_here(asker)
end)

OF.net.register_action(OF.harsh.REPORT_ACTION,"harsh_report",function(asker,key)
return OF.harsh.host_heard(key)
end)

OF.net.register_action("enemy","speedrun",function(asker,key,step)
return OF.enemies.set_here(asker,tostring(key),tonumber(step))
end)
OF.net.register_action("enemyclear","speedrun",function(asker)
return OF.enemies.clear_here(asker)
end)

if OF.filter~=nil and type(OF.filter.add_here)=="function"then
OF.net.register_action("filteradd","settings",function(_,word)
return OF.filter.add_here(tostring(word or""))
end)
OF.net.register_action("filterdel","settings",function(_,word)
return OF.filter.remove_here(tostring(word or""))
end)
OF.net.register_action("filterclear","settings",function()
return OF.filter.clear_here()
end)
end
end)

local shippedMissingParts=OF.missing_parts
local shippedHookErrors=OF.hook_errors

local partsRest=0
local function any_part_missing()
if partsRest>0 then
partsRest=partsRest-1
return false
end
for _,entry in ipairs(PART_NAMES)do
local table_=OF[entry.mod]
if type(table_)~="table"or table_[entry.fn]==nil then return true end
end
local modes=OF.gamemodes
local registry=type(modes)=="table"and modes.BY_KEY or nil
for _,key in ipairs(OF.EXPECTED_MODES)do
if registry==nil or registry[key]==nil then return true end
end
partsRest=29
return false
end

function OF.parts_walk_now()partsRest=0 end

local NOTHING={}

local function draw_missing()
local missing
if OF.missing_parts==shippedMissingParts and not any_part_missing()then
missing=NOTHING
else
missing=OF.missing_parts and OF.missing_parts()or{}
end
if#missing==0 and OF.hook_errors==shippedHookErrors
and type(OF.hookErrors)=="table"and next(OF.hookErrors)==nil then
return
end

if#missing==0 and OF.hookErrorAt~=nil and type(get_global_timer)=="function"
and get_global_timer()-OF.hookErrorAt>OF.HOOK_BANNER_FRAMES then
return
end
local thrown=OF.hook_errors and OF.hook_errors()or{}

if#missing==0 and#thrown>0 then
djui_hud_set_resolution(RESOLUTION_DJUI)

if OF.edgehud~=nil and type(OF.edgehud.on)=="function"and OF.edgehud.on()
and pcall(OF.edgehud.hook_banner,"oldfart's Lobby v"..tostring(OF.VERSION)
..": every file loaded, but "..#thrown.." hook(s) threw - /ofdiag names them",
OF.hook_banner_line(thrown[1].text))then
return
end
djui_hud_set_font(FONT_NORMAL)
local width=djui_hud_get_screen_width()
djui_hud_set_color(0,0,0,170)
djui_hud_render_rect(0,0,width,56)
djui_hud_set_color(255,90,90,255)
djui_hud_print_text("oldfart's Lobby v"..tostring(OF.VERSION)
..": every file loaded, but "..#thrown
.." hook(s) threw - /ofdiag names them",8,2,0.7)
djui_hud_set_color(230,230,230,255)
local said=OF.hook_banner_line(thrown[1].text)
djui_hud_print_text(string.sub(said,1,100),8,20,0.6)
if#said>100 then djui_hud_print_text(string.sub(said,101,200),8,36,0.6)end
return
end

if#missing==0 then return end

djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
local width=djui_hud_get_screen_width()

local head="oldfart's Lobby v"..tostring(OF.VERSION)..": "
..#missing.." file(s) did not load"
local lines={}
local line=""
for index,name in ipairs(missing)do
local piece=name..(index<#missing and","or"")
if#line+#piece+1>74 then
table.insert(lines,line)
line=piece
else
line=(line=="")and piece or(line.." "..piece)
end
end
if line~=""then table.insert(lines,line)end

local onDisk=OF.files_on_disk and OF.files_on_disk()or nil
if onDisk~=nil and OF.SHIPPED_FILES~=nil and onDisk<OF.SHIPPED_FILES then
table.insert(lines,"Only "..onDisk.." of "..OF.SHIPPED_FILES
.." files are in the folder - copy the whole oldfart folder again.")
elseif onDisk~=nil then
table.insert(lines,"All "..onDisk.." files are here but did not load"
.." - read the red script error above this.")
else
table.insert(lines,"Copy the whole oldfart folder over again - some files are missing.")
end

table.insert(lines,"Type /ofdiag for the full screen: every file, your rank, and what this build is missing.")

djui_hud_set_color(0,0,0,170)
djui_hud_render_rect(0,0,width,22+#lines*16)
djui_hud_set_color(255,90,90,255)
djui_hud_print_text(head,8,2,0.7)
djui_hud_set_color(230,230,230,255)
for index,text in ipairs(lines)do
djui_hud_print_text(text,8,4+index*16,0.6)
end
end

OF.diagOpen=OF.diagOpen or false

local function ask(tbl,name,...)
if type(tbl)~="table"then return nil end
local fn=tbl[name]
if type(fn)~="function"then return nil end
local ok,value=pcall(fn,...)
if not ok then return nil end
return value
end

local DIAG_MIN_COLUMNS=4

local DIAG_MIN_COLUMN_WIDTH=72

local DIAG_FULL_COLUMN=84
local DIAG_SCALE=0.42

local DIAG_LINE=14

local function yes_no(value)
if value==nil then return"?"end
return value and"yes"or"no"
end

local function diag_summary()
local lines={}
local function add(label,value)
table.insert(lines,{label=label,value=tostring(value)})
end

local onDisk=ask(OF,"files_on_disk")
local parts=ask(OF,"all_parts")or{}
local loaded=0
for _,part in ipairs(parts)do
if part.ok then loaded=loaded+1 end
end

add("build","v"..tostring(OF.VERSION))

if onDisk~=nil then
add("files in the folder",onDisk.." of "..tostring(OF.SHIPPED_FILES or"?"))

elseif not is_object(gActiveMods)then
add("files in the folder","cannot ask - this build has no gActiveMods")
else
local names,count={},0
for index=0,63 do
local mod=gActiveMods[index]
if is_object(mod)and type(mod.name)=="string"then
count=count+1
if#names<4 then
table.insert(names,mod.name.."("..tostring(mod.fileCount)..")")
end
end
end
add("files in the folder","not found among "..count.." mod(s): "
..table.concat(names," ")..(count>#names and" ..."or""))
end

add("parts that answered",loaded.." of "..#parts)

add("HUD frames drawn",tostring(OF.hudFrames or 0)
..((OF.hudFrames or 0)==0
and"  <- THE HUD HOOK NEVER FIRED"or""))

local hitches=ask(OF.unstick,"hitch_lines")or{}
local hitchCount=type(OF.unstick)=="table"and OF.unstick.hitchCount or 0
local slow="   slow frames: none over 0.1s"
if#hitches>0 then
slow="   slow frames: "..tostring(hitchCount)
.." over 0.1s, worst "..hitches[1]
end
add("update frames",tostring(OF.updateFrames or 0)..slow)

local mods,ours,names=0,0,{}
if is_object(gActiveMods)then
for index=0,63 do
local mod=gActiveMods[index]
if is_object(mod)and type(mod.name)=="string"then
mods=mods+1
if OF.is_own_name(mod.name)then
ours=ours+1
table.insert(names,mod.name)
end
end
end
end
add("mods loaded here",tostring(mods))
add("copies of this mod",tostring(ours)
..(ours>1 and("  <- TWO COPIES: "..table.concat(names," | "))or""))

add("namespace put back",tostring(OF.namespaceRestored or 0)
.."   values put back "..tostring(OF.coloursRestored or 0)
..((OF.namespaceRestored or 0)>0
and"  <- ANOTHER MOD IS REPLACING OF"or""))

local thrown=OF.hook_errors and OF.hook_errors()or{}
if#thrown==0 then

add("hooks that threw",
"none since load - /ofdiag watch measures time instead")
elseif OF.wireWatch then

local resting=OF.hook_quarantined and OF.hook_quarantined()or{}
add("hooks that threw",#thrown.." distinct, x"..thrown[1].count.." "
..thrown[1].text..(#resting>0 and("   "..#resting.." quarantined")or""))
else
add("hooks that threw",#thrown.." distinct")

local resting=OF.hook_quarantined and OF.hook_quarantined()or{}
if#resting>0 then
add("quarantined",#resting.." - "..resting[1])
end
for index,entry in ipairs(thrown)do
if index>4 then
add("","+"..(#thrown-4).." more")
break
end
add("  x"..entry.count,entry.text)
end
end

if OF.hook_slots~=nil then
local slots,subscribers=OF.hook_slots()
add("engine hook slots",slots.." of the lobby's 64 per type   ("
..subscribers.." of ours behind them)")
end

if OF.net~=nil and type(OF.net.heldLetGo)=="number"then

add("crash guards","held let go "..tostring(OF.net.heldLetGo).."   bodies kept "
..tostring(OF.net.bodiesKept or 0).."   camera settled "..tostring(OF.net.cameraSettled or 0))
end

if onDisk~=nil and OF.SHIPPED_FILES~=nil and onDisk<OF.SHIPPED_FILES then
add("verdict","THE FOLDER IS SHORT - copy it again")
elseif loaded<#parts then
add("verdict","ALL FILES PRESENT, SOME THREW - read the script error")
else
add("verdict","everything loaded")
end

local isHost=network_is_server~=nil and network_is_server()

local tidyClause=""
if type(OF.util)=="table"and type(OF.util.tidy_reading)=="function"then
local okTidy,tidied=pcall(OF.util.tidy_reading)
if okTidy and tidied~=nil then tidyClause="   save file tidied: "..tidied end
end
add("this machine",(isHost and"the host"or"a guest")..tidyClause)
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
add("name",np~=nil and tostring(np.name)or"?")
add("level / area",np~=nil
and(tostring(np.currLevelNum).." / "..tostring(np.currAreaIndex))
or"?")

local tier=ask(OF.perms,"my_tier")
add("rank",tostring(ask(OF.perms,"tier_label",tier)or"?")
.." ("..tostring(tier or"?")..")")
add("may open the mod menu",yes_no(ask(OF.perms,"can","panel")))
add("the mod menu needs",tostring(
ask(OF.perms,"tier_label",ask(OF.perms,"required","panel"))or"?"))
add("the mod menu's controls threw",
tostring(ask(OF.panel,"controller_failure")or"nothing"))

if not isHost then
add("shaking hands with the host",yes_no(ask(OF.pass,"settled")))
add("the pass is stale",yes_no(ask(OF.pass,"stale")))
end
add("held by a sentence",yes_no(
type(OF.jail)=="table"and OF.jail.active==true))
add("in rounds",yes_no(ask(OF.util,"can_play",0)))
add("language",tostring(ask(OF.lang,"current")or"english"))

if type(OF.music)=="table"and type(OF.music.slots_held)=="function"then
local okSlots,held=pcall(OF.music.slots_held)
local okPark,parked=pcall(OF.music.stream_parked)
add("music slots held",tostring(okSlots and held or"?")
.."   a recording waits for the star select: "
..yes_no(okPark and parked~=nil or nil))
end

if type(OF.tags)=="table"and type(OF.tags.answer_for)=="function"then
local said={}
for i=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if np~=nil and np.connected then
local ok,tag=pcall(OF.tags.answer_for,i)
if ok and tag~=nil and tag~=np.name then
said[#said+1]=tostring(np.name)..": "
..(tag==""and"(hidden)"or tostring(tag))
end
end
end

if#said>0 then add("tags over heads",table.concat(said,"   "))end
end

if type(OF.warp)=="table"and((OF.warp.landShaped or 0)>0
or(OF.warp.landWarpsRefused or 0)>0 or(OF.warp.seamsCarried or 0)>0)then
add("scaled world here",tostring(OF.warp.landShaped or 0).." shaped, "
..tostring(OF.warp.landWarpsRefused or 0).." seam(s) too long, "
..tostring(OF.warp.seamsCarried or 0).." carried")
end

local absent=type(OF.util)=="table"and OF.util.missing or nil
if type(absent)=="table"then
local names,count={},0
for name in pairs(absent)do
count=count+1
if#names<6 then table.insert(names,name)end
end
table.sort(names)
add("engine bindings missing",count==0 and"none"
or(count..": "..table.concat(names," ")
..(count>#names and" ..."or"")))
else
add("engine bindings missing","? (of_util did not load)")
end

local all=type(OF.store.load_all)=="function"
and select(2,pcall(OF.store.load_all))or nil
if type(all)=="table"then
local perms,ranks,other={},0,0
for key,_ in pairs(all)do
if string.sub(key,1,5)=="perm_"then
table.insert(perms,string.sub(key,6))
elseif string.sub(key,1,5)=="rank_"then
ranks=ranks+1
else
other=other+1
end
end
table.sort(perms)
add("stored permissions",#perms==0 and"none"
or(#perms..": "..table.concat(perms," ")))
add("stored ranks",tostring(ranks))
add("other stored keys",tostring(other))
else
add("stored permissions","cannot ask - no mod_storage_load_all")
end

local S=type(OF.store)=="table"and OF.store or{}
local FB=OF.fsb
local onFs=ask(S,"on_fs")
if onFs==nil then
add("store","? (of_store did not load)")
else
add("store",onFs and("the mod's files ("..tostring(S.loads or 0).." read so far"
..((tonumber(S.brokenFiles)or 0)>0 and(", "..S.brokenFiles.." unreadable and left alone")or"")..")")
or("the save file ("..tostring(S.why or"fallback")..")"))
end
add("archive saves",tostring(ask(FB,"summary")or"?"))
add("emergency copy",tostring(ask(S,"emergency_summary")or"?"))
local T=OF.terrain
local TN=type(T)=="table"and type(T._)=="table"and T._.net or nil
local K=type(TN)=="table"and TN.kept or nil
if type(K)=="table"and(tonumber(K.loads)or 0)>0 then
add("terraforming at the level load",string.format("%.0f event(s) laid in %.1f ms (last), %.0f load(s)",
tonumber(K.loadEvents)or 0,tonumber(K.loadMs)or 0,K.loads))
end
if(tonumber(S.fallbackRefused)or 0)>0 then
add("not back in the save file",tostring(S.fallbackRefused)
.." value(s) the save file refused (over 1024 characters or 4096 keys), last "
..tostring(S.fallbackRefusedKey))
end

return lines
end

local function diag_lobby()
local lines={}
local answers=type(OF.net)=="table"and OF.net.answers or nil

for index=0,15 do
local np=gNetworkPlayers~=nil and gNetworkPlayers[index]or nil
if is_object(np)and np.connected then
local globalIndex=np.globalIndex
local answer=type(answers)=="table"and answers[globalIndex]or nil
local name=tostring(np.name or("player "..tostring(globalIndex)))

if answer==nil then

table.insert(lines,{name=name,ok=index==0,
text=index==0 and"this machine"
or"no answer yet - run /ofdiag there"})
else
local faults={}
if answer.panel==false then table.insert(faults,"rank cannot open the mod menu")end
if answer.parts~=""then table.insert(faults,"files: "..answer.parts)end
if answer.bindings~=""then table.insert(faults,"missing: "..answer.bindings)end
if answer.version~=tostring(OF.VERSION)then
table.insert(faults,"on v"..answer.version)
end

if answer.controller~=nil and answer.controller~=""then
table.insert(faults,"controls threw: "..answer.controller)
end

if answer.drawing~=nil and answer.drawing~=""then
table.insert(faults,"drawing threw: "..answer.drawing)
end
table.insert(lines,{name=name,ok=#faults==0,
text=#faults==0 and("everything loaded (v"..answer.version..")")
or table.concat(faults,"; ")})
end
end
end
return lines
end

local function diag_watch()
local lines={}
local function add(label,value)
table.insert(lines,{label=label,value=value})
end

local rate=OF.wire_rate~=nil and OF.wire_rate()or nil
if rate~=nil then
local seconds=rate.seconds
local since=seconds~=nil
and string.format("%.0f frames over %.1fs",rate.frames,seconds)
or(rate.frames.." frames")
add("measuring since",since)

local perSecond=rate.sentPerSecond~=nil
and string.format("  %.1f/s",rate.sentPerSecond)or""
add("sync writes",rate.sent.." sent of "..rate.tried
.." tried"..perSecond
.."   worst frame "..rate.peakSent)
local packetsPerSecond=rate.postedPerSecond~=nil
and string.format("  %.1f/s",rate.postedPerSecond)or""
add("packets sent",tostring(rate.posted)..packetsPerSecond
.."   worst frame "..rate.peakPosted)

if rate.bytesPerSecond~=nil then
local acks=""
if rate.ackBytesPerSecond~=nil then
acks=string.format("   acks back %.0f B/s",rate.ackBytesPerSecond)
elseif rate.ackBytes~=nil then
acks="   acks back "..tostring(rate.ackBytes)
end
add("bytes up",string.format("%.0f B/s   %.0f in all",rate.bytesPerSecond,
rate.bytes or 0)..acks)
end
end
local heavy=OF.wire_heaviest~=nil and OF.wire_heaviest(5)or{}
if#heavy>0 then
local said={}
for _,entry in ipairs(heavy)do
table.insert(said,entry.name.." "..math.floor(entry.bytes/1024+0.5).."KB")
end
add("most bytes",table.concat(said,"   "))
end

local worst=OF.wireWorst or{}
if#worst==0 then
add("busiest frames","nothing on the wire yet")
else
for index,entry in ipairs(worst)do
if index>4 then break end
add(index==1 and"busiest frames"or"",
entry.sent.." writes + "..entry.posted.." packets"
..(entry.tried>entry.sent
and("  ("..entry.tried.." tried)")or"")
.."   "..(entry.label or"no moment named"))
end
end

local moments=OF.wire_moments~=nil and OF.wire_moments()or{}
if#moments==0 then
add("the named moments","none reached yet")
else
for index,entry in ipairs(moments)do
add(index==1 and"the named moments"or"",
entry.sent.." writes + "..entry.posted.." packets"
.."   worst of "..entry.times.."x "..entry.name)
end
end

local keys=OF.wire_keys~=nil and OF.wire_keys(3)or{}
if#keys>0 then
local said={}
for _,entry in ipairs(keys)do
table.insert(said,entry.name.." x"..entry.sent
..(entry.tried>entry.sent and("/"..entry.tried)or""))
end
add("busiest keys",table.concat(said,"   "))
end
local posts=OF.wire_packets~=nil and OF.wire_packets(3)or{}
if#posts>0 then
local said={}
for _,entry in ipairs(posts)do
table.insert(said,entry.name.." x"..entry.count)
end
add("busiest packets",table.concat(said,"   "))
end

if OF.wire_census~=nil then
local globals,rows,empty=OF.wire_census()
add("a joiner costs the host",(globals+rows)
.." packets in one frame   ("..globals.." lobby + "..rows
.." in rows, "..empty.." of them in rows nobody is sitting in)")
end

for _,line in ipairs(ask(OF.warp,"land_diag")or{})do
add(line.label,line.value)
end

local costs=OF.hook_costs~=nil and OF.hook_costs(6)or{}
if not OF.costWatch then
add("worst frame per hook","not measuring - /ofdiag watch turns it on")
elseif#costs==0 then
add("worst frame per hook","nothing measured yet")
else
for index,entry in ipairs(costs)do
add(index==1 and"worst frame per hook"or"",
string.format("%.2f ms   %s",entry.seconds*1000,entry.name))
end
end

return lines
end

local function draw_diagnostics()
if not OF.diagOpen then return end

djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
local width=djui_hud_get_screen_width()
local height=djui_hud_get_screen_height()

djui_hud_set_color(0,0,0,235)
djui_hud_render_rect(0,0,width,height)

djui_hud_set_color(255,220,80,255)
djui_hud_print_text("oldfart's Lobby - FULL DIAGNOSTIC - /ofdiag closes this",
10,6,0.6)

local row=math.max(9,math.min(14,math.floor(height/54)))
local valueX=math.max(120,width*0.18)

local y=26
for _,line in ipairs(diag_summary())do
djui_hud_set_color(150,150,160,255)
djui_hud_print_text(line.label,12,y,DIAG_SCALE)

if line.label=="verdict"then
djui_hud_set_color(255,200,80,255)
else
djui_hud_set_color(235,235,235,255)
end
djui_hud_print_text(line.value,valueX,y,DIAG_SCALE)
y=y+row
end

local lobby=diag_lobby()
if#lobby>0 then
y=y+8
djui_hud_set_color(255,220,80,255)
djui_hud_print_text("the lobby - one line per player, from their own machine",
10,y,0.5)
y=y+16
for _,line in ipairs(lobby)do
djui_hud_set_color(235,235,235,255)
djui_hud_print_text(line.name,12,y,DIAG_SCALE)
if line.ok then
djui_hud_set_color(120,200,120,255)
else
djui_hud_set_color(255,90,90,255)
end
djui_hud_print_text(line.text,valueX,y,DIAG_SCALE)
y=y+row
end
end

local page=nil
if OF.diagLook and OF.util.asks(OF.idle,"look_lines")then
page={"what every machine draws - /ofdiag look again puts the file grid back",
OF.idle.look_lines()}
elseif OF.diagNet and OF.util.asks(OF.idle,"net_lines")then
page={"the network - /ofdiag net again puts the file grid back",OF.idle.net_lines()}
end
if page~=nil then
y=y+8
djui_hud_set_color(255,220,80,255)
djui_hud_print_text(page[1],10,y,0.5)
y=y+18
for _,line in ipairs(page[2])do
djui_hud_set_color(150,150,160,255)
djui_hud_print_text(line.label,12,y,DIAG_SCALE)
djui_hud_set_color(235,235,235,255)
djui_hud_print_text(line.value,valueX,y,DIAG_SCALE)
y=y+row
end
return
end

if OF.wireWatch then
y=y+8
djui_hud_set_color(255,220,80,255)
djui_hud_print_text("what is spending the time - /ofdiag watch off puts the file grid back",
10,y,0.5)
y=y+18
for _,line in ipairs(diag_watch())do
djui_hud_set_color(150,150,160,255)
djui_hud_print_text(line.label,12,y,DIAG_SCALE)
djui_hud_set_color(235,235,235,255)
djui_hud_print_text(line.value,valueX,y,DIAG_SCALE)
y=y+row
end
return
end

y=y+8
djui_hud_set_color(255,220,80,255)
djui_hud_print_text("every part of the mod - of_<name>.lua, and the modes at the end",
10,y,0.5)
y=y+18

local parts=ask(OF,"all_parts")or{}

local space=height-y-24
local columns=DIAG_MIN_COLUMNS
local rows=math.max(1,math.ceil(#parts/columns))
while rows*row>space
and(width-24)/(columns+1)>=DIAG_MIN_COLUMN_WIDTH do
columns=columns+1
rows=math.max(1,math.ceil(#parts/columns))
end

local textK=1
if rows*row>space and rows>0 then
local tight=math.max(7,math.floor(space/rows))
if tight<row then
textK=tight/row
row=tight
end
end

while rows*row>space and columns<#parts do
columns=columns+1
rows=math.max(1,math.ceil(#parts/columns))
end
local columnWidth=(width-24)/columns

for index,part in ipairs(parts)do
local column=math.floor((index-1)/rows)
local line=(index-1)%rows
local x=12+column*columnWidth
local lineY=y+line*row

if part.ok then
djui_hud_set_color(120,200,120,255)
else
djui_hud_set_color(255,90,90,255)
end
djui_hud_print_text((part.ok and"+ "or"X ")
..part.name..(part.kind=="mode"and" *"or""),
x,lineY,DIAG_SCALE*math.min(1,columnWidth/DIAG_FULL_COLUMN)*textK)
end

local bottom=math.min(height-12-DIAG_LINE,y+rows*row+6)
djui_hud_set_color(150,150,160,255)
djui_hud_print_text("+ answered    X did not    * is a gamemode rather than a file",
12,bottom,0.45)
end

hook_chat_command("ofdiag","- the full diagnostic screen, on or off",function(rest)
local word=type(rest)=="string"and string.lower(rest)or""
word=string.match(word,"^%s*(%a*)")or""
if word=="swatch"then
local material=OF.forge~=nil and type(OF.forge.build_material)=="function"
and OF.forge.build_material()or nil
local entry=material~=nil and OF.util.asks(OF.spawner,"build_find")
and OF.spawner.build_find("blk"..material)or nil
local name=(entry~=nil and OF.util.asks(OF.forge,"picture_name"))
and OF.forge.picture_name(entry)or(entry~=nil and entry.swatch or nil)
local said="no block in hand"
if name~=nil then
local ok,info=pcall(get_texture_info,name)
if ok and info~=nil then
said=name..": "..tostring(info.width).." x "..tostring(info.height)
else
said=name..": nothing ("..tostring(info)..")"
end
end
OF.util.chat("swatch - "..said)
return true
end

if word=="look"then
OF.diagLook=not OF.diagLook
OF.diagOpen=OF.diagLook or OF.diagOpen
OF.util.chat(OF.diagLook
and"Look page open: every machine answers every 5s. /ofdiag look closes it."
or"Look page closed.")
return true
end

if word=="grav"then
local lines=OF.util.asks(OF.gravity,"diag_lines")and OF.gravity.diag_lines()
or{"No gravity on this build."}
for _,line in ipairs(lines)do OF.util.chat(line)end
return true
end

if word=="sync"then
OF.util.chat("Sync hooks not run: "..tostring(OF.syncReplaySkipped or 0)
.." replays, "..tostring(OF.syncFirstSightAdopted or 0)
.." first sights. Counters reset on a seat change: "
..tostring(OF.seqForgotten or 0)..".")
return true
end

if word=="perf"then
for _,line in ipairs(OF.scaler~=nil and OF.util.asks(OF.scaler,"perf_lines")
and OF.scaler.perf_lines()or{"No scaler on this build."})do
OF.util.chat(line)
end
if OF.util.asks(OF.spawner,"tempo_stats")then
OF.util.chat("Moving object speed: "..OF.spawner.tempo_stats()..".")
end
if not OF.wireWatch then
OF.watch_wire(true)
OF.util.chat("Packets: counting from now - ask again in a while.")
else
local rate=OF.wire_rate()
local secs=rate.seconds or 0
local kinds={}
for kind,n in pairs(OF.wirePosted)do kinds[#kinds+1]={kind,n}end
table.sort(kinds,function(x,y)return x[2]>y[2]end)
local parts={}
for i=1,math.min(6,#kinds)do
parts[#parts+1]=string.format("%s %.1f",kinds[i][1],secs>0 and kinds[i][2]/secs or 0)
end
OF.util.chat(string.format("Packets a second over %.0f s: %.1f (%s); sync writes %.1f.",secs,
rate.postedPerSecond or 0,#parts>0 and table.concat(parts,", ")or"none",
rate.sentPerSecond or 0))
OF.watch_wire(true)
end
return true
end

if word=="refused"then
local lines=OF.packet_refusals()
OF.util.chat("Packets routed "..tostring(OF.packets.routed)..", refused kinds "
..tostring(#lines)..(#lines==0 and"."or":"))
for i=1,math.min(12,#lines)do OF.util.chat(lines[i])end
return true
end

if word=="net"then
OF.diagNet=not OF.diagNet
OF.diagOpen=OF.diagNet or OF.diagOpen
OF.util.chat(OF.diagNet
and"Network page open. /ofdiag watch adds this mod's upload; /ofdiag net closes it."
or"Network page closed.")
return true
end

if word=="watch"or word=="off"then
local wanted=word=="watch"
if OF.watch_wire~=nil then OF.watch_wire(wanted)end
if OF.watch_cost~=nil then OF.watch_cost(wanted)end
OF.diagOpen=wanted or OF.diagOpen
OF.util.chat(wanted
and"Measuring. Play until it freezes, then read this screen."
or"Stopped measuring. /ofdiag watch starts again.")
return true
end

OF.diagOpen=not OF.diagOpen
OF.util.chat(OF.diagOpen
and"Full diagnostic open. /ofdiag closes it."
or"Full diagnostic closed.")
return true
end)

local function after_the_menu(paint)
if OF.util~=nil and type(OF.util.menu_has_screen)=="function"
and type(OF.util.above_menu)=="function"
and OF.util.menu_has_screen()
and OF.util.above_menu(paint)then
return
end
pcall(paint)
end

hook_event(HOOK_ON_HUD_RENDER,function()

OF.hudFrames=(OF.hudFrames or 0)+1

pcall(djui_hud_set_resolution,RESOLUTION_DJUI)
pcall(djui_hud_set_font,FONT_NORMAL)

pcall(keep_namespace)

after_the_menu(draw_missing)
after_the_menu(draw_diagnostics)

pcall(djui_hud_set_resolution,RESOLUTION_DJUI)
pcall(djui_hud_set_font,FONT_NORMAL)
end,{group="any"})
