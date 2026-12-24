OF=OF or{}
local G={}
OF.gm_railhaul=G
local ao="pushing the cart"
local ap="stopping the cart"
local aF="ofM_RhGame"
local aG="ofM_RhCart"
G.SETUP,G.PUSH,G.OVER,G.SWAP,G.DONE=1,2,3,4,5
G.IDLE,G.MOVING,G.CONTESTED,G.ROLLING=0,1,2,3
G.REACH=420
G.REACH_UP=300
G.SPEED=82
G.MULT={1.0,1.25,1.45}
G.ROLL_WAIT=8
G.ROLL_SPEED=30
G.OVER_GRACE=3
G.SETUP_SECS={12,10}
G.SWAP_SECS=7
G.LOST_GRACE=10
G.CLOCKS={
normal={start=120,add=75},
short={start=90,add=60},
long={start=160,add=100},
}
G.SUPPLY_R=170
G.SUPPLY_WAIT=15
G.CART_GEO="of_rh_cart_geo"
G.CART_K=4
G.SURVEY={track="rhTrack",checks="rhCheck",aid="rhAid"}
local function P()
return OF.util.optional("get_global_timer",0)or 0
end
local function ab(v,cB,cC)
if v<cB then return cB end
if v>cC then return cC end
return v
end
local a_,aK=nil,nil
function G.game()
local text=gGlobalSyncTable[aF]
if type(text)~="string"then return nil end
if text==a_ then return aK end
local f={}
for part in string.gmatch(text,"[^|]+")do f[#f+1]=part end
local g={
half=tonumber(f[1])or 1,atk=f[2]or"red",cps=tonumber(f[3])or 0,
phase=tonumber(f[4])or G.SETUP,left=tonumber(f[5])or 0,
h1done=f[6]=="1",h1dist=tonumber(f[7])or 0,h1used=tonumber(f[8])or 0,
serial=tonumber(f[9])or 0,
}
a_,aK=text,g
return g
end
function G.pack_game(g)
return string.format("%.0f|%s|%.0f|%.0f|%.0f|%.0f|%.0f|%.0f|%.0f",g.half,g.atk,g.cps,g.phase,
math.max(0,math.floor(g.left+0.999)),g.h1done and 1 or 0,math.floor(g.h1dist),
math.floor(g.h1used),g.serial)
end
local a0,aL,aM=nil,nil,0
function G.cart_wire()
local text=gGlobalSyncTable[aG]
if type(text)~="string"then return nil end
if text~=a0 then
local f={}
for part in string.gmatch(text,"[^|]+")do f[#f+1]=part end
a0=text
aL={p=tonumber(f[1])or 0,rate=tonumber(f[2])or 0,
state=tonumber(f[3])or G.IDLE,pushers=tonumber(f[4])or 0}
aM=P()
end
return aL
end
function G.pack_cart(p,rate,ck,bW)
return string.format("%.0f|%.0f|%.0f|%.0f",math.floor(p+0.5),math.floor(rate+0.5),ck,bW)
end
function G.place()
local bF=OF.gamemodes.roundLevel
if bF~=nil then return{level=bF.level,area=bF.area or 1}end
local bi=OF.util.asks(OF.gamemodes,"round_place")and OF.gamemodes.round_place()or nil
if bi~=nil and bi.level~=nil then return{level=bi.level,area=bi.area or 1}end
local cu=gNetworkPlayers[0]
if cu==nil then return nil end
return{level=cu.currLevelNum,area=cu.currAreaIndex}
end
local bj={set=nil}
function G.survey()
local place=G.place()
if place==nil then return nil end
local read,V=OF.gamemodes.venue_survey,OF.venues
local bQ=V~=nil and V.survey_for or nil
local key=(V~=nil and type(V.at)=="function")and V.at(place.level,place.area)or nil
local layout=(key~=nil and type(V.LAYOUTS)=="table")and V.LAYOUTS[key]or nil
local rows=type(layout)=="table"and layout.survey or nil
local c=bj
if c.set~=nil and c.read==read and c.forOf==bQ and c.level==place.level and c.area==place.area
and c.key==key and c.layout==layout and c.rows==rows then
return c.set
end
local ok,bZ=pcall(read,place)
if ok and type(bZ)=="table"then
c.set,c.read,c.forOf,c.level,c.area,c.key,c.layout,c.rows=
bZ,read,bQ,place.level,place.area,key,layout,rows
return bZ
end
c.set=nil
return nil
end
local ai,X=nil,nil
function G.track()
local place=G.place()
if place==nil then return nil end
local key=tostring(place.level)..":"..tostring(place.area)
if ai==key and X~=nil then return X end
local b_=G.survey()
local rows=b_~=nil and b_[G.SURVEY.track]or nil
if type(rows)~="table"or rows[2]==nil then
ai,X=key,nil
return nil
end
local b0,s={},0
for i,row in ipairs(rows)do
if i>1 then
local a=b0[i-1]
s=s+math.sqrt((row.x-a.x)^2+(row.y-a.y)^2+(row.z-a.z)^2)
end
b0[i]={x=row.x,y=row.y,z=row.z,s=s}
end
local t={pts=b0,len=s,checks={}}
for _,c in ipairs(b_[G.SURVEY.checks]or{})do
t.checks[#t.checks+1]=G.s_near(t,c.x,c.z)
end
table.sort(t.checks)
ai,X=key,t
return t
end
function G.s_near(t,x,z)
local best,bk=0,nil
for i=1,#t.pts-1 do
local a,b=t.pts[i],t.pts[i+1]
local dx,dz=b.x-a.x,b.z-a.z
local l2=dx*dx+dz*dz
local f=l2>0 and ab(((x-a.x)*dx+(z-a.z)*dz)/l2,0,1)or 0
local cK,pz=a.x+dx*f,a.z+dz*f
local d=(cK-x)^2+(pz-z)^2
if bk==nil or d<bk then best,bk=a.s+(b.s-a.s)*f,d end
end
return best
end
local function T(t,s)
local bR=t.pts
s=ab(s,0,t.len)
local lo,hi=1,#bR
while hi-lo>1 do
local b1=(lo+hi)//2
if bR[b1].s<=s then lo=b1 else hi=b1 end
end
local a,b=bR[lo],bR[hi]
local b2=b.s-a.s
local f=b2>0 and(s-a.s)/b2 or 0
return a.x+(b.x-a.x)*f,a.y+(b.y-a.y)*f,a.z+(b.z-a.z)*f
end
G.point_at=T
G.LOOK=90
function G.pose(t,s)
local x,y,z=T(t,s)
local cL,cM,cN=T(t,s-G.LOOK)
local cO,by,cP=T(t,s+G.LOOK)
local dx,dy,dz=cO-cL,by-cM,cP-cN
local b3=math.sqrt(dx*dx+dz*dz)
local yaw=math.floor(math.atan(dx,dz)*32768/math.pi+0.5)
local cl=b3>1 and math.floor(-math.atan(dy,b3)*32768/math.pi+0.5)or 0
return x,y,z,yaw,cl
end
local function ad(cv)
return cv=="red"and"blue"or"red"
end
function G.attackers()
local g=G.game()
return g~=nil and g.atk or nil
end
function G.side_of(bl)
if not OF.util.asks(OF.teams,"of")then return nil end
local bG=OF.teams.of(bl)
if bG~="red"and bG~="blue"then
if OF.util.asks(OF.teams,"in_play")and not OF.teams.in_play()then return"red"end
return nil
end
return bG
end
function G.attacking(bn)
local b4=G.side_of(bn)
return b4~=nil and b4==G.attackers()
end
function G.room(bx,cD)
local b5=G.survey()
if b5==nil then return nil,nil end
local n=ab((cD or 0)+1,1,3)
local spots=b5[(bx and"rhAtk"or"rhDef")..n]
local box=b5[(bx and"rhRoomA"or"rhRoomD")..n]
local b=nil
if type(box)=="table"and box[1]~=nil and box[2]~=nil then
b={x0=math.min(box[1].x,box[2].x),x1=math.max(box[1].x,box[2].x),
z0=math.min(box[1].z,box[2].z),z1=math.max(box[1].z,box[2].z),
y0=math.min(box[1].y,box[2].y)-100,y1=math.max(box[1].y,box[2].y)+700}
end
return type(spots)=="table"and spots or nil,b
end
local function inside(b,a1,aR)
aR=aR or 0
return b~=nil and a1~=nil and a1.x>=b.x0-aR and a1.x<=b.x1+aR
and a1.z>=b.z0-aR and a1.z<=b.z1+aR and a1.y>=b.y0 and a1.y<=b.y1
end
G.inside=inside
function G.spawn_spot(aN)
local g=G.game()
if g==nil then return nil end
local b6=G.attacking(aN)
local spots=G.room(b6,g.cps)
if spots==nil or spots[1]==nil then return nil end
local cE=gNetworkPlayers[aN]
local gi=cE~=nil and cE.globalIndex or 0
local at=spots[(gi%#spots)+1]
local place=G.place()
return{x=at.x,y=at.y,z=at.z,yaw=at.yaw,
level=place~=nil and place.level or nil,area=place~=nil and place.area or nil}
end
local H=nil
function G.host()
return H
end
local function bH(bf)
local pick=bf~=nil and bf.clock or nil
return G.CLOCKS[pick]or G.clock_now()
end
local function aH(half,cF,cm,h1)
return{
half=half,atk=cF,cps=0,phase=G.SETUP,
left=G.SETUP_SECS[half]or 10,clock=cm,
p=0,rate=0,state=G.IDLE,pushers=0,idle=0,over=0,
used=0,lost=0,sentAt=-100,sentText=nil,
h1done=h1~=nil and h1.done or false,h1dist=h1~=nil and h1.dist or 0,
h1used=h1~=nil and h1.used or 0,
serial=(H~=nil and H.serial or 0)+1,
}
end
local function J(h)
local text=G.pack_game(h)
if text~=h.gameSent then
h.gameSent=text
OF.util.publish(aF,text)
end
end
local function N(h,force)
local now=P()
local text=G.pack_cart(h.p,h.rate,h.state,h.pushers)
local stale=h.rate~=0 and now-h.sentAt>=15
if force or(text~=h.sentText and(stale or h.rateSent~=h.rate or h.stateSent~=h.state
or h.pushSent~=h.pushers))then
h.sentText,h.sentAt,h.rateSent,h.stateSent,h.pushSent=text,now,h.rate,h.state,h.pushers
OF.util.publish(aG,text)
end
end
function G.count_at(t,s,cG)
local x,y,z=T(t,s)
local place=G.place()
local a,d=0,0
for _,entry in ipairs(OF.gamemodes.participants())do
local i=entry.localIndex
local m,np=gMarioStates[i],gNetworkPlayers[i]
if m~=nil and np~=nil and m.pos~=nil and np.connected
and(place==nil or(np.currLevelNum==place.level and np.currAreaIndex==place.area))
and not OF.gamemodes.is_down(i)and(m.health or 0)>=0x100 then
local dx,dz=m.pos.x-x,m.pos.z-z
if dx*dx+dz*dz<=G.REACH*G.REACH and math.abs(m.pos.y-y)<=G.REACH_UP then
local b7=G.side_of(i)
if b7==cG then a=a+1 elseif b7~=nil then d=d+1 end
end
end
end
return a,d
end
local function bo(cH,cw)
local a,d=0,0
for _,entry in ipairs(OF.gamemodes.participants())do
local b8=G.side_of(entry.localIndex)
if b8==cH then a=a+1 elseif b8~=nil then d=d+1 end
end
if cw then return a>0 end
return a>0 and d>0
end
local function bp(cI)
for _,entry in ipairs(OF.gamemodes.participants())do
local b9=G.side_of(entry.localIndex)
if b9~=nil then
OF.gamemodes.set_role(entry.localIndex,b9==cI and ao or ap)
end
end
end
function G.compare(a,b)
if a.done~=b.done then return a.done and 1 or-1 end
if a.done then
if a.used~=b.used then return a.used<b.used and 1 or-1 end
return 0
end
local da,db=math.floor(a.dist/10),math.floor(b.dist/10)
if da~=db then return da>db and 1 or-1 end
return 0
end
local function cp(t,s)
return math.floor(ab(s/math.max(1,t.len),0,1)*100+0.5)
end
local function aj(t,s)
return string.format("%.1f%%",ab(s/math.max(1,t.len),0,1)*100)
end
local function aB(key)
if OF.util.asks(OF.teams,"side_name")then return OF.teams.side_name(key)end
return key
end
local function bg(key)
for _,ca in ipairs(OF.teams.LIST)do
if ca.key==key then return ca end
end
return nil
end
local function a2(t,first,a3)
local c=G.compare(first,a3)
if c==0 then
if first.done then
OF.gamemodes.finish("A draw - both sides delivered it in @.",
nil,OF.hud.clock(math.floor(first.used/10)))
else
OF.gamemodes.finish("A draw - both sides took it @ of the way.",nil,aj(t,first.dist))
end
return
end
local aV=c>0 and first or a3
local bI=c>0 and a3 or first
local bJ=bg(aV.side)
if aV.done and bI.done then
OF.gamemodes.finish("@ delivered the cart faster: @.",OF.gamemodes.team_winner(bJ),
aB(aV.side),OF.hud.clock(math.floor(aV.used/10)))
elseif aV.done then
OF.gamemodes.finish("@ delivered the cart; the other side took it @.",OF.gamemodes.team_winner(bJ),
aB(aV.side),aj(t,bI.dist))
else
OF.gamemodes.finish("@ pushed it further: @.",OF.gamemodes.team_winner(bJ),
aB(aV.side),aj(t,aV.dist).." / "..aj(t,bI.dist))
end
end
local a4
local function aq(t,done)
if H.solo then return a4(t,done)end
local result={side=H.atk,done=done,dist=done and t.len or H.p,used=H.used}
if H.half==1 then
local cQ={done=result.done,dist=result.dist,used=result.used}
H=aH(2,ad(H.atk),H.clock,cQ)
H.first=result
H.phase,H.left=G.SWAP,G.SWAP_SECS
bp(H.atk)
J(H)
N(H,true)
return
end
H.phase=G.DONE
J(H)
a2(t,H.first,result)
end
function a4(t,done)
H.phase=G.DONE
J(H)
if done then
OF.gamemodes.finish("Delivered in @.",nil,OF.hud.clock(math.floor(H.used/10)))
else
OF.gamemodes.finish("The cart reached @ of the line.",nil,aj(t,H.p))
end
end
function G.host_frame()
if H==nil then return end
local t=G.track()
if t==nil then
H.noTrack=(H.noTrack or 0)+1
if H.noTrack>150 then OF.gamemodes.abandon("This place has no rail for the cart.")end
return
end
H.frames=(H.frames or 0)+1
local tick=H.frames%30==0
if not bo(H.atk,H.solo)then
H.lost=H.lost+1
if H.lost>=G.LOST_GRACE*30 then
OF.gamemodes.abandon("Rail Haul lost a side.")
end
return
end
H.lost=0
if H.phase==G.SWAP then
if tick then H.left=H.left-1 end
if H.left<=0 then
H.phase,H.left=G.SETUP,G.SETUP_SECS[2]or 10
H.serial=H.serial+1
end
J(H)
return
end
if H.phase==G.SETUP then
if tick then H.left=H.left-1 end
if H.left<=0 then
H.phase,H.left=G.PUSH,H.clock.start
end
J(H)
N(H)
return
end
if H.phase~=G.PUSH and H.phase~=G.OVER then return end
H.used=H.used+1/3
local a,d=G.count_at(t,H.p,H.atk)
local a5=H.cps>0 and t.checks[H.cps]or 0
if a>0 and d==0 then
H.rate=G.SPEED*G.MULT[math.min(a,#G.MULT)]
H.state,H.idle=G.MOVING,0
elseif a>0 then
H.rate,H.state,H.idle=0,G.CONTESTED,0
else
H.idle=H.idle+1
if H.idle>G.ROLL_WAIT*30 and H.p>a5 then
H.rate,H.state=-G.ROLL_SPEED,G.ROLLING
else
H.rate,H.state=0,G.IDLE
end
end
H.pushers=a
H.p=ab(H.p+H.rate/30,a5,t.len)
if H.rate<0 and H.p<=a5 then H.rate,H.state=0,G.IDLE end
local bz=t.checks[H.cps+1]
if bz~=nil and H.p>=bz then
H.cps=H.cps+1
H.left=H.left+H.clock.add
if H.phase==G.OVER then H.phase=G.PUSH end
end
if H.half==2 and H.first~=nil then
local first=H.first
if not first.done and H.p>first.dist+10 and H.p<t.len then
N(H,true)
H.phase=G.DONE
J(H)
a2(t,first,{side=H.atk,done=false,dist=H.p,used=H.used})
return
end
if first.done and H.used>first.used and H.p<t.len then
N(H,true)
H.phase=G.DONE
J(H)
a2(t,first,{side=H.atk,done=false,dist=H.p,used=H.used})
return
end
end
if H.p>=t.len then
N(H,true)
aq(t,true)
return
end
if H.phase==G.PUSH then
if tick then H.left=H.left-1 end
if H.left<=0 then
H.left=0
if a>0 then
H.phase,H.over=G.OVER,G.OVER_GRACE*30
else
N(H,true)
aq(t,false)
return
end
end
else
if a>0 then
H.over=G.OVER_GRACE*30
else
H.over=H.over-1
if H.over<=0 then
N(H,true)
aq(t,false)
return
end
end
end
J(H)
N(H)
end
local cJ,aS="kit","classic"
local bh="One side pushes the ore cart to the end of the line, the other stops it.\n"
.."Stand at the cart to push it; more pushers, a little faster.\n"
.."A defender at the cart stops it; left alone it rolls back.\n"
.."Each checkpoint adds time and moves both spawn rooms up.\n"
.."Your own spawn is safe; only the attackers and their shots pass their glass.\n"
.."Defenders wait longer to come back, the further the cart has come.\n"
.."Clock at zero with an attacker on the cart: overtime.\n"
.."Then the sides swap. Delivered beats short; then time, then distance.\n"
.."Pick a class; R fires, L aims, Y grenade, B flash bang.\n"
.."Supply crates mend you and ready your grenade."
local bd="One side pushes the ore cart to the end of the line, the other stops it.\n"
.."Stand at the cart to push it; more pushers, a little faster.\n"
.."A defender at the cart stops it; left alone it rolls back.\n"
.."Each checkpoint adds time and moves both spawn rooms up.\n"
.."Your own spawn is safe; only the attackers and their shots pass their glass.\n"
.."Defenders wait longer to come back, the further the cart has come.\n"
.."Clock at zero with an attacker on the cart: overtime.\n"
.."Then the sides swap. Delivered beats short; then time, then distance.\n"
.."No weapons: punch and kick them off the cart.\n"
.."Supply crates mend you."
local mode={
key="railhaul",
name="Rail Haul",
blurb="push the ore cart down the line, stop theirs - then swap sides",
blurbTeams="push the ore cart down the line, stop theirs - then swap sides",
how=bh,
aims={[ao]="Push the cart to the end of the line.",
[ap]="Keep the cart from the end of the line."},
lobbyRules={interactions=PLAYER_INTERACTIONS_PVP},
minPlayers=1,
sidesFrom=2,
teams="always",
minPerSide=1,
symmetric=false,
noMatchPoint=true,
pinsOnPlayers=false,
maps={},
defaultLimit=0,
music=SEQ_LEVEL_HOT,
boardTitle="Score",
kitFrom="shooter",
kitKeepsMaps=true,
room={sweep={"cannons"},rules={waterheal=1}},
options={
{key="clock",name="Clock",
help="the time to the first checkpoint, and what each one adds",
choices={
{key="normal",name="normal",help="2:00, and 1:15 a checkpoint"},
{key="short",name="short",help="1:30, and 1:00 a checkpoint"},
{key="long",name="long",help="2:40, and 1:40 a checkpoint"},
}},
},
}
G.mode=mode
mode.KIT_ROW={
key="style",name="Game style",
help="with the shooter's weapons, or the round without them",
choices={
{key=cJ,name="shooter",
help="classes, grenades, flash bangs and sprint - only weapons hurt"},
{key=aS,name="Classic (no weapons)",
help="no guns: push the cart and fight for it with your fists"},
},
}
table.insert(mode.options,1,mode.KIT_ROW)
OF.gamemodes.options_changed()
G.WAIT_ATK,G.WAIT_DEF,G.WAIT_DEF_MORE=3,5,4
function G.respawn_wait()
if G.attacking(0)then return G.WAIT_ATK end
local t=G.track()
local share=0
if t~=nil and(t.len or 0)>0 and G.shown_progress~=nil then
share=ab((G.shown_progress(t)or 0)/t.len,0,1)
end
return G.WAIT_DEF+G.WAIT_DEF_MORE*share
end
G.SPAWN_KIT={family="sides",wait=3,protect=0,own=false,waitFor=G.respawn_wait,
why="Hero shooters' escort rounds: three seconds for an attacker, five to nine for a defender (longer "
.."the further the cart has come) in the side's spawn room, which moves up with every checkpoint, "
.."held and untouchable under the countdown."}
G.SPAWN_CLASSIC=nil
local a6=mode.room
local bK={sweep={"cannons"},rules={bubble=0,waterheal=1}}
local ag={sniper=function()return 2 end}
function G.kit_on()
local modes=OF.gamemodes
if modes==nil or type(modes.option_showing)~="function"then return true end
return modes.option_showing(mode.key,"style")~=aS
end
local function aC(cq,on)
if type(cq)=="table"then cq[mode.key]=on and true or nil end
end
local bq=nil
function G.wear_variant(on)
if on==nil then on=G.kit_on()end
if on==bq then return on end
bq=on
mode.shooterKit=on
mode.roundKills=on
mode.noFriendlyFire=on
mode.noLeaderMark=on
mode.tagRule=on and"shooter"or nil
mode.shooterMoves=on
mode.cheatsGiven=on and ag or nil
mode.room=on and bK or a6
mode.how=on and bh or bd
local modes=OF.gamemodes
if modes~=nil then
aC(modes.FIRSTPERSON_MODES,on)
aC(modes.AIM_ON_L,on)
if type(modes.SPAWN_RULES)=="table"then
if G.SPAWN_CLASSIC==nil then
G.SPAWN_CLASSIC=modes.SPAWN_RULES[mode.key]
if type(G.SPAWN_CLASSIC)=="table"then G.SPAWN_CLASSIC.waitFor=G.respawn_wait end
end
modes.SPAWN_RULES[mode.key]=on and G.SPAWN_KIT or G.SPAWN_CLASSIC
end
end
if OF.arms~=nil then aC(OF.arms.MODES,on)end
if OF.input~=nil then aC(OF.input.SPACE_JUMP_MODES,on)end
if OF.markers~=nil and type(OF.markers.MAP)=="table"then aC(OF.markers.MAP.FIXED,on)end
return on
end
local function R()
return bq==true and OF.shooter~=nil
end
function mode.row_shown(bA,pick)
if pick("style")~=aS then return true end
if bA==OF.gamemodes.FIRSTPERSON_ROW then return false end
local rows=OF.shooter~=nil and OF.shooter.KIT_ROWS or nil
for _,row in ipairs(rows or{})do
if row==bA then return false end
end
return true
end
function mode.kit_lent()
for at,row in ipairs(mode.options)do
if row==mode.KIT_ROW then table.remove(mode.options,at)break end
end
table.insert(mode.options,1,mode.KIT_ROW)
OF.gamemodes.options_changed()
if type(mode.cheatsGiven)=="table"and mode.cheatsGiven~=ag then
ag.sniper=mode.cheatsGiven.sniper or ag.sniper
end
mode.cheatsGiven=bq~=false and ag or nil
end
OF.gamemodes.hook("railhaul",HOOK_UPDATE,function()G.wear_variant()end)
G.wear_variant(true)
function G.clock_now()
return G.CLOCKS[OF.gamemodes.option_showing(mode.key,"clock")or"normal"]or G.CLOCKS.normal
end
function mode.terms()
local c=G.clock_now()
return OF.lang.fill("two halves - @ to the first checkpoint, @ more at each",
OF.hud.clock(c.start),OF.hud.clock(c.add))
end
function mode.setup(players,bX)
G.wear_variant()
local first="red"
local sides={}
for _,entry in ipairs(players)do
local cb=G.side_of(entry.localIndex)
if cb~=nil then sides[cb]=true end
end
local cc=not(sides.red and sides.blue)
if cc and sides.blue then first="blue"end
for _,entry in ipairs(players)do
local cx=G.side_of(entry.localIndex)
OF.gamemodes.set_role(entry.localIndex,cx==ad(first)and ap or ao)
end
H=aH(1,first,bH(bX),nil)
H.solo=cc
J(H)
N(H,true)
OF.util.report(OF.rules.lend("interactions","railhaul",PLAYER_INTERACTIONS_PVP))
end
function mode.late_join(br)
return G.attacking(br)and ao or ap
end
local aD=0
local U,av=nil,false
local mine={placed=nil,supply={},heartSpin={},pushFrames=0,contestFrames=0,cpsSeen=nil,
phaseSeen=nil,halfSeen=nil,stateSeen=nil,shown=0,shownAt=nil,warned=0}
function mode.on_start()
U,av=nil,false
G.wear_variant()
if R()then
aD=OF.shooter.kill_seq()
OF.shooter.kit_start()
end
mine={placed=nil,supply={},heartSpin={},pushFrames=0,contestFrames=0,cpsSeen=nil,
phaseSeen=nil,halfSeen=nil,stateSeen=nil,shown=0,shownAt=nil,warned=0}
ai,X=nil,nil
end
function mode.cleanup()
OF.rules.give_back("interactions","railhaul")
if R()then OF.shooter.kit_stop()end
H=nil
ai,X=nil,nil
if OF.util.is_host()then
OF.util.publish(aF,nil)
OF.util.publish(aG,nil)
end
end
function mode.host_update()
if H==nil and OF.util.is_host()then
local g=G.game()
local c=G.cart_wire()
if g==nil then return end
H=aH(g.half,g.atk,G.CLOCKS.normal,{done=g.h1done,dist=g.h1dist,used=g.h1used})
H.cps,H.phase,H.left,H.serial=g.cps,g.phase,g.left,g.serial
if c~=nil then H.p=c.p end
H.clock=G.clock_now()
if g.half==2 then
H.first={side=ad(g.atk),done=g.h1done,dist=g.h1dist,used=g.h1used}
end
end
G.host_frame()
end
function mode.on_timeout()
local t=G.track()
if H==nil or t==nil then
OF.gamemodes.abandon("Rail Haul ran out of time.")
return
end
aq(t,false)
end
function mode.overtime()
return false
end
local ak,ah=nil,nil
function G.shown_progress(t)
local c=G.cart_wire()
if c==nil or t==nil then return 0 end
local now=P()
local target=c.p+c.rate*ab(now-aM,0,20)/30
local g=G.game()
local cd=(g~=nil and g.cps>0)and(t.checks[g.cps]or 0)or 0
target=ab(target,math.min(cd,c.p),t.len)
if ak==nil or ah==nil or now-ah>5 or math.abs(target-ak)>400 then
ak=target
elseif now~=ah then
ak=ak+(target-ak)*0.35
end
ah=now
return ak
end
local function aw(m)
local at=G.spawn_spot(0)
if at==nil or not OF.util.asks(OF.doorways,"put_at")then return false end
local cy=gNetworkPlayers[0]
if cy==nil or(at.level~=nil and cy.currLevelNum~=at.level)
or(at.area~=nil and cy.currAreaIndex~=at.area)then
return false
end
local put=OF.doorways.put_at(m,at.x,at.y+10,at.z)==true
if put then
if type(at.yaw)=="number"then
m.faceAngle.y=at.yaw
if m.marioObj~=nil then m.marioObj.oFaceAngleYaw=at.yaw end
end
m.health=0x880
OF.util.camera_behind_soon()
end
return put
end
G.place_me=aw
function G.respawn_owed(at)if at~=nil then U=at end return U end
local function aA(m)
local modes=OF.gamemodes
local bL=modes.died_inside()
if bL and not av then
local ok,at=pcall(mode.death_place,modes.died_at())
U=(ok and type(at)=="table"and type(at.x)=="number")and at or nil
end
av=bL
if bL or U==nil then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then return false end
local at=U
U=nil
local cz=gNetworkPlayers[0]
if cz==nil or(at.level~=nil and cz.currLevelNum~=at.level)
or(at.area~=nil and cz.currAreaIndex~=at.area)then
return false
end
if not OF.util.asks(OF.doorways,"put_at")then return false end
local put=OF.doorways.put_at(m,at.x,at.y+10,at.z)==true
if put then
OF.util.camera_behind_soon()
OF.gamemodes.put_back_body(m,true)
end
return put
end
function mode.side_place(a7)
local g=G.game()
if g==nil then return nil end
if a7==nil then
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then return nil end
a7="red"
end
if a7~="red"and a7~="blue"then return nil end
local spots=G.room(a7==g.atk,g.cps)
if spots==nil or spots[1]==nil then return nil end
local x,z=0,0
for _,at in ipairs(spots)do x,z=x+at.x,z+at.z end
local place=G.place()
return{x=x/#spots,y=spots[1].y,z=z/#spots,yaw=spots[1].yaw,
level=place~=nil and place.level or nil,area=place~=nil and place.area or nil}
end
function mode.side_slot(bM,place,count)
local _=count
local g=G.game()
if g==nil then return nil end
if bM==nil then bM="red"end
local spots=G.room(bM==g.atk,g.cps)
if spots==nil or spots[1]==nil then return nil end
local at=spots[((place or 1)-1)%#spots+1]
local bS,bT=nil,nil
if type(at.yaw)=="number"then
local a=at.yaw*math.pi/32768
bS,bT=at.x+math.sin(a)*500,at.z+math.cos(a)*500
end
return{x=at.x,y=at.y,z=at.z,faceX=bS,faceZ=bT}
end
function mode.death_place(from)
local _=from
return G.spawn_spot(0)
end
local function bs(m,g)
if m.pos==nil or OF.gamemodes.is_down(0)then return end
local a8=G.attacking(0)
local _,own=G.room(a8,g.cps)
local _,bB=G.room(not a8,g.cps)
if g.phase==G.SETUP and a8 and own~=nil and not inside(own,m.pos,60)then
if aw(m)and P()-mine.warned>60 then
mine.warned=P()
OF.hud.banner("timecall",OF.lang.t("THE DOORS OPEN AT GO"))
end
return
end
if bB~=nil and inside(bB,m.pos,-40)then
if aw(m)and P()-mine.warned>60 then
mine.warned=P()
OF.hud.banner("timecall",OF.lang.t("THAT SPAWN ROOM IS THEIRS"))
end
end
end
local function supply(m,now)
local cr=G.survey()
local list=cr~=nil and cr[G.SURVEY.aid]or nil
if type(list)~="table"or m.pos==nil then return end
for i,at in ipairs(list)do
local cn=(mine.supply[i]or-100000)<=now
local dx,dy,dz=m.pos.x-at.x,m.pos.y-at.y,m.pos.z-at.z
if cn and dx*dx+dz*dz<=G.SUPPLY_R*G.SUPPLY_R and math.abs(dy)<200 then
local cA=(m.health or 0)<0x880
local ce=R()and OF.util.asks(OF.shooter,"grenade_cooldown")
and OF.shooter.grenade_cooldown()>0
if cA or ce then
m.health=0x880
if ce and OF.util.asks(OF.shooter,"grenade_ready")then OF.shooter.grenade_ready()end
mine.supply[i]=now+G.SUPPLY_WAIT*30
OF.gamemodes.round_sound(SOUND_GENERAL_HEART_SPIN)
end
end
end
end
local function aO(n)
if n<=0 then return end
OF.util.publish_row(0,"ofScore",OF.util.row_score(gPlayerSyncTable[0])+n)
end
local function bN(m)
if not R()then return end
aA(m)
if not OF.util.can_play(0)then return end
OF.shooter.work_the_kit(m)
local seq=OF.shooter.kill_seq()
if seq>aD then
aO(seq-aD)
aD=seq
end
end
function mode.update()
local modes=OF.gamemodes
if modes.state()~=modes.ACTIVE then return end
local m=gMarioStates[0]
if m==nil then return end
G.wear_variant()
bN(m)
if not R()then aA(m)end
local g=G.game()
local t=G.track()
if g==nil or t==nil or not OF.util.can_play(0)then return end
local now=P()
if mine.placed~=g.serial and(g.phase==G.SETUP or g.phase==G.PUSH or g.phase==G.OVER)then
if aw(m)then mine.placed=g.serial end
end
if g.phase==G.SETUP or g.phase==G.PUSH or g.phase==G.OVER then
bs(m,g)
supply(m,now)
G.room_guard(m,g)
end
if mine.halfSeen~=nil and mine.halfSeen~=g.half then
OF.hud.banner("sideswitch",OF.lang.t("SIDE SWITCH"),
G.attacking(0)and OF.lang.t("Your side pushes now")or OF.lang.t("Your side defends now"))
end
if mine.cpsSeen~=nil and g.cps>mine.cpsSeen and g.half==mine.halfSeen then
local bC=G.attacking(0)
OF.hud.banner("objective",OF.lang.fill("CHECKPOINT @",g.cps),
OF.lang.fill("+@ on the clock",OF.hud.clock(G.clock_now().add)),{side=bC and"us"or"them"})
local c=G.cart_wire()
if bC and c~=nil and c.state==G.MOVING then
local x,y,z=T(t,G.shown_progress(t))
if m.pos~=nil and(m.pos.x-x)^2+(m.pos.z-z)^2<=G.REACH*G.REACH
and math.abs(m.pos.y-y)<=G.REACH_UP then
aO(3)
end
end
end
if mine.phaseSeen~=nil and mine.phaseSeen~=g.phase then
if g.phase==G.OVER then
OF.hud.banner("overtime",OF.lang.t("OVERTIME"),OF.lang.t("Stay on the cart"))
elseif g.phase==G.PUSH and mine.phaseSeen==G.SETUP then
OF.hud.banner("round",OF.lang.t("THE DOORS ARE OPEN"),
G.attacking(0)and OF.lang.t("Push the cart")or OF.lang.t("Stop the cart"))
end
end
mine.halfSeen,mine.cpsSeen,mine.phaseSeen=g.half,g.cps,g.phase
if(g.phase==G.PUSH or g.phase==G.SETUP)and g.left>0 and g.left<=10 then
modes.tick_down(g.left)
end
local c=G.cart_wire()
if c~=nil and m.pos~=nil and not modes.is_down(0)then
local x,y,z=T(t,G.shown_progress(t))
local near=(m.pos.x-x)^2+(m.pos.z-z)^2<=G.REACH*G.REACH
and math.abs(m.pos.y-y)<=G.REACH_UP
if near and G.attacking(0)and c.state==G.MOVING then
mine.pushFrames=mine.pushFrames+1
if mine.pushFrames%60==0 then aO(1)end
elseif near and not G.attacking(0)and(c.state==G.CONTESTED)then
mine.contestFrames=mine.contestFrames+1
if mine.contestFrames%60==0 then aO(1)end
end
end
end
local aa,aI=nil,nil
function G.cart_model()
if aa~=nil then return aa or nil end
local id=nil
if OF.util.optional("mod_file_exists",false,"actors/"..G.CART_GEO..".bin")then
id=OF.util.optional("smlua_model_util_get_id",nil,G.CART_GEO)
end
if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then
aa=id
return id
end
local now=P()
aI=aI or now
if now-aI<90 then return nil end
aa=rawget(_G,"E_MODEL_BREAKABLE_BOX")or false
return aa or nil
end
G.CART_BODY={w=230,h=200,d=330}
local aJ=nil
local function aW()
if aJ==nil then
aJ=OF.util.optional("smlua_collision_util_get",nil,"of_ak_box_col")or false
end
return aJ or nil
end
local function am(o)
if o==nil then return end
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE)
o.oCollisionDistance,o.oDrawingDistance=1000,20000
end
local function aT(o)
if o==nil or o.activeFlags==0 then return end
local mesh=aW()
if mesh==nil then return end
o.collisionData=mesh
OF.util.optional("load_object_collision_model",nil)
end
G.CART_BHV=nil
if type(hook_behavior)=="function"then
local ok,id=pcall(hook_behavior,nil,OBJ_LIST_SURFACE or 9,false,am,aT,
"of rail haul cart body")
if ok then G.CART_BHV=id end
end
local function aP(x,y,z,yaw,co)
if G.CART_BHV==nil then return end
local aU=OF.gamemodes.show_token("rhCartBody",E_MODEL_NONE or 0,{x=x,y=y,z=z},nil,
G.CART_BHV)
if aU==nil then return end
aU.oFaceAngleYaw,aU.oMoveAngleYaw=yaw,yaw
aU.oFaceAnglePitch,aU.oFaceAngleRoll=co or 0,0
local b=G.CART_BODY
OF.util.optional("obj_scale_xyz",nil,aU,b.w/200,b.h/200,b.d/200)
end
G.BARRIER_GEO="of_blk_glassblock_geo"
G.BARRIER_HIGH,G.BARRIER_THICK,G.BARRIER_IN=590,24,12
local al=nil
local aE=setmetatable({},{__mode="k"})
local ax=false
local function aX()
if al==nil then
local id=OF.util.optional("smlua_model_util_get_id",nil,G.BARRIER_GEO)
al=(type(id)=="number"and id~=E_MODEL_ERROR_MODEL)and id or false
end
return al or nil
end
local function a9(o)
if o==nil or o.activeFlags==0 or aE[o]then return end
local mesh=aW()
if mesh==nil then return end
o.collisionData=mesh
OF.util.optional("load_object_collision_model",nil)
end
G.BARRIER_BHV=nil
if type(hook_behavior)=="function"then
local ok,id=pcall(hook_behavior,nil,OBJ_LIST_SURFACE or 9,false,am,a9,
"of rail haul start barrier")
if ok then G.BARRIER_BHV=id end
end
local function ba()
for k=1,4 do OF.gamemodes.hide_token("rhBarrier"..k)end
end
local function aY(b,solid)
local model=aX()
if b==nil or model==nil or G.BARRIER_BHV==nil then return end
local aZ,aQ=G.BARRIER_IN,G.BARRIER_THICK
local cf,x1,z0,z1=b.x0+aZ,b.x1-aZ,b.z0+aZ,b.z1-aZ
local y=b.y0+100
local walls={
{(cf+x1)/2,z0,x1-cf+aQ,true},{(cf+x1)/2,z1,x1-cf+aQ,true},
{cf,(z0+z1)/2,z1-z0+aQ,false},{x1,(z0+z1)/2,z1-z0+aQ,false},
}
for k,w in ipairs(walls)do
local o=OF.gamemodes.show_token("rhBarrier"..k,model,{x=w[1],y=y,z=w[2]},nil,
G.BARRIER_BHV)
if o~=nil then
o.oFaceAnglePitch,o.oFaceAngleRoll=0,0
o.oFaceAngleYaw=w[4]and 0 or 0x4000
aE[o]=not solid or nil
OF.util.optional("obj_scale_xyz",nil,o,w[3]/200,G.BARRIER_HIGH/200,aQ/200)
end
end
end
function G.barrier_up(g)
return g~=nil and(g.phase==G.SETUP or g.phase==G.PUSH or g.phase==G.OVER)
end
local function bb()
local g=G.game()
local up=G.barrier_up(g)
if up then
local _,b=G.room(true,g.cps)
aY(b,not G.attacking(0))
if ax=="setup"and g.phase~=G.SETUP then
OF.gamemodes.round_sound(SOUND_GENERAL_SHORT_STAR or SOUND_MENU_STAR_SOUND)
end
ax=g.phase==G.SETUP and"setup"or"live"
else
ba()
ax=false
end
end
function G.room_guard(m,g)
if m==nil or m.pos==nil or g==nil or not G.barrier_up(g)then return false end
local _,own=G.room(G.attacking(0),g.cps)
if own==nil or not inside(own,m.pos,-G.BARRIER_IN)then return false end
if(m.invincTimer or 0)<2 then m.invincTimer=2 end
m.hurtCounter=0
return true
end
function mode.scenery()
local modes=OF.gamemodes
local bU=modes.state()
local over=modes.is_over()and not modes.sceneryGone
if bU~=modes.ACTIVE and bU~=modes.COUNTDOWN and not over then return end
if not over then bb()end
local t=G.track()
if t==nil then return end
local s=G.shown_progress(t)
local x,y,z,yaw,bV=G.pose(t,s)
local model=G.cart_model()
aP(x,y,z,yaw,bV)
if model~=nil then
local bD=modes.show_token("rhCart",model,{x=x,y=y,z=z},0)
if bD~=nil then
bD.oFaceAngleYaw,bD.oMoveAngleYaw=yaw,yaw
bD.oFaceAnglePitch=bV
if model==aa and model~=rawget(_G,"E_MODEL_BREAKABLE_BOX")then
OF.util.optional("obj_scale",nil,bD,1/G.CART_K)
end
end
end
local cs=G.survey()
local list=cs~=nil and cs[G.SURVEY.aid]or nil
local heart=rawget(_G,"E_MODEL_HEART")
if type(list)=="table"and heart~=nil then
local now=P()
local m=gMarioStates[0]
for i,at in ipairs(list)do
local name="rhAid"..i
if(mine.supply[i]or-100000)>now then
modes.hide_token(name)
mine.heartSpin[i]=nil
else
local spin=mine.heartSpin[i]or 400
local inside=m~=nil and m.pos~=nil
and(m.pos.x-at.x)^2+(m.pos.z-at.z)^2<=G.SUPPLY_R*G.SUPPLY_R
and math.abs(m.pos.y-at.y)<200
if inside then
spin=math.floor(200*math.abs(m.forwardVel or 0))+1000
else
spin=math.max(400,spin-50)
end
mine.heartSpin[i]=spin
local ct=modes.show_token(name,heart,{x=at.x,y=at.y+120,z=at.z},spin)
if ct~=nil and OF.util.asks(OF.slots,"keep_flat")then OF.slots.keep_flat(ct)end
end
end
end
end
local bt={
[G.IDLE]="STOPPED",[G.MOVING]="PUSHING",[G.CONTESTED]="CONTESTED",[G.ROLLING]="ROLLING BACK",
}
local function ae(key)
local bu=bg(key)
if bu==nil then return OF.hud.C.neutral end
return{bu.r,bu.g,bu.b}
end
function G.draw_bar(t,g,c,s)
local Hd=OF.hud
local sw=Hd.screen()
local w=math.min(460,math.floor(sw*0.42))
local x0=math.floor(sw/2-w/2)
local y0=(Hd.ROUND_TOP_H or 136)+6
local h=10
local cg=g.atk
local col=ae(cg)
Hd.rect(x0-3,y0-3,w+6,h+6,Hd.C.plate,200)
Hd.rect(x0,y0,w,h,Hd.C.plateHi,230)
local f=ab(s/math.max(1,t.len),0,1)
Hd.rect(x0,y0,math.floor(w*f+0.5),h,col,240)
for i,cR in ipairs(t.checks)do
local cS=x0+math.floor(w*cR/t.len+0.5)
local bY=g.cps>=i
Hd.diamond(cS,y0+h/2,9,bY and Hd.C.target or Hd.C.ink,255)
end
Hd.diamond(x0+w,y0+h/2,9,Hd.C.ink2,255)
if g.half==2 then
local mark=g.h1done and t.len or g.h1dist
local mx=x0+math.floor(w*ab(mark/t.len,0,1)+0.5)
Hd.rect(mx-1,y0-6,3,h+12,ae(ad(cg)),255)
end
local px=x0+math.floor(w*f+0.5)
Hd.rect(px-5,y0-5,10,h+10,Hd.C.outline,255)
Hd.rect(px-3,y0-3,6,h+6,Hd.C.ink,255)
local word=OF.lang.t(bt[c.state]or"STOPPED")
local bO=c.state==G.CONTESTED and Hd.C.warn or(c.state==G.ROLLING and Hd.C.bad or Hd.C.ink)
if g.phase==G.SETUP then
word,bO=OF.lang.fill("DOORS OPEN IN @",g.left),Hd.C.ink2
elseif g.phase==G.SWAP then
word,bO=OF.lang.fill("SIDE SWITCH IN @",g.left),Hd.C.info
end
local ty=y0+h+8
Hd.text(word,sw/2,ty,"caption",bO,255,"center")
if c.state==G.MOVING and g.phase~=G.SETUP and g.phase~=G.SWAP then
local n=math.min(c.pushers,#G.MULT)
local wx=sw/2+Hd.ink_width(word,"caption")/2+10
for k=1,n do
Hd.chevron(wx+(k-1)*9,ty+7,0,6,2,col,255)
end
end
local bE=G.attacking(0)
if G.side_of(0)~=nil then
Hd.text(bE and OF.lang.t("ATTACK")or OF.lang.t("DEFEND"),x0-12,y0-2,"caption",
bE and col or ae(ad(cg)),255,"right")
end
Hd.text(OF.lang.fill("HALF @/2",g.half),x0+w+14,y0-2,"caption",Hd.C.ink2,255,"left")
end
function mode.hud()
local g=G.game()
local c=G.cart_wire()
local t=G.track()
if g~=nil and c~=nil and t~=nil and OF.util.asks(OF.hud,"rect")then
pcall(G.draw_bar,t,g,c,G.shown_progress(t))
end
if R()then OF.shooter.kit_hud()end
end
function mode.clock_face()
local g=G.game()
if g==nil then return nil end
if g.phase==G.OVER then return{text=OF.lang.t("OVERTIME"),tone="warn"}end
return{timer=g.left}
end
local function ay(key)
local g=G.game()
local t=G.track()
if g==nil or t==nil then return 0 end
if key==g.atk then
local c=G.cart_wire()
return c~=nil and cp(t,c.p)or 0
end
if g.half==2 then return g.h1done and 100 or cp(t,g.h1dist)end
return 0
end
G.side_score=ay
function mode.cluster()
local out=OF.gamemodes.side_cluster(ay,100)
if R()and OF.util.asks(OF.shooter,"with_pips")then return OF.shooter.with_pips(out)end
return out
end
function mode.standing(bw)
local ch=G.side_of(bw)
if ch==nil then return nil end
return tostring(ay(ch)).."%"
end
local O={id="cart",icon={name="pip"}}
local az={}
function mode.targets(ci)
local _=ci
az[1]=nil
local g,t,c=G.game(),G.track(),G.cart_wire()
if g==nil or t==nil or c==nil then return nil end
local x,y,z=T(t,G.shown_progress(t))
O.pos={x=x,y=y+230,z=z}
O.label=OF.lang.t("Cart")
local col=ae(g.atk)
O.tone=col
O.icon.fill=col
O.contested=c.state==G.CONTESTED
O.urgent=c.state==G.MOVING and not G.attacking(0)
O.priority,O.compass=90,"offscreen"
az[1]=O
return az
end
function mode.may_attack(bP,cj)
local _,_=bP,cj
return not R()
end
function mode.pauseControls()
if not R()then return nil end
return OF.shooter.kit_controls(mode)
end
function mode.pauseRows()
if R()and OF.util.asks(OF.arms,"pause_rows")then return OF.arms.pause_rows()end
return{}
end
mode.target_now=function()return 100 end
mode.contract={
syncKeys={"ofM_RhCart","ofM_RhGame"},
death="fake",
respawn="own",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Score","Deaths"},
teamScore=true,
controls={
{button="R",text="Fire"},
{button="L",text="Aim"},
{button="Y",text="Grenade"},
},
rules="Two halves. Push the ore cart along the track while no defender stands at it; checkpoints add "
.."time and move the spawn rooms up; overtime while you touch the cart. Then swap sides: delivered "
.."beats short, then the faster push, then the longer one.",
}
function mode.end_stat(key,i)
if key=="Score"then return OF.util.score(i)end
if key=="Deaths"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
