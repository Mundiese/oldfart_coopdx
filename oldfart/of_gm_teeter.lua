OF=OF or{}
OF.teeter=OF.teeter or{}
local G=OF.teeter
local K={}
G.K=K
K.KEY="teeter"
K.ROLE="building"
K.AT_KEY="ofM_TtAt"
K.SEAT_KEY="ofM_TtSeat"
K.FX_KEY="ofM_TtFx"
K.SPELL_KEY="ofM_TtSpell"
K.CUR_KEY="ofTtCur"
K.ASK_PLACE="ttplace"
K.TOWER_KEYS={"ofM_TtT1","ofM_TtT2","ofM_TtT3","ofM_TtT4","ofM_TtT5","ofM_TtT6","ofM_TtT7","ofM_TtT8"}
K.ASK_CAST="ttcast"
K.PH_KEY="ofM_TtPh"
K.PACKET_POSE="ttPose"
K.CELL=100
K.BASE_HALF=12
K.COL_SPREAD=6
K.MAX_TOWERS=8
K.MAX_BRICKS=60
K.GOALS={mid=20,low=14,high=26}
K.MAGIC_EVERY=6
K.LIVES=3
K.MORTAR_BRICKS=3
K.PAD_GAP=1400
K.PAD_TOP=900
K.BUILD_HALF=600
K.MARK_Z=-64
K.GLINT_RUN=120
K.GLINT_REST=75
K.DEBRIS_LOW=-300
K.CLOUD_UNDER=22
K.CLOUD_SCALE=0.8
K.SPAWN_ROWS=5
K.FALL=160/30
K.SOFT=6
K.REPEAT_FIRST,K.REPEAT_NEXT=10,4
K.DASH=2
K.DASH_SHAKE=8
K.TUCK_TOL=40
K.LOCK=15
K.LOCK_RESETS=4
K.DASH_BUFFER=8
K.DIZZY=45
K.CUR_EVERY=5
K.CAM_BACK,K.CAM_UP,K.CAM_EASE=1950,260,0.12
K.CAM_SPEEDS={0.3,0.3,0.8,0.3}
K.CLOUD_OUT=3.5*100+230
K.SWAY_MOST=0.07
K.SWAY_KICK=0.018
K.SWAY_DECAY=0.965
K.SWAY_RATE=0.16
G.SHAPES={
{key="i",cells={{0,0},{1,0},{2,0},{3,0}}},
{key="o",cells={{0,0},{1,0},{0,1},{1,1}}},
{key="t",cells={{0,0},{1,0},{2,0},{1,1}}},
{key="s",cells={{0,0},{1,0},{1,1},{2,1}}},
{key="z",cells={{1,0},{2,0},{0,1},{1,1}}},
{key="l",cells={{0,0},{1,0},{2,0},{2,1}}},
{key="j",cells={{0,0},{1,0},{2,0},{0,1}}},
}
K.TOWER_TINT={
{236,92,84},{84,150,240},{96,204,104},{242,196,64},
{186,104,232},{64,210,214},{244,148,64},{236,120,190},
}
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function normalise(cells)
local mx,my=math.huge,math.huge
for _,c in ipairs(cells)do
if c[1]<mx then mx=c[1]end
if c[2]<my then my=c[2]end
end
local out={}
for _,c in ipairs(cells)do out[#out+1]={c[1]-mx,c[2]-my}end
table.sort(out,function(a,b)return a[1]<b[1]or(a[1]==b[1]and a[2]<b[2])end)
return out
end
local function bt(a,b)
if#a~=#b then return false end
for i=1,#a do
if a[i][1]~=b[i][1]or a[i][2]~=b[i][2]then return false end
end
return true
end
local function bg()
for _,shape in ipairs(G.SHAPES)do
shape.turns,shape.look={},{}
local ad={}
local bO=normalise(shape.cells)
for r=0,3 do
shape.turns[r]=bO
local found=nil
for i,d in ipairs(ad)do if bt(d,bO)then found=i end end
if found==nil then
ad[#ad+1]=bO
found=#ad
end
shape.look[r]=found-1
local aY={}
for _,c in ipairs(bO)do aY[#aY+1]={-c[2],c[1]}end
bO=normalise(aY)
end
shape.distinct=#ad
end
end
bg()
function G.cells_of(shape,turn,col,row,big)
local s=G.SHAPES[shape+1]
if s==nil then return{}end
local out={}
for _,c in ipairs(s.turns[turn%4])do
if big then
for dx=0,1 do
for dy=0,1 do
out[#out+1]={col+2*(2*c[1]+dx),row+2*c[2]+dy}
end
end
else
out[#out+1]={col+2*c[1],row+c[2]}
end
end
return out
end
function G.width_of(shape,turn,big)
local w=0
for _,c in ipairs(G.cells_of(shape,turn,0,0,big))do
if c[1]+2>w then w=c[1]+2 end
end
return w
end
local aZ="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local aH={}
for i=1,64 do aH[aZ:sub(i,i)]=i-1 end
function G.pack(p)
local v=(p.shape&7)|((p.turn&3)<<3)|(((p.col+32)&63)<<5)
|((p.row&127)<<11)|((p.big and 1 or 0)<<18)|((p.mortar and 1 or 0)<<19)
local out={}
for i=3,0,-1 do
local d=(v>>(6*i))&63
out[#out+1]=aZ:sub(d+1,d+1)
end
return table.concat(out)
end
function G.unpack(text,at)
at=at or 1
local v=0
for i=0,3 do
local d=aH[text:sub(at+i,at+i)]
if d==nil then return nil end
v=(v<<6)|d
end
return{shape=v&7,turn=(v>>3)&3,col=((v>>5)&63)-32,
row=(v>>11)&127,big=((v>>18)&1)==1,mortar=((v>>19)&1)==1}
end
function G.list_of(text)
local out={}
if type(text)~="string"then return out end
for at=1,#text-3,4 do
local p=G.unpack(text,at)
if p==nil or p.shape>6 then break end
out[#out+1]=p
end
return out
end
function G.shape_at(seed,k)
local h=((seed or 1)*2654435761+(k+1)*40503)&0x7FFFFFFF
h=(h~(h>>13))*1103515245&0x7FFFFFFF
return(h>>8)%7
end
local function N(h,row)return row*256+(h+64)end
function G.replay(list,rules)
local bi={}
local bN={bricks={},tall=0,lost=0,lives=K.LIVES,lean=0,out=false}
local function free(cells)
for _,c in ipairs(cells)do
if c[2]<0 or bi[N(c[1],c[2])]~=nil or bi[N(c[1]+1,c[2])]~=nil then
return false
end
end
return true
end
local function bj(h)return h>=0 and h<K.BASE_HALF end
local function mark(cells,v)
for _,c in ipairs(cells)do
bi[N(c[1],c[2])]=v
bi[N(c[1]+1,c[2])]=v
end
end
local function a_(b,why)
b.kept,b.why=false,why
if why=="out"then return end
bN.lost=bN.lost+1
if rules=="survival"then
bN.lives=bN.lives-1
if bN.lives<=0 then bN.out=true end
end
end
local function c2(cells,self)
local lo,hi=nil,nil
for _,c in ipairs(cells)do
for d=0,1 do
local h=c[1]+d
local under=c[2]==0 and bj(h)
if c[2]>0 then
local v=bi[N(h,c[2]-1)]
under=v~=nil and v~=self
end
if under then
if lo==nil or h<lo then lo=h end
if hi==nil or h>hi then hi=h end
end
end
end
return lo,hi
end
local function bP(cells)
local cr=0
for _,c in ipairs(cells)do cr=cr+c[1]+1 end
return cr,#cells
end
local function a0(cZ,n,lo,hi)
return lo~=nil and lo*n<cZ and cZ<(hi+1)*n
end
local function cs()
local best,at=-1,nil
for i,b in ipairs(bN.bricks)do
if b.kept then
local t=-1
for _,c in ipairs(b.cells)do if c[2]>t then t=c[2]end end
if t>=best then best,at=t,i end
end
end
return at
end
for i,p in ipairs(list)do
local b={p=p,kept=true,cells=G.cells_of(p.shape,p.turn,p.col,p.row,p.big)}
bN.bricks[#bN.bricks+1]=b
if bN.out then
a_(b,"out")
elseif not free(b.cells)then
a_(b,"blocked")
else
local lo,hi=c2(b.cells,nil)
if lo==nil then
a_(b,"fell")
else
local c_,n=bP(b.cells)
if not p.mortar and not a0(c_,n,lo,hi)then
b.tip=(c_<lo*n)and-1 or 1
a_(b,"tipped")
else
mark(b.cells,i)
for _=1,2 do
local bu,tn,bQ,ce=0,0,nil,nil
for _,kb in ipairs(bN.bricks)do
if kb.kept then
local s2,n2=bP(kb.cells)
bu,tn=bu+s2,tn+n2
for _,c in ipairs(kb.cells)do
if c[2]==0 then
for d=0,1 do
if bj(c[1]+d)then
if bQ==nil or c[1]+d<bQ then bQ=c[1]+d end
if ce==nil or c[1]+d>ce then ce=c[1]+d end
end
end
end
end
end
end
if tn==0 or a0(bu,tn,bQ,ce)then break end
local ti=cs()
if ti==nil then break end
local tb=bN.bricks[ti]
mark(tb.cells,nil)
tb.tip=(bu<(bQ or 0)*tn)and-1 or 1
a_(tb,"shed")
end
end
end
end
end
local b_,cQ,bk,bR=0,0,nil,nil
for _,b in ipairs(bN.bricks)do
if b.kept then
for _,c in ipairs(b.cells)do
if c[2]+1>bN.tall then bN.tall=c[2]+1 end
b_,cQ=b_+c[1]+1,cQ+1
if c[2]==0 then
for d=0,1 do
local h=c[1]+d
if h>=0 and h<K.BASE_HALF then
if bk==nil or h<bk then bk=h end
if bR==nil or h>bR then bR=h end
end
end
end
end
end
end
if cQ>0 and bk~=nil then
local dt=(bk+bR+1)/2
local half=math.max(1,(bR+1-bk)/2)
bN.lean=math.max(-1,math.min(1,(b_/cQ-dt)/half))
end
bN.occ=bi
return bN
end
function G.rest_row(er,shape,turn,col,big,ck)
local c0=er~=nil and er.occ or{}
local function fits(row)
for _,c in ipairs(G.cells_of(shape,turn,col,row,big))do
if c[2]<0 or c0[N(c[1],c[2])]~=nil or c0[N(c[1]+1,c[2])]~=nil then
return false
end
end
return true
end
local row=math.max(0,ck)
while not fits(row)and row<127 do row=row+1 end
while row>0 and fits(row-1)do row=row-1 end
return row
end
function G.free_at(es,shape,turn,col,row,big)
local c1=es~=nil and es.occ or{}
for _,c in ipairs(G.cells_of(shape,turn,col,row,big))do
if c[2]>=0 and(c1[N(c[1],c[2])]~=nil or c1[N(c[1]+1,c[2])]~=nil)then
return false
end
end
return true
end
local bl,aT=nil,nil
function G.field()
local at=gGlobalSyncTable[K.AT_KEY]
if type(at)~="string"or at==""then return nil end
if at~=bl then bl,aT=at,G.field_read(at)end
return aT
end
function G.field_read(at)
local place,level,area,n,c3,rules,seed,ct=
string.match(at,"^(%S+) (%-?%d+) (%-?%d+) (%d+) (%d+) (%a+) (%d+) ?(%a*)$")
if place==nil then return nil end
return{place=place,level=tonumber(level),area=tonumber(area),towers=tonumber(n),
goal=tonumber(c3),rules=rules,seed=tonumber(seed),key=at,
physics=ct=="physics"}
end
function G.here_ok(f)
local c4=gNetworkPlayers[0]
return f~=nil and c4~=nil and c4.currLevelNum==f.level and c4.currAreaIndex==f.area
end
function G.slot_x(s)
return(s-(K.MAX_TOWERS+1)/2)*K.PAD_GAP
end
function G.slot_of(n,t)
n=math.max(1,math.min(K.MAX_TOWERS,n or 1))
return(K.MAX_TOWERS-n)//2+t
end
function G.pad_at(f,t)
local n=f.towers or 1
return G.slot_x(G.slot_of(n,t)),K.PAD_TOP,0
end
function G.row_middle(f)
local a=G.pad_at(f,1)
local b=G.pad_at(f,f.towers or 1)
return(a+b)/2
end
function G.marked_rows(f)
local out={}
for row=K.MAGIC_EVERY,f.goal-1,K.MAGIC_EVERY do out[#out+1]={row=row,gold=false}end
out[#out+1]={row=f.goal,gold=true}
return out
end
function G.cell_world(f,t,h,row)
local dU,py,dV=G.pad_at(f,t)
return dU+(h-K.BASE_HALF/2)*K.CELL/2,py+row*K.CELL,dV
end
function G.seat_of(ax)
local s=gGlobalSyncTable[K.SEAT_KEY]
if type(s)~="string"then return nil end
local dW=s:sub(ax+1,ax+1)
return tonumber(dW)
end
function G.members(t)
local s=gGlobalSyncTable[K.SEAT_KEY]
local out={}
if type(s)~="string"then return out end
for gi=0,#s-1 do
if tonumber(s:sub(gi+1,gi+1))==t then
for dX=0,(MAX_PLAYERS or 16)-1 do
local c5=gNetworkPlayers[dX]
if c5~=nil and c5.connected and c5.globalIndex==gi then out[#out+1]=gi end
end
end
end
return out
end
function G.tower_text(t)return gGlobalSyncTable[K.TOWER_KEYS[t]or""]or""end
function G.builder_of(t,count)
local aP=G.members(t)
if#aP==0 then return nil end
local f=G.field~=nil and G.field()or nil
local off=f~=nil and math.tointeger(f.seed)~=nil and(f.seed+t*7)or 0
return aP[((count+off)%#aP)+1]
end
G.leftAt={}
function G.left_lately(t)
local at=G.leftAt[t]
if at==nil then return false end
return OF.gamemodes.since_start()-at<(tonumber(OF.gamemodes.DROP_GRACE)or 0)
end
function G.turn_of(t,count)
local who=G.builder_of(t,count)
if who==nil then return nil end
local f=G.field~=nil and G.field()or nil
if f==nil then return who end
local a1={}
local bn=false
for _,c6 in ipairs(G.members(t))do
for du=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[du]
if np~=nil and np.connected and np.globalIndex==c6 then
if OF.gamemodes.role(du)==K.ROLE and np.currLevelNum==f.level
and np.currAreaIndex==f.area then
a1[#a1+1]=c6
if c6==who then bn=true end
end
break
end
end
end
if bn or#a1==0 then return who end
local off=math.tointeger(f.seed)~=nil and(f.seed+t*7)or 0
return a1[((count+off)%#a1)+1]
end
function G.fx_of(t)
local s=gGlobalSyncTable[K.FX_KEY]
if type(s)~="string"or#s<t*2 then return false,0 end
return s:sub(2*t-1,2*t-1)=="1",tonumber(s:sub(2*t,2*t))or 0
end
function G.spell_of(t)
local s=gGlobalSyncTable[K.SPELL_KEY]
if type(s)~="string"or#s<t then return nil end
local c7=s:sub(t,t)
if c7=="m"or c7=="b"then return c7 end
return nil
end
local ai={}
function G.restarted(old,new)
return type(old)=="string"and type(new)=="string"and new:sub(1,#old)~=old
end
function G.tower(f,t)
if f~=nil and f.physics then return G.ph_tower(f,t)end
local text=G.tower_text(t)
local r=ai[t]
if r~=nil and r.text==text and r.rules==f.rules then return r.T end
local et=G.replay(G.list_of(text),f.rules)
ai[t]={text=text,rules=f.rules,T=et}
return et
end
K.PH_SUB,K.PH_ITER=4,10
K.PH_LOST_Y=-150
K.PH_LOST_X=1500
K.PH_STREAM_AWAKE,K.PH_STREAM_ASLEEP=3,30
K.PH_LIFE_GAP=60
K.PH_STAND=60
K.PH_LAND_V=160
K.PH_EASE=0.5
local J={worlds={},poses={},ver={},standing={},lastLoss={},st=nil,sentAt={},said=nil}
G.PH=J
function G.ph_reset()
J.worlds,J.poses,J.ver,J.standing,J.lastLoss,J.st,J.sentAt,J.said={},{},{},{},{},nil,{},nil
end
function G.ph_origin(p)
return(p.col-K.BASE_HALF/2)*K.CELL/2,p.row*K.CELL
end
function G.ph_cells(p,a2)
local cells=G.cells_of(p.shape,p.turn,p.col,p.row,p.big)
if a2==nil then return cells end
local ox,oy=G.ph_origin(p)
local c,s=math.cos(a2.a),math.sin(a2.a)
local out={}
for _,cu in ipairs(cells)do
local dv=(cu[1]-K.BASE_HALF/2)*K.CELL/2+K.CELL/2-ox
local dw=cu[2]*K.CELL+K.CELL/2-oy
local wx=a2.x+c*dv-s*dw
local wy=a2.y+s*dv+c*dw
out[#out+1]={math.floor((wx-K.CELL/2)/(K.CELL/2)+0.5)+K.BASE_HALF/2,
math.floor((wy-K.CELL/2)/K.CELL+0.5)}
end
return out
end
function G.ph_pack(cv,cw)
local out={}
for t=1,cw do
local c8=cv[t]or{tall=0,lives=K.LIVES,lost={}}
local bw=math.max(0,math.min(4095,c8.tall))
out[#out+1]=aZ:sub(bw//64+1,bw//64+1)..aZ:sub(bw%64+1,bw%64+1)
local cf=math.max(0,math.min(63,c8.lives))
out[#out+1]=aZ:sub(cf+1,cf+1)
for k=0,9 do
local v=0
for j=0,5 do
if c8.lost[k*6+j+1]then v=v+(1<<j)end
end
out[#out+1]=aZ:sub(v+1,v+1)
end
end
return table.concat(out)
end
function G.ph_unpack(text,t)
local cx={tall=0,lives=K.LIVES,lost={}}
if type(text)~="string"or#text<t*13 then return cx end
local at=(t-1)*13
local function d(i)return aH[text:sub(at+i,at+i)]or 0 end
cx.tall=d(1)*64+d(2)
cx.lives=d(3)
for k=0,9 do
local v=d(4+k)
for j=0,5 do
if(v>>j)&1==1 then cx.lost[k*6+j+1]=true end
end
end
return cx
end
local bo={}
local bS,bp={},{}
local function bq(t,text)
local c=bS[t]
if c==nil or c.text~=text then
if c~=nil and G.restarted(c.text,text)then
J.poses[t]={}
J.ver[t]=(J.ver[t]or 0)+1
end
c={text=text,list=G.list_of(text),cells={}}
bS[t]=c
end
return c
end
local function b0(key,t)
local c=bp[t]
if c==nil or c.key~=key then
c={key=key,st=G.ph_unpack(key,t)}
bp[t]=c
end
return c.st
end
local function ak(kept,i,p,a3)
local c=kept[i]
if a3==nil then
if c==nil or c.posed then
c={posed=false,cells=G.ph_cells(p,nil)}
kept[i]=c
end
return c.cells
end
local x,y,a=a3.x,a3.y,a3.a
if c==nil or not c.posed or c.x~=x or c.y~=y or c.a~=a then
c={posed=true,x=x,y=y,a=a,cells=G.ph_cells(p,a3)}
kept[i]=c
end
return c.cells
end
function G.ph_tower(f,t)
local text=G.tower_text(t)
local key=gGlobalSyncTable[K.PH_KEY]or""
local ver=J.ver[t]or 0
local c=bo[t]
if c~=nil and c.text==text and c.key==key and c.ver==ver and c.rules==f.rules then return c.T end
local cR=b0(key,t)
local read=bq(t,text)
local bx=J.poses[t]or{}
if c~=nil and c.text==text and c.key==key and c.rules==f.rules then
local same=true
for i,p in ipairs(read.list)do
local b=c.T.bricks[i]
if b==nil or b.pose~=bx[i]or b.cells~=ak(read.cells,i,p,bx[i])then
same=false
break
end
end
if same then
c.ver=ver
return c.T
end
end
local c9={bricks={},tall=cR.tall,lost=0,lives=cR.lives,lean=0,physics=true,
out=f.rules=="survival"and cR.lives<=0}
local cy={}
local b1,cS,br,bT=0,0,nil,nil
for i,p in ipairs(read.list)do
local b={p=p,kept=not cR.lost[i],pose=bx[i]}
b.cells=ak(read.cells,i,p,b.pose)
if b.kept then
for _,aD in ipairs(b.cells)do
cy[N(aD[1],aD[2])]=i
cy[N(aD[1]+1,aD[2])]=i
b1,cS=b1+aD[1]+1,cS+1
if aD[2]==0 then
for dY=0,1 do
local h=aD[1]+dY
if h>=0 and h<K.BASE_HALF then
if br==nil or h<br then br=h end
if bT==nil or h>bT then bT=h end
end
end
end
end
else
b.why="fell"
c9.lost=c9.lost+1
end
c9.bricks[i]=b
end
if cS>0 and br~=nil then
local dA=(br+bT+1)/2
local half=math.max(1,(bT+1-br)/2)
c9.lean=math.max(-1,math.min(1,(b1/cS-dA)/half))
end
c9.occ=cy
bo[t]={text=text,key=key,ver=ver,rules=f.rules,T=c9}
return c9
end
local function cl(ex)
local b2=0
for _,b in ipairs(ex.bricks)do
if b.kept then
for _,cz in ipairs(b.cells)do
if cz[2]+1>b2 then b2=cz[2]+1 end
end
end
end
return b2
end
local function b3(ey,p)
local count,best,at={},0,nil
for _,aQ in ipairs(G.cells_of(p.shape,p.turn,p.col,p.row,p.big))do
if aQ[2]==p.row then
for dd=0,1 do
local who=(aQ[2]==0 and aQ[1]+dd>=0 and aQ[1]+dd<K.BASE_HALF)and"pad"
or ey.occ[N(aQ[1]+dd,aQ[2]-1)]
if who~=nil then
count[who]=(count[who]or 0)+1
if count[who]>best then best,at=count[who],who end
end
end
end
end
return at
end
local function bU(v)
local out={}
for i=3,0,-1 do
local d=(v>>(6*i))&63
out[#out+1]=aZ:sub(d+1,d+1)
end
return table.concat(out)
end
function G.ph_encode_pose(q)
if q==nil then return"AAAAAA"end
local x=math.max(0,math.min(4095,math.floor((q.x+1024)*2+0.5)))
local y=math.max(0,math.min(4095,math.floor(q.y+512+0.5)))
local a=math.floor(q.a/(2*math.pi)*4096+0.5)%4096
local v=(x<<24)|(y<<12)|a
return bU(v>>24):sub(3,4)..bU(v&0xFFFFFF)
end
function G.ph_decode_pose(text,at)
local v=0
for i=0,5 do
local d=aH[text:sub(at+i,at+i)]
if d==nil then return nil end
v=(v<<6)|d
end
local a=(v&4095)/4096*2*math.pi
if a>math.pi then a=a-2*math.pi end
return{x=((v>>24)&4095)/2-1024,y=((v>>12)&4095)-512,a=a}
end
local function cm(t,n,cT,cA)
local parts={}
for i=1,n do parts[i]=G.ph_encode_pose(cT[i])end
local all=table.concat(parts)
local data={ofp=K.PACKET_POSE,t=t,n=n,z=cA==true,from=0,
s1=all:sub(1,240)}
if#all>240 then data.s2=all:sub(241,480)end
if data.s1==""then data.s1="-"end
OF.packet_stamp(data)
if OF.util.asks(OF.util,"send_area_unreliable")then OF.util.send_area_unreliable(data)end
end
function G.ph_hear(data)
if OF.util.is_host()or data.from~=0 then return end
local f=G.field()
if f==nil or not f.physics then return end
local t=data.t
if t<1 or t>K.MAX_TOWERS then return end
local all=(data.s1 or"")..(data.s2 or"")
local cg=J.poses[t]or{}
J.poses[t]=cg
for i=1,math.min(data.n,K.MAX_BRICKS)do
local q=G.ph_decode_pose(all,(i-1)*6+1)
if q~=nil then cg[i]=q end
end
J.ver[t]=(J.ver[t]or 0)+1
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(K.PACKET_POSE,{round=true,fields={t="int",n="int",z="bool",from="gi",
s1="str",s2="str?"}},G.ph_hear)
end
function G.ph_host(f)
local R2=OF.rigid2d
if R2==nil or type(R2.world)~="function"then return end
J.frame=(J.frame or 0)+1
if J.st==nil then
J.st={}
for t=1,f.towers do J.st[t]=G.ph_unpack(gGlobalSyncTable[K.PH_KEY],t)end
end
local changed=false
local dZ=1/(30*K.PH_SUB)
for t=1,f.towers do
local st=J.st[t]
local list=bq(t,G.tower_text(t)).list
local w=J.worlds[t]
if w==nil then
w={W=R2.world(),n=0,of={}}
local half=K.BASE_HALF*K.CELL/4
w.pad=R2.add(w.W,{{-half,-K.CELL,half,0}},0,0,0,"pad",true)
J.worlds[t]=w
end
local aj=J.poses[t]or{}
J.poses[t]=aj
for i=w.n+1,#list do
local p=list[i]
if not st.lost[i]then
local aI=aj[i]
local x,y=G.ph_origin(p)
local a=0
if aI~=nil then x,y,a=aI.x,aI.y,aI.a end
local cU=R2.rects_of_cells(G.cells_of(p.shape,p.turn,p.col,p.row,p.big),
p.col,p.row,K.CELL/2,K.CELL)
local b=R2.add(w.W,cU,x,y,a,i,false,0,aI~=nil and 0 or-K.PH_LAND_V)
w.of[i]=b
aj[i]=aj[i]or{x=x,y=y,a=a}
if p.mortar then
local under=b3(G.ph_tower(f,t),p)
local into=under=="pad"and w.pad or(under~=nil and w.of[under])or nil
if into~=nil and into~=b then
R2.weld(w.W,into,b)
for _,part in ipairs(into.parts)do
if type(part.tag)=="number"then w.of[part.tag]=into end
end
end
end
end
end
w.n=#list
if not w.W.asleep then
for _=1,K.PH_SUB do R2.step(w.W,dZ,K.PH_ITER)end
end
local aE=nil
for _,b in ipairs(w.W.bodies)do
if not b.fixed and(b.y<K.PH_LOST_Y or math.abs(b.x)>K.PH_LOST_X)then
aE=aE or{}
aE[#aE+1]=b
end
end
if aE~=nil then
for _,b in ipairs(aE)do
for _,part in ipairs(b.parts)do
if type(part.tag)=="number"then st.lost[part.tag]=true end
end
R2.remove(w.W,b)
end
if f.rules=="survival"and J.frame-(J.lastLoss[t]or-1000)>K.PH_LIFE_GAP then
st.lives=math.max(0,st.lives-1)
end
J.lastLoss[t]=J.frame
changed=true
end
if not w.W.asleep or aE~=nil then
for _,b in ipairs(w.W.bodies)do
for _,part in ipairs(b.parts)do
if type(part.tag)=="number"then
local x,y,a=R2.pose(b,part)
local q=aj[part.tag]
if q==nil then q={};aj[part.tag]=q end
q.x,q.y,q.a=x,y,a
end
end
end
J.ver[t]=(J.ver[t]or 0)+1
end
local ez=G.ph_tower(f,t)
local b4=cl(ez)
if b4~=st.tall then st.tall,changed=b4,true end
J.standing[t]=b4>=f.goal and(J.standing[t]or 0)+1 or 0
local every=w.W.asleep and K.PH_STREAM_ASLEEP or K.PH_STREAM_AWAKE
if J.frame-(J.sentAt[t]or-1000)>=every and#list>0 then
J.sentAt[t]=J.frame
cm(t,#list,aj,w.W.asleep)
end
end
if changed or J.said==nil then
local text=G.ph_pack(J.st,f.towers)
if text~=J.said then
J.said=text
OF.util.publish(K.PH_KEY,text)
end
end
end
function G.ph_won(f,t)
return(J.standing[t]or 0)>=K.PH_STAND
end
K.TEAM_SIZE={auto=0,solo=1,pairs=2,threes=3,fours=4}
function G.tower_count(players,pick)
players=math.max(1,players or 1)
local size=K.TEAM_SIZE[pick or"auto"]or 0
if size==0 then size=players>K.MAX_TOWERS and 2 or 1 end
return math.max(1,math.min(K.MAX_TOWERS,math.ceil(players/size)))
end
local a4={}
local function model(name)
if a4[name]==nil then
a4[name]=at_load("smlua_model_util_get_id",name)or false
end
return a4[name]or nil
end
G.model_of=model
pcall(function()
local names={"of_tt_goal_geo","of_tt_mark_geo","of_tt_glint_geo","of_tt_ghost_geo","of_kit_cloud_geo"}
for _,s in ipairs(G.SHAPES)do
for i=0,s.distinct-1 do names[#names+1]="of_tt_"..s.key..i.."_geo"end
end
for _,n in ipairs(names)do model(n)end
end)
function G.brick_model(shape,turn)
local s=G.SHAPES[shape+1]
if s==nil then return nil end
return model("of_tt_"..s.key..s.look[turn%4].."_geo")
end
local S={towers={},scenery={},debris={},glints={},clouds={},built=nil,frame=0}
G.S=S
local function P(o)
if o==nil or o.activeFlags==0 then return true end
return OF.util.asks(OF.util,"owns")and not OF.util.owns(o)
end
local function O(o)
if not P(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function square(o)
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=0,0,0
o.oMoveAngleYaw,o.oMoveAnglePitch,o.oMoveAngleRoll=0,0,0
if o.header~=nil and o.header.gfx~=nil then
OF.util.optional("vec3s_set",nil,o.header.gfx.angle,0,0,0)
end
end
G.square=square
local function U(bs,x,y,z,scale)
if bs==nil then return nil end
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,bs,x,y,z,nil)
if o~=nil then
square(o)
OF.util.optional("obj_scale",nil,o,scale or(1/4))
end
return o
end
local function bh(t)
local d=S.towers[t]
if d==nil then return end
for _,o in pairs(d.objs)do O(o)end
O(d.cur)
S.towers[t]=nil
end
function G.clear_world()
for t in pairs(S.towers)do bh(t)end
for _,o in ipairs(S.scenery)do O(o)end
for _,d in ipairs(S.debris)do O(d.o)end
for _,o in pairs(S.glints)do O(o)end
for _,o in pairs(S.clouds)do O(o)end
for _,o in pairs(S.ghost or{})do O(o)end
S.towers,S.scenery,S.debris,S.glints,S.clouds,S.built,S.ghost={},{},{},{},{},nil,{}
end
OF.gamemodes.hook("teeter",HOOK_ON_LEVEL_INIT,function()
S.towers,S.scenery,S.debris,S.glints,S.clouds,S.built,S.ghost={},{},{},{},{},nil,{}
ai={}
G.ph_reset()
end)
local function aV(f)
if S.built==f.key then return end
for _,o in ipairs(S.scenery)do O(o)end
for _,o in pairs(S.glints)do O(o)end
S.scenery,S.glints={},{}
local bz=nil
if f.place==G.FALLBACK and OF.util.asks(OF.spawner,"block_geo")then
bz=G.model_of(OF.spawner.block_geo("blkstone2"))
end
for t=1,f.towers do
local px,py,pz=G.pad_at(f,t)
if bz~=nil then
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,bz,px,0,pz,nil)
if o~=nil then
square(o)
OF.util.optional("obj_scale_xyz",nil,o,3.1,py/200,0.8)
S.scenery[#S.scenery+1]=o
end
end
for _,mark in ipairs(G.marked_rows(f))do
local name=mark.gold and"of_tt_goal_geo"or"of_tt_mark_geo"
S.scenery[#S.scenery+1]=U(G.model_of(name),px,py+mark.row*K.CELL,pz)
end
S.glints[t]=U(G.model_of("of_tt_glint_geo"),px,py+f.goal*K.CELL,pz)
end
S.built=f.key
end
function G.glint_at(frame,t)
local cB=K.GLINT_RUN+K.GLINT_REST
local k=(frame+(t or 1)*37)%cB
if k>=K.GLINT_RUN then return-K.BUILD_HALF,0 end
local u=k/K.GLINT_RUN
local x=-K.BUILD_HALF+2*K.BUILD_HALF*u
local size=math.min(1,math.min(u,1-u)*5)
return x,size
end
local function ay(f)
for t,o in pairs(S.glints)do
if not P(o)then
local d_,py,d0=G.pad_at(f,t)
local x,size=G.glint_at(S.frame,t)
o.oPosX,o.oPosY,o.oPosZ=d_+x,py+f.goal*K.CELL,d0
OF.util.optional("obj_scale_xyz",nil,o,0.25*size,0.25*(0.6+0.4*size),0.25)
end
end
end
G.glint_frame=ay
local function az()
local cC={}
for li=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[li]
local dB=gNetworkPlayers[li]
if m~=nil and dB~=nil and dB.connected and G.building(m)then
cC[li]=true
local o=S.clouds[li]
if P(o)then
o=U(G.model_of("of_kit_cloud_geo"),m.pos.x,m.pos.y-K.CLOUD_UNDER,m.pos.z,K.CLOUD_SCALE)
S.clouds[li]=o
end
if not P(o)then
o.oPosX,o.oPosY,o.oPosZ=m.pos.x,m.pos.y-K.CLOUD_UNDER,m.pos.z
end
end
end
for dC,o in pairs(S.clouds)do
if not cC[dC]then
O(o)
S.clouds[dC]=nil
end
end
end
G.cloud_frame=az
local function aJ(f,t,b)
local p=b.p
local x,y,z=G.cell_world(f,t,p.col,p.row)
local o=U(G.brick_model(p.shape,p.turn),x,y,z,p.big and 0.5 or 0.25)
if o==nil then return end
S.debris[#S.debris+1]={o=o,t=0,dir=b.tip or((p.col<K.BASE_HALF/2)and-1 or 1),vy=0}
OF.gamemodes.round_sound_from(o,SOUND_GENERAL_BOX_LANDING)
end
local function a5()
local keep={}
for _,d in ipairs(S.debris)do
local o=d.o
if not P(o)then
d.t=d.t+1
d.vy=d.vy+1.6
o.oPosX=o.oPosX+d.dir*9
o.oPosY=o.oPosY-d.vy
o.oFaceAngleRoll=(o.oFaceAngleRoll-d.dir*0x380)&0xFFFF
o.oFaceAnglePitch=(o.oFaceAnglePitch+0x90)&0xFFFF
if o.oPosY<K.DEBRIS_LOW or d.t>90 then
O(o)
else
keep[#keep+1]=d
end
end
end
S.debris=keep
end
local function am(f,t,dD)
local d=S.towers[t]
local text=G.tower_text(t)
if d==nil then
d={objs={},drawn={},text=nil,seen=0,amp=0,phase=t*0.9}
S.towers[t]=d
end
d.drawn=d.drawn or{}
if G.restarted(d.text,text)then
for i,o in pairs(d.objs)do O(o)d.objs[i]=nil end
d.drawn,d.seen,d.text={},0,nil
end
if d.text~=text then
if d.text~=nil and#dD.bricks>d.seen then
d.amp=d.amp+K.SWAY_KICK
OF.gamemodes.round_sound(SOUND_GENERAL_BOX_LANDING)
end
d.seen,d.text=#dD.bricks,text
end
d.phase=d.phase+K.SWAY_RATE*(1+0.04*dD.tall)
d.amp=d.amp*K.SWAY_DECAY
local aW=0.5*d.amp*math.sin(d.phase)
d.theta=aW
local dE,py,dF=G.pad_at(f,t)
local c,s=math.cos(aW),math.sin(aW)
local b5=OF.util.is_host()and 1 or K.PH_EASE
for i,b in ipairs(dD.bricks)do
local o=d.objs[i]
local dr=d.drawn[i]
if b.kept then
local d1,d2=G.ph_origin(b.p)
local q=b.pose or{x=d1,y=d2,a=0}
if P(o)then
o=U(G.brick_model(b.p.shape,b.p.turn),dE+q.x,py+q.y,dF,b.p.big and 0.5 or 0.25)
d.objs[i]=o
dr={x=q.x,y=q.y,a=q.a}
d.drawn[i]=dr
end
if not P(o)then
dr.x=dr.x+(q.x-dr.x)*b5
dr.y=dr.y+(q.y-dr.y)*b5
local d3=(q.a-dr.a+math.pi)%(2*math.pi)-math.pi
dr.a=dr.a+d3*b5
o.oPosX=dE+dr.x*c-dr.y*s
o.oPosY=py+dr.x*s+dr.y*c
o.oPosZ=dF
o.oFaceAngleRoll=math.floor((dr.a+aW)*0x8000/math.pi)&0xFFFF
end
elseif not P(o)then
local x=dr~=nil and dr.x or 0
S.debris[#S.debris+1]={o=o,t=0,dir=x<0 and-1 or 1,vy=4}
OF.gamemodes.round_sound_from(o,SOUND_GENERAL_BOX_LANDING)
d.objs[i],d.drawn[i]=nil,nil
end
end
for i,o in pairs(d.objs)do
if dD.bricks[i]==nil then
O(o)
d.objs[i],d.drawn[i]=nil,nil
end
end
end
local function bA(f,t)
local cn=G.tower(f,t)
if cn.physics then return am(f,t,cn)end
local d=S.towers[t]
local text=G.tower_text(t)
if d==nil then
d={objs={},text=nil,seen=0,amp=0,phase=t*0.9,lastTheta=nil}
S.towers[t]=d
end
if G.restarted(d.text,text)then
for i,o in pairs(d.objs)do O(o)d.objs[i]=nil end
d.seen,d.text,d.lastTheta=0,nil,nil
end
if d.text~=text then
local bB=d.text~=nil
for i,o in pairs(d.objs)do
local b=cn.bricks[i]
if b==nil or not b.kept then
O(o)
d.objs[i]=nil
end
end
for i,b in ipairs(cn.bricks)do
if b.kept and P(d.objs[i])then
local x,y,z=G.cell_world(f,t,b.p.col,b.p.row)
d.objs[i]=U(G.brick_model(b.p.shape,b.p.turn),x,y,z,b.p.big and 0.5 or 0.25)
end
if i>d.seen and bB then
if not b.kept then aJ(f,t,b)end
d.amp=d.amp+K.SWAY_KICK*(1+3*math.abs(cn.lean))
end
if not b.kept and i<=d.seen and bB and b.why=="shed"and d.shedSeen~=nil
and not d.shedSeen[i]then
aJ(f,t,b)
end
end
d.shedSeen={}
for i,b in ipairs(cn.bricks)do if not b.kept then d.shedSeen[i]=true end end
d.seen,d.text,d.lastTheta=#cn.bricks,text,nil
if bB then OF.gamemodes.round_sound(SOUND_GENERAL_BOX_LANDING)end
end
d.phase=d.phase+K.SWAY_RATE*(1+0.04*cn.tall)
d.amp=d.amp*K.SWAY_DECAY
local da=0.004*math.abs(cn.lean)*math.min(1,cn.tall/8)
local aq=-cn.lean*K.SWAY_MOST*math.min(1,cn.tall/10)+(d.amp+da)*math.sin(d.phase)
d.theta=aq
if d.lastTheta~=nil and math.abs(aq-d.lastTheta)<0.0004 then return end
d.lastTheta=aq
local dG,py,d4=G.pad_at(f,t)
local c,s=math.cos(aq),math.sin(aq)
local db=math.floor(aq*0x8000/math.pi)&0xFFFF
for i,o in pairs(d.objs)do
local b=cn.bricks[i]
if b~=nil and not P(o)then
local x,y=G.cell_world(f,t,b.p.col,b.p.row)
local rx,ry=x-dG,y-py
o.oPosX=dG+rx*c-ry*s
o.oPosY=py+rx*s+ry*c
o.oPosZ=d4
o.oFaceAngleRoll=db
end
end
end
local function a6(f,t)
local d=S.towers[t]
if d==nil then return end
local eA=G.tower(f,t)
local who=G.turn_of(t,#eA.bricks)
local aa=nil
if who~=nil then
for cV=0,(MAX_PLAYERS or 16)-1 do
local dc=gNetworkPlayers[cV]
if dc~=nil and dc.connected and dc.globalIndex==who then
if cV==0 and G.me.brick~=nil then
local b=G.me.brick
aa={shape=b.shape,turn=b.turn,col=b.col,y=b.y,big=b.big}
G.me.shown=aa
elseif cV~=0 then
local row=gPlayerSyncTable[cV]
local v=row~=nil and row[K.CUR_KEY]or nil
if type(v)=="string"then
local sh,tu,d5,yy,d6=string.match(v,"^(%d) (%d) (%-?%d+) (%-?%d+) (%d)$")
if sh~=nil then
aa={shape=tonumber(sh),turn=tonumber(tu),col=tonumber(d5),
y=tonumber(yy),big=d6=="1"}
end
end
end
end
end
end
if aa==nil then
O(d.cur)
d.cur,d.curLook=nil,nil
return
end
local look=aa.shape*8+aa.turn+(aa.big and 4 or 0)*16
if P(d.cur)or d.curLook~=look then
O(d.cur)
local x,y,z=G.cell_world(f,t,aa.col,0)
d.cur=U(G.brick_model(aa.shape,aa.turn),x,y+aa.y,z+4,aa.big and 0.5 or 0.25)
d.curLook=look
end
if not P(d.cur)then
local x,y,z=G.cell_world(f,t,aa.col,0)
local o=d.cur
local tx,ty=x,y+aa.y
o.oPosX=o.oPosX+(tx-o.oPosX)*0.45
if aa==G.me.shown then
o.oPosY=ty
else
o.oPosY=o.oPosY+(ty-o.oPosY)*0.45
end
o.oPosZ=z+4
local a7=G.me
if who~=nil and a7~=nil and(a7.shake or 0)>0 and aa==a7.shown then
a7.shake=a7.shake-1
o.oPosX=tx+((a7.shake%2==0)and 1 or-1)*6*(a7.shake/K.DASH_SHAKE)
end
end
end
local function aK(f,t)
local b=G.me.brick
local cells={}
if b~=nil and b.tower==t and b.rest~=nil and b.y>b.rest*K.CELL+1 then
cells=G.cells_of(b.shape,b.turn,b.col,b.rest,b.big)
end
S.ghost=S.ghost or{}
local bC=(S.towers[t]~=nil and S.towers[t].theta)or 0
local dH,py=G.pad_at(f,t)
local c,s=math.cos(bC),math.sin(bC)
for i=1,math.max(#cells,#S.ghost)do
local b6=cells[i]
local o=S.ghost[i]
if b6==nil then
if not P(o)then O(o)end
S.ghost[i]=nil
else
local x,y,z=G.cell_world(f,t,b6[1],b6[2])
if P(o)then
o=U(G.model_of("of_tt_ghost_geo"),x,y,z)
S.ghost[i]=o
end
if not P(o)then
local dI,dJ=x-dH,y-py
o.oPosX,o.oPosY,o.oPosZ=dH+dI*c-dJ*s,py+dI*s+dJ*c,z
o.oFaceAngleRoll=math.floor(bC*0x8000/math.pi)&0xFFFF
end
end
end
end
G.draw_ghost=aK
local me={brick=nil,dizzy=0,rowAt=-100,rowSaid=nil,hold=0,holdDir=0,
waiting=nil,punch=0,cloudY=nil,shake=0,dashWant=nil,dashLeft=0,dashEarly=false}
G.me=me
function G.forget()
me.brick,me.dizzy,me.rowAt,me.rowSaid,me.hold,me.holdDir=nil,0,-100,nil,0,0
me.waiting,me.punch,me.cloudY=nil,0,nil
me.dashWant,me.dashLeft,me.dashEarly=nil,0,false
me.lastCount=nil
me.lostSeen,me.lostTower=nil,nil
end
local function av()
local dK=gNetworkPlayers[0]
return dK~=nil and dK.globalIndex or 0
end
function G.my_tower()return G.seat_of(av())end
local function aR(value)
if me.rowSaid==value then return end
if value~=""and S.frame-me.rowAt<K.CUR_EVERY then return end
me.rowSaid,me.rowAt=value,S.frame
OF.util.publish_row(0,K.CUR_KEY,value)
end
local function bV(f,t,eu)
local count=#eu.bricks
local co,cD=G.fx_of(t)
local shape=G.shape_at(f.seed,count)
local big=co==true
local w=G.width_of(shape,0,big)
local col=(K.BASE_HALF-w)//2
local b7=eu.tall+K.SPAWN_ROWS+(big and 2 or 0)
me.brick={shape=shape,turn=0,col=col,y=b7*K.CELL,big=big,
mortar=(cD or 0)>0,count=count,tower=t}
end
local function aw(eB,b,d7,d8)
local turn=(b.turn+(d8 or 0))%4
local col=b.col+(d7 or 0)
local w=G.width_of(b.shape,turn,b.big)
if col<-K.COL_SPREAD or col+w>K.BASE_HALF+K.COL_SPREAD then return false end
local r=math.floor(b.y/K.CELL)
local b8=b.y-r*K.CELL
local function free(row)return G.free_at(eB,b.shape,turn,col,row,b.big)end
local y=nil
if b8==0 then
if free(r)then y=b.y end
elseif free(r)and free(r+1)then
y=b.y
elseif b8<=K.TUCK_TOL and free(r)then
y=r*K.CELL
elseif K.CELL-b8<=K.TUCK_TOL and free(r+1)then
y=(r+1)*K.CELL
end
if y==nil then return false end
b.col,b.turn,b.y=col,turn,y
if b.lock~=nil and(b.resets or 0)<K.LOCK_RESETS then
b.lock,b.resets=K.LOCK,(b.resets or 0)+1
end
return true
end
function G.dash(eC,b,dir)
if dir~=1 and dir~=-1 then return false end
return aw(eC,b,K.DASH*dir,0)
end
local function place(b,row)
me.waiting={tower=b.tower,count=b.count,at=S.frame}
local cE=G.pack({shape=b.shape,turn=b.turn,col=b.col,row=row,
big=b.big,mortar=b.mortar})
me.brick=nil
aR("")
G.ask(K.ASK_PLACE,b.tower*1000+b.count,cE)
end
local function aA(dir,early)
me.dashWant,me.dashLeft,me.dashEarly=dir,K.DASH_BUFFER,early==true
end
local function aB()
if me.dashWant~=nil and not me.dashEarly then
me.shake=K.DASH_SHAKE
OF.gamemodes.round_sound(SOUND_MENU_CAMERA_BUZZ)
end
me.dashWant,me.dashLeft,me.dashEarly=nil,0,false
end
local function bD(ev,b,bE)
if bE~=0 then
if G.dash(ev,b,bE)then
me.dashWant,me.dashLeft,me.dashEarly=nil,0,false
OF.gamemodes.round_sound(SOUND_GENERAL_SWISH_AIR or SOUND_ACTION_TWIRL)
else
aA(bE,false)
end
return
end
if me.dashWant==nil then return end
me.dashEarly=false
if G.dash(ev,b,me.dashWant)then
me.dashWant,me.dashLeft=nil,0
OF.gamemodes.round_sound(SOUND_GENERAL_SWISH_AIR or SOUND_ACTION_TWIRL)
return
end
me.dashLeft=me.dashLeft-1
if me.dashLeft<=0 then aB()end
end
local function aF(b,row)
aB()
place(b,row)
end
function G.build_frame(f,input)
local t=G.my_tower()
if t==nil then return end
local cp=G.tower(f,t)
local function aL()
if(input.dash or 0)~=0 then aA(input.dash,true)end
end
if me.waiting~=nil then
if#cp.bricks>me.waiting.count or me.waiting.tower~=t then
me.waiting=nil
elseif S.frame-me.waiting.at>90 then
me.waiting=nil
else
aL()
return
end
end
if cp.out or G.turn_of(t,#cp.bricks)~=av()or#cp.bricks>=K.MAX_BRICKS then
if me.brick~=nil then me.brick=nil end
aR("")
return
end
if me.dizzy>0 then
me.dizzy=me.dizzy-1
aL()
return
end
if me.brick==nil or me.brick.count~=#cp.bricks or me.brick.tower~=t then
bV(f,t,cp)
if not me.dashEarly then me.dashWant,me.dashLeft=nil,0 end
end
local b=me.brick
local dir=input.dir or 0
if dir~=0 then
if me.holdDir~=dir then
me.holdDir,me.hold=dir,0
aw(cp,b,dir,0)
else
me.hold=me.hold+1
if me.hold>=K.REPEAT_FIRST and(me.hold-K.REPEAT_FIRST)%K.REPEAT_NEXT==0 then
aw(cp,b,dir,0)
end
end
else
me.holdDir,me.hold=0,0
end
bD(cp,b,input.dash or 0)
if input.turn then
if not aw(cp,b,0,1)then
if not aw(cp,b,1,1)then aw(cp,b,-1,1)end
end
end
local rest=G.rest_row(cp,b.shape,b.turn,b.col,b.big,math.floor(b.y/K.CELL))
b.rest=rest
if input.slam then
me.punch=12
b.y=rest*K.CELL
aF(b,rest)
return
end
if b.lock~=nil and rest*K.CELL<b.y then b.lock=nil end
if b.lock==nil then
b.y=b.y-K.FALL*(input.soft and K.SOFT or 1)
if b.y<=rest*K.CELL then
b.y=rest*K.CELL
if input.soft or K.LOCK<=0 then
aF(b,rest)
return
end
b.lock=K.LOCK
end
else
b.lock=b.lock-1
if input.soft or b.lock<=0 then
aF(b,rest)
return
end
end
aR(string.format("%.0f %.0f %.0f %.0f %.0f",b.shape,b.turn,b.col,math.floor(b.y),b.big and 1 or 0))
end
local function R(f,d9)
local out={}
for t=1,f.towers do
local e=d9[t]or{boulder=false,mortar=0}
out[#out+1]=(e.boulder and"1"or"0")..tostring(math.max(0,math.min(9,e.mortar)))
end
OF.util.publish(K.FX_KEY,table.concat(out))
end
local function aS(f)
local dL={}
for t=1,f.towers do
local b,m=G.fx_of(t)
dL[t]={boulder=b,mortar=m}
end
return dL
end
local function ah(f)
local out={}
for t=1,f.towers do out[t]=G.spell_of(t)or"-"end
return out
end
function G.leader_except(f,t)
local best,at=-1,nil
for u=1,f.towers do
if u~=t then
local ea=G.tower(f,u)
if not ea.out and ea.tall>best then best,at=ea.tall,u end
end
end
return at
end
function G.host_place(bW,code,a8)
local f=G.field()
if f==nil or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
code=math.tointeger(tonumber(code))
if code==nil or type(a8)~="string"or#a8~=4 then return false end
local t,count=code//1000,code%1000
if t<1 or t>f.towers then return false end
local dM=gNetworkPlayers[bW]
if dM==nil then return false end
local dT=G.tower(f,t)
if count~=#dT.bricks or count>=K.MAX_BRICKS or dT.out then return false end
if G.turn_of(t,count)~=dM.globalIndex then return false end
local p=G.unpack(a8,1)
if p==nil or p.shape~=G.shape_at(f.seed,count)then return false end
local w=G.width_of(p.shape,p.turn,p.big)
if p.col<-K.COL_SPREAD or p.col+w>K.BASE_HALF+K.COL_SPREAD then return false end
local fx=aS(f)
p.big=p.big==true and fx[t].boulder==true
p.mortar=fx[t].mortar>0
if not G.free_at(dT,p.shape,p.turn,p.col,p.row,p.big)then
if not f.physics then return false end
p.row=G.rest_row(dT,p.shape,p.turn,p.col,p.big,p.row)
end
OF.util.publish(K.TOWER_KEYS[t],G.tower_text(t)..G.pack(p))
if p.big then fx[t].boulder=false end
if p.mortar then fx[t].mortar=fx[t].mortar-1 end
R(f,fx)
return true
end
G.magicMark={}
function G.host_magic(f)
local ao,changed=nil,false
for t=1,f.towers do
local eb=G.tower(f,t)
local line=math.min(eb.tall,f.goal-1)//K.MAGIC_EVERY
local mark=G.magicMark[t]or 0
if line>mark then
G.magicMark[t]=line
ao=ao or ah(f)
if ao[t]=="-"and not eb.out then
local cF=G.leader_except(f,t)
local cG=cF~=nil and G.tower(f,cF).tall>eb.tall
ao[t]=cG and"b"or"m"
changed=true
end
end
end
if changed then OF.util.publish(K.SPELL_KEY,table.concat(ao))end
end
function G.host_fresh_tower(f,t)
if not OF.util.is_host()or f==nil or t==nil or t<1 or t>f.towers then return false end
OF.util.publish(K.TOWER_KEYS[t],"")
J.worlds[t]=nil
J.poses[t]={}
J.ver[t]=(J.ver[t]or 0)+1
J.standing[t],J.lastLoss[t],J.sentAt[t]=0,nil,nil
if J.st~=nil then J.st[t]={tall=0,lives=K.LIVES,lost={}}end
J.said=nil
ai[t]=nil
G.magicMark[t]=0
local dN=aS(f)
dN[t]={boulder=false,mortar=0}
R(f,dN)
local a9=ah(f)
if a9[t]~="-"then
a9[t]="-"
OF.util.publish(K.SPELL_KEY,table.concat(a9))
end
return true
end
function G.host_cast(bX,bY)
local f=G.field()
if f==nil or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
local dO=gNetworkPlayers[bX]
local t=math.tointeger(tonumber(bY))
if dO==nil or t==nil or G.seat_of(dO.globalIndex)~=t then return false end
local ba=ah(f)
local bF=ba[t]
if bF~="m"and bF~="b"then return false end
local de=aS(f)
if bF=="m"then
de[t].mortar=K.MORTAR_BRICKS
else
local target=G.leader_except(f,t)
if target==nil then return false end
de[target].boulder=true
end
ba[t]="-"
OF.util.publish(K.SPELL_KEY,table.concat(ba))
R(f,de)
return true
end
local aM=false
local function X()
if aM or OF.net==nil or type(OF.net.register_action)~="function"then return end
aM=true
OF.net.register_action("ttplace","round_move",G.host_place)
OF.net.register_action("ttcast","round_move",G.host_cast)
end
G.register_asks=X
function G.ask(name,x,y,z)
X()
return OF.net.host_does(name,x,y,z)
end
function G.deal(al,cH)
table.sort(al)
local bG={}
for ec=0,15 do bG[ec+1]="-"end
for i,df in ipairs(al)do
if df>=0 and df<16 then bG[df+1]=tostring(((i-1)%cH)+1)end
end
return table.concat(bG)
end
function G.seat_arrival(T,cI)
local s=gGlobalSyncTable[K.SEAT_KEY]
if type(s)~="string"or#s~=16 then return nil end
if G.seat_of(T)~=nil then return G.seat_of(T)end
local best,at=math.huge,1
for t=1,cI do
local n=#G.members(t)
if n<best then best,at=n,t end
end
OF.util.publish(K.SEAT_KEY,s:sub(1,T)..tostring(at)..s:sub(T+2))
return at
end
K.ACT=at_load("allocate_mario_action",(rawget(_G,"ACT_GROUP_STATIONARY")or 0)
|(rawget(_G,"ACT_FLAG_STATIONARY")or 0)|(rawget(_G,"ACT_FLAG_IDLE")or 0))
function G.building(m)
return m~=nil and K.ACT~=nil and m.action==K.ACT
end
function G.cloud_spot(f,t,cJ)
local ed,py,ee=G.pad_at(f,t)
local cK=(cJ%2==1)and-1 or 1
local back=cJ>=3 and-160 or 0
return ed+cK*K.CLOUD_OUT,ee+back,cK
end
local function aU(m)
if m==nil then return false end
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
if m.playerIndex==0 then
local f=G.field()
local t=G.my_tower()
if f~=nil and t~=nil then
local cq=G.members(t)
local cL=1
for i,ef in ipairs(cq)do if ef==av()then cL=i end end
local x,z,dg=G.cloud_spot(f,t,cL)
local eD=G.tower(f,t)
local want=K.PAD_TOP+(me.brick~=nil and me.brick.y or(eD.tall+1)*K.CELL)-60
me.cloudY=me.cloudY==nil and want or(me.cloudY+(want-me.cloudY)*0.1)
m.pos.x,m.pos.y,m.pos.z=x,me.cloudY,z
m.faceAngle.y=dg<0 and 0x4000 or-0x4000
end
end
if me.punch>0 and m.playerIndex==0 then
me.punch=me.punch-1
OF.util.optional("set_character_animation",nil,m,rawget(_G,"CHAR_ANIM_FIRST_PUNCH")or 0)
else
OF.util.optional("set_character_animation",nil,m,rawget(_G,"CHAR_ANIM_IDLE_HEAD_CENTER")or 0)
end
OF.util.optional("vec3f_copy",nil,m.marioObj.header.gfx.pos,m.pos)
OF.util.optional("vec3s_set",nil,m.marioObj.header.gfx.angle,0,m.faceAngle.y,0)
return false
end
G.act_build=aU
if K.ACT~=nil then at_load("hook_mario_action",K.ACT,{every_frame=aU})end
G.camAt,G.camLent=nil,false
local function ab(ch,x,y,z)
if ch~=nil then ch.x,ch.y,ch.z=x,y,z end
end
function G.let_the_camera_go()
if G.camLent then
G.camLent=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(K.KEY)end
end
if G.camAt==nil then return false end
G.camAt=nil
local s=gLakituState
if s~=nil then
s.posHSpeed,s.posVSpeed=K.CAM_SPEEDS[1],K.CAM_SPEEDS[2]
s.focHSpeed,s.focVSpeed=K.CAM_SPEEDS[3],K.CAM_SPEEDS[4]
end
OF.util.optional("skip_camera_interpolation",nil)
return true
end
function G.hold_the_camera(f)
local s=gLakituState
local b9=OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()
if s==nil or s.pos==nil or f==nil or b9 or not G.here_ok(f)
or(OF.util.asks(OF.util,"hands_on")and OF.util.hands_on()~=nil)
or(OF.util.asks(OF.util,"round_screen")and not OF.util.round_screen())then
G.let_the_camera_go()
return nil
end
if not G.camLent and OF.util.asks(OF.util,"lend_free_cam")then
OF.util.lend_free_cam(K.KEY)
G.camLent=true
end
local t=G.my_tower()
local cW,fy,back
if t~=nil then
local eg,py=G.pad_at(f,t)
local eE=G.tower(f,t)
local dh=me.brick~=nil and me.brick.y or(eE.tall+K.SPAWN_ROWS)*K.CELL
cW,fy,back=eg,py+math.max(300,dh-250),K.CAM_BACK
else
cW,fy=G.row_middle(f),K.PAD_TOP+f.goal*K.CELL/2
back=K.CAM_BACK+f.towers*420
end
local at=G.camAt
if at==nil then
at={x=cW,y=fy,back=back}
G.camAt=at
OF.util.optional("skip_camera_interpolation",nil)
else
at.x=at.x+(cW-at.x)*K.CAM_EASE
at.y=at.y+(fy-at.y)*K.CAM_EASE
at.back=at.back+(back-at.back)*K.CAM_EASE
end
ab(s.pos,at.x,at.y+K.CAM_UP,at.back)
ab(s.curPos,at.x,at.y+K.CAM_UP,at.back)
ab(s.goalPos,at.x,at.y+K.CAM_UP,at.back)
ab(s.focus,at.x,at.y,0)
ab(s.curFocus,at.x,at.y,0)
ab(s.goalFocus,at.x,at.y,0)
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
return at.y
end
function G.isles_here()return OF.mappacks.has("highwind")end
local aC={"highwind"}
G.PLACE_ORDER=aC
G.FALLBACK="the_plate"
local mode={
key="teeter",
hearsAll=true,
name="Teeter Tower",
blurb="bricks fall on your floating pad - stack them to the gold line first",
how="Bricks fall onto your own tower's base, one at a time.\n"
.."Stick nudges half a cell, A turns, Z drops fast, B punches it down.\n"
.."L / R dash it a whole cell, if there is space.\n"
.."Bricks slide and topple for real: a shaky tower comes down.\n"
.."Violet lines give a spell - D-pad up casts it.\n"
.."First tower to the gold line wins.",
aims={[K.ROLE]="Stack your bricks to the gold line first."},
minPlayers=1,
maps={},
fallbackRooms={G.FALLBACK},
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
noNametags=true,
defaultLimit=300,
music=SEQ_LEVEL_SLIDE,
teams=false,
options={
{key="rules",name="Lost brick",
help="what a brick that falls off costs",
choices={
{key="race",name="race",help="a lost brick costs a dizzy moment - first to the line"},
{key="survival",name="survival",help="three lives a tower, a lost brick takes one"},
}},
{key="goal",name="Gold line",
help="how high the gold line stands",
choices={
{key="mid",name="twenty rows",help="the standard"},
{key="low",name="fourteen rows",help="a quick one"},
{key="high",name="twenty-six rows",help="a long way to fall"},
}},
{key="bricks",name="Bricks",
help="how a tower holds together",
choices={
{key="physics",name="real physics",
help="bricks slide, tip and topple - a shaky tower can come down"},
{key="grid",name="classic grid",
help="bricks sit on a grid - only a brick past its edge tips off"},
}},
{key="towers",name="Towers",
help="how many players build each tower",
choices={
{key="auto",name="one each, pairs from nine",
help="eight pads at most - from nine players, two to a tower"},
{key="pairs",name="pairs",help="two builders take turns on a tower"},
{key="threes",name="threes",help="three builders take turns on a tower"},
{key="fours",name="fours",help="four builders take turns on a tower"},
}},
},
}
G.mode=mode
function G.bricks_by(bH)
local di=gNetworkPlayers[bH]
local f=G.field()
if di==nil or f==nil then return 0,0 end
local t=G.seat_of(di.globalIndex)
if t==nil then return 0,0 end
local eF=G.tower(f,t)
local ca,cb=0,0
for i,b in ipairs(eF.bricks or{})do
if G.builder_of(t,i-1)==di.globalIndex then
ca=ca+1
if b.kept==false then cb=cb+1 end
end
end
return ca,cb
end
function mode.end_stat(key,aN)
local dP=gNetworkPlayers[aN]
local f=G.field()
if dP==nil or f==nil then return nil end
local t=G.seat_of(dP.globalIndex)
if t==nil then return nil end
if key=="Rows high"then return G.tower(f,t).tall end
local dj,dl=G.bricks_by(aN)
if key=="Bricks laid"then return dj end
if key=="Bricks lost"then return dl end
return nil
end
function mode.setup(players)
local ci={}
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE)
if entry.np~=nil then ci[#ci+1]=entry.np.globalIndex end
end
local bZ=G.tower_count(#ci,OF.gamemodes.option_now("towers"))
OF.util.publish(K.SEAT_KEY,G.deal(ci,bZ))
for t=1,K.MAX_TOWERS do OF.util.publish(K.TOWER_KEYS[t],"")end
G.pending=bZ
return true
end
local function bI()
if not OF.util.asks(OF.arena,"find")then return nil end
local dm=gNetworkPlayers[0]
if dm==nil then return nil end
local keys=G.isles_here()and aC or{G.FALLBACK}
for _,key in ipairs(keys)do
local place=OF.arena.find(key)
if place~=nil and place.level==dm.currLevelNum and(place.area or 1)==(dm.currAreaIndex or 1)then
return key
end
end
return nil
end
function mode.pin()
local key=bI()
if key==nil then
G.noRoom=true
return
end
G.noRoom=false
G.leftAt={}
local dQ=gNetworkPlayers[0]
local bb=G.pending or G.tower_count(#OF.gamemodes.with_role(K.ROLE),OF.gamemodes.option_now("towers"))
local dn=K.GOALS[OF.gamemodes.option_now("goal")or"mid"]or K.GOALS.mid
local rules=OF.gamemodes.option_now("rules")=="survival"and"survival"or"race"
local seed=math.random(1,999999)
local cM=OF.gamemodes.option_now("bricks")=="grid"and"grid"or"physics"
OF.util.publish(K.AT_KEY,string.format("%s %.0f %.0f %.0f %.0f %s %.0f %s",key,dQ.currLevelNum,
dQ.currAreaIndex,bb,dn,rules,seed,cM))
G.ph_reset()
G.magicMark={}
OF.util.publish(K.PH_KEY,"")
OF.util.publish(K.FX_KEY,string.rep("00",bb))
OF.util.publish(K.SPELL_KEY,string.rep("-",bb))
end
function mode.on_start()
X()
G.forget()
end
function mode.late_join(aO)
OF.gamemodes.set_role(aO,K.ROLE)
local f=G.field()
local dR=gNetworkPlayers[aO]
if f~=nil and dR~=nil and OF.util.is_host()then G.seat_arrival(dR.globalIndex,f.towers)end
return K.ROLE
end
function mode.rejoin_zero(bJ)
if not OF.util.is_host()then return nil end
local f=G.field()
local g=OF.gamemodes.global_of(bJ)
local s=gGlobalSyncTable[K.SEAT_KEY]
if f==nil or g==nil or g<0 or g>15 or type(s)~="string"or#s~=16 then return nil end
for t=1,f.towers do
if#G.members(t)==0 and not G.tower(f,t).out then
G.host_fresh_tower(f,t)
OF.util.publish(K.SEAT_KEY,s:sub(1,g)..tostring(t)..s:sub(g+2))
return t
end
end
return nil
end
function mode.rejoin_fresh()
G.forget()
end
mode.seat={
take=function(bK)
local g=OF.gamemodes.global_of(bK)
if g==nil or g<0 or g>15 then return nil end
local tower=G.seat_of(g)
local s=gGlobalSyncTable[K.SEAT_KEY]
if OF.util.is_host()and tower~=nil and type(s)=="string"and#s==16 then
OF.util.publish(K.SEAT_KEY,s:sub(1,g).."-"..s:sub(g+2))
G.leftAt[tower]=OF.gamemodes.since_start()
end
return tower
end,
give=function(bL,kept,dp)
if dp~="back"then return end
local f=G.field()
local g=OF.gamemodes.global_of(bL)
local s=gGlobalSyncTable[K.SEAT_KEY]
if f==nil or g==nil or g<0 or g>15 or type(s)~="string"or#s~=16 then return end
local t=tonumber(kept)
if t~=nil and t>=1 and t<=f.towers then
OF.util.publish(K.SEAT_KEY,s:sub(1,g)..tostring(math.floor(t))..s:sub(g+2))
else
G.seat_arrival(g,f.towers)
end
end,
}
function mode.scenery()
S.frame=S.frame+1
local f=G.field()
if OF.gamemodes.state()==OF.gamemodes.OFF or f==nil or not G.here_ok(f)
or not OF.util.round_screen()then
G.clear_world()
G.let_the_camera_go()
return
end
aV(f)
for t=1,f.towers do
bA(f,t)
a6(f,t)
if t==G.my_tower()then aK(f,t)end
end
ay(f)
az()
a5()
G.hold_the_camera(f)
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local f=G.field()
local m=gMarioStates[0]
if f==nil or m==nil or OF.gamemodes.role(0)~=K.ROLE or not G.here_ok(f)then return end
if G.my_tower()==nil then return end
if not G.building(m)and K.ACT~=nil and(m.health or 0)>=0x100 then set_mario_action(m,K.ACT,0)end
local t=G.my_tower()
local cX=G.tower(f,t)
local row=gPlayerSyncTable[0]
if row~=nil and tonumber(row.ofScore)~=cX.tall then OF.util.publish_row(0,"ofScore",cX.tall)end
if cX.physics then
if me.lostSeen~=nil and me.lostTower==t then
for i,b in ipairs(cX.bricks)do
if not b.kept and not me.lostSeen[i]and G.builder_of(t,i-1)==av()then
if f.rules=="race"then me.dizzy=K.DIZZY end
OF.gamemodes.cue("bad")
end
end
end
me.lostSeen,me.lostTower={},t
for i,b in ipairs(cX.bricks)do if not b.kept then me.lostSeen[i]=true end end
elseif me.lastCount~=nil and#cX.bricks>me.lastCount then
for i=me.lastCount+1,#cX.bricks do
local b=cX.bricks[i]
if not b.kept and G.builder_of(t,i-1)==av()then
if f.rules=="race"then me.dizzy=K.DIZZY end
OF.gamemodes.cue("bad")
end
end
end
me.lastCount=#cX.bricks
G.build_frame(f,me.input or{})
me.input=nil
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 or OF.gamemodes.role(0)~=K.ROLE or not G.building(m)then return end
local c=m.controller
if c==nil then return end
local sx=c.stickX or 0
local dir=0
if sx>40 or(c.buttonDown&R_CBUTTONS)~=0 then dir=1
elseif sx<-40 or(c.buttonDown&L_CBUTTONS)~=0 then dir=-1 end
local was=me.input or{}
local cc=was.dash or 0
if(c.buttonPressed&(L_TRIG or 0x0020))~=0 then cc=-1
elseif(c.buttonPressed&(R_TRIG or 0x0010))~=0 then cc=1 end
me.input={
dir=dir,
turn=was.turn or(c.buttonPressed&A_BUTTON)~=0,
slam=was.slam or(c.buttonPressed&B_BUTTON)~=0,
soft=(c.buttonDown&Z_TRIG)~=0 or(c.stickY or 0)<-50,
dash=cc,
}
if(c.buttonPressed&U_JPAD)~=0 then
local t=G.my_tower()
if t~=nil and G.spell_of(t)~=nil then
G.ask(K.ASK_CAST,t)
OF.gamemodes.cue("good")
end
end
for _,button in ipairs({A_BUTTON,B_BUTTON,Z_TRIG,U_JPAD,L_TRIG or 0x0020,R_TRIG or 0x0010})do
OF.input.take(m,button)
end
c.stickX,c.stickY,c.stickMag=0,0,0
end
local function ae(t)
local out={}
for _,eh in ipairs(G.members(t))do
for ei=0,(MAX_PLAYERS or 16)-1 do
local cY=gNetworkPlayers[ei]
if cY~=nil and cY.connected and cY.globalIndex==eh then out[#out+1]=cY.name end
end
end
return out
end
G.names_of=ae
function G.tower_name(t)
local names=ae(t)
if#names==0 then return OF.lang.fill("Tower @",tostring(t))end
return table.concat(names," & ")
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if G.noRoom then
OF.gamemodes.abandon("Teeter Tower is played in Highwind Isles.")
return
end
local f=G.field()
if f==nil then return end
if f.physics then G.ph_host(f)end
G.host_magic(f)
local ag,bM,aG=0,nil,0
for t=1,f.towers do
local ej=G.tower(f,t)
if ej.tall>=f.goal and(not f.physics or G.ph_won(f,t))then
local names=ae(t)
OF.gamemodes.finish("@ won - the first tower to the gold line.",{names=names},G.tower_name(t))
return
end
if not ej.out and(#G.members(t)>0 or(f.rules=="survival"and G.left_lately(t)))then
ag,bM=ag+1,t
if#ej.bricks<K.MAX_BRICKS then aG=aG+1 end
end
end
if f.rules=="survival"and f.towers>1 and ag==1 and bM~=nil then
local names=ae(bM)
OF.gamemodes.finish("@ won - the last tower building.",{names=names},G.tower_name(bM))
elseif f.rules=="survival"and ag==0 then
OF.gamemodes.finish("Every tower fell.")
elseif ag>0 and aG==0 then
mode.on_timeout()
end
end
function mode.still_winnable()
return#OF.gamemodes.with_role(K.ROLE)>=1
end
function mode.terms()
return OF.lang.t("the first tower to the gold line")
end
function mode.on_timeout()
local f=G.field()
if f==nil then
OF.gamemodes.finish("Nobody built a thing.")
return
end
local best,who=0,{}
for t=1,f.towers do
local h=G.tower(f,t).tall
if h>best then best,who=h,{t}elseif h==best and h>0 then who[#who+1]=t end
end
if best<=0 then
OF.gamemodes.finish("Nobody built a thing.")
elseif#who>1 then
OF.gamemodes.finish(OF.lang.fill((best==1 and"Time - a draw at 1 row."or"Time - a draw at @ rows."),tostring(best)))
else
local names=ae(who[1])
OF.gamemodes.finish("@ won - the tallest tower.",{names=names},G.tower_name(who[1]))
end
end
function mode.controls_lines()
return{OF.lang.t("Stick - nudge   A - turn   Z - drop fast"),
OF.lang.t("L / R - dash a whole cell   B - punch it down"),
OF.lang.t("D-pad up - cast a spell")}
end
function mode.pauseControls()
return OF.pause.walking({
move=OF.lang.t("Nudge the brick half a cell"),
jump=OF.lang.t("Turn the brick"),attack=OF.lang.t("Punch it down"),
crouch=OF.lang.t("Drop fast"),camera=OF.lang.t("Nudge the brick left or right")},
{{{pad="L",key="L"},OF.lang.t("Dash a whole cell left")},
{{pad="R",key="R"},OF.lang.t("Dash a whole cell right")},
{"dpadup",OF.lang.t("Cast your spell")}})
end
function G.draw_strip(f)
local sw,dS=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local n=f.towers
local ap,bd=22,10
local h=math.floor(dS*0.22)
local wide=n*(ap+bd)-bd
local x0=sw-(OF.hud~=nil and OF.hud.MARGIN or 24)-10-wide
local y0=dS*0.30
G.stripAt=G.stripAt or{}
G.stripAt.x,G.stripAt.y,G.stripAt.w,G.stripAt.h=x0-10,y0-8,wide+20,h+16
if OF.util.asks(OF.util,"note_board")then OF.util.note_board(x0-10,y0-8,wide+20,h+16)end
local mine=G.my_tower()
djui_hud_set_color(10,12,20,150)
djui_hud_render_rect(x0-10,y0-8,n*(ap+bd)-bd+20,h+16)
for t=1,n do
local ew=G.tower(f,t)
local cd=K.TOWER_TINT[t]or{200,200,200}
local x=x0+(t-1)*(ap+bd)
local cN=math.min(1,ew.tall/f.goal)*h
if t==mine then
djui_hud_set_color(255,255,255,230)
djui_hud_render_rect(x-2,y0-2,ap+4,h+4)
end
djui_hud_set_color(40,44,58,230)
djui_hud_render_rect(x,y0,ap,h)
djui_hud_set_color(cd[1],cd[2],cd[3],ew.out and 90 or 240)
djui_hud_render_rect(x,y0+h-cN,ap,cN)
for row=K.MAGIC_EVERY,f.goal-1,K.MAGIC_EVERY do
djui_hud_set_color(170,110,240,200)
djui_hud_render_rect(x,y0+h-row/f.goal*h,ap,1)
end
end
djui_hud_set_color(246,204,70,255)
djui_hud_render_rect(x0-6,y0-1,n*(ap+bd)-bd+12,2)
end
K.TAG_VIOLET,K.TAG_GOLD={196,150,255},{255,206,72}
local aX={x=0,y=0,z=0}
local bf={x=0,y=0,z=0}
function G.row_tags(f)
local out={}
local mine=G.my_tower()
for t=1,f.towers do
if mine==nil or t==mine then
local ek,py,el=G.pad_at(f,t)
local dq=G.tower(f,t).tall
for _,mark in ipairs(G.marked_rows(f))do
out[#out+1]={t=t,row=mark.row,gold=mark.gold,reached=dq>=mark.row,
x=ek+K.BUILD_HALF+24,y=py+mark.row*K.CELL,z=el+K.MARK_Z}
end
end
end
return out
end
function G.draw_row_tags(f)
local H=OF.hud
if H==nil or not OF.util.asks(OF.util,"world_screen")then return 0 end
local drawn=0
local eo,ep=djui_hud_get_screen_width(),djui_hud_get_screen_height()
for _,tag in ipairs(G.row_tags(f))do
aX.x,aX.y,aX.z=tag.x,tag.y,tag.z
if OF.util.world_screen(aX,bf)then
local text=tostring(tag.row)
local w=math.floor((H.measure(text,"body")or 12)+14)
local h=22
local x,y=math.floor(bf.x),math.floor(bf.y-h/2)
if x>=0 and x+w<=eo and y>=0 and y+h<=ep
and not(OF.util.asks(OF.util,"on_a_board")and OF.util.on_a_board(x,y,x+w,y+h))then
local cO=tag.gold and K.TAG_GOLD or K.TAG_VIOLET
H.plate(x,y,w,h,{strip=cO,lit=tag.reached})
H.text_mid(text,x+3+(w-3)/2,y+h/2,"body",tag.reached and"ink"or cO,255,"center")
drawn=drawn+1
end
end
end
return drawn
end
function mode.hud()
local f=G.field()
if f==nil then return end
if not G.here_ok(f)then
OF.gamemodes.away_banner("The towers are somewhere else")
return
end
G.draw_strip(f)
G.draw_row_tags(f)
if OF.util.asks(OF.util,"legend")then OF.util.legend(mode.controls_lines())end
local t=G.my_tower()
if t~=nil and OF.util.asks(OF.hud,"state_line")then
local cP=G.tower(f,t)
local who=G.turn_of(t,#cP.bricks)
local line
if cP.out then
line=OF.lang.t("Your tower is out of lives")
elseif#cP.bricks>=K.MAX_BRICKS then
line=OF.lang.fill("Tower full - row @/@",tostring(cP.tall),tostring(f.goal))
elseif me.dizzy>0 then
line=OF.lang.t("Dizzy - a brick fell off")
elseif who==av()then
line=OF.lang.fill("Your brick - row @/@",tostring(cP.tall),tostring(f.goal))
else
line=OF.lang.fill("A team-mate builds - row @/@",tostring(cP.tall),tostring(f.goal))
end
if f.rules=="survival"then line=line..OF.lang.fill("   lives @",tostring(math.max(0,cP.lives)))end
local cj=G.spell_of(t)
if cj~=nil and G.stripAt~=nil and OF.util.asks(OF.hud,"text_mid")then
local S=G.stripAt
OF.hud.text_mid(OF.lang.t(cj=="m"and"D-pad up: Mortar"or"D-pad up: Boulder"),
S.x+S.w,S.y+S.h+18,"body","accent",255,"right")
end
if math.abs(cP.lean)>0.7 and cP.tall>3 then line=line.."   "..OF.lang.t("Teetering!")end
OF.hud.state_line("ttstate",line,{prio=40,tone=cP.out and"mute"or"cold"})
end
local rows={}
for u=1,f.towers do
local eq=G.tower(f,u)
rows[#rows+1]={name=G.tower_name(u),score=eq.tall,
right=eq.out and OF.lang.t("out")or tostring(eq.tall)}
end
table.sort(rows,function(a,b)return a.score>b.score end)
OF.util.board(djui_hud_get_screen_width()*0.03,djui_hud_get_screen_height()*0.24,
OF.lang.t("Rows"),rows,{width=200,column=140})
end
function mode.cleanup()
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
G.clear_world()
G.let_the_camera_go()
if m~=nil and G.building(m)then set_mario_action(m,ACT_IDLE,0)end
OF.util.publish_row(0,K.CUR_KEY,"")
if OF.util.is_host()then
OF.util.publish(K.AT_KEY,nil)
OF.util.publish(K.SEAT_KEY,nil)
OF.util.publish(K.FX_KEY,nil)
OF.util.publish(K.SPELL_KEY,nil)
OF.util.publish(K.PH_KEY,nil)
for t=1,K.MAX_TOWERS do OF.util.publish(K.TOWER_KEYS[t],nil)end
end
G.ph_reset()
G.forget()
G.noRoom,G.pending=false,nil
ai={}
return true
end
mode.contract={
syncKeys={"ofM_TtAt","ofM_TtFx","ofM_TtPh","ofM_TtSeat","ofM_TtSpell","ofM_TtT1",
"ofM_TtT2","ofM_TtT3","ofM_TtT4","ofM_TtT5","ofM_TtT6","ofM_TtT7","ofM_TtT8"},
leaves=function(_,_)end,
endStats={"Rows high","Bricks laid","Bricks lost"},
controls={},
rules="Stack the falling bricks on your own tower; the first tower to the gold line wins, the tallest at the clock.",
}
OF.gamemodes.register(mode)
