OF=OF or{}
OF.lobbytalk=OF.lobbytalk or{}
local G=OF.lobbytalk
G.PACKET_ASK="ltAsk"G.PACKET_LINE="ltLine"G.POLL_KEY="ofPoll"G.RTV_KEY="ofRtv"G.READY_KEY="ofReady"G.CLOCK_KEY="ofCountdown"
local aw="|"G.TEXT_MAX=160
G.QUESTION_MAX=48
G.ANSWER_MAX=18
G.ANSWERS_MIN=2
G.ANSWERS_MAX=6
G.POLL_SECONDS=30
G.READY_SECONDS=20
G.RESULT_SECONDS=6
G.POLL_ROOM_WAIT=20
G.POLL_ASKER_WAIT=120
G.CLOCK_MIN=3
G.CLOCK_MAX=3600
G.LINE_GAP=0.6
G.starFeedOn=true
function G.reset_options()if not OF.util.is_host()then return false end
local moved=G.starFeedOn~=true
G.starFeedOn=true
return moved
end
G.FEED_GAP=0.5
G.FEED_QUEUE=4
G.FEED_REPEAT=2
G.STAR_GAP=2
local function now()if clock_elapsed~=nil then return clock_elapsed()end
return 0
end
local function aU(text)return(string.gsub(tostring(text or""),"^%s*(.-)%s*$","%1"))end
function G.clean(text,most)
local bS=aU(OF.util.plain(tostring(text or"")))bS=string.gsub(bS,"|","/")if most~=nil and#bS>most then return nil end
return bS
end
local function av(cq)
local dZ=gNetworkPlayers[cq]if dZ==nil then return"?"end
return OF.util.name_safe(dZ.name)end
local function aC(cr)
local d_=gNetworkPlayers[cr]if d_==nil then return"?"end
return OF.util.chat_name(d_.name)end
local function bg(cs)
local d0=gNetworkPlayers[cs]if d0==nil then return"?"end
return OF.util.name_safe(d0.name)end
local a6,aD={},0
local bQ="([^"..aw.."]*)"..aw
local function split(text)text=text or""
local kept=a6[text]if kept~=nil then return kept end
local out={}for piece in string.gmatch(text..aw,bQ)do
out[#out+1]=piece
end
if aD>=64 then a6,aD={},0 end
a6[text]=out
aD=aD+1
return out
end
G.split_wire=split
local function bd(bs)if OF.util.asks(OF.vote,"has_say")then return OF.vote.has_say(bs)end
return not(OF.util.asks(OF.vote,"banned")and OF.vote.banned(bs))end
G.has_say=bd
function G.voters()
local list={}for _,entry in ipairs(OF.util.connected_players())do
local away=OF.util.asks(OF.vote,"is_away")and OF.vote.is_away(entry.localIndex)if not away and bd(entry.localIndex)then list[#list+1]=entry end
end
return list
end
local function dS(aV)if OF.util.is_host_player(aV)then return true end
return OF.perms.tier(aV)>=OF.perms.required("message",aV)end
local function may(bt,da)if OF.util.is_host_player(bt)then return true end
return OF.perms.tier(bt)>=OF.perms.required(da)end
local function cF(ct)return OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(ct)end
function G.may_say(aE,text)if OF.util.asks(OF.mute,"may_talk")and not OF.mute.may_talk(aE)then
return false,"The lobby is quiet - you cannot talk right now."end
if OF.util.asks(OF.mute,"is_muted")and OF.mute.is_muted(aE)then
return false,"You are muted in this lobby."end
local modes=OF.gamemodes
if modes~=nil and modes.state()==modes.ACTIVE then
local mode=modes.current()if mode~=nil and mode.silentDead==true
and modes.role(aE)=="out"then
return false,"The dead say nothing until the round ends"end
end
if text~=nil and OF.util.asks(OF.filter,"blocks")then
local word=OF.filter.blocks(text)
local cQ=word~=nil
if cQ and OF.util.asks(OF.trouble,"would")then
cQ=OF.trouble.would("filter","would have hidden a line from @ ('@')",av(aE),OF.util.plain(word))end
if cQ then
return false,OF.lang.fill("Nobody saw that - '@' is on the lobby filter",
OF.util.plain(word))end
end
return true
end
function G.side_of(cu)
local modes=OF.gamemodes
if modes==nil or modes.state()==modes.OFF then
return nil,"Team chat works while a round with sides or roles is on."end
if not(OF.util.asks(OF.teams,"in_play")and OF.teams.in_play())then
return nil,"This round has no sides - team chat is for rounds that do."end
local cR=OF.teams.of(cu)if cR==nil or cR==""then
return nil,"You are not on a side this round."end
return cR
end
local J="Everybody plays for themselves in this round - no team chat."
local cv="This round's teams are its sides - /t works when they are dealt."
local cG="This round keeps its roles secret - no team chat in it."
local bT="Everybody in this round has the same job - no side to talk to."G.ROLE_CHAT={oneflag={why=J},rocketarena={why=J},blastgrid={why=J},shellbattle={why=J},assassins={secret=true,why=cG},bank={why=J},booksquirm={why=J},wallrush={why=J},bounty={why=J},fuserush={why=J},coinrush={why=J},shooter={why=J},bossrush={why=bT},chompfever={why=J},copsandrobbers={ch={cop="cops",robber="robbers"}},frosttag={why=J},crown={why=J},ctf={why=J},football={why=J},volleyball={why=J},dodgeball={why=J},fastbreak={why=J},icehockey={why=J},golf={why=J},tennis={why=J},deflect={why=J},domination={why=J},flood={why=bT},glassbridge={why=bT},lasttile={why=J},hexheat={why=J},hideseek={ch={["a hider"]="hiders",["a seeker"]="seekers",out="out"}},hotpotato={why=J},hotrope={why=J},koth={why=J},laststanding={why=J},lavaleave={why=J},line={why=bT},drumroll={why=J},manhunt={ch={hunting="hunters",["the runner"]="runners"}},infected={ch={survivor="survivors",zombie="the infected"}},blast={why=J},bombsaway={why=J},blizzard={why=J},bombxing={why=J},bumperballs={why=J},neonwake={why=J},orbfeast={why=J},balloonbrawl={why=J},lastspark={why=J},crookedhand={why=J},tabletop={why=J},plankpanic={why=J},splitsecond={why=J},molepatch={why=J},giltframe={why=J},inkrelay={why=J},lostlakitu={why=J},coilclash={why=J},patchwork={why=J},teeter={why=J},swarmblaster={why=J},oitc={why=J},gungame={why=J},skyaces={why=J},prophunt={ch={["a hider"]="hiders",["a seeker"]="seekers",out="out"}},greendemon={why=J},shellrace={why=J},downhill={why=J},skytumble={why=J},plunge={why=J},skyrally={why=J},knockout={why=J},spots={why=J},silverfive={why=J},wanted={why=J},rabbitchase={why=J},bombsort={why=J},flyguy={why=J},snd={why=J},lakitu={why=J},onoffclimb={why=J},vaultline={why=J},trapline={why=J},tethertower={why=J},swingback={why=J},noodlebrawl={why=J},beaconwar={why=cv},railhaul={why=cv},megarampage={why=J},sumo={why=J},horde={why=J},hideballoon={why=J},sardines={ch={["a hider"]="the tin",["a seeker"]="seekers"}},camohunt={ch={["a hider"]="hiders",["a seeker"]="seekers",out="out"}},turbosoccer={why=J},breakthrough={why=J},rimrush={why=J},shellpuck={why=J},turncoat={secret=true,mates=true,ghosts="out",why="Only traitors and the dead have a channel in this round."},}
local function bL()
local modes=OF.gamemodes
if modes==nil or modes.state()==modes.OFF then return nil end
local mode=modes.current()if mode==nil then return nil end
return G.ROLE_CHAT[mode.key],mode
end
function G.channel_of(aW)
local rule,mode=bL()if rule~=nil and rule.ghosts~=nil and OF.gamemodes.role(aW)==rule.ghosts then
return"role:"..rule.ghosts,OF.lang.t("the dead"),170,170,170
end
if rule~=nil and rule.secret then
return nil,rule.why or cG
end
local db=OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()
local bU,why=G.side_of(aW)if bU~=nil then
local bV=OF.teams.find(bU)if bV~=nil then
return"side:"..bU,OF.lang.fill("@ side",OF.teams.side_name(bV.key)),bV.r,bV.g,bV.b
end
return"side:"..bU,OF.lang.fill("@ side",bU),220,220,220
end
if db or rule==nil then return nil,why end
if rule.ch==nil then
if mode~=nil and mode.teams then return nil,cv end
return nil,rule.why or J
end
local dT=rule.ch[OF.gamemodes.role(aW)]if dT==nil then return nil,"You are not on a side this round."end
return"role:"..dT,dT,120,210,255
end
local aX={}
local U={}
local function ay(fields)if OF.util.is_host()then
return G.request(0,network_global_index_from_local(0),fields)end
fields.ofp=G.PACKET_ASK
if not OF.util.send_to_host(fields)then
return false,"There is no host to ask yet."end
return true
end
G.CHANNEL_ROLE={t={opts={bare=true}},w={opts={bare=true}},wb={opts={bare=true}},kf={role="mode"},r={role="warn"},}
local function ah(bu,line,bw,channel,who)
local dP=G.CHANNEL_ROLE[channel or""]or{}line=OF.util.chat_line(line,dP.role,dP.opts)if bu==0 then
G.show_line(line,bw,channel,who)return true
end
if not OF.util.is_host()then return false end
return OF.util.send_to_player(bu,{ofp=G.PACKET_LINE,t=line,f=bw,c=channel,a=who~=nil and who.a or nil,v=who~=nil and who.v or nil})end
G.lastWhisperFrom=nil
function G.show_line(line,aY,channel,who)if type(line)~="string"or line==""then return false end
local drawn=false
if channel=="kf"then
if OF.util.asks(OF.gamemodes,"hides_alive")and OF.gamemodes.hides_alive()then return false end
drawn=type(who)=="table"and G.feed_names(who.a,who.v)==true
if not drawn and type(who)=="table"and OF.util.asks(OF.hud,"feed_push")then
local a=OF.util.local_from_global(who.a)
local v=OF.util.local_from_global(who.v)if a~=nil then
local e={left=av(a),icon="kill",mine=a==0 or v==0}if v~=nil and v~=a then e.right=av(v)end
OF.hud.feed_push(e)end
end
drawn=true
end
if not drawn then
djui_chat_message_create(line)end
if channel=="w"and type(aY)=="number"and aY~=network_global_index_from_local(0)then
G.lastWhisperFrom=aY
if OF.util.asks(OF.sounds,"play")then OF.sounds.play(OF.sounds.TICK)end
end
if OF.util.asks(OF.chatlog,"add_notice")then
OF.chatlog.add_notice(OF.util.plain(line))end
return true
end
local function bx(line)if OF.util.asks(OF.chatlog,"add_notice")then
OF.chatlog.add_notice(OF.util.plain((string.gsub(line,"[\1\2]",""))))end
end
local function cS(bh)
local at=now()
local dj=aX[bh]if dj~=nil and at-dj<G.LINE_GAP then return true end
aX[bh]=at
return false
end
local a7="The living do not read you until the round ends"
local function c0(dl,dc)if not OF.util.asks(OF.onlook,"reads")then return true end
return OF.onlook.reads(dl,dc)~=false
end
local function bz(dE,target)
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.ACTIVE then return true end
local mode=modes.current()if mode==nil or mode.whisperInRound~=false then return true end
if not OF.util.asks(OF.onlook,"playing")then return true end
return not(OF.onlook.playing(dE)and OF.onlook.playing(target))end
local function cT(cw,b9,text)
local key,label,r,g,b=G.channel_of(cw)if key==nil then return false,label end
local aS={}
local bG=0
for _,entry in ipairs(OF.util.connected_players())do
if G.channel_of(entry.localIndex)==key then
if c0(entry.localIndex,cw)then
aS[#aS+1]=entry.localIndex
else
bG=bG+1
end
end
end
if#aS<2 then
if bG>0 then return false,a7 end
return false,"Nobody else is on your side right now."end
local line="["..label.."] "..aC(cw)..": "..text
local bM=false
for _,bA in ipairs(aS)do
ah(bA,line,b9,"t")if bA==0 then bM=true end
end
local cH=OF.groups.plays(0)if not bM and not cH then bx(line)end
return true,#aS
end
local function ca(aZ,cb,cU,text)
local target=OF.util.local_from_global(tonumber(cU))if target==nil or gNetworkPlayers[target]==nil
or not gNetworkPlayers[target].connected then
return false,"They have left the lobby."end
if target==aZ then return false,"That is you."end
if not c0(target,aZ)then return false,a7 end
if not bz(aZ,target)then
return false,"This round is talked out loud - no whispers while you play."end
local to="["..OF.lang.fill("from @",aC(aZ)).."] "..text
local back="["..OF.lang.fill("to @",aC(target)).."] "..text
ah(target,to,cb,"w")ah(aZ,back,nil,"wb")if target~=0 and aZ~=0 then
bx(OF.lang.fill("[@ to @] ",av(aZ),av(target))..text)end
return true
end
G.KILL_FEED={hideseek={"@ tagged @",at="of_gm_hideseek.lua"},prophunt={"@ found @",at="of_gm_hideseek.lua"},sardines={"@ found @",at="of_gm_sardines.lua"},shooter={"@ fragged @",self="@ blew themselves up",at="of_gm_shooter.lua"},oitc={"@ fragged @",self="@ blew themselves up",at="of_gm_shooter.lua"},gungame={"@ fragged @",self="@ blew themselves up",at="of_gm_shooter.lua"},infected={"@ fragged @",self="@ blew themselves up",at="of_gm_shooter.lua"},skyaces={"@ shot down @",at="of_gm_shooter.lua"},rocketarena={"@ rocketed @",at="of_gm_rocketarena.lua"},copsandrobbers={"@ busted @","@ freed everybody",at="of_gm_copsandrobbers.lua"},frosttag={"@ froze @","@ thawed @",at="of_gm_frosttag.lua"},bounty={"@ fragged @",self="@ blew themselves up",at="of_gm_shooter.lua"},fuserush={"@ fragged @",self="@ blew themselves up",at="of_gm_shooter.lua"},snd={"@ fragged @",self="@ blew themselves up",at="of_gm_shooter.lua"},domination={"@ fragged @",self="@ blew themselves up",at="of_gm_shooter.lua"},railhaul={"@ fragged @",self="@ blew themselves up",at="of_gm_shooter.lua"},ctf={"@ fragged @",self="@ blew themselves up",at="of_gm_shooter.lua"},oneflag={"@ fragged @",self="@ blew themselves up",at="of_gm_shooter.lua"},manhunt={"@ tagged @, the Runner",at="of_gm_manhunt.lua"},camohunt={"@ shot @",at="of_gm_camohunt.lua"},}
function G.feed(a_,aN,kind)if type(a_)~="number"or type(aN)~="number"then return false end
if a_==aN then return false end
return G.feed_globals(network_global_index_from_local(a_),network_global_index_from_local(aN),kind)end
function G.feed_self(bi)return G.feed_globals(bi,bi,"s")end
function G.feed_globals(aO,aG,kind)if type(aO)~="number"or type(aG)~="number"then return false end
if aO==aG and kind~="s"then return false end
local fields={w="kf",a=aO,v=aG,k=kind or 1}if OF.util.is_host()then
return G.request(0,network_global_index_from_local(0),fields)end
fields.ofp=G.PACKET_ASK
return OF.util.send_to_host(fields)==true
end
local function ad(cx)return OF.groups.plays(cx)end
function G.feed_hears(a0)if OF.util.asks(OF.gamemodes,"hides_alive")and OF.gamemodes.hides_alive()and OF.util.asks(OF.onlook,"playing")and OF.onlook.playing(a0)then
return false
end
if ad(a0)then return true end
local modes=OF.gamemodes
if modes==nil or modes.state()==modes.OFF then return false end
return OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(a0)==true
end
local aA={}
local ap=0
local aF=nil
local a1={}
local function cI(line,who)for _,entry in ipairs(OF.util.connected_players())do
if G.feed_hears(entry.localIndex)then
ah(entry.localIndex,line,nil,"kf",who)end
end
end
function G.feed_names(cc,bW)if OF.util.asks(OF.gamemodes,"hides_alive")and OF.gamemodes.hides_alive()then return false end
local bX=OF.notify
if bX==nil or type(bX.round_feed)~="function"or not bX.round_feed("bad")then
return false
end
local a=OF.util.local_from_global(cc)
local v=OF.util.local_from_global(bW)if a==nil or v==nil then return false end
local function dm(li)if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()and OF.util.asks(OF.teams,"find")then
local cy=OF.teams.find(OF.teams.of(li))if cy~=nil then return{cy.r,cy.g,cy.b}end
end
return"ink"end
local e={left=av(a),leftColour=dm(a),icon="kill",mine=a==0 or v==0}if v~=a then e.right,e.rightColour=av(v),dm(v)end
return OF.hud.feed_push(e)==true
end
local function cJ(dF,bj,data)
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.ACTIVE then return false end
local mode=modes.current()
local row=mode~=nil and G.KILL_FEED[mode.key]or nil
if row==nil then return false end
if type(modes.hides_alive)=="function"and modes.hides_alive(mode)then return false end
local a,v=tonumber(data.a),tonumber(data.v)if a==nil or v==nil then return false end
local template
if a==v then
template=data.k=="s"and row.self or nil
else
template=row[tonumber(data.k)or 1]end
if type(template)~="string"then return false end
if bj~=a and bj~=v and dF~=0 then return false end
local bY,bZ=OF.util.local_from_global(a),OF.util.local_from_global(v)if bY==nil or bZ==nil then return false end
if not ad(bY)or not ad(bZ)then return false end
local at=now()
local key=tostring(a)..":"..tostring(v)..":"..template
if a1[key]~=nil and at-a1[key]<G.FEED_REPEAT then return false end
a1[key]=at
if#aA>=G.FEED_QUEUE then
ap=ap+1
return true
end
aA[#aA+1]={line=OF.lang.fill(template,av(bY),av(bZ)),who={a=a,v=select(2,string.gsub(template,"@",""))<2 and a or v}}return true
end
function G.pump_feed(at)if not OF.util.is_host()then return false end
at=at or now()if aF~=nil and at-aF<G.FEED_GAP then return false end
local bB=table.remove(aA,1)
local line,who=bB~=nil and bB.line or nil,bB~=nil and bB.who or nil
if line==nil then
if ap<=0 then return false end
line=OF.lang.fill("another @ in that burst",ap)ap=0
end
aF=at
cI(line,who)return true
end
local function bN()aA,ap,aF,a1={},0,nil,{}end
local aH={}
local aI={}G.CASTLE_PLACES={}
local function aq(level,area,name)if level~=nil then
G.CASTLE_PLACES[level]=G.CASTLE_PLACES[level]or{}G.CASTLE_PLACES[level][area]=name
end
end
aq(LEVEL_CASTLE,1,"the castle's main hall")aq(LEVEL_CASTLE,2,"the castle upstairs")aq(LEVEL_CASTLE,3,"the castle basement")aq(LEVEL_CASTLE_COURTYARD,1,"the castle courtyard")aq(LEVEL_CASTLE_GROUNDS,1,"the castle grounds")
local function b_(course,level,area)for _,entry in ipairs(OF.COURSES or{})do
if entry.num==course then return entry.name end
end
local castle=G.CASTLE_PLACES[level]if castle~=nil then
local named=castle[area]or castle[1]if area~=nil and castle[area]==nil and level==LEVEL_CASTLE then
named="the castle"end
return OF.lang.t(named)end
return OF.util.level_name(level,area)end
G.place_of=b_
local function cK(c1,az,data)if not G.starFeedOn then return false end
if ad(c1)then return false end
local course,level,star=tonumber(data.c),tonumber(data.l),tonumber(data.s)if course==nil or level==nil or star==nil then return false end
local area=tonumber(data.a)if area~=nil and(area~=math.floor(area)or area<1 or area>7)then area=nil end
if course~=math.floor(course)or star~=math.floor(star)then return false end
if course<0 or course>25 or star<1 or star>7 then return false end
local at=now()if aH[az]~=nil and at-aH[az]<G.STAR_GAP then
return false
end
if level~=math.floor(level)or level<0 or level>255 then return false end
local dn=tostring(az)..":"..tostring(course)..":"..tostring(star)if aI[dn]then return false end
aI[dn]=true
aH[az]=at
local name=OF.util.asks(OF.ledger,"star_name")and OF.ledger.star_name(course,star)or OF.lang.fill("Star @",star)G.say_star(G.star_text(c1,name,b_(course,level,area)))return true
end
function G.star_text(cz,cV,cL)
local d1=gNetworkPlayers[cz]
local dG=d1~=nil and OF.util.chat_name(d1.name)or"?"return OF.lang.fill("@ got @",dG,
OF.lang.fill("@ in @",tostring(cV or""),tostring(cL or"")))end
function G.say_star(line)for _,entry in ipairs(OF.util.connected_players())do
if not ad(entry.localIndex)then
ah(entry.localIndex,line,nil,"sf")end
end
end
function G.bonus_star_line(c2,cW,cM)if not OF.util.is_host()then return false end
if not G.starFeedOn then return false end
if ad(c2)then return false end
G.say_star(G.star_text(c2,cW,cM))return true
end
G.starsBefore=nil
G.starsBeforeCourse=nil
function G.note_stars_before(m)if m==nil or m.playerIndex~=0 or save_file_get_star_flags==nil then return end
local d2=gNetworkPlayers[0]if d2==nil then return end
local course=d2.currCourseNum or 0
local file=OF.util.asks(OF.ledger,"file_index")and OF.ledger.file_index()or 0
G.starsBefore=save_file_get_star_flags(file,course-1)G.starsBeforeCourse=course
end
function G.had_star(course,index)if type(G.starsBefore)~="number"or G.starsBeforeCourse~=course then
return false
end
return OF.util.has_flag(G.starsBefore,2^index)end
function G.took_a_star(m,dQ,b0,cA)if m==nil or m.playerIndex~=0 then return false end
if b0~=INTERACT_STAR_OR_KEY then return false end
if cA==false then return false end
if ad(0)then return false end
if OF.util.optional("obj_has_behavior_id",0,dQ,id_bhvBowserKey)~=0 then
G.causeAt.key=now()return false
end
local index=OF.util.star_act_index(dQ)
local np=gNetworkPlayers[0]if index==nil or np==nil then return false end
if G.had_star(np.currCourseNum,index)then return false end
return ay({w="star",c=np.currCourseNum,l=np.currLevelNum,a=np.currAreaIndex,s=index+1})==true
end
G.PROGRESS={{flag="SAVE_FLAG_HAVE_WING_CAP",line="The red switch was pressed - wing caps are out"},{flag="SAVE_FLAG_HAVE_METAL_CAP",line="The green switch was pressed - metal caps are out"},{flag="SAVE_FLAG_HAVE_VANISH_CAP",line="The blue switch was pressed - vanish caps are out"},{flag="SAVE_FLAG_HAVE_KEY_1",line="The first Bowser key was won"},{flag="SAVE_FLAG_HAVE_KEY_2",line="The second Bowser key was won"},{flag="SAVE_FLAG_UNLOCKED_BASEMENT_DOOR",line="The basement door was unlocked"},{flag="SAVE_FLAG_UNLOCKED_UPSTAIRS_DOOR",line="The upstairs door was unlocked"},{flag="SAVE_FLAG_MOAT_DRAINED",line="The castle moat was drained"},{flag="SAVE_FLAG_UNLOCKED_PSS_DOOR",line="The slide's star door opened"},{flag="SAVE_FLAG_UNLOCKED_WF_DOOR",line="Whomp's Fortress's star door opened"},{flag="SAVE_FLAG_UNLOCKED_JRB_DOOR",line="Jolly Roger Bay's star door opened"},{flag="SAVE_FLAG_UNLOCKED_CCM_DOOR",line="Cool, Cool Mountain's star door opened"},{flag="SAVE_FLAG_UNLOCKED_BITDW_DOOR",line="The 8-star door to Bowser opened"},{flag="SAVE_FLAG_UNLOCKED_BITFS_DOOR",line="The 30-star door to Bowser opened"},{flag="SAVE_FLAG_UNLOCKED_50_STAR_DOOR",line="The 50-star door opened"},}G.PROGRESS_BURST=2
G.progressWas=nil
G.progressSaid={}G.PROGRESS_WAIT=2
G.CLAIM_WINDOW=3
G.PROGRESS_CAUSE={SAVE_FLAG_HAVE_WING_CAP="cap",SAVE_FLAG_HAVE_METAL_CAP="cap",SAVE_FLAG_HAVE_VANISH_CAP="cap",SAVE_FLAG_HAVE_KEY_1="key",SAVE_FLAG_HAVE_KEY_2="key",SAVE_FLAG_UNLOCKED_BASEMENT_DOOR="door",SAVE_FLAG_UNLOCKED_UPSTAIRS_DOOR="door",SAVE_FLAG_UNLOCKED_PSS_DOOR="door",SAVE_FLAG_UNLOCKED_WF_DOOR="door",SAVE_FLAG_UNLOCKED_JRB_DOOR="door",SAVE_FLAG_UNLOCKED_CCM_DOOR="door",SAVE_FLAG_UNLOCKED_BITDW_DOOR="door",SAVE_FLAG_UNLOCKED_BITFS_DOOR="door",SAVE_FLAG_UNLOCKED_50_STAR_DOOR="door",}G.progressPending={}G.progressBy={}G.causeAt={}G.ownFlags=nil
function G.progress_claim(dH,index)index=tonumber(index)
local row=index~=nil and G.PROGRESS[math.floor(index)]or nil
if row==nil or G.PROGRESS_CAUSE[row.flag]==nil then return false end
if G.progressSaid[row.flag]and G.progressPending[row.flag]==nil then return false end
G.progressBy[row.flag]={li=dH,at=now()}return true
end
function G.say_progress()
local dp=false
for _,row in ipairs(G.PROGRESS)do
local cB=G.progressPending[row.flag]if cB~=nil then
local by=G.progressBy[row.flag]if by~=nil and by.at<cB-G.CLAIM_WINDOW then by=nil end
if by~=nil or now()-cB>=G.PROGRESS_WAIT then
G.progressPending[row.flag]=nil
G.progressBy[row.flag]=nil
local line=OF.lang.t(row.line)
local dU=by~=nil and gNetworkPlayers[by.li]or nil
if dU~=nil and dU.connected then
line=OF.lang.fill("@, by @",line,OF.util.chat_name(dU.name))end
if G.starFeedOn then
for _,entry in ipairs(OF.util.connected_players())do
if not ad(entry.localIndex)then
ah(entry.localIndex,line,nil,"sf")end
end
dp=true
end
end
end
end
return dp
end
function G.cause_frame(m)if m==nil or m.playerIndex~=0 then return false end
local at=now()if m.action~=nil and(m.action==ACT_UNLOCKING_KEY_DOOR or m.action==ACT_UNLOCKING_STAR_DOOR)then
G.causeAt.door=at
end
local floor=m.floor
local on=floor~=nil and floor.object or nil
if on~=nil and id_bhvCapSwitch~=nil
and OF.util.optional("obj_has_behavior_id",0,on,id_bhvCapSwitch)~=0 then
G.causeAt.cap=at
end
if save_file_get_flags==nil then return false end
local flags=save_file_get_flags()if type(flags)~="number"then return false end
local was=G.ownFlags
G.ownFlags=flags
if was==nil or was==flags then return false end
local cl=false
for index,row in ipairs(G.PROGRESS)do
local bit=_G[row.flag]
local c3=G.PROGRESS_CAUSE[row.flag]
local when=c3~=nil and G.causeAt[c3]or nil
if type(bit)=="number"and when~=nil and at-when<=G.CLAIM_WINDOW
and OF.util.has_flag(flags,bit)and not OF.util.has_flag(was,bit)then
ay({w="prog",f=index})cl=true
end
end
return cl
end
function G.watch_progress()if not OF.util.is_host()or save_file_get_flags==nil then return false end
if OF.groups.busy()then
G.progressWas=nil
G.progressPending={}return false
end
local flags=save_file_get_flags()if type(flags)~="number"then return false end
local was=G.progressWas
G.progressWas=flags
if was~=nil and was~=flags then
local bC={}for _,row in ipairs(G.PROGRESS)do
local bit=_G[row.flag]if type(bit)=="number"and OF.util.has_flag(flags,bit)and not OF.util.has_flag(was,bit)then
bC[#bC+1]=row
end
end
if#bC>0 and#bC<=G.PROGRESS_BURST and G.starFeedOn then
for _,row in ipairs(bC)do
if not G.progressSaid[row.flag]then
G.progressSaid[row.flag]=true
G.progressPending[row.flag]=now()end
end
end
end
return G.say_progress()end
local N=nil
local a2=0
local aa=0
local cm,ae=nil,nil
function G.poll()
local text=gGlobalSyncTable[G.POLL_KEY]if text~=cm then
cm=text
ae=G.read_poll(text)if ae~=nil then ae.sent=ae.left end
end
if ae~=nil then ae.left=G.left_now(G.POLL_KEY,ae.sent)end
return ae
end
function G.left_now(key,left)if OF.util.asks(OF.traffic,"left_now")then return OF.traffic.left_now(key,left)end
return left
end
function G.read_poll(text)if type(text)~="string"or text==""then return nil end
local parts=split(text)
local id,left=tonumber(parts[1]),tonumber(parts[2])if id==nil or left==nil or#parts<6 then return nil end
local counts={}for n in string.gmatch(parts[3]or"","%d+")do counts[#counts+1]=tonumber(n)end
local out={id=id,left=left,counts=counts,question=parts[4],answers={}}for i=5,#parts do out.answers[#out.answers+1]=parts[i]end
if#out.answers<G.ANSWERS_MIN then return nil end
for i=1,#out.answers do out.counts[i]=out.counts[i]or 0 end
return out
end
local function bk()
local counts={}for i=1,#N.answers do counts[i]=0 end
for g,n in pairs(N.picks)do
if OF.util.local_from_global(g)~=nil and counts[n]~=nil then
counts[n]=counts[n]+1
end
end
return counts
end
local function ai()if N==nil then
OF.util.publish(G.POLL_KEY,nil)return
end
local counts=bk()
local pieces={tostring(N.id),tostring(N.left),table.concat(counts,","),N.question}for _,dq in ipairs(N.answers)do pieces[#pieces+1]=dq end
OF.util.publish(G.POLL_KEY,table.concat(pieces,aw))end
function G.parse_poll(text)
local parts={}for piece in string.gmatch((text or"")..aw,"([^"..aw.."]*)"..aw)do
parts[#parts+1]=aU(piece)end
local a3=G.clean(table.remove(parts,1)or"")if a3==nil or a3==""then
return nil,"Ask it like this: /poll Which arena? | Bowser 1 | Bowser 3"end
if#a3>G.QUESTION_MAX then
return nil,OF.lang.fill("Keep the question to @ letters.",G.QUESTION_MAX)end
local aT={}for _,piece in ipairs(parts)do
local bD=G.clean(piece)if bD~=nil and bD~=""then
if#bD>G.ANSWER_MAX then
return nil,OF.lang.fill("Keep each answer to @ letters.",G.ANSWER_MAX)end
aT[#aT+1]=bD
end
end
if#aT<G.ANSWERS_MIN or#aT>G.ANSWERS_MAX then
return nil,OF.lang.fill("A poll takes @ answers, split by |.",G.ANSWERS_MIN.."-"..G.ANSWERS_MAX)end
return a3,aT
end
local function cC(bE,aP,b1,cn)if not OF.util.is_host()then return false end
if not may(bE,"vote")then
return false,"Your rank cannot start a poll."end
if cF(bE)then return false,"Not from jail."end
local ok,why=G.may_say(bE,b1.." "..table.concat(cn," "))if not ok then return false,why end
if N~=nil and N.left>0 then
return false,"A poll is already up - one at a time."end
if OF.util.asks(OF.vote,"is_open")and OF.vote.is_open()then
return false,"A vote is up - one question at a time."end
if aa>0 then
return false,OF.lang.fill("The lobby was just asked - another poll in @s.",math.ceil(aa))end
local mine=U[aP]if mine~=nil and mine>0 and not OF.util.is_host_player(bE)then
return false,OF.lang.fill("You asked the last one - your next poll in @s.",math.ceil(mine))end
a2=a2+1
N={id=a2,asker=aP,question=b1,answers=cn,picks={},left=G.POLL_SECONDS}U[aP]=G.POLL_ASKER_WAIT
ai()
OF.notify.send_all("@ asks the lobby - /pick a number","info",5,bg(bE))return true
end
local function bF()if N==nil or N.left<=0 then return end
local counts=bk()
local best,a4=0,0
for _,n in ipairs(counts)do
a4=a4+n
if n>best then best=n end
end
if a4==0 then
OF.notify.send_all("Nobody answered the poll.","info",4)else
local top={}for i,n in ipairs(counts)do
if n==best then top[#top+1]=N.answers[i]end
end
if#top==1 then
OF.notify.send_all("The lobby picked @ (@)","good",6,top[1],
OF.lang.fill("@ of @",best,a4))else
OF.notify.send_all("The poll is level: @","info",6,table.concat(top," / "))end
end
if OF.util.asks(OF.chatlog,"add_system")then
OF.chatlog.add_system("poll: "..N.question.." - "..table.concat(counts,"/"))end
N.left=0
N.shown=G.RESULT_SECONDS
aa=G.POLL_ROOM_WAIT
ai()end
local function pick(dI,cd,id,n)if N==nil or N.left<=0 then return false,"There is no poll up."end
if tonumber(id)~=N.id then return false,"That poll has closed."end
n=math.floor(tonumber(n)or 0)if n<1 or n>#N.answers then
return false,OF.lang.fill("Pick a number from 1 to @.",#N.answers)end
if not bd(dI)then
return false,"You are held - you have no say in votes until the sentence ends."end
N.picks[cd]=n
ai()
local bH=0
for _,entry in ipairs(G.voters())do
if N.picks[network_global_index_from_local(entry.localIndex)]==nil then
bH=bH+1
end
end
if bH==0 then bF()end
return true
end
local function ce(dJ,cf)if N==nil or N.left<=0 then return false,"There is no poll up."end
if N.asker~=cf and not may(dJ,"mute")then
return false,"Only whoever asked it, or a moderator, can take it down."end
N=nil
ai()
OF.notify.send_all("The poll was taken down.","info",4)return true
end
G.ENDMODE_SECONDS=30
G.ENDMODE_WAIT=60
G.ENDMODE_KEY="ofRtv"
local aB={}
local T=0
local aj=0
function G.endmode()
local parts=split(gGlobalSyncTable[G.ENDMODE_KEY]or"")
local left,wait=tonumber(parts[1])or 0,tonumber(parts[4])or 0
if left>0 then
left=G.left_now(G.ENDMODE_KEY,left)elseif wait>0 then
wait=G.left_now(G.ENDMODE_KEY,wait)end
return{left=left,count=tonumber(parts[2])or 0,need=tonumber(parts[3])or 0,wait=wait}end
function G.endmode_voters()
local list={}for _,entry in ipairs(OF.util.connected_players())do
if ad(entry.localIndex)then list[#list+1]=entry end
end
return list
end
function G.endmode_need()return math.floor(#G.endmode_voters()/2)+1
end
local function bO()
local n=0
for g in pairs(aB)do
local i=OF.util.local_from_global(g)if i~=nil and ad(i)then n=n+1 end
end
return n
end
local bq=nil
local function ag()
local value,shape=nil,nil
if T>0 or aj>0 then
local count,need=T>0 and bO()or 0,G.endmode_need()value=table.concat({tostring(T),tostring(count),tostring(need),tostring(aj)},aw)shape=(T>0 and"vote"or"wait")..aw..count..aw..need
end
if shape~=nil and shape==bq and gGlobalSyncTable[G.ENDMODE_KEY]~=nil then
return
end
bq=shape
if gGlobalSyncTable[G.ENDMODE_KEY]~=value then
OF.util.publish(G.ENDMODE_KEY,value)end
end
local function aJ(dd,kind,seconds,value,dr)for _,entry in ipairs(G.endmode_voters())do
OF.notify.send_to(network_global_index_from_local(entry.localIndex),dd,kind,seconds,value,dr)end
end
function G.end_as_timeout()
local modes=OF.gamemodes
local mode=modes.current()if mode~=nil and mode.on_timeout~=nil then mode.on_timeout()end
if modes.state()==modes.ACTIVE then modes.finish(modes.TIME_UP)end
end
local function bI()aB,T,aj={},0,0
ag()aJ("The players voted to end the round.","info",4)if OF.util.asks(OF.chatlog,"add_system")then
OF.chatlog.add_system("the round's players voted to end the round")end
G.end_as_timeout()return true
end
local function bR()aB,T,aj={},0,G.ENDMODE_WAIT
ag()aJ("Not enough votes - the round goes on.","info",4)end
local function b2(c4,bl)
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.ACTIVE then
if OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()then
return false,"/vote endmode ends game-mode rounds, not runs."end
return false,"Nothing is being played - there is no round to end."end
if not ad(c4)then
return false,"Only the round's players vote on ending it."end
if T<=0 then
if aj>0 then
return false,OF.lang.fill("The players just said no - ask again in @s.",aj)end
aB,T={},G.ENDMODE_SECONDS
elseif aB[bl]then
return false,"You already voted to end this round."end
aB[bl]=true
local count,need=bO(),G.endmode_need()ag()if count>=need then return bI()end
aJ("@ wants to end the round - /vote endmode to agree (@ more)","info",4,bg(c4),need-count)return true
end
local function bJ()if T>0 then
T=T-1
if T<=0 then T=0;bR()end
elseif aj>0 then
aj=aj-1
end
ag()end
local function a8()aB,T,aj={},0,0
end
local O=nil
local aQ=0
function G.ready()
local parts=split(gGlobalSyncTable[G.READY_KEY]or"")
local id=tonumber(parts[1])if id==nil then return nil end
return{id=id,left=G.left_now(G.READY_KEY,tonumber(parts[2])or 0),yes=tonumber(parts[3])or 0,no=tonumber(parts[4])or 0,waiting=tonumber(parts[5])or 0}end
local function aR()
local yes,no,bK,aK=0,0,0,{}for _,entry in ipairs(G.voters())do
local cN=O.answers[network_global_index_from_local(entry.localIndex)]if cN==true then yes=yes+1
elseif cN==false then no=no+1;aK[#aK+1]=entry.localIndex
else bK=bK+1;aK[#aK+1]=entry.localIndex end
end
return yes,no,bK,aK
end
local function ao()if O==nil then
OF.util.publish(G.READY_KEY,nil)return
end
local yes,no,de=aR()
OF.util.publish(G.READY_KEY,table.concat({tostring(O.id),tostring(O.left),tostring(yes),tostring(no),tostring(de)},aw))end
local function bn()if O==nil or O.left<=0 then return end
local yes,no,df,br=aR()O.left=0
O.shown=G.RESULT_SECONDS
ao()
OF.notify.send_all("Ready check: @ ready","info",5,
OF.lang.fill("@ of @",yes,yes+no+df))if#br>0 then
local names={}for _,i in ipairs(br)do names[#names+1]=aC(i)end
local line=OF.lang.fill("Not ready: @",table.concat(names,", "))
local a5=OF.util.local_from_global(O.asker)if a5~=nil then ah(a5,line,nil,"r")end
if a5~=0 then ah(0,line,nil,"r")end
for _,i in ipairs(br)do
OF.notify.send_to(network_global_index_from_local(i),"Not ready? /sitout sits you out of the next round.","info",6)end
end
end
local function cg(dK,bo)if not may(dK,"message")then
return false,"Your rank cannot start a ready check."end
if OF.util.asks(OF.gamemodes,"state")and OF.gamemodes.state()~=OF.gamemodes.OFF then
return false,"A round is on - ask who is ready before the next one."end
if O~=nil and O.left>0 then return false,"A ready check is already up."end
aQ=aQ+1
O={id=aQ,asker=bo,answers={},left=G.READY_SECONDS}O.answers[bo]=true
ao()
OF.notify.send_all("Ready? Answer in /mm > Players > Talk to the lobby","info",6)return true
end
local function b3(dL,ch,id,yes)if O==nil or O.left<=0 then return false,"There is no ready check up."end
if tonumber(id)~=O.id then return false,"That ready check has closed."end
if not bd(dL)then
return false,"You are held - you have no say in votes until the sentence ends."end
O.answers[ch]=(yes==true)ao()
local _,_,dg=aR()if dg==0 then bn()end
return true
end
local ak=nil
function G.countdown()
local parts=split(gGlobalSyncTable[G.CLOCK_KEY]or"")
local left=tonumber(parts[1])if left==nil then return nil end
return{left=G.left_now(G.CLOCK_KEY,left),text=parts[2]or""}end
function G.parse_seconds(text)text=string.lower(aU(text))
local m,s=string.match(text,"^(%d+)m(%d+)s?$")if m~=nil then return tonumber(m)*60+tonumber(s)end
local n,dV=string.match(text,"^(%d+)([ms]?)$")if n==nil then return nil end
if dV=="m"then return tonumber(n)*60 end
return tonumber(n)end
local function ax()if ak==nil then
OF.util.publish(G.CLOCK_KEY,nil)return
end
OF.util.publish(G.CLOCK_KEY,tostring(ak.left)..aw..ak.text)end
local function ci(cD,dD,seconds,text)if not may(cD,"message")then
return false,"Your rank cannot start a countdown."end
if cF(cD)then return false,"Not from jail."end
if seconds==0 then
if ak==nil then return false,"There is no countdown running."end
ak=nil
ax()
OF.notify.send_all("The countdown was stopped.","info",4)return true
end
seconds=math.floor(tonumber(seconds)or-1)if seconds<G.CLOCK_MIN or seconds>G.CLOCK_MAX then
return false,"A countdown runs from 3 seconds to 60 minutes."end
text=G.clean(text or"",40)if text==nil then return false,"Keep the words to 40 letters."end
if text~=""then
local ok,why=G.may_say(cD,text)if not ok then return false,why end
end
ak={left=seconds,text=text}ax()return true
end
G.ANNOUNCE_MOST=5
G.ANNOUNCE_LEN=100
G.announceLines={}G.announceEvery=10
local ab=1
local R=nil
local function cX(c5,cj,op,text)if not OF.util.is_host()then return false end
if not may(c5,"message")then
return false,"Your rank cannot set the lobby's announcements."end
if op=="clear"then
G.announceLines={}ab,R=1,nil
return true
end
if op=="list"then
local here=OF.util.local_from_global(cj)if here==nil then return false end
if#G.announceLines==0 then
ah(here,OF.lang.t("No announcements. /announce <words> adds one."),nil,"n")end
for i,line in ipairs(G.announceLines)do
ah(here,i..". "..line,nil,"n")end
ah(here,OF.lang.fill("One every @ minutes.",G.announceEvery),nil,"n")return true
end
if op=="every"then
local bf=math.floor(tonumber(text)or 0)if bf<1 or bf>60 then return false,"Every 1 to 60 minutes."end
G.announceEvery=bf
R=bf*60
return true
end
text=G.clean(text or"",G.ANNOUNCE_LEN)if text==nil then
return false,OF.lang.fill("Keep an announcement to @ letters.",G.ANNOUNCE_LEN)end
if text==""then return false,"/announce <words> adds a line."end
local dh,why=G.may_say(c5,text)if not dh then return false,why end
if#G.announceLines>=G.ANNOUNCE_MOST then
return false,"Five lines at most - /announce clear starts again."end
table.insert(G.announceLines,text)if R==nil then R=G.announceEvery*60 end
return true
end
function G.announce_now()if not OF.util.is_host()then return false end
local count=#G.announceLines
if count==0 then return false end
if ab>count then ab=1 end
local line=G.announceLines[ab]ab=ab%count+1
for _,entry in ipairs(OF.util.connected_players())do
local dW=not OF.groups.affects(entry.localIndex)if not dW then
OF.notify.send_to(network_global_index_from_local(entry.localIndex),"@","info",8,line)end
end
return true
end
local a9=nil
function G.forget()G.myPick,G.myReady={},{}G.lastWhisperFrom=nil
if not OF.util.is_host()then return end
a9=nil
N,O,ak=nil,nil,nil
aX,U={},{}a8()aH,aI={},{}G.progressWas,G.progressSaid=nil,{}bN()aa=0
G.announceLines,G.announceEvery={},10
ab=1
R=nil
OF.util.publish(G.POLL_KEY,nil)
OF.util.publish(G.READY_KEY,nil)
OF.util.publish(G.CLOCK_KEY,nil)
OF.util.publish(G.ENDMODE_KEY,nil)end
function G.request(al,P,data)if not OF.util.is_host()then return false end
if type(data)~="table"then return false end
local w=data.w
if w=="t"or w=="w"then
if not may(al,"chat")then
return false,"The lobby is quiet - you cannot talk right now."end
local text=G.clean(data.t,G.TEXT_MAX)if text==nil then return false,"That is too long for one line."end
if text==""then return false,"Say something after the command."end
local ok,why=G.may_say(al,text)if not ok then return false,why end
if cS(P)then return false,"Slow down a little."end
if w=="t"then return cT(al,P,text)end
return ca(al,P,data.to,text)elseif w=="kf"then
return cJ(al,P,data)elseif w=="star"then
return cK(al,P,data)elseif w=="prog"then
return G.progress_claim(al,data.f)elseif w=="poll"then
local b4,co=G.parse_poll(data.t)if b4==nil then return false,co end
return cC(al,P,b4,co)elseif w=="pick"then
return pick(al,P,data.id,data.n)elseif w=="unpoll"then
return ce(al,P)elseif w=="endmode"then
return b2(al,P)elseif w=="check"then
return cg(al,P)elseif w=="ready"then
return b3(al,P,data.id,data.y==1)elseif w=="clock"then
return ci(al,P,tonumber(data.n),data.t)elseif w=="ann"then
return cX(al,P,data.op,data.t)end
return false
end
local function b5(data)
local c6,bp=OF.util.asked_by(data)if c6==nil then return end
local ok,why=G.request(c6,bp,data)if not ok and why~=nil then OF.util.tell_asker(bp,OF.lang.t(why))end
end
local function b6(data)if not OF.util.from_host(data)then return end
local who=nil
if data.c=="kf"and tonumber(data.a)~=nil and tonumber(data.v)~=nil then
who={a=tonumber(data.a),v=tonumber(data.v)}end
G.show_line(data.t,tonumber(data.f),data.c,who)end
local function cO(data)if type(data)~="table"then return end
if data.ofp==G.PACKET_ASK then
b5(data)elseif data.ofp==G.PACKET_LINE then
b6(data)end
end
local am=nil
function G.second()if not OF.util.is_host()then return end
local modes=OF.gamemodes
local round=modes~=nil and(tostring(modes.state())..":"..tostring(gGlobalSyncTable.ofGmKey))or nil
if round~=a9 then
a9=round
a8()bN()end
bJ()if aa>0 then aa=aa-1 end
for g,left in pairs(U)do
if left<=1 then U[g]=nil else U[g]=left-1 end
end
if N~=nil then
if N.left>0 then
N.left=N.left-1
if N.left<=0 then N.left=1;bF()end
else
N.shown=(N.shown or 0)-1
if N.shown<=0 then N=nil;ai()end
end
end
if O~=nil then
if O.left>0 then
O.left=O.left-1
if O.left<=0 then O.left=1;bn()end
else
O.shown=(O.shown or 0)-1
if O.shown<=0 then O=nil;ao()end
end
end
if R~=nil and#G.announceLines>0 then
R=R-1
if R<=0 then
R=G.announceEvery*60
G.announce_now()end
end
if ak~=nil then
ak.left=ak.left-1
if ak.left<=0 then
local dt=ak.text
ak=nil
ax()if dt~=""then
OF.notify.send_all("@ - time!","good",5,dt)else
OF.notify.send_all("The countdown is over.","good",5)end
end
end
end
function G.republish_clocks()if not OF.util.is_host()then return false end
local any=false
if N~=nil and N.left>0 then ai();any=true end
if O~=nil and O.left>0 then ao();any=true end
if ak~=nil and ak.left>0 then ax();any=true end
if T>0 or aj>0 then
bq=nil
ag()any=true
end
return any
end
local function ck()if not OF.util.is_host()then return end
G.pump_feed()G.watch_progress()
local at=now()if am==nil then am=at end
local steps=0
while at-am>=1 and steps<5 do
am=am+1
steps=steps+1
G.second()end
if at-am>=1 then am=at end
end
local function cY(m)if m==nil or not OF.util.is_host()then return end
local g=network_global_index_from_local(m.playerIndex)aB[g]=nil
aX[g]=nil
aH[g]=nil
local mine=tostring(g)..":"for key in pairs(aI)do
if string.sub(key,1,#mine)==mine then aI[key]=nil end
end
U[g]=nil
if N~=nil then N.picks[g]=nil end
if O~=nil then O.answers[g]=nil end
end
function G.stands_down()return OF.groups.busy()and not OF.groups.free_here()end
G.myPick={}G.myReady={}
function G.poll_lines()
local p=G.poll()if p==nil then return nil end
local top
if p.left>0 then
top=p.question.."   "..p.left.."s"else
top=OF.lang.fill("Poll: @",p.question)end
local ba={}
local cZ=OF.util.gold()for i,du in ipairs(p.answers)do
local mark=G.myPick[p.id]==i and"> "or""ba[#ba+1]={text=mark..i..". "..du.."   "..(p.counts[i]or 0),scale=0.7,r=cZ.r,g=cZ.g,b=cZ.b}end
if p.left>0 then
ba[#ba+1]={text=OF.lang.t("/pick 1, /pick 2 ...   or on the menu"),scale=0.6}end
return top,ba
end
local function dv()if OF.util.menu_has_screen()then return end
if G.stands_down()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
local c=G.countdown()if c~=nil then
local line=OF.util.asks(OF.gamemodes,"clock")and OF.gamemodes.clock(c.left)or tostring(c.left)if c.text~=""then line=c.text.."   "..line end
OF.util.banner(line,1.0,255,255,255,255,{accent=OF.GOLD})end
local top,dw=G.poll_lines()if top~=nil then
OF.util.banner(top,0.85,255,255,255,255,{accent=OF.GOLD,under=dw})end
local r=G.ready()if r~=nil then
local line=OF.lang.fill("Ready check   @",OF.lang.fill("@ of @ ready",r.yes,r.yes+r.no+r.waiting))
local dX=r.left>0 and(G.myReady[r.id]==nil
and OF.lang.t("/mm > Players > Talk to the lobby:   I am ready   or   Not yet")or(G.myReady[r.id]and OF.lang.t("You are ready")or OF.lang.t("You are not ready")))or OF.lang.t("the check is over")
OF.util.banner(line,0.85,255,255,255,255,{accent=OF.GOLD,under={text=dX,scale=0.7}})end
end
local aL=nil
local function dM()
local c=G.countdown()
local left=c~=nil and c.left or nil
if left~=aL then
if left==10 and not G.stands_down()and OF.util.asks(OF.sounds,"play")then
OF.sounds.play(OF.sounds.WARN)elseif left==nil and aL~=nil and aL<=2
and not G.stands_down()and OF.util.asks(OF.sounds,"play")then
OF.sounds.play(OF.sounds.GO)end
aL=left
end
end
local function X(ok,why)if ok then return true end
if why~=nil then OF.util.report(false,why)end
return true
end
function G.split_name(d3)
local aM={}for word in string.gmatch(d3 or"","%S+")do aM[#aM+1]=word end
for n=#aM-1,1,-1 do
local name=table.concat(aM," ",1,n)for _,entry in ipairs(OF.util.connected_players())do
if string.lower(OF.util.plain(entry.np.name))==string.lower(name)then
return entry.localIndex,table.concat(aM," ",n+1)end
end
end
if#aM>=2 then
local target=OF.util.find_player_by_name(aM[1])if target~=nil then return target,table.concat(aM," ",2)end
end
return nil
end
function G.chat_team(dR)
local rule,mode=bL()if rule~=nil and rule.mates and mode~=nil and type(mode.team_line)=="function"and OF.gamemodes.role(0)~=rule.ghosts then
local ok,why=mode.team_line(dR)if ok then return true end
if why~=nil then return X(false,why)end
end
local key,why=G.channel_of(0)if key==nil then return X(false,why)end
return X(ay({w="t",t=dR}))end
function G.chat_whisper(dA)if aU(dA)==""or aU(dA)=="help"then
OF.util.chat(OF.lang.t("/w <name> <words> - only they see it. /r answers the last whisper."))
OF.util.chat(OF.lang.t("The host's chat log keeps a copy, like every other line in the lobby."),nil,{more=true})return true
end
local target,text=G.split_name(dA)if target==nil then
return X(false,"Whisper to whom? /w <name> <words>")end
return X(ay({w="w",t=text,to=network_global_index_from_local(target)}))end
function G.chat_reply(d4)if G.lastWhisperFrom==nil
or OF.util.local_from_global(G.lastWhisperFrom)==nil then
return X(false,"Nobody has whispered to you.")end
return X(ay({w="w",t=d4,to=G.lastWhisperFrom}))end
function G.chat_poll(bP)bP=aU(bP)
local p=G.poll()if bP==""then
if p==nil or p.left<=0 then
OF.util.chat(OF.lang.t("/poll Which arena? | Bowser 1 | Bowser 3 - two to six answers."))return true
end
OF.util.chat(p.question.."  "..p.left.."s")for i,dB in ipairs(p.answers)do
OF.util.chat(i..". "..dB.."  "..(p.counts[i]or 0),nil,{more=true})end
return true
end
if string.lower(bP)=="cancel"then return X(ay({w="unpoll"}))end
if string.match(bP,"^%d$")then return G.chat_pick(bP)end
local c_,di=G.parse_poll(bP)if c_==nil then return X(false,di)end
return X(ay({w="poll",t=bP}))end
function G.chat_pick(d5)
local p=G.poll()if p==nil or p.left<=0 then return X(false,"There is no poll up.")end
local n=tonumber(aU(d5))if n==nil or n<1 or n>#p.answers then
return X(false,OF.lang.fill("Pick a number from 1 to @.",#p.answers))end
G.myPick[p.id]=n
return X(ay({w="pick",id=p.id,n=n}))end
function G.chat_endmode()return X(ay({w="endmode"}))end
function G.chat_readycheck()return X(ay({w="check"}))end
function G.answer_ready(yes)
local r=G.ready()if r==nil or r.left<=0 then return false,"There is no ready check up."end
G.myReady[r.id]=yes
return ay({w="ready",id=r.id,y=yes and 1 or 0})end
function G.chat_announce(cP)cP=aU(cP)
local word,rest=string.match(cP,"^(%S*)%s*(.*)$")word=string.lower(word or"")if cP==""or word=="list"then return X(ay({w="ann",op="list"}))end
if word=="clear"then return X(ay({w="ann",op="clear"}))end
if word=="every"then return X(ay({w="ann",op="every",t=rest}))end
return X(ay({w="ann",op="add",t=cP}))end
function G.chat_countdown(c7)c7=aU(c7)if string.lower(c7)=="stop"then return X(ay({w="clock",n=0}))end
local first,rest=string.match(c7,"^(%S+)%s*(.*)$")
local seconds=first~=nil and G.parse_seconds(first)or nil
if seconds==nil then
return X(false,"/countdown 90 Race starts - or 5m, or 1m30. /countdown stop ends it.")end
return X(ay({w="clock",n=seconds,t=rest}))end
function G.time_left_text()
local modes=OF.gamemodes
if modes==nil or modes.state()==modes.OFF then
if OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()then
return OF.lang.t("A run is on - it ends when somebody finishes.")end
return OF.lang.t("No round is being played.")end
local left=modes.time_left()if left==nil then return OF.lang.t("This round has no clock - it ends when it is won.")end
return OF.lang.fill("@ left in this round.",modes.clock(left))end
function G.next_text()
local bb=gGlobalSyncTable.ofQueueNext
if gGlobalSyncTable.ofQueueOn==true and type(bb)=="string"and bb~=""then
if OF.util.asks(OF.rounds,"localize")then bb=OF.rounds.localize(bb)end
return OF.lang.fill("Next: @",bb)end
if OF.util.asks(OF.playlist,"is_on")and OF.playlist.is_on()then
return OF.lang.t("Next: the lobby picks when this one ends.")end
return OF.lang.t("Nothing is lined up - the host picks the next round.")end
hook_event(HOOK_ON_PACKET_RECEIVE,cO)hook_event(HOOK_UPDATE,function()ck()dM()end)hook_event(HOOK_ON_PLAYER_DISCONNECTED,cY)hook_event(HOOK_ON_HUD_RENDER,dv,{group="any"})hook_event(HOOK_ON_INTERACT,function(m,d6,b7,cE)G.took_a_star(m,d6,b7,cE)end)hook_event(HOOK_BEFORE_MARIO_UPDATE,G.note_stars_before,OF.LOCAL_MARIO)hook_event(HOOK_MARIO_UPDATE,G.cause_frame,OF.LOCAL_MARIO)hook_chat_command("t","<words> - only your own side or role sees it, in a round that has them",
function(d7)return G.chat_team(d7 or"")end)hook_chat_command("w","<name> <words> - whisper to one player",
function(d8)return G.chat_whisper(d8 or"")end)hook_chat_command("r","<words> - answer the last whisper",
function(d9)return G.chat_reply(d9 or"")end)hook_chat_command("poll","<question> | <answer> | <answer> - ask the lobby, two to six answers",
function(ea)return G.chat_poll(ea or"")end)hook_chat_command("pick","<number> - answer the poll",
function(eb)return G.chat_pick(eb or"")end)hook_chat_command("countdown","<seconds> <words> - a clock on every screen, or stop",
function(ec)return G.chat_countdown(ec or"")end)hook_chat_command("announce","<words> - a line that comes round as a toast; list, clear, every <minutes>",
function(ed)return G.chat_announce(ed or"")end)hook_chat_command("next","- what plays after this round",
function()OF.util.chat(G.next_text());return true end)hook_chat_command("offlood","[list|clear|export] - host: Flood practice on or off, its stored times and routes",
function(ee)if not OF.util.is_host()then
OF.util.report(false,"Only the host can do that.")return true
end
local flood=OF.gamemodes~=nil and OF.gamemodes.BY_KEY~=nil and OF.gamemodes.BY_KEY.flood or nil
if flood==nil or flood.offlood_command==nil then return false end
return flood.offlood_command(ee)end)hook_event(HOOK_ON_MODS_LOADED,function()
local panel=OF.panel
if panel==nil or type(panel.PAGES)~="table"then return end
if panel.PAGES.lobbytalk~=nil then return end
panel.PAGES.lobbytalk={title="Talk to the lobby",tab="players",up="players",build=function()return G.build_page(panel)end,}end)
function G.summary()
local p=G.poll()if p~=nil and p.left>0 then return OF.lang.t("a poll is up")end
local r=G.ready()if r~=nil and r.left>0 then return OF.lang.t("asking who is ready")end
if G.countdown()~=nil then return OF.lang.t("a clock is running")end
return""end
function G.endmode_rows(panel)
local rows={}
local e=G.endmode()if e.left<=0 then return rows end
local c8=OF.lang.fill("@ of @",e.count,e.need)if ad(0)then
rows[#rows+1]=panel.with_help(panel.with_right(panel.row(
OF.lang.t("Agree to end this round"),255,255,255,
function()G.chat_endmode()end),c8),
OF.lang.fill("the round's players are voting - @s left",e.left))else
rows[#rows+1]=panel.with_right(panel.label_row(
OF.lang.t("The players are voting to end the round")),c8)end
return rows
end
function G.ask_pop(panel,rows)
local ef=panel.text_is
local b8=panel.pop_gather(rows,{ef(OF.lang.t("Ask who is ready")),ef(OF.lang.t("Count down one minute")),ef(OF.lang.t("+ Poll the lobby on the next mode")),},OF.lang.t("Ask the lobby..."),OF.lang.t("who is ready, a minute's countdown, or a poll on the next mode"))if b8==rows then return rows end
local out,c9={},nil
for _,r in ipairs(b8)do
if r.pop~=nil and c9==nil and OF.util.plain(tostring(r.text or""))==OF.util.plain(OF.lang.t("Ask the lobby..."))then
c9=r
else
out[#out+1]=r
end
end
if c9~=nil then table.insert(out,1,c9)end
local kept={}for i,r in ipairs(out)do
local cp=out[i+1]
local empty=r.heading==true and(cp==nil or cp.heading==true or cp.exit==true
or(cp.action==nil and cp.pop==nil and OF.util.plain(tostring(cp.text or""))==""))if not empty then kept[#kept+1]=r end
end
return kept
end
function G.build_page(panel)
local rows={}
local function add(r,help)rows[#rows+1]=panel.with_help(r,help)end
local p=G.poll()if p~=nil and p.left>0 then
rows[#rows+1]=panel.header_row(OF.lang.t("Poll"))rows[#rows+1]=panel.label_row(OF.lang.fill("@   (@s left)",p.question,p.left))for i,dC in ipairs(p.answers)do
local n=i
add(panel.with_right(panel.row(panel.tick(G.myPick[p.id]==i,dC),255,255,255,function()G.chat_pick(tostring(n))end),tostring(p.counts[i]or 0)),OF.lang.t("your answer - you can change it"))end
add(panel.row(OF.lang.t("Take the poll down"),255,200,120,
function()X(ay({w="unpoll"}))end),
OF.lang.t("whoever asked it, or a moderator"))end
local r=G.ready()rows[#rows+1]=panel.header_row(OF.lang.t("Ready check"))if r~=nil and r.left>0 then
add(panel.with_tone(panel.row(panel.tick(G.myReady[r.id]==true,OF.lang.t("I am ready")),120,255,120,function()X(G.answer_ready(true))end),"go"),
OF.lang.fill("@ of @ ready",r.yes,r.yes+r.no+r.waiting))add(panel.row(panel.tick(G.myReady[r.id]==false,OF.lang.t("Not yet")),255,200,120,function()X(G.answer_ready(false))end),
OF.lang.t("whoever asked is told who is not ready"))else
add(panel.gated_row("message",OF.lang.t("Ask who is ready"),255,255,255,
function()G.chat_readycheck()end),
OF.lang.t("everybody answers ready or not yet, between rounds"))end
rows[#rows+1]=panel.header_row(OF.lang.t("Round"))if OF.util.asks(OF.vote,"round_rows")then
local dN={["To vote about a player, open them first."]=true,["Anything else: type /vote and the question, in chat."]=true,["Your own poll: /vote question | answer | another"]=true,["One question at a time, never the same one twice."]=true}for _,r in ipairs(OF.vote.round_rows(panel))do
local dY=r.action==nil and OF.util.plain(tostring(r.text or""))or nil
local note=false
for dO in pairs(dN)do
if dY==OF.util.plain(OF.lang.t(dO))then note=true end
end
if not note then rows[#rows+1]=r end
end
end
rows[#rows+1]=panel.label_row(G.time_left_text())rows[#rows+1]=panel.label_row(G.next_text())rows[#rows+1]=panel.header_row(OF.lang.t("Clock"))
local c=G.countdown()if c~=nil then
add(panel.gated_row("message",OF.lang.t("Stop the countdown"),255,200,120,
function()G.chat_countdown("stop")end),
OF.lang.t("takes the clock off every screen"))else
add(panel.gated_row("message",OF.lang.t("Count down one minute"),255,255,255,
function()G.chat_countdown("60")end),
OF.lang.t("/countdown 5m Race starts puts words and any length on it"))end
rows[#rows+1]=panel.header_row(OF.lang.t("In chat"))if p==nil or p.left<=0 then
rows[#rows+1]=panel.label_row(OF.lang.t("/poll Which one? | A | B - starts a poll"))end
rows[#rows+1]=panel.label_row(OF.lang.t("/vote endmode - the round's players vote to end it"))rows[#rows+1]=panel.label_row(OF.lang.t("/t words - only your own side or role, in a round"))rows[#rows+1]=panel.label_row(OF.lang.t("/w name words - one player; /r answers the last one"))rows[#rows+1]=panel.label_row(OF.lang.fill("/announce words - comes round every @ minutes",G.announceEvery))add(panel.host_row("settings",panel.tick(G.starFeedOn,OF.lang.t("Star feed in chat")),255,255,255,function()G.starFeedOn=not G.starFeedOn end,panel.ask_host(panel.STAR_FEED_ACTION)),
OF.lang.t("a line when somebody outside a round gets a star"))rows[#rows+1]=panel.back_row("players")return G.ask_pop(panel,rows)end
