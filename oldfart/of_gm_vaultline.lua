OF=OF or{}
local G={}
OF.gm_vaultline=G
local K={}
K.ROLE_RUN="running"
K.ROLE_HOME="home"
K.GOAL_TOKEN="vlgoal"
K.NEXT_TOKEN="vlnext"
K.NEXT_UP=420
local J={x=0,y=0,z=0}
local aa={x=0,y=0,z=0}
K.GOAL_R,K.GOAL_UP=300,400
K.CHECK_R,K.CHECK_UP=520,400
K.DROP=1800
K.KILL_PLAN=1400
K.KILL=3*K.KILL_PLAN
K.CAGE_SLACK=600
G.K=K
K.WATCH_AFTER=75
K.LAST_CALL={short=30,long=60,all=0}
G.MAPS={
gplanternfall={rule="grav"},
gprosepane={rule="grav"},
gporgan={rule="grav"},
}
G.GRAV_LINE="Auto grav: jump into any wall or ceiling (holding A) to stand on it"
local function ae()
return OF.util.optional("get_global_timer",0)or 0
end
function G.place()
local aA=OF.gamemodes.roundLevel
if aA~=nil then return{level=aA.level,area=aA.area or 1}end
local np=gNetworkPlayers[0]
if np==nil then return nil end
return{level=np.currLevelNum,area=np.currAreaIndex}
end
function G.map_key()
local place=G.place()
if place==nil or not OF.util.asks(OF.arena,"find")then return nil end
for key in pairs(G.MAPS)do
local here=not OF.util.asks(OF.mappacks,"has")or OF.mappacks.has(key)
local a=here and OF.arena.find(key)or nil
if a~=nil and a.level==place.level then return key end
end
return nil
end
function G.rule()
return"grav"
end
function G.rule_line()
return G.GRAV_LINE
end
function G.said(text)
text=OF.lang.t(text)
if OF.util.asks(OF.util,"say_buttons")then return OF.util.say_buttons(text)or text end
return text
end
local X,N=nil,nil
function G.course()
local place=G.place()
if place==nil then return nil end
local key=tostring(place.level)..":"..tostring(place.area)
if X==key and N~=nil then return N end
X,N=key,nil
local ok,P=pcall(OF.gamemodes.venue_survey,place)
if not ok or type(P)~="table"or type(P.pkGoal)~="table"or type(P.pkStart)~="table"then
return nil
end
local function aC(sp)
return{x=sp.x,y=sp.y,z=sp.z,yaw=math.floor((tonumber(sp.yaw)or 0)*360/65536+0.5)%360}
end
local c={start=aC(P.pkStart),goal=aC(P.pkGoal),checks={},flags={},frames={},cages={},
low=type(P.pkLow)=="table"and P.pkLow.y or-4000,level=place.level,area=place.area}
for i,s in ipairs(type(P.pkCheck)=="table"and P.pkCheck or{})do c.checks[i]=aC(s)end
for i,s in ipairs(type(P.pkFlag)=="table"and P.pkFlag or{})do c.flags[i]=s end
for i,s in ipairs(type(P.pkFrame)=="table"and P.pkFrame or{})do c.frames[i]=math.floor(s.x or 0)end
local cage=type(P.pkCage)=="table"and P.pkCage or{}
for i=1,#cage-1,2 do
local a,b=cage[i],cage[i+1]
local k=aC(a).yaw
c.cages[k]=c.cages[k]or{}
table.insert(c.cages[k],{x0=math.min(a.x,b.x),x1=math.max(a.x,b.x),y0=math.min(a.y,b.y),
y1=math.max(a.y,b.y),z0=math.min(a.z,b.z),z1=math.max(a.z,b.z)})
end
c.nogo={}
for i=1,64 do
local a,b=P["pkNo"..i.."a"],P["pkNo"..i.."b"]
if type(a)~="table"or type(b)~="table"then break end
c.nogo[#c.nogo+1]={x0=math.min(a.x,b.x),x1=math.max(a.x,b.x),y0=math.min(a.y,b.y),
y1=math.max(a.y,b.y),z0=math.min(a.z,b.z),z1=math.max(a.z,b.z)}
end
N=c
return c
end
function G.forget_course()
X,N=nil,nil
end
function G.near(aj,x,y,z,r,up)
if aj==nil then return false end
local dx,dz=x-aj.x,z-aj.z
return dx*dx+dz*dz<=r*r and y>=aj.y-120 and y<=aj.y+up
end
function G.low_line(c,aN)
if next(c.cages)~=nil then return c.low end
local s=(aN~=nil and aN>0)and c.checks[aN]or c.start
if s==nil then return c.low end
return math.max(c.low,s.y-K.DROP)
end
function G.in_nogo(c,x,y,z)
for _,b in ipairs(c~=nil and c.nogo or{})do
if x>=b.x0 and x<=b.x1 and z>=b.z0 and z<=b.z1 and y>=b.y0 and y<=b.y1 then return true end
end
return false
end
function G.in_cage(c,k,x,y,z,aI)
if c==nil or next(c.cages)==nil then return true end
local e=aI or 0
for _,b in ipairs(c.cages[k or 0]or{})do
if x>=b.x0-e and x<=b.x1+e and z>=b.z0-e and z<=b.z1+e and y>=b.y0-e
and y<=b.y1+e then
return true
end
end
return false
end
function G.frame_height(dir,x,y,z)
local aZ=OF.gravaxes~=nil and OF.gravaxes.GRAVITY or nil
local g=aZ~=nil and aZ[dir or 0]or nil
if g==nil then return y end
return-(g[1]*x+g[2]*y+g[3]*z)
end
function G.frame_now()
local g=OF.gravity
if g==nil or g.auto==nil or not g.auto.on then return 0 end
return g.auto.dir or 0
end
function G.back_spot(c,cp)
if c==nil then return nil end
local s=(cp~=nil and cp>0)and c.checks[cp]or c.start
if s==nil then s=c.start end
return{x=s.x,y=s.y,z=s.z,yaw=s.yaw,level=c.level,area=c.area,
frame=(cp~=nil and cp>0)and c.frames[cp]or nil}
end
function G.start_spot(c,ap)
local s=c.start
local a=math.rad(s.yaw or 0)
local fx,fz=math.sin(a),math.cos(a)
local rx,rz=fz,-fx
local gi=(ap or 0)%16
local row,col=math.floor(gi/4),gi%4
local u,v=-150-row*180,(col-1.5)*220
return s.x+fx*u+rx*v,s.y,s.z+fz*u+rz*v,s.yaw
end
local function ak(i)
return gPlayerSyncTable[i]
end
function G.score_of(i)
local row=ak(i)
return math.floor((row~=nil and tonumber(row.ofScore))or 0)
end
function G.time_of(i)
local row=ak(i)
return row~=nil and tonumber(row.ofGmTime)or nil
end
function G.splits_of(i)
local row=ak(i)
local text=row~=nil and row.ofSplits or nil
local aX,falls=string.match(type(text)=="string"and text or"","^(%d+)|(%d+)$")
return tonumber(aX)or 0,tonumber(falls)or 0
end
function G.is_home(i,c)
c=c or G.course()
return c~=nil and G.score_of(i)>#c.checks and G.time_of(i)~=nil
end
function G.time_text(seconds)
seconds=math.max(0,tonumber(seconds)or 0)
local al=math.floor(seconds*10+0.5)
return string.format("%.0f:%02.0f.%.0f",math.floor(al/600),math.floor(al/10)%60,al%10)
end
function G.compare(a,b)
if a.home~=b.home then return a.home end
if a.home then
if a.time~=b.time then return a.time<b.time end
elseif a.cps~=b.cps then
return a.cps>b.cps
end
return a.draw<b.draw
end
local ag={}
local aB={}
function G.board()
local c=G.course()
local out=aB
for k=#out,1,-1 do out[k]=nil end
for _,entry in ipairs(OF.gamemodes.played())do
local i=entry.localIndex
local r=ag[i]
if r==nil then
r={}
ag[i]=r
end
local aR,falls=G.splits_of(i)
r.localIndex,r.name=i,entry.np.name
r.home=c~=nil and G.is_home(i,c)or false
r.time=r.home and G.time_of(i)or nil
r.cps=math.min(G.score_of(i),c~=nil and#c.checks or aR)
r.falls=falls
r.score=G.score_of(i)
r.draw=OF.gamemodes.tie_draw(entry.np.globalIndex or i,11)
local total=c~=nil and#c.checks or 0
if r.right==nil or r.saidHome~=r.home or r.saidTime~=r.time or r.saidCps~=r.cps
or r.saidTotal~=total or r.saidLang~=OF.lang.current()then
r.saidHome,r.saidTime,r.saidCps,r.saidTotal=r.home,r.time,r.cps,total
r.saidLang=OF.lang.current()
r.right=r.home and G.time_text(r.time)
or OF.lang.fill("@/@ flags",tostring(r.cps),tostring(total))
end
out[#out+1]=r
end
table.sort(out,G.compare)
for k,r in ipairs(out)do
local am=out[k-1]
if am~=nil and am.home==r.home and((r.home and am.time==r.time)
or(not r.home and am.cps==r.cps))then
r.place=am.place
else
r.place=k
end
end
return out
end
local mode={
key="vaultline",
name="Gravity Parcour",
blurb="a platforming race up a sky course on Auto grav - first to the top",
how="Climb the course to the goal flag at the top - first one home wins.\n"
.."Auto grav for everybody: jump into a wall holding the stick towards it\n"
.."and stand on it; bump a ceiling holding A; walk over a tall edge.\n"
.."Gravity stays the last surface chosen. Flags count in order; goal needs all.\n"
.."A long fall in your gravity, or leaving the stretch, sends you to your flag.\n"
.."Home: watch the others climb. The rest are placed by time, then flags.",
aims={[K.ROLE_RUN]="Run the course to the goal flag.",
[K.ROLE_HOME]="Home - watch the rest run."},
minPlayers=1,
teams=false,
maps={},
mapCourse={need={"pkStart","pkGoal"},also={"pkCheck","pkLow"}},
mods="autograv",
defaultLimit=600,
music=SEQ_LEVEL_SLIDE,
boardTitle="Run",
boardOwn=true,
resultsBy="splits",
room={rules={interactions=PLAYER_INTERACTIONS_NONE}},
forgeThings=true,
options={
{key="lastcall",name="After the winner",
help="how long the others have to come home once somebody is",
choices={
{key="short",name="30 seconds",help="a short last call: the others get half a minute to come home"},
{key="long",name="60 seconds",help="a long last call: a whole minute to come home"},
{key="all",name="until everybody is home",help="the clock is the only end"},
}},
},
}
G.mode=mode
mode.board=G.board
function mode.terms()
return OF.lang.t(G.rule_line())
end
local S={placed=false,cp=0,falls=0,home=false,homeAt=nil,watching=false,
said={},lastFall=-1000,contactH=nil,contactDir=nil}
G.S=S
local function T()
OF.util.publish_row(0,"ofSplits",string.format("%.0f|%.0f",S.cp,S.falls))
end
local function ah()
S.placed,S.cp,S.falls,S.home,S.homeAt,S.watching=false,0,0,false,nil,false
S.said,S.lastFall={},-1000
S.contactH,S.contactDir,S.frameDue=nil,nil,nil
end
function mode.setup(players,aD)
local _=aD
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE_RUN)
end
G.lastCallFrom=nil
end
function mode.late_join(aw)
OF.gamemodes.set_role(aw,K.ROLE_RUN)
return K.ROLE_RUN
end
function mode.on_start()
ah()
G.forget_course()
G.lastCallFrom=nil
if OF.util.asks(OF.groups,"in_mode")and OF.groups.in_mode()then G.hold_gravity()end
end
local function ad()
local fc=OF.forgecoins
if fc~=nil and fc.cp~=nil and fc.cp.vl then fc.cp=nil end
end
function G.hold_gravity()
if OF.gravity==nil then return end
OF.gravity.autoHold=true
G.held=true
end
function G.give_back_gravity()
local g=OF.gravity
if g==nil or not G.held then return end
G.held=nil
g.autoHold=nil
if OF.util.asks(g,"pad_reset")then g.pad_reset("round end")end
end
function mode.cleanup()
local aJ=OF.output_muted~=nil and OF.output_muted("restore")
if S.watching and not aJ and OF.util.asks(OF.spectate,"stop")then OF.spectate.stop()end
G.give_back_gravity()
ah()
ad()
OF.gamemodes.hide_token(K.GOAL_TOKEN)
OF.gamemodes.hide_token(K.NEXT_TOKEN)
G.forget_course()
G.lastCallFrom=nil
return true
end
local function put(m,at)
if at==nil or not OF.util.asks(OF.doorways,"put_at")then return false end
local aO=gNetworkPlayers[0]
if aO==nil or(at.level~=nil and aO.currLevelNum~=at.level)
or(at.area~=nil and aO.currAreaIndex~=at.area)then
return false
end
if OF.util.asks(OF.gravity,"pad_reset")then OF.gravity.pad_reset("fall")end
local fr=at.frame
local ux,uy,uz=0,10,0
local aS=OF.gravaxes~=nil and OF.gravaxes.GRAVITY or nil
if fr~=nil and fr~=0 and aS~=nil and aS[fr]~=nil then
ux,uy,uz=-10*aS[fr][1],-10*aS[fr][2],-10*aS[fr][3]
end
local ok=OF.doorways.put_at(m,at.x+ux,at.y+uy,at.z+uz)==true
if ok and fr~=nil and fr~=0 and OF.util.asks(OF.gravity,"pad_turn")then OF.gravity.pad_turn(fr)end
S.contactH,S.contactDir=nil,nil
if ok then
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
if type(at.yaw)=="number"then
local yaw=math.floor(at.yaw/360*65536)%65536
if yaw>=0x8000 then yaw=yaw-0x10000 end
m.faceAngle.y=yaw
end
m.health=0x880
OF.util.camera_behind_soon()
end
return ok
end
G.put=put
local function ax(c,i)
local aT,f=OF.forgecoins,c.flags[i]
if aT==nil or f==nil then return end
local s=c.checks[i]
aT.cp={level=c.level,area=c.area,x=s.x,y=s.y,z=s.z,yaw=0,
id=math.floor(f.x+0.5)..":"..math.floor(f.z+0.5),vl=true}
end
local function aE(c)
S.home=true
S.homeAt=ae()
OF.util.publish_row(0,"ofScore",#c.checks+1)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
OF.gamemodes.set_role(0,K.ROLE_HOME)
OF.gamemodes.cue("good")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("HOME"),G.time_text(OF.gamemodes.since_start()),{quiet=true})
end
end
function G.best_runner(c)
local best,aq=nil,-1
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE_RUN))do
local i=entry.localIndex
if i~=0 and entry.np~=nil then
local aL=G.score_of(i)
if aL>aq then best,aq=entry.np.globalIndex,aL end
end
end
local _=c
return best
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local c=G.course()
local m=gMarioStates[0]
if c==nil or m==nil or m.pos==nil then return end
local role=OF.gamemodes.role(0)
if not G.held then G.hold_gravity()end
if not S.placed then
S.placed=true
local aU=gNetworkPlayers[0]
local x,y,z,yaw=G.start_spot(c,aU~=nil and aU.globalIndex or 0)
put(m,{x=x,y=y,z=z,yaw=yaw,level=c.level,area=c.area})
T()
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("call",OF.lang.t("RUN!"),G.said(G.rule_line()),{quiet=true})
end
return
end
if role==K.ROLE_HOME then
if not S.watching and S.homeAt~=nil and ae()-S.homeAt>K.WATCH_AFTER then
local who=G.best_runner(c)
if who~=nil and OF.util.asks(OF.spectate,"start")then
S.watching=OF.spectate.start(who)==true
end
S.homeAt=nil
end
local dir=G.frame_now()
if G.frame_height(dir,m.pos.x,m.pos.y,m.pos.z)
<G.frame_height(dir,c.goal.x,c.goal.y,c.goal.z)-K.DROP then
put(m,{x=c.goal.x,y=c.goal.y,z=c.goal.z,level=c.level,area=c.area})
end
return
end
if role~=K.ROLE_RUN or S.home then return end
local x,y,z=m.pos.x,m.pos.y,m.pos.z
local dir=G.frame_now()
local h=G.frame_height(dir,x,y,z)
local aF=(m.action&(ACT_FLAG_AIR or 0x800))~=0
if not aF or S.contactH==nil or S.contactDir~=dir then S.contactH,S.contactDir=h,dir end
if S.frameDue~=nil and not aF and(m.health or 0)>0xFF then
if OF.util.asks(OF.gravity,"pad_turn")then OF.gravity.pad_turn(S.frameDue)end
S.frameDue,S.contactH=nil,nil
return
end
local aP=S.contactH~=nil and S.contactH-h>K.KILL
local aK=G.in_cage(c,S.cp,x,y,z,aF and K.CAGE_SLACK or 0)
if aP or y<G.low_line(c,S.cp)or G.in_nogo(c,x,y,z)or not aK then
S.falls=S.falls+1
T()
put(m,G.back_spot(c,S.cp))
OF.gamemodes.round_sound_throttled("vlfall",10,SOUND_MENU_ENTER_PIPE or SOUND_MENU_STAR_SOUND,nil)
return
end
do
local i=S.cp+1
if c.checks[i]~=nil and G.near(c.checks[i],x,y,z,K.CHECK_R,K.CHECK_UP)then
S.cp=i
OF.util.publish_row(0,"ofScore",i)
T()
ax(c,i)
OF.gamemodes.cue("good")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("CHECKPOINT"),
OF.lang.fill("@ of @",tostring(i),tostring(#c.checks)),{quiet=true})
end
end
end
if S.cp>=#c.checks and G.near(c.goal,x,y,z,K.GOAL_R,K.GOAL_UP)then aE(c)end
end
local ao={}
local ab={}
for _,a in ipairs({ACT_SOFT_BONK,ACT_BACKWARD_AIR_KB,ACT_FORWARD_AIR_KB})do
if a~=nil then ao[a]=true end
end
for _,a in ipairs({ACT_GROUND_BONK,ACT_BACKWARD_GROUND_KB,ACT_SOFT_BACKWARD_GROUND_KB,
ACT_HARD_BACKWARD_GROUND_KB,ACT_FORWARD_GROUND_KB,ACT_SOFT_FORWARD_GROUND_KB,
ACT_HARD_FORWARD_GROUND_KB})do
if a~=nil then ab[a]=true end
end
function G.no_fall(m)
local y=m.pos.y
local aY=OF.gravplayer
if aY~=nil and type(aY.local_pos)=="function"then
local _,ly=aY.local_pos(m)
if type(ly)=="number"then y=ly end
end
m.peakHeight=y
end
function G.no_bonk(m)
local a=m.action
if(m.hurtCounter or 0)>0 then return end
if ao[a]then
if m.prevAction==ACT_AIR_HIT_WALL and(m.wallKickTimer or 0)>0 then
if a~=ACT_SOFT_BONK then m.action=ACT_SOFT_BONK end
m.forwardVel=0
else
m.forwardVel=0
set_mario_action(m,ACT_FREEFALL,0)
end
elseif ab[a]then
m.forwardVel=0
set_mario_action(m,ACT_IDLE,0)
end
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local role=OF.gamemodes.role(0)
if role~=K.ROLE_RUN and role~=K.ROLE_HOME then return end
G.no_fall(m)
G.no_bonk(m)
end
function mode.death_place(from)
local _=from
local c=G.course()
if c==nil then return nil end
local back=G.back_spot(c,S.cp)
S.frameDue=back~=nil and back.frame~=nil and back.frame~=0 and back.frame or nil
S.contactH,S.contactDir=nil,nil
return back
end
function mode.scenery()
local c=G.course()
if OF.gamemodes.state()==OF.gamemodes.OFF then G.give_back_gravity()end
if OF.gamemodes.state()==OF.gamemodes.OFF or c==nil then
OF.gamemodes.hide_token(K.GOAL_TOKEN)
OF.gamemodes.hide_token(K.NEXT_TOKEN)
return
end
local aV=gNetworkPlayers[0]
if aV==nil or aV.currLevelNum~=c.level then
OF.gamemodes.hide_token(K.GOAL_TOKEN)
OF.gamemodes.hide_token(K.NEXT_TOKEN)
return
end
aa.x,aa.y,aa.z=c.goal.x,c.goal.y,c.goal.z
OF.gamemodes.mark_flag(K.GOAL_TOKEN,aa,nil,"neutral")
local av=c.checks[S.cp+1]
if av~=nil and not S.home and c.flags[1]==nil then
J.x,J.y,J.z=av.x,av.y,av.z
OF.gamemodes.mark_flag(K.NEXT_TOKEN,J,nil,"neutral")
elseif av~=nil and not S.home then
local f=c.flags[S.cp+1]or av
J.x,J.y,J.z=f.x,f.y+K.NEXT_UP,f.z
OF.gamemodes.mark_place(K.NEXT_TOKEN,E_MODEL_STAR,J,0x0400)
else
OF.gamemodes.hide_token(K.NEXT_TOKEN)
end
end
function G.last_call()
local aQ=OF.gamemodes.option_now("lastcall")or"short"
return K.LAST_CALL[aQ]or K.LAST_CALL.short
end
function G.first_home(c)
local first,R,ai=nil,nil,nil
for _,entry in ipairs(OF.gamemodes.played())do
local i=entry.localIndex
if G.is_home(i,c)then
local at=G.time_of(i)
local aG=OF.gamemodes.tie_draw(entry.np~=nil and entry.np.globalIndex or i,11)
if first==nil or at<R or(at==R and aG<ai)then
first,R,ai=entry,at,aG
end
end
end
if first==nil or OF.gamemodes.since_start()<R+OF.gamemodes.CONTEST_REWIND then return nil end
return first,R
end
function G.end_now(c)
local first,at=G.first_home(c)
if first~=nil and first.np~=nil then
OF.gamemodes.finish("@ won the run in @.",first.np.name,first.np.name,G.time_text(at))
return
end
local ay=G.board()
local top=ay[1]
if top==nil or top.cps<=0 then
OF.gamemodes.finish("Nobody reached a checkpoint.")
elseif ay[2]~=nil and ay[2].place==top.place then
OF.gamemodes.finish(OF.lang.fill((top.cps==1 and"Time - a draw at 1 flag."or"Time - a draw at @ flags."),tostring(top.cps)))
else
OF.gamemodes.finish("@ got furthest.",top.name,top.name)
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local c=G.course()
if c==nil then
G.noCourse=(G.noCourse or 0)+1
if G.noCourse>150 then OF.gamemodes.abandon("Gravity Parcour is run on its own courses.")end
return
end
G.noCourse=0
local first=G.first_home(c)
if first==nil then return end
local out=#OF.gamemodes.with_role(K.ROLE_RUN)
if out==0 then
G.end_now(c)
return
end
local call=G.last_call()
if call<=0 then return end
if G.lastCallFrom==nil then G.lastCallFrom=OF.gamemodes.since_start()end
if OF.gamemodes.since_start()-G.lastCallFrom>=call then G.end_now(c)end
end
function mode.still_winnable()
return#OF.gamemodes.with_role(K.ROLE_RUN)+#OF.gamemodes.with_role(K.ROLE_HOME)>=1
end
function mode.on_timeout()
G.end_now(G.course())
end
local O={id="goal",icon={name="pip"}}
local U={}
function mode.targets(aH)
local _=aH
U[1]=nil
local c=G.course()
if c==nil or OF.gamemodes.role(0)~=K.ROLE_RUN then return nil end
local aM=c.checks[S.cp+1]
local at=aM or c.goal
O.pos={x=at.x,y=at.y+200,z=at.z}
O.label=OF.lang.t(aM~=nil and"Checkpoint"or"Goal")
O.priority,O.compass=80,"offscreen"
U[1]=O
return U
end
function mode.hud()
local c=G.course()
if c==nil then return end
local aW=gNetworkPlayers[0]
if aW~=nil and aW.currLevelNum~=c.level then
OF.gamemodes.away_banner("The course is somewhere else")
return
end
if OF.util.asks(OF.hud,"state_line")then
if OF.gamemodes.role(0)==K.ROLE_RUN then
OF.hud.state_line("vlrun",OF.lang.fill("Flags @  -  @",tostring(S.cp).."/"..tostring(#c.checks),
G.time_text(OF.gamemodes.since_start())),{prio=20,tone="cold"})
end
OF.hud.state_line("vlrule",G.said(G.rule_line()),{prio=10,tone="cold"})
end
local az=G.board()
if OF.util.asks(OF.gamemodes,"board_cap")then
az=OF.gamemodes.board_cap(az,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(djui_hud_get_screen_width()*0.03,djui_hud_get_screen_height()*0.24,
OF.lang.t("Run"),az,{width=200,column=120})
end
mode.contract={
late="play",
death="fake",
respawn="own",
leaves=function(i,why)return i,why end,
endStats={"Time","Place","Falls"},
controls={
{button="A",text="Hold into a ceiling: stand on it"},
},
rules="A platforming race up the course to the goal flag on top, first one home wins, on Auto grav for "
.."everybody. No bonks, no fall damage; checkpoint flags bring a fall back.",
}
function mode.end_stat(key,i)
if key=="Time"then
local c=G.course()
if c~=nil and G.is_home(i,c)then return G.time_text(G.time_of(i))end
return nil
end
if key=="Place"then return OF.gamemodes.board_stat("Place",i)end
if key=="Falls"then
local _,falls=G.splits_of(i)
return falls+(OF.gamemodes.deaths_of(i)or 0)
end
return nil
end
OF.gamemodes.register(mode)
