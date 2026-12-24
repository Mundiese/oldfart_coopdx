OF=OF or{}
OF.panes=OF.panes or{}
local G=OF.panes
G.MAX=32
G.ROW="ofPanes"G.BUILD_PER_FRAME=8
G.MERGE_EVERY=6
G.FX_PER_FRAME=2
G.FX_QUEUE=8
G.BLAST_MOST=6
G.BLAST_REACH=300
G.POINT_PAD=16
G.COLLIDE_FROM=9000
G.DRAW_FROM=14000
G.WRITE_GAP=3
G.GEO="of_glass_wall_geo"G.SHARD_GEO="of_glass_pane_geo"G.SLAB={w=511,h=51,t=307,yLo=-25}
local S={key=nil,round=nil,rows=nil,objects={},objSer={},known=0,shown=0,fx={},frame=0,wrote=nil,wroteAt=-100,models=nil,}G.S=S
local function bit(i)return 1<<(i-1)end
local function T()if S.models==nil then
local al=OF.util.optional("smlua_model_util_get_id",nil,G.GEO)
local am=OF.util.optional("smlua_model_util_get_id",nil,G.SHARD_GEO)S.models={glass=al or E_MODEL_NONE,shard=am}end
return S.models
end
function G.rows_of(key)
local V=OF.venues
local layout=V~=nil and V.LAYOUTS~=nil and key~=nil and V.LAYOUTS[key]or nil
local rows=layout~=nil and layout.glass or nil
if type(rows)~="table"or#rows==0 then return nil end
return rows
end
local function J(g)return g[1]or 0,g[2]or 0,g[3]or 0,g[4]or 400,g[5]or 400,g[6]or 20,g[7]or 0
end
function G.local_of(g,px,py,pz)
local x,y,z,_,_,_,yaw=J(g)
local a=math.rad(yaw)
local c,s=math.cos(a),math.sin(a)
local dx,dz=px-x,pz-z
return dx*c-dz*s,py-y,dx*s+dz*c
end
function G.touches(g,aC,py,aD,pad)
local _,_,_,w,h,t=J(g)pad=pad or 0
local u,v,n=G.local_of(g,aC,py,aD)return math.abs(u)<=w/2+pad and v>=-pad and v<=h+pad and math.abs(n)<=t/2+pad
end
function G.distance(g,aE,py,aF)
local _,_,_,w,h,t=J(g)
local u,v,n=G.local_of(g,aE,py,aF)
local du=math.max(0,math.abs(u)-w/2)
local dv=math.max(0,-v,v-h)
local dn=math.max(0,math.abs(n)-t/2)return math.sqrt(du*du+dv*dv+dn*dn)end
function G.enters(g,ex,ey,ez,dx,dy,dz,ah)
local _,_,_,w,h,t=J(g)
local u0,v0,n0=G.local_of(g,ex,ey,ez)
local u1,v1,n1=G.local_of(g,ex+dx*ah,ey+dy*ah,ez+dz*ah)
local lo,hi=0,1
for _,ax in ipairs({{u0,u1,-w/2,w/2},{v0,v1,0,h},{n0,n1,-t/2,t/2}})do
local a,b,mn,mx=ax[1],ax[2],ax[3],ax[4]
local d=b-a
if math.abs(d)<1e-6 then
if a<mn or a>mx then return nil end
else
local ta,tb=(mn-a)/d,(mx-a)/d
if ta>tb then ta,tb=tb,ta end
if ta>lo then lo=ta end
if tb<hi then hi=tb end
if lo>hi then return nil end
end
end
return lo*ah
end
local function N(i)return S.rows~=nil and S.rows[i]~=nil and(S.known&bit(i))==0
end
function G.row_value(round,key,bits)return string.format("%.0f %s %08x",round or 0,tostring(key or"-"),(bits or 0)&0xffffffff)end
function G.read_row(text)if type(text)~="string"then return nil end
local r,k,b=string.match(text,"^(%-?%d+) (%S+) (%x+)$")if r==nil then return nil end
return tonumber(r),k,tonumber(b,16)end
local function O(i)return OF.util.owns(S.objects[i],S.objSer[i])end
G.pane_ours=O
local function P(i)
local o=S.objects[i]if O(i)then OF.util.optional("obj_mark_for_deletion",nil,o)end
S.objects[i],S.objSer[i]=nil,nil
end
local function ae(x,y,z,most)
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil then return false end
local dx,dy,dz=m.pos.x-x,m.pos.y-y,m.pos.z-z
return dx*dx+dy*dy+dz*dz<=most*most
end
local function ao(i)
local g=S.rows~=nil and S.rows[i]or nil
if g==nil then return end
local x,y,z,w,h,t=J(g)
local aI=OF.terrain
local made=0
if ae(x,y,z,6000)and OF.util.asks(aI,"shatter_glass")then
local ap=T().shard
for _,at in ipairs({0.75,0.35})do
local ok,n=pcall(aI.shatter_glass,x,y+h*at,z,w,t+40,ap)made=made+(ok and tonumber(n)or 0)end
end
if made==0 and ae(x,y,z,3000)and SOUND_GENERAL_WALL_EXPLOSION~=nil then
local m=gMarioStates[0]if m.marioObj~=nil and m.marioObj.header~=nil then
OF.util.optional("play_sound",nil,SOUND_GENERAL_WALL_EXPLOSION,m.marioObj.header.gfx.cameraToObject)end
end
end
local function R(bits,aq)if S.rows==nil then return end
for i=1,math.min(#S.rows,G.MAX)do
local b=bit(i)if(bits&b)~=0 and(S.shown&b)==0 then
S.shown=S.shown|b
P(i)if not aq then
if#S.fx>=G.FX_QUEUE then table.remove(S.fx,1)end
S.fx[#S.fx+1]=i
end
end
end
end
function G.break_pane(i)if not N(i)then return false end
S.known=S.known|bit(i)R(bit(i),false)return true
end
function G.shot(aA,aG,aH,dx,dy,dz,ay)if S.rows==nil or type(aA)~="number"or type(ay)~="number"then return false end
local best,X=nil,nil
for i=1,math.min(#S.rows,G.MAX)do
if N(i)then
local at=G.enters(S.rows[i],aA,aG,aH,dx,dy,dz,ay)if at~=nil and(X==nil or at<X)then best,X=i,at end
end
end
if best==nil then return false end
return G.break_pane(best)end
function G.impact(x,y,z,kind,aa)if S.rows==nil or type(x)~="number"then return false end
local blast=kind=="splash"or(type(aa)=="number"and aa>0)
local av=blast and math.max(150,(tonumber(aa)or G.BLAST_REACH)*0.5)or nil
local U=0
for i=1,math.min(#S.rows,G.MAX)do
if N(i)then
local aj
if blast then
aj=G.distance(S.rows[i],x,y,z)<=av
else
aj=G.touches(S.rows[i],x,y,z,G.POINT_PAD)end
if aj and G.break_pane(i)then
U=U+1
if U>=G.BLAST_MOST or not blast then break end
end
end
end
return U>0
end
G.MELEE_LIFTS={60,140,220}G.MELEE_PAD=60
G.FIST_REACH=160
function G.melee(x,y,z,yaw,aw)if S.rows==nil or type(x)~="number"or type(yaw)~="number"then return false end
local a=yaw*math.pi/32768
local aB=(aw or G.FIST_REACH)+G.MELEE_PAD
for _,az in ipairs(G.MELEE_LIFTS)do
if G.shot(x,y+az,z,math.sin(a),0,math.cos(a),aB)then return true end
end
return false
end
G.FIST_ACTS={}for _,name in ipairs({"ACT_PUNCHING","ACT_MOVE_PUNCHING","ACT_JUMP_KICK","ACT_DIVE"})do
if _G[name]~=nil then G.FIST_ACTS[_G[name]]=true end
end
local function ad()
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil then return end
local ak=m.action
if ak~=S.lastAct and G.FIST_ACTS[ak]and m.faceAngle~=nil then
G.melee(m.pos.x,m.pos.y,m.pos.z,m.faceAngle.y,G.FIST_REACH)end
S.lastAct=ak
end
local function ab(i)
local g=S.rows[i]
local x,y,z,w,h,t,yaw=J(g)
local sx,sy,sz=w/G.SLAB.w,h/G.SLAB.h,t/G.SLAB.t
local ai=math.floor((yaw%360)*65536/360+0.5)&0xffff
local o=OF.slots.spawn_non_sync(id_bhvStaticCheckeredPlatform,T().glass,x,y-G.SLAB.yLo*sy,z,function(ag)ag.oCollisionDistance=G.COLLIDE_FROM
ag.oDrawingDistance=G.DRAW_FROM
ag.oFaceAngleYaw,ag.oMoveAngleYaw=ai,ai
OF.util.optional("obj_scale_xyz",nil,ag,sx,sy,sz)end,true)if OF.util.asks(OF.slots,"keep_through_round")then OF.slots.keep_through_round(o)end
S.objects[i]=o
S.objSer[i]=OF.util.ser~=nil and OF.util.ser(o)or nil
return o~=nil
end
G.stand_up=ab
function G.teardown()for i in pairs(S.objects)do P(i)end
S.objects,S.objSer,S.fx={},{},{}S.key,S.round,S.rows=nil,nil,nil
S.known,S.shown=0,0
end
function G.forget()S.objects,S.objSer,S.fx={},{},{}S.key,S.round,S.rows=nil,nil,nil
S.known,S.shown=0,0
end
function G.merged(round,key)
local bits=0
for _,entry in ipairs(OF.util.connected_players())do
local row=gPlayerSyncTable[entry.localIndex]
local r,k,b=G.read_row(row~=nil and row[G.ROW]or nil)if r~=nil and r==round and k==key then bits=bits|b end
end
return bits
end
function G.frame(want)S.frame=S.frame+1
local rows=want~=nil and G.rows_of(want)or nil
if rows==nil then
if S.rows~=nil then G.teardown()end
return
end
local round=math.floor((tonumber(OF.packet_round())or 0)+0.5)if S.key~=want or S.round~=round or S.rows~=rows then
G.teardown()S.key,S.round,S.rows=want,round,rows
S.known=G.merged(round,want)R(S.known,true)elseif S.frame%G.MERGE_EVERY==0 then
local all=S.known|G.merged(round,want)if all~=S.known then
S.known=all
R(all,false)end
end
ad()
local built=0
for i=1,math.min(#rows,G.MAX)do
if built>=G.BUILD_PER_FRAME then break end
if N(i)and not O(i)then
ab(i)built=built+1
end
end
for _=1,G.FX_PER_FRAME do
local i=table.remove(S.fx,1)if i==nil then break end
ao(i)end
if S.known~=0 then
local value=G.row_value(round,want,S.known)if value~=S.wrote and S.frame-S.wroteAt>=G.WRITE_GAP then
S.wrote,S.wroteAt=value,S.frame
OF.util.publish_row(0,G.ROW,value)end
end
end
