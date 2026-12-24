OF=OF or{}
OF.PARTY_ARENAS=OF.PARTY_ARENAS or{
"bowser1","bowser2","bowser3","the_plate",
}
local T="up"
local O="out"
local N="across"
local a8="ofM_GlassAt"
local aA="ofM_GlassLevel"
local aP="ofM_GlassArea"
local aB="ofM_GlassState"
local aL="ofGlassRow"
local aQ="ofGlassFell"
local G={xLo=-255,xHi=256,zLo=-153,zHi=154,top=26}
local bp="of_glass_pane_geo"
local aj=360
local aR=360
local bq=160
local a2=240
local aa=600
local a9=2*aR+bq
local b4=900
local bS=400
local bT=400
local aq=30
local bx=12
local b9=20000
local bH={eighteen=18,twelve=12,eight=8,twentyfour=24}
local az="auto"
local bl=4
local aU=18
local function ag(players)
local n=math.floor(tonumber(players)or 2)
return math.max(bl,math.min(aU,n+2))
end
OF.gm_glassbridge_rows_for=ag
local function al(key,players)
if key==nil or key=="auto"then return ag(players)end
return bH[key]or ag(players)
end
local bz=90
local aZ=10
local bA=300
local aC=200
local J=nil
local ah=nil
local X={}
local aD=0
local aM=nil
local ae=0
OF.gamemodes.hook("glassbridge",HOOK_ON_LEVEL_INIT,function()
J=nil
ah=nil
end)
local out=false
local aS=nil
local frame=0
local P=false
local ai=0
local ab={}
local am=false
local aE=nil
local function bB()
return al(OF.gamemodes.option_now("rows")or az,
#OF.gamemodes.still_here())
end
local function b2()
return OF.gamemodes.option_is("hint","shimmer")
end
local mode={
key="glassbridge",
contract={
syncKeys={"ofM_GlassArea","ofM_GlassAt","ofM_GlassLevel","ofM_GlassState"},
late="watch",
death="engine",
leaves=function(_,_)
end,
endStats={"Time"},
controls={},
rules="Cross the glass bridge - one pane of every row holds, the other shatters. Be on the far end when the clock runs out.",
},
resultsBy="survival",
name="Glass Bridge",
blurb="two panes to a row, one holds - get across before the clock",
how="A bridge of glass, two panes to every row.\n"
.."One pane holds. The other shatters and drops you.\n"
.."A broken pane stays broken - watch who goes first.\n"
.."Fall and you are out. Nobody can push anybody.\n"
.."Be on the far end when the clock runs out.",
minPlayers=2,
pinsOnPlayers=false,
maps=OF.PARTY_ARENAS,
saysOut=true,
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=240,
target={name="time to cross",asks="Time to cross",
clock=true,
help="auto: a minute plus ten seconds a row, 1:30 to 5:00",
default=240,min=60,max=600,step=30},
out_cause=function()return aS end,
teams=false,
music=SEQ_LEVEL_SPOOKY,
lensRole=O,
aims={
[T]="Pick a pane, one row at a time, and reach the far end.",
[O]="You fell - watch the rest cross.",
[N]="You are across - watch the rest.",
},
options={
{key="rows",name="Bridge length",
help="how many rows of two panes lie between the ends",
choices={
{key="auto",name="for the lobby",
help="four rows for two players, and one more for each player"},
{key="eighteen",name="eighteen rows",
help="the bridge from the show"},
{key="twelve",name="twelve rows",
help="a shorter crossing for a smaller lobby"},
{key="eight",name="eight rows",
help="a quick one, over in a couple of minutes"},
{key="twentyfour",name="twenty-four rows",
help="for a full lobby with a long clock"},
}},
{key="hint",name="Hint",
help="whether the pane that holds ever gives itself away",
choices={
{key="off",name="off",
help="the two panes of a row look exactly alike"},
{key="shimmer",name="shimmer",
help="the pane that holds glints now and then"},
}},
},
}
local function ax(bI)
local np=gNetworkPlayers[bI or 0]
if np==nil then return false end
if gGlobalSyncTable[aA]~=np.currLevelNum then return false end
if gGlobalSyncTable[aP]~=np.currAreaIndex then return false end
return true
end
local ao=aj/(G.xHi-G.xLo)
local ap=aR/(G.zHi-G.zLo)
local a3=aa/(G.xHi-G.xLo)
local a4=a9/(G.zHi-G.zLo)
local function aw(rows)
return 2*aa+rows*aj+(rows+1)*a2
end
local ay,aV=nil,nil
local function R()
local a_=gGlobalSyncTable[a8]
if type(a_)~="string"then return nil end
if a_==aV then return ay end
aV,ay=a_,nil
local x,y,z,top,rows,seed=string.match(a_,
"^(%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%d+) (%d+)$")
if x==nil then return nil end
rows=tonumber(rows)
if rows<1 or rows>40 then return nil end
x,z,top=tonumber(x),tonumber(z),tonumber(top)
local br=x-aw(rows)*0.5+aa*0.5
ay={x=x,y=tonumber(y),z=z,top=top,rows=rows,
seed=tonumber(seed),startX=br,
firstRow=br+aa*0.5+a2,
endX=br+aw(rows)-aa,
packed=a_}
return ay
end
OF.gm_glassbridge_published=R
local function bridge()
if not ax(0)then return nil end
return R()
end
local function bn(at,row)
if row<=0 then return at.startX end
if row>at.rows then return at.endX end
return at.firstRow+aj*0.5+(row-1)*(aj+a2)
end
local function aN(at,side)
local off=aR*0.5+bq*0.5
if side==1 then return at.z-off end
return at.z+off
end
local function b5(seed)
return(seed*1103515245+12345)%2147483648
end
local bs,bi=nil,{}
local function aF(seed,row)
if seed~=bs then
bs,bi=seed,{}
local value=(seed or 1)%2147483648
for r=1,64 do
value=b5(b5(value))
bi[r]=(math.floor(value/1073741824)%2)+1
end
end
return bi[row]or((row%2)+1)
end
local function av(seed,row)
return 3-aF(seed,row)
end
OF.gm_glassbridge_safe_side=aF
local a0,a1,aW=nil,false,nil
local function aG(rows)
local ba=gGlobalSyncTable[aB]
if a0~=nil and ba==a1 and rows==aW then return a0 end
local a5={known=0,broken={}}
a0,a1,aW=a5,ba,rows
if type(ba)~="string"then return a5 end
local bY,bits=string.match(ba,"^(%d+) ([01]*)$")
if bY==nil then return a5 end
a5.known=tonumber(bY)
for row=1,math.min(#bits,rows or#bits)do
if bits:sub(row,row)=="1"then a5.broken[row]=true end
end
return a5
end
local function bN(bZ,row)
return row<=bZ.known or bZ.broken[row]==true
end
local function bO()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(T))do
if OF.util.can_play(entry.localIndex)
and ax(entry.localIndex)then
table.insert(list,entry)
end
end
return list
end
local function aK(at,x,z)
local function inside(cx,cz,sx,sz)
return x>=cx+G.xLo*sx and x<=cx+G.xHi*sx
and z>=cz+G.zLo*sz and z<=cz+G.zHi*sz
end
if inside(at.startX,at.z,a3,a4)then return 0,nil end
if inside(at.endX,at.z,a3,a4)then return at.rows+1,nil end
local row=math.floor((x-at.firstRow)/(aj+a2))+1
if row<1 or row>at.rows then return nil end
for side=1,2 do
if inside(bn(at,row),aN(at,side),ao,ap)then
return row,side
end
end
return nil
end
OF.gm_glassbridge_standing_on=aK
local function bb()
if am then return aE end
am=true
if not OF.util.optional("mod_file_exists",false,
"actors/"..bp..".bin")then return nil end
local id=OF.util.optional("smlua_model_util_get_id",nil,bp)
if type(id)~="number"or id==E_MODEL_ERROR_MODEL then return nil end
aE=id
return aE
end
function OF.gm_glassbridge_forget_model()
am,aE=false,nil
end
local function aT(model,x,y,z,cr,cs)
return OF.slots.spawn_non_sync(
id_bhvStaticCheckeredPlatform,model,x,y,z,function(o)
o.oCollisionDistance=b9
OF.util.optional("obj_scale_xyz",nil,o,cr,1,cs)
end,true)
end
local function aH()
if J~=nil then
for key,object in pairs(J)do
if OF.util.owns(object)then
OF.util.optional("obj_mark_for_deletion",nil,object)
end
J[key]=nil
end
end
J=nil
ah=nil
end
local function bt(row,side)return row*2+side end
local function build(at)
J={}
ah=at.packed
local y=at.top-G.top
local deck=E_MODEL_CHECKERBOARD_PLATFORM
J.start=aT(deck,at.startX,y,at.z,a3,a4)
J.finish=aT(deck,at.endX,y,at.z,a3,a4)
local ca=bb()or E_MODEL_CHECKERBOARD_PLATFORM
for row=1,at.rows do
for side=1,2 do
if not(X[row]and side==av(at.seed,row))then
J[bt(row,side)]=aT(ca,bn(at,row),
y,aN(at,side),ao,ap)
end
end
end
end
local function bE(at,row)
if X[row]then return end
X[row]=true
if J==nil then return end
local key=bt(row,av(at.seed,row))
local bj=J[key]
if OF.util.owns(bj)then
local bP=0
if OF.util.asks(OF.terrain,"shatter_glass")and aD<3 then
aD=aD+1
local ok,n=pcall(OF.terrain.shatter_glass,bj.oPosX,bj.oPosY+G.top,bj.oPosZ,
(G.xHi-G.xLo)*ao,(G.zHi-G.zLo)*ap,bb())
bP=ok and n or 0
end
if bP==0 then
OF.gamemodes.round_sound_throttled("glass",3,
SOUND_GENERAL_WALL_EXPLOSION,bj)
end
OF.util.optional("obj_mark_for_deletion",nil,bj)
end
J[key]=nil
end
function mode.scenery()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
if OF.gamemodes.sceneryGone and ah~=nil then aH()end
return
end
frame=frame+1
aD=0
local at=bridge()
if at==nil or not OF.util.round_screen()then
if ah~=nil then aH()end
return
end
if ah~=at.packed then
if ah~=nil then X={}end
aH()
build(at)
end
local cb=aG(at.rows)
for row=1,at.rows do
if cb.broken[row]and not X[row]then bE(at,row)end
end
end
local function bC(role)return OF.gamemodes.role(0)==role end
local function bD(at)
if aM==at.packed then return end
aM=at.packed
if not bC(T)then return end
ae=0
OF.util.publish_row(0,aL,0)
if not OF.util.asks(OF.net,"snap_to")then return end
local cp=gNetworkPlayers[0]
if cp==nil then return end
local b6=cp.globalIndex%MAX_PLAYERS
local across=((b6%4)-1.5)*(a9/5)
local cc=(math.floor(b6/4)-1.5)*(aa/5)
OF.net.snap_to(at.startX+cc,at.top+60,at.z+across,0x4000)
OF.util.camera_behind_soon()
end
local function bU(at)
if not OF.util.asks(OF.net,"snap_to")then return end
if ae<=0 then
OF.net.snap_to(at.startX,at.top+60,at.z,0x4000)
else
OF.net.snap_to(bn(at,ae),at.top+60,
aN(at,aF(at.seed,ae)),0x4000)
end
OF.util.camera_behind_soon()
end
local function a7(at)
if not OF.util.asks(OF.net,"snap_to")then return end
local cq=gNetworkPlayers[0]
local bJ=0
if cq~=nil then bJ=(cq.globalIndex%MAX_PLAYERS)/MAX_PLAYERS*2*math.pi end
local x=at.x+math.cos(bJ)*aC
local z=at.z+math.sin(bJ)*aC
local yaw=math.floor(math.atan(at.x-x,at.z-z)*32768/math.pi)%65536
OF.net.snap_to(x,at.y+60,z,yaw)
OF.util.camera_behind_soon()
end
local function bQ(at,cd)
if out or not bC(T)then return end
out=true
OF.gamemodes.set_role(0,O)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
a7(at)
aS=cd and OF.lang.t("The glass broke")or OF.lang.t("Off the bridge")
end
local function b7(at)
OF.gamemodes.set_role(0,N)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
OF.gamemodes.cue("good",nil,"gbacross")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("ACROSS"),nil,{quiet=true})
end
end
local ad=nil
local bd,aI=false,false
local ak=false
function OF.gm_glassbridge_latch(m)
if m==nil or m.playerIndex~=0 or m.pos==nil then return false end
if not OF.gamemodes.is_running()or OF.gamemodes.current()~=mode then return false end
if not bC(T)then return false end
local at=bridge()
if at==nil then return false end
local b8=m.pos.y-(tonumber(m.floorHeight)or-100000)
if b8<-4 or b8>8 then return false end
if math.abs((tonumber(m.floorHeight)or 0)-at.top)>aq then return false end
local row,side=aK(at,m.pos.x,m.pos.z)
if row==nil or row<1 or row>at.rows or side==nil then return false end
if ad~=nil and ad.side==av(at.seed,ad.row)then return true end
ad={row=row,side=side}
return true
end
OF.gamemodes.hook("glassbridge",HOOK_ON_SET_MARIO_ACTION,function(m)
OF.gm_glassbridge_latch(m)
end)
function OF.gm_glassbridge_latched()
return ad
end
function mode.update()
local at=bridge()
if at==nil then
aM=nil
return
end
bD(at)
local m=gMarioStates[0]
if m==nil or m.pos==nil or bC(O)then return end
if m.pos.y<at.top-bT then
if bC(N)then
if not ak then
ak=true
a7(at)
end
return
end
bQ(at,X[ae+1]==true)
return
end
ak=false
if not bC(T)then return end
local U=ad
ad=nil
local b_=OF.util.has_flag(m.action,ACT_FLAG_AIR)
local bV=m.pos.y-at.top
if bd then
local floor=tonumber(m.floorHeight)or-100000
local bu=math.abs(floor-at.top)<=aq and math.abs(m.pos.y-floor)<=8
if b_ and not bu then
aI=true
elseif aI and((not b_ and bu)or U~=nil)then
bQ(at,true)
return
end
end
local bW=(not b_ and math.abs(bV)<=aq)
or(b_ and bV>=-aq and bV<=bx)
local row,side=nil,nil
if bW then row,side=aK(at,m.pos.x,m.pos.z)end
if U~=nil and U.row<=ae+1
and U.side==av(at.seed,U.row)then
row,side=U.row,U.side
elseif(row==nil or row==0)and U~=nil then
row,side=U.row,U.side
end
if row==nil or row==0 then return end
if row>ae+1 then
bU(at)
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("ONE ROW AT A TIME"),nil,{tone="bad",quiet=true})
end
return
end
if row==at.rows+1 then
b7(at)
return
end
if side==av(at.seed,row)then
OF.util.publish_row(0,aQ,row)
bE(at,row)
bd=true
return
end
if row>ae then
ae=row
OF.util.publish_row(0,aL,row)
OF.gamemodes.cue("good",nil,"gbrow")
end
end
local function aX(rows)
local bits={}
for row=1,rows do bits[row]=ab[row]and"1"or"0"end
OF.util.publish(aB,string.format("%.0f",ai).." "
..table.concat(bits))
end
mode.target.auto=function(n)
local rows=al(OF.gamemodes.option_now("rows")or az,n)
local most=rows>aU and 300 or 240
return OF.util.clamp(60+10*rows,90,most)
end
function mode.setup(players,a6)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,T)
end
if OF.util.asks(OF.util,"seed_random")then OF.util.seed_random()end
if a6==nil or tonumber(a6.limit)==nil then
OF.gamemodes.set_round_clock(OF.util.clamp(
OF.gamemodes.auto_target(mode,players,{target=(a6~=nil
and a6.target)or OF.gamemodes.target_for(mode.key)}),
mode.target.min,mode.target.max))
end
end
local function aY(x,z,b0,rows)
local from=b0+b4
local bk=b0
local half=aw(rows)*0.5
local ce={z,aN({z=z},1),aN({z=z},2)}
local bo=-half
while bo<=half do
for _,cm in ipairs(ce)do
local here=OF.util.optional("find_floor_height",nil,x+bo,from,cm)
if type(here)=="number"and here>gLevelValues.floorLowerLimit
and here>bk then
bk=here
end
end
bo=bo+bA
end
return bk
end
function mode.pin()
local cn=gNetworkPlayers[0]
local m=gMarioStates[0]
if cn==nil or m==nil or m.pos==nil then return end
local bK,bL,count,aO=0,0,0,nil
for _,entry in ipairs(OF.gamemodes.landed(OF.gamemodes.participants()))do
local other=gMarioStates[entry.localIndex]
if other~=nil and other.pos~=nil then
bK=bK+other.pos.x
bL=bL+other.pos.z
count=count+1
if aO==nil or other.pos.y<aO then aO=other.pos.y end
end
end
if count==0 then bK,bL,count,aO=m.pos.x,m.pos.z,1,m.pos.y end
local x=math.floor(bK/count+0.5)
local z=math.floor(bL/count+0.5)
local aJ=OF.util.optional("find_floor_height",nil,x,aO or m.pos.y,z)
if type(aJ)~="number"or aJ<=gLevelValues.floorLowerLimit then
aJ=aO or m.pos.y
end
aJ=math.floor(aJ+0.5)
local rows=bB()
local b3=math.floor(aY(x,z,aJ,rows)+0.5)
local top=b3+b4
local b1=OF.util.optional("find_ceil_height",nil,x,aJ+100,z)
if type(b1)=="number"and b1<top+bS then
P=true
return
end
OF.util.publish(aA,cn.currLevelNum)
OF.util.publish(aP,cn.currAreaIndex)
ai,ab=0,{}
aX(rows)
OF.util.publish(a8,string.format("%.0f %.0f %.0f %.0f %.0f %.0f",
x,aJ,z,top,rows,OF.util.random_int(1,1073741823)))
end
mode.leadPin={
keys={aA,aP,a8,aB},
facts=function()
local co={noroom=P and 1 or nil}
P=false
return co
end,
take=function(cf)
P=cf.noroom~=nil
ai,ab=0,{}
end,
}
function mode.on_start()
X={}
aM=nil
ae=0
out=false
frame=0
aS=nil
ad,bd,aI,ak=nil,false,false,false
OF.util.publish_row(0,aL,0)
OF.util.publish_row(0,aQ,0)
end
function mode.late_join(cg)
return O
end
function mode.terms()
local at=OF.gamemodes.state()~=OF.gamemodes.OFF and R()or nil
local rows=at~=nil and at.rows or al(
OF.gamemodes.option_showing(mode.key,"rows")or az,
#OF.gamemodes.still_here())
return OF.lang.fill("across in time - @ rows, everybody at once",tostring(rows))
end
function mode.standing(bf)
local role=OF.gamemodes.role(bf)
if role==O then return"OUT"end
if role==N then return"SAFE"end
if not OF.util.can_play(bf)then return"AWAY"end
return"IN"
end
local function bX(list)
local names={}
for _,entry in ipairs(list)do
if entry.np~=nil and entry.np.name~=nil then table.insert(names,entry.np.name)end
end
return names
end
local function bF(bR)
local across=OF.gamemodes.with_role(N)
if#across==0 then
OF.gamemodes.finish(bR.."Nobody made it across.")
return
end
local names=bX(across)
OF.gamemodes.finish(bR.."Across: @",{names=names},tostring(#names))
end
local function ch(at)
local changed=false
for _,entry in ipairs(OF.gamemodes.participants())do
local row=gPlayerSyncTable[entry.localIndex]
if row~=nil then
local stood=tonumber(row[aL])or 0
if stood>ai and stood<=at.rows then
ai=stood
changed=true
end
local bM=tonumber(row[aQ])or 0
if bM>=1 and bM<=at.rows and not ab[bM]then
ab[bM]=true
changed=true
end
end
end
if changed then aX(at.rows)end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if P then
P=false
OF.gamemodes.abandon("There is not enough air over this floor for a bridge.")
return
end
local at=R()
if at==nil then return end
ch(at)
if#bO()==0 then
if#OF.gamemodes.with_role(T)>0
and#OF.gamemodes.with_role(N)==0 then
OF.gamemodes.abandon(OF.gamemodes.NO_CONTEST)
else
bF("")
end
return
end
end
function mode.on_timeout()
for _,entry in ipairs(OF.gamemodes.with_role(T))do
OF.gamemodes.set_role(entry.localIndex,O)
end
bF("Time - ")
end
function mode.cleanup()
aH()
X={}
OF.util.publish_row(0,aL,0)
OF.util.publish_row(0,aQ,0)
if(bC(O)or bC(N))and OF.gamemodes.state()~=OF.gamemodes.OFF then
OF.gamemodes.set_role(0,T)
end
if OF.util.is_host()then
OF.util.publish(a8,nil)
OF.util.publish(aA,nil)
OF.util.publish(aP,nil)
OF.util.publish(aB,nil)
end
P=false
ai,ab=0,{}
aM=nil
ae=0
out=false
ad,bd,aI,ak=nil,false,false,false
end
local bw={
{x=G.xLo*ao,z=G.zLo*ap},
{x=G.xHi*ao,z=G.zLo*ap},
{x=G.xHi*ao,z=G.zHi*ap},
{x=G.xLo*ao,z=G.zHi*ap},
}
local bg={x=0,y=0,z=0}
local function bG(at,row,side,size,r,g,b,ci)
bg.x,bg.y,bg.z=bn(at,row),at.top+2,aN(at,side)
return OF.util.world_outline(bg,bw,size,r,g,b,ci)
end
local function bh(at,cj)
for row=1,at.rows do
local good=aF(at.seed,row)
if bN(cj,row)then
bG(at,row,good,2,200,255,210,150)
elseif b2()then
local beat=(frame+row*37)%bz
if beat<aZ then
local ck=math.floor(90*math.sin(math.pi*beat/aZ))
bG(at,row,good,3,235,250,255,ck)
end
end
end
end
OF.gm_glassbridge_draw_glass=bh
function mode.hud()
local at=bridge()
if at==nil then
OF.gamemodes.away_banner("The bridge is somewhere else")
return
end
local cl=aG(at.rows)
bh(at,cl)
if bC(O)then
OF.gamemodes.out_banner()
return
end
if not OF.util.asks(OF.hud,"state_line")then return end
if bC(N)then
OF.hud.state_line("across",OF.lang.t("Across"),{prio=50,tone="good"})
return
end
OF.hud.state_line("row",OF.lang.fill("Row @/@",tostring(math.min(ae+1,at.rows)),tostring(at.rows)),
{prio=20,tone="cold"})
end
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
