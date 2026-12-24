OF=OF or{}
OF.hordemaps=OF.hordemaps or{}
local G=OF.hordemaps
G.CELL=160
G.MAX_CELLS=2000
G.MAX_AUTHORED=4000
G.REACH=7000
G.SCAN_BUDGET=40
G.STEP_UP=90
G.STEP_DOWN=160
G.FLOOR_NONE=-10000
G.STOREY=300
G.WINDOWS_MIN,G.WINDOWS_MAX=4,8
G.WINDOW_NEAR,G.WINDOW_FAR=7,26
G.WINDOW_APART=900
G.BOARDS=6
G.WIN_KEY="ofHzWin"G.TEMPORARY={}G.MAPS=G.MAPS or{}
function G.register(key,aN)if type(key)~="string"or type(aN)~="table"then return false end
G.MAPS[key]=aN
aN.key=key
if G.list_in_mode~=nil then G.list_in_mode()end
return true
end
function G.authored_here()
local modes=OF.gamemodes
local np=(modes~=nil and type(modes.anchor_np)=="function")and modes.anchor_np()or gNetworkPlayers[0]if np==nil then return nil end
local chosen=G.CHOSEN~=nil and G.MAPS[G.CHOSEN]or nil
if chosen~=nil and chosen.level==np.currLevelNum and(chosen.area==nil or chosen.area==np.currAreaIndex)then
return chosen,G.CHOSEN
end
local keys={}for key in pairs(G.MAPS)do keys[#keys+1]=key end
table.sort(keys)for _,key in ipairs(keys)do
local aK=G.MAPS[key]if aK.level==np.currLevelNum and(aK.area==nil or aK.area==np.currAreaIndex)then
return aK,key
end
end
return nil
end
local J={cells={},at={},queue={},head=1,done=false,windows=nil,fields={},ox=0,oz=0,authored=nil}G.grid=J
local function U(bb,bd)return tostring(bb)..":"..tostring(bd)end
G.CHOSEN=nil
function G.use(key)if key~=nil and G.MAPS[key]==nil then return false end
if G.CHOSEN==key and(key==nil or J.authored==G.MAPS[key])then return true end
G.CHOSEN=key
if OF.util.is_host()and key~=nil then G.scan_from({})end
return true
end
local function aa(x,y,z)
local f=OF.util.optional("find_floor_height",nil,x,y,z)if type(f)~="number"or f<=G.FLOOR_NONE then return nil end
return f
end
function G.clear_between(x1,y1,z1,x2,y2,z2)for _,aY in ipairs({40,110})do
local aD=OF.util.optional("collision_find_surface_on_ray",nil,x1,y1+aY,z1,x2-x1,(y2-y1),z2-z1)if aD~=nil and aD.surface~=nil and aD.hitPos~=nil then
local hx,hz=aD.hitPos.x-x1,aD.hitPos.z-z1
local fx,fz=x2-x1,z2-z1
if hx*hx+hz*hz<(fx*fx+fz*fz)-4 then return false end
end
end
return true
end
local function P(bf,bg,y,aT)
local list=J.at[U(bf,bg)]if list==nil then return nil end
local best,aw=nil,nil
for _,index in ipairs(list)do
local d=math.abs(J.cells[index].y-y)if d<=(aT or G.STOREY)and(aw==nil or d<aw)then
best,aw=index,d
end
end
return best
end
local function ab(a5,a6,x,y,z,aU)if#J.cells>=(J.authored~=nil and G.MAX_AUTHORED or G.MAX_CELLS)then return nil end
local index=#J.cells+1
J.cells[index]={x=x,y=y,z=z,cx=a5,cz=a6,links={},d=aU}J.serial=(J.serial or 0)+1
local key=U(a5,a6)J.at[key]=J.at[key]or{}table.insert(J.at[key],index)table.insert(J.queue,index)return index
end
local function link(a,b)for _,other in ipairs(J.cells[a].links)do
if other==b then return end
end
table.insert(J.cells[a].links,b)table.insert(J.cells[b].links,a)J.serial=(J.serial or 0)+1
end
function G.forget()J.cells,J.at,J.queue,J.head,J.done={},{},{},1,false
J.windows,J.fields,J.authored=nil,{},nil
J.serial=(J.serial or 0)+1
J.windowsPublished=nil
return true
end
function G.scan_from(points)G.forget()
local ai=G.authored_here()if ai~=nil and type(ai.nodes)=="table"then
J.authored=ai
if type(ai.prepare)=="function"then pcall(ai.prepare)end
local aH={}for _,n in ipairs(ai.nodes)do
local bh=math.floor(n.x/G.CELL+0.5)
local bi=math.floor(n.z/G.CELL+0.5)
local index=ab(bh,bi,n.x,n.y,n.z,0)if index~=nil then aH[n.id]=index end
end
for _,l in ipairs(ai.links or{})do
local a,b=aH[l[1]],aH[l[2]]if a~=nil and b~=nil then
link(a,b)if l[3]~=nil then
J.cells[a].doors=J.cells[a].doors or{}J.cells[b].doors=J.cells[b].doors or{}J.cells[a].doors[b],J.cells[b].doors[a]=l[3],l[3]J.serial=(J.serial or 0)+1
end
end
end
J.queue,J.done={},true
return true
end
local C=G.CELL
for _,p in ipairs(points or{})do
local cx,cz=math.floor(p.x/C+0.5),math.floor(p.z/C+0.5)
local x,z=cx*C,cz*C
local y=aa(x,p.y+100,z)or p.y
if P(cx,cz,y,60)==nil then ab(cx,cz,x,y,z,0)end
end
if points~=nil and points[1]~=nil then J.ox,J.oz=points[1].x,points[1].z end
return#J.cells>0
end
local ax={{1,0},{-1,0},{0,1},{0,-1}}G.keep=nil
function G.keeps(x,y,z)
local keep=G.keep
if type(keep)~="function"then return true end
local ok,yes=pcall(keep,x,y,z)return not ok or yes~=false
end
function G.scan_step(budget)if J.done then return true end
local C=G.CELL
budget=budget or G.SCAN_BUDGET
while budget>0 and J.head<=#J.queue do
budget=budget-1
local index=J.queue[J.head]J.head=J.head+1
local c=J.cells[index]for _,n in ipairs(ax)do
local aZ,a_=c.cx+n[1],c.cz+n[2]
local x,z=aZ*C,a_*C
local dx,dz=x-J.ox,z-J.oz
if dx*dx+dz*dz<=G.REACH*G.REACH then
local y=aa(x,c.y+G.STEP_UP+20,z)if y~=nil and y-c.y<=G.STEP_UP and c.y-y<=G.STEP_DOWN
and G.keeps(x,y,z)then
local other=P(aZ,a_,y,60)if other==nil and G.clear_between(c.x,c.y,c.z,x,y,z)then
other=ab(aZ,a_,x,y,z,c.d+1)end
if other~=nil and other~=index then link(index,other)end
end
end
end
end
if J.head>#J.queue then J.done=true end
return J.done
end
function G.cell_count()return#J.cells
end
function G.cell_of(x,y,z)
local C=G.CELL
local a0,a1=math.floor(x/C+0.5),math.floor(z/C+0.5)
local found=P(a0,a1,y,140)if found~=nil then return found end
if J.authored~=nil then
local best,ay=nil,nil
for dx=-1,1 do
for dz=-1,1 do
local list=J.at[U(a0+dx,a1+dz)]for _,index in ipairs(list or{})do
local c=J.cells[index]if math.abs(c.y-y)<=140 then
local ex,ez=c.x-x,c.z-z
local d=ex*ex+ez*ez
if ay==nil or d<ay then best,ay=index,d end
end
end
end
end
if best~=nil then return best end
if J.farFor~=J.cells then J.far,J.farFor={},J.cells end
local key=U(a0,a1).."/"..tostring(math.floor(y/140))
local kept=J.far[key]if kept~=nil then return kept end
local best,az=nil,nil
for index,c in ipairs(J.cells)do
local dx,dy,dz=c.x-x,(c.y-y)*2,c.z-z
local d=dx*dx+dy*dy+dz*dz
if az==nil or d<az then best,az=index,d end
end
J.far[key]=best
return best
end
return nil
end
function G.cell(index)return J.cells[index]end
local function R(a2)
local aO=J.authored
if aO~=nil and type(aO.doorOpen)=="function"then
local ok,open=pcall(aO.doorOpen,a2)return ok and open==true
end
return true
end
local function aI(from,to)
local aL=J.cells[from].doors
local aP=aL~=nil and aL[to]or nil
if aP==nil then return true end
return R(aP)end
local function av(f,index)if f==nil or f.from~=index or f.serial~=J.serial or f.serial==nil then return false end
if f.asked~=nil then
for a3,open in pairs(f.asked)do
if R(a3)~=open then return false end
end
end
return true
end
G.FLOW_DEPTH=nil
function G.flow_to(key,index,now,aV)
local old=J.fields[key]if index~=nil and J.cells[index]~=nil and av(old,index)then
old.at=now or 0
return old.dist
end
local ad={}
local asked=nil
local most=aV or G.FLOW_DEPTH or math.huge
if index~=nil and J.cells[index]~=nil then
local ah,aA={index},1
ad[index]=0
local cells=J.cells
while aA<=#ah do
local at=ah[aA]aA=aA+1
if ad[at]>=most then break end
local d=ad[at]+1
local aQ=cells[at]
local aM=aQ.doors
local links=aQ.links
for i=1,#links do
local other=links[i]if ad[other]==nil then
local aJ=aM~=nil and aM[other]or nil
local open=true
if aJ~=nil then
open=R(aJ)asked=asked or{}asked[aJ]=open
end
if open then
ad[other]=d
ah[#ah+1]=other
end
end
end
end
end
J.fields[key]={at=now or 0,dist=ad,from=index,serial=J.serial,asked=asked}return ad
end
function G.field(key)return J.fields[key]end
function G.forget_field(key)if J.fields[key]==nil then return false end
J.fields[key]=nil
return true
end
function G.next_step(key,index)
local f=J.fields[key]if f==nil or index==nil or J.cells[index]==nil then return nil end
local here=f.dist[index]
local best,aB=nil,here
for _,other in ipairs(J.cells[index].links)do
local d=f.dist[other]if d~=nil and(aB==nil or d<aB)and aI(index,other)then
best,aB=other,d
end
end
return best
end
function G.window_count(players)
local n=G.WINDOWS_MIN+math.floor(math.max(0,(players or 1)-1)/2)return math.max(G.WINDOWS_MIN,math.min(G.WINDOWS_MAX,n))end
local function aj(dx,dz)return math.floor(math.atan(dx,dz)*0x8000/math.pi)%0x10000
end
G.yaw_from=aj
function G.authored_windows(aW)
local list={}for _,w in ipairs(type(aW)=="table"and aW.windows or{})do
local out=w.out or{}list[#list+1]={x=w.x,y=w.y,z=w.z,yaw=w.yaw or 0,ox=out.x or w.x,oy=out.y or w.y,oz=out.z or w.z,zone=w.zone,depth=w.depth,width=w.width,sill=w.sill,head=w.head}end
return list
end
function G.pick_windows(count)if J.authored~=nil and type(J.authored.windows)=="table"then
J.windows=G.authored_windows(J.authored)return J.windows
end
local candidates={}for index,c in ipairs(J.cells)do
if c.d>=G.WINDOW_NEAR and c.d<=G.WINDOW_FAR then
candidates[#candidates+1]=index
end
end
if#candidates==0 then
local ae=0
for _,c in ipairs(J.cells)do if c.d>ae then ae=c.d end end
for index,c in ipairs(J.cells)do
if c.d>=math.max(1,ae-2)then candidates[#candidates+1]=index end
end
end
local list={}while#list<(count or G.WINDOWS_MIN)and#candidates>0 do
local best,O,aE=nil,nil,nil
for at,index in ipairs(candidates)do
local c=J.cells[index]
local score
if#list==0 then
score=c.d*1000-index
else
score=nil
for _,w in ipairs(list)do
local dx,dz=c.x-w.x,c.z-w.z
local d=dx*dx+dz*dz
if score==nil or d<score then score=d end
end
end
if O==nil or score>O then best,O,aE=index,score,at end
end
table.remove(candidates,aE)
local c=J.cells[best]
local a7=#list==0 or O>=G.WINDOW_APART*G.WINDOW_APART
if a7 then
local T,N=nil,nil
for _,other in ipairs(c.links)do
local o=J.cells[other]if T==nil or o.d<J.cells[T].d then T=other end
if N==nil or o.d>J.cells[N].d then N=other end
end
local yaw=0
local ox,oy,oz=c.x,c.y,c.z
if T~=nil then
local i=J.cells[T]yaw=aj(i.x-c.x,i.z-c.z)ox,oz=c.x-(i.x-c.x)*1.5,c.z-(i.z-c.z)*1.5
oy=aa(ox,c.y+100,oz)or c.y
if not G.clear_between(c.x,c.y,c.z,ox,oy,oz)then
ox,oy,oz=c.x,c.y,c.z
end
end
if N~=nil and J.cells[N].d>c.d then
local o=J.cells[N]ox,oy,oz=o.x,o.y,o.z
end
list[#list+1]={x=c.x,y=c.y,z=c.z,yaw=yaw,ox=ox,oy=oy,oz=oz,cell=best}end
end
J.windows=list
return list
end
function G.windows()return J.windows
end
function G.window_live(index)
local aR=J.authored
if aR==nil or type(aR.window_live)~="function"then return true end
local ok,live=pcall(aR.window_live,index)return not ok or live~=false
end
G.ENTRY_KINDS={riser=true,vent=true,ceiling=true,wade=true,vault=true}
local function ag()if J.authored~=nil then return J.authored end
if OF.gamemodes.room_hand()then return nil end
return G.authored_here()end
function G.entries()
local aS=ag()if aS==nil or type(aS.entries)~="table"then return{}end
return aS.entries
end
function G.entry_live(index)
local aF=ag()if aF==nil or type(aF.entries)~="table"or aF.entries[index]==nil then return false end
if type(aF.entry_live)~="function"then return true end
local ok,live=pcall(aF.entry_live,index)return ok and live==true
end
G.WIN_MOST=250
G.WIN_BIAS=131072
local aC="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
local ak={}for i=1,#aC do ak[string.sub(aC,i,i)]=i-1 end
local function al(v,n)v=math.floor(v)
local out={}for i=n,1,-1 do
local d=v%64
out[i]=string.sub(aC,d+1,d+1)v=(v-d)/64
end
return table.concat(out)end
local function am(text,at,n)
local v=0
for i=at,at+n-1 do
local d=ak[string.sub(text,i,i)]if d==nil then return nil end
v=v*64+d
end
return v
end
local function X(v)
local c=math.floor(tonumber(v)or 0)+G.WIN_BIAS
return math.max(0,math.min(2*G.WIN_BIAS-1,c))end
function G.pack_windows(list,ao)if type(ao)=="string"and ao~=""then return"@"..ao end
local parts,size={},0
for _,w in ipairs(list or{})do
local row=al(X(w.x),3)..al(X(w.y),3)..al(X(w.z),3)..al(math.floor((w.yaw or 0)/256)%256,2)..al(X(w.ox or w.x),3)..al(X(w.oy or w.y),3)..al(X(w.oz or w.z),3)if size+#row>G.WIN_MOST then break end
parts[#parts+1]=row
size=size+#row
end
return table.concat(parts)end
function G.unpack_windows(text)
local list={}if type(text)~="string"or text==""then return list end
if string.sub(text,1,1)=="@"then
local aX=G.MAPS[string.sub(text,2)]return aX~=nil and G.authored_windows(aX)or list
end
local B=G.WIN_BIAS
for at=1,#text-19,20 do
local x,y,z=am(text,at,3),am(text,at+3,3),am(text,at+6,3)
local yaw=am(text,at+9,2)
local a8,a9,ba=am(text,at+11,3),am(text,at+14,3),am(text,at+17,3)if x==nil or y==nil or z==nil or yaw==nil or a8==nil or a9==nil or ba==nil then break end
list[#list+1]={x=x-B,y=y-B,z=z-B,yaw=(yaw%256)*256,ox=a8-B,oy=a9-B,oz=ba-B}end
return list
end
function G.publish_windows()if not OF.gamemodes.room_hand()or J.windows==nil then return false end
local text=G.pack_windows(J.windows,J.authored~=nil and J.authored.key or nil)if J.windowsPublished==text then return false end
J.windowsPublished=text
OF.util.publish(G.WIN_KEY,text)return true
end
function G.hand_save()
local out={windows=J.windows,authored=J.authored~=nil}if J.authored==nil then
out.cells,out.at,out.done,out.ox,out.oz=J.cells,J.at,J.done,J.ox,J.oz
end
return out
end
function G.hand_load(t)if t.authored or type(t.cells)~="table"then
local a4=OF.horde~=nil and type(OF.horde.feet)=="function"and OF.horde.feet()or{}G.scan_from(a4)else
G.forget()J.cells,J.at,J.ox,J.oz=t.cells,t.at or{},t.ox or 0,t.oz or 0
for _,c in ipairs(J.cells)do c.links=c.links or{}end
J.queue,J.head,J.done={},1,true
end
J.windows=type(t.windows)=="table"and t.windows or J.windows
J.windowsPublished=nil
return true
end
local ap,aq=nil,{}
function G.published_windows()
local text=gGlobalSyncTable[G.WIN_KEY]if text~=ap then
ap=text
aq=G.unpack_windows(text)end
return aq
end
function G.clear_published()if OF.util.is_host()and gGlobalSyncTable[G.WIN_KEY]~=nil then
OF.util.publish(G.WIN_KEY,nil)end
J.windowsPublished=nil
return true
end
function G.levels_in()
local out={}
local keys={}for key in pairs(G.MAPS)do keys[#keys+1]=key end
table.sort(keys)for _,key in ipairs(keys)do
local aG=G.MAPS[key]if aG.level~=nil and(aG.mode==nil or aG.mode=="horde")then
out[#out+1]={level=aG.level,area=aG.area or 1}end
end
for _,place in ipairs(G.TEMPORARY)do
if place.level~=nil then out[#out+1]={level=place.level,area=place.area}end
end
return out
end
function G.list_in_mode()
local mode=OF.horde~=nil and OF.horde.mode or nil
if mode==nil then return false end
mode.levelsIn=G.levels_in()return true
end
G.list_in_mode()
