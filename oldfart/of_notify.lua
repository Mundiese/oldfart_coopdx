OF=OF or{}
OF.notify=OF.notify or{}
local G=OF.notify
G.PACKET="note"
G.KINDS={
good={r=120,g=255,b=140,icon="+",sound=SOUND_MENU_MESSAGE_APPEAR},
info={r=255,g=255,b=255,icon="i",sound=SOUND_MENU_MESSAGE_APPEAR},
warn={r=255,g=200,b=90,icon="!",sound=SOUND_MENU_MESSAGE_APPEAR},
bad={r=255,g=100,b=100,icon="x",sound=SOUND_MENU_CAMERA_BUZZ},
star={r=255,g=215,b=90,icon="*",sound=SOUND_MENU_STAR_SOUND,
voice={"yahoo","yippee","herewego","okey"}},
crit={r=255,g=60,b=60,icon="!!",sound=SOUND_MENU_CAMERA_BUZZ,
voice={"doh","mamamia","gameover"}},
quiet={r=170,g=170,b=170,icon="-"},
}
local bQ=4
local aI=12
local aU=20
G.WIDTH_BUDGET=678
local ap=0.9
G.WIDTH_LINES=2
local function ae(text)
local bk=OF.util.plain(text)
local budget=G.WIDTH_BUDGET*(bk==text and G.WIDTH_LINES or 1)
if OF.util.drawn_width(text,ap)<=budget then
return text
end
if bk==text then
return OF.util.fit(text,ap,budget)
end
local most=#bk
while most>4 and OF.util.width(string.sub(bk,1,most),ap)
>budget do
most=most-1
end
return OF.util.shorten(text,most)
end
local function b6(text)
if type(OF.util.in_font_call)~="function"then return ae(text)end
return OF.util.in_font_call(FONT_NORMAL,ae,text)
end
local b7=1.6
local aJ=1/12
local cj,ck=2.5,10
function G.duration_for(cD,seconds)
if seconds~=nil then return seconds end
local letters=#OF.util.plain(tostring(cD or""))
return OF.util.clamp(b7+letters*aJ,
cj,ck)
end
G.toasts={}
G.hushed=0
function G.hush(on)
if on then
G.hushed=G.hushed+1
elseif G.hushed>0 then
G.hushed=G.hushed-1
end
return G.hushed>0
end
function G.hushes(kind)
if G.hushed<=0 then return false end
return kind~="bad"and kind~="crit"
end
G.startHushed=0
G.startSaid=0
function G.hush_start(on)
if on then
G.startHushed=G.startHushed+1
elseif G.startHushed>0 then
G.startHushed=G.startHushed-1
end
return G.startHushed>0
end
G.CARD_LINES={
["@ - @"]=true,
["@ had nothing picked - playing @, the first on its list."]=true,
["@ - swept clear for a fight"]=true,
["Taking you to the round"]=true,
}
function G.clear_for_card()
local bR=0
for index=#G.toasts,1,-1 do
local cq=G.toasts[index]
if cq.template~=nil and G.CARD_LINES[cq.template]then
table.remove(G.toasts,index)
bR=bR+1
end
end
G.cardSaid=G.cardSaid+bR
return bR
end
function G.start_hushes(kind,cE)
if G.startHushed>0 and kind~="bad"and kind~="crit"then return true end
return G.on_the_card(kind,cE)
end
G.cardSaid=0
function G.on_the_card(kind,bL)
if bL==nil or not G.CARD_LINES[bL]then return false end
if kind=="bad"or kind=="crit"then return false end
local modes=OF.gamemodes
if modes==nil or not OF.util.asks(modes,"state")or modes.COUNTDOWN==nil then return false end
if modes.state()~=modes.COUNTDOWN then return false end
return OF.util.asks(modes,"hears_round")and modes.hears_round()==true
end
G.FEED_KEEPS_TOAST={crit=true}
G.FEED_ROUND_ENDS={
["Round over: the menu is back for everybody"]=true,
["Race over: the menu is back for everybody"]=true,
["@ has won @ in a row"]=true,
["@ ends @"]=true,
["@'s run of @ is over"]=true,
}
G.FEED_TONES={
["You are now @"]="rank",
["@ is now @"]="rank",
["@ has run out - they are @ again."]="rank",
}
G.FEED_KIND_TONES={good="give",warn="lasting",bad="danger"}
G.feedNotices=true
function G.to_feed(cF,kind)
if G.feedNotices==false then return false end
if G.FEED_KEEPS_TOAST[kind]then return false end
if G.FEED_ROUND_ENDS[cF]then return true end
if G.line_held()then return false end
local modes=OF.gamemodes
if OF.util.asks(modes,"role")and(modes.role(0)or"")~=""then return false end
if G.feed_in_menu()then return true end
if OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()then
local ok,df=pcall(G.line_place,300,20)
if ok and df==nil then return false end
end
return true
end
G.ROUND_FEED_ICON={good="capture",bad="kill",warn="bomb",info="score",
rank="score",quiet="score"}
function G.round_feed(kind)
if G.FEED_KEEPS_TOAST[kind]then return false end
local modes=OF.gamemodes
if modes==nil or not OF.util.asks(modes,"state")then return false end
if modes.state()~=modes.ACTIVE and modes.state()~=modes.MOMENT then return false end
if not OF.util.asks(modes,"role")or(modes.role(0)or"")==""then return false end
if OF.groups.plays()==false then return false end
local c9=OF.hud
return c9~=nil and type(c9.feed_push)=="function"
end
function G.show(P,kind,seconds,value,b8)
if P==nil or P==""then return end
if OF.output_muted~=nil and OF.output_muted("start")then return end
kind=G.KINDS[kind]and kind or"info"
if G.hushes(kind)then return end
if G.start_hushes(kind,P)then
if G.startHushed>0 then
G.startSaid=G.startSaid+1
else
G.cardSaid=G.cardSaid+1
end
if kind~="quiet"and OF.util.asks(OF.chatlog,"add_notice")then
OF.chatlog.add_notice(OF.lang.fill(P,value,b8))
end
return
end
local entry=G.KINDS[kind]
local bS=G.to_feed(P,kind)
local ba=not bS and G.round_feed(kind)
local text=b6(OF.lang.fill(P,value,b8))
local duration=math.floor(G.duration_for(text,seconds)*30)
for _,ag in ipairs(G.toasts)do
if ag.message==text and ag.kind==kind then
ag.repeats=ag.repeats+1
ag.timer=0
if duration>ag.duration then ag.duration=duration end
if ag.feed then
local family=G.line_family(text)
local cJ=false
for _,line in ipairs(G.lines)do
if line.note and line.family==family then
line.what=OF.util.plain(OF.lang.fill("@  (x@)",text,ag.repeats))
line.born=G.clock-math.min(line.timer or 0,8)
line.cutCorner,line.cutBox=nil,nil
cJ=true
end
end
if not cJ then
G.line_note(text,nil,G.FEED_TONES[P]
or G.FEED_KIND_TONES[kind],
G.FEED_ROUND_ENDS[P]==true,kind=="quiet")
end
end
return
end
end
table.insert(G.toasts,{
message=text,
template=P,
kind=kind,
repeats=1,
timer=0,
duration=duration,
feed=bS or nil,
roundFeed=ba or nil,
})
if ba then
local dg=({good="good",bad="bad",warn="warn"})[kind]or"ink"
OF.hud.feed_push({left=text,leftColour=dg,
icon=G.ROUND_FEED_ICON[kind]or"score"})
end
if bS then
G.line_note(text,nil,G.FEED_TONES[P]
or G.FEED_KIND_TONES[kind],G.FEED_ROUND_ENDS[P]==true,
kind=="quiet")
end
if not bS and kind~="quiet"and OF.util.asks(OF.chatlog,"add_notice")then
OF.chatlog.add_notice(text)
end
while#G.toasts>bQ do
local cK=1
for index,cr in ipairs(G.toasts)do
if cr.feed or cr.roundFeed then cK=index break end
end
table.remove(G.toasts,cK)
end
OF.sounds.play(entry.sound)
local own=G.voiceNext
G.voiceNext=nil
if own~=nil and OF.util.asks(OF.sounds,"say")then
OF.sounds.say(own,nil,true)
return
end
if entry.voice~=nil and OF.util.asks(OF.sounds,"say_one_of")then
OF.sounds.say_one_of(entry.voice)
end
end
function G.send_to(aV,bM,kind,seconds,value,b9)
if not OF.util.is_host()then return false end
if aV==network_global_index_from_local(0)then
G.show(bM,kind,seconds,value,b9)
return true
end
local dq=OF.util.local_from_global(aV)
if dq==nil then return false end
OF.util.send_to_player(dq,{
ofp=G.PACKET,
msg=bM,
val=value,
val2=b9,
kind=kind or"info",
secs=seconds,
})
return true
end
G.CREDIT_KEY="ofWhoDid"
function G.credits_on()
return true
end
function G.credit(bT,what)
G.line_all(bT,what)
return true
end
function G.credit_named(bU,what)
G.line_all(bU,what)
return true
end
function G.credit_waiting()
return 0
end
function G.forget_credits()
G.lastCredited={}
return true
end
G.LINE_PACKET="aline"
G.LINE_ASK_PACKET="alineask"
G.LINE_SCALE=0.70
G.FEED_SECONDS=6
G.FEED_HOLD=30
G.LINES_MOST=6
G.lines={}
G.activity={}
G.clock=0
local ak=8
local ab=24
G.LINE_WHAT_BUDGET=360
G.LINE_NOTE_BUDGET=560
G.LINE_ROW=26
G.LINE_GAP=4
G.LINE_PAD=8
G.LINE_NAME_ROOM=150
G.LINE_GLIDE=0.35
G.LINE_STRIP={danger="bad",lasting="warn",rank="warn",give="good",go="good"}
G.LINE_KIND={danger="deny",lasting="warn",rank="warn",give="done",go="done",
undo="done"}
G.LINE_TONES={
danger={r=255,g=120,b=90},
lasting={r=255,g=205,b=70},
give={r=130,g=232,b=150},
rank={r=255,g=205,b=70},
go={r=130,g=232,b=150},
undo={r=185,g=160,b=255},
}
local aS={"^stopped ","^cancelled ","^cleared ",
"^called .+ off","^stood .+ down","^lifted every ","^took hold of "}
function G.line_tone(what,cL)
if G.LINE_TONES[cL]~=nil then return cL end
local text=string.lower(OF.util.plain(tostring(what or"")))
for _,cG in ipairs(aS)do
if string.find(text,cG)~=nil then return"danger"end
end
return nil
end
function G.line_held()
return OF.groups.sees_round(0)
end
function G.line_family(what)
local text=OF.util.plain(tostring(what or""))
local dh=string.match(text,"^(.-)%s+%-%s+.*$")
or string.match(text,"^(.-):%s.*$")
return string.lower(dh or text)
end
function G.marquee_frames(text,room)
local cM=OF.hud
if cM==nil or type(cM.measure)~="function"or type(room)~="number"then return 0 end
local ca=cM.measure(tostring(text or""),"rowSmall")-room
if ca<=0 then return 0 end
local panel=OF.panel
local c_=panel~=nil and panel.MARQUEE_PAUSE or 45
local speed=panel~=nil and panel.MARQUEE_SPEED or 1
return math.ceil(c_+ca/math.max(0.01,speed))+G.FEED_HOLD
end
G.menuRoom=nil
G.MENU_ROOM_GUESS=300
local function bH()
return G.FEED_SECONDS*30
end
local function cl(line)
local base=G.FEED_SECONDS*30
local room=G.menuRoom or G.MENU_ROOM_GUESS
local name=tostring(line.name or"")
if name~=""and OF.hud~=nil and type(OF.hud.measure)=="function"then
room=room-OF.hud.measure(OF.util.plain(name),"rowSmall")-6
end
local key=OF.util.plain(tostring(line.what or"")).."|"..room
if line.boxKey~=key then
line.boxKey=key
line.boxNeed=G.marquee_frames(OF.util.plain(tostring(line.what or"")),room)
end
if line.boxNeed<=0 then return base end
return math.max(base,ak+line.boxNeed+ab)
end
local function R(line)
return G.clock-(line.born or G.clock)
end
local function refresh(line)
line.born=G.clock-math.min(R(line),ak)
line.cutCorner,line.cutBox=nil,nil
end
local function am(line)
for _,list in ipairs({G.lines,G.activity})do
for index=#list,1,-1 do
if list[index]==line then table.remove(list,index)end
end
end
end
local function da(list,most,field)
local al=0
for _,line in ipairs(list)do
if line[field]==nil then al=al+1 end
end
for _,line in ipairs(list)do
if al<=most then break end
if line[field]==nil then
line[field]=ab
al=al-1
end
end
end
local function cm()
local cN=OF.hud
return cN~=nil and cN.MENU~=nil and cN.MENU.feedLines or 5
end
local function X(line)
am(line)
if line.born==nil then line.born=G.clock end
line.timer=R(line)
table.insert(G.lines,line)
table.insert(G.activity,line)
da(G.lines,G.LINES_MOST,"cutCorner")
da(G.activity,cm(),"cutBox")
end
G.post_line=X
local function bq(list,di,field,cb)
local before=0
local index=1
while index<=#list do
local line=list[index]
local left=di(line)-R(line)
if left<before then left=before end
if line[field]~=nil then
line[field]=line[field]-1
if line[field]<left then left=line[field]end
end
line[cb]=left
if left<=0 then
table.remove(list,index)
else
before=left
index=index+1
end
end
end
function G.feed_tick()
G.clock=G.clock+1
bq(G.lines,bH,"cutCorner","left")
bq(G.activity,cl,"cutBox","boxLeft")
for _,line in ipairs(G.lines)do line.timer=R(line)end
for _,line in ipairs(G.activity)do line.timer=R(line)end
end
function G.lines_on()
return OF.settings==nil or OF.settings.showCredits~=false
end
function G.set_lines_on(value)
if OF.settings==nil then return false end
OF.settings.showCredits=value==true
if OF.util.asks(OF.util,"store_bool")then
OF.util.store_bool("set_showCredits",value==true)
end
if value~=true then G.lines,G.activity={},{}end
return true
end
function G.line_add(aq,name,what,bV,round,target,aA)
if what==nil or what==""then return false end
if OF.output_muted~=nil and OF.output_muted("start")then return false end
if not G.lines_on()then return false end
if G.line_held()and round~=true then return false end
what=OF.util.plain(tostring(what))
local family=G.line_family(what)
for index=#G.lines,1,-1 do
local line=G.lines[index]
if line.note and line.family==family then am(line)end
end
if aq==network_global_index_from_local(0)then
for index=#G.activity,1,-1 do
local line=G.activity[index]
if line.mine and R(line)<90 then am(line)end
end
end
bV=G.line_tone(what,bV)
for _,line in ipairs(G.lines)do
if line.actor==aq and line.family==family
and line.target==target then
line.what,line.tone=what,bV
refresh(line)
X(line)
return true
end
end
local T=nil
if target~=nil then
local dr=OF.util.local_from_global(target)
local c0=dr~=nil and gNetworkPlayers[dr]or nil
T=(c0~=nil and c0.name~=nil and c0.name~="")and c0.name
or(aA~=nil and aA~=""and tostring(aA)or nil)
end
X({
actor=aq,name=name,what=what,tone=bV,
family=family,round=round==true or nil,
target=T~=nil and target or nil,targetName=T,
})
if OF.util.asks(OF.chatlog,"add_notice")then
OF.chatlog.add_notice(OF.util.plain(tostring(name or""))..": "..what
..(T~=nil and(" - "..OF.util.plain(T))or""))
end
return true
end
function G.line_note(what,cc,dj,round,cn)
if what==nil or what==""then return false end
if OF.output_muted~=nil and OF.output_muted("start")then return false end
if G.line_held()and round~=true then return false end
what=tostring(what)
local family=G.line_family(cc~=nil and cc or what)
for _,line in ipairs(G.lines)do
if line.family==family then
if line.note and OF.util.plain(line.what)==OF.util.plain(what)then
refresh(line)
return true
end
return false
end
end
X({
note=true,name="",what=what,family=family,
tone=G.line_tone(what,dj),round=round==true or nil,
})
if cn~=true and OF.util.asks(OF.chatlog,"add_notice")then
OF.chatlog.add_notice(OF.util.plain(what))
end
return true
end
function G.line_mine(text,kind,cd)
if text==nil or text==""then return false end
if OF.output_muted~=nil and OF.output_muted("start")then return false end
if not G.lines_on()then return false end
if G.line_held()then return false end
local me=network_global_index_from_local(0)
for _,line in ipairs(G.activity)do
if line.actor==me and not line.mine and R(line)<90 then return false end
end
text=tostring(text)
local family=G.line_family(text)
for _,line in ipairs(G.activity)do
if line.mine and line.family==family then
line.what,line.kind,line.colour=text,kind,cd
refresh(line)
X(line)
return line
end
end
local dt=gNetworkPlayers[0]
local line={mine=true,actor=me,name=dt~=nil and tostring(dt.name or"")or"",
what=text,kind=kind,colour=cd,family=family}
X(line)
return line
end
G.lastCredited={}
function G.line_all(aB,what,cO,round,target)
if not OF.util.is_host()then return false end
if what==nil or what==""then return false end
local np=aB~=nil and gNetworkPlayers[aB]or nil
if np==nil or not np.connected then return false end
local actor=np.globalIndex
if actor==nil then actor=network_global_index_from_local(aB)end
local aC=nil
if target~=nil then
if target==actor then return false end
local db=OF.util.local_from_global(target)
local dc=db~=nil and gNetworkPlayers[db]or nil
if dc==nil then
target=nil
else
aC=OF.util.plain(tostring(dc.name or""))
end
end
G.lastCredited[actor]=get_global_timer and get_global_timer()or 0
OF.util.tell_all({
ofp=G.LINE_PACKET,
from=network_global_index_from_local(0),
who=actor,
n=OF.util.plain(tostring(np.name or"")),
w=OF.util.plain(tostring(what)),
t=cO,
rd=round==true or nil,
tg=target,
tn=aC,
})
G.line_add(actor,np.name,what,cO,round,target,aC)
return true
end
G.DEEDS={
jail={"@ jailed @","danger"},
free={"@ freed @","give"},
ban={"@ banned @","danger"},
mute={"@ muted @","danger"},
unmute={"@ unmuted @","give"},
warn={"@ warned @","lasting"},
}
G.deedBy=nil
function G.acting(bW,fn,...)
local was=G.deedBy
G.deedBy=bW
local out=table.pack(pcall(fn,...))
G.deedBy=was
if not out[1]then error(out[2],0)end
return table.unpack(out,2,out.n)
end
function G.deed_take()
local actor=G.deedBy
G.deedBy=nil
return actor
end
local function bb(name)
return"\\#fff\\"..tostring(name or"?")
end
function G.deed_text(dl,ce,bX)
local cP=G.DEEDS[dl]
if cP==nil then return nil end
return OF.lang.fill(OF.lang.t(cP[1]),bb(ce),bb(bX))
end
function G.deed_said(ah,cQ,aW)
G.deedBy=ah
if ah==nil or G.DEEDS[cQ]==nil then return false end
if not OF.util.is_host()then return false end
local actor,target=gNetworkPlayers[ah],gNetworkPlayers[aW]
if actor==nil or target==nil then return false end
local aX=network_global_index_from_local(ah)
G.lastCredited[aX]=get_global_timer and get_global_timer()or 0
local cf={
ofp=G.LINE_PACKET,
from=network_global_index_from_local(0),
dv=cQ,
who=aX,
n=OF.util.plain(tostring(actor.name or"")),
at=network_global_index_from_local(aW),
an=OF.util.plain(tostring(target.name or"")),
}
OF.util.tell_all(cf)
G.deed_line(cf)
return true
end
function G.deed_line(data)
local cR=G.DEEDS[data.dv]
if cR==nil then return false end
local function named(cg,fallback)
local du=tonumber(cg)~=nil and OF.util.local_from_global(tonumber(cg))or nil
local c1=du~=nil and gNetworkPlayers[du]or nil
if c1~=nil and c1.name~=nil and c1.name~=""then return c1.name end
return tostring(fallback or"?")
end
return G.line_note(G.deed_text(data.dv,named(data.who,data.n),
named(data.at,data.an)),nil,cR[2],true)
end
G.LINE_FEATURES={
ranks=true,jail=true,mute=true,ban=true,powerup_other=true,
costume_other=true,possess_other=true,save_edit=true,
settings=true,permissions=true,
}
G.PERSONAL_FEATURES={
vote=true,spray=true,chat=true,teleport_self=true,
waypoint_use=true,waypoint_save=true,spectate=true,
doorway_own=true,corpse_find=true,harsh_report=true,
}
function G.personal_feature(aP)
if type(aP)~="string"or aP==""then return false end
if string.match(aP,"_self$")~=nil then return true end
return G.PERSONAL_FEATURES[aP]==true
end
function G.line_feature(aw)
if type(aw)~="string"or aw==""then return false end
if G.personal_feature(aw)then return false end
if G.LINE_FEATURES[aw]then return true end
local bY=OF.perms
return bY~=nil and type(bY.DEFAULTS)=="table"
and bY.DEFAULTS[aw]~=nil
end
local bi=30
G.ASK_MOST=80
local function ax(N,bN,what,dm,target)
if not G.line_feature(bN)then return false end
if not OF.util.asks(OF.perms,"tier")then return false end
if OF.perms.tier(N)<OF.perms.required(bN,N)then
return false
end
if not OF.util.is_host_player(N)then
if OF.perms.tier(N)<OF.perms.required("chat",N)then return false end
what=OF.util.cut_coloured(tostring(what or""),G.ASK_MOST)
if what==""then return false end
if OF.util.asks(OF.lobbytalk,"may_say")
and not OF.lobbytalk.may_say(N,what)then
return false
end
end
if target~=nil and target~=network_global_index_from_local(N)then
local dn=OF.util.local_from_global(target)
if dn==nil then return false end
if OF.util.asks(OF.util,"may_act_on")
and not OF.util.may_act_on(N,dn)then
return false
end
if OF.groups.plays(dn)then
return false
end
end
local dv=gNetworkPlayers[N]
local actor=dv~=nil and dv.globalIndex or nil
local now=get_global_timer and get_global_timer()or 0
local br=actor~=nil and G.lastCredited[actor]or nil
if br~=nil and now-br<=bi then
return false
end
return G.line_all(N,what,dm,nil,target)
end
function G.line_ask(aQ,what,cS,target)
if aQ==nil or what==nil or what==""then return false end
if OF.util.is_host()then
return ax(0,aQ,what,cS,target)
end
if not G.line_feature(aQ)then return false end
return OF.util.send_to_host({ofp=G.LINE_ASK_PACKET,f=aQ,
w=OF.util.plain(tostring(what)),t=cS,at=target})
end
local function bI(c2,data)
ax(c2,tostring(data.f),tostring(data.w or""),
G.LINE_TONES[data.t]~=nil and data.t or nil,
tonumber(data.at))
end
local function a7(data)
if data.dv~=nil then
G.deed_line(data)
return
end
local actor=tonumber(data.who)
local name=data.n
local li=actor~=nil and OF.util.local_from_global(actor)or nil
if li~=nil and gNetworkPlayers[li]~=nil and gNetworkPlayers[li].name~=nil then
name=gNetworkPlayers[li].name
end
G.line_add(actor,name,data.w,
G.LINE_TONES[data.t]~=nil and data.t or nil,data.rd==true,
tonumber(data.tg),data.tn~=nil and tostring(data.tn)or nil)
end
function G.line_place(ai,bJ)
local aa=djui_hud_get_screen_width()
local aK=djui_hud_get_screen_height()
local ay=16
local bottom=math.floor(aK*196/240)
local map=OF.edgeend~=nil and type(OF.edgeend.map_rect)=="function"and OF.edgeend.map_rect()or nil
if map~=nil and OF.util.asks(OF.onlook,"map_box")then
map=OF.onlook.map_box(aa,aK)or map
end
if map~=nil and map.x+map.w>aa-ay-ai and map.y<bottom then
bottom=math.floor(map.y-8)
end
local top=bottom-bJ
local card=OF.bingo~=nil and type(OF.bingo.corner_rect)=="function"and OF.bingo.corner_rect()or nil
local ch=OF.forge~=nil and type(OF.forge.card_rect)=="function"and OF.forge.card_rect()or nil
local function bs(r,left)
if r==nil then return true end
local c3=left+ai
return c3<=r.x or left>=r.x+r.w or bottom<=r.y or top>=r.y+r.h
end
local function aF(left)
return bs(card,left)and bs(ch,left)
end
local function aG(left)
if not OF.util.menu_has_screen()then return true end
if not OF.util.asks(OF.panel,"geometry")then return true end
local ok,px,py,pw,ph=pcall(OF.panel.geometry)
if not ok or px==nil then return true end
local c4=left+ai
return c4<=px or left>=px+pw or bottom<=py or top>=py+ph
end
local bd=aa-ay-ai
if aG(bd)and aF(bd)then return"right",aa-ay,bottom end
if aG(ay)and aF(ay)then return"left",ay,bottom end
return nil
end
local function aD(line,left)
local cT=math.min(1,R(line)/ak)
local cH=math.min(1,math.max(0,(left or 0)/ab))
return math.floor(255*math.min(cT,cH))
end
G.line_alpha=aD
function G.feed_in_menu()
local panel=OF.panel
return panel~=nil and type(panel.is_open)=="function"and panel.is_open()==true
end
local function bt(line,dd)
local name=tostring(line.name or"")
if line.note and type(line.what)=="string"then
local cU=OF.util.say_buttons(line.what)
if cU~=line.what then line={name=line.name,note=true,what=cU}end
end
local budget=line.note and G.LINE_NOTE_BUDGET or G.LINE_WHAT_BUDGET
if line.note and OF.util.plain(line.what)~=line.what
and dd.measure(line.what,"rowSmall")<=budget then
return line.what,true
end
return dd.fit((name==""and""or": ")..OF.util.plain(line.what),"rowSmall",budget),false
end
function G.feed_entries(bf)
if type(bf)=="number"then G.menuRoom=bf end
local out={}
for index=#G.activity,1,-1 do
local line=G.activity[index]
out[#out+1]={
kind=line.kind or G.LINE_KIND[line.tone or""]or"done",
who=tostring(line.name or""),colour=line.colour,
text=OF.util.plain(tostring(line.what or"")),
age=R(line),life=aD(line,line.boxLeft)/255,
line=line,
}
end
return out
end
local function bu()
if OF.util==nil or type(OF.util.line_height)~="function"then return end
G.feed_tick()
if#G.lines==0 then return end
if G.line_held()then
local modes=OF.gamemodes
local c5=OF.util.asks(modes,"state")
and(modes.state()==modes.COUNTDOWN or modes.state()==modes.ACTIVE)
for index=#G.lines,1,-1 do
local line=G.lines[index]
if not(line.round==true and not c5)then am(line)end
end
if#G.lines==0 then return end
end
if G.feed_in_menu()then return end
local aL=OF.hud
if aL==nil or type(aL.plate)~="function"then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local bZ,de,pad,strip=G.LINE_ROW,G.LINE_GAP,G.LINE_PAD,3
local built,bw={},0
for _,line in ipairs(G.lines)do
local name=tostring(line.name or"")
local cs,co=bt(line,aL)
local b_=OF.util.plain(cs)
local ct=name~=""and math.min(G.LINE_NAME_ROOM,
(aL.measure(OF.util.plain(name),"rowSmall")))or 0
local cV=(aL.measure(b_,"rowSmall"))
local target=line.targetName
local a8=(target~=nil and target~="")
and(math.min(G.LINE_NAME_ROOM,(aL.measure(OF.util.plain(target),"rowSmall")))+pad)or 0
local width=math.floor(strip+pad+ct+cV+a8+pad+0.5)
if width>bw then bw=width end
table.insert(built,{line=line,name=name,words=cs,coloured=co,
nameW=ct,width=width,target=a8>0 and target or nil,
targetW=a8})
end
local aY=#built*bZ+(#built-1)*de
local cW,edge,bottom=G.line_place(bw,aY)
if cW==nil then return end
local top=bottom-aY
for i,ad in ipairs(built)do
local line=ad.line
local a=aD(line,line.left)
local want=top+(i-1)*(bZ+de)
if line.y==nil or math.abs(line.y-want)<0.5 then line.y=want
else line.y=line.y+(want-line.y)*G.LINE_GLIDE end
local y=math.floor(line.y+0.5)
local left=cW=="right"and(edge-ad.width)or edge
aL.plate(left,y,ad.width,bZ,{alpha=a/255,tint="gold",
strip=G.LINE_STRIP[line.tone or""]or"gold"})
local c6=y+bZ/2
local x=left+strip+pad
if ad.name~=""then
aL.name_mid(ad.name,x,c6,"rowSmall","ink",a,"left",
G.LINE_NAME_ROOM,{key="line-name"..tostring(line.actor)})
x=x+ad.nameW
end
if ad.coloured then
aL.name_mid(ad.words,x,c6,"rowSmall","ink2",a,"left")
else
aL.text_mid(ad.words,x,c6,"rowSmall","ink2",a,"left")
end
if ad.target~=nil then
aL.name_mid(ad.target,left+ad.width-pad,c6,"rowSmall","ink",a,"right",
G.LINE_NAME_ROOM,{key="line-target"..tostring(line.target)})
end
end
end
function G.send_all(bO,kind,seconds,value,ci,bg)
if not OF.util.is_host()then return 0 end
if G.hushes(G.KINDS[kind]and kind or"info")then return 0 end
OF.util.tell_all({
ofp=G.PACKET,
from=network_global_index_from_local(0),
msg=bO,
val=value,
val2=ci,
kind=kind or"info",
secs=seconds,
lob=bg==true or nil,
})
if bg==true and G.line_held()then return 1 end
G.show(bO,kind,seconds,value,ci)
return 1
end
hook_on_sync_table_change(gGlobalSyncTable,G.CREDIT_KEY,0,function()
if OF.util.asks(OF.guard,"repair")then OF.guard.repair(G.CREDIT_KEY)end
end)
local function aT(data)
if data~=nil and data.ofp==G.LINE_ASK_PACKET then
local cu=OF.util.asked_by(data)
if cu~=nil then bI(cu,data)end
return
end
if data~=nil and data.ofp==G.LINE_PACKET then
if OF.util.from_host_effect(data)then a7(data)end
return
end
if data==nil or data.ofp~=G.PACKET then return end
if not OF.util.from_host_effect(data)then return end
if data.lob==true and G.line_held()then return end
G.show(data.msg,data.kind,data.secs,data.val,data.val2)
end
local bj=512
local measured,U={},0
local a2,aH=nil,nil
local function bh(text,scale)
local bP=djui_hud_get_font
local bx=OF.util
if bP==nil or type(text)~="string"or type(scale)~="number"
or scale~=scale then
return bx.width(text,scale)
end
local bz=bP()
if bz==nil or bz~=bz then return bx.width(text,scale)end
if djui_hud_measure_text~=a2 or bx.width~=aH
or U>bj then
measured,U={},0
a2,aH=djui_hud_measure_text,bx.width
end
local az=measured[bz]
if az==nil then
az={whole={}}
measured[bz]=az
end
local shelf=az
if math.type(scale)=="integer"then shelf=az.whole end
local aM=shelf[scale]
if aM==nil then
aM={}
shelf[scale]=aM
end
local a3=aM[text]
if a3==nil then
a3=bx.width(text,scale)
aM[text]=a3
U=U+1
end
return a3
end
local bA=setmetatable({},{__mode="k"})
local function bB(cv)
local b0=bA[cv]
if b0==nil then
b0={}
bA[cv]=b0
end
return b0
end
local function cp(cw,b1,b2)
if type(cw)~="table"then return b1.."  "..b2 end
local a0=bB(cw)
if a0.line==nil or a0.icon~=b1 or a0.body~=b2 then
a0.icon,a0.body,a0.line=b1,b2,b1.."  "..b2
end
return a0.line
end
local function bC(cx,b3)
local aj=OF.util.colour_runs
if type(cx)~="table"then
return aj(b3,{r=220,g=220,b=220})
end
local a1=bB(cx)
if a1.runs==nil or a1.runsFrom~=b3 or a1.runsBy~=aj then
a1.runsFrom,a1.runsBy=b3,aj
a1.runs=aj(b3,{r=220,g=220,b=220})
end
return a1.runs
end
G.TOAST_STRIP={good="good",warn="warn",bad="bad",crit="bad",
star="good",info="gold",quiet="gold",rank="warn"}
function G.themed()
local cy=OF.hud
return cy~=nil and type(cy.plate)=="function"and type(cy.name_mid)=="function"
and type(cy.measure)=="function"
end
local function aN(av)
local cz=OF.hud
local a=av.alpha
local c7=av.toast
local c8=OF.util.plain(av.body)
local pad,strip=10,3
local w=math.floor(strip+pad+(cz.measure(c8,"row")or 0)+pad+0.5)
local aZ=djui_hud_get_screen_width()
local left=math.floor((aZ-w)*0.5+(av.x-(aZ-(av.boxWidth-24))*0.5))
local top,h=av.top,av.rowHeight
local cX=G.TOAST_STRIP[c7.kind]or"gold"
cz.plate(left,top,w,h,{alpha=a/255,tint="gold",strip=cX})
cz.name_mid(av.body,left+strip+pad,top+h/2,"row","ink",a,"left")
local bD=math.floor(w*av.leftFraction)
if bD>0 then cz.rect(left,top+h-2,bD,2,cX,170*(a/255))end
av.themed={left=left,width=w}
end
local function a4(aO)
local cA=aO.toast
local runs=bC(cA,aO.body)
OF.edgehud.toast(OF.util.plain(aO.body),cA.kind,aO.left+aO.boxWidth/2,aO.top,
aO.alpha/255,aO.leftFraction,runs)
end
local function bK(O)
if O.cut and OF.edgehud~=nil then return a4(O)end
if G.themed()then return aN(O)end
local kind=O.kind
local bl=O.alpha
OF.util.plate(O.left,O.top,O.boxWidth,O.rowHeight,
{alpha=bl,edge=kind})
OF.util.text(kind.icon,O.x,O.textY,O.scale,
kind.r,kind.g,kind.b,bl)
OF.util.draw_segments(
bC(O.toast,O.body),
O.x+bh(kind.icon.."  ",O.scale),
O.textY,O.scale,bl)
local bE=math.floor(O.boxWidth*O.leftFraction)
if bE>0 then
OF.util.rect(O.left,O.top+O.rowHeight-2,bE,2,
kind.r,kind.g,kind.b,math.floor(170*(bl/255)))
end
end
local function a5(dp)
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
for _,b4 in ipairs(dp)do
if b4.face~=nil then djui_hud_set_font(b4.face)end
bK(b4)
if b4.face~=nil then djui_hud_set_font(FONT_NORMAL)end
end
end
local function cY()
pcall(bu)
if#G.toasts==0 then return end
if OF.util==nil or type(OF.util.line_height)~="function"then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
local a_=djui_hud_get_screen_width()
local scale=0.9
local aE=OF.util.line_height(scale)
local ao=aE+12
local bn=OF.util.asks(OF.edgehud,"on")and OF.edgehud.on()
if bn then ao=math.floor(OF.edgehud.TOAST.h*OF.edge.unit()+0.5)end
local drawn=false
for _,cB in ipairs(G.toasts)do
if not cB.feed and not cB.roundFeed then drawn=true break end
end
if not drawn then
local index=1
while index<=#G.toasts do
local bo=G.toasts[index]
bo.timer=bo.timer+1
if bo.timer>bo.duration then
table.remove(G.toasts,index)
else
index=index+1
end
end
return
end
local y=OF.util.hud_claim(aE,6)
local bF={}
local index=1
while index<=#G.toasts do
local J=G.toasts[index]
J.timer=J.timer+1
if J.timer>J.duration then
table.remove(G.toasts,index)
elseif J.feed or J.roundFeed then
index=index+1
else
local kind=G.KINDS[J.kind]or G.KINDS.info
local bp=255
if J.timer>J.duration-aU then
bp=math.floor(255*((J.duration-J.timer)/aU))
end
bp=OF.util.clamp(bp,0,255)
local b5=0
if J.timer<aI then
b5=(1-J.timer/aI)*60
end
local a9=OF.util.say_buttons(J.message)
if(J.repeats or 1)>1 then
a9=OF.lang.fill("@  (x@)",a9,J.repeats)
end
local text=cp(J,kind.icon,a9)
local face=OF.util.round_screen~=nil and OF.util.round_screen()
and OF.util.title_face(text)or nil
local at=face~=nil and OF.util.hud_scale(face,scale)or scale
if face~=nil then djui_hud_set_font(face)end
local width=bh(text,at)
if face~=nil then djui_hud_set_font(FONT_NORMAL)end
local x=(a_-width)*0.5+b5
local cI=OF.hud~=nil and type(OF.hud.banner_rect)=="function"and OF.hud.banner_rect()or nil
if cI~=nil and y<cI.y+cI.h+4 and y+ao>cI.y-4 then
local cC=cI.y+cI.h+6
OF.util.hud_push(cC-y)
y=cC
end
local floor=OF.hud~=nil and type(OF.hud.floor_now)=="function"and OF.hud.floor_now()or nil
local a6=ao
if bn then
local _,dA=OF.edgehud.toast_size(OF.util.plain(a9),OF.edge.unit())
a6=math.floor(dA+0.5)
end
local cZ=floor~=nil and y+a6>floor
if cZ then J.timer=J.timer-1 end
if cZ then
index=index+1
goto nextToast
end
local left,bG=x-12,width+24
if bn then
local dw=OF.edgehud.toast_size(OF.util.plain(a9),OF.edge.unit())
left,bG=math.floor(a_*0.5+b5-dw/2+0.5),dw
end
table.insert(bF,{
cut=bn,
toast=J,
kind=kind,
body=a9,
alpha=bp,
scale=at,
face=face,
x=x,
textY=y+(ao-aE)*0.5,
left=left,
top=y,
boxWidth=bG,
rowHeight=a6,
leftFraction=OF.util.clamp(
1-(J.timer/math.max(1,J.duration)),0,1),
})
y=y+a6+5
OF.util.hud_push(a6+5)
index=index+1
end
::nextToast::
end
local aR=G.lastRects
if aR==nil then
aR={}
G.lastRects=aR
end
for k=#aR,1,-1 do aR[k]=nil end
for k,row in ipairs(bF)do
aR[k]={x=row.left,y=row.top,w=row.boxWidth,h=row.rowHeight}
end
if#bF==0 then return end
if type(OF.util.menu_has_screen)=="function"and OF.util.menu_has_screen()
and type(OF.util.above_menu)=="function"
and OF.util.above_menu(function()a5(bF)end)then
return
end
a5(bF)
end
hook_event(HOOK_ON_PACKET_RECEIVE,aT)
hook_event(HOOK_ON_HUD_RENDER,cY,{group="any"})
