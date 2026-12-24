OF=OF or{}
OF.splitgames=OF.splitgames or{}
local G=OF.splitgames
G.CELL=200
G.DECK=12
G.NET_TOP=-1400
G.FELL_Y=-450
G.SPEEDS={1.0,1.12,1.25,1.4,1.55}G.INTRO,G.INTRO_LEAST=1.6,1.1
G.PLAY_LEAST=3.2
G.SETTLE=0.4
G.GRACE=1.0
G.LOOK={floor="blkwhitemarble",rim="blkmarbleblack",accent="blkgoldplate",wall="blksteelplate",warn="blkglowamber",lava="blklava",ice="blkice",net="blkglowblue",lit="blkglowgreen",pylon="blkmarbleblack",cap="blkglowamber",gold="blkgoldplate",floors={"blkwhitemarble","blkcheckerrw","blkcastlelight","blksteelplate","blkwhitestonebrick"},colours={"blkteamred","blkteamblue","blkteamgreen","blkteamyellow"},}G.COLOUR_WORDS={"RED","BLUE","GREEN","YELLOW"}G.COLOUR_TONES={"red","blue","green","yellow"}
local function aZ(h)h=h~(h>>15)h=(h*0x2c1b3c6d)&0xffffffff
h=h~(h>>12)h=(h*0x297a2d39)&0xffffffff
return h~(h>>15)end
function G.r01(seed,a,b)
local h=aZ((math.floor(seed or 0)&0xffffffff)~0x9e3779b9)h=aZ(h~(math.floor(a or 0)&0xffffffff))h=aZ(h~((math.floor(b or 0)*0x85ebca6b)&0xffffffff))return(h&0xffffff)/0x1000000
end
function G.rint(seed,a,b,lo,hi)
local v=lo+math.floor(G.r01(seed,a,b)*(hi-lo+1))if v>hi then v=hi end
return v
end
function G.rspan(seed,a,b,bB,bR)return bB+G.r01(seed,a,b)*(bR-bB)end
function G.order(n,seed,bi)
local out={}for i=1,n do out[i]=i end
for i=n,2,-1 do
local j=G.rint(seed,i,bi,1,i)out[i],out[j]=out[j],out[i]end
return out
end
local J=G.CELL
local function box(bS,cx,top,cz,w,h,d,slug,mesh,aQ)
local row={id=#bS.pieces+1,x=cx,z=cz,top=top,y=top-h*J,w=w,h=h,d=d,slug=slug,mesh=mesh==nil and"box"or mesh}if aQ~=nil then for k,v in pairs(aQ)do row[k]=v end end
bS.pieces[#bS.pieces+1]=row
return row
end
G.box=box
local function start(cn,bT,bU,hw,hd,y,yaw)cn.start={x=bT,z=bU,hw=hw,hd=hd,y=y or 0,yaw=yaw or 0}end
local function N(bj,cells,slug)cells=cells or G.DECK
local U=cells-2
local h=(U*J)/2+J/2
slug=slug or G.LOOK.floors[G.rint(bj.seed,3,1,1,#G.LOOK.floors)]box(bj,0,0,0,U,1,U,slug)box(bj,0,0,-h,cells,1,1,G.LOOK.rim)box(bj,0,0,h,cells,1,1,G.LOOK.rim)box(bj,-h,0,0,1,1,U,G.LOOK.rim)box(bj,h,0,0,1,1,U,G.LOOK.rim)start(bj,0,0,U*J/2-250,U*J/2-250,0,0)end
G.deck=N
local function tiles(b4,az,tc,pick,aw)
local list={}
local aA=az*tc*J
for i=0,az-1 do
for j=0,az-1 do
local k=i*az+j+1
local bV=-aA/2+(i+0.5)*tc*J
local bW=-aA/2+(j+0.5)*tc*J
local a4=aw~=nil and aw(i,j,k)or nil
local row=box(b4,bV,0,bW,tc,1,tc,pick(i,j,k),nil,a4)row.tile=k
list[k]=row
end
end
start(b4,0,0,aA/2-200,aA/2-200,0,0)return list
end
local function places(b5,n,al,aR,a_,ai)
local out={}for k=1,n*12 do
if#out>=n then break end
local x=G.rspan(b5.seed,k,a_,-al,al)
local z=G.rspan(b5.seed,k,a_+1,-al,al)
local ok=ai==nil or(x*x+z*z>=ai*ai)for _,p in ipairs(out)do
if ok and(p.x-x)^2+(p.z-z)^2<aR*aR then ok=false end
end
if ok then out[#out+1]={x=x,z=z}end
end
return out
end
G.places=places
local function aS(m)
local vx,vz=m.vel~=nil and m.vel.x or 0,m.vel~=nil and m.vel.z or 0
return math.sqrt(vx*vx+vz*vz)end
G.horiz=aS
function G.grounded(m)if m==nil or m.pos==nil then return false end
local fh=m.floorHeight
if fh==nil then return true end
return m.pos.y-fh<=12
end
function G.fell(m)return m~=nil and m.pos~=nil and m.pos.y<G.FELL_Y
end
function G.present(row,t)if row.from~=nil and t<row.from then return false end
if row.till~=nil and t>=row.till then return false end
return true
end
function G.piece_state(row,t)if not G.present(row,t)then return nil end
if row.lit~=nil and G.is_lit(row,t)then return G.LOOK.lit,row.mesh end
if row.soon~=nil and G.is_lit({lit=row.soon},t)then return G.LOOK.warn,row.mesh end
if row.swapAt~=nil and t>=row.swapAt then return row.swapSlug or row.slug,row.swapMesh or row.mesh end
if row.warnAt~=nil and t>=row.warnAt then return row.warnSlug or G.LOOK.warn,row.mesh end
return row.slug,row.mesh
end
function G.over(row,x,z,am)am=am or 0
return math.abs(x-row.x)<=row.w*J/2+am and math.abs(z-row.z)<=row.d*J/2+am
end
function G.stood_on(co,m,t)if m==nil or m.pos==nil then return nil end
local best=nil
for _,row in ipairs(co.pieces)do
if row.mesh~=false and G.present(row,t)and G.over(row,m.pos.x,m.pos.z,8)and m.pos.y>=row.top-40 and m.pos.y<=row.top+40 then
if best==nil or row.top>best.top then best=row end
end
end
return best
end
local function P(cp,L,m,t)if not G.grounded(m)then return end
local row=G.stood_on(cp,m,t)if row==nil then return end
L.floors=L.floors or{}L.floors[#L.floors+1]={row=row,t=t}if#L.floors>40 then table.remove(L.floors,1)end
end
G.note_floor=P
function G.recent(L,t,test)for k=#(L.floors or{}),1,-1 do
local f=L.floors[k]if t-f.t>G.SETTLE then return nil end
if test(f.row,f.t)then return f.row end
end
return nil
end
local function X(names)
local out={}for _,n in ipairs(names)do
local v=_G[n]if v~=nil then out[v]=true end
end
return out
end
G.acts=X
local aB={"ACT_JUMP","ACT_DOUBLE_JUMP","ACT_TRIPLE_JUMP","ACT_BACKFLIP","ACT_SIDE_FLIP","ACT_LONG_JUMP","ACT_WALL_KICK_AIR","ACT_STEEP_JUMP","ACT_SPECIAL_TRIPLE_JUMP"}
local ap={"ACT_CROUCHING","ACT_START_CROUCHING","ACT_CROUCH_SLIDE","ACT_CRAWLING","ACT_START_CRAWLING","ACT_STOP_CRAWLING"}
local aE={"ACT_PUNCHING","ACT_MOVE_PUNCHING","ACT_JUMP_KICK","ACT_SLIDE_KICK","ACT_SLIDE_KICK_SLIDE","ACT_DIVE","ACT_DIVE_SLIDE"}
local R={"ACT_GROUND_POUND_LAND"}
local aC={"ACT_DIVE_SLIDE","ACT_DIVE"}
local function T(L,m,ba,key)
local now=m.action
local was=L[key.."Was"]L[key.."Was"]=now
if ba[now]and not ba[was]then
L[key]=(L[key]or 0)+1
return true
end
return false
end
G.count_entries=T
function G.knock(m,a5,a6)if G.on_knock~=nil then G.on_knock(m,a5,a6)end
end
function G.sfx(name,bC)if G.on_sfx~=nil then G.on_sfx(name,bC)end
end
function G.puff(x,y,z)if G.on_puff~=nil then G.on_puff(x,y,z)end
end
function G.mover_at(s,t)
local aT=t-s.t0
if aT<0 or aT>s.life then return nil end
return s.x0+s.dx*s.speed*aT,s.z0+s.dz*s.speed*aT
end
local function aF(bb,count,aa,aH,a7,bD)bb.shells=bb.shells or{}
local speed=900*(bb.speedMul or 1)for k=1,count do
local aI=G.rint(bb.seed,k,aH,1,4)
local aD=G.rspan(bb.seed,k,aH+1,-aa+150,aa-150)
local t0=G.rspan(bb.seed,k,aH+2,a7,bD)
local dx,dz,x0,z0=0,0,0,0
if aI==1 then x0,z0,dx=-aa-200,aD,1
elseif aI==2 then x0,z0,dx=aa+200,aD,-1
elseif aI==3 then x0,z0,dz=aD,-aa-200,1
else x0,z0,dz=aD,aa+200,-1 end
bb.shells[#bb.shells+1]={t0=t0,x0=x0,z0=z0,dx=dx,dz=dz,speed=speed,life=(2*aa+400)/speed}end
end
function G.shell_hits(cq,m,t)for _,s in ipairs(cq.shells or{})do
local x,z=G.mover_at(s,t)if x~=nil and(m.pos.x-x)^2+(m.pos.z-z)^2<100*100 and m.pos.y<110 and m.pos.y>-120 then
return x,z
end
end
return nil
end
G.DROP_FALL,G.DROP_HIGH,G.BLAST_R=1.3,1700,330
local function aU(bk,count,ao,aJ,a8,bE)bk.drops=bk.drops or{}for k=1,count do
local p={x=G.rspan(bk.seed,k,aJ,-ao,ao),z=G.rspan(bk.seed,k,aJ+1,-ao,ao),at=G.rspan(bk.seed,k,aJ+2,a8,bE)}bk.drops[#bk.drops+1]=p
end
end
function G.blast_hits(cr,m,t)for _,d in ipairs(cr.drops or{})do
if t>=d.at and t<d.at+0.12 and(m.pos.x-d.x)^2+(m.pos.z-d.z)^2<G.BLAST_R^2
and m.pos.y<260 and m.pos.y>-150 then
return d
end
end
return nil
end
local function ae(cs,t,put)for k,s in ipairs(cs.shells or{})do
local x,z=G.mover_at(s,t)if x~=nil then
put("sh"..k,"shell",x,0,z,{yaw=math.floor(t*30*0x1000)%65536,scale=1.2})end
end
end
local function ah(ct,t,put)for k,d in ipairs(ct.drops or{})do
local u=(d.at-t)/G.DROP_FALL
if u>=0 and u<=1 then
put("bo"..k,"bobomb",d.x,u*G.DROP_HIGH,d.z,{scale=1.3,anim=0,faceMe=true})elseif t>=d.at and not d.boomed and G.on_boom~=nil then
d.boomed=true
G.on_boom(d.x,0,d.z)end
end
end
G.LIST={}G.BY_KEY={}
local function O(row)row.default=row.default or"fail"G.LIST[#G.LIST+1]=row
G.BY_KEY[row.key]=row
row.index=#G.LIST
end
O({key="colour",word="Stand on @!",icon="square",tone="green",time=5.0,hint="on the right colour at the whistle",build=function(aY)aY.target=G.rint(aY.seed,1,12,1,4)
local aq={}for c=1,4 do if c~=aY.target then aq[#aq+1]=c end end
local at=G.rint(aY.seed,2,12,1,16)
local each=G.order(15,aY.seed,11)
local function aj(k)if k==at then return aY.target end
local bl=k<at and k or k-1
return aq[(each[bl]-1)%3+1]end
local tl=tiles(aY,4,3,function(_,_,k)return G.LOOK.colours[aj(k)]end,
function(_,_,k)return{colour=aj(k),nostart=k==at or nil}end)aY.word=string.gsub("Stand on @!","@",G.COLOUR_WORDS[aY.target])aY.tone=G.COLOUR_TONES[aY.target]aY.tiles=tl
end,frame=function(cu,L,m,t)P(cu,L,m,t)end,finish=function(b6,L,m,t)P(b6,L,m,t)
local row=G.recent(L,t,function(r)return r.colour==b6.target end)return row~=nil and"pass"or"fail"end})G.FREEZE_GRACE,G.FREEZE_SLACK=0.35,45
O({key="freeze",word="Don't move!",icon="cross",tone="info",time=4.0,default="pass",hint="not a step until the whistle",build=function(cv)N(cv)end,frame=function(_,L,m,t)if t<G.FREEZE_GRACE or L.anchor==nil then
L.anchor={x=m.pos.x,y=m.pos.y,z=m.pos.z}return nil
end
local dx,dz=m.pos.x-L.anchor.x,m.pos.z-L.anchor.z
if dx*dx+dz*dz>G.FREEZE_SLACK^2 or math.abs(m.pos.y-L.anchor.y)>40 then return"fail"end
return nil
end})G.MOVE_GRACE,G.MOVE_SLOW,G.MOVE_STILL=0.8,6,12
O({key="keepmoving",word="Keep moving!",icon="diamond",tone="warn",time=5.0,default="pass",hint="stop for a moment and you are out",build=function(cw)N(cw)end,frame=function(_,L,m,t)if G.fell(m)then return"fail"end
if t<G.MOVE_GRACE then return nil end
if aS(m)<G.MOVE_SLOW and G.grounded(m)then
L.still=(L.still or 0)+1
if L.still>=G.MOVE_STILL then return"fail"end
else
L.still=0
end
return nil
end})O({key="jumps",word="Jump 3 times!",icon="down",tone="info",time=4.0,hint="three jumps of any kind",build=function(b7)N(b7)b7.need=3 end,start=function(_,L)L.sets=X(aB)end,frame=function(cy,L,m)T(L,m,L.sets,"jumps")if(L.jumps or 0)>=cy.need then return"pass"end
return nil
end,meter=function(cA,L)return L.jumps or 0,cA.need end})
local function ad(key,word,ax,time,bn)O({key=key,word=word,icon="star",tone="best",time=time,hint=bn,build=function(cB)N(cB)end,frame=function(_,_,m)if _G[ax]~=nil and m.action==_G[ax]then return"pass"end
return nil
end})end
ad("triple","Triple jump!","ACT_TRIPLE_JUMP",5.0,"jump, jump, jump - on the run")ad("backflip","Backflip!","ACT_BACKFLIP",3.5,"crouch, then jump")ad("sideflip","Side flip!","ACT_SIDE_FLIP",4.0,"run, turn the stick back, jump")G.DUCK_RUN,G.DUCK_FROM,G.DUCK_REACH,G.DUCK_OVER=1.1,1400,110,330
function G.duck_bar_z(cC,t)
local u=(t-(cC.dur-G.DUCK_RUN))/G.DUCK_RUN
if u<0 or u>1 then return nil end
return-G.DUCK_FROM+u*2*G.DUCK_FROM
end
O({key="duck",word="Duck!",icon="down",tone="warn",time=3.0,hint="be crouched when the bar sweeps over",build=function(cD)N(cD)end,start=function(_,L)L.sets=X(ap)end,frame=function(cE,L,m,t)if L.sets[m.action]then L.lowAt=t end
local z=G.duck_bar_z(cE,t)if z==nil or math.abs(m.pos.z-z)>G.DUCK_REACH or m.pos.y>G.DUCK_OVER then return nil end
if L.lowAt~=nil and t-L.lowAt<=G.SETTLE then return nil end
G.knock(m,m.pos.x,z)return"fail"end,finish=function()return"pass"end,props=function(cF,t,put)
local z=G.duck_bar_z(cF,t)if z~=nil then
for k=-7,7 do put("bar"..k,"flame",k*170,150,z,{scale=2.4})end
end
end})O({key="pound",word="Ground-pound a switch!",icon="down",tone="accent",time=5.0,hint="jump, then Z over a switch",build=function(bI)N(bI)bI.buttons=places(bI,math.max(3,math.min(7,math.ceil(bI.n/2)+2)),850,420,21,300)end,start=function(_,L)L.sets=X(R)end,frame=function(cG,L,m)if not L.sets[m.action]then return nil end
for k,b in ipairs(cG.buttons)do
if(m.pos.x-b.x)^2+(m.pos.z-b.z)^2<150*150 then
L.pressed=k
G.sfx("pop")return"pass"end
end
return nil
end,props=function(cH,_,put,L)for k,b in ipairs(cH.buttons)do
put("btn"..k,"switch",b.x,0,b.z,{scale=1.3,flat=L~=nil and L.pressed==k})end
end})G.CHIMNEY_GAP,G.CHIMNEY_TALL=2,5
O({key="wallkick",word="Wall-kick to the gold!",icon="star",tone="best",time=8.0,hint="jump into a wall, jump again off it - up to the gold",build=function(a9)N(a9)
local spots=a9.n>8 and{{-650,-350},{650,-350},{-650,450},{650,450}}or{{-500,150},{500,150}}a9.goals={}
local wall=G.CHIMNEY_TALL
local half=(G.CHIMNEY_GAP+1)*J/2
for _,s in ipairs(spots)do
for a0=-1,1,2 do
box(a9,s[1]+a0*half,wall*J,s[2],1,wall,3,G.LOOK.wall)
local bF=box(a9,s[1]+a0*half,wall*J+J,s[2],1,1,3,G.LOOK.gold)a9.goals[#a9.goals+1]=bF
end
end
a9.goalTop=(wall+1)*J
start(a9,0,-800,700,200,0,0)end,frame=function(b8,_,m,t)
local row=G.stood_on(b8,m,t)if row~=nil and row.top>=b8.goalTop then return"pass"end
return nil
end})O({key="coin",word="Grab a coin!",icon="coin",tone="best",time=5.0,hostJudge=true,hint="not enough for everybody - first touch keeps it",build=function(bJ)N(bJ)bJ.coins=places(bJ,math.max(1,math.floor(bJ.n*2/3)),900,380,31,250)end,frame=function(bX,L,m)if L.asked~=nil then return nil end
for k,c in ipairs(bX.coins)do
if not(bX.taken~=nil and bX.taken[k])and(m.pos.x-c.x)^2+(m.pos.z-c.z)^2<120*120
and m.pos.y<200 then
L.asked=k
if G.on_claim~=nil then G.on_claim(k)end
G.sfx("coin")return nil
end
end
return nil
end,props=function(bY,t,put,L)for k,c in ipairs(bY.coins)do
if not(bY.taken~=nil and bY.taken[k])and not(L~=nil and L.asked==k)then
put("cn"..k,"coin",c.x,90,c.z,{yaw=math.floor(t*12000)%65536,scale=1.6})end
end
end})
local function ak(key,word,count,need,time,a1,bo)O({key=key,word=word,icon="coin",tone="best",time=time,boss=a1,hint=a1 and"your own coins - grab as many as you can"or"your own coins, all over the deck",build=function(bd)N(bd)bd.coinsMine=places(bd,count,980,300,41,200)bd.need=need
if bo then
local bG=places(bd,5,760,520,47,500)for k,p in ipairs(bG)do
local a2=1+(k%2)box(bd,p.x,a2*J,p.z,2,a2,2,G.LOOK.accent)bd.coinsMine[#bd.coinsMine+1]={x=p.x,z=p.z,y=a2*J}end
end
end,start=function(_,L)L.got={}L.n=0 end,frame=function(b9,L,m)for k,c in ipairs(b9.coinsMine)do
if not L.got[k]and(m.pos.x-c.x)^2+(m.pos.z-c.z)^2<110*110
and math.abs(m.pos.y-(c.y or 0))<220 then
L.got[k]=true
L.n=L.n+1
G.sfx("coin")end
end
if L.n>=b9.need then return"pass"end
return nil
end,meter=function(cI,L)return L.n or 0,cI.need end,props=function(cJ,t,put,L)for k,c in ipairs(cJ.coinsMine)do
if not(L~=nil and L.got~=nil and L.got[k])then
put("cm"..k,"coin",c.x,(c.y or 0)+80,c.z,{yaw=math.floor(t*12000+k*4000)%65536,scale=1.4})end
end
end})end
ak("coins","Collect 5 coins!",9,5,6.0,false,false)O({key="shells",word="Dodge the shells!",icon="ring",tone="bad",time=6.0,default="pass",hint="jump them or get out of their way",build=function(bK)N(bK)aF(bK,6+bK.level,1100,51,0.2,bK.dur-1.6)end,frame=function(cK,_,m,t)if G.fell(m)then return"fail"end
local x,z=G.shell_hits(cK,m,t)if x~=nil then G.knock(m,x,z)G.sfx("hit")return"fail"end
return nil
end,props=function(cL,t,put)ae(cL,t,put)end})O({key="bombs",word="Bob-ombs incoming!",icon="bomb",tone="bad",time=6.0,default="pass",hint="watch the shadows - out of the blast",build=function(bL)N(bL)aU(bL,6+bL.level,950,61,1.4,bL.dur-0.1)end,frame=function(cM,_,m,t)if G.fell(m)then return"fail"end
local d=G.blast_hits(cM,m,t)if d~=nil then G.knock(m,d.x,d.z)return"fail"end
return nil
end,props=function(cN,t,put)ah(cN,t,put)end})G.LAVA_WARN=0.9
O({key="lava",word="The floor is lava!",icon="diamond",tone="bad",time=6.0,default="pass",hint="amber turns to lava - keep moving",build=function(bZ)
local order=G.order(36,bZ.seed,71)
local a3=4
local aV=4
local aK={}for k=1,36 do aK[order[k]]=k end
tiles(bZ,6,2,function()return G.LOOK.floor end,function(_,_,k)if aK[k]<=a3 then return nil end
local bp=(aK[k]-a3-1)%aV
local at=1.0+bp*((bZ.dur-1.6)/aV)return{warnAt=at-G.LAVA_WARN,swapAt=at,swapSlug=G.LOOK.lava,swapMesh="lava",lava=at}end)end,start=function(_,L)L.burn=X({"ACT_LAVA_BOOST","ACT_LAVA_BOOST_LAND"})end,frame=function(cO,L,m,t)if G.fell(m)or L.burn[m.action]then return"fail"end
local row=G.grounded(m)and G.stood_on(cO,m,t)or nil
if row~=nil and row.lava~=nil and t>=row.lava+0.1 then return"fail"end
return nil
end})O({key="ice",word="Cross the ice!",icon="flag",tone="cold",time=7.0,hint="to the gold pad - it is slippery",build=function(bw)box(bw,0,0,-1500,6,1,3,G.LOOK.floor)box(bw,-200,0,-700,2,1,5,G.LOOK.ice,"ice")box(bw,200,0,300,2,1,5,G.LOOK.ice,"ice")bw.goal=box(bw,0,0,1200,6,1,4,G.LOOK.gold)start(bw,0,-1500,450,150,0,0)end,frame=function(ca,_,m,t)if G.fell(m)then return"fail"end
if G.stood_on(ca,m,t)==ca.goal then return"pass"end
return nil
end})O({key="gap",word="Long-jump the gap!",icon="flag",tone="accent",time=7.0,hint="run, Z, then A - over to the gold",build=function(bM)box(bM,0,0,-1200,6,1,6,G.LOOK.floor)bM.goal=box(bM,0,-J,600,6,1,4,G.LOOK.gold)start(bM,0,-1550,450,200,0,0)end,frame=function(cb,_,m,t)if G.fell(m)then return"fail"end
if G.stood_on(cb,m,t)==cb.goal then return"pass"end
return nil
end})O({key="climb",word="Reach the top!",icon="star",tone="best",time=6.0,hint="up the steps to the gold",build=function(bx)N(bx)for k=0,3 do
local w=8-2*k
box(bx,0,(k+1)*J,0,w,1,w,k%2==0 and G.LOOK.rim or G.LOOK.floor)end
bx.goal=box(bx,0,5*J,0,2,1,2,G.LOOK.gold)start(bx,0,0,900,900,0,0)bx.ring=true
end,frame=function(cc,_,m,t)if G.stood_on(cc,m,t)==cc.goal then return"pass"end
return nil
end})O({key="high",word="Get up high!",icon="down",tone="accent",time=5.0,hint="on top of a pillar at the whistle",build=function(bN)N(bN)
local spots=places(bN,math.max(4,math.min(8,math.ceil(bN.n/2)+3)),820,520,81,0)for k,s in ipairs(spots)do
local bf=2+(k%2)box(bN,s.x,bf*J,s.z,2,bf,2,G.LOOK.accent,nil,{high=true})end
end,frame=function(cP,L,m,t)P(cP,L,m,t)end,finish=function(cQ,L,m,t)P(cQ,L,m,t)return G.recent(L,t,function(r)return r.high==true end)~=nil and"pass"or"fail"end})G.LIGHT_HOP=1.6
G.LIGHT_HOP_LEAST=1.2
G.LIGHT_TELL=0.7
G.LIGHT_LAST=1.5
function G.light_near(k)
local was=k-1
local i,j=was//4,was%4
local near={}for di=-1,1 do
for dj=-1,1 do
local ni,nj=i+di,j+dj
if(di~=0 or dj~=0)and ni>=0 and ni<4 and nj>=0 and nj<4 then
near[#near+1]=ni*4+nj+1
end
end
end
return near
end
O({key="light",word="Follow the light!",icon="circle",tone="good",time=6.0,hint="be on the lit tile at the whistle - amber lights next",build=function(aW)
local aG=math.max(G.LIGHT_HOP_LEAST,G.LIGHT_HOP/(aW.speedMul or 1))
local aL=math.max(1,1+math.floor((aW.dur-G.LIGHT_LAST-aG)/aG))tiles(aW,4,3,function()return G.LOOK.floor end)
local taken={}for k=1,math.max(1,aW.n or 1)do
local x,_,z=G.spot_of(aW,k,aW.n)for t,row in ipairs(aW.pieces)do
if G.over(row,x,z,60)then taken[t]=true end
end
end
local ab={G.rint(aW.seed,1,91,1,16)}for k=2,aL+1 do
local near=G.light_near(ab[k-1])if k==aL+1 then
local free={}for _,t in ipairs(near)do
if t~=ab[1]and not taken[t]then free[#free+1]=t end
end
if#free==0 then
for _,t in ipairs(near)do if t~=ab[1]then free[#free+1]=t end end
end
if#free>0 then near=free end
end
ab[k]=near[G.rint(aW.seed,k,91,1,#near)]end
aW.route,aW.hops,aW.lightHop=ab,aL,aG
for k,bq in ipairs(ab)do
local row=aW.pieces[bq]row.lit=row.lit or{}
local from=(k-1)*aG
local br=(k==#ab)and math.huge or k*aG
row.lit[#row.lit+1]={from,br}if k>1 then
row.soon=row.soon or{}row.soon[#row.soon+1]={math.max(0,from-G.LIGHT_TELL),from}end
end
end,frame=function(cR,L,m,t)P(cR,L,m,t)end,finish=function(cS,L,m,t)P(cS,L,m,t)return G.recent(L,t,function(r,at)return G.is_lit(r,at)end)~=nil and"pass"or"fail"end})
function G.is_lit(row,t)for _,w in ipairs(row.lit or{})do
if t>=w[1]and t<w[2]then return true end
end
return false
end
G.ROOF_UP=3
O({key="cover",word="Take cover!",icon="square",tone="warn",time=5.0,hint="under a roof when the sky falls",build=function(aX)N(aX)aX.roofs={}
local spots=places(aX,math.max(2,math.min(5,math.ceil(aX.n/4)+1)),650,800,101,0)for _,s in ipairs(spots)do
box(aX,s.x,G.ROOF_UP*J,s.z,1,G.ROOF_UP,1,G.LOOK.rim)aX.roofs[#aX.roofs+1]=box(aX,s.x,(G.ROOF_UP+1)*J,s.z,3,1,3,G.LOOK.accent)end
aX.storm={}for k=1,14 do
aX.storm[k]={x=G.rspan(aX.seed,k,107,-1050,1050),z=G.rspan(aX.seed,k,108,-1050,1050),at=aX.dur-0.25+k*0.03}end
end,frame=function(cT,L,m,t)for _,r in ipairs(cT.roofs)do
if G.over(r,m.pos.x,m.pos.z,-20)and m.pos.y<r.y-20 and m.pos.y>-100 then L.underAt=t end
end
end,finish=function(cU,L,m,t)for _,r in ipairs(cU.roofs)do
if G.over(r,m.pos.x,m.pos.z,-20)and m.pos.y<r.y-20 and m.pos.y>-100 then return"pass"end
end
if L.underAt~=nil and t-L.underAt<=G.SETTLE then return"pass"end
return"fail"end,props=function(cV,t,put)for k,s in ipairs(cV.storm)do
local u=(s.at-t)/0.8
if u>=0 and u<=1 then put("st"..k,"bobomb",s.x,u*1400,s.z,{scale=1.2,anim=0})end
if t>=s.at and not s.boomed and G.on_boom~=nil then
s.boomed=true
G.on_boom(s.x,0,s.z)end
end
end})O({key="crates",word="Smash a crate!",icon="square",tone="accent",time=4.5,hint="punch, kick or ground-pound one",build=function(bO)N(bO)bO.crates=places(bO,math.max(4,math.min(8,math.ceil(bO.n/2)+3)),900,380,111,200)end,start=function(_,L)L.hit=X(aE)L.pound=X(R)end,frame=function(cW,L,m)
local yaw=m.faceAngle~=nil and(m.faceAngle.y or 0)or 0
local fx,fz=math.sin(yaw*math.pi/32768),math.cos(yaw*math.pi/32768)for k,c in ipairs(cW.crates)do
local dx,dz=c.x-m.pos.x,c.z-m.pos.z
local d2=dx*dx+dz*dz
local av=false
if L.hit[m.action]and d2<190*190 and m.pos.y<260 then
local d=math.sqrt(d2)av=d<70 or(dx*fx+dz*fz)/d>0.3
elseif L.pound[m.action]and d2<130*130 then
av=true
end
if av then
L.broke=k
G.puff(c.x,80,c.z)G.sfx("break")return"pass"end
end
return nil
end,props=function(cX,_,put,L)for k,c in ipairs(cX.crates)do
if not(L~=nil and L.broke==k)then put("cr"..k,"crate",c.x,0,c.z,{scale=0.9})end
end
end})
function G.goomba_at(cY,k,t)
local g=cY.walkers[k]
local a=g.ph+t*g.spin
return g.x+math.cos(a)*g.r,g.z+math.sin(a)*g.r,a
end
O({key="stomp",word="Stomp a Goomba!",icon="down",tone="bad",time=6.0,hint="land on top of one",build=function(bg)N(bg)
local at=places(bg,math.max(4,math.min(9,math.ceil(bg.n/3)+4)),760,450,121,0)bg.walkers={}for k,s in ipairs(at)do
bg.walkers[k]={x=s.x,z=s.z,r=G.rspan(bg.seed,k,122,120,260),ph=G.rspan(bg.seed,k,123,0,6.28),spin=(G.r01(bg.seed,k,124)<0.5 and-1 or 1)*1.1}end
end,frame=function(cd,L,m,t)if m.vel==nil or m.vel.y>=0 then return nil end
for k=1,#cd.walkers do
local x,z=G.goomba_at(cd,k,t)if(m.pos.x-x)^2+(m.pos.z-z)^2<115*115 and m.pos.y>20 and m.pos.y<170 then
L.squashed=k
if m.vel~=nil then m.vel.y=42 end
G.sfx("stomp")return"pass"end
end
return nil
end,props=function(b_,t,put,L)for k=1,#b_.walkers do
local x,z,a=G.goomba_at(b_,k,t)
local yaw=math.floor((math.atan(-math.sin(a),math.cos(a))+(b_.walkers[k].spin>0 and 0 or math.pi))*32768/math.pi)%65536
local bs=L~=nil and L.squashed==k
put("gm"..k,"goomba",x,0,z,{yaw=yaw,anim=0,scale=bs and{1.6,0.4,1.6}or 1.4})end
end})O({key="spin",word="Spin the stick!",icon="ring",tone="info",time=4.5,hint="round and round - three whole turns",build=function(ce)N(ce)ce.need=3 end,frame=function(cZ,L,m)
local c=m.controller
if c==nil then return nil end
local sx,sy=c.stickX or 0,c.stickY or 0
if sx*sx+sy*sy<40*40 then L.lastA=nil return nil end
local a=math.atan(sy,sx)if L.lastA~=nil then
local d=a-L.lastA
if d>math.pi then d=d-2*math.pi elseif d<-math.pi then d=d+2*math.pi end
L.turn=(L.turn or 0)+d
end
L.lastA=a
if math.abs(L.turn or 0)>=cZ.need*2*math.pi then return"pass"end
return nil
end,meter=function(c_,L)return math.floor(math.abs(L.turn or 0)/(2*math.pi)*10)/10,c_.need end})O({key="mash",word="Mash B!",icon="letter",tone="good",time=4.0,hint="as fast as you can",build=function(cf)N(cf)cf.need=14 end,frame=function(c0,L,m)
local c=m.controller
local b=_G["B_BUTTON"]or 0x4000
if c~=nil and math.floor((c.buttonPressed or 0)/b)%2==1 then L.n=(L.n or 0)+1 end
if(L.n or 0)>=c0.need then return"pass"end
return nil
end,meter=function(c1,L)return L.n or 0,c1.need end})O({key="dive",word="Dive onto the gold!",icon="flag",tone="best",time=5.0,hint="run, then B - slide in on a gold tile",build=function(cg)
local aM={}for k=1,3 do aM[G.order(16,cg.seed,131)[k]]=true end
tiles(cg,4,3,function(_,_,k)return aM[k]and G.LOOK.gold or G.LOOK.floor end,
function(_,_,k)return{gold=aM[k]==true}end)end,start=function(_,L)L.dive=X(aC)end,frame=function(c2,L,m,t)if not L.dive[m.action]then return nil end
local row=G.stood_on(c2,m,t)if row~=nil and row.gold then return"pass"end
return nil
end})O({key="pounds",word="Ground-pound 3 times!",icon="down",tone="accent",time=5.0,hint="jump, Z - three times",build=function(ch)N(ch)ch.need=3 end,start=function(_,L)L.sets=X(R)end,frame=function(c3,L,m)if T(L,m,L.sets,"pounds")then G.sfx("pop")end
if(L.pounds or 0)>=c3.need then return"pass"end
return nil
end,meter=function(c4,L)return L.pounds or 0,c4.need end})G.SHRINK_WARN=0.9
local function ay(i,j)return math.floor(math.max(math.abs(i-2.5),math.abs(j-2.5)))end
O({key="shrink",word="Stay on the plate!",icon="circle",tone="warn",time=6.0,default="pass",hint="the edge falls away - stay in the middle",build=function(b0)
local goes={[2]=b0.dur*0.35,[1]=b0.dur*0.7}tiles(b0,6,2,function(i,j)return ay(i,j)==0 and G.LOOK.gold or G.LOOK.floor end,
function(i,j)
local at=goes[ay(i,j)]if at==nil then return nil end
return{warnAt=at-G.SHRINK_WARN,till=at}end)end,frame=function(_,_,m)if G.fell(m)then return"fail"end return nil end})
function G.star_at(c5,t)
local a=c5.starPh+t*1.25
return math.sin(a)*800,160+120*math.sin(a*2.3),math.sin(a*0.7+1.1)*800
end
O({key="star",word="Catch the star!",icon="star",tone="best",time=5.0,hint="touch it - it will not wait",build=function(b1)N(b1)b1.starPh=G.rspan(b1.seed,1,141,0,6.28)end,frame=function(c6,_,m,t)
local x,y,z=G.star_at(c6,t)if(m.pos.x-x)^2+(m.pos.y+60-y)^2+(m.pos.z-z)^2<150*150 then
G.sfx("star")return"pass"end
return nil
end,props=function(c7,t,put,L)if L~=nil and L.result=="pass"then return end
local x,y,z=G.star_at(c7,t)put("star","star",x,y,z,{yaw=math.floor(t*9000)%65536,scale=1.2})end})O({key="storm",word="Survive the storm!",icon="bomb",tone="bad",time=14.0,boss=true,default="pass",hint="shells and Bob-ombs - one hit and you are out of it",build=function(bt)N(bt)aF(bt,12+bt.level*2,1100,151,0.3,bt.dur-1.6)aU(bt,8+bt.level,950,161,1.5,bt.dur-0.1)end,frame=function(ci,_,m,t)if G.fell(m)then return"fail"end
local x,z=G.shell_hits(ci,m,t)if x~=nil then G.knock(m,x,z)G.sfx("hit")return"fail"end
local d=G.blast_hits(ci,m,t)if d~=nil then G.knock(m,d.x,d.z)return"fail"end
return nil
end,props=function(cj,t,put)ae(cj,t,put)ah(cj,t,put)end})O({key="summit",word="Climb to the summit!",icon="flag",tone="best",time=16.0,boss=true,hint="up the spiral - a fall lands you back on the deck",build=function(bz)N(bz)box(bz,0,9*J,0,2,9,2,G.LOOK.rim)
local steps=12
for k=1,steps do
local a=(k-1)*(2*math.pi/8)
local x,z=math.sin(a)*500,math.cos(a)*500
box(bz,x,k*0.75*J,z,2,1,2,k%2==0 and G.LOOK.floor or G.LOOK.wall)end
bz.goal=box(bz,0,10*J,0,3,1,3,G.LOOK.gold)start(bz,0,860,450,100,0,math.pi)end,frame=function(ck,_,m,t)if G.stood_on(ck,m,t)==ck.goal then return"pass"end
return nil
end})G.CRUMBLE_WARN=0.8
O({key="crumble",word="Last tile standing!",icon="square",tone="warn",time=15.0,boss=true,default="pass",hint="amber tiles fall - keep to the ones that stay",build=function(b2)
local order=G.order(36,b2.seed,171)
local stay=3
local bu=b2.dur-1.0
local aN={}for k=1,36 do aN[order[k]]=k end
tiles(b2,6,2,function()return G.LOOK.floor end,function(_,_,k)if aN[k]<=stay then return nil end
local at=1.2+(36-aN[k])/(36-stay)*bu
return{warnAt=at-G.CRUMBLE_WARN,till=at}end)end,frame=function(_,_,m)if G.fell(m)then return"fail"end return nil end})ak("coinrush","Coin frenzy - grab 10!",14,10,14.0,true,true)
function G.speed_of(level)return G.SPEEDS[math.max(1,math.min(#G.SPEEDS,(level or 0)+1))]end
function G.play_time(row,level)if row.boss then return row.time end
return math.max(G.PLAY_LEAST,row.time/G.speed_of(level))end
function G.intro_time(level)return math.max(G.INTRO_LEAST,G.INTRO/math.sqrt(G.speed_of(level)))end
function G.plan(index,seed,n,level)
local row=G.LIST[index]if row==nil then return nil end
local bh={row=row,key=row.key,seed=math.floor(seed or 1),n=math.max(1,math.floor(n or 1)),level=math.max(0,math.floor(level or 0)),pieces={},word=row.word,tone=row.tone}bh.speedMul=G.speed_of(bh.level)bh.dur=G.play_time(row,bh.level)row.build(bh)if bh.start==nil then start(bh,0,0,800,800,0,0)end
return bh
end
function G.home_plan()
local cl={key="home",seed=1,n=1,level=0,pieces={},dur=0}N(cl,nil,G.LOOK.floor)return cl
end
function G.spot_clear(cm,x,z)
local y=cm.start.y
local floor=false
for _,row in ipairs(cm.pieces)do
if row.mesh~=false and row.from==nil then
if G.over(row,x,z,45)and row.top>y+1 and row.y<y+220 then return false end
if row.nostart and G.over(row,x,z,60)then return false end
if G.over(row,x,z,-30)and math.abs(row.top-y)<4 then floor=true end
end
end
return floor
end
function G.spot_of(bP,k,n)
local s=bP.start
n=math.max(1,n or 1)k=math.max(1,math.min(n,k or 1))
local ag=math.ceil(math.sqrt(n*(s.hw+1)/(s.hd+1)))ag=math.max(1,math.min(n,ag))
local rows=math.ceil(n/ag)
local i,j=(k-1)%ag,math.floor((k-1)/ag)
local x=ag==1 and s.x or s.x-s.hw+(2*s.hw)*i/(ag-1)
local z=rows==1 and s.z or s.z-s.hd+(2*s.hd)*j/(rows-1)if bP.ring then
local u=(k-1)/n*4
local aO,f=math.floor(u),(u%1)*2-1
if aO==0 then x,z=s.x+f*s.hw,s.z-s.hd
elseif aO==1 then x,z=s.x+s.hw,s.z+f*s.hd
elseif aO==2 then x,z=s.x-f*s.hw,s.z+s.hd
else x,z=s.x-s.hw,s.z-f*s.hd end
end
if not G.spot_clear(bP,x,z)then
for r=1,14 do
local found=false
for a=0,11 do
local tx,tz=x+math.sin(a*math.pi/6)*r*70,z+math.cos(a*math.pi/6)*r*70
if G.spot_clear(bP,tx,tz)then x,z,found=tx,tz,true break end
end
if found then break end
end
end
return x,s.y,z,s.yaw
end
function G.frame_plan()
local bQ={key="frame",seed=1,pieces={}}for i=-1,1 do
for j=-1,1 do
box(bQ,i*32*J,G.NET_TOP,j*32*J,32,1,32,G.LOOK.net)end
end
for i=-1,1,2 do
for j=-1,1,2 do
box(bQ,i*1900,3*J,j*1900,2,16,2,G.LOOK.pylon)box(bQ,i*1900,4*J,j*1900,2,1,2,G.LOOK.cap)end
end
return bQ
end
function G.begin(b3)
local L={result=nil,at=nil}if b3.row.start~=nil then b3.row.start(b3,L)end
return L
end
function G.judge(bA,L,m,t)if L.result~=nil or m==nil or m.pos==nil then return L.result end
if t<0 then return nil end
if t>=bA.dur then return G.whistle(bA,L,m,bA.dur)end
if G.fell(m)then
L.result,L.at="fail",t
return L.result
end
if bA.row.frame~=nil then
local r=bA.row.frame(bA,L,m,t)if r=="pass"or r=="fail"then
L.result,L.at=r,t
end
end
return L.result
end
function G.whistle(bH,L,m,t)if L.result~=nil then return L.result end
local r=nil
if bH.row.finish~=nil and m~=nil and m.pos~=nil then r=bH.row.finish(bH,L,m,t)end
if r~="pass"and r~="fail"then r=bH.row.default end
if r=="pass"and G.fell(m)and bH.row.default=="pass"then r="fail"end
L.result,L.at=r,t
return r
end
function G.counts()
local normal,aP=0,0
for _,row in ipairs(G.LIST)do
if row.boss then aP=aP+1 else normal=normal+1 end
end
return normal,aP
end
function G.ready()return#G.LIST>0 and type(G.plan)=="function"and type(G.judge)=="function"end
