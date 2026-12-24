OF=OF or{}
OF.gm_downhill=OF.gm_downhill or{}
local G=OF.gm_downhill
local K={}
K.ROLE_RIDE="skating"
K.ROW_KEY="ofDhState"
K.SEAL_KEY="ofM_SkSeal"
K.COPY_KEY="ofM_SkCopy"
K.LINK_FRAMES=10
K.LINK_EASY=14
K.SKETCHY_KEEP=0.7
K.SKETCHY_PAY=0.5
K.PERFECT_BONUS=0.10
K.DEGRADE={1.0,0.75,0.5,0.25,0.1}
K.RECOVER_FRAMES=600
K.MANUAL_LINKS=3
K.GRAB_HOLD_EVERY,K.GRAB_HOLD_PAY=6,25
K.TWEAK_EVERY,K.TWEAK_PAY=4,30
K.GRIND_EVERY,K.GRIND_PAY=3,10
K.MANUAL_EVERY,K.MANUAL_PAY=3,8
K.MANUAL_BASE=50
K.BIG_AIR_FRAMES,K.BIG_AIR_PAY=40,100
K.GRIND_UNITS=36
K.MANUAL_MIN_SPEED=2
K.PERFECT_MAX=3
K.SUM_MAX=400000
K.MULT_MAX=40
K.COMBO_MAX=4000000
K.ROUND_MAX=100000000
K.GRAB_HOLD_FRAMES_MAX,K.TWEAK_FRAMES_MAX=240,240
K.RAIL_REPEAT_PAY=3
K.SPECIAL_FULL=6000
K.SPECIAL_DRAIN=1/1800
K.SEAL_FRAMES=90
K.SEAL_GRACE=45
K.WRITE_EVERY=15
K.WORD={"S","H","R","E","D"}
K.LETTER_PAY,K.WORD_PAY=500,2500
K.LETTER_REACH=110
K.SPOT_REACH=1.0
K.COPY_SET_SECONDS,K.COPY_TRY_SECONDS=15,15
K.REMOUNT=12
K.RULES={session=true,best=true,spots=true,copy=true}
local me={}
G.me=me
local function bb()return OF.boardride or{}end
function G.forget()
me.points,me.best,me.combo=0,0,nil
me.special=0
me.counts,me.countAge={},0
me.lastAt,me.clock={},0
me.letters,me.lettersGot=0,{}
me.spotBest={}
me.seq,me.lastTrick,me.copied=0,"",0
me.written,me.dirty,me.writeAge=nil,false,0
me.scoreSaid=nil
me.sealed,me.sealWait,me.sealedFor=false,0,0
me.sinceRide=0
me.lastPaid,me.lastPaidAge,me.lastLostAge=0,nil,nil
local bs=OF.boardride or{}
if type(bs.forget_me)=="function"then bs.forget_me()end
end
G.forget()
function G.live()
local bY=OF.gamemodes.current()
return bY~=nil and bY.key=="downhill"
and OF.gamemodes.state()==OF.gamemodes.ACTIVE
end
function G.rules()
local r=OF.gamemodes.option_now("rules")or"session"
if not K.RULES[r]then r="session"end
return r
end
function G.in_park()
local np=gNetworkPlayers[0]
if np==nil then return false end
local cz=OF.gamemodes
local place=cz.round_place()
if place==nil then return cz.holds_level(np.currLevelNum)end
if np.currLevelNum==place.level then return true end
for _,other in ipairs(place.also)do
if other==np.currLevelNum then return true end
end
return false
end
local function aj()
if OF.gamemodes.role(0)~=K.ROLE_RIDE then return false end
return OF.util.can_play(0)and G.in_park()
end
local function aC()
return OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()
end
function G.degrade_share(key)
local n=(me.counts[key]or 0)+1
return K.DEGRADE[math.min(n,#K.DEGRADE)]
end
local function aM(key)
me.counts[key]=(me.counts[key]or 0)+1
end
function G.recover_frame()
me.clock=(me.clock or 0)+1
me.countAge=me.countAge+1
if me.countAge<K.RECOVER_FRAMES then return false end
me.countAge=0
for key,n in pairs(me.counts)do
if n<=1 then me.counts[key]=nil else me.counts[key]=n-1 end
end
return true
end
local function N()
if me.combo==nil then
me.combo={tricks={},sum=0,mult=0,links=0,ground=0,spots={}}
end
return me.combo
end
G.open_combo=N
K.SPAM_FRAMES=90
function G.spammed(key)
local at=me.lastAt~=nil and me.lastAt[key]or nil
return at~=nil and(me.clock or 0)-at<K.SPAM_FRAMES
end
function G.add(key,name,base,bt)
local c=N()
local share=G.degrade_share(key)
local b1=G.spammed(key)
if b1 then share,bt=0,0 end
me.lastAt=me.lastAt or{}
me.lastAt[key]=me.clock or 0
local bu=math.floor((base or 0)*share+0.5)
aM(key)
c.sum=math.min(K.SUM_MAX,c.sum+bu)
c.mult=math.min(K.MULT_MAX,c.mult+(bt or 1))
local family=G.family_of(key)
c.families=c.families or{}
if family~=nil and not c.families[family]then
c.families[family]=true
if next(c.families,next(c.families))~=nil then c.mult=math.min(K.MULT_MAX,c.mult+1)end
end
table.insert(c.tricks,{key=key,name=name,pay=bu,age=0})
me.lastTrick=key
me.dirty=true
if OF.skatesfx~=nil then OF.skatesfx.cue("trick",{mult=c.mult})end
return bu
end
K.FAMILY={flip="flip",grab="grab",grind="grind",special="special",spin="air",
bodyflip="air",roll="air",manual="manual",nosemanual="manual",powerslide="ground",kickturn="ground",
nocomply="ground",revert="ground",gap="gap"}
function G.family_of(key)
local b2=string.match(key or"","^([%a]+)")
return K.FAMILY[b2 or""]
end
function G.add_points(n)
local c=N()
if type(n)~="number"or n~=n or n<=0 then return end
c.sum=math.min(K.SUM_MAX,c.sum+math.floor(math.min(n,K.SUM_MAX)))
me.dirty=true
end
function G.cap_total(n)
if type(n)~="number"or n~=n then return 0 end
return math.max(0,math.min(K.ROUND_MAX,math.floor(n)))
end
function G.combo_value(c)
c=c or me.combo
if c==nil then return 0 end
return math.min(K.COMBO_MAX,math.floor(math.min(K.SUM_MAX,c.sum)*math.max(1,math.min(K.MULT_MAX,c.mult))+0.5))
end
function G.bank(share)
local c=me.combo
me.combo=nil
if c==nil or#c.tricks==0 then return 0 end
local U=math.floor(G.combo_value(c)*(share or 1)+0.5)
U=math.max(0,math.min(K.COMBO_MAX,U))
me.points=G.cap_total(me.points+U)
if U>me.best then me.best=U end
for id in pairs(c.spots)do
if(me.spotBest[id]or 0)<U then me.spotBest[id]=U end
end
me.special=math.min(1,me.special+U/K.SPECIAL_FULL)
me.seq=me.seq+1
if G.rules()=="copy"then
local cs=G.copy_state()
if cs.phase=="try"and cs.trick~=""then
for _,t in ipairs(c.tricks)do
if G.row_trick(t.key)==cs.trick then me.copied=cs.ends break end
end
end
end
if U>0 then
if U>=5000 and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.fill("@ POINTS",tostring(U)),nil,{quiet=true})
end
end
me.lastPaid,me.lastPaidAge=U,0
if U>0 and OF.skatesfx~=nil then OF.skatesfx.cue("bank",{paid=U})end
G.write_row(true)
return U
end
function G.lose()
local had=me.combo~=nil and#me.combo.tricks>0
me.lostCombo=had and me.combo or nil
me.combo=nil
me.special=(me.special or 0)*0.5
if had then
if OF.skatesfx~=nil then OF.skatesfx.cue("lost")end
me.lastLostAge=0
end
G.write_row(true)
end
function G.board_event(m,kind,data)
if m==nil or m.playerIndex~=0 or not G.live()or me.sealed or not G.in_park()then return end
data=data or{}
if kind=="pop"then
N()
elseif kind=="land"then
G.on_land(data)
elseif kind=="grind_start"then
me.grindAcc=0
local g=bb().GRINDS~=nil and bb().GRINDS[data.kind]or nil
if data.moon then
G.add("special:moongrind","Moon Grind",2000,2)
G.special_used()
elseif g~=nil then
local c=N()
c.rails=c.rails or{}
local bw=(c.rails[data.line or 0]or 0)+(data.switch and 0 or 1)
c.rails[data.line or 0]=bw
if bw<=K.RAIL_REPEAT_PAY then
G.add("grind:"..g.key,g.name,g.base,1)
end
end
if me.combo~=nil then me.combo.links=0 end
elseif kind=="grind_tick"then
me.grindAcc=(me.grindAcc or 0)+math.max(0,math.min(data.dist or 0,60))
if me.grindAcc>=K.GRIND_UNITS then
local n=math.floor(me.grindAcc/K.GRIND_UNITS)
me.grindAcc=me.grindAcc-n*K.GRIND_UNITS
G.add_points(n*K.GRIND_PAY)
end
elseif kind=="grind_end"then
me.dirty=true
elseif kind=="manual_end"then
me.manualCapped=false
elseif kind=="manual_start"then
local c=N()
me.manualCapped=c.links>=K.MANUAL_LINKS
if me.manualCapped then
me.landWord={text=OF.lang.t("MANUAL LIMIT"),tone="warn",age=0}
return
end
c.links=c.links+1
G.add(data.nose and"nosemanual"or"manual",data.nose and"Nose Manual"or"Manual",K.MANUAL_BASE,1)
elseif kind=="powerslide"then
local c=N()
if#c.tricks>0 and not c.slid then
c.slid=true
G.add("powerslide","Powerslide",100,1)
end
elseif kind=="kickturn"then
if me.combo~=nil and#me.combo.tricks>0 then G.add("kickturn","Kickturn",50,0.5)end
elseif kind=="revert"then
G.add("revert","Revert",200,1)
elseif kind=="knock"then
if OF.skatesfx~=nil then OF.skatesfx.cue("knock")end
elseif kind=="bail"then
if OF.skatesfx~=nil and(data.why=="water"or data.why=="fell")then OF.skatesfx.cue(data.why)end
G.lose()
elseif kind=="remount"then
me.combo=nil
end
end
function G.special_used()
me.special=0
me.specialRung=false
if OF.skatesfx~=nil then OF.skatesfx.cue("special")end
end
function G.on_land(out)
if out.landing=="bail"then return end
local c=N()
local aB,aD=c.sum,#c.tricks
local R=0
local a_,more,tag="",1,""
if out.fakie then a_,more,tag="Fakie ",1.25,":f"end
for _,t in ipairs(out.tricks or{})do
if t.kind=="flip"then
G.add("flip:"..tostring(t.key)..tag,a_..t.name,t.base*more,1)
elseif t.kind=="ground"then
G.add(tostring(t.key),t.name,t.base,1)
elseif t.kind=="grab"then
G.add("grab:"..tostring(t.key)..tag,a_..t.name,t.base*more,1)
local bx=math.floor(math.max(0,math.min(t.frames or 0,K.GRAB_HOLD_FRAMES_MAX)-6)/K.GRAB_HOLD_EVERY)
local bd=math.floor(math.min(t.tweak or 0,K.TWEAK_FRAMES_MAX)/K.TWEAK_EVERY)
if bx>0 then G.add_points(bx*K.GRAB_HOLD_PAY)end
if bd>0 then G.add_points(bd*K.TWEAK_PAY)end
elseif t.kind=="special"then
G.add("special:"..tostring(t.key),t.name,t.base,2)
G.special_used()
elseif t.kind=="spin"then
R=t.halves or 0
elseif t.kind=="bodyflip"then
G.add("bodyflip:"..(t.front and"f"or"b")..tostring(t.flips)..(t.cork and("c"..t.cork)or"")
..tag,a_..t.name,t.base*more,1+0.5*(t.cork or 0))
elseif t.kind=="roll"then
G.add("roll:"..(t.left and"l"or"r")..tostring(t.rolls)..tag,a_..t.name,t.base*more,1)
end
end
if R>0 then
G.add("spin:"..tostring(R),tostring(R*180),100*R,0.5*R)
end
if(out.air or 0)>=K.BIG_AIR_FRAMES and#c.tricks>0 then G.add_points(K.BIG_AIR_PAY)end
if out.vert then c.links=0 end
if out.perfect and c.sum>0 and(c.perfects or 0)<K.PERFECT_MAX then
c.perfects=(c.perfects or 0)+1
G.add_points(c.sum*K.PERFECT_BONUS)
me.landWord={text=OF.lang.t("PERFECT"),tone="good",age=0}
elseif out.caught then
me.landWord={text=OF.lang.t("SAVED"),tone="warn",age=0}
elseif out.landing=="sketchy"then
me.landWord={text=OF.lang.t("SKETCHY"),tone="warn",age=0}
elseif out.big then
me.landWord={text=OF.lang.t("BIG DROP"),tone="good",age=0}
end
if out.landing=="sketchy"then c.sum=aB+math.floor((c.sum-aB)*K.SKETCHY_KEEP+0.5)end
if#c.tricks>aD then c.ground=0 end
end
function G.board_special_ready(m)
if m==nil or m.playerIndex~=0 then return false end
return(me.special or 0)>=1
end
G.SIDE_DECKS={red="red",blue="blue",green="green",yellow="yellow"}
function G.board_deck(index)
if not aC()then return nil end
return G.SIDE_DECKS[OF.teams.of(index)or""]
end
local ap,ae={},0
local bz={points=0,combo=0,best=0,letters=0,spots={},trick="",seq=0,seal=0}
function G.parse_row_text(text)
local out={points=0,combo=0,best=0,letters=0,spots={},trick="",seq=0,seal=0}
local parts={}
for piece in string.gmatch(text.."|","([^|]*)|")do parts[#parts+1]=piece end
if parts[1]~="2"then
out.points=G.cap_total(tonumber(parts[1]))
return out
end
out.points=G.cap_total(tonumber(parts[2]))
out.combo=math.max(0,math.min(K.COMBO_MAX,tonumber(parts[3])or 0))
out.best=math.max(0,math.min(K.COMBO_MAX,tonumber(parts[4])or 0))
out.letters=tonumber(parts[5])or 0
local list=G.spots()
for id,score in string.gmatch(parts[6]or"","(%w+):(%d+)")do
local n=string.match(id,"^%d+$")and tonumber(id)or nil
if n~=nil and list[n]~=nil then id=list[n].id end
out.spots[id]=math.min(K.COMBO_MAX,tonumber(score)or 0)
end
out.trick=parts[7]or""
out.seq=tonumber(parts[8])or 0
out.seal=tonumber(parts[9])or 0
out.copied=tonumber(parts[10])or 0
return out
end
function G.parse_row(text)
if type(text)~="string"or text==""then return bz end
local aE=ap[text]
if aE~=nil then return aE end
aE=G.parse_row_text(text)
if ae>=64 then ap,ae={},0 end
ap[text],ae=aE,ae+1
return aE
end
function G.row_of(aO)
local row=gPlayerSyncTable[aO]
return G.parse_row(row~=nil and row[K.ROW_KEY]or nil)
end
function G.row_trick(key)
local bT=string.gsub(key or"","[|,]","")
return string.sub(bT,1,24)
end
function G.row_text()
local spots,bf={},{}
for id in pairs(me.spotBest)do bf[#bf+1]=id end
table.sort(bf)
local at={}
for i,s in ipairs(G.spots())do at[s.id]=i end
for _,id in ipairs(bf)do spots[#spots+1]=(at[id]or id)..":"..string.format("%.0f",me.spotBest[id])end
return string.format("2|%.0f|%.0f|%.0f|%.0f|%s|%s|%.0f|%.0f|%.0f",me.points,G.combo_value(),me.best,
me.letters,table.concat(spots,","),G.row_trick(me.lastTrick),me.seq,
me.sealed and(me.sealedFor or 0)or 0,me.copied or 0)
end
function G.adopt_score()
local had=math.floor(tonumber(OF.util.row_score(gPlayerSyncTable[0]))or 0)
if me.scoreSaid~=nil and had>me.scoreSaid then me.points=me.points+(had-me.scoreSaid)end
me.scoreSaid=had
end
function G.write_row(now)
G.adopt_score()
me.dirty=true
if not now and me.writeAge<K.WRITE_EVERY then return false end
local text=G.row_text()
me.dirty=false
me.writeAge=0
if text==me.written then return false end
me.written=text
OF.util.publish_row(0,K.ROW_KEY,text)
OF.util.publish_row(0,"ofScore",G.cap_total(me.points+G.combo_value()))
me.scoreSaid=G.cap_total(me.points+G.combo_value())
return true
end
function G.riders_all()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE_RIDE))do table.insert(list,entry)end
return list
end
function G.riders_dealt()return OF.gamemodes.with_role(K.ROLE_RIDE,true)end
function G.spots()
local L=OF.skatelines
if L==nil or type(L.spots_here)~="function"then return{}end
return L.spots_here()or{}
end
function G.owners()
local out={}
for _,entry in ipairs(G.riders_all())do
local row=G.row_of(entry.localIndex)
local ce=entry.np~=nil and entry.np.globalIndex or entry.localIndex
for id,score in pairs(row.spots)do
local o=out[id]
if score>0 and(o==nil or score>o.score or(score==o.score and ce<o.gi))then
out[id]={localIndex=entry.localIndex,gi=ce,score=score}
end
end
end
return out
end
function G.spots_of(aP,aF)
aF=aF or G.owners()
local n=0
for _,o in pairs(aF)do
if o.localIndex==aP then n=n+1 end
end
return n
end
function G.score_of(aq,bA)
local row=G.row_of(aq)
local r=G.rules()
if r=="best"then return math.max(row.best,row.combo)end
if r=="spots"then return G.spots_of(aq,bA)end
if r=="copy"then
local c=G.copy_state()
return-(c.letters[aq]or 0)
end
return row.points+row.combo
end
function G.side_totals(bB)
local by={}
for _,entry in ipairs(G.riders_all())do
local aQ=OF.teams.of(entry.localIndex)
if aQ~=nil and aQ~=OF.teams.NONE then
by[aQ]=(by[aQ]or 0)+math.max(0,G.score_of(entry.localIndex,bB))
end
end
return by
end
function G.copy_state()
local text=gGlobalSyncTable[K.COPY_KEY]
local out={leader=-1,phase="",trick="",ends=0,letters={},byGi={}}
if type(text)~="string"or text==""then return out end
local parts={}
for piece in string.gmatch(text.."|","([^|]*)|")do parts[#parts+1]=piece end
out.leader=tonumber(parts[2])or-1
out.phase=parts[3]or""
out.trick=parts[4]or""
out.ends=tonumber(parts[5])or 0
for cq,n in string.gmatch(parts[6]or"","(%d+):(%d+)")do
local g,count=tonumber(cq),tonumber(n)
out.byGi[g]=count
local li=OF.util.optional("network_local_index_from_global",nil,g)
if li~=nil then out.letters[li]=count end
end
return out
end
local mode={
boardOwn=true,
key="downhill",
name="Shred Session",
blurb="skate a park on your own board - chain tricks into combos for points",
blurbTeams="sides skate a park - the best combo through a spot owns it for the side",
aims={[K.ROLE_RIDE]="Land combos - most points at the buzzer wins."},
how="Everybody skates the park on a board.\n"
.."Stick up rides, sideways turns; back or X brakes.\n"
.."The camera stays behind; camera steering is a setting.\n"
.."Hold A to crouch and charge, let go to ollie higher.\n"
.."In the air the stick spins; B with a direction flips.\n"
.."B again before you land doubles the flip.\n"
.."Z and a direction grabs it - hold Z, add B to tweak.\n"
.."Hold R near a rail, a ledge or a coping to grind it.\n"
.."R beside a low ledge hops up onto it.\n"
.."R as you land a vert air reverts.\n"
.."Z on the ground is a manual: it links combos.\n"
.."A combo pays points times tricks; land it to bank it.\n"
.."Each new kind of trick in a combo adds one more to it.\n"
.."Collect your own S-H-R-E-D for points and a full meter.\n"
.."Fill the meter, then L with B, Z or R: a special.",
minPlayers=2,
maps={},
room={sweep={"cannons","pickups","enemies","bosses","projectiles","spawners"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
music=SEQ_LEVEL_SLIDE,
defaultLimit=120,
teams="optional",
sidesFrom=2,
boardTitle="Points",
options={
{key="rules",name="Scoring",
help="what the session is played for",
choices={
{key="session",name="Session",help="every banked combo counts - most points wins"},
{key="best",name="Best Combo",help="only your single best combo counts"},
{key="spots",name="Spots",help="the best combo through a spot takes it; most spots wins"},
{key="copy",name="Copy That",help="copy the leader's trick or take a letter - a full word is out"},
}},
{key="letters",name="Letters",
help="five letters over the park: each pays, the word more",
choices={
{key="on",name="on",help="S-H-R-E-D over the lines"},
{key="off",name="off",help="no letters"},
}},
{key="assist",name="Assist",
help="how much the board helps on rails, manuals and landings",
choices={
{key="normal",name="normal",help="the needle drifts; a trick too late waits for the landing"},
{key="easy",name="easy",help="the needle barely drifts, rails catch wider, longer combos"},
{key="hard",name="hard",help="no help: a trick started too late is a bail"},
}},
{key="vehicle",name="Vehicle",
help="what you ride - the board, a wheelchair or a shopping cart",
choices={
{key="board",name="skateboard",help="the board, tricks and all"},
{key="wheelchair",name="wheelchair",help="sit in a wheelchair: the stick rides and brakes it like the board"},
{key="cart",name="shopping cart",help="stand in a shopping cart: the stick rides and brakes it like the board"},
}},
{key="grind",name="Grind",
help="how the board catches a rail",
choices={
{key="device",name="by device",help="pad: hold R near a rail; keyboard and mouse: auto"},
{key="button",name="button",help="hold R (or C-up) near a rail"},
{key="auto",name="auto",help="rails catch by themselves; A beside a ledge hops on"},
}},
{key="steer",name="Steering",
help="what the stick steers by",
choices={
{key="board",name="by the board",
help="up rides, sideways turns, back brakes; camera behind"},
{key="camera",name="by the camera",
help="point the stick where to ride, as on foot"},
}},
{key="push",name="Push",
help="how the board keeps rolling",
choices={
{key="stick",name="stick",help="the rider pushes off as you ride ahead"},
{key="auto",name="auto",help="the board rolls on by itself; pushes add the rest"},
}},
},
}
G.mode=mode
mode.board_event=G.board_event
mode.board_special_ready=G.board_special_ready
mode.board_deck=G.board_deck
function G.board_grind_auto(m)
if m==nil or m.playerIndex~=0 then return false end
local g=K.grind
if g=="device"then return OF.util.asks(OF.input,"device")and OF.input.device()=="mouse"end
return g=="auto"
end
mode.board_grind_auto=G.board_grind_auto
function G.board_push_auto(m)
if m==nil or m.playerIndex~=0 then return false end
return K.push=="auto"
end
mode.board_push_auto=G.board_push_auto
function G.board_steer_board(m)
if m==nil or m.playerIndex~=0 then return false end
return(K.steer or OF.gamemodes.option_now("steer"))~="camera"
end
mode.board_steer_board=G.board_steer_board
function mode.terms()
local r=OF.gamemodes.option_showing and OF.gamemodes.option_showing("downhill","rules")or"session"
if r=="best"then return OF.lang.t("the best single combo")end
if r=="spots"then return OF.lang.t("the most spots owned")end
if r=="copy"then return OF.lang.t("the last one not spelled out")end
return OF.lang.t("most points from landed combos")
end
function mode.setup(players,bp)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE_RIDE)
end
local _=bp
OF.util.publish(K.SEAL_KEY,0)
OF.util.publish(K.COPY_KEY,"")
end
function mode.late_join(aR)
OF.gamemodes.set_role(aR,K.ROLE_RIDE)
return K.ROLE_RIDE
end
function mode.player_done(aS)
if G.rules()~="copy"then return false end
local cf=gNetworkPlayers[aS]
if cf==nil then return false end
return(G.copy_state().byGi[cf.globalIndex]or 0)>=#K.WORD
end
function mode.rejoin_fresh()
me.points,me.best,me.combo,me.special=0,0,nil,0
me.written,me.scoreSaid=nil,0
end
function mode.on_start()
G.forget()
G.sealing=nil
G.copySeqAt,G.copyLeaderSeq=nil,nil
G.copyPeak=nil
K.letterSpots=nil
end
function mode.cleanup()
if OF.boardride~=nil then OF.boardride.vehicle="board"end
local B=OF.boardride
if B~=nil and B.P~=nil and K.assistOn~=nil then
if K.normalDrift~=nil then B.P.BALANCE_DRIFT,B.P.SNAP_RADIUS=K.normalDrift,K.normalSnap end
B.P.PROTECT=true
end
K.assistOn=nil
G.cam_release()
G.forget()
G.sealing=nil
if B~=nil and B.drop_all~=nil then B.drop_all()end
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
if m~=nil and B~=nil and B.riding~=nil and B.riding(m)then
set_mario_action(m,ACT_IDLE,0)
end
for i=1,#K.WORD do OF.gamemodes.hide_token("skLetter"..i)end
OF.util.publish_row(0,K.ROW_KEY,nil)
if OF.util.is_host()then
OF.util.publish(K.SEAL_KEY,0)
OF.util.publish(K.COPY_KEY,"")
end
end
local al=nil
local function a7(m)
if m==nil or m.action==nil then return false end
if(m.health or 0)<0x100 then return false end
if al==nil then
al={[ACT_GROUP_STATIONARY]=true,[ACT_GROUP_MOVING]=true,
[ACT_GROUP_AIRBORNE]=true}
end
return al[m.action&ACT_GROUP_MASK]==true
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 or not G.live()then return end
if not aj()then return end
if OF.boardride.GROUND==nil then return end
if OF.boardride.riding(m)then me.sinceRide=0 return end
me.sinceRide=me.sinceRide+1
if me.sinceRide<K.REMOUNT or not a7(m)then return end
me.sinceRide=0
OF.boardride.mount(m,0)
end
function G.assist()
local B=OF.boardride
if B==nil or B.P==nil then return end
K.grind=OF.gamemodes.option_now("grind")
K.push=OF.gamemodes.option_now("push")
K.steer=OF.gamemodes.option_now("steer")
B.vehicle=OF.gamemodes.option_now("vehicle")or"board"
local a=OF.gamemodes.option_now("assist")
if K.assistOn==a then return end
K.assistOn=a
if K.normalDrift==nil then K.normalDrift,K.normalSnap=B.P.BALANCE_DRIFT,B.P.SNAP_RADIUS end
B.P.BALANCE_DRIFT=a=="easy"and K.normalDrift*0.25 or K.normalDrift
B.P.SNAP_RADIUS=a=="easy"and K.normalSnap*1.5 or K.normalSnap
B.P.PROTECT=a~="hard"
end
function G.link_frames()return K.assistOn=="easy"and K.LINK_EASY or K.LINK_FRAMES end
function G.combo_frame(m)
local B=OF.boardride
local c=me.combo
if c==nil or B==nil then return end
local manual=(B.has(m.actionArg,B.BITS.manual)or B.has(m.actionArg,B.BITS.noseManual))
and not me.manualCapped
if m.action==B.GROUND and not manual then
c.ground=(c.ground or 0)+1
if c.ground>=G.link_frames()then
if#c.tricks>0 then G.bank(1)else me.combo=nil end
return
end
elseif m.action~=B.AIR then
c.ground=0
end
if m.action==B.GROUND and manual and(m.actionTimer or 0)%K.MANUAL_EVERY==0
and math.abs(m.forwardVel or 0)>=K.MANUAL_MIN_SPEED then
G.add_points(K.MANUAL_PAY)
end
for _,s in ipairs(G.spots())do
local dx,dy,dz=m.pos.x-s.x,m.pos.y-s.y,m.pos.z-s.z
local r=(s.r or 600)*K.SPOT_REACH
if dx*dx+dz*dz<=r*r and math.abs(dy)<1200 then c.spots[s.id]=true end
end
end
function G.balance_tick(m)
local B=OF.boardride
if B==nil or m==nil or B.me==nil then return false end
local bC=m.action==B.GRIND
local manual=m.action==B.GROUND and B.me.manual
if not bC and not manual then return false end
local bZ=math.abs(B.me.balance or 0)
if bZ<0.85 then return false end
me.tickAge=(me.tickAge or 0)+1
if me.tickAge%6~=0 then return false end
if OF.skatesfx~=nil then OF.skatesfx.cue("balance",{edge=(bZ-0.85)/0.15})end
return true
end
local function a0(b,x,z)return x>=b[1]and x<=b[3]and z>=b[2]and z<=b[4]end
function G.gap_frame(m)
local B=OF.boardride
local L=OF.skatelines
if B==nil or L==nil or type(L.gaps_here)~="function"then return false end
me.gapFrom=me.gapFrom or{}
local cg=m.action==B.AIR
local bD=false
for _,g in ipairs(L.gaps_here())do
if not cg and m.action~=B.GRIND then
local c=me.combo
if me.gapFrom[g.name]and c~=nil and a0(g.to,m.pos.x,m.pos.z)
and not(c.gapsDone or{})[g.name]then
c.gapsDone=c.gapsDone or{}
c.gapsDone[g.name]=true
G.add("gap:"..g.name,g.name,g.points,1)
if OF.skatesfx~=nil then OF.skatesfx.cue("gap")end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.fill("@ gap",g.name),nil,{quiet=true})
end
bD=true
end
me.gapFrom[g.name]=a0(g.from,m.pos.x,m.pos.z)or nil
end
end
return bD
end
function G.seal_frame(m)
local want=tonumber(gGlobalSyncTable[K.SEAL_KEY])or 0
if want==0 or me.sealed then return false end
local B=OF.boardride or{}
me.sealWait=me.sealWait+1
local bE=m~=nil and(m.action==B.AIR or m.action==B.GRIND)
if bE and me.sealWait<K.SEAL_GRACE then return false end
if me.combo~=nil and#me.combo.tricks>0 then
if bE then G.bank(K.SKETCHY_PAY)else G.bank(1)end
end
me.combo=nil
me.sealed,me.sealedFor=true,want
G.write_row(true)
return true
end
function G.letter_spots()
local b3=gNetworkPlayers[0]
local room=b3~=nil and(tostring(b3.currLevelNum).."/"..tostring(b3.currAreaIndex))or""
if K.letterSpots~=nil and K.letterRoom==room then return K.letterSpots end
local L=OF.skatelines
local out={}
if L~=nil and type(L.letters_here)=="function"then out=L.letters_here()or{}end
K.letterSpots,K.letterRoom=out,room
return out
end
function G.letters_frame(m)
if OF.gamemodes.option_now("letters")=="off"then return false end
local a8=false
for i,p in ipairs(G.letter_spots())do
if not me.lettersGot[i]and i<=#K.WORD then
local dx,dy,dz=m.pos.x-p.x,m.pos.y+60-p.y,m.pos.z-p.z
if dx*dx+dy*dy+dz*dz<K.LETTER_REACH*K.LETTER_REACH then
me.lettersGot[i]=true
me.letters=me.letters+1
me.points=G.cap_total(me.points+K.LETTER_PAY)
me.letterPop={i=i,age=0}
local bg=OF.skatesfx
if bg~=nil then bg.cue("letter",{n=me.letters})end
if me.letters>=#K.WORD then
me.points=G.cap_total(me.points+K.WORD_PAY)
me.special=1
if bg~=nil then bg.cue("word")end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("S-H-R-E-D!"),OF.lang.t("Word complete - special ready"),
{quiet=true})
end
end
a8=true
end
end
end
if a8 then G.write_row(true)end
return a8
end
function mode.update()
if not G.live()or not aj()then
G.cam_release()
return
end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
G.camera_frame(m)
me.writeAge=me.writeAge+1
if me.written==nil then G.write_row(true)end
G.assist()
G.recover_frame()
if me.special>0 and me.combo==nil then me.special=math.max(0,me.special-K.SPECIAL_DRAIN)end
if me.special>=1 and not me.specialRung then
me.specialRung=true
if OF.skatesfx~=nil then OF.skatesfx.cue("special_ready")end
elseif me.special<0.95 then
me.specialRung=false
end
G.balance_tick(m)
if me.lastPaidAge~=nil then me.lastPaidAge=me.lastPaidAge+1 end
if me.combo~=nil then
for _,t in ipairs(me.combo.tricks)do t.age=(t.age or 0)+1 end
end
if me.letterPop~=nil then me.letterPop.age=me.letterPop.age+1 end
if me.landWord~=nil then me.landWord.age=me.landWord.age+1 end
if me.lastLostAge~=nil then me.lastLostAge=me.lastLostAge+1 end
G.seal_frame(m)
if me.sealed then return end
G.combo_frame(m)
G.gap_frame(m)
G.letters_frame(m)
if me.dirty then G.write_row(false)end
end
function mode.scenery()
for i=1,#K.WORD do OF.gamemodes.hide_token("skLetter"..i)end
end
function mode.on_timeout()
local count=math.max(1,OF.gamemodes.round_seed~=nil and OF.gamemodes.round_seed()or 0)
if G.sealing==nil then
G.sealing={at=0,count=count}
OF.util.publish(K.SEAL_KEY,count)
return
end
G.sealing.at=G.sealing.at+1
local ay=0
for _,entry in ipairs(G.riders_all())do
if OF.util.can_play(entry.localIndex)and G.row_of(entry.localIndex).seal~=count then
ay=ay+1
end
end
if ay>0 and G.sealing.at<K.SEAL_FRAMES then return end
G.finish_round()
end
function G.finish_round()
local r=G.rules()
local a1=r=="spots"and G.owners()or nil
if aC()and r~="copy"then
local by=G.side_totals(a1)
local a2,top=OF.teams.leader(by)
if a2==nil then
OF.gamemodes.finish(r=="spots"and(top==1 and"A draw at 1 spot each."or"A draw at @ spots each.")or(top==1 and"A draw at 1 point each."or"A draw at @ points each."),
nil,top or 0)
return
end
OF.gamemodes.finish(OF.teams.result_text(by),OF.gamemodes.team_winner(a2))
return
end
local bq=G.riders_all()
local J,names=OF.gamemodes.best_of(bq,
function(entry)return G.score_of(entry.localIndex,a1)end)
if J==nil or(J<=0 and r~="copy")then
OF.gamemodes.finish("Nobody landed a combo.")
elseif#names>1 then
if r=="spots"then
OF.gamemodes.finish((J==1 and"A draw at 1 spot each."or"A draw at @ spots each."),nil,J)
elseif r=="copy"then
OF.gamemodes.finish("A draw - nobody spelled it out.")
else
OF.gamemodes.finish((J==1 and"A draw at 1 point each."or"A draw at @ points each."),nil,J)
end
elseif r=="spots"then
OF.gamemodes.finish((J==1 and"@ wins with 1 spot."or"@ wins with @ spots."),names[1],names[1],J)
elseif r=="copy"then
OF.gamemodes.finish("@ won Copy That.",names[1],names[1])
else
OF.gamemodes.finish((J==1 and"@ wins with 1 point."or"@ wins with @ points."),names[1],names[1],J)
end
end
local function ag(entry)return entry.np~=nil and entry.np.globalIndex or entry.localIndex end
local function aa(by)
local parts,bh={},{}
for cr in pairs(by)do bh[#bh+1]=cr end
table.sort(bh)
for _,ch in ipairs(bh)do parts[#parts+1]=ch..":"..by[ch]end
return table.concat(parts,",")
end
function G.copy_host(now)
if G.rules()~="copy"then return false end
now=now or math.floor(OF.gamemodes.since_start())
local c=G.copy_state()
local round=tonumber(gGlobalSyncTable.ofGmCount)or 1
local X=G.riders_all()
table.sort(X,function(a,b)return ag(a)<ag(b)end)
local by=c.byGi
local function aG(entry)return(by[ag(entry)]or 0)<#K.WORD end
if#X>(G.copyPeak or 0)then G.copyPeak=#X end
local bi={}
for _,entry in ipairs(G.riders_dealt())do bi[ag(entry)]=true end
local a3=false
for ci in pairs(by)do
if not bi[ci]then by[ci],a3=nil,true end
end
if a3 and(c.phase=="set"or c.phase=="try")and now<c.ends then
OF.util.publish(K.COPY_KEY,string.format("%.0f|%.0f|%s|%s|%.0f|%s",round,c.leader,c.phase,c.trick,
c.ends,aa(by)))
end
if c.phase=="set"and now<c.ends then
for _,entry in ipairs(X)do
if ag(entry)==c.leader then
local row=G.row_of(entry.localIndex)
if row.trick~=""and row.seq>(G.copyLeaderSeq or-1)then
G.copySeqAt={}
for _,e in ipairs(X)do G.copySeqAt[ag(e)]=G.row_of(e.localIndex).seq end
OF.util.publish(K.COPY_KEY,string.format("%.0f|%.0f|try|%s|%.0f|%s",round,c.leader,
row.trick,now+K.COPY_TRY_SECONDS,aa(by)))
return true
end
end
end
return false
end
if c.phase=="try"and now<c.ends then return false end
if c.phase=="try"then
for _,entry in ipairs(X)do
local gi=ag(entry)
if gi~=c.leader and aG(entry)then
local row=G.row_of(entry.localIndex)
local bU=G.copySeqAt==nil or G.copySeqAt[gi]~=nil
if row.copied~=c.ends and bU then by[gi]=(by[gi]or 0)+1 end
end
end
elseif c.phase=="set"then
if c.leader>=0 then by[c.leader]=(by[c.leader]or 0)+1 end
end
local av={}
for _,entry in ipairs(X)do if aG(entry)then av[#av+1]=entry end end
if#av<=1 and(#X>1 or(G.copyPeak or 0)>1)then
OF.util.publish(K.COPY_KEY,string.format("%.0f|-1|over||%.0f|%s",round,now,aa(by)))
G.finish_round()
return true
end
local ah=av[1]
for i,entry in ipairs(av)do
if ag(entry)==c.leader then ah=av[(i%#av)+1]end
end
if ah==nil then return false end
G.copyLeaderSeq=G.row_of(ah.localIndex).seq
OF.util.publish(K.COPY_KEY,string.format("%.0f|%.0f|set||%.0f|%s",round,ag(ah),
now+K.COPY_SET_SECONDS,aa(by)))
return true
end
function mode.host_update()
if not G.live()then return end
if G.sealing==nil then G.copy_host()end
end
function mode.board()
local rows={}
local r=G.rules()
local bF=r=="spots"and G.owners()or nil
for _,entry in ipairs(G.riders_all())do
local value=G.score_of(entry.localIndex,bF)
local bV=G.standing_text(r,value)
table.insert(rows,{localIndex=entry.localIndex,name=entry.np.name,right=bV,value=value,
score=value})
end
table.sort(rows,function(a,b)
if a.value~=b.value then return a.value>b.value end
return a.localIndex<b.localIndex
end)
return rows
end
function G.standing_text(rule,value)
if rule=="spots"then return OF.lang.fill("@ spots",tostring(value))end
if rule=="copy"then
local n=-value
return n>0 and table.concat(K.WORD,"",1,math.min(n,#K.WORD))or"-"
end
return OF.lang.fill("@ points",tostring(value))
end
function mode.standing(aT)
local r=G.rules()
local bG=r=="spots"and G.owners()or nil
return G.standing_text(r,G.score_of(aT,bG))
end
local O={}
function mode.cluster()
local rows=mode.board()
if#rows==0 or not OF.util.asks(OF.hud,"ordinal")then return nil end
local mine=nil
for index,row in ipairs(rows)do
if row.localIndex==0 then mine=index end
end
local function plate(row,label)
return{label=label or OF.util.display_name(row.name or""),
score=math.max(0,row.value or 0),localIndex=row.localIndex}
end
local you=mine or 1
O.you=plate(rows[you],OF.hud.ordinal(you))
local other=rows[you==1 and 2 or 1]
O.leader=other~=nil and plate(other)or nil
O.leaderIndex=nil
if rows[2]==nil or(rows[1].value or 0)>(rows[2].value or 0)then
O.leaderIndex=rows[1].localIndex
end
O.target,O.left,O.right=nil,nil,nil
return O
end
function mode.controls_lines()
return{
G.board_steer_board(gMarioStates[0])and OF.lang.t("Stick - up rides, left/right turn the board; back or X - brake")
or OF.lang.t("Stick - ride where it points; X - brake"),
OF.lang.t("Hold A - charge, let go: ollie"),
OF.lang.t("B + a direction - flip, again: double"),
OF.lang.t("Z - air grab, ground manual"),
OF.lang.t("In the air: stick sideways spins, up or down flips"),
OF.lang.t("R - grind, hop a ledge, revert, aim in the air"),
OF.lang.t("L with B, Z or R - special (full meter)"),
OF.lang.t("C-Left / C-Right - camera; C-Down - Shred cam or yours"),
}
end
G.CAM={
back=900,backSpeed=3.0,backAir=200,up=260,upSpeed=1.0,
look=130,ahead=1.4,
followGround=0.05,followAir=0.012,followGrind=0.08,followFrom=8,
ease=0.35,easeY=0.25,easeYAir=0.08,toLand=0.35,
orbit=0x2C0,settleAfter=45,settle=0.92,wall=40,floorClear=60,
snapFar=1900,lagMost=300,over=480,
steerDead=24,steerFree=0x0C00,steerHold=0x2000,
followBoard=0.16,
goalEase=0.2,turnMost=0x600,
}
G.cam={on=nil,held=false,yaw=nil,orbit=0,idle=0,eye=nil,aim=nil,lent=false}
G.CAM_HOLDER="downhill"
G.CAM_KEY="ofShredCam"
function G.cam_wanted()
local b4=G.cam
if b4.on==nil then
local v=OF.util.asks(OF.util,"stored_integer")and OF.util.stored_integer(G.CAM_KEY,0)or 0
b4.on=v~=2
end
return b4.on
end
function G.cam_allowed(m)
if m==nil or m.area==nil or m.area.camera==nil then return false end
if gLakituState==nil or gLakituState.pos==nil then return false end
if OF.util.optional("get_first_person_enabled",false)==true then return false end
if OF.util.optional("is_transition_playing",false)==true then return false end
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then return false end
local C=OF.camera
if C~=nil and(C.on or(C.lent~=nil))then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then return false end
return G.in_park()
end
function G.cam_release()
local aU=G.cam
if aU.lent then
aU.lent=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(G.CAM_HOLDER)end
end
if not aU.held then return false end
aU.held=false
aU.eye,aU.aim,aU.yaw,aU.orbit,aU.goalYaw=nil,nil,nil,0,nil
local s=gLakituState
if s~=nil then
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0.3,0.3,0.8,0.3
end
local m=gMarioStates[0]
if m~=nil and m.area~=nil and m.area.camera~=nil then
OF.util.optional("soft_reset_camera",nil,m.area.camera)
end
OF.util.optional("skip_camera_interpolation",nil)
return true
end
function G.cam_toggle()
local bH=G.cam
bH.on=not G.cam_wanted()
if OF.util.asks(OF.util,"store_integer")then OF.util.store_integer(G.CAM_KEY,bH.on and 1 or 2)end
if not bH.on then G.cam_release()end
me.landWord={text=OF.lang.t(bH.on and"SHRED CAM"or"YOUR CAMERA"),tone="good",age=0}
return bH.on
end
function G.cam_goal_yaw(m)
local B=OF.boardride
local C=G.CAM
local v=math.abs(m.forwardVel or 0)
if m.action==B.GRIND then return B.me.travel,C.followGrind end
if m.action==B.AIR then
if B.me.vert then return nil,0 end
return B.me.travel,C.followAir
end
if G.board_steer_board(m)and m.action==B.GROUND then
return m.faceAngle.y,C.followBoard
end
if m.action==B.GROUND and v>C.followFrom then
local share=math.min(1,(v-C.followFrom)/40)
return m.faceAngle.y,C.followGround*share*G.cam_steer_share(m)
end
return nil,0
end
function G.cam_steer_share(m)
local C=G.CAM
local c=m~=nil and m.playerIndex==0 and m.controller or nil
if c==nil then return 1 end
local x,y=c.stickX or 0,c.stickY or 0
if x*x+y*y<C.steerDead*C.steerDead then return 1 end
local off=math.abs(OF.boardride.wrap(atan2s(y,x)))
if off<=C.steerFree then return 1 end
if off>=C.steerHold then return 0 end
return(C.steerHold-off)/(C.steerHold-C.steerFree)
end
function G.cam_follow(st,bI,k)
local aV=OF.boardride.wrap
local C=G.CAM
if bI==nil or k<=0 then
st.goalYaw=nil
return st.yaw
end
if st.goalYaw==nil then st.goalYaw=st.yaw end
st.goalYaw=aV(st.goalYaw+math.floor(aV(bI-st.goalYaw)*C.goalEase))
local step=math.floor(aV(st.goalYaw-st.yaw)*k)
step=math.max(-C.turnMost,math.min(C.turnMost,step))
return aV(st.yaw+step)
end
function G.cam_input(m)
if OF.util.menu_has_screen()then return 0 end
local c=m.controller
if c==nil then return 0 end
local sx=OF.util.asks(OF.camfeel,"sign_x")and OF.camfeel.sign_x()or 1
local x=c.extStickX or 0
if math.abs(x)>24 and not(OF.util.asks(OF.input,"arrows_are_keys")and OF.input.arrows_are_keys(m))then
return-x/64*sx
end
local d=c.buttonDown or 0
local turn=0
if(d&L_CBUTTONS)~=0 then turn=turn+1 end
if(d&R_CBUTTONS)~=0 then turn=turn-1 end
return turn*sx
end
local function aH(ax,x,y,z,k,ky)
ax.x=ax.x+(x-ax.x)*k
ax.y=ax.y+(y-ax.y)*(ky or k)
ax.z=ax.z+(z-ax.z)*k
end
function G.cam_clear(x0,y0,z0,x1,y1,z1,cj)
if OF.util.binding("collision_find_surface_on_ray")==nil then return x1,y1,z1,1 end
local dx,dy,dz=x1-x0,y1-y0,z1-z0
local full=math.sqrt(dx*dx+dy*dy+dz*dz)
if full<1 then return x1,y1,z1,1 end
local aW=collision_find_surface_on_ray(x0,y0,z0,dx,dy,dz)
if aW==nil or aW.surface==nil or aW.hitPos==nil then return x1,y1,z1,1 end
local h=aW.hitPos
local d=math.sqrt((h.x-x0)^2+(h.y-y0)^2+(h.z-z0)^2)
local keep=math.max(0,math.min(1,(d-cj)/full))
return x0+dx*keep,y0+dy*keep,z0+dz*keep,keep
end
G.BIG_AIR_FROM,G.BIG_AIR_SWING,G.BIG_AIR_BACK,G.BIG_AIR_DROP,G.BIG_AIR_EASE=18,0x2800,380,160,0.09
function G.big_air_step(aI,m,ck)
local B=OF.boardride
local want=(ck and B~=nil and B.me~=nil and(B.me.airFrames or 0)>=G.BIG_AIR_FROM)and 1 or 0
aI.bigAir=(aI.bigAir or 0)+(want-(aI.bigAir or 0))*G.BIG_AIR_EASE
if aI.bigAir<0.002 then aI.bigAir=0 end
if want==1 and aI.bigSide==nil then
aI.bigSide=((m.angleVel~=nil and(m.angleVel.y or 0)<0)and-1 or 1)
elseif want==0 and aI.bigAir==0 then
aI.bigSide=nil
end
return aI.bigAir,aI.bigSide or 1
end
function G.camera_frame(m)
local P=G.cam
local C=G.CAM
local B=OF.boardride
if m==nil or B==nil or B.me==nil then return false end
local c=m.controller
if c~=nil and not OF.util.menu_has_screen()and((c.buttonPressed or 0)&D_CBUTTONS)~=0 then
G.cam_toggle()
end
if not G.cam_wanted()or not G.cam_allowed(m)then
G.cam_release()
return false
end
if not P.lent and OF.util.asks(OF.util,"lend_free_cam")then
OF.util.lend_free_cam(G.CAM_HOLDER)
P.lent=true
end
local aX=B.wrap
local v=math.abs(m.forwardVel or 0)
local a4=m.action==B.AIR
if P.yaw==nil then
P.yaw=aX((m.area.camera.yaw or 0)+0x8000)
local bJ=G.cam_goal_yaw(m)
if bJ~=nil then P.yaw=bJ end
end
local b5,k=G.cam_goal_yaw(m)
P.yaw=G.cam_follow(P,b5,k)
local turn=G.cam_input(m)
if turn~=0 then
P.orbit=aX(P.orbit+math.floor(turn*C.orbit))
P.idle=0
else
P.idle=P.idle+1
if P.idle>C.settleAfter and v>C.followFrom*1.5 then
P.orbit=math.floor(aX(P.orbit)*C.settle)
end
end
local big,br=G.big_air_step(P,m,a4)
local yaw=aX(P.yaw+P.orbit+math.floor(big*br*G.BIG_AIR_SWING))
local cl,sz=math.sin(yaw*math.pi/0x8000),math.cos(yaw*math.pi/0x8000)
local bj=C.ahead*v
local fy=m.pos.y+C.look
if a4 and B.me.landAt~=nil then
fy=m.pos.y+(B.me.landAt.y-m.pos.y)*C.toLand+C.look
end
local hx,hz=m.pos.x,m.pos.z
local fx,_,fz=G.cam_clear(hx,fy,hz,hx+cl*bj,fy,hz+sz*bj,20)
local az=C.back+C.backSpeed*v
if a4 then az=az+math.min(C.backAir,(B.me.airFrames or 0)*8)end
az=az+big*G.BIG_AIR_BACK
local bk,bl=fx-cl*az,fz-sz*az
local bn=fy+C.up+C.upSpeed*v-big*G.BIG_AIR_DROP
local ex,ey,ez,kept=G.cam_clear(hx,fy,hz,bk,bn,bl,C.wall)
if kept<0.5 then
local ox,oy,oz,a9=G.cam_clear(hx,fy,hz,bk,bn+C.over,bl,C.wall)
if a9>kept+0.2 then
ex,ey,ez=ox,oy,oz
else
local b6=(0.5-kept)*2*C.over
local _,ly=G.cam_clear(ex,ey,ez,ex,ey+b6,ez,C.wall)
ey=ly
end
end
local bK=P.eye==nil
or((P.eye.x-ex)^2+(P.eye.y-ey)^2+(P.eye.z-ez)^2)>C.snapFar*C.snapFar
if bK then
P.eye={x=ex,y=ey,z=ez}
P.aim={x=fx,y=fy,z=fz}
else
aH(P.eye,ex,ey,ez,C.ease,a4 and C.easeYAir or C.easeY)
aH(P.aim,fx,fy,fz,C.ease*1.4,a4 and C.easeYAir or C.easeY)
P.eye.y=math.max(ey-C.lagMost,math.min(ey+C.lagMost,P.eye.y))
P.aim.y=math.max(fy-C.lagMost,math.min(fy+C.lagMost,P.aim.y))
end
local aJ=find_floor_height(P.eye.x,P.eye.y+100,P.eye.z)
if aJ>-10000 and P.eye.y<aJ+C.floorClear then P.eye.y=aJ+C.floorClear end
G.cam_drive(m,P.eye,P.aim,bK)
return true
end
function G.cam_drive(m,p,f,b7)
local s=gLakituState
s.pos.x,s.pos.y,s.pos.z=p.x,p.y,p.z
s.curPos.x,s.curPos.y,s.curPos.z=p.x,p.y,p.z
s.goalPos.x,s.goalPos.y,s.goalPos.z=p.x,p.y,p.z
s.focus.x,s.focus.y,s.focus.z=f.x,f.y,f.z
s.curFocus.x,s.curFocus.y,s.curFocus.z=f.x,f.y,f.z
s.goalFocus.x,s.goalFocus.y,s.goalFocus.z=f.x,f.y,f.z
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
local back=OF.boardride.atan2s(p.z-f.z,p.x-f.x)
s.yaw=back
local c=m.area.camera
c.pos.x,c.pos.y,c.pos.z=p.x,p.y,p.z
c.focus.x,c.focus.y,c.focus.z=f.x,f.y,f.z
c.yaw=back
G.cam.held=true
if b7 then OF.util.optional("skip_camera_interpolation",nil)end
end
local function ba(text,ct,y,scale,r,g,b,a)
local w=OF.util.text_size(text,scale)
OF.util.text(text,ct-w/2,y,scale,r,g,b,a or 255)
return w
end
G.LAND_RING=6
G.RING_RADIUS=46
function G.draw_landing_ring(m)
local B=OF.boardride
if m==nil or B==nil or B.me==nil or m.action~=B.AIR then return 0 end
if K.assistOn=="hard"then return 0 end
local a5,at=B.me.ttl,B.me.landAt
if a5==nil or at==nil or a5>G.LAND_RING then return 0 end
local aA=a5<=B.P.PERFECT_WINDOW
local r,g,b=OF.hud.colour(aA and"gold"or OF.hud.C.ink)
local bL=G.RING_RADIUS*(1+0.12*a5)
local bW=aA and 255 or 110+20*(G.LAND_RING-a5)
local aK=G.ringSpot or{}
G.ringSpot=aK
aK.x,aK.y,aK.z=at.x,at.y+3,at.z
return OF.util.world_ring(aK,bL,24,aA and 3 or 2,r,g,b,bW,"edge")
end
function G.draw_charge_bar(m)
local B=OF.boardride
if B==nil or B.me==nil or not B.me.charging then return false end
if m==nil or m.action~=B.GROUND or(B.me.charge or 0)<=B.P.CHARGE_DEAD then return false end
local w,h=120,8
local x=djui_hud_get_screen_width()*0.5-w*0.5
local y=djui_hud_get_screen_height()*0.86
if OF.util.asks(OF.hud,"labelled_bar")then
OF.hud.labelled_bar(x,y,w,B.charge_share(),"target",OF.lang.t("Charge"),{h=h})
return true
end
OF.util.round_plate(x-5,y-5,w+10,h+10)
OF.util.meter(x,y,w,h,B.charge_share(),OF.util.gold(),{r=40,g=40,b=40})
return true
end
function G.fmt(n)
local s=string.format("%.0f",math.floor((n or 0)+0.5))
local b_=string.sub(s,1,1)=="-"
if b_ then s=string.sub(s,2)end
local out=s
for _=1,8 do
local k
out,k=string.gsub(out,"^(%d+)(%d%d%d)","%1,%2")
if k==0 then break end
end
return(b_ and"-"or"")..out
end
function G.draw_balance(m,cu,top)
local B=OF.boardride
if B==nil or m==nil then return false end
local bM=m.action==B.GRIND
local manual=m.action==B.GROUND and B.me.manual
if not bM and not manual then return false end
local H=OF.hud
local w,h=180,6
local x,y=cu-w*0.5,top-26
H.plate(x-8,y-8,w+16,h+16,{alpha=0.9})
H.rect(x,y,w,h,H.C.shade,220)
H.rect(x+w*0.38,y,w*0.24,h,"good",120)
local b0=math.max(-1,math.min(1,B.me.balance or 0))
local nx=x+w*0.5+b0*w*0.5
local bN=math.abs(b0)>0.7
H.rect(nx-2,y-6,4,h+12,bN and"bad"or"target",255)
H.rect(nx-1,y-6,2,1,H.C.edge,160)
return true
end
G.PLATE={w=460,h=64,rise=6,slide=4,bankFrames=40,bailFrames=30}
function G.draw_combo()
local H=OF.hud
if H==nil or H.plate==nil then return false end
local b8=G.PLATE
local sw,sh=H.screen()
local cx=sw*0.5
local c=me.combo
local open=c~=nil and#c.tricks>0
local am=not open and me.lastPaidAge~=nil and me.lastPaidAge<b8.bankFrames and(me.lastPaid or 0)>0
local ao=not open and not am and me.lastLostAge~=nil and me.lastLostAge<b8.bailFrames
me.plateAge=open and(me.plateAge or 0)+1 or 0
local k=1
if open then k=H.ease.out_cubic(math.min(1,me.plateAge/b8.rise))end
local w,h=b8.w,b8.h
local x=cx-w*0.5
local ak=sw-H.MARGIN
local y=sh-214+(1-k)*14
if OF.util.roundMeterCorner and OF.util.asks(OF.util,"round_meter_box")then
local mx,my=OF.util.round_meter_box(sw,sh)
if type(mx)=="number"and type(my)=="number"and y+h>my then
ak=math.min(ak,mx-12)
end
end
if OF.util.asks(OF.gamemodes,"side_board_right")then
local aY=OF.gamemodes.side_board_right()
if type(aY)=="number"and x<aY+12 then
x=aY+12
end
end
if x+w>ak then w=math.max(300,ak-x)end
local bX=ao and math.floor(math.sin(me.lastLostAge*2.6)*math.max(0,6-me.lastLostAge))or 0
x=x+bX
local T=1
if am then T=1-math.max(0,me.lastPaidAge-24)/(b8.bankFrames-24)end
if ao then T=1-math.max(0,me.lastLostAge-10)/(b8.bailFrames-10)end
if not open and not am and not ao then T=0.72 end
T=T*k
local bO=am and"good"or(ao and"bad"or nil)
H.plate(x,y,w,h,{alpha=T,lit=open,tint=bO,strip=open and"target"or bO})
local aw=math.floor(255*T)
local lx=x+18
if open then
local cm=G.fmt(c.sum)
local b9=c.mult%1==0 and string.format("%.0f",c.mult)or string.format("%.1f",c.mult)
local cn=H.outlined(cm,lx,y+8,"title","ink",aw,"left")
H.outlined("x "..b9,lx+(cn or 0)+16,y+8,"title","target",aw,"left")
elseif am then
local ca=math.min(1,me.lastPaidAge/18)*22
H.outlined("+"..G.fmt(me.lastPaid),lx,y+8-ca,"title","good",aw,"left")
elseif ao then
H.outlined(OF.lang.t("BAIL"),lx,y+8,"title","bad",aw,"left")
end
local ad=w-36-5*30
if not open and not am and not ao then
local bP=OF.lang.t("Land tricks to start a combo")
local tw=H.measure(bP,"body")or 0
H.text(bP,lx,y+14,"body","mute",aw,"left",tw>ad and ad/tw or nil)
end
local sy=y+h-20
H.rect(lx,sy,ad,4,H.C.shade,200*T)
if open then
local left=1-math.min(1,(c.ground or 0)/G.link_frames())
H.rect(lx,sy,ad*left,4,left<0.35 and"warn"or"ink",230*T)
end
if me.landWord~=nil and me.landWord.age<30 then
local wa=math.floor(aw*(1-me.landWord.age/30))
H.outlined(me.landWord.text,lx+ad,sy-18,"body",me.landWord.tone,wa,"right")
end
local full=(me.special or 0)>=1
local co=y+h-9
H.rect(lx,co,ad,3,H.C.shade,200*T)
local bQ=full and(0.75+0.25*math.sin((me.breath or 0)*0.15))or 1
me.breath=(me.breath or 0)+1
H.rect(lx,co,ad*math.min(1,me.special or 0),3,full and"target"or"accent",
255*T*bQ)
if full then
local gx=lx+ad-92
local gw=H.glyph("L",gx,sy-22,18,aw)or 18
H.text(OF.lang.t("Special"),gx+gw+6,sy-20,"body","target",aw,"left")
end
G.draw_letter_tiles(x+w-18-5*30+6,y+10,T)
if open then G.draw_trick_row(c,cx,y-30,T)end
G.draw_balance(gMarioStates[0],cx,open and y-30 or y)
return true
end
function G.draw_trick_row(c,cv,y,aZ)
local H=OF.hud
local from=math.max(1,#c.tricks-3)
local names,aL,total={},{},0
local bR=22
for i=from,#c.tricks do
local t=c.tricks[i]
local word=t.name or""
names[#names+1]={word=word,newest=i==#c.tricks,age=t.age or 99}
local cp=H.measure(word,"heading")or 60
aL[#aL+1]=cp
total=total+cp
end
total=total+bR*(#names-1)
local x=cv-total*0.5
if from>1 then H.outlined("...",x-30,y,"heading","mute",math.floor(200*aZ),"left")end
for i,n in ipairs(names)do
local a=math.floor((n.newest and 255 or 155)*aZ)
local dx=0
if n.newest and n.age<G.PLATE.slide then dx=(G.PLATE.slide-n.age)*10 end
H.outlined(n.word,x+dx,y,"heading",n.newest and"ink"or"ink2",a,"left")
x=x+aL[i]
if i<#names then
H.text("+",x+bR*0.5,y+2,"body","mute",math.floor(180*aZ),"center")
x=x+bR
end
end
end
function G.draw_letter_tiles(x,y,bo)
local H=OF.hud
if OF.gamemodes.option_now("letters")=="off"then return false end
for i=1,#K.WORD do
local got=me.lettersGot[i]==true
local tx=x+(i-1)*30
local a6=0
if me.letterPop~=nil and me.letterPop.i==i and me.letterPop.age<12 then
a6=math.sin(me.letterPop.age/12*math.pi)*4
end
H.plate(tx-a6,y-a6,26+a6*2,30+a6*2,
{alpha=bo,lit=got,tint=got and"target"or nil})
H.text_in(K.WORD[i],tx,y,26,30,"heading",got and"target"or"mute",
math.floor((got and 255 or 150)*bo))
end
return true
end
local ab,ai={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.draw_world_letters()
if OF.gamemodes.option_now("letters")=="off"then return false end
local H=OF.hud
local m=gMarioStates[0]
if m==nil or H==nil then return false end
local aN=nil
for i=1,#K.WORD do if not me.lettersGot[i]then aN=i break end end
me.letterSpin=(me.letterSpin or 0)+1
local drawn=0
for i,p in ipairs(G.letter_spots())do
if i<=#K.WORD and not me.lettersGot[i]then
local dx,dy,dz=p.x-m.pos.x,p.y-m.pos.y,p.z-m.pos.z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d<7000 then
ab.x,ab.y=p.x,p.y+math.sin((me.letterSpin+i*17)*0.08)*14
ab.z=p.z
if OF.util.world_screen(ab,ai)then
local bS=math.max(0.6,math.min(2.2,1400/math.max(300,d)))
local cb=d<5000 and 1 or(1-(d-5000)/2000)
local cc=i==aN and"target"or"ink"
H.outlined(K.WORD[i],ai.x,ai.y-20*bS,"display",cc,
math.floor(255*cb),"center",bS)
drawn=drawn+1
end
end
end
end
return drawn>0
end
function G.trick_name(key)
local B=OF.boardride or{}
local kind,id=string.match(key or"","^(%a+):(.+)$")
local function find(list)
for _,row in pairs(list or{})do if row.key==id then return row.name end end
return nil
end
if kind=="flip"then return find(B.FLIPS)or id end
if kind=="grab"then return find(B.GRABS)or id end
if kind=="grind"then return find(B.GRINDS)or id end
if kind=="special"then return find(B.SPECIALS)or id end
if kind=="spin"then return tostring((tonumber(id)or 0)*180)end
if key=="manual"then return"Manual"end
if key=="nosemanual"then return"Nose Manual"end
return key or""
end
function G.draw_copy()
if G.rules()~="copy"then return false end
local c=G.copy_state()
if c.phase~="set"and c.phase~="try"then return false end
local cw,cy=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local left=math.max(0,c.ends-math.floor(OF.gamemodes.since_start()))
local cd=gNetworkPlayers[0]~=nil and gNetworkPlayers[0].globalIndex or 0
local text
if c.phase=="set"then
text=c.leader==cd and OF.lang.fill("Set a trick: @ s",tostring(left))
or OF.lang.fill("The leader sets a trick: @ s",tostring(left))
else
text=OF.lang.fill("Copy it: @",G.trick_name(c.trick)).."  "..tostring(left).." s"
end
ba(text,cw*0.5,cy*0.16,1.0,255,235,140)
return true
end
function mode.hud()
if not G.live()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
local m=gMarioStates[0]
G.draw_charge_bar(m)
if aj()then
OF.util.legend(mode.controls_lines())
G.draw_landing_ring(m)
G.draw_world_letters()
G.draw_combo()
G.draw_copy()
end
end
OF.gamemodes.hook(mode,HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 or not G.live()or not aj()then return end
local B=OF.boardride
if B==nil or B.recover==nil or B.GROUND==nil then return end
B.recover(m,B.wet(m)and"water"or"fell")
if(m.health or 0)<0x880 then m.health=0x880 end
return false
end)
function G.look_line()
if not G.live()then return nil end
return string.format("skate: row %s, combo %.0f (%.0f tricks), special %.2f, sealed %s",
tostring(gPlayerSyncTable[0][K.ROW_KEY]),G.combo_value(),
me.combo~=nil and#me.combo.tricks or 0,me.special or 0,tostring(me.sealed))
end
mode.contract={
syncKeys={"ofM_SkCopy","ofM_SkSeal"},
late="play",
leaves=function(_,_)end,
death="none",
endStats={},
controls={
{button="Stick",text="ride and turn"},
{button="A",text="hold to charge, let go to ollie"},
{button="B",text="flip"},
{button="Z",text="grab in the air, manual on the ground"},
{button="R",text="grind"},
},
rules="Skate the park and chain tricks into combos: a combo pays its points times its tricks once "
.."you land it. The most points when the clock runs out wins.",
}
OF.gamemodes.register(mode)
G.K=K
