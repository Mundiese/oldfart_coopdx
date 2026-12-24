OF=OF or{}
OF.horde=OF.horde or{}
local G=OF.horde
G.KEY="horde"
G.STATE_KEY="ofM_HzState"
G.POINTS_KEY="ofM_HzPts"
G.LIFE_KEY="ofHzLife"
G.ASK="hzask"
G.PACKET_REVIVED="hzrev"
G.PACKET_REVIVING="hzrvs"
G.SCAN,G.BREAK,G.ACTIVE,G.OVER=0,1,2,3
G.START_POINTS=600
G.PAY={hit=10,kill=55,head=45,melee=120,board=10,revive=100}
G.HITS_PAID=8
G.BOARDS_PAID=18
G.REVIVES_PAID=3
G.REVIVE_PAID_AFTER=90
G.DOWN_COST=0.05
G.CAMP_FRAMES=900
G.BREAK_FIRST=15*30
G.BREAK_FRAMES=10*30
G.SCAN_MOST=12*30
G.LAST_SPRINT=45*30
G.LAST_GONE=120*30
G.CRAWL_WAIT=90*30
G.NO_WAY_IN=8*30
G.BLEED=30*30
G.BLEED_BIG=45*30
G.REVIVE=5*30
G.REVIVE_REACH=150
G.REVIVE_KEEP=220
G.REVIVE_HP=60
G.SHIELD=60
G.REVIVE_HEARD=90
G.DOWN_SPEED=4
G.REPAIR_REACH=140
G.REPAIR_EVERY=30
G.KNIFE_DAMAGE=150
G.USE=Y_BUTTON or 0x0080
G.ROOM_LOOK=nil
G.DOWN_LOOK=nil
G.COUNT_SHARE=0.8
function G.count_for(r,p)
p=math.max(1,p or 1)
local f
if p<=8 then f=1+0.3*(p-1)else f=3.1+0.12*(p-8)end
return math.floor((0.12*r*r+2.2*r+5)*f*G.COUNT_SHARE+0.5)
end
G.HP_FIRST,G.HP_STEP,G.HP_TOP=140,95,25
function G.hp_for(r)
r=math.max(1,r or 1)
if r<=9 then return G.HP_FIRST+G.HP_STEP*(r-1)end
local top=math.min(r,G.HP_TOP)
return math.floor((G.HP_FIRST+G.HP_STEP*8)*(1.08^(top-9))+0.5)
end
G.CAPS={14,18,22,26,30,32}
G.CAP_MOST=36
function G.cap_for(p)
p=math.max(1,p or 1)
return G.CAPS[p]or G.CAP_MOST
end
function G.spawn_gap(r,p)
local s=math.max(0.5,2.0-0.1*(r or 1))
local cM=math.floor(math.max(0,(p or 1)-4)/4)
return math.max(15,math.floor(s*(0.9^cM)*30))
end
G.WALK_FIRST,G.WALK_STEP,G.WALK_MOST=5,2,13
G.RUN_PACE,G.SPRINT_PACE=24,27
function G.walk_for(r)
r=math.max(1,math.floor(r or 1))
return math.min(G.WALK_MOST,G.WALK_FIRST+G.WALK_STEP*(r-1))
end
function G.speed_for(r,bq)
r=r or 1
bq=bq or 0
local bF=r>=10 and math.min(0.35,0.05*(r-9))or 0
local run=r>=4 and math.min(0.8,0.15*(r-3))or 0
if bq<bF then return G.SPRINT_PACE end
if bq<bF+run then return G.RUN_PACE end
return G.walk_for(r)
end
function G.hurry_for(r)
return(r or 1)>=10 and G.SPRINT_PACE or G.RUN_PACE
end
function G.bleed_for(p)
return(p or 1)>=8 and G.BLEED_BIG or G.BLEED
end
function G.revive_for(n)
n=math.max(1,math.min(3,n or 1))
return math.floor(G.REVIVE/(1+0.5*(n-1))+0.5)
end
G.DIFFICULTY={calm=0.8,normal=1.0,brutal=1.2}
local function N()
return OF.gamemodes.room_now()
end
local function running()
local modes=OF.gamemodes
if modes==nil then return false end
local cZ=modes.current()
return cZ~=nil and cZ.key==G.KEY and modes.is_running()
end
G.running=running
local function live()
if G.guest~=nil then return true end
return running()and OF.gamemodes.state()==OF.gamemodes.ACTIVE
end
function G.state()
local text=gGlobalSyncTable[G.STATE_KEY]
if type(text)~="string"then return G.SCAN,0,0,0 end
local p,r,l,at=string.match(text,"^(%d+) (%d+) (%d+) (%-?%d+)$")
return tonumber(p)or G.SCAN,tonumber(r)or 0,tonumber(l)or 0,tonumber(at)or 0
end
function G.life(br)
local row=gPlayerSyncTable[br]
local v=row~=nil and row[G.LIFE_KEY]or nil
if type(v)~="string"or v==""then return"a",nil end
local kind,at=string.sub(v,1,1),tonumber(string.sub(v,2))
return kind,at
end
local function aC(aM)
if G.guest~=nil then return G.guest.who(aM)==true end
local role=OF.gamemodes.role(aM)
return role=="playing"or role=="out"
end
G.dealt=aC
function G.roster()
local out={}
for _,entry in ipairs(OF.util.connected_players())do
if aC(entry.localIndex)then out[#out+1]=entry end
end
return out
end
function G.targetable(ai)
if not aC(ai)then return false end
if G.guest~=nil then return G.life(ai)=="a"end
if OF.gamemodes.role(ai)=="out"then return false end
return G.life(ai)=="a"
end
G.FREE_REACH=160
function G.pin_alone(ax)
ax=ax or 0
for _,entry in ipairs(G.roster())do
if entry.localIndex~=ax and G.targetable(entry.localIndex)then return false end
end
return true
end
function G.may_hurt(bs)
return G.targetable(bs)
end
local J={points={},stats={},caps={},phase=G.SCAN,round=0,left=0,
phaseAt=0,spawnAt=0,lastKillAt=0,holds={},downs={},ptsAt=0,
said=nil,lastExpired=false,roll=0}
G.host=J
function G.keeper()
if G.guest~=nil then return OF.util.asks(OF.foes,"decider")and OF.foes.decider()==true end
return OF.gamemodes.room_hand()
end
G.HOOKS=G.HOOKS or{}
function G.on(a1,fn)
if type(a1)~="string"or type(fn)~="function"then return false end
G.HOOKS[a1]=G.HOOKS[a1]or{}
table.insert(G.HOOKS[a1],fn)
return true
end
local function ad(cN,a,b,c,d)
for _,fn in ipairs(G.HOOKS[cN]or{})do pcall(fn,a,b,c,d)end
end
G.fire=ad
function G.points_of(b6)
if OF.gamemodes.room_hand()and J.points[b6]~=nil then return J.points[b6]end
local cg=gGlobalSyncTable[G.POINTS_KEY]
if type(cg)=="string"and G.state()==G.OVER then
local v=string.match(cg,"%f[%d]"..tostring(b6)..":(%d+)")
if v~=nil then return tonumber(v)end
end
if OF.hordeai~=nil and type(OF.hordeai.latest)=="function"then
local data=OF.hordeai.latest()
if data.points[b6]~=nil then return data.points[b6]end
end
local ch=gGlobalSyncTable[G.POINTS_KEY]
if type(ch)=="string"then
local v=string.match(ch,"%f[%d]"..tostring(b6)..":(%d+)")
if v~=nil then return tonumber(v)end
end
return 0
end
local function aJ(dq)
local s=J.stats[dq]
if s==nil then
s={kills=0,heads=0,downs=0,revives=0}
J.stats[dq]=s
end
return s
end
local function bj(dr)
local c=J.caps[dr]
if c==nil then
c={boards=0,revives=0,rebuilt={}}
J.caps[dr]=c
end
return c
end
G.PAY_SCALES=G.PAY_SCALES or{}
function G.award(b7,n,why)
if not OF.gamemodes.room_hand()or b7==nil then return nil end
n=math.floor(n or 0)
if n>0 and why~="refund"then
local k=1
for _,fn in ipairs(G.PAY_SCALES)do
local ok,f=pcall(fn,b7,n,why)
if ok and type(f)=="number"then k=k*f end
end
n=math.floor(n*k)
end
J.points[b7]=math.max(0,(J.points[b7]or G.START_POINTS)+n)
ad("points",b7,n,why)
return J.points[b7]
end
function G.spend(cO,n,why)
if not OF.gamemodes.room_hand()or cO==nil then return false end
n=math.floor(n or 0)
local have=J.points[cO]or G.START_POINTS
if n<0 or have<n then return false end
J.points[cO]=have-n
ad("points",cO,-n,why or"spend")
return true
end
local function bt()
local out={}
for _,entry in ipairs(G.roster())do
local dt=entry.np.globalIndex
out[#out+1]=tostring(dt)
out[#out+1]=tostring(J.points[dt]or G.START_POINTS)
end
return out
end
local function R()
local parts={}
for _,entry in ipairs(G.roster())do
local du=entry.np.globalIndex
parts[#parts+1]=du..":"..(J.points[du]or G.START_POINTS)
end
local text=table.concat(parts,",")
if gGlobalSyncTable[G.POINTS_KEY]~=text then OF.util.publish(G.POINTS_KEY,text)end
end
G.PLUGS=G.PLUGS or{}
local X={}
function G.plug(key,ci)
if type(key)~="string"or(ci~=nil and type(ci)~="table")then return false end
G.PLUGS[key]=ci
X={}
for k in pairs(G.PLUGS)do X[#X+1]=k end
table.sort(X)
return true
end
function G.call_plugs(name,a,b,c,d)
for _,key in ipairs(X)do
local f=G.PLUGS[key][name]
if type(f)=="function"then pcall(f,a,b,c,d)end
end
end
function G.plug_scale(name,a,b)
local k=1
for _,key in ipairs(X)do
local f=G.PLUGS[key][name]
if type(f)=="function"then
local ok,v=pcall(f,a,b)
if ok and type(v)=="number"and v>0 then k=k*v end
end
end
return k
end
function G.plug_pick(name,a,b)
for _,key in ipairs(X)do
local f=G.PLUGS[key][name]
if type(f)=="function"then
local ok,v=pcall(f,a,b)
if ok and v~=nil and v~=false then return v end
end
end
return nil
end
function G.zombie_hit(bI,a4,cj,bu,cP,a2)
if not OF.gamemodes.room_hand()or bI==nil or a4==nil then return end
if not cj then
local ck=a4.hitsBy[bI]or 0
local n=math.max(0,math.min(cP or 1,G.HITS_PAID-ck))
if n>0 then
a4.hitsBy[bI]=ck+n
G.award(bI,n*G.PAY.hit,"hit")
end
return
end
local bk=G.PAY.kill
if a2 then
bk=G.PAY.melee
elseif bu=="head"then
bk=bk+G.PAY.head
end
if a4.campAt~=nil and a4.campAt>0
and(a4.campedFor or 0)>=G.CAMP_FRAMES then
bk=math.floor(bk/2)
end
G.award(bI,bk,a2 and"knife"or(bu=="head"and"headshot"or"kill"))
local s=aJ(bI)
s.kills=s.kills+1
if bu=="head"and not a2 then s.heads=s.heads+1 end
J.lastKillAt=N()
ad("zombie_killed",bI,a4,bu,a2)
end
function G.zombie_recycled(c_)
if J.lastExpired or(c_~=nil and c_.extra)then return end
if J.phase==G.ACTIVE then J.left=J.left+1 end
end
function G.board_torn(cl,left)
ad("board_torn",cl,left)
end
local function T(phase,round,left)
J.phase,J.round,J.left=phase,round,left
local text=string.format("%.0f %.0f %.0f %.0f",phase,round,math.max(0,left),J.phaseAt)
if J.said~=text then
J.said=text
OF.util.publish(G.STATE_KEY,text)
end
end
local function counts()
local up,total=0,0
for _,entry in ipairs(G.roster())do
total=total+1
if G.targetable(entry.localIndex)then up=up+1 end
end
return up,total
end
G.counts=counts
local function ab()
local _,total=counts()
return math.max(1,total)
end
function G.option_round_start()
local pick=OF.gamemodes.option_now("startat")
if pick=="five"then return 5 end
if pick=="ten"then return 10 end
return 1
end
function G.difficulty()
local pick=OF.gamemodes.option_now("difficulty")
return G.DIFFICULTY[pick or"normal"]or 1
end
G.MOST={twentyfour=24,twelve=12,eighteen=18,thirty=30,thirtysix=36}
G.MOST_DEFAULT=24
G.RAMP_FIRST,G.RAMP_STEP,G.RAMP_PLAYER=6,2,0.12
function G.ramp_for(r,p)
r=math.max(1,math.floor(r or 1))
p=math.max(1,p or 1)
return math.floor((G.RAMP_FIRST+G.RAMP_STEP*(r-1))*(1+G.RAMP_PLAYER*(p-1))+0.5)
end
function G.cap_at(pick,r,p)
local most=G.MOST[pick or""]or G.MOST_DEFAULT
return math.max(1,math.min(most,G.cap_for(p),G.ramp_for(r,p)))
end
function G.cap_now()
return G.cap_at(OF.gamemodes.option_now("cap"),J.round,ab())
end
function G.seen(x,y,z)
for _,entry in ipairs(G.roster())do
if G.targetable(entry.localIndex)then
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil then
local dx,dz=x-m.pos.x,z-m.pos.z
local d=math.sqrt(dx*dx+dz*dz)
if d<300 then return true end
if d<=3500 then
local yaw=m.faceAngle~=nil and m.faceAngle.y or 0
local dv=(dx*sins(yaw)+dz*coss(yaw))/math.max(1,d)
if dv>0.26 and OF.hordemaps.clear_between(m.pos.x,m.pos.y,m.pos.z,x,y,z)then
return true
end
end
end
end
end
return false
end
G.ENTRY_WEIGHTS={
default={window=1,riser=1.1,vent=0.6,ceiling=0.6},
fusewalker={window=0.35,riser=0.8,vent=3,ceiling=2.4},
ember={window=0.35,riser=0.8,vent=3,ceiling=2.4},
porter={window=1,riser=1.2,vent=0,ceiling=0.25},
}
G.RISER_CLEAR,G.DROP_CLEAR=450,220
G.SIDE_DECAY,G.SIDE_WEIGHT=0.82,0.55
G.REUSE_FRAMES=60
G.STARVE_FRAMES=120
local function ae(x,y,z,bT)
for _,entry in ipairs(G.roster())do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil and G.targetable(entry.localIndex)then
local dx,dz=x-m.pos.x,z-m.pos.z
if dx*dx+dz*dz<bT*bT and math.abs(y-m.pos.y)<300 then return true end
end
end
return false
end
G.player_within=ae
local function aN(x,y,z,c7)
local cm=OF.hordemaps.cell_of(x,y,z)
local best=nil
for _,t in ipairs(c7)do
local f=cm~=nil and OF.hordemaps.field("p"..tostring(t.gi))or nil
local d=f~=nil and f.dist[cm]or nil
if d==nil then
local dx,dz=x-t.x,z-t.z
d=math.sqrt(dx*dx+dz*dz)/OF.hordemaps.CELL+math.abs(y-t.y)/120
end
if best==nil or d<best then best=d end
end
return best
end
function G.near_weight(steps)
if steps==nil then return 0.45 end
if steps<3 then return 0.3 end
if steps<=8 then return 1.4 end
if steps<=20 then return 1.6 end
if steps<=35 then return 1 end
return 0.45
end
function G.side_of(x,z,dM,dN)
local a=math.atan(x-dM,z-dN)
return(math.floor((a+math.pi)/(math.pi/2)+0.5)%4)+1
end
local function a5()
local aT,cx,cz={},0,0
for _,entry in ipairs(G.roster())do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil and G.targetable(entry.localIndex)and entry.np~=nil then
aT[#aT+1]={gi=entry.np.globalIndex,x=m.pos.x,y=m.pos.y,z=m.pos.z}
cx,cz=cx+m.pos.x,cz+m.pos.z
end
end
if#aT>0 then cx,cz=cx/#aT,cz/#aT end
return aT,cx,cz
end
function G.pick_entry(b8,only)
local bl=OF.hordemaps.windows()or{}
local b9=only=="window"and{}or(OF.hordemaps.entries()or{})
local bn=G.ENTRY_WEIGHTS[b8 or"walker"]or G.ENTRY_WEIGHTS.default
local bJ,dO,dP=a5()
local now=N()
J.sides=J.sides or{0,0,0,0}
J.used=J.used or{}
J.roll=(J.roll*1103515245+12345)%2147483648
local best,aK,aB=nil,nil,nil
local function a6(what,index,key,x,y,z,w)
if w<=0 then return end
local score=w*G.near_weight(aN(x,y,z,bJ))
if#bJ>0 then score=score/(1+G.SIDE_WEIGHT*J.sides[G.side_of(x,z,dO,dP)])end
if now-(J.used[key]or-9999)<G.REUSE_FRAMES then score=score*0.35 end
score=score*(1+((J.roll+index*7919+(what=="entry"and 104729 or 0))%100)/200)
if aB==nil or score>aB then best,aK,aB=index,what,score end
end
for index,w in ipairs(bl)do
if OF.hordemaps.window_live(index)and not G.seen(w.ox,w.oy or w.y,w.oz)then
local wt=bn.window
if index==J.lastWindow then wt=wt*0.4 end
a6("window",index,"w"..index,w.x,w.y,w.z,wt)
end
end
for index,e in ipairs(b9)do
if OF.hordemaps.entry_live(index)then
local ok
if e.kind=="riser"then
ok=not ae(e.x,e.y,e.z,G.RISER_CLEAR)and not G.seen(e.x,e.y+40,e.z)
else
ok=not ae(e.x,e.y,e.z,G.DROP_CLEAR)
end
if ok then a6("entry",index,"e"..index,e.x,e.y,e.z,bn[e.kind]or 0)end
end
end
if best==nil then
J.starveFrom=J.starveFrom or now
if now-J.starveFrom<G.STARVE_FRAMES then return nil end
local cn,bK=nil,nil
for index,w in ipairs(bl)do
if OF.hordemaps.window_live(index)then
local d=aN(w.ox,w.oy or w.y,w.oz,bJ)or 0
if bK==nil or d>bK then cn,bK=index,d end
end
end
if cn==nil then return nil end
best,aK=cn,"window"
end
J.starveFrom=nil
return aK,best
end
function G.note_entry(what,index)
local x,z
if what=="window"then
local w=(OF.hordemaps.windows()or{})[index]
if w==nil then return end
x,z=w.x,w.z
J.lastWindow=index
else
local e=(OF.hordemaps.entries()or{})[index]
if e==nil then return end
x,z=e.x,e.z
end
J.sides=J.sides or{0,0,0,0}
J.used=J.used or{}
for i=1,4 do J.sides[i]=J.sides[i]*G.SIDE_DECAY end
local _,dw,dA=a5()
J.sides[G.side_of(x,z,dw,dA)]=J.sides[G.side_of(x,z,dw,dA)]+1
J.used[(what=="window"and"w"or"e")..index]=N()
end
local function aE(round)
J.phaseAt=N()
J.caps={}
J.lastExpired=false
J.noWayFrom,J.crawlFrom=nil,nil
J.lastKillAt=N()
J.spawnAt=N()+30
if OF.hordeai~=nil then OF.hordeai.new_round()end
for dQ,c8 in pairs(J.holds)do
if c8.what=="revive"then J.holds[dQ]=nil end
end
for dR in pairs(J.downs)do J.downs[dR]=nil end
J.revivedAt=J.revivedAt or{}
for _,entry in ipairs(G.roster())do
if G.life(entry.localIndex)=="d"then J.revivedAt[entry.np.globalIndex]=N()end
end
for _,entry in ipairs(G.roster())do
if OF.gamemodes.role(entry.localIndex)=="out"then
OF.gamemodes.set_role(entry.localIndex,"playing")
J.revivedAt[entry.np.globalIndex]=N()
end
end
T(G.ACTIVE,round,
math.max(1,math.floor(G.count_for(round,ab())*G.plug_scale("count_scale",round)+0.5)))
ad("round_start",round)
end
G.begin_round=aE
local function aF(round,frames)
J.phaseAt=N()
J.breakUntil=N()+frames
T(G.BREAK,round,0)
if round>0 then ad("round_end",round)end
ad("break",round)
end
function G.game_over()
if J.phase==G.OVER then return false end
J.phaseAt=N()
T(G.OVER,J.round,0)
ad("game_over",J.round)
local best,aU={},-1
for _,entry in ipairs(G.roster())do
local dS=entry.np.globalIndex
local co=J.points[dS]or G.START_POINTS
if co>aU then best,aU={entry.np.name},co
elseif co==aU then table.insert(best,entry.np.name)end
end
R()
J.finishText=OF.lang.fill("The horde took everybody - round @",tostring(J.round))
J.finishBest=best
if G.OVER_HOLD<=0 then G.finish_now()end
return true
end
G.OVER_HOLD=6*30
function G.finish_now()
if J.finishText==nil then return false end
local text=J.finishText
J.finishText,J.finishBest=nil,nil
OF.gamemodes.room_finish(text,{team="horde"})
return true
end
function G.board_pays(c,index)
return c~=nil and not(c.rebuilt~=nil and c.rebuilt[index]==true)
end
local function ay()
local now=N()
local ak={}
for ca,U in pairs(J.holds)do
local c9=OF.util.local_from_global(ca)
local m=c9~=nil and gMarioStates[c9]or nil
local keep=m~=nil and m.pos~=nil and G.targetable(c9)
if keep and U.what=="repair"then
local w=(OF.hordemaps.windows()or{})[U.id]
local boards=OF.hordeai.boards(U.id)
if w==nil or boards==nil then
keep=false
else
local dx,dz=m.pos.x-w.x,m.pos.z-w.z
keep=dx*dx+dz*dz<=G.REPAIR_REACH*G.REPAIR_REACH
and boards<OF.hordemaps.BOARDS
if keep and now-U.at>=G.REPAIR_EVERY then
U.at=now
OF.hordeai.set_boards(U.id,boards+1)
local c=bj(ca)
if G.board_pays(c,U.id)and c.boards<G.BOARDS_PAID
and OF.hordeai.take_torn(U.id)then
c.boards=c.boards+1
G.award(ca,G.PAY.board,"board")
end
if boards+1>=OF.hordemaps.BOARDS then c.rebuilt[U.id]=true end
end
end
elseif keep and U.what=="revive"then
local cp=OF.util.local_from_global(U.id)
local vm=cp~=nil and gMarioStates[cp]or nil
keep=vm~=nil and vm.pos~=nil and G.life(cp)=="d"
if keep then
local dx,dz=m.pos.x-vm.pos.x,m.pos.z-vm.pos.z
keep=dx*dx+dz*dz<=G.REVIVE_KEEP*G.REVIVE_KEEP
end
if keep then
ak[U.id]=ak[U.id]or{}
table.insert(ak[U.id],ca)
end
elseif keep and type(U.tick)=="function"then
local ok,more=pcall(U.tick,ca,U)
keep=ok and more==true
end
if not keep then J.holds[ca]=nil end
end
for al,aD in pairs(ak)do
local d=J.downs[al]or{}
J.downs[al]=d
if d.reviveAt==nil then
local bw=J.carry~=nil and J.carry[al]or nil
if bw~=nil and now-bw.at<=G.CARRY_FOR then d.reviveAt=now-bw.e else d.reviveAt=now end
if J.carry~=nil then J.carry[al]=nil end
end
local need=math.floor(G.revive_for(#aD)*G.plug_scale("revive_scale",aD[1])+0.5)
local a7=table.concat(aD,",")
if d.told~=need or d.handsKey~=a7 then
d.told,d.handsKey=need,a7
G.tell_reviving(al,math.max(1,need-(now-d.reviveAt)))
G.tell_hands(al,aD,math.max(1,need-(now-d.reviveAt)),need,d)
end
if now-d.reviveAt>=need then
d.told,d.handsKey=nil,nil
G.revive(al,aD[1])
for _,dT in ipairs(aD)do J.holds[dT]=nil end
end
end
for a8,d in pairs(J.downs)do
if ak[a8]==nil then
d.reviveAt=nil
if d.told~=nil then
d.told,d.handsKey=nil,nil
G.tell_reviving(a8,0)
G.tell_hands(a8,nil,0,0,d)
end
end
end
end
G.tick_holds=ay
function G.tell_down(c0,data)
if G.guest~=nil and not OF.util.is_host()then
return OF.util.send_to_player(c0,data)==true
end
return OF.gamemodes.room_send(c0,data)==true
end
function G.tell_reviving(a9,need)
if not G.keeper()then return false end
local cq=OF.util.local_from_global(a9)
if cq==nil then return false end
if cq==0 then return G.reviving_here(need)end
return G.tell_down(cq,OF.packet_stamp({ofp=G.PACKET_REVIVING,v=a9,
n=math.max(0,math.floor(need))}))
end
function G.tell_hands(ba,bU,n,t,d)
if G.guest==nil or not G.keeper()then return false end
local was=d~=nil and d.hands or nil
if d~=nil then d.hands=bU end
local to=bU or was
if to==nil then return false end
for _,dU in ipairs(to)do
local da=OF.util.local_from_global(dU)
if da==0 then
G.ring_heard(ba,n,t)
elseif da~=nil then
G.tell_down(da,OF.packet_stamp({ofp=G.PACKET_REVIVING,v=ba,
n=math.max(0,math.floor(n)),t=math.max(0,math.floor(t))}))
end
end
return true
end
function G.revive(aa,aV)
if not G.keeper()then return false end
local cr=OF.util.local_from_global(aa)
if cr==nil then return false end
local d=J.downs[aa]or{}
local c=bj(aV)
if G.guest==nil and aV~=nil and c.revives<G.REVIVES_PAID
and N()-(d.at or 0)>=G.REVIVE_PAID_AFTER then
c.revives=c.revives+1
G.award(aV,G.PAY.revive,"revive")
end
if aV~=nil then
local s=aJ(aV)
s.revives=s.revives+1
end
J.downs[aa]=nil
J.revivedAt=J.revivedAt or{}
J.revivedAt[aa]=N()
ad("player_revived",aa,aV)
if cr==0 then
G.revived_here()
else
if not G.tell_down(cr,OF.packet_stamp({ofp=G.PACKET_REVIVED,v=aa}))then
return false
end
end
return true
end
local function ap()
for _,entry in ipairs(G.roster())do
local gi=entry.np.globalIndex
local bL=G.life(entry.localIndex)
if bL=="d"and J.downs[gi]==nil
and N()-((J.revivedAt or{})[gi]or-9999)>G.REVIVE_HEARD then
J.downs[gi]={at=N()}
local have=J.points[gi]or G.START_POINTS
if G.guest==nil then G.award(gi,-math.floor(have*G.DOWN_COST),"down")end
local s=aJ(gi)
s.downs=s.downs+1
ad("player_down",gi)
elseif bL=="x"then
if J.downs[gi]~=nil then
J.downs[gi]=nil
ad("player_dead",gi)
end
if G.guest==nil and OF.gamemodes.role(entry.localIndex)~="out"and J.phase~=G.BREAK
and N()-((J.revivedAt or{})[gi]or-9999)>G.REVIVE_HEARD then
OF.gamemodes.set_role(entry.localIndex,"out")
end
elseif bL=="a"then
J.downs[gi]=nil
if G.guest==nil and OF.gamemodes.role(entry.localIndex)=="out"then
OF.gamemodes.set_role(entry.localIndex,"playing")
end
end
end
end
G.watch_lives=ap
local function cs(now)
local round=J.round
if J.left>0 and OF.hordeai.alive_count()<G.cap_now()and now>=J.spawnAt then
J.roll=(J.roll*1103515245+12345)%2147483648
local kind=G.plug_pick("spawn_kind",round,(J.roll%1000)/1000)or"walker"
local what,index=G.pick_entry(kind)
local bG=nil
if what~=nil then
bG=OF.hordeai.spawn({kind=kind,window=what=="window"and index or nil,
entry=what=="entry"and index or nil,hp=G.hp_for(round),
speed=G.speed_for(round,(J.roll%1000)/1000)})
if bG~=nil then G.note_entry(what,index)end
end
if bG==nil then
J.noWayFrom=J.noWayFrom or now
if now-J.noWayFrom>=G.NO_WAY_IN then
local players=OF.hordeai.targets()
local c=players[1]~=nil and OF.hordeai.spot_near(players[(J.roll%#players)+1],J.roll)or nil
if c~=nil then
bG=OF.hordeai.spawn({kind=kind,x=c.x,y=c.y,z=c.z,hp=G.hp_for(round),
speed=G.speed_for(round,(J.roll%1000)/1000)})
end
end
end
if bG~=nil then
J.left=J.left-1
J.noWayFrom=nil
end
J.spawnAt=now+G.spawn_gap(round,ab())
end
local bx=OF.hordeai.alive_count()
local bM=G.only_crawlers(OF.hordeai.host.list)
if J.left==0 and bx>0 and bM then
J.crawlFrom=J.crawlFrom or now
if now-J.crawlFrom>=G.CRAWL_WAIT then
for _,ct in ipairs(OF.hordeai.host.list)do
if ct.legless then ct.legless,ct.speed=false,G.hurry_for(round)end
end
J.crawlFrom,J.lastKillAt=nil,now
end
elseif J.left==0 and bx>0 then
J.crawlFrom=nil
local bV=now-J.lastKillAt
local a3=OF.hordeai.KINDS
if bV>=G.LAST_GONE then
J.lastExpired=true
for i=#OF.hordeai.host.list,1,-1 do
local cu=OF.hordeai.host.list[i]
if not(a3[cu.kind]~=nil and a3[cu.kind].boss)then OF.hordeai.recycle(cu)end
end
elseif bV>=G.LAST_SPRINT and bx<=2 then
for _,bW in ipairs(OF.hordeai.host.list)do
if not(a3[bW.kind]~=nil and a3[bW.kind].boss)then
bW.speed=math.max(bW.speed,G.hurry_for(round))
end
end
end
end
if J.left==0 and OF.hordeai.alive_count()==0 then
aF(round,G.BREAK_FRAMES)
end
end
function G.rise_owed(n)
if not OF.gamemodes.room_hand()or J.phase~=G.ACTIVE then return 0 end
local made=0
for _=1,math.max(0,math.floor(n or 0))do
if J.left<=0 then break end
J.roll=(J.roll*1103515245+12345)%2147483648
local what,index=G.pick_entry("walker")
if what==nil then break end
local dB=OF.hordeai.spawn({kind="walker",window=what=="window"and index or nil,
entry=what=="entry"and index or nil,hp=G.hp_for(J.round),
speed=G.speed_for(J.round,(J.roll%1000)/1000)})
if dB==nil then break end
G.note_entry(what,index)
J.left=J.left-1
made=made+1
end
return made
end
function G.only_crawlers(list)
local n=0
for _,c1 in ipairs(list or{})do
if c1.state~=OF.hordeai.DEAD then
if not c1.legless then return false end
n=n+1
end
end
return n>0
end
function G.host_frame()
if not OF.gamemodes.room_hand()then return end
if not J.begun then G.hand_begin()end
local now=N()
ap()
if J.phase==G.OVER then
if J.finishText~=nil and now-J.phaseAt>=G.OVER_HOLD then G.finish_now()end
return
end
if J.phase==G.SCAN then
local done=OF.hordemaps.scan_step(OF.hordemaps.SCAN_BUDGET)
if done or now-J.phaseAt>=G.SCAN_MOST then
OF.hordemaps.pick_windows(OF.hordemaps.window_count(ab()))
OF.hordemaps.publish_windows()
OF.hordeai.reset_boards(OF.hordemaps.windows())
aF(G.option_round_start()-1,G.BREAK_FIRST)
end
elseif J.phase==G.BREAK then
if now>=(J.breakUntil or 0)then aE(J.round+1)end
elseif J.phase==G.ACTIVE then
cs(now)
if J.phase==G.ACTIVE then T(G.ACTIVE,J.round,J.left)end
end
ay()
local up,total=counts()
if total>0 and up==0 and J.phase~=G.SCAN then
G.game_over()
return
end
OF.hordeai.host_frame({round=J.round,phase=J.phase,left=J.left,points=bt()})
if now-J.ptsAt>=150 then
J.ptsAt=now
R()
end
end
G.USES=G.USES or{}
function G.add_use(bX)
if type(bX)~="table"or type(bX.key)~="string"then return false end
G.USES[bX.key]=bX
return true
end
function G.remove_use(key)
G.USES[key]=nil
end
function G.hear_ask(cQ,what,id)
if not G.keeper()or not live()then return false,"No game."end
local np=gNetworkPlayers[cQ or-1]
if np==nil then return false end
local bN=np.globalIndex
what=tostring(what)
if what=="stop"then
J.holds[bN]=nil
return true
end
if not G.targetable(cQ)then return false,"You are down."end
local m=gMarioStates[cQ]
if m==nil or m.pos==nil then return false end
if what=="repair"then
local index=tonumber(id)
local w=index~=nil and(OF.hordemaps.windows()or{})[index]or nil
if w==nil then return false,"No window there."end
local dx,dz=m.pos.x-w.x,m.pos.z-w.z
if dx*dx+dz*dz>G.REPAIR_REACH*G.REPAIR_REACH then return false,"Too far."end
J.holds[bN]={what="repair",id=index,at=N()}
return true
end
if what=="revive"then
local bb=tonumber(id)
local cv=bb~=nil and OF.util.local_from_global(bb)or nil
if cv==nil or G.life(cv)~="d"then return false,"Nobody to revive."end
local dC=gMarioStates[cv]
local dx,dz=m.pos.x-dC.pos.x,m.pos.z-dC.pos.z
if dx*dx+dz*dz>G.REVIVE_KEEP*G.REVIVE_KEEP then return false,"Too far."end
J.holds[bN]={what="revive",id=bb,at=N()}
return true
end
if what=="free"then
local aq=tonumber(id)
if aq==nil or OF.hordeai.pinned_by(aq)==nil then return false end
if aq==bN then
if not G.pin_alone(cQ)then return false,"A team-mate can free you."end
return OF.hordeai.free(aq,"free")
end
local c2=OF.util.local_from_global(aq)
local cR=c2~=nil and gMarioStates[c2]or nil
if cR==nil or cR.pos==nil then return false end
local dx,dz=m.pos.x-cR.pos.x,m.pos.z-cR.pos.z
local bY=G.FREE_REACH+40
if dx*dx+dz*dz>bY*bY then return false,"Too far."end
return OF.hordeai.free(aq,"free")
end
if what=="pound"then
if not OF.util.asks(OF.hordearms,"pound")then return false end
return OF.hordearms.pound(bN,m.pos.x,m.pos.y,m.pos.z)
end
if what=="use"then
local aO=G.USES[tostring(id)]
if aO==nil or type(aO.use)~="function"then return false,"Nothing to use."end
local dx,dz=m.pos.x-(aO.x or 0),m.pos.z-(aO.z or 0)
local bZ=(aO.reach or 150)+40
if dx*dx+dz*dz>bZ*bZ then return false,"Too far."end
local ok,done,why=pcall(aO.use,bN)
if not ok then return false end
if done==true and type(aO.hold)=="function"then
J.holds[bN]={what="use",id=aO.key,at=N(),tick=aO.hold}
end
return done==true,why
end
return false
end
local asked=false
function G.register_ask()
if asked or OF.net==nil or type(OF.net.register_action)~="function"then return asked end
asked=true
OF.net.register_action(G.ASK,"round_move",function(b_,x,y)
if OF.gamemodes.room_by_lead()then
local dD=gNetworkPlayers[b_ or-1]
if dD==nil or x==nil then return false end
OF.gamemodes.hand_to_room("ask",{g=dD.globalIndex,w=tostring(x),i=y})
return true,"asked"
end
return G.hear_ask(b_,x,y)
end)
return true
end
OF.gamemodes.hook("horde",HOOK_ON_MODS_LOADED,function()G.register_ask()end)
local O={down=nil,dead=nil,shieldTo=0,using=nil,
look=nil,round=0,watching=false,seenPhase=nil,roundAt=0,
reviveFrom=nil,reviveNeed=nil,usingAt=nil}
G.me=O
local function bz()
local dE=gNetworkPlayers[0]
return dE~=nil and dE.globalIndex or 0
end
local function am(v)
if gPlayerSyncTable[0]~=nil and gPlayerSyncTable[0][G.LIFE_KEY]~=v then
OF.util.publish_row(0,"ofHzLife",v)
end
end
local P=nil
if type(allocate_mario_action)=="function"then
local ok,id=pcall(allocate_mario_action,(ACT_GROUP_MOVING or 0x040)
|(ACT_FLAG_MOVING or 0x400)|(ACT_FLAG_SHORT_HITBOX or 0x8000)
|(ACT_FLAG_ALLOW_FIRST_PERSON or 0x4000000))
if ok then P=id end
end
G.ACT_DOWNED=P
G.DOWN_DOOR=nil
local function bH()
local d=G.DOWN_DOOR
return d~=nil and type(d.held)=="function"and d.held()==true
end
local function aP(m)
if m.playerIndex==0 and O.down==nil and not bH()then
return set_mario_action(m,ACT_IDLE or 0x0C400201,0)
end
set_mario_animation(m,MARIO_ANIM_CRAWLING or 0x15)
local aQ=tonumber(m.floorHeight)
if aQ~=nil and aQ>-10000 and m.pos.y-aQ>4 then
m.vel.y=math.max((m.vel.y or 0)-4,-75)
m.pos.y=math.max(aQ,m.pos.y+m.vel.y)
m.vel.x,m.vel.z,m.forwardVel=0,0,0
return 0
end
local ox,oy,oz=m.pos.x,m.pos.y,m.pos.z
local b0=math.min(1,(m.intendedMag or 0)/32)
local speed=G.crawl_speed(b0)
if speed==0 then b0=0 end
local dir=m.intendedYaw or m.faceAngle.y
if b0>0.1 then m.faceAngle.y=dir end
m.forwardVel=speed
m.vel.x,m.vel.z=speed*sins(dir),speed*coss(dir)
m.slideVelX,m.slideVelZ=m.vel.x,m.vel.z
local step=perform_ground_step(m)
if step==(GROUND_STEP_LEFT_GROUND or 0)then
m.pos.x,m.pos.y,m.pos.z=ox,oy,oz
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
end
if m.marioObj~=nil then
m.marioObj.header.gfx.angle.y=m.faceAngle.y
local cw=m.marioObj.header.gfx.animInfo
if cw~=nil then cw.animAccel=math.floor(b0*0x10000)end
end
return 0
end
G.act_downed=aP
if P~=nil and type(hook_mario_action)=="function"then
pcall(hook_mario_action,P,{every_frame=aP})
end
function G.sound(id)
if type(id)~="number"then return false end
return OF.gamemodes.round_sound(id)~=nil
end
local function ao(bA)
if O.look==bA then return end
O.look=bA
if OF.util.asks(OF.modifiers,"look_over")and OF.util.asks(OF.modifiers,"look_named")then
OF.modifiers.look_over(bA~=nil and OF.modifiers.look_named(bA)or nil)
end
end
G.dress=ao
function G.go_down(cb)
if not live()or O.down~=nil or O.dead~=nil then return O.down~=nil end
if G.guest==nil and G.plug_pick("save_down")then return true end
O.down=N()
am("d"..tostring(O.down%100000))
local m=gMarioStates[0]
if P~=nil and m~=nil and not cb then set_mario_action(m,P,0)end
if OF.util.asks(OF.shooter,"set_stands_down")then OF.shooter.set_stands_down(G.gun_down)end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("role",OF.lang.t("YOU ARE DOWN"),OF.lang.t("hold on - a team-mate can revive you"),{tone="bad"})
end
G.sound(SOUND_MARIO_ATTACKED)
return true
end
function G.gun_down()
return O.down~=nil or O.dead~=nil
end
local function az(hp)
O.down,O.reviveFrom,O.reviveNeed=nil,nil,nil
local m=gMarioStates[0]
local cy=OF.ragdoll
if m~=nil and P~=nil and(m.action==P
or(G.guest~=nil and cy~=nil and cy.ACTION~=nil and m.action==cy.ACTION))then
set_mario_action(m,ACT_IDLE or 0x0C400201,0)
end
if G.guest~=nil then
if m~=nil then m.health,m.hurtCounter=0x500,0 end
elseif OF.util.asks(OF.arms,"set_health")then
OF.arms.set_health(hp)
end
am("a")
end
function G.revived_here()
if O.down==nil then return false end
az(G.REVIVE_HP)
O.shieldTo=N()+G.SHIELD
G.sound(SOUND_MENU_STAR_SOUND)
if OF.util.asks(OF.notify,"show")then OF.notify.show("You are back up","good")end
return true
end
function G.reviving_here(need)
if O.down==nil or(need or 0)<=0 then
O.reviveFrom,O.reviveNeed=nil,nil
return true
end
O.reviveFrom,O.reviveNeed=N(),need
return true
end
function G.ring_heard(bO,n,t)
local u=O.using
if u==nil or u.what~="revive"or tonumber(u.id)~=bO then return false end
if(n or 0)<=0 or(t or 0)<=0 then
O.ringEnd,O.ringTotal=nil,nil
return true
end
O.ringEnd,O.ringTotal=N()+n,t
return true
end
function G.crawl_speed(c3)
local d=G.DOWN_DOOR
if O.down==nil and d~=nil and type(d.crawl)=="function"then return d.crawl(c3 or 0)end
if O.reviveFrom~=nil then return 0 end
return G.DOWN_SPEED*(c3 or 0)
end
function G.trusted(data)
if OF.gamemodes.from_room(data)then return true end
if G.guest==nil or not OF.util.asks(OF.foes,"decider_gi")then return false end
if data.from==OF.foes.decider_gi()then return true end
return OF.util.asks(OF.foes,"keeper_gi")and data.from==OF.foes.keeper_gi()
end
OF.packet_kind(G.PACKET_REVIVING,{round=true,fields={v="gi",n="int",t="int?"}},function(data)
if not G.trusted(data)then return end
if data.v~=bz()then
if data.t~=nil and G.guest~=nil then G.ring_heard(data.v,data.n,data.t)end
return
end
G.reviving_here(data.n)
end)
OF.packet_kind(G.PACKET_REVIVED,{round=true,fields={v="gi"}},function(data)
if not G.trusted(data)then return end
if data.v~=bz()then return end
G.revived_here()
end)
local function aZ(round)
O.down,O.dead,O.watching=nil,round,false
O.reviveFrom,O.reviveNeed=nil,nil
am("x")
local m=gMarioStates[0]
if m~=nil and P~=nil and m.action==P then
set_mario_action(m,ACT_IDLE or 0x0C400201,0)
end
end
local function aG(dV)
local S=OF.spectate
return OF.util.asks(S,"is_active")and S.is_active()and S.target==dV and not S.free
end
local function a0()
local av=nil
for _,entry in ipairs(G.roster())do
if entry.localIndex~=0 and G.targetable(entry.localIndex)then
if aG(entry.np.globalIndex)then return true end
if OF.util.asks(OF.spectate,"start")and OF.spectate.start(entry.np.globalIndex)then
return true
end
elseif entry.localIndex~=0 and av==nil and G.life(entry.localIndex)=="d"
and OF.gamemodes.role(entry.localIndex)~="out"then
av=entry
end
end
if av~=nil and aG(av.np.globalIndex)then return true end
if av~=nil and OF.util.asks(OF.spectate,"start")and OF.spectate.start(av.np.globalIndex)then
return true
end
return false
end
local function aA()
local S=OF.spectate
if not(OF.util.asks(S,"is_active")and S.is_active())or S.target==nil then return false end
if N()%15~=0 then return true end
local li=OF.util.local_from_global(S.target)
if li==nil or not aC(li)then return false end
if G.targetable(li)then return true end
for _,entry in ipairs(G.roster())do
if entry.localIndex~=0 and entry.localIndex~=li and G.targetable(entry.localIndex)then
return false
end
end
return G.life(li)=="d"
end
G.keep_watching=aA
local function cc()
O.dead,O.watching=nil,false
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()and OF.util.asks(OF.spectate,"stop")then
OF.spectate.stop()
end
OF.gamemodes.set_ghost(false)
local m=gMarioStates[0]
for _,entry in ipairs(G.roster())do
if entry.localIndex~=0 and G.targetable(entry.localIndex)then
local o=gMarioStates[entry.localIndex]
if m~=nil and o~=nil and o.pos~=nil then
m.pos.x,m.pos.y,m.pos.z=o.pos.x+80,o.pos.y,o.pos.z
OF.gamemodes.put_back_body(m,false)
break
end
end
end
if OF.util.asks(OF.arms,"arm")then OF.arms.arm()end
am("a")
end
function G.swiped(d,cS,cT)
if O.down~=nil or O.dead~=nil then return 0 end
if N()<O.shieldTo then return 0 end
d=math.floor(d*G.difficulty()*G.plug_scale("swipe_scale")+0.5)
if not OF.util.asks(OF.arms,"hurt_self")then return 0 end
if not OF.arms.hurt_self(d,OF.lang.t("The horde got you"))then return 0 end
local S=OF.arms.state
if S~=nil and S.dirs~=nil then
table.insert(S.dirs,{x=cS,z=cT,at=N()})
while#S.dirs>4 do table.remove(S.dirs,1)end
end
G.sound(SOUND_GENERAL_SWISH_AIR)
return d
end
function G.use_here(m)
if m==nil or m.pos==nil then return nil end
for _,entry in ipairs(G.roster())do
local db=entry.localIndex
if db~=0 and G.life(db)=="d"then
local o=gMarioStates[db]
if o~=nil and o.pos~=nil then
local dx,dz=o.pos.x-m.pos.x,o.pos.z-m.pos.z
if dx*dx+dz*dz<=G.REVIVE_REACH*G.REVIVE_REACH then
return"revive",entry.np.globalIndex,
OF.lang.fill("Hold @ - revive @","Y",OF.util.short_name(entry.np.name,14))
end
end
end
end
if G.guest~=nil then return nil end
local index=OF.hordeai.window_near(m.pos.x,m.pos.y,m.pos.z,G.REPAIR_REACH)
if index~=nil then
local data=OF.hordeai.latest()
local boards=data.boards[index]or OF.hordemaps.BOARDS
if boards<OF.hordemaps.BOARDS then
return"repair",index,OF.lang.fill("Hold @ - repair the window","Y")
end
end
local keys={}
for key in pairs(G.USES)do keys[#keys+1]=key end
table.sort(keys)
for _,key in ipairs(keys)do
local aR=G.USES[key]
local dx,dz=(aR.x or 0)-m.pos.x,(aR.z or 0)-m.pos.z
local b1=aR.reach or 150
local shows=type(aR.shows)~="function"or aR.shows(0)~=false
if shows and dx*dx+dz*dz<=b1*b1 and math.abs((aR.y or m.pos.y)-m.pos.y)<250 then
local label=type(aR.prompt)=="function"and aR.prompt(0)or aR.prompt
return"use",key,label or OF.lang.fill("Press @","Y")
end
end
return nil
end
G.GUEST_REASK=15
function G.owns_y(m)
if G.guest==nil or m==nil or m.playerIndex~=0 then return false end
if O.down~=nil or(O.using~=nil and O.using.what=="revive")then return true end
return G.use_here(m)=="revive"
end
function G.guest_hold(m)
if G.guest==nil then return false end
local now=N()
if O.using==nil then
local what,id=G.use_here(m)
if what~="revive"then return false end
O.using={what=what,id=id}
O.usingAt,O.askedAt,O.ringEnd,O.ringTotal=now,now,nil,nil
G.guest_ask(what,id)
return true
end
if O.using.what~="revive"then return false end
local c4=OF.util.local_from_global(tonumber(O.using.id)or-1)
if c4==nil or G.life(c4)~="d"then return false end
if now-(O.askedAt or O.usingAt or now)<G.GUEST_REASK then return false end
O.askedAt=now
if OF.foes.decider()then G.hear_ask(0,"revive",O.using.id)else G.guest_ask("revive",O.using.id)end
return true
end
local function bd(m)
local pad=m.controller
if pad==nil then return end
if OF.util.menu_has_screen()then return end
local bf=OF.util.has_flag(pad.buttonDown or 0,G.USE)
local aW=bf and not O.useHeld
if OF.util.asks(OF.arms,"pad_edge")then aW=OF.arms.pad_edge(G.USE)end
O.useHeld=bf
if bf and OF.util.asks(OF.input,"take")then OF.input.take(m,G.USE)end
if aW and O.using==nil then
local what,id=G.use_here(m)
if what~=nil then
O.using={what=what,id=id}
O.usingAt,O.askedAt,O.ringEnd,O.ringTotal=N(),N(),nil,nil
if G.guest~=nil then G.guest_ask(what,id)else OF.util.report(OF.net.host_does(G.ASK,what,id))end
end
elseif bf and G.guest~=nil and not aW then
G.guest_hold(m)
elseif not bf and O.using~=nil then
O.using=nil
if G.guest~=nil then
G.guest_ask("stop",0)
else
local cd=OF.net.host_does(G.ASK,"stop",0)
O.stopAsked=cd
end
end
end
function G.work_pose(m)
if m==nil or m.playerIndex~=0 or O.using==nil or O.down~=nil then return false end
if OF.util.action_group(m.action)~=OF.util.action_group(ACT_GROUP_STATIONARY or 0)then return false end
if O.using.what=="repair"then
set_mario_animation(m,MARIO_ANIM_FIRST_PUNCH or 0x6E)
local aX=m.marioObj~=nil and m.marioObj.header.gfx.animInfo or nil
if aX~=nil and aX.curAnim~=nil and type(aX.curAnim.loopEnd)=="number"
and aX.animFrame>=aX.curAnim.loopEnd-2 then
aX.animFrame=0
G.sound(SOUND_GENERAL_POUND_WOOD_POST)
end
return true
end
if O.using.what=="revive"then
set_mario_animation(m,MARIO_ANIM_CROUCHING or 0x99)
return true
end
return false
end
G.GRIP=6
local bo={}
for _,name in ipairs({"ACT_BRAKING","ACT_DECELERATING"})do
if type(_G[name])=="number"then bo[_G[name]]=true end
end
function G.grip(m)
if m==nil or not bo[m.action or 0]or(m.intendedMag or 0)>=2 then return false end
local v=m.forwardVel or 0
if v<=0 then return false end
v=math.max(0,v-G.GRIP)
m.forwardVel=v
local yaw=m.faceAngle.y or 0
m.vel.x,m.vel.z=v*sins(yaw),v*coss(yaw)
m.slideVelX,m.slideVelZ=m.vel.x,m.vel.z
return true
end
OF.gamemodes.hook("horde",HOOK_MARIO_UPDATE,function(m)
if m~=nil and m.playerIndex==0 and live()then
G.work_pose(m)
if G.life(0)=="a"then G.grip(m)end
end
end)
function G.knife_actor(m,cU,yaw)
if not live()or G.gun_down()then return false end
local id=OF.hordeai.in_front(m,cU+20,yaw)
if id==nil then return false end
return OF.hordeai.note_hit(id,G.KNIFE_DAMAGE*G.plug_scale("knife_scale"),"chest",1,true)==true
end
function G.knife_lunge_target(m,cV,yaw)
if not live()or G.gun_down()then return nil end
local id=OF.hordeai.in_front(m,cV,yaw,0.7)
if id==nil then return nil end
return OF.hordeai.drawn_at(id)
end
function G.knife_kind()
return G.plug_pick("knife_kind")or"knife"
end
function G.frame()
local m=gMarioStates[0]
if m==nil then return end
OF.hordeai.frame()
if OF.util.asks(OF.modifiers,"studio_mode")then OF.modifiers.studio_mode(G.mode.musicStudio,m)end
local phase,round=G.state()
if phase==G.SCAN or phase==G.BREAK then O.sawStart=true end
if phase==G.ACTIVE and not O.sawStart and O.round==0 and O.dead==nil and aC(0)then
O.sawStart,O.round=true,round
aZ(round)
end
if phase==G.ACTIVE and round~=O.round then
O.round,O.roundAt=round,N()
if O.dead~=nil then cc()end
if O.down~=nil then
az(OF.arms~=nil and OF.arms.HEALTH or 100)
O.shieldTo=N()+G.SHIELD
end
if O.using~=nil and O.using.what=="revive"then O.using=nil end
O.reviveFrom,O.reviveNeed=nil,nil
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("round",OF.lang.fill("ROUND @",tostring(round)),nil,{tone="bad"})
end
G.sound(SOUND_GENERAL_BIG_POUND)
end
if phase~=O.seenPhase then
if phase==G.BREAK and O.seenPhase==G.ACTIVE then
G.sound(SOUND_GENERAL2_RIGHT_ANSWER)
end
O.seenPhase=phase
end
if phase==G.OVER and gNetworkPlayers[0]~=nil then
local c5=G.points_of(gNetworkPlayers[0].globalIndex)
if gPlayerSyncTable[0]~=nil and gPlayerSyncTable[0].ofScore~=c5 then
OF.util.publish_row(0,"ofScore",c5)
end
end
if not aC(0)then
ao(nil)
return
end
if O.dead~=nil then
ao(G.ROOM_LOOK)
OF.gamemodes.set_ghost(true)
if not O.watching or not aA()then O.watching=a0()end
return
end
if O.down~=nil then
ao(G.DOWN_LOOK)
if P~=nil and m.action~=P then set_mario_action(m,P,0)end
local left=G.bleed_for(#G.roster())-(N()-O.down)
local up=counts()
if left<=0 or(up==0 and#G.roster()<=1)then aZ(round)end
return
end
ao(G.ROOM_LOOK)
if phase==G.OVER then return end
OF.hordeai.judge_swipes(m)
OF.hordeai.push_out(m)
OF.hordeai.fence(m)
bd(m)
end
function G.stand_down()
if O.down~=nil then az(OF.arms~=nil and OF.arms.HEALTH or 100)end
if O.watching and OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()
and OF.util.asks(OF.spectate,"stop")then
OF.spectate.stop()
end
O.down,O.dead,O.using,O.watching,O.round,O.seenPhase=nil,nil,nil,false,0,nil
O.sawStart=false
O.shieldTo=0
ao(nil)
O.look=nil
if OF.util.asks(OF.modifiers,"look_over")then OF.modifiers.look_over(nil)end
if OF.util.asks(OF.shooter,"set_stands_down")then OF.shooter.set_stands_down(nil)end
if OF.util.asks(OF.modifiers,"studio_mode")then OF.modifiers.studio_mode(nil)end
if OF.hordeai~=nil then OF.hordeai.stand_down()end
G.call_plugs("stand_down")
if gPlayerSyncTable[0]~=nil and gPlayerSyncTable[0][G.LIFE_KEY]~=nil
and gPlayerSyncTable[0][G.LIFE_KEY]~=""then
OF.util.publish_row(0,"ofHzLife","")
end
end
function G.give_gun(key)
local A=OF.arms
if A~=nil and A.WEAPONS[key or""]==nil then
return G.plug_pick("give_item",key)or false
end
if A==nil or A.WEAPONS[key or""]==nil or A.state==nil then return false end
local S=A.state
if S.slots==nil then A.arm()end
local w=A.WEAPONS[key]
local bP={key=key,mag=w.mag,spare=w.spare}
for index,dc in ipairs(S.slots)do
if dc.key==key then
S.slots[index]=bP
S.slot=index
return index
end
end
if S.slots[2]==nil then
S.slots[2]=bP
S.slot=2
else
S.slots[S.slot]=bP
end
S.reloadAt=nil
if S.left~=nil then S.left.reloadAt=nil end
return S.slot
end
function G.refill(key,share)
local A=OF.arms
if A==nil or A.state==nil or A.state.slots==nil then return false end
for _,bB in ipairs(A.state.slots)do
if key==nil or bB.key==key then
local w=A.WEAPONS[bB.key]
bB.spare=math.max(bB.spare,math.floor(w.spare*(share or 1)))
if key~=nil then return true end
end
end
return key==nil
end
local mode={
key="horde",
name="Zombies",
reach=function()local _,round=G.state();return round,"Round"end,
blurb="hold out together against the horde, round after round",
how="Everybody on one side, in first person, against the horde.\n"
.."They come in rounds through the windows.\n"
.."R fires, L aims, X sprints, B is the knife.\n"
.."The Pair of Jacks has no sights: L fires the left gun, R the right.\n"
.."Hold Y at a window to put its boards back.\n"
.."Hits, kills and boards pay points to spend.\n"
.."Y at a door pays a share - the lobby opens it together.\n"
.."Down at no health: Y by a team-mate revives them.\n"
.."Down too long and you watch until the next round.\n"
.."It ends when the last of you is down.",
minPlayers=1,
music=SEQ_LEVEL_SPOOKY,
musicStudio={speed=0.5,keys=-2,pitch=-2},
defaultLimit=0,
teams=false,
caps={tiebreak=false},
tagRule="ffa",
noAnnounce=true,
saysOut=true,
outWord="DEAD",
armsKit=true,
armsNoPlayers=true,
cheatsGiven={sniper=function()return 2 end},
forcedFirstPerson=true,
shooterMoves=true,
knife_actor=function(m,cW,yaw)return G.knife_actor(m,cW,yaw)end,
mantle_refused=function(m,x,y,z)
local _=m
return OF.hordeai.window_zone(x,y,z)~=nil
end,
knife_kind=function()return G.knife_kind()end,
room={sweep={"cannons","pickups","enemies","bosses","projectiles"},
rules={interactions=PLAYER_INTERACTIONS_SOLID or 1,knockback=1}},
mods="view=5",
hackOk=true,
maps={},
mainCourses=true,
levelsOnly=true,
levelsIn={},
options={
{key="startat",name="First round",
help="skip the first rounds for a lobby that knows the horde",
choices={
{key="one",name="round one",help="the whole climb"},
{key="five",name="round five",help="runners already in the mix"},
{key="ten",name="round ten",help="tough and fast from the start"},
}},
{key="difficulty",name="How hard a swipe lands",
help="the weight of every zombie's hit",
choices={
{key="normal",name="normal",help="two swipes in a row put you down"},
{key="calm",name="calm",help="a little lighter - for a first game"},
{key="brutal",name="brutal",help="heavier - every mistake costs you"},
}},
{key="cap",name="How many at once",
help="most zombies alive at once; more each round",
choices={
{key="twentyfour",name="twenty-four",help="the usual horde"},
{key="twelve",name="twelve",help="a small horde, for a slow machine or a slow wire"},
{key="eighteen",name="eighteen",help="a lighter horde"},
{key="thirty",name="thirty",help="a big horde - heavy for a full lobby"},
{key="thirtysix",name="thirty-six",help="the most - only for strong machines"},
}},
},
}
G.mode=mode
function mode.arms_class()
return{key="horde",name="Survivor",primary="pistol",primarySpare=24,move=1}
end
function mode.arms_targets()
if not live()then return nil end
return OF.hordeai.shot_targets()
end
function mode.arms_hit_actor(id,cA,dd,cB,cX)
local _=cB
if not live()or G.gun_down()then return false end
return OF.hordeai.note_hit(id,cA,dd,cX,false)
end
function mode.arms_down(de)
local _=de
return G.go_down()
end
function mode.weapon(cC)
if G.life(cC)~="a"then return nil end
if OF.util.asks(OF.arms,"shape_of")then return OF.arms.shape_of(cC)or"pistol"end
return"pistol"
end
function mode.setup(players,ce)
local _=ce
OF.gamemodes.set_round_clock(0)
for _,entry in ipairs(players or{})do
OF.gamemodes.set_role(entry.localIndex,"playing")
end
J.points,J.stats,J.caps,J.holds,J.downs={},{},{},{},{}
J.said=nil
OF.util.publish(G.POINTS_KEY,"")
end
local function bQ()
local points={}
for _,entry in ipairs(G.roster())do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil then points[#points+1]={x=m.pos.x,y=m.pos.y,z=m.pos.z}end
end
return points
end
G.feet=bQ
function G.hand_begin()
J.begun=true
J.points,J.stats,J.caps,J.holds,J.downs={},{},{},{},{}
J.revivedAt,J.said,J.finishText,J.finishBest={},nil,nil,nil
J.phaseAt=N()
J.roll=(OF.packet_round()or 1)%2147483648
J.lastWindow,J.sides,J.used,J.starveFrom=nil,nil,nil,nil
OF.hordeai.forget()
OF.hordemaps.scan_from(bQ())
T(G.SCAN,0,0)
end
function mode.on_start()
G.stand_down()
if OF.util.asks(OF.hordeshow,"prefetch")then OF.hordeshow.prefetch()end
J.begun=false
if OF.gamemodes.room_hand()then OF.gamemodes.room_run(G.hand_begin)end
end
function mode.cleanup()
G.stand_down()
OF.hordemaps.clear_published()
OF.hordemaps.forget()
J.holds,J.downs={},{}
J.said,J.begun=nil,false
if OF.util.is_host()then
OF.util.publish(G.STATE_KEY,nil)
OF.util.publish(G.POINTS_KEY,nil)
end
end
function mode.update()
if not live()then return end
G.frame()
G.call_plugs("frame")
end
function mode.scenery()
if not live()or O.dead==nil then return end
if OF.util.can_play(0)then return end
G.frame()
G.call_plugs("frame")
end
function mode.host_update()
if not live()then return end
G.host_frame()
G.call_plugs("host_frame")
end
function mode.late_join(bC)
if not OF.util.is_host()then return nil end
local dF=gNetworkPlayers[bC]
local bh=dF~=nil and dF.globalIndex or nil
if bh~=nil and OF.gamemodes.room_by_lead()then
OF.gamemodes.hand_to_room("late",{g=bh})
return"playing"
end
if bh~=nil then
J.points[bh],J.stats[bh],J.caps[bh],J.downs[bh],J.holds[bh]=nil,nil,nil,nil,nil
if J.revivedAt~=nil then J.revivedAt[bh]=nil end
R()
if OF.util.asks(OF.hordearms,"forget_seat")then OF.hordearms.forget_seat(bh)end
end
return"playing"
end
mode.seat={
score="none",
take=function(bD)
local g=OF.gamemodes.global_of(bD)
if g==nil then return nil end
if OF.util.is_host()and OF.gamemodes.room_by_lead()then
local kept={points=G.points_of(g)}
OF.gamemodes.hand_to_room("late",{g=g})
return kept
end
local kept={points=J.points[g],stats=J.stats[g],caps=J.caps[g]}
J.points[g],J.stats[g],J.caps[g],J.downs[g],J.holds[g]=nil,nil,nil,nil,nil
if J.revivedAt~=nil then J.revivedAt[g]=nil end
return kept
end,
give=function(bE,kept,cD)
if not OF.util.is_host()then return end
local g=OF.gamemodes.global_of(bE)
if g==nil then return end
if OF.gamemodes.room_by_lead()then
if cD=="back"and type(kept)=="table"and type(kept.points)=="number"then
OF.gamemodes.hand_to_room("back",{g=g,p=kept.points})
end
return
end
if cD=="back"and type(kept)=="table"then
J.points[g],J.stats[g],J.caps[g]=kept.points,kept.stats,kept.caps
R()
end
end,
}
function mode.terms()
return OF.lang.t("survive the rounds together")
end
function mode.controls_lines()
if O.dead~=nil then return{OF.lang.t("Dead: back in at the next wave")}end
if O.down~=nil then return{OF.lang.t("Stick - crawl to your team")}end
local aY,aL=OF.lang.t("Hold L - aim down the sights"),OF.lang.t("R - fire, from the hip too")
if OF.util.asks(OF.arms,"trigger_lines")then aY,aL=OF.arms.trigger_lines(aY,aL)end
return{
aY,
aL,
OF.lang.t("B - the knife"),
OF.lang.t("X - sprint"),
OF.lang.t("Hold Y - repair a window, revive a team-mate"),
OF.lang.t("Z - crouch, hold: prone"),
}
end
local aj={left={},right={}}
function mode.cluster()
local H=OF.hud
if H==nil or H.C==nil or OF.gamemodes.is_waiting()then return nil end
local _,round=G.state()
local L,dL=aj.left,aj.right
L.label,L.score,L.colour,L.shape=string.upper(OF.lang.t("Round")),math.max(1,round),
H.C.bad or H.C.ink,"down"
dL.label,dL.score,dL.colour,dL.shape=string.upper(OF.lang.t("Points")),G.points_of(bz()),
H.C.accent or H.C.ink,"circle"
aj.target,aj.you,aj.leader=nil,nil,nil
return aj
end
function G.revive_ring()
local u=O.using
if u==nil or u.what~="revive"or O.usingAt==nil then return nil end
local dG=OF.util.local_from_global(tonumber(u.id)or-1)
if dG==nil or G.life(dG)~="d"then return nil end
if G.guest~=nil then
if O.ringEnd==nil or(O.ringTotal or 0)<=0 then return 0 end
return math.max(0,math.min(1,1-(O.ringEnd-N())/O.ringTotal))
end
return math.max(0,math.min(1,(N()-O.usingAt)/math.max(1,G.revive_for(1))))
end
local function aH(b2,df,dg,m)
if G.revive_ring()~=nil then
local dh=G.revive_ring()
if type(b2.arc)=="function"then b2.arc(df/2,dg/2,40,dh,6,"accent",230)end
b2.text_centred(OF.lang.t("reviving - keep holding"),df/2,dg*0.68,"body","ink",240)
return
end
local what,_,label=G.use_here(m)
if what==nil or label==nil then return end
b2.text_centred(label,df/2,dg*0.68,"body","ink",240)
end
local function a_(bg,cE,cF)
local left=G.bleed_for(#G.roster())-(N()-(O.down or 0))
local di=math.max(0,left)/G.bleed_for(#G.roster())
if type(bg.arc)=="function"then bg.arc(cE/2,cF/2,46,di,6,"bad",220)end
bg.text_centred(OF.lang.t("DOWN"),cE/2,cF/2-80,"heading","bad",255)
if O.reviveFrom~=nil and(O.reviveNeed or 0)>0 then
local dj=math.min(1,(N()-O.reviveFrom)/O.reviveNeed)
if type(bg.arc)=="function"then bg.arc(cE/2,cF/2,34,dj,6,"good",230)end
bg.text_centred(OF.lang.t("you are being revived - stay still"),cE/2,cF/2+80,"body","good",240)
return
end
bg.text_centred(OF.lang.t("crawl to your team - they can revive you"),cE/2,cF/2+80,"body","ink",230)
end
local function aw(dH,dW,dY)
local y=90
for _,entry in ipairs(G.roster())do
if entry.localIndex~=0 and G.life(entry.localIndex)=="d"then
dH.text_centred(OF.lang.fill("@ is down",OF.util.name_safe(entry.np.name)),dW/2,y,"body","bad",240)
y=y+22
end
end
end
function mode.hud()
local aS=OF.hud
if aS==nil or aS.blocked()then return end
local sw,sh=aS.screen()
local phase,_,left=G.state()
local m=gMarioStates[0]
G.call_plugs("hud",aS,sw,sh,phase)
if phase==G.OVER then return end
if phase==G.SCAN then
if OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("horde",OF.lang.t("The horde gathers"),{prio=60,tone="bad"})
end
return
end
aw(aS,sw,sh)
if phase==G.BREAK and left==0 then
aS.text_centred(OF.lang.t("the next round is coming"),sw/2,sh*0.22,"body","ink2",200)
end
if O.dead~=nil then
OF.gamemodes.out_banner("You bled out - back next round")
return
end
if O.down~=nil then
a_(aS,sw,sh)
return
end
aH(aS,sw,sh,m)
for _,fn in ipairs(G.HUD_PARTS)do pcall(fn,aS,sw,sh)end
end
G.HUD_PARTS=G.HUD_PARTS or{}
G.PACKET_GASK="hzgask"
function G.borrow(b3,cG)
if b3==nil then
if G.guest~=nil then
if O.down~=nil then
if cG and type(G.guest_bleed)=="function"then G.guest_bleed()else az(100)end
end
O.using,O.reviveFrom,O.reviveNeed,O.letDie=nil,nil,nil,nil
if OF.util.asks(OF.shooter,"set_stands_down")then OF.shooter.set_stands_down(nil)end
if O.look~=nil then ao(nil)end
if gPlayerSyncTable[0]~=nil and gPlayerSyncTable[0][G.LIFE_KEY]~=nil
and gPlayerSyncTable[0][G.LIFE_KEY]~=""then
OF.util.publish_row(0,"ofHzLife","")
end
J.holds,J.downs,J.carry={},{},nil
G.guest,G.wasKeeper=nil,false
end
return true
end
if G.guest~=nil then
G.guest.who=b3.who
return true
end
if running()or type(b3.who)~="function"then return false end
G.guest=b3
J.holds,J.downs={},{}
return true
end
local ag={}
for _,name in ipairs({"ACT_STANDING_DEATH","ACT_DEATH_ON_BACK","ACT_DEATH_ON_STOMACH",
"ACT_ELECTROCUTION","ACT_SUFFOCATION"})do
local id=_G[name]
if type(id)=="number"then ag[id]=true end
end
G.HEALTH_DEATHS=ag
function G.catch_dying(m,cH)
if G.guest==nil or P==nil or m==nil or m.playerIndex~=0 or O.letDie then return nil end
if ag[cH]~=true then return nil end
if O.down==nil and not G.go_down(true)then return nil end
if O.down==nil then return nil end
m.health,m.hurtCounter,m.healCounter=0x180,0,0
m.vel.x,m.vel.z,m.forwardVel=0,0,0
return P
end
local function ah(m)
local b4=m~=nil and m.area~=nil and m.area.camera or nil
if b4~=nil and(b4.cutscene or 0)~=0 then
b4.cutscene=0
OF.util.optional("soft_reset_camera",nil,b4)
end
end
G.drop_death_camera=ah
function G.catch_death(m)
if G.guest==nil or m==nil or m.playerIndex~=0 or O.letDie then return false end
if O.down==nil then G.go_down()end
if O.down==nil then return false end
m.health,m.hurtCounter=0x180,0
ah(m)
return true
end
local function aI()
local m=gMarioStates[0]
O.down,O.reviveFrom,O.reviveNeed=nil,nil,nil
O.letDie,O.letDieAt=true,N()
am("")
if OF.util.asks(OF.shooter,"set_stands_down")then OF.shooter.set_stands_down(nil)end
if m~=nil then
m.health,m.hurtCounter=0xFF,0
if ACT_STANDING_DEATH~=nil then set_mario_action(m,ACT_STANDING_DEATH,0)end
end
end
G.guest_bleed=aI
function G.guest_frame()
if G.guest==nil then return end
local m=gMarioStates[0]
if m==nil then return end
if O.letDie and N()-(O.letDieAt or 0)>150 then O.letDie=nil end
if O.down~=nil then
ao(G.DOWN_LOOK)
if P~=nil and m.action~=P then set_mario_action(m,P,0)end
m.health,m.hurtCounter=math.max(m.health or 0,0x180),0
local roster=G.roster()
local up=0
for _,entry in ipairs(roster)do
if entry.localIndex~=0 and G.targetable(entry.localIndex)then up=up+1 end
end
local left=G.bleed_for(#roster)-(N()-O.down)
if left<=0 or(up==0 and#roster<=1)then aI()end
return
end
if G.life(0)~="a"and G.life(0)~="d"then return end
bd(m)
G.work_pose(m)
end
G.PACKET_GCARRY="hzgcarry"
G.CARRY_FOR=300
function G.hand_over_revives()
local to=OF.util.local_from_global(OF.foes.keeper_gi())
local now,bR=N(),0
if to~=nil and to~=0 then
for cI,d in pairs(J.downs)do
if d.reviveAt~=nil then
OF.util.send_to_player(to,{ofp=G.PACKET_GCARRY,v=cI,e=math.max(0,now-d.reviveAt)})
bR=bR+1
end
end
end
J.holds,J.downs={},{}
return bR
end
function G.carry_heard(bS,cf)
J.carry=J.carry or{}
J.carry[bS]={e=math.max(0,math.floor(cf or 0)),at=N()}
return true
end
OF.packet_kind(G.PACKET_GCARRY,{fields={v="gi",e="int",from="gi"}},function(data)
if not G.trusted(data)and not(OF.util.asks(OF.foes,"gi_here")and OF.foes.gi_here(data.from))then return end
G.carry_heard(data.v,data.e)
end)
function G.guest_host_frame()
if G.guest==nil then return end
if not G.keeper()then
if G.wasKeeper then
G.wasKeeper=false
G.hand_over_revives()
end
return
end
G.wasKeeper=true
ap()
ay()
end
function G.guest_ask(what,id)
if OF.foes.decider()then
OF.util.report(G.hear_ask(0,what,id))
return true
end
local u=OF.util
if type(u.send_to_player)~="function"then return false end
local to=u.local_from_global(OF.foes.keeper_gi())
if to==nil or to==0 then return false end
return u.send_to_player(to,{ofp=G.PACKET_GASK,w=tostring(what),id=math.floor(tonumber(id)or 0)})
end
OF.packet_kind(G.PACKET_GASK,{fields={w="str",id="int",from="gi",by="gi?"}},function(data)
if G.guest==nil then return end
local cY=data.by or data.from
if not OF.foes.decider()then
if data.by~=nil then return end
local to=OF.util.local_from_global(OF.foes.keeper_gi())
if to==nil or to==0 or OF.foes.keeper_gi()==data.from then return end
OF.util.send_to_player(to,{ofp=G.PACKET_GASK,w=data.w,id=data.id,by=data.from})
return
end
local dl=OF.util.local_from_global(cY)
if dl~=nil and dl~=0 then G.hear_ask(dl,data.w,data.id)end
end)
function G.guest_hud(bp)
if G.guest==nil or bp==nil or type(bp.screen)~="function"then return end
local dm,dn=bp.screen()
aw(bp,dm,dn)
if O.down~=nil then
a_(bp,dm,dn)
return
end
aH(bp,dm,dn,gMarioStates[0])
end
mode.contract={
syncKeys={"ofM_HzPts","ofM_HzState"},
death="fake",
respawn="world",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Points","Downs"},
controls={
{button="R",text="Fire"},
{button="L",text="Aim"},
{button="B",text="Knife"},
{button="Hold Y",text="Board up, open, revive"},
},
rules="Hold out together against the horde, round after round. It ends when the last of you is down.",
}
G.HAND_PARTS={"hordemaps","hordeai","hzwarden","hordearms","hordekinds","hzworld","hzrimeholt"}
function G.hand_save()
local st={hs={}}
for k,v in pairs(J)do st.hs[k]=v end
st.hs.said=nil
for _,name in ipairs(G.HAND_PARTS)do
local part=OF[name]
if part~=nil and type(part.hand_save)=="function"then st[name]=part.hand_save()end
end
return st
end
function G.hand_load(dI,c6)
OF.gamemodes.hand_refill(J,dI.hs)
J.said,J.begun=nil,true
for _,name in ipairs(G.HAND_PARTS)do
local part=OF[name]
if part~=nil and type(part.hand_load)=="function"then part.hand_load(dI[name]or{},c6)end
end
if c6=="backup"then
for _,entry in ipairs(G.roster())do
local dJ=entry.np.globalIndex
local cJ=gGlobalSyncTable[G.POINTS_KEY]
local v=type(cJ)=="string"and string.match(cJ,"%f[%d]"..tostring(dJ)..":(%d+)")or nil
if v~=nil then J.points[dJ]=tonumber(v)end
end
end
end
function G.hand_adopt()
local phase,round,left=G.state()
OF.hordeai.forget()
OF.hordemaps.scan_from(bQ())
J.begun,J.said=true,nil
J.points,J.stats,J.caps,J.holds,J.downs={},{},{},{},{}
for _,entry in ipairs(G.roster())do
J.points[entry.np.globalIndex]=G.points_of(entry.np.globalIndex)
end
local now=N()
J.phaseAt,J.spawnAt,J.lastKillAt,J.ptsAt=now,now+30,now,now
if phase==G.ACTIVE then
local b5=0
if OF.hordeai.latest~=nil then
local data=OF.hordeai.latest()
b5=data~=nil and tonumber(data.alive)or 0
end
T(G.ACTIVE,round,left+(b5 or 0))
elseif phase==G.BREAK then
J.breakUntil=now+G.BREAK_FIRST
T(G.BREAK,round,0)
else
T(G.SCAN,round,0)
end
if OF.hzworld~=nil and type(OF.hzworld.hand_load)=="function"then OF.hzworld.hand_load({},"backup")end
end
local function bi(tag,f)
local g=tonumber(f.g)
local dp=g~=nil and OF.util.local_from_global(g)or nil
if dp==nil then return end
if tag=="hit"then
OF.hordeai.hear_hits(dp,f.b)
elseif tag=="ask"then
local ok,why=G.hear_ask(dp,f.w,f.i)
if not ok and why~=nil then OF.gamemodes.room_refuse(g,why)end
elseif tag=="late"then
J.points[g],J.stats[g],J.caps[g],J.downs[g],J.holds[g]=nil,nil,nil,nil,nil
if J.revivedAt~=nil then J.revivedAt[g]=nil end
R()
if OF.util.asks(OF.hordearms,"forget_seat")then OF.hordearms.forget_seat(g)end
elseif tag=="back"then
J.points[g]=tonumber(f.p)
R()
end
end
function mode.host_keep()
if not OF.gamemodes.room_by_lead()or not live()then return end
local phase=G.state()
for _,entry in ipairs(G.roster())do
local cK=G.life(entry.localIndex)
local role=OF.gamemodes.role(entry.localIndex)
if cK=="x"and role~="out"and phase~=G.BREAK then
OF.gamemodes.set_role(entry.localIndex,"out")
elseif cK=="a"and role=="out"then
OF.gamemodes.set_role(entry.localIndex,"playing")
end
end
end
mode.leadPin={
hand=true,
backup=600,
keys=function()
local list={G.STATE_KEY,G.POINTS_KEY}
local function add(t,...)
if t==nil then return end
for _,k in ipairs({...})do
if t[k]~=nil then list[#list+1]=t[k]end
end
end
add(OF.hordearms,"KIT_KEY","PERK_KEY","METER_KEY")
add(OF.hordekinds,"SPEC_KEY","SPIT_KEY")
add(OF.hordeshow,"SUM_KEY","SUM2_KEY")
add(OF.hordemaps,"WIN_KEY")
add(OF.hzworld,"STATE_KEY","STATE_KEY2","WORKS_KEY")
add(OF.hzrimeholt,"STATE_KEY")
return list
end,
relays=function()
local list={G.PACKET_REVIVING,G.PACKET_REVIVED}
if OF.hordearms~=nil and OF.hordearms.PACKET_UP~=nil then list[#list+1]=OF.hordearms.PACKET_UP end
if OF.hzworld~=nil and OF.hzworld.PACKET_GIVE~=nil then list[#list+1]=OF.hzworld.PACKET_GIVE end
return list
end,
fan=function(key,cL)
if key==OF.hordeai.STREAM_KEY then return OF.hordeai.fan(cL)end
return nil
end,
save=function()return G.hand_save()end,
load=function(dX,dK)return G.hand_load(dX,dK)end,
adopt=function()return G.hand_adopt()end,
handed=bi,
}
function mode.end_stat(key,i)
if key=="Points"then return OF.util.score(i)end
if key=="Downs"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
