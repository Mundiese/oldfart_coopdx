OF=OF or{}
local K={}
K.ROLE_RIDE="riding"
K.ROLE_OUT="out"
K.RULE_KEY="ofM_SbRule"
K.PTS_KEY="ofM_SbPts"
K.COINS_KEY="ofM_SbCoins"
K.SHINE_KEY="ofM_SbShine"
local b6="ofSbState"
local bd="ofSbGrab"
K.ROW_KEY,K.GRAB_KEY=b6,bd
K.PACKET_THROW="ofSbThrow"
K.PACKET_BURST="ofSbBurst"
K.DIGITS="0123456789abcdefghijklmnopqrstuv"
K.BACK_MIN,K.BACK_MAX=60,120
K.FRENZY_SECONDS=30
K.FRENZY_BACK=0.5
K.PICK_REACH=150
K.SPOT_SCATTER=300
K.SPOT_CLEAR=800
K.SPOT_STEP=90
K.POINTS_WANT=28
K.STACK_BASE,K.STACK_STEP=170,80
K.STACK_LEAN,K.STACK_LEAN_MOST=0.6,60
K.STACK_DRAWN_MOST=5
K.FLIGHT_FRAMES=24
K.GRAVITY=3
K.FIRE_GAP=12
K.DIRECT_REACH=90
K.FLIGHT_LIFE=120
K.MINE_BACK=180
K.MINE_ARM=20
K.MINE_REACH=120
K.MINE_LIFE=150
K.MOVING_MOST=32
K.BLAST=350
K.TUMBLE_INSIDE=150
K.BODY_TALL=160
K.BOMB_JUMP_UP=58
K.WARN_FALLING=700
K.WARN_MINE=400
K.INVINCIBLE=100
K.LAKITU_FRAMES=45
K.LAKITU_LIFT=500
K.LAKITU_MANUAL=30
K.LAKITU_DROP_SPEED=24
K.EMPTY_WAIT=60
K.FALL_BELOW=1500
K.PUSH_OFF=30
K.REMOUNT_FRAMES=15
K.COMEBACK_BALLOONS=3
K.CATCH_UP_BEHIND=3
K.RAM_SPEED=56
K.RAM_REACH=120
K.SHINE_PER=5
K.SHINE_MOST=3
K.SHINE_REACH=225
K.SHINE_OVER=480
K.SHINE_BAR=40
K.SHINE_DROP=5
K.SHINE_FLOOR=15
K.SHINE_POP=15
K.SHINE_GRAVITY=1.0
K.SHINE_BOUNCE=0.55
K.SHINE_BOUNCES=5
K.SHINE_REGRAB=60
K.SHINE_REASK=30
K.BALLOON_Y,K.BALLOON_R=110,70
K.CAR_DROP=60
K.BALLOON_SCALE=0.9
K.HELD={["5"]=5,["3"]=3,["10"]=10}
K.FALL_CREDIT=60
K.BOX_HEIGHT=100
K.COIN_SLOTS_FEW=12
K.COIN_SLOTS_MIN,K.COIN_SLOTS_MOST,K.COIN_SLOTS_PER_RIDER=24,60,2
K.COIN_SPEED_MOST=10
K.DROP_LEAST,K.DROP_LIGHT,K.DROP_FALL=3,2,3
K.LAUNCH_REACH,K.LAUNCH_UP,K.LAUNCH_AHEAD,K.LAUNCH_AGAIN=320,96,52,45
K.STAR_SLOW=0.9
K.SHINE_BAR_FEW=30
K.ROLLS={
balloon={{2,{koopa=24,three=6,red=18,goomba=14,fakebox=8,bobomb=6,mushroom=8,
feather=12,boo=4}},
{5,{koopa=14,three=10,red=24,goomba=6,fakebox=5,bobomb=8,mushroom=5,
triple=6,feather=8,star=6,boo=4,pow=4}},
{999,{koopa=6,three=14,red=24,bobomb=8,triple=10,feather=6,star=12,
boo=4,pow=6,spiny=4,golden=6}}},
coins={{3,{koopa=26,three=6,red=14,goomba=16,fakebox=10,mushroom=12,feather=10,
boo=6}},
{7,{koopa=18,three=8,red=18,goomba=8,fakebox=6,mushroom=10,triple=8,
feather=8,star=6,boo=6,pow=4}},
{999,{koopa=10,three=12,red=20,mushroom=6,triple=10,feather=6,star=12,
boo=8,pow=6,golden=10}}},
shine={{999,{koopa=22,three=8,red=18,goomba=10,mushroom=16,triple=10,feather=10,
boo=4,pow=2}}},
}
K.ROLL_ORDER={"koopa","three","red","goomba","fakebox","bobomb","mushroom","triple","feather",
"star","boo","pow","spiny","golden"}
K.THROW={["15"]=1500,["10"]=1000,["22"]=2200}
K.ROUND_SECONDS={["3"]=180,["2"]=120,["5"]=300,first=300}
OF.gm_shellbattle=OF.gm_shellbattle or{}
local G=OF.gm_shellbattle
G.K=K
local function ag()
return OF.shellride or{}
end
G.ride=ag
local function R(m)
local r=ag()
if m==nil or r.RIDE_GROUND==nil then return false end
return m.action==r.RIDE_GROUND or m.action==r.RIDE_AIR or m.action==r.RIDE_HIT
end
G.on_the_ride=R
local function P(cJ)
local eH=gNetworkPlayers[cJ]
if eH==nil or not eH.connected then return nil end
return eH.globalIndex
end
local function bK(bE)
if bE==nil then return nil end
for _,entry in ipairs(OF.util.connected_players())do
if entry.np~=nil and entry.np.globalIndex==bE then
return entry.localIndex
end
end
return nil
end
function G.teams_on()
return OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()==true
end
function G.mates(a,b)
if a==nil or b==nil or a==b or not G.teams_on()then return false end
return OF.teams.same(a,b)
end
function G.mate_global(g)
local li=bK(g)
return li~=nil and li~=0 and G.mates(0,li)
end
local function c9(a,b,c)
local h=((a or 0)*73856093+(b or 0)*19349663+(c or 0)*83492791)%2147483648
h=(h*1103515245+12345)%2147483648
h=(h*1103515245+12345)%2147483648
return h
end
G.mix=c9
local function cK(n)
n=math.floor(n or 0)%32
return K.DIGITS:sub(n+1,n+1)
end
local function b7(fI)
local at=K.DIGITS:find(fI or"",1,true)
if at==nil then return nil end
return at-1
end
local function a4(yaw)
local a=(yaw or 0)*math.pi/0x8000
return math.sin(a),math.cos(a)
end
local function aF(x,y,z)
local h=OF.util.optional("find_floor_height",nil,x,y,z)
if type(h)~="number"or h<-20000 then return nil end
return h
end
local function ai(key)return OF.gamemodes.option_now(key)end
local function N(which)return ai("game")==which end
local function ce()return OF.util.optional("get_global_timer",0)or 0 end
local function rule()
local text=gGlobalSyncTable[K.RULE_KEY]
local b,t,s,turn=3,0,K.COIN_SLOTS_FEW,0
if type(text)=="string"then
local x,y,z,w=text:match("^(%d+) (%d+) (%d+) ?(%d*)$")
b,t,s=tonumber(x)or b,tonumber(y)or t,tonumber(z)or s
turn=tonumber(w)or 0
end
return{balloons=b,target=t,slots=s,turn=turn}
end
G.rule=rule
function G.dials(a5,a6,cx,game)
a5=math.max(1,a5 or 1)
local bL=a5>8 and 5 or 3
if a6=="3"then bL=3 elseif a6=="5"then bL=5 end
local dA=K.COIN_SLOTS_FEW
if game=="coins"then
dA=OF.util.clamp(K.COIN_SLOTS_MIN+K.COIN_SLOTS_PER_RIDER*a5,K.COIN_SLOTS_MIN,
K.COIN_SLOTS_MOST)
end
local target=0
if game=="blast"then
target=G.blast_target(a5)
elseif cx=="first"and game~="coins"then
target=OF.util.clamp(3+math.floor(a5/2),4,10)
end
return bL,target,dA
end
function G.slots_for_map(cL,game,list)
cL=cL or K.COIN_SLOTS_FEW
if type(list)~="table"or list[1]==nil then return 0 end
return math.min(cL,#list*2,K.COIN_SLOTS_MOST)
end
local function cf()return K.HELD[ai("held")or"5"]or 5 end
local function cy()return K.THROW[ai("throw")or"15"]or 1500 end
local function X()return N("balloon")and ai("empty")=="out"end
local function co()
return{
balloons=0,stack=0,hitBy=-1,hitSerial=0,hitKind="b",
emptied=0,landed=0,shine=0,
carried=0,waiting=0,invUntil=-1,ready=false,
shineLeft=0,dropSerial=0,dropX=0,dropY=0,dropZ=0,dropHome=0,
spent=false,coins=0,
lastBy=-1,lastAt=-999,launchAt=-999,
stompSerial=0,stompLeft=0,stoleSerial=-1,
}
end
local me=co()
function G.me()return me end
local written=nil
local aj=nil
local frame=0
local function flags()
local f=""
if me.carried>0 then f=f.."l"end
if me.waiting>0 then f=f.."w"end
if me.invUntil>frame then f=f.."i"end
if me.spent then f=f.."s"end
if me.stompLeft>0 then f=f.."f"end
return f
end
local function O()
local text=table.concat({
string.format("%.0f",me.balloons),string.format("%.0f",me.stack),
string.format("%.0f",me.hitBy),string.format("%.0f",me.hitSerial),
flags(),string.format("%.0f",me.emptied),string.format("%.0f",me.landed),
string.format("%.0f",math.ceil(me.shineLeft/30)),me.hitKind,
string.format("%.0f",me.dropSerial),string.format("%.0f",me.dropX),
string.format("%.0f",me.dropY),string.format("%.0f",me.dropZ),
string.format("%.0f",me.dropHome),string.format("%.0f",me.coins),
},"|")
if text==written then return end
written=text
OF.util.publish_row(0,b6,text)
end
G.write_row=O
local function cg(text)
local out={balloons=0,stack=0,hitBy=-1,hitSerial=0,flags="",
emptied=0,landed=0,shine=0,hitKind="b",dropSerial=0,
dropX=0,dropY=0,dropZ=0,dropHome=0,coins=0}
if type(text)~="string"or text==""then return out end
local f={}
for field in(text.."|"):gmatch("([^|]*)|")do table.insert(f,field)end
out.balloons=tonumber(f[1])or 0
out.stack=tonumber(f[2])or 0
out.hitBy=tonumber(f[3])or-1
out.hitSerial=tonumber(f[4])or 0
out.flags=f[5]or""
out.emptied=tonumber(f[6])or 0
out.landed=tonumber(f[7])or 0
out.shine=tonumber(f[8])or 0
out.hitKind=(f[9]~=nil and f[9]~="")and f[9]or"b"
out.dropSerial=tonumber(f[10])or 0
out.dropX=tonumber(f[11])or 0
out.dropY=tonumber(f[12])or 0
out.dropZ=tonumber(f[13])or 0
out.dropHome=tonumber(f[14])or 0
out.coins=tonumber(f[15])or 0
return out
end
G.parse_row=cg
local dH={}
local cA,ch={},{}
local function ab(aq)
if aq==0 then
local r=dH
r.balloons,r.stack,r.hitBy=me.balloons,me.stack,me.hitBy
r.hitSerial,r.flags,r.emptied=me.hitSerial,flags(),me.emptied
r.landed,r.shine=me.landed,math.ceil(me.shineLeft/30)
r.hitKind,r.dropSerial,r.dropX=me.hitKind,me.dropSerial,me.dropX
r.dropY,r.dropZ,r.dropHome=me.dropY,me.dropZ,me.dropHome
r.coins=me.coins
return r
end
local row=gPlayerSyncTable[aq]
local text=row~=nil and row[K.ROW_KEY]or nil
local kept=ch[aq]
if kept~=nil and cA[aq]==text then return kept end
kept=cg(text)
cA[aq],ch[aq]=text,kept
return kept
end
G.row_of=ab
function G.mine()return me end
local function ad(cM)
local row=gPlayerSyncTable[cM]
return tonumber(OF.util.row_score(row))or 0
end
G.score_of=ad
local function aM(n)
local now=math.max(0,ad(0)+n)
OF.util.publish_row(0,"ofScore",now)
end
local function ci()
me=co()
written=nil
aj=nil
end
local function aa()
if OF.gamemodes.role(0)~=K.ROLE_RIDE then return false end
return OF.util.can_play(0)
end
G.riding_me=aa
local function ak(index)
if OF.gamemodes.role(index)~=K.ROLE_OUT then return false end
if OF.gamemodes.option_now("empty")~="out"then return false end
local row=gPlayerSyncTable[index]
local text=row~=nil and row[K.ROW_KEY]or nil
if index==0 then return not me.spent end
if type(text)~="string"then return false end
local cN=text:match("^[^|]*|[^|]*|[^|]*|[^|]*|([^|]*)")or""
return cN:find("s",1,true)==nil
end
G.ghost_seat=ak
local function aT()
return ak(0)and OF.util.can_play(0)
end
G.ghost_me=aT
local function bQ(index)
local e7=gNetworkPlayers[index]
if e7==nil or not e7.connected then return false end
if OF.gamemodes.role(index)~=K.ROLE_RIDE then return false end
if not OF.util.can_play(index)then return false end
return OF.gamemodes.in_my_room(index)
end
G.riding=bQ
local function T()
return OF.gamemodes.with_role(K.ROLE_RIDE)
end
local function ax()
if not aa()then return false end
if me.carried>0 or me.waiting>0 then return false end
if me.invUntil>frame then return false end
return true
end
G.hittable=ax
local aZ,points=nil,nil
local function ah()
local text=gGlobalSyncTable[K.PTS_KEY]
if type(text)~="string"or text==""then
aZ,points=nil,nil
return nil
end
if text==aZ then return points end
aZ=text
points=OF.gamemodes.unpack_points(text)
if points[1]==nil then points=nil end
return points
end
G.points=ah
K.LIST_KEYS={starts="sbStart",boxes="sbBox",coins="sbCoin",star="sbStar",launch="sbLaunch"}
local lists=nil
G.NO_LISTS={starts={},boxes={},coins={},star={},launch={}}
function G.held_lists()return lists or G.NO_LISTS end
function G.lists()
if lists~=nil then return lists end
local here=OF.gamemodes.here_place(0)
if here==nil then return{starts={},boxes={},coins={},star={},launch={}}end
local out={}
for name,key in pairs(K.LIST_KEYS)do
out[name]=OF.gamemodes.surveyed_list(here,key,64)or{}
end
for _,b in ipairs(out.boxes)do b.y=b.y+K.BOX_HEIGHT end
if#out.coins==0 then
local ev=ah()or{}
for i=1,math.min(#ev,32)do out.coins[i]=ev[i]end
if#out.coins==0 then return out end
end
lists=out
return out
end
function G.forget_lists()lists=nil end
local function middle(list)
local x,z=0,0
for _,p in ipairs(list)do x,z=x+p.x,z+p.z end
return x/#list,z/#list
end
local function b8(x,z,tx,tz)
return atan2s~=nil and atan2s(tz-z,tx-x)or 0
end
local function dO(list)
local y=nil
for _,p in ipairs(list)do if y==nil or p.y<y then y=p.y end end
return y
end
local host={slots={},serial=0,seenGrab={},laid=false,frenzySaid=false}
function G.frenzy()
local left=OF.gamemodes.time_left()
return left~=nil and left>0 and left<=K.FRENZY_SECONDS
end
local bR,bf=nil,nil
local function ground()
local text=gGlobalSyncTable[K.COINS_KEY]
if bf~=nil and text==bR then return bf end
local out={}
bR,bf=text,out
if type(text)~="string"then return out end
local cp=0
for at=1,#text-2,3 do
cp=cp+1
local ck=text:sub(at,at+2)
if ck=="---"then
out[cp]=false
else
local p=b7(ck:sub(1,1))
local hi,lo=b7(ck:sub(2,2)),b7(ck:sub(3,3))
if p~=nil and hi~=nil and lo~=nil then
out[cp]={point=p+1,serial=hi*32+lo}
else
out[cp]=false
end
end
end
return out
end
G.ground=ground
local function bF(ed)
local parts={}
for i,s in ipairs(ed)do
if s.away then
parts[i]="---"
else
local serial=s.serial%1024
parts[i]=cK(s.point-1)..cK(math.floor(serial/32))..cK(serial%32)
end
end
return table.concat(parts)
end
G.pack_ground=bF
local ap={}
local function b9(aB,serial)
local list=G.lists().coins
local p=list[aB]
if p==nil then return nil end
if ap.of~=list then ap={of=list}end
local aU=ap[aB]
if aU==nil then aU={};ap[aB]=aU end
local cached=aU[serial]
if cached~=nil then return cached end
local h1=c9(serial,aB,1)
local h2=c9(serial,aB,2)
local dx=(h1%601)-K.SPOT_SCATTER
local dz=(h2%601)-K.SPOT_SCATTER
local x,z=p.x+dx,p.z+dz
local y=aF(x,p.y+400,z)
if y==nil or math.abs(y-p.y)>K.SPOT_STEP then
x,z=p.x,p.z
y=aF(x,p.y+200,z)or p.y
end
local dP={x=x,y=y,z=z}
aU[serial]=dP
return dP
end
G.spot_of=b9
function G.forget_spots()ap={}end
local function bS(used)
local list=G.held_lists().coins
if#list==0 then return 1 end
local best,cB,fair=nil,-1,{}
for i,p in ipairs(list)do
if not used[i]then
local da=math.huge
for _,entry in ipairs(T())do
local m=gMarioStates[entry.localIndex]
if m~=nil and m.pos~=nil then
local dx,dz=m.pos.x-p.x,m.pos.z-p.z
da=math.min(da,dx*dx+dz*dz)
end
end
if da>=K.SPOT_CLEAR*K.SPOT_CLEAR then table.insert(fair,i)end
if da>cB then best,cB=i,da end
end
end
if#fair>0 then return fair[OF.rng.int("shellbattle",1,#fair)]end
return best or OF.rng.int("shellbattle",1,#list)
end
local function bG(dQ)
local used={}
for i,s in ipairs(host.slots)do
if i~=dQ and not s.away then used[s.point]=true end
end
return used
end
local function a7()
OF.util.publish(K.COINS_KEY,bF(host.slots))
end
local function bT(count)
host.slots={}
host.serial=0
local dI=0
for i=1,count do
host.serial=host.serial+1
host.slots[i]={point=1,serial=host.serial,away=false,backAt=0}
local used=bG(i)
for p=1,dI do used[p]=true end
host.slots[i].point=bS(used)
end
a7()
end
G.lay_ground=bT
K.GRAB_LOG=4
local function bp(v)
local list={}
if type(v)~="string"then return list end
for e in v:gmatch("[^;]+")do list[#list+1]=e end
return list
end
function G.new_asks(v,eI)
local old={}
for _,e in ipairs(bp(eI))do old[e]=true end
local cO={}
for _,e in ipairs(bp(v))do
if not old[e]then cO[#cO+1]=e end
end
return cO
end
local function bq()
local changed=false
for _,entry in ipairs(OF.util.connected_players())do
local row=gPlayerSyncTable[entry.localIndex]
local v=row~=nil and row[K.GRAB_KEY]or nil
if type(v)=="string"and v~=""and v~=host.seenGrab[entry.localIndex]then
local asks=G.new_asks(v,host.seenGrab[entry.localIndex])
host.seenGrab[entry.localIndex]=v
for _,e8 in ipairs(asks)do
local _,cP,serial=e8:match("^(%d+) (%d+) (%d+)$")
cP,serial=tonumber(cP),tonumber(serial)
local s=cP~=nil and host.slots[cP]or nil
if s~=nil and not s.away and s.serial%1024==serial then
s.away=true
local wait=math.random(K.BACK_MIN,K.BACK_MAX)
if G.frenzy()then wait=math.floor(wait*K.FRENZY_BACK)end
s.backAt=frame+wait
changed=true
end
end
end
end
for i,s in ipairs(host.slots)do
if s.away and frame>=s.backAt then
host.serial=host.serial+1
s.serial=host.serial
s.point=bS(bG(i))
s.away=false
changed=true
end
end
if changed then a7()end
end
G.settle_grabs=bq
local taken={}
local aP=0
local aR={}
local function aV(text)
aR[#aR+1]=text
while#aR>K.GRAB_LOG do table.remove(aR,1)end
OF.util.publish_row(0,bd,table.concat(aR,";"))
return true
end
local function bU()end
G.grab_publish,G.flush_grab=aV,bU
function G.forget_grabs()
aR={}
end
local function bM(eJ,eK,eM,fJ,by,fK,px,py,pz)
local dx,dy,dz=fJ-eJ,by-eK,fK-eM
local ew=dx*dx+dy*dy+dz*dz
local t=0
if ew>0 then
t=OF.util.clamp(((px-eJ)*dx+(py-eK)*dy+(pz-eM)*dz)/ew,0,1)
end
local e9,fa,fc=eJ+dx*t-px,eK+dy*t-py,eM+dz*t-pz
return e9*e9+fa*fa+fc*fc
end
G.seg_gap2=bM
local bA=nil
local function bo(m)
if me.carried>0 or me.waiting>0 then return end
local from=bA or{x=m.pos.x,y=m.pos.y,z=m.pos.z}
local jx,jz=m.pos.x-from.x,m.pos.z-from.z
if jx*jx+jz*jz>400*400 then from={x=m.pos.x,y=m.pos.y,z=m.pos.z}end
for dh,b in ipairs(ground())do
if b and not taken[dh..":"..b.serial]then
local cQ=b9(b.point,b.serial)
if cQ~=nil and bM(from.x,from.y+60,from.z,
m.pos.x,m.pos.y+60,m.pos.z,cQ.x,cQ.y+60,cQ.z)
<=K.PICK_REACH*K.PICK_REACH then
taken[dh..":"..b.serial]=true
aP=aP%99999+1
aV(string.format("%.0f %.0f %.0f",aP,dh,b.serial%1024))
G.gain_coins(1)
end
end
end
end
G.watch_pickups=bo
K.BOBOMB_ANIMS="bobomb_seg8_anims_0802396C"
K.LAKITU_ANIMS="lakitu_enemy_seg5_anims_050144D4"
local function dR(o,db,rate)
if o==nil then return end
if o.oAnimations==nil then
local dB=gObjectAnimations~=nil and gObjectAnimations[db]or nil
if dB==nil then return end
o.oAnimations=dB
end
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,0,rate or 1.0)
end
local function aJ(o,rate)dR(o,K.BOBOMB_ANIMS,rate)end
G.pose_bobomb=aJ
local aN={x=0,y=0,z=0}
local function show(name,model,x,y,z,spin)
aN.x,aN.y,aN.z=x,y,z
return OF.gamemodes.show_token(name,model,aN,spin)
end
local function hide(name)OF.gamemodes.hide_token(name)end
local aK={}
local function bH()
local list=ground()
local t=ce()
local wanted={}
for cR,b in ipairs(list)do
if b and not taken[cR..":"..b.serial]then
local cS=b9(b.point,b.serial)
if cS~=nil then
local name="sbGround"..cR
aN.x,aN.y,aN.z=cS.x,cS.y+60+8*math.sin(t/8+cR),cS.z
OF.gamemodes.show_token(name,E_MODEL_YELLOW_COIN,aN,nil,nil,true)
wanted[cR]=true
end
end
end
for dS in pairs(aK)do
if not wanted[dS]then hide("sbGround"..dS)end
end
aK=wanted
end
local am={}
local ao=0
local ay={}
local aL=0
local aC=99
local bB={}
local bg=0
local function bN(id)return"sbFly"..id end
local function a0(id)
if am[id]==nil then return end
am[id]=nil
ao=math.max(0,ao-1)
hide(bN(id))
end
local function aW()
for id in pairs(am)do hide(bN(id))end
am={}
ao=0
end
local function launch(id,owner,kind,x,y,z,fL,fM,fN)
if am[id]~=nil or ay[id]then return end
if ao>=K.MOVING_MOST then
local bV,at=nil,nil
for other,f in pairs(am)do
if at==nil or f.born<at or(f.born==at and other<bV)then
bV,at=other,f.born
end
end
if bV~=nil then a0(bV)end
end
am[id]={owner=owner,kind=kind,x=x,y=y,z=z,
vx=fL,vy=fM,vz=fN,age=0,born=frame}
ao=ao+1
end
G.launch=launch
function G.flying()return am end
local function eN(x,y,z)
bg=bg+1
local name="sbBang"..bg
local o=show(name,E_MODEL_EXPLOSION,x,y,z,nil)
if o~=nil then
OF.util.optional("obj_set_billboard",nil,o)
o.oAnimState=0
OF.util.optional("obj_scale",nil,o,1.5)
end
table.insert(bB,{name=name,age=0,x=x,y=y,z=z})
OF.gamemodes.round_sound_throttled("sbboom",2,SOUND_GENERAL2_BOBOMB_EXPLOSION,o)
end
local function cT()
for at=#bB,1,-1 do
local b=bB[at]
b.age=b.age+1
if b.age>=9 then
hide(b.name)
table.remove(bB,at)
else
local o=OF.gamemodes.tokens[b.name]
if o~=nil then
o.oAnimState=b.age
OF.util.optional("obj_scale",nil,o,1.5+b.age/6)
end
end
end
end
local function cU()
for _,b in ipairs(bB)do hide(b.name)end
bB={}
end
local function bO(m,x,y,z)
local fO=OF.util.clamp(y,m.pos.y,m.pos.y+K.BODY_TALL)
local dx,dy,dz=m.pos.x-x,fO-y,m.pos.z-z
return math.sqrt(dx*dx+dy*dy+dz*dz)
end
G.body_gap=bO
local aX
local al
function G.burst_seen(id)
return ay[id]==true
end
local function bC(id,x,y,z)
if ay[id]then return false end
ay[id]=true
local f=am[id]
local owner=f~=nil and f.owner or math.floor(id/10000)
a0(id)
eN(x,y,z)
local m=gMarioStates[0]
if m==nil or m.pos==nil or not aa()then return true end
local ex=bO(m,x,y,z)
if ex>K.BLAST then return true end
if owner==P(0)then
if ai("own")~="harmless"and me.carried==0 and me.waiting==0
and R(m)then
local r=ag()
m.vel.y=K.BOMB_JUMP_UP
if r.RIDE_AIR~=nil then set_mario_action(m,r.RIDE_AIR,0)end
m.vel.y=K.BOMB_JUMP_UP
end
return true
end
aX(m,owner,ex<=K.TUMBLE_INSIDE)
return true
end
G.burst=bC
K.HEARD_BURST_SLACK=600
function G.hear_burst(data)
local id=tonumber(data.id)
if id==nil then return false end
local f=am[id]
if f==nil then
ay[id]=true
return false
end
local x,y,z=tonumber(data.x)or 0,tonumber(data.y)or 0,tonumber(data.z)or 0
local dx,dy,dz=x-f.x,y-f.y,z-f.z
if dx*dx+dy*dy+dz*dz>K.HEARD_BURST_SLACK*K.HEARD_BURST_SLACK then
return false
end
return bC(id,x,y,z)
end
local function bW(id,x,y,z)
if bC(id,x,y,z)then
OF.groups.send("MODE",{ofp=K.PACKET_BURST,id=id,x=x,y=y,z=z})
end
end
local function fd(x,y,z,dx,dy,dz)
if collision_find_surface_on_ray==nil then return nil end
local ca=collision_find_surface_on_ray(x,y,z,dx,dy,dz)
if ca==nil or ca.surface==nil or ca.hitPos==nil then return nil end
return ca.hitPos.x,ca.hitPos.y,ca.hitPos.z
end
function G.warn(f,m,mine,dT)
if f.warned or not dT or f.owner==mine or m==nil or m.pos==nil then
return false
end
local dx,dz=m.pos.x-f.x,m.pos.z-f.z
local cl
if f.kind==2 then
if f.age<K.MINE_ARM then return false end
cl=K.WARN_MINE
else
if f.vy>=0 then return false end
cl=K.WARN_FALLING
end
if dx*dx+dz*dz>cl*cl then return false end
f.warned=true
OF.gamemodes.cue("hazard",nil,"sbincoming")
return true
end
local function br()
local m=gMarioStates[0]
local mine=P(0)
local cq=m~=nil and m.pos~=nil and ax()
for id,f in pairs(am)do
f.age=f.age+1
G.warn(f,m,mine,cq)
if f.kind==2 then
if f.age==1 then f.y=aF(f.x,f.y+200,f.z)or f.y end
if f.age>K.MINE_LIFE then
bC(id,f.x,f.y,f.z)
elseif cq and f.owner~=mine and f.age>=K.MINE_ARM
and bO(m,f.x,f.y,f.z)<=K.MINE_REACH then
bW(id,f.x,f.y,f.z)
end
else
local nx,ny,nz=f.x+f.vx,f.y+f.vy,f.z+f.vz
local hx,hy,fP=fd(f.x,f.y,f.z,f.vx,f.vy,f.vz)
if cq and f.owner~=mine
and bM(f.x,f.y,f.z,nx,ny,nz,m.pos.x,
OF.util.clamp(f.y,m.pos.y,m.pos.y+K.BODY_TALL),m.pos.z)
<=K.DIRECT_REACH*K.DIRECT_REACH then
bW(id,m.pos.x,m.pos.y+80,m.pos.z)
elseif hx~=nil then
bC(id,hx,hy,fP)
else
local eO=aF(nx,ny+100,nz)
if eO~=nil and ny<=eO and f.vy<0 then
bC(id,nx,eO,nz)
elseif f.age>K.FLIGHT_LIFE then
a0(id)
else
f.x,f.y,f.z=nx,ny,nz
f.vy=f.vy-K.GRAVITY
end
end
end
local live=am[id]
if live~=nil then
local o=show(bN(id),E_MODEL_BLACK_BOBOMB,live.x,live.y,live.z,
live.kind==2 and 0x200 or 0x1800)
if o~=nil then
local dC=live.kind~=2 or live.age>=K.MINE_ARM
aJ(o,dC and 3.0 or 0.4)
local scale=1.0
if live.kind==2 and dC and math.floor(live.age/4)%2==0 then scale=1.2 end
OF.util.optional("obj_scale",nil,o,scale)
end
end
end
end
G.step_flights=br
local function dD(m)
if me.stack<=0 or aC<K.FIRE_GAP then return false end
if me.carried>0 or me.waiting>0 then return false end
local mine=P(0)
if mine==nil then return false end
local back=m.controller~=nil and(m.controller.stickY or 0)<-40
local sx,sz=a4(m.faceAngle.y)
aL=aL+1
local id=mine*10000+(aL%10000)
local x,y,z,vx,vy,vz,kind
if back then
kind=2
x,y,z=m.pos.x-sx*K.MINE_BACK,m.pos.y,m.pos.z-sz*K.MINE_BACK
vx,vy,vz=0,0,0
else
kind=1
local dU=K.STACK_BASE+K.STACK_STEP*(math.min(me.stack,K.STACK_DRAWN_MOST)-1)
x,y,z=m.pos.x,m.pos.y+dU,m.pos.z
local dV=cy()/K.FLIGHT_FRAMES
vx=sx*dV+(m.vel.x or 0)
vz=sz*dV+(m.vel.z or 0)
vy=(0.5*K.GRAVITY*K.FLIGHT_FRAMES*K.FLIGHT_FRAMES-dU)/K.FLIGHT_FRAMES
end
me.stack=me.stack-1
aC=0
O()
launch(id,mine,kind,x,y,z,vx,vy,vz)
OF.groups.send("MODE",{ofp=K.PACKET_THROW,id=id,k=kind,
x=x,y=y,z=z,vx=vx,vy=vy,vz=vz})
OF.gamemodes.round_sound_throttled("sbthrow",4,SOUND_ACTION_THROW,nil)
return true
end
G.throw=dD
local function ae(dE,near)
if me.carried>0 then return false end
local list=ah()
if list==nil then return false end
if near~=nil then
local order={}
for _,p in ipairs(list)do
order[#order+1]={p=p,d=(p.x-near.x)^2+(p.z-near.z)^2}
end
table.sort(order,function(a,b)return a.d<b.d end)
for _,o in ipairs(order)do
local clear=true
for _,entry in ipairs(T())do
local r=entry.localIndex~=0 and gMarioStates[entry.localIndex]or nil
if r~=nil and r.pos~=nil
and(r.pos.x-o.p.x)^2+(r.pos.z-o.p.z)^2<K.SPOT_CLEAR*K.SPOT_CLEAR then
clear=false
break
end
end
if clear then
local fQ,fR=middle(list)
aj={x=o.p.x,y=o.p.y+60,z=o.p.z,yaw=b8(o.p.x,o.p.z,fQ,fR)}
me.carried=K.LAKITU_FRAMES+(dE or 0)
O()
return true
end
end
end
local best,cC=nil,-1
for _,p in ipairs(list)do
local dF=math.huge
for _,entry in ipairs(T())do
if entry.localIndex~=0 then
local o=gMarioStates[entry.localIndex]
if o~=nil and o.pos~=nil then
local dx,dz=o.pos.x-p.x,o.pos.z-p.z
dF=math.min(dF,dx*dx+dz*dz)
end
end
end
if dF>cC then best,cC=p,dF end
end
if best==nil then return false end
local fS,fT=middle(list)
aj={x=best.x,y=best.y+60,z=best.z,yaw=b8(best.x,best.z,fS,fT)}
me.carried=K.LAKITU_FRAMES+(dE or 0)
O()
return true
end
G.call_lakitu=ae
local function ee(m)
if aj==nil then me.carried=0 return end
local eP=K.LAKITU_LIFT*math.max(0,me.carried-1)/math.max(1,K.LAKITU_FRAMES)
m.pos.x,m.pos.y,m.pos.z=aj.x,aj.y+eP,aj.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.y=aj.yaw or 0
if m.marioObj~=nil then
m.marioObj.oPosX,m.marioObj.oPosY,m.marioObj.oPosZ=m.pos.x,m.pos.y,m.pos.z
m.marioObj.oMoveAngleYaw=m.faceAngle.y
end
OF.input.freeze(m)
if me.carried<=1 then
local r=ag()
if r.RIDE_AIR~=nil then
mario_set_forward_vel(m,K.LAKITU_DROP_SPEED)
set_mario_action(m,r.RIDE_AIR,0)
end
aj=nil
OF.util.camera_behind_soon()
end
end
local function cD()
me.emptied=me.emptied+1
if X()then
me.balloons=0
O()
OF.gamemodes.set_role(0,K.ROLE_OUT)
return
end
aM(-math.floor(ad(0)/2))
me.waiting=K.EMPTY_WAIT
O()
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("NO BALLOONS"),OF.lang.t("Half your points"))
end
end
G.emptied=cD
local function aD(by,kind)
me.balloons=math.max(0,me.balloons-1)
if by~=nil then
me.hitBy=by
me.hitSerial=me.hitSerial+1
me.hitKind=kind or"b"
end
me.invUntil=frame+K.INVINCIBLE
local m=gMarioStates[0]
if m~=nil then m.invincTimer=K.INVINCIBLE end
if me.balloons<=0 then cD()else O()end
end
G.lose_balloon=aD
function G.fell(m)
local near=G.safeAt
if N("shine")then
al(m,true)
ae(0,near)
return
end
if aT()then
ae(0,near)
return
end
local by=(frame-me.lastAt<=K.FALL_CREDIT)and me.lastBy or nil
if G.drop_coins~=nil then G.drop_coins(m,K.DROP_FALL,true)end
if N("blast")or N("coins")then
if N("blast")then aM(-1)end
G.mark_hit(N("blast")and by or nil,"f")
ae(0,near)
return
end
aD(by,"f")
if me.waiting==0 and aa()then ae(0,near)end
end
aX=function(m,az,ef,kind,dW)
if not ax()then return false end
if az~=nil and G.mate_global(az)then return false end
if kind==K.STEAL then return G.stolen(m,az)end
local r=ag()
if r.RIDE_HIT~=nil and R(m)then
set_mario_action(m,r.RIDE_HIT,ef and(r.HIT_TUMBLE or 2)or(r.HIT_SPIN or 1))
end
OF.gamemodes.cue("bad")
if az~=nil then me.lastBy,me.lastAt=az,frame end
local di=N("coins")and math.max(K.DROP_LEAST,math.floor(me.coins/2))or K.DROP_LIGHT
if dW=="goomba"or dW=="fakebox"then di=math.min(di,K.DROP_LEAST)end
if G.drop_coins~=nil then G.drop_coins(m,di)end
if N("shine")then
me.invUntil=frame+K.INVINCIBLE
m.invincTimer=K.INVINCIBLE
if al~=nil then al(m,false)end
O()
return true
end
if N("blast")or N("coins")then
if N("blast")then aM(-1)end
G.mark_hit(az,kind)
return true
end
aD(az,kind)
return true
end
function G.mark_hit(cr,kind)
if cr~=nil then
me.hitBy=cr
me.hitSerial=me.hitSerial+1
me.hitKind=kind or"b"
end
me.invUntil=frame+K.INVINCIBLE
local m=gMarioStates[0]
if m~=nil then m.invincTimer=K.INVINCIBLE end
O()
end
G.be_hit=aX
local aS={}
local bs={}
local bh=false
local function a8()
for _,entry in ipairs(OF.util.connected_players())do
local r=ab(entry.localIndex)
aS[entry.localIndex]=r.hitSerial
bs[entry.localIndex]=entry.np~=nil and entry.np.globalIndex or nil
end
bh=true
end
local function bX()
if not bh then a8()end
local mine=P(0)
if mine==nil then return end
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
if i~=0 then
local r=ab(i)
local gi=entry.np~=nil and entry.np.globalIndex or nil
if bs[i]~=gi then
bs[i]=gi
aS[i]=0
end
if r.hitSerial~=(aS[i]or 0)then
aS[i]=r.hitSerial
local eg=r.hitBy==mine and r.hitKind:sub(1,1)==K.STEAL
if eg then G.took(r.hitKind,gMarioStates[0])end
if r.hitBy==mine and not N("shine")and not N("coins")then
aM(1)
me.landed=me.landed+1
if r.hitKind=="r"and aa()and me.waiting==0 then
me.balloons=math.min(rule().balloons,me.balloons+1)
end
if r.hitKind=="g"and ak(0)then me.spent=true end
O()
OF.gamemodes.cue("good",nil,"sbhit")
end
end
end
end
end
G.watch_hits=bX
local function ey(m)
if not N("balloon")or not ax()then return false end
local fe,ff=a4(m.faceAngle.y)
local dj=(m.forwardVel or 0)>=K.RAM_SPEED
for _,entry in ipairs(T())do
local i=entry.localIndex
local o=gMarioStates[i]
if i~=0 and o~=nil and o.pos~=nil and R(o)
and(o.forwardVel or 0)>=K.RAM_SPEED and not G.mates(0,i)then
local r=ab(i)
local eQ=r.flags:find("l",1,true)or r.flags:find("w",1,true)
local dx,dz=m.pos.x-o.pos.x,m.pos.z-o.pos.z
if not eQ and dx*dx+dz*dz<=K.RAM_REACH*K.RAM_REACH
and math.abs(m.pos.y-o.pos.y)<=150 then
local fg,fh=a4(o.faceAngle.y)
local dX=fg*dx+fh*dz>0
local dY=dj and fg*fe+fh*ff<-0.5
if dX and not dY then
return aX(m,P(i),false,"r")
end
end
end
end
return false
end
G.ram=ey
local function bI(m)
if not ax()then return false end
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE_OUT))do
local i=entry.localIndex
local o=gMarioStates[i]
if i~=0 and ak(i)and o~=nil and o.pos~=nil and not G.mates(0,i)then
local dx,dz=m.pos.x-o.pos.x,m.pos.z-o.pos.z
if dx*dx+dz*dz<=K.RAM_REACH*K.RAM_REACH
and math.abs(m.pos.y-o.pos.y)<=150 then
return aX(m,P(i),true,"g")
end
end
end
return false
end
G.ghost_touch=bI
K.STOMP_REACH=170
K.STOMP_LOW=10
K.STOMP_HIGH=260
K.STOMP_GRACE=6
K.STOMP_MOST=75
K.STOMP_COINS=3
K.STEAL="s"
function G.stomp_frame(m)
local fi=OF.gm_shellrace
local dZ=fi~=nil and(tonumber(fi.feather_air)or 0)>0 and not N("blast")
local was=me.stompLeft>0
if dZ and not G.stompHop then
me.stompSerial=me.stompSerial+1
me.stompLeft=K.STOMP_MOST
end
G.stompHop=dZ
if me.stompLeft>0 then
local r=ag()
if me.stoleSerial==me.stompSerial then
me.stompLeft=0
elseif not dZ and r.RIDE_GROUND~=nil and m.action==r.RIDE_GROUND then
me.stompLeft=math.min(me.stompLeft-1,K.STOMP_GRACE)
else
me.stompLeft=me.stompLeft-1
end
end
if was~=(me.stompLeft>0)then O()end
return me.stompLeft>0
end
function G.stomp_nearest(t,x,y,z,eh)
for _,entry in ipairs(T())do
local j=entry.localIndex
local o=gMarioStates[j]
if j~=0 and j~=t and o~=nil and o.pos~=nil and R(o)then
local dx,dz=o.pos.x-x,o.pos.z-z
local fU=dx*dx+dz*dz
local dy=y-o.pos.y
if fU<eh and dy>=K.STOMP_LOW and dy<=K.STOMP_HIGH then return false end
end
end
return true
end
function G.stomp_check(m)
if N("blast")or not ax()or not R(m)then return false end
for _,entry in ipairs(T())do
local i=entry.localIndex
local o=gMarioStates[i]
if i~=0 and o~=nil and o.pos~=nil and R(o)and ab(i).flags:find("f",1,true)
and not G.mates(0,i)then
local dx,dz=m.pos.x-o.pos.x,m.pos.z-o.pos.z
local fj=dx*dx+dz*dz
local dy=o.pos.y-m.pos.y
local dJ=o.vel==nil or(tonumber(o.vel.y)or 0)<=0
if dJ and fj<=K.STOMP_REACH*K.STOMP_REACH and dy>=K.STOMP_LOW and dy<=K.STOMP_HIGH
and G.stomp_nearest(i,o.pos.x,o.pos.y,o.pos.z,fj)then
return aX(m,P(i),false,K.STEAL)
end
end
end
return false
end
function G.stolen(m,by)
local r=ag()
if r.RIDE_HIT~=nil and R(m)then set_mario_action(m,r.RIDE_HIT,r.HIT_SPIN or 1)end
OF.gamemodes.cue("bad")
if by~=nil then me.lastBy,me.lastAt=by,frame end
if N("balloon")then
aD(by,K.STEAL)
return true
end
local kind=nil
if N("coins")then
local n=math.min(me.coins,K.STOMP_COINS)
if n>0 then
me.coins=me.coins-n
OF.util.publish_row(0,"ofScore",me.coins)
local eR=OF.gm_shellrace
if eR~=nil and eR.set_coins~=nil then eR.set_coins(math.min(K.COIN_SPEED_MOST,me.coins))end
kind=K.STEAL..n
end
elseif N("shine")and G.holding()then
al(m,false)
kind=K.STEAL.."*"
end
if kind~=nil and by~=nil then
me.hitBy=by
me.hitSerial=me.hitSerial+1
me.hitKind=kind
end
me.invUntil=frame+K.INVINCIBLE
m.invincTimer=K.INVINCIBLE
O()
return true
end
function G.took(kind,m)
if me.stoleSerial==me.stompSerial then return false end
me.stoleSerial=me.stompSerial
me.stompLeft=0
if kind==K.STEAL and N("balloon")and aa()and me.waiting==0 then
me.balloons=math.min(rule().balloons,me.balloons+1)
end
local n=tonumber(kind:sub(2))
if n~=nil and n>0 and N("coins")then G.gain_coins(n)end
if m~=nil and PARTICLE_SPARKLES~=nil then
m.particleFlags=OF.util.add_flag(m.particleFlags or 0,PARTICLE_SPARKLES)
end
OF.gamemodes.round_sound(SOUND_GENERAL_COIN_SPURT)
return true
end
K.STEAL_LINES={[""]="@ stole a balloon from @",["*"]="@ knocked the Star off @"}
local bt={}
function G.steal_lines()
local made=0
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local r=ab(i)
local d_=bt[i]
bt[i]=r.hitSerial
if d_~=nil and r.hitSerial~=d_ and r.hitKind:sub(1,1)==K.STEAL then
local cV=network_local_index_from_global~=nil and network_local_index_from_global(r.hitBy)or nil
local rest=r.hitKind:sub(2)
local line=K.STEAL_LINES[rest]or"@ stole coins from @"
local dc=function(fk)
local fl=fk~=nil and gNetworkPlayers[fk]or nil
return fl~=nil and OF.util.name_safe(fl.name)or"?"
end
if OF.util.asks(OF.hud,"feed_push")and cV~=nil then
OF.hud.feed_push({left=OF.lang.fill(line,dc(cV),dc(i)),icon="balloon",
mine=i==0 or cV==0})
end
made=made+1
end
end
return made
end
function G.forget_steals()bt={}end
local aY,aw=nil,nil
local function a9()
local text=gGlobalSyncTable[K.SHINE_KEY]
if type(text)~="string"or text==""then
aY,aw=nil,nil
return nil
end
if text==aY then return aw end
local out={bar=K.SHINE_BAR,list={}}
local first=true
for part in(text..";"):gmatch("([^;]*);")do
if first then
out.bar=tonumber(part)or K.SHINE_BAR
first=false
else
local f={}
for field in(part..","):gmatch("([^,]*),")do table.insert(f,field)end
if f[1]=="h"then
table.insert(out.list,{holder=tonumber(f[2]),serial=tonumber(f[3])or 0})
elseif f[1]=="l"then
table.insert(out.list,{x=tonumber(f[2])or 0,y=tonumber(f[3])or 0,
z=tonumber(f[4])or 0,serial=tonumber(f[5])or 0})
end
end
end
aY,aw=text,out
return out
end
G.shines=a9
local function a1(fm,list)
local parts={string.format("%.0f",fm)}
for _,sh in ipairs(list)do
if sh.holder~=nil then
table.insert(parts,string.format("h,%.0f,%.0f",sh.holder,sh.serial))
else
table.insert(parts,string.format("l,%.0f,%.0f,%.0f,%.0f",sh.x,sh.y,sh.z,sh.serial))
end
end
return table.concat(parts,";")
end
G.pack_shines=a1
function G.shine_count(cW)
return OF.util.clamp(math.ceil(math.max(1,cW or 1)/K.SHINE_PER),1,K.SHINE_MOST)
end
local function aG()
local st=a9()
local mine=P(0)
if st==nil or mine==nil then return nil end
for i,fV in ipairs(st.list)do
if fV.holder==mine then return i end
end
return nil
end
G.my_shine=aG
function G.holding()return aG()~=nil end
local J={list={},bar=K.SHINE_BAR,start={},seenDrop={},
dropper={},dropAt={},seenTake={},serial=0}
function G.pin_shines()
if not N("shine")then
OF.util.publish(K.SHINE_KEY,nil)
return
end
local list=ah()
if list==nil then return end
local fo,fp=middle(list)
local count=G.shine_count(#T())
local dK=math.min(#T(),math.max(0,#list-count))
local order={}
for i,p in ipairs(list)do
if i>dK then
table.insert(order,{i=i,gap=(p.x-fo)^2+(p.z-fp)^2})
end
end
if#order==0 then
for i,p in ipairs(list)do
table.insert(order,{i=i,gap=(p.x-fo)^2+(p.z-fp)^2})
end
end
table.sort(order,function(a,b)
if a.gap~=b.gap then return a.gap<b.gap end
return a.i<b.i
end)
local fq=#T()<=4 and K.SHINE_BAR_FEW or K.SHINE_BAR
J={list={},bar=fq,start={},seenDrop={},
dropper={},dropAt={},seenTake={},serial=0}
local pedestal=G.lists().star[1]
for n=1,count do
local p=list[order[((n-1)%#order)+1].i]
if n==1 and pedestal~=nil then p=pedestal end
J.serial=J.serial+1
J.start[n]={x=p.x,y=p.y+60,z=p.z}
J.list[n]={x=p.x,y=p.y+60,z=p.z,serial=J.serial}
end
for _,entry in ipairs(OF.util.connected_players())do
local r=ab(entry.localIndex)
J.seenDrop[entry.localIndex]=r.dropSerial
local row=gPlayerSyncTable[entry.localIndex]
J.seenTake[entry.localIndex]=row~=nil and row[K.GRAB_KEY]or nil
end
OF.util.publish(K.SHINE_KEY,a1(J.bar,J.list))
end
function G.start_shine()
me.shineLeft=K.SHINE_BAR*30
aY,aw=nil,nil
end
function G.host_shine()
if not N("shine")then return false end
if#J.list==0 then return false end
local changed=false
local function bJ(g)return bK(g)end
for n,eS in ipairs(J.list)do
if eS.holder~=nil then
local bu=bJ(eS.holder)
local r=bu~=nil and ab(bu)or nil
local eT=bu==nil or OF.gamemodes.role(bu)~=K.ROLE_RIDE
if r~=nil and r.dropSerial~=(J.seenDrop[bu]or 0)then
J.seenDrop[bu]=r.dropSerial
J.serial=J.serial+1
local at=(r.dropHome==1)and J.start[n]
or{x=r.dropX,y=r.dropY,z=r.dropZ}
J.list[n]={x=at.x,y=at.y,z=at.z,serial=J.serial}
J.dropper[n]=eS.holder
J.dropAt[n]=frame
J.bar=math.max(K.SHINE_FLOOR,J.bar-K.SHINE_DROP)
changed=true
elseif eT then
J.serial=J.serial+1
local at=J.start[n]
local o=bu~=nil and gMarioStates[bu]or nil
if o~=nil and o.pos~=nil then at={x=o.pos.x,y=o.pos.y+60,z=o.pos.z}end
J.list[n]={x=at.x,y=at.y,z=at.z,serial=J.serial}
J.dropper[n]=nil
changed=true
end
end
end
for _,entry in ipairs(OF.util.connected_players())do
local cb=entry.localIndex
local row=gPlayerSyncTable[cb]
local v=row~=nil and row[K.GRAB_KEY]or nil
if type(v)=="string"and v~=""and v~=J.seenTake[cb]then
local asks=G.new_asks(v,J.seenTake[cb])
J.seenTake[cb]=v
for _,fs in ipairs(asks)do
local _,n,serial=fs:match("^s (%d+) (%d+) (%d+)$")
n,serial=tonumber(n),tonumber(serial)
local eU=n~=nil and J.list[n]or nil
local g=P(cb)
local d0=n~=nil and J.dropper[n]==g
and frame-(J.dropAt[n]or-999)<K.SHINE_REGRAB
local cs=false
for _,other in ipairs(J.list)do
if other.holder==g then cs=true end
end
if eU~=nil and eU.holder==nil and eU.serial==serial and g~=nil
and not d0 and not cs
and OF.gamemodes.role(cb)==K.ROLE_RIDE then
J.serial=J.serial+1
J.list[n]={holder=g,serial=J.serial}
changed=true
end
end
end
end
if changed then OF.util.publish(K.SHINE_KEY,a1(J.bar,J.list))end
if G.teams_on()then
for _,eV in ipairs(OF.teams.LIST)do
if G.side_held(eV.key)>=J.bar then
local dd=G.side_totals()
OF.gamemodes.finish(OF.teams.result_text(dd),OF.gamemodes.team_winner((OF.teams.leader(dd))))
return true
end
end
return false
end
for _,ft in ipairs(J.list)do
if ft.holder~=nil then
local ct=bJ(ft.holder)
if ct~=nil and ab(ct).shine<=0 and ab(ct).flags~=nil
and gPlayerSyncTable[ct][K.ROW_KEY]~=nil then
local name=gNetworkPlayers[ct].name
OF.gamemodes.finish("@ won holding the Star to the end.",name,name)
return true
end
end
end
return false
end
local bi={}
local aE=0
function G.touch_shine(m)
if not N("shine")then return false end
if me.invUntil>frame or aG()~=nil then return false end
local fu=a9()
if fu==nil then return false end
for n,dl in ipairs(fu.list)do
local asked=bi[n..":"..dl.serial]
if dl.holder==nil and(asked==nil or frame<asked or frame-asked>=K.SHINE_REASK)then
local y=G.shine_y(n,dl)
local dx,dy,dz=m.pos.x-dl.x,(m.pos.y+80)-y,m.pos.z-dl.z
if dx*dx+dy*dy+dz*dz<=K.SHINE_REACH*K.SHINE_REACH then
bi[n..":"..dl.serial]=frame
aE=aE%99999+1
aV(string.format("s %.0f %.0f %.0f",aE,n,dl.serial))
return true
end
end
end
return false
end
local bj=nil
function G.tick_shine()
if not N("shine")then return end
local fv=a9()
local dm=aG()
if dm~=nil and bj==nil and fv~=nil then
local d1=fv.bar*30
if ai("shinecount")=="reset"then
me.shineLeft=d1
else
me.shineLeft=math.max(math.min(me.shineLeft,d1),math.min(d1,5*30))
end
O()
OF.gamemodes.cue("good",nil,"sbshine")
end
bj=dm
if dm~=nil then
local before=math.ceil(me.shineLeft/30)
me.shineLeft=math.max(0,me.shineLeft-1)
if math.ceil(me.shineLeft/30)~=before then O()end
end
end
al=function(m,eW)
if aG()==nil then return false end
me.dropSerial=me.dropSerial+1
me.dropX,me.dropY,me.dropZ=m.pos.x,m.pos.y+100,m.pos.z
me.dropHome=eW and 1 or 0
O()
return true
end
G.drop_shine=al
local bw={}
function G.shine_y(n,dL)
local key=n..":"..dL.serial
local U=bw[key]
if U==nil then
local d2=aF(dL.x,dL.y+100,dL.z)or(dL.y-60)
U={at=frame,y=dL.y,vy=K.SHINE_POP,bounces=0,floor=d2+60}
bw[key]=U
end
while(U.stepped or U.at)<frame and U.bounces<K.SHINE_BOUNCES do
U.stepped=(U.stepped or U.at)+1
U.y=U.y+U.vy
U.vy=U.vy-K.SHINE_GRAVITY
if U.y<=U.floor and U.vy<0 then
U.y=U.floor
U.vy=-U.vy*K.SHINE_BOUNCE
U.bounces=U.bounces+1
if U.vy<2 then U.bounces=K.SHINE_BOUNCES end
end
end
if U.bounces>=K.SHINE_BOUNCES then U.y=U.floor end
return U.y
end
local aQ={}
local bD={}
function G.shine_scenery()
local fw=a9()
local wanted={}
if fw~=nil then
for n,dn in ipairs(fw.list)do
local name="sbShine"..n
local x,y,z
if dn.holder~=nil then
local cX=bK(dn.holder)
local o=cX~=nil and gMarioStates[cX]or nil
if o~=nil and o.pos~=nil and OF.gamemodes.in_my_room(cX)then
local ei=math.min(ab(cX).stack,K.STACK_DRAWN_MOST)
local over=math.max(K.SHINE_OVER,K.STACK_BASE+K.STACK_STEP*ei+60)
local want={x=o.pos.x,y=o.pos.y+over,z=o.pos.z}
local sp=bD[n]
if sp==nil or sp.holder~=dn.holder then
sp={x=want.x,y=want.y,z=want.z,holder=dn.holder}
bD[n]=sp
end
sp.x=sp.x+(want.x-sp.x)*0.35
sp.y=sp.y+(want.y-sp.y)*0.35
sp.z=sp.z+(want.z-sp.z)*0.35
x,y,z=sp.x,sp.y,sp.z
end
else
bD[n]=nil
x,y,z=dn.x,G.shine_y(n,dn),dn.z
end
if x~=nil then
local o=show(name,E_MODEL_STAR,x,y,z,0x800)
if o~=nil then OF.util.optional("obj_scale",nil,o,1.6)end
wanted[n]=true
end
end
end
for n in pairs(aQ)do
if not wanted[n]then hide("sbShine"..n)end
end
aQ=wanted
end
function G.shine_left_text(bY)
local r=ab(bY)
local d3=false
local fx=a9()
local g=P(bY)
for _,fz in ipairs(fx~=nil and fx.list or{})do
if fz.holder~=nil and fz.holder==g then d3=true end
end
return(d3 and"* "or"")..OF.lang.fill("@s",tostring(r.shine))
end
function G.shine_timeout()
if G.teams_on()then
G.side_finish()
return
end
local list=T()
local best,names=OF.gamemodes.best_of(list,
function(entry)return ab(entry.localIndex).shine end,true)
if best==nil then
OF.gamemodes.finish("Nobody was left riding.")
elseif#names>1 then
OF.gamemodes.finish("Time - a draw at @s to go.",nil,tostring(best))
else
OF.gamemodes.finish("@ won - closest, @s to go.",names[1],names[1],tostring(best))
end
end
function G.cleanup_shine()
for n in pairs(aQ)do hide("sbShine"..n)end
aQ={}
bD={}
bw={}
bi={}
bj=nil
aY,aw=nil,nil
J={list={},bar=K.SHINE_BAR,start={},seenDrop={},
dropper={},dropAt={},seenTake={},serial=0}
end
local function bZ(index,m)
local r=ab(index)
local o=m.marioObj
local yaw=(o~=nil and o.oMoveAngleYaw)or m.faceAngle.y or 0
local dM=r.flags:find("l",1,true)~=nil
local dN=r.flags:find("w",1,true)~=nil
local dG=OF.util.asks(OF.shellride,"draw_car")and OF.shellride.draw_car(index,m)
local shell=nil
if dG then hide("sbShell"..index)else
shell=show("sbShell"..index,E_MODEL_KOOPA_SHELL,m.pos.x,m.pos.y,m.pos.z,nil)
end
if shell~=nil and OF.util.asks(OF.shellride,"place_shell")then
OF.shellride.place_shell(shell,m)
elseif shell~=nil then
shell.oFaceAngleYaw=yaw
end
local d4=dG and K.CAR_DROP or 0
local t=ce()
local count=dN and 0 or math.min(r.balloons,5)
for k=1,5 do
local name="sbBal"..index.."_"..k
if k<=count then
local a=(t*0x180+k*0x10000/math.max(count,1))%0x10000
local fW,fX=a4(a)
OF.ball.balloon_draw(name,{x=m.pos.x+fW*K.BALLOON_R,
y=m.pos.y+K.BALLOON_Y-d4+8*math.sin(t/6+k),
z=m.pos.z+fX*K.BALLOON_R},OF.ball.balloon_colour(index),
{scale=K.BALLOON_SCALE,standInScale=1.6})
else
OF.ball.balloon_hide(name)
end
end
local fY,fZ=a4(yaw)
local d5=math.min(K.STACK_LEAN_MOST,K.STACK_LEAN*math.max(0,m.forwardVel or 0))
local drawn=math.min(r.stack,K.STACK_DRAWN_MOST)
for k=1,K.STACK_DRAWN_MOST do
local name="sbStack"..index.."_"..k
if k<=drawn then
local share=k/K.STACK_DRAWN_MOST
local b=show(name,E_MODEL_BLACK_BOBOMB,m.pos.x-fY*d5*share,
m.pos.y+K.STACK_BASE-d4+K.STACK_STEP*(k-1),m.pos.z-fZ*d5*share,nil)
if b~=nil then
b.oFaceAngleYaw=yaw
aJ(b,0.4)
end
else
hide(name)
end
end
if dM then
local lakitu=show("sbAbove"..index,E_MODEL_ENEMY_LAKITU,m.pos.x,m.pos.y+260,
m.pos.z,0x400)
dR(lakitu,K.LAKITU_ANIMS,1.0)
else
hide("sbAbove"..index)
end
end
G.draw_rider=bZ
local function av(index,de)
if not de then
hide("sbShell"..index)
if OF.util.asks(OF.shellride,"hide_car")then OF.shellride.hide_car(index)end
end
if not bQ(index)and not ak(index)then hide("sbGhost"..index)end
hide("sbAbove"..index)
for k=1,5 do OF.ball.balloon_hide("sbBal"..index.."_"..k)end
for k=1,K.STACK_DRAWN_MOST do hide("sbStack"..index.."_"..k)end
end
G.hide_rider=av
local function bk()
local ez=OF.gamemodes.current()
return ez~=nil and ez.key=="shellbattle"
and OF.gamemodes.state()==OF.gamemodes.ACTIVE
end
G.round_live=bk
function G.showing()
local modes=OF.gamemodes
local eA=modes.current()
if eA==nil or eA.key~="shellbattle"or modes.sceneryGone then return false end
return modes.state()==modes.ACTIVE or modes.is_over()
end
local function b_(index,m)
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.node~=nil then
local d6=o.header.gfx.node
d6.flags=OF.util.add_flag(d6.flags,GRAPH_RENDER_INVISIBLE)
end
local yaw=(o~=nil and o.oMoveAngleYaw)or m.faceAngle.y or 0
if OF.util.asks(OF.shellride,"draw_car")and OF.shellride.draw_car(index,m)then
hide("sbShell"..index)
else
local shell=show("sbShell"..index,E_MODEL_KOOPA_SHELL,m.pos.x,m.pos.y,m.pos.z,nil)
if shell~=nil then shell.oFaceAngleYaw=yaw end
end
local b=show("sbGhost"..index,E_MODEL_BLACK_BOBOMB,m.pos.x,m.pos.y+30,m.pos.z,nil)
if b~=nil then
b.oFaceAngleYaw=yaw
aJ(b,2.0)
OF.util.optional("obj_scale",nil,b,1.6)
end
end
G.draw_ghost=b_
local function b0(index)
if not ak(index)then return false end
local fB=gNetworkPlayers[index]
if fB==nil or not fB.connected then return false end
return OF.gamemodes.in_my_room(index)
end
OF.gamemodes.hook("shellbattle",HOOK_MARIO_UPDATE,function(m)
if m==nil or m.pos==nil then return end
if not G.showing()then return end
local index=m.playerIndex
if type(index)~="number"then return end
if bQ(index)then
hide("sbGhost"..index)
bZ(index,m)
local ej=OF.gm_shellrace
if ej~=nil and ej.guest~=nil and OF.gamemodes.state()==OF.gamemodes.ACTIVE then
ej.rider_fx(m,index)
ej.place_orbit(index,m)
end
elseif b0(index)then
av(index,true)
b_(index,m)
else
av(index)
hide("sbGhost"..index)
end
end,OF.ALL_SEATS)
OF.gamemodes.hook("shellbattle",HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
if not bk()then return end
if not aa()and not aT()then return end
if me.carried==0 and me.waiting==0 then G.fell(m)end
return false
end)
OF.gamemodes.hook("shellbattle",HOOK_ON_PACKET_RECEIVE,function(data)
if data==nil or type(data.ofp)~="string"then return end
if not bk()then return end
if data.ofp==K.PACKET_THROW then
local id=tonumber(data.id)
local kind=tonumber(data.k)
if id==nil or(kind~=1 and kind~=2)then return end
launch(id,math.floor(id/10000),kind,tonumber(data.x)or 0,tonumber(data.y)or 0,
tonumber(data.z)or 0,tonumber(data.vx)or 0,tonumber(data.vy)or 0,
tonumber(data.vz)or 0)
elseif data.ofp==K.PACKET_BURST then
G.hear_burst(data)
else
local ek=OF.gm_shellrace
if ek~=nil and ek.guest~=nil and ek.hear_packet~=nil then ek.hear_packet(data)end
end
end)
local function racer()return OF.gm_shellrace end
G.racer=racer
function G.item_key(key,cY)
local items=(racer()or{}).ITEMS or{}
if key=="red"then return items.red~=nil and"red"or"bullet"end
if key=="pow"then return items.pow~=nil and"pow"or"mushroom"end
if key=="spiny"and(cY or 0)<8 then return items.red~=nil and"red"or"bullet"end
if items[key]==nil then return"koopa"end
return key
end
function G.behind(cZ)
local mine,best=ad(cZ),0
for _,entry in ipairs(T())do best=math.max(best,ad(entry.localIndex))end
return best-mine
end
function G.roll(el,b1,c_)
local game=ai("game")or"balloon"
local c0=K.ROLLS[game]or K.ROLLS.balloon
local d7=game=="shine"and 0 or G.behind(b1 or 0)
local cc=c0[#c0][2]
for _,band in ipairs(c0)do
if d7<=band[1]then cc=band[2]break end
end
local total=0
for _,key in ipairs(K.ROLL_ORDER)do total=total+(cc[key]or 0)end
local pick=c9(rule().turn+7,(P(b1 or 0)or 0)+1,el or 0)%math.max(1,total)
for _,key in ipairs(K.ROLL_ORDER)do
local w=cc[key]or 0
if pick<w then return G.item_key(key,c_)end
pick=pick-w
end
return"koopa"
end
function G.gain_coins(n)
if N("coins")then
me.coins=me.coins+n
OF.util.publish_row(0,"ofScore",me.coins)
else
me.coins=math.min(K.COIN_SPEED_MOST,me.coins+n)
end
local r=racer()
if r~=nil and r.set_coins~=nil then r.set_coins(math.min(K.COIN_SPEED_MOST,me.coins))end
if n>0 and OF.util.asks(OF.sounds,"coin")then OF.sounds.coin(OF.sounds.COIN_WORTH.yellow)end
O()
end
G.coinSerial=0
function G.drop_coins(m,n,eX)
n=math.min(me.coins,n)
if n<=0 then return 0 end
me.coins=me.coins-n
if N("coins")then OF.util.publish_row(0,"ofScore",me.coins)end
local r=racer()
if r~=nil and r.set_coins~=nil then r.set_coins(math.min(K.COIN_SPEED_MOST,me.coins))end
local KI=OF.kartitems
if not eX and KI~=nil and m~=nil and m.pos~=nil then
G.coinSerial=G.coinSerial+1
local g=P(0)or 0
local id="sb"..g..":"..G.coinSerial
local seed=c9(frame,g,G.coinSerial)
KI.drop_coins(id,m.pos.x,m.pos.y,m.pos.z,n,seed,g)
OF.groups.send("MODE",KI.coin_packet(id,m.pos.x,m.pos.y,m.pos.z,n,seed,g))
if SOUND_GENERAL_COIN_SPURT~=nil then OF.gamemodes.round_sound(SOUND_GENERAL_COIN_SPURT)end
end
O()
return n
end
function G.drops_frame()
local eY=OF.kartitems
if eY==nil then return 0 end
if eY.drops_count()==0 then return 0 end
local list={}
for _,entry in ipairs(T())do
list[#list+1]={localIndex=entry.localIndex,global=P(entry.localIndex)}
end
return eY.drops_frame(list,G.take_drop)
end
function G.take_drop()G.gain_coins(1)end
function G.forget_drops()
if OF.kartitems~=nil then OF.kartitems.drops_clear()end
end
function G.item_hit(bl,kind)
local m=gMarioStates[0]
if m==nil then return end
if bl~=nil and bl==P(0)then bl=nil end
local letter=(kind=="star"and N("balloon"))and"r"or"b"
aX(m,bl,false,letter,kind)
end
function G.guest()
return{
riders=function()return T()end,
riding_me=function()return aa()and me.carried==0 and me.waiting==0 end,
can_hit=function()return ax()end,
order=function()
local out={}
for _,entry in ipairs(T())do out[#out+1]=entry.localIndex end
table.sort(out,function(a,b)
local sa,sb=ad(a),ad(b)
if sa~=sb then return sa>sb end
return a<b
end)
return out
end,
roll=function(eo)return G.roll(eo,0,#T())end,
hit=function(dp,kind)G.item_hit(dp,kind)end,
friend=function(a,b)return G.mates(a,b)end,
on_box=N("blast")and function()
if me.stack>=cf()then return end
me.stack=me.stack+1
if ai("catchup")~="off"and G.behind(0)>=K.CATCH_UP_BEHIND then
me.stack=math.min(cf(),me.stack+1)
end
OF.gamemodes.round_sound(SOUND_GENERAL_BREAK_BOX)
OF.gamemodes.cue("good",nil,"sbgrab")
O()
end or nil,
}
end
function G.launch_frame(m)
local r=ag()
if r.RIDE_GROUND==nil or m.action~=r.RIDE_GROUND or frame-me.launchAt<K.LAUNCH_AGAIN then
return false
end
for _,p in ipairs(G.lists().launch)do
local dx,dz=m.pos.x-p.x,m.pos.z-p.z
if dx*dx+dz*dz<=K.LAUNCH_REACH*K.LAUNCH_REACH and math.abs(m.pos.y-p.y)<=120 then
me.launchAt=frame
m.faceAngle.y=math.floor((p.yaw or 0)*0x10000/360)%0x10000
if m.faceAngle.y>0x7FFF then m.faceAngle.y=m.faceAngle.y-0x10000 end
mario_set_forward_vel(m,math.max(K.LAUNCH_AHEAD,math.min(m.forwardVel or 0,K.LAUNCH_AHEAD+10)))
set_mario_action(m,r.RIDE_AIR,0)
m.vel.y=K.LAUNCH_UP
OF.gamemodes.round_sound(SOUND_GENERAL_BOING2)
return true
end
end
return false
end
function G.blast_target(count)
if count<=2 then return 3 elseif count<=4 then return 4 elseif count<=8 then return 6 end
return 8
end
local mode={
kartSteer=true,
forgePreviews=true,
kartItems=true,
carRide=true,
gasButtons=true,
kartFeel=true,
key="shellbattle",
name="Turbo Battle",
blurb="balloons, items, coins or the Star - a car battle on floating arenas",
how="Everybody drives a car on a floating arena.\n"
.."Z is the gas, X the brake; X while steering drifts.\n"
.."Item boxes give items: B uses one, back on the stick drops it.\n"
.."Feather: land on a rival to steal a balloon, coins or the Star.\n"
.."Arenas move: the carousel turns, the bell tolls, bridges come down.\n"
.."Balloon Battle: a hit pops a balloon and the hitter scores.\n"
.."Bob-omb Blast: the boxes give Bob-ombs, B throws the top one.\n"
.."Coin Runners: most coins wins; a hit drops yours for anyone.\n"
.."Star Thief: hold the Power Star until your count runs out.",
aims={riding="Grab the boxes, hit the others, keep your balloons."},
minPlayers=2,
saysOut=true,
maps={},
surveyKeys={"points"},
room={sweep={"cannons","pickups","enemies","bosses","projectiles",
"spawners"}},
music=SEQ_LEVEL_KOOPA_ROAD,
defaultLimit=180,
teams=true,
fourSides=true,
sidesStages={bramblewick=4,cinderhold=4,clockspring=4,kelpglass=4,pinwheel=4},
unevenSides=true,
blurbTeams="your side's points are added up - your items never hit a team-mate",
replayFirst=function()return G.replay_first()end,
contract={
syncKeys={"ofM_SbCoins","ofM_SbPts","ofM_SbRule","ofM_SbShine"},
late="play",
leaves=function(c1,why)return G.leaves(c1,why)end,
death="none",
emotes="off",
victory="stand",
endStats={"Points"},
controls={
{button="Z",text="Gas"},
{button="X",text="Brake - with the stick over: drift, held in a bend"},
{button="Stick",text="Steer"},
{button="B",text="Use your item, or throw the top bomb - stick held back: behind you"},
{button="A",text="Hop"},
{button="D-pad down",text="Call the Lakitu"},
},
rules="Everybody drives a car on a floating arena and takes items from the boxes. Balloon Battle: a hit "
.."pops a balloon and the hitter scores; Bob-omb Blast: Bob-ombs from the boxes, first to the target; "
.."Coin Runners: most coins at the bell; Star Thief: hold the Power Star until your count runs out.",
},
options={
OF.gamemodes.SIDES_ROW,
{key="game",name="The game",
help="which battle the cars fight",
choices={
{key="balloon",name="Balloon Battle",
help="a hit pops a balloon - the hitter scores"},
{key="blast",name="Bob-omb Blast",
help="the boxes give Bob-ombs - first to the target"},
{key="coins",name="Coin Runners",
help="most coins at the bell - a hit drops yours"},
{key="shine",name="Star Thief",
help="hold the Power Star until your count runs out"},
}},
{key="balloons",name="Balloons",
help="how many balloons every rider starts with",
shownIf={game="balloon"},
choices={
{key="lobby",name="for the lobby",
help="three, or five when more than eight ride"},
{key="3",name="three",help="three each"},
{key="5",name="five",help="five each"},
}},
{key="empty",name="When you run out",
help="what losing your last balloon costs",
shownIf={game="balloon"},
choices={
{key="half",name="half your points",
help="the Lakitu brings you back with three"},
{key="out",name="classic: out",
help="the last with balloons wins - the out ride on as a Bob-omb"},
}},
{key="held",name="Bombs held",
help="how many bombs a stack holds",
shownIf={game="blast"},
choices={
{key="5",name="five",help="a stack you can see over"},
{key="3",name="three",help="a short stack - throw often"},
{key="10",name="ten",help="a tall stack for a barrage"},
}},
{key="throw",name="Throw",
help="how far ahead of you a bomb comes down",
shownIf={game="blast"},
choices={
{key="15",name="medium",help="the usual throw"},
{key="10",name="short",help="a lob just ahead of you"},
{key="22",name="long",help="a long throw down the track"},
}},
{key="catchup",name="Catch-up",
help="whoever trails picks up more",
shownIf={game="blast"},
choices={
{key="on",name="on",
help="two bombs a box when three points behind"},
{key="off",name="off",help="one bomb a pickup for all"},
}},
{key="own",name="Your own bomb",
help="what your own blast does to you",
shownIf={game="blast"},
choices={
{key="throws",name="throws you",
help="a bomb jump - it costs you nothing"},
{key="harmless",name="harmless",
help="it does nothing to you at all"},
}},
{key="shinecount",name="When the Star is lost",
help="what the one who lost it keeps of their count",
shownIf={game="shine"},
choices={
{key="keep",name="keep your own count",
help="pick it up again where you left off"},
{key="reset",name="start again",
help="the whole count from the top"},
}},
{key="round",name="Round",
help="how long a battle lasts",
choices={
{key="3",name="three minutes",help="most points wins"},
{key="2",name="two minutes",help="most points wins"},
{key="5",name="five minutes",help="most points wins"},
{key="first",name="first to a score",
help="set by the lobby's size",
offeredIf=function(mode)
return OF.gamemodes.option_pick(mode.key,"game")=="balloon"
end},
}},
{key="replay",name="Replay at the end",
help="the seconds before the round was decided, again",
choices={
{key="short",name="the last three seconds",
help="played inside the ending - no extra wait"},
{key="long",name="the last six seconds",
help="the ending waits three seconds more"},
{key="off",name="no replay",
help="the winner's line over the world, as before"},
}},
},
outWord="NO BALLOONS",
boardTitle="Battle",
}
G.mode=mode
function mode.side_score(key)return G.side_score(key)end
function mode.shape_ride(m,eB)
local rc=OF.gm_shellrace
if rc==nil or rc.guest==nil or rc.shape_ride==nil then return end
rc.shape_ride(m,eB)
if not eB and N("shine")and G.holding~=nil and G.holding()and rc.top_speed~=nil then
m.forwardVel=math.min(m.forwardVel or 0,rc.top_speed()*K.STAR_SLOW)
end
end
function mode.terms()
local game=OF.gamemodes.option_showing(mode.key,"game")
if game=="shine"then return OF.lang.t("hold the Star until your count runs out")end
if game=="coins"then return OF.lang.t("collect coins - most coins wins")end
if game=="blast"then
local target=rule().target
if target>0 then return OF.lang.fill("throw Bob-ombs - first to @ points",tostring(target))end
return OF.lang.t("throw Bob-ombs - first to a score set by the lobby")
end
if OF.gamemodes.option_showing(mode.key,"round")=="first"then
local target=rule().target
if target>0 then
return OF.lang.fill("pop balloons - first to @ points",tostring(target))
end
return OF.lang.t("pop balloons - first to a score set by the lobby")
end
return OF.lang.t("pop balloons - most points wins")
end
function mode.setup(players,cE)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE_RIDE)
end
local dq,target,ep=G.dials(#players,ai("balloons"),ai("round"),
ai("game")or"balloon")
G.turns=(G.turns or 0)+1
OF.util.publish(K.RULE_KEY,string.format("%.0f %.0f %.0f %.0f",
dq,target,ep,G.turns))
if cE==nil or tonumber(cE.limit)==nil then
OF.gamemodes.set_round_clock(K.ROUND_SECONDS[ai("round")or"3"]or 180)
end
return true
end
function mode.rejoin_out()return N("balloon")and X()end
function mode.late_join(b2)
if mode.rejoin_out()then
OF.gamemodes.set_role(b2,K.ROLE_OUT)
return K.ROLE_OUT
end
OF.gamemodes.set_role(b2,K.ROLE_RIDE)
return K.ROLE_RIDE
end
mode.seat={
take=function(c2)
return ab(c2).balloons
end,
give=function(c3,kept,eZ)
if eZ=="back"and X()and tonumber(kept)~=nil then
OF.gamemodes.seat_send(c3,kept)
end
end,
}
function G.take_back()
if G.backTaken or not me.ready or not X()then return false end
local v=tonumber(OF.gamemodes.seat_back(0))
if v==nil then return false end
G.backTaken=true
me.balloons=math.max(1,math.min(rule().balloons,math.floor(v)))
O()
return true
end
local function b3()
local here=OF.gamemodes.here_place(0)
local list=here~=nil and(OF.gamemodes.surveyed_list(here,"sbDrop",K.POINTS_WANT)
or OF.gamemodes.surveyed_list(here,"points",K.POINTS_WANT))or nil
if list~=nil and#list==0 and here~=nil then
list=OF.gamemodes.surveyed_list(here,"points",K.POINTS_WANT)
end
if list==nil or#list==0 then
OF.util.publish(K.PTS_KEY,nil)
OF.util.publish(K.COINS_KEY,nil)
return nil
end
if#list>K.POINTS_WANT then
local cF={}
for i=1,K.POINTS_WANT do cF[i]=list[i]end
list=cF
end
OF.util.publish(K.PTS_KEY,OF.gamemodes.pack_points(list))
return list
end
local function b4(list)
host.seenGrab={}
for _,entry in ipairs(OF.util.connected_players())do
local row=gPlayerSyncTable[entry.localIndex]
host.seenGrab[entry.localIndex]=row~=nil and row[K.GRAB_KEY]or nil
end
host.laid=true
local r=rule()
local c4=G.slots_for_map(r.slots,ai("game")or"balloon",G.lists().coins)
if c4~=r.slots then
OF.util.publish(K.RULE_KEY,string.format("%.0f %.0f %.0f %.0f",
r.balloons,r.target,c4,r.turn or G.turns or 0))
end
bT(c4)
if G.pin_shines~=nil then G.pin_shines()end
end
function mode.pin()
local list=b3()
if list~=nil then b4(list)end
end
mode.leadPin={
keys={K.PTS_KEY,K.COINS_KEY},
run=b3,
take=function()
local list=ah()
if list~=nil then b4(list)end
end,
}
function mode.death_place(from)
local at=OF.gamemodes.round_place()
local list=ah()
if at==nil or list==nil then return nil end
local enemies=OF.gamemodes.spawn_bodies(nil,at)
local p=OF.gamemodes.pick_spawn(list,{enemies=enemies,
from=type(from)=="table"and from or nil})or list[1]
return{x=p.x,y=p.y,z=p.z,level=at.level,area=at.area}
end
local ba=false
local aA=0
function mode.rejoin_fresh()
me.coins=0
end
function mode.on_start()
host.frenzySaid=false
G.frenzySaid=false
ci()
frame=0
ba=false
aA=0
aC=99
bA=nil
taken={}
ap={}
aP=0
aL=0
ay={}
aS,bs={},{}
bh=false
aW()
G.forget_lists()
G.forget_drops()
G.safeAt=nil
G.stompHop=false
G.forget_steals()
G.ready_me()
a8()
return true
end
function G.ready_me()
me.ready=true
me.balloons=N("balloon")and rule().balloons or 0
G.backTaken=false
OF.util.publish_row(0,"ofScore",0)
G.forget_grabs()
OF.util.publish_row(0,bd,nil)
if G.start_shine~=nil then G.start_shine()end
local r=racer()
if r~=nil and r.guest_start~=nil then r.guest_start(G.guest())end
O()
end
local function b5(m)
local list=ah()
if list==nil then return false end
local np=gNetworkPlayers[0]
if np==nil or np.currAreaSyncValid==false then return false end
local place=OF.gamemodes.round_place()
if place~=nil and(np.currLevelNum~=place.level or np.currAreaIndex~=place.area)then
return false
end
if(tonumber((OF.util.asks(OF.gamemodes,"elapsed")and OF.gamemodes.elapsed()or gGlobalSyncTable.ofGmElapsed))or 0)>3 then
ba=true
ae(0)
return true
end
local order={}
local bx={}
for _,entry in ipairs(T())do
if entry.np~=nil then
table.insert(order,entry.np.globalIndex)
bx[entry.np.globalIndex]=G.teams_on()and OF.teams.of(entry.localIndex)or""
end
end
table.sort(order,function(a,b)
if bx[a]~=bx[b]then return bx[a]<bx[b]end
return a<b
end)
local dr=1
for i,g in ipairs(order)do if g==np.globalIndex then dr=i end end
local starts=G.lists().starts
local df=1
if#starts>0 then
list=starts
df=math.max(1,math.floor(#starts/math.max(1,#order)))
end
local p=list[(((dr-1)*df+rule().turn)%#list)+1]
local eC=math.floor((dr-1)/#list)
local x,z=p.x+eC*150,p.z+eC*150
local y=aF(x,p.y+300,z)or p.y
local f_,f0=middle(list)
ba=true
m.pos.x,m.pos.y,m.pos.z=x,y+20,z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.faceAngle.y=b8(x,z,f_,f0)
m.intendedYaw=m.faceAngle.y
if m.marioObj~=nil then
m.marioObj.oPosX,m.marioObj.oPosY,m.marioObj.oPosZ=m.pos.x,m.pos.y,m.pos.z
m.marioObj.oMoveAngleYaw=m.faceAngle.y
end
local r=ag()
if r.RIDE_GROUND~=nil then
mario_set_forward_vel(m,0)
set_mario_action(m,r.RIDE_GROUND,1)
end
OF.util.camera_behind_soon()
return true
end
G.open_round=b5
local a2=nil
local function dt(m)
if m==nil or m.action==nil then return false end
if(m.health or 0)<0x100 then return false end
if a2==nil then
a2={[ACT_GROUP_STATIONARY]=true,[ACT_GROUP_MOVING]=true,
[ACT_GROUP_AIRBORNE]=true}
end
return a2[m.action&ACT_GROUP_MASK]==true
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
local c5=OF.gamemodes.state()
if(c5==OF.gamemodes.ACTIVE or c5==OF.gamemodes.COUNTDOWN)
and OF.util.round_screen()and ag().shut_the_ways~=nil then
ag().shut_the_ways(true)
end
if c5~=OF.gamemodes.ACTIVE then
if OF.gamemodes.is_over()and aa()and ag().end_rest~=nil then ag().end_rest(m)end
return
end
if OF.gamemodes.role(0)==K.ROLE_OUT and me.spent and R(m)then
set_mario_action(m,ACT_FREEFALL,0)
return
end
if not aa()and not aT()then return end
local r=ag()
if r.RIDE_GROUND==nil then return end
if not ba then
b5(m)
return
end
if me.carried>0 then ee(m)return end
if me.waiting>0 then
OF.input.freeze(m)
m.vel.x,m.vel.z,m.forwardVel=0,0,0
return
end
if R(m)then aA=0 return end
aA=aA+1
if aA<K.REMOUNT_FRAMES or not dt(m)then return end
aA=0
if(m.forwardVel or 0)<K.PUSH_OFF then mario_set_forward_vel(m,K.PUSH_OFF)end
set_mario_action(m,r.RIDE_GROUND,0)
end
local function cG()
local before=flags()
if me.carried>0 then me.carried=me.carried-1 end
if me.waiting>0 then
me.waiting=me.waiting-1
if me.waiting==0 then
me.balloons=K.COMEBACK_BALLOONS
me.stack=0
ae(0)
me.invUntil=frame+K.LAKITU_FRAMES+K.INVINCIBLE
local m=gMarioStates[0]
if m~=nil then m.invincTimer=K.LAKITU_FRAMES+K.INVINCIBLE end
end
end
if before~=flags()then O()end
end
local function a3(m)
if me.carried>0 or me.waiting>0 then return end
local manual=m.controller~=nil and((m.controller.buttonPressed or 0)&D_JPAD)~=0
if manual then
me.stack=0
if N("shine")and G.drop_shine~=nil then G.drop_shine(m,false)end
if N("blast")then aM(-1)end
ae(K.LAKITU_MANUAL,G.safeAt)
return
end
local list=ah()
if list==nil then return end
local low=dO(list)
if low~=nil and m.pos.y<low-K.FALL_BELOW and(m.vel.y or 0)<=0 then
G.fell(m)
end
end
G.check_falls=a3
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
bU()
aC=aC+1
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
if aT()then
cG()
a3(m)
return
end
if not aa()then return end
if not me.ready then G.ready_me()end
G.take_back()
if not ba then return end
cG()
G.tick_shine()
a3(m)
if me.carried==0 and me.waiting==0 then
bo(m)
ey(m)
G.stomp_frame(m)
G.stomp_check(m)
if X()then bI(m)end
G.touch_shine(m)
G.launch_frame(m)
local r=racer()
if r~=nil and r.guest_frame~=nil then r.guest_frame(m,not N("blast"))end
local du=B_BUTTON or 0x4000
local cu=m.controller~=nil
and((m.controller.buttonPressed or 0)&du)~=0
if cu and N("blast")then dD(m)end
end
bA={x=m.pos.x,y=m.pos.y,z=m.pos.z}
if ag().RIDE_GROUND~=nil and m.action==ag().RIDE_GROUND and me.carried==0 then
G.safeAt=G.safeAt or{}
G.safeAt.x,G.safeAt.y,G.safeAt.z=m.pos.x,m.pos.y,m.pos.z
end
if written==nil then O()end
end
function mode.scenery()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
local eq=OF.gm_shellrace
if not N("blast")and eq~=nil and eq.guest~=nil and eq.warm_countdown~=nil
and OF.gamemodes.role(0)==K.ROLE_RIDE then
eq.warm_countdown()
end
if G.showing()then bH()end
return
end
frame=frame+1
bH()
br()
cT()
bX()
G.steal_lines()
local r=racer()
if r~=nil and r.guest_scenery~=nil then r.guest_scenery(G.lists().boxes)end
G.drops_frame()
if G.shine_scenery~=nil then G.shine_scenery()end
OF.gamemodes.every_seat(function(index)
if not bQ(index)and not b0(index)then av(index)end
end)
end
function G.side_held(key)
local dv=0
for _,entry in ipairs(OF.teams.members(key))do
local row=gPlayerSyncTable[entry.localIndex]
if row~=nil and row[K.ROW_KEY]~=nil then
dv=dv+math.max(0,K.SHINE_BAR-(tonumber(ab(entry.localIndex).shine)or K.SHINE_BAR))
end
end
return dv
end
function G.side_score(key)
if N("shine")then return G.side_held(key)end
return OF.teams.score(key)
end
function G.side_totals()
local out={}
for _,d8 in ipairs(OF.teams.LIST)do out[d8.key]=G.side_score(d8.key)end
return out
end
function G.side_size()
local most=1
for _,e_ in ipairs(OF.teams.LIST)do most=math.max(most,#OF.teams.members(e_.key))end
return most
end
function G.side_target()
return rule().target*G.side_size()
end
function G.side_finish()
local dg=G.side_totals()
OF.gamemodes.finish(OF.teams.result_text(dg),OF.gamemodes.team_winner((OF.teams.leader(dg))))
end
function G.side_host()
if not G.teams_on()then return false end
if N("shine")then return false end
local target=rule().target
if target>0 then
local e0=G.side_target()
for _,e1 in ipairs(OF.teams.LIST)do
if OF.teams.score(e1.key)>=e0 then
G.side_finish()
return true
end
end
end
if X()then
local c6=OF.teams.last_side_standing(function(f1)return OF.gamemodes.role(f1)==K.ROLE_RIDE end)
if c6==false then
OF.gamemodes.finish("Nobody was left riding.")
return true
elseif c6~=nil then
OF.gamemodes.finish("@ won as the last side riding.",OF.gamemodes.team_winner(c6),
OF.teams.side_name(c6.key))
return true
end
end
return false
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if host.laid then bq()end
if G.host_shine~=nil and G.host_shine()then return end
if G.teams_on()then
G.side_host()
return
end
local target=rule().target
if target>0 and not N("shine")then
for _,entry in ipairs(T())do
if ad(entry.localIndex)>=target then
OF.gamemodes.finish((target==1 and"@ won with 1 point."or"@ won with @ points."),entry.np.name,
entry.np.name,tostring(target))
return
end
end
end
if X()and not N("shine")then
local left=T()
if#left==1 then
OF.gamemodes.finish("@ won as the last rider up.",left[1].np.name,
left[1].np.name)
elseif#left==0 then
OF.gamemodes.finish("Nobody was left riding.")
end
end
end
function mode.still_winnable()
return#T()>=(X()and 1 or 2)
end
local function cH(entry)
local r=ab(entry.localIndex)
return-r.emptied*1000+r.landed
end
G.breaker=cH
function mode.on_timeout()
if G.shine_timeout~=nil and N("shine")then
G.shine_timeout()
return
end
if G.teams_on()then
G.side_finish()
return
end
local list=T()
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE_OUT))do table.insert(list,entry)end
local best,names=OF.gamemodes.best_of(list,
function(entry)return ad(entry.localIndex)end,false,cH)
if best==nil or best<=0 then
OF.gamemodes.finish(N("balloon")and"Nobody popped a balloon."or"Nobody scored.")
elseif#names>1 then
OF.gamemodes.finish((best==1 and"Time - a draw at 1 point."or"Time - a draw at @ points."),nil,tostring(best))
else
OF.gamemodes.finish((best==1 and"@ won with 1 point."or"@ won with @ points."),names[1],names[1],tostring(best))
end
end
local function cd(a,b)
if a.value~=b.value then return a.value>b.value end
return a.localIndex<b.localIndex
end
function mode.board()
local rows={}
local list=T()
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE_OUT))do table.insert(list,entry)end
for _,entry in ipairs(list)do
local r=ab(entry.localIndex)
local cm
if N("shine")then
cm=G.shine_left_text~=nil and G.shine_left_text(entry.localIndex)or""
elseif N("coins")then
cm=OF.lang.fill("@ coins",tostring(ad(entry.localIndex)))
else
cm=OF.lang.fill("@ pts",tostring(ad(entry.localIndex)))
end
local value=ad(entry.localIndex)
if N("shine")then value=-r.shine end
table.insert(rows,{localIndex=entry.localIndex,name=entry.np.name,
right=cm,value=value,balloons=r.balloons})
end
table.sort(rows,cd)
return rows
end
function G.legend_lines()
return{
OF.lang.t("Z - gas, X - brake, stick - steer"),
OF.lang.t("X with the stick over - drift, held in a bend"),
N("blast")and OF.lang.t("B - throw the top bomb")or OF.lang.t("B - use your item"),
N("blast")and OF.lang.t("B - drop a mine behind you (stick held back)")
or OF.lang.t("B - drop or throw it behind you (stick held back)"),
OF.lang.t("A - hop"),
OF.lang.t("D-pad down - call the Lakitu"),
}
end
function mode.hud()
local role=OF.gamemodes.role(0)
if role==K.ROLE_OUT then
if ak(0)then
OF.gamemodes.out_banner()
if OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("ghost",OF.lang.t("Bob-omb ride"),{prio=50,tone="warn"})
end
return
end
OF.gamemodes.out_banner()
return
end
if role~=K.ROLE_RIDE then return end
local cz=djui_hud_get_screen_width()
local cv=djui_hud_get_screen_height()
if G.frenzy()and not G.frenzySaid then
G.frenzySaid=true
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("roundstate",OF.lang.t("FRENZY"),OF.lang.t("Coins come back twice as fast"))
end
end
if OF.util.asks(OF.hud,"state_line")then
if me.carried>0 or me.waiting>0 then
OF.hud.state_line("lakitu",OF.lang.t("Lakitu has you"),{prio=60,tone="mute"})
end
OF.hud.state_line("kit",nil,{prio=50,icons=mode.kit_icons()})
end
OF.util.legend(G.legend_lines())
local er=OF.gm_shellrace
if not N("blast")and er~=nil and er.guest~=nil and er.draw_item_slot~=nil then
djui_hud_set_resolution(RESOLUTION_DJUI)
er.draw_item_slot(djui_hud_get_screen_width(),djui_hud_get_screen_height())
end
local rows=mode.board()
if#rows>0 then
if OF.util.asks(OF.gamemodes,"board_cap")then
rows=OF.gamemodes.board_cap(rows,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(cz*0.03,cv*0.24,
OF.lang.t("Battle"),rows,{column=130})
end
end
function mode.kit_icons()
local items={}
if N("shine")then
items[#items+1]={icon="star",tone="target",empty=aG()==nil,
text=tostring(math.ceil(me.shineLeft/30))}
elseif N("balloon")then
for _=1,math.max(0,me.balloons or 0)do
items[#items+1]={icon="balloon",tone="bad"}
end
elseif N("blast")then
items[#items+1]={icon="score",tone="target",text=tostring(ad(0))}
end
items[#items+1]={icon="coin",tone="ink",text=tostring(me.coins or 0)}
if N("blast")then items[#items+1]={icon="bomb",count=me.stack,tone="ink"}end
return items
end
function mode.cleanup()
if ag().open_the_ways~=nil then ag().open_the_ways()end
if ag().car_cleanup~=nil then ag().car_cleanup()end
aW()
cU()
for e2 in pairs(aK)do hide("sbGround"..e2)end
local e3=racer()
if e3~=nil and e3.guest_stop~=nil then e3.guest_stop()end
G.forget_drops()
G.forget_lists()
aK={}
OF.gamemodes.every_seat(av)
if G.cleanup_shine~=nil then G.cleanup_shine()end
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
if m~=nil and R(m)then
mario_set_forward_vel(m,0)
set_mario_action(m,ACT_IDLE,0)
end
if m~=nil then m.invincTimer=0 end
ci()
ba=false
taken={}
ap={}
ay={}
aS,bs={},{}
bh=false
bA=nil
aZ,points=nil,nil
OF.util.publish_row(0,b6,nil)
G.forget_grabs()
OF.util.publish_row(0,bd,nil)
if OF.util.is_host()then
OF.util.publish(K.RULE_KEY,nil)
OF.util.publish(K.PTS_KEY,nil)
OF.util.publish(K.COINS_KEY,nil)
OF.util.publish(K.SHINE_KEY,nil)
end
host={slots={},serial=0,seenGrab={},laid=false}
return true
end
function mode.controls_lines()
return G.legend_lines()
end
local aH={}
function G.replay_first()
for k=#aH,1,-1 do aH[k]=nil end
local ss=OF.turbosoccer
if ss~=nil and type(ss.replay_first)=="function"then
for _,name in ipairs(ss.replay_first())do aH[#aH+1]=name end
end
for i=0,MAX_PLAYERS-1 do
if OF.groups.same(i)then aH[#aH+1]="sbShell"..i end
end
return aH
end
function G.leaves(bn,why)
local _=why
if bn==nil then return false end
av(bn)
hide("sbGhost"..bn)
return true
end
function mode.end_stat(key,c7)
if key~="Points"then return nil end
return OF.util.row_score(gPlayerSyncTable[c7])
end
K.DYN={
pinwheel={kind="carousel",x=0,y=1250,z=0},
clockspring={kind="bell",x=0,y=1900,z=0,bell=2350},
cinderhold={kind="bridges",ramp=1600,hingeX=5750,hingeZ=1000,winchX=6280,winchZ=1045,winchTop=2500},
}
K.CAROUSEL_R,K.CAROUSEL_TOP=1320,12
K.CAROUSEL_TURN,K.CAROUSEL_EASE=30,3
K.CARRY_MOST=400
K.CARRY_STEP=2.5
K.CARRY_OVER=40
K.LEAF_LONG,K.LEAF_OUTER=1000,360
K.BRIDGE_FIRST,K.BRIDGE_CYCLE=28,45
K.BRIDGE_WARN,K.BRIDGE_MOVE,K.BRIDGE_DOWN=2,2,13
K.BRIDGE_WIGGLE=0.03
K.CHAIN_LINKS,K.CHAIN_SCALE=7,0.7
K.BELL_EVERY,K.BELL_WARN=40,2
K.BELL_REACH,K.BELL_LOW=1250,150
K.BELL_SHOVE=26
K.BELL_HEARD=4000
K.DYN_REACH=6000
G.dyn={key=nil,leaves={},lights={},angle=0,raise=1,tolls=0}
G.MODEL={}
if type(smlua_model_util_get_id)=="function"then
G.MODEL.carousel=smlua_model_util_get_id("of_ba_carousel_geo")
G.MODEL.leaf=smlua_model_util_get_id("of_ba_leaf_geo")
G.MODEL.amber=smlua_model_util_get_id("of_ba_beacon_amber_geo")
G.MODEL.red=smlua_model_util_get_id("of_ba_beacon_red_geo")
end
function G.mesh(name)
local get=rawget(_G,"smlua_collision_util_get")
if type(get)~="function"then return nil end
G.meshes=G.meshes or{}
if G.meshes[name]==nil then G.meshes[name]=get(name)or false end
return G.meshes[name]or nil
end
function G.ease(u)
u=math.max(0,math.min(1,u))
return u*u*(3-2*u)
end
local function cI(v)
v=math.floor(v)%0x10000
return v>0x7FFF and v-0x10000 or v
end
function G.arena_here()
local v=OF.venues
local key=v~=nil and v.built or nil
local fC=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if key==nil or K.DYN[key]==nil or fC==nil then return nil end
if v.builtLevel~=nil and fC.currLevelNum~=v.builtLevel then return nil end
return key
end
function G.battle_clock()
local gm=OF.gamemodes
if gm==nil or gm.state()~=gm.ACTIVE or type(gm.current)~="function"then return nil end
local eD=gm.current()
if eD==nil or eD.key~=mode.key then return nil end
if type(gm.hazard_time)=="function"then return gm.hazard_time()end
return type(gm.since_start)=="function"and gm.since_start()or nil
end
function G.carousel_angle(t)
if t==nil or t<=0 then return 0 end
local e=K.CAROUSEL_EASE
local es=t<e and t*t/(2*e)/K.CAROUSEL_TURN or(t-e/2)/K.CAROUSEL_TURN
return math.floor((es%1)*0x10000)
end
function G.bridge_at(t)
if t==nil or t<K.BRIDGE_FIRST then return 1,true,"up"end
local p=(t-K.BRIDGE_FIRST)%K.BRIDGE_CYCLE
local W,M,D=K.BRIDGE_WARN,K.BRIDGE_MOVE,K.BRIDGE_DOWN
if p<W then return 1,true,"warn"end
if p<W+M then return 1-G.ease((p-W)/M),false,"lower"end
if p<W+M+D then return 0,true,"down"end
if p<2*W+M+D then return 0,true,"warn"end
if p<2*W+2*M+D then return G.ease((p-2*W-M-D)/M),false,"raise"end
return 1,true,"up"
end
function G.bell_at(t)
if t==nil or t<0 then return 0,nil end
local k=math.floor(t/K.BELL_EVERY)
local left=(k+1)*K.BELL_EVERY-t
return k,left<=K.BELL_WARN and left or nil
end
function G.carry(m,delta)
if m==nil or m.pos==nil or delta==0 or math.abs(delta)>K.CARRY_MOST then return false end
if ACT_FLAG_AIR~=nil and((m.action or 0)&ACT_FLAG_AIR)~=0 then return false end
local r=ag()
if r.RIDE_AIR~=nil and m.action==r.RIDE_AIR then return false end
local c=K.DYN.pinwheel
local dx,dz=m.pos.x-c.x,m.pos.z-c.z
local fy=OF.util.optional("find_floor_height",nil,m.pos.x,m.pos.y+80,m.pos.z)
fy=(type(fy)=="number"and fy>-10000)and fy or tonumber(m.floorHeight)or m.pos.y
if dx*dx+dz*dz>(K.CAROUSEL_R-10)^2 or math.abs(fy-(c.y+K.CAROUSEL_TOP))>4
or m.pos.y-fy>K.CARRY_OVER then
return false
end
local a=delta*math.pi/0x8000
local fD,sa=math.cos(a),math.sin(a)
local aI=G.carryPend or{x=0,z=0}
G.carryPend=aI
aI.x=aI.x+(dx*fD+dz*sa-dx)
aI.z=aI.z+(-dx*sa+dz*fD-dz)
m.faceAngle.y=cI((m.faceAngle.y or 0)+delta)
if aI.x*aI.x+aI.z*aI.z>=K.CARRY_STEP*K.CARRY_STEP then
m.pos.x,m.pos.z=m.pos.x+aI.x,m.pos.z+aI.z
aI.x,aI.z=0,0
end
return true
end
function G.leaf_frame_of(q,s)
local c=K.DYN.cinderhold
local function d9(x,z)
for _=1,q%4 do x,z=-z,x end
return x,z
end
local f2,f3=d9(c.hingeX,s*c.hingeZ)
local dx,dz=d9(0,-s)
local yaw=cI(math.floor(math.atan(dx,dz)*0x8000/math.pi+0.5))
return f2,f3,yaw,d9
end
function G.chain_ends(q,s,et)
local c=K.DYN.cinderhold
local _,_,_,eE=G.leaf_frame_of(q,s)
local th=et*math.pi/2
local f4,f5=eE(c.hingeX+K.LEAF_OUTER,s*(c.hingeZ-K.LEAF_LONG*math.cos(th)))
local f6,f7=eE(c.winchX,s*c.winchZ)
return f4,c.ramp+K.LEAF_LONG*math.sin(th),f5,f6,c.winchTop,f7
end
local function bz(bhv,model,x,y,z,eu)
if bhv==nil or model==nil then return nil end
if OF.slots==nil or type(OF.slots.spawn_non_sync)~="function"then return nil end
return OF.slots.spawn_non_sync(bhv,model,x,y,z,eu)
end
local function cj(model,x,y,z)
return bz(id_bhvLllHexagonalMesh,model,x,y,z,function(o)
o.oCollisionDistance=K.DYN_REACH
o.oDrawingDistance=20000
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=0,0,0
end)
end
function G.dyn_clear()
local D=G.dyn
local function c8(o)if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end end
c8(D.car)
for _,ea in ipairs(D.leaves)do
c8(ea.o)
for _,l in ipairs(ea.links)do c8(l)end
end
for _,o in pairs(D.lights)do c8(o)end
D.car,D.leaves,D.lights=nil,{},{}
end
function G.dyn_build(key)
local D=G.dyn
G.dyn_clear()
if key~=D.key then D.angle,D.raise,D.restAt=0,1,nil end
D.key=key
D.kind=key~=nil and K.DYN[key].kind or nil
D.tolls=select(1,G.bell_at(G.battle_clock()))
if D.kind=="carousel"then
local c=K.DYN.pinwheel
D.car=cj(G.MODEL.carousel,c.x,c.y,c.z)
elseif D.kind=="bridges"then
for q=0,3 do
for _,s in ipairs({-1,1})do
local fE,hz,yaw=G.leaf_frame_of(q,s)
local dw={q=q,s=s,yaw=yaw,links={}}
dw.o=cj(G.MODEL.leaf,fE,K.DYN.cinderhold.ramp,hz)
for k=1,K.CHAIN_LINKS do
dw.links[k]=bz(id_bhvStaticObject,E_MODEL_METALLIC_BALL,fE,K.DYN.cinderhold.ramp,hz,
function(o)OF.util.optional("obj_scale",nil,o,K.CHAIN_SCALE)end)
end
D.leaves[#D.leaves+1]=dw
end
end
end
end
function G.dyn_whole()
local D=G.dyn
if D.kind=="carousel"then return OF.util.owns(D.car)end
if D.kind=="bridges"then
for _,e4 in ipairs(D.leaves)do if not OF.util.owns(e4.o)then return false end end
return#D.leaves>0
end
return true
end
K.BEACON_INVISIBLE=0x10
function G.dyn_light(name,x,y,z,eb,power)
local D=G.dyn
local o=D.lights[name]
if not OF.util.owns(o)then
if power<=0 then return nil end
o=bz(id_bhvStaticObject,G.MODEL[eb],x,y,z,function(b)b.oDrawingDistance=20000 end)
D.lights[name]=o
if o==nil then return nil end
end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
local cw=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
local hide=GRAPH_RENDER_INVISIBLE or K.BEACON_INVISIBLE
if cw~=nil then
if power>0 then cw.flags=cw.flags&~hide else cw.flags=cw.flags|hide end
end
if power>0 then OF.util.optional("obj_scale",nil,o,0.5+0.5*power)end
return o
end
local function aO(o,sound)
if sound==nil then return end
local e5=OF.gamemodes
if o~=nil and type(e5.round_sound_from)=="function"then e5.round_sound_from(o,sound)else e5.round_sound(sound)end
end
function G.carousel_frame(t)
local D=G.dyn
local want=0
if t~=nil then
want=G.carousel_angle(t)
elseif D.angle~=0 then
local eF=D.angle+math.floor(0x10000/(K.CAROUSEL_TURN*30))
want=eF>=0x10000 and 0 or eF
end
local delta=cI(want-D.angle)
if t~=nil and D.angle==0 and want~=0 and t<1 then aO(D.car,SOUND_GENERAL_MOVING_PLATFORM_SWITCH)end
D.angle=want
local o=D.car
if OF.util.owns(o)then
local mesh=G.mesh("of_ba_carousel_col")
if mesh~=nil then o.collisionData=mesh end
o.oCollisionDistance=K.DYN_REACH
o.oFaceAngleYaw,o.oMoveAngleYaw=cI(want),cI(want)
o.oAngleVelYaw=0
end
G.carry(gMarioStates[0],delta)
local c=K.DYN.pinwheel
local a=want*math.pi/0x8000
G.dyn_light("carousel",c.x+1000*math.sin(a),c.y+1250,c.z+1000*math.cos(a),"amber",
t~=nil and 0.6 or 0)
return delta
end
function G.bridges_frame(t)
local D=G.dyn
local now=OF.gamemodes.now_s~=nil and OF.gamemodes.now_s()or 0
local a_,solid,phase
if t~=nil then
a_,solid,phase=G.bridge_at(t)
D.restAt=nil
elseif D.raise<1 then
if D.restAt==nil then D.restAt,D.restFrom=now,D.raise end
local eG=now-D.restAt
if eG<K.BRIDGE_WARN then
a_,solid,phase=D.restFrom,true,"warn"
else
local u=G.ease((eG-K.BRIDGE_WARN)/K.BRIDGE_MOVE)
a_,solid,phase=D.restFrom+(1-D.restFrom)*u,u>=1,u>=1 and"up"or"raise"
end
else
a_,solid,phase=1,true,"up"
end
local was=D.phase
D.raise,D.phase=a_,phase
local cn=a_
if phase=="warn"then
local w=K.BRIDGE_WIGGLE*(0.5+0.5*math.sin(now*40))
cn=a_>=1 and 1-w or a_+w
end
local mesh=G.mesh("of_ba_leaf_col")
local m=gMarioStates[0]
local bb,best=nil,nil
for _,bP in ipairs(D.leaves)do
local o=bP.o
if OF.util.owns(o)then
o.collisionData=solid and mesh or nil
o.oCollisionDistance=K.DYN_REACH
o.oFaceAngleYaw,o.oMoveAngleYaw=bP.yaw,bP.yaw
o.oFaceAnglePitch=cI(-math.floor(cn*0x4000+0.5))
o.oAngleVelPitch=0
if m~=nil and m.pos~=nil then
local d=(m.pos.x-o.oPosX)^2+(m.pos.z-o.oPosZ)^2
if best==nil or d<best then bb,best=o,d end
end
end
local f8,ty,f9,fF,fG,fH=G.chain_ends(bP.q,bP.s,cn)
for k,l in ipairs(bP.links)do
if OF.util.owns(l)then
local f=k/(#bP.links+1)
l.oPosX,l.oPosY,l.oPosZ=fF+(f8-fF)*f,fG+(ty-fG)*f-60*cn*math.sin(math.pi*f),fH+(f9-fH)*f
end
end
end
local ec=phase=="warn"or phase=="lower"or phase=="raise"
local c=K.DYN.cinderhold
for q=0,3 do
local x,z=c.hingeX,0
for _=1,q do x,z=-z,x end
G.dyn_light("breach"..q,x,c.ramp+1250,z,"red",
ec and(phase=="warn"and 1.4+0.8*math.sin(now*12)or 2.2)or 0)
end
if ec then
D.rattle=(D.rattle or 0)+1
if D.rattle%8==1 then aO(bb,D.rattle%16==1 and SOUND_GENERAL_CHAIN_CHOMP1 or SOUND_GENERAL_CHAIN_CHOMP2)end
else
D.rattle=0
end
if was~=nil and was~=phase then
if phase=="down"then aO(bb,SOUND_GENERAL_BIG_POUND)
elseif phase=="up"and was=="raise"then aO(bb,SOUND_GENERAL_CLOSE_IRON_DOOR)
elseif phase=="lower"or phase=="raise"then aO(bb,SOUND_GENERAL_ELEVATOR_MOVE)end
end
return phase
end
function G.toll_me(m)
if m==nil or m.pos==nil or not aa()or me.carried>0 or me.waiting>0 then return false end
local c=K.DYN.clockspring
local dx,dz=m.pos.x-c.x,m.pos.z-c.z
local d=math.sqrt(dx*dx+dz*dz)
local r=ag()
if d>K.BELL_REACH or m.pos.y<c.y-K.BELL_LOW or r.RIDE_GROUND==nil or m.action~=r.RIDE_GROUND then
return false
end
if d<1 then dx,dz,d=0,1,1 end
set_mario_action(m,r.RIDE_HIT,r.HIT_SPIN or 1)
if r.shove~=nil then r.shove.x,r.shove.z=r.shove.x+dx/d*K.BELL_SHOVE,r.shove.z+dz/d*K.BELL_SHOVE end
if N("shine")and G.holding()then al(m,false)end
G.tolled=(G.tolled or 0)+1
return true
end
function G.bell_frame(t)
local D=G.dyn
local c=K.DYN.clockspring
if t==nil then
D.tolls=0
G.dyn_light("bell",c.x,c.bell,c.z,"amber",0)
return nil
end
local k,left=G.bell_at(t)
local m=gMarioStates[0]
if left~=nil then
local u=1-left/K.BELL_WARN
G.dyn_light("bell",c.x,c.bell,c.z,"amber",6+8*u+1.2*math.sin(u*40))
local tick=math.floor((K.BELL_WARN-left)*(2+4*u))
if tick~=D.tick then
D.tick=tick
OF.gamemodes.round_sound(SOUND_GENERAL_BIG_CLOCK)
end
if m~=nil and m.pos~=nil and m.pos.x^2+m.pos.z^2<K.BELL_HEARD^2 and OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("bell",OF.lang.t("The bell tolls"),{prio=45,tone="warn"})
end
elseif D.flash~=nil and D.flash>0 then
D.flash=D.flash-1
G.dyn_light("bell",c.x,c.bell,c.z,"amber",16*D.flash/15)
else
G.dyn_light("bell",c.x,c.bell,c.z,"amber",0)
D.tick=nil
end
if k>(D.tolls or 0)then
D.tolls=k
if t-k*K.BELL_EVERY<1 then
D.flash=15
OF.gamemodes.round_sound(SOUND_GENERAL_BIG_POUND)
OF.gamemodes.round_sound(SOUND_GENERAL_LOUD_POUND)
local F=OF.foes
if F~=nil and type(F.wave)=="function"then F.wave(c.x,c.y,c.z,200,60,18,1.2)end
local e6=OF.gm_shellrace
if e6~=nil and type(e6.horn_waves)=="function"then e6.horn_waves(c.x,c.bell-200,c.z)end
G.toll_me(m)
return"toll"
end
end
return left~=nil and"warn"or"still"
end
function G.dyn_frame()
local key=G.arena_here()
local D=G.dyn
if key~=D.key or(key~=nil and not G.dyn_whole())then G.dyn_build(key)end
if key==nil then return nil end
local t=G.battle_clock()
local m=gMarioStates[0]
local r=ag()
if t~=nil and m~=nil and r.shove_step~=nil and r.shove~=nil
and math.abs(r.shove.x)+math.abs(r.shove.z)>0 then
r.shove_step(m)
end
if D.kind=="carousel"then return G.carousel_frame(t)end
if D.kind=="bridges"then return G.bridges_frame(t)end
return G.bell_frame(t)
end
hook_event(HOOK_UPDATE,function()G.dyn_frame()end,{group="any"})
OF.gamemodes.register(mode)
