OF=OF or{}
OF.soundset=OF.soundset or{}
local G=OF.soundset
G.KEY_PREFIX="ofSs_"
local J={"0%","10%","20%","30%","40%","50%","60%","70%","80%","90%","100%"}G.LIST={{key="master",name="Overall",help="everything the game plays, together",setter="set_volume_master"},{key="music",name="Music",help="the level's music and the lobby's tracks",setter="set_volume_level"},{key="sfx",name="Effects",help="jumps, coins, hits and every other sound",setter="set_volume_sfx"},{key="voice",name="Voices and announcer",help="the mod's spoken lines and calls"},{key="ui",name="Menu and UI",help="the clicks of menus and wheels - the one menu sounds volume"},{key="env",name="Surroundings",help="wind, water and the level's own ambience",setter="set_volume_env"},}G.BY_KEY={}for _,s in ipairs(G.LIST)do G.BY_KEY[s.key]=s end
local N={}
local function O()return OF.util end
function G.index(key)
local s=G.BY_KEY[key]if s==nil then return 11 end
if key=="ui"then
local R=OF.uisfx
local v=R~=nil and tonumber(R.volume)or 100
return math.floor(v/10+0.5)+1
end
local i=N[key]if i==nil then
i=11
local u=O()if u~=nil and type(u.stored_integer)=="function"then
local ok,v=pcall(u.stored_integer,G.KEY_PREFIX..key,11)if ok and type(v)=="number"and J[v]~=nil then i=v end
end
N[key]=i
end
return i
end
function G.gain(key)return(G.index(key)-1)/10
end
function G.set_index(key,i)
local s=G.BY_KEY[key]if s==nil then return nil end
i=math.max(1,math.min(#J,math.floor(tonumber(i)or 11)))if key=="ui"then
local P=OF.uisfx
if P~=nil and type(P.set_volume)=="function"then P.set_volume((i-1)*10)end
return G.index(key)end
N[key]=i
local u=O()if u~=nil and type(u.store_integer)=="function"then pcall(u.store_integer,G.KEY_PREFIX..key,i)end
return i
end
function G.step(key,dir)
local i=((G.index(key)-1+(dir or 1))%#J)+1
return G.set_index(key,i)end
function G.forget()for _,s in ipairs(G.LIST)do
if s.key~="ui"then G.set_index(s.key,11)end
end
N={}return true
end
function G.reset_screen()
local moved=false
for _,s in ipairs(G.LIST)do
if G.index(s.key)~=11 then moved=true end
end
if not moved then return false end
local U=OF.uisfx
if U~=nil and type(U.set_volume)=="function"then U.set_volume(U.DEFAULT_VOLUME or 100)end
return G.forget()end
local written={}G.written=written
function G.frame()
local u=O()if u==nil then return false end
for _,s in ipairs(G.LIST)do
if s.setter~=nil then
local want=math.floor(G.gain(s.key)*127+0.5)if written[s.key]~=want and u.binding(s.setter)~=nil then
u.optional(s.setter,nil,want)written[s.key]=want
end
end
end
return true
end
G.BACKGROUND_REASON="In Coop DX's own Sound options"
function G.pause_rows()
local rows={}for _,s in ipairs(G.LIST)do
local key=s.key
rows[#rows+1]={name=s.name,kind="choice",options=J,index=G.index(key),step=function(dir)G.step(key,dir)end,key=key}end
rows[#rows+1]={name="Mute in the background",kind="choice",options={"see Coop DX"},index=1,step=function()end,reason=G.BACKGROUND_REASON,key="background"}return rows
end
function G.build_page(panel)
local rows={}table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Volumes")),
OF.lang.t("on top of Coop DX's own sliders - the pause screen's Sound settings")))for _,s in ipairs(G.LIST)do
local key=s.key
local at=G.index(key)
local r=panel.row(OF.lang.t(s.name),255,255,255,function()G.step(key,-1)end)r=panel.with_right(r,J[at])r=panel.with_slider(r,at-1,#J-1,function(wanted)G.set_index(key,wanted+1)end)r.key="soundset:"..key
table.insert(rows,panel.with_help(r,OF.lang.t(s.help)))end
table.insert(rows,panel.label_row(
OF.lang.t("Mute in the background is in Coop DX's own Sound options.")))table.insert(rows,panel.back_row())return rows
end
hook_event(HOOK_UPDATE,function()G.frame()end)hook_event(HOOK_ON_MODS_LOADED,function()
local panel=OF.panel
if panel~=nil and type(panel.PAGES)=="table"and panel.PAGES.soundset==nil then
panel.PAGES.soundset={title="Sound settings",tab="me",up="client",build=function()return G.build_page(panel)end}end
end)
function G.ready()return true end
