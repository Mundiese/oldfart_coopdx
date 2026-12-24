OF=OF or{}
local G="racing"
local N=5
local aa=N+1
local aF=0.7
local aD=420
local ab=3
local al="ofM_SilverPts"
local ao="ofM_SilverSeed"
local ap="ofM_SilverTo"
local ah="ofSilverGot"
local R=nil
local X=-1
local ak={}
function OF.gm_silverfive_banner_at(clear)local at=R if clear then R=nil end return at end
local P=nil
local O=false
local aq,aB=nil,nil
local mode={
key="silverfive",
contract={
syncKeys={"ofM_SilverPts","ofM_SilverSeed","ofM_SilverTo"},
late="play",
death="engine",
leaves=function(_,_)
end,
endStats={"Score"},
controls={},
rules="Take your own five silver stars, then touch your gold star. First to the target, or the most gold stars at the clock, wins.",
},
spreadOpening=true,
name="Silver Five",
blurb="five silver stars of your own make a gold one",
how="Five silver stars of your own are out on the course.\n"
.."Nobody else sees yours, and nobody can take them.\n"
.."Take them all and your gold star comes out - touch it.\n"
.."Then a fresh set of silver stars appears somewhere else.\n"
.."First to the target, or the most gold stars at the clock.",
aims={[G]="Take your five silver stars, then your gold one."},
minPlayers=2,
hackOk=true,
maps="surveyed",
surveyKeys={"points"},
openCourses=true,
roomsOut={{level=LEVEL_SL,area=2},{level=LEVEL_THI,area=3},
{level=LEVEL_TTC,area=1},{level=LEVEL_RR,area=1},
{level=LEVEL_BITDW,area=1},{level=LEVEL_BITFS,area=1},
{level=LEVEL_COTMC,area=1},{level=LEVEL_LLL,area=2},
{level=LEVEL_THI,area=2},
{level=LEVEL_TTM,area=1},
},
room={rules={interactions=PLAYER_INTERACTIONS_NONE}},
target={name="gold stars to win",
asks="How many gold stars win the round",
default=ab,min=1,max=5,step=1},
defaultLimit=180,
music=SEQ_EVENT_POWERUP,
teams=false,
}
local kit
do
local av,aV,aT=110,25,0x800
local ae,aw,aW=90,60,50
local own={
STAR_LIFT=av,
GRAB_RADIUS=160,
GRAB_HEIGHT=250,
POOL_WANT=16,
BANNER_FRAMES=ae,
}
function own.within(aJ,aK,ba,height)
local m=gMarioStates[aJ]
if m==nil or m.pos==nil or aK==nil then return nil end
local dx,dz=m.pos.x-aK.x,m.pos.z-aK.z
local a2=math.sqrt(dx*dx+dz*dz)
if a2>=ba then return nil end
if math.abs(m.pos.y-aK.y)>=(height or own.GRAB_HEIGHT)then return nil end
return a2
end
local ad={x=0,y=0,z=0}
function own.draw_star(name,model,aX,phase,a3,scale)
local t=(OF.util.optional("get_global_timer",0)or 0)/30
local a4=av+math.abs(math.sin(t*3+(phase or 0)))*aV
if a3 then
a4=av+math.abs(math.sin(t*6+(phase or 0)))*90
end
ad.x,ad.y,ad.z=aX.x,aX.y+a4,aX.z
local token=OF.gamemodes.show_token(name,model,ad,aT)
if token~=nil and scale~=nil then
OF.util.optional("obj_scale",nil,token,scale)
end
return token
end
function own.banner_shows(ay)
if ay==nil or ay<0 or ay>=ae then return false end
return(ay%aw)<aW
end
function own.banner_blink(az)
if az==nil or az<0 or az>=ae then return nil end
return math.floor(az/aw)
end
kit=function()return own end
end
local function aE()
return OF.util.optional("get_global_timer",0)or 0
end
local function aj()
local value=gGlobalSyncTable[ap]
if type(value)~="number"or value<=0 then return ab end
return value
end
local function T(aL)
local row=gPlayerSyncTable[aL]
return math.floor((row~=nil and tonumber(row.ofScore))or 0)
end
local function ai(aM)
local row=gPlayerSyncTable[aM]
local value=row~=nil and tonumber(row[ah])or nil
if value==nil then return 0 end
return math.floor(value)%32
end
local function am(bd,n)
return math.floor(bd/(2^(n-1)))%2==1
end
local function ag(bf)
local count=0
for n=1,N do if am(bf,n)then count=count+1 end end
return count
end
local function U(aN)
return ag(ai(aN))
end
local function a5()
local text=gGlobalSyncTable[al]
if type(text)~="string"or text==""then return nil end
if aq==text then return aB end
local points=OF.gamemodes.unpack_points(text)
if points[1]==nil then return nil end
local list={}
for i,p in ipairs(points)do list[i]={x=p.x,y=p.y,z=p.z}end
local base=#points
local k=0
while#list<aa do
k=k+1
local from=points[((k-1)%base)+1]
local a_=k*2.4
local x,z=from.x+math.sin(a_)*aD,from.z+math.cos(a_)*aD
local y=from.y
local floor=OF.util.optional("find_floor_height",nil,x,from.y+300,z)
if type(floor)=="number"and floor>from.y-600 and floor<from.y+300 then
y=floor
else
x,z=from.x,from.z
end
table.insert(list,{x=x,y=y,z=z})
end
local at=OF.util.asks(OF.gamemodes,"round_place")and OF.gamemodes.round_place()or nil
local np=gNetworkPlayers[0]
if at==nil or(np~=nil and np.currLevelNum==at.level and np.currAreaIndex==(at.area or 1))then
aq,aB=text,list
end
return list
end
function mode.set_points(aI,bl)
local list=a5()
if list==nil then return nil end
local seed=math.floor(tonumber(gGlobalSyncTable[ao])or 1)
local aO=(seed*7919+(aI or 0)*104729+(bl or 0)*1299709)%2147483647
local order={}
for i=1,#list do order[i]=i end
for i=#order,2,-1 do
aO=(aO*48271)%2147483647
local j=(aO%i)+1
order[i],order[j]=order[j],order[i]
end
local out={}
for n=1,aa do out[n]=list[order[n]]end
return out
end
local function ax()
if OF.gamemodes.role(0)==G and OF.util.can_play(0)then return 0 end
local g=OF.spectate~=nil and OF.spectate.target or nil
if type(g)=="number"then
local bg=OF.util.local_from_global(g)
if bg~=nil and OF.gamemodes.role(bg)==G then return bg end
end
return nil
end
local function aG()
for n=1,N do OF.gamemodes.hide_token("silverstar"..n)end
OF.gamemodes.hide_token("silvergold")
end
function mode.setup(players,a1)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
OF.util.publish(ap,a1.target or ab)
end
function mode.pin()
OF.shooter.publish_ffa_points(G)
O=false
local here=OF.gamemodes.here_place(0)
local points=here~=nil and OF.gamemodes.surveyed_list(here,"points",kit().POOL_WANT)or nil
if points==nil or points[1]==nil then
O=true
OF.util.publish(al,nil)
return
end
OF.util.publish(al,OF.gamemodes.pack_points(points))
OF.util.publish(ao,math.random(1,999999))
end
mode.leadPin={
keys=function()return{OF.shooter.SPAWN_KEY,al,ao}end,
facts=function()
local bh={nopoints=O and 1 or nil}
O=false
return bh
end,
take=function(f)O=f.nopoints~=nil end,
}
function mode.rejoin_fresh()
P=nil
end
function mode.on_start()
R,X,ak=nil,-1,{}
P=nil
OF.util.publish_row(0,ah,0)
end
function mode.late_join(aP)
OF.gamemodes.set_role(aP,G)
return G
end
function mode.scenery()
if OF.gamemodes.state()==OF.gamemodes.OFF then return end
local li=ax()
local bi=li~=nil and gNetworkPlayers[li]or nil
local a6=(li~=nil and bi~=nil)and mode.set_points(bi.globalIndex,T(li))or nil
if a6==nil then
aG()
return
end
local a7=ai(li)
for n=1,N do
if am(a7,n)then
OF.gamemodes.hide_token("silverstar"..n)
else
kit().draw_star("silverstar"..n,E_MODEL_TRANSPARENT_STAR,a6[n],n,false,
aF)
end
end
if ag(a7)>=N then
kit().draw_star("silvergold",E_MODEL_STAR,a6[aa],0,false)
local key=tostring(bi.globalIndex)..":"..tostring(T(li))
if not ak[key]then
ak[key],R,X=true,aE(),-1
end
else
OF.gamemodes.hide_token("silvergold")
end
if R~=nil then
local aQ=kit().banner_blink(aE()-R)
if aQ==nil then
R=nil
elseif aQ>X then
X=aQ
OF.gamemodes.round_sound(OF.sounds.RECORD)
end
end
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(0)~=G or not OF.util.can_play(0)then return end
local bn=gNetworkPlayers[0]
if bn==nil then return end
local aA=T(0)
if P~=nil and aA<P then aA=P end
local a8=mode.set_points(bn.globalIndex,aA)
if a8==nil then return end
local aC=ai(0)
local aU,height=kit().GRAB_RADIUS,kit().GRAB_HEIGHT
if ag(aC)>=N then
if kit().within(0,a8[aa],aU,height)~=nil then
P=aA+1
OF.util.publish_row(0,"ofScore",aA+1)
if aA+1>=aj()then OF.gamemodes.stamp_home()end
OF.util.publish_row(0,ah,0)
OF.gamemodes.cue("good")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("BANKED"),nil,{quiet=true})
end
end
return
end
for n=1,N do
if not am(aC,n)and kit().within(0,a8[n],aU,height)~=nil then
aC=aC+2^(n-1)
OF.util.publish_row(0,ah,math.floor(aC))
if ag(aC)>=N then
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("GOLD STAR"),OF.lang.t("Yours is out"))
end
else
OF.gamemodes.cue("chime")
end
end
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if O then
OF.gamemodes.abandon("No spread of points was found on this course.")
return
end
local target=aj()
local aY=OF.gamemodes.first_home(OF.gamemodes.with_role(G),
function(entry)return T(entry.localIndex)>=target end)
if aY~=nil then
OF.gamemodes.finish_home(aY,"@ banked @ gold stars and won.",
"@ players banked @ gold stars at once and share the win.",
tostring(T(aY[1].localIndex)))
end
end
function mode.still_winnable()
return#OF.gamemodes.with_role(G)>=2
end
function mode.terms()
return OF.lang.fill("first to @ gold stars, or most at the clock",
tostring(aj()))
end
function mode.on_timeout()
local best,names=OF.gamemodes.best_of(OF.gamemodes.with_role(G),
function(entry)return T(entry.localIndex)end,false,
function(entry)return U(entry.localIndex)end)
if best==nil then
OF.gamemodes.finish("Nobody took a silver star.")
elseif best<=0 and#names>1 then
OF.gamemodes.finish("Time - nobody banked a gold star.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill((best==1 and"Time - a draw at 1 gold star."or"Time - a draw at @ gold stars."),tostring(best)))
elseif best<=0 then
OF.gamemodes.finish("@ won - the most silver stars.",names[1],names[1])
else
OF.gamemodes.finish("@ won - the most gold stars.",names[1],names[1])
end
end
function mode.hud()
local bb=ax()
if bb~=nil and OF.util.asks(OF.hud,"state_line")then
if U(bb)>=N and bb==0 then
OF.hud.state_line("gold",OF.lang.t("Gold star out"),{prio=60,tone="target"})
end
OF.hud.state_line("stars",nil,{prio=50,icons=mode.star_icons(bb)})
end
local aR=OF.gamemodes.score_board(G,T,
function(score,entry)
return tostring(score).." + "..tostring(U(entry.localIndex))
end)
if OF.util.asks(OF.gamemodes,"board_cap")then
aR=OF.gamemodes.board_cap(aR,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(djui_hud_get_screen_width()*0.03,
djui_hud_get_screen_height()*0.24,OF.lang.t("Gold + silver"),aR,
{width=200,column=130})
end
function mode.star_icons(bo)
local items={}
local bj=ai(bo)
for n=1,N do
items[n]={icon="star",tone="silver",empty=not am(bj,n)}
end
items[#items+1]={icon="star",tone="target",empty=U(bo)<N}
return items
end
mode.mask_of=ai
mode.silvers_of=U
mode.pool=a5
function mode.cleanup()
aG()
if OF.util.is_host()then
OF.util.publish(al,nil)
OF.util.publish(ao,nil)
OF.util.publish(ap,nil)
OF.util.publish("ofM_ShootAt",nil)
end
local row=gPlayerSyncTable[0]
if row~=nil and row[ah]~=nil then OF.util.publish_row(0,ah,nil)end
R,X,ak=nil,-1,{}
P=nil
O=false
aq,aB=nil,nil
return true
end
local J={id="star",compass="offscreen",lift=110}
local aH={J}
function mode.targets(a9)
local _=a9
if ax()~=0 then return nil end
local bp=gNetworkPlayers[0]
local m=gMarioStates[0]
if bp==nil or m==nil or m.pos==nil then return nil end
local a0=mode.set_points(bp.globalIndex,T(0))
if a0==nil then return nil end
if U(0)>=N then
J.pos=a0[aa]
J.id,J.label,J.tone="star:gold","gold star","gold"
J.priority=90
return aH
end
local bk=ai(0)
local best,aS=nil,nil
for n=1,N do
local aZ=a0[n]
if aZ~=nil and not am(bk,n)then
local dx,dz=aZ.x-m.pos.x,aZ.z-m.pos.z
local d=dx*dx+dz*dz
if aS==nil or d<aS then best,aS=n,d end
end
end
if best==nil then return nil end
J.pos=a0[best]
J.id="star:silver:"..tostring(best)
J.label,J.tone="silver star",{200,220,235}
J.priority=80
return aH
end
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
