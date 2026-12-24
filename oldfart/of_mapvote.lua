OF=OF or{}
OF.mapvote=OF.mapvote or{}
local G=OF.mapvote
local ay="ofMvCard"
local U="ofMvLeft"
local X="ofMvWon"
local aI="ofMvPick"G.CARD_KEY=ay
G.LEFT_KEY=U
function G.seconds_left()
local cb=gGlobalSyncTable[U]if OF.util.asks(OF.traffic,"left_now")then
return OF.traffic.left_now(U,cb)end
return cb
end
G.WON_KEY=X
G.ROW_KEY=aI
local aE=10
local br=135
local cc=3
local aa=15000
local b5=-600
local ab=500
local aV=220
local aR=255.5
local bF=153.5
local aW=26
local bZ=5
local b_=6
local a5=1.5
local a6=2
local aX=0.25
local am=14
local aY=0.5
local bR=2
local av=aR*a5
local O=bF*a6
local bG=60
local bS=700
local bH=400
local cr={[2]={-700,700},[3]={-1000,0,1000},}
local ao={{255,214,102},{120,214,255},{255,150,190},}
local ba=aa+aV
local b6=aa+aV+25*am+120
local aC=(ba+b6)*0.5
local ai=av*0.85
G.wantVote=G.wantVote or{}
function G.wanted(bu)if bu==nil then return false end
return G.wantVote[bu]==true
end
function G.set_wanted(aZ,on)if not OF.perms.can_set_up()then
return false,"Your rank cannot do that.","speedrun"end
if aZ==nil then return false,"No such game mode."end
if on==true then
G.wantVote[aZ]=true
else
G.wantVote[aZ]=nil
end
return true
end
function G.reset_options()
local moved=next(G.wantVote)~=nil
for key in pairs(G.wantVote)do G.wantVote[key]=nil end
return moved
end
local function a_(entry)if type(entry)~="table"then return nil end
if entry.what=="arena"then
if type(entry.value)~="string"or entry.value==""then return nil end
return"a"..entry.value
end
local place=entry.value
if type(place)~="table"or place.level==nil then return nil end
local track=tonumber(place.track or entry.track)return"l"..tostring(place.level).."."..tostring(place.area or entry.area or 1)..(track~=nil and("."..tostring(track))or"")end
G.code_of=a_
function G.places_of(a0)
local mode=a0~=nil and OF.util.asks(OF.gamemodes,"BY_KEY")and OF.gamemodes.BY_KEY[a0]or nil
if mode~=nil and type(mode.votePlaces)=="function"then
local ok,list=pcall(mode.votePlaces)return(ok and type(list)=="table")and list or{}end
if not OF.util.asks(OF.gamemodes,"offered_places")then return{}end
return OF.gamemodes.offered_places(a0)end
function G.entry_of(bw,code)if bw==nil or type(code)~="string"then return nil end
for _,entry in ipairs(G.places_of(bw))do
if a_(entry)==code then return entry end
end
local level,area=code:match("^l(%-?%d+)%.(%d+)$")level,area=tonumber(level),tonumber(area)if level~=nil and area~=nil and OF.util.asks(OF.util,"level_name")then
local name=OF.util.level_name(level,area)return{what="level",level=level,area=area,value={level=level,area=area,act=1,name=name}}end
return nil
end
local aN={}
local a7=nil
local aJ=nil
function G.label_of(b7,code)if a7~=aJ then
a7=aJ
aN={}end
local cd=aN[code]if cd~=nil then return cd end
local bT=G.read_label(b7,code)aN[code]=bT
return bT
end
function G.read_label(b8,code)
local entry=G.entry_of(b8,code)if entry~=nil then
if entry.what=="arena"then
if OF.util.asks(OF.arena,"name_of")then
local name=OF.arena.name_of(entry.value)if type(name)=="string"and name~=""then return name end
end
return tostring(entry.value)end
local place=entry.value
if type(place)=="table"and type(place.name)=="string"and place.name~=""then
return place.name
end
end
return OF.lang.t("A level this machine has not got")end
function G.read_card(text)if type(text)~="string"or text==""then return nil end
local parts={}for piece in string.gmatch(text,"[^;]+")do
table.insert(parts,piece)end
if#parts<4 then return nil end
local card={stamp=parts[1],mode=parts[2],codes={}}for index=3,#parts do
local code=parts[index]if string.sub(code,1,1)==G.JUST then
code=string.sub(code,2)if card.just==nil and code~=""then card.just=#card.codes+1 end
end
if code~=""then table.insert(card.codes,code)end
end
if#card.codes<2 or#card.codes>cc then return nil end
return card
end
local aS=nil
function G.card()
local text=gGlobalSyncTable[ay]if type(text)~="string"then text=""end
if text~=aJ then
aJ=text
aS=G.read_card(text)end
return aS
end
function G.running()return G.card()~=nil
end
local aw=false
function G.voting_here()
local cI=OF.groups
if cI==nil or type(cI.vote_sees)~="function"then return G.card()~=nil end
return cI.vote_sees(0)==true
end
function G.owns_pad()return not aw and not G.ROOM and G.card()~=nil and G.voting_here()end
local function aside(fn,...)aw=true
local ok,a,b=pcall(fn,...)aw=false
if not ok then error(a,0)end
return a,b
end
function G.aside(fn,...)return aside(fn,...)end
function G.covered()return aside(function()return OF.util.menu_has_screen()end)==true
end
function G.reads_pad()return G.owns_pad()and not G.covered()end
function G.draw_candidates(b9)
local az={}
local ce={}for _,entry in ipairs(G.places_of(b9))do
local code=a_(entry)if code~=nil and not ce[code]then
ce[code]=true
table.insert(az,code)end
end
if#az<2 then return nil end
for index=#az,2,-1 do
local other=OF.rng.int("mapvote",index)az[index],az[other]=az[other],az[index]end
local out={}for index=1,math.min(cc,#az)do
table.insert(out,az[index])end
return out
end
function G.slot_x(count,index)
local row=cr[count]if row==nil then return nil end
return row[index]end
function G.slot_of(x,y,z,count)if type(x)~="number"or type(y)~="number"or type(z)~="number"then
return 0
end
for index=1,count do
local at=G.slot_x(count,index)if at~=nil
and math.abs(x-at)<=av
and math.abs(z-ab)<=O
and y>=G.floor_top()+G.sill()-bG
and y<=G.floor_top()+G.sill()+bS then
return index
end
end
return 0
end
function G.seat_at(bs)
local g=bs
if type(g)~="number"or g<0 or g>15 then g=0 end
local x=-900+(g%8)*257
local z=-900+math.floor(g/8)*260
return x,aa+30,z
end
local P=nil
local a1=nil
local function aq()if P~=nil then
for index,cy in pairs(P)do
if OF.util.owns(cy)then
OF.util.optional("obj_mark_for_deletion",nil,cy)end
P[index]=nil
end
end
P=nil
a1=nil
end
G.tear_down=aq
local function cz(x,y,z,cJ,cK,sz)return OF.util.own(OF.util.optional("spawn_non_sync_object",nil,id_bhvStaticCheckeredPlatform,E_MODEL_CHECKERBOARD_PLATFORM,x,y,z,OF.util.spawn_setup(function(o)
OF.util.optional("obj_scale_xyz",nil,o,cJ,cK,sz)o.oFaceAngleYaw=0
o.oFaceAnglePitch=0
o.oFaceAngleRoll=0
end)),id_bhvStaticCheckeredPlatform)end
function G.room_plan(count)
local plan={}table.insert(plan,{what="floor",x=0,y=aa-aW,z=b5,sx=bZ,sy=1,sz=b_})
local bb=ab-O
local bx=av+aR*aX
local a2=aa+aV+25*am
for index=1,count do
local at=G.slot_x(count,index)if at~=nil then
table.insert(plan,{what="alcove",x=at,y=aa+aV-aW,z=ab,sx=a5,sy=1,sz=a6})table.insert(plan,{what="post",x=at-bx,y=a2,z=bb,sx=aX,sy=am,sz=aY})table.insert(plan,{what="post",x=at+bx,y=a2,z=bb,sx=aX,sy=am,sz=aY})table.insert(plan,{what="lintel",x=at,y=a2+26*am+25,z=bb,sx=bR,sy=1,sz=aY})end
end
return plan
end
function G.top_of(piece)if type(piece)~="table"then return nil end
return piece.y+aW*(piece.sy or 1)end
function G.floor_top()return aa end
function G.sill()return aV end
function G.ceiling_lid()return 20000 end
function G.plan_fits(plan)for _,piece in ipairs(plan)do
local top=G.top_of(piece)if top==nil or top>=G.ceiling_lid()then return false end
end
return true
end
local function bI(card)a1=card.stamp
P={}
local plan=G.room_plan(#card.codes)if not G.plan_fits(plan)then return false end
for _,piece in ipairs(plan)do
table.insert(P,cz(piece.x,piece.y,piece.z,piece.sx,piece.sy,piece.sz))end
return true
end
local aF=false
local bd,bJ,bK=nil,nil,nil
local ad,aK=nil,nil
local bf=0
local function bU()
local cG=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if cG==nil then return 0 end
local g=cG.globalIndex
if type(g)~="number"or g<0 or g>15 then return 0 end
return g
end
local function bz()
local x,y,z=G.seat_at(bU())if OF.util.asks(OF.net,"snap_to")then
OF.net.snap_to(x,y,z,0)else
OF.util.place_player(0,x,y,z)end
end
local function a3()
local m=gMarioStates~=nil and gMarioStates[0]or nil
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if m==nil or m.pos==nil then return false end
bd,bJ,bK=m.pos.x,m.pos.y,m.pos.z
ad=np~=nil and np.currLevelNum or nil
aK=np~=nil and np.currAreaIndex or nil
return true
end
local function bt()if bd==nil then return false end
local cA=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if cA~=nil and ad~=nil
and(cA.currLevelNum~=ad or cA.currAreaIndex~=aK)then
return false
end
if OF.util.asks(OF.net,"snap_to")then
OF.net.snap_to(bd,bJ,bK,nil)else
OF.util.place_player(0,bd,bJ,bK)end
return true
end
local function R(value)if value==bf then return false end
bf=value
return OF.util.publish_row(0,aI,value)end
function G.my_pick()return bf
end
function G.voters()
local cL=OF.groups
if cL~=nil and type(cL.vote_audience)=="function"then
local out={}for _,li in ipairs(cL.vote_audience())do out[#out+1]={localIndex=li}end
return out
end
if not OF.util.asks(OF.gamemodes,"participants")then return{}end
return OF.gamemodes.participants()end
function G.tally(card)
local counts={}for index=1,#card.codes do counts[index]=0 end
for _,entry in ipairs(G.voters())do
local row=gPlayerSyncTable~=nil
and gPlayerSyncTable[entry.localIndex]or nil
local pick=row~=nil and row[aI]or 0
if type(pick)=="number"and counts[pick]~=nil then
counts[pick]=counts[pick]+1
end
end
return counts
end
function G.winner(card,counts)
local best=-1
for index=1,#card.codes do
local at=counts[index]or 0
if at>best then best=at end
end
local bL={}for index=1,#card.codes do
if(counts[index]or 0)==best then table.insert(bL,index)end
end
return bL[OF.rng.int("mapvote",#bL)],bL
end
G.LATELY=2
G.lately={}G.JUST="*"
function G.played_lately(code)for _,cB in ipairs(G.lately)do
if cB==code then return true end
end
return false
end
function G.remember(code)if code==nil then return end
local kept={code}for _,cf in ipairs(G.lately)do
if cf~=code and#kept<G.LATELY then table.insert(kept,cf)end
end
G.lately=kept
end
function G.apply(bA,code)
local entry=G.entry_of(bA,code)if entry==nil then return false end
G.remember(code)if type(entry.option)=="string"and entry.choice~=nil then
if not OF.util.asks(OF.gamemodes,"set_option")then return false end
return OF.gamemodes.set_option(bA,entry.option,entry.choice)==true
end
if not OF.util.asks(OF.gamemodes,"set_level")then return false end
if entry.what=="arena"then
OF.gamemodes.set_level(nil)
OF.gamemodes.arenaChoice=entry.value
return true
end
local place=entry.value
return OF.gamemodes.set_level({level=place.level,area=place.area or entry.area or 1,act=place.act or 1,name=place.name,track=place.track or entry.track,})==true
end
local ae=nil
local aj=nil
local aA=nil
local ag=nil
local function al()return OF.util.optional("get_global_timer",0)or 0
end
function G.close()
OF.util.publish(ay,nil)
OF.util.publish(U,nil)
OF.util.publish(X,nil)ae=nil
aj=nil
aA=nil
ag=nil
end
function G.takes_over(aL,ah)if not OF.util.is_host()then return false end
if type(ah)=="table"and ah.voted==true then return false end
if type(ah)=="table"and ah.session==true then return false end
local cg=type(ah)=="table"and ah.vote==true
if not G.wanted(aL)and not cg then return false end
if G.running()then return false end
local codes=G.draw_candidates(aL)if codes==nil or#codes<2 then return false end
local stamp=math.floor(al()%100000000)
local parts={tostring(stamp),tostring(aL)}
local cC=G.lately[1]for _,code in ipairs(codes)do
table.insert(parts,code==cC and(G.JUST..code)or code)end
OF.util.publish(X,nil)
OF.util.publish(U,aE)
OF.util.publish(ay,table.concat(parts,";"))ae=al()+aE*30
aj=nil
aA=aL
ag=ah
return true
end
function G.republish_left()if not OF.util.is_host()then return false end
if ae==nil then return false end
local left=math.ceil((ae-al())/30)if left<=0 then return false end
OF.util.publish(U,left)return true
end
function G.host_step()if not OF.util.is_host()then return end
local card=G.card()if card==nil then return end
local ca=OF.util.asks(OF.gamemodes,"state")and OF.gamemodes.state()~=OF.gamemodes.OFF
if ae==nil or ca then
G.close()return
end
local at=al()
local left=math.ceil((ae-at)/30)if left<0 then left=0 end
if left>0 then return end
OF.util.publish(U,left)
local won=gGlobalSyncTable[X]if type(won)~="string"or won==""then
local index=G.winner(card,G.tally(card))
OF.util.publish(X,card.codes[index])aj=at+br
return
end
if aj==nil or at<aj then return end
local a4=aA
local bB=ag or{}G.close()if a4==nil then return end
G.apply(a4,won)bB.voted=true
if OF.util.asks(OF.gamemodes,"start")then
OF.gamemodes.start(a4,bB)end
end
function G.local_step()if not G.ROOM then
if G.card()==nil then
if aF then
aF=false
R(0)if OF.input~=nil and type(OF.input.hold_mouse)=="function"then
OF.input.hold_mouse(G.HOLDER,false)end
end
else
aF=true
end
return
end
local card=G.card()if card==nil then
if P~=nil then aq()end
if aF then
aF=false
local off=not OF.util.asks(OF.gamemodes,"state")or OF.gamemodes.state()==OF.gamemodes.OFF
if off then bt()end
bd,bJ,bK=nil,nil,nil
ad,aK=nil,nil
R(0)end
return
end
local cD=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if aF and ad~=nil and cD~=nil
and(cD.currLevelNum~=ad or cD.currAreaIndex~=aK)then
if P~=nil then aq()end
R(0)return
end
if a1~=card.stamp then
aq()bI(card)end
if P==nil or#P==0 then return end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil then return end
if not aF then
aF=true
a3()bz()return
end
if m.pos.y<aa-bH then
bz()return
end
R(G.slot_of(m.pos.x,m.pos.y,m.pos.z,#card.codes))end
G.ROOM=false
G.TIE_FRAMES=60
G.REVEAL_FRAMES=75
G.HOLDER="mapvote"G.STICK_LEAN=40
G.STICK_FIRST=10
G.STICK_REPEAT=6
local cursor=1
local N=0
local ap={stamp=nil,a=false,click=false}
local aB=false
function G.armed_for(card,cs,bV)if card==nil then return false,false end
if ap.stamp~=card.stamp then
ap={stamp=card.stamp,a=false,click=false}end
if not cs then ap.a=true end
if not bV then ap.click=true end
return ap.a,ap.click
end
local J={stamp=nil,since=0,wonAt=nil,tied=nil,winner=nil}
local ak=nil
function G.cursor()return cursor end
function G.move(step)
local card=G.card()if card==nil then return cursor end
local count=#card.codes
cursor=((cursor-1+step)%count)+1
OF.sounds.ui("move",OF.hud.sound_of("move"))return cursor
end
function G.choose(index)
local card=G.card()if card==nil then return false end
local won=gGlobalSyncTable[X]if type(won)=="string"and won~=""then return false end
if type(index)~="number"or index<0 or index>#card.codes then return false end
if index>0 then cursor=index end
if R(index)~=false and index>0 then OF.sounds.ui("select",OF.hud.sound_of("vote"))end
return true
end
function G.before_mario(m)if m==nil or m.playerIndex~=0 or G.ROOM then return false end
local card=G.card()if card==nil then
N=0
return false
end
if G.covered()then
aB=true
return false
end
if aB then
aB=false
ap={stamp=card.stamp,a=false,click=false}N=0
end
local c=m.controller
if c==nil then return false end
local x=c.stickX or 0
if OF.util.asks(OF.input,"menu_stick")then x=OF.input.menu_stick(m)end
local ch=c.buttonDown or 0
if R_JPAD~=nil and OF.util.has_flag(ch,R_JPAD)then x=127
elseif L_JPAD~=nil and OF.util.has_flag(ch,L_JPAD)then x=-127 end
if math.abs(x)>=G.STICK_LEAN then
N=N+1
if N==1 or(N>G.STICK_FIRST
and(N-G.STICK_FIRST)%G.STICK_REPEAT==0)then
G.move(x>0 and 1 or-1)end
else
N=0
end
local bC=c.buttonPressed or 0
local bg=OF.input
local bW=bg~=nil and type(bg.mouse_held)=="function"and bg.mouse_held(L_MOUSE_BUTTON)==true
local ci,bM=G.armed_for(card,
OF.util.has_flag(c.buttonDown or 0,A_BUTTON),bW)if ci and OF.util.has_flag(bC,A_BUTTON)then G.choose(cursor)end
local input=OF.input
if input~=nil and type(input.device)=="function"and input.device()=="mouse"and ak~=nil and djui_hud_get_mouse_x~=nil then
if type(input.hold_mouse)=="function"then input.hold_mouse(G.HOLDER,true)end
local mx,my=djui_hud_get_mouse_x(),djui_hud_get_mouse_y()for i,r in ipairs(ak)do
if mx>=r.x and mx<=r.x+r.w and my>=r.y and my<=r.y+r.h then
cursor=i
if bM and type(input.mouse_pressed)=="function"and input.mouse_pressed(L_MOUSE_BUTTON)then
G.choose(i)end
end
end
end
local start=OF.util.has_flag(c.buttonDown or 0,START_BUTTON)and START_BUTTON or 0
local bh=OF.util.has_flag(bC,START_BUTTON)and START_BUTTON or 0
c.buttonDown,c.buttonPressed=start,bh
c.stickX,c.stickY,c.stickMag=0,0,0
return true
end
function G.phase(card,counts,now)now=now or OF.hud.now()if J.stamp~=card.stamp then
J={stamp=card.stamp,since=now,wonAt=nil,tied=nil,winner=nil}cursor=1
end
local won=gGlobalSyncTable[X]if type(won)~="string"or won==""then return"vote",nil,0 end
if J.wonAt==nil then
J.wonAt=now
local aT=nil
for i,code in ipairs(card.codes)do if code==won then aT=i end end
local best=-1
for i=1,#card.codes do best=math.max(best,counts[i]or 0)end
local bN={}for i=1,#card.codes do
if(counts[i]or 0)==best then table.insert(bN,i)end
end
local inside=false
for _,i in ipairs(bN)do if i==aT then inside=true end end
if not inside then bN={aT}end
J.winner,J.tied=aT,bN
end
local b3=now-J.wonAt
if#J.tied>1 and b3<G.TIE_FRAMES then
local light=OF.hud.roulette(J.tied,J.winner,b3,G.TIE_FRAMES)if light~=J.light then
J.light=light
OF.hud.cue("roulette")end
return"tie",light,b3
end
OF.hud.cue_once("vote-reveal"..tostring(card.stamp),"reveal")
local start=#J.tied>1 and G.TIE_FRAMES or 0
return"reveal",J.winner,b3-start
end
function G.cards_for(card,counts)
local T={}
local ct={}
local sides=OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()for i=1,#card.codes do T[i]={voters={}}end
do
for _,entry in ipairs(G.voters())do
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[entry.localIndex]or nil
local pick=row~=nil and row[aI]or 0
if type(pick)=="number"and T[pick]~=nil then
local b0=OF.hud.C.ink2
if entry.localIndex==0 then b0="gold"elseif sides then
local bO=OF.teams.find(OF.teams.of(entry.localIndex))if bO~=nil then b0={bO.r,bO.g,bO.b}end
end
table.insert(T[pick].voters,b0)end
end
end
for i,code in ipairs(card.codes)do
local bi=ao[i]or ao[1]
local level,area=G.place_of(code)T[i].name=G.label_of(card.mode,code)T[i].just=card.just==i
T[i].tags=G.hazards_of(code)or""T[i].tone={bi[1],bi[2],bi[3]}T[i].level,T[i].area=level,area
if level==nil and G.art_of(code)~=nil then T[i].art=OF.arena.find(code:match("^a(.+)$")).art end
ct[i]=T[i].tone
end
return T
end
local function aG(card)
local H=OF.hud
local counts=G.tally(card)
local now=H.now()
local phase,light,b1=G.phase(card,counts,now)
local bP=G.cards_for(card,counts)
local cE=J.tied or{}for _,i in ipairs(cE)do if bP[i]~=nil then bP[i].tied=true end end
local mode=OF.util.asks(OF.gamemodes,"BY_KEY")and OF.gamemodes.BY_KEY[card.mode]or nil
local cj=G.seconds_left()
local mine=G.my_pick()if H.blocked()then ak=nil return nil end
ak=OF.edgegrid.map_vote(bP,{selected=cursor,mine=(mine~=nil and mine>0)and mine or nil,secs=type(cj)=="number"and cj or nil,phase=phase,highlight=phase=="tie"and light or nil,winner=phase=="reveal"and light or J.winner,phaseAge=b1,},now-J.since,{modeName=mode~=nil and OF.lang.t(mode.name)or"",under=phase~="vote"and G.under_for(card)or nil})return ak
end
G.render_cards=aG
function G.covers_hud()return G.card()~=nil
end
local function update()G.local_step()G.host_step()
OF.util.cover_game_hud("mapvote",G.covers_hud())end
local aM={x=0,y=0,z=0}
local aO={x=0,y=0,z=0}
local function project(x,y,z)if not OF.util.asks(OF.util,"world_screen")then return nil end
aM.x,aM.y,aM.z=x,y,z
if not OF.util.world_screen(aM,aO)then return nil end
return aO.x,aO.y
end
local function bX(card,counts)
local aP={}
local aU=""for index=1,#card.codes do
if index>1 then
table.insert(aP,{text="   ",r=255,g=255,b=255})aU=aU.."   "end
local bj=ao[index]or ao[1]
local text=OF.lang.fill("@ @",G.label_of(card.mode,card.codes[index]),tostring(counts[index]or 0))table.insert(aP,{text=text,r=bj[1],g=bj[2],b=bj[3]})aU=aU..text
end
return aU,aP
end
local function a8(card)
local won=gGlobalSyncTable[X]if type(won)=="string"and won~=""then
return OF.lang.fill("The lobby picked @",G.label_of(card.mode,won))end
local seconds=G.seconds_left()if type(seconds)~="number"then seconds=0 end
local mine=G.my_pick()if mine>=1 and mine<=#card.codes then
return OF.lang.fill("@ seconds - you are inside @",tostring(seconds),G.label_of(card.mode,card.codes[mine]))end
return OF.lang.fill("@ seconds - jump into a painting to choose",tostring(seconds))end
G.under_for=a8
function G.hazards_of(code)if type(code)~="string"then return nil end
local level,area=code:match("^l(%-?%d+)%.(%d+)$")level,area=tonumber(level),tonumber(area)if level==nil or not OF.util.asks(OF.util,"level_hazard_line")then
return nil
end
return OF.util.level_hazard_line(level,area)end
function G.art_of(code)if type(code)~="string"then return nil end
local key=code:match("^a(.+)$")if key==nil or not OF.util.asks(OF.arena,"find")then return nil end
local place=OF.arena.find(key)
local ck=place~=nil and place.art or nil
local bD=ck~=nil and OF.hud~=nil and OF.hud.CARD_ART~=nil and OF.hud.CARD_ART[ck]or nil
if type(bD)~="function"then return nil end
return bD,{name=place.name,art=ck}end
local function a9(code,x,y,size,cu)
local bE,own=G.art_of(code)if bE==nil then return false end
local ok,done=pcall(bE,x,y,size,size,cu,own)return ok and done==true
end
function G.place_of(code)if type(code)~="string"then return nil,nil end
local level,area=code:match("^l(%-?%d+)%.(%d+)$")if level==nil then level,area=code:match("^l(%-?%d+)%.(%d+)%.%d+$")end
if level~=nil then
level,area=tonumber(level),tonumber(area)else
local key=code:match("^a(.+)$")if key==nil or not OF.util.asks(OF.arena,"find")then
return nil,nil
end
local place=OF.arena.find(key)if place==nil or place.level==nil then return nil,nil end
level,area=place.level,place.area or 1
end
if not OF.util.asks(OF.util,"has_painting_for_place")or not OF.util.has_painting_for_place(level,area)then
return nil,nil
end
return level,area
end
local function aH(at,level,area,code)
local bQ,cv=project(at-ai,aC,ab-O)
local bk,cl=project(at+ai,aC,ab-O)if bQ==nil or bk==nil then return end
local scale=math.abs(bk-bQ)/OF.util.PAINTING_WIDTH
if scale<=0 then return end
local bl=OF.util.PAINTING_WIDTH*scale
local x,y=(bQ+bk)*0.5-bl*0.5,(cv+cl)*0.5-bl*0.5
if level==nil then
a9(code,x,y,bl,255)return
end
OF.util.painting_for_place(level,area,x,y,scale,255)end
local ax=4
local function aD(card,cw,bn,x,b2,cF,y)if type(b2)~="number"or b2<=0 then return end
local face=OF.util.hud_face(cw)
local bY=OF.util.hud_scale(face,0.9)
local aQ=OF.util.in_font(face,function()return OF.util.segments_width(bn,bY)end)if type(aQ)~="number"or aQ<=0 then return end
local cx=b2/aQ
local size=cF
OF.util.in_font(face,function()
local cursor=x
for bo,cH in ipairs(bn)do
local width=OF.util.drawn_width(cH.text,bY)*cx
if bo%2==1 then
local candidate=(bo+1)/2
local level,area=G.place_of(card.codes[candidate])if level~=nil and type(size)=="number"and size>0 then
OF.util.painting_for_place(level,area,cursor-size-ax,y,size/OF.util.PAINTING_WIDTH,255)elseif type(size)=="number"and size>0 then
a9(card.codes[candidate],cursor-size-ax,y,size,255)end
end
cursor=cursor+width
end
end)end
local function cm()if G.covered()then return end
local card=G.card()if card==nil then return end
if not G.ROOM then
aside(aG,card)return
end
local counts=G.tally(card)
local count=#card.codes
for index=1,count do
local at=G.slot_x(count,index)if at~=nil then
local level,area=G.place_of(card.codes[index])aH(at,level,area,card.codes[index])
local sx,sy=project(at,aa+aV+25*am+120,ab-O)if sx~=nil then
local bp=ao[index]or ao[1]
OF.util.world_label(sx,sy,G.label_of(card.mode,card.codes[index]),0.7,bp[1],bp[2],bp[3],255)
local hazards=G.hazards_of(card.codes[index])if hazards~=nil then
OF.util.world_label(sx,sy+24,hazards,0.5,200,200,200,230)end
end
end
end
local b4,bq=bX(card,counts)
local cn,co,cp,cq=OF.util.banner_low(b4,0.9,255,255,255,255,{segments=bq,under={{text=a8(card),scale=0.7}},})aD(card,b4,bq,co,cp,cq,cn)end
hook_event(HOOK_UPDATE,update,{group="VOTE"})hook_event(HOOK_ON_HUD_RENDER,cm,{group="VOTE"})hook_event(HOOK_BEFORE_MARIO_UPDATE,G.before_mario,{group="VOTE",seat=OF.LOCAL_MARIO,pad=true})
