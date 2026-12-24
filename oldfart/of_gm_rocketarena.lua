OF=OF or{}
OF.SLOT_NEEDS=OF.SLOT_NEEDS or{}
table.insert(OF.SLOT_NEEDS,function()return{E_MODEL_BULLET_BILL}end)
local N="shooting"
local bt="ofM_RktTarget"
local aY="ofRktShot"
local aO="ofRktBlast"
local a8="ofRktDownBy"
local aM="ofRktGrab"
local aw="ofM_RktPickPts"
local aa="ofM_RktPickAt"
local az=15
local c1=25
local aN="out"
local ae=130
local bi=90
local b5=46
local O=90
local a9=80
local a0=170
local c2=0.3
local c3=2
local bJ={
standard={hurt=400,push=700},
tight={hurt=280,push=500},
wide={hurt=520,push=950},
}
local bn="standard"
local ba=0x100
local bZ=2
local aL=false
local cA=5*30
local cN=26
local dS=64
local dT=46
local bF=55
local cB=95
local cC=60
local c4=1.5
local bj=8
local aC=100
local aP={"power"}
local cD=45*30
local cE=60*30
local ch=12*30
local ci=10*30
local bW=1.6
local dG=64
local b6=45*30
local a1=15
local cO=550
local dh=0.4
local a4=100
local c5=9
local function J()
local modes=OF.gamemodes
if modes~=nil and modes.since_start~=nil then
return math.floor((modes.since_start()or 0)*30+0.5)
end
return 0
end
local function aQ()
local want=gGlobalSyncTable[bt]
if type(want)~="number"or want<=0 then return az end
return math.floor(OF.util.clamp(want,5,100))
end
local function bu(di)
local row=gPlayerSyncTable[di]
return OF.util.row_score(row)
end
local dR=az/5
local function cF(count,teams)
local n=math.max(count,1)
if teams then
return math.floor(OF.util.clamp(OF.gamemodes.round_to(5*n,5),20,80))
end
return math.floor(OF.util.clamp(OF.gamemodes.round_to(8+n,5),10,c1))
end
local ax=false
local aR={}
local aG=0
local T=-9999
local aS=false
local bw=false
local ap={}
local aq=nil
local ay=-9999
local aT=0
local pictures={}
local aD={}
local av={}
local aH={}
local aE={}
local aB=nil
local al=nil
local ab={}
local ah={}
local aZ={}
local ad=0
local aI=-9999
local aJ=-9999
local markers={}
local aK={}
local b_=false
local P={grabsHeard={},powerUp={}}
local am={key="ofM_RktRunes",kinds={"haste","reach"},
haste=30,idle=120*30,slack=3,lift=100,
grab=8,drop=9,ask=15}
local G={}
local mode={
key="rocketarena",
tagRule="shooter",
noLeaderMark=true,
name="Rocket Arena",
blurb="rockets, splash and a rocket jump - the arena shooter",
blurbTeams="rockets, splash and a rocket jump - team against team",
how="Press R to fire a rocket; L aims it.\n"
.."Any hit kills, direct or splash.\n"
.."Fire at your feet to rocket jump - your blast spares you and reloads at once.\n"
.."Jump higher all round - nobody runs faster than Mario.\n"
.."Grab the wider blast.\n"
.."First to the count wins; on the clock, the most.",
aims={[N]=
"Rockets only. Blow them up - don't stand in it."},
minPlayers=2,
hackOk=true,
maps="surveyed",openCourses=true,
roomsOut={
{level=LEVEL_SL,area=2},{level=LEVEL_THI,area=3},
{level=LEVEL_BITDW,area=1},{level=LEVEL_BITFS,area=1},
{level=LEVEL_RR,area=1},{level=LEVEL_TTC,area=1},
{level=LEVEL_LLL,area=1},{level=LEVEL_LLL,area=2},
{level=LEVEL_TTM,area=1},{level=LEVEL_THI,area=2},{level=LEVEL_THI,area=1},
},
surveyOut={{level=LEVEL_PSS,area=1},{level=LEVEL_VCUTM,area=1},
{level=LEVEL_TTC,area=1},{level=LEVEL_RR,area=1},
{level=LEVEL_BITDW,area=1},{level=LEVEL_BITFS,area=1}},
spreadOpening=true,
weapon="launcher",
surveyKeys={"points"},
room={sweep={"cannons"},rules={bubble=0}},
cheatsGiven={triples=1,nofall=1},
roundKills=true,
defaultLimit=180,
music=SEQ_LEVEL_BOSS_KOOPA,
teams=true,
fourSides=true,
sideHomes=true,
spawnFlips=true,
target={name="kills to win",
asks="How many kills win the round",
default=az,
shownIf={play="kills"},
min=5,max=100,step=5},
options={
{key="play",name="How the round is played",
help="respawns and a kill count, or one life each",
choices={
{key="kills",name="first to the count",
help="respawn, pickups, the most kills wins"},
{key="arena",name="last one standing",
help="one life, no pickups - with sides, Clan Arena"},
}},
{key="rockets",name="How a rocket flies",
help="straight, or one turn at the nearest like a Missile Bill",
choices={
{key="straight",name="straight",
help="where you aim is where it goes"},
{key="missile",name="one turn, like a Missile Bill",
help="half a second out it turns once at the nearest rival"},
}},
{key="splash",name="Splash size",
help="how far a rocket's blast carries",
choices={
{key="standard",name="normal",
help="a solid hurt radius and a wide shove"},
{key="tight",name="close quarters",
help="you have to be nearly on top of it"},
{key="wide",name="wide open",
help="a rocket clears more of the arena"},
}},
{key="pickups",name="Pickups",
help="a wider blast at a few spread points",
shownIf={play="kills"},
choices={
{key="timed",name="timed and announced",
help="the wider blast first after 30-60 s, announced"},
{key="atgo",name="all at GO",
help="everything ready from the start, nothing announced"},
{key="off",name="none",
help="just rockets - nothing on the ground to grab"},
}},
{key="runes",name="Runes",
help="Rapid fire and Reach, kept until you go down",
shownIf={play="kills"},
choices={
{key="off",name="none",
help="no runes"},
{key="on",name="two runes",
help="one each; dropped where you fall"},
}},
{key="medals",name="Medals",
help="Excellent for two kills in three seconds, told to you",
choices={
{key="on",name="on",
help="two kills in three seconds"},
{key="off",name="off",
help="a kill is a kill, nothing more said"},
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
{key="killcam",name="Kill cam",
help="the seconds before you went down, from their side",
choices={
{key="on",name="shown while you fall",
help="no extra wait - it plays through the death"},
{key="off",name="no kill cam",
help="you watch yourself fall, as before"},
}},
},
}
local function dj(er)
local here=OF.gamemodes.here_place(0)
if here==nil then return nil end
local points=OF.gamemodes.surveyed_list(here,"points")
if points==nil then return nil end
local at=(er=="blue")and 2 or 1
if points[3]~=nil then
local level=here.level or 0
local dU=(level%2==0)and"red"or"blue"
if er==dU then at=3 end
end
return points[at]or points[1]
end
local function R()
return OF.gamemodes.option_is("play","arena")
end
local function aU()
return OF.gamemodes.role(0)==aN
end
local function bx()
return not OF.gamemodes.option_is("pickups","off")and not R()
end
local function bG()
return OF.gamemodes.option_is("pickups","timed")
end
local function bz()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(N))do
if OF.gamemodes.in_contention(entry.localIndex)then
table.insert(list,entry)
end
end
return list
end
local function a3()
if R()then mode.resultsBy="survival"else mode.resultsBy=nil end
end
local function bK()
if not R()then return false end
if aU()then return false end
OF.gamemodes.set_role(0,aN)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
return true
end
local function cP()
if OF.teams.in_play()then
local dV=OF.teams.last_side_standing(function(b7)
return OF.gamemodes.role(b7)==N
and OF.gamemodes.in_contention(b7)
end)
if dV~=nil then
OF.gamemodes.finish(OF.teams.survival_text(dV),
OF.gamemodes.team_winner(dV))
return true
end
return false
end
local cL=bz()
if#cL==1 and#OF.gamemodes.still_here()>1 then
OF.gamemodes.finish("@ won.",cL[1].np.name,cL[1].np.name)
return true
elseif#cL==0 then
OF.gamemodes.finish("Everyone went down at once.")
return true
end
return false
end
local function bk()
return bJ[OF.gamemodes.option_now("splash")or bn]
or bJ[bn]
end
local function ai(dl)
local np=gNetworkPlayers[dl]
return np~=nil and np.globalIndex or nil
end
local function bo(c6)
for _,entry in ipairs(OF.util.connected_players())do
if entry.np~=nil and entry.np.globalIndex==c6 then
return entry
end
end
return nil
end
local function de(dm)
local fh=gNetworkPlayers[dm]
return fh~=nil and fh.name or"?"
end
local b8={}
local function aj(bhv,model,x,y,z,fn)
if type(bhv)~="number"or type(model)~="number"then return nil end
local df=OF.slots.spawn_non_sync(bhv,model,x,y,z,fn,true)
if df~=nil and bhv==id_bhvStaticObject then
b8[df]={df.oHomeX,df.oHomeY,df.oHomeZ}
end
return df
end
local function cj(b9,model)
if b9==nil or not OF.util.alive(b9)or b9.activeFlags==0 then
return false
end
local dn=b8[b9]
if dn~=nil and b9.oHomeX==dn[1]and b9.oHomeY==dn[2]
and b9.oHomeZ==dn[3]
and OF.util.optional("obj_has_behavior_id",1,b9,id_bhvStaticObject)~=0 then
return true
end
if not OF.util.asks(OF.shooter,"still_ours")then return false end
return OF.shooter.still_ours(b9,id_bhvStaticObject,model)
end
local function ak(d8,model)
if cj(d8,model)then
OF.util.optional("obj_mark_for_deletion",nil,d8)
end
if d8~=nil then b8[d8]=nil end
end
local function cQ(sound,x,y,z)
if sound==nil then return nil end
if not OF.gamemodes.hears_round()then return nil end
return aj(id_bhvSoundSpawner,E_MODEL_NONE,x,y,z,
function(o)o.oSoundEffectUnkF4=sound end)
end
mode.target.auto=function(n,teams)
return cF(n,teams)
end
function mode.setup(players,ej)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,N)
end
local target=math.floor(tonumber(OF.gamemodes.auto_target(mode,players,
ej or{target=az}))or az)
OF.util.publish(bt,target)
return true
end
mode.presets={
{key="classic",name="Classic",help="the usual round",sets={}},
{key="missile",name="Missile mayhem",help="Missile Bills with a wide splash",
sets={rockets="missile",splash="wide"}},
}
function mode.rejoin_out()return R()end
function mode.late_join(ca)
if R()and OF.gamemodes.state()==OF.gamemodes.ACTIVE then
OF.gamemodes.set_role(ca,aN)
return aN
end
OF.gamemodes.set_role(ca,N)
return N
end
local function ck(list)
local parts={}
for i=1,#list do parts[i]=string.format("%.0f",list[i]or 0)end
return table.concat(parts," ")
end
local function ct(text)
local out={}
if type(text)~="string"then return out end
local i=0
for fi in text:gmatch("%S+")do
i=i+1
out[i]=tonumber(fi)or 0
end
return out
end
local function bL(cR)
if type(cR)~="string"or cR==""then return nil end
local x,y,z,dx,dy,dz,s,turn=cR:match(
"^(%S+) (%S+) (%S+) (%S+) (%S+) (%S+) (%S+) ?(%S*)$")
x,y,z=tonumber(x),tonumber(y),tonumber(z)
dx,dy,dz,s=tonumber(dx),tonumber(dy),tonumber(dz),tonumber(s)
if x==nil or y==nil or z==nil or dx==nil or dy==nil
or dz==nil or s==nil then return nil end
return{x=x,y=y,z=z,dx=dx,dy=dy,dz=dz,serial=s,
turn=tonumber(turn)or 0}
end
mode.read_shot=bL
local function bA(cS)
if type(cS)~="string"or cS==""then return nil end
local x,y,z,s,p,rest=cS:match("^(%S+) (%S+) (%S+) (%S+) (%S+)(.*)$")
x,y,z,s,p=tonumber(x),tonumber(y),tonumber(z),tonumber(s),
tonumber(p)
if x==nil or y==nil or z==nil or s==nil or p==nil then
return nil
end
local cb=tonumber((rest or""):match("^ (%S+)$")or"")
if cb~=nil and cb<0 then cb=nil end
return{x=x,y=y,z=z,serial=s,
power=OF.util.clamp(p,1,bZ),direct=cb}
end
local function cu(cT)
if type(cT)~="string"or cT==""then return nil end
local g,s=cT:match("^(%S+) (%S+)$")
g,s=tonumber(g),tonumber(s)
if g==nil or s==nil then return nil end
return{by=g,serial=s}
end
function mode.pin()
OF.shooter.publish_ffa_points(N)
local here=OF.gamemodes.here_place(0)
if here==nil then
OF.util.publish(aw,nil)
OF.util.publish(aa,nil)
return
end
local list=OF.gamemodes.surveyed_list(here,"points",bj)
if list==nil or#list==0 then
OF.util.publish(aw,nil)
OF.util.publish(aa,nil)
return
end
if#list>bj then
local dg={}
for i=1,bj do dg[i]=list[i]end
list=dg
end
local kept={}
for i=4,#list,4 do kept[#kept+1]=list[i]end
if#kept==0 and#list>0 then kept[1]=list[#list]end
list=kept
local cM={}
for i=1,#list do cM[i]=0 end
if bG()then
for i=1,#list do
if aP[((i-1)%#aP)+1]=="power"then
cM[i]=999999999
end
end
end
ab=cM
OF.util.publish(aw,OF.gamemodes.pack_points(list))
OF.util.publish(aa,ck(cM))
end
mode.leadPin={
keys=function()return{OF.shooter.SPAWN_KEY,aw,aa}end,
take=function()ab=ct(gGlobalSyncTable[aa])or{}end,
}
function mode.team_home(eY)
if not OF.teams.in_play()then return nil end
return dj(eY)
end
function mode.death_place(from)
if OF.teams.in_play()then
return OF.gamemodes.team_respawn(OF.teams.of(0),from,mode)
end
return OF.shooter.ffa_respawn_point()
end
local function bp()
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local row=gPlayerSyncTable[i]
local es=row~=nil and bL(row[aY])or nil
local blast=row~=nil and bA(row[aO])or nil
local et=row~=nil and cu(row[a8])or nil
aD[i]=es~=nil and es.serial or nil
ap[i]=blast~=nil and blast.serial or nil
av[i]=blast~=nil and blast.serial or nil
aE[i]=et~=nil and et.serial or nil
end
b_=true
end
local function bb()
if not b_ then bp()end
end
function mode.on_start()
if OF.util.asks(OF.terrain,"mode_fire")then OF.terrain.mode_fire()end
ax=false
for at=#aR,1,-1 do aR[at]=nil end
aG=0
T=-9999
aS=false
bw=false
aL=false
aq,ay=nil,-9999
aT=0
for k in pairs(ap)do ap[k]=nil end
for k in pairs(aD)do aD[k]=nil end
for k in pairs(av)do av[k]=nil end
for k in pairs(aE)do aE[k]=nil end
for k in pairs(ah)do ah[k]=nil end
for k in pairs(aZ)do aZ[k]=nil end
ad=0
aI=-9999
aJ=-9999
P.grabsHeard,P.powerUp,P.powerDrawn={},{},false
G.drop_marks()
P.runes,P.runesSaid,P.runeHeld,P.runeAskAt=nil,nil,nil,nil
OF.util.publish_row(0,"ofScore",0)
OF.util.publish_row(0,aY,"")
OF.util.publish_row(0,aO,"")
OF.util.publish_row(0,a8,"")
OF.util.publish_row(0,aM,0)
bp()
return true
end
local cl=60
local function c7(m)
if m==nil or m.playerIndex~=0 then return end
if OF.gamemodes.current()~=mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if aU()then return end
if OF.gamemodes.role(0)~=N then return end
ax=true
if aq~=nil and J()-ay<=cA then
aT=aT+1
OF.util.publish_row(0,a8,string.format("%.0f %.0f",
aq,aT))
end
aq,ay=nil,-9999
G.went_down()
bK()
end
OF.gamemodes.hook("rocketarena",HOOK_ON_DEATH,c7)
function mode.knife_hit(c8,data)
local _=data
local m=gMarioStates[0]
if m==nil or aU()then return false end
local by=ai(c8)
if by~=nil then aq,ay=by,J()end
if by~=nil and OF.util.asks(OF.replay,"note_killer")then OF.replay.note_killer(by)end
return OF.util.asks(OF.powerups,"end_them")and OF.powerups.end_them(m,"standing")==true
end
mode.AIM_REACH=ae*bi
mode.AIM_NEAR=120
function mode.aim_point(fL,fM,fN,dx,dy,dz,skip)
skip=math.max(0,skip or 0)
local sx,sy,sz=fL+dx*skip,fM+dy*skip,fN+dz*skip
local bB=mode.AIM_REACH
local tx,ty,tz=sx+dx*bB,sy+dy*bB,sz+dz*bB
local best=bB
local wall=OF.util.optional("collision_find_surface_on_ray",nil,sx,sy,sz,dx*bB,dy*bB,dz*bB)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
tx,ty,tz=wall.hitPos.x,wall.hitPos.y,wall.hitPos.z
local fj,fk,fl=tx-sx,ty-sy,tz-sz
best=math.sqrt(fj*fj+fk*fk+fl*fl)
end
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local o=gMarioStates[i]
if i~=0 and o~=nil and o.pos~=nil and OF.util.can_play(i)then
local fm,by,fo=o.pos.x-sx,o.pos.y+a9-sy,o.pos.z-sz
local a6=fm*dx+by*dy+fo*dz
if a6>0 and a6<best then
local fp,fO,fq=fm-dx*a6,by-dy*a6,fo-dz*a6
if fp*fp+fq*fq<=O*O and math.abs(fO)<=a0*0.6 then
best=a6
tx,ty,tz=sx+dx*a6,sy+dy*a6,sz+dz*a6
end
end
end
end
return tx,ty,tz
end
function mode.aimed_from(mx,my,mz,fs,ft,fu,dx,dy,dz)
local skip=(mx-fs)*dx+(my-ft)*dy+(mz-fu)*dz
local fP,fQ,fR=mode.aim_point(fs,ft,fu,dx,dy,dz,skip)
local ek,el,eo=fP-mx,fQ-my,fR-mz
local l=math.sqrt(ek*ek+el*el+eo*eo)
if l<mode.AIM_NEAR then return dx,dy,dz end
ek,el,eo=ek/l,el/l,eo/l
if ek*dx+el*dy+eo*dz<0.5 then return dx,dy,dz end
return ek,el,eo
end
local function cc(m)
if m==nil or m.playerIndex~=0 then return false end
local pad=m.controller
if pad==nil then return false end
aS=OF.util.has_flag(pad.buttonDown,L_TRIG)
local cU
if OF.util.asks(OF.arms,"fire_held")then
cU=OF.arms.fire_held()
elseif OF.util.asks(OF.input,"aim_held")then
cU=OF.input.aim_held(m,B_BUTTON)
else
cU=OF.util.has_flag(pad.buttonDown,B_BUTTON)
end
local ep=cU and not bw
bw=cU
if not ep then return false end
if J()<T then return false end
if OF.util.asks(OF.shooter,"sprint_blocks")and OF.shooter.sprint_blocks()then return false end
if OF.util.asks(OF.shootmove,"knifing")and(OF.shootmove.knifing()or OF.shootmove.stows(m))then
return false
end
if OF.util.asks(OF.shooter,"actions_held")and OF.shooter.actions_held(m)then return false end
if not OF.util.asks(OF.util,"view_axis")then return false end
local eM,eZ,e_,dx,dy,dz=OF.util.view_axis()
if eM==nil then return false end
T=J()+G.cooldown()
if OF.util.asks(OF.wpnanim,"note_shot")then
OF.wpnanim.note_shot("rocket",G.cooldown())
OF.wpnanim.kick(0,"launcher")
end
if OF.util.asks(OF.shooter,"view_kick")then OF.shooter.view_kick()end
m.invincTimer=0
local bT,bU,bV=eM,eZ,e_
if OF.util.asks(OF.cheats,"muzzle_of")then
bT,bU,bV=OF.cheats.muzzle_of(m,eM,eZ,e_)
end
dx,dy,dz=mode.aimed_from(bT,bU,bV,eM,eZ,e_,dx,dy,dz)
aG=aG+1
table.insert(aR,{ox=bT,oy=bU,oz=bV,
dx=dx,dy=dy,dz=dz,age=0,serial=aG})
OF.util.publish_row(0,aY,string.format(
"%.0f %.0f %.0f %.4f %.4f %.4f %.0f",
bT,bU,bV,dx,dy,dz,aG))
return true
end
local function cm(x,y,z)
local d9=bk().hurt
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local o=gMarioStates[i]
if i~=0 and o~=nil and o.pos~=nil and OF.util.can_play(i)
and OF.gamemodes.role(i)~=aN
and OF.util.optional("is_player_active",0,o)~=0
and(o.invincTimer or 0)<=0
and not(OF.teams.in_play()and OF.teams.same(0,i))then
local dx,dy,dz=o.pos.x-x,o.pos.y-y,o.pos.z-z
if dx*dx+dy*dy+dz*dz<d9*d9 then return true end
end
end
return false
end
local function ea(entry,hx,hy,hz,cV)
if OF.util.asks(OF.panes,"impact")then pcall(OF.panes.impact,hx,hy,hz,"splash",300)end
local power=(aJ>J()or G.mine()=="reach")
and bZ or 1
OF.util.publish_row(0,aO,string.format(
"%.0f %.0f %.0f %.0f %.0f %.0f",
hx,hy,hz,entry.serial,power,cV or-1))
if cm(hx,hy,hz)and OF.util.asks(OF.cheats,"mark_a_hit")then
OF.cheats.mark_a_hit()
end
end
local bg=15
mode.MISSILE_TURN_AT=bg
local function cv(entry)
if entry.turned or(entry.age or 0)~=bg then return nil end
if OF.gamemodes.option_now("rockets")~="missile"then return nil end
entry.turned=true
local best,cd,fv,fw,fx=nil,nil,0,0,0
for _,p in ipairs(OF.util.connected_players())do
local i=p.localIndex
local o=gMarioStates[i]
if i~=0 and o~=nil and o.pos~=nil and OF.util.in_fight(i)
and not(OF.teams.in_play()and OF.teams.same(0,i))then
local dx,dy,dz=o.pos.x-entry.ox,o.pos.y+a9-entry.oy,o.pos.z-entry.oz
local d=dx*dx+dy*dy+dz*dz
if cd==nil or d<cd then
best,cd,fv,fw,fx=i,d,dx,dy,dz
end
end
end
if best==nil or cd<1 then return nil end
local eu=math.sqrt(cd)
entry.dx,entry.dy,entry.dz=fv/eu,fw/eu,fx/eu
OF.util.publish_row(0,aY,string.format(
"%.0f %.0f %.0f %.4f %.4f %.4f %.0f 1",
entry.ox,entry.oy,entry.oz,entry.dx,entry.dy,entry.dz,entry.serial))
return best
end
mode.turn_once=cv
local function bX()
for at=#aR,1,-1 do
local entry=aR[at]
cv(entry)
local ev=entry.ox+entry.dx*ae
local ew=entry.oy+entry.dy*ae
local ex=entry.oz+entry.dz*ae
local e0,e1,e2,dH=ev,ew,ex,false
local dI=nil
local wall=OF.util.optional("collision_find_surface_on_ray",nil,
entry.ox,entry.oy,entry.oz,
ev-entry.ox,ew-entry.oy,ex-entry.oz)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
e0,e1,e2,dH=wall.hitPos.x,wall.hitPos.y,wall.hitPos.z,true
end
if not dH then
local dp=ev-entry.ox
local dq=ew-entry.oy
local dr=ex-entry.oz
local cW=dp*dp+dq*dq+dr*dr
for _,p in ipairs(OF.util.connected_players())do
if not dH and p.localIndex~=0 then
local o=gMarioStates[p.localIndex]
if o~=nil and o.pos~=nil
and OF.util.can_play(p.localIndex)
and OF.gamemodes.role(p.localIndex)~=aN
and OF.util.optional("is_player_active",0,o)~=0 then
local e3=o.pos.y+a9
local t=0
if cW>0 then
local fS=o.pos.x-entry.ox
local fT=e3-entry.oy
local fU=o.pos.z-entry.oz
t=OF.util.clamp(
(fS*dp+fT*dq+fU*dr)
/cW,0,1)
end
local fy=entry.ox+dp*t
local e4=entry.oy+dq*t
local fz=entry.oz+dr*t
local dx=o.pos.x-fy
local dz=o.pos.z-fz
if dx*dx+dz*dz
<=O*O
and e4>=o.pos.y-10
and e4<=o.pos.y+a0 then
e0,e1,e2,dH=fy,e4,fz,true
dI=p.np~=nil and p.np.globalIndex or nil
end
end
end
end
end
entry.age=(entry.age or 0)+1
if dH then
ea(entry,e0,e1,e2,dI)
table.remove(aR,at)
elseif entry.age>=bi then
ea(entry,ev,ew,ex)
table.remove(aR,at)
else
entry.ox,entry.oy,entry.oz=ev,ew,ex
end
end
end
local function cG(m)
local cX=m.action or 0
return OF.util.has_flag(cX,ACT_FLAG_SWIMMING)
or OF.util.has_flag(cX,ACT_FLAG_ON_POLE)
or OF.util.has_flag(cX,ACT_FLAG_HANGING)
end
local function dt(m,fV,by,fW,dJ,e5,own)
if m==nil or m.pos==nil or m.vel==nil then return false end
local dK=bk()
local dx=m.pos.x-fV
local dy=m.pos.y-by
local dz=m.pos.z-fW
local ey=math.sqrt(dx*dx+dy*dy+dz*dz)
if ey>dK.push and not dJ then return false end
if cG(m)then return false end
local du=1-OF.util.clamp(ey/dK.push,0,1)
local cY=OF.util.optional("mario_is_in_air_action",0,m)==0
if dJ or(cY and e5)then
set_mario_action(m,ACT_BACKWARD_AIR_KB,0)
elseif cY then
set_mario_action(m,ACT_FREEFALL,0)
end
local dW=cN+(dS-cN)*du
local eb=dT*du
if own then
dW=bF+(cB-bF)*du
eb=cC*du
aL=true
m.peakHeight=m.pos.y
T=J()
if OF.util.asks(OF.wpnanim,"note_shot")then OF.wpnanim.note_shot("rocket",0)end
end
if(m.vel.y or 0)<dW then m.vel.y=dW end
local eN=math.sqrt(dx*dx+dz*dz)
if eN>1 and m.faceAngle~=nil then
local yaw=math.floor(math.atan(-dx,-dz)*0x8000/math.pi+0.5)
&0xFFFF
m.faceAngle.y=yaw
OF.util.optional("mario_set_forward_vel",nil,m,-eb)
end
return true
end
local function cH(m,fX,by,fY)
local eO=OF.util.clamp(by,m.pos.y,m.pos.y+a0-10)
local dx=m.pos.x-fX
local dy=eO-by
local dz=m.pos.z-fY
return math.sqrt(dx*dx+dy*dy+dz*dz)
end
local function cw(px,py,pz,fZ,by,f_,ec)
local eP=OF.util.clamp(by,py,py+a0-10)
local dx,dy,dz=px-fZ,eP-by,pz-f_
return dx*dx+dy*dy+dz*dz<=ec*ec
end
local function cn(m,blast,dL)
local bC=OF.arms
local e6=(bC~=nil and bC.SLOP or 60)
local speed=0
if m.vel~=nil then
speed=math.sqrt((m.vel.x or 0)^2+(m.vel.y or 0)^2+(m.vel.z or 0)^2)
end
local ed=O+e6+speed*3
if cw(m.pos.x,m.pos.y,m.pos.z,blast.x,blast.y,blast.z,ed)then return true end
if bC==nil or type(bC.trail_at)~="function"or type(bC.rewind_frames)~="function"then
return false
end
local fB=gNetworkPlayers[dL]
local e7=fB~=nil and tonumber(fB.ping)or 0
local ez=type(bC.my_ping)=="function"and bC.my_ping()or 0
for f=1,bC.rewind_frames(e7,ez)do
local t=bC.trail_at(f)
if t~=nil and cw(t.x,t.y,t.z,blast.x,blast.y,blast.z,ed)then return true end
end
return false
end
local function bd(m,blast,a2)
if m==nil or m.pos==nil then return 0,false end
local eA=bk()
local bM=(m.health or 0)-0x40*(m.hurtCounter or 0)
if bM<ba then return 0,false end
local e8=cH(m,blast.x,blast.y,blast.z)
local mine=a2==0
local dX=not mine and OF.teams.in_play()
and OF.teams.same(0,a2)
local me=ai(0)
local eB=not mine and blast.direct~=nil and me~=nil
and blast.direct==me and cn(m,blast,a2)
local dv=eA.hurt
if(blast.power or 1)>1 then dv=dv*c4 end
local a7=0
if not mine and not dX and(m.invincTimer or 0)<=0
and(eB or e8<dv)then
a7=math.floor((bM-ba)/0x40)+1
end
local ce=a7>0 and bM-0x40*a7<ba
if not mine and not dX and a7>0 then
local by=ai(a2)
if by~=nil then aq,ay=by,J()end
end
if a7>0 then
m.hurtCounter=(m.hurtCounter or 0)+a7
if ce then m.health=math.min(m.health or 0,ba-1)end
if CHAR_SOUND_ATTACKED~=nil then
OF.util.optional("play_character_sound",nil,m,CHAR_SOUND_ATTACKED)
end
end
local eC=ce and OF.util.asks(OF.powerups,"end_them")
and OF.powerups.end_them(m,"standing")==true
local dM=false
if not eC then
dM=dt(m,blast.x,blast.y,blast.z,ce,a7>0,
mine)
end
if not mine and not dX and(a7>0 or dM)then
local by=ai(a2)
if by~=nil then aq,ay=by,J()end
if by~=nil and OF.util.asks(OF.replay,"note_killer")then
OF.replay.note_killer(by)
end
end
return a7,ce
end
local function cf(m)
bb()
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local row=gPlayerSyncTable[i]
local blast=row~=nil and bA(row[aO])or nil
if blast==nil then
ap[i]=nil
elseif ap[i]~=blast.serial then
ap[i]=blast.serial
bd(m,blast,i)
end
end
end
local function bl(e9,serial)
return tostring(e9)..":"..tostring(serial)
end
local function aF(key)
local eV=pictures[key]
if eV~=nil then ak(eV.obj,E_MODEL_BULLET_BILL)end
pictures[key]=nil
end
local a_=0
local function co(dY,U)
local cx=aj(id_bhvStaticObject,E_MODEL_BULLET_BILL,
U.x,U.y,U.z,nil)
if cx~=nil and OF.util.asks(OF.replay,"watch")then
a_=a_%12+1
OF.replay.watch("rocket"..a_,cx,E_MODEL_BULLET_BILL)
end
if cx~=nil then
OF.util.optional("obj_scale",nil,cx,c2)
local yaw=math.floor(math.atan(U.dx,U.dz)*0x8000/math.pi
+0.5)&0xFFFF
local eQ=math.sqrt(U.dx*U.dx+U.dz*U.dz)
local eR=math.floor(math.atan(-U.dy,eQ)*0x8000/math.pi
+0.5)&0xFFFF
cx.oFaceAngleYaw,cx.oMoveAngleYaw=yaw,yaw
cx.oFaceAnglePitch=eR
end
local gx,gy,gz=0,0,0
if dY==0 and OF.util.asks(OF.shooter,"fps_on")and OF.shooter.fps_on()
and OF.util.asks(OF.shooter,"fps_tip_world")then
local fC,f0,f1=OF.shooter.fps_tip_world()
if fC~=nil then gx,gy,gz=fC-U.x,f0-U.y,f1-U.z end
end
pictures[bl(dY,U.serial)]={obj=cx,seat=dY,
gx=gx,gy=gy,gz=gz,
serial=U.serial,
x=U.x,y=U.y,z=U.z,
dx=U.dx,dy=U.dy,dz=U.dz,age=0,stopped=false}
cQ(SOUND_OBJ_SNUFIT_SHOOT,U.x,U.y,U.z)
aj(id_bhvBobombFuseSmoke,E_MODEL_SMOKE,U.x,U.y-a4,U.z,nil)
end
local function bY(a5,f2,f3,f4)
if a5.seat==nil or a5.seat==0 or a5.hitMe then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if not OF.util.can_play(0)then return false end
if aU()then return false end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return false end
if OF.util.optional("is_player_active",1,m)==0 then return false end
if(m.invincTimer or 0)>0 then return false end
if OF.teams.in_play()and OF.teams.same(0,a5.seat)then return false end
local dw,dA,dB=f2-a5.x,f3-a5.y,f4-a5.z
local cZ=dw*dw+dA*dA+dB*dB
local fa=m.pos.y+a9
local t=0
if cZ>0 then
t=OF.util.clamp(((m.pos.x-a5.x)*dw+(fa-a5.y)*dA
+(m.pos.z-a5.z)*dB)/cZ,0,1)
end
local fD,fc,fE=a5.x+dw*t,a5.y+dA*t,a5.z+dB*t
local dx,dz=m.pos.x-fD,m.pos.z-fE
if dx*dx+dz*dz>O*O then return false end
if fc<m.pos.y-10 or fc>m.pos.y+a0 then return false end
a5.hitMe=true
local _,eD=bd(m,{x=fD,y=fc,z=fE,
serial=a5.serial,power=1,direct=ai(0)},a5.seat)
return eD
end
local bq=900
function mode.hear_incoming(bH)
if bH.warned or bH.stopped or bH.seat==nil or bH.seat==0 then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if not OF.util.can_play(0)then return false end
if OF.teams.in_play()and OF.teams.same(0,bH.seat)then return false end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return false end
local dx,dy,dz=m.pos.x-bH.x,m.pos.y+a9-bH.y,m.pos.z-bH.z
if dx*dx+dy*dy+dz*dz>bq*bq then return false end
if dx*bH.dx+dy*bH.dy+dz*bH.dz<=0 then return false end
bH.warned=true
OF.gamemodes.cue("hazard")
return true
end
local dZ=900
local function b0()
for key,X in pairs(pictures)do
X.age=X.age+1
if X.age>bi+30 then
aF(key)
elseif not X.stopped then
local nx=X.x+X.dx*ae
local ny=X.y+X.dy*ae
local nz=X.z+X.dz*ae
local wall=OF.util.optional("collision_find_surface_on_ray",nil,
X.x,X.y,X.z,nx-X.x,ny-X.y,nz-X.z)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
nx,ny,nz=wall.hitPos.x,wall.hitPos.y,wall.hitPos.z
X.stopped=true
end
mode.hear_incoming(X)
bY(X,nx,ny,nz)
local ox,oy,oz=X.x,X.y,X.z
X.x,X.y,X.z=nx,ny,nz
if X.age==1 then nx,ny,nz=ox,oy,oz end
local ee=X.obj
local k=0
if X.gx~=nil and(X.gx~=0 or X.gy~=0 or X.gz~=0)then
k=math.max(0,1-X.age*ae/dZ)
end
local fF,fG,fH=nx+(X.gx or 0)*k,ny+(X.gy or 0)*k,
nz+(X.gz or 0)*k
if cj(ee,E_MODEL_BULLET_BILL)then
ee.oPosX,ee.oPosY,ee.oPosZ=fF,fG,fH
end
if X.age%c3==0 then
aj(id_bhvBobombFuseSmoke,E_MODEL_SMOKE,
fF,fG-a4,fH,nil)
end
end
end
end
local function eq(x,y,z)
local dN=aj(id_bhvStaticObject,E_MODEL_EXPLOSION,x,y,z,nil)
if dN~=nil then
OF.util.optional("obj_set_billboard",nil,dN)
dN.oAnimState=0
OF.util.optional("obj_scale",nil,dN,1.5)
table.insert(aH,{obj=dN,age=0,x=x,y=y,z=z})
end
cQ(SOUND_GENERAL2_BOBOMB_EXPLOSION,x,y,z)
end
local function cp()
for at=#aH,1,-1 do
local bD=aH[at]
bD.age=bD.age+1
local ef=bD.obj
if bD.age>=c5 or not cj(ef,E_MODEL_EXPLOSION)then
ak(ef,E_MODEL_EXPLOSION)
aj(id_bhvBobombBullyDeathSmoke,E_MODEL_SMOKE,
bD.x,bD.y,bD.z,nil)
table.remove(aH,at)
else
ef.oAnimState=bD.age
OF.util.optional("obj_scale",nil,ef,1.5+bD.age/6)
end
end
end
local function aX()
bb()
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local row=gPlayerSyncTable[i]
local aV=row~=nil and bL(row[aY])or nil
if aV==nil then
aD[i]=nil
elseif aD[i]~=aV.serial then
aD[i]=aV.serial
co(i,aV)
elseif aV.turn>0 then
local bI=pictures[bl(i,aV.serial)]
if bI~=nil and not bI.turned then
bI.turned=true
bI.x,bI.y,bI.z=aV.x,aV.y,aV.z
bI.dx,bI.dy,bI.dz=aV.dx,aV.dy,aV.dz
if cj(bI.obj,E_MODEL_BULLET_BILL)then
local yaw=math.floor(math.atan(aV.dx,aV.dz)*0x8000/math.pi+0.5)&0xFFFF
bI.obj.oFaceAngleYaw,bI.obj.oMoveAngleYaw=yaw,yaw
end
end
end
local blast=row~=nil and bA(row[aO])or nil
if blast==nil then
av[i]=nil
elseif av[i]~=blast.serial then
av[i]=blast.serial
if not OF.util.can_play(0)then ap[i]=blast.serial end
aF(bl(i,blast.serial))
eq(blast.x,blast.y,blast.z)
end
end
end
local function b1()
bb()
local eE=OF.gamemodes.state()==OF.gamemodes.ACTIVE
local me=ai(0)
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local row=gPlayerSyncTable[i]
local cq=row~=nil and cu(row[a8])or nil
if cq==nil then
aE[i]=nil
elseif aE[i]~=cq.serial then
aE[i]=cq.serial
local bN=bo(cq.by)
local dC=bN~=nil and de(bN.localIndex)
or"?"
if i==0 then
local card,who=OF.shooter.death_card("rocket",bN~=nil
and gNetworkPlayers[bN.localIndex]~=nil
and gNetworkPlayers[bN.localIndex].name or dC)
OF.notify.show(card,"bad",nil,who)
elseif me~=nil and cq.by==me then
OF.notify.show(OF.lang.fill("You got @",de(i)),"good")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal","+1",nil,{tone="good"})
end
end
if eE and i~=0 and me~=nil and cq.by==me
and not(OF.teams.in_play()and OF.teams.same(0,i))then
OF.util.publish_row(0,"ofScore",bu(0)+1)
OF.gamemodes.cue("good")
OF.shooter.medal(ai(i),false)
if OF.util.asks(OF.lobbytalk,"feed_globals")then
OF.lobbytalk.feed_globals(me,ai(i))
end
end
end
end
end
local function aA(index)
return aP[((index-1)%#aP)+1]
end
local function br(index)
local kind=aA(index)
if kind=="power"then return cE end
return cD
end
local cI={
speed=function()return E_MODEL_KOOPA_SHELL end,
power=function()return E_MODEL_BLACK_BOBOMB end,
}
local function ao()
local text=gGlobalSyncTable[aw]
if type(text)~="string"or text==""then
aB,al=nil,nil
return nil
end
if text==aB then return al end
aB=text
al=OF.gamemodes.unpack_points(text)
if al[1]==nil then al=nil end
return al
end
local c_,bh=false,nil
local function bf()
local text=gGlobalSyncTable[aa]
if bh~=nil and text==c_ then return bh end
c_,bh=text,ct(text)
return bh
end
local function bO(word)
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t(word),nil,{tone="good"})
end
end
local function c9(m,kind,now)
if kind=="power"then
aJ=now+ci
bO("WIDER BLAST")
else
aI=now+ch
bO("SPEED")
end
return true
end
local function cJ(m)
if not bx()then return end
local points=ao()
if points==nil then return end
if(m.health or 0)-0x40*(m.hurtCounter or 0)<ba then return end
local eS=bf()
local now=J()
for i,d_ in ipairs(points)do
local dO=now>=(eS[i]or 0)
local da=now>=(ah[i]or 0)
if dO and da then
local dx=m.pos.x-d_.x
local dy=m.pos.y-d_.y
local dz=m.pos.z-d_.z
if dx*dx+dy*dy+dz*dz<=aC*aC
and c9(m,aA(i),now)then
ah[i]=now+br(i)
ad=ad+1
OF.util.publish_row(0,aM,ad*10+(i-1))
end
end
end
end
local function c0()
local points=ao()
if points==nil then return end
local now=J()
local changed=false
for _,entry in ipairs(OF.util.connected_players())do
local row=gPlayerSyncTable[entry.localIndex]
local v=row~=nil and row[aM]or 0
if type(v)=="number"and v~=(aZ[entry.localIndex]or 0)then
aZ[entry.localIndex]=v
local eg=(v%10)+1
if v<=0 then
elseif v%10>=am.grab then
if G.settle(entry.localIndex,v%10,now)then
G.say()
end
elseif points[eg]~=nil and now>=(ab[eg]or 0)then
ab[eg]=now+br(eg)
changed=true
end
end
end
if changed then
OF.util.publish(aa,ck(ab))
end
end
function G.on()
return OF.gamemodes.option_is("runes","on")and not R()
end
function G.read(text)
local list={}
if type(text)~="string"then return list end
local k=0
for eW in text:gmatch("%S+")do
k=k+1
local g=eW:match("^@(%d+)$")
if g~=nil then
list[k]={holder=tonumber(g)}
else
local x,y,z=eW:match("^(%-?%d+),(%-?%d+),(%-?%d+)$")
if x~=nil then
list[k]={x=tonumber(x),y=tonumber(y),z=tonumber(z)}
end
end
end
return list
end
function G.pack(list)
local out={}
for k=1,#am.kinds do
local r=list[k]
if r==nil then
out[k]="-"
elseif r.holder~=nil then
out[k]="@"..string.format("%.0f",r.holder)
else
out[k]=string.format("%.0f,%.0f,%.0f",r.x,r.y,r.z)
end
end
return table.concat(out," ")
end
function G.mine()
if not G.on()then return nil end
local me=ai(0)
if me==nil then return nil end
for k,r in pairs(G.read(gGlobalSyncTable[am.key]))do
if r.holder==me then return am.kinds[k]end
end
return nil
end
function G.cooldown()
if G.mine()=="haste"then return am.haste end
return b5
end
local function bP()
local points=ao()
if points==nil then return nil end
local d0=points[math.random(1,#points)]
return{x=d0.x,y=d0.y,z=d0.z}
end
function G.settle(cg,fI,now)
if not G.on()or P.runes==nil then return false end
local g=ai(cg)
local o=gMarioStates[cg]
if g==nil or o==nil or o.pos==nil then return false end
local carries=nil
for k,r in pairs(P.runes)do
if r.holder==g then carries=k end
end
if fI==am.drop then
if carries==nil then return false end
P.runes[carries]={x=o.pos.x,y=o.pos.y,z=o.pos.z,at=now}
return true
end
if carries~=nil then return false end
local best,eh=nil,(aC*am.slack)^2
for k,r in pairs(P.runes)do
if r.holder==nil then
local dx,dy,dz=o.pos.x-r.x,o.pos.y-r.y,o.pos.z-r.z
local d=dx*dx+dy*dy+dz*dz
if d<=eh then best,eh=k,d end
end
end
if best==nil then return false end
P.runes[best]={holder=g}
return true
end
function G.say()
local line=G.pack(P.runes)
if P.runesSaid~=line then
P.runesSaid=line
OF.util.publish(am.key,line)
end
end
function G.host(now)
if not G.on()then return end
local changed=false
if P.runes==nil then
local bE=gGlobalSyncTable[am.key]
if type(bE)=="string"and bE~=""then
P.runes=G.read(bE)
P.runesSaid=bE
for _,r in pairs(P.runes)do r.at=now end
else
if ao()==nil then return end
P.runes={}
for k=1,#am.kinds do
local d1=bP()
if d1~=nil then d1.at=now end
P.runes[k]=d1
end
changed=true
end
end
for k=1,#am.kinds do
local r=P.runes[k]
if r~=nil and r.holder~=nil then
local entry=bo(r.holder)
local o=entry and gMarioStates[entry.localIndex]
if entry==nil or o==nil or o.pos==nil then
local d2=bP()
if d2~=nil then d2.at=now end
P.runes[k]=d2
changed=true
elseif(o.health or 0)<ba or OF.shooter.dying(o)then
P.runes[k]={x=o.pos.x,y=o.pos.y,z=o.pos.z,at=now}
changed=true
end
elseif r~=nil and now-(r.at or now)>=am.idle then
local d3=bP()
if d3~=nil then
d3.at=now
P.runes[k]=d3
changed=true
end
end
end
if changed then G.say()end
end
function G.watch(m)
if not G.on()then return end
local mine=G.mine()
if mine~=P.runeHeld then
P.runeHeld=mine
if mine~=nil and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",string.upper(OF.lang.t(G.word(mine))),nil,{tone="good"})
end
end
if mine~=nil then return end
if(m.health or 0)-0x40*(m.hurtCounter or 0)<ba then return end
local now=J()
if now<(P.runeAskAt or-9999)then return end
for _,r in pairs(G.read(gGlobalSyncTable[am.key]))do
if r.holder==nil then
local dx,dy,dz=m.pos.x-r.x,m.pos.y-r.y,m.pos.z-r.z
if dx*dx+dy*dy+dz*dz<=aC*aC then
P.runeAskAt=now+am.ask
ad=ad+1
OF.util.publish_row(0,aM,ad*10+am.grab)
return
end
end
end
end
function G.went_down()
if G.mine()==nil then return end
ad=ad+1
OF.util.publish_row(0,aM,ad*10+am.drop)
end
local db={
haste=function()return E_MODEL_MARIOS_WING_CAP end,
reach=function()return E_MODEL_MARIOS_METAL_CAP end,
}
function G.drop_marks()
for k,fJ in pairs(P.runeMarks or{})do
ak(fJ,(P.runeModel or{})[k])
end
P.runeMarks,P.runeModel={},{}
end
function G.draw()
if not G.on()then
if next(P.runeMarks or{})~=nil then G.drop_marks()end
return
end
P.runeMarks=P.runeMarks or{}
P.runeModel=P.runeModel or{}
local now=J()
local list=G.read(gGlobalSyncTable[am.key])
for k=1,#am.kinds do
local r=list[k]
local bQ=P.runeMarks[k]
if r~=nil and r.holder==nil then
if not cj(bQ,P.runeModel[k])then
local model=db[am.kinds[k]]()
bQ=aj(id_bhvStaticObject,model,r.x,
r.y+am.lift,r.z,nil)
P.runeMarks[k],P.runeModel[k]=bQ,model
end
if bQ~=nil then
if OF.util.asks(OF.gravplanet,"stand_on")then
OF.gravplanet.stand_on(bQ,r.x,r.y,r.z,am.lift+10*math.sin(now/8),
(now*0x400)&0xFFFF)
else
bQ.oPosX,bQ.oPosZ=r.x,r.z
bQ.oFaceAngleYaw=(now*0x400)&0xFFFF
bQ.oPosY=r.y+am.lift+10*math.sin(now/8)
end
end
elseif bQ~=nil then
ak(bQ,P.runeModel[k])
P.runeMarks[k],P.runeModel[k]=nil,nil
end
end
end
mode.runes=G
mode.take_a_blast=function(m,blast,dP)return bd(m,blast,dP)end
function mode.rocket_ready_at(eX)
if eX~=nil then T=eX end
return T
end
local function bs()
return bG()and bx()
end
local function b2(now)
if not bs()then return false end
local d4=false
for i=1,#ab do
if aA(i)=="power"then
ab[i]=now+b6
+30*math.random(-a1,a1)
d4=true
end
end
if d4 then OF.util.publish(aa,ck(ab))end
return d4
end
local function dc(m,d5,cy)
if m==nil or m.pos==nil or m.faceAngle==nil then return false end
if cy==0 then return false end
if OF.teams.in_play()and OF.teams.same(0,cy)then return false end
if aU()or not OF.util.can_play(0)then return false end
local dx,dz=d5.x-m.pos.x,d5.z-m.pos.z
local dy=d5.y-m.pos.y
local fd=math.sqrt(dx*dx+dy*dy+dz*dz)
if fd>cO then return false end
local eF=math.sqrt(dx*dx+dz*dz)
if eF<1 then return true end
local yaw=(m.faceAngle.y or 0)*math.pi/0x8000
local eG=(math.sin(yaw)*dx+math.cos(yaw)*dz)/eF
return eG>=dh
end
function mode.hear_the_power()
local cr=nil
if not bs()then return cr end
local points=ao()
if points==nil then return cr end
local eT=bf()
local now=J()
local ei=OF.gamemodes.hears_round()
for i in ipairs(points)do
if aA(i)=="power"then
local up=now>=(eT[i]or 0)
if up and P.powerUp[i]==false and ei then
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("WIDER BLAST"),OF.lang.t("On the map"))
else
OF.gamemodes.cue("hazard")
end
cr="up"
end
P.powerUp[i]=up
end
end
for _,entry in ipairs(OF.util.connected_players())do
local cs=entry.localIndex
local row=gPlayerSyncTable[cs]
local v=row~=nil and row[aM]or nil
if type(v)~="number"then v=0 end
local was=P.grabsHeard[cs]
P.grabsHeard[cs]=v
if was~=nil and v~=was and v>0 then
local eH=(v%10)+1
if points[eH]~=nil and aA(eH)=="power"and ei then
if OF.util.asks(OF.hud,"banner")and cs~=0 then
OF.hud.banner("objective",OF.lang.t("WIDER BLAST TAKEN"),nil,
{side=OF.teams.in_play()and OF.teams.same(0,cs)and"us"or"them"})
end
cr="taken"
if dc(gMarioStates[0],points[eH],cs)then
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("DENIED"),nil,{tone="bad"})
end
OF.gamemodes.cue("bad")
cr="denied"
end
end
end
end
return cr
end
local function ag(index)
ak(markers[index],aK[index])
markers[index]=nil
aK[index]=nil
end
local function cK()
if not bx()then
for index in pairs(markers)do ag(index)end
return
end
local points=ao()
if points==nil then
for index in pairs(markers)do ag(index)end
return
end
local eU=bf()
local now=J()
local wanted={}
for i,b3 in ipairs(points)do
local dQ=now>=(eU[i]or 0)
local dd=now>=(ah[i]or 0)
if dQ and dd then
wanted[i]=true
local cz=markers[i]
if not cj(cz,aK[i])then
local model=cI[aA(i)]()
cz=aj(id_bhvStaticObject,model,b3.x,
b3.y+60,b3.z,nil)
markers[i]=cz
aK[i]=model
end
if cz~=nil then
if OF.util.asks(OF.gravplanet,"stand_on")then
OF.gravplanet.stand_on(cz,b3.x,b3.y,b3.z,60+12*math.sin(now/10),
(now*0x300)&0xFFFF)
else
cz.oFaceAngleYaw=(now*0x300)&0xFFFF
cz.oPosY=b3.y+60+12*math.sin(now/10)
end
if aK[i]==E_MODEL_BLACK_BOBOMB
and OF.util.asks(OF.gamemodes,"pose_bobomb")then
OF.gamemodes.pose_bobomb(cz,OF.gamemodes.BOBOMB_WALK)
end
end
end
end
for index in pairs(markers)do
if not wanted[index]then ag(index)end
end
end
function mode.scenery()
if not OF.util.round_screen()then
for key in pairs(pictures)do aF(key)end
for at=#aH,1,-1 do
ak(aH[at].obj,E_MODEL_EXPLOSION)
aH[at]=nil
end
for index in pairs(markers)do ag(index)end
if next(P.runeMarks or{})~=nil then G.drop_marks()end
return
end
mode.hear_the_power()
aX()
b0()
cp()
b1()
cK()
G.draw()
end
function mode.update()
a3()
local m=gMarioStates[0]
if m==nil then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if aU()then return end
if not OF.util.can_play(0)then return end
if ax then
local group=OF.util.action_group(m.action)
if group~=OF.util.action_group(ACT_GROUP_CUTSCENE)then
ax=false
m.invincTimer=cl
end
end
if aI>J()and OF.util.asks(OF.util,"speed_up")then
if m.action==ACT_WALKING then
OF.util.speed_up(m,math.min(dG,
(m.forwardVel or 0)*bW))
end
end
if OF.util.optional("mario_is_in_air_action",0,m)~=0 then
m.peakHeight=m.pos.y
else
aL=false
end
G.watch(m)
cc(m)
bX()
cf(m)
cJ(m)
end
function mode.host_update()
a3()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
G.host(J())
c0()
if not P.powerDrawn then
P.powerDrawn=true
b2(J())
end
if R()then
cP()
return
end
local target=aQ()
if OF.teams.in_play()then
local top=0
for _,fe in ipairs(OF.teams.LIST)do
top=math.max(top,OF.teams.score(fe.key)or 0)
end
if top>=target then
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner(OF.teams.leader()))
end
return
end
local eI=OF.gamemodes.first_home(OF.gamemodes.with_role(N),
function(entry)return bu(entry.localIndex)>=target end)
if eI~=nil then
OF.gamemodes.finish_home(eI,"@ won with @ kills.",
"@ players reached @ kills at once and share the win.",tostring(target))
end
end
function mode.still_winnable()
if R()then return#bz()>=1 end
return#OF.gamemodes.with_role(N)>=2
end
local function b4()
if OF.teams.in_play()then
local left={}
for _,ff in ipairs(OF.teams.LIST)do left[ff.key]=0 end
for _,entry in ipairs(bz())do
local d6=OF.teams.of(entry.localIndex)
if left[d6]~=nil then left[d6]=left[d6]+1 end
end
OF.gamemodes.finish(OF.teams.result_text(left),
OF.gamemodes.team_winner(OF.teams.leader(left)))
return
end
local best,names=OF.gamemodes.best_of(bz(),
function(entry)return bu(entry.localIndex)end)
if best==nil then
OF.gamemodes.finish("Nobody won.")
elseif#names>1 then
OF.gamemodes.finish("Time - a draw among the players still in.")
else
OF.gamemodes.finish((best==1 and"@ won with 1 kill."or"@ won with @ kills."),names[1],names[1],
tostring(best))
end
end
function mode.on_timeout()
if R()then
b4()
return
end
if OF.teams.in_play()then
OF.gamemodes.finish(OF.teams.result_text(),
OF.gamemodes.team_winner(OF.teams.leader()))
return
end
local best,names=OF.gamemodes.best_of(
OF.gamemodes.with_role(N),
function(entry)return bu(entry.localIndex)end)
if best==nil or best<=0 then
OF.gamemodes.finish("Nobody landed a kill.")
elseif#names>1 then
OF.gamemodes.finish((best==1 and"Time - a draw at 1 kill."or"Time - a draw at @ kills."),nil,tostring(best))
else
OF.gamemodes.finish((best==1 and"@ won with 1 kill."or"@ won with @ kills."),names[1],names[1],
tostring(best))
end
end
function mode.terms()
if OF.gamemodes.option_showing(mode.key,"play")=="arena"then
if OF.teams.in_play()then
return OF.lang.t("one life each - the last side standing wins")
end
return OF.lang.t("one life each - the last one standing wins")
end
return OF.lang.fill(
"splash and rocket jumps - first to @ kills",
tostring(aQ()))
end
function mode.rocket_cross_wanted(dD)
if dD==nil then dD=aS end
if OF.util.menu_has_screen()then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or not OF.util.can_play(0)then return false end
if aU()then return false end
if not dD then return true end
return not(OF.util.asks(OF.shooter,"fps_on")and OF.shooter.fps_on())
end
function mode.hud()
if mode.rocket_cross_wanted()then
djui_hud_set_resolution(RESOLUTION_DJUI)
local bR=djui_hud_get_screen_width()/2
local bS=djui_hud_get_screen_height()/2
djui_hud_set_color(0,0,0,120)
djui_hud_render_rect(bR-2,bS-9,4,8)
djui_hud_render_rect(bR-2,bS+1,4,8)
djui_hud_render_rect(bR-9,bS-2,8,4)
djui_hud_render_rect(bR+1,bS-2,8,4)
local fg=J()<T
if fg then djui_hud_set_color(230,90,70,210)else djui_hud_set_color(255,255,255,220)end
djui_hud_render_rect(bR-1,bS-8,2,6)
djui_hud_render_rect(bR-1,bS+2,2,6)
djui_hud_render_rect(bR-8,bS-1,6,2)
djui_hud_render_rect(bR+2,bS-1,6,2)
end
a3()
if aU()then return end
if not OF.util.asks(OF.hud,"state_line")then return end
local dE=OF.hud.state_line
local now=J()
if aJ>now then
dE("power",OF.lang.t("Wider blast"),{prio=60,tone="warn",
figure=math.ceil((aJ-now)/30)})
end
if aI>now then
dE("boost",OF.lang.t("Speed"),{prio=55,tone="cold",
figure=math.ceil((aI-now)/30)})
end
local eJ=G.mine()
if eJ~=nil then
dE("rune",OF.lang.t(G.word(eJ)),{prio=20,tone="good"})
end
end
function G.word(kind)
if kind=="haste"then return"Rapid fire"end
return"Reach"
end
function mode.out_cause()return"One life in this round"end
function mode.cluster()
if not(OF.util.asks(OF.teams,"in_play")and OF.teams.in_play())then return nil end
local count=R()and OF.gamemodes.side_still_in
or function(key)return OF.teams.score(key)end
local out=OF.gamemodes.side_cluster(count,not R()and aQ()or nil)
if OF.util.asks(OF.shooter,"with_pips")then return OF.shooter.with_pips(out)end
return out
end
function mode.before_mario_update(m)
if not aU()then return end
OF.gamemodes.set_ghost(true)
end
function mode.may_attack(d7,eK)
local _=d7
local _v=eK
return false
end
function mode.pauseControls()
return OF.shooter.kit_controls(mode,"Fire a rocket - at your feet, a rocket jump")
end
function mode.standing(dF)
if OF.gamemodes.role(dF)==aN then return"OUT"end
return nil
end
function mode.cleanup()
mode.resultsBy=nil
for key in pairs(pictures)do aF(key)end
for at=#aH,1,-1 do
ak(aH[at].obj,E_MODEL_EXPLOSION)
aH[at]=nil
end
for index in pairs(markers)do ag(index)end
for at=#aR,1,-1 do aR[at]=nil end
if OF.util.is_host()then
OF.util.publish(bt,nil)
OF.util.publish("ofM_ShootAt",nil)
OF.util.publish(aw,nil)
OF.util.publish(aa,nil)
OF.util.publish(am.key,nil)
end
ax=false
aG=0
T=-9999
aS=false
bw=false
aL=false
aI=-9999
aJ=-9999
aq,ay=nil,-9999
aT=0
for k in pairs(ap)do ap[k]=nil end
for k in pairs(aD)do aD[k]=nil end
for k in pairs(av)do av[k]=nil end
for k in pairs(aE)do aE[k]=nil end
for k in pairs(ah)do ah[k]=nil end
for k in pairs(aZ)do aZ[k]=nil end
ab={}
aB,al=nil,nil
b_=false
P.grabsHeard,P.powerUp,P.powerDrawn={},{},false
G.drop_marks()
P.runes,P.runesSaid,P.runeHeld,P.runeAskAt=nil,nil,nil,nil
OF.util.publish_row(0,aY,nil)
OF.util.publish_row(0,aO,nil)
OF.util.publish_row(0,a8,nil)
OF.util.publish_row(0,aM,nil)
return true
end
function mode.forget_the_pictures()
local aW=0
for key in pairs(pictures)do
aF(key)
aW=aW+1
end
for at=#aH,1,-1 do
ak(aH[at].obj,E_MODEL_EXPLOSION)
aH[at]=nil
aW=aW+1
end
for index in pairs(markers)do
ag(index)
aW=aW+1
end
for _ in pairs(P.runeMarks or{})do aW=aW+1 end
G.drop_marks()
for fK in pairs(b8)do b8[fK]=nil end
return aW
end
OF.gamemodes.hook("rocketarena",HOOK_ON_LEVEL_INIT,function()mode.forget_the_pictures()end)
OF.gamemodes.hook("rocketarena",HOOK_ON_WARP,function()mode.forget_the_pictures()end)
mode.target_now=aQ
mode.options=mode.options or{}
mode.options[#mode.options+1]=OF.gamemodes.SIDES_ROW
OF.gamemodes.options_changed()
mode.contract={
syncKeys={"ofM_RktPickAt","ofM_RktPickPts","ofM_RktRunes","ofM_RktTarget"},
death="fake",
respawn="team",
late="play",
leaves=function(i,why)return i,why end,
endStats={"Kills","Deaths"},
controls={
{button="R",text="Fire a rocket"},
{button="L",text="Aim"},
},
rules="Any rocket hit kills, direct or splash. Fire at your feet to rocket jump. First to the count wins.",
}
function mode.end_stat(key,i)
if key=="Kills"then return OF.util.score(i)end
if key=="Deaths"then return OF.gamemodes.deaths_of(i)end
return nil
end
OF.gamemodes.register(mode)
