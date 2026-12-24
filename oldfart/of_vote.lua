OF=OF or{}
OF.vote=OF.vote or{}
local G=OF.vote
G.SECONDS=25
local bf=G.SECONDS
local aw=45
local bT=3
G.PERSON_MIN_VOTERS=4
G.PERSON_BAR_PERCENT=60
G.VOTE_JAIL_MINUTES=10
G.FAILED_ASKER_SECONDS=300
G.JOIN_GRACE_SECONDS=150
local aQ=150
local aA=240
local bH=3
G.YES="yes"G.NO="no"G.KINDS={{key="jail",needsTarget=true,hold=true,name="Jail",question=function(name)return"Jail "..name.."?"end,localize=function(name)if name==nil then return nil end
return OF.lang.fill("Jail @?",name)end,pass=function(target)if target==nil then return end
if not OF.util.report(OF.jail.punish(target,"timeout",
OF.lang.t("The lobby voted for it"),G.VOTE_JAIL_MINUTES))then
return
end
OF.groups.toast_lobby("The lobby froze @ for @ minutes","warn",5,
OF.util.name_safe(gNetworkPlayers[target].name),G.VOTE_JAIL_MINUTES)end,},{key="skip",needsTarget=false,roundScoped=true,name="End the round",question=function()return"End the round that is running?"end,localize=function()return OF.lang.t("End the round that is running?")end,pass=function()if OF.gamemodes.is_running()or OF.gamemodes.state()==OF.gamemodes.RESULTS
or OF.gamemodes.state()==OF.gamemodes.LOBBY then
OF.gamemodes.stop()elseif OF.speedrun.state()~=OF.speedrun.OFF then
OF.speedrun.stop()end
OF.groups.toast_lobby("The lobby voted to move on.","info",4)end,},{key="playlist",needsTarget=false,noAsker=true,poll=true,name="The next round",question=function()return OF.playlist.question()end,pass=function()OF.playlist.choose()end,decide=function(counts)OF.playlist.choose(counts)end,},{key="rematch",needsTarget=false,noAsker=true,roster=true,liveBar=true,seconds=8,name="Again?",question=function(_,text)return text or""end,localize=function()return OF.lang.t("Again?")end,pass=function()if OF.util.asks(OF.rounds,"rematch_go")then OF.rounds.rematch_go()end
end,},{key="poll",needsTarget=false,freeText=true,poll=true,name="A poll",question=function(_,text)return text or""end,pass=function()end,},{key="ask",needsTarget=false,freeText=true,name="A question",question=function(_,text)return text or""end,pass=function(_,text)if OF.util.asks(OF.chatlog,"add_system")then
OF.chatlog.add_system(OF.lang.fill("the lobby voted yes: @",tostring(text or"")),
OF.util.asks(OF.actionlog,"auto")and OF.actionlog.BY_THE_ROOM or nil)end
end,},}G.QUESTION_MAX=120
G.POLL_SEP="~"G.POLL_MOST=4
G.POLL_WORD=18
function G.pack_poll(aH,cg)aH=G.clean_question(string.gsub(tostring(aH or""),G.POLL_SEP,"-"))if aH==""then return nil,"Say what the lobby is being asked."end
local parts={aH}for _,a in ipairs(cg or{})do
local word=G.clean_question(string.gsub(tostring(a or""),G.POLL_SEP,"-"))word=OF.util.cut_coloured(word,G.POLL_WORD)if word~=""and#parts<=G.POLL_MOST then parts[#parts+1]=word end
end
if#parts<3 then return nil,"A poll needs two answers or more."end
local text=table.concat(parts,G.POLL_SEP)if#text>G.QUESTION_MAX then return nil,"That poll is too long - shorter answers."end
return text
end
function G.poll_parts(text)if text==nil then
local current=G.current()text=current~=nil and current.question or""end
local parts={}for piece in string.gmatch(tostring(text)..G.POLL_SEP,"([^"..G.POLL_SEP.."]*)"..G.POLL_SEP)do
parts[#parts+1]=piece
end
local b2=table.remove(parts,1)or""return b2,parts
end
function G.is_poll(current)current=current or G.current()
local kind=current~=nil and G.kind(current.kind)or nil
return kind~=nil and kind.poll==true
end
function G.poll_tally()
local _,ch=G.poll_parts()
local counts={}for i=1,#ch do counts[i]=0 end
local a0,bg=0,0
for _,entry in ipairs(G.voters())do
local pick=tonumber(G.answer_of(entry.localIndex))if pick~=nil and counts[pick]~=nil then
counts[pick]=counts[pick]+1
a0=a0+1
else
bg=bg+1
end
end
return counts,a0,bg
end
function G.poll_line(current)current=current or G.current()
local b3,ci=G.poll_parts(current.question)
local counts=G.poll_tally()
local bits={b3}for i,a in ipairs(ci)do
bits[#bits+1]=tostring(i).." "..a.." ("..tostring(counts[i]or 0)..")"end
bits[#bits+1]=tostring(current.seconds).."s"return table.concat(bits,"   ")end
function G.poll_winners()
local counts=G.poll_tally()
local best,list=0,{}for i,n in ipairs(counts)do
if n>best then best,list=n,{i}elseif n==best and n>0 then list[#list+1]=i end
end
return list,best
end
function G.poll_result()
local a1,bM=G.poll_parts()
local list,best=G.poll_winners()if#list==0 or best==0 then return OF.lang.fill("Poll: @ - nobody answered",a1)end
if#list==1 then
return OF.lang.fill("Poll: @ - @ won",a1,bM[list[1]].." ("..tostring(best)..")")end
local names={}for _,i in ipairs(list)do names[#names+1]=bM[i]end
return OF.lang.fill("Poll: @ - a tie: @",a1,table.concat(names,", "))end
function G.is_mode_poll_text(text)
local q=tostring(text or""):match("^([^"..G.POLL_SEP.."]*)")q=G.clean_question(q or"")return q==G.clean_question("Which mode next?")or q==G.clean_question(OF.lang.t("Which mode next?"))end
function G.mode_poll_text()
local cJ=OF.gamemodes
local bt={}for _,mode in ipairs((cJ~=nil and cJ.LIST)or{})do
if mode.key~=nil and mode.name~=nil and not mode.hidden then bt[#bt+1]=mode.name end
end
local picks={}while#bt>0 and#picks<3 do
local at=OF.util.random_int(1,#bt)picks[#picks+1]=table.remove(bt,at)end
return G.pack_poll(OF.lang.t("Which mode next?"),picks)end
function G.clean_question(text)text=string.gsub(tostring(text or""),"|","/")text=string.gsub(text,"%s+"," ")text=string.gsub(text,"^ ","")text=string.gsub(text," $","")return OF.util.cut_coloured(text,G.QUESTION_MAX)end
function G.kind(key)for _,entry in ipairs(G.KINDS)do
if entry.key==key then return entry end
end
return nil
end
function G.current()
local bu=gGlobalSyncTable.ofVote
if bu==nil or bu==""then return nil end
local kind,target,seconds,rest=string.match(bu,"^([^|]*)|([^|]*)|([^|]*)|(.*)$")if kind==nil or G.kind(kind)==nil then return nil end
local need,aI=string.match(rest,"^(%d+)|(.*)$")if need==nil then aI=rest end
need=tonumber(need)if need~=nil and need<=0 then need=nil end
local a3=nil
if need~=nil then
local who,cx=string.match(aI,"^(%-?%d+)|(.*)$")if who~=nil then
a3=tonumber(who)aI=cx
if a3~=nil and a3<0 then a3=nil end
end
end
return{kind=kind,target=tonumber(target),seconds=tonumber(seconds)or 0,need=need,asker=a3,question=aI,}end
function G.asked_by(current)current=current or G.current()if current==nil or current.asker==nil then return nil end
return OF.util.local_from_global(current.asker)end
function G.localize(current)if current==nil then return""end
local kind=G.kind(current.kind)if kind~=nil and kind.localize~=nil then
local name=nil
if current.target~=nil then
local li=OF.util.local_from_global(current.target)if li~=nil then name=OF.util.name_safe(gNetworkPlayers[li].name)end
end
local text=kind.localize(name)if text~=nil and text~=""then return text end
end
return current.question or""end
function G.is_open()return G.current()~=nil
end
local function bN(kind,bw,seconds,need,bI,b4)
OF.util.publish("ofVote",table.concat({kind,tostring(bw or-1),tostring(seconds),tostring(need or 0),tostring(bI or-1),b4},"|"))end
function G.is_away(bU)if not OF.util.asks(OF.idle,"is_idle")then return false end
return OF.idle.is_idle(bU)==true
end
local function bx(bV)return OF.jail~=nil and type(OF.jail.voidByBan)=="table"and OF.jail.voidByBan[bV]==true
end
G.banned=bx
local function b5(bW)return OF.jail~=nil and type(OF.jail.held)=="function"and OF.jail.held(bW)==true
end
G.held=b5
function G.has_say(a4)return not bx(a4)and not b5(a4)end
local a5,aR=nil,nil
function G.roster_of(text)text=tostring(text or"")if text~=a5 then
a5,aR=text,{}for g in string.gmatch(text,"%d+")do aR[tonumber(g)]=true end
end
return aR
end
function G.roster(current)current=current or G.current()if current==nil then return nil end
local kind=G.kind(current.kind)if kind==nil or kind.roster~=true then return nil end
return G.roster_of(current.question)end
function G.roster_seat(i)
local cD=OF.groups
if cD==nil or type(cD.of)~="function"then return true end
local g=cD.of(i or 0)return g~=cD.RUN and(cD.PRACTICE==nil or g~=cD.PRACTICE)end
function G.in_roster(i,current)
local cz=G.roster(current)if cz==nil then return true end
local np=gNetworkPlayers[i or 0]return np~=nil and np.connected==true and cz[np.globalIndex]==true and G.roster_seat(i or 0)end
function G.roll_for(bJ,bz,roster)
local list={}for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=bJ and G.has_say(entry.localIndex)and(roster==nil or roster[entry.np~=nil and entry.np.globalIndex or-1]==true
and G.roster_seat(entry.localIndex))and(entry.localIndex==bz or not G.is_away(entry.localIndex))then
table.insert(list,entry)end
end
return list
end
function G.voters()
local current=G.current()
local bK=current~=nil and current.target~=nil
and OF.util.local_from_global(current.target)or nil
return G.roll_for(bK,nil,G.roster(current))end
function G.away_count()
local n=0
for _,entry in ipairs(OF.util.connected_players())do
if G.is_away(entry.localIndex)then n=n+1 end
end
return n
end
G.PACKET_ANSWER="voteans"
local bX={}
function G.answer_of(ap)if OF.util.is_host()and ap~=0 then
local g=ap~=nil and network_global_index_from_local(ap)or nil
return(g~=nil and bX[g])or""end
local row=gPlayerSyncTable[ap]if row==nil or row.ofVoted==nil then return""end
return row.ofVoted
end
function G.tally()
local yes,no,bh=0,0,0
for _,entry in ipairs(G.voters())do
local b0=G.answer_of(entry.localIndex)if b0==G.YES then yes=yes+1
elseif b0==G.NO then no=no+1
else bh=bh+1 end
end
return yes,no,bh
end
function G.bar_for(count)count=math.max(0,math.floor(tonumber(count)or 0))return math.floor(count/2)+1
end
function G.person_bar_for(count)count=math.max(0,math.floor(tonumber(count)or 0))
local cF=math.max(51,math.min(100,math.floor(tonumber(G.PERSON_BAR_PERCENT)or 60)))
local cG=math.floor((count*cF+99)/100)return math.max(cG,G.bar_for(count))end
function G.bar_for_kind(cj,count)
local kind=G.kind(cj)if kind~=nil and kind.needsTarget then return G.person_bar_for(count)end
return G.bar_for(count)end
local function needed()
local current=G.current()
local bA=current~=nil and G.kind(current.kind)or nil
if bA~=nil and bA.liveBar then return G.bar_for(#G.voters())end
if current~=nil and current.need~=nil then return current.need end
if current~=nil then return G.bar_for_kind(current.kind,#G.voters())end
return G.bar_for(#G.voters())end
G.needed=needed
function G.shows_split()
local current=G.current()if current==nil then return true end
local kind=G.kind(current.kind)return not(kind~=nil and kind.hold==true)end
function G.count_text()if G.is_poll()then
local _,bB,left=G.poll_tally()return OF.lang.fill("@ of @ answered",bB,bB+left)end
local yes,no,ck=G.tally()if G.shows_split()then
return OF.lang.fill("@ yes / @ no",yes,no)end
return OF.lang.fill("@ of @ answered",yes+no,yes+no+ck)end
function G.tell_host(value)if OF.util.is_host()then return false end
if not OF.util.asks(OF.pass,"post")then return false end
return OF.pass.post({ofp=G.PACKET_ANSWER,v=tostring(value or"")})end
function G.answer_heard(data)if not OF.util.is_host()or type(data)~="table"then return false end
local br,aB=OF.util.asked_by(data)if br==nil or br==0 or aB==nil then return false end
local current=G.current()if current==nil then return false end
if current.target~=nil and current.target==aB then return false end
if not G.has_say(br)then return false end
if not G.in_roster(br,current)then return false end
local value=tostring(data.v or"")if value~=""then
if G.is_poll(current)then
local _,cl=G.poll_parts(current.question)
local pick=tonumber(value)if pick==nil or cl[math.floor(pick)]==nil then return false end
value=tostring(math.floor(pick))elseif value~=G.YES and value~=G.NO then
return false
end
end
bX[aB]=value
return true
end
function G.answer(value)if not G.is_open()then return false,OF.lang.t("There is no vote running.")end
local current=G.current()if current.target~=nil
and current.target==network_global_index_from_local(0)then
return false,OF.lang.t("This one is about you.")end
if not G.has_say(0)then
return false,OF.lang.t("You are held - you have no say in votes until the sentence ends.")end
if not G.in_roster(0,current)then
return false,OF.lang.t("This one is for the players of the last round.")end
local already=G.answer_of(0)
local away=G.is_away(0)if G.is_poll(current)then
local _,aW=G.poll_parts(current.question)
local pick=tonumber(value)if pick==nil or aW[pick]==nil then
return false,OF.lang.fill("Pick an answer from 1 to @.",#aW)end
value=tostring(math.floor(pick))if already==value and not away then
return false,OF.lang.fill("You already picked @.",aW[pick])end
if away and OF.util.asks(OF.idle,"mark_back")then OF.idle.mark_back()end
OF.util.publish_row(0,"ofVoted",value)G.tell_host(value)if OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.fill("You picked @.",aW[pick]),"good",3)end
return true
end
if already==value and not away then
if value==G.YES then
return false,OF.lang.t("You have already voted yes.")end
return false,OF.lang.t("You have already voted no.")end
if away and OF.util.asks(OF.idle,"mark_back")then
OF.idle.mark_back()end
OF.util.publish_row(0,"ofVoted",value)G.tell_host(value)if OF.util.asks(OF.notify,"show")then
if value==G.YES and already==G.NO then
OF.notify.show("Changed to yes.","good",3)elseif value==G.YES then
OF.notify.show("You voted yes.","good",3)elseif already==G.YES then
OF.notify.show("Changed to no.","good",3)else
OF.notify.show("You voted no.","good",3)end
end
return true
end
local al=0
local aa=0
local asked=0
local am=nil
local ak=nil
local aS=nil
local X={}
local ah={}
local ad={}
local P={}
local bq=256
local ai=nil
local ab=0
function G.forget_waits()X={}ah={}ad={}for who in pairs(P)do P[who]=false end
ab=0
end
local function ao()
local seconds=gGlobalSyncTable.ofVoteWait or 0
if OF.util.asks(OF.traffic,"left_now")then
return OF.traffic.left_now("ofVoteWait",seconds)or 0
end
return seconds
end
local function O(aq)
local id=aq~=nil and OF.util.player_id(aq)or nil
if id~=nil then return id end
return"g"..tostring(aq~=nil and network_global_index_from_local(aq)or-1)end
local function R(aC)
local cH=aC~=nil and OF.util.local_from_global(aC)or nil
if cH~=nil then return O(cH)end
return"g"..tostring(aC)end
G.person_of_global=R
local function aJ(cm,aT,text)
local bi=tostring(cm or"").."|"..((tonumber(aT)or-1)>=0 and R(tonumber(aT))or"-1")if text~=nil and text~=""then
bi=bi.."|"..string.lower(text)end
return bi
end
local function a6(aD)if OF.util.is_host()then return X[R(aD)]or 0 end
if aD~=nil and aD==network_global_index_from_local(0)then
return ab
end
return 0
end
function G.note_joined(aK)if not OF.util.is_host()or aK==nil or aK==0 then return false end
local who=O(aK)if P[who]~=nil then return false end
local count=0
for _ in pairs(P)do count=count+1 end
if count>=bq then
for k,v in pairs(P)do if v==false then P[k]=nil end end
end
P[who]=math.max(1,math.floor((tonumber(G.JOIN_GRACE_SECONDS)or 0)*30))return true
end
function G.in_grace(aL)if not OF.util.is_host()or aL==nil or aL==0 then return false end
local left=P[O(aL)]return type(left)=="number"and left>0
end
local function bn()if OF.util.asks(OF.gamemodes,"is_running")and(OF.gamemodes.is_running()or OF.gamemodes.is_over())then
return"gm:"..tostring(gGlobalSyncTable.ofGmKey or"")end
if OF.util.asks(OF.speedrun,"state")and OF.speedrun.state()~=OF.speedrun.OFF then
return"run"end
return""end
local a_=""
local function T(kind)return kind~=nil and kind.noAsker==true
end
function G.asking()if asked<=0 then return nil end
return am
end
local function say(roster,aX,bY,seconds,value,a7)if roster==nil then return OF.groups.toast_lobby(aX,bY,seconds,value,a7)end
local aU,bC=OF.notify,0
if aU==nil then return 0 end
for _,entry in ipairs(OF.util.connected_players())do
local g=entry.np~=nil and entry.np.globalIndex or nil
if g~=nil and roster[g]==true and G.roster_seat(entry.localIndex)then
if entry.localIndex==0 then
aU.show(aX,bY,seconds,value,a7)bC=bC+1
elseif OF.util.asks(aU,"send_to")and(type(OF.unowned)=="function"and OF.unowned(aU.send_to,g,aX,bY,seconds,value,a7)or type(OF.unowned)~="function"and aU.send_to(g,aX,bY,seconds,value,a7))then
bC=bC+1
end
end
end
return bC
end
G.say=say
local function av(aV,reason,bD,aM)if not OF.util.is_host()then return end
local current=G.current()
local roster=G.roster(current)
local ax=(current~=nil and G.is_poll(current))and G.poll_result()or nil
local bZ=ax~=nil and G.poll_tally()or nil
local yes,no,cA=0,0,0
if current~=nil then
yes,no=G.tally()cA=needed()end
OF.util.publish("ofVote","")aa=aw*30
local wait=aw
if gGlobalSyncTable.ofVoteWait==wait then wait=wait-1 end
OF.util.publish("ofVoteWait",wait)if current==nil then return end
local J=G.kind(current.kind)
local a2=J~=nil and J.freeText==true
if J~=nil and J.poll then
if not T(J)then
ah[aJ(current.kind,nil,current.question)]=aA*30
end
G.lastPoll=ax
say(roster,"@","good",6,ax or OF.lang.t("Poll closed"))if OF.util.asks(OF.chatlog,"add_system")and ax~=nil then
OF.chatlog.add_system(ax)end
if J.decide~=nil then J.decide(not bD and bZ or{})end
return
end
if not T(J)then
ah[aJ(current.kind,current.target,a2 and current.question or nil)]=aA*30
end
if not aV and J~=nil and J.needsTarget and ai~=nil then
ad[ai]=math.floor(G.FAILED_ASKER_SECONDS*30)end
local name=(J or{}).name or current.kind
if a2 and current.question~=nil and current.question~=""then
name=current.question
end
if bD then
local who=OF.util.presser(aM)if aV then
if who~=nil then
say(roster,"@ passed this vote over the lobby","warn",6,who)else
say(roster,"The host passed this vote over the lobby","warn",6)end
else
if who~=nil then
say(roster,"@ refused this vote over the lobby","warn",6,who)else
say(roster,"The host refused this vote over the lobby","warn",6)end
end
say(roster,"It stood at @ yes and @ no","info",5,yes,no)if aM~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(aM,aV
and OF.lang.t("passed this vote over the lobby")or OF.lang.t("refused this vote over the lobby"))end
OF.actionlog.by_hand(who,aV
and OF.lang.t("passed a vote over the lobby")or OF.lang.t("refused a vote over the lobby"))end
G.closing={yes=yes,no=no,kind=current.kind}if aV then
local kind=G.kind(current.kind)
local aE=current.target~=nil
and OF.util.local_from_global(current.target)or nil
if kind~=nil then kind.pass(aE,current.question)end
say(roster,"Vote passed: @ - @ said yes","good",5,name,yes)if aE~=nil then
OF.recent.note(aE,OF.lang.t("the lobby voted against them"))end
else
local kind=G.kind(current.kind)if kind~=nil and kind.fail~=nil then
kind.fail(current.target~=nil
and OF.util.local_from_global(current.target)or nil,current.question)if bD then return end
if yes+no==0 then
say(roster,kind.tieKeepsFirst and"Nobody answered, so the first one stays"or"Nobody answered, so the other one carries it","info",5)elseif yes==no then
say(roster,kind.tieKeepsFirst and"The lobby was split, so the first one stays"or"The lobby was split, so the other one carries it","info",5)else
say(roster,"The lobby voted the other way","good",4)end
return
end
if a2 and OF.util.asks(OF.chatlog,"add_system")then
OF.chatlog.add_system(OF.lang.fill("the lobby voted no: @",tostring(current.question or"")),
OF.util.asks(OF.actionlog,"auto")and OF.actionlog.BY_THE_ROOM or nil)end
if OF.util.asked_in_chat()then
OF.util.chat(OF.lang.t("The vote did not pass")..(reason and(" - "..reason)or"")..".")end
if yes+no==0 then
say(roster,"Nobody answered: @","info",4,name)else
say(roster,"Vote failed: @ - it needed @","info",4,name,cA)end
end
end
G.close=av
local function refusal(ag,bO,ay,text)if G.is_open()then return"A vote is already running."end
if OF.util.asks(OF.lobbytalk,"poll")then
local cs=OF.lobbytalk.poll()if cs~=nil and(tonumber(cs.left)or 0)>0 then
return"A poll is up - one question at a time."end
end
local kind=G.kind(bO)if ao()>0 and not(kind~=nil and kind.roster)then
return"There is still a wait before the next vote."end
if kind==nil then return"No such vote."end
local roster=kind.roster and G.roster_of(text)or nil
if not T(kind)then
if kind.needsTarget and OF.util.is_host()and(ad[O(ag)]or 0)>0 then
return"Your last vote about a player did not pass - wait a few minutes."end
if a6(network_global_index_from_local(ag))>0 then
return"You asked the last one - give somebody else a turn."end
if(ah[aJ(bO,kind.needsTarget and ay or nil,kind.freeText and text or nil)]or 0)>0 then
return"The lobby has already answered that one."end
end
if kind.freeText and(text==nil or text=="")then
return"Say what the lobby is being asked."end
local N=nil
if kind.needsTarget then
if ay==nil then return"That vote needs somebody to be about."end
N=OF.util.local_from_global(ay)if N==nil then return"That player has left."end
if N==ag then return"You cannot start a vote about yourself."end
if OF.ranks.get(N)>=OF.ranks.get(ag)then
return"You cannot start a vote about somebody ranked above you."end
if b5(N)or bx(N)then
return"That player is already held."end
if G.in_grace(ag)then
return"You joined a moment ago - wait a little before a vote about a player."end
if G.in_grace(N)then
return"That player joined a moment ago - give them a little time."end
end
if not G.has_say(ag)then
return"You are held - you have no say in votes until the sentence ends."end
local free=0
for _,entry in ipairs(OF.util.connected_players())do
if G.has_say(entry.localIndex)then free=free+1 end
end
if free<bT and roster==nil then
return"There are too few people here for a vote."end
if roster~=nil and#G.roll_for(nil,nil,roster)<2 then
return"Too few of the round's players are here."end
if roster==nil and#G.roll_for(N,ag)<2 then
return"Too many people here are away to hold a vote."end
if kind.needsTarget and#G.roll_for(N,ag)<G.PERSON_MIN_VOTERS then
return"A vote about a player needs at least four others here with a say."end
return nil
end
function G.start_here(ae,aj,U,text)if not OF.util.is_host()then return false,"Only the host opens a vote."end
ae=tonumber(ae)or 0
aj=tostring(aj or"")U=tonumber(U)text=text~=nil and G.clean_question(text)or nil
if OF.perms.tier(ae)<OF.perms.required("vote",ae)then
return false,"Your rank cannot start a vote."end
if aj=="poll"and text~=nil and G.is_mode_poll_text(text)and OF.perms.tier(ae)<OF.perms.required("mode_start",ae)then
return false,"Your rank cannot start a vote."end
local no=refusal(ae,aj,U,text)if no~=nil then return false,no end
local kind=G.kind(aj)if T(kind)and ae~=0 then return false,"No such vote."end
if kind.freeText and text~=nil and text~=""and not T(kind)and OF.util.asks(OF.lobbytalk,"may_say")then
local ok,why=OF.lobbytalk.may_say(ae,text)if not ok then return false,why end
end
local aF=U~=nil
and OF.util.local_from_global(U)or nil
local name=aF~=nil and gNetworkPlayers[aF].name or""
local need=G.bar_for_kind(aj,#G.roll_for(aF,ae,kind.roster and G.roster_of(text)or nil))
local bL=network_global_index_from_local(ae)bX={}bN(aj,U,kind.seconds or bf,need,bL,kind.question(name,text))al=0
ai=nil
if not T(kind)then
X[O(ae)]=aQ*30
ai=O(ae)end
a_=bn()return true
end
function G.start(bj,az,text)if not OF.perms.can("vote")then return false,OF.lang.t("Your rank cannot start a vote.")end
if text~=nil then text=G.clean_question(text)end
if G.is_away(0)and OF.util.asks(OF.idle,"mark_back")then
OF.idle.mark_back()end
if ao()>0 then
return false,OF.lang.fill("Wait @s before the next vote.",ao())end
if asked>0 then
return false,OF.lang.t("You are already asking the host.")end
local no=refusal(0,bj,az,text)if no~=nil then return false,OF.lang.t(no)end
local ok,why=OF.net.host_does("votestart",bj,az,text)if OF.util.is_host()then return ok,why end
if not ok then return false,why end
asked=bH*30
am=bj
ak=az
return true,OF.lang.t("Asking the host.")end
function G.cancel(aN)if not OF.perms.can("settings")then
return false,"Your rank cannot do that.","settings"end
if not G.is_open()then return false,OF.lang.t("There is no vote running.")end
if not OF.util.is_host()then return OF.net.host_does("votecancel")end
local a8=G.current()if a8~=nil and a8.asker~=nil
and not T(G.kind(a8.kind))then
X[ai or R(a8.asker)]=nil
end
local roster=G.roster(a8)
OF.util.publish("ofVote","")aa=0
OF.util.publish("ofVoteWait",nil)
local who=OF.util.presser(aN)if who~=nil then
say(roster,"@ called the vote off","warn",5,who)else
say(roster,"The host called the vote off","warn",5)end
if aN~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(aN,OF.lang.t("called the vote off"))end
OF.actionlog.by_hand(who,OF.lang.t("called the vote off"))if OF.util.asked_in_chat()then
OF.util.chat(OF.lang.t("The host called the vote off."))end
return true
end
function G.force(b1,b_)if not OF.perms.can("settings")then
return false,"Your rank cannot do that.","settings"end
if not G.is_open()then return false,OF.lang.t("There is no vote running.")end
if not OF.util.is_host()then
return OF.net.host_does("voteforce",b1 and 1 or 0)end
av(b1 and true or false,"the host decided it",true,b_)return true
end
function G.withdraw(why)if not OF.util.is_host()then return false end
if not G.is_open()then return false end
local a9=G.current()if a9~=nil and a9.asker~=nil
and not T(G.kind(a9.kind))then
X[ai or R(a9.asker)]=nil
end
local roster=G.roster(a9)
OF.util.publish("ofVote","")aa=0
OF.util.publish("ofVoteWait",nil)say(roster,"The vote was withdrawn","warn",5)say(roster,why or"there is nothing left to decide","info",5)return true
end
function G.republish_wait()if not OF.util.is_host()then return false end
if aa<=0 then return false end
local wait=math.ceil(aa/30)if wait<=0 then return false end
OF.util.publish("ofVoteWait",wait)return true
end
local function update()if ab>0 then ab=ab-1 end
if asked>0 then
asked=asked-1
if asked==0 then
am,ak=nil,nil
OF.notify.show("Nobody opened that vote","info",4)end
end
if not OF.util.is_host()then return end
if aa>0 then
aa=aa-1
if aa<=0 and gGlobalSyncTable.ofVoteWait~=nil then
OF.util.publish("ofVoteWait",nil)end
end
for who,left in pairs(X)do
if left<=1 then X[who]=nil else X[who]=left-1 end
end
for what,left in pairs(ah)do
if left<=1 then ah[what]=nil else ah[what]=left-1 end
end
for who,left in pairs(ad)do
if left<=1 then ad[who]=nil else ad[who]=left-1 end
end
for who,left in pairs(P)do
if left~=false then
if left<=1 then P[who]=false else P[who]=left-1 end
end
end
local current=G.current()if current==nil then return end
local kind=G.kind(current.kind)if kind~=nil then
if kind.needsTarget then
if current.target==nil
or OF.util.local_from_global(current.target)==nil then
G.withdraw("the player it was about has left")return
end
if current.asker~=nil
and OF.util.local_from_global(current.asker)==nil then
G.withdraw("the person who asked it has left")return
end
end
if kind.roundScoped and bn()~=a_ then
G.withdraw("the round it was about has ended")return
end
if kind.roster and OF.util.asks(OF.gamemodes,"state")and OF.gamemodes.state()~=OF.gamemodes.OFF then
G.withdraw("a round has started")return
end
end
al=al+1
local yes,no,bP=G.tally()
local ce=needed()if G.is_poll(current)then
local _,b6,left=G.poll_tally()if left==0 and b6>0 then
av(true,"everybody answered")return
end
elseif G.shows_split()then
if yes>=ce then
av(true)return
end
if no>=ce or bP==0 then
av(false,"not enough of the lobby")return
end
else
if bP==0 then
if yes>=ce then av(true)else av(false,"not enough of the lobby")end
return
end
end
if al%30==0 then
local left=((kind~=nil and kind.seconds)or bf)-math.floor(al/30)if left<=0 then
if not G.is_poll(current)and yes>=ce then
av(true)else
av(false,"the time ran out")end
return
end
bN(current.kind,current.target,left,current.need,current.asker,current.question)end
end
hook_event(HOOK_UPDATE,update)hook_event(HOOK_ON_PLAYER_CONNECTED,function(m)if m~=nil then G.note_joined(m.playerIndex)end
end)hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if type(data)=="table"and data.ofp==G.PACKET_ANSWER then G.answer_heard(data)end
end)hook_on_sync_table_change(gGlobalSyncTable,"ofVote",0,function(tag,ct,bE)if OF.util.asks(OF.guard,"repair")and OF.guard.repair("ofVote")then return end
if bE==ct then return end
if bE==nil or bE==""then
aS=nil
bX={}
OF.util.publish_row(0,"ofVoted","")return
end
local current=G.current()if current==nil then return end
if asked>0 and current.kind==am
and(current.target or-1)==(ak or-1)then
asked,am,ak=0,nil,nil
if not OF.util.is_host()and current.kind~=nil and not T(G.kind(current.kind))then
ab=aQ*30
end
end
local id=current.kind.."|"..tostring(current.target).."|"..current.question
if id==aS then return end
aS=id
if not G.in_roster(0,current)then return end
if G.is_poll(current)then
local b7,cn=G.poll_parts(current.question)
OF.notify.show("Poll: @   -   /vote 1 to @","warn",6,b7,#cn)return
end
OF.notify.show("@   -   @ needed","warn",6,G.localize(current),needed())end)hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.asks(OF.net,"register_action")then
OF.net.register_action("voteforce","settings",function(cy,cu)return G.force(tonumber(cu)==1,cy)end)end
if not OF.util.is_host()then return end
if gGlobalSyncTable.ofVote~=nil and gGlobalSyncTable.ofVote~=""then return end
OF.util.publish("ofVote","")end)
function G.poll_hint(current)current=current or G.current()
local _,aY=G.poll_parts(current.question)
local pick=tonumber(G.answer_of(0))if G.is_away(0)then return OF.lang.t("You are away - answering brings you back and counts")end
if pick~=nil and aY[pick]~=nil then
return OF.lang.fill("You picked @ - another number changes it",aY[pick])end
if G.pad_mask()~=0 then
return#aY>=3 and OF.lang.t("D-pad: left 1, up 2, right 3 - one press picks")or OF.lang.t("D-pad: left 1, right 2 - one press picks")end
return OF.lang.fill("/vote 1 to @, or the menu - one press picks",#aY)end
local aO={"left","up","right"}
local bo={G.YES,G.NO}
local aP={"left","right"}G.PAD_ORDER3,G.PAD_ORDER2=aO,aP
local function ba(dir)if dir=="left"then return L_JPAD elseif dir=="up"then return U_JPAD end
return R_JPAD
end
function G.pad_answers()
local raw=gGlobalSyncTable.ofVote
if type(raw)~="string"or raw==""then return 0 end
local current=G.current()if current==nil then return 0 end
local bk=current.kind=="rematch"if current.kind~="playlist"and not bk then return 0 end
local aG=nil
if bk then
aG=bo
else
local _,cv=G.poll_parts(current.question)aG=cv
end
if#aG<2 or#aG>3 then return 0 end
if OF.util.menu_has_screen()then return 0 end
local cE=OF.groups
if bk then
if not G.in_roster(0,current)then return 0 end
elseif cE~=nil and type(cE.vote_sees)=="function"and cE.vote_sees(0)~=true then return 0 end
if cE~=nil and type(cE.in_mode)=="function"and cE.in_mode()then
local cf=OF.gamemodes.state()if cf==OF.gamemodes.ACTIVE or cf==OF.gamemodes.COUNTDOWN then return 0 end
end
if OF.input~=nil and type(OF.input.menu_has_pad)=="function"and OF.input.menu_has_pad()then
return 0
end
return#aG
end
function G.pad_mask()
local n=G.pad_answers()if n==0 then return 0 end
local b8=0
for _,dir in ipairs(n>=3 and aO or aP)do b8=b8|ba(dir)end
return b8
end
function G.pad_step(m)if m==nil or m.playerIndex~=0 then return false end
local I=OF.input
local bQ=I~=nil and I.ballotPressed or 0
if bQ==0 then return false end
local n=G.pad_answers()if n==0 then return false end
for at,dir in ipairs(n>=3 and aO or aP)do
if bQ&ba(dir)~=0 then
I.ballotPressed=0
local current=G.current()
local value=(current~=nil and current.kind=="rematch")and bo[at]or tostring(at)
local ok=G.answer(value)if ok and OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("select",OF.hud.sound_of("vote"))end
return true
end
end
return false
end
local bl={choices={{},{},{},{}},n=0}G.cutVote=bl
function G.cut_kicker(current)
local v=bl
local bs=current.asker
if v.askerWas~=bs or v.kickerWas==nil then
v.askerWas=bs
local cI=bs~=nil and OF.util.local_from_global(bs)or nil
local cB=cI~=nil and gNetworkPlayers[cI]or nil
v.kickerWas=OF.edgeend.UP("Vote")
local aZ=G.kind(current.kind)if aZ~=nil and aZ.roster==true then
v.kickerWas=OF.edgeend.UP(OF.lang.t("Rematch"))elseif aZ~=nil and aZ.noAsker==true then
v.kickerWas=v.kickerWas.." - "..OF.edgeend.UP(OF.lang.t("automatic, next round"))elseif cB~=nil and cB.connected then
v.kickerWas=v.kickerWas.." - "..OF.edgeend.UP(OF.lang.fill("asked by @",OF.util.name_safe(cB.name)))end
end
return v.kickerWas
end
function G.draw_cut(current)
local E=OF.edgeend
local v=bl
local bR=current~=nil and G.kind(current.kind)or nil
v.total=(bR~=nil and bR.seconds)or bf
if current==nil then
v.kicker,v.question,v.n,v.mine,v.voters=E.UP("Vote"),OF.lang.t("Asking the host..."),0,nil,1
v.status=""v.hint,v.seconds="the host opens it",0
return E.vote(v)end
v.seconds=current.seconds or 0
v.ofWord=OF.lang.t("of")
local mine=G.answer_of(0)if G.is_poll(current)then
local b9,bS=G.poll_parts(current.question)
local counts,ca,co=G.poll_tally()v.kicker,v.question=E.UP("Poll"),b9
v.status=G.count_text()v.n=math.min(#bS,#v.choices)for i=1,v.n do
local cC=v.choices[i]cC.label,cC.count,cC.tone=tostring(i).."  "..bS[i],counts[i]or 0,nil
end
v.voters=(ca or 0)+(co or 0)v.mine=tonumber(mine)v.hint=G.poll_hint(current)return E.vote(v)end
local yes,no,cp=G.tally()
local split=G.shows_split()
local C=OF.edge
v.kicker,v.question,v.n=G.cut_kicker(current),G.localize(current),2
v.status=G.count_text()v.choices[1].label,v.choices[1].count,v.choices[1].tone=E.UP("Yes"),split and yes or nil,E.GOOD
v.choices[2].label,v.choices[2].count,v.choices[2].tone=E.UP("No"),split and no or nil,C.RED
v.voters=yes+no+cp
v.mine=(mine==G.YES and 1)or(mine==G.NO and 2)or nil
if current.target~=nil and current.target==network_global_index_from_local(0)then
v.hint=OF.lang.t("This one is about you")elseif G.is_away(0)then
v.hint=OF.lang.t("You are away - answering brings you back and counts")elseif mine==""and G.pad_mask()~=0 then
v.hint=OF.lang.fill("D-pad: left yes, right no   -   @ needed",needed())elseif mine==G.YES then
v.hint=OF.lang.fill("You voted yes   -   @ needed",needed())elseif mine==G.NO then
v.hint=OF.lang.fill("You voted no   -   @ needed",needed())else
v.hint=OF.lang.fill("/yes   or   /no   -   @ needed",needed())end
return E.vote(v)end
local function cw()
local current=G.current()if OF.util.menu_has_screen()then return end
if current==nil then
if asked<=0 then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)return G.draw_cut(nil)end
if not G.in_roster(0,current)then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)return G.draw_cut(current)end
hook_event(HOOK_ON_HUD_RENDER,cw,{group="any"})hook_event(HOOK_BEFORE_MARIO_UPDATE,G.pad_step,{group="VOTE",seat=OF.LOCAL_MARIO,ballot=true})
local function bb(panel,value)
local text,r,g,b
if value==G.YES then
text,r,g,b=OF.lang.t("Yes"),120,255,120
else
text,r,g,b=OF.lang.t("No"),255,140,90
end
local built=panel.row(text,r,g,b,function()
OF.util.report(G.answer(value))end)
local mine=G.answer_of(0)if G.is_away(0)then
if mine==value then
built=panel.with_right(built,OF.lang.t("not counted"))end
return panel.with_help(built,OF.lang.t("you are away - pressing this brings you back and counts it"))end
if mine==value then
return panel.with_help(panel.with_right(built,OF.lang.t("your vote")),
OF.lang.t("this is how you voted - pressing it again is refused"))end
if mine==""then
return panel.with_help(built,OF.lang.t("counts your answer - you can change it while the question is up"))end
return panel.with_help(panel.with_right(built,OF.lang.t("changes it")),
OF.lang.t("changes the answer you have already given"))end
function G.round_rows(panel)
local rows={}if OF.util.asks(OF.lobbytalk,"endmode_rows")then
for _,r in ipairs(OF.lobbytalk.endmode_rows(panel))do table.insert(rows,r)end
end
local current=G.current()if current~=nil and not G.in_roster(0,current)and not OF.util.is_host()then
current=nil
end
if current~=nil then
local cb=panel.row(OF.lang.t("Answer the open vote..."),255,255,255,function()panel.go("vote")end)if OF.util.asks(panel,"with_pulse")then cb=panel.with_pulse(cb,true)end
table.insert(rows,panel.with_help(panel.with_right(cb,G.count_text()),
OF.lang.t("a question is open - answer it, or read who has not")))return rows
end
if G.asking()~=nil then
table.insert(rows,panel.label_row(OF.lang.t("Asking the host...")))return rows
end
if ao()>0 then
table.insert(rows,panel.label_row(OF.lang.fill("The lobby's wait: @s before the next question",ao())))end
local bF=a6(network_global_index_from_local(0))if bF>0 then
table.insert(rows,panel.label_row(OF.lang.fill("Your own turn comes back in @s",math.ceil(bF/30))))end
table.insert(rows,panel.label_row(
OF.lang.t("To vote about a player, open them first.")))table.insert(rows,panel.with_help(panel.gated_row("mode_start",OF.lang.t("+ Poll the lobby on the next mode"),120,255,120,function()
local text,why=G.mode_poll_text()if text==nil then OF.util.report(false,why)return end
OF.util.report(G.start("poll",nil,text))end),
OF.lang.t("three modes at random - everybody picks one, the winner is said to all")))table.insert(rows,panel.label_row(OF.lang.t("Anything else: type /vote and the question, in chat.")))table.insert(rows,panel.label_row(OF.lang.t("Your own poll: /vote question | answer | another")))table.insert(rows,panel.label_row(OF.lang.t("One question at a time, never the same one twice.")))return rows
end
function G.build_page(panel)
local rows={}
local current=G.current()if current~=nil then
local yes,no,cq=G.tally()
local cc=OF.util.gold()table.insert(rows,panel.with_right(panel.label_row(G.localize(current),cc.r,cc.g,cc.b),
OF.lang.fill("@s",current.seconds)))if G.is_poll(current)then
local _,cr=G.poll_parts(current.question)
local counts=G.poll_tally()
local mine=tonumber(G.answer_of(0))for i,a in ipairs(cr)do
local pick=tostring(i)
local built=panel.row(tostring(i).."  "..a,255,255,255,function()
OF.util.report(G.answer(pick))end)built=panel.with_right(built,(mine==i)and OF.lang.fill("your pick - @",counts[i]or 0)or tostring(counts[i]or 0))table.insert(rows,panel.with_help(built,OF.lang.t("picks this answer - another row changes it")))end
elseif current.target~=nil
and current.target==network_global_index_from_local(0)then
table.insert(rows,panel.label_row(OF.lang.t("This one is about you.")))elseif not G.in_roster(0,current)then
table.insert(rows,panel.label_row(OF.lang.t("This one is for the players of the last round.")))elseif not G.has_say(0)then
table.insert(rows,panel.label_row(OF.lang.t("You are held - you have no say in votes until the sentence ends.")))else
table.insert(rows,bb(panel,G.YES))table.insert(rows,bb(panel,G.NO))end
if G.is_poll(current)then
local _,bG,left=G.poll_tally()table.insert(rows,panel.label_row(OF.lang.fill("@ of @ answered - it closes when all have",bG,bG+left)))elseif G.shows_split()then
table.insert(rows,panel.label_row(OF.lang.fill("@ yes, @ no",yes,no)))table.insert(rows,panel.label_row(OF.lang.fill("@ yet to answer, and @ needed",cq,needed())))else
table.insert(rows,panel.label_row(G.count_text()))table.insert(rows,panel.label_row(OF.lang.fill("@ needed, and the split is held back until it closes",needed())))end
local bd=G.asked_by(current)if bd~=nil then
table.insert(rows,panel.label_row(OF.lang.fill("Asked by @",
OF.util.name_safe(gNetworkPlayers[bd].name))))end
local away=G.away_count()if away>0 then
table.insert(rows,panel.label_row(OF.lang.fill("@ away, and away players were not asked",away)))end
local kind=G.kind(current.kind)if kind~=nil and kind.fail~=nil and kind.tieKeepsFirst then
table.insert(rows,panel.label_row(OF.lang.t("A tie keeps the first one - both answers pick a round.")))elseif kind~=nil and kind.fail~=nil then
table.insert(rows,panel.label_row(OF.lang.t("A tie hands it to the other one - both answers pick a round.")))elseif kind~=nil and kind.needsTarget then
table.insert(rows,panel.label_row(OF.lang.fill("A vote about a player needs @ % yes of those with a say.",G.PERSON_BAR_PERCENT)))table.insert(rows,panel.label_row(OF.lang.fill("If it passes, the freeze lifts itself after @ minutes.",G.VOTE_JAIL_MINUTES)))else
table.insert(rows,panel.label_row(OF.lang.t("A tie does not pass. The bar is more than half.")))end
table.insert(rows,panel.gated_row("settings",OF.lang.t("Pass it now"),120,255,120,
function()OF.util.report(G.force(true,0))end))table.insert(rows,panel.gated_row("settings",OF.lang.t("Refuse it now"),255,140,90,
function()OF.util.report(G.force(false,0))end))table.insert(rows,panel.gated_row("settings",OF.lang.t("Call it off"),180,180,180,
function()OF.util.report(G.cancel(0))end))table.insert(rows,panel.back_row("players"))return rows
end
if G.asking()~=nil then
table.insert(rows,panel.label_row(OF.lang.t("Asking the host...")))table.insert(rows,panel.back_row("players"))return rows
end
table.insert(rows,panel.label_row(OF.lang.t("Nothing is being voted on.")))for _,r in ipairs(G.round_rows(panel))do
if OF.util.plain(tostring(r.text or""))~=OF.lang.t("+ Poll the lobby on the next mode")then
table.insert(rows,r)end
end
table.insert(rows,panel.back_row("players"))return rows
end
hook_chat_command("vote","<words> - ask the lobby anything, or endmode / skip / jail / cancel",function(bp)bp=bp or""if bp==""then
local current=G.current()if current==nil then
OF.util.chat(OF.lang.t("Nothing is being voted on. Try /vote skip."))return true
end
OF.util.chat(G.localize(current).."  "..G.count_text().."   -  "..OF.lang.fill("@ needed",needed()).."   -  "..OF.lang.t("/yes or /no"))return true
end
if bp=="help"then
OF.util.chat(OF.lang.t("Anything after /vote is the question the lobby is asked."))
OF.util.chat(OF.lang.t("A poll: /vote the question | one answer | another (up to four)."),nil,{more=true})
OF.util.chat(OF.lang.t("endmode, skip, jail <name>, cancel, pass and refuse are the words that mean something else."),nil,{more=true})return true
end
local word,rest=string.match(bp,"^(%S+)%s*(.*)$")word=string.lower(word or"")if G.is_poll()and tonumber(word)~=nil and rest==""then
OF.util.report(G.answer(word))return true
end
if string.find(bp,"|",1,true)~=nil then
local parts={}for piece in string.gmatch(bp.."|","([^|]*)|")do parts[#parts+1]=piece end
local cd=table.remove(parts,1)
local text,why=G.pack_poll(cd,parts)if text==nil then OF.util.chat(OF.lang.t(why))return true end
OF.util.report(G.start("poll",nil,text))return true
end
if word=="cancel"then
OF.util.report(G.cancel(0))return true
end
if word=="pass"then
OF.util.report(G.force(true,0))return true
end
if word=="refuse"then
OF.util.report(G.force(false,0))return true
end
if word=="endmode"or(word=="skip"and OF.gamemodes~=nil
and OF.gamemodes.state()==OF.gamemodes.ACTIVE)then
if OF.util.asks(OF.lobbytalk,"chat_endmode")then
return OF.lobbytalk.chat_endmode()end
return true
end
if word=="skip"then
OF.util.report(G.start("skip"))return true
end
if word=="jail"then
local target=OF.util.find_player_by_name(rest)if target~=nil and OF.util.players_named(rest)>1 then
OF.util.chat(OF.lang.fill("More than one player is called '@' - type more of the name.",tostring(rest)),"warn")return true
end
if target~=nil then
OF.util.report(G.start("jail",network_global_index_from_local(target)))return true
end
end
OF.util.report(G.start("ask",nil,bp))return true
end)hook_chat_command("yes","- vote yes",function()
OF.util.report(G.answer(G.YES))return true
end)hook_chat_command("no","- vote no",function()
OF.util.report(G.answer(G.NO))return true
end)
