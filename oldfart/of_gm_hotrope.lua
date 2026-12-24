OF=OF or{}
OF.ring=OF.ring or{}
OF.PARTY_ARENAS=OF.PARTY_ARENAS or{
"bowser1","bowser2","bowser3","the_plate",
}
local ad=math.pi*2
local function R()
if type(OF.gamemodes.hazard_time)=="function"then return OF.gamemodes.hazard_time()end
return OF.gamemodes.since_start()
end
local cw=400
local a_=1200
local aU=1800
local a0=30
local ca=9
local ao=40
local bM=45
local aJ=3.0
local bk=10
local bl=20
local ae=bl*aJ
local ap=37
local bn,a9=160,100
local ai=bk*aJ+ap
local cb=a0+ae
local function aK(dw)
return math.max(ca,math.min(ao,math.ceil((dw or 0)/bM)))
end
local function ba(cF,index)
if cF==nil then return end
OF.util.optional("obj_set_billboard",nil,cF)
OF.util.optional("obj_scale",nil,cF,aJ)
cF.oAnimState=(math.floor(OF.gamemodes.since_start()*15)+index)%8
end
local a1=170
local T=5.0
local co=155
local a2=1.25
local bX=0.13
local bY=math.pi/2
local av=1.0/20.0
local P={
climbing={base=1.6,climb=0.035},
quick={base=2.0,climb=0.060},
gentle={base=1.4,climb=0.015},
}
local aL=P.climbing.base
local aj=P.climbing.climb
local ax=0
local cp=10
local ak=nil
local bo=0.6
local bZ=2.0
local a3=false
local U={}
local X={}
OF.gamemodes.hook("hotrope",HOOK_ON_LEVEL_INIT,function()
for i in pairs(U)do U[i]=nil end
for i in pairs(X)do X[i]=nil end
end)
local function cc()
return P[OF.gamemodes.option_now("rope")]or P.climbing
end
local function aA()
return OF.gamemodes.option_showing("hotrope","rope")or"climbing"
end
local function bx()
return OF.gamemodes.option_now("beam")=="on"
end
local function bG()
return OF.gamemodes.option_showing("hotrope","beam")=="on"
end
local aD,cG=20,2
local function cd()
return(OF.gamemodes.round_seed()%3600)/3600*2*math.pi
end
local function aa(t)
local e=math.min(t,aD)
local early=aj*cG*(e*e*0.5+aD*math.max(0,t-aD))
return cd()+aL*t+aj*t*t*0.5+early
end
local function bD(t)
return aL+aj*t+aj*cG*math.min(t,aD)
end
local function aw(cY)
if cY<=ai then return math.pi/2 end
return math.asin(ai/cY)
end
local function aF(cH,ed,b_,dX)
local half=aw(dX)
local cx=aa(ed)-aa(cH)+2*half
if cx<=0 then return false end
if cx>=math.pi then return true end
local into=(b_-(aa(cH)-half))%math.pi
return into<=cx
end
local function bN(t)
local b5=math.pi/2
return b5
+(b5-a2)*math.cos(bX*t+bY)
end
local function ag(t)
return aa(t)+bN(t)
end
local function aG(cI,ee,b0,dY)
local half=aw(dY)
local cy=ag(ee)-ag(cI)+2*half
if cy<=0 then return false end
if cy>=math.pi then return true end
local into=(b0-(ag(cI)-half))%math.pi
return into<=cy
end
local function J(x,z,at)
local y=OF.util.optional("find_floor_height",nil,x,at.y+400,z)
if type(y)~="number"or y<at.y-600 then return at.y end
return y
end
local function cq(at)
if at==nil then return end
local cJ=aa(R())
local cK=OF.ring.radius()
local ce=aK(cK)
local drawn=2*ce+1
for index=drawn+1,2*ao+1 do
local cL=U[index]
if OF.util.owns(cL)then
OF.util.optional("obj_mark_for_deletion",nil,cL)
end
U[index]=nil
end
for index=1,drawn do
local out=cK*(index-ce-1)/ce
local x=at.x+math.sin(cJ)*out
local z=at.z+math.cos(cJ)*out
local y=J(x,z,at)+a0
local bp=U[index]
if bp==nil or bp.activeFlags==0 then
bp=OF.util.optional("spawn_non_sync_object",nil,
id_bhvStaticObject,E_MODEL_RED_FLAME,x,y,z,nil)
U[index]=bp
end
if bp~=nil then
bp.oPosX,bp.oPosY,bp.oPosZ=x,y,z
ba(bp,index)
end
end
end
local function aM()
for index,dS in pairs(U)do
if OF.util.owns(dS)then
OF.util.optional("obj_mark_for_deletion",nil,dS)
end
U[index]=nil
end
end
local function cr(at)
if at==nil or not bx()then return end
local cM=ag(R())
local cN=OF.ring.radius()
local cf=aK(cN)
local drawn=2*cf+1
for index=drawn+1,2*ao+1 do
local cO=X[index]
if OF.util.owns(cO)then
OF.util.optional("obj_mark_for_deletion",nil,cO)
end
X[index]=nil
end
for index=1,drawn do
local out=cN*(index-cf-1)/cf
local x=at.x+math.sin(cM)*out
local z=at.z+math.cos(cM)*out
local y=J(x,z,at)+a1
local bq=X[index]
if bq==nil or bq.activeFlags==0 then
bq=OF.util.optional("spawn_non_sync_object",nil,
id_bhvStaticObject,E_MODEL_RED_FLAME,x,y,z,nil)
X[index]=bq
end
if bq~=nil then
bq.oPosX,bq.oPosY,bq.oPosZ=x,y,z
ba(bq,index)
end
end
end
local function aN()
for index,dT in pairs(X)do
if OF.util.owns(dT)then
OF.util.optional("obj_mark_for_deletion",nil,dT)
end
X[index]=nil
end
end
local function a4(dZ,bK,at,dx,dz,d_)
local cg=OF.ring.radius()
local a7=aK(cg)
local dA=dx*math.sin(bK)+dz*math.cos(bK)
local index=math.floor(dA/math.max(cg,1)*a7+0.5)+a7+1
if index<1 then index=1 end
if index>2*a7+1 then index=2*a7+1 end
local cZ=dZ[index]
if cZ~=nil and cZ.activeFlags~=0 then return cZ.oPosY end
local out=cg*(index-a7-1)/a7
return J(at.x+math.sin(bK)*out,at.z+math.cos(bK)*out,at)+d_
end
local function aB(m,y)
local c_=bn
if m.action~=nil and(m.action&ACT_FLAG_SHORT_HITBOX)~=0 then c_=a9 end
return m.pos.y<y+ae and m.pos.y+c_>y-ae
end
local function cs(m,at,dB,c0)
if m==nil or m.pos==nil or at==nil then return false end
if c0<T then return false end
local dx,dz=m.pos.x-at.x,m.pos.z-at.z
local c1=math.sqrt(dx*dx+dz*dz)
if c1>OF.ring.radius()+ai then return false end
if not aB(m,a4(U,aa(c0),at,dx,dz,
a0))then
return false
end
return aF(dB,c0,math.atan(dx,dz)%ad,c1)
end
local function bb(m,at,dC,c2)
if not bx()then return false end
if m==nil or m.pos==nil or at==nil then return false end
if c2<T then return false end
local dx,dz=m.pos.x-at.x,m.pos.z-at.z
local c3=math.sqrt(dx*dx+dz*dz)
if c3>OF.ring.radius()+ai then return false end
if not aB(m,a4(X,ag(c2),at,dx,dz,
a1))then
return false
end
return aG(dC,c2,math.atan(dx,dz)%ad,c3)
end
local function bg(m,at)
if at==nil or m==nil or m.pos==nil then return false end
return m.pos.y<at.y-cw
end
local aH={
low={key="blkbarkbirch",thick=70,bottom=15,share=1.0,seg=2.4},
high={key="blkbarkdark",thick=150,bottom=178,share=1.25,seg=1.5},
}
local aO,br=-0.55,math.pi/2
local bE=0.9
local aE,b6=5,2.5
local a5={w0=0.45,w1=1.30,ramp=75,climb=0.012,most=2.4}
local bh={climbing=1.0,quick=1.25,gentle=0.8}
local al=1.0
local function ay(t)
local C=a5
if t<=0 then return 0 end
if t<C.ramp then
local x=t/C.ramp
return al*(C.w0*t+(C.w1-C.w0)*C.ramp*(x*x*x-x*x*x*x/2))
end
local base=C.w0*C.ramp+(C.w1-C.w0)*C.ramp/2
local u=t-C.ramp
local bs=(C.most-C.w1)/C.climb
if u<=bs then return al*(base+C.w1*u+C.climb*u*u/2)end
return al*(base+C.w1*bs+C.climb*bs*bs/2+C.most*(u-bs))
end
local function aP(which,t)
local C=a5
local w
if t<=0 then
w=C.w0
elseif t<C.ramp then
local x=t/C.ramp
w=C.w0+(C.w1-C.w0)*(3*x*x-2*x*x*x)
else
w=math.min(C.most,C.w1+C.climb*(t-C.ramp))
end
w=w*al
if which=="high"then return w*math.abs(aO)end
return w
end
pcall(function()
local cz={}
for _,which in ipairs({"low","high"})do
cz[#cz+1]="of_blk_"..aH[which].key:sub(4).."_geo"
end
OF.ball.resolve_at_load(cz)
end)
local function ab()
return OF.gamemodes.option_now("variant")=="logs"
end
local function bH()
return OF.gamemodes.option_showing("hotrope","variant")=="logs"
end
local function am(which,t)
if which=="high"then return ay(t)*aO+br end
return ay(t)
end
local function aQ(which,dD,ef,b1,c4,dE)
local c5=aH[which].thick/2+ap+(dE or 0)
local half=c4<=c5 and math.pi/2 or math.asin(c5/c4)
local a,b=am(which,dD),am(which,ef)
local eg,ep=math.min(a,b),math.max(a,b)
local c6=ep-eg+2*half
if c6>=math.pi then return true end
local into=(b1-(eg-half))%math.pi
return into<=c6
end
local function bz(m,which,ct)
local L=aH[which]
local c7=bn
if m.action~=nil and(m.action&ACT_FLAG_SHORT_HITBOX)~=0 then c7=a9 end
local bottom,top=ct+L.bottom,ct+L.bottom+L.thick
return m.pos.y<top and m.pos.y+c7>bottom
end
local bd=0.3
local function a6(which,t,dx,dz)
local th=am(which,t)
local rate=am(which,t+0.05)-th
local dF=dx*math.sin(th)+dz*math.cos(th)
local nx,nz=math.cos(th),-math.sin(th)
local s=(rate>=0)==(dF>=0)and 1 or-1
local cA=math.sqrt(dx*dx+dz*dz)
local px,pz=nx*s,nz*s
if cA>1 then
px,pz=px+bd*dx/cA,pz+bd*dz/cA
end
local c8=math.sqrt(px*px+pz*pz)
if c8<1e-6 then return nx*s,nz*s end
return px/c8,pz/c8
end
local ch,cu=18,46
local function bO(which,t,d0)
local v=aP(which,t)*math.max(0,d0)/30
local c9=math.max(ch,math.min(cu,14+0.5*v))*aH[which].share
return c9,18+0.25*c9
end
local cX=1-aO
local function bi(t)
return cX*ay(t)-br
end
local function aV(t)
local n=math.floor(bi(t)/math.pi)+1
local da=n*math.pi
local lo,hi=t,t+4
local guard=0
while bi(hi)<da and guard<20 do
lo,hi=hi,hi+4
guard=guard+1
end
for _=1,30 do
local db=(lo+hi)/2
if bi(db)<da then lo=db else hi=db end
end
return hi,ay(hi)%math.pi
end
local aq,az=nil,nil
local aR=2.0
local aC=false
local function bA(t)
if aq==nil or t>aq or aq-t>60 then
aq,az=aV(t)
end
return aq,az
end
local aI={low={},high={}}
local function bF(which)
local key=aH[which].key
local entry=OF.util.asks(OF.spawner,"block_entry")and OF.spawner.block_entry(key)or nil
local id=entry~=nil and entry.model or nil
if id==nil then
local geo=OF.util.asks(OF.spawner,"block_geo")and OF.spawner.block_geo(key)or nil
id=geo~=nil and OF.util.optional("smlua_model_util_get_id",nil,geo)or nil
if id==E_MODEL_ERROR_MODEL then id=nil end
end
return id
end
local G={
DEMO_MARK=0x5E,DEMO_ALPHA=36,
demo={},hooked={},wraps={},stash={},n=0,
HUB={key="blkbarrelside",wide=240,tall=360},
CAPS={low="blklogbirchtop",high="blklogdarktop"},CAP_THICK=16,
hub=nil,caps={low={},high={}},
DUST_EVERY=6,dust=0,
flatY=nil,flatFor=nil,FLAT_SLACK=4,
DL_TYPES={[0x015]=true,[0x016]=true,[0x017]=true,[0x019]=true,
[0x01A]=true,[0x01B]=true,[0x01C]=true,[0x01D]=true,[0x030]=true},
}
function G.model(key)
local entry=OF.util.asks(OF.spawner,"block_entry")and OF.spawner.block_entry(key)or nil
local id=entry~=nil and entry.model or nil
if id==nil then
local geo=OF.util.asks(OF.spawner,"block_geo")and OF.spawner.block_geo(key)or nil
id=geo~=nil and OF.util.optional("smlua_model_util_get_id",nil,geo)or nil
if id==E_MODEL_ERROR_MODEL then id=nil end
end
return id
end
function G.wrap_list(d1)
local w=G.wraps[d1]
if w~=nil then return w end
if gfx_create==nil or gfx_get_command==nil or gfx_set_command==nil then return nil end
G.n=G.n+1
local ok,g=pcall(gfx_create,"of_hr_demo_"..G.n,5)
if not ok or g==nil then return nil end
local d2={
{"gsSPSetGeometryMode(G_FRESNEL_ALPHA_EXT)"},
{"gsSPFresnel(%i, %i)",0,G.DEMO_ALPHA},
{"gsSPDisplayList(%g)",d1},
{"gsSPClearGeometryMode(G_FRESNEL_ALPHA_EXT)"},
{"gsSPEndDisplayList()"},
}
for i,c in ipairs(d2)do
local dc=gfx_get_command(g,i-1)
if dc==nil or not pcall(gfx_set_command,dc,table.unpack(c))then return nil end
end
G.wraps[d1]=g
return g
end
function G.hook(o)
local root=o~=nil and o.header~=nil and o.header.gfx.sharedChild or nil
if root==nil then return false end
local bL,ci={root},0
while#bL>0 and ci<256 do
ci=ci+1
local bB=table.remove(bL)
if G.DL_TYPES[bB.type or-1]and G.hooked[bB]==nil then
G.hooked[bB]=bB.hookProcess or 0
bB.hookProcess=G.DEMO_MARK
end
local first=bB.children
local child,guard=first,0
while child~=nil and guard<64 do
bL[#bL+1]=child
child=child.next
guard=guard+1
if child==first then break end
end
end
return true
end
function G.unhook()
for dd,was in pairs(G.hooked)do
if dd.hookProcess==G.DEMO_MARK then dd.hookProcess=was end
end
G.hooked,G.demo={},{}
end
if type(hook_event)=="function"and HOOK_BEFORE_GEO_PROCESS~=nil and HOOK_ON_GEO_PROCESS~=nil then
OF.gamemodes.hook("hotrope",HOOK_BEFORE_GEO_PROCESS,function(aS)
if aS==nil or aS.hookProcess~=G.DEMO_MARK or next(G.demo)==nil then return end
if geo_get_current_object==nil or cast_graph_node==nil then return end
local dU=geo_get_current_object()
if dU==nil or G.demo[dU]==nil then return end
local S=OF.stretch
local shape=S~=nil and S.geo_wrap_first~=nil and S.geo_wrap_first(aS)
local cj=cast_graph_node(aS)
local d3=cj~=nil and cj.displayList or nil
local w=d3~=nil and G.wrap_list(d3)or nil
if w==nil then
if shape then S.geo_unhold(aS)end
return
end
G.stash[aS]={cj,d3,aS.flags,shape}
cj.displayList=w
aS.flags=(aS.flags&0xFF)|((LAYER_TRANSPARENT or 5)<<8)
end,nil,{route={marks={G.DEMO_MARK}},busyOf={G,"demo"}})
OF.gamemodes.hook("hotrope",HOOK_ON_GEO_PROCESS,function(bP)
local s=bP~=nil and G.stash[bP]or nil
if s==nil then return end
s[1].displayList=s[2]
bP.flags=s[3]
if s[4]then OF.stretch.geo_unhold(bP)end
G.stash[bP]=nil
end,nil,{busyOf={G,"stash"}})
end
function G.dress(o,de)
if o==nil then return end
if de then
if G.demo[o]==nil then
G.demo[o]=true
G.hook(o)
end
elseif next(G.demo)~=nil then
G.unhook()
end
end
function G.flat_floor(at,cP)
local key=string.format("%.0f:%.0f:%.0f:%.0f",at.x,at.y,at.z,cP)
if G.flatFor==key then return G.flatY end
G.flatFor,G.flatY=key,nil
if LEVEL_BOWSER_2~=nil and at.level==LEVEL_BOWSER_2 then return nil end
local d4,dG=math.huge,-math.huge
for i=0,8 do
local r=i==0 and 0 or cP*0.95
local a=ad*i/8
local y=J(at.x+math.sin(a)*r,at.z+math.cos(a)*r,at)
d4,dG=math.min(d4,y),math.max(dG,y)
end
if dG-d4<=G.FLAT_SLACK then G.flatY=dG end
return G.flatY
end
function G.put(o,x,y,z,yaw,sx,sy,sz)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw,0,0
o.header.gfx.angle.y=yaw
OF.util.optional("obj_scale_xyz",nil,o,sx,sy,sz)
end
function G.spawn(old,key,x,y,z)
if old~=nil and old.activeFlags~=0 then return old end
local model=G.model(key)
if model==nil then return nil end
return OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,nil)
end
function G.draw_hub(at)
local y=G.flatY or J(at.x,at.z,at)
local H=G.HUB
G.hub=G.spawn(G.hub,H.key,at.x,y,at.z)
if G.hub~=nil then G.put(G.hub,at.x,y,at.z,0,H.wide/200,H.tall/200,H.wide/200)end
end
function G.draw_caps(which,at,d5,dH,dV,df)
local L=aH[which]
local eq,er=math.sin(d5),math.cos(d5)
local yaw=math.floor(d5/math.pi*0x8000)%0x10000
local bQ=G.caps[which]
for k,d6 in ipairs({-1,1})do
local out=d6*(dH+G.CAP_THICK/2)
local x,z=at.x+eq*out,at.z+er*out
local y=(G.flatY or J(x,z,at))+L.bottom
bQ[k]=G.spawn(bQ[k],G.CAPS[which],x,y,z)
if bQ[k]~=nil then
G.put(bQ[k],x,y,z,yaw,dV*L.thick/200,dV*L.thick/200,G.CAP_THICK/200)
G.dress(bQ[k],df)
end
end
end
function G.dust_frame(at,eh,cQ)
G.dust=G.dust+1
if G.dust%G.DUST_EVERY~=0 or id_bhvWhitePuff1==nil or E_MODEL_WHITE_PUFF==nil then return 0 end
local es,et=math.sin(eh),math.cos(eh)
local n=0
for _,dg in ipairs({-1,1})do
local x,z=at.x+es*dg*cQ*0.97,at.z+et*dg*cQ*0.97
local y=(G.flatY or J(x,z,at))+10
if OF.slots.spawn_non_sync(id_bhvWhitePuff1,E_MODEL_WHITE_PUFF,x,y,z,nil)~=nil then n=n+1 end
end
return n
end
function G.motor(at,t)
if not OF.util.asks(OF.engine,"feed")then return false end
local K=OF.engine.KINDS~=nil and OF.engine.KINDS.logs or nil
if K==nil then return false end
local ei=aP("low",t)*1000
local share=math.max(0,math.min(1,(ei-K.idle)/(K.top-K.idle)))
return OF.engine.feed("logs",-1,share,share,at.x,at.y+200,at.z)
end
function G.clear()
local function bR(o)
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
bR(G.hub)
bR(G.caps.low[1]);bR(G.caps.low[2])
bR(G.caps.high[1]);bR(G.caps.high[2])
G.hub,G.caps=nil,{low={},high={}}
G.unhook()
end
OF.gamemodes.hook("hotrope",HOOK_ON_LEVEL_INIT,function()
aI={low={},high={}}
G.hub,G.caps,G.hooked,G.demo,G.stash,G.flatFor=nil,{low={},high={}},{},{},{},nil
end)
local function aT()
G.clear()
for _,which in ipairs({"low","high"})do
for i,o in pairs(aI[which])do
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
aI[which][i]=nil
end
end
end
local function bS(which,at,t)
local L=aH[which]
local model=bF(which)
if model==nil then return 0 end
local a8=OF.ring.radius()
local dh=L.thick*L.seg
local count=math.max(2,math.ceil(2*a8/dh))
local dW=2*a8/count
local di=am(which,t)
local eu,ev=math.sin(di),math.cos(di)
local yaw=math.floor(di/math.pi*0x8000)%0x10000
local cv=1
if OF.util.asks(OF.spawner,"build_fit")then cv=OF.spawner.build_fit(0)or 1 end
local bT=aI[which]
local dI=G.flat_floor(at,a8)
local bU=t<T
for i=count+1,#bT+8 do
local cR=bT[i]
if OF.util.owns(cR)then OF.util.optional("obj_mark_for_deletion",nil,cR)end
bT[i]=nil
end
for i=1,count do
local out=-a8+(i-0.5)*dW
local x,z=at.x+eu*out,at.z+ev*out
local y=(dI or J(x,z,at))+L.bottom
local o=bT[i]
if o==nil or o.activeFlags==0 then
o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,nil)
bT[i]=o
end
if o~=nil then
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw,0,0
o.header.gfx.angle.y=yaw
OF.util.optional("obj_scale_xyz",nil,o,cv*L.thick/200,cv*L.thick/200,
cv*(dW+2)/200)
G.dress(o,bU)
end
end
G.draw_caps(which,at,di,a8,cv,bU)
if which=="low"and not bU then G.dust_frame(at,di,a8)end
return count
end
local N,O=-1,0
local b7=false
local function dJ(m,dx,dz,ck,dj)
m.vel.x,m.vel.z,m.vel.y=dx*ck,dz*ck,dj
m.forwardVel=0
b7=true
local dl=OF.ragdoll
local dm=dl~=nil and type(dl.start)=="function"and(dl.start(m,true))==true
b7=false
if not dm then
OF.util.optional("set_mario_action",nil,m,ACT_THROWN_BACKWARD or ACT_BACKWARD_AIR_KB,0)
m.vel.x,m.vel.z,m.vel.y=dx*ck,dz*ck,dj
end
O=0
OF.gamemodes.round_sound_from(m.marioObj,SOUND_ACTION_BONK or SOUND_ACTION_HIT)
OF.util.optional("set_camera_shake_from_hit",nil,SHAKE_SMALL_DAMAGE or 2)
return dm
end
local function bj(m)
local dn=OF.ragdoll
return dn~=nil and dn.ACTION~=nil and m~=nil and m.action==dn.ACTION
end
local function aW(cl)
local over=OF.ring.margin(cl or 0)
return over~=nil and over<-ap
end
local function bt(m,at,dK,b8)
if m==nil or m.pos==nil or at==nil then return nil end
if b8<T or b8<N or bj(m)then return nil end
local dx,dz=m.pos.x-at.x,m.pos.z-at.z
local cB=math.sqrt(dx*dx+dz*dz)
if cB>OF.ring.radius()+aH.high.thick then return nil end
local dp=J(m.pos.x,m.pos.z,at)
local dL=math.atan(dx,dz)%ad
for _,which in ipairs({"high","low"})do
if bz(m,which,dp)and aQ(which,dK,b8,dL,cB)then
local ew,ex=a6(which,b8,dx,dz)
local d7,d8=bO(which,b8,cB)
dJ(m,ew,ex,d7,d8)
N=b8+bE
return which
end
end
return nil
end
local bV=(A_BUTTON or 0x8000)|(B_BUTTON or 0x4000)|(Z_TRIG or 0x2000)
local function bu(m)
if not bj(m)then
O=0
return nil
end
local c=m.controller
if c==nil then return O end
if((c.buttonPressed or 0)&(A_BUTTON or 0x8000))~=0 then O=O+1 end
local cS=OF.ragdoll
local dq=cS.downAt or 0
if((O>=aE and dq>=(cS.GETUP_AFTER or 15))or dq>=b6*30)
and type(cS.get_up)=="function"then
cS.get_up(m)
O=0
N=R()+bE*0.5
return aE
end
c.buttonPressed=(c.buttonPressed or 0)&~bV
c.stickMag=0
return O
end
local cm=math.floor(0x10000*10/360)
local function aX(at,t)
if at==nil or t<T-aR then return 0 end
local when,cT=bA(t)
if when==nil or when-t>aR then return 0 end
local left=when-t
local dr=left<0.6 and 2 or 8
if math.floor(t*30/dr)%2==1 then return 0 end
local ey=OF.ring.radius()
local drawn=0
for _,a in ipairs({cT,cT+math.pi})do
local dt=math.floor(a/ad*0x10000)%0x10000
drawn=drawn+OF.util.world_wedge(at,ey,dt,cm,6,4,255,60,40,230)
end
return drawn
end
local cC="out"
local mode={
key="hotrope",
caps={tiebreak=false},
resultsBy="survival",
name="Fire Skipper",
blurb="a rope of fire turns the floor - jump it or you are out",
how="A rope of fire spans the floor and turns, faster and faster.\n"
.."Jump it when it reaches you - miss and you are out.\n"
.."Everybody jumps one rope, each at their own moment.\n"
.."Hold the jump longer to go higher, as the rope quickens.\n"
.."The middle is always under it, so keep out of it.\n"
.."Step past the edge and you have seconds to get back.\n"
.."Slide off below the floor and that is out too.\n"
.."How fast the rope turns is set below.\n"
.."A head-height beam is a setting below - duck it.\n"
.."Or play Push-off: jump the low log, duck the high one.\n"
.."In Push-off a double jump hits the high log.\n"
.."In the original everybody cleared it together; not here.\n"
.."Last one still jumping wins, or the clock pays who is left.",
minPlayers=2,
maps=OF.PARTY_ARENAS,
room={sweep={"cannons"},
rules={interactions=PLAYER_INTERACTIONS_NONE}},
defaultLimit=120,
saysOut=true,
lensRole=cC,
music=SEQ_LEVEL_HOT,
target={name="floor width",
asks="Floor width",
shownIf=function()return false end,
default=a_,
min=700,max=aU,step=100},
out_cause=function()return OF.ring.cause and OF.ring.cause()or nil end,
options={
{key="size",name="Floor size",
help="how big the floor starts - it grows with the lobby",
choices={
{key="normal",name="normal",help="the usual floor, grown for a big lobby"},
{key="snug",name="snug",help="a smaller floor - less room to dodge"},
{key="roomy",name="roomy",help="a bigger floor - more room to run"},
}},
{key="rope",name="Rope speed",
help="the climb decides whether a round is a minute or ten",
choices={
{key="climbing",name="normal",
help="gentle at first, quicker every second"},
{key="quick",name="quick",
help="starts fast and steepens; a full lobby, short"},
{key="gentle",name="gentle",
help="quickens too, only slowly, so the clock decides more"},
}},
{key="beam",name="Second rope",
help="a beam at head height too - duck it, do not jump",
shownIf={variant="fire"},
choices={
{key="off",name="off",
help="one rope, at the floor"},
{key="on",name="on",
help="a second rope at head height - duck it"},
}},
{key="variant",name="What sweeps the floor",
help="the rope of fire, or push-off logs",
choices={
{key="fire",name="a rope of fire",
help="jump it as it comes round, or you are out"},
{key="logs",name="push-off",
help="two logs knock you flat - off the floor is out"},
}},
},
}
function mode.ragdollOnKnock()return ab()end
function mode.arenaRing()
local at=not ab()and OF.ring.at()or nil
if at~=nil then at.r=OF.ring.radius()end
return at
end
mode.ringEdge=ab
function mode.setup(players,bC)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,OF.ring.ROLE_IN)
end
local named=bC~=nil and(bC.targetNamed
or(OF.gamemodes.targetChoice~=nil and OF.gamemodes.targetChoice[mode.key]~=nil))
if named then
OF.ring.set_opening(bC.target)
else
OF.ring.set_opening(mode.size_opening(OF.gamemodes.option_now("size"),#players))
end
end
mode.SIZE_SCALE={normal=1,snug=0.8,roomy=1.25}
function mode.size_opening(pick,count)
local base=math.floor(a_*(mode.SIZE_SCALE[pick]or 1)+0.5)
return OF.ring.opening_for(base,count,aU)
end
function mode.pin()
OF.ring.pin()
end
function mode.on_start()
OF.ring.on_start()
local speed=cc()
aL,aj=speed.base,speed.climb
al=bh[OF.gamemodes.option_now("rope")]or bh.climbing
ax=0
ak=nil
a3=false
N,O=-1,0
aq,az,aC=nil,nil,false
end
function mode.before_mario_update(m)
if OF.util.round_screen()and ab()then
local at=OF.ring.at()
aM()
aN()
if at~=nil then
local t=R()
bS("low",at,t)
bS("high",at,t)
G.draw_hub(at)
G.motor(at,t)
end
elseif OF.util.round_screen()then
local at=OF.ring.at()
aT()
cq(at)
cr(at)
else
aM()
aN()
aT()
end
if m~=nil and m.playerIndex==0 and ab()then bu(m)end
if not ab()then OF.ring.tick_window()end
if OF.ring.am_out()then OF.ring.watch_frame(m)end
end
local function aY(rate,step)
local pace=math.floor(rate*60/ad/step)
if ak~=nil and pace>ak then
OF.gamemodes.cue("hazard",nil,"hrfaster")
end
if ak==nil or pace>ak then ak=pace end
end
local function bI(m,at,cU,cV)
if m==nil or m.pos==nil or at==nil then return end
aY(bD(cV),cp)
if cV<T then return end
local dx,dz=m.pos.x-at.x,m.pos.z-at.z
local cD=math.sqrt(dx*dx+dz*dz)
if cD>OF.ring.radius()+ai then return end
local cW=math.atan(dx,dz)%ad
if aF(cU,cV,cW,cD)
or(bx()and aG(cU,cV,cW,cD))then
OF.gamemodes.round_sound_throttled("hrpass",8,SOUND_OBJ_FLAME_BLOWN,
m.marioObj)
end
end
local bJ=5
local cE=ap*1.5
local function aZ(m,at,dM,du)
if m==nil or m.pos==nil or at==nil then return nil end
aY(aP("low",du),bJ)
if du<T then return nil end
if not aC then
aC=true
OF.gamemodes.cue("hazard",nil,"hrlive")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("roundstate",OF.lang.t("LOGS LIVE"),nil,{quiet=true})
end
end
local dx,dz=m.pos.x-at.x,m.pos.z-at.z
local dv=math.sqrt(dx*dx+dz*dz)
if dv>OF.ring.radius()+aH.high.thick then return nil end
local dN=math.atan(dx,dz)%ad
local played=nil
for _,which in ipairs({"low","high"})do
if aQ(which,dM,du,dN,dv,cE)then
played=OF.gamemodes.round_sound_throttled("hrlog"..which,12,
which=="low"and SOUND_GENERAL_SWISH_AIR or SOUND_GENERAL_SWISH_AIR_2,m.marioObj)or played
end
end
return played
end
local function b9(bf,at)
if at==nil or bf==nil then return nil end
local order={}
for _,entry in ipairs(OF.gamemodes.with_role(OF.ring.ROLE_IN))do
local d9=entry.np or gNetworkPlayers[entry.localIndex]
if d9~=nil and d9.globalIndex~=nil then
table.insert(order,d9.globalIndex)
end
end
table.sort(order)
order=OF.gamemodes.turned(order)
local place=nil
for k,g in ipairs(order)do
if g==bf then place=k end
end
if place==nil then return nil end
local cn=ad*(place-1)/#order
local out=OF.ring.radius()*bo
return cn,at.x+math.sin(cn)*out,at.z+math.cos(cn)*out
end
local function bW(m,at)
if a3 then return end
if OF.gamemodes.since_start()>bZ then
a3=true
return
end
if m==nil or m.pos==nil then return end
if not OF.util.asks(OF.net,"snap_to")then return end
local np=gNetworkPlayers[0]
if np==nil then return end
if at.level~=nil and np.currLevelNum~=at.level then return end
if at.area~=nil and np.currAreaIndex~=at.area then return end
local _,x,z=b9(np.globalIndex,at)
if x==nil then return end
local yaw=atan2s~=nil and atan2s(at.z-z,at.x-x)or 0
OF.net.snap_to(x,J(x,z,at)+60,z,yaw)
if m.faceAngle~=nil then m.intendedYaw=m.faceAngle.y end
OF.util.camera_behind_soon()
a3=true
end
function mode.update()
if OF.ring.am_out()then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
local at=OF.ring.at()
if at==nil then return end
local m=gMarioStates[0]
if m~=nil then
if(m.health or 0)<0x880 then m.health=0x880 end
m.hurtCounter=0
if m.pos~=nil then m.peakHeight=m.pos.y end
end
local now=R()
local from=ax
if from>now or now-from>av*40 then from=now end
if now-from<av then from=now-av end
if from<0 then from=0 end
ax=now
bW(m,at)
if OF.gamemodes.in_grace()then
if bg(m,at)then OF.ring.go_out("Off the edge")end
return
end
if ab()then
bt(m,at,from,now)
aZ(m,at,from,now)
if bg(m,at)or aW(0)then
OF.ring.go_out("Pushed off the floor")
end
return
end
if cs(m,at,from,now)then
OF.ring.go_out("Caught by the rope")
return
end
if bb(m,at,from,now)then
OF.ring.go_out("Caught by the beam")
return
end
bI(m,at,from,now)
if bg(m,at)then
OF.ring.go_out("Off the edge")
return
end
if OF.ring.timed_out(0)then
OF.ring.go_out("Off the floor")
end
end
function mode.host_update()
local ending,who=OF.ring.verdict()
if ending==OF.ring.LAST_ONE then
OF.gamemodes.finish("@ won.",who.np.name,
who.np.name)
elseif ending==OF.ring.NOBODY_PUSHABLE then
OF.gamemodes.abandon("Nobody left on the floor to burn.")
elseif ending==OF.ring.RING_EMPTY then
OF.gamemodes.finish("The rope took everybody.")
end
end
mode.symmetric=true
function mode.overtime()
return OF.ring.overtime(15)
end
function mode.on_timeout()
local ah=OF.ring.pushable()
if#ah==1 then
OF.gamemodes.finish("@ won.",ah[1].np.name,
ah[1].np.name)
return
end
if#ah==0 then
OF.gamemodes.finish("Nobody was left jumping.")
return
end
local names={}
for _,entry in ipairs(ah)do
if entry.np~=nil and entry.np.name~=nil then
table.insert(names,entry.np.name)
end
end
OF.gamemodes.finish(#ah==1 and"Time - 1 player won."or"Time - @ players won.",
{names=names},tostring(#ah))
end
function mode.cleanup()
aM()
aN()
aT()
N,O=-1,0
aq,az,aC,al=nil,nil,false,1.0
OF.ring.let_go()
aL=P.climbing.base
aj=P.climbing.climb
ax=0
a3=false
end
function mode.terms()
if bH()then
return OF.lang.fill("push-off: two @ log rows, off is out",aA())
end
return OF.lang.fill("last one jumping, a @ rope@",aA(),
bG()and" and a beam"or"")
end
function mode.seat_for(b2)
return b9(b2,OF.ring.at())
end
function mode.seat_share()
return bo
end
function mode.rope_angle(t)
return aa(t)%ad
end
function mode.rope_sweeps(dO,ej,b3,ea)
return aF(dO,ej,b3,ea)
end
function mode.rope_rate(t)
return bD(t)
end
function mode.rope_speeds()
return P
end
function mode.rope_clear()
return cb
end
function mode.beam_angle(t)
return ag(t)%ad
end
function mode.beam_sweeps(dP,ek,b4,eb)
return aG(dP,ek,b4,eb)
end
function mode.beam_gap(t)
return bN(t)
end
function mode.beam_gap_min()
return a2
end
function mode.rope_half_arc(ec)
return aw(ec)
end
function mode.judge_now()
local at=OF.ring.at()
local m=gMarioStates[0]
if at==nil or m==nil then return nil end
local t=R()
return cs(m,at,t,t),bb(m,at,t,t)
end
mode.ROPE_BODY=ai
mode.FAIR_FROM=co
mode.FLAME_REACH_UP=ae
mode.BEAM_DRAW=a1
function mode.standing(bw)
if OF.gamemodes.role(bw)==OF.ring.ROLE_OUT then return"OUT"end
if not OF.util.can_play(bw)then return"AWAY"end
return nil
end
function mode.hud()
local at=OF.ring.at()
if at~=nil and ab()then aX(at,R())end
if OF.ring.am_out()then
OF.gamemodes.out_banner()
return
end
local over=OF.ring.margin(0)
if over==nil then
OF.gamemodes.away_banner("You are not in the floor's area")
return
end
local m0=gMarioStates[0]
if ab()and bj(m0)and OF.util.asks(OF.hud,"prompt")then
OF.hud.prompt("jump",OF.lang.t("Mash to get up"),O/aE,{tone="warn"})
end
local left=OF.ring.window_left(0)
if left~=nil and OF.util.asks(OF.hud,"state_line")then
OF.hud.state_line("back",OF.lang.t("Back in"),{prio=85,tone="warn",
urgent=true,figure=math.max(1,math.ceil(left))})
end
end
function mode.pauseControls()
if ab()then
return OF.pause.walking({jump=OF.lang.t("Single jump the low log; mash to get up")})
end
return OF.pause.walking({jump=OF.lang.t("Jump the rope - hold for height")})
end
mode.LOGS,mode.MASH_NEED,mode.AUTO_UP,mode.CROSS_WARN=aH,aE,b6,aR
mode.LOG_CURVE,mode.LOG_PACE=a5,bh
mode.PO=G
function mode.log_angle(which,t)return am(which,t)end
mode.log_rate,mode.log_push,mode.log_push_dir=aP,bO,a6
mode.next_crossing,mode.draw_crossing=aV,aX
mode.off_the_floor,mode.hear_the_logs=aW,aZ
function mode.log_pace(k)if k~=nil then al=k end return al end
function mode.log_sweeps(which,dQ,el,a,d)return aQ(which,dQ,el,a,d)end
function mode.logs_judge(m,at,dR,eo)return bt(m,at,dR,eo)end
function mode.mash_frame(m)return bu(m)end
function mode.log_objects()return aI end
function mode.log_model(which)return bF(which)end
function mode.forget_push()N,O,aC=-1,0,false end
mode.contract={
leaves=function(_,_)end,
endStats={},
controls={},
rules="Jump the turning rope of fire each time it reaches you - miss and you are out. The last one jumping wins.",
}
OF.gamemodes.register(mode)
