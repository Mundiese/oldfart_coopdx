OF=OF or{}
OF.turncoatgear=OF.turncoatgear or{}
local G=OF.turncoatgear
G.FLOOR_KEY="ofM_TcFloor"G.MINES_KEY="ofM_TcMines"G.TRAPS_KEY="ofM_TcTraps"G.HEAL_KEY="ofM_TcHeal"G.KARMA_KEY="ofTcKarma"G.PACKET_GEAR="ofTcGear"G.PACKET_GEAR_SAID="ofTcGearSaid"G.PACKET_BANG="ofTcBang"G.PACKET_PROBE="ofTcProbe"G.SHOP_BUTTON=L_JPAD or 0x0200
G.DISGUISE_FRAMES=45*30
G.RADAR_EVERY=30*30
G.RADAR_FADE=20*30
G.ARMOUR=0.7
G.MINE_ARM=3*30
G.MINE_TRIGGER=150
G.MINE_REACH=500
G.MINE_CORE=160
G.MINE_MOST=110
G.MINES_MAX=4
G.MINE_BEEP=30
G.MINE_HEARD=900
G.DEFUSE_REACH=150
G.DEFUSE_FRAMES=2*30
G.TRAP_WARN=60
G.TRAP_FALL=14
G.TRAP_DROP=1400
G.THWOMP_REACH=240
G.THWOMP_HIT=120
G.BURST_REACH=650
G.BURST_CORE=160
G.BURST_MOST=90
G.TRAP_FREE_AFTER=60
G.STATION_REACH=260
G.STATION_EVERY=6
G.STATION_STORE=200
G.STATION_REFILL=2*30
G.STATION_VISIT=25
G.STATIONS_MAX=2
G.STATION_HP=60
G.TEST_KEY="ofM_TcTest"G.TESTER_PAD=80
G.TESTER_REACH=300
G.TESTER_SLACK=260
G.TESTER_GRACE=80
G.TESTER_SCAN=3*30
G.TESTER_WAIT=6*30
G.TESTER_LIGHT=8*30
G.TESTER_COOL=20*30
G.TESTERS_MAX=2
G.TEST_IDLE,G.TEST_SCAN,G.TEST_GREEN,G.TEST_RED,G.TEST_FAULT,G.TEST_REST=0,1,2,3,4,5
G.JAM_KEY="ofM_TcJam"G.AMMO_KEY="ofM_TcAmmo"G.AMMO_MOST=8
G.AMMO_REACH=90
G.AMMO_SCALE=nil
G.JAM_FRAMES=60*30
G.JAM_REACH=1800
G.JAMMERS_MAX=2
G.JAMMER_HP=40
G.MODEL_SCALE=0.25
G.MODELS={tester="of_turncoat_tester_geo",jammer="of_turncoat_jammer_geo",station="of_turncoat_station_geo",ammo="of_turncoat_ammo_geo"}G.LAMPS={[0]="of_turncoat_lamp_idle_geo",[1]="of_turncoat_lamp_scan_geo",[2]="of_turncoat_lamp_green_geo",[3]="of_turncoat_lamp_red_geo",[4]="of_turncoat_lamp_fault_geo",[5]="of_turncoat_lamp_idle_geo"}G.ACTOR_STATION,G.ACTOR_JAMMER=100,200
G.FLOOR_MAX=18
G.FLOOR_REACH=160
G.FLOOR_LABEL=900
G.DNA_CHARGE=30*30
G.DNA_TRAIL=8*30
G.PLACE_SLACK=600
G.KARMA={start=1000,most=1000,round=5,clean=30,ratio=0.001,kill=15,traitor=12,hurtTraitor=0.3,detective=600,sitOut=450,hurtMost=200}G.FLOOR_GUNS={"smg","ar","shotgun","mpistol","smg","ar","shotgun","mpistol","sniper","lmg","smg","ar","shotgun"}G.TRAP_KINDS={"thwomp","burst"}G.TRAP_NAMES={thwomp="Thwomp drop",burst="Bob-omb burst"}G.ITEMS={{key="disguiser",name="Disguise",roles={t=true,k=true,v=true,x=true},help="a mask: no name over your head, nobody's last sight - 45 s"},{key="radar",name="Radar",roles={t=true,d=true,k=true,v=true,x=true},help="everybody alive marked every 30 seconds, all round"},{key="jammer",name="Jammer",roles={t=true},world=true,help="a minute of no tester readings near it and no radar for anybody"},{key="mine",name="Bob-omb mine",roles={t=true,x=true},world=true,help="armed in 3 s, then it beeps - a detective can defuse it"},{key="decoy",name="Decoy body",roles={t=true,x=true},world=true,help="a body nobody died in, where you stand"},{key="knife",name="Sharp knife",roles={t=true},help="your knife takes a whole life in one stab, this round"},{key="quarrel",name="Quarrel",roles={t=true,x=true},help="a silent crossbow in your main gun's place - 4 bolts"},{key="armour",name="Body armour",roles={t=true,d=true,k=true,v=true,x=true},help="30 % less from every bullet this round"},{key="station",name="Health station",roles={d=true},world=true,help="200 health for anybody beside it, 25 a visit - it can be shot"},{key="tester",name="Traitor tester",roles={d=true},world=true,help="a pad that lights green for the innocents' side, red for the rest"},{key="dna",name="DNA scanner",roles={d=true},help="search a body for a sample, then scan it: the killer's spot now"},{key="lights",name="Lights out",roles={t=true},world=true,help="fifteen seconds of darkness for everybody - the traitors see in it"},{key="magnifier",name="Magnifier",roles={d=true},help="glowing prints where anybody was hit in the last ninety seconds, near you"},}G.QUARREL={key="quarrel",scale=0.6,spare=3}G.SHOP_NAMES={t="Traitor shop",d="Detective shop",k="Jackal shop",v="Survivalist shop",x="Serial killer shop"}G.SHOP_TONES={t="bad",d="info",k="accent",v="good",x="bad"}G.ITEM_BY={}for _,cK in ipairs(G.ITEMS)do G.ITEM_BY[cK.key]=cK end
local J={spent=0,owned={},open=false,cursor=1,stickWas=0,radarUntil=nil,radarAt=nil,pings={},equipped={},grabAt=-9999,ammoTaken={},ammoAt=-999,falls={},props={},seen={},fired={},healTick=0,kit=false,samples={},charge=100,trail=nil,maskUntil=nil,visit=0,defuse=nil,pointer={},beepAt={},stepped={},mineSeen={},asked={},}G.state=J
local H={mines={},mineSeq=0,perToken={},fired={},stations={},stationBy={},testers={},testerBy={},jammers={}}G.host=H
G.karmaBook=G.karmaBook or{}
local function N()return OF.util.optional("get_global_timer",0)or 0
end
local function am()
local dQ=gNetworkPlayers[0]return dQ~=nil and dQ.globalIndex or 0
end
local function U()
local modes=OF.gamemodes
if modes==nil or type(modes.current)~="function"then return false end
local dj=modes.current()return dj~=nil and dj.key=="turncoat"and modes.state()==modes.ACTIVE
end
local function live()return U()and OF.util.asks(OF.turncoat,"phase")and OF.turncoat.phase()=="active"end
function G.floor_open()if not U()or not OF.util.asks(OF.turncoat,"phase")then return false end
local phase=OF.turncoat.phase()return phase=="prep"or phase=="active"end
local function O(role)return role=="playing"or role=="detective"end
local function sound(name)if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui(name)end
end
local function P(text,dw)if OF.util.asks(OF.notify,"show")then OF.notify.show(text,dw or"info",2)end
end
local c7={t="t",h="t",d="d",k="k",v="v",x="x"}
function G.role()if not live()or OF.turncoat==nil then return nil end
if not O(OF.gamemodes.role(0))then return nil end
return c7[OF.turncoat.my_role()or""]end
function G.credits()if G.role()==nil then return 0 end
local n=OF.turncoat.earned()return math.max(0,n-J.spent)end
function G.has(key)return J.owned[key]==true
end
function G.spend(key)if J.owned[key]~=true then return false end
J.owned[key]=nil
local cL=G.ITEM_BY~=nil and G.ITEM_BY[key]or nil
if cL~=nil then P(OF.lang.fill("Spent: @",OF.lang.t(cL.name)),"info")end
return true
end
function G.rows(code)
local rows={}for _,a3 in ipairs(G.ITEMS)do
if a3.roles[code or""]and G.on_shelf(a3.key)then
rows[#rows+1]={key=a3.key,name=a3.name,help=a3.help,cost=1,item=a3}end
end
if code=="t"then
for k,dA in ipairs(G.traps())do
rows[#rows+1]={key="trap"..k,name=OF.lang.fill("Trap: @",OF.lang.t(G.TRAP_NAMES[dA.kind]or"?")),help=k==1 and"aim it, then it comes down there - free after a minute"or"aim it, then it comes down there",cost=k==1 and 0 or 1,trap=k}end
end
if code=="t"or code=="d"then
for v,n in pairs(J.loot or{})do
local li=OF.util.local_from_global(v)
local dR=li~=nil and gNetworkPlayers[li]or nil
rows[#rows+1]={key="loot"..tostring(v),cost=0,loot=v,name=OF.lang.fill("Take @ credits: @",tostring(n),dR~=nil and OF.util.plain(dR.name)or"?"),help="the credits its owner never spent"}end
end
if code=="d"and J.owned.dna then
local now=N()for v,sample in pairs(J.samples)do
local left=sample.left-(now-sample.at)/30
if left>0 then
local dS=OF.util.local_from_global(v)
local dT=dS~=nil and gNetworkPlayers[dS]or nil
rows[#rows+1]={key="scan"..tostring(v),cost=0,scan=v,name=OF.lang.fill("Scan: @",dT~=nil and OF.util.plain(dT.name)or"?"),help=OF.lang.fill("the killer's spot now - the sample lasts @ s more",tostring(math.floor(left)))}end
end
end
return rows
end
function G.on_shelf(key)if key=="tester"then return OF.gamemodes.option_now("tester")~="off"end
return true
end
function G.hunt_seconds()if OF.turncoat==nil or type(OF.turncoat.round_t)~="function"then return 0 end
return math.max(0,OF.turncoat.round_t()-OF.turncoat.prep_seconds())end
function G.buy(key)
local code=G.role()if code==nil then return false,"Only a living traitor or detective can shop."end
local row=nil
for _,r in ipairs(G.rows(code))do
if r.key==key then row=r end
end
if row==nil then return false,"Not on your shelf."end
if row.scan~=nil then return G.scan(row.scan)end
if row.loot~=nil then
local ok,why=OF.turncoat.loot(row.loot)if not ok then return false,why or"That did not work - try again."end
J.loot[row.loot]=nil
return true,OF.lang.t("Taking them...")end
if row.trap~=nil then
if row.cost>0 and G.credits()<row.cost then return false,"Not enough credits."end
return G.spring(row.trap)end
if J.owned[key]then return false,"You have one already."end
if G.credits()<row.cost then return false,"Not enough credits."end
local m=gMarioStates[0]if m==nil or m.pos==nil then return false end
local ok,why=true,nil
if key=="mine"or key=="decoy"or key=="jammer"then
J.placing,J.open=key,false
sound("open")return true,OF.lang.t("Aim at the floor: A places it, B cancels")elseif key=="lights"then
ok=G.ask_paid("lights",m.pos.x,m.pos.y,m.pos.z,row.cost)elseif key=="magnifier"then
J.traces={}elseif key=="station"then
ok,why=OF.net.host_does("tcstation")elseif key=="tester"then
ok,why=OF.net.host_does("tctester")elseif key=="disguiser"then
ok=G.put_on_disguise(m)elseif key=="quarrel"then
ok=OF.util.asks(OF.arms,"take_up")and OF.arms.take_up(G.QUARREL.key,G.QUARREL.spare)~=false
elseif key=="radar"then
J.radarUntil=math.huge
J.radarAt=nil
end
if not ok then return false,why or"That did not work - try again."end
J.owned[key]=true
J.spent=J.spent+row.cost
if OF.util.asks(OF.turncoat,"note_act")then OF.turncoat.note_act()end
sound("select")return true,OF.lang.fill("Bought: @",OF.lang.t(row.name))end
function G.put_on_disguise(m)if m==nil or OF.turncoat==nil or type(OF.turncoat.fx_of)~="function"then return false end
OF.util.publish_row(0,OF.turncoat.FX_ROW,OF.turncoat.fx_of(0)|OF.turncoat.FX_MASK)J.maskUntil=N()+G.DISGUISE_FRAMES
return true
end
function G.disguised(aU)if not U()or OF.turncoat==nil or type(OF.turncoat.fx_of)~="function"then return false end
if not O(OF.gamemodes.role(aU))then return false end
return OF.turncoat.fx_of(aU)&OF.turncoat.FX_MASK~=0
end
local function b_(now)if J.maskUntil==nil or now<J.maskUntil then return end
J.maskUntil=nil
if OF.util.asks(OF.turncoat,"fx_of")and OF.turncoat.fx_of(0)&OF.turncoat.FX_MASK~=0 then
OF.util.publish_row(0,OF.turncoat.FX_ROW,OF.turncoat.fx_of(0)&~OF.turncoat.FX_MASK)P(OF.lang.t("Your mask is off"),"warn")end
end
local function bh()if J.kit then return false end
local code=G.role()if code=="t"then
J.kit=true
if OF.turncoat~=nil and type(OF.turncoat.small_round)=="function"and OF.turncoat.small_round()then
J.owned.radar,J.radarUntil,J.radarAt=true,math.huge,nil
P(OF.lang.t("A small lobby: your radar is free"),"bad")end
return true
end
if code=="x"then
J.kit=true
J.owned.armour,J.owned.radar,J.radarUntil,J.radarAt=true,true,math.huge,nil
P(OF.lang.t("Serial killer's kit: radar and body armour"),"bad")return true
end
if code~="d"then return false end
J.kit=true
J.owned.armour,J.owned.dna=true,true
J.charge=100
P(OF.lang.t("Detective's kit: body armour and the DNA scanner"),"info")return true
end
G.give_kit=bh
function G.dna_sample(v,left)if not J.owned.dna then return false end
J.samples[tonumber(v)or-1]={at=N(),left=tonumber(left)or 0}return true
end
function G.loot_seen(v,n)if G.role()==nil then return false end
J.loot=J.loot or{}J.loot[tonumber(v)or-1]=math.max(0,math.floor(tonumber(n)or 0))return true
end
function G.looted(v,n)if J.loot~=nil then J.loot[tonumber(v)or-1]=nil end
P(OF.lang.fill("+@ credits",tostring(n)),"good")return true
end
local function aM()if G.role()==nil then
J.creditsWas=nil
return
end
local n=OF.turncoat.earned()if J.creditsWas~=nil and n>J.creditsWas then
P(OF.lang.t("A credit earned"),"good")if SOUND_GENERAL_COIN~=nil and gGlobalSoundSource~=nil then
OF.util.optional("play_sound",nil,SOUND_GENERAL_COIN,gGlobalSoundSource)end
end
J.creditsWas=n
end
function G.scan(v)if G.role()~="d"or not J.owned.dna then return false,"Only the detective's scanner scans."end
if J.charge<100 then
return false,OF.lang.fill("The scanner is charging - @ %",tostring(math.floor(J.charge)))end
local ok,why=OF.turncoat.scan(v)if not ok then return false,why or"That did not work - try again."end
J.charge=0
sound("select")J.open=false
return true,OF.lang.t("Scanning...")end
function G.dna_trail(x,y,z)if not J.owned.dna then return false end
J.trail={x=tonumber(x)or 0,y=tonumber(y)or 0,z=tonumber(z)or 0,at=N()}sound("select")return true
end
function G.spring(k)if G.role()~="t"then return false,"Only a traitor can."end
local cM=G.traps()[k]if cM==nil then return false,"No such trap."end
if cM.used or J.fired[k]then return false,"That trap is spent."end
if k==1 and G.hunt_seconds()<G.TRAP_FREE_AFTER then
return false,OF.lang.fill("Ready in @ s",tostring(math.ceil(G.TRAP_FREE_AFTER-G.hunt_seconds())))end
J.placing,J.placeTrap,J.open="trap",k,false
sound("open")return true,OF.lang.t("Aim where it should fall: A sets it off there, B cancels")end
function G.spring_at(k,x,y,z)
local cc=G.traps()[k]if cc==nil or cc.used or J.fired[k]then return false,"That trap is spent."end
if not G.ask_paid("trap"..tostring(k),x,y,z,k>1 and 1 or 0,k)then
return false,"That did not work - try again."end
J.fired[k]=true
if k>1 then J.spent=J.spent+1 end
sound("select")return true,OF.lang.fill("Sprung: @",OF.lang.t(G.TRAP_NAMES[cc.kind]or"?"))end
function G.controls_line()if G.role()==nil then return nil end
if J.placing~=nil then return OF.lang.t("A - place it here, B - cancel")end
return OF.lang.t("D-pad left - shop")end
function G.factor(k)
local cq=tonumber(k)or G.KARMA.start
if cq>=G.KARMA.most then return 1 end
local cN=cq-G.KARMA.most
return math.max(0.1,1+0.0007*cN-0.000002*cN*cN)end
function G.karma_of(bt)
local cd=gGlobalSyncTable[G.KARMA_KEY]if type(cd)~="string"or cd==""then return G.KARMA.start end
for d7,k in string.gmatch(cd,"(%d+):(%d+)")do
if tonumber(d7)==tonumber(bt)then return tonumber(k)end
end
return G.KARMA.start
end
local function ab()return OF.gamemodes.option_now("karma")~="off"end
G.karma_on=ab
function G.is_quarrel(w)
local order=OF.arms~=nil and OF.arms.ORDER or nil
local key=order~=nil and order[tonumber(w)or 0]or nil
return key==G.QUARREL.key or key=="up_"..G.QUARREL.key
end
function G.scale(data)
local k=1
if ab()and data~=nil then k=G.factor(G.karma_of(data.k))end
if J.owned.armour then k=k*G.ARMOUR end
if data~=nil and G.is_quarrel(data.w)then k=k*G.QUARREL.scale end
return k
end
function G.karma_word(bA)if not U()or not ab()then return nil end
local dU=gNetworkPlayers[bA]if dU==nil then return nil end
return"K"..tostring(math.floor(G.karma_of(dU.globalIndex)))end
function G.karma_label(k)
local bg=tonumber(k)or G.KARMA.start
if bg>=890 then return"Reputable"end
if bg>=750 then return"Crude"end
if bg>=600 then return"Trigger-happy"end
if bg>=450 then return"Dangerous"end
return"Liability"end
function G.tell_karma()if J.toldKarma or not ab()then return false end
J.toldKarma=true
local k=G.karma_of(am())if k>=G.KARMA.most then return false end
P(OF.lang.fill("Karma @ - your shots hit @ %",tostring(math.floor(k)).." "..OF.lang.t(G.karma_label(k)),tostring(math.floor(G.factor(k)*100+0.5))),"warn")return true
end
function G.publish_karma()if not OF.util.is_host()then return false end
local parts={}for _,entry in ipairs(OF.util.connected_players())do
local id=OF.util.player_id(entry.localIndex)if id~=nil and entry.np~=nil then
local k=G.karmaBook[id]or G.KARMA.start
parts[#parts+1]=tostring(entry.np.globalIndex)..":"..tostring(math.floor(k))end
end
return OF.util.publish(G.KARMA_KEY,table.concat(parts,";"))end
function G.karma_round(aI)if not OF.util.is_host()or type(aI)~="table"then return false end
if not ab()then return false end
local K=G.KARMA
local bi=OF.turncoat.side_said
local function dl(one)local s=bi(one)return s=="t"or s=="k"or s=="x"end
local was,ao,aO,bB,id={},{},{},{},{}for _,entry in ipairs(OF.util.connected_players())do
local gi=entry.np~=nil and entry.np.globalIndex or nil
local cO=OF.util.player_id(entry.localIndex)if gi~=nil and cO~=nil then
id[gi]=cO
was[gi]=G.karmaBook[cO]or K.start
ao[gi],aO[gi]=0,0
end
end
for aV,ce in pairs(aI)do
local vr=ce
local vk=was[aV]or K.start
for dV,c8 in string.gmatch(ce.h or"","(%d+):(%d+)")do
local d=math.min(tonumber(c8)or 0,K.hurtMost)
local a=tonumber(dV)
local ar=aI[a]if a~=aV and ar~=nil and ao[a]~=nil and bi(ar)==bi(vr)then
ao[a]=ao[a]+d*K.ratio*vk
bB[a]=true
elseif a~=aV and ar~=nil and aO[a]~=nil and dl(vr)then
aO[a]=aO[a]+d*K.hurtTraitor
end
end
local X=tonumber(ce.k)
local kr=X~=nil and aI[X]or nil
if X~=nil and X~=aV and kr~=nil and ao[X]~=nil then
if bi(kr)==bi(vr)then
ao[X]=ao[X]+K.kill
bB[X]=true
elseif dl(vr)then
aO[X]=aO[X]+K.traitor
end
end
end
for c9,dW in pairs(id)do
local k=was[c9]-ao[c9]+aO[c9]+K.round
if not bB[c9]then k=k+K.clean end
G.karmaBook[dW]=math.floor(math.max(0,math.min(K.most,k))+0.5)end
G.publish_karma()return true
end
function G.clean_pool(cf,want)if not ab()then return cf end
local clean={}for _,entry in ipairs(cf or{})do
local id=OF.util.player_id(entry.localIndex)if(G.karmaBook[id or""]or G.KARMA.start)>=G.KARMA.detective then
clean[#clean+1]=entry
end
end
if#clean>=(want or 1)then return clean end
return cf
end
local function ak()
local list={}for _,role in ipairs({"playing","detective"})do
for _,entry in ipairs(OF.gamemodes.with_role(role))do list[#list+1]=entry end
end
return list
end
function G.room()
local place=OF.util.asks(OF.gamemodes,"round_place")and OF.gamemodes.round_place()or nil
if type(place)=="table"and place.level~=nil then
return{level=place.level,area=place.area or 1}end
return OF.gamemodes.here_place(0)end
local function aw(d8,room)
local np=gNetworkPlayers[d8 or 0]if np==nil or room==nil then return false end
return np.currLevelNum==room.level and(np.currAreaIndex or 1)==(room.area or 1)end
local function aW()return math.floor(tonumber(OF.packet_round())or 0)end
function G.fallback_spots(want,turn)
local out={}
local list={}
local room=G.room()for _,entry in ipairs(ak())do
if aw(entry.localIndex,room)then list[#list+1]=entry end
end
if#list==0 then return out end
for n=1,want do
local entry=list[(n-1)%#list+1]
local m=gMarioStates[entry.localIndex]if m~=nil and m.pos~=nil then
local cr=(n*2.39996+(turn or 0))
local cs=350+150*((n-1)//#list)
local x,z=m.pos.x+math.sin(cr)*cs,m.pos.z+math.cos(cr)*cs
local y=not OF.gamemodes.host_outside_room()and aw(0,room)and OF.util.optional("find_floor_height",nil,x,m.pos.y+300,z)or nil
if type(y)~="number"or y<-10000 or math.abs(y-m.pos.y)>600 then
x,y,z=m.pos.x,m.pos.y,m.pos.z
end
out[#out+1]={x=x,y=y,z=z}end
end
return out
end
G.HAND_SPOTS={[LEVEL_BBH]={[1]={{1268,819,1860},{-3979,-204,4619},{700,-204,-3600},{260,-204,6460},{500,2867,1000},{-1711,0,-538},{3312,819,-1270},{-1120,-204,2915},{-3040,1126,5460},{620,1741,-560},{2826,-204,2966},{2990,0,558},{660,0,-908},{870,1922,2226},{-2049,-204,5184},{3180,819,2174},{1480,819,-413},{880,-204,3057},{-1170,819,-1262},{-400,1741,940},},},[LEVEL_CASTLE]={[1]={{800,205,-640},{-1160,-101,-4940},{2600,307,-1600},{-2791,205,33},{-1031,0,2433},{3108,307,1093},{-1000,-101,-2380},{2800,307,-100},{-960,-50,320},{-680,0,-1100},{4068,307,-27},{1684,307,458},{-1000,-101,-3660},{2004,307,-982},{160,0,480},{2300,307,1000},{-2151,0,-767},{-1831,0,993},{3352,307,-1147},{-1031,0,1473},},[2]={{-946,512,2561},{1900,2253,5500},{4039,1408,171},{3879,1408,3691},{-2224,2253,5557},{1959,1408,2091},{-2257,1203,1129},{303,1203,3369},{-17,1203,1449},{-2097,1203,2889},{4039,1408,1931},{-1584,2253,6997},{976,2253,6997},{-784,2253,5237},{-1266,742,1441},{2919,1408,2891},{-817,1203,2729},{2919,1408,651},{943,1203,2409},{-464,2253,6677},},[3]={{-3888,-1381,-1014},{3387,-1279,-2597},{-140,-1074,2502},{-834,-1177,-3455},{-3157,-1279,1979},{-1877,-1177,59},{-1029,-1202,-1564},{1947,-1381,-3237},{-3888,-1279,586},{-1580,-1279,2022},{-460,-1074,1382},{2107,-1381,-2117},{-2380,-1279,2822},{-2837,-1279,699},{-1877,-1177,-1036},{-1929,-1177,-3455},{2907,-1381,-3237},{-780,-1279,2182},{-1509,-1207,-2204},{-3888,-1279,-214},},},[LEVEL_HMC]={[1]={{1939,-869,-2760},{-7135,2161,7804},{6700,1024,7300},{-6740,1589,-5780},{6360,-4689,2460},{-3160,-2559,-7040},{-3359,1536,298},{670,0,4900},{5759,0,2625},{840,-409,-7550},{-2080,1843,-6560},{5907,-921,-4910},{-7511,1331,-826},{2160,205,623},{5920,-869,-960},{-6610,1794,4097},{-4530,2355,-2883},{3680,0,6468},{7140,1024,3460},{1996,-921,-5180},},},[LEVEL_SSL]={[2]={{0,0,6291},{1621,3200,-2422},{-1242,0,-3637},{3777,0,735},{-3798,0,1768},{798,1874,2794},{-2458,1920,-840},{3111,640,-3562},{0,-81,2381},{1781,3200,958},{3681,0,3907},{80,1920,-2410},{-1520,1280,2870},{3709,0,-1658},{1200,0,-3495},{3263,640,2360},{-160,3200,1331},{3271,640,-413},{-1680,1920,-2410},{2698,-81,-3049},},},}
function G.home_level(level)if OF.util.asks(OF.gamemodes,"home_level")then return OF.gamemodes.home_level(level)end
return level
end
function G.hand_spots(place,want)if type(place)~="table"then return nil end
local rooms=G.HAND_SPOTS[G.home_level(place.level)]
local list=rooms~=nil and rooms[place.area]or nil
if list==nil or#list==0 then return nil end
local refused=OF.util.asks(OF.gamemodes,"spot_refused")and OF.gamemodes.spot_refused or nil
local out={}for n=1,#list do
if want~=nil and#out>=want then break end
local p=list[n]
local cP={x=p[1],y=p[2],z=p[3]}if refused==nil or not refused(cP,place.level,place.area)then out[#out+1]=cP end
end
if#out==0 then return nil end
return out
end
function G.ammo_spots(want)
local place=G.room()
local rooms=type(place)=="table"and G.HAND_SPOTS[G.home_level(place.level)]or nil
local list=rooms~=nil and rooms[place.area]or nil
if list~=nil and#list>0 then
local out={}for n=#list,math.max(1,#list-want+1),-1 do
local p=list[n]out[#out+1]={x=p[1],y=p[2],z=p[3]}end
return out
end
return G.spots("tcAmmo",want,2.9)end
function G.ammo_wanted(players)return math.min(G.AMMO_MOST,math.max(4,math.floor((players or 0)/2)+3))end
function G.spots(key,want,turn)
local place=G.room()
local spots=nil
if key=="tcWeapons"then spots=G.hand_spots(place,want)end
if spots==nil and place~=nil and OF.util.asks(OF.gamemodes,"surveyed_list")then
local ok,got=pcall(OF.gamemodes.surveyed_list,place,key,(not OF.gamemodes.host_outside_room()and aw(0,place))and want or nil)if ok and type(got)=="table"and#got>0 then spots=got end
end
if spots==nil and key~="tcWeapons"and not aw(0,place)then spots=G.hand_spots(place,want)end
if spots==nil then spots=G.fallback_spots(want,turn)end
if want~=nil and#spots<want then
local more=G.fallback_spots(want-#spots,(turn or 0)+0.7)for _,dB in ipairs(more)do spots[#spots+1]=dB end
end
return spots
end
local function pack(x,y,z)return string.format("%.0f:%.0f:%.0f",math.floor(x+0.5),math.floor(y+0.5),math.floor(z+0.5))end
local dX="0123456789abcdefghijklmnopqrstuvwxyz"
local ax=23328
local function b0(n,width)n=math.max(0,math.floor(n))
local out=""for _=1,width do
local d=n%36
out=string.sub(dX,d+1,d+1)..out
n=n//36
end
return out
end
local function aX(text)return tonumber(text,36)end
function G.pack_floor(list)
local parts={}for _,e in ipairs(list)do
parts[#parts+1]=b0(e.w,1)..b0(e.x+ax,3)..b0(e.y+ax,3)..b0(e.z+ax,3)..b0((e.g or-1)+1,1)end
return table.concat(parts,";")end
function G.host_prep()if not OF.util.is_host()then return false end
local seed=aW()+(OF.turncoat~=nil and type(OF.turncoat.round_no)=="function"and OF.turncoat.round_no()or 0)*31
local players=#ak()
local want=math.min(G.FLOOR_MAX,math.max(3,players+2))
local floor={}for n,cg in ipairs(G.spots("tcWeapons",want,0))do
if n>G.FLOOR_MAX then break end
local key=G.FLOOR_GUNS[(seed+n*7)%#G.FLOOR_GUNS+1]floor[#floor+1]={w=OF.arms.INDEX[key]or 3,x=math.floor(cg.x+0.5),y=math.floor(cg.y+0.5),z=math.floor(cg.z+0.5),g=-1}end
OF.util.publish(G.FLOOR_KEY,G.pack_floor(floor))
local bC={}for _,ch in ipairs(G.ammo_spots(G.ammo_wanted(players)))do
bC[#bC+1]={x=math.floor(ch.x+0.5),y=math.floor(ch.y+0.5),z=math.floor(ch.z+0.5),t=0}end
OF.util.publish(G.AMMO_KEY,G.pack_ammo(bC))G.host_room_tester()return true
end
function G.host_top_up()if not OF.util.is_host()then return false end
local want=math.min(G.FLOOR_MAX,math.max(3,#ak()+2))
local floor=G.floor()if#floor==0 or#floor>=want then return false end
local list={}for _,e in ipairs(floor)do list[#list+1]={w=e.w,x=e.x,y=e.y,z=e.z,g=e.g}end
local seed=aW()+(OF.turncoat~=nil and type(OF.turncoat.round_no)=="function"and OF.turncoat.round_no()or 0)*31
for n,ci in ipairs(G.spots("tcWeapons",want,0))do
if n>#floor and n<=want then
local key=G.FLOOR_GUNS[(seed+n*7)%#G.FLOOR_GUNS+1]list[#list+1]={w=OF.arms.INDEX[key]or 3,x=math.floor(ci.x+0.5),y=math.floor(ci.y+0.5),z=math.floor(ci.z+0.5),g=-1}end
end
if#list==#floor then return false end
return OF.util.publish(G.FLOOR_KEY,G.pack_floor(list))end
function G.host_dealt()if not OF.util.is_host()then return false end
H.mines,H.mineSeq,H.perToken,H.fired,H.stations,H.stationBy={},0,{},{},{},{}
local floor=G.floor()if#floor==0 then
G.host_prep()floor=G.floor()end
local bD,aY={},{}
local candidates=G.spots("tcTraps",G.FLOOR_MAX+#G.TRAP_KINDS,1.3)for pass=1,2 do
for _,bj in ipairs(candidates)do
if#aY<#G.TRAP_KINDS and not bj.used then
local clear=true
for _,piece in ipairs(floor)do
local dx,dz=piece.x-bj.x,piece.z-bj.z
if pass==1 and dx*dx+dz*dz<400*400 then clear=false end
end
if clear then
bj.used=true
aY[#aY+1]=bj
end
end
end
end
for n,cj in ipairs(aY)do
bD[#bD+1]=G.TRAP_KINDS[n]..":"..pack(cj.x,cj.y,cj.z)..":0"end
OF.util.publish(G.TRAPS_KEY,table.concat(bD,";"))
OF.util.publish(G.MINES_KEY,"")
OF.util.publish(G.HEAL_KEY,"")G.publish_karma()return true
end
local function ae()
local parts={}for id,mine in pairs(H.mines)do parts[#parts+1]=tostring(id)..":"..pack(mine.x,mine.y,mine.z)end
table.sort(parts)
OF.util.publish(G.MINES_KEY,table.concat(parts,";"))end
local function aZ()
local parts={}for k,bk in ipairs(G.traps())do
parts[#parts+1]=bk.kind..":"..pack(bk.x,bk.y,bk.z)..":"..((bk.used or H.fired[k])and"1"or"0")end
OF.util.publish(G.TRAPS_KEY,table.concat(parts,";"))end
local function aB(x,y,z,ct)for _,entry in ipairs(ak())do
local m=gMarioStates[entry.localIndex]if m~=nil and m.pos~=nil then
local dx,dy,dz=m.pos.x-x,m.pos.y-y,m.pos.z-z
if dx*dx+dy*dy+dz*dz<=ct*ct then return entry end
end
end
return nil
end
function G.lay_mine(x,y,z)if not OF.util.is_host()then return false end
local count=0
for _ in pairs(H.mines)do count=count+1 end
if count>=G.MINES_MAX then return false end
H.mineSeq=H.mineSeq+1
H.mines[H.mineSeq]={x=x,y=y,z=z,armAt=N()+G.MINE_ARM}ae()return H.mineSeq
end
function G.hear_gear(data)if not OF.util.is_host()or not live()then return false,"No round."end
if type(data)~="table"then return false end
local t=tonumber(data.t)if t==nil or not OF.turncoat.token_heard(t)then return false,"Not a traitor's."end
local ay=H.perToken[t]or{spent=0,items={}}H.perToken[t]=ay
local av=tostring(data.i or"")
local ai=tonumber(string.match(av,"^trap(%d+)$")or"")if ai~=nil then
local cQ=G.traps()[ai]if cQ==nil or cQ.used or H.fired[ai]then return false,"Spent."end
local x,y,z=tonumber(data.x),tonumber(data.y),tonumber(data.z)if x==nil or y==nil or z==nil then return false end
if aB(x,y,z,G.PLACE_SLACK)==nil then return false,"Too far."end
if ai==1 and G.hunt_seconds()<G.TRAP_FREE_AFTER-2 then return false,"Not yet."end
if ai>1 then
local most=OF.turncoat.CREDITS.t+#OF.gamemodes.with_role("out")+1
if ay.spent+1>most then return false,"Too much."end
ay.spent=ay.spent+1
end
return G.fire_trap(ai,x,y,z)end
if av~="mine"and av~="decoy"and av~="jammer"and av~="lights"then return false,"No such thing."end
if ay.items[av]then return false,"Once a round."end
local most=OF.turncoat.CREDITS.t+#OF.gamemodes.with_role("out")+1
if ay.spent+1>most then return false,"Too much."end
local x,y,z=tonumber(data.x),tonumber(data.y),tonumber(data.z)if x==nil or y==nil or z==nil then return false end
if aB(x,y,z,G.PLACE_SLACK)==nil then return false,"Too far."end
if av=="mine"then
if not G.lay_mine(x,y,z)then return false,"Too many mines."end
elseif av=="jammer"then
if not G.lay_jammer(x,y,z)then return false,"Too many jammers."end
elseif av=="lights"then
G.host_event("lights",x,y,z)else
local bE=ak()
local pick=#bE>0 and bE[math.floor(OF.secret.private_roll()*#bE)+1]or nil
if not OF.util.asks(OF.corpse,"round_decoy")or OF.corpse.round_decoy(x,y,z,0,pick~=nil and pick.localIndex or nil)==nil then
return false,"No body could be laid."end
end
ay.items[av]=true
ay.spent=ay.spent+1
return true
end
local function ap(data)
local ok,why=G.hear_gear(data)
local q=type(data)=="table"and tonumber(data.q)or nil
if q==nil or not OF.util.is_host()then return ok end
OF.util.send_all_stamped(OF.packet_stamp({ofp=G.PACKET_GEAR_SAID,q=q,ok=ok==true and 1 or 0,w=ok==true and""or tostring(why or"")}))return ok
end
G.hear_gear_asked=ap
OF.packet_kind(G.PACKET_GEAR,{round=true,fields={t="int",i="str",x="int",y="int",z="int",q="int?"}},ap)
function G.hear_gear_said(data)if type(data)~="table"then return false end
local q=tonumber(data.q)
local asked=q~=nil and J.asked[q]or nil
if asked==nil then return false end
J.asked[q]=nil
if tonumber(data.ok)==1 then return true end
J.spent=math.max(0,J.spent-(asked.cost or 0))J.owned[asked.key]=nil
if asked.trap~=nil then J.fired[asked.trap]=nil end
local why=tostring(data.w or"")P(OF.lang.fill("The host turned it down, your credit is back: @",why~=""and OF.lang.t(why)or OF.lang.t("try again.")),"bad")return true
end
OF.packet_kind(G.PACKET_GEAR_SAID,{round=true,fields={q="int",ok="int",w="str?"}},G.hear_gear_said)
local function ck(key,x,y,z,dC,dD)
local q=nil
if not OF.util.is_host()and OF.util.asks(OF.secret,"new_token")then q=OF.secret.new_token()end
local ok=OF.turncoat.ask_gear(key,x,y,z,q)==true
if ok and q~=nil then J.asked[q]={key=key,cost=dC,trap=dD}end
return ok
end
G.ask_paid=ck
local function ah(kind,x,y,z)
local data={ofp=G.PACKET_BANG,k=kind,x=math.floor(x+0.5),y=math.floor(y+0.5),z=math.floor(z+0.5)}
OF.util.send_all_stamped(OF.packet_stamp(data))G.hear_bang(data,true)return true
end
G.host_event=ah
function G.fire_trap(k,x,y,z)if not OF.util.is_host()then return false end
local a4=G.traps()[k]if a4==nil or a4.used or H.fired[k]then return false end
H.fired[k]=true
aZ()return ah(a4.kind,x or a4.x,y or a4.y,z or a4.z)end
G.MINE_SLACK=400
function G.host_mine_hit(a8,id)if not OF.util.is_host()or not live()then return false,"No round."end
if not O(OF.gamemodes.role(a8))then return false,"The dead do not."end
local mine=H.mines[tonumber(id)or-1]if mine==nil then return false,"No such mine."end
if N()<mine.armAt then return false,"Not armed."end
local m=gMarioStates[a8]if m~=nil and m.pos~=nil then
local dx,dy,dz=m.pos.x-mine.x,m.pos.y-mine.y,m.pos.z-mine.z
if dx*dx+dy*dy+dz*dz>(G.MINE_TRIGGER+G.MINE_SLACK)^2 then return false,"Too far."end
end
H.mines[tonumber(id)]=nil
ae()return ah("mine",mine.x,mine.y,mine.z)end
function G.host_defuse(aC,id)if not OF.util.is_host()or not live()then return false,"No round."end
if OF.gamemodes.role(aC)~="detective"then return false,"Only a detective."end
local mine=H.mines[tonumber(id)or-1]if mine==nil then return false,"No such mine."end
local m=gMarioStates[aC]if m~=nil and m.pos~=nil then
local dx,dy,dz=m.pos.x-mine.x,m.pos.y-mine.y,m.pos.z-mine.z
if dx*dx+dy*dy+dz*dz>(G.DEFUSE_REACH+G.MINE_SLACK)^2 then return false,"Too far."end
end
H.mines[tonumber(id)]=nil
ae()
local dY=gNetworkPlayers[aC]
OF.gamemodes.tell_round("@ defused a mine","good",4,dY~=nil and dY.name or"?")return true
end
function G.host_frame()if not OF.util.is_host()or not live()then return end
local now=N()G.host_devices(now)if H.refillAt==nil or now-H.refillAt>=G.STATION_REFILL then
H.refillAt=now
local changed=false
for _,dE in ipairs(H.stations)do
if dE.store<G.STATION_STORE then
dE.store=dE.store+1
changed=true
end
end
if changed then G.publish_stations()end
end
end
function G.publish_stations()
local parts={}for _,cR in ipairs(H.stations)do
parts[#parts+1]=pack(cR.x,cR.y,cR.z)..":"..tostring(cR.store)..":"..tostring(cR.hp or G.STATION_HP)end
return OF.util.publish(G.HEAL_KEY,table.concat(parts,";"))end
function G.publish_testers()
local parts={}for _,t in ipairs(H.testers)do
parts[#parts+1]=pack(t.x,t.y,t.z)..":"..tostring(t.state)..":"..tostring(t.subject or-1)end
return OF.util.publish(G.TEST_KEY,table.concat(parts,";"))end
function G.publish_jammers()
local parts={}for _,j in ipairs(H.jammers)do parts[#parts+1]=pack(j.x,j.y,j.z)..":"..tostring(j.hp)end
return OF.util.publish(G.JAM_KEY,table.concat(parts,";"))end
function G.place_tester(x,y,z)if not OF.util.is_host()or#H.testers>=G.TESTERS_MAX then return false end
H.testers[#H.testers+1]={x=math.floor(x+0.5),y=math.floor(y+0.5),z=math.floor(z+0.5),state=G.TEST_IDLE,subject=-1,at=N()}G.publish_testers()return#H.testers
end
function G.lay_jammer(x,y,z)if not OF.util.is_host()then return false end
if#H.jammers>=G.JAMMERS_MAX then return false end
H.jammers[#H.jammers+1]={x=math.floor(x+0.5),y=math.floor(y+0.5),z=math.floor(z+0.5),hp=G.JAMMER_HP,untilAt=N()+G.JAM_FRAMES}G.publish_jammers()return#H.jammers
end
function G.jammed_at(x,y,z)for _,j in ipairs(G.jammers())do
local dx,dy,dz=j.x-x,j.y-y,j.z-z
if j.hp>0 and dx*dx+dy*dy+dz*dz<=G.JAM_REACH*G.JAM_REACH then return true end
end
return false
end
function G.host_room_tester()if not OF.util.is_host()then return false end
H.testers,H.testerBy={},{}if OF.gamemodes.option_now("tester")~="room"then
OF.util.publish(G.TEST_KEY,"")return false
end
local a5
if OF.gamemodes.room_by_lead()then
a5=G.spots("tcTester",12,2.1)[1]else
a5=G.pick_pad()end
if a5==nil then return false end
return G.place_tester(a5.x,a5.y,a5.z)~=false
end
function G.pick_pad()
local floor=G.floor()
local cl,open=nil,nil
local list=G.spots("tcTester",12,2.1)
local here=aw(0,G.room())for _,s in ipairs(list)do
local y=(here and G.clear_spot(s.x,s.y,s.z))or(not here and s.y)or nil
if y~=nil then
local clear=true
for _,piece in ipairs(floor)do
local dx,dz=piece.x-s.x,piece.z-s.z
if dx*dx+dz*dz<250*250 then clear=false end
end
open=open or{x=s.x,y=y,z=s.z}if clear and cl==nil then cl={x=s.x,y=y,z=s.z}end
end
end
return cl or open or list[1]end
G.padSeen=nil
function G.eye_pad()if OF.gamemodes.option_now("tester")~="room"then return false end
local t=G.testers()[1]if t==nil then
G.padSeen=nil
return false
end
local key=string.format("%.0f:%.0f:%.0f",t.x,t.y,t.z)if G.padSeen==key then return false end
G.padSeen=key
local y=G.clear_spot(t.x,t.y,t.z)if y~=nil and math.abs(y-t.y)<=2 then return false end
local bF=G.pick_pad()if bF==nil then return false end
return OF.gamemodes.lead_tell("pad",{n=1,x=math.floor(bF.x+0.5),y=math.floor(bF.y+0.5),z=math.floor(bF.z+0.5)})end
function G.host_move_pad(n,x,y,z)if not OF.util.is_host()then return false end
local t=H.testers[tonumber(n)or-1]x,y,z=tonumber(x),tonumber(y),tonumber(z)if t==nil or x==nil or y==nil or z==nil or t.state~=G.TEST_IDLE then return false end
t.x,t.y,t.z=math.floor(x+0.5),math.floor(y+0.5),math.floor(z+0.5)G.publish_testers()return true
end
function G.clear_spot(x,y,z)
local floor=OF.util.optional("find_floor_height",nil,x,y+100,z)if type(floor)~="number"or floor<-10000 or math.abs(floor-y)>120 then return nil end
local cu=G.TESTER_PAD+70
for n=0,7 do
local a=n*math.pi/4
local dx,dz=math.sin(a)*cu,math.cos(a)*cu
for _,h in ipairs({50,150})do
local dm=OF.util.optional("collision_find_surface_on_ray",nil,x,floor+h,z,dx,0,dz)if dm~=nil and dm.surface~=nil then return nil end
end
end
return floor
end
function G.on_pad(t,da)
local best,bG=nil,nil
for _,entry in ipairs(ak())do
local m=gMarioStates[entry.localIndex]if m~=nil and m.pos~=nil then
local dx,dz=m.pos.x-t.x,m.pos.z-t.z
local d=dx*dx+dz*dz
if d<=(G.TESTER_PAD+(da or 0))^2 and math.abs(m.pos.y-t.y)<200
and(bG==nil or d<bG)then
best,bG=entry,d
end
end
end
return best
end
function G.host_test(a9,n)if not OF.util.is_host()or not live()then return false,"No round."end
if OF.turncoat.phase()~="active"then return false,"The roles are not dealt yet."end
if not O(OF.gamemodes.role(a9))then return false,"The dead do not."end
local t=H.testers[tonumber(n)or-1]if t==nil or t.state~=G.TEST_IDLE then return false,"The tester is busy."end
local m=gMarioStates[a9]if m~=nil and m.pos~=nil then
local dx,dy,dz=m.pos.x-t.x,m.pos.y-t.y,m.pos.z-t.z
if dx*dx+dy*dy+dz*dz>(G.TESTER_REACH+G.TESTER_SLACK)^2 then return false,"Too far."end
end
local aj=G.on_pad(t,G.TESTER_GRACE)if aj==nil or aj.np==nil then return false,"Nobody stands on the pad."end
t.state,t.subject,t.at=G.TEST_SCAN,aj.np.globalIndex,N()G.publish_testers()
local cv=OF.packet_stamp({ofp=G.PACKET_PROBE,n=tonumber(n),v=aj.np.globalIndex})if aj.localIndex==0 then
G.hear_probe(cv,true)else
OF.util.report(OF.util.send_to_player(aj.localIndex,cv))end
return true
end
function G.host_answer(b1,n,word)if not OF.util.is_host()or not live()then return false,"No round."end
local t=H.testers[tonumber(n)or-1]
local dZ=gNetworkPlayers[b1]if t==nil or dZ==nil or t.state~=G.TEST_SCAN or t.subject~=dZ.globalIndex then
return false,"Not being tested."end
local aP=tonumber(word)if aP==G.TEST_GREEN or aP==G.TEST_RED or aP==G.TEST_FAULT then
if G.on_pad(t,G.TESTER_SLACK)==nil then aP=nil end
else
aP=nil
end
if aP==nil then
t.state,t.subject,t.at=G.TEST_IDLE,-1,N()else
t.state,t.at=aP,N()end
G.publish_testers()return true
end
G.SHOT_MOST=150
G.SHOT_REACH=6000
function G.host_shot(ba,id,d)if not OF.util.is_host()or not live()then return false,"No round."end
if not O(OF.gamemodes.role(ba))then return false,"The dead do not."end
id,d=tonumber(id),math.max(0,math.min(G.SHOT_MOST,math.floor(tonumber(d)or 0)))if id==nil or d<=0 then return false end
local thing,list,a6=nil,nil,nil
if id>G.ACTOR_JAMMER then
list,a6=H.jammers,G.publish_jammers
thing=list[id-G.ACTOR_JAMMER]elseif id>G.ACTOR_STATION then
list,a6=H.stations,G.publish_stations
thing=list[id-G.ACTOR_STATION]end
if thing==nil or(thing.hp or 1)<=0 then return false,"Nothing there."end
local m=gMarioStates[ba]if m~=nil and m.pos~=nil then
local dx,dy,dz=m.pos.x-thing.x,m.pos.y-thing.y,m.pos.z-thing.z
if dx*dx+dy*dy+dz*dz>G.SHOT_REACH*G.SHOT_REACH then return false,"Too far."end
end
thing.hp=math.max(0,(thing.hp or G.STATION_HP)-d)if thing.hp<=0 then
if list==H.jammers then
table.remove(H.jammers,id-G.ACTOR_JAMMER)end
ah("wreck",thing.x,thing.y+40,thing.z)end
a6()return true
end
function G.host_devices(now)
local changed=false
for _,t in ipairs(H.testers)do
local cS=now-(t.at or now)if t.state==G.TEST_SCAN and cS>G.TESTER_SCAN+G.TESTER_WAIT then
t.state,t.subject,t.at,changed=G.TEST_IDLE,-1,now,true
elseif(t.state==G.TEST_GREEN or t.state==G.TEST_RED or t.state==G.TEST_FAULT)and cS>G.TESTER_LIGHT then
t.state,t.subject,t.at,changed=G.TEST_REST,-1,now,true
elseif t.state==G.TEST_REST and cS>G.TESTER_COOL then
t.state,t.at,changed=G.TEST_IDLE,now,true
end
end
if changed then G.publish_testers()end
local cT=false
for at=#H.jammers,1,-1 do
if now>=H.jammers[at].untilAt then
table.remove(H.jammers,at)cT=true
end
end
if cT then G.publish_jammers()end
end
local a_=false
local function az()if a_ or not OF.util.asks(OF.net,"register_action")then return end
a_=true
OF.net.register_action("tcstation","round_move",function(aD)if not OF.util.is_host()or not live()then return false,"No round."end
if OF.gamemodes.role(aD)~="detective"then return false,"Only a detective."end
local dF=gNetworkPlayers[aD]
local m=gMarioStates[aD]if dF==nil or m==nil or m.pos==nil then return false end
if H.stationBy[dF.globalIndex]then return false,"Once a round."end
if#H.stations>=G.STATIONS_MAX then return false,"Enough stations."end
H.stationBy[dF.globalIndex]=true
H.stations[#H.stations+1]={x=m.pos.x,y=m.pos.y,z=m.pos.z,store=G.STATION_STORE,hp=G.STATION_HP}G.publish_stations()return true
end)
OF.net.register_action("tctester","round_move",function(aE)if not OF.util.is_host()or not live()then return false,"No round."end
if OF.gamemodes.role(aE)~="detective"then return false,"Only a detective."end
if OF.gamemodes.option_now("tester")=="off"then return false,"No testers this round."end
local dG,m=gNetworkPlayers[aE],gMarioStates[aE]if dG==nil or m==nil or m.pos==nil then return false end
if H.testerBy[dG.globalIndex]then return false,"Once a round."end
if not G.place_tester(m.pos.x,m.pos.y,m.pos.z)then return false,"Enough testers."end
H.testerBy[dG.globalIndex]=true
return true
end)
OF.net.register_action("tctest","round_move",function(b2,n)return G.host_test(b2,n)end)
OF.net.register_action("tcprobe","round_move",function(b3,n,word)return G.host_answer(b3,n,word)end)
OF.net.register_action("tcshoot","round_move",function(b4,id,d)return G.host_shot(b4,id,d)end)
OF.net.register_action("tcheal","round_move",function(b5,n,cU)if not OF.util.is_host()or not live()then return false,"No round."end
if not O(OF.gamemodes.role(b5))then return false,"The dead do not."end
local db=H.stations[tonumber(n)or-1]
local take=math.max(0,math.min(G.STATION_VISIT,math.floor(tonumber(cU)or 0)))if db==nil or take<=0 or(db.hp or 1)<=0 then return false end
db.store=math.max(0,db.store-take)G.publish_stations()return true
end)
OF.net.register_action("tcmine","round_move",function(b6,id)return G.host_mine_hit(b6,id)end)
OF.net.register_action("tcdefuse","round_move",function(b7,id)return G.host_defuse(b7,id)end)
OF.net.register_action("tcammo","round_move",function(aF,k)if not OF.util.is_host()or not G.floor_open()then return false,"No round."end
if not O(OF.gamemodes.role(aF))then return false,"The dead do not."end
local d_=gNetworkPlayers[aF]
local m=gMarioStates[aF]
local cw=G.ammo()
local box=cw[tonumber(k)or-1]if d_==nil or m==nil or m.pos==nil or box==nil then return false end
if box.t~=0 then return false,"Taken."end
local dx,dy,dz=m.pos.x-box.x,m.pos.y-box.y,m.pos.z-box.z
if dx*dx+dy*dy+dz*dz>(G.AMMO_REACH*4)^2 then return false,"Too far."end
local list={}for n,b in ipairs(cw)do
list[n]={x=b.x,y=b.y,z=b.z,t=n==tonumber(k)and d_.globalIndex+1 or b.t}end
OF.util.publish(G.AMMO_KEY,G.pack_ammo(list))return true
end)
OF.net.register_action("tcgrab","round_move",function(aG,k)if not OF.util.is_host()or not G.floor_open()then return false,"No round."end
if not O(OF.gamemodes.role(aG))then return false,"The dead do not."end
local d0=gNetworkPlayers[aG]
local m=gMarioStates[aG]
local list=G.floor()
local entry=list[tonumber(k)or-1]if d0==nil or m==nil or m.pos==nil or entry==nil then return false end
if entry.g>=0 then return false,"Taken."end
local dx,dy,dz=m.pos.x-entry.x,m.pos.y-entry.y,m.pos.z-entry.z
if dx*dx+dy*dy+dz*dz>(G.FLOOR_REACH*4)^2 then return false,"Too far."end
entry.g=d0.globalIndex
OF.util.publish(G.FLOOR_KEY,G.pack_floor(list))return true
end)end
local function al(key,parse)
local bl=gGlobalSyncTable[key]if type(bl)~="string"then bl=""end
local cache=J.seen[key]if cache~=nil and cache.said==bl then return cache.list end
local list={}for piece in string.gmatch(bl,"[^;]+")do
local one=parse(piece)if one~=nil then list[#list+1]=one end
end
J.seen[key]={said=bl,list=list}return list
end
local function bu(piece)
local w,x,y,z,g=string.match(piece,"^(%w)(%w%w%w)(%w%w%w)(%w%w%w)(%w)$")if w==nil then return nil end
local dn=aX(w)return{w=dn,key=OF.arms.ORDER[dn],x=aX(x)-ax,y=aX(y)-ax,z=aX(z)-ax,g=aX(g)-1}end
local function bH(piece)
local kind,x,y,z,used=string.match(piece,"^(%a+):(%-?%d+):(%-?%d+):(%-?%d+):([01])$")if kind==nil then return nil end
return{kind=kind,x=tonumber(x),y=tonumber(y),z=tonumber(z),used=used=="1"}end
local function bI(piece)
local id,x,y,z=string.match(piece,"^(%d+):(%-?%d+):(%-?%d+):(%-?%d+)$")if id==nil then return nil end
return{id=tonumber(id),x=tonumber(x),y=tonumber(y),z=tonumber(z)}end
local function bJ(piece)
local x,y,z,store,hp=string.match(piece,"^(%-?%d+):(%-?%d+):(%-?%d+):?(%d*):?(%d*)$")if x==nil then return nil end
return{x=tonumber(x),y=tonumber(y),z=tonumber(z),store=tonumber(store)or G.STATION_STORE,hp=tonumber(hp)or G.STATION_HP}end
local function bn(piece)
local x,y,z,s,g=string.match(piece,"^(%-?%d+):(%-?%d+):(%-?%d+):(%d+):(%-?%d+)$")if x==nil then return nil end
return{x=tonumber(x),y=tonumber(y),z=tonumber(z),state=tonumber(s),subject=tonumber(g)}end
local function bo(piece)
local x,y,z,d9=string.match(piece,"^(%-?%d+):(%-?%d+):(%-?%d+):(%d+)$")if x==nil then return nil end
return{x=tonumber(x),y=tonumber(y),z=tonumber(z),hp=tonumber(d9)}end
function G.floor()return al(G.FLOOR_KEY,bu)end
function G.pack_ammo(list)
local parts={}for _,b in ipairs(list)do
parts[#parts+1]=string.format("%.0f:%.0f:%.0f:%.0f",b.x,b.y,b.z,b.t or 0)end
return table.concat(parts,";")end
local function bK(piece)
local x,y,z,t=string.match(piece,"^(%-?%d+):(%-?%d+):(%-?%d+):(%d+)$")if x==nil then return nil end
return{x=tonumber(x),y=tonumber(y),z=tonumber(z),t=tonumber(t)}end
function G.ammo()return al(G.AMMO_KEY,bK)end
function G.traps()return al(G.TRAPS_KEY,bH)end
function G.mines()return al(G.MINES_KEY,bI)end
function G.stations()return al(G.HEAL_KEY,bJ)end
function G.testers()return al(G.TEST_KEY,bn)end
function G.jammers()return al(G.JAM_KEY,bo)end
function G.hear_probe(data,own)if type(data)~="table"then return false end
if not own and not OF.util.from_host(data)then return false end
if OF.turncoat==nil or OF.turncoat.phase()~="active"then return false end
if tonumber(data.v)~=am()or not O(OF.gamemodes.role(0))then return false end
J.probe={n=tonumber(data.n),at=N()}P(OF.lang.t("Hold still - the tester is reading you"),"info")return true
end
OF.packet_kind(G.PACKET_PROBE,{round=true,fields={n="int",v="gi"}},
function(data)G.hear_probe(data,false)end)
function G.probe_word()
local code=OF.turncoat.my_code()return OF.turncoat.reads_red(code)and G.TEST_RED or G.TEST_GREEN
end
local function a0(m,now)
local p=J.probe
if p==nil then return end
local t=G.testers()[p.n or-1]
local off=t==nil or m==nil or m.pos==nil
or(m.pos.x-t.x)^2+(m.pos.z-t.z)^2>(G.TESTER_PAD+G.TESTER_GRACE)^2
if off then
J.probe=nil
OF.util.report(OF.net.host_does("tcprobe",p.n,-1))return
end
if now-p.at<G.TESTER_SCAN then return end
J.probe=nil
local word=G.jammed_at(t.x,t.y,t.z)and G.TEST_FAULT or G.probe_word()if OF.util.is_host()then
OF.util.report(G.host_answer(0,p.n,word))else
OF.util.report(OF.net.host_does("tcprobe",p.n,word))end
end
G.work_probe=a0
function G.try_test(m)if m==nil or m.pos==nil or OF.turncoat==nil or OF.turncoat.phase()~="active"then return false end
if not O(OF.gamemodes.role(0))then return false end
local now=N()if now-(J.testAt or-9999)<20 then return false end
local best,bL=nil,nil
for n,t in ipairs(G.testers())do
local dx,dy,dz=m.pos.x-t.x,m.pos.y-t.y,m.pos.z-t.z
local d=dx*dx+dy*dy+dz*dz
if d<=G.TESTER_REACH*G.TESTER_REACH and(bL==nil or d<bL)then best,bL=n,d end
end
if best==nil then return false end
J.testAt=now
local t=G.testers()[best]if t.state~=G.TEST_IDLE then
P(OF.lang.t(t.state==G.TEST_REST and"The tester is recharging"or"The tester is busy"),"warn")return true
end
local ok,why=OF.net.host_does("tctest",best)if not ok and why~=nil then P(OF.lang.t(why),"warn")end
return true
end
function G.targets()
local list={}for n,dc in ipairs(G.stations())do
if(dc.hp or 1)>0 then
list[#list+1]={id=G.ACTOR_STATION+n,x=dc.x,y=dc.y,z=dc.z,radius=42,tall=130}end
end
for n,j in ipairs(G.jammers())do
list[#list+1]={id=G.ACTOR_JAMMER+n,x=j.x,y=j.y,z=j.z,radius=34,tall=40}end
return list
end
function G.shoot(id,d)if OF.turncoat==nil or OF.turncoat.phase()~="active"then return false end
OF.util.report(OF.net.host_does("tcshoot",id,math.floor(tonumber(d)or 0)))return true
end
function G.hear_bang(data,own)if type(data)~="table"then return false end
if not own and not OF.util.from_host(data)then return false end
if not U()then return false end
local x,y,z=tonumber(data.x),tonumber(data.y),tonumber(data.z)if x==nil or y==nil or z==nil then return false end
if data.k=="mine"then
G.blast(x,y,z,G.MINE_REACH,"a Bob-omb mine")return true
end
if data.k=="wreck"then
if OF.util.asks(OF.kit,"boom")then OF.kit.boom(x,y,z)end
return true
end
if data.k=="lights"then
J.darkUntil=N()+G.LIGHTS_FRAMES
if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("error")end
OF.util.optional("play_sound",nil,SOUND_GENERAL_SWITCH_DOOR_OPEN or SOUND_MENU_CAMERA_BUZZ,gGlobalSoundSource)return true
end
if data.k=="thwomp"or data.k=="burst"then
J.falls[#J.falls+1]={kind=data.k,x=x,y=y,z=z,at=N()}if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("error")end
return true
end
return false
end
OF.packet_kind(G.PACKET_BANG,{round=true,fields={k="str",x="int",y="int",z="int"}},function(data)G.hear_bang(data,false)end)
function G.blast(x,y,z,cx,word)if OF.util.asks(OF.kit,"boom")then OF.kit.boom(x,y,z)end
local m=gMarioStates[0]if m==nil or m.pos==nil or OF.turncoat==nil then return false end
if not O(OF.gamemodes.role(0))then return false end
local dx,dy,dz=m.pos.x-x,m.pos.y+80-y,m.pos.z-z
local cm=math.sqrt(dx*dx+dy*dy+dz*dz)if cm>cx then return false end
local d=cm<=G.MINE_CORE and G.MINE_MOST or OF.arms.grenade_damage(cm,cx)return OF.turncoat.take_hazard(d,word)end
local function bM(now,here)for at=#J.falls,1,-1 do
local f=J.falls[at]
local cy=now-f.at
local cV=G.TRAP_WARN+G.TRAP_FALL
if f.kind=="thwomp"then
if f.o==nil and here~=false and OF.util.asks(OF.slots,"spawn_non_sync")then
f.o=OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_THWOMP,f.x,f.y+G.TRAP_DROP,f.z,nil)end
if f.o~=nil and cy>=G.TRAP_WARN then
local share=math.min(1,(cy-G.TRAP_WARN)/G.TRAP_FALL)f.o.oPosY=f.y+G.TRAP_DROP*(1-share)end
end
if not f.hit and cy>=cV then
f.hit=true
if f.kind=="thwomp"then
OF.util.optional("set_environmental_camera_shake",nil,SHAKE_ENV_EXPLOSION)
local m=gMarioStates[0]if m~=nil and m.pos~=nil then
local dx,dz=m.pos.x-f.x,m.pos.z-f.z
if dx*dx+dz*dz<=G.THWOMP_REACH^2 and math.abs(m.pos.y-f.y)<400 then
OF.turncoat.take_hazard(G.THWOMP_HIT,"a Thwomp trap")end
end
else
G.blast(f.x,f.y,f.z,G.BURST_REACH,"a Bob-omb trap")if OF.util.asks(OF.kit,"boom")then
OF.kit.boom(f.x+250,f.y,f.z)
OF.kit.boom(f.x-200,f.y,f.z+200)end
end
end
if cy>=cV+60 then
if f.o~=nil then OF.util.optional("obj_mark_for_deletion",nil,f.o)end
table.remove(J.falls,at)end
end
end
local R
local want={}
local function need(key,model,x,y,z,scale)want[key]=true
if J.props[key]==nil and model~=nil and OF.util.asks(OF.slots,"spawn_non_sync")then
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(d1)if scale~=nil then OF.util.optional("obj_scale",nil,d1,scale)end
end)if o~=nil then J.props[key]=o end
end
end
local function bN()for key in pairs(want)do want[key]=nil end
for _,mine in ipairs(G.mines())do
need("m"..mine.id,G.mine_model()or E_MODEL_BLACK_BOBOMB,mine.x,mine.y,mine.z,G.mine_model()~=nil and G.MINE_SCALE or nil)end
local scale=G.MODEL_SCALE
for n,cn in ipairs(G.stations())do
if(cn.hp or 1)>0 then
need("h"..n,E_MODEL_HEART,cn.x,cn.y+190,cn.z)need("c"..n,G.model(G.MODELS.station),cn.x,cn.y,cn.z,scale)end
end
for n,t in ipairs(G.testers())do
need("t"..n,G.model(G.MODELS.tester),t.x,t.y,t.z,scale)
local dH=G.LAMPS[t.state]or G.LAMPS[0]need("l"..n..":"..tostring(t.state),G.model(dH),t.x,t.y,t.z,scale)end
for n,j in ipairs(G.jammers())do
need("j"..n,G.model(G.MODELS.jammer),j.x,j.y,j.z,scale)end
for k,e in ipairs(G.floor())do
if e.g<0 and e.key~=nil then
local id=G.gun_model(e.key)if id~=nil then need("f"..k..e.key,id,e.x,e.y+24,e.z,G.GUN_SCALE)end
end
end
for k,b in ipairs(G.ammo())do
if b.t==0 then need("a"..k,G.model(G.MODELS.ammo),b.x,b.y,b.z,scale)end
end
for key,o in pairs(J.props)do
if want[key]==nil or o.activeFlags==0 then
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
J.props[key]=nil
end
end
for key,o in pairs(J.props)do
local first=string.sub(key,1,1)if first=="h"then o.oFaceAngleYaw=(o.oFaceAngleYaw or 0)+0x400 end
if first=="l"and string.sub(key,-2)==":1"then o.oFaceAngleYaw=(o.oFaceAngleYaw or 0)+0x900 end
if first=="f"then
o.oFaceAngleYaw=(o.oFaceAngleYaw or 0)+0x200
o.oFaceAngleRoll=0x4000
end
end
end
function G.model(geo)J.models=J.models or{}
local got=J.models[geo]if got==nil then
local id=geo~=nil and OF.util.optional("smlua_model_util_get_id",nil,geo)or nil
got=type(id)=="number"and id or false
J.models[geo]=got
end
return got or nil
end
G.GUN_SCALE=0.34
function G.gun_model(key)J.gunModels=J.gunModels or{}
local got=J.gunModels[key]if got==nil then
local spec=OF.shooter~=nil and OF.shooter.MODELS~=nil and OF.shooter.MODELS[key]or nil
local id=spec~=nil and OF.util.optional("smlua_model_util_get_id",nil,spec.geo)or nil
got=type(id)=="number"and id or false
J.gunModels[key]=got
end
return got or nil
end
local function a1()if J.ghost~=nil then R()end
J.placing,J.placeTrap=nil,nil
for _,o in pairs(J.props)do
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
J.props={}for _,f in ipairs(J.falls)do
if OF.util.owns(f.o)then OF.util.optional("obj_mark_for_deletion",nil,f.o)end
end
J.falls={}end
function G.try_grab(m)if m==nil or m.pos==nil or not G.floor_open()then return false end
if not O(OF.gamemodes.role(0))then return false end
local now=N()if now-J.grabAt<20 then return false end
local best,bO=nil,nil
for k,e in ipairs(G.floor())do
if e.g<0 then
local dx,dy,dz=m.pos.x-e.x,m.pos.y-e.y,m.pos.z-e.z
local d=dx*dx+dy*dy+dz*dz
if d<=G.FLOOR_REACH^2 and(bO==nil or d<bO)then best,bO=k,d end
end
end
if best==nil then return false end
J.grabAt=now
OF.util.report(OF.net.host_does("tcgrab",best))return true
end
function G.try_ammo(m)if m==nil or m.pos==nil or not G.floor_open()then return false end
if not O(OF.gamemodes.role(0))then return false end
local now=N()if now-(J.ammoAt or-999)<20 then return false end
if not OF.util.asks(OF.arms,"held_short")or not OF.arms.held_short()then return false end
for k,b in ipairs(G.ammo())do
if b.t==0 then
local dx,dy,dz=m.pos.x-b.x,m.pos.y-b.y,m.pos.z-b.z
if dx*dx+dy*dy+dz*dz<=G.AMMO_REACH^2 then
J.ammoAt=now
OF.util.report(OF.net.host_does("tcammo",k))return true
end
end
end
return false
end
local function ag()
local mine=am()+1
J.ammoTaken=J.ammoTaken or{}for k,b in ipairs(G.ammo())do
if b.t==mine and not J.ammoTaken[k]then
J.ammoTaken[k]=true
if OF.util.asks(OF.arms,"refill_held")and OF.arms.refill_held()then
P(OF.lang.t("Ammo box: your gun's ammo is full"),"good")
OF.util.optional("play_sound",nil,SOUND_GENERAL_COLLECT_1UP or SOUND_MENU_CLICK_FILE_SELECT,gMarioStates[0].marioObj.header.gfx.cameraToObject)end
end
end
end
G.fill_what_is_mine=ag
local function aN()
local mine=am()for k,e in ipairs(G.floor())do
if e.g==mine and not J.equipped[k]and e.key~=nil then
J.equipped[k]=true
if OF.util.asks(OF.arms,"take_up")and OF.arms.take_up(e.key)then
P(OF.lang.fill("Picked up: @",OF.arms.WEAPONS[e.key]~=nil and OF.arms.WEAPONS[e.key].name or e.key),"good")end
end
end
end
local function aH()if J.visitStation~=nil and(J.visitOwed or 0)>0 then
OF.util.report(OF.net.host_does("tcheal",J.visitStation,J.visitOwed))end
J.visitOwed=0
end
local function bp(m)J.healTick=J.healTick+1
local at=nil
for n,cW in ipairs(G.stations())do
local dx,dy,dz=m.pos.x-cW.x,m.pos.y-cW.y,m.pos.z-cW.z
if(cW.hp or 1)>0 and dx*dx+dy*dy+dz*dz<=G.STATION_REACH^2
and cW.store>(J.visitOwed or 0)then
at=n
end
end
if at~=J.visitStation then
aH()J.visitStation,J.visit=at,0
end
if at==nil or J.healTick%G.STATION_EVERY~=0 then return false end
if J.visit>=G.STATION_VISIT then return false end
if not(OF.util.asks(OF.arms,"heal")and OF.arms.heal(1))then return false end
J.visit=J.visit+1
J.visitOwed=(J.visitOwed or 0)+1
if J.visitOwed>=5 then aH()end
return true
end
local function bP(now)if J.radarUntil==nil then return end
if J.radarAt~=nil and now-J.radarAt<G.RADAR_EVERY then return end
J.radarAt=now
J.pings={}if#G.jammers()>0 then
J.jammedPing=true
sound("error")return
end
J.jammedPing=false
for _,entry in ipairs(ak())do
local o=gMarioStates[entry.localIndex]if entry.localIndex~=0 and o~=nil and o.pos~=nil then
J.pings[#J.pings+1]={li=entry.localIndex,x=o.pos.x,y=o.pos.y,z=o.pos.z}end
end
sound("wheel_tick")end
function G.mine_armed(mine,now)J.mineSeen=J.mineSeen or{}
local co=J.mineSeen[mine.id]if co==nil then
co=now
J.mineSeen[mine.id]=now
end
return now-co>=G.MINE_ARM
end
local function cp()if not J.owned.dna or J.charge>=100 then return end
J.charge=math.min(100,J.charge+100/G.DNA_CHARGE)end
local function bQ(m,now)for _,mine in ipairs(G.mines())do
local dx,dy,dz=m.pos.x-mine.x,m.pos.y-mine.y,m.pos.z-mine.z
local ea=dx*dx+dy*dy+dz*dz
local dd=G.mine_armed(mine,now)if dd and ea<=G.MINE_TRIGGER^2 and not J.stepped[mine.id]then
J.stepped[mine.id]=true
OF.util.report(OF.net.host_does("tcmine",mine.id))end
end
end
local function bR(m,now)for _,mine in ipairs(G.mines())do
local o=J.props["m"..mine.id]if o~=nil and o.activeFlags~=0 and G.mine_armed(mine,now)then
local dx,dy,dz=m.pos.x-mine.x,m.pos.y-mine.y,m.pos.z-mine.z
if dx*dx+dy*dy+dz*dz<=G.MINE_HEARD^2
and now-(J.beepAt[mine.id]or-9999)>=G.MINE_BEEP then
J.beepAt[mine.id]=now
local bank=SOUND_GENERAL2_SWITCH_TICK_FAST or SOUND_GENERAL_SWITCH_TICK_FAST
if bank~=nil and o.header~=nil and o.header.gfx~=nil then
OF.util.optional("play_sound",nil,bank,o.header.gfx.cameraToObject)end
end
end
end
end
function G.work_defuse(m,pad)if G.role()~="d"or m==nil or m.pos==nil then
J.defuse=nil
return false
end
local near=nil
for _,mine in ipairs(G.mines())do
local dx,dy,dz=m.pos.x-mine.x,m.pos.y-mine.y,m.pos.z-mine.z
if dx*dx+dy*dy+dz*dz<=G.DEFUSE_REACH^2 then near=mine end
end
local dI=near~=nil and OF.util.has_flag(pad.buttonDown or 0,Y_BUTTON or 0x0080)if not dI then
J.defuse=nil
return false
end
if J.defuse==nil or J.defuse.id~=near.id then J.defuse={id=near.id,frames=0}end
J.defuse.frames=J.defuse.frames+1
if J.defuse.frames==G.DEFUSE_FRAMES then
OF.util.report(OF.net.host_does("tcdefuse",near.id))sound("select")end
if OF.util.asks(OF.input,"take")then OF.input.take(m,Y_BUTTON or 0x0080)end
return true
end
G.PLACE_REACH=520
G.MINE_GEO="of_wpn_mine_geo"G.MINE_SCALE=0.25
function G.mine_model()if J.mineModel==nil then
local id=OF.util.optional("smlua_model_util_get_id",nil,G.MINE_GEO)J.mineModel=type(id)=="number"and id or false
end
return J.mineModel or nil
end
function G.placing_now()return J.placing
end
function G.place_point(m)if m==nil or m.pos==nil or not OF.util.asks(OF.util,"view_axis")then return nil end
local ex,ey,ez,dx,dy,dz=OF.util.view_axis()if ex==nil then return nil end
local bw=3000
local x,y,z=ex+dx*bw,ey+dy*bw,ez+dz*bw
local bx=OF.util.optional("collision_find_surface_on_ray",nil,ex,ey,ez,dx*bw,dy*bw,dz*bw)if bx~=nil and bx.surface~=nil and bx.hitPos~=nil then
x,y,z=bx.hitPos.x,bx.hitPos.y,bx.hitPos.z
end
local hx,hz=x-m.pos.x,z-m.pos.z
local h=math.sqrt(hx*hx+hz*hz)if h>G.PLACE_REACH then
x,z=m.pos.x+hx/h*G.PLACE_REACH,m.pos.z+hz/h*G.PLACE_REACH
y=m.pos.y+100
end
local floor=OF.util.optional("find_floor_height",nil,x,y+40,z)if type(floor)~="number"or floor<-10000 or math.abs(floor-m.pos.y)>600 then return nil end
return x,floor,z
end
R=function()if OF.util.owns(J.ghost)then OF.util.optional("obj_mark_for_deletion",nil,J.ghost)end
J.ghost=nil
end
function G.place_at(x,y,z)
local key=J.placing
if key==nil then return false end
if key=="trap"then
local ok,dJ=G.spring_at(J.placeTrap,x,y,z)P(dJ or OF.lang.t("That did not work - try again."),ok and"good"or"bad")J.placing,J.placeTrap=nil,nil
R()return ok
end
local row=G.ITEM_BY[key]
local ok=G.ask_paid(key,x,y,z,row~=nil and row.cost or 1)if ok then
J.owned[key]=true
J.spent=J.spent+(row~=nil and row.cost or 1)if OF.util.asks(OF.turncoat,"note_act")then OF.turncoat.note_act()end
P(OF.lang.fill("Placed: @",OF.lang.t(row~=nil and row.name or key)),"good")sound("select")else
P(OF.lang.t("That did not work - try again."),"bad")end
J.placing=nil
R()return ok
end
function G.work_placing(m,pad)if J.placing==nil then
if J.ghost~=nil then R()end
return false
end
local x,y,z=G.place_point(m)J.placeAt=x~=nil and{x=x,y=y,z=z}or nil
if x~=nil and(J.placing=="mine"or J.placing=="jammer")then
if J.ghost==nil or J.ghost.activeFlags==0 then
local dp=J.placing=="jammer"
local model=dp and G.model(G.MODELS.jammer)or G.mine_model()if model~=nil and OF.util.asks(OF.slots,"spawn_non_sync")then
J.ghost=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(o)
OF.util.optional("obj_scale",nil,o,dp and G.MODEL_SCALE or G.MINE_SCALE)o.oOpacity=120
end)end
end
if J.ghost~=nil then J.ghost.oPosX,J.ghost.oPosY,J.ghost.oPosZ=x,y,z end
elseif x~=nil and J.placing=="trap"then
local cX=G.traps()[J.placeTrap or 0]
local bq=cX~=nil and cX.kind=="thwomp"
local model=bq and E_MODEL_THWOMP or E_MODEL_BLACK_BOBOMB
if(J.ghost==nil or J.ghost.activeFlags==0)and type(model)=="number"and OF.util.asks(OF.slots,"spawn_non_sync")then
J.ghost=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(o)
OF.util.optional("obj_scale",nil,o,bq and 0.45 or 1.0)o.oOpacity=110
end)end
if J.ghost~=nil then J.ghost.oPosX,J.ghost.oPosY,J.ghost.oPosZ=x,y+(bq and 140 or 0),z end
elseif J.ghost~=nil then
R()end
local a,b=A_BUTTON or 0x8000,B_BUTTON or 0x4000
local function edge(button)if OF.util.asks(OF.arms,"pad_edge")then return OF.arms.pad_edge(button)end
return OF.util.has_flag(pad.buttonPressed or 0,button)end
if edge(b)then
J.placing,J.placeTrap=nil,nil
R()sound("close")elseif edge(a)then
if x==nil then
P(OF.lang.t("Not there - aim at the floor nearby"),"bad")else
G.place_at(x,y,z)end
end
if OF.util.asks(OF.input,"claim")then OF.input.claim(m,{a,b},true)end
return true
end
local aA=nil
function G.hold_view(on)
local fp=gFirstPersonCamera
if on then
if aA~=nil or fp==nil then return false end
aA=true
OF.util.look_hold("turncoatShop",true,true)return true
end
if aA==nil then return false end
OF.util.look_free("turncoatShop")aA=nil
return true
end
local function aq(rows,step)if#rows==0 or step==0 then return false end
J.cursor=(J.cursor-1+step)%#rows+1
sound("wheel_tick")return true
end
local function br(rows)
local row=rows[J.cursor]if row==nil then return false end
local ok,cY=G.buy(row.key)if cY~=nil then P(cY,ok and"good"or"bad")end
return ok
end
local function bS(rows,now)
local ee=OF.arms~=nil and OF.arms.pad or{}
local bT,aQ=ee.mouse or 0,ee.mouseWas or 0
local dq=type(L_MOUSE_BUTTON)=="number"and L_MOUSE_BUTTON or 1
local dr=type(R_MOUSE_BUTTON)=="number"and R_MOUSE_BUTTON or 4
local cz=(bT&dq)~=0 and(aQ&dq)==0
local b8=(bT&dr)~=0 and(aQ&dr)==0
local moved=OF.util.asks(OF.arms,"pick_pointer")and OF.arms.pick_pointer(J.pointer,now)or false
if moved or cz or b8 then
J.mouseAt=now
G.hold_view(true)end
local cA=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
if cA>0 then aq(rows,-1)elseif cA<0 then aq(rows,1)end
local L=J.layout
local over=nil
if L~=nil and J.pointer.mx~=nil then
for at,box in ipairs(L.rows or{})do
if OF.arms.pick_in_box(box,J.pointer.mx,J.pointer.my)then over=at end
end
end
if moved and over~=nil and over~=J.cursor then
J.cursor=over
sound("wheel_tick")end
if cz and over~=nil then
J.cursor=over
br(rows)elseif b8 then
J.open=false
sound("close")end
return(bT|aQ)~=0
end
local function bb(m)if m==nil or m.playerIndex~=0 or m.controller==nil then return end
local code=G.role()
local dK=OF.util.menu_has_screen()or(OF.util.asks(OF.input,"blocked")and OF.input.blocked())if code==nil or dK then
J.downWas=nil
J.open=false
if code==nil then J.placing=nil end
if J.placing==nil and J.ghost~=nil then R()end
G.hold_view(false)return
end
local pad=m.controller
if J.placing~=nil then
G.hold_view(false)G.work_placing(m,pad)return
end
if not J.toldShop then
J.toldShop=true
P(OF.lang.t("Your shop: D-pad left"),G.SHOP_TONES[code]or"info")end
local aJ=pad.buttonPressed or 0
local bU=pad.buttonDown or 0
if OF.util.asks(OF.arms,"pad_held")and OF.util.asks(OF.arms,"pad_fresh")and OF.arms.pad_fresh()then
for _,b in ipairs({G.SHOP_BUTTON,A_BUTTON or 0x8000,B_BUTTON or 0x4000})do
if OF.arms.pad_held(b)then bU=bU|b end
end
end
aJ=bU&~(J.downWas or 0)J.downWas=bU
if OF.util.has_flag(aJ,G.SHOP_BUTTON)then
J.open=not J.open
J.cursor,J.stickWas=1,0
sound(J.open and"open"or"close")if OF.util.asks(OF.input,"take")then OF.input.take(m,G.SHOP_BUTTON)end
if not J.open then G.hold_view(false)end
return
end
if not J.open then
G.hold_view(false)return
end
local rows=G.rows(code)if J.cursor>#rows then J.cursor=math.max(1,#rows)end
if#rows>0 and OF.util.asks(OF.arms,"pad_edge")then
if OF.arms.pad_edge(U_JPAD or 0x0800)then aq(rows,-1)elseif OF.arms.pad_edge(D_JPAD or 0x0400)then aq(rows,1)end
end
local bd=bS(rows,N())if not J.open then
G.hold_view(false)return
end
local a,b=A_BUTTON or 0x8000,B_BUTTON or 0x4000
if not bd and OF.util.has_flag(aJ,a)then
br(rows)elseif not bd and OF.util.has_flag(aJ,b)then
J.open=false
G.hold_view(false)end
if OF.util.asks(OF.input,"claim")then OF.input.claim(m,{a,b},false)end
end
G.pad_frame=bb
if OF.arms~=nil and type(OF.arms.own_dpad)=="function"then
OF.arms.own_dpad("tcShop",function()return J.open==true and G.role()~=nil end)end
hook_event(HOOK_BEFORE_MARIO_UPDATE,bb,OF.LOCAL_MARIO)hook_event(HOOK_ON_LEVEL_INIT,function()J.ghost=nil end)
local function b9()
local dL=gNetworkPlayers[0]if dL==nil then return 0 end
return(dL.currLevelNum or 0)*64+(dL.currAreaIndex or 1)end
local function a7()J.props={}for _,f in ipairs(J.falls)do f.o=nil end
J.ghost=nil
end
local function aa()
local here=b9()if J.propsAt~=nil and J.propsAt~=here then a7()end
J.propsAt=here
end
G.props_follow_the_area=aa
local function frame()az()if not U()then
if next(J.props)~=nil or#J.falls>0 then a1()end
return
end
local now=N()aa()
local here=G.labels_here()if here then bN()end
bM(now,here)if G.floor_open()then
aN()ag()
local dt=gMarioStates[0]if dt~=nil then G.try_ammo(dt)end
end
if not live()then return end
G.tell_karma()bh()aM()b_(now)cp()
local m=gMarioStates[0]if m~=nil and m.pos~=nil and O(OF.gamemodes.role(0))then
bp(m)bQ(m,now)bR(m,now)a0(m,now)end
bP(now)end
G.frame=frame
hook_event(HOOK_UPDATE,frame)
local aR={x=0,y=0,z=0}
function G.labels_here()
local place=OF.util.asks(OF.gamemodes,"round_place")and OF.gamemodes.round_place()or nil
if place==nil then return true end
local dM=gNetworkPlayers[0]if dM==nil then return false end
return dM.currLevelNum==place.level and(dM.currAreaIndex or 1)==(place.area or 1)end
local aK={x=0,y=0,z=0}
local function label(x,y,z,text,r,g,b,de)aK.x,aK.y,aK.z=x,y,z
if OF.util.world_screen(aK,aR)then
OF.util.world_label(aR.x,aR.y,text,0.55,r,g,b,de or 220)return true
end
return false
end
local a2={[0]={"Traitor tester - stand on the pad",255,190,80},[1]={"Testing @...",225,236,255},[2]={"@: innocent side",90,240,120},[3]={"@: NOT innocent",255,70,60},[4]={"No reading - jammed",190,100,255},[5]={"Tester recharging",170,170,180},}
function G.draw_testers(m,near,now)for n,t in ipairs(G.testers())do
if near(t.x,t.y,t.z,2200)and(not OF.util.asks(OF.turncoat,"sees")or OF.turncoat.sees(t.x,t.y+180,t.z,"t"..n))then
local w=a2[t.state]or a2[0]
local d2=(t.subject or-1)>=0 and OF.util.local_from_global(t.subject)or nil
local d3=d2~=nil and gNetworkPlayers[d2]or nil
local text=OF.lang.fill(w[1],d3~=nil and OF.util.plain(d3.name)or"?")if t.state==G.TEST_IDLE and near(t.x,t.y,t.z,G.TESTER_REACH)and OF.turncoat.phase()=="active"then
text=OF.lang.t("Y - test whoever stands on the pad")end
label(t.x,t.y+250,t.z,text,w[2],w[3],w[4],235)end
end
for n,j in ipairs(G.jammers())do
if near(j.x,j.y,j.z,1200)and(not OF.util.asks(OF.turncoat,"sees")or OF.turncoat.sees(j.x,j.y+40,j.z,"j"..n))then
local df=(now//15)%2==0 and 255 or 150
label(j.x,j.y+110,j.z,OF.lang.t("Jammer"),190,100,255,df)end
end
end
G.LIGHTS_FRAMES=450
G.LIGHTS_STRIPS=40
function G.dark_now()return J.darkUntil~=nil and N()<J.darkUntil and U()end
function G.draw_dark(code)if not G.dark_now()then return false end
local left=J.darkUntil-N()
local k=math.min(1,left/15,(G.LIGHTS_FRAMES-left)/15)return G.dark_pool(k,code~=nil and OF.turncoat.team_of(code)=="t")end
function G.dark_pool(k,dg)
local H=OF.hud
if H==nil or not OF.util.asks(H,"screen")then return false end
local sw,sh=H.screen()if dg then
H.rect(0,0,sw,sh,"green",math.floor(70*k))H.text_centred(OF.lang.t("NIGHT VISION"),sw/2,sh*0.12,"body","green",math.floor(220*k))return true
end
local r=sh*0.2
local cZ,eb=sw/2,sh/2
local band=sh/G.LIGHTS_STRIPS
local a=math.floor(246*k)for i=0,G.LIGHTS_STRIPS-1 do
local y=i*band
local c_=y+band/2-eb
local half=math.abs(c_)<r and math.sqrt(r*r-c_*c_)or 0
if half<=0 then
H.rect(0,y,sw,band+1,"shade",a)else
H.rect(0,y,cZ-half+1,band+1,"shade",a)H.rect(cZ+half-1,y,sw-(cZ+half)+2,band+1,"shade",a)H.rect(cZ-half,y,half*0.25,band+1,"shade",math.floor(a*0.5))H.rect(cZ+half*0.75,y,half*0.25,band+1,"shade",math.floor(a*0.5))end
end
return true
end
G.TRACE_FRAMES,G.TRACE_NEAR,G.TRACE_MOST,G.TRACE_DROP=2700,2200,48,0x40
G.TRACE_RGB={170,225,255}G.TRACE_ART,G.TRACE_ART_S,G.TRACE_SIZE="of_hud_print","of_hud_print_s",46
local aL,ad={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.draw_trace(x,y,z,cB,key)aL.x,aL.y,aL.z=x,y,z
if not OF.util.world_screen(aL,ad)then return false end
local cC=tonumber(ad.z)or-1
if cC>=-1 then return false end
local du=rawget(_G,"djui_hud_get_fov_coeff")
local k=(-300/cC)*(type(du)=="function"and du()or 1)
local size=math.max(6,math.min(64,G.TRACE_SIZE*k))
local c=G.TRACE_RGB
local H=OF.hud
local bV=H~=nil and type(H.art)=="function"and H.art(size<28 and G.TRACE_ART_S or G.TRACE_ART)or nil
djui_hud_set_color(c[1],c[2],c[3],math.max(0,math.min(255,math.floor(cB))))if bV~=nil then
local w=bV.width or 64
local px,py=ad.x-size/2,ad.y-size/2
local bW=(key~=nil and type(H.slid)=="function")and H.slid(key,px,py,size)or nil
if bW~=nil then bW.k=(bW.scale or size)/size end
if type(H.texture)=="function"then
H.texture(bV,px,py,size/w,size/w,bW)else
djui_hud_render_texture(bV,px,py,size/w,size/w)end
elseif H~=nil and type(H.draw_glyph)=="function"then
H.draw_glyph("ring",ad.x,ad.y,size*0.7,c,cB)end
djui_hud_set_color(255,255,255,255)return true
end
local bf={}
function G.trace_frame()if not J.owned.magnifier or not U()then
if not U()then J.traces=nil end
return 0
end
J.traces=J.traces or{}
local now,noted=N(),0
for i=0,(MAX_PLAYERS or 16)-1 do
local m,d4=gMarioStates[i],gNetworkPlayers[i]if m~=nil and d4~=nil and d4.connected then
local h=tonumber(m.health)or 0
local was=bf[i]if was~=nil and h<was-G.TRACE_DROP then
table.insert(J.traces,{x=m.pos.x,y=m.pos.y,z=m.pos.z,at=now})noted=noted+1
if#J.traces>G.TRACE_MOST then table.remove(J.traces,1)end
end
bf[i]=h
end
end
for k=#J.traces,1,-1 do
if now-J.traces[k].at>G.TRACE_FRAMES then table.remove(J.traces,k)end
end
return noted
end
local function bX(m,code,now)if not G.labels_here()then return end
local function near(x,y,z,cD)
local dx,dy,dz=x-m.pos.x,y-m.pos.y,z-m.pos.z
return dx*dx+dy*dy+dz*dz<=cD*cD
end
for k,e in ipairs(G.floor())do
if e.g<0 and e.key~=nil and near(e.x,e.y,e.z,G.FLOOR_LABEL)and(not OF.util.asks(OF.turncoat,"sees")or OF.turncoat.sees(e.x,e.y+40,e.z,"f"..k))then
local w=OF.arms.WEAPONS[e.key]
local word=w~=nil and w.name or e.key
if near(e.x,e.y,e.z,G.FLOOR_REACH)then word=word.." - "..OF.lang.t("Y takes it")end
label(e.x,e.y+70,e.z,word,240,220,120)end
end
local aS=nil
for k,b in ipairs(G.ammo())do
if b.t==0 and near(b.x,b.y,b.z,G.FLOOR_LABEL)and(not OF.util.asks(OF.turncoat,"sees")or OF.turncoat.sees(b.x,b.y+30,b.z,"a"..k))then
aS=aS or OF.lang.t("Ammo box - walk over it")label(b.x,b.y+60,b.z,aS,170,230,120)end
end
if J.placing~=nil and J.placeAt~=nil then
local a=J.placeAt
local word=J.placing=="mine"and OF.lang.t("Mine here")or(J.placing=="trap"and OF.lang.t("Trap here")or(J.placing=="jammer"and OF.lang.t("Jammer here")or OF.lang.t("Decoy here")))label(a.x,a.y+30,a.z,word,255,200,90)end
for _,st in ipairs(G.stations())do
if(st.hp or 1)>0 and near(st.x,st.y,st.z,2000)and(not OF.util.asks(OF.turncoat,"sees")or OF.turncoat.sees(st.x,st.y+100,st.z,"h"..st.x))then
label(st.x,st.y+230,st.z,OF.lang.fill("Health station - @",tostring(st.store)),120,240,140)end
end
G.draw_testers(m,near,now)if J.owned.magnifier and J.traces~=nil then
for k,t in ipairs(J.traces)do
if near(t.x,t.y,t.z,G.TRACE_NEAR)and(not OF.util.asks(OF.turncoat,"sees")or OF.turncoat.sees(t.x,t.y+20,t.z,"b"..k))then
local dN=1-(now-t.at)/G.TRACE_FRAMES
local c0=0.85+0.15*math.sin((now+k*17)*0.08)G.draw_trace(t.x,t.y+8,t.z,(90+160*math.max(0,dN))*c0,"print"..t.at..":"..k)end
end
end
if J.jammedPing and J.radarUntil~=nil and J.radarAt~=nil and now-J.radarAt<90 then
label(m.pos.x,m.pos.y+220,m.pos.z,OF.lang.t("Radar jammed"),190,90,255,230)end
local c1=J.radarAt~=nil and math.max(0,1-(now-J.radarAt)/G.RADAR_FADE)or 0
if c1>0 then
for _,p in ipairs(J.pings)do
local bY={230,230,230}
local mode=OF.gamemodes.current()if mode~=nil and type(mode.tag_tone)=="function"and mode.tag_tone(p.li)=="red"then bY={255,90,90}end
label(p.x,p.y+100,p.z,"o",bY[1],bY[2],bY[3],math.floor(60+160*c1))end
end
if J.trail~=nil then
if now-J.trail.at>G.DNA_TRAIL then
J.trail=nil
else
local dx,dz=J.trail.x-m.pos.x,J.trail.z-m.pos.z
local _=dx+dz
label(J.trail.x,J.trail.y+120,J.trail.z,OF.lang.t("DNA: the killer is here"),120,200,255,255)end
end
if J.defuse~=nil then
for _,mine in ipairs(G.mines())do
if mine.id==J.defuse.id then
local share=math.min(1,J.defuse.frames/G.DEFUSE_FRAMES)label(mine.x,mine.y+90,mine.z,OF.lang.fill("Defusing @ %",tostring(math.floor(share*100))),120,240,140,255)end
end
end
if code=="t"then
for _,mine in ipairs(G.mines())do
if near(mine.x,mine.y,mine.z,2500)then label(mine.x,mine.y+90,mine.z,OF.lang.t("Mine"),255,110,110)end
end
end
for _,f in ipairs(J.falls)do
local c2=now-f.at
if c2<G.TRAP_WARN then
local cE=f.kind=="thwomp"and G.THWOMP_REACH or G.BURST_CORE*2
local dh=0.5+0.5*math.sin(c2*(0.25+c2/G.TRAP_WARN*0.5))
local di=math.floor(140+115*dh)for n=0,11 do
local a=n*math.pi/6
label(f.x+math.sin(a)*cE,f.y+10,f.z+math.cos(a)*cE,"x",255,70,70,di)end
label(f.x,f.y+120,f.z,"!!",255,80,80,255)end
end
end
local cJ={rows={}}
local bz={}
local T={}
function G.draw_cut_shop(code,rows,c3,x,y)
local E=OF.edgeend
local C=OF.edge
local u=C.unit()C.begin(1,u)
local w=720*u
x=math.max(40*u,x-160*u)
local _,ec=djui_hud_get_screen_width(),djui_hud_get_screen_height()y=math.min(y,120*u)
local bZ=math.min(96*u,(ec-40*u-y-176*u-112*u)/math.max(1,#rows))
local aT=bZ-12*u
local bs=aT>=64*u
for i=#T,1,-1 do T[i]=nil end
for _,c4 in ipairs(G.ITEMS)do
if J.owned[c4.key]then T[#T+1]=OF.lang.t(c4.name)end
end
local h=176*u+#rows*bZ+112*u+(#T>0 and 48*u or 0)E.panel(x,y,w,h,u,1,E.tone(c3))C.text(E.UP(G.SHOP_NAMES[code]or"Detective shop"),x+40*u,y+30*u,0.42*u,E.tone(c3),1)E.headline_under(E.UP("Shop"),x+40*u,y+56*u,u,1,1.1,320,6)C.text_cap_right(E.UP("Credits").." "..E.NUM(G.credits()),x+w-40*u,y+64*u,0.56*u,C.ACC,1)
local layout=cJ
for i=#rows+1,#layout.rows do layout.rows[i]=nil end
local ry=y+168*u
local d5=40*u
for at,row in ipairs(rows)do
local ca=at==J.cursor
local owned=J.owned[row.key]or(row.trap~=nil and(J.fired[row.trap]or(G.traps()[row.trap]or{}).used))
local rx,rw=x+d5-8*u,w-2*d5+16*u
if ca then C.lit(rx,ry,rw,aT,16*u,1)else C.para(rx,ry,rw,aT,16*u,C.CELL,0.92)end
local cF=owned and OF.lang.t("owned")or(row.cost==0 and OF.lang.t("free")or(E.NUM(row.cost).." "..E.UP("cr")))if row.scan~=nil then cF=J.charge>=100 and OF.lang.t("ready")or(E.NUM(J.charge).." %")end
local tw=120*u
E.tag(E.UP(cF),rx+rw-24*u-tw,ry+aT/2-18*u,tw,36*u,ca and C.ACC or C.INK,ca and C.HOT or C.ACC,0.30*u,owned and 0.6 or 1)
local dv=owned and C.MUTE or(ca and C.ACC or C.PAPER)if bs and row.help~=nil then
C.name_cap(E.SHOWN(OF.lang.t(row.name)),rx+36*u,ry+28*u,0.48*u,dv,1,rw-tw-72*u)C.special(C.fit(OF.lang.t(row.help),0.75*u,rw-tw-72*u,FONT_SPECIAL),rx+36*u,ry+46*u,0.75*u,C.SOFT,owned and 0.6 or 1)else
C.name_cap(E.SHOWN(OF.lang.t(row.name)),rx+28*u,ry+aT/2,0.48*u,dv,1,rw-tw-72*u)end
local box=bz[at]or{}bz[at]=box
box.x,box.y,box.w,box.h=rx,ry,rw,aT
layout.rows[at]=box
if ca then E.mark("shop",rx,ry,rw,aT)end
ry=ry+bZ
end
local pick=rows[J.cursor]if pick~=nil and not bs then
local lines=E.wrap_kept(OF.lang.t(pick.help),0.8*u,w-2*d5,2)for i=1,#lines do
C.special(lines[i],x+d5,ry+4*u+(i-1)*34*u,0.8*u,C.PAPER,0.9)end
end
if#T>0 then
local oy=y+h-40*u
local ox=x+d5
ox=ox+C.text_cap(E.UP("You have").."  ",ox,oy,0.32*u,C.ACC,1)for i=1,#T do
ox=ox+C.text_cap(E.UP(T[i])..(i<#T and",  "or""),ox,oy,0.32*u,C.PAPER,1)end
end
local Pt=J.pointer
if Pt.virtual and Pt.mx~=nil and J.mouseAt~=nil and N()-J.mouseAt<150 then
C.rect(Pt.mx-4,Pt.my-4,9,9,C.INK,1)C.rect(Pt.mx-2,Pt.my-2,5,5,C.ACC,1)end
C.finish()return layout
end
local function cb(code)
local cG=OF.hud
local rows=G.rows(code)
local ed,d6=cG.screen()
local width,dO=380,30
local total=70+#rows*dO+62
local x=math.floor((ed-width-230)/2)
local y=math.max(cG.MARGIN+110,math.floor((d6-total)/2))
local cH=OF.util.asks(OF.gamemodes,"side_bottom")and OF.gamemodes.side_bottom()or nil
local cI=OF.util.asks(OF.gamemodes,"side_board_right")and OF.gamemodes.side_board_right()or nil
if cH~=nil and(cI==nil or cI+12>x-10)then
y=math.min(math.max(y,cH+22),math.max(cG.MARGIN,d6-total-cG.MARGIN))end
local dP=G.SHOP_TONES[code]or"info"J.layout=G.draw_cut_shop(code,rows,dP,x,y)return
end
local function c5()if not U()then return end
local c6=OF.hud
if c6==nil or type(c6.plate)~="function"or c6.blocked()then return end
local m=gMarioStates[0]if m==nil or m.pos==nil then return end
local code=G.role()if O(OF.gamemodes.role(0))then bX(m,code,N())end
G.trace_frame()G.draw_dark(code)if J.open and code~=nil then cb(code)end
end
G.render=c5
function G.forget()J.spent,J.owned,J.open,J.cursor,J.stickWas=0,{},false,1,0
J.darkUntil,J.traces=nil,nil
J.radarUntil,J.radarAt,J.pings=nil,nil,{}J.equipped,J.grabAt,J.fired,J.seen,J.healTick,J.toldKarma={},-9999,{},{},0,false
J.ammoTaken,J.ammoAt={},-999
J.kit,J.samples,J.charge,J.trail,J.maskUntil,J.visit=false,{},100,nil,nil,0
J.visitStation,J.visitOwed,J.defuse,J.beepAt,J.stepped,J.mineSeen=nil,0,nil,{},{},{}J.toldShop,J.layout,J.loot,J.creditsWas,J.asked=false,nil,{},nil,{}J.probe,J.testAt,J.jammedPing=nil,nil,false
G.hold_view(false)a1()H.mines,H.mineSeq,H.perToken,H.fired,H.stations,H.stationBy={},0,{},{},{},{}H.testers,H.testerBy,H.jammers={},{},{}H.refillAt=nil
return true
end
function G.ready()return type(G.buy)=="function"and type(G.karma_round)=="function"end
