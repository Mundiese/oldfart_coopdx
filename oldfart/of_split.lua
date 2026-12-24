OF=OF or{}
OF.split=OF.split or{}
local split=OF.split
split.KEY="ofSplitGot"
local ap="split"
local ak=7
local function X()
local aw=get_current_save_file_num()if aw==nil or aw<1 then return 0 end
return aw-1
end
local on=false
function split.on()return on==true
end
function split.got(ai)
local row=gPlayerSyncTable[ai or 0]
local value=row~=nil and row[split.KEY]or nil
if type(value)~="number"or value<0 then return 0 end
return math.floor(value)end
function split.seed()return save_file_get_total_star_count(X(),COURSE_MIN-1,COURSE_MAX-1)end
function split.mine(aj)return split.seed()+split.got(aj)end
local counted={}
function split.forget_counted()counted={}end
local function ab(az)if OF.util.optional("obj_has_behavior_id",0,az,id_bhvBowserKey)~=0 then
return nil
end
local index=OF.util.star_act_index(az)if index==nil then return nil end
local here=gNetworkPlayers[0]
local N=here~=nil and here.currLevelNum or 0
if N==LEVEL_BOWSER_1 or N==LEVEL_BOWSER_2 or N==LEVEL_BOWSER_3 then
return nil
end
return tostring(N)..":"..tostring(index)end
local function P()return OF.groups==nil or type(OF.groups.free_here)~="function"or OF.groups.free_here()end
local function ag(m,aB)if not split.on()or not P()then return end
if m==nil or m.playerIndex~=0 then return end
split.count_star(ab(aB))end
function split.count_star(name)if not split.on()then return false end
if name==nil then return false end
if counted[name]then return false end
counted[name]=true
OF.util.publish_row(0,"ofSplitGot",split.got(0)+1)if OF.util.asks(OF.rules,"aim_star_gates")then OF.rules.aim_star_gates()end
return true
end
function split.bonus_got()
local n=0
for name in pairs(counted)do
if string.sub(name,1,6)=="bonus:"then n=n+1 end
end
return n
end
hook_event(HOOK_ON_INTERACT,function(m,aC,ad,aA)if ad~=INTERACT_STAR_OR_KEY then return end
if aA~=true then return end
ag(m,aC)end)
local G=nil
local function reading()
local index=X()
local ax={file=index,castle=save_file_get_star_flags(index,-1),total=save_file_get_total_star_count(index,COURSE_MIN-1,COURSE_MAX-1),courses={},}for al=COURSE_MIN,COURSE_MAX do
local R=al-1
ax.courses[R]=save_file_get_star_flags(index,R)end
return ax
end
local function T(now,was)
local ae,U=0,1
for _=1,ak do
if now%(U*2)>=U and was%(U*2)<U then
ae=ae+U
end
U=U*2
end
return ae
end
local function aa()if G==nil then return end
if not P()then return end
local index=G.file
if save_file_get_total_star_count(index,COURSE_MIN-1,COURSE_MAX-1)==G.total then
return
end
local put=false
for am=COURSE_MIN,COURSE_MAX do
local J=am-1
local ao=T(save_file_get_star_flags(index,J),G.courses[J]or 0)if ao>0 then
save_file_remove_star_flags(index,J,ao)put=true
end
end
local castle=T(save_file_get_star_flags(index,-1),G.castle or 0)if castle>0 then
save_file_remove_star_flags(index,-1,castle)put=true
end
if put then save_file_do_save(index,1)end
end
hook_event(HOOK_UPDATE,function()if not OF.util.is_host()then return end
aa()end,{group="FREE"})
function split.set_on(wanted)wanted=wanted==true
if wanted==on then return end
on=wanted
split.forget_counted()
OF.util.publish_row(0,"ofSplitGot",0)if on then
G=OF.util.is_host()and reading()or nil
else
G=nil
end
if OF.util.asks(OF.rules,"aim_star_gates")then OF.rules.aim_star_gates()end
end
local ah=0.75
split.tallyWidth=0
function split.tally_width()return split.tallyWidth or 0
end
local function O()if not OF.util.asks(OF.speedrun,"tally_width")then return false end
return OF.speedrun.tally_width()>0
end
local function ay()
local want=split.on()and P()and not O()
OF.util.hud_hide(HUD_DISPLAY_FLAG_STAR_COUNT,ap,want)if not want then
split.tallyWidth=0
return
end
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
local aq=OF.util.gold()
local av=nil
if OF.util.asks(OF.speedrun,"star_glyph")then
av=OF.speedrun.star_glyph()end
split.tallyWidth=OF.util.corner_counter(av,tostring(split.mine(0)),aq.r,aq.g,aq.b,0,ah)end
hook_event(HOOK_ON_HUD_RENDER,ay,{group="FREE"})
