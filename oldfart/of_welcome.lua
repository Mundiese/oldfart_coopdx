OF=OF or{}
OF.welcome=OF.welcome or{}
local G=OF.welcome
G.banner=nil
G.ready=false
G.readyTimer=0
local a5=0.6
function G.round_on()
if G.something_on()then return true end
if OF.groups.busy()then return true end
if OF.util.asks(OF.bingo,"running")and OF.bingo.running()then return true end
return false
end
function G.show_banner(a6,a7,force)
if not OF.settings.showBanner and not force then return end
if not force and G.round_on()then return end
local skip=G.banner~=nil
local duration=math.floor(OF.settings.bannerSeconds*30)
G.banner={
segments=a6,
subtitle=a7,
timer=skip and G.intro_frames(duration)or 0,
skipIntro=skip,
duration=duration,
greeting=force~=true,
}
end
local aO="welcome_line"
local al="ofWelcome"
G.LINE_MAX=120
G.DRAW_MAX=110
G.DEFAULT_LINE=
"Welcome {player.name} and welcome to {host.name}'s lobby!"
local J=OF.store.load(aO,"")
function G.custom_line()
local a1=gGlobalSyncTable
local a8=a1~=nil and a1[al]or nil
if type(a8)=="string"and a8~=""then return a8 end
if OF.util.is_host()and J~=""then return J end
return OF.lang.t(G.DEFAULT_LINE)
end
G.HOLES={
{name="player.name",what="whoever the greeting is about"},
{name="host.name",what="whoever is hosting"},
}
function G.hole_list()
local out={}
for _,bU in ipairs(G.HOLES)do
table.insert(out,"{"..bU.name.."}")
end
return table.concat(out," ")
end
function G.say_unknown_hole(unknown)
if unknown==nil or unknown==""then return end
if not OF.util.asks(OF.notify,"show")then return end
OF.notify.show("@ is not a placeholder - this mod fills @","warn",6,
unknown,G.hole_list())
end
function G.names(aV)
local np=gNetworkPlayers[aV or 0]
local who=(np~=nil and np.name~=nil and np.name~="")
and OF.util.plain(np.name)or OF.lang.t("Player")
local aP=OF.lang.t("the host")
local aG=network_local_index_from_global(0)
local ax=aG~=nil and gNetworkPlayers[aG]or nil
if ax~=nil and ax.name~=nil and ax.name~=""then
aP=OF.util.plain(ax.name)
end
return who,aP
end
function G.expand(template,who,a9)
local pieces,unknown,bs=G.split(template,who,a9)
local out={}
for _,piece in ipairs(pieces)do out[#out+1]=piece.say end
local aa=table.concat(out)
if bs then
aa=string.gsub(aa,"  +"," ")
aa=string.gsub(aa,"^%s+","")
aa=string.gsub(aa,"%s+$","")
end
return aa,unknown
end
function G.split(template,who,aw)
if type(template)~="string"or template==""then return{},nil end
local named={["player.name"]=who,["host.name"]=aw}
local ae={}
if who~=nil then ae[#ae+1]=who end
if aw~=nil then ae[#ae+1]=aw end
local bB={"player.name","host.name"}
local out,taken,unknown,aD={},0,nil,false
local index,length=1,#template
local function aE(text)
if text==""then return end
out[#out+1]={say=text}
end
while index<=length do
local found=string.find(template,"[@{]",index)
if found==nil then
aE(string.sub(template,index))
break
end
if found>index then
aE(string.sub(template,index,found-1))
end
if string.sub(template,found,found)=="@"then
taken=taken+1
if ae[taken]~=nil then
out[#out+1]={say=tostring(ae[taken]),
hole=bB[taken]}
else
aE("@")
end
index=found+1
else
local aN=string.find(template,"}",found+1,true)
if aN==nil then
unknown=unknown or string.sub(template,found)
aD=true
index=length+1
else
local name=string.lower(string.sub(template,found+1,aN-1))
if named[name]~=nil then
out[#out+1]={say=tostring(named[name]),hole=name}
else
unknown=unknown or string.sub(template,found,aN)
aD=true
end
index=aN+1
end
end
end
return out,unknown,aD
end
function G.cut(text,most)
text=string.sub(tostring(text or""),1,most)
local open=nil
for at=1,#text do
local ch=string.sub(text,at,at)
if ch=="{"then open=at elseif ch=="}"then open=nil end
end
if open~=nil then text=string.sub(text,1,open-1)end
return text
end
function G.set_custom_line(text)
if not OF.util.is_host()then
return false,"Only the host writes the welcome message."
end
if not OF.perms.can("message")then
return false,"Your rank cannot do that.","message"
end
text=OF.util.storage_value(text or"")
if#text>G.LINE_MAX then
text=G.cut(text,G.LINE_MAX)
end
J=text
OF.util.store(aO,text)
OF.util.publish(al,text)
return true
end
function G.custom_text(aW)
local template=G.custom_line()
if template==""then return nil end
local who,ba=G.names(aW)
local bC=G.expand(template,who,ba)
return OF.util.shorten(bC,G.DRAW_MAX)
end
function G.custom_segments(ay)
local template=G.custom_line()
if template==""then return nil end
local bF=gNetworkPlayers[ay or 0]
local who=(bF~=nil and bF.name~=nil and bF.name~="")
and bF.name or OF.lang.t("Player")
local aQ=OF.lang.t("the host")
local aH=network_local_index_from_global(0)
local az=aH~=nil and gNetworkPlayers[aH]or nil
if az~=nil and az.name~=nil and az.name~=""then
aQ=az.name
end
local pieces,_,bt=G.split(template,who,aQ)
if#pieces==0 then return nil end
if bt then
local bb=nil
for _,piece in ipairs(pieces)do
if piece.hole==nil then
piece.say=string.gsub(piece.say,"  +"," ")
if bb~=nil and bb.hole==nil then
piece.say=string.gsub(piece.say,"^ ","")
end
end
bb=piece
end
for at=1,#pieces do
if pieces[at].hole~=nil then break end
pieces[at].say=string.gsub(pieces[at].say,"^%s+","")
if pieces[at].say~=""then break end
end
for at=#pieces,1,-1 do
if pieces[at].hole~=nil then break end
pieces[at].say=string.gsub(pieces[at].say,"%s+$","")
if pieces[at].say~=""then break end
end
end
local out,used={},0
for _,piece in ipairs(pieces)do
local bk=OF.util.plain(piece.say)
if used+#bk>G.DRAW_MAX then
local room=G.DRAW_MAX-used
if room>1 and piece.hole==nil then
out[#out+1]={text=OF.util.shorten(piece.say,room),
r=255,g=255,b=255}
end
break
end
used=used+#bk
if piece.hole~=nil then
out[#out+1]={text=piece.say,r=255,g=255,b=255,
raw=true,
who=piece.hole=="player.name"and(ay or 0)or nil}
else
out[#out+1]={text=piece.say,r=255,g=255,b=255}
end
end
if#out==0 then return nil end
return out
end
function G.greeting_segments(ag,bG)
local bH=gNetworkPlayers[ag]
local name="Player"
local r,g,b=255,255,255
if bH~=nil and bH.name~=nil and bH.name~=""then
name=bH.name
r,g,b=OF.util.name_colour()
end
local ao=OF.BRAND
if type(ao)~="table"or ao.r==nil then
ao={r=255,g=255,b=0}
end
local written=(not bG)and G.custom_segments(ag)or nil
if written~=nil then return written end
return{
{text=OF.lang.t("Welcome "),r=255,g=255,b=255},
{text=name,r=r,g=g,b=b,raw=true,who=ag},
{text=OF.lang.t(" to "),r=255,g=255,b=255},
{text="old",r=ao.r,g=ao.g,b=ao.b},
{text=OF.lang.t("fart's lobby!"),r=255,g=255,b=255},
}
end
G.rulesWait=0
function G.opener_key()
if OF.util.asks(OF.input,"opener_name")then
if OF.util.asks(OF.input,"chip_set")and OF.util.asks(OF.input,"opener_key")
and OF.input.chip_set()=="kbm"then
return OF.input.opener_key()
end
return OF.input.opener_name()
end
return"/mm"
end
local aX=G.opener_key
G.MENU_TOLD="@ joined - the mod menu opens at @. Players > them > Promote"
function G.greet(aY,bd,bI)
G.show_banner(G.greeting_segments(aY,bI),bd)
end
G.BANNER={logo=76,crest=46,logoAlpha=0.95,stackGap=8,pad=16,scale=1.15,
fadeFrames=9,glintAt=9,glintFrames=9,introFrames=18,inFrames=15,outFrames=12}
function G.intro_frames(duration)
return math.min(G.BANNER.introFrames,math.floor((duration or 0)/3))
end
local bJ,bK=0.78,0.24
local function aA(a2)
if a2.who~=nil and OF.util.asks(OF.panelskin,"player_ink")then
local r,g,b=OF.panelskin.player_ink(a2.who)
if r~=nil then return r,g,b end
end
return a2.r,a2.g,a2.b
end
G.banner_ink=aA
function G.draw_cut(b,b0,k,bX,bL)
if b.cutText==nil then
local parts={}
local runs={}
for _,aR in ipairs(b.segments or{})do
parts[#parts+1]=OF.util.plain(aR.text or"")
local r,g,b2=aA(aR)
local bM=aR.raw and type(aR.text)=="string"and string.find(aR.text,"\\".."#",1,true)~=nil
if bM and OF.util.asks(OF.hud,"name_runs")then
for _,run in ipairs(OF.hud.name_runs(aR.text,{r,g,b2}))do
if run.star~=nil then
runs[#runs+1]={text="\127",c={run.r or r,run.g or g,run.b or b2}}
elseif run.text~=nil and run.text~=""then
runs[#runs+1]={text=run.text,c={run.r or r,run.g or g,run.b or b2}}
end
end
else
local bl=OF.util.plain(aR.text or"")
if bl~=""then runs[#runs+1]={text=bl,c={r,g,b2}}end
end
end
b.cutRuns=runs
b.cutText=table.concat(parts)
local sub=""
if type(b.subtitle)=="table"then
sub=(b.subtitle.text or"")..OF.util.name_safe(b.subtitle.name or"")
elseif b.subtitle~=nil then
sub=OF.util.plain(b.subtitle)
end
b.cutSub=sub
end
return OF.edgeend.welcome(b.cutText,b.cutSub,math.max(k,0),bX,bL,b.cutRuns)
end
local function aJ()
local b=G.banner
if b==nil then return end
if OF.util==nil or type(OF.util.clamp)~="function"then return end
local H=OF.hud
if H==nil or type(H.plate)~="function"or type(H.ease)~="table"then return end
b.timer=b.timer+1
if b.timer>b.duration then
G.banner=nil
return
end
if OF.util.menu_has_screen()then return end
if b.greeting and G.round_on()then
G.banner=nil
return
end
local L=G.BANNER
if H.introAt~=nil and H.now()-H.introAt<=2 then
if b.timer<b.duration-L.outFrames then b.timer=b.duration-L.outFrames end
return
end
local sw,sh=H.screen()
local bn=b.timer
local intro=G.intro_frames(b.duration)
local bf=bn-intro
local aS=bf>=0
local bD=H.ease.in_cubic(H.progress(bn,b.duration-L.outFrames,L.outFrames))
local bN=OF.util.clamp(H.ease.out_cubic(bn/L.fadeFrames),0,1)*(1-bD)
local bY=aS and H.ease.out_back(bf/L.inFrames)or 0
local k=aS and OF.util.clamp(H.ease.out_cubic(bf/L.inFrames)*(1-bD),0,1)or 0
if aS and not b.heard then
b.heard=true
if OF.sounds~=nil and type(OF.sounds.ui)=="function"then OF.sounds.ui("open",false)end
end
return G.draw_cut(b,bn,k,bY,bN)
end
local function aK()
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
aJ()
end
G.SUB_MAX=100
function G.something_on()
if OF.util.asks(OF.gamemodes,"is_running")and OF.gamemodes.is_running()then
return true
end
if OF.util.asks(OF.gamemodes,"is_waiting")and OF.gamemodes.is_waiting()then
return true
end
if OF.util.asks(OF.rounds,"is_running")and OF.rounds.is_running()then
return true
end
if OF.util.asks(OF.speedrun,"state")and OF.speedrun.OFF~=nil
and OF.speedrun.state()~=OF.speedrun.OFF then
return true
end
return false
end
function G.doing()
if not G.something_on()then return nil end
if not OF.util.asks(OF.presence,"lobby_line")then return nil end
local bg=OF.presence.lobby_line()
if type(bg)~="string"or bg==""then return nil end
return OF.util.plain(bg)
end
function G.arrival_line()
local bu=not(OF.util.asks(OF.perms,"can")
and not OF.perms.can("panel"))
if not bu then
return G.doing()
end
local opens=aX()
local bo=G.doing()
if bo~=nil then
local shape="@.  @ opens the mod menu."
local bV=OF.lang.fill(shape,"",opens)
local room=G.SUB_MAX-#bV
if room>=12 then
return OF.lang.fill(shape,OF.util.shorten(bo,room),opens)
end
end
if opens=="/mm"then
return OF.lang.t("Type /mm to open the mod menu")
end
return OF.lang.fill("Press @ or type /mm to open the mod menu",opens)
end
G.greetedSelf=false
function G.greet_self()
G.greetedSelf=true
G.ready=false
G.readyTimer=0
G.greet(0,G.arrival_line(),OF.util.is_host())
G.rulesWait=math.floor((OF.settings.bannerSeconds or 6)*30)+30
if OF.util.is_host()then
OF.ranks.refresh_all()
end
end
local function ak(m)
if m==nil then return end
local i=m.playerIndex
if i==0 then
G.publish_house()
G.publish_line()
G.greet_self()
return
end
if OF.util.is_host()then
OF.ranks.refresh(i)
OF.mute.check_on_join(i)
OF.jail.check_on_join(i)
end
if G.ready then
G.greet(i)
if OF.settings.announceJoins then
OF.util.chat(OF.chatlog.presence_words("joined",gNetworkPlayers[i].name),
OF.chatlog.PRESENCE.joined.role,{bare=true})
end
OF.chatlog.add_presence("joined",gNetworkPlayers[i].name,
OF.util.asks(OF.actionlog,"auto")
and OF.actionlog.BY_THE_ROOM or nil)
if OF.util.is_host()and OF.util.asks(OF.perms,"tier")
and OF.util.asks(OF.perms,"required")
and OF.util.asks(OF.perms,"tier_name")
and OF.util.asks(OF.notify,"show")then
local needs=OF.perms.required("panel")
local bO=gNetworkPlayers[i]
local who=tostring(OF.util.player_id(i)or bO.name)
if OF.perms.tier(i)<needs and needs<OF.TIER.HOST
and G.menuTold[bO.globalIndex]~=who then
G.menuTold[bO.globalIndex]=who
OF.notify.show(G.MENU_TOLD,
"info",5,
OF.util.name_safe(bO.name),
OF.lang.t(OF.perms.tier_name(needs)))
end
end
end
end
G.menuTold=G.menuTold or{}
local function ab(m)
if m==nil then return end
local bP=gNetworkPlayers[m.playerIndex]
if bP==nil then return end
G.menuTold[bP.globalIndex]=nil
if OF.util.asks(OF.gamemodes,"was_ghost")and OF.gamemodes.was_ghost(m.playerIndex)then
return
end
local bw=OF.util.asks(OF.idle,"was_dropped")
and OF.idle.was_dropped(m.playerIndex)==true
local kind=bw and"dropped"or"left"
if OF.settings.announceJoins then
OF.util.chat(OF.chatlog.presence_words(kind,bP.name),
OF.chatlog.PRESENCE[kind].role,{bare=true})
end
OF.chatlog.add_presence(kind,bP.name,
OF.util.asks(OF.actionlog,"auto")
and OF.actionlog.BY_THE_ROOM or nil)
end
local aU=60
local T=0
local function a3()
if not G.greetedSelf then
if OF.util.is_host()then
G.greetedSelf=true
else
local me=gNetworkPlayers[0]
if me~=nil and me.connected then
T=T+1
if T>=aU then G.greet_self()end
else
T=0
end
end
end
if G.rulesWait>0 then
G.rulesWait=G.rulesWait-1
if G.rulesWait==0 then
if G.house_on()then
G.say_house_rules()
end
end
end
if G.ready then return end
G.readyTimer=G.readyTimer+1
if G.readyTimer>90 then
G.ready=true
end
end
local ah="ofHouse"
local O="\31"
G.HOUSE_LINES=5
G.HOUSE_MAX=40
local P={on=false,lines={}}
for i=1,G.HOUSE_LINES do P.lines[i]=""end
local function R(text)
text=OF.util.storage_value(text or"")
text=string.gsub(text,O," ")
if#text>G.HOUSE_MAX then text=G.cut(text,G.HOUSE_MAX)end
return text
end
local function ai(bp)
local parts={bp.on and"1"or"0"}
for i=1,G.HOUSE_LINES do
table.insert(parts,R(bp.lines[i]))
end
return table.concat(parts,O)
end
local function ad(aT)
local aB={on=false,lines={}}
for i=1,G.HOUSE_LINES do aB.lines[i]=""end
if type(aT)~="string"or aT==""then return aB end
local parts={}
for piece in string.gmatch(aT..O,"([^"..O.."]*)"..O)do
table.insert(parts,piece)
end
aB.on=parts[1]=="1"
for i=1,G.HOUSE_LINES do
aB.lines[i]=R(parts[1+i]or"")
end
return aB
end
local ap="welcome_rule"
local am="welcome_rules_on"
local function aF()
OF.util.store_bool(am,P.on)
for i=1,G.HOUSE_LINES do
OF.util.store(ap..i,P.lines[i])
end
end
function G.house_restore()
P.on=OF.store.load_bool(am,false)
for i=1,G.HOUSE_LINES do
P.lines[i]=R(OF.store.load(ap..i,""))
end
end
G.house_restore()
function G.publish_house()
if not OF.util.is_host()then return false end
return OF.util.publish(ah,ai(P))
end
function G.publish_line()
if not OF.util.is_host()then return false end
if J==nil or J==""then return false end
return OF.util.publish(al,J)
end
function G.house_state()
local a4=gGlobalSyncTable
local bh=a4~=nil and a4[ah]or nil
if type(bh)=="string"and bh~=""then return ad(bh)end
if OF.util.is_host()then return ad(ai(P))end
return ad(nil)
end
function G.house_lines()
local bq=G.house_state()
local who,bi=G.names(0)
local out={}
for i=1,G.HOUSE_LINES do
if bq.lines[i]~=""then
local text=(G.expand(bq.lines[i],who,bi))
if text~=""then table.insert(out,text)end
end
end
return out
end
function G.house_on()
local bQ=G.house_state()
return bQ.on and#G.house_lines()>0
end
local function aq(change)
if not OF.util.is_host()then
return false,"Only the host writes the house rules."
end
if not OF.perms.can("message")then
return false,"Your rank cannot do that.","message"
end
if change~=nil then change(P)end
aF()
OF.util.publish(ah,ai(P))
return true
end
function G.set_house_line(index,text)
index=math.floor(tonumber(index)or 0)
if index<1 or index>G.HOUSE_LINES then
return false,OF.lang.fill("The house rules have @ lines.",
G.HOUSE_LINES)
end
local bx=R(text)
return aq(function(bR)bR.lines[index]=bx end)
end
function G.set_house_on(value)
local ok,reason,bz=
aq(function(bS)bS.on=value and true or false end)
if ok and OF.util.asks(OF.notify,"show")then
OF.notify.show(G.house_on()
and"Rules on - @ line(s) shown on arrival"
or"Rules off","good",4,tostring(#G.house_lines()))
end
return ok,reason,bz
end
function G.say_house_rules()
local written=G.house_lines()
if#written==0 then return false,"There are no house rules to show."end
for _,text in ipairs(written)do
OF.util.chat(text,nil,{bare=true,keep=true})
end
return true
end
local aI=" (host only)"
local aj={}
local function N(gated,name,...)
local fn=_G[name]
if type(fn)~="function"then
OF.util=OF.util or{}
OF.util.missing=OF.util.missing or{}
OF.util.missing[name]=true
return
end
local ok,index=pcall(fn,...)
if gated and ok and type(index)=="number"then
table.insert(aj,{index=index,name=(select(1,...))})
end
end
local av=nil
function G.fill_names(text,aZ)
if type(text)~="string"or not string.find(text,"{",1,true)then return text end
local who,bj=G.names(aZ or 0)
local named={["player.name"]=who,["host.name"]=bj}
return(string.gsub(text,"{([%a%.]+)}",function(key)
return named[string.lower(key)]
end))
end
local function a_(m,U)
if m==nil or type(U)~="string"or not string.find(U,"{",1,true)then return end
if not(string.find(U,"{host.name}",1,true)or string.find(U,"{player.name}",1,true))then return end
local i=m.playerIndex
if OF.util.asks(OF.mute,"is_muted")and OF.mute.is_muted(i)then return end
if OF.util.asks(OF.mute,"may_talk")and OF.mute.may_talk(i)==false then return end
if OF.util.asks(OF.filter,"blocks")and OF.filter.blocks(U)~=nil then return end
local bZ=gNetworkPlayers[i]
if bZ==nil then return end
local bE=type(network_get_player_text_color_string)=="function"
and network_get_player_text_color_string(i)or""
local bW,br=OF.groups,""
if bW~=nil and type(bW.of)=="function"and bW.CHAT_PREFIX~=nil then
local g=bW.of(i)
if bW.CHAT_PREFIX[g]~=nil then br=(bW.CHAT_PREFIX_COLOUR[g]or"")..bW.CHAT_PREFIX[g].." "end
end
play_sound(i==0 and SOUND_MENU_MESSAGE_DISAPPEAR or SOUND_MENU_MESSAGE_APPEAR,gGlobalSoundSource)
djui_chat_message_create(br..bE..OF.util.name_safe(bZ.name).."\\#dcdcdc\\: "
..G.fill_names(U,i))
return false
end
hook_event(HOOK_ON_CHAT_MESSAGE,a_)
function G.name_the_widgets()
local host=OF.util.is_host()
if av==host then return false end
local rename=_G["update_mod_menu_element_name"]
if type(rename)~="function"then return false end
av=host
for _,entry in ipairs(aj)do
if#entry.name+#aI<64 then
pcall(rename,entry.index,host and entry.name
or(entry.name..aI))
end
end
return true
end
N(true,"hook_mod_menu_inputbox","Welcome message",
J~=""and J or OF.lang.t(G.DEFAULT_LINE),
G.LINE_MAX,function(index,value)
OF.util.report(G.set_custom_line(value))
end)
for i=1,G.HOUSE_LINES do
N(true,"hook_mod_menu_inputbox","Rule line "..i,
P.lines[i],G.HOUSE_MAX,function(index,value)
OF.util.report(G.set_house_line(i,value))
end)
end
N(true,"hook_mod_menu_checkbox","Show the rules on arrival",
P.on,function(index,value)
OF.util.report(G.set_house_on(value))
end)
N(false,"hook_mod_menu_button","Show me the rules",function()
OF.util.report(G.say_house_rules())
end)
hook_event(HOOK_UPDATE,G.name_the_widgets)
local function aC()
OF.util.chat(OF.lang.fill("/rules shows the lobby's rules. @ line(s) to fill.",
G.HOUSE_LINES))
OF.util.chat(OF.lang.t("/rules 1 <text> writes a line, /rules 1 clears it"))
OF.util.chat(OF.lang.t("/rules on and /rules off show them on arrival"))
OF.util.chat(OF.lang.fill("Holes: @",G.hole_list()))
end
local function aL()
local bT=G.house_state()
if G.house_on()then
OF.util.chat(OF.lang.t("The rules, shown on arrival:"))
else
OF.util.chat(OF.lang.t("The rules, written but not shown on arrival:"))
end
for i=1,G.HOUSE_LINES do
local text=bT.lines[i]
OF.util.chat(OF.lang.fill("Line @ - @",tostring(i),
text~=""and text or OF.lang.t("empty")))
end
end
hook_chat_command("rules",
"- the lobby's rules; the host writes them with /rules 1 <text>",
function(b_)
local a0=string.match(tostring(b_ or""),"^%s*(.-)%s*$")
if a0==""then
if#G.house_lines()==0 then
OF.util.chat(OF.lang.t("This lobby has not written any rules."))
if OF.util.is_host()then aC()end
return true
end
OF.util.report(G.say_house_rules())
return true
end
local X=string.lower(a0)
if X=="help"then
aC()
return true
end
if X=="list"then
aL()
return true
end
if X=="on"or X=="off"then
OF.util.report(G.set_house_on(X=="on"))
return true
end
if X=="clear"then
local ok=true
for i=1,G.HOUSE_LINES do
ok=G.set_house_line(i,"")and ok
end
if ok then ok=G.set_house_on(false)end
if not ok then
OF.util.report(false,"Only the host writes the house rules.")
end
return true
end
local number,rest=string.match(a0,"^(%d+)%s*(.*)$")
if number==nil then
OF.util.chat(OF.lang.t("/rules help says what this takes."))
return true
end
local ok,why,bA=G.set_house_line(tonumber(number),rest)
OF.util.report(ok,why,bA)
if ok then
local _,unknown=G.expand(rest,"","")
G.say_unknown_hole(unknown)
end
return true
end)
hook_event(HOOK_ON_HUD_RENDER,aK,{group="any"})
hook_event(HOOK_ON_PLAYER_CONNECTED,ak)
hook_event(HOOK_ON_PLAYER_DISCONNECTED,ab)
hook_event(HOOK_UPDATE,a3)
local aM="https://github.com/Mundiese/oldfart_coopdx"
hook_chat_command("dc","- the Discord link",function()
OF.util.chat("Discord: "..tostring(OF.DISCORD_LINK))
return true
end)
hook_chat_command("dl","- where to download this mod",function()
OF.util.chat("Download: "..aM)
return true
end)
