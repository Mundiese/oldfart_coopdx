local aM=OF.bind("get_global_timer")
OF=OF or{}
OF.gm_patchwork=OF.gm_patchwork or{}
local G=OF.gm_patchwork
local K={}
G.K=K
K.KEY="patchwork"
K.ROLE="patching"
K.ARENA_KEY="ofM_PatchArena"
K.BOOK_KEY="ofM_PatchBook"
K.ROW="ofPatch"
K.HIT="ofPatchHit"
K.PK_CLAIM,K.PK_OP,K.PK_SNAP,K.PK_ASK,K.PK_BOTS="pwc","pwo","pws","pwa","pwb"
K.CELL=100
K.SIDE_BASE,K.SIDE_PER=36,10
K.SIZES={normal=1,small=0.8,large=1.25}
K.SPEED=22
K.TURN=0x680
K.HYST=0.14
K.PATCH_R=2.3
K.EDGE_KEEP=4
K.TRAIL_MOST=1800
K.PART,K.PARTS=240,8
K.OWNERS="0123456789abcdefghijklmnopqrstuvw"
K.BOT_BASE=16
K.BOT_MOST=15
K.HEAD_R=0.42
K.BUMP=0.8
K.RESPAWN_SECONDS=3
K.PLACE_WAIT=2.5
K.ROW_EVERY=10
K.BOOK_EVERY=15
K.GAP_WAIT,K.ASK_GAP=1.5,3
K.HIT_NEWS=3
K.CAUSE={cut=1,self=2,bump=3,land=4,room=5,long=6,left=7}
K.GOALS={off=0,p25=250,p50=500,p75=750}
K.FILL={off=0,f4=4,f8=8,f12=12}
K.THINK=6
K.BOT_SEND=3
K.BOT_NAMES={"Gingham","Paisley","Tartan","Calico","Chintz","Damask","Argyle","Madras",
"Toile","Ikat","Tweed","Batik","Plaid","Herringbone","Seersucker"}
K.SPAN=1150
K.ANIM=0.55
K.POP=1.4
K.LIP=0.22
K.TRAIL_W=0.27
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
local function bO(a)return math.sin((a or 0)*math.pi/0x8000)end
local function bP(a)return math.cos((a or 0)*math.pi/0x8000)end
local function al(dx,dz)return math.floor(math.atan(dx,dz)*0x8000/math.pi)&0xFFFF end
function G.now()
local modes=OF.gamemodes
return modes~=nil and modes.since_start~=nil and modes.since_start()or 0
end
function G.round()
return OF.packet_round~=nil and OF.packet_round()or 0
end
function G.turn_toward(from,to,most)
local d=((to-from+0x8000)&0xFFFF)-0x8000
if d>most then d=most elseif d<-most then d=-most end
return(from+d)&0xFFFF
end
function G.side_for(players,pick)
local n=math.max(2,math.min(16,players or 2))
local eQ=(K.SIDE_BASE+K.SIDE_PER*math.sqrt(n))*(K.SIZES[pick or"normal"]or 1)
return math.floor(eQ/2+0.5)*2
end
local function aJ(Q,j)
local fP=Q.bdirty
if fP==nil then return end
for b=math.max(0,j-2),math.min(Q.n-1,j+1)do fP[b]=true end
end
function G.new_quilt(n,gN,z0,eR)
local Q={n=n,x0=gN or 0,z0=z0 or 0,cell=eR or K.CELL,own={},count={},
runs={},dirty={},bands={},bdirty={},seq=0,mark={},stamp=0,stack={},hashAt=-1,hash=0,lost=nil}
for fQ=0,n*n-1 do Q.own[fQ]=0 end
for j=0,n-1 do Q.dirty[j]=true end
for b=0,n-1 do Q.bdirty[b]=true end
return Q
end
function G.set(Q,dd,g)
local was=Q.own[dd]
if was==nil or was==g then return false end
if was~=0 then
Q.count[was]=(Q.count[was]or 0)-1
if Q.lost~=nil then Q.lost[was]=true end
end
if g~=0 then Q.count[g]=(Q.count[g]or 0)+1 end
Q.own[dd]=g
local j=dd//Q.n
Q.dirty[j]=true
aJ(Q,j)
Q.hashAt=-1
return true
end
function G.square_at(Q,x,z)
local n=Q.n
local i=math.floor((x-Q.x0)/Q.cell)
local j=math.floor((z-Q.z0)/Q.cell)
if i<0 then i=0 elseif i>=n then i=n-1 end
if j<0 then j=0 elseif j>=n then j=n-1 end
return i,j
end
function G.middle(Q,eI)
local j=eI//Q.n
local i=eI-j*Q.n
return Q.x0+(i+0.5)*Q.cell,Q.z0+(j+0.5)*Q.cell
end
function G.share(Q,g)
if Q==nil or g==nil then return 0 end
return math.floor((Q.count[g]or 0)*1000/(Q.n*Q.n))
end
local function note(changed,fR)
if changed~=nil then changed[#changed+1]=fR end
end
function G.spawn_patch(Q,g,d6,d7,changed)
local n,r=Q.n,K.PATCH_R
local ba=math.ceil(r)
local keep=math.min(K.EDGE_KEEP,n//2-1)
d6=math.max(keep,math.min(n-1-keep,d6))
d7=math.max(keep,math.min(n-1-keep,d7))
local got=0
for d8=-ba,ba do
for d9=-ba,ba do
local de=(d7+d8)*n+d6+d9
local df=Q.own[de]
if d9*d9+d8*d8<=r*r and(df==0 or df==g or(d9==0 and d8==0))then
if G.set(Q,de,g)then
note(changed,de)
got=got+1
end
end
end
end
return got,d7*n+d6
end
function G.fill(Q,g,changed)
local n,own=Q.n,Q.own
local ax,am,ay,az=n,-1,n,-1
for dg=0,n*n-1 do
if own[dg]==g then
local j=dg//n
local i=dg-j*n
if i<ax then ax=i end
if i>am then am=i end
if j<ay then ay=j end
if j>az then az=j end
end
end
if am<0 then return 0 end
ax,am=math.max(0,ax-1),math.min(n-1,am+1)
ay,az=math.max(0,ay-1),math.min(n-1,az+1)
Q.stamp=Q.stamp+1
local mark,st,cG,top=Q.mark,Q.stamp,Q.stack,0
local function seed(cH)
if own[cH]~=g and mark[cH]~=st then
mark[cH]=st
top=top+1
cG[top]=cH
end
end
for i=ax,am do
seed(ay*n+i)
seed(az*n+i)
end
for j=ay,az do
seed(j*n+ax)
seed(j*n+am)
end
while top>0 do
local bF=cG[top]
top=top-1
local j=bF//n
local i=bF-j*n
if i>ax then seed(bF-1)end
if i<am then seed(bF+1)end
if j>ay then seed(bF-n)end
if j<az then seed(bF+n)end
end
local got=0
for j=ay,az do
for i=ax,am do
local cI=j*n+i
if own[cI]~=g and mark[cI]~=st then
G.set(Q,cI,g)
note(changed,cI)
got=got+1
end
end
end
return got
end
function G.claim(Q,g,cells,changed)
local got=0
for _,eJ in ipairs(cells)do
if G.set(Q,eJ,g)then
note(changed,eJ)
got=got+1
end
end
return got+G.fill(Q,g,changed)
end
function G.clear(Q,g,changed)
if(Q.count[g]or 0)<=0 then return 0 end
local got=0
for dh=0,Q.n*Q.n-1 do
if Q.own[dh]==g then
G.set(Q,dh,0)
note(changed,dh)
got=got+1
end
end
return got
end
function G.copy(ai,src)
if ai==nil or ai.n~=src.n then
ai=G.new_quilt(src.n,src.x0,src.z0,src.cell)
end
local n,di,dj=src.n,ai.own,src.own
for j=0,n-1 do
local base,ck=j*n,false
for cJ=base,base+n-1 do
if di[cJ]~=dj[cJ]then
di[cJ]=dj[cJ]
ck=true
end
end
if ck then
ai.dirty[j]=true
aJ(ai,j)
end
end
for g in pairs(ai.count)do ai.count[g]=nil end
for g,c in pairs(src.count)do ai.count[g]=c end
ai.seq,ai.hashAt,ai.x0,ai.z0=src.seq,-1,src.x0,src.z0
return ai
end
function G.hash(Q)
if Q.hashAt==Q.seq then return Q.hash end
local h=Q.n
local own=Q.own
for fS=0,Q.n*Q.n-1 do h=(h*31+own[fS]+1)&0x3FFFFFFF end
Q.hash,Q.hashAt=h,Q.seq
return h
end
function G.row_runs(Q,j)
local runs=Q.runs[j]
if runs~=nil and not Q.dirty[j]then return runs end
runs=runs or{}
local k=0
local n,own=Q.n,Q.own
local base=j*n
local i=0
while i<n do
local g=own[base+i]
local gO=i
while i+1<n and own[base+i+1]==g do i=i+1 end
if g~=0 then
runs[k+1],runs[k+2],runs[k+3]=gO,i,g
k=k+3
end
i=i+1
end
for x=k+1,#runs do runs[x]=nil end
Q.runs[j],Q.dirty[j]=runs,false
return runs
end
function G.encode_path(n,cells)
if#cells==0 then return""end
local out={tostring(cells[1]),"."}
local c4,run=nil,0
local function bQ()
if c4~=nil then
out[#out+1]=run>1 and(c4..run)or c4
end
c4,run=nil,0
end
for k=2,#cells do
local d=cells[k]-cells[k-1]
local c
if d==1 and cells[k]%n~=0 then c="r"
elseif d==-1 and cells[k-1]%n~=0 then c="l"
elseif d==n then c="d"
elseif d==-n then c="u"end
if c==nil then
bQ()
out[#out+1]="j"..cells[k].."."
elseif c==c4 then
run=run+1
else
bQ()
c4,run=c,1
end
end
bQ()
return table.concat(out)
end
function G.decode_path(n,text,most)
if type(text)~="string"then return nil end
local first,rest=string.match(text,"^(%d+)%.(.*)$")
first=tonumber(first)
if first==nil or first<0 or first>=n*n then return nil end
local cells={first}
local at=first
most=most or K.TRAIL_MOST
local bl=1
while bl<=#rest do
local c,digits,eS=string.match(rest,"^([rlduj])(%d*)()",bl)
if c==nil then return nil end
bl=eS
if c=="j"then
if string.sub(rest,bl,bl)~="."then return nil end
bl=bl+1
at=tonumber(digits)
if at==nil or at<0 or at>=n*n then return nil end
cells[#cells+1]=at
else
local count=digits==""and 1 or tonumber(digits)
if count==nil or count<1 then return nil end
for _=1,count do
local i=at%n
if c=="r"then
if i+1>=n then return nil end
at=at+1
elseif c=="l"then
if i==0 then return nil end
at=at-1
elseif c=="d"then
if at+n>=n*n then return nil end
at=at+n
else
if at-n<0 then return nil end
at=at-n
end
cells[#cells+1]=at
if#cells>most then return nil end
end
end
if#cells>most then return nil end
end
return cells
end
function G.encode_quilt(Q)
local out={}
local own=Q.own
local total=Q.n*Q.n
local aK=0
while aK<total do
local g=own[aK]
local from=aK
while aK+1<total and own[aK+1]==g do aK=aK+1 end
out[#out+1]=string.sub(K.OWNERS,g+1,g+1)..(aK-from+1)..","
aK=aK+1
end
return table.concat(out)
end
function G.decode_quilt(Q,text)
if type(text)~="string"then return false end
local total=Q.n*Q.n
local cK={}
local bG=0
for gP,bH in string.gmatch(text,"([0-9a-w])(%d+),")do
local g=string.find(K.OWNERS,gP,1,true)-1
bH=tonumber(bH)
if bH==nil or bG+bH>total then return false end
for k=bG,bG+bH-1 do cK[k]=g end
bG=bG+bH
end
if bG~=total then return false end
for g in pairs(Q.count)do Q.count[g]=nil end
for k=0,total-1 do
local g=cK[k]
Q.own[k]=g
if g~=0 then Q.count[g]=(Q.count[g]or 0)+1 end
end
for j=0,Q.n-1 do Q.dirty[j]=true end
for b=0,Q.n-1 do Q.bdirty[b]=true end
Q.hashAt=-1
return true
end
function G.split(text,size)
local parts={}
for at=1,#text,size do parts[#parts+1]=string.sub(text,at,at+size-1)end
return parts
end
K.PT_STEP=30
function G.new_needle()
return{ci=nil,cj=nil,home=true,cells={},set={},pts={},lx=nil,lz=nil}
end
function G.needle_reset(W)
W.ci,W.cj,W.home=nil,nil,true
W.cells,W.set,W.pts={},{},{}
W.lx,W.lz=nil,nil
end
local function aH(W,Q,g,i,j)
local cL=j*Q.n+i
W.ci,W.cj=i,j
if Q.own[cL]==g then
W.home=true
if#W.cells>0 then
local line=W.cells
W.cells,W.set,W.pts={},{},{}
return"claim",line
end
W.pts={}
return nil
end
if W.set[cL]then return"self"end
W.home=false
W.cells[#W.cells+1]=cL
W.set[cL]=#W.cells
if#W.cells>K.TRAIL_MOST then return"long"end
return nil
end
function G.needle_move(W,Q,g,x,z)
local fx,fz=(x-Q.x0)/Q.cell,(z-Q.z0)/Q.cell
local n=Q.n
fx=math.max(0,math.min(n-0.001,fx))
fz=math.max(0,math.min(n-0.001,fz))
local bb,line
if W.ci==nil or math.abs(fx-W.ci-0.5)>2.5 or math.abs(fz-W.cj-0.5)>2.5 then
W.cells,W.set,W.pts={},{},{}
bb,line=aH(W,Q,g,math.floor(fx),math.floor(fz))
else
local ni,nj=W.ci,W.cj
local bR,bS=0,0
if fx>=W.ci+1+K.HYST then ni,bR=W.ci+1,fx-W.ci-1
elseif fx<W.ci-K.HYST then ni,bR=W.ci-1,W.ci-fx end
if fz>=W.cj+1+K.HYST then nj,bS=W.cj+1,fz-W.cj-1
elseif fz<W.cj-K.HYST then nj,bS=W.cj-1,W.cj-fz end
if ni~=W.ci and nj~=W.cj then
local e,l
if bR>=bS then e,l=aH(W,Q,g,ni,W.cj)else e,l=aH(W,Q,g,W.ci,nj)end
if e~=nil then bb,line=e,l end
if e=="self"or e=="long"then return e end
end
if ni~=W.ci or nj~=W.cj then
local e,l=aH(W,Q,g,ni,nj)
if e~=nil then bb,line=e,l end
end
end
if W.home then
W.lx,W.lz=x,z
else
local dl=W.pts
if#dl==0 and W.lx~=nil then
dl[1],dl[2]=W.lx,W.lz
end
local lx,lz=dl[#dl-1],dl[#dl]
if lx==nil or(x-lx)^2+(z-lz)^2>=K.PT_STEP*K.PT_STEP then
dl[#dl+1],dl[#dl+2]=x,z
end
W.lx,W.lz=x,z
end
return bb,line
end
function G.on_line(W,Q,x,z)
if W==nil or#W.cells==0 then return false end
local i,j=G.square_at(Q,x,z)
return W.set[j*Q.n+i]~=nil
end
function G.nearest_own(Q,g,gQ,gR,most)
local n,own=Q.n,Q.own
for r=0,most or 20 do
local best,bT=nil,math.huge
for dm=-r,r do
local j=gR+dm
if j>=0 and j<n then
local step=(dm==-r or dm==r)and 1 or 2*r
if r==0 then step=1 end
for eT=-r,r,step do
local i=gQ+eT
if i>=0 and i<n and own[j*n+i]==g then
local d=eT*eT+dm*dm
if d<bT then best,bT=j*n+i,d end
end
end
end
end
if best~=nil then return best,math.sqrt(bT)end
end
return nil
end
K.ACT=at_load("allocate_shared_action",ACT_GROUP_MOVING|ACT_FLAG_MOVING)
function G.riding(m)
return m~=nil and K.ACT~=nil and OF.act.of(m)==K.ACT
end
local me={}
G.me=me
local J={}
G.book=J
local host={}
G.host=host
function G.forget()
me.state,me.life,me.deadAt,me.placeAt,me.spot="wait",0,nil,nil,nil
me.heading,me.want=0,nil
me.frame,me.rowAt,me.scoreSaid,me.hitSeq=0,-100,nil,0
me.needle=G.new_needle()
me.claimNo=0
me.span,me.camX,me.camZ=nil,nil,nil
me.started=false
J.Q,J.V,J.vbuf,J.round=nil,nil,nil,nil
J.pending,J.preds,J.snap={},{},nil
J.askedAt,J.behindSince=-100,nil
J.anims,J.pops,J.kills,J.taker={},{},{},{}
J.bots,J.needles,J.heads={},{},{}
J.rowsSeen,J.ran={},false
host.seq,host.lives,host.dead,host.rows,host.hits=0,{},{},{},{}
host.bots,host.bookSaid,host.bookAt,host.botAt,host.asks={},nil,-100,0,{}
host.frame,host.prevs,host.botsQuiet=0,{},0
end
G.forget()
function G.arena()
return OF.flat.arena(K.ARENA_KEY)
end
function G.in_room(bU)
return OF.flat.stands_here(G.arena(),bU)
end
function G.seat_here(bV)
local a=G.arena()
local np=gNetworkPlayers[bV or 0]
return a~=nil and np~=nil and np.currLevelNum==a.level and np.currAreaIndex==a.area
end
K.SEAT_ROLES={[K.ROLE]=true}
function G.seats()
local tick=aM()or me.frame
if J.seats==nil or J.seatsAt~=tick then
J.seats,J.seatsAt=OF.flat.seats(K.SEAT_ROLES),tick
end
return J.seats
end
function G.fill_to()
return K.FILL[OF.gamemodes.option_now("bots")or"off"]or 0
end
function G.bots_wanted(dn)
local dp=G.fill_to()
if dp<=0 then return 0 end
return math.max(0,math.min(K.BOT_MOST,dp-(dn or#G.seats())))
end
G.PLACES={empty={x=0,z=0,y=1}}
function G.publish_arena(eU)
local cl=#G.seats()
local n=math.min(16,cl+G.bots_wanted(cl))
local eV=G.side_for(n,OF.gamemodes.option_now("size"))
local text=OF.flat.arena_text(K.ARENA_KEY,eV*K.CELL/2,n,eU,G.PLACES.empty)
if text==nil then return G.arena()~=nil end
OF.util.publish(K.ARENA_KEY,text)
return true
end
function G.quilt()
local a=G.arena()
if a==nil then return nil end
local round=G.round()
local bW=math.floor(2*a.reach/K.CELL+0.5)
local Q=J.Q
if Q==nil or J.round~=round or Q.n~=bW then
Q=G.new_quilt(bW,a.x-bW*K.CELL/2,a.z-bW*K.CELL/2,K.CELL)
J.Q,J.V,J.vbuf,J.round=Q,Q,nil,round
J.preds,J.snap={},nil
for owner,W in pairs(J.needles)do G.needle_reset(W)J.needles[owner]=nil end
G.needle_reset(me.needle)
end
return Q
end
function G.view()
return J.V or J.Q
end
function G.picture()
local Q=J.Q
if Q==nil then return nil end
local bn=OF.gamemodes.state()==OF.gamemodes.COUNTDOWN
if not bn and(Q.seq>0 or J.preview==nil or J.preview.round~=J.round)then
return G.view()
end
local list=G.seats()
local key=table.concat(list,",").."/"..tostring(G.bots_wanted(#list)).."/"..tostring(Q.n)
local d5=J.preview
if bn and(d5==nil or d5.key~=key or d5.round~=J.round)then
d5=G.new_quilt(Q.n,Q.x0,Q.z0,Q.cell)
d5.key,d5.round=key,J.round
local count=#list+G.bots_wanted(#list)
for eW,gS in ipairs(list)do
local cs=G.ring_spot(eW,count)
if cs~=nil then
local gT,gU=G.square_at(d5,cs.x,cs.z)
G.spawn_patch(d5,gS+1,gT,gU,nil)
end
end
J.preview=d5
end
return d5 or G.view()
end
function G.ring_spot(eX,count,a)
a=a or G.arena()
if a==nil then return nil end
local cM=((a.seed or 0)%360)*math.pi/180+(eX-1)*2*math.pi/math.max(1,count)
local fT,fU=math.cos(cM),math.sin(cM)
return{x=a.x+fT*a.reach*0.55,y=a.y,z=a.z+fU*a.reach*0.55,yaw=al(-fU,fT)}
end
function G.start_spot(bE)
local list=G.seats()
local eY=OF.flat.seat_of(list,bE)or 1
return G.ring_spot(eY,#list+G.bots_wanted(#list))
end
local function aP(Q,gV,gW,who)
local n,own=Q.n,Q.own
local bd=math.ceil(K.PATCH_R)+1
local rr=(K.PATCH_R+1)^2
for eZ=-bd,bd do
local j=gW+eZ
if j>=0 and j<n then
for e_=-bd,bd do
local i=gV+e_
if i>=0 and i<n and e_*e_+eZ*eZ<=rr then
local g=own[j*n+i]
if g~=0 and g~=who then return false end
end
end
end
end
return true
end
G.patch_free=aP
local function ab(Q,ea,fV,fW)
local n=Q.n
local near=40
for _,h in ipairs(ea or{})do
if h.alive then
local gX,gY=G.square_at(Q,h.x,h.z)
local d=math.sqrt((gX-fV)^2+(gY-fW)^2)
if d<near then near=d end
local W=h.needle
if W~=nil then
for x=1,#W.cells,4 do
local c=W.cells[x]
local lj=c//n
local fX=math.sqrt((c-lj*n-fV)^2+(lj-fW)^2)
if fX<near then near=fX end
end
end
end
end
return near
end
function G.free_depth(Q,who)
local n,own=Q.n,Q.own
local P={}
for j=0,n-1 do
for i=0,n-1 do
local bo=j*n+i
local g=own[bo]
if g~=0 and g~=who then P[bo]=0
else
local d=math.min(i+1,j+1,n-i,n-j)
if i>0 then d=math.min(d,P[bo-1]+1)end
if j>0 then
d=math.min(d,P[bo-n]+1)
if i>0 then d=math.min(d,P[bo-n-1]+1)end
if i<n-1 then d=math.min(d,P[bo-n+1]+1)end
end
P[bo]=d
end
end
end
for j=n-1,0,-1 do
for i=n-1,0,-1 do
local bI=j*n+i
local d=P[bI]
if d>0 then
if i<n-1 then d=math.min(d,P[bI+1]+1)end
if j<n-1 then
d=math.min(d,P[bI+n]+1)
if i<n-1 then d=math.min(d,P[bI+n+1]+1)end
if i>0 then d=math.min(d,P[bI+n-1]+1)end
end
P[bI]=d
end
end
end
return P
end
function G.fair_square(Q,bX,who,count,tries)
local n=Q.n
local keep=math.min(K.EDGE_KEEP+1,n//2-1)
local owner=(who or 0)>K.BOT_BASE and who or(who or 0)+1
local best,U=nil,-math.huge
for k=1,tries or 14 do
local u=OF.flat.unit(who or 0,count or 0,k*2+901)
local v=OF.flat.unit(who or 0,count or 0,k*2+902)
local e0=keep+math.floor(u*(n-2*keep))
local e1=keep+math.floor(v*(n-2*keep))
if aP(Q,e0,e1,owner)then
local score=ab(Q,bX,e0,e1)
if score>U then best,U={ci=e0,cj=e1},score end
end
end
if best~=nil then return best end
local cN=G.free_depth(Q,owner)
local most=0
for j=keep,n-1-keep do
for i=keep,n-1-keep do
local d=cN[j*n+i]
if d>most then most=d end
end
end
if most>0 then
for j=keep,n-1-keep do
for i=keep,n-1-keep do
if cN[j*n+i]==most then
local score=ab(Q,bX,i,j)
if score>U then best,U={ci=i,cj=j},score end
end
end
end
return best
end
for k=1,tries or 14 do
local u=OF.flat.unit(who or 0,count or 0,k*2+901)
local v=OF.flat.unit(who or 0,count or 0,k*2+902)
local fY=keep+math.floor(u*(n-2*keep))
local fZ=keep+math.floor(v*(n-2*keep))
local score=ab(Q,bX,fY,fZ)
if score>U then best,U={ci=fY,cj=fZ},score end
end
return best
end
function G.is_bot(owner)return owner>K.BOT_BASE end
function G.name_of(owner)
if owner==nil or owner<=0 then return"?"end
if G.is_bot(owner)then return K.BOT_NAMES[owner-K.BOT_BASE]or"Bot"end
local li=OF.util.local_from_global(owner-1)
local f_=li~=nil and gNetworkPlayers[li]or nil
return f_~=nil and f_.name or"?"
end
function G.colour_of(owner)
if G.is_bot(owner)then
local b=(G.authority()and host.bots[owner])or J.bots[owner]
return OF.flat.seat_colour(b~=nil and b.hue or(owner-K.BOT_BASE+7))
end
return OF.flat.seat_colour(owner)
end
local function c5(Q,changed)
table.sort(changed)
local runs={}
local n=Q.n
local k=1
while k<=#changed do
local eK=changed[k]
local j=eK//n
local f0=eK-j*n
local e2=f0
while k+1<=#changed and changed[k+1]==changed[k]+1 and changed[k+1]//n==j do
k=k+1
e2=e2+1
end
runs[#runs+1]={j=j,i0=f0,i1=e2}
k=k+1
end
return runs
end
function G.flash(Q,owner,changed,mine)
if#changed==0 then return end
local runs=c5(Q,changed)
table.insert(J.anims,{at=G.now(),owner=owner,runs=runs})
while#J.anims>8 do table.remove(J.anims,1)end
if mine then
local sx,sz=0,0
for _,f1 in ipairs(changed)do
local x,z=G.middle(Q,f1)
sx,sz=sx+x,sz+z
end
local f2=#changed*100/(Q.n*Q.n)
table.insert(J.pops,{at=G.now(),x=sx/#changed,z=sz/#changed,
text=string.format("+%.1f%%",f2)})
while#J.pops>4 do table.remove(J.pops,1)end
end
end
function G.refresh_view()
local Q=J.Q
if Q==nil then return end
if#J.preds==0 then
J.V=Q
return
end
J.vbuf=G.copy(J.vbuf,Q)
for _,p in ipairs(J.preds)do G.claim(J.vbuf,p.owner,p.cells)end
J.V=J.vbuf
end
function G.feed(owner,R,bY)
if R~=nil and R>0 and R~=owner then J.kills[R]=(J.kills[R]or 0)+1 end
if not OF.util.asks(OF.hud,"feed_push")then return end
local bZ=owner==G.my_owner()
local cO=R==G.my_owner()
if bY==K.CAUSE.room or bY==K.CAUSE.left then return end
if R~=nil and R>0 and R~=owner then
OF.hud.feed_push({left=G.name_of(R),icon="kill",right=G.name_of(owner),mine=bZ or cO})
if cO then OF.gamemodes.cue("good")end
elseif bY==K.CAUSE.self then
OF.hud.feed_push({left=OF.lang.fill("@ crossed their own line",G.name_of(owner)),mine=bZ})
else
OF.hud.feed_push({left=OF.lang.fill("@ came undone",G.name_of(owner)),mine=bZ})
end
end
function G.apply_op(op)
local Q=J.Q
local changed={}
local bJ=G.my_owner()
if op.k=="S"then
local j=(op.c or 0)//Q.n
G.spawn_patch(Q,op.g,op.c-j*Q.n,j,changed)
elseif op.k=="C"then
local cells=G.decode_path(Q.n,op.t)
if cells~=nil then
Q.lost={}
G.claim(Q,op.g,cells,changed)
for owner in pairs(Q.lost)do
if owner~=op.g and(Q.count[owner]or 0)<=0 then J.taker[owner]=op.g end
end
Q.lost=nil
end
elseif op.k=="X"then
G.clear(Q,op.g,changed)
G.feed(op.g,op.a,op.w)
end
Q.seq=op.q
local a5=false
if op.g==bJ then
if op.k=="C"then
local keep={}
for _,p in ipairs(J.preds)do
if p.k>(op.a or 0)then keep[#keep+1]=p else a5=true end
end
J.preds=keep
elseif op.k=="X"then
J.preds={}
end
end
G.refresh_view()
if op.k=="C"and not a5 then G.flash(Q,op.g,changed,op.g==bJ)end
return#changed
end
function G.drain()
local Q=G.quilt()
if Q==nil then return 0 end
local done=0
for q in pairs(J.pending)do
if q<=Q.seq then J.pending[q]=nil end
end
while J.pending[Q.seq+1]~=nil do
local op=J.pending[Q.seq+1]
J.pending[Q.seq+1]=nil
G.apply_op(op)
done=done+1
end
return done
end
local function a6(op)
local data={ofp=K.PK_OP,q=op.q,k=op.k,g=op.g,a=op.a,c=op.c,w=op.w}
if op.t~=nil and op.t~=""then
for p,part in ipairs(G.split(op.t,K.PART))do data["t"..p]=part end
end
return OF.packet_stamp(data)
end
G.op_packet=a6
local function aA(data,aQ)
if not OF.util.is_host()then
if G.authority()then OF.gamemodes.room_send_all(data,aQ)end
return
end
for i=1,(MAX_PLAYERS or 16)-1 do
local f3=gNetworkPlayers[i]
if f3~=nil and f3.connected then OF.util.send_to_player(i,data,aQ)end
end
end
function G.host_op(op)
local Q=G.quilt()
if Q==nil or not G.authority()then return nil end
G.drain()
host.seq=math.max(host.seq,Q.seq)+1
op.q=host.seq
J.pending[op.q]=op
G.drain()
aA(a6(op))
return op.q
end
function G.hear_op(data)
if not G.from_room(data)then return false end
local text={}
for p=1,K.PARTS do
local part=data["t"..p]
if type(part)=="string"then text[#text+1]=part end
end
if data.q<1 or data.g<0 or data.g>32 then return false end
J.pending[data.q]={q=data.q,k=data.k,g=data.g,a=data.a,c=data.c,w=data.w,
t=table.concat(text)}
G.drain()
return true
end
function G.host_send_quilt(ad)
local Q=G.quilt()
if Q==nil or not G.authority()then return 0 end
G.drain()
local parts=G.split(G.encode_quilt(Q),K.PART)
local a0=math.max(1,math.ceil(#parts/K.PARTS))
for p=1,a0 do
local data={ofp=K.PK_SNAP,q=Q.seq,i=p,n=a0}
for x=1,K.PARTS do
local part=parts[(p-1)*K.PARTS+x]
if part~=nil then data["d"..x]=part end
end
if ad~=nil and OF.util.is_host()then OF.util.send_to_player(ad,OF.packet_stamp(data))
elseif ad~=nil then OF.gamemodes.room_send(ad,OF.packet_stamp(data))end
end
return a0
end
function G.hear_quilt(data)
if not G.from_room(data)then return false end
local Q=G.quilt()
if Q==nil or data.n<1 or data.n>64 or data.i<1 or data.i>data.n then return false end
local S=J.snap
if S==nil or S.q~=data.q or S.n~=data.n then
S={q=data.q,n=data.n,parts={},got=0}
J.snap=S
end
if S.parts[data.i]==nil then
local text={}
for x=1,K.PARTS do
if type(data["d"..x])=="string"then text[#text+1]=data["d"..x]end
end
S.parts[data.i]=table.concat(text)
S.got=S.got+1
end
if S.got<S.n then return true end
J.snap=nil
if data.q<Q.seq then return false end
if G.decode_quilt(Q,table.concat(S.parts))then
Q.seq=data.q
G.refresh_view()
G.drain()
end
return true
end
function G.ask_quilt()
if G.authority()or G.now()-J.askedAt<K.ASK_GAP then return false end
J.askedAt=G.now()
return OF.util.send_to_host(OF.packet_stamp({ofp=K.PK_ASK,g=OF.flat.my_global()}))
end
function G.hear_ask(data)
if not OF.util.is_host()then return false end
local aR,bp=OF.util.asked_by(data)
if aR==nil or bp~=data.g then return false end
if not G.authority()then return OF.gamemodes.hand_to_room(K.PK_ASK,{g=bp})end
return G.answer_ask(aR,bp)
end
function G.answer_ask(aS,bq)
if aS==nil then return false end
local now=G.now()
if host.asks[bq]~=nil and now-host.asks[bq]<1 then return false end
host.asks[bq]=now
return G.host_send_quilt(aS)>0
end
function G.check_book()
if G.authority()then return end
local Q=J.Q
local dq=gGlobalSyncTable[K.BOOK_KEY]
if Q==nil or type(dq)~="string"then return end
local r,seq,h=string.match(dq,"^(%-?%d+) (%d+) (%d+)$")
if tonumber(r)~=G.round()then return end
seq,h=tonumber(seq),tonumber(h)
if Q.seq==0 and seq>0 and next(J.pending)==nil then
G.ask_quilt()
return
end
if Q.seq<seq then
J.behindSince=J.behindSince or G.now()
if G.now()-J.behindSince>=K.GAP_WAIT then G.ask_quilt()end
return
end
J.behindSince=nil
if Q.seq==seq and G.hash(Q)~=h then G.ask_quilt()end
end
function G.host_book()
local Q=J.Q
if Q==nil or host.frame-host.bookAt<K.BOOK_EVERY then return end
host.bookAt=host.frame
local text=string.format("%.0f %.0f %.0f",G.round(),Q.seq,G.hash(Q))
if text~=host.bookSaid then
host.bookSaid=text
OF.util.publish(K.BOOK_KEY,text)
end
end
function G.ask_claim(owner,cells)
local Q=J.Q
if Q==nil or#cells==0 then return false end
me.claimNo=me.claimNo+1
local text=G.encode_path(Q.n,cells)
local changed={}
G.claim(G.copy(nil,G.view()),owner,cells,changed)
table.insert(J.preds,{k=me.claimNo,owner=owner,cells=cells})
G.refresh_view()
G.flash(Q,owner,changed,true)
OF.gamemodes.cue("good")
if G.authority()then
return G.host_claim(OF.flat.my_global(),me.life,me.claimNo,text)
end
local data={ofp=K.PK_CLAIM,g=OF.flat.my_global(),l=me.life,k=me.claimNo}
for p,part in ipairs(G.split(text,K.PART))do data["t"..p]=part end
return OF.util.send_to_host(OF.packet_stamp(data))
end
function G.host_claim(e3,e4,k,text)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if host.lives[e3]~=e4 or host.dead[e3]then return false end
local Q=G.quilt()
if Q==nil or G.decode_path(Q.n,text)==nil then return false end
return G.host_op({k="C",g=e3+1,a=k,t=text})~=nil
end
function G.hear_claim(data)
if not OF.util.is_host()then return false end
local aT,br=OF.util.asked_by(data)
if aT==nil or br~=data.g then return false end
if OF.gamemodes.role(aT)~=K.ROLE then return false end
if not G.authority()then
local f={g=br,l=data.l,k=data.k}
for p=1,K.PARTS do f["t"..p]=data["t"..p]end
return OF.gamemodes.hand_to_room(K.PK_CLAIM,f)
end
local text={}
for p=1,K.PARTS do
if type(data["t"..p])=="string"then text[#text+1]=data["t"..p]end
end
return G.host_claim(br,data.l,data.k,table.concat(text))
end
if OF.packet_kind~=nil then
local tf={q="int",k="str",g="int",a="int?",c="int?",w="int?"}
local f4={g="gi",l="int",k="int"}
local sf={q="int",i="int",n="int"}
for p=1,K.PARTS do
tf["t"..p],f4["t"..p],sf["d"..p]="str?","str?","str?"
end
OF.packet_kind(K.PK_OP,{round=true,fields=tf},G.hear_op)
OF.packet_kind(K.PK_CLAIM,{round=true,fields=f4},G.hear_claim)
OF.packet_kind(K.PK_SNAP,{round=true,fields=sf},G.hear_quilt)
OF.packet_kind(K.PK_ASK,{round=true,fields={g="gi"}},G.hear_ask)
OF.packet_kind(K.PK_BOTS,{round=true,fields={b1="str?",b2="str?"}},function(data)
return G.hear_bots(data)
end)
end
function G.my_owner()
return OF.flat.my_global()+1
end
function G.read_row(ao)
local row=gPlayerSyncTable[ao]
local text=row~=nil and row[K.ROW]or nil
local kept=J.rowsSeen[ao]
if kept==nil or kept.text~=text then
local r,dr,f5,f6=nil,nil,nil,nil
if type(text)=="string"then r,dr,f5,f6=string.match(text,"^(%-?%d+) (%d+) (%d+) (%d+)$")end
kept={text=text,round=tonumber(r),life=tonumber(dr),ci=tonumber(f5),cj=tonumber(f6)}
J.rowsSeen[ao]=kept
end
if kept.round~=G.round()then return nil end
return kept
end
function G.read_hit(b_)
local row=gPlayerSyncTable[b_]
local text=row~=nil and row[K.HIT]or nil
if type(text)~="string"then return nil end
local r,e5,dt,eb,at=string.match(text,"^(%-?%d+) (%d+) (%-?%d+) (%d+) (%d+)$")
if tonumber(r)~=G.round()then return nil end
return{life=tonumber(e5),killer=tonumber(dt),cause=tonumber(eb),at=tonumber(at)/10,
text=text}
end
function G.row_alive(aU)
local row=G.read_row(aU)
if row==nil or row.life==nil then return false end
local eM=G.read_hit(aU)
return eM==nil or eM.life<row.life
end
function G.publish_score(force)
local Q=J.Q
if Q==nil then return end
if not force and me.frame-me.rowAt<K.ROW_EVERY then return end
me.rowAt=me.frame
local score=G.share(Q,G.my_owner())
if score~=me.scoreSaid then
me.scoreSaid=score
OF.util.publish_row(0,"ofScore",score)
end
end
local bs={}
local function bt(n)
local h=bs[n]
if h==nil then
h={}
bs[n]=h
end
return h
end
function G.gather(bK)
local aa=J.heads
for k=#aa,1,-1 do aa[k]=nil end
local a=G.arena()
local V=G.view()
if a==nil or V==nil then return aa end
for _,entry in ipairs(OF.util.connected_players())do
local i,gZ=entry.localIndex,entry.np
local m=gMarioStates[i]
local here=bK and G.seat_here(i)or(not bK and OF.flat.stands_here(a,i))
if OF.gamemodes.role(i)==K.ROLE and here and m~=nil and m.pos~=nil then
local owner=gZ.globalIndex+1
local aV,aI
if i==0 then
aV,aI=me.state=="alive",me.state=="placing"
else
aV=G.row_alive(i)
aI=aV and(V.count[owner]or 0)<=0
if aI then aV=false end
end
local W
if i==0 then W=me.needle else
W=J.needles[owner]
if W==nil then
W=G.new_needle()
J.needles[owner]=W
end
end
local h=bt(#aa+1)
h.owner,h.x,h.z,h.yaw=owner,m.pos.x,m.pos.z,m.faceAngle.y or 0
h.alive,h.placing,h.mine,h.localIndex,h.needle,h.bot,h.b=aV,aI,i==0,i,W,false,nil
aa[#aa+1]=h
end
end
local e6=G.authority()and host.bots or J.bots
for owner,b in pairs(e6)do
if b.alive or b.placing then
local W=b.needle
if W==nil then
W=J.needles[owner]
if W==nil then
W=G.new_needle()
J.needles[owner]=W
end
end
local h=bt(#aa+1)
h.owner,h.x,h.z,h.yaw=owner,b.x,b.z,b.yaw or 0
h.alive,h.placing,h.mine,h.localIndex,h.needle,h.bot,h.b=b.alive,b.placing,false,nil,W,true,b
aa[#aa+1]=h
end
end
return aa
end
function G.lay_lines(ec,V)
for _,h in ipairs(ec)do
local own=h.mine or(h.bot and G.authority())
if not own then
if h.alive then G.needle_move(h.needle,V,h.owner,h.x,h.z)else G.needle_reset(h.needle)end
end
end
end
function G.judge(V,owner,x,z,W,ed,cP)
if(V.count[owner]or 0)<=0 then return K.CAUSE.land,J.taker[owner]end
local du=K.BUMP*V.cell
for _,h in ipairs(ed)do
if h.alive and h.owner~=owner then
if#W.cells>1 then
local e7,e8=G.square_at(V,h.x,h.z)
local at=W.set[e8*V.n+e7]
if at~=nil and at<#W.cells then return K.CAUSE.cut,h.owner end
local p=cP~=nil and cP[h.owner]or nil
if p~=nil and p.x~=nil then
e7,e8=G.square_at(V,(p.x+h.x)/2,(p.z+h.z)/2)
at=W.set[e8*V.n+e7]
if at~=nil and at<#W.cells then return K.CAUSE.cut,h.owner end
end
end
if not W.home and(h.x-x)^2+(h.z-z)^2<du*du then return K.CAUSE.bump,h.owner end
end
end
return nil
end
K.CAUSE_TEXT={
[1]="Somebody crossed your line",[2]="You crossed your own line",[3]="Head to head outside your patch",
[4]="Your whole patch was taken",[6]="Your line ran too long",
}
function G.undone(ap,aW)
if me.state~="alive"then return false end
me.state,me.deadAt="dead",G.now()
G.needle_reset(me.needle)
J.preds={}
G.refresh_view()
OF.util.publish_row(0,K.HIT,string.format("%.0f %.0f %.0f %.0f %.0f",G.round(),me.life,
aW or-1,ap,math.floor(G.now()*10)))
if OF.util.asks(OF.hud,"banner")then
local why
if(ap==K.CAUSE.cut or ap==K.CAUSE.bump or ap==K.CAUSE.land)and aW~=nil and aW>0 then
why=OF.lang.fill(ap==K.CAUSE.cut and"@ crossed your line"or
(ap==K.CAUSE.bump and"Head to head with @"or"@ took your last square"),
OF.flat.plain_name(G.name_of(aW)))
else
why=OF.lang.t(K.CAUSE_TEXT[ap]or K.CAUSE_TEXT[1])
end
OF.hud.banner("out",OF.lang.t("UNPICKED"),why)
end
OF.gamemodes.cue("bad")
return true
end
function G.ask_patch(f7,f8)
me.life=me.life+1
me.state,me.placeAt="placing",G.now()
me.spot={ci=f7,cj=f8}
G.needle_reset(me.needle)
OF.util.publish_row(0,K.ROW,string.format("%.0f %.0f %.0f %.0f",G.round(),me.life,f7,f8))
return true
end
function G.my_square(c6)
local Q=J.Q
if Q==nil then return nil end
if c6 then
local b0=G.start_spot(OF.flat.my_global())
if b0~=nil then
local f9,ga=G.square_at(Q,b0.x,b0.z)
if G.patch_free(Q,f9,ga,G.my_owner())then return{ci=f9,cj=ga,yaw=b0.yaw}end
end
end
local dv=G.fair_square(Q,J.heads,OF.flat.my_global(),me.life)
if dv~=nil then
local x,z=G.middle(Q,dv.cj*Q.n+dv.ci)
local a=G.arena()
dv.yaw=a~=nil and al(a.x-x,a.z-z)or 0
end
return dv
end
local cQ={}
function G.ride_frame(m)
local Q=J.Q
local V=G.view()
if Q==nil or V==nil then return end
local owner=G.my_owner()
local now=G.now()
if me.state=="placing"then
local gb=me.spot.cj*Q.n+me.spot.ci
if V.own[gb]==owner then
me.state="alive"
G.needle_reset(me.needle)
G.needle_move(me.needle,V,owner,m.pos.x,m.pos.z)
elseif now-me.placeAt>K.PLACE_WAIT then
G.ask_patch(me.spot.ci,me.spot.cj)
end
return
end
if me.state=="dead"then
if now-me.deadAt>=K.RESPAWN_SECONDS then
local sq=G.my_square(false)
if sq~=nil then
local x,z=G.middle(Q,sq.cj*Q.n+sq.ci)
local a=G.arena()
OF.net.snap_to(x,(a~=nil and a.y or m.pos.y)+10,z,sq.yaw or 0)
me.heading,me.camX,me.camZ,me.span=sq.yaw or 0,x,z,nil
G.ask_patch(sq.ci,sq.cj)
end
end
return
end
if me.state~="alive"then return end
local b1,line=G.needle_move(me.needle,V,owner,m.pos.x,m.pos.z)
if b1=="claim"then
G.ask_claim(owner,line)
elseif b1=="self"then
G.undone(K.CAUSE.self,owner)
return
elseif b1=="long"then
G.undone(K.CAUSE.long,nil)
return
end
local cR,dw=G.judge(G.view(),owner,m.pos.x,m.pos.z,me.needle,J.heads,cQ)
if cR~=nil then G.undone(cR,dw)end
end
function G.keep_prevs(ee,into)
into=into or cQ
for _,p in pairs(into)do p.x=nil end
for _,h in ipairs(ee)do
local p=into[h.owner]
if p==nil then
p={}
into[h.owner]=p
end
p.x,p.z=h.x,h.z
end
end
function G.host_rows()
local Q=G.quilt()
if Q==nil then return end
local present={}
for _,entry in ipairs(OF.util.connected_players())do
local i,gi=entry.localIndex,entry.np.globalIndex
if OF.gamemodes.role(i)==K.ROLE and G.seat_here(i)then
present[gi+1]=true
local bL=G.read_hit(i)
if bL~=nil and bL.text~=host.hits[gi]then
host.hits[gi]=bL.text
if bL.life==host.lives[gi]and not host.dead[gi]then
host.dead[gi]=true
local aB=bL.killer
if aB~=nil and(aB<1 or aB>32)then aB=nil end
G.host_op({k="X",g=gi+1,a=aB or 0,w=bL.cause})
end
end
local row=G.read_row(i)
if row~=nil and row.life~=nil and row.life>(host.lives[gi]or 0)then
if(host.lives[gi]or 0)>0 and not host.dead[gi]then
G.host_op({k="X",g=gi+1,a=0,w=K.CAUSE.left})
end
host.lives[gi],host.dead[gi]=row.life,false
local g_=math.max(0,math.min(Q.n-1,row.ci))
local g0=math.max(0,math.min(Q.n-1,row.cj))
G.host_op({k="S",g=gi+1,a=row.life,c=g0*Q.n+g_})
end
end
end
for g=1,K.BOT_BASE do
if not present[g]and((Q.count[g]or 0)>0 or host.lives[g-1]~=nil)then
if(Q.count[g]or 0)>0 then G.host_op({k="X",g=g,a=0,w=K.CAUSE.left})end
host.lives[g-1],host.dead[g-1],host.hits[g-1]=nil,nil,nil
end
end
end
function G.new_bot(owner,Q,g1,gc)
local bu=owner-K.BOT_BASE
local u=OF.flat.unit(bu,7,41)
local b={owner=owner,slot=bu,hue=gc,alive=false,placing=true,life=0,
needle=G.new_needle(),yaw=0,want=0,x=0,z=0,px=0,pz=0,
skill=0.6+0.3*u,nerve=0.65+0.25*OF.flat.unit(bu,9,43),
reach=4+math.floor(4*OF.flat.unit(bu,11,47)),
plan=nil,goal=nil,mode="plan",thinkAt=bu,deadAt=nil,rest=0}
host.bots[owner]=b
G.bot_place(b,Q,g1)
return b
end
function G.bot_place(b,Q,dA)
b.life=b.life+1
local x,z=G.middle(Q,dA.cj*Q.n+dA.ci)
b.x,b.z,b.px,b.pz=x,z,x,z
local a=G.arena()
b.yaw=dA.yaw or(a~=nil and al(a.x-x,a.z-z)or 0)
b.want=b.yaw
b.alive,b.placing,b.plan,b.goal,b.mode=false,true,nil,nil,"plan"
G.needle_reset(b.needle)
G.host_op({k="S",g=b.owner,a=b.life,c=dA.cj*Q.n+dA.ci})
b.alive,b.placing=(Q.count[b.owner]or 0)>0,false
if b.alive then G.needle_move(b.needle,Q,b.owner,b.x,b.z)end
end
function G.bot_undone(b,ef,dB)
if not b.alive then return end
b.alive,b.deadAt=false,G.now()
G.needle_reset(b.needle)
G.host_op({k="X",g=b.owner,a=dB or 0,w=ef})
end
function G.free_hue()
local used={}
for _,entry in ipairs(OF.util.connected_players())do used[entry.np.globalIndex+1]=true end
for _,b in pairs(host.bots)do used[b.hue]=true end
for h=16,1,-1 do if not used[h]then return h end end
return 1
end
function G.host_bot_count(Q,starting)
local bw=#G.seats()
local want=G.bots_wanted(bw)
local have=0
for _ in pairs(host.bots)do have=have+1 end
while have>want do
local aq,cm=nil,math.huge
for _,b in pairs(host.bots)do
local c=b.alive and(Q.count[b.owner]or 0)or-1
if c<cm then aq,cm=b,c end
end
if aq==nil then break end
if aq.alive then G.bot_undone(aq,K.CAUSE.room,nil)end
if(Q.count[aq.owner]or 0)>0 then G.host_op({k="X",g=aq.owner,a=0,w=K.CAUSE.room})end
host.bots[aq.owner]=nil
have=have-1
end
for dC=1,K.BOT_MOST do
if have>=want then break end
local owner=K.BOT_BASE+dC
if host.bots[owner]==nil then
local dD
if starting then
local b2=G.ring_spot(bw+dC,bw+want)
if b2~=nil then
local g2,g3=G.square_at(Q,b2.x,b2.z)
dD={ci=g2,cj=g3,yaw=b2.yaw}
end
end
dD=dD or G.fair_square(Q,J.heads,owner,host.frame)
if dD~=nil then
G.new_bot(owner,Q,dD,G.free_hue())
have=have+1
end
end
end
end
local function ct(Q,owner,i0,j0,i1,j1)
local n,own=Q.n,Q.own
if i0>i1 then i0,i1=i1,i0 end
if j0>j1 then j0,j1=j1,j0 end
local bx=0
for j=math.max(0,j0),math.min(n-1,j1)do
for i=math.max(0,i0),math.min(n-1,i1)do
local g=own[j*n+i]
if g==0 then bx=bx+1 elseif g~=owner then bx=bx+1.4 end
end
end
return bx
end
local function a8(Q,eg,owner,eh,ek,el,eo)
if eh>el then eh,el=el,eh end
if ek>eo then ek,eo=eo,ek end
local near=math.huge
for _,h in ipairs(eg)do
if h.alive and h.owner~=owner then
local gd,ge=G.square_at(Q,h.x,h.z)
local dx=math.max(0,eh-gd,gd-el)
local dz=math.max(0,ek-ge,ge-eo)
local d=math.sqrt(dx*dx+dz*dz)
if d<near then near=d end
end
end
return near
end
K.DIRS={{1,0},{-1,0},{0,1},{0,-1}}
function G.bot_plan(b,Q,ep)
local n,own=Q.n,Q.own
local g4,g5=G.square_at(Q,b.x,b.z)
local best,aC=nil,-math.huge
for _,d in ipairs(K.DIRS)do
local ei,ej=g4,g5
local k=0
while k<24 and ei>=0 and ei<n and ej>=0 and ej<n and own[ej*n+ei]==b.owner do
ei,ej,k=ei+d[1],ej+d[2],k+1
end
if ei>=1 and ei<n-1 and ej>=1 and ej<n-1 and k<24 then
for _,out in ipairs({b.reach-1,b.reach+1,b.reach+4})do
for cu=-1,1,2 do
for _,bf in ipairs({3,b.reach,b.reach+3})do
local eq,er=ei+d[1]*out,ej+d[2]*out
local c7,c8=eq+(-d[2])*cu*bf,er+d[1]*cu*bf
if eq>=1 and eq<n-1 and er>=1 and er<n-1
and c7>=1 and c7<n-1 and c8>=1 and c8<n-1 then
local hi,hj,back=c7,c8,0
while back<out+14 and hi>=0 and hi<n and hj>=0 and hj<n
and own[hj*n+hi]~=b.owner do
hi,hj,back=hi-d[1],hj-d[2],back+1
end
if hi>=0 and hi<n and hj>=0 and hj<n and own[hj*n+hi]==b.owner then
local dE=k+out+bf+back
local e9=ct(Q,b.owner,ei,ej,c7,c8)
local dF=a8(Q,ep,b.owner,ei,ej,c7,c8)
local score=e9/dE
if dF*b.nerve<dE then score=score-100 end
score=score*(0.85+0.3*OF.flat.unit(b.slot,host.frame,out*7+bf+cu))
if score>aC then
aC=score
best={{eq,er},{c7,c8},{hi,hj}}
end
end
end
end
end
end
end
end
if aC<-50 then return nil end
return best
end
function G.bot_prey(b,Q,es)
local g6,g7=G.square_at(Q,b.x,b.z)
local best,cS=nil,10
for _,h in ipairs(es)do
if h.alive and h.owner~=b.owner and h.needle~=nil and#h.needle.cells>2 then
local g8,g9=G.square_at(Q,h.x,h.z)
local _,b3=G.nearest_own(Q,h.owner,g8,g9,14)
b3=b3 or 14
local cells=h.needle.cells
for k=1,#cells-2,2 do
local c=cells[k]
local et=c//Q.n
local d=math.sqrt((c-et*Q.n-g6)^2+(et-g7)^2)
if d<cS and d<b3*(0.6+0.4*b.skill)then best,cS={c-et*Q.n,et},d end
end
end
end
return best
end
function G.bot_think(b,Q,bg)
local W=b.needle
local gf,gg=G.square_at(Q,b.x,b.z)
if not W.home then
local cv,eu=G.nearest_own(Q,b.owner,gf,gg,30)
local bz=math.huge
for _,h in ipairs(bg)do
if h.alive and h.owner~=b.owner then
local ha,hb=G.square_at(Q,h.x,h.z)
for k=1,#W.cells,2 do
local c=W.cells[k]
local gh=c//Q.n
local d=math.sqrt((c-gh*Q.n-ha)^2+(gh-hb)^2)
if d<bz then bz=d end
end
end
end
if b.mode=="hunt"then
local dG=G.bot_prey(b,Q,bg)
if dG==nil then b.mode="home"else b.goal=dG end
elseif b.mode=="plan"and(b.plan==nil or#b.plan==0)then
b.mode="home"
end
if cv~=nil and(bz*b.nerve<(eu or 0)+2 or b.mode=="home")then
b.mode="home"
local eN=cv//Q.n
b.goal={cv-eN*Q.n,eN}
end
else
b.mode="plan"
if OF.flat.unit(b.slot,host.frame,3)<b.skill*0.5 then
local dH=G.bot_prey(b,Q,bg)
if dH~=nil then
b.mode,b.goal,b.plan="hunt",dH,nil
end
end
if b.mode=="plan"and(b.plan==nil or#b.plan==0)then
b.plan=G.bot_plan(b,Q,bg)
if b.plan==nil then
b.goal={math.max(1,math.min(Q.n-2,gf+math.floor((OF.flat.unit(b.slot,host.frame,5)-0.5)*8))),
math.max(1,math.min(Q.n-2,gg+math.floor((OF.flat.unit(b.slot,host.frame,6)-0.5)*8)))}
end
end
end
if b.mode~="home"and b.plan~=nil and#b.plan>0 then
local w=b.plan[1]
local wx,wz=G.middle(Q,w[2]*Q.n+w[1])
if(wx-b.x)^2+(wz-b.z)^2<(Q.cell*1.3)^2 then table.remove(b.plan,1)end
if#b.plan>0 then b.goal=b.plan[1]end
end
if b.goal==nil then return end
local hc,hd=G.middle(Q,b.goal[2]*Q.n+b.goal[1])
local want=al(hc-b.x,hd-b.z)
local ev=(OF.flat.unit(b.slot,host.frame,8)-0.5)*(b.mode=="hunt"and 0x900 or 0x500)*(1.2-b.skill)
want=math.floor(want+ev)&0xFFFF
for _,turn in ipairs({0,0x2000,-0x2000,0x4000,-0x4000,0x6000,-0x6000})do
local y=(want+turn)&0xFFFF
local clear=true
for d=1,2 do
local x,z=b.x+bO(y)*Q.cell*d,b.z+bP(y)*Q.cell*d
local gj,gk=(x-Q.x0)/Q.cell,(z-Q.z0)/Q.cell
if gj<0.5 or gk<0.5 or gj>Q.n-0.5 or gk>Q.n-0.5 then clear=false break end
if G.on_line(W,Q,x,z)then clear=false break end
end
if clear then
b.want=y
return
end
end
b.want=want
end
function G.host_bots(Q,b4,cn)
for _,b in pairs(host.bots)do
b.px,b.pz=b.x,b.z
if not b.alive then
if cn and b.deadAt~=nil and G.now()-b.deadAt>=K.RESPAWN_SECONDS then
local gl=G.fair_square(Q,b4,b.owner,b.life)
if gl~=nil then G.bot_place(b,Q,gl)end
end
elseif cn then
if(host.frame+b.slot)%K.THINK==0 then G.bot_think(b,Q,b4)end
b.yaw=G.turn_toward(b.yaw,b.want or b.yaw,K.TURN)
local half=Q.n*Q.cell/2-10
local gm,gn=Q.x0+Q.n*Q.cell/2,Q.z0+Q.n*Q.cell/2
b.x=math.max(gm-half,math.min(gm+half,b.x+bO(b.yaw)*K.SPEED))
b.z=math.max(gn-half,math.min(gn+half,b.z+bP(b.yaw)*K.SPEED))
local b5,line=G.needle_move(b.needle,Q,b.owner,b.x,b.z)
if b5=="claim"then
G.host_op({k="C",g=b.owner,a=0,t=G.encode_path(Q.n,line)})
b.plan,b.mode=nil,"plan"
elseif b5=="self"then
G.bot_undone(b,K.CAUSE.self,b.owner)
elseif b5=="long"then
G.bot_undone(b,K.CAUSE.long,nil)
end
if b.alive then
local cT,dI=G.judge(Q,b.owner,b.x,b.z,b.needle,b4,host.prevs)
if cT~=nil then G.bot_undone(b,cT,dI)end
end
end
end
end
function G.host_send_bots()
if host.frame-host.botAt<K.BOT_SEND then return end
host.botAt=host.frame
local parts={{},{}}
for owner,b in pairs(host.bots)do
local p=parts[b.slot<=8 and 1 or 2]
p[#p+1]=string.format("%.0f,%.0f,%.0f,%.0f,%.0f,%.0f;",b.slot,b.x,b.z,b.yaw,b.alive and 1 or 0,b.hue)
end
local none=#parts[1]==0 and#parts[2]==0
if none and host.botsQuiet>=5 then return end
host.botsQuiet=none and host.botsQuiet+1 or 0
local data={ofp=K.PK_BOTS}
if#parts[1]>0 then data.b1=table.concat(parts[1])end
if#parts[2]>0 then data.b2=table.concat(parts[2])end
aA(OF.packet_stamp(data),true)
end
function G.hear_bots(data)
if not G.from_room(data)then return false end
local dJ={}
for _,key in ipairs({"b1","b2"})do
if type(data[key])=="string"then
for a1,x,z,yaw,ew,gp in string.gmatch(data[key],"(%d+),(%-?%d+),(%-?%d+),(%d+),([01]),(%d+);")do
a1=tonumber(a1)
if a1>=1 and a1<=K.BOT_MOST then
local owner=K.BOT_BASE+a1
local b=J.bots[owner]
if b==nil then
b={owner=owner,slot=a1}
J.bots[owner]=b
end
b.fromX,b.fromZ=b.x or tonumber(x),b.z or tonumber(z)
b.toX,b.toZ,b.yaw=tonumber(x),tonumber(z),tonumber(yaw)
b.heardAt=me.frame
b.alive,b.hue=ew=="1",math.max(1,math.min(16,tonumber(gp)))
b.placing=false
dJ[owner]=true
end
end
end
end
for owner in pairs(J.bots)do if not dJ[owner]then J.bots[owner]=nil end end
return true
end
function G.glide_bots()
for _,b in pairs(J.bots)do
if b.toX~=nil then
local t=math.min(1.5,(me.frame-(b.heardAt or me.frame))/K.BOT_SEND)
b.x=b.fromX+(b.toX-b.fromX)*t
b.z=b.fromZ+(b.toZ-b.fromZ)*t
end
end
end
function G.ride_step(m)
local dK=OF.gamemodes.state()==OF.gamemodes.ACTIVE
if me.state~="alive"or not dK or not OF.util.can_play(0)then
m.vel.x,m.vel.z,m.forwardVel=0,0,0
return
end
if me.want~=nil then me.heading=G.turn_toward(me.heading,me.want,K.TURN)end
m.faceAngle.y=me.heading
local vx,vz=bO(me.heading)*K.SPEED,bP(me.heading)*K.SPEED
local a=G.arena()
if a~=nil then
local keep=a.reach-K.CELL*0.2
if(m.pos.x+vx>a.x+keep and vx>0)or(m.pos.x+vx<a.x-keep and vx<0)then vx=0 end
if(m.pos.z+vz>a.z+keep and vz>0)or(m.pos.z+vz<a.z-keep and vz<0)then vz=0 end
end
m.vel.x,m.vel.z=vx,vz
m.forwardVel=K.SPEED
end
local function bA(m)
if m==nil then return false end
if m.playerIndex==0 then G.ride_step(m)end
OF.util.optional("set_character_animation",nil,m,rawget(_G,"CHAR_ANIM_IDLE_HEAD_CENTER")or 0)
m.vel.y=0
perform_ground_step(m)
return false
end
G.act_ride=bA
if K.ACT~=nil then at_load("hook_mario_action",K.ACT,{every_frame=bA})end
function G.mount(m)
if m==nil or K.ACT==nil or G.riding(m)then return false end
set_mario_action(m,K.ACT,0)
return true
end
function G.standings()
local Q=G.view()
local rows={}
if Q==nil then return rows end
local cw={}
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do
local owner=entry.np.globalIndex+1
cw[owner]=true
rows[#rows+1]={owner=owner,name=entry.np.name,share=G.share(Q,owner),
localIndex=entry.localIndex,mine=entry.localIndex==0}
end
local fa=G.authority()and host.bots or J.bots
for owner in pairs(fa)do
if not cw[owner]then
cw[owner]=true
rows[#rows+1]={owner=owner,name=G.name_of(owner),share=G.share(Q,owner),mine=false}
end
end
table.sort(rows,function(x,y)
if x.share~=y.share then return x.share>y.share end
return x.owner<y.owner
end)
return rows
end
function G.pct(share)
return string.format("%.1f%%",(share or 0)/10)
end
local mode={
key="patchwork",
ownBody=function(he)return OF.gamemodes.role(he)==K.ROLE end,
hearsAll=true,
name="Patchwork",
blurb="ride out, loop back, sew the quilt on to your patch",
how="You own a patch of the quilt. Ride out of it and you draw a line.\n"
.."Ride back in: everything the loop closed is sewn on to your patch.\n"
.."Anybody crossing your line unpicks you - and so do you.\n"
.."Unpicked? Your patch comes undone; you start small again.\n"
.."The biggest share of the quilt wins.",
aims={[K.ROLE]="Sew the biggest patch; cut the others' lines."},
minPlayers=1,
maps={"empty"},
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
noNametags=true,
defaultLimit=180,
boardOwn=true,
music=SEQ_LEVEL_GRASS,
options={
{key="goal",name="Share to win",
help="the first patch this big wins at once",
choices={
{key="off",name="off",help="the biggest share at the clock wins"},
{key="p25",name="25%",help="a quick round"},
{key="p50",name="50%",help="half the quilt"},
{key="p75",name="75%",help="for a long clock"},
}},
{key="size",name="Quilt size",
help="the quilt's size - it grows with everybody on it",
choices={
{key="normal",name="normal",help="sized for everybody playing"},
{key="small",name="small",help="lines everywhere"},
{key="large",name="large",help="room to sew in peace"},
}},
{key="bots",name="Bots",
help="bots ride beside the players until the room is this full",
choices={
{key="off",name="off",help="players only"},
{key="f4",name="fill to 4",help="bots until four ride"},
{key="f8",name="fill to 8",help="bots until eight ride"},
{key="f12",name="fill to 12",help="bots until twelve ride"},
}},
},
}
G.mode=mode
function mode.setup(players)
OF.util.publish(K.ARENA_KEY,"")
OF.util.publish(K.BOOK_KEY,"")
for _,entry in ipairs(players)do OF.gamemodes.set_role(entry.localIndex,K.ROLE)end
G.dealt=#players
return true
end
function mode.pin()
G.publish_arena(true)
end
mode.leadPin={
hand=true,
keys={K.ARENA_KEY,K.BOOK_KEY},
relays={K.PK_OP,K.PK_SNAP,K.PK_BOTS},
handed=function(tag,f)
if type(f)~="table"then return end
if tag==K.PK_CLAIM then
local text={}
for p=1,K.PARTS do
if type(f["t"..p])=="string"then text[#text+1]=f["t"..p]end
end
G.host_claim(tonumber(f.g),tonumber(f.l),tonumber(f.k),table.concat(text))
elseif tag==K.PK_ASK then
local g=tonumber(f.g)
G.answer_ask(g~=nil and OF.util.local_from_global(g)or nil,g)
end
end,
save=function()
return{seq=host.seq,lives=host.lives,dead=host.dead,hits=host.hits}
end,
load=function(ae)
local Q=J.Q
host.seq=math.max(type(ae)=="table"and tonumber(ae.seq)or 0,Q~=nil and Q.seq or 0)
if type(ae)~="table"then return end
host.lives=type(ae.lives)=="table"and ae.lives or{}
host.dead=type(ae.dead)=="table"and ae.dead or{}
host.hits=type(ae.hits)=="table"and ae.hits or{}
end,
}
function G.authority()
if type(OF.gamemodes.room_hand)~="function"then return OF.util.is_host()end
return OF.gamemodes.room_hand(mode)==true
end
function G.from_room(data)
if OF.util.from_host_effect(data)then return true end
return type(OF.gamemodes.from_room)=="function"and OF.gamemodes.from_room(data)==true
and not G.authority()
end
function mode.on_start()
G.forget()
J.final=nil
OF.util.publish_row(0,"ofScore",0)
end
function mode.late_join(b6)
OF.gamemodes.set_role(b6,K.ROLE)
return K.ROLE
end
function mode.scenery()
me.frame=me.frame+1
if OF.util.is_host()then
local cx=OF.gamemodes.state()==OF.gamemodes.COUNTDOWN
local a=cx and G.arena()or nil
local fc=gNetworkPlayers[0]
if a~=nil and fc~=nil and(a.level~=fc.currLevelNum or a.area~=fc.currAreaIndex)then
OF.util.publish(K.ARENA_KEY,"")
end
G.publish_arena(true)
end
local Q=G.quilt()
if Q==nil then return end
G.drain()
G.check_book()
if not G.authority()then G.glide_bots()end
local ex=G.gather()
G.lay_lines(ex,G.view())
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then
J.ran=true
else
G.hold_on_spot()
if J.final==nil and OF.gamemodes.state()~=OF.gamemodes.COUNTDOWN and J.ran then
J.final=G.final_rows()
end
end
end
function G.hold_on_spot()
local m=gMarioStates[0]
if m==nil or OF.gamemodes.role(0)~=K.ROLE or not G.in_room(0)then return end
if not OF.util.can_play(0)or OF.gamemodes.state()~=OF.gamemodes.COUNTDOWN then return end
local ak=G.start_spot(OF.flat.my_global())
local Q=J.Q
if ak==nil or Q==nil then return end
if me.state=="wait"then
OF.net.snap_to(ak.x,ak.y+10,ak.z,ak.yaw)
me.camX,me.camZ,me.heading=ak.x,ak.z,ak.yaw
local hf,hg=G.square_at(Q,ak.x,ak.z)
G.ask_patch(hf,hg)
end
G.mount(m)
if me.spot~=nil then
local x,z=G.middle(Q,me.spot.cj*Q.n+me.spot.ci)
m.pos.x,m.pos.z=x,z
end
m.faceAngle.y=me.heading
m.vel.x,m.vel.z,m.forwardVel=0,0,0
if me.state=="placing"and(G.view().count[G.my_owner()]or 0)>0 then me.state="alive"end
end
function mode.update()
local m=gMarioStates[0]
if m==nil or OF.gamemodes.role(0)~=K.ROLE then return end
if not OF.util.can_play(0)or not G.in_room(0)or J.Q==nil then return end
if not G.riding(m)and(m.health or 0)>=0x100 then G.mount(m)end
if me.state=="wait"then
local cy=G.my_square(me.life==0)
if cy~=nil then
local x,z=G.middle(J.Q,cy.cj*J.Q.n+cy.ci)
local a=G.arena()
OF.net.snap_to(x,(a~=nil and a.y or m.pos.y)+10,z,cy.yaw or 0)
me.heading,me.camX,me.camZ=cy.yaw or 0,x,z
G.ask_patch(cy.ci,cy.cj)
end
return
end
G.ride_frame(m)
G.keep_prevs(J.heads)
G.publish_score(false)
end
function mode.before_mario_update(m)
if OF.gamemodes.role(0)~=K.ROLE or not G.riding(m)then return end
local c=m.controller
if c==nil then return end
local fd,sy=c.stickX or 0,c.stickY or 0
local px,hh=OF.flat.pointer_dir()
if fd*fd+sy*sy>20*20 then
me.want=al(fd,-sy)
elseif px~=nil then
me.want=al(px,hh)
else
me.want=nil
end
c.buttonPressed=c.buttonPressed&~(A_BUTTON|B_BUTTON|Z_TRIG)
end
function G.goal()
return K.GOALS[OF.gamemodes.option_now("goal")or"off"]or 0
end
function mode.host_update()
host.frame=host.frame+1
if OF.gamemodes.state()==OF.gamemodes.COUNTDOWN and OF.gamemodes.role(0)==K.ROLE then
local a=G.arena()
local fe=gNetworkPlayers[0]
if a~=nil and fe~=nil and(a.level~=fe.currLevelNum or a.area~=fe.currAreaIndex)then
OF.util.publish(K.ARENA_KEY,"")
end
end
G.publish_arena(true)
local Q=G.quilt()
if Q==nil then return end
G.drain()
local cU=OF.gamemodes.state()
local aX=cU==OF.gamemodes.ACTIVE
if not aX and cU~=OF.gamemodes.COUNTDOWN then return end
local cV=G.gather(true)
G.host_rows()
G.host_bot_count(Q,not aX)
G.host_bots(Q,cV,aX)
G.keep_prevs(cV,host.prevs)
G.host_send_bots()
G.host_book()
if not aX then return end
local dL=G.goal()
if dL>0 then
local top=G.standings()[1]
if top~=nil and top.share>=dL then
OF.gamemodes.room_finish("@ sewed @ of the quilt and won.",G.winner_name(top),top.name,G.pct(top.share))
end
end
end
function G.winner_name(row)
if row==nil or row.localIndex==nil then return nil end
return row.name
end
function mode.still_winnable()
local co=#OF.gamemodes.with_role(K.ROLE)
return co>=2 or(co>=1 and(G.fill_to()>0 or(G.dealt or 2)<=1))
end
function mode.on_timeout()
local rows=G.standings()
local top=rows[1]
if top==nil or top.share<=0 then
OF.gamemodes.finish("Nobody is left on the quilt.")
elseif rows[2]~=nil and rows[2].share==top.share then
OF.gamemodes.finish(OF.lang.fill("Time - a draw at @.",G.pct(top.share)))
else
OF.gamemodes.finish("@ won with @ of the quilt.",G.winner_name(top),top.name,G.pct(top.share))
end
end
function mode.terms()
local dM=G.goal()
if dM>0 then return OF.lang.fill("first to @ of the quilt, or the biggest share at the clock",G.pct(dM))end
return OF.lang.t("the biggest share of the quilt at the clock")
end
function mode.cleanup()
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
if J.final==nil and J.Q~=nil and J.ran then J.final=G.final_rows()end
OF.flat.release_pointer()
if m~=nil and G.riding(m)then set_mario_action(m,ACT_IDLE,0)end
OF.util.publish_row(0,K.ROW,"")
OF.util.publish_row(0,K.HIT,"")
if OF.util.is_host()then
OF.util.publish(K.ARENA_KEY,"")
OF.util.publish(K.BOOK_KEY,"")
end
G.forget()
return true
end
function mode.standing(b7)
if not OF.util.can_play(b7)then return"AWAY"end
return nil
end
function mode.controls_lines()
return{OF.lang.t("Stick or mouse - steer")}
end
function G.final_rows()
local rows={}
for _,r in ipairs(G.standings())do
rows[#rows+1]={localIndex=r.localIndex,name=r.name,score=r.share,value=r.share,
right=G.pct(r.share),owner=r.owner,kills=J.kills[r.owner]or 0}
end
return rows
end
function mode.board()
if J.final~=nil then return J.final end
return G.final_rows()
end
function mode.end_stat(key,aY)
local gq=gNetworkPlayers[aY]
if gq==nil then return nil end
local owner=gq.globalIndex+1
if key=="Quilt"then
for _,r in ipairs(mode.board())do
if r.owner==owner then return r.right end
end
return nil
end
if key=="Unpicked"then
for _,r in ipairs(mode.board())do
if r.owner==owner then return tostring(r.kills or 0)end
end
return nil
end
if key=="Place"and OF.util.asks(OF.gamemodes,"board_stat")then return OF.gamemodes.board_stat("Place",aY)end
return nil
end
local function cW(r,g,b,k)
return math.floor(r*k),math.floor(g*k),math.floor(b*k)
end
local function c9(r,g,b,k)
return math.floor(r+(255-r)*k),math.floor(g+(255-g)*k),math.floor(b+(255-b)*k)
end
local function a9(Q)
local b8=OF.flat
local hk,z0=b8.to_world(0,0)
local x1,z1=b8.to_world(b8.screen.w,b8.screen.h)
local hl=math.max(0,math.floor((hk-Q.x0)/Q.cell))
local hm=math.min(Q.n-1,math.floor((x1-Q.x0)/Q.cell))
local hn=math.max(0,math.floor((z0-Q.z0)/Q.cell)-1)
local ho=math.min(Q.n-1,math.floor((z1-Q.z0)/Q.cell))
return hl,hm,hn,ho
end
K.SUB=7
K.MERGE=0.04
K.SEAM=0.5
local function cz(own,n,i,j)
if i<0 or j<0 or i>=n or j>=n then return 0 end
return own[j*n+i]or 0
end
local bM={}
do
local eO,seam={{-1,0},{0,1},{1,0}},{{-1,0.5},{0,0.5}}
local dN={0.25,0.5,0.25}
for kx=0,1 do
for kz=0,1 do
local list={}
local ff,fg=kx==1 and eO or seam,kz==1 and eO or seam
for b=1,#fg do
for a=1,#ff do
local wc=ff[a][2]*fg[b][2]
local wk=(kx==1 and dN[a]or 0.5)*(kz==1 and dN[b]or 0.5)
local w=0.5*(wc+wk)
if w>0 then
list[#list+1]=ff[a][1]
list[#list+1]=fg[b][1]
list[#list+1]=w
end
end
end
bM[kx*2+kz]=list
end
end
end
local cX,cY={},{}
local function aw(own,n,p,q)
local gr,gs=p%2,q%2
local hp=gr==1 and(p-1)//2 or p//2
local hq=gs==1 and(q-1)//2 or q//2
local list=bM[gr*2+gs]
local m=0
for e=1,#list,3 do
local i,j=hp+list[e],hq+list[e+1]
local g=0
if i>=0 and j>=0 and i<n and j<n then g=own[j*n+i]or 0 end
local k=1
while k<=m and cX[k]~=g do k=k+1 end
if k>m then
m=k
cX[k],cY[k]=g,list[e+2]
else
cY[k]=cY[k]+list[e+2]
end
end
if m==1 then return cX[1]end
local fh={}
for k=1,m do fh[2*k-1],fh[2*k]=cX[k],cY[k]end
return fh
end
local function T(pt,g)
if type(pt)=="number"then return pt==g and 1 or 0 end
for k=1,#pt,2 do if pt[k]==g then return pt[k+1]end end
return 0
end
local function ag(A,B)
if type(A)=="number"or type(B)=="number"then return A==B end
if#A~=#B then return false end
for k=1,#A,2 do
if T(B,A[k])~=A[k+1]then return false end
end
return true
end
local function av(p)
if p%2==1 then return(p-1)//2-1,(p-1)//2+1 end
return p//2-1,p//2
end
local bB={}
local function aD(own,n,hr,fi,q,rows)
local aN={}
local half=fi/2
local jA=av(q)
local _,jB=av(q+1)
for i=-1,n do
local g
if i<0 or i>=n then
g=0
else
g=cz(own,n,i,jA)
for j=math.max(jA+1,0),math.min(jB,n-1)do
if(own[j*n+i]or 0)~=g then g=-1 break end
end
if g~=-1 and((jA<0 and g~=0)or(jB>=n and g~=0))then g=-1 end
end
bB[i]=g
end
rows[q],rows[q+1]=rows[q]or{},rows[q+1]or{}
local top,cZ=rows[q],rows[q+1]
for p=0,2*n-1 do
local xa=hr+p*half
local iA=av(p)
local _,iB=av(p+1)
local g=bB[iA]
if g~=-1 then
for i=iA+1,iB do if bB[i]~=g then g=-1 break end end
end
local b9=aN[#aN]
if g~=-1 then
if b9~=nil and b9[4]==nil and b9[3]==g then
b9[2]=xa+half
else
aN[#aN+1]={xa,xa+half,g}
end
else
for e=p,p+1 do
if top[e]==nil then top[e]=aw(own,n,e,q)end
if cZ[e]==nil then cZ[e]=aw(own,n,e,q+1)end
end
local TL,TR,BL,BR=top[p],top[p+1],cZ[p],cZ[p+1]
local dO=not((ag(TL,BL)and ag(TR,BR))or(ag(TL,TR)and ag(BL,BR)))
local L,A={},{}
for corner=1,4 do
local ey=(corner==1 and TL)or(corner==2 and TR)or(corner==3 and BL)or BR
local cp=type(ey)=="number"
for e=1,cp and 1 or#ey,2 do
local g=cp and ey or ey[e]
local dP=false
for m=1,#L do if L[m]==g then dP=true break end end
if not dP then
L[#L+1]=g
local m4=#L*4
A[m4-3],A[m4-2],A[m4-1],A[m4]=T(TL,g),T(TR,g),T(BL,g),T(BR,g)
end
end
end
aN[#aN+1]={xa,xa+half,L,A,dO}
end
end
return aN
end
local ca,aZ,cq={},{},{}
local function a_(dQ,v,out)
local k=0
local w0=1-v
for hs=1,#dQ do
local col=dQ[hs]
local ez,gt=col[1],col[2]
if col[4]==nil then
k=k+4
out[k-3],out[k-2],out[k-1],out[k]=ez,gt,col[3],false
else
local L,A,dR=col[3],col[4],col[5]
local m=#L
for q=1,m do
local q4=q*4
ca[q]=L[q]
aZ[q]=w0*A[q4-3]+v*A[q4-1]
cq[q]=w0*A[q4-2]+v*A[q4]
end
local aE=1
for q=2,m do
local gu,gv=aZ[q]-aZ[aE],(cq[q]-aZ[q])-(cq[aE]-aZ[aE])
if gu>1e-9 or(gu>-1e-9 and(gv>1e-9 or(gv>-1e-9 and ca[q]<ca[aE])))then aE=q end
end
local u=0
local dS=gt-ez
for _=1,m do
local bh,cb=1,nil
local sc=cq[aE]-aZ[aE]
for q=1,m do
if q~=aE then
local gw=cq[q]-aZ[q]
if gw>sc+1e-9 then
local at=(aZ[aE]-aZ[q])/(gw-sc)
if at>u+1e-9 and at<bh then bh,cb=at,q end
end
end
end
k=k+4
out[k-3],out[k-2],out[k-1],out[k]=ez+u*dS,ez+bh*dS,ca[aE],dR
if cb==nil then break end
u,aE=bh,cb
end
end
end
local w=0
for r=1,k,4 do
local ht,gx,g,cr=out[r],out[r+1],out[r+2],out[r+3]
if w>0 and out[w-1]==g and not cr and not out[w]then
out[w-2]=gx
else
w=w+4
out[w-3],out[w-2],out[w-1],out[w]=ht,gx,g,cr
end
end
for r=w+1,k do out[r]=nil end
return w
end
local function dT(pieces,count,g,hu,hv)
local ah=nil
for r=1,count,4 do
if pieces[r+2]==g then
if ah~=nil and pieces[r]<=ah+0.01 then
ah=math.max(ah,pieces[r+1])
elseif pieces[r]<=hu+0.01 then
ah=pieces[r+1]
end
if ah~=nil and ah>=hv-0.01 then return true end
elseif ah~=nil then
ah=nil
end
end
return false
end
function G.build_band(own,n,x0,z0,bC,b,into)
local bars=into or{}
local S=K.SUB
local bN=bC*K.MERGE
local h=bC/2/S
local open,aj={},0
local rows={}
local count=0
local bD,cc={},{}
local function c_(dU,pieces,hw)
if bars[dU+5]==nil then
local g=bars[dU+4]
bars[dU+5]=not dT(pieces,hw,g,bars[dU]+bN,bars[dU+2]-bN)
end
end
for da=0,1 do
local q=2*b+da
local fj=aD(own,n,x0,bC,q,rows)
local dV=z0+q*bC/2
for s=0,S-1 do
local pc=a_(fj,(s+0.5)/S,bD)
local hx,zb=dV+s*h,dV+(s+1)*h
local a2,aO={},0
local used={}
local k0=1
for r=1,pc,4 do
local dW,xb,g=bD[r],bD[r+1],bD[r+2]
if g~=0 then
while k0<=aj and bars[open[k0]]<dW-bN do k0=k0+1 end
local c0=nil
local k=k0
while k<=aj and bars[open[k]]<=dW+bN do
local fk=open[k]
if not used[k]and bars[fk+4]==g and bars[fk+2]-xb<=bN and xb-bars[fk+2]<=bN then
c0=k
break
end
k=k+1
end
if c0~=nil then
used[c0]=true
local db=open[c0]
if dW<bars[db]then bars[db]=dW end
if xb>bars[db+2]then bars[db+2]=xb end
bars[db+3]=zb
aO=aO+1
a2[aO]=db
else
count=count+6
local cA=count-5
bars[cA],bars[cA+1],bars[cA+2],bars[cA+3],bars[cA+4],bars[cA+5]=dW,hx,xb,zb,g,nil
aO=aO+1
a2[aO]=cA
end
end
end
for k=1,aj do if not used[k]then c_(open[k],bD,pc)end end
open,aj=a2,aO
bD,cc=cc,bD
end
end
if aj>0 and b+1>=n then
for k=1,aj do bars[open[k]+5]=true end
elseif aj>0 then
local hy=a_(aD(own,n,x0,bC,2*b+2,rows),0.5/S,cc)
for k=1,aj do c_(open[k],cc,hy)end
end
for r=count+1,#bars do bars[r]=nil end
return bars,count
end
K.BUILDS=6
local cd={}
function G.band(Q,b,force)
local bars=Q.bands[b]
if bars~=nil and not Q.bdirty[b]then return bars end
if not force and(G.buildsLeft or 1)<=0 then return bars end
G.buildsLeft=(G.buildsLeft or 1)-1
bars=G.build_band(Q.own,Q.n,Q.x0,Q.z0,Q.cell,b,bars)
Q.bands[b],Q.bdirty[b]=bars,false
G.bandsBuilt=(G.bandsBuilt or 0)+1
return bars
end
function G.draw_quilt(Q)
local dX=OF.flat
local _,_,hz,hA=a9(Q)
local eP=Q.cell*K.LIP
local seam=K.SEAM
local c1,c2={},{}
local drawn=0
G.buildsLeft=K.BUILDS
local square=cd
for pass=1,2 do
for b=math.max(0,hz),math.min(Q.n-1,hA)do
local bars=pass==1 and G.band(Q,b)or Q.bands[b]
if bars==nil then
bars=square
local runs=G.row_runs(Q,b)
local za=Q.z0+b*Q.cell
local k=0
for r=1,#runs,3 do
square[k+1],square[k+2]=Q.x0+runs[r]*Q.cell,za
square[k+3],square[k+4]=Q.x0+(runs[r+1]+1)*Q.cell,za+Q.cell
square[k+5],square[k+6]=runs[r+2],true
k=k+6
end
for r=k+1,#square do square[r]=nil end
end
for r=1,#bars,6 do
local g=bars[r+4]
local a3=c1[g]
if a3==nil then
local gy,gz,gA=G.colour_of(g)
a3={gy,gz,gA}
c1[g]=a3
c2[g]={cW(gy,gz,gA,0.6)}
end
if pass==1 then
if bars[r+5]then
local c=c2[g]
if dX.bar(bars[r]-seam,bars[r+1]+eP,bars[r+2]+seam,bars[r+3]+eP,
c[1],c[2],c[3],255)then drawn=drawn+1 end
end
elseif dX.bar(bars[r]-seam,bars[r+1]-seam,bars[r+2]+seam,bars[r+3]+seam,
a3[1],a3[2],a3[3],255)then
drawn=drawn+1
end
end
end
end
G.barsDrawn=drawn
return drawn
end
function G.flash_shape(Q,an)
if an.shape~=nil then return an.shape end
local dY,fl,fm={},Q.n,-1
local fo,fp,m=0,0,0
for _,run in ipairs(an.runs)do
for i=run.i0,run.i1 do dY[run.j*Q.n+i]=1 end
if run.j<fl then fl=run.j end
if run.j>fm then fm=run.j end
local w=run.i1-run.i0+1
fo,fp,m=fo+(run.i0+run.i1+1)/2*w,fp+(run.j+0.5)*w,m+w
end
local shape={cx=Q.x0+fo/math.max(1,m)*Q.cell,cz=Q.z0+fp/math.max(1,m)*Q.cell}
for b=math.max(0,fl-1),math.min(Q.n-1,fm+1)do
local bars=G.build_band(dY,Q.n,Q.x0,Q.z0,Q.cell,b)
for r=1,#bars do shape[#shape+1]=bars[r]end
end
an.shape=shape
return shape
end
function G.draw_flashes(Q)
local fq=OF.flat
local now=G.now()
local drawn=0
for _,an in ipairs(J.anims)do
local t=(now-an.at)/K.ANIM
if t>=0 and t<1 then
local eA=math.floor(210*(1-t)*(1-t))
local shape=G.flash_shape(Q,an)
local ce=1+0.05*t
local eB,eC=shape.cx,shape.cz
for r=1,#shape,6 do
if fq.bar(eB+(shape[r]-eB)*ce,eC+(shape[r+1]-eC)*ce,
eB+(shape[r+2]-eB)*ce,eC+(shape[r+3]-eC)*ce,
255,255,255,eA)then drawn=drawn+1 end
end
end
end
return drawn
end
local X={x=0,y=0,width=0,height=0}
function G.stroke(fs,ft,hB,hC,w,hD,hE,hF,eD)
local cB=OF.flat
local dZ,was,s=cB.cam,cB.was,cB.screen
local k,pk=dZ.k,was.k
local dx,dz=hB-fs,hC-ft
local d_=math.sqrt(dx*dx+dz*dz)
if d_<0.01 then return false end
local turn=math.floor(math.atan(dx,dz)*0x8000/math.pi+0.5)-0x4000
turn=((turn+0x8000)&0xFFFF)-0x8000
djui_hud_set_rotation(turn,0,0.5)
local hG,hH=s.w/2+(fs-dZ.x)*k,s.h/2+(ft-dZ.z)*k
X.x=s.w/2+(fs-was.x)*pk
X.y=s.h/2+(ft-was.z)*pk-w*pk/2
X.width,X.height=d_*pk,w*pk
OF.util.rect(hG,hH-w*k/2,d_*k,w*k,hD,hE,hF,eD or 255,X)
return true
end
K.LINE_TOL=6
K.LINE_RUN=24
K.DISC_COS=0.985
K.RIM=0.045
local function aL(W)
local fu=W.pts
if W.jP~=fu then
W.jP,W.jn,W.jx,W.jz,W.jm,W.rx,W.rz,W.rn=fu,0,{},{},0,{},{},0
end
local jx,jz,rx,rz=W.jx,W.jz,W.rx,W.rz
local fv=K.LINE_TOL*K.LINE_TOL
for k=W.jn+1,#fu-1,2 do
local x,z=fu[k],fu[k+1]
local m=W.jm
if m==0 then
m=1
jx[1],jz[1]=x,z
elseif m==1 then
if(x-jx[1])^2+(z-jz[1])^2>0.0001 then
m=2
jx[2],jz[2]=x,z
W.rn=0
end
else
local fw,fy=jx[m-1],jz[m-1]
local ux,uz=x-fw,z-fy
local cC=ux*ux+uz*uz
local keep=cC>0.0001 and W.rn<K.LINE_RUN
if keep then
local function near(gB,pz)
local c=(gB-fw)*uz-(pz-fy)*ux
local t=(gB-fw)*ux+(pz-fy)*uz
return c*c<=fv*cC and t>=0 and t<=cC
end
keep=near(jx[m],jz[m])
for r=1,W.rn do
if not keep then break end
keep=near(rx[r],rz[r])
end
end
if keep then
W.rn=W.rn+1
rx[W.rn],rz[W.rn]=jx[m],jz[m]
jx[m],jz[m]=x,z
elseif(x-jx[m])^2+(z-jz[m])^2>0.0001 then
m=m+1
jx[m],jz[m]=x,z
W.rn=0
end
end
W.jm=m
end
W.jn=#fu-(#fu%2)
return W.jm
end
G.line_joints=aL
local N,O,cD,cE={},{},{},{}
function G.draw_line(h,Q)
local W=h.needle
if W==nil or W.home or#W.pts<2 then return 0 end
local cF=OF.flat
local r,g,b=G.colour_of(h.owner)
local lr,lg,lb=c9(r,g,b,0.3)
local hI,hJ,hK=cW(r,g,b,0.72)
local w=Q.cell*K.TRAIL_W
local rim=Q.cell*K.RIM
local m=aL(W)
local hL,hM=W.jx,W.jz
for k=1,m do N[k],O[k]=hL[k],hM[k]end
local x,z=h.x,h.z
if m>=2 then
local hN,hO,gC,gD=N[m-1],O[m-1],N[m],O[m]
local fB,fC,fD,fE=gC-hN,gD-hO,x-gC,z-gD
local lu,lv=math.sqrt(fB*fB+fC*fC),math.sqrt(fD*fD+fE*fE)
if lv>=0.01 then
if lu>0.01 and(fB*fD+fC*fE)/(lu*lv)>0.999 then m=m-1 end
m=m+1
N[m],O[m]=x,z
end
elseif m==1 and(x-N[1])^2+(z-O[1])^2>=0.0001 then
m=2
N[2],O[2]=x,z
end
for k=m+1,#N do N[k],O[k]=nil,nil end
if m<2 then return 0 end
local wide=(w+rim)*2
local d0,bi,c3,bj=cD,0,cE,0
for k=1,m-1 do
local gE,gF,gG,gH=N[k],O[k],N[k+1],O[k+1]
if cF.on_screen((gE+gG)/2,(gF+gH)/2,math.abs(gG-gE)+math.abs(gH-gF)+wide)then
bi=bi+1
d0[bi]=k
end
end
for k=1,m do
local round=k==1 or k==m
if not round then
local fF,fG=N[k]-N[k-1],O[k]-O[k-1]
local fH,fI=N[k+1]-N[k],O[k+1]-O[k]
local gI,gJ=fF*fF+fG*fG,fH*fH+fI*fI
local d1=fF*fH+fG*fI
round=gI<0.0001 or gJ<0.0001 or d1<0 or d1*d1<K.DISC_COS*K.DISC_COS*gI*gJ
end
if round and cF.on_screen(N[k],O[k],wide)then
bj=bj+1
c3[bj]=k
end
end
local drawn=0
for pass=1,2 do
local ww=pass==1 and wide or w*2
local fJ,fK,fL=hI,hJ,hK
if pass==2 then fJ,fK,fL=lr,lg,lb end
for s=1,bi do
local k=d0[s]
if G.stroke(N[k],O[k],N[k+1],O[k+1],ww,fJ,fK,fL,255)then drawn=drawn+1 end
end
djui_hud_set_rotation(0,0,0)
for s=1,bj do
local k=c3[s]
if cF.sprite("of_flat_disc",N[k],O[k],ww/2,fJ,fK,fL,255)then drawn=drawn+1 end
end
end
return drawn
end
function G.draw_head(h,Q,eE)
local cf=OF.flat
local r,g,b=G.colour_of(h.owner)
local a7=Q.cell*K.HEAD_R
if h.placing then
local eF=0.75+0.25*math.sin(me.frame*0.25)
cf.sprite("of_flat_glow",h.x,h.z,a7*3*eF,r,g,b,150)
return
end
if not h.alive then return end
cf.sprite("of_flat_disc",h.x+a7*0.18,h.z+a7*0.3,a7*1.05,0,0,0,90)
cf.sprite("of_flat_orb",h.x,h.z,a7,r,g,b,255)
local hP,hQ=bO(h.yaw),bP(h.yaw)
cf.sprite("of_flat_disc",h.x+hP*a7*0.62,h.z+hQ*a7*0.62,a7*0.26,255,255,255,
(h.mine and eE)and 255 or 230)
end
function G.focus()
local m0=gMarioStates[0]
if OF.gamemodes.role(0)==K.ROLE and m0~=nil and m0.pos~=nil then return m0.pos.x,m0.pos.z,true end
local top=G.standings()[1]
if top~=nil then
for _,h in ipairs(J.heads)do
if h.owner==top.owner and h.alive then return h.x,h.z,false end
end
end
return nil
end
function mode.underlay()
local a=G.arena()
local aF=OF.flat
local Q=G.picture()
if a==nil or Q==nil or not aF.stands_here(a,0)then return end
local dc,d2,own=G.focus()
local want=K.SPAN
if dc==nil then dc,d2,want=a.x,a.z,a.reach*1.05 end
local cut=me.span==nil or me.camX==nil or math.abs(me.camX-dc)+math.abs(me.camZ-d2)>1500
me.span=cut and want or me.span+(want-me.span)*0.08
if cut then me.camX,me.camZ=dc,d2 end
me.camX=own and dc or me.camX+(dc-me.camX)*0.12
me.camZ=own and d2 or me.camZ+(d2-me.camZ)*0.12
aF.begin()
aF.look(me.camX,me.camZ,me.span,cut)
aF.floor("quilt",{half=a.reach,x=a.x,z=a.z})
G.draw_quilt(Q)
G.draw_flashes(Q)
local eG=math.floor(me.frame/6)%2==0
local cg=0
for _,h in ipairs(J.heads)do
if h.alive then cg=cg+G.draw_line(h,Q)end
end
G.discsDrawn=cg
for _,h in ipairs(J.heads)do G.draw_head(h,Q,eG)end
local d3=Q.cell*K.HEAD_R
for _,h in ipairs(J.heads)do
if(h.alive or h.placing)and aF.on_screen(h.x,h.z,d3*4)then
aF.label(OF.util.short_name(OF.flat.plain_name(G.name_of(h.owner)),14),h.x,h.z-d3*2.3,
d3*0.95,255,255,255,255,nil,11,28)
end
end
local now=G.now()
for _,p in ipairs(J.pops)do
local t=(now-p.at)/K.POP
if t>=0 and t<1 then
aF.label(p.text,p.x,p.z-Q.cell*(0.5+1.5*t),Q.cell*0.8,255,255,255,
math.floor(255*math.min(1,(1-t)*2.5)),nil,14,40)
end
end
aF.finish()
end
function mode.hud()
if OF.gamemodes.role(0)~=K.ROLE then OF.flat.release_pointer()return end
if not G.in_room(0)then
OF.flat.release_pointer()
OF.gamemodes.away_banner("You are not on the quilt")
return
end
local fM=gMarioStates[0]
if G.riding(fM)then OF.flat.read_pointer(fM.pos.x,fM.pos.z)else OF.flat.release_pointer()end
if OF.util.asks(OF.util,"legend")then OF.util.legend(mode.controls_lines())end
if OF.util.asks(OF.hud,"state_line")then
if me.state=="dead"then
local left=math.max(0,K.RESPAWN_SECONDS-(G.now()-(me.deadAt or 0)))
OF.hud.state_line("patchstate",OF.lang.fill("Back in @",string.format("%.0f",math.ceil(left))),
{prio=60,tone="mute"})
elseif me.state=="placing"or me.state=="wait"then
OF.hud.state_line("patchstate",OF.lang.t("Laying your patch"),{prio=55,tone="mute"})
else
local share=G.share(G.view(),G.my_owner())
local d4=G.goal()
local text=d4>0 and OF.lang.fill("Quilt @ / @",G.pct(share),G.pct(d4))
or OF.lang.fill("Quilt @",G.pct(share))
OF.hud.state_line("patchstate",text,{prio=50,tone="mute"})
end
end
local ch={}
for k,r in ipairs(G.standings())do
if k>10 then break end
ch[#ch+1]={name=r.name,right=G.pct(r.share),score=r.share,localIndex=r.localIndex}
end
OF.util.board(djui_hud_get_screen_width()*0.03,djui_hud_get_screen_height()*0.24,
OF.lang.t("Quilt"),ch,{width=200,column=130})
end
function mode.map_forward()
return 0,-1
end
function mode.map_flip()
return true
end
function mode.map_colour(ci)
local gK=gNetworkPlayers[ci]
if gK==nil then return nil end
return G.colour_of(gK.globalIndex+1)
end
function mode.map_paint(aG,hR,hS,hY,d)
local Q=G.picture()
if Q==nil or djui_hud_render_line==nil then return 0 end
local bk=(hY-2)*d.k
local a4=Q.cell
local eH=a4/d.k+0.6
local lines=0
local hT=math.max(0,math.floor((d.z-bk-Q.z0)/a4))
local hU=math.min(Q.n-1,math.floor((d.z+bk-Q.z0)/a4))
for j=hT,hU do
local z=Q.z0+(j+0.5)*a4
local dz=z-d.z
local cj=math.sqrt(math.max(0,bk*bk-dz*dz))
if cj>0 then
local runs=G.row_runs(Q,j)
for k=1,#runs,3 do
local gL=math.max(d.x-cj,Q.x0+runs[k]*a4)
local gM=math.min(d.x+cj,Q.x0+(runs[k+1]+1)*a4)
if gM>gL then
local r,g,b=G.colour_of(runs[k+2])
djui_hud_set_color(r,g,b,215)
local hV,hW=aG(gL,z)
local hX,by=aG(gM,z)
djui_hud_render_line(hV,hW,hX,by,eH)
lines=lines+1
end
end
end
end
for _,h in ipairs(J.heads)do
if h.bot and h.alive then
local fN,fO=aG(h.x,h.z)
if(fN-hR)^2+(fO-hS)^2<(hY-4)^2 then
local r,g,b=G.colour_of(h.owner)
djui_hud_set_color(20,20,24,220)
djui_hud_render_rect(fN-4,fO-4,8,8)
djui_hud_set_color(r,g,b,255)
djui_hud_render_rect(fN-3,fO-3,6,6)
end
end
end
return lines
end
mode.contract={
syncKeys={"ofM_PatchArena","ofM_PatchBook"},
leaves=function(_,_)end,
endStats={"Place","Quilt","Unpicked"},
controls={},
rules="Ride out of your patch and loop back to sew the land on. Anybody crossing your line unpicks you. The biggest share wins.",
}
OF.gamemodes.register(mode)
