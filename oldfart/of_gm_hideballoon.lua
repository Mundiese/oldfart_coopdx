OF=OF or{}
local G="playing"
local ah={thirty=30,fifteen=15,fortyfive=45}
local aa="thirty"
local ag=30+180
local ay=250
local aj=1.25
local T=40
local aO=15
local av=3
local ai=150
local ak=2
local bA=80
local aK=16
local bh={
{far=800,word="Hot",tone="good"},
{far=1800,word="Warm",tone="warn"},
{far=3200,word="Cold",tone="info"},
}
local aY="warmcold"
local J=nil
local U=nil
local aG=false
local ae=nil
local X={}
local function O()
return ah[OF.gamemodes.option_now("hide")or aa]
or ah[aa]
end
local function az()
return ah[OF.gamemodes.option_showing("hideballoon","hide")
or aa]or ah[aa]
end
local function hiding()
return OF.gamemodes.since_start()<O()
end
local aU={L_TRIG,U_JPAD}
local function aV()
if not OF.util.asks(OF.input,"pressed")then return false end
for _,button in ipairs(aU)do
if OF.input.pressed(button)then return true end
end
return false
end
local function aH(x,y,z,yaw,bB)
local bE=(tonumber(bB)or 0)>0 and string.format(" @%.0f",bB)or""
if yaw~=nil then
return string.format("%.0f %.0f %.0f %.0f",x,y,z,math.floor(yaw)%0x10000)..bE
end
return string.format("%.0f %.0f %.0f",x,y,z)..bE
end
local function N(text)
if type(text)~="string"then return nil end
local bu,bL=text:match("^(.-)%s+@(%d+)$")
if bu==nil then bu=text end
local x,y,z,yaw=bu:match("^(%-?%d+)%s+(%-?%d+)%s+(%-?%d+)%s*(%d*)$")
if x==nil then return nil end
return{x=tonumber(x),y=tonumber(y),z=tonumber(z),
yaw=(yaw~=nil and yaw~="")and tonumber(yaw)or nil,since=tonumber(bL)or 0}
end
OF.hideballoon=OF.hideballoon or{}
local HB=OF.hideballoon
local ad=nil
local aw={"SURFACE_DEATH_PLANE","SURFACE_INSTANT_QUICKSAND",
"SURFACE_INSTANT_MOVING_QUICKSAND","SURFACE_DEEP_QUICKSAND",
"SURFACE_DEEP_MOVING_QUICKSAND","SURFACE_VERTICAL_WIND"}
HB.KILLS_ON_TOUCH=aw
local function ax(kind)
for _,name in ipairs(aw)do
local v=_G[name]
if type(v)=="number"and v==kind then return true end
end
return false
end
local function bi(x,y,z)
local kind=OF.util.optional("collision_find_floor",nil,x,y+80,z)
if kind~=nil and kind.type~=nil and OF.util.asks(OF.gadgets,"deadly")
and OF.gadgets.deadly(kind.type)then
return false
end
return true
end
local function aL(x,y,z)
local h=OF.util.optional("find_floor_height",nil,x,y+100,z)
if type(h)~="number"or h<=gLevelValues.floorLowerLimit then return nil,nil end
local f=OF.util.optional("collision_find_floor",nil,x,y+100,z)
return h,f~=nil and f.type or nil
end
function HB.refusal(x,y,z)
local h,kind=aL(x,y,z)
if h==nil then return"void"end
if not ax(kind)then return nil end
local a8=OF.gamemodes.PLACE_HEIGHT or 600
for _,r in ipairs({0.45,0.9})do
for i=0,7 do
local t=i*math.pi/4
local px,pz=x+math.sin(t)*ay*r,z+math.cos(t)*ay*r
local gh,gk=aL(px,y+a8,pz)
if gh~=nil and not ax(gk)and math.abs(gh-y)<=a8 then
return nil
end
end
end
return"pit"
end
local function aW(m,bM)
if m==nil or m.pos==nil then return nil end
local found=OF.util.optional("find_floor_height",nil,
m.pos.x,m.pos.y+100,m.pos.z)
if type(found)~="number"or found<=gLevelValues.floorLowerLimit then
return nil
end
if found-m.pos.y>T or m.pos.y-found>(bM or T)then return nil end
if not bi(m.pos.x,found,m.pos.z)then return nil end
return{x=m.pos.x,y=found,z=m.pos.z}
end
function HB.place_spot(m)
if m==nil or m.pos==nil then return nil,"void"end
local why=HB.refusal(m.pos.x,m.pos.y,m.pos.z)
if why~=nil then return nil,why end
return{x=m.pos.x,y=m.pos.y,z=m.pos.z}
end
function HB.lock_spot(m)
local bF=HB.place_spot(m)
if bF~=nil then return bF end
if ad~=nil then return{x=ad.x,y=ad.y,z=ad.z}end
if m~=nil and m.pos~=nil then return{x=m.pos.x,y=m.pos.y,z=m.pos.z}end
return nil
end
function HB.note_ground(m)
local bw=aW(m,T)
if bw~=nil then ad=bw end
return bw
end
function HB.forget_ground()ad=nil end
local function bj(m)
local yaw=m.faceAngle.y
local dx,dz=sins(yaw),coss(yaw)
local cy=m.pos.y+bA
local aZ=OF.util.optional("collision_find_surface_on_ray",nil,
m.pos.x,cy,m.pos.z,dx*ai,0,dz*ai)
if aZ==nil or aZ.surface==nil or aZ.hitPos==nil then return nil end
local n=aZ.surface.normal
if n==nil or math.abs(n.y or 0)>0.3 then return nil end
local hx,hz=aZ.hitPos.x,aZ.hitPos.z
if(hx-m.pos.x)^2+(hz-m.pos.z)^2>ai*ai+1 then return nil end
local bx=math.sqrt(n.x*n.x+n.z*n.z)
if bx<0.01 then return nil end
return{x=hx,y=aZ.hitPos.y,z=hz,nx=n.x/bx,nz=n.z/bx}
end
local function aE(bS,bX,bT,scale)
local out={}
local B=OF.ball.BALLOON
for _,band in ipairs(B.bands)do
local r=band.r*scale
local bY=bX+(band.y+B.knot)*scale
for k=0,aK-1 do
local a=k*0x10000/aK
local dx,dz=sins(a),coss(a)
local bC=r+ak+1
local a9=OF.util.optional("collision_find_surface_on_ray",nil,
bS,bY,bT,dx*bC,0,dz*bC)
if a9~=nil and a9.surface~=nil and a9.hitPos~=nil then
local n=a9.surface.normal
if n~=nil and math.abs(n.y or 0)<=0.3 then
local bG=math.sqrt(n.x*n.x+n.z*n.z)
local nx,nz=n.x/bG,n.z/bG
local square=(bS-a9.hitPos.x)*nx+(bT-a9.hitPos.z)*nz
if square<r then
table.insert(out,{nx=nx,nz=nz,depth=r-square})
end
end
end
end
end
return out
end
local function aS(m)
if m==nil or m.pos==nil then return nil end
local w=bj(m)
if w==nil then return nil end
local B=OF.ball.BALLOON
local s=aj
local off=B.radius*s+ak
local kx,kz=w.x+w.nx*off,w.z+w.nz*off
local ky=m.pos.y+bA-B.knot*s
for _,y in ipairs({ky,ky+(B.knot+38)*s})do
local bO=OF.util.optional("collision_find_surface_on_ray",nil,
kx,y,kz,-w.nx*(off+20),0,-w.nz*(off+20))
if bO==nil or bO.surface==nil then return nil end
end
for _=1,4 do
local bk=aE(kx,ky,kz,s)
if#bk==0 then
local yaw=OF.util.optional("atan2s",0,w.nz,w.nx)or 0
return{x=kx,y=ky,z=kz,yaw=yaw}
end
local aJ=bk[1]
for _,c in ipairs(bk)do if c.depth>aJ.depth then aJ=c end end
kx=kx+aJ.nx*(aJ.depth+ak)
kz=kz+aJ.nz*(aJ.depth+ak)
end
return nil
end
local a5={}
local aN,am,br={},0,64
local function ab(text)
if type(text)~="string"or text==""then return a5 end
local out=aN[text]
if out~=nil then return out end
out={}
for bZ,bU in text:gmatch("(%-?%d+):(%d+)")do
out[#out+1]={gi=tonumber(bZ),at=tonumber(bU)}
end
if am>=br then aN,am={},0 end
aN[text],am=out,am+1
return out
end
local function R(text,b_)
local list=ab(text)
for i=1,#list do
if list[i].gi==b_ then return true end
end
return false
end
local function a6(text,b0,at)
local entry=tostring(b0)..":"..tostring(math.max(0,math.floor(at or 0)))
if type(text)~="string"or text==""then return entry end
return text..","..entry
end
local function aM(bl)
local row=gPlayerSyncTable[bl]
return#ab(row~=nil and row.ofBalFound or nil)
end
local function a7()
local bn=tonumber(gGlobalSyncTable.ofGmLimit)or ag
if bn<=0 then bn=ag end
return math.max(0,bn-O())
end
local function P()
local t=OF.gamemodes.since_start()-O()
return math.max(0,math.min(t,a7()))
end
local function a_(b1)
local first=nil
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local row=gPlayerSyncTable[entry.localIndex]
for _,e in ipairs(ab(row~=nil and row.ofBalFound or nil))do
if e.gi==b1 and(first==nil or e.at<first)then first=e.at end
end
end
return first
end
local function bR()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(G))do
if aM(entry.localIndex)>=1 then table.insert(list,entry)end
end
return list
end
local function aP()
if J==nil then return nil,nil end
local ba=gPlayerSyncTable[0]
local bs=ba~=nil and ba.ofBalFound or""
local a0,aA=nil,nil
for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=0 then
local row=gPlayerSyncTable[entry.localIndex]
local a1=row~=nil and N(row.ofBalAt)or nil
if a1~=nil and not R(bs,entry.np.globalIndex)then
a1.level,a1.area=J.level,J.area
local d=OF.gamemodes.distance_to_place(a1)
if d~=nil and(aA==nil or d<aA)then
a0,aA=a1,d
end
end
end
end
return a0,aA
end
local function aQ()
if J==nil then return end
local mine=gPlayerSyncTable[0]
local ao=mine~=nil and mine.ofBalFound or""
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
if i~=0 then
local row=gPlayerSyncTable[i]
local bo=row~=nil and N(row.ofBalAt)or nil
if bo~=nil then
local bV=entry.np.globalIndex
if not R(ao,bV)then
bo.level,bo.area=J.level,J.area
if OF.gamemodes.at_place(bo,ay)then
ao=a6(ao,bV,P())
OF.util.publish_row(0,"ofBalFound",ao)
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.fill("FOUND +@",
tostring(av)),nil,{quiet=true})
end
OF.gamemodes.cue("good")
return
end
end
end
end
end
end
local mode={
key="hideballoon",
contract={
late="play",
afk=false,
death="fake",
respawn="ffa",
leaves=function(_,_)
end,
endStats={"Score"},
controls={},
rules="Hide your balloon, then hunt everybody else's. Yours scores while it stays hidden, each one you find is worth three - most points wins.",
},
allActs=true,
boardWide=1.5,
name="Hide the Balloon",
blurb="hide a balloon on the course, then hunt everybody else's",
how="L hides your balloon where you are, or on a wall ahead.\n"
.."Then hunt - one word says hot, warm, cold or freezing.\n"
.."Your balloon earns a point every 15 s it stays hidden.\n"
.."Each balloon you find is +3, and its owner stops earning.\n"
.."Most points wins; every balloon found ends it early.",
aims={[G]="Hide yours well, then find as many as you can."},
minPlayers=2,
hackOk=true,
maps="surveyed",
surveyKeys={"points"},
openCourses=true,
roomsOut={
{level=LEVEL_SL,area=2},{level=LEVEL_THI,area=3},
{level=LEVEL_RR,area=1},{level=LEVEL_BITDW,area=1},
{level=LEVEL_BITFS,area=1},
{level=LEVEL_LLL,area=1},{level=LEVEL_LLL,area=2},
{level=LEVEL_TTC,area=1},{level=LEVEL_COTMC,area=1},
{level=LEVEL_JRB,area=1},{level=LEVEL_WDW,area=1},
{level=LEVEL_SSL,area=2},{level=LEVEL_THI,area=2},
{level=LEVEL_CCM,area=1},
{level=LEVEL_CASTLE_GROUNDS,area=1},
},
room={rules={interactions=0}},
noDozing=true,
cheatsGiven=OF.gamemodes.water_rule("hide"),
defaultLimit=ag,
music=nil,
teams=false,
keepsScore=true,
options={
{key="hide",name="Hide time",
help="how long everybody gets to place their balloon",
choices={
{key="thirty",name="thirty seconds",
help="the usual hide"},
{key="fifteen",name="fifteen seconds",
help="a quick scatter for a course everybody knows"},
{key="fortyfive",name="forty-five seconds",
help="time to really explore before locking it in"},
}},
{key="hint",name="Hot and cold hint",
help="a word on how close the nearest balloon is",
choices={
{key="warmcold",name="on",
help="one word on the hunt line, never a direction"},
{key="off",name="off",
help="find them by looking - they are hidden"},
}},
},
}
function mode.setup(players,bb)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,G)
end
if bb==nil or tonumber(bb.limit)==nil then
OF.gamemodes.set_round_clock(O()+180)
end
end
function mode.late_join(bp)
OF.gamemodes.set_role(bp,G)
return G
end
function mode.rejoin_fresh()
OF.util.publish_row(0,"ofBalFound","")
local row=gPlayerSyncTable[0]
local a2=row~=nil and N(row.ofBalAt)or nil
if a2~=nil and not hiding()then
OF.util.publish_row(0,"ofBalAt",aH(a2.x,a2.y,a2.z,a2.yaw,
math.max(1,math.floor(P()))))
end
ae=nil
end
function mode.pin()
OF.shooter.publish_ffa_points(G)
end
mode.leadPin={keys=function()return{OF.shooter.SPAWN_KEY}end}
function mode.death_place()
return OF.shooter.ffa_respawn_point()
end
function mode.port_to_spawn(m)
if m==nil or m.pos==nil then return false end
local ok,to=pcall(mode.death_place)
if not ok or type(to)~="table"or to.x==nil then return false end
m.pos.x,m.pos.y,m.pos.z=to.x,to.y or m.pos.y,to.z
if m.vel~=nil then m.vel.x,m.vel.y,m.vel.z=0,0,0 end
m.forwardVel=0
m.peakHeight=m.pos.y
if m.faceAngle~=nil and to.yaw~=nil then m.faceAngle.y=to.yaw end
if m.marioObj~=nil then OF.util.skip_interpolation(m.marioObj)end
return true
end
function mode.on_start()
U=nil
HB.forget_ground()
aG=false
local t=tonumber(OF.gamemodes.since_start())or 0
mode.lateJoin=t>O()+2
ae=nil
for name in pairs(X)do X[name]=nil end
J=OF.gamemodes.round_place()or OF.gamemodes.here_place(0)
if OF.gamemodes.role(0)==G then
OF.util.publish_row(0,"ofBalAt",nil)
OF.util.publish_row(0,"ofBalFound","")
OF.util.publish_row(0,"ofScore",0)
end
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if aG then return end
if not hiding()then return end
HB.note_ground(m)
OF.input.poll(m)
if not aV()then return end
local aB=aS(m)
local bH=aB~=nil
local why=nil
if aB==nil then aB,why=HB.place_spot(m)end
if aB==nil then
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("NOT HERE"),
OF.lang.t(why=="pit"and"nobody could reach it over the pit"or"outside the level"),
{tone="bad",quiet=true})
end
return
end
U=aB
OF.util.publish_row(0,"ofBalAt",aH(aB.x,aB.y,aB.z,aB.yaw))
OF.gamemodes.cue("chime")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t(bH and"PINNED"or"HIDDEN"),nil,{quiet=true})
end
end
function mode.update()
if hiding()then
OF.gamemodes.tick_down(math.ceil(O()
-OF.gamemodes.since_start()))
return
end
if not aG then
aG=true
if U==nil then
local m=gMarioStates[0]
local a3=HB.lock_spot(m)
if a3~=nil then
U=a3
OF.util.publish_row(0,"ofBalAt",
aH(a3.x,a3.y,a3.z,nil,mode.lateJoin and math.floor(P())or 0))
end
end
mode.port_to_spawn(gMarioStates[0])
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("roundstate",OF.lang.t("HUNT"),nil,{quiet=true})
end
OF.gamemodes.release()
end
aQ()
local total=mode.score_of(0)
if total~=ae then
ae=total
OF.util.publish_row(0,"ofScore",total)
end
end
local ap,aF=0,{}
local function a4(gi)
local name=aF[gi]
if name==nil then
name="balloon"..tostring(gi)
aF[gi]=name
end
return name
end
mode.drawnAt=X
function mode.scenery()
if not OF.gamemodes.is_running()then return end
if J==nil then return end
local bd=not hiding()
local bf=gPlayerSyncTable[0]
local bt=bf~=nil and bf.ofBalFound or""
ap=ap+1
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local name=a4(entry.np.globalIndex)
local row=gPlayerSyncTable[i]
local aI=row~=nil and N(row.ofBalAt)or nil
local show
if i==0 then
show=not bd and aI~=nil
else
show=bd and aI~=nil
and not R(bt,entry.np.globalIndex)
end
if show then
aI.level,aI.area=J.level,J.area
OF.ball.balloon_draw(name,aI,OF.ball.balloon_colour(i),
{scale=aj,spin=aI.yaw==nil and 0x200 or nil,
yaw=aI.yaw,room=aI})
X[name]=ap
elseif X[name]~=nil then
OF.ball.balloon_hide(name)
X[name]=nil
end
end
for name,at in pairs(X)do
if at~=ap then
OF.ball.balloon_hide(name)
X[name]=nil
end
end
end
function mode.controls_lines()
if not hiding()then return{}end
return{
OF.lang.t("L - hide your balloon here"),
OF.lang.t("D-pad up - the same"),
OF.lang.t("Press again to move it"),
}
end
function mode.hint_word(bI)
if(OF.gamemodes.option_now("hint")or aY)~="warmcold"then return nil end
if type(bI)~="number"then return nil end
for _,band in ipairs(bh)do
if bI<=band.far then return band end
end
return{word="Freezing",tone="cold"}
end
function mode.hud()
if OF.gamemodes.role(0)~=G then return end
local bD=OF.gamemodes.since_start()
local bq=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
if hiding()then
local left=math.max(0,math.ceil(O()-bD))
bq("hide",OF.lang.t("Hide"),{prio=50,tone="warn",figure=left})
if OF.util.asks(OF.hud,"prompt")then
OF.hud.prompt("aim",OF.lang.t(U==nil and"Hide it"or"Move it"),nil,
{id="balhide"})
end
OF.util.legend(mode.controls_lines())
return
end
local bP,bQ=aP()
local word=bP~=nil and mode.hint_word(bQ)or nil
if word~=nil then
bq("hint",OF.lang.t(word.word),{prio=50,tone=word.tone,colour=true})
return
end
bq("hunt",OF.lang.t("Hunt"),{prio=20})
end
function mode.points(aX,bN)
local hidden=math.floor(math.max(0,aX or 0)/aO)
local found=math.max(0,bN or 0)*av
return hidden+found,hidden,found
end
mode.EARN_EVERY,mode.FIND_POINTS=aO,av
function mode.score_of(aC)
local row=gPlayerSyncTable[aC]
local np=gNetworkPlayers[aC]
local aq=0
local bJ=row~=nil and N(row.ofBalAt)or nil
if bJ~=nil and np~=nil and not hiding()then
local at=a_(np.globalIndex)
aq=at~=nil and math.min(at,P())or P()
aq=math.max(0,aq-(bJ.since or 0))
end
return mode.points(aq,aM(aC))
end
local function bg()
local best,list=nil,{}
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local total=mode.score_of(entry.localIndex)
if best==nil or total>best then
best,list=total,{entry}
elseif total==best then
table.insert(list,entry)
end
end
return list,best or 0
end
local function aT()
local hidden=0
for _,entry in ipairs(OF.gamemodes.with_role(G))do
local row=gPlayerSyncTable[entry.localIndex]
if row~=nil and N(row.ofBalAt)~=nil then
hidden=hidden+1
if a_(entry.np.globalIndex)==nil then return false end
end
end
return hidden>0
end
mode.all_found=aT
local function al(early)
local top,best=bg()
local bz=early and"Every balloon found - "or"Time - "
if best<=0 or#top==0 then
OF.gamemodes.finish(bz.."nobody scored a point.")
return
end
if#top==1 then
local name=top[1].np.name
OF.gamemodes.finish(bz.."@ won with @ points.",name,name,tostring(best))
return
end
local names={}
for _,entry in ipairs(top)do table.insert(names,entry.np.name)end
OF.gamemodes.finish(bz.."@ tied on @ points.",{names=names},
tostring(#names).." players",tostring(best))
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if hiding()then return end
if aT()then al(true)end
end
function mode.replayDecider()
local top=bg()
return top[1]~=nil and top[1].localIndex or nil
end
local function aR()
local list={}
local players=OF.gamemodes.with_role(G)
for _,entry in ipairs(players)do
local row=gPlayerSyncTable[entry.localIndex]
local bW=entry.np~=nil and entry.np.globalIndex or nil
if row~=nil and N(row.ofBalAt)~=nil and bW~=nil then
local found=false
for _,other in ipairs(players)do
local bK=gPlayerSyncTable[other.localIndex]
if bK~=nil and R(bK.ofBalFound,bW)then found=true end
end
if not found then table.insert(list,entry)end
end
end
return list
end
mode.unfound_hiders=aR
mode.find_entries=ab
mode.wall_spot,mode.balloon_clips,mode.unpack_spot=aS,aE,N
mode.HIDDEN_SCALE,mode.WALL_GAP=aj,ak
function mode.on_timeout()
al(false)
end
function mode.standing(aD)
if aD==nil then
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(G))do
table.insert(list,{key=entry.localIndex,score=(mode.score_of(entry.localIndex))})
end
return list
end
if not OF.util.can_play(aD)then return"AWAY"end
if hiding()then return nil end
local _,hidden,found=mode.score_of(aD)
return OF.lang.fill("@h @f",tostring(hidden),tostring(found))
end
function mode.terms()
return OF.lang.fill("hide a balloon in @s, then hunt the rest",
tostring(az()))
end
function mode.cleanup()
U=nil
aG=false
ae=nil
J=nil
OF.util.publish_row(0,"ofBalAt",nil)
OF.util.publish_row(0,"ofBalFound",nil)
if OF.util.is_host()then
OF.util.publish("ofM_ShootAt",nil)
end
return true
end
function mode.pauseControls()
local list=OF.pause.walking()
if hiding()or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
list[#list+1]={"L",OF.lang.t("Hide your balloon here - press again to move it")}
list[#list+1]={"dpadup",OF.lang.t("The same")}
end
return list
end
mode.end_stat=OF.gamemodes.board_stat
OF.gamemodes.register(mode)
