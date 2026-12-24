OF=OF or{}
OF.molepatch=OF.molepatch or{}
local MP=OF.molepatch
local K={}
MP.K=K
K.NO_CALLS={}
K.KEY="molepatch"
K.ROLE="whacking"
K.PLAN="ofM_MpPlan"
K.CALL="ofM_MpCall"
K.GOT="ofM_MpGot"
K.TO="ofM_MpTo"
K.HIT="ofMpHit"
K.AT="ofM_MpAt"
local a6={"ofM_MpLives"}
local aZ="ofM_MpLives"
K.LIVES_KEY=aZ
MP.syncKeys=a6
K.ROUND_KEYS={"ofM_MpAt","ofM_MpPlan","ofM_MpCall","ofM_MpGot","ofM_MpTo","ofM_MpLives"}
K.ROLE_HAMMER,K.ROLE_MOLE,K.ROLE_OUT="hammer","mole","out"
K.MOLE="ofMpMole"
K.POP_EVERY,K.POP_AT,K.POP_STAY=90,60,18
K.MOLE_LIVES=3
K.CURSOR_STEP=50
K.PLAYER_ID=100000
K.MAPS={"the_plate","bowser1","bowser2","bowser3","desert_cage"}
K.SPACING,K.SPACING_LEAST=430,300
K.FEWEST,K.MOST=16,37
K.PER_PLAYER=2.0
K.RING_OUT,K.EDGE_KEEP=380,140
K.LEAD=75
K.RAMP=90*30
K.UP_START,K.UP_END=48,24
K.RISE,K.SINK=8,10
K.HITTABLE=5
K.COOL=20
K.GRACE=5
K.GOLD_UP,K.GOLD_WARN=20,24
K.HELMET_UP,K.BOMB_UP=1.7,1.3
K.MOST_UP=14
K.FINALE=20
K.NORMAL,K.GOLD,K.HELMET,K.BOMB=1,2,3,4
K.PTS_HIT,K.PTS_POUND=1,2
K.PTS_GOLD=5
K.PTS_HELMET,K.PTS_HELMET_POUND=3,4
K.PTS_BOMB=-3
K.PUNCH_OUT,K.PUNCH_REACH=70,150
K.POUND_REACH=150
K.STOMP_REACH,K.STOMP_LOW,K.STOMP_HIGH=125,45,240
K.STOMP_BOUNCE=42
K.HEIGHT=260
K.HOST_SLACK=700
K.RECLAIM=8
K.MOLE_SCALE,K.GOLD_SCALE=1.4,1.7
K.MOLE_UP_Y=0
K.MOLE_DOWN_Y=-150*1.4
K.HELMET_SCALE=0.55*1.4
K.HELMET_LIFT=95*1.4
K.COIN_RING,K.COIN_LIFT=90,70
K.BOMB_LAUNCH_UP,K.BOMB_LAUNCH_BACK=62,38
K.POPUP=45
K.CALLS_KEPT=14
K.DEFAULT_TARGET=60
local aK="monty_mole_seg5_anims_05007248"
local aL="bobomb_seg8_anims_0802396C"
local a_,a0,a1,a2=1,3,0,4
local aq="0123456789abcdefghijklmnopqrstuvwxyz"
local S={
planFor=nil,plan=nil,
origin=nil,
holes={},
moles={},
claims=0,claimedAt={},
callsFor=nil,calls={},
seenCall={},
popups={},
finaleSaid=false,
goldSaid={},
launched={},
hostSeen={},
hostTaken={},
hostDents={},
hostCalls={},
hostNoField=false,
}
MP.S=S
local function ak()
return OF.util.optional("get_global_timer",0)or 0
end
function MP.frames()
return math.floor((OF.gamemodes.since_start()or 0)*30)
end
function MP.origin()
local text=gGlobalSyncTable[K.AT]
if type(text)~="string"then return nil end
if S.origin~=nil and S.originFor==text then return S.origin end
local x,y,z,bG,bl,level,area=string.match(text,
"^(%-?%d+) (%-?%d+) (%-?%d+) (%d+) (%d+) (%-?%d+) (%-?%d+)$")
if x==nil then return nil end
S.origin={x=tonumber(x),y=tonumber(y),z=tonumber(z),reach=tonumber(bG),
spacing=tonumber(bl),level=tonumber(level),area=tonumber(area)}
S.originFor=text
return S.origin
end
function MP.hole_count(players)
local n=math.ceil((players or 1)*K.PER_PLAYER)
return math.max(K.FEWEST,math.min(K.MOST,n))
end
function MP.rings_for(bH)
local aM,aA=0,1
while aA<(bH or 1)do
aM=aM+1
aA=aA+6*aM
end
return aM
end
function MP.spacing_for(bb,bI)
if bb<=0 then return K.SPACING end
local room=(bI or 0)-K.EDGE_KEEP-K.RING_OUT
return math.floor(math.max(K.SPACING_LEAST,math.min(K.SPACING,room/bb)))
end
function MP.measure(bJ)
local kit=OF.mgkit
if kit==nil or kit.place_here(K.MAPS)==nil then return false end
local at=kit.arena_measure()
if at==nil or at.reach<=0 then return false end
local b6=gNetworkPlayers[0]
local bn=MP.spacing_for(MP.rings_for(bJ),at.reach)
OF.util.publish(K.AT,string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f",at.x,at.y,at.z,at.reach,
bn,b6.currLevelNum,b6.currAreaIndex))
return true
end
function MP.ring_radius()
local o=MP.origin()
local plan=MP.plan()
if o==nil then return nil end
local bK=plan~=nil and plan.holes or K.FEWEST
local r=MP.rings_for(bK)*(o.spacing or K.SPACING)+K.RING_OUT
return math.min(r,math.max((o.reach or r)-K.EDGE_KEEP,K.SPACING_LEAST))
end
function MP.hole_offset(k,total)
if k<=1 then return 0,0 end
local n=k-1
local N=1
local before=1
while n>6*N do
n=n-6*N
before=before+6*N
N=N+1
end
local aB=total~=nil and math.min(6*N,total-before)or 6*N
if aB>0 and aB<6*N then
n=math.floor((n-1)*6*N/aB+0.5)%(6*N)+1
end
local bq=math.floor((n-1)/N)
local step=(n-1)%N
local b7=bq*math.pi/3
local b8=(bq+1)*math.pi/3
local cx,cz=math.cos(b7)*N,math.sin(b7)*N
local cn,nz=math.cos(b8)*N,math.sin(b8)*N
local t=step/N
local o=S.origin
local aJ=o~=nil and o.spacing or K.SPACING
return(cx+(cn-cx)*t)*aJ,(cz+(nz-cz)*t)*aJ
end
function MP.hole_at(k)
local o=MP.origin()
if o==nil then return nil end
local plan=MP.plan()
local dx,dz=MP.hole_offset(k,plan~=nil and plan.holes or nil)
return{x=o.x+dx,y=o.y,z=o.z+dz}
end
local function aN(text)
if type(text)~="string"then return nil end
local seed,bL,pace,bombs,style=string.match(text,"^(%d+) (%d+) (%d) (%d) ?(%d?)$")
if seed==nil then return nil end
return{seed=tonumber(seed),holes=tonumber(bL),pace=tonumber(pace),
bombs=tonumber(bombs)==1,hammer=style=="1"}
end
function MP.beat(t,bd,pace)
local br=math.max(0,math.min(1,t/K.RAMP))
local up=K.UP_START+(K.UP_END-K.UP_START)*br
local players=bd/K.PER_PLAYER
local first,bY=2.8+players/7,5+players/3.5
local aC=first+(bY-first)*br
if pace==1 then
up,aC=up*0.75,aC*1.3
end
aC=math.min(aC,bd/2,K.MOST_UP)
return up,aC
end
function MP.schedule(plan,aO)
local aP=(plan.seed%2147483646)+1
local function a7(n)
aP=(aP*48271)%2147483647
return aP%n
end
local list,bs={},{}
local t=K.LEAD
local id=0
while t<aO do
local up,bZ=MP.beat(t,plan.holes,plan.pace)
local r=a7(100)
local kind=K.NORMAL
if plan.bombs and r<9 then
kind=K.BOMB
elseif r>=9 and r<16 then
kind=K.GOLD
elseif r>=16 and r<28 then
kind=K.HELMET
end
local stay=up
if kind==K.GOLD then stay=K.GOLD_UP
elseif kind==K.HELMET then stay=up*K.HELMET_UP
elseif kind==K.BOMB then stay=up*K.BOMB_UP end
stay=math.floor(stay)
local start=t+(kind==K.GOLD and K.GOLD_WARN or 0)
local aD=a7(plan.holes)+1
local tries=0
while(bs[aD]or-1)>t and tries<plan.holes do
aD=(aD%plan.holes)+1
tries=tries+1
end
if tries<plan.holes then
id=id+1
local b9=math.floor(start)
local t1=b9+K.RISE+stay
list[#list+1]={id=id,hole=aD,t0=b9,t1=t1,kind=kind,
warn=kind==K.GOLD and math.floor(t)or nil,
yaw=a7(65536)}
bs[aD]=t1+K.SINK+K.COOL
end
t=t+math.max(3,up/bZ)
end
return list
end
function MP.plan()
local text=gGlobalSyncTable[K.PLAN]
if text==nil then return nil end
if S.planFor==text and S.plan~=nil then return S.plan end
local plan=aN(text)
if plan==nil then return nil end
local bf=gGlobalSyncTable.ofGmLimit or 0
local frames=(bf>0 and bf or 600)*30+300
plan.list=MP.schedule(plan,frames)
plan.byId={}
for _,e in ipairs(plan.list)do plan.byId[e.id]=e end
S.planFor,S.plan=text,plan
return plan
end
local O=1
function MP.live(t)
local plan=MP.plan()
if plan==nil then return{}end
local out={}
local list=plan.list
if O>#list or(list[O]~=nil and list[O].t0>t+60)then O=1 end
local i=O
local first=nil
while i<=#list do
local e=list[i]
if(e.warn or e.t0)>t then break end
if e.t1+K.SINK+30>=t then
if first==nil then first=i end
out[#out+1]=e
end
i=i+1
end
if first~=nil and first>O then O=first end
return out
end
local function bt(n)
n=math.max(0,math.min(1295,math.floor(n)))
local hi,lo=math.floor(n/36),n%36
return string.sub(aq,hi+1,hi+1)..string.sub(aq,lo+1,lo+1)
end
local function bu(s)
if s==nil or#s~=2 then return 0 end
local ca=string.find(aq,string.sub(s,1,1),1,true)
local cb=string.find(aq,string.sub(s,2,2),1,true)
if ca==nil or cb==nil then return 0 end
return(ca-1)*36+(cb-1)
end
function MP.ledger_get(text,g)
if type(text)~="string"or g==nil then return 0 end
return bu(string.sub(text,g*2+1,g*2+2))
end
function MP.ledger_set(text,g,value)
text=type(text)=="string"and text or""
while#text<(g+1)*2 do text=text.."00"end
return string.sub(text,1,g*2)..bt(value)..string.sub(text,g*2+3)
end
function MP.ledger_add(g,p)
local got=gGlobalSyncTable[K.GOT]
OF.util.publish(K.GOT,MP.ledger_set(got,g,math.max(0,MP.ledger_get(got,g)+p)))
end
function MP.points_of(aQ)
local cc=gNetworkPlayers[aQ]
if cc==nil then return 0 end
return MP.ledger_get(gGlobalSyncTable[K.GOT],cc.globalIndex)
end
function MP.calls()
local text=gGlobalSyncTable[K.CALL]
if text==S.callsFor then return S.calls end
local out={}
if type(text)=="string"then
for id,g,p in string.gmatch(text,"(%d+)%.(%d+)%.([%-%dd]+)")do
local entry={g=tonumber(g),id=tonumber(id)}
if p=="d"then
entry.dent=true
local was=out[entry.id]
if was==nil then out[entry.id]=entry end
else
entry.p=tonumber(p)
out[entry.id]=entry
end
end
end
S.callsFor,S.calls=text,out
return out
end
local mode={
key="molepatch",
name="Mole Patch",
blurb="whack the moles that pop out of the ground before anyone else",
how="Monty Moles pop out of the holes, faster and faster.\n"
.."Punch, kick or jump on an up mole for 1, ground pound its head for 2.\n"
.."A gold mole is up for a blink and worth 5.\n"
.."A helmet mole takes two hits - the second one scores it.\n"
.."A Bob-omb in a hole costs 3 and throws you.\n"
.."The last 20 seconds count double. First to the target or most at the clock.",
aims={[K.ROLE]="Hit the moles first - gold ones are worth five.",
[K.ROLE_HAMMER]="Whack the moles as they pop out of their holes.",
[K.ROLE_MOLE]="Pick your hole - A pops you out, three seconds idle pops you anyway; a pop not whacked is a point, a whack costs a life."},
roleNoun={[K.ROLE_HAMMER]="Hammer",[K.ROLE_MOLE]="Mole"},
marking={players=true},
minPlayers=2,
maps=K.MAPS,
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
target={name="points to win",asks="How many points win the round",
default=K.DEFAULT_TARGET,min=10,max=200,step=5},
defaultLimit=120,
music=SEQ_EVENT_MERRY_GO_ROUND,
teams=false,
options={
{key="pace",name="Pace",
help="how quickly the moles come and go",
choices={
{key="lively",name="lively",help="they speed up over a minute and a half"},
{key="frantic",name="frantic",help="shorter peeks and more of them at once"},
}},
{key="style",name="Style",
help="everybody whacks, or one hammer against the moles",
choices={
{key="classic",name="everybody whacks",help="the field's moles, first hit scores"},
{key="hammer",name="one hammer",
help="one player whacks, everybody else is a mole and picks a hole"},
}},
{key="bombs",name="Bob-ombs",
help="whether Bob-ombs hide in the holes too",
choices={
{key="on",name="on",help="hit one and lose 3 points"},
{key="off",name="off",help="moles only"},
}},
},
}
local X=function()end
local function U()
local v=gGlobalSyncTable[K.TO]
if type(v)~="number"or v<=0 then return K.DEFAULT_TARGET end
return v
end
function mode.setup(players,bo)
local av=nil
if OF.gamemodes.option_now("style")=="hammer"and#players>=2 then
for co in pairs(OF.gamemodes.deal_fair(players,1,"molepatch.hammer"))do av=co end
end
local aR={}
for g=0,15 do aR[g+1]="0"end
for _,entry in ipairs(players)do
if av==nil then
OF.gamemodes.set_role(entry.localIndex,K.ROLE)
elseif entry.localIndex==av then
OF.gamemodes.set_role(entry.localIndex,K.ROLE_HAMMER)
else
OF.gamemodes.set_role(entry.localIndex,K.ROLE_MOLE)
if entry.np~=nil then aR[entry.np.globalIndex+1]=tostring(K.MOLE_LIVES)end
end
end
OF.util.publish(K.LIVES_KEY,av~=nil and table.concat(aR)or"")
OF.util.publish(K.TO,bo.target or K.DEFAULT_TARGET)
OF.util.publish(K.GOT,"")
OF.util.publish(K.CALL,"")
end
K.NO_FIELD_WAIT=90
mode.leadPin={
keys=function()return{K.AT,K.PLAN}end,
facts=function()return{holes=S.hostHoles}end,
take=function(f)
S.hostNoField=false
S.origin,S.originFor=nil,nil
S.hostHoles=tonumber(f.holes)or S.hostHoles
end,
}
function mode.pin()
S.hostNoField=false
S.origin,S.originFor=nil,nil
local a3=#OF.gamemodes.with_role(K.ROLE_HAMMER)>0
local count=a3 and#OF.gamemodes.with_role(K.ROLE_MOLE)or#OF.gamemodes.with_role(K.ROLE)
local pace=OF.gamemodes.option_now("pace")=="frantic"and 1 or 0
local bombs=OF.gamemodes.option_now("bombs")=="off"and 0 or 1
local aS=MP.hole_count(count)
S.hostHoles=aS
OF.util.publish(K.AT,nil)
MP.measure(aS)
OF.util.publish(K.PLAN,string.format("%.0f %.0f %.0f %.0f %s",math.random(1,999999),aS,pace,bombs,
a3 and"1"or"0"))
end
function mode.arenaRing()
local o=MP.origin()
local r=MP.ring_radius()
if o==nil or r==nil then return nil end
return{x=o.x,y=o.y,z=o.z,r=r,level=o.level,area=o.area}
end
local function aE()
S.planFor,S.plan,S.origin,S.originFor=nil,nil,nil,nil
S.claims,S.claimedAt=0,{}
S.callsFor,S.calls,S.seenCall=nil,{},{}
S.popups={}
S.finaleSaid=false
S.goldSaid,S.launched={},{}
S.hostSeen,S.hostTaken,S.hostDents,S.hostCalls={},{},{},{}
O=1
end
function mode.on_start()
aE()
OF.util.publish_row(0,K.HIT,"")
OF.util.publish_row(0,"ofScore",0)
end
function mode.late_join(aa)
local bw=gNetworkPlayers[aa]
if bw~=nil and OF.util.is_host()then
local got=gGlobalSyncTable[K.GOT]
if MP.ledger_get(got,bw.globalIndex)~=0 then OF.util.publish(K.GOT,MP.ledger_set(got,bw.globalIndex,0))end
end
if MP.hammer_round()or#OF.gamemodes.with_role(K.ROLE_HAMMER)>0 then
local cd=gNetworkPlayers[aa]
if cd~=nil then MP.host_set_lives(cd.globalIndex,K.MOLE_LIVES)end
OF.gamemodes.set_role(aa,K.ROLE_MOLE)
return K.ROLE_MOLE
end
OF.gamemodes.set_role(aa,K.ROLE)
return K.ROLE
end
function MP.hammer_round()
local plan=MP.plan()
return plan~=nil and plan.hammer==true
end
function MP.lives_of_g(g)
local s=gGlobalSyncTable[K.LIVES_KEY]
if type(s)~="string"or g==nil or#s<g+1 then return 0 end
return tonumber(s:sub(g+1,g+1))or 0
end
function MP.host_set_lives(g,n)
local s=gGlobalSyncTable[K.LIVES_KEY]
if type(s)~="string"or#s~=16 then s=string.rep("0",16)end
OF.util.publish(K.LIVES_KEY,s:sub(1,g)..tostring(math.max(0,math.min(9,n)))..s:sub(g+2))
end
function MP.first_pop(g)
local a4={}
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE_MOLE))do
if entry.np~=nil then a4[#a4+1]=entry.np.globalIndex end
end
table.sort(a4)
local bx,n=0,math.max(1,#a4)
for k,gi in ipairs(a4)do if gi==g then bx=k-1 end end
return K.LEAD+K.POP_AT+math.floor(bx*K.POP_EVERY/n)
end
function MP.player_mole(n,g)
local li=OF.util.local_from_global(g)
if li==nil then return nil end
local row=gPlayerSyncTable[li]
local text=row~=nil and row[K.MOLE]or nil
if type(text)~="string"then return nil end
local rn,aF,t0=string.match(text,"^(%d+)%.(%d+)%.(%d+)$")
rn,aF,t0=tonumber(rn),tonumber(aF),tonumber(t0)
if rn==nil or(n~=nil and rn~=n)then return nil end
local id=K.PLAYER_ID+rn*16+g
local role=OF.gamemodes.role(li)
if role~=K.ROLE_MOLE and not(role==K.ROLE_OUT and MP.calls()[id]~=nil)then return nil end
local plan=MP.plan()
if plan==nil or aF<1 or aF>plan.holes then return nil end
return{id=id,hole=aF,t0=t0,t1=t0+K.RISE+K.POP_STAY,
kind=K.NORMAL,yaw=(g*4099+rn*977)%65536,mole=g,beat=rn}
end
local P={}
function MP.live_players(t)
for i=#P,1,-1 do P[i]=nil end
local list=OF.gamemodes.with_role(K.ROLE_MOLE)
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE_OUT))do list[#list+1]=entry end
for _,entry in ipairs(list)do
local e=entry.np~=nil and MP.player_mole(nil,entry.np.globalIndex)or nil
if e~=nil and t>=e.t0-2 and t<=e.t1+K.SINK+30 then P[#P+1]=e end
end
return P
end
function MP.live_any(t)
if MP.hammer_round()then return MP.live_players(t)end
return MP.live(t)
end
function MP.event(id)
if type(id)~="number"then return nil end
if id>=K.PLAYER_ID then
local n=id-K.PLAYER_ID
return MP.player_mole(n//16,n%16)
end
local plan=MP.plan()
return plan~=nil and plan.byId[id]or nil
end
local G={hole=nil,stick=false}
MP.moleMe=G
function MP.mole_step(m)
local plan=MP.plan()
local np=gNetworkPlayers[0]
if plan==nil or np==nil or m==nil or m.controller==nil then return end
if G.hole==nil or G.hole>plan.holes then G.hole=(np.globalIndex%plan.holes)+1 end
local c=m.controller
local sx,sy=c.stickX or 0,c.stickY or 0
local bT=math.sqrt(sx*sx+sy*sy)
for id,call in pairs(MP.calls())do
if id>=K.PLAYER_ID and(id-K.PLAYER_ID)%16==np.globalIndex and not S.seenCall["m"..id]then
S.seenCall["m"..id]=true
if call.p~=nil then
OF.gamemodes.cue("bad",nil,"mpwhacked")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("call",OF.lang.t("WHACKED"),OF.lang.fill("@ HP left",
tostring(MP.lives_of_g(np.globalIndex))))
end
end
end
end
if bT>K.CURSOR_STEP and not G.stick and not OF.util.menu_has_screen()then
G.stick=true
local bU=0
if MP.lens_free()and m.area~=nil and m.area.camera~=nil then bU=m.area.camera.yaw or 0 end
local yaw=(OF.util.optional("atan2s",0,-sy,sx)or 0)+bU
local dx,dz=math.sin(yaw*math.pi/0x8000),math.cos(yaw*math.pi/0x8000)
local here=MP.hole_at(G.hole)
local best,bg=nil,math.huge
for k=1,plan.holes do
local at=k~=G.hole and here~=nil and MP.hole_at(k)or nil
if at~=nil then
local vx,vz=at.x-here.x,at.z-here.z
local d=math.sqrt(vx*vx+vz*vz)
local bh=(vx*dx+vz*dz)/math.max(1,d)
if bh>0.6 then
local score=d*(2-bh)
if score<bg then best,bg=k,score end
end
end
end
if best~=nil then
G.hole=best
OF.gamemodes.round_sound_throttled("mpcursor",2,SOUND_MENU_CHANGE_SELECT,nil)
end
elseif bT<K.CURSOR_STEP*0.6 then
G.stick=false
end
local t=MP.frames()
if G.nextAt==nil then G.nextAt=MP.first_pop(np.globalIndex)end
local bp=c.buttonPressed or 0
local b_=G.cur==nil or t>G.cur.t1+K.SINK
if OF.util.has_flag(bp,A_BUTTON or 0x8000)and not OF.util.menu_has_screen()then G.want=true end
local manual=G.want==true
if b_ and t>=K.LEAD and(t>=G.nextAt or manual)then
G.want=false
G.n=(G.n or-1)+1
G.cur={n=G.n,t0=t,t1=t+K.RISE+K.POP_STAY,manual=manual and t<G.nextAt}
G.nextAt=t+K.POP_EVERY
G.pops=G.pops or{}
G.pops[#G.pops+1]=G.cur
OF.util.publish_row(0,K.MOLE,string.format("%.0f.%.0f.%.0f",G.n,G.hole,t))
MP.lastPop={n=G.n,t=t,manual=G.cur.manual}
end
for _,bi in ipairs(G.pops or{})do
if not bi.judged and t>=bi.t1+K.GRACE+15 then
bi.judged=true
if MP.calls()[K.PLAYER_ID+bi.n*16+np.globalIndex]==nil then
local row=gPlayerSyncTable[0]
OF.util.publish_row(0,"ofScore",(tonumber(row~=nil and row.ofScore)or 0)+1)
end
end
end
while G.pops~=nil and#G.pops>4 and G.pops[1].judged do table.remove(G.pops,1)end
local at=MP.hole_at(G.hole)
OF.input.freeze(m)
if at~=nil and m.pos~=nil then
m.pos.x,m.pos.z=at.x,at.z
local f=OF.util.optional("find_floor_height",nil,at.x,at.y+400,at.z)
m.pos.y=(type(f)=="number"and f>-10000)and f or at.y
if m.vel~=nil then m.vel.x,m.vel.y,m.vel.z=0,0,0 end
m.forwardVel=0
end
end
K.LENS_UP,K.LENS_BACK,K.LENS_EASE=1900,1250,0.18
local J={lent=false,at=nil}
local function T(v,x,y,z)if v~=nil then v.x,v.y,v.z=x,y,z end end
function MP.lens_free()return J.at==nil end
function MP.let_lens_go()
if J.lent and OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(K.KEY)end
J.lent=false
if J.at==nil then return false end
J.at=nil
local s=gLakituState
if s~=nil then s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0.3,0.3,0.8,0.3 end
OF.util.optional("skip_camera_interpolation",nil)
return true
end
function MP.hold_lens()
local s=gLakituState
local at=G.hole~=nil and MP.hole_at(G.hole)or nil
local a8=OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()
if s==nil or s.pos==nil or at==nil or a8
or(OF.util.asks(OF.util,"hands_on")and OF.util.hands_on()~=nil)
or(OF.util.asks(OF.util,"round_screen")and not OF.util.round_screen())then
MP.let_lens_go()
return
end
if not J.lent and OF.util.asks(OF.util,"lend_free_cam")then
OF.util.lend_free_cam(K.KEY)
J.lent=true
end
if J.at==nil then
J.at={x=at.x,z=at.z}
OF.util.optional("skip_camera_interpolation",nil)
else
J.at.x=J.at.x+(at.x-J.at.x)*K.LENS_EASE
J.at.z=J.at.z+(at.z-J.at.z)*K.LENS_EASE
end
local o=MP.origin()
local y=o~=nil and o.y or at.y
local b0,py,b1=J.at.x,y+K.LENS_UP,J.at.z+K.LENS_BACK
T(s.pos,b0,py,b1);T(s.curPos,b0,py,b1);T(s.goalPos,b0,py,b1)
T(s.focus,J.at.x,y,J.at.z);T(s.curFocus,J.at.x,y,J.at.z)
T(s.goalFocus,J.at.x,y,J.at.z)
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
end
local bz=GRAPH_RENDER_INVISIBLE or 0x10
function MP.hide_mole(m)
if m==nil or OF.gamemodes.current()~=mode then return false end
local st=OF.gamemodes.state()
if st~=OF.gamemodes.ACTIVE and st~=OF.gamemodes.COUNTDOWN then return false end
local role=OF.gamemodes.role(m.playerIndex)
if role~=K.ROLE_MOLE and not(role==K.ROLE_OUT and m.playerIndex~=0)then return false end
local bj=m.marioObj
local a9=bj~=nil and bj.header~=nil and bj.header.gfx~=nil and bj.header.gfx.node or nil
if a9==nil then return false end
a9.flags=OF.util.add_flag(a9.flags or 0,bz)
return true
end
function MP.host_whack(ai,id,cq)
local bM=gNetworkPlayers[ai]
local m=gMarioStates[ai]
if bM==nil or m==nil or OF.gamemodes.role(ai)~=K.ROLE_HAMMER then return false,"not the hammer"end
local e=MP.event(id)
if e==nil or e.mole==nil then return false,"no such mole"end
if S.hostTaken[id]~=nil then return false,"taken"end
local t=MP.frames()
if t<e.t0+K.HITTABLE-K.GRACE or t>e.t1+K.GRACE then return false,"not up"end
local at=MP.hole_at(e.hole)
if at==nil then return false,"no field"end
local dx,dz=m.pos.x-at.x,m.pos.z-at.z
if dx*dx+dz*dz>K.HOST_SLACK*K.HOST_SLACK then return false,"too far"end
S.hostTaken[id]={g=bM.globalIndex,p=1}
MP.ledger_add(bM.globalIndex,1)
X(id,bM.globalIndex,1)
local left=MP.lives_of_g(e.mole)-1
MP.host_set_lives(e.mole,left)
if left<=0 then
local ce=OF.util.local_from_global(e.mole)
if ce~=nil then OF.gamemodes.set_role(ce,K.ROLE_OUT)end
end
return true,1
end
local function ah(o)
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function spawn(model,x,y,z,bhv)
if not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
return OF.slots.spawn_non_sync(bhv or id_bhvStaticObject,model,x,y,z,nil)
end
local function bA(o,bN,index)
local aG=gObjectAnimations~=nil and gObjectAnimations[bN]or nil
if aG==nil then return end
if o.oAnimations~=aG then o.oAnimations=aG end
OF.util.optional("obj_init_animation",nil,o,index)
end
local function ao(x,y,z)
local f=OF.util.optional("find_floor_height",nil,x,y+400,z)
if type(f)~="number"or f<-10000 then return y end
return f
end
local function aT(plan)
for k=1,plan.holes do
local o=S.holes[k]
if not OF.util.owns(o)then
local at=MP.hole_at(k)
if at~=nil then
at.y=ao(at.x,at.y,at.z)
o=spawn(E_MODEL_DL_MONTY_MOLE_HOLE,at.x,at.y+2,at.z)
if o~=nil then
o.oFaceAngleYaw=(k*9001)%65536
OF.util.optional("obj_scale",nil,o,K.MOLE_SCALE)
end
S.holes[k]=o
end
end
end
end
local function ap()
for k,o in pairs(S.holes)do ah(o)end
S.holes={}
for id,d in pairs(S.moles)do
ah(d.o)
for _,x in pairs(d.extra)do ah(x)end
end
S.moles={}
end
function MP.lift(e,t,az)
if t<e.t0 then return 0 end
local finish=e.t1
if az~=nil and az<finish then finish=az end
if t<e.t0+K.RISE then return(t-e.t0)/K.RISE end
if t<finish then return 1 end
local s=(t-finish)/K.SINK
if s>=1 then return 0 end
return 1-s
end
function MP.hittable(e,t)
return t>=e.t0+K.HITTABLE and t<=e.t1
end
local function aI(id)
return MP.calls()[id]
end
local function a5(e,t)
local d=S.moles[e.id]
local at=MP.hole_at(e.hole)
if at==nil then return end
if d==nil then
d={extra={},phase=nil,takenFrame=nil,floor=ao(at.x,at.y,at.z)}
S.moles[e.id]=d
end
local call=aI(e.id)
local taken=call~=nil and call.p~=nil
local mine=S.claimedAt[e.id]
if taken and d.takenFrame==nil then d.takenFrame=t end
if not taken and mine~=nil and e.kind~=K.HELMET and d.takenFrame==nil then
d.takenFrame=mine
end
if not taken and mine==nil and d.takenFrame~=nil and call==nil and t-d.takenFrame>20 then
d.takenFrame=nil
end
local b2=MP.lift(e,t,d.takenFrame)
local y=d.floor+K.MOLE_DOWN_Y+(K.MOLE_UP_Y-K.MOLE_DOWN_Y)*b2
if e.kind==K.GOLD and e.warn~=nil and t<e.t0 then
if not S.goldSaid[e.id]then
S.goldSaid[e.id]=true
OF.gamemodes.round_sound_throttled("mpgold",6,SOUND_GENERAL_SHORT_STAR,nil)
end
if t%4==0 then
spawn(E_MODEL_SPARKLES,at.x,d.floor+40,at.z,id_bhvSparkle)
end
return
end
local model=e.kind==K.BOMB and E_MODEL_BLACK_BOBOMB or E_MODEL_MONTY_MOLE
if not OF.util.owns(d.o)then
d.o=spawn(model,at.x,y,at.z)
d.phase=nil
if d.o==nil then return end
d.o.oFaceAngleYaw=e.yaw
OF.util.optional("obj_scale",nil,d.o,e.kind==K.GOLD and K.GOLD_SCALE or K.MOLE_SCALE)
if e.kind==K.BOMB then bA(d.o,aL,0)end
OF.gamemodes.round_sound_throttled("mpup"..(e.id%4),2,
SOUND_OBJ2_MONTY_MOLE_APPEAR,d.o)
end
local o=d.o
o.oPosX,o.oPosY,o.oPosZ=at.x,y,at.z
if e.kind~=K.BOMB then
local phase
if d.takenFrame~=nil and t>=d.takenFrame then phase=a2
elseif t<e.t0+K.RISE then phase=a_
elseif t<e.t1 then phase=a0
else phase=a1 end
if phase~=d.phase then
d.phase=phase
bA(o,aK,phase)
end
if d.takenFrame~=nil then
o.oFaceAnglePitch=-0x2000
end
end
OF.util.optional("obj_set_gfx_pos_from_pos",nil,o)
if e.kind==K.HELMET then
local h=d.extra.helmet
local bB=call~=nil
if not bB then
if not OF.util.owns(h)then
h=spawn(E_MODEL_KOOPA_SHELL,at.x,y+K.HELMET_LIFT,at.z)
if h~=nil then OF.util.optional("obj_scale",nil,h,K.HELMET_SCALE)end
d.extra.helmet=h
end
if h~=nil then
h.oPosX,h.oPosY,h.oPosZ=at.x,y+K.HELMET_LIFT,at.z
h.oFaceAngleYaw=e.yaw
OF.util.optional("obj_set_gfx_pos_from_pos",nil,h)
end
elseif h~=nil then
d.helmetAt=d.helmetAt or t
local s=t-d.helmetAt
if s>24 then
ah(h)
d.extra.helmet=nil
else
h.oPosX=at.x+s*9
h.oPosY=y+K.HELMET_LIFT+s*14-s*s*0.9
h.oFaceAngleRoll=(h.oFaceAngleRoll+0x1800)%65536
OF.util.optional("obj_set_gfx_pos_from_pos",nil,h)
if s==0 then
OF.gamemodes.round_sound_throttled("mpdent",2,SOUND_OBJ_KOOPA_DAMAGE or SOUND_GENERAL_METAL_POUND,h)
end
end
end
end
if e.kind==K.GOLD and d.takenFrame==nil then
for n=1,3 do
local c=d.extra["c"..n]
if not OF.util.owns(c)then
c=spawn(E_MODEL_YELLOW_COIN,at.x,y,at.z)
d.extra["c"..n]=c
end
if c~=nil then
local a=t*0.18+n*2.094
c.oPosX=at.x+math.sin(a)*K.COIN_RING
c.oPosY=y+K.COIN_LIFT
c.oPosZ=at.z+math.cos(a)*K.COIN_RING
c.oFaceAngleYaw=(t*0x600)%65536
OF.util.optional("obj_set_gfx_pos_from_pos",nil,c)
end
end
elseif e.kind==K.GOLD then
for n=1,3 do
ah(d.extra["c"..n])
d.extra["c"..n]=nil
end
end
if d.takenFrame~=nil and not d.burst and t>=d.takenFrame then
d.burst=true
if e.kind==K.BOMB then
local b=spawn(E_MODEL_EXPLOSION,at.x,d.floor+60,at.z,id_bhvExplosion)
if b~=nil then
b.oIntangibleTimer=-1
b.oInteractType=0
end
OF.gamemodes.round_sound_throttled("mpboom",4,SOUND_GENERAL2_BOBOMB_EXPLOSION,nil)
ah(d.o)
d.o=nil
else
spawn(E_MODEL_NONE,at.x,d.floor+80,at.z,id_bhvHorStarParticleSpawner)
OF.gamemodes.round_sound_throttled("mphit"..(e.id%3),2,
e.kind==K.GOLD and SOUND_GENERAL_COIN_SPURT or SOUND_OBJ_DYING_ENEMY1,d.o)
end
end
end
function mode.scenery()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE and OF.gamemodes.role(0)==K.ROLE_MOLE and MP.hammer_round()then
MP.hold_lens()
elseif J.at~=nil or J.lent then
MP.let_lens_go()
end
if OF.gamemodes.state()==OF.gamemodes.OFF then
ap()
return
end
local plan=MP.plan()
if plan==nil or MP.origin()==nil then
ap()
return
end
aT(plan)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
for id,d in pairs(S.moles)do
ah(d.o)
for _,x in pairs(d.extra)do ah(x)end
S.moles[id]=nil
end
return
end
local t=MP.frames()
local keep={}
for _,e in ipairs(MP.live_any(t))do
keep[e.id]=true
a5(e,t)
end
for id,d in pairs(S.moles)do
if not keep[id]then
ah(d.o)
for _,x in pairs(d.extra)do ah(x)end
S.moles[id]=nil
end
end
end
function MP.attack(m)
if m==nil then return nil end
if m.action==ACT_GROUND_POUND_LAND then return 2 end
if m.action==ACT_GROUND_POUND and m.vel~=nil and m.vel.y<0
and m.pos.y-(m.floorHeight or m.pos.y)<140 then
return 2
end
local f=m.flags or 0
if OF.util.has_flag(f,MARIO_PUNCHING)or OF.util.has_flag(f,MARIO_KICKING)
or OF.util.has_flag(f,MARIO_TRIPPING)then
return 1
end
if m.action==ACT_SLIDE_KICK or m.action==ACT_SLIDE_KICK_SLIDE or m.action==ACT_DIVE
or m.action==ACT_JUMP_KICK then
return 1
end
if m.action~=ACT_GROUND_POUND and m.vel~=nil and m.vel.y<0
and OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then
return 3
end
return nil
end
function MP.reaches(m,bV,at)
local px,pz=m.pos.x,m.pos.z
local aU=K.POUND_REACH
if bV==3 then
local dx,dz=px-at.x,pz-at.z
local up=m.pos.y-at.y
return dx*dx+dz*dz<=K.STOMP_REACH*K.STOMP_REACH
and up>=K.STOMP_LOW and up<=K.STOMP_HIGH
end
if bV==1 then
local yaw=m.faceAngle.y
px=px+math.sin(yaw*math.pi/0x8000)*K.PUNCH_OUT
pz=pz+math.cos(yaw*math.pi/0x8000)*K.PUNCH_OUT
aU=K.PUNCH_REACH
end
local dx,dz=px-at.x,pz-at.z
if dx*dx+dz*dz>aU*aU then return false end
return math.abs(m.pos.y-at.y)<K.HEIGHT
end
local function bO(id,cf)
S.claims=S.claims+1
S.claimedAt[id]=MP.frames()
OF.util.publish_row(0,K.HIT,string.format("%.0f.%.0f.%.0f",S.claims,id,cf))
end
local function aV(id,text,good)
S.popups[#S.popups+1]={id=id,text=text,good=good,at=ak()}
end
function mode.update()
mode.marking.players=not MP.hammer_round()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local aH=OF.gamemodes.role(0)
if aH==K.ROLE_MOLE and MP.hammer_round()then return end
if(aH~=K.ROLE and aH~=K.ROLE_HAMMER)or not OF.util.can_play(0)then return end
local m=gMarioStates[0]
local cg=gNetworkPlayers[0]
if m==nil or cg==nil or MP.plan()==nil then return end
local mine=MP.points_of(0)
local row=gPlayerSyncTable[0]
if row~=nil and tonumber(row.ofScore)~=mine then OF.util.publish_row(0,"ofScore",mine)end
local t=MP.frames()
local calls=MP.calls()
local bP=calls~=S.scanCalls or S.seenCall~=S.scanSeen
S.scanCalls,S.scanSeen=calls,S.seenCall
for id,c in pairs(bP and calls or K.NO_CALLS)do
local key=tostring(id).."."..tostring(c.p or"d").."."..tostring(c.g)
if not S.seenCall[key]then
S.seenCall[key]=true
if c.g==cg.globalIndex then
if c.dent then
aV(id,OF.lang.t("Helmet off"),true)
elseif c.p~=nil and c.p<0 then
aV(id,tostring(c.p),false)
if not S.launched[id]then
S.launched[id]=true
local e=MP.event(id)
local at=e~=nil and MP.hole_at(e.hole)or nil
if at~=nil then
local dx,dz=m.pos.x-at.x,m.pos.z-at.z
local bW=math.sqrt(dx*dx+dz*dz)
if bW<1 then dx,dz,bW=0,1,1 end
m.faceAngle.y=OF.util.optional("atan2s",0,-dz,-dx)or m.faceAngle.y
m.vel.y=K.BOMB_LAUNCH_UP
m.forwardVel=-K.BOMB_LAUNCH_BACK
set_mario_action(m,ACT_BACKWARD_AIR_KB,0)
end
end
elseif c.p~=nil then
OF.gamemodes.cue(c.p>=K.PTS_GOLD and"good"or"chime",nil,"mpgood")
end
elseif c.p~=nil and S.claimedAt[id]~=nil then
local b3=OF.util.local_from_global(c.g)
local who=b3~=nil and gNetworkPlayers[b3]~=nil and gNetworkPlayers[b3].name or"?"
aV(id,OF.lang.fill("@ was first",who),false)
end
end
end
local bk=MP.attack(m)
if bk==nil then return end
for _,e in ipairs(MP.live_any(t))do
if MP.hittable(e,t)then
local c=calls[e.id]
local done=c~=nil and c.p~=nil
local ba=S.claimedAt[e.id]
local again=e.kind==K.HELMET and c~=nil and c.dent and ba~=nil
and t-ba>=K.RECLAIM
if not done and(ba==nil or again)then
local at=MP.hole_at(e.hole)
if at~=nil then
at.y=S.moles[e.id]~=nil and S.moles[e.id].floor or at.y
if MP.reaches(m,bk,at)then
bO(e.id,bk)
if bk==3 then m.vel.y=K.STOMP_BOUNCE end
return
end
end
end
end
end
end
local function aj()
local left=OF.gamemodes.time_left()
return left~=nil and left<=K.FINALE
end
MP.finale_now=aj
function MP.worth(e,bX,bQ,bC)
local p
if e.kind==K.BOMB then
return K.PTS_BOMB,false
elseif e.kind==K.GOLD then
p=K.PTS_GOLD
elseif e.kind==K.HELMET then
if(bQ or 0)<1 then return nil,true end
p=bX==2 and K.PTS_HELMET_POUND or K.PTS_HELMET
else
p=bX==2 and K.PTS_POUND or K.PTS_HIT
end
if bC then p=p*2 end
return p,false
end
local function ae(id,g,p)
local list=S.hostCalls
list[#list+1]=string.format("%.0f.%.0f.%s",id,g,p==nil and"d"or tostring(math.floor(p)))
while#list>K.CALLS_KEPT do table.remove(list,1)end
OF.util.publish(K.CALL,table.concat(list,","))
end
X=ae
function MP.host_judge(aw,id,ch)
local plan=MP.plan()
local bD=gNetworkPlayers[aw]
local m=gMarioStates[aw]
if plan==nil or bD==nil or m==nil then return false,"no round"end
local e=plan.byId[id]
if e==nil then return false,"no such mole"end
if S.hostTaken[id]~=nil then return false,"taken"end
local t=MP.frames()
if t<e.t0+K.HITTABLE-K.GRACE or t>e.t1+K.GRACE then return false,"not up"end
local at=MP.hole_at(e.hole)
if at==nil then return false,"no field"end
local dx,dz=m.pos.x-at.x,m.pos.z-at.z
if dx*dx+dz*dz>K.HOST_SLACK*K.HOST_SLACK then return false,"too far"end
local p,b4=MP.worth(e,ch,S.hostDents[id],aj())
if b4 then
S.hostDents[id]=(S.hostDents[id]or 0)+1
ae(id,bD.globalIndex,nil)
return true,"dent"
end
S.hostTaken[id]={g=bD.globalIndex,p=p}
MP.ledger_add(bD.globalIndex,p)
ae(id,bD.globalIndex,p)
return true,p
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if MP.origin()==nil then
if not OF.gamemodes.room_by_lead()and MP.measure(S.hostHoles or K.FEWEST)then return end
if MP.frames()>K.NO_FIELD_WAIT then
S.hostNoField=true
OF.gamemodes.abandon("Mole Patch is played in a round arena - the floor was not found.")
end
return
end
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do
local row=gPlayerSyncTable[entry.localIndex]
local text=row~=nil and row[K.HIT]or nil
if type(text)=="string"and text~=""then
local n,id,ci=string.match(text,"^(%d+)%.(%d+)%.(%d)$")
local g=entry.np.globalIndex
if n~=nil and S.hostSeen[g]~=text and OF.gamemodes.role(entry.localIndex)==K.ROLE then
S.hostSeen[g]=text
MP.host_judge(entry.localIndex,tonumber(id),tonumber(ci))
end
end
end
if MP.hammer_round()then
local ag=OF.gamemodes.with_role(K.ROLE_HAMMER)[1]
for _,entry in ipairs(ag~=nil and{ag}or{})do
local row=gPlayerSyncTable[entry.localIndex]
local text=row~=nil and row[K.HIT]or nil
local n,id,cj=string.match(type(text)=="string"and text or"","^(%d+)%.(%d+)%.(%d)$")
local g=entry.np.globalIndex
if n~=nil and S.hostSeen[g]~=text then
S.hostSeen[g]=text
MP.host_whack(entry.localIndex,tonumber(id),tonumber(cj))
end
end
if ag==nil then
OF.gamemodes.abandon("The hammer left the round.")
elseif#OF.gamemodes.with_role(K.ROLE_MOLE)==0 then
local bE=MP.points_of(ag.localIndex)
OF.gamemodes.finish(OF.lang.fill("@ whacked every mole.",ag.np.name),ag.np.name,ag.np.name,
tostring(bE))
end
return
end
local target=U()
local best,names=OF.gamemodes.best_of(OF.gamemodes.with_role(K.ROLE),
function(entry)return MP.points_of(entry.localIndex)end,false)
if best~=nil and best>=target then
if#names>1 then
OF.gamemodes.finish(OF.lang.fill("@ players reached @ points at once and share the win.",
tostring(#names),tostring(best)))
else
OF.gamemodes.finish(OF.lang.fill("@ whacked @ points and won.",names[1],tostring(best)),
names[1],names[1])
end
end
end
function mode.still_winnable()
if MP.hammer_round()then
return#OF.gamemodes.with_role(K.ROLE_HAMMER)>=1 and#OF.gamemodes.with_role(K.ROLE_MOLE)>=1
end
return#OF.gamemodes.with_role(K.ROLE)>=2
end
function mode.terms()
return OF.lang.fill("first to @ points, or the most at the clock",
tostring(OF.gamemodes.option_showing~=nil and U()or K.DEFAULT_TARGET))
end
function mode.standing(ab)
if MP.hammer_round()then
local role=OF.gamemodes.role(ab)
local ck=gNetworkPlayers[ab]
if role==K.ROLE_OUT then return"OUT"end
if role==K.ROLE_MOLE and ck~=nil then return OF.lang.fill("@ HP",tostring(MP.lives_of_g(ck.globalIndex)))end
return tostring(MP.points_of(ab))
end
return tostring(MP.points_of(ab))
end
function mode.on_timeout()
if MP.hammer_round()then
local names={}
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE_MOLE))do
if entry.np~=nil and entry.np.name~=nil then names[#names+1]=entry.np.name end
end
if#names==0 then
local ax=OF.gamemodes.with_role(K.ROLE_HAMMER)[1]
if ax~=nil then
OF.gamemodes.finish(OF.lang.fill("@ whacked every mole.",ax.np.name),ax.np.name,ax.np.name)
else
OF.gamemodes.finish("Time - nobody is left.")
end
else
OF.gamemodes.finish(#names==1 and"Time - the last mole won."or"Time - @ moles kept their heads.",
{names=names},tostring(#names))
end
return
end
local best,names=OF.gamemodes.best_of(OF.gamemodes.with_role(K.ROLE),
function(entry)return MP.points_of(entry.localIndex)end,false)
if best==nil or best<=0 then
OF.gamemodes.finish("Time - the moles won: nobody scored.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill((best==1 and"Time - a draw at 1 point."or"Time - a draw at @ points."),tostring(best)))
else
OF.gamemodes.finish(OF.lang.fill((best==1 and"@ won with 1 point."or"@ won with @ points."),names[1],tostring(best)),
names[1],names[1])
end
end
local R={x=0,y=0,z=0}
local al={x=0,y=0,z=0}
local function am(x,y,z)
R.x,R.y,R.z=x,y,z
if not OF.util.world_screen(R,al)then return nil end
return al.x,al.y
end
function mode.hud()
local plan=MP.plan()
if aj()then
if not S.finaleSaid then
S.finaleSaid=true
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("call",OF.lang.t("DOUBLE POINTS"),OF.lang.t("The last 20 seconds"),{quiet=false})
end
end
if OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("mpfinale",OF.lang.t("Double points"),{prio=60,tone="target"})
end
end
local now=ak()
local keep={}
djui_hud_set_resolution(RESOLUTION_DJUI)
for _,p in ipairs(S.popups)do
local bF=now-p.at
if bF<K.POPUP then
keep[#keep+1]=p
local e=plan~=nil and plan.byId[p.id]or nil
local at=e~=nil and MP.hole_at(e.hole)or nil
if at~=nil then
local b5,cl=am(at.x,at.y+180+bF*2,at.z)
if b5~=nil then
local a=math.floor(255*math.min(1,(K.POPUP-bF)/15))
if p.good then
OF.util.world_label(b5,cl,p.text,1.4,255,220,60,a)
else
OF.util.world_label(b5,cl,p.text,1.2,255,90,80,a)
end
end
end
end
end
S.popups=keep
if MP.hammer_round()and OF.gamemodes.role(0)==K.ROLE_MOLE and G.hole~=nil then
local at=MP.hole_at(G.hole)
local bR=gNetworkPlayers[0]
if at~=nil and bR~=nil then
local y=ao(at.x,at.y,at.z)
local cm,cp=am(at.x,y+60,at.z)
if cm~=nil then
local bS=200+math.floor(55*math.sin(ak()*0.25))
OF.util.world_label(cm,cp,"v",2.0,255,220,60,bS)
local nx,ny=am(at.x,y+230,at.z)
if nx~=nil then OF.util.world_label(nx,ny,OF.util.name_safe(bR.name or""),1.2,255,255,255,255)end
end
end
local t=MP.frames()
if G.nextAt~=nil and OF.util.asks(OF.hud,"state_line")then
local wait=math.max(0,G.nextAt-t)
OF.hud.state_line("mpmole",OF.lang.fill("Out in @ s (A: now) - @ HP",string.format("%.1f",wait/30),
tostring(MP.lives_of_g(bR~=nil and bR.globalIndex or 0))),{prio=50,tone="warn"})
end
end
if MP.hammer_round()then
local ad=OF.gamemodes.with_role(K.ROLE_HAMMER)[1]
local ay={}
if ad~=nil then
ay[#ay+1]={name=ad.np.name,localIndex=ad.localIndex,
right=OF.lang.fill("@ whacks",tostring(MP.points_of(ad.localIndex)))}
end
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE_MOLE))do
ay[#ay+1]={name=entry.np.name,localIndex=entry.localIndex,
right=OF.lang.fill("@ HP",tostring(MP.lives_of_g(entry.np.globalIndex)))}
end
OF.util.board(djui_hud_get_screen_width()*0.03,djui_hud_get_screen_height()*0.24,
OF.lang.t("Hammer and moles"),ay,{width=200,column=150})
return
end
local aW=OF.gamemodes.score_board(K.ROLE,MP.points_of)
if OF.util.asks(OF.gamemodes,"board_cap")then
aW=OF.gamemodes.board_cap(aW,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(djui_hud_get_screen_width()*0.03,
djui_hud_get_screen_height()*0.24,
OF.lang.fill("Points - first to @",tostring(U())),aW,
{width=200,column=150})
end
function mode.cleanup()
ap()
if OF.util.is_host()then
for _,key in ipairs(K.ROUND_KEYS)do OF.util.publish(key,nil)end
end
local row=gPlayerSyncTable[0]
if row~=nil and row[K.HIT]~=nil then OF.util.publish_row(0,K.HIT,nil)end
if row~=nil and row[K.MOLE]~=nil then OF.util.publish_row(0,K.MOLE,nil)end
G.hole,G.stick,G.nextAt,G.cur,G.n,G.pops,G.want=nil,false,nil,nil,nil,nil,false
MP.let_lens_go()
aE()
S.hostNoField=false
return true
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 or not MP.hammer_round()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or OF.gamemodes.role(0)~=K.ROLE_MOLE then return end
MP.mole_step(m)
end
OF.gamemodes.hook(mode,HOOK_MARIO_UPDATE,MP.hide_mole)
mode.forget=aE
MP.mode=mode
mode.seat={
score="none",
take=function(aX)
local g=OF.gamemodes.global_of(aX)
if g~=nil then S.hostSeen[g]=nil end
return nil
end,
}
function mode.rejoin_zero(aY)
local g=OF.gamemodes.global_of(aY)
if g==nil or not OF.util.is_host()then return end
local got=gGlobalSyncTable[K.GOT]
if MP.ledger_get(got,g)~=0 then OF.util.publish(K.GOT,MP.ledger_set(got,g,0))end
end
mode.contract={
syncKeys={"ofM_MpAt","ofM_MpCall","ofM_MpGot","ofM_MpPlan","ofM_MpTo","ofM_MpLives"},
leaves=function(_,_)end,
endStats={},
controls={
{button="Stick",text="run - as a mole: pick your hole"},
{button="B",text="punch or kick an up mole"},
{button="Z",text="in the air: ground pound a head"},
{button="A",text="jump - land on a mole (a mole: pop out now)"},
},
rules="Hit the moles that pop out of the holes before anybody else; first to the target or the most points wins. One-hammer style: the hammer whacks the moles as they pop up; each mole picks a hole, scores a point for every pop not whacked and is out when its lives are gone.",
}
OF.gamemodes.register(mode)
