OF=OF or{}
OF.tablekit=OF.tablekit or{}
local G=OF.tablekit
local floor,ad,min,aB,aC,pi=math.floor,math.max,math.min,math.sin,math.cos,math.pi
function G.yaw_to(dx,dz)return floor(math.atan(dx,dz)*0x8000/pi)%0x10000 end
function G.clamp01(v)return v<0 and 0 or(v>1 and 1 or v)end
function G.ease(v)v=G.clamp01(v)return v*v*(3-2*v)end
function G.ring_radius(n,arc,least)return ad(least or 0,(arc or 135)*ad(1,n)/(2*pi))end
function G.ring_spot(c,i,n,r,from,aa)
local a
if aa~=nil and aa<2*pi-1e-6 then
local k=n>1 and(i-1)/(n-1)or 0.5
a=(from or 0)-aa/2+k*aa
else
a=(from or 0)+(i-1)*2*pi/ad(1,n)end
local ox,oz=aB(a)*r,aC(a)*r
return{x=c.x+ox,y=c.y,z=c.z+oz,yaw=G.yaw_to(-ox,-oz),a=a}end
function G.ring(ae,c,i,n,r,from,aj)
local J=ae.ring
if J==nil or J.n~=n or J.c~=c or J.r~=r or J.from~=from or J.span~=aj then
J={n=n,c=c,r=r,from=from,span=aj}ae.ring=J
end
local R=J[i]if R~=nil then return R end
R=G.ring_spot(c,i,n,r,from,aj)J[i]=R
return R
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
local function al(m)m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
return false
end
G.still=al
function G.sit_action(ao,key,name)
local T
local C=OF.cabinet
if ao and type(C)=="table"and type(C.new_action)=="function"and type(C.register)=="function"then
T=C.new_action()if T~=nil then C.register({key=key or"table",act=T,name=name or"Table"})end
else
T=at_load("allocate_mario_action",(ACT_GROUP_STATIONARY or 0)|(ACT_FLAG_STATIONARY or 0x200))end
if T~=nil then at_load("hook_mario_action",T,{every_frame=al})end
return T
end
function G.hold_on_seat(m,U,yaw,am)if m==nil or U==nil then return end
m.pos.x,m.pos.y,m.pos.z=U.x,U.y,U.z
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.y=yaw or U.yaw
if am~=nil and m.action~=am then
set_mario_action(m,am,0)elseif am==nil and m.action~=ACT_IDLE then
set_mario_action(m,ACT_IDLE,0)end
end
function G.fields(text,ag)
local f={}ag=ag or";"for part in string.gmatch(text..ag,"([^"..ag.."]*)"..ag)do f[#f+1]=part end
return f
end
function G.words(s)
local out={}for x in string.gmatch((s or"")..",","([^,]*),")do out[#out+1]=x end
return out
end
function G.same_serial(parts)
local first=parts[1]~=nil and parts[1][1]or nil
if first==nil then return false end
for k=2,#parts do
if parts[k]==nil or parts[k][1]~=first then return false end
end
return true
end
function G.read_parts(keys,cache,aq)
local g=gGlobalSyncTable
local r=cache.texts
local same=true
for k=1,#keys do
local v=g[keys[k]]if r[k]~=v then same=false end
r[k]=v
end
if same and cache.read then return cache.t end
cache.read=true
if r[1]==nil then
cache.t=nil
return nil
end
local t=aq(r)if t~=nil then cache.t=t end
return cache.t
end
local function aH(o)return o~=nil and OF.util.alive(o)end
local N={}N.__index=N
function G.props()return setmetatable({objs={},models={},seen={}},N)end
function N:put(name,model,x,y,z,scale,yaw,bhv)
local o=self.objs[name]if o~=nil and(not OF.util.owns(o)or self.models[name]~=model)then
OF.util.drop_own(o)o=nil
self.objs[name]=nil
end
if o==nil then
if model==nil then return nil end
o=OF.util.optional("spawn_non_sync_object",nil,bhv or id_bhvStaticObject,model,x,y,z,nil)
OF.util.own(o,bhv or id_bhvStaticObject)self.objs[name]=o
self.models[name]=model
if o==nil then return nil end
end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
if yaw~=nil then o.oFaceAngleYaw=yaw end
OF.util.optional("obj_scale",nil,o,scale or 1)
OF.util.optional("obj_set_gfx_pos_from_pos",nil,o)self.seen[name]=true
return o
end
function N:get(name)return self.objs[name]end
function N:sweep(ap)for name,o in pairs(self.objs)do
if ap~=true and not self.seen[name]then
OF.util.drop_own(o)self.objs[name]=nil
self.models[name]=nil
end
end
local av=self.seen
for name in pairs(av)do av[name]=nil end
end
function N:drop()for _,o in pairs(self.objs)do OF.util.drop_own(o)end
self.objs,self.models,self.seen={},{},{}end
function N:count()
local n=0
for _ in pairs(self.objs)do n=n+1 end
return n
end
local X={}X.__index=X
function G.camera(aw)return setmetatable({holder=aw,lent=false,at=nil,shakeUntil=0,shakeLong=18},X)end
function X:release()if self.lent then
self.lent=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(self.holder)end
end
if self.at~=nil then
self.at=nil
OF.util.optional("skip_camera_interpolation",nil)end
end
function X:shake(frames)
local now=OF.util.optional("get_global_timer",0)or 0
self.shakeLong=frames or 18
self.shakeUntil=now+self.shakeLong
end
local function P(v,x,y,z)if v~=nil then v.x,v.y,v.z=x,y,z end end
G.CAM_LIMIT=8000
function G.cam_ok(aI,py,aJ,aK,aL,aM,floor)
local L=G.CAM_LIMIT
for _,v in ipairs({aI,py,aJ,aK,aL,aM})do
if type(v)~="number"or v~=v or v>L or v<-L then return false end
end
if floor~=nil and py<floor+20 then return false end
return true
end
function X:hold(beat,px,py,pz,fx,fy,fz,k)
local s=gLakituState
if s==nil or s.pos==nil then return false end
local fl=nil
if type(find_floor_height)=="function"and type(px)=="number"and type(pz)=="number"and px==px and pz==pz then
local ok,h=pcall(find_floor_height,px,(type(py)=="number"and py==py)and py or 0,pz)if ok and type(h)=="number"and h>-10000 then fl=h end
end
if not G.cam_ok(px,py,pz,fx,fy,fz,fl)then
self:release()return false
end
if not self.lent and OF.util.asks(OF.util,"lend_free_cam")then
OF.util.lend_free_cam(self.holder)self.lent=true
end
local at=self.at
if at==nil or at.beat~=beat then
at={px=px,py=py,pz=pz,fx=fx,fy=fy,fz=fz,beat=beat}self.at=at
OF.util.optional("skip_camera_interpolation",nil)else
k=k or 0.12
at.px=at.px+(px-at.px)*k
at.py=at.py+(py-at.py)*k
at.pz=at.pz+(pz-at.pz)*k
at.fx=at.fx+(fx-at.fx)*k*1.5
at.fy=at.fy+(fy-at.fy)*k*1.5
at.fz=at.fz+(fz-at.fz)*k*1.5
if not G.cam_ok(at.px,at.py,at.pz,at.fx,at.fy,at.fz)then
self:release()return false
end
end
local jx,jy=0,0
local nf=OF.util.optional("get_global_timer",0)or 0
if nf<self.shakeUntil then
local left=(self.shakeUntil-nf)/self.shakeLong
jx,jy=aB(nf*2.3)*10*left,aC(nf*3.1)*7*left
end
P(s.pos,at.px+jx,at.py+jy,at.pz)P(s.curPos,at.px+jx,at.py+jy,at.pz)P(s.goalPos,at.px+jx,at.py+jy,at.pz)P(s.focus,at.fx,at.fy,at.fz)P(s.curFocus,at.fx,at.fy,at.fz)P(s.goalFocus,at.fx,at.fy,at.fz)s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
return true
end
G.CARDS="abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"G.RANKS={"2","3","4","5","6","7","8","9","10","J","Q","K","A"}G.SUITS={"Spades","Hearts","Diamonds","Clubs"}G.SUIT_RED={false,true,true,false}
function G.card(ch)if ch==nil or ch==""then return nil end
local k=string.find(G.CARDS,ch,1,true)if k==nil then return nil end
k=k-1
return k%13,floor(k/13)end
function G.card_of(aD,aE)
local k=aE*13+aD+1
return string.sub(G.CARDS,k,k)end
function G.deck(az,from)
local out={}for _=1,az or 1 do
for s=0,3 do
for r=from or 0,12 do out[#out+1]=G.card_of(r,s)end
end
end
return out
end
function G.shuffle(list,aF)for i=#list,2,-1 do
local j=aF(i)+1
list[i],list[j]=list[j],list[i]end
return list
end
function G.chars(s)
local out={}for k=1,#(s or"")do out[k]=string.sub(s,k,k)end
return out
end
G.CARD_MODEL_K=0.01
G.PIECE_MODEL_K=0.05
G.BOARD_TOP=4
G.BOARD_SQ=15
G.MEM_TILE_Y=1.2
G.FLEET_CELL=8
G.FLEET_TOP=3
G.FLEET_SHIP={["5"]=5,["4"]=4,["3a"]=3,["3b"]=3,["2"]=2}G.MEM_TILE_Y_DOWN=1.5
G.CARD_T=0.2
G.CARD_STEP=G.CARD_T+0.15
G.FAN_ROLL=364
G.PILE_REAL=6
function G.pile_height(k,count)
local ab=ad(0,(count or 0)-G.PILE_REAL)if ab<=0 then return(k-1)*G.CARD_STEP,0 end
local block=ab*G.CARD_STEP
return block+0.15+(k-ab-1)*G.CARD_STEP,block
end
function G.put_pile_of_cards(put,name,count,x,y,z,yaw,ah,O,size,ai)count=floor(count or 0)if count<=0 then return end
local s=G.CARD_MODEL_K*(size or 1.5)
local first=ad(1,count-G.PILE_REAL+1)
local _,block=G.pile_height(first,count)if block>0 and O~=nil then
local o=put(name.."blk",O,x,y,z,s,yaw)if o~=nil then OF.util.optional("obj_scale_xyz",nil,o,s,block*G.CARD_MODEL_K,s)end
end
for k=first,count do
local h=G.pile_height(k,count)
local dx,dz,ax=0,0,0
if ai~=nil then dx,dz,ax=ai(k)end
put(name..k,ah,x+dx,y+h,z+dz,s,(yaw+ax)%0x10000)end
end
G.DECKS={palace={{tex="of_tt_deck_hud_s",cols=15,w=64,h=90},{tex="of_tt_deck_hud",cols=15,w=128,h=180}},crooked={{tex="of_cr_deck_hud_s",cols=3,w=128,h=180},{tex="of_cr_deck_hud",cols=3,w=256,h=360}},memory={{tex="of_tt_mem_hud",cols=5,w=192,h=192}},quad={{tex="of_tt_qc_hud_s",cols=15,w=64,h=90},{tex="of_tt_qc_hud",cols=15,w=128,h=180}},tower={{tex="of_tt_tw_hud_s",cols=7,w=128,h=180},{tex="of_tt_tw_hud",cols=7,w=256,h=360}},rungs={{tex="of_tt_rg_hud_s",cols=15,w=64,h=90},{tex="of_tt_rg_hud",cols=15,w=128,h=180}},fuse={{tex="of_tt_sf_hud_s",cols=5,w=128,h=180},{tex="of_tt_sf_hud",cols=5,w=256,h=360}},rumpus={{tex="of_tt_ru_hud_s",cols=15,w=64,h=90},{tex="of_tt_ru_hud",cols=15,w=128,h=180}},rumpusev={{tex="of_tt_rv_hud_s",cols=10,w=96,h=135},{tex="of_tt_rv_hud",cols=10,w=192,h=270}},}G.BACK_CELL,G.BACK_CELL_T=54,55
function G.draw_deck_cell(H2,aG,ak,x,y,w,aA)
local sizes=G.DECKS[aG]if sizes==nil or ak==nil or type(djui_hud_render_texture_tile)~="function"then return nil end
local pick=sizes[#sizes]for _,row in ipairs(sizes)do
if row.w*0.8>=w then pick=row break end
end
local ay=H2.art(pick.tex)if ay==nil then return nil end
local h=w*pick.h/pick.w
local tx,ty=(ak%pick.cols)*pick.w,floor(ak/pick.cols)*pick.h
local restore=djui_hud_get_filter~=nil and djui_hud_get_filter()or nil
if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
djui_hud_set_color(255,255,255,floor(aA or 255))djui_hud_render_texture_tile(ay,x,y,w*pick.h/(pick.w*pick.w),h/pick.h,tx,ty,pick.w,pick.h)if djui_hud_set_filter~=nil and restore~=nil then djui_hud_set_filter(restore)end
return h
end
function G.play_at(row,x,y,z)if row==nil or not OF.util.asks(OF.cabinet,"play_at")then return false end
return OF.cabinet.play_at(row,x,y,z)end
function G.ready()return true
end
