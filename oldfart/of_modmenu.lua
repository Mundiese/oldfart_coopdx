OF=OF or{}
OF.modmenu=OF.modmenu or{}
OF.settings=OF.settings or{}
OF.VERSION=OF.VERSION or"?"
local G="set_"
local function J(key,default)
return OF.store.load_bool(G..key,default)
end
local function O(key,value)
OF.util.store_bool(G..key,value)
end
OF.settings.showBanner=J("showBanner",true)
OF.settings.announceJoins=J("announceJoins",true)
local ab,X,N=2,15,6
OF.modmenu.BANNER_MIN=ab
OF.modmenu.BANNER_MAX=X
OF.modmenu.BANNER_DEFAULT=N
function OF.modmenu.loaded_banner_seconds(aj)
aj=tonumber(aj)or N
if aj<ab then return N end
if aj>X then return X end
return aj
end
OF.settings.bannerSeconds=OF.modmenu.loaded_banner_seconds(
OF.store.load_integer(G.."bannerSeconds",N))
OF.settings.screenMessage=OF.store.load(G.."screenMessage","")
OF.settings.allowSaveEdits=J("allowSaveEdits",true)
OF.settings.teamColours=J("teamColours",true)
OF.settings.turboMask=OF.store.load_integer(G.."turboMask",0)
function OF.modmenu.loaded_turbo_rate(ah)
ah=tonumber(ah)
if ah==nil or ah<1 then return 4 end
if ah>8 then return 8 end
return math.floor(ah)
end
OF.settings.turboRate=OF.modmenu.loaded_turbo_rate(OF.store.load_integer(G.."turboRate",4))
OF.settings.forgeSense=OF.store.load_integer(G.."forgeSense",3)
OF.settings.forgeCamera=OF.store.load_integer(G.."forgeCamera",1)
OF.settings.forgeInvertPitch=J("forgeInvertPitch",false)
OF.settings.stopDeadWhileOpen=J("stopDeadWhileOpen",false)
OF.settings.markers=J("markers",true)
OF.settings.overheadTags=J("overheadTags",true)
OF.settings.markerLooks={}
if type(OF.markers)=="table"and type(OF.markers.looks)=="function"then
local ok,list=pcall(OF.markers.looks)
if ok and type(list)=="table"then
for _,aA in ipairs(list)do
OF.settings.markerLooks[aA.key]=
J("marker_"..aA.key,aA.default~=false)
end
end
end
function OF.settings.set_marker_look(key,value)
OF.settings.markerLooks[key]=value
O("marker_"..key,value)
end
OF.settings.showCredits=J("showCredits",true)
OF.settings.fanfares=J("fanfares",true)
OF.settings.steadyCamera=J("steadyCamera",false)
function OF.settings.set_markers(value)
OF.settings.markers=value
O("markers",value)
end
function OF.settings.set_overhead_tags(value)
OF.settings.overheadTags=value
O("overheadTags",value)
end
function OF.settings.set_fanfares(value)
OF.settings.fanfares=value
O("fanfares",value)
end
function OF.settings.set_steady_camera(value)
OF.settings.steadyCamera=value
O("steadyCamera",value)
end
function OF.settings.set_team_colours(value)
OF.settings.teamColours=value
O("teamColours",value)
end
OF.util=OF.util or{}
OF.util.missing=OF.util.missing or{}
OF.modmenu.element=OF.modmenu.element or{}
local function P(key,index)
if type(index)=="number"then OF.modmenu.element[key]=index end
end
local function R(aw,key,value)
local index=OF.modmenu.element[key]
if index==nil then return false end
local fn=_G[aw]
if type(fn)~="function"then
OF.util.missing[aw]=true
return false
end
return(pcall(fn,index,value))
end
function OF.settings.set_show_banner(value)
value=value and true or false
OF.settings.showBanner=value
O("showBanner",value)
R("update_mod_menu_element_checkbox","showBanner",value)
return true
end
function OF.settings.set_announce_joins(value)
value=value and true or false
OF.settings.announceJoins=value
O("announceJoins",value)
R("update_mod_menu_element_checkbox","announceJoins",value)
return true
end
function OF.settings.set_banner_seconds(value)
local seconds=math.floor(tonumber(value)or N)
if seconds<ab then seconds=ab end
if seconds>X then seconds=X end
OF.settings.bannerSeconds=seconds
OF.util.store_integer(G.."bannerSeconds",seconds)
R("update_mod_menu_element_slider","bannerSeconds",seconds)
return true
end
function OF.settings.reset_screen()
local S=OF.settings
local moved=false
local function ag(key,default,az)
if S[key]~=default then
if az~=nil then az(default)else
S[key]=default
O(key,default)
end
moved=true
end
end
ag("showBanner",true,S.set_show_banner)
ag("announceJoins",true,S.set_announce_joins)
if S.bannerSeconds~=N then
S.set_banner_seconds(N)
moved=true
end
ag("markers",true,S.set_markers)
ag("overheadTags",true,S.set_overhead_tags)
ag("showCredits",true)
ag("fanfares",true,S.set_fanfares)
ag("steadyCamera",false,S.set_steady_camera)
ag("forgeInvertPitch",false)
ag("stopDeadWhileOpen",false)
ag("allowSaveEdits",true,S.set_allow_save_edits)
if type(OF.markers)=="table"and type(OF.markers.looks)=="function"then
for _,aB in ipairs(OF.markers.looks())do
local default=aB.default~=false
if S.markerLooks[aB.key]~=default then
S.set_marker_look(aB.key,default)
moved=true
end
end
end
return moved
end
function OF.settings.set_allow_save_edits(value)
OF.settings.allowSaveEdits=value
O("allowSaveEdits",value)
end
OF.util=OF.util or{}
OF.util.missing=OF.util.missing or{}
local function U(label,mine)
if not OF.util.asks(OF.actionlog,"report")then return false end
return OF.actionlog.report(OF.lang.t("Pause menu")..": "
..OF.util.plain(tostring(label)),false,
mine==true and OF.actionlog.KIND_MINE or nil)
end
local function ad(name,...)
local fn=_G[name]
if type(fn)~="function"then
OF.util.missing[name]=true
return nil
end
local ok,index=pcall(fn,...)
if not ok then return nil end
return index
end
ad("hook_mod_menu_inputbox","Message",OF.settings.screenMessage,60,function(index,value)
OF.settings.screenMessage=value
OF.util.store(G.."screenMessage",value)
end)
ad("hook_mod_menu_button","Send message to everybody",function()
if not OF.util.allowed("message")then return end
local ax=OF.settings.screenMessage or""
if ax==""then
OF.notify.show("Type the text in the box above first.","bad",5)
return
end
U("Send message to everybody")
OF.net.announce(ax)
end)
ad("hook_mod_menu_button","Get me unstuck",function()
if not OF.util.asks(OF.unstick,"free")then
OF.notify.show("That part of the mod did not load.","bad",5)
return
end
U("Get me unstuck",true)
OF.util.report(OF.unstick.free())
end)
P("showBanner",ad("hook_mod_menu_checkbox","Welcome banner",
OF.settings.showBanner,function(index,value)
U("Welcome banner",true)
OF.settings.set_show_banner(value)
end))
P("announceJoins",ad("hook_mod_menu_checkbox","Announce joins and leaves",
OF.settings.announceJoins,function(index,value)
U("Announce joins and leaves",true)
OF.settings.set_announce_joins(value)
end))
P("bannerSeconds",ad("hook_mod_menu_slider","Banner seconds",
OF.settings.bannerSeconds,ab,X,function(index,value)
U("Banner seconds",true)
OF.settings.set_banner_seconds(value)
end))
local ai="Reset everything"
local av="Press again to confirm: reset everything"
local ap=150
local T=0
P("hostHold",ad("hook_mod_menu_checkbox","Freeze the lobby",
false,function(index,value)
U("Freeze the lobby")
if not OF.util.is_host()and OF.perms.is_cohost(0)then
OF.util.report(OF.net.cohost_does(OF.panel.BRAKE_ACTION,
value and"on"or"off"))
else
OF.util.report(OF.fresh.hold(value,0))
end
local aF=OF.fresh~=nil and type(OF.fresh.held_by_host)=="function"
and OF.fresh.held_by_host()and true or false
R("update_mod_menu_element_checkbox","hostHold",aF)
end))
local aa={}
local ak
P("freshStart",ad("hook_mod_menu_button",ai,
function()
if not ak("settings")then
OF.util.report(OF.fresh.run())
return
end
if T>0 then
T=0
aa.freshStart=nil
if OF.modmenu.name_the_rows~=nil then OF.modmenu.name_the_rows()end
U(ai)
OF.util.report(OF.fresh.run())
return
end
T=ap
R("update_mod_menu_element_name","freshStart",av)
OF.notify.show("Press it again to put the whole lobby back.","warn",5)
end))
local ao=" (host only)"
local aD={
{key="hostHold",name="Freeze the lobby",feature="jail"},
{key="freshStart",name=ai,feature="settings"},
}
ak=function(al)
if not OF.util.is_host()then
if al=="settings"then
return OF.perms~=nil and type(OF.perms.can)=="function"and OF.perms.can("settings")and true or false
end
return al=="jail"and OF.perms.is_cohost(0)
end
if OF.perms==nil or type(OF.perms.can)~="function"then return true end
return OF.perms.can(al)and true or false
end
local function ae()
local wrote=false
for _,entry in ipairs(aD)do
local am=ak(entry.feature)
local aC=entry.key=="freshStart"and T>0
if aa[entry.key]~=am and not aC
and#entry.name+#ao<64 then
aa[entry.key]=am
R("update_mod_menu_element_name",entry.key,
am and entry.name or(entry.name..ao))
wrote=true
end
end
return wrote
end
OF.modmenu.name_the_rows=ae
local aq=nil
local function aE()
ae()
if T>0 then
T=T-1
if T==0 then
aa.freshStart=nil
ae()
end
end
local ay=false
if OF.fresh~=nil and type(OF.fresh.held_by_host)=="function"then
ay=OF.fresh.held_by_host()and true or false
end
if ay~=aq then
aq=ay
R("update_mod_menu_element_checkbox","hostHold",ay)
end
end
hook_event(HOOK_UPDATE,aE)
