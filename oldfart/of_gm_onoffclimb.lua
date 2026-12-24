OF=OF or{}
local G="climbing"
OF.PARTY_ARENAS=OF.PARTY_ARENAS or{
"bowser1","bowser2","bowser3","the_plate",
}
local O=OF.PARTY_ARENAS
local R=1350
local aw,aM=900,260
local ai=495
local aP=180
local a3=3
local aN=4.0
local aQ=200
local aO=9
local ah=210
local N=1.75
local az=26*N
local aE=260
local aj=220
local aF={short=16,tall=24,towering=32}
local ak="ofM_OcAt"
local aB="ofM_OcBit"
local aG={"ofM_OcAt","ofM_OcBit"}
local aC=1
local built={}
local U=nil
local J=false
local X=false
local best=0
local done=false
OF.gamemodes.hook("onoffclimb",HOOK_ON_LEVEL_INIT,function()
built,U={},nil
end)
local function ap(aY)
return aF[aY or"tall"]or aF.tall
end
local function aq(players)
return(players or 0)>=aO and 2 or 1
end
local function al(aW,wide)
local out=(wide or 1)>1 and ah or 0
return math.floor(math.max(aw,math.min(R,(aW or R)-aM-out-120)))
end
local function field()
local at=gGlobalSyncTable[ak]
if type(at)~="string"then return nil end
local key,_,_,n,w,x,y,z,a4=string.match(at,
"^(%S+) (%-?%d+) (%-?%d+) (%d+) (%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%d+)$")
if key==nil then return nil end
local steps=tonumber(n)or aF.tall
return{x=tonumber(x),y=tonumber(y),z=tonumber(z),n=steps,rise=aP,
w=tonumber(w)or 1,key=at,rad=tonumber(a4)or R}
end
local function ao(aH)
local at=gGlobalSyncTable[ak]
local np=gNetworkPlayers[aH or 0]
if type(at)~="string"or np==nil then return false end
local _,level,area=string.match(at,"^(%S+) (%-?%d+) (%-?%d+)")
return level~=nil and np.currLevelNum==tonumber(level)
and np.currAreaIndex==tonumber(area)
end
local function T(f,i)
local aT=f.rad or R
local a=i*ai/aT
local x,z=f.x+math.sin(a)*aT,f.z+math.cos(a)*aT
local top=f.y+i*(f.rise or aP)
local kind
if(i-1)%(a3+1)==0 then
kind="landing"
else
kind="block"
end
return{x=x,z=z,top=top,kind=kind,a=a}
end
local function ad(f)
local s=T(f,f.n)
return{x=s.x,y=s.top+120,z=s.z}
end
function OF.gm_onoffclimb_star()
local f=field()
return f~=nil and ad(f)or nil
end
local function am(f,x,y,z)
local ax=0
for i=1,f.n do
local s=T(f,i)
local dx,dz=x-s.x,z-s.z
local aS=aE*(s.kind=="landing"and N or 1)
if dx*dx+dz*dz<aS*aS*f.w and math.abs(y-s.top)<60 then
ax=i
end
end
return ax
end
local function ag(kind,model,x,y,z,params,scale)
local bhv=kind=="landing"and OF.spawner.STAGE or OF.spawner.ONOFF
if bhv==nil or model==nil then return nil end
local o=OF.slots.spawn_non_sync(bhv,model,x,y,z,
function(aX)
aX.oBehParams=params
aX.oBehParams2ndByte=(params>>16)&0xFF
end)
if o~=nil then
OF.util.optional("obj_scale",nil,o,scale or 1)
if o.header~=nil and o.header.gfx~=nil then o.header.gfx.shadowInvisible=true end
end
return o
end
local function P()
for _,o in ipairs(built)do
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
built,U={},nil
end
local function build(f)
if U==f.key then return#built end
P()
local S=OF.spawner
for i=1,f.n do
local s=T(f,i)
local aZ,a_=math.sin(s.a)*ah,math.cos(s.a)*ah
if s.kind=="landing"then
built[#built+1]=ag("landing",E_MODEL_CHECKERBOARD_PLATFORM,
s.x,s.top-az,s.z,0,N)
else
local params=aC*16777216+S.ONOFF_RED*65536
for k=1,f.w do
local out=k-1
built[#built+1]=ag(s.kind,E_MODEL_EXCLAMATION_BOX,
s.x+aZ*out,s.top-aQ,s.z+a_*out,params,aN)
end
end
end
U=f.key
return#built
end
local mode={
key="onoffclimb",
contract={
syncKeys={"ofM_OcAt","ofM_OcBit"},
late="play",
death="fake",
leaves=function(_,_)
end,
endStats={"Score","Place"},
controls={},
rules="Jump up the spiral of blocks to the star. The first one there wins at once; the rest are ranked by how high they got.",
},
name="Spiral to the Star",
blurb="a spiral of blocks up to a star - first to the top",
how="A spiral of blocks climbs to a star.\n"
.."Jump from block to block; a landing every few steps.\n"
.."A fall is a walk back from wherever you land.\n"
.."First to the star wins; at the clock, the highest.",
aims={[G]="Climb to the star - jump from block to block."},
minPlayers=2,
maps=O,
room={rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=180,
music=SEQ_LEVEL_SNOW,
teams=false,
studio={tint={220,190,200}},
options={
{key="height",name="Climb height",
help="how many steps to the star - the clock grows with it",
choices={
{key="tall",name="twenty-four steps",help="six runs, six landings - 3:00"},
{key="short",name="sixteen steps",help="a quick one - 2:00"},
{key="towering",name="thirty-two steps",help="a long way to fall - 4:00"},
}},
},
}
mode.step_at=T
mode.star_at=ad
mode.step_under=am
mode.steps_for=ap
mode.width_for=aq
mode.build=build
mode.field=field
mode.PLACE_ORDER=O
mode.fit_radius=al
mode.CHANNEL=aC
mode.SIZE={radius=R,along=ai,rise=aP,landing=N}
mode.CLOCKS={short=120,tall=180,towering=240}
function mode.clock_for(a0)
return mode.CLOCKS[a0 or"tall"]or mode.CLOCKS.tall
end
function mode.setup(players,aD)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
if aD==nil or tonumber(aD.limit)==nil then
OF.gamemodes.set_round_clock(mode.clock_for(OF.gamemodes.option_now("height")))
end
end
local function aI()
if not OF.util.asks(OF.arena,"find")then return nil end
local a1=gNetworkPlayers[0]
if a1==nil then return nil end
for _,ay in ipairs(O)do
local place=OF.arena.find(ay)
if place~=nil and place.level~=nil and place.level==a1.currLevelNum
and(place.area or 1)==(a1.currAreaIndex or 1)then
return ay
end
end
return nil
end
function mode.pin()
local key=aI()
if key==nil then
J=true
return
end
local at=OF.util.asks(OF.mgkit,"arena_measure")and OF.mgkit.arena_measure()or nil
if at==nil or at.reach<=0 then
J=true
return
end
J=false
local a5=gNetworkPlayers[0]
local players=#OF.gamemodes.with_role(G)
local wide=aq(players)
OF.util.publish(ak,string.format("%s %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",key,a5.currLevelNum,
a5.currAreaIndex,ap(OF.gamemodes.option_now("height")),wide,at.x,at.y,at.z,
al(at.reach,wide)))
OF.util.publish(aB,0)
end
mode.leadPin={
keys=function()return{ak,aB}end,
facts=function()
local a2={noroom=J and 1 or nil}
J=false
return a2
end,
take=function(f)J=f.noroom~=nil end,
}
function mode.start_spot(f,aA)
local first=T(f,1)
local gi=aA or 0
local a=first.a-0.12-(gi%8)*0.07
local aU=math.max(200,(f.rad or R)-600-math.floor(gi/8)*160)
return f.x+math.sin(a)*aU,f.z+math.cos(a)*aU,first
end
function mode.death_place()
local f=field()
local a6=gNetworkPlayers[0]
if f==nil or a6==nil then return nil end
local x,z,first=mode.start_spot(f,a6.globalIndex)
local yaw=math.atan(first.x-x,first.z-z)
return{x=x,y=f.y+10,z=z,faceYaw=math.floor(yaw/math.pi*32768)%65536}
end
local function aR(f)
if X then return end
local a7=gNetworkPlayers[0]
if a7==nil then return end
X=true
local x,z,first=mode.start_spot(f,a7.globalIndex)
local yaw=math.atan(first.x-x,first.z-z)
OF.net.snap_to(x,f.y+10,z,math.floor(yaw/math.pi*32768)%65536)
OF.util.camera_behind_soon()
end
function mode.rejoin_fresh()
X,best,done=false,0,false
end
function mode.on_start()
X,best,done=false,0,false
end
function mode.late_join(aJ)
OF.gamemodes.set_role(aJ,G)
return G
end
function mode.scenery()
local f=field()
if OF.gamemodes.state()==OF.gamemodes.OFF or f==nil
or not ao(0)or not OF.util.round_screen()then
P()
return
end
build(f)
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then aR(f)end
OF.gamemodes.show_token("ocstar",E_MODEL_STAR,ad(f),0x800)
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=G or done then return end
local f=field()
local m=gMarioStates[0]
if f==nil or m==nil or m.pos==nil or not ao(0)then return end
local star=ad(f)
if(m.pos.x-star.x)^2+(m.pos.z-star.z)^2+(m.pos.y+80-star.y)^2
<aj*aj then
done=true
best=f.n
OF.util.publish_row(0,"ofScore",f.n+1)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
OF.gamemodes.cue("good")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("TOP"),nil,{quiet=true})
end
return
end
local on=am(f,m.pos.x,m.pos.y,m.pos.z)
if on>best then
best=on
OF.util.publish_row(0,"ofScore",best)
end
end
local function aa(aK)
local row=gPlayerSyncTable[aK]
return math.floor((row~=nil and tonumber(row.ofScore))or 0)
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if J then
OF.gamemodes.abandon("Spiral to the Star is played in a round arena.")
return
end
local f=field()
if f==nil then return end
local first,ae,av=nil,nil,nil
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if aa(entry.localIndex)>f.n then
local row=gPlayerSyncTable[entry.localIndex]
local at=tonumber(row~=nil and row.ofGmTime)or 0
local aV=OF.gamemodes.tie_draw(entry.np~=nil and entry.np.globalIndex or entry.localIndex,7)
if first==nil or at<ae or(at==ae and aV<av)then
first,ae,av=entry,at,aV
end
end
end
if first~=nil and OF.gamemodes.since_start()<ae+OF.gamemodes.CONTEST_REWIND then first=nil end
if first~=nil and first.np~=nil then
OF.gamemodes.finish("@ won - first to the star.",first.np.name,first.np.name)
end
end
function mode.still_winnable()
return#OF.gamemodes.with_role(G)>=1
end
function mode.terms()
return OF.lang.t("first to the star at the top")
end
function mode.on_timeout()
local ab,names=OF.gamemodes.best_of(OF.gamemodes.with_role(G),
function(entry)return aa(entry.localIndex)end)
if ab==nil or ab<=0 then
OF.gamemodes.finish("Nobody got off the floor.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill("Time - a draw at step @.",tostring(ab)))
else
OF.gamemodes.finish("@ won - the highest climb.",names[1],names[1])
end
end
function mode.hud()
local f=field()
if f==nil then return end
if not ao(0)then
OF.gamemodes.away_banner("The climb is somewhere else")
return
end
if OF.gamemodes.role(0)==G and OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("step",OF.lang.fill("Step @/@",tostring(math.min(best,f.n)),
tostring(f.n)),{prio=20,tone="cold"})
end
local aL=OF.gamemodes.score_board(G,aa,
function(score)return score>f.n and OF.lang.t("top")or tostring(score)end)
if OF.util.asks(OF.gamemodes,"board_cap")then
aL=OF.gamemodes.board_cap(aL,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(djui_hud_get_screen_width()*0.03,
djui_hud_get_screen_height()*0.24,OF.lang.t("Steps"),aL,
{width=180,column=120})
end
function mode.cleanup()
P()
if OF.util.is_host()then
for _,key in ipairs(aG)do OF.util.publish(key,nil)end
end
J,X,best,done=false,false,0,false
return true
end
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
