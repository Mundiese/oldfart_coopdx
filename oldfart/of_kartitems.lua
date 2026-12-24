OF=OF or{}
OF.kartitems=OF.kartitems or{}
local G=OF.kartitems
function G.hsv(r,g,b)
local mx,mn=math.max(r,g,b),math.min(r,g,b)
local d=mx-mn
local h=0
if d>0 then
if mx==r then h=((g-b)/d)%6 elseif mx==g then h=(b-r)/d+2 else h=(r-g)/d+4 end
h=h/6
end
return h,mx>0 and d/mx or 0,mx
end
function G.from_hsv(a_,sa,bh)
local c=bh*sa
local x=c*(1-math.abs((a_*6)%2-1))
local m=bh-c
local k=math.floor(a_*6)%6
local r,g,b
if k==0 then r,g,b=c,x,0 elseif k==1 then r,g,b=x,c,0
elseif k==2 then r,g,b=0,c,x elseif k==3 then r,g,b=0,x,c
elseif k==4 then r,g,b=x,0,c else r,g,b=c,0,x end
return(r+m)*255,(g+m)*255,(b+m)*255
end
G.LOOKS={red={from="mushroom_1up_seg3_texture_03029628",hue=0.0,white=true},gold={from="mushroom_1up_seg3_texture_03029628",hue=0.125},purple={from="mushroom_1up_seg3_texture_03029628",hue=0.79,white=true},redshell={from="koopa_shell_seg8_texture_08027CA0",hue=0.0,sat=1.1},flame={from="flame_seg3_texture_03017320",ramp=true,alphaK=1.6},}G.made=G.made or{}G.RAMP={{0.0,150,20,10},{0.35,230,70,15},{0.6,255,150,30},{0.85,255,225,90},{1.0,255,255,230}}
function G.ramp(v)
local aX=G.RAMP
for i=2,#aX do
if v<=aX[i][1]then
local a,b=aX[i-1],aX[i]
local u=(v-a[1])/math.max(1e-6,b[1]-a[1])return a[2]+(b[2]-a[2])*u,a[3]+(b[3]-a[3])*u,a[4]+(b[4]-a[4])*u
end
end
return aX[#aX][2],aX[#aX][3],aX[#aX][4]end
function G.texel(L,r,g,b)if L.ramp then return G.ramp(math.max(r,g,b)/255)end
local hu,sa,va=G.hsv(r/255,g/255,b/255)if L.white and sa>0.08 and va>0.45 and(hu>0.06 and hu<=0.17 or hu>0.17 and hu<0.55 and sa<0.42)then
local v=math.min(255,va*255*1.08)return v,v,v
end
if L.hue==nil or not(hu>0.17 and hu<0.55 and sa>0.08)then return r,g,b end
return G.from_hsv(L.hue,math.min(1,sa*(L.sat or 1.15)),va)end
function G.recipe_hash(a5,L)
local s=table.concat({a5,tostring(L.from),tostring(L.hue),tostring(L.white),tostring(L.sat),tostring(L.mirror),tostring(L.ramp),tostring(L.alphaK)},"|")
local h=5381
for i=1,#s do h=(h*33+s:byte(i))%4294967296 end
return h
end
function G.texture_name(ax,L)return string.format("of_ki_%s_%08x.tex",ax,G.recipe_hash(ax,L or G.LOOKS[ax]or{}))end
function G.blob(file,w,h,bytes)return string.pack("<Bs1i4i4i4i4i4",21,file,0,3,w,h,w*h*4)..bytes
end
function G.forget_file(bq,file)
OF.util.optional("mod_fs_delete_file",nil,bq,file)G.deleted=(G.deleted or 0)+1
end
function G.texture(ad)
local had=G.made[ad]if had~=nil then return had or nil end
G.made[ad]=false
local L=G.LOOKS[ad]
local aj=L~=nil and OF.util.optional("get_texture_info",nil,L.from)or nil
local px=aj~=nil and OF.util.optional("texture_to_lua_table",nil,aj.texture)or nil
if type(px)~="table"or#px==0 then return nil end
local w,h=math.floor(aj.width or 0),math.floor(aj.height or 0)if w*h~=#px then return nil end
local W=L.mirror and w*2 or w
local bytes={}for y=0,h-1 do
for x=0,W-1 do
local sx=x<w and x or(2*w-1-x)
local p=px[y*w+sx+1]
local r,g,b=G.texel(L,p.r or 0,p.g or 0,p.b or 0)
local a=math.min(255,(p.a or 255)*(L.alphaK or 1))bytes[#bytes+1]=string.char(math.floor(r+0.5),math.floor(g+0.5),math.floor(b+0.5),math.floor(a+0.5))end
end
local file=G.texture_name(ad,L)
local fs=OF.fsb.fs(true)if fs==nil then return nil end
local f=OF.util.optional("mod_fs_get_file",nil,fs,file)or OF.util.optional("mod_fs_create_file",nil,fs,file,false)if f==nil then return nil end
if(f.size or 0)>0 then OF.util.optional("mod_fs_file_erase",nil,f,f.size)end
OF.util.optional("mod_fs_file_write_bytes",nil,f,G.blob(file,W,h,table.concat(bytes)))
local bi=string.format(MOD_FS_URI_FORMAT or"modfs:/%s/%s",fs.modPath or"",file)
local tex=OF.util.optional("get_texture_info",nil,bi)G.forget_file(fs,file)if tex==nil or tex.texture==nil then return nil end
G.made[ad]=tex
return tex
end
G.boxes=G.boxes or{}G.boxOfInfo=G.boxOfInfo or setmetatable({},{__mode="k"})
function G.visible_box(N)if N==nil then return{0,0,1,1}end
local mine=G.boxOfInfo[N]if mine~=nil then return mine end
local key=OF.util.optional("get_texture_name",nil,N.texture)or tostring(N.texture or N)
local had=G.boxes[key]if had~=nil then
G.boxOfInfo[N]=had
return had
end
local box={0,0,1,1}
local a6=N.texture~=nil and OF.util.optional("texture_to_lua_table",nil,N.texture)or nil
local w,h=math.floor(N.width or 0),math.floor(N.height or 0)if type(a6)=="table"and w>0 and h>0 and#a6==w*h then
local x0,y0,x1,y1=w,h,-1,-1
for y=0,h-1 do
for x=0,w-1 do
local p=a6[y*w+x+1]if(p.a or 255)>24 and((p.r or 0)+(p.g or 0)+(p.b or 0))>30 then
if x<x0 then x0=x end
if x>x1 then x1=x end
if y<y0 then y0=y end
if y>y1 then y1=y end
end
end
end
if x1>=x0 and y1>=y0 then box={x0/w,y0/h,(x1+1)/w,(y1+1)/h}end
end
G.boxes[key]=box
G.boxOfInfo[N]=box
return box
end
function G.fit(box,cx,cy,ay,aM,aspect)
local a=(aspect~=nil and aspect>0)and aspect or 1
local bw,br=math.max(0.05,box[3]-box[1])*a,math.max(0.05,box[4]-box[2])
local k=ay/math.max(bw,br)
local w,h=k*a,k
local a7,my=(box[1]+box[3])*0.5,(box[2]+box[4])*0.5
if aM then a7,my=1-a7,1-my end
return cx+ay*0.5-a7*w,cy+ay*0.5-my*h,w,h
end
G.PAINTS={redshell={tex={koopa_shell_seg8_texture_08027CA0="redshell"}},purple1up={tex={mushroom_1up_seg3_texture_03029628="purple"}},bluespiny={lights={spiny_seg5_dl_05016738={[8]={0xF6F6F6,0x5A5A5A},[6]={0x2F6BFF,0x0A1E50},}}},}G.PAINTS.itemhud={hud=true}G.PAINTS.redshellhud={tex=G.PAINTS.redshell.tex,hud=true}G.PAINTS.bluespinyhud={lights=G.PAINTS.bluespiny.lights,hud=true}G.OP_DL,G.OP_SETTIMG,G.OP_MOVEMEM,G.OP_ENDDL=G_DL or 0xDE,G_SETTIMG or 0xFD,0xDC,G_ENDDL or 0xDF
G.OP_VTX=G_VTX or 0x01
G.paintCopies=G.paintCopies or{}G.painted=G.painted or{}G.paintN=G.paintN or 0
G.paintNodes=G.paintNodes or{}G.stash=G.stash or{}G.DL_NODES={[0x015]=true,[0x016]=true,[0x017]=true,[0x019]=true,[0x01A]=true,[0x01B]=true,[0x01C]=true,[0x01D]=true,[0x030]=true}
function G.now()return OF.util.optional("get_global_timer",0)or 0 end
function G.commands(bs,most)
local out,cmd={},bs
for _=1,most or 400 do
if cmd==nil then break end
out[#out+1]=cmd
if gfx_get_op(cmd)==G.OP_ENDDL then break end
cmd=gfx_get_next_command(cmd)end
return out
end
function G.vertex_load(cmd)
local a0=OF.util.optional("gfx_get_vertex_buffer",nil,cmd)
local n=OF.util.optional("gfx_get_vertex_count",0,cmd)or 0
local w0=math.tointeger(cmd.w0)if a0==nil or n<=0 or w0==nil then return nil end
local v0=((w0>>1)&0x7F)-n
if v0<0 then return nil end
return{a0,n,v0}end
G.paintByPtr=G.paintByPtr or{}G.PAINT_MOST=8192
function G.paint_list(dl,ak,aC)if dl==nil or aC>6 or gfx_get_op==nil or gfx_create==nil or gfx_copy==nil then return nil end
local aD=dl._pointer
local R=G.paintByPtr[ak]if R==nil then
R={}G.paintByPtr[ak]=R
end
if aD~=nil then
local aN=R[aD]if aN~=nil then return aN or nil end
end
local copy=G.paint_list_named(dl,ak,aC)if aD~=nil then R[aD]=copy or false end
return copy
end
function G.paint_list_named(a8,al,aY)
local name=OF.util.optional("gfx_get_name",nil,a8)or tostring(a8)
local key=al..":"..name
local had=G.paintCopies[key]if had~=nil then return had or nil end
G.paintCopies[key]=false
local bg=G.PAINTS[al]if bg==nil then return nil end
local am=G.commands(a8,G.PAINT_MOST)if#am==0 or gfx_get_op(am[#am])~=G.OP_ENDDL then return nil end
local U=bg.lights~=nil and bg.lights[name]or nil
local plan,changed,loads={},false,0
for i,cmd in ipairs(am)do
local op=gfx_get_op(cmd)
local step={src=cmd}if op==G.OP_DL then
local child=OF.util.optional("gfx_get_display_list",nil,cmd)
local copy=child~=nil and G.paint_list(child,al,aY+1)or nil
if copy~=nil then step.dl,changed=copy,true end
elseif op==G.OP_SETTIMG and bg.tex~=nil then
local tex=OF.util.optional("gfx_get_texture",nil,cmd)
local aE=tex~=nil and OF.util.optional("get_texture_name",nil,tex)or nil
local aO=aE~=nil and bg.tex[aE]or nil
local made=aO~=nil and G.texture(aO)or nil
if made~=nil then step.tex,changed=made,true end
elseif op==G.OP_MOVEMEM and U~=nil then
loads=loads+1
if U[loads]~=nil then step.light,changed=U[loads],true end
elseif op==G.OP_VTX and bg.hud then
step.vtx=G.vertex_load(cmd)if step.vtx~=nil then changed=true end
end
plan[i]=step
end
if not changed then return nil end
local n=#plan
for _,s in ipairs(plan)do if s.light~=nil then n=n+2 end end
G.paintN=G.paintN+1
local ok,g=pcall(gfx_create,"of_ki_paint_"..G.paintN,n)if not ok or g==nil then return nil end
local at=0
local good=true
for _,s in ipairs(plan)do
local ao=gfx_get_command(g,at)at=at+1
if s.dl~=nil then
good=good and pcall(gfx_set_command,ao,"gsSPDisplayList(%g)",s.dl)elseif s.tex~=nil then
good=good and pcall(gfx_set_command,ao,"gsDPSetTextureImage(%i, %i, %i, %t)",0,3,1,s.tex.texture)elseif s.vtx~=nil then
good=good and pcall(gfx_set_command,ao,"gsSPVertexNonGlobal(%v, %i, %i)",s.vtx[1],s.vtx[2],s.vtx[3])else
gfx_copy(ao,s.src,1)end
if s.light~=nil then
local d1,d2=gfx_get_command(g,at),gfx_get_command(g,at+1)at=at+2
good=good and pcall(gfx_set_command,d1,"gsSPLightColor(%i, %i)",LIGHT_1 or 1,(s.light[1]<<8)|0xFF)good=good and pcall(gfx_set_command,d2,"gsSPLightColor(%i, %i)",LIGHT_2 or 2,(s.light[2]<<8)|0xFF)end
end
if not good then
if gfx_delete~=nil then pcall(gfx_delete,g)end
return nil
end
G.paintCopies[key]=g
return g
end
function G.nodes_of(root)
local had=G.paintNodes[root]if had~=nil then return had end
local out={}
local function walk(az,aF)if az==nil or aF>24 then return end
local first,child,guard=az,az,0
while child~=nil and guard<64 do
if G.DL_NODES[child.type or-1]then out[#out+1]=child end
walk(child.children,aF+1)child=child.next
guard=guard+1
if child==first then break end
end
end
walk(root,0)G.paintNodes[root]=out
return out
end
function G.paint(o,aG,aP)if o==nil or G.PAINTS[aG]==nil then return false end
local key=o._pointer or o
local aa=G.painted[key]if aa==nil then
aa={}G.painted[key]=aa
end
aa.paint,aa.at,aa.sticky,aa.o=aG,G.now(),aP==true,o
aa.bhv=G.bhv_of(o)
local root=o.header~=nil and o.header.gfx~=nil and o.header.gfx.sharedChild or nil
if root==nil then return false end
for _,aQ in ipairs(G.nodes_of(root))do
if aQ.hookProcess~=1 then aQ.hookProcess=1 end
end
return true
end
function G.bhv_of(o)if o==nil or o.behavior==nil or get_id_from_behavior==nil then return nil end
local ok,id=pcall(get_id_from_behavior,o.behavior)return ok and id or nil
end
function G.purple_here()
local g=OF.gamemodes
if g~=nil and g.current~=nil and g.state~=nil then
local a1=g.current()if a1~=nil and g.state()~=g.OFF then return a1.key=="greendemon"end
end
local mods=OF.modifiers
return mods~=nil and mods.is_on~=nil and mods.is_on("demon")==true
end
function G.geo_before(ae)if ae==nil or next(G.painted)==nil or geo_get_current_object==nil then return end
local ag=geo_get_current_object()if ag==nil then return end
local ah=G.painted[ag._pointer or ag]if ah==nil or G.stash[ae]~=nil then return end
if ag.activeFlags==0 or(not ah.sticky and G.now()-(ah.at or 0)>2)or(ah.bhv~=nil and G.bhv_of(ag)~=ah.bhv)then
G.painted[ag._pointer or ag]=nil
return
end
if ah.paint=="purple1up"and not G.purple_here()then return end
if not G.DL_NODES[ae.type or-1]then return end
local ap=cast_graph_node~=nil and cast_graph_node(ae)or nil
local a9=ap~=nil and ap.displayList or nil
local copy=a9~=nil and G.paint_list(a9,ah.paint,0)or nil
if copy==nil then return end
G.stash[ae]={ap,a9}ap.displayList=copy
end
function G.geo_after(aA)
local s=aA~=nil and G.stash[aA]or nil
if s==nil then return end
s[1].displayList=s[2]G.stash[aA]=nil
end
if type(hook_event)=="function"and HOOK_BEFORE_GEO_PROCESS~=nil and HOOK_ON_GEO_PROCESS~=nil then
hook_event(HOOK_BEFORE_GEO_PROCESS,function(ba)G.geo_before(ba)end,{group="FREE",lend="of_kartitems.lua",busyOf={G,"painted"}})hook_event(HOOK_ON_GEO_PROCESS,function(bb)G.geo_after(bb)end,{group="FREE",lend="of_kartitems.lua",busyOf={G,"stash"}})end
function G.forget_level()G.paintByPtr,G.paintNodes,G.painted,G.stash={},{},{},{}end
if type(hook_event)=="function"and HOOK_ON_LEVEL_INIT~=nil then
hook_event(HOOK_ON_LEVEL_INIT,function()G.forget_level()end,{group="FREE",lend="of_kartitems.lua"})end
G.COIN={out=14,up=36,gravity=3,lift=60,anyone=12,victim=45,life=300,blink=60,most=48,reach=130,rest=30,}G.PACKET_COINS="ofKiCoins"G.drops=G.drops or{}G.dropSerial=G.dropSerial or 0
function G.lcg(s)return(s*1103515245+12345)%2147483648 end
function G.coin_landing(x,y,z,yaw)
local C=G.COIN
local bt=y+C.lift
local ai=function(bu,py,pz)
local h=OF.util.optional("find_floor_height",nil,bu,py+400,pz)if h==nil or h<-10000 then return nil end
return h
end
local h=ai(x,y,z)or y
local t=(C.up+math.sqrt(C.up*C.up+2*C.gravity*math.max(0,bt-h)))/C.gravity
local dx,dz=math.sin(yaw*math.pi/0x8000)*C.out,math.cos(yaw*math.pi/0x8000)*C.out
local lx,lz=x+dx*t,z+dz*t
local lh=ai(lx,h,lz)if lh==nil or math.abs(lh-h)>600 then
lx,lz,lh=x+dx*4,z+dz*4,h
t=10
end
return lx,lh,lz,math.max(6,math.floor(t)),dx,dz
end
function G.drop_coins(id,x,y,z,n,seed,aR)n=math.max(0,math.min(10,math.floor(tonumber(n)or 0)))if n==0 or G.drops[id]~=nil then return 0 end
local s=math.floor(tonumber(seed)or 0)%2147483648
s=G.lcg(s)
local base=s%0x10000
local made=0
for i=1,n do
s=G.lcg(s)
local yaw=(base+(i-1)*math.floor(0x10000/n)+(s%0x1000)-0x800)%0x10000
local bx,ly,bz,bj,dx,dz=G.coin_landing(x,y,z,yaw)G.dropSerial=G.dropSerial+1
G.drops[id..":"..i]={x=x,y=y+G.COIN.lift,z=z,lx=bx,ly=ly,lz=bz,dx=dx,dz=dz,air=bj,age=0,victim=aR,serial=G.dropSerial}made=made+1
end
G.drops[id]=true
local list={}for k,c in pairs(G.drops)do if type(c)=="table"then list[#list+1]={k=k,s=c.serial}end end
if#list>G.COIN.most then
table.sort(list,function(a,b)return a.s<b.s end)for j=1,#list-G.COIN.most do G.drop_gone(list[j].k)end
end
return made
end
function G.drop_token(k)return"kiCoin"..k end
function G.drop_gone(k)if OF.gamemodes~=nil then OF.gamemodes.hide_token(G.drop_token(k))end
G.drops[k]=nil
end
function G.drops_clear()for k,c in pairs(G.drops)do
if type(c)=="table"and OF.gamemodes~=nil then OF.gamemodes.hide_token(G.drop_token(k))end
end
G.drops={}end
function G.drops_count()
local n=0
for _,c in pairs(G.drops)do if type(c)=="table"then n=n+1 end end
return n
end
function G.coin_packet(id,x,y,z,n,seed,aS)return{ofp=G.PACKET_COINS,id=id,x=math.floor(x),y=math.floor(y),z=math.floor(z),n=n,s=seed,v=aS}end
function G.hear_coins(data)if type(data)~="table"or data.ofp~=G.PACKET_COINS or type(data.id)~="string"then return false end
local x,y,z=tonumber(data.x),tonumber(data.y),tonumber(data.z)if x==nil or y==nil or z==nil or not OF.finite(x)or not OF.finite(y)or not OF.finite(z)then return false end
return G.drop_coins(data.id,x,y,z,data.n,data.s,tonumber(data.v))>0
end
function G.drops_frame(aT,take)
local C,taken=G.COIN,0
for k,c in pairs(G.drops)do
if type(c)=="table"then
c.age=c.age+1
local x,y,z
if c.age<c.air then
x,z=c.x+c.dx*c.age,c.z+c.dz*c.age
y=c.y+C.up*c.age-0.5*C.gravity*c.age*c.age
y=math.max(y,c.ly+C.rest)else
x,y,z=c.lx,c.ly+C.rest,c.lz
end
local aB=c.age>C.life
if not aB and c.age>=C.anyone then
for _,r in ipairs(aT or{})do
local m=gMarioStates[r.localIndex]
local wait=(r.global~=nil and r.global==c.victim)and C.victim or C.anyone
if m~=nil and m.pos~=nil and c.age>=wait then
local a2,bk,a3=m.pos.x-x,m.pos.y-y,m.pos.z-z
if a2*a2+a3*a3<=C.reach*C.reach and math.abs(bk)<=C.reach*1.5 then
aB=true
taken=taken+1
if r.localIndex==0 and take~=nil then take(k,x,y,z)end
break
end
end
end
end
if aB then
G.drop_gone(k)elseif c.age>C.life-C.blink and(c.age//3)%2==1 then
OF.gamemodes.hide_token(G.drop_token(k))else
OF.gamemodes.show_token(G.drop_token(k),E_MODEL_YELLOW_COIN,{x=x,y=y,z=z},nil,nil,true)end
end
end
return taken
end
function G.slot_free(a4)if(a4.item or"")==""then return 1 end
if(a4.item2 or"")==""then return 2 end
return nil
end
function G.slot_fill(aH,bd,key,count)if bd==2 then aH.item2,aH.count2=key,count or 1
else aH.item,aH.count=key,count or 1 end
end
function G.slot_spend(T)T.item,T.count="",0
if(T.item2 or"")~=""then
T.item,T.count=T.item2,T.count2 or 1
T.item2,T.count2="",0
return true
end
return false
end
function G.slot_swap(P)if(P.item or"")==""or(P.item2 or"")==""then return false end
P.item,P.item2=P.item2,P.item
P.count,P.count2=P.count2 or 1,P.count or 1
return true
end
G.ROOM_LOCKS={spiny={start=900,cool=0,one=true},lightning={start=900,cool=900,one=true},pow={start=600,cool=600,one=true},bullet={start=450,cool=0,one=true},}
function G.locked(key,aL,aw,aU,frame)
local L=G.ROOM_LOCKS[key]if L==nil then return false end
if(aL or 0)<L.start then return true end
if L.one and aU then return true end
if aw~=nil and L.cool>0 and(frame or 0)-aw<L.cool then return true end
return false
end
G.MASS={}
function G.mass_of(aq)if next(G.MASS)==nil then
if CT_MARIO~=nil then G.MASS[CT_MARIO]=1.2 end
if CT_LUIGI~=nil then G.MASS[CT_LUIGI]=1.0 end
if CT_TOAD~=nil then G.MASS[CT_TOAD]=0.7 end
if CT_WALUIGI~=nil then G.MASS[CT_WALUIGI]=1.0 end
if CT_WARIO~=nil then G.MASS[CT_WARIO]=1.8 end
end
local np=gNetworkPlayers~=nil and gNetworkPlayers[aq]or nil
local ct=np~=nil and np.modelIndex or nil
return G.MASS[ct or-1]or 1.0
end
G.KO_MOST_CHECKPOINTS=5
G.KO_SETTLE=30
G.KO_DIGITS="0123456789abcdefghijklmnopqrstuv"G.KO_SEATS=16
G.KO_WIDTH=4+2*G.KO_SEATS
function G.ko_final(n)if n<2 then return n end
return math.max(2,math.floor(n/4+0.5))end
function G.ko_checkpoints(n)
local aV=n-G.ko_final(n)if aV<=0 then return 0 end
local step=math.max(1,math.floor(n/6+0.5))return math.min(G.KO_MOST_CHECKPOINTS,math.ceil(aV/step))end
function G.ko_cut(aI,aJ,left)if left<=0 or aI<=aJ then return 0 end
return math.ceil((aI-aJ)/left)end
function G.ko_plan(n)
local aZ,count=G.ko_final(n),G.ko_checkpoints(n)
local fields,ab={n},n
for k=1,count do
ab=ab-G.ko_cut(ab,aZ,count-k+1)fields[#fields+1]=ab
end
return fields
end
function G.ko_marks(from,finish,count)
local O,bf={},finish-from
for k=1,count do
local at=from+math.floor(k*bf/(count+1)+0.5)if at>from and at<finish and(#O==0 or at>O[#O])then O[#O+1]=at end
end
return O
end
function G.ko_laps(asked,gates,count)if count<=0 or gates<=0 then return asked end
local aW=count+1
return math.max(asked,math.ceil(aW/2),math.ceil(2*aW/gates))end
local function J(n)n=math.max(0,math.min(31,math.floor(n or 0)))return G.KO_DIGITS:sub(n+1,n+1)end
function G.ko_encode(st)
local parts={J(st.at),J(st.count),J(st.field),J(st.next)}for g=0,G.KO_SEATS-1 do
local o=st.out[g]parts[#parts+1]=o~=nil and(J(o.cp)..J(o.place))or"--"end
return table.concat(parts)end
function G.ko_decode(text)if type(text)~="string"or#text~=G.KO_WIDTH then return nil end
local D=G.KO_DIGITS
local function n(i)
local at=D:find(text:sub(i,i),1,true)return at~=nil and at-1 or 0
end
local bl={at=n(1),count=n(2),field=n(3),next=n(4),out={}}for g=0,G.KO_SEATS-1 do
local i=5+2*g
if text:sub(i,i)~="-"then bl.out[g]={cp=n(i),place=n(i+1)}end
end
return bl
end
function G.ko_crossing(bA,at,before)
local aK=function(v)return math.max(0,math.min(999999,math.floor(v or 0)))end
return J(bA)..string.format("%06.0f%06.0f",aK(at),aK(before))end
function G.ko_read_crossing(text)if type(text)~="string"or#text~=13 then return nil end
local bn=G.KO_DIGITS:find(text:sub(1,1),1,true)
local at,before=tonumber(text:sub(2,7)),tonumber(text:sub(8,13))if bn==nil or at==nil or before==nil then return nil end
return{cp=bn-1,at=at,before=before}end
function G.ko_judge(av,cp,cut)
local need=#av-cut
local X=0
for _,r in ipairs(av)do
if r.home or(r.cross~=nil and r.cross.cp>=cp)then X=X+1 end
end
if need<1 or X<need then return nil end
local list={}for _,r in ipairs(av)do list[#list+1]=r end
local function key(r)if r.home then return 0,r.time or 0,0 end
if r.cross~=nil and r.cross.cp>cp then return 1,-r.cross.cp,r.cross.at,r.cross.before end
if r.cross~=nil and r.cross.cp==cp then return 2,0,r.cross.at,r.cross.before end
return 3,-(r.progress or 0),0,0
end
table.sort(list,function(a,b)
local ka,xa,ta,bo=key(a)
local kb,xb,tb,bp=key(b)if ka~=kb then return ka<kb end
if xa~=xb then return xa<xb end
if(ta or 0)~=(tb or 0)then return(ta or 0)<(tb or 0)end
if(bo or 0)~=(bp or 0)then return(bo or 0)<(bp or 0)end
return a.g<b.g
end)
local keep,out={},{}for i,r in ipairs(list)do
if i<=need then keep[#keep+1]=r else out[#out+1]=r end
end
return keep,out
end
function G.ready()return G.mass_of~=nil and G.drop_coins~=nil and G.paint~=nil
end
