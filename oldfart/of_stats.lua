OF=OF or{}
OF.stats=OF.stats or{}
local G=OF.stats
local aS=16
local O={"ofBoardTonight","ofBoardTonight2"}G.NIGHT_KEYS=O
G.BOARD_KEYS={"ofBoardTonight","ofBoardTonight2"}
local aM=190
local aD=12
local aF=4
local aa=9999
G.session=G.session or{}G.SESSION_CAP=64
G.SESSION_TRIM_AT=0.90
G.SESSION_TRIM_TO=0.75
G.SESSION_TOURNEY_AT=0.85
local function ak()if get_global_timer~=nil then return get_global_timer()or 0 end
return 0
end
function G.session_rows()
local n=0
for _ in pairs(G.session)do n=n+1 end
return n
end
local function a4()
local here={}for _,entry in ipairs(OF.util.connected_players())do
local aO,named=OF.util.player_identities(entry.localIndex)if aO~=nil then here[aO]=true end
if named~=nil then here[named]=true end
end
return here
end
function G.trim_session(target,a7)target=math.max(0,math.floor(tonumber(target)or 0))
local count=G.session_rows()if count<=target then return 0 end
local here=a4()
local aT={}for am,row in pairs(G.session)do
if not here[am]and am~=a7 then
aT[#aT+1]={id=am,seen=row.seen or 0}end
end
table.sort(aT,function(a,b)if a.seen~=b.seen then return a.seen<b.seen end
return a.id<b.id
end)
local az=0
for _,entry in ipairs(aT)do
if count<=target then break end
G.session[entry.id]=nil
if G.streaks~=nil then G.streaks[entry.id]=nil end
count=count-1
az=az+1
end
return az
end
local function av()return math.floor(G.SESSION_CAP*G.SESSION_TRIM_TO)end
function G.keep_session_in_bounds(a8)if G.session_rows()<math.ceil(G.SESSION_CAP*G.SESSION_TRIM_AT)then
return 0
end
return G.trim_session(av(),a8)end
function G.make_room_for_tournament()if G.session_rows()<math.ceil(G.SESSION_CAP*G.SESSION_TOURNEY_AT)then
return 0
end
return G.trim_session(av())end
local function U(ao)
local row=G.session[ao]if row==nil then
if not G.seenEnrolled and OF.util.asks(OF.util,"on_forget_seat")then
G.seenEnrolled=OF.util.on_forget_seat("stats.session_seen",G.stamp_leaving)end
row={wins=0,rounds=0,playerName="?",modes={}}G.session[ao]=row
G.keep_session_in_bounds(ao)end
row.seen=ak()return row
end
local function aG(aU)
local a5,named=OF.util.player_identities(aU)
local now=ak()for _,ap in ipairs({a5 or false,named or false})do
if ap and G.session[ap]~=nil then
G.session[ap].seen=now
end
end
end
G.stamp_leaving=aG
local function ae(row,aA)if row.modes[aA]==nil then
row.modes[aA]={rounds=0,wins=0,best=0}end
return row.modes[aA]end
local function aE(row,np)if np~=nil and np.name~=nil and np.name~=""then
row.playerName=OF.util.name_safe(np.name)end
end
G.FAMILY_ORDER={"chase","survive","collect","hold","other"}G.FAMILY_NAMES={chase="Chases",survive="Survival",collect="Collecting",hold="Objectives",other="Other rounds",}G.FAMILY_OF={oneflag="hold",shooter="chase",bounty="chase",hideseek="chase",fuserush="chase",manhunt="chase",turncoat="chase",infected="chase",hotpotato="chase",camohunt="chase",turbosoccer="hold",breakthrough="hold",rimrush="hold",shellpuck="hold",flood="survive",lasttile="survive",copsandrobbers="chase",frosttag="chase",rocketarena="chase",wanted="chase",rabbitchase="collect",bombsort="collect",flyguy="collect",snd="hold",lakitu="chase",onoffclimb="collect",trapline="collect",tethertower="collect",swingback="survive",noodlebrawl="survive",beaconwar="survive",megarampage="chase",shellbattle="chase",assassins="chase",horde="survive",laststanding="survive",spots="survive",line="survive",sumo="survive",hexheat="survive",glassbridge="survive",drumroll="survive",coinrush="collect",bank="collect",silverfive="collect",bossrush="collect",shellrace="collect",skytumble="collect",downhill="collect",knockout="survive",bumperballs="survive",chompfever="survive",neonwake="survive",orbfeast="collect",coilclash="collect",patchwork="collect",teeter="collect",swarmblaster="survive",balloonbrawl="survive",lastspark="survive",crookedhand="survive",tabletop="collect",plankpanic="collect",splitsecond="collect",molepatch="collect",giltframe="collect",inkrelay="other",lostlakitu="collect",deflect="survive",lavaleave="survive",bombsaway="survive",hotrope="survive",booksquirm="survive",wallrush="survive",blizzard="survive",bombxing="survive",blastgrid="survive",blast="other",prophunt="chase",koth="hold",domination="hold",railhaul="hold",vaultline="collect",plunge="collect",skyrally="collect",ctf="hold",crown="hold",football="hold",volleyball="hold",dodgeball="hold",fastbreak="hold",icehockey="hold",golf="collect",tennis="collect",greendemon="survive",oitc="chase",gungame="chase",skyaces="chase",hideballoon="collect",sardines="chase",}
function G.family_of(aP)if aP==nil then return nil end
return G.FAMILY_OF[aP]or"other"end
function G.tonight()
local list={}for a0,row in pairs(G.session)do
if(row.rounds or 0)>0 or(row.wins or 0)>0 then
table.insert(list,{id=a0,name=row.playerName,wins=row.wins,rounds=row.rounds})end
end
table.sort(list,function(a,b)if a.wins~=b.wins then return a.wins>b.wins end
if a.rounds~=b.rounds then return a.rounds>b.rounds end
return a.name<b.name
end)return list
end
function G.mode_board(aQ)if aQ==nil then return nil end
if not OF.util.is_host()then return nil end
local list={}for a1,row in pairs(G.session)do
local aB=row.modes~=nil and row.modes[aQ]or nil
if aB~=nil and((aB.rounds or 0)>0 or(aB.wins or 0)>0)then
table.insert(list,{id=a1,name=row.playerName,wins=aB.wins or 0,rounds=aB.rounds or 0,best=aB.best or 0})end
end
table.sort(list,function(a,b)if a.wins~=b.wins then return a.wins>b.wins end
if a.rounds~=b.rounds then return a.rounds>b.rounds end
if a.best~=b.best then return a.best>b.best end
return a.name<b.name
end)return list
end
G.MODE_BOARD_ROWS=8
G.streaks=G.streaks or{}G.RUN_ENDED_AT=3
G.GIANT_RUN=5
local function aN(aV,won)
local ad=OF.util.player_id(aV)if ad==nil then return 0 end
if not won then
G.streaks[ad]=0
return 0
end
local run=(G.streaks[ad]or 0)+1
G.streaks[ad]=run
return run
end
local function aH(a6)if not OF.util.asks(OF.gamemodes,"played")then return end
local mode=OF.gamemodes.current()if mode~=nil and OF.util.asks(OF.records,"harvest")then
OF.records.harvest(mode,OF.gamemodes.played(),a6)end
if mode==nil or mode.key==nil or mode.scoreIsTime then return end
for _,entry in ipairs(OF.gamemodes.played())do
local row=gPlayerSyncTable[entry.localIndex]
local score=tonumber(OF.util.row_score(row))or 0
if score==score and score>0 then
local aJ=OF.util.player_id(entry.localIndex)if aJ~=nil then
local a9=ae(U(aJ),mode.key)if math.floor(score)>a9.best then a9.best=math.floor(score)end
end
end
end
end
function G.record_round(R)if not OF.util.is_host()then return end
if OF.util.asks(OF.gamemodes,"is_waiting")and OF.gamemodes.is_waiting()then return nil end
local aC,aj=nil,nil
if type(R)=="table"then
aC=R.team
if R.names~=nil then
aj={}for _,name in ipairs(R.names)do aj[name]=true end
end
end
local mode=nil
if OF.util.asks(OF.gamemodes,"current")then mode=OF.gamemodes.current()end
local T,N=nil,nil
local P,X=nil,0
local aW={}
local ab=nil
for _,entry in ipairs(OF.gamemodes.participants())do
local won=false
if aC~=nil then
won=OF.util.asks(OF.teams,"of")and OF.teams.of(entry.localIndex)==aC
elseif aj~=nil then
won=aj[entry.np.name]==true
elseif type(R)=="string"and R~=""then
won=entry.np.name==R
end
local aq=OF.util.player_id(entry.localIndex)if aq~=nil then
local row=U(aq)aE(row,entry.np)row.rounds=row.rounds+1
if won then row.wins=row.wins+1 end
if mode~=nil and mode.key~=nil then
local aX=ae(row,mode.key)aX.rounds=aX.rounds+1
if won then aX.wins=aX.wins+1 end
end
if won then
X=X+1
P=entry.localIndex
aW[#aW+1]=entry.localIndex
end
local ag=G.streaks[aq]or 0
local ba=aN(entry.localIndex,won)or 0
if won and ba==G.GIANT_RUN and ab==nil then
ab=row.playerName
end
if not won and ag>=G.RUN_ENDED_AT
and ag>(T or 0)then
T,N=ag,row.playerName
end
end
end
if ab~=nil and ab~=""and ab~="?"then
OF.notify.send_all("@ has won @ in a row","star",7,ab,G.GIANT_RUN)end
if T~=nil and N~=nil and N~=""and N~="?"then
local J=nil
if X==1 and P~=nil then
local aR=OF.util.player_id(P)
local row=aR~=nil and G.session[aR]or nil
J=(row~=nil and row.playerName)or nil
local bf=gNetworkPlayers[P]if(J==nil or J=="?")and bf~=nil
and bf.name~=nil and bf.name~=""then
J=OF.util.name_safe(bf.name)end
end
if J~=nil and J~=""and J~="?"then
OF.notify.send_all("@ ends @","star",7,J,
OF.lang.fill("@'s run of @",N,T))else
OF.notify.send_all("@'s run of @ is over","star",7,N,T)end
end
aH(aW)G.publish()end
function G.record_race_win(aw)if not OF.util.is_host()then return end
local aK=OF.util.player_id(aw)if aK==nil then return end
local row=U(aK)aE(row,gNetworkPlayers[aw])row.wins=row.wins+1
G.publish()end
local function clean(name,most)name=OF.util.plain(tostring(name))name=string.gsub(name,"[|;]","/")return OF.util.short_name(name,most or aD)end
local function ah(value)value=tonumber(value)or 0
if value~=value then value=0 end
value=math.floor(value)if value<0 then value=0 end
if value>aa then value=aa end
return tostring(value)end
local function aY(list)
local wanted={}for index,entry in ipairs(list)do
if index>aS then break end
table.insert(wanted,entry)end
return(OF.util.pack_to_keys(wanted,function(entry,width)return clean(entry.name,width).."|"..ah(entry.wins).."|"..ah(entry.rounds)end,aD,aF,";",O,aM))end
function G.packed_boards()
local aZ={}
local bb=aY(G.tonight())for index,a2 in ipairs(O)do
aZ[a2]=bb[index]or""end
return aZ
end
function G.publish()if not OF.util.is_host()then return end
local bd=G.packed_boards()for _,aL in ipairs(G.BOARD_KEYS)do
OF.util.publish(aL,bd[aL])end
end
function G.published_board(ai)if ai==nil then ai=OF.util.joined(O)end
if ai==nil or ai==""then return{}end
local list={}for row in string.gmatch(ai,"[^;]+")do
local name,bg,rounds=string.match(row,"^(.-)|(%d+)|(%d+)$")if name~=nil then
table.insert(list,{name=OF.util.plain(name),wins=tonumber(bg),rounds=tonumber(rounds)})end
end
return list
end
function G.published_tonight()return G.published_board(OF.util.joined(O))end
G.FORM_ROUNDS=5
function G.form_board()
local list={}for _,entry in ipairs(G.published_board())do
local rounds=entry.rounds or 0
if rounds>=G.FORM_ROUNDS then
table.insert(list,{name=entry.name,wins=entry.wins or 0,rounds=rounds,rate=(entry.wins or 0)/rounds})end
end
table.sort(list,function(a,b)if a.rate~=b.rate then return a.rate>b.rate end
if a.rounds~=b.rounds then return a.rounds>b.rounds end
return a.name<b.name
end)return list
end
function G.ordinal(value)value=math.floor(tonumber(value)or 0)if value<0 then value=0 end
local ax="th"if value%100<11 or value%100>13 then
local a3=value%10
if a3==1 then ax="st"elseif a3==2 then ax="nd"elseif a3==3 then ax="rd"end
end
return string.format("%.0f",value)..ax
end
G.LEFTOVER_PREFIXES={"st_","sp_","sr_","srl_","stl_","pb_","rc_","rcn_","ofbest_"}G.LEFTOVER_KEYS={"of_rows","ofKingId","ofKingName","cb_best","welcome_visits","run_opts","gh_on","gh_which","gh_share","lock_m.simon","lock_m.frenzy","arenafor_simon","arenafor_frenzy","lock_m.circlefall","arenafor_circlefall","lock_m.wetpaint","arenafor_wetpaint","lock_m.breach","arenafor_breach","lock_m.kingtoss","arenafor_kingtoss","ofCamShots"}G.LEFTOVERS_PER_FRAME=1
local al={}for _,key in ipairs(G.LEFTOVER_KEYS)do al[key]=true end
function G.is_leftover(key)if type(key)~="string"then return false end
if al[key]then return true end
if OF.savemig~=nil and type(OF.savemig.is_leftover)=="function"and OF.savemig.is_leftover(key)then
return true
end
for _,a_ in ipairs(G.LEFTOVER_PREFIXES)do
if string.sub(key,1,#a_)==a_ then return true end
end
return false
end
function G.tidy_entries()
local list={}for key in pairs(OF.store.load_all()or{})do
if G.is_leftover(key)then list[#list+1]={keys={key},at=0}end
end
return list
end
G.leftovers=nil
G.leftoverAt=1
function G.find_leftovers()
local list={}
local all=OF.store.on_fs()and OF.store.load_file_keys("other")or OF.util.stored_all()for key in pairs(all or{})do
if G.is_leftover(key)then list[#list+1]=key end
end
table.sort(list)G.leftovers,G.leftoverAt=list,1
return#list
end
local function sweep(most,tries)
local list=G.leftovers
if list==nil then return 0 end
local removed,tried=0,0
while removed<most and(tries==nil or tried<tries)and G.leftoverAt<=#list do
local key=list[G.leftoverAt]G.leftoverAt=G.leftoverAt+1
tried=tried+1
if OF.store.remove(key)then removed=removed+1 end
end
if G.leftoverAt>#list then G.leftovers=nil end
return removed
end
function G.sweep_leftovers()return sweep(G.LEFTOVERS_PER_FRAME,G.LEFTOVERS_PER_FRAME)end
function G.make_room_now(ay)ay=math.floor(tonumber(ay)or 16)if ay<1 then ay=1 end
if G.leftovers==nil and not G.leftoversRead then
G.leftoversRead=true
G.find_leftovers()end
return sweep(ay)end
local aI=150
G.refusalCheckedAt=nil
function G.on_refused_write()
local frame=get_global_timer~=nil and get_global_timer()or nil
if frame~=nil and G.refusalCheckedAt~=nil
and(frame-G.refusalCheckedAt)<aI then
return false
end
G.refusalCheckedAt=frame
return G.make_room_now(16)>0
end
hook_event(HOOK_ON_MODS_LOADED,function()G.leftoversRead=true
G.find_leftovers()end)hook_event(HOOK_UPDATE,function()if G.leftovers==nil then return end
if OF.util.asks(OF.gamemodes,"is_running")and OF.gamemodes.is_running()then return end
if OF.util.asks(OF.util,"storage_busy")and OF.util.storage_busy()then return end
G.sweep_leftovers()end)
function G.ready()return true
end
