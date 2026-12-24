OF=OF or{}
OF.campaths=OF.campaths or{}
local G=OF.campaths
G.VERSION="1"G.MOST_MINE=16
G.MOST_ROOM=4
G.MOST_KEYS=12
G.NAME_MAX=20
G.DENSE=15
G.DUR_MIN,G.DUR_MAX,G.DUR_STEP=0.5,20,0.5
G.DUR_DEFAULT=3
G.MINE_PREFIX="cpath"G.ROOM_PREFIX="cproom"G.PACKET_SET="cpset"G.PACKET_DEL="cpdel"G.PACKET_GO="cpgo"G.PACKET_PLAY="cpplay"G.BOX_HALF,G.BOX_DOWN,G.BOX_UP=400,100,600
local ab=200
local R={{"ofCp1a","ofCp1b"},{"ofCp2a","ofCp2b"},{"ofCp3a","ofCp3b"},{"ofCp4a","ofCp4b"},}G.ROOM_KEYS=R
G.WIRE_CHUNK=ab
G.EASES={"f","s","i","o","l"}G.EASE_NAMES={f="Flow",s="Smooth stop",i="Ease in",o="Ease out",l="Straight"}G.TRIGGERS={"e","b","h","n"}G.TRIGGER_NAMES={e="Entering the level",b="Walking into a box",h="A hotkey",n="Only by hand"}G.HOTKEY_DIRS={"up","right","down","left"}
local aV="0123456789abcdefghijklmnopqrstuvwxyz"
local function bh(n,width)n=math.floor(n)
local out={}for i=width,1,-1 do
local d=n%36
out[i]=string.sub(aV,d+1,d+1)n=n//36
end
return table.concat(out)end
local function aO(text)
local n=tonumber(text,36)return n
end
local function N(v)v=math.floor((tonumber(v)or 0)+0.5)if v<-32768 then v=-32768 elseif v>32767 then v=32767 end
return bh(v+32768,4)end
local function av(text)
local n=aO(text)if n==nil then return nil end
return n-32768
end
function G.clean_name(text)
local s=string.gsub(tostring(text or""),"[^%w %-]","")s=string.gsub(s,"^%s+","")s=string.gsub(s,"%s+$","")s=string.gsub(s,"%s+"," ")return string.sub(s,1,G.NAME_MAX)end
local function P(d)d=tonumber(d)or G.DUR_DEFAULT
if d<G.DUR_MIN then d=G.DUR_MIN elseif d>G.DUR_MAX then d=G.DUR_MAX end
return math.floor(d*10+0.5)/10
end
local al={}for _,e in ipairs(G.EASES)do al[e]=true end
function G.encode(path)
local aw={G.VERSION,G.clean_name(path.name),tostring(math.floor(tonumber(path.level)or 0)),tostring(math.floor(tonumber(path.act)or 0)),tostring(math.floor(tonumber(path.area)or 1)),path.trig=="h"and("h"..tostring(path.dir or 1))or tostring(path.trig or"n"),(path.cut and"c"or"")..(path.visit and"v"or""),}
local box=""if type(path.box)=="table"and#path.box==6 then
local parts={}for i=1,6 do parts[i]=N(path.box[i])end
box=table.concat(parts)end
aw[#aw+1]=box
local keys={}for i,k in ipairs(path.keys or{})do
if i>G.MOST_KEYS then break end
keys[i]=N(k.p[1])..N(k.p[2])..N(k.p[3])..N(k.l[1])..N(k.l[2])..N(k.l[3])..bh(math.floor(P(k.d)*10+0.5),2)..(al[k.e]and k.e or"f")end
aw[#aw+1]=table.concat(keys)return table.concat(aw,"|")end
function G.decode(text)if type(text)~="string"or text==""then return nil end
local v,name,level,bs,area,bl,flags,box,keys=string.match(text,"^(%w+)|([^|]*)|(%d+)|(%d)|(%d)|(%w+)|(%a*)|(%w*)|(%w*)$")if v~=G.VERSION then return nil end
local path={name=name,level=tonumber(level),act=tonumber(bs),area=tonumber(area),cut=string.find(flags,"c",1,true)~=nil,visit=string.find(flags,"v",1,true)~=nil,keys={}}
local t,d=string.match(bl,"^(%a)(%d?)$")if t==nil or G.TRIGGER_NAMES[t]==nil then return nil end
path.trig=t
if t=="h"then
path.dir=tonumber(d)or 1
if path.dir<1 or path.dir>4 then return nil end
end
if#box==24 then
path.box={}for i=1,6 do path.box[i]=av(string.sub(box,i*4-3,i*4))end
elseif#box~=0 then
return nil
end
if#keys%27~=0 or#keys//27>G.MOST_KEYS then return nil end
for i=1,#keys//27 do
local s=string.sub(keys,i*27-26,i*27)
local c={}for j=1,6 do c[j]=av(string.sub(s,j*4-3,j*4))end
local e=string.sub(s,27,27)path.keys[i]={p={c[1],c[2],c[3]},l={c[4],c[5],c[6]},d=(aO(string.sub(s,25,26))or 30)/10,e=al[e]and e or"f"}end
return path
end
function G.times(path)
local out,t={},0
for i,k in ipairs(path.keys or{})do
if i>1 then t=t+P(k.d)end
out[i]=t
end
return out
end
function G.duration(path)
local aP=G.times(path)return aP[#aP]or 0
end
local function ap(path,a7)
local keys={}for i,k in ipairs(path.keys or{})do
keys[i]={t=a7[i],p=k.p,l=k.l,fov=45}end
return{keys=keys}end
function G.sample(path,t,O,base)
local S=OF.studiocam
local keys=path.keys or{}
local n=#keys
if n==0 or S==nil then return nil end
O=O or G.times(path)base=base or ap(path,O)if n==1 or t<=0 then
local k=keys[1]return k.p[1],k.p[2],k.p[3],k.l[1],k.l[2],k.l[3]end
if t>=O[n]then
local k=keys[n]return k.p[1],k.p[2],k.p[3],k.l[1],k.l[2],k.l[3]end
local i=1
while i<n-1 and t>=O[i+1]do i=i+1 end
local a,b=keys[i],keys[i+1]
local h=O[i+1]-O[i]
local u=h>0 and(t-O[i])/h or 1
local e=b.e or"f"if e=="l"then
return a.p[1]+(b.p[1]-a.p[1])*u,a.p[2]+(b.p[2]-a.p[2])*u,a.p[3]+(b.p[3]-a.p[3])*u,a.l[1]+(b.l[1]-a.l[1])*u,a.l[2]+(b.l[2]-a.l[2])*u,a.l[3]+(b.l[3]-a.l[3])*u
end
local w=t
if e=="s"then w=O[i]+h*S.ease("smooth",u)elseif e=="i"then w=O[i]+h*S.ease("in",u)elseif e=="o"then w=O[i]+h*S.ease("out",u)end
local x,y,z,lx,ly,lz=S.sample(base,w)return x,y,z,lx,ly,lz
end
function G.compile(path,id)
local aj=G.times(path)
local base=ap(path,aj)
local total=aj[#aj]or 0
local X,aB={},{}
local step=1/G.DENSE
local n=math.floor(total/step+0.5)for j=0,n do
local t=math.min(total,j*step)
local key=string.format("%.3f",t)if not aB[key]then aB[key]=true;X[#X+1]=t end
end
for _,t in ipairs(aj)do
local key=string.format("%.3f",t)if not aB[key]then aB[key]=true;X[#X+1]=t end
end
table.sort(X)
local keys={}for _,t in ipairs(X)do
local x,y,z,bJ,bK,bL=G.sample(path,t,aj,base)if x~=nil then keys[#keys+1]={t=t,p={x,y,z},l={bJ,bK,bL},fov=45}end
end
return{id=id,keys=keys,finish=path.cut and"cut"or"mario",blend=1,area=path.area,hold=true,bars=true,skip=true,title=path.name,name=path.name}end
G.mine=G.mine or nil
G.room=G.room or{}G.roomText=G.roomText or{}G.rev=G.rev or 0
local function aI()G.rev=G.rev+1 end
function G.load_mine()if G.mine~=nil then return G.mine end
G.mine={}for aJ=1,G.MOST_MINE do
local text=OF.util.stored(G.MINE_PREFIX..aJ,"")
local path=G.decode(text)if path~=nil then path.slot=aJ;G.mine[aJ]=path end
end
return G.mine
end
function G.save_mine(path)
local mine=G.load_mine()
local am=path.slot
if am==nil then
for s=1,G.MOST_MINE do
if mine[s]==nil then am=s break end
end
end
if am==nil then return false,"All your camera path slots are full."end
path.slot=am
mine[am]=path
OF.util.store_soon(G.MINE_PREFIX..am,G.encode(path))aI()return true
end
function G.forget_mine(aK)
local mine=G.load_mine()if mine[aK]==nil then return false end
mine[aK]=nil
OF.util.clear(G.MINE_PREFIX..aK)aI()return true
end
function G.read_room()for ax=1,G.MOST_ROOM do
local text=OF.util.joined(R[ax])if text~=G.roomText[ax]then
G.roomText[ax]=text
local path=G.decode(text)if path~=nil then path.slot=ax;path.room=true end
G.room[ax]=path
aI()end
end
return G.room
end
function G.host_put(ae,text)if not OF.util.is_host()then return false,"Only the host writes the shared paths."end
ae=math.floor(tonumber(ae)or 0)if ae<1 or ae>G.MOST_ROOM then return false,"No such shared path."end
local parts={}if text~=nil then
local path=G.decode(text)if path==nil then return false,"That is not a camera path."end
text=G.encode(path)for i=1,#text,ab do parts[#parts+1]=string.sub(text,i,i+ab-1)end
if#parts>#R[ae]then return false,"That camera path is too long to send."end
OF.util.store_soon(G.ROOM_PREFIX..ae,text)else
OF.util.clear(G.ROOM_PREFIX..ae)end
for i,key in ipairs(R[ae])do
OF.util.publish(key,parts[i])end
G.read_room()return true
end
function G.host_publish_kept()if G.keptOut or not OF.util.is_host()then return 0 end
G.keptOut=true
local n=0
for aW=1,G.MOST_ROOM do
local text=OF.util.stored(G.ROOM_PREFIX..aW,"")if G.decode(text)~=nil and G.host_put(aW,text)then n=n+1 end
end
return n
end
function G.may_room(aC)
local bN,bM=OF.perms,OF.TIER
if not OF.util.asks(bN,"tier")or type(bM)~="table"or bM.MOD==nil then return OF.util.is_host()end
return(bN.tier(aC or 0)or 0)>=bM.MOD
end
function G.plays_here(room)
local a8=OF.groups
if not OF.util.asks(a8,"mine")then return true end
local g=a8.mine()if g==a8.MODE or g==a8.RUN then return false end
if a8.PRACTICE~=nil and g==a8.PRACTICE then return room~=true end
if g~=a8.FREE then return false end
if OF.util.asks(a8,"free_here")and not a8.free_here()then return false end
return true
end
function G.here()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil then return nil end
local aX=0
if OF.util.asks(OF.groups,"content_act")then
aX=OF.groups.content_act(np.currActNum,np.currLevelNum)else
aX=math.floor(tonumber(np.currActNum)or 0)end
return np.currLevelNum,aX,np.currAreaIndex or 1
end
local function ag(path,level,bt)return path~=nil and path.level==level and(path.act==0 or path.act==bt)and#(path.keys or{})>0
end
function G.list_here(all)
local level,bi=G.here()
local out={}if level==nil then return out end
for aY=1,G.MOST_MINE do
local p=G.load_mine()[aY]if p~=nil and p.level==level and(all or ag(p,level,bi))then
if all or G.plays_here(false)then out[#out+1]={id="p"..aY,path=p}end
end
end
G.read_room()for aZ=1,G.MOST_ROOM do
local p=G.room[aZ]if p~=nil and p.level==level and(all or ag(p,level,bi))then
if all or G.plays_here(true)then out[#out+1]={id="r"..aZ,path=p}end
end
end
return out
end
local built={rev=-1,level=nil,act=nil,mine=nil,room=nil,cam=nil,rows=nil}
function G.cam_here()
local level,aE=G.here()if level==nil then return nil end
G.read_room()
local mine,room=G.plays_here(false),G.plays_here(true)
local bO=OF.practice
local il=OF.util.asks(bO,"il_state")and bO.il_state()~=nil
if built.rev==G.rev and built.level==level and built.act==aE and built.mine==mine
and built.room==room and built.il==il then
return built.cam,level,aE
end
built.rev,built.level,built.act,built.mine,built.room,built.il=G.rev,level,aE,mine,room,il
built.rows=nil
local ak={paths={},triggers={},hotkeys={}}if not G.plays_here(false)and not G.plays_here(true)then
built.cam=nil
return nil,level,aE
end
for _,entry in ipairs(G.list_here())do
local p,id=entry.path,entry.id
ak.paths[id]=G.compile(p,id)if p.trig=="e"and ak.intro==nil and not il then ak.intro=id end
if p.trig=="b"and type(p.box)=="table"then
local b=p.box
local area=p.area or 1
ak.triggers[area]=ak.triggers[area]or{}table.insert(ak.triggers[area],{id=id,path=id,when=p.visit and"player"or"each",box={math.min(b[1],b[4]),math.min(b[2],b[5]),math.min(b[3],b[6]),math.max(b[1],b[4]),math.max(b[2],b[5]),math.max(b[3],b[6])}})end
if p.trig=="h"and ak.hotkeys[p.dir or 1]==nil then ak.hotkeys[p.dir or 1]=id end
end
built.cam=ak
return built.cam,level,aE
end
local player=nil
local aF={}
local function az()
local S=OF.studiocam
return S~=nil and type(S.studio_holds)=="function"and S.studio_holds()==true
end
local host={busy=function()if not G.plays_here(false)and not G.plays_here(true)then return true end
local S=OF.studiocam
if S~=nil and type(S.mod_busy)=="function"and S.mod_busy()then return true end
return az()end,hud=function(on)
local S=OF.studiocam
if S~=nil and type(S.mod_hud)=="function"then S.mod_hud(on)end
end,lens=function(on,bu)if OF.modifiers~=nil and type(OF.modifiers.lens_fov)=="function"then
OF.modifiers.lens_fov(on,bu,"campaths")end
end,label=function(button)if OF.util.asks(OF.input,"prompt_label")then
return OF.input.prompt_label(button=="B"and"attack"or button)end
return button
end,send=nil,call=function(name,...)return OF.util.optional(name,nil,...)end,levels=function()
local bj,level,bw=G.cam_here()if bj==nil then return aF end
if built.rows==nil then built.rows={["cp"..tostring(bw)]={level=level,cam=bj}}end
return built.rows
end,}G.host=host
function G.player()if player==nil and OF.studiocam~=nil and type(OF.studiocam.new)=="function"then
player=OF.studiocam.new(host)end
return player
end
function G.driving()return player~=nil and player.driving()end
function G.playing()return player~=nil and player.playing()end
function G.play(path,id)
local bH=G.player()if bH==nil or path==nil or#(path.keys or{})==0 then return false,"Nothing to play."end
if not G.plays_here(path.room==true)then return false,"Camera paths do not play in a round or a run."end
if host.busy()then return false,"Another camera has the picture."end
if bH.playing()then bH.stop()end
id=id or"preview"
local a_=G.cam_here()if a_==nil then return false,"Camera paths do not play here."end
a_.paths[id]=G.compile(path,id)return bH.start(a_,id,false),nil
end
local T=nil
local function ao()
local I=OF.input
if not OF.util.asks(I,"held")or not I.held(R_TRIG or 0x0010)then return nil end
T=T or{U_JPAD or 0x0800,R_JPAD or 0x0100,D_JPAD or 0x0400,L_JPAD or 0x0200}for dir,button in ipairs(T)do
if I.pressed(button)then return dir end
end
return nil
end
function G.tick()if OF.util.is_host()then G.host_publish_kept()end
local bI=G.player()if bI==nil then return end
bI.tick()if bI.playing()then return end
if OF.util.menu_has_screen()then return end
if OF.forge~=nil and OF.forge.open==true then return end
local dir=ao()if dir==nil then return end
local a0=G.cam_here()
local id=a0~=nil and a0.hotkeys[dir]or nil
if id~=nil and not host.busy()then bI.start(a0,id,false)end
end
function G.before_mario(m)if player~=nil then player.before_mario(m)end
end
function G.hud()if player~=nil then player.hud()end
G.draw_box()end
function G.draw_box()
local aT=G.edit
if aT==nil or aT.path==nil or aT.path.trig~="b"or type(aT.path.box)~="table"then return end
local bx=OF.groups
if OF.util.asks(bx,"mine")and(bx.mine()==bx.MODE or bx.mine()==bx.RUN)then return end
if G.playing()then return end
local level=G.here()if level~=aT.path.level then return end
local b=aT.path.box
local x1,y1,z1=math.min(b[1],b[4]),math.min(b[2],b[5]),math.min(b[3],b[6])
local x2,y2,z2=math.max(b[1],b[4]),math.max(b[2],b[5]),math.max(b[3],b[6])
local cx,cz,hx,hz=(x1+x2)/2,(z1+z2)/2,(x2-x1)/2,(z2-z1)/2
local aA={{x=-hx,z=-hz},{x=hx,z=-hz},{x=hx,z=hz},{x=-hx,z=hz}}if not OF.util.asks(OF.util,"world_outline")then return end
OF.util.world_outline({x=cx,y=y1,z=cz},aA,6,120,200,255,200)
OF.util.world_outline({x=cx,y=y2,z=cz},aA,6,120,200,255,200)end
function G.room_put(U,path)if not G.may_room(0)then return false,"Shared paths need the Mod rank."end
if U==nil or U==0 then
G.read_room()for s=1,G.MOST_ROOM do
if G.room[s]==nil then U=s break end
end
if U==nil or U==0 then return false,"All shared path slots are full."end
end
local text=G.encode(path)path.slot,path.room=U,true
if OF.util.is_host()then return G.host_put(U,text),U end
OF.util.send_to_host({ofp=G.PACKET_SET,slot=U,code=text})return true,U
end
function G.room_remove(a1)if not G.may_room(0)then return false,"Shared paths need the Mod rank."end
if OF.util.is_host()then return G.host_put(a1,nil)end
OF.util.send_to_host({ofp=G.PACKET_DEL,slot=a1})return true
end
function G.room_go(a2)if not G.may_room(0)then return false,"Shared paths need the Mod rank."end
if OF.util.is_host()then return G.host_go(a2)end
OF.util.send_to_host({ofp=G.PACKET_GO,slot=a2})return true
end
function G.host_go(aL)if not OF.util.is_host()then return false,"Only the host tells the lobby."end
local path=G.read_room()[aL]if path==nil then return false,"No such shared path."end
OF.util.tell_all({ofp=G.PACKET_PLAY,slot=aL})G.heard_play(aL)return true
end
function G.heard_play(a3)
local path=G.read_room()[a3]if path==nil then return false end
local level,bz=G.here()if not ag(path,level,bz)then return false end
return G.play(path,"r"..tostring(a3))end
local function ah(data)
local aQ=OF.util.asked_by(data)if aQ==nil then return false end
if not G.may_room(aQ)then return OF.packet_refuse(data.ofp,"rank")end
return true
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_SET,{fields={slot="int",code="str"}},function(data)if not OF.util.is_host()or not ah(data)then return end
G.host_put(data.slot,data.code)end)
OF.packet_kind(G.PACKET_DEL,{fields={slot="int"}},function(data)if not OF.util.is_host()or not ah(data)then return end
G.host_put(data.slot,nil)end)
OF.packet_kind(G.PACKET_GO,{fields={slot="int"}},function(data)if not OF.util.is_host()or not ah(data)then return end
G.host_go(data.slot)end)
OF.packet_kind(G.PACKET_PLAY,{fields={slot="int"}},function(data)if not OF.util.from_host_effect(data)then return end
G.heard_play(data.slot)end)end
G.edit=G.edit or nil
G.pendingName=G.pendingName or nil
local function ad()
local s=gLakituState
if s==nil or s.pos==nil or s.focus==nil then return nil end
return{s.pos.x,s.pos.y,s.pos.z},{s.focus.x,s.focus.y,s.focus.z}end
local function ay()
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil then return nil end
return m.pos.x,m.pos.y,m.pos.z
end
function G.commit()
local aU=G.edit
if aU==nil or aU.path==nil then return false end
if aU.path.room then return G.room_put(aU.path.slot,aU.path)end
return G.save_mine(aU.path)end
function G.new_here()
local level,bA,area=G.here()if level==nil then return false,"Nowhere to make a path."end
local mine=G.load_mine()
local free=nil
for s=1,G.MOST_MINE do if mine[s]==nil then free=s break end end
if free==nil then return false,"All your camera path slots are full."end
local n=1
for _,entry in ipairs(G.list_here(true))do if entry.path.level==level then n=n+1 end end
local name=G.clean_name(OF.util.level_name(level).." "..tostring(n))
local path={name=name,level=level,act=bA,area=area,trig="e",keys={}}
local p,l=ad()if p~=nil then path.keys[1]={p=p,l=l,d=G.DUR_DEFAULT,e="f"}end
local ok,why=G.save_mine(path)if not ok then return false,why end
G.edit={path=path,key=#path.keys}return true
end
function G.open(entry)if entry==nil or entry.path==nil then return false end
G.edit={path=entry.path,key=math.min(1,#(entry.path.keys or{}))}return true
end
function G.add_key()
local a9=G.edit
if a9==nil then return false end
local keys=a9.path.keys
if#keys>=G.MOST_KEYS then return false,OF.lang.fill("A path holds @ keyframes.",tostring(G.MOST_KEYS))end
local p,l=ad()if p==nil then return false,"No camera to read."end
local at=math.min(#keys,a9.key or#keys)+1
table.insert(keys,at,{p=p,l=l,d=G.DUR_DEFAULT,e="f"})a9.key=at
return G.commit()end
function G.remove_key()
local ed=G.edit
if ed==nil or ed.key==nil or ed.path.keys[ed.key]==nil then return false end
table.remove(ed.path.keys,ed.key)ed.key=math.max(math.min(ed.key,#ed.path.keys),#ed.path.keys>0 and 1 or 0)return G.commit()end
function G.place_key()
local bn=G.edit
local k=bn~=nil and bn.path.keys[bn.key or 0]or nil
if k==nil then return false end
local p,l=ad()if p==nil then return false,"No camera to read."end
k.p,k.l=p,l
return G.commit()end
function G.shift_key(by)
local aG=G.edit
if aG==nil or aG.path.keys[aG.key or 0]==nil then return false end
local to=aG.key+by
local keys=aG.path.keys
if to<1 or to>#keys then return false end
keys[aG.key],keys[to]=keys[to],keys[aG.key]aG.key=to
return G.commit()end
function G.set_dur(d)
local bo=G.edit
local k=bo~=nil and bo.path.keys[bo.key or 0]or nil
if k==nil then return false end
k.d=P(d)return G.commit()end
function G.step_ease(by)
local bp=G.edit
local k=bp~=nil and bp.path.keys[bp.key or 0]or nil
if k==nil then return false end
local at=1
for i,e in ipairs(G.EASES)do if e==k.e then at=i end end
k.e=G.EASES[((at-1+(by or 1))%#G.EASES)+1]return G.commit()end
function G.step_trigger(by)
local aH=G.edit
if aH==nil then return false end
local at=1
for i,t in ipairs(G.TRIGGERS)do if t==aH.path.trig then at=i end end
aH.path.trig=G.TRIGGERS[((at-1+(by or 1))%#G.TRIGGERS)+1]if aH.path.trig=="b"and aH.path.box==nil then G.box_around_me(true)end
if aH.path.trig=="h"and aH.path.dir==nil then aH.path.dir=1 end
return G.commit()end
function G.box_around_me(ba)
local bB=G.edit
local x,y,z=ay()if bB==nil or x==nil then return false end
bB.path.box={x-G.BOX_HALF,y-G.BOX_DOWN,z-G.BOX_HALF,x+G.BOX_HALF,y+G.BOX_UP,z+G.BOX_HALF}if ba then return true end
return G.commit()end
function G.box_corner(which)
local bq=G.edit
local x,y,z=ay()if bq==nil or x==nil then return false end
if bq.path.box==nil then G.box_around_me(true)end
local b=bq.path.box
if which==1 then b[1],b[2],b[3]=x,y-G.BOX_DOWN,z else b[4],b[5],b[6]=x,y+G.BOX_UP,z end
return G.commit()end
function G.set_dir(dir)
local bC=G.edit
if bC==nil then return false end
bC.path.dir=math.max(1,math.min(4,math.floor(dir)))return G.commit()end
function G.toggle_flag(name)
local a4=G.edit
if a4==nil then return false end
if name=="act"then
local _,bD=G.here()a4.path.act=a4.path.act==0 and(bD or 0)or 0
else
a4.path[name]=not a4.path[name]end
return G.commit()end
function G.toggle_room()
local bb=G.edit
if bb==nil then return false end
local path=bb.path
if not G.may_room(0)then return false,"Shared paths need the Mod rank."end
if path.room then
local br=path.slot
local copy=G.decode(G.encode(path))
local ok,why=G.save_mine(copy)if not ok then return false,why end
G.room_remove(br)bb.path=copy
return true
end
local a5=path.slot
local copy=G.decode(G.encode(path))copy.room=true
local ok,why=G.room_put(0,copy)if not ok then return false,why end
if a5~=nil then G.forget_mine(a5)end
bb.path=copy
return true
end
function G.delete()
local bd=G.edit
if bd==nil then return false end
local ok,why
if bd.path.room then ok,why=G.room_remove(bd.path.slot)else ok,why=G.forget_mine(bd.path.slot)end
G.edit=nil
return ok,why
end
function G.rename(name)
local bE=G.edit
name=G.clean_name(name)if bE==nil or name==""then return false,"Say the name first: /campath [name]"end
bE.path.name=name
G.pendingName=nil
return G.commit()end
function G.chat(bF)
local name=G.clean_name(bF)if name==""then
OF.util.chat(OF.lang.t("Say a name: /campath [name], then rename it on Forge > Camera paths."),"warn")return true
end
G.pendingName=name
if G.edit~=nil then
OF.util.report(G.rename(name))
OF.util.chat(OF.lang.fill("The camera path is called @ now.",name))else
OF.util.chat(OF.lang.fill("The next camera path you open is called @.",name))end
return true
end
hook_chat_command("campath","- name the camera path open on Forge > Camera paths",function(bG)return G.chat(bG)end)
local function aM(i,n)return OF.lang.fill("@ of @",tostring(i),tostring(n))end
function G.camera_door(panel,rows)
local n=#G.list_here(true)table.insert(rows,panel.with_help(panel.with_right(panel.row(OF.lang.t("Camera paths..."),255,255,255,function()panel.go("campaths")end),n>0 and tostring(n)or""),
OF.lang.t("camera flights for this level: on entry, in a box, on a hotkey")))return 1
end
function G.list_page(panel)
local rows={}G.edit=nil
local level,aR=G.here()if level==nil then
table.insert(rows,panel.label_row(OF.lang.t("Nowhere to make a path.")))table.insert(rows,panel.back_row())return rows
end
local where=OF.util.level_name(level)if aR~=nil and aR>0 then where=OF.lang.fill("@, act @",where,tostring(aR))end
table.insert(rows,panel.label_row(where))if not G.plays_here(false)then
table.insert(rows,panel.label_row(OF.lang.t("Camera paths do not play in a round or a run.")))end
table.insert(rows,panel.with_help(panel.row(OF.lang.t("New path from the camera here..."),255,255,255,function()
local ok,why=G.new_here()
OF.util.report(ok,why)if ok then panel.go("campath")end
end),
OF.lang.t("its first keyframe is where the camera is now; only you see it")))table.insert(rows,panel.label_row(OF.lang.t("R and a D-pad direction plays a hotkey path.")))
local list=G.list_here(true)if#list>0 then table.insert(rows,panel.header_row(OF.lang.t("Paths in this level")))end
for _,entry in ipairs(list)do
local p=entry.path
local aS=p.room and OF.lang.t("everyone")or OF.lang.t("only you")if p.act~=0 and p.act~=aR then aS=OF.lang.fill("act @",tostring(p.act))end
local label=OF.lang.fill("@...",p.name~=""and p.name or OF.lang.t("A path"))table.insert(rows,panel.with_help(panel.with_right(panel.row(label,255,255,255,function()G.open(entry)panel.go("campath")end),aS),
OF.lang.t(G.TRIGGER_NAMES[p.trig]or"")))end
table.insert(rows,panel.back_row())return rows
end
function G.edit_page(panel)
local rows={}
local aN=G.edit
if aN==nil or aN.path==nil then
table.insert(rows,panel.label_row(OF.lang.t("No path is open.")))table.insert(rows,panel.back_row())return rows
end
local path=aN.path
local aa=not path.room or G.may_room(0)
local function J(text,help,fn)if not aa then return nil end
return panel.with_help(panel.row(OF.lang.t(text),255,255,255,function()
OF.util.report(fn())panel.rebuild()end),OF.lang.t(help))end
local function add(r)if r~=nil then table.insert(rows,r)end end
local function ai(r,bf)if r~=nil then table.insert(rows,panel.with_right(r,bf))end end
table.insert(rows,panel.with_right(panel.label_row(path.name~=""and path.name or OF.lang.t("A path")),
OF.lang.fill("@ s",string.format("%.1f",G.duration(path)))))
local aD=G.clean_name(G.pendingName or"")if not aa then
add(panel.label_row(OF.lang.t("Only a Mod rank changes a shared path.")))elseif aD~=""and aD~=path.name then
add(J(OF.lang.fill("Rename to @",aD),"the name you said last in chat",
function()return G.rename(aD)end))else
table.insert(rows,panel.label_row(OF.lang.t("Say /campath and a name in chat to rename it")))end
table.insert(rows,panel.with_help(panel.row(OF.lang.t("Preview"),255,255,255,function()
local ok,why=G.play(path,"preview")
OF.util.report(ok,why)if ok then panel.close()end
end),OF.lang.t("plays it for you now; B skips")))
local keys=path.keys
table.insert(rows,panel.header_row(OF.lang.t("Keyframes")))add(J("Add a keyframe from the camera","after the selected one, where the camera is now",
function()return G.add_key()end))if#keys>0 then
local aq=math.max(1,math.min(aN.key or 1,#keys))aN.key=aq
table.insert(rows,panel.with_help(panel.with_slider(panel.with_right(panel.row(OF.lang.t("Selected keyframe"),255,255,255,function()aN.key=aq%#keys+1
panel.rebuild()end),aM(aq,#keys)),aq-1,math.max(1,#keys-1),function(wanted)aN.key=math.max(1,math.min(#keys,wanted+1))panel.rebuild()end),
OF.lang.t("the one the rows below change")))add(J("Move it to the camera here","its place and its look become the camera's now",
function()return G.place_key()end))if aq>1 then
add(J("Move it earlier","it swaps with the keyframe before it",
function()return G.shift_key(-1)end))end
if aq<#keys then
add(J("Move it later","it swaps with the keyframe after it",
function()return G.shift_key(1)end))end
if aq>1 then
local k=keys[aq]
local bg=math.floor((G.DUR_MAX-G.DUR_MIN)/G.DUR_STEP+0.5)
local at=math.floor((P(k.d)-G.DUR_MIN)/G.DUR_STEP+0.5)
local a6=OF.lang.fill("@ s",string.format("%.1f",P(k.d)))if aa then
add(panel.with_help(panel.with_slider(panel.with_right(panel.row(OF.lang.t("Time to it"),255,255,255,function()
OF.util.report(G.set_dur(k.d+G.DUR_STEP>G.DUR_MAX and G.DUR_MIN or k.d+G.DUR_STEP))panel.rebuild()end),a6),at,bg,function(wanted)
OF.util.report(G.set_dur(G.DUR_MIN+wanted*G.DUR_STEP))panel.rebuild()end),
OF.lang.t("seconds from the keyframe before")))else
add(panel.with_right(panel.label_row(OF.lang.t("Time to it")),a6))end
ai(J("Ease into it","flow runs on through it; the others ease or go straight",
function()return G.step_ease(1)end),OF.lang.t(G.EASE_NAMES[k.e]or"Flow"))end
add(J("Remove it","the keyframe goes; the path keeps the others",
function()return G.remove_key()end))end
table.insert(rows,panel.header_row(OF.lang.t("When it plays")))if aa then
ai(J("Starts on","entering the level, a box, a hotkey, or only by hand",
function()return G.step_trigger(1)end),OF.lang.t(G.TRIGGER_NAMES[path.trig]or""))else
add(panel.with_right(panel.label_row(OF.lang.t("Starts on")),OF.lang.t(G.TRIGGER_NAMES[path.trig]or"")))end
if path.trig=="b"then
add(J("Box around me","a box round where Mario stands; it is drawn while this path is open",
function()return G.box_around_me()end))add(J("First corner where I stand","one corner of the box at Mario's feet",
function()return G.box_corner(1)end))add(J("Second corner where I stand","the opposite corner, a little over Mario's head",
function()return G.box_corner(2)end))add(J(path.visit and"Once a visit"or"Every time it is entered","once each time you walk in, or once until you leave the level",
function()return G.toggle_flag("visit")end))elseif path.trig=="h"then
local dir=path.dir or 1
ai(J("Hotkey","hold R and press this D-pad direction",
function()return G.set_dir(dir%4+1)end),OF.lang.fill("R + D-pad @",OF.lang.t(G.HOTKEY_DIRS[dir])))end
add(J(path.act==0 and"Every act"or OF.lang.fill("Act @ only",tostring(path.act)),"plays in this act only, or in every act of the level",function()return G.toggle_flag("act")end))add(J(path.cut and"Cut back at the end"or"Glide behind Mario at the end","how the game's camera takes over when it ends",function()return G.toggle_flag("cut")end))table.insert(rows,panel.header_row(OF.lang.t("Who sees it")))if G.may_room(0)then
table.insert(rows,panel.with_help(panel.row(panel.tick(path.room==true,
OF.lang.t("Everyone in this level")),255,255,255,function()
OF.util.report(G.toggle_room())panel.rebuild()end),OF.lang.t("plays for every player here in FREE; off, it plays for you alone")))if path.room then
table.insert(rows,panel.with_help(panel.row(OF.lang.t("Play it for everyone now"),255,255,255,
function()
OF.util.report(G.room_go(path.slot))panel.close()end),OF.lang.t("everybody in this level sees it once, now")))end
else
table.insert(rows,panel.label_row(OF.lang.t(path.room and"Everyone in this level sees it."or"Only you see it. Shared paths need the Mod rank.")))end
local bk=aa and panel.confirm_row~=nil
and panel.confirm_row("campathgone",OF.lang.t("Delete this path"),255,200,140,function()
OF.util.report(G.delete())panel.back()end)or nil
if bk~=nil then table.insert(rows,panel.with_help(bk,OF.lang.t("the path and its keyframes go")))end
table.insert(rows,panel.back_row())return rows
end
function G.ready()return true end
