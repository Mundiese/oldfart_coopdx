OF=OF or{}
OF.trapline=OF.trapline or{}
local G=OF.trapline
local floor,aM,min,aj,ea=math.floor,math.max,math.min,math.abs,math.sqrt
local aK,aL,pi=math.sin,math.cos,math.pi
local K={}
G.K=K
K.ROLE_RUN,K.ROLE_OUT,K.ROLE_HOME="runner","out","home"
K.AT_KEY="ofM_TlAt"
K.STATE_KEY="ofM_TlS"
K.CRATE_KEY="ofM_TlB"
K.POINTS_KEY="ofM_TlG"
K.REPORT_KEY="ofM_TlR"
K.DONE_KEY="ofM_TlF"
K.ME_KEY="ofTlMe"
K.PIECE_KEYS={"ofM_TlP1","ofM_TlP2","ofM_TlP3","ofM_TlP4","ofM_TlP5","ofM_TlP6","ofM_TlP7","ofM_TlP8","ofM_TlP9",
"ofM_TlPa","ofM_TlPb"}
K.PER_KEY=18
K.PIECE_W=13
K.MAX_PIECES=192
K.PACKET_PICK,K.PACKET_PUT,K.PACKET_CURSOR="tlK","tlL","tlC"
K.CAM_KEY="trapline"
K.CAM_SPEEDS={0.3,0.3,0.8,0.3}
K.MAPS=OF.PARTY_ARENAS or{"bowser1","bowser2","bowser3","the_plate"}
K.PICK_S,K.READY_S,K.SCORE_S=8,3,6
K.EARLY_S=1
K.PLACE_S={mid=20,short=15,long=30}
K.RUN_S={mid=60,short=45,long=90}
K.COURSE={mid=4200,short=3200,long=5400}
K.ROOM=0.6
K.OVERLAP=30
K.SNAP=50
K.SNAP_DOWN=320
K.RISE=520
K.HZ=30
K.PTS={goal=10,first=2,solo=6,trap=2,comeback=8}
K.AWARDS={"goal","first","solo","trap","comeback"}
K.AWARD_NAME={goal="Home",first="First",solo="Solo",trap="Traps",comeback="Comeback"}
K.AWARD_TONE={goal="good",first="gold",solo="runner",trap="bad",comeback="blue"}
K.CELL_W=1+#K.AWARDS
K.COMEBACK_MISSES=2
K.START_KEEP,K.GOAL_KEEP=320,260
K.FIELD_SIDE,K.FIELD_BEHIND,K.FIELD_PAST=2400,500,700
K.BELOW_MOST,K.ABOVE_MOST=1400,1600
K.OUT_BELOW=1300
K.BOMB_REACH=450
K.GOAL_SLACK=40
K.GOAL_UP=420
K.BASE_EVERY=700
K.BASE_HALF,K.BASE_THICK=260,60
K.GOAL_HALF=330
K.BASE_LOOK,K.GOAL_LOOK="blkcastlegrey","blkgoldplate"
local bE=200
local d6="breakable_box_seg8_collision_08012D70"
K.FORGE_BIG=1.5
K.PARTS={
{ch="a",key="stone",name="Stone block",kind="p",look="brick",r=200,mat="blksbgrey",
brick={400,200,400},tall=200,blurb="a plain stone platform"},
{ch="b",key="ice",name="Ice block",kind="p",look="forge",forge="feice",r=150,
scale=K.FORGE_BIG,tall=bE*K.FORGE_BIG,blurb="slippery to stand on"},
{ch="c",key="beat",name="Beat block",kind="p",look="forge",forge="fjbeat",r=150,
scale=K.FORGE_BIG,tall=bE*K.FORGE_BIG,byYaw={0,1},
blurb="blinks, then switches on and off - B picks violet or amber"},
{ch="d",key="flip",name="Flip tile",kind="p",look="forge",forge="flippanel",r=200,
tall=30,foot=15,byYaw={3,4},quarter=true,
blurb="red and blue swap on every jump - B picks the colour"},
{ch="e",key="spring",name="Spring",kind="p",look="forge",forge="fjspring",byte=0,r=110,
tall=200,blurb="bounces a runner high"},
{ch="f",key="sidespring",name="Sideways spring",kind="p",look="forge",forge="fjspring",
byte=2,r=110,tall=200,blurb="throws a runner away from its cap - B turns it"},
{ch="g",key="quicksand",name="Quicksand block",kind="t",look="forge",forge="fesandx",byte=3,
r=150,scale=K.FORGE_BIG,tall=bE*K.FORGE_BIG,instant=true,
blurb="looks like a platform - one step and it swallows you"},
{ch="h",key="spikeblock",name="Spike block",kind="t",look="forge",forge="fespike",r=110,
tall=200,reach=260,blurb="hurts whoever touches it, from any side"},
{ch="i",key="thwomp",name="Thwomp",kind="t",look="thwomp",r=170,tall=330,reach=0,
blurb="hangs where you set it and slams down onto what is under it"},
{ch="k",key="firebar",name="Turning flame",kind="t",look="firebar",r=170,tall=205,
blurb="two bars of fire turning round a block"},
{ch="l",key="spikeball",name="Spike ball",kind="t",look="forge",forge="fhspike",r=120,
tall=200,reach=1100,blurb="a spiked ball on a chain, swinging - jumping on it does not help"},
{ch="n",key="bomb",name="Wrecking bomb",kind="s",look="bomb",r=0,
blurb="clears every piece near where it lands"},
{ch="r",key="firespitter",name="Fire spitter",kind="t",look="enemy",forge="firespitter",r=130,
tall=200,blurb="spits fire at whoever comes near"},
{ch="u",key="bobomb",name="Bob-omb",kind="t",look="enemy",forge="bobomb",anims="bobomb_seg8_anims_0802396C",r=130,
tall=200,blurb="chases whoever comes near and blows up"},
{ch="v",key="chuckya",name="Chuckya",kind="t",look="enemy",forge="chuckya",anims="chuckya_seg8_anims_0800C070",r=170,
tall=200,blurb="grabs whoever comes near and throws them"},
{ch="w",key="amp",name="Amp",kind="t",look="enemy",forge="amp",anims="amp_seg8_anims_08004034",r=160,
tall=200,air=true,blurb="an electric ball circling where it is set"},
{ch="x",key="bully",name="Bully",kind="t",look="enemy",forge="bully",anims="bully_seg5_anims_0500470C",r=150,
tall=200,blurb="charges and shoves whoever comes near"},
{ch="y",key="heaveho",name="Heave-Ho",kind="t",look="enemy",forge="heaveho",anims="heave_ho_seg5_anims_0501534C",r=190,
tall=200,blurb="flings whoever stands on its hands"},
}
K.BY_CH,K.BY_KEY={},{}
for i,p in ipairs(K.PARTS)do
p.index=i
K.BY_CH[p.ch]=p
K.BY_KEY[p.key]=p
end
K.KIND_TONE={p="runner",t="bad",s="gold"}
K.KIND_WORD={p="Platform",t="Trap",s="Special"}
K.CRUSH={period=150,up=60,fall=10,down=40,half=150,tall=330,hover=420,most=2400,
head=150}
K.BAR={n=4,first=200,gap=150,speed=0x100,high=100,reach=80,block=205}
K.ENEMY={reach=650,floor=300}
K.FOOTING={thick=20}
local function bh(n,w)return OF.mgkit.to36(n,w)end
local function aC(t)return OF.mgkit.from36(t)end
local function ak(v,lo,hi)if v<lo then return lo end if v>hi then return hi end return v end
local function J()
return floor(tonumber(OF.util.optional("get_network_area_timer",0))or 0)
end
G.now_frame=J
local function N()
local eN=gNetworkPlayers[0]
return eN~=nil and eN.globalIndex or 0
end
local function ay(a,b,eb)return OF.mgkit.seeded01(a,b,eb)end
local function ap(dg)return((dg or 0)%8)*0x2000 end
local function dh(di)return((di or 0)%8)*pi/4 end
local function O(g)
local eO=OF.util.local_from_global(g)
local ec=eO~=nil and gNetworkPlayers[eO]or nil
if ec==nil or not ec.connected then return nil end
return ec.name
end
local a4,bF=nil,nil
function G.field()
local at=gGlobalSyncTable[K.AT_KEY]
if type(at)~="string"then return nil end
if at==bF then return a4 end
local key,lv,ar,yaw,fp,fq,fs,gx,gy,gz,seed,target=string.match(at,
"^(%S+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%d+)$")
if key==nil then return nil end
local f={key=key,level=tonumber(lv),area=tonumber(ar),yaw=tonumber(yaw),
sx=tonumber(fp),sy=tonumber(fq),sz=tonumber(fs),
gx=tonumber(gx),gy=tonumber(gy),gz=tonumber(gz),seed=tonumber(seed),target=tonumber(target),
text=at}
local a=f.yaw*pi/0x8000
f.fx,f.fz=aK(a),aL(a)
f.len=ea((f.gx-f.sx)^2+(f.gz-f.sz)^2)
a4,bF=f,at
return f
end
function G.here_ok(b9)
local f=G.field()
local ed=gNetworkPlayers[b9 or 0]
return f~=nil and ed~=nil and ed.currLevelNum==f.level and ed.currAreaIndex==f.area
end
local aF,bG=nil,nil
function G.state()
local s=gGlobalSyncTable[K.STATE_KEY]
if type(s)~="string"then return nil end
if s==bG then return aF end
local run,phase,dQ,mark,ee=string.match(s,"^(%d+) (%a) (%-?%d+) (%-?%d+) ([01]+)$")
if run==nil then return nil end
aF={run=tonumber(run),phase=phase,endAt=tonumber(dQ),mark=tonumber(mark),
mask=ee,text=s}
bG=s
return aF
end
function G.runs(eP,g)
if eP==nil or g==nil then return false end
return eP.mask:sub(g+1,g+1)=="1"
end
function G.target()
local f=G.field()
return(f~=nil and f.target)or OF.gamemodes.target_for("trapline")or 50
end
function G.left(eQ)
if eQ==nil then return 0 end
return aM(0,math.ceil((eQ.endAt-J())/K.HZ))
end
local a5,bH=nil,nil
function G.crate()
local s=gGlobalSyncTable[K.CRATE_KEY]
if type(s)~="string"then return nil end
if s==bH then return a5 end
local run,ca=string.match(s,"^(%d+):(.*)$")
if run==nil then return nil end
local c={run=tonumber(run),slots={}}
for i=1,#ca-2,3 do
local part=K.BY_CH[ca:sub(i,i)]
local h=ca:sub(i+1,i+1)
c.slots[#c.slots+1]={part=part,holder=h~="-"and aC(h)or nil,state=ca:sub(i+2,i+2)}
end
a5,bH=c,s
return c
end
function G.pack_crate(c)
local out={tostring(c.run),":"}
for _,sl in ipairs(c.slots)do
out[#out+1]=sl.part.ch..(sl.holder~=nil and bh(sl.holder,1)or"-")..(sl.state or"-")
end
return table.concat(out)
end
function G.held_by(c,g)
if c==nil then return nil end
for i,sl in ipairs(c.slots)do
if sl.holder==g then return sl,i end
end
return nil
end
local al,bt={},{}
local aD=23328
function G.decode_piece(f,text,n)
local part=K.BY_CH[text:sub(1,1)]
local p={n=n,gone=text:sub(1,1)==".",part=part,
x=f.sx+aC(text:sub(2,4))-aD,y=f.sy+aC(text:sub(5,7))-aD,
z=f.sz+aC(text:sub(8,10))-aD,yaw=tonumber(text:sub(11,11))or 0,
owner=aC(text:sub(12,12))}
if p.gone then p.part=K.BY_CH[text:sub(13,13)]end
return p
end
function G.encode_piece(f,p)
local ft=p.gone and"."or p.part.ch
local text=ft..bh(floor(p.x-f.sx+aD+0.5),3)..bh(floor(p.y-f.sy+aD+0.5),3)
..bh(floor(p.z-f.sz+aD+0.5),3)..tostring((p.yaw or 0)%8)..bh(p.owner or 0,1)
return text..(p.gone and p.part.ch or"-")
end
function G.pieces()
local f=G.field()
local out={}
if f==nil then return out end
for k,key in ipairs(K.PIECE_KEYS)do
local s=gGlobalSyncTable[key]
if type(s)=="string"and#s>0 then
if bt[k]~=s or al[k]==nil or al[k].f~=f then
local list,i={f=f},0
for at=1,#s-K.PIECE_W+1,K.PIECE_W do
i=i+1
list[#list+1]=G.decode_piece(f,s:sub(at,at+K.PIECE_W-1),(k-1)*K.PER_KEY+i)
end
al[k],bt[k]=list,s
end
for _,p in ipairs(al[k])do out[#out+1]=p end
end
end
return out
end
function G.points_g(g)
local s=gGlobalSyncTable[K.POINTS_KEY]
if type(s)~="string"or g==nil then return 0 end
return aC(s:sub(g*2+1,g*2+2))
end
function G.points_of(cb)
local eR=gNetworkPlayers[cb]
return eR~=nil and G.points_g(eR.globalIndex)or 0
end
local a_,bu=nil,nil
function G.report()
local s=gGlobalSyncTable[K.REPORT_KEY]
if type(s)~="string"then return nil end
if s==bu then return a_ end
local run,dj,ef=string.match(s,"^(%d+) (%a)(.*)$")
if run==nil then return nil end
local r={run=tonumber(run),verdict=dj,rows={}}
for g=0,15 do
local cc=ef:sub(g*K.CELL_W+1,g*K.CELL_W+K.CELL_W)
if#cc==K.CELL_W and cc:sub(1,1)~="-"then
local row={res=cc:sub(1,1),total=0}
for i,eg in ipairs(K.AWARDS)do
row[eg]=tonumber(cc:sub(i+1,i+1))or 0
row.total=row.total+row[eg]*K.PTS[eg]
end
r.rows[g]=row
end
end
a_,bu=r,s
return r
end
function G.me_of(cd)
local row=gPlayerSyncTable[cd]
local s=row~=nil and row[K.ME_KEY]or nil
if type(s)~="string"then return nil end
local run,eS,piece,frame=string.match(s,"^(%d+) (%a) (%d+) (%-?%d+) %d$")
if run==nil then return nil end
return{run=tonumber(run),res=eS,piece=tonumber(piece),frame=tonumber(frame)}
end
function G.course_point(f,c4,dq,up)
return f.sx+f.fx*c4+f.fz*dq,f.sy+(up or 0),f.sz+f.fz*c4-f.fx*dq
end
function G.course_frame(f,x,y,z)
local dx,dz=x-f.sx,z-f.sz
return dx*f.fx+dz*f.fz,dx*f.fz-dz*f.fx,y-f.sy
end
function G.base_plates(f)
local out={}
local n=aM(3,floor(f.len/K.BASE_EVERY+0.5)-1)
for i=1,n do
local at=(i-0.05)/(n+0.9)
local dr=(ay(f.seed,i,31)-0.5)*300
local eh=(i%2==1 and 1 or-1)*(140+ay(f.seed,i,47)*220)
local x,y,z=G.course_point(f,f.len*at+dr,eh,(f.gy-f.sy)*at)
out[i]={x=x,y=y,z=z}
end
return out
end
function G.start_spot(f,g)
local row,col=floor((g or 0)/8),(g or 0)%8
local x,_,z=G.course_point(f,-180-row*170,(col-3.5)*120,0)
return x,f.sy,z
end
local aB={}
function G.thwomp_depth(p,t,step)
local C=K.CRUSH
local dt=floor((t+p.n*37)/C.period)
local cP=aB[p.n]
if cP~=nil and(cP.slam==dt or step~="up")then return cP.depth end
if step~="up"then return C.hover end
local dR=OF.util.optional("find_floor_height",nil,p.x,p.y-20,p.z)
local ce=C.hover
if type(dR)=="number"and dR>-10000 and p.y-dR<=C.most then ce=aM(0,p.y-dR)end
aB[p.n]={slam=dt,depth=ce}
return ce
end
function G.thwomp_forget()aB={}end
function G.thwomp_drop(p,t)
local C=K.CRUSH
local ph=(t+p.n*37)%C.period
if ph<C.up then
G.thwomp_depth(p,t,"up")
return 0,"up",ph
end
local cf=G.thwomp_depth(p,t,"fall")
ph=ph-C.up
if ph<C.fall then local k=(ph+1)/C.fall return cf*k*k,"fall",ph end
ph=ph-C.fall
if ph<C.down then return cf,"down",ph end
ph=ph-C.down
return cf*(1-ph/(C.period-C.up-C.fall-C.down)),"rise",ph
end
function G.bar_angle(p,t)
local dir=(p.n%2==0)and 1 or-1
return((t*K.BAR.speed*dir)+ap(p.yaw))%0x10000
end
local function cI(eT,eU,ei,ej,fu,fv)
local vx,vz=fu-ei,fv-ej
local l2=vx*vx+vz*vz
local k=l2>0 and ak(((eT-ei)*vx+(eU-ej)*vz)/l2,0,1)or 0
local fw,fB=ei+vx*k,ej+vz*k
return(eT-fw)^2+(eU-fB)^2
end
function G.hazard(p,t,x,y,z)
local key=p.part.key
local eV=y+80
if key=="thwomp"then
local ek,step=G.thwomp_drop(p,t)
if step~="fall"and step~="down"then return nil end
local C=K.CRUSH
local a=dh(p.yaw)
local dx,dz=x-p.x,z-p.z
local u,v=dx*aL(a)-dz*aK(a),dx*aK(a)+dz*aL(a)
if aj(u)>=C.half+20 or aj(v)>=C.half+20 then return nil end
local bottom=p.y-ek
if step=="fall"and y<bottom and y+C.head>bottom then return"Crushed"end
if step=="down"and y>=bottom-40 and y<bottom+C.tall-80 then return"Crushed"end
elseif key=="firebar"then
local B=K.BAR
if aj(eV-(p.y+B.high))>100 then return nil end
local a=G.bar_angle(p,t)*pi/0x8000
for el=0,1 do
local dS=a+el*pi
local fC,fD=p.x+aK(dS)*(B.first-40),p.z+aL(dS)*(B.first-40)
local bI=B.first+(B.n-1)*B.gap+40
local fE,fF=p.x+aK(dS)*bI,p.z+aL(dS)*bI
if cI(x,z,fC,fD,fE,fF)<B.reach^2 then return"Burnt"end
end
end
return nil
end
function G.snap(v,step)return floor(v/step+0.5)*step end
function G.stand_at(part,x,y,z)
x,z=G.snap(x,K.SNAP),G.snap(z,K.SNAP)
if part.look=="bomb"then return x,y,z end
local du=OF.util.optional("find_floor_height",nil,x,y+60,z)
local near=type(du)=="number"and du>-10000 and du>=y-K.SNAP_DOWN
if part.look=="thwomp"then
if near then return x,du+K.CRUSH.hover,z end
return x,G.snap(y,10),z
end
if near and not part.air then return x,du,z end
return x,G.snap(y,10),z
end
function G.verdict(f,part,x,y,z,pieces,dv)
if f==nil or part==nil then return false,"No course"end
local c5,eo,up=G.course_frame(f,x,y,z)
if c5<-K.FIELD_BEHIND or c5>f.len+K.FIELD_PAST or aj(eo)>K.FIELD_SIDE then
return false,"Outside the course"
end
if up<-K.BELOW_MOST then return false,"Too far below the start"end
if up>(f.gy-f.sy)+K.ABOVE_MOST then return false,"Too high"end
if(x-f.sx)^2+(z-f.sz)^2<K.START_KEEP^2 and aj(up)<600 then
return false,"Too close to the start"
end
if aj(x-f.gx)<K.GOAL_HALF+part.r*0.5 and aj(z-f.gz)<K.GOAL_HALF+part.r*0.5
and y<f.gy+K.GOAL_UP and y+(part.tall or 200)>f.gy-40
and(x-f.gx)^2+(z-f.gz)^2<(K.GOAL_KEEP+part.r)^2 then
return false,"Too close to the flag"
end
if part.key=="bomb"then return true,nil end
local eW,eX=G.span(part,y)
for _,p in ipairs(pieces or{})do
if not p.gone and p~=dv and p.part~=nil and p.part.r>0 then
local d=(part.r+p.part.r)*K.ROOM
local eY,eZ=G.span(p.part,p.y)
if(x-p.x)^2+(z-p.z)^2<d*d and eW<eZ-K.OVERLAP and eY<eX-K.OVERLAP then
return false,"In the way of another part"
end
end
end
for _,b in ipairs(G.base_plates(f))do
if aj(x-b.x)<K.BASE_HALF+part.r*K.ROOM and aj(z-b.z)<K.BASE_HALF+part.r*K.ROOM
and eW<b.y-K.OVERLAP and b.y-K.BASE_THICK<eX-K.OVERLAP then
return false,"In the way of a base plate"
end
end
return true,nil
end
function G.span(part,y)
if part.look=="thwomp"then return y,y+K.CRUSH.tall end
return y,y+(part.tall or 120)
end
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local bi=setmetatable({},{__mode="k"})
local cg=setmetatable({},{__mode="k"})
local function ch(o)
local p=bi[o]
if p~=nil and not p.moving and o.collisionData~=nil then
cg[o]=OF.util.optional("load_static_object_collision",nil)
end
end
local function ci(o)
local p=bi[o]
if p==nil then return end
if p.part.look=="thwomp"then
local t=J()
local ep,step,fG=G.thwomp_drop(p,t)
local dT=(step=="up"and fG>K.CRUSH.up-20)and((t%2)*2-1)*4 or 0
o.oPosX,o.oPosY=p.x+dT,p.y-ep
end
if o.collisionData~=nil and p.moving then OF.util.optional("load_object_collision_model",nil)end
end
G.PIECE_BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,ch,ci,"of trapline piece")
local built={}
local aG=nil
local ah,aH={},nil
local aS=nil
local aI={}
local function cJ(o)
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function aa(p,model,x,y,z,yaw,mesh,scale)
if G.PIECE_BHV==nil or model==nil then return nil end
local data=_G["gGlobalObjectCollisionData"]
local o=OF.slots.spawn_non_sync(G.PIECE_BHV,model,x,y,z,function(n)
n.oFaceAngleYaw,n.oMoveAngleYaw=yaw or 0,yaw or 0
if mesh~=nil and data~=nil then
n.collisionData=data[mesh]
n.oCollisionDistance=4000
end
end)
if o==nil then return nil end
if type(scale)=="table"then
OF.util.optional("obj_scale_xyz",nil,o,scale[1],scale[2],scale[3])
else
OF.util.optional("obj_scale",nil,o,scale or 1)
end
o.oDrawingDistance=20000
return o
end
local function a0(entry)
if entry==nil then return end
if entry.enemy~=nil then cJ(entry.enemy)entry.enemy=nil end
for _,o in ipairs(entry.objs or{})do
local h=cg[o]
if h~=nil then OF.util.optional("remove_static_object_collision",nil,h)cg[o]=nil end
cJ(o)
end
end
function G.forge_row(part,cQ)
if part==nil or part.forge==nil then return nil end
local row=OF.util.asks(OF.spawner,"find")and OF.spawner.find(part.forge)or nil
if row==nil or row.bhv==nil then return nil end
local byte=part.byte
if part.byYaw~=nil then byte=part.byYaw[((cQ or 0)%2)+1]end
local model=row.model
for _,v in ipairs(row.variants or{})do
if byte~=nil and v.value==byte and v.model~=nil then model=v.model end
end
local cK=part.quarter and(floor((cQ or 0)/2)%4)*0x4000 or ap(cQ)
if part.byYaw~=nil and not part.quarter then cK=0 end
return row,model,byte,cK
end
function G.spawn_forge(p)
local part=p.part
local row,model,byte,cL=G.forge_row(part,p.yaw)
if row==nil or OF.slots==nil then return nil end
local y=p.y+(part.foot or 0)
local o=OF.slots.spawn_non_sync(row.bhv,model or E_MODEL_NONE,p.x,y,p.z,function(n)
n.oFaceAngleYaw,n.oMoveAngleYaw=cL,cL
n.oHomeX,n.oHomeY,n.oHomeZ=p.x,y,p.z
if byte~=nil then
n.oBehParams2ndByte=byte
n.oBehParams=(byte&0xFF)<<16
end
if OF.util.asks(OF.spawner,"local_adopt")then OF.spawner.local_adopt(n,row.bhv)end
end)
if o==nil then return nil end
if part.scale~=nil then OF.util.optional("obj_scale",nil,o,part.scale)end
o.oDrawingDistance=20000
return o
end
function G.spawn_enemy(p)
local row=OF.util.asks(OF.spawner,"find")and OF.spawner.find(p.part.forge)or nil
if row==nil or row.bhv==nil or OF.slots==nil then return nil end
local yaw=ap(p.yaw)
local o=OF.slots.spawn_non_sync(row.bhv,row.model or E_MODEL_NONE,p.x,p.y,p.z,function(n)
n.oFaceAngleYaw,n.oMoveAngleYaw=yaw,yaw
n.oHomeX,n.oHomeY,n.oHomeZ=p.x,p.y,p.z
if row.params~=nil then n.oBehParams=row.params end
end)
if o~=nil then o.oDrawingDistance=20000 end
return o
end
function G.built_now()return built end
local bJ={near=900,period=70,speed=40,lift=20}
function G.spit_fire(p,o)
local m=gMarioStates[0]
if m==nil or OF.slots==nil or id_bhvBouncingFireballFlame==nil then return end
local t=J()
if(t+p.n*17)%bJ.period~=0 then return end
if o.oAction~=0 then return end
local dx,dz=m.pos.x-p.x,m.pos.z-p.z
if dx*dx+dz*dz>bJ.near*bJ.near or math.abs(m.pos.y-p.y)>500 then return end
local yaw=atan2s(dz,dx)
OF.slots.spawn_non_sync(id_bhvBouncingFireballFlame,E_MODEL_RED_FLAME,p.x,p.y+40,p.z,function(n)
n.oMoveAngleYaw,n.oFaceAngleYaw=yaw,yaw
n.oAction,n.oTimer=1,0
n.oForwardVel,n.oVelY=bJ.speed,bJ.lift
end)
end
function G.keep_enemies(running)
for _,entry in pairs(built)do
local p=entry.p
if running and p~=nil and p.part~=nil and p.part.key=="firespitter"and not p.gone
and entry.enemy~=nil and entry.enemy.activeFlags~=0 then
G.spit_fire(p,entry.enemy)
end
if p~=nil and p.part~=nil and p.part.look=="enemy"and not p.gone then
local o=entry.enemy
if o==nil or o.activeFlags==0 then
if not running then entry.enemy=G.spawn_enemy(p)end
elseif o.oPosY<p.y-10 then
o.oPosX,o.oPosY,o.oPosZ=p.x,p.y,p.z
o.oVelX,o.oVelY,o.oVelZ=0,0,0
end
end
end
end
local function bV(p)
local part=p.part
local entry={objs={},p=p}
local bj=part.look
local yaw=ap(p.yaw)
p.moving=bj=="thwomp"
local function keep(o)
if o~=nil then bi[o]=p entry.objs[#entry.objs+1]=o end
return o
end
if bj=="brick"then
local b=part.brick
keep(aa(p,OF.mgkit.block_model(part.mat),p.x,p.y,p.z,yaw,d6,
{b[1]/200,b[2]/200,b[3]/200}))
elseif bj=="forge"then
local o=G.spawn_forge(p)
if o~=nil then entry.objs[#entry.objs+1]=o end
elseif bj=="thwomp"then
G.thwomp_depth(p,J(),"up")
local eq=G.thwomp_drop(p,J())
keep(aa(p,E_MODEL_THWOMP,p.x,p.y-eq,p.z,yaw,"thwomp_seg5_collision_0500B7D0",1))
elseif bj=="firebar"then
keep(aa(p,E_MODEL_LLL_ROTATING_BLOCK_FIRE_BARS,p.x,p.y,p.z,0,
"lll_seg7_collision_rotating_fire_bars",1))
elseif bj=="enemy"then
if not part.air then
keep(aa(p,E_MODEL_NONE,p.x,p.y-K.FOOTING.thick,p.z,0,d6,
{2*part.r/200,K.FOOTING.thick/200,2*part.r/200}))
end
entry.enemy=G.spawn_enemy(p)
end
return entry
end
function G.clear_world()
for n,entry in pairs(built)do a0(entry)built[n]=nil end
aG=nil
if OF.util.asks(OF.mgkit,"wall_clear")then OF.mgkit.wall_clear(ah)end
ah,aH={},nil
if aS~=nil then aS:clear()end
aI={}
G.thwomp_forget()
end
local function bW(f)
if aH==f.text and#ah>0 and not OF.mgkit.gone(ah[1])then return end
if OF.util.asks(OF.mgkit,"wall_clear")then OF.mgkit.wall_clear(ah)end
ah={}
local list={}
for _,b in ipairs(G.base_plates(f))do
list[#list+1]={x=b.x,y=b.y-K.BASE_THICK,z=b.z,sx=2*K.BASE_HALF,sy=K.BASE_THICK,
sz=2*K.BASE_HALF}
end
for _,o in ipairs(OF.mgkit.wall(list,OF.mgkit.block_model(K.BASE_LOOK)))do ah[#ah+1]=o end
local er={{x=f.gx,y=f.gy-K.BASE_THICK,z=f.gz,sx=2*K.GOAL_HALF,sy=K.BASE_THICK,
sz=2*K.GOAL_HALF}}
for _,o in ipairs(OF.mgkit.wall(er,OF.mgkit.block_model(K.GOAL_LOOK)))do ah[#ah+1]=o end
aH=f.text
end
function G.build(f)
if aG~=f.text then G.clear_world()aG=f.text end
bW(f)
local e_=G.state()
for _,p in ipairs(G.pieces())do
local entry=built[p.n]
if p.part~=nil and p.part.key=="bomb"then
if not aI[p.n]then
aI[p.n]=true
if e_~=nil and e_.phase=="p"and OF.util.asks(OF.mgkit,"boom")then
OF.mgkit.boom(p.x,p.y,p.z)
end
end
elseif p.gone then
if entry~=nil then
a0(entry)
built[p.n]=nil
if OF.util.asks(OF.mgkit,"puff")then OF.mgkit.puff(p.x,p.y+80,p.z)end
end
elseif entry==nil and p.part~=nil then
built[p.n]=bV(p)
end
end
end
function G.draw_props(f)
if aS==nil then aS=OF.mgkit.pool()end
local t=J()
local d7=aS
for _,p in ipairs(G.pieces())do
if not p.gone and p.part~=nil then
local key=p.part.key
if key=="thwomp"then
local _,step,fH=G.thwomp_drop(p,t)
local e=built[p.n]
if step=="down"and fH==0 and e~=nil and e.objs[1]~=nil then
OF.gamemodes.round_sound_throttled("tlslam"..p.n,10,SOUND_OBJ_THWOMP,e.objs[1])
end
end
if key=="firebar"then
local B=K.BAR
local a=G.bar_angle(p,t)*pi/0x8000
for dw=0,1 do
local e0=a+dw*pi
for i=1,B.n do
local d=B.first+(i-1)*B.gap
d7:put(p.n*16+dw*8+i,E_MODEL_RED_FLAME,p.x+aK(e0)*d,p.y+B.high-40,
p.z+aL(e0)*d,{billboard=true,scale=6,state=(t+i)%8})
end
end
end
end
end
OF.gamemodes.team_flag("tlflag",{x=f.gx,y=f.gy,z=f.gz},"white")
d7:sweep()
if OF.util.asks(OF.mgkit,"booms_frame")then OF.mgkit.booms_frame()end
end
local H={points={},miss={},dry=0,placed={},pieces={},run=0,lastStep=nil,
cratePlan=nil,deaths={},homes={}}
G.H=H
local function U(run,phase,dU,mark,es)
OF.util.publish(K.STATE_KEY,string.format("%.0f %s %.0f %.0f %s",run,phase,dU,mark,es))
end
local function ad()
local out={}
for g=0,15 do out[#out+1]=bh(H.points[g]or 0,2)end
OF.util.publish(K.POINTS_KEY,table.concat(out))
end
function G.keep_going()
return OF.gamemodes.option_now("keep")=="on"
end
local aq,b3,aT={},nil,{}
function G.finishers()
local raw=gGlobalSyncTable[K.DONE_KEY]
if raw==b3 then return aq,aT end
b3=raw
aq,aT={},{}
if type(raw)=="string"then
for g,at in string.gmatch(raw,"(%d+):(%d+)")do
g=tonumber(g)
aq[#aq+1]=g
aT[g]=tonumber(at)
end
end
return aq,aT
end
local function bz()
local out={}
for _,entry in ipairs(OF.gamemodes.played())do
local g=OF.gamemodes.global_of(entry.localIndex)
if g~=nil then out[#out+1]=g end
end
return out
end
function G.place_finishers(target)
local done,av={},{}
local list,at=G.finishers()
for _,g in ipairs(list)do done[#done+1]=g;av[g]=at[g]end
local aU={}
for g=0,15 do
if not av[g]and OF.util.local_from_global(g)~=nil and(H.points[g]or 0)>=target then
aU[#aU+1]=g
end
end
table.sort(aU,function(a,b)
local pa,pb=H.points[a]or 0,H.points[b]or 0
if pa~=pb then return pa>pb end
return a<b
end)
local base=#done
for k,g in ipairs(aU)do
local cR=aU[k-1]
if cR~=nil and(H.points[cR]or 0)==(H.points[g]or 0)then
av[g]=av[cR]
else
av[g]=base+k
end
done[#done+1]=g
end
if#aU>0 then
local cells={}
for k,g in ipairs(done)do cells[k]=g..":"..av[g]end
OF.util.publish(K.DONE_KEY,table.concat(cells,","))
end
if#done==0 then return false end
local left=0
for _,g in ipairs(bz())do
if av[g]==nil then left=left+1 end
end
if left>1 then return false end
local az={}
for _,g in ipairs(done)do
if av[g]==1 then az[#az+1]=O(g)or"?"end
end
if#az>1 then
OF.gamemodes.finish(OF.lang.fill("A draw at the top: @ share first place.",table.concat(az,", ")))
else
OF.gamemodes.finish(OF.lang.fill("@ won - the rest played on for their places.",az[1]),az[1],az[1])
end
return true
end
local ag=0
function G.say_places()
local done,at=G.finishers()
if#done<ag then ag=0 end
while ag<#done do
ag=ag+1
local g=done[ag]
local name=O(g)or"?"
if OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.fill("@ takes place @ - the round plays on.",name,tostring(at[g]or ag)),"good",4)
end
OF.gamemodes.cue("good",nil,"tlplace")
end
end
local bw={}
function G.board()
if not G.keep_going()and#G.finishers()==0 then
local list=OF.gamemodes.podium()
for _,r in ipairs(list)do r.right=tostring(r.score)end
return list
end
local _,order=G.finishers()
local out={}
for _,entry in ipairs(OF.gamemodes.played())do
local i=entry.localIndex
local g=OF.gamemodes.global_of(i)
local r=bw[i]or{}
bw[i]=r
r.localIndex,r.name=i,entry.np.name
r.score=G.points_of(i)
r.done=g~=nil and order[g]or nil
r.won=r.done==1 or nil
r.right=tostring(r.score)
out[#out+1]=r
end
table.sort(out,function(a,b)
if(a.done~=nil)~=(b.done~=nil)then return a.done~=nil end
if a.done~=nil and a.done~=b.done then return a.done<b.done end
if a.score~=b.score then return a.score>b.score end
return a.name<b.name
end)
for k,r in ipairs(out)do
local cj=out[k-1]
if r.done~=nil then
r.place=r.done
elseif cj~=nil and cj.done==nil and cj.score==r.score then
r.place=cj.place
else
r.place=k
end
end
return out
end
local function bk(f,which)
for k=1,#K.PIECE_KEYS do
if which==nil or which==k then
local list={}
for i=(k-1)*K.PER_KEY+1,min(#H.pieces,k*K.PER_KEY)do
list[#list+1]=G.encode_piece(f,H.pieces[i])
end
OF.util.publish(K.PIECE_KEYS[k],#list>0 and table.concat(list)or nil)
end
end
end
local function cS()
local ck,n={},0
for g=0,15 do ck[g+1]="0"end
for _,role in ipairs({K.ROLE_RUN,K.ROLE_OUT,K.ROLE_HOME})do
for _,entry in ipairs(OF.gamemodes.with_role(role))do
if entry.np~=nil and OF.util.can_play(entry.localIndex)
and ck[entry.np.globalIndex+1]~="1"then
ck[entry.np.globalIndex+1]="1"
n=n+1
end
end
end
return table.concat(ck),n
end
K.CRATE_EXTRA=3
K.CRATE_PLATFORMS,K.CRATE_BOMB=0.4,0.06
function G.deal_crate(seed,run,n,dry)
local count=ak(n+K.CRATE_EXTRA,5,20)
local bC,cl={},{}
for _,p in ipairs(K.PARTS)do
if p.kind=="p"then bC[#bC+1]=p
elseif p.kind=="t"then cl[#cl+1]=p end
end
local aJ,bombs={},0
for i=1,count do
local r=ay(seed,run*41+i,7)
local pick=ay(seed,run*43+i,13)
local part
if i>2 and r>=1-K.CRATE_BOMB and bombs==0 then
part=K.BY_KEY.bomb
bombs=1
else
local list=(i<=2 or r<K.CRATE_PLATFORMS)and bC or cl
part=list[floor(pick*#list)+1]or bC[1]
end
aJ[i]={part=part,holder=nil,state="-"}
end
if dry>=2 and bombs==0 then aJ[count]={part=K.BY_KEY.bomb,holder=nil,state="-"}end
for i=count,2,-1 do
local j=floor(ay(seed,run*47+i,19)*i)+1
aJ[i],aJ[j]=aJ[j],aJ[i]
end
return{run=run,slots=aJ}
end
local function a1(f)
H.run=H.run+1
local dA,n=cS()
H.mask=dA
H.crate=G.deal_crate(f.seed,H.run,n,H.dry)
H.placed,H.deaths,H.homes={},{},{}
OF.util.publish(K.CRATE_KEY,G.pack_crate(H.crate))
local now=J()
U(H.run,"c",now+(K.PICK_S+K.EARLY_S)*K.HZ,now+K.EARLY_S*K.HZ,dA)
end
local function bA(et)
local least=nil
for g=0,15 do
if et:sub(g+1,g+1)=="1"then
local p=H.points[g]or 0
if least==nil or p<least then least=p end
end
end
return least or 0
end
function G.host_pick(g,eu,run)
local dl=G.state()
if dl==nil or dl.phase~="c"or run~=dl.run or H.crate==nil or not G.runs(dl,g)then return false end
if J()<dl.mark and(H.points[g]or 0)>bA(dl.mask)then return false end
if G.held_by(H.crate,g)~=nil then return false end
local sl=H.crate.slots[eu]
if sl==nil or sl.holder~=nil then return false end
sl.holder,sl.state=g,"t"
OF.util.publish(K.CRATE_KEY,G.pack_crate(H.crate))
return true
end
function G.host_put(g,run,x,y,z,yaw)
local ev=G.state()
local f=G.field()
if ev==nil or f==nil or ev.phase~="p"or run~=ev.run or H.crate==nil then return false end
local sl=G.held_by(H.crate,g)
if sl==nil or sl.state~="t"or#H.pieces>=K.MAX_PIECES then return false end
local part=sl.part
local ok=G.verdict(f,part,x,y,z,H.pieces)
if not ok then return false end
local p={n=#H.pieces+1,part=part,x=floor(x),y=floor(y),z=floor(z),yaw=(yaw or 0)%8,
owner=g,gone=false}
H.pieces[#H.pieces+1]=p
sl.state="p"
local b4={[math.ceil(p.n/K.PER_KEY)]=true}
if part.key=="bomb"then
for _,q in ipairs(H.pieces)do
if q~=p and not q.gone and(q.x-p.x)^2+(q.z-p.z)^2<K.BOMB_REACH^2
and aj(q.y-p.y)<K.BOMB_REACH then
q.gone=true
b4[math.ceil(q.n/K.PER_KEY)]=true
end
end
end
for k in pairs(b4)do bk(f,k)end
OF.util.publish(K.CRATE_KEY,G.pack_crate(H.crate))
return true
end
function G.judge(bl,ew,owner)
local a3,n={},0
for _,r in ipairs(bl)do
if r.res~="x"then n=n+1 end
if r.res=="h"then a3[#a3+1]=r end
end
local aE="n"
if#a3==0 then aE="z"elseif n>=2 and#a3>=n then aE="e"end
local rows={}
local function row(g,e1)
if rows[g]==nil then
rows[g]={res=e1,goal=0,first=0,solo=0,trap=0,comeback=0}
end
return rows[g]
end
for _,r in ipairs(bl)do row(r.g,r.res)end
if aE~="n"then return aE,rows end
table.sort(a3,function(a,b)
if a.frame~=b.frame then return a.frame<b.frame end
return(a.tie or a.g)<(b.tie or b.g)
end)
for i,r in ipairs(a3)do
local w=rows[r.g]
w.goal=1
if i==1 then w.first=1 end
if#a3==1 and n>=3 then w.solo=1 end
if(ew[r.g]or 0)>=K.COMEBACK_MISSES then w.comeback=1 end
end
for _,r in ipairs(bl)do
local who=r.res=="d"and owner(r.piece or 0)or nil
if who~=nil and who~=r.g then
local w=row(who,"w")
w.trap=min(9,w.trap+1)
end
end
return aE,rows
end
function G.score_run(dV)
local aV={}
for g=0,15 do
if G.runs(dV,g)then
local li=OF.util.local_from_global(g)
local me=li~=nil and G.me_of(li)or nil
local c6=(me~=nil and me.run==dV.run)and me.res or"f"
if li==nil or not gNetworkPlayers[li].connected then c6="x"end
if c6=="f"and not OF.util.can_play(li)then c6="x"end
aV[#aV+1]={g=g,res=c6,frame=me~=nil and me.frame or 0,
piece=me~=nil and me.piece or 0,tie=OF.gamemodes.tie_draw(g,dV.run)}
end
end
local bn,rows=G.judge(aV,H.miss,function(n)
local p=H.pieces[n]
return p~=nil and p.owner or nil
end)
local b5=bn~="z"
for _,r in ipairs(aV)do
if r.res=="h"then H.miss[r.g]=0
elseif b5 then H.miss[r.g]=(H.miss[r.g]or 0)+1 end
end
H.dry=b5 and 0 or H.dry+1
local cells={}
for g=0,15 do
local row=rows[g]
if row==nil then
cells[#cells+1]=string.rep("-",K.CELL_W)
else
local cT=0
local cU={row.res}
for _,ex in ipairs(K.AWARDS)do
cU[#cU+1]=tostring(min(9,row[ex]))
cT=cT+row[ex]*K.PTS[ex]
end
H.points[g]=(H.points[g]or 0)+cT
cells[#cells+1]=table.concat(cU)
end
end
OF.util.publish(K.REPORT_KEY,string.format("%.0f %s",dV.run,bn)..table.concat(cells))
ad()
return bn
end
local function bB(e2)
for g=0,15 do
if G.runs(e2,g)then
local dW=OF.util.local_from_global(g)
if dW~=nil and gNetworkPlayers[dW].connected and OF.util.can_play(dW)then
local me=G.me_of(dW)
if me==nil or me.run~=e2.run then return true end
end
end
end
return false
end
local function cm(fI)
if H.crate==nil then return false end
for g=0,15 do
local e3=G.runs(fI,g)and OF.util.local_from_global(g)or nil
if e3~=nil and OF.util.can_play(e3)and G.held_by(H.crate,g)==nil then
return false
end
end
return true
end
local function cn(f0)
if H.crate==nil then return true end
for _,sl in ipairs(H.crate.slots)do
local e4=sl.holder~=nil and sl.state=="t"and OF.util.local_from_global(sl.holder)or nil
if e4~=nil and OF.util.can_play(e4)then return false end
end
return true
end
local function bo(e5)
local free={}
for i,sl in ipairs(H.crate.slots)do if sl.holder==nil then free[#free+1]=i end end
for g=0,15 do
if G.runs(e5,g)and G.held_by(H.crate,g)==nil and#free>0 then
local k=floor(ay(e5.run,g,23)*#free)+1
local sl=H.crate.slots[free[k]]
sl.holder,sl.state=g,"t"
table.remove(free,k)
end
end
OF.util.publish(K.CRATE_KEY,G.pack_crate(H.crate))
end
function G.host_step()
local f=G.field()
if f==nil then return end
local st=G.state()
local now=J()
if st==nil then
if OF.gamemodes.since_start()>=1.5 then a1(f)end
return
end
if st.phase=="c"then
if now>=st.endAt or cm(st)then
bo(st)
local ey=K.PLACE_S[OF.gamemodes.option_now("place")or"mid"]or K.PLACE_S.mid
U(st.run,"p",now+ey*K.HZ,now,st.mask)
end
elseif st.phase=="p"then
if now>=st.endAt or cn(st)then
U(st.run,"g",now+K.READY_S*K.HZ,now,st.mask)
end
elseif st.phase=="g"then
if now>=st.endAt then
local ez=K.RUN_S[OF.gamemodes.option_now("run")or"mid"]or K.RUN_S.mid
U(st.run,"r",now+ez*K.HZ,now,st.mask)
end
elseif st.phase=="r"then
if now>=st.endAt+15 or(now>st.mark+30 and not bB(st))then
H.lastVerdict=G.score_run(st)
U(st.run,"s",now+K.SCORE_S*K.HZ,now,st.mask)
end
elseif st.phase=="s"then
if now>=st.endAt then
local target=H.target or 50
local best,co,dB=-1,nil,false
for g=0,15 do
local p=H.points[g]or 0
if OF.util.local_from_global(g)~=nil and p>0 then
if p>best then best,co,dB=p,g,false elseif p==best then dB=true end
end
end
if G.keep_going()then
if G.place_finishers(target)then return end
elseif best>=target and co~=nil and not dB then
local name=O(co)or"?"
OF.gamemodes.finish(OF.lang.fill((best==1 and"@ won with 1 point."or"@ won with @ points."),name,tostring(best)),name,name)
return
end
a1(f)
end
end
end
local function bx(data)
data.g=N()
if OF.util.is_host()then
if data.ofp==K.PACKET_PICK then G.host_pick(data.g,data.s,data.u)
else G.host_put(data.g,data.u,data.x,data.y,data.z,data.w)end
return
end
OF.util.send_to_host(OF.packet_stamp(data))
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(K.PACKET_PICK,{round=true,fields={g="gi",s="int",u="int"}},function(data)
if not OF.util.is_host()or OF.gamemodes.current()~=G.mode then return end
local _,bK=OF.util.asked_by(data)
if bK==nil or bK~=data.g then return end
G.host_pick(bK,data.s,data.u)
end)
OF.packet_kind(K.PACKET_PUT,{round=true,fields={g="gi",u="int",x="int",y="int",z="int",
w="int"}},function(data)
if not OF.util.is_host()or OF.gamemodes.current()~=G.mode then return end
local _,bL=OF.util.asked_by(data)
if bL==nil or bL~=data.g then return end
G.host_put(bL,data.u,data.x,data.y,data.z,data.w)
end)
OF.packet_kind(K.PACKET_CURSOR,{round=true,fields={g="gi",x="int",y="int",z="int",
k="int",v="int",u="int"}},function(data)
if OF.gamemodes.current()~=G.mode then return end
G.hear_cursor(data)
end)
end
local S={sel=1,cur=nil,cam=nil,stickHeld=0,cursors={},sentPick=nil,sentPut=nil,
myRun=0,result=nil,outAt=nil,said={},watching=false,watched=nil,hp=nil}
G.S=S
function G.hear_cursor(d)
if d.g==N()then return end
S.cursors[d.g]={x=d.x,y=d.y,z=d.z,k=d.k,v=d.v,u=d.u,at=J()}
end
local function bX(fJ)
local c=S.cur
if c==nil or J()%6~=0 then return end
local data={ofp=K.PACKET_CURSOR,g=N(),x=floor(c.x),y=floor(c.y),z=floor(c.z),
k=c.part~=nil and c.part.index or 0,v=c.ok and 1 or 0,u=fJ.run}
if type(OF.packet_stamp)=="function"then OF.packet_stamp(data)end
if OF.util.asks(OF.util,"send_area_unreliable")then OF.util.send_area_unreliable(data)end
end
local function a6(run,e6,piece)
OF.util.publish_row(0,"ofTlMe",string.format("%.0f %s %.0f %.0f 0",run,e6,piece or 0,J()))
end
local function cp(c)
local x,y=c.stickX or 0,c.stickY or 0
local dx=x>50 and 1 or(x<-50 and-1 or 0)
local dy=y>50 and-1 or(y<-50 and 1 or 0)
if dx==0 and dy==0 then S.stickHeld=0 return 0,0 end
S.stickHeld=S.stickHeld+1
if S.stickHeld==1 or(S.stickHeld>10 and S.stickHeld%4==0)then return dx,dy end
return 0,0
end
local has=function(v,f)return OF.util.has_flag(v or 0,f or 0)end
local UD=(U_JPAD or 0x0800)|(D_JPAD or 0x0400)
local aW,bM=0,0
function G.owns_dpad()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or not G.here_ok(0)then return false end
local dC=G.state()
if dC==nil or not(dC.phase=="c"or dC.phase=="p"or dC.phase=="g")then return false end
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then return false end
return G.runs(dC,N())
end
if OF.arms~=nil and type(OF.arms.own_dpad)=="function"then
OF.arms.own_dpad("trapline",function()return G.owns_dpad()end)
end
local function dm(c)
bM=aW
aW=(c.buttonDown or 0)&UD
if OF.arms~=nil and type(OF.arms.dpad_raw)=="function"then aW=aW|OF.arms.dpad_raw()end
end
local function b6(button)return has(aW,button)end
local function a7(button)return has(aW,button)and not has(bM,button)end
function G.crate_cols(c)return min(5,#c.slots)end
local function cq(c,eA,bD)
local g=N()
if G.held_by(bD,g)~=nil then return end
local bN=G.crate_cols(bD)
local dx,dy=cp(c)
local bp=c.buttonPressed or 0
if has(bp,L_JPAD or 0x0200)then dx=-1 elseif has(bp,R_JPAD or 0x0100)then dx=1 end
if a7(U_JPAD or 0x0800)then dy=-1 elseif a7(D_JPAD or 0x0400)then dy=1 end
if dx~=0 or dy~=0 then
local n=#bD.slots
local col,row=(S.sel-1)%bN,floor((S.sel-1)/bN)
col=(col+dx)%bN
row=row+dy
local rows=math.ceil(n/bN)
row=row%rows
S.sel=ak(row*bN+col+1,1,n)
OF.gamemodes.round_sound_throttled("tlsel",2,SOUND_MENU_CHANGE_SELECT,nil)
end
if has(bp,A_BUTTON)then
local sl=bD.slots[S.sel]
if sl~=nil and sl.holder==nil and S.sentPick~=eA.run..":"..S.sel then
S.sentPick=eA.run..":"..S.sel
bx({ofp=K.PACKET_PICK,s=S.sel,u=eA.run})
OF.gamemodes.round_sound_throttled("tlpick",4,SOUND_MENU_CLICK_FILE_SELECT or SOUND_MENU_CHANGE_SELECT,nil)
else
OF.gamemodes.round_sound_throttled("tlno",6,SOUND_MENU_CAMERA_BUZZ,nil)
end
end
end
local function bY(c,eB,f,sl)
local X=S.cur
if X==nil then return end
local b7,bO=c.buttonPressed or 0,c.buttonDown or 0
local aN=S.cam
local yaw=aN~=nil and aN.yaw or f.yaw
local a=yaw*pi/0x8000
local sx,sy=(c.stickX or 0)/64,(c.stickY or 0)/64
if aj(sx)<0.15 then sx=0 end
if aj(sy)<0.15 then sy=0 end
local speed=26
if has(bO,R_TRIG)then
X.y=X.y+sy*speed
else
X.x=X.x+(aK(a)*sy-aL(a)*sx)*speed
X.z=X.z+(aL(a)*sy+aK(a)*sx)*speed
end
if b6(U_JPAD or 0x0800)then X.y=X.y+speed*0.8 end
if b6(D_JPAD or 0x0400)then X.y=X.y-speed*0.8 end
local cr,cV,up=G.course_frame(f,X.x,X.y,X.z)
cr=ak(cr,-K.FIELD_BEHIND,f.len+K.FIELD_PAST)
cV=ak(cV,-K.FIELD_SIDE,K.FIELD_SIDE)
up=ak(up,-K.BELOW_MOST,(f.gy-f.sy)+K.ABOVE_MOST)
X.x,X.y,X.z=G.course_point(f,cr,cV,up)
if has(b7,B_BUTTON)then
X.yaw=(X.yaw+1)%8
OF.gamemodes.round_sound_throttled("tlturn",3,SOUND_MENU_CHANGE_SELECT,nil)
end
if aN~=nil then
if has(bO,L_CBUTTONS)then aN.goalYaw=(aN.goalYaw+0x200)%0x10000 end
if has(bO,R_CBUTTONS)then aN.goalYaw=(aN.goalYaw-0x200)%0x10000 end
if has(bO,U_CBUTTONS)then aN.dist=aM(900,aN.dist-40)end
if has(bO,D_CBUTTONS)then aN.dist=min(3600,aN.dist+40)end
end
if has(b7,A_BUTTON)and sl.state=="t"then
if X.ok and S.sentPut~=eB.run then
S.sentPut=eB.run
bx({ofp=K.PACKET_PUT,u=eB.run,x=floor(X.sx),y=floor(X.sy),z=floor(X.sz),
w=X.yaw})
OF.gamemodes.round_sound_throttled("tlput",4,SOUND_GENERAL_BOX_LANDING or SOUND_MENU_CLICK_FILE_SELECT,nil)
elseif not X.ok then
OF.gamemodes.round_sound_throttled("tlno",6,SOUND_MENU_CAMERA_BUZZ,nil)
end
end
end
function G.hold(m)
local f=G.field()
local fK=G.state()
if f==nil or fK==nil then return end
local x,y,z=G.start_spot(f,N())
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.y=f.yaw
if m.action~=ACT_IDLE and m.action~=ACT_PANTING then OF.util.optional("set_mario_action",nil,m,ACT_IDLE,0)end
end
function G.before_mario_update(m)
if m.playerIndex~=0 or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local bZ,f=G.state(),G.field()
local c=m.controller
if bZ==nil or f==nil or c==nil or not G.here_ok(0)then return end
local g=N()
local running=G.runs(bZ,g)
if bZ.phase=="c"or bZ.phase=="p"or bZ.phase=="g"then
if running and not(OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active())then
dm(c)
if not OF.util.menu_has_screen()then
local a8=G.crate()
if bZ.phase=="c"and a8~=nil and a8.run==bZ.run then cq(c,bZ,a8)end
if bZ.phase=="p"and a8~=nil then
local sl=G.held_by(a8,g)
if sl~=nil then bY(c,bZ,f,sl)end
end
end
c.stickX,c.stickY,c.stickMag=0,0,0
local keep=START_BUTTON or 0x1000
c.buttonPressed=(c.buttonPressed or 0)&keep
c.buttonDown=(c.buttonDown or 0)&keep
G.hold(m)
elseif not running then
c.stickX,c.stickY,c.stickMag=0,0,0
local keep=START_BUTTON or 0x1000
c.buttonPressed=(c.buttonPressed or 0)&keep
c.buttonDown=(c.buttonDown or 0)&keep
G.hold(m)
end
end
end
local function aO(m,aX,piece)
if S.result~=nil then return end
local fL=G.state()
S.result,S.outAt,S.cause="out",J(),aX
a6(fL.run,piece~=nil and"d"or"f",piece~=nil and piece.n or 0)
OF.gamemodes.set_role(0,K.ROLE_OUT)
if aX=="Burnt"then
OF.util.optional("set_mario_action",nil,m,ACT_BURNING_JUMP,0)
OF.gamemodes.round_sound_throttled("tlburn",4,SOUND_MARIO_ON_FIRE,m.marioObj)
elseif aX=="Shocked"then
OF.util.optional("set_mario_action",nil,m,ACT_SHOCKED,0)
OF.gamemodes.round_sound_throttled("tlzap",4,SOUND_AIR_AMP_BUZZ or SOUND_MARIO_ATTACKED,m.marioObj)
elseif aX=="Crushed"then
m.squishTimer=30
OF.util.optional("set_mario_action",nil,m,ACT_SQUISHED,0)
OF.gamemodes.round_sound_throttled("tlcrush",4,SOUND_OBJ_THWOMP,m.marioObj)
elseif aX=="Sunk"then
if m.action~=ACT_QUICKSAND_DEATH then OF.util.optional("set_mario_action",nil,m,ACT_QUICKSAND_DEATH,0)end
elseif aX=="Blown up"then
if OF.util.asks(OF.mgkit,"boom")then OF.mgkit.boom(m.pos.x,m.pos.y,m.pos.z)end
OF.util.optional("set_mario_action",nil,m,ACT_HARD_BACKWARD_AIR_KB,0)
end
end
local function dD(fM)
if S.result~=nil then return end
S.result="home"
a6(fM.run,"h",0)
OF.gamemodes.set_role(0,K.ROLE_HOME)
OF.gamemodes.cue("good",nil,"tlhome")
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("HOME"),nil,{quiet=true})
end
end
local function am(f,fN,but)
local best,cs=nil,nil
for dX=1,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[dX]
local mm=gMarioStates[dX]
if np~=nil and np.connected and np.globalIndex~=but and G.runs(fN,np.globalIndex)
and OF.gamemodes.role(dX)==K.ROLE_RUN and mm~=nil and G.here_ok(dX)then
local d=(mm.pos.x-f.gx)^2+(mm.pos.z-f.gz)^2
if cs==nil or d<cs then best,cs=np.globalIndex,d end
end
end
return best
end
G.best_runner=am
function G.keep_watching(f,e7)
if not S.watching or J()%15~=0 then return end
local SP=OF.spectate
local on=SP~=nil and SP.target or nil
local dY=on~=nil and OF.util.local_from_global(on)or nil
local dZ=dY~=nil and gNetworkPlayers[dY]~=nil and gNetworkPlayers[dY].connected
and OF.gamemodes.role(dY)==K.ROLE_RUN and G.runs(e7,on)
if dZ then return end
local who=am(f,e7,on)
if who~=nil and OF.util.asks(SP,"start")and SP.start(who)==true then return end
if OF.util.asks(SP,"stop")then SP.stop()end
S.watching=false
end
function G.at_home(f,x,y,z)
return aj(x-f.gx)<K.GOAL_HALF+K.GOAL_SLACK and aj(z-f.gz)<K.GOAL_HALF+K.GOAL_SLACK
and y>f.gy-80 and y<f.gy+K.GOAL_UP
end
function G.hurt_by(x,y,z)
local near,ct=nil,nil
for _,p in ipairs(G.pieces())do
local part=p.part
if not p.gone and part~=nil and part.kind=="t"and(part.look=="enemy"or part.look=="forge")then
local e8,e9,fa=p.x,p.y,p.z
local e=built[p.n]
local o=e~=nil and e.enemy or nil
if o~=nil and o.activeFlags~=0 then e8,e9,fa=o.oPosX,o.oPosY,o.oPosZ end
local c7=part.reach or K.ENEMY.reach
local d=(x-e8)^2+(y-e9)^2+(z-fa)^2
if d<c7*c7 and(ct==nil or d<ct)then near,ct=p,d end
end
end
return near
end
function G.on_quicksand(m,p)
local part=p.part
if not part.instant or m.action~=ACT_QUICKSAND_DEATH then return false end
local half=bE*(part.scale or 1)/2+40
if aj(m.pos.x-p.x)>half or aj(m.pos.z-p.z)>half then return false end
local top=p.y+(part.tall or bE)
return m.pos.y>top-200 and m.pos.y<top+40
end
function G.run_update(m,f,fc)
local g=N()
if not G.runs(fc,g)or S.result~=nil then return end
if OF.gamemodes.role(0)~=K.ROLE_RUN then return end
local t=J()
local x,y,z=m.pos.x,m.pos.y,m.pos.z
if y<f.sy-K.OUT_BELOW or S.fellOut then
S.fellOut=false
aO(m,"Fell",nil)
return
end
if G.at_home(f,x,y,z)then dD(fc)return end
local hp=m.health or 0
local eC=(m.hurtCounter or 0)>0 or(S.hp~=nil and hp<S.hp-0x80)
S.hp=hp
if eC then
local near=G.hurt_by(x,y,z)
if near~=nil then
local key=near.part.key
aO(m,key=="firespitter"and"Burnt"or(key=="amp"and"Shocked"or"Hit"),near)
return
end
end
for _,p in ipairs(G.pieces())do
if not p.gone and p.part~=nil and p.part.kind=="t"and(x-p.x)^2+(z-p.z)^2<1500*1500 then
if G.on_quicksand(m,p)then aO(m,"Sunk",p)return end
local c8=G.hazard(p,t,x,y,z)
if c8~=nil then aO(m,c8,p)return end
end
end
end
function G.cursor_home(f,g)
g=g or 0
local c9=f.len*(0.3+0.1*(floor(g/4)%4))
local eD=((g%4)-1.5)*450
return G.course_point(f,c9,eD,(f.gy-f.sy)*(c9/aM(1,f.len)))
end
function G.my_step(m,f,aA)
local g=N()
if S.myRun~=aA.run then
S.myRun,S.result,S.outAt,S.cause,S.hp=aA.run,nil,nil,nil,nil
S.sel,S.sentPick,S.sentPut,S.cur=1,nil,nil,nil
if OF.gamemodes.role(0)==K.ROLE_OUT or OF.gamemodes.role(0)==K.ROLE_HOME then
OF.gamemodes.set_role(0,K.ROLE_RUN)
end
if S.watching and OF.util.asks(OF.spectate,"stop")then OF.spectate.stop()end
S.watching=false
if G.runs(aA,g)then
local x,y,z=G.start_spot(f,g)
m.squishTimer=0
OF.util.optional("set_mario_action",nil,m,ACT_IDLE,0)
OF.mgkit.snap(x,y+10,z,f.yaw*pi/0x8000)
end
end
if aA.phase=="p"then
local da=G.crate()
local sl=da~=nil and G.held_by(da,g)or nil
if sl~=nil and S.cur==nil then
local fO,by,fP=G.cursor_home(f,g)
S.cur={x=fO,y=by,z=fP,yaw=0,part=sl.part}
end
if S.cur~=nil and sl~=nil then
local ae=S.cur
ae.part=sl.part
ae.sx,ae.sy,ae.sz,ae.why=G.stand_at(sl.part,ae.x,ae.y,ae.z)
if ae.sx==nil then
ae.ok=false
ae.sx,ae.sy,ae.sz=ae.x,ae.y,ae.z
else
ae.ok,ae.why=G.verdict(f,sl.part,ae.sx,ae.sy,ae.sz,G.pieces())
end
if sl.state=="t"then bX(aA)end
end
elseif aA.phase=="g"then
local left=G.left(aA)
if left>=1 and left<=3 then OF.gamemodes.cue("tick",nil,nil,left)end
elseif aA.phase=="r"then
if not S.said["go"..aA.run]then
S.said["go"..aA.run]=true
if G.runs(aA,g)and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("call",OF.lang.t("RUN!"),OF.lang.t("To the flag"),{quiet=true})
end
OF.gamemodes.round_sound_throttled("tlgo",10,SOUND_GENERAL_RACE_GUN_SHOT or SOUND_MENU_STAR_SOUND,nil)
end
G.run_update(m,f,aA)
local left=G.left(aA)
if left<=10 and S.result==nil then OF.gamemodes.cue("tick",nil,nil,left)end
if S.result=="out"and(S.outAt==nil or J()-S.outAt>45)then
m.hurtCounter,m.health=0,0x880
G.hold(m)
elseif S.result=="out"then
m.hurtCounter=0
end
if not G.runs(aA,g)and not S.watching and not S.said["late"..aA.run]then
S.said["late"..aA.run]=true
local x,y,z=G.start_spot(f,g)
OF.mgkit.snap(x,y+10,z,f.yaw*pi/0x8000)
local who=am(f,aA)
if who~=nil and OF.util.asks(OF.spectate,"start")then
S.watching=OF.spectate.start(who)==true
end
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("NEXT RUN"),OF.lang.t("You are in from the next crate"),
{quiet=true})
end
end
if S.result=="out"and not S.watching and S.outAt~=nil and J()-S.outAt>45 then
local x,y,z=G.start_spot(f,g)
OF.mgkit.snap(x,y+10,z,f.yaw*pi/0x8000)
local who=am(f,aA)
if who~=nil and OF.util.asks(OF.spectate,"start")then
S.watching=OF.spectate.start(who)==true
end
S.outAt=nil
end
if S.result=="home"and m.pos.y<f.gy-400 then
OF.mgkit.snap(f.gx,f.gy+20,f.gz,f.yaw*pi/0x8000)
end
elseif aA.phase=="s"then
if S.watching and OF.util.asks(OF.spectate,"stop")then OF.spectate.stop()S.watching=false end
local b8=G.report()
if b8~=nil and b8.run==aA.run and not S.said["v"..aA.run]then
S.said["v"..aA.run]=true
local word=b8.verdict=="e"and"Too easy - no points"or(b8.verdict=="z"and"Nobody made it"or nil)
if word~=nil and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("roundstate",OF.lang.t(b8.verdict=="e"and"TOO EASY"or"NOBODY HOME"),
OF.lang.t(word=="Nobody made it"and"Nobody made it - no points"or word),{quiet=true})
end
local mine=b8.rows[g]
if mine~=nil and mine.total>0 then OF.gamemodes.cue("good",nil,"tlpts")end
end
end
end
local bq,aY=false,false
local function br(v,x,y,z)if v~=nil then v.x,v.y,v.z=x,y,z end end
function G.let_camera_go()
if aY then
aY=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(K.CAM_KEY)end
end
if not bq then return false end
bq=false
local s=gLakituState
if s~=nil then
s.posHSpeed,s.posVSpeed=K.CAM_SPEEDS[1],K.CAM_SPEEDS[2]
s.focHSpeed,s.focVSpeed=K.CAM_SPEEDS[3],K.CAM_SPEEDS[4]
end
OF.util.optional("skip_camera_interpolation",nil)
OF.util.camera_behind_soon()
return true
end
function G.crate_spot(f)
local x,y,z=G.course_point(f,420,0,470)
return x,y,z
end
function G.cell_at(f,db,i)
local cu=G.crate_cols(db)
local rows=math.ceil(#db.slots/cu)
local col,row=(i-1)%cu,floor((i-1)/cu)
local fQ,fR,fS=G.crate_spot(f)
local dE=((cu-1)/2-col)*170
local up=((rows-1)/2-row)*150
return fQ+f.fz*dE,fR+up,fS-f.fx*dE
end
function G.hold_camera(f,cW)
local s=gLakituState
local cX=OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()
local g=N()
local want=((cW.phase=="c"or cW.phase=="p")and G.runs(cW,g)or cW.phase=="s")
and not cX and OF.util.round_screen()
if s==nil or s.pos==nil or not want then
G.let_camera_go()
S.cam=nil
return false
end
if not aY and OF.util.asks(OF.util,"lend_free_cam")then
OF.util.lend_free_cam(K.CAM_KEY)
aY=true
end
local px,py,pz,fx,fy,fz
if cW.phase=="c"then
local fd,fe,ff=G.crate_spot(f)
fx,fy,fz=fd,fe-170,ff
px,py,pz=fd-f.fx*1150,fe+140,ff-f.fz*1150
S.cam=nil
elseif cW.phase=="s"then
local k=ak((J()-cW.mark)/(K.SCORE_S*K.HZ),0,1)
local dF=f.gy-f.sy
fx,fy,fz=G.course_point(f,f.len*0.5,0,dF*0.4)
px,py,pz=G.course_point(f,f.len*(0.25+0.3*k),aM(2900,f.len*0.75),dF*0.4+1300)
S.cam=nil
else
local R=S.cam
if R==nil then
local y0=(f.yaw+0x4000+0x0C00)%0x10000
R={yaw=y0,goalYaw=y0,dist=2200,pitch=0.55,fx=f.sx,fy=f.sy,fz=f.sz}
S.cam=R
OF.util.optional("skip_camera_interpolation",nil)
end
local d=((R.goalYaw-R.yaw+0x8000)%0x10000)-0x8000
R.yaw=(R.yaw+d*0.2)%0x10000
local dc=S.cur
local tx,ty,tz=f.sx,f.sy,f.sz
if dc~=nil then tx,ty,tz=dc.x,dc.y,dc.z end
R.fx=R.fx+(tx-R.fx)*0.15
R.fy=R.fy+(ty-R.fy)*0.15
R.fz=R.fz+(tz-R.fz)*0.15
local a=R.yaw*pi/0x8000
local fg=aL(R.pitch)*R.dist
px,py,pz=R.fx-aK(a)*fg,R.fy+aK(R.pitch)*R.dist,R.fz-aL(a)*fg
fx,fy,fz=R.fx,R.fy,R.fz
end
bq=true
br(s.pos,px,py,pz);br(s.curPos,px,py,pz);br(s.goalPos,px,py,pz)
br(s.focus,fx,fy,fz);br(s.curFocus,fx,fy,fz);br(s.goalFocus,fx,fy,fz)
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
local yaw=floor(math.atan(fx-px,fz-pz)*0x8000/pi)
s.yaw=yaw>=0x8000 and yaw-0x10000 or yaw
return true
end
local T=nil
function G.draw_crate()
if T==nil then T=OF.mgkit.pool()end
T:sweep()
end
function G.thumb(part)
local bP=part.look
if bP=="brick"then
local b=part.brick
return OF.mgkit.block_model(part.mat)or E_MODEL_METAL_BOX,min(0.3,60/aM(b[1],b[2],b[3])),-40
end
if bP=="enemy"then
local row=OF.util.asks(OF.spawner,"find")and OF.spawner.find(part.forge)or nil
return row~=nil and row.model or E_MODEL_GOOMBA,0.35,-30
end
if bP=="forge"then
local _,model=G.forge_row(part,0)
return model or E_MODEL_METAL_BOX,0.3,-30
end
if bP=="thwomp"then return E_MODEL_THWOMP,0.3,-45 end
if bP=="firebar"then return E_MODEL_LLL_ROTATING_BLOCK_FIRE_BARS,0.3,-30 end
return E_MODEL_BLACK_BOBOMB or E_MODEL_BOWSER_BOMB,0.8,0
end
local aP={anims="bobomb_seg8_anims_0802396C",anim=1}
local a9={}
function G.pose(part)
if part~=nil and part.look=="enemy"then
if part.anims==nil then return nil end
local cv=a9[part.key]
if cv==nil then
cv={anims=part.anims,anim=0}
a9[part.key]=cv
end
return cv
end
if part==nil or part.look~="bomb"then return nil end
if OF.gamemodes~=nil and OF.gamemodes.BOBOMB_ANIMS~=nil then
aP.anims=OF.gamemodes.BOBOMB_ANIMS
aP.anim=OF.gamemodes.BOBOMB_CARRIED or 1
end
return aP
end
local P=nil
function G.draw_ghost(f,fT)
if P==nil then P=OF.mgkit.pool()end
local bQ=S.cur
local dd=G.crate()
local sl=dd~=nil and G.held_by(dd,N())or nil
if fT.phase=="p"and bQ~=nil and sl~=nil and sl.state=="t"then
local part=bQ.part
local model,s=G.thumb(part)
local yaw=ap(bQ.yaw)
local y=bQ.sy
if part.look=="brick"then
local b=part.brick
s={b[1]/200,b[2]/200,b[3]/200}
elseif part.look=="forge"then
local _,dG,_,dH=G.forge_row(part,bQ.yaw)
model,s,yaw=dG or model,part.scale or 1,dH
y=y+(part.foot or 0)
elseif part.look=="bomb"then
s=2.4
else
s=1
end
local cw=G.pose(part)
P:put(1,model,bQ.sx,y,bQ.sz,{yaw=yaw,scale=s,
alpha=(J()%20<10)and 255 or 200,
anims=cw and cw.anims,anim=cw and cw.anim})
end
P:sweep()
end
function G.seat_left(cx)
if not OF.util.is_host()then return end
local d_=gNetworkPlayers[cx]
if d_~=nil and d_.globalIndex~=nil then
H.points[d_.globalIndex],H.miss[d_.globalIndex]=nil,nil
ad()
end
end
local mode={
key="trapline",
forgePreviews=true,
paintsModels=true,
contract={
syncKeys={"ofM_TlAt","ofM_TlB","ofM_TlG","ofM_TlP1","ofM_TlP2","ofM_TlP3",
"ofM_TlP4","ofM_TlP5","ofM_TlP6","ofM_TlP7","ofM_TlP8","ofM_TlP9","ofM_TlPa",
"ofM_TlPb","ofM_TlR","ofM_TlS","ofM_TlF"},
late="play",
death="fake",
respawn="own",
leaves=function(cy,_)
G.seat_left(cy)
end,
endStats={"Score"},
controls={},
rules="Take a part from the crate, set it in the course, then race everybody to the flag. Home scores - but a course everybody finishes pays nobody.",
},
name="Trapline",
blurb="take a part from the crate, set it in the course, then run it - a course only you can finish pays",
how="Every run, everybody takes one part from the crate (stick, A).\n"
.."Then set it: stick moves it, D-pad or R raises it, B turns it, A sets it.\n"
.."Then everybody runs to the flag at once - one life a run.\n"
.."Home 10, first +2, home alone +6, +2 for every runner your trap puts out,\n"
.."+8 for a comeback after two missed runs. Everybody home: nobody scores.\n"
.."Every part stays for the next run. Joined late? In from the next crate.",
aims={
[K.ROLE_RUN]="Take a part, set it, then run to the flag.",
[K.ROLE_OUT]="Out for this run - watch the rest; the next crate is yours too.",
[K.ROLE_HOME]="Home - watch the rest run.",
},
minPlayers=2,
forgeThings=true,
ownRounds=true,
maps=K.MAPS,
room={rules={interactions=PLAYER_INTERACTIONS_NONE}},
saysOut=true,
idleExempt=true,
out_cause=function()return S.cause~=nil and OF.lang.t(S.cause)or nil end,
target={name="points to win",asks="How many points win the round",
default=50,min=30,max=80,step=10},
defaultLimit=1200,
music=SEQ_LEVEL_SLIDE,
teams=false,
studio={tint={200,170,120}},
options={
{key="place",name="Setting time",
help="how long everybody has to set their part",
choices={
{key="mid",name="20 seconds",help="the usual"},
{key="short",name="15 seconds",help="quick hands"},
{key="long",name="30 seconds",help="time to plan a nasty one"},
}},
{key="run",name="Run time",
help="how long a run may take",
choices={
{key="mid",name="60 seconds",help="the usual"},
{key="short",name="45 seconds",help="no dawdling"},
{key="long",name="90 seconds",help="for a long, crowded course"},
}},
{key="keep",name="Keep going",
help="whether the round ends at the first to the points",
choices={
{key="off",name="off",help="the first to the points wins and the round ends"},
{key="on",name="on",help="places for everybody - the round ends when one is left short"},
}},
{key="length",name="Course length",
help="how far the flag stands from the start",
choices={
{key="mid",name="medium",help="five base plates to the flag"},
{key="short",name="short",help="a quick course, quickly crowded"},
{key="long",name="long",help="room for every trap in the crate"},
}},
},
}
G.mode=mode
mode.boardOwn=true
mode.board=function()return G.board()end
mode.seat={
take=function(cz)
local g=OF.gamemodes.global_of(cz)
if g==nil then return nil end
local kept={points=H.points[g],miss=H.miss[g]}
H.points[g],H.miss[g]=nil,nil
return kept
end,
give=function(cA,kept,eE)
if eE~="back"or type(kept)~="table"then return end
local g=OF.gamemodes.global_of(cA)
if g==nil then return end
H.points[g],H.miss[g]=kept.points,kept.miss
if OF.util.is_host()then ad()end
end,
}
function mode.setup(players)
for _,entry in ipairs(players)do OF.gamemodes.set_role(entry.localIndex,K.ROLE_RUN)end
end
function mode.pin()
local key=OF.mgkit.place_here(K.MAPS)
local at=key~=nil and OF.mgkit.arena_measure()or nil
if at==nil or at.reach<=0 then
H.noRoom=true
return
end
H.noRoom=false
local fh=gNetworkPlayers[0]
local seed=floor(OF.util.optional("random_u16",0)or 0)%30000+floor(get_global_timer()%1000)
local d0=floor(ay(seed,1,3)*8)
local yaw=(d0*0x2000)%0x10000
local a=yaw*pi/0x8000
local edge=aM(300,at.reach-450)
local eF,sz=at.x+aK(a)*edge,at.z+aL(a)*edge
local dI=OF.util.optional("find_floor_height",nil,eF,at.y+300,sz)
if type(dI)~="number"or aj(dI-at.y)>300 then dI=at.y end
local d8=K.COURSE[OF.gamemodes.option_now("length")or"mid"]or K.COURSE.mid
local fU,fV=eF+aK(a)*d8,sz+aL(a)*d8
local fW=dI+K.RISE
H.target=OF.gamemodes.target_for(mode.key)or mode.target.default
OF.util.publish(K.AT_KEY,string.format("%s %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",key,fh.currLevelNum,
fh.currAreaIndex,yaw,floor(eF),floor(dI),floor(sz),floor(fU),floor(fW),floor(fV),seed,H.target))
H.points,H.miss,H.dry,H.pieces,H.run,H.crate={},{},0,{},0,nil
ad()
for _,k in ipairs({K.STATE_KEY,K.CRATE_KEY,K.REPORT_KEY,K.DONE_KEY})do OF.util.publish(k,nil)end
for _,k in ipairs(K.PIECE_KEYS)do OF.util.publish(k,nil)end
end
mode.leadPin={
keys=function()
local list={K.AT_KEY,K.STATE_KEY,K.CRATE_KEY,K.REPORT_KEY,K.POINTS_KEY,K.DONE_KEY}
for _,k in ipairs(K.PIECE_KEYS)do list[#list+1]=k end
return list
end,
facts=function()return{noroom=H.noRoom and 1 or nil,target=H.target}end,
take=function(f)
H.noRoom=f.noroom~=nil
H.target=tonumber(f.target)or H.target
H.points,H.miss,H.dry,H.pieces,H.run,H.crate={},{},0,{},0,nil
end,
}
function mode.on_start()
S.myRun,S.result,S.watching,S.cur,S.cam=0,nil,false,nil,nil
S.cursors,S.said={},{}
end
function mode.late_join(cB)
OF.gamemodes.set_role(cB,K.ROLE_RUN)
return K.ROLE_RUN
end
function mode.scenery()
local f=G.field()
if OF.gamemodes.state()==OF.gamemodes.OFF or f==nil or not G.here_ok(0)or not OF.util.round_screen()then
G.clear_world()
G.let_camera_go()
if T~=nil then T:clear()end
if P~=nil then P:clear()end
return
end
G.build(f)
G.draw_props(f)
G.say_places()
local b_=G.state()
G.keep_enemies(b_~=nil and b_.phase=="r")
if S.watching and(b_==nil or b_.phase~="r"or b_.run~=S.myRun)then
if OF.util.asks(OF.spectate,"stop")then OF.spectate.stop()end
S.watching=false
elseif S.watching then
G.keep_watching(f,b_)
end
if b_~=nil and OF.gamemodes.state()==OF.gamemodes.ACTIVE then
G.draw_crate(f,b_)
G.draw_ghost(f,b_)
G.hold_camera(f,b_)
end
end
mode.before_mario_update=G.before_mario_update
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local f,dJ=G.field(),G.state()
mode.idleExempt=not(dJ~=nil and dJ.phase=="r"and S.result==nil
and OF.gamemodes.role(0)==K.ROLE_RUN and G.runs(dJ,N()))
local m=gMarioStates[0]
if f==nil or dJ==nil or m==nil or m.pos==nil or not G.here_ok(0)then return end
G.my_step(m,f,dJ)
local p=G.points_g(N())
local row=gPlayerSyncTable[0]
if row~=nil and row.ofScore~=p then OF.util.publish_row(0,"ofScore",p)end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if H.noRoom then
H.noRoom=false
OF.gamemodes.abandon("Trapline is played in a round arena.")
return
end
G.host_step()
end
function mode.still_winnable()
return#OF.gamemodes.participants()>=1
end
function mode.terms()
local target=OF.gamemodes.state()~=OF.gamemodes.OFF and G.target()or(OF.gamemodes.target_for(mode.key)or 50)
return OF.lang.fill("set a part, then run it - first to @ points",tostring(target))
end
function mode.standing(cC)
return tostring(G.points_of(cC))
end
function mode.on_timeout()
local done,at=G.finishers()
if#done>0 then
local ai={}
for _,g in ipairs(done)do
if at[g]==1 then ai[#ai+1]=O(g)or"?"end
end
if#ai>1 then
OF.gamemodes.finish(OF.lang.fill("A draw at the top: @ share first place.",table.concat(ai,", ")))
elseif#ai==1 then
OF.gamemodes.finish(OF.lang.fill("@ won - the rest played on for their places.",ai[1]),ai[1],ai[1])
end
if#ai>0 then return end
end
local list={}
for _,entry in ipairs(OF.util.connected_players())do
local role=OF.gamemodes.role(entry.localIndex)
local fi=gNetworkPlayers[entry.localIndex]
if fi~=nil and(role==K.ROLE_RUN or role==K.ROLE_OUT or role==K.ROLE_HOME)then
list[#list+1]={localIndex=entry.localIndex,np=fi}
end
end
local best,names=OF.gamemodes.best_of(list,function(entry)return G.points_of(entry.localIndex)end,false)
if best==nil or best<=0 then
OF.gamemodes.finish("Time - nobody scored.")
elseif#names>1 then
OF.gamemodes.finish(OF.lang.fill((best==1 and"Time - a draw at 1 point."or"Time - a draw at @ points."),tostring(best)))
else
OF.gamemodes.finish(OF.lang.fill((best==1 and"@ won with 1 point."or"@ won with @ points."),names[1],tostring(best)),names[1],names[1])
end
end
local cD={c="Pick a part",p="Set your part",g="Get ready",r="Run!",s="Points"}
local cY={thwomp="thwomp",firebar="firebar",bomb="bobomb"}
function G.card_key(part)
if part==nil then return nil end
return part.forge or cY[part.key]or part.mat
end
G.CARD_PAINT="itemhud"
function G.paint_card(id)
local F,KI=OF.forge,OF.kartitems
if id==nil or F==nil or KI==nil or type(KI.paint)~="function"then return 0 end
local n=0
local o=type(F.preview_object)=="function"and F.preview_object(id)or nil
if o~=nil and KI.paint(o,G.CARD_PAINT)then n=n+1 end
for _,p in ipairs(type(F.preview_parts)=="function"and F.preview_parts(id)or{})do
if p.activeFlags~=0 and KI.paint(p,G.CARD_PAINT)then n=n+1 end
end
return n
end
function G.card_look(part)
if part==nil then return nil end
if part.byte~=nil then return part.byte end
return part.byYaw~=nil and part.byYaw[1]or nil
end
local function aQ(part,x,y,size,de,id)
local F=OF.forge
if F==nil or type(F.draw_slot)~="function"then return false end
local key=G.card_key(part)
if key==nil then return false end
local ok,cE
local dK=G.card_look(part)
if dK~=nil and part.forge~=nil and OF.util.asks(OF.spawner,"with_look_value")then
ok,cE=pcall(OF.spawner.with_look_value,key,dK,F.draw_slot,key,x,y,size,de,id)
else
ok,cE=pcall(F.draw_slot,key,x,y,size,de,id)
end
if ok and cE==true then G.paint_card(id)end
return ok and cE==true
end
G.card_picture=aQ
local function b0(part)
local F=OF.forge
local key=G.card_key(part)
if F==nil or key==nil or type(F.block_slot_pick)~="function"then return false end
return F.block_slot_pick(key)==nil
end
local function ba(Hd,fX,fY,fZ,bb)
local g=N()
local bR=G.crate_cols(bb)
local rows=math.ceil(#bb.slots/bR)
local cZ,cF,dL=196,64,Hd.S.s2
local pad=Hd.S.s3
local w=bR*cZ+(bR-1)*dL+2*pad
local bd=34
local x=floor((fX-w)/2)
local y=floor(fY*0.665)
Hd.plate(x,y,w,pad+bd,{alpha=0.94,strip="accent"})
local mine=G.held_by(bb,g)
local title=mine~=nil and OF.lang.fill("You took: @",OF.lang.t(mine.part.name))or OF.lang.t("The crate - take one part")
Hd.text_mid(title,x+pad,y+pad+bd/2-4,"body",mine~=nil and"good"or"ink",255)
local early=J()<fZ.mark and G.points_g(g)>0
for i,sl in ipairs(bb.slots)do
local col,row=(i-1)%bR,floor((i-1)/bR)
local cM=x+pad+col*(cZ+dL)
local cN=y+pad+bd+row*(cF+dL)
local df=i==S.sel and mine==nil
local bS=sl.holder~=nil and 0.45 or 0.9
local cO=cF-10
if b0(sl.part)then
Hd.plate(cM,cN,cO+10,cF,{alpha=bS*0.3,lit=df,tint=K.KIND_TONE[sl.part.kind]})
Hd.plate(cM+cO+10,cN,cZ-cO-10,cF,{alpha=bS,lit=df,tint=K.KIND_TONE[sl.part.kind]})
else
Hd.plate(cM,cN,cZ,cF,{alpha=bS,lit=df,tint=K.KIND_TONE[sl.part.kind]})
end
Hd.rect(cM,cN,4,cF,K.KIND_TONE[sl.part.kind],sl.holder~=nil and 90 or 255)
local bf=aQ(sl.part,cM+8,cN+5,cO,sl.holder~=nil and 110 or 255,"tlcard"..i)
and cO+14 or 12
local name=Hd.fit(OF.lang.t(sl.part.name),"body",cZ-bf-8)
Hd.text_mid(name,cM+bf,cN+cF*0.34,"body",sl.holder~=nil and"mute"or"ink",255)
local sub
if sl.holder~=nil then
sub=Hd.fit(OF.util.name_safe(O(sl.holder)or"?"),"body",cZ-bf-8)
else
sub=OF.lang.t(K.KIND_WORD[sl.part.kind])
end
Hd.text_mid(sub,cM+bf,cN+cF*0.72,"body",sl.holder~=nil and(sl.holder==g and"good"or"mute")
or K.KIND_TONE[sl.part.kind],sl.holder~=nil and 200 or 230)
if df then
Hd.rect(cM,cN+cF-3,cZ,3,"accent",255)
end
end
if mine==nil then
local d9=bb.slots[S.sel]
local line=d9~=nil and OF.lang.t(d9.part.blurb)or""
line=Hd.fit(line,"body",w-2*pad-Hd.ink_width(title,"body")-24)
Hd.text_mid(line,x+w-pad-Hd.ink_width(line,"body"),y+pad+bd/2-4,"body","mute",255)
if early then
Hd.state_line("tlearly",OF.lang.t("The last on the board pick first"),{prio=40,tone="mute"})
end
if OF.util.asks(Hd,"prompt")then Hd.prompt("jump",OF.lang.t("Take"))end
end
end
G.LEGEND={
{"move","Move"},
{{pad="R+LStick",key="R+Move",literal=true},"Raise / lower"},
{"dpadup","Up"},
{"dpaddown","Down"},
{"attack","Turn"},
{"camera","View"},
{"jump","Set"},
}
function G.legend_list(part)
local list={}
for _,c_ in ipairs(G.LEGEND)do
local word=c_[2]
if c_[1]=="attack"and part~=nil and part.byYaw~=nil then word=part.quarter and"Turn / colour"or"Colour"end
list[#list+1]={c_[1],OF.lang.t(word)}
end
return list
end
function G.draw_legend(b1,fj,fk,dM,part)
if not OF.util.asks(b1,"hint_row")or not OF.util.asks(b1,"hint_row_width")then return end
local list=G.legend_list(part)
local w=b1.hint_row_width(list)
local size=b1.HINT_SIZE or 22
local pad=b1.S.s2
local out={x=0,y=0,z=0}
local x,y
if OF.util.world_screen({x=dM.sx,y=dM.sy-40,z=dM.sz},out)then
x,y=floor(out.x-w/2),floor(out.y+46)
else
x,y=floor((fj-w)/2),floor(fk*0.62)
end
x=ak(x,b1.MARGIN+pad,fj-b1.MARGIN-pad-w)
y=ak(y,b1.MARGIN+pad,floor(fk*0.66))
b1.plate(x-pad,y-pad,w+2*pad,size+2*pad,{alpha=0.82})
b1.hint_row(list,x,y,255)
end
local function bT(bs,sw,sh,f_,f,d1)
local g=N()
local sl=G.held_by(d1,g)
local t=J()
for og,c in pairs(S.cursors)do
if c.u==f_.run and t-(c.at or 0)<45 then
local col=c.v==1 and{120,230,140}or{240,110,100}
OF.util.world_ring({x=c.x,y=c.y+4,z=c.z},90,20,2,col[1],col[2],col[3],200)
local part=K.PARTS[c.k or 0]
local name=O(og)
if name~=nil then
local out={x=0,y=0,z=0}
if OF.util.world_screen({x=c.x,y=c.y+220,z=c.z},out)then
local label=bs.fit(OF.util.name_safe(name),"body",220)
if part~=nil then label=label.." - "..OF.lang.t(part.name)end
local lw=bs.ink_width(label,"body")+16
bs.plate(floor(out.x-lw/2),floor(out.y-14),lw,28,{alpha=0.75})
bs.text_mid(label,floor(out.x-lw/2)+8,floor(out.y),"body","ink",255)
end
end
end
end
if sl==nil then return end
local ab=S.cur
if sl.state=="p"then
bs.state_line("tlset",OF.lang.t("Set - wait for the others"),{prio=45,tone="good",colour=true})
return
end
if ab==nil then return end
local dN=ab.ok and"good"or"bad"
local c0=ab.ok and{120,230,140}or{240,110,100}
OF.util.world_ring({x=ab.sx,y=ab.sy+4,z=ab.sz},aM(80,sl.part.r),28,3,c0[1],c0[2],c0[3],230)
if sl.part.key=="bomb"then
OF.util.world_ring({x=ab.sx,y=ab.sy+4,z=ab.sz},K.BOMB_REACH,36,2,255,200,90,160)
end
if aj(ab.y-ab.sy)>20 then
OF.util.world_ring({x=ab.x,y=ab.y,z=ab.z},40,12,2,230,230,230,150)
end
if sl.part.look=="thwomp"then
local d2=OF.util.optional("find_floor_height",nil,ab.sx,ab.sy-20,ab.sz)
if type(d2)=="number"and d2>-10000 and ab.sy-d2<=K.CRUSH.most then
OF.util.world_ring({x=ab.sx,y=d2+4,z=ab.sz},K.CRUSH.half,24,2,255,200,90,200)
end
end
G.draw_legend(bs,sw,sh,ab,sl.part)
local pad=bs.S.s3
local lines={
{OF.lang.t(sl.part.name).." - "..OF.lang.t(sl.part.blurb),"ink"},
{ab.ok and OF.lang.t("Set it here")or OF.lang.t(ab.why or"Not here"),dN},
}
local w=0
for _,l in ipairs(lines)do w=aM(w,bs.ink_width(l[1],"body"))end
w=floor(min(w+2*pad+24,sw-2*bs.MARGIN))
local h=pad*2+#lines*30
local x=floor((sw-w)/2)
local y=floor(sh-bs.MARGIN-h)
if OF.util.asks(OF.util,"in_round_corner")and OF.util.in_round_corner(x,y,w,h)then
local _,top=OF.util.round_meter_box(sw,sh)
y=floor(top-2*sh/240-h-1)
end
bs.plate(x,y,w,h,{alpha=0.94,strip=ab.ok and"good"or"bad"})
for i,l in ipairs(lines)do
bs.text_mid(bs.fit(l[1],"body",w-2*pad),x+pad,y+pad+(i-0.5)*30,"body",l[2],255)
end
end
local function b2(aZ,eG,eH,fl)
local bU=G.report()
if bU==nil or bU.run~=fl.run then return end
local list={}
for g,row in pairs(bU.rows)do
local name=O(g)
if name~=nil then list[#list+1]={g=g,row=row,name=name,points=G.points_g(g)}end
end
table.sort(list,function(a,b)
if a.points~=b.points then return a.points>b.points end
return a.g<b.g
end)
local most=min(#list,8)
if most==0 then return end
local pad,ax=aZ.S.s3,34
local cG,aR=220,420
local w=min(eG-2*aZ.MARGIN,cG+aR+120+2*pad)
local h=pad*2+40+most*ax+34
local x,y=floor((eG-w)/2),floor(eH-aZ.MARGIN-52-h)
if OF.util.asks(OF.util,"in_round_corner")and OF.util.in_round_corner(x,y,w,h)then
local _,top=OF.util.round_meter_box(eG,eH)
y=floor(top-2*eH/240-h-1)
end
local a2=bU.verdict=="n"and"accent"or"warn"
aZ.plate(x,y,w,h,{alpha=0.95,strip=a2})
local eI=bU.verdict=="e"and OF.lang.t("Too easy - no points this run")
or(bU.verdict=="z"and OF.lang.t("Nobody made it - no points this run")
or OF.lang.fill("Run @ - first to @ points",tostring(bU.run),tostring(G.target())))
aZ.text_mid(eI,x+pad,y+pad+16,"body",a2,255)
local target=G.target()
local scale=aR/aM(target,1)
local dO=ak((J()-fl.mark)/45,0,1)
for i=1,most do
local e=list[i]
local c1=y+pad+40+(i-1)*ax
local dn=e.row.res=="h"and"good"or(e.row.res=="d"and"bad"or"mute")
aZ.rect(x+pad,c1+6,6,ax-12,dn,255)
aZ.text_mid(aZ.fit(OF.util.name_safe(e.name),"body",cG-20),x+pad+14,c1+ax/2,"body",
e.g==N()and"accent"or"ink",255)
local dp=x+pad+cG
local before=e.points-e.row.total
aZ.rect(dp,c1+8,aR,ax-16,"shade",160)
aZ.rect(dp,c1+8,floor(min(aR,before*scale)),ax-16,"silver",230)
local at=before
for _,eJ in ipairs(K.AWARDS)do
local c2=(e.row[eJ]or 0)*K.PTS[eJ]*dO
if c2>0 then
local x0=dp+floor(min(aR,at*scale))
local x1=dp+floor(min(aR,(at+c2)*scale))
if x1>x0 then aZ.rect(x0,c1+8,x1-x0,ax-16,K.AWARD_TONE[eJ],255)end
at=at+c2
end
end
aZ.rect(dp+floor(min(aR,target*scale))-1,c1+4,2,ax-8,"gold",255)
local cH=tostring(e.points)
if e.row.total>0 then cH=cH.."  +"..tostring(e.row.total)end
aZ.text_mid(cH,dp+aR+12,c1+ax/2,"body",e.row.total>0 and"good"or"mute",255)
end
local kx=x+pad
local ky=y+h-pad-12
for _,eK in ipairs(K.AWARDS)do
local word=OF.lang.t(K.AWARD_NAME[eK]).." "..tostring(K.PTS[eK])
aZ.rect(kx,ky-6,12,12,K.AWARD_TONE[eK],255)
aZ.text_mid(word,kx+18,ky,"body","mute",255)
kx=kx+30+aZ.ink_width(word,"body")
if kx>x+w-60 then break end
end
end
function mode.hud()
local f,aw=G.field(),G.state()
local c3=OF.hud
if f==nil or aw==nil or c3==nil or not OF.util.asks(c3,"plate")then return end
if not G.here_ok(0)then
OF.gamemodes.away_banner("The course is somewhere else")
return
end
djui_hud_set_resolution(RESOLUTION_DJUI)
local d3,d4=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local g=N()
local left=G.left(aw)
local running=G.runs(aw,g)
local word=cD[aw.phase]or""
if aw.phase=="r"and S.result=="out"then word=S.cause or"Out"end
if aw.phase=="r"and S.result=="home"then word="Home"end
if not running and aw.phase~="s"then word="Next run"end
local dP=(aw.phase=="r"and S.result==nil)and"accent"or(S.result=="home"and"good"or"cold")
if S.result=="out"and aw.phase=="r"then dP="mute"end
local counts=aw.phase~="s"and not(aw.phase=="r"and S.result~=nil)
c3.state_line("tlstep",OF.lang.t(word),{prio=60,tone=dP,figure=counts and left or nil,
urgent=(aw.phase=="r"or aw.phase=="p"or aw.phase=="c")and left<=5,
colour=S.result=="home"and aw.phase=="r"})
local bg=G.crate()
if running and aw.phase=="c"and bg~=nil and bg.run==aw.run then
ba(c3,d3,d4,aw,bg)
elseif aw.phase=="p"and bg~=nil then
bT(c3,d3,d4,aw,f,bg)
elseif aw.phase=="g"and running then
c3.state_line("tlready",OF.lang.fill("Run @",tostring(aw.run)),{prio=40,tone="mute"})
elseif aw.phase=="s"then
b2(c3,d3,d4,aw)
end
local ao={}
for _,entry in ipairs(OF.util.connected_players())do
local d5=entry.localIndex
local fm=gNetworkPlayers[d5]
local role=OF.gamemodes.role(d5)
if fm~=nil and(role==K.ROLE_RUN or role==K.ROLE_OUT or role==K.ROLE_HOME)then
local mark=""
if aw.phase=="r"then
mark=role==K.ROLE_HOME and" *"or(role==K.ROLE_OUT and" x"or"")
end
ao[#ao+1]={name=fm.name,score=G.points_of(d5),localIndex=d5}
ao[#ao].right=tostring(ao[#ao].score)..mark
end
end
table.sort(ao,function(a,b)
if a.score~=b.score then return a.score>b.score end
return a.localIndex<b.localIndex
end)
if OF.util.asks(OF.gamemodes,"board_cap")then
ao=OF.gamemodes.board_cap(ao,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(d3*0.03,d4*0.24,OF.lang.fill("Points - to @",tostring(G.target())),
ao,{width=200,column=150})
end
function mode.cleanup()
G.clear_world()
G.let_camera_go()
if T~=nil then T:clear()end
if P~=nil then P:clear()end
if S.watching and OF.util.asks(OF.spectate,"stop")then OF.spectate.stop()end
S.watching,S.cur,S.cam,S.result,S.myRun,S.cursors=false,nil,nil,nil,0,{}
if OF.util.is_host()then
for _,k in ipairs({K.AT_KEY,K.STATE_KEY,K.CRATE_KEY,K.POINTS_KEY,K.REPORT_KEY,K.DONE_KEY})do
OF.util.publish(k,nil)
end
for _,k in ipairs(K.PIECE_KEYS)do OF.util.publish(k,nil)end
end
H.points,H.miss,H.dry,H.pieces,H.run,H.crate={},{},0,{},0,nil
if(OF.gamemodes.role(0)==K.ROLE_OUT or OF.gamemodes.role(0)==K.ROLE_HOME)
and OF.gamemodes.state()~=OF.gamemodes.OFF then
OF.gamemodes.set_role(0,K.ROLE_RUN)
end
OF.util.publish_row(0,"ofTlMe",nil)
return true
end
function mode.death_place()
local f=G.field()
if f==nil then return nil end
local eM=G.state()
local m=gMarioStates[0]
if eM~=nil and eM.phase=="r"and G.runs(eM,N())and S.result==nil
and OF.gamemodes.role(0)==K.ROLE_RUN and m~=nil then
S.fellOut=false
aO(m,"Fell",nil)
end
local x,y,z=G.start_spot(f,N())
return{x=x,y=y+10,z=z}
end
OF.gamemodes.hook("trapline",HOOK_ON_LEVEL_INIT,function()
built,aG,ah,aH,aI={},nil,{},nil,{}
aS,T,P=nil,nil,nil
G.thwomp_forget()
if OF.util.asks(OF.spawner,"local_clear")then OF.spawner.local_clear()end
end)
mode.end_stat=OF.gamemodes.board_stat
function mode.subround()
local fo=G.state()
return fo~=nil and fo.run or 0
end
OF.gamemodes.register(mode)
