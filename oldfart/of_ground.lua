OF=OF or{}
OF.ground=OF.ground or{}
local ground=OF.ground
local floors={}
local painted=nil
local aU=nil
local painting=false
local U={}
local aY={}
local bE={}
local bD=nil
local flood={line=nil,painted=nil,obj=nil}
local aM="ofLavaFront"
local ae,aN=nil,0
local bf=0
local X,T,ax,aZ=nil,nil,nil,nil
local ag=false
local J=nil
local R=nil
local G=nil
local aj=nil
local P,ay,ap=nil,nil,nil
local bW=0.5
local av={800,2500,false}
local cv={"the low ground","all but the high ground","the whole course","a spreading fire","only where nobody is standing","only where somebody has stood","it pulls back while somebody is down","where somebody died",}
local a3={fire=#av+1,spare=#av+2,path=#av+3,relief=#av+4,graves=#av+5,}
function ground.stage_name(level)if type(level)~="number"or level~=level then return nil end
return cv[math.floor(level)]end
function ground.stage_count()return#cv
end
local bo={lava=0x0001,sand=0x0022}
local ad="lava"
local function O()if ad=="sand"then return bo.sand end
return SURFACE_BURNING or bo.lava
end
function ground.set_hazard(kind)if kind=="sand"then ad="sand"else ad="lava"end
return ad
end
function ground.hazard()return ad end
local function bA()if ad=="sand"then return"The floor is quicksand - @"end
return"The floor is lava - @"end
local aC=0
local bN=false
local ak,bg,a_,bp=nil,nil,nil,nil
local aI=nil
local aD=nil
local az=nil
local a9=nil
local a4=nil
local bh=0
local aT=0
local aV={}
local ab=0
local aA={}
local bq=nil
local aE={lava=false,trail=false}
local al=nil
local aF=nil
local function cC(cc)if cc==nil then return false end
local normal=cc.normal
if normal==nil or type(normal.y)~="number"then return false end
return normal.y>bW
end
local function cw(aW)if aW==nil then return nil end
if type(aW.upperY)=="number"then return aW.upperY end
local v1,c5,c6=aW.vertex1,aW.vertex2,aW.vertex3
if v1==nil or c5==nil or c6==nil then return nil end
return math.max(v1.y,c5.y,c6.y)end
function ground.remeasure(aX)if aX==nil then return false end
local entry=floors[#floors]if entry==nil or entry.surface~=aX then return false end
local top=cw(aX)if top==nil then return false end
local v1,cV,cW=aX.vertex1,aX.vertex2,aX.vertex3
entry.top=top
bD=nil
if v1~=nil and cV~=nil and cW~=nil then
entry.low=math.min(v1.y,cV.y,cW.y)entry.x=(v1.x+cV.x+cW.x)/3
entry.z=(v1.z+cV.z+cW.z)/3
else
entry.low=top
end
return true
end
function ground.height_factors()
local W=OF.warp
local cY,ty=1,1
if OF.util.asks(W,"land_loaded")then
local _,y=W.land_loaded()cY=tonumber(y)or 1
end
if OF.util.asks(W,"land_size_now")then
local on,_,fy=W.land_size_now()ty=on and tonumber(fy)or 1
end
if cY<0.05 or ty<0.05 then return 1,1 end
return cY,ty
end
local function aP()if bD==nil then
local low,high=nil,nil
for _,entry in ipairs(floors)do
local y,t=entry.low,entry.top
if y~=nil and(low==nil or y<low)then low=y end
if t~=nil and(high==nil or t>high)then high=t end
end
bD={low=low,high=high}end
return bD.low,bD.high
end
function ground.lowest()
local low=aP()if low==nil then return nil end
local de,df=ground.height_factors()return low*df/de
end
function ground.counted()return#floors
end
local a6={}
local aa=0
do
local aO={{key="ground",name="Ordinary ground",type=0x0000,says="what a block already is - the way out of anything else"},{key="ice",name="Ice",type=0x002E,says="you keep going after you stop pressing"},{key="lava",name="Lava",type=0x0001,says="the same field The floor is lava writes, on one block"},{key="sand",name="Sand",type=0x0029,says="walks and sounds like sand, and harms nobody"},{key="quicksand",name="Quicksand",type=0x0021,says="you sink a little way into it, and no further"},{key="slippery",name="Slippery",type=0x0014,says="less than ice, and you can still turn on it"},{key="slide",name="Slide",type=0x0013,says="what a slide is made of"},{key="grip",name="Grip",type=0x0015,says="nothing slides on it, whatever the level is doing"},{key="hard",name="Hard",type=0x0030,says="a landing on it always hurts"},}
local ci={}for _,row in ipairs(aO)do ci[row.key]=row end
ground.MATERIALS=aO
function ground.material(key)if type(key)~="string"then return nil end
return ci[key]end
function ground.material_keys()
local keys={}for _,row in ipairs(aO)do keys[#keys+1]=row.key end
return keys
end
local cd={}for index,row in ipairs(aO)do cd[row.key]=index end
function ground.material_index(key)if type(key)~="string"then return nil end
return cd[key]end
function ground.material_at(index)index=tonumber(index)if index==nil then return nil end
local row=aO[math.floor(index)]return row~=nil and row.key or nil
end
local function ba(object)if object==nil then return nil end
if not(OF.util.asks(OF.util,"alive")and OF.util.alive(object))then
return nil
end
local id=tonumber(object.oSyncID)if id==nil or id~=id or id<=0 then return nil end
return math.floor(id)end
ground.material_name_of=ba
function ground.wear(object,key)return ground.wear_id(ba(object),key)end
function ground.wear_id(id,key)if type(id)~="number"or id~=id or id<=0 then return false end
local row=ci[key]if row==nil then return false end
id=math.floor(id)if a6[id]==nil then aa=aa+1 end
a6[id]=row
return true
end
function ground.bare(object)return ground.bare_id(ba(object))end
function ground.bare_id(id)if type(id)~="number"then return false end
id=math.floor(id)if a6[id]==nil then return false end
a6[id]=nil
aa=aa-1
return true
end
function ground.worn(object)
local id=ba(object)if id==nil then return nil end
local row=a6[id]return row~=nil and row.key or nil
end
function ground.worn_id(id)if type(id)~="number"then return nil end
local row=a6[math.floor(id)]return row~=nil and row.key or nil
end
function ground.worn_count()return aa
end
function ground.forget_materials()a6={}aa=0
end
hook_event(HOOK_ON_OBJECT_UNLOAD,function(object)if aa==0 then return end
local id=ba(object)if id==nil or a6[id]==nil then return end
a6[id]=nil
aa=aa-1
end)end
function ground.forget_pool()floors={}bD=nil
aY={}bE={}a_,bp=nil,nil
ground.forget_materials()aV={}ab=0
aA={}bq=nil
aF=nil
az=nil
a9=nil
a4=nil
J=nil
X,T=nil,nil
G=nil
aj=nil
P=nil
ae=nil
if ag then
R=0
if OF.util.is_host()then OF.util.publish(aM,0)end
end
end
local function bS()
local n=#floors
if n==0 or not OF.util.asks(OF.util,"alive")then return false end
return not OF.util.alive(floors[1].surface)and not OF.util.alive(floors[n].surface)end
ground.pool_gone=bS
hook_event(HOOK_ON_ADD_SURFACE,function(N,cI)if cI then
if aa==0 then return end
if N==nil then return end
local object=N.object
if object==nil then return end
local id=tonumber(object.oSyncID)if id==nil then return end
local row=a6[math.floor(id)]if row==nil then return end
N.type=row.type
return
end
if OF.scaler~=nil and OF.scaler.adding then return end
if OF.util.asks(OF.terrain,"is_own")and OF.terrain.is_own(N)then return end
if OF.gravplanet~=nil and OF.gravplanet.loadingCollision=="drawn"then return end
if N~=nil and N.object~=nil and SURFACE_BURNING~=nil
and OF.util.asks(OF.spawner,"is_lava_block")and OF.spawner.is_lava_block(N.object)then
N.type=SURFACE_BURNING
end
if not cC(N)then return end
local top=cw(N)if top==nil then return end
if bS()then ground.forget_pool()end
local v1,v2,v3=N.vertex1,N.vertex2,N.vertex3
local low=top
if v1~=nil and v2~=nil and v3~=nil then
low=math.min(v1.y,v2.y,v3.y)end
table.insert(floors,{surface=N,was=N.type,wasForce=N.force,top=top,low=low,x=(v1~=nil and v2~=nil and v3~=nil)and(v1.x+v2.x+v3.x)/3 or 0,z=(v1~=nil and v2~=nil and v3~=nil)and(v1.z+v2.z+v3.z)/3 or 0,})bD=nil
bq=nil
if painting and not ag
and(aU==nil or top<=aU)and ground.burnable(N.type)then
N.type=O()end
if ground.line_arrives~=nil then ground.line_arrives(N,top)end
end)hook_event(HOOK_ON_CLEAR_AREAS,function()ground.forget_pool()end)
local function ah(cJ)return OF.util.asks(OF.util,"alive")and OF.util.alive(cJ)end
local function ce(entry)if ak~=nil and a_==nil then a_,bp=ground.middle()end
if ak~=nil and ground.leanable(entry.was)and(bg==nil or entry.top<=bg)and a_~=nil then
local dx,dz=entry.x-a_,entry.z-bp
if ak==ground.IN then dx,dz=-dx,-dz end
if ak==ground.ROUND then dx,dz=-dz,dx end
local cK=ground.ON_THE_SPOT or 1.0
if math.abs(dx)>cK or math.abs(dz)>cK then
return SURFACE_HORIZONTAL_WIND,(ground.yaw_of(dx,dz)>>8)&0xFF
end
end
return entry.was,entry.wasForce
end
ground.base_of=ce
local function aJ(entry)
local want,force=ce(entry)
local changed=false
if entry.surface.type~=want then entry.surface.type=want;changed=true end
if force~=nil and entry.surface.force~=force then entry.surface.force=force end
return changed
end
function ground.restore()ground.unblow()return ground.restore_hazard()end
function ground.unblow()aC=0
bN=false
local was=ak
ak,bg,a_,bp=nil,nil,nil,nil
if was==nil then return 0 end
local put=0
for _,entry in ipairs(floors)do
if ah(entry.surface)and entry.surface.type==SURFACE_HORIZONTAL_WIND
and entry.was~=SURFACE_HORIZONTAL_WIND then
entry.surface.type=entry.was
if entry.wasForce~=nil then entry.surface.force=entry.wasForce end
put=put+1
end
end
return put
end
function ground.restore_hazard()painted=nil
aU=nil
painting=false
ag=false
ae=nil
J=nil
X,T=nil,nil
R=nil
G=nil
aj=nil
P=nil
al=nil
aF=nil
aE.lava=false
if not aE.trail then
aV={}ab=0
aA={}end
if OF.util.is_host()then OF.util.publish(aM,nil)end
local put=0
for _,entry in ipairs(floors)do
if ah(entry.surface)and aJ(entry)then put=put+1 end
end
return put
end
local cj={[0x000A]=true,[0x0038]=true,}
function ground.burnable(b5)return cj[b5]~=true
end
function ground.paint_to(cD)
local put=0
local bX=0
for _,entry in ipairs(floors)do
if ah(entry.surface)then
local cX=(cD==nil or entry.top<=cD)and ground.burnable(entry.was)if cX then
if entry.surface.type~=O()then
entry.surface.type=O()put=put+1
end
bX=bX+1
elseif aJ(entry)then
put=put+1
end
end
end
aU=cD
painting=true
P=nil
return bX,put
end
function ground.paint(level)if type(level)~="number"or level<1 then level=1 end
if level>#av then level=#av end
ground.restore_hazard()painted=level
local band=av[level]
local low=ground.lowest()
local cL=nil
if band and low~=nil then cL=low+band end
local cx=ground.paint_to(cL)if cx>0 then
local name=ground.stage_name(level)if name~=nil and OF.util.asks(OF.notify,"show")then
OF.notify.show(bA(),"warn",5,name)end
end
return cx
end
local a7=4
local aw=6
ground.CREEP_PUBLISH=aw
local function ck()
local best,aK=nil,nil
for _,entry in ipairs(floors)do
if best==nil or entry.top<best.top then
best,aK=entry,nil
elseif entry.top==best.top and ah(entry.surface)then
if aK==nil then aK=ground.name_of(best.surface)end
local name=ground.name_of(entry.surface)if name~=nil and(aK==nil or name<aK)then
best,aK=entry,name
end
end
end
return best
end
local function aq()J=ck()aj=#floors
G=0
if J==nil then return false end
local dg,sy,dh=J.x,J.top,J.z
for _,entry in ipairs(floors)do
local dx,dy,dz=entry.x-dg,entry.top-sy,entry.z-dh
local away=math.sqrt(dx*dx+dy*dy+dz*dz)entry.away=away
if away>G then G=away end
end
local order={}for i,entry in ipairs(floors)do order[i]=entry;entry.orderAt=i end
table.sort(order,function(a,b)if a.away~=b.away then return a.away<b.away end
return a.orderAt<b.orderAt
end)X,T=order,nil
return true
end
function ground.creep_to(bi,cM)if type(bi)~="number"then return 0 end
if J==nil or aj~=#floors then
if not aq()then return 0 end
end
local cN=O()if cM and X~=nil and T~=nil and R~=nil and bi>=R
and aZ==cN then
local i=T+1
local a5=ax or 0
while X[i]~=nil and X[i].away<=bi do
local entry=X[i]if ah(entry.surface)and ground.burnable(entry.was)then
if entry.surface.type~=cN then entry.surface.type=cN end
a5=a5+1
end
i=i+1
end
T,ax=i-1,a5
R=bi
painting=true
ground.creepSteps=(ground.creepSteps or 0)+1
return a5
end
local bF=0
local hz=O()for _,entry in ipairs(floors)do
if ah(entry.surface)and ground.burnable(entry.was)then
if entry.away~=nil and entry.away<=bi then
if entry.surface.type~=hz then entry.surface.type=hz end
bF=bF+1
elseif entry.surface.type==hz and entry.was~=hz then
aJ(entry)end
end
end
R=bi
painting=true
if X~=nil then
local i=0
while X[i+1]~=nil and X[i+1].away<=bi do i=i+1 end
T,ax,aZ=i,bF,hz
end
ground.creepWalks=(ground.creepWalks or 0)+1
return bF
end
function ground.creep()ground.restore_hazard()ag=true
painted=#av+1
R=0
ae=nil
aq()if J~=nil and OF.util.asks(OF.notify,"show")then
OF.notify.show("A fire has started at the bottom of this course","warn",6)end
return J~=nil
end
function ground.creeping()return ag
end
function ground.creep_at()if J==nil then return nil end
return ground.name_of(J.surface)end
function ground.creep_front()if not ag then return nil end
return R,G
end
function ground.creep_eta(cl)if not ag then return nil end
if J==nil or R==nil then return nil end
local m=gMarioStates[cl or 0]if m==nil or m.pos==nil then return nil end
local dx=m.pos.x-J.x
local dy=m.pos.y-J.top
local dz=m.pos.z-J.z
local bw=R
if G==nil or bw<G then
bw=bw+a7*math.min(bf,aw-1)if G~=nil and bw>G then bw=G end
end
local left=math.sqrt(dx*dx+dy*dy+dz*dz)-bw
if left<=0 then return 0 end
return left/(a7*30)end
local cm={"sand","lava","water"}ground.LINE_SURFACE={lava=0x0001,sand=0x0023}ground.LINE_STEPS=3
function ground.line_height(step,low,high)low=low or ground.lowest()high=high or ground.highest()if low==nil or high==nil then return nil end
local cO=math.max(0,high-low)
local up
if step==1 then up=800
elseif step==2 then up=2500
else up=math.max(3500,cO*0.75)end
return low+math.max(0,math.min(up,cO-150))end
local function a0(top)
local best,cn=nil,nil
for _,kind in ipairs(cm)do
local h=aY[kind]if h~=nil and top<=h and(cn==nil or h>=cn)then best,cn=kind,h end
end
return best
end
ground.line_kind_at=a0
local function bG(entry)
local t=entry.surface.type
return(t==ground.LINE_SURFACE.lava or t==ground.LINE_SURFACE.sand)and t~=entry.was
end
function ground.lines_paint()aY={}bE={}
local ly,di=ground.height_factors()
local low,high=aP()if low~=nil then low,high=low/ly,high/ly end
for kind,step in pairs(U)do
local h=ground.line_height(step,low,high)bE[kind]=h
aY[kind]=h~=nil and h*ly or nil
end
aY.water=flood.line~=nil and flood.line*ly/di or nil
flood.painted=aY.water
local under=0
for _,entry in ipairs(floors)do
if ah(entry.surface)then
local kind=ground.burnable(entry.was)and a0(entry.top)or nil
local want=kind~=nil and ground.LINE_SURFACE[kind]or nil
if want~=nil then
if entry.surface.type~=want then entry.surface.type=want end
under=under+1
elseif bG(entry)then
aJ(entry)end
end
end
if OF.util.asks(OF.scaler,"follow_now")then OF.scaler.follow_now()end
return under
end
function ground.floor_line(kind,step)if ground.LINE_SURFACE[kind]==nil then return 0 end
step=tonumber(step)if step==nil or step<1 then U[kind]=nil
else U[kind]=math.min(ground.LINE_STEPS,math.floor(step))end
return ground.lines_paint()end
function ground.floor_line_step(kind)return U[kind]end
function ground.floor_line_at(kind)
local h=bE[kind]if h==nil then return nil end
local _,dj=ground.height_factors()return h*dj
end
function ground.line_holds(entry)return next(U)~=nil and bG(entry)end
function ground.line_arrives(cf,top)if next(U)==nil or not ground.burnable(cf.type)then return end
local kind=a0(top)if kind~=nil and ground.LINE_SURFACE[kind]~=nil then cf.type=ground.LINE_SURFACE[kind]end
end
ground.WATER_REPAINT=64
ground.WATER_SCALE=1.25
local aQ
function ground.water_line(h)h=tonumber(h)if h~=nil then h=math.floor(h)end
if h==flood.line then return end
flood.line=h
local c7,dl=ground.height_factors()
local here=h~=nil and h*c7/dl or nil
aY.water=here
if next(U)~=nil then
local was=flood.painted
if(here==nil)~=(was==nil)or(here~=nil and math.abs(here-was)>=ground.WATER_REPAINT*c7)then
ground.lines_paint()end
end
aQ(false)end
function ground.water_line_at()return flood.line end
local b6=800
ground.PLANE_HALF=1500
local am={}
function ground.hazard_plane_at(kind)return am[kind]end
function ground.lay_sheet_floors(m)if m==nil or m.playerIndex~=0 or next(am)==nil then return 0 end
local add=rawget(_G,"smlua_collision_add_surface")if type(add)~="function"then return 0 end
local e=ground.PLANE_HALF
local x,z=math.floor(m.pos.x),math.floor(m.pos.z)
local n=0
for kind,y in pairs(am)do
local t=ground.LINE_SURFACE[kind]
local c8,dm={x=x-e,y=y,z=z-e},{x=x-e,y=y,z=z+e}
local c9,dn={x=x+e,y=y,z=z+e},{x=x+e,y=y,z=z-e}if pcall(add,true,t,c8,dm,c9)then n=n+1 end
if pcall(add,true,t,c8,c9,dn)then n=n+1 end
end
return n
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,ground.lay_sheet_floors,OF.LOCAL_MARIO)
local bH={lava={token="hazardSheet",geo="of_hz_lava_geo",drift=0.6,tex="of_hz_lava_tex_sheet",vanilla="texture_waterbox_lava"},sand={token="hazardSheetSand",geo="of_hz_sand_geo",drift=0.35,tex="of_hz_sand_tex_sheet",vanilla="ssl_quicksand"}}ground.SHEETS=bH
local function cZ(da)
local RT=OF.retint
if RT==nil or type(RT.copy)~="function"or type(RT.claim)~="function"then return false end
local made=RT.copy(da.vanilla)if made==nil then return false end
RT.claim("hazard",da.tex,made,true)return true
end
local function cP(db)db.worn=nil
if OF.retint~=nil and type(OF.retint.claim)=="function"then OF.retint.claim("hazard",db.tex,nil)end
end
local bj=0
local function co(kind,dp)if next(U)~=nil then return bE[kind]end
if painting and aU~=nil and not ag and kind==(ad=="sand"and"sand"or"lava")then
return aU/dp
end
return nil
end
local function a1()
local W=OF.warp
if not OF.util.asks(W,"land_size_now")then return 1,1 end
local on,fx,_,fz=W.land_size_now()if not on then return 1,1 end
return math.max(1,math.abs(tonumber(fx)or 1)),math.max(1,math.abs(tonumber(fz)or 1))end
ground.sheet_widths=a1
function ground.forget_sheet_models()for _,dq in pairs(bH)do dq.modelId=nil end
end
local function bY()
local modes=OF.gamemodes
if modes==nil or not OF.util.asks(modes,"show_token")then return end
local free=OF.groups==nil or not OF.util.asks(OF.groups,"mine")or OF.groups.mine()==OF.groups.FREE
bj=bj+1
local dc,c_=1,1
if free and(next(U)~=nil or painting)then dc,c_=ground.height_factors()end
for kind,sh in pairs(bH)do
local line=free and co(kind,dc)or nil
if line~=nil and flood.line~=nil and line<=flood.line/c_ then line=nil end
if line==nil then
if sh.a~=nil then
modes.hide_token(sh.token)sh.a,sh.y=nil,nil
cP(sh)end
am[kind]=nil
else
if sh.a==nil then sh.a=line-400 end
local cQ=line-sh.a
if math.abs(cQ)<=2 then sh.a=line
else sh.a=sh.a+math.max(-14,math.min(14,cQ*0.06+(cQ>0 and 1 or-1)))end
sh.y=sh.a*c_
local sx,sz=a1()
local cR=(bj*sh.drift)%b6
local dx,dz=cR*sx,cR*0.6*sz
if sh.modelId==nil then
local found=false
if OF.util.optional("mod_file_exists",false,"actors/"..sh.geo..".bin")==true then
found=OF.util.optional("smlua_model_util_get_id",nil,sh.geo)or false
end
if found==E_MODEL_ERROR_MODEL then found=false end
sh.modelId=found
end
local id=sh.modelId or nil
if id~=nil and id~=E_MODEL_ERROR_MODEL then
local o=modes.show_token(sh.token,id,{x=dx,y=sh.y+4,z=dz})if o~=nil and sh.worn==nil then sh.worn=cZ(sh)end
if o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.pos~=nil then
o.header.gfx.pos.x,o.header.gfx.pos.y,o.header.gfx.pos.z=dx,sh.y+4,dz
end
if o~=nil and(sh.o~=o or sh.sx~=sx or sh.sz~=sz)then
OF.util.optional("obj_scale_xyz",nil,o,sx,1,sz)sh.o,sh.sx,sh.sz=o,sx,sz
end
am[kind]=(sh.a==line)and math.floor(sh.y+4.5)or nil
else
am[kind]=nil
end
end
end
end
hook_event(HOOK_UPDATE,bY)aQ=function(cS)
local h=flood.line
local o=flood.obj
if o~=nil and not OF.util.owns(o)then o,flood.obj=nil,nil end
local model=nil
if h~=nil and type(OF.gm_flood_plane)=="function"then model=OF.gm_flood_plane()end
if h==nil or model==nil then
if o~=nil then
OF.util.drop_own(o)flood.obj=nil
end
return
end
if h>32000 then h=32000 end
if o==nil then
if not OF.util.asks(OF.slots,"spawn_non_sync")then return end
local m=gMarioStates[0]if m==nil or m.marioObj==nil then return end
o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,0,h,0,nil)if o==nil then return end
if o.header~=nil and o.header.gfx~=nil then o.header.gfx.skipInViewCheck=true end
flood.obj=o
flood.sx,flood.sz=nil,nil
end
local c0,c1=a1()if flood.sx~=c0 or flood.sz~=c1 then
OF.util.optional("obj_scale_xyz",nil,o,ground.WATER_SCALE*c0,1,ground.WATER_SCALE*c1)flood.sx,flood.sz=c0,c1
end
if o.oPosY~=h then
o.oPosX,o.oPosY,o.oPosZ=0,h,0
local cy=o.header~=nil and o.header.gfx or nil
if cy~=nil and cy.pos~=nil then cy.pos.x,cy.pos.y,cy.pos.z=0,h,0 end
end
if cS and type(OF.gm_flood_scroll_plane)=="function"then OF.gm_flood_scroll_plane()end
end
function ground.water_surface()return flood.obj end
function ground.water_frame()if flood.line~=nil or flood.obj~=nil then aQ(true)end
end
hook_event(HOOK_UPDATE,ground.water_frame)hook_event(HOOK_ON_LEVEL_INIT,function()if next(U)~=nil then ground.lines_paint()end
for _,dr in pairs(bH)do dr.worn=nil end
ground.forget_sheet_models()end)
local function b7()if ad=="sand"then return end
local cz=ground.creep_eta(0)if cz==nil then return end
if OF.util.menu_has_screen()then return end
local text
if cz<=0 then
text=OF.lang.t(ad=="sand"and"The sand is here"or"The fire is here")else
text=OF.lang.fill(ad=="sand"and"Sand in @s"or"Fire in @s",math.floor(cz+0.5))end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
local width=djui_hud_get_screen_width()
local size=OF.util.text_size(text,0.7)
local r,g,b=255,140,60
if ad=="sand"then r,g,b=230,196,120 end
if cz<=5 and math.floor(cz*2)%2==0 then r,g,b=255,255,255 end
OF.util.text(text,(width-size)*0.5,64,0.7,r,g,b,255)end
hook_event(HOOK_UPDATE,function()if not ag then ae=nil;return end
if#floors==0 then return end
if OF.util.is_host()then
if G==nil or aj~=#floors then aq()end
if ae==nil then ae,aN=R or 0,aw end
local bx=ae+a7
if G~=nil and bx>G then bx=G end
ae=bx
aN=aN+1
local c2=gGlobalSyncTable[aM]if aN>=aw or(G~=nil and bx>=G and c2~=math.floor(bx))then
aN=0
OF.util.publish(aM,math.floor(bx))end
end
local bO=gGlobalSyncTable[aM]if bO~=P then bf=0 else bf=bf+1 end
if type(bO)=="number"and(bO~=P or#floors~=ay
or ad~=ap)then
ground.creep_to(bO,P~=nil and type(P)=="number"and bO>P
and#floors==ay and ad==ap)P,ay,ap=bO,#floors,ad
end
end)ground.TIDE_KEY="ofGroundTide"
local ai=10000
local bP=30*30
local bZ=false
local aG=nil
local br=0
local aH=nil
local bk=0
local a2=0
local bn,bl=nil,nil
local function bI()
local cE=OF.util
if cE==nil then return 0 end
local frame=cE.optional("get_global_timer",nil)if frame~=nil and frame==bn and bl~=nil then
return bl
end
local now
local cT=cE.optional("clock_elapsed_f64",nil)if type(cT)=="number"then
now=cT*30
elseif type(frame)=="number"then
now=frame
else
now=0
end
bn,bl=frame,now
return now
end
local function bb()a2=a2+1
if a2>99999 then a2=1 end
return a2
end
local function cA(text)
local bits={}for part in string.gmatch(tostring(text),"[^:]+")do
table.insert(bits,part)end
if#bits<3 then return false end
local stamp=tonumber(bits[2])
local bs=tonumber(bits[3])if type(stamp)~="number"or stamp~=stamp then return false end
if type(bs)~="number"or bs~=bs or bs<=0 then
return false
end
br=stamp%ai
aH=bs
bk=bI()aG=text
return true
end
local function bB()aG,aH=nil,nil
br,bk=0,0
end
local function aL()
local text=gGlobalSyncTable[ground.TIDE_KEY]if type(text)~="string"or text==""then
if aG~=nil then bB()end
return false
end
if text~=aG then return cA(text)end
return true
end
local function aR()if not aL()then return nil end
local bQ=bI()-bk
if bQ<0 then bQ=0 end
return(br+bQ*ai/(aH*30))%ai
end
function ground.tide_height(base,bt)
local b_=aR()if b_==nil then return nil end
if type(base)~="number"then base=0 end
if type(bt)~="number"then bt=0 end
return base+bt*math.sin(b_/ai*2*math.pi)end
function ground.tide_armed()return aL()end
function ground.tide_progress()return aR()end
function ground.tide_arm(b0)if not OF.util.is_host()then return false end
if type(b0)~="number"or b0<=0 then return false end
bZ=true
local text=bb()..":0:"..math.floor(b0)
OF.util.publish(ground.TIDE_KEY,text)aL()return true
end
function ground.tide_disarm()if not OF.util.is_host()then return false end
bZ=false
OF.util.publish(ground.TIDE_KEY,"")bB()return true
end
hook_event(HOOK_UPDATE,function()if not bZ then return end
if not OF.util.is_host()then return end
local frame=OF.util.optional("get_global_timer",nil)if type(frame)~="number"or frame%bP~=0 then return end
local b1=aR()if b1==nil or aH==nil then return end
local text=bb()..":"..string.format("%.2f",b1)..":"..math.floor(aH)
OF.util.publish(ground.TIDE_KEY,text)aL()end)
local b2,cg,bJ=1,2,3
function ground.middle()if#floors==0 then return nil end
local x,z=0,0
for _,entry in ipairs(floors)do
x=x+entry.x
z=z+entry.z
end
return x/#floors,z/#floors
end
local function cU(dx,dz)return math.floor(math.atan(dx,dz)*0x8000/math.pi+0.5)&0xFFFF
end
ground.yaw_of=cU
local b8=1.0
ground.ON_THE_SPOT=b8
function ground.blow(which,c3)if which~=b2 and which~=cg and which~=bJ then
return 0
end
local dd,dt=ground.middle()if dd==nil then return 0 end
ak,bg,a_,bp=which,c3,dd,dt
local cp=0
aC=0
for _,entry in ipairs(floors)do
if ah(entry.surface)then
if not ground.leanable(entry.was)then
aC=aC+1
elseif(painting and entry.surface.type==O()and entry.was~=O())or ground.line_holds(entry)then
else
aJ(entry)if entry.surface.type==SURFACE_HORIZONTAL_WIND and entry.was~=SURFACE_HORIZONTAL_WIND then
cp=cp+1
end
end
end
end
P=nil
bN=true
return cp
end
ground.OUT,ground.IN,ground.ROUND=b2,cg,bJ
function ground.blow_spared()return aC
end
local cF={[0x0000]=true,[0x0004]=true,[0x0009]=true,[0x0013]=true,[0x0014]=true,[0x0015]=true,[0x0016]=true,[0x0029]=true,[0x002A]=true,[0x002C]=true,[0x002E]=true,[0x0030]=true,[0x0035]=true,[0x0036]=true,[0x0037]=true,[0x0068]=true,[0x0073]=true,[0x0074]=true,[0x0075]=true,[0x0076]=true,[0x0077]=true,[0x0078]=true,[0x0079]=true,}
function ground.leanable(b9)return cF[b9]==true
end
function ground.highest()
local _,high=aP()if high==nil then return nil end
local du,dv=ground.height_factors()return high*dv/du
end
function ground.share(level)if#floors==0 then return nil end
if type(level)~="number"then level=painted end
if level==nil then return nil end
if level==a3.path then return ab/#floors end
local band=av[level]if not band then return 1 end
local low=ground.lowest()if low==nil then return nil end
local under=0
for _,entry in ipairs(floors)do
if entry.top<=low+band then under=under+1 end
end
return under/#floors
end
local cq=2166136261
local cr=16777619
local function fold(cG,value)if type(value)~="number"or value~=value then return nil end
if value<-32768 or value>32767 then return nil end
cG=(cG~(math.floor(value)%65536))&0xFFFFFFFF
return(cG*cr)&0xFFFFFFFF
end
function ground.name_of(bz)if bz==nil then return nil end
local a,b,c=bz.vertex1,bz.vertex2,bz.vertex3
if a==nil or b==nil or c==nil then return nil end
local a8=cq
for _,corner in ipairs({a,b,c})do
a8=fold(a8,corner.x)if a8==nil then return nil end
a8=fold(a8,corner.y)if a8==nil then return nil end
a8=fold(a8,corner.z)if a8==nil then return nil end
end
return a8
end
local function ch(m)return m~=nil and m.playerIndex==0
end
local cs=90
local aB=nil
function ground.left_the_map(m)if not ch(m)then return end
aB=0
end
function ground.at_edge()return aB
end
if HOOK_ON_COLLIDE_LEVEL_BOUNDS~=nil then
hook_event(HOOK_ON_COLLIDE_LEVEL_BOUNDS,ground.left_the_map)end
local function b3()if aB==nil then return end
aB=aB+1
if aB>cs then aB=nil end
end
hook_event(HOOK_UPDATE,b3)
local function ca()if aB==nil then return end
if not painting and not bN then return end
if OF.util.menu_has_screen()then return end
local text=OF.lang.t("No ground here - the level ends")djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
local width=djui_hud_get_screen_width()
local size=OF.util.text_size(text,0.6)
OF.util.text(text,(width-size)*0.5,104,0.6,255,210,120,220)end
hook_event(HOOK_ON_HUD_RENDER,function()b7()if OF.util.asks(OF,"hud_reset_params")then OF.hud_reset_params()end
ca()end,{group="FREE"})
local bC,bT,bU=1,2,3
ground.LETHAL,ground.OPEN,ground.LAVA=bC,bT,bU
local bK={[bC]=0x000A,[bT]=0x0012,[bU]=0x0001,}
local bL={"the bottom of the world","nothing to stand on","lava",}
function ground.line_kind_name(kind)if type(kind)~="number"or kind~=kind then return nil end
return bL[math.floor(kind)]end
function ground.line_kind_count()return#bL
end
local function aS()if az==nil then return false end
local ct,was,wrote=az,a9,a4
az,a9,a4=nil,nil,nil
if was==nil then return false end
if not ah(ct)then return false end
if ct.type~=wrote then return false end
if ct.type~=was then ct.type=was end
return true
end
function ground.set_line(kind,height)if type(kind)~="number"or bK[kind]==nil then return false end
if type(height)~="number"or height~=height then return false end
aS()aI=kind
aD=height
bh=0
aT=0
return true
end
function ground.clear_line()
local put=aS()aI=nil
aD=nil
return put
end
function ground.line()if aI==nil then return nil end
return aI,aD
end
function ground.line_holding()if az==nil then return nil end
return az,a9
end
function ground.line_took()return bh
end
function ground.line_spared()return aT
end
function ground.line_step()aS()if aI==nil or aD==nil then return false end
if type(find_floor)~="function"then return false end
local m=gMarioStates[0]if not ch(m)then return false end
if m.pos==nil or m.vel==nil then return false end
local x=m.pos.x+m.vel.x
local y=m.pos.y+m.vel.y
local z=m.pos.z+m.vel.z
local height,bd=find_floor(x,y,z)if bd==nil or type(height)~="number"then return false end
if not ah(bd)then return false end
if height>aD then return false end
if y>height then return false end
local was=bd.type
if not ground.leanable(was)then
aT=aT+1
return false
end
local wants=bK[aI]bd.type=wants
az=bd
a9=was
a4=wants
bh=bh+1
return true
end
hook_event(HOOK_UPDATE,ground.line_step)
local bu={}for _,cB in ipairs({ACT_BUBBLED,ACT_DROWNING,ACT_WATER_DEATH,ACT_STANDING_DEATH,ACT_QUICKSAND_DEATH,ACT_ELECTROCUTION,ACT_SUFFOCATION,ACT_DEATH_ON_STOMACH,ACT_DEATH_ON_BACK,ACT_EATEN_BY_BUBBA})do
if type(cB)=="number"then bu[cB]=true end
end
local cb=4
local function bV()if bq~=nil then return bq end
local index={}for _,entry in ipairs(floors)do
if entry.stamp==nil then entry.stamp=ground.name_of(entry.surface)end
if entry.stamp~=nil then index[entry.stamp]=entry end
end
bq=index
return index
end
local function bM()
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me==nil then return nil end
local cu=nil
for _,row in ipairs(OF.util.connected_players())do
local np=row.np
if np~=nil and np.currLevelNum==me.currLevelNum
and np.currAreaIndex==me.currAreaIndex then
local m=gMarioStates[row.localIndex]if m~=nil and m.pos~=nil and m.floor~=nil
and type(m.floorHeight)=="number"and m.pos.y<=m.floorHeight+cb
and ah(m.floor)then
local name=ground.name_of(m.floor)if name~=nil then
cu=cu or{}cu[name]=true
end
end
end
end
return cu
end
local function b4()
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me==nil then return false end
for _,row in ipairs(OF.util.connected_players())do
local c4=row.np
if c4~=nil and c4.currLevelNum==me.currLevelNum
and c4.currAreaIndex==me.currAreaIndex then
local m=gMarioStates[row.localIndex]if m~=nil and bu[m.action]==true then return true end
end
end
return false
end
function ground.is_trodden(bR)if bR==nil then return false end
if not ah(bR)then return false end
local name=ground.name_of(bR)if name==nil then return false end
return aV[name]==true
end
function ground.trodden_count()return ab
end
function ground.remembering()return al
end
function ground.trail(on)aE.trail=(on==true)if not aE.trail and not aE.lava then
aV={}ab=0
aA={}end
return aE.trail
end
function ground.tread_step()if not(aE.lava or aE.trail)then return 0 end
if#floors==0 then return 0 end
local now=bM()
local index=(al~=nil)and bV()or nil
local ao=0
if now~=nil then
for name in pairs(now)do
if aV[name]==nil then
aV[name]=true
ab=ab+1
if al==a3.path and index~=nil then
local entry=index[name]if entry~=nil and ah(entry.surface)and ground.burnable(entry.was)and entry.surface.type~=O()then
entry.surface.type=O()ao=ao+1
end
end
end
end
end
if al==a3.spare and index~=nil then
for name in pairs(aA)do
if now==nil or now[name]==nil then
local entry=index[name]if entry~=nil and ah(entry.surface)and ground.burnable(entry.was)and entry.surface.type~=O()then
entry.surface.type=O()ao=ao+1
end
end
end
if now~=nil then
for name in pairs(now)do
if aA[name]==nil then
local entry=index[name]if entry~=nil and ah(entry.surface)and aJ(entry)then
ao=ao+1
end
end
end
end
end
if al==a3.relief then
local cH=b4()if cH~=aF then
local low=ground.lowest()if cH and low~=nil and av[1]then
ground.paint_to(low+av[1])else
ground.paint_to(nil)end
aF=cH
ao=ao+1
end
end
aA=now or{}return ao
end
function ground.remember(level)if type(level)~="number"or level~=level then return false end
level=math.floor(level)if level~=a3.spare and level~=a3.path and level~=a3.relief then
return false
end
ground.restore_hazard()aE.lava=true
al=level
painted=level
aF=false
aA={}if level~=a3.path then ground.paint_to(nil)end
ground.tread_step()
local name=ground.stage_name(level)if name~=nil and OF.util.asks(OF.notify,"show")then
OF.notify.show(bA(),"warn",5,name)end
return true
end
hook_event(HOOK_UPDATE,ground.tread_step)
function ground.ready()return true
end
