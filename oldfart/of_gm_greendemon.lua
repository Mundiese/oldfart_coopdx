local bR=29
OF.gm_greendemon_speed=function()return bR end
local a1=90
local a2=700
local bq=2400
local aT=16
local U=3
local aK=40
local az=60
local bs=160
local bh=60
local bi=45
local aU=40
local bd=4
local a9=300
local a3=6
local aV=50
local aW=23328
local ad="alive"
local aA="out"
local ae="ofM_GdPlan"
local ay="ofGdPos"
local aP=nil
local plan={}
local N={}
local R={}
local a4={}
local ab=nil
local a5={}
local X=0
local bO=false
local aG=false
local al=false
local aB=false
local aQ=false
local bE=600
local am=0
local G={}
local P=0
local O=false
local aO=false
local J=0
local function b2()
return(OF.modifiers~=nil and OF.modifiers.DEMON_REACH)or a1
end
local function a6()
return(OF.modifiers~=nil and OF.modifiers.DEMON_START)or a2
end
local ap=5
local bF=1
local aq=48
local function aR(t)
local bA=(tonumber(t)or 0)-U
if bA<0 then return false,nil end
local phase=bA%ap
if bA>=ap and phase<bF then return true,nil end
return false,math.max(1,math.ceil(ap-phase))
end
OF.gm_greendemon_burst=function(t)return aR(t)end
OF.gm_greendemon_burst_speed=function()return aq end
local function bt(t)
if aR(t)then return aq end
return bR
end
OF.gm_greendemon_step_at=function(t)return bt(t)end
local function bG()
return OF.gamemodes.option_now("path")=="ground"
end
local bH="0123456789abcdefghijklmnopqrstuvwxyz"
local function aL(n)
return bH:sub(n+1,n+1)
end
local function ah(c)
local at=bH:find(c,1,true)
return at~=nil and(at-1)or nil
end
local function aC(v)
local n=math.floor((tonumber(v)or 0)/2+0.5)+aW
n=math.max(0,math.min(36*36*36-1,n))
local a=math.floor(n/1296)
local b=math.floor((n-a*1296)/36)
return aL(a)..aL(b)..aL(n-a*1296-b*36)
end
local function ai(s)
local a,b,c=ah(s:sub(1,1)),ah(s:sub(2,2)),ah(s:sub(3,3))
if a==nil or b==nil or c==nil then return nil end
return(a*1296+b*36+c-aW)*2
end
local function aH(x,y,z)
return aC(x)..aC(y)..aC(z)
end
local function av(s)
local x=ai(s:sub(1,3))
local y=ai(s:sub(4,6))
local z=ai(s:sub(7,9))
if x==nil or y==nil or z==nil then return nil end
return x,y,z
end
local function ba()
local text=gGlobalSyncTable[ae]
if type(text)~="string"then text=""end
if text==aP then return end
aP=text
plan,N={},{}
for at=1,#text-10,11 do
local id=ah(text:sub(at,at))
local t=text:sub(at+1,at+1)
local x,y,z=av(text:sub(at+2,at+10))
if id~=nil and x~=nil and plan[id]==nil then
plan[id]={target=ah(t),x=x,y=y,z=z}
table.insert(N,id)
end
end
end
local function bP(aD)
local row=gPlayerSyncTable[aD]
local text=row~=nil and row[ay]or nil
local cf=OF.traffic
if cf~=nil and cf.peer_read~=nil and gNetworkPlayers[aD]~=nil then
local bQ,b3=cf.peer_read(cf.PEER_DEMON,gNetworkPlayers[aD].globalIndex)
if b3 then text=bQ end
end
local out={}
if type(text)~="string"then return out,""end
for at=1,#text-9,10 do
local id=ah(text:sub(at,at))
local x,y,z=av(text:sub(at+1,at+9))
if id~=nil and x~=nil then out[id]={x=x,y=y,z=z}end
end
return out,text
end
local function bj()
return OF.gamemodes.role(0)==aA
end
local function ag()
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(ad))do
if OF.gamemodes.in_contention(entry.localIndex)then
table.insert(list,entry)
end
end
return list
end
local function bk(bI)
if bI==nil then return nil end
local i=network_local_index_from_global(bI)
if i==nil or i>=MAX_PLAYERS then return nil end
return i
end
local function T(bB)
return network_global_index_from_local(bB)
end
local function bJ(aE)
if aE==nil then return false end
local np,me=gNetworkPlayers[aE],gNetworkPlayers[0]
if np==nil or me==nil or not np.connected then return false end
if aE==0 then return true end
if np.currLevelNum~=me.currLevelNum then return false end
if np.currAreaIndex~=me.currAreaIndex then return false end
return np.currPositionValid~=false
end
local function aS(x,y,z)
local f=OF.util.optional("find_floor_height",nil,x,y,z)
if f==nil or f<=-10000 then return nil end
return f
end
local function b5(d,cg,ty,ch,step)
local dx,dy,dz=cg-d.x,ty-d.y,ch-d.z
local aj=math.sqrt(dx*dx+dy*dy+dz*dz)
if aj<0.001 then return end
local s=math.min(step,aj)
d.x,d.y,d.z=d.x+dx/aj*s,d.y+dy/aj*s,
d.z+dz/aj*s
local ground=aS(d.x,d.y+200,d.z)
if ground~=nil and d.y<ground+aK then d.y=ground+aK end
end
local function walk(d,cx,cz,s)
local nx,nz=d.x+cx*s,d.z+cz*s
local b6=OF.util.optional("collision_find_surface_on_ray",nil,
d.x,d.y-aK+60,d.z,cx*(s+aU),0,cz*(s+aU))
if b6~=nil and b6.surface~=nil then return false end
local ground=aS(nx,d.y-aK+bs,nz)
if ground==nil then return false end
d.x,d.z,d.y=nx,nz,ground+aK
return true
end
local function b4(d,tx,ci,tz,step)
if(d.climb or 0)>0 then
d.climb=d.climb-1
b5(d,tx,ci,tz,step)
return
end
local dx,dz=tx-d.x,tz-d.z
local bC=math.sqrt(dx*dx+dz*dz)
if bC<1 then
local ground=aS(d.x,d.y+bs,d.z)
if ground~=nil then d.y=ground+aK end
return
end
local s=math.min(step,bC)
local ux,uz=dx/bC,dz/bC
if walk(d,ux,uz,s)
or walk(d,ux>=0 and 1 or-1,0,s*math.abs(ux))
or walk(d,0,uz>=0 and 1 or-1,s*math.abs(uz))then
d.stuck=0
return
end
d.stuck=(d.stuck or 0)+1
if d.stuck>=bh then
d.stuck=0
d.climb=bi
end
end
local function bu(d,m,step)
if m==nil or m.pos==nil then return end
if bG()then
b4(d,m.pos.x,m.pos.y+az,m.pos.z,step)
else
b5(d,m.pos.x,m.pos.y+az,m.pos.z,step)
end
end
local function aw(d)
if d~=nil and d.obj~=nil then
if OF.util.asks(OF.modifiers,"is_demon_object")
and OF.modifiers.is_demon_object(d.obj)then
OF.util.optional("obj_mark_for_deletion",nil,d.obj)
end
d.obj=nil
end
end
local function show(d)
local mine=d.obj~=nil and OF.util.asks(OF.modifiers,"is_demon_object")
and OF.modifiers.is_demon_object(d.obj)
if not mine then
d.obj=nil
if not OF.util.asks(OF.modifiers,"spawn_demon_object")then return end
d.obj=OF.modifiers.spawn_demon_object(d.x,d.y,d.z)
if d.obj==nil then return end
end
d.obj.oPosX,d.obj.oPosY,d.obj.oPosZ=d.x,d.y,d.z
end
local function bb()
for id,d in pairs(R)do
aw(d)
R[id]=nil
end
end
local function bK()
local me=T(0)
local parts={}
for _,id in ipairs(N)do
local p,d=plan[id],R[id]
if p~=nil and d~=nil and p.target==me then
table.insert(parts,aL(id)..aH(d.x,d.y,d.z))
end
end
return table.concat(parts)
end
local function cb(d,bw)
local dx,dy,dz=bw.x-d.x,bw.y-d.y,bw.z-d.z
if dx*dx+dy*dy+dz*dz>a9*a9 then
d.x,d.y,d.z=bw.x,bw.y,bw.z
else
d.x,d.y,d.z=d.x+dx*0.5,d.y+dy*0.5,d.z+dz*0.5
end
end
local function br()
ba()
local t=OF.gamemodes.since_start()
local aX=OF.gamemodes.state()==OF.gamemodes.ACTIVE and t>=U
local step=bt(t)
local a7=not bj()and OF.gamemodes.role(0)==ad
local bx=aX and step==aq
if bx and not aO and a7 then
for _,id in ipairs(N)do
if plan[id]~=nil and bk(plan[id].target)==0 then
OF.gamemodes.cue("hazard",nil,"gdlunge")
break
end
end
end
aO=bx
for id,d in pairs(R)do
if plan[id]==nil then
aw(d)
R[id]=nil
end
end
local rows={}
for _,id in ipairs(N)do
local p=plan[id]
local d=R[id]
if d==nil then
d={x=p.x,y=p.y,z=p.z,stuck=0,climb=0}
R[id]=d
end
local target=bk(p.target)
local visible=bJ(target)
if target==0 then
if a7 and aX then bu(d,gMarioStates[0],step)end
elseif target~=nil then
if rows[target]==nil then
local bX,text=bP(target)
rows[target]={parsed=bX,fresh=text~=a4[target]}
a4[target]=text
end
local b7=rows[target].parsed[id]
if aX and visible then bu(d,gMarioStates[target],step)end
if b7~=nil and rows[target].fresh then cb(d,b7)end
end
if visible then show(d)else aw(d)end
end
am=am+1
local count=#N
local bY=math.max(1,math.ceil(count/5))
local bZ=OF.util.optional("count_unimportant_objects",false)
if aX and not(type(bZ)=="number"and bZ>600)then
for n,id in ipairs(N)do
local d=R[id]
if d~=nil and d.obj~=nil and(am+n)%bY==0
and OF.util.asks(OF.modifiers,"demon_sparkle")then
OF.modifiers.demon_sparkle(d.obj)
end
end
end
X=X+1
if X>=bd then
X=0
local report=a7 and bK()or""
local ce=OF.traffic
if ce~=nil and ce.can_bytes~=nil and ce.can_bytes()then
if report~=ab then
ab=report
ce.peer_send(ce.PEER_DEMON,report)
end
if ce.trickle_due(a5,report,report=="")then
OF.util.publish_row(0,ay,report)
end
elseif report~=ab then
ab=report
OF.util.publish_row(0,ay,report)
end
end
if aX and not bO then
bO=true
end
end
local function bf()
local m=gMarioStates[0]
if m==nil or m.pos==nil then return nil end
local best=nil
for _,id in ipairs(N)do
local d=R[id]
if d~=nil and d.obj~=nil then
local dx,dy,dz=m.pos.x-d.x,m.pos.y+az-d.y,m.pos.z-d.z
local b8=math.sqrt(dx*dx+dy*dy+dz*dz)
if best==nil or b8<best then best=b8 end
end
end
return best
end
local function bL()
local best,bl=nil,nil
for _,entry in ipairs(ag())do
if entry.localIndex~=0 then
local near=OF.gamemodes.distance(0,entry.localIndex)or math.huge
if best==nil or near<bl then
best,bl=entry,near
end
end
end
if best==nil then return nil end
return T(best.localIndex)
end
local function bn(m)
if not OF.util.asks(OF.spectate,"start")then return end
if OF.util.menu_has_screen()then return end
OF.input.poll(m)
if not OF.input.pressed(L_JPAD)then return end
if OF.spectate.is_active()then
OF.spectate.stop()
aG=false
return
end
local b_=bL()
if b_==nil then
OF.util.report(false,"There is nobody left to watch.")
return
end
aG=OF.spectate.start(b_)==true
end
local function bU()
OF.gamemodes.set_role(0,aA)
OF.util.publish_row(0,"ofGmTime",OF.gamemodes.since_start())
ab=""
a5={sent="",written=true}
OF.util.publish_row(0,ay,"")
if OF.util.asks(OF.traffic,"can_bytes")and OF.traffic.can_bytes()then
OF.traffic.peer_send(OF.traffic.PEER_DEMON,"")
end
end
local function bV()
local used={}
for _,h in ipairs(G)do used[h.id]=true end
for _=1,36 do
local id=P
P=(P+1)%36
if not used[id]then return id end
end
return nil
end
local ao
local function aI(ax,x,y,z)
if#G>=aT then return false end
local id=bV()
if id==nil then return false end
if x==nil then
local m=gMarioStates[ax]
if m==nil or m.pos==nil then return false end
if not ao(ax)then return false end
local back=a6()
if OF.gm_greendemon_on_arena==true then back=math.max(back,bq)end
x=m.pos.x-sins(m.faceAngle.y)*back
y=m.pos.y+az
z=m.pos.z-coss(m.faceAngle.y)*back
end
table.insert(G,{id=id,target=T(ax),
x=x,y=y,z=z})
return true
end
function ao(aY)
local b0=gNetworkPlayers[aY]
if b0==nil or not b0.connected then return false end
if aY==0 then return true end
local me=gNetworkPlayers[0]
return b0.currLevelNum==me.currLevelNum
and b0.currAreaIndex==me.currAreaIndex
and b0.currPositionValid~=false
end
local function bD(h,cc)
local best,a8=nil,nil
for _,entry in ipairs(cc)do
local m=gMarioStates[entry.localIndex]
if ao(entry.localIndex)and m~=nil and m.pos~=nil then
local dx,dy,dz=m.pos.x-h.x,m.pos.y-h.y,m.pos.z-h.z
local b9=math.sqrt(dx*dx+dy*dy+dz*dz)
if best==nil or b9<a8 then best,a8=entry,b9 end
end
end
return best,a8
end
local function bo()
local parts={}
for _,h in ipairs(G)do
local t=h.target~=nil and h.target<36 and aL(h.target)or"-"
table.insert(parts,aL(h.id)..t..aH(h.x,h.y,h.z))
end
local text=table.concat(parts)
local cd=OF.gamemodes.room_key~=nil and OF.gamemodes.room_key(ae)or gGlobalSyncTable[ae]
if text~=(cd or"")then
OF.util.publish(ae,text)
end
end
function OF.gm_greendemon_wanted(players,seconds)
local start=math.max(1,math.ceil((players or 1)/8))
return math.min(aT,start+math.max(0,math.floor((seconds or 0)/40)))
end
local function bM()
local ak=ag()
local bp={}
for _,entry in ipairs(ak)do bp[T(entry.localIndex)]=entry end
local changed=false
for _,h in ipairs(G)do
local d=R[h.id]
if d~=nil then h.x,h.y,h.z=d.x,d.y,d.z end
end
if not O and#ak>0 then
O=true
if aI(ak[OF.rng.int("greendemon",#ak)].localIndex)then changed=true end
end
if O and#ak>0 then
local wanted=OF.gm_greendemon_wanted(#OF.gamemodes.participants(),
OF.gamemodes.since_start())
if#G<wanted then
if aI(ak[OF.rng.int("greendemon",#ak)].localIndex)then changed=true end
end
end
J=J+1
local b1=J>=a3
if b1 then J=0 end
for _,h in ipairs(G)do
local holding=h.target~=nil and bp[h.target]~=nil
if b1 or not holding then
local best,bW=bD(h,ak)
if best~=nil then
local g=T(best.localIndex)
local keep=false
if holding and g~=h.target then
local ca=bp[h.target]
local m=gMarioStates[ca.localIndex]
if ao(ca.localIndex)and m~=nil and m.pos~=nil then
local dx,dy,dz=m.pos.x-h.x,m.pos.y-h.y,m.pos.z-h.z
keep=math.sqrt(dx*dx+dy*dy+dz*dz)
<=bW+aV
else
keep=true
end
end
if not keep and g~=h.target then
h.target=g
changed=true
end
elseif not holding and#ak>0 then
local g=T(ak[OF.rng.int("greendemon",#ak)].localIndex)
if g~=h.target then
h.target=g
changed=true
end
elseif not holding and h.target~=nil then
h.target=nil
changed=true
end
end
end
if changed then bo()end
end
local mode={
key="greendemon",
caps={tiebreak=false},
name="Green Demon",
blurb="1-UPs come after you - one touch and you are out",
aims={[ad]="Keep moving - a 1-UP is coming, and one touch is out."},
how="A 1-UP is loose, and it goes after whoever is nearest.\n"
.."Another joins it every forty seconds.\n"
.."Whoever it reaches is out.\n"
.."It is only a little slower than a run, so keep running.\n"
.."Whether it flies or keeps to the floor is set below.\n"
.."Last one uncaught wins, or everybody left at the buzzer.",
minPlayers=2,
maps={"bowser1","bowser2","bowser3","desert_cage","ice_donut","the_plate","aquarium"},
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=150,
target={name="round length",asks="Round length",clock=true,
help="the round ends here if anybody is still running",
default=150,min=60,max=600,step=30},
out_cause=function()return OF.lang.t("Caught by the Green Demon")end,
teams=false,
paintsModels=true,
resultsBy="survival",
saysOut=true,
lensRole=aA,
music=SEQ_LEVEL_SPOOKY,
options={
{key="path",name="1-UP path",
help="flying is the original; the floor makes walls count",
choices={
{key="fly",name="through walls",
help="flies at you through anything, like the original"},
{key="ground",name="along the floor",
help="walls hold it up for a moment - then it climbs"},
}},
},
}
function mode.setup(players,aM)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,ad)
end
if aM==nil or tonumber(aM.limit)==nil then
OF.gamemodes.set_round_clock(OF.util.clamp(
math.floor(tonumber(aM~=nil and aM.target)
or OF.gamemodes.target_for(mode.key)or mode.target.default),
mode.target.min,mode.target.max))
end
end
local function aJ()
bb()
aP=nil
plan,N={},{}
a4={}
ab=nil
a5={}
if OF.traffic~=nil then OF.traffic.peer_forget(OF.traffic.PEER_DEMON)end
X=0
bO=false
aB=false
aQ=false
am=0
G={}
P=0
O=false
J=0
end
function mode.on_start()
aJ()
local here=OF.gamemodes.here_place(0)
local starts=here~=nil and OF.gamemodes.surveyed_list(here,"sbStart",1)or nil
OF.gm_greendemon_on_arena=starts~=nil and#starts>0
aG=false
al=false
end
function mode.scenery()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.round_screen()then
bb()
return
end
br()
end
function mode.update()
if OF.gamemodes.role(0)~=ad then return end
local t=OF.gamemodes.since_start()
if t<U then
OF.gamemodes.tick_down(math.ceil(U-t))
return
end
local m=gMarioStates[0]
if m~=nil then
if(m.health or 0)<0x880 then m.health=0x880 end
m.hurtCounter=0
end
local near=bf()
if near~=nil and near<b2()then
bU()
return
end
local bz=mode.chasing_me()
local bS=near~=nil and near<bE
if(bz and not aB)or(bS and not aQ)then
OF.gamemodes.cue("hazard")
end
aB,aQ=bz,bS
end
function mode.before_mario_update(m)
if bj()then
OF.gamemodes.set_ghost(true)
bn(m)
end
end
function mode.host_update()
bM()
local bg=ag()
if#bg==1 and#OF.gamemodes.still_here()>1 then
OF.gamemodes.finish("@ won.",
bg[1].np.name,bg[1].np.name)
elseif#bg==0 then
OF.gamemodes.finish("The Green Demon caught everybody.")
end
end
function mode.on_timeout()
local aa=ag()
if#aa==0 then
OF.gamemodes.finish("The Green Demon caught everybody.")
return
end
if#aa==1 then
OF.gamemodes.finish("@ won.",aa[1].np.name,
aa[1].np.name)
return
end
local names={}
for _,entry in ipairs(aa)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#aa==1 and"Time - 1 player won."or"Time - @ players won.",{names=names},
tostring(#aa))
end
function mode.cleanup()
if aG and OF.util.asks(OF.spectate,"stop")then OF.spectate.stop()end
aG=false
OF.util.publish_row(0,ay,"")
if OF.util.is_host()then OF.util.publish(ae,"")end
aJ()
end
function mode.terms()
return OF.lang.t("last uncaught wins - 1-UPs after the nearest, more as it goes")
end
function mode.standing(aZ)
if OF.gamemodes.role(aZ)==aA then return"OUT"end
if not OF.util.can_play(aZ)then return"AWAY"end
return nil
end
local function a_(t)
local aF,left=aR(t)
if not aF then al=false end
if not aF and left==nil then return nil end
local text=aF and OF.lang.t("SPEED BURST")
or OF.lang.fill("Burst in @s",tostring(left))
if aF and not al then
al=true
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("roundstate",OF.lang.t("SPEED BURST"),nil)
end
end
return text
end
mode.burst_chip=a_
function mode.hud()
if bj()then
OF.gamemodes.out_banner()
return
end
local t=OF.gamemodes.since_start()
local bT=OF.util.asks(OF.hud,"state_line")and OF.hud.state_line or function()end
if t<U then
bT("wake",OF.lang.t("Wakes in"),{prio=50,tone="warn",
figure=math.ceil(U-t)})
return
end
a_(t)
if mode.chasing_me()then
bT("after",OF.lang.t("It's after you"),{prio=85,tone="bad",urgent=true})
end
end
function mode.chasing_me()
local me=T(0)
if me==nil then return false end
for _,id in ipairs(N)do
local p=plan[id]
if p~=nil and p.target==me then return true end
end
return false
end
function mode.demon_copies()
return R
end
function mode.host_demons()
return G
end
mode.pack_spot=aH
mode.add_demon=aI
mode.unpack_spot=av
mode.contract={
syncKeys={"ofM_GdPlan"},
leaves=function(_,_)end,
endStats={},
controls={
{button="Stick",text="run"},
{button="A",text="jump"},
},
rules="Keep away from the 1-UPs - whoever it reaches is out. The last one uncaught wins.",
}
local function bN()
local list={}
for i,h in ipairs(G)do
list[i]={id=h.id,target=h.target,x=h.x,y=h.y,z=h.z}
end
return{demons=list,nextId=P,planned=O,tick=J}
end
local function a0()
G={}
ba()
local top=-1
for _,id in ipairs(N)do
local p=plan[id]
table.insert(G,{id=id,target=p.target,x=p.x,y=p.y,z=p.z})
if id>top then top=id end
end
P=(top+1)%36
O=#G>0
J=0
end
mode.leadPin={
hand=true,
backup=300,
keys={ae},
save=bN,
load=function(aN)
if type(aN)~="table"or type(aN.demons)~="table"then return a0()end
G={}
for _,h in ipairs(aN.demons)do
if type(h)=="table"and tonumber(h.id)~=nil then
table.insert(G,{id=tonumber(h.id),target=tonumber(h.target),
x=tonumber(h.x)or 0,y=tonumber(h.y)or 0,z=tonumber(h.z)or 0})
end
end
P=tonumber(aN.nextId)or 0
O=aN.planned==true
J=tonumber(aN.tick)or 0
end,
adopt=a0,
}
OF.gamemodes.register(mode)
