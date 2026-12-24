OF=OF or{}
if OF.sounds==nil then OF.sounds={}end
OF.uisfx=OF.uisfx or{}
local uisfx=OF.uisfx
uisfx.NAMES={"move","slider_step","select","back","toggle_on","toggle_off","tab",
"open","close","arm","confirm","error","wheel_open","wheel_tick"}
uisfx.KNOWN={}
for _,name in ipairs(uisfx.NAMES)do uisfx.KNOWN[name]=true end
function uisfx.path(name)
return"sound/of_ui_"..name..".ogg"
end
uisfx.CLASSIC={
move="MOVE",slider_step="MOVE",select="PICK",back="BACK",
toggle_on="TICK",toggle_off="TICK",tab="TAB",open="OPEN",
close="CLOSE",arm="PICK",confirm="PICK",error="DENIED",
wheel_open="OPEN",wheel_tick="MOVE",
}
uisfx.MODE_KEY="ui_sounds"
uisfx.VOLUME_KEY="ui_sounds_volume"
uisfx.MODES={"new"}
uisfx.MODE_ALIASES={classic="new",off="new"}
uisfx.MODE_WORDS={new="The new ones"}
uisfx.DEFAULT_MODE="new"
uisfx.DEFAULT_VOLUME=100
uisfx.VOLUME_STEP=10
uisfx.mode=uisfx.DEFAULT_MODE
uisfx.volume=uisfx.DEFAULT_VOLUME
uisfx.handles={}
uisfx.last=nil
do
local function T(word)
for _,m in ipairs(uisfx.MODES)do if m==word then return true end end
return uisfx.MODE_ALIASES[word]~=nil
end
function uisfx.load_mode(aj,U)
local mode,volume=uisfx.DEFAULT_MODE,uisfx.DEFAULT_VOLUME
U=tonumber(U or"")
if U~=nil then volume=math.max(0,math.min(100,math.floor(U)))end
if aj=="off"then volume=0 end
return mode,volume
end
if OF.store.load~=nil then
uisfx.mode,uisfx.volume=uisfx.load_mode(OF.store.load(uisfx.MODE_KEY),OF.store.load(uisfx.VOLUME_KEY))
end
uisfx.known_mode=T
end
local function store(key,value)
if OF.util~=nil and type(OF.util.store)=="function"then OF.util.store(key,value)end
end
function uisfx.set_mode(word)
if not uisfx.known_mode(word)then return uisfx.mode end
if word=="off"then uisfx.set_volume(0)end
word=uisfx.MODE_ALIASES[word]or word
uisfx.mode=word
store(uisfx.MODE_KEY,word)
return word
end
function uisfx.set_volume(ag)
local wanted=math.floor((tonumber(ag)or uisfx.volume)/uisfx.VOLUME_STEP+0.5)*uisfx.VOLUME_STEP
uisfx.volume=math.max(0,math.min(100,wanted))
store(uisfx.VOLUME_KEY,tostring(uisfx.volume))
return uisfx.volume
end
uisfx.RETRY_FRAMES=300
uisfx.failedAt=uisfx.failedAt or{}
uisfx.asks=0
local function X(path)
if type(mod_file_exists)~="function"then return true end
local ao,there=pcall(mod_file_exists,path)
return not ao or there==true
end
local function aa(name)
uisfx.asks=uisfx.asks+1
local ad=uisfx.handles[name]
if ad then return ad end
if ad==false then
local at=uisfx.failedAt[name]or 0
if uisfx.asks-at<uisfx.RETRY_FRAMES then return nil end
uisfx.handles[name]=nil
end
if type(audio_sample_load)~="function"then return nil end
local path=uisfx.path(name)
local ak,J=false,nil
if X(path)then ak,J=pcall(audio_sample_load,path)end
if not ak or J==nil then
uisfx.handles[name]=false
uisfx.failedAt[name]=uisfx.asks
return nil
end
uisfx.handles[name]=J
return J
end
local function O()
local m=gMarioStates~=nil and gMarioStates[0]or nil
local area=m~=nil and m.area or nil
local camera=area~=nil and area.camera or nil
if camera~=nil and camera.pos~=nil then
return{x=camera.pos.x,y=camera.pos.y,z=camera.pos.z}
end
if gLakituState~=nil and gLakituState.pos~=nil then
return{x=gLakituState.pos.x,y=gLakituState.pos.y,z=gLakituState.pos.z}
end
if m~=nil and m.pos~=nil then return{x=m.pos.x,y=m.pos.y,z=m.pos.z}end
return{x=0,y=0,z=0}
end
local function P(name,R)
if R==false then return false end
local id=R
if id==nil then
local word=uisfx.CLASSIC[name]
id=word~=nil and OF.sounds[word]or nil
end
if id==nil or type(OF.sounds.play)~="function"then return false end
OF.sounds.play(id)
uisfx.last={name=name,classic=id}
return true
end
function uisfx.play(name,ah)
if not uisfx.KNOWN[name]then return false end
if uisfx.volume<=0 then return false end
local ab=aa(name)
if ab==nil or type(audio_sample_play)~="function"then
return P(name,ah)
end
if OF.util.asks(OF.sounds,"fresh")and not OF.sounds.fresh("ui:"..name)then
return false
end
audio_sample_play(ab,O(),uisfx.volume/100)
uisfx.last={name=name,volume=uisfx.volume/100}
return true
end
OF.sounds.ui=uisfx.play
function uisfx.press_word(row,ae)
if type(row)~="table"or row.action==nil and not ae then return"move"end
if row.confirming~=nil then return"confirm"end
if row.danger then return"arm"end
local panel=OF.panel
local text=type(row.text)=="string"and row.text or""
if OF.util~=nil and type(OF.util.plain)=="function"then text=OF.util.plain(text)end
local first,al=string.match(text,"^%s*%[(.)%]%s*%[(.)%]")
local box=first
if ae then box=al end
if box==nil and not ae then box=string.match(text,"^%s*%[(.)%]")end
local am=box~=nil
or(panel~=nil and type(panel.row_ticks)=="function"and panel.row_ticks(row)and not ae)
if not am then
if string.match(text,"^%s*<")then return"back"end
return"select"
end
if box=="X"or box=="x"then return"toggle_off"end
return"toggle_on"
end
function uisfx.press(row,ap,ai)
return uisfx.play(uisfx.press_word(row,ap),ai)
end
OF.sounds.ui_press=uisfx.press
function uisfx.rows(panel)
local rows={}
local G=panel.row(OF.lang.t("Menu sounds volume"),255,255,255,function()
local N=uisfx.volume-uisfx.VOLUME_STEP
if N<0 then N=100 end
uisfx.set_volume(N)
end)
G=panel.with_right(G,uisfx.volume.."%")
G=panel.with_slider(G,math.floor(uisfx.volume/uisfx.VOLUME_STEP+0.5),
100/uisfx.VOLUME_STEP,function(wanted)
uisfx.set_volume(wanted*uisfx.VOLUME_STEP)
end)
rows[#rows+1]=panel.with_help(G,
OF.lang.t("the new menu sounds only - the game's own slider still applies"))
return rows
end
