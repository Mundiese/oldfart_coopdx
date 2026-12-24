OF=OF or{}
local N="running"
local PLACES={
empty={x=0,y=0,z=0},
}
local aW={"empty"}
local br=3
local bD=20
local bs=2
local ap=0.5
local bf=4
local aO,bl,bg=1500,60,2400
local ay=3
local aS=3
local ah=37*aS+37
local aP,a2=-40,80*aS
local aX=160+60
local bq=50
local aD=3
local aY=450
local aq="mrclaim"
local aE="ofM_MrAt"
local aM="ofM_MrBig"
local a1="ofM_MrGot"
local a3={"ofM_MrAt","ofM_MrBig","ofM_MrGot"}
local O={}
local X={}
local R=0
local G=nil
local T={}
local ab=false
local U=nil
local aF=-99
local J=nil
local aw=-1
local aG=false
local gate=nil
local ad=nil
local aC,am=nil,nil
local bt="0123456789abcdefghijklmnopqrstuvwxyz"
local function bH(n,width)
n=math.floor(n)
if n<0 then n=0 end
local out=""
for _=1,width do
local d=n%36
out=string.sub(bt,d+1,d+1)..out
n=math.floor(n/36)
end
return out
end
local function bu(text)
return tonumber(text,36)or 0
end
local function aH(players)
return math.max(1,math.ceil(math.max(players or 0,1)/bf))
end
local function aU(players)
return math.min(aO+bl*math.max(players or 0,0),bg)
end
local function aQ(a4)
local row=gPlayerSyncTable[a4]
return math.floor((row~=nil and tonumber(row.ofScore))or 0)
end
local function ae()
return OF.gamemodes.with_role(N)
end
local function field()
local at=gGlobalSyncTable[aE]
if type(at)~="string"then return nil end
local key,_,_,r=string.match(at,"^(%S+) (%-?%d+) (%-?%d+) (%d+)$")
local place=key~=nil and PLACES[key]or nil
if place==nil then return nil end
return{x=place.x,y=place.y,z=place.z,r=tonumber(r)or aO}
end
local function a5()
local f=field()
if f==nil then return nil end
local at=gGlobalSyncTable[aE]
local _,level,area=string.match(at,"^(%S+) (%-?%d+) (%-?%d+)")
return{x=f.x,y=f.y,z=f.z,r=f.r,
level=tonumber(level),area=tonumber(area)}
end
local function aN(a6)
local at=gGlobalSyncTable[aE]
local bI=gNetworkPlayers[a6 or 0]
if type(at)~="string"or bI==nil then return false end
local _,level,area=string.match(at,"^(%S+) (%-?%d+) (%-?%d+)")
return level~=nil and bI.currLevelNum==tonumber(level)
and bI.currAreaIndex==tonumber(area)
end
local function turn()
local text=gGlobalSyncTable[aM]
if type(text)~="string"then return nil end
local serial,bJ,finish,list=string.match(text,"^(%d+) (%d+) (%d+) ([%d%.]*)$")
if serial==nil then return nil end
local bh,count={},0
for g in string.gmatch(list,"%d+")do
bh[tonumber(g)]=true
count=count+1
end
return{serial=tonumber(serial),grow=tonumber(bJ)/10,
finish=tonumber(finish)/10,giants=bh,count=count}
end
local function P(bT,az)
return bT~=nil and az~=nil and bT.giants[az]==true
end
local function ag(bK,t)
return bK~=nil and t>=bK.grow and t<bK.finish
end
local function aa()
local out={}
for g=0,15 do out[#out+1]=bH(math.min(T[g]or 0,1295),2)end
OF.util.publish(a1,table.concat(out))
end
local function aI(aA)
local text=gGlobalSyncTable[a1]
if type(text)~="string"or aA==nil then return 0 end
local at=aA*2+1
if#text<at+1 then return 0 end
return bu(string.sub(text,at,at+1))
end
local function bp(ak,delta)
if ak==nil then return end
T[ak]=math.max((T[ak]or 0)+delta,0)
aa()
end
local function av(t)
local ax={}
for _,entry in ipairs(ae())do
if entry.np~=nil and OF.util.can_play(entry.localIndex)
and not O[entry.np.globalIndex]then
ax[#ax+1]=entry
end
end
if#ax==0 then return false end
local bw=OF.gamemodes.deal_fair(ax,math.min(aH(#ae()),#ax),"mega")
local list={}
for _,entry in ipairs(ax)do
if bw[entry.localIndex]then
O[entry.np.globalIndex]=true
local id=OF.util.player_id(entry.localIndex)
if id~=nil then X[id]=true end
list[#list+1]=tostring(entry.np.globalIndex)
end
end
if#list==0 then return false end
R=R+1
G={serial=R,grow=t+br,finish=t+br+bD,crushed={}}
OF.util.publish(aM,string.format("%.0f %.0f %.0f %s",R,
math.floor(G.grow*10+0.5),math.floor(G.finish*10+0.5),
table.concat(list,".")))
return true
end
local function aB(bE)
if bE==nil or bE.giants==nil or(bE.count or 0)==0 then return false end
for g in pairs(bE.giants)do
local bU=OF.util.local_from_global(g)
if bU~=nil and OF.util.can_play(bU)then return false end
end
return true
end
local function bn()
local bV=turn()
if G==nil or bV==nil then return end
for _,entry in ipairs(ae())do
local g=entry.np~=nil and entry.np.globalIndex or nil
if g~=nil and not P(bV,g)and not G.crushed[g]
and OF.gamemodes.in_contention(entry.localIndex)and aN(entry.localIndex)then
bp(g,1)
end
end
G.ended=true
end
local function aJ(bi,bj)
if not OF.util.is_host()then return false,"Only the host."end
local current=OF.gamemodes.current()
if current==nil or current.key~="megarampage"
or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
return false,"No round."
end
local li=tonumber(bi)or-1
local np=gNetworkPlayers[li]
local m=gMarioStates[li]
local bx=turn()
local a7=tonumber(bj)
local t=OF.gamemodes.since_start()
if np==nil or m==nil or m.pos==nil or G==nil or bx==nil
or not(ag(bx,t+ap)or ag(bx,t-ap))
or not P(bx,a7)or P(bx,np.globalIndex)then
return false,"No giant."
end
local bG=OF.util.local_from_global(a7)
local bF=bG~=nil and gMarioStates[bG]or nil
if bF==nil or bF.pos==nil then return false,"No giant."end
local dx,dz=m.pos.x-bF.pos.x,m.pos.z-bF.pos.z
if dx*dx+dz*dz>(ah+aY)^2 then return false,"Not under it."end
if OF.gamemodes.role(li)~=N or not OF.util.can_play(li)then
return false,"Not a runner."
end
G.flatAt=G.flatAt or{}
local bz=G.flatAt[np.globalIndex]
if bz~=nil and t-bz<aD-0.5 then return false,"Still flat."end
G.flatAt[np.globalIndex]=t
G.crushed[np.globalIndex]=true
bp(a7,1)
return true
end
local aK=false
local function al()
if aK then return end
if not OF.util.asks(OF.net,"register_action")then return end
aK=true
OF.net.register_action(aq,"round_move",aJ)
end
local function ai()
local bW=gNetworkPlayers[0]
return bW~=nil and bW.globalIndex or nil
end
local function aZ(bA,t)
local mine=P(bA,ai())
local on=mine and ag(bA,t)
if on and U~=bA.serial and OF.util.asks(OF.powerups,"mega_grow")then
local frames=math.max(math.floor((bA.finish-t)*30),1)
if OF.powerups.mega_grow(gMarioStates[0],frames,"mode")then
U=bA.serial
OF.gamemodes.cue("good",nil,"mrgrow")
end
elseif not on and U~=nil then
U=nil
if OF.util.asks(OF.powerups,"mega_shrink")then OF.powerups.mega_shrink()end
end
end
local function aj(m,gm)
if m==nil or gm==nil or m.pos==nil or gm.pos==nil then return false end
local dx,dz=m.pos.x-gm.pos.x,m.pos.z-gm.pos.z
if dx*dx+dz*dz>=ah*ah then return false end
local dy=m.pos.y-gm.pos.y
if dy>aP and dy<a2 then return true end
local a8=gm.vel~=nil and(gm.vel.y or 0)<0
return a8 and dy<=aP and-dy<=aX
end
local function a_(bL,t)
if not ag(bL,t)or P(bL,ai())then return end
if t-aF<aD then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
for g in pairs(bL.giants)do
local bM=OF.util.local_from_global(g)
local bN=bM~=nil and bM~=0 and gMarioStates[bM]or nil
if bN~=nil and bN.pos~=nil then
if aj(m,bN)then
aF=t
m.squishTimer=bq
m.forwardVel=0
m.vel.x,m.vel.z=0,0
OF.gamemodes.cue("bad")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("FLATTENED"),nil,{quiet=true})
end
al()
if OF.util.asks(OF.net,"host_does")then OF.net.host_does(aq,g)end
return
end
end
end
end
local function a9(f,t)
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local dx,dz=m.pos.x-f.x,m.pos.z-f.z
if dx*dx+dz*dz<=f.r*f.r then
J=nil
return
end
J=J or t
if t-J>=ay then
J=nil
OF.net.snap_to(f.x,f.y+10,f.z,nil)
OF.util.camera_behind_soon()
end
end
local mode={
key="megarampage",
name="Mega Rampage",
blurb="one of you is giant for twenty seconds - everybody else runs",
how="One player grows to triple size for twenty seconds.\n"
.."Every runner the giant walks into is flattened: a point.\n"
.."Last a whole turn unflattened - a point to you.\n"
.."Then the giant shrinks and the next one grows.\n"
.."Everybody is giant once. Most points at the end wins.",
aims={[N]="Giant? Flatten them. Not giant? Keep away from the feet."},
minPlayers=2,
maps={"empty"},
room={rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=120,
music=SEQ_EVENT_POWERUP,
teams=false,
studio={tint={170,150,140}},
keepsScore=true,
boardTitle="Points",
}
function mode.short_name(name)
return OF.util.display_name(name or"")
end
mode.giants_for=aH
mode.next_turn=av
mode.giants_gone=aB
function mode.went(g)return O[g]==true end
mode.ring_for=aU
mode.turn=turn
mode.got_of=aI
mode.host_claim=aJ
mode.under_the_giant=aj
mode.PLACES=PLACES
function mode.sized_by_round(ba)
local bX=gNetworkPlayers[ba]
if bX==nil or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
local bO=turn()
if not P(bO,bX.globalIndex)then return false end
local t=OF.gamemodes.since_start()
return t>=bO.grow-0.5 and t<bO.finish+1
end
function mode.setup(players)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,N)
end
end
local function bb()
if not OF.util.asks(OF.arena,"find")then return nil end
local bP=gNetworkPlayers[0]
if bP==nil then return nil end
for _,aV in ipairs(aW)do
local place=OF.arena.find(aV)
if place~=nil and place.level~=nil and place.level==bP.currLevelNum
and(place.area or 1)==(bP.currAreaIndex or 1)then
return aV
end
end
return nil
end
mode.arenaRing=a5
function mode.pin()
O,R,G,T={},0,nil,{}
X={}
local key=bb()
if key==nil then
ab=true
return
end
ab=false
local bY=gNetworkPlayers[0]
OF.util.publish(aE,string.format("%s %.0f %.0f %.0f",key,bY.currLevelNum,
bY.currAreaIndex,aU(#ae())))
OF.util.publish(aM,nil)
aa()
end
local function bo(f)
if aG then return end
local bZ=gNetworkPlayers[0]
if bZ==nil or OF.gamemodes.role(0)~=N then return end
aG=true
local a=(bZ.globalIndex or 0)/16*2*math.pi
local x,z=f.x+math.sin(a)*f.r*0.5,f.z+math.cos(a)*f.r*0.5
local yaw=math.atan(f.x-x,f.z-z)
OF.net.snap_to(x,f.y+10,z,math.floor(yaw/math.pi*32768)%65536)
OF.util.camera_behind_soon()
end
local function aR()
return function(a0)
local b_=turn()
return P(b_,a0)and ag(b_,OF.gamemodes.since_start())
end
end
mode.make_gate=aR
function mode.on_start()
U,aF,J,aw,aG,ad=nil,-99,nil,-1,false,nil
al()
if OF.powerups~=nil then
gate=aR()
OF.powerups.megaGate=gate
end
aC,am=nil,nil
end
function mode.late_join(ao)
OF.gamemodes.set_role(ao,N)
local bQ=gNetworkPlayers[ao]
if OF.util.is_host()and bQ~=nil then
T[bQ.globalIndex]=0
local id=OF.util.player_id(ao)
O[bQ.globalIndex]=(id~=nil and X[id]==true)or nil
aa()
end
return N
end
mode.seat={
score="none",
take=function(bd)
local g=OF.gamemodes.global_of(bd)
if g==nil then return nil end
local kept={got=aI(g),went=O[g]==true}
T[g],O[g]=nil,nil
return kept
end,
give=function(aL,kept,bR)
local g=OF.gamemodes.global_of(aL)
if g==nil then return end
if bR=="back"and type(kept)=="table"then
T[g]=math.max(0,math.floor(tonumber(kept.got)or 0))
O[g]=kept.went==true or nil
else
local id=OF.util.player_id(aL)
T[g],O[g]=0,(id~=nil and X[id]==true)or nil
end
aa()
end,
}
function mode.outside_at(v)
if v~=nil then J=v end
return J
end
function mode.scenery()
local f=field()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or f==nil or not aN(0)then
J=nil
return
end
if OF.gamemodes.role(0)~=N or not OF.util.can_play(0)then
J=nil
return
end
local t=OF.gamemodes.since_start()
bo(f)
local bB=turn()
if bB~=nil and bB.serial~=ad then
ad=bB.serial
OF.gamemodes.cue("hazard",nil,"mrturn")
end
aZ(bB,t)
a_(bB,t)
a9(f,t)
end
mode.CAM_BACK,mode.CAM_LIFT=0.8,90
function mode.giant_camera(m)
m=m or gMarioStates[0]
local L=gLakituState
if m==nil or m.marioObj==nil or L==nil or L.pos==nil or L.focus==nil then return 1 end
local s=m.marioObj.header.gfx.scale.y or 1
if s<=1.05 then return 1 end
local k=1+(math.min(s,aS)-1)*mode.CAM_BACK
local bC=(math.min(s,aS)-1)*mode.CAM_LIFT
L.focus.y=L.focus.y+bC
L.pos.x=L.focus.x+(L.pos.x-L.focus.x)*k
L.pos.y=L.focus.y+(L.pos.y-L.focus.y+bC)*k
L.pos.z=L.focus.z+(L.pos.z-L.focus.z)*k
return k
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local g=ai()
if g==nil or OF.gamemodes.role(0)~=N then return end
if mode.sized_by_round(0)then mode.giant_camera()end
local got=aI(g)
if got~=aQ(0)then
if got>aQ(0)and aw>=0 then OF.gamemodes.cue("good")end
OF.util.publish_row(0,"ofScore",got)
end
aw=got
local bS=turn()
local t=OF.gamemodes.since_start()
if P(bS,g)and ag(bS,t)then
OF.gamemodes.cue("tick",nil,nil,math.ceil(bS.finish-t))
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if ab then
OF.gamemodes.abandon("Mega Rampage is played in The Tiles.")
return
end
local t=OF.gamemodes.since_start()
if G==nil then
if not av(t)then OF.gamemodes.abandon("Nobody to grow.")end
return
end
if not G.ended and aB(turn())then
G.ended=true
G.finish=math.min(G.finish,t)
end
if not G.ended and t>=G.finish+ap then bn()end
if G.ended and t>=G.finish+bs then
if not av(t)then mode.on_timeout()end
end
end
function mode.still_winnable()
return#ae()>=2
end
function mode.terms()
return OF.lang.t("the most points once everybody has been giant")
end
function mode.on_timeout()
local best,names=OF.gamemodes.best_of(ae(),
function(entry)return entry.np~=nil and aI(entry.np.globalIndex)or 0 end)
if best==nil or best<=0 then
OF.gamemodes.finish("Nobody scored.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill((best==1 and"A draw at 1 point."or"A draw at @ points."),tostring(best)))
else
OF.gamemodes.finish("@ won - the most points.",names[1],names[1])
end
end
function mode.hud()
local f=field()
if f==nil then return end
if not aN(0)then
OF.gamemodes.away_banner("The giants are somewhere else")
return
end
local tn=turn()
local t=OF.gamemodes.since_start()
local me=ai()
local names={}
if tn~=nil then
for g in pairs(tn.giants)do
local b0=OF.util.local_from_global(g)
local b1=b0~=nil and gNetworkPlayers[b0]or nil
if b1~=nil then names[#names+1]=b1.name end
end
table.sort(names)
end
local who=table.concat(names,", ")
local aT=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
local bk=OF.util.asks(OF.hud,"banner")and OF.hud.banner or function()end
if J~=nil then
aT("back",OF.lang.t("Back in"),{prio=85,tone="warn",urgent=true,
figure=math.max(0,math.ceil(ay-(t-J)))})
end
if tn~=nil and t<tn.grow then
local left=math.max(0,math.ceil(tn.grow-t))
if P(tn,me)then
aT("grow",OF.lang.t("Grow in"),{prio=70,tone="target",figure=left})
end
elseif tn~=nil and t<tn.finish then
local left=math.max(0,math.ceil(tn.finish-t))
if P(tn,me)then
if aC~=tn.serial then
aC=tn.serial
bk("role",OF.lang.t("YOU ARE GIANT"),nil)
end
aT("giant",OF.lang.t("Giant"),{prio=70,tone="target",figure=left})
elseif who~=""then
aT("whois",OF.lang.fill("Giant @",mode.short_name(who)),{prio=50,tone="warn"})
end
elseif tn~=nil and am~=tn.serial then
am=tn.serial
bk("roundstate",OF.lang.t("GIANT SHRINKS"),nil)
end
end
function mode.cleanup()
if U~=nil and OF.util.asks(OF.powerups,"mega_shrink")then OF.powerups.mega_shrink()end
if OF.powerups~=nil and gate~=nil and OF.powerups.megaGate==gate then
OF.powerups.megaGate=nil
end
gate=nil
if OF.util.is_host()then
for _,key in ipairs(a3)do OF.util.publish(key,nil)end
end
O,R,G,T,ab={},0,nil,{},false
X={}
U,aF,J,aw,aG,ad=nil,-99,nil,-1,false,nil
return true
end
mode.contract={
syncKeys={"ofM_MrAt","ofM_MrBig","ofM_MrGot"},
leaves=function(_,_)end,
endStats={},
controls={
{button="Stick",text="run"},
{button="A",text="jump"},
},
rules="Run from the giant - flattened is a point to it, a whole turn unflattened a point to you. The most points wins.",
}
OF.gamemodes.register(mode)
