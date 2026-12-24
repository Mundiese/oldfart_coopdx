OF=OF or{}
OF.retint=OF.retint or{}
local G=OF.retint
local function opt(name,fallback,...)return OF.util.optional(name,fallback,...)end
local function now()return opt("get_global_timer",0)or 0 end
function G.rows()if G.list~=nil then return G.list,G.byName,G.groups end
local list,U,groups={},{},{}
local text=OF.texlist~=nil and OF.texlist.ROWS or""for line in string.gmatch(text,"[^\n]+")do
local name,w,h,fmt,label,folder,flags,group=string.match(line,"^(%S+) (%d+) (%d+) (%S+) (%S+) (%S+) (%S+) (%S+)$")if name~=nil then
local r={i=#list+1,name=name,w=tonumber(w),h=tonumber(h),fmt=fmt,label=string.gsub(label,"_"," "),folder=folder,face=flags=="e",sky=flags=="s",group=group~="-"and group or nil}list[#list+1]=r
U[name]=r
if r.group~=nil then
local g=groups[r.group]if g==nil then
g={}groups[r.group]=g
end
g[#g+1]=r
end
end
end
G.list,G.byName,G.groups=list,U,groups
return list,U,groups
end
function G.members(r)if r==nil then return{}end
local _,_,groups=G.rows()if r.group~=nil and groups[r.group]~=nil then return groups[r.group]end
return{r}end
function G.leader(r)if r==nil or r.group==nil then return r end
local _,_,groups=G.rows()
local g=groups[r.group]return g~=nil and g[1]or r
end
function G.actor_of(r)return r~=nil and string.match(r.folder or"","^actors/([%w_]+)$")or nil
end
function G.hsv(r,g,b)
local mx,mn=math.max(r,g,b),math.min(r,g,b)
local d=mx-mn
local h=0
if d>0 then
if mx==r then h=((g-b)/d)%6 elseif mx==g then h=(b-r)/d+2 else h=(r-g)/d+4 end
h=h/6
end
return h%1,mx>0 and d/mx or 0,mx
end
function G.rgb(aw,sa,va)aw=aw%1
local c=va*sa
local x=c*(1-math.abs((aw*6)%2-1))
local m=va-c
local k=math.floor(aw*6)%6
local r,g,b
if k==0 then r,g,b=c,x,0 elseif k==1 then r,g,b=x,c,0
elseif k==2 then r,g,b=0,c,x elseif k==3 then r,g,b=0,x,c
elseif k==4 then r,g,b=x,0,c else r,g,b=c,0,x end
return(r+m)*255,(g+m)*255,(b+m)*255
end
local function byte(v)v=math.floor((v or 0)+0.5)if v<0 then return 0 end
if v>255 then return 255 end
return v
end
G.byte=byte
function G.hash(s)
local h=5381
for i=1,#s do h=(h*33+string.byte(s,i))%4294967296 end
return h
end
G.orig=G.orig or{}G.origCount=G.origCount or 0
G.ORIG_MOST=1400
function G.original(name)
local had=G.orig[name]if had~=nil then return had or nil end
if G.origCount>=G.ORIG_MOST then G.orig,G.origCount={},0 end
local aH=G.read(name)G.orig[name]=aH or false
if aH~=nil then G.origCount=G.origCount+1 end
return aH
end
function G.read(name)
local over=G.shown[name]~=nil
if over then opt("texture_override_reset",nil,name)end
local X=opt("get_texture_info",nil,name)if X==nil or X.texture==nil then
if over then G.apply(name,true)end
return nil
end
local _,aI=G.rows()
local src=(aI[name]==nil and G.ptrOf[name]~=nil)and G.ptrOf[name]or X.texture
local ba=opt("texture_to_lua_table",nil,src)if over then G.apply(name,true)end
local w,h=math.floor(X.width or 0),math.floor(X.height or 0)if type(ba)~="table"or w<=0 or h<=0 or#ba~=w*h then return nil end
return{w=w,h=h,px=G.pack_texels(ba)}end
local al=64
local aG={}
function G.pack_texels(bs)
local bb,aJ,aK=string.char,table.unpack,table.concat
local out,n,b={},#bs,aG
local i=1
while i<=n do
local aL=math.min(n,i+al-1)
local k=0
for j=i,aL do
local p=bs[j]b[k+1],b[k+2],b[k+3],b[k+4]=p.r or 0,p.g or 0,p.b or 0,p.a or 255
k=k+4
end
out[#out+1]=bb(aJ(b,1,k))i=aL+1
end
return aK(out)end
G.made=G.made or{}G.madeBytes=G.madeBytes or 0
G.madeCount=G.madeCount or 0
G.MAX_BYTES=40*1024*1024
G.full=false
G.uriOf=G.uriOf or{}
function G.blob(file,w,h,bytes)return string.pack("<Bs1i4i4i4i4i4",21,file,0,3,w,h,w*h*4)..bytes
end
function G.make(file,w,h,bytes,stands)
local had=G.made[file]if had~=nil then return had or nil end
if#bytes~=w*h*4 then return nil end
if G.madeBytes+#bytes>G.MAX_BYTES then
G.full=true
return nil
end
local fs=OF.fsb.fs(true)if fs==nil then return nil end
local f=opt("mod_fs_get_file",nil,fs,file)or opt("mod_fs_create_file",nil,fs,file,false)if f==nil then return nil end
if(f.size or 0)>0 then opt("mod_fs_file_erase",nil,f,f.size)end
opt("mod_fs_file_write_bytes",nil,f,G.blob(file,w,h,bytes))
local a7=string.format(MOD_FS_URI_FORMAT or"modfs:/%s/%s",fs.modPath or"",file)
local tex=opt("get_texture_info",nil,a7)opt("mod_fs_delete_file",nil,fs,file)if tex==nil or tex.texture==nil then
G.made[file]=false
return nil
end
G.made[file]=tex
G.madeBytes=G.madeBytes+#bytes
G.madeCount=G.madeCount+1
if stands~=nil then G.uriOf[a7]=stands end
return tex
end
G.ptrOf=G.ptrOf or{}
function G.name_of(tex)if tex==nil then return nil end
local name=opt("get_texture_name",nil,tex)if name==nil then return nil end
local stands=G.uriOf[name]if stands~=nil then return stands end
if G.ptrOf[name]==nil then G.ptrOf[name]=tex end
return name
end
G.COPY_MAX_BYTES=9*1024*1024
G.cp=G.cp or{made={},bytes=0,count=0,list={}}
function G.copy(name,a5)
local bt=G.cp
local had=bt.made[name]if had~=nil then return had or nil end
if a5==false then return nil end
local _,aM=G.rows()
local row=aM[name]
local w,h=row~=nil and row.w or 64,row~=nil and row.h or 64
if bt.bytes+w*h*4>G.COPY_MAX_BYTES then return nil,"full"end
return G.copy_of(name,G.read(name))end
function G.copy_of(name,o)
local cp=G.cp
local had=cp.made[name]if had~=nil then return had or nil end
local _,aN=G.rows()
local row=aN[name]
local id=row~=nil and tostring(row.i)or string.format("x%08x",G.hash(name))
local tex=o~=nil and G.make("of_vt_"..id..".tex",o.w,o.h,o.px,name)or nil
cp.made[name]=tex or false
if tex~=nil then
cp.bytes=cp.bytes+#o.px
cp.count=cp.count+1
cp.list[#cp.list+1]=name
end
return tex
end
G.vp=G.vp or{}G.halfRead=G.halfRead or{}
function G.painting_half(name)
local r=G.halfRead[name]if r==nil then
r=G.read(name)or false
G.halfRead[name]=r
end
return r or nil
end
function G.painting(key,top,bottom)
local had=G.vp[key]if had~=nil then return had or nil end
local a=G.painting_half(top)
local b=a~=nil and G.painting_half(bottom)or nil
G.halfRead[top],G.halfRead[bottom]=nil,nil
local tex=nil
if a~=nil and b~=nil and a.w==b.w then
tex=G.make("of_vp_"..key..".tex",a.w,a.h+b.h,a.px..b.px,nil)if tex~=nil then
G.copy_of(top,a)G.copy_of(bottom,b)end
end
G.vp[key]=tex or false
return tex
end
G.wantPaintings=G.wantPaintings or{}G.WARM_AFTER=90
function G.warm_paintings(tick)if tick<G.WARM_AFTER or G.warmed==#G.wantPaintings then return false end
for _,want in ipairs(G.wantPaintings)do
if G.vp[want[1]]==nil then
if G.halfRead[want[2]]==nil then
G.painting_half(want[2])else
G.painting(want[1],want[2],want[3])end
return true
end
end
G.warmed=#G.wantPaintings
return false
end
function G.copy_stats()
local paintings=0
for _,v in pairs(G.vp)do if v then paintings=paintings+1 end end
return{copies=G.cp.count,copyBytes=G.cp.bytes,paintings=paintings,made=G.madeCount,madeBytes=G.madeBytes}end
G.RANK={hazard=4,paintings=3,shuffle=2,editor=1}G.claims=G.claims or{}G.shown=G.shown or{}
function G.top(target)
local best,T,aa=nil,nil,-1
for owner,bd in pairs(G.claims[target]or{})do
local aO=G.RANK[owner]or 0
if aO>aa then best,T,aa=bd,owner,aO end
end
return best,T
end
function G.apply(target,force)
local ad=G.top(target)if ad==nil then
if G.shown[target]~=nil or force then
opt("texture_override_reset",nil,target)G.shown[target]=nil
end
return
end
if G.shown[target]~=ad or force then
opt("texture_override_set",nil,target,ad)G.shown[target]=ad
end
end
function G.claim(owner,target,am,force)if type(target)~="string"or owner==nil then return end
local c=G.claims[target]if am==nil then
if c==nil or c[owner]==nil then
if force then G.apply(target,true)end
return
end
c[owner]=nil
if next(c)==nil then G.claims[target]=nil end
else
if c==nil then
c={}G.claims[target]=c
end
if c[owner]==am and not force then return end
c[owner]=am
end
G.apply(target,force)end
function G.release_all(owner)
local names={}for target,c in pairs(G.claims)do
if c[owner]~=nil then names[#names+1]=target end
end
for _,target in ipairs(names)do G.claim(owner,target,nil)end
return#names
end
hook_event(HOOK_ON_EXIT,function()for target in pairs(G.shown)do opt("texture_override_reset",nil,target)end
G.shown,G.claims={},{}end)G.painters=G.painters or{}G.copies=G.copies or{}G.copyUsed=G.copyUsed or{}G.copyLists=G.copyLists or{}G.copyByPtr=G.copyByPtr or{}G.copyCount=G.copyCount or 0
G.COPY_MOST=900
G.painted=G.painted or{}G.paintNodes=G.paintNodes or{}G.stash=G.stash or{}G.made_n=G.made_n or 0
G.OP_DL,G.OP_SETTIMG,G.OP_MOVEMEM,G.OP_ENDDL=G_DL or 0xDE,G_SETTIMG or 0xFD,0xDC,G_ENDDL or 0xDF
G.OP_SETENV=G_SETENVCOLOR or 0xFB
G.DL_NODES={[0x015]=true,[0x016]=true,[0x017]=true,[0x019]=true,[0x01A]=true,[0x01B]=true,[0x01C]=true,[0x01D]=true,[0x030]=true}
function G.commands(bD,most)
local out,cmd={},bD
for _=1,most or 400 do
if cmd==nil then break end
out[#out+1]=cmd
if gfx_get_op(cmd)==G.OP_ENDDL then break end
cmd=gfx_get_next_command(cmd)end
return out
end
function G.trim(bf)if G.copyCount<G.COPY_MOST then return 0 end
local t,ae=now(),0
G.copyByPtr={}for key,lists in pairs(G.copyLists)do
if t-(G.copyUsed[key]or 0)>(bf or 300)then
for name,g in pairs(lists)do
if gfx_delete~=nil then pcall(gfx_delete,g)end
G.copies[key..":"..name]=nil
G.copyCount=G.copyCount-1
ae=ae+1
end
G.copyLists[key]=nil
end
end
for k,v in pairs(G.copies)do
if v==false and G.copyLists[string.match(k,"^(.*):[^:]*$")or""]==nil then G.copies[k]=nil end
end
return ae
end
function G.paint_list(bg,key,ax)if bg==nil or(ax or 0)>6 or gfx_get_op==nil or gfx_create==nil or gfx_copy==nil then return nil end
local bN=G.painters[key]if bN==nil then return nil end
local ay=bg._pointer
local P=G.copyByPtr[key]if P==nil then
P={}G.copyByPtr[key]=P
end
if ay~=nil then
local aP=P[ay]if aP~=nil then return aP or nil end
end
local copy=G.paint_list_named(bg,key,ax,bN)if ay~=nil then P[ay]=copy or false end
return copy
end
function G.paint_list_named(bh,key,a6,br)
local name=opt("gfx_get_name",nil,bh)or tostring(bh)
local ck=key..":"..name
local had=G.copies[ck]if had~=nil then return had or nil end
G.copies[ck]=false
local bi=G.commands(bh)
local plan,changed,loads={},false,0
for i,cmd in ipairs(bi)do
local op=gfx_get_op(cmd)
local step={src=cmd}if op==G.OP_DL then
local child=opt("gfx_get_display_list",nil,cmd)
local copy=child~=nil and G.paint_list(child,key,(a6 or 0)+1)or nil
if copy~=nil then step.dl,changed=copy,true end
elseif op==G.OP_SETTIMG and br.tex~=nil then
local az=G.name_of(opt("gfx_get_texture",nil,cmd))
local made=az~=nil and br.tex(az)or nil
if made~=nil then step.tex,changed=made,true end
elseif op==G.OP_MOVEMEM and br.light~=nil then
loads=loads+1
local dir,bu=br.light(name,loads)if dir~=nil then step.light,changed={dir,bu or dir},true end
elseif op==G.OP_SETENV and br.env~=nil then
step.env,changed=br.env,true
end
plan[i]=step
end
if not changed then return nil end
local n=#plan
for _,s in ipairs(plan)do if s.light~=nil then n=n+2 end end
G.made_n=G.made_n+1
local ok,g=pcall(gfx_create,"of_rt_"..G.made_n,n)if not ok or g==nil then return nil end
local at,good=0,true
for _,s in ipairs(plan)do
local ag=gfx_get_command(g,at)at=at+1
if s.dl~=nil then
good=good and pcall(gfx_set_command,ag,"gsSPDisplayList(%g)",s.dl)elseif s.tex~=nil then
good=good and pcall(gfx_set_command,ag,"gsDPSetTextureImage(%i, %i, %i, %t)",0,3,1,s.tex.texture)elseif s.env~=nil then
good=good and pcall(gfx_set_command,ag,"gsDPSetEnvColor(%i, %i, %i, %i)",s.env[1],s.env[2],s.env[3],255)else
gfx_copy(ag,s.src,1)end
if s.light~=nil then
local d1,d2=gfx_get_command(g,at),gfx_get_command(g,at+1)at=at+2
good=good and pcall(gfx_set_command,d1,"gsSPLightColor(%i, %i)",LIGHT_1 or 1,s.light[1]*256+0xFF)good=good and pcall(gfx_set_command,d2,"gsSPLightColor(%i, %i)",LIGHT_2 or 2,s.light[2]*256+0xFF)end
end
if not good then
if gfx_delete~=nil then pcall(gfx_delete,g)end
return nil
end
G.copies[ck]=g
local lists=G.copyLists[key]if lists==nil then
lists={}G.copyLists[key]=lists
end
lists[name]=g
G.copyCount=G.copyCount+1
return g
end
function G.nodes_of(root)
local had=G.paintNodes[root]if had~=nil then return had end
local out={}
local function walk(ao,aA)if ao==nil or aA>24 then return end
local first,child,guard=ao,ao,0
while child~=nil and guard<64 do
if G.DL_NODES[child.type or-1]then out[#out+1]=child end
walk(child.children,aA+1)child=child.next
guard=guard+1
if child==first then break end
end
end
walk(root,0)G.paintNodes[root]=out
return out
end
function G.paint(o,key,aQ)if o==nil then return false end
local aR=o._pointer or o
if key==nil or G.painters[key]==nil then
G.painted[aR]=nil
return false
end
local ab=G.painted[aR]if ab==nil then
ab={}G.painted[aR]=ab
end
ab.key,ab.at,ab.sticky=key,now(),aQ==true
local root=o.header~=nil and o.header.gfx~=nil and o.header.gfx.sharedChild or nil
if root==nil then return false end
for _,aS in ipairs(G.nodes_of(root))do
if(aS.hookProcess or 0)==0 then aS.hookProcess=1 end
end
return true
end
function G.geo_before(N)if N==nil or next(G.painted)==nil or geo_get_current_object==nil then return end
local aB=geo_get_current_object()if aB==nil then return end
local aT=aB._pointer or aB
local ak=G.painted[aT]if ak==nil or G.stash[N]~=nil then return end
if aB.activeFlags==0 or(not ak.sticky and now()-(ak.at or 0)>2)then
G.painted[aT]=nil
return
end
if not G.DL_NODES[N.type or-1]then return end
local KI=OF.kartitems
local kr=KI~=nil and KI.painted~=nil and KI.painted[aT]or nil
if kr~=nil and not kr.sticky and now()-(kr.at or 0)<=2 then return end
local S=OF.stretch
local aU=S~=nil and S.geo_wrap_first~=nil and S.geo_wrap_first(N)or false
local ah=cast_graph_node~=nil and cast_graph_node(N)or nil
local bj=ah~=nil and ah.displayList or nil
local copy=bj~=nil and G.paint_list(bj,ak.key,0)or nil
if copy==nil then
if aU then S.geo_unhold(N)end
return
end
G.copyUsed[ak.key]=now()G.stash[N]={ah,bj,aU}ah.displayList=copy
end
function G.painted_list(ap,aV,aC,dl)if ap==nil or aV==nil or aC==nil or dl==nil or G.stash[ap]~=nil then return dl end
local aW=G.painted[aC._pointer or aC]if aW==nil or aC.activeFlags==0 then return dl end
local copy=G.paint_list(dl,aW.key,0)if copy==nil then return dl end
G.copyUsed[aW.key]=now()G.stash[ap]={aV,dl,false}return copy
end
function G.geo_after(ai)
local s=ai~=nil and G.stash[ai]or nil
if s==nil then return end
s[1].displayList=s[2]if s[3]then OF.stretch.geo_unhold(ai)end
G.stash[ai]=nil
end
if type(hook_event)=="function"and HOOK_BEFORE_GEO_PROCESS~=nil and HOOK_ON_GEO_PROCESS~=nil then
hook_event(HOOK_BEFORE_GEO_PROCESS,function(bk)G.geo_before(bk)end,{group="any",busyOf={G,"painted"}})hook_event(HOOK_ON_GEO_PROCESS,function(bl)G.geo_after(bl)end,{group="any",busyOf={G,"stash"}})end
hook_event(HOOK_UPDATE,function()G.tick=(G.tick or 0)+1
if G.tick>=G.WARM_AFTER then G.warm_paintings(G.tick)end
if G.tick%60==0 then
G.trim(300)
local t=now()for bw,a8 in pairs(G.painted)do
if not a8.sticky and t-(a8.at or 0)>30 then G.painted[bw]=nil end
end
end
end,{group="any"})
function G.forget_models()G.paintNodes,G.painted,G.stash={},{},{}G.copyByPtr={}G.modelInfo={}for key in pairs(G.painters)do
if string.sub(key,1,3)=="ft:"then
for name,g in pairs(G.copyLists[key]or{})do
if gfx_delete~=nil then pcall(gfx_delete,g)end
G.copyCount=G.copyCount-1
end
G.copyLists[key]=nil
G.painters[key]=nil
end
end
for k in pairs(G.copies)do
if string.sub(k,1,3)=="ft:"then G.copies[k]=nil end
end
end
hook_event(HOOK_ON_LEVEL_INIT,function()G.forget_models()end,{group="any"})G.TINT_WHOLE={boo=true,boo_castle=true,bobomb=true,king_bobomb=true,chain_chomp=true,thwomp=true,whomp=true,bullet_bill=true,metal_box=true,water_mine=true,mad_piano=true,haunted_cage=true,snowman=true,penguin=true,chillychief=true,bully=true,mr_i_eyeball=true,bookend=true,book=true,chair=true,smoke=true,white_particle=true,spindrift=true,heave_ho=true,checkerboard_platform=true,breakable_box=true,capswitch=true,chain_ball=true,}G.MASK_SAT,G.MASK_VAL=0.2,0.12
G.MASK_WIDTH=35/360
function G.main_hue(names)
local J,count,aq,av={},{},{},{}
local total,O=0,0
for _,name in ipairs(names)do
local o=G.original(name)if o~=nil then
local bx=o.px
for i=1,#bx,4 do
local r,g,b,a=string.byte(bx,i,i+3)if a>128 then
total=total+1
local h,s,v=G.hsv(r/255,g/255,b/255)if s>G.MASK_SAT and v>G.MASK_VAL then
O=O+1
local k=math.floor(h*36)%36
J[k]=(J[k]or 0)+s
count[k]=(count[k]or 0)+1
aq[k]=(aq[k]or 0)+s
av[k]=(av[k]or 0)+v
end
end
end
end
end
if total==0 or O<math.max(16,total*0.08)then return nil end
local best,aD=-1,0
for k=0,35 do
local w=(J[(k+35)%36]or 0)+(J[k]or 0)+(J[(k+1)%36]or 0)if w>best then best,aD=w,k end
end
local hx,hy,n,ss,vv=0,0,0,0,0
for d=-1,1 do
local k=(aD+d)%36
local w=J[k]or 0
if w>0 then
local a9=(k+0.5)/36*2*math.pi
hx,hy=hx+math.cos(a9)*w,hy+math.sin(a9)*w
n=n+(count[k]or 0)ss,vv=ss+(aq[k]or 0),vv+(av[k]or 0)end
end
return(math.atan(hy,hx)/(2*math.pi))%1,ss/math.max(1,n),vv/math.max(1,n)end
function G.turn_texel(r,g,b,th,ts,tv,bE,bF,bG,whole,aj)
local h,s,v=G.hsv(r/255,g/255,b/255)if whole then
if aj~=nil and s<0.18 and((v>0.8 and v>aj+0.25)or(v<0.12 and aj>0.3))then
return r,g,b
end
local bz=(0.299*r+0.587*g+0.114*b)/255
local k=math.min(1,bz*1.15)return G.rgb(th,ts*(1-0.12*k*k*k*k),math.min(1,math.max(tv,0.2)*(0.25+0.85*k)))end
if s<=G.MASK_SAT or v<=G.MASK_VAL then return r,g,b end
local d=math.abs(h-bE)if d>0.5 then d=1-d end
if d>G.MASK_WIDTH then return r,g,b end
local edge=math.max(0,math.min(1,(G.MASK_WIDTH-d)/(G.MASK_WIDTH*0.35)))
local ns=math.min(1,ts*s/math.max(0.05,bF))
local nv=math.min(1,v*tv/math.max(0.05,bG))
local bH,bI,bJ=G.rgb(th,ns,nv)return r+(bH-r)*edge,g+(bI-g)*edge,b+(bJ-b)*edge
end
G.FACE_WORDS={eye=true,eyes=true,pupil=true,iris=true,mouth=true,teeth=true,tooth=true,brow=true,eyebrow=true,eyelid=true,tongue=true}
function G.is_face(name)
local _,aX=G.rows()
local row=aX[name]if row~=nil then return row.face end
for word in string.gmatch(string.lower(tostring(name)),"[a-z]+")do
if G.FACE_WORDS[word]then return true end
end
return false
end
function G.forge_texture(name,aE,main,whole)if G.is_face(name)then return nil end
if not whole and main==nil then return nil end
local _,aY=G.rows()
local row=aY[name]
local id=row~=nil and tostring(row.i)or string.format("x%08x",G.hash(name))
local file=string.format("of_ft_%s_%06x_%s.tex",id,aE,whole and"w"or"m")
local had=G.made[file]if had~=nil then return had or nil end
local o=G.original(name)if o==nil then return nil end
local bK,bL,bM=G.hsv(((aE>>16)&0xFF)/255,((aE>>8)&0xFF)/255,(aE&0xFF)/255)
local mh,ms,mv=0,1,1
if main~=nil then mh,ms,mv=main[1],main[2],main[3]end
local out,px,bn={},o.px,string.char
local changed=false
local aF=nil
if whole then
local aZ,n=0,0
for i=1,#px,4 do
local r,g,b,a=string.byte(px,i,i+3)if a>128 then
aZ,n=aZ+math.max(r,g,b)/255,n+1
end
end
aF=n>0 and aZ/n or nil
end
for i=1,#px,4 do
local r,g,b,a=string.byte(px,i,i+3)
local nr,ng,nb=G.turn_texel(r,g,b,bK,bL,bM,mh,ms,mv,whole,aF)nr,ng,nb=byte(nr),byte(ng),byte(nb)if nr~=r or ng~=g or nb~=b then changed=true end
out[#out+1]=bn(nr,ng,nb,a)end
if not changed then
G.made[file]=false
return nil
end
return G.make(file,o.w,o.h,table.concat(out),name)end
function G.grey_texture(name,k)k=k or 0.55
local _,a_=G.rows()
local row=a_[name]
local id=row~=nil and tostring(row.i)or string.format("x%08x",G.hash(name))
local file=string.format("of_gr_%s_%03.0f.tex",id,math.floor(k*100+0.5))
local had=G.made[file]if had~=nil then return had or nil end
local o=G.original(name)if o==nil then return nil end
local out,bA,bo={},o.px,string.char
for i=1,#bA,4 do
local r,g,b,a=string.byte(bA,i,i+3)
local v=byte((0.299*r+0.587*g+0.114*b)*k)out[#out+1]=bo(v,v,v,a)end
return G.make(file,o.w,o.h,table.concat(out),name)end
G.GREY_KEY="of_grey"
function G.grey_painter()if G.painters[G.GREY_KEY]==nil then
G.painters[G.GREY_KEY]={tex=function(name)return G.grey_texture(name,0.55)end,light=function()return 0x707070,0x383838 end,}end
return G.GREY_KEY
end
G.modelInfo=G.modelInfo or{}
function G.model_info(o,model)
local had=G.modelInfo[model]if had~=nil then return had end
local root=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.sharedChild or nil
if root==nil then return nil end
local names,a0,folders={},{},{}
local _,a1=G.rows()
local function bp(cmd,op)if op==G.OP_SETTIMG and cmd~=nil then
local n=G.name_of(opt("gfx_get_texture",nil,cmd))if n~=nil and not a0[n]then
a0[n]=true
if not G.is_face(n)then names[#names+1]=n end
local actor=G.actor_of(a1[n])if actor~=nil then folders[actor]=(folders[actor]or 0)+1 end
end
end
return false
end
for _,bq in ipairs(G.nodes_of(root))do
local a2=cast_graph_node~=nil and cast_graph_node(bq)or nil
local bB=a2~=nil and a2.displayList or nil
if bB~=nil and gfx_parse~=nil then pcall(gfx_parse,bB,bp)end
end
local whole=false
for actor in pairs(folders)do if G.TINT_WHOLE[actor]then whole=true end end
local h,s,v=nil,nil,nil
if not whole then h,s,v=G.main_hue(names)end
local a3={names=names,main=h~=nil and{h,s,v}or false,whole=whole}G.modelInfo[model]=a3
return a3
end
function G.forge_painter(o,model,a4,whole)if model==nil or a4==nil then return nil end
local root=o.header~=nil and o.header.gfx~=nil and o.header.gfx.sharedChild or nil
if root==nil then return nil end
local geo=tostring(root._pointer or root)
local key=string.format("ft:%s:%06x%s",geo,a4,whole and"w"or"")if G.painters[key]~=nil then return key end
local R=G.model_info(o,geo)if R==nil then return nil end
local main=R.main or nil
if whole then R={names=R.names,main=R.main,whole=true}end
G.painters[key]={tex=function(name)return G.forge_texture(name,a4,main,R.whole)end,}return key
end
function G.list_for(key,bC)if key==nil or bC==nil then return nil end
local copy=G.paint_list(bC,key,0)if copy~=nil then G.copyUsed[key]=now()end
return copy
end
