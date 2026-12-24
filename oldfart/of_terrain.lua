OF=OF or{}
OF.terrain=OF.terrain or{}
local G=OF.terrain
G._=G._ or{}
local T=G._
G.VERSION=1
G.RATE_PER_SECOND=8
G.RATE_BURST=16
G.RATE_PER_PLAYER=3
G.LOG_MAX=768
G.OWN_SURFACES_MAX=6000
G.HIDDEN_SURFACES_MAX=6000
G.DECODE_CMDS_PER_FRAME=1500
G.RESTORE_DELETES_PER_FRAME=96
G.DEBRIS_MAX=24
G.BLAST_MERGE_DIST=150
G.BLAST_MERGE_FRAMES=10
G.R_MAX=2400
T.MAIN_CALL=T.MAIN_CALL or{}
local bf={smlua_collision_add_surface=true,smlua_collision_move_surface=true}
local function al(name)
local fn=_G[name]if type(fn)~="function"then return nil end
if not bf[name]then return fn end
return function(...)return T.on_main(fn,...)end
end
T.bound=al
function T.on_main(fn,...)if T.job~=nil and coroutine.running()==T.job and coroutine.isyieldable()then
return coroutine.yield(T.MAIN_CALL,fn,...)end
return fn(...)end
function T.resume(a5,...)
local r=table.pack(coroutine.resume(a5,...))while r[1]and r[2]==T.MAIN_CALL and coroutine.status(a5)=="suspended"do
local out=table.pack(pcall(r[3],table.unpack(r,4,r.n)))if out[1]then
r=table.pack(coroutine.resume(a5,table.unpack(out,2,out.n)))else
r=table.pack(coroutine.resume(a5))end
end
return table.unpack(r,1,r.n)end
function T.ptr(bk)if bk==nil then return nil end
local ok,p=pcall(function()return bk._pointer end)if ok and p~=nil then return p end
return bk
end
function T.round(v)if v>=0 then return math.floor(v+0.5)end
return-math.floor(-v+0.5)end
function T.clamp(v,lo,hi)if v<lo then return lo end
if v>hi then return hi end
return v
end
T.frame=T.frame or 0
function T.now()
local f=rawget(_G,"clock_elapsed_f64")if type(f)=="function"then return f()end
local o=rawget(_G,"os")if type(o)=="table"and type(o.clock)=="function"then return o.clock()end
return 0
end
local bl={"gfx_create","gfx_delete","gfx_copy","gfx_set_command","gfx_get_next_command","gfx_get_display_list","gfx_get_vertex_buffer","gfx_get_op","vtx_create","vtx_delete","vtx_get_next_vertex","smlua_collision_add_surface","smlua_collision_delete_surface","cast_graph_node",}
function G.ready()if T.readyAnswer~=nil then return T.readyAnswer end
for _,name in ipairs(bl)do
if al(name)==nil then
T.missing=name
T.readyAnswer=false
return false
end
end
T.readyAnswer=true
return true
end
local ax={}ax.__index=ax
function G.rng(seed)
local s=math.floor(tonumber(seed)or 1)&0xFFFFFFFF
if s==0 then s=0x9E3779B9 end
return setmetatable({s=s},ax)end
function ax:u32()
local s=self.s
s=s~((s<<13)&0xFFFFFFFF)s=s~(s>>17)s=s~((s<<5)&0xFFFFFFFF)self.s=s
return s
end
function ax:float()return(self:u32()&0xFFFFFF)/16777216
end
function ax:range(bU,b7)return bU+(b7-bU)*self:float()end
function ax:int(bV,b8)return bV+(self:u32()%(b8-bV+1))end
function T.fnv(h,v)v=math.floor(v)&0xFFFFFFFF
for _=1,4 do
h=h~(v&0xFF)h=(h*16777619)&0xFFFFFFFF
v=v>>8
end
return h
end
T.FNV_START=2166136261
function T.fnv_text(h,text)for i=1,#text do
h=h~string.byte(text,i)h=(h*16777619)&0xFFFFFFFF
end
return h
end
G.budget=G.budget or{}
local budget=G.budget
budget.DL_TOTAL=1024
budget.VTX_TOTAL=1024
budget.DL_LEN=2048
budget.VTX_LEN=4096
budget.users=budget.users or{}budget.order=budget.order or{}budget.refusals=budget.refusals or 0
function budget.register(ay,spec)if type(ay)~="string"or type(spec)~="table"then return false end
local u=budget.users[ay]if u==nil then
u={dl=0,vtx=0}budget.users[ay]=u
budget.order[#budget.order+1]=ay
end
u.label=spec.label or u.label or ay
u.dlRes=math.max(0,math.floor(spec.dl or 0))u.vtxRes=math.max(0,math.floor(spec.vtx or 0))u.dlMax=math.max(u.dlRes,math.floor(spec.dlMax or u.dlRes))u.vtxMax=math.max(u.vtxRes,math.floor(spec.vtxMax or u.vtxRes))return true
end
local function N(kind)if kind=="vtx"then return"vtx","vtxRes","vtxMax",budget.VTX_TOTAL end
return"dl","dlRes","dlMax",budget.DL_TOTAL
end
local function ag(bI,bJ,bW)
local n=0
for name,u in pairs(budget.users)do
if name~=bI then n=n+math.max(0,u[bW]-u[bJ])end
end
return n
end
local function ab(bK)
local n=0
for _,u in pairs(budget.users)do n=n+u[bK]end
return n
end
function budget.room(bn,kind)
local u=budget.users[bn]if u==nil then return 0 end
local a0,bX,bY,total=N(kind)
local free=total-ab(a0)-ag(bn,a0,bX)return math.max(0,math.min(u[bY]-u[a0],free))end
function budget.take(a1,kind,n)n=n or 1
local u=budget.users[a1]if u==nil then return false end
if budget.room(a1,kind)<n and T.dl~=nil and T.dl.shed_kept~=nil and next(T.dl.keptSets or{})~=nil then
T.dl.shed_kept()end
if budget.room(a1,kind)<n then
budget.refusals=budget.refusals+1
u.refused=(u.refused or 0)+1
return false
end
local bo=N(kind)u[bo]=u[bo]+n
return true
end
function budget.give(bL,kind,n)n=n or 1
local u=budget.users[bL]if u==nil then return end
local bp=N(kind)u[bp]=math.max(0,u[bp]-n)end
function budget.set_held(bM,kind,n)
local u=budget.users[bM]if u==nil then return end
local bN=N(kind)u[bN]=math.max(0,math.floor(n or 0))end
function budget.held(bO,kind)
local u=budget.users[bO]if u==nil then return 0 end
local bP=N(kind)return u[bP]end
function budget.rows()
local rows={}for _,name in ipairs(budget.order)do
local u=budget.users[name]rows[#rows+1]={user=name,label=u.label,dl=u.dl,vtx=u.vtx,dlRes=u.dlRes,vtxRes=u.vtxRes,dlMax=u.dlMax,vtxMax=u.vtxMax,refused=u.refused or 0}end
return rows
end
function budget.meter_line()
local dl,bZ=ab("dl"),ab("vtx")
local parts={}for _,row in ipairs(budget.rows())do
if row.dl>0 or row.vtx>0 then
parts[#parts+1]=string.format("%s %.0f/%.0f",row.user,row.dl,row.vtx)end
end
return string.format("pools %.0f/%.0f lists, %.0f/%.0f buffers (%s)",dl,budget.DL_TOTAL,bZ,budget.VTX_TOTAL,table.concat(parts,", "))end
budget.register("spray",{label="Spray",dl=80,dlMax=80})budget.register("camo",{label="Camo Hunt",dl=48,dlMax=64,vtx=34,vtxMax=40})budget.register("misc",{label="Wrappers",dl=48,dlMax=96,vtx=8,vtxMax=16})budget.register("terrain",{label="Terrain",dl=96,dlMax=384,vtx=96,vtxMax=320})budget.register("stretch",{label="Stretch",dl=0,dlMax=960,vtx=0,vtxMax=1024})T.freeDl=T.freeDl or{}T.freeVx=T.freeVx or{}T.highDl=T.highDl or 0
T.highVx=T.highVx or 0
T.livePages=T.livePages or{dl=0,vtx=0}
local function av(bq,bg,name,length)
local find=al(bq)if find~=nil then
local found=find(name)if found~=nil then return found end
end
return bg(name,length)end
function T.page_new(kind)if not G.ready()then return nil end
if not budget.take("terrain",kind,1)then return nil end
local free=kind=="vtx"and T.freeVx or T.freeDl
local n=table.remove(free)if n==nil then
if kind=="vtx"then T.highVx=T.highVx+1;n=T.highVx
else T.highDl=T.highDl+1;n=T.highDl end
end
local a6
if kind=="vtx"then
a6=av("vtx_get_from_name",vtx_create,"of_tr_vx_"..n,budget.VTX_LEN)else
a6=av("gfx_get_from_name",gfx_create,"of_tr_dl_"..n,budget.DL_LEN)end
if a6==nil then
table.insert(free,n)budget.give("terrain",kind,1)return nil
end
T.livePages[kind]=T.livePages[kind]+1
return{kind=kind,n=n,ptr=a6,len=kind=="vtx"and budget.VTX_LEN or budget.DL_LEN}end
function T.page_free(page)if page==nil or page.freed then return end
page.freed=true
if page.kind=="vtx"then
if al("vtx_delete")then pcall(vtx_delete,page.ptr)end
table.insert(T.freeVx,page.n)else
if al("gfx_delete")then pcall(gfx_delete,page.ptr)end
table.insert(T.freeDl,page.n)end
T.livePages[page.kind]=math.max(0,T.livePages[page.kind]-1)budget.give("terrain",page.kind,1)end
local az,aI,aV,aJ=nil,nil,nil,nil
function G.area_key()
local bB=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if bB==nil then return"0:0:0"end
local level,area,br=bB.currLevelNum or 0,bB.currAreaIndex or 0,bB.currActNum or 0
if level~=az or area~=aI or br~=aV then
az,aI,aV=level,area,br
aJ=string.format("%.0f:%.0f:%.0f",level,area,br)end
return aJ
end
function G.round_area_key()
local gm=OF.gamemodes
if gm==nil or type(gm.participants)~="function"then return nil end
local ok,list=pcall(gm.participants)if not ok or type(list)~="table"then return nil end
for _,entry in ipairs(list)do
local np=gNetworkPlayers~=nil and gNetworkPlayers[entry.localIndex]or nil
if np~=nil and np.connected then
return string.format("%.0f:%.0f:%.0f",np.currLevelNum or 0,np.currAreaIndex or 0,np.currActNum or 0)end
end
return nil
end
function T.area()
local key=G.area_key()
local A=T.current
if A==nil or A.key~=key then
if A~=nil and not T.restoring then G.restore("area")end
A={key=key,born=T.frame,armedBy={},applied=0}T.current=A
end
return A
end
function G.arm(reason)
local A=T.area()reason=tostring(reason or"?")A.armedBy[reason]=(A.armedBy[reason]or 0)+1
if T.dl~=nil and T.dl.start_decode~=nil then T.dl.start_decode(A)end
end
function G.disarm(reason)
local A=T.area()reason=tostring(reason or"?")
local n=(A.armedBy[reason]or 0)-1
if n<=0 then A.armedBy[reason]=nil else A.armedBy[reason]=n end
end
function G.armed()
local A=T.current
return A~=nil and next(A.armedBy)~=nil
end
function G.area_ready()
local A=T.current
if A==nil or A.key~=G.area_key()then return false end
if T.dl==nil then return true end
return T.dl.decoded(A)end
function G.dirty()
local A=T.current
if A==nil then return false end
return(A.ledgerCount or 0)>0 or(A.copiedNodes or 0)>0 or(A.applied or 0)>0
end
T.listeners=T.listeners or{}T.listenerFaults=T.listenerFaults or 0
function G.on(a7,fn)if type(fn)~="function"then return false end
local list=T.listeners[a7]if list==nil then list={};T.listeners[a7]=list end
list[#list+1]=fn
return true
end
function T.emit(bC,...)
local list=T.listeners[bC]if list==nil then return end
for _,fn in ipairs(list)do
local ok=pcall(fn,...)if not ok then T.listenerFaults=T.listenerFaults+1 end
end
end
T.ops=T.ops or{}T.stats=T.stats or{ops=0,refused=0,events=0,ms=0,faults=0}
function G.refuse(b9,why)T.stats.refused=T.stats.refused+1
T.lastRefusal=why
T.emit("refused",b9,why)return false,why
end
function G.scope_of(index)
local ca=OF.groups
if ca==nil or not ca.plays(index or 0)then return"w"end
local group=ca.of(index or 0)if group==2 then return"p"end
if group==1 then return"r"end
return"w"end
function G.scope()return G.scope_of(0)end
function G.door_open()
local a8=G.scope()if a8=="p"then return false end
if a8=="w"then return true end
if next(T.modeDoors or{})~=nil then return true end
return T.fx~=nil and T.fx.round_door~=nil and T.fx.round_door()==true
end
T.modeDoors=T.modeDoors or{}G.DORMANT_DOORS={destruct=true,cover=true}
function G.mode_preset(key,level)level=tonumber(level)or 0
if G.DORMANT_DOORS[key]then level=0 end
if level<=0 then T.modeDoors[key]=nil else T.modeDoors[key]=level end
end
function G.mode_level(key)return T.modeDoors[key]or 0
end
T.blastFilter=T.blastFilter or nil
function G.blast_filter(fn)T.blastFilter=type(fn)=="function"and fn or nil
end
function G.reset_round(why)if G.dirty()or T.job~=nil then G.restore(why or"round reset")end
if T.net~=nil and T.net.forget_round_logs~=nil then T.net.forget_round_logs()end
return true
end
G.WORK_PER_FRAME=600
G.SLICE_MS=2.0
G.CALLS_PER_FRAME=300
T.ecalls=0
T.work=0
T.stepWorst,T.stepTag,T.sliceWorst=0,nil,0
function T.slice_begin()T.sliceAt=T.now()T.stepAt=T.sliceAt
end
function T.breath(n,tag)if T.job==nil or coroutine.running()~=T.job then return end
T.work=T.work+(n or 1)T.workTotal=(T.workTotal or 0)+(n or 1)
local aw=T.ecalls-(T.ecallsAt or 0)if aw>(T.callStepWorst or 0)then T.callStepWorst,T.callStepTag=aw,tag or"?"end
T.ecallsAt=T.ecalls
local now=T.sliceAt~=nil and T.now()or nil
if now~=nil then
local step=(now-(T.stepAt or now))*1000
if step>T.stepWorst then T.stepWorst,T.stepTag=step,tag or"?"end
T.stepAt=now
end
local aA=now~=nil and(now-T.sliceAt)*1000>=(T.sliceMs or G.SLICE_MS)
local aW=T.ecalls>=(T.callsCap or G.CALLS_PER_FRAME)if(T.work>=(T.workCap or G.WORK_PER_FRAME)or aA or aW)and coroutine.isyieldable()then
if aA then T.timeYields=(T.timeYields or 0)+1 end
if now~=nil then
local a9=(now-T.sliceAt)*1000
if a9>T.sliceWorst then T.sliceWorst=a9 end
end
T.work,T.ecalls,T.ecallsAt=0,0,0
T.yields=(T.yields or 0)+1
coroutine.yield()T.slice_begin()end
end
function G.busy()return T.job~=nil
end
function T.apply(A,aX)
local op=T.ops[aX.op]if op==nil or op.apply==nil then
return G.refuse(aX,"op")end
local seed=aX.seed or T.fnv(T.fnv_text(T.FNV_START,A.key),aX.q or 0)
local b_=G.rng(seed)if op.collision then T.emit("pre_op",aX)end
local bD=T.now()
local bQ,bs=T.applyQ,T.applySeq
T.applyQ,T.applySeq=aX.q or 0,0
local ok,result=pcall(op.apply,A,aX,b_)T.applyQ,T.applySeq=bQ,bs
T.stats.ms=T.stats.ms+(T.now()-bD)*1000
if not ok then
T.stats.faults=T.stats.faults+1
T.lastFault=tostring(result)return false,"fault"end
T.stats.ops=T.stats.ops+1
A.applied=(A.applied or 0)+1
T.emit("op",aX,result)return true,result
end
function T.to_base(O)
local S=OF.scaler
if type(S)~="table"or type(S.live)~="table"then return O end
local l=S.live
if l.x==1 and l.y==1 and l.z==1 then return O end
local bG=T.round
if O.x~=nil then O.x=bG(O.x/l.x)end
if O.y~=nil then O.y=bG(O.y/l.y)end
if O.z~=nil then O.z=bG(O.z/l.z)end
if O.hx~=nil then O.hx=bG(O.hx/math.abs(l.x))end
if O.hy~=nil then O.hy=bG(O.hy/math.abs(l.y))end
if O.hz~=nil then O.hz=bG(O.hz/math.abs(l.z))end
if O.dy~=nil then O.dy=bG(O.dy/l.y)end
if O.r~=nil then
O.r=bG(O.r/((math.abs(l.x)+math.abs(l.y)+math.abs(l.z))/3))end
return O
end
function G.submit(ev,ao)ao=ao or{}if not G.ready()then return G.refuse(ev,"engine")end
local op=T.ops[ev.op]if op==nil then return G.refuse(ev,"op")end
if ao.round then
if OF.util~=nil and not OF.util.is_host()then return G.refuse(ev,"host")end
local area=ao.areaKey or G.round_area_key()if area==nil then return G.refuse(ev,"round")end
ev._key="r|"..area
elseif not ao.force and not G.door_open()then return G.refuse(ev,"round")end
if op.validate~=nil then
local ok,why=op.validate(ev)if not ok then return G.refuse(ev,why or"size")end
end
T.to_base(ev)
local A=T.area()if ao["local"]then
if op.collision then return G.refuse(ev,"local")end
if T.job~=nil then return false,"busy"end
return T.apply(A,ev)end
if T.net==nil or T.net.submit==nil then
ev.q=(A.localSeq or 0)+1
A.localSeq=ev.q
return T.apply(A,ev)end
return T.net.submit(A,ev)end
local R=T.round
local function J(a2)if a2~=nil and a2.owner~=nil then return a2.owner end
if network_global_index_from_local~=nil then return network_global_index_from_local(0)end
return 0
end
local aY={sphere=0,box=1,cylinder=2,brush=3}
local aK={crater=0,blocky=1,slash=2}G.SHAPES,G.BRUSHES=aY,aK
function G.cut(shape,p,X)X=X or{}if type(p)~="table"then return G.refuse({op="cut"},"size")end
local flags=0
if X.rim~=false then flags=flags|1 end
if X.through then flags=flags|4 end
if X.quiet then flags=flags|8 end
if X.snap then flags=flags|64 end
if X.boom then flags=flags|16 end
return G.submit({op="cut",shape=aY[shape]or 0,x=R(p.x or 0),y=R(p.y or 0),z=R(p.z or 0),r=R(p.r or p.hx or 100),hx=R(p.hx or p.r or 100),hy=R(p.hy or p.h or p.r or 100),hz=R(p.hz or p.r or 100),yaw=R(p.yaw or 0)&0xFFFF,brush=aK[p.brush]or 0,flags=flags,debris=T.clamp(R(X.debris or 6),0,12),owner=J(X)},X)end
function G.damage(x,y,z,r,a3,aB)aB=aB or{}return G.submit({op="damage",x=R(x),y=R(y),z=R(z),r=R(r),p=T.clamp(R((a3 or 1)*16),0,4095),flags=aB.quiet and 8 or 0,owner=J(aB)},aB)end
local function aO(ad)if type(ad)~="table"then return 0xFFFFFF end
local r=T.clamp(R(ad.r or ad[1]or 255),0,255)
local g=T.clamp(R(ad.g or ad[2]or 255),0,255)
local b=T.clamp(R(ad.b or ad[3]or 255),0,255)return(r<<16)|(g<<8)|b
end
T.rgb24=aO
local aH={set=0,add=1,tint=2}
function G.paint(x,y,z,r,ba,P)P=P or{}if P.team~=nil and OF.teams~=nil and type(OF.teams.color_of)=="function"then
local ok,c=pcall(OF.teams.color_of,P.team)if ok and type(c)=="table"then ba=c end
end
return G.submit({op="paint",x=R(x),y=R(y),z=R(z),r=R(r),rgb=aO(ba),mix=T.clamp(R((P.mix or 1)*255),0,255),soft=T.clamp(R((P.soft or 0.35)*255),0,255),fade=T.clamp(R(P.fade or 0),0,65535),mode=aH[P.mode]or 0,team=R(P.team or 0),owner=J(P),keep=P["local"]and P.keep or nil},P)end
local aC={smooth=0,linear=1,flat=2}
local function am(bR)
local f=math.tointeger(bR.frame or 0)or 0
if f<0 or f>5 then f=0 end
return f<<1
end
function G.sculpt(x,y,z,r,dy,ah)ah=ah or{}return G.submit({op="sculpt",x=R(x),y=R(y),z=R(z),r=R(r),dy=R(dy or 0),falloff=aC[ah.falloff]or 0,step=T.clamp(R(ah.step or 160),64,256),type=R(ah.type or-1),flat=am(ah),owner=J(ah)},ah)end
function G.flatten(x,y,z,r,height,ai)ai=ai or{}return G.submit({op="sculpt",x=R(x),y=R(y),z=R(z),r=R(r),dy=R(height or y),falloff=aC[ai.falloff]or 0,step=T.clamp(R(ai.step or 128),64,256),type=R(ai.type or-1),flat=1|am(ai),owner=J(ai)},ai)end
T.handleSeq=T.handleSeq or 0
local function ae(A,h)if A==nil then return false end
return(A.walls~=nil and A.walls[h]~=nil)or(A.frozen~=nil and A.frozen[h]~=nil)or(A.melted~=nil and A.melted[h]~=nil)or(A.drops~=nil and A.drops[h]~=nil)end
T.handle_in_use=ae
function T.new_handle(owner)
local base=((owner or 0)%16)*4096
local A=T.current
for _=1,4096 do
T.handleSeq=(T.handleSeq+1)%4096
if not ae(A,base+T.handleSeq)then break end
end
return base+T.handleSeq
end
function G.wall(points,height,aj)aj=aj or{}if type(points)~="table"or points[1]==nil then return G.refuse({op="wall"},"size")end
local owner=J(aj)
local h=T.new_handle(owner)
local p=points[1]
local ok,why=G.submit({op="wall",h=h,x=R(p.x),y=R(p.y),z=R(p.z),height=T.clamp(R(height or 160),8,2000),rgb=aO(aj.color),alpha=T.clamp(R(aj.alpha or 220),0,255),solid=aj.solid==false and 0 or 1,owner=owner},aj)if not ok then return false,why end
for i=2,#points do
local q=points[i]G.wall_extend(h,q.x,q.y,q.z,aj)end
return true,h
end
function G.wall_extend(bt,x,y,z,bu)return G.submit({op="wallx",h=R(bt),x=R(x),y=R(y),z=R(z),owner=J(bu)},bu)end
function G.remove(bw,bx)return G.submit({op="remove",h=R(bw),owner=J(bx)},bx)end
function G.freeze(list,aP)aP=aP or{}if type(list)~="table"or#list==0 then return G.refuse({op="freeze"},"size")end
local owner=J(aP)
local h=T.new_handle(owner)
local bH={}for i=1,math.min(#list,96)do bH[i]=R(tonumber(list[i])or 0)end
local ok,why=G.submit({op="freeze",h=h,ids=bH,owner=owner},aP)if not ok then return false,why end
return true,h
end
G.MELT_WIRE=240
function G.melt_events(rows,a4)a4=a4 or{}
local S=OF.scaler
if type(S)=="table"and type(S.live)=="table"and(S.live.x~=1 or S.live.y~=1 or S.live.z~=1)then
return nil,"scaled"end
local owner=J(a4)
local cd=T.opsx
local out,U={},nil
local function bb()if U~=nil and#U.rows>0 then out[#out+1]=U end
U=nil
end
for _,r in ipairs(rows)do
if U==nil then
U={op="melt",h=T.new_handle(owner),owner=owner,x=R(r.x),y=R(r.y),z=R(r.z),rows={}}end
local n=#U.rows
cd.melt_put(U.rows,r,U.x,U.y,U.z)if#(T.net.pack(U)or"")>G.MELT_WIRE or#U.rows>250 then
for i=#U.rows,n+1,-1 do U.rows[i]=nil end
bb()U={op="melt",h=T.new_handle(owner),owner=owner,x=R(r.x),y=R(r.y),z=R(r.z),rows={}}cd.melt_put(U.rows,r,U.x,U.y,U.z)end
U.count=(U.count or 0)+1
U.looks=U.looks or{}U.looks[#U.looks+1]=r
end
bb()return out
end
function G.melt_send(bh,bS)
local copy={op="melt",h=bh.h,owner=bh.owner,x=bh.x,y=bh.y,z=bh.z,rows=bh.rows}return G.submit(copy,bS)end
function G.melt_rows_of(b0)
local cb=T.opsx
if b0==nil or cb==nil or type(cb.melt_read)~="function"then return nil end
return cb.melt_read(b0)end
function G.melt_rows_here()
local out={}
local aZ,ce=T.net,T.opsx
if aZ==nil or ce==nil or type(aZ.standing_melts)~="function"or type(aZ.my_key)~="function"then
return out
end
local A=T.area()if A==nil then return out end
local ok,key=pcall(aZ.my_key,A)if not ok or key==nil then return out end
for _,b1 in ipairs(aZ.standing_melts()[key]or{})do
for _,r in ipairs(ce.melt_read(b1)or{})do
r.h=b1.h
out[#out+1]=r
end
end
return out
end
function G.unmelt(aL,bz)
local hs={}for i=1,math.min(#aL,50)do hs[i]=R(aL[i])end
if#hs==0 then return false,"size"end
return G.submit({op="unmelt",hs=hs,owner=J(bz)},bz)end
function G.drop(region,aQ)aQ=aQ or{}if type(region)~="table"or type(region.x)~="number"or type(region.R)~="number"then
return G.refuse({op="drop"},"size")end
local owner=J(aQ)
local h=T.new_handle(owner)
local keep={}for i,k in ipairs(region.keep or{})do
if i>32 then break end
keep[#keep+1]=R(k.x);keep[#keep+1]=R(k.z);keep[#keep+1]=R(k.r)end
local ok,why=G.submit({op="drop",h=h,x=R(region.x),z=R(region.z),R=R(region.R),r=R(region.r or 0),y0=R(region.y0 or 0),y1=R(region.y1 or 0),owner=owner,keep=keep},aQ)if not ok then return false,why end
return true,h
end
function G.tile(h,x,y,z,s,t,aR)aR=aR or{}return G.submit({op="tile",h=math.floor(h),x=R(x),y=R(y),z=R(z),s=R(s),t=math.floor(t),owner=J(aR)},aR)end
T.zones=T.zones or{}
function G.zone(key,x,z,r,aS)aS=aS or{}
local Z=T.zones[key]if Z==nil or Z.x~=R(x)or Z.z~=R(z)then
Z={x=R(x),z=R(z),r=math.huge}T.zones[key]=Z
end
r=math.max(0,R(r))if r>=Z.r-8 then return false,"same"end
local bE=Z.r==math.huge and(aS.reach or 32000)or Z.r+2
local ok,h=G.drop({x=Z.x,z=Z.z,R=math.min(bE,32000),r=r},aS)if ok then Z.r=r end
return ok,h
end
G.on("restore",function()T.zones={}end)
function G.unfreeze(bA,bT)return G.remove(bA,bT)end
function G.on_blast(x,y,z,r,power,aD)aD=aD or{}return G.submit({op="blast",x=R(x),y=R(y),z=R(z),r=T.clamp(R(r or 300),16,G.R_MAX),p=T.clamp(R((power or 1)*16),0,4095),kind=R(aD.kind or 0),owner=J(aD)},aD)end
G.IMPACT_PER_SECOND=6
G.BULLET_STANDOFF=14
G.IMPACT_MERGE_DIST=60
T.impacts=T.impacts or{at={},last={},carry=0}
function G.impact_thinned(x,y,z,kind,power)if kind~="bullet"then return false,0 end
local I=T.impacts
local now=T.frame
local aa={}for _,t in ipairs(I.at)do if now-t<30 then aa[#aa+1]=t end end
I.at=aa
local near=nil
for _,p in ipairs(I.last)do
if now-p.at<30 and(p.x-x)*(p.x-x)+(p.y-y)*(p.y-y)+(p.z-z)*(p.z-z)<G.IMPACT_MERGE_DIST*G.IMPACT_MERGE_DIST then
near=p
break
end
end
if#aa>=G.IMPACT_PER_SECOND or(near~=nil and now-near.at<5)then
if near~=nil then near.carry=math.min(16,(near.carry or 0)+(power or 1))else I.carry=math.min(16,(I.carry or 0)+(power or 1))end
return true,0
end
aa[#aa+1]=now
local ap=I.carry or 0
I.carry=0
if near~=nil then
ap=ap+(near.carry or 0)near.carry,near.at,near.x,near.y,near.z=0,now,x,y,z
else
local aT=I.last
aT[#aT+1]={x=x,y=y,z=z,at=now,carry=0}if#aT>8 then table.remove(aT,1)end
end
return false,ap
end
function G.destructible()return T.fx~=nil and T.fx.impact_level~=nil and T.fx.impact_level()>0
end
function G.on_impact(x,y,z,ak)ak=ak or{}if type(x)~="number"or type(y)~="number"or type(z)~="number"then return false,"size"end
if T.fx==nil or T.fx.impact_level==nil or T.fx.impact_level()<=0 then return false,"off"end
local kind=ak.kind=="splash"and"splash"or"bullet"if kind=="splash"and not(T.fx.parts_open~=nil and T.fx.parts_open())then return false,"off"end
if kind=="bullet"then
local power=T.clamp(tonumber(ak.power)or 1,0.05,16)
local bi,bj=G.impact_thinned(x,y,z,kind,power)if bi then return false,"thinned"end
power=math.min(16,power+bj)
local aE,axis=0,0
local cc=T.opsx
local A=T.current
if cc~=nil and cc.snap~=nil and A~=nil and A.key==G.area_key()then
local aF=cc.snap(A,x,y,z,48)if aF~=nil then
x,y,z=aF.x,aF.y,aF.z
local b2,b3,b4=math.abs(aF.n.x),math.abs(aF.n.y),math.abs(aF.n.z)axis=(b3>=b2 and b3>=b4)and 2 or(b2>=b4 and 1 or 3)end
if T.dl~=nil and T.fx.MATERIAL_ID~=nil then
aE=T.fx.MATERIAL_ID[T.dl.material_at(x,y,z,30)]or 0
end
end
return G.on_blast(x,y,z,40,power,{kind=2+8*aE+128*axis,owner=ak.owner})end
return G.on_blast(x,y,z,ak.r or 300,ak.power or 1,{kind=0,owner=ak.owner})end
local function later(name)return function(...)
local fx=T.fx
if fx~=nil and type(fx[name])=="function"then return fx[name](...)end
return false,"engine"end
end
for _,name in ipairs({"decal","decal_path","decal_clear","paint_cover"})do
if G[name]==nil then G[name]=later(name)end
end
local function bF(file,name,empty)return function(...)
local mod=T[file]if mod~=nil and type(mod[name])=="function"then return mod[name](...)end
return empty
end
end
for _,q in ipairs({{"dl","tris_in_sphere",{}},{"dl","tris_in_box",{}},{"dl","ray",nil},{"col","surfaces_in_sphere",{}},{"col","surfaces_in_box",{}},{"dl","material_at","plain"},{"dl","material_of","plain"},{"col","is_hidden",false}})do
if G[q[2]]==nil then G[q[2]]=bF(q[1],q[2],q[3])end
end
T.adding=false
T.ownSet=T.ownSet or{}
function G.is_own(aM)if T.adding then return true end
if aM==nil then return false end
return T.ownSet[T.ptr(aM)]==true
end
function G.own(aN)if aN~=nil then T.ownSet[T.ptr(aN)]=true end
end
T.restorers=T.restorers or{}
function T.add_restorer(name,fn)for _,r in ipairs(T.restorers)do
if r.name==name then r.fn=fn;return end
end
T.restorers[#T.restorers+1]={name=name,fn=fn}end
T.restoreCount=T.restoreCount or 0
function G.restore(why)if T.restoring then return 0 end
T.restoring=true
local A=T.current
if A~=nil and(why=="area"or why=="clear"or string.sub(tostring(why),1,6)=="scope ")and T.net~=nil and T.net.cache_keep~=nil then
local ok,b5=pcall(T.net.cache_keep,A,why)if not ok then T.stats.faults=T.stats.faults+1;T.lastFault="cache: "..tostring(b5)end
end
T.job,T.jobEv,T.work,T.ecalls=nil,nil,0,0
local aG=0
for i=#T.restorers,1,-1 do
local r=T.restorers[i]
local ok,n=pcall(r.fn,A,why)if ok then aG=aG+(tonumber(n)or 0)else T.stats.faults=T.stats.faults+1;T.lastFault=r.name..": "..tostring(n)end
end
if A~=nil then
A.applied,A.ledgerCount,A.copiedNodes=0,0,0
end
T.restoring=false
T.restoreCount=T.restoreCount+1
T.lastRestore=why
T.emit("restore",why)return aG
end
T.hashers=T.hashers or{}
function G.hash(kind)
local h=T.FNV_START
for i,fn in ipairs(T.hashers)do
if kind==nil or(kind=="col"and i==1)or(kind=="dl"and i==2)then h=fn(h)end
end
return h
end
function G.stats()
local s={ops=T.stats.ops,refused=T.stats.refused,events=T.stats.events,faults=T.stats.faults,ms=T.stats.ms,pages={dl=T.livePages.dl,vtx=T.livePages.vtx},restores=T.restoreCount,lastRefusal=T.lastRefusal,lastFault=T.lastFault,}for _,file in ipairs({"col","dl","net","fx"})do
local mod=T[file]if mod~=nil and type(mod.stats)=="function"then
local ok,bd=pcall(mod.stats,T.current)if ok and type(bd)=="table"then
for k,v in pairs(bd)do s[k]=v end
end
end
end
return s
end
T.wasRound=T.wasRound or false
T.tickers=T.tickers or{}
function T.add_ticker(name,fn)for _,t in ipairs(T.tickers)do
if t.name==name then t.fn=fn;return end
end
T.tickers[#T.tickers+1]={name=name,fn=fn}end
local function a_()return not OF.groups.free_here()end
function G.update()T.frame=T.frame+1
local aq=a_()
local aU=G.scope()if aU~=T.scopeNow then
local was=T.scopeNow
T.scopeNow=aU
if was~=nil then
if G.dirty()or T.job~=nil then G.restore("scope "..tostring(was).." to "..aU)end
local A0=T.current
if T.net~=nil and T.net.rewind~=nil then T.net.rewind(A0)elseif A0~=nil then A0.nextQ=1 end
end
end
if aq~=T.wasRound then
T.wasRound=aq
T.modeDoors={}T.blastFilter=nil
if not aq and T.net~=nil and T.net.forget_round_logs~=nil then
T.net.forget_round_logs()end
end
local A=T.current
if A~=nil and A.key~=G.area_key()then
G.restore("area")T.current=nil
T.area()T.emit("area",G.area_key())end
for _,t in ipairs(T.tickers)do
local ok,b6=pcall(t.fn,T.current)if not ok then T.stats.faults=T.stats.faults+1;T.lastFault=t.name..": "..tostring(b6)end
end
end
function G.on_level_init()G.restore("area")T.current=nil
T.area()T.emit("area",G.area_key())end
function G.on_clear_areas()G.restore("clear")T.current=nil
end
if hook_event~=nil and HOOK_UPDATE~=nil then
hook_event(HOOK_UPDATE,G.update)if HOOK_ON_LEVEL_INIT~=nil then hook_event(HOOK_ON_LEVEL_INIT,G.on_level_init)end
if HOOK_ON_CLEAR_AREAS~=nil then hook_event(HOOK_ON_CLEAR_AREAS,G.on_clear_areas)end
end
function G.ready_part()return true
end
