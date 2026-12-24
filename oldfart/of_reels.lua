local aD=OF.bind("get_global_timer",0)
OF=OF or{}
OF.reels=OF.reels or{}
local G=OF.reels
local floor,min,aq,ao=math.floor,math.min,math.max,math.abs
local bV,dt,pi=math.sin,math.cos,math.pi
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
local function J()return aD()or 0
end
G.REEL_FACES=12
G.REEL_STRIP={"star","coin","bomb","metal","coin","red","wing","coin","bomb","blue","oneup","red"}G.COINS={coin=true,red=true,blue=true}G.NAMES={star="Star",coin="Coin",red="Red coin",blue="Blue coin",metal="Metal Cap",oneup="1-Up",wing="Wing Cap",bomb="Bob-omb"}G.SPRITES={coin={{"coin_seg3_texture_03005780","IA",32,32,0.06,0.06,0.94,0.94,255,214,40}},red={{"coin_seg3_texture_03005780","IA",32,32,0.06,0.06,0.94,0.94,255,60,60}},blue={{"coin_seg3_texture_03005780","IA",32,32,0.06,0.06,0.94,0.94,90,140,255}},oneup={{"mushroom_1up_seg3_texture_03029628","RGBA",32,64,0.06,0.06,0.94,0.94,255,255,255}},star={{"texture_hud_char_star","RGBA",16,16,0.04,0.04,0.96,0.96,255,255,255}},wing={{"exclamation_box_seg8_texture_08015E28","RGBA",32,32,0.08,0.08,0.92,0.92,255,255,255}},metal={{"exclamation_box_seg8_texture_08014628","RGBA",32,32,0.08,0.08,0.92,0.92,255,255,255}},bomb={{"bobomb_seg8_texture_0801DA60","RGBA",32,64,0.06,0.06,0.5,0.94,255,255,255},{"bobomb_seg8_texture_0801EA60","RGBA",32,64,0.5,0.06,0.94,0.94,255,255,255},{"bobomb_seg8_texture_08021A60","RGBA",32,32,0.3,0.2,0.7,0.6,255,255,255}},}G.PAYS={star=60,oneup=25,wing=15,metal=12,blue=10,red=6,coin=4,mixed=2}G.PAY_ORDER={"star","oneup","wing","metal","blue","red","coin","mixed"}G.FLAGS={{"mixed",3600},{"coin",350},{"red",50},{"blue",15},{"mush",10},{"flower",8},{"oneup",4},{"star",2},}G.FLAG_OUT_OF=10000
G.RETURN_PERFECT,G.RETURN_RANDOM=95,83
G.SLIP=4
G.SPEED=0.4
G.RAMP=8
G.STOP_EARLIEST={24,50,75}G.AUTO_STOP={210,230,250}G.REST_FRAMES=15
G.STAKES={1,2,3,5}G.CS_COLS,G.CS_ROWS=6,5
G.CS_KINDS={"coin","red","blue","oneup","bomb","star"}G.CS_WEIGHT={22,20,20,16,13,9}G.CS_PAYS={coin={1,2,4},red={1,2,4},blue={1,2,4},oneup={2,3,6},bomb={2,4,8},star={3,6,15}}G.CS_UNIT=4
G.CS_STAKES={4,8,12,20}G.CS_MULT={1,2,3}G.CS_STEPS_MAX=12
G.RETURN_CS_BEST,G.RETURN_CS_RANDOM=95,73
G.CS_DROP_FRAMES=24
G.CS_SWAP_FRAMES=15*30
G.CS_LEAST=75
G.CS_SWAP_ANIM,G.CS_BURST,G.CS_FALL=8,14,12
G.IDLE_FRAMES=0
G.K=4
G.FRONT=45
G.STAND=108
G.REACH=90
G.REEL_X={-25,0,25}G.REEL_Y,G.REEL_Z=138,12
G.LEVER={56,112,4}G.DOME={0,232,-5}G.PITCH_SIGN=1
G.NEAR=1500
G.WATCH_NEAR=520
G.KIND_NAME={star="Star Stopper",shower="Coin Shower"}G.ROWS={{kind="star",z=-460,yaw=0},{kind="shower",z=460,yaw=0x8000},}G.PER_ROW=16
G.PITCH=130
G.SPOTS={}for r,row in ipairs(G.ROWS)do
for k=1,G.PER_ROW do
local n=(r-1)*G.PER_ROW+k
G.SPOTS[n]={n=n,kind=row.kind,row=r,x=(k-(G.PER_ROW+1)/2)*G.PITCH,z=row.z,yaw=row.yaw}end
end
G.COUNT=#G.SPOTS
G.FOOTPRINT={x=G.PER_ROW*G.PITCH/2+80,z=460+260}G.hall=G.hall or nil
function G.set_hall(h)if h~=nil and(type(h)~="table"or h.level==nil)then return false end
G.hall=h
G.forget()return true
end
local function aE(i)return OF.groups.plays(i or 0)==true
end
local function a1()if OF.util.asks(OF.groups,"round_here")then
local ok,on=pcall(OF.groups.round_here)if ok and on then return true end
end
return aE(0)end
function G.allowed()
local d9=OF.palace
if d9~=nil and type(d9.house_games)=="function"then
local ok,on=pcall(d9.house_games)if ok and on==false then return false end
end
return true
end
local function ag()
local ea=OF.palace
return ea~=nil and type(ea.places)=="function"and type(ea.level)=="function"end
G.palace_on=ag
local al,am=nil,nil
function G.place()
local cd=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if cd==nil or not G.allowed()then return nil end
local h=G.hall
if h~=nil then
if cd.currLevelNum~=h.level or(h.area~=nil and cd.currAreaIndex~=h.area)then return nil end
return h
end
if ag()then
local level=OF.palace.level()if level==nil or cd.currLevelNum~=level then return nil end
if am==nil or am.level~=level then am={level=level,palace=true}end
return am
end
local plate=OF.util.asks(OF.arena,"find")and OF.arena.find("the_plate")or nil
if plate==nil or plate.level==nil or cd.currLevelNum~=plate.level then return nil end
if a1()then return nil end
if al==nil or al.level~=plate.level then
local y=OF.util.optional("find_floor_height",nil,0,20000,0)if type(y)~="number"or y<-20000 then return nil end
al={level=plate.level,area=plate.area or 1,x=0,y=y,z=0,yaw=0,plate=true}end
return al
end
local function bE(yaw)
local a=(yaw or 0)*pi/0x8000
return bV(a),dt(a)end
function G.spot_world(du,s)
local dv,dw=bE(du.yaw or 0)
local x=du.x+s.x*dw+s.z*dv
local z=du.z-s.x*dv+s.z*dw
return x,du.y,z,((s.yaw or 0)+(du.yaw or 0))%0x10000
end
function G.local_world(M,lx,ly,lz)
local dA,dB=bE(M.yaw)return M.x+lx*dB+lz*dA,M.y+ly,M.z-lx*dA+lz*dB
end
local ad,P={},nil
function G.machines()
local cU=G.place()if cU==nil then return nil end
if P~=cU and cU.palace then
ad={}for _,row in ipairs(OF.palace.places("slot"))do
local n=row.n
local s=G.SPOTS[n]if s~=nil then
local yaw=math.floor((row.yaw or 0)*0x10000/360+0.5)%0x10000
ad[n]={n=n,kind=s.kind,row=s.row,x=row.x,y=row.y or 0,z=row.z,yaw=yaw}end
end
P=cU
elseif P~=cU then
ad={}for _,s in ipairs(G.SPOTS)do
local x,y,z,yaw=G.spot_world(cU,s)if cU.plate then
local f=OF.util.optional("find_floor_height",nil,x,y+400,z)if type(f)=="number"and ao(f-y)<300 then y=f end
end
ad[s.n]={n=s.n,kind=s.kind,row=s.row,x=x,y=y,z=z,yaw=yaw}end
P=cU
end
return ad
end
function G.front_of(M)
local x,y,z=G.local_world(M,0,0,G.STAND)return x,y,z,(M.yaw+0x8000)%0x10000
end
G.SEATS_KEY,G.REST_KEY="ofRlSeats","ofRlRest"G.PACKET_ASK="rlA"G.PACKET_SPIN,G.PACKET_STOP,G.PACKET_RESULT="rlSp","rlSt","rlRs"G.PACKET_SWAP="rlSw"
local function R(k)return string.char(97+(k%G.REEL_FACES))end
local function X(c)return((string.byte(c or"a")or 97)-97)%G.REEL_FACES end
function G.seat_of(n)
local s=gGlobalSyncTable~=nil and gGlobalSyncTable[G.SEATS_KEY]or nil
if type(s)~="string"or#s<n then return nil end
local c=string.byte(s,n)if c==nil or c<65 or c>=65+(MAX_PLAYERS or 16)then return nil end
return c-65
end
function G.rest_of(n)
local s=gGlobalSyncTable~=nil and gGlobalSyncTable[G.REST_KEY]or nil
if type(s)~="string"or#s<n*3 then return{0,4,8}end
return{X(s:sub(n*3-2,n*3-2)),X(s:sub(n*3-1,n*3-1)),X(s:sub(n*3,n*3))}end
function G.symbol(k)return G.REEL_STRIP[(floor(k)%G.REEL_FACES)+1]end
function G.line_pay(a,b,c)if a==b and b==c and G.PAYS[a]~=nil then return G.PAYS[a],a end
if G.COINS[a]and G.COINS[b]and G.COINS[c]then return G.PAYS.mixed,"mixed"end
return 0,nil
end
function G.reel_pos(p0,f)if f<=0 then return p0 end
if f<G.RAMP then return p0+G.SPEED*f*f/(2*G.RAMP)end
return p0+G.SPEED*(f-G.RAMP/2)end
function G.aim_of(eb,f)return(floor(G.reel_pos(eb,f))+1)%G.REEL_FACES
end
local function shows(bM,s)if bM==nil then return false end
if bM=="mixed"then return G.COINS[s]==true end
return s==bM
end
function G.pick_stop(bo,bW,bX,ce,cf)
local av,left={},0
for r=1,3 do
if r~=ce then
if bX[r]==nil then left=left+1 else av[r]=G.symbol(bX[r])end
end
end
if left==0 then
local bY,aJ=nil,{}for d=0,G.SLIP do
local k=(bW+d)%G.REEL_FACES
local line={av[1],av[2],av[3]}line[ce]=G.symbol(k)
local dC,cE=G.line_pay(line[1],line[2],line[3])if bY==nil and bo~=nil and cE==bo then bY=k end
if dC==0 then aJ[#aJ+1]=k end
end
if bY~=nil then return bY end
if#aJ>0 then return aJ[cf(#aJ)]end
return bW
end
local caught=true
for _,s in pairs(av)do
if not shows(bo,s)then caught=false end
end
if caught then
for d=0,G.SLIP do
local k=(bW+d)%G.REEL_FACES
if shows(bo,G.symbol(k))then return k end
end
end
return(bW+cf(G.SLIP+1)-1)%G.REEL_FACES
end
function G.draw_flag(c3)
local r=c3(G.FLAG_OUT_OF)
local cg=0
for _,row in ipairs(G.FLAGS)do
cg=cg+row[2]if r<=cg then return row[1]end
end
return nil
end
local function aw(seed)
local c4=(floor(tonumber(seed)or 1)*2654435761+12345)%2147483648
return function(n)c4=(c4*1103515245+12345)%2147483648
return floor(c4/65536)%n
end
end
G.cs_stream=aw
local bp=0
for _,w in ipairs(G.CS_WEIGHT)do bp=bp+w end
local function aN(ec)
local r=ec(bp)for k,w in ipairs(G.CS_WEIGHT)do
if r<w then return k end
r=r-w
end
return#G.CS_KINDS
end
local function N(c,r)return(r-1)*G.CS_COLS+c end
G.cs_idx=N
function G.cs_cr(i)return(i-1)%G.CS_COLS+1,floor((i-1)/G.CS_COLS)+1 end
local function a2(b,c,r,k)if c>2 and b[N(c-1,r)]==k and b[N(c-2,r)]==k then return true end
if r>2 and b[N(c,r-1)]==k and b[N(c,r-2)]==k then return true end
return false
end
local a3={}
function G.cs_deal(seed)seed=floor(tonumber(seed)or 1)
local kept=a3[seed]if kept~=nil then return{table.unpack(kept)}end
local nx=aw(seed)
local b={}for r=1,G.CS_ROWS do
for c=1,G.CS_COLS do
local k=aN(nx)
local tries=0
while a2(b,c,r,k)do
tries=tries+1
if tries<6 then k=aN(nx)else k=k%#G.CS_KINDS+1 end
end
b[N(c,r)]=k
end
end
a3[seed]={table.unpack(b)}return b
end
function G.cs_runs(b)
local out={}
local C,eA=G.CS_COLS,G.CS_ROWS
for pass=1,2 do
local cF,bZ=pass==1 and eA or C,pass==1 and C or eA
for o=1,cF do
local i=1
while i<=bZ do
local function at(q)return pass==1 and b[N(q,o)]or b[N(o,q)]end
local k,e=at(i),i
while e+1<=bZ and at(e+1)==k do e=e+1 end
if k~=nil and k~=0 and e-i+1>=3 then
local cells={}for q=i,e do cells[#cells+1]=pass==1 and N(q,o)or N(o,q)end
out[#out+1]={k=k,n=e-i+1,cells=cells}end
i=e+1
end
end
end
return out
end
function G.cs_run_pay(run)
local row=G.CS_PAYS[G.CS_KINDS[run.k]]return row~=nil and row[min(run.n,5)-2]or 0
end
function G.cs_partner(i,d)
local c,r=G.cs_cr(i)if d==1 and c<G.CS_COLS then return N(c+1,r)end
if d==2 and r<G.CS_ROWS then return N(c,r+1)end
if d==3 and c>1 then return N(c-1,r)end
if d==4 and r>1 then return N(c,r-1)end
return nil
end
function G.cs_play(seed,aF,dir,c5)
local b=G.cs_deal(seed)
local out={start={table.unpack(b)},steps={},win=0,swapped=false}
local j=aF~=nil and dir~=nil and dir>0 and G.cs_partner(aF,dir)or nil
out.cell,out.other=aF,j
if j==nil then return out end
b[aF],b[j]=b[j],b[aF]if#G.cs_runs(b)==0 then
b[aF],b[j]=b[j],b[aF]out.back=true
return out
end
out.swapped=true
out.swappedBoard={table.unpack(b)}
local ed=aw(c5)for step=1,G.CS_STEPS_MAX do
local runs=G.cs_runs(b)if#runs==0 then break end
local ch=G.CS_MULT[min(step,#G.CS_MULT)]
local bq,b_={},0
for _,run in ipairs(runs)do
b_=b_+G.cs_run_pay(run)*ch
for _,i in ipairs(run.cells)do bq[i]=true end
end
local before={table.unpack(b)}
local bN={}for c=1,G.CS_COLS do
local keep={}for r=G.CS_ROWS,1,-1 do
local i=N(c,r)if not bq[i]then keep[#keep+1]={k=b[i],r=r}end
end
local r=G.CS_ROWS
for _,e in ipairs(keep)do
b[N(c,r)]=e.k
bN[N(c,r)]=r-e.r
r=r-1
end
local cG=r
while r>=1 do
b[N(c,r)]=aN(ed)bN[N(c,r)]=cG
r=r-1
end
end
out.steps[#out.steps+1]={before=before,burst=bq,after={table.unpack(b)},drop=bN,pay=b_,mult=ch}out.win=out.win+b_
end
return out
end
function G.cs_anim(play)if play==nil then return 0 end
return G.CS_SWAP_ANIM*(play.back and 2 or 1)+#play.steps*(G.CS_BURST+G.CS_FALL)+6
end
G.H=G.H or{seats={},spins={},rest={},serial=0}
local H=G.H
local U=nil
local function aO(n)if n<=1 then return 1 end
if U==nil and OF.util.asks(OF.rng,"stream")then U=OF.rng.stream("reels")end
if U~=nil and type(U.int)=="function"then return U:int(1,n)end
return math.random(1,n)end
G.roll=aO
local function T()
local out={}for n=1,G.COUNT do
local dD=H.seats[n]out[n]=dD~=nil and string.char(65+dD)or"-"end
OF.util.publish("ofRlSeats",table.concat(out))end
local function a4()
local out={}for n=1,G.PER_ROW do
local r=H.rest[n]or{0,4,8}out[n]=R(r[1])..R(r[2])..R(r[3])end
OF.util.publish("ofRlRest",table.concat(out))end
local function aa(data,ci)if OF.util.asks(OF.util,"send_all_stamped")then OF.util.send_all_stamped(data)end
if ci~=nil then pcall(ci,data,true)end
end
function G.in_gallery(ee)
local np=gNetworkPlayers[ee]if np==nil or not np.connected then return false end
local h=G.hall
if h~=nil then
return np.currLevelNum==h.level and(h.area==nil or np.currAreaIndex==h.area)end
if ag()then
local level=OF.palace.level()return level~=nil and np.currLevelNum==level
end
local plate=OF.util.asks(OF.arena,"find")and OF.arena.find("the_plate")or nil
if plate==nil or plate.level==nil or a1()then return false end
return np.currLevelNum==plate.level
end
if OF.playchips~=nil and type(OF.playchips.add_place)=="function"then
OF.playchips.add_place("slotgallery",function(ef)return G.in_gallery(ef)and G.allowed()end)end
local function aU(n,eg)H.seats[n]=nil
H.spins[n]=nil
T()return eg
end
function G.host_drop(eh,n)if not OF.util.is_host()then return false end
n=floor(tonumber(n)or 0)if H.seats[n]~=eh then return false end
H.seats[n]=nil
T()return true
end
function G.hear_ask(data,cH)if not OF.util.is_host()then return false end
local li=cH
if li==nil then li=OF.util.asked_by(data)end
if li==nil then return false end
local c6=gNetworkPlayers[li]if c6==nil or not c6.connected then return false end
local gi=c6.globalIndex
local n=floor(tonumber(data.n)or 0)
local a5=G.SPOTS[n]if a5==nil then return false end
local k=data.k
if k=="sit"then
if not G.in_gallery(li)or not G.allowed()then return false end
if H.seats[n]~=nil and H.seats[n]~=gi then return false end
for m,who in pairs(H.seats)do if who==gi and m~=n then aU(m,gi)end end
H.seats[n]=gi
H.spins[n]=nil
T()return true
end
if H.seats[n]~=gi then return false end
if k=="leave"then
aU(n,gi)return true
elseif k=="spin"and a5.kind=="star"then
return G.host_spin(n,li,floor(tonumber(data.b)or 0))elseif k=="stop"and a5.kind=="star"then
return G.host_stop(n,floor(tonumber(data.s)or 0),floor(tonumber(data.r)or 0),floor(tonumber(data.f)or 0))elseif k=="spin"and a5.kind=="shower"then
return G.cs_host_spin(n,li,floor(tonumber(data.b)or 0))elseif k=="swap"and a5.kind=="shower"then
return G.cs_host_swap(n,floor(tonumber(data.s)or 0),floor(tonumber(data.r)or 0),floor(tonumber(data.f)or 0))end
return false
end
local function a6(b,list)for _,s in ipairs(list or G.STAKES)do if s==b then return true end end
return false
end
function G.host_spin(n,dE,b0)if not a6(b0)then return false end
local cb=H.spins[n]
local t=J()if cb~=nil and(cb.result==nil or t-(cb.doneAt or 0)<G.REST_FRAMES)then return false end
if not OF.util.asks(OF.playchips,"take")or not OF.playchips.take(dE,b0)then return false end
H.serial=(H.serial+1)%30000
local rest=H.rest[n]or{0,4,8}H.rest[n]=rest
cb={serial=H.serial,bet=b0,li=dE,at=t,flag=G.draw_flag(aO),stops={},aims={},p0={rest[1],rest[2],rest[3]},count=0}H.spins[n]=cb
aa({ofp=G.PACKET_SPIN,n=n,s=cb.serial,b=b0,p=R(rest[1])..R(rest[2])..R(rest[3])},G.hear_spin)return true
end
function G.host_stop(n,serial,r,f)
local aK=H.spins[n]if aK==nil or aK.serial~=serial or aK.result~=nil then return false end
if r<1 or r>3 or aK.stops[r]~=nil then return false end
local cV=G.STOP_EARLIEST[aK.count+1]
local b1=J()-aK.at
if f<cV or f>b1+30 then f=aq(cV,min(f,b1))end
local cj=G.aim_of(aK.p0[r],f)
local k=G.pick_stop(aK.flag,cj,aK.stops,r,aO)aK.stops[r],aK.aims[r]=k,cj
aK.count=aK.count+1
aa({ofp=G.PACKET_STOP,n=n,s=serial,r=r,k=k,a=cj,f=f},G.hear_stop)if aK.count==3 then G.host_result(n)end
return true
end
function G.host_result(n)
local aP=H.spins[n]if aP==nil then return false end
local a,b,c=G.symbol(aP.stops[1]),G.symbol(aP.stops[2]),G.symbol(aP.stops[3])
local dF,cI=G.line_pay(a,b,c)
local b2=dF*aP.bet
aP.result,aP.doneAt=b2,J()H.rest[n]={aP.stops[1],aP.stops[2],aP.stops[3]}a4()if b2>0 and OF.util.asks(OF.playchips,"give")then OF.playchips.give(aP.li,b2)end
local dG=0
for i,name in ipairs(G.PAY_ORDER)do if name==cI then dG=i end end
aa({ofp=G.PACKET_RESULT,n=n,s=aP.serial,w=b2,b=aP.bet,c=dG},G.hear_result)return true
end
function G.cs_host_spin(n,dH,b3)if not a6(b3,G.CS_STAKES)then return false end
local bO=H.spins[n]
local t=J()if bO~=nil and(bO.result==nil or t-(bO.doneAt or 0)<G.REST_FRAMES)then return false end
if not OF.util.asks(OF.playchips,"take")or not OF.playchips.take(dH,b3)then return false end
H.serial=(H.serial+1)%30000
bO={serial=H.serial,bet=b3,li=dH,at=t,seed=aO(1000000000),shower=true}H.spins[n]=bO
aa({ofp=G.PACKET_SPIN,n=n,s=bO.serial,b=b3,p=tostring(bO.seed)},G.hear_spin)return true
end
function G.cs_host_swap(n,serial,aG,dir)
local sp=H.spins[n]if sp==nil or not sp.shower or sp.serial~=serial or sp.swap~=nil then return false end
local t=J()if t-sp.at<G.CS_DROP_FRAMES then return false end
if dir<0 or dir>4 or aG<0 or aG>G.CS_COLS*G.CS_ROWS then return false end
if dir>0 and(aG<1 or G.cs_partner(aG,dir)==nil)then return false end
sp.swap={cell=aG,dir=dir,rain=aO(1000000000),at=t}sp.play=G.cs_play(sp.seed,aG,dir,sp.swap.rain)sp.win=sp.play.win*floor(sp.bet/G.CS_UNIT)sp.dueAt=aq(sp.at+G.CS_LEAST,t+G.cs_anim(sp.play))aa({ofp=G.PACKET_SWAP,n=n,s=serial,r=aG,k=dir,a=sp.swap.rain},G.hear_swap)return true
end
function G.cs_host_result(n)
local aQ=H.spins[n]if aQ==nil or aQ.result~=nil or aQ.win==nil then return false end
aQ.result,aQ.doneAt=aQ.win,J()if aQ.win>0 and OF.util.asks(OF.playchips,"give")then OF.playchips.give(aQ.li,aQ.win)end
aa({ofp=G.PACKET_RESULT,n=n,s=aQ.serial,w=aQ.win,b=aQ.bet,c=#aQ.play.steps},G.hear_result)return true
end
function G.catch_up(c7)
local dI=gNetworkPlayers[c7]if dI==nil or not dI.connected or c7==0 then return 0 end
local t,bP=J(),0
for n,bF in pairs(H.spins)do
if not bF.shower and bF.result==nil and G.SPOTS[n]~=nil then
local rest,q=bF.p0 or{0,4,8},{}for r=1,3 do q[r]=bF.stops[r]~=nil and R(bF.stops[r])or"-"end
OF.util.send_to_player(c7,{ofp=G.PACKET_SPIN,n=n,s=bF.serial,b=bF.bet,p=R(rest[1])..R(rest[2])..R(rest[3]),a=aq(0,t-bF.at),q=table.concat(q)})bP=bP+1
end
end
return bP
end
function G.host_tick()if not OF.util.is_host()then return false end
local t=J()if t%15==0 then
H.inGal=H.inGal or{}for c8=1,(MAX_PLAYERS or 16)-1 do
local c9=gNetworkPlayers[c8]
local da=c9~=nil and c9.connected and c9.globalIndex or nil
if da~=nil then
local inside=G.in_gallery(c8)if inside and not H.inGal[da]then G.catch_up(c8)end
H.inGal[da]=inside or nil
end
end
for dJ in pairs(H.inGal)do
local dK=OF.util.local_from_global(dJ)if dK==nil or not gNetworkPlayers[dK].connected then H.inGal[dJ]=nil end
end
end
if t%15==0 then
local changed=false
for n,ei in pairs(H.seats)do
local db=OF.util.local_from_global(ei)
local dL=db~=nil and gNetworkPlayers[db]or nil
if dL==nil or not dL.connected or not G.in_gallery(db)or not G.allowed()then
H.seats[n],H.spins[n]=nil,nil
changed=true
end
end
if changed then T()end
end
for n,aL in pairs(H.spins)do
if aL.shower then
if aL.result==nil and aL.swap==nil and t-aL.at>=G.CS_DROP_FRAMES+G.CS_SWAP_FRAMES then
G.cs_host_swap(n,aL.serial,0,0)end
if aL.result==nil and aL.dueAt~=nil and t>=aL.dueAt then G.cs_host_result(n)end
elseif aL.result==nil then
local b4=t-aL.at
for r=1,3 do
if aL.stops[r]==nil and aL.result==nil and b4>=G.AUTO_STOP[aL.count+1]then
G.host_stop(n,aL.serial,r,b4-aO(30))end
end
end
end
return true
end
G.view=G.view or{}
local function ah(n)
local v=G.view[n]if v==nil then
local rest=G.SPOTS[n]~=nil and G.SPOTS[n].kind=="star"and G.rest_of(n)or{0,4,8}v={reels={},serial=-1,stopped=0,flash=0,win=nil,bet=0}for r=1,3 do v.reels[r]={mode="rest",pos=rest[r],target=rest[r]}end
G.view[n]=v
end
return v
end
G.view_of=ah
function G.hear_spin(data,ck)if ck~=true and not OF.util.from_host_effect(data)then return false end
local n=floor(data.n or 0)if G.SPOTS[n]==nil then return false end
local v=ah(n)
local p=data.p or"aei"
local bl=data.a~=nil and aq(0,floor(data.a))or nil
if bl~=nil then
if v.serial==floor(data.s or 0)and v.win==nil then return false end
if G.SPOTS[n].kind~="star"then return false end
end
v.serial,v.bet,v.stopped,v.win,v.combo=floor(data.s or 0),floor(data.b or 0),0,nil,nil
v.startedAt=J()-(bl or 0)if G.SPOTS[n].kind=="shower"then
v.seed,v.swap,v.play,v.chain=floor(tonumber(p)or 1),nil,nil,nil
v.board=G.cs_deal(v.seed)G.wake(n)G.sound("fall",n)return true
end
local q=tostring(data.q or"")for r=1,3 do
local rr=v.reels[r]rr.mode,rr.p0,rr.t0="spin",X(p:sub(r,r)),v.startedAt
rr.pos,rr.target,rr.pressed=rr.p0,nil,nil
local aA=q:sub(r,r)if bl~=nil and aA~=""and aA~="-"then
rr.mode,rr.pos,rr.target,rr.bounce="rest",X(aA),X(aA),0
v.stopped=v.stopped+1
elseif bl~=nil then
rr.pos=G.reel_pos(rr.p0,bl)end
end
G.wake(n)if bl==nil then
G.sound("pull",n)G.sound("spin",n)end
return true
end
function G.hear_stop(data,cl)if cl~=true and not OF.util.from_host_effect(data)then return false end
local n=floor(data.n or 0)if G.SPOTS[n]==nil then return false end
local v=ah(n)if floor(data.s or-1)~=v.serial then return false end
local r=floor(data.r or 0)
local rr=v.reels[r]if rr==nil then return false end
local k=floor(data.k or 0)%G.REEL_FACES
if rr.mode=="spin"and type(G.reel_step)=="function"then G.reel_step(rr,J())end
local target
if rr.p0~=nil and data.f~=nil then
local u=floor(G.reel_pos(rr.p0,floor(data.f)))+1
target=u+(k-u)%G.REEL_FACES
if rr.pos>target+1.8 then target=target+G.REEL_FACES end
else
target=rr.pos+(k-rr.pos)%G.REEL_FACES
end
if rr.pressed==nil then G.sound("stop",n)end
rr.target=target
rr.mode="land"rr.landFrom,rr.landAt=rr.pos,J()rr.landFrames=min(30,aq(6,floor(ao(target-rr.pos)/G.SPEED*1.6)))v.stopped=v.stopped+1
return true
end
function G.hear_result(data,cm)if cm~=true and not OF.util.from_host_effect(data)then return false end
local n=floor(data.n or 0)if G.SPOTS[n]==nil then return false end
local v=ah(n)if floor(data.s or-1)~=v.serial then return false end
v.win,v.bet=floor(data.w or 0),floor(data.b or v.bet or 0)v.combo=G.SPOTS[n].kind=="star"and G.PAY_ORDER[floor(data.c or 0)]or nil
v.chain=G.SPOTS[n].kind=="shower"and floor(data.c or 0)or nil
v.resultAt=J()if v.win>v.bet then
v.flash=45
G.wake(n)G.sound(v.win>=v.bet*15 and"big"or"win",n)end
return true
end
function G.hear_swap(data,cn)if cn~=true and not OF.util.from_host_effect(data)then return false end
local n=floor(data.n or 0)if G.SPOTS[n]==nil or G.SPOTS[n].kind~="shower"then return false end
local v=ah(n)if floor(data.s or-1)~=v.serial or v.seed==nil then return false end
v.swap={cell=floor(data.r or 0),dir=floor(data.k or 0),rain=floor(data.a or 0),at=J()}v.play=G.cs_play(v.seed,v.swap.cell,v.swap.dir,v.swap.rain)v.popped=0
if v.swap.dir>0 then G.sound("swap",n)end
G.wake(n)return true
end
function G.cs_frame(v,t)
local bL=v.play
if bL==nil then return{board=v.board}end
local a=G.CS_SWAP_ANIM
if not bL.swapped then
if bL.back and bL.other~=nil then
local u=t<a and t/a or(t<2*a and 2-t/a or 0)return{board=bL.start,slide={bL.cell,bL.other,u}}end
return{board=bL.start}end
if t<a then return{board=bL.start,slide={bL.cell,bL.other,t/a}}end
t=t-a
local a7=0
for i,st in ipairs(bL.steps)do
if t<G.CS_BURST then
return{board=st.before,burst=st.burst,pop=t/G.CS_BURST,step=i,paid=a7,mult=st.mult}end
t=t-G.CS_BURST
a7=a7+st.pay
if t<G.CS_FALL then
return{board=st.after,drop=st.drop,fall=1-t/G.CS_FALL,step=i,paid=a7,mult=st.mult}end
t=t-G.CS_FALL
end
local co=bL.steps[#bL.steps]return{board=co~=nil and co.after or bL.swappedBoard,step=#bL.steps,paid=a7,done=true}end
G.SOUNDS={pull={file="sound/of_rl_pull.ogg",gain=0.9,fallback="SOUND_GENERAL_OPEN_CHEST"},spin={file="sound/of_rl_spin.ogg",gain=0.7,fallback="SOUND_MENU_CHANGE_SELECT"},stop={file="sound/of_rl_stop.ogg",gain=0.9,fallback="SOUND_GENERAL_BOX_LANDING"},win={file="sound/of_rl_win.ogg",gain=0.9,fallback="SOUND_GENERAL_COIN"},big={file="sound/of_rl_big.ogg",gain=1.0,fallback="SOUND_GENERAL_COLLECT_1UP"},burst={file="sound/of_rl_burst.ogg",gain=0.8,fallback="SOUND_GENERAL_COIN"},swap={file="sound/of_rl_swap.ogg",gain=0.6,fallback="SOUND_MENU_MESSAGE_NEXT_PAGE"},fall={file="sound/of_rl_fall.ogg",gain=0.7,fallback="SOUND_GENERAL_COIN_SPURT"},}G.heard={}
function G.sound(name,n)
local row=G.SOUNDS[name]
local M=G.machines()
local dM=M~=nil and M[n]or nil
if row==nil or dM==nil or not OF.util.asks(OF.cabinet,"play_at")then return false end
local x,y,z=G.local_world(dM,0,140,G.FRONT)
local ok=OF.cabinet.play_at(row,x,y,z,nil)if ok then
G.heard[#G.heard+1]={name=name,n=n,at=J()}if#G.heard>24 then table.remove(G.heard,1)end
end
return ok
end
G.MODEL={}
function G.model(geo)if G.MODEL[geo]==nil then G.MODEL[geo]=at_load("smlua_model_util_get_id",geo)or false end
return G.MODEL[geo]or nil
end
G.GEO={cab="of_rl_cab_geo",star="of_rl_top_star_geo",shower="of_rl_top_shower_geo",reel="of_rl_reel_geo",lever="of_rl_lever_geo"}G.COL="of_rl_cab_col"
local function cc(o)if o==nil then return end
OF.util.optional("obj_scale",nil,o,1/G.K)o.oInteractType=0
o.oIntangibleTimer=-1
o.oDrawingDistance=12000
o.oCollisionDistance=600
o.collisionData=at_load("smlua_collision_util_get",G.COL)end
G.SOLID_NEAR=700
G.BHV=at_load("hook_behavior",nil,OBJ_LIST_SURFACE or 9,false,cc,nil,"of slot machine")if G.BHV~=nil and type(OF.cabinet)=="table"and type(OF.cabinet.solid_kind)=="function"then
OF.cabinet.solid_kind(G.BHV,G.SOLID_NEAR,G.COL,nil,1/G.K)end
local function ax(o)return o==nil or o.activeFlags==0 end
local function aR(o)if o~=nil then OF.util.drop_own(o)end end
local function piece(geo,bhv,x,y,z,yaw)
local id=G.model(geo)if id==nil or not OF.util.asks(OF.slots,"spawn_non_sync")then return nil end
local o=OF.slots.spawn_non_sync(bhv or id_bhvStaticObject,id,x,y,z,nil)if o~=nil and bhv==G.BHV and OF.util.asks(OF.cabinet,"solid_dirty")then OF.cabinet.solid_dirty()end
if o~=nil then
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw or 0,0,0
o.oMoveAngleYaw=yaw or 0
o.oDrawingDistance=12000
OF.util.optional("obj_scale",nil,o,1/G.K)end
return o
end
local function aV(o,cJ,yaw,cK)if ax(o)then return end
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=cJ%0x10000,yaw%0x10000,(cK or 0)%0x10000
if o.header~=nil and o.header.gfx~=nil then
OF.util.optional("vec3s_set",nil,o.header.gfx.angle,o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll)end
end
local function dr(o,x,y,z)if ax(o)then return end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
if o.header~=nil and o.header.gfx~=nil then
OF.util.optional("vec3f_set",nil,o.header.gfx.pos,x,y,z)end
end
local function bG(o,k)if ax(o)then return end
OF.util.optional("obj_scale",nil,o,k/G.K)end
G.parts=G.parts or{}
local function ay(rr,t)if rr.mode=="spin"then
rr.pos=G.reel_pos(rr.p0,t-rr.t0)if rr.pressed~=nil then
local cW=rr.pressAim
if rr.pos>cW then rr.pos=cW end
end
elseif rr.mode=="land"then
local f=(t-rr.landAt)/rr.landFrames
if f>=1 then
rr.pos=rr.target%G.REEL_FACES
rr.mode,rr.bounce="rest",6
else
local e=1-(1-f)*(1-f)rr.pos=rr.landFrom+(rr.target-rr.landFrom)*e
end
elseif rr.mode=="rest"and(rr.bounce or 0)>0 then
rr.bounce=rr.bounce-1
end
local cX=0
if rr.mode=="rest"and(rr.bounce or 0)>0 then cX=bV(rr.bounce/6*pi)*0.06 end
return rr.pos+cX
end
G.reel_step=ay
G.LOOK_EVERY=15
G.hot=G.hot or{}G.lookAt=-100
function G.wake(n)if n~=nil then G.hot[n]=true end end
local function a8(n,mc,t,cp,dc,br)
local ap=G.parts[n]if ap==nil then
ap={reels={}}G.parts[n]=ap
br=true
end
local near=cp==nil or((cp.x-mc.x)^2+(cp.z-mc.z)^2)<G.NEAR*G.NEAR
if br or near then
if not dc and ax(ap.cab)then ap.cab=piece(G.GEO.cab,G.BHV,mc.x,mc.y,mc.z,mc.yaw)end
if ax(ap.top)then
ap.top=piece(G.GEO[mc.kind],nil,mc.x,mc.y,mc.z,mc.yaw)ap.topK=1
end
end
local v=G.view[n]or ah(n)
local k=1
if v.flash>0 then
v.flash=v.flash-1
if v.flash>0 then k=1+0.06*ao(bV(v.flash/45*pi*4))end
end
if k~=ap.topK and not ax(ap.top)then
bG(ap.top,k)ap.topK=k
end
G.hot[n]=(near or v.flash>0)or nil
if mc.kind=="star"then
if near then
ap.pitch=ap.pitch or{}for r=1,3 do
local rr=v.reels[r]
local dN=ay(rr,t)if ap.reels[r]==nil or(br and ax(ap.reels[r]))then
local x,y,z=G.local_world(mc,G.REEL_X[r],G.REEL_Y,G.REEL_Z)ap.reels[r]=piece(G.GEO.reel,nil,x,y,z,mc.yaw)ap.pitch[r]=nil
end
local bs=floor(G.PITCH_SIGN*dN*0x10000/G.REEL_FACES)if bs~=ap.pitch[r]then
aV(ap.reels[r],bs,mc.yaw,0)ap.pitch[r]=bs
end
end
if ap.lever==nil or(br and ax(ap.lever))then
local x,y,z=G.local_world(mc,G.LEVER[1],G.LEVER[2],G.LEVER[3])ap.lever=piece(G.GEO.lever,nil,x,y,z,mc.yaw)ap.tip=nil
end
local aY=v.startedAt~=nil and(t-v.startedAt)or 99
local cq=0
if aY<6 then cq=aY/6 elseif aY<26 then cq=1-(aY-6)/20 end
local bQ=floor(cq*0x2400)if bQ~=ap.tip then
aV(ap.lever,bQ,mc.yaw,0)ap.tip=bQ
end
ap.near=true
else
for r=1,3 do
local rr=v.reels[r]if rr.mode~="rest"or(rr.bounce or 0)>0 then ay(rr,t)end
end
if ap.near then
for r=1,3 do
aR(ap.reels[r])ap.reels[r]=nil
end
aR(ap.lever)ap.lever=nil
ap.near,ap.pitch,ap.tip=nil,nil,nil
end
end
else
if v.play~=nil and v.swap~=nil then
local f=G.cs_frame(v,t-v.swap.at)
local step=f.step or 0
if f.burst~=nil and step>(v.popped or 0)then
v.popped=step
G.sound("burst",n)end
if not f.done then G.hot[n]=true end
end
end
end
function G.draw()
local M=G.machines()if M==nil then
if next(G.parts)~=nil then G.sweep()end
return false
end
if OF.util.asks(OF.cabinet,"prefetch")then OF.cabinet.prefetch(G.SOUNDS)end
local t=J()
local cY=gLakituState~=nil and gLakituState.pos or nil
local cr=P~=nil and P.palace
if t-G.lookAt>=G.LOOK_EVERY or t<G.lookAt then
G.lookAt=t
for n,ej in pairs(M)do a8(n,ej,t,cY,cr,true)end
else
for n in pairs(G.hot)do
local dO=M[n]if dO~=nil then a8(n,dO,t,cY,cr,false)else G.hot[n]=nil end
end
end
G.lights(t)G.hold_camera()return true
end
G.CAM={back=330,up=320,look=150}
local aB=false
local function ab(v,x,y,z)if v~=nil then v.x,v.y,v.z=x,y,z end end
function G.release_camera()if aB then
aB=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam("reels")end
OF.util.optional("skip_camera_interpolation",nil)end
end
function G.hold_camera()
local s=gLakituState
local my=type(G.me)=="function"and G.me()or nil
local M=my~=nil and G.machines()or nil
local dd=M~=nil and M[my.n]or nil
if s==nil or s.pos==nil or dd==nil then return G.release_camera()end
if not aB and OF.util.asks(OF.util,"lend_free_cam")then
OF.util.lend_free_cam("reels")aB=true
OF.util.optional("skip_camera_interpolation",nil)end
local de,py,pz=G.local_world(dd,0,G.CAM.up,G.STAND+G.CAM.back)
local fx,df,fz=G.local_world(dd,0,G.CAM.look,0)ab(s.pos,de,py,pz)ab(s.curPos,de,py,pz)ab(s.goalPos,de,py,pz)ab(s.focus,fx,df,fz)ab(s.curFocus,fx,df,fz)ab(s.goalFocus,fx,df,fz)s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
end
function G.sweep()for _,dP in pairs(G.parts)do
if not dP.hallBody then aR(dP.cab)end
aR(dP.top)for _,o in pairs(dP.reels or{})do aR(o)end
aR(dP.lever)end
G.parts={}return true
end
function G.hall_placer(row)if row==nil or G.SPOTS[row.n or 0]==nil then return nil end
local yaw=math.floor((row.yaw or 0)*0x10000/360+0.5)%0x10000
local o=piece(G.GEO.cab,G.BHV,row.x,row.y or 0,row.z,yaw)if o~=nil then
local ek=G.parts[row.n]or{reels={}}ek.cab,ek.hallBody=o,true
G.parts[row.n]=ek
end
return o
end
if ag()and type(OF.palace.placer)=="function"then OF.palace.placer("slot",G.hall_placer)end
G.LIGHTS={{dl="of_rl_cab_shape_bulbs",axis="s",step=64,every=6},{dl="of_rl_cab_shape_neon",axis="t",step=2,every=1},{dl="of_rl_topc_shape_swirl",axis="t",step=-2,every=1},}G.lightCmds=G.lightCmds or{}G.lightWrites=0
local cs=128
function G.lights(t)
local b5,bH=rawget(_G,"gfx_get_from_name"),rawget(_G,"gfx_get_command")
local cZ=rawget(_G,"gfx_set_command")if b5==nil or bH==nil or cZ==nil then return false end
for i,L in ipairs(G.LIGHTS)do
local cmd=G.lightCmds[i]if cmd==nil then
local ok,dQ=pcall(b5,L.dl)if ok and dQ~=nil then
local dR,c=pcall(bH,dQ,0)if dR and c~=nil then cmd=c end
end
G.lightCmds[i]=cmd or false
end
if cmd then
local off=(floor(t/L.every)*L.step)%cs
local s0,dg=0,0
if L.axis=="s"then s0=off else dg=off end
if L.last~=off then
pcall(cZ,cmd,"gsDPSetTileSize(%i, %i, %i, %i, %i)",0,s0,dg,s0+124,dg+124)L.last=off
G.lightWrites=G.lightWrites+1
end
end
end
return true
end
G.ACT=type(OF.cabinet)=="table"and type(OF.cabinet.new_action)=="function"and OF.cabinet.new_action()or at_load("allocate_mario_action",(ACT_GROUP_AUTOMATIC or 0)|(ACT_FLAG_STATIONARY or 0))if G.ACT~=nil and type(OF.cabinet)=="table"and type(OF.cabinet.register)=="function"then
OF.cabinet.register({key="slots",act=G.ACT,name="Slot machine"})end
local me=nil
G.me=function()return me end
local function aM(data)data.ofp=G.PACKET_ASK
if OF.util.is_host()then return G.hear_ask(data,0)end
return OF.util.send_to_host(data)end
G.ask=aM
function G.machine_in_reach(m)if m==nil or G.ACT==nil or aE(0)then return nil end
local M=G.machines()if M==nil then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0x2000)then return nil end
if OF.util.action_group(m.action or 0)==OF.util.action_group(ACT_GROUP_AUTOMATIC or 0)then return nil end
if m.heldObj~=nil then return nil end
if OF.forge~=nil and OF.forge.open==true then return nil end
local best,dS=nil,G.REACH*G.REACH
for n,dT in pairs(M)do
local el,eo,ep=G.front_of(dT)if ao(m.pos.y-eo)<120 and G.seat_of(n)==nil then
local d=(m.pos.x-el)^2+(m.pos.z-ep)^2
if d<dS then best,dS=dT,d end
end
end
return best
end
local function bR(m)if m==nil or G.ACT==nil or OF.act.of(m)~=G.ACT then return end
local ct=OF.cabinet
if ct~=nil and type(ct.let)=="function"then
ct.let(set_mario_action,m,ACT_IDLE or 0x0C400201,0)else
set_mario_action(m,ACT_IDLE or 0x0C400201,0)end
end
function G.stakes_of(kind)return kind=="shower"and G.CS_STAKES or G.STAKES end
function G.start(m,cu)me={n=cu.n,kind=cu.kind,from={x=m.pos.x,z=m.pos.z},ease=0,stake=G.stakes_of(cu.kind)[1],idle=0,at=J(),openAt=0,cur=G.cs_idx(3,3),grab=false}set_mario_action(m,G.ACT,cu.n)aM({k="sit",n=cu.n})return true
end
function G.stop(m,why)if me==nil then return false end
local n=me.n
me=nil
bR(m)G.release_camera()aM({k="leave",n=n})G.lastStop=why
return true
end
local function bt()
local dU=gNetworkPlayers[0]return dU~=nil and dU.globalIndex or 0
end
function G.next_reel(v)for r=1,3 do
local rr=v.reels[r]if rr~=nil and rr.mode=="spin"and rr.pressed==nil then return r end
end
return nil
end
function G.may_stop(v,r)
local rr=v.reels[r]if rr==nil or rr.mode~="spin"or rr.pressed~=nil then return false end
local aS=0
for q=1,3 do if v.reels[q].pressed~=nil or v.reels[q].mode~="spin"then aS=aS+1 end end
local c_=G.STOP_EARLIEST[aS+1]return c_~=nil and J()-(v.startedAt or 0)>=c_
end
function G.may_pull(v)for r=1,3 do if v.reels[r].mode~="rest"then return false end end
if v.resultAt~=nil and J()-v.resultAt<G.REST_FRAMES and v.startedAt~=nil
and v.resultAt>=v.startedAt then return false end
return true
end
function G.cs_may_spin(v)if v.seed==nil or v.startedAt==nil then return true end
if v.resultAt==nil or v.resultAt<v.startedAt then return false end
return J()-v.resultAt>=G.REST_FRAMES
end
function G.cs_may_swap(v)return v.seed~=nil and v.swap==nil and v.startedAt~=nil and v.win==nil
and J()-v.startedAt>=G.CS_DROP_FRAMES
end
local function bu(v,r)
local rr=v.reels[r]
local f=J()-(v.startedAt or 0)rr.pressed=f
rr.pressAim=floor(G.reel_pos(rr.p0,f))+1
aM({k="stop",n=me.n,s=v.serial,r=r,f=f})G.sound("stop",me.n)end
function G.mario_frame(m)if m==nil or m.playerIndex~=0 then return false end
local c=m.controller
if c==nil then return false end
local bw=Y_BUTTON or 0x0080
if me==nil then
if G.ACT==nil or not OF.util.has_flag(c.buttonPressed or 0,bw)then return false end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then return false end
local dV=G.machine_in_reach(m)if dV==nil then return false end
if OF.util.asks(OF.input,"take")then OF.input.take(m,bw)end
return G.start(m,dV)end
if OF.act.of(m)~=G.ACT then
local n=me.n
me=nil
G.release_camera()aM({k="leave",n=n})return false
end
local M=G.machines()
local dh=M~=nil and M[me.n]or nil
if dh==nil or aE(0)then return G.stop(m,"gone")end
local cv=G.seat_of(me.n)if cv~=nil and cv~=bt()then
if OF.util.asks(OF.notify,"show")then OF.notify.show("That machine is taken","info",3)end
return G.stop(m,"taken")end
local O=c.buttonPressed or 0
if O~=0 then G.lastPressed=O end
me.idle=me.idle+1
if O~=0 or ao(c.stickX or 0)>20 or ao(c.stickY or 0)>20 then me.idle=0 end
if G.IDLE_FRAMES>0 and me.idle>=G.IDLE_FRAMES then return G.stop(m,"idle")end
if OF.util.has_flag(O,bw)then
if OF.util.asks(OF.input,"take")then OF.input.take(m,bw)end
return G.stop(m,"y")end
local bx=OF.util.has_flag(O,L_JPAD or 0x0200)
local aZ=OF.util.has_flag(O,R_JPAD or 0x0100)
local b6=OF.util.has_flag(O,U_JPAD or 0x0800)
local b7=OF.util.has_flag(O,D_JPAD or 0x0400)
local sx,sy=c.stickX or 0,c.stickY or 0
if(ao(sx)>60 or ao(sy)>60)and not me.stickOut then
me.stickOut=true
if ao(sx)>=ao(sy)then
if sx<0 then bx=true else aZ=true end
else
if sy>0 then b6=true else b7=true end
end
elseif ao(sx)<25 and ao(sy)<25 then
me.stickOut=false
end
local v=ah(me.n)
local a9=me.kind=="shower"and G.cs_may_swap(v)
local cw=me.kind=="shower"and not G.cs_may_spin(v)if(bx or aZ)and not cw and not a9 then
local list=G.stakes_of(me.kind)
local at=1
for i,s in ipairs(list)do if s==me.stake then at=i end end
at=aq(1,min(#list,at+(aZ and 1 or-1)))if list[at]~=me.stake then
me.stake=list[at]
OF.util.optional("play_sound",nil,SOUND_MENU_CHANGE_SELECT,gGlobalSoundSource)end
end
local ba=G.seat_of(me.n)==bt()if me.kind=="star"then
if ba and G.may_pull(v)and OF.util.has_flag(O,A_BUTTON or 0x8000)then
if OF.util.asks(OF.playchips,"chips")and OF.playchips.chips(0)>=me.stake then
aM({k="spin",n=me.n,b=me.stake})else
OF.util.optional("play_sound",nil,SOUND_MENU_CAMERA_BUZZ,gGlobalSoundSource)end
elseif OF.util.has_flag(O,A_BUTTON or 0x8000)then
local r=G.next_reel(v)if r~=nil and G.may_stop(v,r)then bu(v,r)end
end
elseif a9 and ba then
local dir=aZ and 1 or(b7 and 2 or(bx and 3 or(b6 and 4 or nil)))if OF.util.has_flag(O,B_BUTTON or 0x4000)then
aM({k="swap",n=me.n,s=v.serial,r=0,f=0})me.grab=false
elseif OF.util.has_flag(O,A_BUTTON or 0x8000)then
me.grab=not me.grab
OF.util.optional("play_sound",nil,me.grab and SOUND_MENU_CLICK_FILE_SELECT or SOUND_MENU_CHANGE_SELECT,gGlobalSoundSource)elseif dir~=nil then
local j=G.cs_partner(me.cur,dir)if j~=nil and me.grab then
aM({k="swap",n=me.n,s=v.serial,r=me.cur,f=dir})me.grab=false
me.cur=j
elseif j~=nil then
me.cur=j
OF.util.optional("play_sound",nil,SOUND_MENU_CHANGE_SELECT,gGlobalSoundSource)end
end
elseif ba and not cw and OF.util.has_flag(O,A_BUTTON or 0x8000)then
me.grab=false
if OF.util.asks(OF.playchips,"chips")and OF.playchips.chips(0)>=me.stake then
aM({k="spin",n=me.n,b=me.stake})else
OF.util.optional("play_sound",nil,SOUND_MENU_CAMERA_BUZZ,gGlobalSoundSource)end
end
local eq,er,es=G.local_world(dh,0,0,G.STAND)me.ease=min(1,me.ease+0.2)m.pos.x=me.from.x+(eq-me.from.x)*me.ease
m.pos.z=me.from.z+(es-me.from.z)*me.ease
m.pos.y=er
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
local face=(dh.yaw+0x8000)%0x10000
m.faceAngle.x,m.faceAngle.z=0,0
m.faceAngle.y=face>=0x8000 and face-0x10000 or face
m.actionArg=me.n
if OF.util.asks(OF.input,"take")then
for _,b in ipairs({A_BUTTON,B_BUTTON,L_TRIG,R_TRIG,Z_TRIG,X_BUTTON})do
if b~=nil then OF.input.take(m,b)end
end
if me~=nil and me.kind=="shower"and G.cs_may_swap(ah(me.n))and OF.util.asks(OF.input,"hold_dpad")then
OF.input.hold_dpad("reels",true)end
end
if OF.util.asks(OF.input,"lock_movement")then OF.input.lock_movement(m)end
c.stickX,c.stickY,c.stickMag=0,0,0
return true
end
local function bb(m)if m==nil then return 0 end
if m.playerIndex~=0 then
local M=G.machines()
local di=M~=nil and M[m.actionArg or 0]or nil
if di~=nil then
local et,eu,ev=G.local_world(di,0,0,G.STAND)m.pos.x,m.pos.y,m.pos.z=et,eu,ev
local face=(di.yaw+0x8000)%0x10000
m.faceAngle.y=face>=0x8000 and face-0x10000 or face
end
m.vel.x,m.vel.y,m.vel.z=0,0,0
end
OF.util.optional("set_mario_animation",nil,m,CHAR_ANIM_FIRST_PERSON or CHAR_ANIM_IDLE_HEAD_CENTER or 0)
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil then
local bn=o.header.gfx
bn.pos.x,bn.pos.y,bn.pos.z=m.pos.x,m.pos.y,m.pos.z
bn.angle.x,bn.angle.y,bn.angle.z=0,m.faceAngle.y,0
end
return 0
end
G.act_slot=bb
if G.ACT~=nil then at_load("hook_mario_action",G.ACT,{every_frame=bb})end
function G.geometry_allowed(m)if m==nil or G.ACT==nil then return nil end
if OF.act.of(m)==G.ACT then return false end
return nil
end
at_load("hook_event",HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,G.geometry_allowed)if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET_ASK,{fields={k="str",n="int",b="int?",s="int?",r="int?",f="int?"}},
function(data)G.hear_ask(data,nil)end)
OF.packet_kind(G.PACKET_SPIN,{fields={n="int",s="int",b="int",p="str",a="int?",q="str?"}},G.hear_spin)
OF.packet_kind(G.PACKET_STOP,{fields={n="int",s="int",r="int",k="int",a="int",f="int"}},G.hear_stop)
OF.packet_kind(G.PACKET_RESULT,{fields={n="int",s="int",w="int",b="int",c="int"}},G.hear_result)
OF.packet_kind(G.PACKET_SWAP,{fields={n="int",s="int",r="int",k="int",a="int"}},G.hear_swap)end
G.HUD_TOP=0.25
G.TONE={paper={250,246,232},line={255,40,50},track={40,44,60},dab={196,34,52}}
local bI={}
function G.sym_tex(name)
local kept=bI[name]if kept==nil then
kept=false
if get_texture_info~=nil then
local ok,bS=pcall(get_texture_info,name)if ok and bS~=nil and(bS.width or 0)>0 then kept=bS end
end
bI[name]=kept
end
return kept or nil
end
local function aW(H,name,x,y,size,t0,t1,b8)t0,t1=t0 or 0,t1 or 1
if t1-t0<=0.001 then return end
local layers=G.SPRITES[name]if layers==nil or type(djui_hud_render_texture_tile)~="function"then
H.rect(x+size*0.2,y+size*(0.2+0.6*t0),size*0.6,size*0.6*(t1-t0),"gold",b8 or 255)return
end
for _,L in ipairs(layers)do
local bz=G.sym_tex(L[1])
local c0,aX,dW,bJ=L[5],L[6],L[7],L[8]
local v0,v1=aq(t0,aX),min(t1,bJ)if bz~=nil and v1-v0>0.001 then
local w,h=bz.width,bz.height
local cx=floor((v0-aX)/(bJ-aX)*h+0.5)
local dX=floor((v1-aX)/(bJ-aX)*h+0.5)
local cL=aq(1,dX-cx)
local ew,ex=(dW-c0)*size,(bJ-aX)*size*cL/h
djui_hud_set_color(L[9],L[10],L[11],floor(b8 or 255))djui_hud_render_texture_tile(bz,x+c0*size,y+(aX+(cx/h)*(bJ-aX))*size,ew*cL/(w*w),ex/cL,0,cx,w,cL)end
end
end
G.draw_sym=aW
local function ai(H,c1,x,y,aj,rows,a_)
local half=(rows-1)/2
H.rect(x,y,aj,aj*rows,G.TONE.paper,a_)
local base=floor(c1)for j=-math.ceil(half)-1,math.ceil(half)+1 do
local k=base+j
local top=half-(k-c1)
local dj,dl=0,1
if top<0 then dj=-top end
if top+1>rows then dl=rows-top end
if dl>dj then aW(H,G.symbol(k),x,y+top*aj,aj,dj,dl,a_)end
end
H.rect(x,y,aj,floor(aj*0.3),"shade",floor(a_*0.3))H.rect(x,y+aj*rows-floor(aj*0.3),aj,floor(aj*0.3),"shade",floor(a_*0.3))end
G.reel_window=ai
G.STOP_GLYPH={"jump","jump","jump"}
local function bA(H,ey,dY,v,a)
local ak=floor(dY*0.12)
local cy,pad,bT=12,16,46
local ww=3*ak+2*cy
local w,h=ww+2*pad,bT+3*ak+74
local x,y=floor((ey-w)/2),floor(dY*G.HUD_TOP)H.plate(x,y,w,h,{strip="accent",alpha=a/255})H.text_mid(OF.lang.t(G.KIND_NAME.star),x+pad,y+bT/2,"heading","accent",a,"left")
local cM=y+bT
for r=1,3 do
local rr=v.reels[r]
local cz=rr.pos or 0
if rr.mode=="rest"and(rr.bounce or 0)>0 then cz=cz+bV(rr.bounce/6*pi)*0.06 end
ai(H,cz,x+pad+(r-1)*(ak+cy),cM,ak,3,a)end
H.rect(x+4,cM+floor(ak*1.5)-2,w-8,4,G.TONE.line,a)
local t=J()for r=1,3 do
local dZ=x+pad+(r-1)*(ak+cy)
local a0=me~=nil and G.next_reel(v)==r and G.may_stop(v,r)
local cN=a0 and floor(t/8)%2==0
H.plate(dZ,cM+3*ak+12,ak,46,{lit=a0,strip=a0 and"accent"or nil,alpha=a/255})
local gs=cN and 28 or 26
local gw=type(H.glyph_width)=="function"and(H.glyph_width(G.STOP_GLYPH[r],gs)or gs)or gs
local gx=dZ+floor((ak-gw)/2)if type(H.glyph)=="function"then
H.glyph(G.STOP_GLYPH[r],gx,cM+3*ak+35-floor(gs/2),gs,a0 and a or floor(a*0.45))end
end
return x,y,w,h
end
local function bB(H,x,y,w,a)
local row,s=36,28
local h=46+#G.PAY_ORDER*row+136
H.plate(x,y,w,h,{strip="gold",alpha=a/255})H.text_mid(OF.lang.t("Pays"),x+16,y+23,"heading","accent",a,"left")for i,name in ipairs(G.PAY_ORDER)do
local ry=y+46+(i-1)*row
if name=="mixed"then
aW(H,"coin",x+16,ry,s,0,1,a)aW(H,"red",x+16+s+2,ry,s,0,1,a)aW(H,"blue",x+16+2*(s+2),ry,s,0,1,a)else
for k=0,2 do aW(H,name,x+16+k*(s+2),ry,s,0,1,a)end
end
H.text_mid("x"..G.PAYS[name],x+w-16,ry+s/2,"body","gold",a,"right")end
local fy=y+46+#G.PAY_ORDER*row+14
H.text_mid(OF.lang.t("Each pull draws its prize"),x+16,fy,"body","ink",a,"left")H.text_mid(OF.lang.t("A good stop catches it"),x+16,fy+26,"body","ink",a,"left")H.text_mid(OF.lang.fill("Perfect stops: @ in 100 back",tostring(G.RETURN_PERFECT)),x+16,fy+56,"body","mute",a,"left")H.text_mid(OF.lang.fill("At random: @ in 100 back",tostring(G.RETURN_RANDOM)),x+16,fy+82,"body","mute",a,"left")return h
end
local function aC(H,x,y,w,a)
local row,s_=36,28
local h=46+26+#G.CS_KINDS*row+150
H.plate(x,y,w,h,{strip="gold",alpha=a/255})H.text_mid(OF.lang.t("Pays"),x+16,y+23,"heading","accent",a,"left")
local cA={x+w-136,x+w-86,x+w-36}for k,n in ipairs({"3","4","5"})do H.text_mid(n,cA[k],y+56,"body","mute",a,"center")end
for i=#G.CS_KINDS,1,-1 do
local name=G.CS_KINDS[i]
local d_=y+72+(#G.CS_KINDS-i)*row
aW(H,name,x+16,d_,s_,0,1,a)for k=1,3 do H.text_mid(tostring(G.CS_PAYS[name][k]),cA[k],d_+s_/2,"body","gold",a,"center")end
end
local cO=y+72+#G.CS_KINDS*row+14
H.text_mid(OF.lang.fill("For every @ chips staked",tostring(G.CS_UNIT)),x+16,cO,"body","ink",a,"left")H.text_mid(OF.lang.t("Chain: x1, x2, then x3"),x+16,cO+26,"body","ink",a,"left")H.text_mid(OF.lang.fill("Best swap: @ in 100 back",tostring(G.RETURN_CS_BEST)),x+16,cO+56,"body","mute",a,"left")H.text_mid(OF.lang.fill("A match at random: @ in 100",tostring(G.RETURN_CS_RANDOM)),x+16,cO+82,"body","mute",a,"left")return h
end
local function bk(H,x,y,w,v,a)
local h=262
H.plate(x,y,w,h,{strip="accent",alpha=a/255})
local chips=OF.playchips~=nil and type(OF.playchips.chips)=="function"and OF.playchips.chips(0)or 0
H.text_mid(OF.lang.t("Play chips"),x+16,y+23,"heading","accent",a,"left")H.text_mid(tostring(chips),x+w-16,y+23,"heading","ink",a,"right")H.text_mid(OF.lang.t("Stake"),x+16,y+62,"body","ink2",a,"left")
local c2=8
local list=G.stakes_of(me~=nil and me.kind or"star")
local cB=floor((w-32-(#list-1)*c2)/#list)
local cP=x+16
local mine=me~=nil and me.stake or list[1]for _,s in ipairs(list)do
local on=s==mine
H.plate(cP,y+80,cB,36,{lit=on,strip=on and"accent"or nil,alpha=a/255})H.text_mid(tostring(s),cP+cB/2,y+98,"body",on and"accent"or"mute",a,"center")cP=cP+cB+c2
end
if type(H.glyph)=="function"then
H.glyph("dpadleft",x+16,y+128,24,a)H.glyph("dpadright",x+46,y+128,24,a)end
H.text_mid(OF.lang.t("change the stake"),x+80,y+140,"body","mute",a,"left")
local word,cC,bK=nil,"mute",false
if v.win~=nil then
if v.win>(v.bet or 0)then
word,cC,bK=OF.lang.fill("Win @",tostring(v.win)),"good",true
elseif v.win>0 then
word=OF.lang.fill("Back @",tostring(v.win))else
word=OF.lang.t("No win")end
end
if word~=nil then
local b9=bK and v.flash>0 and floor(v.flash/5)%2==0
H.plate(x+12,y+176,w-24,66,{lit=bK,strip=bK and(b9 and"accent"or"good")or nil,alpha=a/255})H.text_mid(word,x+w/2,y+209,bK and"title"or"body",b9 and"accent"or cC,a,"center")end
return h
end
local function ae(H,x,y,c,v,a,cursor,bU)
local C,dm=G.CS_COLS,G.CS_ROWS
local t=J()H.rect(x-4,y-4,C*c+8,dm*c+8,G.TONE.track,a)for i=1,C*dm do
local col,row=G.cs_cr(i)
local cQ=((col+row)%2==0)and{52,58,96}or{44,50,84}H.rect(x+(col-1)*c,y+(row-1)*c,c,c,cQ,a)end
if v.board==nil then return dm*c end
local f=v.swap~=nil and G.cs_frame(v,t-v.swap.at)or{board=v.board}
local bd=0
if v.swap==nil and v.startedAt~=nil then
bd=aq(0,1-(t-v.startedAt)/G.CS_DROP_FRAMES)end
local az,bf,bg=nil,nil,0
if f.slide~=nil then az,bf,bg=f.slide[1],f.slide[2],f.slide[3]end
for i=1,C*dm do
local k=f.board[i]
local name=k~=nil and G.CS_KINDS[k]or nil
if name~=nil then
local col,row=G.cs_cr(i)
local px,py=x+(col-1)*c,y+(row-1)*c
local d0=a
local size=c
if bd>0 then py=py-bd*(dm+1)*c*(1+(dm-row)*0.15)end
if f.drop~=nil and(f.drop[i]or 0)>0 then py=py-f.drop[i]*c*f.fall end
if az~=nil and(i==az or i==bf)then
local o=i==az and bf or az
local oc,dn=G.cs_cr(o)px=px+((oc-col)*c)*bg
py=py+((dn-row)*c)*bg
end
if f.burst~=nil and f.burst[i]then
local u=f.pop or 0
H.rect(px+2,py+2,c-4,c-4,{255,250,220},floor(a*0.6*(1-u)))size=c*(1+0.35*u)d0=floor(a*(1-u))end
local ss=size*0.84
local d1,cD=px+(c-size)/2+size*0.08,py+(c-size)/2+size*0.08
local d2=cD<y and(y-cD)/ss or 0
if d2<1 then aW(H,name,d1,cD,ss,d2,1,d0)end
end
end
if cursor~=nil then
local col,row=G.cs_cr(cursor)
local cR,py=x+(col-1)*c,y+(row-1)*c
local cS=floor(t/8)%2==0
local bh=bU and G.TONE.line or{255,214,60}
local th=bU and 5 or(cS and 4 or 3)H.rect(cR,py,c,th,bh,a)H.rect(cR,py+c-th,c,th,bh,a)H.rect(cR,py,th,c,bh,a)H.rect(cR+c-th,py,th,c,bh,a)if bU then
for d=1,4 do
local j=G.cs_partner(cursor,d)if j~=nil then
local jc,jr=G.cs_cr(j)H.rect(x+(jc-1)*c+c/2-4,y+(jr-1)*c+c/2-4,8,8,bh,floor(a*0.8))end
end
end
end
return dm*c
end
G.shower_board=ae
local function bi(H,ez,d3,v,a)
local c=aq(floor(d3*0.07),56)
local pad,bC=16,46
local w=G.CS_COLS*c+2*pad
local h=bC+G.CS_ROWS*c+16+60
local x,y=floor((ez-w)/2),floor(d3*G.HUD_TOP)H.plate(x,y,w,h,{strip="accent",alpha=a/255})H.text_mid(OF.lang.t(G.KIND_NAME.shower),x+pad,y+bC/2,"heading","accent",a,"left")
local aH=me~=nil and G.cs_may_swap(v)
local gh=ae(H,x+pad,y+bC,c,v,a,aH and me.cur or nil,aH and me.grab)
local t=J()
local line,bD=nil,"ink"
local f=v.swap~=nil and G.cs_frame(v,t-v.swap.at)or nil
if v.seed==nil then
line=OF.lang.t("Press to drop a board")elseif aH then
local left=aq(0,math.ceil((G.CS_DROP_FRAMES+G.CS_SWAP_FRAMES-(t-v.startedAt))/30))line=OF.lang.fill(me.grab and"Pick a way to swap - @ s"or"Choose a symbol to swap - @ s",tostring(left))elseif f~=nil and f.step~=nil and f.step>0 then
line,bD=OF.lang.fill("Chain @",tostring(f.step)),f.mult~=nil and f.mult>1 and"accent"or"ink"if f.mult~=nil and f.mult>1 then line=line.."  x"..f.mult end
elseif v.play~=nil and v.play.back then
line,bD=OF.lang.t("No match - the swap goes back"),"mute"elseif v.play~=nil and v.swap~=nil and v.swap.dir==0 then
line,bD=OF.lang.t("Played as it lies"),"mute"end
if line~=nil then H.text_mid(line,x+pad,y+bC+gh+30,"body",bD,a,"left")end
return x,y,w,h
end
G.HINTS_STAR={{"jump","Pull"},{"use","Step off"}}G.HINTS_STOP={{"jump","Stop the next reel"},{"use","Step off"}}G.HINTS_SHOWER={{"jump","Drop a board"},{"use","Step off"}}G.HINTS_SWAP={{"move","Cursor"},{"jump","Take hold"},{"attack","No swap"},{"use","Step off"}}G.overlayLog={}
function G.overlay()if me==nil then return false end
local H=OF.hud
if H==nil or type(H.plate)~="function"or OF.util.menu_has_screen()then return false end
local sw,sh=H.screen()me.openAt=(me.openAt or 0)+1
local a=floor(255*min(1,me.openAt/8))
local v=ah(me.n)
local x0,y0,w0
if me.kind=="star"then x0,y0,w0=bA(H,sw,sh,v,a)else x0,y0,w0=bi(H,sw,sh,v,a)end
local aI=min(floor(sh*0.34),x0-2*H.MARGIN)if aI>=240 then
if me.kind=="star"then bB(H,x0-H.MARGIN-aI,y0,aI,a)else aC(H,x0-H.MARGIN-aI,y0,aI,a)end
bk(H,x0+w0+H.MARGIN,y0,aI,v,a)end
local ca={}
local list=G.HINTS_STAR
if me.kind=="star"and G.next_reel(v)~=nil then list=G.HINTS_STOP end
if me.kind=="shower"then list=G.cs_may_swap(v)and G.HINTS_SWAP or G.HINTS_SHOWER end
for i,row in ipairs(list)do
ca[i]={row[1],OF.lang.t(row[2])}end
if type(H.hints)=="function"then H.hints(ca)end
local bj=G.overlayLog
bj.x0,bj.y0,bj.w0,bj.side,bj.kind,bj.sw,bj.sh=x0,y0,w0,aI,me.kind,sw,sh
return true
end
function G.watch_overlay()if me~=nil then return false end
local H=OF.hud
if H==nil or type(H.plate)~="function"or OF.util.menu_has_screen()then return false end
local m=gMarioStates[0]
local M=G.machines()if m==nil or M==nil then return false end
local best,d4=nil,G.WATCH_NEAR*G.WATCH_NEAR
for n,dp in pairs(M)do
local d5=G.seat_of(n)if d5~=nil and d5~=bt()then
local d=(dp.x-m.pos.x)^2+(dp.z-m.pos.z)^2
if d<d4 then best,d4=dp,d end
end
end
G.watched=best~=nil and best.n or nil
if best==nil then return false end
local d6,dq=H.screen()
local v=ah(best.n)
local d7=OF.util.local_from_global(G.seat_of(best.n)or 0)
local cT=d7~=nil and gNetworkPlayers[d7]or nil
local pad=12
local x
local y=floor(dq*0.26)if best.kind=="star"then
local aT=floor(dq*0.07)
local w=3*aT+2*8+2*pad
x=d6-H.MARGIN-w
local h=44+3*aT+pad+((v.win~=nil and v.win>(v.bet or 0))and 44 or 0)H.plate(x,y,w,h,{strip="accent"})if cT~=nil and type(H.name)=="function"then H.name(cT.name or"?",x+pad,y+10,"body",nil,255,"left",w-2*pad)end
for r=1,3 do ai(H,v.reels[r].pos or 0,x+pad+(r-1)*(aT+8),y+44,aT,3,255)end
H.rect(x+4,y+44+floor(aT*1.5)-2,w-8,4,G.TONE.line,255)if v.win~=nil and v.win>(v.bet or 0)then
H.text_mid(OF.lang.fill("Win @",tostring(v.win)),x+w/2,y+44+3*aT+26,"body","good",255,"center")end
else
local c=floor(dq*0.035)
local w=G.CS_COLS*c+2*pad
x=d6-H.MARGIN-w
local won=v.win~=nil and v.win>(v.bet or 0)H.plate(x,y,w,44+G.CS_ROWS*c+pad+8+(won and 40 or 0),{strip="accent"})if cT~=nil and type(H.name)=="function"then H.name(cT.name or"?",x+pad,y+10,"body",nil,255,"left",w-2*pad)end
ae(H,x+pad,y+48,c,v,255,nil,false)if won then
H.text_mid(OF.lang.fill("Win @",tostring(v.win)),x+w/2,y+48+G.CS_ROWS*c+28,"body","good",255,"center")end
end
return true
end
function G.use_label(m)if me~=nil then return nil end
local d8=G.machine_in_reach(m)if d8==nil then return nil end
local x,y,z=G.local_world(d8,0,120,G.FRONT+20)return{x=x,y=y,z=z,word="Play"}end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)G.mario_frame(m)end,OF.LOCAL_MARIO)hook_event(HOOK_UPDATE,function()G.host_tick()G.draw()end)if type(OF.cabinet)=="table"and type(OF.cabinet.hud_share)=="function"then OF.cabinet.hud_share(function()if not G.overlay()then G.watch_overlay()end
end)end
function G.forget()G.sweep()
local keep={}for n,v in pairs(G.view)do
local running=false
for r=1,3 do
local rr=v.reels~=nil and v.reels[r]or nil
if rr~=nil and(rr.mode=="spin"or rr.mode=="land")then running=true end
end
if running and v.win==nil then keep[n]=v end
end
G.view=keep
G.lightCmds={}for _,L in ipairs(G.LIGHTS)do L.last=nil end
P,al=nil,nil
me=nil
return true
end
hook_event(HOOK_ON_LEVEL_INIT,function()G.forget()end)
function G.ready()return true
end
