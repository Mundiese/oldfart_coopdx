OF=OF or{}
OF.gm_orbfeast=OF.gm_orbfeast or{}
local G=OF.gm_orbfeast
local K={}
G.K=K
K.KEY="orbfeast"
K.POINTER_FULL=160
K.ROLE="feasting"
K.ARENA_KEY="ofM_OrbArena"
K.ROW="ofOrb"
K.FED="ofOrbFed"
K.START=12
K.START_ORB={12}
K.RADIUS=18
K.SPEED,K.SLOW,K.SPEED_MIN=34,0.24,9
K.EAT_RATIO=1.2
K.EAT_COVER=0.35
K.SHIELD_SECONDS=2.5
K.BITE="ofOrbBite"
K.BITE_GAP=6
K.BITE_FRESH=1.5
K.BITE_TRUST=420
K.BITE_GROWN,K.BITE_GROWN_PLUS=1.15,20
K.BITE_SLACK,K.BITE_LAG,K.BITE_SLACK_MOST=30,5,220
K.RESPAWN_SECONDS=2.5
K.PIECES_MAX=8
K.SPLIT_MIN=36
K.LUNGE,K.LUNGE_PER,K.LUNGE_SECONDS=250,3.0,0.5
K.LUNGE_TAU=0.14
K.DRIFT=0.8
K.MERGE_SECONDS,K.MERGE_PER,K.MERGE_MOST=10,0.012,22
K.SPLIT_COOL=12
K.BITE_MIN,K.BITE_COST,K.BITE_VALUE,K.BITE_REACH,K.BITE_COOL=40,14,11,420,5
K.THORN_RADIUS=150
K.THORN_MASS=90
K.THORN_COOL=45
K.WASTE_FROM,K.WASTE=150,0.002
K.FIELD_BASE,K.FIELD_PER=2600,500
K.SIZES={normal=1,small=0.8,large=1.25}
K.PELLETS_BASE,K.PELLETS_PER=140,22
K.PELLET_SHARES={normal=1,rich=1.4,sparse=0.65}
K.PELLET_PERIOD=18
K.PELLET_RADIUS=13
K.THORNS_BASE,K.THORNS_PER=4,0.5
K.GOALS={off=0,m300=300,m600=600,m1000=1000}
K.ROW_EVERY=10
K.FED_EVERY=6
K.SPAN_BASE,K.SPAN_PER=620,3.4
K.SPAN_EASE=0.08
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
function G.now()
local modes=OF.gamemodes
return modes~=nil and modes.since_start~=nil and modes.since_start()or 0
end
function G.radius(cf)
return K.RADIUS*math.sqrt(math.max(0,cf or 0))
end
function G.speed(cg)
local m=math.max(K.START,cg or K.START)
return math.max(K.SPEED_MIN,K.SPEED*(m/K.START)^-K.SLOW)
end
function G.swallows(a,b,ch)
if a<b*K.EAT_RATIO then return false end
return ch<G.radius(a)-G.radius(b)*K.EAT_COVER
end
function G.field_half(players,pick)
local n=math.max(2,math.min(16,players or 2))
return math.floor((K.FIELD_BASE+K.FIELD_PER*math.sqrt(n))*(K.SIZES[pick or"normal"]or 1)+0.5)
end
function G.pellet_slots(players,pick)
local n=math.max(2,math.min(16,players or 2))
return math.min(OF.flat.K.SLOTS_MAX,
math.floor((K.PELLETS_BASE+K.PELLETS_PER*n)*(K.PELLET_SHARES[pick or"normal"]or 1)))
end
function G.thorn_count(players)
local n=math.max(2,math.min(16,players or 2))
return math.floor(K.THORNS_BASE+K.THORNS_PER*n)
end
K.ACT=at_load("allocate_shared_action",ACT_GROUP_MOVING|ACT_FLAG_MOVING)
function G.rolling(m)
return m~=nil and K.ACT~=nil and OF.act.of(m)==K.ACT
end
local me={}
G.me=me
local N={}
G.seen=N
function G.forget()
me.pieces={}
me.splitAt,me.splitYaw,me.old=-100,0,1
me.born,me.deadAt,me.lives=0,nil,0
me.dirX,me.dirZ,me.push=0,-1,0
me.wantSplit,me.wantBite=false,false
me.splitFrame,me.biteFrame,me.thornFrame=-100,-100,-100
me.frame,me.seq,me.rowAt,me.rowSaid=0,0,-100,nil
me.fedSeq,me.fedAt,me.fedQueue=0,-100,{}
me.biteSeq,me.biteAt=0,-100
me.started,me.spot,me.eaten,me.peak=false,nil,0,0
me.span,me.camX,me.camZ=nil,nil,nil
N.fed,N.orbs,N.shown,N.at,N.bites={},{},{},{},{}
N.fedFrom,N.fedRound=nil,nil
N.rows,N.seats,N.seatsAt={},nil,nil
N.thorns,N.thornsFor=nil,nil
N.leader=nil
end
G.forget()
function G.total(pieces)
local bS=0
for _,m in ipairs(pieces or me.pieces)do bS=bS+m end
return bS
end
function G.arena()
return OF.flat.arena(K.ARENA_KEY)
end
function G.in_room(a4)
return OF.flat.stands_here(G.arena(),a4)
end
K.SEAT_ROLES={[K.ROLE]=true}
function G.seats()
if N.seats==nil or N.seatsAt~=me.frame then
N.seats,N.seatsAt=OF.flat.seats(K.SEAT_ROLES),me.frame
end
return N.seats
end
function G.colour_of(a2)
return OF.flat.colour_of(G.seats(),a2)
end
function G.start_spot(a3,a)
a=a or G.arena()
if a==nil then return nil end
local list=G.seats()
local ci=OF.flat.seat_of(list,a3)or 1
local n=math.max(1,#list)
local bC=((a.seed or 0)%360)*math.pi/180+(ci-1)*2*math.pi/n
return{x=a.x+math.cos(bC)*a.reach*0.62,y=a.y,z=a.z+math.sin(bC)*a.reach*0.62}
end
function G.thorns(a)
a=a or G.arena()
if a==nil then return{}end
if N.thorns~=nil and N.thornsFor==a.seed then return N.thorns end
local list={}
if OF.gamemodes.option_now("thorns")~="off"then
local bT=OF.flat
local k=0
while#list<G.thorn_count(a.n)and k<200 do
k=k+1
local x=a.x+(bT.unit(a.seed,k,9001)*2-1)*(a.reach-300)
local z=a.z+(bT.unit(a.seed,k,9002)*2-1)*(a.reach-300)
local cj=math.abs(math.sqrt((x-a.x)^2+(z-a.z)^2)-a.reach*0.62)
local clear=cj>420
for _,t in ipairs(list)do
if(t.x-x)^2+(t.z-z)^2<700^2 then clear=false end
end
if clear then list[#list+1]={x=x,z=z}end
end
end
N.thorns,N.thornsFor=list,a.seed
return list
end
function G.layout(aA,yaw,bN,old,now,out)
out=out or{}
local n=#aA
for i=n+1,#out do out[i]=nil end
if n==0 then return out end
local r1=G.radius(aA[1])
local bk=(now or 0)-(bN or-100)
local cS,sz=math.sin(yaw or 0),-math.cos(yaw or 0)
for i=1,n do
local p=out[i]
if p==nil then
p={}
out[i]=p
end
local r=G.radius(aA[i])
local dx,dz=0,0
if i>1 then
local a=(yaw or 0)+(i-2)*2*math.pi/(n-1)
local d=(r1+r)*0.9
dx,dz=math.sin(a)*d,-math.cos(a)*d
end
if i>(old or n)and bk>=0 and bk<K.LUNGE_SECONDS+K.DRIFT*6 then
local e
if bk<K.LUNGE_SECONDS then
e=(1-math.exp(-bk/K.LUNGE_TAU))/(1-math.exp(-K.LUNGE_SECONDS/K.LUNGE_TAU))
else
e=math.exp(-(bk-K.LUNGE_SECONDS)/K.DRIFT)
end
local bD=(K.LUNGE+K.LUNGE_PER*r)*e
dx,dz=dx+cS*bD,dz+sz*bD
end
p.dx,p.dz,p.r,p.m=dx,dz,r,aA[i]
end
return out
end
function G.spread(parts)
local bU=0
for _,p in ipairs(parts)do
local d=math.sqrt(p.dx*p.dx+p.dz*p.dz)+p.r
if d>bU then bU=d end
end
return bU
end
function G.pack_row(round,seq,yaw,bO,old,ck,pieces)
local a5={}
for i,m in ipairs(pieces)do a5[i]=string.format("%.0f",math.floor(m+0.5))end
return string.format("%.0f %.0f %.0f %.2f %.0f %.2f %s",round,seq,
math.floor((yaw or 0)*180/math.pi+0.5),bO or-100,old or 1,ck or 0,
#a5>0 and table.concat(a5,",")or"-")
end
function G.unpack_row(text)
if type(text)~="string"then return nil end
local round,seq,yaw,bP,old,cl,list=
string.match(text,"^(%-?%d+) (%d+) (%-?%d+) (%-?[%d%.]+) (%d+) (%-?[%d%.]+) (%S+)$")
if round==nil then return nil end
local aB={}
if list~="-"then
for word in string.gmatch(list,"%d+")do
if#aB<K.PIECES_MAX then aB[#aB+1]=math.max(1,math.min(99999,tonumber(word)))end
end
end
return{round=tonumber(round),seq=tonumber(seq),yaw=tonumber(yaw)*math.pi/180,
splitAt=tonumber(bP),old=tonumber(old),born=tonumber(cl),masses=aB}
end
local function aI()
return OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()==true
and me.started==true and#me.pieces>0
end
function G.adopt_score()
local had=math.floor(tonumber(OF.util.row_score(gPlayerSyncTable[0]))or 0)
if G.scoreSaid~=nil and had>G.scoreSaid then
local bV=had-G.scoreSaid
if aI()then
me.pieces[1]=math.min(99999,me.pieces[1]+bV)
me.rowSaid=nil
else
G.bonus=(G.bonus or 0)+bV
end
end
G.scoreSaid=had
end
function G.publish(force)
if not force and me.frame-me.rowAt<K.ROW_EVERY then return false end
local round=OF.packet_round~=nil and OF.packet_round()or 0
local bW=G.pack_row(round,0,me.splitYaw,me.splitAt,me.old,me.born,me.pieces)
if not force and bW==me.rowSaid then return false end
me.seq=me.seq+1
me.rowSaid,me.rowAt=bW,me.frame
OF.util.publish_row(0,K.ROW,G.pack_row(round,me.seq,me.splitYaw,me.splitAt,me.old,me.born,me.pieces))
G.adopt_score()
local total=math.floor(G.total()+0.5)+(G.bonus or 0)
local row=gPlayerSyncTable[0]
if row~=nil and row.ofScore~=total then
local bn=G.goal()
if bn>0 and total>=bn and OF.util.row_score(row)<bn and not OF.teams.in_play()then
OF.gamemodes.stamp_home()
end
OF.util.publish_row(0,"ofScore",total)
end
G.scoreSaid=total
return true
end
function G.orb_of(ak)
local row=gPlayerSyncTable[ak]
local text=row~=nil and row[K.ROW]or nil
local kept=N.rows[ak]
if kept==nil or kept.text~=text then
kept={text=text,got=G.unpack_row(text)}
N.rows[ak]=kept
end
local got=kept.got
if got==nil then return nil end
local round=OF.packet_round~=nil and OF.packet_round()or got.round
if got.round~=round then return nil end
return got
end
function G.snapshot()
local a=G.arena()
local ax=N.orbs
for cT in pairs(ax)do ax[cT].live=false end
if a==nil then return ax end
local now=G.now()
local live=OF.gamemodes.state()==OF.gamemodes.ACTIVE
for _,entry in ipairs(OF.util.connected_players())do
local i,cC=entry.localIndex,entry.np
if OF.gamemodes.role(i)==K.ROLE and OF.flat.stands_here(a,i)then
local m=gMarioStates[i]
local ae,yaw,aF,old,a6
if i==0 and me.started then
ae,yaw,aF,old,a6=me.pieces,me.splitYaw,me.splitAt,me.old,me.born
elseif i~=0 then
local got=G.orb_of(i)
if got~=nil then
ae,yaw,aF,old,a6=got.masses,got.yaw,got.splitAt,got.old,got.born
end
end
if ae==nil and not live then ae,a6=K.START_ORB,0 end
if ae~=nil and#ae>0 and m~=nil and m.pos~=nil then
local cm=cC.globalIndex
local o=ax[cm]
if o==nil then
o={parts={},shown={}}
ax[cm]=o
end
o.px,o.pz=o.x or m.pos.x,o.z or m.pos.z
if o.live==nil or math.abs(o.px-m.pos.x)+math.abs(o.pz-m.pos.z)>600 then
o.px,o.pz=m.pos.x,m.pos.z
end
o.x,o.z=m.pos.x,m.pos.z
G.layout(ae,yaw,aF,old,now,o.parts)
o.r,o.g,o.b=G.colour_of(cm)
o.name=OF.util.short_name(OF.flat.plain_name(cC.name),14)
o.shield=now-(a6 or 0)<K.SHIELD_SECONDS
o.mine,o.localIndex,o.live=i==0,i,true
end
end
end
G.bots_snapshot(ax,now)
return ax
end
local function ah()
table.sort(me.pieces,function(x,y)return x>y end)
end
function G.spawn(aG)
local m=gMarioStates[0]
me.pieces={K.START}
me.splitAt,me.old=-100,1
me.born,me.deadAt=G.now(),nil
me.lives=me.lives+1
if aG~=nil and m~=nil then
OF.net.snap_to(aG.x,(aG.y or 0)+10,aG.z,0)
me.camX,me.camZ,me.span=aG.x,aG.z,nil
end
G.publish(true)
return true
end
function G.fair_spot()
local a=G.arena()
local F=OF.flat.field
if a==nil or F==nil then return nil end
local aO={}
for _,o in pairs(N.orbs)do
if o.live and not o.mine then
aO[#aO+1]={x=o.x,z=o.z,r=G.spread(o.parts)}
end
end
local bo=OF.flat.fair_spot(F,OF.flat.my_global(),me.lives,aO,10)
if bo~=nil then bo.y=a.y end
return bo
end
function G.split()
if me.frame-me.splitFrame<K.SPLIT_COOL then return false end
local count=#me.pieces
if count==0 or count>=K.PIECES_MAX then return false end
local made={}
for i=1,count do
if me.pieces[i]>=K.SPLIT_MIN and count+#made<K.PIECES_MAX then
local half=me.pieces[i]/2
me.pieces[i]=half
made[#made+1]=half
end
end
if#made==0 then return false end
ah()
me.old=#me.pieces
for _,half in ipairs(made)do me.pieces[#me.pieces+1]=half end
me.splitAt,me.splitYaw=G.now(),math.atan(me.dirX,-me.dirZ)
me.splitFrame=me.frame
G.publish(true)
OF.gamemodes.cue("chime")
return true
end
function G.burst(index)
local room=K.PIECES_MAX-#me.pieces+1
if room<2 then return false end
local n=math.min(room,4)
local share=me.pieces[index]/n
table.remove(me.pieces,index)
for _=1,n do me.pieces[#me.pieces+1]=share end
ah()
me.old=#me.pieces
me.splitAt=G.now()-K.LUNGE_SECONDS
me.thornFrame=me.frame
G.publish(true)
if OF.util.asks(OF.hud,"banner")then OF.hud.banner("out",OF.lang.t("BURST"),OF.lang.t("A thorn patch"))end
return true
end
function G.bite()
if me.frame-me.biteFrame<K.BITE_COOL then return false end
local F=OF.flat.field
local m=gMarioStates[0]
if F==nil or m==nil or#me.pieces==0 or me.pieces[1]<K.BITE_MIN then return false end
me.pieces[1]=me.pieces[1]-K.BITE_COST
me.biteFrame=me.frame
local r=G.radius(me.pieces[1])
local a=G.arena()
local aK=a~=nil and a.reach-40 or 20000
local cD,cE=a~=nil and a.x or 0,a~=nil and a.z or 0
local x=math.max(cD-aK,math.min(cD+aK,m.pos.x+me.dirX*(r+K.BITE_REACH)))
local z=math.max(cE-aK,math.min(cE+aK,m.pos.z+me.dirZ*(r+K.BITE_REACH)))
OF.flat.drop(F,{{x=x,z=z,v=K.BITE_VALUE,hue=(OF.flat.my_global()%8)+1,
fx=m.pos.x+me.dirX*r,fz=m.pos.z+me.dirZ*r}})
ah()
G.publish(true)
return true
end
function G.merge_due(now)
if#me.pieces<2 then return false end
local wait=math.min(K.MERGE_MOST,K.MERGE_SECONDS+K.MERGE_PER*G.total())
return(now or G.now())-me.splitAt>=wait
end
function G.merge()
local total=G.total()
me.pieces={total}
me.old=1
G.publish(true)
return total
end
function G.say_fed(aP,bX)
if G.is_bot(aP)and G.authority()then G.bot_pay(aP,bX)end
me.fedQueue[#me.fedQueue+1]={killer=aP,mass=math.floor(bX+0.5)}
end
function G.flush_fed()
if#me.fedQueue==0 or me.frame-me.fedAt<K.FED_EVERY then return false end
local first=table.remove(me.fedQueue,1)
for i=#me.fedQueue,1,-1 do
if me.fedQueue[i].killer==first.killer then
first.mass=first.mass+me.fedQueue[i].mass
table.remove(me.fedQueue,i)
end
end
me.fedSeq,me.fedAt=me.fedSeq+1,me.frame
local round=OF.packet_round~=nil and OF.packet_round()or 0
OF.util.publish_row(0,K.FED,string.format("%.0f %.0f %.0f %.0f %.1f",round,me.fedSeq,first.killer,first.mass,
G.now()))
return true
end
function G.bite_frame(m,parts)
if me.frame-me.biteAt<K.BITE_GAP then return nil end
for cF,o in pairs(N.orbs)do
if o.live and not o.mine and not o.shield and not OF.flat.same_side(0,o.localIndex)then
for _,p in ipairs(parts)do
local px,pz=m.pos.x+p.dx,m.pos.z+p.dz
for _,q in ipairs(o.parts)do
local d=math.sqrt((o.x+q.dx-px)^2+(o.z+q.dz-pz)^2)
if G.swallows(p.m,q.m,d)then
me.biteSeq,me.biteAt=me.biteSeq+1,me.frame
local round=OF.packet_round~=nil and OF.packet_round()or 0
OF.util.publish_row(0,K.BITE,string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.1f",round,
me.biteSeq,cF,px,pz,math.floor(p.m+0.5),G.now()))
return cF
end
end
end
end
end
return nil
end
function G.bite_holds(al,parts,mx,mz,speed)
local o=N.orbs[al.gi]
if o==nil or not o.live or o.mine then return nil end
local near,most=math.huge,0
for _,q in ipairs(o.parts)do
local d=math.sqrt((o.x+q.dx-al.x)^2+(o.z+q.dz-al.z)^2)
if d<near then near=d end
if q.m>most then most=q.m end
end
if near>K.BITE_TRUST or al.mass>most*K.BITE_GROWN+K.BITE_GROWN_PLUS then return nil end
local ca=math.min(K.BITE_SLACK_MOST,K.BITE_SLACK+(speed or 0)*K.BITE_LAG)
for i=#parts,1,-1 do
local p=parts[i]
local d=math.sqrt((mx+p.dx-al.x)^2+(mz+p.dz-al.z)^2)
if me.pieces[i]~=nil and G.swallows(al.mass,me.pieces[i],math.max(0,d-ca))then return i end
end
return nil
end
local T={}
function G.bites_on_me()
for i=#T,1,-1 do T[i]=nil end
local round=OF.packet_round~=nil and OF.packet_round()or 0
local aQ=OF.flat.my_global()
local now=G.now()
for _,entry in ipairs(OF.util.connected_players())do
local i,cn=entry.localIndex,entry.np
local row=i~=0 and gPlayerSyncTable[i]or nil
local aR=row~=nil and row[K.BITE]or nil
if type(aR)=="string"and aR~=""and N.bites[cn.globalIndex]~=aR then
N.bites[cn.globalIndex]=aR
local r,_,bY,x,z,co,at=string.match(aR,
"^(%-?%d+) (%d+) (%d+) (%-?%d+) (%-?%d+) (%d+) (%-?[%d%.]+)$")
if tonumber(r)==round and tonumber(bY)==aQ and tonumber(at)~=nil
and math.abs(now-tonumber(at))<=K.BITE_FRESH then
T[#T+1]={gi=cn.globalIndex,x=tonumber(x),z=tonumber(z),
mass=math.min(99999,tonumber(co))}
end
end
end
local aS=gGlobalSyncTable[K.BOT_BITE]
if type(aS)=="string"and aS~=""and G.bots.biteSaid~=aS then
G.bots.biteSaid=aS
local r,_,bZ,x,z,cp,at,cG=string.match(aS,
"^(%-?%d+) (%d+) (%d+) (%-?%d+) (%-?%d+) (%d+) (%-?[%d%.]+) (%d+)$")
if tonumber(r)==round and tonumber(bZ)==aQ and tonumber(at)~=nil
and math.abs(now-tonumber(at))<=K.BITE_FRESH and G.is_bot(tonumber(cG))then
T[#T+1]={gi=tonumber(cG),x=tonumber(x),z=tonumber(z),
mass=math.min(99999,tonumber(cp))}
end
end
return T
end
local ab,ao={},{}
function G.bot_claims()
for i=#ab,1,-1 do ab[i]=nil end
local round=OF.packet_round~=nil and OF.packet_round()or 0
local now=G.now()
for _,entry in ipairs(OF.util.connected_players())do
local i,cq=entry.localIndex,entry.np
local row=i~=0 and gPlayerSyncTable[i]or nil
local aT=row~=nil and row[K.BITE]or nil
if type(aT)=="string"and aT~=""and ao[cq.globalIndex]~=aT then
ao[cq.globalIndex]=aT
local r,_,bl,x,z,cr,at=string.match(aT,
"^(%-?%d+) (%d+) (%d+) (%-?%d+) (%-?%d+) (%d+) (%-?[%d%.]+)$")
if tonumber(r)==round and G.is_bot(tonumber(bl))and tonumber(at)~=nil
and math.abs(now-tonumber(at))<=K.BITE_FRESH then
ab[#ab+1]={gi=cq.globalIndex,victim=tonumber(bl),x=tonumber(x),
z=tonumber(z),mass=math.min(99999,tonumber(cr))}
end
end
end
return ab
end
function G.grow_frame(m)
local F=OF.flat.field
local a=G.arena()
if F==nil or a==nil or#me.pieces==0 then return end
local now=G.now()
local mine=N.orbs[OF.flat.my_global()]
local parts=mine~=nil and mine.live and mine.parts or G.layout(me.pieces,me.splitYaw,me.splitAt,me.old,now)
local changed=false
for i,p in ipairs(parts)do
local got=OF.flat.eat(F,m.pos.x+p.dx,m.pos.z+p.dz,p.r)
if got>0 and me.pieces[i]~=nil then
me.pieces[i]=me.pieces[i]+got
me.eaten=me.eaten+got
end
end
if me.frame-me.thornFrame>=K.THORN_COOL then
for _,t in ipairs(G.thorns(a))do
for i,p in ipairs(parts)do
if me.pieces[i]~=nil and me.pieces[i]>K.THORN_MASS then
local d=math.sqrt((m.pos.x+p.dx-t.x)^2+(m.pos.z+p.dz-t.z)^2)
if d<p.r-K.THORN_RADIUS*0.3 and G.burst(i)then
changed=true
break
end
end
end
if changed then break end
end
end
if not changed and now-me.born>=K.SHIELD_SECONDS then
for cH,o in pairs(N.orbs)do
if o.live and not o.mine and not changed and not OF.flat.same_side(0,o.localIndex)then
local bE=G.spread(o.parts)+G.spread(parts)
if math.abs(o.x-m.pos.x)<bE and math.abs(o.z-m.pos.z)<bE then
for i=#parts,1,-1 do
local p=parts[i]
for _,q in ipairs(o.parts)do
local d=math.sqrt((o.x+q.dx-m.pos.x-p.dx)^2+(o.z+q.dz-m.pos.z-p.dz)^2)
if me.pieces[i]~=nil and G.swallows(q.m,me.pieces[i],d)then
G.say_fed(cH,me.pieces[i])
table.remove(me.pieces,i)
changed=true
me.lastEater=cH
break
end
end
end
end
end
end
if not changed then
local speed=math.sqrt((m.vel.x or 0)^2+(m.vel.z or 0)^2)
for _,aC in ipairs(G.bites_on_me())do
local cI=OF.util.local_from_global(aC.gi)
local i=(G.is_bot(aC.gi)or cI~=nil and not OF.flat.same_side(0,cI))
and G.bite_holds(aC,parts,m.pos.x,m.pos.z,speed)or nil
if i~=nil then
G.say_fed(aC.gi,me.pieces[i])
table.remove(me.pieces,i)
changed=true
me.lastEater=aC.gi
break
end
end
else
G.bites_on_me()
end
if changed then
me.old=math.min(me.old,math.max(1,#me.pieces))
if#me.pieces==0 then
me.deadAt=now
G.swallowed_whole()
end
end
end
if#me.pieces>0 and not changed then G.bite_frame(m,parts)end
for i,bp in ipairs(me.pieces)do
if bp>K.WASTE_FROM then me.pieces[i]=bp-bp*K.WASTE/30 end
end
if G.merge_due(now)then
G.merge()
changed=true
end
if G.total()>me.peak then me.peak=G.total()end
G.publish(changed)
end
function G.swallowed_whole()
local li=me.lastEater~=nil and OF.util.local_from_global(me.lastEater)or nil
if OF.util.asks(OF.hud,"banner")then
local by=li~=nil and gNetworkPlayers[li]~=nil and OF.flat.plain_name(gNetworkPlayers[li].name)
or G.name_of(me.lastEater)
OF.hud.banner("out",OF.lang.t("SWALLOWED"),by~=nil and OF.lang.fill("by @",by)or nil)
end
OF.gamemodes.cue("bad")
end
K.FED_LATE=1.0
function G.fed_frame()
local round=OF.packet_round~=nil and OF.packet_round()or 0
if N.fedFrom==nil or N.fedRound~=round then
N.fedFrom,N.fedRound,N.peak=G.now(),round,{}
end
local from=N.fedFrom-K.FED_LATE
local bq=OF.flat.my_global()
local aU=N.peak or{}
N.peak=aU
for _,entry in ipairs(OF.util.connected_players())do
local i,np=entry.localIndex,entry.np
local ce=i~=0 and G.orb_of(i)or nil
if ce~=nil then
local total=0
for _,cs in ipairs(ce.masses or{})do total=total+(tonumber(cs)or 0)end
if total>(aU[np.globalIndex]or 0)then aU[np.globalIndex]=total end
end
local row=gPlayerSyncTable[i]
local aV=row~=nil and row[K.FED]or nil
if type(aV)=="string"and aV~=""and N.fed[np.globalIndex]~=aV then
N.fed[np.globalIndex]=aV
local r,_,U,aW,at=string.match(aV,"^(%-?%d+) (%d+) (%d+) (%d+) (%-?[%d%.]+)$")
U,aW=tonumber(U),tonumber(aW)
if tonumber(at)==nil or tonumber(at)<from then r=nil end
if tonumber(r)==round and U~=nil and aW~=nil and i~=0 then
if U==bq and#me.pieces>0 then
me.pieces[1]=me.pieces[1]+math.min(aW,99999,aU[np.globalIndex]or 0)
G.publish(true)
OF.gamemodes.cue("good")
elseif G.is_bot(U)and G.authority()then
G.bot_pay(U,math.min(aW,99999,aU[np.globalIndex]or 0))
end
end
if tonumber(r)==round and U~=nil and OF.util.asks(OF.hud,"feed_push")then
local ki=OF.util.local_from_global(U)
local got=G.orb_of(i)
local by=G.name_of(U,true)
if by~=nil and(i==0 and#me.pieces==0 or i~=0 and(got==nil or#got.masses==0))then
OF.hud.feed_push({left=by,icon="kill",right=np.name,
mine=i==0 or ki==0})
end
end
end
end
G.bots_fed()
end
function G.roll_frame(m)
local a=G.arena()
if a==nil or#me.pieces==0 or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
m.vel.x,m.vel.z,m.forwardVel=0,0,0
return
end
local speed=G.speed(me.pieces[1])*me.push
m.vel.x,m.vel.z=me.dirX*speed,me.dirZ*speed
m.forwardVel=speed
m.faceAngle.y=math.floor(math.atan(me.dirX,me.dirZ)*0x8000/math.pi)&0xFFFF
end
function G.hold_in(m)
local a=G.arena()
if a==nil then return end
local r=#me.pieces>0 and G.radius(me.pieces[1])*0.5 or 0
local aL=math.max(100,a.reach-r)
m.pos.x=math.max(a.x-aL,math.min(a.x+aL,m.pos.x))
m.pos.z=math.max(a.z-aL,math.min(a.z+aL,m.pos.z))
end
local function aX(m)
if m==nil then return false end
if m.playerIndex==0 then G.roll_frame(m)end
OF.util.optional("set_character_animation",nil,m,rawget(_G,"CHAR_ANIM_IDLE_HEAD_CENTER")or 0)
m.vel.y=0
perform_ground_step(m)
if m.playerIndex==0 then G.hold_in(m)end
return false
end
G.act_roll=aX
if K.ACT~=nil then at_load("hook_mario_action",K.ACT,{every_frame=aX})end
function G.mount(m)
if m==nil or K.ACT==nil or G.rolling(m)then return false end
set_mario_action(m,K.ACT,0)
return true
end
K.BOT_GI=100
K.BOT_ROWS={"ofM_OrbBot1","ofM_OrbBot2","ofM_OrbBot3","ofM_OrbBot4","ofM_OrbBot5","ofM_OrbBot6",
"ofM_OrbBot7","ofM_OrbBot8","ofM_OrbBot9","ofM_OrbBot10","ofM_OrbBot11","ofM_OrbBot12"}
K.BOT_FED="ofM_OrbBotFed"
K.BOT_BITE="ofM_OrbBotBite"
K.BOT_PACKET="obp"
K.MAKE_ROOM="obmr"
K.BOT_SEND=3
K.BOT_PER_PACKET=6
K.BOT_CHECK=30
K.BOT_TURN=0.35
local J={list={},view={},rows={},frame=0,final={},peak={}}
G.bots=J
function G.bots_forget()
J.list,J.view,J.rows,J.peak={},{},{},{}
J.frame,J.started,J.cap=0,false,0
J.fedQueue,J.fedSeq,J.fedAt={},0,-100
J.biteSeq,J.biteAt,J.fedSaid,J.cost=0,-100,nil,0
end
G.bots_forget()
function G.is_bot(ct)
return type(ct)=="number"and ct>K.BOT_GI and ct<=K.BOT_GI+OF.botbrain.K.MOST
end
function G.seed()
local a=G.arena()
return a~=nil and a.seed or 0
end
function G.name_of(gi,bF)
if G.is_bot(gi)then
local b_=gi-K.BOT_GI
return bF and OF.botbrain.board_name(b_,G.seed())or OF.botbrain.name(b_,G.seed())
end
local cJ=gi~=nil and OF.util.local_from_global(gi)or nil
local cu=cJ~=nil and gNetworkPlayers[cJ]or nil
return cu~=nil and(bF and cu.name or OF.flat.plain_name(cu.name))or nil
end
function G.bot_pick()
if OF.teams.in_play()then return"off"end
return OF.gamemodes.option_now("bots")or"off"
end
function G.bot_row(br)
local text=gGlobalSyncTable[K.BOT_ROWS[br]]
local kept=J.rows[br]
if kept==nil or kept.text~=text then
kept={text=text,got=G.unpack_row(text)}
J.rows[br]=kept
end
local got=kept.got
if got==nil then return nil end
if got.round~=(OF.packet_round~=nil and OF.packet_round()or got.round)then return nil end
return got
end
function G.bot_publish(b,force)
if not force and J.frame-b.rowAt<K.ROW_EVERY then return false end
local round=OF.packet_round~=nil and OF.packet_round()or 0
local b0=G.pack_row(round,0,b.splitYaw,b.splitAt,b.old,b.born,b.pieces)
if not force and b0==b.rowSaid then return false end
b.seq=b.seq+1
b.rowSaid,b.rowAt=b0,J.frame
OF.gamemodes.publish(K.BOT_ROWS[b.slot],G.pack_row(round,b.seq,b.splitYaw,b.splitAt,b.old,b.born,b.pieces))
return true
end
function G.bot_spawn(b)
local a=G.arena()
local F=OF.flat.field
if a==nil or F==nil then return false end
local aY={}
for _,o in pairs(N.orbs)do
if o.live and o.bot~=b.slot then aY[#aY+1]={x=o.x,z=o.z,r=G.spread(o.parts)}end
end
local a7=OF.flat.fair_spot(F,b.gi,b.lives,aY,10)
b.x,b.z=a7~=nil and a7.x or a.x,a7~=nil and a7.z or a.z
b.pieces,b.old,b.splitAt={K.START},1,-100
b.born,b.deadAt,b.lives=G.now(),nil,b.lives+1
G.bot_publish(b,true)
return true
end
function G.bot_new(a8)
local b={slot=a8,gi=K.BOT_GI+a8,pieces={},splitAt=-100,splitYaw=0,old=1,born=0,
lives=0,splitFrame=-100,thornFrame=-100,seq=0,rowAt=-100,x=0,z=0,
dirX=0,dirZ=-1,push=0,parts={}}
b.brain=OF.botbrain.brain(a8,G.seed())
J.list[a8]=b
G.bot_spawn(b)
return b
end
function G.bot_remove(b)
OF.gamemodes.publish(K.BOT_ROWS[b.slot],"")
J.list[b.slot]=nil
N.orbs[b.gi]=nil
end
function G.bot_count()
local n=0
for _ in pairs(J.list)do n=n+1 end
return n
end
function G.bot_smallest()
local low,bs=nil,math.huge
for _,b in pairs(J.list)do
local m=G.total(b.pieces)
if m<bs or(m==bs and low~=nil and b.slot>low.slot)then low,bs=b,m end
end
return low
end
function G.humans()
return#OF.gamemodes.with_role(K.ROLE)
end
function G.bots_fill()
local pick=G.bot_pick()
local want=OF.botbrain.fills(pick)and OF.botbrain.wanted(pick,G.humans())or J.cap
if pick=="off"then want=0 end
local have=G.bot_count()
while have>want do
G.bot_remove(G.bot_smallest())
have=have-1
end
for b1=1,OF.botbrain.K.MOST do
if have>=want then break end
if J.list[b1]==nil then
G.bot_new(b1)
have=have+1
end
end
end
function G.bot_make_room()
if not G.authority()then
if OF.util.is_host()then return OF.gamemodes.hand_to_room(K.MAKE_ROOM,{})end
return false
end
if not J.started then return false end
local b=G.bot_smallest()
if b==nil then return false end
G.bot_remove(b)
if not OF.botbrain.fills(G.bot_pick())then J.cap=math.max(0,J.cap-1)end
return true
end
local P,O,bt={},{},{}
function G.bot_view(b,a,F)
for i=#P,1,-1 do P[i]=nil end
for i=#O,1,-1 do O[i]=nil end
local bG=1500+G.radius(b.pieces[1])*2
local n=0
for cK,o in pairs(N.orbs)do
if o.live and cK~=b.gi and math.abs(o.x-b.x)<bG+600 and math.abs(o.z-b.z)<bG+600 then
for _,q in ipairs(o.parts)do
n=n+1
local e=P[n]or{}
P[n]=e
e.x,e.z,e.r,e.m,e.owner,e.shield=o.x+q.dx,o.z+q.dz,q.r,q.m,cK,o.shield
end
end
end
for i=n+1,#P do P[i]=nil end
local k=0
local a9=OF.flat.K.CELL
local aq=900
for cU=math.floor((b.x-aq)/a9),math.floor((b.x+aq)/a9)do
for cV=math.floor((b.z-aq)/a9),math.floor((b.z+aq)/a9)do
local list=F.cells[cU*4096+cV]
if list~=nil then
for s in pairs(list)do
if not F.gone[s]and k<40 then
k=k+1
local p=O[k]or{}
O[k]=p
p.x,p.z,p.v=F.px[s],F.pz[s],F.value
end
end
end
end
end
if F.looseCount>0 then
for _,l in pairs(F.loose)do
if k<56 and math.abs(l.x-b.x)<aq and math.abs(l.z-b.z)<aq then
k=k+1
local p=O[k]or{}
O[k]=p
p.x,p.z,p.v=l.x,l.z,l.v
end
end
end
for i=k+1,#O do O[i]=nil end
local v=bt
v.x,v.z=b.x,b.z
v.r1,v.m1=G.radius(b.pieces[1]),b.pieces[1]
v.ms,v.mt=b.pieces[#b.pieces],G.total(b.pieces)
v.pieces,v.most=#b.pieces,K.PIECES_MAX
v.others,v.pellets=P,O
v.thorns,v.thornR,v.thornMass=G.thorns(a),K.THORN_RADIUS,K.THORN_MASS
v.cx,v.cz,v.half=a.x,a.z,a.reach
v.eat,v.lunge,v.lungePer,v.splitMin=K.EAT_RATIO,K.LUNGE,K.LUNGE_PER,K.SPLIT_MIN
v.frame=J.frame
return v
end
function G.bot_split(b)
local count=#b.pieces
if J.frame-b.splitFrame<K.SPLIT_COOL or count==0 or count>=K.PIECES_MAX then return false end
local made={}
for i=1,count do
if b.pieces[i]>=K.SPLIT_MIN and count+#made<K.PIECES_MAX then
b.pieces[i]=b.pieces[i]/2
made[#made+1]=b.pieces[i]
end
end
if#made==0 then return false end
table.sort(b.pieces,function(x,y)return x>y end)
b.old=#b.pieces
for _,half in ipairs(made)do b.pieces[#b.pieces+1]=half end
b.splitAt,b.splitYaw=G.now(),math.atan(b.dirX,-b.dirZ)
b.splitFrame=J.frame
G.bot_publish(b,true)
return true
end
function G.bot_burst(b,index)
local room=K.PIECES_MAX-#b.pieces+1
if room<2 then return false end
local n=math.min(room,4)
local share=b.pieces[index]/n
table.remove(b.pieces,index)
for _=1,n do b.pieces[#b.pieces+1]=share end
table.sort(b.pieces,function(x,y)return x>y end)
b.old=#b.pieces
b.splitAt=G.now()-K.LUNGE_SECONDS
b.thornFrame=J.frame
return true
end
function G.bot_pay(ba,b2,bu)
if G.is_bot(ba)then
local e=J.list[ba-K.BOT_GI]
if e~=nil and#e.pieces>0 then
e.pieces[1]=math.min(99999,e.pieces[1]+b2)
G.bot_publish(e,true)
end
return
end
J.fedQueue[#J.fedQueue+1]={killer=ba,mass=math.floor(b2+0.5),slot=bu}
end
function G.bot_flush_fed()
if#J.fedQueue==0 or J.frame-J.fedAt<K.FED_EVERY then return false end
local first=table.remove(J.fedQueue,1)
J.fedSeq,J.fedAt=J.fedSeq+1,J.frame
local round=OF.packet_round~=nil and OF.packet_round()or 0
OF.util.publish(K.BOT_FED,string.format("%.0f %.0f %.0f %.0f %.1f %.0f",round,J.fedSeq,first.killer,
first.mass,G.now(),first.slot))
return true
end
function G.bot_eaten(b,parts,b3)
if G.now()-b.born<K.SHIELD_SECONDS then return false end
local bQ=G.spread(parts)
for cL,o in pairs(N.orbs)do
if o.live and cL~=b.gi then
local bH=G.spread(o.parts)+bQ
if math.abs(o.x-b.x)<bH and math.abs(o.z-b.z)<bH then
for i=#parts,1,-1 do
local p=parts[i]
for _,q in ipairs(o.parts)do
local d=math.sqrt((o.x+q.dx-b.x-p.dx)^2+(o.z+q.dz-b.z-p.dz)^2)
if b.pieces[i]~=nil and G.swallows(q.m,b.pieces[i],d)then
G.bot_pay(cL,b.pieces[i],b.slot)
table.remove(b.pieces,i)
return true
end
end
end
end
end
end
local speed=G.speed(b.pieces[1])*b.push
for _,aa in ipairs(b3)do
if aa.victim==b.gi then
local o=N.orbs[aa.gi]
if o~=nil and o.live then
local near,most=math.huge,0
for _,q in ipairs(o.parts)do
local d=math.sqrt((o.x+q.dx-aa.x)^2+(o.z+q.dz-aa.z)^2)
if d<near then near=d end
if q.m>most then most=q.m end
end
if near<=K.BITE_TRUST and aa.mass<=most*K.BITE_GROWN+K.BITE_GROWN_PLUS then
local cb=math.min(K.BITE_SLACK_MOST,K.BITE_SLACK+speed*K.BITE_LAG)
for i=#parts,1,-1 do
local p=parts[i]
local d=math.sqrt((b.x+p.dx-aa.x)^2+(b.z+p.dz-aa.z)^2)
if b.pieces[i]~=nil and G.swallows(aa.mass,b.pieces[i],math.max(0,d-cb))then
aa.victim=nil
G.bot_pay(aa.gi,b.pieces[i],b.slot)
table.remove(b.pieces,i)
return true
end
end
end
end
end
end
return false
end
function G.bot_bite(b,parts)
if J.frame-J.biteAt<K.BITE_GAP then return false end
for cW,o in pairs(N.orbs)do
if o.live and o.bot==nil and not o.shield then
for _,p in ipairs(parts)do
local cM,cN=b.x+p.dx,b.z+p.dz
for _,q in ipairs(o.parts)do
local d=math.sqrt((o.x+q.dx-cM)^2+(o.z+q.dz-cN)^2)
if G.swallows(p.m,q.m,d)then
J.biteSeq,J.biteAt=J.biteSeq+1,J.frame
local round=OF.packet_round~=nil and OF.packet_round()or 0
OF.util.publish(K.BOT_BITE,string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.1f %.0f",round,
J.biteSeq,cW,cM,cN,math.floor(p.m+0.5),G.now(),b.gi))
return true
end
end
end
end
end
return false
end
function G.bot_frame(b,a,F,b4,aD)
local now=G.now()
if#b.pieces==0 then
if b.deadAt~=nil and now-b.deadAt>=K.RESPAWN_SECONDS then G.bot_spawn(b)end
return aD
end
local av=b.brain
if OF.botbrain.due(av,J.frame,aD)then
OF.botbrain.orb_think(av,G.bot_view(b,a,F))
aD=aD+1
if av.split then G.bot_split(b)end
end
local wx,wz=av.dx,av.dz
local dx,dz=b.dirX+(wx-b.dirX)*K.BOT_TURN,b.dirZ+(wz-b.dirZ)*K.BOT_TURN
local d=math.sqrt(dx*dx+dz*dz)
if d>1e-4 then b.dirX,b.dirZ=dx/d,dz/d end
b.push=av.push or 1
local speed=G.speed(b.pieces[1])*b.push
local aM=math.max(100,a.reach-G.radius(b.pieces[1])*0.5)
b.x=math.max(a.x-aM,math.min(a.x+aM,b.x+b.dirX*speed))
b.z=math.max(a.z-aM,math.min(a.z+aM,b.z+b.dirZ*speed))
local parts=G.layout(b.pieces,b.splitYaw,b.splitAt,b.old,now,b.parts)
local changed=false
for i,p in ipairs(parts)do
local got=OF.flat.eat(F,b.x+p.dx,b.z+p.dz,p.r)
if got>0 and b.pieces[i]~=nil then b.pieces[i]=b.pieces[i]+got end
end
if J.frame-b.thornFrame>=K.THORN_COOL then
for _,t in ipairs(G.thorns(a))do
for i,p in ipairs(parts)do
if not changed and b.pieces[i]~=nil and b.pieces[i]>K.THORN_MASS then
local td=math.sqrt((b.x+p.dx-t.x)^2+(b.z+p.dz-t.z)^2)
if td<p.r-K.THORN_RADIUS*0.3 and G.bot_burst(b,i)then changed=true end
end
end
end
end
if not changed and G.bot_eaten(b,parts,b4)then
changed=true
b.old=math.min(b.old,math.max(1,#b.pieces))
if#b.pieces==0 then b.deadAt=now end
end
if#b.pieces>0 and not changed then G.bot_bite(b,parts)end
for i,bw in ipairs(b.pieces)do
if bw>K.WASTE_FROM then b.pieces[i]=bw-bw*K.WASTE/30 end
end
if#b.pieces>=2 and now-b.splitAt>=math.min(K.MERGE_MOST,K.MERGE_SECONDS+K.MERGE_PER*G.total(b.pieces))then
b.pieces,b.old={G.total(b.pieces)},1
changed=true
end
G.bot_publish(b,changed)
return aD
end
function G.bot_send()
if not G.authority()or J.frame%K.BOT_SEND~=0 then return 0 end
local aw,bx={},0
for bz=1,OF.botbrain.K.MOST do
local b=J.list[bz]
if b~=nil and#b.pieces>0 then
aw[#aw+1]=string.format("%.0f,%.0f,%.0f,%.0f,%.0f",bz,b.x,b.z,
(math.floor(math.atan(b.dirX,-b.dirZ)*180/math.pi+0.5))%360,math.floor(b.push*9+0.5))
end
if#aw==K.BOT_PER_PACKET or(bz==OF.botbrain.K.MOST and#aw>0)then
local data=OF.packet_stamp({ofp=K.BOT_PACKET,f=J.frame,p=table.concat(aw,";")})
if OF.util.is_host()then OF.groups.send("MODE",data,true)
else OF.gamemodes.room_send_all(data,true)end
bx=bx+1
aw={}
end
end
return bx
end
function G.hear_bots(data)
if G.authority()then return false end
for word in string.gmatch(data.p,"[^;]+")do
local ay,x,z,cO,cv=string.match(word,"^(%d+),(%-?%d+),(%-?%d+),(%d+),(%d)$")
ay=tonumber(ay)
if ay~=nil and ay>=1 and ay<=OF.botbrain.K.MOST then
local v=J.view[ay]
if v==nil then
v={}
J.view[ay]=v
end
if v.f==nil or data.f>v.f or data.f<v.f-3000 then
local a=tonumber(cO)*math.pi/180
v.f,v.x,v.z,v.dx,v.dz=data.f,tonumber(x),tonumber(z),math.sin(a),-math.cos(a)
v.push,v.at=tonumber(cv)/9,J.frame
if v.sx==nil or math.abs(v.sx-v.x)+math.abs(v.sz-v.z)>600 then v.sx,v.sz=v.x,v.z end
end
end
end
return true
end
function G.bot_roll(cw,m1)
local v=J.view[cw]
if v==nil or v.x==nil then return nil end
local bI=math.min(12,J.frame-v.at)
local speed=G.speed(m1)*(v.push or 1)
local cX,cY=v.x+v.dx*speed*bI,v.z+v.dz*speed*bI
v.sx,v.sz=v.sx+(cX-v.sx)*0.5,v.sz+(cY-v.sz)*0.5
return v.sx,v.sz
end
function G.bots_frame(b5)
local a,F=G.arena(),OF.flat.field
if a==nil or F==nil or F.owner~=K.KEY or not G.in_room(0)then return end
if not J.started then
J.started=true
J.cap=OF.botbrain.wanted(G.bot_pick(),G.humans())
G.bots_fill()
elseif J.frame%K.BOT_CHECK==0 then
G.bots_fill()
end
local bJ=0
for cx=1,OF.botbrain.K.MOST do
local b=J.list[cx]
if b~=nil then bJ=G.bot_frame(b,a,F,b5,bJ)end
end
G.bot_flush_fed()
G.bot_send()
end
function G.bots_snapshot(b6,now)
local host=G.authority()
local live=OF.gamemodes.state()==OF.gamemodes.ACTIVE
for az=1,OF.botbrain.K.MOST do
local aE,yaw,aH,old,bA,x,z
if host then
local b=J.list[az]
if b~=nil and#b.pieces>0 then
aE,yaw,aH,old,bA,x,z=b.pieces,b.splitYaw,b.splitAt,b.old,b.born,b.x,b.z
end
else
local got=live and G.bot_row(az)or nil
if got~=nil and#got.masses>0 then
x,z=G.bot_roll(az,got.masses[1])
aE,yaw,aH,old,bA=got.masses,got.yaw,got.splitAt,got.old,got.born
end
end
if aE~=nil and x~=nil then
local cP=K.BOT_GI+az
local o=b6[cP]
if o==nil then
o={parts={},shown={}}
b6[cP]=o
end
o.px,o.pz=o.x or x,o.z or z
if o.live==nil or math.abs(o.px-x)+math.abs(o.pz-z)>600 then o.px,o.pz=x,z end
o.x,o.z=x,z
G.layout(aE,yaw,aH,old,now,o.parts)
o.r,o.g,o.b=OF.botbrain.colour(az)
o.name=OF.botbrain.name(az,G.seed())
o.shield=now-(bA or 0)<K.SHIELD_SECONDS
o.mine,o.localIndex,o.bot,o.live=false,nil,az,true
end
end
end
function G.bots_keep()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
for ap=1,OF.botbrain.K.MOST do
local got=G.bot_row(ap)
if got~=nil then
local total=0
for _,m in ipairs(got.masses)do total=total+m end
if total>(J.peak[ap]or 0)then J.peak[ap]=total end
local row=J.final[ap]or{}
J.final[ap]=row
row.name,row.score,row.bot=OF.botbrain.board_name(ap,G.seed()),math.floor(total+0.5),ap
row.right=tostring(row.score)
else
J.final[ap]=nil
end
end
end
function G.bots_fed()
local aZ=gGlobalSyncTable[K.BOT_FED]
if type(aZ)~="string"or aZ==""or aZ==J.fedSaid then return end
J.fedSaid=aZ
local r,_,ai,bb,at,a_=string.match(aZ,"^(%-?%d+) (%d+) (%d+) (%d+) (%-?[%d%.]+) (%d+)$")
local round=OF.packet_round~=nil and OF.packet_round()or 0
ai,bb,a_=tonumber(ai),tonumber(bb),tonumber(a_)
if tonumber(r)~=round or ai==nil or tonumber(at)==nil
or tonumber(at)<(N.fedFrom or G.now())-K.FED_LATE then return end
if ai==OF.flat.my_global()and#me.pieces>0 then
me.pieces[1]=me.pieces[1]+math.min(bb,99999,J.peak[a_]or bb)
G.publish(true)
OF.gamemodes.cue("good")
end
local got=G.bot_row(a_)
if(got==nil or#got.masses==0)and OF.util.asks(OF.hud,"feed_push")then
local name=G.name_of(ai,true)
if name~=nil then
OF.hud.feed_push({left=name,icon="kill",right=OF.botbrain.board_name(a_,G.seed()),
mine=ai==OF.flat.my_global()})
end
end
end
local ad={}
local function aJ(x,y)
if x.score~=y.score then return x.score>y.score end
return x.name<y.name
end
function G.with_bots(aN)
for _,row in pairs(J.final)do aN[#aN+1]=row end
table.sort(aN,aJ)
return aN
end
function G.board()
for i=#ad,1,-1 do ad[i]=nil end
local any=false
for _,entry in ipairs(OF.gamemodes.played())do
local cy=entry.localIndex
local bK=OF.gamemodes.final_of(cy)
local score=bK~=nil and bK.score or OF.util.score(cy)
if score>0 then any=true end
ad[#ad+1]={localIndex=cy,name=entry.np.name,score=score,right=tostring(score)}
end
for _,row in pairs(J.final)do if row.score>0 then any=true end end
if not any then return{}end
return G.with_bots(ad)
end
local mode={
key="orbfeast",
ownBody=function(cZ)return OF.gamemodes.role(cZ)==K.ROLE end,
hearsAll=true,
name="Orb Feast",
blurb="eat and grow - swallow the smaller orbs",
blurbTeams="eat and grow - the side with the most mass wins",
how="You are an orb. Roll over pellets to grow.\n"
.."Big orbs swallow small ones whole, but roll slower.\n"
.."A splits you: one half lunges ahead. B throws a bite.\n"
.."Thorn patches burst a big orb and hide a small one.\n"
.."Swallowed? You come back small. Biggest orb wins.",
aims={[K.ROLE]="Eat, grow, swallow the smaller orbs."},
minPlayers=2,
maps={"empty"},
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
noNametags=true,
defaultLimit=180,
music=SEQ_LEVEL_SLIDE,
teams=true,
fourSides=true,
sidesStages={empty=4},
options={
OF.gamemodes.SIDES_ROW,
{key="goal",name="Mass to win",
help="the first orb this heavy wins at once",
choices={
{key="off",name="off",help="the biggest orb at the clock wins"},
{key="m300",name="300",help="a short feast"},
{key="m600",name="600",help="a proper feast"},
{key="m1000",name="1000",help="for a long clock"},
}},
{key="size",name="Field size",
help="the field's size - it grows with the players",
choices={
{key="normal",name="normal",help="the size for the players"},
{key="small",name="small",help="nowhere to hide"},
{key="large",name="large",help="space to grow in peace"},
}},
{key="pellets",name="Pellets",
help="how much there is to eat",
choices={
{key="normal",name="normal",help="the amount for the players"},
{key="rich",name="rich",help="everybody grows fast"},
{key="sparse",name="sparse",help="the other orbs are the meal"},
}},
{key="thorns",name="Thorn patches",
help="patches that burst a big orb and hide a small one",
choices={
{key="on",name="on",help="big orbs mind where they roll"},
{key="off",name="off",help="an open field"},
}},
OF.botbrain.option_row(),
},
}
G.mode=mode
function mode.setup(players)
OF.util.publish(K.ARENA_KEY,"")
J.final={}
for _,entry in ipairs(players)do OF.gamemodes.set_role(entry.localIndex,K.ROLE)end
return true
end
G.PLACES={empty={x=0,z=0,y=1}}
function G.publish_arena(cz)
local n=#G.seats()
n=n+OF.botbrain.wanted(G.bot_pick(),n)
local text=OF.flat.arena_text(K.ARENA_KEY,G.field_half(n,OF.gamemodes.option_now("size")),n,cz,
G.PLACES.empty)
if text==nil then return G.arena()~=nil end
OF.util.publish(K.ARENA_KEY,text)
return true
end
function mode.pin()
G.publish_arena(true)
end
mode.leadPin={
hand=true,
relays={K.BOT_PACKET},
relayTo=function(c1,c_)
return OF.groups.hears("MODE",c_)==true
end,
keys=function()
local list={K.ARENA_KEY,K.BOT_FED,K.BOT_BITE}
for _,key in ipairs(K.BOT_ROWS)do list[#list+1]=key end
return list
end,
handed=function(tag)
if tag==K.MAKE_ROOM then G.bot_make_room()end
end,
}
function G.authority()
if type(OF.gamemodes.room_hand)~="function"then return OF.util.is_host()end
return OF.gamemodes.room_hand(mode)==true
end
function mode.rejoin_fresh()
me.pieces,me.started,me.deadAt,me.eaten,me.peak={},false,nil,0,0
G.bonus,G.scoreSaid=0,0
end
function mode.on_start()
G.forget()
G.bots_forget()
J.final={}
OF.util.publish_row(0,"ofScore",0)
G.bonus,G.scoreSaid=0,0
end
function mode.late_join(bd)
OF.gamemodes.set_role(bd,K.ROLE)
G.bot_make_room()
return K.ROLE
end
function G.open_field()
local a=G.arena()
if a==nil then return nil end
local F=OF.flat.field
if F~=nil and F.seed==a.seed and F.owner==K.KEY then return F end
F=OF.flat.open({seed=a.seed,slots=G.pellet_slots(a.n,OF.gamemodes.option_now("pellets")),
half=a.reach,x=a.x,z=a.z,period=K.PELLET_PERIOD,value=1,margin=80})
F.owner=K.KEY
return F
end
function mode.scenery()
me.frame=me.frame+1
J.frame=J.frame+1
if OF.util.is_host()then
local a0=OF.gamemodes.state()==OF.gamemodes.COUNTDOWN
local a=a0 and G.arena()or nil
local cA=gNetworkPlayers[0]
if a~=nil and cA~=nil and(a.level~=cA.currLevelNum or a.area~=cA.currAreaIndex)then
OF.util.publish(K.ARENA_KEY,"")
end
G.publish_arena(a0)
end
if OF.gamemodes.sceneryGone then
OF.flat.release_pointer()
local m=gMarioStates[0]
if m~=nil and G.rolling(m)then set_mario_action(m,ACT_IDLE,0)end
end
local F=G.open_field()
if F==nil then return end
OF.flat.tick(F,G.now())
G.snapshot()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
G.hold_on_spot()
return
end
G.fed_frame()
G.bots_keep()
end
function G.hold_on_spot()
local m=gMarioStates[0]
if m==nil or OF.gamemodes.role(0)~=K.ROLE or not G.in_room(0)then return end
if not OF.util.can_play(0)then return end
local am=me.spot or G.start_spot(OF.flat.my_global())
if am==nil then return end
if me.spot==nil then
me.spot=am
OF.net.snap_to(am.x,am.y+10,am.z,0)
me.camX,me.camZ=am.x,am.z
end
G.mount(m)
m.pos.x,m.pos.z=am.x,am.z
m.vel.x,m.vel.z,m.forwardVel=0,0,0
end
K.LATE_SECONDS=3
function G.first_spot(m)
if G.now()>K.LATE_SECONDS then return G.fair_spot()or G.start_spot(OF.flat.my_global())end
local a1=G.start_spot(OF.flat.my_global())
if a1==nil then return nil end
me.spot=a1
if math.abs(m.pos.x-a1.x)+math.abs(m.pos.z-a1.z)<60 then return nil end
return a1
end
function mode.update()
local m=gMarioStates[0]
if m==nil or OF.gamemodes.role(0)~=K.ROLE then return end
if not OF.util.can_play(0)or not G.in_room(0)or OF.flat.field==nil then return end
if not G.rolling(m)and(m.health or 0)>=0x100 then G.mount(m)end
if not me.started then
me.started=true
G.spawn(G.first_spot(m))
return
end
G.flush_fed()
if#me.pieces==0 then
if me.deadAt~=nil and G.now()-me.deadAt>=K.RESPAWN_SECONDS then
G.spawn(G.fair_spot()or G.start_spot(OF.flat.my_global()))
end
return
end
if me.wantSplit then G.split()end
if me.wantBite then G.bite()end
me.wantSplit,me.wantBite=false,false
G.grow_frame(m)
end
function mode.before_mario_update(m)
if OF.gamemodes.role(0)~=K.ROLE or not G.rolling(m)then return end
local c=m.controller
if c==nil then return end
local sx,sy=c.stickX or 0,c.stickY or 0
local bL=math.sqrt(sx*sx+sy*sy)
local cQ,c0,cR=OF.flat.pointer_dir()
if bL>12 then
me.dirX,me.dirZ=sx/bL,-sy/bL
me.push=math.min(1,(bL-8)/48)
elseif cQ~=nil then
me.dirX,me.dirZ=cQ,c0
me.push=math.min(1,cR/K.POINTER_FULL)
else
me.push=0
end
if(c.buttonPressed&A_BUTTON)~=0 or OF.flat.mouse("left")then me.wantSplit=true end
if(c.buttonPressed&B_BUTTON)~=0 or OF.flat.mouse("right")then me.wantBite=true end
c.buttonPressed=c.buttonPressed&~(A_BUTTON|B_BUTTON|Z_TRIG)
end
function G.goal()
return K.GOALS[OF.gamemodes.option_now("goal")or"off"]or 0
end
local function ag(bf)
local row=gPlayerSyncTable[bf]
return math.floor((row~=nil and tonumber(row.ofScore))or 0)
end
G.score_of=ag
function mode.host_update()
G.publish_arena(true)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
G.bots_frame(G.bot_claims())
local bg=G.goal()
if bg<=0 then return end
if OF.teams.in_play()then
if OF.flat.top_side_score()>=bg then OF.flat.finish_sides()end
return
end
local bB=OF.gamemodes.first_home(OF.gamemodes.with_role(K.ROLE),
function(entry)return ag(entry.localIndex)>=bg end)
if bB~=nil then
OF.gamemodes.finish_home(bB,"@ grew to @ and won.",
"@ players grew to @ at once and share the win.",tostring(ag(bB[1].localIndex)))
return
end
for b7=1,OF.botbrain.K.MOST do
local b=J.list[b7]
if b~=nil and G.total(b.pieces)>=bg then
local name=OF.botbrain.board_name(b7,G.seed())
OF.gamemodes.room_finish("@ grew to @ and won.",name,name,tostring(math.floor(G.total(b.pieces))))
return
end
end
end
function mode.still_winnable()
local n=0
for _ in pairs(J.final)do n=n+1 end
return#OF.gamemodes.with_role(K.ROLE)+n>=2
end
function G.best_all(score)
local best,names=OF.gamemodes.best_of(OF.gamemodes.with_role(K.ROLE),
function(entry)return score(entry.localIndex)end)
for _,row in pairs(J.final)do
if best==nil or row.score>best then
best,names=row.score,{row.name}
elseif row.score==best then
names[#names+1]=row.name
end
end
table.sort(names)
return best,names
end
function mode.cluster()
return OF.gamemodes.side_cluster(function(key)return OF.teams.score(key)end,G.goal())
end
function mode.on_timeout()
if OF.teams.in_play()then
OF.flat.finish_sides()
return
end
local best,names=G.best_all(ag)
if best==nil or best<=0 then
OF.gamemodes.finish("Nobody is left on the field.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill("Time - a draw at @.",tostring(best)))
else
OF.gamemodes.finish("@ won - the biggest orb.",names[1],names[1])
end
end
function mode.terms()
local bh=G.goal()
if OF.teams.in_play()then
if bh>0 then return OF.lang.fill("first side to mass @, or the most mass at the clock",tostring(bh))end
return OF.lang.t("the side with the most mass at the clock")
end
if bh>0 then return OF.lang.fill("first to mass @, or the biggest orb at the clock",tostring(bh))end
return OF.lang.t("the biggest orb at the clock")
end
function mode.cleanup()
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
OF.flat.release_pointer()
if m~=nil and G.rolling(m)then set_mario_action(m,ACT_IDLE,0)end
OF.util.publish_row(0,K.ROW,"")
OF.util.publish_row(0,K.FED,"")
OF.util.publish_row(0,K.BITE,"")
if OF.util.is_host()then
OF.util.publish(K.ARENA_KEY,"")
for cB=1,OF.botbrain.K.MOST do OF.gamemodes.publish(K.BOT_ROWS[cB],"")end
OF.util.publish(K.BOT_FED,"")
OF.util.publish(K.BOT_BITE,"")
end
if OF.flat.field~=nil and OF.flat.field.owner==K.KEY then OF.flat.close()end
G.forget()
G.bots_forget()
return true
end
function mode.standing(bi)
if not OF.util.can_play(bi)then return"AWAY"end
return nil
end
function mode.controls_lines()
return{OF.lang.t("Stick or mouse - roll"),OF.lang.t("A or left mouse button - split and lunge"),
OF.lang.t("B or right mouse button - throw a bite")}
end
function G.focus()
local b8=N.orbs
local mine=b8[OF.flat.my_global()]
if mine~=nil and mine.live then return mine end
local best,bM=nil,-1
for _,o in pairs(b8)do
if o.live then
local total=0
for _,p in ipairs(o.parts)do total=total+p.m end
if total>bM then best,bM=o,total end
end
end
return best
end
local R={}
local function bR(x,y)return x.m<y.m end
function mode.underlay()
local a=G.arena()
local X=OF.flat
if a==nil or not X.stands_here(a,0)then return end
local F=X.field
local focus=G.focus()
local fx,fz,want=a.x,a.z,a.reach*1.05
if focus~=nil then
fx,fz=focus.x,focus.z
want=K.SPAN_BASE+K.SPAN_PER*G.spread(focus.parts)
end
local cut=me.span==nil
me.span=cut and want or me.span+(want-me.span)*K.SPAN_EASE
if me.camX==nil or cut then me.camX,me.camZ=fx,fz end
local own=focus~=nil and focus.mine
me.camX=own and fx or me.camX+(fx-me.camX)*0.12
me.camZ=own and fz or me.camZ+(fz-me.camZ)*0.12
X.begin()
X.look(me.camX,me.camZ,me.span,cut)
X.floor("sheet",{half=a.reach,x=a.x,z=a.z})
X.draw_pellets(F,K.PELLET_RADIUS,function(v)return 10+G.radius(v)*0.5 end)
local n=0
for _,o in pairs(N.orbs)do
if o.live then
for _,p in ipairs(o.parts)do
n=n+1
local d=R[n]
if d==nil then
d={}
R[n]=d
end
d.o,d.p,d.m,d.thorn=o,p,p.m,nil
end
end
end
for _,t in ipairs(G.thorns(a))do
n=n+1
local d=R[n]
if d==nil then
d={}
R[n]=d
end
d.o,d.p,d.m,d.thorn=nil,nil,K.THORN_MASS,t
end
for i=n+1,#R do R[i]=nil end
table.sort(R,bR)
local cc=math.floor(me.frame/4)%2==0
for _,d in ipairs(R)do
if d.thorn~=nil then
X.sprite("of_flat_thorn",d.thorn.x,d.thorn.z,K.THORN_RADIUS*1.15,96,220,110,255)
else
local o,p=d.o,d.p
local aj=p.shownR or p.r
p.wasR=aj
aj=aj+(p.r-aj)*0.25
p.shownR=aj
local cd=(o.shield and cc)and 150 or 255
X.sprite("of_flat_orb",o.x+p.dx,o.z+p.dz,aj,o.r,o.g,o.b,cd,
o.px+(p.wasDx or p.dx),o.pz+(p.wasDz or p.dz),p.wasR)
p.wasDx,p.wasDz=p.dx,p.dz
end
end
for _,d in ipairs(R)do
if d.thorn==nil then
local o,p=d.o,d.p
local r=p.shownR or p.r
if X.on_screen(o.x+p.dx,o.z+p.dz,r)then
X.label(o.name,o.x+p.dx,o.z+p.dz-r*0.08,r*0.42,255,255,255,255,r*1.7,9,44)
if r*X.cam.k>26 then
local whole=math.floor(p.m+0.5)
if p.saidMass~=whole then p.saidMass,p.massText=whole,string.format("%.0f",whole)end
X.label(p.massText,o.x+p.dx,o.z+p.dz+r*0.36,
r*0.26,235,240,255,220,r*1.2,7,26)
end
end
end
end
X.finish()
end
function mode.hud()
if OF.gamemodes.role(0)~=K.ROLE then OF.flat.release_pointer()return end
if not G.in_room(0)then
OF.flat.release_pointer()
OF.gamemodes.away_banner("You are not on the field")
return
end
local m0=gMarioStates[0]
if G.rolling(m0)then OF.flat.read_pointer(m0.pos.x,m0.pos.z)else OF.flat.release_pointer()end
if OF.util.asks(OF.util,"legend")then OF.util.legend(mode.controls_lines())end
if OF.util.asks(OF.hud,"state_line")then
if#me.pieces==0 and me.started then
local left=math.max(0,K.RESPAWN_SECONDS-(G.now()-(me.deadAt or 0)))
OF.hud.state_line("orbstate",OF.lang.fill("Back in @",string.format("%.0f",math.ceil(left))),
{prio=60,tone="mute"})
else
local b9=G.goal()
local text=b9>0
and OF.lang.fill("Mass @ / @",tostring(math.floor(G.total()+0.5)),tostring(b9))
or OF.lang.fill("Mass @",tostring(math.floor(G.total()+0.5)))
OF.hud.state_line("orbstate",text,{prio=50,tone="mute"})
end
end
local bj=G.with_bots(OF.gamemodes.score_board(K.ROLE,ag))
if OF.util.asks(OF.gamemodes,"board_cap")then
bj=OF.gamemodes.board_cap(bj,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(djui_hud_get_screen_width()*0.03,djui_hud_get_screen_height()*0.24,
OF.lang.t("Mass"),bj,{width=200,column=130})
end
mode.boardOwn=true
mode.board=G.board
mode.contract={
syncKeys={"ofM_OrbArena","ofM_OrbBotFed","ofM_OrbBotBite",
"ofM_OrbBot1","ofM_OrbBot2","ofM_OrbBot3","ofM_OrbBot4","ofM_OrbBot5","ofM_OrbBot6",
"ofM_OrbBot7","ofM_OrbBot8","ofM_OrbBot9","ofM_OrbBot10","ofM_OrbBot11","ofM_OrbBot12"},
leaves=function(_,_)end,
endStats={},
controls={},
rules="Roll over pellets to grow and swallow smaller orbs; the biggest orb at the end, or the goal first, wins.",
}
if OF.packet_kind~=nil then
OF.packet_kind(K.BOT_PACKET,{round=true,fields={f="int",p="str"}},G.hear_bots)
end
OF.gamemodes.register(mode)
