OF=OF or{}
OF.theme=OF.theme or{}
local theme=OF.theme
theme.ACCENT={r=255,g=255,b=0}
local bo=4.5
local function aR(c)
c=c/255
if c<=0.03928 then return c/12.92 end
return((c+0.055)/1.055)^2.4
end
local function aG(aS)
return 0.2126*aR(aS.r)+0.7152*aR(aS.g)
+0.0722*aR(aS.b)
end
function theme.contrast(bK,back)
local a,b=aG(bK),aG(back)
if a<b then a,b=b,a end
return(a+0.05)/(b+0.05)
end
theme.READABLE=bo
function theme.accent_rgb()
local a=theme.ACCENT
return a.r,a.g,a.b
end
local bL={
key="gold",name="Gold",
accent={r=255,g=255,b=0},
frame={r=255,g=255,b=0,a=215},
panel={r=13,g=11,b=18,a=238},
title={r=33,g=28,b=45},
}
function theme.active()
return bL
end
function theme.apply()
local r,g,b=theme.accent_rgb()
OF.GOLD.r,OF.GOLD.g,OF.GOLD.b=r,g,b
end
local ax=600
local aL=3
local aM=25
local R=math.pi*2
local ai=R/3
local function whole(v)
return math.floor(v+0.5)
end
function theme.wheel(t,a3,floor)
local a=(0.5+0.5*math.sin(t))^a3
local b=(0.5+0.5*math.sin(t+ai))^a3
local c=(0.5+0.5*math.sin(t+ai*2))^a3
local top=a
if b>top then top=b end
if c>top then top=c end
if top<=0 then top=1 end
local bp=255-floor
return whole(floor+bp*(a/top)),
whole(floor+bp*(b/top)),
whole(floor+bp*(c/top))
end
theme.HUE_AT={
yellow=1/12,
red=3/12,
magenta=5/12,
blue=7/12,
cyan=9/12,
green=11/12,
}
function theme.highlight()
local aT=theme.active().accent
return aT.r,aT.g,aT.b
end
theme.RAINBOW_FLOOR=aM
theme.RAINBOW_FRAMES=ax
theme.RAINBOW_DEPTH=aL
OF.settings=OF.settings or{}
hook_event(HOOK_ON_LEVEL_INIT,function()theme.apply()end)
theme.SHOW_FLOOR=90
theme.SHOWS={
{
key="off",name="Off",
blurb="the level keeps its own colours",
},
{
key="fever",name="Fever",
blurb="the world, the light and the shadow cycling through every colour",
turn=150,depth=3,floor=90,spread=1/2,
paints={world=true,light=true,shadow=true},
},
}
theme.SHOW_DEFAULT="off"
local ad="ofShow"
theme.SHOW_KEY=ad
function theme.round_hides(a4)
return not OF.groups.affects(a4)
end
local ao="theme_showoff"
OF.settings=OF.settings or{}
local P=(OF.store.load~=nil)
and OF.store.load(ao,"")or""
OF.settings.themeShowMine=nil
if P=="off"or P=="false"then
OF.settings.themeShowMine=false
elseif P=="on"then
OF.settings.themeShowMine=true
end
function theme.show_entry(key)
for _,entry in ipairs(theme.SHOWS)do
if entry.key==key then return entry end
end
return theme.SHOWS[1]
end
function theme.show_key()
local key=gGlobalSyncTable[ad]
if key==nil or key==""then return theme.SHOW_DEFAULT end
return key
end
function theme.show()
return theme.show_entry(theme.show_key())
end
function theme.show_mine()
local aU=OF.settings
if type(aU)~="table"then return nil end
local bq=aU.themeShowMine
if bq~=true and bq~=false then return nil end
return bq
end
function theme.ask_show(key,a5)
if not OF.perms.can("vision")then
return false,"Your rank cannot set the lobby's light show."
end
if theme.show_entry(key).key~=key then
return false,"No such light show."
end
if OF.util.is_host()then return theme.set_show(key,a5)end
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("show",key)
end
return false,"No host to ask yet - try again in a second."
end
function theme.show_for_room(aN,key)
if not OF.util.is_host()then
return false,"Only the host sets the lobby's light show."
end
if aN==nil then return false,"Who asked?"end
if OF.perms.tier(aN)<OF.perms.required("vision",aN)then
return false,"Your rank cannot do that."
end
return theme.set_show(tostring(key),aN)
end
function theme.set_show_mine(T)
if T~=true and T~=false then T=nil end
if T==(theme.show_key()~=theme.SHOW_DEFAULT)then T=nil end
OF.settings=OF.settings or{}
OF.settings.themeShowMine=T
OF.util.store(ao,
(T==true and"on")or(T==false and"off")or"")
return true
end
local function aH(entry,frame,offset)
local phase=((frame/entry.turn)+(offset or 0))%1
if entry.steps~=nil and entry.steps>0 then
phase=math.floor(phase*entry.steps)/entry.steps
end
if entry.pong then
local aq=phase*2
if aq>1 then aq=2-aq end
phase=aq
end
return((entry.from or 0)+(entry.span or 1)*phase)*R
end
theme.show_turn=aH
theme.TATUM_STEP=14360
theme.TATUMS_A_BEAT=48
theme.UPDATES_A_FRAME=8
theme.ENGINE_RATES={22050,24000,32000,44100,48000,88200,96000}
theme.BEAT={tickedAt=nil,song=nil,tatums=0,acc=nil,still=0,fresh=false,stale=nil,
beats=nil,bpm=nil,kind=nil,stream=nil,loops=0,lastPos=nil,
engineRate=nil,measure=nil}
function theme.beat_forget()
local rate=theme.BEAT~=nil and theme.BEAT.engineRate or nil
theme.BEAT={tickedAt=nil,song=nil,tatums=0,acc=nil,still=0,fresh=false,stale=nil,
beats=nil,bpm=nil,kind=nil,stream=nil,loops=0,lastPos=nil,
engineRate=rate,measure=nil}
end
function theme.beat_restart()
local B=theme.BEAT
B.stale=B.acc
B.tatums,B.acc,B.still,B.fresh=0,0,0,true
B.beats=0
end
function theme.tatums_between(before,after,bu)
if after==before then return 0 end
local step=theme.TATUM_STEP
if bu>=step then return theme.UPDATES_A_FRAME end
local n=math.floor((before+theme.UPDATES_A_FRAME*bu-after)/step+0.5)
if n<0 then return 0 end
if n>theme.UPDATES_A_FRAME then return theme.UPDATES_A_FRAME end
return n
end
local function ap(B)
local a6=tonumber(OF.util.optional("get_current_background_music",-1))or-1
if a6<0 or a6>=0xFFFF then
B.song,B.acc,B.kind=nil,nil,nil
return nil
end
local bw=tonumber(OF.util.optional("sequence_player_get_tempo",0,0))or 0
local aI=tonumber(OF.util.optional("sequence_player_get_tempo_acc",nil,0))
if aI==nil then return nil end
if B.song~=a6 or B.kind~="seq"then
if not B.fresh then B.tatums,B.acc,B.still=0,aI,0 end
B.song,B.kind=a6,"seq"
end
B.fresh=false
if B.acc==nil then B.acc=aI end
if B.stale~=nil then
if aI==B.stale and aI~=0 then aI=B.acc else B.stale=nil end
end
local n=theme.tatums_between(B.acc,aI,bw)
B.acc=aI
if n>0 then
B.tatums,B.still=B.tatums+n,0
elseif not OF.util.optional("is_game_paused",false)then
B.still=B.still+1
end
local bE=300*bw/theme.TATUM_STEP
if bE<30 or bE>320 or B.still>30 then return nil end
return B.tatums/theme.TATUMS_A_BEAT,bE
end
local function aY(B,bF,br,bM)
if B.engineRate~=nil then return B.engineRate end
local now=tonumber(OF.util.optional("clock_elapsed_f64",nil))
local M=B.measure
if now~=nil then
if M==nil or bF<M.from then
B.measure={since=now,from=bF}
elseif now-M.since>=1.5 then
local speed=(bF-M.from)/(now-M.since)/math.max(bM,0.01)
B.measure=nil
if speed>0 then
local bI=br/speed
for _,rate in ipairs(theme.ENGINE_RATES)do
if math.abs(bI-rate)<=rate*0.03 then B.engineRate=rate;return rate end
end
end
end
end
return 48000
end
local function ay(B,on)
local M=OF.music
local bi,file,bG=M.stream_clock()
local grid=file~=nil and M.STREAM_BEAT~=nil and M.STREAM_BEAT[file]or nil
if bi==nil or grid==nil then B.kind=nil;return nil end
local aZ=tonumber(OF.util.optional("audio_stream_get_position",nil,bi))
if aZ==nil then return nil end
local a7=(grid.rate or 44100)/aY(B,aZ,grid.rate or 44100,bG or 1)
local bx=M.STREAM_SECONDS~=nil and M.STREAM_SECONDS[file]or nil
if B.stream~=on or B.kind~="stream"then
B.stream,B.kind,B.loops,B.lastPos=on,"stream",0,nil
end
if B.lastPos~=nil and aZ<B.lastPos-a7 then
if bx~=nil and B.lastPos>=(bx-2)*a7 and aZ<=2*a7 then
B.loops=B.loops+1
else
B.loops=0
end
end
B.lastPos=aZ
local a8=(aZ/a7-grid.offset)*grid.bpm/60
if bx~=nil then a8=a8+B.loops*(math.ceil(bx*grid.bpm/60)+1)end
return a8,grid.bpm*(bG or 1)
end
function theme.beat_tick(frame)
local B=theme.BEAT
if frame==nil then frame=OF.util.optional("get_global_timer",0)or 0 end
if B.tickedAt==frame then return B.beats,B.bpm end
B.tickedAt=frame
local aO,bz=nil,nil
local M=OF.music
local on=OF.util.asks(M,"stream_on")and M.stream_on()or nil
if on~=nil then
if OF.util.asks(M,"stream_clock")then aO,bz=ay(B,on)end
else
B.stream=nil
aO,bz=ap(B)
end
B.beats,B.bpm=aO,bz
return aO,bz
end
function theme.music_beat(frame)
return theme.beat_tick(frame)
end
theme.COLOUR_FAST_BPM=150
function theme.colour_beat(frame)
local a9,bA=theme.music_beat(frame)
if a9==nil then return nil,nil end
if bA~=nil and bA>=theme.COLOUR_FAST_BPM then return a9/2,bA/2 end
return a9,bA
end
local bj={r=255,g=255,b=255}
local bk={r=255,g=255,b=255}
local ba={r=255,g=255,b=255}
local function bs(into,r,g,b)
into.r,into.g,into.b=r,g,b
return into
end
local function ak(entry,frame,bB,offset)
if bB==nil then return aH(entry,frame,offset)end
local n=entry.beatSteps or 6
return((math.floor(bB)/n+(offset or 0))%1)*R
end
local function av(entry,floor,bC,r,g,b)
if bC==nil then return r,g,b end
local u=bC%1
local keep=1-(entry.pulse or 0.4)*(1-(1-u)*(1-u))
return math.floor(floor+(r-floor)*keep+0.5),math.floor(floor+(g-floor)*keep+0.5),
math.floor(floor+(b-floor)*keep+0.5)
end
function theme.show_colours(frame)
local entry=theme.show_entry(theme.in_force(0,"show"))
if entry==nil or entry.turn==nil or entry.turn<=0 then return nil end
if frame==nil then
frame=OF.util.optional("get_global_timer",0)or 0
end
local bD=entry.depth or 2
local floor=entry.floor or theme.SHOW_FLOOR
local al=entry.paints or{}
local world,light,bl=nil,nil,nil
local aP=entry.music and theme.colour_beat(frame)or nil
if al.world or al.light then
local r,g,b=av(entry,floor,aP,theme.wheel(ak(entry,frame,aP,0),bD,floor))
if al.world then world=bs(bj,r,g,b)end
if al.light then light=bs(bk,r,g,b)end
end
if al.shadow then
local r,g,b=av(entry,floor,aP,theme.wheel(ak(entry,frame,aP,entry.spread or 0),bD,floor))
bl=bs(ba,r,g,b)
end
return world,light,bl
end
function theme.show_blocked_by()
if not OF.util.asks(OF.modifiers,"is_on")then return nil end
if OF.modifiers.is_on("shading")then return"The light and the shadow"end
return nil
end
local ae=false
function theme.show_held()
return ae
end
function theme.drive_show(frame)
local wants=OF.util.asks(OF.modifiers,"wear_lightshow")
if not wants then return false end
local world,light,aV=nil,nil,nil
if theme.show_blocked_by()==nil then
world,light,aV=theme.show_colours(frame)
end
if world==nil and light==nil and aV==nil then
if not ae then return false end
ae=false
OF.modifiers.wear_lightshow(nil,nil,nil)
return true
end
ae=true
OF.modifiers.wear_lightshow(world,light,aV)
return true
end
hook_event(HOOK_UPDATE,function()
theme.beat_tick()
theme.drive_show()
end)
function theme.set_show(key,ag)
if not OF.perms.can("vision")then
return false,"Your rank cannot set the lobby's light show."
end
if not OF.util.is_host()then
return false,"Only the host sets the lobby's light show."
end
if theme.show_entry(key).key~=key then
return false,"No light show called '"..tostring(key).."'."
end
OF.util.publish(ad,key)
local entry=theme.show_entry(key)
local function am()
if ag~=nil and OF.util.asks(OF.notify,"credit")then
OF.notify.credit(ag,
OF.lang.fill("light show: @",OF.lang.t(entry.name)))
end
OF.actionlog.by_hand(OF.util.presser(ag),
OF.lang.fill("set the light show: @",OF.lang.t(entry.name)))
end
if key==theme.SHOW_DEFAULT then
am()
return true
end
if#theme.SHOWS<=2 then
am()
return true
end
am()
return true
end
function theme.borrow_show(key)
if not OF.util.is_host()then return false end
if theme.show_entry(key).key~=key then return false end
if theme.show_key()==key then return false end
OF.util.publish(ad,key)
return true
end
function theme.next_show()
local now=theme.show_key()
for index,entry in ipairs(theme.SHOWS)do
if entry.key==now then
return theme.SHOWS[index%#theme.SHOWS+1].key
end
end
return theme.SHOWS[1].key
end
local U="ofShape"
theme.SHAPE_KEY=U
local bb=0.04
theme.SHAPES={
{
key="solid",name="Solid",
blurb="the way the game draws everybody",
x=1,y=1,z=1,
},
{
key="front",name="Paper, facing front",
blurb="whole from the front, an edge from the side",
x=1,y=1,z=bb,
},
{
key="side",name="Paper, side on",
blurb="whole from the side, an edge from the front",
x=bb,y=1,z=1,
},
{
key="pancake",name="Flattened",
blurb="stepped on, and stayed that way",
x=1.45,y=0.3,z=1.45,
},
{
key="tall",name="Stretched tall",
blurb="a head and a half taller, and narrower for it",
x=0.65,y=1.75,z=0.65,
},
{
key="wide",name="Wide",
blurb="twice the shoulders, none of the height",
x=1.7,y=0.95,z=1.7,
},
{
key="pin",name="Pin thin",
blurb="a third of the width, and a little stretched",
x=0.35,y=1.15,z=0.35,
},
}
theme.SHAPE_DEFAULT="solid"
theme.MEASURE_STEPS={bb,0.3,0.5,0.65,0.8,1,1.15,1.3,1.5,1.75,2}
theme.MEASURE_REST=6
theme.MEASURE_AXES={
{axis="y",name="Height",blurb="how tall everybody is drawn, feet to head"},
{axis="x",name="Width",blurb="how wide, shoulder to shoulder"},
{axis="z",name="Depth",blurb="how deep, front to back - paper at the bottom"},
}
function theme.measure_word(index)
local value=theme.MEASURE_STEPS[index]
if value==nil then return""end
if value<0.1 then return OF.lang.t("paper")end
return tostring(math.floor(value*100+0.5)).."%"
end
function theme.nearest_step(value)
value=tonumber(value)or 1
local best,bJ=theme.MEASURE_REST,math.huge
for index,step in ipairs(theme.MEASURE_STEPS)do
local d=math.abs(step-value)
if d<bJ then best,bJ=index,d end
end
return best
end
function theme.measured_key(x,y,z)
local rest=theme.MEASURE_REST
if x==rest and y==rest and z==rest then return theme.SHAPE_DEFAULT end
return string.format("m%.0f.%.0f.%.0f",x,y,z)
end
local aj={}
local function az(key)
if type(key)~="string"then return nil end
local bH=aj[key]
if bH~=nil then return bH end
local x,y,z=key:match("^m(%d+)%.(%d+)%.(%d+)$")
if x==nil then return nil end
x,y,z=tonumber(x),tonumber(y),tonumber(z)
local steps=theme.MEASURE_STEPS
if steps[x]==nil or steps[y]==nil or steps[z]==nil then return nil end
local entry={
key=key,
name="height "..theme.measure_word(y)..", width "
..theme.measure_word(x)..", depth "..theme.measure_word(z),
blurb="measured on the size sliders",
x=steps[x],y=steps[y],z=steps[z],
stops={x=x,y=y,z=z},
}
aj[key]=entry
return entry
end
function theme.shape_entry(key)
for _,entry in ipairs(theme.SHAPES)do
if entry.key==key then return entry end
end
local measured=az(key)
if measured~=nil then return measured end
return theme.SHAPES[1]
end
function theme.shape_stops(key)
local entry=theme.shape_entry(key)
if entry.stops~=nil then
return entry.stops.x,entry.stops.y,entry.stops.z
end
return theme.nearest_step(entry.x),theme.nearest_step(entry.y),
theme.nearest_step(entry.z)
end
function theme.with_axis(key,axis,index)
local x,y,z=theme.shape_stops(key)
if axis=="x"then x=index elseif axis=="y"then y=index else z=index end
return theme.measured_key(x,y,z)
end
function theme.shape_key()
local key=gGlobalSyncTable[U]
if key==nil or key==""then return theme.SHAPE_DEFAULT end
return key
end
function theme.shape()
return theme.shape_entry(theme.shape_key())
end
function theme.shape_room_on(key)
return key~=nil and theme.shape_key()==key
end
local J="ofMyShape"
theme.SHAPE_MINE_KEY=J
local N="theme_shape_mine"
local G=(OF.store.load~=nil)
and OF.store.load(N,"")or""
function theme.shape_mine(bd)
local row=gPlayerSyncTable[bd]
if row==nil then return nil end
local key=row[J]
if key==nil or key==""then return nil end
if theme.shape_entry(key).key~=key then return nil end
if key==theme.shape_key()then return nil end
return key
end
function theme.settled_shape(key)
if key==nil or key==""then return nil end
if theme.shape_entry(key).key~=key then return nil end
if key==theme.shape_key()then return nil end
return key
end
function theme.set_shape_mine(key)
local a_=theme.settled_shape(key)
OF.util.publish_row(0,J,a_ or"")
OF.util.store(N,a_ or"")
return true
end
function theme.forget_shape_mine()
OF.util.publish_row(0,J,"")
OF.util.store(N,"")
return true
end
function theme.anyone_chose()
if theme.show_mine()~=nil then return true end
for index=0,MAX_PLAYERS-1 do
local np=gNetworkPlayers[index]
if np~=nil and np.connected and theme.shape_mine(index)~=nil then
return true
end
end
return false
end
theme.PACKET_CLEAR="themeclear"
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)
if data==nil or data.ofp~=theme.PACKET_CLEAR then return end
if not OF.util.from_host(data)then return end
theme.forget_shape_mine()
theme.set_show_mine(nil)
end)
function theme.pin_round_screen()
local moved=0
if OF.util.asks(OF.markers,"on")and not OF.markers.on()then
OF.markers.set(true)
moved=moved+1
end
if OF.util.asks(OF.teams,"colours_on")and not OF.teams.colours_on()then
OF.teams.set_colours(true)
moved=moved+1
end
if OF.util.asks(OF.scoreboard,"is_on")and not OF.scoreboard.is_on()then
OF.scoreboard.set_on(true)
moved=moved+1
end
return moved
end
hook_event(HOOK_ON_MODS_LOADED,function()
theme.pin_round_screen()
end)
function theme.restore_shape()
if G==nil or G==""then return false end
if theme.shape_entry(G).key~=G then return false end
if not OF.util.is_host()and OF.util.asks(OF.hats,"lift_own_counter")then
OF.hats.lift_own_counter(J)
end
theme.set_shape_mine(G)
return true
end
hook_event(HOOK_ON_MODS_LOADED,function()
if OF.util.asks(OF.net,"on_fenced")then
OF.net.on_fenced("saved shape",theme.restore_shape)
return
end
theme.restore_shape()
end)
function theme.drawn_shape(bf)
local entry=theme.shape_entry(theme.in_force(bf or 0,"shape"))
return entry.x or 1,entry.y or 1,entry.z or 1
end
function theme.set_shape(key,ah)
if not OF.perms.can("vision")then
return false,"Your rank cannot set how the lobby is drawn."
end
if not OF.util.is_host()then
return false,"Only the host sets how the lobby is drawn."
end
if theme.shape_entry(key).key~=key then
return false,"Nobody is drawn as '"..tostring(key).."'."
end
OF.util.publish(U,key)
local entry=theme.shape_entry(key)
local function aJ()
if ah~=nil and OF.util.asks(OF.notify,"credit")then
OF.notify.credit(ah,
OF.lang.fill("everybody is drawn: @",OF.lang.t(entry.name)))
end
OF.actionlog.by_hand(OF.util.presser(ah),
OF.lang.fill("set how everybody is drawn: @",
OF.lang.t(entry.name)))
end
if key==theme.SHAPE_DEFAULT then
aJ()
return true
end
aJ()
return true
end
function theme.borrow_shape(key)
if not OF.util.is_host()then return false end
if theme.shape_entry(key).key~=key then return false end
if theme.shape_key()==key then return false end
OF.util.publish(U,key)
return true
end
function theme.ask_shape(key,bg)
if not OF.perms.can("vision")then
return false,"Your rank cannot set how the lobby is drawn."
end
if theme.shape_entry(key).key~=key then
return false,"Nobody is drawn as '"..tostring(key).."'."
end
if OF.util.is_host()then return theme.set_shape(key,bg)end
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does("shape",key)
end
return false,"No host to ask yet - try again in a second."
end
function theme.shape_for_room(aQ,key)
if not OF.util.is_host()then
return false,"Only the host sets how the lobby is drawn."
end
if aQ==nil then return false,"Who asked?"end
if OF.perms.tier(aQ)<OF.perms.required("vision",aQ)then
return false,"Your rank cannot do that."
end
return theme.set_shape(tostring(key),aQ)
end
function theme.next_shape()
local now=theme.shape_key()
for index,entry in ipairs(theme.SHAPES)do
if entry.key==now then
return theme.SHAPES[index%#theme.SHAPES+1].key
end
end
return theme.SHAPES[1].key
end
local function aA()
for _,entry in ipairs(theme.SHOWS)do
if entry.key~=theme.SHOW_DEFAULT then return entry.key end
end
return theme.SHOW_DEFAULT
end
function theme.mine_state(bh,what,key)
if what=="show"then
local bt=theme.show_mine()
if bt==nil then return nil end
if bt==(theme.show_key()~=theme.SHOW_DEFAULT)then return nil end
return bt
end
local choice=theme.shape_mine(bh)
if choice==nil then return nil end
if choice==key then return true end
if theme.shape_room_on(key)then return false end
return nil
end
function theme.in_force(aw,what)
if what=="show"then
local mine=theme.show_mine()
local room=theme.show_key()
if mine~=true and(mine==false or room==theme.SHOW_DEFAULT)then
return theme.SHOW_DEFAULT
end
if theme.round_hides()then return theme.SHOW_DEFAULT end
if OF.util.asks(OF.modifiers,"select_holds")and OF.modifiers.select_holds()then
return theme.SHOW_DEFAULT
end
if mine==true then
if room~=theme.SHOW_DEFAULT then return room end
return aA()
end
if mine==false then return theme.SHOW_DEFAULT end
return room
end
local shape=theme.shape_mine(aw)or theme.shape_key()
if shape==theme.SHAPE_DEFAULT then return shape end
if theme.round_hides(aw)then return theme.SHAPE_DEFAULT end
return shape
end
local O="vision"
local bn="costume_self"
function theme.build_page(panel)
local rows={}
table.insert(rows,panel.header_row("The menu itself"))
if OF.util.asks(OF.uisfx,"rows")then
for _,r in ipairs(OF.uisfx.rows(panel))do table.insert(rows,r)end
end
if OF.util.asks(OF.panel,"opacity_step")then
local solid=panel.row("   How solid the menu is: "
..OF.panel.opacity.."%",255,255,255,function()
local aB=OF.panel.opacity-25
if aB<OF.panel.OPACITY_LIMITS.min then aB=100 end
OF.util.report(OF.panel.set_opacity(aB))
end)
table.insert(rows,panel.with_help(
panel.with_slider(solid,OF.panel.opacity_step(),
OF.panel.opacity_steps(),function(wanted)
OF.util.report(OF.panel.set_opacity_step(wanted))
end),
"how much of the level shows through behind the menu - the rows and words stay solid"))
end
table.insert(rows,panel.back_row("client"))
return rows
end
function theme.reset_shape()
local ok,why=true,nil
if theme.shape_key()~=theme.SHAPE_DEFAULT and OF.perms.can("vision")then
ok,why=theme.ask_shape(theme.SHAPE_DEFAULT,0)
end
if theme.shape_mine(0)~=nil then theme.forget_shape_mine()end
if ok==false then return false,why end
return true
end
function theme.reset_show()
local ok,why=true,nil
if theme.show_key()~=theme.SHOW_DEFAULT and OF.perms.can(O)then
ok,why=theme.ask_show(theme.SHOW_DEFAULT,0)
end
if theme.mine_state(0,"show")~=nil then theme.set_show_mine(nil)end
if ok==false then return false,why end
return true
end
function theme.show_rows(panel)
local rows={}
local on=theme.show_key()~=theme.SHOW_DEFAULT
local mine=theme.mine_state(0,"show")
local r,g,b=255,255,255
if on then r,g,b=OF.util.gold().r,OF.util.gold().g,OF.util.gold().b end
local built=panel.two_box({
lobbyOn=on,
mineBox=panel.mine_shown(mine,on),
name=OF.lang.t("Disco light show"),
lobbyNeed=O,
mineNeed=bn,
r=r,g=g,b=b,
onLobby=function()
OF.util.report(theme.ask_show(theme.next_show(),0))
end,
onMine=function()
OF.util.report(theme.set_show_mine(
panel.next_mine(theme.mine_state(0,"show"),
theme.show_key()~=theme.SHOW_DEFAULT)))
panel.mark_dirty()
end,
})
table.insert(rows,panel.with_help(
panel.level_right(built,panel.mine_marked(mine),
panel.mine_marked(mine)and OF.lang.t("(yours)")or nil),
OF.lang.t("the light cycles through every colour, its shadows in the opposite one")))
local a0=theme.show_blocked_by()
if a0~=nil then
table.insert(rows,panel.label_row("   "..OF.lang.fill(
"Waiting for @ to let go.",OF.lang.t(a0))))
end
return rows
end
function theme.build_figure_page(panel)
local rows={}
if theme.round_hides()then
table.insert(rows,panel.label_row(
OF.lang.t("A round has these - the lobby's own come back after it.")))
end
table.insert(rows,panel.with_help(panel.header_row("Size and shape"),
"how tall, wide and deep everybody is drawn, Giant and Tiny, and Invisible"))
table.insert(rows,panel.label_row(
"Height, width and depth are a look only - Giant and Tiny change the hitbox."))
local X=#theme.MEASURE_STEPS
for _,axis in ipairs(theme.MEASURE_AXES)do
local which=axis.axis
local function a1(key)
local x,y,z=theme.shape_stops(key)
if which=="x"then return x elseif which=="y"then return y end
return z
end
local a2=theme.shape_key()
local aC=theme.shape_mine(0)
local aa=a1(a2)
local ab=aC~=nil and a1(aC)or nil
local aD=aa~=theme.MEASURE_REST
local mine=nil
if ab~=nil then
if ab~=theme.MEASURE_REST then mine=true
elseif aD then mine=false end
end
local function aW(index)
OF.util.report(theme.ask_shape(theme.with_axis(a2,which,index),0))
end
local function aX(index)
local from=theme.shape_mine(0)or theme.shape_key()
OF.util.report(theme.set_shape_mine(theme.with_axis(from,which,index)))
panel.mark_dirty()
end
local built=panel.two_box({
lobbyOn=aD,
mineBox=panel.mine_shown(mine,aD),
name=OF.lang.t(axis.name),
lobbyNeed=O,
mineNeed="powerup_self",
r=255,g=255,b=255,
onLobby=function()
local next=aa+1
if next>X then next=1 end
aW(next)
end,
onMine=function()
local at=ab or aa
if at>=X then
OF.util.report(theme.set_shape_mine(nil))
panel.mark_dirty()
return
end
aX(at+1)
end,
})
local aE=ab or aa
built=panel.level_right(built,true,
panel.two_box_level(theme.measure_word(aE),ab~=nil))
local aK=(aC==nil)and panel.may(O)
local need=aK and O or"powerup_self"
if panel.may(need)then
built=panel.with_slider(built,aE-1,X-1,
function(wanted)
if aK then aW(wanted+1)else aX(wanted+1)end
end)
else
built=panel.with_slider(built,aE-1,X-1,nil)
end
if ab~=nil and panel.lobby_marker~=nil then
built=panel.lobby_marker(built,aa-1,theme.measure_word(aa))
end
table.insert(rows,panel.with_help(built,axis.blurb))
end
if OF.util.asks(OF.cheats,"page_rows")then
for _,built in ipairs(OF.cheats.page_rows(panel,"shapes"))do
table.insert(rows,built)
end
end
if OF.util.asks(OF.rules,"look_rows")then
table.insert(rows,panel.with_help(
panel.header_row("The name over a head"),
"whether there is one, what colour it is, and what it carries"))
for _,built in ipairs(OF.rules.look_rows(panel))do
table.insert(rows,built)
end
end
if OF.util.asks(OF.modifiers,"build_rows")then
for _,built in ipairs(OF.modifiers.build_rows(panel,"shapes"))do
table.insert(rows,built)
end
end
table.insert(rows,panel.back_row())
return rows
end
theme.apply()
function theme.build_screen_page(panel)
local rows={}
for _,r in ipairs(theme.build_page(panel))do
local text=OF.util.plain(tostring(r.text or""))
if r.exit~=true and text~=OF.lang.t("Menu sounds volume")then table.insert(rows,r)end
end
table.insert(rows,panel.with_help(panel.header_row("The other players"),
"what goes over the other players' heads, and what a mark there shows"))
if OF.util.asks(OF.tags,"build_row")then
table.insert(rows,OF.tags.build_row(panel))
end
if OF.util.asks(OF.markers,"build_rows")then
for _,r in ipairs(OF.markers.build_rows(panel))do
table.insert(rows,r)
end
end
local aF=OF.logic~=nil and OF.logic.circuit or nil
if aF~=nil and type(aF.glasses_row)=="function"then
table.insert(rows,panel.with_help(panel.header_row("What the lobby built"),
"how a build works, drawn over the level"))
table.insert(rows,aF.glasses_row(panel))
end
table.insert(rows,panel.with_help(panel.header_row("Sound and notices"),
"the jingle a round starts and ends on, and whose hand was on a setting"))
if OF.util.asks(OF.music,"fanfares_on")then
table.insert(rows,panel.with_help(
panel.row(panel.tick(OF.music.fanfares_on(),
OF.lang.t("Fanfare when a round starts or is won")),
255,255,255,
function()OF.music.set_fanfares(not OF.music.fanfares_on())end),
OF.lang.t("a short jingle over your speakers - the lobby's track carries on")))
end
if OF.util.asks(OF.notify,"lines_on")then
table.insert(rows,panel.with_help(
panel.row(panel.tick(OF.notify.lines_on(),
OF.lang.t("Who did what, as a line in the corner")),
255,255,255,
function()OF.notify.set_lines_on(not OF.notify.lines_on())end),
OF.lang.t("the name of whoever changed the lobby or acted on a player, for a few seconds")))
end
if OF.util.asks(OF.celebrate,"presentation_rows")then
for _,r in ipairs(OF.celebrate.presentation_rows(panel))do
table.insert(rows,r)
end
end
if OF.util.asks(panel,"arrival_rows")then panel.arrival_rows(rows)end
table.insert(rows,panel.back_row())
return rows
end
if OF.panel~=nil and type(OF.panel.PAGES)=="table"then
OF.panel.PAGES.screen={
title="The menu, marks and notices",tab="me",up="client",
build=function()return theme.build_screen_page(OF.panel)end,
}
end
