OF=OF or{}
OF.hzwarden=OF.hzwarden or{}
local W=OF.hzwarden
local N=OF.hordeai
local HK=OF.hordekinds
W.KEY,W.ID="warden",19
W.GEO,W.AURA_GEO,W.RIG="of_foe_hzwarden_geo","of_foe_hzaura_geo","hzwarden"W.AURA_REACH,W.AURA_TAKES=600,0.5
W.SLAM_FIRST,W.SLAM_EVERY,W.SLAM_TELL,W.SLAM_FRAMES=240,600,30,60
W.SLAM_REACH,W.SLAM_UP,W.SLAM_DAMAGE=600,220,40
W.CALL_FRAMES,W.CALL_AT,W.CALL_EMBERS,W.CALL_RING=54,26,6,170
W.LANTERN_HP,W.STAGGER_FRAMES=2000,90
W.RISE_FRAMES,W.RISE_DEPTH=60,340
W.SWIPE_FROM,W.REACH,W.STAND_OFF=165,185,112
W.CORPSE_FRAMES,W.SINK_FRAMES=150,45
W.WALK,W.SLAM,W.CALL,W.STAGGER,W.RISE=0,1,2,3,4
W.BROKEN=50
function W.mark_of(phase,broken)return(phase or 0)+1+(broken and W.BROKEN or 0)end
function W.read_mark(mark)mark=math.floor(tonumber(mark)or 0)if mark<=0 then return W.WALK,false end
local broken=mark>W.BROKEN
return(broken and mark-W.BROKEN or mark)-1,broken
end
local function ap()return OF.gamemodes.room_now()end
local function lobby()return OF.horde~=nil and type(OF.horde.roster)=="function"and math.max(1,#OF.horde.roster())or 1
end
OF.foes=OF.foes or{}
OF.foes.RIGS=OF.foes.RIGS or{}
OF.foes.CLIPS=OF.foes.CLIPS or{}
OF.foes.FOLLOW=OF.foes.FOLLOW or{}
OF.foes.RIGS.hzwarden=[[
root    -       0    0    0
hips    root    0  128    0
chest   hips    0   30   -2
torso   chest   0   46   -6
head    torso   0   54   14
hat     head    0   74   -4
armR    torso -44   38   -6
foreR   armR   -2  -58    0
handR   foreR   0  -52    2
armL    torso  44   38   -6
foreL   armL    2  -58    0
handL   foreL   0  -52    2
pole    handL   0   -6    6
lantern pole   58    0  166
sk0a    hips   16    2   33
sk0b    sk0a    3  -58    7
sk1a    hips   38    2   16
sk1b    sk1a    8  -58    4
sk2a    hips   38    2  -16
sk2b    sk2a    8  -60   -4
sk3a    hips   16    2  -30
sk3b    sk3a    3  -62   -7
sk4a    hips  -16    2  -30
sk4b    sk4a   -3  -62   -7
sk5a    hips  -38    2  -16
sk5b    sk5a   -8  -60   -4
sk6a    hips  -38    2   16
sk6b    sk6a   -8  -58    4
sk7a    hips  -16    2   33
sk7b    sk7a   -3  -58    7
thighR  hips  -22   -6    0
shinR   thighR  0  -58    2
footR   shinR   0  -54   -2
thighL  hips   22   -6    0
shinL   thighL  0  -58    2
footL   shinL   0  -54   -2
]]
OF.foes.FOLLOW.hzwarden=[[
lantern 0.85  0.20  0.22  1.60  0.00     - -
sk0a    0.40  0.30  0.32  0.70  1.20    25 L+
sk0b    0.55  0.25  0.28  0.90  0.60    25 L+
sk1a    0.40  0.30  0.32  0.70  1.20    65 L+
sk1b    0.55  0.25  0.28  0.90  0.60    65 -
sk2a    0.40  0.30  0.32  0.70  1.20   115 L-
sk2b    0.55  0.25  0.28  0.90  0.60   115 -
sk3a    0.40  0.30  0.32  0.70  1.20   155 L-
sk3b    0.55  0.25  0.28  0.90  0.60   155 L-
sk4a    0.40  0.30  0.32  0.70  1.20   205 R-
sk4b    0.55  0.25  0.28  0.90  0.60   205 R-
sk5a    0.40  0.30  0.32  0.70  1.20   245 R-
sk5b    0.55  0.25  0.28  0.90  0.60   245 -
sk6a    0.40  0.30  0.32  0.70  1.20   295 R+
sk6b    0.55  0.25  0.28  0.90  0.60   295 -
sk7a    0.40  0.30  0.32  0.70  1.20   335 R+
sk7b    0.55  0.25  0.28  0.90  0.60   335 R+
]]
OF.foes.CLIPS.hzwarden={{"idle",60,true,[[
 0: @ 0 -4 0 | chest 14 0 0 | torso 14 0 0 | head -20 0 0 | armR -8 0 -10 | foreR -24 0 0 | handR 8 0 0 | armL -12 0 12 | foreL -74 0 0 | handL -32 0 -12 | thighR -6 0 -4 | shinR 12 0 0 | footR -6 0 4 | thighL -6 0 4 | shinL 12 0 0 | footL -6 0 -4
30: @ 0 -6 0 | chest 16 0 0 | torso 16 0 0 | head -22 4 0 | armR -10 0 -11 | foreR -27 0 0 | armL -13 0 12 | foreL -74 0 0 | handL -35 0 -12 | thighR -7 0 -4 | shinR 15 0 0 | footR -8 0 4 | thighL -7 0 4 | shinL 15 0 0 | footL -8 0 -4
]]},{"walk",48,true,[[
 0: @ 0 -7 0 | hips 0 8 0 | chest 14 -4 0 | torso 12 -4 0 | head -18 6 0 | armR 8 0 -8 | foreR -26 0 0 | handR 6 0 0 | armL -24 0 12 | foreL -72 0 0 | handL -16 0 -12 | thighR -26 0 -2 | shinR 10 0 0 | footR 12 0 2 | thighL 22 0 2 | shinL 18 0 0 | footL -16 0 -2
12: @ 0 -1 0 | hips 0 3 0 | thighR -8 0 -2 | shinR 12 0 0 | footR -4 0 2 | thighL -16 0 2 | shinL 62 0 0 | footL -22 0 -2 | armL -30 0 12 | foreL -70 0 0 | handL -16 0 -12
24: @ 0 -7 0 | hips 0 -8 0 | chest 14 4 0 | torso 12 4 0 | head -18 -6 0 | armR -22 0 -8 | foreR -34 0 0 | handR 4 0 0 | armL -36 0 12 | foreL -68 0 0 | handL -12 0 -12 | thighR 22 0 -2 | shinR 18 0 0 | footR -16 0 2 | thighL -26 0 2 | shinL 10 0 0 | footL 12 0 -2
36: @ 0 -1 0 | hips 0 -3 0 | thighR -16 0 -2 | shinR 62 0 0 | footR -22 0 2 | thighL -8 0 2 | shinL 12 0 0 | footL -4 0 -2 | armL -28 0 12 | foreL -70 0 0 | handL -16 0 -12
]]},{"swipe",24,false,[[
 0: *walk
 9<: @ 0 -6 0 | chest 10 30 0 | torso 8 18 0 | head -18 -20 0 | armR -60 -40 -70 | foreR -60 0 0 | handR 0 0 0 | armL -20 0 12 | foreL -74 0 0 | handL -20 0 -12 | thighR -12 0 -6 | shinR 16 0 0 | thighL 10 0 6 | shinL 18 0 0
14>: @ 0 -10 8 | chest 20 -36 0 | torso 14 -22 0 | head -16 20 0 | armR -80 20 -30 | foreR -14 0 0 | armL -20 0 14 | foreL -74 0 0 | handL -30 0 -12 | thighR -24 0 -6 | shinR 22 0 0 | thighL 14 0 6 | shinL 14 0 0
24: *walk
]]},{"slam",60,false,[[
 0: *walk
26<: @ 0 4 -6 | chest -6 -14 0 | torso -8 -10 0 | head -24 10 0 | armR -160 0 30 | foreR -34 0 0 | handR -14 0 0 | armL -16 0 20 | foreL -76 0 0 | handL 16 0 -20 | thighR -14 0 -8 | shinR 16 0 0 | footR -2 0 8 | thighL 12 0 8 | shinL 14 0 0 | footL -26 0 -8
29: armR -110 0 34
31>: @ 0 -58 16 | chest 47 6 0 | torso 50 4 0 | head -22 -6 0 | armR -68 -23 -36 | foreR -4 0 0 | handR 8 0 0 | armL -10 0 26 | foreL -60 0 0 | handL -80 0 -26 | thighR -52 0 -18 | shinR 118 24 -12 | footR -36 -6 26 | thighL 18 12 24 | shinL 98 0 -12 | footL -62 6 6 | sk0a -36 0 17 | sk1a -17 0 36 | sk2a 17 0 36 | sk3a 36 0 17 | sk4a 36 0 -17 | sk5a 17 0 -36 | sk6a 4 -30 -12 | sk7a -43 0 -24 | sk7b 24 48 48 | sk6b -30 -12 24
40: @ 0 -57 16 | chest 46 6 0 | torso 49 4 0 | head -22 -6 0 | armR -68 -23 -36 | foreR -6 0 0 | handL -78 0 -26 | sk0a -33 0 15 | sk1a -15 0 33 | sk2a 15 0 33 | sk3a 33 0 15 | sk4a 33 0 -15 | sk5a 15 0 -33 | sk6a 4 -30 -12 | sk7a -43 0 -24 | thighR -52 0 -18 | shinR 118 24 -12 | thighL 18 12 24 | shinL 98 0 -12 | sk7b 24 48 48 | sk6b -30 -12 24 | footR -36 -6 26 | footL -62 6 6
50: @ 0 -14 8 | chest 20 0 0 | torso 18 0 0 | armR -30 0 -24 | foreR -20 0 0 | sk6a 0 0 -14 | sk7a -6 0 -8
60: *walk
]]},{"call",54,false,[[
 0: *walk
16<: @ 0 6 -8 | chest -10 0 0 | torso -12 0 0 | head -24 0 0 | armR -80 0 -50 | foreR -70 0 0 | handR 20 0 0 | armL -128 0 -12 | foreL -10 0 0 | handL 68 0 12 | thighR -10 0 -10 | shinR 12 0 0 | footR -2 0 10 | thighL 8 0 10 | shinL 12 0 0 | footL -20 0 -10
26: @ 0 7 -8 | chest -14 4 0 | torso -14 2 0 | head -26 0 0 | armR -90 0 -56 | foreR -60 0 0 | armL -134 0 -12 | foreL -6 0 0 | handL 72 0 12
40: @ 0 4 -6 | chest -6 -4 0 | torso -8 -2 0 | head -22 0 0 | armR -84 0 -52 | foreR -64 0 0 | armL -126 0 -12 | foreL -10 0 0 | handL 64 0 12
54: *walk
]]},{"stagger",45,true,[[
 0: @ 0 -4 -10 | hips -10 0 0 | chest -12 10 6 | torso -10 6 4 | head -10 -16 6 | armR -30 0 -64 | foreR -50 0 0 | handR -10 0 0 | armL -30 0 34 | foreL -60 0 0 | handL -6 0 -34 | thighR -18 0 -8 | shinR 22 0 0 | footR -4 0 8 | thighL 14 0 8 | shinL 20 0 0 | footL -26 0 -8
15: @ 0 -8 -14 | hips -14 0 0 | chest -16 -8 -4 | torso -14 -4 -2 | head -16 14 -4 | armR -20 0 -74 | foreR -40 0 0 | armL -22 0 40 | foreL -54 0 0 | handL -20 0 -40 | thighR -24 0 -8 | shinR 30 0 0 | footR -6 0 8 | thighL 18 0 8 | shinL 24 0 0 | footL -36 0 -8
30: @ 0 -5 -11 | hips -11 0 0 | chest -13 8 5 | torso -11 5 3 | head -12 -12 5 | armR -28 0 -66 | foreR -48 0 0 | armL -28 0 36 | foreL -58 0 0 | handL -10 0 -36
]]},{"die",50,false,[[
 0: *walk
12<: @ 0 -50 8 | chest -14 0 0 | torso -12 0 0 | head -24 0 0 | armR -30 0 -40 | foreR -30 0 0 | armL -40 0 30 | foreL -40 0 0 | handL 40 0 -20 | thighR 0 0 -6 | shinR 90 0 0 | footR -34 0 6 | thighL 0 0 6 | shinL 90 0 0 | footL -34 0 -6 | sk0a -40 0 19 | sk1a -19 0 40 | sk2a 19 0 40 | sk3a 40 0 19 | sk4a 40 0 -19 | sk5a 19 0 -40 | sk6a -19 0 -40 | sk7a -40 0 -19
24: @ 0 -52 10 | hips 12 0 0 | chest 4 0 0 | torso 4 0 0 | head -24 0 0 | armR -14 0 -30 | armL -10 0 30 | foreL -20 0 0 | handL -35 0 -10 | thighR -12 0 -6 | shinR 100 0 0 | footR -34 0 6 | thighL -12 0 6 | shinL 100 0 0 | footL -34 0 -6 | sk0a -42 0 19 | sk1a -19 0 42 | sk2a 19 0 42 | sk3a 42 0 19 | sk4a 42 0 -19 | sk5a 19 0 -42 | sk6a -19 0 -42 | sk7a -42 0 -19 | hat 0 0 0
40>: @ 0 -80 40 | hips 88 0 0 | chest 6 0 0 | torso 4 0 0 | head -10 50 0 | armR -14 0 -24 | foreR -6 0 0 | armL -10 0 34 | foreL -10 0 0 | handL -78 0 -4 | thighR -14 0 -6 | shinR 8 0 0 | footR 30 0 6 | thighL -14 0 6 | shinL 6 0 0 | footL 30 0 -6 | sk0a 22 0 0 | sk0b 18 0 0 | sk1a 28 0 0 | sk1b 24 0 0 | sk2a 36 0 0 | sk2b 30 0 0 | sk3a 36 0 0 | sk3b 30 0 0 | sk4a 36 0 0 | sk4b 30 0 0 | sk5a 36 0 0 | sk5b 30 0 0 | sk6a 28 0 0 | sk6b 24 0 0 | sk7a 22 0 0 | sk7b 18 0 0 | hat -180 0 -60 | lantern 0 30 -60
50: @ 0 -82 42 | hips 90 0 0 | head -8 54 0 | thighR -14 0 -6 | shinR 4 0 0 | thighL -14 0 6 | shinL 4 0 0 | sk0a 22 0 0 | sk0b 18 0 0 | sk1a 28 0 0 | sk1b 24 0 0 | sk2a 36 0 0 | sk2b 30 0 0 | sk3a 36 0 0 | sk3b 30 0 0 | sk4a 36 0 0 | sk4b 30 0 0 | sk5a 36 0 0 | sk5b 30 0 0 | sk6a 28 0 0 | sk6b 24 0 0 | sk7a 22 0 0 | sk7b 18 0 0 | hat -180 0 -60 | lantern 0 30 -60
]]},}W.LANTERN_PATH={idle={step=4,{100,285,80},{100,285,80},{100,284,80},{100,283,80},{101,282,80},{101,281,80},{101,280,80},{101,279,80},{101,279,80},{101,280,80},{101,281,80},{101,282,80},{100,283,80},{100,284,80},{100,285,80},{100,285,80}},walk={step=4,{94,289,108},{92,292,107},{91,298,104},{95,302,99},{94,302,99},{84,301,105},{78,301,109},{80,301,108},{83,300,107},{80,299,110},{81,296,112},{89,292,110},{94,289,109}},swipe={step=4,{90,289,107},{145,315,1},{132,322,-47},{96,295,53},{-9,312,105},{37,289,113},{94,289,109}},slam={step=4,{90,289,107},{69,306,107},{53,321,103},{41,332,98},{34,340,93},{31,346,90},{30,349,89},{48,314,120},{186,137,105},{180,139,96},{171,144,88},{148,191,76},{115,254,55},{95,272,83},{81,284,105},{80,290,109}},call={step=4,{90,289,107},{108,363,106},{141,416,57},{161,431,10},{166,433,-6},{164,434,-24},{161,435,-52},{160,436,-51},{160,436,-14},{158,432,29},{157,428,49},{136,411,85},{99,345,122},{92,294,111},{94,289,107}},stagger={step=4,{22,355,-55},{29,349,-60},{49,339,-68},{72,331,-70},{85,332,-66},{83,349,-63},{68,370,-62},{52,380,-61},{47,373,-61},{39,364,-59},{29,358,-56},{22,354,-55},{21,354,-55}},die={step=4,{90,289,107},{67,291,147},{66,285,168},{64,274,182},{68,233,196},{79,184,182},{77,171,162},{71,163,167},{59,136,182},{44,90,202},{28,26,218},{29,32,217},{29,31,219},{28,29,220}},}
local S={live={},drawn={},reel=nil,bodyId=nil,aura=nil,asked=false,owed=nil,hudAt=-99,fell={}}W.state=S
W.KIND={id=W.ID,name="Lantern Warden",hp=30,speed=0.7,damage=90,radius=70,tall=300,scale=1.0,heavy=true,noOneTouch=true,boss=true,brute=true,reach=W.REACH,stand_off=W.STAND_OFF,light={196,150,74},shade={30,22,10}}W.KIND.hp_scale=function()return HK.porter_hp_scale(lobby())end
local function J()return N.host.frame or 0 end
local function O(aD,phase)aD.phase=phase
aD.state,aD.t=phase==W.WALK and N.CHASE or N.LEAP,0
aD.mark=W.mark_of(phase,aD.broken)end
function W.summon(round,aq)if not OF.gamemodes.room_hand()then return nil end
local players=N.targets()if#players==0 then return nil end
local pick=players[(round%#players)+1]
local c=N.spot_near(pick,round*31+7)if c==nil then
local m=pick.m
c={x=m.pos.x+900,y=m.pos.y,z=m.pos.z}if not OF.hordemaps.clear_between(m.pos.x,m.pos.y+80,m.pos.z,c.x,c.y+80,c.z)then return nil end
end
local U=N.spawn({kind=W.KEY,x=c.x,y=c.y,z=c.z,hp=OF.horde.hp_for(round),speed=OF.horde.speed_for(round,0.5)})if U==nil then return nil end
U.extra=true
U.lanternHp=W.LANTERN_HP
if aq~=nil then
U.hp,U.broken,U.lanternHp=math.min(U.maxHp,aq.hp),aq.broken,aq.lanternHp
end
U.yaw=math.floor(math.atan(pick.m.pos.x-U.x,pick.m.pos.z-U.z)*0x8000/math.pi)%0x10000
U.slamAt=J()+W.SLAM_FIRST
O(U,W.RISE)S.live[U.id]=U
return U
end
local function aw(x,y,z)for id,ax in pairs(S.live)do
if N.host.byId[id]~=ax or ax.state==N.DEAD then
S.live[id]=nil
elseif not ax.broken then
local dx,dz=x-ax.x,z-ax.z
if dx*dx+dz*dz<=W.AURA_REACH*W.AURA_REACH and math.abs(y-ax.y)<400 then return ax end
end
end
return nil
end
W.lit_near=aw
function W.aura_scale(aE)if aE==nil or aE.kind~="walker"or next(S.live)==nil then return 1 end
return aw(aE.x,aE.y,aE.z)~=nil and W.AURA_TAKES or 1
end
table.insert(N.DAMAGE_SCALES,W.aura_scale)
function W.call(ak)
local _,round=OF.horde.state()
local made=0
for i=1,W.CALL_EMBERS do
if#N.host.list>=N.MAX then break end
local a=(ak.yaw or 0)*math.pi/0x8000+(i-0.5)*2*math.pi/W.CALL_EMBERS
local x,z=ak.x+math.sin(a)*W.CALL_RING,ak.z+math.cos(a)*W.CALL_RING
local f=OF.util.optional("find_floor_height",nil,x,ak.y+120,z)if type(f)=="number"and f>-10000 and math.abs(f-ak.y)<120
and OF.hordemaps.clear_between(ak.x,ak.y+60,ak.z,x,f+60,z)then
local e=N.spawn({kind="ember",x=x,y=f,z=z,hp=OF.horde.hp_for(round or 1),speed=OF.horde.speed_for(round or 1,(i%3)/3)})if e~=nil then
e.extra=true
e.yaw=ak.yaw
made=made+1
end
end
end
return made
end
local function aF(al,players)for _,t in ipairs(players)do
local m=t.m
local dx,dz=al.x-m.pos.x,al.z-m.pos.z
local d2=dx*dx+dz*dz
if d2<W.STAND_OFF*W.STAND_OFF and d2>0.01 and math.abs(al.y-m.pos.y)<200 then
local d=math.sqrt(d2)
local nx,nz=m.pos.x+dx/d*W.STAND_OFF,m.pos.z+dz/d*W.STAND_OFF
if OF.hordemaps.clear_between(al.x,al.y+60,al.z,nx,al.y+60,nz)then
al.x,al.z=nx,nz
end
end
end
end
function W.think(G)S.live[G.id]=G
G.extra=true
if G.state==N.DEAD then
S.live[G.id]=nil
if S.owed~=nil then S.owed.done=true end
if not G.dropped then
G.dropped=true
W.fallen(G)end
return
end
G.baseSpeed=G.baseSpeed or G.speed
local phase=G.phase or W.WALK
if G.state==N.LEAP then
G.speed=0
if phase==W.RISE and G.t>=W.RISE_FRAMES then
O(G,W.WALK)elseif phase==W.SLAM and G.t>=W.SLAM_FRAMES then
O(G,W.CALL)elseif phase==W.CALL then
if G.t==W.CALL_AT then W.call(G)end
if G.t>=W.CALL_FRAMES then
G.slamAt=J()+W.SLAM_EVERY-W.SLAM_FRAMES-W.CALL_FRAMES
O(G,W.WALK)end
elseif phase==W.STAGGER and G.t>=W.STAGGER_FRAMES then
O(G,W.WALK)end
G.stuckX,G.stuckZ,G.stuckAt,G.lonelyAt=G.x,G.z,J(),J()G.mark=W.mark_of(G.phase,G.broken)return
end
G.phase=W.WALK
G.speed=G.baseSpeed
local players=N.targets()if G.stuck then
G.unsticks=0
if not N.unstick(G,players)then
G.stuck=nil
G.stuckX,G.stuckZ,G.stuckAt=G.x,G.z,J()end
end
G.far=nil
if G.state==N.CHASE then
aF(G,players)if J()>=(G.slamAt or 0)then
O(G,W.SLAM)return
end
local li=G.target~=nil and OF.util.local_from_global(G.target)or nil
local m=li~=nil and gMarioStates[li]or nil
if m~=nil and m.pos~=nil then
local dx,dz=m.pos.x-G.x,m.pos.z-G.z
if dx*dx+dz*dz<=W.SWIPE_FROM*W.SWIPE_FROM and math.abs(m.pos.y-G.y)<180 then
G.yaw=math.floor(math.atan(dx,dz)*0x8000/math.pi)%0x10000
G.state,G.t,G.after=N.SWIPE,0,N.CHASE
G.atk=((G.atk or 0)+1)%200
end
end
end
G.mark=W.mark_of(W.WALK,G.broken)end
function W.part_damage(ab,aJ,gi,aU,aN,aO)if ab==nil or ab.broken or ab.state==N.DEAD then return nil end
ab.lanternHp=(ab.lanternHp or W.LANTERN_HP)-aJ
if OF.util.asks(OF.horde,"zombie_hit")then OF.horde.zombie_hit(gi,ab,false,aU,aN or 1,aO==true)end
if ab.lanternHp<=0 then
ab.lanternHp,ab.broken=0,true
if ab.pin~=nil then N.unpin(ab,"hurt")end
O(ab,W.STAGGER)end
return"hit"end
function W.fallen(ad)S.fell[#S.fell+1]={x=ad.x,z=ad.z}
local hz=OF.hzworld
if hz~=nil and type(hz.here)=="function"and hz.here()and type(hz.drop_powerup)=="function"then
local a=(ad.yaw or 0)*math.pi/0x8000
hz.drop_powerup("tinker",ad.x+math.sin(a)*90,ad.y,ad.z+math.cos(a)*90)hz.drop_powerup("belts",ad.x-math.sin(a)*60+math.cos(a)*70,ad.y,ad.z-math.cos(a)*60-math.sin(a)*70)return true
end
local ha=OF.hordearms
if ha~=nil and type(ha.give_token)=="function"and ad.killedBy~=nil then ha.give_token(ad.killedBy)end
local az=hz~=nil and hz.POWERUPS~=nil and hz.POWERUPS.belts or nil
if az~=nil and type(az.apply)=="function"then pcall(az.apply,ad.killedBy)end
return true
end
function W.host_frame(round,aV)if not aV then
S.owed=nil
return
end
if S.owed==nil or S.owed.round~=round then
S.owed={round=round,done=false,at=J()+45,carry=nil}end
local o=S.owed
if o.done then return end
local ah=nil
for id,aR in pairs(S.live)do
if N.host.byId[id]==aR then ah=aR else S.live[id]=nil end
end
if ah~=nil then
o.had=true
o.carry={hp=ah.hp,broken=ah.broken,lanternHp=ah.lanternHp}if ah.state==N.DEAD then o.done=true end
return
end
if o.had and o.carry~=nil and o.carry.hp<=0 then
o.done=true
return
end
if J()<o.at then return end
o.at=J()+30
if W.summon(round,o.carry)~=nil then o.had=true end
end
function W.owed_now()
local o=S.owed
return o~=nil and not o.done
end
local ae=GRAPH_RENDER_INVISIBLE or 16
local function R(o)if OF.util~=nil and type(OF.util.owns)=="function"then return OF.util.owns(o)end
return o~=nil and o.activeFlags~=nil and o.activeFlags~=0
end
local function aP()if not S.asked then
S.asked=true
if OF.util.asks(OF.foes,"bake")then S.reel=OF.foes.bake(W.RIG)end
if type(smlua_model_util_get_id)=="function"then
local ok,id=pcall(smlua_model_util_get_id,W.GEO)if ok then S.bodyId=id end
ok,id=pcall(smlua_model_util_get_id,W.AURA_GEO)if ok then S.aura=id end
end
end
return S.bodyId~=nil and S.reel~=nil and S.reel.registered==true
end
local function ag(model,x,y,z)if OF.slots==nil or type(OF.slots.spawn_non_sync)~="function"or model==nil then return nil end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(n)n.oIntangibleTimer=-1
n.oInteractType=0
n.oCollisionDistance=0
end)if o~=nil then OF.util.optional("obj_skip_interpolation",nil,o)end
return o
end
local function hide(o,hidden)if not R(o)then return end
local aG=o.header.gfx.node
local flags=tonumber(aG.flags)or 0
local was=OF.util.has_flag(flags,ae)if hidden and not was then aG.flags=flags+ae
elseif not hidden and was then aG.flags=flags-ae end
end
local function X(x,y,z)
local f=OF.util.optional("find_floor_height",nil,x,y+150,z)if type(f)~="number"or f<-10000 then return y end
return f
end
function W.clip_of(p,aH)
local phase,_=W.read_mark(p.mark)
local st=p.state
if st==N.DEAD then return"die",math.min(50,math.floor(aH*50/50))end
if st==N.LEAP then
local av=math.max(0,aH)if phase==W.SLAM then return"slam",math.min(60,math.floor(av))end
if phase==W.CALL then return"call",math.min(54,math.floor(av))end
if phase==W.STAGGER then return"stagger",math.floor(av)%45 end
return"idle",math.floor(av)%60
end
if st==N.SWIPE then return"swipe",math.min(24,math.floor(aH*24/math.max(1,N.SWIPE_END or 24)))end
if st==N.CHASE or st==N.APPROACH then
local rate=math.max(0.55,math.min(1.6,(p.pace or 6)/6))p.wCycle=((p.wCycle or(p.id*11))+rate)%48
return"walk",math.floor(p.wCycle)end
return"idle",math.floor(aH)%60
end
function W.lantern_local(aW,frame)
local path=W.LANTERN_PATH[aW]or W.LANTERN_PATH.walk
if path==nil or#path==0 then return 70,320,60 end
local step=path.step or 4
local i=math.floor((frame or 0)/step)
local k=((frame or 0)-i*step)/step
local a=path[math.min(#path,i+1)]
local b=path[math.min(#path,i+2)]return a[1]+(b[1]-a[1])*k,a[2]+(b[2]-a[2])*k,a[3]+(b[3]-a[3])*k
end
local function aa(o,id)if id==nil or not R(o)then return end
local src=o.header.gfx.cameraToObject
OF.util.optional("play_sound",nil,id,src or gGlobalSoundSource)end
local function am(aY,x,y,z,level)
local hs=OF.hordeshow
if hs~=nil and type(hs.voice_at)=="function"then hs.voice_at(aY,x,y,z,level or 1.2,true)end
end
local function aA(p,x,y,z)
local m=gMarioStates[0]if m==nil or m.pos==nil or OF.horde.life(0)~="a"then return end
local dx,dz=m.pos.x-x,m.pos.z-z
if dx*dx+dz*dz<=W.SLAM_REACH*W.SLAM_REACH and math.abs(m.pos.y-y)<=W.SLAM_UP then
if OF.util.asks(OF.horde,"swiped")then OF.horde.swiped(W.SLAM_DAMAGE,x,z)end
if(m.action&(ACT_FLAG_AIR or 0x800))==0 then m.vel.y=math.max(m.vel.y or 0,26)end
end
W.slamsTaken=(W.slamsTaken or 0)+1
return p.id
end
local function aI(p,d,o,phase,ao,x,y,z)
local P=OF.foes
local key=(p.markAt or 0)..":"..phase
if d.moment~=key then
d.moment,d.said=key,{}end
local T=d.said
if phase==W.SLAM then
if not T.tell and ao<W.SLAM_TELL then
T.tell=true
if P~=nil then
local f=X(x,y,z)P.mark(x,f,z,W.SLAM_REACH,W.SLAM_TELL+4,3)if P.FX_MODEL~=nil and P.FX_MODEL.fill~=nil then
P.fx(P.FX_FILL,P.FX_MODEL.fill,x,f+4,z,W.SLAM_TELL-math.floor(ao),W.SLAM_REACH/100,3)end
end
am("sees",x,y+250,z,1.3)end
if not T.hit and ao>=W.SLAM_TELL then
T.hit=true
local f=X(x,y,z)if P~=nil then
P.wave(x,f,z,60,34,17,1.6,0)P.wave(x,f,z,20,22,22,0.8,0)end
OF.util.optional("set_camera_shake_from_point",nil,SHAKE_POS_LARGE or 3,x,y,z)aa(o,SOUND_GENERAL_BIG_POUND or SOUND_OBJ_THWOMP)aa(o,SOUND_GENERAL_EXPLOSION6)
OF.util.optional("spawn_mist_particles_variable",nil,12,0,60)if d.judged~=key then
d.judged=key
aA(p,x,y,z)end
end
elseif phase==W.CALL then
if not T.roar and ao>=12 then
T.roar=true
am("scream",x,y+280,z,1.5)end
if not T.rise and ao>=W.CALL_AT and P~=nil then
T.rise=true
local yaw=(d.yaw or 0)*math.pi/0x8000
for i=1,W.CALL_EMBERS do
local a=yaw+(i-0.5)*2*math.pi/W.CALL_EMBERS
local ex,ez=x+math.sin(a)*W.CALL_RING,z+math.cos(a)*W.CALL_RING
P.flame(ex,X(ex,y,ez)+6,ez,28,1.6,1.2,false)end
end
elseif phase==W.STAGGER then
if not T.crack then
T.crack=true
local a_,ly,a0=d.lx or x,d.ly or(y+300),d.lz or z
aa(o,SOUND_GENERAL_BREAK_BOX or SOUND_GENERAL_WALL_EXPLOSION)am("hurt",x,y+260,z,1.5)if P~=nil then
for i=0,5 do
local a=i*math.pi/3
P.flame(a_+math.cos(a)*18,ly-10,a0+math.sin(a)*18,18,0.9,-1.2,false)end
end
end
elseif phase==W.RISE then
if not T.up then
T.up=true
aa(o,SOUND_GENERAL_BIG_POUND or SOUND_OBJ_THWOMP)
OF.util.optional("set_camera_shake_from_point",nil,SHAKE_POS_MEDIUM or 2,x,y,z)am("scream",x,y+200,z,1.5)end
end
end
function W.pose(p,now)if not aP()then return end
local d=S.drawn[p.id]if d==nil then
d={id=p.id}S.drawn[p.id]=d
end
d.seenAt,d.p=now,p
hide(p.o,true)if R(p.o)then p.o.header.gfx.shadowInvisible=true end
local o=d.o
local x,y,z=p.dx or p.x,p.dy or p.y,p.dz or p.z
if not R(o)then
o=ag(S.bodyId,x,y,z)d.o=o
if o==nil then return end
d.anim=nil
end
local off=p.tier==N.OFF
hide(o,off)
local phase,broken=W.read_mark(p.mark)
local aS=(p.t or 0)+(now-(p.at or now))
local ai=now-(p.markAt or now)if p.state~=N.LEAP then ai=aS end
local ay,frame=W.clip_of(p,ai)if p.state==N.DEAD then
d.deadAt=d.deadAt or(now-math.floor(aS))ay,frame="die",math.min(50,now-d.deadAt)end
local yaw=p.dyaw or p.yaw or 0
d.yaw=yaw
local aB=0
if p.state==N.LEAP and phase==W.RISE then
local k=math.min(1,ai/(W.RISE_FRAMES*0.8))aB=-W.RISE_DEPTH*(1-k)*(1-k)if ai<W.RISE_FRAMES*0.8 and(now+p.id)%3==0 then
OF.util.optional("spawn_mist_particles_variable",nil,2,0,40)end
end
local g=o.header.gfx
o.oPosX,o.oPosY,o.oPosZ=x,y+aB,z
g.pos.x,g.pos.y,g.pos.z=x,y+aB,z
o.oFaceAngleYaw,o.oMoveAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw,yaw,0,0
g.angle.x,g.angle.y,g.angle.z=0,yaw,0
g.scale.x,g.scale.y,g.scale.z=1,1,1
o.oAnimState=broken and 1 or 0
local aK=S.reel
local name=OF.foes.anim_name(aK,ay)if d.anim~=name or g.animInfo.curAnim==nil then
if smlua_anim_util_set_animation~=nil then pcall(smlua_anim_util_set_animation,o,name)end
d.anim=name
end
local aL=N.ICE~=nil and N.ICE[p.id]or nil
if not(aL~=nil and now<aL and p.state~=N.DEAD and d.frame~=nil)then
d.frame=OF.foes.frame_of(aK,ay,frame)end
g.animInfo.animFrame,g.animInfo.animAccel=d.frame,0
local lx,a1,lz=W.lantern_local(ay,frame)
local a=yaw*math.pi/0x8000
local s,c=math.sin(a),math.cos(a)d.lx,d.ly,d.lz=x+lx*c+lz*s,y+aB+a1,z-lx*s+lz*c
d.broken,d.clip,d.frameIn=broken,ay,frame
local aj=not broken and p.state~=N.DEAD and not off and S.aura~=nil
and not(p.state==N.LEAP and phase==W.RISE and ai<W.RISE_FRAMES*0.5)if aj and not R(d.ring)then d.ring=ag(S.aura,x,y,z)end
if R(d.ring)then
hide(d.ring,not aj)if aj then
local rg=d.ring.header.gfx
local fy=X(x,y,z)+3
local aQ=1+0.025*math.sin(now*0.09)d.ring.oPosX,d.ring.oPosY,d.ring.oPosZ=x,fy,z
rg.pos.x,rg.pos.y,rg.pos.z=x,fy,z
d.ring.oFaceAngleYaw=(now*24)%0x10000
rg.angle.y=d.ring.oFaceAngleYaw
local k=W.AURA_REACH/100*aQ
rg.scale.x,rg.scale.y,rg.scale.z=k,1,k
d.ring.oAnimState=(math.floor(now/3)+p.id)%2
end
end
if p.state==N.LEAP then aI(p,d,o,phase,ai,x,y,z)end
if p.state==N.DEAD and not d.fellSaid then
d.fellSaid=true
local aX=OF.hordeshow
if aX~=nil and type(aX.announce)=="function"then
aX.announce(OF.lang.t("THE LANTERN WARDEN FALLS"),OF.lang.t("a Tinker's token and Full Belts at his feet"),"target")end
am("death",x,y+200,z,1.5)end
end
function W.part_target(p)
local d=S.drawn[p.id]if d==nil or d.lx==nil or d.broken or p.state==N.DEAD then return nil end
return{id=N.PART_ID+p.id,x=d.lx,y=d.ly-40,z=d.lz,radius=34,tall=64,part="lantern"}end
function W.frame()
local now=ap()for _,p in pairs(N.puppets or{})do
if p.kind==W.ID and not p.legless then W.pose(p,now)end
end
for id,d in pairs(S.drawn)do
if d.seenAt~=now then
local aC=d.deadAt~=nil and now-d.deadAt or nil
if aC~=nil and aC<W.CORPSE_FRAMES+W.SINK_FRAMES and R(d.o)then
local g=d.o.header.gfx
g.animInfo.animFrame=OF.foes.frame_of(S.reel,"die",50)if aC>W.CORPSE_FRAMES then
local k=(aC-W.CORPSE_FRAMES)/W.SINK_FRAMES
g.pos.y=(d.p~=nil and(d.p.dy or d.p.y)or g.pos.y)-160*k*k
end
if R(d.ring)then hide(d.ring,true)end
else
W.forget(id)end
end
end
end
function W.forget(id)
local d=S.drawn[id]if d==nil then return end
if R(d.o)then OF.util.optional("obj_mark_for_deletion",nil,d.o)end
if R(d.ring)then OF.util.optional("obj_mark_for_deletion",nil,d.ring)end
S.drawn[id]=nil
end
W.BAR={w=0.36,h=12,y=0.135}
function W.hud(a2,sw,sh)
local best=nil
for _,d in pairs(S.drawn)do
local p=d.p
if p~=nil and p.state~=N.DEAD and ap()-(d.seenAt or-99)<=1 then best=d end
end
if best==nil then return end
local p=best.p
local w=math.floor(sw*W.BAR.w)
local x,y=math.floor((sw-w)/2),math.floor(sh*W.BAR.y)
local k=math.max(0,math.min(1,(p.hp or 0)/100))
local name=OF.lang.t("THE LANTERN WARDEN")
local tw=OF.util.text_size(name,0.9)
OF.util.text(name,math.floor((sw-tw)/2),y-30,0.9,236,214,170,235)
OF.util.rect(x-3,y-3,w+6,W.BAR.h+6,12,10,8,200)
OF.util.rect(x,y,w,W.BAR.h,46,30,20,220)
OF.util.rect(x,y,math.floor(w*k),W.BAR.h,214,120,38,240)
OF.util.rect(x,y,math.floor(w*k),3,255,206,120,200)
local line=best.broken and OF.lang.t("the lantern is out")or OF.lang.t("his lantern shields the horde - shoot it")
local lw=OF.util.text_size(line,0.6)
OF.util.text(line,math.floor((sw-lw)/2),y+W.BAR.h+6,0.6,best.broken and 170 or 255,best.broken and 170 or 196,best.broken and 170 or 110,220)end
function W.stand_down()for id in pairs(S.drawn)do W.forget(id)end
S.live,S.owed,S.fell={},nil,{}end
W.KIND.think=W.think
W.KIND.draw=function(o)hide(o,true)end
W.KIND.part_target,W.KIND.part_damage=W.part_target,W.part_damage
HK.KINDS[W.KEY]=W.KIND
N.register_kind(W.KEY,W.KIND)
function W.hand_save()
local aM={}for id in pairs(S.live)do aM[#aM+1]=id end
return{live=aM,owed=S.owed,fell=S.fell}end
function W.hand_load(t)S.live,S.owed,S.fell={},t.owed,t.fell or{}for _,id in ipairs(t.live or{})do
local aT=N.host.byId[id]if aT~=nil then S.live[id]=aT end
end
return true
end
OF.horde.plug("warden",{frame=function()W.frame()end,hud=function(aZ,a3,a4)W.hud(aZ,a3,a4)end,stand_down=function()W.stand_down()end,})
function W.ready()return N.KINDS[W.KEY]~=nil and type(W.think)=="function"end
