OF=OF or{}
OF.foes=OF.foes or{}
OF.foes.RIGS=OF.foes.RIGS or{}
OF.foes.CLIPS=OF.foes.CLIPS or{}
local foes=OF.foes
foes.ANIM_FLAGS=4
foes.REELS=foes.REELS or{}
foes.LAZY=foes.LAZY or{}
setmetatable(foes.REELS,{__index=function(_,rig)
if foes.LAZY[rig]then return foes.bake(rig)end
return nil
end})
function foes.prepare(key)
local cw=type(key)=="string"and foes.KINDS[key]or nil
if cw==nil then return nil end
return foes.bake(cw.rig or key)
end
function foes.prepare_all()
for _,key in ipairs(foes.ORDER)do foes.prepare(key)end
end
function foes.parse_rig(text)
local aS={}
for line in string.gmatch(text or"","[^\n]+")do
line=string.gsub(line,"#.*$","")
local b,a0=string.match(line,"^%s*(%w+)%s+(%S+)%s+%-?%d+%s+%-?%d+%s+%-?%d+")
if b~=nil then
aS[#aS+1]={name=b,parent=a0~="-"and a0 or nil}
end
end
return aS
end
function foes.parse_keys(text)
local keys={}
for line in string.gmatch(text or"","[^\n]+")do
line=string.gsub(line,"#.*$","")
local f,mode,rest=string.match(line,"^%s*(%d+)%s*([!<>]?)%s*:(.*)$")
if f~=nil then
local bS,a8={},{}
for part in string.gmatch(rest,"[^|]+")do
local ref=string.match(part,"^%s*%*(%w+)%s*$")
if ref~=nil then
a8[#a8+1]=ref
else
local b,dQ,dR,dS=string.match(part,"^%s*(%S+)%s+(%S+)%s+(%S+)%s+(%S+)")
if b~=nil then bS[b]={tonumber(dQ)or 0,tonumber(dR)or 0,tonumber(dS)or 0}end
end
end
keys[#keys+1]={f=tonumber(f),mode=mode~=""and mode or":",pose=bS,refs=a8}
end
end
return keys
end
function foes.ease(t,mode)
if mode=="!"then return t end
if mode==">"then return t*t end
if mode=="<"then return 1-(1-t)*(1-t)end
return t*t*(3-2*t)
end
function foes.channel_keys(keys,cR,axis,length,loop)
local ks={}
for _,k in ipairs(keys)do
local v=k.pose[cR]
if v~=nil then ks[#ks+1]={f=k.f,v=v[axis],mode=k.mode}end
end
if#ks==0 or ks[1].f~=0 then table.insert(ks,1,{f=0,v=0,mode=":"})end
if loop and ks[#ks].f~=length then ks[#ks+1]={f=length,v=ks[1].v,mode=":"}end
return ks
end
local function aB(a1)
local first={}
for _,c in ipairs(a1)do
for _,k in ipairs(c.keys)do
if k.f==0 and#k.refs==0 then first[c.name]=k.pose end
end
end
for _,c in ipairs(a1)do
for _,k in ipairs(c.keys)do
for _,ref in ipairs(k.refs)do
for b,v in pairs(first[ref]or{})do
if k.pose[b]==nil then k.pose[b]=v end
end
end
k.refs={}
end
end
end
foes.REEL_MOST=65000
foes.SPLIT=foes.SPLIT or{}
foes.BAKE_NOW=foes.BAKE_NOW or false
foes.FOLLOW=foes.FOLLOW or{}
function foes.parse_follow(text)
local rows={}
for line in string.gmatch(text or"","[^\n]+")do
line=string.gsub(line,"#.*$","")
local b,g,w,z,cS,spin,dg,bT=string.match(line,
"^%s*(%w+)%s+(%S+)%s+(%S+)%s+(%S+)%s+(%S+)%s+(%S+)%s+(%S+)%s+(%S+)")
if b~=nil then
local ls={}
if bT~="-"then
for dh,di in string.gmatch(bT,"(%u)([%+%-])")do ls[#ls+1]={leg=dh,sgn=di}end
end
rows[#rows+1]={bone=b,g=tonumber(g)or 0,w=tonumber(w)or 0.3,z=tonumber(z)or 0.3,
drag=tonumber(cS)or 0,spin=tonumber(spin)or 0,az=dg~="-"and tonumber(dg)or nil,legs=ls}
end
end
return rows
end
function foes.follow_through(spec,br,U,dj,loop)
local a2,ae={},{}
for i,b in ipairs(br)do a2[b.name]=i;ae[b.name]=b.parent end
local bs,order={},{}
for _,r in ipairs(spec)do if a2[r.bone]~=nil then bs[r.bone]=r end end
for _,b in ipairs(br)do if bs[b.name]~=nil then order[#order+1]=b.name end end
if#order==0 then return end
local function ch(b,dT)return 3+(a2[b]-1)*3+dT end
local n=dj+1
local anchor,dU={},{}
for _,b in ipairs(order)do
local q=ae[b]
while bs[q]~=nil do q=ae[q]end
anchor[b]=q
if dU[q]==nil then
local bU={{},{},{}}
for dl=1,3 do
local col=bU[dl]
for f=1,n do col[f]=0 end
local r=q
while r~=nil do
local src=U[ch(r,dl)]
for f=1,n do col[f]=col[f]+src[f]end
r=ae[r]
end
end
dU[q]=bU
end
end
local w,v,a9,out={},{},{},{}
for _,b in ipairs(order)do
w[b],v[b],a9[b]={0,0,0},{0,0,0},{0,0,0}
out[b]={{},{},{}}
end
local de={U[1],U[2],U[3]}
local cx,bt,bu,dm,min,cy=math.rad,math.sin,math.cos,math.abs,math.min,math.max
local dn,dp=a2.thighR and U[ch("thighR",1)]or nil,a2.thighL and U[ch("thighL",1)]or nil
for pass=1,(loop and 2 or 1)do
for f=1,n do
local fp=f>1 and f-1 or(loop and n-1 or 1)
for _,b in ipairs(order)do
local s=bs[b]
local a,pa=anchor[b],ae[b]
local Pa=dU[a]
local bV=(pa==a)and{Pa[1][f],Pa[2][f],Pa[3][f]}or w[pa]
local k1,k2,k3=U[ch(b,1)][f],U[ch(b,2)][f],U[ch(b,3)][f]
local h=a9[b]
if pa~=a then
local hp=a9[pa]
h[1],h[2],h[3]=hp[1]+k1,hp[2]+k2,hp[3]+k3
else
h[1],h[2],h[3]=k1,k2,k3
end
local yaw=cx(Pa[2][f])
local vx,vy,vz=de[1][f]-de[1][fp],de[2][f]-de[2][fp],de[3][f]-de[3][fp]
local lz=vx*bt(yaw)+vz*bu(yaw)
local lx=vx*bu(yaw)-vz*bt(yaw)
local spin=Pa[2][f]-Pa[2][fp]
local e1,e3=s.drag*lz,-s.drag*lx
if s.az~=nil then
local flare=min(80,s.spin*dm(spin))-0.6*s.drag*vy
for _,l in ipairs(s.legs)do
local th=(l.leg=="R"and dn or dp)
if th~=nil then
local t=th[f]
flare=flare+0.55*cy(0,l.sgn=="+"and-t or t)
end
end
local bw=cx(s.az)
local bx=cy(-50,min(50,-0.8*s.spin*spin))
e1=e1-flare*bu(bw)+bx*bt(bw)
e3=e3+flare*bt(bw)+bx*bu(bw)
end
local key,ext,wb,vb,ob={k1,k2,k3},{e1,0,e3},w[b],v[b],out[b]
for X=1,3 do
local bz=bV[X]+key[X]+ext[X]
local bW=bz
if X~=2 then bW=(1-s.g)*bz+s.g*(h[X]+ext[X])end
if(f==1 and pass==1)or(X==2 and s.az~=nil)then
wb[X],vb[X]=bW,0
else
local om=s.w*(X==2 and 0.7 or 1.0)
vb[X]=vb[X]+om*om*(bW-wb[X])-2*s.z*om*vb[X]
wb[X]=wb[X]+vb[X]
end
ob[X][f]=wb[X]-bV[X]
end
end
end
end
for _,b in ipairs(order)do
for dq=1,3 do U[ch(b,dq)]=out[b][dq]end
end
end
local function bO(ba,dr)
local col,i,cT={},2,foes.ease
local nk=#ba
for f=0,dr do
local v
if f<=ba[1].f then
v=ba[1].v
else
while i<=nk and f>ba[i].f do i=i+1 end
if i>nk then
v=ba[nk].v
else
local b,a=ba[i],ba[i-1]
local t=b.f>a.f and(f-a.f)/(b.f-a.f)or 1
v=a.v+(b.v-a.v)*cT(t,b.mode)
end
end
col[f+1]=v
end
return col
end
local function bP(bX,az,follow,bA)
local bY={}
local floor=math.floor
for dV,p in ipairs(bX)do
local bb={}
for bZ=1,3+3*#az do
local bd,axis
if bZ<=3 then
bd,axis="@",bZ
else
bd,axis=az[(bZ-4)//3+1].name,(bZ-4)%3+1
end
bb[bZ]=bO(foes.channel_keys(p.keys,bd,axis,p.len,p.loop),p.len)
end
if follow~=nil then foes.follow_through(follow,az,bb,p.len,p.loop)end
local row={}
for cU=1,3+3*#az do
local col,first,same={},nil,true
local src=bb[cU]
for f=1,p.len+1 do
local v=src[f]
local u=cU<=3 and floor(v+0.5)or floor(v*65536/360+0.5)
u=u&0xFFFF
col[f]=u
if first==nil then first=u elseif u~=first then same=false end
end
row[cU]={col=col,same=same,first=first}
end
bY[dV]=row
if bA~=nil then bA()end
end
return bY
end
local function pack(b_,from,to,bf)
local aa,index={},{}
for dt=1,bf do
local first,same,n=nil,true,0
for dW=from,to do
local c=b_[dW][dt]
n=n+#c.col
if not c.same then same=false
elseif first==nil then first=c.first
elseif first~=c.first then same=false end
end
index[#index+1]=same and 1 or n
index[#index+1]=#aa
if same then
aa[#aa+1]=first or 0
else
for dX=from,to do
for _,u in ipairs(b_[dX][dt].col)do aa[#aa+1]=u end
end
end
end
return aa,index
end
local function count(cV,from,to,bg)
local total=0
for dY=1,bg do
local first,same,n=nil,true,0
for dZ=from,to do
local c=cV[dZ][dY]
n=n+#c.col
if not c.same then same=false
elseif first==nil then first=c.first
elseif first~=c.first then same=false end
end
total=total+(same and 1 or n)
end
return total
end
foes.baking=nil
function foes.bake_step()
local b=foes.baking
if b==nil then return end
local ok,du=coroutine.resume(b.co)
if not ok or coroutine.status(b.co)=="dead"then
if not ok then print("foes.bake "..tostring(b.name)..": "..tostring(du))end
table.remove(b.queue,1)
foes.baking=nil
local b0=b.queue[1]
if b0~=nil then
foes.baking={name=b0.name,co=b0.co,queue=b.queue}
end
end
end
foes.PREBAKED=foes.PREBAKED or{}
foes.NO_PREBAKE=foes.NO_PREBAKE or false
function foes.reel_sign(name)
local aN,clips=foes.RIGS[name],foes.CLIPS[name]
if aN==nil or clips==nil then return nil end
local follow=foes.FOLLOW[name]
local keys,bh,names=0,0,0
for _,c in ipairs(clips)do
keys=keys+#tostring(c[4]or"")
bh=bh+(tonumber(c[2])or 0)*(c[3]==true and 2 or 1)
names=names+#tostring(c[1]or"")
end
return table.concat({"r",#aN,"c",#clips,"k",keys,"l",bh,"n",names,
"f",type(follow)=="string"and#follow or(follow~=nil and-1 or 0),
"s",foes.SPLIT[name]and 1 or 0,"m",foes.REEL_MOST,"a",foes.ANIM_FLAGS}," ")
end
local ak="!\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\^_`abcdefghijklmnopqrstuvwxyz{|}~"
local ap={}
for i=1,#ak do ap[string.byte(ak,i)]=i-1 end
function foes.unpack_values(text,index)
local a3={}
local ah,byte=ap,string.byte
text=string.gsub(text,"%s","")
local ab,nv=1,0
for c=1,#index,2 do
local p1,p2=0,0
for k=1,index[c]do
local d=ah[byte(text,ab)]
local v
if d==92 then
v=(ah[byte(text,ab+1)]*93+ah[byte(text,ab+2)])*93+ah[byte(text,ab+3)]
ab=ab+4
else
if d==91 then
d=ah[byte(text,ab+1)]*93+ah[byte(text,ab+2)]-4324
ab=ab+3
else
d=d-45
ab=ab+1
end
local cW=k==1 and 0 or(k==2 and p1 or 2*p1-p2)
v=(cW+d)&0xFFFF
end
nv=nv+1
a3[nv]=v
p2,p1=p1,v
end
end
if ab~=#text+1 then return nil end
return a3
end
function foes.unpack_reel(name,J)
local bB=foes.PREBAKED[name]
if foes.NO_PREBAKE or bB==nil or bB.sign~=foes.reel_sign(name)then return nil end
local clips=foes.CLIPS[name]
local aO={}
for k,part in ipairs(bB.parts)do
local aC=foes.unpack_values(part.v,part.i)
if aC==nil or#aC~=part.n then return nil end
aO[k]=aC
end
foes.PREBAKED[name]=nil
J.parts={}
J.values,J.index=0,0
for k,part in ipairs(bB.parts)do
local bC=k==1 and J.name or(J.name.."_"..k)
local start=0
for d_=part.from,part.to do
local c=clips[d_]
J.clips[c[1]]={start=start,len=c[2],loop=c[3]==true,part=k}
start=start+c[2]+1
end
local aD,index=aO[k],part.i
J.parts[k]={name=bC,frames=start,values=#aD}
J.values,J.index=J.values+#aD,J.index+#index
J.frames=math.max(J.frames,start)
if type(smlua_anim_util_register_animation)=="function"then
smlua_anim_util_register_animation(bC,foes.ANIM_FLAGS,0,0,0,start,aD,index)
J.ready=true
end
end
J.registered=J.ready==true
J.prebaked=true
return J
end
function foes.bake(name)
foes.LAZY[name]=nil
local had=rawget(foes.REELS,name)
if had~=nil then return had end
local aP,clips=foes.RIGS[name],foes.CLIPS[name]
if aP==nil or clips==nil then return nil end
local cl=foes.parse_rig(aP)
local am={name="of_foe_"..name.."_reel",clips={},bones=cl,frames=0}
if foes.unpack_reel(name,am)~=nil then
foes.REELS[name]=am
return am
end
if foes.SPLIT[name]and type(coroutine)=="table"and type(hook_event)=="function"and not foes.BAKE_NOW then
foes.REELS[name]=am
local dv=coroutine.create(function()foes.bake_into(name,am,coroutine.yield)end)
local q=foes.baking~=nil and foes.baking.queue or{}
q[#q+1]={name=name,co=dv}
if foes.baking==nil then foes.baking={name=name,co=dv,queue=q}end
return am
end
foes.REELS[name]=foes.bake_into(name,am,nil)
return foes.REELS[name]
end
function foes.bake_into(name,N,aT)
local clips,bD=foes.CLIPS[name],N.bones
local R={}
for _,c in ipairs(clips)do
R[#R+1]={name=c[1],len=c[2],loop=c[3]==true,keys=foes.parse_keys(c[4])}
end
aB(R)
local ao=3+3*#bD
local follow=foes.FOLLOW[name]
if type(follow)=="string"then follow=foes.parse_follow(follow)end
local bi=bP(R,bD,follow,aT)
local parts={{from=1,to=#R}}
if foes.SPLIT[name]and count(bi,1,#R,ao)>foes.REEL_MOST then
parts={}
local from=1
for cm=1,#R do
if cm>from and count(bi,from,cm,ao)>foes.REEL_MOST then
parts[#parts+1]={from=from,to=cm-1}
from=cm
end
end
parts[#parts+1]={from=from,to=#R}
end
N.parts={}
N.values,N.index=0,0
for k,part in ipairs(parts)do
local bE=k==1 and N.name or(N.name.."_"..k)
local start=0
for d0=part.from,part.to do
local p=R[d0]
N.clips[p.name]={start=start,len=p.len,loop=p.loop,part=k}
start=start+p.len+1
end
local aE,index=pack(bi,part.from,part.to,ao)
N.parts[k]={name=bE,frames=start,values=#aE}
N.values,N.index=N.values+#aE,N.index+#index
N.frames=math.max(N.frames,start)
if type(smlua_anim_util_register_animation)=="function"then
smlua_anim_util_register_animation(bE,foes.ANIM_FLAGS,0,0,0,start,aE,index)
N.ready=true
end
if aT~=nil then aT()end
end
N.registered=N.ready==true
return N
end
function foes.anim_name(aq,clip)
local c=aq~=nil and aq.clips[clip]or nil
if c==nil or aq.parts==nil or c.part==nil then return aq~=nil and aq.name or nil end
return aq.parts[c.part].name
end
function foes.frame_of(b1,clip,t)
local c=b1~=nil and b1.clips[clip]or nil
if c==nil then return 0 end
local f=math.floor(t or 0)
if f<0 then f=0 end
if c.loop then f=f%c.len elseif f>c.len then f=c.len end
return c.start+f
end
function foes.clip_len(b2,clip)
local c=b2~=nil and b2.clips[clip]or nil
return c~=nil and c.len or 0
end
function foes.kind_of_model(model)
if model==nil then return nil end
for _,key in ipairs(foes.ORDER)do
if foes.MODEL[key]==model then return key end
end
if foes.MODEL.knight~=nil and foes.MODEL.knight==model then return"knight"end
return nil
end
function foes.pose_as(o,model,clip,t)
local key=foes.kind_of_model(model)
if key==nil or o==nil or o.header==nil then return nil end
local cz=foes.KINDS[key]
local aU=foes.REELS[(cz~=nil and cz.rig)or key]
if aU==nil or not aU.registered or smlua_anim_util_set_animation==nil then return nil end
local b3=o.header.gfx.animInfo
smlua_anim_util_set_animation(o,foes.anim_name(aU,clip or"idle"))
b3.animFrame=foes.frame_of(aU,clip or"idle",t or 0)
b3.animAccel=0
return key
end
foes.ACT_IDLE,foes.ACT_WALK,foes.ACT_RUN,foes.ACT_HIT,foes.ACT_DEATH=0,1,2,3,4
foes.KINDS=foes.KINDS or{}
foes.ORDER=foes.ORDER or{}
foes.BHV=foes.BHV or{}
foes.MODEL=foes.MODEL or{}
foes.state=setmetatable({},{__mode="k"})
function foes.define(key,ax)
ax.key=key
ax.acts=ax.acts or{}
foes.KINDS[key]=ax
foes.ORDER[#foes.ORDER+1]=key
if rawget(foes.REELS,ax.rig or key)==nil then foes.LAZY[ax.rig or key]=true end
if type(smlua_model_util_get_id)=="function"then
foes.MODEL[key]=smlua_model_util_get_id(ax.geo or("of_foe_"..key.."_geo"))
end
if type(hook_behavior)=="function"then
foes.BHV[key]=hook_behavior(nil,OBJ_LIST_GENACTOR,false,
function(o)foes.init(o,key)end,function(o)foes.loop(o,key)end,
"of foe "..key)
end
return ax
end
function foes.st(o)
local cn=foes.state[o]
if cn==nil then
cn={act=0,t=0,aux=0,target=-1,cool=0,hitIds={},seen={},myCool=0,flash=0,
gen=OF.roomGen}
foes.state[o]=cn
end
return cn
end
foes.SETTLE_FRAMES=30
foes.KEEP_FRAMES=90
foes.hand=foes.hand or{at=0,settled=false,decides=false}
function foes.alone_here(me)
local same=OF.util~=nil and OF.util.same_place or nil
if same==nil then return true end
for d1=1,(MAX_PLAYERS or 16)-1 do
local cX=gNetworkPlayers[d1]
if cX~=nil and cX.connected and same(cX,me)then return false end
end
return true
end
function foes.decider()
local u=OF.util
if u==nil or type(u.i_decide_here)~="function"then
return type(network_is_server)~="function"or network_is_server()
end
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if me==nil then return u.i_decide_here()end
local H=foes.hand
local now=type(get_global_timer)=="function"and get_global_timer()or 0
if H.frame==now then return H.decides end
local was=H.decides==true and H.frame~=nil
if me.currLevelNum~=H.lvl or me.currAreaIndex~=H.area or me.currActNum~=H.act
or me.currCourseNum~=H.crs then
H.lvl,H.area,H.act,H.crs=me.currLevelNum,me.currAreaIndex,me.currActNum,me.currCourseNum
H.at,H.settled,H.keep,H.from,was=now,false,nil,nil,false
end
H.frame=now
if not H.settled and me.currAreaSyncValid~=true then H.at=now end
local ai
if u.i_decide_here()then
H.keep=nil
if not H.settled and(now-H.at>=foes.SETTLE_FRAMES or foes.alone_here(me))then H.settled=true end
ai=H.settled
else
H.settled=true
if was and H.keep==nil then H.keep=now end
if H.keep~=nil and now-H.keep>=foes.KEEP_FRAMES then H.keep=nil end
ai=H.keep~=nil
end
H.decides=ai
return ai
end
function foes.keeper_gi()
if foes.decider()then return foes.gi_of(0)end
local from=foes.hand.from
if from~=nil and foes.gi_here(from)then return from end
return foes.decider_gi()
end
function foes.gi_here(d2)
local same=OF.util~=nil and OF.util.same_place or nil
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if same==nil or me==nil then return false end
for d3=1,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[d3]
if np~=nil and np.connected and np.globalIndex==d2 and same(np,me)then return true end
end
return false
end
function foes.decider_gi()
local u=OF.util
local li=(u~=nil and type(u.area_authority)=="function")and u.area_authority()or 0
if li==nil or gNetworkPlayers==nil or gNetworkPlayers[li]==nil then return 0 end
return gNetworkPlayers[li].globalIndex or 0
end
function foes.dormant()
return not foes.awake_here()
end
function foes.awake_here()
if OF.groups.free_here()then return true end
local M=OF.gamemodes
local mode=M~=nil and type(M.current)=="function"and M.current()or nil
if mode==nil or type(mode.wakesFoes)~="function"then return false end
local d4=OF.groups
if d4.of(0)~=d4.MODE or not d4.plays(0)then return false end
return mode.wakesFoes()==true
end
function foes.alive(m)
if m==nil or m.marioObj==nil then return false end
local cY=OF.horde
if cY~=nil and cY.guest~=nil and cY.life(m.playerIndex)=="d"then return false end
if is_player_active~=nil and is_player_active(m)==0 then return false end
if(m.health or 0)<0x100 then return false end
local sp=OF.spectate
if sp~=nil and type(sp.is_spectating)=="function"and sp.is_spectating(m.playerIndex)then return false end
return true
end
function foes.nearest(x,y,z,co,pick)
local best,aV=nil,co or 1e9
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
if foes.alive(m)and(pick==nil or pick(m))then
local dx,dz=m.pos.x-x,m.pos.z-z
local d=math.sqrt(dx*dx+dz*dz)
if d<aV and math.abs(m.pos.y-y)<1200 then best,aV=i,d end
end
end
return best,aV
end
function foes.mario_of_gi(gi)
if gi==nil or gi<0 or network_local_index_from_global==nil then return nil end
local cZ=network_local_index_from_global(gi)
if cZ==nil or cZ<0 then return nil end
return gMarioStates[cZ]
end
function foes.gi_of(dw)
local dA=gNetworkPlayers~=nil and gNetworkPlayers[dw]or nil
return dA~=nil and dA.globalIndex or dw
end
function foes.turn(bF,want,step)
bF,want=(bF or 0)&0xFFFF,(want or 0)&0xFFFF
local d=(want-bF+0x8000)%0x10000-0x8000
if d>step then d=step elseif d<-step then d=-step end
return(bF+d)&0xFFFF
end
local function aF(d5,d6,d7,d8)
return atan2s(d8-d6,d7-d5)
end
foes.yaw_to=aF
function foes.local_of(o,x,z)
local yaw=(o.oFaceAngleYaw or 0)/32768*math.pi
local dx,dz=x-o.oPosX,z-o.oPosZ
local cA=dx*math.sin(yaw)+dz*math.cos(yaw)
local b4=dx*math.cos(yaw)-dz*math.sin(yaw)
return cA,b4,math.deg(math.atan(b4,cA)),math.sqrt(dx*dx+dz*dz)
end
function foes.ahead(o,b5,aW)
local yaw=(o.oFaceAngleYaw or 0)/32768*math.pi
aW=aW or 0
return o.oPosX+math.sin(yaw)*b5+math.cos(yaw)*aW,
o.oPosZ+math.cos(yaw)*b5-math.sin(yaw)*aW
end
function foes.inside(v,o,px,py,pz)
local base=v.baseY or o.oPosY
local y0,y1=base+(v.y0 or-40),base+(v.y1 or 200)
if py+150<y0 or py>y1 then return false end
if v.kind=="arc"then
local _,_,aQ,d=foes.local_of(o,px,pz)
return d>=(v.r0 or 0)and d<=v.r1 and aQ>=v.a0 and aQ<=v.a1
elseif v.kind=="box"then
local cB,b6=foes.local_of(o,px,pz)
return cB>=v.f0 and cB<=v.f1 and b6>=v.s0 and b6<=v.s1
elseif v.kind=="disc"then
local dx,dz=px-v.x,pz-v.z
return dx*dx+dz*dz<=v.r*v.r
elseif v.kind=="ring"then
local dx,dz=px-v.x,pz-v.z
local d=math.sqrt(dx*dx+dz*dz)
return math.abs(d-v.r)<=v.w and py<=base+(v.h or 60)
elseif v.kind=="band"then
local dx,dz=px-v.x,pz-v.z
local d=math.sqrt(dx*dx+dz*dz)
if math.abs(d-v.r)>v.w or py>base+(v.h or 60)then return false end
local b=math.deg(math.atan(dx,dz))-(v.yaw or 0)-(v.c or 0)
b=(b+180)%360-180
return math.abs(b)<=(v.hw or 60)
end
return false
end
foes.KB={light={20,20},heavy={34,32},launch={30,56}}
function foes.can_be_hurt(m)
if m==nil or m.playerIndex~=0 then return false end
if not foes.alive(m)then return false end
if(m.invincTimer or 0)>0 then return false end
if ACT_FLAG_INTANGIBLE~=nil and((m.action or 0)&ACT_FLAG_INTANGIBLE)~=0 then return false end
local bQ=OF.cheats
if bQ~=nil and type(bQ.is_on)=="function"and((type(bQ.god_on)=="function"and bQ.god_on())or bQ.is_on("godmode")or bQ.is_on("noclip"))then return false end
if OF.groups.plays(0)and foes.dormant()then return false end
return true
end
foes.reviveWant={}
foes.REVIVE_BOSSES={mech=true,spider=true,knight=true,dancer=true}
function foes.revive_want(owner,aG)
if aG==nil then
foes.reviveWant[owner]=nil
else
foes.reviveWant[owner]={fn=aG,at=foes.frame or 0}
end
end
function foes.revive_resolve()
local now=foes.frame or 0
local live={}
for owner,w in pairs(foes.reviveWant)do
if now-w.at>2 then foes.reviveWant[owner]=nil else live[#live+1]=w.fn end
end
if#live==0 then
local won=false
foes.each(function(o,key)
local dB=foes.st(o)
if foes.REVIVE_BOSSES[key]and dB~=nil and dB.act==foes.ACT_DEATH then won=true end
end)
foes.revive_tick(nil,not won)
return
end
foes.revive_tick(function(m)
for _,fn in ipairs(live)do
if fn(m)==true then return true end
end
return false
end)
end
function foes.revive_tick(aH,b7)
local hz=OF.horde
if hz==nil or type(hz.borrow)~="function"then return end
if aH==nil then
if foes.reviveMine then
foes.reviveMine=false
hz.borrow(nil,b7)
end
return
end
foes.reviveIn=aH
if hz.guest==nil then
local ok=hz.borrow({who=function(dC)
local cp=gNetworkPlayers~=nil and gNetworkPlayers[dC]or nil
local m=gMarioStates~=nil and gMarioStates[dC]or nil
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
return cp~=nil and cp.connected==true and m~=nil and m.pos~=nil and foes.reviveIn~=nil
and me~=nil and cp.currLevelNum==me.currLevelNum and cp.currAreaIndex==me.currAreaIndex
and foes.reviveIn(m)==true
end})
if not ok then return end
foes.reviveMine=true
end
if not foes.reviveMine then return end
hz.guest_frame()
if type(hz.guest_host_frame)=="function"then hz.guest_host_frame()end
end
function foes.hurt(m,v,sx,sz)
if not foes.can_be_hurt(m)then return false end
local aI=v.dmg or 1
local pu=OF.powerups
if pu~=nil and type(pu.wound)=="function"then
pu.wound(m,aI)
else
m.hurtCounter=math.min(250,(m.hurtCounter or 0)+4*aI)
end
m.invincTimer=30
local kb=foes.KB[v.kb or"light"]or foes.KB.light
local away=aF(sx,sz,m.pos.x,m.pos.z)
local face=(away+0x8000)&0xFFFF
if face>=0x8000 then face=face-0x10000 end
m.faceAngle.y=face
if v.el=="storm"and ACT_SHOCKED~=nil then
set_mario_action(m,ACT_SHOCKED,0)
else
local cC=(v.kb=="light")and ACT_BACKWARD_AIR_KB or ACT_HARD_BACKWARD_AIR_KB
if cC~=nil then set_mario_action(m,cC,0)end
m.forwardVel=-kb[1]
m.vel.y=kb[2]
end
if v.el=="ice"then m.freeze=math.max(m.freeze or 0,18)end
foes.sound_at(m.pos.x,m.pos.y,m.pos.z,"SOUND_MARIO_ATTACKED")
if v.el=="fire"then foes.sound_at(m.pos.x,m.pos.y,m.pos.z,"SOUND_MARIO_ON_FIRE")end
foes.lastHurt={id=v.id,dmg=aI,el=v.el}
return true
end
function foes.judge(o,dD,list)
local m=gMarioStates[0]
if list==nil or#list==0 or not foes.can_be_hurt(m)then return end
for _,v in ipairs(list)do
if v.id~=nil and dD.hitIds[v.id]==nil and foes.inside(v,o,m.pos.x,m.pos.y,m.pos.z)then
dD.hitIds[v.id]=true
foes.hurt(m,v,v.sx or o.oPosX,v.sz or o.oPosZ)
return
end
end
end
foes.muted=false
function foes.sound(o,name)
local id=_G[name]
if id==nil or o==nil or play_sound==nil or foes.muted then return end
local cD=o.header~=nil and o.header.gfx~=nil and o.header.gfx.cameraToObject or nil
if cD~=nil then play_sound(id,cD)end
end
function foes.sound_at(x,y,z,name)
local id=_G[name]
if id==nil or play_sound==nil or foes.muted then return end
local m=gMarioStates[0]
local cE=m~=nil and m.marioObj~=nil and m.marioObj.header.gfx.cameraToObject or nil
if cE~=nil then play_sound(id,cE)end
end
function foes.cue(o,dE,dF,frame,name)
if dE.act==dF and math.floor(dE.t)==frame then foes.sound(o,name)end
end
function foes.max_hp(b8,players)
players=math.max(1,players or 1)
return math.floor((b8.hp or 1)+(b8.hpPer or 0)*(players-1)+(b8.hpSq or 0)*(players-1)^2+0.5)
end
function foes.players_of_hp(dG,cq)
local best,bG=1,math.huge
for n=1,16 do
local d=math.abs(foes.max_hp(dG,n)-(cq or 0))
if d<bG then best,bG=n,d end
end
return best
end
function foes.players_here()
local n=0
for i=0,(MAX_PLAYERS or 16)-1 do
if foes.alive(gMarioStates[i])then n=n+1 end
end
return math.max(1,n)
end
function foes.init(o,key)
local T=foes.KINDS[key]
if T==nil then return end
foes.state[o]=nil
local aX=foes.st(o)
aX.key=key
o.oFlags=(OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1)|(OBJ_FLAG_COMPUTE_DIST_TO_MARIO or 0)
o.oInteractType=INTERACT_BOUNCE_TOP or 2
o.oDamageOrCoinValue=T.touch or 1
o.oNumLootCoins=0
if obj_set_hitbox_radius_and_height~=nil then
obj_set_hitbox_radius_and_height(o,T.radius or 60,T.height or 120)
obj_set_hurtbox_radius_and_height(o,(T.radius or 60)*0.9,T.height or 120)
end
o.oIntangibleTimer=0
o.oWallHitboxRadius=T.wall or T.radius or 60
o.oGravity=T.gravity or-4
o.oFriction=0.8
o.oBuoyancy=1.3
o.oHomeX,o.oHomeY,o.oHomeZ=o.oPosX,o.oPosY,o.oPosZ
if obj_scale~=nil then obj_scale(o,T.scale or 1)end
aX.players=foes.players_here()
o.oHealth=foes.max_hp(T,aX.players)
aX.maxHp=o.oHealth
aX.nx,aX.ny,aX.nz,aX.nyaw=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw or 0
local bj=foes.REELS[T.rig or key]
if bj~=nil and bj.registered and smlua_anim_util_set_animation~=nil then
smlua_anim_util_set_animation(o,bj.name)
end
if T.start~=nil then T.start(o,aX)end
end
foes.MEMO={}
foes.FIGHTS={}
foes.FIGHT_GRACE=10
foes.FIGHT_EVERY=15
foes.MEMO_FRESH=5
function foes.place_of(cr)
if cr==nil then return nil end
return string.format("%.0f:%.0f:%.0f",cr.currLevelNum or-1,cr.currAreaIndex or-1,cr.currActNum or-1)
end
function foes.place_peopled(place)
for i=0,(MAX_PLAYERS or 16)-1 do
local c_=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if c_~=nil and c_.connected and foes.place_of(c_)==place then return true end
end
return false
end
function foes.end_fight(place)
for k,d9 in pairs(foes.MEMO)do
if d9.place==place then foes.MEMO[k]=nil end
end
foes.FIGHTS[place]=nil
foes.fightsEnded=(foes.fightsEnded or 0)+1
end
function foes.seconds()
if type(clock_elapsed)=="function"then return clock_elapsed()end
return(foes.frame or 0)/30
end
function foes.fights_tick()
if next(foes.FIGHTS)==nil or(foes.frame or 0)%foes.FIGHT_EVERY~=0 then return end
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local here=foes.place_of(me)
local m=gMarioStates~=nil and gMarioStates[0]or nil
for place,f in pairs(foes.FIGHTS)do
if place==here then
f.died=m~=nil and(m.health or 0)<0x100
end
if foes.place_peopled(place)then
f.since=nil
else
local now=foes.seconds()
f.since=f.since or now
if f.died or now-f.since>=foes.FIGHT_GRACE then foes.end_fight(place)end
end
end
end
foes.HEAR_FRAMES=90
function foes.waiting(o,c0,cF)
if cF==nil or not cF.streamHome or c0==nil or c0.heard~=nil then return false end
if(c0.clock or 0)>=foes.HEAR_FRAMES then return false end
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
return me~=nil and not foes.alone_here(me)
end
function foes.memo_step(o,av,key)
local dH=o.oSyncID or 0
if dH==0 then return end
local place=foes.place_of(gNetworkPlayers~=nil and gNetworkPlayers[0]or nil)
if place==nil then return end
local mk=place.."|"..key
if av.memoKey~=mk then
av.memoKey=mk
local aw=foes.MEMO[mk]
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local own=aw~=nil and(foes.seconds()-(aw.wall or-1e9)<=foes.MEMO_FRESH
or(me~=nil and foes.alone_here(me)))
if aw~=nil and aw.hp>0 and own then
o.oHomeX,o.oHomeY,o.oHomeZ=aw.hx,aw.hy,aw.hz
o.oHealth,av.maxHp,av.players=aw.hp,aw.maxHp,aw.players
if aw.awake then
av.aux,av.sw=aw.aux,aw.sw
foes.set_act(o,av,foes.ACT_IDLE)
end
foes.memoRestored=(foes.memoRestored or 0)+1
end
end
if av.act==foes.ACT_DEATH then
foes.MEMO[mk]=nil
return
end
local f=foes.FIGHTS[place]
if f==nil then
foes.FIGHTS[place]={}
else
f.since=nil
end
local mm=foes.MEMO[mk]
if mm==nil then
mm={}
foes.MEMO[mk]=mm
end
mm.wall=foes.seconds()
mm.key,mm.place,mm.at,mm.hp,mm.maxHp,mm.players=key,place,foes.frame or 0,o.oHealth or 0,
av.maxHp or o.oHealth or 0,av.players
mm.hx,mm.hy,mm.hz=o.oHomeX,o.oHomeY,o.oHomeZ
local b9=foes.KINDS[key]
mm.awake=b9~=nil and type(b9.awake)=="function"and b9.awake(av)==true
mm.aux,mm.sw=av.aux,av.sw
end
function foes.set_act(o,bk,cG,cH)
if bk.act~=cG then bk.hitIds={}end
bk.act,bk.t=cG,0
bk.fxT=nil
if cH~=nil then bk.aux=cH end
bk.dirty=true
end
function foes.animate(o,bR,bH)
local aY=foes.REELS[bH.rig or bH.key]
if aY==nil then return end
local a=bH.acts[bR.act]or bH.acts[foes.ACT_IDLE]
if a==nil then return end
local clip=type(a.clip)=="function"and a.clip(o,bR)or a.clip
local bl=o.header.gfx.animInfo
local want=foes.anim_name(aY,clip)
if(bl.curAnim==nil or bR.animName~=want)and aY.registered and smlua_anim_util_set_animation~=nil then
smlua_anim_util_set_animation(o,want)
bR.animName=want
end
local t=type(a.time)=="function"and a.time(o,bR)or bR.t*(a.rate or 1)+(a.from or 0)
bl.animFrame=foes.frame_of(aY,clip,t)
bl.animAccel=0
end
function foes.steer(o,yaw,speed,turn)
o.oMoveAngleYaw=foes.turn(o.oMoveAngleYaw,yaw,turn or 0x600)
o.oFaceAngleYaw=o.oMoveAngleYaw
o.oForwardVel=speed
if cur_obj_update_floor_and_walls~=nil then
cur_obj_update_floor_and_walls()
cur_obj_move_standard(-78)
end
end
function foes.stand(o)
o.oForwardVel=0
if cur_obj_update_floor_and_walls~=nil then
cur_obj_update_floor_and_walls()
cur_obj_move_standard(-78)
end
end
function foes.face(o,yaw,turn)
o.oMoveAngleYaw=foes.turn(o.oMoveAngleYaw,yaw,turn or 0x400)
o.oFaceAngleYaw=o.oMoveAngleYaw
end
function foes.follow(o,bn)
local dx,dy,dz=bn.nx-o.oPosX,bn.ny-o.oPosY,bn.nz-o.oPosZ
if dx*dx+dy*dy+dz*dz>800*800 then
o.oPosX,o.oPosY,o.oPosZ=bn.nx,bn.ny,bn.nz
else
o.oPosX,o.oPosY,o.oPosZ=o.oPosX+dx*0.34,o.oPosY+dy*0.34,o.oPosZ+dz*0.34
end
o.oFaceAngleYaw=foes.turn(o.oFaceAngleYaw,bn.nyaw,0x900)
o.oMoveAngleYaw=o.oFaceAngleYaw
end
foes.DAMAGE={
[1]=1,
[2]=1,
[3]=1,
[4]=2,
[5]=1,
[6]=1,
}
foes.PACKET_HIT="foeH"
foes.PACKET_STREAM="foeS"
foes.MY_COOL=9
function foes.intake(o,bo,ca)
local status=o.oInteractStatus or 0
if status==0 then return end
o.oInteractStatus=0
if(status&(INT_STATUS_WAS_ATTACKED or 0x4000))==0 then return end
if bo.myCool>0 or bo.act==foes.ACT_DEATH then return end
bo.myCool=foes.MY_COOL
local cI=status&0xFF
local m=gMarioStates[0]
local a4={atk=cI,x=m.pos.x,y=m.pos.y,z=m.pos.z,gi=foes.gi_of(0)}
local aJ=ca.guard==nil or ca.guard(o,bo,a4,1,true)>0
foes.sound(o,aJ and"SOUND_ACTION_HIT_2"or"SOUND_ACTION_METAL_BONK")
bo.flash=aJ and 6 or 0
if not aJ then bo.clang=8 end
if foes.decider()then
foes.take_hit(o,bo,ca,a4)
else
local u=OF.util
if u~=nil and type(u.send_to_player)=="function"and type(u.area_authority)=="function"then
u.send_to_player(u.area_authority(),{ofp=foes.PACKET_HIT,sid=o.oSyncID or 0,
atk=cI,x=math.floor(a4.x),y=math.floor(a4.y),z=math.floor(a4.z)})
end
end
end
function foes.squashes(cb)
if cb.squish~=nil then return cb.squish==true end
return(cb.height or 120)<=120
end
function foes.squish_scale(t)
return math.max(0.25,1-0.75*math.min(1,(t or 0)/6))
end
function foes.take_hit(o,aj,ay,al)
if aj.act==foes.ACT_DEATH or(aj.invuln or 0)>0 then return 0 end
aj.lastFrom=aj.lastFrom or{}
local now=aj.clock or 0
if aj.lastFrom[al.gi]~=nil and now-aj.lastFrom[al.gi]<6 then return 0 end
aj.lastFrom[al.gi]=now
local aR=al.dmg or foes.DAMAGE[al.atk]or 1
if ay.guard~=nil then aR=ay.guard(o,aj,al,aR)end
if aR<=0 then aj.dirty=true return 0 end
o.oHealth=math.max(0,(o.oHealth or 0)-aR)
aj.lastHitBy=al.gi
if o.oHealth<=0 then
if(al.atk==3 or al.atk==4)and foes.squashes(ay)then o.oHealth=-1 end
foes.set_act(o,aj,foes.ACT_DEATH)
if ay.died~=nil then ay.died(o,aj)end
else
if ay.flinch~=nil then
ay.flinch(o,aj,al,aR)
elseif ay.acts[foes.ACT_HIT]~=nil then
foes.set_act(o,aj,foes.ACT_HIT)
end
end
aj.dirty=true
return aR
end
foes.COIN_DELAY=8
function foes.loop(o,key)
local O=foes.KINDS[key]
if O==nil then return end
local G=foes.st(o)
if G.key==nil then
foes.init(o,key)
G=foes.st(o)
end
foes.lastLoop=foes.frame or 0
if O.streamHome then foes.memo_step(o,G,key)end
G.clock=(G.clock or 0)+1
if G.myCool>0 then G.myCool=G.myCool-1 end
if G.flash>0 then G.flash=G.flash-1 end
if(G.clang or 0)>0 then G.clang=G.clang-1 end
if(G.invuln or 0)>0 then G.invuln=G.invuln-1 end
if foes.dormant()then
o.header.gfx.node.flags=o.header.gfx.node.flags|(GRAPH_RENDER_INVISIBLE or 0x10)
o.oIntangibleTimer=-1
o.oInteractStatus=0
return
end
o.header.gfx.node.flags=o.header.gfx.node.flags&~(GRAPH_RENDER_INVISIBLE or 0x10)
foes.intake(o,G,O)
local ad=foes.decider()
if ad and foes.waiting(o,G,O)then ad=false end
local ea=OF.powerups
local aZ=G.act~=foes.ACT_DEATH and ea~=nil and type(ea.held_kind)=="function"and ea.held_kind(o)~=nil
G.held=aZ or nil
if aZ then
G.nx,G.ny,G.nz,G.nyaw=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw
elseif ad then
if O.think~=nil and G.act~=foes.ACT_DEATH then O.think(o,G,O)end
if G.act==foes.ACT_DEATH then foes.stand(o)end
G.nx,G.ny,G.nz,G.nyaw=o.oPosX,o.oPosY,o.oPosZ,o.oFaceAngleYaw
else
foes.follow(o,G)
end
if not aZ then G.t=G.t+1 end
local open=G.act~=foes.ACT_DEATH and(O.tangible==nil or O.tangible(o,G))
o.oIntangibleTimer=open and 0 or-1
o.oInteractType=open and(INTERACT_BOUNCE_TOP or 2)or 0
foes.animate(o,G,O)
if G.act==foes.ACT_DEATH and(o.oHealth or 0)<0 then
local k,base=foes.squish_scale(G.t),O.scale or 1
local g=o.header.gfx.scale
g.x,g.y,g.z=base*(1+(1-k)*0.6),base*k,base*(1+(1-k)*0.6)
if not G.squishSaid then
G.squishSaid=true
foes.sound(o,"SOUND_OBJ_STOMPED")
end
end
if O.strikes~=nil and G.act~=foes.ACT_DEATH and not aZ then foes.judge(o,G,O.strikes(o,G))end
if O.fx~=nil then O.fx(o,G)end
if G.act==foes.ACT_DEATH then
local cJ=O.deathLen or 40
if math.floor(G.t)==cJ-foes.COIN_DELAY then
if spawn_mist_particles_variable~=nil then spawn_mist_particles_variable(0,0,(O.radius or 60)*0.8)end
foes.sound(o,O.deathSound or"SOUND_OBJ_DYING_ENEMY1")
if(O.coins or 0)>0 and obj_spawn_loot_yellow_coins~=nil then
obj_spawn_loot_yellow_coins(o,O.coins,20)
end
if O.reward~=nil and ad then O.reward(o,G)end
end
if ad and G.t>=cJ+4 then foes.remove(o)end
end
end
function foes.remove(o)
local sl=OF.slots
if(o.oSyncID or 0)~=0 and sl~=nil and type(sl.delete_synced)=="function"then
sl.delete_synced(o)
elseif obj_mark_for_deletion~=nil then
obj_mark_for_deletion(o)
end
end
foes.STREAM_EVERY=3
foes.STREAM_FIELDS=8
function foes.encode(o,aK)
local a5=string.format("%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f",o.oSyncID or 0,
math.floor(o.oPosX),math.floor(o.oPosY),math.floor(o.oPosZ),
((o.oFaceAngleYaw or 0)&0xFFFF)//256,aK.act or 0,math.floor(aK.t or 0),
o.oHealth or 0,aK.aux or 0,aK.target or-1,aK.maxHp or o.oHealth or 0)
local cK=aK.key~=nil and foes.KINDS[aK.key]or nil
local cc=cK~=nil and cK.streamHome
if aK.seed~=nil or aK.sw~=nil or cc then
a5=a5..string.format(",%.0f,%.0f",aK.seed or 0,aK.sw or-1)
end
if cc then
a5=a5..string.format(",%.0f,%.0f,%.0f",o.oHomeX or 0,o.oHomeY or 0,o.oHomeZ or 0)
end
return a5
end
function foes.each(fn)
if obj_get_first_with_behavior_id==nil then return end
for _,key in ipairs(foes.ORDER)do
local id=foes.BHV[key]
if id~=nil then
local o=obj_get_first_with_behavior_id(id)
while o~=nil do
fn(o,key)
o=obj_get_next_with_same_behavior_id(o)
end
end
end
end
function foes.stream_packet()
local parts,field,n={},1,0
local data={ofp=foes.PACKET_STREAM}
foes.each(function(o,key)
if(o.oSyncID or 0)==0 or o.activeFlags==0 then return end
if foes.waiting(o,foes.st(o),foes.KINDS[key])then return end
local cd=foes.encode(o,foes.st(o))
local a6=data["s"..field]
if a6~=nil and#a6+#cd+1>250 then
field=field+1
a6=nil
end
if field>foes.STREAM_FIELDS then return end
data["s"..field]=a6==nil and cd or(a6..";"..cd)
n=n+1
end)
if n==0 then return nil end
data.from=foes.gi_of(0)
return data
end
function foes.stream_tick()
foes.frame=(foes.frame or 0)+1
foes.fights_tick()
foes.revive_resolve()
if foes.baking~=nil then foes.bake_step()end
if foes.frame-(foes.lastLoop or-1000)>30 then return end
if foes.frame%foes.STREAM_EVERY~=0 or not foes.decider()then return end
local data=foes.stream_packet()
if data==nil then return end
local u=OF.util
if u~=nil and type(u.send_area_unreliable)=="function"then u.send_area_unreliable(data)end
end
function foes.by_sid()
local map={}
foes.each(function(o)
local id=o.oSyncID
if id~=nil and map[id]==nil then map[id]=o end
end)
return map
end
function foes.apply(dI,bI)
local v={}
for dJ in string.gmatch(dI,"-?%d+")do v[#v+1]=tonumber(dJ)end
if#v<11 then return false end
local found=false
local function take(o)
if found or o.oSyncID~=v[1]then return end
found=true
local st=foes.st(o)
st.nx,st.ny,st.nz,st.nyaw=v[2],v[3],v[4],(v[5]*256)&0xFFFF
if st.act~=v[6]then
st.hitIds={}
st.act,st.t=v[6],v[7]
elseif math.abs(st.t-v[7])>4 then
st.t=v[7]
end
if(o.oHealth or 0)>v[8]then st.flash=6 end
o.oHealth=v[8]
st.aux,st.target,st.maxHp=v[9],v[10],v[11]
if v[12]~=nil then st.seed=v[12]end
if v[13]~=nil and(v[13]<0 or st.sw==nil or math.abs((st.sw or-1)-v[13])>4)then
st.sw=v[13]>=0 and v[13]or nil
end
if v[16]~=nil then o.oHomeX,o.oHomeY,o.oHomeZ=v[14],v[15],v[16]end
st.heard=st.clock or 0
end
if bI~=nil then
local o=bI[v[1]]
if o~=nil then take(o)end
else
foes.each(take)
end
return found
end
function foes.on_stream(data)
local H=foes.hand
local ce=foes.decider_gi()
if H.keep~=nil and data.from==ce then H.keep,H.decides=nil,false end
if foes.decider()then
local bJ=foes.by_sid()
for i=1,foes.STREAM_FIELDS do
local s=data["s"..i]
if type(s)~="string"then break end
for cL in string.gmatch(s,"[^;]+")do
local o=bJ[tonumber(string.match(cL,"^(-?%d+)"))or-1]
local c1=o~=nil and foes.state[o]or nil
if c1~=nil and foes.waiting(o,c1,foes.KINDS[c1.key or""])then foes.apply(cL,bJ)end
end
end
return
end
local aL=not H.settled and OF.util.asks(OF.util,"i_decide_here")and OF.util.i_decide_here()==true
if data.from~=ce and(H.from==nil or data.from~=H.from)
and not(aL and foes.gi_here(data.from))then
return
end
H.from=data.from
local cs=foes.by_sid()
local bp=0
for i=1,foes.STREAM_FIELDS do
local s=data["s"..i]
if type(s)~="string"then break end
for dK in string.gmatch(s,"[^;]+")do
if foes.apply(dK,cs)then bp=bp+1 end
end
end
if aL and bp>0 then H.settled,H.frame=true,nil end
end
foes.HIT_REACH=700
function foes.hit_plausible(o,data)
if foes.DAMAGE[data.atk]==nil then return nil end
local c2=OF.util.local_from_global(data.from)
if c2==nil then return nil end
local ct,here,m=gNetworkPlayers[c2],gNetworkPlayers[0],gMarioStates[c2]
if ct==nil or here==nil or m==nil or m.pos==nil then return nil end
if ct.currLevelNum~=here.currLevelNum or ct.currAreaIndex~=here.currAreaIndex
or ct.currActNum~=here.currActNum then
return nil
end
local dx,dy,dz=m.pos.x-o.oPosX,m.pos.y-o.oPosY,m.pos.z-o.oPosZ
if dx*dx+dy*dy+dz*dz>foes.HIT_REACH*foes.HIT_REACH then return nil end
return{atk=data.atk,x=m.pos.x,y=m.pos.y,z=m.pos.z,gi=data.from}
end
function foes.on_hit(data)
if not foes.decider()then return end
foes.each(function(o,key)
if o.oSyncID~=data.sid or o.activeFlags==0 then return end
local eb=foes.st(o)
local cM=foes.hit_plausible(o,data)
if cM==nil then
foes.refusedHits=(foes.refusedHits or 0)+1
return
end
foes.take_hit(o,eb,foes.KINDS[key],cM)
end)
end
foes.PACKET_SHOT="foeR"
foes.SHOT_NEAR=500
function foes.shot(o,x,y,z,power)
if o==nil or(o.activeFlags or 0)==0 then return false end
local key=nil
for k,id in pairs(foes.BHV)do
if type(id)=="number"and obj_has_behavior_id~=nil and obj_has_behavior_id(o,id)~=0 then key=k end
end
local bK=key~=nil and foes.KINDS[key]or nil
if bK==nil then return false end
local cu=foes.st(o)
if cu.act==foes.ACT_DEATH then return false end
power=math.max(1,math.min(4,math.floor(tonumber(power)or 1)))
local cN={atk=5,dmg=power,x=x,y=y,z=z,gi=foes.gi_of(0)}
local a7=bK.guard==nil or bK.guard(o,cu,cN,power,true)>0
foes.sound(o,a7 and"SOUND_ACTION_HIT_2"or"SOUND_ACTION_METAL_BONK")
cu.flash=a7 and 6 or 0
foes.shots=(foes.shots or 0)+1
if foes.decider()then
return foes.take_hit(o,cu,bK,cN)>=0
end
local u=OF.util
if u~=nil and type(u.send_to_player)=="function"and type(u.area_authority)=="function"then
u.send_to_player(u.area_authority(),{ofp=foes.PACKET_SHOT,sid=o.oSyncID or 0,p=power,
x=math.floor(x),y=math.floor(y),z=math.floor(z)})
return true
end
return false
end
function foes.on_shot(data)
if not foes.decider()then return end
local dL=OF.util.local_from_global(data.from)
local c3,here=dL~=nil and gNetworkPlayers[dL]or nil,gNetworkPlayers[0]
if c3==nil or here==nil or c3.currLevelNum~=here.currLevelNum or c3.currAreaIndex~=here.currAreaIndex then
foes.refusedHits=(foes.refusedHits or 0)+1
return
end
foes.each(function(o,key)
if o.oSyncID~=data.sid or o.activeFlags==0 then return end
local dx,dz=o.oPosX-data.x,o.oPosZ-data.z
if dx*dx+dz*dz>foes.SHOT_NEAR*foes.SHOT_NEAR then
foes.refusedHits=(foes.refusedHits or 0)+1
return
end
foes.take_hit(o,foes.st(o),foes.KINDS[key],{atk=5,dmg=math.max(1,math.min(4,data.p)),
x=data.x,y=data.y,z=data.z,gi=data.from})
end)
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(foes.PACKET_STREAM,{fields={s1="str",from="gi",
s2="str?",s3="str?",s4="str?",s5="str?",s6="str?",s7="str?",s8="str?"}},
foes.on_stream)
OF.packet_kind(foes.PACKET_HIT,{fields={sid="int",atk="int",from="gi",
x="finite",y="finite",z="finite"}},foes.on_hit)
OF.packet_kind(foes.PACKET_SHOT,{fields={sid="int",p="int",from="gi",
x="finite",y="finite",z="finite"}},foes.on_shot)
end
hook_event(HOOK_UPDATE,foes.stream_tick)
foes.FX_MARK,foes.FX_SPIKE,foes.FX_BOLT,foes.FX_WAVE,foes.FX_FLAME,foes.FX_ORB=1,2,3,4,5,6
foes.FX_DECAL,foes.FX_HELD=7,8
foes.FX_SLASH,foes.FX_FILL,foes.FX_PILLAR=9,10,11
foes.FX_MODEL=foes.FX_MODEL or{}
if type(smlua_model_util_get_id)=="function"then
for _,name in ipairs({"mark","spike","bolt","wave","orb","crack","blade","veil","slash","fill","pillar",
"beam"})do
foes.FX_MODEL[name]=smlua_model_util_get_id("of_foe_"..name.."_geo")
end
end
foes.fxCount=0
foes.FX_MOST=90
foes.fxLive={}
function foes.fx_prune()
local live,kept=foes.fxLive,0
local has,bhv=obj_has_behavior_id,foes.FX_BHV
for i=1,#live do
local f=live[i]
live[i]=nil
if f~=nil and f.activeFlags~=0 and(has==nil or bhv==nil or has(f,bhv)~=0)then
kept=kept+1
live[kept]=f
end
end
foes.fxCount=kept
return kept
end
function foes.fx_loop(f)
local kind=f.oBehParams2ndByte or 0
local P=f.oHealth or 0
local t=f.oTimer or 0
local s=f.oFriction>0 and f.oFriction or 1
if kind==foes.FX_MARK then
local a_=math.min(1,(t+1)/10)
local bL=1+0.06*math.sin(t*0.6)
if P-t<6 then a_=a_*math.max(0.2,(P-t)/6)end
obj_scale_xyz(f,s*a_*bL,1,s*a_*bL)
elseif kind==foes.FX_SPIKE then
local up=math.min(1,(t+1)/4)
if P-t<10 then up=math.max(0.02,(P-t)/10)end
obj_scale_xyz(f,s,s*up,s)
elseif kind==foes.FX_BOLT then
f.oFaceAngleYaw=(f.oFaceAngleYaw+0x3100)&0xFFFF
local on=t%2==0 or t<3
obj_scale_xyz(f,on and s or s*0.6,1,on and s or s*0.6)
elseif kind==foes.FX_WAVE then
local r=(f.oVelY or 0)+(f.oForwardVel or 0)*t
local k=r/100
local c4=P-t<6 and math.max(0.3,(P-t)/6)or 1
obj_scale_xyz(f,k,s*c4,k)
elseif kind==foes.FX_FLAME then
f.oAnimState=(f.oAnimState or 0)+1
f.oPosY=f.oPosY+(f.oVelY or 0)
local k=s*(P-t<8 and math.max(0.1,(P-t)/8)or 1)
obj_scale(f,k)
elseif kind==foes.FX_ORB then
f.oFaceAngleYaw=(f.oFaceAngleYaw+0x900)&0xFFFF
elseif kind==foes.FX_DECAL then
local bq=math.min(1,(t+1)/8)
if P-t<20 then bq=math.max(0.05,(P-t)/20)end
obj_scale_xyz(f,s*bq,1,s*bq)
elseif kind==foes.FX_HELD then
f.oFaceAngleYaw=(f.oFaceAngleYaw+0x1C00)&0xFFFF
obj_scale(f,s)
elseif kind==foes.FX_SLASH then
f.oFaceAngleYaw=(f.oFaceAngleYaw+(f.oAngleVelYaw or 0))&0xFFFF
local r=((f.oVelY or 0)+(f.oForwardVel or 0)*t)/1000
local c5=P-t<4 and math.max(0.15,(P-t)/4)or math.min(1,(t+1)/2)
obj_scale_xyz(f,r,s*c5,r)
elseif kind==foes.FX_FILL then
local k=math.min(1,(t+1)/math.max(1,P))
obj_scale_xyz(f,s*k,1,s*k)
elseif kind==foes.FX_PILLAR then
local up=math.min(1,(t+1)/5)
local w=1+0.12*math.sin(t*0.9)
if P-t<5 then w=w*math.max(0.1,(P-t)/5)end
obj_scale_xyz(f,s*w,(f.oVelY~=0 and f.oVelY or 1)*up,s*w)
end
if t>=P and obj_mark_for_deletion~=nil then
obj_mark_for_deletion(f)
end
end
if type(hook_behavior)=="function"then
foes.FX_BHV=hook_behavior(nil,OBJ_LIST_UNIMPORTANT,false,function(f)
f.oFlags=(OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1)
f.oIntangibleTimer=-1
end,foes.fx_loop,"of foe effect")
end
local ag,aM=0x46580000,0x7FFFFFFF
foes.fxSerial=foes.fxSerial or ag
function foes.fx_ser(f)
if f==nil then return nil end
return f.oBehParams
end
function foes.fx(kind,model,x,y,z,c6,size,cf,bM)
if foes.FX_BHV==nil or model==nil or spawn_non_sync_object==nil or foes.muted then return nil end
if foes.fx_prune()>=foes.FX_MOST then return nil end
local sl=OF.slots
local spawn=(sl~=nil and type(sl.spawn_non_sync)=="function")and sl.spawn_non_sync or spawn_non_sync_object
local bN=foes.fxSerial+1
if bN>aM then bN=ag end
foes.fxSerial=bN
local f=spawn(foes.FX_BHV,model,x,y,z,function(f)
f.oBehParams=bN
f.oBehParams2ndByte=kind
f.oHealth=c6
f.oFriction=size or 1
f.oAnimState=cf or 0
f.oFaceAngleYaw=0
if bM~=nil then bM(f)end
end)
if f~=nil then
foes.fxLive[#foes.fxLive+1]=f
foes.fxCount=foes.fxCount+1
end
return f
end
OF.roomGen=OF.roomGen or 0
function foes.fx_ours(f,cO,cP)
if f==nil or cO==nil or cO~=OF.roomGen or cP==nil or f.oBehParams~=cP then return false end
local flags=f.activeFlags
return type(flags)=="number"and flags~=0
end
function foes.floor_at(x,y,z)
if find_floor_height==nil then return y end
local h=find_floor_height(x,y+300,z)
if h==nil or h<-10000 then return y end
return h
end
function foes.mark(x,y,z,cg,c7,ci)
return foes.fx(foes.FX_MARK,foes.FX_MODEL.mark,x,foes.floor_at(x,y,z)+3,z,c7,cg/100,ci)
end
function foes.wave(x,y,z,r0,speed,c8,height,cj)
return foes.fx(foes.FX_WAVE,foes.FX_MODEL.wave,x,y+2,z,c8,height or 1,cj,function(f)
f.oVelY,f.oForwardVel=r0,speed
end)
end
function foes.flame(x,y,z,c9,size,da,blue)
local model=blue and(E_MODEL_BLUE_FLAME or E_MODEL_RED_FLAME)or E_MODEL_RED_FLAME
return foes.fx(foes.FX_FLAME,model,x,y,z,c9,size,0,function(f)f.oVelY=da or 0 end)
end
function foes.dust(o,n,size)
if spawn_mist_particles_variable~=nil then spawn_mist_particles_variable(n or 0,0,size or 30)end
end
function foes.aim(o,db,ck)
local aA=ck.leash or 3000
local keep=foes.mario_of_gi(db.target)
if keep~=nil and foes.alive(keep)then
local dx,dz=keep.pos.x-o.oPosX,keep.pos.z-o.oPosZ
local hx,dM=keep.pos.x-o.oHomeX,keep.pos.z-o.oHomeZ
local d=math.sqrt(dx*dx+dz*dz)
if d<(ck.sight or 1500)*1.3 and hx*hx+dM*dM<aA*aA then return keep,d end
end
local dc,d=foes.nearest(o.oPosX,o.oPosY,o.oPosZ,ck.sight or 1500,function(m)
local dN,dO=m.pos.x-o.oHomeX,m.pos.z-o.oHomeZ
return dN*dN+dO*dO<aA*aA
end)
if dc==nil then
db.target=-1
return nil
end
db.target=foes.gi_of(dc)
return gMarioStates[dc],d
end
function foes.go_home(o,cv,dP)
local dx,dz=o.oHomeX-o.oPosX,o.oHomeZ-o.oPosZ
if dx*dx+dz*dz<120*120 then
foes.stand(o)
if cv.act~=foes.ACT_IDLE then foes.set_act(o,cv,foes.ACT_IDLE)end
return
end
if cv.act~=foes.ACT_WALK then foes.set_act(o,cv,foes.ACT_WALK)end
foes.steer(o,aF(o.oPosX,o.oPosZ,o.oHomeX,o.oHomeZ),dP.walk or 8)
end
function foes.done(ec,dd,clip)
return ec.t>=foes.clip_len(dd,clip)
end
local function df(cQ)return foes.REELS[cQ.rig or cQ.key]end
local function ee(ed,tag)return tostring(ed.act)..(tag or"")end
function foes.ready()return#foes.ORDER>0 end
