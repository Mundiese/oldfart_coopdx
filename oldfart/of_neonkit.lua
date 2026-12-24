OF=OF or{}
OF.neonkit=OF.neonkit or{}
local nk=OF.neonkit
nk.COLOURS={cyan={0,240,255},pink={255,40,200},amber={255,200,0},green={60,255,90},white={255,255,255},red={255,50,40},blue={40,120,255},}nk.SEATS={"cyan","pink","amber","green"}nk.GLOW={blue="blkglowblue",pink="blkglowpink",amber="blkglowamber",green="blkglowgreen"}nk.CELL=200
nk.STRIP_LEN=400
nk.STRIP_PACE=2
nk.BACK_W,nk.BACK_H=2000,1000
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
local ag={}
function nk.model(geo)
local aa=ag[geo]if aa==nil then
aa=at_load("smlua_model_util_get_id",geo)if aa==E_MODEL_ERROR_MODEL then aa=nil end
ag[geo]=aa
end
return aa
end
function nk.strip_geo(ax)return"of_nk_strip_"..tostring(ax).."_geo"end
function nk.strip_list(ay)return"of_nk_strip_"..tostring(ay).."_shape_strip"end
function nk.orb_geo(az)return"of_nk_orb_"..tostring(az).."_geo"end
function nk.orb_model(aA)return nk.model(nk.orb_geo(aA))end
local ah={}
function nk.block_model(aB)
local key=nk.GLOW[aB]or aB
local al=ah[key]if al==nil then
al=OF.util.asks(OF.mgkit,"block_model")and OF.mgkit.block_model(key)or nil
ah[key]=al
end
return al
end
local N={}N.__index=N
local ai={}
function nk.stage(owner)
local s=ai[owner]if s==nil then
s=setmetatable({owner=owner,key=nil,cubes={},props={},tags={},looks={},strips={},lists={}},N)ai[owner]=s
end
return s
end
local function aC(o)if o==nil or o.activeFlags==0 then return true end
return OF.util.asks(OF.util,"owns")and not OF.util.owns(o)end
local function aD(o)if not aC(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
function nk.cells(aM,aP,aN,aQ,z0,aR)
local out={}
local nx=math.max(1,math.floor((aP-aM)/nk.CELL+0.5))
local ny=math.max(1,math.floor((aQ-aN)/nk.CELL+0.5))
local w,h=(aP-aM)/nx,(aQ-aN)/ny
for i=0,nx-1 do
for j=0,ny-1 do
out[#out+1]={x=aM+(i+0.5)*w,y=aN+j*h,z=(z0+aR)/2,sx=w,sy=h,sz=aR-z0}end
end
return out
end
function nk.run(aS,aT,aU,aV,z)
local out={}
local dx,dy=aU-aS,aV-aT
local aE=math.sqrt(dx*dx+dy*dy)if aE<1 then return out end
local n=math.max(1,math.floor(aE/nk.STRIP_LEN+0.5))
local step=aE/n
local aO=math.floor(math.atan(dy,dx)*32768/math.pi+0.5)%65536
for k=0,n-1 do
local t=(k+0.5)/n
out[#out+1]={x=aS+dx*t,y=aT+dy*t,z=z,roll=aO,scale=step/nk.STRIP_LEN}end
return out
end
function N:build(key,spec)if self.key==key and self.key~=nil then return true end
self:clear()if spec==nil or not OF.util.asks(OF.mgkit,"wall")then return false end
for _,b in ipairs(spec.boxes or{})do
local model=nk.block_model(b.look or"blue")if model~=nil then
local list=OF.mgkit.wall(nk.cells(b[1],b[2],b[3],b[4],b[5],b[6]),model)for _,o in pairs(list)do
self.cubes[#self.cubes+1]=o
if b.tag~=nil then
self.tags[o]=b.tag
self.looks[o]=b.look or"blue"end
end
end
end
local bhv=OF.mgkit.PROP_BHV or id_bhvStaticObject
for _,r in ipairs(spec.strips or{})do
local aj=r.colour or"blue"
local model=nk.model(nk.strip_geo(aj))if model~=nil then
for _,p in ipairs(nk.run(r[1],r[2],r[3],r[4],r[5]))do
local o=OF.slots.spawn_non_sync(bhv,model,p.x,p.y,p.z,function(n)n.oFaceAngleYaw,n.oFaceAnglePitch,n.oFaceAngleRoll=0,0,p.roll
n.oOpacity=255
OF.util.optional("obj_scale_xyz",nil,n,p.scale,1,1)end)if o~=nil then
self.props[#self.props+1]=o
self.strips[o]=aj
if r.tag~=nil then self.tags[o]=r.tag end
end
end
self.lists[aj]=true
end
end
local back=nk.model("of_nk_back_geo")for _,p in ipairs(spec.panels or{})do
if back~=nil then
local o=OF.slots.spawn_non_sync(bhv,back,p[1],p[2],p[3],function(n)n.oFaceAngleYaw,n.oFaceAnglePitch,n.oFaceAngleRoll=0,0,0
OF.util.optional("obj_scale_xyz",nil,n,p[4]/nk.BACK_W,p[5]/nk.BACK_H,1)if n.header~=nil and n.header.gfx~=nil then n.header.gfx.skipInViewCheck=true end
end)if o~=nil then self.props[#self.props+1]=o end
end
end
for aF in pairs(self.lists)do
if OF.util.asks(OF.texscroll,"own")then
OF.texscroll.own(nk.strip_list(aF),nk.STRIP_PACE,0,self.owner)end
end
if#self.cubes+#self.props==0 then return false end
self.key=key
return true
end
function N:tint(tag,am,R)
local n=0
local ab=am~=nil and nk.block_model(am)or nil
local T=R~=nil and nk.model(nk.strip_geo(R))or nil
for o,t in pairs(self.tags)do
if t==tag and not aC(o)then
if self.strips[o]~=nil then
if T~=nil and self.strips[o]~=R then
OF.slots.set_model(o,T)self.strips[o]=R
n=n+1
end
elseif ab~=nil and self.looks[o]~=am then
OF.slots.set_model(o,ab)self.looks[o]=am
n=n+1
end
end
end
if T~=nil and not self.lists[R]and OF.util.asks(OF.texscroll,"own")then
self.lists[R]=OF.texscroll.own(nk.strip_list(R),nk.STRIP_PACE,0,self.owner)end
return n
end
function N:pace(ds)for aG in pairs(self.lists)do
if OF.util.asks(OF.texscroll,"own_rate")then OF.texscroll.own_rate(nk.strip_list(aG),ds,0)end
end
end
function N:built()return self.key~=nil end
function N:count()return#self.cubes+#self.props end
function N:clear()if OF.util.asks(OF.mgkit,"wall_clear")then OF.mgkit.wall_clear(self.cubes)end
for i,o in ipairs(self.props)do aD(o)self.props[i]=nil end
self.cubes,self.props,self.tags,self.looks,self.strips={},{},{},{},{}if OF.util.asks(OF.texscroll,"own_release")then OF.texscroll.own_release(self.owner)end
self.lists={}self.key=nil
end
local U=false
function nk.forget_stages()for _,s in pairs(ai)do
s.cubes,s.props,s.tags,s.looks,s.strips={},{},{},{},{}s.key=nil
end
U=true
end
hook_event(HOOK_ON_LEVEL_INIT,function()nk.forget_stages()end)
function nk.court(cx,cy,cz,w,h,aH,ak,strip,tag,aL)
local t=nk.CELL
local hw=w/2
local z0,z1=cz-aH/2,cz+aH/2
local x0,x1,y0,y1=cx-hw,cx+hw,cy,cy+h
local spec={boxes={},strips={},panels={}}
local B=spec.boxes
B[#B+1]={x0-t,x1+t,y0-t,y0,z0,z1,look=ak,tag=tag}B[#B+1]={x0-t,x1+t,y1,y1+t,z0,z1,look=ak,tag=tag}B[#B+1]={x0-t,x0,y0,y1,z0,z1,look=ak,tag=tag}B[#B+1]={x1,x1+t,y0,y1,z0,z1,look=ak,tag=tag}for _,b in ipairs(aL or{})do
B[#B+1]={cx+b[1],cx+b[2],cy+b[3],cy+b[4],z0,z1,look=b.look or ak,tag=b.tag or tag}end
local S=spec.strips
for _,z in ipairs({z1+6,z0+6})do
S[#S+1]={x0,y0+2,x1,y0+2,z,colour=strip,tag=tag}S[#S+1]={x0,y1-2,x1,y1-2,z,colour=strip,tag=tag}S[#S+1]={x0+2,y0,x0+2,y1,z,colour=strip,tag=tag}S[#S+1]={x1-2,y0,x1-2,y1,z,colour=strip,tag=tag}end
spec.panels[1]={cx,cy+h/2,z0-12,w+4*t,h+4*t}return spec,{x0=x0,x1=x1,y0=y0,y1=y1,z=cz}end
local G,ad=nil,nil
function nk.light(aI,ae)
local mods=OF.modifiers
if mods==nil or type(mods.set_lighting)~="function"or ae==nil then return false end
G,ad=aI,ae
local now=mods.lightingNow
if not U and type(now)=="table"and now[1]==ae[1]and now[2]==ae[2]and now[3]==ae[3]then
return true
end
U=false
return mods.set_lighting(ae[1],ae[2],ae[3])==true
end
function nk.light_off(ao)if G==nil or(ao~=nil and ao~=G)then return false end
G,ad=nil,nil
if OF.util.asks(OF.modifiers,"clear_dark")then OF.modifiers.clear_dark()end
return true
end
function nk.light_held()return G end
function nk.glow(key,x,y,z,av,aJ,ap)if not OF.util.asks(OF.util,"le_hold")then return false end
if x==nil or av==nil then return OF.util.le_let_go(key)and false end
return OF.util.le_hold(key,x,y,z,av[1],av[2],av[3],aJ or 900,ap or 1.6)end
function nk.flat_stick(m)
local c=m~=nil and m.controller or nil
if c==nil then return 0 end
local y=tonumber(c.stickY)or 0
if OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()then return 0 end
c.stickY=0
local x=tonumber(c.stickX)or 0
c.stickMag=x<0 and-x or x
return y
end
function nk.hold_line(m,z)if m==nil or z==nil then return end
if m.pos~=nil then m.pos.z=z end
if m.vel~=nil then m.vel.z=0 end
m.slideVelZ=0
local o=m.marioObj
if o~=nil then
o.oPosZ=z
local aK=o.header~=nil and o.header.gfx or nil
if aK~=nil and aK.pos~=nil then aK.pos.z=z end
end
end
local J={holder=nil,lent=false,at=nil}nk.lensState=J
nk.LENS_EASE=0.18
local O={0.3,0.3,0.8,0.8}
local function P(aw,x,y,z)if aw~=nil then aw.x,aw.y,aw.z=x,y,z end
end
function nk.lens_off(aq)if J.holder==nil or(aq~=nil and aq~=J.holder)then return false end
if J.lent and OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(J.holder)end
J.holder,J.lent,J.at=nil,false,nil
local s=gLakituState
if s~=nil then
s.posHSpeed,s.posVSpeed=O[1],O[2]s.focHSpeed,s.focVSpeed=O[3],O[4]end
OF.util.optional("skip_camera_interpolation",nil)return true
end
function nk.lens_allowed()if gLakituState==nil or gLakituState.pos==nil then return false end
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then return false end
if OF.util.asks(OF.util,"hands_on")and OF.util.hands_on()~=nil then return false end
if OF.util.asks(OF.util,"round_screen")and not OF.util.round_screen()then return false end
return true
end
function nk.lens(X,fx,fy,fz,back,up)if not nk.lens_allowed()then
nk.lens_off(X)return false
end
if J.holder~=X then
nk.lens_off()J.holder=X
end
if not J.lent and OF.util.asks(OF.util,"lend_free_cam")then
OF.util.lend_free_cam(X)J.lent=true
end
local at=J.at
if at==nil then
at={x=fx,y=fy,z=fz,back=back,up=up or 0}J.at=at
OF.util.optional("skip_camera_interpolation",nil)else
local e=nk.LENS_EASE
at.x=at.x+(fx-at.x)*e
at.y=at.y+(fy-at.y)*e
at.z=at.z+(fz-at.z)*e
at.back=at.back+(back-at.back)*e
at.up=at.up+((up or 0)-at.up)*e
end
local s=gLakituState
local px,py,pz=at.x,at.y+at.up,at.z+at.back
P(s.pos,px,py,pz)P(s.curPos,px,py,pz)P(s.goalPos,px,py,pz)P(s.focus,at.x,at.y,at.z)P(s.curFocus,at.x,at.y,at.z)P(s.goalFocus,at.x,at.y,at.z)s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
s.yaw=0
return true
end
function nk.stick_to_picture(m)if J.holder==nil or m==nil or m.area==nil or m.area.camera==nil then return false end
m.area.camera.yaw=0
return true
end
function nk.ready()return type(nk.stage)=="function"and type(nk.lens)=="function"end
