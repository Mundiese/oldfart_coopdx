OF=OF or{}
OF.rounds=OF.rounds or{}
local rounds=OF.rounds
local function N(bp,kind,seconds,value,bF)if OF.util.asks(OF.gamemodes,"tell_to")then
return OF.gamemodes.tell_to("VOTE",bp,kind,seconds,value,bF)end
return OF.groups.toast("VOTE",bp,kind,seconds,value,bF)end
local ab=3
rounds.BREATHERS={0,3,10,30,60}
function rounds.gap_now()if OF.util.is_host()then return rounds.gap end
local b2=tonumber(gGlobalSyncTable.ofQueueGap)if b2==nil then return rounds.gap end
return b2
end
function rounds.breather_name(seconds)if seconds==nil then seconds=rounds.gap_now()end
if seconds<=0 then return"straight on"end
if seconds>=60 then return"a minute"end
return OF.lang.fill("@ seconds",tostring(seconds))end
local O=5
rounds.CARDS={0,3,5,10}rounds.card=O
function rounds.card_now()
local b3=rounds.card
if not OF.util.is_host()then
b3=tonumber(gGlobalSyncTable.ofGmCardSecs)or rounds.card
end
for _,step in ipairs(rounds.CARDS)do
if step==b3 then return step end
end
return O
end
function rounds.card_name(seconds)if seconds==nil then seconds=rounds.card_now()end
if seconds<=0 then return"Off"end
return OF.lang.fill("@ seconds",tostring(seconds))end
rounds.queue=rounds.queue or{}rounds.repeating=false
rounds.gap=ab
rounds.SURPRISE="*"rounds.STAR="@star"
local a4="queue_plan"
local aR="queue_loop"
local a5="queue_gap"
local aS="queue_card"
local aT="queue_vote"
local ao="queue_rematch"
local aU="queue_ends"
local aK="queue_clock"rounds.ENDS={"stop","again","vote","clock"}rounds.ENDS_NAMES={stop="stop",again="start over",vote="the lobby picks",clock="keep going (around the clock)",}rounds.ENDS_HELP={stop="the last round is the last one",again="the list plays again from the top - one mode in it plays all night",vote="when it is empty the lobby votes on what plays next",clock="the lobby runs itself: rounds keep coming, and it waits when too few are here",}rounds.ends="stop"
local function ad(choice)for at,key in ipairs(rounds.ENDS)do
if key==choice then return at end
end
return nil
end
rounds.ends_index=ad
function rounds.ends_now()if OF.util.is_host()then return rounds.ends end
return rounds.ENDS[tonumber(gGlobalSyncTable.ofQueueEnds)or 1]or"stop"end
rounds.voteMaps=false
function rounds.votes_maps()if OF.util.is_host()then return rounds.voteMaps==true end
return gGlobalSyncTable.ofQueueVote==true
end
function rounds.set_vote_maps(on)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then
return OF.net.host_does("queuevote",on and 1 or 0)end
rounds.voteMaps=(on==true)
OF.util.publish("ofQueueVote",rounds.voteMaps)
OF.util.store_bool(aT,rounds.voteMaps)return true
end
rounds.REMATCH_DEFAULT=true
rounds.rematchOn=rounds.REMATCH_DEFAULT
function rounds.rematches()if OF.util.is_host()then return rounds.rematchOn~=false end
return gGlobalSyncTable.ofQueueRematch~=false
end
function rounds.set_rematch(on)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then
return OF.net.host_does("queuerematch",on and 1 or 0)end
rounds.rematchOn=(on==true)
OF.util.publish("ofQueueRematch",rounds.rematchOn)
OF.util.store_bool(ao,rounds.rematchOn)return true
end
local G={roster={},go=nil,deferred=false,was=nil,streak=0,ours=false}rounds.REMATCH_MOST=3
rounds.rematchState=G
local function bb(cy,li)if cy.PLAY==nil or not OF.util.asks(cy,"role")then return true end
local role=cy.role(li)if role==cy.PLAY then return true end
if role~=cy.WATCH then return false end
local M=OF.gamemodes
local mr=OF.util.asks(M,"role")and M.role(li)or""return mr~=nil and mr~=""and mr~=M.WAITING
end
local function am()
local cz=OF.groups
if cz==nil or not OF.util.asks(cz,"audience")then return end
local list=G.roster
for k in pairs(list)do list[k]=nil end
for _,cA in ipairs(cz.audience(cz.MODE))do
local np=gNetworkPlayers[cA]if np~=nil and np.connected and bb(cz,cA)then
list[#list+1]=np.globalIndex
end
end
end
rounds.rematch_roster_now=am
function rounds.rematch_ask()if not OF.util.is_host()or not rounds.rematches()then return false end
if G.streak>=rounds.REMATCH_MOST then return false end
local bw=OF.gamemodes.lastStart
if bw==nil or OF.gamemodes.BY_KEY[bw.key]==nil then return false end
if type(bw.options)=="table"and bw.options.session==true then return false end
if rounds.is_lent()then return false end
if OF.util.asks(OF.mapvote,"running")and OF.mapvote.running()then return false end
if not OF.util.asks(OF.vote,"start_here")or OF.vote.is_open()then return false end
local here={}for _,g in ipairs(G.roster)do
local cB=OF.util.local_from_global(g)if cB~=nil and(not OF.util.asks(OF.vote,"roster_seat")or OF.vote.roster_seat(cB))then
here[#here+1]=tostring(g)end
end
if#here<2 then return false end
return OF.vote.start_here(0,"rematch",nil,table.concat(here,","))==true
end
function rounds.rematch_go()if not OF.util.is_host()then return false end
local b4=OF.gamemodes.lastStart
if b4==nil then return false end
G.go=b4
return true
end
function rounds.rematch_holding()if G.go~=nil then return true end
local current=OF.util.asks(OF.vote,"current")and OF.vote.current()or nil
return current~=nil and current.kind=="rematch"end
local function aF()
local M=OF.gamemodes
local aV,was=M.state(),G.was
G.was=aV
if was==M.OFF and aV~=M.OFF then
if G.ours then G.ours=false else G.streak=0 end
end
if aV==M.RESULTS then am()end
local go=G.go
if go~=nil then
G.go=nil
if aV==M.OFF then
local aY={}for k,v in pairs(go.options or{})do aY[k]=v end
aY.voted=true
local ok,why=M.start(go.key,aY)G.ours=ok==true
if ok then G.streak=G.streak+1 end
if not ok then
OF.vote.say(OF.vote.roster_of(table.concat(G.roster,",")),"No rematch: @","warn",5,why or"it cannot start")end
end
end
if was==M.RESULTS and aV==M.OFF then return rounds.rematch_ask()end
return false
end
rounds.rematch_step=aF
function rounds.entry_votes(entry)if not rounds.voteMaps or entry==nil then return false end
return entry.arena==nil and entry.place==nil
end
local aZ="queue_evening"rounds.EVENINGS=5
rounds.NAME_MAX=19
local function ax(ct)return aZ..tostring(ct)end
local ap=";"
local bq="|"
local function pack(co)
local parts={}for _,entry in ipairs(co)do
local key=entry.mode
if key==rounds.STAR then
key=rounds.STAR..":"..tostring(entry.course)..":"..tostring(entry.act)end
table.insert(parts,key..ap..(entry.arena or"")..ap..(entry.mods or""))end
return OF.util.pack_rows(parts,bq,OF.util.STORE_MAX)end
local function aL(text)
local a7={}if text==nil or text==""then return a7 end
for row in string.gmatch(text,"[^"..bq.."]+")do
local mode,arena,mods=string.match(row,"^([^"..ap.."]*)"..ap.."([^"..ap.."]*)"..ap.."(.*)$")if mode==nil then
mode,arena=string.match(row,"^([^"..ap.."]*)"..ap.."(.*)$")end
if arena~=nil and arena~=""and OF.util.asks(OF.arena,"current_key")then
arena=OF.arena.current_key(arena,mode)end
if arena~=nil and arena~=""and OF.util.asks(OF.arena,"find")and OF.arena.find(arena)==nil then
arena=nil
end
local course,cr=string.match(tostring(mode),"^@star:(%d+):(%d+)$")if course~=nil and rounds.star_ok(tonumber(course),tonumber(cr))then
table.insert(a7,{mode=rounds.STAR,course=tonumber(course),act=tonumber(cr)})elseif mode~=nil
and(mode==rounds.SURPRISE or OF.gamemodes.BY_KEY[mode]~=nil)then
table.insert(a7,{mode=mode,arena=(arena~=nil and arena~="")and arena or nil,mods=(mods~=nil and mods~="")and mods or nil,})end
end
return a7
end
function rounds.save()if not OF.util.is_host()then return false end
local b5,kept=pack(rounds.queue)
local ok=OF.util.store(a4,b5)
OF.util.store_bool(aR,rounds.ends=="again")
OF.util.store(aU,rounds.ends)if OF.util.asks(OF.playlist,"always")then
local a8=OF.playlist.always()
OF.util.store(aK,string.format("%s %s %.0f %s",a8.pick,a8.pool,a8.floor,a8.on and"1"or"0"))end
OF.util.store(a5,tostring(rounds.gap))
OF.util.store(aS,tostring(rounds.card))if ok and kept<#rounds.queue then
OF.notify.show("Only the first @ round(s) will be remembered next time.","warn",7,tostring(kept))end
return ok
end
function rounds.load()rounds.queue=aL(OF.store.load(a4,""))
local ends=OF.store.load(aU,"")if ad(ends)==nil then
ends=OF.store.load_bool(aR,false)and"again"or"stop"end
rounds.adopt_ends(ends)if OF.util.asks(OF.playlist,"put_picks")then OF.playlist.put_picks(ends=="vote")end
local pick,cu,floor,on=string.match(OF.store.load(aK,""),"^(%a+) (%a+) (%d+) (%d)$")if pick~=nil and OF.util.asks(OF.playlist,"restore_options")then
OF.playlist.restore_options(pick,cu,tonumber(floor))end
rounds.restoredClock=ends=="clock"and on=="1"rounds.set_breather(tonumber(OF.store.load(a5,""))or ab,true)rounds.set_card(tonumber(OF.store.load(aS,""))or O,true)rounds.voteMaps=OF.store.load_bool(aT,false)
OF.util.publish("ofQueueVote",rounds.voteMaps)rounds.rematchOn=OF.store.load_bool(ao,rounds.REMATCH_DEFAULT)
OF.util.publish("ofQueueRematch",rounds.rematchOn)rounds.publish()return#rounds.queue
end
function rounds.set_breather(seconds,bx)if not bx and not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not bx and not OF.util.is_host()then
return OF.net.host_does("queuegap",seconds)end
seconds=tonumber(seconds)or ab
local best,b6=ab,nil
for _,step in ipairs(rounds.BREATHERS)do
local away=math.abs(step-seconds)if b6==nil or away<b6 then best,b6=step,away end
end
rounds.gap=best
if OF.util.is_host()then OF.util.publish("ofQueueGap",best)end
if not bx then rounds.save()end
return true
end
function rounds.set_card(seconds,bz)if not bz and not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not bz and not OF.util.is_host()then
return OF.net.host_does("gmcard",seconds)end
seconds=tonumber(seconds)or O
local best,b7=O,nil
for _,step in ipairs(rounds.CARDS)do
local away=math.abs(step-seconds)if b7==nil or away<b7 then best,b7=step,away end
end
rounds.card=best
if OF.util.is_host()then OF.util.publish("ofGmCardSecs",best)end
if not bz then rounds.save()end
return true
end
function rounds.next_card()
local now=rounds.card_now()for index,step in ipairs(rounds.CARDS)do
if step==now then
return rounds.CARDS[index%#rounds.CARDS+1]end
end
return rounds.CARDS[1]end
function rounds.next_breather()
local cC=rounds.gap_now()for index,step in ipairs(rounds.BREATHERS)do
if step==cC then
return rounds.BREATHERS[index%#rounds.BREATHERS+1]end
end
return rounds.BREATHERS[1]end
local P=0
local R=nil
local X=false
local ae=nil
local J=0
local ay={}
function rounds.started_with()return ay end
local function ai()ay={}for at,entry in ipairs(rounds.queue)do ay[at]=entry end
end
local az=nil
local ah=false
local function T()return OF.util.asks(OF.playlist,"always_on")and OF.playlist.always_on()==true
end
local function bN(entry)if entry~=nil and entry.mods~=nil and entry.mods~=""then
return entry.mods
end
return""end
function rounds.is_running()return gGlobalSyncTable.ofQueueOn==true
end
function rounds.star_ok(course,bd)course,bd=tonumber(course),tonumber(bd)if course==nil or bd==nil then return false end
if course~=math.floor(course)or bd~=math.floor(bd)then return false end
return course>=1 and course<=(COURSE_STAGES_MAX or 15)and bd>=1 and bd<=7
end
function rounds.star_title(course,cs)
local S=OF.speedrun
local name=S~=nil and S.star_title(S.star_name(course,cs))or nil
return OF.util.course_name(course).." - "..(name or OF.lang.fill("Star @",cs))end
function rounds.add_star(course,bG)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
local b8=OF.perms.lock_says("x.queue")if b8~=nil then return false,b8 end
course,bG=tonumber(course),tonumber(bG)if not rounds.star_ok(course,bG)then return false,"No such star."end
if not OF.util.is_host()then
return OF.net.host_does("queuestar",course,bG)end
table.insert(rounds.queue,{mode=rounds.STAR,course=course,act=bG})rounds.publish()rounds.save()return true
end
function rounds.start_star_entry(entry)
local S=OF.speedrun
if S==nil or not OF.util.asks(S,"start_star")then return false,"Races are not loaded."end
local ok,why=S.start_star(entry.course,entry.act,nil)if ok then OF.util.publish("ofQueueStar",entry.course..":"..entry.act)end
return ok,why
end
function rounds.state_now()
local star=gGlobalSyncTable.ofQueueStar
if star~=nil and star~=""and OF.speedrun~=nil then
return OF.speedrun.state()end
return OF.gamemodes.state()end
function rounds.star_up()
local star=gGlobalSyncTable.ofQueueStar
if gGlobalSyncTable.ofQueueOn~=true or star==nil or star==""then return nil end
local S=OF.speedrun
if S==nil or S.state()~=S.COUNTDOWN then return nil end
local course,bH=string.match(star,"^(%d+):(%d+)$")course,bH=tonumber(course),tonumber(bH)if course==nil then return nil end
local name=S.star_title(S.star_name(course,bH))or OF.lang.fill("Star @",bH)return{course=course,act=bH,course_name=OF.util.course_name(course),star=name,title=OF.util.course_name(course).." - "..name,left=rounds.starLeft,index=tonumber(gGlobalSyncTable.ofQueueRound)or 0}end
function rounds.star_card(seconds,phase)
local up=rounds.star_up()if seconds==nil and phase==nil then return up end
if up==nil then return false end
rounds.starLeft=seconds
local M=OF.gamemodes
local H=OF.hud
local sw=H.screen()
local _,cD=H.countdown_centre()
local b9=OF.lang.fill("Star mission - round @",up.index)
local w=math.max(H.ink_width(b9,"caption"),H.ink_width(up.star,"title"),H.ink_width(up.course_name,"body"))+H.S.s6*2
local _,_,bO=H.cap("caption",1,b9)
local _,_,a_=H.cap("body",1,up.course_name)
local _,_,bQ=H.cap("title",1,up.star)
local h=H.S.s4*2+bO+H.S.s2+a_+H.S.s2+bQ
local top=cD-H.COUNT_RING-24-h
if type(M.stateLineY)=="number"and type(H.state_line_height)=="function"then
top=math.max(top,M.stateLineY+H.state_line_height()+H.S.s2)end
H.plate(sw/2-w/2,top,w,h,{strip="gold"})
local y=top+H.S.s4
H.text_mid(b9,sw/2,y+bO/2,"caption","mute",255,"center")y=y+bO+H.S.s2
H.text_mid(up.course_name,sw/2,y+a_/2,"body","ink",255,"center")y=y+a_+H.S.s2
H.text_mid(up.star,sw/2,y+bQ/2,"title","gold",255,"center")if seconds~=nil then M.draw_count_digit(seconds,phase)end
rounds.starCardAt=top
return true
end
function rounds.star_grab_for_rig()
local S=OF.speedrun
if S==nil or S.state()~=S.ACTIVE then return false end
return S.finish_run()end
function rounds.star_course_items(panel)
local items={}for _,course in ipairs(OF.COURSES or{})do
local ca=course.num
items[#items+1]=panel.row(OF.util.course_name(ca).."...",255,255,255,function()panel.pop_open(OF.lang.fill("@ - which star?",OF.util.course_name(ca)),rounds.star_items(panel,ca))end)end
return items
end
function rounds.star_items(panel,course)
local items={}for bR=1,7 do
local S=OF.speedrun
local name=S~=nil and S.star_title(S.star_name(course,bR))or nil
items[#items+1]=panel.gated_row("speedrun",bR..". "..(name or OF.lang.fill("Star @",bR)),255,255,255,function()
OF.util.report(rounds.add_star(course,bR))end)end
return items
end
function rounds.count()if OF.util.is_host()then return#rounds.queue end
return gGlobalSyncTable.ofQueueLeft or 0
end
function rounds.looping()if OF.util.is_host()then return rounds.repeating==true end
return gGlobalSyncTable.ofQueueLoop==true
end
function rounds.reset_options()if not OF.util.is_host()then return false end
local moved=rounds.repeating==true or rounds.gap~=ab
or rounds.voteMaps==true or rounds.card~=O
or rounds.ends~="stop"if rounds.voteMaps==true then rounds.set_vote_maps(false)end
if rounds.gap~=ab then rounds.set_breather(ab,true)end
if rounds.card~=O then
rounds.set_card(O,true)rounds.save()end
if rounds.repeating==true or rounds.ends~="stop"then
rounds.set_ends("stop",nil,true)rounds.save()end
if(rounds.rematchOn~=false)~=(rounds.REMATCH_DEFAULT~=false)then
rounds.rematchOn=rounds.REMATCH_DEFAULT~=false
OF.util.publish("ofQueueRematch",rounds.rematchOn)
OF.util.store_bool(ao,rounds.rematchOn)moved=true
end
return moved
end
function rounds.set_repeating(on)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then
return OF.net.host_does("queueloop",on and 1 or 0)end
return rounds.set_ends(on==true and"again"or"stop")end
function rounds.status_line()if OF.util.asks(OF.playlist,"always_on")and OF.playlist.always_on()then
local bS=OF.playlist.always()
local line=OF.lang.fill("Around the clock - next one: @",
OF.lang.t(OF.playlist.PICK_NAMES[bS.pick]or bS.pick))if rounds.count()>0 then
line=line.."  "..OF.lang.fill("(@ lined up first)",tostring(rounds.count()))end
return line
end
return OF.lang.fill("@ round(s) to go",rounds.count())end
function rounds.round_line()if gGlobalSyncTable.ofQueueOn~=true then return nil end
local at=tonumber(gGlobalSyncTable.ofQueueRound)or 0
if at<1 then return nil end
local ends=rounds.ends_now()
local bX=OF.util.asks(OF.playlist,"always_on")and OF.playlist.always_on()if bX or ends=="clock"then
return OF.lang.fill("Round @, around the clock",tostring(at))end
local total=at+rounds.count()if ends=="again"then
return OF.lang.fill("Round @ of @, then from the top",tostring(at),tostring(total))end
if ends=="vote"then
if rounds.count()==0 then
return OF.lang.fill("Round @, the lobby's pick",tostring(at))end
return OF.lang.fill("Round @ of @, then the lobby picks",tostring(at),tostring(total))end
return OF.lang.fill("Round @ of @",tostring(at),tostring(total))end
local aG,aj=-1000,nil
function rounds.not_counted_line()
local now=clock_elapsed()if now-aG<1 then return aj end
aG=now
local away,out={},{}for _,cb in ipairs(OF.gamemodes.sitting_out())do
local name=OF.util.plain(cb.name or"")if cb.why=="away from the keyboard"then
away[#away+1]=name
else
out[#out+1]=name
end
end
local function names(list)
local bT={}for i=1,math.min(#list,4)do bT[i]=list[i]end
local text=table.concat(bT,", ")if#list>4 then text=text.." +"..tostring(#list-4)end
return text
end
local parts={}if#out>0 then parts[#parts+1]=OF.lang.fill("sitting out: @",names(out))end
if#away>0 then parts[#parts+1]=OF.lang.fill("away: @",names(away))end
aj=#parts>0 and(OF.lang.t("Not counted -").." "..table.concat(parts,"; "))or nil
return aj
end
local function aM()
local after=rounds.count()-1
if after>0 then
return OF.lang.fill("@ more after this",tostring(after))end
if after==0 then return OF.lang.t("last one lined up")end
return nil
end
function rounds.describe(entry)if entry==nil then return""end
if entry.mode==rounds.SURPRISE then return"Surprise me"end
if entry.mode==rounds.STAR then return"Star: "..rounds.star_title(entry.course,entry.act)end
local mode=OF.gamemodes.BY_KEY[entry.mode]
local text=mode~=nil and mode.name or entry.mode
if entry.arena~=nil and entry.arena~=""then
local name=OF.arena.name_of(entry.arena)if name~=nil then text=text.." in "..name end
elseif entry.place~=nil and entry.place.name~=nil then
text=text.." on "..entry.place.name
end
return text
end
function rounds.localize(text)if text==nil or text==""then return""end
local bI,bY=string.match(text,"^(.-) on (.*)$")
local bJ,bZ=string.match(text,"^(.-) in (.*)$")if bI~=nil then return OF.lang.fill("@ on @",bI,bY)end
if bJ==nil then return OF.lang.get(text)end
return OF.lang.fill("@ in @",bJ,bZ)end
function rounds.describe_full(entry)
local line=rounds.localize(rounds.describe(entry))if entry==nil or entry.mods==nil or entry.mods==""then return line end
if not OF.util.asks(OF.modifiers,"label")then return line end
return OF.lang.fill("@ with @",line,OF.modifiers.label(entry.mods))end
function rounds.add(aH,bf,aO)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
local cc=OF.perms.lock_says("x.queue")if cc~=nil then return false,cc end
if aH~=rounds.SURPRISE and OF.gamemodes.BY_KEY[aH]==nil then
return false,"No such game mode."end
if not OF.util.is_host()then
return OF.net.host_does("queueadd",aH,bf)end
table.insert(rounds.queue,{mode=aH,arena=bf,mods=(aO~=nil and aO~="")and aO or nil,})rounds.publish()rounds.save()return true
end
function rounds.remove(index)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then return false,"The host holds the list."end
if rounds.queue[index]==nil then return false,"No such round."end
table.remove(rounds.queue,index)rounds.publish()rounds.save()return true
end
function rounds.move(from,to)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then return false,"The host holds the list."end
from=math.floor(tonumber(from)or 0)to=math.floor(tonumber(to)or 0)
local entry=rounds.queue[from]if entry==nil then return false,"No such round."end
to=OF.util.clamp(to,1,#rounds.queue)if to==from then return true end
table.remove(rounds.queue,from)table.insert(rounds.queue,to,entry)rounds.publish()rounds.save()return true
end
function rounds.duplicate(index)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then return false,"The host holds the list."end
index=math.floor(tonumber(index)or 0)
local entry=rounds.queue[index]if entry==nil then return false,"No such round."end
table.insert(rounds.queue,index+1,{mode=entry.mode,arena=entry.arena,place=entry.place,mods=entry.mods,})rounds.publish()rounds.save()return true
end
function rounds.mend(pick)if not OF.util.is_host()then return 0,0 end
if rounds.is_lent()then return 0,0 end
local aI,aJ=0,0
for index=#rounds.queue,1,-1 do
local entry=rounds.queue[index]if entry.mode~=rounds.SURPRISE then
local mode=OF.gamemodes.BY_KEY[entry.mode]if mode==nil or not OF.gamemodes.can_start_here(mode)then
local instead=nil
if pick~=nil then instead=pick(index,entry)end
if instead~=nil and OF.gamemodes.BY_KEY[instead]~=nil then
entry.mode=instead
aI=aI+1
else
table.remove(rounds.queue,index)aJ=aJ+1
end
end
end
end
if aI+aJ>0 then rounds.publish()end
return aI,aJ
end
function rounds.clear()if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then return OF.net.host_does("queueclear")end
rounds.queue={}rounds.publish()rounds.save()return true
end
rounds.PRESETS={{key="party",name="Party mix around the clock",help="every mode, the lobby votes on each next one, for as long as anybody is here",ends="clock",clock={pool="all",pick="vote"}},{key="hideseek",name="Hide and seek night",help="the hiding modes, one after another, over and over",group="Hide from them",ends="again"},{key="everything",name="Every mode once",help="one round of every mode the lobby can play, then the evening ends",all=true,ends="stop"},{key="picks",name="The lobby picks all night",help="nothing lined up: every round is the lobby's vote of three",ends="vote"},{key="stars",name="Star gauntlet",help="the first star of every course, one race after another - the count, the grab, the next",stars=true,ends="stop"},}rounds.PRESET_BY_KEY={}for _,bK in ipairs(rounds.PRESETS)do rounds.PRESET_BY_KEY[bK.key]=bK end
function rounds.apply_preset(key,aW)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
local cd=OF.perms.lock_says("x.queue")if cd~=nil then return false,cd end
local U=rounds.PRESET_BY_KEY[tostring(key or"")]if U==nil then return false,"No such preset."end
if not OF.util.is_host()then return OF.net.host_does("queuepreset",U.key)end
if rounds.is_running()then
return false,"Stop the queue first - a preset replaces the whole plan."end
if U.stars then
rounds.queue={}for course=1,COURSE_STAGES_MAX or 15 do
if rounds.star_ok(course,1)then
table.insert(rounds.queue,{mode=rounds.STAR,course=course,act=1})end
end
else
rounds.queue={}
local keys=U.modes
if U.group~=nil then
keys={}for _,group in ipairs(OF.gamemodes.GROUPS or{})do
if group.name==U.group then keys=group.keys end
end
end
if U.all then
keys={}for _,mode in ipairs(OF.gamemodes.LIST)do keys[#keys+1]=mode.key end
end
for _,br in ipairs(keys or{})do
local mode=OF.gamemodes.BY_KEY[br]if mode~=nil and OF.gamemodes.can_start_here(mode)then
table.insert(rounds.queue,{mode=br})end
end
if(U.group~=nil or U.all)and#rounds.queue==0 then
return false,"None of those modes can be played here."end
end
if U.clock~=nil and OF.util.asks(OF.playlist,"restore_options")then
local bA=OF.playlist.always()
OF.playlist.restore_options(U.clock.pick or bA.pick,U.clock.pool or bA.pool,bA.floor)end
rounds.set_ends(U.ends,aW,true)rounds.publish()rounds.save()N("Lined up: @ - Start is on the Round queue page","good",5,U.name)
OF.actionlog.by_hand(OF.util.presser(aW),
OF.lang.fill("lined up a preset: @",OF.lang.t(U.name)))return true
end
function rounds.preset_row(panel)
local items={}for _,bg in ipairs(rounds.PRESETS)do
local key=bg.key
items[#items+1]=panel.with_key(panel.with_help(panel.gated_row("speedrun",
OF.lang.t(bg.name),255,255,255,function()if OF.util.report(rounds.apply_preset(key,0))then panel.go("queue")end
end),OF.lang.t(bg.help)),"rounds:preset:"..key)end
return panel.with_key(panel.with_help(panel.pop_row(OF.lang.t("Line up a preset..."),items,200,255,200),"a whole evening in one press: the list and what happens when it runs out"),"rounds:presets")end
function rounds.fill_with_everything(bh,aP)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then
return OF.net.host_does("queuefill",bh)end
rounds.queue={}for _,mode in ipairs(OF.gamemodes.LIST)do
if OF.gamemodes.can_start_here(mode)then
table.insert(rounds.queue,{mode=mode.key,arena=bh,mods=(aP~=nil and aP~="")and aP or nil,})end
end
rounds.publish()rounds.save()return true
end
local function a6(left)if not OF.util.is_host()then return false end
if gGlobalSyncTable.ofQueueOn~=true then return false end
if rounds.repeating then return false end
if rounds.is_lent()then return false end
if OF.util.asks(OF.playlist,"feeding")and OF.playlist.feeding()then
return false
end
if#rounds.queue~=left then return false end
return J+#rounds.queue>=2
end
function rounds.finale_next()return a6(1)end
function rounds.in_finale()return a6(0)end
function rounds.publish()
OF.util.publish("ofQueueLeft",#rounds.queue)
OF.util.publish("ofQueueNext",string.sub(rounds.describe(rounds.queue[1]),1,200))
OF.util.publish("ofQueueLoop",rounds.repeating==true)
OF.util.publish("ofQueueEnds",ad(rounds.ends)or 1)
OF.util.publish("ofQueueGap",rounds.gap)
OF.util.publish("ofGmCardSecs",rounds.card)if OF.util.asks(OF.standings,"arm_finale")then
OF.standings.arm_finale(rounds.finale_next())end
end
local function a0(text)if type(text)~="string"or text==""then return nil end
local name,plan=string.match(text,"^([^"..bq.."]*)"..bq.."(.*)$")if name==nil or name==""then return nil end
return name,aL(plan)end
local function bi(name,cp)
local ce,kept=pack(cp)return name..bq..ce,kept
end
function rounds.evenings()
local found={}for cf=1,rounds.EVENINGS do
local name,cq=a0(OF.store.load(ax(cf),""))if name~=nil then
table.insert(found,{slot=cf,name=name,queue=cq})end
end
return found
end
function rounds.free_evening()
local used={}for _,entry in ipairs(rounds.evenings())do used[entry.slot]=true end
for cg=1,rounds.EVENINGS do
if not used[cg]then return cg end
end
return nil
end
function rounds.suggested_name()
local cv=rounds.free_evening()or rounds.EVENINGS
return string.sub(OF.lang.fill("@ rounds @",tostring(#rounds.queue),tostring(cv)),1,rounds.NAME_MAX)end
function rounds.keep(name,aQ,list)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then return false,"The host holds the list."end
if list==nil then list=rounds.queue end
if#list==0 then return false,"Line some rounds up first."end
name=OF.util.plain(tostring(name or""))name=string.gsub(name,"[%"..bq.."%"..ap.."]","")name=string.sub(name,1,rounds.NAME_MAX)if name==""then return false,"Give the session a name."end
aQ=math.floor(tonumber(aQ)or 0)if aQ<1 or aQ>rounds.EVENINGS then
aQ=rounds.free_evening()if aQ==nil then
return false,"All the session slots are full - clear one first."end
end
local ch,kept=bi(name,list)if not OF.util.store(ax(aQ),ch)then
return false,"That could not be saved."end
if kept<#list then
OF.notify.show("Only the first @ round(s) fitted.","warn",6,tostring(kept))end
OF.notify.show("Kept as a session: @","good",5,name)return true
end
function rounds.play(bP)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then return false,"The host holds the list."end
if rounds.is_running()then return false,"Stop the queue first."end
if rounds.is_lent()then return false,"Stop the queue first."end
bP=math.floor(tonumber(bP)or 0)for _,entry in ipairs(rounds.evenings())do
if entry.slot==bP then
rounds.queue=entry.queue
rounds.publish()rounds.save()
OF.notify.show("@ - @ round(s) lined up.","good",5,entry.name,tostring(#rounds.queue))return true
end
end
return false,"No such session."end
function rounds.forget_evening(bj)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
bj=math.floor(tonumber(bj)or 0)if bj<1 or bj>rounds.EVENINGS then return false,"No such session."end
OF.util.clear(ax(bj))return true
end
local ag=nil
local aq=nil
function rounds.take_over(list)if ag==nil then
ag=rounds.queue
aq=rounds.repeating
end
rounds.queue=list or{}rounds.repeating=false
rounds.publish()return true
end
function rounds.hand_back()if ag==nil then return false end
rounds.queue=ag
rounds.repeating=aq
ag,aq=nil,nil
rounds.publish()return true
end
function rounds.is_lent()return ag~=nil
end
function rounds.adopt_ends(choice)if ad(choice)==nil then choice="stop"end
rounds.ends=choice
if ag~=nil then
aq=choice=="again"else
rounds.repeating=choice=="again"end
if OF.util.is_host()then
OF.util.publish("ofQueueEnds",ad(choice))
OF.util.publish("ofQueueLoop",rounds.repeating==true)end
return choice
end
function rounds.set_ends(choice,av,bU)if ad(choice)==nil then return false,"No such setting."end
local a1=T()if not bU then
local gate=(a1 and choice~="clock")and"end_round"or"speedrun"if not OF.perms.can(gate)then
return false,"Your rank cannot do that.",gate
end
if not OF.util.is_host()then
return OF.net.host_does("queueends",ad(choice))end
end
if not OF.util.is_host()then return false end
rounds.adopt_ends(choice)if OF.util.asks(OF.playlist,"put_picks")then OF.playlist.put_picks(choice=="vote")end
if choice~="clock"and a1 and OF.util.asks(OF.playlist,"put_always")then
OF.playlist.put_always(false,true)end
if choice=="clock"and not a1 and rounds.is_running()and OF.util.asks(OF.playlist,"set_always")then
OF.playlist.set_always(true,av)end
rounds.publish()if bU then return true end
rounds.save()N("When the list runs out: @","info",4,rounds.ENDS_NAMES[choice])if av~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(av,OF.lang.fill("set the queue's end: @",
OF.lang.t(rounds.ENDS_NAMES[choice])))end
OF.actionlog.by_hand(OF.util.presser(av),
OF.lang.fill("set the queue's end: @",OF.lang.t(rounds.ENDS_NAMES[choice])))return true
end
function rounds.queue_one(b_)return rounds.queue_entry({mode=b_})end
function rounds.queue_entry(entry)if not OF.util.is_host()then return false end
if type(entry)~="table"then return false end
if OF.perms.locked("x.queue")then return false end
if entry.mode~=rounds.SURPRISE
and OF.gamemodes.BY_KEY[entry.mode]==nil then
return false
end
table.insert(rounds.queue,{mode=entry.mode,arena=entry.arena,place=entry.place,mods=entry.mods,})rounds.publish()return true
end
local function aE()
local a2={}for _,mode in ipairs(OF.gamemodes.LIST)do
if OF.gamemodes.can_start_here(mode)and mode.key~=az then
table.insert(a2,mode.key)end
end
if#a2==0 then
for _,mode in ipairs(OF.gamemodes.LIST)do
if OF.gamemodes.can_start_here(mode)then
table.insert(a2,mode.key)end
end
end
if#a2==0 then return nil end
return a2[OF.rng.int("rounds",#a2)]end
rounds.surprise_mode=aE
local function aA()if#rounds.queue==0 then return false,"The queue is empty."end
local aB=nil
local ci=false
for _=1,#rounds.queue do
local entry=table.remove(rounds.queue,1)
local ak=entry.mode
if ak==rounds.SURPRISE then
ak=aE()if ak==nil then
table.insert(rounds.queue,1,entry)return false,"Nothing here can be played right now."end
end
J=J+1
OF.util.publish("ofQueueRound",J)
local ok,reason
OF.util.publish("ofQueueStar","")if entry.mode==rounds.STAR then
ok,reason=rounds.start_star_entry(entry)else
ok,reason=OF.gamemodes.start(ak,{arena=entry.arena,place=entry.place,mods=bN(entry),vote=rounds.entry_votes(entry)or nil})end
if not ok then
J=J-1
OF.util.publish("ofQueueRound",J)end
if ok then
if entry.mode==rounds.SURPRISE then
local mode=OF.gamemodes.BY_KEY[ak]N("Surprise: @","good",5,mode~=nil and mode.name or ak)end
az=ak
if rounds.repeating then table.insert(rounds.queue,entry)end
rounds.publish()return true
end
if aB==nil then aB=reason end
if rounds.is_lent()or#rounds.queue==0 then
table.insert(rounds.queue,1,entry)return false,aB
end
table.insert(rounds.queue,entry)if not ci then
ci=true
N("@ cannot start yet - later in the session instead.","warn",6,rounds.localize(rounds.describe(entry)))end
rounds.publish()end
return false,aB or"The queue is empty."end
function rounds.start(aa)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
local cj=OF.perms.lock_says("x.queue")if cj~=nil then return false,cj end
if not OF.util.is_host()then return OF.net.host_does("queuestart")end
if rounds.ends=="clock"and not T()and OF.util.asks(OF.playlist,"set_always")then
return OF.playlist.set_always(true,aa)end
if#rounds.queue==0 then
if T()then return rounds.run_always()end
if rounds.ends=="vote"and OF.util.asks(OF.playlist,"supply")then
OF.util.publish("ofQueueStar","")
OF.util.publish("ofQueueOn",true)ai()
local first=aa~=nil and gNetworkPlayers[aa]or nil
OF.gamemodes.seriesLead=first~=nil and first.globalIndex or nil
J=0
OF.util.publish("ofQueueRound",0)ae=rounds.state_now()if not OF.playlist.supply()and#rounds.queue==0 then
OF.util.publish("ofQueueOn",false)return false,"Nothing can be played here right now."end
X,P,R=true,0,clock_elapsed()rounds.publish()N("The lobby is running itself now - the lobby picks every round","good",5)return true
end
return false,"Line some rounds up first."end
OF.util.publish("ofQueueStar","")
OF.util.publish("ofQueueOn",true)ai()
local bs=aa~=nil and gNetworkPlayers[aa]or nil
OF.gamemodes.seriesLead=bs~=nil and bs.globalIndex or nil
P,R,X=0,nil,false
J=0
OF.util.publish("ofQueueRound",0)ae=rounds.state_now()if rounds.state_now()==OF.gamemodes.OFF then
local ok,reason=aA()if not ok then
OF.util.publish("ofQueueOn",false)return false,reason
end
end
rounds.publish()N("The lobby is running itself now - @ to go","good",5,tostring(#rounds.queue))if aa~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(aa,
OF.lang.fill("started the queue: @ to go",tostring(#rounds.queue)))end
OF.actionlog.by_hand(OF.util.presser(aa),
OF.lang.fill("started the round queue: @ to go",tostring(#rounds.queue)))return true
end
function rounds.run_always()if not OF.util.is_host()then return false end
if gGlobalSyncTable.ofQueueOn~=true then
OF.util.publish("ofQueueStar","")
OF.util.publish("ofQueueOn",true)ai()J=0
OF.util.publish("ofQueueRound",0)end
ah=false
ae=rounds.state_now()if ae==OF.gamemodes.OFF then
X=true
P,R=0,clock_elapsed()end
rounds.publish()return true
end
function rounds.stop(bB,aC)if not bB and not OF.perms.can("end_round")then
return false,"Your rank cannot do that.","end_round"end
if gGlobalSyncTable.ofQueueOn~=true then return false,"Nothing is queued up."end
if not bB and not OF.util.is_host()then
return OF.net.host_does("queuestop")end
OF.util.publish("ofQueueStar","")
OF.util.publish("ofQueueOn",false)P,R,X=0,nil,false
ah=false
if OF.util.asks(OF.playlist,"put_always")then OF.playlist.put_always(false)end
J=0
OF.util.publish("ofQueueRound",0)rounds.publish()if not bB then
N("Round queue stopped","warn",4)if aC~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(aC,
OF.lang.t("stopped the queue"))end
OF.actionlog.by_hand(OF.util.presser(aC),
OF.lang.t("stopped the round queue"))end
return true
end
function rounds.race_holds()
local run=OF.speedrun
return run~=nil and type(run.state)=="function"and run.state()~=run.OFF
end
function rounds.round_over_said()if OF.util.asks(OF.playlist,"round_ended")then
OF.playlist.round_ended(az)end
if OF.util.asks(OF.standings,"finale_coming")and OF.standings.finale_coming()then
N("Last one - the finale pays @.","good",6,
OF.standings.finale_name())end
end
local function bo()if not OF.util.is_host()then
ae=rounds.state_now()return
end
local a9=rounds.state_now()
local was=ae
ae=a9
local bk=aF()if gGlobalSyncTable.ofQueueOn~=true then G.deferred=false return end
if was==nil then return end
if was~=a9 and a9==OF.gamemodes.OFF then
if was==OF.gamemodes.RESULTS then
X=true
P,R=rounds.gap,clock_elapsed()if bk then
G.deferred=true
else
rounds.round_over_said()end
elseif T()then
X=true
P,R=rounds.gap,clock_elapsed()if OF.util.asks(OF.playlist,"round_ended")then
OF.playlist.round_ended(az)end
else
rounds.stop(true)N("Round queue stood down - somebody stopped the round.","warn",6)return
end
end
if not X then return end
if a9~=OF.gamemodes.OFF then
P,X=0,false
G.deferred=false
return
end
if rounds.rematch_holding()then
R=clock_elapsed()return
end
if G.deferred then
G.deferred=false
rounds.round_over_said()end
if OF.util.asks(OF.playlist,"holding")and OF.playlist.holding()then
R=clock_elapsed()return
end
if rounds.race_holds()then
R=clock_elapsed()return
end
local now=clock_elapsed()
local bV=now-(R or now)R=now
if bV>0 then P=P-bV end
if P>0 then return end
P,X=0,false
if T()then
rounds.always_step()return
end
if#rounds.queue==0 and OF.util.asks(OF.tournament,"crowning")and OF.tournament.crowning()then
OF.util.publish("ofQueueOn",false)rounds.publish()return
end
if#rounds.queue==0 then
OF.util.publish("ofQueueOn",false)rounds.publish()N("That was the last one. Well played.","good",6)if OF.util.asks(OF.standings,"leader")then
local bC=OF.standings.leader()if bC~=nil then
N("@ takes the evening on @","good",8,bC.name,tostring(bC.points))end
end
if OF.util.asks(OF.music,"fanfare")then OF.music.fanfare("finish")end
OF.celebrate.win()return
end
local ok,reason=aA()if not ok then
OF.util.publish("ofQueueOn",false)rounds.publish()N("Queue stopped: @","warn",6,reason or"cannot start")end
end
hook_event(HOOK_UPDATE,bo)
local function bD(template,value)X=true
OF.util.publish("ofQueueWhy",template=="Waiting - @"and string.sub(tostring(value or""),1,160)or"")P,R=OF.playlist.RETRY_SECONDS or 5,clock_elapsed()
OF.playlist.set_always_waiting(true)if not ah then
ah=true
N(template,"info",6,value)end
return false
end
function rounds.always_step()if not OF.util.is_host()then return false end
if not T()then return false end
if rounds.state_now()~=OF.gamemodes.OFF then return false end
if OF.util.asks(OF.tournament,"crowning")and OF.tournament.crowning()then
X=true
P,R=0,clock_elapsed()return true
end
local floor=OF.playlist.always().floor
local here=#OF.gamemodes.participants()if here<floor then
return bD("Waiting for @ players to carry on",tostring(floor))end
if#rounds.queue==0 then
OF.playlist.supply()if OF.playlist.holding()then
X=true
P,R=0,clock_elapsed()return true
end
if#rounds.queue==0 then
return bD("Waiting - @","nothing here can be played right now")end
end
local ok,reason=aA()if not ok then
return bD("Waiting - @",reason or"nothing here can be played right now")end
ah=false
OF.util.publish("ofQueueWhy","")
OF.playlist.set_always_waiting(false)return true
end
function rounds.card_row(panel)
local at=1
local b0=rounds.card_now()for index,step in ipairs(rounds.CARDS)do
if step==b0 then at=index end
end
return panel.with_kicker(panel.with_key(panel.with_slider(panel.with_help(panel.gated_row("speedrun",
OF.lang.fill("Start card: @",OF.lang.t(rounds.card_name())),255,255,255,
function()
OF.util.report(rounds.set_card(rounds.next_card()))end),"how long the card with how to play and the controls counts down before every round, queued or not"),at-1,#rounds.CARDS-1,function(wanted)
OF.util.report(rounds.set_card(rounds.CARDS[wanted+1]))end),"rounds:card"),"How long")end
function rounds.build_page(panel)
local rows={}if rounds.is_running()then
table.insert(rows,panel.label_row(rounds.status_line()))table.insert(rows,panel.with_help(panel.gated_row("end_round",
OF.lang.t("Stop the queue"),255,140,90,
function()OF.util.report(rounds.stop(false,0))end),"the round being played finishes; nothing behind it is started"))else
table.insert(rows,panel.label_row(
OF.lang.t("Line rounds up and the lobby runs itself.")))table.insert(rows,panel.with_help(panel.gated_row("speedrun",rounds.ends=="clock"and OF.lang.fill("Start around the clock (@ lined up first)",rounds.count())or OF.lang.fill("Start the queue (@ lined up)",rounds.count()),140,255,160,
function()if OF.util.report(rounds.start(0))then panel.close()end
end),"plays the list from the top, one round after another"))end
do
local now=rounds.ends_now()
local b1=OF.util.asks(OF.playlist,"always_on")and OF.playlist.always_on()
local items={}for _,choice in ipairs(rounds.ENDS)do
local ck=choice
local gate=(b1 and choice~="clock")and"end_round"or"speedrun"items[#items+1]=panel.with_key(panel.with_help(panel.gated_row(gate,panel.tick(now==choice,OF.lang.t(rounds.ENDS_NAMES[choice])),255,255,255,
function()OF.util.report(rounds.set_ends(ck,0))end),
OF.lang.t(rounds.ENDS_HELP[choice])),"rounds:ends:"..choice)end
table.insert(rows,panel.with_key(panel.with_help(panel.with_right(panel.pop_row(OF.lang.t("When the list runs out..."),items),
OF.lang.t(rounds.ENDS_NAMES[now])),"stop, start over, the lobby picks, or keep going around the clock"),"rounds:ends"))if now=="clock"and OF.util.asks(OF.playlist,"always")then
local bE=OF.playlist.always()table.insert(rows,panel.with_right(panel.with_help(panel.gated_row("speedrun",OF.lang.t("Which modes"),255,255,255,
function()OF.util.report(OF.playlist.cycle_always("pool"))end),"the whole catalogue, or only the list lined up when it starts"),
OF.lang.t(OF.playlist.POOL_NAMES[bE.pool])))table.insert(rows,panel.with_right(panel.with_help(panel.gated_row("speedrun",OF.lang.t("The next one"),255,255,255,
function()OF.util.report(OF.playlist.cycle_always("pick"))end),"a vote between three, the next one along, a draw, or a draw by kind"),
OF.lang.t(OF.playlist.PICK_NAMES[bE.pick])))table.insert(rows,panel.with_right(panel.with_help(panel.gated_row("speedrun",OF.lang.t("Waits for"),255,255,255,
function()OF.util.report(OF.playlist.cycle_always("floor"))end),"below this many players in game modes the lobby pauses, and carries on when they are back"),
OF.lang.fill("@ players",tostring(bE.floor))))end
end
table.insert(rows,panel.with_key(panel.with_help(panel.gated_row("speedrun",panel.tick(rounds.votes_maps(),OF.lang.t("Vote for the map")),255,255,255,
function()
OF.util.report(rounds.set_vote_maps(not rounds.votes_maps()))end),"every round lined up without a map opens the lobby's map vote first"),"rounds:vote"))table.insert(rows,panel.with_key(panel.with_help(panel.gated_row("speedrun",panel.tick(rounds.rematches(),OF.lang.t("Ask \"Again?\" after a round")),255,255,255,
function()
OF.util.report(rounds.set_rematch(not rounds.rematches()))end),"after the board the round's players vote; a yes plays the same mode and map again, ahead of the queue"),"rounds:rematch"))do
local at=1
local cl=rounds.gap_now()for index,step in ipairs(rounds.BREATHERS)do
if step==cl then at=index end
end
table.insert(rows,panel.with_kicker(panel.with_slider(panel.with_help(panel.gated_row("speedrun",
OF.lang.fill("Breather between rounds: @",
OF.lang.t(rounds.breather_name())),255,255,255,
function()
OF.util.report(rounds.set_breather(rounds.next_breather()))end),"long enough to read the board, or straight on to the next one"),at-1,#rounds.BREATHERS-1,function(wanted)
OF.util.report(rounds.set_breather(rounds.BREATHERS[wanted+1]))end),"How long"))end
if OF.util.asks(OF.modifiers,"label")then
table.insert(rows,panel.label_row(
OF.lang.t("Rounds are played plainly - the lobby is wearing:").." "..OF.modifiers.label()))end
local adds,bt={},{}table.insert(rows,bt)
local function aw(built)table.insert(adds,built)end
aw(panel.with_help(panel.gated_row("speedrun",
OF.lang.t("+ every mode there is"),200,255,200,function()
OF.util.report(rounds.fill_with_everything(nil))end),"one round of every mode the lobby can play, in the order they are listed"))aw(panel.with_help(panel.gated_row("speedrun",
OF.lang.t("+ Surprise me"),255,220,120,function()
OF.util.report(rounds.add(rounds.SURPRISE,nil))end),"decided the moment it starts, and never the round you just played"))aw(panel.with_help(panel.gated_row("speedrun",
OF.lang.t("+ A star mission..."),255,230,140,function()panel.pop_open(OF.lang.t("Which course?"),rounds.star_course_items(panel))end),"one star of one course, run as a race: the lobby is ported in, the count, and the grab ends it"))if not OF.util.is_host()and rounds.count()>0 then
table.insert(rows,panel.label_row(
OF.lang.t("The host holds the list. Next:").." "..rounds.localize(gGlobalSyncTable.ofQueueNext or"?")))
local bL=aM()if bL~=nil then
table.insert(rows,panel.label_row(bL))end
end
local aN=#rows+1
if OF.util.asks(OF.tournament,"rows")then
for _,r in ipairs(OF.tournament.rows(panel))do table.insert(rows,r)end
end
for _,group in ipairs(OF.gamemodes.grouped())do
for _,mode in ipairs(group.modes)do
local key=mode.key
local added=panel.gated_row("speedrun","+ "..OF.lang.t(mode.name),255,255,255,function()
OF.util.report(rounds.add(key,nil))end)
local why=OF.util.asks(OF.mappacks,"mode_says")and OF.mappacks.mode_says(mode)or nil
if why~=nil and added.action~=nil then
added.r,added.g,added.b=150,150,150
added.packNeeds=why
added=panel.with_right(added,why)end
aw(panel.with_help(added,mode.blurb))end
end
local cm=panel.with_help(panel.pop_row(OF.lang.t("Add to the queue..."),adds),"every mode, a surprise, or one mode of the catalogue - in the Game modes page's order")for k,v in pairs(cm)do bt[k]=v end
local bl=#rows+1
if#rounds.queue>0 then
table.insert(rows,panel.header_row(
OF.lang.t("Lined up  (press twice to drop, slide to reorder)")))for index,entry in ipairs(rounds.queue)do
local at=index
table.insert(rows,panel.with_slider(panel.with_confirm(panel.gated_row("speedrun",index..".  "..rounds.describe_full(entry),220,220,220,
function()OF.util.report(rounds.remove(at))end),"queuedrop:"..tostring(index)..":"..tostring(entry.mode)),index-1,#rounds.queue-1,function(wanted)
OF.util.report(rounds.move(at,wanted+1))end))end
table.insert(rows,panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Play the last one twice"),200,220,255,function()
OF.util.report(rounds.duplicate(#rounds.queue))end),"the same mode, arena and modifiers, straight after itself"))end
if rounds.count()>0 then
table.insert(rows,panel.gated_confirm_row("speedrun","clearqueue",
OF.lang.t("Clear the queue"),255,140,90,function()OF.util.report(rounds.clear())end))end
if OF.util.is_host()then
local al={}
local kept=rounds.evenings()for _,a3 in ipairs(kept)do
local cw=a3.slot
table.insert(al,panel.with_right(panel.with_help(panel.gated_row("speedrun",
OF.lang.fill("Line up \"@\"",a3.name),255,255,255,
function()OF.util.report(rounds.play(cw))end),"replaces whatever is lined up now with that whole plan"),
OF.lang.fill("@ round(s)",tostring(#a3.queue))))end
if#rounds.queue>0 and rounds.free_evening()~=nil then
table.insert(al,panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Keep this session"),120,255,140,function()
OF.util.report(rounds.keep(rounds.suggested_name()))end),"the whole plan under a name, to line up again another time"))elseif#kept>=rounds.EVENINGS then
table.insert(al,panel.label_row(OF.lang.fill("All @ session slots are full.",tostring(rounds.EVENINGS))))end
for _,bu in ipairs(kept)do
local cx=bu.slot
table.insert(al,panel.gated_row("speedrun",
OF.lang.fill("Forget \"@\"",bu.name),255,140,90,
function()OF.util.report(rounds.forget_evening(cx))end))end
if#al>0 then
table.insert(rows,panel.header_row(OF.lang.t("Sessions you kept")))for _,r in ipairs(al)do table.insert(rows,r)end
end
end
if bl>aN then
local moved={}for at=bl,#rows do moved[#moved+1]=rows[at]end
for at=#rows,bl,-1 do rows[at]=nil end
for at=#moved,1,-1 do table.insert(rows,aN,moved[at])end
end
table.insert(rows,panel.back_row("speedrun"))return rows
end
local function aX(line)if type(OF.gamemodes.LIST)~="table"then return nil end
local found=nil
for _,mode in ipairs(OF.gamemodes.LIST)do
local name=mode.name or""if name~=""and string.sub(line,1,#name)==name
and(found==nil or#name>#(found.name or""))then
found=mode
end
end
return found
end
rounds.mode_named=aX
local function aD()if OF.util.menu_has_screen()then return end
if OF.util.asks(OF.util,"game_hud_hidden")and OF.util.game_hud_hidden()then return end
local line=rounds.round_line()if line==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
OF.util.banner_low(line,0.6,220,220,220,220)end
local function cn()if gGlobalSyncTable.ofQueueOn~=true then return end
local bW=rounds.state_now()if bW==OF.gamemodes.ACTIVE then return aD()end
if bW~=OF.gamemodes.OFF then return end
if OF.util.asks(OF.playlist,"always")then
local ba=OF.playlist.always()if ba.on and ba.waiting then
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
local here=#OF.gamemodes.participants()
local why=gGlobalSyncTable.ofQueueWhy
local text
local under={}if here<ba.floor then
text=OF.lang.fill("Waiting for players - @ of @",tostring(here),tostring(ba.floor))
local left=rounds.not_counted_line()if left~=nil then under[#under+1]={text=left,scale=0.7}end
elseif type(why)=="string"and why~=""then
text=OF.lang.fill("Waiting - @",OF.lang.t(why))else
text=OF.lang.t("Waiting - no mode here can be played right now")end
under[#under+1]={text=OF.lang.t("The lobby runs around the clock and carries on by itself."),scale=0.7}
OF.util.banner(text,1.0,OF.util.gold().r,OF.util.gold().g,
OF.util.gold().b,255,{under=under})return
end
end
local next=gGlobalSyncTable.ofQueueNext
if next==nil or next==""then return end
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
local text=OF.lang.t("Next up:").."  "..rounds.localize(next)
local under={}
local mode=aX(next)if mode~=nil and mode.blurb~=nil and mode.blurb~=""then
under[#under+1]={text=OF.lang.t(mode.blurb),scale=0.8}end
if OF.util.asks(OF.standings,"finale_coming")and OF.standings.finale_coming()then
under[#under+1]={text=OF.lang.fill("The finale - it pays @",
OF.lang.t(OF.standings.finale_name())),scale=0.8,r=OF.util.gold().r,g=OF.util.gold().g,b=OF.util.gold().b,}end
local bM=aM()if bM~=nil then under[#under+1]={text=bM,scale=0.7}end
if#under==0 then under=nil end
OF.util.banner(text,1.0,OF.util.gold().r,OF.util.gold().g,OF.util.gold().b,255,{under=under})end
hook_event(HOOK_ON_HUD_RENDER,cn,{group="VOTE"})hook_event(HOOK_ON_MODS_LOADED,function()if not OF.util.is_host()then return end
local bn=rounds.load()if bn>0 then
OF.notify.show("Round queue restored: @ lined up from last time.","info",6,tostring(bn))end
if rounds.restoredClock and OF.util.asks(OF.playlist,"set_always")then
rounds.restoredClock=false
local ok=OF.playlist.set_always(true)if ok then
OF.notify.show("Around the clock restored - the lobby waits for @ players.","info",7,tostring(OF.playlist.always().floor))end
elseif rounds.ends=="vote"then
OF.notify.show("Restored: the lobby picks when the queue runs out.","info",6)end
end)hook_event(HOOK_ON_MODS_LOADED,function()if OF.net==nil or OF.net.register_action==nil then return end
OF.net.register_action("queuevote","speedrun",function(_,on)return rounds.set_vote_maps(tonumber(on)==1)end)
OF.net.register_action("queuerematch","speedrun",function(_,on)return rounds.set_rematch(tonumber(on)==1)end)end)
