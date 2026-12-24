OF=OF or{}
OF.jail=OF.jail or{}
local G=OF.jail
G.PACKET="jail"G.PACKET_ASK="jailask"
local ab="ban_"G.SENTENCES={{key="timeout",name="Frozen",short="frozen",reason="Frozen by the host",frozen=true,muted=false,moon=false,blind=false,},{key="moon",name="Moon jail",short="on the moon",reason="Sent to the moon",frozen=true,muted=false,moon=true,blind=false,},{key="silence",name="Silent freeze",short="frozen and muted",reason="Frozen and muted by the host",frozen=true,muted=true,moon=false,blind=false,},{key="void",name="The void",short="in the void",reason="Banished by the host",frozen=true,muted=true,moon=true,blind=true,},}
function G.sentence_known(key)for _,entry in ipairs(G.SENTENCES)do
if entry.key==key then return true end
end
return false
end
function G.sentence(key)for _,entry in ipairs(G.SENTENCES)do
if entry.key==key then return entry end
end
return G.SENTENCES[1]end
function G.max_sentence()
local best=G.SENTENCES[1]
local most=-1
for _,entry in ipairs(G.SENTENCES)do
local parts=0
if entry.frozen then parts=parts+1 end
if entry.muted then parts=parts+1 end
if entry.moon then parts=parts+1 end
if entry.blind then parts=parts+1 end
if parts>=most then
most=parts
best=entry
end
end
return best
end
G.REASONS={{key="none",text="No reason given"},{key="spam",text="Spamming the chat"},{key="language",text="Language"},{key="harass",text="Going after another player"},{key="grief",text="Griefing the lobby"},{key="cheat",text="Cheating in a race"},{key="asked",text="Would not stop when asked"},}
function G.reason_text(key)for _,entry in ipairs(G.REASONS)do
if entry.key==key then return entry.text end
end
return G.REASONS[1].text
end
function G.reason_key(key)for _,entry in ipairs(G.REASONS)do
if entry.key==key then return key end
end
return"none"end
function G.next_reason(key)for i,entry in ipairs(G.REASONS)do
if entry.key==key then
return G.REASONS[(i%#G.REASONS)+1].key
end
end
return G.REASONS[1].key
end
function G.now()
local value=tonumber(OF.util.optional("get_time",0))if value==nil or value~=value then return 0 end
return math.floor(value)end
function G.until_text(aW)aW=tonumber(aW)or 0
if aW<=0 then return"forever"end
local now=G.now()if now<=0 then return"until the host lifts it"end
local left=aW-now
if left<=0 then return"over"end
if left<3600 then return G.left_text(left)end
if left<86400 then
return string.format("%.0fh",math.ceil(left/3600))end
return string.format("%.0fd",math.ceil(left/86400))end
local frames=0
function G.left_text(seconds)seconds=math.max(0,math.floor(seconds))if seconds<60 then return string.format("%.0fs",seconds)end
return string.format("%.0fm %02.0fs",math.floor(seconds/60),seconds%60)end
local a2=120
function G.minutes_for(sentence,cJ)
local wanted=tonumber(cJ)if wanted==nil then wanted=sentence.minutes or 0 end
if wanted~=wanted then return 0 end
wanted=math.floor(wanted)if wanted<0 then return 0 end
if wanted>a2 then return a2 end
return wanted
end
G.active=false
G.reason=""G.sentenceKey="timeout"G.frozen=false
G.moon=false
G.blind=false
G.moonY=nil
G.case=nil
G.endsIn=nil
local function bR()G.active=false
G.reason=""G.frozen=false
G.moon=false
G.blind=false
G.moonY=nil
G.case=nil
G.endsIn=nil
if OF.util.asks(OF.util,"stand_up")then OF.util.stand_up()end
end
function G.apply_local(bS,reason,cK,case)
local groups=OF.groups
if groups~=nil and groups.leave_me~=nil and groups.mine()~=groups.FREE then
groups.leave_me("kick")end
local sentence=G.sentence(bS)G.active=true
G.sentenceKey=sentence.key
G.reason=reason or sentence.reason
G.frozen=sentence.frozen
G.moon=sentence.moon
G.blind=sentence.blind
G.moonY=nil
G.case=(case~=nil and case~="")and tostring(case)or nil
local cT=tonumber(cK)or 0
G.endsIn=(cT>0)and math.floor(cT*60*30)or nil
if sentence.moon then
OF.powerups.moon(gMarioStates[0])G.moonY=gMarioStates[0].pos.y
end
OF.notify.voiceNext=G.SILENT
OF.notify.show(G.reason,"crit",8)
OF.notify.voiceNext=nil
G.voiceDue=G.VOICE_DELAY
OF.chatlog.add_system(OF.lang.fill("jailed: @",G.reason))play_sound(SOUND_MENU_CAMERA_BUZZ,gMarioStates[0].marioObj.header.gfx.cameraToObject)end
G.VOICE="gameover"G.SILENT="none"G.VOICE_DELAY=20
G.voiceDue=nil
function G.say_game_over()if not OF.util.asks(OF.sounds,"say")then return false end
return OF.sounds.say(G.VOICE,nil,true)end
function G.voice_tick()if G.voiceDue==nil then return false end
G.voiceDue=G.voiceDue-1
if G.voiceDue>0 then return false end
G.voiceDue=nil
return G.say_game_over()end
function G.release_local()if not G.active then return end
bR()
OF.notify.show("You are free to move again","good",5)
OF.chatlog.add_system(OF.lang.t("released from jail"))end
G.sentenced=G.sentenced or{}G.forged=G.forged or 0
G.ends=G.ends or{}G.voidByBan=G.voidByBan or{}G.voidBanId=G.voidBanId or{}
function G.void_ban_id(bb)return G.voidBanId[bb]or OF.util.player_id(bb)end
function G.time_left(b7)if not OF.util.is_host()then return nil end
local at=G.ends[b7]if at==nil then return nil end
return math.max(0,math.floor((at-frames)/30))end
function G.repair_row(al)if not OF.util.is_host()then return false end
if al==nil or al<=0 then return false end
local row=gPlayerSyncTable[al]if row==nil then return false end
local wanted=G.sentenced[al]
local now=row.ofJailed
if wanted==nil and(now==nil or now=="")then return false end
if now==wanted then return false end
OF.util.publish_row(al,"ofJailed",wanted or"")G.forged=G.forged+1
local dB=gNetworkPlayers[al]
OF.guard.tell(
OF.lang.fill("Somebody tried to jail @. Put back. /kick removes them.",
OF.util.plain(dB~=nil and dB.name or"somebody")),"Somebody is jailing people who were not sentenced",8)return true
end
function G.forget_sentence(aw)G.sentenced[aw]=nil
G.ends[aw]=nil
G.voidByBan[aw]=nil
G.voidBanId[aw]=nil
end
G.HOST_IS_SAFE="The host cannot be locked out of their own lobby."
function G.protects(bd)if bd==nil then return false end
return OF.util.is_host_player(bd)end
function G.protects_id(a5)if a5==nil or a5==""then return false end
if not OF.util.is_host()then return false end
return OF.util.player_id(0)==a5
end
local function aC(kind,name,detail)if not OF.util.asks(OF.trouble,"open_case")then return nil end
return OF.trouble.open_case(kind,name,detail)end
local function ah(code)if not OF.util.asks(OF.trouble,"case_suffix")then return""end
return OF.trouble.case_suffix(code)end
function G.already_serves(bf,key,cU)if G.sentenced[bf]~=key then return false end
local ends=G.ends[bf]if(cU or 0)<=0 then return ends==nil end
if ends==nil then return false end
return math.abs((ends-frames)-cU*60*30)<60*30
end
function G.punish(O,bT,reason,cL,case)if not OF.perms.can("jail")then return false,"Your rank cannot do that.","jail"end
if G.protects(O)then return false,G.HOST_IS_SAFE end
if O==0 then return false,"You cannot jail yourself."end
local cV=gNetworkPlayers[O]if cV==nil or not cV.connected then return false,"That player has left."end
local sentence=G.sentence(bT)
local aI=G.minutes_for(sentence,cL)
local bU=network_global_index_from_local(O)if not OF.util.is_host()then
OF.util.send_to_host({ofp=G.PACKET_ASK,who=bU,sent=sentence.key,mins=aI,})return true
end
if case==nil then
case=aC(sentence.short,cV.name,reason or sentence.reason)end
local actor=OF.notify.deed_take()
OF.util.send_to_player(O,{ofp=G.PACKET,act="hold",sent=sentence.key,why=reason or sentence.reason,mins=aI,case=case,})if sentence.muted and not(OF.util.asks(OF.mute,"is_muted")and OF.mute.is_muted(O))then
OF.mute.set(O,true,true,nil,"sentence",0,case)end
G.sentenced[O]=sentence.key
G.ends[O]=(aI>0)and(frames+aI*60*30)or nil
G.remember_sentence(O,sentence.key,aI)
OF.util.publish_row(O,"ofJailed",sentence.key)
local br=OF.lang.fill("@ is now @.",OF.util.name_safe(cV.name),sentence.short)if aI>0 then
br=br.." "..OF.lang.fill("It lifts itself in @ minute(s).",aI)end
br=br..ah(case)if OF.util.asked_in_chat()then
OF.util.chat(br,"warn")G.say_game_over()else
OF.notify.voiceNext=G.VOICE
OF.notify.show(br,"crit")
OF.notify.voiceNext=nil
end
OF.chatlog.add_system(OF.lang.fill("jailed @",cV.name).." ("..sentence.key..(aI>0 and string.format(", %.0f min",aI)or"")..")"..ah(case))
OF.notify.deed_said(actor,"jail",O)return true
end
function G.mute_is_sentence(b8)if not(OF.util.asks(OF.mute,"record"))then return true end
local id=OF.util.player_id(b8)if id==nil then return true end
local dn=OF.mute.record(id)if dn==nil then return true end
return dn.source=="sentence"end
function G.holds_mute(b9)
local sentence=G.sentence_of(b9)return sentence~=nil and sentence.muted==true
end
function G.release(J,bD)if not OF.perms.can("jail")then return false,"Your rank cannot do that.","jail"end
local dr=gNetworkPlayers[J]if dr==nil then return false,"That player has left."end
if not OF.util.is_host()then
OF.util.send_to_host({ofp=G.PACKET_ASK,act="free",who=network_global_index_from_local(J),home=bD and 1 or 0,})return true
end
OF.util.send_to_player(J,{ofp=G.PACKET,act="free"})
local actor=OF.notify.deed_take()if G.mute_is_sentence(J)then OF.mute.set(J,false,true)end
G.sentenced[J]=nil
G.ends[J]=nil
G.voidByBan[J]=nil
G.voidBanId[J]=nil
G.forget_stored_sentence(J)
OF.util.publish_row(J,"ofJailed","")if bD then
OF.net.warp_player(network_global_index_from_local(J),LEVEL_CASTLE_GROUNDS,1,0)end
local cF=OF.lang.fill("@ has been released.",OF.util.name_safe(dr.name))if OF.util.asked_in_chat()then
OF.util.chat(cF)else
OF.notify.show(cF,"good")end
OF.chatlog.add_system(OF.lang.fill("released @",dr.name))
OF.notify.deed_said(actor,"free",J)return true
end
function G.is_jailed(ca)
local s=gPlayerSyncTable[ca]if s==nil or s.ofJailed==nil then return false end
return s.ofJailed~=""end
function G.held(aJ)if aJ==nil then return false end
if OF.util.is_host()and G.sentenced[aJ]~=nil then return true end
return G.is_jailed(aJ)end
function G.sentence_of(cb)
local s=gPlayerSyncTable[cb]if s==nil or s.ofJailed==nil or s.ofJailed==""then return nil end
return G.sentence(s.ofJailed)end
function G.say_who_is_serving()if not OF.perms.can("jail")then
return false,"Your rank cannot do that.","jail"end
local cu=false
for _,entry in ipairs(OF.util.connected_players())do
local sentence=G.sentence_of(entry.localIndex)if sentence~=nil then
if not cu then
OF.util.chat(OF.lang.t("Serving a sentence right now:"))cu=true
end
local left=G.time_left(entry.localIndex)
local line=OF.util.name_safe(entry.np.name).." - "..sentence.short
if left~=nil then
line=line.."  "..G.left_text(left).." left"end
OF.util.chat(line,nil,{more=true})end
end
if not cu then
OF.util.chat(OF.lang.t("Nobody is serving anything."))elseif not OF.util.is_host()then
OF.util.chat(OF.lang.t("How long is left is the host's to see."),nil,{more=true})end
return true
end
local aa="sent_"
local bz="1|"
local cv="2|"
local function bE(value)value=tostring(value or"")
local made,cw,b_,dd=string.match(value,"^2|(%-?%d+)|(%-?%d+)|([%w_]*)|(.*)$")if made~=nil then
return{made=tonumber(made)or 0,expires=tonumber(cw)or 0,reason=b_~=""and b_ or"none",name=OF.util.storage_text_read(dd),}end
local b0,reason,name=string.match(value,"^1|(%-?%d+)|([%w_]*)|(.*)$")if b0~=nil then
return{made=0,expires=tonumber(b0)or 0,reason=reason~=""and reason or"none",name=OF.util.storage_text_read(name),}end
return{made=0,expires=0,reason="none",name=OF.util.storage_text_read(value)}end
local function bx(name,cM,reason)return cv..string.format("%.0f",math.max(0,G.now())).."|"..string.format("%.0f",math.floor(tonumber(cM)or 0)).."|"..G.reason_key(reason).."|"..OF.util.storage_text(name)end
local function a6(bF)
local key=OF.util.storage_key(ab,bF)if not OF.store.exists(key)then return nil end
local entry=bE(OF.store.load(key,""))entry.id=bF
entry.key=key
if entry.expires<=0 then return entry end
local now=G.now()if now<=0 then return entry end
if entry.expires>now then return entry end
OF.store.remove(key)return nil
end
function G.is_banned(bG)if bG==nil then return false end
return a6(bG)~=nil
end
function G.ban_entry(bH)if bH==nil then return nil end
return a6(bH)end
G.BAN_LENGTHS={{key="hour",name="for an hour",minutes=60},{key="day",name="for a day",minutes=1440},{key="week",name="for a week",minutes=10080},{key="forever",name="forever",minutes=0},}
function G.ban_length(key)for _,entry in ipairs(G.BAN_LENGTHS)do
if entry.key==key then return entry end
end
return G.BAN_LENGTHS[#G.BAN_LENGTHS]end
function G.next_ban_length(key)for i,entry in ipairs(G.BAN_LENGTHS)do
if entry.key==key then
return G.BAN_LENGTHS[(i%#G.BAN_LENGTHS)+1].key
end
end
return G.BAN_LENGTHS[1].key
end
local aD=525600
function G.expiry_for(cN)
local wanted=tonumber(cN)if wanted==nil or wanted~=wanted then return 0 end
wanted=math.floor(wanted)if wanted<=0 then return 0 end
if wanted>aD then wanted=aD end
local now=G.now()if now<=0 then return 0 end
return now+wanted*60
end
function G.is_name_ban(bI)return bI~=nil and string.sub(bI,1,2)=="nm"end
function G.name_match(bg)
local de=gNetworkPlayers[bg]if de==nil or de.name==nil or de.name==""then return nil end
local id=OF.util.player_id(bg)
local wanted=string.lower(de.name)for _,entry in ipairs(G.ban_list())do
if entry.id~=id and string.lower(entry.name)==wanted then
return entry
end
end
return nil
end
function G.ban_list()
local list={}
local all=OF.store.load_prefix(ab)if all==nil then return list end
for key,value in pairs(all)do
if string.sub(key,1,#ab)==ab then
local id=OF.util.storage_unescape(string.sub(key,#ab+1))
local entry=bE(value)entry.id=id
if a6(id)~=nil then table.insert(list,entry)end
end
end
table.sort(list,function(a,b)
local bJ=a.expires<=0
local bK=b.expires<=0
if bJ~=bK then return bK end
if not bJ and a.expires~=b.expires then
return a.expires<b.expires
end
return a.name<b.name
end)return list
end
local function a3(label,cO,bV)if bV then
OF.notify.show("Banned @ - it lands on their return","crit",6,label)return
end
OF.notify.show("Banned @ @","crit",6,label,G.until_text(cO))end
local function bs(cP,key,name)return bz..string.format("%.0f",math.floor(tonumber(cP)or 0)).."|"..tostring(key or"timeout").."|"..OF.util.storage_text(name or"?")end
local function bA(value)
local b1,key,name=string.match(tostring(value or""),"^1|(%-?%d+)|([%w_]*)|(.*)$")if b1==nil then return nil end
return{expires=tonumber(b1)or 0,key=key~=""and key or"timeout",name=OF.util.storage_text_read(name),}end
function G.stored_sentence(a7)if a7==nil or not OF.util.is_host()then return nil end
local key=OF.util.storage_key(aa,a7)if not OF.store.exists(key)then return nil end
local entry=bA(OF.store.load(key,""))if entry==nil then
OF.store.remove(key)return nil
end
local now=G.now()if entry.expires>0 and now>0 and entry.expires<=now then
OF.store.remove(key)return nil
end
entry.id=a7
return entry
end
function G.stored_minutes(entry)if entry==nil then return 0 end
if(tonumber(entry.expires)or 0)<=0 then return 0 end
local now=G.now()if now<=0 then return 0 end
local left=entry.expires-now
if left<=0 then return 0 end
return math.ceil(left/60)end
function G.remember_sentence(bh,bW,aX)if not OF.util.is_host()then return false end
aX=tonumber(aX)or 0
local id=OF.util.player_id(bh)if id==nil then return false end
local b2=0
if aX>0 then
local now=G.now()if now>0 then b2=now+math.floor(aX*60)end
end
local dC=gNetworkPlayers[bh]return OF.util.store(OF.util.storage_key(aa,id),
OF.util.storage_value(bs(b2,bW,dC~=nil and dC.name or"?")))end
function G.forget_stored_sentence(bi,cx)if not OF.util.is_host()then return false end
local id=cx
if id==nil and bi~=nil then id=OF.util.player_id(bi)end
if id==nil then return false end
return OF.store.remove(OF.util.storage_key(aa,id))end
function G.forget_all_stored_sentences()if not OF.util.is_host()then return 0 end
local all=OF.store.load_prefix(aa)if all==nil then return 0 end
local dp={}for key in pairs(all)do
if string.sub(key,1,#aa)==aa then
table.insert(dp,key)end
end
local bt=0
for _,key in ipairs(dp)do
if OF.store.remove(key)then bt=bt+1 end
end
return bt
end
function G.ban(R,b3,ad)if not OF.perms.can("ban")then return false,"Your rank cannot do that.","ban"end
if not OF.util.is_host()then
if R==0 then return false,"You cannot ban yourself."end
local who=network_global_index_from_local(R)if who==nil then return false,"They have left the lobby."end
return OF.net.host_does("banask",who,tonumber(b3)or 0,tostring(ad or"none"))end
if G.protects(R)then return false,G.HOST_IS_SAFE end
if R==0 then return false,"You cannot ban yourself."end
local id=OF.util.player_id(R)
local cW=gNetworkPlayers[R]if id==nil or cW==nil then return false,"That player has no stable id."end
local aY=G.expiry_for(b3)ad=G.reason_key(ad)if not OF.util.store(OF.util.storage_key(ab,id),bx(cW.name,aY,ad))then
return false,"The ban could not be saved, so nobody was banned."end
local detail=G.until_text(aY)if ad~="none"then
detail=detail..", "..G.reason_text(ad)end
local case=aC("banned",cW.name,detail)
local actor=OF.notify.deed_take()
local bL=OF.lang.t("You are banned from this lobby")if ad~="none"then
bL=bL.." - "..G.reason_text(ad)end
bL=bL..ah(case)if OF.util.report(G.punish(R,"void",bL,nil,case))then
G.voidByBan[R]=true
G.voidBanId[R]=OF.util.player_id(R)end
a3(OF.util.name_safe(cW.name),aY,false)G.say_what_it_is_on(id)
OF.chatlog.add_system(OF.lang.fill("banned @",cW.name).." ("..G.until_text(aY)..", "..ad..")"..ah(case))
OF.notify.deed_said(actor,"ban",R)return true
end
function G.say_what_it_is_on(cy)if not G.is_name_ban(cy)then return false end
OF.notify.show("That ban is on the name - a rename walks past it","warn",6)return true
end
function G.ban_absent(ag,name,b4,ak)if not OF.perms.can("ban")then return false,"Your rank cannot do that.","ban"end
if not OF.util.is_host()then
if ag==nil or ag==""then
return false,"That player has no stable id."end
return OF.net.host_does("banabsentask",tonumber(b4)or 0,nil,tostring(ak or"none").."|"..tostring(ag).."|"..tostring(name or""))end
if ag==nil or ag==""then
return false,"That player has no stable id."end
if G.protects_id(ag)then return false,G.HOST_IS_SAFE end
if G.is_banned(ag)then return false,"They are already banned."end
local label=OF.util.storage_value(name)if label==""then label=ag end
local aZ=G.expiry_for(b4)ak=G.reason_key(ak)if not OF.util.store(OF.util.storage_key(ab,ag),bx(label,aZ,ak))then
return false,"The ban could not be saved, so nobody was banned."end
local detail=G.until_text(aZ)if ak~="none"then
detail=detail..", "..G.reason_text(ak)end
local case=aC("banned",label,detail)a3(label,aZ,true)G.say_what_it_is_on(ag)
OF.chatlog.add_system(OF.lang.fill("banned @",label).." "..OF.lang.t("(had already left)").." ("..G.until_text(aZ)..", "..ak..")"..ah(case))return true
end
function G.amnesty(aK)if not OF.perms.can("jail")then
return false,"Your rank cannot do that.","jail"end
if not OF.util.is_host()then
return false,"Only the host can lift everything."end
local bj=0
for _,entry in ipairs(OF.util.connected_players())do
local li=entry.localIndex
local had=false
if G.is_jailed(li)then
if OF.util.report(G.release(li,false))then had=true end
end
if OF.util.asks(OF.mute,"is_muted")and OF.mute.is_muted(li)then
OF.mute.set(li,false,true)had=true
end
if OF.util.asks(OF.speedrun,"chose_out")and OF.speedrun.chose_out(li)and not OF.speedrun.muted_out(li)then
OF.speedrun.set_excluded(li,false)had=true
end
if had then bj=bj+1 end
end
local filed=0
if OF.util.asks(OF.mute,"forget_all_stored")then
filed=OF.mute.forget_all_stored()end
filed=filed+G.forget_all_stored_sentences()
local who=OF.util.presser(aK)if who~=nil then
OF.notify.send_all("@ lifted everything","good",5,who)else
OF.notify.send_all("The host lifted everything","good",5)end
if aK~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(aK,
OF.lang.t("lifted every mute and sentence"))end
OF.notify.show("Everything lifted: @ player(s) are clear","good",5,bj)if filed>0 then
OF.notify.show("@ record(s) for people who are not here, cleared too","good",5,filed)end
OF.chatlog.add_system(OF.lang.fill("lifted everything from @ player(s)",bj),who)return true
end
function G.clear_player(T)if not OF.perms.can("jail")then return false,"Your rank cannot do that.","jail"end
local df=gNetworkPlayers[T]if df==nil or not df.connected then return false,"That player has left."end
local id=OF.util.player_id(T)
local aH={}if id~=nil and G.is_banned(id)then
if OF.perms.can("ban")then
if OF.util.report(G.unban(id))then
table.insert(aH,"the ban")end
else
OF.notify.show("The ban list is the host's - ask them to lift it","bad",5)end
end
if G.is_jailed(T)then
if OF.util.report(G.release(T,true))then
table.insert(aH,"the sentence")end
end
if OF.util.asks(OF.mute,"is_muted")and OF.mute.is_muted(T)then
if OF.util.report(OF.mute.set(T,false))then
table.insert(aH,"the mute")end
end
if OF.util.asks(OF.speedrun,"chose_out")and OF.speedrun.chose_out(T)and not OF.speedrun.muted_out(T)then
OF.speedrun.set_excluded(T,false)table.insert(aH,"sitting out races")end
if#aH==0 then
return false,"There is nothing on them to take off."end
OF.notify.show("Took @ off @","good",5,table.concat(aH,", "),OF.util.name_safe(df.name))
OF.notify.send_to(network_global_index_from_local(T),"That was a mistake - you are clear","good",6)
OF.chatlog.add_system(OF.lang.fill("took everything off @",df.name))return true
end
function G.unban(aL)if not OF.perms.can("ban")then return false,"Your rank cannot do that.","ban"end
if not OF.util.is_host()then
return OF.net.host_does("unbanask",nil,nil,tostring(aL or""))end
OF.store.remove(OF.util.storage_key(ab,aL))for _,entry in ipairs(OF.util.connected_players())do
local cz=entry.localIndex
local matches=OF.util.player_id(cz)==aL
local bu=G.sentence_of(cz)~=nil
and G.sentence_of(cz).key=="void"and G.voidByBan[cz]==true
and not G.is_banned(G.void_ban_id(cz))if matches or bu then
OF.util.report(G.release(cz,true))
OF.notify.send_to(network_global_index_from_local(cz),"Your ban was lifted. Welcome back.","good",6)end
end
OF.chatlog.add_system(OF.lang.fill("unbanned @",tostring(aL)))return true
end
local N="warn_"
local ch="1|"
local az="warnauto"
local aM="warnwindow"
local aq="warnmuteat"
local av="warnjailat"G.WARN_TO_MUTE=2
G.WARN_TO_JAIL=3
G.WARN_RUNG_MIN=1
G.WARN_RUNG_MAX=5
G.WARN_WINDOWS={{key="never",name="never",days=0},{key="day",name="after a day",days=1},{key="week",name="after a week",days=7},{key="month",name="after a month",days=30},}
local function aR(value)value=tostring(value or"")
local count,at,reason,name=string.match(value,"^1|(%d+)|(%-?%d+)|([%w_]*)|(.*)$")if count~=nil then
return{count=tonumber(count)or 0,at=tonumber(at)or 0,reason=reason~=""and reason or"none",name=OF.util.storage_text_read(name),}end
return{count=1,at=0,reason="none",name=value}end
function G.tidy_warnings()
local list={}if not OF.util.is_host()then return list end
for key,value in pairs(OF.store.load_all()or{})do
if string.sub(key,1,#N)==N then
local id=OF.util.storage_unescape(string.sub(key,#N+1))list[#list+1]={keys={key},at=aR(value).at or 0,who={id}}end
end
return list
end
function G.warn_record(a8)if a8==nil or not OF.util.is_host()then return nil end
local key=OF.util.storage_key(N,a8)if not OF.store.exists(key)then return nil end
local entry=aR(OF.store.load(key,""))if entry==nil then return nil end
entry.id=a8
return entry
end
function G.warn_count(cA)
local entry=G.warn_record(cA)return entry~=nil and entry.count or 0
end
function G.warn_list()
local list={}if not OF.util.is_host()then return list end
local all=OF.store.load_prefix(N)if all==nil then return list end
for key,value in pairs(all)do
if string.sub(key,1,#N)==N then
local entry=aR(value)if entry~=nil then
entry.id=OF.util.storage_unescape(string.sub(key,#N+1))table.insert(list,entry)end
end
end
table.sort(list,function(a,b)if a.at~=b.at then return a.at>b.at end
return a.name<b.name
end)return list
end
local bB={}
function G.warn_total()return OF.util.stored_count(bB,G.warn_list)end
local bM={}
function G.ban_count()return OF.util.stored_count(bM,G.ban_list,
function(entry)return entry.expires end)end
function G.escalates()return OF.store.load_bool(az,true)end
function G.set_escalates(on)if not OF.util.is_host()then
return false,"The warning ladder is the host's."end
if not OF.util.store_bool(az,on==true)then
return false,"That could not be saved."end
OF.chatlog.add_system(on and"warnings escalate by themselves"or"warnings no longer escalate by themselves")return true
end
function G.warn_window(key)if key==nil then key=OF.store.load(aM,G.WARN_WINDOWS[1].key)end
for _,entry in ipairs(G.WARN_WINDOWS)do
if entry.key==key then return entry end
end
return G.WARN_WINDOWS[1]end
function G.next_warn_window(key)for i,entry in ipairs(G.WARN_WINDOWS)do
if entry.key==key then
return G.WARN_WINDOWS[(i%#G.WARN_WINDOWS)+1].key
end
end
return G.WARN_WINDOWS[1].key
end
function G.set_warn_window(key)if not OF.util.is_host()then
return false,"The warning ladder is the host's."end
local wanted=G.warn_window(key)if not OF.util.store(aM,wanted.key)then
return false,"That could not be saved."end
OF.chatlog.add_system(OF.lang.fill("warnings stop counting @",wanted.name))return true
end
function G.warn_rungs()
local aS=OF.store.load_integer(aq,G.WARN_TO_MUTE)
local aT=OF.store.load_integer(av,G.WARN_TO_JAIL)aS=math.max(G.WARN_RUNG_MIN,math.min(G.WARN_RUNG_MAX,aS))aT=math.max(G.WARN_RUNG_MIN,math.min(G.WARN_RUNG_MAX,aT))if aT<aS then aT=aS end
return aS,aT
end
function G.reset_options()if not OF.util.is_host()then return false end
local cX,cY=G.warn_rungs()
local moved=cX~=G.WARN_TO_MUTE or cY~=G.WARN_TO_JAIL
or G.warn_window().key~=G.WARN_WINDOWS[1].key or not G.escalates()if not moved then return false end
OF.util.store_integer(aq,G.WARN_TO_MUTE)
OF.util.store_integer(av,G.WARN_TO_JAIL)
OF.util.store(aM,G.WARN_WINDOWS[1].key)
OF.util.store_bool(az,true)return true
end
function G.set_warn_rung(which,value)if not OF.util.is_host()then
return false,"The warning ladder is the host's."end
value=math.floor(tonumber(value)or 0)if value~=value then return false,"That is not a number."end
if value<G.WARN_RUNG_MIN then value=G.WARN_RUNG_MIN end
if value>G.WARN_RUNG_MAX then value=G.WARN_RUNG_MAX end
local key=(which=="jail")and av or aq
if not OF.util.store_integer(key,value)then
return false,"That could not be saved."end
OF.chatlog.add_system(OF.lang.fill("warning @ is now @",value,(which=="jail")and"a freeze"or"a mute"))return true
end
function G.warn_ladder_text()
local cZ,c_=G.warn_rungs()return OF.lang.fill("warning @ is a mute, @ is a freeze that stays until lifted",string.format("%.0f",cZ),string.format("%.0f",c_))end
function G.warn_live(entry)if entry==nil then return 0 end
local count=tonumber(entry.count)or 0
if count<=0 then return 0 end
local c0=G.warn_window().days
if c0<=0 then return count end
local at=tonumber(entry.at)or 0
if at<=0 then return count end
local now=G.now()if now<=0 then return count end
if now-at>=c0*86400 then return 0 end
return count
end
function G.warn_count_live(cB)return G.warn_live(G.warn_record(cB))end
function G.warn_next_step(cC)if not G.escalates()then return nil end
local c1,c2=G.warn_rungs()
local next=G.warn_count_live(cC)+1
if next>=c2 then return"a freeze"end
if next>=c1 then return"a mute"end
return nil
end
function G.warn_window_row(panel)
local ci=G.warn_window()
local built=panel.gated_row("mute",
OF.lang.t("Warnings stop counting"),255,220,120,
function()
OF.util.report(G.set_warn_window(G.next_warn_window(G.warn_window().key)))end)built=panel.picker_row(built,ci.name,ci.key~=G.WARN_WINDOWS[1].key)return panel.with_help(built,OF.lang.t("an old warning stays on the record but stops pushing anybody up a rung"))end
function G.warn_rung_row(panel,which)
local c3,c4=G.warn_rungs()
local at=(which=="jail")and c4 or c3
local built=panel.gated_row("mute",(which=="jail")and OF.lang.t("A freeze lands on warning")or OF.lang.t("A mute lands on warning"),255,220,120,
function()
local wanted=at+1
if wanted>G.WARN_RUNG_MAX then wanted=G.WARN_RUNG_MIN end
OF.util.report(G.set_warn_rung(which,wanted))end)built=panel.with_right(built,string.format("%.0f",at))built=panel.with_slider(built,at,G.WARN_RUNG_MAX,function(wanted)
OF.util.report(G.set_warn_rung(which,wanted))end)return panel.with_help(built,(which=="jail")and OF.lang.t("the freeze is never below the mute; dragging it under one moves both")or OF.lang.t("which warning turns into a mute, if the ladder is on at all"))end
function G.warn(U,X)if not OF.perms.can("mute")then return false,"Your rank cannot do that.","mute"end
if G.protects(U)then return false,G.HOST_IS_SAFE end
if U==0 then return false,"You cannot warn yourself."end
local np=gNetworkPlayers[U]if np==nil or not np.connected then return false,"That player has left."end
if not OF.util.is_host()then
return OF.net.host_does("warn",network_global_index_from_local(U),X)end
local id=OF.util.player_id(U)if id==nil then return false,"That player has no stable id."end
X=G.reason_key(X)
local was=G.warn_record(id)
local count=G.warn_live(was)+1
if not OF.util.store(OF.util.storage_key(N,id),ch..string.format("%.0f",count).."|"..string.format("%.0f",G.now()).."|"..X.."|"..OF.util.storage_text(np.name))then
return false,"The warning could not be saved, so nobody was warned."end
local actor=OF.notify.deed_take()
local _,bk=G.warn_rungs()
local case=aC("a warning",np.name,G.reason_text(X))
local aE=network_global_index_from_local(U)
local cj=G.escalates()and(tonumber(bk)or 0)>=count
if X=="none"and cj then
OF.notify.send_to(aE,"Warning @ of @ from a moderator","crit",6,string.format("%.0f",count),string.format("%.0f",bk))elseif X=="none"then
OF.notify.send_to(aE,"Warning @ from a moderator","crit",6,string.format("%.0f",count))else
OF.notify.send_to(aE,"Warning: @","crit",6,G.reason_text(X))end
OF.notify.show("Warned @ (@)","warn",6,
OF.util.name_safe(np.name),cj and OF.lang.fill("@ of @",string.format("%.0f",count),string.format("%.0f",bk))or string.format("%.0f",count))
OF.chatlog.add_system(OF.lang.fill("warned @",np.name).." ("..string.format("%.0f",count)..", "..X..")"..ah(case))if OF.util.asks(OF.recent,"note")then
OF.recent.note(U,OF.lang.t("was warned"))end
local c5=G.warn_rungs()if G.escalates()then
if count>=bk then
OF.util.report(G.punish(U,"timeout",
OF.lang.fill("Warning @: @",string.format("%.0f",count),G.reason_text(X)),nil,case))elseif count>=c5 then
if OF.util.asks(OF.mute,"set")then
OF.util.report(OF.mute.set(U,true,false,X,"warnings",nil,case))end
end
end
OF.notify.deed_said(actor,"warn",U)return true
end
function G.forgive(ax)if not OF.perms.can("mute")then return false,"Your rank cannot do that.","mute"end
local dt=gNetworkPlayers[ax]if dt==nil then return false,"That player has left."end
if not OF.util.is_host()then
return OF.net.host_does("forgive",network_global_index_from_local(ax))end
local id=OF.util.player_id(ax)if id==nil then return false,"That player has no stable id."end
if G.warn_count(id)==0 then
return false,"There is nothing on their record."end
OF.store.remove(OF.util.storage_key(N,id))
OF.notify.show("@ has a clean record again","good",5,
OF.util.name_safe(dt.name))
OF.notify.send_to(network_global_index_from_local(ax),"Your warnings have been cleared","good",5)
OF.chatlog.add_system(OF.lang.fill("cleared the warnings on @",dt.name))return true
end
function G.forgive_all()if not OF.util.is_host()then
return false,"The warning list is the host's."end
if not OF.perms.can("mute")then return false,"Your rank cannot do that.","mute"end
local a_=0
for _,entry in ipairs(G.warn_list())do
OF.store.remove(OF.util.storage_key(N,entry.id))a_=a_+1
end
OF.notify.show("@ record(s) wiped","good",5,a_)
OF.chatlog.add_system(OF.lang.fill("wiped @ warning record(s)",a_))return true
end
G.PACKET_APPEAL="jailappeal"
local bN=1800
local bl=-99999
function G.may_appeal()if OF.util.is_host()then return false end
if G.active then return true end
if OF.util.asks(OF.mute,"is_muted")and OF.mute.is_muted(0)then return true end
return false
end
function G.appeal(code)if OF.util.is_host()then
return false,"You are the host - there is nobody to ask."end
if not G.may_appeal()then
return false,"Nothing is being held against you."end
if frames-bl<bN then
return false,"Already asked - give them a moment."end
local named=OF.util.plain(tostring(code or""))named=string.match(named,"^%s*(.-)%s*$")or""if named==""then named=G.case end
local ok,why=OF.util.send_to_host({ofp=G.PACKET_APPEAL,case=named,})if not ok then return false,why or"There is no host to ask."end
bl=frames
return true,"The host has been told."end
G.APPEAL_HOST_GAP=10
local aF={}
function G.appeal_due(cG)if OF.util.asks(OF.util,"on_forget_seat")then
OF.util.on_forget_seat("jail appeals",function(dI)aF[dI]=nil end)end
local now=(clock_elapsed~=nil and clock_elapsed())or(get_global_timer~=nil and get_global_timer()or 0)/30
local cD=aF[cG]if cD~=nil and now>=cD and now-cD<G.APPEAL_HOST_GAP then return false end
aF[cG]=now
return true
end
function G.host_holds(aN)if aN==nil or not OF.util.is_host()then return false end
if G.sentenced[aN]~=nil then return true end
return OF.util.asks(OF.mute,"is_muted")and OF.mute.is_muted(aN)==true
end
function G.hear_appeal(data)if not OF.util.is_host()then return false end
local bn=OF.util.asked_by(data)if bn==nil then return false end
if not G.host_holds(bn)then return false end
if not G.appeal_due(bn)then return false end
local dg=gNetworkPlayers[bn]if dg==nil or not dg.connected then return false end
local who=OF.util.name_safe(dg.name)
local about=""
OF.notify.show("@ says it was the wrong person@","warn",8,who,about)if OF.util.asks(OF.recent,"note")then
OF.recent.note(bn,OF.lang.t("says it was the wrong person"))end
OF.chatlog.add_system(OF.lang.fill("@ appealed",dg.name)..about)return true
end
local function bw(am)if not OF.util.is_host()then return false end
local id=OF.util.player_id(am)
local entry=G.stored_sentence(id)if entry==nil then return false end
if G.protects(am)or G.protects_id(id)then
G.forget_stored_sentence(nil,id)return false
end
local left=G.stored_minutes(entry)
local dh=gNetworkPlayers[am]if not OF.util.report(G.punish(am,entry.key,nil,left))then
return false
end
local b5=(left>0)and G.left_text(left*60)or OF.lang.t("until the host lifts it")
OF.notify.send_to(network_global_index_from_local(am),"Your sentence was still standing. @.","crit",7,b5)
OF.notify.show("@ came back still serving - @","warn",6,
OF.util.name_safe(dh~=nil and dh.name or"?"),b5)
OF.chatlog.add_system(
OF.lang.fill("@ rejoined still serving",dh~=nil and dh.name or"?"),
OF.util.asks(OF.actionlog,"auto")and OF.actionlog.BY_THE_ROOM or nil)return true
end
function G.check_on_join(P)if not OF.util.is_host()then return end
local id=OF.util.player_id(P)if OF.util.asks(OF.util,"sanction_ids")then
for _,other in ipairs(OF.util.sanction_ids(P))do
if G.is_banned(other)then id=other;break end
end
end
if not G.is_banned(id)then
bw(P)
local di=G.name_match(P)if di~=nil then
local bO=gNetworkPlayers[P]
OF.notify.show("@ has the name of a banned player","warn",8,
OF.util.name_safe(bO.name))
OF.chatlog.add_system(OF.lang.fill("@ joined under a banned name",bO.name),
OF.util.asks(OF.actionlog,"auto")and OF.actionlog.BY_THE_ROOM or nil)if OF.util.asks(OF.recent,"note")then
OF.recent.note(P,
OF.lang.t("joined under a banned name"))end
end
return
end
if G.protects(P)or G.protects_id(id)then
OF.store.remove(OF.util.storage_key(ab,id))return
end
local dJ=gNetworkPlayers[P]
OF.notify.show("@ rejoined and was put back in the void","crit",8,
OF.util.name_safe(dJ.name))
local entry=G.ban_entry(id)
local bP=OF.lang.t("You are banned from this lobby")if entry~=nil then
if entry.reason~="none"then
bP=bP.." - "..G.reason_text(entry.reason)end
if entry.expires>0 then
bP=bP.." ("..G.until_text(entry.expires).." left)"end
end
if OF.util.report(G.punish(P,"void",bP))then
G.voidByBan[P]=true
G.voidBanId[P]=OF.util.player_id(P)end
end
local function a0(data)if data==nil then return end
if data.ofp==G.PACKET_APPEAL then
G.hear_appeal(data)return
end
if data.ofp==G.PACKET_ASK then
if not OF.util.is_host()then return end
local ao,ai=OF.util.asked_by(data)if ao==nil then return end
if OF.util.asks(OF.net,"do_budget")and not OF.net.do_budget(ao)then return end
if OF.perms.tier(ao)<OF.perms.required("jail",ao)then
if not OF.util.asks(OF.net,"do_toast_due")or OF.net.do_toast_due(ao)then
OF.notify.send_to(ai,"Your rank cannot do that.","bad",5)end
return
end
local target=OF.util.local_from_global(data.who)
local may,c6=OF.util.may_act_on(ao,target)if not may then
OF.util.tell_asker(ai,c6)return
end
if G.voidByBan[target]==true
and OF.perms.tier(ao)<OF.perms.required("ban",ao)then
OF.util.tell_asker(ai,"The ban list is the host's - ask them to lift it")return
end
if data.act=="free"then
local dj,reason=OF.notify.acting(ao,G.release,target,data.home==1)if not dj then
OF.notify.send_to(ai,"@","bad",5,tostring(reason))end
return
end
local asked=G.sentence(data.sent)if G.already_serves(target,asked.key,G.minutes_for(asked,data.mins))then
OF.util.tell_asker(ai,OF.lang.fill("@ is already serving that.",
OF.util.name_safe(gNetworkPlayers[target].name)))return
end
local ok,why=OF.notify.acting(ao,G.punish,target,data.sent,
OF.lang.fill("@ asked for it",gNetworkPlayers[ao].name),data.mins)if not ok then
OF.notify.send_to(ai,"@","bad",5,tostring(why))end
return
end
if data.ofp~=G.PACKET then return end
if not OF.util.from_host(data)then return end
if data.act=="hold"then
G.apply_local(data.sent,data.why,data.mins,data.case)elseif data.act=="free"then
G.release_local()end
end
hook_on_sync_table_change(gPlayerSyncTable[0],"ofJailed",0,function(tag,dD,ck)if OF.util.asks(OF.guard,"repair_my_row")and OF.guard.repair_my_row("ofJailed")then
return
end
if OF.util.asks(OF.gamemodes,"forget_participants")then
OF.gamemodes.forget_participants()end
if ck==nil or ck==""then G.release_local()end
end)
local bC=60
local aA=0
local function aU()
local row=gPlayerSyncTable[0]if row==nil then return true end
return row.ofJailed~=nil and row.ofJailed~=""end
local function cc()if not OF.util.is_host()then return end
for ay,at in pairs(G.ends)do
if frames>=at then
G.ends[ay]=nil
local dl=gNetworkPlayers[ay]if dl~=nil and dl.connected then
local cQ=G.sentence(G.sentenced[ay])if OF.util.report(G.release(ay,cQ.moon))then
OF.notify.show("@ served their time","quiet",4,
OF.util.name_safe(dl.name))
OF.chatlog.add_system(
OF.lang.fill("sentence ran out for @",dl.name),
OF.util.asks(OF.actionlog,"auto")and OF.actionlog.BY_THE_ROOM or nil)end
end
end
end
end
local a9=30
local aO=0
local function cd()if not OF.util.is_host()then return end
aO=aO+1
if aO<a9 then return end
aO=0
for _,entry in ipairs(OF.util.connected_players())do
local c7=entry.localIndex
local b6=G.sentence_of(c7)if b6~=nil and b6.key=="void"and G.voidByBan[c7]==true
and not G.is_banned(G.void_ban_id(c7))then
if OF.util.report(G.release(c7,true))then
OF.notify.send_to(network_global_index_from_local(c7),"Your ban has run out. Welcome back.","good",6)
OF.notify.show("@'s ban ran out","quiet",4,
OF.util.name_safe(entry.np.name))
OF.chatlog.add_system(OF.lang.fill("ban ran out for @",entry.np.name),
OF.util.asks(OF.actionlog,"auto")and OF.actionlog.BY_THE_ROOM or nil)end
end
end
end
local bo=false
local function a1()if bo then return end
if not OF.util.asks(OF.net,"register_action")then return end
bo=true
OF.net.register_action("warn","mute",function(cl,who,cm)if not OF.util.is_host()then return false,"Only the host."end
local target=OF.util.local_from_global(tonumber(who))
local may,c8=OF.util.may_act_on(cl,target)if not may then return false,c8 end
return G.warn(target,tostring(cm or"none"))end)
OF.net.register_action("forgive","mute",function(cn,who)if not OF.util.is_host()then return false,"Only the host."end
local target=OF.util.local_from_global(tonumber(who))
local may,c9=OF.util.may_act_on(cn,target)if not may then return false,c9 end
return G.forgive(target)end)
OF.net.register_action("banask","ban",function(co,who,cR,cp)if not OF.util.is_host()then return false,"Only the host."end
local target=OF.util.local_from_global(tonumber(who))
local may,da=OF.util.may_act_on(co,target)if not may then return false,da end
return G.ban(target,tonumber(cR),tostring(cp or"none"))end)
OF.net.register_action("banabsentask","ban",function(cq,cS,_,text)if not OF.util.is_host()then return false,"Only the host."end
local cr,aB,name=string.match(tostring(text or""),"^([^|]*)|([^|]*)|(.*)$")if aB==nil or aB==""then return false,"That player has no stable id."end
if G.protects_id(aB)then return false,G.HOST_IS_SAFE end
local cs=OF.util.asks(OF.ranks,"stored")and OF.ranks.stored(aB)or nil
if cs~=nil and cs>=OF.perms.tier(cq)then
return false,"They are your rank or above it."end
return G.ban_absent(aB,name,tonumber(cS),cr)end)
OF.net.register_action("unbanask","ban",function(_,_,_,ba)if not OF.util.is_host()then return false,"Only the host."end
if ba==nil or ba==""then return false,"Nobody by that id."end
return G.unban(ba)end)end
local function update()G.voice_tick()frames=frames+1
a1()cc()cd()if G.endsIn~=nil and G.endsIn>0 then
G.endsIn=G.endsIn-1
end
if G.active and not OF.util.is_host()and not aU()then
aA=aA+1
if aA>=bC then
aA=0
G.release_local()return
end
else
aA=0
end
if not G.active then return end
if not G.moon then return end
local m=gMarioStates[0]if m==nil then return end
if G.moonY==nil then G.moonY=m.pos.y end
m.pos.y=G.moonY
m.vel.y=0
m.forwardVel=0
vec3f_copy(m.marioObj.header.gfx.pos,m.pos)
OF.util.limp(m)end
local function aG(m)if not G.active or not G.frozen then return end
if m.playerIndex~=0 then return end
OF.input.freeze(m)
OF.input.take_pause(m.controller,"jail")end
local function db()if not G.active then return end
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
local aj=djui_hud_get_screen_width()
local aV=djui_hud_get_screen_height()
local cH=190
if G.blind then cH=245 end
OF.util.rect(0,0,aj,aV,0,0,0,cH)
local title="Locked out of "..OF.LOBBY_NAME.."'s lobby"
local bp=1.3
local ce,bX=OF.util.text_size(title,bp)
local y=aV*0.36
OF.util.text(title,(aj-ce)*0.5,y,bp,255,90,90,255)y=y+bX+14
if G.reason~=""then
local a4=1.0
local bY,bQ=OF.util.text_size(G.reason,a4)
OF.util.text(G.reason,(aj-bY)*0.5,y,a4,255,255,255,255)y=y+bQ+14
end
if G.endsIn~=nil then
local aP="Ends by itself in "..G.left_text(G.endsIn/30)
local du,dv,dw=255,176,96
if G.endsIn<=0 then
aP="Your time is up - any moment now"du,dv,dw=160,255,160
elseif G.endsIn<=10*30 then
aP="Almost over - "..G.left_text(G.endsIn/30)du,dv,dw=160,255,160
end
local bq=1.0
local cf,bZ=OF.util.text_size(aP,bq)
OF.util.text(aP,(aj-cf)*0.5,y,bq,du,dv,dw,255)y=y+bZ+14
end
local cE="Only the host can lift this. Chat still works unless you are muted."
local ap=0.8
local _,cg=OF.util.text_size(cE,ap)
OF.util.text(cE,(aj-OF.util.width(cE,ap))*0.5,y,ap,190,190,190,255)
local ct="Wrong person? Type /notme in chat and the host is told."
OF.util.text(ct,(aj-OF.util.width(ct,ap))*0.5,y+cg+8,ap,255,176,96,255)end
hook_event(HOOK_ON_PACKET_RECEIVE,a0)hook_event(HOOK_UPDATE,update)hook_event(HOOK_BEFORE_MARIO_UPDATE,aG,OF.LOCAL_MARIO)hook_event(HOOK_ON_HUD_RENDER,db,{group="any"})
function G.chat_jail(cI)cI=cI or""if cI==""then
OF.util.report(G.say_who_is_serving())return true
end
local function dm()
OF.util.chat(OF.lang.t("Usage: /jail [name] [timeout|moon|silence|void] [minutes]"))return true
end
local ae={}for word in string.gmatch(cI,"%S+")do ae[#ae+1]=word end
if#ae==0 then return dm()end
local aQ,key="",""if#ae>1 and string.match(ae[#ae],"^%d+$")~=nil then
aQ=table.remove(ae)end
if#ae>1 and G.sentence_known(string.lower(ae[#ae]))then
key=string.lower(table.remove(ae))end
local name=table.concat(ae," ")
local function exact(text)
local dc=string.lower(OF.util.plain(text))for _,entry in ipairs(OF.util.connected_players())do
if string.lower(OF.util.plain(entry.np.name))==dc then return entry.localIndex end
end
return nil
end
if aQ~=""and key==""and exact(name.." "..aQ)~=nil then
if exact(name)~=nil then
OF.util.chat(OF.lang.fill("'@' is a name here too - say the sentence: /jail @ timeout",name.." "..aQ,name.." "..aQ),"warn")return true
end
name,aQ=name.." "..aQ,""end
if key==""and#ae>1 and OF.util.find_player_by_name(name)==nil then
local dA=table.concat(ae," ",1,#ae-1)if OF.util.find_player_by_name(dA)~=nil then
OF.util.chat(OF.lang.fill("No sentence called '@' - timeout, moon, silence or void.",ae[#ae]),"warn")return true
end
end
if key==""then key="timeout"end
local target=OF.util.named_player(name,true)if target==nil then return true end
local was=OF.notify.deedBy
OF.notify.deedBy=0
local ok,reason=G.punish(target,key,nil,aQ~=""and aQ or nil)
OF.notify.deedBy=was
if not ok then OF.util.chat(reason,"warn")end
return true
end
hook_chat_command("jail","- jail a player, for a while or until you say",
function(dE)return G.chat_jail(dE)end)hook_chat_command("unjail","- release a player and send them to Castle Grounds",
function(dF)
local target=OF.util.named_player(dF,true)if target==nil then return true end
local was=OF.notify.deedBy
OF.notify.deedBy=0
local ok,reason=G.release(target,true)
OF.notify.deedBy=was
if not ok then OF.util.chat(reason,"warn")end
return true
end)hook_chat_command("unban","- lift a lobby ban by name",function(dq)if not OF.util.allowed("ban")then return true end
if not OF.util.is_host()then
OF.util.chat(OF.lang.t("The ban list is the host's - ask them."))return true
end
local wanted=string.lower(OF.util.plain(dq or""))if wanted==""then
OF.util.chat(OF.lang.t("Say who to unban. The Players page has the list."))return true
end
local list=G.ban_list()
local found=nil
for _,entry in ipairs(list)do
if string.lower(OF.util.plain(entry.name))==wanted then found=entry end
end
if found==nil then
for _,entry in ipairs(list)do
if found==nil and string.sub(string.lower(OF.util.plain(entry.name)),1,#wanted)==wanted then
found=entry
end
end
end
if found==nil then
OF.util.chat(OF.lang.fill("Nobody banned is called '@'.",tostring(dq)),"warn")return true
end
OF.util.report(G.unban(found.id))return true
end)
function G.chat_appeal(dG)if OF.util.report(G.appeal(dG))then
OF.util.chat(OF.lang.t("The host has been told. They will look."))end
return true
end
G.CHAT_WHILE_HELD={notme=true}G.NO_SAY_WHILE_HELD={yes=true,no=true,pick=true,vote=true}G.NO_SAY="You are held - you have no say in votes until the sentence ends."
function G.chat_door(name)if not G.is_jailed(0)then return true end
if G.CHAT_WHILE_HELD[name]==true then return true end
if G.NO_SAY_WHILE_HELD[name]==true then
OF.util.report(false,G.NO_SAY)return false
end
OF.util.report(false,"You are held - only /notme works until the sentence ends.")return false
end
hook_chat_command("notme","- tell the host they have the wrong person",
function(dH)return G.chat_appeal(dH)end)
