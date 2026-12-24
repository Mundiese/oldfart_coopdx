OF=OF or{}
OF.gm_splitsecond=OF.gm_splitsecond or{}
local G=OF.gm_splitsecond
OF.splitgames=OF.splitgames or{}
OF.mgkit=OF.mgkit or{}
local aD=OF.splitgames
local kit=OF.mgkit
local K={}
G.K=K
K.KEY="splitsecond"
K.ROLE="playing"
K.GHOST="ghost"
K.CFG="ofM_SqCfg"
K.NOW="ofM_SqNow"
K.TAKE="ofM_SqTake"
K.RES="ofM_SqRes"
K.PTS="ofM_SqPts"
K.LIFE="ofM_SqLife"
K.CLR="ofM_SqClr"
K.STK="ofM_SqStk"
K.BOS="ofM_SqBos"
K.BOO="ofM_SqBoo"
K.REPORT="ofSqV"
K.ROUND_KEYS={"ofM_SqCfg","ofM_SqNow","ofM_SqTake","ofM_SqRes","ofM_SqPts","ofM_SqLife",
"ofM_SqClr","ofM_SqStk","ofM_SqBos","ofM_SqBoo"}
K.PLACE="splitstage"
K.MAPS={K.PLACE}
K.FIRST,K.LEAD,K.RESULT=1.2,0.35,1.6
K.SPEED_EVERY=5
K.HEARTS_CAP=60
K.WORTH,K.BOSS_WORTH,K.FINAL_MUL=1,3,2
K.SILENT_MISS=2
K.GHOST_ALPHA,K.GHOST_OWN=0x60,0x90
local ai=nil
local function J()
if ai==nil then
ai={
pts=kit.ledger(K.PTS,2),life=kit.ledger(K.LIFE,2),clr=kit.ledger(K.CLR,2),
stk=kit.ledger(K.STK,2),bos=kit.ledger(K.BOS,2),boo=kit.ledger(K.BOO,2),
}
end
return ai
end
G.books=J
function G.cfg()
local s=gGlobalSyncTable[K.CFG]
if type(s)~="string"then return{format="points",hearts=3,total=25,boss=8}end
local f,h,t,b=string.match(s,"^(%a+) (%d+) (%d+) (%d+)$")
return{format=f or"points",hearts=tonumber(h)or 3,total=tonumber(t)or 25,boss=tonumber(b)or 8}
end
local a_,U=nil,nil
function G.now()
local s=gGlobalSyncTable[K.NOW]
if type(s)~="string"or s==""then return nil end
if s==a_ then return U end
local seq,b7,seed,n,t0,intro,b8,level,flags=string.match(s,
"^(%d+) (%d+) (%d+) (%d+) ([%d%.]+) ([%d%.]+) ([%d%.]+) (%d+) (%d+)$")
a_=s
if seq==nil then U=nil return nil end
flags=tonumber(flags)or 0
U={seq=tonumber(seq),index=tonumber(b7),seed=tonumber(seed),n=tonumber(n),
t0=tonumber(t0),intro=tonumber(intro),dur=tonumber(b8),level=tonumber(level),
boss=flags%2==1,final=math.floor(flags/2)%2==1,round=math.floor(flags/4)}
return U
end
function G.pack_now(c)
local flags=(c.boss and 1 or 0)+(c.final and 2 or 0)+c.round*4
return string.format("%.0f %.0f %.0f %.0f %.2f %.2f %.2f %.0f %.0f",c.seq,c.index,c.seed,c.n,c.t0,c.intro,
c.dur,c.level,flags)
end
function G.take_of(k)
local s=gGlobalSyncTable[K.TAKE]
if type(s)~="string"or#s<k then return nil end
local c=string.sub(s,k,k)
if c=="."then return nil end
return kit.from36(c)
end
function G.result_of(g)
local s=gGlobalSyncTable[K.RES]
if type(s)~="string"then return nil,nil end
local seq,bo=string.match(s,"^(%d+) (%S+)$")
if seq==nil or g==nil then return nil,nil end
return tonumber(seq),string.sub(bo,g+1,g+1),bo
end
local function N(ci)
local np=gNetworkPlayers[ci]
return np~=nil and np.globalIndex or nil
end
local function bw(cj)
local b9=gNetworkPlayers[cj]
local n=b9~=nil and b9.name or"?"
if OF.util.asks(OF.util,"plain")then n=OF.util.plain(n)end
return n
end
function G.field()
local out={}
for _,role in ipairs({K.ROLE,K.GHOST})do
for _,e in ipairs(OF.gamemodes.with_role(role))do out[#out+1]=e end
end
table.sort(out,function(a,b)return(a.np.globalIndex or 0)<(b.np.globalIndex or 0)end)
return out
end
function G.living()return OF.gamemodes.with_role(K.ROLE)end
local H={round=0,seq=0,cur=nil,nextAt=nil,bag={},lastBoss=nil,streak={},
takes={},started=0,over=false,silent={}}
G.H=H
local function az()
H.round,H.seq,H.cur,H.nextAt,H.bag,H.lastBoss=0,0,nil,nil,{},nil
H.streak,H.takes,H.started,H.over,H.silent={},{},0,false,{}
for _,l in pairs(J())do l:reset()end
end
local function aw()
if#H.bag==0 then
local list={}
for i,row in ipairs(aD.LIST)do
if not row.boss and(row.minPlayers==nil or#G.field()>=row.minPlayers)then list[#list+1]=i end
end
for i=#list,2,-1 do
local j=math.random(1,i)
list[i],list[j]=list[j],list[i]
end
H.bag=list
end
return table.remove(H.bag)
end
local function bd()
local list={}
for i,row in ipairs(aD.LIST)do
if row.boss and i~=H.lastBoss then list[#list+1]=i end
end
if#list==0 then return aw()end
local pick=list[math.random(1,#list)]
H.lastBoss=pick
return pick
end
function G.is_boss_round(round,bp)
if bp.format=="points"and round>=bp.total then return true end
return bp.boss>0 and round%bp.boss==0
end
function G.level_of(round)return math.min(#aD.SPEEDS-1,math.floor((round-1)/K.SPEED_EVERY))end
local function T()
local out={}
for k=1,16 do out[k]=H.takes[k]~=nil and kit.to36(H.takes[k],1)or"."end
OF.util.publish(K.TAKE,table.concat(out))
end
local function aH(now)
local bD=G.cfg()
H.round=H.round+1
H.seq=H.seq+1
if H.round==1 then H.started=#G.living()end
local bE=G.is_boss_round(H.round,bD)
local bR=bD.format=="points"and H.round>=bD.total
local index=bE and bd()or aw()
local level=G.level_of(H.round)
local row=aD.LIST[index]
local c={seq=H.seq,index=index,seed=math.random(1,999999),n=math.max(1,#G.field()),
t0=now+K.LEAD,intro=aD.intro_time(level),dur=aD.play_time(row,level),level=level,
boss=bE or row.boss==true,final=bR,round=H.round}
c.endAt=c.t0+c.intro+c.dur
H.cur=c
H.takes={}
T()
OF.util.publish(K.NOW,G.pack_now(c))
end
local function aj(li,c)
local row=aD.LIST[c.index]
if row.hostJudge then
local g=N(li)
for k=1,16 do
if H.takes[k]~=nil and H.takes[k]==g then return"pass"end
end
local s=gPlayerSyncTable[li]~=nil and gPlayerSyncTable[li][K.REPORT]or nil
if type(s)=="string"and tonumber(string.match(s,"^(%d+) f$"))==c.seq then return"fail"end
return nil
end
local s=gPlayerSyncTable[li]~=nil and gPlayerSyncTable[li][K.REPORT]or nil
if type(s)~="string"then return nil end
local seq,v=string.match(s,"^(%d+) (%a)$")
if tonumber(seq)~=c.seq then return nil end
return v=="p"and"pass"or(v=="f"and"fail"or nil)
end
G.report_of=aj
function G.fold(c,bY)
local R={}
for g=1,16 do R[g]="."end
local aN=bY.format=="hearts"
local bf=G.living()
local aO,bq,bk=0,0,0
local aP={}
for _,e in ipairs(bf)do
local v=aj(e.localIndex,c)
local g=e.np.globalIndex
if v==nil then
H.silent[g]=(H.silent[g]or 0)+1
if H.silent[g]>=K.SILENT_MISS then v="fail"end
else
H.silent[g]=0
end
aP[e.localIndex]=v
if v=="pass"then aO=aO+1 elseif v=="fail"then bq=bq+1 end
if v=="fail"and H.silent[g]==0 then bk=bk+1 end
end
local bF=aN and aO==0 and bk>=2
local ca=c.final and K.FINAL_MUL or 1
for _,e in ipairs(bf)do
local g=e.np.globalIndex
local v=aP[e.localIndex]
if v=="pass"then
J().pts:add(g,(c.boss and K.BOSS_WORTH or K.WORTH)*ca)
J().clr:add(g,1)
H.streak[g]=(H.streak[g]or 0)+1
if H.streak[g]>J().stk:of(g)then J().stk:set(g,H.streak[g])end
if c.boss then
J().bos:add(g,1)
if aN and J().life:of(g)<bY.hearts then J().life:add(g,1)end
end
R[g+1]="p"
elseif v=="fail"then
H.streak[g]=0
R[g+1]="f"
if aN then
if bF then
R[g+1]="s"
else
local left=J().life:add(g,-1)
if left<=0 then
OF.gamemodes.set_role(e.localIndex,K.GHOST)
R[g+1]="x"
end
end
end
end
end
for _,e in ipairs(OF.gamemodes.with_role(K.GHOST))do
local g=e.np.globalIndex
if R[g+1]=="."then
local v=aj(e.localIndex,c)
if v=="pass"and not aD.LIST[c.index].hostJudge then
J().boo:add(g,1)
R[g+1]="G"
elseif v~=nil then
R[g+1]="g"
end
end
end
OF.util.publish(K.RES,c.seq.." "..table.concat(R))
return R
end
function G.is_over(bZ)
if bZ.format=="points"then return H.round>=bZ.total end
local br=#G.living()
if br==0 then return true end
if H.started>=2 and br<=1 then return true end
return H.round>=K.HEARTS_CAP
end
function G.standings()
local rows={}
local bG=G.cfg().format=="hearts"
for _,e in ipairs(G.field())do
local g=e.np.globalIndex
local bs=OF.gamemodes.role(e.localIndex)==K.ROLE
local bH=bG and(bs and J().life:of(g)or 0)or 0
rows[#rows+1]={localIndex=e.localIndex,name=bw(e.localIndex),g=g,alive=bs,
life=bH,pts=J().pts:of(g),clr=J().clr:of(g),boo=J().boo:of(g),
value=bH*100000+J().pts:of(g)*100+J().clr:of(g)}
end
table.sort(rows,function(a,b)
if a.value~=b.value then return a.value>b.value end
return a.g<b.g
end)
return rows
end
local function ax()
if H.over then return end
H.over=true
local rows=G.standings()
local top,bg=rows[1],rows[2]
if top==nil then
OF.gamemodes.finish("Nobody is left on the stage.")
return
end
if bg~=nil and bg.value==top.value then
OF.gamemodes.finish(OF.lang.fill("A draw - @ points at the top.",tostring(top.pts)))
return
end
if G.cfg().format=="hearts"then
OF.gamemodes.finish(OF.lang.fill("@ is the last one standing.",top.name),top.name,top.name)
else
OF.gamemodes.finish(OF.lang.fill((top.pts==1 and"@ wins with 1 point."or"@ wins with @ points."),top.name,tostring(top.pts)),top.name,top.name)
end
end
function G.host_tick(now)
if H.over then return end
local bI=G.cfg()
local c=H.cur
if c==nil then
if H.nextAt==nil then H.nextAt=now+K.FIRST end
if now>=H.nextAt then aH(now)end
return
end
if not c.applied and now>=c.endAt+aD.GRACE then
c.applied=true
G.fold(c,bI)
c.overAfter=G.is_over(bI)
end
if c.applied and now>=c.endAt+aD.GRACE+K.RESULT then
if c.overAfter or G.is_over(bI)then ax()else aH(now)end
end
end
function G.claim(cb,a,b)
local c=H.cur
if c==nil or a~="c"..tostring(c.seq)or not aD.LIST[c.index].hostJudge then return false,"Too late."end
if OF.gamemodes.role(cb)~=K.ROLE then return false,"Ghosts keep no coins."end
local now=OF.gamemodes.since_start()
if now<c.t0+c.intro-0.1 or now>c.endAt+0.3 then return false,"Not now."end
local k=math.floor(tonumber(b)or 0)
local g=N(cb)
if k<1 or k>16 or g==nil or H.takes[k]~=nil then return false,"Taken."end
for j=1,16 do if H.takes[j]==g then return false,"One each."end end
H.takes[k]=g
T()
return true
end
local bh={box="of_ak_box_col",ice="of_ak_ice_col",lava="of_ak_lava_col"}
local aQ=setmetatable({},{__mode="k"})
local ak={}
local function bx(kind)
if kind==false or kind==nil then return nil end
if ak[kind]~=nil then return ak[kind]or nil end
local m=OF.util.optional("smlua_collision_util_get",nil,bh[kind]or bh.box)
if m==nil then
local data=_G["gGlobalObjectCollisionData"]
m=data~=nil and data["breakable_box_seg8_collision_08012D70"]or nil
end
ak[kind]=m or false
return m
end
local function a1(o)
local h=aQ[o]
if h==nil then return end
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=0,0,0
o.oMoveAnglePitch,o.oMoveAngleYaw,o.oMoveAngleRoll=0,0,0
o.oCollisionDistance,o.oDrawingDistance=20000,20000
end
local function a2(o)
local h=aQ[o]
if h==nil then return end
local b_=o.header~=nil and o.header.gfx or nil
if b_~=nil then b_.skipInViewCheck=true end
if h.done then return end
h.done=true
local col=bx(h.mesh)
if col~=nil then
o.collisionData=col
OF.util.optional("obj_scale_xyz",nil,o,h.w,h.h,h.d)
h.handle=OF.util.optional("load_static_object_collision",nil)
end
if h.shape then
OF.util.optional("obj_scale_xyz",nil,o,1,1,1)
else
OF.util.optional("obj_scale_xyz",nil,o,h.w,h.h,h.d)
end
end
G.PIECE=nil
if type(hook_behavior)=="function"then
local ok,id=pcall(hook_behavior,nil,OBJ_LIST_SURFACE or 9,false,a1,a2,"of split piece")
if ok then G.PIECE=id end
end
local aa=nil
local function aW()
if aa~=nil then return aa or nil end
local id=OF.spawner~=nil and OF.spawner.SHAPE_MODEL_ID or nil
if id==nil then
id=OF.util.optional("smlua_model_util_get_id",nil,(OF.stretch and OF.stretch.SHAPE_MODEL)or"of_shape_geo")
if id==E_MODEL_ERROR_MODEL then id=nil end
end
aa=id or false
return id
end
local function aX(row,slug,bl)
if G.PIECE==nil or not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
local model,params=nil,nil
local tex=OF.util.asks(OF.spawner,"block_index")and OF.spawner.block_index(slug)or nil
if tex~=nil and OF.util.asks(OF.stretch,"shape_encode")then
model=aW()
if model~=nil then params=OF.stretch.shape_encode(0,tex,row.w,row.h,row.d)end
end
if params==nil then model=kit.block_model(slug)end
if model==nil then return nil end
local h={w=row.w,h=row.h,d=row.d,mesh=bl,shape=params~=nil}
local o=OF.slots.spawn_non_sync(G.PIECE,model,row.x,row.y,row.z,function(n)
aQ[n]=h
if params~=nil then n.oBehParams=params end
end)
if o~=nil then aQ[o]=h end
return o
end
local function al(o)
if o==nil then return end
local h=aQ[o]
if h~=nil and h.handle~=nil then
if OF.util.alive(h.handle)then OF.util.optional("remove_static_object_collision",nil,h.handle)end
h.handle=nil
end
if OF.util.owns(o)then OF.util.drop_own(o)end
end
local aA={}
aA.__index=aA
local function aI()return setmetatable({plan=nil,built={}},aA)end
function aA:clear()
for id,b in pairs(self.built)do
al(b.o)
self.built[id]=nil
end
self.plan=nil
end
function aA:show(ck,t)
if self.plan~=ck then
self:clear()
self.plan=ck
end
for _,row in ipairs(ck.pieces)do
local slug,aR=aD.piece_state(row,t)
local want=slug~=nil and(slug..":"..tostring(aR))or nil
local b=self.built[row.id]
if b~=nil and(b.key~=want or not OF.util.owns(b.o))then
al(b.o)
self.built[row.id]=nil
b=nil
end
if b==nil and want~=nil then
self.built[row.id]={key=want,o=aX(row,slug,aR)}
end
end
end
local stage,ab=aI(),aI()
local am,O=nil,nil
local ay=nil
local function a3()
if ay==nil then ay=kit.pool()end
return ay
end
G.stage=stage
function G.forget_level()
stage.built,stage.plan={},nil
ab.built,ab.plan={},nil
end
local aY={
shell=function()return E_MODEL_KOOPA_SHELL end,
bobomb=function()return E_MODEL_BLACK_BOBOMB end,coin=function()return E_MODEL_YELLOW_COIN end,
switch=function()return E_MODEL_PURPLE_SWITCH end,flame=function()return E_MODEL_RED_FLAME end,
crate=function()return E_MODEL_BREAKABLE_BOX end,goomba=function()return E_MODEL_GOOMBA end,
star=function()return E_MODEL_STAR end,
}
local ad={bobomb="bobomb_seg8_anims_0802396C",goomba="goomba_seg8_anims_0801DA4C"}
local ao=0
local function bn(id,name,x,y,z,ap)
local mf=aY[name]
local model=mf~=nil and mf()or nil
if model==nil then return end
ap=ap or{}
local yaw=ap.yaw
local m=gMarioStates[0]
if ap.faceMe and m~=nil and m.pos~=nil and atan2s~=nil then
yaw=atan2s(m.pos.z-z,m.pos.x-x)%0x10000
end
local o=a3():put(id,model,x,y,z,{yaw=yaw,roll=ap.roll,scale=ap.flat and{1.3,0.25,1.3}or ap.scale,
anims=ad[name],billboard=name=="flame"or name=="coin"})
if o==nil then return end
if name=="coin"or name=="flame"then o.oAnimState=math.floor(ao/2)%8 end
if ad[name]~=nil then
if o.oAnimations==nil and gObjectAnimations~=nil then o.oAnimations=gObjectAnimations[ad[name]]end
if o.oAnimations~=nil then
OF.util.optional("obj_init_animation_with_accel_and_sound",nil,o,ap.anim or 0,1.0)
end
end
end
local C={seq=nil,P=nil,L=nil,snapped=nil,told=nil,heard=nil,speedSaid=0,
verdictAt=nil,verdict=nil,fellAt=nil,resSeen=nil,lastPts=nil,callAt=nil}
G.C=C
local function hz()return OF.gamemodes.hazard_time()or 0 end
local function P()return OF.util.asks(OF.hud,"now")and OF.hud.now()or 0 end
local function aS(cl)local r=OF.gamemodes.role(cl or 0)return r==K.ROLE or r==K.GHOST end
local function aq()
local now=G.now()
if now==nil then return nil,nil end
if C.seq~=now.seq then
C.seq=now.seq
C.P=aD.plan(now.index,now.seed,now.n,now.level)
C.L=C.P~=nil and aD.begin(C.P)or nil
C.snapped,C.told,C.verdict,C.verdictAt,C.callAt=nil,nil,nil,nil,nil
end
return now,C.P
end
local function bz()
local list=G.field()
local me=N(0)
for k,e in ipairs(list)do if e.np.globalIndex==me then return k,#list end end
return 1,math.max(1,#list)
end
local function ah(cp)
local m=gMarioStates[0]
if m==nil or cp==nil then return end
local k,n=bz()
local x,y,z,yaw=aD.spot_of(cp,k,n)
kit.snap(x,y+2,z,yaw)
m.health=0x880
m.hurtCounter=0
end
local function report(seq,v)
OF.util.publish_row(0,K.REPORT,string.format("%.0f %s",seq,v=="pass"and"p"or"f"))
end
local function X(v,a4)
C.verdict,C.verdictAt=v,P()
if v=="pass"then
OF.gamemodes.cue("good")
if OF.util.asks(OF.hud,"flash")then OF.hud.flash(C.verdictAt,0.12,6)end
else
OF.gamemodes.cue("bad")
end
if a4 then return end
end
aD.on_sfx=function(name)
local s=({coin=SOUND_GENERAL_COIN,star=SOUND_MENU_STAR_SOUND,pop=SOUND_GENERAL2_PURPLE_SWITCH,
["break"]=SOUND_GENERAL_BREAK_BOX,stomp=SOUND_ACTION_BOUNCE_OFF_OBJECT})[name]
if s~=nil then OF.gamemodes.round_sound_throttled("sq"..name,2,s,nil)end
end
aD.on_puff=function(x,y,z)kit.puff(x,y,z)end
aD.on_boom=function(x,y,z)kit.boom(x,y,z)end
aD.on_claim=function(k)
if C.seq~=nil then kit.ask("sqcoin"..C.seq,"c"..C.seq,k,0.25)end
end
aD.on_knock=function(m,fx,fz)
if m==nil or m.pos==nil then return end
local dx,dz=(fx or m.pos.x)-m.pos.x,(fz or m.pos.z)-m.pos.z
if dx*dx+dz*dz>1 then
local yaw=math.floor(math.atan(dx,dz)*32768/math.pi)
if yaw>32767 then yaw=yaw-65536 end
m.faceAngle.y=yaw
end
OF.util.optional("set_mario_action",nil,m,ACT_BACKWARD_AIR_KB,0)
m.vel.y,m.forwardVel=30,-28
end
function G.phase(now,t)
local aT=t-now.t0
if aT<0 then return"wait",aT-now.intro end
if aT<now.intro then return"intro",aT-now.intro end
if aT<now.intro+now.dur then return"play",aT-now.intro end
return"after",aT-now.intro
end
local function a5()
local now,b6=aq()
if now==nil or b6==nil then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local phase,t=G.phase(now,hz())
local a0=aS(0)and OF.util.can_play(0)
if phase=="wait"then return end
if C.snapped~=now.seq then
C.snapped=now.seq
C.callAt=P()
if a0 then ah(b6)end
OF.gamemodes.round_sound(OF.sounds.TICK)
if now.level>C.speedSaid and not now.boss then
C.speedSaid=now.level
if OF.util.asks(OF.hud,"banner")then OF.hud.banner("roundstate",OF.lang.t("SPEED UP!"),nil,{quiet=true})end
OF.gamemodes.cue("hazard")
end
if now.final then
if OF.util.asks(OF.hud,"banner")then OF.hud.banner("roundstate",OF.lang.t("FINAL ROUND"),OF.lang.t("double points"),{quiet=true})end
elseif now.boss then
if OF.util.asks(OF.hud,"banner")then OF.hud.banner("roundstate",OF.lang.t("BOSS STAGE"),nil,{quiet=true})end
end
end
if not a0 then return end
if phase=="intro"then
m.freeze=math.max(m.freeze or 0,math.min(10,math.ceil(-t*30)+1))
return
end
local L=C.L
if L==nil then return end
if b6.row.hostJudge then
if phase=="play"then aD.judge(b6,L,m,t)end
if C.told~=now.seq then
local mine=false
local me=N(0)
for k=1,16 do if G.take_of(k)==me then mine=true end end
if mine then
C.told=now.seq
L.result="pass"
X("pass",true)
elseif phase=="after"and t>=now.dur+0.4 then
C.told=now.seq
L.result="fail"
report(now.seq,"fail")
X("fail",true)
end
end
return
end
local r
if phase=="play"then r=aD.judge(b6,L,m,t)else r=aD.whistle(b6,L,m,now.dur)end
if r~=nil and C.told~=now.seq then
C.told=now.seq
report(now.seq,r)
X(r)
end
end
local function a6(cc)
if cc==nil or not cc.row.hostJudge then return end
cc.taken=cc.taken or{}
for k=1,16 do cc.taken[k]=G.take_of(k)~=nil or nil end
end
function G.here()
local cd=gNetworkPlayers[0]
if cd==nil or not OF.util.asks(OF.arena,"find")then return false end
local place=OF.arena.find(K.PLACE)
if place==nil or place.level==nil then return false end
return cd.currLevelNum==place.level
end
local function aJ()
stage:clear()
ab:clear()
a3():clear()
kit.booms_clear()
end
local function aB(bA)
if not bA or not G.here()then
aJ()
return
end
ao=ao+1
am=am or aD.frame_plan()
O=O or aD.home_plan()
ab:show(am,0)
local now,b1=aq()
if now~=nil and b1~=nil then
local phase,t=G.phase(now,hz())
if phase~="wait"then
a6(b1)
local tt=math.min(t,b1.dur)
stage:show(b1,tt)
if b1.row.props~=nil then b1.row.props(b1,tt,bn,C.L)end
elseif stage.plan==nil then
stage:show(O,0)
end
else
stage:show(O,0)
end
a3():sweep()
kit.booms_frame()
local m=gMarioStates[0]
if m~=nil and m.pos~=nil and m.pos.y<aD.NET_TOP+200 and aD.grounded(m)then
local bJ=now~=nil and select(1,G.phase(now,hz()))=="play"
if not bJ then
C.fellAt=C.fellAt or P()
if P()-C.fellAt>45 then
C.fellAt=nil
ah(stage.plan or O)
end
end
else
C.fellAt=nil
end
end
local function aU()
local me=N(0)
local seq,mine,aL=G.result_of(me)
if seq==nil or seq==C.resSeen or aL==nil then return end
C.resSeen=seq
local aE,of=0,0
for i=1,#aL do
local bS=string.sub(aL,i,i)
if bS=="p"then aE,of=aE+1,of+1
elseif bS=="f"or bS=="x"or bS=="s"then of=of+1 end
end
local now=P()
C.tally={cleared=aE,of=of,at=now,mine=mine,spared=string.find(aL,"s",1,true)~=nil}
if not OF.util.asks(OF.hud,"callout")then return end
if mine=="x"then
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("out",OF.lang.t("OUT OF HEARTS"),OF.lang.t("you are a ghost now - keep clearing for Boo points"))
end
elseif mine=="G"then
OF.hud.callout(OF.lang.t("Boo +1"),"info",now,true)
elseif mine=="s"then
OF.hud.callout(OF.lang.t("Everybody missed - no heart lost"),"info",now,true)
elseif mine=="f"and G.cfg().format=="hearts"then
OF.hud.callout(OF.lang.t("-1 heart"),"bad",now,true)
end
end
local function aK(now,bT,phase,t)
local H_=OF.hud
if H_==nil or not OF.util.asks(H_,"plate")then return end
local ce,cm=H_.screen()
local tick=P()
local cf=tick-(C.callAt or tick)
local cw=math.min(ce*0.62,760)
local ch=92
local cx=ce/2
local cy=cm*0.17
local clear=OF.util.asks(H_,"cluster_clear")and H_.cluster_clear(cx,cw/2)or nil
if clear~=nil then cy=math.max(cy,clear-(H_.MARKER~=nil and H_.MARKER.cap or 0)+ch/2)end
local bt=H_.punch~=nil and H_.punch(cf,1.25,3,3,6)or 1
local ae=1
if phase=="after"then ae=math.max(0,1-(t-now.dur)/0.6)end
if ae<=0 then return end
local bK=bT.tone or bT.row.tone
H_.plate(cx-cw/2,cy-ch/2,cw,ch,{alpha=ae,strip=bK,tint=now.boss and"bad"or nil})
local b2=bT.row.icon or"star"
if OF.util.asks(H_,"icon")then H_.icon(b2,cx-cw/2+52,cy,52*bt,bK,math.floor(255*ae))end
local word=bT.word or bT.row.word
H_.text_centred(OF.lang.t(word),cx+22,cy-10,"title",now.boss and"bad"or"ink",math.floor(255*ae),bt)
local sub=now.final and OF.lang.t("FINAL ROUND - double points")or(now.boss and OF.lang.t("BOSS STAGE")or OF.lang.t(bT.row.hint or""))
local got,need=nil,nil
if phase=="play"and bT.row.meter~=nil and C.L~=nil then
got,need=bT.row.meter(bT,C.L)
sub=OF.lang.fill("Progress: @ / @",tostring(math.floor(got or 0)),tostring(need or 0))
end
if sub~=""then H_.text_centred(sub,cx+22,cy+26,"body","ink2",math.floor(220*ae),1)end
if phase=="play"and OF.util.asks(H_,"meter")then
local left=math.max(0,1-t/now.dur)
local bB=left>0.5 and"good"or(left>0.25 and"warn"or"bad")
H_.meter(cx-cw/2,cy+ch/2+6,cw,left,bB,{alpha=math.floor(255*ae)})
local a7=math.ceil(now.dur-t)
if a7<=3 and a7~=C.lastTick then
C.lastTick=a7
OF.gamemodes.cue("tick",nil,nil,a7)
end
elseif phase=="intro"then
local into=math.ceil(-t)
if into>=1 then H_.text_centred(tostring(into),cx,cy+ch/2+34,"heading","accent",230,1)end
end
if need~=nil and OF.util.asks(H_,"meter")then
H_.meter(cx-cw/4,cy+ch/2+26,cw/2,math.min(1,(got or 0)/math.max(1,need or 1)),"accent")
end
end
G.draw_call=aK
local function aV()
local bL=OF.hud
if C.verdictAt==nil or C.verdict==nil or bL==nil then return end
local bu=(P())-C.verdictAt
if bu>50 then return end
local cn,co=bL.screen()
local bU=bu<38 and 255 or math.floor(255*(50-bu)/12)
local bV=bL.punch~=nil and bL.punch(bu,1.4,2,3,5)or 1
local pass=C.verdict=="pass"
local bW=OF.gamemodes.role(0)==K.GHOST
local word=pass and(bW and OF.lang.t("BOO!")or OF.lang.t("CLEAR!"))or OF.lang.t("MISS!")
bL.text_centred(word,cn/2,co*0.42,"display",pass and"good"or"bad",bU,bV)
end
local function aZ()
local bC=OF.hud
if bC==nil or not OF.util.asks(bC,"icon")then return end
local bM=G.cfg()
local sw,sh=bC.screen()
local me=N(0)
if bM.format=="hearts"then
if OF.gamemodes.role(0)==K.GHOST then
bC.text_centred(OF.lang.fill("GHOST - @ Boo points",tostring(J().boo:of(me))),sw/2,sh-70,
"body","info",220,1)
return
end
local n=J().life:of(me)
local size=26
local x0=sw/2-(bM.hearts-1)*(size+6)/2
for k=1,bM.hearts do
bC.icon("heart",x0+(k-1)*(size+6),sh-72,size,k<=n and"bad"or"out",
k<=n and 255 or 110,{empty=k>n})
end
else
bC.text_centred(OF.lang.fill("@ points",tostring(J().pts:of(me))),sw/2,sh-70,"body","accent",230,1)
end
end
local mode={
key="splitsecond",
name="Split Second",
blurb="microgames in quick fire - one call, a few seconds, faster and faster",
how="A call - \"Stand on GREEN\", \"Wall-kick to the gold\", \"Don't move\" -\n"
.."and you have a few seconds to do it. CLEAR or MISS, then the next one.\n"
.."Every five calls it gets faster; every eighth is a boss stage.\n"
.."Points: most cleared wins. Hearts: a miss costs one, the last one left wins -\n"
.."and a ghost keeps playing for Boo points.",
aims={[K.ROLE]="Do what the call says before the time runs out.",
[K.GHOST]="You are a ghost - clear the calls for Boo points."},
roleNoun={[K.GHOST]="Ghost"},
minPlayers=2,
maps=K.MAPS,
mods="night=8",
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=1800,
countsUp=true,
noClockCalls=true,
boardOwn=true,
music=SEQ_LEVEL_SLIDE,
teams=false,
hearsAll=true,
roundKeys=K.ROUND_KEYS,
boardTitle="Standings",
options={
{key="format",name="Format",
help="Points: most cleared wins. Hearts: a miss costs one, the last one left wins",
choices={
{key="points",name="Points",help="every microgame counts, the highest score after the last one wins"},
{key="hearts",name="Hearts",help="a miss costs a heart - out of hearts you play on as a ghost"},
}},
{key="hearts",name="Hearts",shownIf={format="hearts"},
help="how many hearts each player starts with",
choices={
{key="three",name="3 hearts",help="the classic"},
{key="one",name="1 heart",help="sudden death from the first call"},
{key="five",name="5 hearts",help="a long evening"},
}},
{key="rounds",name="Microgames",shownIf={format="points"},
help="how many microgames, the last one a final boss",
choices={
{key="twentyfive",name="25",help="about four minutes"},
{key="fifteen",name="15",help="a quick party"},
{key="forty",name="40",help="the long haul, to the top speed and beyond"},
}},
{key="boss",name="Boss stages",
help="how often a boss stage comes round",
choices={
{key="eight",name="every 8th",help="a boss now and then"},
{key="five",name="every 5th",help="bosses often"},
{key="off",name="off",help="no bosses (a Points game still ends on one)"},
}},
},
}
G.mode=mode
mode.seat={
take=function(a8)
local g=OF.gamemodes.global_of(a8)
if g==nil then return nil end
local kept={streak=H.streak[g],silent=H.silent[g]}
H.streak[g],H.silent[g]=nil,nil
return kept
end,
give=function(a9,kept,b3)
if b3~="back"or type(kept)~="table"then return end
local g=OF.gamemodes.global_of(a9)
if g==nil then return end
H.streak[g],H.silent[g]=kept.streak,kept.silent
end,
}
local bN={one=1,three=3,five=5}
local bO={fifteen=15,twentyfive=25,forty=40}
local b4={five=5,eight=8,off=0}
function mode.setup(players)
az()
local format=OF.gamemodes.option_now("format")=="hearts"and"hearts"or"points"
local bi=bN[OF.gamemodes.option_now("hearts")or"three"]or 3
local total=bO[OF.gamemodes.option_now("rounds")or"twentyfive"]or 25
local b5=b4[OF.gamemodes.option_now("boss")or"eight"]or 8
OF.util.publish(K.CFG,string.format("%s %.0f %.0f %.0f",format,bi,total,b5))
OF.util.publish(K.NOW,"")
OF.util.publish(K.RES,"")
T()
for _,l in pairs(J())do l:publish()end
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE)
if entry.np~=nil and format=="hearts"then J().life:set(entry.np.globalIndex,bi)end
end
H.started=#players
end
function mode.late_join(ag)
local bP=G.cfg()
local cg=gNetworkPlayers[ag]
if bP.format=="hearts"and H.round>0 then
OF.gamemodes.set_role(ag,K.GHOST)
return K.GHOST
end
if bP.format=="hearts"and cg~=nil then J().life:set(cg.globalIndex,bP.hearts)end
OF.gamemodes.set_role(ag,K.ROLE)
H.started=H.started+1
return K.ROLE
end
function mode.rejoin_zero(ba)
local g=N(ba)
if g~=nil then J().pts:set(g,0)end
end
function mode.on_start()
C.seq,C.P,C.L,C.snapped,C.told,C.verdict,C.verdictAt=nil,nil,nil,nil,nil,nil,nil
C.resSeen,C.tally,C.speedSaid,C.fellAt,C.lastPts,C.lastTick=nil,nil,0,nil,nil,nil
kit.forget_asks()
kit.register()
OF.util.publish_row(0,K.REPORT,"")
OF.util.publish_row(0,"ofScore",0)
end
function mode.lobby_update()
aB(true)
end
function mode.scenery()
local G_=OF.gamemodes
local on=G_.state()~=G_.OFF and not G_.sceneryGone and OF.util.round_screen()
aB(on)
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not G.here()then return end
a5()
aU()
local bQ=J().pts:of(N(0))
if bQ~=C.lastPts then
C.lastPts=bQ
OF.util.publish_row(0,"ofScore",bQ)
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
G.host_tick(OF.gamemodes.since_start())
end
mode.claim=G.claim
function mode.still_winnable()
if kit.alone_test()then return true end
return#G.field()>=2 or(G.cfg().format=="hearts"and#G.living()>=1 and H.started>=2)
end
function mode.terms()
if G.cfg().format=="hearts"then return OF.lang.t("the last one with hearts left")end
return OF.lang.t("the most points after the last microgame")
end
function mode.on_timeout()ax()end
function mode.clock_face()
local now=G.now()
local b0=G.cfg()
if now==nil then return{text=OF.lang.t("READY")}end
if b0.format=="points"then
return{text=tostring(now.round).." / "..tostring(b0.total),tone=now.boss and"bad"or nil}
end
return{text=OF.lang.fill("Round @",tostring(now.round)),tone=now.boss and"bad"or nil}
end
function mode.standing(aC)
if OF.gamemodes.role(aC)==K.GHOST then return"GHOST"end
if not OF.util.can_play(aC)then return"AWAY"end
return nil
end
local av,aF=nil,-100
function mode.board()
local tick=P()
if av~=nil and tick-aF<10 and tick>=aF then return av end
aF=tick
local bj=G.cfg().format=="hearts"
local rows={}
for _,r in ipairs(G.standings())do
local aM
if bj and r.alive then
aM=OF.lang.fill("@ hearts, @ pts",tostring(r.life),tostring(r.pts))
elseif bj then
aM=OF.lang.fill("ghost, @ Boo",tostring(r.boo))
else
aM=OF.lang.fill("@ pts, @ cleared",tostring(r.pts),tostring(r.clr))
end
rows[#rows+1]={localIndex=r.localIndex,name=r.name,right=aM,value=r.value}
end
av=rows
return rows
end
function mode.hud()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not G.here()then
OF.gamemodes.away_banner("The stage is somewhere else")
return
end
local now=G.now()
local cq=C.P
if now~=nil and cq~=nil and C.seq==now.seq then
local phase,t=G.phase(now,hz())
if phase~="wait"and(phase~="after"or t<now.dur+0.6)then aK(now,cq,phase,t)end
end
aV()
aZ()
end
function mode.pauseControls()
return OF.pause.walking({attack=OF.lang.t("Punch, dive - whatever the call asks"),
crouch=OF.lang.t("Crouch, ground-pound")})
end
function mode.cleanup()
if G.here()then
O=O or aD.home_plan()
stage:show(O,0)
a3():clear()
kit.booms_clear()
else
aJ()
end
az()
C.seq,C.P,C.L=nil,nil,nil
return true
end
function mode.end_stat(key,bb)
local g=N(bb)
if g==nil then return nil end
if key=="Cleared"then return J().clr:of(g)end
if key=="Best streak"then return J().stk:of(g)end
if key=="Boss wins"then return J().bos:of(g)end
return nil
end
OF.gamemodes.hook(mode,HOOK_MARIO_UPDATE,function(m)
if m==nil or OF.gamemodes.current()~=mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.gamemodes.role(m.playerIndex)~=K.GHOST then return end
local aG=m.marioBodyState
if aG==nil or type(aG.modelState)~="number"then return end
if not OF.util.has_flag(aG.modelState,0x100)then
local bX=m.playerIndex==0 and K.GHOST_OWN or K.GHOST_ALPHA
aG.modelState=aG.modelState-aG.modelState%0x100+0x100+bX
end
end)
OF.gamemodes.hook(mode,HOOK_ON_LEVEL_INIT,function()G.forget_level()end)
mode.contract={
syncKeys={"ofM_SqCfg","ofM_SqNow","ofM_SqTake","ofM_SqRes","ofM_SqPts","ofM_SqLife",
"ofM_SqClr","ofM_SqStk","ofM_SqBos","ofM_SqBoo"},
late="play",
leaves=function(_,_)end,
death="none",
world="venue",
endStats={"Cleared","Best streak","Boss wins"},
controls={
{button="Stick",text="run - and spin it when the call says so"},
{button="A",text="jump (twice, three times, off a wall)"},
{button="B",text="punch, dive, mash"},
{button="Z",text="crouch, ground-pound, long jump"},
},
rules="One call at a time - do it before the bar runs out. Faster every five, a boss every eighth. "
.."Points: most cleared wins. Hearts: a miss costs a heart, the last one left wins; ghosts play on.",
}
G.PLACE_ROW=nil
pcall(function()
local A=OF.arena
if A==nil or type(A.PLACES)~="table"or type(A.find)~="function"then return end
local base=A.find("empty2")
if base==nil or A.find(K.PLACE)~=nil then return end
local row={}
for k,v in pairs(base)do
if type(v)~="table"and type(v)~="function"then row[k]=v end
end
row.key,row.name=K.PLACE,"Split Second Stage"
row.blurb="a floating stage over the clouds that rebuilds itself for every microgame"
row.note="Split Second's own stage, built in The Void's sky"
row.suits,row.onlyFor,row.noTravel={K.KEY},{K.KEY},true
table.insert(A.PLACES,row)
G.PLACE_ROW=row
end)
OF.gamemodes.register(mode)
