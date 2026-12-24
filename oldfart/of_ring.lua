OF=OF or{}
OF.ring=OF.ring or{}
local G=OF.ring
G.PALETTE={white=0,red=1,yellow=2,violet=3,teamred=4,teamblue=5,green=6,gold=7,rose=8,amber=9,crimson=10,silver=11}G.SCHEME={wall="white",edge="red",objective="yellow",vorhelm="violet",liorah="rose",skarnith="silver"}G.SPARKS={vorhelm="ember"}G.SEGMENTS=40
G.MODEL_R=1000
G.MODEL_H=100
G.GLOW=170
G.CLIMB,G.DROP=260,700
G.HOLD_IN=50
G.REFLOOR=30
G.LINE_LEN=160
G.SQUARE_LINE=0.00045
G.LINE_HALF=120
G.CORNERS=4
G.DRAW_FAR=20000
G.rings={}G.frame=0
if type(smlua_model_util_get_id)=="function"then
G.MODEL_WALL=smlua_model_util_get_id("of_foe_ringwall_geo")G.MODEL_EDGE=smlua_model_util_get_id("of_foe_ringedge_geo")G.MODEL_LINE=smlua_model_util_get_id("of_foe_ringline_geo")G.MODEL_CORNER=smlua_model_util_get_id("of_foe_ringcorner_geo")end
function G.square_width(s)
local ai=s.r*G.SQUARE_LINE*1000/G.MODEL_R
return ai,G.LINE_HALF*ai
end
function G.square_reach(s)
local _,half=G.square_width(s)
local per=G.SEGMENTS//4
local R=(s.r-half)/(1+2/(per*G.LINE_LEN))return R,2*R/per/G.LINE_LEN
end
function G.count(s)return G.SEGMENTS+(s.shape=="square"and G.CORNERS or 0)end
function G.case_of(spec)
local name=spec.colour
if name==nil and spec.role~=nil then name=G.SCHEME[spec.role]end
if name==nil then name=G.SCHEME[spec.mode=="edge"and"edge"or"wall"]end
return G.PALETTE[name]or 0
end
local function P(o)
local id=G.ids[o.oHealth or-1]
local spec=id~=nil and G.rings[id]or nil
if spec==nil or spec.pieces==nil or spec.pieces[o.oBehParams2ndByte or 0]~=o then
obj_mark_for_deletion(o)end
end
if type(hook_behavior)=="function"then
G.BHV=hook_behavior(nil,OBJ_LIST_UNIMPORTANT,false,function(o)o.oFlags=(OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1)|(OBJ_FLAG_ACTIVE_FROM_AFAR or 0)o.oIntangibleTimer=-1
o.oDrawingDistance=G.DRAW_FAR
end,P,"of boundary ring")end
G.ids,G.nextTag={},1
local function U(x,y,z)if find_floor_height==nil then return y end
local h=find_floor_height(x,y+G.CLIMB+40,z)if h==nil or h<-10000 then return nil end
return h
end
function G.set(id,spec)if id==nil or type(spec)~="table"or spec.r==nil then return nil end
local J=G.rings[id]
local shape=spec.shape=="square"and"square"or"circle"if J~=nil and J.x==spec.x and J.z==spec.z and J.y==spec.y and J.r==spec.r
and J.shape==shape
and J.mode==(spec.mode or"wall")and G.case_of(J)==G.case_of(spec)then
J.glow,J.holds,J.scope=spec.glow or J.glow,spec.holds,spec.scope or J.scope
return J
end
if J~=nil and J.shape==shape and J.mode==(spec.mode or"wall")and G.case_of(J)==G.case_of(spec)then
J.x,J.y,J.z,J.r=spec.x or 0,spec.y or 0,spec.z or 0,spec.r
J.glow,J.holds,J.scope=spec.glow or J.glow,spec.holds,spec.scope or J.scope
J.readAt=-1000
return J
end
if J~=nil then G.clear(id)end
local s={x=spec.x or 0,y=spec.y or 0,z=spec.z or 0,r=spec.r,shape=shape,lift=spec.lift or 2,role=spec.role,colour=spec.colour,mode=spec.mode or"wall",glow=spec.glow or G.GLOW,holds=spec.holds,scope=spec.scope or"free",sparks=spec.sparks,follow=spec.follow==true,tag=G.nextTag,pieces={},floors={},born=G.frame,readAt=-1000,}if s.sparks==nil and s.role~=nil then s.sparks=G.SPARKS[s.role]end
G.nextTag=(G.nextTag%30000)+1
G.ids[s.tag]=id
G.rings[id]=s
return s
end
function G.get(id)return G.rings[id]end
function G.clear(id)
local s=G.rings[id]if s==nil then return false end
for _,o in pairs(s.pieces)do
if OF.util.owns(o)and o.oHealth==s.tag then obj_mark_for_deletion(o)end
end
G.ids[s.tag]=nil
G.rings[id]=nil
return true
end
function G.clear_all()
local X={}for id in pairs(G.rings)do X[#X+1]=id end
for _,id in ipairs(X)do G.clear(id)end
end
function G.inside(id,x,z,aa)
local s=G.rings[id]if s==nil then return false end
local dx,dz=x-s.x,z-s.z
local r=s.r-(aa or 0)if s.shape=="square"then return math.abs(dx)<=r and math.abs(dz)<=r end
return dx*dx+dz*dz<=r*r
end
function G.resting(s)if s.scope~="free"then return false end
local F=OF.foes
if F~=nil and type(F.awake_here)=="function"then return not F.awake_here()end
return not OF.groups.free_here()end
function G.spot(s,i)if s.shape=="square"then
local per=G.SEGMENTS//4
if i>=G.SEGMENTS then
local a=(i-G.SEGMENTS)*math.pi/2
local ox,oz=math.sin(a),math.cos(a)return a,s.x+ox*s.r+oz*s.r,s.z+oz*s.r-ox*s.r
end
local ae,j=i//per,i%per
local a=ae*math.pi/2
local T=G.square_reach(s)
local t=-T+(2*j+1)*T/per
local aj,ak=math.sin(a),math.cos(a)return a,s.x+aj*s.r+ak*t,s.z+ak*s.r-aj*t
end
local a=(i+0.5)*2*math.pi/G.SEGMENTS
return a,s.x+math.sin(a)*s.r,s.z+math.cos(a)*s.r
end
function G.piece_at(s,i)
local a,x,z=G.spot(s,i)return a,x,z,s.floors[i]end
function G.read_floors(s)for i=0,G.count(s)-1 do
local _,x,z=G.spot(s,i)
local f=U(x,s.follow and 20000 or s.y,z)if f~=nil and not s.follow and(f>s.y+G.CLIMB or f<s.y-G.DROP)then f=nil end
s.floors[i]=f
end
s.readAt=G.frame
end
function G.draw(s,hidden)if G.frame-s.readAt>=G.REFLOOR then G.read_floors(s)end
local model=s.mode=="edge"and G.MODEL_EDGE or G.MODEL_WALL
if s.shape=="square"then model=G.MODEL_LINE end
local case=G.case_of(s)
local k=s.r/G.MODEL_R
local kx,kz=k,k
if s.shape=="square"then
kz=G.square_width(s)
local _
_,kx=G.square_reach(s)end
local al=math.max(G.DRAW_FAR,s.r*4)
local ag=math.min(1,(G.frame-s.born+1)/24)for i=0,G.count(s)-1 do
local a,x,z,f=G.piece_at(s,i)
local o=s.pieces[i]
local corner=i>=G.SEGMENTS
local N=corner and G.MODEL_CORNER or model
if f==nil or hidden or N==nil then
if OF.util.owns(o)and o.oHealth==s.tag then obj_mark_for_deletion(o)end
s.pieces[i]=nil
else
if(o==nil or o.activeFlags==0 or o.oHealth~=s.tag)and G.BHV~=nil and spawn_non_sync_object~=nil then
local sl=OF.slots
local put=(sl~=nil and type(sl.spawn_non_sync)=="function")and sl.spawn_non_sync or spawn_non_sync_object
o=put(G.BHV,N,x,f,z,function(p)p.oBehParams2ndByte=i
p.oHealth=s.tag
end)s.pieces[i]=o
end
if o~=nil then
o.oPosX,o.oPosY,o.oPosZ=x,f+s.lift,z
o.oFaceAngleYaw=math.floor(a/math.pi*32768)&0xFFFF
o.oAnimState=case
local ah=0.82+0.18*math.sin(G.frame*0.11-i*0.55)
local h=s.mode=="edge"and 1 or(s.glow/G.MODEL_H)*ah*ag
o.oDrawingDistance=al
if obj_scale_xyz~=nil then obj_scale_xyz(o,corner and kz or kx,math.max(0.02,h),kz)end
end
end
end
if not hidden and s.sparks~=nil and G.frame%3==0 and OF.foes~=nil
and(type(s.sparks)=="function"or type(OF.foes.flame)=="function")then
local i=(G.frame*7+s.tag*13)%G.SEGMENTS
local a,x,z,f=G.piece_at(s,i)if f~=nil then
local ab=((G.frame*37)%100)/100-0.5
local ax=a+ab*2*math.pi/G.SEGMENTS
local sx,sz=x,z
if s.shape~="square"then sx,sz=s.x+math.sin(ax)*s.r,s.z+math.cos(ax)*s.r end
if type(s.sparks)=="function"then
s.sparks(sx,f+20,sz)else
OF.foes.flame(sx,f+20,sz,26,1.1,5)end
end
end
end
function G.hold(s,m)if s.mode~="wall"or type(s.holds)~="function"or m==nil or m.marioObj==nil then return false end
if s.shape=="square"then return false end
if(m.health or 0)<0x100 or not s.holds(m)then return false end
local dx,dz=m.pos.x-s.x,m.pos.z-s.z
local d=math.sqrt(dx*dx+dz*dz)
local ad=s.r-G.HOLD_IN
if d<=ad or d<1 then return false end
local ux,uz=dx/d,dz/d
m.pos.x,m.pos.z=s.x+ux*ad,s.z+uz*ad
local out=(m.vel.x or 0)*ux+(m.vel.z or 0)*uz
if out>0 then m.vel.x,m.vel.z=m.vel.x-out*ux,m.vel.z-out*uz end
if sins~=nil and(m.forwardVel or 0)>0 then
local fx,fz=sins(m.faceAngle.y),coss(m.faceAngle.y)if fx*ux+fz*uz>0.2 then m.forwardVel=0 end
end
return true
end
function G.tick()G.frame=G.frame+1
if next(G.rings)==nil then return end
local m=gMarioStates~=nil and gMarioStates[0]or nil
for _,s in pairs(G.rings)do
local O=G.resting(s)G.draw(s,O)if not O then G.hold(s,m)end
end
end
if type(hook_event)=="function"then
hook_event(HOOK_UPDATE,G.tick)if HOOK_ON_WARP~=nil then hook_event(HOOK_ON_WARP,G.clear_all)end
if HOOK_ON_LEVEL_INIT~=nil then hook_event(HOOK_ON_LEVEL_INIT,G.clear_all)end
end
function G.ready()return true end
