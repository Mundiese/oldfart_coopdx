OF=OF or{}
OF.forge=OF.forge or{}
local forge=OF.forge
forge.open=false
forge.held=nil
forge.heldKey=nil
forge.distance=300
forge.height=80
forge.sideways=0
forge.size=4
local aO=90
local aA=1400
local zI=40
local co=4096
local aC=700
local ay=OBJECT_POOL_CAPACITY or 1200
forge.WALK_LIMIT=ay
local cp={0.3,0.5,0.75,1.0,1.5,2.0,3.0}
local gE={"Tiny","Small","A bit small","Normal","A bit big",
"Huge","Enormous"}
local J=4
local dT=256
local m2=3+1+5+1+1
local bJ=math.floor((dT+1)/(m2+1))
forge.placed={}
local aP=0
local bu=nil
local aD=64
local O={}
local av=false
local function dU(wp)
if av then return end
table.insert(O,{kind="place",batch=wp})
while#O>aD do table.remove(O,1)end
end
local function bW(tk)
table.insert(O,{kind="delete",recipe=tk})
while#O>aD do table.remove(O,1)end
end
local function ah()
if OF.util.asks(OF.spawner,"begin_press")then
OF.spawner.begin_press()
end
aP=aP+1
bu=aP
dU(bu)
return bu
end
local function aw()
bu=nil
if OF.util.asks(OF.spawner,"end_press")then
OF.spawner.end_press()
end
end
local function aU()
if bu~=nil then return bu end
aP=aP+1
dU(aP)
return aP
end
local function eQ(wq)
for _,entry in ipairs(forge.placed)do
if entry.batch==wq and entry.object~=nil
and entry.object.activeFlags~=0 then
return true
end
end
return false
end
local function aN()
O={}
end
forge.forget_history=aN
local aV=8
local R={}
local function aa()
R={}
end
do
forge.BOOKS_MOST=8
forge.BOOK_EVERY=10
forge.BOOK_MATCH=4
forge.books={}
forge.book={key=nil,at=0,pending=nil,waitFrom=0}
local function cU()
local k=type(forge.keep_here)=="function"and forge.keep_here()or nil
if k~=nil then return k end
local zJ=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if zJ==nil then return nil end
return tostring(zJ.currLevelNum).."a"..tostring(zJ.currAreaIndex)
end
forge.book_key_now=cU
local kK=setmetatable({},{__mode="k"})
local cV,dl,bw,gj={},{},{},{}
local function hR(e)
local o=e.object
if o==nil or o.activeFlags==0 then return nil end
local r=kK[e]
if r~=nil and r.key==e.key and r.x==o.oPosX and r.y==o.oPosY and r.z==o.oPosZ then return r end
r={key=e.key,x=o.oPosX,y=o.oPosY,z=o.oPosZ}
kK[e]=r
return r
end
local function iu(b,r)
local n=(dl[b]or 0)+1
dl[b]=n
local fB=bw[b]
if fB~=nil then
fB[n]=r
return
end
local old=cV[b]
if old~=nil and old[n]==r then return end
fB={}
for k=1,n-1 do fB[k]=old[k]end
fB[n]=r
bw[b]=fB
end
function forge.book_rows()
if#O==0 and#R==0 then return 0 end
for b in pairs(dl)do dl[b]=nil end
for b in pairs(bw)do bw[b]=nil end
for id in pairs(gj)do gj[id]=nil end
local o7=gj
for _,e in ipairs(forge.placed)do
local r=e.batch~=nil and hR(e)or nil
if r~=nil then iu(e.batch,r)end
local o=e.object
local id=o~=nil and o.activeFlags~=0 and math.floor(tonumber(o.oSyncID)or 0)or 0
if id~=0 then o7[id]=hR(e)end
end
for b,list in pairs(cV)do
if dl[b]==nil then cV[b]=nil
elseif bw[b]==nil and#list~=dl[b]then bw[b]={table.unpack(list,1,dl[b])}end
end
for b,list in pairs(bw)do cV[b]=list end
local n=0
for _,list in ipairs({O,R})do
for _,h in ipairs(list)do
if h.batch~=nil and dl[h.batch]~=nil then h.rows=cV[h.batch];n=n+1 end
if h.id~=nil and o7[h.id]~=nil then h.row=o7[h.id]end
end
end
forge.book.key=cU()
return n
end
function forge.book_put_away()
local key=forge.book.key
forge.book.key=nil
if key==nil or(#O==0 and#R==0)then return false end
local lL,lM={},{}
for _,h in ipairs(O)do if h.kind~="melt"then lL[#lL+1]=h end end
for _,h in ipairs(R)do if h.kind~="melt"then lM[#lM+1]=h end end
forge.books[key]={history=lL,undone=lM,at=get_global_timer~=nil and get_global_timer()or 0}
local count,iX,iY=0,nil,nil
for k,b in pairs(forge.books)do
count=count+1
if iX==nil or b.at<iX then iX,iY=b.at,k end
end
if count>forge.BOOKS_MOST and iY~=nil then forge.books[iY]=nil end
return true
end
local function hS(r,o)
local d=forge.BOOK_MATCH
return math.abs(o.oPosX-r.x)<=d and math.abs(o.oPosY-r.y)<=d and math.abs(o.oPosZ-r.z)<=d
end
function forge.book_take_out(key)
local b=key~=nil and forge.books[key]or nil
if b==nil then return nil end
forge.books[key]=nil
local kL={}
local function wr(rows,wt)
local got=0
for _,r in ipairs(rows or{})do
for _,e in ipairs(forge.placed)do
local o=e.object
if not kL[e]and e.key==r.key and o~=nil and o.activeFlags~=0 and hS(r,o)then
kL[e],e.batch=true,wt
got=got+1
break
end
end
end
return got
end
local function find(r)
if r==nil then return nil end
for _,e in ipairs(forge.placed)do
local o=e.object
if e.key==r.key and o~=nil and o.activeFlags~=0 and hS(r,o)then return o end
end
return nil
end
local function bring(list,out,cap)
for _,h in ipairs(list)do
local iZ=true
if h.batch~=nil then
local kx=h.kind=="place"or h.kind=="swap"or h.kind=="delete"
if kx then
aP=aP+1
if wr(h.rows,aP)>0 then h.batch=aP else iZ=false end
end
end
if h.id~=nil then
local o=find(h.row)
local id=o~=nil and math.floor(tonumber(o.oSyncID)or 0)or 0
if id~=0 then h.id=id else iZ=false end
end
if iZ then out[#out+1]=h end
end
while#out>cap do table.remove(out,1)end
return out
end
local tl,zK=O,R
O=bring(b.history,{},aD)
for _,h in ipairs(tl)do O[#O+1]=h end
while#O>aD do table.remove(O,1)end
if#zK==0 and#tl==0 then R=bring(b.undone,{},aV)end
forge.book.key=key
return#O
end
function forge.history_count()return#O end
forge.BOOK_WAIT,forge.BOOK_WAIT_MOST=20,300
hook_event(HOOK_UPDATE,function()
local B=forge.book
local now=get_global_timer~=nil and get_global_timer()or 0
if B.pending~=nil then
local here=cU()
if here~=B.pending then
B.pending,B.waitFrom=here,now
return
end
local m3=now-B.waitFrom
local rQ=type(forge.keep_settled)=="function"and forge.keep_settled()
if m3>=forge.BOOK_WAIT and(rQ or m3>=forge.BOOK_WAIT_MOST)then
B.pending=nil
forge.book_take_out(here)
B.key=here
end
return
end
if now-B.at>=forge.BOOK_EVERY then
B.at=now
forge.book_rows()
end
end,{group="FREE",lend="of_forge.lua"})
end
function forge.remember_taken(object,key,size,look)
if object==nil or key==nil or forge.mover_row==nil then return false end
bW({forge.mover_row({
key=key,
x=object.oPosX,y=object.oPosY,z=object.oPosZ,
yaw=object.oFaceAngleYaw or 0,
pitch=object.oFaceAnglePitch or 0,
size=size or J,
look=look,
},object)})
aa()
return true
end
function forge.undone_count()
return#R
end
function forge.restorable_count()
if#O==0 then return 0 end
local top=O[#O]
if top.kind=="delete"or top.kind=="melt"then return#top.recipe end
if top.batch~=nil then
for _,entry in ipairs(forge.placed)do
if entry.batch==top.batch and entry.object~=nil and entry.object.activeFlags~=0 then
return 0
end
end
end
local live={}
for _,entry in ipairs(forge.placed)do
if entry.batch~=nil and entry.object~=nil and entry.object.activeFlags~=0 then
live[entry.batch]=true
end
end
for index=#O,1,-1 do
local entry=O[index]
if entry.kind=="delete"or entry.kind=="melt"then return#entry.recipe end
if entry.batch~=nil and live[entry.batch]then return 0 end
end
return 0
end
function forge.turned_yaw(yaw,m4,scale)
return(yaw or 0)+co*m4*(scale or 1)
end
local function d7(m)
return m.faceAngle.y
end
local function ax(m,aI,thing)
local bK=d7(m)
local i_=forge.mouseAim
if i_~=nil and m==gMarioStates[0]then
aI=aI or 0
local lift=forge.build_live()and 0 or(forge.aimLift or 0)
if OF.util.lean_frame(0)~=nil or OF.util.on_planet()then
local dx,dy,dz=OF.util.lean_vec(0,coss(bK)*aI,lift,-sins(bK)*aI)
return i_.x+dx,i_.y+dy,i_.z+dz
end
return i_.x+coss(bK)*aI,i_.y+lift,i_.z-sins(bK)*aI
end
aI=aI or 0
local distance=forge.distance+(thing and 0 or forge.pad_block_reach())
if OF.util.lean_frame(m.playerIndex or 0)~=nil or OF.util.on_planet()then
local dx,dy,dz=OF.util.lean_vec(m.playerIndex or 0,
sins(bK)*distance+coss(bK)*aI,forge.height,
coss(bK)*distance-sins(bK)*aI)
return m.pos.x+dx,m.pos.y+dy,m.pos.z+dz
end
return m.pos.x+sins(bK)*distance+coss(bK)*aI,
m.pos.y+forge.height,
m.pos.z+coss(bK)*distance-sins(bK)*aI
end
forge.BLOCK_PAD_REACH=200
function forge.pad_block_reach()
if forge.held~=nil or not forge.build_live()or forge.mouse_driving()then return 0 end
return forge.BLOCK_PAD_REACH
end
forge.GROUND_ABOVE=150
forge.GROUND_BELOW=100
local aG=-10000
forge.GROUND_DEEP=400
forge.floorFrame=nil
do
local function cW(x,y,z)
local f=forge.floorFrame
local tm=OF.gravplayer
if f==nil or f==0 or tm==nil or type(tm.ground_under)~="function"then
return find_floor_height(x,y,z)
end
local G4,G5,G6=OF.gravaxes.to_world(f,x,y,z)
local G7,_,_,_,h=tm.ground_under(f,G4,G5,G6,0,12000)
if G7==nil then return aG-1 end
return h
end
forge.floor_height=cW
function forge.ground_floor(x,y,z)
local floor=tonumber(cW(x,y+forge.GROUND_BELOW,z))
if floor~=nil and floor>aG and y-floor>=-forge.GROUND_BELOW then return floor end
for up=forge.GROUND_BELOW+100,forge.GROUND_DEEP,100 do
local over=tonumber(cW(x,y+up,z))
if over~=nil and over>aG and over>y-forge.GROUND_BELOW then
return over
end
end
if floor==nil or floor<=aG then return nil end
return floor
end
end
function forge.foot_y(entry,x,y,z)
local tn=(tonumber(entry.foot)or 0)*(cp[forge.size]or 1.0)
local floor=forge.ground_floor(x,y,z)
if floor==nil then return y end
local stand=floor+tn
if(y<stand and stand-y<=forge.GROUND_DEEP+tn)or(y>=stand and y-stand<=forge.GROUND_ABOVE)then
return stand
end
return y
end
function forge.snap_xyz(key,x,y,z)
if key==nil or x==nil then return x,y,z end
local entry=OF.util.asks(OF.spawner,"find")and OF.spawner.find(key)or nil
local c=entry~=nil and tonumber(entry.snap)or nil
if c==nil or c<=0 then return x,y,z end
local kM=forge.mouseAim
if kM~=nil and kM.cx~=nil and kM.ny==0 and forge.mouse_driving()and c==((OF.spawner or{}).BUILD_CELL or 200)then
return kM.cx,kM.cy,kM.cz
end
local qk=OF.util.lean_frame(0)
if qk~=nil then
local M=OF.gravaxes
local wu,tp,ww=M.to_local(qk,x,y,z)
wu=math.floor(wu/c+0.5)*c
ww=math.floor(ww/c+0.5)*c
local Cy=math.floor(tp/c+0.5)*c
forge.floorFrame=qk
local ok,rR=pcall(forge.floor_height,wu,tp+8,ww)
forge.floorFrame=nil
rR=ok and tonumber(rR)or nil
local rS=rR~=nil and rR>aG and math.abs(rR-tp)<3
if not rS or math.abs(rR-Cy)<3 then tp=Cy end
return M.to_world(qk,wu,tp,ww)
end
x=math.floor(x/c+0.5)*c
z=math.floor(z/c+0.5)*c
local Cz=math.floor(y/c+0.5)*c
local wy=OF.util.binding("find_floor_height")~=nil and tonumber(find_floor_height(x,y+8,z))or nil
local rT=wy~=nil and wy>aG and math.abs(wy-y)<3
if not rT or math.abs(wy-Cz)<3 then y=Cz end
return x,y,z
end
forge.PREVIEW_FIT_AS=forge.PREVIEW_FIT_AS or{}
function forge.fit_of(key)
local F=forge.PREVIEW_FIT
if F==nil or key==nil then return nil end
if F[key]~=nil then return F[key]end
local as=forge.PREVIEW_FIT_AS[key]
local base=as~=nil and F[as[1]]or nil
if base==nil then return nil end
local k=as[2]or 1
return{base[1]*k,base[2]*k,base[3]*k,base[4]*k,base[5]*k,base[6]*k}
end
forge.FOOT_AT=forge.FOOT_AT or{fmyoshi=0}
function forge.bounds_now(model,part)
if model==nil then return nil end
local b=forge.boundsOf~=nil and forge.boundsOf[model]or nil
if b~=nil then return b or nil end
local G=forge.ghost
local o=nil
if part~=nil and G~=nil and G.mine~=nil then
for p,which in pairs(G.mine)do
if which==part and p.activeFlags~=0 then o=p end
end
elseif G~=nil and G.obj~=nil and G.model==model and G.obj.activeFlags~=0 then
o=G.obj
elseif forge.held~=nil and forge.held.activeFlags~=0 and type(obj_has_model_extended)=="function"then
local A=forge.heldWears
if A==nil or A.o~=forge.held or A.model~=model then
A={o=forge.held,model=model,yes=obj_has_model_extended(forge.held,model)~=0}
forge.heldWears=A
end
if A.yes then o=forge.held end
end
return o~=nil and forge.model_bounds(o,model,true)or nil
end
function forge.foot_geometry(key,entry)
local S=OF.spawner
local model,second,params=entry.model,nil,nil
if OF.util.asks(S,"look_of")then model,second,params=S.look_of(entry,nil)end
if model==nil or second~=nil or params~=nil then return nil end
local look
model,look=forge.preview_model(key,model)
local b=forge.bounds_now(model)
if type(b)=="table"and b.bones and entry.ground then return 0,0 end
if type(b)~="table"or b.bones or b.low==nil then return nil end
local low=(look~=nil and tonumber(look.y)or 0)+b.low*forge.ghost_scale(key,entry,look,1.0)
for _,part in ipairs(look~=nil and look.parts or{})do
if(part.pitch or 0)~=0 or(part.roll or 0)~=0 then return nil end
local tq=part.model
if type(tq)=="function"then
local ok,got=pcall(tq)
tq=ok and got or nil
end
local wA=type(tq)=="number"and forge.bounds_now(tq,part)or nil
if type(wA)~="table"or wA.bones or wA.low==nil then return nil end
low=math.min(low,(tonumber(part.y)or 0)+wA.low*(part.scale or 1))
end
local lift=S~=nil and S.GRAPH_LIFT~=nil and entry.bhv~=nil and S.GRAPH_LIFT[entry.bhv]or 0
return-low,-lift
end
function forge.auto_foot(entry)
if entry==nil then return nil end
if forge.FOOT_AT[entry.key]~=nil then return forge.FOOT_AT[entry.key]end
if OF.util.asks(OF.spawner,"drops_to_floor")and OF.spawner.drops_to_floor(entry)then return 0 end
if forge.PREVIEW_RADIUS~=nil and forge.PREVIEW_RADIUS[entry.key]~=nil then return nil end
local tr,fixed=forge.foot_geometry(entry.key,entry)
if tr~=nil then return tr,fixed end
local look=forge.PREVIEW_LOOK~=nil and forge.PREVIEW_LOOK[entry.key]or nil
local fit=forge.fit_of(entry.key)
if fit~=nil and fit[2]~=nil and fit[3]~=nil then
local k=(look~=nil and look.scale~=nil)and 1.0 or forge.ghost_scale(entry.key,entry,nil,1.0)
return(fit[3]-fit[2])*k
end
local b=entry.model~=nil and forge.boundsOf~=nil and forge.boundsOf[entry.model]or nil
if b==nil then b=forge.bounds_now(entry.model)end
if type(b)=="table"and b.low~=nil then
return-b.low*forge.ghost_scale(entry.key,entry,nil,1.0)
end
return nil
end
function forge.ground_along(x,y,z,m)
local i=(m~=nil and m.playerIndex)or 0
local ts=OF.util.lean_frame(i)
if ts~=nil and OF.util.asks(OF.gravplayer,"ground_under")then
local CA,G8,G9=OF.gravplayer.ground_under(ts,x,y,z,80,12000)
if CA==nil then return nil end
local Ha,Hb,Hc=OF.gravaxes.to_world(ts,0,1,0)
return CA,G8,G9,Ha,Hb,Hc
end
if OF.util.on_planet()and OF.util.asks(OF.gravplanet,"ground_point")then
local Hd,He,Hf,_,Hg,Hh,Hi=OF.gravplanet.ground_point(x,y,z)
return Hd,He,Hf,Hg,Hh,Hi
end
return nil
end
function forge.grounded_xyz(key,x,y,z,m)
local m5=(m~=nil and OF.util.lean_frame(m.playerIndex or 0))or nil
if m5==nil and x~=nil and y~=nil and OF.util.on_planet()then
local CB,Hj,Hk,Hl,Hm,Hn=forge.ground_along(x,y,z,m)
if CB==nil then return x,y,z end
local entry=OF.util.asks(OF.spawner,"find")and OF.spawner.find(key)or nil
local lN=0
if entry~=nil and not forge.is_block_key(key)then lN=tonumber((forge.auto_foot(entry)))or 0 end
return CB+Hl*lN,Hj+Hm*lN,Hk+Hn*lN
end
if m5==nil or x==nil or y==nil then return x,forge.grounded_y(key,x,y,z),z end
local M=OF.gravaxes
local CC,CD,CE=M.to_local(m5,x,y,z)
forge.floorFrame=m5
local ok,CF=pcall(forge.grounded_y,key,CC,CD,CE)
forge.floorFrame=nil
if not ok then error(CF,0)end
return M.to_world(m5,CC,CF or CD,CE)
end
function forge.grounded_y(key,x,y,z)
if key==nil or y==nil then return y end
local entry=OF.util.asks(OF.spawner,"find")and OF.spawner.find(key)or nil
if entry==nil then return y end
if entry.foot~=nil and OF.util.binding("find_floor_height")~=nil then
return forge.foot_y(entry,x,y,z)
end
local auto,fixed=nil,nil
if not forge.is_block_key(key)then auto,fixed=forge.auto_foot(entry)end
if auto~=nil and OF.util.binding("find_floor_height")~=nil then
local floor=forge.ground_floor(x,y,z)
if floor~=nil then
local k=(OF.util.asks(OF.spawner,"keeps_size")and not OF.spawner.keeps_size(key))and 1.0
or(cp[forge.size]or 1.0)
local stand=floor+auto*k+(fixed or 0)
local above=y-floor
if above<=forge.GROUND_ABOVE and above>=-forge.GROUND_DEEP then return stand end
end
return y
end
if not entry.ground then return y end
if OF.util.binding("find_floor_height")==nil then return y end
local floor=forge.ground_floor(x,y,z)
if floor==nil then return y end
local above=y-floor
if above>forge.GROUND_ABOVE or above<-forge.GROUND_DEEP then return y end
return floor
end
local function aH(object)
if object==nil then return false end
if object.oSyncID==nil then return true end
return sync_object_is_owned_locally(object.oSyncID)==true
end
function forge.size_count()
return#cp
end
function forge.size_name(step)
return gE[step or forge.size]or gE[J]
end
forge.BLOCK_CELLS_MOST=4
local function ai(object)
local bhv=OF.spawner~=nil and OF.spawner.BLOCK or nil
if object==nil or bhv==nil or type(obj_has_behavior_id)~="function"then return false end
return obj_has_behavior_id(object,bhv)~=0
end
forge.is_block_object=ai
local function a3(key)
return key~=nil and OF.spawner~=nil and type(OF.spawner.build_find)=="function"
and OF.spawner.build_find(key)~=nil
end
forge.is_block_key=a3
function forge.block_cells(step)
step=step or forge.size
if step==nil or step<=J then return 1 end
local n=math.floor((cp[step]or 1)+0.5)
return math.max(1,math.min(forge.BLOCK_CELLS_MOST,n))
end
function forge.block_extra(key,step)
local n=forge.block_cells(step)
if n<=1 or not a3(key)then return nil end
local entry=OF.spawner.build_find(key)
local _,slug=OF.spawner.block_parts(entry)
if entry==nil or entry.span~=nil or slug==OF.spawner.WATER_MATERIAL then return nil end
return{w=n,h=n,d=n}
end
local function aK(object,step)
if object==nil or object.activeFlags==0 then return false end
if ai(object)then return false end
if OF.util.binding("obj_scale")==nil then return false end
local tt=OF.util.asks(OF.spawner,"native_scale")
and OF.spawner.native_scale(object)or 1.0
obj_scale(object,(cp[step]or 1.0)*tt)
return true
end
local function dm(object)
for _,entry in ipairs(forge.placed)do
if entry.object==object then return entry end
end
return nil
end
local function cL()
local list={}
for _,entry in ipairs(forge.placed)do
local object=entry.object
if object~=nil and object.activeFlags~=0
and(entry.size or J)~=J
and object.oSyncID~=nil then
table.insert(list,entry)
end
end
return list
end
local d8=nil
forge.HACK_AT=100000
function forge.row_of_at(list,at)
if type(at)=="number"and at>=forge.HACK_AT then return{bhv=at-forge.HACK_AT}end
return list[at]
end
local function bX(key)
if d8==nil then
d8={}
for i,entry in ipairs((OF.spawner or{}).LIST or{})do
if string.sub(entry.key,1,3)~="hk_"then d8[entry.key]=i end
end
end
local at=d8[key]
if at~=nil or type(key)~="string"or string.sub(key,1,3)~="hk_"then return at end
local bhv=tonumber(string.match(key,"^hk_(%d+)_"))
return bhv~=nil and forge.HACK_AT+bhv or nil
end
local function aW(bhv)
local found={}
if bhv==nil then return found end
if OF.util.binding("obj_get_first_with_behavior_id")==nil then return found end
local object=obj_get_first_with_behavior_id(bhv)
local guard=0
while object~=nil and guard<ay do
if object.oSyncID~=nil then found[object.oSyncID]=object end
object=obj_get_next_with_same_behavior_id(object)
guard=guard+1
end
return found
end
function forge.publish_sizes()
local rows={}
for _,entry in ipairs(cL())do
local at=bX(entry.key)
if at~=nil then
table.insert(rows,at..":"..tostring(entry.object.oSyncID)
..":"..tostring(entry.size))
end
end
local tu,used=OF.util.pack_rows(rows)
return OF.util.publish_row(0,"ofForgeSize",tu),#rows-used
end
do
forge.sizeWalks=0
local gk={}
local eX={}
local function m6(tv,i0)
local held=eX[tv]
if held~=nil and held.text==i0 then return held.rows end
local rows={}
for wB in string.gmatch(i0,"[^;]+")do
local at,id,step=string.match(wB,"^(%d+):(%d+):(%d+)$")
if at~=nil then rows[#rows+1]={tonumber(at),tonumber(id),tonumber(step)}end
end
eX[tv]={text=i0,rows=rows}
return rows
end
function forge.forget_sized()gk,eX={},{}end
function forge.apply_published()
local index={}
local function lO(bhv)
if index[bhv]==nil then
index[bhv]=aW(bhv)
forge.sizeWalks=forge.sizeWalks+1
end
return index[bhv]
end
local function eY(bhv,id)
local o=gk[id]
if o~=nil and o.activeFlags~=0 and o.oSyncID==id
and(type(obj_has_behavior_id)~="function"or obj_has_behavior_id(o,bhv)~=0)then
return o
end
o=lO(bhv)[id]
gk[id]=o
return o
end
local lP={}
local list=(OF.spawner or{}).LIST or{}
for i=0,MAX_PLAYERS-1 do
local row=gPlayerSyncTable[i]
local i1=row~=nil and row.ofForgeSize or nil
if type(i1)=="string"and i1~=""and forge.seat_rows_here(i)then
for _,r in ipairs(m6(i,i1))do
local spawn=list[r[1]]
if spawn~=nil then
aK(eY(spawn.bhv,r[2]),r[3])
lP[r[2]]=spawn.bhv
end
end
end
end
local mine=nil
for id,bhv in pairs(forge.sizeShown or{})do
if lP[id]==nil then
local o=eY(bhv,id)
if o~=nil and o.activeFlags~=0 then
if mine==nil then
mine={}
for _,e in ipairs(forge.placed)do if e.object~=nil then mine[e.object]=true end end
end
if not mine[o]then aK(o,J)end
end
end
end
forge.sizeShown=lP
end
end
local hT="ofForgeReach"
local function iv(spawn)
if spawn==nil or spawn.reach==nil or spawn.bhv==nil then return end
if OF.util.binding("obj_get_first_with_behavior_id")==nil then return end
local rU=COOP_OBJ_FLAG_NETWORK or 0x1
local object=obj_get_first_with_behavior_id(spawn.bhv)
local guard=0
while object~=nil and guard<ay do
if OF.util.has_flag(object.coopFlags or 0,rU)
and(object.oCollisionDistance or 0)<spawn.reach then
object.oCollisionDistance=spawn.reach
end
object=obj_get_next_with_same_behavior_id(object)
guard=guard+1
end
end
function forge.publish_reach()
local seen,list={},{}
for _,entry in ipairs(forge.placed)do
local object=entry.object
if object~=nil and object.activeFlags~=0 then
local at=bX(entry.key)
local spawn=at~=nil
and((OF.spawner or{}).LIST or{})[at]or nil
if spawn~=nil and spawn.reach~=nil and not seen[at]then
seen[at]=true
table.insert(list,tostring(at))
end
end
end
return OF.util.publish_row(0,hT,
OF.util.pack_rows(list,","))
end
function forge.apply_reach()
local done={}
for i=0,MAX_PLAYERS-1 do
local row=gPlayerSyncTable[i]
local i2=row~=nil and row[hT]or nil
if type(i2)=="string"and i2~=""then
for at in string.gmatch(i2,"%d+")do
local index=tonumber(at)
if index~=nil and not done[index]then
done[index]=true
iv(((OF.spawner or{}).LIST or{})[index])
end
end
end
end
end
function forge.sizeless_in_hand()
local key=forge.heldKey or forge.in_hand()
if key==nil then return nil end
if not OF.util.asks(OF.spawner,"keeps_size")then return nil end
if OF.spawner.keeps_size(key)then return nil end
return key
end
function forge.set_size(step)
step=OF.util.clamp(math.floor(tonumber(step)or J),1,#cp)
if forge.held~=nil and ai(forge.held)then
forge.size=step
forge.heldKeep=nil
local n=forge.block_cells(step)
OF.notify.show("A block grows by whole cells - @ when it is put down","info",3,
string.format("%.0f x %.0f x %.0f",n,n,n))
return true
end
local zL=forge.sizeless_in_hand()
if zL~=nil and step~=J then
forge.size=step
return false,"That one sets its own size every frame - the slider cannot hold it."
end
if forge.foreign_held()then
forge.size=step
return false,
"That one is the level's - its size cannot be sent to the lobby."
end
local entry=dm(forge.held)
if entry~=nil then
local was=entry.size or J
if step~=J and was==J
and#cL()>=bJ then
return false,"That is as many resized objects as the lobby can be told about."
end
entry.size=step
aK(entry.object,step)
end
forge.size=step
if entry~=nil then forge.publish_sizes()end
return true
end
local a2=false
forge.holdGrace=0
forge.HOLD_GRACE=90
local function bY()
if OF.groups.shares_room()then
return true
end
if OF.groups~=nil then
return not OF.groups.free_here()
end
return false
end
forge.room_is_held=bY
function forge.mode_live()
return forge.open==true
end
function forge.mode_suspend()
if not forge.open then return false end
forge.open=false
forge.drop()
return true
end
function forge.mode_resume()
if forge.open then return true end
if not OF.perms.can("spawn_object")then return false end
if OF.mappacks.feature_says("a.forge")~=nil then return false end
if bY()then return false end
forge.open=true
return true
end
hook_event(HOOK_UPDATE,function()
if not forge.open and not a2 then return end
local held=bY()
if held and forge.open then
a2=true
forge.holdGrace=0
forge.open=false
forge.drop()
OF.util.leave_mode("forge")
elseif not held and a2 then
forge.holdGrace=forge.holdGrace+1
if not OF.perms.can("spawn_object")and forge.holdGrace<forge.HOLD_GRACE then return end
forge.holdGrace=0
a2=false
if OF.perms.can("spawn_object")then
local ok=OF.util.enter_mode("forge")
if ok then
forge.open=true
OF.notify.show("Forge back on","good",4)
end
end
elseif forge.open then
if OF.perms.can("spawn_object")then
forge.rankGrace=0
else
forge.rankGrace=(forge.rankGrace or 0)+1
if forge.rankGrace>=forge.HOLD_GRACE then
forge.rankGrace=0
forge.toggle()
OF.notify.show("Forge closed - your rank no longer reaches it","warn",4)
end
end
end
end)
function forge.toggle()
if not forge.open and not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local kN=not forge.open and OF.mappacks.feature_says("a.forge")or nil
if kN~=nil then return false,OF.lang.fill("The Forge @",kN)end
if not forge.open and bY()then
return false,"A round is on - the forge is put away until it ends."
end
if not forge.open then
local ok,why=OF.util.enter_mode("forge")
if not ok then return false,why end
end
forge.open=not forge.open
if not forge.open then
OF.util.leave_mode("forge")
forge.drop()
forge.slot=1
forge.select_inventory(1)
forge.build_on=false
forge.select_on=false
forge.clear_selection()
else
forge.sync_slot_mode()
end
return true
end
function forge.hold(object,key)
forge.held=object
forge.heldKey=key
forge.sideways=0
end
local aE=6
local aF=3
local hU="forge_bar"
forge.bars={}
for page=1,aF do forge.bars[page]={}end
forge.inventory=1
forge.bar=forge.bars[1]
forge.slot=1
local function aJ(index)
forge.inventory=((math.floor(index)-1)%aF)+1
forge.bar=forge.bars[forge.inventory]
end
function forge.inventory_count()
return aF
end
function forge.select_inventory(index)
if type(index)~="number"then return false end
aJ(index)
OF.sounds.ui("move",OF.sounds.MOVE)
if forge.sync_slot_mode~=nil then forge.sync_slot_mode()end
return true
end
function forge.reset_mine()
local moved=forge.select_on==true or forge.inventory~=1
or forge.mouse_aim_on~=true
if forge.select_on==true then forge.select_on=false end
if forge.inventory~=1 then aJ(1)end
if forge.guide_on()then
forge.set_guide(1)
moved=true
end
if forge.mouse_aim_on~=true then forge.set_mouse_aim(true)end
if forge.mouse_aim_mode~="pointer"then
forge.set_mouse_aim_mode("pointer")
moved=true
end
if forge.KEEP_SETTING~=nil and not forge.keep_on()then
OF.util.store(forge.KEEP_SETTING,"1")
moved=true
end
if forge.KEEP_ON_KEY~=nil and OF.util.is_host()and gPlayerSyncTable[0]~=nil
and gPlayerSyncTable[0][forge.KEEP_ON_KEY]~="1"then
OF.util.publish_row(0,forge.KEEP_ON_KEY,"1")
end
return moved
end
function forge.next_inventory()
return forge.select_inventory(forge.inventory+1)
end
function forge.in_hand()
return forge.bar[forge.slot]
end
function forge.slot_count()
return aE
end
local d9=";"
local function m7(page)
local parts={}
for i=1,aE do
table.insert(parts,(forge.bars[page]or{})[i]or"")
end
return table.concat(parts,",")
end
local function o8()
local ql={}
for page=1,aF do
table.insert(ql,m7(page))
end
return table.concat(ql,d9)
end
function forge.pack_widest()
local longest=0
for _,entry in ipairs((OF.spawner or{}).LIST or{})do
if#entry.key>longest then longest=#entry.key end
end
return aF*(aE*(longest+1)-1)+(aF-1)
end
local function cg()
OF.util.store(hU,o8())
end
function forge.load_bar()
for page=1,aF do forge.bars[page]={}end
aJ(1)
forge.slot=1
local i3=OF.util.stored(hU,"")
if type(i3)~="string"or i3==""then return false end
local page=0
for wC in string.gmatch(i3..d9,"([^"..d9.."]*)"..d9)do
page=page+1
if page>aF then break end
local index=0
for part in string.gmatch(wC..",","([^,]*),")do
index=index+1
if index>aE then break end
if OF.util.asks(OF.spawner,"thing_now")and OF.spawner.thing_now(part)~=nil then
part=OF.spawner.thing_now(part)
end
if part~=""and OF.util.asks(OF.spawner,"find")
and OF.spawner.find(part)==nil
and OF.util.asks(OF.spawner,"renamed_key")then
part=OF.spawner.renamed_key(part)or part
end
if part~=""and OF.util.asks(OF.spawner,"find")
and OF.spawner.find(part)~=nil then
forge.bars[page][index]=part
end
end
end
return true
end
function forge.set_slot(key)
forge.bar[forge.slot]=key
cg()
return true
end
function forge.empty_slot(i)
i=math.floor(tonumber(i)or 0)
if i<1 or i>forge.slot_count()then return false,"No such slot."end
if forge.bar[i]==nil then return false,"That slot is already empty."end
forge.bar[i]=nil
cg()
OF.sounds.ui("back",OF.sounds.BACK)
OF.notify.show("Slot @ is empty","info",2,i)
return true
end
function forge.clear_bar()
forge.bars[forge.inventory]={}
aJ(forge.inventory)
forge.slot=1
cg()
return true
end
function forge.clear_bars()
for page=1,aF do forge.bars[page]={}end
aJ(1)
forge.slot=1
cg()
return true
end
function forge.select_slot(index)
if type(index)~="number"then return false end
forge.slot=((math.floor(index)-1)%aE)+1
OF.sounds.ui("move",OF.sounds.MOVE)
forge.sync_slot_mode()
return true
end
do
local aQ={list=nil,count=-1,at={}}
local function gF(list,key)
for i,entry in ipairs(list)do
if entry.key==key then return i,false end
if entry.flipped~=nil and entry.flipped==key then return i,true end
end
return nil
end
function forge.block_slot_pick(key)
if key==nil then return nil end
local list=((OF.spawner or{}).BUILD_LIST)or{}
if aQ.list~=list or aQ.count~=#list or aQ.first~=list[1]
or aQ.last~=list[#list]then
aQ.list,aQ.count,aQ.first,aQ.last=list,#list,list[1],list[#list]
aQ.at={}
end
local ea=aQ.at[key]
if ea~=nil then
if ea==false then return nil end
local entry=list[ea[1]]
if entry~=nil and((not ea[2]and entry.key==key)
or(ea[2]and entry.key~=key and entry.flipped==key))then
return ea[1],ea[2]
end
end
local i,kO=gF(list,key)
aQ.at[key]=i~=nil and{i,kO}or false
return i,kO
end
end
function forge.sync_slot_mode()
local key=forge.in_hand()
local index,rV=forge.block_slot_pick(key)
if index~=nil then
if forge.held~=nil then forge.drop()end
forge.build_pick=index
forge.build_flip=rV==true
forge.prefabPick=nil
if not forge.build_on then
forge.build_on=true
forge.select_on=false
end
return"block"
end
if forge.build_on then forge.build_on=false end
if forge.select_on then
forge.select_on=false
forge.selectFromBuild=false
if forge.clear_selection~=nil then forge.clear_selection()end
end
forge.path=nil
forge.toolPick="things"
return key~=nil and"thing"or"empty"
end
function forge.build_into_slot()
if not forge.build_live()then return false end
local key=forge.build_place_key()
if key==nil or forge.bar[forge.slot]==key then return false end
forge.bar[forge.slot]=key
cg()
return true
end
function forge.next_slot()
return forge.select_slot(forge.slot+1)
end
function forge.step_inventory(step)
step=(step~=nil and step<0)and-1 or 1
local want=forge.slot+step
if want>aE then
aJ(forge.inventory+1)
want=1
elseif want<1 then
aJ(forge.inventory-1)
want=aE
end
return forge.select_slot(want)
end
forge.PREVIEW_MAX=48
forge.PREVIEW_DEPTH=24
function forge.preview_depth()
return forge.PREVIEW_DEPTH
end
forge.PREVIEW_SPIN=0x120
forge.PREVIEW_LONG,forge.PREVIEW_LONG_FIT=2.5,0.62
forge.PREVIEW_FILL=0.78
forge.PREVIEW_SIZE={
["1up"]={30,0},["1upwalk"]={30,0},["amp"]={39,1},
["arrowlift"]={81,63},["bigbully"]={160,2},["bigchill"]={174,3},
["blizzard"]={109,2},["bluecoin"]={49,46},["blueswitch"]={26,22},
["bobomb"]={58,-4},["bookend"]={36,-6},["boulder"]={206,3},
["bowling"]={124,-6},["bowserbomb"]={178,-12},["box"]={127,98},
["bub"]={45,-4},["bubba"]={535,23},["bulletbill"]={294,0},
["bully"]={77,2},["cageplat"]={323,87},["cannon"]={112,-14},
["capswitch"]={258,187},["chainchomp"]={147,-1},["chair"]={46,4},
["checkers"]={265,6},["checkplat"]={265,6},["chillbully"]={88,2},
["chuckya"]={84,-4},["clam"]={156,-6},["coin"]={31,30},
["donut"]={198,122},["elevator"]={265,55},["exclam"]={33,26},
["charbox"]={85,60},
["knight"]={720,560},["dancer"]={640,520},
["ferris"]={381,-23},["fire"]={17,0},["firebar"]={165,116},
["firebridge"]={1097,365},["firepiranha"]={155,6},
["firespitter"]={124,-6},["floatplat"]={268,6},["flyguy"]={46,-4},
["goomba"]={39,1},["grindel"]={287,219},["grindelh"]={287,219},
["heart"]={49,-1},["heaveho"]={82,8},["hexring"]={2032,368},
["homingamp"]={39,1},["kickboard"]={532,535},["kingbobomb"]={181,10},
["klepto"]={213,-16},["koopa"]={51,2},["lakitu"]={43,2},
["lavaplat"]={2032,929},["drumroll"]={1077,3},["logwide"]={1161,3},
["meshplat"]={261,81},["metalbox"]={195,152},["mips"]={48,0},
["moneybag"]={31,30},["octaplat"]={819,145},["penguin"]={39,24},
["piano"]={242,-19},["pillar"]={584,606},["piranha"]={155,6},
["pole"]={265,261},["purpleswitch"]={112,47},["racebox"]={33,26},
["racecoin"]={31,30},["raft"]={287,29},["redcoin"]={34,33},
["risewall"]={345,252},["rockblock"]={170,196},["rrlift"]={213,58},
["scuttlebug"]={81,-10},["seesaw"]={329,74},["shell"]={50,22},
["skeeter"]={165,0},["smallbox"]={127,98},["snufit"]={44,1},
["soundspot"]={112,47},["spindel"]={316,3},["spindrift"]={87,-9},
["spiny"]={39,19},["squishplat"]={2032,1032},["swingplat"]={613,-481},
["swoop"]={48,3},["thwomp"]={167,143},["tiltplat"]={316,203},
["towerlift"]={223,55},["toxbox"]={329,10},["trampoline"]={207,3},
["trapdoor"]={190,58},["tree"]={271,268},["ttcbar"]={136,-39},
["ttccog"]={310,-65},["ttcgear"]={101,4},["ttclift"]={265,-71},
["ttcpend"]={500,-490},["ttcpit"]={130,101},["ttcsolid"]={255,6},
["ttcspin"]={223,40},["ttctread"]={255,-52},["tugplat"]={323,-42},
["tweester"]={1915,1106},["unagi"]={255,16},["warppipe"]={153,116},
["waterbomb"]={74,-1},["whomp"]={210,-16},["whompking"]={210,-16},
["wiggler"]={54,-1},["woodpost"]={216,200},["yoshi"]={106,22},
}
forge.PREVIEW_RADIUS=forge.PREVIEW_RADIUS or{}
forge.PREVIEW_DEFAULT_RADIUS=90
forge.PREVIEW_FLAT={
["1up"]=true,["1upwalk"]=true,["bluecoin"]=true,["bowling"]=true,
["coin"]=true,["ferris"]=true,["fire"]=true,["firespitter"]=true,
["heart"]=true,["racecoin"]=true,["redcoin"]=true,
["tree"]=true,["unagi"]=true,["whomp"]=true,["whompking"]=true,
}
forge.PREVIEW_COIN={["coin"]=true,["bluecoin"]=true,["redcoin"]=true,["racecoin"]=true}
forge.PREVIEW_YAW_FIXED=nil
forge.PREVIEW_TIP_SIGN=-1
local ap={}
function forge.preview_records()return ap end
local a4=0
forge.previewOf={}
forge.previewPartOf={}
function forge.car_wheel_model()
local ss=OF.turbosoccer
if ss==nil or type(ss.model)~="function"or ss.GEOS==nil then return nil end
return ss.model(ss.GEOS.wheel)
end
forge.PREVIEW_LOOK={
fwoosh={model=function()return E_MODEL_FWOOSH end,billboard=true,still=true,
scale=2,y=18,z=50,
parts={
{model=function()return E_MODEL_MIST end,billboard=true,scale=2,x=0.0,y=22,z=50.0},
{model=function()return E_MODEL_MIST end,billboard=true,scale=2,x=47.6,y=16,z=15.5},
{model=function()return E_MODEL_MIST end,billboard=true,scale=2,x=29.4,y=24,z=-40.5},
{model=function()return E_MODEL_MIST end,billboard=true,scale=2,x=-29.4,y=16,z=-40.5},
{model=function()return E_MODEL_MIST end,billboard=true,scale=2,x=-47.6,y=18,z=15.5},
}},
bookshelf={model=function()return E_MODEL_BOOKEND end,
anims="bookend_seg5_anims_05002540",idle=0},
coffins={model=function()return E_MODEL_BBH_WOODEN_TOMB end},
pitball={billboard=true,still=true},
scuttlenest={model=function()return E_MODEL_SCUTTLEBUG end,
anims="scuttlebug_seg6_anims_06015064",idle=0},
sushi={anims="sushi_seg5_anims_0500AE54",idle=0},
bombcannon={parts={{model=function()return E_MODEL_CANNON_BARREL end}}},
bombdrop={model=function()return E_MODEL_WATER_BOMB end},
steerplat={parts={
{model=function()return E_MODEL_HMC_METAL_ARROW_PLATFORM end,x=0,y=51,z=204},
{model=function()return E_MODEL_HMC_METAL_ARROW_PLATFORM end,x=0,y=51,z=-204},
{model=function()return E_MODEL_HMC_METAL_ARROW_PLATFORM end,x=204,y=51,z=0},
{model=function()return E_MODEL_HMC_METAL_ARROW_PLATFORM end,x=-204,y=51,z=0},
}},
door={anims="door_seg3_anims_030156C0",idle=0},
torch={billboard=true,still=true},
["1upslide"]={billboard=true,still=true},
hidden1up={billboard=true,still=true},
trigger1up={model=function()return E_MODEL_1UP end,billboard=true,still=true},
hiddenblue={billboard=true,still=true},
runbluecoin={billboard=true,still=true},
jetstream={model=function()return E_MODEL_BUBBLE end,billboard=true,still=true},
snowwind={model=function()return E_MODEL_WHITE_PUFF end,billboard=true,still=true},
castleflag={anims="castle_grounds_seg7_anims_flags",idle=0},
fish={model=function()return E_MODEL_FISH end,anims="blue_fish_seg3_anims_0301C2B0",idle=0},
seaweed={model=function()return E_MODEL_SEAWEED end,anims="seaweed_seg6_anims_0600A4D4",idle=0},
fxzone={still=true,model=function()return E_MODEL_BLUE_COIN_SWITCH end},
moneybag={model=function()return E_MODEL_MONEYBAG end},
montymole={model=function()return E_MODEL_MONTY_MOLE end},
ball={billboard=true,still=true,model=function()
if OF.ball~=nil and type(OF.ball.model)=="function"then
local ok,id=pcall(OF.ball.model,100)
if ok and type(id)=="number"then return id end
end
return nil
end},
chillbully={anims="chilly_chief_seg6_anims_06003994",idle=0,accel=0.4},
bigchill={anims="chilly_chief_seg6_anims_06003994",idle=0,accel=0.4},
unagi={anims="unagi_seg5_anims_05012824",idle=6},
bookend={anims="bookend_seg5_anims_05002540",idle=0},
clam={anims="clam_shell_seg5_anims_05001744",idle=0},
fireball={model=function()return E_MODEL_RED_FLAME end,billboard=true,still=true},
flamejet={model=function()return E_MODEL_RED_FLAME end,billboard=true,still=true},
snowvent={model=function()return E_MODEL_SL_SNOW_TRIANGLE end},
coins={model=function()return E_MODEL_YELLOW_COIN end},
capswitch={scale=0.5,y=71,animStateFromSecond=true,
parts={{model=function()return E_MODEL_CAP_SWITCH_BASE end,scale=0.5}}},
fefrozen={parts={{model=function()return E_MODEL_YELLOW_COIN end,billboard=true,y=68}}},
mrI={billboard=true,still=true,
parts={{model=function()return E_MODEL_MR_I_IRIS end,y=100,z=100}}},
lakitu={anims="lakitu_enemy_seg5_anims_050144D4",idle=0,
parts={
{model=function()return E_MODEL_MIST end,billboard=true,scale=4/3,x=0,y=15,z=33},
{model=function()return E_MODEL_MIST end,billboard=true,scale=4/3,x=32,y=11,z=10},
{model=function()return E_MODEL_MIST end,billboard=true,scale=4/3,x=20,y=16,z=-27},
{model=function()return E_MODEL_MIST end,billboard=true,scale=4/3,x=-20,y=11,z=-27},
{model=function()return E_MODEL_MIST end,billboard=true,scale=4/3,x=-32,y=12,z=10},
}},
snufit={fields={oSnufitBodyScale=1000}},
cannon={parts={{model=function()return E_MODEL_CANNON_BARREL end}}},
tank={scale=0.25,
model=function()return OF.util.asks(OF.tank,"model_of")and OF.tank.model_of("whole")or nil end},
gunship={scale=4,parts={
{model=function()return OF.util.optional("smlua_model_util_get_id",nil,"of_ac130_prop_geo")end,
scale=4,x=288,y=232,z=296},
{model=function()return OF.util.optional("smlua_model_util_get_id",nil,"of_ac130_prop_geo")end,
scale=4,x=560,y=232,z=296},
{model=function()return OF.util.optional("smlua_model_util_get_id",nil,"of_ac130_prop_geo")end,
scale=4,x=-288,y=232,z=296},
{model=function()return OF.util.optional("smlua_model_util_get_id",nil,"of_ac130_prop_geo")end,
scale=4,x=-560,y=232,z=296},
}},
car={y=17,parts={
{model=function()return forge.car_wheel_model()end,x=41.35,y=12.5,z=51.25,scale=12.5/15},
{model=function()return forge.car_wheel_model()end,x=-41.35,y=12.5,z=51.25,scale=12.5/15},
{model=function()return forge.car_wheel_model()end,x=41.35,y=15,z=-33.75},
{model=function()return forge.car_wheel_model()end,x=-41.35,y=15,z=-33.75},
}},
betachest={parts={
{model=function()return E_MODEL_TREASURE_CHEST_LID end,y=97,z=-77},
}},
betaflame={model=function()return E_MODEL_RED_FLAME end,billboard=true,still=true},
trampoline={parts={
{model=function()return E_MODEL_TRAMPOLINE_CENTER end,y=-75},
{model=function()return E_MODEL_TRAMPOLINE_BASE end,y=-150},
}},
pokey={model=function()return E_MODEL_POKEY_HEAD end,billboard=true,still=true,scale=3,y=480,
parts={
{model=function()return E_MODEL_POKEY_BODY_PART end,billboard=true,scale=3,y=360},
{model=function()return E_MODEL_POKEY_BODY_PART end,billboard=true,scale=3,y=240},
{model=function()return E_MODEL_POKEY_BODY_PART end,billboard=true,scale=3,y=120},
{model=function()return E_MODEL_POKEY_BODY_PART end,billboard=true,scale=3,y=0},
}},
wiggler={parts={
{model=function()return E_MODEL_WIGGLER_BODY end,z=-35,anims="wiggler_seg5_anims_0500C874",idle=0},
{model=function()return E_MODEL_WIGGLER_BODY end,z=-70,anims="wiggler_seg5_anims_0500C874",idle=0},
{model=function()return E_MODEL_WIGGLER_BODY end,z=-105,anims="wiggler_seg5_anims_0500C874",idle=0},
}},
ferris={parts={
{model=function()return E_MODEL_BITS_BLUE_PLATFORM end,x=400,y=0,z=300},
{model=function()return E_MODEL_BITS_BLUE_PLATFORM end,x=0,y=400,z=300},
{model=function()return E_MODEL_BITS_BLUE_PLATFORM end,x=-400,y=0,z=300},
{model=function()return E_MODEL_BITS_BLUE_PLATFORM end,x=0,y=-400,z=300},
}},
trapdoor={x=-358,parts={
{model=function()return E_MODEL_CASTLE_BOWSER_TRAP end,x=358,yaw=0x8000},
}},
}
forge.PREVIEW_FIT={
["1up"]={30.9,0,29.1,0,0,0},
["1upwalk"]={30.6,0,29.1,0,0,0},
amp={42.2,1,39.5,0,0.7,0.4},
arrowlift={91.4,67.7,87.6,-0.5,4.2,-0.1},
auactuate={140.8,7.9,42.7,0,0,-4.7},
aubelt={145,24.7,54.4,0,0,3.3},
auboost={154.2,7.5,35,0,0,5.8},
audispense={149.4,105.2,133.8,11.3,-20.3,-4.7},
audoor={121.2,205.6,222.7,0,0,3.7},
augate={145,30.5,54.4,0,0,-3.3},
aulamp={141.8,94,115.4,0,0,0},
autone={145,103.4,133.5,0,0,-3.3},
auonoff={141.8,25.1,54.4,0,0,0},
aupiston={150.2,92.9,113.4,-11.9,-20.1,5},
aupower={131.8,87.2,122.1,2.3,-16.8,-1.7},
ausignal={165.4,93.6,129.3,0,0,-5.7},
ausource={159.9,21,42.9,0,0,-4.9},
autrap={140.9,93.1,130.2,0,0,-2.5},
ball={123,0,123,0,0,0},
betachest={139.2,75.2,95.7,0.7,0.7,-4.3},
betaflame={13.1,0,17.5,0,0,-0.3},
betakey={22,11.1,39.9,0,0,-1},
betashell={59.1,24,32.5,0,2.1,-2.4},
bigbully={118.5,167.6,178.3,-3.1,0,-2.1},
bigchill={132.2,187.2,196.2,0,2.3,0},
blizzard={101.5,79.1,107.4,-20.2,0,3},
bluecoin={50.4,49.8,49.8,0,0,0},
blueswitch={40.8,15.9,19.2,1,0,1.3},
bobomb={55.5,60,64.7,-1.5,3.4,-0.6},
boo={101,4.7,65.3,-5.3,-6.4,-2.9},
bookend={26.3,1.9,37.5,0.4,-25.3,-0},
boulder={213.5,0,203,0,0,4.3},
bowling={127.1,1.4,122.9,0,0,-0.2},
bowser={351.2,204.7,273,0,18.3,10.7},
bowserbomb={179.3,0,177.2,1,1,-3.1},
box={161.7,105.9,136.2,0,0,4.7},
bub={47.5,4.7,32.9,-5.3,-7.5,1},
bubba={592.4,-13.2,428.4,-35.1,-28.1,-14},
bulletbill={400.7,8.2,286.7,-4.7,32.9,11.7},
bully={58.9,84,90.1,1.6,1,0.8},
cab_bricks={61.2,104,106.7,-3.1,8.7,-2.6},
cab_neon={59.5,103.5,106.8,-2.5,8.7,-1.9},
cab_paddle={59.6,103.5,106.8,-0.6,8.1,-0.3},
cab_snake={68.8,104,106.7,-5,8.7,-3.1},
cage={53.5,45.1,55.6,0,0,1},
cageplat={431.5,72.7,137.7,0,10.2,0},
cannon={131.5,73.2,190.8,2.2,0,5},
capswitch={154.8,133.2,140.6,0,0,3.4},
car={77.3,26.5,41.8,4.1,12.7,1.7},
catapult={575.4,335.4,446.1,0,-175.7,5.9},
chainchomp={147.3,-1.9,147.5,0,-0.9,-0.9},
chair={50,60.5,70.8,-0.8,0,1.9},
charbox={140.8,94.2,116.3,0,0,0},
checkers={347.6,-2,69.1,0,0,-10.2},
checkplat={311.9,-2.7,68.9,0,0,7.3},
chillbully={75,94.1,99.4,0,2.9,2.7},
chuckya={94.2,79.8,86.9,-23.4,24.5,-2.4},
clam={336.7,49.8,97.7,-68.4,-127,9.8},
clearpipe={165.5,100,120,0,-3,0},
coin={31.9,31.9,31.9,0,0,-0.4},
coins={32.2,31.8,31.8,0,0,0.7},
dancer={546.2,580.2,580.2,25.1,351,5.4},
donut={374.8,87.4,148.6,0,2.2,11.5},
drumroll={1102.6,21,490,0,0,19.3},
elevator={371.8,56.3,134.2,0,2.2,-9.7},
exclam={37.2,25.1,30,0.2,0.6,-0.9},
fakestar={74.6,-1.2,56.6,0,0.5,-3.4},
fallwall={489,277.2,433.3,-99.8,347.8,-12.8},
ferris={503.8,34.6,495.8,0,118.9,0},
finalbowser={342.7,207,247.8,3.9,27.5,-10.3},
fire={13.7,-0.4,17.3,0,0,0},
fireball={13.2,-0.4,17.4,0,0,0.6},
firebar={193.3,95,122.1,1.1,1.1,6.8},
firebridge={1315.4,397.2,427.7,0,7.6,-34.4},
firepiranha={124.8,79,84.5,0.7,45.2,2.7},
firespitter={125.3,-1.4,122.4,0,0,-1.4},
flamejet={13.2,-0.2,17.4,0,0,0.4},
flippanel={147.1,2.5,36.4,0,0,-5},
floatplat={412.2,-4.8,118.8,4.8,0,15.4},
flyguy={40.3,42.3,52.5,-1.5,-5.4,-0.8},
fxzone={40.3,14.3,19.3,0,0,-1.7},
goomba={40.3,35.3,41.2,0,-1,-1.6},
grindel={361.1,213.7,261.5,0,0,-12.5},
grindelh={321.3,214.9,265.3,0,0,-7.5},
gunship={858.6,292.5,506.5,-10.1,-5.1,-17.7},
halloffame={46.2,59.1,69.2,0,6.3,0},
heart={49.3,0.6,49.9,0,0,0},
heaveho={107.5,30.8,56.1,-13.4,29.3,-2.3},
hexring={1856.4,177.6,408.9,0,0,48.4},
homingamp={45.8,0.5,39.5,0,1.3,0.7},
iceplate={282.9,-20.9,83.6,0,0,-6.4},
jukebox={77.2,87.8,99.7,0,0,-1.4},
kickboard={131.3,596.7,621,-14.4,39.7,-8.1},
kingbobomb={236.1,173.3,195.2,8.6,34.4,6.1},
klepto={282.6,140.8,150.2,32.6,143.6,10.6},
knight={809.7,539.8,676.5,-152.9,333.6,-13.9},
koopa={44.5,47.5,56.5,-2,20,-0.4},
lakitu={65,34.8,58.5,-0.4,1.9,0.5},
lamp={49.4,1.2,50.8,0,0,0.2},
lavaplat={3163.3,846,1140.2,0,0,-73.6},
logwide={1305.8,24.9,490.2,0,0,42.1},
meshplat={330,69.8,116.3,0,0,11.1},
metalbox={220.3,144.7,179.9,0,0,6.5},
mips={43.7,46.6,56.1,2.9,-3.3,-1.6},
moneybag={80.4,43.2,59.7,5.1,-16.5,0},
montymole={53.8,10.6,56.8,0.7,8.9,0.9},
mountgun={296.2,148.1,205.9,-48.5,85.3,-9.2},
mrI={95.9,102.6,93.7,0,0,0},
mvsnake={143.1,105.9,132.6,0,0,4},
octaplat={815.1,123.2,293.8,0,0,0},
onoff={144.1,12.6,35.2,0,0,-3.1},
penguin={34.5,35.1,39.9,-0.2,9,-0.1},
piano={243.7,87.8,116.6,14.2,39.8,5},
pillar={239.5,693.8,678,0,0,12.8},
pinball={1466,537.5,1014.8,0,-43,-17.2},
piranha={118.6,78.6,85.5,-2.1,46.2,0.4},
plane={89.4,37.6,49.1,7.8,-2.6,2.6},
pokey={76.3,239.8,312.5,0,0,3.6},
pole={121.8,268.4,275.6,0,0,-6.4},
poolblock={159.9,94.8,117,0,0,-4.9},
purpleswitch={144.1,32.9,28.5,0,0,0},
raft={798.2,16.4,206,0,4.7,-25.7},
redcoin={34.8,34.8,34.8,0,0,0.4},
risewall={307.4,269.5,338.4,3.9,0,-0.5},
rockblock={330.5,71,116.6,1.9,0,-11.7},
rrlift={429.6,59,130.6,0,0,12.6},
scuttlebug={139.8,40.8,63.3,3.2,23.5,-4.5},
seesaw={1075.6,37.6,238.3,0,0,-28.2},
shell={63.7,22.8,28.3,1.1,0.4,2.4},
sinkplat={1132.3,1.7,186.2,0,0,-38.2},
skateboard={175,-1,62.2,0,0,-2.5},
skeeter={256.1,40.2,86.4,1.5,-35.7,-0.4},
smallbox={160.8,94.8,117.1,0,0,-6.5},
snowvent={315.7,58.7,109,3.8,0,10.3},
snufit={56.3,-1.8,40.7,-4.8,4.2,0.5},
soundspot={161.6,13.2,35.8,0.9,0.9,-7.1},
spindel={355.3,-8.3,235.5,0,0,0},
spindrift={75.7,104.4,99.7,1.7,4.6,1.4},
spiny={43.5,52.1,38.2,-0.3,-1.5,-0.9},
squishplat={2012.8,1404.6,1504.5,23.5,-293.8,32.3},
stage={347.6,-2,69.1,0,0,-10.2},
starsling={198.2,1.3,229.2,0,0,-3.3},
swingplat={628.2,-478,623.8,-77.1,286.2,-12.8},
swoop={75.3,35.3,39.2,18.3,-18.7,-2.5},
tank={353.5,79.6,150.5,0,11.6,-14.5},
thwomp={220.6,157.8,177.8,0,1.3,-7.4},
tiltplat={445.4,172.4,175.6,2.6,2.6,11.6},
towerlift={303.8,56.7,120.6,0,1.8,7.1},
toxbox={359.7,16.7,338.8,0,0,0},
trampoline={237.2,-57,112.6,1.4,1.4,-8.6},
trapdoor={538.6,-28.4,132.7,0,0,-17.4},
tree={181,292.4,299.4,0,0,0},
triblock={146.2,91.4,121.3,0,102.5,-0},
ttcbar={297.2,-5.6,145.8,-123.3,-218.7,9.5},
ttccog={357.9,-67.1,140.5,0,0,13.9},
ttcgear={119.4,-1.4,15.3,1.4,1.4,-5.2},
ttclift={298.2,-82.1,124.4,0,0,6},
ttcpend={165.6,-487.6,489,0,0,5},
ttcpit={162.8,108.4,140.1,0,1.9,-5.7},
ttcsolid={286.3,-10.2,243.9,0,0,-8.5},
ttcspin={360.5,7.3,99.7,0,2.1,-6.8},
ttctread={556.6,-79.5,159,0,0,0},
tugplat={397.3,-57.2,115.5,0,0,0},
tumbling={482.7,-27.3,125.6,0,0,-13.1},
tweester={2009.4,2361.5,2281.9,0,-13.3,36.5},
unagi={215,-46.4,85.5,0,0,-19.5},
warppipe={171.6,97.8,121.7,0,0,8},
waterbomb={88.1,1,75.6,0,1,-3.1},
whomp={257.6,208.5,238.3,-1.5,0,-23.5},
whompking={204.7,210.2,237.9,0,0,27.7},
wiggler={102.9,37.9,59,-13.8,-21.7,1.8},
wingcap={76.2,30.5,38.7,-8.4,-3.5,1.1},
woodpost={108.8,189.4,226.2,1.3,1.3,-3.6},
wpnpickup={378.8,18,122.4,-32.8,118.1,-7.1},
yoshi={114.7,104.1,119.4,-18,37.5,-2.3},
}
forge.PREVIEW_COIN["coins"]=true
forge.PREVIEW_FLAT["coins"]=true
forge.PREVIEW_COIN.hiddenblue,forge.PREVIEW_FLAT.hiddenblue=true,true
forge.PREVIEW_COIN.runbluecoin,forge.PREVIEW_FLAT.runbluecoin=true,true
forge.PREVIEW_FLAT.hidden1up,forge.PREVIEW_FLAT.pitball,forge.PREVIEW_FLAT.torch=true,true,true
forge.PREVIEW_FLAT["1upslide"]=true
forge.GHOST_RING={}
function forge.preview_model(key,model)
local look=key~=nil and forge.PREVIEW_LOOK[key]or nil
if look==nil then return model,nil end
if look.model~=nil then
local id=look.model
if type(id)=="function"then
local ok,got=pcall(id)
id=ok and got or nil
end
if type(id)=="number"and(E_MODEL_ERROR_MODEL==nil or id~=E_MODEL_ERROR_MODEL)then
model=id
end
end
return model,look
end
function forge.preview_swapped(key)
local look=key~=nil and forge.PREVIEW_LOOK[key]or nil
return look~=nil and look.model~=nil
end
do
forge.BOUNDS_MOST=6000
forge.BOUNDS_PER_FRAME=3
forge.boundsOf={}
local f_,cq=-1,0
local kw,rW,gl=0x015,0x016,0x019
local i4,qm,o9,m8=0x01A,0x01B,0x01C,0x10C
local m9,gm,rX=0x028,0x029,0x12E
forge.GN_HAS_DISPLAY_LIST={[0x015]=true,[0x016]=true,[0x017]=true,[0x019]=true,
[0x01A]=true,[0x01B]=true,[0x01C]=true,[0x01D]=true,[0x030]=true}
forge.GN_HAS_TRANSLATION={[0x015]=true,[0x016]=true,[0x019]=true,[0x01A]=true}
local tw,pa=forge.GN_HAS_DISPLAY_LIST,forge.GN_HAS_TRANSLATION
local eR
local bN=nil
local function lQ(cmd,op)
if op~=0x01 and op~=0x11 then return end
local out,Ho,Hp,Hq,k=bN[1],bN[2],bN[3],bN[4],bN[5]
local v=gfx_get_vertex_buffer~=nil and gfx_get_vertex_buffer(cmd)or nil
local count=gfx_get_vertex_count~=nil and(tonumber(gfx_get_vertex_count(cmd))or 0)or 0
for i=1,count do
if v==nil or#out>=forge.BOUNDS_MOST*3 then break end
out[#out+1]=Ho+(v.x or 0)*k
out[#out+1]=Hp+(v.y or 0)*k
out[#out+1]=Hq+(v.z or 0)*k
if i<count then v=vtx_get_next_vertex~=nil and vtx_get_next_vertex(v)or nil end
end
end
local dI=false
local function eZ(node,tA,tB,tC,k,out,depth)
if node==nil or depth>32 or#out>=forge.BOUNDS_MOST*3 then return end
local t=node.type
if t==m9 or t==gm or t==rX then return end
if t==gl then dI=true end
local cX=nil
if tw[t]then
cX=cast_graph_node~=nil and cast_graph_node(node)or node
if cX==nil then return end
end
if cX~=nil and pa[t]and cX.translation~=nil then
local zM=cX.translation
tA,tB,tC=tA+(zM.x or 0)*k,tB+(zM.y or 0)*k,tC+(zM.z or 0)*k
elseif cX~=nil and t==o9 and tonumber(cX.scale)~=nil then
k=k*cX.scale
end
if t==i4 then k=1 end
if cX~=nil and cX.displayList~=nil and gfx_parse~=nil then
bN={out,tA,tB,tC,k}
gfx_parse(cX.displayList,lQ)
bN=nil
end
if node.children~=nil then
if t==m8 then
eZ(node.children,tA,tB,tC,k,out,depth+1)
else
eR(node.children,tA,tB,tC,k,out,depth+1)
end
end
end
eR=function(first,Hr,Hs,Ht,k,out,depth)
local node,guard=first,0
while node~=nil and guard<256 do
eZ(node,Hr,Hs,Ht,k,out,depth)
guard=guard+1
node=node.next
if node==first then break end
end
end
function forge.bounds_of_points(kP)
local n=math.floor(#kP/3)
if n<3 then return nil end
local x0,y0,z0,x1,y1,z1=math.huge,math.huge,math.huge,-math.huge,-math.huge,-math.huge
for i=1,n*3,3 do
local x,y,z=kP[i],kP[i+1],kP[i+2]
if x<x0 then x0=x end
if x>x1 then x1=x end
if y<y0 then y0=y end
if y>y1 then y1=y end
if z<z0 then z0=z end
if z>z1 then z1=z end
end
local CG,Hu,CH=(x0+x1)*0.5,(y0+y1)*0.5,(z0+z1)*0.5
local zN=0
for i=1,n*3,3 do
local dx,dz=kP[i]-CG,kP[i+2]-CH
local d=dx*dx+dz*dz
if d>zN then zN=d end
end
local radius,half=math.sqrt(zN),(y1-y0)*0.5
if radius<0.5 and half<0.5 then return nil end
return{cx=CG,cy=Hu,cz=CH,radius=math.max(radius,0.5),half=math.max(half,0.5),
wide=(x1-x0)*0.5,n=n,low=y0,x0=x0,y0=y0,z0=z0,x1=x1,y1=y1,z1=z1}
end
function forge.model_bounds(o,model,tD)
if model==nil then return nil end
local qn=forge.boundsOf[model]
if qn~=nil then return qn or nil end
if gfx_parse==nil or cast_graph_node==nil then return nil end
local tick=get_global_timer~=nil and get_global_timer()or 0
if tick~=f_ then f_,cq=tick,0 end
if cq>=forge.BOUNDS_PER_FRAME and not tD then return nil end
local root=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.sharedChild or nil
if root==nil then return nil end
cq=cq+1
local yP={}
dI=false
local ok=pcall(eZ,root,0,0,0,1,yP,0)
local b=ok and forge.bounds_of_points(yP)or nil
if b~=nil then b.bones=dI end
forge.boundsOf[model]=b or false
return b
end
end
forge.PREVIEW_GRACE=4
forge.PREVIEW_IDLE=60
forge.previewWantAt=-1
function forge.preview_hud_up()
if forge.open==true then return true end
local CI=OF.pickgrid
return CI~=nil and CI.modelsUp==true
end
function forge.preview_hud_pass()
local now=get_global_timer~=nil and get_global_timer()or 0
if now>forge.previewWantAt or now<forge.previewWantAt-forge.PREVIEW_IDLE then forge.previewWantAt=now end
return forge.previewWantAt
end
function forge.preview_stale(qo,now)
if qo==nil or qo.seen==nil then return true end
if forge.previewWantAt-qo.seen>forge.PREVIEW_GRACE then return true end
local qp=now-qo.seen
if qp>forge.PREVIEW_IDLE then return true end
return qp>forge.PREVIEW_GRACE and not forge.preview_hud_up()
end
function forge.preview_want(id,key,x,y,size,back,where,pb,still,pc)
if type(spawn_non_sync_object)~="function"or id==nil or key==nil then return false end
local entry=OF.util.asks(OF.spawner,"find")and OF.spawner.find(key)or nil
if entry==nil or entry.model==nil then return false end
local model,second,params=entry.model,nil,nil
if OF.util.asks(OF.spawner,"look_of")then
model,second,params=OF.spawner.look_of(entry,nil)
if model==nil then return false end
end
local look=nil
model,look=forge.preview_model(key,model)
local aB=ap[id]
if aB==nil then
if a4>=forge.PREVIEW_MAX and not forge.preview_evict()then return false end
aB={}
ap[id]=aB
a4=a4+1
end
if(aB.key~=key or aB.model~=model)and aB.obj~=nil then
forge.preview_free_model(aB,true)
end
if aB.key~=key or aB.block==nil then
aB.block=OF.spawner.build_find~=nil and OF.spawner.build_find(key)~=nil
end
if aB.key~=key or aB.model~=model then
aB.tries,aB.failed=0,nil
local SL=OF.slots
if SL~=nil and type(SL.safe)=="function"then
local ok,zO=pcall(SL.safe,model)
if ok and zO==false then
aB.failed,aB.unsafe=get_global_timer~=nil and get_global_timer()or 0,true
else
aB.unsafe=nil
end
end
end
aB.key,aB.model,aB.look=key,model,look
aB.back=back==true
if forge.preview_swapped(key)then second,params=nil,nil end
aB.second,aB.params=second,params
aB.x,aB.y,aB.size=x,y,size
aB.where,aB.whereArg=where,pb
aB.still=still
aB.cardOnly=pc==true
aB.seen=get_global_timer~=nil and get_global_timer()or 0
if aB.seen>forge.previewWantAt or aB.seen<forge.previewWantAt-forge.PREVIEW_IDLE then forge.previewWantAt=aB.seen end
if djui_hud_get_screen_width~=nil then
aB.sw,aB.sh=djui_hud_get_screen_width(),djui_hud_get_screen_height()
end
return true
end
function forge.preview_mark(id,lit)
local yQ=id~=nil and ap[id]or nil
if yQ~=nil then yQ.lit=lit==true end
end
function forge.preview_object(id)
local qq=id~=nil and ap[id]or nil
if qq==nil or qq.obj==nil or qq.obj.activeFlags==0 then return nil end
return qq.obj
end
function forge.preview_ready(id)
local hV=id~=nil and ap[id]or nil
if hV==nil or hV.obj==nil or hV.obj.activeFlags==0 then return false end
if hV.cardOnly then return hV.backDrawnAt~=nil end
return hV.drawnAt~=nil and(hV.back~=true or hV.backDrawnAt~=nil)
end
function forge.preview_evict()
local qr,e_=nil,nil
for id,tE in pairs(ap)do
if(tE.seen or-1)<forge.previewWantAt and(e_==nil or(tE.seen or-1)<(e_.seen or-1))then
qr,e_=id,tE
end
end
if e_==nil then return false end
forge.preview_drop(qr,e_,true)
forge.previewEvicted=(forge.previewEvicted or 0)+1
return true
end
forge.PREVIEW_TRIES=20
forge.PREVIEW_RETRY=150
forge.PREVIEW_UNSAFE_RETRY=20
function forge.preview_failed(id)
local yR=id~=nil and ap[id]or nil
return yR~=nil and yR.failed~=nil
end
function forge.preview_free_model(i5,tF)
local o,parts=i5.obj,i5.partObjs
if o~=nil then forge.previewOf[o]=nil end
local links=nil
for i,p in ipairs(parts or{})do
local link=forge.previewPartOf[p]
if tF and link~=nil then
links=links or{}
links[i]=link.part
end
forge.previewPartOf[p]=nil
end
i5.obj,i5.partObjs,i5.drawnAt=nil,nil,nil
if tF and OF.util.owns(o)
and forge.preview_park(i5.key..":"..tostring(i5.model),o,parts,links)then
return
end
if OF.util.owns(o)and obj_mark_for_deletion~=nil then obj_mark_for_deletion(o)end
for _,p in ipairs(parts or{})do
if OF.util.owns(p)and obj_mark_for_deletion~=nil then obj_mark_for_deletion(p)end
end
end
forge.PREVIEW_PARK_FRAMES=45
forge.PREVIEW_PARK_MAX=96
forge.previewPark,forge.previewParked={},0
forge.previewSpawns,forge.previewReused=0,0
function forge.preview_park(look,o,parts,links)
if o==nil or o.header==nil or forge.previewParked+1+#(parts or{})>forge.PREVIEW_PARK_MAX then
return false
end
local list=forge.previewPark[look]
if list==nil then
list={}
forge.previewPark[look]=list
end
local function rest(q)
if q==nil or q.header==nil then return end
local g=q.header.gfx
g.scale.x,g.scale.y,g.scale.z=0,0,0
q.hookRender=0
g.node.flags=g.node.flags&~(GRAPH_RENDER_ACTIVE or 1)
end
rest(o)
for _,p in ipairs(parts or{})do rest(p)end
list[#list+1]={o=o,parts=parts,links=links,
at=get_global_timer~=nil and get_global_timer()or 0}
forge.previewParked=forge.previewParked+1+#(parts or{})
return true
end
function forge.preview_unpark(look)
local list=forge.previewPark[look]
while list~=nil and#list>0 do
local p=table.remove(list)
forge.previewParked=forge.previewParked-1-#(p.parts or{})
if p.o.activeFlags~=0 then
forge.previewReused=forge.previewReused+1
for _,q in ipairs({p.o,table.unpack(p.parts or{})})do
if q.header~=nil then
q.hookRender=1
q.header.gfx.node.flags=q.header.gfx.node.flags|(GRAPH_RENDER_ACTIVE or 1)
end
end
return p.o,p.parts or{},p.links or{}
end
end
return nil
end
function forge.preview_park_tick(now,all)
if forge.previewParked<=0 then return end
for look,list in pairs(forge.previewPark)do
for i=#list,1,-1 do
local p=list[i]
if all or now-p.at>forge.PREVIEW_PARK_FRAMES or now<p.at or p.o.activeFlags==0 then
table.remove(list,i)
forge.previewParked=forge.previewParked-1-#(p.parts or{})
if OF.util.owns(p.o)and obj_mark_for_deletion~=nil then obj_mark_for_deletion(p.o)end
for _,q in ipairs(p.parts or{})do
if OF.util.owns(q)and obj_mark_for_deletion~=nil then obj_mark_for_deletion(q)end
end
end
end
if#list==0 then forge.previewPark[look]=nil end
end
end
function forge.preview_drop(id,tG,tH)
forge.preview_back_drop(tG,tH)
forge.preview_free_model(tG,tH)
if ap[id]==tG then
ap[id]=nil
a4=math.max(0,a4-1)
end
end
function forge.preview_release(na)
local n=0
for id,CJ in pairs(ap)do
if type(id)=="string"and string.sub(id,1,#na)==na then
forge.preview_drop(id,CJ)
n=n+1
end
end
return n
end
do
local function cA(model,fn)
local m=gMarioStates[0]
if m==nil or OF.slots==nil then return nil end
return OF.slots.spawn_non_sync(id_bhvStaticObject,model,m.pos.x,m.pos.y+100,m.pos.z,function(hW)
hW.oFlags=0
hW.hookRender=1
hW.header.gfx.scale.x,hW.header.gfx.scale.y,hW.header.gfx.scale.z=0,0,0
hW.header.gfx.shadowInvisible=true
hW.header.gfx.skipInViewCheck=true
if fn~=nil then fn(hW)end
end)
end
function forge.preview_dress(o,model,look,yS)
forge.dress_like_pet(o,model,look)
if look==nil then return end
if look.billboard and obj_set_billboard~=nil then obj_set_billboard(o)end
if look.fields~=nil then
for name,value in pairs(look.fields)do o[name]=value end
end
if look.animStateFromSecond and yS~=nil then o.oAnimState=yS.second or 0 end
end
local function lR(part)
local id=part.model
if type(id)=="function"then
local ok,got=pcall(id)
id=ok and got or nil
end
if type(id)~="number"or(E_MODEL_ERROR_MODEL~=nil and id==E_MODEL_ERROR_MODEL)then return nil end
return id
end
function forge.is_picture(o)
if o==nil then return false end
if forge.previewOf[o]~=nil or forge.previewPartOf[o]~=nil or forge.previewBackOf[o]~=nil then return true end
local G=forge.ghost
if G~=nil and(o==G.obj or(G.mine~=nil and G.mine[o]~=nil))then return true end
return false
end
function forge.previews_shown()
local now=get_global_timer~=nil and get_global_timer()or 0
for id,yT in pairs(ap)do
if yT.drawnAt~=nil and now-yT.drawnAt<=2
and not(type(id)=="string"and id:match("^%d+:%d+$"))then
return true
end
end
return false
end
function forge.preview_update()
local now=get_global_timer~=nil and get_global_timer()or 0
for id,ag in pairs(ap)do
if forge.preview_stale(ag,now)then
forge.preview_drop(id,ag,true)
else
if ag.failed~=nil and ag.failed>=0
and(now-ag.failed>(ag.unsafe and forge.PREVIEW_UNSAFE_RETRY or forge.PREVIEW_RETRY)
or now<ag.failed)then
local again=true
if ag.unsafe then
local SL=OF.slots
local ok,tI=true,true
if SL~=nil and type(SL.safe)=="function"then ok,tI=pcall(SL.safe,ag.model)end
if ok and tI==false then
ag.failed,again=now,false
else
ag.unsafe=nil
end
end
if again then ag.failed,ag.tries=nil,0 end
end
if ag.failed==nil and(ag.obj==nil or ag.obj.activeFlags==0)then
forge.preview_free_model(ag)
local o,kept,links=forge.preview_unpark(ag.key..":"..tostring(ag.model))
if o==nil then
o=cA(ag.model)
if o~=nil then forge.previewSpawns=forge.previewSpawns+1 end
end
ag.obj=o
ag.yaw=0
if o==nil then
ag.tries=(ag.tries or 0)+1
if ag.tries>=forge.PREVIEW_TRIES then
ag.failed=now
forge.previewFailed=(forge.previewFailed or 0)+1
end
else
ag.tries=0
forge.previewOf[o]=ag
forge.preview_dress(o,ag.model,ag.look,ag)
local parts=ag.look~=nil and ag.look.parts or nil
if kept~=nil then
ag.partObjs={}
for i,p in ipairs(kept)do
if p.activeFlags~=0 then
ag.partObjs[#ag.partObjs+1]=p
forge.previewPartOf[p]={rec=ag,part=links[i]or{}}
end
end
elseif parts~=nil then
ag.partObjs={}
for i,part in ipairs(parts)do
local zP=lR(part)
local p=zP~=nil and cA(zP)or nil
if p~=nil then
ag.partObjs[#ag.partObjs+1]=p
forge.previewPartOf[p]={rec=ag,part=part}
forge.preview_dress(p,zP,part,nil)
end
end
end
end
end
if ag.back then forge.preview_back_want(ag)else forge.preview_back_drop(ag)end
if ag.obj~=nil and ag.obj.activeFlags~=0 then
if ag.second~=nil then ag.obj.oBehParams2ndByte=ag.second end
if ag.params~=nil then ag.obj.oBehParams=ag.params end
if ag.look~=nil and ag.look.animStateFromSecond then ag.obj.oAnimState=ag.second or 0 end
end
end
end
forge.preview_park_tick(now)
end
function forge.preview_clear()
for id,CK in pairs(ap)do forge.preview_drop(id,CK)end
forge.preview_park_tick(0,true)
end
function forge.preview_forget()
for id in pairs(ap)do ap[id]=nil end
forge.previewBackOf={}
forge.previewPartOf={}
a4=0
forge.previewPark,forge.previewParked={},0
end
local nb,ch=-1,{}
function forge.lens_paused()
local m=gMarioStates[0]
if m~=nil and(m.health or 0x880)<0x100 then return true end
local c=m~=nil and m.area~=nil and m.area.camera or nil
return c~=nil and(tonumber(c.cutscene)or 0)~=0
end
local function cY()
if forge.lens_paused()then return nil end
local now=get_global_timer~=nil and get_global_timer()or 0
local e0=geo_get_current_camera~=nil and geo_get_current_camera()or nil
local rY,py,rZ,wD,wE,wF
if e0~=nil and e0.pos~=nil and e0.focus~=nil then
rY,py,rZ=e0.pos.x,e0.pos.y,e0.pos.z
wD,wE,wF=e0.focus.x-rY,e0.focus.y-py,e0.focus.z-rZ
elseif gLakituState~=nil then
rY,py,rZ=gLakituState.pos.x,gLakituState.pos.y,gLakituState.pos.z
wD,wE,wF=gLakituState.focus.x-rY,gLakituState.focus.y-py,gLakituState.focus.z-rZ
else
return nil
end
local roll=e0~=nil and tonumber(e0.rollScreen)or 0
if nb==now and ch.px==rY and ch.py==py and ch.pz==rZ
and ch.dx==wD and ch.dy==wE and ch.dz==wF and ch.roll==roll then
return ch
end
if forge.lens_from(ch,rY,py,rZ,wD,wE,wF)==nil then return nil end
ch.roll=roll
local a=roll*(forge.PREVIEW_UNROLL or 1)*math.pi/0x8000
ch.rs,ch.rc=math.sin(a),math.cos(a)
nb=now
return ch
end
forge.the_lens=cY
local hn,eb,hX=-1,nil,nil
function forge.lens_coeffs()
local now=get_global_timer~=nil and get_global_timer()or 0
if hn~=now then
local c=OF.util.optional("djui_hud_get_fov_coeff",nil)
if type(c)~="number"or c<=0 then c=1.13 end
hX=(hn==now-1 and eb~=nil)and eb or c
eb,hn=c,now
OF.util.optional("set_fov_shake",nil,1,1,0)
end
return eb,hX
end
function forge.lens_unroll(L,x,y)
if L==nil or(L.roll or 0)==0 then return x,y end
return x*L.rc+y*L.rs,y*L.rc-x*L.rs
end
function forge.lens_from(bz,Hv,py,Hw,i6,lS,i7)
local qs=math.sqrt(i6*i6+lS*lS+i7*i7)
if qs<0.001 then return nil end
bz.dx,bz.dy,bz.dz=i6,lS,i7
i6,lS,i7=i6/qs,lS/qs,i7/qs
local nc,rz=-i7,i6
local wG=math.sqrt(nc*nc+rz*rz)
if wG<0.001 then nc,rz,wG=1,0,1 end
nc,rz=nc/wG,rz/wG
bz.px,bz.py,bz.pz=Hv,py,Hw
bz.fx,bz.fy,bz.fz=i6,lS,i7
bz.rx,bz.rz=nc,rz
bz.ux,bz.uy,bz.uz=-rz*lS,rz*i6-nc*i7,nc*lS
bz.toward=atan2s~=nil and atan2s(-i7,-i6)or 0
local wH=math.sqrt(i6*i6+i7*i7)
bz.tip=math.floor(math.atan(-lS,wH)/(2*math.pi)*0x10000*(forge.PREVIEW_TIP_SIGN or 1))
return bz
end
local pd={}
function forge.prev_lens()
local gG=geo_get_current_camera~=nil and geo_get_current_camera()or nil
if gG==nil or gG.prevPos==nil or gG.prevFocus==nil then return nil end
local skip=gLakituState~=nil and gLakituState.skipCameraInterpolationTimestamp or nil
if skip~=nil and get_global_timer~=nil and skip==get_global_timer()then return nil end
local CM,py,CN=gG.prevPos.x,gG.prevPos.y,gG.prevPos.z
return forge.lens_from(pd,CM,py,CN,gG.prevFocus.x-CM,gG.prevFocus.y-py,gG.prevFocus.z-CN)
end
function forge.preview_where(i8)
if i8.where~=nil then
local ok,x,y,size=pcall(i8.where,i8.whereArg)
if not ok then return nil end
return x,y,size
end
local now=get_global_timer~=nil and get_global_timer()or 0
if forge.preview_stale(i8,now)then return nil end
return i8.x,i8.y,i8.size
end
local function cF(o)
local g=o.header.gfx
g.prevPos.x,g.prevPos.y,g.prevPos.z=g.pos.x,g.pos.y,g.pos.z
g.prevAngle.x,g.prevAngle.y,g.prevAngle.z=g.angle.x,g.angle.y,g.angle.z
g.prevScale.x,g.prevScale.y,g.prevScale.z=g.scale.x,g.scale.y,g.scale.z
local L=cY()
local P=L~=nil and forge.prev_lens()or nil
if P==nil then return end
local dx,dy,dz=g.pos.x-L.px,g.pos.y-L.py,g.pos.z-L.pz
local a=dx*L.rx+dz*L.rz
local b=dx*L.ux+dy*L.uy+dz*L.uz
local c=dx*L.fx+dy*L.fy+dz*L.fz
local now,before=forge.lens_coeffs()
local fC=(before~=nil and before>0)and now/before or 1
if fC~=1 then
a,b=a*fC,b*fC
g.prevScale.x,g.prevScale.y,g.prevScale.z=g.scale.x*fC,g.scale.y*fC,g.scale.z*fC
end
g.prevPos.x=P.px+a*P.rx+b*P.ux+c*P.fx
g.prevPos.y=P.py+b*P.uy+c*P.fy
g.prevPos.z=P.pz+a*P.rz+b*P.uz+c*P.fz
g.prevAngle.x=(g.angle.x+(P.tip-L.tip))%0x10000
g.prevAngle.y=(g.angle.y+(P.toward-L.toward))%0x10000
end
forge.preview_hold_still=cF
local function hide(o)
o.header.gfx.scale.x,o.header.gfx.scale.y,o.header.gfx.scale.z=0,0,0
cF(o)
end
local function nd(fr,x,y,z)
local k=fr.k
x,y,z=(x or 0)*k,(y or 0)*k,(z or 0)*k
return fr.wx+x*fr.c+z*fr.s,fr.wy+y,fr.wz-x*fr.s+z*fr.c
end
function forge.preview_frame(bq,o)
local now=get_global_timer~=nil and get_global_timer()or 0
if bq.frAt==now and bq.fr~=nil then return bq.fr end
bq.frAt=now
local x,y,size=forge.preview_where(bq)
local L=x~=nil and cY()or nil
if L==nil or size==nil or size<=0 or forge.preview_measuring(bq,bq.obj or o,now)then
bq.fr=nil
return nil
end
local fr=bq.frBuf or{}
bq.frBuf=fr
local width,height=bq.sw or 1280,bq.sh or 720
OF.util.line_hole(x,y,size,size,width,height)
local wI=forge.lens_coeffs()
local scale=256*(height/240)*wI
local D=forge.preview_depth()
local wJ=(x+size*0.5-width*0.5)/scale
local tJ=(height*0.5-(y+size*0.5))/scale
wJ,tJ=forge.lens_unroll(L,wJ,tJ)
local nf=size*D/scale
local radius,lift,half,pe,pf,side=forge.preview_fit(bq,bq.obj or o)
local long=not forge.PREVIEW_MEASURE and half~=nil and half>0 and radius>forge.PREVIEW_LONG*half
bq.long=long
local reach=math.max(radius,half or 0)
local k=nf*forge.PREVIEW_FILL*0.5/math.max(reach,0.001)
local wx=L.px+D*(L.fx+L.rx*wJ+L.ux*tJ)
local zQ=L.py+D*(L.fy+L.uy*tJ)
local wz=L.pz+D*(L.fz+L.rz*wJ+L.uz*tJ)
wx,zQ,wz=wx-L.ux*lift*k,zQ-L.uy*lift*k,wz-L.uz*lift*k
if(side or 0)~=0 then wx,wz=wx-L.rx*side*k,wz-L.rz*side*k end
if fr.at~=now then
bq.yaw=((bq.yaw or 0)+forge.PREVIEW_SPIN)%0x10000
fr.at=now
end
local turn=bq.yaw
local look=bq.look
if forge.PREVIEW_COIN[bq.key]or(look~=nil and look.still)then
turn=0
elseif bq.still~=nil then
turn=bq.still
elseif forge.PREVIEW_YAW_FIXED~=nil then
turn=forge.PREVIEW_YAW_FIXED
end
fr.yaw=(L.toward+turn)%0x10000
fr.tip=forge.PREVIEW_FLAT[bq.key]and L.tip%0x10000 or 0
local a=fr.yaw*math.pi/0x8000
fr.s,fr.c=math.sin(a),math.cos(a)
if(pe or 0)~=0 or(pf or 0)~=0 then
wx=wx-(pe*fr.c+pf*fr.s)*k
wz=wz-(-pe*fr.s+pf*fr.c)*k
end
fr.wx,fr.wy,fr.wz,fr.k=wx,zQ,wz,k
fr.x,fr.y,fr.size=x,y,size
bq.fr=fr
return fr
end
local function put(o,x,y,z,Hx,Hy,k,Hz)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.header.gfx.pos.x,o.header.gfx.pos.y,o.header.gfx.pos.z=x,y,z
o.header.gfx.angle.x,o.header.gfx.angle.y,o.header.gfx.angle.z=Hx,Hy,Hz or 0
o.header.gfx.scale.x,o.header.gfx.scale.y,o.header.gfx.scale.z=k,k,k
cF(o)
end
function forge.preview_parts(id)
local yU=id~=nil and ap[id]or nil
return yU~=nil and yU.partObjs or nil
end
function forge.preview_straight(id,zR,zS,zT)
local ng=id~=nil and ap[id]or nil
if ng==nil then return false end
ng.straight,ng.tilt,ng.grow,ng.rise=true,zR or 0,zS,zT
return true
end
local function i9(out,CO,CP,CQ)
local s=math.pi/0x8000
local tK,wK=math.sin((CO or 0)*s),math.cos((CO or 0)*s)
local tL,tM=math.sin((CP or 0)*s),math.cos((CP or 0)*s)
local tN,tO=math.sin((CQ or 0)*s),math.cos((CQ or 0)*s)
out[1],out[2],out[3]=tM*tO+tK*tL*tN,wK*tN,-tL*tO+tK*tM*tN
out[4],out[5],out[6]=-tM*tN+tK*tL*tO,wK*tO,tL*tN+tK*tM*tO
out[7],out[8],out[9]=wK*tL,-tK,wK*tM
return out
end
local nh,ni,nj={},{},{}
local ec={"m00","m01","m02","m03","m10","m11","m12","m13","m20","m21","m22","m23",
"m30","m31","m32","m33"}
function forge.straight_matrix(m,e1,o,L,wL,fr,off,zU)
local width,height=e1.sw or 1280,e1.sh or 720
local scale=256*(height/240)*wL
local D=forge.preview_depth()
local r_=(fr.x+fr.size*0.5-width*0.5)/scale
local ky=(height*0.5-(fr.y+fr.size*0.5))/scale
r_,ky=forge.lens_unroll(L,r_,ky)
local T=i9(nh,e1.tilt or 0,e1.still or 0,0)
local radius,lift,half,tP,tQ,side=forge.preview_fit(e1,e1.obj or o)
local k=(fr.size*D/scale)*forge.PREVIEW_FILL*0.5/math.max(math.max(radius,half or 0),0.001)
local b=forge.boundsOf[e1.model]
if type(b)=="table"and b.x0~=nil and not(e1.look~=nil and e1.look.parts~=nil)then
local zV,zW,zX,b1=math.huge,-math.huge,math.huge,-math.huge
for i=0,7 do
local x=(i&1)==0 and b.x0 or b.x1
local y=(i&2)==0 and b.y0 or b.y1
local z=(i&4)==0 and b.z0 or b.z1
local a,c=x*T[1]+y*T[4]+z*T[7],x*T[2]+y*T[5]+z*T[8]
if a<zV then zV=a end
if a>zW then zW=a end
if c<zX then zX=c end
if c>b1 then b1=c end
end
k=(fr.size*D/scale)*forge.PREVIEW_FILL/math.max(math.max(zW-zV,b1-zX),0.001)
tP,lift,tQ,side=b.cx,b.cy,b.cz,0
end
k=k*(e1.grow or 1)
ky=ky+(e1.rise or 0)*fr.size/scale
local tR,CR,tS,wM,wN,wO=L.rx,0,L.rz,L.ux,L.uy,L.uz
local tT,tU,tV=L.fx,L.fy,L.fz
local CS,CT,CU=r_*tR+ky*wM,ky*wN,r_*tS+ky*wO
local E=i9(ni,zU[1],zU[2],zU[3])
local W=nj
for i=0,2 do
local a=E[i*3+1]*T[1]+E[i*3+2]*T[4]+E[i*3+3]*T[7]
local b=E[i*3+1]*T[2]+E[i*3+2]*T[5]+E[i*3+3]*T[8]
local c=E[i*3+1]*T[3]+E[i*3+2]*T[6]+E[i*3+3]*T[9]
local x,y,z=a*tR+b*wM-c*tT,a*CR+b*wN-c*tU,a*tS+b*wO-c*tV
local d=x*tT+y*tU+z*tV
W[i*3+1],W[i*3+2],W[i*3+3]=x+d*CS,y+d*CT,z+d*CU
end
local function point(zY,py,zZ)
local a=(zY*T[1]+py*T[4]+zZ*T[7])*k
local b=(zY*T[2]+py*T[5]+zZ*T[8])*k
local c=(zY*T[3]+py*T[6]+zZ*T[9])*k
local x,y,z=a*tR+b*wM-c*tT,a*CR+b*wN-c*tU,a*tS+b*wO-c*tV
local d=x*tT+y*tU+z*tV
return x+d*CS,y+d*CT,z+d*CU
end
local HA,my,HB=point(tP or 0,lift or 0,tQ or 0)
local HC,HD,HE=point(off[1]or 0,off[2]or 0,off[3]or 0)
local CV=L.px+D*(tT+r_*tR+ky*wM)-HA+HC-(side or 0)*k*tR
local CW=L.py+D*(tU+ky*wN)-my+HD
local CX=L.pz+D*(tV+r_*tS+ky*wO)-HB+HE-(side or 0)*k*tS
for i=0,2 do
m[ec[i*4+1]],m[ec[i*4+2]],m[ec[i*4+3]]=W[i*3+1],W[i*3+2],W[i*3+3]
m[ec[i*4+4]]=0
end
m.m30,m.m31,m.m32,m.m33=CV,CW,CX,1
return CV,CW,CX,k
end
function forge.straight_put(o,yV,fr,off,CY,CZ)
local L=cY()
if L==nil or o.transform==nil then hide(o)return false end
local now,before=forge.lens_coeffs()
local g=o.header.gfx
local x,y,z,k=forge.straight_matrix(o.transform,yV,o,L,now,fr,off,CY)
local P=forge.prev_lens()
forge.straight_matrix(g.prevThrowMatrix,yV,o,P or L,(P~=nil and before)or now,fr,off,CY)
g.throwMatrix=o.transform
k=k*(CZ or 1)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
g.pos.x,g.pos.y,g.pos.z=x,y,z
g.prevPos.x,g.prevPos.y,g.prevPos.z=x,y,z
g.scale.x,g.scale.y,g.scale.z=k,k,k
g.prevScale.x,g.prevScale.y,g.prevScale.z=k,k,k
return true
end
function forge.preview_place(o)
local gH=forge.previewOf[o]
if gH==nil then return false end
if gH.cardOnly then hide(o)return false end
local fr=forge.preview_frame(gH,o)
if fr==nil then hide(o)return false end
local look=gH.look
if gH.straight then
local placed=forge.straight_put(o,gH,fr,{look~=nil and look.x,look~=nil and look.y,look~=nil and look.z},
{look~=nil and look.pitch or 0,look~=nil and look.yaw or 0,look~=nil and look.roll or 0},
look~=nil and look.scale or 1)
if placed then gH.drawnAt=fr.at end
return placed
end
if forge.PREVIEW_COIN[gH.key]then
o.oAnimState=((tonumber(o.oAnimState)or 0)+1)%8
end
local x,y,z=nd(fr,look~=nil and look.x,look~=nil and look.y,look~=nil and look.z)
put(o,x,y,z,(fr.tip+(look~=nil and look.pitch or 0))%0x10000,(fr.yaw+(look~=nil and look.yaw or 0))%0x10000,
fr.k*(look~=nil and look.scale or 1),look~=nil and look.roll or nil)
gH.drawnAt=fr.at
return true
end
function forge.preview_part_place(o)
local link=forge.previewPartOf[o]
if link==nil then return false end
local qt,part=link.rec,link.part
local fr=forge.preview_frame(qt,qt.obj or o)
if fr==nil then hide(o)return false end
if qt.straight then
return forge.straight_put(o,qt,fr,{part.x,part.y,part.z},{part.pitch or 0,part.yaw or 0,part.roll or 0},
part.scale or 1)
end
local x,y,z=nd(fr,part.x,part.y,part.z)
put(o,x,y,z,part.pitch or 0,(fr.yaw+(part.yaw or 0))%0x10000,fr.k*(part.scale or 1),part.roll)
return true
end
forge.PREVIEW_MEASURE=false
forge.PREVIEW_MEASURE_WAIT=15
function forge.preview_measuring(ce,o,now)
if ce.block or forge.PREVIEW_MEASURE or o==nil or ce.model==nil then return false end
if forge.boundsOf[ce.model]==nil and forge.fit_of(ce.key)~=nil then forge.model_bounds(o,ce.model)end
if forge.fit_of(ce.key)~=nil or forge.PREVIEW_RADIUS[ce.key]~=nil
or forge.PREVIEW_SIZE[ce.key]~=nil then
return false
end
if forge.boundsOf[ce.model]~=nil or gfx_parse==nil or cast_graph_node==nil then return false end
forge.model_bounds(o,ce.model)
if forge.boundsOf[ce.model]~=nil then return false end
if ce.measureFor~=ce.model then ce.measureFor,ce.measureAt=ce.model,now end
return now-(ce.measureAt or now)<forge.PREVIEW_MEASURE_WAIT and now>=(ce.measureAt or now)
end
function forge.preview_fit(C_,o)
local radius,lift,half,HF,HG,side=forge.preview_fit_raw(C_,o)
if forge.PREVIEW_MEASURE then return radius,0,half,0,0,0 end
return radius,lift,half,HF,HG,side or 0
end
function forge.preview_fit_raw(gI,o)
local fit=forge.fit_of(gI.key)
if fit~=nil and forge.PREVIEW_RADIUS[gI.key]==nil then
return fit[1],fit[2],fit[3],fit[4]or 0,fit[5]or 0,fit[6]or 0
end
local size=forge.PREVIEW_SIZE[gI.key]
if forge.preview_swapped(gI.key)then size=nil end
local qu=o~=nil and o.oAnimations~=nil and o.oAnimations~=0
local b=forge.model_bounds(o,gI.model)
if forge.PREVIEW_RADIUS[gI.key]~=nil then
local r=forge.PREVIEW_RADIUS[gI.key]
return r,r,nil,0,0
end
if gI.block and size==nil then
local cell=((OF.spawner or{}).BUILD_CELL)or 200
return cell*0.75,cell*0.5,cell*0.5,0,0
end
if b~=nil and not(qu and size~=nil)then
return b.radius,b.cy,b.half,b.cx,b.cz
end
if size~=nil then return size[1],size[2],b~=nil and not qu and b.half or nil,0,0 end
if gI.block then
local cell=((OF.spawner or{}).BUILD_CELL)or 200
return cell*0.75,cell*0.5,cell*0.5,0,0
end
if b~=nil then return b.radius,b.cy,b.half,b.cx,b.cz end
local r=forge.PREVIEW_DEFAULT_RADIUS
return r,r,nil,0,0
end
forge.PREVIEW_BACK="of_blk_plasterwhite_geo"
forge.PREVIEW_BACK_DEPTH=1.15
forge.previewBackOf={}
forge.previewPartOf=forge.previewPartOf or{}
function forge.preview_back_model()
if forge.previewBackModel~=nil then return forge.previewBackModel or nil end
forge.previewBackModel=false
if OF.util.optional("mod_file_exists",false,"actors/"..forge.PREVIEW_BACK..".bin")then
local id=OF.util.optional("smlua_model_util_get_id",nil,forge.PREVIEW_BACK)
if type(id)=="number"and(E_MODEL_ERROR_MODEL==nil or id~=E_MODEL_ERROR_MODEL)then
forge.previewBackModel=id
end
end
return forge.previewBackModel or nil
end
forge.cardLists=nil
local function mix(a,b,t)return math.floor(a+(b-a)*t+0.5)end
function forge.card_colours(lit)
local look=OF.util.asks(OF.theme,"active")and OF.theme.active()or nil
local ho=look~=nil and look.panel or{r=10,g=10,b=14}
local gold=OF.util.gold()
local mid={mix(ho.r,205,0.55),mix(ho.g,210,0.55),mix(ho.b,225,0.55)}
local edge={mix(ho.r,120,0.22),mix(ho.g,124,0.22),mix(ho.b,140,0.22)}
if lit then
mid={mix(mid[1],gold.r,0.45),mix(mid[2],gold.g,0.45),mix(mid[3],gold.b,0.45)}
edge={mix(edge[1],gold.r,0.25),mix(edge[2],gold.g,0.25),mix(edge[3],gold.b,0.25)}
end
return mid,edge
end
function forge.card_list(lit)
if forge.cardLists==false then return nil end
if forge.cardLists==nil then
forge.cardLists=false
local need={"gfx_create","gfx_get_command","gfx_set_command","vtx_create","vtx_get_vertex"}
for _,name in ipairs(need)do
if type(_G[name])~="function"then return nil end
end
local made={}
for _,which in ipairs({"plain","lit"})do
local C0,qv=pcall(vtx_create,"of_forge_card_vtx_"..which,5)
local C1,tW=pcall(gfx_create,"of_forge_card_dl_"..which,13)
if not C0 or not C1 or qv==nil or tW==nil then return nil end
local spots={{0,100},{-100,0},{100,0},{100,200},{-100,200}}
for i,s in ipairs(spots)do
local v=vtx_get_vertex(qv,i-1)
if v==nil then return nil end
v.x,v.y,v.z,v.flag,v.tu,v.tv,v.a=s[1],s[2],0,0,0,0,255
end
local z2={
{"gsDPPipeSync()"},
{"gsSPClearGeometryMode(G_LIGHTING)"},
{"gsSPClearGeometryMode(G_FOG)"},
{"gsSPClearGeometryMode(G_CULL_BACK)"},
{"gsDPSetCombineMode(G_CC_SHADE, G_CC_SHADE)"},
{"gsSPVertex(%v, %i, 0)",vtx_get_vertex(qv,0),5},
{"gsSP2Triangles(%i, %i, %i, %i, %i, %i, %i, %i)",0,1,2,0,0,2,3,0},
{"gsSP2Triangles(%i, %i, %i, %i, %i, %i, %i, %i)",0,3,4,0,0,4,1,0},
{"gsDPPipeSync()"},
{"gsSPSetGeometryMode(G_LIGHTING)"},
{"gsSPSetGeometryMode(G_CULL_BACK)"},
{"gsDPSetCombineMode(G_CC_SHADE, G_CC_SHADE)"},
{"gsSPEndDisplayList()"},
}
for i,c in ipairs(z2)do
local tX=gfx_get_command(tW,i-1)
if tX==nil or not pcall(gfx_set_command,tX,table.unpack(c))then return nil end
end
made[which]={gfx=tW,vtx=qv}
end
forge.cardLists=made
end
local L=forge.cardLists[lit and"lit"or"plain"]
local mid,edge=forge.card_colours(lit)
local stamp=mid[1]*65536+mid[2]*256+mid[3]+edge[1]*7+edge[2]*11+edge[3]*13
if L.stamp~=stamp then
L.stamp=stamp
for i=0,4 do
local v=vtx_get_vertex(L.vtx,i)
local c=i==0 and mid or edge
if v~=nil then v.r,v.g,v.b=c[1],c[2],c[3]end
end
end
return L.gfx
end
forge.cardNodes=nil
local function lT(o)
if forge.cardNodes~=nil then return forge.cardNodes end
local root=o~=nil and o.header~=nil and o.header.gfx.sharedChild or nil
if root==nil then return nil end
local nodes={}
local function walk(node,depth)
if node==nil or depth>16 then return end
if node.type==GRAPH_NODE_TYPE_DISPLAY_LIST then nodes[#nodes+1]=node end
local first,child,guard=node.children,node.children,0
while child~=nil and guard<32 do
walk(child,depth+1)
child=child.next
guard=guard+1
if child==first then break end
end
end
walk(root,0)
for _,node in ipairs(nodes)do node.hookProcess=1 end
forge.cardNodes=nodes
return nodes
end
function forge.preview_back_want(kQ)
if kQ.backObj~=nil and kQ.backObj.activeFlags~=0 then return true end
kQ.backObj=nil
kQ.backDrawnAt=nil
local model=forge.preview_back_model()
if model==nil then return false end
local o=forge.preview_unpark("card")
if o==nil then
o=cA(model)
if o~=nil then forge.previewSpawns=forge.previewSpawns+1 end
end
if o==nil then return false end
o.oOpacity=255
kQ.backObj=o
forge.previewBackOf[o]=kQ
lT(o)
return true
end
function forge.preview_back_drop(tY,z3)
local o=tY.backObj
tY.backObj=nil
tY.backDrawnAt=nil
if o==nil then return end
forge.previewBackOf[o]=nil
if z3 and OF.util.owns(o)and forge.preview_park("card",o,nil,nil)then return end
if OF.util.owns(o)and obj_mark_for_deletion~=nil then obj_mark_for_deletion(o)end
end
function forge.preview_back_place(o)
local nl=forge.previewBackOf[o]
if nl==nil then return false end
local x,y,size=forge.preview_where(nl)
local L=x~=nil and cY()or nil
if L==nil or size==nil then hide(o)return false end
for _,node in ipairs(forge.cardNodes or{})do node.hookProcess=1 end
local width,height=nl.sw or 1280,nl.sh or 720
OF.util.line_hole(x,y,size,size,width,height)
local wP=forge.lens_coeffs()
local scale=256*(height/240)*wP
local D=forge.preview_depth()*forge.PREVIEW_BACK_DEPTH
local wQ=(x+size*0.5-width*0.5)/scale
local tZ=(height*0.5-(y+size*0.5))/scale
wQ,tZ=forge.lens_unroll(L,wQ,tZ)
local cell=((OF.spawner or{}).BUILD_CELL)or 200
local k=(size+2)*D/scale/cell
local wR=L.px+D*(L.fx+L.rx*wQ+L.ux*tZ)
local wS=L.py+D*(L.fy+L.uy*tZ)
local wT=L.pz+D*(L.fz+L.rz*wQ+L.uz*tZ)
local C2,z4=forge.lens_unroll(L,0,1)
local HJ,HK,HL=L.rx*C2+L.ux*z4,L.uy*z4,L.rz*C2+L.uz*z4
wR,wS,wT=wR-HJ*cell*0.5*k,wS-HK*cell*0.5*k,wT-HL*cell*0.5*k
o.oPosX,o.oPosY,o.oPosZ=wR,wS,wT
o.header.gfx.pos.x,o.header.gfx.pos.y,o.header.gfx.pos.z=wR,wS,wT
local t0=(forge.PREVIEW_ROLL_SIGN or-1)*(L.roll or 0)
o.header.gfx.angle.x,o.header.gfx.angle.y,o.header.gfx.angle.z=L.tip%0x10000,L.toward%0x10000,t0%0x10000
o.header.gfx.scale.x,o.header.gfx.scale.y,o.header.gfx.scale.z=k,k,k*0.02
cF(o)
nl.backDrawnAt=get_global_timer~=nil and get_global_timer()or 0
return true
end
if type(hook_event)=="function"and HOOK_ON_OBJECT_RENDER~=nil then
hook_event(HOOK_ON_OBJECT_RENDER,function(o)
if o==nil then return end
if forge.previewOf[o]~=nil then forge.preview_place(o)
elseif forge.previewPartOf[o]~=nil then forge.preview_part_place(o)
elseif forge.previewBackOf[o]~=nil then forge.preview_back_place(o)end
end,{group="FREE",lend="of_forge.lua",route="other"})
end
forge.cardStash={}
if type(hook_event)=="function"and HOOK_BEFORE_GEO_PROCESS~=nil and HOOK_ON_GEO_PROCESS~=nil then
hook_event(HOOK_BEFORE_GEO_PROCESS,function(node)
local nodes=forge.cardNodes
if nodes==nil or node==nil or geo_get_current_object==nil then return end
local o=geo_get_current_object()
local yW=o~=nil and forge.previewBackOf[o]or nil
if yW==nil or not forge.GN_HAS_DISPLAY_LIST[node.type or-1]then return end
local ja=cast_graph_node(node)
if ja==nil or ja.displayList==nil then return end
local list=forge.card_list(yW.lit==true)
if list==nil then return end
forge.cardStash[node]={ja,ja.displayList}
ja.displayList=list
end,{group="FREE",lend="of_forge.lua",busyOf={forge,"previewBackOf"}})
hook_event(HOOK_ON_GEO_PROCESS,function(node)
local s=node~=nil and forge.cardStash[node]or nil
if s==nil then return end
s[1].displayList=s[2]
forge.cardStash[node]=nil
end,{group="FREE",lend="of_forge.lua",busyOf={forge,"cardStash"}})
end
end
function forge.inventory_open()
if not forge.open then return false,"Switch the Forge on first."end
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local panel=OF.panel
if panel==nil or type(panel.show)~="function"then return false,"The mod menu is not loaded."end
if forge.build_on then forge.build_toggle()end
forge.pick_blocks=false
forge.slotEdit=nil
if not panel.open then panel.show()end
if not panel.open then return false end
if OF.pickgrid~=nil then
OF.pickgrid.fromGame=true
OF.pickgrid.S=nil
end
panel.go("forgepick")
return true
end
function forge.blocks_open()
local ok,why=forge.inventory_open()
if not ok then return ok,why end
forge.pick_blocks=true
if OF.pickgrid~=nil then OF.pickgrid.S=nil end
return true
end
function forge.grid_x(m,input)
if m==nil or input==nil or forge.held~=nil then return false end
if not OF.util.has_flag(input.down,R_TRIG)or OF.util.has_flag(input.down,L_TRIG)then return false end
local tool=forge.current_tool()
if tool~="build"and tool~="paint"and tool~="things"then return false end
if not forge.x_pressed(m)then return false end
OF.input.take(m,X_BUTTON or 0x0040)
if tool=="things"then
OF.util.report(forge.inventory_open())
else
OF.util.report(forge.blocks_open())
end
if OF.pickgrid~=nil then OF.pickgrid.waitX=true end
return true
end
function forge.inventory_shown()
return OF.util.asks(OF.pickgrid,"takes")and OF.pickgrid.takes(OF.panel)or false
end
function forge.draw_slot(key,x,y,size,qw,id,back,where,pg,still,cut)
if key==nil then return false end
if id~=nil and not still and type(forge.preview_want)=="function"
and forge.preview_want(id,key,x,y,size,back,where,pg)then
if not forge.preview_ready(id)then forge.slot_picture(key,x,y,size,qw,cut)end
return true
end
return forge.slot_picture(key,x,y,size,qw,cut)
end
forge.STAND_IN_TONE={
EN={214,92,72},BO={156,96,214},EO={200,70,96},IT={236,190,70},
CA={226,140,64},RI={82,150,230},BL={150,160,176},TH={70,182,170},
}
forge.standInMark={}
function forge.slot_picture(key,x,y,size,dn,cut)
if key==nil or size==nil or size<=4 then return false end
local index,r0=forge.block_slot_pick(key)
if index~=nil then
local entry=((OF.spawner or{}).BUILD_LIST or{})[index]
local z5=OF.panel~=nil and type(OF.panel.texture_info)=="function"
and OF.panel.texture_info(forge.picture_name(entry))or nil
return forge.draw_shape_picture(forge.shape_of(entry),x,y,size,z5,dn,r0==true)
end
if type(djui_hud_render_rect)~="function"then return false end
local entry=OF.util.asks(OF.spawner,"find")and OF.spawner.find(key)or nil
if entry==nil then return false end
local mark=forge.standInMark[key]
if mark==nil then
local name=tostring(OF.util.asks(OF.lang,"t")and OF.lang.t(entry.name or key)or entry.name or key)
local words={}
for w in name:gmatch("%S+")do
w=w:gsub("[^%w]","")
if w~=""then words[#words+1]=w end
end
if#words>=2 then
mark=string.upper(words[1]:sub(1,1))..string.upper(words[2]:sub(1,1))
elseif#words==1 then
mark=string.upper(words[1]:sub(1,1))..string.lower(words[1]:sub(2,2))
else
mark="?"
end
local about=OF.util.asks(OF.forgecat,"of")and OF.forgecat.of(key)or nil
local z6=about~=nil and about.body or nil
forge.standInMark[key]={mark,forge.STAND_IN_TONE[z6 or""]or forge.STAND_IN_TONE.TH}
mark=forge.standInMark[key]
end
dn=math.max(0,math.min(255,math.floor((dn or 255)+0.5)))
local hp=mark[2]
local sr,C3,C4=6,7,12
if OF.hud~=nil and type(OF.hud.colour)=="function"then sr,C3,C4=OF.hud.colour("shade")end
djui_hud_set_color(sr,C3,C4,dn)
djui_hud_render_rect(x,y,size,size)
local iI=6
for i=0,iI-1 do
local t=(i+1)/iI
djui_hud_set_color(hp[1],hp[2],hp[3],math.floor(dn*(0.06+0.22*t*t)))
djui_hud_render_rect(x,y+size*i/iI,size,size/iI+0.5)
end
local t=math.max(1,size*0.035)
djui_hud_set_color(hp[1],hp[2],hp[3],dn)
djui_hud_render_rect(x,y+size-t*2,size,t*2)
djui_hud_set_color(255,255,255,math.floor(dn*0.16))
djui_hud_render_rect(x,y,size,t)
djui_hud_render_rect(x,y,t,size)
djui_hud_render_rect(x+size-t,y,t,size)
if cut then return true end
local scale=size/54
local w=OF.util.width(mark[1],scale)
OF.util.text(mark[1],x+(size-w)*0.5,y+size*0.5-16*scale-t,scale,255,255,255,
math.floor(dn*0.92))
return true
end
function forge.step_hotbar(step)
return forge.step_inventory(step)
end
function forge.slot_name(index)
local key=forge.bar[index]
if key==nil then return nil end
if not OF.util.asks(OF.spawner,"find")then return nil end
local entry=OF.spawner.find(key)
return entry~=nil and entry.name or nil
end
forge.PACKET_AT="forgeat"
forge.atSeen={}
forge.STAMP_AHEAD=9000
function forge.stamp_sane(q,g)
q=tonumber(q)
if q==nil or q~=q or q<0 or q~=math.floor(q)then return false end
local clock=math.floor(tonumber(OF.util.optional("get_network_area_timer",0))or 0)
if q>clock+forge.STAMP_AHEAD then return false end
if g~=nil then
g=tonumber(g)
if g==nil or g~=math.floor(g)or g<0 or g>=MAX_PLAYERS then return false end
end
return true
end
function forge.place_number(v)
v=tonumber(v)
return v~=nil and v==v and v>-1e7 and v<1e7
end
function forge.seat_rows_here(i)
if i==0 then return true end
local t1,mine=gNetworkPlayers[i],gNetworkPlayers[0]
if t1==nil or mine==nil or not t1.connected then return true end
return t1.currLevelNum==mine.currLevelNum and t1.currAreaIndex==mine.currAreaIndex
and(t1.currActNum or 0)==(mine.currActNum or 0)
end
function forge.at_newer(id,q,g)
local seen=forge.atSeen[id]
if seen==nil then return true end
if q~=seen.q then return q>seen.q end
return g>seen.g
end
forge.editSeen={pipe={},mover={}}
function forge.edit_stamp(kind,id)
local seen=forge.editSeen[kind]
local me=gNetworkPlayers[0]~=nil and gNetworkPlayers[0].globalIndex or 0
local clock=math.floor(tonumber(OF.util.optional("get_network_area_timer",0))or 0)
local was=seen[id]
local q=math.max((was~=nil and was.q or 0)+1,clock)
seen[id]={q=q,g=me}
return q,me
end
function forge.edit_newer(kind,id,q,g)
if q~=nil and not forge.stamp_sane(q,g)then return false end
q,g=tonumber(q),tonumber(g)or-1
if q==nil then return true end
local was=forge.editSeen[kind][id]
if was==nil then return true end
if q~=was.q then return q>was.q end
return g>=was.g
end
function forge.edit_note(kind,id,q,g)
q=tonumber(q)
if q~=nil then forge.editSeen[kind][id]={q=q,g=tonumber(g)or-1}end
end
forge.room_forgets={}
forge.roomAt={level=nil,area=nil}
function forge.room_forget(ph)
local wU=gNetworkPlayers[0]
forge.roomAt.level=wU~=nil and wU.currLevelNum or nil
forge.roomAt.area=wU~=nil and wU.currAreaIndex or nil
for _,fn in ipairs(forge.room_forgets)do fn(ph)end
end
hook_event(HOOK_ON_LEVEL_INIT,function()
forge.room_forget()
if forge.aim_forget~=nil then forge.aim_forget()end
end,{group="FREE",lend="of_forge.lua"})
OF.areaForgets=OF.areaForgets or{}
OF.areaForgets["forge area"]=function()forge.room_forget(true)end
forge.room_forgets[#forge.room_forgets+1]=function()
forge.atSeen={}
if forge.at_forget~=nil then forge.at_forget()end
forge.editSeen={pipe={},mover={}}
forge.sizeShown={}
if forge.ghost~=nil then
forge.ghost.obj,forge.ghost.model,forge.ghost.key,forge.ghost.dressed=nil,nil,nil,nil
forge.ghost.hooked,forge.ghost.stash={},{}
forge.ghost.parts,forge.ghost.mine=nil,{}
if forge.ghost_free_wrappers~=nil then forge.ghost_free_wrappers()end
end
forge.previewOf={}
if type(forge.preview_forget)=="function"then forge.preview_forget()end
end
function forge.publish_at(object,key)
if object==nil or object.oSyncID==nil or object.oSyncID==0 then return false end
local at=bX(key)
if at==nil and OF.util.asks(OF.spawner,"is_building")
and OF.spawner.is_building(key)then
at=0
end
if at==nil and OF.util.asks(OF.spawner,"is_mover")and OF.spawner.is_mover(key)then
at=-1
end
if at==nil then return false end
local id=object.oSyncID
local seen=forge.atSeen[id]
local me=gNetworkPlayers[0]~=nil and gNetworkPlayers[0].globalIndex or 0
local clock=OF.util.optional("get_network_area_timer",0)
clock=math.floor(tonumber(clock)or 0)
local q=math.max((seen~=nil and seen.q or 0)+1,clock)
forge.atSeen[id]={q=q,g=me}
local r1=gNetworkPlayers[0]
local C5,py,C6=object.oPosX,object.oPosY,object.oPosZ
if OF.util.asks(OF.spawner,"path_home")then
local C7,HM,HN=OF.spawner.path_home(object)
if C7~=nil then C5,py,C6=C7,HM,HN end
end
OF.util.send_room({ofp=forge.PACKET_AT,at=at,id=id,q=q,g=me,
l=r1~=nil and r1.currLevelNum or nil,a=r1~=nil and r1.currAreaIndex or nil,
c=r1~=nil and(r1.currActNum or 0)or nil,
x=C5,y=py,z=C6,
fyaw=tonumber(object.oFaceAngleYaw)or 0,
myaw=tonumber(object.oMoveAngleYaw)or 0,
fp=math.floor(tonumber(object.oFaceAnglePitch)or 0),
fr=(tonumber(object.oFaceAngleRoll)or 0)~=0 and math.floor(tonumber(object.oFaceAngleRoll))or nil,
fg=forge.thingGrav[object]})
return true
end
function forge.apply_at(data)
if type(data)~="table"then return false end
local spawn=forge.row_of_at((OF.spawner or{}).LIST or{},tonumber(data.at)or-1)
if tonumber(data.at)==0 and(OF.spawner or{}).BLOCK~=nil then
spawn={bhv=OF.spawner.BLOCK,key="block"}
end
if tonumber(data.at)==-1 and(OF.spawner or{}).MOVER~=nil then
spawn={bhv=OF.spawner.MOVER,key="mover"}
end
if spawn==nil then return false end
if data.l~=nil then
local wV=gNetworkPlayers[0]
if wV==nil or tonumber(data.l)~=wV.currLevelNum or tonumber(data.a)~=wV.currAreaIndex
or(tonumber(data.c)or 0)~=(wV.currActNum or 0)then
return true
end
end
local id=tonumber(data.id)
if id==nil or id~=math.floor(id)or id<=0 then return true end
if data.q~=nil and not forge.stamp_sane(data.q,data.g)then return true end
if not(forge.place_number(data.x)and forge.place_number(data.y)and forge.place_number(data.z))
or(data.fyaw~=nil and not forge.place_number(data.fyaw))
or(data.myaw~=nil and not forge.place_number(data.myaw))
or(data.fp~=nil and not forge.place_number(data.fp))
or(data.fr~=nil and not forge.place_number(data.fr))
or(data.fg~=nil and forge.grav_word(data.fg)==nil)then
return true
end
local q,g=tonumber(data.q),tonumber(data.g)or-1
if q~=nil and not forge.at_newer(id,q,g)then return true end
local object=aW(spawn.bhv)[id]
if object==nil or object.activeFlags==0 then return false end
if not OF.util.has_flag(tonumber(object.coopFlags)or 0,
COOP_OBJ_FLAG_NETWORK or 0x1)
and not(forge.keep_given~=nil and forge.keep_given(object.oSyncID))then
return true
end
local x,y,z=tonumber(data.x),tonumber(data.y),tonumber(data.z)
if x==nil or y==nil or z==nil then return false end
local jb=math.floor(tonumber(data.fyaw)or 0)
local z7=math.floor(tonumber(data.myaw)or jb)
local jc=tonumber(object.oFaceAngleYaw)or 0
local C8,os=coss(jc),sins(jc)
local C9,Da=coss(jb),sins(jb)
local kinds=OF.util.asks(OF.spawner,"followers")and OF.spawner.followers(spawn.key)or nil
local moved={}
if kinds~=nil and OF.util.binding("obj_get_first_with_behavior_id")~=nil then
for _,bhv in ipairs(kinds)do
local child=obj_get_first_with_behavior_id(bhv)
local guard=0
while child~=nil and guard<ay do
if child.parentObj==object and child~=object and child.activeFlags~=0 then
local dx,dz=child.oPosX-object.oPosX,child.oPosZ-object.oPosZ
local HO,HP=dx*C8-dz*os,dx*os+dz*C8
table.insert(moved,{object=child,rx=HO,rz=HP,
ry=child.oPosY-object.oPosY,
yaw=(tonumber(child.oMoveAngleYaw)or 0)-jc})
end
child=obj_get_next_with_same_behavior_id(child)
guard=guard+1
end
end
end
if q~=nil then forge.atSeen[id]={q=q,g=g}end
object.oPosX,object.oPosY,object.oPosZ=x,y,z
object.oHomeX,object.oHomeY,object.oHomeZ=x,y,z
object.oFaceAngleYaw=jb
object.oMoveAngleYaw=z7
OF.spawner.wake(object)
if tonumber(data.fp)~=nil then object.oFaceAnglePitch=math.floor(tonumber(data.fp))%0x10000 end
if tonumber(data.fr)~=nil then object.oFaceAngleRoll=math.floor(tonumber(data.fr))%0x10000 end
forge.thingGrav[object]=forge.grav_word(data.fg)
forge.thingGravKey[object]=forge.thingGrav[object]~=nil and spawn.key or nil
if forge.thingGrav[object]~=nil and forge.grav_kind(object)~=nil then
local st=forge.gravWalk[object]
if st==nil then forge.gravWalk[object]={x=x,y=y,z=z,fell=0}
else st.x,st.y,st.z=x,y,z end
end
OF.util.optional("obj_update_gfx_pos_and_angle",nil,object)
for _,ed in ipairs(moved)do
local child=ed.object
child.oPosX=x+ed.rx*C9+ed.rz*Da
child.oPosY=y+ed.ry
child.oPosZ=z-ed.rx*Da+ed.rz*C9
child.oHomeX,child.oHomeY,child.oHomeZ=child.oPosX,child.oPosY,child.oPosZ
local e2=(jb+ed.yaw)%0x10000
if e2>=0x8000 then e2=e2-0x10000 end
child.oMoveAngleYaw=e2
child.oFaceAngleYaw=e2
OF.spawner.wake(child)
OF.util.optional("obj_update_gfx_pos_and_angle",nil,child)
end
return true
end
forge.AT_PENDING_MOST=64
local bA={}
function forge.at_pending()return#bA end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)
if type(data)~="table"or data.ofp~=forge.PACKET_AT then return end
if not forge.apply_at(data)then
if#bA>=forge.AT_PENDING_MOST then table.remove(bA,1)end
table.insert(bA,{data=data,left=150})
end
end,{group="FREE",lend="of_forge.lua"})
function forge.at_forget()bA={}end
hook_event(HOOK_UPDATE,function()
if forge.at_pending()==0 then return end
local keep={}
for _,wait in ipairs(bA)do
wait.left=wait.left-1
if not forge.apply_at(wait.data)and wait.left>0 then
table.insert(keep,wait)
end
end
bA=keep
end,{group="FREE",lend="of_forge.lua"})
forge.PACKET_GONE="fgone"
forge.GONE_PART=60
forge.GONE_TEXT=250
forge.GONE_RECENT=40
forge.GONE_WAIT=30
forge.GONE_HIDE=15
forge.goneAt={}
forge.born={}
do
local aT={}
local bn={}
local ee=nil
local dV
forge.goneApplying=false
local function aM()
return get_global_timer~=nil and get_global_timer()or 0
end
local function t2(key)
local at=bX(key)
if at==nil and OF.util.asks(OF.spawner,"is_building")and OF.spawner.is_building(key)then
at=0
end
return at
end
function forge.gone_recent(id)
local at=id~=nil and forge.goneAt[id]or nil
if at==nil then return false end
local age=aM()-at
if age<0 or age>forge.GONE_RECENT then
forge.goneAt[id]=nil
return false
end
return true
end
function forge.note_gone(object,key)
if forge.goneApplying or object==nil or object.activeFlags==0 then return false end
local id=math.floor(tonumber(object.oSyncID)or 0)
if id<=0 then return false end
forge.goneAt[id]=aM()
local at=t2(key)
if at==nil and OF.spawner~=nil and OF.spawner.BLOCK~=nil
and obj_has_behavior_id~=nil and obj_has_behavior_id(object,OF.spawner.BLOCK)~=0 then
at=0
end
if at==nil then return false end
aT[#aT+1]=at..":"..id
bn[#bn+1]={pair=at..":"..id,at=aM()}
if#aT>=forge.GONE_PART then forge.gone_flush()end
return true
end
function forge.gone_repeat()
local now=aM()
local keep={}
for _,g in ipairs(bn)do
if now-g.at<=forge.GONE_RECENT and now>=g.at then
keep[#keep+1]=g
aT[#aT+1]=g.pair
end
end
bn=keep
end
function forge.area_count()
local n=0
for i=1,MAX_PLAYERS-1 do
if OF.groups.beside(i)then n=n+1 end
end
return n
end
function forge.gone_flush()
if#aT==0 then return 0 end
local r2=gNetworkPlayers[0]
local pi=0
local level,area,Db=r2~=nil and r2.currLevelNum or 0,r2~=nil and r2.currAreaIndex or 0,
r2~=nil and(r2.currActNum or 0)or 0
while#aT>0 do
local part,length={},0
while#aT>0 and#part<forge.GONE_PART do
local pair=aT[1]
if#part>0 and length+1+#pair>forge.GONE_TEXT then break end
length=length+#pair+(#part>0 and 1 or 0)
part[#part+1]=table.remove(aT,1)
end
OF.util.send_all({ofp=forge.PACKET_GONE,l=level,a=area,c=Db,d=table.concat(part,",")})
pi=pi+1
end
return pi
end
local a_={}
local bf={}
local bF={}
function forge.tombstone(o,key)
if o==nil or o.activeFlags==0 then return false end
forge.note_gone(o,key)
if OF.arena~=nil and type(OF.arena.hush)=="function"then OF.arena.hush(o)end
o.oPosY=-20000
o.oHomeY=-20000
OF.spawner.wake(o)
if OF.util.asks(OF.spawner,"block_changed")then OF.spawner.block_changed(o)end
bF[o]={left=forge.GONE_RECENT,id=math.floor(tonumber(o.oSyncID)or 0)}
return true
end
local function hY(list,iJ,at,id,t3)
local spawn=forge.row_of_at(list,at)
if at==0 and(OF.spawner or{}).BLOCK~=nil then spawn={bhv=OF.spawner.BLOCK}end
if spawn==nil or spawn.bhv==nil or id==nil or id<=0 then return nil end
if iJ[spawn.bhv]==nil then iJ[spawn.bhv]=aW(spawn.bhv)end
local o=iJ[spawn.bhv][id]
if o==nil or o.activeFlags==0 then return false end
if not OF.util.has_flag(tonumber(o.coopFlags)or 0,COOP_OBJ_FLAG_NETWORK or 0x1)
and not(forge.keep_given~=nil and forge.keep_given(id))then
return nil
end
if forge.held==o then forge.held,forge.heldKey=nil,nil end
forge.goneApplying=true
local ok=true
if not t3 and OF.util.optional("sync_object_is_initialized",false,id)==true
and OF.arena~=nil and type(OF.arena.hush)=="function"then
ok=pcall(OF.arena.hush,o)
if ok then bf[o]={id=id,left=forge.GONE_HIDE}end
else
ok=pcall(OF.spawner.take_down,o,spawn.key)
end
forge.goneApplying=false
if not ok then obj_mark_for_deletion(o)end
iJ[spawn.bhv][id]=nil
if forge.keep_forget_given~=nil then forge.keep_forget_given(id)end
return true
end
function forge.apply_gone(data)
if type(data)~="table"or type(data.d)~="string"then return 0 end
local wW=gNetworkPlayers[0]
if wW==nil or tonumber(data.l)~=wW.currLevelNum or tonumber(data.a)~=wW.currAreaIndex
or tonumber(data.c)~=(wW.currActNum or 0)then
return 0
end
local list=(OF.spawner or{}).LIST or{}
local wX,pj={},0
for at,id in string.gmatch(data.d,"(%d+):(%d+)")do
local t4=hY(list,wX,tonumber(at),tonumber(id))
if t4==true then
pj=pj+1
elseif t4==false then
local key=at..":"..id
local w=a_[key]
if w==nil then a_[key]={n=1,left=forge.GONE_WAIT}
else w.n,w.left=w.n+1,forge.GONE_WAIT end
end
end
return pj
end
function forge.gone_wait_tick()
local e3=0
for o,t in pairs(bF)do
if o.activeFlags==0 or(t.id>0 and o.oSyncID~=t.id)then
bF[o]=nil
elseif t.left<=1 then
bF[o]=nil
if t.id>0 then forge.goneAt[t.id]=aM()end
obj_mark_for_deletion(o)
else
t.left=t.left-1
end
end
for o,h in pairs(bf)do
h.left=h.left-1
if o.activeFlags==0 then
bf[o]=nil
elseif o.oSyncID~=h.id then
bf[o]=nil
if math.floor(tonumber(o.oSyncID)or 0)==0 and OF.arena~=nil
and OF.util.asks(OF.arena,"is_hushed")and OF.arena.is_hushed(o)then
obj_mark_for_deletion(o)
e3=e3+1
end
elseif h.left<=0 then
bf[o]=nil
obj_mark_for_deletion(o)
e3=e3+1
end
end
if next(a_)==nil then return e3 end
local list=(OF.spawner or{}).LIST or{}
local wY={}
for pair,w in pairs(a_)do
local at,id=string.match(pair,"^(%d+):(%d+)$")
local t5=hY(list,wY,tonumber(at),tonumber(id),true)
if t5==true then
e3=e3+1
w.n=w.n-1
end
w.left=w.left-1
if t5==nil or w.n<=0 or w.left<=0 then a_[pair]=nil end
end
return e3
end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)
if data==nil or data.ofp~=forge.PACKET_GONE then return end
forge.apply_gone(data)
end,{group="FREE",lend="of_forge.lua"})
forge.areaCounts=0
hook_event(HOOK_UPDATE,function()
local t6=forge.bornLast~=nil and get_global_timer()-forge.bornLast<=forge.GONE_RECENT+forge.GONE_WAIT
local z8=#bn==0 and dV==nil and not t6
if z8 then
if forge.bornLast~=nil then forge.born,forge.bornLast={},nil end
ee=nil
else
forge.areaCounts=forge.areaCounts+1
local here=forge.area_count()
if ee~=nil and here>ee then
forge.gone_repeat()
dV=aM()+forge.GONE_WAIT
end
ee=here
end
if dV and aM()>=dV then
dV=nil
forge.born_repeat()
end
if#bn>0 and aM()-bn[#bn].at>forge.GONE_RECENT then bn={}end
if#aT>0 then forge.gone_flush()end
if next(a_)~=nil or next(bf)~=nil or next(bF)~=nil then
forge.gone_wait_tick()
end
end,{group="FREE",lend="of_forge.lua"})
forge.room_forgets[#forge.room_forgets+1]=function()
aT={}
bn={}
a_={}
bf={}
bF={}
forge.goneAt={}
forge.born={}
end
end
function forge.drop()
if forge.held==nil then return false end
forge.heldLift=0
if forge.gizmo~=nil then forge.gizmo.drag=nil end
local kept=forge.heldKeep==forge.held
forge.heldKeep=nil
if not kept and not forge.foreign_held()and ai(forge.held)then
local key=forge.heldKey or forge.block_key(forge.held)
local lU=forge.block_extra(key)
local have=forge.stretch_of(forge.held)
local n=lU~=nil and lU.w or 1
local same=(have==nil and n==1)
or(have~=nil and have.w==n and have.h==n and have.d==n)
if not same and key~=nil then
local held=forge.held
forge.held=nil
forge.heldKey=nil
forge.swap_blocks({{object=held,key=key,extra=lU or false}})
OF.sounds.ui("select",OF.sounds.PICK)
return true
end
end
if not forge.foreign_held()then
forge.publish_at(forge.held,forge.heldKey)
end
local lV=forge.foreign_held()
forge.held=nil
forge.heldKey=nil
if lV then forge.publish_moved()end
OF.sounds.ui("select",OF.sounds.PICK)
return true
end
forge.TURN_SEND_EVERY=6
forge.turning=nil
function forge.turn_placed(o,qx)
if o==nil or o.activeFlags==0 or(qx or 0)==0 then return false end
local entry=dm(o)
if entry==nil or ai(o)then return false end
if not aH(o)then
local now=get_global_timer~=nil and get_global_timer()or 0
if(forge.turnRefusedAt or-1000)+90<now then
forge.turnRefusedAt=now
OF.notify.show("That one belongs to whoever placed it","warn",3)
end
return false
end
local yaw=((tonumber(o.oFaceAngleYaw)or 0)+qx)%0x10000
OF.spawner.face(o,yaw)
local t=forge.turning
if t==nil or t.o~=o then
if t~=nil then forge.turn_settle()end
t={o=o,key=entry.key,n=0}
forge.turning=t
end
t.n,t.idle=t.n+1,0
if t.n%forge.TURN_SEND_EVERY==1 then forge.publish_at(o,entry.key)end
return true
end
function forge.turn_settle()
local t=forge.turning
forge.turning=nil
if t==nil or t.o==nil or t.o.activeFlags==0 then return false end
return forge.publish_at(t.o,t.key)
end
function forge.forget_kind()
if forge.in_hand()==nil then return false end
forge.set_slot(nil)
OF.sounds.ui("back",OF.sounds.BACK)
return true
end
function forge.kind_name()
return forge.slot_name(forge.slot)
end
function forge.load_slot(key)
if key==nil then return false,"Nothing was chosen."end
if not forge.open then
local ok,why=forge.toggle()
if not ok then return false,why end
end
if forge.held~=nil and type(forge.drop)=="function"then forge.drop()end
forge.set_slot(key)
forge.sync_slot_mode()
local entry=OF.util.asks(OF.spawner,"find")and OF.spawner.find(key)or nil
if entry~=nil and entry.name~=nil then
OF.notify.show("@ in hand - B places it","info",3,OF.lang.t(entry.name))
end
return true
end
function forge.move_thing(o,x,y,z,yaw,key)
if o==nil or o.activeFlags==0 then return false end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oHomeX,o.oHomeY,o.oHomeZ=x,y,z
OF.spawner.wake(o)
if yaw~=nil then
o.oFaceAngleYaw=yaw
o.oMoveAngleYaw=OF.util.asks(OF.spawner,"move_yaw")and OF.spawner.move_yaw(o,yaw)or yaw
end
local qy=o.header~=nil and o.header.gfx or nil
if qy~=nil then qy.pos.x,qy.pos.y,qy.pos.z=x,y,z end
local id=o.oSyncID
if type(id)~="number"or id==0 then return true end
if key~=nil then forge.publish_at(o,key)end
local mine=OF.util.optional("sync_object_is_owned_locally",false,id)==true
if mine then OF.util.optional("network_send_object",nil,o,true)end
return mine
end
function forge.place_now(key,pk)
local v=forge.ghostVerdict
local at=nil
if v~=nil and v.ok and v.x~=nil and forge.ghost~=nil and forge.ghost.key==key then
at={x=v.x,y=v.y,z=v.z}
end
forge.placingNow=true
local placed,ok,why=pcall(forge.place,key,pk,at)
forge.placingNow=false
if not placed then error(ok)end
if not ok then return ok,why end
if forge.held~=nil and at~=nil and v.yaw~=nil and OF.util.asks(OF.spawner,"face")then
OF.spawner.face(forge.held,v.yaw)
if forge.thingGrav[forge.held]~=nil then
forge.stand_in_frame(forge.held,key,forge.thingGrav[forge.held],v.yaw,0)
elseif OF.util.on_planet()then
forge.stand_on_planet(forge.held,key,v.yaw,0)
end
end
if forge.held~=nil then forge.drop()end
return true
end
forge.thingGrav=forge.thingGrav or setmetatable({},{__mode="k"})
forge.thingGravKey=forge.thingGravKey or setmetatable({},{__mode="k"})
function forge.grav_word(v)
local f=math.tointeger(tonumber(v))
if f==nil or f<1 or f>5 then return nil end
return f
end
forge.GRAV_REPEAT_MOST=24
function forge.grav_repeat()
local n=0
for o,key in pairs(forge.thingGravKey)do
if o.activeFlags~=0 and forge.thingGrav[o]~=nil and n<forge.GRAV_REPEAT_MOST then
if forge.publish_at(o,key)then n=n+1 end
end
end
return n
end
forge.GRAV_REPEAT_SETTLED=90
forge.gravHere=forge.gravHere or{}
function forge.grav_repeater(clock)
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me==nil then return false end
local here,best={},nil
for i=0,(MAX_PLAYERS or 16)-1 do
local r3=gNetworkPlayers[i]
if r3~=nil and r3.connected and r3.currLevelNum==me.currLevelNum and r3.currAreaIndex==me.currAreaIndex
and(r3.currActNum or 0)==(me.currActNum or 0)then
local t7=r3.globalIndex
here[t7]=forge.gravHere[t7]or clock
if clock-here[t7]>=forge.GRAV_REPEAT_SETTLED and(best==nil or t7<best)then best=t7 end
end
end
forge.gravHere=here
return best~=nil and best==me.globalIndex
end
do
local seen,clock=nil,0
hook_event(HOOK_UPDATE,function()
if next(forge.thingGravKey)==nil then seen=nil return end
clock=clock+1
local mine=forge.grav_repeater(clock)
local here=forge.area_count()
if seen~=nil and here>seen and mine then forge.grav_repeat()end
seen=here
end,{group="FREE",lend="of_forge.lua"})
end
function forge.stand_in_frame(object,key,kR,yaw,pitch)
if object==nil or kR==nil or kR==0 or OF.gravaxes==nil or not OF.gravaxes.valid(kR)then return false end
if forge.grav_kind(object)~=nil then return forge.stand_walker(object,key,kR,yaw)end
local A=OF.gravaxes.AXES[kR]
local p,y,r=OF.gravaxes.world_euler(A[1],A[2],A[3],pitch or object.oFaceAnglePitch or 0,
yaw or object.oFaceAngleYaw or 0,0)
object.oFaceAnglePitch,object.oFaceAngleYaw,object.oFaceAngleRoll=p,y,r
object.oMoveAngleYaw=OF.util.asks(OF.spawner,"move_yaw")and OF.spawner.move_yaw(object,y)or y
local nm=object.header~=nil and object.header.gfx or nil
if nm~=nil and nm.angle~=nil then nm.angle.x,nm.angle.y,nm.angle.z=p,y,r end
forge.thingGrav[object]=kR
if key~=nil then forge.thingGravKey[object]=key end
if key~=nil then forge.publish_at(object,key)end
return true
end
forge.thingPlanet=forge.thingPlanet or setmetatable({},{__mode="k"})
function forge.stand_on_planet(object,key,yaw,pitch)
if object==nil or not OF.util.on_planet()then return false end
local p,y,r=OF.util.lean_angles(0,pitch or object.oFaceAnglePitch or 0,yaw or object.oFaceAngleYaw or 0,0)
object.oFaceAnglePitch,object.oFaceAngleYaw,object.oFaceAngleRoll=p,y,r
object.oMoveAngleYaw=OF.util.asks(OF.spawner,"move_yaw")and OF.spawner.move_yaw(object,y)or y
local nn=object.header~=nil and object.header.gfx or nil
if nn~=nil and nn.angle~=nil then nn.angle.x,nn.angle.y,nn.angle.z=p,y,r end
forge.thingPlanet[object]=true
if key~=nil then forge.publish_at(object,key)end
return true
end
forge.GRAV_WALKERS={goomba=true,bobomb=true,koopa=true,bully=true,chuckya=true,spindrift=true,
blizzard=true,scuttlebug=true,heaveho=true,moneybag=true,spiny=true,penguin=true,whomp=true,
chillbully=true,bigchill=true,bigbully=true,kingbobomb=true,whompking=true,wiggler=true,
mips=true,yoshi=true,["1upwalk"]=true,shell=true,bowser=true,finalbowser=true}
forge.GRAV_HOVER={amp=true,homingamp=true,boo=true,flyguy=true,swoop=true,lakitu=true,
snufit=true,klepto=true,bookend=true,bulletbill=true,chainchomp=true,pokey=true,skeeter=true}
forge.GRAV_WALK_GRAVITY=4
forge.GRAV_WALK_FALL=75
forge.GRAV_WALK_RADIUS=50
forge.GRAV_WALK_EDGE=50
forge.GRAV_WALK_LOST=12000
forge.gravWalk=forge.gravWalk or setmetatable({},{__mode="k"})
do
local a8,ef=nil,nil
local function kinds()
if a8~=nil then return a8 end
a8,ef={},{}
for _,e in ipairs((OF.spawner or{}).LIST or{})do
if e.bhv~=nil then
if forge.GRAV_WALKERS[e.key]then a8[e.bhv]="walk"
elseif forge.GRAV_HOVER[e.key]then a8[e.bhv]="hover"end
if a8[e.bhv]~=nil then ef[e.bhv]=e.key end
end
end
return a8
end
local function np(o)
if o==nil or o.behavior==nil or type(get_id_from_behavior)~="function"then return nil end
local ok,id=pcall(get_id_from_behavior,o.behavior)
if not ok or id==nil then return nil end
if OF.bhvBase~=nil and OF.bhvBase[id]~=nil then id=OF.bhvBase[id]end
return id
end
function forge.grav_kind(o)
local id=np(o)
if id==nil then return nil end
return kinds()[id]
end
function forge.grav_key(o)
local id=np(o)
if id==nil then return nil end
kinds()
return ef[id]
end
function forge.grav_kinds_forget()a8,ef=nil,nil end
function forge.stand_walker(object,key,Dc,yaw)
yaw=math.floor(yaw or object.oFaceAngleYaw or 0)
object.oFaceAnglePitch,object.oFaceAngleYaw,object.oFaceAngleRoll=0,yaw,0
object.oMoveAngleYaw=yaw
forge.thingGrav[object]=Dc
forge.gravWalk[object]={x=object.oPosX,y=object.oPosY,z=object.oPosZ,fell=0}
forge.grav_draw(object)
if key~=nil then forge.thingGravKey[object]=key end
if key~=nil then forge.publish_at(object,key)end
return true
end
function forge.grav_angles(o,Dd)
local A=OF.gravaxes.AXES[Dd]
return OF.gravaxes.world_euler(A[1],A[2],A[3],tonumber(o.oFaceAnglePitch)or 0,tonumber(o.oFaceAngleYaw)or 0,
tonumber(o.oFaceAngleRoll)or 0)
end
function forge.grav_draw(o)
local yX=forge.thingGrav[o]
if yX==nil then return false end
local dW=o.header~=nil and o.header.gfx or nil
if dW==nil or dW.angle==nil then return false end
local p,y,r=forge.grav_angles(o,yX)
dW.angle.x,dW.angle.y,dW.angle.z=p,y,r
if dW.pos~=nil then
local st=forge.gravWalk[o]
if st~=nil and(tonumber(o.oHeldState)or 0)==0 then
dW.pos.x,dW.pos.y,dW.pos.z=st.x,st.y,st.z
else
dW.pos.x,dW.pos.y,dW.pos.z=o.oPosX,o.oPosY,o.oPosZ
end
end
dW.shadowInvisible=true
o.hookRender=1
return true
end
function forge.grav_walk(o,jd,ground,t8)
local M=OF.gravaxes
local st=forge.gravWalk[o]
if st==nil then
st={x=o.oPosX,y=o.oPosY,z=o.oPosZ,fell=0}
forge.gravWalk[o]=st
end
local wZ,r4,w_=M.to_local(jd,st.x,st.y,st.z)
local vx,vy,vz=tonumber(o.oVelX)or 0,tonumber(o.oVelY)or 0,tonumber(o.oVelZ)or 0
if st.vyOut~=nil then
local pl=math.abs(tonumber(o.oGravity)or 0)
if pl==0 then pl=forge.GRAV_WALK_GRAVITY end
local fall=st.vyOut-pl
if not(st.onGround and vy>1)then vy=fall end
end
if vx*vx+vz*vz<0.0001 then
local yY=tonumber(o.oForwardVel)or 0
local yaw=math.floor(tonumber(o.oMoveAngleYaw)or 0)
vx,vz=yY*sins(yaw),yY*coss(yaw)
end
if forge.grav_chase(o,jd,st,wZ,r4,w_)then
local h=math.sqrt(vx*vx+vz*vz)
local yaw=math.floor(tonumber(o.oMoveAngleYaw)or 0)
vx,vz=h*sins(yaw),h*coss(yaw)
end
if vy<-forge.GRAV_WALK_FALL then vy=-forge.GRAV_WALK_FALL end
local De=vx*vx+vz*vz
if De>0.01 and t8~=nil then
local h=math.sqrt(De)
local reach=h+forge.GRAV_WALK_RADIUS
local HQ,HR,HS=M.to_world(jd,wZ,r4+30,w_)
local dx,dy,dz=M.to_world(jd,vx/h*reach,0,vz/h*reach)
if t8(HQ,HR,HS,dx,dy,dz)then
vx,vz=0,0
o.oMoveAngleYaw=(math.floor(tonumber(o.oMoveAngleYaw)or 0)+0x8000)%0x10000
o.oFaceAngleYaw=o.oMoveAngleYaw
o.oForwardVel=0
end
end
local kS=false
if st.onGround and ground~=nil and vy<=0 and vx*vx+vz*vz>0.01 then
local Df=ground(M.to_world(jd,wZ+vx,r4,w_+vz))
if Df==nil or Df<r4-forge.GRAV_WALK_EDGE then
vx,vz,kS=0,0,true
end
end
local Dg,t9,Dh=wZ+vx,r4+vy,w_+vz
local eg=false
if st.fell<forge.GRAV_WALK_LOST then
local h=ground~=nil and ground(M.to_world(jd,Dg,t9,Dh))or nil
if h~=nil and t9<=h+1 and vy<=0 then
t9,eg=h,true
vy=0
st.fell=0
elseif vy<0 then
st.fell=st.fell-vy
end
else
t9=r4
vy=0
end
o.oVelY=vy
st.vyOut=vy
local Di,Dj,Dk=M.to_world(jd,Dg,t9,Dh)
o.oPosX,o.oPosY,o.oPosZ=Di,Dj,Dk
st.x,st.y,st.z=Di,Dj,Dk
o.oMoveFlags=forge.grav_move_flags(eg,st.onGround)
if kS then o.oMoveFlags=o.oMoveFlags|(OBJ_MOVE_HIT_EDGE or 1024)end
st.onGround=eg
st.yaw=math.floor(tonumber(o.oMoveAngleYaw)or 0)
forge.grav_draw(o)
return eg
end
function forge.grav_move_flags(pm,was)
local ua=OBJ_MOVE_LANDED or 1
local ground=OBJ_MOVE_ON_GROUND or 2
local air=OBJ_MOVE_IN_AIR or 128
if not pm then return air end
if not was then return ground+ua end
return ground
end
forge.GRAV_CHASE={goomba=1000,bobomb=1000,bully=1000,chillbully=1000,bigbully=1500,bigchill=1500,
chuckya=1000,spindrift=1000,scuttlebug=1000,spiny=1000,kingbobomb=2000,whomp=1000,
whompking=2000,bowser=3000,finalbowser=3000,wiggler=1500,
boo=1500,homingamp=1000,flyguy=1500,swoop=1000}
forge.GRAV_CHASE_CLIMB=10
forge.GRAV_CHASE_TURN=0x400
function forge.grav_target(o,Dl,HT,HU,HV,reach)
local M=OF.gravaxes
local best,bx,by,Dm=nil,0,0,0
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local w0=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
local here=i==0 or(w0~=nil and w0.connected and me~=nil and w0.currLevelNum==me.currLevelNum
and w0.currAreaIndex==me.currAreaIndex)
if here and m~=nil and m.pos~=nil then
local HW,py,HX=M.to_local(Dl,m.pos.x,m.pos.y,m.pos.z)
local dx,dy,dz=HW-HT,py-HU,HX-HV
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d<reach and(best==nil or d<best)then best,bx,by,Dm=d,dx,dy,dz end
end
end
if best==nil then return nil end
return atan2s(Dm,bx),by
end
function forge.grav_chase(o,Dn,st,HY,HZ,H_)
local key=forge.grav_key(o)
local reach=key~=nil and forge.GRAV_CHASE[key]or nil
if reach==nil or st.yaw==nil then return false end
local want,up=forge.grav_target(o,Dn,HY,HZ,H_,reach)
if want==nil then return false end
st.up=up
local was=st.yaw
local w2=math.abs(((math.floor(tonumber(o.oMoveAngleYaw)or 0)-was+0x8000)%0x10000)-0x8000)
local step=math.max(forge.GRAV_CHASE_TURN,math.min(w2,0x1000))
local gap=((want-was+0x8000)%0x10000)-0x8000
if gap>step then gap=step elseif gap<-step then gap=-step end
local yaw=(was+gap)%0x10000
o.oMoveAngleYaw,o.oFaceAngleYaw=yaw,yaw
return true
end
forge.gravBody=forge.gravBody or setmetatable({},{__mode="k"})
function forge.grav_hitbox_note(o)
local b=forge.gravBody[o]
if b==nil then b={}forge.gravBody[o]=b end
local r,h,d=tonumber(o.hitboxRadius)or 0,tonumber(o.hitboxHeight)or 0,tonumber(o.hitboxDownOffset)or 0
if b.grown==nil or r~=b.grown or h~=2*b.grown or d~=b.grown then
b.r,b.h,b.d=r,h,d
end
return b
end
function forge.grav_hitbox(o)
local b=forge.grav_hitbox_note(o)
local reach=b.r+b.h
if reach<=0 then return b end
b.grown=reach
o.hitboxRadius,o.hitboxHeight,o.hitboxDownOffset=reach,2*reach,reach
return b
end
function forge.grav_hitbox_own(o)
local b=forge.gravBody[o]
if b==nil or b.grown==nil then return b end
o.hitboxRadius,o.hitboxHeight,o.hitboxDownOffset=b.r,b.h,b.d
b.grown=nil
return b
end
function forge.grav_body(o)
local yZ=forge.thingGrav[o]
local b=forge.gravBody[o]
if yZ==nil or b==nil or b.r==nil then return nil end
return yZ,b.r,b.h,b.d
end
function forge.grav_touches(o,x,y,z,across,half,z9)
local y_,r,h,d=forge.grav_body(o)
if y_==nil then return nil end
if z9 then
local Do,H0=tonumber(o.hurtboxRadius)or 0,tonumber(o.hurtboxHeight)or 0
if Do>0 then r,h=Do,H0 end
end
local Dp,Dq,Dr=OF.gravaxes.to_local(y_,x-o.oPosX,y-o.oPosY,z-o.oPosZ)
if math.sqrt(Dp*Dp+Dr*Dr)>=r+across then return false end
return Dq+half>=-d and Dq-half<=h-d
end
forge.GRAV_NEAR_MARGIN=40
function forge.grav_player_near(o)
local P=OF.gravplayer
local M=OF.gravaxes
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
local w3=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
local here=i==0 or(w3~=nil and w3.connected and me~=nil and w3.currLevelNum==me.currLevelNum
and w3.currAreaIndex==me.currAreaIndex)
if here and m~=nil and m.pos~=nil then
local st=P~=nil and P.st~=nil and P.st[i]or nil
local H1,H2,H3=M.to_world(st~=nil and st.rep or 0,0,1,0)
local v=m.vel~=nil and math.sqrt(m.vel.x*m.vel.x+m.vel.y*m.vel.y+m.vel.z*m.vel.z)or 0
local pad=v+forge.GRAV_NEAR_MARGIN
if forge.grav_touches(o,m.pos.x+H1*80,m.pos.y+H2*80,m.pos.z+H3*80,80+pad,80+pad)then
return true
end
end
end
return false
end
forge.GRAV_HOVER_CLIMB=30
function forge.grav_hover(o,ub)
local M=OF.gravaxes
local st=forge.gravWalk[o]
if st==nil then
st={x=o.oPosX,y=o.oPosY,z=o.oPosZ,fell=0}
forge.gravWalk[o]=st
end
local Ds,Dt,Du=M.to_local(ub,st.x,st.y,st.z)
local pn,nq,po=tonumber(o.oVelX)or 0,tonumber(o.oVelY)or 0,tonumber(o.oVelZ)or 0
if pn*pn+po*po<0.0001 then
local y2=tonumber(o.oForwardVel)or 0
local yaw=math.floor(tonumber(o.oMoveAngleYaw)or 0)
pn,po=y2*sins(yaw),y2*coss(yaw)
end
if nq==0 then
nq=(tonumber(o.oPosY)or st.y)-st.y
if nq>forge.GRAV_HOVER_CLIMB then nq=forge.GRAV_HOVER_CLIMB end
if nq<-forge.GRAV_HOVER_CLIMB then nq=-forge.GRAV_HOVER_CLIMB end
end
local h=math.sqrt(pn*pn+po*po)
if h>0.01 and forge.grav_chase(o,ub,st,Ds,Dt,Du)then
local yaw=math.floor(tonumber(o.oMoveAngleYaw)or 0)
pn,po=h*sins(yaw),h*coss(yaw)
local climb=(st.up or 0)+50
local most=forge.GRAV_CHASE_CLIMB
nq=climb>most and most or(climb<-most and-most or climb)
end
st.yaw=math.floor(tonumber(o.oMoveAngleYaw)or 0)
local Dv,Dw,Dx=M.to_world(ub,Ds+pn,Dt+nq,Du+po)
o.oPosX,o.oPosY,o.oPosZ=Dv,Dw,Dx
st.x,st.y,st.z=Dv,Dw,Dx
forge.grav_draw(o)
return true
end
local function e4(Dy)
return function(x,y,z)
local P=OF.gravplayer
if P==nil or type(P.ground_under)~="function"then return nil end
local H4,_,_,_,h=P.ground_under(Dy,x,y,z,60,400)
if H4==nil then return nil end
return h
end
end
local function gJ(Dz)
return function(H5,H6,H7,dx,dy,dz)
if type(collision_find_surface_on_ray)~="function"then return false end
local qz=collision_find_surface_on_ray(H5,H6,H7,dx,dy,dz)
if qz==nil or qz.surface==nil or qz.surface.normal==nil then return false end
local n=qz.surface.normal
local _,H8=OF.gravaxes.to_local(Dz,n.x,n.y,n.z)
return math.abs(H8)<0.5
end
end
forge.grav_frame_ground,forge.grav_frame_cast=e4,gJ
function forge.grav_tick()
if next(forge.gravBody)~=nil then
for o in pairs(forge.gravBody)do
if forge.thingGrav[o]==nil then forge.grav_hitbox_own(o)forge.gravBody[o]=nil end
end
end
if next(forge.thingGrav)==nil then return end
for o,qA in pairs(forge.thingGrav)do
if o.activeFlags~=0 then
local kind=forge.grav_kind(o)
local free=(tonumber(o.oHeldState)or 0)==0
if kind=="walk"and free then
forge.grav_walk(o,qA,e4(qA),gJ(qA))
elseif kind=="hover"and free then
forge.grav_hover(o,qA)
elseif kind~=nil then
forge.grav_draw(o)
end
if kind~=nil then
forge.grav_hitbox_note(o)
if free and forge.grav_player_near(o)then forge.grav_hitbox(o)else forge.grav_hitbox_own(o)end
end
end
end
end
hook_event(HOOK_UPDATE,function()forge.grav_tick()end,{group="FREE",lend="of_forge.lua"})
local cG={}
if OBJ_LIST_SPAWNER~=nil then cG[OBJ_LIST_SPAWNER]=true end
if OBJ_LIST_SURFACE~=nil then cG[OBJ_LIST_SURFACE]=true end
if OBJ_LIST_POLELIKE~=nil then cG[OBJ_LIST_POLELIKE]=true end
local function lW(o)
if type(get_object_list_from_behavior)~="function"or o.behavior==nil then return false end
local list=get_object_list_from_behavior(o.behavior)
return list~=nil and cG[list]==true
end
function forge.grav_adopt()
if next(forge.gravWalk)==nil then return end
for o,st in pairs(forge.gravWalk)do
if forge.thingGrav[o]~=nil and o.activeFlags~=0 and not lW(o)then
local dx,dy,dz=o.oPosX-st.x,o.oPosY-st.y,o.oPosZ-st.z
if dx*dx+dy*dy+dz*dz>0.25 then
st.x,st.y,st.z=o.oPosX,o.oPosY,o.oPosZ
st.vyOut=tonumber(o.oVelY)or st.vyOut
end
end
end
end
function forge.grav_forget(o)
if o==nil then return end
forge.thingGrav[o],forge.thingGravKey[o],forge.gravWalk[o]=nil,nil,nil
if forge.gravBody[o]~=nil then forge.grav_hitbox_own(o)forge.gravBody[o]=nil end
end
hook_event(HOOK_ON_OBJECT_UNLOAD,function(o)forge.grav_forget(o)end,{group="FREE",lend="of_forge.lua"})
hook_event(HOOK_BEFORE_MARIO_UPDATE,function()forge.grav_adopt()end,
{group="FREE",seat=OF.LOCAL_MARIO,lend="of_forge.lua"})
hook_event(HOOK_ON_OBJECT_RENDER,function(o)
if o==nil or forge.thingGrav[o]==nil or forge.grav_kind(o)==nil then return end
forge.grav_draw(o)
end,{group="FREE",lend="of_forge.lua"})
end
function forge.place(key,pp,at)
if not forge.open then
local ok,why=forge.toggle()
if not ok then return false,why end
end
local m=gMarioStates[0]
if m==nil then return false end
local x,y,z=ax(m,pp,not a3(key))
x,y,z=forge.grounded_xyz(key,x,y,z,m)
x,y,z=forge.snap_xyz(key,x,y,z)
if key=="clearpipe"and OF.util.asks(OF.forgeplay,"pipe_next_cell")then
local DA,H9,Ia=OF.forgeplay.pipe_next_cell(x,y,z)
if DA~=nil then x,y,z=DA,H9,Ia end
end
if type(at)=="table"and type(at.x)=="number"then x,y,z=at.x,at.y,at.z end
local lX=forge.block_extra(key)
local cM,dp=nil,0
if not a3(key)then
cM=forge.thing_yaw(key,x,z,m)
cM,dp=forge.thing_pose(key,x,y,z,cM)
end
local object,entry=OF.spawner.spawn_at(key,x,y,z,cM,lX)
if object==nil then return false,"Nothing was placed."end
if dp~=nil and dp~=0 then
object.oFaceAnglePitch=dp
forge.publish_at(object,key)
end
if cM~=nil and forge.PREVIEW_FLAT~=nil and forge.PREVIEW_FLAT[key]
and OF.util.asks(OF.spawner,"face")then OF.spawner.face(object,cM)end
if not forge.stand_in_frame(object,key,OF.util.lean_frame(m.playerIndex or 0))then
forge.stand_on_planet(object,key)
end
local size=forge.size
if a3(key)then size=J end
if size~=J and#cL()>=bJ then
size=J
forge.size=size
OF.notify.show(
"That is all the lobby can be told about - this one is normal.",
"warn",5)
end
aa()
local kz={object=object,key=key,size=size,
batch=aU(),tint=(OF.util.asks(OF.forgetint,"new_tint"))and OF.forgetint.new_tint(key)or nil}
table.insert(forge.placed,kz)
aK(object,size)
if size~=J then forge.publish_sizes()end
forge.publish_reach()
forge.hold(object,key)
if not a3(key)and OF.util.asks(OF.forgecat,"note_placed")then
OF.forgecat.note_placed(key)
end
forge.set_slot(key)
if not forge.placingNow then
OF.notify.show("@ - B puts it down, B again for another","good",3,entry.name)
end
return true
end
forge.COUNT_EVERY=8
forge.countKept={list=nil,len=-1,at=-99,value=0}
function forge.count()
local list=forge.placed
local k=forge.countKept
local now=OF.util.optional("get_global_timer",0)or 0
if k.list==list and k.len==#list and now-k.at<forge.COUNT_EVERY and now>=k.at then
return k.value
end
local placed=forge.count_walk()
k.list,k.len,k.at,k.value=forge.placed,#forge.placed,now,placed
return placed
end
function forge.count_walk()
local placed,uc=0,false
local list=forge.placed
for _,entry in ipairs(list)do
if entry.object~=nil and entry.object.activeFlags~=0 then
if not entry.foreign then placed=placed+1 end
else
uc=true
end
end
if not uc then return placed end
local qB={}
for _,entry in ipairs(list)do
if entry.object~=nil and entry.object.activeFlags~=0 then
table.insert(qB,entry)
end
end
forge.placed=qB
return placed
end
function forge.nearest(m,at,range)
at=at or m.pos
local best,bZ=nil,range or aC
local Ib,Ic,Id=at.x,at.y,at.z
local Aa=math.sqrt
local qC=bZ*bZ*1.000001+1e-6
for _,entry in ipairs(forge.placed)do
local object=entry.object
if object~=nil and object.activeFlags~=0 then
local dx=object.oPosX-Ib
local dy=object.oPosY-Ic
local dz=object.oPosZ-Id
local square=dx*dx+dy*dy+dz*dz
if square<=qC then
local distance=Aa(square)
if distance<bZ then
best=entry
bZ=distance
qC=distance*distance*1.000001+1e-6
end
end
end
end
return best
end
local dJ={
id_bhvDoorWarp,id_bhvStar,id_bhvExitPodiumWarp,id_bhvWarp,
id_bhvWarpPipe,id_bhvFadingWarp,id_bhvInstantActiveWarp,id_bhvAirborneWarp,
id_bhvHardAirKnockBackWarp,id_bhvSpinAirborneCircleWarp,id_bhvDeathWarp,
id_bhvSpinAirborneWarp,id_bhvFlyingWarp,id_bhvSwimmingWarp,
id_bhvPaintingStarCollectWarp,id_bhvPaintingDeathWarp,
id_bhvAirborneStarCollectWarp,id_bhvAirborneDeathWarp,
id_bhvLaunchStarCollectWarp,id_bhvLaunchDeathWarp,
}
forge.LEVEL_SPINE=dJ
local f0={
"Door","Level start","Podium","Pipe",
"Pipe","Fade in","Instant","Airborne",
"Knocked back","Spin in","Death","Spin in",
"Flying in","Swimming in",
"Star, painting","Death, painting",
"Star, airborne","Death, airborne",
"Star, launch","Death, launch",
}
forge.SPINE_NAMES=f0
local b_={
OBJ_LIST_SURFACE,OBJ_LIST_LEVEL,OBJ_LIST_DEFAULT,
OBJ_LIST_GENACTOR,OBJ_LIST_PUSHABLE,OBJ_LIST_POLELIKE,
OBJ_LIST_DESTRUCTIVE,OBJ_LIST_SPAWNER,
}
forge.EDIT_LISTS=b_
local function hZ(object)
return{
x=object.oPosX,y=object.oPosY,z=object.oPosZ,
yaw=object.oFaceAngleYaw or 0,pitch=object.oFaceAnglePitch or 0,
homeX=object.oHomeX,homeY=object.oHomeY,homeZ=object.oHomeZ,
}
end
local kT={
{id=id_bhvYellowCoin,key="coin"},
{id=id_bhvOneCoin,key="coin"},
{id=id_bhvTemporaryYellowCoin,key="coin"},
{id=id_bhvMovingYellowCoin,key="coin"},
{id=id_bhvCoinInsideBoo,key="coin"},
{id=id_bhvCoinFormationSpawn,key="coin"},
{id=id_bhvBlueCoinSliding,key="bluecoin"},
{id=id_bhvMrIBlueCoin,key="bluecoin"},
{id=id_bhvHiddenRedCoinStar,key="redcoin"},
{id=id_bhvWingCap,key="wingcap"},
{id=id_bhvTuxiesMother,key="penguin"},
}
forge.KINDRED=kT
function forge.object_facts(object)
local jf=nil
if type(obj_has_model_extended)=="function"then
jf=function(model)
return type(model)=="number"and obj_has_model_extended(object,model)~=0
end
end
local params=math.floor(tonumber(object.oBehParams)or 0)
return{
hasModel=jf,
second=tonumber(object.oBehParams2ndByte)or((params>>16)&0xFF),
first=(params>>24)&0xFF,
params=params,
drawn=function(key)
local y3=OF.util.asks(OF.forgecat,"of")and OF.forgecat.of(key)or nil
return y3~=nil and not y3.hidden
end,
}
end
function forge.rows_with_behaviour(object)
local lY={}
for _,item in ipairs((OF.spawner or{}).LIST or{})do
if item.bhv~=nil
and OF.util.optional("obj_has_behavior_id",0,object,item.bhv)~=0 then
lY[#lY+1]=item
end
end
return lY
end
local function hq(object)
if object==nil then return nil end
for DB=0,1 do
local lZ=forge.rows_with_behaviour(object)
if#lZ>0 then
local row,variant=lZ[1],nil
if OF.util.asks(OF.spawner,"rank_rows")then
row,variant=OF.spawner.rank_rows(lZ,forge.object_facts(object))
end
if row~=nil then return row.key,row.name,variant end
end
local gK=object.parentObj
if DB==0 and gK~=nil and gK~=object and(gK.activeFlags or 0)~=0 then
object=gK
else
break
end
end
if OF.util.asks(OF.forgecat,"hack_key_of")then
local hr=OF.forgecat.hack_key_of(object)
if hr~=nil then
local item=OF.spawner.find(hr)
return hr,item~=nil and item.name or nil
end
end
for _,row in ipairs(kT)do
if row.id~=nil
and OF.util.optional("obj_has_behavior_id",0,object,row.id)~=0 then
local name=nil
if OF.util.asks(OF.spawner,"find")then
local item=OF.spawner.find(row.key)
name=item~=nil and item.name or nil
end
return row.key,name
end
end
return nil
end
forge.kind_of=hq
function forge.is_warp(object)
for _,id in ipairs(dJ)do
if id~=nil and OF.util.optional("obj_has_behavior_id",0,object,id)~=0 then return true end
end
return false
end
function forge.editable(object)
if object==nil then return false,"Nothing within reach."end
if object.activeFlags==0 then return false,"That one is already gone."end
if(forge.ghost~=nil and forge.ghost.obj==object)
or(forge.previewOf~=nil and forge.previewOf[object]~=nil)then
return false,nil
end
for i=0,MAX_PLAYERS-1 do
local other=gMarioStates[i]
if other~=nil and other.marioObj==object then
return false,"That is a player."
end
end
if forge.is_warp(object)then
return false,"That is a warp - the level lands people on it."
end
for i=0,MAX_PLAYERS-1 do
local other=gMarioStates[i]
if other~=nil then
if other.heldObj==object or other.heldByObj==object
or other.usedObj==object or other.riddenObj==object
or(other.marioObj~=nil and other.marioObj.platform==object)then
return false,"Somebody is using that right now."
end
end
end
if object.parentObj~=nil and object.parentObj~=object then
return false,"Something else in the level holds that in place."
end
local jg=object.oPathedStartWaypoint
if jg~=nil and jg~=0 then
return false,"The level walks that along a path of its own."
end
local node=object.header~=nil and object.header.gfx~=nil
and object.header.gfx.node or nil
if node~=nil and type(node.flags)=="number"
and not OF.util.has_flag(node.flags,GRAPH_RENDER_ACTIVE)then
return false,"You cannot see that one - the level does not draw it."
end
local gL=object.oSyncID
if gL==nil or gL==0
or OF.util.optional("sync_object_is_initialized",false,gL)~=true then
local _,name=hq(object)
if name~=nil then
return false,OF.lang.fill(
"@ is not networked - it would move on your screen only.",name)
end
return false,"That one is not networked - it would move on your screen only."
end
if OF.util.optional("sync_object_is_owned_locally",false,gL)~=true then
return false,"Somebody is nearer to that one - the lobby would put it back."
end
return true
end
local h_="ofForgeMoved"
local ns=5+1+6+1+6+1+6+1+5
local h0=math.floor((dT+1)/(ns+1))
forge.MAX_MOVED=h0
local function jh()
local list={}
for _,entry in ipairs(forge.placed)do
if entry.foreign and entry.object~=nil
and entry.object.activeFlags~=0 then
table.insert(list,entry)
end
end
return list
end
function forge.borrowed_count()
local n=0
for _,entry in ipairs(forge.placed)do
if entry.foreign and entry.object~=nil
and entry.object.activeFlags~=0 then
n=n+1
end
end
return n
end
function forge.foreign_held()
if forge.held==nil then return false end
for _,entry in ipairs(forge.placed)do
if entry.object==forge.held then return entry.foreign==true end
end
return false
end
local function l_()
if forge.held==nil then return nil end
for _,entry in ipairs(forge.placed)do
if entry.object==forge.held then return entry end
end
return nil
end
local function cZ()
local found={}
if OF.util.binding("obj_get_first")==nil then return found end
for _,list in ipairs(b_)do
local object=obj_get_first(list)
local guard=0
while object~=nil and guard<ay do
local id=object.oSyncID
if id~=nil and id~=0 and object.activeFlags~=0 then
found[id]=object
end
object=obj_get_next(object)
guard=guard+1
end
end
return found
end
forge.level_by_sync_id=cZ
function forge.publish_moved()
local rows={}
for _,entry in ipairs(jh())do
local object=entry.object
if object~=forge.held then
entry.moved={
x=math.floor(object.oPosX or 0),
y=math.floor(object.oPosY or 0),
z=math.floor(object.oPosZ or 0),
yaw=math.floor(object.oFaceAngleYaw or 0)%0x10000,
}
end
local moved=entry.moved
if moved~=nil then
table.insert(rows,table.concat({
tostring(object.oSyncID),
tostring(moved.x),
tostring(moved.y),
tostring(moved.z),
tostring(moved.yaw),
},":"))
end
end
local ud,used=OF.util.pack_rows(rows)
return OF.util.publish_row(0,h_,ud),#rows-used
end
local bQ={}
do
forge.movedWalks=0
local gn={}
local eh={}
local function e5(id,l0)
local o=gn[id]
if o~=nil and o.activeFlags~=0 and o.oSyncID==id then return o end
if l0.index==nil then
l0.index=cZ()
forge.movedWalks=forge.movedWalks+1
end
o=l0.index[id]
gn[id]=o
return o
end
local function ji(ug,jj)
local held=eh[ug]
if held~=nil and held.text==jj then return held.chunks end
local gM={}
for w4 in string.gmatch(jj,"[^;]+")do gM[#gM+1]=w4 end
eh[ug]={text=jj,chunks=gM}
return gM
end
function forge.apply_moved()
local qD={}
local jk={}
for i=0,MAX_PLAYERS-1 do
local row=gPlayerSyncTable[i]
local jl=row~=nil and row[h_]or nil
if type(jl)=="string"and jl~=""and forge.seat_rows_here(i)
and(i==0 or forge.seat_builds(i))then
for _,l1 in ipairs(ji(i,jl))do
local id,x,y,z,yaw=
string.match(l1,"^(%d+):(%-?%d+):(%-?%d+):(%-?%d+):(%d+)$")
if id~=nil and not(forge.place_number(x)and forge.place_number(y)and forge.place_number(z))then
id=nil
end
if id~=nil then
id=tonumber(id)
jk[id]=true
local object=e5(id,qD)
if object~=nil and object~=forge.held then
local seen=bQ[id]
if seen==nil then
local entry=nil
for _,placed in ipairs(forge.placed)do
if placed.object==object then entry=placed end
end
seen={origin=entry~=nil and entry.origin
or hZ(object),warp=forge.is_warp(object)}
bQ[id]=seen
end
if seen.row~=l1 and not seen.warp then
seen.row=l1
object.oPosX=tonumber(x)
object.oPosY=tonumber(y)
object.oPosZ=tonumber(z)
object.oHomeX,object.oHomeY,object.oHomeZ=
object.oPosX,object.oPosY,object.oPosZ
OF.spawner.face(object,tonumber(yaw))
OF.util.optional("obj_update_gfx_pos_and_angle",
nil,object)
OF.util.skip_interpolation(object)
end
end
end
end
end
end
for id,seen in pairs(bQ)do
if not jk[id]then
local object=e5(id,qD)
if object~=nil and object~=forge.held then
forge.restore({object=object,origin=seen.origin})
end
bQ[id]=nil
end
end
end
function forge.moved_seen_count()
local n=0
for _ in pairs(bQ)do n=n+1 end
return n
end
function forge.forget_moved()
bQ={}
gn,eh={},{}
end
end
function forge.restore(entry)
if entry==nil or entry.origin==nil then return false end
entry.moved=nil
local object=entry.object
if object==nil or object.activeFlags==0 then return false end
local cs=entry.origin
object.oPosX,object.oPosY,object.oPosZ=cs.x,cs.y,cs.z
object.oHomeX,object.oHomeY,object.oHomeZ=
cs.homeX,cs.homeY,cs.homeZ
OF.spawner.face(object,cs.yaw)
object.oFaceAnglePitch=cs.pitch
OF.util.optional("obj_update_gfx_pos_and_angle",nil,object)
OF.util.skip_interpolation(object)
return true
end
function forge.put_back_all()
local put,l2=0,0
local kept={}
for _,entry in ipairs(forge.placed)do
if entry.foreign then
if forge.restore(entry)then put=put+1 else l2=l2+1 end
if forge.held==entry.object then
forge.held=nil
forge.heldKey=nil
end
else
table.insert(kept,entry)
end
end
forge.placed=kept
forge.publish_moved()
if put==0 and l2==0 then
return false,"None of the level's own has been moved."
end
return true,put,l2
end
forge.MOVING_ACTORS_LINE=48
do
local ei,kU,b0,gN=nil,nil,nil,-1
function forge.moving_actors()
local uh,SP=OF.forgecat,OF.spawner
if uh==nil or type(uh.of)~="function"or SP==nil or type(SP.LIST)~="table"
or OF.util.binding("obj_get_first_with_behavior_id")==nil then
return nil
end
local now=get_global_timer~=nil and get_global_timer()or 0
if ei~=nil and now>=ei and now-ei<30 then return kU end
if b0==nil or gN~=#SP.LIST then
b0,gN={},#SP.LIST
local seen={}
for _,row in ipairs(SP.LIST)do
local y4=uh.of(row.key)
if row.bhv~=nil and not seen[row.bhv]and y4~=nil and y4.body=="EN"then
seen[row.bhv]=true
b0[#b0+1]=row.bhv
end
end
end
local mod=(COOP_OBJ_FLAG_LUA or 0)|(COOP_OBJ_FLAG_NETWORK or 0x1)
local n=0
for _,bhv in ipairs(b0)do
local o=obj_get_first_with_behavior_id(bhv)
local guard=0
while o~=nil and guard<ay do
if o.activeFlags~=0 and((tonumber(o.coopFlags)or 0)&mod)~=0 then n=n+1 end
o=obj_get_next_with_same_behavior_id(o)
guard=guard+1
end
end
ei,kU=now,n
return n
end
end
do
forge.AIM_CELL=1000
forge.AIM_REFILE=30
forge.AIM_MARGIN=600
forge.aimWalks=0
local dX={at=nil,cells={},counts={},keys=0}
local r5={}
local gp={}
for _,list in ipairs(b_)do gp[list]=true end
local function kV(Ie,If)return(Ie+32768)*65536+(If+32768)end
local function pq(now)
local G=dX
local counts,cells=G.counts,G.cells
if G.keys>4096 then
G.cells,G.counts,G.keys={},{},0
counts,cells=G.counts,G.cells
else
for k in pairs(counts)do counts[k]=0 end
end
local cell,floor=forge.AIM_CELL,math.floor
for _,list in ipairs(b_)do
local object=obj_get_first(list)
local guard=0
while object~=nil and guard<ay do
local Ab,Ac=object.oPosX or 0,object.oPosZ or 0
if Ab==Ab and Ac==Ac then
local k=kV(floor(Ab/cell),floor(Ac/cell))
local qE=cells[k]
if qE==nil then
qE={}
cells[k]=qE
G.keys=G.keys+1
end
local n=(counts[k]or 0)+1
counts[k]=n
qE[n]=object
end
object=obj_get_next(object)
guard=guard+1
end
end
G.at=now
forge.aimWalks=forge.aimWalks+1
end
function forge.aim_spawned(o,bhv)
if dX.at==nil or o==nil then return end
local list=nil
if type(get_object_list_from_behavior)=="function"then
if bhv~=nil and type(get_behavior_from_id)=="function"then
list=get_object_list_from_behavior(get_behavior_from_id(bhv))
else
list=get_object_list_from_behavior(o.behavior)
end
end
if list==nil or gp[list]then dX.at=nil end
end
function forge.aim_forget()dX.at=nil end
local function l3(object)
if type(get_object_list_from_behavior)~="function"then return true end
local list=get_object_list_from_behavior(object.behavior)
return list==nil or gp[list]==true
end
function forge.nearest_level(m,at,range)
if OF.util.binding("obj_get_first")==nil then return nil end
at=at or m.pos
range=range or aC
local best,cH=nil,range*range
local why,e6=nil,range*range
local mine=r5
for k in pairs(mine)do mine[k]=nil end
for _,entry in ipairs(forge.placed)do
if entry.object~=nil then mine[entry.object]=true end
end
local now=get_global_timer~=nil and get_global_timer()or 0
local G=dX
if G.at==nil or now<G.at or now-G.at>=forge.AIM_REFILE then pq(now)end
local cell,floor=forge.AIM_CELL,math.floor
local span=math.ceil((range+forge.AIM_MARGIN)/cell)
local y5,y6=floor(at.x/cell),floor(at.z/cell)
local cells,counts=G.cells,G.counts
for Ig=y5-span,y5+span do
for Ih=y6-span,y6+span do
local k=kV(Ig,Ih)
local n=counts[k]
if n~=nil and n>0 then
local DC=cells[k]
for i=1,n do
local object=DC[i]
if not mine[object]and object.activeFlags~=0 then
local dx=(object.oPosX or 0)-at.x
local dy=(object.oPosY or 0)-at.y
local dz=(object.oPosZ or 0)-at.z
local square=dx*dx+dy*dy+dz*dz
if(square<cH or square<e6)and l3(object)then
local ok,reason=forge.editable(object)
if ok and square<cH then
best,cH=object,square
elseif not ok and square<e6 then
why,e6=reason,square
end
end
end
end
end
end
end
return best,why,math.sqrt(cH)
end
end
local dq=170
function forge.aim_spot(m)
local x,y,z=ax(m)
return{x=x,y=y,z=z}
end
function forge.pointer_piece(m)
local ui=forge.mouseAim
if ui==nil or ui.object==nil or m~=gMarioStates[0]then return nil end
local o=ui.object
if o.activeFlags==0 then return nil end
for _,entry in ipairs(forge.placed)do
if entry.object==o then return o,entry end
end
return nil
end
function forge.sighted(m,l4)
if m==nil then return nil end
local uj,r6=forge.pointer_piece(m)
if uj~=nil then return uj,r6,nil end
local at=forge.aim_spot(m)
local entry=forge.nearest(m,at,dq)
if entry~=nil then return entry.object,entry,nil end
local object,why=forge.nearest_level(m,at,dq)
if object~=nil then return object,nil,nil end
if l4 then return nil,nil,why end
entry=forge.nearest(m)
if entry~=nil then return entry.object,entry,nil end
local far,uk=forge.nearest_level(m)
return far,nil,uk or why
end
function forge.target(m)
local kW=forge.in_hand()~=nil
local object,entry,why=forge.sighted(m,kW)
if object~=nil and entry~=nil and not entry.foreign and kW then
return nil,nil,nil
end
return object,entry,why
end
local function jm(object)
if#jh()>=h0 then
return nil,"That is all the lobby can be told about - put one back first"
end
local entry={
object=object,key=nil,size=J,foreign=true,
batch=aU(),origin=hZ(object),
}
table.insert(forge.placed,entry)
forge.publish_moved()
return entry
end
function forge.look_entry(o)
if o==nil then return nil,"Nothing at the cursor."end
local entry=dm(o)
if entry~=nil then
if not aH(entry.object)then return nil,"That one belongs to whoever placed it"end
return entry
end
local ok,why=forge.editable(o)
if not ok then return nil,why end
return jm(o)
end
function forge.own_piece(entry)
if entry==nil or entry.foreign or entry.object==nil then return false end
return entry.builder==nil or entry.builder==forge.builder_of(0)
end
function forge.grab(want)
local m=gMarioStates[0]
if m==nil then return false end
local entry=want~=nil and dm(want)or nil
if entry==nil and want~=nil then
local ok,why=forge.editable(want)
if not ok then
OF.notify.show(why or"Nothing within reach","warn",4)
return false
end
local eS,refused=jm(want)
if eS==nil then
OF.notify.show(refused,"warn",5)
return false
end
entry=eS
end
if entry==nil then
entry=forge.nearest(m)
end
if entry~=nil and not aH(entry.object)and not forge.own_piece(entry)then
OF.notify.show("That one belongs to whoever placed it","warn",4)
return false
end
if entry==nil then
local object,why=forge.nearest_level(m)
if object==nil then
OF.notify.show(why or"Nothing of yours within reach","warn",4)
return false
end
local eT,refused=jm(object)
if eT==nil then
OF.notify.show(refused,"warn",5)
return false
end
entry=eT
end
local dx=entry.object.oPosX-m.pos.x
local dz=entry.object.oPosZ-m.pos.z
forge.distance=math.max(aO,
math.min(aA,math.sqrt(dx*dx+dz*dz)))
forge.height=entry.object.oPosY-m.pos.y
forge.size=entry.size or J
forge.hold(entry.object,entry.key)
forge.heldKeep=entry.object
OF.sounds.ui("open",OF.sounds.OPEN)
return true
end
local function c_(at,range)
local players={}
for i=0,MAX_PLAYERS-1 do
local other=gMarioStates[i]
if other~=nil and other.marioObj~=nil then
players[other.marioObj]=true
end
end
local mine={}
for _,placed in ipairs(forge.placed)do
if placed.object~=nil then mine[placed.object]=true end
end
local best,gO=nil,range*range
for _,list in ipairs(b_)do
local object=obj_get_first(list)
local guard=0
while object~=nil and guard<ay do
if not mine[object]and not players[object]
and object.activeFlags~=0 then
local dx=(object.oPosX or 0)-at.x
local dy=(object.oPosY or 0)-at.y
local dz=(object.oPosZ or 0)-at.z
local square=dx*dx+dy*dy+dz*dz
if square<gO then best,gO=object,square end
end
object=obj_get_next(object)
guard=guard+1
end
end
return best
end
local function e7(m)
if m==nil then return nil end
if OF.util.binding("obj_get_first")==nil then return nil end
local ul,r7=forge.pointer_piece(m)
if ul~=nil then return ul,r7 end
local at=forge.aim_spot(m)
local entry=forge.nearest(m,at,dq)
if entry~=nil then return entry.object,entry end
local object=c_(at,dq)
if object~=nil then return object,nil end
entry=forge.nearest(m)
if entry~=nil then return entry.object,entry end
object=c_(m.pos,aC)
if object~=nil then return object,nil end
return nil,nil,nil
end
forge.sighted_kind=e7
function forge.eyedrop()
local m=gMarioStates[0]
if m==nil then return false end
local object,entry=e7(m)
if object==nil then
return false,"Nothing in your sights."
end
local key=entry~=nil and entry.key or nil
local name,e8=nil,nil
if key==nil then key,name,e8=hq(object)end
if key==nil then
return false,"The forge has nothing like that to place."
end
if name==nil and OF.util.asks(OF.spawner,"find")then
local item=OF.spawner.find(key)
name=item~=nil and item.name or nil
end
local variant=nil
if e8==nil and OF.util.asks(OF.spawner,"rank_rows")then
local own=OF.spawner.find(key)
if own~=nil and own.variants~=nil then
local _,at=OF.spawner.rank_rows({own},forge.object_facts(object))
e8=at
end
end
if e8~=nil and OF.util.asks(OF.spawner,"choose_variant")then
variant=OF.spawner.choose_variant(key,e8)
elseif OF.util.asks(OF.spawner,"pick_variant")then
variant=OF.spawner.pick_variant(key,object.oBehParams2ndByte)
end
forge.set_slot(key)
OF.sounds.ui("move",OF.sounds.MOVE)
if variant~=nil then
return true,(name or key).." ("..variant..")"
end
return true,name or key
end
local dY=-10000
function forge.ground()
if forge.held==nil then return false,"Nothing in hand to put down."end
local m=gMarioStates[0]
if m==nil then return false end
if OF.util.binding("find_floor_height")==nil then return false end
local floor=find_floor_height(forge.held.oPosX,forge.held.oPosY+80,
forge.held.oPosZ)
if type(floor)~="number"or floor<=dY then
return false,"There is no floor under that."
end
forge.height=floor-m.pos.y
forge.held.oPosY=floor
OF.sounds.ui("select",OF.sounds.PICK)
return true
end
local function bG(e9)
local iK,key,found=nil,nil,false
for index=#forge.placed,1,-1 do
local entry=forge.placed[index]
local live=entry.object~=nil and entry.object.activeFlags~=0
if live and(e9==nil or entry.batch==e9)then
iK,key,found=entry.batch,entry.key,true
break
end
if e9==nil and not live then table.remove(forge.placed,index)end
end
if not found then return false,"Nothing of yours left to take back."end
key=key or"piece of the level"
local taken=0
local jn={}
for index=#forge.placed,1,-1 do
local entry=forge.placed[index]
local same=(iK~=nil and entry.batch==iK)
or(iK==nil and entry.batch==nil and taken==0)
if same then
if entry.object~=nil then
if forge.held==entry.object then
forge.held=nil
forge.heldKey=nil
end
if entry.foreign then
forge.restore(entry)
table.remove(forge.placed,index)
taken=taken+1
goto continue
end
if entry.object.activeFlags~=0 then
table.insert(jn,1,forge.mover_row({
key=entry.key,
x=entry.object.oPosX,
y=entry.object.oPosY,
z=entry.object.oPosZ,
yaw=entry.object.oFaceAngleYaw or 0,
pitch=entry.object.oFaceAnglePitch or 0,
size=entry.size or J,
},entry.object))
end
OF.spawner.take_down(entry.object,entry.key)
end
table.remove(forge.placed,index)
taken=taken+1
end
::continue::
end
if#jn>0 then
table.insert(R,{kind="place",recipe=jn})
while#R>aV do table.remove(R,1)end
end
forge.publish_sizes()
forge.publish_reach()
forge.publish_moved()
OF.sounds.ui("back",OF.sounds.BACK)
return true,key,taken,"place"
end
local function a5(nu,nv)
local placed,full=0,0
local nA=false
local qF=ah()
if nv and OF.util.asks(OF.spawner,"press_allow")then OF.spawner.press_allow(#nu)end
for _,row in ipairs(nu)do
local taken=OF.util.asks(OF.spawner,"is_building")
and OF.spawner.is_building(row.key)
and forge.cell_here(row.x,row.y,row.z)~=nil
if taken then full=full+1 end
local object=(not taken)
and forge.spawn_row(row,row.x,row.y,row.z,row.yaw,0)or nil
if object~=nil then
OF.spawner.face(object,row.yaw)
object.oFaceAnglePitch=row.pitch
forge.publish_at(object,row.key)
local size=row.size
if size~=J and#cL()>=bJ then
size=J
end
table.insert(forge.placed,
{object=object,key=row.key,size=size,batch=qF,look=row.look,tint=row.tint})
aK(object,size)
placed=placed+1
if row.look~=nil then nA=true end
end
end
aw()
forge.publish_sizes()
forge.publish_reach()
if nA and OF.forgelook~=nil and type(OF.forgelook.publish)=="function"then
OF.forgelook.publish()
if type(OF.forgelook.apply)=="function"then OF.forgelook.apply()end
end
if OF.util.asks(OF.forgetint,"publish")then OF.forgetint.publish()end
return qF,placed,full
end
local function iw(entry)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local wanted=#entry.recipe
av=true
local w5,placed,full=a5(entry.recipe)
av=false
if placed==0 then return false,"None of that could come back here."end
table.insert(R,{kind="delete",batch=w5})
while#R>aV do table.remove(R,1)end
forge.publish_moved()
OF.sounds.ui("select",OF.sounds.PICK)
if placed<wanted then
if full>0 then
return true,nil,placed,"restore",
"Brought back "..placed.." of "..wanted.." - "
..full.." of those cells are taken now."
end
return true,nil,placed,"restore",
"Brought back "..placed.." of "..wanted
.." - the rest could not go here."
end
return true,nil,placed,"restore"
end
do
function forge.remember_swap(uo,w6)
table.insert(O,{kind="swap",recipe=uo,batch=w6})
while#O>aD do table.remove(O,1)end
end
function forge.merge_swap(was,qG)
if was==nil then return false end
local top,place=nil,nil
for i=#O,1,-1 do
local h=O[i]
if h.kind=="place"and h.batch==qG and place==nil then
place=i
elseif h.kind=="swap"and h.batch==was then
top=h
break
end
end
if top==nil then return false end
if place~=nil then table.remove(O,place)end
top.batch=qG
return true
end
function forge.swap_round(w7,uq)
local ok,why=bG(w7)
if not ok then return false,why end
local jo=R[#R]
local ur={}
if jo~=nil and jo.kind=="place"then
table.remove(R)
ur=jo.recipe
end
av=true
local pr,placed=a5(uq,true)
av=false
return true,ur,pr,placed
end
end
do
function forge.remember_look(o,was,now)
local id=o~=nil and math.floor(tonumber(o.oSyncID)or 0)or 0
if id==0 then return false end
table.insert(O,{kind="look",id=id,was=was,now=now})
while#O>aD do table.remove(O,1)end
aa()
return true
end
function forge.remember_attr(o,mod,was,now,w8)
local id=o~=nil and math.floor(tonumber(o.oSyncID)or 0)or 0
if id==0 then return false end
local top=O[#O]
if w8 and top~=nil and top.kind=="attr"and top.id==id and top.mod==mod then
top.now=now
aa()
return true
end
table.insert(O,{kind="attr",id=id,mod=mod,was=was,now=now})
while#O>aD do table.remove(O,1)end
aa()
return true
end
function forge.remember_terrain(key)
table.insert(O,{kind="terrain",key=key})
while#O>aD do table.remove(O,1)end
aa()
return true
end
local function ix(top,dir)
local ut=OF.terrain
if ut==nil or type(ut.undo_step)~="function"or type(ut.area_key)~="function"then
return false,"The ground cannot be changed here."
end
local T=ut._
local here=T~=nil and T.net~=nil and T.current~=nil and T.net.my_key(T.current)or nil
if top.key~=nil and here~=top.key then return false,"That ground step was made in another level."end
return ut.undo_step(dir)
end
forge.terrain_round=ix
function forge.attr_round(top,want)
local M=OF[top.mod]
if M==nil or type(M.restore)~="function"then return nil end
local o=M.find_by_sync~=nil and M.find_by_sync(top.id)or nil
if o==nil then return nil end
return M.restore(o,want)
end
local function kA(id)
for _,entry in ipairs(forge.placed)do
local o=entry.object
if o~=nil and o.activeFlags~=0 and math.floor(tonumber(o.oSyncID)or 0)==id then return o end
end
return nil
end
function forge.look_round(top,want)
local o=kA(top.id)
local L=OF.forgelook
if o==nil or L==nil or type(L.set)~="function"then return nil end
local ok,why=L.set(o,want,true)
if not ok and why~="It already wears its own look."then return false,why end
return true
end
end
function forge.undo()
while#O>0 do
local top=O[#O]
if top.kind=="swap"and eQ(top.batch)then
local ok,uu,w9,placed=forge.swap_round(top.batch,top.recipe)
if not ok then return false,uu end
table.remove(O)
table.insert(R,{kind="swap",recipe=uu,batch=w9})
while#R>aV do table.remove(R,1)end
OF.sounds.ui("select",OF.sounds.PICK)
return true,nil,placed,"restore"
end
if top.kind=="melt"and#top.recipe==0 and top.action.pending<=0 then
table.remove(O)
goto next_entry
end
if top.kind=="melt"then
local ok,key,count,kind=forge.unmelt(top)
if ok then table.remove(O)end
return ok,key,count,kind
end
if top.kind=="terrain"then
local ok,why=forge.terrain_round(top,0)
if not ok then return false,why end
table.remove(O)
table.insert(R,{kind="terrain",key=top.key})
while#R>aV do table.remove(R,1)end
return true,nil,1,"terrain"
end
if top.kind=="attr"then
table.remove(O)
if forge.attr_round(top,top.was)then
table.insert(R,{kind="attr",id=top.id,mod=top.mod,was=top.was,now=top.now})
while#R>aV do table.remove(R,1)end
return true,nil,1,"restore","Took back the setting"
end
goto next_entry
end
if top.kind=="look"then
table.remove(O)
local ok,why=forge.look_round(top,top.was)
if ok==false then return false,why end
if ok then
table.insert(R,{kind="look",id=top.id,was=top.was,now=top.now})
while#R>aV do table.remove(R,1)end
return true,nil,1,"restore","Took back the look change"
end
goto next_entry
end
if top.kind=="delete"then
local ok,key,count,kind,short=iw(top)
if ok then table.remove(O)end
return ok,key,count,kind,short
end
if top.kind=="place"and forge.auto_wake_batch~=nil then
local Ad,why=forge.auto_wake_batch(top.batch)
if not Ad then return false,why end
end
if eQ(top.batch)then
table.remove(O)
return bG(top.batch)
end
table.remove(O)
::next_entry::
end
return bG(nil)
end
local function iy(entry)
local ok,key,taken=bG(entry.batch)
if not ok then return false,key end
local jp=R[#R]
if jp~=nil and jp.kind=="place"then
table.remove(R)
bW(jp.recipe)
end
return true,taken
end
function forge.redo()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local top=R[#R]
if top==nil then return false,"Nothing has been taken back to put again."end
if top.kind=="swap"then
local ok,uw,xa,placed=forge.swap_round(top.batch,top.recipe)
if not ok then return false,uw end
table.remove(R)
forge.remember_swap(uw,xa)
OF.sounds.ui("select",OF.sounds.PICK)
return true,placed,placed,nil,"place"
end
if top.kind=="terrain"then
local ok,why=forge.terrain_round(top,1)
if not ok then return false,why end
table.remove(R)
table.insert(O,{kind="terrain",key=top.key})
return true,1,1,nil,"terrain"
end
if top.kind=="attr"then
table.remove(R)
if not forge.attr_round(top,top.now)then return false,"That thing is gone."end
table.insert(O,{kind="attr",id=top.id,mod=top.mod,was=top.was,now=top.now})
return true,1,1,nil,"attr"
end
if top.kind=="look"then
table.remove(R)
local ok,why=forge.look_round(top,top.now)
if not ok then return false,why or"That thing is gone."end
table.insert(O,{kind="look",id=top.id,was=top.was,now=top.now})
return true,1,1,nil,"look"
end
if top.kind=="melt"then
local ok,n=forge.remelt(top)
if not ok then return false,n end
table.remove(R)
return true,n,n,nil,"melt"
end
if top.kind=="delete"then
local ok,taken=iy(top)
if not ok then return false,taken end
table.remove(R)
return true,taken,taken,nil,"delete"
end
local nB=top.recipe
local wanted=#nB
local _,placed,full=a5(nB)
if placed==0 then return false,"None of that could go back here."end
table.remove(R)
OF.sounds.ui("select",OF.sounds.PICK)
if placed<wanted then
if full>0 then
return true,placed,wanted,
"Put back "..placed.." of "..wanted.." - "
..full.." of those cells are taken now.","place"
end
return true,placed,wanted,
"Put back "..placed.." of "..wanted
.." - the rest could not go here.","place"
end
return true,placed,wanted,nil,"place"
end
do
local xb={melt="Melted",delete="Deleted",swap="Swapped",terrain="Ground stroke"}
local function gP(step)
local what=xb[step.kind]or"Laid"
if step.kind=="terrain"then return what,1 end
if step.recipe~=nil then return what,#step.recipe end
local n=0
if step.batch~=nil then
for _,entry in ipairs(forge.placed)do
if entry.batch==step.batch and entry.object~=nil and entry.object.activeFlags~=0 then n=n+1 end
end
end
return what,n
end
function forge.timeline()
local out={}
for i=1,#R do
local what,n=gP(R[i])
out[#out+1]={what=what,count=n,forward=#R-i+1,taken=true}
end
local live=0
for i=#O,1,-1 do
local step=O[i]
local what,n=gP(step)
if step.kind~="place"or n>0 then
live=live+1
out[#out+1]={what=what,count=n,back=live}
end
end
return out
end
function forge.timeline_lists()
return O,R
end
function forge.timeline_jump(back,forward)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local n,done=back or forward or 0,0
for _=1,n do
local ok
if back~=nil then ok=forge.undo()else ok=forge.redo()end
if not ok then break end
done=done+1
end
if done==0 then return false,"Nothing to go back to."end
return true,OF.lang.fill(back~=nil and"Went back @ step(s)"or"Put @ step(s) again",tostring(done))
end
forge.TIMELINE_ROWS=12
function forge.timeline_rows(panel,rows)
local line=forge.timeline()
table.insert(rows,panel.with_right(panel.header_row(OF.lang.t("Undo history")),tostring(#line)))
if#line==0 then
table.insert(rows,panel.label_row(OF.lang.t("Nothing to take back yet")))
return
end
local gold=OF.util.gold()
for k,step in ipairs(line)do
if k>forge.TIMELINE_ROWS then break end
local label=OF.lang.fill(step.what.." @",tostring(step.count))
local r,g,b=255,255,255
if step.taken then r,g,b=150,150,160 elseif step.back==1 then r,g,b=gold.r,gold.g,gold.b end
local help=step.taken and OF.lang.t("taken back - press to put it again, and every step above it")
or(step.back==1 and OF.lang.t("the newest step - press to take it back")
or OF.lang.t("press to go back to before this step"))
table.insert(rows,panel.with_help(panel.with_right(panel.gated_row("spawn_object",label,r,g,b,function()
OF.util.report(forge.timeline_jump(step.back,step.forward))
end),step.taken and OF.lang.t("again")or OF.lang.fill("-@",tostring(step.back))),help))
end
end
end
local bR=12
local c0,cE
local ct=260
function forge.stamp_line(count)
if forge.build_live()then return c0(count)end
local key=forge.in_hand()
if key==nil then return false,"Pick something to place first."end
local m=gMarioStates[0]
if m==nil then return false end
count=OF.util.clamp(math.floor(tonumber(count)or 5),2,bR)
local G2=d7(m)
local placed=0
local was=forge.distance
ah()
for step=count,1,-1 do
forge.distance=OF.util.clamp(was+(step-1)*ct,
aO,aA)
if forge.place(key)then placed=placed+1 end
end
aw()
forge.distance=was
if placed==0 then return false,"Nothing was placed."end
if placed<count then
return true,placed,count,
"Placed "..placed.." of "..count.." - the rest could not go here."
end
return true,placed,count
end
function forge.stamp_ring(count)
if forge.build_live()then
return false,"A ring is a free-placing stamp, not a grid one."
end
local key=forge.in_hand()
if key==nil then return false,"Pick something to place first."end
local m=gMarioStates[0]
if m==nil then return false end
count=OF.util.clamp(math.floor(tonumber(count)or 6),2,bR)
local radius=forge.distance
local placed=0
local jq=m.faceAngle.y
ah()
for step=0,count-1 do
m.faceAngle.y=math.floor(jq+step*(0x10000/count))&0xFFFF
forge.distance=radius
if forge.place(key)then placed=placed+1 end
end
aw()
m.faceAngle.y=jq
forge.distance=radius
forge.drop()
if placed==0 then return false,"Nothing was placed."end
if placed<count then
return true,placed,count,
"Placed "..placed.." of "..count.." - the rest could not go here."
end
return true,placed,count
end
local ej=120
function forge.stamp_stairs(count)
if forge.build_live()then
return false,"A staircase is a free-placing stamp, not a grid one."
end
local key=forge.in_hand()
if key==nil then return false,"Pick something to place first."end
local m=gMarioStates[0]
if m==nil then return false end
count=OF.util.clamp(math.floor(tonumber(count)or 5),2,bR)
local placed=0
local f1=forge.distance
local h1=forge.height
ah()
for step=count,1,-1 do
forge.distance=OF.util.clamp(f1+(step-1)*ct,
aO,aA)
forge.height=h1+(step-1)*ej
if forge.place(key)then placed=placed+1 end
end
aw()
forge.distance=f1
forge.height=h1
if placed==0 then return false,"Nothing was placed."end
if placed<count then
return true,placed,count,
"Placed "..placed.." of "..count.." - the rest could not go here."
end
return true,placed,count
end
function forge.stamp_column(count)
if forge.build_live()then
return false,"A column is a free-placing stamp, not a grid one."
end
local key=forge.in_hand()
if key==nil then return false,"Pick something to place first."end
local m=gMarioStates[0]
if m==nil then return false end
count=OF.util.clamp(math.floor(tonumber(count)or 4),2,bR)
local placed=0
local h2=forge.height
ah()
for step=count,1,-1 do
forge.height=h2+(step-1)*ej
if forge.place(key)then placed=placed+1 end
end
aw()
forge.height=h2
if placed==0 then return false,"Nothing was placed."end
if placed<count then
return true,placed,count,
"Placed "..placed.." of "..count.." - the rest could not go here."
end
return true,placed,count
end
local ek=3
local function f2(side,nC)
if forge.build_live()then return cE(side,nC)end
local key=forge.in_hand()
if key==nil then return false,"Pick something to place first."end
local m=gMarioStates[0]
if m==nil then return false end
side=OF.util.clamp(math.floor(tonumber(side)or ek),2,ek)
local wanted=side*side
local placed=0
local f3=forge.distance
local h3=forge.height
local middle=(side+1)/2
ah()
for row=side,1,-1 do
if nC then
forge.height=h3+(row-1)*ej
else
forge.distance=OF.util.clamp(
f3+(row-1)*ct,
aO,aA)
end
for col=1,side do
if forge.place(key,(col-middle)*ct)then
placed=placed+1
end
end
end
aw()
forge.distance=f3
forge.height=h3
forge.drop()
if placed==0 then return false,"Nothing was placed."end
if placed<wanted then
return true,placed,wanted,
"Placed "..placed.." of "..wanted.." - the rest could not go here."
end
return true,placed,wanted
end
function forge.stamp_floor(side)
return f2(side,false)
end
function forge.stamp_wall(side)
return f2(side,true)
end
local ps=3
function forge.stamp_arch(count)
if forge.build_live()then
return false,"An arch is a free-placing stamp, not a grid one."
end
local key=forge.in_hand()
if key==nil then return false,"Pick something to place first."end
local m=gMarioStates[0]
if m==nil then return false end
count=OF.util.clamp(math.floor(tonumber(count)or 5),ps,bR)
local radius=ct*(count-1)/math.pi
local f4=forge.distance
local h4=forge.height
local placed=0
ah()
for step=count,1,-1 do
local turn=math.floor((step-1)*(0x8000/(count-1)))
forge.distance=OF.util.clamp(f4+radius*(1-coss(turn)),
aO,aA)
forge.height=h4+radius*sins(turn)
if forge.place(key)then
placed=placed+1
if forge.held~=nil then
forge.held.oFaceAnglePitch=0x4000-turn
end
end
end
aw()
forge.distance=f4
forge.height=h4
forge.drop()
if placed==0 then return false,"Nothing was placed."end
if placed<count then
return true,placed,count,
"Placed "..placed.." of "..count.." - the rest could not go here."
end
return true,placed,count
end
function forge.copy()
if forge.foreign_held()then
return false,"That one is the level's - there is no copy of it to make."
end
if forge.held==nil or forge.heldKey==nil then return false end
local yaw=forge.held.oFaceAngleYaw or 0
local pitch=forge.held.oFaceAnglePitch or 0
local ok,why=forge.place(forge.heldKey)
if ok and forge.held~=nil then
OF.spawner.face(forge.held,yaw)
forge.held.oFaceAnglePitch=pitch
end
return ok,why
end
function forge.delete_held()
if forge.held==nil then return false end
if forge.foreign_held()then
local entry=l_()
local back=forge.restore(entry)
for index,row in ipairs(forge.placed)do
if row==entry then table.remove(forge.placed,index)break end
end
forge.held=nil
forge.heldKey=nil
forge.publish_moved()
if back then
OF.notify.show("That one is the level's - put back where it stood",
"warn",4)
else
OF.notify.show("That one is gone - there was nothing left to put back",
"warn",4)
end
OF.sounds.ui("back",OF.sounds.BACK)
return true
end
local held,r8=forge.held,forge.heldKey
forge.held=nil
forge.heldKey=nil
return forge.take_out_own(held,r8)
end
function forge.take_out_own(held,fD)
local size,look=nil,nil
for index,entry in ipairs(forge.placed)do
if entry.object==held then
size,look=entry.size,entry.look
fD=fD or entry.key
table.remove(forge.placed,index)
break
end
end
forge.remember_taken(held,fD,size,look)
OF.spawner.take_down(held,fD)
forge.publish_sizes()
forge.publish_reach()
OF.sounds.ui("back",OF.sounds.BACK)
return true
end
function forge.clear()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local count,restored=0,0
if forge.auto_clear~=nil then count=count+forge.auto_clear(nil)end
for _,entry in ipairs(forge.placed)do
if entry.object~=nil then
if entry.foreign then
if forge.restore(entry)then restored=restored+1 end
else
OF.spawner.take_down(entry.object,entry.key)
count=count+1
end
end
end
forge.placed={}
forge.held=nil
forge.heldKey=nil
forge.publish_moved()
if restored>0 then
OF.notify.show("Put @ of the level's own back where they stood",
"info",4,restored)
end
aa()
aN()
forge.publish_sizes()
forge.publish_reach()
return true,count
end
do
local aq=nil
local ao=nil
local group=nil
function forge.group_state()return group end
function forge.born_repeat()
local fE=nil
if group~=nil then
fE={}
for _,row in ipairs(group.members)do fE[row.entry]=true end
end
local now=get_global_timer()
for _,e in ipairs(forge.placed)do
local o=e.object
if o and now-(forge.born[o.oSyncID]or-99)<=forge.GONE_RECENT+forge.GONE_WAIT and o.activeFlags~=0
and o~=forge.held and not e.foreign and not(fE~=nil and fE[e])then
local row=forge.mover_row({key=e.key,x=o.oPosX,y=o.oPosY,z=o.oPosZ,
yaw=o.oFaceAngleYaw},o)
if OF.logic~=nil then OF.logic.replacing=true end
local made=forge.spawn_row(row,row.x,row.y,row.z,row.yaw,0)
if OF.logic~=nil then OF.logic.replacing=nil end
if made then
OF.spawner.face(made,row.yaw)
made.oFaceAnglePitch=o.oFaceAnglePitch
OF.spawner.take_down(o,e.key)
e.object=made
aK(made,e.size or J)
forge.publish_at(made,e.key)
end
end
end
forge.publish_sizes()
end
local bB={}
local aR=0
local nD=0x8000
local function inside(box,x,y,z)
return x>=box.minX and x<=box.maxX
and y>=box.minY and y<=box.maxY
and z>=box.minZ and z<=box.maxZ
end
local function el(entry)
if entry==nil or entry.foreign then return false end
local object=entry.object
if object==nil or object.activeFlags==0 then return false end
if entry.key~=nil and OF.util.asks(OF.spawner,"is_building")
and OF.spawner.is_building(entry.key)then
return false
end
return true
end
function forge.selection()
if aq==nil or ao==nil then return nil end
return{
minX=math.min(aq.x,ao.x),
minY=math.min(aq.y,ao.y),
minZ=math.min(aq.z,ao.z),
maxX=math.max(aq.x,ao.x),
maxY=math.max(aq.y,ao.y),
maxZ=math.max(aq.z,ao.z),
}
end
function forge.marks()
if aq==nil then return 0 end
if ao==nil then return 1 end
return 2
end
function forge.mark(m)
m=m or gMarioStates[0]
if m==nil then return false end
local at=forge.aim_spot(m)
if aq==nil or ao~=nil then
aq,ao=at,nil
OF.sounds.ui("move",OF.sounds.MOVE)
return true,1
end
ao=at
OF.sounds.ui("select",OF.sounds.PICK)
return true,2
end
function forge.clear_selection()
aq,ao=nil,nil
if group~=nil and group.moved~=nil then forge.group_publish(group)end
group=nil
return true
end
function forge.selected()
local box=forge.selection()
local found={}
if box==nil then return found end
for _,entry in ipairs(forge.placed)do
if el(entry)
and inside(box,entry.object.oPosX,entry.object.oPosY,
entry.object.oPosZ)then
table.insert(found,entry)
end
end
return found
end
local pt={}
function forge.selected_count()
if aq==nil or ao==nil then return 0 end
local box=pt
box.minX,box.maxX=math.min(aq.x,ao.x),math.max(aq.x,ao.x)
box.minY,box.maxY=math.min(aq.y,ao.y),math.max(aq.y,ao.y)
box.minZ,box.maxZ=math.min(aq.z,ao.z),math.max(aq.z,ao.z)
local n=0
for _,entry in ipairs(forge.placed)do
if el(entry)and inside(box,entry.object.oPosX,entry.object.oPosY,entry.object.oPosZ)then
n=n+1
end
end
return n
end
local function jr(box)
return(box.minX+box.maxX)/2,box.minY,(box.minZ+box.maxZ)/2
end
local function pu(dx,dz,yaw)
yaw=math.floor(yaw)
local s,c=sins(yaw),coss(yaw)
return dx*c+dz*s,dz*c-dx*s
end
function forge.group_form()
local kX=forge.selected()
if#kX==0 then
return false,"Mark a box round something of yours first."
end
local box=forge.selection()
local x,y,z=jr(box)
local rows={}
for _,entry in ipairs(kX)do
local object=entry.object
table.insert(rows,{
entry=entry,
dx=object.oPosX-x,
dy=object.oPosY-y,
dz=object.oPosZ-z,
yaw=object.oFaceAngleYaw or 0,
pitch=object.oFaceAnglePitch or 0,
})
end
group={x=x,y=y,z=z,yaw=0,members=rows}
OF.sounds.ui("select",OF.sounds.PICK)
return true,#rows
end
function forge.group_count()
if group==nil then return 0 end
return#group.members
end
function forge.group_release()
if group==nil then return false,"Nothing is grouped."end
local n=#group.members
if group.moved~=nil then forge.group_publish(group)end
group=nil
OF.sounds.ui("back",OF.sounds.BACK)
return true,n
end
local function js(object,dx,dz,Ae)
object.oVelX=dx
object.oVelZ=dz
object.oAngleVelYaw=Ae
end
local function rebuild(Af)
if group==nil then return 0 end
local l5={}
for _,row in ipairs(group.members)do
local object=row.entry.object
if object~=nil and object.activeFlags~=0 then
local Ag,Ah=object.oPosX,object.oPosZ
local Ii,Ij=pu(row.dx,row.dz,group.yaw)
object.oPosX=group.x+Ii
object.oPosY=group.y+row.dy
object.oPosZ=group.z+Ij
object.oHomeX,object.oHomeY,object.oHomeZ=
object.oPosX,object.oPosY,object.oPosZ
OF.spawner.face(object,(row.yaw+group.yaw)%0x10000)
object.oFaceAnglePitch=row.pitch
js(object,object.oPosX-Ag,object.oPosZ-Ah,Af)
OF.util.optional("obj_update_gfx_pos_and_angle",nil,object)
table.insert(l5,row)
end
end
group.members=l5
return#l5
end
function forge.group_move(dx,dy,dz)
if group==nil then return false,"Nothing is grouped."end
group.x=group.x+(tonumber(dx)or 0)
group.y=group.y+(tonumber(dy)or 0)
group.z=group.z+(tonumber(dz)or 0)
local n=rebuild(0)
if n==0 then
group=nil
return false,"Nothing of that group is still standing."
end
group.moved=get_global_timer~=nil and get_global_timer()or 0
return true,n
end
local function l6(step)
local d=step%0x10000
if d>nD then d=d-0x10000 end
return d
end
function forge.group_turn(nE,scale)
if group==nil then return false,"Nothing is grouped."end
local step=math.floor(
co*((nE or 1)<0 and-1 or 1)*(scale or 1))
group.yaw=(group.yaw+step)%0x10000
local n=rebuild(l6(step))
if n==0 then
group=nil
return false,"Nothing of that group is still standing."
end
group.moved=get_global_timer~=nil and get_global_timer()or 0
return true,n
end
local bO={}
forge.GROUP_SETTLE=15
forge.GROUP_PER_FRAME=24
function forge.group_publish(g)
g=g or group
if g==nil then return 0 end
local n=0
for _,row in ipairs(g.members or{})do
local e=row.entry
if e~=nil and e.object~=nil and e.object.activeFlags~=0 and not e.foreign then
bO[#bO+1]={object=e.object,key=e.key}
n=n+1
end
end
g.moved=nil
return n
end
function forge.group_publish_tick()
local now=get_global_timer~=nil and get_global_timer()or 0
if group~=nil and group.moved~=nil and now-group.moved>=forge.GROUP_SETTLE then
forge.group_publish(group)
end
local l7=0
while#bO>0 and l7<forge.GROUP_PER_FRAME do
local item=table.remove(bO,1)
if item.object.activeFlags~=0 and forge.held~=item.object then
forge.publish_at(item.object,item.key)
l7=l7+1
end
end
return l7
end
local function jt()
if group~=nil and rebuild(0)==0 then group=nil end
if#bO>0 or(group~=nil and group.moved~=nil)then forge.group_publish_tick()end
end
hook_event(HOOK_UPDATE,jt,{group="FREE",lend="of_forge.lua"})
function forge.copy_selection()
local kY=forge.selected()
if#kY==0 then
return false,"Mark a box round something of yours first."
end
local box=forge.selection()
local x,y,z=jr(box)
local rows={}
for _,entry in ipairs(kY)do
local object=entry.object
table.insert(rows,forge.mover_row({
key=entry.key,
dx=object.oPosX-x,
dy=object.oPosY-y,
dz=object.oPosZ-z,
yaw=object.oFaceAngleYaw or 0,
pitch=object.oFaceAnglePitch or 0,
size=entry.size or J,
},object,x,y,z))
end
bB=rows
aR=0
forge.clipboardFrame=OF.util.lean_frame(0)or 0
OF.sounds.ui("select",OF.sounds.PICK)
return true,#rows
end
function forge.paste_turn(from,to,spin)
local M=OF.gravaxes
from,to,spin=from or 0,to or 0,math.floor(spin or 0)
if(from==to and(from==0 or spin%0x10000==0))or M==nil or not M.valid(from)or not M.valid(to)then
return nil
end
local function nF(x,y,z)
local Ai,Ik,Aj=M.to_local(from,x,y,z)
Ai,Aj=pu(Ai,Aj,spin)
return M.to_world(to,Ai,Ik,Aj)
end
local function pv(u)
for d=0,5 do
local x,y,z=M.to_world(d,0,1,0)
if math.abs(x-u[1])<0.01 and math.abs(y-u[2])<0.01 and math.abs(z-u[3])<0.01 then return d end
end
return 0
end
local function Ak(row)
local Al,Am,An,Ao,Ap,Aq,Ar,As,At=M.euler_to_basis(row.pitch or 0,row.yaw or 0,row.roll or 0)
Al,Am,An=nF(Al,Am,An)
Ao,Ap,Aq=nF(Ao,Ap,Aq)
Ar,As,At=nF(Ar,As,At)
local p,y,r=M.basis_to_euler(Al,Am,An,Ao,Ap,Aq,Ar,As,At)
local Il,Im,Io=nF(M.to_world(row.grav or 0,0,1,0))
local pw=pv({Il,Im,Io})
local out={}
for k,v in pairs(row)do out[k]=v end
out.yaw,out.pitch=(y-spin)%0x10000,p
out.grav=pw~=0 and pw or nil
out.roll=pw~=0 and r%0x10000 or nil
return{row=out,p=p,y=y%0x10000,r=r%0x10000,grav=out.grav}
end
return{vec=nF,pose=Ak}
end
function forge.paste_pose(object,key,dK)
object.oFaceAnglePitch,object.oFaceAngleYaw,object.oFaceAngleRoll=dK.p,dK.y,dK.r
object.oMoveAngleYaw=OF.util.asks(OF.spawner,"move_yaw")and OF.spawner.move_yaw(object,dK.y)or dK.y
local nG=object.header~=nil and object.header.gfx or nil
if nG~=nil and nG.angle~=nil then nG.angle.x,nG.angle.y,nG.angle.z=dK.p,dK.y,dK.r end
forge.thingGrav[object]=dK.grav
forge.thingGravKey[object]=dK.grav~=nil and key or nil
end
function forge.clipboard_count()
return#bB
end
function forge.forget_copy()
bB={}
aR=0
return true
end
local function h5()
if group~=nil then
local rows={}
for _,row in ipairs(group.members)do
if el(row.entry)then table.insert(rows,row.entry)end
end
return rows
end
return forge.selected()
end
function forge.delete_count()
return#h5()
end
function forge.delete_selection()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local kZ=h5()
if#kZ==0 then
return false,"Mark a box round something of yours first."
end
local ju={}
local nH={}
for _,entry in ipairs(kZ)do
local object=entry.object
nH[entry]=true
table.insert(ju,forge.mover_row({
key=entry.key,
x=object.oPosX,
y=object.oPosY,
z=object.oPosZ,
yaw=object.oFaceAngleYaw or 0,
pitch=object.oFaceAnglePitch or 0,
size=entry.size or J,
},object))
end
group=nil
for index=#forge.placed,1,-1 do
local entry=forge.placed[index]
if nH[entry]then
if forge.held==entry.object then
forge.held=nil
forge.heldKey=nil
end
OF.spawner.take_down(entry.object,entry.key)
table.remove(forge.placed,index)
end
end
bW(ju)
aa()
forge.publish_sizes()
forge.publish_reach()
OF.sounds.ui("back",OF.sounds.BACK)
return true,#ju
end
forge.MELT_PACE=15
forge.MELT_RETRY=150
forge.MELT_TRIES=4
forge.meltQueue=forge.meltQueue or{}
forge.meltCodes=nil
local function h6(key)
local S=OF.spawner
local list,build=S.LIST or{},S.BUILD_LIST or{}
local C=forge.meltCodes
if C==nil or C.n~=#list or C.b~=#build then
C={n=#list,b=#build,at={}}
for i,e in ipairs(list)do if e.key~=nil and C.at[e.key]==nil then C.at[e.key]=i end end
for j,e in ipairs(build)do if e.key~=nil and C.at[e.key]==nil then C.at[e.key]=-j end end
forge.meltCodes=C
end
return C.at[key]
end
forge.melt_code=h6
local function h7(o,model)
if type(model)~="number"or type(obj_has_model_extended)~="function"then return false end
local ok,v=pcall(obj_has_model_extended,o,model)
return ok and(v==1 or v==true)
end
function forge.melt_look(entry)
local S=OF.spawner
local o=entry~=nil and entry.object or nil
if o==nil or o.activeFlags==0 then return nil,"gone"end
local nI=S.find(entry.key)
if nI==nil then return nil,"moving"end
local ux=(S.is_building(entry.key)or nI.decorWord~=nil)
and not(OF.util.asks(OF.terrain,"_")and OF.terrain._.tricks~=nil
and(OF.terrain._.tricks.TRICK_KEYS or{})[entry.key]~=nil)and nI.span==nil
if not ux then return nil,"moving"end
local code=h6(entry.key)
if code==nil then return nil,"moving"end
local flags=0
if h7(o,S.SHAPE_MODEL_ID)then
flags=flags|1
else
local model=S.look_of(nI,nil)
if(S.WATER_MODELS or{})[model]or(S.LAVA_MODELS or{})[model]then return nil,"moving"end
if not h7(o,model)then return nil,"moving"end
end
local g=o.header.gfx
local s,DD,DE=g.scale.x,g.scale.y,g.scale.z
if math.abs(DD-s)>0.001 or math.abs(DE-s)>0.001 then flags=flags|2 end
if S.is_building(entry.key)or o.collisionData~=nil then flags=flags|4 end
if nI.material=="ice"then flags=flags|8 end
return{code=code,x=o.oPosX,y=o.oPosY,z=o.oPosZ,
ax=o.oFaceAnglePitch or 0,ay=o.oFaceAngleYaw or 0,az=o.oFaceAngleRoll or 0,s=s,sy=DD,sz=DE,
flags=flags,params=o.oBehParams or 0}
end
local function nJ(r9)
local looks,jv,rows,kept={},{},{},0
for _,entry in ipairs(r9)do
local look=forge.melt_look(entry)
if look==nil then
kept=kept+1
else
local object=entry.object
looks[#looks+1]=look
rows[#rows+1]=entry
jv[#jv+1]=forge.mover_row({
key=entry.key,x=object.oPosX,y=object.oPosY,z=object.oPosZ,
yaw=object.oFaceAngleYaw or 0,pitch=object.oFaceAnglePitch or 0,
size=entry.size or J,
},object)
end
end
return looks,jv,rows,kept
end
function forge.melt_busy()
for _,q in ipairs(forge.meltQueue)do
if q.auto==nil then return true end
end
return false
end
function forge.melt_auto_busy()
for _,q in ipairs(forge.meltQueue)do
if q.auto~=nil then return true end
end
return false
end
function forge.melt_entries(sb,auto)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local TR=OF.terrain
if TR==nil or type(TR.melt_events)~="function"or not TR.ready()then
return false,"Melting needs the terrain engine, which this game does not have."
end
if not TR.door_open()then return false,"Nothing melts during a round."end
if forge.melt_busy()then return false,"Still melting the last one."end
if auto and forge.melt_auto_busy()then return false,"busy"end
local looks,gQ,rows,kept=nJ(sb)
if auto then
if#looks==0 then return false,"nothing"end
local nK=TR.melt_events(looks)
if nK==nil then return false,"scaled"end
return true,forge.auto_queue(nK,rows,gQ)
end
if#looks==0 then
return false,kept>0 and"Only blocks, shapes and decor melt - these all move."or"Nothing to melt."
end
local jw,why=TR.melt_events(looks)
if jw==nil then
return false,why=="scaled"and"Melting works at the course's own size - set the level size back first."
or"That cannot melt here."
end
local at=1
local action={kind="melt",recipe=gQ,handles={},pending=#jw}
for _,xc in ipairs(jw)do
local mine,steps={},{}
for k=at,at+xc.count-1 do mine[#mine+1]=rows[k];steps[#steps+1]=gQ[k]end
at=at+xc.count
action.handles[#action.handles+1]=xc.h
forge.meltQueue[#forge.meltQueue+1]={ev=xc,rows=mine,steps=steps,action=action,tries=0}
end
group=nil
table.insert(O,{kind="melt",recipe=gQ,action=action})
while#O>aD do table.remove(O,1)end
aa()
forge.meltTotal,forge.meltDone=#looks,0
OF.sounds.ui("select",OF.sounds.PICK)
return true,#looks,kept
end
local function gq(entry)
return entry~=nil and not entry.foreign and entry.tint==nil and entry.object~=nil
and entry.object.activeFlags~=0
end
function forge.melt_in_box()
if group~=nil then
local rows={}
for _,row in ipairs(group.members)do
if gq(row.entry)then rows[#rows+1]=row.entry end
end
return rows
end
local box=forge.selection()
local out={}
if box==nil then return out end
for _,entry in ipairs(forge.placed)do
if gq(entry)then
local o=entry.object
if o.oPosX>=box.minX-1 and o.oPosX<=box.maxX+1 and o.oPosY>=box.minY-1
and o.oPosY<=box.maxY+1 and o.oPosZ>=box.minZ-1 and o.oPosZ<=box.maxZ+1 then
out[#out+1]=entry
end
end
end
return out
end
function forge.melt_selection()
local k_=forge.melt_in_box()
if#k_==0 then return false,"Mark a box round something of yours first."end
return forge.melt_entries(k_)
end
function forge.melt_build()
local fF={}
for _,entry in ipairs(forge.placed)do
if gq(entry)then fF[#fF+1]=entry end
end
if#fF==0 then return false,"You have nothing built here."end
return forge.melt_entries(fF)
end
function forge.melt_said(whole)
local ok,n,kept=(whole and forge.melt_build or forge.melt_selection)()
if not ok then OF.util.report(false,n);return false end
if(kept or 0)>0 then
OF.notify.show("Melting @ into the level - @ moving pieces stay - L+B unmelts","info",4,n,kept)
else
OF.notify.show("Melting @ into the level - L+B unmelts","info",4,n)
end
return true
end
local function fa(h)
for _,q in ipairs(forge.meltQueue)do
if q.ev.h==h and q.applied==nil then q.applied=0 end
end
end
forge.melt_applied=fa
local function hs(q)
if q.auto~=nil then forge.auto_melted(q.auto)end
local nL={}
for _,entry in ipairs(q.rows)do nL[entry]=true end
for index=#forge.placed,1,-1 do
local entry=forge.placed[index]
if nL[entry]then
if forge.held==entry.object then forge.held,forge.heldKey=nil,nil end
if entry.object~=nil and entry.object.activeFlags~=0 then
OF.spawner.take_down(entry.object,entry.key)
end
table.remove(forge.placed,index)
end
end
if q.auto==nil then forge.meltDone=(forge.meltDone or 0)+#q.rows end
end
function forge.melt_forget(q)
if q.auto~=nil then forge.auto_forget(q.auto)return end
local A=q.action
local drop={}
for _,row in ipairs(q.steps or{})do drop[row]=true end
for k=#A.recipe,1,-1 do
if drop[A.recipe[k]]then table.remove(A.recipe,k)end
end
for k=#A.handles,1,-1 do
if A.handles[k]==q.ev.h then table.remove(A.handles,k)end
end
end
function forge.melt_tick()
local Q=forge.meltQueue
if#Q==0 then return end
local Ip=OF.terrain
local changed=false
for i=#Q,1,-1 do
local q=Q[i]
if q.applied~=nil then
q.applied=q.applied+1
if q.applied>=6 then
hs(q)
if q.action~=nil then q.action.pending=q.action.pending-1 end
table.remove(Q,i)
changed=true
end
end
end
forge.meltClock=(forge.meltClock or 0)+1
if forge.meltClock>=(forge.meltNext or 0)then
for i,q in ipairs(Q)do
if q.applied==nil and(q.sentAt==nil or forge.meltClock-q.sentAt>forge.MELT_RETRY)then
if q.tries>=forge.MELT_TRIES then
if q.action~=nil then q.action.pending=q.action.pending-1 end
table.remove(Q,i)
forge.melt_forget(q)
if q.auto==nil then OF.notify.show("Some pieces could not melt and stay standing","warn",3)end
else
q.tries,q.sentAt=q.tries+1,forge.meltClock
Ip.melt_send(q.ev)
end
forge.meltNext=forge.meltClock+forge.MELT_PACE
break
end
end
end
if changed then
forge.publish_sizes()
forge.publish_reach()
end
end
function forge.unmelt(entry)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if entry.action.pending>0 then return false,"Still melting - a moment."end
local Iq=OF.terrain
local free=OF.util.asks(OF.spawner,"free")and OF.spawner.free()or#entry.recipe
if free<#entry.recipe then
return false,"No room to bring "..#entry.recipe.." pieces back - "..free.." free."
end
av=true
local xd,placed=a5(entry.recipe,true)
av=false
if placed==0 then return false,"None of that could come back here."end
local Au=entry.action.handles
for i=1,#Au,50 do
local part={}
for k=i,math.min(#Au,i+49)do part[#part+1]=Au[k]end
Iq.unmelt(part)
end
table.insert(R,{kind="melt",batch=xd})
while#R>aV do table.remove(R,1)end
OF.sounds.ui("select",OF.sounds.PICK)
return true,nil,placed,"restore"
end
function forge.remelt(top)
local fG={}
for _,entry in ipairs(forge.placed)do
if entry.batch==top.batch and entry.object~=nil and entry.object.activeFlags~=0 then
fG[#fG+1]=entry
end
end
if#fG==0 then return false,"Nothing of that is standing to melt again."end
local keep=R
local ok,n=forge.melt_entries(fG)
R=keep
return ok,n
end
function forge.melt_listen()
if forge.meltListening or OF.terrain==nil or type(OF.terrain.on)~="function"then return end
forge.meltListening=true
OF.terrain.on("op",function(sc,result)
if sc~=nil and sc.op=="melt"and#forge.meltQueue>0 then fa(sc.h)end
if sc~=nil and sc.op=="melt"and forge.auto_doubled~=nil then forge.auto_doubled(sc)end
end)
end
hook_event(HOOK_UPDATE,function()
forge.melt_listen()
forge.melt_tick()
end,{group="FREE",lend="of_forge.lua"})
hook_event(HOOK_ON_LEVEL_INIT,function()
forge.meltQueue={}
if forge.auto_reset~=nil then forge.auto_reset()end
end,{group="FREE",lend="of_forge.lua"})
local function px(n)
if not OF.util.asks(OF.spawner,"fair_share")then return true,n end
local share=OF.spawner.fair_share(n)
return n<=share,share
end
function forge.paste(m)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if#bB==0 then return false,"Nothing has been copied."end
m=m or gMarioStates[0]
if m==nil then return false end
local fits,free=px(#bB)
if not fits then
return false,"This copy is "..#bB
.." and there is space for "..free..". Nothing was placed."
end
if not forge.open then
local ok,why=forge.toggle()
if not ok then return false,why end
end
local at=forge.aim_spot(m)
local turn=forge.paste_turn(forge.clipboardFrame or 0,OF.util.lean_frame(0)or 0,aR)
aa()
local xe=ah()
local placed=0
for _,row in ipairs(bB)do
local DF,DG=pu(row.dx,row.dz,aR)
local DH=row.dy
local l8=nil
if turn~=nil then
DF,DH,DG=turn.vec(row.dx,row.dy,row.dz)
l8=turn.pose(row)
row=l8.row
end
local object=forge.spawn_row(row,
at.x+DF,at.y+DH,at.z+DG,(row.yaw+aR)%0x10000,aR)
if object~=nil then
OF.spawner.face(object,(row.yaw+aR)%0x10000)
object.oFaceAnglePitch=row.pitch
if l8~=nil then forge.paste_pose(object,row.key,l8)end
forge.publish_at(object,row.key)
local size=row.size
if size~=J and#cL()>=bJ then
size=J
end
table.insert(forge.placed,
{object=object,key=row.key,size=size,batch=xe,tint=row.tint})
aK(object,size)
placed=placed+1
end
end
aw()
forge.publish_sizes()
forge.publish_reach()
if placed==0 then
OF.sounds.ui("back",OF.sounds.BACK)
return false,"None of that could go here."
end
OF.sounds.ui("select",OF.sounds.PICK)
return true,placed
end
function forge.mark_at(which)
local corner=(which==2)and ao or aq
if corner==nil then return nil end
return{x=corner.x,y=corner.y,z=corner.z}
end
function forge.group_frame()
if group==nil then return nil end
local jx,l9,ma,mb,mc,md
local gr=0
for _,row in ipairs(group.members)do
local object=row.entry.object
if object~=nil and object.activeFlags~=0 then
local x,y,z=object.oPosX,object.oPosY,object.oPosZ
if type(x)=="number"and type(y)=="number"
and type(z)=="number"then
if jx==nil then
jx,mb=x,x
l9,mc=y,y
ma,md=z,z
else
if x<jx then jx=x end
if x>mb then mb=x end
if y<l9 then l9=y end
if y>mc then mc=y end
if z<ma then ma=z end
if z>md then md=z end
end
gr=gr+1
end
end
end
return{
x=group.x,y=group.y,z=group.z,yaw=group.yaw,
count=gr,
minX=jx,minY=l9,minZ=ma,
maxX=mb,maxY=mc,maxZ=md,
}
end
hook_event(HOOK_ON_LEVEL_INIT,function()
aq,ao=nil,nil
group=nil
for i=#bO,1,-1 do bO[i]=nil end
end,{group="FREE",lend="of_forge.lua"})
end
forge.select_on=false
forge.selectFromBuild=false
function forge.select_live()
return forge.open==true and forge.select_on==true
end
function forge.select_verb()
if forge.group_count()>0 then return"let the build go"end
if forge.marks()>=2 and forge.selected_count()>0 then
return"grab what is in the box"
end
if forge.marks()>=2 then return"start a new box"end
if forge.marks()==1 then return"mark the other corner"end
return"mark a corner"
end
function forge.select_toggle()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
forge.select_on=not forge.select_on
if forge.select_on then
forge.drop()
forge.selectFromBuild=forge.build_on==true
forge.build_on=false
OF.notify.show(
"Marking - B marks a corner, R+B drops the box, L+Z copies",
"info",5)
else
forge.clear_selection()
local back=forge.selectFromBuild==true and forge.build_count()>0
forge.selectFromBuild=false
if back then
forge.build_on=true
OF.notify.show("Building - B lays a @, R+B takes one out","info",4,
OF.lang.t(forge.build_name()or""))
else
OF.notify.show("Free placing again - B puts down what the bar holds",
"info",4)
end
end
return true
end
function forge.select_clear()
local held=forge.group_count()
local xf=forge.marks()
forge.clear_selection()
OF.sounds.ui("back",OF.sounds.BACK)
if held>0 then
OF.notify.show("Let the build go - @ still standing where it is",
"info",3,held)
elseif xf>0 then
OF.notify.show("Box dropped","info",3)
end
return true
end
function forge.select_act(m)
m=m or gMarioStates[0]
if forge.group_count()>0 then
local ok,n=forge.group_release()
if not ok then return false,n end
OF.notify.show("Let go - @ standing where the build is now",
"good",3,n)
return true,n
end
if forge.marks()>=2 and forge.selected_count()>0 then
local ok,n=forge.group_form()
if not ok then return false,n end
OF.notify.show("The build is in hand - @ in it, and the cursor carries it",
"good",4,n)
return true,n
end
local ok,qH=forge.mark(m)
if not ok then return false,"There is nobody here to mark a corner for."end
if qH==1 then
OF.notify.show("One corner down - B marks the other","info",3)
else
OF.notify.show("Box marked - @ of yours inside it","good",3,
forge.selected_count())
end
return true,qH
end
function forge.headroom()
if not OF.util.asks(OF.spawner,"free")then return nil end
return OF.spawner.free()
end
local bS=nil
local function kB(m)
if m==nil or not forge.select_live()or forge.group_count()==0 then
bS=nil
return false
end
local at=forge.aim_spot(m)
if bS~=nil then
local dx=at.x-bS.x
local dy=at.y-bS.y
local dz=at.z-bS.z
if dx~=0 or dy~=0 or dz~=0 then
forge.group_move(dx,dy,dz)
end
end
bS=at
return true
end
local c1=64
function forge.bounds(object)
if object==nil then return nil end
local gs,jy,jz,jA,jB,jC
local count=object.numSurfaces
if type(count)=="number"and count>0
and OF.util.binding("obj_get_surface_from_index")~=nil then
if count>c1 then count=c1 end
for index=0,count-1 do
local fH=obj_get_surface_from_index(object,index)
if fH~=nil then
for _,vertex in ipairs({fH.vertex1,fH.vertex2,
fH.vertex3})do
if vertex~=nil then
local pz,pA,pB=vertex.x,vertex.y,vertex.z
if type(pz)=="number"and type(pA)=="number"
and type(pB)=="number"then
if gs==nil then
gs,jA=pz,pz
jy,jB=pA,pA
jz,jC=pB,pB
else
if pz<gs then gs=pz end
if pz>jA then jA=pz end
if pA<jy then jy=pA end
if pA>jB then jB=pA end
if pB<jz then jz=pB end
if pB>jC then jC=pB end
end
end
end
end
end
end
end
if gs~=nil then
local Ir=object.oPosX or 0
local Is=object.oPosY or 0
local It=object.oPosZ or 0
return{
halfX=(jA-gs)*0.5,halfY=(jB-jy)*0.5,
halfZ=(jC-jz)*0.5,
offX=(jA+gs)*0.5-Ir,
offY=(jB+jy)*0.5-Is,
offZ=(jC+jz)*0.5-It,
solid=true,
}
end
local radius=object.hitboxRadius
local height=object.hitboxHeight
if type(radius)~="number"or type(height)~="number"then return nil end
if radius<=0 or height<=0 then return nil end
local down=object.hitboxDownOffset
if type(down)~="number"then down=0 end
return{
halfX=radius,halfY=height*0.5,halfZ=radius,
offX=0,offY=height*0.5-down,offZ=0,
solid=false,
}
end
forge.build_on=false
forge.build_pick=1
forge.pick_blocks=false
function forge.build_live()
return forge.open==true and forge.build_on==true
end
function forge.build_count()
return#((OF.spawner or{}).BUILD_LIST or{})
end
local function aj(step)
local list=(OF.spawner or{}).BUILD_LIST or{}
if#list==0 then return nil end
return list[((math.floor(step or 1)-1)%#list)+1]
end
forge.build_entry=aj
function forge.build_name(step)
local entry=aj(step or forge.build_pick)
return entry~=nil and entry.name or nil
end
function forge.build_key(step)
local entry=aj(step or forge.build_pick)
return entry~=nil and entry.key or nil
end
forge.build_turn=0
forge.build_flip=false
local mf={[0]="not turned","turned 90","turned 180","turned 270"}
function forge.build_turn_name()
return mf[forge.build_turn%4]
end
function forge.view_yaw(m)
m=m or gMarioStates[0]
if m==nil then return 0 end
local uy=m.area~=nil and m.area.camera or nil
if uy~=nil and type(uy.yaw)=="number"then
return math.floor(uy.yaw+0x8000)%0x10000
end
return math.floor(tonumber(m.faceAngle.y)or 0)%0x10000
end
function forge.build_yaw()
local turn=(forge.build_turn%4)*0x4000
local entry=aj(forge.build_pick)
if entry~=nil and entry.slope~=nil then
return OF.spawner.quarter_yaw((forge.view_yaw()+0x8000+turn)%0x10000)
end
return OF.spawner.quarter_yaw(turn)
end
function forge.build_flippable(step)
local entry=aj(step or forge.build_pick)
return entry~=nil and entry.flipped~=nil
end
function forge.build_place_key(step)
local entry=aj(step or forge.build_pick)
if entry==nil then return nil end
if forge.build_flip and entry.flipped~=nil then return entry.flipped end
return forge.build_key(step)
end
function forge.build_said()
local name=OF.lang.t(forge.build_name()or"")
local nM=OF.lang.t(forge.build_turn_name())
if forge.build_flip and forge.build_flippable()then
return OF.lang.fill("@, @, upside down",name,nM)
end
return OF.lang.fill("@, @",name,nM)
end
function forge.build_turn_by(step)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
step=math.floor(tonumber(step)or 1)
forge.build_turn=(forge.build_turn+step)%4
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
function forge.build_flip_toggle()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if not forge.build_flippable()then
return false,"Only slopes, corners and slabs turn upside down."
end
forge.build_flip=not forge.build_flip
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
function forge.build_rise()
local entry=aj(forge.build_pick)
if entry==nil or entry.slope==nil or entry.flat or entry.roof then return nil end
local yaw=forge.build_yaw()
return-sins(yaw),-coss(yaw)
end
function forge.set_build(step)
if type(step)~="number"then return false end
if forge.build_count()==0 then
return false,"This build has no blocks to build with."
end
forge.build_pick=((math.floor(step)-1)%forge.build_count())+1
forge.prefabPick=nil
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
do
forge.SHAPE_FAMILIES={
{name="Blocks",shapes={"cube","slab","plate","slab2","slab4","plate2","plate4"}},
{name="Ramps",shapes={"slope","outer","inner","ridge","pyramid"}},
{name="Wedges",shapes={"wedge","wedgetip","wedgeouter","wedgeinner",
"wedgetipouter","wedgetipinner"}},
{name="Stairs",shapes={"stairs","outerstairs","innerstairs"}},
{name="Walls",shapes={"wall","wallcorner","wallt","wallcross","panel","prism",
"wall2","wall4","panel2","panel4"}},
{name="Fences",shapes={"fence","fencecorner"}},
{name="Columns",shapes={"pillar","pole","roundcorner"}},
{name="Openings",shapes={"doorway","window","arch"}},
}
forge.SHAPE_NAMES={
cube="Cube",slab="Slab",slope="Slope",outer="Outer corner",
inner="Inner corner",stairs="Stairs",outerstairs="Outer corner stairs",
innerstairs="Inner corner stairs",wall="Wall",wallcorner="Wall corner",
prism="Diagonal half",fence="Fence",fencecorner="Fence corner",
pillar="Pillar",arch="Arch",
plate="Plate",ridge="Ridge",pyramid="Pyramid",wedge="Wedge",
wedgetip="Wedge tip",wedgeouter="Wedge outer",wedgeinner="Wedge inner",
wedgetipouter="Tip outer",wedgetipinner="Tip inner",wallt="Wall T",
wallcross="Wall cross",panel="Panel",pole="Pole",
roundcorner="Round corner",doorway="Doorway",window="Window",
slab2="Slab, 2 long",slab4="Slab, 4 long",plate2="Plate, 2 long",
plate4="Plate, 4 long",wall2="Wall, 2 long",wall4="Wall, 4 long",
panel2="Panel, 2 long",panel4="Panel, 4 long",
}
local jD={}
for f,family in ipairs(forge.SHAPE_FAMILIES)do
for v,shape in ipairs(family.shapes)do jD[shape]={f,v}end
end
local eo={}
function forge.shape_of(entry)
if entry==nil then return nil end
return entry.shape or entry.slope or"cube"
end
function forge.material_of(entry)
if entry==nil then return nil end
if entry.decor~=nil then return nil end
if entry.material~=nil then return entry.material end
local key=tostring(entry.key or"")
if entry.slope==nil then return(key:gsub("^blk",""))end
return key:sub(#entry.slope+1)
end
local kit={list=nil,count=-1,at={},materials={}}
local function fc()
local list=(OF.spawner or{}).BUILD_LIST or{}
if kit.list==list and kit.count==#list and kit.first==list[1]
and kit.last==list[#list]then
return kit
end
kit.list,kit.count,kit.first,kit.last=list,#list,list[1],list[#list]
kit.at,kit.materials,kit.counts={},{},{}
local seen={}
for index,entry in ipairs(list)do
local material,shape=forge.material_of(entry),forge.shape_of(entry)
if material~=nil and shape~=nil then
if not seen[material]then
seen[material]=true
table.insert(kit.materials,material)
end
if kit.at[material..":"..shape]==nil then
kit.counts[material]=(kit.counts[material]or 0)+1
end
kit.at[material..":"..shape]=index
end
end
return kit
end
function forge.shape_count(material)
if material==nil then return 0 end
return fc().counts[material]or 0
end
function forge.build_shape()
return forge.shape_of(aj(forge.build_pick))
end
function forge.build_material()
return forge.material_of(aj(forge.build_pick))
end
forge.BIS_ALIAS={
grassblock="grass",
grasscliffcube="grass",
grassdrycube="grassdry",
grasslushcube="grasslush",
logacaciatop="acacialog",
logbambootop="bamboolog",
logbirchtop="birchlog",
logcherrytop="cherrylog",
logdarktop="darklog",
logghosttop="ghostlog",
logjungletop="junglelog",
mangrovelog="logmangrovetop",
mosscube="moss",
mysticlog="logmystictop",
oaklog="logoaktop",
pinelog="logpinetop",
sandblock="sand",
sanddirtcube="sand",
snowcliffcube="snowblock",
snowfresh="snowblock",
stripacacialog="logstripacaciatop",
stripbamboolog="logstripbambootop",
stripbirchlog="logstripbirchtop",
stripcherrylog="logstripcherrytop",
stripdarklog="logstripdarktop",
stripghostlog="logstripghosttop",
stripjunglelog="logstripjungletop",
stripmangrovelog="logstripmangrovetop",
stripmysticlog="logstripmystictop",
stripoaklog="logstripoaktop",
strippinelog="logstrippinetop",
}
function forge.bis_picture(material)
if type(material)~="string"or material==""then return nil end
return"of_bis_"..(forge.BIS_ALIAS[material]or material)
end
function forge.picture_name(entry)
if entry==nil then return nil end
if type(entry.icon)=="string"and entry.icon~=""then return entry.icon end
return forge.bis_picture(entry.material)
end
function forge.build_swatch()
return forge.picture_name(aj(forge.build_pick))
end
function forge.build_index(material,shape)
if material==nil or shape==nil then return nil end
return fc().at[material..":"..shape]
end
function forge.shape_family(shape)
local at=jD[shape or""]
if at==nil then return nil end
return at[1],at[2]
end
function forge.family_open(f,material)
local family=forge.SHAPE_FAMILIES[f]
material=material or forge.build_material()
if family==nil or material==nil then return false end
for _,shape in ipairs(family.shapes)do
if forge.build_index(material,shape)~=nil then return true end
end
return false
end
function forge.shape_name(shape)
return forge.SHAPE_NAMES[shape or""]or tostring(shape or"")
end
forge.kitTouched=-1000
local function c2(index)
if index==nil then return false end
forge.build_pick=index
forge.prefabPick=nil
local f=forge.shape_family(forge.build_shape())
if f~=nil then eo[f]=forge.build_shape()end
forge.kitTouched=get_global_timer~=nil and get_global_timer()or 0
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
function forge.build_pick_shape(shape)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local material=forge.build_material()
if material==nil then return false,"This build has no blocks to build with."end
local index=forge.build_index(material,shape)
if index==nil then
return false,OF.lang.fill("No @ in this texture",OF.lang.t(forge.shape_name(shape)))
end
return c2(index)
end
function forge.build_shape_by(step)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local material,shape=forge.build_material(),forge.build_shape()
local f,v=forge.shape_family(shape)
if f==nil then return false,"This build has no blocks to build with."end
local shapes=forge.SHAPE_FAMILIES[f].shapes
step=(tonumber(step)or 1)>=0 and 1 or-1
for k=1,#shapes-1 do
local want=shapes[((v-1+k*step)%#shapes)+1]
local index=forge.build_index(material,want)
if index~=nil then return c2(index)end
end
return false,OF.lang.fill("Only one shape of @ in this texture",
string.lower(OF.lang.t(forge.SHAPE_FAMILIES[f].name)))
end
function forge.build_family_pick(f)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local family=forge.SHAPE_FAMILIES[f]
if family==nil then return false,"No such shape."end
local material=forge.build_material()
if material==nil then return false,"This build has no blocks to build with."end
if forge.shape_family(forge.build_shape())==f then
return forge.build_shape_by(1)
end
local want=eo[f]
local index=want~=nil and forge.build_index(material,want)or nil
if index==nil then
for _,shape in ipairs(family.shapes)do
index=forge.build_index(material,shape)
if index~=nil then break end
end
end
if index==nil then
return false,OF.lang.fill("No @ in this texture",string.lower(OF.lang.t(family.name)))
end
return c2(index)
end
function forge.build_family_by(step)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local f=forge.shape_family(forge.build_shape())
if f==nil then return false,"This build has no blocks to build with."end
step=(tonumber(step)or 1)>=0 and 1 or-1
local count=#forge.SHAPE_FAMILIES
for k=1,count-1 do
local want=((f-1+k*step)%count)+1
if forge.family_open(want)then return forge.build_family_pick(want)end
end
return false,"This texture comes in one kind of shape only."
end
function forge.build_cycle_by(step)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local material,shape=forge.build_material(),forge.build_shape()
if material==nil then return false,"This build has no blocks to build with."end
local order={}
for _,family in ipairs(forge.SHAPE_FAMILIES)do
for _,s in ipairs(family.shapes)do
if forge.build_index(material,s)~=nil then table.insert(order,s)end
end
end
if#order<2 then return false,"This texture comes in one shape only."end
local here=1
for i,s in ipairs(order)do if s==shape then here=i end end
step=(tonumber(step)or 1)>=0 and 1 or-1
return c2(forge.build_index(material,order[((here-1+step)%#order)+1]))
end
function forge.build_material_by(step)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local k=fc()
local material,shape=forge.build_material(),forge.build_shape()
if material==nil then return false,"This build has no blocks to build with."end
local here=1
for i,m in ipairs(k.materials)do if m==material then here=i end end
step=(tonumber(step)or 1)>=0 and 1 or-1
for n=1,#k.materials-1 do
local want=k.materials[((here-1+n*step)%#k.materials)+1]
local index=forge.build_index(want,shape)
if index~=nil then return c2(index)end
end
return false,OF.lang.fill("No other texture comes as a @",
string.lower(OF.lang.t(forge.shape_name(shape))))
end
function forge.forget_shape_memory()
eo={}
end
local U,HI,al=-100,100,200
local function jE(iL,iM,y7,y8,steps)
local out,mg={},al/steps
for k=0,steps-1 do
local x0=iL+(y7-iL)*k/steps
local z0=iM+(y8-iM)*k/steps
local x1=iL+(y7-iL)*(k+1)/steps
local z1=iM+(y8-iM)*(k+1)/steps
table.insert(out,{x0,mg*k,z0,x0,mg*(k+1),z0})
table.insert(out,{x0,mg*(k+1),z0,x1,mg*(k+1),z1})
end
return out
end
local function a6(x0,x1,z,high)
return{{x0,0,z,x1,0,z},{x1,0,z,x1,high,z},
{x1,high,z,x0,high,z},{x0,high,z,x0,0,z}}
end
local function gR(z0,z1,x,high)
return{{x,0,z0,x,0,z1},{x,0,z1,x,high,z1},
{x,high,z1,x,high,z0},{x,high,z0,x,0,z0}}
end
local function join(...)
local out={}
for _,list in ipairs({...})do
for _,DI in ipairs(list)do table.insert(out,DI)end
end
return out
end
local function jF(z)
local out,n={},8
for k=0,n-1 do
local DJ,DK=math.pi*k/n,math.pi*(k+1)/n
table.insert(out,{HI*math.cos(DJ),HI*math.sin(DJ),z,
HI*math.cos(DK),HI*math.sin(DK),z})
end
return out
end
local function bo(x0,x1,xg,xh,z)
return{{x0,xg,z,x1,xg,z},{x1,xg,z,x1,xh,z},
{x1,xh,z,x0,xh,z},{x0,xh,z,x0,xg,z}}
end
local function f5(y)
local out,n={},6
for k=0,n-1 do
local DL,DM=(math.pi/2)*k/n,(math.pi/2)*(k+1)/n
table.insert(out,{U+200*math.cos(DL),y,U+200*math.sin(DL),
U+200*math.cos(DM),y,U+200*math.sin(DM)})
end
return out
end
local function f6(sf)
return{{U,sf,HI,HI,sf,HI},{U,sf+100,U,HI,sf+100,U},
{0,sf,HI,0,sf+100,U}}
end
local function aX(pC,inner)
local hi=pC+100
if inner then
return{{HI,pC,HI,U,hi,U},{U,hi,U,HI,hi,U},{U,hi,U,U,hi,HI}}
end
return{{HI,pC,HI,U,hi,U},{HI,pC,U,HI,pC,HI},{U,pC,HI,HI,pC,HI}}
end
local function sg(y,r)
local out,n={},8
for k=0,n-1 do
local DN,DO=(k+0.5)*2*math.pi/n,(k+1.5)*2*math.pi/n
table.insert(out,{r*math.cos(DN),y,r*math.sin(DN),
r*math.cos(DO),y,r*math.sin(DO)})
end
return out
end
forge.SHAPE_GUIDES={
cube={{0,al,0,0,al,U}},
slab={{U,100,U,HI,100,U},{HI,100,U,HI,100,HI},
{HI,100,HI,U,100,HI},{U,100,HI,U,100,U},
{0,100,0,0,20,0}},
slope={{U,0,HI,HI,0,HI},{U,al,U,HI,al,U},{0,0,HI,0,al,U}},
outer={{HI,0,HI,U,al,U},{HI,0,U,HI,0,HI},{U,0,HI,HI,0,HI}},
inner={{HI,0,HI,U,al,U},{U,al,U,HI,al,U},{U,al,U,U,al,HI}},
stairs=jE(0,HI,0,U,5),
outerstairs=join(jE(HI,HI,U,U,5),
{{HI,0,U,HI,0,HI},{U,0,HI,HI,0,HI}}),
innerstairs=join(jE(HI,HI,U,U,5),
{{U,al,U,HI,al,U},{U,al,U,U,al,HI}}),
wall=a6(U,HI,0,al),
wallcorner=join(a6(U,0,0,al),gR(U,0,0,al)),
fence=join(a6(U,HI,0,160),{{U,80,0,HI,80,0}}),
fencecorner=join(a6(U,0,0,160),gR(U,0,0,160)),
pillar=join(sg(al,60),{{0,0,0,0,al,0}}),
arch=join(jF(U),jF(HI),
{{U,al,U,U,al,HI},{HI,al,U,HI,al,HI}}),
prism={{HI,0,U,U,0,HI},{HI,al,U,U,al,HI},
{HI,0,U,HI,al,U},{U,0,HI,U,al,HI},
{U,0,U,HI,0,U},{U,0,U,U,0,HI}},
plate={{U,20,U,HI,20,U},{HI,20,U,HI,20,HI},
{HI,20,HI,U,20,HI},{U,20,HI,U,20,U}},
wedge=f6(0),
wedgetip=f6(100),
wedgeouter=aX(0,false),
wedgeinner=aX(0,true),
wedgetipouter=aX(100,false),
wedgetipinner=aX(100,true),
ridge={{U,100,0,HI,100,0},{U,0,HI,HI,0,HI},{U,0,U,HI,0,U}},
pyramid={{U,0,U,0,100,0},{HI,0,U,0,100,0},
{HI,0,HI,0,100,0},{U,0,HI,0,100,0}},
wallt=join(a6(U,HI,0,al),gR(U,0,0,al)),
wallcross=join(a6(U,HI,0,al),gR(U,HI,0,al)),
panel=a6(U,HI,U+20,al),
pole={{-20,al,-20,20,al,-20},{20,al,-20,20,al,20},
{20,al,20,-20,al,20},{-20,al,20,-20,al,-20},
{0,0,0,0,al,0}},
roundcorner=join(f5(al),f5(0)),
doorway=join(a6(U,HI,0,al),bo(-70,70,0,180,0)),
window=join(a6(U,HI,0,al),bo(-50,50,80,160,0)),
slab2=join(bo(U,U+400,0,100,U),bo(U,U+400,0,100,HI)),
slab4=join(bo(U,U+800,0,100,U),bo(U,U+800,0,100,HI)),
plate2=join(bo(U,U+400,0,20,U),bo(U,U+400,0,20,HI)),
plate4=join(bo(U,U+800,0,20,U),bo(U,U+800,0,20,HI)),
wall2=a6(U,U+400,0,al),
wall4=a6(U,U+800,0,al),
panel2=a6(U,U+400,U+20,al),
panel4=a6(U,U+800,U+20,al),
}
local function jG(Iu,Iv,Iw,s,c,sh,x,y,z)
if sh then y=al-y end
return{x=Iu+x*c+z*s,y=Iv+y,z=Iw-x*s+z*c}
end
function forge.shape_guide(shape,Av,DP,DQ,yaw,k0)
local frame=forge.SHAPE_GUIDES[shape or""]
if frame==nil or Av==nil then return nil end
local s,c=sins(yaw or 0),coss(yaw or 0)
local out={}
for _,k1 in ipairs(frame)do
out[#out+1]={jG(Av,DP,DQ,s,c,k0,k1[1],k1[2],k1[3]),
jG(Av,DP,DQ,s,c,k0,k1[4],k1[5],k1[6])}
end
return out
end
function forge.build_guide(m)
if forge.prefabPick~=nil and forge.prefab_guide~=nil then return forge.prefab_guide(m)end
local entry=aj(forge.build_pick)
if entry==nil then return nil end
local DR,Ix,Iy=forge.lay_cell(m)
if DR==nil then return nil end
return forge.shape_guide(forge.shape_of(entry),DR,Ix,Iy,forge.build_yaw(),
forge.build_flip and entry.flipped~=nil)
end
end
function forge.ensure_open()
if forge.open then return true end
return forge.toggle()
end
function forge.choose_block(step)
local ok,why=forge.set_build(step)
if not ok then return false,why end
local pick=forge.build_pick
local opened,nN=forge.ensure_open()
if not opened then return false,nN end
if not forge.build_on then
local on,xi=forge.build_toggle()
if not on then return on,xi end
end
forge.build_pick,forge.prefabPick=pick,nil
return true
end
function forge.choose_slot(index)
local ok,why=forge.select_slot(index)
if not ok then return false,why end
return forge.ensure_open()
end
function forge.build_toggle()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if not forge.build_on and forge.build_count()==0 then
return false,"This build has no blocks to build with."
end
forge.build_on=not forge.build_on
if forge.build_on then
forge.select_on=false
forge.clear_selection()
forge.drop()
forge.build_into_slot()
else
if forge.block_slot_pick(forge.bar[forge.slot])~=nil then
forge.bar[forge.slot]=nil
cg()
end
end
return true
end
local function ad()
local cell=(OF.spawner or{}).BUILD_CELL
if type(cell)~="number"or cell<=0 then return 200 end
return cell
end
function forge.cell_of(value)
if type(value)~="number"then return nil end
return math.floor(value/ad()+0.5)
end
function forge.cell_at(index)
if type(index)~="number"then return nil end
return index*ad()
end
function forge.cell_cursor(m)
m=m or gMarioStates[0]
if m==nil then return nil end
local nO=forge.mouseAim or forge.padAim
if nO~=nil and nO.cx~=nil and m==gMarioStates[0]then return nO.cx,nO.cy,nO.cz end
local x,y,z=ax(m,0)
return forge.cell_at(forge.cell_of(x)),
forge.cell_at(forge.cell_of(y)),
forge.cell_at(forge.cell_of(z))
end
function forge.lay_cell(m)
m=m or gMarioStates[0]
if m==nil then return nil end
local row=forge.row
if row~=nil and row.last~=nil and m==gMarioStates[0]then
local e=row.last
return e.x,e.y,e.z,row.nx,row.ny,row.nz
end
local h8=forge.mouseAim or forge.padAim
if h8~=nil and h8.cx~=nil and m==gMarioStates[0]then
return h8.cx,h8.cy,h8.cz,h8.nx,h8.ny,h8.nz
end
local x,y,z=forge.cell_cursor(m)
if x==nil then return nil end
if forge.cell_here(x,y,z)==nil then return x,y,z,0,1,0 end
local cell=ad()
local nP=gLakituState
local Aw,Ax,Ay
if nP~=nil and nP.pos~=nil then
Aw,Ax,Ay=nP.pos.x,nP.pos.y,nP.pos.z
else
Aw,Ax,Ay=m.pos.x,m.pos.y+160,m.pos.z
end
local dx,dy,dz=Aw-x,Ax-(y+cell*0.5),Ay-z
local Iz,IA,IB=forge.dominant_axis(dx,dy,dz)
local nQ={dx>=0 and 1 or-1,0,0}
local nR={0,0,dz>=0 and 1 or-1}
local near,far=nQ,nR
if math.abs(dz)>math.abs(dx)then near,far=nR,nQ end
local tries={{Iz,IA,IB},near,far,{0,dy>=0 and 1 or-1,0}}
for _,t in ipairs(tries)do
local DS,DT,DU=t[1],t[2],t[3]
local DV,DW,DY=x+DS*cell,y+DT*cell,z+DU*cell
if forge.cell_here(DV,DW,DY)==nil then return DV,DW,DY,DS,DT,DU end
end
return x,y,z,0,1,0
end
function forge.dominant_axis(x,y,z)
x,y,z=tonumber(x)or 0,tonumber(y)or 0,tonumber(z)or 0
local DZ,D_,D0=math.abs(x),math.abs(y),math.abs(z)
if D_>=DZ and D_>=D0 then return 0,y>=0 and 1 or-1,0 end
if DZ>=D0 then return x>=0 and 1 or-1,0,0 end
return 0,0,z>=0 and 1 or-1
end
do
forge.SNAP_INSIDE=4
forge.SNAP_LEAN=0.35
forge.SNAP_HOLD=0.15
local nS={{1,0,0},{0,1,0},{0,0,1}}
local function pD(IC,ID,IE,D1,IF,D3,IG,py,IH,cell)
local half=cell*0.5
if D1~=0 then return math.abs(IC+D1*half-IG)end
if D3~=0 then return math.abs(IE+D3*half-IH)end
return math.abs(ID+(IF>0 and cell or 0)-py)
end
function forge.face_snap(uz,uA,uB,si,sj,sk,object,aL)
if uz==nil or uA==nil or uB==nil then return nil end
si,sj,sk=tonumber(si)or 0,tonumber(sj)or 1,tonumber(sk)or 0
local cell=ad()
local half=cell*0.5
local floor=math.floor
local pick={x=uz,y=uA,z=uB}
if object~=nil and ai(object)then
local s=forge.SNAP_INSIDE
local IJ,py,IK=uz-si*s,uA-sj*s,uB-sk*s
local tx,ty,tz=forge.cell_at(forge.cell_of(IJ)),floor(py/cell)*cell,forge.cell_at(forge.cell_of(IK))
if forge.cell_here(tx,ty,tz)~=object then
tx,ty,tz=forge.cell_at(forge.cell_of(object.oPosX)),forge.cell_at(forge.cell_of(object.oPosY)),
forge.cell_at(forge.cell_of(object.oPosZ))
end
local sides={}
for _,a in ipairs(nS)do
local pE=a[1]*si+a[2]*sj+a[3]*sk
if math.abs(pE)>=forge.SNAP_LEAN then
local Az=pE>0 and 1 or-1
local D4,D5,D6=a[1]*Az,a[2]*Az,a[3]*Az
sides[#sides+1]={D4,D5,D6,gap=pD(tx,ty,tz,D4,D5,D6,uz,uA,uB,cell),
lean=math.abs(pE)}
end
end
if#sides==0 then
local IL,IM,IN=forge.dominant_axis(si,sj,sk)
sides[1]={IL,IM,IN,gap=0,lean=1}
end
table.sort(sides,function(a,b)
if math.abs(a.gap-b.gap)>0.5 then return a.gap<b.gap end
if a.lean~=b.lean then return a.lean>b.lean end
return a[2]>b[2]
end)
local function free(AA)
return forge.cell_here(tx+AA[1]*cell,ty+AA[2]*cell,tz+AA[3]*cell)==nil
end
local chosen=nil
for _,D7 in ipairs(sides)do
if free(D7)then chosen=D7 break end
end
chosen=chosen or sides[1]
if aL~=nil and aL.object==object and aL.hx==tx and aL.hy==ty and aL.hz==tz then
for _,sd in ipairs(sides)do
if sd[1]==aL.nx and sd[2]==aL.ny and sd[3]==aL.nz and sd~=chosen
and sd.gap<=chosen.gap+forge.SNAP_HOLD*cell and(free(sd)or not free(chosen))then
chosen=sd
break
end
end
end
pick.object=object
pick.hx,pick.hy,pick.hz=tx,ty,tz
pick.nx,pick.ny,pick.nz=chosen[1],chosen[2],chosen[3]
pick.cx,pick.cy,pick.cz=tx+chosen[1]*cell,ty+chosen[2]*cell,tz+chosen[3]*cell
return pick
end
local xj,xk,xl=forge.dominant_axis(si,sj,sk)
local function pF(IO,py,IP)
return forge.cell_at(forge.cell_of(IO)),floor(py/cell)*cell,forge.cell_at(forge.cell_of(IP))
end
local e=forge.SNAP_INSIDE
local D8,AB,D9=uz+xj*e,uA+xk*e,uB+xl*e
local xm,xn,xo=pF(D8,AB,D9)
if aL~=nil and aL.object==nil and aL.nx==xj and aL.ny==xk and aL.nz==xl
and aL.cx~=nil and(aL.cx~=xm or aL.cy~=xn or aL.cz~=xo)then
local m=forge.SNAP_HOLD*cell
if math.abs(D8-aL.cx)<=half+m and math.abs(D9-aL.cz)<=half+m
and AB>=aL.cy-m and AB<=aL.cy+cell+m then
xm,xn,xo=aL.cx,aL.cy,aL.cz
end
end
pick.nx,pick.ny,pick.nz=xj,xk,xl
pick.cx,pick.cy,pick.cz=xm,xn,xo
local bx,by,IR=xm-xj*cell,xn-xk*cell,xo-xl*cell
pick.hx,pick.hy,pick.hz=bx,by,IR
return pick
end
forge.GRID_RAY_MOST=96
function forge.grid_ray(AC,Ea,Eb,dx,dy,dz,reach)
if AC==nil or dx==nil then return nil end
local cell=ad()
local floor=math.floor
local u,v,w=AC/cell+0.5,Ea/cell,Eb/cell+0.5
local sm,sq,su=floor(u),floor(v),floor(w)
local function axis(p,i,d)
if d>0 then return(i+1-p)*cell/d,cell/d,1 end
if d<0 then return(i-p)*cell/d,-cell/d,-1 end
return math.huge,math.huge,0
end
local uC,Ec,Ed=axis(u,sm,dx)
local uD,Ee,Ef=axis(v,sq,dy)
local uE,Eg,Eh=axis(w,su,dz)
local opened=forge.cell_pass_open~=nil and forge.cell_pass_open()or false
local jH=forge.cell_here(sm*cell,sq*cell,su*cell)==nil
local y9,t=nil,0
for _=1,forge.GRID_RAY_MOST do
local Ei,Ej,Ek=0,0,0
if uC<=uD and uC<=uE then
t,sm,uC,Ei=uC,sm+Ed,uC+Ec,-Ed
elseif uD<=uE then
t,sq,uD,Ej=uD,sq+Ef,uD+Ee,-Ef
else
t,su,uE,Ek=uE,su+Eh,uE+Eg,-Eh
end
if t>reach then break end
local o=forge.cell_here(sm*cell,sq*cell,su*cell)
if o==nil then
jH=true
elseif jH then
y9={object=o,hx=sm*cell,hy=sq*cell,hz=su*cell,nx=Ei,ny=Ej,nz=Ek,t=t,
x=AC+dx*t,y=Ea+dy*t,z=Eb+dz*t}
break
end
end
if forge.cell_pass_close~=nil then forge.cell_pass_close(opened)end
return y9
end
function forge.aim_pick(El,Em,En,dx,dy,dz,reach,ep,AD)
if not forge.build_live()then return nil end
local G=forge.grid_ray(El,Em,En,dx,dy,dz,reach)
local bT=ep~=nil and ep.surface or nil
local level=nil
if bT~=nil and ep.hitPos~=nil and bT.normal~=nil then
local Eo,Ep,Eq=ep.hitPos.x-El,ep.hitPos.y-Em,ep.hitPos.z-En
local IS=math.sqrt(Eo*Eo+Ep*Ep+Eq*Eq)
if bT.object==nil then level=IS end
if G~=nil and bT.object~=nil and bT.object==G.object then
local n=bT.normal
local xp,xq,xr=n.x or 0,n.y or 0,n.z or 0
if xp*dx+xq*dy+xr*dz>0 then xp,xq,xr=-xp,-xq,-xr end
local pick=forge.face_snap(ep.hitPos.x,ep.hitPos.y,ep.hitPos.z,xp,xq,xr,G.object,AD)
if pick~=nil and pick.hx==G.hx and pick.hy==G.hy and pick.hz==G.hz
and forge.cell_here(pick.cx,pick.cy,pick.cz)==nil then
pick.surface=bT
return pick
end
end
end
if G==nil then
if level~=nil and level<=reach then return false end
return nil
end
if level~=nil and level<G.t-1 then return false end
local cell=ad()
return{object=G.object,hx=G.hx,hy=G.hy,hz=G.hz,nx=G.nx,ny=G.ny,nz=G.nz,
cx=G.hx+G.nx*cell,cy=G.hy+G.ny*cell,cz=G.hz+G.nz*cell,
x=G.x+G.nx*2,y=G.y+G.ny*2,z=G.z+G.nz*2,grid=true,surface=bT}
end
forge.PAD_AIM_PAST=100
forge.padAim=nil
forge.padPrev=nil
forge.mousePrev=nil
function forge.update_pad_aim(m)
forge.padAim=nil
if m==nil or m~=gMarioStates[0]or not forge.open or not forge.build_live()then
forge.padPrev=nil
return nil
end
if forge.mouse_driving()or collision_find_surface_on_ray==nil then
forge.padPrev=nil
return nil
end
local nT=gLakituState
if nT==nil or nT.pos==nil then return nil end
local IT,IU,IV=ax(m,0)
local AE,AF,AG=nT.pos.x,nT.pos.y,nT.pos.z
local dx,dy,dz=IT-AE,IU-AF,IV-AG
local jI=math.sqrt(dx*dx+dy*dy+dz*dz)
if jI<1 then return nil end
local k=(jI+forge.PAD_AIM_PAST)/jI
local ht=forge.ray_past_things(AE,AF,AG,dx*k,dy*k,dz*k)
local pick=forge.aim_pick(AE,AF,AG,dx/jI,dy/jI,dz/jI,jI*k,ht,forge.padPrev)
local cN=ht~=nil and ht.surface or nil
if pick==nil and cN~=nil and cN.object~=nil and ai(cN.object)
and forge.build_live()then
local n=cN.normal
local xs,xt,xu=n.x or 0,n.y or 0,n.z or 0
if xs*dx+xt*dy+xu*dz>0 then xs,xt,xu=-xs,-xt,-xu end
pick=forge.face_snap(ht.hitPos.x,ht.hitPos.y,ht.hitPos.z,xs,xt,xu,
cN.object,forge.padPrev)
if pick~=nil then pick.surface=cN end
end
if type(pick)~="table"then
forge.padPrev=nil
return nil
end
forge.padAim,forge.padPrev=pick,pick
return pick
end
function forge.ray_past_things(AH,AI,AJ,AK,AL,AM)
if collision_find_surface_on_ray==nil then return nil end
local nU=math.sqrt(AK*AK+AL*AL+AM*AM)
if nU<1 then return nil end
local Er,Es,Et=AK/nU,AL/nU,AM/nU
local Eu,Ev,Ew,jJ=AH,AI,AJ,0
for _=1,4 do
local left=nU-jJ
if left<1 then return nil end
local hu=collision_find_surface_on_ray(Eu,Ev,Ew,Er*left,Es*left,Et*left)
local s=hu~=nil and hu.surface or nil
if s==nil or s.normal==nil or hu.hitPos==nil then return nil end
local Ex,Ey,Ez=hu.hitPos.x,hu.hitPos.y,hu.hitPos.z
if s.object==nil or ai(s.object)then
return{surface=s,hitPos={x=Ex,y=Ey,z=Ez}}
end
local EA,EB,EC=Ex-AH,Ey-AI,Ez-AJ
jJ=math.sqrt(EA*EA+EB*EB+EC*EC)+4
Eu,Ev,Ew=AH+Er*jJ,AI+Es*jJ,AJ+Et*jJ
end
return nil
end
function forge.face_aim(m)
if m~=nil and m~=gMarioStates[0]then return nil end
return forge.mouseAim or forge.padAim
end
end
do
local bg=nil
local function eq()
return get_global_timer~=nil and get_global_timer()or 0
end
local pG={at={}}
function forge.block_worded(object)
local dZ=OF.spawner~=nil and OF.spawner.runtime_word or nil
if dZ==nil then return true end
local ST=OF.stretch
local params=object.oBehParams
if ST==nil or type(params)~="number"then return dZ(object,true)~=nil end
local M=pG
if M.fn~=dZ or M.sized~=ST.sized or M.join~=ST.JOIN_BYTES or M.prop~=ST.is_prop
or M.propByte~=ST.PROP_BYTE or M.banks~=ST.PROP_BANKS then
M.fn,M.sized,M.join,M.prop=dZ,ST.sized,ST.JOIN_BYTES,ST.is_prop
M.propByte,M.banks,M.at=ST.PROP_BYTE,ST.PROP_BANKS,{}
end
local iN=M.at[params]
if iN==nil then
iN=dZ(object,true)~=nil
M.at[params]=iN
end
return iN
end
function forge.cell_pass_open()
if bg~=nil and bg.frame==eq()then return false end
bg=bg or{}
bg.frame,bg.walked=eq(),false
return true
end
function forge.cell_pass_close(opened)
if opened~=false and bg~=nil then bg.frame=nil end
end
function forge.cell_here(x,y,z)
local bhv=(OF.spawner or{}).BLOCK
if bhv==nil then return nil end
if OF.util.binding("obj_get_first_with_behavior_id")==nil then return nil end
local gS,fI,gT=
forge.cell_of(x),forge.cell_of(y),forge.cell_of(z)
if gS==nil or fI==nil or gT==nil then return nil end
local reach=forge.STRETCH_REACH
local pass=bg
if pass~=nil and pass.frame==eq()then
return forge.cell_here_listed(pass,x,y,z,gS,fI,gT,reach)
end
local object=obj_get_first_with_behavior_id(bhv)
local cell=ad()
local floor,qI=math.floor,math.abs
while object~=nil do
if object.activeFlags~=0 then
local xv=floor(object.oPosY/cell+0.5)
local AN,AO=floor(object.oPosX/cell+0.5),floor(object.oPosZ/cell+0.5)
if xv==fI and AN==gS and AO==gT then return object end
if fI>=xv and fI-xv<reach and qI(AN-gS)<=reach
and qI(AO-gT)<=reach then
local near=xv==fI and qI(AN-gS)<=3 and qI(AO-gT)<=3
if(near or forge.block_worded(object))and forge.fills(object,x,y,z)then
return object
end
end
end
object=obj_get_next_with_same_behavior_id(object)
end
return nil
end
local function gt(x,y,z)
return((x+2048)*4096+(y+2048))*4096+(z+2048)
end
local nV={n=0,objects={},cells={},byCell={},chain={},worded={},nWorded=0,
tests={},epoch=nil}
forge.cellWalks=0
local function nW(force)
local L=nV
local mh=OF.spawner~=nil and OF.spawner.blockEpoch or nil
if not force and mh~=nil and L.epoch==mh then return end
L.epoch=mh
forge.cellWalks=forge.cellWalks+1
for k in pairs(L.byCell)do L.byCell[k]=nil end
local objects,cells,nX,chain,uF=L.objects,L.cells,L.byCell,L.chain,L.worded
local n,nw=0,0
local cell=ad()
local floor=math.floor
local object=obj_get_first_with_behavior_id(OF.spawner.BLOCK)
while object~=nil do
if object.activeFlags~=0 then
n=n+1
local ED=floor(object.oPosX/cell+0.5)
local EE=floor(object.oPosY/cell+0.5)
local EF=floor(object.oPosZ/cell+0.5)
objects[n],cells[n*3-2],cells[n*3-1],cells[n*3]=object,ED,EE,EF
chain[n]=false
local k=gt(ED,EE,EF)
local at=nX[k]
if at==nil then
nX[k]=n
else
while chain[at]do at=chain[at]end
chain[at]=n
end
if forge.block_worded(object)then
nw=nw+1
uF[nw]=n
end
end
object=obj_get_next_with_same_behavior_id(object)
end
for i=n+1,L.n do objects[i]=nil end
L.n,L.nWorded=n,nw
end
function forge.cell_here_listed(pass,x,y,z,gU,fJ,gV,reach,again)
local L=nV
if not pass.walked or again then
nW(again)
pass.walked=true
end
local objects,cells,nY,chain=L.objects,L.cells,L.byCell,L.chain
local best=nY[gt(gU,fJ,gV)]or math.huge
local za=math.abs
local tests,nt=L.tests,0
for dx=-3,3 do
for dz=-3,3 do
if dx~=0 or dz~=0 then
local at=nY[gt(gU+dx,fJ,gV+dz)]
while at and at<best do
nt=nt+1
tests[nt]=at
at=chain[at]
end
end
end
end
local uG=L.worded
for i=1,L.nWorded do
local w=uG[i]
if w>=best then break end
local IW,EG,IX=cells[w*3-2],cells[w*3-1],cells[w*3]
if fJ>=EG and fJ-EG<reach and za(IW-gU)<=reach
and za(IX-gV)<=reach then
nt=nt+1
tests[nt]=w
end
end
if nt>0 then
for i=nt+1,#tests do tests[i]=nil end
if nt>1 then table.sort(tests)end
local last=nil
for i=1,nt do
local w=tests[i]
local o=objects[w]
if w~=last and o~=nil and o.activeFlags==0 and not again then
return forge.cell_here_listed(pass,x,y,z,gU,fJ,gV,reach,true)
end
if w~=last and forge.fills(o,x,y,z)then return o end
last=w
end
end
local found=objects[best]
if found~=nil and found.activeFlags==0 and not again then
return forge.cell_here_listed(pass,x,y,z,gU,fJ,gV,reach,true)
end
return found
end
end
forge.STRETCH_REACH=32
function forge.fills(object,x,y,z)
if object==nil or not OF.util.asks(OF.spawner,"runtime_word")then return false end
local cell=ad()
local word=OF.spawner.runtime_word(object,true)
if word==nil then
local EH,EI=forge.cell_of(object.oPosX),forge.cell_of(object.oPosZ)
local EJ,EK=forge.cell_of(x),forge.cell_of(z)
if forge.cell_of(object.oPosY)~=forge.cell_of(y)or math.abs(EH-EJ)>3
or math.abs(EI-EK)>3 then
return false
end
local span=OF.spawner.span_of(object)
local dx,dz=forge.span_step(object.oFaceAngleYaw)
for k=1,span-1 do
if EH+dx*k==EJ and EI+dz*k==EK then return true end
end
return false
end
if not OF.stretch.sized(word)then return false end
local _,_,w,h,d=OF.stretch.shape_decode(word)
local q=OF.spawner.quarter_of(object.oFaceAngleYaw or 0)
local c=({1,0,-1,0})[q+1]
local s=({0,1,0,-1})[q+1]
local dx,dy,dz=x-object.oPosX,y-object.oPosY,z-object.oPosZ
local IY,IZ=dx*c-dz*s,dx*s+dz*c
return math.abs(IY)<w*cell/2-1 and math.abs(IZ)<d*cell/2-1
and dy>-1 and dy<h*cell-cell+1
end
function forge.span_step(yaw)
local q=OF.spawner.quarter_of(yaw or 0)
if q==0 then return 1,0 end
if q==1 then return 0,-1 end
if q==2 then return-1,0 end
return 0,1
end
function forge.span_cells(key,x,z,yaw)
local entry=OF.spawner.build_find(key)
local span=entry~=nil and entry.span or 1
local out={{x=x,z=z}}
if span>1 then
local dx,dz=forge.span_step(yaw)
local cell=((OF.spawner or{}).BUILD_CELL)or 200
for k=1,span-1 do
table.insert(out,{x=x+dx*k*cell,z=z+dz*k*cell})
end
end
return out
end
forge.waterWarned=nil
function forge.water_notice(key)
local uH=OF.spawner and OF.spawner.WATER_MATERIAL
if type(key)~="string"or type(uH)~="string"or key:sub(-#uH)~=uH then
return false
end
if not OF.util.asks(OF.spawner,"water_here")or OF.spawner.water_here()then
return false
end
local AP=gNetworkPlayers[0]
local here=(AP~=nil)and(tostring(AP.currLevelNum)..":"..tostring(AP.currAreaIndex))
or"?"
if forge.waterWarned==here then return false end
forge.waterWarned=here
OF.notify.show("No water in this level: the block is only its picture","warn",5)
return true
end
function forge.lay_tint(key)
if forge.layTint~=nil then return forge.layTint or nil end
return(OF.util.asks(OF.forgetint,"new_tint"))and OF.forgetint.new_tint(key)or nil
end
local function bC(key,x,y,z,yaw,fK)
if fK~=nil and fK.w~=nil then
if not forge.box_free(forge.size_box(x,y,z,yaw,fK.w,fK.h,fK.d))then
return false,"full"
end
else
for _,c in ipairs(forge.span_cells(key,x,z,yaw))do
if forge.cell_here(c.x,y,c.z)~=nil then return false,"full"end
end
end
local object=OF.spawner.spawn_at(key,x,y,z,yaw,fK)
if object==nil then return false,"no"end
forge.water_notice(key)
aa()
table.insert(forge.placed,{object=object,key=key,
size=J,batch=aU(),tint=forge.lay_tint(key)})
if OF.util.asks(OF.forgetint,"mark")then OF.forgetint.mark()end
return true
end
function forge.build_place()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if forge.prefabPick~=nil and forge.prefab_place~=nil then return forge.prefab_place()end
local entry=aj(forge.build_pick)
if entry==nil then return false,"This build has no blocks to build with."end
if not forge.open then
local ok,why=forge.toggle()
if not ok then return false,why end
end
local m=gMarioStates[0]
if m==nil then return false end
local x,y,z,I_,I0,I1=forge.lay_cell(m)
if x==nil then return false end
if forge.build_tool=="stretch"then return forge.stretch_press(m,1)end
if forge.build_tool~="lay"then return forge.paint_press(m)end
if forge.brush>1 or forge.sym_on()then
local placed,wanted,full=forge.lay_all(m)
if placed==0 then
OF.sounds.ui("back",OF.sounds.BACK)
if full>0 then return false,"There is already one there."end
return false,"Nothing was placed."
end
forge.publish_reach()
OF.sounds.ui("select",OF.sounds.PICK)
if placed<wanted then
return true,OF.lang.fill("Laid @ of @",tostring(placed),tostring(wanted))
end
return true
end
local key,yaw=forge.wall_join(forge.build_place_key(),x,y,z,forge.build_yaw())
local ok,why=bC(key,x,y,z,yaw)
if not ok then
OF.sounds.ui("back",OF.sounds.BACK)
if why=="full"then return false,"There is already one there."end
return false,"Nothing was placed."
end
forge.publish_reach()
OF.sounds.ui("select",OF.sounds.PICK)
forge.row_begin(x,y,z,I_,I0,I1,key,yaw)
return true
end
forge.ROW_MOST=32
forge.row=nil
function forge.aim_ray(m)
if forge.mouse_driving()then
local EL,I2,w,h=forge.pointer()
if EL==nil then return nil end
return forge.screen_ray(EL,I2,w,h)
end
local nZ=gLakituState
if m==nil or nZ==nil or nZ.pos==nil then return nil end
local I3,I4,I5=ax(m,0)
local EM,EN,EO=nZ.pos.x,nZ.pos.y,nZ.pos.z
local dx,dy,dz=I3-EM,I4-EN,I5-EO
local qJ=math.sqrt(dx*dx+dy*dy+dz*dz)
if qJ<1 then return nil end
return EM,EN,EO,dx/qJ,dy/qJ,dz/qJ
end
function forge.row_begin(x,y,z,AQ,AR,AS,key,yaw)
forge.row=nil
if forge.brush>1 or forge.sym_on()or forge.prefabPick~=nil then return nil end
local last=forge.placed[#forge.placed]
if last==nil or x==nil then return nil end
AQ,AR,AS=forge.dominant_axis(AQ or 0,AR or 1,AS or 0)
forge.row={x=x,y=y,z=z,nx=AQ,ny=AR,nz=AS,key=key,yaw=yaw,
batch=last.batch,cells={},last=nil}
return forge.row
end
function forge.row_point(row,I6,I7,I8,dx,dy,dz)
local o,d={I6,I7,I8},{dx,dy,dz}
local centre={row.x,row.y+ad()*0.5,row.z}
local along=row.nx~=0 and 1 or(row.ny~=0 and 2 or 3)
if math.abs(d[along])<0.08 then return nil end
local t=(centre[along]-o[along])/d[along]
if t<=0 then return nil end
return{o[1]+d[1]*t,o[2]+d[2]*t,o[3]+d[3]*t}
end
function forge.row_cells(row,I9,Ja,Jb,dx,dy,dz)
local cell=ad()
local half=cell*0.5
local centre={row.x,row.y+half,row.z}
local o,d={I9,Ja,Jb},{dx,dy,dz}
local along=row.nx~=0 and 1 or(row.ny~=0 and 2 or 3)
if math.abs(d[along])<0.08 then return nil end
local t=(centre[along]-o[along])/d[along]
if t<=0 then return nil end
local base=row.anchor or centre
local et,dr=nil,0
for axis=1,3 do
if axis~=along then
local steps=math.floor((o[axis]+d[axis]*t-base[axis])/cell+0.5)
if math.abs(steps)>math.abs(dr)then et,dr=axis,steps end
end
end
local out={}
if et==nil then return out end
local count=math.min(math.abs(dr),forge.ROW_MOST)
local AT=dr>0 and 1 or-1
for k=1,count do
local c={row.x,row.y,row.z}
c[et]=c[et]+AT*k*cell
out[k]={x=c[1],y=c[2],z=c[3]}
end
return out
end
function forge.row_update(m,held)
local row=forge.row
if row==nil then return false end
if not held or not forge.build_live()or forge.build_tool~="lay"then
return forge.row_finish()
end
local xw,EP,EQ,dx,dy,dz=forge.aim_ray(m)
if xw~=nil and row.anchor==nil then
row.anchor=forge.row_point(row,xw,EP,EQ,dx,dy,dz)
return true
end
if xw~=nil then
local cells=forge.row_cells(row,xw,EP,EQ,dx,dy,dz)
if cells~=nil then
row.cells=cells
row.last=cells[#cells]
end
end
return true
end
function forge.row_finish()
local row=forge.row
forge.row=nil
if row==nil or#row.cells==0 then return false end
if not OF.perms.can("spawn_object")then return false end
local want={}
local opened=forge.cell_pass_open()
for _,c in ipairs(row.cells)do
if forge.cell_here(c.x,c.y,c.z)==nil then want[#want+1]=c end
end
forge.cell_pass_close(opened)
if#want==0 then return false end
local room=OF.util.asks(OF.spawner,"fair_share")and OF.spawner.fair_share(#want)or#want
local placed=0
if OF.util.asks(OF.spawner,"begin_press")then OF.spawner.begin_press()end
bu=row.batch
for i=1,math.min(room,#want)do
local c=want[i]
local key,yaw=forge.wall_join(row.key,c.x,c.y,c.z,row.yaw)
if bC(key,c.x,c.y,c.z,yaw)then placed=placed+1 end
end
aw()
if placed==0 then
OF.sounds.ui("back",OF.sounds.BACK)
OF.util.report(false,"Nothing was placed.")
return false
end
forge.publish_reach()
OF.sounds.ui("select",OF.sounds.PICK)
if placed<#want then
OF.util.report(true,OF.lang.fill("Laid @ of @",tostring(placed),tostring(#want)))
end
return true
end
function forge.build_take()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local m=gMarioStates[0]
if m==nil then return false end
if forge.build_tool=="stretch"then return forge.stretch_press(m,-1)end
local x,y,z
local n_=forge.mouseAim or forge.padAim
if n_~=nil and n_.hx~=nil and m==gMarioStates[0]then
x,y,z=n_.hx,n_.hy,n_.hz
else
x,y,z=forge.cell_cursor(m)
end
return forge.build_take_at(x,y,z)
end
function forge.build_take_at(x,y,z)
if x==nil then return false end
local object=forge.cell_here(x,y,z)
if object==nil then
OF.sounds.ui("back",OF.sounds.BACK)
return false,"Nothing of ours in that cell."
end
if not aH(object)then
OF.sounds.ui("back",OF.sounds.BACK)
return false,"That one is somebody else's."
end
local key,size=nil,nil
for index=#forge.placed,1,-1 do
local entry=forge.placed[index]
if entry.object==object then
key,size=entry.key,entry.size
table.remove(forge.placed,index)
end
end
forge.remember_taken(object,key,size)
OF.spawner.take_down(object,key)
forge.padAim,forge.mouseAim,forge.padPrev,forge.mousePrev=nil,nil,nil,nil
if forge.take_twins~=nil then forge.take_twins(x,y,z)end
forge.publish_reach()
OF.sounds.ui("back",OF.sounds.BACK)
return true
end
do
local bU=function()return((OF.spawner or{}).BUILD_CELL)or 200 end
forge.SYM_MODES={"off","x","z","xz"}
forge.SYM_NAMES={off="Off",x="Left-right",z="Front-back",xz="Both ways"}
forge.sym={mode="off",x=0,z=0,edge=false}
function forge.sym_on()
return forge.sym.mode~="off"
end
function forge.sym_name()
local name=forge.SYM_NAMES[forge.sym.mode]or"Off"
if forge.sym_on()and forge.sym.edge then return name..", on the edge"end
return name
end
function forge.sym_set(mode,Jc,Jd,edge)
if forge.SYM_NAMES[mode]==nil then return false,"No such symmetry."end
local half=edge and bU()*0.5 or 0
forge.sym={mode=mode,x=(Jc or 0)+half,z=(Jd or 0)+half,edge=edge==true}
return true
end
function forge.sym_next(m)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
m=m or gMarioStates[0]
local AV,_,ER=forge.cell_cursor(m)
if AV==nil then AV,ER=0,0 end
local order={{"off",false},{"x",false},{"z",false},{"xz",false},
{"x",true},{"z",true},{"xz",true}}
local here=1
for i,o in ipairs(order)do
if o[1]==forge.sym.mode and(o[1]=="off"or o[2]==forge.sym.edge)then here=i end
end
local k2=order[(here%#order)+1]
local ok,why=forge.sym_set(k2[1],AV,ER,k2[2])
if not ok then return false,why end
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
function forge.sym_images(x,z)
local s=forge.sym
local out={}
if s.mode=="off"then return out end
local function add(AW,AX,sv,sy)
if math.abs(AW-x)<0.5 and math.abs(AX-z)<0.5 then return end
for _,o in ipairs(out)do
if math.abs(o.x-AW)<0.5 and math.abs(o.z-AX)<0.5 then return end
end
table.insert(out,{x=AW,z=AX,acrossX=sv,acrossZ=sy})
end
if s.mode=="x"or s.mode=="xz"then add(2*s.x-x,z,true,false)end
if s.mode=="z"or s.mode=="xz"then add(x,2*s.z-z,false,true)end
if s.mode=="xz"then add(2*s.x-x,2*s.z-z,true,true)end
return out
end
local function bi(key)
local entry=OF.spawner.build_find(key)
if entry==nil then return nil,false end
if entry.upright~=nil then
return OF.spawner.build_find(entry.upright)or entry,true
end
return entry,false
end
forge.upright_of=bi
local function h9(shape,yaw,sA,sB,sC,Je,Jf)
local qK=forge.shape_guide(shape,Je or 0,0,Jf or 0,yaw,sA)
if qK==nil then return nil end
local set={}
for _,ES in ipairs(qK)do
local ends={}
for i=1,2 do
local p=ES[i]
local Jg=sB and-p.x or p.x
local Jh=sC and-p.z or p.z
ends[i]=tostring(math.floor(Jg+0.5))..","..tostring(math.floor(p.y+0.5))
..","..tostring(math.floor(Jh+0.5))
end
if ends[1]>ends[2]then ends[1],ends[2]=ends[2],ends[1]end
set[ends[1].."|"..ends[2]]=true
end
return set
end
local function pH(a,b)
for k in pairs(a)do if not b[k]then return false end end
for k in pairs(b)do if not a[k]then return false end end
return true
end
function forge.mirror_block(key,yaw,fL,fM)
yaw=math.floor(tonumber(yaw)or 0)%0x10000
if not fL and not fM then return key,yaw,0,0 end
local base,k3=bi(key)
local shape=base~=nil and forge.shape_of(base)or"cube"
local want=h9(shape,yaw,k3,fL,fM)
if want~=nil then
local k4={}
for _,c in ipairs(forge.span_cells(key,0,0,yaw))do
table.insert(k4,{x=fL and-c.x or c.x,z=fM and-c.z or c.z})
end
for _,o in ipairs(k4)do
for q=0,3 do
local uI=h9(shape,q*0x4000,k3,false,false,o.x,o.z)
if uI~=nil and pH(uI,want)then return key,q*0x4000,o.x,o.z end
end
end
end
if fL then yaw=(0x10000-yaw)%0x10000 end
if fM then yaw=(0x8000-yaw)%0x10000 end
return key,OF.spawner.quarter_yaw(yaw),0,0
end
forge.BRUSH_MAX=3
forge.brush=1
function forge.set_brush(n)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
n=math.floor(tonumber(n)or 1)
forge.brush=((n-1)%forge.BRUSH_MAX)+1
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
function forge.brush_name()
return OF.lang.fill("@ x @",tostring(forge.brush),tostring(forge.brush))
end
function forge.brush_cells(Ji,Jj,Jk,uJ,xx,uK,size)
size=size or forge.brush
local cell=bU()
uJ,xx,uK=math.abs(uJ or 0),math.abs(xx or 1),math.abs(uK or 0)
local uL,bx={1,0,0},{0,0,1}
if uJ>=xx and uJ>=uK then uL,bx={0,1,0},{0,0,1}
elseif uK>xx and uK>uJ then uL,bx={1,0,0},{0,1,0}end
local xy=-math.floor((size-1)/2)
local out={}
for i=xy,xy+size-1 do
for j=xy,xy+size-1 do
table.insert(out,{x=Ji+(uL[1]*i+bx[1]*j)*cell,
y=Jj+(uL[2]*i+bx[2]*j)*cell,
z=Jk+(uL[3]*i+bx[3]*j)*cell})
end
end
return out
end
forge.BUILD_TOOLS={"lay","paint","surface"}
forge.BUILD_TOOL_NAMES={lay="Lay blocks",paint="Paint (shape kept)",
surface="Paint a whole surface"}
forge.build_tool="lay"
function forge.build_tool_name()
return forge.BUILD_TOOL_NAMES[forge.build_tool]or"Lay blocks"
end
function forge.build_tool_next()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local here=1
for i,t in ipairs(forge.BUILD_TOOLS)do if t==forge.build_tool then here=i end end
forge.build_tool=forge.BUILD_TOOLS[(here%#forge.BUILD_TOOLS)+1]
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
forge.WALL_JOINS={{tag="wall",arms={1,3}},{tag="wallcorner",arms={3,4}},
{tag="wallt",arms={1,3,4}},{tag="wallcross",arms={1,2,3,4}}}
function forge.join_mask(x,y,z)
local S=OF.spawner
local pI,n={},0
if not OF.util.asks(S,"block_in")then return pI,n end
local dx,dz={1,0,-1,0},{0,1,0,-1}
local cell=ad()
for k=1,4 do
local o=S.block_in(x+dx[k]*cell,y,z+dz[k]*cell)
if o~=nil then
local byte=math.floor(tonumber(o.oBehParams2ndByte)or 0)
local back=((k+1)%4)+1
if byte==14 or(S.WALL_ARMS[byte]~=nil and S.wall_reaches(o,back))then
pI[k]=true
n=n+1
end
end
end
return pI,n
end
function forge.wall_join(key,x,y,z,yaw)
local entry=key~=nil and OF.spawner.build_find(key)or nil
if entry==nil or entry.shape~="wall"or entry.material==nil then return key,yaw end
local pJ,n=forge.join_mask(x,y,z)
if n==0 then return key,yaw end
for _,j in ipairs(forge.WALL_JOINS)do
local want=j.tag..entry.material
if OF.spawner.build_find(want)~=nil then
for q=0,3 do
local got,hits={},0
for _,a in ipairs(j.arms)do
got[OF.spawner.world_side(a,q)]=true
end
local same=true
for k=1,4 do
if(got[k]==true)~=(pJ[k]==true)then
if not(n==1 and j.tag=="wall"and got[k]and not pJ[k])then
same=false
end
end
if got[k]and pJ[k]then hits=hits+1 end
end
if same and hits==n then return want,OF.spawner.quarter_yaw(q*0x4000)end
end
end
end
return key,yaw
end
forge.BUILD_TOOLS[#forge.BUILD_TOOLS+1]="stretch"
forge.BUILD_TOOL_NAMES.stretch="Stretch (B pulls a face, R+B pushes)"
forge.STRETCH_DELAY=12
forge.STRETCH_REPEAT=6
forge.stretchHold=nil
function forge.stretch_of(object)
if object==nil or not OF.util.asks(OF.spawner,"runtime_word")then return nil end
local word=OF.spawner.runtime_word(object)
if word==nil or not OF.stretch.sized(word)then return nil end
local _,_,w,h,d=OF.stretch.shape_decode(word)
return{w=w,h=h,d=d}
end
function forge.size_box(x,y,z,yaw,w,h,d)
local cell=ad()
local q=OF.spawner.quarter_of(yaw or 0)
local AY,AZ=w,d
if q%2==1 then AY,AZ=d,w end
return{x-AY*cell/2,x+AY*cell/2,y,y+h*cell,
z-AZ*cell/2,z+AZ*cell/2}
end
function forge.block_box(object)
local cell=ad()
local size=forge.stretch_of(object)
if size~=nil then
return forge.size_box(object.oPosX,object.oPosY,object.oPosZ,object.oFaceAngleYaw,
size.w,size.h,size.d)
end
local x0,x1=object.oPosX-cell/2,object.oPosX+cell/2
local z0,z1=object.oPosZ-cell/2,object.oPosZ+cell/2
local span=OF.util.asks(OF.spawner,"span_of")and OF.spawner.span_of(object)or 1
if span>1 then
local dx,dz=forge.span_step(object.oFaceAngleYaw)
local ET,EU=object.oPosX+dx*(span-1)*cell,object.oPosZ+dz*(span-1)*cell
x0,x1=math.min(x0,ET-cell/2),math.max(x1,ET+cell/2)
z0,z1=math.min(z0,EU-cell/2),math.max(z1,EU+cell/2)
end
return{x0,x1,object.oPosY,object.oPosY+cell,z0,z1}
end
function forge.box_free(box,uM)
local bhv=(OF.spawner or{}).BLOCK
if bhv==nil or box==nil or OF.util.binding("obj_get_first_with_behavior_id")==nil then
return true
end
local o=obj_get_first_with_behavior_id(bhv)
while o~=nil do
if o~=uM and o.activeFlags~=0 then
local b=forge.block_box(o)
if b[1]<box[2]-1 and b[2]>box[1]+1 and b[3]<box[4]-1 and b[4]>box[3]+1
and b[5]<box[6]-1 and b[6]>box[5]+1 then
return false
end
end
o=obj_get_next_with_same_behavior_id(o)
end
return true
end
function forge.stretch_face(m)
m=m or gMarioStates[0]
local x,y,z,A_,A0,A4=forge.aimed_block(m)
if x==nil then return nil end
local object=forge.cell_here(x,y,z)
if object==nil then return nil end
local zb=forge.mouseAim or forge.padAim
local sD=zb~=nil and zb.hx~=nil and m==gMarioStates[0]
if not sD and m~=nil and m.pos~=nil then
local EV,Jl,Jm=forge.cell_cursor(m)
if EV~=nil and forge.cell_here(EV,Jl,Jm)==object then
local dx,dz=m.pos.x-object.oPosX,m.pos.z-object.oPosZ
if math.abs(dx)>=math.abs(dz)then
A_,A0,A4=dx>=0 and 1 or-1,0,0
else
A_,A0,A4=0,0,dz>=0 and 1 or-1
end
end
end
return object,A_ or 0,A0 or 1,A4 or 0
end
function forge.stretch_step(object,xz,EW,xB,dir,xC)
if object==nil or object.activeFlags==0 then return false,"Aim at a block's face to stretch it."end
if not aH(object)then return false,"That one is somebody else's."end
local key=forge.block_key(object)
local entry=key~=nil and OF.spawner.build_find(key)or nil
local byte,slug=OF.spawner.block_parts(entry)
if byte==nil then return false,"Only blocks stretch."end
if entry.span~=nil then return false,"A long piece has its own length."end
if slug==OF.spawner.WATER_MATERIAL then return false,"A water block is one cell."end
local A5=OF.stretch
local size=forge.stretch_of(object)or{w=1,h=1,d=1}
local q=OF.spawner.quarter_of(object.oFaceAngleYaw or 0)
local c=({1,0,-1,0})[q+1]
local s=({0,1,0,-1})[q+1]
local axis,mi
if math.abs(EW)>0.5 then
axis,mi="h",EW>0 and 1 or-1
else
local n0,n1=xz*c-xB*s,xz*s+xB*c
if math.abs(n0)>=math.abs(n1)then
axis,mi="w",n0>0 and 1 or-1
else
axis,mi="d",n1>0 and 1 or-1
end
end
local most={w=A5.MAX_W,h=A5.MAX_H,d=A5.MAX_D}
local want=size[axis]+dir
if want<1 then return false,"It is one cell that way already."end
if want>most[axis]then
return false,OF.lang.fill("@ cells is the most that way",tostring(most[axis]))
end
local cell=ad()
local x,y,z=object.oPosX,object.oPosY,object.oPosZ
if axis=="h"then
if mi<0 then y=y-dir*cell end
else
local Jn=xz>0.5 and 1 or(xz<-0.5 and-1 or 0)
local Jo=xB>0.5 and 1 or(xB<-0.5 and-1 or 0)
x,z=x+Jn*dir*cell/2,z+Jo*dir*cell/2
end
local new={w=size.w,h=size.h,d=size.d}
new[axis]=want
if dir>0 and not forge.box_free(forge.size_box(x,y,z,object.oFaceAngleYaw,
new.w,new.h,new.d),object)then
return false,"Another block is in the way."
end
local qL=new
if new.w==1 and new.h==1 and new.d==1 then qL=false end
local made,_,objects,xD=forge.swap_blocks({{object=object,key=key,x=x,
y=y,z=z,extra=qL}},xC)
local qM=objects~=nil and objects[1]or nil
if made==0 or not qM then return false,"Nothing was stretched."end
return true,new.w.." x "..new.h.." x "..new.d,
qM,xD
end
function forge.stretch_press(m,dir)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local object,EX,EY,EZ=forge.stretch_face(m)
if object==nil then return false,"Aim at a block's face to stretch it."end
local ok,uN,xE,xF=forge.stretch_step(object,EX,EY,EZ,dir,nil)
forge.stretchHold=nil
if ok then
forge.stretchHold={object=xE,nx=EX,ny=EY,nz=EZ,dir=dir,
frames=0,batch=xF}
OF.notify.show("Stretched to @","info",2,uN)
return true
end
OF.sounds.ui("back",OF.sounds.BACK)
return false,uN
end
function forge.stretch_hold(m,input)
local hold=forge.stretchHold
if hold==nil then return false end
if input==nil or not input.held(B_BUTTON)or forge.build_tool~="stretch"then
forge.stretchHold=nil
return false
end
hold.frames=hold.frames+1
if hold.frames<forge.STRETCH_DELAY
or(hold.frames-forge.STRETCH_DELAY)%forge.STRETCH_REPEAT~=0 then
return false
end
local ok,A6,xG,xH=forge.stretch_step(hold.object,hold.nx,hold.ny,hold.nz,
hold.dir,hold.batch)
if not ok then
forge.stretchHold=nil
return false
end
hold.object,hold.batch=xG,xH
OF.notify.show("Stretched to @","info",2,A6)
return true
end
local a9={list=nil,count=-1,map={}}
function forge.block_key(object)
if object==nil then return nil end
for _,entry in ipairs(forge.placed)do
if entry.object==object then return entry.key end
end
local list=(OF.spawner or{}).BUILD_LIST or{}
if a9.list~=list or a9.count~=#list then
a9.list,a9.count,a9.map=list,#list,{}
for _,e in ipairs(list)do a9.map[e.model]=e.key end
for k,e in pairs((OF.spawner or{}).BUILD_TWINS or{})do a9.map[e.model]=k end
end
local runtime=OF.util.asks(OF.spawner,"runtime_key")and OF.spawner.runtime_key(object)or nil
if runtime~=nil then return runtime end
local model=OF.util.optional("obj_get_model_id_extended",nil,object)
return model~=nil and a9.map[model]or nil
end
function forge.aimed_block(m)
m=m or gMarioStates[0]
local ia=forge.mouseAim or forge.padAim
if ia~=nil and ia.hx~=nil and m==gMarioStates[0]then
return ia.hx,ia.hy,ia.hz,ia.nx,ia.ny,ia.nz
end
local x,y,z=forge.cell_cursor(m)
if x==nil then return nil end
if forge.cell_here(x,y,z)~=nil then return x,y,z,0,1,0 end
if forge.cell_here(x,y-bU(),z)~=nil then return x,y-bU(),z,0,1,0 end
return nil
end
function forge.pick_block(m)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
m=m or gMarioStates[0]
local x,y,z=forge.aimed_block(m)
local object=x~=nil and forge.cell_here(x,y,z)or nil
if object==nil then return false,"Aim at a block to pick it."end
local key=forge.block_key(object)
local base,sE=bi(key)
if base==nil then return false,"The forge has no block like that."end
local index=nil
for i,e in ipairs(OF.spawner.BUILD_LIST)do
if e.key==base.key then index=i end
end
if index==nil then return false,"The forge has no block like that."end
forge.build_pick=index
forge.prefabPick=nil
forge.build_flip=sE
local yaw=OF.spawner.quarter_yaw(object.oFaceAngleYaw or 0)
if base.slope~=nil then
yaw=(yaw-forge.view_yaw(m)-0x8000)%0x10000
end
forge.build_turn=math.floor(OF.spawner.quarter_yaw(yaw)/0x4000+0.5)%4
OF.sounds.ui("move",OF.sounds.MOVE)
return true,base.name
end
function forge.swap_blocks(list,xI)
local n2,gW,wanted={},0,{}
for _,row in ipairs(list)do
local object=row.object
if object~=nil and object.activeFlags~=0 and aH(object)then
local jK=forge.block_key(object)
local was=forge.mover_row({
key=jK,x=object.oPosX,y=object.oPosY,z=object.oPosZ,
yaw=object.oFaceAngleYaw or 0,pitch=object.oFaceAnglePitch or 0,
size=J},object)
table.insert(n2,was)
local gX=row.extra
if gX==nil then gX=was.stretch end
if gX==false then gX=nil end
table.insert(wanted,{key=row.key,x=row.x or object.oPosX,
y=row.y or object.oPosY,z=row.z or object.oPosZ,
yaw=row.yaw or object.oFaceAngleYaw or 0,old=jK,extra=gX,
was=was})
for index=#forge.placed,1,-1 do
if forge.placed[index].object==object then table.remove(forge.placed,index)end
end
OF.spawner.take_down(object,jK)
elseif object~=nil then
gW=gW+1
end
end
if#wanted==0 then return 0,gW end
av=true
local gY=ah()
local made,objects=0,{}
for _,w in ipairs(wanted)do
local object=OF.spawner.spawn_at(w.key,w.x,w.y,w.z,w.yaw,w.extra)
if object==nil and w.old~=nil then
object=forge.spawn_row(w.was,w.was.x,w.was.y,w.was.z,w.was.yaw,0)
if object~=nil then
table.insert(forge.placed,{object=object,key=w.old,
size=J,batch=gY})
end
elseif object~=nil then
table.insert(forge.placed,{object=object,key=w.key,
size=J,batch=gY})
made=made+1
end
table.insert(objects,object or false)
end
aw()
av=false
if not forge.merge_swap(xI,gY)then forge.remember_swap(n2,gY)end
aa()
forge.publish_reach()
OF.sounds.ui("select",OF.sounds.PICK)
return made,gW,objects,gY
end
local function n3(key,material)
local base,sF=bi(key)
if base==nil then return nil end
local index=forge.build_index(material,forge.shape_of(base))
local entry=index~=nil and OF.spawner.BUILD_LIST[index]or nil
if entry==nil then return nil end
if sF then return entry.flipped end
return entry.key
end
function forge.reshape_block(m,step)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
m=m or gMarioStates[0]
local x,y,z=forge.aimed_block(m)
local object=x~=nil and forge.cell_here(x,y,z)or nil
if object==nil then return false,"Aim at a block to reshape it."end
if not aH(object)then return false,"That one is somebody else's."end
local base,k5=bi(forge.block_key(object))
if base==nil then return false,"The forge has no block like that."end
local material,shape=forge.material_of(base),forge.shape_of(base)
local f,v=forge.shape_family(shape)
if f==nil then return false,"This block has no other shape."end
local shapes=forge.SHAPE_FAMILIES[f].shapes
step=(tonumber(step)or 1)>=0 and 1 or-1
for k=1,#shapes-1 do
local want=shapes[((v-1+k*step)%#shapes)+1]
local index=forge.build_index(material,want)
local entry=index~=nil and OF.spawner.BUILD_LIST[index]or nil
local key=entry~=nil and((k5 and entry.flipped)or(not k5 and entry.key))
or nil
if key then
forge.swap_blocks({{object=object,key=key}})
return true,forge.shape_name(want)
end
end
return false,OF.lang.fill("Only one shape of @ in this texture",
string.lower(OF.lang.t(forge.SHAPE_FAMILIES[f].name)))
end
forge.SURFACE_MAX=64
local function iz(m)
local x,y,z,sG,sH,sI=forge.aimed_block(m)
if x==nil then return nil end
local cell=bU()
if forge.build_tool~="surface"then
return forge.brush_cells(x,y,z,sG,sH,sI),sG,sH,sI
end
local first=forge.cell_here(x,y,z)
local base=first~=nil and bi(forge.block_key(first))or nil
local material=base~=nil and forge.material_of(base)or nil
if material==nil then return{},sG,sH,sI end
local plane=forge.brush_cells(0,0,0,sG,sH,sI,3)
local steps={}
for _,p in ipairs(plane)do
if(p.x~=0 and p.y==0 and p.z==0)or(p.x==0 and p.y~=0 and p.z==0)
or(p.x==0 and p.y==0 and p.z~=0)then
table.insert(steps,p)
end
end
local seen,out,mj={},{},{{x=x,y=y,z=z}}
local Jp,Jq,Jr=math.floor((sG or 0)+0.5),math.floor((sH or 0)+0.5),
math.floor((sI or 0)+0.5)
while#mj>0 and#out<forge.SURFACE_MAX do
local c=table.remove(mj,1)
local id=forge.cell_of(c.x)..":"..forge.cell_of(c.y)..":"..forge.cell_of(c.z)
if not seen[id]then
seen[id]=true
local o=forge.cell_here(c.x,c.y,c.z)
local b=o~=nil and bi(forge.block_key(o))or nil
if b~=nil and forge.material_of(b)==material
and forge.cell_here(c.x+Jp*cell,c.y+Jq*cell,c.z+Jr*cell)==nil then
table.insert(out,c)
for _,s in ipairs(steps)do
table.insert(mj,{x=c.x+s.x,y=c.y+s.y,z=c.z+s.z})
end
end
end
end
return out,sG,sH,sI
end
function forge.paint_press(m)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
m=m or gMarioStates[0]
local material=forge.build_material()
if material==nil then return false,"This build has no blocks to build with."end
local cells=iz(m)
if cells==nil then return false,"Aim at a block to paint it."end
local list,seen,missing={},{},0
local function want(x,y,z)
local o=forge.cell_here(x,y,z)
if o==nil or seen[o]then return end
seen[o]=true
local key=forge.block_key(o)
local new=key~=nil and n3(key,material)or nil
if new==nil then missing=missing+1 return end
if new~=key then table.insert(list,{object=o,key=new})end
end
for _,c in ipairs(cells)do
want(c.x,c.y,c.z)
for _,img in ipairs(forge.sym_images(c.x,c.z))do want(img.x,c.y,img.z)end
end
if#list==0 then
OF.sounds.ui("back",OF.sounds.BACK)
if missing>0 then
return false,"This texture does not come in that shape."
end
return false,"Nothing to paint there."
end
local made,n4=forge.swap_blocks(list)
if made==0 then return false,"Those are somebody else's."end
if n4>0 then
return true,OF.lang.fill("Painted @ - @ were somebody else's",tostring(made),
tostring(n4))
end
return true
end
function forge.lay_all(m)
local x,y,z,A7,A8,A9=forge.lay_cell(m)
if x==nil then return 0,0,0 end
A7,A8,A9=A7 or 0,A8 or 1,A9 or 0
local key,yaw=forge.build_place_key(),forge.build_yaw()
local placed,wanted,full=0,0,0
ah()
for _,c in ipairs(forge.brush_cells(x,y,z,A7,A8,A9))do
local spots={{x=c.x,z=c.z,key=key,yaw=yaw}}
for _,img in ipairs(forge.sym_images(c.x,c.z))do
local k,w,Js,Jt=forge.mirror_block(key,yaw,img.acrossX,img.acrossZ)
table.insert(spots,{x=img.x+Js,z=img.z+Jt,key=k,yaw=w})
end
for _,s in ipairs(spots)do
wanted=wanted+1
local ok,Ba=bC(s.key,s.x,c.y,s.z,s.yaw)
if ok then placed=placed+1 elseif Ba=="full"then full=full+1 end
end
end
aw()
return placed,wanted,full
end
forge.FILL_MAX=1000
function forge.box_cells(uO)
local box=forge.selection()
if box==nil then return nil,0 end
local x0,x1=forge.cell_of(box.minX),forge.cell_of(box.maxX)
local Bb,Bc=forge.cell_of(box.minY),forge.cell_of(box.maxY)
local z0,z1=forge.cell_of(box.minZ),forge.cell_of(box.maxZ)
local count=(x1-x0+1)*(Bc-Bb+1)*(z1-z0+1)
if count>forge.FILL_MAX then return nil,count end
local out={}
for y=Bb,Bc do
for z=z0,z1 do
for x=x0,x1 do
local face=x==x0 or x==x1 or y==Bb or y==Bc or z==z0 or z==z1
if not uO or face then
out[#out+1]={x=forge.cell_at(x),y=forge.cell_at(y),
z=forge.cell_at(z),i=x,j=y,k=z}
end
end
end
end
return out,count,{x0=x0,x1=x1,z0=z0,z1=z1}
end
function forge.box_fill(uP)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if forge.marks()<2 then return false,"Mark a box first - B marks two corners."end
local key=forge.build_place_key()
if key==nil then return false,"Choose a block first."end
local cells,count,edge=forge.box_cells(uP)
if cells==nil then
return false,OF.lang.fill("That box is @ cells - @ at most in one fill",
tostring(count),tostring(forge.FILL_MAX))
end
local yaw=forge.build_yaw()
local dL,k6={},{}
local opened=forge.cell_pass_open()
for _,c in ipairs(cells)do
local run=forge.span_cells(key,c.x,c.z,yaw)
local fits=true
for _,r in ipairs(run)do
local Bd,Be=forge.cell_of(r.x),forge.cell_of(r.z)
local id=Bd..","..c.j..","..Be
if Bd<edge.x0 or Bd>edge.x1 or Be<edge.z0 or Be>edge.z1
or k6[id]or forge.cell_here(r.x,c.y,r.z)~=nil then
fits=false
break
end
end
if fits then
for _,r in ipairs(run)do
k6[forge.cell_of(r.x)..","..c.j..","..forge.cell_of(r.z)]=true
end
dL[#dL+1]=c
end
end
forge.cell_pass_close(opened)
if#dL==0 then
OF.sounds.ui("back",OF.sounds.BACK)
return false,"The box is full already."
end
local room=OF.util.asks(OF.spawner,"fair_share")and OF.spawner.fair_share(#dL)or#dL
if room<#dL then
OF.sounds.ui("back",OF.sounds.BACK)
return false,OF.lang.fill("That needs @ blocks - there is room for @",
tostring(#dL),tostring(room))
end
local placed=0
ah()
for _,c in ipairs(dL)do
if bC(key,c.x,c.y,c.z,yaw)then placed=placed+1 end
end
aw()
if placed==0 then
OF.sounds.ui("back",OF.sounds.BACK)
return false,"Nothing was placed."
end
forge.publish_reach()
OF.sounds.ui("select",OF.sounds.PICK)
if placed<#dL then
return true,OF.lang.fill("Laid @ of @",tostring(placed),tostring(#dL))
end
return true,OF.lang.fill("Filled the box - @ blocks",tostring(placed))
end
function forge.take_twins(x,y,z)
local taken=0
for _,img in ipairs(forge.sym_images(x,z))do
local o=forge.cell_here(img.x,y,img.z)
if o~=nil and aH(o)then
local key=nil
for index=#forge.placed,1,-1 do
if forge.placed[index].object==o then
key=forge.placed[index].key
table.remove(forge.placed,index)
end
end
OF.spawner.take_down(o,key)
taken=taken+1
end
end
return taken
end
forge.REACH_EDGES={walk=24,jump=362,double=504,triple=656,drop_safe=1100}
forge.REACH_CLASS_ORDER={"walk","drop","jump","double","triple","hurts","kick","out"}
forge.REACH_WORDS={walk="walk on",drop="a safe drop",jump="one jump",
double="a double jump",triple="a triple jump or a ledge grab",
hurts="a drop that hurts",kick="wall kicks only",out="out of reach"}
forge.REACH_COLOURS={
walk={92,214,120},drop={140,204,242},jump={204,230,89},
double={250,204,64},triple={250,148,51},hurts={242,115,166},
kick={191,128,242},out={235,77,77},
}
forge.SHAPE_TOPS={slab=100,plate=20,slab2=100,slab4=100,plate2=20,plate4=20}
function forge.walk_class(eu,pK)
local e=forge.REACH_EDGES
eu=tonumber(eu)or 0
if eu<0 then
if-eu>e.drop_safe then return"hurts"end
if-eu<=e.walk then return"walk"end
return"drop"
end
if eu<=e.walk then return"walk"end
if eu<=e.jump then return"jump"end
if eu<=e.double then return"double"end
if eu<=e.triple then return"triple"end
return pK and"kick"or"out"
end
function forge.cell_walk(m,E_,E0,Ju)
m=m or gMarioStates[0]
if m==nil or m.pos==nil or E_==nil then return nil end
local entry=aj(forge.build_pick)
local shape=forge.shape_of(entry)
local top=forge.SHAPE_TOPS[shape or""]or bU()
if forge.build_flip then top=bU()end
local pL=E0+top-m.pos.y
local jL=false
if pL>forge.REACH_EDGES.triple then
local cell=bU()
for _,d in ipairs({{cell,0},{-cell,0},{0,cell},{0,-cell}})do
if forge.cell_here(E_+d[1],E0+cell,Ju+d[2])~=nil then jL=true end
end
end
return forge.walk_class(pL,jL),pL
end
end
do
forge.prefabPick=nil
local ib="prefab_draft"
local ev=900
local f7=16
forge.MY_PATH="forge-prefabs.txt"
forge.MY_FORM="ofprefabs1"
forge.MY_MOST=40
forge.myPrefabs=nil
local bb=nil
function forge.prefab_parse(text,name)
if type(text)~="string"or text:sub(1,3)~="v1;"then return nil end
local pieces={}
local hi={0,0,0}
for part in string.gmatch(text,"[^;]+")do
local f={}
for v in string.gmatch(part,"[^%.]+")do f[#f+1]=v end
if#f>=7 and f[1]~="mv"and f[1]~="lg"and f[1]~="pp"and f[1]~="lw"then
local x,y,z,turn=tonumber(f[3]),tonumber(f[4]),tonumber(f[5]),tonumber(f[6])
if x~=nil and y~=nil and z~=nil and turn~=nil then
local piece={x,y,z,f[1],f[2],turn%4,f[7]=="1"}
local Bf,Bg,Bh=1,1,1
for k=8,#f do
local a,b,c=f[k]:match("^(%d+)x(%d+)x(%d+)$")
local zc=f[k]:match("^%$(%x%x%x%x%x%x)$")
if a~=nil then
Bf,Bg,Bh=tonumber(a),tonumber(b),tonumber(c)
piece[8]={Bf,Bg,Bh}
elseif zc~=nil then
piece[9]=tonumber(zc,16)
end
end
hi[1],hi[2],hi[3]=math.max(hi[1],x+Bf),math.max(hi[2],y+Bg),math.max(hi[3],z+Bh)
pieces[#pieces+1]=piece
end
end
end
if#pieces==0 then return nil end
return{key="mine",name=name or"My build",size=hi,pieces=pieces,mine=true,text=text}
end
local function a0(Bi)
local hide=OF.util.binding("mod_fs_hide_errors")
if hide~=nil then pcall(hide,true)end
local ok,result=pcall(Bi)
if hide~=nil then pcall(hide,false)end
if not ok then return nil end
return result
end
local function k7(make)
local get=OF.util.binding("mod_fs_get")
if get==nil then return nil,nil end
local ew=a0(function()return get()end)
if ew==nil and make then
local n5=OF.util.binding("mod_fs_create")
if n5~=nil then ew=a0(function()return n5()end)end
end
if ew==nil then return nil,nil end
local file=a0(function()return ew:get_file(forge.MY_PATH)end)
if file==nil and make then file=a0(function()return ew:create_file(forge.MY_PATH,true)end)end
if file==nil then return ew,nil end
a0(function()return file:set_text_mode(true)end)
a0(function()return file:rewind()end)
return ew,file
end
function forge.my_prefabs()
if forge.myPrefabs~=nil then return forge.myPrefabs end
forge.myPrefabs={}
local _,file=k7(false)
local text=file~=nil and a0(function()return file:read_string()end)or nil
if type(text)=="string"then
local first=true
for line in string.gmatch(text.."\n","([^\n]*)\n")do
if first then
if line~=forge.MY_FORM then break end
first=false
elseif line~=""and#forge.myPrefabs<forge.MY_MOST then
local name,Bj=line:match("^([^\t]*)\t(.*)$")
local p=forge.prefab_parse(Bj,name)
if p~=nil then forge.myPrefabs[#forge.myPrefabs+1]=p end
end
end
end
bb=nil
return forge.myPrefabs
end
local function jM()
local xJ,file=k7(true)
if file==nil then return false end
local out={forge.MY_FORM}
for _,p in ipairs(forge.myPrefabs or{})do
out[#out+1]=(p.name:gsub("[\t\n]"," ")).."\t"..p.text
end
local size=tonumber(file.size)or 0
if size>0 then a0(function()return file:erase(size)end)end
a0(function()return file:rewind()end)
if a0(function()return file:write_string(table.concat(out,"\n").."\n")end)~=true then return false end
if xJ==nil then return false end
return OF.fsb.mark("forge",true)
end
function forge.my_prefab_save()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local text,count=forge.prefab_draft()
if text==nil then return false,count end
local mine=forge.my_prefabs()
if#mine>=forge.MY_MOST then
return false,OF.lang.fill("You keep @ prefabs already - forget one first",tostring(forge.MY_MOST))
end
local n=#mine+1
local p=forge.prefab_parse(text,"My build "..n)
if p==nil then return false,"Only blocks and shapes are kept in a prefab of yours."end
mine[#mine+1]=p
bb=nil
if not jM()then
table.remove(mine)
return false,"This game would not save the file."
end
OF.sounds.ui("select",OF.sounds.PICK)
return true,OF.lang.fill("Kept @ as @ on this machine",tostring(#p.pieces),p.name)
end
function forge.my_prefab_forget(index)
local mine=forge.my_prefabs()
local p=mine[index]
if p==nil then return false,"No such prefab."end
table.remove(mine,index)
bb=nil
forge.prefabPick=nil
if not jM()then return false,"This game would not save the file."end
OF.sounds.ui("back",OF.sounds.BACK)
return true,OF.lang.fill("Forgot @",p.name)
end
forge.PREFAB_SCALES={1,2,3}
forge.prefabScale=1
function forge.prefab_scale_step()
local at=1
for i,k in ipairs(forge.PREFAB_SCALES)do if k==forge.prefabScale then at=i end end
forge.prefabScale=forge.PREFAB_SCALES[at%#forge.PREFAB_SCALES+1]
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
function forge.prefab_list()
local qN=(OF.spawner or{}).PREFABS or{}
local mine=forge.my_prefabs()
if#mine==0 then return qN end
if bb~=nil and bb.lib==qN and bb.n==#mine then return bb.list end
local list={}
for _,p in ipairs(qN)do list[#list+1]=p end
for _,p in ipairs(mine)do list[#list+1]=p end
bb={lib=qN,n=#mine,list=list}
return list
end
function forge.prefab_picked()
if forge.prefabPick==nil then return nil end
return forge.prefab_list()[forge.prefabPick]
end
function forge.prefab_cells(prefab,Jv,Jw,Jx,turn)
local out={}
if prefab==nil then return out end
local cell=ad()
local k=math.max(1,math.floor(tonumber(forge.prefabScale)or 1))
for _,piece in ipairs(prefab.pieces or{})do
local size=type(piece[8])=="table"and piece[8]or nil
local sx,uQ,sz=1,1,1
if size~=nil then sx,uQ,sz=size[1]or 1,size[2]or 1,size[3]or 1 end
sx,uQ,sz=sx*k,uQ*k,sz*k
local x,z=piece[1]*k+(sx-1)/2,piece[3]*k+(sz-1)/2
for _=1,(turn or 0)%4 do x,z=z,-x end
local key
if piece[4]=="cube"then
key="blk"..piece[5]
else
key=(piece[7]and"u"or"")..piece[4]..piece[5]
end
local qO=nil
if sx*uQ*sz>1 then
local w,d=sx,sz
if(piece[6]or 0)%2==1 then w,d=sz,sx end
qO={w=w,h=uQ,d=d}
end
table.insert(out,{x=Jv+x*cell,y=Jw+piece[2]*k*cell,z=Jx+z*cell,
key=key,yaw=((piece[6]+(turn or 0))%4)*0x4000,extra=qO,tint=piece[9]})
end
return out
end
function forge.prefab_movers(prefab,Jy,Jz,JA,turn)
local out={}
if(forge.prefabScale or 1)>1 then return out end
if prefab==nil then return out end
local cell=ad()
for _,row in ipairs(prefab.movers or{})do
local x,z=row[1],row[3]
for _=1,(turn or 0)%4 do x,z=z,-x end
local shape,slug=row[4],row[5]
local key
if shape=="log"or shape=="logwide"then key="mv"..shape
elseif shape=="cube"then key="mvblk"..slug
else key="mv"..shape..slug end
local points={}
for _,p in ipairs(row[10]or{})do
local Bk,Bl=p[1],p[3]
for _=1,(turn or 0)%4 do Bk,Bl=Bl,-Bk end
table.insert(points,{x=Bk,y=p[2],z=Bl,speed=p[4],wait=p[5]})
end
table.insert(out,{key=key,x=Jy+x*cell,y=Jz+row[2]*cell,
z=JA+z*cell,yaw=(((row[6]or 0)+(turn or 0))%4)*0x4000,
spec={mode=row[7],trigger=row[8],phase=row[9],points=points,
link=tonumber(row[11])or 0}})
end
return out
end
forge.PREFAB_LOGIC_KEYS={target="lgtarget",button="lgbutton",zone="lgzone"}
function forge.prefab_logic(prefab,JB,JC,JD,turn)
local out={}
if(forge.prefabScale or 1)>1 then return out end
if prefab==nil or prefab.logic==nil then return out end
local cell=ad()
for _,row in ipairs(prefab.logic)do
local key=forge.PREFAB_LOGIC_KEYS[row[4]]
if key~=nil then
local x,z=row[1],row[3]
for _=1,(turn or 0)%4 do x,z=z,-x end
table.insert(out,{key=key,x=JB+x*cell,y=JC+row[2]*cell,
z=JD+z*cell,yaw=(((row[5]or 0)+(turn or 0))%4)*0x4000,
link=tonumber(row[6])or 1})
end
end
return out
end
function forge.prefab_things(prefab,JE,JF,JG,turn)
local out={}
if(forge.prefabScale or 1)>1 then return out end
if prefab==nil or prefab.things==nil then return out end
local cell=ad()
for _,row in ipairs(prefab.things)do
local x,z=row[1],row[3]
for _=1,(turn or 0)%4 do x,z=z,-x end
table.insert(out,{key=row[4],look=tonumber(row[5])or 1,x=JE+x*cell,y=JF+row[2]*cell,
z=JG+z*cell,yaw=(((row[6]or 0)+(turn or 0))%4)*0x4000})
end
return out
end
function forge.prefab_numbers(prefab)
local mk={}
for _,row in ipairs(prefab~=nil and prefab.movers or{})do
if row[8]=="wired"and(tonumber(row[11])or 0)>0 then table.insert(mk,row[11])end
end
for _,row in ipairs(prefab~=nil and prefab.logic or{})do table.insert(mk,row[6])end
if#mk==0 then return{}end
if not OF.util.asks(OF.logic,"renumber")then return nil end
return OF.logic.renumber(mk)
end
function forge.prefab_pipes(prefab,JH,JI,JJ,turn)
local out={}
if(forge.prefabScale or 1)>1 then return out end
if prefab==nil or prefab.pipes==nil then return out end
local cell=ad()
local ml,used={},{}
local function k8(t)
t=tonumber(t)or 0
if t==0 then return 0 end
if ml[t]==nil then
local n=forge.pipe_new_tag()
while used[n]do n=n%0x7FFF+1 end
used[n]=true
ml[t]=n
end
return ml[t]
end
for _,row in ipairs(prefab.pipes)do
local x,z=row[1],row[3]
for _=1,(turn or 0)%4 do x,z=z,-x end
local kind=tonumber(row[5])or 0
local level=kind==forge.PIPE_LEVEL and forge.keep_level_of_id(tostring(row[6]))or 0
if kind==forge.PIPE_LEVEL and level==nil then kind,level=forge.PIPE_NONE,0 end
table.insert(out,{x=JH+x*cell,y=JI+row[2]*cell,z=JJ+z*cell,
yaw=(((row[4]or 0)+(turn or 0))%4)*0x4000,
pipe={kind=kind,level=level,area=tonumber(row[7])or 1,
tag=k8(row[8]),pair=k8(row[9])}})
end
return out
end
function forge.prefab_choose(index)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if forge.prefab_list()[index]==nil then return false,"No such prefab."end
forge.prefabPick=index
local opened,n6=forge.ensure_open()
if not opened then return false,n6 end
if not forge.build_on then
local ok,why=forge.build_toggle()
if not ok then return false,why end
end
forge.prefabPick=index
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
function forge.prefab_place()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local prefab=forge.prefab_picked()
if prefab==nil then return false,"No prefab picked."end
local m=gMarioStates[0]
if m==nil then return false end
local sJ,uR,uS=forge.cell_cursor(m)
if sJ==nil then return false end
local cells=forge.prefab_cells(prefab,sJ,uR,uS,forge.build_turn)
local missing=0
local Bm=OF.stretch or{}
for _,c in ipairs(cells)do
if OF.spawner.build_find(c.key)==nil then missing=missing+1 end
local e=c.extra
if e~=nil and(e.w>(Bm.MAX_W or 32)or e.h>(Bm.MAX_H or 16)or e.d>(Bm.MAX_D or 32))then
return false,"Too big at that size - a piece would pass the largest a block can stretch"
end
end
if missing>0 then
return false,OF.lang.fill("@ of its blocks are not in this copy of the mod",
tostring(missing))
end
local room=OF.util.asks(OF.spawner,"fair_share")
and OF.spawner.fair_share(#cells)or#cells
if room<#cells then
OF.sounds.ui("back",OF.sounds.BACK)
return false,OF.lang.fill("It needs @ blocks; only @ are free",tostring(#cells),
tostring(room))
end
local numbers=forge.prefab_numbers(prefab)
if numbers==nil then
OF.sounds.ui("back",OF.sounds.BACK)
return false,"Every number in this level is taken."
end
local placed,full=0,0
ah()
for _,c in ipairs(cells)do
forge.layTint=c.tint or false
local ok,Bn=bC(c.key,c.x,c.y,c.z,OF.spawner.quarter_yaw(c.yaw),c.extra)
forge.layTint=nil
if ok then placed=placed+1
elseif Bn=="full"then full=full+1 end
end
for _,mv in ipairs(forge.prefab_movers(prefab,sJ,uR,uS,forge.build_turn))do
if mv.spec.trigger=="wired"then mv.spec.link=numbers[mv.spec.link]or 0 end
local o=OF.spawner.spawn_mover(mv.key,mv.x,mv.y,mv.z,mv.yaw,mv.spec)
if o~=nil then
aa()
table.insert(forge.placed,{object=o,key=mv.key,size=J,
batch=aU()})
placed=placed+1
end
end
local k9=OF.logic~=nil and OF.logic.forgeLink or nil
for _,lg in ipairs(forge.prefab_logic(prefab,sJ,uR,uS,forge.build_turn))do
if OF.logic~=nil then OF.logic.forgeLink=numbers[lg.link]or lg.link end
local o=OF.spawner.spawn_at(lg.key,lg.x,lg.y,lg.z,lg.yaw)
if o~=nil then
aa()
table.insert(forge.placed,{object=o,key=lg.key,size=J,
batch=aU()})
placed=placed+1
end
end
if OF.logic~=nil and k9~=nil then OF.logic.forgeLink=k9 end
local gZ,ic={},false
for i,th in ipairs(forge.prefab_things(prefab,sJ,uR,uS,forge.build_turn))do
local o=OF.util.asks(OF.spawner,"spawn_look")and OF.spawner.spawn_look(th.key,th.look,th.x,th.y,th.z,
th.yaw)or nil
if o~=nil then
aa()
table.insert(forge.placed,{object=o,key=th.key,size=J,batch=aU()})
placed=placed+1
gZ[i]=o
if th.key=="onoff"or OF.spawner.ONOFF_KEYS_BY_NAME[th.key]~=nil then ic=true end
end
end
if ic and OF.util.asks(OF.spawner,"ask_onoff_on")then OF.spawner.ask_onoff_on(0)end
if prefab.circuit~=nil and OF.util.asks(OF.logic and OF.logic.circuit,"prefab_wire")then
local _,refused=OF.logic.circuit.prefab_wire(gZ,prefab.circuit,prefab.circuitSet)
if refused~=nil then OF.util.report(false,refused)end
end
local mm={}
for _,row in ipairs((forge.prefabScale or 1)==1 and prefab.wires or{})do
local w=OF.util.asks(OF.logic,"wire_mapped")and OF.logic.wire_mapped(row,numbers)or nil
if w~=nil then table.insert(mm,w)end
end
if#mm>0 and OF.util.asks(OF.logic,"ask_wires")then
OF.util.report(OF.logic.ask_wires("add",OF.logic.encode(mm)))
end
for _,uT in ipairs(forge.prefab_pipes(prefab,sJ,uR,uS,forge.build_turn))do
local o=forge.pipe_spawn("warppipe",uT.x,uT.y,uT.z,uT.yaw,uT.pipe)
if o~=nil then
aa()
table.insert(forge.placed,{object=o,key="warppipe",size=J,
batch=aU()})
placed=placed+1
end
end
aw()
forge.publish_reach()
if placed==0 then
OF.sounds.ui("back",OF.sounds.BACK)
return false,full>0 and"Those cells all have blocks in them."or"Nothing was placed."
end
OF.sounds.ui("select",OF.sounds.PICK)
if full>0 then
return true,OF.lang.fill("Laid @; @ cells were already full",tostring(placed),
tostring(full))
end
return true
end
function forge.prefab_guide(m)
local prefab=forge.prefab_picked()
if prefab==nil then return nil end
local E1,JK,JL=forge.cell_cursor(m)
if E1==nil then return nil end
local cells=forge.prefab_cells(prefab,E1,JK,JL,forge.build_turn)
if#cells==0 then return nil end
local half=ad()/2
local x0,x1,xK,xL,z0,z1=math.huge,-math.huge,math.huge,-math.huge,math.huge,-math.huge
for _,c in ipairs(cells)do
local e=c.extra or{w=1,h=1,d=1}
local b=forge.size_box(c.x,c.y,c.z,c.yaw,e.w,e.h,e.d)
x0,x1=math.min(x0,b[1]),math.max(x1,b[2])
z0,z1=math.min(z0,b[5]),math.max(z1,b[6])
xK,xL=math.min(xK,b[3]),math.max(xL,b[4])
end
local function p(x,y,z)return{x=x,y=y,z=z}end
local out={}
for _,y in ipairs({xK,xL})do
table.insert(out,{p(x0,y,z0),p(x1,y,z0)})
table.insert(out,{p(x1,y,z0),p(x1,y,z1)})
table.insert(out,{p(x1,y,z1),p(x0,y,z1)})
table.insert(out,{p(x0,y,z1),p(x0,y,z0)})
end
for _,x in ipairs({x0,x1})do
for _,z in ipairs({z0,z1})do table.insert(out,{p(x,xK,z),p(x,xL,z)})end
end
return out
end
function forge.prefab_draft()
local box=forge.selection()
if box==nil then return nil,"Mark a box round the blocks first."end
local found={}
local lo={math.huge,math.huge,math.huge}
for _,placed in ipairs(forge.placed)do
local o=placed.object
local entry=placed.key~=nil and OF.spawner.build_find(placed.key)or nil
if o~=nil and o.activeFlags~=0 and entry~=nil
and o.oPosX>=box.minX and o.oPosX<=box.maxX
and o.oPosY>=box.minY and o.oPosY<=box.maxY
and o.oPosZ>=box.minZ and o.oPosZ<=box.maxZ then
local shape,flip=forge.shape_of(entry),0
if entry.upright~=nil then
shape=shape:gsub("^u","")
flip=1
end
local material=forge.material_of(entry)
if entry.upright~=nil then material=placed.key:sub(#entry.slope+1)end
local turn=math.floor((tonumber(o.oFaceAngleYaw)or 0)/0x4000+0.5)%4
local c={shape,material,forge.cell_of(o.oPosX),forge.cell_of(o.oPosY),
forge.cell_of(o.oPosZ),turn,flip}
local size=forge.stretch_of(o)
if size~=nil then
local Bo,Bp=size.w,size.d
if turn%2==1 then Bo,Bp=size.d,size.w end
local cell=ad()
c[3]=forge.cell_of(o.oPosX-(Bo-1)*cell/2)
c[5]=forge.cell_of(o.oPosZ-(Bp-1)*cell/2)
c[8]=Bo.."x"..size.h.."x"..Bp
end
for k=1,3 do lo[k]=math.min(lo[k],c[k+2])end
if type(placed.tint)=="number"then c.tint=string.format("$%06X",placed.tint%0x1000000)end
table.insert(found,c)
end
end
local links={}
local mn={}
for _,placed in ipairs(forge.placed)do
local o=placed.object
local entry=placed.key~=nil and OF.spawner.mover_find(placed.key)or nil
local spec=(o~=nil and o.activeFlags~=0 and entry~=nil)
and OF.spawner.mover_read(o)or nil
if spec~=nil and o.oHomeX>=box.minX and o.oHomeX<=box.maxX
and o.oHomeY>=box.minY and o.oHomeY<=box.maxY
and o.oHomeZ>=box.minZ and o.oHomeZ<=box.maxZ then
local shape,slug
if entry.log then shape,slug=placed.key:sub(3),"-"
else
local block=OF.spawner.build_find(entry.block)
shape=block~=nil and forge.shape_of(block)or"cube"
slug=entry.material or"-"
end
local zd={}
for _,p in ipairs(spec.points)do
table.insert(zd,table.concat({p.x,p.y,p.z,p.speed,p.wait},":"))
end
local c={forge.cell_of(o.oHomeX),forge.cell_of(o.oHomeY),forge.cell_of(o.oHomeZ)}
for k=1,3 do lo[k]=math.min(lo[k],c[k])end
if spec.trigger=="wired"and(spec.link or 0)>0 then links[spec.link]=true end
table.insert(mn,{shape=shape,slug=slug,c=c,spec=spec,
pts=table.concat(zd,","),
turn=math.floor((tonumber(o.oFaceAngleYaw)or 0)/0x4000+0.5)%4})
end
end
local pipes={}
for _,placed in ipairs(forge.placed)do
local o=placed.object
local d=forge.pipe_read~=nil and forge.pipe_read(o)or nil
if d~=nil and o.oPosX>=box.minX and o.oPosX<=box.maxX
and o.oPosY>=box.minY and o.oPosY<=box.maxY
and o.oPosZ>=box.minZ and o.oPosZ<=box.maxZ then
local c={forge.cell_of(o.oPosX),forge.cell_of(o.oPosY),forge.cell_of(o.oPosZ)}
for k=1,3 do lo[k]=math.min(lo[k],c[k])end
local id=d.kind==forge.PIPE_LEVEL and forge.keep_level_id(d.level)or"-"
table.insert(pipes,{c=c,d=d,id=id or"-",
turn=math.floor((tonumber(o.oFaceAngleYaw)or 0)/0x4000+0.5)%4})
end
end
local qP,ze={},{}
local LG=OF.logic
for _,placed in ipairs(forge.placed)do
local o=placed.object
local kind=(o~=nil and o.activeFlags~=0 and LG~=nil and placed.key~=nil)
and(LG.KEYS[placed.key]or 0)or 0
if kind>0 and o.oPosX>=box.minX and o.oPosX<=box.maxX
and o.oPosY>=box.minY and o.oPosY<=box.maxY
and o.oPosZ>=box.minZ and o.oPosZ<=box.maxZ then
local c={forge.cell_of(o.oPosX),forge.cell_of(o.oPosY),forge.cell_of(o.oPosZ)}
for k=1,3 do lo[k]=math.min(lo[k],c[k])end
links[LG.link(o)]=true
table.insert(qP,{c=c,kind=LG.KIND_NAMES[kind],link=LG.link(o),
turn=math.floor((tonumber(o.oFaceAngleYaw)or 0)/0x4000+0.5)%4})
end
end
if LG~=nil and type(LG.forge_wires)=="function"then
for _,w in ipairs(LG.forge_wires())do
local code=LG.encode({w})
if OF.logic.wire_inside(w,links)and not code:find("[%.,;]")then
table.insert(ze,code)
end
end
end
local aus,zf,zg={},{},{}
local AU=LG~=nil and LG.circuit or nil
if AU~=nil then
local mo={}
for _,placed in ipairs(forge.placed)do
local o=placed.object
local kind=(o~=nil and o.activeFlags~=0)and AU.kind_of(o)or nil
local entry=kind~=nil and placed.key~=nil and OF.spawner.find(placed.key)or nil
if entry~=nil and o.oPosX>=box.minX and o.oPosX<=box.maxX
and o.oPosY>=box.minY and o.oPosY<=box.maxY
and o.oPosZ>=box.minZ and o.oPosZ<=box.maxZ then
local look=1
local Bq=(math.floor(tonumber(o.oBehParams)or 0)>>8)&0xFF
for i,v in ipairs(entry.variants or{})do
if v.value==AU.byte_of(AU.KINDS[kind].id)and(v.mask==nil or v.mask==Bq)then look=i break end
end
local c={forge.cell_of(o.oPosX),forge.cell_of(o.oPosY),forge.cell_of(o.oPosZ)}
for k=1,3 do lo[k]=math.min(lo[k],c[k])end
local a=AU.address(o)
mo[a]=true
table.insert(aus,{key=placed.key,look=look,c=c,addr=a,
turn=math.floor((tonumber(o.oFaceAngleYaw)or 0)/0x4000+0.5)%4})
end
end
local r=AU.here()
for _,w in ipairs(r.wires or{})do
if mo[w.s]and mo[w.d]then table.insert(zf,table.concat({"aw",w.s,w.d,w.c},"."))end
end
for _,au in ipairs(aus)do
local kind=r.kinds[au.addr]
if kind~=nil and(AU.setting_spec(kind)~=nil or AU.setting2_spec(kind)~=nil)then
table.insert(zg,table.concat({"as",au.addr,AU.clamp_setting(kind,r.set[au.addr]),
AU.clamp_setting(kind,(r.set2 or{})[au.addr],2)},"."))
end
end
end
if#found==0 and#mn==0 and#pipes==0 and#qP==0 and#aus==0 then
return nil,"None of your blocks is inside the box."
end
local parts={"v1"}
for _,c in ipairs(found)do
local fields={c[1],c[2],c[3]-lo[1],c[4]-lo[2],c[5]-lo[3],c[6],c[7]}
if c[8]~=nil then table.insert(fields,c[8])end
if c.tint~=nil then table.insert(fields,c.tint)end
table.insert(parts,table.concat(fields,"."))
end
for _,mv in ipairs(mn)do
local fields={"mv",mv.shape,mv.slug,mv.c[1]-lo[1],
mv.c[2]-lo[2],mv.c[3]-lo[3],mv.turn,mv.spec.mode,mv.spec.trigger,
mv.spec.phase,mv.pts}
if mv.spec.trigger=="wired"then table.insert(fields,mv.spec.link or 0)end
table.insert(parts,table.concat(fields,"."))
end
for _,lg in ipairs(qP)do
table.insert(parts,table.concat({"lg",lg.kind,lg.c[1]-lo[1],lg.c[2]-lo[2],
lg.c[3]-lo[3],lg.turn,lg.link},"."))
end
for _,code in ipairs(ze)do table.insert(parts,"lw."..code)end
for _,au in ipairs(aus)do
table.insert(parts,table.concat({"au",au.key,au.look,au.c[1]-lo[1],au.c[2]-lo[2],
au.c[3]-lo[3],au.turn,au.addr},"."))
end
for _,code in ipairs(zf)do table.insert(parts,code)end
for _,code in ipairs(zg)do table.insert(parts,code)end
for _,p in ipairs(pipes)do
table.insert(parts,table.concat({"pp",p.c[1]-lo[1],p.c[2]-lo[2],p.c[3]-lo[3],
p.turn,p.d.kind,p.id,p.d.area,p.d.tag,p.d.pair},"."))
end
return table.concat(parts,";"),#found+#mn+#pipes+#qP+#aus
end
function forge.prefab_capture()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local text,count=forge.prefab_draft()
if text==nil then return false,count end
local parts=math.ceil(#text/ev)
if parts>f7 then
return false,OF.lang.fill("Too big to keep: @ blocks",tostring(count))
end
for k=1,f7 do
local part=text:sub((k-1)*ev+1,k*ev)
if part~=""or(OF.util.stored(ib..k,"")or"")~=""then
OF.util.store_soon(ib..k,part)
end
end
OF.sounds.ui("select",OF.sounds.PICK)
return true,OF.lang.fill("Kept @ blocks - tools/prefabs.py import-save adds them",
tostring(count))
end
end
do
forge.path=nil
forge.PATH_SPEEDS={60,120,180,240,300,450,600,900,1200,1800,2400,
3000,3600,4200}
forge.PATH_WAITS={0,5,10,20,30,50,100,200,600}
local f8=1200
local function cu()
local p=forge.path
if p==nil then return nil end
local o=p.object
if o==nil or o.activeFlags==0 or not OF.util.alive(o)then
forge.path=nil
return nil
end
return p
end
function forge.path_object()
local p=cu()
return p~=nil and p.object or nil
end
function forge.path_spec()
local o=forge.path_object()
return o~=nil and OF.spawner.mover_read(o)or nil
end
function forge.path_cursor(m)
if m==nil then return nil end
if forge.build_live()then return forge.cell_cursor(m)end
return ax(m)
end
local function la(list,value,step)
local best=1
for i,v in ipairs(list)do
if math.abs(v-value)<math.abs(list[best]-value)then best=i end
end
return list[math.max(1,math.min(#list,best+step))]
end
local function edit(change,jN)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local p=cu()
if p==nil then return false,"No path in hand - put a mover down or aim at one."end
local spec=OF.spawner.mover_read(p.object)
if spec==nil or type(spec.points)~="table"or#spec.points==0 then return false,"That one has no path."end
p.sel=math.max(1,math.min(#spec.points,tonumber(p.sel)or 1))
local uU=p.sel
local ok,uV=change(spec,p)
if ok==false then
OF.sounds.ui("back",OF.sounds.BACK)
return false,uV
end
OF.spawner.mover_set_path(p.object,spec,jN~=nil and jN(uU)or nil)
p.sel=math.max(1,math.min(#OF.spawner.mover_read(p.object).points,p.sel))
OF.sounds.ui("move",OF.sounds.MOVE)
return true,uV
end
function forge.mover_place(kind)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local opened,n7=forge.ensure_open()
if not opened then return false,n7 end
local m=gMarioStates[0]
if m==nil then return false end
local key
if kind=="block"then
local jO=forge.build_place_key~=nil and forge.build_place_key()or nil
if jO==nil then return false,"Choose a block first."end
key="mv"..jO
else
key="mv"..tostring(kind)
end
if OF.spawner.mover_find(key)==nil then return false,"That cannot move in this copy of the mod."end
local x,y,z
if kind=="block"and forge.build_live()then x,y,z=forge.cell_cursor(m)
else x,y,z=ax(m)end
if x==nil then return false end
local yaw=tonumber(m.faceAngle.y)or 0
local fN=OF.spawner.quarter_yaw(yaw)
local dx=math.floor(sins(fN)*f8+0.5)
local dz=math.floor(coss(fN)*f8+0.5)
local spec={mode="pingpong",trigger="always",
points={{x=0,y=0,z=0},{x=dx,y=0,z=dz}}}
if(kind=="snake"or kind=="snakelong")and OF.util.asks(OF.spawner,"snake_default")then
spec=OF.spawner.snake_default(fN)
end
local o=OF.spawner.spawn_mover(key,x,y,z,
kind=="block"and forge.build_yaw()or fN,spec)
if o==nil then return false,"Nothing was placed."end
aa()
table.insert(forge.placed,{object=o,key=key,size=J,batch=aU()})
forge.publish_reach()
forge.path={object=o,sel=2}
OF.sounds.ui("select",OF.sounds.PICK)
return true,"B adds a point, L+Z / R+Z choose one, L+R+Z lets the path go."
end
function forge.path_aimed(m)
if m==nil then return nil end
local Br,E2,E3=ax(m)
if Br==nil then return nil end
local best,ex=nil,aC*aC
for _,o in ipairs(OF.spawner.movers_here())do
local d=(o.oPosX-Br)^2+(o.oPosY-E2)^2+(o.oPosZ-E3)^2
if d<ex and aH(o)then best,ex=o,d end
end
if OF.util.asks(OF.spawner,"line_things_here")then
for _,o in ipairs(OF.spawner.line_things_here())do
local d=(o.oPosX-Br)^2+(o.oPosY-E2)^2+(o.oPosZ-E3)^2
if d<ex and aH(o)then best,ex=o,d end
end
end
return best
end
function forge.path_begin(m)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local o=forge.path_aimed(m or gMarioStates[0])
if o==nil then return false,"No mover of yours near the cursor."end
if OF.spawner.mover_read(o)==nil and OF.util.asks(OF.spawner,"is_line_thing")and OF.spawner.is_line_thing(o)then
o.oHomeX,o.oHomeY,o.oHomeZ=o.oPosX,o.oPosY,o.oPosZ
OF.spawner.mover_set_path(o,OF.spawner.line_default(o))
end
forge.path={object=o,sel=1}
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
function forge.path_end()
if forge.path==nil then return false,"No path in hand."end
forge.path=nil
OF.sounds.ui("back",OF.sounds.BACK)
return true
end
function forge.path_add(m)
local x,y,z=forge.path_cursor(m or gMarioStates[0])
if x==nil then return false end
return edit(function(spec,p)
if#spec.points>=OF.spawner.MOVER_MAX_POINTS then
return false,OF.lang.fill("A path has @ points at most",tostring(OF.spawner.MOVER_MAX_POINTS))
end
local o=p.object
local from=spec.points[p.sel]or spec.points[#spec.points]
table.insert(spec.points,p.sel+1,{x=x-o.oHomeX,y=y-o.oHomeY,
z=z-o.oHomeZ,speed=from.speed,wait=from.wait})
p.sel=p.sel+1
end,function(E4)
return function(i)return i<=E4 and i or i+1 end
end)
end
function forge.path_move(m)
local x,y,z=forge.path_cursor(m or gMarioStates[0])
if x==nil then return false end
return edit(function(spec,p)
if p.sel==1 then return false,"The first point is where it stands - pick it up to move it."end
local o=p.object
local Bs=spec.points[p.sel]
Bs.x,Bs.y,Bs.z=x-o.oHomeX,y-o.oHomeY,z-o.oHomeZ
end)
end
function forge.path_delete()
return edit(function(spec,p)
if p.sel==1 then return false,"The first point is where it stands."end
if#spec.points<=2 then return false,"A path needs two points."end
table.remove(spec.points,p.sel)
p.sel=p.sel-1
end,function(zh)
return function(i)
if i==zh then return nil end
return i<zh and i or i-1
end
end)
end
function forge.path_select(step)
local p=cu()
if p==nil then return false,"No path in hand."end
local spec=OF.spawner.mover_read(p.object)
if spec==nil then return false end
p.sel=(p.sel-1+step)%#spec.points+1
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
function forge.path_speed_by(step)
return edit(function(spec,p)
local E5=spec.points[p.sel]
E5.speed=la(forge.PATH_SPEEDS,E5.speed,step)
end)
end
function forge.path_wait_by(step)
return edit(function(spec,p)
local E6=spec.points[p.sel]
E6.wait=la(forge.PATH_WAITS,E6.wait,step)
end)
end
function forge.path_mode_by(step)
return edit(function(spec)
local modes=OF.spawner.MOVER_MODES
local at=1
for i,w in ipairs(modes)do if w==spec.mode then at=i end end
spec.mode=modes[(at-1+step)%#modes+1]
end)
end
function forge.path_trigger_toggle()
return edit(function(spec)
spec.trigger=spec.trigger=="ridden"and"always"or"ridden"
end)
end
function forge.path_wired_toggle()
return edit(function(spec)
if spec.trigger=="wired"then
spec.trigger="always"
else
spec.trigger="wired"
spec.link=OF.logic~=nil and OF.logic.forgeLink or 1
end
end)
end
function forge.path_link_by(step)
return edit(function(spec)
if spec.trigger~="wired"then return false,"Tick \"Only when a wire starts it\" first."end
spec.link=((math.floor(spec.link or 1)-1+step)%31)+1
end)
end
function forge.path_legend()
local spec=forge.path_spec()
local E7=forge.path~=nil and forge.path.sel or 0
return OF.lang.fill("Move & paths  -  point @   B: add a point   R+B: take it out",
OF.lang.fill("@ of @",tostring(E7),tostring(spec~=nil and#spec.points or 0))),
OF.lang.t("L+Z / R+Z: choose   Y or L+R+Z: done   X: move it here   R+X: way round   "
.."L+R+X: only when ridden   R+right stick: speed, wait")
end
function forge.mover_row(row,object,x,y,z)
if object~=nil and forge.pipe_read~=nil then row.pipe=forge.pipe_read(object)end
if object~=nil then row.stretch=forge.stretch_of(object)end
if object~=nil and OF.logic~=nil and OF.logic.KEYS~=nil and OF.logic.KEYS[row.key]~=nil then
row.link=OF.logic.link(object)
end
if object~=nil then row.sling=forge.sling_of(object,row.key)end
if object~=nil and row.props==nil and OF.util.asks(OF.forgeprops,"row_text")then
row.props=OF.forgeprops.row_text(object)
end
if object~=nil and row.extra==nil then row.extra=forge.keep_extra_of(object,row.key)end
if object~=nil and row.grav==nil and forge.thingGrav[object]~=nil then
row.grav=forge.thingGrav[object]
row.roll=math.floor(tonumber(object.oFaceAngleRoll)or 0)%0x10000
elseif object~=nil and row.grav==nil and forge.thingPlanet[object]then
row.roll,row.planet=math.floor(tonumber(object.oFaceAngleRoll)or 0)%0x10000,true
end
if object~=nil and row.tint==nil then
for _,e in ipairs(forge.placed)do
if e.object==object then
row.tint=e.tint
break
end
end
end
if object~=nil and row.look==nil then
for _,e in ipairs(forge.placed)do
if e.object==object or(e.object~=nil and e.object.activeFlags~=0
and(tonumber(object.oSyncID)or 0)~=0 and e.object.oSyncID==object.oSyncID)then
row.look=e.look
break
end
end
end
if object~=nil and row.byte==nil and OF.util.asks(OF.spawner,"find")then
local entry=OF.spawner.find(row.key)
if entry~=nil and entry.variants~=nil then
row.byte=math.floor(tonumber(object.oBehParams2ndByte)or 0)%0x100
end
end
if object==nil or not OF.spawner.is_mover(row.key)then return row end
local E8,E9,Fb=object.oHomeX,object.oHomeY,object.oHomeZ
if row.dx~=nil then
row.dx,row.dy,row.dz=E8-x,E9-y,Fb-z
else
row.x,row.y,row.z=E8,E9,Fb
end
row.path=OF.spawner.mover_read(object)
return row
end
function forge.spawn_row(row,x,y,z,yaw,turn)
if row.pipe~=nil and forge.pipe_spawn~=nil then
return forge.pipe_spawn(row.key,x,y,z,yaw,row.pipe)
end
if row.path==nil then
local hv=OF.logic~=nil and OF.logic.forgeLink or nil
if row.link~=nil and hv~=nil then OF.logic.forgeLink=row.link end
if OF.logic~=nil then OF.logic.restoring=row.link end
local qQ=OF.forgeplay
if row.sling~=nil and qQ~=nil then
local Fc,Fd=sins(math.floor(turn or 0)),coss(math.floor(turn or 0))
local t=row.sling
qQ.nextSling={dx=t.dx*Fd+t.dz*Fc,dy=t.dy,dz=t.dz*Fd-t.dx*Fc,arc=t.arc}
end
local entry=row.byte~=nil and OF.spawner.find(row.key)or nil
local hw=nil
if entry~=nil and entry.variants~=nil then
hw=OF.spawner.variant_name(row.key)
OF.spawner.pick_variant(row.key,row.byte)
end
if OF.forgeprops~=nil then OF.forgeprops.next=row.props end
forge.nextExtra=row.extra
local o=OF.spawner.spawn_at(row.key,x,y,z,yaw,row.stretch)
forge.nextExtra=nil
if o~=nil and row.grav~=nil and row.grav~=0 then
forge.thingGrav[o]=row.grav
forge.thingGravKey[o]=row.key
o.oFaceAngleRoll=row.roll or 0
elseif o~=nil and row.planet then
forge.thingPlanet[o]=true
o.oFaceAngleRoll=row.roll or 0
end
if OF.forgeprops~=nil then OF.forgeprops.next=nil end
if hw~=nil then
for _,v in ipairs(entry.variants)do
if v.name==hw then OF.spawner.pick_variant(row.key,v.value)break end
end
end
if qQ~=nil then qQ.nextSling=nil end
if hv~=nil then OF.logic.forgeLink=hv end
if OF.logic~=nil then OF.logic.restoring=nil end
return o
end
local spec={mode=row.path.mode,trigger=row.path.trigger,
phase=row.path.phase,link=row.path.link,points={}}
local s,c=sins(math.floor(turn or 0)),coss(math.floor(turn or 0))
for _,p in ipairs(row.path.points)do
table.insert(spec.points,{x=p.x*c+p.z*s,y=p.y,z=p.z*c-p.x*s,
speed=p.speed,wait=p.wait})
end
return OF.spawner.spawn_mover(row.key,x,y,z,yaw,spec)
end
forge.PATH_MODE_NAMES={loop="Round and round",pingpong="There and back",
oneway="Up, then straight home"}
function forge.path_mode_name(spec)
return forge.PATH_MODE_NAMES[spec~=nil and spec.mode or""]or"?"
end
local dt={x=0,y=0}
function forge.path_input(m,input)
if cu()==nil or m==nil or input==nil then return false end
local l=OF.util.has_flag(input.down,L_TRIG)
local r=OF.util.has_flag(input.down,R_TRIG)
local Bt=X_BUTTON or 0x0040
if forge.x_pressed(m)and not(l and not r)then
if l and r then OF.util.report(forge.path_trigger_toggle())
elseif r then OF.util.report(forge.path_mode_by(1))
else OF.util.report(forge.path_move(m))end
OF.input.take(m,Bt)
return true
end
local fO,g_=0,0
if r and not l then
local Fe,Ff=m.controller.extStickX or 0,m.controller.extStickY or 0
if math.abs(Fe)>30 then fO=Fe>0 and 1 or-1 end
if math.abs(Ff)>30 then g_=Ff>0 and 1 or-1 end
end
local hx=false
if fO~=0 and fO~=dt.x then
OF.util.report(forge.path_speed_by(fO))
hx=true
elseif fO==0 and g_~=0 and g_~=dt.y then
OF.util.report(forge.path_wait_by(g_))
hx=true
end
dt.x,dt.y=fO,g_
if hx then return true end
if input.pressed(Z_TRIG)and l and r then
OF.util.report(forge.path_end())
OF.input.take(m,Z_TRIG)
return true
end
if input.pressed(Z_TRIG)and(l or r)then
OF.util.report(forge.path_select(r and 1 or-1))
OF.input.take(m,Z_TRIG)
return true
end
if input.pressed(B_BUTTON)and not l then
if r then OF.util.report(forge.path_delete())
else OF.util.report(forge.path_add(m))end
OF.input.take(m,B_BUTTON)
return true
end
return false
end
function forge.path_mouse(m,qR,lb)
if cu()==nil then return false end
local did=false
if qR~=0 then
OF.util.report(forge.path_select(qR>0 and-1 or 1))
did=true
end
if M_MOUSE_BUTTON~=nil and OF.util.has_flag(lb,M_MOUSE_BUTTON)then
OF.util.report(forge.path_move(m))
did=true
end
if R_MOUSE_BUTTON~=nil and OF.util.has_flag(lb,R_MOUSE_BUTTON)then
OF.util.report(forge.path_delete())
did=true
end
return did
end
function forge.path_points(o)
local spec=o~=nil and OF.spawner.mover_read(o)or nil
if spec==nil then return nil end
local out={}
for _,p in ipairs(spec.points)do
table.insert(out,{x=o.oHomeX+p.x,y=o.oHomeY+p.y,z=o.oHomeZ+p.z})
end
return out,spec.mode=="loop"
end
function forge.draw_paths()
if not forge.open then return 0 end
local held=forge.path_object()
local zi=forge.path~=nil and forge.path.sel or 0
local gold=OF.util.gold()
local drawn=0
for _,o in ipairs(OF.spawner.movers_here())do
local ie,closed=forge.path_points(o)
if ie~=nil then
local mine=o==held
local qS=mine and 235 or 90
for i=1,#ie-1 do
OF.util.world_line(ie[i],ie[i+1],mine and 3 or 2,gold.r,gold.g,gold.b,qS)
drawn=drawn+1
end
if closed then
OF.util.world_line(ie[#ie],ie[1],mine and 3 or 2,gold.r,gold.g,gold.b,qS)
drawn=drawn+1
end
if mine then
for i,p in ipairs(ie)do
OF.util.world_ring(p,i==zi and 90 or 40,16,i==zi and 4 or 2,
gold.r,gold.g,gold.b,235)
end
end
end
end
return drawn
end
function forge.mover_rows(panel,rows)
local spec=forge.path_spec()
table.insert(rows,panel.with_right(
panel.header_row(OF.lang.t("Moving platforms")),
tostring(#OF.spawner.movers_here())))
if spec==nil then
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Put down a rolling log on a path"),255,255,255,
function()OF.util.report(forge.mover_place("log"))end),
OF.lang.t("rolls along its path the way Lethal Lava Land's does")))
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Put down a wide rolling log on a path"),255,255,255,
function()OF.util.report(forge.mover_place("logwide"))end),
OF.lang.t("the long log, on a path of its own")))
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Put down a snake block on a path"),255,255,255,
function()OF.util.report(forge.mover_place("snake"))end),
OF.lang.t("five blocks that crawl round the path; ride it")))
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Put down a long snake block on a path"),255,255,255,
function()OF.util.report(forge.mover_place("snakelong"))end),
OF.lang.t("nine blocks, the same crawl")))
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Edit the path of the one you aim at"),255,255,255,
function()OF.util.report(forge.path_begin())end),
OF.lang.t("a moving platform of yours near the cursor")))
if type(panel.pop_gather)=="function"then
local folded=panel.pop_gather(rows,{
panel.text_is(OF.lang.t("Put down a rolling log on a path")),
panel.text_is(OF.lang.t("Put down a wide rolling log on a path")),
panel.text_is(OF.lang.t("Put down a snake block on a path")),
panel.text_is(OF.lang.t("Put down a long snake block on a path")),
},OF.lang.t("Put down on a path..."),OF.lang.t("rolling logs and snake blocks, each on a path of its own"))
for i=#rows,1,-1 do rows[i]=nil end
for i,r in ipairs(folded)do rows[i]=r end
end
return
end
local p=forge.path
local xM=spec.points[p.sel]or spec.points[1]
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Point"),255,255,255,
function()OF.util.report(forge.path_select(1))end),
OF.lang.fill("@ of @",tostring(p.sel),tostring(#spec.points))),
OF.lang.t("the next point a press; L+Z / R+Z in game")))
local d_=1
for i,v in ipairs(forge.PATH_SPEEDS)do
if math.abs(v-xM.speed)<math.abs(forge.PATH_SPEEDS[d_]-xM.speed)then d_=i end
end
local ey=#forge.PATH_SPEEDS
table.insert(rows,panel.with_help(panel.with_slider(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Speed to the next point"),255,255,255,
function()
OF.util.report(forge.path_speed_by(d_<ey and 1 or 1-ey))
end),
OF.lang.fill("@ a second",tostring(xM.speed))),
d_-1,ey-1,
function(wanted)OF.util.report(forge.path_speed_by(wanted+1-d_))end),
OF.lang.t("how fast it rides there; Mario at a run is 960")))
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Wait at this point"),255,255,255,
function()OF.util.report(forge.path_wait_by(1))end),
OF.lang.fill("@ s",string.format("%.1f",xM.wait/10))),
OF.lang.t("how long it stands here before it goes on")))
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Way round"),255,255,255,
function()OF.util.report(forge.path_mode_by(1))end),
OF.lang.t(forge.path_mode_name(spec))),
OF.lang.t("loop, there and back, or up and straight home")))
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
panel.tick(spec.trigger=="ridden",OF.lang.t("Only when somebody stands on it")),
255,255,255,function()OF.util.report(forge.path_trigger_toggle())end),
OF.lang.t("rests at its first point, goes round while ridden")))
table.insert(rows,panel.with_help(panel.with_right(panel.gated_row("spawn_object",
panel.tick(spec.trigger=="wired",OF.lang.t("Only when a wire starts it")),
255,255,255,function()OF.util.report(forge.path_wired_toggle())end),
spec.trigger=="wired"and tostring(spec.link or 1)or""),
OF.lang.t("a door: a Sender on its channel starts it once round")))
if spec.trigger=="wired"then
table.insert(rows,panel.with_help(panel.with_right(panel.gated_row("spawn_object",
"  "..OF.lang.t("Its channel"),255,255,255,
function()OF.util.report(forge.path_link_by(1))end),
tostring(spec.link or 1)),
OF.lang.t("1 to 31: a Sender on this channel starts it")))
end
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Add a point at the cursor"),255,255,255,
function()OF.util.report(forge.path_add())end),
OF.lang.t("after this one; B does the same in game")))
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Move this point to the cursor"),255,255,255,
function()OF.util.report(forge.path_move())end),
OF.lang.t("the middle mouse button does the same")))
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Take this point out"),255,200,140,
function()OF.util.report(forge.path_delete())end),
OF.lang.t("R+B does the same in game")))
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Done with this path"),255,255,255,
function()OF.util.report(forge.path_end())end),
OF.lang.t("lets the path go; L+R+Z does the same in game")))
end
end
do
forge.PIPE_MAGIC=0x5750
forge.PIPE_NONE,forge.PIPE_LEVEL,forge.PIPE_PAIR=0,1,2
forge.PACKET_PIPE="pipeto"
forge.PIPE_DELAY=20
forge.PIPE_GIVE_UP=90
local PF=0x51
forge.PIPE_FIELDS=PF
local jP,lc,jQ,ld,c3,le=0,1,2,3,4,5
forge.pipeNext={kind=0,level=0,area=0,pair=0}
forge.pipePick=nil
forge.pipeTravel=nil
forge.pipeArmed=true
local function c4(o,i)
if o==nil or type(obj_get_field_s32)~="function"then return 0 end
return math.floor(tonumber(obj_get_field_s32(o,PF+i))or 0)
end
local function hy(o,i,v)
if o==nil or type(obj_set_field_s32)~="function"then return end
obj_set_field_s32(o,PF+i,math.floor(tonumber(v)or 0))
end
function forge.pipe_is(o)
return o~=nil and o.activeFlags~=0 and c4(o,jP)==forge.PIPE_MAGIC
end
function forge.pipe_read(o)
if not forge.pipe_is(o)then return nil end
return{kind=c4(o,lc),level=c4(o,jQ),area=c4(o,ld),
tag=c4(o,c3),pair=c4(o,le)}
end
local function clean(hz)
hz=hz or{}
local kind=math.floor(tonumber(hz.kind)or 0)
if kind~=forge.PIPE_LEVEL and kind~=forge.PIPE_PAIR then
return{kind=forge.PIPE_NONE,level=0,area=0,pair=0}
end
return{kind=kind,level=math.floor(tonumber(hz.level)or 0),
area=math.max(1,math.floor(tonumber(hz.area)or 1)),
pair=math.floor(tonumber(hz.pair)or 0)}
end
function forge.pipe_write(o,gu)
if o==nil then return nil end
gu=clean(gu)
hy(o,lc,gu.kind)
hy(o,jQ,gu.level)
hy(o,ld,gu.area)
hy(o,le,gu.pair)
return gu
end
function forge.pipes_here()
local out={}
if id_bhvWarpPipe==nil or OF.util.binding("obj_get_first_with_behavior_id")==nil then
return out
end
for _,bhv in ipairs({id_bhvWarpPipe})do
local o=obj_get_first_with_behavior_id(bhv)
local guard=0
while o~=nil and guard<ay do
if forge.pipe_is(o)then table.insert(out,o)end
o=obj_get_next_with_same_behavior_id(o)
guard=guard+1
end
end
return out
end
function forge.pipe_by_tag(tag)
if tag==nil or tag==0 then return nil end
for _,o in ipairs(forge.pipes_here())do
if c4(o,c3)==tag then return o end
end
return nil
end
local function b2(id)
id=tonumber(id)
if id==nil then return nil end
for _,o in ipairs(forge.pipes_here())do
if o.oSyncID==id then return o end
end
return nil
end
forge.pipe_by_sync_id=b2
local function lf()
local used={}
for _,o in ipairs(forge.pipes_here())do used[c4(o,c3)]=true end
local tag=math.random(1,0x7FFF)
local guard=0
while used[tag]and guard<64 do
tag=tag%0x7FFF+1
guard=guard+1
end
return tag
end
forge.pipe_new_tag=lf
function forge.pipe_setup(o)
hy(o,jP,forge.PIPE_MAGIC)
local tag=tonumber(forge.pipeTagNext)
if tag==nil or tag<=0 then tag=lf()end
hy(o,c3,tag)
forge.pipe_write(o,forge.pipeDestNext or forge.pipeNext)
end
function forge.pipe_spawn(key,x,y,z,yaw,pipe)
local tag=pipe~=nil and tonumber(pipe.tag)or nil
if tag~=nil and forge.pipe_by_tag(tag)~=nil then tag=nil end
forge.pipeDestNext=pipe~=nil and clean(pipe)or nil
forge.pipeTagNext=tag
local ok,o=pcall(OF.spawner.spawn_at,key,x,y,z,yaw)
forge.pipeDestNext,forge.pipeTagNext=nil,nil
if not ok then error(o)end
return o
end
local function cI(level,area)
for _,entry in ipairs(OF.LEVELS or{})do
if entry.level==level and(entry.area or 1)==(area or 1)then return entry end
end
if OF.util.asks(OF.util,"venue_destinations")then
for _,entry in ipairs(OF.util.venue_destinations())do
if entry.level==level and(entry.area or 1)==(area or 1)then return entry end
end
end
if OF.util.asks(OF.util,"custom_levels")then
for _,entry in ipairs(OF.util.custom_levels())do
if entry.level==level then return entry end
end
end
return nil
end
forge.pipe_dest_entry=cI
function forge.pipe_dest_name(ez)
ez=clean(ez)
if ez.kind==forge.PIPE_LEVEL then
local entry=cI(ez.level,ez.area)
if entry~=nil then return entry.name end
return OF.lang.fill("level @",tostring(ez.level))
end
if ez.kind==forge.PIPE_PAIR then
if forge.pipe_by_tag(ez.pair)==nil then return OF.lang.t("a pipe that is gone")end
return OF.lang.fill("pipe @",tostring(ez.pair))
end
return OF.lang.t("nowhere")
end
function forge.pipe_set(pipe,hA)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if not forge.pipe_is(pipe)then return false,"That is not a Forge pipe."end
if not aH(pipe)then return false,"That pipe is somebody else's."end
hA=forge.pipe_write(pipe,hA)
if pipe.oSyncID~=nil and pipe.oSyncID~=0 then
local q,g=forge.edit_stamp("pipe",pipe.oSyncID)
OF.util.send_all({ofp=forge.PACKET_PIPE,id=pipe.oSyncID,k=hA.kind,
l=hA.level,a=hA.area,p=hA.pair,q=q,g=g})
end
return true
end
local a1={}
forge.PIPE_PENDING_MOST=32
function forge.pipe_pending()return#a1 end
local function c5(data)
local id=tonumber(data.id)
if id==nil or id~=math.floor(id)or id<=0 then return true end
if not forge.edit_newer("pipe",id,data.q,data.g)then return true end
local o=b2(data.id)
if o==nil then return false end
forge.edit_note("pipe",id,data.q,data.g)
forge.pipe_write(o,{kind=data.k,level=data.l,area=data.a,pair=data.p})
return true
end
forge.pipe_receive=c5
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)
if type(data)~="table"or data.ofp~=forge.PACKET_PIPE then return end
if not c5(data)then
if#a1>=forge.PIPE_PENDING_MOST then table.remove(a1,1)end
table.insert(a1,{data=data,left=150})
end
end,{group="FREE",lend="of_forge.lua"})
function forge.pipe_aimed(m)
m=m or gMarioStates[0]
if m==nil then return nil end
if forge.held~=nil and forge.pipe_is(forge.held)then return forge.held end
local JM,JN,JO=ax(m)
local best,qT=nil,aC
for _,entry in ipairs(forge.placed)do
local o=entry.object
if forge.pipe_is(o)then
for _,at in ipairs({{JM,JN,JO},{m.pos.x,m.pos.y,m.pos.z}})do
if at[1]~=nil then
local dx,dy,dz=o.oPosX-at[1],o.oPosY-at[2],o.oPosZ-at[3]
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d<qT then best,qT=o,d end
end
end
end
end
return best
end
function forge.pipe_pick_begin(o)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if o~=nil then
if not forge.pipe_is(o)or not aH(o)then return false,"That pipe is somebody else's."end
forge.pipePick={id=o.oSyncID}
else
forge.pipePick={next=true}
end
OF.panel.levelMode="pipe"
if OF.util.asks(OF.panel,"travel_from_here")then OF.panel.travel_from_here()end
return true
end
function forge.juke_pick_begin()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if not OF.util.asks(OF.music,"pick_begin")or OF.forgeplay==nil then return false end
OF.music.pick_begin(function(code)
OF.forgeplay.jukeNext=code
OF.sounds.ui("select",OF.sounds.PICK)
return true,OF.lang.fill("The next jukebox plays @",forge.juke_next_name())
end,"Pick the track the next jukebox plays")
if OF.util.asks(OF.panel,"travel_from_here")then OF.panel.travel_from_here()end
return true
end
function forge.wpn_pick_begin()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if not OF.util.asks(OF.cheats,"weapon_pick_begin")or not OF.util.asks(OF.spawner,"pick_variant")then return false end
OF.cheats.weapon_pick_begin(function(Bu)
for _,uW in ipairs(OF.spawner.WEAPON_GUNS or{})do
if uW.stop==Bu then
local entry=OF.spawner.find("wpnpickup")
for _,variant in ipairs(entry~=nil and entry.variants or{})do
if variant.name==uW.name then OF.spawner.pick_variant("wpnpickup",variant.value)end
end
OF.sounds.ui("select",OF.sounds.PICK)
return true,OF.lang.fill("The next weapon pickup is @",uW.name)
end
end
return false,"That weapon cannot be put down here."
end,"Pick the weapon the next pickup holds")
if OF.util.asks(OF.panel,"travel_from_here")then OF.panel.travel_from_here()end
return true
end
function forge.juke_next_name()
local uX,M=OF.forgeplay,OF.music
if uX==nil or M==nil or type(M.juke_name)~="function"then return""end
return M.juke_name(uX.jukeNext or uX.juke_default())
end
function forge.pipe_pick_cancel()
forge.pipePick=nil
return true
end
local function dM()
local pick=forge.pipePick
if pick==nil or pick.next then return nil,pick~=nil end
local o=b2(pick.id)
return o,o~=nil
end
local function eA(mp)
local o,live=dM()
if not live then
forge.pipePick=nil
return false,"That pipe is gone."
end
if o==nil then
forge.pipeNext=clean(mp)
forge.pipePick=nil
OF.sounds.ui("select",OF.sounds.PICK)
return true,OF.lang.fill("The next pipe leads to @",forge.pipe_dest_name(mp))
end
local ok,why=forge.pipe_set(o,mp)
forge.pipePick=nil
if not ok then return false,why end
OF.sounds.ui("select",OF.sounds.PICK)
return true,OF.lang.fill("This pipe leads to @",forge.pipe_dest_name(mp))
end
function forge.pipe_choose(entry)
if type(entry)~="table"or entry.point~=nil or type(entry.level)~="number"then
return false,"A pipe leads to a level."
end
return eA({kind=forge.PIPE_LEVEL,level=entry.level,area=entry.area or 1})
end
function forge.pipe_choose_pipe(cO)
local o,live=dM()
if not live then forge.pipePick=nil;return false,"That pipe is gone."end
if o==nil then
return false,"Put the pipe down first, then pick its partner from it."
end
if cO==nil or cO==o or not forge.pipe_is(cO)then
return false,"Pick another pipe."
end
if not aH(cO)then return false,"That pipe is somebody else's."end
local ok,why=forge.pipe_set(cO,{kind=forge.PIPE_PAIR,pair=c4(o,c3)})
if not ok then return false,why end
return eA({kind=forge.PIPE_PAIR,pair=c4(cO,c3)})
end
function forge.pipe_choose_none()
return eA({kind=forge.PIPE_NONE})
end
function forge.pipe_back()
if OF.util.asks(OF.panel,"travel_return")then return OF.panel.travel_return("forge")end
return"forge"
end
function forge.pipe_group_rows(panel,rows)
local target=dM()
table.insert(rows,panel.label_row(OF.lang.t("Pipes in this level")))
local any=false
for i=1,#forge.placed do
local other=forge.placed[i].object
if forge.pipe_is(other)and other~=target then
any=true
local tag=c4(other,c3)
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.fill("Pipe @",tostring(tag)),
255,255,255,function()
if OF.util.report(forge.pipe_choose_pipe(other))then
panel.go(forge.pipe_back())
end
end),
forge.pipe_dest_name(forge.pipe_read(other))),
OF.lang.t("a pair: each of the two leads to the other")))
end
end
if not any then
table.insert(rows,panel.label_row(OF.lang.t("No other pipe of yours here")))
end
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Nowhere - just a pipe"),255,255,255,function()
if OF.util.report(forge.pipe_choose_none())then panel.go(forge.pipe_back())end
end),OF.lang.t("the pipe stands there and takes nobody anywhere")))
end
function forge.pipe_rows(panel,rows)
local o=forge.pipe_aimed()
if o~=nil then
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Where this pipe leads..."),
255,255,255,function()
if OF.util.report(forge.pipe_pick_begin(o))then panel.go("groups")end
end),
forge.pipe_dest_name(forge.pipe_read(o))),
OF.lang.t("the pipe of yours you aim at; pick a level or another pipe")))
end
end
function forge.pipe_may_enter()
if OF.groups.plays(0)then
local zj=OF.util.asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
if zj==nil or zj.forgePipes~=true then
return false,"No pipes during the round."
end
end
return true
end
function forge.pipe_touches(m,o)
local hB=m~=nil and m.marioObj or nil
if hB==nil or o==nil then return false end
local Fg=math.max(tonumber(hB.hitboxRadius)or 37,tonumber(hB.hurtboxRadius)or 0)
local Bv=math.max(tonumber(hB.hitboxHeight)or 160,tonumber(hB.hurtboxHeight)or 0)
local xN=math.max(tonumber(o.hitboxRadius)or 50,tonumber(o.hurtboxRadius)or 0)
local uY=math.max(tonumber(o.hitboxHeight)or 50,tonumber(o.hurtboxHeight)or 0)
if xN<=0 then xN=50 end
if uY<=0 then uY=50 end
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
if dx*dx+dz*dz>(Fg+xN)*(Fg+xN)then return false end
local zk=m.pos.y-(tonumber(hB.hitboxDownOffset)or 0)
local zl=o.oPosY-(tonumber(o.hitboxDownOffset)or 0)
if(zl+uY-zk)>Bv+uY or(zk+Bv-zl)>Bv+uY then return false end
return true
end
local function hC(into)
if type(play_transition)~="function"then return end
if into then
play_transition(WARP_TRANSITION_FADE_INTO_STAR,0x14,0,0,0)
else
play_transition(WARP_TRANSITION_FADE_FROM_STAR,0x14,0,0,0)
end
end
local function ih(m,why)
forge.pipeTravel=nil
hC(false)
if m~=nil and m.action==ACT_DISAPPEARED then set_mario_action(m,ACT_IDLE,0)end
if why~=nil then OF.util.report(false,why)end
end
local d0="This pipe leads nowhere anymore"
function forge.pipe_resolve(hD)
if hD==nil then return false,d0 end
if hD.kind==forge.PIPE_PAIR then
if forge.pipe_by_tag(hD.pair)==nil then return false,d0 end
return true
end
if hD.kind==forge.PIPE_LEVEL then
local level=tonumber(hD.level)
if level==nil or level<=0 or cI(level,hD.area)==nil then
return false,d0
end
return true
end
return false,d0
end
local function mq(m,at,why)
forge.pipeTravel=nil
if m==nil then return end
if at~=nil then
m.pos.x,m.pos.y,m.pos.z=at.x,at.y,at.z
m.faceAngle.y=at.yaw or m.faceAngle.y
end
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
set_mario_action(m,ACT_EMERGE_FROM_PIPE,0)
if why~=nil then OF.util.report(false,OF.lang.t(why))end
end
local function jR(o)
return{x=o.oPosX,y=o.oPosY,z=o.oPosZ,yaw=tonumber(o.oFaceAngleYaw)}
end
function forge.pipe_enter(m,o)
local ms=forge.pipe_read(o)
if ms==nil or ms.kind==forge.PIPE_NONE then return false end
forge.pipeArmed=false
local ok,why=forge.pipe_may_enter()
if not ok then
OF.notify.show(why,"warn",3)
return false
end
local found,nowhere=forge.pipe_resolve(ms)
if not found then
mq(m,jR(o),nowhere)
return false
end
local pM=m.marioObj
local at=pM~=nil and pM.header~=nil and pM.header.gfx.cameraToObject or nil
play_sound(SOUND_MENU_ENTER_PIPE,at)
set_mario_action(m,ACT_DISAPPEARED,0)
hC(true)
forge.pipeTravel={left=forge.PIPE_DELAY,dest=ms,mouth=jR(o),
level=gNetworkPlayers[0]~=nil and gNetworkPlayers[0].currLevelNum or nil,
area=gNetworkPlayers[0]~=nil and gNetworkPlayers[0].currAreaIndex or nil}
return true
end
function forge.pipe_arrive(m)
local t=forge.pipeTravel
if t==nil then return end
local gv=t.dest
local found,nowhere=forge.pipe_resolve(gv)
if not found then
hC(false)
return mq(m,t.mouth,nowhere)
end
if gv.kind==forge.PIPE_PAIR then
local other=forge.pipe_by_tag(gv.pair)
forge.pipeTravel=nil
m.pos.x,m.pos.y,m.pos.z=other.oPosX,other.oPosY,other.oPosZ
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.y=tonumber(other.oFaceAngleYaw)or m.faceAngle.y
set_mario_action(m,ACT_EMERGE_FROM_PIPE,0)
hC(false)
return
end
local ok,why=forge.pipe_may_enter()
if not ok then return ih(m,why)end
local entry=cI(gv.level,gv.area)
local Fh=OF.util.destination_act(entry)
if not OF.net.warp_local(gv.level,gv.area,Fh)then
hC(false)
return mq(m,t.mouth,d0)
end
t.left=nil
t.waited=0
end
function forge.pipe_update(m)
if m==nil or m.playerIndex~=0 then return end
local t=forge.pipeTravel
if t~=nil then
if t.left~=nil then
if m.action~=ACT_DISAPPEARED then
forge.pipeTravel=nil
hC(false)
return
end
t.left=t.left-1
if t.left<=0 then forge.pipe_arrive(m)end
else
local Bw=gNetworkPlayers[0]
if Bw~=nil and(Bw.currLevelNum~=t.level or Bw.currAreaIndex~=t.area)then
forge.pipeTravel=nil
return
end
t.waited=t.waited+1
if t.waited>forge.PIPE_GIVE_UP then ih(m,nil)end
end
return
end
if m.action==ACT_EMERGE_FROM_PIPE or m.action==ACT_DISAPPEARED then return end
local eB=nil
if id_bhvWarpPipe~=nil and OF.util.binding("obj_get_first_with_behavior_id")~=nil then
local o=obj_get_first_with_behavior_id(id_bhvWarpPipe)
local guard=0
while o~=nil and guard<ay do
if forge.pipe_is(o)and forge.pipe_touches(m,o)then eB=o;break end
o=obj_get_next_with_same_behavior_id(o)
guard=guard+1
end
end
if eB==nil then
forge.pipeArmed=true
return
end
if forge.pipeArmed and(m.health or 0x880)>0xFF then
local T=OF.forgetravel
if T~=nil and type(T.pipe_sink)=="function"and T.pipe_sink(m,eB)then
forge.pipeArmed=false
return
end
forge.pipe_enter(m,eB)
end
end
hook_event(HOOK_UPDATE,function()
if forge.pipe_pending()>0 then
local keep={}
for _,wait in ipairs(a1)do
wait.left=wait.left-1
if not c5(wait.data)and wait.left>0 then table.insert(keep,wait)end
end
a1=keep
end
local m=gMarioStates[0]
if m~=nil then forge.pipe_update(m)end
end,{group="FREE",lend="of_forge.lua"})
hook_event(HOOK_ALLOW_INTERACT,function(m,o,jS)
if jS==INTERACT_WARP and forge.pipe_is(o)then return false end
end,{group="FREE",lend="of_forge.lua"})
hook_event(HOOK_ON_LEVEL_INIT,function()
forge.pipeTravel=nil
forge.pipeArmed=false
a1={}
if forge.pipePick~=nil and not forge.pipePick.next then forge.pipePick=nil end
if forge.levelIdOf~=nil then
for k in pairs(forge.levelIdOf)do forge.levelIdOf[k]=nil end
end
end,{group="FREE",lend="of_forge.lua"})
end
do
forge.KEEP_SETTING="forge_keep"
forge.KEEP_PART=1000
forge.KEEP_PARTS=12
forge.KEEP_LEVELS=40
forge.KEEP_PER_FRAME=4
forge.KEEP_ALONE_PER_FRAME=64
local ii=60
local fd=300
local dN=30
local ak=12
local fe="fkindex"
forge.KEEP_ON_KEY="ofFkOn"
forge.PACKET_KEEP_REPORT="fkrep"
forge.PACKET_KEEP_CLEAR="fkclr"
forge.PACKET_KEEP_ALL="fkall"
forge.KEEP_REPORT_PART=240
forge.PACKET_KEEP_ROWS="fkrows"
forge.PACKET_KEEP_ASK="fkask"
forge.PACKET_KEEP_ACK="fkack"
forge.PACKET_KEEP_YOURS="fkyours"
local kC=3
local keep={key=nil,text=nil,pending=nil,changedAt=0,restored=nil,
arrivedAt=0,queue=nil,frame=0,skipped=0,putBack=0,carry={},
reported={},parts={},given={},handed={},out={},recent={},
seq=0}
forge.keepState=keep
local N={key=nil,sent=nil,pending=nil,changedAt=0,out=nil,
seq=0,hostHere=false,asked=false,rows=nil,restore=nil,
queue=nil,askedFor=nil,arrivedAt=0,putBack=0}
forge.keepGuest=N
function forge.keep_synced_here()
local xO=gNetworkPlayers[0]
return xO~=nil and xO.currAreaSyncValid~=false and keep.validLevel~=nil
and keep.validLevel==xO.currLevelNum and keep.validArea==xO.currAreaIndex
end
hook_event(HOOK_ON_SYNC_VALID,function()
local Bx=gNetworkPlayers[0]
if Bx==nil then return end
keep.validLevel,keep.validArea=Bx.currLevelNum,Bx.currAreaIndex
end,{group="FREE",lend="of_forge.lua"})
function forge.keep_others_here()
return forge.area_count()>0
end
forge.KEEP_PACKETS=24
function forge.keep_pace_for(jT,frame)
if jT==nil or jT<=0 then return forge.KEEP_ALONE_PER_FRAME end
local uZ=2*jT
local each=math.floor(forge.KEEP_PACKETS/uZ)
if each>=1 then return math.min(forge.KEEP_PER_FRAME,each)end
local every=math.ceil(uZ/forge.KEEP_PACKETS)
return((frame or 0)%every==0)and 1 or 0
end
local function du()
return forge.keep_pace_for(forge.area_count(),get_global_timer~=nil and get_global_timer()or 0)
end
forge.keep_pace=du
forge.BUILDER_MAX=48
local function cB(id,u_)
id=tostring(id or"")
if u_ then
id=id:gsub("[^%w]","")
if#id>24 then id=id:sub(1,24)end
else
id=id:gsub("[^%w]",function(c)return string.format("_%02X",c:byte())end)
if#id>forge.BUILDER_MAX then id=id:sub(1,forge.BUILDER_MAX)end
end
if id==""then id="host"end
return id
end
function forge.builder_of(mt)
local id=OF.util.asks(OF.util,"player_id")and OF.util.player_id(mt or 0)or nil
return cB(id,false)
end
function forge.builder_renames()
local out,u0=nil,{}
if not OF.util.asks(OF.util,"player_id")then return nil end
for Fi=0,MAX_PLAYERS-1 do
local Fj=gNetworkPlayers[Fi]
if Fj~=nil and Fj.connected then u0[forge.builder_of(Fi)]=true end
end
for Fk=0,MAX_PLAYERS-1 do
local Fl=gNetworkPlayers[Fk]
if Fl~=nil and Fl.connected then
local id=OF.util.player_id(Fk)
local old,new=cB(id,true),cB(id,false)
if old~=new and not u0[old]then
out=out or{}
out[old]=new
end
end
end
return out
end
function forge.keep_on()
if not OF.util.is_host()then
local Fm=OF.util.local_from_global(0)
local row=Fm~=nil and gPlayerSyncTable[Fm]or nil
return row~=nil and row[forge.KEEP_ON_KEY]=="1"
end
return OF.util.stored(forge.KEEP_SETTING,"1")~="0"
end
function forge.keep_toggle()
if not OF.util.is_host()then return false,"Only the host can switch kept builds."end
local on=not forge.keep_on()
OF.util.store(forge.KEEP_SETTING,on and"1"or"0")
OF.util.publish_row(0,forge.KEEP_ON_KEY,on and"1"or"0")
return true,on and"Builds are kept per level."or"Builds are no longer kept."
end
forge.levelIdOf={}
local function eC(level)
if type(level)~="number"then return nil end
local u1=forge.levelIdOf
local g0=u1[level]
if g0~=nil then return g0 end
g0=forge.level_id_walk(level)
u1[level]=g0
return g0
end
function forge.level_id_walk(level)
for _,e in ipairs(OF.LEVELS or{})do
if e.level==level then
if OF.util.asks(OF.romhack,"vanilla")and not OF.romhack.vanilla(level)then
return string.format("h%02.0f",level)..(OF.romhack.slug()or"hack")
end
return tostring(level)
end
end
if OF.util.asks(OF.util,"custom_levels")then
for _,e in ipairs(OF.util.custom_levels())do
if e.level==level and type(e.name)=="string"then
local name=e.name:gsub("[^%w]","")
if name~=""then return"c"..name end
end
end
end
return tostring(level)
end
forge.keep_level_id=eC
local function dO(id)
if type(id)~="string"then return nil end
if id:sub(1,1)=="h"then
local level=tonumber(id:sub(2,3))
if level~=nil and eC(level)==id then return level end
return nil
end
if id:sub(1,1)~="c"then return tonumber(id)end
if OF.util.asks(OF.util,"custom_levels")then
for _,e in ipairs(OF.util.custom_levels())do
if type(e.name)=="string"and"c"..e.name:gsub("[^%w]","")==id then
return e.level
end
end
end
return nil
end
forge.keep_level_of_id=dO
function forge.keep_key_for(level,area)
local id=eC(level)
if id==nil then return nil end
return id.."a"..tostring(math.floor(tonumber(area)or 1))
end
function forge.keep_here()
local By=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if By==nil then return nil end
return forge.keep_key_for(By.currLevelNum,By.currAreaIndex)
end
local bj={list=nil,n=-1,build=-1,at={}}
local function ff(key)
local u2=OF.spawner
local list,build=u2.LIST,u2.BUILD_LIST
local n,Fn=type(list)=="table"and#list or-1,type(build)=="table"and#build or-1
if bj.list~=list or bj.n~=n or bj.build~=Fn then
bj.list,bj.n,bj.build,bj.at=list,n,Fn,{}
end
local held=bj.at[key]
if held==nil then
held=u2.find(key)~=nil
and not(OF.util.asks(u2,"is_mover")and u2.is_mover(key))
bj.at[key]=held
end
return held
end
forge.keep_keepable=ff
local floor=math.floor
local mu={}
function forge.keep_extra_of(o,key)
local row=key~=nil and OF.spawner.find(key)or nil
if row==nil or type(row.keep_text)~="function"or o==nil then return nil end
local ok,t=pcall(row.keep_text,o)
if ok and type(t)=="string"and t~=""and t:match("^[%w:]+$")then return t end
return nil
end
local function cr(entry,me)
local o=entry.object
if o==nil or o.activeFlags==0 or entry.foreign or entry.shipped~=nil or entry.key==nil
or not ff(entry.key)then
return nil
end
local Bz=OF.spawner
local qU=Bz~=nil and Bz.sleeping~=nil and Bz.sleeping(o)or nil
if qU~=nil and entry.keepSleep==qU and entry.keepObj==o and entry.keepMe==me
and entry.keepSize==entry.size and entry.keepBuilder==entry.builder
and entry.keepKey==entry.key and entry.keepLook==entry.look and entry.keepTint==entry.tint then
return entry.keepText
end
forge.keepRows=(forge.keepRows or 0)+1
local fields=mu
for i=#fields,1,-1 do fields[i]=nil end
fields[1],fields[2],fields[3]=entry.key,floor((tonumber(o.oPosX)or 0)+0.5),
floor((tonumber(o.oPosY)or 0)+0.5)
fields[4]=floor((tonumber(o.oPosZ)or 0)+0.5)
fields[5]=floor((tonumber(o.oFaceAngleYaw)or 0)+0.5)%0x10000
fields[6]=floor((tonumber(o.oFaceAnglePitch)or 0)+0.5)%0x10000
fields[7],fields[8]=entry.size or J,floor((tonumber(o.oBehParams2ndByte)or 0)+0.5)%0x100
local pipe=forge.pipe_read~=nil and forge.pipe_read(o)or nil
if pipe~=nil then
local id=pipe.kind==forge.PIPE_LEVEL and eC(pipe.level)or"-"
for _,v in ipairs({pipe.kind,id,pipe.area,pipe.tag,pipe.pair})do
table.insert(fields,v)
end
end
local size=forge.stretch_of(o)
if size~=nil then table.insert(fields,"#"..size.w.."x"..size.h.."x"..size.d)end
if OF.logic~=nil and OF.logic.KEYS[entry.key]~=nil then
table.insert(fields,"%"..OF.logic.link(o))
end
local sling=forge.sling_of(o,entry.key)
if sling~=nil then
table.insert(fields,"^"..sling.dx..":"..sling.dy..":"..sling.dz..":"..sling.arc)
end
if entry.look~=nil then table.insert(fields,"&"..tostring(entry.look))end
if type(entry.tint)=="number"then table.insert(fields,string.format("$%06X",entry.tint%0x1000000))end
local pN=forge.thingGrav[o]
if pN~=nil and pN~=0 then
table.insert(fields,"="..pN..":"..(floor((tonumber(o.oFaceAngleRoll)or 0)+0.5)%0x10000))
elseif forge.thingPlanet[o]then
table.insert(fields,"=0:"..(floor((tonumber(o.oFaceAngleRoll)or 0)+0.5)%0x10000))
end
local qV=OF.util.asks(OF.forgeprops,"keep_field")and OF.forgeprops.keep_field(o,entry.key)or nil
if qV~=nil then table.insert(fields,qV)end
local qW=forge.keep_extra_of(o,entry.key)
if qW~=nil then table.insert(fields,"*"..qW)end
table.insert(fields,"@"..(entry.builder or me))
local text=table.concat(fields,",")
if qU~=nil then
entry.keepSleep,entry.keepObj,entry.keepMe=qU,o,me
entry.keepSize,entry.keepBuilder,entry.keepText=entry.size,entry.builder,text
entry.keepKey,entry.keepLook,entry.keepTint=entry.key,entry.look,entry.tint
else
entry.keepSleep,entry.keepText=nil,nil
end
return text
end
function forge.keep_capture()
local out,count={},0
local me=forge.builder_of(0)
for _,entry in ipairs(forge.placed)do
local text=cr(entry,me)
if text~=nil then
table.insert(out,text)
count=count+1
end
end
if forge.auto_texts~=nil then count=count+forge.auto_texts(out)end
if OF.util.is_host()then
for _,row in ipairs(keep.carry or{})do
if row.builder==nil or keep.reported[row.builder]==nil then
table.insert(out,row.text)
count=count+1
end
end
local names={}
for b in pairs(keep.reported)do table.insert(names,b)end
table.sort(names)
for _,b in ipairs(names)do
for _,text in ipairs(keep.reported[b])do
table.insert(out,text)
count=count+1
end
end
end
return table.concat(out,";"),count
end
local function jU(text,builder)
local fields={}
for word in tostring(text):gmatch("[^,]+")do
if word:sub(1,1)~="@"then table.insert(fields,word)end
end
table.insert(fields,"@"..builder)
return table.concat(fields,",")
end
forge.keep_tagged=jU
function forge.keep_whole(v,fallback)
v=tonumber(v)
if v==nil or v~=v or v<=-1e7 or v>=1e7 then return fallback end
return math.tointeger(math.floor(v))or fallback
end
forge.KEEP_RETIRED={racestart=true,racegate=true,racefinish=true,racebox=true,
raceboost=true,racecoin=true,racerespawn=true,raceout=true}
function forge.keep_parse(text)
local rows={}
if type(text)~="string"then return rows end
local lh=text:find("@",1,true)~=nil and forge.builder_renames()or nil
for item in text:gmatch("[^;]+")do
local f,builder,stretch,link,sling,hE={},nil,nil,nil,nil,nil
local mw,mx,tint=nil,nil,nil
local fg,roll=nil,nil
for word in item:gmatch("[^,]+")do
local w,h,d=word:match("^#(%d+)x(%d+)x(%d+)$")
local Fo,JP=word:match("^=(%d):(%d+)$")
local Fp,JQ,JR,sa=word:match("^%^(%-?%d+):(%-?%d+):(%-?%d+):(%d+)$")
if Fo~=nil then
fg=forge.keep_whole(Fo,nil)
if fg~=nil and not(OF.util.asks(OF.gravaxes,"valid")and OF.gravaxes.valid(fg))then fg=nil end
roll=forge.keep_whole(JP,0)%0x10000
elseif Fp~=nil then
sling={dx=forge.keep_whole(Fp,0),dy=forge.keep_whole(JQ,0),
dz=forge.keep_whole(JR,0),arc=forge.keep_whole(sa,0)}
elseif word:sub(1,1)=="@"then builder=word:sub(2)
elseif word:sub(1,1)=="&"then hE=word:sub(2)
elseif word:sub(1,1)=="$"then
local zm=word:match("^%$(%x%x%x%x%x%x)$")
tint=zm~=nil and tonumber(zm,16)or nil
elseif word:sub(1,1)=="!"then mw=word:sub(2)
elseif word:sub(1,1)=="*"then mx=word:sub(2)
elseif word:sub(1,1)=="~"then
elseif word:sub(1,1)=="%"then link=forge.keep_whole(word:sub(2),nil)
elseif w~=nil then
stretch={w=forge.keep_whole(w,nil),h=forge.keep_whole(h,nil),d=forge.keep_whole(d,nil)}
if stretch.w==nil or stretch.h==nil or stretch.d==nil then stretch=nil end
else table.insert(f,word)end
end
if#f>=8 then
local size=tonumber(f[7])
local now=OF.util.asks(OF.spawner,"thing_now")and OF.spawner.thing_now(f[1])or nil
if now~=nil then
item=now..item:sub(#f[1]+1)
f[1]=now
end
local row={key=f[1],x=tonumber(f[2]),y=tonumber(f[3]),z=tonumber(f[4]),
yaw=forge.keep_whole(f[5],0),pitch=forge.keep_whole(f[6],0),
size=forge.place_number(size)and size or J,byte=forge.keep_whole(f[8],0)}
if not(forge.place_number(row.x)and forge.place_number(row.y)and forge.place_number(row.z))then
row.x=nil
end
if#f>=13 then
row.pipe={kind=forge.keep_whole(f[9],0),level=dO(f[10])or 0,
area=forge.keep_whole(f[11],1),tag=forge.keep_whole(f[12],0),
pair=forge.keep_whole(f[13],0)}
end
row.text=item
row.stretch=stretch
row.link=link
row.sling=sling
row.look=hE~=""and hE or nil
row.tint=tint
if fg~=nil and fg~=0 then row.grav,row.roll=fg,roll end
if fg==0 and roll~=nil then row.roll,row.planet=roll,true end
row.props=mw~=""and mw or nil
row.extra=mx~=""and mx or nil
if builder~=nil and builder~=""then
local new=lh~=nil and lh[builder]or nil
if new~=nil then
builder=new
row.text=jU(item,new)
end
row.builder=builder
end
if forge.KEEP_RETIRED[row.key]then row.x=nil end
if row.x~=nil and row.y~=nil and row.z~=nil then table.insert(rows,row)end
end
end
return rows
end
local function b3()
local list={}
local text=OF.util.stored(fe,"")
for key,n in tostring(text or""):gmatch("([%w]+):(%d+)")do
table.insert(list,{key=key,count=tonumber(n)})
end
return list
end
local function f9(list)
local parts={}
for _,e in ipairs(list)do table.insert(parts,e.key..":"..e.count)end
return OF.util.store_soon(fe,table.concat(parts,","))
end
function forge.keep_read(key)
local n=tonumber(OF.util.stored("fk"..key.."n","0"))or 0
local parts={}
for k=1,math.min(n,forge.KEEP_PARTS)do
table.insert(parts,OF.util.stored("fk"..key.."p"..k,"")or"")
end
return table.concat(parts,";")
end
function forge.keep_forget(key)
if key==nil then return false end
local n=tonumber(OF.util.stored("fk"..key.."n","0"))or 0
for k=1,math.max(n,forge.KEEP_PARTS)do
if OF.util.stored("fk"..key.."p"..k)~=nil then OF.util.clear("fk"..key.."p"..k)end
end
OF.util.clear("fk"..key.."n")
local list,kept=b3(),{}
for _,e in ipairs(list)do if e.key~=key then table.insert(kept,e)end end
if#kept~=#list then
if#kept==0 then OF.util.clear(fe)else f9(kept)end
end
if keep.key==key then keep.text,keep.pending="",nil end
return true
end
function forge.keep_write(key,text,qX)
if key==nil then return 0,0 end
if text==nil or text==""then
if OF.util.stored("fk"..key.."n")~=nil then forge.keep_forget(key)end
return 0,0
end
local parts,count,ci={},0,0
local qY,eD,g1={},0,0
for item in text:gmatch("[^;]+")do
if#parts>=forge.KEEP_PARTS then
ci=ci+1
else
local n8=eD==0 and#item or(g1+1+#item)
if n8>forge.KEEP_PART then
table.insert(parts,table.concat(qY,";",1,eD))
eD,g1=0,0
if#parts>=forge.KEEP_PARTS then
ci=ci+1
else
qY[1],eD,g1=item,1,#item
count=count+1
end
else
eD,g1=eD+1,n8
qY[eD]=item
count=count+1
end
end
end
if eD>0 then table.insert(parts,table.concat(qY,";",1,eD))end
local list,found=b3(),false
for _,e in ipairs(list)do
if e.key==key then e.count=count;found=true end
end
if not found then
if#list>=forge.KEEP_LEVELS then
if not qX then
OF.notify.show("Kept builds are full (@ levels) - forget one","warn",5,
tostring(forge.KEEP_LEVELS))
end
return 0,count+ci
end
table.insert(list,{key=key,count=count})
end
local old=tonumber(OF.util.stored("fk"..key.."n","0"))or 0
for k,part in ipairs(parts)do OF.util.store_soon("fk"..key.."p"..k,part)end
for k=#parts+1,old do OF.util.clear("fk"..key.."p"..k)end
OF.util.store_soon("fk"..key.."n",tostring(#parts))
f9(list)
if ci>0 and not qX then
OF.notify.show("Kept @ things here; the rest did not fit","warn",5,tostring(count))
end
return count,ci
end
function forge.keep_list()
local out={}
for _,e in ipairs(b3())do
local id,area=e.key:match("^(.-)a(%d+)$")
local level=dO(id)
local name=nil
if level~=nil and OF.util.asks(OF.util,"level_name")then
local ok,n=pcall(OF.util.level_name,level,tonumber(area))
if ok then name=n end
end
if level~=nil and forge.keep_key_for(level,tonumber(area))~=e.key then
local original=nil
for _,row in ipairs(OF.LEVELS or{})do
if row.level==level and(row.area or 1)==(tonumber(area)or 1)then original=row.name end
end
name=OF.lang.fill("@ (the original level)",original or name or tostring(id))
elseif level==nil and type(id)=="string"and id:sub(1,1)=="h"then
name=OF.lang.fill("level @ of another romhack",tostring(tonumber(id:sub(2,3))or id))
end
table.insert(out,{key=e.key,count=e.count,
name=name or OF.lang.fill("level @",tostring(id))})
end
return out
end
function forge.keep_may()
if not OF.util.is_host()or not forge.keep_on()then return false end
if not OF.groups.forge_here()then return false end
if OF.groups.free_here()and forge.room_is_held()then return false end
local Fq=gNetworkPlayers[0]
return Fq~=nil and Fq.currAreaSyncValid~=false
end
local function dv()
if OF.util.is_host()or not forge.keep_on()then return false end
if not OF.groups.forge_here()then return false end
if OF.groups.free_here()and forge.room_is_held()then return false end
local Fr=gNetworkPlayers[0]
return Fr~=nil and Fr.currAreaSyncValid~=false
end
function forge.keep_present()
local out={}
for xP=1,MAX_PLAYERS-1 do
if OF.groups.beside(xP)and gNetworkPlayers[xP].currAreaSyncValid~=false then
out[forge.builder_of(xP)]=xP
end
end
return out
end
local function gw(Fs,key,xQ)
local parts,current={},""
for _,item in ipairs(xQ)do
if#item<=forge.KEEP_REPORT_PART then
local add=current==""and item or(current..";"..item)
if#add>forge.KEEP_REPORT_PART then
table.insert(parts,current)
current=item
else
current=add
end
end
end
if current~=""then table.insert(parts,current)end
keep.seq=(keep.seq%999)+1
if#parts==0 then
table.insert(keep.out,{li=Fs,data={ofp=forge.PACKET_KEEP_ROWS,k=key,
s=keep.seq,i=0,n=0}})
end
for i,part in ipairs(parts)do
table.insert(keep.out,{li=Fs,data={ofp=forge.PACKET_KEEP_ROWS,k=key,
s=keep.seq,i=i,n=#parts,d=part}})
end
return#parts
end
forge.keep_rows_out=gw
function forge.keep_hand_over(builder,Ft)
if not OF.util.is_host()or builder==nil or Ft==nil or keep.key==nil then return 0 end
local iO,seen={},{}
local function add(text)
if text~=nil and not seen[text]then
seen[text]=true
table.insert(iO,text)
end
end
local me=forge.builder_of(0)
local moved=false
for i=#forge.placed,1,-1 do
local e=forge.placed[i]
if not e.foreign and e.builder~=nil and e.builder~=me and e.builder==builder then
add(cr(e,me))
if e.object~=nil and e.object.oSyncID~=nil then
keep.given[e.object.oSyncID]={builder=builder,object=e.object,key=e.key}
end
if forge.held==e.object then forge.held,forge.heldKey=nil,nil end
table.remove(forge.placed,i)
moved=true
end
end
local carry={}
for _,row in ipairs(keep.carry or{})do
if row.builder==builder then add(row.text)else table.insert(carry,row)end
end
keep.carry=carry
for _,text in ipairs(keep.reported[builder]or{})do add(text)end
keep.reported[builder]=iO
keep.handed[builder]=true
if moved then
forge.publish_sizes()
forge.publish_reach()
end
gw(Ft,keep.key,iO)
return#iO
end
local function pO(builder)
for _,e in ipairs(forge.placed)do
if not e.foreign and e.builder==builder then return true end
end
return false
end
local function c6()
local present=forge.keep_present()
local me=forge.builder_of(0)
for b in pairs(keep.handed)do
if present[b]==nil then keep.handed[b]=nil end
end
for b,JS in pairs(present)do
if b~=me and(not keep.handed[b]or pO(b))then forge.keep_hand_over(b,JS)end
end
end
forge.keep_hand_present=c6
function forge.keep_given(n9)
return n9~=nil and keep.given[n9]~=nil
end
function forge.keep_forget_given(oa)
if oa~=nil then keep.given[oa]=nil end
end
function forge.keep_restore_start(key)
local rows=forge.keep_parse(forge.keep_read(key))
keep.carry={}
if#rows==0 then return 0 end
local eE={}
local function sK(bhv)
if eE[bhv]==nil then
local list={}
for _,o in pairs(aW(bhv))do table.insert(list,o)end
eE[bhv]=list
end
return eE[bhv]
end
local eF={}
local present=OF.util.is_host()and forge.keep_present()or{}
local me=forge.builder_of(0)
local li={}
for _,row in ipairs(rows)do
local entry=OF.spawner.find(row.key)
local b=row.builder
if entry~=nil and b~=nil and b~=me and present[b]~=nil then
if keep.reported[b]==nil then keep.reported[b],li[b]={},true end
if li[b]then table.insert(keep.reported[b],row.text)end
keep.handed[b]=nil
entry=nil
end
if entry~=nil and forge.auto_match~=nil and forge.auto_match(row,false)~=nil then
if b==nil or b==me then forge.auto_match(row,true)else table.insert(keep.carry,row)end
entry=nil
end
if entry~=nil then
local there=false
for i,o in ipairs(sK(entry.bhv))do
if o~=false and math.abs(o.oPosX-row.x)<=ak
and math.abs(o.oPosY-row.y)<=ak
and math.abs(o.oPosZ-row.z)<=ak then
eE[entry.bhv][i]=false
there=true
if not OF.util.has_flag(tonumber(o.coopFlags)or 0,COOP_OBJ_FLAG_NETWORK or 0x1)then
local mine=false
for _,p in ipairs(forge.placed)do if p.object==o then mine=true end end
if not mine then
table.insert(forge.placed,{object=o,key=row.key,
size=math.floor(row.size or J),
builder=row.builder,tint=row.tint})
end
else
table.insert(keep.carry,row)
end
break
end
end
if not there then table.insert(eF,row)end
end
end
local room=OF.util.asks(OF.spawner,"free")and OF.spawner.free()or#eF
keep.skipped=math.max(0,#eF-room)
while#eF>room do table.remove(eF)end
keep.queue=eF
keep.putBack=0
return#eF
end
local function eG(row)
local entry=OF.spawner.find(row.key)
if entry==nil then return nil end
local was=entry.variants~=nil and OF.spawner.variant_name(row.key)or nil
if entry.variants~=nil then OF.spawner.pick_variant(row.key,row.byte)end
local o
if row.pipe~=nil and entry.pipe then
o=forge.pipe_spawn(row.key,row.x,row.y,row.z,row.yaw,row.pipe)
else
local hF=OF.logic~=nil and OF.logic.forgeLink or nil
if row.link~=nil and hF~=nil then OF.logic.forgeLink=row.link end
if OF.logic~=nil then OF.logic.restoring=row.link end
local qZ=OF.forgeplay
if row.sling~=nil and qZ~=nil then qZ.nextSling=row.sling end
if OF.forgeprops~=nil then OF.forgeprops.next=row.props end
forge.nextExtra=row.extra
o=OF.spawner.spawn_at(row.key,row.x,row.y,row.z,row.yaw,row.stretch)
forge.nextExtra=nil
if OF.forgeprops~=nil then OF.forgeprops.next=nil end
if qZ~=nil then qZ.nextSling=nil end
if hF~=nil then OF.logic.forgeLink=hF end
if OF.logic~=nil then OF.logic.restoring=nil end
end
if was~=nil then
for _,v in ipairs(entry.variants)do
if v.name==was then OF.spawner.pick_variant(row.key,v.value)break end
end
end
if o==nil then return nil end
OF.spawner.face(o,row.yaw)
o.oFaceAnglePitch=row.pitch
forge.publish_at(o,row.key)
local size=math.floor(row.size or J)
if size~=J and#cL()>=bJ then size=J end
if size~=J then aK(o,size)end
table.insert(forge.placed,{object=o,key=row.key,size=size,
builder=row.builder,look=row.look,tint=row.tint})
return o
end
forge.keep_one=eG
local function g2()
local q_=keep.queue
for _=1,du()do
local row=table.remove(q_,1)
if row==nil then break end
if eG(row)~=nil then keep.putBack=keep.putBack+1 end
end
if#q_>0 then return end
keep.queue=nil
forge.publish_sizes()
forge.publish_reach()
if OF.forgelook~=nil and type(OF.forgelook.publish)=="function"then OF.forgelook.publish()end
if OF.util.asks(OF.forgetint,"publish")then OF.forgetint.publish()end
if OF.util.is_host()then c6()end
keep.text=forge.keep_capture()
if keep.putBack>0 or keep.skipped>0 then
if keep.skipped>0 then
OF.notify.show("Put back @ of your kept build; @ did not fit","warn",5,
tostring(keep.putBack),tostring(keep.skipped))
else
OF.notify.show("Put back your kept build (@)","info",3,tostring(keep.putBack))
end
end
end
forge.AUTOMELT_SETTING="forge_automelt"
forge.AUTOMELT_KEY="ofFkMelt"
forge.AUTOMELT_CHOICES={0,10,20,30,60}
forge.AUTOMELT_DEFAULT=20
forge.AUTO_SCAN=24
forge.AUTO_EVERY=30
forge.AUTO_BATCH=50
forge.AUTO_CHUNK=1600
forge.AUTO_WAKE_R=450
forge.AUTO_WAKE_EVERY=10
forge.autoUnits={}
forge.autoMelted,forge.autoWoken=0,0
do
local still=setmetatable({},{__mode="k"})
local cursor=1
local clock=0
local ob,oc=0,0
local reach={}
function forge.auto_seconds()
local v
if OF.util.is_host()then
v=tonumber(OF.util.stored(forge.AUTOMELT_SETTING,tostring(forge.AUTOMELT_DEFAULT)))
else
local Fu=OF.util.local_from_global(0)
local row=Fu~=nil and gPlayerSyncTable[Fu]or nil
v=row~=nil and tonumber(row[forge.AUTOMELT_KEY])or nil
end
if v==nil or v~=v or v<0 then return 0 end
return math.min(math.floor(v),600)
end
function forge.auto_set(seconds)
if not OF.util.is_host()then return false,"Only the host sets this."end
OF.util.store(forge.AUTOMELT_SETTING,tostring(math.floor(seconds)))
OF.util.publish_row(0,forge.AUTOMELT_KEY,tostring(math.floor(seconds)))
return true
end
function forge.auto_step()
local now,C=forge.auto_seconds(),forge.AUTOMELT_CHOICES
local od=1
for i,v in ipairs(C)do if v==now then od=i%#C+1 end end
return forge.auto_set(C[od])
end
function forge.auto_count()
local n=0
for _,u in ipairs(forge.autoUnits)do if u.state=="melted"then n=n+#u.recipe end end
return n
end
function forge.auto_queue(u3,rows,og)
local me=forge.builder_of(0)
local at,made=1,0
for _,xR in ipairs(u3)do
local unit={h=xR.h,rows={},recipe={},texts={},batches={},state="queued",
key=forge.keep_here()}
local steps={}
for k=at,at+xR.count-1 do
local entry=rows[k]
unit.rows[#unit.rows+1]=entry
unit.recipe[#unit.recipe+1]=og[k]
unit.batches[#unit.batches+1]=entry.batch
steps[#steps+1]=og[k]
local text=cr(entry,me)
if text~=nil then unit.texts[#unit.texts+1]=text end
end
at=at+xR.count
forge.autoUnits[#forge.autoUnits+1]=unit
forge.meltQueue[#forge.meltQueue+1]={ev=xR,rows=unit.rows,steps=steps,auto=unit,tries=0}
made=made+1
end
return made
end
function forge.auto_melted(unit)
unit.state="melted"
unit.rows=nil
forge.autoMelted=forge.autoMelted+#unit.recipe
end
local function ij(unit)
for i,u in ipairs(forge.autoUnits)do
if u==unit then table.remove(forge.autoUnits,i)return end
end
end
function forge.auto_forget(unit)ij(unit)end
function forge.auto_reset()
forge.autoUnits={}
cursor=1
end
function forge.auto_wake(unit)
if unit.state~="melted"then return false,"busy"end
local BA=OF.terrain
if BA==nil or type(BA.unmelt)~="function"then return false,"no terrain"end
local free=OF.util.asks(OF.spawner,"free")and OF.spawner.free()or#unit.recipe
if free<#unit.recipe then
return false,"No room to bring "..#unit.recipe.." melted pieces back - "..free.." free."
end
local was=av
av=true
local xS=a5(unit.recipe,true)
av=was
local left={}
for i,row in ipairs(unit.recipe)do left[i]=row end
for _,entry in ipairs(forge.placed)do
if entry.batch==xS and entry.object~=nil then
local o=entry.object
for i,row in pairs(left)do
if row.key==entry.key and math.abs(o.oPosX-row.x)<2 and math.abs(o.oPosY-row.y)<2
and math.abs(o.oPosZ-row.z)<2 then
if unit.batches[i]then entry.batch=unit.batches[i]end
left[i]=nil
break
end
end
end
end
BA.unmelt({unit.h})
ij(unit)
forge.autoWoken=forge.autoWoken+#unit.recipe
return true
end
function forge.auto_wake_batch(q0)
if q0==nil then return true end
for i=#forge.autoUnits,1,-1 do
local u=forge.autoUnits[i]
for _,b in ipairs(u.batches)do
if b==q0 then
if u.state~="melted"then return false,"Still melting - a moment."end
local ok,why=forge.auto_wake(u)
if not ok then return false,why end
break
end
end
end
return true
end
local function pP(unit,x,y,z,r)
for _,row in ipairs(unit.recipe)do
if math.abs(row.x-x)<=r and math.abs(row.y-y)<=r and math.abs(row.z-z)<=r then return true end
end
return false
end
local function u5(unit,box,pad)
for _,row in ipairs(unit.recipe)do
if row.x>=box.minX-pad and row.x<=box.maxX+pad and row.y>=box.minY-pad
and row.y<=box.maxY+pad and row.z>=box.minZ-pad and row.z<=box.maxZ+pad then
return true
end
end
return false
end
local function ik(m)
reach.x,reach.box=nil,nil
if not forge.open or m==nil then return reach end
local ok,x,y,z
if forge.build_live~=nil and forge.build_live()then
ok,x,y,z=pcall(forge.lay_cell,m)
else
local Fv,spot=pcall(forge.aim_spot,m)
ok=Fv and spot~=nil
if ok then x,y,z=spot.x,spot.y,spot.z end
end
if ok and type(x)=="number"and type(y)=="number"and type(z)=="number"then
reach.x,reach.y,reach.z=x,y,z
end
if forge.select_live~=nil and forge.select_live()then reach.box=forge.selection()end
return reach
end
local function pQ(o,Fw)
if Fw.x~=nil and math.abs(o.oPosX-Fw.x)<=forge.AUTO_WAKE_R and math.abs(o.oPosY-Fw.y)<=forge.AUTO_WAKE_R
and math.abs(o.oPosZ-Fw.z)<=forge.AUTO_WAKE_R then
return true
end
local b=Fw.box
return b~=nil and o.oPosX>=b.minX-200 and o.oPosX<=b.maxX+200 and o.oPosY>=b.minY-200
and o.oPosY<=b.maxY+200 and o.oPosZ>=b.minZ-200 and o.oPosZ<=b.maxZ+200
end
local function stood(entry,now)
local o=entry.object
local S=OF.spawner
local s=still[o]
if s==nil then
s={since=now}
still[o]=s
end
local a=S.asleep~=nil and S.asleep[o]or nil
if a~=nil and math.abs(a)>(S.sleepFloor or 0)and s.x~=nil then return now-s.since end
local x,y,z,yaw=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw
if x~=s.x or y~=s.y or z~=s.z or yaw~=s.yaw then
s.x,s.y,s.z,s.yaw,s.since=x,y,z,yaw,now
s.melts=nil
end
return now-s.since
end
local function jV(entry,now,wait,K7,sL)
local o=entry.object
if o==nil or o.activeFlags==0 or entry.foreign or entry.shipped~=nil or entry.key==nil
or entry.tint~=nil then return false end
if forge.held==o or sL[o]then return false end
local S=OF.spawner
local zn=S.find(entry.key)
if zn==nil or not(S.is_building(entry.key)or zn.decorWord~=nil)then return false end
if stood(entry,now)<wait then return false end
if K7~=nil and pQ(o,K7)then return false end
local s=still[o]
if s.melts==nil or(s.melts==false and now-(s.meltsAt or 0)>10)then
s.melts,s.meltsAt=forge.melt_look(entry)~=nil,now
end
return s.melts
end
function forge.auto_tick()
clock=clock+1
local now=clock
local m=gMarioStates[0]
if#forge.autoUnits>0 and now>=oc then
oc=now+forge.AUTO_WAKE_EVERY
local zo=ik(m)
if zo.x~=nil or zo.box~=nil then
for i=#forge.autoUnits,1,-1 do
local u=forge.autoUnits[i]
if u.state=="melted"and((zo.x~=nil and pP(u,zo.x,zo.y,zo.z,forge.AUTO_WAKE_R))
or(zo.box~=nil and u5(u,zo.box,200)))then
local ok,why=forge.auto_wake(u)
if not ok and why~="busy"and not forge.autoSaidFull then
forge.autoSaidFull=true
OF.notify.show(why,"warn",4)
end
end
end
end
end
local seconds=forge.auto_seconds()
local placed=forge.placed
if seconds<=0 or#placed==0 or not forge.keep_on()then return end
if OF.spawner==nil or OF.spawner.is_building==nil then return end
if now<ob or forge.melt_busy()or forge.melt_auto_busy()then return end
if not OF.perms.can("spawn_object")then return end
local xT=OF.terrain
if xT==nil or type(xT.ready)~="function"or not xT.ready()or not xT.door_open()then return end
local wait=seconds
local pR=type(clock_elapsed)=="function"and clock_elapsed()or now/30
local hG={}
local group=forge.group_state()
if group~=nil then
for _,row in ipairs(group.members or{})do
if row.entry~=nil and row.entry.object~=nil then hG[row.entry.object]=true end
end
end
if cursor>#placed then cursor=1 end
local first=nil
for _=1,math.min(forge.AUTO_SCAN,#placed)do
local entry=placed[cursor]
cursor=cursor%#placed+1
if entry~=nil and jV(entry,pR,wait,nil,hG)then
first=entry
break
end
end
if first==nil then return end
local K9=ik(m)
ob=now+forge.AUTO_EVERY
local C=forge.AUTO_CHUNK
local JT,JU,JV=math.floor(first.object.oPosX/C),math.floor(first.object.oPosY/C),
math.floor(first.object.oPosZ/C)
local cP={}
for _,entry in ipairs(placed)do
local o=entry.object
if o~=nil and o.activeFlags~=0 and math.floor(o.oPosX/C)==JT and math.floor(o.oPosY/C)==JU
and math.floor(o.oPosZ/C)==JV and still[o]~=nil and jV(entry,pR,wait,K9,hG)then
cP[#cP+1]=entry
if#cP>=forge.AUTO_BATCH then break end
end
end
local ok,made=forge.melt_entries(cP,true)
forge.autoLast=ok and("melt "..#cP)or tostring(made)
if not ok and made=="nothing"then
for _,entry in ipairs(cP)do
if entry.object~=nil and still[entry.object]~=nil then still[entry.object].since=pR end
end
end
end
function forge.auto_texts(out)
local here=forge.keep_here()
local n=0
for _,u in ipairs(forge.autoUnits)do
if u.state=="melted"and u.key==here then
for _,t in ipairs(u.texts)do
out[#out+1]=t
n=n+1
end
end
end
return n
end
function forge.auto_clear(kind)
local BB=OF.terrain
local n,mz,sM=0,{},{}
for i=#forge.autoUnits,1,-1 do
local u=forge.autoUnits[i]
local takes,rest,q1=false,{},{}
for k,row in ipairs(u.recipe)do
if kind==nil or forge.clear_takes(kind,row.key,nil)then
takes=true
else
rest[#rest+1]=row
q1[#q1+1]=u.batches[k]
end
end
if takes and u.state=="melted"then
n=n+#u.recipe-#rest
for _,t in ipairs(u.texts)do mz[#mz+1]=t end
sM[#sM+1]=u.h
table.remove(forge.autoUnits,i)
if#rest>0 then
local was=av
av=true
a5(rest,true)
av=was
end
end
end
if#sM>0 and BB~=nil and type(BB.unmelt)=="function"then
for i=1,#sM,50 do
local part={}
for k=i,math.min(#sM,i+49)do part[#part+1]=sM[k]end
BB.unmelt(part)
end
end
return n,mz
end
local spots,lj=nil,-1
function forge.auto_spots()
if lj==clock and spots~=nil then return spots end
spots,lj={},clock
local BC=OF.terrain
if BC==nil or type(BC.melt_rows_here)~="function"then return spots end
for _,r in ipairs(BC.melt_rows_here())do
spots[string.format("%.0f:%.0f:%.0f:%.0f",r.code,math.floor(r.x/8+0.5),math.floor(r.y/8+0.5),
math.floor(r.z/8+0.5))]=r.h
end
return spots
end
function forge.auto_match(row,adopt)
local code=row.key~=nil and forge.melt_code(row.key)or nil
if code==nil or row.x==nil then return nil end
local h=forge.auto_spots()[string.format("%.0f:%.0f:%.0f:%.0f",code,math.floor(row.x/8+0.5),
math.floor(row.y/8+0.5),math.floor(row.z/8+0.5))]
if h==nil or not adopt then return h end
local unit=nil
for _,u in ipairs(forge.autoUnits)do if u.h==h then unit=u break end end
if unit==nil then
unit={h=h,recipe={},texts={},batches={},state="melted",key=forge.keep_here()}
forge.autoUnits[#forge.autoUnits+1]=unit
end
unit.recipe[#unit.recipe+1]={key=row.key,x=row.x,y=row.y,z=row.z,yaw=row.yaw or 0,
pitch=row.pitch or 0,size=math.floor(row.size or J),stretch=row.stretch,byte=row.byte}
unit.batches[#unit.batches+1]=false
if row.text~=nil then unit.texts[#unit.texts+1]=row.text end
return h
end
function forge.auto_doubled(xU)
local xV=OF.terrain
if xV==nil or type(xV.melt_rows_of)~="function"or#forge.placed==0 then return end
for _,q in ipairs(forge.meltQueue)do if q.ev.h==xU.h then return end end
local rows=xV.melt_rows_of(xU)
if rows==nil or#rows==0 then return end
local hits=0
for _,r in ipairs(rows)do
for _,entry in ipairs(forge.placed)do
local o=entry.object
if o~=nil and o.activeFlags~=0 and not entry.foreign and forge.melt_code(entry.key)==r.code
and math.abs(o.oPosX-r.x)<=ak and math.abs(o.oPosY-r.y)<=ak
and math.abs(o.oPosZ-r.z)<=ak then
hits=hits+1
break
end
end
end
if hits*2>=#rows then
for i=#forge.autoUnits,1,-1 do
if forge.autoUnits[i].h==xU.h then table.remove(forge.autoUnits,i)end
end
xV.unmelt({xU.h})
end
end
end
hook_event(HOOK_UPDATE,function()
forge.auto_tick()
end,{group="FREE",lend="of_forge.lua"})
function forge.keep_guest_restore(rows)
local taken,dw=0,{}
local mine={}
for _,p in ipairs(forge.placed)do if p.object~=nil then mine[p.object]=true end end
local eH={}
for _,row in ipairs(rows or{})do
local entry=OF.spawner.find(row.key)
if entry~=nil and forge.auto_match~=nil and forge.auto_match(row,true)~=nil then entry=nil end
if entry~=nil then
if eH[entry.bhv]==nil then
local list={}
for _,o in pairs(aW(entry.bhv))do table.insert(list,o)end
eH[entry.bhv]=list
end
local found=nil
for i,o in ipairs(eH[entry.bhv])do
if o~=false and o.activeFlags~=0 and math.abs(o.oPosX-row.x)<=ak
and math.abs(o.oPosY-row.y)<=ak
and math.abs(o.oPosZ-row.z)<=ak then
eH[entry.bhv][i]=false
found=o
break
end
end
if found~=nil then
if not mine[found]then
mine[found]=true
table.insert(forge.placed,{object=found,key=row.key,
size=math.floor(row.size or J),tint=row.tint})
taken=taken+1
end
else
table.insert(dw,row)
end
end
end
local room=OF.util.asks(OF.spawner,"free")and OF.spawner.free()or#dw
N.skipped=math.max(0,#dw-room)
while#dw>room do table.remove(dw)end
N.queue=#dw>0 and dw or nil
N.putBack=0
if N.queue==nil and N.skipped>0 then
OF.notify.show("Put back @ of your kept build; @ did not fit","warn",5,"0",
tostring(N.skipped))
N.skipped=0
end
if taken>0 then
forge.publish_sizes()
forge.publish_reach()
end
return taken,#dw
end
local function ga()
for _=1,du()do
local row=table.remove(N.queue,1)
if row==nil then break end
if eG(row)~=nil then N.putBack=N.putBack+1 end
end
if#N.queue>0 then return end
N.queue=nil
forge.publish_sizes()
forge.publish_reach()
N.sent,N.pending=forge.keep_capture(),nil
if(N.skipped or 0)>0 then
OF.notify.show("Put back @ of your kept build; @ did not fit","warn",5,
tostring(N.putBack),tostring(N.skipped))
N.skipped=0
elseif N.putBack>0 then
OF.notify.show("Put back your kept build (@)","info",3,tostring(N.putBack))
end
end
forge.keep_guest_drain=ga
function forge.keep_update()
keep.frame=keep.frame+1
if forge.clearState~=nil and forge.clearState.queue~=nil then forge.clear_tick()end
if not OF.util.is_host()then
forge.keep_guest_update()
return
end
if#keep.out>0 then
local item=table.remove(keep.out,1)
if item~=nil then OF.util.send_to_player(item.li,item.data)end
end
if keep.frame%15==7 then forge.keep_note_recent()end
if keep.frame%30==15 and gPlayerSyncTable[0]~=nil then
local on=forge.keep_on()and"1"or"0"
if gPlayerSyncTable[0][forge.KEEP_ON_KEY]~=on then
OF.util.publish_row(0,forge.KEEP_ON_KEY,on)
end
local pS=forge.auto_seconds~=nil and tostring(forge.auto_seconds())or nil
if pS~=nil and gPlayerSyncTable[0][forge.AUTOMELT_KEY]~=pS then
OF.util.publish_row(0,forge.AUTOMELT_KEY,pS)
end
end
local xW=gNetworkPlayers[0]
local level,area=xW~=nil and xW.currLevelNum or nil,xW~=nil and xW.currAreaIndex or nil
if level~=keep.atLevel or area~=keep.atArea then
keep.atLevel,keep.atArea=level,area
keep.hereKey=forge.keep_here()
end
local here=keep.hereKey
if here~=keep.key then
if keep.key~=nil and keep.pending~=nil then forge.keep_write(keep.key,keep.pending)end
forge.keep_file_late(keep.key)
keep.key,keep.pending,keep.restored,keep.queue=here,nil,nil,nil
keep.carry={}
keep.reported={}
keep.given,keep.handed={},{}
keep.text=nil
keep.arrivedAt=keep.frame
return
end
if keep.queue~=nil then
if forge.keep_may()then g2()end
return
end
if here==nil then return end
if keep.restored~=here then
if not(forge.keep_synced_here()or keep.frame-keep.arrivedAt>=dN)then return end
if not forge.keep_may()then return end
keep.restored=here
keep.text=forge.keep_read(here)
forge.keep_restore_start(here)
if keep.queue~=nil then g2()end
return
end
if keep.frame%30~=0 then return end
if not forge.keep_may()then return end
if keep.frame%ii==0 then
c6()
local now=forge.keep_capture()
keep.late=nil
if now~=keep.text then
keep.text=now
keep.pending=now
keep.changedAt=keep.frame
end
end
if keep.pending~=nil and keep.frame-keep.changedAt>=fd then
forge.keep_write(here,keep.pending)
keep.pending=nil
end
end
hook_event(HOOK_UPDATE,forge.keep_update,{group="FREE",lend="of_forge.lua"})
function forge.keep_file_late(key)
local late=keep.late
keep.late=nil
if key==nil or late==nil or not OF.util.is_host()then return 0 end
local n=0
for b in pairs(late)do
local rows=keep.reported[b]
if rows~=nil then
forge.keep_file_away(key,b,rows)
n=n+1
end
end
return n
end
function forge.keep_rearrive()
if keep.key~=nil and keep.pending~=nil and OF.util.is_host()then
forge.keep_write(keep.key,keep.pending)
end
forge.keep_file_late(keep.key)
keep.key,keep.pending,keep.restored,keep.queue=nil,nil,nil,nil
keep.validLevel,keep.validArea=nil,nil
if N.key~=nil and N.pending~=nil and not OF.util.is_host()then
forge.keep_report(N.key,N.pending)
end
N.key,N.pending,N.sent=nil,nil,nil
end
hook_event(HOOK_ON_LEVEL_INIT,forge.keep_rearrive,{group="FREE",lend="of_forge.lua"})
function forge.keep_exit()
if not OF.util.is_host()or keep.key==nil then return 0 end
local key,wrote=keep.key,0
if keep.restored==key and keep.queue==nil and forge.keep_may()then
local now=forge.keep_capture()
if now~=keep.text then
forge.keep_write(key,now)
keep.text=now
wrote=1
elseif keep.pending~=nil then
forge.keep_write(key,keep.pending)
wrote=1
end
keep.pending,keep.late=nil,nil
elseif keep.pending~=nil then
forge.keep_write(key,keep.pending)
keep.pending=nil
wrote=1
end
return wrote+forge.keep_file_late(key)
end
hook_event(HOOK_ON_EXIT,forge.keep_exit,{group="FREE",lend="of_forge.lua"})
function forge.keep_settled()
return keep.queue==nil and keep.key~=nil and keep.restored==keep.key
end
function forge.keep_clear_here()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local here=forge.keep_here()
local cleared,why=forge.clear()
if cleared==false then return false,why end
keep.queue=nil
forge.stars_forget_build(here)
forge.keep_forget(here)
keep.text,keep.pending,keep.carry,keep.reported="",nil,{},{}
if OF.util.is_host()and here~=nil then
OF.util.tell_all({ofp=forge.PACKET_KEEP_ALL,k=here})
if OF.util.asks(OF.logic,"forget_room_wires")then OF.logic.forget_room_wires(here)end
end
return true,"This level's build is cleared and forgotten."
end
function forge.keep_clear_builder(key,builder)
if not OF.util.is_host()or key==nil or builder==nil then return 0 end
local me=forge.builder_of(0)
local dP=0
if key==keep.key then
for i=#forge.placed,1,-1 do
local e=forge.placed[i]
if not e.foreign and(e.builder or me)==builder then
if e.object~=nil then OF.spawner.take_down(e.object,e.key)end
table.remove(forge.placed,i)
dP=dP+1
end
end
for id,g in pairs(keep.given)do
if g.builder==builder then
if g.object~=nil and g.object.activeFlags~=0 and g.object.oSyncID==id then
OF.spawner.take_down(g.object,g.key)
end
keep.given[id]=nil
end
end
dP=dP+#(keep.reported[builder]or{})
keep.reported[builder]=nil
local carry={}
for _,row in ipairs(keep.carry or{})do
if(row.builder or me)~=builder then table.insert(carry,row)else dP=dP+1 end
end
keep.carry=carry
local now=forge.keep_capture()
keep.text,keep.pending=now,nil
forge.keep_write(key,now)
forge.publish_sizes()
forge.publish_reach()
return dP
end
local kept={}
for _,row in ipairs(forge.keep_parse(forge.keep_read(key)))do
if(row.builder or me)~=builder then table.insert(kept,row.text)else dP=dP+1 end
end
forge.keep_write(key,table.concat(kept,";"))
return dP
end
function forge.keep_clear_mine()
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local here=forge.keep_here()
if here==nil then return false,"Nowhere to clear."end
if OF.util.is_host()then
forge.keep_clear_builder(here,forge.builder_of(0))
return true,"Your build here is cleared and forgotten."
end
local cleared,why=forge.clear()
if cleared==false then return false,why end
N.sent,N.pending,N.out="",nil,nil
OF.util.send_to_host({ofp=forge.PACKET_KEEP_CLEAR,k=here})
return true,"Your build here is cleared and forgotten."
end
function forge.keep_guest_update()
local here=forge.keep_here()
local oh=OF.util.local_from_global(0)
local q2=oh~=nil and gNetworkPlayers[oh]or nil
local sN=gNetworkPlayers[0]
local gx=q2~=nil and sN~=nil and q2.currLevelNum==sN.currLevelNum
and q2.currAreaIndex==sN.currAreaIndex
and(q2.currActNum or 0)==(sN.currActNum or 0)
if gx and not N.hostHere then N.sent,N.asked=nil,true end
N.hostHere=gx
if here~=N.key then
if N.key~=nil and N.pending~=nil then forge.keep_report(N.key,N.pending)end
N.key,N.pending,N.sent=here,nil,nil
N.changedAt=keep.frame
N.arrivedAt=keep.frame
N.askedFor,N.restore,N.queue,N.rows=nil,nil,nil,nil
end
if N.out~=nil then
local part=table.remove(N.out,1)
if part~=nil then OF.util.send_to_host(part)end
if#N.out==0 then N.out=nil end
end
local hH=here~=nil and sN~=nil and sN.currAreaSyncValid~=false
and(forge.keep_synced_here()or keep.frame-N.arrivedAt>=dN*2)
if N.queue~=nil then
if hH and dv()then ga()end
return
end
if hH and N.restore~=nil and dv()then
local rows=N.restore
N.restore=nil
forge.keep_guest_restore(rows)
if N.queue==nil then N.sent,N.pending=forge.keep_capture(),nil end
return
end
if hH and not gx and N.askedFor~=here and dv()then
N.askedFor=here
OF.util.send_to_host({ofp=forge.PACKET_KEEP_ASK,k=here})
end
if here==nil or keep.frame%30~=0 or not dv()then return end
if keep.frame%ii==0 then
local now=forge.keep_capture()
if now~=N.sent and now~=N.pending then
if not(now==""and N.sent==nil)then
N.pending,N.changedAt=now,keep.frame
if N.asked then
N.asked=false
N.changedAt=keep.frame-fd+dN*2
end
end
end
end
if N.pending~=nil and keep.frame-N.changedAt>=fd then
forge.keep_report(here,N.pending)
end
end
function forge.keep_report(key,text)
local parts,current={},""
for item in tostring(text or""):gmatch("[^;]+")do
if#item<=forge.KEEP_REPORT_PART then
local add=current==""and item or(current..";"..item)
if#add>forge.KEEP_REPORT_PART then
table.insert(parts,current)
current=item
else
current=add
end
end
end
if current~=""then table.insert(parts,current)end
N.seq=(N.seq%999)+1
N.out=N.out or{}
if#parts==0 then
table.insert(N.out,{ofp=forge.PACKET_KEEP_REPORT,k=key,s=N.seq,
i=0,n=0})
end
for i,part in ipairs(parts)do
table.insert(N.out,{ofp=forge.PACKET_KEEP_REPORT,k=key,s=N.seq,
i=i,n=#parts,d=part})
end
N.sent,N.pending=text,nil
return#parts
end
function forge.keep_heard(data)
if not OF.util.is_host()or not forge.keep_on()then return false end
local oi=OF.util.asked_by(data)
if oi==nil then return false end
if not forge.seat_builds(oi)then return false end
local key,n=tostring(data.k or""),math.floor(tonumber(data.n)or-1)
if n<0 or n>forge.KEEP_PARTS*8 then return false end
local builder=forge.builder_of(oi)
local got=keep.parts[oi]
if got==nil or got.seq~=data.s or got.key~=key or got.n~=n then
got={seq=data.s,key=key,have={},count=0,n=n}
keep.parts[oi]=got
end
local i=math.floor(tonumber(data.i)or 0)
if n>0 and(i<1 or i>n or type(data.d)~="string")then return false end
if n>0 and got.have[i]==nil then
got.have[i]=data.d
got.count=got.count+1
end
if got.count<n then return false end
keep.parts[oi]=nil
if not forge.keep_was_in(oi,key)then return false end
local rows={}
for k=1,n do
for item in tostring(got.have[k]):gmatch("[^;]+")do
table.insert(rows,jU(item,builder))
end
end
if key==keep.key then
keep.reported[builder]=rows
keep.late=keep.late or{}
keep.late[builder]=true
return true
end
local kept,lk=forge.keep_file_away(key,builder,rows)
if lk>0 then
OF.util.send_to_player(oi,{ofp=forge.PACKET_KEEP_ACK,k=key,kept=kept,
dropped=lk})
end
return true
end
function forge.keep_file_away(key,builder,rows)
if not OF.util.is_host()or key==nil or builder==nil then return 0,0 end
local me=forge.builder_of(0)
local kept={}
for _,row in ipairs(forge.keep_parse(forge.keep_read(key)))do
if(row.builder or me)~=builder then table.insert(kept,row.text)end
end
local u6=#kept
for _,text in ipairs(rows or{})do table.insert(kept,text)end
local count,sO=forge.keep_write(key,table.concat(kept,";"),true)
return math.max(0,count-u6),sO
end
function forge.keep_note_recent()
for xX=1,MAX_PLAYERS-1 do
local oj=gNetworkPlayers[xX]
if oj==nil or not oj.connected then
keep.recent[xX]=nil
else
local list=keep.recent[xX]or{}
if list.level~=oj.currLevelNum or list.area~=oj.currAreaIndex then
list.level,list.area=oj.currLevelNum,oj.currAreaIndex
local key=forge.keep_key_for(oj.currLevelNum,oj.currAreaIndex)
if key~=nil and list[1]~=key then
table.insert(list,1,key)
while#list>kC do table.remove(list)end
end
end
keep.recent[xX]=list
end
end
end
function forge.keep_was_in(Fx,key)
if Fx==nil or key==nil then return false end
forge.keep_note_recent()
for _,k in ipairs(keep.recent[Fx]or{})do
if k==key then return true end
end
return false
end
function forge.keep_asked(data)
if not OF.util.is_host()or not forge.keep_on()then return false end
local ol=OF.util.asked_by(data)
if ol==nil or type(data.k)~="string"then return false end
keep.askedAt=keep.askedAt or{}
if keep.askedAt[ol]~=nil and keep.frame-keep.askedAt[ol]<30 then return false end
keep.askedAt[ol]=keep.frame
if not forge.keep_was_in(ol,data.k)then return false end
local builder=forge.builder_of(ol)
if data.k==keep.key and keep.restored==keep.key then
forge.keep_hand_over(builder,ol)
return true
end
local q3={}
for _,row in ipairs(forge.keep_parse(forge.keep_read(data.k)))do
if row.builder==builder then table.insert(q3,row.text)end
end
gw(ol,data.k,q3)
return true
end
function forge.keep_heard_rows(data)
if OF.util.is_host()or not OF.util.from_host(data)then return false end
local n=math.floor(tonumber(data.n)or-1)
if n<0 or n>forge.KEEP_PARTS*8 then return false end
local got=N.rows
if got==nil or got.seq~=data.s or got.key~=data.k then
got={seq=data.s,key=data.k,have={},count=0}
N.rows=got
end
local i=math.floor(tonumber(data.i)or 0)
if n>0 and(i<1 or i>n or type(data.d)~="string")then return false end
if n>0 and got.have[i]==nil then
got.have[i]=data.d
got.count=got.count+1
end
if got.count<n then return false end
N.rows=nil
if data.k~=forge.keep_here()then return false end
local text={}
for k=1,n do table.insert(text,got.have[k])end
N.restore=forge.keep_parse(table.concat(text,";"))
return true
end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)
if type(data)~="table"then return end
if data.ofp==forge.PACKET_KEEP_REPORT then
forge.keep_heard(data)
elseif data.ofp==forge.PACKET_KEEP_CLEAR then
if not OF.util.is_host()then return end
local BD=OF.util.asked_by(data)
if BD==nil or type(data.k)~="string"then return end
if not forge.keep_was_in(BD,data.k)then return end
forge.keep_clear_builder(data.k,forge.builder_of(BD))
elseif data.ofp==forge.PACKET_KEEP_ASK then
forge.keep_asked(data)
elseif data.ofp==forge.PACKET_KEEP_ROWS then
forge.keep_heard_rows(data)
elseif data.ofp==forge.PACKET_KEEP_ACK then
if not OF.util.from_host(data)then return end
OF.notify.show("The host kept @ of your things there; the rest did not fit","warn",5,
tostring(math.floor(tonumber(data.kept)or 0)))
elseif data.ofp==forge.PACKET_KEEP_YOURS then
if not OF.util.from_host(data)then return end
if data.k~=forge.keep_here()then return end
OF.util.report(forge.clear())
N.sent,N.pending,N.out="",nil,nil
OF.notify.show("The host cleared your pieces here","warn",4)
elseif data.ofp==forge.PACKET_KEEP_ALL then
if not OF.util.from_host(data)then return end
if data.k~=forge.keep_here()and data.k~="*"then return end
OF.util.report(forge.clear())
N.sent,N.pending,N.out="",nil,nil
end
end,{group="FREE",lend="of_forge.lua"})
function forge.keep_rows(panel,rows)
if not OF.util.is_host()then
table.insert(rows,panel.label_row(OF.lang.t(forge.keep_on()
and"The host keeps what you build in every level"
or"The host is not keeping builds")))
return
end
local list=forge.keep_list()
table.insert(rows,panel.with_help(panel.with_right(panel.row(
panel.tick(forge.keep_on(),OF.lang.t("Keep what I build in each level")),
255,255,255,function()OF.util.report(forge.keep_toggle())end),
OF.lang.fill("@ kept",tostring(#list))),
OF.lang.t("put back when you come in; written when you leave")))
end
function forge.clear_player(b5)
if not OF.util.is_host()then return false,"Only the host clears somebody else's pieces."end
if b5==nil or b5==0 then return forge.keep_clear_mine()end
local BE=gNetworkPlayers[b5]
if BE==nil or not BE.connected then return false,"That player is not here."end
local here=forge.keep_here()
if here==nil then return false,"Nowhere to clear."end
forge.keep_clear_builder(here,forge.builder_of(b5))
OF.util.send_to_player(b5,{ofp=forge.PACKET_KEEP_YOURS,k=here})
return true,OF.lang.fill("@'s pieces here are cleared",tostring(BE.name or"?"))
end
function forge.put_back_said()
local ok,put,u7=forge.put_back_all()
if not ok then
OF.util.report(false,put)
elseif(u7 or 0)>0 then
OF.notify.show("Put @ back - @ had been broken meanwhile","warn",5,put,u7)
else
OF.notify.show("Put @ of the level's own back","good",4,put)
end
return ok
end
function forge.reset_everywhere()
if not OF.util.is_host()then return false,"Only the host resets the Forge everywhere."end
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local cleared,why=forge.clear()
if cleared==false then return false,why end
if OF.util.asks(OF.spawner,"clear_weapon_pickups")then OF.spawner.clear_weapon_pickups()end
keep.queue=nil
keep.text,keep.pending,keep.carry,keep.reported="",nil,{},{}
local levels=0
for _,e in ipairs(b3())do
forge.keep_forget(e.key)
levels=levels+1
end
local here=forge.keep_here()
if here~=nil then forge.keep_forget(here)end
if OF.util.asks(OF.logic,"forget_all_wires")then OF.logic.forget_all_wires()end
if OF.util.asks(OF.bonusstars,"drop_forge")then OF.bonusstars.drop_forge(nil)end
OF.util.tell_all({ofp=forge.PACKET_KEEP_ALL,k="*"})
return true,OF.lang.fill("The Forge is reset: every piece here and @ kept build(s) gone",
tostring(levels))
end
function forge.pieces_here()
if OF.util.is_host()then
local _,count=forge.keep_capture()
return count
end
return forge.count()
end
forge.KEEP_ROW_CHARS=48
forge.KEEP_ROOM_GUESS=math.floor(forge.KEEP_PARTS*forge.KEEP_PART/forge.KEEP_ROW_CHARS)
function forge.keep_room(key,count)
local used=#(forge.keep_read(key)or"")
count=count or 0
local each=count>0 and math.max(1,used/count)or forge.KEEP_ROW_CHARS
return math.max(0,math.floor((forge.KEEP_PARTS*forge.KEEP_PART-used)/each))
end
function forge.overview()
local out,seen={},{}
local counts={}
for _,e in ipairs(b3())do counts[e.key]=e.count end
local here=forge.keep_here()
local function add(level,area,name,group)
local key=forge.keep_key_for(level,area)
if key==nil or seen[key]then return end
seen[key]=true
local entry={key=key,name=name,group=group,level=level,area=area,
here=key==here,kept=counts[key]~=nil}
if entry.here then
entry.pieces=forge.pieces_here()
entry.left=forge.headroom()or 0
else
entry.pieces=counts[key]or 0
entry.left=forge.keep_room(key,entry.pieces)
end
table.insert(out,entry)
end
for _,e in ipairs(OF.LEVELS or{})do
if type(e.level)=="number"then add(e.level,e.area or 1,e.name,e.group or"Courses")end
end
local V=OF.venues
if V~=nil and type(V.LAYOUTS)=="table"and OF.util.asks(V,"place_of")then
local keys={}
for key in pairs(V.LAYOUTS)do keys[#keys+1]=key end
table.sort(keys)
local bonus={}
for _,key in ipairs(keys)do
local place=V.place_of(key)
if place~=nil and type(place.level)=="number"then
local name=OF.util.asks(OF.arena,"name_of")and OF.arena.name_of(key)or key
bonus[#bonus+1]={level=place.level,area=place.area or 1,name=tostring(name)}
end
end
table.sort(bonus,function(a,b)return a.name<b.name end)
for _,b in ipairs(bonus)do add(b.level,b.area,b.name,"Studio bonus courses")end
end
for _,e in ipairs(forge.keep_list())do
if not seen[e.key]then
seen[e.key]=true
table.insert(out,{key=e.key,name=e.name,group="Other levels",
pieces=e.count,left=forge.keep_room(e.key,e.count),kept=true,
here=e.key==here})
end
end
return out
end
function forge.kept_page(panel)
local rows={}
local jW={}
if not OF.util.is_host()then
table.insert(rows,panel.label_row(OF.lang.t("The host keeps the builds and sees every level")))
table.insert(rows,panel.back_row())
return rows,jW
end
local group=nil
for _,e in ipairs(forge.overview())do
if e.group~=group and(e.group=="Studio bonus courses"or e.group=="Other levels")then
local label=panel.label_row(OF.lang.t(e.group))
label.outside=true
table.insert(rows,label)
end
group=e.group
local u8=panel.with_right(panel.header_row(e.name),
OF.lang.fill(e.pieces==1 and"@ piece, @ left"or"@ pieces, @ left",
tostring(e.pieces),tostring(e.left)))
u8.help=OF.lang.t(e.here and"standing here, and the space the lobby has left"
or"kept for this level, and the space left in its save")
table.insert(rows,u8)
jW[#jW+1]=e.name
if e.here then
table.insert(rows,panel.with_help(panel.gated_confirm_row("spawn_object",
"forgekepthere",OF.lang.t("Clear this level's build"),255,200,140,
function()OF.util.report(forge.keep_clear_here())end),
OF.lang.t("everybody's pieces here, taken down and forgotten")))
elseif e.kept then
local key,name=e.key,e.name
table.insert(rows,panel.with_help(panel.gated_confirm_row(
"spawn_object","forgeforget"..key,OF.lang.t("Forget this level's build"),
255,200,140,function()
forge.forget_build(key)
OF.notify.show("Forgot the build kept in @","info",3,name)
end),
OF.lang.t("forgets the build kept in that level")))
else
table.insert(rows,panel.label_row(OF.lang.t("Nothing is kept here")))
end
end
if OF.panel~=nil and OF.panel.PAGES~=nil and OF.panel.PAGES.forgekept~=nil then
OF.panel.PAGES.forgekept.shutOnArrival=jW
end
table.insert(rows,panel.back_row())
return rows,jW
end
do
forge.CLEAR_KINDS={
{key="all",name="Everything placed",row="Clear everything placed"},
{key="blocks",name="Blocks and shapes",row="Clear blocks and shapes"},
{key="decor",name="Decor and scenery",row="Clear decor and scenery",
families={"friends","effects","decor","doors","hackobj"}},
{key="enemies",name="Enemies",row="Clear enemies",
families={"enemies"},arena="ENEMIES"},
{key="bosses",name="Bosses",row="Clear bosses",
families={"bosses"},arena="BOSSES"},
{key="monsters",name="Monsters",row="Clear monsters",
families={"monsters"}},
{key="ghosts",name="Ghosts and fliers",row="Clear ghosts and fliers",
families={"ghosts"}},
{key="water",name="Water life",row="Clear water life",
families={"water"}},
{key="rides",name="Vehicles and rides",row="Clear vehicles and rides",
families={"rides"}},
{key="platforms",name="Platforms and lifts",row="Clear platforms and lifts",
families={"platforms","lifts","clockwork","maker"}},
{key="hazards",name="Hazards and traps",row="Clear hazards and traps",
families={"hazards","fire","crushers"},
arena="HAZARDS"},
{key="pickups",name="Pickups and things to carry",row="Clear pickups and things to carry",
families={"pickups","carry","stars"},
arena="PICKUPS"},
{key="logic",name="Switches and logic",row="Clear switches and logic",
families={"switches","logic"}},
{key="paths",name="Paths and pipes",row="Clear paths and pipes",
families={"travel","training"}},
{key="fun",name="Fun and machines",row="Clear fun and machines",
families={"fun","gizmos","retired"}},
{key="cut",name="Cut objects",row="Clear cut objects",
families={"cut"}},
}
forge.CLEAR_KIND_BY={}
forge.CLEAR_FAMILY_KIND={}
for _,k in ipairs(forge.CLEAR_KINDS)do
forge.CLEAR_KIND_BY[k.key]=k
for _,f in ipairs(k.families or{})do forge.CLEAR_FAMILY_KIND[f]=k.key end
end
forge.STAR_STANDS={fcstar=1,fcredstar=2,fccoinstar=3}
forge.CLEAR_KIND_BY.fstars={key="fstars",name="The Forge's stars",row="Reset the Forge's stars"}
forge.PACKET_CLEAR_DO="fcdo"
forge.PACKET_CLEAR_IDS="fcids"
forge.PACKET_CLEAR_EVERY="fcall"
forge.PACKET_CLEAR_UNDO="fcundo"
forge.PACKET_CLEAR_MELTED="fcmelt"
forge.CLEAR_IDS_PART=30
forge.CLEAR_COUNT_EVERY=30
local CL={undo=nil,byGuest={},queue=nil,counts=nil,countsAt=-999,serial=0,behaviours=nil,
behavioursOf=nil,behavioursN=-1}
forge.clearState=CL
function forge.clear_kind_of(key,object)
local S=OF.spawner
if key~=nil and S~=nil and type(S.build_find)=="function"then
local b=S.build_find(key)
if b~=nil then return b.shape=="decor"and"decor"or"blocks"end
end
local zp=key~=nil and OF.util.asks(OF.forgecat,"of")and OF.forgecat.of(key)or nil
if zp~=nil then return forge.CLEAR_FAMILY_KIND[zp.family]end
if object~=nil and ai(object)then return"blocks"end
return nil
end
function forge.clear_takes(kind,key,object)
if kind=="all"then return true end
if kind=="fstars"then return forge.STAR_STANDS[key]~=nil end
return kind~=nil and forge.clear_kind_of(key,object)==kind
end
local function c7()
local S=OF.spawner
if S==nil or type(S.LIST)~="table"then return{}end
if CL.behaviours~=nil and CL.behavioursOf==S.LIST and CL.behavioursN==#S.LIST then
return CL.behaviours
end
local seen,list={},{}
local sP=OF.arena~=nil and OF.arena.KEEP_SET or{}
local function add(b)
if b~=nil and not seen[b]and not sP[b]then
seen[b]=true
list[#list+1]=b
end
end
for _,e in ipairs(S.LIST)do add(e.bhv)end
add(S.BLOCK)
add(S.MOVER)
add(S.STAGE)
add(S.LOGIC)
CL.behaviours,CL.behavioursOf,CL.behavioursN=list,S.LIST,#S.LIST
return list
end
forge.clear_behaviours=c7
local function mA(bhv)
local zq=OF.util.asks(OF.forgecat,"by_bhv")and OF.forgecat.by_bhv(bhv)or nil
return zq~=nil and zq.key or nil
end
local bH=64
local function lm(x,z)
return math.floor((tonumber(x)or 0)/bH)..":"..math.floor((tonumber(z)or 0)/bH)
end
local function om()
local index={}
local function add(row,from)
if row==nil or row.x==nil then return end
row.from=from
local c=lm(row.x,row.z)
index[c]=index[c]or{}
table.insert(index[c],row)
end
for _,row in ipairs(keep.carry or{})do add(row,"carry")end
for b,xY in pairs(keep.reported or{})do
for _,row in ipairs(forge.keep_parse(table.concat(xY,";")))do
row.builder=row.builder or b
add(row,b)
end
end
return index
end
local function oo(index,o,bhv)
local x,z=tonumber(o.oPosX)or 0,tonumber(o.oPosZ)or 0
local JW,JX=math.floor(x/bH),math.floor(z/bH)
for dx=-1,1 do
for dz=-1,1 do
for _,row in ipairs(index[(JW+dx)..":"..(JX+dz)]or{})do
if not row.used and math.abs(row.x-x)<=ak and math.abs(row.z-z)<=ak
and math.abs(row.y-(tonumber(o.oPosY)or 0))<=ak then
local entry=OF.spawner.find(row.key)
if entry~=nil and(entry.bhv==bhv or(OF.spawner.BLOCK~=nil and bhv==OF.spawner.BLOCK
and OF.spawner.is_building(row.key)))then
return row
end
end
end
end
end
return nil
end
local function dQ(whose,builder,me)
if whose=="all"then return true end
if whose=="me"then return builder==me end
return builder~=nil and builder==whose
end
function forge.clear_gather(kind,whose,eI)
local me=forge.builder_of(0)
local out={}
local jX={}
for _,e in ipairs(forge.placed)do
if e.object~=nil and not e.foreign and e.object.activeFlags~=0 then jX[e.object]=e end
end
if not OF.util.is_host()then
for o,e in pairs(jX)do
if dQ(whose=="all"and"all"or"me",e.builder or me,me)
and forge.clear_takes(kind,e.key,o)then
out[#out+1]={o=o,key=e.key,builder=e.builder or me,held=e}
end
end
return out
end
if OF.util.binding("obj_get_first_with_behavior_id")==nil then return out end
local A=OF.arena
local index=om()
local seen={}
local present=eI~=nil and forge.keep_present()or nil
for _,bhv in ipairs(c7())do
local o=obj_get_first_with_behavior_id(bhv)
local guard=0
while o~=nil and guard<ay do
local Fy=obj_get_next_with_same_behavior_id(o)
guard=guard+1
local e=jX[o]
if not seen[o]and o.activeFlags~=0 and(e~=nil or(A~=nil and A.put_for_the_lobby(o)
and A.may_take(o)))then
seen[o]=true
local t={o=o}
if e~=nil then
t.key,t.builder,t.held=e.key,e.builder or me,e
else
local id=math.floor(tonumber(o.oSyncID)or 0)
local g=keep.given[id]
if g~=nil and g.object==o then t.key,t.builder,t.given=g.key,g.builder,true end
if t.builder==nil and id>=4096 then
local sQ=OF.util.local_from_global(math.floor(id/4096)-1)
local Fz=sQ~=nil and gNetworkPlayers[sQ]or nil
if sQ~=nil and sQ~=0 and Fz~=nil and Fz.connected then
t.seat,t.builder=sQ,forge.builder_of(sQ)
end
end
local row=oo(index,o,bhv)
if row~=nil then
row.used=true
t.key=t.key or row.key
t.builder=t.builder or row.builder or me
t.size=row.size
end
if t.key==nil then
t.key=ai(o)and forge.block_key(o)or mA(bhv)
end
end
local skip=eI~=nil and(t.seat==eI
or(t.given and present[t.builder]==eI))
if not skip and dQ(whose,t.builder,me)and forge.clear_takes(kind,t.key,o)then
out[#out+1]=t
end
end
o=Fy
end
end
return out
end
function forge.clear_counts(whose)
local now=get_global_timer~=nil and get_global_timer()or 0
if CL.counts~=nil and CL.countsWhose==whose and now-CL.countsAt<forge.CLEAR_COUNT_EVERY
and now>=CL.countsAt then
return CL.counts
end
local counts={}
for _,k in ipairs(forge.CLEAR_KINDS)do counts[k.key]=0 end
if whose=="level"then
for _,k in ipairs(forge.CLEAR_KINDS)do
local list=forge.clear_level_behaviours(k.key)
if#list>0 and OF.util.asks(OF.arena,"collect")then
local oq={}
OF.arena.collect(list,oq,{},OF.arena.laid_by_the_level)
counts[k.key]=#oq
end
end
else
for _,t in ipairs(forge.clear_gather("all",whose))do
counts.all=counts.all+1
local kind=forge.clear_kind_of(t.key,t.o)
if kind~=nil and counts[kind]~=nil then counts[kind]=counts[kind]+1 end
end
if whose=="me"or whose=="all"or whose==forge.builder_of(0)then
for _,u in ipairs(forge.autoUnits or{})do
if u.state=="melted"then
for _,row in ipairs(u.recipe)do
counts.all=counts.all+1
local kind=forge.clear_kind_of(row.key,nil)
if kind~=nil and counts[kind]~=nil then counts[kind]=counts[kind]+1 end
end
end
end
end
end
CL.counts,CL.countsAt,CL.countsWhose=counts,now,whose
return counts
end
function forge.clear_level_behaviours(kind)
local A=OF.arena
local list,seen={},{}
local sR=A~=nil and A.KEEP_SET or{}
local function add(b)
if b~=nil and not seen[b]and not sR[b]then
seen[b]=true
list[#list+1]=b
end
end
if A==nil then return list end
if kind=="all"then
for _,ot in ipairs(A.OPTIONS or{})do
if ot.list~="PLACED"then
for _,b in ipairs(A[ot.list]or{})do add(b)end
end
end
return list
end
local k=forge.CLEAR_KIND_BY[kind]
if k==nil then return list end
if k.arena~=nil then
for _,b in ipairs(A[k.arena]or{})do add(b)end
end
if k.families~=nil and OF.spawner~=nil and type(OF.spawner.LIST)=="table"then
local zr={}
for _,f in ipairs(k.families)do zr[f]=true end
for _,e in ipairs(OF.spawner.LIST)do
local zs=OF.util.asks(OF.forgecat,"of")and OF.forgecat.of(e.key)or nil
if zs~=nil and zr[zs.family]then add(e.bhv)end
end
end
return list
end
local function il(text,kind,whose,me)
local kept,pT={},{}
for _,row in ipairs(forge.keep_parse(text))do
if dQ(whose,row.builder or me,me)and forge.clear_takes(kind,row.key)then
pT[#pT+1]=row.text
else
kept[#kept+1]=row.text
end
end
return kept,pT
end
local function fh(u9)
if#u9==0 then return end
local at={}
for _,t in ipairs(u9)do
if t.x~=nil then
local c=lm(t.x,t.z)
at[c]=at[c]or{}
table.insert(at[c],t)
end
end
local function went(row)
if row==nil or row.x==nil then return false end
local JY,JZ=math.floor(row.x/bH),math.floor(row.z/bH)
for dx=-1,1 do
for dz=-1,1 do
for _,t in ipairs(at[(JY+dx)..":"..(JZ+dz)]or{})do
if t.key==row.key and math.abs(t.x-row.x)<=ak
and math.abs(t.z-row.z)<=ak and math.abs(t.y-row.y)<=ak then
return true
end
end
end
end
return false
end
local carry={}
for _,row in ipairs(keep.carry or{})do
if not went(row)then carry[#carry+1]=row end
end
keep.carry=carry
for b,xZ in pairs(keep.reported or{})do
local left={}
for _,row in ipairs(forge.keep_parse(table.concat(xZ,";")))do
if not went(row)then left[#left+1]=row.text end
end
keep.reported[b]=left
end
end
local function cC(list,me)
local mB,pU,d1,own={},{},{},false
local ou={}
for _,t in ipairs(list)do
local text=t.key~=nil and cr({object=t.o,key=t.key,
size=t.held~=nil and t.held.size or t.size or J,builder=t.builder},me)or nil
if text~=nil then mB[#mB+1]=text end
pU[#pU+1]={key=t.key,x=tonumber(t.o.oPosX),y=tonumber(t.o.oPosY),
z=tonumber(t.o.oPosZ)}
if t.held~=nil then
ou[t.held]=true
own=true
end
local id=math.floor(tonumber(t.o.oSyncID)or 0)
if t.given then keep.given[id]=nil end
if t.seat~=nil and id>0 then
d1[t.seat]=d1[t.seat]or{}
table.insert(d1[t.seat],id)
end
if forge.held==t.o then forge.held,forge.heldKey=nil,nil end
OF.spawner.take_down(t.o,t.key)
end
if own then
local left={}
for _,e in ipairs(forge.placed)do
if not ou[e]then left[#left+1]=e end
end
forge.placed=left
end
local x_=gNetworkPlayers[0]
if not OF.util.is_host()then d1={}end
for J_,va in pairs(d1)do
for first=1,#va,forge.CLEAR_IDS_PART do
local part={}
for i=first,math.min(#va,first+forge.CLEAR_IDS_PART-1)do part[#part+1]=va[i]end
OF.util.send_to_player(J_,{ofp=forge.PACKET_CLEAR_IDS,d=table.concat(part,","),
l=x_~=nil and x_.currLevelNum or 0,a=x_~=nil and x_.currAreaIndex or 0})
end
end
return#list,mB,own,pU
end
local function ov()
return get_global_timer~=nil and get_global_timer()or 0
end
forge.frame_now=ov
local function g3(kind)
if not OF.util.asks(OF.spawner,"clear_level")then return false,"Nothing to clear with."end
local ok,why=OF.spawner.clear_level(kind)
if not ok then return false,why end
return true,OF.lang.t("The level's own are taken away; they come back on reload")
end
function forge.clear_run(kind,whose,where,br,serial)
if forge.CLEAR_KIND_BY[kind]==nil then return false,"No such thing to clear."end
br=br or 0
local host=OF.util.is_host()
if br==0 and not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if whose~="me"and not host then return false,"Only the host clears somebody else's pieces."end
if where=="every"and not host then return false,"Only the host clears every level."end
if whose=="level"then return g3(kind)end
local me=forge.builder_of(0)
local builder=whose
if whose=="me"then builder=br==0 and"me"or forge.builder_of(br)end
local here=forge.keep_here()
if not host then
CL.serial=CL.serial+1
OF.util.send_to_host({ofp=forge.PACKET_CLEAR_DO,w=kind,s=CL.serial,k=here})
end
local list=forge.clear_gather(kind,builder,br~=0 and br or nil)
local count,iP,own,BF=cC(list,me)
if br==0 and(whose=="me"or whose=="all"or builder==me)and forge.auto_clear~=nil then
local n,rows=forge.auto_clear(kind)
count=count+n
for _,t in ipairs(rows)do iP[#iP+1]=t end
end
if host and br==0 and whose~="me"then
OF.util.tell_all({ofp=forge.PACKET_CLEAR_MELTED,w=kind,b=builder=="all"and"*"or builder,
k=here or""})
end
local restored=0
if kind=="all"and br==0 and(whose=="me"or whose=="all")then
local left={}
for _,e in ipairs(forge.placed)do
if e.foreign and e.object~=nil then
if forge.restore(e)then restored=restored+1 end
else
left[#left+1]=e
end
end
if restored>0 then forge.placed=left end
end
if own or restored>0 then
aa()
aN()
end
forge.publish_moved()
forge.publish_sizes()
forge.publish_reach()
local away={}
if host then
fh(BF)
forge.stars_follow(here,iP)
if forge.keep_on()and here~=nil and keep.key==here then
local now=forge.keep_capture()
keep.text,keep.pending=now,nil
forge.keep_write(here,now)
end
if where=="every"then
local wb=builder=="me"and me or builder
for _,e in ipairs(forge.keep_list())do
if e.key~=here then
local kept,removed=il(forge.keep_read(e.key),kind,wb,me)
if#removed>0 then
forge.keep_write(e.key,table.concat(kept,";"),true)
away[e.key]=removed
forge.stars_follow(e.key,removed)
end
end
end
OF.util.tell_all({ofp=forge.PACKET_CLEAR_EVERY,w=kind,b=wb=="all"and"*"or wb})
end
end
local x2=gNetworkPlayers[0]
local step={here=here,level=x2~=nil and x2.currLevelNum or nil,
area=x2~=nil and x2.currAreaIndex or nil,rows=iP,away=away,
asker=br~=0 and forge.builder_of(br)or nil,serial=serial,n=count}
if br==0 then CL.undo=step else CL.byGuest[step.asker]=step end
CL.counts=nil
if br~=0 then return true,count end
if count==0 and restored==0 and next(away)==nil then
return true,OF.lang.t("Nothing of that kind to clear here")
end
return true,OF.lang.fill(count==1 and"@ piece taken down"or"@ pieces taken down",tostring(count))
end
function forge.keep_key_place(key)
if type(key)~="string"then return nil end
local area=tonumber(string.match(key,"a(%d+)$")or"")
if area==nil then return nil end
for _,e in ipairs(OF.LEVELS or{})do
if type(e.level)=="number"and forge.keep_key_for(e.level,area)==key then return e.level,area end
end
if OF.util.asks(OF.util,"custom_levels")then
for _,e in ipairs(OF.util.custom_levels())do
if type(e.level)=="number"and forge.keep_key_for(e.level,area)==key then return e.level,area end
end
end
return nil
end
local function eU(key)
local BG=OF.bonusstars
if BG==nil then return nil end
if key~=nil and key==forge.keep_here()then
local FA=gNetworkPlayers[0]
return BG.key_here(),FA~=nil and FA.currAreaIndex or 1
end
local level,area=forge.keep_key_place(key)
if level==nil then return nil end
return BG.vanilla_key(level),area
end
function forge.stars_follow(key,mC)
local BH=OF.bonusstars
if not OF.util.is_host()or BH==nil or type(BH.drop_stands)~="function"
or type(mC)~="table"or#mC==0 then
return 0
end
local stands={}
for _,row in ipairs(forge.keep_parse(table.concat(mC,";")))do
local k=forge.STAR_STANDS[row.key]
if k~=nil then stands[#stands+1]={k=k,x=row.x,z=row.z}end
end
if#stands==0 then return 0 end
local FB,area=eU(key)
if FB==nil then return 0 end
for _,J0 in ipairs(stands)do J0.area=area end
return BH.drop_stands(FB,stands)
end
function forge.stars_forget_build(key)
local BI=OF.bonusstars
if not OF.util.is_host()or BI==nil or type(BI.drop_forge)~="function"then return 0 end
local FD,area=eU(key)
if FD==nil then return 0 end
return BI.drop_forge(FD,area)
end
function forge.forget_build(key)
forge.stars_forget_build(key)
forge.keep_forget(key)
if OF.util.asks(OF.logic,"forget_room_wires")then OF.logic.forget_room_wires(key)end
return true
end
function forge.stars_here()
local x3=OF.bonusstars
if x3==nil or type(x3.forge_list)~="function"then return{},nil end
local BJ=x3.key_here()
if BJ==nil then return{},nil end
return x3.forge_list(BJ),BJ
end
function forge.star_remove(st)
local sS=OF.bonusstars
if sS==nil or type(st)~="table"then return false,"There is no such star here."end
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local vb=sS.key_here()
if vb==nil then return false,"No bonus star can stand here."end
local FC=OF.forgecoins
local stand=(FC~=nil and type(FC.stand_near)=="function")and FC.stand_near(st.k,st.x,st.z)or nil
if stand~=nil then
local entry=nil
for _,e in ipairs(forge.placed)do
if e.object==stand then entry=e break end
end
local host=OF.util.is_host()
if entry~=nil and not host and not forge.star_is_own(entry)and not OF.perms.is_cohost(0)then
entry=nil
end
if entry==nil and not host then
if not OF.perms.is_cohost(0)then
return false,"Only a co-host or the host takes out somebody else's star."
end
local id=math.floor(tonumber(stand.oSyncID)or 0)
local BK=gNetworkPlayers[0]
if id<4096 or BK==nil or not OF.util.asks(OF.net,"cohost_does")then
return false,"Only the host takes out that star."
end
local ok,why=OF.net.cohost_does(forge.STAR_OUT_ACTION,
(math.floor(id/4096)-1)*1000000+(BK.currLevelNum or 0)*100+(BK.currAreaIndex or 0),id)
if ok==false then return false,why end
sS.unplace_star(vb,st)
return true,OF.lang.fill("@ taken out",sS.name(vb,st.n or 0))
end
local key=entry~=nil and entry.key or nil
if key==nil then
for k,kind in pairs(forge.STAR_STANDS)do if kind==st.k then key=k end end
end
local t={o=stand,key=key,held=entry,size=entry~=nil and entry.size or nil,
builder=entry~=nil and entry.builder or nil}
if entry==nil then
local id=math.floor(tonumber(stand.oSyncID)or 0)
local g=keep.given[id]
if g~=nil and g.object==stand then t.given,t.builder=true,g.builder end
if id>=4096 then
local BL=OF.util.local_from_global(math.floor(id/4096)-1)
if BL~=nil and BL~=0 then t.seat=BL end
end
end
local _,_,_,BM=cC({t},forge.builder_of(0))
if host then fh(BM)end
end
sS.unplace_star(vb,st)
return true,OF.lang.fill("@ taken out",sS.name(vb,st.n or 0))
end
function forge.star_is_own(entry)
if entry==nil or entry.foreign or entry.object==nil then return false end
return entry.builder==nil or entry.builder==forge.builder_of(0)
end
function forge.star_whose(st)
local BN=OF.forgecoins
local stand=(BN~=nil and type(BN.stand_near)=="function")and BN.stand_near(st.k,st.x,st.z)or nil
if stand==nil then return"orphan"end
for _,e in ipairs(forge.placed)do
if e.object==stand then return forge.star_is_own(e)and"own"or"other"end
end
return"other"
end
forge.STAR_OUT_ACTION="forgestarout"
function forge.star_out_here(G3,x,y)
x,y=math.floor(tonumber(x)or 0),math.floor(tonumber(y)or 0)
local J1,l,a=math.floor(x/1000000),math.floor(x/100)%10000,x%100
local pV=OF.util.local_from_global(J1)
if pV==nil or y<=0 then return false,"That star's builder is not here."end
if pV==0 then
local BO=gNetworkPlayers[0]
if BO==nil or BO.currLevelNum~=l or BO.currAreaIndex~=a then
return false,"The host's own stand - the host takes it out where it stands."
end
local left={}
for _,e in ipairs(forge.placed)do
local o=e.object
if o~=nil and math.floor(tonumber(o.oSyncID)or 0)==y then
OF.spawner.take_down(o,e.key)
else
left[#left+1]=e
end
end
forge.placed=left
return true
end
OF.util.send_to_player(pV,{ofp=forge.PACKET_CLEAR_IDS,d=tostring(y),l=l,a=a})
return true
end
hook_event(HOOK_ON_MODS_LOADED,function()
if OF.util.asks(OF.net,"register_cohost_action")then
OF.net.register_cohost_action(forge.STAR_OUT_ACTION,"spawn_object",forge.star_out_here)
end
end,{group="FREE"})
function forge.reset_stars()
if not OF.util.is_host()then return false,"Only the host resets the Forge's stars."end
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local BS=OF.bonusstars
local before=0
if BS~=nil and type(BS.forge_list)=="function"then
for _,J2 in ipairs(BS.keys())do before=before+#BS.forge_list(J2)end
end
local ok,why=forge.clear_run("fstars","all","every")
if ok==false then return false,why end
if BS~=nil and type(BS.drop_forge)=="function"then BS.drop_forge(nil)end
return true,OF.lang.fill("The Forge's stars are reset: @ star(s) and their stands, in every level",
tostring(before))
end
function forge.clear_undo_size()
local u=CL.undo
if u==nil then return nil end
local n=#u.rows
for _,x4 in pairs(u.away)do n=n+#x4 end
return n
end
function forge.clear_undo(dA)
dA=dA or 0
if dA==0 and not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local u
if dA==0 then u=CL.undo else u=CL.byGuest[forge.builder_of(dA)]end
local here=forge.keep_here()
local BP=gNetworkPlayers[0]
local there=u~=nil and here==u.here and BP~=nil and BP.currLevelNum==u.level
and BP.currAreaIndex==u.area
if dA==0 and not OF.util.is_host()then
if u~=nil and not there then return false,"Go back to where you cleared to undo it."end
OF.util.send_to_host({ofp=forge.PACKET_CLEAR_UNDO,s=CL.serial})
end
if u==nil then return false,"Nothing to undo."end
if dA==0 then CL.undo=nil else CL.byGuest[u.asker]=nil end
CL.counts=nil
local back=0
if there then
CL.queue=CL.queue or{}
local present=OF.util.is_host()and forge.keep_on()and forge.keep_present()or{}
local me=forge.builder_of(0)
local g4={}
for _,row in ipairs(forge.keep_parse(table.concat(u.rows,";")))do
local sT=row.builder~=nil and row.builder~=me and present[row.builder]or nil
if sT~=nil and sT~=0 and forge.seat_builds(sT)then
g4[sT]=g4[sT]or{}
table.insert(g4[sT],row.text)
else
table.insert(CL.queue,row)
end
back=back+1
end
for J3,x5 in pairs(g4)do forge.keep_rows_out(J3,here,x5)end
elseif u.here~=nil and#u.rows>0 then
local text=forge.keep_read(u.here)
forge.keep_write(u.here,(text~=""and(text..";")or"")..table.concat(u.rows,";"),true)
back=back+#u.rows
end
for key,q4 in pairs(u.away)do
local text=forge.keep_read(key)
forge.keep_write(key,(text~=""and(text..";")or"")..table.concat(q4,";"),true)
back=back+#q4
end
if dA~=0 then return true end
return true,OF.lang.fill(back==1 and"@ piece comes back"or"@ pieces come back",tostring(back))
end
function forge.clear_tick()
local q=CL.queue
if q==nil then return end
local room=OF.util.asks(OF.spawner,"free")and OF.spawner.free()or#q
local pace=du()
local short=0
while#q>0 and pace>0 do
local row=table.remove(q,1)
if room<=0 then
short=short+1
elseif eG(row)~=nil then
room=room-1
end
pace=pace-1
end
if short>0 then
short=short+#q
CL.queue=nil
OF.notify.show("@ pieces did not fit back - the lobby is full","warn",5,tostring(short))
return
end
if#q==0 then
CL.queue=nil
forge.publish_sizes()
forge.publish_reach()
end
end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)
if type(data)~="table"then return end
if data.ofp==forge.PACKET_CLEAR_DO then
if not OF.util.is_host()then return end
local sU=OF.util.asked_by(data)
if sU==nil or sU==0 or not forge.seat_builds(sU)then return end
if forge.CLEAR_KIND_BY[data.w]==nil or data.k~=forge.keep_here()then return end
if not OF.groups.beside(sU)then return end
forge.clear_run(data.w,"me","here",sU,tonumber(data.s))
local b=forge.builder_of(sU)
if keep.reported[b]~=nil then
keep.reported[b]=il(table.concat(keep.reported[b],";"),data.w,b,b)
if forge.keep_on()and keep.key==data.k then
local now=forge.keep_capture()
keep.text,keep.pending=now,nil
forge.keep_write(data.k,now)
end
end
elseif data.ofp==forge.PACKET_CLEAR_UNDO then
if not OF.util.is_host()then return end
local vc=OF.util.asked_by(data)
if vc==nil or vc==0 or not forge.seat_builds(vc)then return end
local u=CL.byGuest[forge.builder_of(vc)]
if u==nil or u.serial~=tonumber(data.s)then return end
forge.clear_undo(vc)
elseif data.ofp==forge.PACKET_CLEAR_IDS then
if OF.util.is_host()or not OF.util.from_host(data)or type(data.d)~="string"then return end
local BQ=gNetworkPlayers[0]
if BQ==nil or tonumber(data.l)~=BQ.currLevelNum or tonumber(data.a)~=BQ.currAreaIndex then return end
local zt={}
for id in data.d:gmatch("%d+")do zt[tonumber(id)]=true end
local left,pW={},0
for _,e in ipairs(forge.placed)do
local o=e.object
if o~=nil and not e.foreign and o.activeFlags~=0 and zt[math.floor(tonumber(o.oSyncID)or 0)]then
if forge.held==o then forge.held,forge.heldKey=nil,nil end
OF.spawner.take_down(o,e.key)
pW=pW+1
else
left[#left+1]=e
end
end
if pW>0 then
forge.placed=left
aa()
aN()
forge.publish_sizes()
forge.publish_reach()
N.sent,N.pending=nil,nil
end
elseif data.ofp==forge.PACKET_CLEAR_MELTED then
if OF.util.is_host()or not OF.util.from_host(data)then return end
if forge.CLEAR_KIND_BY[data.w]==nil or forge.auto_clear==nil then return end
local me=forge.builder_of(0)
if(data.b~="*"and data.b~=me)or data.k~=(forge.keep_here()or"")then return end
if forge.auto_clear(data.w)>0 then N.sent,N.pending=nil,nil end
elseif data.ofp==forge.PACKET_CLEAR_EVERY then
if OF.util.is_host()or not OF.util.from_host(data)then return end
if forge.CLEAR_KIND_BY[data.w]==nil then return end
local me=forge.builder_of(0)
if data.b~="*"and data.b~=me then return end
local list=forge.clear_gather(data.w,"me")
local count=cC(list,me)
if forge.auto_clear~=nil then count=count+forge.auto_clear(data.w)end
if count>0 then
aa()
aN()
forge.publish_sizes()
forge.publish_reach()
N.sent,N.pending=nil,nil
OF.notify.show("The host cleared your pieces here","warn",4)
end
end
end,{group="FREE",lend="of_forge.lua"})
end
forge.clearWhose=forge.clearWhose or"all"
forge.clearWhere=forge.clearWhere or"here"
function forge.clear_whose_list()
local out={{key="me",name=OF.lang.t("Mine")}}
if not OF.util.is_host()then return out end
table.insert(out,1,{key="all",name=OF.lang.t("Everybody's")})
for FE=1,MAX_PLAYERS-1 do
local BR=gNetworkPlayers[FE]
if BR~=nil and BR.connected then
table.insert(out,{key=forge.builder_of(FE),name=tostring(BR.name or"?")})
end
end
table.insert(out,{key="level",name=OF.lang.t("The level's own")})
return out
end
local function ow()
local list=forge.clear_whose_list()
for i,w in ipairs(list)do
if w.key==forge.clearWhose then return w,i,list end
end
forge.clearWhose=list[1].key
return list[1],1,list
end
function forge.clear_page(panel)
local rows={}
local host=OF.util.is_host()
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Quick")),
OF.lang.t("the last clear back, your own pieces, the level's own you moved")))
local vd=forge.clear_undo_size()
table.insert(rows,panel.with_help(panel.with_right(panel.gated_row("spawn_object",
OF.lang.t("Undo the last clear"),255,255,255,
function()OF.util.report(forge.clear_undo())end),
vd~=nil and tostring(vd)or""),
OF.lang.t("everything the last clear took down, back where it stood")))
table.insert(rows,panel.with_help(panel.gated_confirm_row("spawn_object","forgeclearmine",
OF.lang.t("Take down my pieces here"),255,200,140,
function()OF.util.report(forge.clear_run("all","me","here"))end),
OF.lang.t("everything you built in this level, its kept copy too")))
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",
OF.lang.t("Bring back the level's own objects"),255,200,140,
function()forge.put_back_said()end),tostring(forge.borrowed_count())),
OF.lang.t("the level's own moved things go back in place")))
if OF.util.asks(OF.terrain,"repair_world")then
table.insert(rows,panel.with_help(panel.gated_confirm_row("terrain","forgeclearterrain",
OF.lang.t("Reset terrain modifications"),255,200,140,
function()OF.util.report(OF.terrain.repair_world())end),
OF.lang.t("every terraform edit and paint made outside a round, put back for everybody")))
end
local stars,FF=forge.stars_here()
table.insert(rows,panel.with_help(panel.with_right(panel.header_row(OF.lang.t("Forge stars")),
tostring(#stars)),OF.lang.t("the stars the Forge's stands hold in this level")))
if#stars==0 then
table.insert(rows,panel.label_row(OF.lang.t("No Forge star in this level")))
else
local items={}
local ox=host or OF.perms.is_cohost(0)
for _,f in ipairs(stars)do
local st=f.st
if ox or forge.star_whose(st)=="own"then
items[#items+1]=panel.with_right(panel.gated_confirm_row("spawn_object","forgestar"..f.n,
OF.lang.fill("Take out @",OF.bonusstars.name(FF,f.n)),255,200,140,
function()OF.util.report(forge.star_remove(st))end),
(st.act or 0)>0 and OF.lang.fill("act @",tostring(st.act))or"")
end
end
if#items==0 then
table.insert(rows,panel.label_row(OF.lang.t("No Forge star of yours in this level")))
else
table.insert(rows,panel.with_help(panel.with_tone(panel.pop_row(OF.lang.t("Take out one star..."),items),
"danger"),OF.lang.t(ox and"one of this level's Forge stars, with its stand"
or"one of your own Forge stars here, with its stand - a co-host takes out anybody's")))
end
end
local whose,at,list=ow()
local level=whose.key=="level"
if not host or level then forge.clearWhere="here"end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Clear by kind")),
OF.lang.t("pick whose and where, then the kind of thing")))
if host then
local jY=panel.picker_row(panel.gated_row("spawn_object",
OF.lang.t("Whose"),255,255,255,function()
local FG=list[(at%#list)+1]
forge.clearWhose=FG.key
if panel.rebuild~=nil then panel.rebuild()end
end),whose.name,whose.key~="all")
if type(panel.pop_row)=="function"and#list>1 then
local items={}
for _,one in ipairs(list)do
local key=one.key
items[#items+1]=panel.gated_row("spawn_object",one.name,255,255,255,function()
forge.clearWhose=key
if panel.rebuild~=nil then panel.rebuild()end
end)
end
local zv=panel.pop_row(OF.lang.t("Whose..."),items)
zv.key="forgeclear:whose"
jY=panel.with_right(zv,whose.name)
end
table.insert(rows,panel.with_help(jY,
OF.lang.t("whose pieces this clears - all, only your own, one player's, or what was here from the start")))
if not level then
local every=forge.clearWhere=="every"
table.insert(rows,panel.with_help(panel.picker_row(panel.gated_row("spawn_object",
OF.lang.t("Where"),255,255,255,function()
forge.clearWhere=every and"here"or"every"
if panel.rebuild~=nil then panel.rebuild()end
end),OF.lang.t(every and"Every level"or"This level"),every),
OF.lang.t("right here and its kept copy, or every kept build too")))
end
else
table.insert(rows,panel.label_row(OF.lang.t("Your own pieces - the host clears anybody else's")))
end
local counts=forge.clear_counts(whose.key)
local c8={}
for _,k in ipairs(forge.CLEAR_KINDS)do
local n=counts[k.key]or 0
local kind,J4,where=k.key,whose.key,forge.clearWhere
local name=OF.lang.t(level and kind=="all"and"Clear every kind the arena sweeps"or k.row)
if level and n==0 then
if kind~="blocks"and kind~="decor"then
table.insert(kind=="all"and rows or c8,panel.with_right(panel.label_row(name),"0"))
end
else
table.insert(kind=="all"and rows or c8,panel.with_right(panel.gated_confirm_row("spawn_object",
"forgeclk"..kind,name,255,200,140,
function()OF.util.report(forge.clear_run(kind,J4,where))end),
(where=="every"and not level)and OF.lang.fill("@ here",tostring(n))or tostring(n)))
end
end
if#c8>1 then
table.insert(rows,panel.with_help(panel.with_tone(panel.pop_row(OF.lang.t("Clear one kind..."),c8),
"danger"),OF.lang.t("one kind of piece, whose and where as set above")))
else
for _,r in ipairs(c8)do table.insert(rows,r)end
end
if OF.util.asks(OF.arena,"sweep_rows")then
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("The level's own, kept away")),
OF.lang.t("whole kinds of the level's cast out on every screen; back on reload")))
OF.arena.sweep_rows(panel,rows)
end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Every level (host)")),
OF.lang.t("what the host keeps for every level, and the presses that reach all of them")))
if host then
table.insert(rows,panel.with_help(panel.with_right(panel.row(
OF.lang.t("Builds in every level..."),255,255,255,
function()panel.go("forgekept")end),tostring(#forge.keep_list())),
OF.lang.t("every course: pieces, space left, forget one")))
end
local x6={
{"forgeeverybuild","Take down every level's build",function()return OF.fresh.forge_every()end,
"every piece in every level, its Forge stars and the dug and raised ground - Undo the last clear brings the pieces back"},
{"forgeeveryenemy","Take down every enemy placed",function()return OF.fresh.clear_spawned()end,
"every enemy, boss, monster and ghost placed, in every level"},
{"forgeresetstars","Reset the Forge's stars",forge.reset_stars,
"every Forge star and its stand, all levels - the rest of every build stays - press twice"},
{"forgeresetall","Reset Forge everywhere",forge.reset_everywhere,
"every piece, kept build, wire and Forge star, all levels - nothing to undo - press twice"},
}
if host then
local items={}
for _,e in ipairs(x6)do
local x7=e[3]
items[#items+1]=panel.with_help(panel.gated_confirm_row("spawn_object",e[1],OF.lang.t(e[2]),
255,140,90,function()OF.util.report(x7())end),OF.lang.t(e[4]))
end
table.insert(rows,panel.with_help(panel.with_tone(panel.pop_row(OF.lang.t("Every level..."),items),
"danger"),OF.lang.t("take down every level's build or every enemy placed, reset the Forge's stars, or the Forge everywhere")))
else
local built=panel.label_row(OF.lang.t("Every level...").."   "..OF.lang.t("(host only)"))
built.hostOnly=true
table.insert(rows,panel.with_help(built,OF.lang.t("take down every level's build or every enemy placed, "
.."reset the Forge's stars, or the Forge everywhere - the host's")))
end
table.insert(rows,panel.back_row())
return rows
end
end
do
function forge.seat_builds(FH)
if FH==nil then return false end
if not OF.util.asks(OF.perms,"tier")or not OF.util.asks(OF.perms,"required")then return false end
return OF.perms.tier(FH)>=OF.perms.required("spawn_object")
end
forge.FLAG_UNFURL=8
forge.FLAG_WAVE=12
forge.FLAG_STEP=2
local dR=nil
function forge.flag_colour()
local x8=gNetworkPlayers[0]
local get=rawget(_G,"network_player_get_override_palette_color_channel")
if x8~=nil and type(get)=="function"and CAP~=nil then
local ok,r=pcall(get,x8,CAP,0)
local FI,g=pcall(get,x8,CAP,1)
local FJ,b=pcall(get,x8,CAP,2)
if ok and FI and FJ and type(r)=="number"then return r,g,b end
end
return OF.util.player_color(0)
end
function forge.flag_paint()
local r,g,b=forge.flag_colour()
local key=(r or 0)*65536+(g or 0)*256+(b or 0)
if dR==key then return false end
local FK=OF.util.optional("gfx_get_from_name",nil,"of_ckflag_cloth_mat")
local cmd=FK~=nil and OF.util.optional("gfx_get_command",nil,FK,3)or nil
if cmd==nil then return false end
if not pcall(gfx_set_command,cmd,"gsDPSetEnvColor(%i, %i, %i, %i)",r,g,b,255)then return false end
dR=key
return true
end
function forge.flag_case(age,seed)
if age==nil then return 0 end
local step=math.floor(age/forge.FLAG_STEP)
if step<forge.FLAG_UNFURL then return 1+step end
return 1+forge.FLAG_UNFURL+((step-forge.FLAG_UNFURL+(seed or 0))%forge.FLAG_WAVE)
end
hook_event(HOOK_ON_LEVEL_INIT,function()dR=nil end,{group="FREE",lend="of_forge.lua"})
end
local function jZ(m)
local q5=d7(m)
local FL,FM=sins(q5),coss(q5)
if math.abs(FL)>=math.abs(FM)then
return(FL>=0)and 1 or-1,0
end
return 0,(FM>=0)and 1 or-1
end
local function dB(placed,wanted,full)
if placed==0 then
if full>0 then return false,"Those cells all have blocks in them."end
return false,"Nothing was placed."
end
if placed>=wanted then return true,placed,wanted end
if full>0 then
return true,placed,wanted,
"Laid "..placed.." of "..wanted.." - "
..full.." of those cells were already full."
end
return true,placed,wanted,
"Laid "..placed.." of "..wanted.." - the rest could not go here."
end
local function c9(m)
if not OF.perms.can("spawn_object")then
return nil,"Your rank cannot do that."
end
local key=forge.build_place_key()
if key==nil then return nil,"This build has no blocks to build with."end
local x,y,z=forge.cell_cursor(m)
if x==nil then return nil end
local FN,FO=jZ(m)
return{key=key,x=x,y=y,z=z,cell=ad(),
fx=FN,fz=FO,sx=FO,sz=-FN,yaw=forge.build_yaw()}
end
c0=function(count)
local m=gMarioStates[0]
if m==nil then return false end
local at,why=c9(m)
if at==nil then return false,why end
count=OF.util.clamp(math.floor(tonumber(count)or 5),2,bR)
local placed,full=0,0
ah()
for step=0,count-1 do
local ok,BT=bC(at.key,
at.x+at.fx*step*at.cell,at.y,
at.z+at.fz*step*at.cell,at.yaw)
if ok then placed=placed+1
elseif BT=="full"then full=full+1 end
end
aw()
if placed>0 then
forge.publish_reach()
OF.sounds.ui("select",OF.sounds.PICK)
else
OF.sounds.ui("back",OF.sounds.BACK)
end
return dB(placed,count,full)
end
cE=function(side,ve)
local m=gMarioStates[0]
if m==nil then return false end
local at,why=c9(m)
if at==nil then return false,why end
side=OF.util.clamp(math.floor(tonumber(side)or ek),2,ek)
local wanted=side*side
local middle=math.ceil(side/2)
local placed,full=0,0
ah()
for row=1,side do
for col=1,side do
local off=col-middle
local BU=at.x+at.sx*off*at.cell
local FP=at.y
local BV=at.z+at.sz*off*at.cell
if ve then
FP=at.y+(row-1)*at.cell
else
BU=BU+at.fx*(row-1)*at.cell
BV=BV+at.fz*(row-1)*at.cell
end
local ok,BW=bC(at.key,BU,FP,BV,at.yaw)
if ok then placed=placed+1
elseif BW=="full"then full=full+1 end
end
end
aw()
if placed>0 then
forge.publish_reach()
OF.sounds.ui("select",OF.sounds.PICK)
else
OF.sounds.ui("back",OF.sounds.BACK)
end
return dB(placed,wanted,full)
end
local cv={parent=nil,list={}}
local function pX(child)
for _,q6 in ipairs(cv.list)do
if q6.object==child then return q6 end
end
return nil
end
local function oy(object)
return tonumber(object.oFaceAngleYaw)or 0
end
local function iA(cw,key)
local kinds=OF.util.asks(OF.spawner,"followers")
and OF.spawner.followers(key)or nil
if cv.parent~=cw then cv={parent=cw,list={}}end
if kinds==nil or OF.util.binding("obj_get_first_with_behavior_id")==nil then
return
end
local yaw=oy(cw)
local c,s=coss(yaw),sins(yaw)
for _,bhv in ipairs(kinds)do
local child=obj_get_first_with_behavior_id(bhv)
local guard=0
while child~=nil and guard<ay do
if child.parentObj==cw and child~=cw
and child.activeFlags~=0 and pX(child)==nil then
local dx=child.oPosX-cw.oPosX
local dz=child.oPosZ-cw.oPosZ
table.insert(cv.list,{
object=child,
x=dx*c-dz*s,
y=child.oPosY-cw.oPosY,
z=dx*s+dz*c,
yaw=(tonumber(child.oMoveAngleYaw)or 0)-yaw,
})
end
child=obj_get_next_with_same_behavior_id(child)
guard=guard+1
end
end
end
local function j_(fi)
if cv.parent~=fi then return end
local yaw=oy(fi)
local c,s=coss(yaw),sins(yaw)
local q7={}
for _,dC in ipairs(cv.list)do
local child=dC.object
if child~=nil and child.activeFlags~=0 then
child.oPosX=fi.oPosX+dC.x*c+dC.z*s
child.oPosY=fi.oPosY+dC.y
child.oPosZ=fi.oPosZ-dC.x*s+dC.z*c
child.oHomeX,child.oHomeY,child.oHomeZ=
child.oPosX,child.oPosY,child.oPosZ
local fj=(yaw+dC.yaw)%0x10000
if fj>=0x8000 then fj=fj-0x10000 end
child.oMoveAngleYaw=fj
child.oFaceAngleYaw=fj
OF.spawner.wake(child)
obj_update_gfx_pos_and_angle(child)
table.insert(q7,dC)
end
end
cv.list=q7
end
forge.riders=function()return cv end
local function j0()
if forge.held==nil then return end
local m=gMarioStates[0]
if m==nil then return end
if forge.held.activeFlags==0 then
forge.held=nil
forge.heldKey=nil
return
end
iA(forge.held,forge.heldKey)
local x,y,z=ax(m,forge.sideways)
x,y,z=forge.grounded_xyz(forge.heldKey,x,y,z,m)
x,y,z=forge.snap_xyz(forge.heldKey,x,y,z)
if OF.util.lean_frame(m.playerIndex or 0)~=nil then
local J5,J6,J7=OF.util.lean_vec(m.playerIndex or 0,0,forge.heldLift or 0,0)
x,y,z=x+J5,y+J6,z+J7
else
y=y+(forge.heldLift or 0)
end
forge.held.oPosX=x
forge.held.oPosY=y
forge.held.oPosZ=z
OF.spawner.wake(forge.held)
forge.held.oHomeX=x
forge.held.oHomeY=y
forge.held.oHomeZ=z
if not forge.foreign_held()then aK(forge.held,forge.size)end
obj_update_gfx_pos_and_angle(forge.held)
j_(forge.held)
end
hook_event(HOOK_UPDATE,j0,{group="FREE",lend="of_forge.lua"})
local dD=0
hook_event(HOOK_UPDATE,function()
dD=dD+1
if dD<15 then return end
dD=0
forge.apply_published()
forge.apply_reach()
forge.apply_moved()
if OF.forgelook~=nil and type(OF.forgelook.apply)=="function"then OF.forgelook.apply()end
if OF.util.asks(OF.forgetint,"apply")then OF.forgetint.apply()end
end,{group="FREE",lend="of_forge.lua"})
forge.mouse_aim_on=true
forge.mouseAim=nil
forge.MOUSE_REACH=5000
forge.MOUSE_LIFT_FROM=80
function forge.set_mouse_aim(on)
forge.mouse_aim_on=on==true
if not forge.mouse_aim_on then forge.mouseAim=nil end
return true
end
forge.MOUSE_AIMS={"pointer","crosshair"}
forge.MOUSE_AIM_NAMES={pointer="a free pointer",crosshair="the crosshair"}
forge.mouse_aim_mode="pointer"
forge.ORBIT_PX=8
forge.orbit={down=false,fromX=nil,fromY=nil,dragging=false,clicked=false}
function forge.set_mouse_aim_mode(mode)
if forge.MOUSE_AIM_NAMES[mode]==nil then return false,"No such setting."end
forge.mouse_aim_mode=mode
return true
end
function forge.pointer_mode()
return forge.open==true and forge.mouse_aim_on==true
and forge.mouse_aim_mode=="pointer"and forge.mouse_driving()
and not forge.screen_over()
end
forge.ORBIT_HOLDER="forgeorbit"
function forge.orbit_lend()
if OF.util.optional("camera_config_is_free_cam_enabled",true)==false then
OF.util.lend_free_cam_on(forge.ORBIT_HOLDER)
end
OF.util.lend_setting("cam.mouse",forge.ORBIT_HOLDER,"camera_config_is_mouse_look_enabled",
"camera_config_enable_mouse_look",true)
end
function forge.orbit_return()
OF.util.return_setting("cam.mouse",forge.ORBIT_HOLDER)
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(forge.ORBIT_HOLDER)end
end
function forge.mouse_hold_update()
local o=forge.orbit
local ln=forge.pointer_mode()
local down=math.floor(tonumber(OF.util.optional("djui_hud_get_mouse_buttons_down",0))or 0)
local sV=math.floor(tonumber(OF.util.optional("djui_hud_get_mouse_buttons_pressed",0))or 0)
local mid=M_MOUSE_BUTTON~=nil and OF.util.has_flag(down,M_MOUSE_BUTTON)
local FQ=M_MOUSE_BUTTON~=nil and OF.util.has_flag(sV,M_MOUSE_BUTTON)and not mid
o.clicked=false
if ln and mid then
local x=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))
local y=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))
if not o.down then
o.down,o.dragging,o.fromX,o.fromY=true,false,x,y
elseif not o.dragging and x~=nil and o.fromX~=nil
and math.abs(x-o.fromX)+math.abs(y-(o.fromY or y))>=forge.ORBIT_PX then
o.dragging=true
forge.orbit_lend()
end
else
if o.down and not o.dragging then o.clicked=true end
if FQ then o.clicked=true end
if o.dragging then forge.orbit_return()end
o.down,o.dragging,o.fromX,o.fromY=false,false,nil,nil
end
local hold=ln and not o.dragging
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("forgeaim",hold)end
return hold
end
function forge.mouse_release()
local o=forge.orbit
if o.dragging then forge.orbit_return()end
o.down,o.dragging,o.fromX,o.fromY,o.clicked=false,false,nil,nil,false
if OF.util.asks(OF.input,"holds_mouse")and OF.input.holds_mouse("forgeaim")then
OF.input.hold_mouse("forgeaim",false)
end
return true
end
function forge.mouse_driving()
local input=OF.input
if input==nil then return false end
if type(input.mouse_driving)=="function"and input.mouse_driving()==true then return true end
return type(input.kbm)=="table"and input.kbm.seen==true
end
function forge.pointer()
if djui_hud_set_resolution~=nil and RESOLUTION_DJUI~=nil then
djui_hud_set_resolution(RESOLUTION_DJUI)
end
local width=OF.util.optional("djui_hud_get_screen_width",nil)
local height=OF.util.optional("djui_hud_get_screen_height",nil)
if type(width)~="number"or type(height)~="number"or width<=0 or height<=0 then
return nil
end
local vf=OF.util.optional("djui_hud_is_mouse_locked",false)==true
or OF.util.optional("camera_config_is_mouse_look_enabled",false)==true
if vf then return width*0.5,height*0.5,width,height,true end
local x=OF.util.optional("djui_hud_get_mouse_x",nil)
local y=OF.util.optional("djui_hud_get_mouse_y",nil)
if type(x)~="number"or type(y)~="number"then return nil end
return x,y,width,height,false
end
function forge.screen_ray(J8,J9,width,height)
local g5=gLakituState
if g5==nil or g5.pos==nil or g5.focus==nil then return nil end
local FR,py,FS=g5.pos.x,g5.pos.y,g5.pos.z
local pY,pZ,p_=g5.focus.x-FR,g5.focus.y-py,g5.focus.z-FS
local q8=math.sqrt(pY*pY+pZ*pZ+p_*p_)
if q8<0.001 then return nil end
pY,pZ,p_=pY/q8,pZ/q8,p_/q8
local oz,oA=-p_,pY
local x9=math.sqrt(oz*oz+oA*oA)
if x9<0.001 then oz,oA,x9=1,0,1 end
oz,oA=oz/x9,oA/x9
local Ka,Kb,Kc=-oA*pZ,oA*pY-oz*p_,oz*pZ
local mD=OF.util.optional("djui_hud_get_fov_coeff",nil)
if type(mD)~="number"then
local FT=tonumber(OF.util.optional("get_current_fov",45))or 45
mD=math.tan(45*math.pi/360)/math.tan(FT*math.pi/360)*1.13
end
local scale=256*(height/240)*mD
local FU=(J8-width*0.5)/scale
local BX=(height*0.5-J9)/scale
local dx,dy,dz=pY+oz*FU+Ka*BX,pZ+Kb*BX,p_+oA*FU+Kc*BX
local BY=math.sqrt(dx*dx+dy*dy+dz*dz)
return FR,py,FS,dx/BY,dy/BY,dz/BY
end
function forge.update_mouse_aim(m)
forge.mouseAim=nil
forge.mouseRay=nil
if not forge.mouse_aim_on or not forge.open or m==nil then return nil end
if not forge.mouse_driving()then return nil end
if collision_find_surface_on_ray==nil then return nil end
local FV,Kd,width,height=forge.pointer()
if FV==nil then return nil end
local sW,vg,vh,dx,dy,dz=forge.screen_ray(FV,Kd,width,height)
if sW==nil then return nil end
forge.mouseRay={sW,vg,vh,dx,dy,dz}
local reach=forge.MOUSE_REACH
if forge.build_live()then
local eJ=forge.ray_past_things(sW,vg,vh,dx*reach,dy*reach,dz*reach)
local pick=forge.aim_pick(sW,vg,vh,dx,dy,dz,reach,eJ,forge.mousePrev)
if type(pick)~="table"and eJ~=nil then
local hI=eJ.surface
local n=hI.normal
local ya,yb,yc=n.x or 0,n.y or 0,n.z or 0
if ya*dx+yb*dy+yc*dz>0 then ya,yb,yc=-ya,-yb,-yc end
local object=hI.object
if pick==false then object=nil end
pick=forge.face_snap(eJ.hitPos.x,eJ.hitPos.y,eJ.hitPos.z,ya,yb,yc,object,forge.mousePrev)
if pick~=nil then
pick.x,pick.y,pick.z=eJ.hitPos.x+pick.nx*2,eJ.hitPos.y+pick.ny*2,eJ.hitPos.z+pick.nz*2
pick.surface=hI
end
end
if type(pick)~="table"then
forge.mousePrev=nil
return nil
end
forge.mouseAim,forge.mousePrev=pick,pick
return pick
end
for _=1,4 do
local gz=collision_find_surface_on_ray(sW,vg,vh,dx*reach,dy*reach,dz*reach)
if gz==nil or gz.surface==nil or gz.surface.normal==nil then return nil end
local sX,sY,sZ=gz.hitPos.x,gz.hitPos.y,gz.hitPos.z
local cQ=gz.surface
if forge.held~=nil and cQ.object~=nil and cQ.object==forge.held then
sW,vg,vh=sX+dx*4,sY+dy*4,sZ+dz*4
else
local n=cQ.normal
local nx,ny,nz=n.x or 0,n.y or 0,n.z or 0
if nx*dx+ny*dy+nz*dz>0 then nx,ny,nz=-nx,-ny,-nz end
if forge.build_live()then
local pick=forge.face_snap(sX,sY,sZ,nx,ny,nz,cQ.object,forge.mousePrev)
if pick~=nil then
pick.x,pick.y,pick.z=sX+pick.nx*2,sY+pick.ny*2,sZ+pick.nz*2
pick.surface=cQ
forge.mouseAim,forge.mousePrev=pick,pick
return pick
end
end
nx,ny,nz=forge.dominant_axis(nx,ny,nz)
local lift=0
local cell=((OF.spawner or{}).BUILD_CELL)or 200
local half=cell*0.5
local Ke,py,Kf=sX+nx*half,sY+ny*half,sZ+nz*half
local bx,by,Kg=sX-nx*half,sY-ny*half,sZ-nz*half
forge.mouseAim={
x=sX+nx*2,y=sY+ny*2+lift,z=sZ+nz*2,
nx=nx,ny=ny,nz=nz,
cx=forge.cell_at(forge.cell_of(Ke)),
cy=math.floor(py/cell)*cell,
cz=forge.cell_at(forge.cell_of(Kf)),
hx=forge.cell_at(forge.cell_of(bx)),
hy=math.floor(by/cell)*cell,
hz=forge.cell_at(forge.cell_of(Kg)),
object=cQ.object,
}
return forge.mouseAim
end
end
return nil
end
forge.clickTaken=false
forge.barRects={}
forge.barPool={}
forge.wheelRects=nil
local function fP(r,x,y)
return r~=nil and x>=r.x and x<=r.x+r.w and y>=r.y and y<=r.y+r.h
end
function forge.ui_under(x,y)
if x==nil or y==nil then return nil end
local yd=OF.panel~=nil and OF.panel.badgeRect or nil
if fP(yd,x,y)then return{kind="badge"}end
if forge.wheelOpen and forge.wheelRects~=nil then
for i,r in ipairs(forge.wheelRects.plates or{})do
if fP(r,x,y)then return{kind="plate",family=i}end
end
for _,r in ipairs(forge.wheelRects.tiles or{})do
if fP(r,x,y)then return{kind="tile",shape=r.shape}end
end
return{kind="wheel"}
end
for _,r in ipairs(forge.barRects or{})do
if fP(r,x,y)then return{kind="slot",page=r.page,slot=r.slot}end
end
return nil
end
function forge.ui_click(m)
if not forge.mouse_driving()then return false end
local s0=math.floor(tonumber(OF.util.optional("djui_hud_get_mouse_buttons_pressed",0))or 0)
if L_MOUSE_BUTTON==nil or not OF.util.has_flag(s0,L_MOUSE_BUTTON)then return false end
local Kh,Ki=forge.pointer()
local gb=forge.ui_under(Kh,Ki)
if gb==nil then return false end
if gb.kind=="slot"then
if gb.page~=forge.inventory then forge.select_inventory(gb.page)end
OF.util.report(forge.choose_slot(gb.slot))
elseif gb.kind=="plate"then
OF.util.report(forge.build_family_point(gb.family))
elseif gb.kind=="tile"and gb.shape~=nil then
OF.util.report(forge.build_shape_set(gb.shape))
end
return true
end
function forge.build_shape_set(shape)
for _=1,24 do
local now=forge.build_shape()
if now==shape then return true end
local f,at=forge.shape_family(now)
local _,want=forge.shape_family(shape)
if f==nil or want==nil or at==nil then return false end
local ok,why=forge.build_shape_by(want>at and 1 or-1)
if not ok then return false,why end
if forge.build_shape()==now then return false end
end
return forge.build_shape()==shape
end
function forge.mouse_buttons(m,input,g6,fQ)
if m==nil or not forge.mouse_aim_on or not forge.mouse_driving()then return false end
local did=false
local iQ=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
local fR=math.floor(tonumber(OF.util.optional("djui_hud_get_mouse_buttons_pressed",0))or 0)
local down=math.floor(tonumber(OF.util.optional("djui_hud_get_mouse_buttons_down",0))or 0)
local building=forge.build_live()and forge.held==nil
if forge.gizmo_mouse(m)then
forge.clickTaken=true
return true
end
if forge.ui_click(m)then
forge.clickTaken=true
return true
end
if forge.wheelOpen and L_MOUSE_BUTTON~=nil and OF.util.has_flag(down,L_MOUSE_BUTTON)then
forge.clickTaken=true
end
if forge.held==nil and forge.path_mouse(m,iQ,fR)then
if R_MOUSE_BUTTON~=nil and OF.util.has_flag(down,R_MOUSE_BUTTON)then
OF.input.take(m,A_BUTTON)
end
return true
end
if forge.held==nil and forge.current_tool()=="aids"and type(forge.aids_mouse)=="function"
and forge.aids_mouse(m,iQ,fR,down,g6,fQ)then
return true
end
if iQ~=0 then
local step=iQ>0 and-1 or 1
if building then
if forge.wheelOpen then OF.util.report(forge.build_shape_by(step))
elseif g6 and fQ then OF.util.report(forge.set_brush(forge.brush+(step>0 and 1 or-1)))
elseif g6 then OF.util.report(forge.build_material_by(step))
elseif fQ then OF.util.report(forge.build_turn_by(step))
else forge.step_hotbar(step)end
elseif forge.held==nil and forge.aiming_kind()and fQ then
forge.aimTurn=forge.turned_yaw(forge.aimTurn or 0,step,1)
elseif forge.held==nil and forge.aiming_kind()and g6 then
local wanted=forge.size-step
if wanted>=1 and wanted<=forge.size_count()then OF.util.report(forge.set_size(wanted))end
elseif forge.held==nil then
forge.step_hotbar(step)
elseif not forge.foreign_held()then
if fQ then
OF.spawner.face(forge.held,forge.turned_yaw(forge.held.oFaceAngleYaw or 0,step,1))
else
local wanted=forge.size-step
if wanted>=1 and wanted<=forge.size_count()then OF.util.report(forge.set_size(wanted))end
end
end
did=true
end
local middle=forge.mouse_aim_mode=="pointer"and forge.orbit.clicked
or(forge.mouse_aim_mode~="pointer"and M_MOUSE_BUTTON~=nil
and OF.util.has_flag(fR,M_MOUSE_BUTTON))
if middle then
if building and g6 and not fQ then
OF.util.report(forge.build_flip_toggle())
elseif forge.held==nil then
OF.util.report(forge.y_pick(m))
end
did=true
end
if R_MOUSE_BUTTON~=nil and(building or forge.current_tool()=="things")then
if OF.util.has_flag(fR,R_MOUSE_BUTTON)then
OF.util.report(forge.take_pointed(m))
did=true
end
if OF.util.has_flag(down,R_MOUSE_BUTTON)then OF.input.take(m,A_BUTTON)end
end
return did
end
function forge.take_aimed(m)
if m==nil then return false end
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local object,entry=forge.sighted(m,true)
if object==nil then return false,"Nothing at the cursor to take out."end
if entry==nil then return false,"That one is the level's - B picks it up to move it."end
if not forge.grab(object)or forge.held~=object then return false end
return forge.delete_held()
end
function forge.eye_distance(x,y,z)
local oB=gLakituState
if oB==nil or oB.pos==nil or x==nil then return 0 end
local dx,dy,dz=x-oB.pos.x,y-oB.pos.y,z-oB.pos.z
return dx*dx+dy*dy+dz*dz
end
function forge.pointed_block(m)
if forge.build_count()==0 or m==nil then return nil end
local fl=forge.mouseAim or forge.padAim
local x,y,z,BZ,py,B_
if fl~=nil and fl.hx~=nil then
x,y,z=fl.hx,fl.hy,fl.hz
BZ,py,B_=fl.x or fl.hx,fl.y or fl.hy,fl.z or fl.hz
elseif not forge.mouse_driving()then
x,y,z=forge.cell_cursor(m)
BZ,py,B_=x,y,z
end
if x==nil then return nil end
local o=forge.cell_here(x,y,z)
if o==nil then return nil end
return{object=o,x=x,y=y,z=z,d=forge.eye_distance(BZ,py,B_)}
end
function forge.ray_thing(j1)
if j1==nil then return nil end
local Kj,Kk,Kl,dx,dy,dz=j1[1],j1[2],j1[3],j1[4],j1[5],j1[6]
local best,q9=nil,math.huge
for _,entry in ipairs(forge.placed)do
local o=entry.object
if o~=nil and o.activeFlags~=0 then
local h=math.max(40,tonumber(o.hitboxHeight)or 0)
local FW,FX,FY=o.oPosX-Kj,o.oPosY+h*0.5-Kk,o.oPosZ-Kl
local t=FW*dx+FX*dy+FY*dz
if t>0 and t<forge.MOUSE_REACH and t<q9 then
local FZ,py,F_=FW-dx*t,FX-dy*t,FY-dz*t
local reach=math.max(70,tonumber(o.hitboxRadius)or 0,h*0.5)
if FZ*FZ+py*py+F_*F_<=reach*reach then best,q9=entry,t end
end
end
end
if best==nil then return nil end
return best.object,best
end
function forge.take_pointed(m)
if m==nil then return false end
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if forge.held~=nil then
if forge.foreign_held()then return false end
return forge.delete_held()
end
if forge.build_live()and forge.build_tool=="stretch"then return forge.build_take()end
local block=forge.pointed_block(m)
local thing,entry=forge.sighted(m,true)
if thing==nil and forge.mouse_driving()then thing,entry=forge.ray_thing(forge.mouseRay)end
forge.lastTakeAt=forge.aim_spot(m)
if thing~=nil and block~=nil and thing==block.object then thing=nil end
if thing~=nil and block~=nil then
local Km=forge.eye_distance(thing.oPosX,thing.oPosY,thing.oPosZ)
if block.d<=Km then thing=nil else block=nil end
end
forge.lastTake=block~=nil and"block"or(thing~=nil and"thing"or"none")
if block~=nil then return forge.build_take_at(block.x,block.y,block.z)end
if thing==nil then
OF.sounds.ui("back",OF.sounds.BACK)
return false,"Nothing at the cursor to take out."
end
if entry==nil then return false,"That one is the level's - B picks it up to move it."end
if not aH(thing)and forge.own_piece(entry)then
return forge.take_out_own(thing,entry.key)
end
if not forge.grab(thing)or forge.held~=thing then return false end
return forge.delete_held()
end
function forge.cursor_hidden()
if forge.wheelOpen or forge.toolWheelOpen then return true end
if OF.util.asks(OF.emotes,"showing")and OF.emotes.showing()then return true end
local mE=OF.spray
if mE~=nil and type(mE.wheel)=="table"and(mE.wheel.phase or 0)>0 then
return true
end
return false
end
function forge.draw_pointer()
if not(forge.mouse_aim_on and forge.mouse_driving())then return false end
local x,y=forge.pointer()
if x==nil then return false end
local gold=OF.util.gold()
OF.util.rect(x-9,y-1,7,3,gold.r,gold.g,gold.b,230)
OF.util.rect(x+3,y-1,7,3,gold.r,gold.g,gold.b,230)
OF.util.rect(x-1,y-9,3,7,gold.r,gold.g,gold.b,230)
OF.util.rect(x-1,y+3,3,7,gold.r,gold.g,gold.b,230)
return true
end
local bV=false
local db={
{mod=L_TRIG,mod2=R_TRIG,button=B_BUTTON,legend="L+R+B: put it back",
run=function()
local ok,placed,wanted,short,kind=forge.redo()
if not ok then
OF.util.report(false,placed)
elseif kind=="terrain"then
OF.notify.show("Ground stroke put again","good",2)
elseif kind=="delete"then
OF.notify.show("Took @ object(s) down again","good",3,placed)
elseif kind=="melt"then
OF.notify.show("Melting @ into the level again","good",3,placed)
elseif short~=nil then
OF.notify.show(short,"warn",5)
else
OF.notify.show("Put back @ object(s)","good",3,placed)
end
end},
{mod=L_TRIG,mod2=R_TRIG,button=Z_TRIG,legend="L+R+Z: mark a box",
run=function()OF.util.report(forge.select_toggle())end},
{mod=L_TRIG,button=Z_TRIG,legend="L+Z: one to the left",
run=function()
bV=true
forge.step_inventory(-1)
end},
{mod=L_TRIG,button=B_BUTTON,legend="L+B: take back the last",
run=function()
local ok,what,taken,kind,short=forge.undo()
if not ok then
OF.util.report(false,what)
elseif kind=="terrain"then
OF.notify.show("Ground stroke taken back","good",2)
elseif kind=="restore"then
if short~=nil then
OF.notify.show(short,"warn",5)
else
OF.notify.show("Brought @ object(s) back","good",3,taken)
end
elseif(taken or 1)>1 then
OF.notify.show("Took back @ of the last stamp","good",3,taken)
end
end},
{mod=R_TRIG,button=B_BUTTON,legend="R+B: take it out",
run=function()
OF.util.report(forge.take_pointed(gMarioStates[0]))
end},
{mod=R_TRIG,button=Y_BUTTON,legend="R+Y: take out",
run=function()end},
{mod=R_TRIG,button=A_BUTTON,legend="R+A: next look",
run=function()OF.util.report(forge.step_look(1))end},
{mod=R_TRIG,button=Z_TRIG,legend="R+Z: one to the right",
run=function()
bV=true
forge.step_inventory(1)
end},
}
local function eK(eM)
local button=eM.button==B_BUTTON and 1 or(eM.button==A_BUTTON and 3
or((Y_BUTTON~=nil and eM.button==Y_BUTTON)and 4 or 2))
local hand=1
if button==2 then
if eM.mod2~=nil then hand=3 elseif eM.mod==R_TRIG then hand=2 end
else
if eM.mod2~=nil then hand=2 elseif eM.mod==R_TRIG then hand=3 end
end
return button*10+hand
end
local function dc()
local sorted={}
for _,ye in ipairs(db)do table.insert(sorted,ye)end
table.sort(sorted,function(a,b)return eK(a)<eK(b)end)
local parts={}
for _,yf in ipairs(sorted)do
table.insert(parts,OF.lang.t(yf.legend))
end
return table.concat(parts,"   ")
end
function forge.legend_order()
local names={}
for _,ra in ipairs(db)do
table.insert(names,{legend=ra.legend,rank=eK(ra)})
end
table.sort(names,function(a,b)return a.rank<b.rank end)
return names
end
local X=30
forge.REPEAT_DELAY=15
forge.REPEAT_EVERY=8
local fm={}
function forge.repeat_step(id,dir)
local r=fm[id]
if r==nil then
r={dir=0,frames=0}
fm[id]=r
end
local now=get_global_timer~=nil and get_global_timer()or nil
if now~=nil then
if r.at~=nil and now-r.at>1 then r.dir,r.frames=0,0 end
r.at=now
end
dir=tonumber(dir)or 0
if dir==0 then
r.dir,r.frames=0,0
return 0
end
dir=dir>0 and 1 or-1
if dir~=r.dir then
r.dir,r.frames=dir,0
return dir
end
r.frames=r.frames+1
if r.frames>=forge.REPEAT_DELAY
and(r.frames-forge.REPEAT_DELAY)%forge.REPEAT_EVERY==0 then
return dir
end
return 0
end
function forge.forget_repeats()
fm={}
forge.slideHeld={}
end
forge.SLIDE_FAST=30
forge.SLIDE_SLOW=2
forge.SLIDE_RAMP=14
forge.slideHeld={}
function forge.slide(id,value)
value=tonumber(value)or 0
local a=math.abs(value)
if a<=X then
forge.slideHeld[id]=0
return 0
end
local now=get_global_timer~=nil and get_global_timer()or 0
local at=forge.slideHeld[id..":at"]
forge.slideHeld[id..":at"]=now
local held=((at~=nil and now-at<=1)and(forge.slideHeld[id]or 0)or 0)+1
forge.slideHeld[id]=held
local push=math.min(1,(a-X)/(64-X))
local B0=math.min(1,0.3+0.7*held/forge.SLIDE_RAMP)
local yg=OF.util.asks(OF.input,"forge_scale")and OF.input.forge_scale()or 1
local rate=(forge.SLIDE_SLOW+(forge.SLIDE_FAST-forge.SLIDE_SLOW)*push*push)*B0*yg
return value>0 and rate or-rate
end
forge.TURN_FAST=0x2C0
function forge.turn_glide(id,value)
local units=forge.slide(id,value)
if units==0 then return 0 end
local turn=math.floor(math.abs(units)/forge.SLIDE_FAST*forge.TURN_FAST+0.5)
return units>0 and turn or-turn
end
function forge.camera_flat()
local j2=gLakituState
if j2~=nil and j2.pos~=nil and j2.focus~=nil then
local B1,B2=j2.focus.x-j2.pos.x,j2.focus.z-j2.pos.z
local vi=math.sqrt(B1*B1+B2*B2)
if vi>0.001 then return B1/vi,B2/vi end
end
local m=gMarioStates[0]
local yaw=(m~=nil and m.faceAngle~=nil)and m.faceAngle.y or 0
return sins(yaw),coss(yaw)
end
local function iB(m,input)
local dE=OF.util.has_flag(input.down,R_TRIG)
local cJ=OF.util.has_flag(input.down,L_TRIG)
local j3=m.controller.stickX or 0
local cx=m.controller.stickY or 0
local F0=m.controller.extStickX or 0
local F1=m.controller.extStickY or 0
if not cJ and not dE then bV=false end
local io=math.abs(j3)>X or math.abs(cx)>X
or math.abs(F0)>X or math.abs(F1)>X
if(dE or cJ)and io and not forge.mouse_driving()then
forge.stickOwned=true
elseif not(dE or cJ)and forge.stickOwned then
if io then
OF.input.lock_movement(m)
OF.input.claim_camera(m)
else
forge.stickOwned=false
end
end
if dE or cJ then
OF.input.lock_movement(m)
end
local both=cJ and dE
local d2=forge.mouse_driving()
local oC=(not d2 and cJ and not both)
and(cx>X and 1 or(cx<-X and-1 or 0))or 0
local j4=true
local rc=j4 and 0 or forge.repeat_step("height",oC)
if j4 and oC~=0 then
forge.height=forge.height+forge.slide("height",cJ and not both and not d2 and cx or 0)
elseif j4 then
forge.slide("height",0)
end
if rc~=0 then
forge.height=forge.height+zI*rc
end
if d2 and cJ and not both and not forge.build_live()then
local lift=forge.slide("lift",math.abs(cx)>X and cx or 0)
if lift~=0 then forge.aimLift=OF.util.clamp((forge.aimLift or 0)+lift,0,forge.AIM_LIFT_MAX)end
end
local zw=(not d2 and dE and not both)and cx or 0
local right=(not d2 and dE and not both)and j3 or 0
local B3=forge.slide("reach",math.abs(zw)>X and zw or 0)
local B4=forge.slide("side",math.abs(right)>X and right or 0)
if B3~=0 or B4~=0 then
local F2,F3=forge.camera_flat()
local F4,F5=F2*B3-F3*B4,F3*B3+F2*B4
local face=d7(m)
local F6,F7=sins(face),coss(face)
forge.distance=OF.util.clamp(forge.distance+F4*F6+F5*F7,aO,aA)
forge.sideways=OF.util.clamp(forge.sideways+F4*F7-F5*F6,-aA,aA)
end
return cJ,dE,F0,F1,j3,cx
end
local function gc(m,yh,yi,holding)
local vj=OF.input.forge_camera()
local wanted=(holding and vj=="holding")
or(vj=="chord"and(yi or yh))
if wanted then
OF.input.claim_camera(m)
end
OF.input.hold_mouse("forge",wanted)
return wanted
end
local function dd()
forge.mouse_release()
if not OF.util.asks(OF.input,"holds_mouse")then return false end
if not OF.input.holds_mouse("forge")then return false end
return OF.input.hold_mouse("forge",false)
end
local az={x=0,y=0,sector=0,variant=0,lFrames=0}
forge.WHEEL_DEAD=40
forge.WHEEL_HOLD=12
forge.wheelOpen=false
function forge.wheel_sector(vk,vl)
vk,vl=tonumber(vk)or 0,tonumber(vl)or 0
if math.sqrt(vk*vk+vl*vl)<forge.WHEEL_DEAD then return 0 end
local count=#forge.SHAPE_FAMILIES
local a=math.atan(vk,vl)
local vm=math.floor(a/(2*math.pi)*count+0.5)%count
return vm+1
end
function forge.build_family_point(f)
if forge.shape_family(forge.build_shape())==f then return true end
return forge.build_family_pick(f)
end
local function kD(mF,mG,s1,F8,B5,B6)
B5,B6=tonumber(B5)or 0,tonumber(B6)or 0
local both=mF and mG
local fS,iR=0,0
if mF and not mG then
if math.abs(s1)>X then fS=s1>0 and 1 or-1 end
if math.abs(F8)>X then iR=F8>0 and 1 or-1 end
end
local vo=(mG and not mF and math.abs(s1)>X)and(s1>0 and 1 or-1)or 0
local lp=forge.repeat_step("texture",vo)
if lp~=0 then OF.util.report(forge.build_material_by(lp))end
if fS~=0 and fS~=az.x then
OF.util.report(forge.build_turn_by(fS))
elseif fS==0 and iR~=0 and iR~=az.y then
OF.util.report(forge.build_flip_toggle())
end
az.x,az.y=fS,iR
local fo,variant=0,0
if both then
az.lFrames=az.lFrames+1
if az.lFrames>=forge.WHEEL_HOLD then
if not forge.wheelOpen and OF.sounds~=nil then OF.sounds.ui("wheel_open",OF.sounds.OPEN)end
forge.wheelOpen=true
end
else
az.lFrames=0
forge.wheelOpen=false
end
if forge.wheelOpen then
fo=forge.wheel_sector(B5,B6)
if fo~=0 and fo~=az.sector then
local before=forge.build_shape()
OF.util.report(forge.build_family_point(fo))
if forge.build_shape()~=before and OF.sounds~=nil then OF.sounds.ui("wheel_tick",OF.sounds.MOVE)end
end
if math.abs(s1)>forge.WHEEL_DEAD then variant=s1>0 and 1 or-1 end
if variant~=0 and variant~=az.variant then
local before=forge.build_shape()
OF.util.report(forge.build_shape_by(variant))
if forge.build_shape()~=before and OF.sounds~=nil then OF.sounds.ui("wheel_tick",OF.sounds.MOVE)end
end
forge.kitTouched=get_global_timer~=nil and get_global_timer()or 0
end
az.sector,az.variant=fo,variant
end
function forge.build_keys(m,input,mH,rd,F9,Ga)
local mI=false
local function edge(button,run)
if input.pressed(button)then
OF.util.report(run())
OF.input.take(m,button)
mI=true
end
end
if mH and rd then
if forge.wheelOpen then
if math.abs(F9)>X or math.abs(Ga)>X then return false end
edge(L_CBUTTONS,function()return forge.build_shape_by(-1)end)
edge(R_CBUTTONS,function()return forge.build_shape_by(1)end)
edge(U_CBUTTONS,function()return forge.build_family_by(-1)end)
edge(D_CBUTTONS,function()return forge.build_family_by(1)end)
return mI
end
edge(L_CBUTTONS,function()
local ok,what=forge.pick_block(m)
if ok then OF.notify.show("Picked @","good",2,OF.lang.t(what or""))return true end
return ok,what
end)
edge(R_CBUTTONS,function()
local ok,what=forge.reshape_block(m,1)
if ok then return true end
return ok,what
end)
edge(U_CBUTTONS,function()
local ok,why=forge.sym_next(m)
if ok then OF.notify.show("Symmetry: @","info",2,OF.lang.t(forge.sym_name()))end
return ok,why
end)
edge(D_CBUTTONS,function()
local ok,why=forge.build_tool_next()
if ok then OF.notify.show("B: @","info",2,OF.lang.t(forge.build_tool_name()))end
return ok,why
end)
return mI
end
if math.abs(F9)>X or math.abs(Ga)>X then return false end
if mH==rd then return false end
if mH then
edge(L_CBUTTONS,function()return forge.build_turn_by(-1)end)
edge(R_CBUTTONS,function()return forge.build_turn_by(1)end)
edge(U_CBUTTONS,forge.build_flip_toggle)
edge(D_CBUTTONS,forge.build_flip_toggle)
else
edge(L_CBUTTONS,function()return forge.build_shape_by(-1)end)
edge(R_CBUTTONS,function()return forge.build_shape_by(1)end)
edge(U_CBUTTONS,function()return forge.build_family_by(-1)end)
edge(D_CBUTTONS,function()return forge.build_family_by(1)end)
end
return mI
end
forge.bHeldOver=false
function forge.hold_b_over(m,input)
if m==nil or input==nil then return false end
if input.pressed(B_BUTTON)then forge.bHeldOver=true end
if not forge.bHeldOver then return false end
if not input.held(B_BUTTON)then
forge.bHeldOver=false
return false
end
OF.input.take(m,B_BUTTON)
return true
end
function forge.screen_over()
return OF.util.menu_has_screen()==true
end
function forge.claims_b()
if forge.bHeldOver then return true end
return forge.open==true and not forge.screen_over()
end
forge.Y_TAP=12
forge.yHold={frames=0,used=false}
function forge.y_pick(m)
local edited,B7=forge.y_edit(m)
if edited~=nil then return edited,B7 end
if forge.build_live()and forge.held==nil then
local ok,what=forge.pick_block(m)
if ok then OF.notify.show("Picked @","good",2,OF.lang.t(what or""))return true end
return ok,what
end
if forge.held~=nil then return false end
local ok,what=forge.eyedrop()
if ok then OF.notify.show("Pipette: @ in hand (slot @)","good",3,what,forge.slot)return true end
return ok,what
end
function forge.y_both(m,input)
local st=forge.yHold
local fp=Y_BUTTON
if fp==nil or input==nil then return false end
if OF.util.has_flag(input.pressedMask or 0,fp)and OF.util.has_flag(input.down,R_TRIG)
and not OF.util.has_flag(input.down,L_TRIG)and forge.held==nil and not forge.wheelOpen then
st.rTake=true
OF.util.report(forge.take_pointed(m))
end
if st.rTake then
if OF.util.has_flag(input.down,fp)then
OF.input.take(m,fp)
return false
end
st.rTake,st.frames,st.used=false,0,false
return false
end
if OF.util.has_flag(input.down,fp)then
st.frames=st.frames+1
local vp=(input.pressedMask or 0)-(OF.util.has_flag(input.pressedMask or 0,fp)and fp or 0)
if vp~=0 or forge.wheelOpen then st.used=true end
local down=input.down
if not OF.util.has_flag(down,L_TRIG)then down=down+L_TRIG end
if not OF.util.has_flag(down,R_TRIG)then down=down+R_TRIG end
input.down=down
OF.input.take(m,fp)
return false
end
local was,used=st.frames,st.used
st.frames,st.used=0,false
if was>0 and not used and was<=forge.Y_TAP and not forge.wheelOpen then
OF.util.report(forge.y_pick(m))
return false
end
return false
end
local function dS(m)
if m.playerIndex~=0 then return end
if not forge.open or forge.screen_over()then
dd()
bV=false
forge.wheelOpen=false
forge.toolWheelOpen=false
forge.mouseAim=nil
forge.padAim=nil
forge.row=nil
forge.bHeldOver=false
forge.slingEdit=false
return
end
OF.input.poll(m)
local input=OF.input
if forge.y_both(m,input)then return end
forge.hold_b_over(m,input)
do
local both=OF.util.has_flag(input.down,L_TRIG)and OF.util.has_flag(input.down,R_TRIG)
local vq=(input.pressedMask or 0)~=0 and not OF.util.has_flag(input.pressedMask or 0,L_TRIG)
and not OF.util.has_flag(input.pressedMask or 0,R_TRIG)
and not OF.util.has_flag(input.pressedMask or 0,Y_BUTTON or 0)
local st=forge.invHold or{frames=0,used=false}
forge.invHold=st
if both and not forge.build_live()and not forge.select_live()and forge.held==nil then
st.frames=st.frames+1
if vq then st.used=true end
if not st.used and st.frames==forge.WHEEL_HOLD*2 then
st.used=true
OF.util.report(forge.inventory_open())
if forge.inventory_shown()then
forge.yHold.used=true
return
end
end
else
st.frames,st.used=0,false
end
end
if forge.tool_wheel_update(m,input)then
OF.input.claim_camera(m)
return
end
if forge.stretchHold~=nil then forge.stretch_hold(m,input)end
local bL,bs,rx,ry,Kn,Ko=iB(m,input)
forge.mouse_hold_update()
forge.update_mouse_aim(m)
forge.update_pad_aim(m)
if forge.row~=nil then forge.row_update(m,input.held(B_BUTTON))end
forge.clickTaken=false
forge.mouse_buttons(m,input,bL,bs)
if forge.clickTaken then
forge.clickTaken=false
OF.input.take(m,B_BUTTON)
return
end
local function oD(button)
if OF.util.asks(OF.input,"opener")and OF.input.opener()==button then return false end
if OF.util.asks(OF.input,"wheel_button")and OF.input.wheel_button()==button then return false end
return true
end
for _,mJ in ipairs({{L_JPAD,-1},{R_JPAD,1}})do
if oD(mJ[1])then
local step=input.repeated(mJ[1])
OF.input.take(m,mJ[1])
if step then forge.step_hotbar(mJ[2])end
end
end
if forge.held==nil and forge.sling_input(m,input)then return end
if forge.held==nil and forge.path_input(m,input)then return end
if forge.held==nil and forge.move_input(m,input)then return end
if forge.held==nil then
gc(m,bL,bs,forge.group_count()>0
or(forge.build_live()and(bs or bL)))
kB(m)
if forge.select_live()then
local ip=forge.repeat_step("groupturn",
(bs and forge.group_count()>0 and math.abs(rx)>X)
and(rx>0 and 1 or-1)or 0)
if ip~=0 then
OF.util.report(forge.group_turn(ip,OF.input.forge_scale()))
end
local vr=X_BUTTON or 0x0040
if forge.x_pressed(m)
and OF.util.has_flag(input.down,L_TRIG)and OF.util.has_flag(input.down,R_TRIG)then
forge.delete_said()
OF.input.take(m,vr)
return
end
if forge.marks()>=2 and forge.group_count()==0
and forge.x_pressed(m)then
OF.util.report(forge.box_fill(OF.util.has_flag(input.down,R_TRIG)))
OF.input.take(m,vr)
return
end
if input.pressed(B_BUTTON)
and not OF.util.has_flag(input.down,L_TRIG)then
if OF.util.has_flag(input.down,R_TRIG)then
OF.util.report(forge.select_clear())
else
OF.util.report(forge.select_act(m))
end
OF.input.take(m,B_BUTTON)
return
end
if input.pressed(Z_TRIG)
and OF.util.has_flag(input.down,L_TRIG)
and not OF.util.has_flag(input.down,R_TRIG)then
local ok,copied=forge.copy_selection()
if not ok then
OF.util.report(false,copied)
else
OF.notify.show("Copied @ - R+Z puts the copy down",
"good",4,copied)
end
OF.input.take(m,Z_TRIG)
return
end
if input.pressed(Z_TRIG)
and OF.util.has_flag(input.down,R_TRIG)
and not OF.util.has_flag(input.down,L_TRIG)then
local ok,placed=forge.paste(m)
if not ok then
OF.util.report(false,placed)
else
OF.notify.show("The copy is down - @ placed","good",3,
placed)
end
OF.input.take(m,Z_TRIG)
return
end
end
if forge.grid_x(m,input)then return end
if forge.build_live()then
kD(bs,bL,rx,ry,Kn,Ko)
forge.build_keys(m,input,bs,bL,rx,ry)
forge.build_into_slot()
if forge.tool_x(m,input)then return end
else
forge.wheelOpen=false
end
if forge.current_tool()=="terrain"and type(forge.terrain_input)=="function"
and forge.terrain_input(m,input,bs,bL)then
return
end
if forge.current_tool()=="look"and type(forge.look_input)=="function"
and forge.look_input(m,input)then
return
end
if forge.current_tool()=="tune"and type(forge.props_input)=="function"
and forge.props_input(m,input)then
return
end
if forge.current_tool()=="aids"and type(forge.aids_input)=="function"
and forge.aids_input(m,input,bs,bL,rx,ry)then
return
end
if forge.build_live()and input.pressed(B_BUTTON)
and not OF.util.has_flag(input.down,L_TRIG)then
if OF.util.has_flag(input.down,R_TRIG)then
OF.util.report(forge.take_pointed(m))
else
OF.util.report(forge.build_place())
end
OF.input.take(m,B_BUTTON)
return
end
for _,fT in ipairs(db)do
if input.pressed(fT.button)
and OF.util.has_flag(input.down,fT.mod)
and(fT.mod2==nil
or OF.util.has_flag(input.down,fT.mod2))then
fT.run()
OF.input.take(m,fT.button)
return
end
end
if input.pressed(B_BUTTON)then
local rf=forge.target(m)
local key=forge.in_hand()
if rf~=nil then
forge.grab(rf)
elseif key~=nil then
OF.util.report(forge.place_now(key))
else
forge.grab()
end
OF.input.take(m,B_BUTTON)
end
local oE=bs and not bL and forge.aimed_at()or nil
if oE~=nil then
local rg=forge.turn_glide("turn",rx)
if rg~=0 then forge.turn_placed(oE,rg)end
elseif bs and not bL and forge.aiming_kind()then
local rh=forge.turn_glide("turn",rx)
if rh~=0 then forge.aimTurn=((forge.aimTurn or 0)+rh)%0x10000 end
end
if bL and not bs and forge.aiming_kind()and not forge.mouse_driving()then
OF.input.claim_camera(m)
local j5=forge.repeat_step("size",
math.abs(ry)>X and(ry>0 and 1 or-1)or 0)
if j5~=0 then
local wanted=forge.size+j5
if wanted>=1 and wanted<=forge.size_count()then
OF.util.report(forge.set_size(wanted))
end
end
end
if forge.turning~=nil then
forge.turning.idle=(forge.turning.idle or 0)+1
if not bs or forge.turning.idle>2 then forge.turn_settle()end
end
return
end
if input.pressed(B_BUTTON)then
if OF.util.has_flag(input.down,L_TRIG)then
OF.util.report(forge.copy())
elseif not(OF.util.asks(OF.forgewithin,"gesture")and OF.forgewithin.gesture())then
forge.drop()
end
elseif input.pressed(Z_TRIG)then
forge.delete_held()
end
local s2=(bL and math.abs(ry)>X)and(ry>0 and 1 or-1)or 0
local j6=forge.repeat_step("size",s2)
if j6~=0 then
local wanted=forge.size+j6
if wanted>=1 and wanted<=forge.size_count()then
OF.util.report(forge.set_size(wanted))
end
end
if bs and forge.held~=nil then
local ri=OF.input.forge_scale()
local lq=0
local rj=forge.turn_glide("turn",rx)
if rj~=0 then
OF.spawner.face(forge.held,((forge.held.oFaceAngleYaw or 0)+rj)%0x10000)
end
if lq~=0 then
OF.spawner.face(forge.held,forge.turned_yaw(
forge.held.oFaceAngleYaw or 0,lq,ri))
end
local pitch=OF.input.forge_pitch(ry)
local iq=0
local vt=forge.turn_glide("pitch",pitch)
if vt~=0 then
forge.held.oFaceAnglePitch=((forge.held.oFaceAnglePitch or 0)+vt)%0x10000
end
if iq~=0 then
forge.held.oFaceAnglePitch=(forge.held.oFaceAnglePitch or 0)
+co*iq*ri
end
end
local yj=math.abs(rx)<=X and math.abs(ry)<=X
local function held(button)return yj and OF.util.has_flag(input.down,button)end
local Kp=(held(U_CBUTTONS)and 127 or 0)-(held(D_CBUTTONS)and 127 or 0)
local Kq=(held(R_CBUTTONS)and 127 or 0)-(held(L_CBUTTONS)and 127 or 0)
local lr=forge.slide("creach",Kp)
if lr~=0 then
forge.distance=OF.util.clamp(forge.distance+lr,aO,aA)
end
local oF=forge.turn_glide("cturn",Kq)
if oF~=0 and forge.held~=nil then
OF.spawner.face(forge.held,((forge.held.oFaceAngleYaw or 0)+oF)%0x10000)
end
OF.input.take(m,B_BUTTON)
OF.input.take(m,Z_TRIG)
gc(m,bL,bs,true)
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,dS,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_forge.lua"})
function forge.placed_forget()
dd()
forge.placed={}
forge.held=nil
forge.heldKey=nil
forge.forget_moved()
forge.forget_sized()
forge.book_put_away()
forge.book.pending,forge.book.waitFrom=forge.book_key_now(),get_global_timer~=nil and get_global_timer()or 0
aa()
aN()
forge.publish_sizes()
forge.publish_reach()
forge.publish_moved()
end
hook_event(HOOK_ON_LEVEL_INIT,forge.placed_forget,{group="FREE",lend="of_forge.lua"})
forge.room_forgets[#forge.room_forgets+1]=function(p0)
if p0 then forge.placed_forget()end
end
local aS=20
local a7=55
local fq=40
local kE={"Off","Jump arcs"}
forge.guide=1
local hJ=220
local cj=nil
local cl=nil
local hK=nil
local cm=nil
function forge.guide_on()
return(forge.guide or 1)>1
end
function forge.set_guide(step)
if type(step)~="number"then return false,"No such setting."end
if kE[step]==nil then return false,"No such setting."end
forge.guide=step
return true
end
function forge.jump_apex()
if cm~=nil and cm>0 then return cm,true end
return hJ,false
end
function forge.forget_jumps()
cj,cl,hK,cm=nil,nil,nil,nil
end
local function hL(m)
if m==nil or m.playerIndex~=0 then return end
if m.pos==nil then return end
local action=OF.act.of(m)
if action==ACT_JUMP and hK~=ACT_JUMP then
cj,cl=m.pos.y,m.pos.y
end
hK=action
if cj==nil then return end
if m.pos.y>(cl or m.pos.y)then cl=m.pos.y end
if(action&ACT_FLAG_AIR)~=0 then return end
local lt=(cl or cj)-cj
if lt>(cm or 0)then cm=lt end
cj,cl=nil,nil
end
hook_event(HOOK_MARIO_UPDATE,hL,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_forge.lua"})
hook_event(HOOK_ON_LEVEL_INIT,forge.forget_jumps,{group="FREE",lend="of_forge.lua"})
local function de(x,y,z)
if OF.util.binding("find_floor_height")==nil then return nil end
local floor=find_floor_height(x,y+80,z)
if type(floor)~="number"or floor<=dY then return nil end
return floor+2
end
local eN=0
local cR=nil
hook_event(HOOK_UPDATE,function()
if not forge.open or forge.held~=nil then
cR=nil
return
end
eN=eN+1
if eN<3 then return end
eN=0
cR=forge.target(gMarioStates[0])
end,{group="FREE",lend="of_forge.lua"})
function forge.aimed_at()
if not forge.open or forge.held~=nil then return nil end
if cR~=nil and cR.activeFlags==0 then cR=nil end
return cR
end
function forge.draw_build_extras(m,vu,p1,vv,gold)
if forge.brush_cells==nil then return 0 end
local drawn=0
local cell=((OF.spawner or{}).BUILD_CELL)or 200
local half=cell*0.5
local rk=forge.mouseAim or forge.padAim
local Gb,Gc,Gd=0,1,0
if rk~=nil and m==gMarioStates[0]then Gb,Gc,Gd=rk.nx,rk.ny,rk.nz end
local function square(x,y,z,r,g,b,a)
local p={{x-half,y,z-half},{x+half,y,z-half},
{x+half,y,z+half},{x-half,y,z+half}}
for i=1,4 do
local q,w=p[i],p[i%4+1]
OF.util.world_line({x=q[1],y=q[2],z=q[3]},{x=w[1],y=w[2],z=w[3]},
2,r,g,b,a)
drawn=drawn+1
end
end
local cells=forge.build_tool=="lay"and forge.brush_cells(vu,p1,vv,Gb,Gc,Gd)
or{{x=vu,y=p1,z=vv}}
for _,c in ipairs(cells)do
if c.x~=vu or c.y~=p1 or c.z~=vv then square(c.x,c.y,c.z,gold.r,gold.g,gold.b,140)end
for _,img in ipairs(forge.sym_images(c.x,c.z))do
square(img.x,c.y,img.z,120,220,255,150)
end
end
if forge.sym_on()then
local s,reach=forge.sym,1600
if s.mode=="x"or s.mode=="xz"then
OF.util.world_line({x=s.x,y=p1,z=vv-reach},{x=s.x,y=p1,z=vv+reach},
2,120,220,255,170)
drawn=drawn+1
end
if s.mode=="z"or s.mode=="xz"then
OF.util.world_line({x=vu-reach,y=p1,z=s.z},{x=vu+reach,y=p1,z=s.z},
2,120,220,255,170)
drawn=drawn+1
end
end
return drawn
end
function forge.ghost_line(a,b,r,g,Ge,rl)
OF.util.world_line(a,b,5,r*0.2,g*0.2,Ge*0.2,rl*0.55)
OF.util.world_line(a,b,3,r,g,Ge,rl)
end
function forge.ghost_alpha()
local now=get_global_timer~=nil and get_global_timer()or 0
return 190+55*(0.5+0.5*math.sin(now*2*math.pi/45))
end
local aY={key=nil,at=-1000,full=false}
forge.FULL_CACHE_FRAMES=3
function forge.cursor_full(Gf,Gg,Gh)
if forge.build_tool~=nil and forge.build_tool~="lay"then return false end
if type(forge.cell_here)~="function"then return false end
local now=get_global_timer~=nil and get_global_timer()or 0
local key=tostring(Gf)..":"..tostring(Gg)..":"..tostring(Gh)
if aY.key~=key or now-aY.at>=forge.FULL_CACHE_FRAMES then
aY.key,aY.at=key,now
aY.full=forge.cell_here(Gf,Gg,Gh)~=nil
end
return aY.full
end
function forge.forget_full_cache()
aY.key,aY.at,aY.full=nil,-1000,false
end
do
local iS,iT={x=0,y=0,z=0},{x=0,y=0,z=0}
forge.LEAN_RING_SEGS=24
function forge.lean_ring(lu,radius,r,g,b,yk)
local n=forge.LEAN_RING_SEGS
local Gi,Gj,Gk=OF.util.lean_vec(0,0,6,0)
for k=0,n-1 do
local Gl,Gm=k/n*2*math.pi,(k+1)/n*2*math.pi
local x0,Kr,z0=OF.util.lean_vec(0,math.cos(Gl)*radius,0,math.sin(Gl)*radius)
local x1,Ks,z1=OF.util.lean_vec(0,math.cos(Gm)*radius,0,math.sin(Gm)*radius)
iS.x,iS.y,iS.z=lu.x+Gi+x0,lu.y+Gj+Kr,lu.z+Gk+z0
iT.x,iT.y,iT.z=lu.x+Gi+x1,lu.y+Gj+Ks,lu.z+Gk+z1
OF.util.world_line(iS,iT,2,r,g,b,yk)
end
return n
end
end
function forge.cursor_ring(id,lv,radius,r,g,b,iU)
local frame=OF.util.lean_frame(0)
if frame~=nil and OF.util.asks(OF.zoneworld,"frame_ring")then
OF.zoneworld.frame_ring(frame,lv.x,lv.y,lv.z,radius,r,g,b,iU or 220)
return 1
end
if OF.util.on_planet()and OF.util.world_line~=nil then
return forge.lean_ring(lv,radius,r,g,b,iU or 220)
end
local M=OF.markers
if M~=nil and type(M.ring)=="function"then
local ok,drawn=pcall(M.ring,"forge:"..id,lv,radius,{r=r,g=g,b=b},
{alpha=iU or 220})
if ok and(drawn or 0)>0 then return drawn end
end
return OF.util.world_ring(lv,radius,aS,3,r,g,b,iU or 210,"edge")
end
local function fY()
local m=gMarioStates[0]
if m==nil then return end
local x,y,z=ax(m)
local gold=OF.util.gold()
local radius=a7*(cp[forge.size]or 1.0)
if forge.build_live()then
local iC,iD,j7=forge.lay_cell(m)
if iC~=nil then
x,y,z=iC,iD,j7
forge.draw_hover_block(m)
radius=((OF.spawner or{}).BUILD_CELL or 200)*0.5
local walk=forge.cell_walk~=nil and forge.cell_walk(m,iC,iD,j7)or nil
local c=walk~=nil and forge.REACH_COLOURS[walk]or nil
local p2,lg,p3=gold.r,gold.g,gold.b
if c~=nil then p2,lg,p3=c[1],c[2],c[3]end
local full=forge.cursor_full(iC,iD,j7)
local v=forge.ghostVerdict
local ring={p2,lg,p3}
if full or(v~=nil and v.ok==false and v.why~=nil)then
p2,lg,p3=forge.GHOST_NO[1],forge.GHOST_NO[2],forge.GHOST_NO[3]
else
p2,lg,p3=forge.GHOST_OK[1],forge.GHOST_OK[2],forge.GHOST_OK[3]
end
local j8=forge.ghost_alpha()
local ro=forge.build_guide(m)
if ro~=nil then
for _,zx in ipairs(ro)do forge.ghost_line(zx[1],zx[2],p2,lg,p3,j8)end
end
if full then
local half=radius
forge.ghost_line({x=iC-half,y=iD+200,z=j7-half},
{x=iC+half,y=iD+200,z=j7+half},p2,lg,p3,j8)
forge.ghost_line({x=iC-half,y=iD+200,z=j7+half},
{x=iC+half,y=iD+200,z=j7-half},p2,lg,p3,j8)
end
forge.draw_build_extras(m,iC,iD,j7,gold)
local oG=de(iC,iD+40,j7)
if oG~=nil and math.abs(oG-iD)<=30 then
forge.cursor_ring("cell",{x=iC,y=iD,z=j7},radius,ring[1],ring[2],ring[3],210)
else
OF.util.world_ring({x=iC,y=iD,z=j7},radius,aS,3,
ring[1],ring[2],ring[3],210,"edge")
end
forge.draw_face_points(m)
forge.draw_row()
forge.draw_pad_reticle(m)
forge.draw_ghost_reason()
return
end
end
local ground=de(x,y,z)
if OF.util.lean_frame(0)~=nil or OF.util.on_planet()then
local Gn,Kt,Ku=forge.ground_along(x,y,z,m)
if Gn~=nil then x,y,z=Gn,Kt,Ku end
local v=forge.ghostVerdict
local Go,Gp,Gq=gold.r,gold.g,gold.b
if forge.in_hand()~=nil and v~=nil and v.kind=="thing"then
local c=v.ok and forge.GHOST_OK or forge.GHOST_NO
Go,Gp,Gq=c[1],c[2],c[3]
forge.draw_ghost_reason()
end
local target=forge.aimed_at()
if target~=nil then
forge.cursor_ring("target",{x=target.oPosX or 0,y=target.oPosY or 0,z=target.oPosZ or 0},
a7,gold.r,gold.g,gold.b,235)
end
forge.cursor_ring("spot",{x=x,y=y,z=z},radius,Go,Gp,Gq,target~=nil and 90 or 210)
return
end
local target=forge.aimed_at()
if target~=nil then
local B8,yl,B9=target.oPosX or 0,target.oPosY or 0,target.oPosZ or 0
forge.cursor_ring("target",{x=B8,y=yl,z=B9},a7,gold.r,gold.g,gold.b,235)
local under=de(B8,yl,B9)
if under~=nil and yl-under>=fq then
OF.util.world_arrow({x=B8,y=under,z=B9},yl-under,3,
gold.r,gold.g,gold.b,130)
end
OF.util.world_ring({x=x,y=ground or y,z=z},radius,
aS,2,gold.r,gold.g,gold.b,90)
return
end
if ground==nil then
OF.util.world_ring({x=x,y=y,z=z},radius,aS,3,
gold.r,gold.g,gold.b,210)
return
end
local v=forge.ghostVerdict
local Gr,Gs,Gt=gold.r,gold.g,gold.b
if forge.in_hand()~=nil and v~=nil and v.kind=="thing"then
local c=v.ok and forge.GHOST_OK or forge.GHOST_NO
Gr,Gs,Gt=c[1],c[2],c[3]
forge.draw_ghost_reason()
end
forge.cursor_ring("spot",{x=x,y=ground,z=z},radius,Gr,Gs,Gt,210)
if y-ground<fq then return end
OF.util.world_ring({x=x,y=y,z=z},radius,aS,2,
gold.r,gold.g,gold.b,110)
OF.util.world_arrow({x=x,y=ground,z=z},y-ground,3,
gold.r,gold.g,gold.b,150)
end
local fs=30
local cf=70
local fZ=0x1800
local function bk(box,size,gold,mK)
local ym=(box.minX+box.maxX)*0.5
local yn=(box.minZ+box.maxZ)*0.5
local yo=(box.maxX-box.minX)*0.5
local yp=(box.maxZ-box.minZ)*0.5
local corners={
{x=-yo,z=-yp},{x=yo,z=-yp},
{x=yo,z=yp},{x=-yo,z=yp},
}
OF.util.world_outline({x=ym,y=box.minY,z=yn},corners,size,
gold.r,gold.g,gold.b,mK)
OF.util.world_outline({x=ym,y=box.maxY,z=yn},corners,size,
gold.r,gold.g,gold.b,mK)
for _,corner in ipairs(corners)do
OF.util.world_line(
{x=ym+corner.x,y=box.minY,z=yn+corner.z},
{x=ym+corner.x,y=box.maxY,z=yn+corner.z},
size,gold.r,gold.g,gold.b,math.floor(mK*0.7))
end
end
function forge.draw_hover_block(m)
local bl=forge.face_aim(m)
if bl==nil or bl.hx==nil or bl.cx==nil then return false end
local cell=((OF.spawner or{}).BUILD_CELL)or 200
local half=cell*0.5
local yq={r=255,g=255,b=255}
local gold=OF.util.gold()
local object=bl.object or forge.cell_here(bl.hx,bl.hy,bl.hz)
if object~=nil then
local box={minX=bl.hx-half,maxX=bl.hx+half,minY=bl.hy,maxY=bl.hy+cell,
minZ=bl.hz-half,maxZ=bl.hz+half}
bk(box,9,gold,math.floor((forge.ghost_alpha()-160)*1.1))
bk(box,3,yq,170)
local live=forge.cell_here(bl.hx,bl.hy,bl.hz)
if live~=nil and bl.object==live and bl.surface~=nil then
for _,e in ipairs(forge.face_outline(bl.surface)or{})do
forge.ghost_line(e[1],e[2],gold.r,gold.g,gold.b,255)
end
end
end
local Gu,Gv,Kv=bl.nx or 0,bl.ny or 1,bl.nz or 0
local mL,kF,mM=bl.cx,bl.cy,bl.cz
local corners
if Gv~=0 then
local yr=Gv>0 and kF or kF+cell
corners={{mL-half,yr,mM-half},{mL+half,yr,mM-half},
{mL+half,yr,mM+half},{mL-half,yr,mM+half}}
elseif Gu~=0 then
local ys=mL-Gu*half
corners={{ys,kF,mM-half},{ys,kF,mM+half},
{ys,kF+cell,mM+half},{ys,kF+cell,mM-half}}
else
local yt=mM-Kv*half
corners={{mL-half,kF,yt},{mL+half,kF,yt},
{mL+half,kF+cell,yt},{mL-half,kF+cell,yt}}
end
for i=1,4 do
local a,b=corners[i],corners[i%4+1]
forge.ghost_line({x=a[1],y=a[2],z=a[3]},{x=b[1],y=b[2],z=b[3]},
gold.r,gold.g,gold.b,255)
end
return true
end
function forge.draw_pad_reticle(m)
if m==nil or m~=gMarioStates[0]or forge.mouse_driving()then return false end
local x,y,z=ax(m,0)
local out={x=0,y=0,z=0}
if not OF.util.world_screen({x=x,y=y,z=z},out)then return false end
local c=forge.padAim~=nil and OF.util.gold()or{r=255,g=255,b=255}
local rp,gap,w=7,3,2
for _,d in ipairs({{1,0},{-1,0},{0,1},{0,-1}})do
local Gw=d[1]~=0 and(d[1]>0 and out.x+gap or out.x-gap-rp)or out.x-w*0.5
local Gx=d[2]~=0 and(d[2]>0 and out.y+gap or out.y-gap-rp)or out.y-w*0.5
local Gy=d[1]~=0 and rp or w
local Gz=d[2]~=0 and rp or w
OF.util.rect(Gw-1,Gx-1,Gy+2,Gz+2,0,0,0,150)
OF.util.rect(Gw,Gx,Gy,Gz,c.r,c.g,c.b,235)
end
return true
end
forge.FACE_OUTLINE_MOST=64
forge.faceOutline={key=nil,edges=nil}
function forge.face_outline(cS)
if cS==nil or cS.object==nil or cS.normal==nil then return nil end
local o=cS.object
local n=cS.normal
local off=tonumber(cS.originOffset)or 0
local r=function(v)return math.floor((tonumber(v)or 0)+0.5)end
local key=tostring(o)..":"..r(n.x*1000)..":"..r(n.y*1000)..":"..r(n.z*1000)..":"
..r(off)..":"..r(o.oPosX)..":"..r(o.oPosY)..":"..r(o.oPosZ)
..":"..tostring(o.oBehParams)..":"..tostring(o.oFaceAngleYaw)
local F=forge.faceOutline
if F.key==key then return F.edges end
F.key,F.edges=key,nil
if OF.util.binding("obj_get_surface_from_index")==nil then return nil end
local count=tonumber(o.numSurfaces)or 0
if count>forge.FACE_OUTLINE_MOST then count=forge.FACE_OUTLINE_MOST end
local seen,order={},{}
local lift=1.5
local function vw(v)return r(v.x)..","..r(v.y)..","..r(v.z)end
for index=0,count-1 do
local s=obj_get_surface_from_index(o,index)
local sn=s~=nil and s.normal or nil
if sn~=nil and sn.x*n.x+sn.y*n.y+sn.z*n.z>0.995
and math.abs((tonumber(s.originOffset)or 0)-off)<3 then
local vs={s.vertex1,s.vertex2,s.vertex3}
for i=1,3 do
local a,b=vs[i],vs[i%3+1]
if a~=nil and b~=nil then
local Ca,Cb=vw(a),vw(b)
local k=Ca<Cb and(Ca.."|"..Cb)or(Cb.."|"..Ca)
if seen[k]==nil then
seen[k]=1
order[#order+1]={k,{x=a.x+n.x*lift,y=a.y+n.y*lift,z=a.z+n.z*lift},
{x=b.x+n.x*lift,y=b.y+n.y*lift,z=b.z+n.z*lift}}
else
seen[k]=seen[k]+1
end
end
end
end
end
local edges={}
for _,e in ipairs(order)do
if seen[e[1]]==1 then edges[#edges+1]={e[2],e[3]}end
end
F.edges=edges
return edges
end
function forge.draw_row()
local row=forge.row
if row==nil or row.cells==nil or#row.cells==0 then return 0 end
local cell=((OF.spawner or{}).BUILD_CELL)or 200
local half=cell*0.5
local vA=forge.ghost_alpha()
local free=0
local opened=forge.cell_pass_open()
for _,c in ipairs(row.cells)do
local taken=forge.cell_here(c.x,c.y,c.z)~=nil
local col=taken and forge.GHOST_NO or forge.GHOST_OK
if not taken then free=free+1 end
bk({minX=c.x-half,maxX=c.x+half,minY=c.y,maxY=c.y+cell,
minZ=c.z-half,maxZ=c.z+half},3,{r=col[1],g=col[2],b=col[3]},vA)
end
forge.cell_pass_close(opened)
local last=row.cells[#row.cells]
local out={x=0,y=0,z=0}
if OF.util.world_screen({x=last.x,y=last.y+cell+40,z=last.z},out)then
local vB=OF.lang.fill("+@ in a row",tostring(free))
local w=OF.util.width(vB,0.5)
local c=forge.GHOST_OK
OF.util.plate(out.x-w*0.5-6,out.y-28,w+12,20,{alpha=210})
OF.util.text(vB,out.x-w*0.5,out.y-26,0.5,c[1],c[2],c[3],255)
end
return#row.cells
end
forge.GHOST_ALPHA=46
forge.GHOST_RENDER={xlu1=0x4049D8,xlu2=0x1049D8,depth1=0x4049F8,depth2=0x1049F8,
decal1=0x404DD8,decal2=0x104DD8}
forge.GHOST_CLASS={[0]="solid",[1]="solid",[2]="decal",[3]="solid",[4]="thin",
[5]="thin",[6]="decal",[7]="thin"}
forge.GHOST_LAYER={solid=5,thin=5,decal=6}
forge.GHOST_SEED_VERTS=64
forge.GHOST_LOOK=true
forge.ghost={obj=nil,model=nil,key=nil,hooked={},wrappers={},stash={},n=0}
forge.GHOST_OK={90,230,120}
forge.GHOST_NO=forge.REACH_COLOURS.out
function forge.ghost_seed()
local G=forge.ghost
if G.seed~=nil then return G.seed or nil end
G.seed=false
if vtx_create==nil or vtx_get_vertex==nil then return nil end
local name="of_forge_ghost_seed"
local v=OF.util.optional("vtx_get_from_name",nil,name)
if v==nil then
local ok,got=pcall(vtx_create,name,forge.GHOST_SEED_VERTS)
v=ok and got or nil
end
local first=v~=nil and vtx_get_vertex(v,0)or nil
if first~=nil then G.seed=first end
return first
end
do
local mN={env=false}
local function oH(GA,w1)
local function zy(a,b,c,d)
local used={}
if a~=b and c~=7 then used[#used+1]=a;used[#used+1]=b;used[#used+1]=c end
used[#used+1]=d
local rq,zz=false,false
for _,u in ipairs(used)do
if u==4 then rq=true elseif u==5 then zz=true end
end
return rq,zz
end
local Kw,Kx=zy((GA>>12)&7,(w1>>12)&7,(GA>>9)&7,(w1>>9)&7)
local Ky,Kz=zy((w1>>21)&7,(w1>>3)&7,(w1>>18)&7,w1&7)
return Kw or Ky,Kx or Kz
end
local function vC(cmd,op)
if op~=0xFC or cmd==nil then return false end
local KA,KC=math.floor(tonumber(cmd.w0)or 0),math.floor(tonumber(cmd.w1)or 0)
local yu,GB=oH(KA,KC)
if GB and not yu then mN.env=true end
return false
end
function forge.ghost_env_alpha(Cc)
local G=forge.ghost
G.envOf=G.envOf or{}
local rt=G.envOf[Cc]
if rt~=nil then return rt end
mN.env=false
if gfx_parse~=nil then pcall(gfx_parse,Cc,vC)end
G.envOf[Cc]=mN.env
return mN.env
end
end
function forge.ghost_pass(b6,KD,ru,GC,GD,GE)
local seed=forge.ghost_seed()
if GE then b6[#b6+1]={"gsDPSetEnvColor(%i, %i, %i, %i)",255,255,255,math.min(255,ru*2)}end
b6[#b6+1]={"gsSPSetGeometryMode(G_LIGHTING)"}
b6[#b6+1]={"gsSPSetGeometryMode(G_FRESNEL_ALPHA_EXT)"}
b6[#b6+1]={"gsSPFresnel(%i, %i)",0,ru}
if seed~=nil then b6[#b6+1]={"gsSPVertex(%v, %i, 0)",seed,forge.GHOST_SEED_VERTS}end
b6[#b6+1]={"gsDPSetRenderMode(%i, %i)",GC,GD}
b6[#b6+1]={"gsSPDisplayList(%g)",KD}
end
local function eV(p4,kind)
local G=forge.ghost
kind=kind or"solid"
local j9=G.wrappers
if kind~="solid"then
G.kinds=G.kinds or{}
G.kinds[kind]=G.kinds[kind]or{}
j9=G.kinds[kind]
end
local w=j9[p4]
if w==false then return nil end
if w~=nil then return w end
if gfx_create==nil or gfx_get_command==nil or gfx_set_command==nil then return nil end
G.n=G.n+1
local RM=forge.GHOST_RENDER
local eO={}
local rv=kind~="solid"and kind~="thin"and kind~="decal"
local base=rv and kind:sub(1,-5)or kind
if base=="solid"then forge.ghost_pass(eO,p4,0,RM.depth1,RM.depth2,rv)end
if base=="decal"then
forge.ghost_pass(eO,p4,forge.GHOST_ALPHA,RM.decal1,RM.decal2,rv)
else
forge.ghost_pass(eO,p4,forge.GHOST_ALPHA,RM.xlu1,RM.xlu2,rv)
end
eO[#eO+1]={"gsSPClearGeometryMode(G_FRESNEL_ALPHA_EXT)"}
eO[#eO+1]={"gsSPEndDisplayList()"}
local ok,g=pcall(gfx_create,"of_forge_ghost_"..G.n,#eO)
if not ok or g==nil then
j9[p4]=false
return nil
end
for i,c in ipairs(eO)do
local vD=gfx_get_command(g,i-1)
if vD==nil or not pcall(gfx_set_command,vD,table.unpack(c))then
if gfx_delete~=nil then pcall(gfx_delete,g)end
j9[p4]=false
return nil
end
end
j9[p4]=g
return g
end
function forge.ghost_free_wrappers()
local G=forge.ghost
local mO={G.wrappers}
for _,Cd in pairs(G.kinds or{})do mO[#mO+1]=Cd end
for _,Ce in ipairs(mO)do
for _,g in pairs(Ce)do
if g~=false and gfx_delete~=nil then pcall(gfx_delete,g)end
end
end
G.wrappers,G.kinds,G.stash,G.envOf={},{},{},{}
end
forge.ghost_wrapper=eV
local function gd(root,out,depth)
out=out or{}
depth=depth or 0
if root==nil or depth>24 then return out end
if forge.GN_HAS_DISPLAY_LIST[root.type or-1]then
out[#out+1]=root
end
local first=root.children
local child=first
local guard=0
while child~=nil and guard<64 do
gd(child,out,depth+1)
child=child.next
guard=guard+1
if child==first then break end
end
return out
end
local function b7()
local G=forge.ghost
for node,was in pairs(G.hooked)do node.hookProcess=was end
G.hooked={}
end
local function g7(o,keep)
local G=forge.ghost
if not keep then b7()end
local root=o~=nil and o.header~=nil and o.header.gfx.sharedChild or nil
if root==nil then return false end
for _,node in ipairs(gd(root))do
if G.hooked[node]==nil then
G.hooked[node]=node.hookProcess
node.hookProcess=1
end
end
return true
end
forge.petDress=nil
function forge.pet_dress_of(model)
if model==nil then return nil end
local cn=forge.petDress
if cn==nil then
cn={}
forge.petDress=cn
local list=OF.pets~=nil and OF.pets.CATALOGUE or nil
for _,row in ipairs(list or{})do
if row.model~=nil and row.anims~=nil and cn[row.model]==nil then
cn[row.model]=row
end
end
end
return cn[model]
end
function forge.dress_like_pet(o,model,look)
if o==nil then return false end
o.oOpacity=255
if look~=nil and look.anims~=nil and gObjectAnimations~=nil then
local rw=gObjectAnimations[look.anims]
if rw~=nil then
o.oAnimations=rw
if type(obj_init_animation_with_accel_and_sound)=="function"then
obj_init_animation_with_accel_and_sound(o,look.idle or 0,look.accel or 1.0)
end
return true
end
end
if OF.foes~=nil and type(OF.foes.pose_as)=="function"and OF.foes.pose_as(o,model)~=nil then
return true
end
local row=forge.pet_dress_of(model)
if row==nil or gObjectAnimations==nil then return false end
local rA=gObjectAnimations[row.anims]
if rA==nil then return false end
if row.fields~=nil then
for name,value in pairs(row.fields)do o[name]=value end
end
o.oAnimations=rA
if type(obj_init_animation_with_accel_and_sound)=="function"then
obj_init_animation_with_accel_and_sound(o,row.idle or 0,row.idleAccel or 1.0)
end
return true
end
hook_event(HOOK_ON_OBJECT_UNLOAD,function(o)
local G=forge.ghost
if o==nil or next(G.hooked)==nil then return end
if o==G.obj or(G.mine~=nil and G.mine[o]~=nil)then b7()end
end,{group="FREE",lend="of_forge.lua"})
forge.ghost_unhook=b7
function forge.ghost_drop()
local G=forge.ghost
G.dressed=nil
if G.mine==nil then G.mine={}end
if G.obj==nil and G.parts==nil and next(G.mine)==nil and next(G.hooked)==nil then
G.model,G.key=nil,nil
return
end
local function vE(o)
if o==nil or o.activeFlags==0 or(G.token~=nil and o.oInteractionSubtype~=G.token)then return end
local g=o.header~=nil and o.header.gfx or nil
if g~=nil then g.node.flags=g.node.flags&~(GRAPH_RENDER_ACTIVE or 1)end
if obj_mark_for_deletion~=nil then obj_mark_for_deletion(o)end
end
if G.obj~=nil then
vE(G.obj)
G.obj=nil
end
for _,p in ipairs(G.parts or{})do vE(p)end
G.parts,G.mine=nil,{}
G.model,G.key=nil,nil
b7()
end
if type(hook_event)=="function"and HOOK_BEFORE_GEO_PROCESS~=nil and HOOK_ON_GEO_PROCESS~=nil then
hook_event(HOOK_BEFORE_GEO_PROCESS,function(node)
local G=forge.ghost
if G.obj==nil or node==nil or G.hooked[node]==nil or forge.GHOST_LOOK==false then return end
if geo_get_current_object==nil then return end
local rB=geo_get_current_object()
if rB==nil or(rB~=G.obj and(G.mine==nil or G.mine[rB]==nil))then return end
if not forge.GN_HAS_DISPLAY_LIST[node.type or-1]then return end
local S=OF.stretch
local shape=S~=nil and S.geo_wrap_first~=nil and S.geo_wrap_first(node)
local mP=cast_graph_node(node)
local own=mP~=nil and mP.displayList or nil
local p5=own
local vF=OF.forgetint
if p5~=nil and vF~=nil and vF.ghost_list~=nil then
local oI=vF.ghost_list(rB,p5)
if oI~=nil then p5=oI end
end
local kind=forge.GHOST_CLASS[(node.flags>>8)&0xFF]or"solid"
local oJ=kind
if p5~=nil and forge.ghost_env_alpha(p5)then kind=kind.."+env"end
local w=p5~=nil and eV(p5,kind)or nil
if w==nil then
if shape then S.geo_unhold(node)end
return
end
G.stash[node]={mP,own,node.flags,shape}
mP.displayList=w
node.flags=(node.flags&0xFF)|(forge.GHOST_LAYER[oJ]<<8)
end,{group="FREE",lend="of_forge.lua",busyOf={forge.ghost,"hooked"}})
hook_event(HOOK_ON_GEO_PROCESS,function(node)
local G=forge.ghost
local s=node~=nil and G.stash[node]or nil
if s==nil then return end
s[1].displayList=s[2]
node.flags=s[3]
if s[4]then OF.stretch.geo_unhold(node)end
G.stash[node]=nil
end,{group="FREE",lend="of_forge.lua",busyOf={forge.ghost,"stash"}})
end
function forge.thing_yaw(key,x,z,m)
m=m or gMarioStates[0]
if forge.PREVIEW_FLAT~=nil and forge.PREVIEW_FLAT[key]and gLakituState~=nil
and gLakituState.pos~=nil and atan2s~=nil then
return atan2s(gLakituState.pos.z-z,gLakituState.pos.x-x)
end
local face=m~=nil and m.faceAngle~=nil and m.faceAngle.y or 0
local row=OF.util.asks(OF.spawner,"find")and OF.spawner.find(key)or nil
if not forge.faces_away(key)and not(row~=nil and row.turn~=nil)then face=face+0x8000 end
return(face+(forge.aimTurn or 0))%0x10000
end
forge.FACE_AWAY_FAMILIES={rides=true,maker=true}
forge.FACE_AWAY={ftboost=true,ftbelt=true,ftfan=true,ftring=true,ftpullstar=true,
fjoneway=true,starsling=true,catapult=true,fgrail=true,fgzip=true,clearpipe=true,
mvsnake=true,mvsnakelong=true,ftgravpad=true}
function forge.faces_away(key)
if key==nil then return true end
if forge.FACE_AWAY[key]then return true end
if forge.is_block_key(key)then return true end
local entry=OF.util.asks(OF.spawner,"find")and OF.spawner.find(key)or nil
if entry==nil then return true end
if entry.mover then return true end
local rC=entry.family
if rC==nil and OF.util.asks(OF.forgecat,"of")then
local zA=OF.forgecat.of(key)
rC=zA~=nil and zA.family or nil
end
return rC~=nil and forge.FACE_AWAY_FAMILIES[rC]==true
end
forge.aimTurn=0
forge.aimLift=0
forge.AIM_LIFT_MAX=1200
function forge.aiming_kind()
return forge.held==nil and not forge.build_live()and not forge.select_live()
and forge.in_hand()~=nil
end
function forge.thing_pose(key,x,y,z,yaw)
if key~="clearpipe"or x==nil or not OF.util.asks(OF.forgeplay,"pipe_join_byte")then return yaw,0 end
local entry=OF.spawner.find(key)
local v=entry~=nil and OF.spawner.chosen(entry)or nil
if v==nil then return yaw,0 end
local lw=(math.floor((yaw or 0)/0x4000+0.5)%4)*0x4000
local GF,KE=OF.forgeplay.pipe_join_byte(v.value,x,y,z,lw)
if GF==nil then return lw,0 end
return GF,KE or 0
end
function forge.place_verdict(m)
m=m or gMarioStates[0]
if m==nil or not forge.open then return false,nil end
if forge.held~=nil or forge.select_live()then return false,nil end
local kind,key,x,y,z,yaw
if forge.build_live()then
if forge.build_tool~=nil and forge.build_tool~="lay"then return false,nil end
key=forge.build_place_key()
if key==nil then return false,nil end
x,y,z=forge.lay_cell(m)
if x==nil then return false,nil end
yaw,kind=forge.build_yaw(),"block"
else
if forge.current_tool()~="things"then return false,nil end
key=forge.in_hand()
local mQ
if m==gMarioStates[0]then mQ=forge.aimed_at()else mQ=forge.target(m)end
if key==nil or mQ~=nil then return false,nil end
x,y,z=ax(m)
x,y,z=forge.grounded_xyz(key,x,y,z,m)
x,y,z=forge.snap_xyz(key,x,y,z)
if key=="clearpipe"and OF.util.asks(OF.forgeplay,"pipe_next_cell")then
local GG,KF,KG=OF.forgeplay.pipe_next_cell(x,y,z)
if GG~=nil then x,y,z=GG,KF,KG end
end
yaw,kind=forge.thing_yaw(key,x,z,m),"thing"
local pitch
yaw,pitch=forge.thing_pose(key,x,y,z,yaw)
forge.verdictPitch=pitch
end
local why=nil
if not OF.perms.can("spawn_object")then
why="Your rank cannot place"
elseif OF.util.asks(OF.spawner,"free")and forge.headroom_now()<1 then
why="No room left in this level"
elseif kind=="block"and forge.cell_here(x,y,z)~=nil then
why="Taken - aim at a free side"
elseif kind=="thing"then
local entry=OF.spawner.find(key)
if entry~=nil and entry.water and OF.util.asks(OF.spawner,"has_water")
and not OF.spawner.has_water(x,z)then
why="Only in water - aim at a lake"
elseif key=="clearpipe"and OF.util.asks(OF.forgeplay,"pipe_taken")
and OF.forgeplay.pipe_taken(x,y,z)~=nil then
why="Taken - aim at the open end"
end
end
return why==nil,why,x,y,z,key,yaw,kind
end
forge.drawnScale={}
function forge.ghost_scale(key,entry,look,k)
if look~=nil and look.scale~=nil then return k*look.scale end
local S=OF.spawner
if key~=nil and OF.util.asks(S,"keeps_size")and not S.keeps_size(key)then
local iV=forge.drawnScale[key]
local vG=S.LOOP_SCALE~=nil and S.LOOP_SCALE[key]
if type(vG)=="table"and OF.util.asks(S,"loop_scale_of")then return S.loop_scale_of(key,entry)or 1.0 end
if iV==nil then
for i=#forge.placed,math.max(1,#forge.placed-32),-1 do
local e=forge.placed[i]
local o=e~=nil and e.object or nil
local rD=o~=nil and o.header~=nil and o.header.gfx or nil
if e.key==key and o~=nil and o~=forge.held and o.activeFlags~=0
and(tonumber(o.oTimer)or 0)>=2 and rD~=nil and rD.scale~=nil
and(tonumber(rD.scale.x)or 0)>0 then
iV=rD.scale.x
forge.drawnScale[key]=iV
break
end
end
end
return iV or(S.LOOP_SCALE~=nil and S.LOOP_SCALE[key])or 1.0
end
local oK=1.0
if entry~=nil and OF.util.asks(S,"native_scale_of")then oK=S.native_scale_of(entry.bhv)end
return k*oK
end
forge.ghostDrop={at=-99}
function forge.ghost_update()
local m=gMarioStates[0]
local G=forge.ghost
if forge.open and G.obj~=nil and G.obj.activeFlags~=0
and OF.util.optional("is_game_paused",false)==true then
return true
end
if m==nil or not forge.open or forge.screen_over()or forge.cursor_hidden()
or type(spawn_non_sync_object)~="function"then
forge.ghost_drop()
return false
end
local opened=forge.cell_pass_open()
local ok,why,x,y,z,key,yaw,kind=forge.place_verdict(m)
forge.cell_pass_close(opened)
forge.ghostVerdict={ok=ok,why=why,x=x,y=y,z=z,kind=kind,yaw=yaw,
pitch=kind=="thing"and forge.verdictPitch or 0}
if key==nil then
forge.ghost_drop()
return false
end
local entry=OF.spawner.find(key)
local model,second,params=nil,nil,nil
if entry~=nil then
if OF.util.asks(OF.spawner,"look_of")then
local yv=kind=="thing"and type(forge.block_extra)=="function"
and forge.block_extra(key)or nil
model,second,params=OF.spawner.look_of(entry,yv)
else
model=entry.model
end
end
if model==nil then
forge.ghost_drop()
return false
end
local look=nil
model,look=forge.preview_model(key,model)
if forge.preview_swapped(key)then second,params=nil,nil end
local own=entry~=nil and type(entry.ghost_look)=="function"and entry.ghost_look(entry)or nil
if own~=nil then
if own.model~=nil then model=own.model end
local ka={}
for KH,v in pairs(look or{})do ka[KH]=v end
for KI,v in pairs(own)do ka[KI]=v end
look=ka
end
if forge.GHOST_RING[key]then
forge.ghost_drop()
return false
end
if G.obj~=nil and G.obj.oInteractionSubtype~=G.token then G.obj,G.parts,G.mine=nil,nil,{}end
if G.obj==nil or G.obj.activeFlags==0 or G.model~=model or G.key~=key then
forge.ghost_drop()
G.token=((G.token or 0x4F470000)+1)%0x7FFFFFFF
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(rE)
rE.oInteractionSubtype=G.token
rE.oFlags=0
rE.header.gfx.shadowInvisible=true
rE.header.gfx.skipInViewCheck=true
end)
if o==nil then return false end
G.obj,G.model=o,model
g7(o)
G.parts,G.mine={},{}
for _,part in ipairs(look~=nil and look.parts or{})do
local Cf=type(part.model)=="function"and part.model()or part.model
local p=type(Cf)=="number"and OF.slots.spawn_non_sync(id_bhvStaticObject,Cf,x,y,z,function(rF)
rF.oInteractionSubtype=G.token
rF.oFlags=0
rF.header.gfx.shadowInvisible=true
rF.header.gfx.skipInViewCheck=true
end)or nil
if p~=nil then
G.parts[#G.parts+1]=p
G.mine[p]=part
forge.preview_dress(p,Cf,part,nil)
g7(p,true)
end
end
end
local o=G.obj
if second~=nil then o.oBehParams2ndByte=second end
if params~=nil then o.oBehParams=params end
if G.key~=key or G.dressed~=o then
forge.preview_dress(o,model,look,{second=second})
G.dressed=o
end
G.key=key
local k=kind=="thing"and(cp[forge.size]or 1.0)or 1.0
if kind=="thing"and OF.util.asks(OF.spawner,"keeps_size")and not OF.spawner.keeps_size(key)then k=1.0 end
if kind=="thing"and OF.util.asks(OF.spawner,"laid_yaw")then yaw=OF.spawner.laid_yaw(entry,yaw)end
local a=(yaw or 0)*math.pi/0x8000
local s_,GH=math.sin(a),math.cos(a)
local function at(yw,Cg,yx)
yw,Cg,yx=(yw or 0)*k,(Cg or 0)*k,(yx or 0)*k
return x+yw*GH+yx*s_,y+Cg,z-yw*s_+yx*GH
end
local b8=OF.util.lean_frame(0)
local gf=b8==nil and OF.util.on_planet()
if b8==nil and not gf and kind=="thing"and OF.util.asks(OF.spawner,"drops_to_floor")and OF.spawner.drops_to_floor(entry)then
local d=forge.ghostDrop
local now=get_global_timer~=nil and get_global_timer()or 0
local vH
if d.x==x and d.y==y and d.z==z and now-d.at<15 and now>=d.at then
vH=d.fy
else
vH=OF.spawner.floor_under(x,y,z)
d.x,d.y,d.z,d.fy,d.at=x,y,z,vH,now
end
if vH~=nil then y=vH end
end
local lift=entry~=nil and OF.spawner.GRAPH_LIFT~=nil and OF.spawner.GRAPH_LIFT[entry.bhv]or 0
local g8,gy,g9=at(look~=nil and look.x,look~=nil and look.y,look~=nil and look.z)
gy=gy+lift
o.oPosX,o.oPosY,o.oPosZ=g8,gy,g9
o.header.gfx.pos.x,o.header.gfx.pos.y,o.header.gfx.pos.z=g8,gy,g9
o.header.gfx.angle.x,o.header.gfx.angle.y,o.header.gfx.angle.z=look~=nil and look.pitch or 0,
((yaw or 0)+(look~=nil and look.yaw or 0))%0x10000,look~=nil and look.roll or 0
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=o.header.gfx.angle.x,o.header.gfx.angle.y,o.header.gfx.angle.z
if b8~=nil then
local M=OF.gravaxes
local dx,dy,dz=M.to_world(b8,g8-x,gy-y,g9-z)
g8,gy,g9=x+dx,y+dy,z+dz
o.oPosX,o.oPosY,o.oPosZ=g8,gy,g9
o.header.gfx.pos.x,o.header.gfx.pos.y,o.header.gfx.pos.z=g8,gy,g9
local A=M.AXES[b8]
local mR=o.header.gfx.angle
mR.x,mR.y,mR.z=M.world_euler(A[1],A[2],A[3],mR.x,mR.y,mR.z)
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=mR.x,mR.y,mR.z
elseif gf then
local dx,dy,dz=OF.util.lean_vec(0,g8-x,gy-y,g9-z)
g8,gy,g9=x+dx,y+dy,z+dz
o.oPosX,o.oPosY,o.oPosZ=g8,gy,g9
o.header.gfx.pos.x,o.header.gfx.pos.y,o.header.gfx.pos.z=g8,gy,g9
local mS=o.header.gfx.angle
mS.x,mS.y,mS.z=OF.util.lean_angles(0,mS.x,mS.y,mS.z)
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=mS.x,mS.y,mS.z
end
local vI=forge.ghostVerdict~=nil and forge.ghostVerdict.pitch or 0
if vI~=nil and vI~=0 and OF.util.asks(OF.forgeplay,"pipe_rot_dir")then
local h=(OF.forgeplay.PIPE_CELL or 200)/2
local KJ,KK,KL=OF.forgeplay.pipe_rot_dir({0,h,0},yaw or 0,vI)
g8,gy,g9=g8-KJ,gy+h-KK,g9-KL
o.oPosX,o.oPosY,o.oPosZ=g8,gy,g9
o.header.gfx.pos.x,o.header.gfx.pos.y,o.header.gfx.pos.z=g8,gy,g9
o.header.gfx.angle.x=vI
o.oFaceAnglePitch=vI
end
local Ch=forge.ghost_scale(key,entry,look,k)
o.header.gfx.scale.x,o.header.gfx.scale.y,o.header.gfx.scale.z=Ch,Ch,Ch
local mT=kind=="thing"and OF.spawner.LOOP_AXES~=nil and OF.spawner.LOOP_AXES[key]or nil
if mT~=nil then
local s3=o.header.gfx.scale
s3.x,s3.y,s3.z=mT.x or s3.x,mT.y or s3.y,mT.z or s3.z
end
for p,part in pairs(G.mine or{})do
if p.activeFlags~=0 and p.oInteractionSubtype==G.token then
local yy,py,yz
if type(part.offset)=="function"then yy,py,yz=at(part.offset(yaw))else yy,py,yz=at(part.x,part.y,part.z)end
p.oPosX,p.oPosY,p.oPosZ=yy,py,yz
p.header.gfx.pos.x,p.header.gfx.pos.y,p.header.gfx.pos.z=yy,py,yz
p.header.gfx.angle.x,p.header.gfx.angle.y,p.header.gfx.angle.z=
part.pitch or 0,((yaw or 0)+(part.yaw or 0))%0x10000,part.roll or 0
p.oFaceAnglePitch,p.oFaceAngleYaw,p.oFaceAngleRoll=
p.header.gfx.angle.x,p.header.gfx.angle.y,p.header.gfx.angle.z
local Ci=k*(part.scale or 1)
p.header.gfx.scale.x,p.header.gfx.scale.y,p.header.gfx.scale.z=Ci,Ci*(part.scaleY or 1),Ci*(part.scaleZ or 1)
end
end
return true
end
hook_event(HOOK_UPDATE,function()
if OF.util.asks(OF.pickgrid,"tick")then OF.pickgrid.tick()end
forge.preview_update()
forge.ghost_update()
end,{group="FREE",lend="of_forge.lua"})
function forge.draw_ghost_reason()
local v=forge.ghostVerdict
if v==nil or v.ok or v.why==nil or v.x==nil then return false end
if djui_hud_world_pos_to_screen_pos==nil then return false end
local out={x=0,y=0,z=0}
local cell=((OF.spawner or{}).BUILD_CELL)or 200
if not OF.util.world_screen({x=v.x,y=v.y+(v.kind=="block"and cell or 120),z=v.z},out)then
return false
end
local vJ=OF.lang.t(v.why)
local w=OF.util.width(vJ,0.5)
local c=forge.GHOST_NO
OF.util.plate(out.x-w*0.5-6,out.y-28,w+12,20,{alpha=210})
OF.util.text(vJ,out.x-w*0.5,out.y-26,0.5,c[1],c[2],c[3],255)
return true
end
function forge.draw_face_points(m)
if not forge.build_live()then return 0 end
local oM=forge.face_aim(m)
local p6,s4,s5
if oM~=nil and oM.hx~=nil then
p6,s4,s5=oM.hx,oM.hy,oM.hz
else
p6,s4,s5=forge.cell_cursor(m)
end
if p6==nil or forge.cell_here(p6,s4,s5)==nil then return 0 end
if djui_hud_world_pos_to_screen_pos==nil then return 0 end
local cell=((OF.spawner or{}).BUILD_CELL)or 200
local half=cell*0.5
local KM,KN,KO=forge.lay_cell(m)
local drawn=0
local out={x=0,y=0,z=0}
for _,n in ipairs({{1,0,0},{-1,0,0},{0,1,0},{0,-1,0},{0,0,1},{0,0,-1}})do
local GI,GJ,GK=n[1]*cell,n[2]*cell,n[3]*cell
if forge.cell_here(p6+GI,s4+GJ,s5+GK)==nil then
local p={x=p6+n[1]*half,y=s4+half+n[2]*half,z=s5+n[3]*half}
if OF.util.world_screen(p,out)then
local here=KM==p6+GI and KN==s4+GJ and KO==s5+GK
local size=here and 9 or 5
local c=here and forge.GHOST_OK or{255,255,255}
OF.util.plate(out.x-size*0.5-1,out.y-size*0.5-1,size+2,size+2,{alpha=200})
OF.util.rect(out.x-size*0.5,out.y-size*0.5,size,size,c[1],c[2],c[3],here and 255 or 170)
drawn=drawn+1
end
end
end
return drawn
end
forge.gizmo={drag=nil,fromX=0,fromY=0,fromYaw=0,fromLift=0,ring=nil}
forge.heldLift=0
forge.GIZMO_GRAB_PX=14
function forge.gizmo_geometry(o)
if o==nil or djui_hud_world_pos_to_screen_pos==nil then return nil end
local radius=a7*(cp[forge.size]or 1.0)
local base={x=o.oPosX,y=o.oPosY,z=o.oPosZ}
local c={x=0,y=0,z=0}
if not OF.util.world_screen(base,c)then return nil end
local vK={}
for i=0,15 do
local a=i*0x1000
local p={x=base.x+sins(a)*radius,y=base.y,z=base.z+coss(a)*radius}
local out={x=0,y=0,z=0}
if OF.util.world_screen(p,out)then vK[#vK+1]={out.x,out.y}end
end
local tip={x=0,y=0,z=0}
local yA=OF.util.world_screen({x=base.x,y=base.y+radius*1.6+80,z=base.z},tip)
return{cx=c.x,cy=c.y,pts=vK,tip=yA and{tip.x,tip.y}or nil,radius=radius,base=base}
end
function forge.gizmo_mouse(m)
local G=forge.gizmo
local o=forge.held
if o==nil or forge.build_live()or not forge.mouse_driving()or forge.foreign_held()then
G.drag=nil
return false
end
local s6,py=forge.pointer()
if s6==nil then return false end
local down=math.floor(tonumber(OF.util.optional("djui_hud_get_mouse_buttons_down",0))or 0)
local s7=math.floor(tonumber(OF.util.optional("djui_hud_get_mouse_buttons_pressed",0))or 0)
local held=L_MOUSE_BUTTON~=nil and OF.util.has_flag(down,L_MOUSE_BUTTON)
local yB=L_MOUSE_BUTTON~=nil and OF.util.has_flag(s7,L_MOUSE_BUTTON)
local geo=forge.gizmo_geometry(o)
if G.drag~=nil then
if not held then G.drag=nil return true end
if G.drag=="turn"and geo~=nil then
local KP=math.atan(G.fromY-geo.cy,G.fromX-geo.cx)
local KQ=math.atan(py-geo.cy,s6-geo.cx)
local steps=math.floor((KQ-KP)/(2*math.pi)*16+0.5)
OF.spawner.face(o,(G.fromYaw-steps*co)%0x10000)
elseif G.drag=="lift"then
forge.heldLift=OF.util.clamp(G.fromLift+(G.fromY-py)*3,-600,1200)
end
return true
end
if not yB or geo==nil then return false end
if geo.tip~=nil and math.abs(s6-geo.tip[1])<=forge.GIZMO_GRAB_PX
and math.abs(py-geo.tip[2])<=forge.GIZMO_GRAB_PX then
G.drag,G.fromX,G.fromY,G.fromLift="lift",s6,py,forge.heldLift
return true
end
for _,p in ipairs(geo.pts)do
if(s6-p[1])^2+(py-p[2])^2<=forge.GIZMO_GRAB_PX^2 then
G.drag,G.fromX,G.fromY,G.fromYaw="turn",s6,py,o.oFaceAngleYaw or 0
return true
end
end
return false
end
function forge.draw_gizmo()
local o=forge.held
if o==nil or forge.build_live()then return false end
local gold=OF.util.gold()
local vL=forge.ghost_alpha()
local radius=a7*(cp[forge.size]or 1.0)
local base={x=o.oPosX,y=o.oPosY,z=o.oPosZ}
forge.cursor_ring("held",base,radius,gold.r,gold.g,gold.b,math.floor(vL))
if not forge.mouse_driving()or forge.foreign_held()then return true end
local geo=forge.gizmo_geometry(o)
if geo==nil then return true end
local G=forge.gizmo
local lit=G.drag=="turn"
for i,p in ipairs(geo.pts)do
if i%4==1 then
local size=lit and 10 or 8
OF.util.plate(p[1]-size*0.5-1,p[2]-size*0.5-1,size+2,size+2,{alpha=210})
OF.util.rect(p[1]-size*0.5,p[2]-size*0.5,size,size,gold.r,gold.g,gold.b,255)
end
end
OF.util.world_arrow({x=base.x,y=base.y+radius*1.6,z=base.z},80,3,
gold.r,gold.g,gold.b,G.drag=="lift"and 255 or 190)
return true
end
local function ft()
if not forge.select_live()then return end
local gold=OF.util.gold()
local box=forge.selection()
if box~=nil then
bk(box,2,gold,150)
else
local first=forge.mark_at(1)
if first~=nil then
OF.util.world_ring(first,fs,12,2,
gold.r,gold.g,gold.b,200)
end
end
local frame=forge.group_frame()
if frame==nil or frame.minX==nil then return end
bk(frame,4,gold,235)
local pivot={x=frame.x,y=frame.y,z=frame.z}
OF.util.world_ring(pivot,cf,16,3,
gold.r,gold.g,gold.b,215)
OF.util.world_wedge(pivot,cf*1.6,frame.yaw,
fZ,10,3,gold.r,gold.g,gold.b,175)
end
local cy={speed=32,step=3,frames=90,refresh=5,
screen={x=0,y=0,z=0},at={x=0,y=0,z=0}}
forge.JUMP_ARCS={
{name="jump",up=42,per=0.25,keep=0.8,cap=32,gravity=4},
{name="double",up=52,per=0.25,keep=0.8,cap=32,gravity=4},
{name="triple",up=69,per=0,keep=0.8,cap=32,gravity=4},
{name="long jump",up=30,per=0,keep=1.5,top=48,cap=48,gravity=2},
{name="backflip",up=62,per=0,back=16,cap=32,gravity=4},
}
cy.cache={ticks=cy.refresh,list=nil}
function forge.engine_running_apex()
local yC,y,p7=42+cy.speed*0.25,0,0
while yC>0 do
y=y+yC
yC=yC-4
if y>p7 then p7=y end
end
return p7
end
function forge.arc_gravity_scale()
local vM,measured=forge.jump_apex()
local engine=forge.engine_running_apex()
if not measured or vM<=engine then return 1 end
return engine/vM
end
function forge.jump_arcs(x,y,z,yaw)
local KR,KS=sins(yaw or 0),coss(yaw or 0)
local scale=forge.arc_gravity_scale()
local out={}
for _,arc in ipairs(forge.JUMP_ARCS)do
local speed=cy.speed
local yD=arc.up+speed*arc.per
local cz
if arc.back~=nil then
cz=-arc.back
else
cz=math.min(speed*arc.keep,arc.top or 999)
end
local yE,py,yF=x,y+2,z
local points={{x=yE,y=py,z=yF}}
local p8,oN=py,false
for frame=1,cy.frames do
if cz>=0 then
cz=math.max(0,cz-0.35)+1.5
if cz>arc.cap then cz=cz-1 end
if cz>arc.cap+1 then cz=arc.cap+1 end
else
cz=math.min(0,cz+0.35)
if cz<-16 then cz=cz+2 end
end
local GL,GM,GN=yE+KR*cz,py+yD,yF+KS*cz
yD=math.max(yD-arc.gravity*scale,-75)
if collision_find_surface_on_ray~=nil and(frame%cy.step==0 or yD<0)then
local last=points[#points]
local kb=collision_find_surface_on_ray(last.x,last.y,last.z,
GL-last.x,GM-last.y,GN-last.z)
if kb~=nil and kb.surface~=nil and frame>1 then
table.insert(points,{x=kb.hitPos.x,y=kb.hitPos.y,z=kb.hitPos.z})
oN=true
break
end
end
yE,py,yF=GL,GM,GN
if py>p8 then p8=py end
if frame%cy.step==0 then table.insert(points,{x=yE,y=py,z=yF})end
if py<y-600 then break end
end
table.insert(out,{name=arc.name,points=points,apex=p8-(y+2),
landed=oN})
end
return out
end
local function ha(gold)
if not forge.guide_on()then return end
local m=gMarioStates[0]
if m==nil or m.pos==nil then return end
local bP=cy.cache
bP.ticks=bP.ticks+1
if bP.list==nil or bP.ticks>=cy.refresh then
bP.ticks=0
bP.list=forge.jump_arcs(m.pos.x,m.pos.y,m.pos.z,
m.faceAngle~=nil and m.faceAngle.y or 0)
end
local drawn=0
for k,arc in ipairs(bP.list)do
local rG=math.max(90,220-(k-1)*30)
for i=2,#arc.points do
OF.util.world_line(arc.points[i-1],arc.points[i],2,
gold.r,gold.g,gold.b,rG)
drawn=drawn+1
end
local top=nil
for _,p in ipairs(arc.points)do
if top==nil or p.y>top.y then top=p end
end
if top~=nil and OF.util.world_screen~=nil and OF.util.world_label~=nil then
cy.at.x,cy.at.y,cy.at.z=top.x,top.y+30,top.z
if OF.util.world_screen(cy.at,cy.screen)then
OF.util.world_label(cy.screen.x,cy.screen.y,
OF.lang.fill("@ @",OF.lang.t(arc.name),tostring(math.floor(arc.apex))),
0.45,255,255,255,rG)
end
end
end
return drawn
end
hook_event(HOOK_ON_LEVEL_INIT,function()
cy.cache.list=nil
if forge.forget_legend~=nil then forge.forget_legend()end
end,{group="FREE",lend="of_forge.lua"})
local gA=10
local hM=34
local iE=16
local kc=12
local b9=15
local fu=30
local d3=260
local bD=b9
local df=0
local bE={}
local function iF()
bE={}
if OF.util.binding("obj_get_first_with_behavior_id")==nil then return end
if OF.util.binding("obj_get_next_with_same_behavior_id")==nil then return end
for index,id in ipairs(dJ)do
if id~=nil then
local object=obj_get_first_with_behavior_id(id)
local guard=0
while object~=nil and guard<64 do
if object.activeFlags~=0 then
table.insert(bE,{
x=object.oPosX or 0,
y=object.oPosY or 0,
z=object.oPosZ or 0,
name=f0[index],
})
end
object=obj_get_next_with_same_behavior_id(object)
guard=guard+1
end
end
end
end
hook_event(HOOK_UPDATE,function()
if not forge.open then
if#bE>0 then bE={}end
bD=b9
return
end
df=df+1
bD=bD+1
if bD<b9 then return end
bD=0
iF()
end,{group="FREE",lend="of_forge.lua"})
function forge.warp_spots()
return bE
end
local function fv()
if#bE==0 then return end
local m=gMarioStates[0]
if m==nil then return end
local near={}
for _,spot in ipairs(bE)do
local dx,dy,dz=spot.x-m.pos.x,spot.y-m.pos.y,spot.z-m.pos.z
table.insert(near,
{spot=spot,away=dx*dx+dy*dy+dz*dz})
end
table.sort(near,function(a,b)return a.away<b.away end)
local gold=OF.util.gold()
local yG=hM
+iE*math.sin(df*0.13)
for index,entry in ipairs(near)do
if index>kc then break end
local spot=entry.spot
OF.util.world_ring(spot,yG,gA,2,
gold.r,gold.g,gold.b,200)
local tip={x=spot.x,y=spot.y+fu,z=spot.z}
OF.util.world_arrow(tip,d3,3,
gold.r,gold.g,gold.b,225)
if forge.WARP_LABELS==true and spot.name~=nil then
local out={x=0,y=0,z=0}
local above={x=spot.x,
y=spot.y+fu+d3+40,
z=spot.z}
if OF.util.world_screen(above,out)then
local yH=OF.lang.t(spot.name)
OF.util.world_label(out.x,out.y,yH,0.4,255,255,255,225)
end
end
end
end
local kd=15
local hN=8
local cD,hb,eW=nil,0,-1
local cb=0
local function d4(placed)
cb=cb+1
if cD==nil or placed~=eW
or cb-hb>=hN then
cD=forge.headroom()
hb=cb
eW=placed
end
return cD
end
function forge.headroom_now()
return d4(forge.count())or 0
end
local mU="   "
local function bI(parts)
table.insert(parts,{text=mU,r=190,g=190,b=190})
end
local cc
do
local held={parts=nil}
local function iG(v)
if held.parts==nil then return false end
for k=1,11 do
if held[k]~=v[k]then return false end
end
return held.fill==OF.lang.fill and held.t==OF.lang.t
end
local now={}
function cc()
local placed=forge.count()
local v=now
v[1]=placed
v[2]=d4(placed)
v[3]=forge.restorable_count()
v[4]=forge.undone_count()
v[5]=forge.borrowed_count()
local vN=forge.select_live()and true or false
v[6]=vN
v[7],v[8],v[9],v[10],v[11],v[12]=nil,nil,nil,nil,nil,nil
if vN then
local gold=OF.util.gold()
v[7]=forge.group_count()
v[8]=forge.marks()
if v[7]<=0 and v[8]>=2 then v[9]=forge.selected_count()end
v[10]=forge.clipboard_count()
v[11]=gold.r*65536+gold.g*256+gold.b
v[12]=gold
end
if iG(v)then return held.parts end
local parts={}
table.insert(parts,{text=OF.lang.fill("@ placed",placed),
r=235,g=235,b=235})
local free=v[2]
if free~=nil then
bI(parts)
local r,g,b=190,230,190
if free<=0 then
r,g,b=255,120,110
elseif free<=kd then
r,g,b=255,200,120
end
table.insert(parts,{text=OF.lang.fill("@ left",free),
r=r,g=g,b=b})
end
local deleted=v[3]
if deleted>0 then
bI(parts)
table.insert(parts,{text=OF.lang.fill("L+B brings @ back",deleted),
r=255,g=190,b=190})
end
local lx=v[4]
if lx>0 then
bI(parts)
table.insert(parts,{text=OF.lang.fill("@ to put back",lx),
r=200,g=210,b=240})
end
local moved=v[5]
if moved>0 then
bI(parts)
table.insert(parts,{
text=OF.lang.fill("@ of the level's moved",moved),
r=255,g=210,b=150})
end
if vN then
local gold=v[12]
local oO=v[7]
local ke
if oO>0 then
ke=OF.lang.fill("@ in hand",oO)
elseif v[8]>=2 then
ke=OF.lang.fill("@ in the box",v[9])
elseif v[8]==1 then
ke=OF.lang.t("one corner down")
else
ke=OF.lang.t("no box yet")
end
bI(parts)
table.insert(parts,{text=ke,r=gold.r,g=gold.g,b=gold.b})
local copied=v[10]
if copied>0 then
bI(parts)
table.insert(parts,{text=OF.lang.fill("@ copied",copied),
r=200,g=210,b=240})
end
end
for k=1,11 do held[k]=v[k]end
held.fill,held.t=OF.lang.fill,OF.lang.t
held.parts=parts
forge.segmentsBuilt=(forge.segmentsBuilt or 0)+1
return parts
end
end
forge.status_segments=cc
forge.LEGEND_PAD=6
forge.LEGEND_EDGE=16
forge.LEGEND_INSET=4
function forge.legend_items(line)
local out={}
if type(line)~="string"or line==""then return out end
local s=line:gsub("%s%s%s+","\31")
for piece in s:gmatch("[^\31]+")do
piece=piece:match("^%s*(.-)%s*$")
if piece~=""then out[#out+1]=piece end
end
return out
end
do
local cK={}
local function kG(title,oP,GO,live,Cj,GP,z)
local h=cK
if h.out==nil or h.title~=title or h.kbm~=GO or h.live~=live or h.idle~=Cj
or h.aim~=GP or h.z~=z or h.items~=forge.legend_items or h.words~=forge.kbm_words then
return false
end
for k=1,4 do
local line=oP~=nil and oP[k]or nil
local text=type(line)=="table"and line.text or nil
if h[k]~=text then return false end
end
return true
end
function forge.legend_lines(title,hc,kf)
local vO=forge.legend_kbm()and true or false
local live=forge.build_live()and true or false
local vP=forge.held==nil
local zB=forge.mouse_aim_mode
local z=vO and forge.z_word()or nil
if kG(title,hc,vO,live,vP,zB,z)then
cK.out.status=kf or{}
return cK.out
end
local out=forge.legend_lines_fresh(title,hc,kf)
local h=cK
h.out,h.title,h.kbm,h.live,h.idle,h.aim,h.z=out,title,vO,live,vP,zB,z
h.items,h.words=forge.legend_items,forge.kbm_words
for k=1,4 do
local line=hc~=nil and hc[k]or nil
h[k]=type(line)=="table"and line.text or nil
end
forge.legendBuilt=(forge.legendBuilt or 0)+1
return out
end
end
function forge.legend_lines_fresh(title,oQ,p9)
local out={title={},items={},raw={},status=p9 or{}}
if type(title)=="string"and title~=""then
local mode,rest=title:match("^(.-)%s+%-%s+(.+)$")
if mode~=nil then
out.title[1]=mode
for _,item in ipairs(forge.legend_items(rest))do out.items[#out.items+1]=item end
else
out.title[1]=title
end
end
for k=1,4 do
local line=oQ~=nil and oQ[k]or nil
if type(line)=="table"and type(line.text)=="string"then
for _,item in ipairs(forge.legend_items(line.text))do
out.items[#out.items+1]=item
end
end
end
for i,item in ipairs(out.items)do out.raw[i]=item end
if forge.legend_kbm()then
out.kbm=true
for i,item in ipairs(out.items)do out.items[i]=forge.kbm_words(item)end
if forge.build_live()and forge.held==nil then
out.items[#out.items+1]=OF.lang.t("wheel: shape")
out.raw[#out.raw+1]="wheel: shape"
end
if forge.mouse_aim_mode=="pointer"then
out.items[#out.items+1]=OF.lang.t("middle drag: look around")
out.raw[#out.raw+1]="middle drag: look around"
end
end
local kept,hO,seen={},{},{}
for i,item in ipairs(out.items)do
if not seen[item]then
seen[item]=true
kept[#kept+1]=item
hO[#hO+1]=out.raw[i]
end
end
out.items=kept
out.raw=hO
return out
end
forge.KBM_WORDS={
{"L+R+X","Y+X"},
{"L+X","L+X"},
{"R+X","R+X"},
{"hold L+R","hold Y"},
{"hold Y","hold Y"},
{"tap Y","middle click"},
{"L+R+C","Y+Camera"},
{"L+R+B","Y+click"},
{"L+R+Z","Y+{Z}"},
{"L+right stick","L+Camera"},
{"R+right stick","R+wheel"},
{"L+Z / R+Z","L / R+{Z}"},
{"L+stick","L+Move"},
{"R+stick","R+Move"},
{"L+B","L+click"},
{"L+Z","L+{Z}"},
{"R+Z","R+{Z}"},
{"up or down: upside down","L+middle click: upside down"},
{"R+A","R+Jump"},
}
function forge.z_word()
local input=OF.input
if input~=nil and type(input.button_said)=="function"then
local word=input.button_said("Z","kbm")
if word~=nil then return word end
end
return"Crouch"
end
function forge.jump_word()
local input=OF.input
if input~=nil and type(input.button_said)=="function"then
local word=input.button_said("A","kbm")
if word~=nil then return word end
end
return"Jump"
end
function forge.kbm_words(text)
if type(text)~="string"then return text end
local out=text
if forge.build_live()and out:find("R+B",1,true)==1 then
out="right click"..out:sub(4)
end
if forge.build_live()and out:find("L+right stick",1,true)==1 then
out="L+wheel"..out:sub(14)
end
for _,pair in ipairs(forge.KBM_WORDS)do
local at=out:find(pair[1],1,true)
while at~=nil do
out=out:sub(1,at-1)..pair[2]..out:sub(at+#pair[1])
at=out:find(pair[1],at+#pair[2],true)
end
end
if out:find("R+B",1,true)==1 then out="R+click"..out:sub(4)end
if out:find("B:",1,true)==1 then out="click:"..out:sub(3)end
if out:find("Z:",1,true)==1 then out="{Z}:"..out:sub(3)end
if out:find("{Z}",1,true)~=nil then
local z=forge.z_word()
out=out:gsub("{Z}",function()return z end)
end
return out
end
function forge.legend_kbm()
local vQ=OF.hud
if vQ~=nil and type(vQ.glyph_set)=="function"then return vQ.glyph_set()=="kbm"end
return OF.util.asks(OF.input,"device")and OF.input.device()=="mouse"
end
forge.CARD={
pad=24,
gap=12,
row=26,
rule=10,
maxW=520,
edge=24,
chip=22,
}
forge.LEGEND_SPECS={
["B"]={pad="B",key="MouseL",literal=true},
["R+B"]={pad="R+B",key="MouseR",literal=true},
["L+B"]={pad="L+B",key="L+MouseL",literal=true},
["L+R+B"]={pad="L+R+B",key="Y+MouseL",literal=true},
["X"]={pad="X",key="X"},
["R+X"]={pad="R+X",key="R+X"},
["L+X"]={pad="L+X",key="L+X"},
["L+R+X"]={pad="L+R+X",key="Y+X"},
["Z"]={pad="Z",key="Crouch"},
["L+Z"]={pad="L+Z",key="L+Crouch"},
["R+Z"]={pad="R+Z",key="R+Crouch"},
["L+R+Z"]={pad="L+R+Z",key="Y+Crouch",literal=true},
["R+right stick"]={pad="R+RStick",key="R+Wheel",literal=true},
["L+right stick"]={pad="L+RStick",key="L+Camera",literal=true},
["L+stick"]={pad="L+LStick",key="L+Move",literal=true},
["R+stick"]={pad="R+LStick",key="R+Move",literal=true},
["up or down"]={pad="R+RStick",key="L+MouseM",literal=true},
["hold L+R"]={pad="L+R",key="Y",literal=true,prefix="hold"},
["hold Y"]={pad="Y",key="Y",literal=true,prefix="hold"},
["tap Y"]={pad="Y",key="MouseM",literal=true,prefix="tap"},
["L+R+C"]={pad="L+R+C",key="Y+Camera",literal=true},
["wheel"]={pad="Y",key="Wheel",literal=true},
["R+wheel"]={pad="R+RStick",key="R+Wheel",literal=true},
["middle drag"]={pad="Y",key="MouseM",literal=true},
["middle click"]={pad="Y",key="MouseM",literal=true},
["right click"]={pad="R+B",key="MouseR",literal=true},
["R+Y"]={pad="R+Y",key="MouseR",literal=true},
["R+A"]={pad="R+A",key="R+Jump",literal=true},
["drag the ring"]={pad="R+RStick",key="MouseL",literal=true,prefix="drag"},
["drag the arrow"]={pad="L+LStick",key="MouseL",literal=true,prefix="drag"},
["L+Move"]={pad="L+LStick",key="L+Move",literal=true},
["L+wheel"]={pad="L+RStick",key="L+Wheel",literal=true},
}
function forge.legend_glyphs(key)
if type(key)~="string"then return nil end
if key=="L+Z / R+Z"then
return{{pad="L+Z",key="L+Wheel",literal=true},
{pad="R+Z",key="R+Wheel",literal=true,padOnly=true}}
end
local spec=forge.LEGEND_SPECS[key]
if key=="L+right stick"and forge.build_live()then
spec={pad="L+RStick",key="L+Wheel",literal=true}
end
if key=="R+B"and not forge.build_live()and not forge.select_live()then
spec={pad="R+B",key="MouseM",literal=true}
end
if spec==nil then return nil end
return{spec}
end
function forge.card_split(text)
text=tostring(text or"")
local sentence=OF.hud~=nil and OF.hud.sentence or function(t)return t end
local key,rest=text:match("^(.-):%s+(.+)$")
if key~=nil and key~=""and#key<=28 then return key,sentence(rest)end
return nil,sentence(text)
end
function forge.card_device()
return string.upper(OF.lang.t(forge.legend_kbm()and"Keyboard & mouse"or"Controller"))
end
local function fw(vR,set)
local out={}
for _,g in ipairs(vR)do
if not(g.padOnly and set=="kbm")then out[#out+1]=g end
end
return out
end
function forge.glyphs_width(vS,set)
local zC,size=OF.hud,forge.CARD.chip
local total=0
for i,g in ipairs(fw(vS,set))do
if i>1 then total=total+14 end
if g.prefix~=nil then total=total+zC.ink_width(OF.lang.t(g.prefix),"caption")+6 end
total=total+zC.glyph_width(g,size,set)
end
return total
end
function forge.draw_glyphs(vT,set,x,y,mV)
local vU,size=OF.hud,forge.CARD.chip
local left=x
for i,g in ipairs(fw(vT,set))do
if i>1 then
vU.text_mid("/",left+7,y+size*0.5,"caption","mute",mV,"center")
left=left+14
end
if g.prefix~=nil then
left=left+6+(vU.text_mid(OF.lang.t(g.prefix),left,y+size*0.5,"caption","mute",mV,"left")or 0)
end
left=left+vU.glyph(g,left,y,size,mV,set)
end
return left-x
end
function forge.card_layout(spec)
local hd=OF.hud
local C=forge.CARD
local fx,mW=0,0
for _,r in ipairs(spec.rows or{})do
if r.glyphs~=nil then
r.glyphW=forge.glyphs_width(r.glyphs,spec.set)
fx=math.max(fx,r.glyphW)
elseif r.key~=nil then
fx=math.max(fx,hd.ink_width(r.key,"body"))
end
end
for _,r in ipairs(spec.rows or{})do
local w=math.max(hd.ink_width(r.text or"","rowSmall"),(hd.measure(r.text or"","rowSmall")))
if r.key==nil and r.glyphs==nil then w=w-fx-C.gap end
mW=math.max(mW,w)
end
local mX=0
for _,GQ in ipairs(spec.foot or{})do mX=mX+(hd.measure(GQ.text or"","caption"))end
local yI=hd.ink_width(spec.title or"","heading")+C.gap*2
+hd.ink_width(spec.tag or"","caption")
local inner=math.max(yI,mX,fx+(fx>0 and C.gap or 0)+mW)
local w=math.min(C.maxW,math.ceil(inner+C.pad*2))
local _,_,vV=hd.cap("heading",1,"A")
local _,_,vW=hd.cap("body",1,"A")
local _,_,vX=hd.cap("caption",1,"A")
local h=(OF.hud.CARD_HEAD or(C.pad+vV))+C.rule*2+1
+#(spec.rows or{})*C.row-(C.row-vW)
+((spec.foot~=nil and#spec.foot>0)and(C.rule*2+1+vX)or 0)
+C.pad
return{w=w,h=math.ceil(h),keyW=fx,capH=vV,capB=vW,capC=vX}
end
do
local gB,bM={},0
local oR=16
local function qa(id,i)
local kg=gB[id]
if kg==nil then
if bM>=oR then gB,bM={},0 end
kg={}
gB[id]=kg
bM=bM+1
end
local mY=kg[i]
if mY==nil then
mY={key=id..i}
kg[i]=mY
end
return mY
end
local d5
forge.cardDrawn={x=0,y=0,w=0,h=0,at=nil}
function forge.card_rect()
local r=forge.cardDrawn
local now=get_global_timer~=nil and get_global_timer()or 0
if r.at==nil or now-r.at>2 or now<r.at then return nil end
return r
end
function forge.draw_card(spec,x,y,k,laid)
local oS=OF.hud
local mine=oS.round_held~=nil and oS.hold_round~=nil and not oS.round_held()
if mine then oS.hold_round(true)end
local ok,a,b,c,d=pcall(d5,spec,x,y,k,laid)
if mine then oS.hold_round(false)end
if not ok then error(a,0)end
return a,b,c,d
end
function d5(spec,x,y,k,laid)
local dF=OF.hud
local C=forge.CARD
laid=laid or forge.card_layout(spec)
k=dF.clamp01(k or 1)
local a=255*k
local w,h=laid.w,laid.h
dF.plate(x,y,w,h,{alpha=k})
local GR=forge.cardDrawn
GR.x,GR.y,GR.w,GR.h,GR.at=x,y,w,h,get_global_timer~=nil and get_global_timer()or 0
dF.rect(x+2,y,w-4,3,"gold",a)
local left,right=x+C.pad,x+w-C.pad
local base
if type(dF.card_header)=="function"then
base=dF.card_header(x,y,w,spec.title or"",spec.tag,a,"ink")
else
base=y+C.pad+laid.capH
dF.text_base(spec.tag or"",right,base,"caption","mute",a,"right")
dF.text_base(spec.title or"",left,base,"heading","ink",a,"left")
end
local rule=base+C.rule
dF.rect(left,rule,w-C.pad*2,1,"edge",40*k)
base=rule+1+C.rule+laid.capB
local yJ=left+laid.keyW+(laid.keyW>0 and C.gap or 0)
local _,qb=dF.cap("rowSmall",1,"A")
for i,r in ipairs(spec.rows or{})do
if r.glyphs~=nil then
forge.draw_glyphs(r.glyphs,spec.set,left,base-laid.capB*0.5-forge.CARD.chip*0.5,a)
elseif r.key~=nil then
dF.text_base(r.key,left,base,"body",r.dim and"mute"or"ink",a,"left")
end
local from=(r.key~=nil or r.glyphs~=nil)and yJ or left
dF.name(r.text or"",from,base-qb,"rowSmall",r.dim and"mute"or"ink2",a,
"left",right-from,qa(spec.id or"card",i))
base=base+C.row
end
if spec.foot~=nil and#spec.foot>0 then
rule=base-C.row+C.rule+(C.row-laid.capB)/2
dF.rect(left,rule,w-C.pad*2,1,"edge",40*k)
base=rule+1+C.rule+laid.capC
local Ck=left
local _,s8=dF.cap("caption",1,"A")
for _,rH in ipairs(spec.foot)do
local Cl={rH.r or 200,rH.g or 200,rH.b or 200}
Ck=Ck+(dF.text(rH.text or"",Ck,base-s8,"caption",Cl,a)or 0)
end
end
return x,y,w,h
end
end
do
forge.LEGEND_KEEP_FRAMES=30
local kept=nil
local function fy(oT,into)
into[1],into[2],into[3],into[4],into[5]=oT.ink_width,oT.glyph_width,oT.measure,oT.cap,
oT.sentence
into[6],into[7],into[8],into[9]=forge.legend_glyphs,forge.card_split,forge.glyphs_width,
forge.card_layout
return into
end
local qc={}
local function kH(c,lines,set,live,s9,floor,now,GS)
if c==nil or c.set~=set or c.live~=live or c.marking~=s9 or c.floor~=floor then return false end
if now-c.at>=forge.LEGEND_KEEP_FRAMES or now<c.at then return false end
if c.title~=lines.title[1]then return false end
local items,raw,status=lines.items or{},lines.raw,lines.status or{}
if#items~=#c.items or#status~=#c.status or(raw~=nil)~=c.hasRaw then return false end
for i=1,#items do
if items[i]~=c.items[i]or(raw~=nil and raw[i]~=c.raw[i])then return false end
end
for i=1,#status do
if status[i].text~=c.status[i]then return false end
end
local seams,qd=c.seams,fy(GS,qc)
for i=1,9 do
if seams[i]~=qd[i]then return false end
end
return true
end
function forge.forget_legend()kept=nil end
function forge.draw_legend(lines)
if lines==nil then return false end
if OF.util.menu_has_screen()or OF.hud==nil then return false end
if forge.wheelOpen or forge.tool_wheel_shown()then return false end
local oU=OF.hud
local sw,KT=oU.screen()
local set=forge.legend_kbm()and"kbm"or"pad"
local live,ly=forge.build_live()and true or false,forge.select_live()and true or false
local floor=oU.in_round~=nil and oU.in_round()and true or false
local now=get_global_timer~=nil and get_global_timer()or 0
local c=kept
if not kH(c,lines,set,live,ly,floor,now,oU)then
local rows={}
for i,t in ipairs(lines.items or{})do
local key,text=forge.card_split(t)
local row={key=key,text=text}
local oV=lines.raw~=nil and forge.card_split(lines.raw[i])or nil
local oW=oV~=nil and forge.legend_glyphs(oV)or nil
if key~=nil and oW~=nil then row.glyphs=oW end
rows[#rows+1]=row
end
local chips={}
for _,row in ipairs(rows)do
if row.glyphs~=nil and row.key~=nil then chips[row.key]=true end
end
c={rows=rows,chips=chips,set=set,live=live,marking=ly,floor=floor,at=now,
title=lines.title[1],items={},raw={},status={},hasRaw=lines.raw~=nil,
seams=fy(oU,{})}
for i,t in ipairs(lines.items or{})do c.items[i]=t end
for i,t in ipairs(lines.raw or{})do c.raw[i]=t end
for i,GT in ipairs(lines.status or{})do c.status[i]=GT.text end
kept=c
end
local rows=c.rows
forge.chipsDrawn=c.chips
if#rows==0 and#(lines.title or{})==0 then return false end
local spec={id="legend",title=lines.title[1]or OF.lang.t("Forge"),
tag=forge.card_device(),rows=rows,foot=lines.status,set=set}
if c.laid==nil or c.tag~=spec.tag then
c.laid,c.tag=forge.card_layout(spec),spec.tag
end
local laid=c.laid
local x=sw-forge.CARD.edge-laid.w
local y=math.floor((KT-laid.h)/2)
forge.draw_card(spec,x,y,1,laid)
return true,x,y,laid.w,laid.h
end
end
local function iH()
return OF.lang.fill("B: @",OF.lang.t(forge.select_verb()))
.."   "..OF.lang.t("R+B: drop the box")
.."   "..OF.lang.t("L+Z: copy")
.."   "..OF.lang.t("R+Z: put the copy down")
.."   "..OF.lang.t("L+R+Z: done")
end
forge.HELP_CARD={
{"Place a block","B","left click",{pad="B",key="MouseL",literal=true}},
{"A row: hold and drag","hold B and move","hold left click, drag",{pad="B",key="MouseL",literal=true}},
{"Take one out (block or thing)","R+B","right click",{pad="R+B",key="MouseR",literal=true}},
{"Pipette: what you aim at into hand","tap Y","middle click",{pad="Y",key="MouseM",literal=true}},
{"Undo","L+B","L + click",{pad="L+B",key="L+MouseL",literal=true}},
{"Redo","L+R+B","Y + click",{pad="L+R+B",key="Y+MouseL",literal=true}},
{"Hotbar: one to the left","L+Z or D-pad left","wheel up",{pad="L+Z",key="Wheel",literal=true}},
{"Hotbar: one to the right","R+Z or D-pad right","wheel down",{pad="R+Z",key="Wheel",literal=true}},
{"Texture back / next","L + right stick","L + wheel",{pad="L+RStick",key="L+Wheel",literal=true}},
{"Cursor up / down","L + left stick","the pointer",{pad="L+LStick",key="MouseL",literal=true}},
{"Cursor: where the stick points","R + left stick","the pointer",{pad="R+LStick",key="MouseL",literal=true}},
{"Size of a thing","L + right stick up / down","L + wheel",{pad="L+RStick",key="L+Wheel",literal=true}},
{"Turn it","R + right stick","R + wheel",{pad="R+RStick",key="R+Wheel",literal=true}},
{"Upside down","R + stick up / down","L + middle click",{pad="R+RStick",key="L+MouseM",literal=true}},
{"Shape wheel","hold Y or L+R","hold Y",{pad="Y",key="Y",literal=true}},
{"Pick a family","left stick","Move or click",{pad="L-stick",key="Move",literal=true}},
{"Pick a shape","right stick","Camera, wheel or click",{pad="R-stick",key="Camera",literal=true}},
{"Copy, reshape, mirror, tool","tap Y, then C","Y + Camera",{pad="Y+C",key="Y+Camera",literal=true}},
{"Select: mark a box","L+R+Z","Y + {Z}",{pad="L+R+Z",key="Y+Crouch",literal=true}},
{"Tool wheel","hold L, press X","hold L, press X",{pad="L+X",key="L+X",literal=true}},
{"Fly (and fall again)","A, A","{A}, {A}",{pad="A",key="Jump",literal=true}},
}
function forge.help_card_lines()
local out={}
for _,row in ipairs(forge.HELP_CARD)do
local keys=OF.lang.t(row[3])
if keys:find("{Z}",1,true)~=nil then
local z=forge.z_word()
keys=keys:gsub("{Z}",function()return z end)
end
if keys:find("{A}",1,true)~=nil then
local a=forge.jump_word()
keys=keys:gsub("{A}",function()return a end)
end
out[#out+1]={what=OF.lang.t(row[1]),pad=OF.lang.t(row[2]),keys=keys,glyph=row[4]}
end
return out
end
function forge.help_card_spec()
local zD=forge.legend_kbm()
local rows={}
for _,line in ipairs(forge.help_card_lines())do
rows[#rows+1]={key=zD and line.keys or line.pad,text=line.what,
glyphs=line.glyph~=nil and{line.glyph}or nil}
end
return{id="controls",title=OF.lang.t("Controls"),tag=forge.card_device(),rows=rows,
set=zD and"kbm"or"pad"}
end
do
local kept={}
function forge.help_card_kept()
local gh=OF.hud
local vY=forge.legend_kbm()and true or false
local z=vY and forge.z_word()or nil
local tag=forge.card_device()
local floor=gh.in_round~=nil and gh.in_round()and true or false
local now=get_global_timer~=nil and get_global_timer()or 0
if kept.spec~=nil and kept.set==vY and kept.z==z and kept.tag==tag and kept.floor==floor
and kept.list==forge.HELP_CARD and kept.make==forge.help_card_spec
and kept.lay==forge.card_layout and kept.ink==gh.ink_width and kept.glyph==gh.glyph_width
and kept.measure==gh.measure and kept.cap==gh.cap
and now-kept.at<forge.LEGEND_KEEP_FRAMES and now>=kept.at then
return kept.spec,kept.laid
end
local spec=forge.help_card_spec()
kept.set,kept.z,kept.tag,kept.floor,kept.at=vY,z,tag,floor,now
kept.list,kept.make,kept.lay=forge.HELP_CARD,forge.help_card_spec,forge.card_layout
kept.ink,kept.glyph,kept.measure,kept.cap=gh.ink_width,gh.glyph_width,gh.measure,gh.cap
kept.spec,kept.laid=spec,forge.card_layout(spec)
forge.helpCardLaid=(forge.helpCardLaid or 0)+1
return kept.spec,kept.laid
end
end
function forge.draw_help_card(width,height,layout,k)
local spec,laid=forge.help_card_kept()
k=k or 1
local x=forge.CARD.edge-(1-k)*16
local y=math.floor((height-laid.h)/2)
forge.draw_card(spec,x,y,k,laid)
return{x,y,laid.w,laid.h}
end
function forge.help_card_width()
if OF.hud==nil then return 0 end
local _,laid=forge.help_card_kept()
return laid.w
end
do
local WL={
linger=45,
plateH=44,
gap=14,
platePad=14,
icon=26,
iconGap=10,
middleW=188,middleH=132,
hubPic=40,
rowH=40,rowGap=10,pic=26,
rowTop=22,
edge=16,
openFrames=6,fadeFrames=9,
}
forge.WHEEL=WL
forge.WHEEL_PLATE_H=WL.plateH
forge.WHEEL_ROW_H=WL.rowH
forge.WHEEL_GAP=WL.gap
forge.FAMILY_ICON={Openings="arch"}
function forge.family_icon(f)
local family=forge.SHAPE_FAMILIES[f]
if family==nil then return"cube"end
return forge.FAMILY_ICON[family.name]or family.shapes[1]or"cube"
end
function forge.wheel_shown()
if not forge.build_live()or forge.held~=nil then return false end
if forge.wheelOpen then return true end
local now=get_global_timer~=nil and get_global_timer()or 0
return now-(forge.kitTouched or-1000)<WL.linger
end
function forge.wheel_ink_w(text,token)
local vZ=OF.hud
if vZ~=nil and type(vZ.ink_width)=="function"then return vZ.ink_width(text,token)end
return OF.util.width(text,0.6)
end
function forge.wheel_plate_w()
local widest=0
for _,family in ipairs(forge.SHAPE_FAMILIES)do
widest=math.max(widest,forge.wheel_ink_w(OF.lang.t(family.name),"body"))
end
return math.max(150,math.ceil(WL.platePad*2+WL.icon+WL.iconGap+widest))
end
function forge.material_name(material)
material=material or forge.build_material()
local index=forge.build_index(material,"cube")
local entry=aj(index or forge.build_pick)
if entry==nil then return""end
if index~=nil then return entry.name end
local noun=forge.shape_name(forge.shape_of(entry))
local name=tostring(entry.name or"")
local cut=name:lower():find(" "..noun:lower(),1,true)
return cut~=nil and name:sub(1,cut-1)or name
end
function forge.wheel_near(a,b,gap)
return a[1]<b[1]+b[3]+gap and b[1]<a[1]+a[3]+gap
and a[2]<b[2]+b[4]+gap and b[2]<a[2]+a[4]+gap
end
function forge.wheel_ring_boxes(KU,KV,r,w,h)
local count=#forge.SHAPE_FAMILIES
local step=2*math.pi/math.max(count,1)
local boxes={}
for f=1,count do
local a=(f-1)*step
boxes[f]={KU+math.sin(a)*r-w*0.5,KV-math.cos(a)*r-h*0.5,w,h}
end
return boxes
end
function forge.wheel_radius_needed(w,h)
local kept=WL.radiusFor
if kept~=nil and kept.w==w and kept.h==h and kept.count==#forge.SHAPE_FAMILIES
and kept.gap==WL.gap and kept.mw==WL.middleW and kept.mh==WL.middleH
and kept.boxes==forge.wheel_ring_boxes and kept.near==forge.wheel_near then
return kept.r
end
local r=forge.wheel_radius_search(w,h)
WL.radiusFor={w=w,h=h,count=#forge.SHAPE_FAMILIES,gap=WL.gap,mw=WL.middleW,
mh=WL.middleH,boxes=forge.wheel_ring_boxes,near=forge.wheel_near,r=r}
WL.radiusSearches=(WL.radiusSearches or 0)+1
return r
end
function forge.wheel_radius_search(w,h)
local middle={-WL.middleW*0.5,-WL.middleH*0.5,WL.middleW,WL.middleH}
for r=120,640,2 do
local boxes=forge.wheel_ring_boxes(0,0,r,w,h)
local clear=true
for i=1,#boxes do
if forge.wheel_near(boxes[i],middle,WL.gap)then clear=false break end
for j=i+1,#boxes do
if forge.wheel_near(boxes[i],boxes[j],WL.gap)then clear=false break end
end
if not clear then break end
end
if clear then return r end
end
return 640
end
function forge.wheel_layout(width,height,cT)
local w,h=forge.wheel_plate_w(),WL.plateH
local r=math.max(forge.wheel_radius_needed(w,h),0.30*math.min(width,height))
local rI=2*WL.rowH+WL.rowGap
local tall=(height-WL.edge*2-h-WL.rowTop-rI)*0.5
local wide=width*0.5-w*0.5-WL.edge
r=math.max(80,math.min(r,tall,wide))
local total=2*r+h+WL.rowTop+rI
local yK=(height-total)*0.5+r+h*0.5
local v_=width*0.5
cT=cT or 0
if cT>0 then
local want=cT+WL.gap+r+w*0.5
v_=math.min(math.max(v_,want),width-WL.edge-r-w*0.5)
end
return{rx=r,ry=r,r=r,plates=forge.wheel_ring_boxes(v_,yK,r,w,h),cx=v_,cy=yK,
plateW=w,rowLeft=cT>0 and(cT+WL.gap)or 0,
middle={v_-WL.middleW*0.5,yK-WL.middleH*0.5,WL.middleW,WL.middleH},
rowsY=yK+r+h*0.5+WL.rowTop}
end
forge.SHAPE_PICTURE_PREFIX="of_shp_"
function forge.shape_picture_name(shape,ta)
local tag=type(shape)=="string"and shape~=""and shape or"cube"
if ta then
local up="u"..tag
local Cm=OF.stretch
if Cm~=nil and type(Cm.SHAPES)=="table"then
for _,s in pairs(Cm.SHAPES)do
if s.tag==up then return forge.SHAPE_PICTURE_PREFIX..up end
end
end
end
return forge.SHAPE_PICTURE_PREFIX..tag
end
function forge.shape_picture_info(shape,lz)
if OF.panel==nil or type(OF.panel.texture_info)~="function"then return nil end
local qe=OF.panel.texture_info(forge.shape_picture_name(shape,lz))
if qe==nil and lz then qe=OF.panel.texture_info(forge.shape_picture_name(shape,false))end
return qe
end
function forge.material_texture(material)
material=material or forge.build_material()
local entry=material~=nil and OF.util.asks(OF.spawner,"build_find")
and OF.spawner.build_find("blk"..material)or nil
local name=forge.picture_name(entry)
if name==nil or OF.panel==nil or type(OF.panel.texture_info)~="function"then
return nil
end
return OF.panel.texture_info(name)
end
function forge.draw_shape_picture(shape,x,y,size,gC,fU,tb)
fU=math.max(0,math.min(255,math.floor((fU or 255)+0.5)))
local zE=OF.hud
local qf=type(gC)=="table"and gC.texture~=nil and type(djui_hud_render_texture)=="function"
and(tonumber(gC.width)or 0)>0 and(tonumber(gC.height)or 0)>0
local sr,GU,GV=6,7,12
if zE~=nil then sr,GU,GV=zE.colour("shade")end
djui_hud_set_color(sr,GU,GV,fU)
djui_hud_render_rect(x-1,y-1,size+2,size+2)
if qf then
djui_hud_set_color(255,255,255,fU)
djui_hud_render_texture(gC,x,y,size/gC.width,size/gC.height)
else
djui_hud_set_color(176,166,150,fU)
djui_hud_render_rect(x,y,size,size)
end
local picture=type(djui_hud_render_texture)=="function"and forge.shape_picture_info(shape,tb)or nil
if picture==nil then return false end
local restore=djui_hud_get_filter~=nil and djui_hud_get_filter()or nil
if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
djui_hud_set_color(255,255,255,math.min(255,fU*2))
djui_hud_render_texture(picture,x,y,size/picture.width,size/picture.height)
if djui_hud_set_filter~=nil and restore~=nil then djui_hud_set_filter(restore)end
return true
end
function forge.wheel_rows(layout,width)
local family=forge.SHAPE_FAMILIES[forge.shape_family(forge.build_shape())or 0]
if family==nil then return{}end
local material=forge.build_material()
local shape=forge.build_shape()
local items,lines={},{}
local line={total=0}
lines[1]=line
local GW=math.max(WL.edge,layout.rowLeft or 0)
local hi=width-WL.edge
local room=hi-GW
for _,variant in ipairs(family.shapes)do
local word=OF.lang.t(forge.shape_name(variant))
local w=math.ceil(WL.platePad+WL.pic+WL.iconGap+forge.wheel_ink_w(word,"body")+WL.platePad)
local item={shape=variant,word=word,w=w,here=variant==shape,
open=forge.build_index(material,variant)~=nil}
table.insert(line,item)
line.total=line.total+w+WL.rowGap
items[#items+1]=item
end
if line.total-WL.rowGap>room and#line>0 then
local k=(room-WL.rowGap*(#line-1))/math.max(1,line.total-WL.rowGap*#line)
line.total=0
for _,item in ipairs(line)do
item.w=math.floor(item.w*k)
line.total=line.total+item.w+WL.rowGap
end
end
local mid=layout.cx or width*0.5
for k,l in ipairs(lines)do
local x=mid-(l.total-WL.rowGap)*0.5
x=math.max(GW,math.min(x,hi-(l.total-WL.rowGap)))
for _,item in ipairs(l)do
item.x,item.y=x,layout.rowsY+(k-1)*(WL.rowH+WL.rowGap)
x=x+item.w+WL.rowGap
end
end
return items
end
local aZ={wasOpen=false,openedAt=-1000,family=nil,familyAt=-1000}
forge.wheelLook=aZ
function forge.wheel_motion(now)
local v0=1
if not forge.wheelOpen then
local left=WL.linger-(now-(forge.kitTouched or-1000))
v0=math.max(0,math.min(1,left/WL.fadeFrames))
end
local open=1
if forge.wheelOpen then open=math.max(0,math.min(1,(now-aZ.openedAt)/WL.openFrames))end
return open,v0
end
function forge.wheel_icon_label(zF,shape,word,KW,GX,rJ,token,Cn,Co,a)
local KX=zF.ink_width(word,token)
local left=KW-(rJ+WL.iconGap+KX)*0.5
forge.draw_shape_picture(shape,left,GX-rJ*0.5,rJ,Co,a)
zF.text_mid(word,left+rJ+WL.iconGap,GX,token,Cn,a,"left")
end
function forge.draw_shape_wheel_cut(layout,open,v2,shape,kh,mZ,width,v3)
local H,C=OF.edgehud,OF.edge
local v4=forge.SHAPE_FAMILIES
local n=#v4
local WS=H.wheel_reset(n)
for f,family in ipairs(v4)do
local word=OF.lang.t(family.name)
WS.names[f]=word
WS.glyphs[f]=string.upper(string.sub(word,1,1))
WS.dim[f]=not forge.family_open(f)
WS.lit[f]=f==kh and 1 or 0
end
WS.kicker=(OF.lang.t("Shape"))
WS.title=(OF.lang.t(forge.shape_name(shape)))
WS.sub=OF.lang.fill("@ - @",OF.lang.t(forge.material_name()),v3)
WS.sel,WS.fade,WS.open,WS.wash=kh,v2,open,forge.wheelOpen==true
WS.cx,WS.cy=layout.cx,layout.cy
WS.numbers=false
H.wheel(WS)
local W=H.WHEEL
local u=C.unit()
local reach=W.open+(1-W.open)*C.out_cubic(open)
for f=1,n do
local on=f==kh
local zG=(f-1)*2*math.pi/n
local r=(W.ry+W.push*(on and 1 or 0))*u*reach
local x,y=layout.cx+math.sin(zG)*r*W.rx/W.ry,layout.cy-math.cos(zG)*r
local w=C.rwidth(WS.names[f],(on and W.litScale or W.scale)*u)+W.pad*u
local h=(on and W.litH or W.h)*u
mZ.plates[f]={x=x-w/2,y=y-h/2,w=w,h=h}
end
local Cp=forge.WHEEL
C.begin(v2,u)
for _,w in ipairs(forge.wheel_rows(layout,width))do
mZ.tiles[#mZ.tiles+1]={x=w.x,y=w.y,w=w.w,h=Cp.rowH,shape=w.shape}
local v5=8*u
C.slimtag(w.x,w.y,w.w,Cp.rowH,v5,w.here,1,w.open and 0.92 or 0.6)
local word=w.word
local KY=math.min(0.8*u,(w.w-2*v5-12*u)/math.max(1,C.rwidth(word,1)))
C.rtext_mid(word,w.x+w.w/2,w.y+Cp.rowH/2,KY,
w.here and C.ACC or(w.open and C.PAPER or C.MUTE),1)
end
C.finish()
return true
end
function forge.wheel_clear_of(layout,tc,width)
local H,C=OF.edgehud,OF.edge
if H==nil or C==nil or H.WHEEL==nil then return nil end
local W=H.WHEEL
local u=C.unit()
local widest=0
for _,family in ipairs(forge.SHAPE_FAMILIES)do
widest=math.max(widest,C.rwidth(OF.lang.t(family.name),W.litScale*u)+W.pad*u)
end
local half=W.rx*u+widest*0.5
local want=tc+WL.gap+half
local Cq=math.min(math.max(layout.cx,want),width-WL.edge-half)
layout.cx=Cq
layout.middle[1]=Cq-WL.middleW*0.5
return Cq-half
end
function forge.draw_shape_wheel()
if not forge.wheel_shown()then return false end
local v6=OF.hud
if v6==nil then return false end
local width,height=v6.screen()
local now=get_global_timer~=nil and get_global_timer()or 0
if forge.wheelOpen and not aZ.wasOpen then aZ.openedAt=now end
aZ.wasOpen=forge.wheelOpen==true
local open,qg=forge.wheel_motion(now)
local k=v6.ease.out_cubic(open)
local fV=0
if forge.wheelOpen then fV=forge.CARD.edge+forge.help_card_width()end
local layout=forge.wheel_layout(width,height,fV)
if fV>0 then forge.wheel_clear_of(layout,fV,width)end
local La,Lb=layout.cx,layout.cy
local accent="gold"
local shape=forge.build_shape()
local ki=forge.shape_family(shape)
if ki~=aZ.family then aZ.family,aZ.familyAt=ki,now end
local K8=math.min(1,(now-aZ.familyAt)/4)
local a=255*qg
local KZ=forge.material_texture()
local rK={plates={},tiles={}}
local kj=OF.lang.t(forge.build_turn_name())
if forge.build_flip and forge.build_flippable()then kj=OF.lang.fill("@, upside down",kj)end
forge.draw_shape_wheel_cut(layout,open,qg,shape,ki,rK,width,kj)
if forge.wheelOpen then
forge.wheelRects=rK
forge.draw_help_card(width,height,layout,k*qg)
end
return true
end
end
forge.xEdge={at=nil,last=false,pressed=false}
function forge.x_pressed(m)
local fW=forge.xEdge
if m==nil or m.controller==nil then return false end
local now=get_global_timer~=nil and get_global_timer()or nil
if now==nil or fW.at~=now then
local Cr=X_BUTTON or 0x0040
local down=OF.util.has_flag(m.controller.buttonDown or 0,Cr)
fW.pressed=down and not fW.last
fW.last=down
fW.at=now
end
return fW.pressed
end
do
forge.TOOLS={
{key="place",name="Place",says="what the slot holds: blocks on the grid, things anywhere",icon="cube"},
{key="move",name="Move & paths",says="movers and their path points"},
{key="box",name="Select",says="mark, fill, fill hollow, drop"},
{key="paint",name="Paint",says="the texture in hand onto blocks",icon="plate"},
{key="terrain",name="Terrain",says="raise, lower and flatten the world's ground"},
{key="look",name="Look",says="aim at a thing, B: the model it wears - it still acts as itself"},
{key="tune",name="Tune",says="aim at a thing, B: its settings - speed, length, timing"},
{key="aids",name="Jumps & ruler",says="every jump's arc and a ruler from the cursor - only you see them"},
}
forge.toolPick="things"
forge.toolWheelOpen=false
forge.toolTouched=-1000
forge.TOOL_DEAD=40
forge.PLACES={build=true,things=true}
function forge.tool_index(key)
if forge.PLACES[key]then key="place"end
for i,t in ipairs(forge.TOOLS)do if t.key==key then return i end end
return nil
end
local kk={paint=true,surface=true}
function forge.current_tool()
if forge.select_live()then return"box"end
if forge.path_object()~=nil then return"move"end
if forge.build_live()then
return kk[forge.build_tool]and"paint"or"build"
end
if forge.toolPick=="terrain"then return"terrain"end
if forge.toolPick=="look"then return"look"end
if forge.toolPick=="tune"then return"tune"end
if forge.toolPick=="aids"then return"aids"end
return forge.toolPick=="move"and"move"or"things"
end
function forge.set_tool(key)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if key=="terrain"and not OF.perms.can("terrain")then
return false,OF.perms.lock_says("f.terrain")or"Your rank cannot do that."
end
if forge.tool_index(key)==nil then return false end
if key=="place"then
key=(forge.build_count()>0 and forge.block_slot_pick(forge.in_hand())~=nil)and"build"or"things"
end
if(key=="build"or key=="paint")and forge.build_count()==0 then
return false,"This build has no blocks to build with."
end
if key~="box"and forge.select_on then
forge.select_on=false
forge.selectFromBuild=false
forge.clear_selection()
end
if key~="move"and forge.path~=nil then forge.path=nil end
if key=="build"or key=="paint"then
if not forge.build_on then
forge.drop()
forge.build_on=true
end
if key=="paint"and not kk[forge.build_tool]then forge.build_tool="paint"end
if key=="build"and kk[forge.build_tool]then forge.build_tool="lay"end
elseif key=="box"then
if not forge.select_on then
forge.drop()
forge.selectFromBuild=forge.build_on==true
forge.build_on=false
forge.select_on=true
end
else
forge.build_on=false
forge.toolPick=key
if forge.block_slot_pick(forge.in_hand())~=nil then
for i=1,aE do
if forge.block_slot_pick(forge.bar[i])==nil then
forge.slot=i
break
end
end
end
end
return true
end
function forge.tool_step(step)
local at=forge.tool_index(forge.current_tool())or 1
local n=#forge.TOOLS
for k=1,n do
local key=forge.TOOLS[(at-1+step*k)%n+1].key
if forge.set_tool(key)then return true end
end
return false
end
function forge.tool_sector(x,y)
x,y=tonumber(x)or 0,tonumber(y)or 0
if math.sqrt(x*x+y*y)<forge.TOOL_DEAD then return 0 end
local count=#forge.TOOLS
local a=math.atan(x,y)
return math.floor(a/(2*math.pi)*count+0.5)%count+1
end
local fz={sector=0}
local function dG()
return get_global_timer~=nil and get_global_timer()or 0
end
function forge.tool_wheel_update(m,input)
if m==nil or input==nil then return false end
local l=OF.util.has_flag(input.down,L_TRIG)
local r=OF.util.has_flag(input.down,R_TRIG)
local v7=X_BUTTON or 0x0040
local kl=forge.x_pressed(m)
if not forge.toolWheelOpen then
if not(l and not r and kl and forge.held==nil)then return false end
forge.toolWheelOpen=true
fz.sector=forge.tool_sector(m.controller.stickX,m.controller.stickY)
if OF.sounds~=nil then OF.sounds.ui("wheel_open",OF.sounds.OPEN)end
OF.input.take(m,v7)
forge.toolTouched=dG()
OF.input.lock_movement(m)
return true
end
if not l then
forge.toolWheelOpen=false
forge.toolTouched=dG()
return false
end
local he=forge.tool_sector(m.controller.stickX,m.controller.stickY)
OF.input.lock_movement(m)
local before=forge.current_tool()
if he~=0 and he~=fz.sector then
OF.util.report(forge.set_tool(forge.TOOLS[he].key))
end
fz.sector=he
if kl then
OF.util.report(forge.tool_step(1))
OF.input.take(m,v7)
end
if input.pressed(R_CBUTTONS)then forge.tool_step(1)end
if input.pressed(L_CBUTTONS)then forge.tool_step(-1)end
for _,button in ipairs({B_BUTTON,Z_TRIG,R_CBUTTONS,L_CBUTTONS,U_CBUTTONS,D_CBUTTONS})do
OF.input.take(m,button)
end
if forge.current_tool()~=before and OF.sounds~=nil then OF.sounds.ui("wheel_tick",OF.sounds.MOVE)end
forge.toolTouched=dG()
return true
end
forge.slingSel=nil
function forge.sling_of(o,key)
if o~=nil and key=="jukebox"and OF.util.asks(OF.forgeplay,"juke_as_target")then
return OF.forgeplay.juke_as_target(o)
end
if o==nil or(key~="starsling"and key~="clearpipe"and key~="poolblock")
or not OF.util.asks(OF.forgeplay,"sling_read")then return nil end
return OF.forgeplay.sling_read(o)
end
function forge.sling_mine(o)
if o==nil or(o.activeFlags or 0)==0 then return false end
local id=o.oSyncID
return type(id)=="number"and id~=0 and OF.util.optional("sync_object_is_owned_locally",false,id)==true
end
function forge.sling_chosen()
local o=forge.slingSel
if o==nil then return nil end
if not forge.sling_mine(o)or not(OF.forgeplay~=nil and(OF.util.optional("obj_has_behavior_id",0,o,
OF.forgeplay.SLING_BHV)~=0 or OF.forgeplay.is_pipe(o)or OF.forgeplay.is_pool(o)))then
forge.slingSel=nil
return nil
end
return o
end
function forge.sling_choose(m)
m=m or gMarioStates[0]
local rL=OF.forgeplay
if m==nil or rL==nil or rL.SLING_BHV==nil then return false end
local GY,K_,K0=forge.path_cursor(m)
if GY==nil then return false end
local best,bd=nil,aC*aC
for _,o in ipairs(rL.each_of(rL.SLING_BHV))do
if forge.sling_mine(o)then
local d=(o.oPosX-GY)^2+(o.oPosY-K_)^2+(o.oPosZ-K0)^2
if d<bd then best,bd=o,d end
end
end
if best==nil then return false,"No star sling of yours near the cursor."end
forge.slingSel=best
OF.sounds.ui("select",OF.sounds.PICK)
return true,"Chosen - now send its target where you want it."
end
function forge.sling_target(where)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local o=forge.sling_chosen()
if o==nil then return false,"Choose a star sling of yours first."end
local m=gMarioStates[0]
if m==nil then return false end
local x,y,z
if where=="cursor"then x,y,z=forge.path_cursor(m)else x,y,z=m.pos.x,m.pos.y,m.pos.z end
if x==nil then return false end
local t=OF.forgeplay.sling_read(o)
local lift=OF.forgeplay.is_pipe(o)and 100 or 70
t.dx,t.dy,t.dz=x-o.oPosX,y+lift-o.oPosY,z-o.oPosZ
OF.forgeplay.sling_set(o,t)
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
forge.SLING_ARC_NAMES={"Low","Medium","High","Very high","Sky high"}
function forge.sling_arc_by(step)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
local o=forge.sling_chosen()
if o==nil then return false,"Choose a star sling of yours first."end
local km=OF.forgeplay
local t=km.sling_read(o)
local qh=km.is_pipe(o)and km.PIPE_ENDS or km.is_pool(o)and km.POOL_DEPTHS or km.SLING_ARCS
local at=1
for i,a in ipairs(qh)do if a==t.arc then at=i end end
at=math.max(1,math.min(#qh,at+step))
t.arc=qh[at]
km.sling_set(o,t)
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
forge.slingEdit=false
function forge.sling_editing()
return forge.slingEdit==true and forge.sling_chosen()~=nil
end
function forge.sling_edit_begin(o)
if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that."end
if o==nil or not forge.sling_mine(o)then return false,"No star sling of yours near the cursor."end
if OF.util.asks(OF.forgeplay,"pipe_kind")and OF.forgeplay.pipe_kind(o)~=nil then
return false,"A clear pipe piece keeps its shape - turn and tilt it in hand instead."
end
forge.path=nil
forge.slingSel=o
forge.slingEdit=true
OF.sounds.ui("select",OF.sounds.PICK)
if OF.util.asks(OF.forgeplay,"is_pipe")and OF.forgeplay.is_pipe(o)then
return true,"B sends its far end to the cursor, X to where you stand, Y lets it go."
end
if OF.util.asks(OF.forgeplay,"is_pool")and OF.forgeplay.is_pool(o)then
return true,"B sends its far corner to the cursor, X to where you stand, Y lets it go."
end
return true,"B sends its target to the cursor, X to where you stand, Y lets it go."
end
function forge.sling_edit_end()
if not forge.slingEdit then return false end
forge.slingEdit=false
OF.sounds.ui("back",OF.sounds.BACK)
return true
end
function forge.sling_aimed(m)
local lA=OF.forgeplay
if m==nil or lA==nil or lA.SLING_BHV==nil then return nil,nil end
local GZ,K1,K2=forge.path_cursor(m)
if GZ==nil then return nil,nil end
local best,bd=nil,aC*aC
for _,bhv in ipairs({lA.SLING_BHV,lA.PIPE_BHV,lA.POOL_BHV})do
for _,o in ipairs(lA.each_of(bhv))do
if forge.sling_mine(o)then
local d=(o.oPosX-GZ)^2+(o.oPosY-K1)^2+(o.oPosZ-K2)^2
if d<bd then best,bd=o,d end
end
end
end
return best,bd
end
forge.slingStick={y=0}
function forge.sling_input(m,input)
if not forge.sling_editing()or m==nil or input==nil then
forge.slingEdit=forge.sling_editing()
return false
end
local l=OF.util.has_flag(input.down,L_TRIG)
local r=OF.util.has_flag(input.down,R_TRIG)
if forge.x_pressed(m)and not l and not r then
OF.util.report(forge.sling_target("here"))
OF.input.take(m,X_BUTTON or 0x0040)
return true
end
local hf=0
if r and not l then
local G_=m.controller.extStickY or 0
if math.abs(G_)>30 then hf=G_>0 and 1 or-1 end
end
local td=hf~=0 and hf~=forge.slingStick.y
forge.slingStick.y=hf
if td then
OF.util.report(forge.sling_arc_by(hf))
return true
end
if input.pressed(B_BUTTON)and not l and not r then
OF.util.report(forge.sling_target("cursor"))
OF.input.take(m,B_BUTTON)
return true
end
return false
end
forge.PIPE_END_NAMES={[0]="level",[1]="upward",[2]="downward"}
function forge.sling_legend()
local o=forge.sling_chosen()
local hg=OF.forgeplay
if o~=nil and hg~=nil and hg.is_pool(o)then
local t=hg.sling_read(o)
return OF.lang.t("Pool block  -  B: its far corner at the cursor   X: its far corner where you stand   Y: done"),
OF.lang.fill("R+right stick up or down: its depth (@)",tostring(t.arc))
end
if o~=nil and hg~=nil and hg.is_pipe(o)then
local t=hg.sling_read(o)
return OF.lang.t("Clear pipe  -  B: its far end at the cursor   X: its far end where you stand   Y: done"),
OF.lang.fill("R+right stick up or down: the far end opens (@)",
OF.lang.t(forge.PIPE_END_NAMES[t.arc]or"level"))
end
local at=1
if o~=nil and hg~=nil then
local t=hg.sling_read(o)
for i,a in ipairs(hg.SLING_ARCS)do if a==t.arc then at=i end end
end
return OF.lang.t("Star sling  -  B: its target at the cursor   X: its target where you stand   Y: done"),
OF.lang.fill("R+right stick up or down: the arc (@)",OF.lang.t(forge.SLING_ARC_NAMES[at]or""))
end
function forge.y_edit(m)
if forge.sling_editing()then return forge.sling_edit_end()end
if forge.path_object()~=nil and forge.held==nil then return forge.path_end()end
if forge.held~=nil or forge.build_live()or forge.select_live()then return nil end
local star,K3=forge.sling_aimed(m)
local mover=forge.path_aimed(m)
local Cs=nil
if mover~=nil then
local G0,K4,K5=forge.path_cursor(m)
if G0~=nil then Cs=(mover.oPosX-G0)^2+(mover.oPosY-K4)^2+(mover.oPosZ-K5)^2 end
end
if star~=nil and(Cs==nil or K3<=Cs)then return forge.sling_edit_begin(star)end
if mover~=nil then
local ok,why=forge.path_begin(m)
if ok then return true,"B adds a point at the cursor, Y lets the path go."end
return ok,why
end
return nil
end
function forge.sling_rows(panel,rows)
local kn=OF.forgeplay
if kn==nil or kn.SLING_BHV==nil then return end
table.insert(rows,panel.with_right(panel.header_row(OF.lang.t("Star slings")),
tostring(#kn.each_of(kn.SLING_BHV))))
local o=forge.sling_chosen()
table.insert(rows,panel.with_help(panel.with_right(panel.gated_row("spawn_object",
OF.lang.t("Choose the star sling you aim at"),255,255,255,
function()OF.util.report(forge.sling_choose())end),
OF.lang.t(o~=nil and"chosen"or"none")),
OF.lang.t("one of yours, nearest the cursor")))
if o==nil then return end
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Its target: where you stand"),255,255,255,
function()OF.util.report(forge.sling_target("here"))end),
OF.lang.t("walk or fly there first; the arc is drawn")))
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Its target: the cursor"),255,255,255,
function()OF.util.report(forge.sling_target("cursor"))end),
OF.lang.t("where the cursor stands now")))
local t=kn.sling_read(o)
local at=1
for i,a in ipairs(kn.SLING_ARCS)do if a==t.arc then at=i end end
local count=#kn.SLING_ARCS
table.insert(rows,panel.with_help(panel.with_slider(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Its arc"),255,255,255,
function()OF.util.report(forge.sling_arc_by(at<count and 1 or 1-count))end),
OF.lang.t(forge.SLING_ARC_NAMES[at]or"")),
at-1,count-1,
function(wanted)OF.util.report(forge.sling_arc_by(wanted+1-at))end),
OF.lang.t("how high the flight rises over its line")))
end
forge.MOVER_KINDS={"block","log","logwide","snake","snakelong"}
forge.MOVER_KIND_NAMES={block="the block in hand, moving",log="a rolling log",
logwide="a wide rolling log",snake="a snake block",snakelong="a long snake block"}
forge.moverKind="log"
function forge.mover_kind_by(step)
local kinds={}
for _,k in ipairs(forge.MOVER_KINDS)do
if k~="block"or forge.build_count()>0 then kinds[#kinds+1]=k end
end
local at=1
for i,k in ipairs(kinds)do if k==forge.moverKind then at=i end end
forge.moverKind=kinds[(at-1+step)%#kinds+1]
OF.sounds.ui("move",OF.sounds.MOVE)
return true
end
function forge.mover_kind_name()
return forge.MOVER_KIND_NAMES[forge.moverKind]or""
end
function forge.move_input(m,input)
if forge.current_tool()~="move"or forge.path_object()~=nil then return false end
local l=OF.util.has_flag(input.down,L_TRIG)
local r=OF.util.has_flag(input.down,R_TRIG)
if input.pressed(Z_TRIG)and(l~=r)then
OF.util.report(forge.mover_kind_by(r and 1 or-1))
OF.input.take(m,Z_TRIG)
return true
end
if input.pressed(B_BUTTON)and not l then
if r then
OF.util.report(forge.path_begin(m))
else
OF.util.report(forge.mover_place(forge.moverKind))
end
OF.input.take(m,B_BUTTON)
return true
end
return false
end
function forge.tool_x(m,input)
local Ct=X_BUTTON or 0x0040
if not forge.x_pressed(m)then return false end
if OF.util.has_flag(input.down,L_TRIG)then return false end
local tool=forge.current_tool()
if tool=="build"then
local ok,why=forge.set_brush(forge.brush+1)
if ok then OF.notify.show("Brush: @","info",2,forge.brush_name())else OF.util.report(ok,why)end
elseif tool=="paint"then
forge.build_tool=forge.build_tool=="surface"and"paint"or"surface"
OF.notify.show("B: @","info",2,OF.lang.t(forge.build_tool_name()))
OF.sounds.ui("move",OF.sounds.MOVE)
else
return false
end
OF.input.take(m,Ct)
return true
end
forge.TOOLS_LINE="L+X: tools   tap Y: pick what you aim at - star or mover: its path"
function forge.move_legend()
return OF.lang.fill("Move & paths  -  B: put down @   R+B: edit the path you aim at",
OF.lang.t(forge.mover_kind_name())),
OF.lang.t("L+Z / R+Z: what B puts down   L+B: take back the last   L+R+B: put it back")
end
function forge.tool_wheel_shown()
return forge.open==true and forge.toolWheelOpen==true
end
function forge.tool_plate_w()
local Cu=forge.WHEEL
local widest=0
for _,t in ipairs(forge.TOOLS)do
widest=math.max(widest,forge.wheel_ink_w(OF.lang.t(t.name),"body"))
end
return math.max(150,math.ceil(Cu.platePad*2+Cu.icon+Cu.iconGap+widest))
end
do
local dg={key=nil,layout=nil}
function forge.tool_wheel_layout(width,height)
local yL=forge.WHEEL
local w,h=forge.tool_plate_w(),yL.plateH
local count=#forge.TOOLS
local key=tostring(width)..","..tostring(height)..","..tostring(w)..","..tostring(h)
..","..count..","..tostring(yL.gap)..","..tostring(yL.middleW)..","..tostring(yL.middleH)
if dg.key==key then return dg.layout end
dg.layout=forge.tool_wheel_search(width,height,w,h,count)
dg.key=key
return dg.layout
end
end
function forge.tool_wheel_search(width,height,w,h,count)
local te=forge.WHEEL
local function ring(r)
local boxes={}
for i=1,count do
local a=(i-1)*2*math.pi/count
boxes[i]={width*0.5+math.sin(a)*r-w*0.5,height*0.5-math.cos(a)*r-h*0.5,w,h}
end
return boxes
end
local middle={width*0.5-te.middleW*0.5,height*0.5-te.middleH*0.5,te.middleW,te.middleH}
local r=120
for Cv=120,640,2 do
r=Cv
local boxes=ring(r)
local clear=true
for i=1,count do
if forge.wheel_near(boxes[i],middle,te.gap)then clear=false end
for j=i+1,count do
if forge.wheel_near(boxes[i],boxes[j],te.gap)then clear=false end
end
end
if clear then break end
end
return{cx=width*0.5,cy=height*0.5,r=r,plates=ring(r),plateW=w}
end
forge.toolLook={openedAt=-1000,wasOpen=false}
forge.TOOL_HUB_W,forge.TOOL_RING_X,forge.TOOL_RING_Y=470,1.14,1.08
function forge.draw_tool_wheel_cut(open)
local H=OF.edgehud
local gD=H.wheel_reset(#forge.TOOLS)
local here=forge.tool_index(forge.current_tool())or 1
local some=forge.build_count()>0
for i,t in ipairs(forge.TOOLS)do
local word=OF.lang.t(t.name)
gD.names[i]=word
gD.glyphs[i]=string.upper(string.sub(word,1,1))
gD.dim[i]=not((t.key~="build"and t.key~="paint")or some)
gD.lit[i]=i==here and 1 or 0
end
local tool=forge.TOOLS[here]
gD.kicker=(OF.lang.t("Forge"))
gD.title=(OF.lang.t(tool.name))
gD.sub=OF.lang.t(tool.says)
gD.sel,gD.fade,gD.open,gD.wash=here,1,open,true
gD.hubW,gD.ringX,gD.ringY=forge.TOOL_HUB_W,forge.TOOL_RING_X,forge.TOOL_RING_Y
return H.wheel(gD)
end
forge.slotNumberWidth={}
forge.SLOT_NUMBER=0.7
function forge.draw_tool_wheel()
if not forge.tool_wheel_shown()then
forge.toolLook.wasOpen=false
return false
end
local v8=OF.hud
if v8==nil then return false end
local K6=forge.WHEEL
local width,height=v8.screen()
local now=dG()
local look=forge.toolLook
if not look.wasOpen then look.openedAt=now end
look.wasOpen=true
local open=math.max(0,math.min(1,(now-look.openedAt)/K6.openFrames))
local k=v8.ease.out_cubic(open)
return forge.draw_tool_wheel_cut(open)
end
end
local function kI()
if not forge.open then return end
if OF.util.menu_has_screen()then return end
local hP=forge.barRects or{}
for k=#hP,1,-1 do hP[k]=nil end
forge.barRects=hP
if not forge.wheelOpen then forge.wheelRects=nil end
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
fv()
ha(OF.util.gold())
ft()
local text
local under=nil
local turning=nil
local oX=nil
if forge.sling_editing()and forge.held==nil then
local line,below=forge.sling_legend()
text=line
under={text=below}
elseif forge.path_object()~=nil and forge.held==nil then
local line,below=forge.path_legend()
text=line
under={text=below}
elseif forge.select_live()and forge.held==nil then
text=OF.lang.fill("Select  -  B: @",
OF.lang.t(forge.select_verb()))
if forge.marks()>=2 and forge.group_count()==0 and forge.build_place_key()~=nil then
text=text.."   "..OF.lang.t("X: fill the box")
.."   "..OF.lang.t("R+X: fill only its faces")
end
if forge.delete_count()>0 then
text=text.."   "..OF.lang.t("L+R+X: delete what is in it")
end
under={text=iH()}
elseif forge.build_live()and forge.held==nil then
text=OF.lang.fill("Build  -  B: lay a @   R+B: take one out",
forge.build_said())
under={text=OF.lang.t("L+B: take back the last   L+R+B: put it back   "
.."L+Z: one to the left   R+Z: one to the right   L+right stick: texture")}
turning={text=OF.lang.t(forge.build_flippable()
and"R+right stick: turn it   up or down: upside down   hold Y: shape wheel   R+X: all blocks"
or"R+right stick: turn it   hold Y: shape wheel   R+X: all blocks")}
local tool=forge.build_tool~="lay"and OF.lang.t(forge.build_tool_name())or nil
if tool~=nil then
text=OF.lang.fill(forge.current_tool()=="paint"and"Paint  -  B: @"or"Build  -  B: @",tool)
end
oX={text=OF.lang.t("L+R+C: left pick, right reshape, up mirror, down tool")}
if forge.current_tool()=="paint"then
text=text.."   "..OF.lang.t("X: one block or a whole surface")
else
text=text.."   "..OF.lang.fill("X: brush @",forge.brush_name())
end
elseif forge.held==nil and forge.current_tool()=="terrain"and type(forge.terrain_legend)=="function"then
local line,below=forge.terrain_legend()
text=line
under={text=below}
elseif forge.held==nil and forge.current_tool()=="look"and type(forge.look_legend)=="function"then
local line,below=forge.look_legend()
text=line
under={text=below}
elseif forge.held==nil and forge.current_tool()=="tune"and type(forge.props_legend)=="function"then
local line,below=forge.props_legend()
text=line
under={text=below}
elseif forge.held==nil and forge.current_tool()=="aids"and type(forge.aids_legend)=="function"then
local line,below=forge.aids_legend(forge.legend_kbm())
text=line
under={text=below}
elseif forge.held==nil and forge.current_tool()=="move"then
local line,below=forge.move_legend()
text=line
under={text=below}
elseif forge.held==nil and forge.in_hand()~=nil
and forge.aimed_at()~=nil then
text=OF.lang.t("Things  -  B: pick up what the ring is round")
under={text=dc()}
turning={text=OF.lang.t(forge.legend_kbm()and"R+wheel: turn what the ring is round"
or"R+right stick: turn what the ring is round")}
elseif forge.held==nil and forge.in_hand()~=nil then
text=OF.lang.fill("Things  -  B: another @",
OF.lang.t(forge.kind_name()or""))
under={text=dc()}
if forge.legend_kbm()then
turning={text=OF.lang.t("L+Move: height   L+wheel: size   R+wheel: turn   right click: take one out")}
else
turning={text=OF.lang.t("L+stick: height   L+right stick: size   "
.."R+stick: nearer/further/sideways   R+right stick: turn   R+X: all things")}
end
elseif forge.held==nil then
text=OF.lang.t("Things  -  B: pick up")
under={text=dc()}
if forge.aimed_at()~=nil then
turning={text=OF.lang.t(forge.legend_kbm()and"R+wheel: turn what the ring is round"
or"R+right stick: turn what the ring is round")}
end
else
if forge.foreign_held()then
text=OF.lang.t(
"Holding the level's own  -  B: place   Z: put it back")
else
text=OF.lang.fill("Holding, @  -  B: place   L+B: copy   Z: delete",
OF.lang.t(forge.size_name()))
end
under={text=OF.lang.t(
"L+stick: height   L+right stick: size   "
.."R+stick: nearer/further/sideways   R+right stick: turn")}
if forge.legend_kbm()and not forge.foreign_held()then
under={text=OF.lang.t("wheel: size   R+wheel: turn   drag the ring: turn   drag the arrow: height")}
end
end
local gold=OF.util.gold()
local oY=forge.held==nil and{text=OF.lang.t(forge.TOOLS_LINE)}or nil
forge.legendNow=forge.legend_lines(text,{under,turning,oX,oY},cc())
forge.draw_legend(forge.legendNow)
forge.draw_shape_wheel()
forge.draw_tool_wheel()
if not forge.cursor_hidden()then forge.draw_pointer()end
if forge.held~=nil then
forge.draw_gizmo()
return
end
local oZ=forge.wheelOpen==true
if not forge.cursor_hidden()then fY()end
forge.draw_paths()
if oZ then return end
local gi=djui_hud_get_screen_width()
local ko=djui_hud_get_screen_height()
local cell,gap=46,6
local total=aE*cell+(aE-1)*gap
local left=(gi-total)*0.5
local top=ko-cell-26
local rM=bV and aF or 1
local kp=top-(rM-1)*(cell+gap)
for row=1,rM do
local page=bV and row or forge.inventory
local di=kp+(row-1)*(cell+gap)
local here=(page==forge.inventory)
local slots=forge.bars[page]or{}
for i=1,aE do
local x=left+(i-1)*(cell+gap)
local mine=here and(i==forge.slot)
local kq=slots[i]~=nil
local hh=110
if mine then hh=255 elseif here then hh=165 end
local window=kq and forge.block_slot_pick(slots[i])==nil
OF.util.plate(x,di,cell,cell,{
alpha=window and math.floor(hh*0.3)or hh,
accent=(mine and not window)and OF.util.gold()or nil,
})
if mine and window then
local g=OF.util.gold()
OF.util.rect(x,di+cell,cell,2,g.r,g.g,g.b,255)
end
local qi=#forge.barRects+1
local bp=forge.barPool[qi]
if bp==nil then
bp={}
forge.barPool[qi]=bp
end
bp.x,bp.y,bp.w,bp.h,bp.page,bp.slot=x,di,cell,cell,page,i
forge.barRects[qi]=bp
if kq then
forge.draw_slot(slots[i],x+5,di+5,cell-10,hh,page..":"..i)
end
local label=tostring(i)
local width=forge.slotNumberWidth[i]
if width==nil then
width=OF.util.width(label,forge.SLOT_NUMBER)
forge.slotNumberWidth[i]=width
end
local lit=kq and 255 or 200
OF.util.text(label,x+cell-width-5,di+cell-22,forge.SLOT_NUMBER,
lit,lit,here and 0 or lit,here and 255 or 210)
end
local mark=here and(tostring(page).."/"..tostring(aF))
or tostring(page)
local m_=OF.util.width(mark,0.5)
local rN=OF.util.text_lift(0.5)
OF.util.rect(left-m_-14,di+cell-16+3*rN,m_+8,26*rN,
13,11,18,here and 200 or 150)
OF.util.text(mark,left-m_-10,
di+cell-16,0.5,255,255,255,here and 200 or 120)
end
local name=forge.slot_name(forge.slot)
if name~=nil then
local v9=OF.lang.t(name)
local width=OF.util.width(v9,0.6)
OF.util.text(v9,(gi-width)*0.5,kp-20,0.6,
255,255,255,235)
end
end
local function render()
if not forge.open then return end
forge.preview_hud_pass()
local opened=forge.cell_pass_open()
kI()
forge.cell_pass_close(opened)
end
hook_event(HOOK_ON_HUD_RENDER,render,{group="FREE"})
forge.CATEGORIES=forge.CATEGORIES or{}
function forge.shelf_of(key)
for _,shelf in ipairs(forge.CATEGORIES)do
for _,on in ipairs(shelf.keys)do
if on==key then return shelf.name end
end
end
return nil
end
forge.BLURBS={
stage="something to stand on that you shape yourself - it can sit still, turn or lift",
trampoline="throws whoever lands on it back up into the air",
poolblock="a box of real water to swim in, any size, one object - Y on it sets its far corner and its depth",
clearpipe="glass pipe pieces that join on the grid into one pipe: Y picks straight, upright or a bend, and a piece laid against an open end turns to join it; it draws in players and crates and shoots them out of its open end, a shut end sends them back",
betachest="the chest that was cut - it opens as you walk up, and holds only air",
betakey="the key nobody ever got to use - it falls, turns, and whoever touches it takes it",
betaflame="a big flame that swings to and fro - and burns whoever it catches",
fakestar="a Power Star that tumbles on the spot - and that nobody can ever collect",
betashell="the game's own test object to carry - pick it up with B and throw it",
iceplate="a plate of ice to stand on - a ground pound shatters it for 30 seconds",
warppipe="the game's pipe - pick a level or another pipe for it to lead to",
onoff="a red or a blue block of the level's ON/OFF - red stands on ON, blue on OFF; an ON/OFF block flips them",
triblock="a pink wedge at a wall's foot - run into it flat out to run up the wall",
goomba="walks at whoever is nearest, and one stomp ends it",
bobomb="walks up, lights its fuse and blows up",
koopa="the shell-less one - he runs off, and dives for a shell",
bully="charges, and tries to shove you off the edge",
chillbully="the cold one, and it shoves just as hard",
chuckya="grabs whoever comes close and throws them",
spiny="walks about on its own, with no Lakitu to throw it",
pokey="a stack of segments that comes apart one at a time",
spindrift="walks at you, and stomping one twirls you off the top",
blizzard="throws snowballs at anybody who comes into range",
scuttlebug="sits still until somebody is close, then charges",
heaveho="picks you up and throws you into the air",
moneybag="poses as a coin, hops away, and turns on you",
montymole="a hole with a mole in it that pops up and throws rocks",
whomp="a floor that walks, and falls flat on whoever is under it",
thwomp="waits overhead and slams down on whatever is below",
chainchomp="lunges the length of its chain at anybody near",
piranha="sleeps until somebody comes close, then bites",
firepiranha="hides in the ground, then stands up and spits fire",
kingbobomb="throws whoever grabs him, and has to be thrown first",
whompking="slams down, and the weak spot is his back",
bigbully="charges hard, and only an edge over lava finishes him",
bigchill="the ice one, and cold water is what finishes him",
wiggler="takes three ground pounds, and speeds up after each",
bowser="the whole fight anywhere - bombs are what hurt him",
finalbowser="the last fight - three bombs, shockwaves, and the Grand Star",
amp="circles a point and shocks whoever touches it",
homingamp="the Amp that comes after you instead of circling",
bulletbill="flies straight ahead and bursts on whatever it hits",
swoop="hangs still, then dives at whoever passes under",
flyguy="hovers over you, then lunges or breathes fire",
lakitu="follows on a cloud and drops Spinies behind you",
snufit="floats out of reach and shoots from a distance",
klepto="swoops past and takes the cap off your head",
boo="hides while you face it and comes at your back",
mrI="an eye that watches - run rings round it to pop it",
bookend="waits until you look at it, then flies straight at you",
piano="sits there doing nothing at all until you are close",
chair="slides across the floor at whoever walks by",
unagi="the eel, and it swims a fixed course of its own",
bubba="it swallows whoever swims into it",
skeeter="the water strider, and it is better on a lake than a floor",
bub="a fish that bites - it goes into water only",
clam="it waits open, then shuts on whoever swims through",
mips="catch him and carry him - he runs only in the castle",
yoshi="he stays where you put him - talk to him for lives",
penguin="you can pick her up and carry her about",
tree="scenery with a hitbox, and nothing more than that",
cannon="walk into it, aim, and fire yourself across the level",
jukebox="a jukebox that plays the track you pick - Y at it stops and starts it, loudest close by",
soundspot="a pad that plays a game sound whenever somebody steps on it",
coin="worth one, and it stays exactly where you put it",
bluecoin="worth five, and it hops away before it fades",
redcoin="worth two, and it counts if the level has a red star",
coins="eight coins in a shape, for one press",
["1up"]="an extra life for whoever touches it",
["1upwalk"]="an extra life that runs away when you go for it",
heart="spin through it and it gives your health back",
wingcap="pick it up and fly - it stays until somebody takes it",
box="smash it, and it bursts into coins",
smallbox="holdable and throwable, and it breaks into a coin",
exclam="hit it from below for what is inside",
metalbox="heavy - push it about, and it holds a switch down",
shell="ride it, and it carries you over water and lava",
waterbomb="falls, bounces twice and bursts on the third landing",
bowling="rolls off and keeps going - six make a hillside",
ball="kick it, or land on top to roll it - A jumps, X gets off",
fire="a flame that bounces along and then burns out",
firespitter="a small ball that stays put and spits flames at you",
bowserbomb="bursts on touch - throw Bowser into one to hurt him",
flamejet="an invisible jet that fires at anybody who comes near",
fireball="an invisible vent, and what you see is what it throws",
snowvent="an invisible vent that sends snow mounds sliding out",
firebar="a turning block with a bar of fire out of each side",
firebridge="turns on the spot, and carries fire on its ends",
lavaplat="a wide slab that tilts underfoot - made to be fought on",
toxbox="a stone cube that rolls along and flattens you",
tweester="chases, throws whoever it catches upward, then rests",
grindel="a stone slab that lifts and stamps down again",
grindelh="the same slab, sliding across instead of stamping",
spindel="a stone block that turns as it slides along",
boulder="rolls off at a heading of its own the moment it exists",
pillar="topples onto whoever comes and stands under it",
trapdoor="opens under whoever stands on it, doors and all",
fallwall="waits for somebody near, drops, and re-arms itself",
risewall="rises and sinks on a loop of its own - a piston",
squishplat="squashes flat and stretches out again",
donut="shakes underfoot, falls, and is back once you leave",
checkplat="a plain solid floor, and you can put it in mid-air",
floatplat="rides the water, not your height - aim at water",
raft="rides the water and tips under you - aim at the water",
kickboard="punch it to rock it, then jump-kick its top to fell it",
tumbling="falls apart under you, and rebuilds once you leave",
drumroll="turns under your feet as you walk along it",
logwide="the same roll, with more room to stand on",
rockblock="sinks under you, and settles below where you aim",
sinkplat="dips under your weight and comes back up after you",
tugplat="it averages everybody standing on it - a tug of war",
tiltplat="tilts whichever way the weight on it is",
meshplat="a mesh floor that slides back and forth on its own",
elevator="rides up and down its own shaft, with nobody asking it",
arrowlift="rises while you stand on it, and no two are in step",
towerlift="starts when somebody stands on it and stops at the top",
rrlift="sinks under you, and climbs back when you step off",
checkers="one press gives two platforms, riding past each other",
ferris="one press builds the whole wheel and its four cars",
cageplat="bobs on the spot, and brings a climbing pole up with it",
ttclift="rides up and down at the clockwork's own speed",
seesaw="tilts under weight - a bridge and a hazard at once",
swingplat="swings from one side of a gap to the other",
octaplat="an eight-sided floor that spins where it stands",
hexring="a ring that turns - stand on the rim and ride it",
ttccog="a flat cog, and you stand on it while it turns",
ttcgear="a gear turning on its face, like a hand round a clock",
ttcsolid="a solid block that turns end over end",
ttctread="a belt that carries you along while you stand still",
ttcpend="swings across the gap and takes you over with it",
ttcbar="slides out and shoves whoever is standing in the way",
ttcpit="drops out from under you, and comes back again",
ttcspin="spins on its own, at whatever speed the clockwork runs",
purpleswitch="stand on it to press it - every purple switch here pressed at once flips ON/OFF",
capswitch="stand on it and that cap is on in your own file for good",
blueswitch="ground-pound it - the coins it shows are the level's own",
pole="the way back down off everything else on this page",
woodpost="ground-pound it and it goes down into the floor",
ausource="a lever, a button, a plate, a tripwire, a clock or a sensor - what starts a machine",
augate="AND, OR, NOT, XOR, a delay, a latch, a toggle, a comparator, a counter or a pulse",
aulamp="lights while a wire powers it",
audoor="a solid door that slides into the floor while a wire powers it",
aupiston="pushes out while powered and shoves whoever stands in front",
audispense="throws out something to catch each time a wire powers it",
autone="a speaker that sounds its tone each time a wire powers it - its tone is its setting",
auonoff="flips the level's red and blue ON/OFF blocks each time a wire powers it",
aubelt="carries whoever stands on it the way it faces, while powered",
auboost="launches whoever runs over it the way it faces, while powered",
ausignal="a sender passes power on its channel to every receiver on it, and starts movers on that number",
auactuate="takes the block or thing beside it away while powered - or shows it only then",
autrap="an electric fence, a spinning blade or a dart shooter - they hurt only while the lobby fights",
aupower="a generator, a battery or a solar cell - what outputs run on in Energy mode",
}
;(function(more)for key,Cw in pairs(more)do
if forge.BLURBS[key]==nil then forge.BLURBS[key]=Cw end
end end)({
fwoosh="a cloud that circles and blows away whoever stays near",
bookshelf="throws flying books at whoever faces it",
coffins="six coffins that stand up and flop on whoever runs past",
pitball="a heavy ball rolling round in place",
scuttlenest="a Scuttlebug drops out when somebody comes near",
sushi="a shark circling its home - water only",
ukiki="the monkey who steals your cap and runs",
bombcannon="fires water bombs at whoever comes near",
bombdrop="drops water bombs round whoever stands in range",
abfplat="starts moving once stood on, there and back",
firepyramid="tips toward whoever stands on it",
steerplat="steered by stepping on its four arrows (one per level steers)",
hiddenplat="shows while its purple switch counts down",
hiddenswitch="press it: hidden platforms and boxes show for a while",
largebomp="a big block that pushes out of the wall",
smallbomp="a block that pushes out of the wall",
drawbridge="two halves that open and close",
hexmesh="a flat see-through floor",
hexplat="a turning hexagon",
rockplat="rocks and sinks under whoever stands on it",
bobsquares="squares bobbing up and down",
turnplat="a platform turning round",
slideplat="slides back and forth",
squarepath="two platforms moving round a square",
expresslift="drops fast when stood on, then comes back",
woodspin="turns a quarter, rests, turns again",
wallslide="slides out of the wall and back",
wdwraft="floats on the water line - water only",
bbcannon="the fortress's Bullet Bill block, solid",
wftower="Whomp's Fortress's tower, solid",
["1upslide"]="an extra life that slides down slopes",
buddy="a friendly Bob-omb who talks",
door="a door that opens",
torch="a still flame that burns",
giantpole="a very tall pole to climb",
hidden1up="shows once its triggers are touched",
trigger1up="touch them all and the hidden 1-Up appears",
hiddenblue="shows while a blue coin switch runs",
jetstream="a current that pushes swimmers away - water only",
crazybox="a box that hops about; throw it to break it",
runbluecoin="a blue coin that runs away",
snowwind="the snowman's breath blows whoever comes near",
toad="a Toad with a castle hint",
towerdoor="punch it to break through",
wallleft="punch it to break it",
wallright="punch it to break it",
metalcap="pick it up: heavy and unhurt for a while",
vanishcap="pick it up: see-through and through walls for a while",
birds="a flock that takes off when somebody comes near",
butterfly="a butterfly that flies off when approached",
butterflies="three butterflies - one may be a bomb",
castleflag="the castle's waving flag",
hourhand="the castle clock's hour hand",
minutehand="the castle clock's minute hand",
pendulum="the castle clock's pendulum",
fish="a school of fish - water only",
pillarbase="a stone pillar base, solid",
bayrock="a big rock, solid",
cruiserwing="an airship's turning wing",
seaweed="a bundle of swaying seaweed",
shippart="a piece of the pirate ship, swaying",
sunkenship="a sunken ship's hull",
watermist="mist on the water - water only",
})
forge.VARIANT_NAME={
purpleswitch="How it stays pressed",
ausource="Which switch or sensor",
augate="Which gate",
aupiston="Which piston",
audispense="What it throws",
ausignal="What it is, sender or receiver",
autrap="Which trap",
clearpipe="Piece",
poolblock="How its water moves",
tree="Which tree",
thwomp="How high it rises",
tweester="How far it reaches",
firepiranha="Which size",
coins="Which shape",
seesaw="Which plank",
ttccog="Which cog",
ttcgear="Which gear",
ttcsolid="Which block",
ttctread="Which treadmill",
octaplat="Which platform",
boulder="What a wall does to it",
risewall="Where it starts",
cageplat="How far it settles",
capswitch="Which cap",
exclam="What is inside",
onoff="Which colour",
soundspot="Which sound",
}
forge.VARIANT_HELP={
purpleswitch="press to change how long it stays down - every purple switch pressed at once flips ON/OFF",
ausource="press to change what starts the machine",
augate="press to change what the gate does with what comes in",
aupiston="press to change whether its head brings back whoever stands on it",
audispense="press to change what comes out",
ausignal="press to change whether it sends or receives",
autrap="press to change the trap",
clearpipe="press for the next piece: straight, upright, a bend - laid against an open end it turns to join it",
poolblock="press to change what its surface does over time",
stage="press to change what it looks like and how it moves",
trampoline="press to change how hard it throws you",
tree="press to change which one you get",
soundspot="press to change the sound it plays",
thwomp="press to change how far it rises before each drop",
tweester="press to change how far away it will start chasing",
firepiranha="press to change its size - the bigger one takes a hit",
coins="press to change the shape the eight land in",
seesaw="press to change the plank, and what it is made of",
ttccog="press to change its shape",
ttcgear="press to change which of the three it is",
ttcsolid="press to change its shape",
ttctread="press to change its size and which way it runs",
octaplat="press to change its look and how fast it spins",
boulder="press to change what it does when it meets a wall",
risewall="press to change where in its cycle it starts",
cageplat="press to change how far down it settles",
capswitch="press to change which cap it switches on",
exclam="press to change what comes out when it is hit",
onoff="press to change between the red and the blue block",
}
forge.RECENT_TEXTURES=8
forge.recentTextures={}
function forge.remember_texture(material)
if material==nil then return end
local list=forge.recentTextures
for i=#list,1,-1 do
if list[i]==material then table.remove(list,i)end
end
table.insert(list,1,material)
while#list>forge.RECENT_TEXTURES do table.remove(list)end
end
function forge.choose_texture(material)
local index=forge.build_index(material,forge.build_shape())
or forge.build_index(material,"cube")
if index==nil then return false,"This build has no blocks to build with."end
local ok,why=forge.choose_block(index)
if ok then forge.remember_texture(material)end
return ok,why
end
local function cd(panel,entry,material,wa,shape)
local count=forge.shape_count(material)
shape=shape or forge.build_shape()
local at=forge.build_index(material,shape)or forge.build_index(material,"cube")
local laid=at~=nil and((OF.spawner or{}).BUILD_LIST or{})[at]or nil
return{
model=laid~=nil and laid.key or entry.key,
name=OF.lang.t(entry.name),
help=count>1 and OF.lang.fill("@ shapes",tostring(count))or OF.lang.t("cube only"),
texture=forge.picture_name(entry),
shape=shape,
here=material==wa,
material=material,
action=function()
OF.util.report(forge.choose_texture(material))
if forge.slotEdit~=nil then forge.build_into_slot()end
forge.after_pick(panel,entry.name)
end,
use={
word="as a mover...",
action=function()
if OF.util.report(forge.block_as_mover(material))then panel.close()end
end,
},
}
end
forge.texture_cell=cd
function forge.block_as_mover(material)
local ok,why=forge.choose_texture(material)
if not ok then return false,why end
ok,why=forge.set_tool("move")
if not ok then return false,why end
forge.moverKind="block"
OF.sounds.ui("select",OF.sounds.PICK)
return true,"Move & paths: B puts this block down moving, then B adds a point and Y lets the path go."
end
function forge.after_pick(panel,name)
if forge.slotEdit~=nil then
OF.notify.show("Slot @ now holds @","good",2,forge.slotEdit,OF.lang.t(name or""))
if type(panel.rebuild)=="function"then panel.rebuild()end
return false
end
panel.close()
return true
end
function forge.grid_rows(panel,rows,cells,tf,help)
local per=panel.grid_columns()
for start=1,#cells,per do
local m0={}
for i=start,math.min(#cells,start+per-1)do m0[#m0+1]=cells[i]end
table.insert(rows,panel.with_key(panel.grid_row(m0,per,help,"spawn_object"),
tf..":"..tostring(math.floor((start-1)/per)+1)))
end
end
function forge.inventory_first(panel,rows)
table.insert(rows,panel.with_right(panel.header_row(OF.lang.t("Inventory")),
OF.lang.fill("@ of @",tostring(forge.inventory),tostring(forge.inventory_count()))))
local function yM(index)
return function()
if index==forge.slot and forge.slotEdit==index then
forge.use_slot(index)
panel.close()
return
end
OF.util.report(forge.select_slot(index))
forge.slotEdit=index
OF.notify.show("Slot @ is picked to fill - press it again to use it","info",3,index)
if type(panel.rebuild)=="function"then panel.rebuild()end
end
end
local cells={}
for i=1,forge.slot_count()do
local name=forge.slot_name(i)
cells[i]={
name=tostring(i).." "..(name~=nil and OF.lang.t(name)or OF.lang.t("empty")),
model=forge.bar[i],
help=OF.lang.t("press picks this slot to fill; press it again to use it; right click or X empties it"),
here=i==forge.slot,
action=yM(i),
slot=i,
}
end
table.insert(rows,panel.with_key(panel.grid_row(cells,#cells,
OF.lang.t("press picks this slot to fill; press it again to use it"),"spawn_object"),"inv:slots"))
if forge.in_hand()~=nil then
table.insert(rows,panel.with_key(panel.with_help(panel.gated_row("spawn_object",
OF.lang.fill("Use slot @",tostring(forge.slot)),255,255,255,function()
forge.use_slot(forge.slot)
panel.close()
end),OF.lang.t("puts the picked slot in hand and closes the menu")),"inv:use"))
end
local lB=panel.with_right(panel.gated_row("spawn_object",
OF.lang.t("Next inventory"),255,255,255,function()
OF.util.report(forge.select_inventory(forge.inventory+1))
end),OF.lang.fill("@ of @",tostring(forge.inventory),tostring(forge.inventory_count())))
lB.mine=true
table.insert(rows,panel.with_key(panel.with_help(panel.with_slider(lB,
forge.inventory-1,forge.inventory_count()-1,function(wanted)
OF.util.report(forge.select_inventory(wanted+1))
end),OF.lang.t("shows the next of the three bars here")),"inv:next"))
if type(panel.pop_row)=="function"then
table.insert(rows,panel.with_key(panel.with_help(panel.pop_row(OF.lang.t("Empty..."),{
panel.with_help(panel.confirm_row("forgebar",
OF.lang.t("Empty this inventory"),255,140,90,
function()OF.util.report(forge.clear_bar())end),
OF.lang.t("clears the six slots on screen and leaves the rest")),
panel.with_help(panel.confirm_row("forgebars",
OF.lang.t("Empty every inventory"),255,140,90,
function()OF.util.report(forge.clear_bars())end),
OF.lang.t("clears all eighteen slots, not only the six shown")),
},255,140,90),OF.lang.t("the six slots on screen, or all eighteen")),"inv:empty"))
end
end
function forge.step_look(step)
local key=forge.in_hand()
if key==nil then return false,"Nothing in this slot."end
local entry=OF.util.asks(OF.spawner,"find")and OF.spawner.find(key)or nil
local lC=OF.util.asks(OF.spawner,"group_of")and OF.spawner.group_of(key)~=nil
if entry==nil or(not lC and(entry.variants==nil or#entry.variants<2))then
return false,"This has only one look."
end
if not OF.spawner.next_variant(key,step or 1)then return false,"This has only one look."end
if lC then
key=OF.spawner.group_key(key)
forge.set_slot(key)
entry=OF.spawner.find(key)or entry
end
OF.notify.show("@: @","info",2,OF.lang.t(entry.name),OF.lang.t(OF.spawner.variant_name(key)or""))
return true
end
function forge.use_slot(index)
if forge.build_on==true then forge.build_toggle()end
forge.slotEdit=nil
OF.util.report(forge.choose_slot(index))
end
function forge.build_blocks_rows(panel,rows)
forge.inventory_first(panel,rows)
local shelves={}
for _,shelf in ipairs((OF.spawner or{}).BUILD_SHELVES or{})do
local first=OF.spawner.build_find(shelf.keys[1])
if first~=nil and forge.shape_of(first)=="cube"then
table.insert(shelves,shelf)
end
end
local o_=forge.build_material()
local lD=forge.build_shape()
local hj={}
if#shelves>1 then
for _,material in ipairs(forge.recentTextures)do
local entry=OF.spawner.build_find("blk"..material)
if entry~=nil then table.insert(hj,entry)end
end
end
local kr=OF.lang.t("left and right walk the blocks; A takes one in the shape in hand")
if#hj>0 then
table.insert(rows,panel.with_right(
panel.header_row(OF.lang.t("Picked last")),tostring(#hj)))
local cells={}
for _,entry in ipairs(hj)do
cells[#cells+1]=cd(panel,entry,forge.material_of(entry),o_,lD)
end
forge.grid_rows(panel,rows,cells,"recent",kr)
end
for _,shelf in ipairs(shelves)do
if#shelves>1 then
table.insert(rows,panel.with_right(
panel.header_row(OF.lang.t(shelf.name)),tostring(#shelf.keys)))
end
local cells={}
for _,key in ipairs(shelf.keys)do
local entry=OF.spawner.build_find(key)
local material=forge.material_of(entry)
if entry~=nil and material~=nil then
cells[#cells+1]=cd(panel,entry,material,o_,lD)
end
end
forge.grid_rows(panel,rows,cells,"shelf:"..tostring(shelf.name),kr)
end
local dH={}
for index,entry in ipairs((OF.spawner or{}).BUILD_LIST or{})do
if entry.decor~=nil then table.insert(dH,{index=index,entry=entry})end
end
if#dH>0 then
table.insert(rows,panel.with_right(panel.header_row(OF.lang.t("Decor")),
tostring(#dH)))
local gold=OF.util.gold()
for _,d in ipairs(dH)do
local here=forge.build_pick==d.index and forge.prefabPick==nil
local ks=panel.with_key(panel.with_help(
panel.gated_row("spawn_object",OF.lang.t(d.entry.name),
here and gold.r or 255,here and gold.g or 255,here and gold.b or 255,
function()
OF.util.report(forge.choose_block(d.index))
if forge.slotEdit~=nil then forge.build_into_slot()end
forge.after_pick(panel,d.entry.name)
end),
OF.lang.t("one object - B lays it, R+right stick turns it")),
"decor:"..d.entry.key)
ks.pickCell={key=d.entry.key,name=OF.lang.t(d.entry.name),here=here}
table.insert(rows,ks)
end
end
local prefabs=forge.prefab_list()
if#prefabs>0 then
table.insert(rows,panel.with_right(panel.header_row(OF.lang.t("Prefabs")),
tostring(#prefabs)))
local gold=OF.util.gold()
for index,prefab in ipairs(prefabs)do
local here=forge.prefabPick==index
table.insert(rows,panel.with_right(panel.with_help(
panel.gated_row("spawn_object",prefab.mine and prefab.name or OF.lang.t(prefab.name),
here and gold.r or 255,here and gold.g or 255,here and gold.b or 255,
function()
OF.util.report(forge.prefab_choose(index))
panel.close()
end),
prefab.mine and OF.lang.t("yours, kept on this machine - B lays it, R+right stick turns it")
or OF.lang.t("B lays the whole build at the cursor - R+right stick turns it")),
OF.lang.fill("@ blocks",tostring(#prefab.pieces))))
end
local lE=panel.gated_row("spawn_object",OF.lang.t("Size when laid"),255,255,255,
function()OF.util.report(forge.prefab_scale_step())end)
lE.mine=true
table.insert(rows,panel.with_help(panel.with_right(lE,
OF.lang.fill("@x",tostring(forge.prefabScale))),
OF.lang.t("1x, 2x or 3x - every piece of the build bigger round its corner")))
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Save the marked box to my prefabs"),255,255,255,function()
OF.util.report(forge.my_prefab_save())
end),OF.lang.t("your blocks and shapes inside the box, kept on this machine for every lobby")))
local kt=forge.prefab_picked()
if kt~=nil and kt.mine then
local o0=forge.prefabPick-#((OF.spawner or{}).PREFABS or{})
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.fill("Forget @",kt.name),255,160,150,function()
OF.util.report(forge.my_prefab_forget(o0))
end),OF.lang.t("takes the picked prefab of yours off this machine")))
end
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Save the marked box as a prefab"),255,255,255,function()
OF.util.report(forge.prefab_capture())
end),OF.lang.t("your blocks inside the box, kept for tools/prefabs.py")))
end
table.insert(rows,panel.back_row())
return rows
end
function forge.build_pick_page(panel)
local rows={}
if forge.pick_blocks==true and forge.build_count()>0 then
return forge.build_blocks_rows(panel,rows)
end
forge.inventory_first(panel,rows)
local cat=OF.util.asks(OF.forgecat,"of")and OF.forgecat or nil
local view=cat~=nil and cat.view or nil
local tg=cat==nil or cat.tab_of_view(view)~=nil
local m1={}
local function shelf(name,keys,count)
local d6={}
for _,key in ipairs(keys)do
local entry=OF.spawner.find(key)
if entry~=nil and not(OF.util.asks(OF.spawner,"group_hidden")and OF.spawner.group_hidden(key))then
table.insert(d6,entry)
end
end
if#d6==0 then return 0 end
table.insert(rows,panel.with_right(panel.header_row(name),tostring(count or#d6)))
for _,entry in ipairs(d6)do forge.add_pick_rows(panel,rows,entry)end
return#d6
end
local function hint(text,wc)
table.insert(rows,panel.with_help(panel.row(OF.lang.t(text),255,255,255,function()
OF.notify.show(wc,"info",4)
end),OF.lang.t(wc)))
end
for _,one in ipairs(forge.CATEGORIES)do
if one.hidden or not tg or(cat~=nil and one.tab~=view)then
for _,key in ipairs(one.keys)do m1[key]=true end
else
for _,key in ipairs(one.keys)do m1[key]=true end
shelf(OF.lang.t(one.name),one.keys)
end
end
if view=="world"and type(cat.world_shelves)=="function"then
for _,w in ipairs(cat.world_shelves())do shelf(OF.lang.t(w.name),w.keys)end
end
if view=="hack"and type(cat.hack_shelves)=="function"then
local any=0
for _,w in ipairs(cat.hack_shelves())do any=any+shelf(w.name,w.keys)end
if any==0 then
table.insert(rows,panel.header_row(OF.lang.t("This romhack")))
hint("Nothing of the romhack's own here yet",
"Its objects show up here once you stand in a level that has them")
end
end
if view=="recent"then
if shelf(OF.lang.t("Recent"),cat.recent_keys())==0 then
table.insert(rows,panel.header_row(OF.lang.t("Recent")))
hint("Nothing placed yet","The things you place show up here, newest first")
end
elseif view=="fav"then
if shelf(OF.lang.t("Favourites"),cat.fav_keys())==0 then
table.insert(rows,panel.header_row(OF.lang.t("Favourites")))
hint("No favourites yet","Hold Y on a thing, or click its star, to keep it here")
end
elseif view=="search"then
local hk=cat.query or""
if hk~=""then
local things=cat.search(hk)
local blocks=type(cat.search_blocks)=="function"and cat.search_blocks(hk)or{}
local wd=cat.notice(cat.queryName or hk,#things+#blocks)
if shelf(wd,things,#things+#blocks)==0 then
table.insert(rows,panel.with_right(panel.header_row(wd),tostring(#blocks)))
end
hint(cat.CLEAR_HINT,cat.CLEAR_HINT)
if#blocks>0 then
local cells={}
local wg,ti=forge.build_material(),forge.build_shape()
for _,zH in ipairs(blocks)do
local material=forge.material_of(zH.entry)
if material~=nil then
cells[#cells+1]=cd(panel,zH.entry,material,wg,ti)
end
end
if#cells>0 then
table.insert(rows,panel.with_right(panel.header_row(OF.lang.t("Blocks")),tostring(#cells)))
forge.grid_rows(panel,rows,cells,"search",OF.lang.t("A takes the block in the shape in hand"))
end
end
if#things+#blocks==0 then
hint("Nothing matches","Try another word: /f and a word in chat, or a kind below")
end
end
table.insert(rows,panel.header_row(OF.lang.t("Search by kind")))
if hk~=""then
table.insert(rows,panel.with_help(panel.row(OF.lang.t("Clear the search"),255,255,255,
function()
cat.search_for("")
if type(panel.rebuild)=="function"then panel.rebuild()end
end),OF.lang.t("Type /f and a word in chat to search by name")))
end
for _,word in ipairs(cat.SEARCH_WORDS)do
local n=#cat.search(word.tag)
if n>0 then
table.insert(rows,panel.with_right(panel.with_help(panel.row(OF.lang.t(word.name),
255,255,255,function()
cat.search_for(word.tag,word.name)
if type(panel.rebuild)=="function"then panel.rebuild()end
end),OF.lang.t("Show every thing of this kind")),tostring(n)))
end
end
end
local hl={}
for _,entry in ipairs(OF.spawner.LIST)do
if m1[entry.key]~=true then table.insert(hl,entry)end
end
if#hl>0 then
table.insert(rows,panel.with_right(
panel.header_row(OF.lang.t("Everything else")),
tostring(#hl)))
for _,entry in ipairs(hl)do
forge.add_pick_rows(panel,rows,entry)
end
end
table.insert(rows,panel.back_row())
return rows
end
function forge.add_pick_rows(panel,rows,entry)
local lF=OF.util.asks(OF.spawner,"group_of")and OF.spawner.group_of(entry.key)~=nil
if lF then entry=OF.spawner.find(OF.spawner.group_key(entry.key))or entry end
local key=entry.key
local wh=forge.BLURBS[key]
local looks=lF or(entry.variants~=nil and#entry.variants>1)
local dj=panel.with_help(panel.gated_row("spawn_object",
OF.lang.t(entry.name),255,255,255,
function()
if forge.build_on==true then forge.build_toggle()end
OF.util.report(forge.load_slot(key))
forge.after_pick(panel,entry.name)
end),wh~=nil and OF.lang.t(wh)or nil)
dj.pickCell={key=key,name=OF.lang.t(entry.name),look=looks,
here=forge.in_hand()==key}
if key=="jukebox"then
dj.pickCell.use={
word="its track...",
said=forge.juke_next_name(),
action=function()
if OF.util.report(forge.juke_pick_begin())then panel.go("music")end
end,
}
end
if key=="wpnpickup"then
dj.pickCell.use={
word="its weapon...",
said=OF.spawner.variant_name("wpnpickup"),
action=function()
if OF.util.report(forge.wpn_pick_begin())then panel.go("weapons")end
end,
}
end
if entry.pipe and forge.pipe_pick_begin~=nil then
dj.pickCell.use={
word="where it leads...",
said=forge.pipe_dest_name(forge.pipeNext),
action=function()
if OF.util.report(forge.pipe_pick_begin(nil))then panel.go("groups")end
end,
}
end
table.insert(rows,dj)
if entry.variants~=nil and#entry.variants>1 then
local yN=OF.spawner.variant_name(key)
local choice=forge.VARIANT_HELP[key]
local named=forge.VARIANT_NAME[key]
if named==nil then
named=OF.lang.fill("Which @",string.lower(entry.name))
else
named=OF.lang.t(named)
end
local lG=panel.with_help(panel.with_right(
panel.gated_row("spawn_object","  "..named,
180,210,255,function()
OF.util.report(OF.spawner.next_variant(key))
end),
OF.lang.t(yN or"")),
choice~=nil and OF.lang.t(choice)or nil)
lG.pickHide=true
table.insert(rows,lG)
end
if key=="jukebox"then
local ku=panel.with_help(panel.with_right(
panel.gated_row("spawn_object","  "..OF.lang.t("Its track..."),180,210,255,function()
if OF.util.report(forge.juke_pick_begin())then panel.go("music")end
end),forge.juke_next_name()),
OF.lang.t("opens Music to pick what the next jukebox plays"))
ku.pickHide=true
table.insert(rows,ku)
end
if entry.pipe and forge.pipe_pick_begin~=nil then
local lH=panel.with_help(panel.with_right(
panel.gated_row("spawn_object","  "..OF.lang.t("Leads to..."),
180,210,255,function()
if OF.util.report(forge.pipe_pick_begin(nil))then panel.go("groups")end
end),
forge.pipe_dest_name(forge.pipeNext)),
OF.lang.t("opens Travel to pick the level the next pipe leads to"))
lH.pickHide=true
table.insert(rows,lH)
end
end
function forge.row_block_picture(panel,row)
return panel.with_right_picture(row,forge.build_swatch(),forge.build_shape(),
forge.build_flip==true and forge.build_flippable()==true)
end
function forge.build_page(panel)
local rows={}
local hm=panel.with_help(panel.gated_row("spawn_object",
OF.lang.t(forge.open and"Exit Forge"
or"Switch forge on"),
255,255,255,function()OF.util.report(forge.toggle())end),
OF.lang.t(forge.open and"the whole menu back; only Forge pages while it is on - A twice flies"
or"the Forge becomes your only mode: B builds, L+X opens the tools, A twice flies"))
if hm~=nil then
hm.danger=nil
hm.tone=forge.open and"danger"or false
end
table.insert(rows,hm)
local o1=OF.util.mode_notice("forge")
if o1~=nil then table.insert(rows,panel.label_row(o1))end
if forge.held~=nil then
table.insert(rows,panel.label_row(
OF.lang.t("Holding something. Close this to place it.")))
end
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",
OF.lang.t("Spawn..."),255,255,255,
function()
forge.pick_blocks=forge.build_on==true and forge.build_count()>0
forge.slotEdit=nil
panel.go("forgepick")
end),
tostring(#OF.spawner.LIST+forge.build_count())),
OF.lang.t("everything to place: custom, vanilla, cut content - Z on to blocks and shapes")))
local G=OF.gravity
if G~=nil and OF.gravaxes~=nil and G.dir~=nil and G.dir~=OF.gravaxes.DOWN
and OF.util.asks(OF.forgetravel,"revert_grav")then
table.insert(rows,panel.with_help(panel.row(OF.lang.t("Gravity back to down"),
255,255,255,function()
if OF.forgetravel.revert_grav(true)then
OF.notify.show("Gravity is down again","good",2)
end
end),
OF.lang.t("undoes a Gravity Pad's or your Gravity Swap's turn")))
end
table.insert(rows,panel.with_help(panel.row(OF.lang.t("Level..."),
255,255,255,function()panel.go("forgelevel")end),
OF.lang.t("saving builds, the signposts players leave, and clearing")))
table.insert(rows,panel.with_help(panel.row(OF.lang.t("Who builds..."),
255,255,255,function()panel.go("forgerules")end),
OF.lang.t("who may build, and how much space there is")))
table.insert(rows,panel.with_help(panel.row(OF.lang.t("More..."),
255,255,255,function()panel.go("forgemore")end),
OF.lang.t("the box, paths, inventories, your pad")))
if OF.util.asks(OF.campaths,"camera_door")then OF.campaths.camera_door(panel,rows)end
table.insert(rows,panel.back_row("fun"))
return rows
end
function forge.level_page(panel)
local rows={}
forge.keep_rows(panel,rows)
if OF.forgelevels~=nil and type(OF.forgelevels.level_row)=="function"then
OF.forgelevels.level_row(panel,rows)
end
if OF.util.asks(OF.sign,"build_posts_page")then
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("chat",OF.lang.t("Signposts players leave..."),
255,255,255,function()panel.go("signposts")end),
#OF.sign.posts()>0
and OF.lang.fill("@ up",tostring(#OF.sign.posts()))or""),
OF.lang.t("a board left where somebody stood, picked or written")))
end
forge.automation_rows(panel,rows)
forge.tiles_rows(panel,rows)
table.insert(rows,panel.label_row(OF.lang.t("Taking pieces down is on Control > Reset.")))
table.insert(rows,panel.back_row())
return rows
end
function forge.tiles_rows(panel,rows)
if not OF.util.asks(OF.util,"tiles_destinations")then return 0 end
local list=OF.util.tiles_destinations()
if#list==0 then return 0 end
table.insert(rows,panel.header_row(OF.lang.t("Build on The Tiles")))
local Cx=gNetworkPlayers[0]
for _,entry in ipairs(list)do
local here=Cx~=nil and Cx.currLevelNum==entry.level
and(Cx.currAreaIndex or 1)==(entry.area or 1)
local r=panel.gated_row("teleport_self",OF.lang.fill("Go to @",entry.name),
255,255,255,function()
OF.util.report(forge.tiles_go(entry))
panel.close()
end)
if here then r=panel.with_right(r,OF.lang.t("you are here"))end
table.insert(rows,panel.with_help(r,
OF.lang.t("takes you alone there; the lobby stays where it is")))
end
return#list
end
function forge.tiles_go(entry)
if entry==nil or type(entry.level)~="number"then return false,"That level is not here."end
if not OF.perms.can("teleport_self")then return false,"Your rank cannot do that."end
if not OF.util.asks(OF.net,"warp_local")then return false,"Travel is not loaded."end
local G1=OF.util.asks(OF.util,"destination_act")and OF.util.destination_act(entry)
or entry.act or 1
OF.net.warp_local(entry.level,entry.area or 1,G1)
return true
end
function forge.build_stats()
local out={pieces=0,blocks=0,melts=0,meltTris=0,dl=0,vtx=0,dlMax=0,vtxMax=0}
local S=OF.spawner
for _,entry in ipairs(forge.placed)do
if entry.object~=nil and entry.object.activeFlags~=0 then
out.pieces=out.pieces+1
if S~=nil and S.is_building~=nil and S.is_building(entry.key)then out.blocks=out.blocks+1 end
end
end
local tj=OF.terrain
local T=tj~=nil and tj._ or nil
local A=T~=nil and T.current or nil
for _,F in pairs(A~=nil and A.melted or{})do
out.melts=out.melts+1
for _,Lc in ipairs(F.nodes or{})do
for _,c in ipairs(Lc.chunks or{})do out.meltTris=out.meltTris+#(c.mtris or{})end
end
end
if tj~=nil and tj.budget~=nil and tj.budget.rows~=nil then
for _,row in ipairs(tj.budget.rows())do
if row.user=="terrain"then
out.dl,out.vtx,out.dlMax,out.vtxMax=row.dl or 0,row.vtx or 0,row.dlMax or 0,row.vtxMax or 0
end
end
end
return out
end
function forge.rules_page(panel)
local rows={}
local iW=OF.perms
if OF.util.asks(iW,"required")and OF.util.asks(iW,"tiers_in_use")then
local wi=OF.lang.fill("@ and up",OF.lang.t(iW.tier_name(iW.required("spawn_object"))))
if OF.util.is_host()and OF.util.asks(OF.find,"jump")then
table.insert(rows,panel.with_help(panel.with_right(
panel.row(OF.lang.t("Who may build..."),255,255,255,function()
OF.find.jump("perms","perm:spawn_object")
end),wi),
OF.lang.t("set on Ranks and permissions, the Forge's row")))
else
table.insert(rows,panel.with_right(panel.label_row(OF.lang.t("Who may build")),wi))
end
end
if OF.util.asks(OF.spawner,"room_text")then
table.insert(rows,panel.with_right(
panel.label_row(OF.lang.t("Room to build")),
OF.spawner.room_text()))
end
local moving=forge.moving_actors()
if moving~=nil then
table.insert(rows,panel.with_right(
panel.label_row(OF.lang.t("Moving enemies here")),
OF.lang.fill("@ of @",tostring(moving),tostring(forge.MOVING_ACTORS_LINE))))
end
local st=forge.build_stats()
table.insert(rows,panel.with_right(
panel.label_row(OF.lang.t("Your pieces here")),
OF.lang.fill("@ (@ blocks)",tostring(st.pieces),tostring(st.blocks))))
table.insert(rows,panel.with_right(
panel.label_row(OF.lang.t("Melted into the level")),
OF.lang.fill("@ melts, @ triangles",tostring(st.melts),tostring(st.meltTris))))
local qj=forge.auto_seconds()
local wj=qj>0 and OF.lang.fill("after @ s",tostring(qj))or OF.lang.t("off")
if OF.util.is_host()then
table.insert(rows,panel.with_help(panel.with_right(panel.row(
OF.lang.t("Melt still blocks"),255,255,255,
function()OF.util.report(forge.auto_step())end),wj),
OF.lang.t("blocks, shapes, decor nobody touches become level; reach for one and it is back")))
else
table.insert(rows,panel.with_right(panel.label_row(OF.lang.t("Melt still blocks")),wj))
end
if qj>0 and not forge.keep_on()then
table.insert(rows,panel.label_row(OF.lang.t("Melting waits while builds are not kept")))
end
local L=OF.forgelook
if L~=nil and type(L.allowed)=="function"then
local on=L.allowed()
local o2=panel.tick(on,OF.lang.t("Allow look changes"))
if OF.util.is_host()then
table.insert(rows,panel.with_help(panel.row(
o2,255,255,255,
function()OF.util.report(L.set_allowed(not L.allowed()))end),
OF.lang.t("off: only you dress things in other models; what they wear stays")))
rows[#rows].feature="forge"
else
table.insert(rows,panel.label_row(o2))
end
end
local o3=forge.auto_count()
if o3>0 then
table.insert(rows,panel.with_right(panel.label_row(OF.lang.t("Your pieces melted by themselves")),
tostring(o3)))
end
table.insert(rows,panel.with_right(
panel.label_row(OF.lang.t("Picture budget")),
OF.lang.fill("@, @",OF.lang.fill("@ of @ lists",tostring(st.dl),tostring(st.dlMax)),
OF.lang.fill("@ of @ buffers",tostring(st.vtx),tostring(st.vtxMax)))))
if OF.spawner~=nil and OF.spawner.RESERVE~=nil then
table.insert(rows,panel.with_right(
panel.label_row(OF.lang.t("Kept back for the level's own")),
tostring(OF.spawner.RESERVE)))
end
table.insert(rows,panel.with_right(
panel.label_row(OF.lang.t("Levels that can keep a build")),
OF.lang.fill("@ of @",tostring(#forge.keep_list()),tostring(forge.KEEP_LEVELS))))
table.insert(rows,panel.with_right(
panel.label_row(OF.lang.t("Pieces a kept build holds")),
OF.lang.fill("about @",tostring(forge.KEEP_ROOM_GUESS))))
table.insert(rows,panel.back_row())
return rows
end
function forge.box_rows(panel,rows)
local fX=forge.select_on==true
local lI=panel.gated_row("spawn_object",
panel.tick(fX,OF.lang.t("Select - mark a box")),
fX and 140 or 200,fX and 255 or 200,fX and 160 or 200,
function()OF.util.report(forge.select_toggle())end)
lI.mine=true
table.insert(rows,panel.with_help(lI,
OF.lang.t("B marks two corners and then picks up everything inside")))
if forge.marks()>0 then
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Drop the box"),
255,200,140,
function()OF.util.report(forge.select_clear())end),
tostring(forge.selected_count())),
OF.lang.t("forgets the corners and leaves any build where it stands")))
end
if forge.marks()>=2 and forge.build_count()>0 then
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Fill the box"),255,255,255,
function()OF.util.report(forge.box_fill(false))end),
OF.lang.t(forge.build_name()or"")),
OF.lang.t("the block in hand in every cell; X in game")))
table.insert(rows,panel.with_help(
panel.gated_row("spawn_object",OF.lang.t("Fill the box, hollow"),255,255,255,
function()OF.util.report(forge.box_fill(true))end),
OF.lang.t("only the six faces; R+X in game")))
end
if forge.delete_count()>0 then
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Delete what is in the box"),
255,170,150,
function()forge.delete_said()end),
tostring(forge.delete_count())),
OF.lang.t("your pieces inside it, on one undo; L+R+X in game")))
end
local lJ=forge.marks()>=2 and#forge.melt_in_box()or 0
if lJ>0 then
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Melt what is in the box"),
255,200,120,
function()forge.melt_said(false)end),
tostring(lJ)),
OF.lang.t("blocks, shapes, decor become level; L+B unmelts")))
end
if#forge.placed>0 then
table.insert(rows,panel.with_help(panel.gated_confirm_row("spawn_object","forgemeltall",
OF.lang.t("Melt my whole build"),255,200,120,
function()forge.melt_said(true)end),
OF.lang.t("all your blocks, shapes, decor here; L+B unmelts")))
end
if forge.clipboard_count()>0 then
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Forget the copy"),
255,200,140,
function()OF.util.report(forge.forget_copy())end),
tostring(forge.clipboard_count())),
OF.lang.t("empties what L+Z took, so R+Z stops offering it")))
end
end
function forge.delete_said()
local ok,taken=forge.delete_selection()
if not ok then
OF.util.report(false,taken)
return false
end
OF.notify.show("Deleted @ - L+B brings them back","warn",4,taken)
return true
end
function forge.inventory_rows(panel,rows)
table.insert(rows,panel.header_row(OF.lang.t("Inventories")))
local o4=panel.with_right(panel.gated_row("spawn_object",
OF.lang.t("Inventory"),
255,255,255,function()
OF.util.report(forge.select_inventory(forge.inventory+1))
end),OF.lang.fill("@ of @",tostring(forge.inventory),
tostring(forge.inventory_count())))
o4.mine=true
table.insert(rows,panel.with_help(panel.with_slider(o4,
forge.inventory-1,forge.inventory_count()-1,function(wanted)
OF.util.report(forge.select_inventory(wanted+1))
end),OF.lang.t("which of the three bars the six rows below show")))
for i=1,forge.slot_count()do
local index=i
local name=forge.slot_name(i)
local r,g,b=255,255,255
if i==forge.slot then
local gold=OF.util.gold()
r,g,b=gold.r,gold.g,gold.b
end
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object","   "..tostring(i),r,g,b,
function()OF.util.report(forge.choose_slot(index))end),
name~=nil and OF.lang.t(name)or OF.lang.t("empty")),
OF.lang.t("picks this slot - what is in it is what B puts down")))
end
if forge.in_hand()~=nil then
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Empty this slot"),255,200,140,
function()OF.util.report(forge.forget_kind())end),
OF.lang.t("forgets the kind in the slot you have picked")))
end
table.insert(rows,panel.with_help(panel.confirm_row("forgebar",
OF.lang.t("Empty this inventory"),255,140,90,
function()OF.util.report(forge.clear_bar())end),
OF.lang.t("clears the six slots on screen and leaves the rest")))
table.insert(rows,panel.with_help(panel.confirm_row("forgebars",
OF.lang.t("Empty every inventory"),255,140,90,
function()OF.util.report(forge.clear_bars())end),
OF.lang.t("clears all eighteen slots, not only the six shown")))
end
function forge.view_rows(panel,rows)
local kv=panel.gated_row("spawn_object",
panel.tick(forge.guide_on(),OF.lang.t("Show the jump's reach")),
255,255,255,function()
OF.util.report(forge.set_guide(forge.guide_on()and 1 or 2))
end)
kv.mine=true
table.insert(rows,panel.with_help(kv,
OF.lang.t("five jumps drawn as they fly from where you stand")))
end
function forge.pad_rows(panel,rows)
table.insert(rows,panel.header_row(OF.lang.t("Yours only - your screen and pad")))
forge.view_rows(panel,rows)
local o5=panel.gated_row("spawn_object",
panel.tick(forge.mouse_aim_on,OF.lang.t("Aim with the mouse")),
255,255,255,function()
OF.util.report(forge.set_mouse_aim(not forge.mouse_aim_on))
end)
o5.mine=true
table.insert(rows,panel.with_help(o5,
OF.lang.t("the pointer places and builds; the wheel steps the shape")))
if forge.mouse_aim_on then
local lK=panel.gated_row("spawn_object","  "..OF.lang.t("Mouse aims with"),
255,255,255,function()
OF.util.report(forge.set_mouse_aim_mode(
forge.mouse_aim_mode=="pointer"and"crosshair"or"pointer"))
end)
lK.mine=true
table.insert(rows,panel.with_help(panel.with_right(lK,
OF.lang.t(forge.MOUSE_AIM_NAMES[forge.mouse_aim_mode]or"")),
OF.lang.t("pointer: middle drag turns; crosshair: mouse turns")))
end
if not OF.util.asks(OF.input,"step_forge_scale")then return end
table.insert(rows,panel.with_help(panel.with_right(
panel.row(OF.lang.t("Reach and turn sensitivity"),255,220,120,
function()OF.input.step_forge_scale()end),
OF.lang.fill("@ of @",tostring(OF.input.forge_scale_index()),
tostring(OF.input.forge_scale_count()))),
OF.lang.t("how hard your stick bites while you hold something")))
local eP=OF.input.forge_inverts_pitch()
table.insert(rows,panel.with_help(panel.row(panel.tick(eP,
OF.lang.t("Invert turning up and down (not the camera)")),
eP and 140 or 200,eP and 255 or 200,eP and 160 or 200,
function()OF.input.toggle_forge_invert_pitch()end),
OF.lang.t("flips up and down on the stick that turns what you hold")))
local kJ={
chord="while a combo is held",
holding="the whole time you hold something",
off="never",
}
table.insert(rows,panel.with_help(panel.with_right(
panel.row(OF.lang.t("Hold the camera still"),255,255,255,
function()OF.input.step_forge_camera()end),
OF.lang.t(kJ[OF.input.forge_camera()]or"while a combo is held")),
OF.lang.t("stops the camera swinging about while you aim")))
end
function forge.next_block_rows(panel,rows)
if forge.build_count()==0 then return end
table.insert(rows,panel.with_help(
panel.header_row(OF.lang.t("The next block")),
"how the block B lays is turned, mirrored and painted"))
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Turn the next block"),
255,255,255,function()
OF.util.report(forge.build_turn_by(1))
end),
OF.lang.t(forge.build_turn_name())),
OF.lang.t("a quarter turn a press; R+right stick turns it in game")))
table.insert(rows,panel.with_help(
panel.gated_row("spawn_object",
panel.tick(forge.build_flip,OF.lang.t("Upside down")),
255,255,255,function()
OF.util.report(forge.build_flip_toggle())
end),
OF.lang.t("slopes, corners, slabs only: overhangs, ceilings")))
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Symmetry"),
255,255,255,function()
OF.util.report(forge.sym_next())
end),
OF.lang.t(forge.sym_name())),
OF.lang.t("mirror planes on the aimed cell; B and R+B mirrored")))
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("Brush"),
255,255,255,function()
OF.util.report(forge.set_brush(forge.brush+1))
end),
forge.brush_name()),
OF.lang.t("cells B lays at once, on the face aimed at")))
table.insert(rows,panel.with_help(panel.with_right(
panel.gated_row("spawn_object",OF.lang.t("B does"),
255,255,255,function()
OF.util.report(forge.build_tool_next())
end),
OF.lang.t(forge.build_tool_name())),
OF.lang.t("lay, or paint the texture onto blocks keeping their shape")))
end
forge.MORE_SHUT={"Undo history","The next block","Moving platforms","Star slings",
"Looks","Inventories","Yours only - your screen and pad"}
function forge.more_page(panel)
local rows={}
forge.pipe_rows(panel,rows)
forge.box_rows(panel,rows)
forge.timeline_rows(panel,rows)
forge.next_block_rows(panel,rows)
forge.mover_rows(panel,rows)
forge.sling_rows(panel,rows)
if OF.forgelook~=nil and type(OF.forgelook.more_rows)=="function"then OF.forgelook.more_rows(panel,rows)end
if OF.forgemaker~=nil and type(OF.forgemaker.more_rows)=="function"then OF.forgemaker.more_rows(panel,rows)end
if OF.forgeprops~=nil and type(OF.forgeprops.more_rows)=="function"then OF.forgeprops.more_rows(panel,rows)end
forge.pad_rows(panel,rows)
for _,r in ipairs(rows)do
if r.heading and r.help==nil then
local wk=forge.MORE_HEADING_HELP[OF.util.plain(tostring(r.text))]
if wk~=nil then r.help=OF.lang.t(wk)end
end
end
table.insert(rows,panel.back_row())
return rows
end
function forge.automation_rows(panel,rows)
local C=OF.logic~=nil and OF.logic.circuit or nil
if C==nil or type(C.budget_text)~="function"then return end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Automation here")),
OF.lang.t("this level's automation budget and its Energy mode")))
table.insert(rows,panel.info_row(C.budget_text(),
OF.lang.t("this level's parts and wires against what one level runs")))
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
panel.tick(C.energy_here(),OF.lang.t("Energy mode here")),255,255,255,
function()OF.util.report(C.set_energy(not C.energy_here()))end),
OF.lang.t("outputs need power sources; past what they give, the highest numbers go dark first")))
end
forge.MORE_HEADING_HELP={
["Undo history"]="your steps, newest first - one press jumps there",
["Moving platforms"]="blocks and logs on paths; the Move & paths tool in game",
["Star slings"]="where the star you choose throws, and how high the arc",
["Looks"]="the model a thing of yours wears - the Look tool in game",
["Inventories"]="three bars of six slots; the Things tool steps them",
["Yours only - your screen and pad"]="what your screen shows, how your mouse aims and your stick turns - here only",
}
function forge.menu_rows(panel)
local out={}
for _,build in ipairs({forge.build_page,forge.level_page,forge.rules_page,
forge.more_page,forge.clear_page,forge.kept_page})do
for _,row in ipairs(build(panel))do out[#out+1]=row end
end
return out
end
local ir=false
hook_event(HOOK_ON_LEVEL_INIT,function()
if ir then return end
ir=true
forge.load_bar()
end,{group="FREE",lend="of_forge.lua"})
forge.FLY_TAP=8
forge.FLY_SPEED=32
forge.FLY_LIFT=22
forge.FLY_LEAN=0x0C00
forge.ACT_FLY=(function()
local shared=OF.act~=nil and OF.act.shared or nil
if type(shared)~="function"then return nil end
local ok,a=pcall(shared,(ACT_GROUP_AIRBORNE or 0x080)|(ACT_FLAG_AIR or 0x800))
return ok and a or nil
end)()
forge.flyTapAt=nil
function forge.fly_tap(m,now)
if forge.ACT_FLY==nil or m==nil or m.playerIndex~=0 or not forge.open then return false end
local last=forge.flyTapAt
if last~=nil and now-last<=forge.FLY_TAP then
forge.flyTapAt=nil
if OF.act.of(m)==forge.ACT_FLY then
set_mario_action(m,ACT_FREEFALL,0)
else
local a=OF.act.of(m)or 0
if OF.util.has_flag(a,ACT_FLAG_SWIMMING_OR_FLYING or 0)or OF.util.has_flag(a,ACT_FLAG_INTANGIBLE or 0)
or OF.util.has_flag(a,ACT_FLAG_HANGING or 0)or OF.util.has_flag(a,ACT_FLAG_ON_POLE or 0)
or m.riddenObj~=nil then
return false
end
set_mario_action(m,forge.ACT_FLY,0)
m.vel.y=math.max(m.vel.y or 0,0)
end
return true
end
forge.flyTapAt=now
return false
end
function forge.act_fly(m)
local t=(m.actionTimer or 0)+1
m.actionTimer=t
if CHAR_ANIM_IDLE_HEAD_CENTER~=nil then set_character_animation(m,CHAR_ANIM_IDLE_HEAD_CENTER)end
local o6=m.marioObj~=nil and m.marioObj.header.gfx or nil
local speed=math.sqrt((m.vel.x or 0)^2+(m.vel.z or 0)^2)
local wl=math.floor(forge.FLY_LEAN*math.min(1,speed/forge.FLY_SPEED))
if m.playerIndex~=0 then
if o6~=nil then o6.angle.x=wl end
return false
end
if not forge.open then return set_mario_action(m,ACT_FREEFALL,0)end
local down=m.controller~=nil and m.controller.buttonDown or 0
local wm=OF.util.clamp((m.intendedMag or 0)/32,0,1)
if wm>0.05 then
local gap=(((m.intendedYaw or 0)-(m.faceAngle.y or 0)+0x8000)%0x10000)-0x8000
m.faceAngle.y=((m.faceAngle.y or 0)+OF.util.clamp(gap,-0x1000,0x1000))%0x10000
end
local yO=0
if OF.util.has_flag(down,A_BUTTON or 0x8000)then yO=forge.FLY_LIFT end
if OF.util.has_flag(down,L_TRIG or 0x0020)then yO=-forge.FLY_LIFT end
local want=forge.FLY_SPEED*wm
m.forwardVel=want
m.vel.x=want*sins(m.intendedYaw or m.faceAngle.y)
m.vel.z=want*coss(m.intendedYaw or m.faceAngle.y)
if wm<=0.05 then m.vel.x,m.vel.z=0,0 end
m.vel.y=yO
m.peakHeight=m.pos.y
local step=perform_air_step(m,0)
if o6~=nil then
o6.angle.x=wl
o6.pos.y=m.pos.y+3*sins((t*0x300)%0x10000)
end
if step==AIR_STEP_LANDED and yO<=0 then
return set_mario_action(m,ACT_FREEFALL_LAND,0)
end
return false
end
function forge.fly_gravity(m)end
if forge.ACT_FLY~=nil and type(hook_mario_action)=="function"then
hook_mario_action(forge.ACT_FLY,{every_frame=forge.act_fly,gravity=forge.fly_gravity})
end
forge.flyClock=0
hook_event(HOOK_MARIO_UPDATE,function(m)
if m==nil or m.playerIndex~=0 then return end
forge.flyClock=forge.flyClock+1
if not forge.open then
forge.flyTapAt=nil
return
end
if m.controller~=nil and OF.util.has_flag(m.controller.buttonPressed or 0,A_BUTTON or 0x8000)then
forge.fly_tap(m,forge.flyClock)
end
end,{group="FREE",seat=OF.LOCAL_MARIO,lend="of_forge.lua"})
forge.LOGGED_DEEDS={
place=function(key)
local entry=OF.util.asks(OF.spawner,"find")and OF.spawner.find(key)or nil
return OF.lang.fill("Forge: placed @",OF.util.plain(tostring(entry~=nil and entry.name or key)))
end,
delete_held=function()return OF.lang.t("Forge: deleted what was in hand")end,
delete_selection=function()return OF.lang.t("Forge: deleted the marked box")end,
clear=function()return OF.lang.t("Forge: cleared everything they built")end,
undo=function()return OF.lang.t("Forge: undid a step")end,
redo=function()return OF.lang.t("Forge: put a step back")end,
paste=function()return OF.lang.t("Forge: pasted a copy")end,
clear_run=function(kind,whose,where,rO)
if rO~=nil and rO~=0 then return nil end
local k=forge.CLEAR_KIND_BY[kind]
return OF.lang.fill("Forge: cleared @",OF.util.plain(tostring(k~=nil and k.name or kind)))
end,
clear_undo=function(rP)
if rP~=nil and rP~=0 then return nil end
return OF.lang.t("Forge: undid a clear")
end,
}
function forge.wrap_logged_deeds()
for name,say in pairs(forge.LOGGED_DEEDS)do
local wn=forge[name]
if type(wn)=="function"then
forge[name]=function(...)
local hQ=table.pack(wn(...))
if hQ[1]and OF.util.asks(OF.actionlog,"door")then
local ok,line=pcall(say,...)
if ok and type(line)=="string"then OF.actionlog.door(line)end
end
return table.unpack(hQ,1,hQ.n)
end
end
end
end
forge.wrap_logged_deeds()
