OF=OF or{}
local bZ=170
local bR=30
local bS=60
local bG=1.15
local a7={quick=bG,even=1.0,quicker=1.30}
local aY="quick"
local function aZ()
local cC=a7[OF.gamemodes.option_now("carry")or aY]
if cC==nil then return a7[aY]end
return cC
end
OF.gm_hotpotato_holder_speed=aZ
local bT=32
local ai="in"
local ag="out"
local ay=20
local aP=8
local ca=3
local bH=30
local aQ={
steady={step=ca,floor=aP},
gentle={step=2,floor=12},
sudden={step=5,floor=aP},
}
local aF=4*60
local ba=4
local O=4
local bj=O-1
local bk=0
local R={0,0,0,0}
local ad=0
local az={-1,-1,-1,-1}
local ae={}
local N=5*30
local bb={}
local ax,a_=nil,-9999
local aM=0
local function bu()
aM=aM+1
for s=0,(MAX_PLAYERS or 16)-1 do
local role=OF.gamemodes.role(s)
if role==ag and bb[s]~=ag then
ax,a_=s,aM
end
bb[s]=role
end
end
local G={0,0,0,0}
local a0=false
local function bE()
return gGlobalSyncTable.ofM_HpHolder or-1
end
local function bU()
return OF.gamemodes.option_now("tagback")=="never"
end
local function cD()
return aQ[OF.gamemodes.option_now("pace")or"steady"]
or aQ.steady
end
local bd=9
local function a8(bI)
local cE=OF.gamemodes.option_now("bombs")
if cE=="auto"then
cE=#OF.gamemodes.participants()>=bd and"scaled"or"one"
end
if cE~="scaled"then return 1 end
if bI==nil or bI<=1 then return 1 end
return math.max(1,math.min(O,math.floor(bI/ba)))
end
local function aA(a,b,c)
return string.format("%.0f %.0f %.0f",a or-1,b or-1,c or-1)
end
local aR,aj={},0
local bl=32
local function aN(s)
if type(s)~="string"then return-1,-1,-1 end
local b_=aR[s]
if b_~=nil then return b_[1],b_[2],b_[3]end
local a,b,c=-1,-1,-1
local i=0
for dh in s:gmatch("%S+")do
i=i+1
local n=tonumber(dh)
if i==1 then a=n or-1
elseif i==2 then b=n or-1
elseif i==3 then c=n or-1 end
end
if aj>=bl then
aR,aj={},0
end
aR[s]={a,b,c}
aj=aj+1
return a,b,c
end
local function J(cm)
if cm==1 then return gGlobalSyncTable.ofM_HpHolder or-1 end
local a,b,c=aN(gGlobalSyncTable.ofM_HpHolders2)
if cm==2 then return a elseif cm==3 then return b else return c end
end
local function X(c6)
local g=J(c6)
if g<0 then return nil end
return OF.util.local_from_global(g)
end
local b0=5
local function ah(seconds)
if type(seconds)~="number"or seconds<=0 then return 0 end
return math.floor((OF.gamemodes.since_start()+seconds)*10+0.5)
end
local function bJ(bf)
if type(bf)~="number"or bf<=0 then return 0 end
local left=math.ceil(bf/10-OF.gamemodes.since_start()-0.05)
return math.max(1,left)
end
local function U(cn)
if cn==1 then return gGlobalSyncTable.ofM_HpFuse or 0 end
local a,b,c=aN(gGlobalSyncTable.ofM_HpFuses2)
if cn==2 then return a elseif cn==3 then return b else return c end
end
local function aa(c7)
return bJ(U(c7))
end
local function bn(n,bW)
local parts={string.format("%.0f",n)}
for i=1,O do
local g=bW~=nil and bW[i]or nil
parts[#parts+1]=string.format("%.0f",type(g)=="number"and g or-1)
end
return table.concat(parts," ")
end
local function ap(v)
if type(v)=="number"then return v end
if type(v)~="string"then return 0 end
return tonumber(string.match(v,"^%s*(%-?%d+)"))or 0
end
local function bK(v)
local out={}
if type(v)~="string"then return out end
local i=0
for di in string.gmatch(v,"%S+")do
i=i+1
if i>1 then out[#out+1]=tonumber(di)or-1 end
end
return out
end
local function aS(co)
if co==1 then return gGlobalSyncTable.ofM_HpBlown end
local a,b,c=aN(gGlobalSyncTable.ofM_HpBlown2)
if co==2 then return a elseif co==3 then return b else return c end
end
local function T(cp,g)
if cp==1 then
OF.util.publish("ofM_HpHolder",g)
return
end
local a,b,c=J(2),J(3),J(4)
if cp==2 then a=g elseif cp==3 then b=g else c=g end
OF.util.publish("ofM_HpHolders2",aA(a,b,c))
end
local function P(cq,seconds)
local aT=ah(seconds)
if cq==1 then
OF.util.publish("ofM_HpFuse",aT)
return
end
local a,b,c=U(2),U(3),U(4)
if cq==2 then a=aT elseif cq==3 then b=aT else c=aT end
OF.util.publish("ofM_HpFuses2",aA(a,b,c))
end
local function bF(cr,g)
if cr==1 then
OF.util.publish("ofM_HpBlown",g)
return
end
local a,b,c=aS(2),aS(3),aS(4)
if cr==2 then a=g elseif cr==3 then b=g else c=g end
OF.util.publish("ofM_HpBlown2",aA(a,b,c))
end
local function bX()
local dj=gNetworkPlayers[0]
if dj==nil then return nil end
for cF=1,O do
if J(cF)==dj.globalIndex then return cF end
end
return nil
end
local function ak(bV)
for c8=1,O do
if J(c8)==bV then return true end
end
return false
end
local function a1()
return bX()~=nil
end
local bC=140
local function b1(token,m)
if token==nil then return end
OF.gamemodes.pose_bobomb(token,OF.gamemodes.BOBOMB_CARRIED,1.0)
if m~=nil and m.faceAngle~=nil then token.oFaceAngleYaw=m.faceAngle.y end
end
local function b2()
for cs=1,O do
local key=cs==1 and"bomb"or("bomb"..cs)
local a2=X(cs)
local m=a2~=nil and gMarioStates[a2]or nil
local c9=a2~=nil and gNetworkPlayers[a2]or nil
if m==nil or c9==nil or m.pos==nil then
OF.gamemodes.hide_token(key)
else
local da,by,db=m.pos.x,m.pos.y+bC,m.pos.z
if OF.util.asks(OF.gravplayer,"over_head")then
da,by,db=OF.gravplayer.over_head(a2,da,by,db,bC)
end
b1(OF.gamemodes.mark_place(key,E_MODEL_BLACK_BOBOMB,
{x=da,y=by,z=db,
level=c9.currLevelNum,area=c9.currAreaIndex}),m)
end
end
end
function OF.gm_hotpotato_object()
return OF.gamemodes.tokens["bomb"]
end
function OF.gm_hotpotato_slots()
local out={}
for cG=1,O do
out[cG]=J(cG)
end
return out
end
function OF.gm_hotpotato_booms()
return ap(gGlobalSyncTable.ofM_HpBoom)
end
function OF.gm_hotpotato_bang(cA)
return bn(ap(gGlobalSyncTable.ofM_HpBoom)+1,cA)
end
function OF.gm_hotpotato_fuse_value(seconds)
return ah(seconds)
end
function OF.gm_hotpotato_fuses()
local out={}
for cH=1,O do
out[cH]=aa(cH)
end
return out
end
local function aw()
return OF.gamemodes.with_role(ai)
end
local function bg()
local list={}
for _,entry in ipairs(aw())do
if OF.gamemodes.can_play(entry.localIndex)then
table.insert(list,entry)
end
end
return list
end
local function cb()
for _,entry in ipairs(aw())do
if OF.gamemodes.in_contention(entry.localIndex)then return true end
end
return false
end
local function am(list)
local out={}
for _,entry in ipairs(list)do
if not ak(entry.np.globalIndex)then
table.insert(out,entry)
end
end
return out
end
local aG=nil
local function bD(candidates)
if not(OF.util.asks(OF.teams,"in_play")and OF.teams.in_play())then return candidates end
local by={}
for _,entry in ipairs(candidates)do
local key=OF.teams.of(entry.localIndex)
if key~=nil and key~=""then
by[key]=by[key]or{}
table.insert(by[key],entry)
end
end
local order=OF.teams.ALL
local start=0
for i,dc in ipairs(order)do
if dc.key==aG then start=i end
end
for step=1,#order do
local ct=order[((start+step-1)%#order)+1]
if by[ct.key]~=nil then
aG=ct.key
return by[ct.key]
end
end
return candidates
end
OF.gm_hotpotato_side_turn=bD
function OF.gm_hotpotato_set_last_side(key)aG=key end
local function aq(candidates)
if#candidates==0 then return nil end
candidates=bD(candidates)
local round=gGlobalSyncTable.ofM_HpRound or 0
OF.util.publish("ofM_HpRound",round+1)
for dq in pairs(OF.gamemodes.deal_fair(candidates,1,"hotpotato.relight"))do
for _,entry in ipairs(candidates)do
if entry.localIndex==dq then return entry end
end
end
return candidates[1]
end
OF.gm_hotpotato_pick_carrier=aq
local function cI()
local target=bE()
if target<0 then return nil end
return OF.util.local_from_global(target)
end
local mode={
key="hotpotato",
resultsBy="survival",
saysOut=true,
name="Hot Potato",
blurb="pass the bomb before it goes off",
blurbTeams="pass the bomb before it goes off - the last side with anybody left wins",
aims={[ai]="Touch somebody to hand the bomb on before it "
.."goes off."},
how="One player holds a bomb with a burning fuse.\n"
.."Touch somebody to hand it on before it goes off.\n"
.."Whoever holds it when it blows is out.\n"
.."The fuse gets shorter after every bomb.\n"
.."One left wins. The clock is only a backstop.",
minPlayers=2,
maps={"bowser1","bowser2","bowser3","desert_cage","ice_donut","the_plate","aquarium","tower","igloo"},
room={sweep={"cannons"},
rules={knockback=1,interactions=0}},
defaultLimit=aF,
music=SEQ_EVENT_BOSS,
teams=true,
fourSides=true,
outWord="BOOM",
target={name="seconds on the fuse",
asks="How many seconds the first fuse burns",
default=ay,
min=aP,max=bH,step=2},
lensRole=ag,
options={
{key="pace",name="How fast the fuse tightens",
help="what each explosion takes off the fuse",
choices={
{key="steady",name="normal",
help="three seconds off each explosion, and it stops at eight"},
{key="gentle",name="gentle",
help="two off each, down to twelve - for a big lobby"},
{key="sudden",name="sudden",
help="five off each, down to eight: three bombs reach the floor"},
}},
{key="carry",name="What holding the bomb does to you",
help="whether carrying it moves you, and by how much",
choices={
{key="quick",name="a little faster",
help="a body length over an arena; enough to gain"},
{key="even",name="nothing",
help="the bomb is dead weight; passing is about position"},
{key="quicker",name="much faster",
help="the holder is the fastest in the lobby"},
}},
{key="bombs",name="How many bombs are lit at once",
help="whether the bomb count scales with how many are left",
aliases={scaled="auto"},
choices={
{key="auto",name="auto",
help="one bomb up to eight players, scaled from nine"},
{key="one",name="one",
help="a single carrier, whatever the lobby holds"},
}},
{key="tagback",name="Tag-backs",
help="whether the bomb can go back to whoever passed it",
choices={
{key="wait",name="after two seconds",
help="a short wait, then it can go back"},
{key="never",name="never straight back",
help="it has to reach somebody else before it can go back"},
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
}
mode.ramp_stops=aQ
function mode.ladder_seconds(count,b3,cJ)
local total=0
for _=1,math.max(0,(count or 0)-1)do
total=total+b3
b3=math.max(math.min(cJ.floor,b3),b3-cJ.step)
end
return total
end
local a9={}
local aH={}
function mode.targets(cK)
local _=cK
for i=#aH,1,-1 do aH[i]=nil end
for b4=1,O do
local bL=X(b4)
if bL~=nil and bL~=0 then
local t=a9[b4]or{label="bomb",tone="hunter",
priority=80,compass="offscreen"}
a9[b4]=t
t.id="bomb:"..tostring(b4)
t.player=bL
aH[#aH+1]=t
end
end
return aH
end
function mode.setup(players,aC)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,ai)
end
ae={}
az={-1,-1,-1,-1}
local aJ=tonumber(aC~=nil and aC.fuse)
if aJ==nil then
aJ=tonumber(aC~=nil and aC.target)
or OF.gamemodes.target_for(mode.key)or ay
aJ=OF.util.clamp(math.floor(aJ),aP,bH)
end
G[1]=aJ*30
if aC==nil or tonumber(aC.limit)==nil then
local cc=mode.ladder_seconds(#players,aJ,cD())
if cc+30>aF then
OF.gamemodes.set_round_clock(cc+30)
end
end
local target=a8(#players)
local picks={}
local it=OF.gamemodes.deal_it(players,target,false)
for _,entry in ipairs(players)do
if it[entry.localIndex]and entry.np~=nil then
table.insert(picks,entry)
end
end
if#picks==0 then picks[1]=players[1]end
local first=picks[1]
aG=nil
if first~=nil and OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then
aG=OF.teams.of(first.localIndex)
end
if first~=nil and first.np~=nil then
OF.util.publish("ofM_HpHolder",first.np.globalIndex)
else
OF.util.publish("ofM_HpHolder",-1)
end
OF.util.publish("ofM_HpFuse",ah(aJ))
OF.util.publish("ofM_HpStartFuse",aJ)
OF.util.publish("ofM_HpRound",0)
OF.util.publish("ofM_HpBoom",0)
OF.util.publish("ofM_HpBlown",-1)
local av={-1,-1,-1}
local aB={0,0,0}
for a6=1,bj do
G[a6+1]=0
local entry=picks[a6+1]
if a6<target and entry~=nil and entry.np~=nil then
av[a6]=entry.np.globalIndex
aB[a6]=ah(aJ)
G[a6+1]=aJ*30
end
end
OF.util.publish("ofM_HpHolders2",
aA(av[1],av[2],av[3]))
OF.util.publish("ofM_HpFuses2",
aA(aB[1],aB[2],aB[3]))
OF.util.publish("ofM_HpBlown2",aA(-1,-1,-1))
end
function mode.on_start()
bk=0
ad=0
a0=false
R={0,0,0,0}
az={-1,-1,-1,-1}
if a1()then
OF.gamemodes.cue("hazard")
end
end
function mode.cleanup()
if a0 and OF.util.asks(OF.spectate,"stop")then
OF.spectate.stop()
end
a0=false
if OF.util.is_host()then
OF.util.publish("ofM_HpHolder",-1)
OF.util.publish("ofM_HpFuse",0)
OF.util.publish("ofM_HpBoom",0)
OF.util.publish("ofM_HpBlown",-1)
OF.util.publish("ofM_HpStartFuse",0)
OF.util.publish("ofM_HpRound",0)
OF.util.publish("ofM_HpHolders2",aA(-1,-1,-1))
OF.util.publish("ofM_HpFuses2",aA(0,0,0))
OF.util.publish("ofM_HpBlown2",aA(-1,-1,-1))
end
ae={}
G={0,0,0,0}
R={0,0,0,0}
az={-1,-1,-1,-1}
bk=0
bb={}
ax,a_=nil,-9999
aM=0
end
function mode.replayDecider()
if ax==nil or aM-a_>300 then return nil end
return ax
end
local function cu(bo)
local na,nb=gNetworkPlayers[0],gNetworkPlayers[bo]
if na==nil or nb==nil then return nil end
if na.currLevelNum~=nb.currLevelNum then return nil end
if na.currAreaIndex~=nb.currAreaIndex then return nil end
if not nb.currPositionValid then return nil end
local ma,mb=gMarioStates[0],gMarioStates[bo]
if ma==nil or mb==nil or ma.pos==nil or mb.pos==nil then
return nil
end
local dx=ma.pos.x-mb.pos.x
local dy=ma.pos.y-mb.pos.y
local dz=ma.pos.z-mb.pos.z
return math.sqrt(dx*dx+dy*dy+dz*dz)
end
function mode.update()
if ad>0 then ad=ad-1 end
if OF.gamemodes.role(0)~=ai then return end
if a1()then return end
if ad>0 then return end
local aU,a3=nil,nil
for cL=1,O do
local aK=X(cL)
if aK~=nil and OF.gamemodes.role(aK)==ai then
local aV=cu(aK)
if aV~=nil and aV<=bZ
and(aU==nil or aV<a3)then
aU,a3=cL,aV
end
end
end
if aU==nil then return end
bk=bk+1
OF.util.publish_row(0,"ofHpGrab",bk)
OF.util.publish_row(0,"ofHpGrabAt",aU)
end
local function bw()
local left=aw()
if OF.teams.in_play()then
local cv=OF.teams.last_side_standing(function(b5)
return OF.gamemodes.role(b5)==ai
end)
if cv~=nil then
OF.gamemodes.finish(OF.teams.survival_text(cv),
OF.gamemodes.team_winner(cv))
return true
end
return false
end
if#left<=1 then
mode.declare(left)
return true
end
return false
end
local function bp(cM,g,cB)
if not bU()or g~=az[cM]or g<0 then return false end
local cN=J(cM)
for _,entry in ipairs(cB)do
local other=entry.np~=nil and entry.np.globalIndex
if other~=nil and other~=g and other~=cN
and not ak(other)then
return true
end
end
return false
end
function mode.host_update()
local aD=bg()
local target=a8(#aw())
for bx=O,target+1,-1 do
if J(bx)~=-1 or G[bx]>0 then
T(bx,-1)
P(bx,0)
G[bx]=0
R[bx]=0
end
end
if#aw()>0 and not cb()then
OF.gamemodes.abandon("Nobody was left who could carry it.")
return
end
for cO=1,target do
R[cO]=R[cO]+1
end
for ao=1,target do
local g=J(ao)
if g==-1 and G[ao]>0 then
local pick=aq(am(aD))
if pick~=nil then
T(ao,pick.np.globalIndex)
az[ao]=-1
R[ao]=0
if G[ao]<N then
G[ao]=N
P(ao,N/30)
end
end
end
if g~=-1 then
local a4=false
for _,entry in ipairs(aD)do
if entry.np.globalIndex==g then
a4=true
break
end
end
if not a4 then
local li=OF.util.local_from_global(g)
local row=li~=nil and gPlayerSyncTable[li]or nil
if row~=nil and row.ofSpectating==true and OF.gamemodes.role(li)==ai then
OF.gamemodes.set_role(li,ag)
end
local pick=aq(am(aD))
if pick~=nil then
T(ao,pick.np.globalIndex)
az[ao]=-1
if G[ao]>0 and G[ao]<N then
G[ao]=N
P(ao,N/30)
end
R[ao]=0
if ao==1 then
OF.groups.toast("MODE","The bomb was dropped - @ has it now",
"warn",4,pick.np.name)
end
end
end
end
end
for aW=1,target do
if R[aW]<bR then
for _,entry in ipairs(aD)do
local cP=tonumber(gPlayerSyncTable[entry.localIndex].ofHpGrabAt)or 1
if cP==aW then
ae[entry.localIndex]=
gPlayerSyncTable[entry.localIndex].ofHpGrab or 0
end
end
else
for _,entry in ipairs(aD)do
local cQ=tonumber(gPlayerSyncTable[entry.localIndex].ofHpGrabAt)or 1
if cQ==aW then
local asked=gPlayerSyncTable[entry.localIndex].ofHpGrab or 0
local dd=ae[entry.localIndex]or 0
if asked>dd then
ae[entry.localIndex]=asked
local np=gNetworkPlayers[entry.localIndex]
if np~=nil and np.globalIndex~=J(aW)
and not ak(np.globalIndex)
and not bp(aW,np.globalIndex,aD)then
az[aW]=J(aW)
T(aW,np.globalIndex)
R[aW]=0
break
end
end
end
end
end
end
local aI={}
for aX=1,target do
if G[aX]>0 then
G[aX]=G[aX]-1
if G[aX]<=0 then
table.insert(aI,aX)
elseif math.abs(ah(G[aX]/30)-U(aX))
>b0 then
P(aX,G[aX]/30)
end
end
end
local bz={}
for _,cR in ipairs(aI)do
local al=X(cR)
if al~=nil then
OF.gamemodes.set_role(al,ag)
if al==0 then
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
end
local _=al
end
local aL=-1
if al~=nil then
local bY=gNetworkPlayers[al]
if bY~=nil then aL=bY.globalIndex end
end
bF(cR,aL)
bz[#bz+1]=aL
end
if#aI>0 then
OF.util.publish("ofM_HpBoom",bn(ap(gGlobalSyncTable.ofM_HpBoom)+1,bz))
end
if bw()then return end
if#aI==0 then return end
local pace=cD()
local cd=gGlobalSyncTable.ofM_HpStartFuse or ay
local bh=math.max(math.min(pace.floor,cd),cd-pace.step)
OF.util.publish("ofM_HpStartFuse",bh)
for _,bA in ipairs(aI)do
G[bA]=bh*30
P(bA,bh)
local pick=aq(am(bg()))
az[bA]=-1
R[bA]=0
if pick~=nil then
T(bA,pick.np.globalIndex)
else
T(bA,-1)
end
end
end
function mode.declare(left)
if#left==1 then
OF.gamemodes.finish("@ won.",left[1].np.name,
left[1].np.name)
else
OF.gamemodes.finish("The bomb took everybody.")
end
end
function mode.terms()
local b6=gGlobalSyncTable.ofM_HpStartFuse
if type(b6)~="number"or b6<=0 then
b6=OF.gamemodes.target_for(mode.key)or ay
end
return OF.lang.fill("the last one still in - @s of fuse",
string.format("%.0f",b6))
end
function mode.may_bank(b7)
local dl=gNetworkPlayers[b7]
if dl==nil then return true end
return not ak(dl.globalIndex)
end
mode.seat={
take=function(b8)
ae[b8]=nil
return nil
end,
}
mode.fuse_frames=function(cS,c4)
if c4~=nil then G[cS]=c4 end
return G[cS]
end
mode.held_since=function(de)return R[de]end
mode.seen_grabs=function(bq,c5)
if c5~=nil then ae[bq]=c5 end
return ae[bq]
end
function mode.standing(br)
if OF.gamemodes.role(br)==ag then return"OUT"end
if not OF.util.can_play(br)then return"AWAY"end
return nil
end
local function ce(key)
local total=0
for _,entry in ipairs(OF.teams.members(key))do
if OF.gamemodes.role(entry.localIndex)==ai then
total=total+1
end
end
return total
end
function mode.on_timeout()
local left=aw()
if#left<=1 then
mode.declare(left)
return
end
if OF.teams.in_play()then
local left={}
for _,cT in ipairs(OF.teams.LIST)do left[cT.key]=ce(cT.key)end
OF.gamemodes.finish(OF.teams.result_text(left),
OF.gamemodes.team_winner(OF.teams.leader(left)))
return
end
local best,names=OF.gamemodes.best_of(left,function(entry)
return OF.util.score(entry.localIndex)
end)
if best==nil then
OF.gamemodes.finish("Nobody won.")
elseif#names>1 then
OF.gamemodes.finish(best==1 and"Time - a draw at 1 bomb each."
or"Time - a draw at @ bombs each.",nil,best)
else
OF.gamemodes.finish(best==1 and"@ won - 1 bomb."or"@ won - @ bombs.",
names[1],names[1],best)
end
end
local function cf(bs)
local cw=OF.util.score(bs)
if OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()then
local mine=OF.teams.of(0)
if mine~=nil and mine~=OF.teams.NONE
and OF.teams.of(bs)==mine then
cw=cw+1000
end
end
return cw
end
local function cg()
local best,bi,bM=nil,nil,nil
for _,entry in ipairs(bg())do
if entry.localIndex~=0 then
local cx=cf(entry.localIndex)
local near=OF.gamemodes.distance(0,entry.localIndex)or math.huge
if best==nil or cx>bi
or(cx==bi and near<bM)then
best,bi,bM=entry,cx,near
end
end
end
if best==nil then return nil end
return network_global_index_from_local(best.localIndex)
end
local function bN(m)
if not OF.util.asks(OF.spectate,"start")then return end
if OF.util.menu_has_screen()then return end
OF.input.poll(m)
if not OF.input.pressed(L_JPAD)then return end
if OF.spectate.is_active()then
OF.spectate.stop()
a0=false
return
end
local cU=cg()
if cU==nil then
OF.util.report(false,"There is nobody left to watch.")
return
end
a0=OF.spectate.start(cU)==true
end
local function bO(m)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
if not a1()then return end
if OF.util.has_flag(m.action,ACT_FLAG_AIR)then return end
if OF.util.has_flag(m.action,ACT_FLAG_SWIMMING)then return end
if(m.intendedMag or 0)<=8 then return end
OF.util.speed_up(m,math.min(m.intendedMag or 0,bT)*aZ())
end
function mode.before_mario_update(m)
if OF.gamemodes.role(0)==ag then
OF.gamemodes.set_ghost(true)
bN(m)
return
end
bO(m)
end
local function ab(ch,bt)
if bt==ch then return end
if OF.gamemodes.current()==nil or OF.gamemodes.current().key~="hotpotato"then
return
end
local df=gNetworkPlayers[0]
if df==nil then return end
if bt==df.globalIndex then
ad=0
OF.gamemodes.cue("hazard")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("YOU HAVE IT"),nil,{side="them",quiet=true})
end
elseif ch==df.globalIndex then
ad=bS
if type(bt)=="number"and bt<0 then return end
if OF.gamemodes.role(0)==ag then return end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("PASSED"),nil,{tone="good"})
end
OF.gamemodes.cue("good")
end
end
mode.holder_changed=ab
function mode.since_pass()return ad end
hook_on_sync_table_change(gGlobalSyncTable,"ofM_HpHolder",0,function(tag,cV,cW)
if OF.util.asks(OF.guard,"repair")and OF.guard.repair("ofM_HpHolder")then return end
ab(cV,cW)
end)
hook_on_sync_table_change(gGlobalSyncTable,"ofM_HpHolders2",0,function(tag,ci,cj)
if OF.util.asks(OF.guard,"repair")and OF.guard.repair("ofM_HpHolders2")then return end
if cj==ci then return end
local o1,o2,o3=aN(ci)
local n1,n2,n3=aN(cj)
ab(o1,n1)
ab(o2,n2)
ab(o3,n3)
end)
function mode.out_cause()return"The bomb went off on you"end
mode.presets={
{key="classic",name="Classic",help="the usual round",sets={}},
{key="panic",name="Panic",help="a sudden fuse, never straight back, more bombs in a big lobby",
sets={pace="sudden",tagback="never",bombs="auto"}},
{key="gentle",name="Gentle",help="the fuse tightens slowly",
sets={pace="gentle"}},
}
function mode.hud()
local out=OF.gamemodes.role(0)==ag
local bP=nil
if not out then bP=bX()end
if out then
OF.gamemodes.out_banner()
return
end
if not OF.util.asks(OF.hud,"state_line")then return end
local b9=OF.hud.state_line
if bP~=nil then
local cX=aa(bP)
b9("mine",OF.lang.t("You have it"),{prio=80,tone="hunter",figure=cX,
urgent=cX<=5,colour=true})
return
end
local count,aO,name=0,nil,nil
for cY=1,O do
local g=J(cY)
if g>=0 then
count=count+1
local cZ=aa(cY)
if aO==nil or cZ<aO then aO=cZ end
if count==1 then
local dm=OF.util.local_from_global(g)
if dm~=nil then name=gNetworkPlayers[dm].name end
end
end
end
if count==1 and name~=nil then
b9("holder",OF.lang.fill("@ has it",OF.util.display_name(name)),
{prio=50,tone="warn",figure=aO or 0})
elseif count>1 then
b9("holder",OF.lang.fill("@ bombs live",tostring(count)),
{prio=50,tone="warn",figure=aO or 0})
end
end
hook_on_sync_table_change(gGlobalSyncTable,"ofM_HpBoom",0,function(tag,ck,cl)
if OF.util.asks(OF.guard,"repair")and OF.guard.repair("ofM_HpBoom")then return end
local n=ap(cl)
if n==0 then return end
if ck~=nil and n<=ap(ck)then return end
local bB=bK(cl)
local current=OF.gamemodes.current()
if current==nil or current.key~="hotpotato"then return end
local role=OF.gamemodes.role(0)
if role==nil or role==""then return end
OF.celebrate.shake()
for at=1,#bB do
local g=bB[at]
local dn=type(g)=="number"and g>=0 and OF.util.local_from_global(g)or nil
local bm=dn~=nil and gMarioStates[dn]or nil
if bm~=nil then
OF.gamemodes.round_sound_from(bm.marioObj,SOUND_GENERAL2_BOBOMB_EXPLOSION)
end
end
local cy=network_global_index_from_local(0)
local bQ=false
for _,g in ipairs(bB)do
if g==cy then bQ=true end
end
if bQ and OF.util.asks(OF.powerups,"firework")then
OF.powerups.firework(gMarioStates[0])
end
if role==ai then
OF.util.publish_row(0,"ofScore",
OF.util.score(0)+1)
end
end)
function mode.scenery()
bu()
b2()
mode.tick_my_fuse()
end
function mode.tick_my_fuse()
local dp=gNetworkPlayers[0]
if dp==nil then return nil end
local aE=nil
for c_=1,O do
if J(c_)==dp.globalIndex then
local cz=aa(c_)
if type(cz)=="number"and(aE==nil or cz<aE)then
aE=cz
end
end
end
if aE==nil then return nil end
if OF.gamemodes.tick_down(aE)==nil then return nil end
return aE
end
mode.roundKeys={"ofM_HpHolder","ofM_HpHolders2","ofM_HpFuse","ofM_HpFuses2","ofM_HpBlown","ofM_HpBlown2","ofM_HpStartFuse"}
mode.options=mode.options or{}
mode.options[#mode.options+1]=OF.gamemodes.SIDES_ROW
OF.gamemodes.options_changed()
mode.fairAfk={
holders=function()
local out={}
for c0=1,O do
local c2=X(c0)
if c2~=nil and gNetworkPlayers[c2]~=nil then
out[#out+1]={localIndex=c2,np=gNetworkPlayers[c2],slot=c0}
end
end
return out
end,
may_take=function(c3)
return OF.gamemodes.role(c3)==ai and gNetworkPlayers[c3]~=nil
and OF.gamemodes.can_play(c3)
and not ak(gNetworkPlayers[c3].globalIndex)
end,
swap=function(c1,dg)
local from,to=gNetworkPlayers[c1],gNetworkPlayers[dg]
if from==nil or to==nil then return end
for a5=1,O do
if J(a5)==from.globalIndex then
T(a5,to.globalIndex)
az[a5]=-1
R[a5]=0
if G[a5]>0 and G[a5]<N then
G[a5]=N
P(a5,N/30)
end
end
end
end,
}
mode.contract={
syncKeys={"ofM_HpBlown","ofM_HpBlown2","ofM_HpBoom","ofM_HpFuse","ofM_HpFuses2",
"ofM_HpHolder","ofM_HpHolders2","ofM_HpRound","ofM_HpStartFuse"},
leaves=function(_,_)end,
endStats={},
controls={
{button="Stick",text="run - touch somebody to hand the bomb on"},
{button="A",text="jump"},
},
rules="Hand the bomb on before it goes off - whoever holds it when it blows is out. The last one left wins.",
}
OF.gamemodes.register(mode)
