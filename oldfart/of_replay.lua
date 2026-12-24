OF=OF or{}
OF.replay=OF.replay or{}
local G=OF.replay
G.CAP=300
G.END_FRAMES=90
G.LONG_FRAMES=180
G.KILL_FRAMES=80
G.KILL_FRESH=150
G.KILL_LATE=20
G.LEAST=15
G.PACKET_WHO="rpkill"G.PACKET_SKIP="rpskip"G.OPT_END="replay"G.OPT_KILL="killcam"
local N=GRAPH_RENDER_INVISIBLE or 16
local aC=GRAPH_RENDER_HAS_ANIMATION or 32
local cL,cM=0.3,0.3
local cN,cO=0.8,0.3
local ab=MAX_PLAYERS or 16
local al=G.CAP
local dr=al*ab
G.RING_PER_FRAME=24000
G.ring={made=false,job=1,at=nil,filled=0,total=0}do
local aj=G.ring
local bL={}
local function cP(v)
local mt=bL[v]if mt==nil then
mt={__index=function()return v end}bL[v]=mt
end
return mt
end
local aP={}
function aj.array(t,from,to,v,fo)fo=fo or cP(v)setmetatable(t,fo)aP[#aP+1]={t,from,to,v,fo}aj.total=aj.total+(to-from+1)return t
end
function aj.step(n)if aj.made then return true end
local left=n or math.huge
local rawget=rawget
while left>0 do
local dg=aP[aj.job]if dg==nil then break end
local t,v=dg[1],dg[4]
local k=aj.at or dg[2]
local cd=dg[3]if cd-k+1>left then cd=k+left-1 end
for i=k,cd do
if rawget(t,i)==nil then t[i]=v end
end
left=left-(cd-k+1)aj.filled=aj.filled+(cd-k+1)if cd>=dg[3]then
aj.job,aj.at=aj.job+1,nil
else
aj.at=cd+1
end
end
if aP[aj.job]==nil then
for _,gD in ipairs(aP)do setmetatable(gD[1],nil)end
aj.made=true
end
return aj.made
end
G.ring_step=aj.step
function G.ring_made()return aj.made end
function G.ring_unmake()for _,fM in ipairs(aP)do
local t=fM[1]for k in pairs(t)do t[k]=nil end
setmetatable(t,fM[5])end
aj.made,aj.job,aj.at,aj.filled=false,1,nil,0
end
end
local bM,by,bN,aW,aS,ay,P={},{},{},{},{},{},{}
local av,aD={},{}
local bO={}
local cu={}
local aX,aY,aH={},{},{}for _,t in ipairs({aX,aY,aH})do G.ring.array(t,1,dr,0)end
local aI,aZ,bo,bg={},{},{},{}for _,t in ipairs({aI,aZ,bo,bg})do G.ring.array(t,1,dr,0)end
local cm={}for hh=0,ab-1 do cm[hh]=-1 end
G.WPN_SHOT,G.WPN_AIMED=0x10000,0x20000
G.WPN_FP,G.WPN_ADS,G.WPN_FOV=0x40000,0x80000,0x800000
G.bdrawn={}for _,t in ipairs({G.bdrawn,bM,by,bN,aW,aS,ay,P,av,aD,bO})do
G.ring.array(t,1,dr,0)end
local written=0
local bp={}for s=0,ab-1 do bp[s]=0 end
local a_,a3=nil,-1
local function ad(f_,index)return f_*al+(index%al)+1
end
local aJ=-1
local function a4()return OF.util.optional("get_global_timer",0)or 0
end
local function aE()if aJ==a4()then return written-1 end
return written
end
G.index_now=aE
function G.held()if written<al then return written end
return al
end
function G.written()return written
end
function G.size()G.ring.step(nil)return#P
end
function G.empty()written=0
if G.fx~=nil then G.fx.n,G.fx.shownTo=0,nil end
if G.snd~=nil then G.snd.n,G.snd.shownTo=0,nil end
if G.lines~=nil then for _,e in pairs(G.lines)do e.at=-1 end end
for s=0,ab-1 do bp[s]=0 end
a_,a3=nil,-1
if G.forget_props~=nil then G.forget_props()end
G.endedAt,G.heldFrom=nil,nil
end
function G.sample(f0,index)if index<0 or index>=written or index<written-al then return nil end
local k=ad(f0,index)if P[k]~=1 then return nil end
return bM[k],by[k],bN[k],aW[k],aS[k],ay[k],av[k],aD[k]end
local function inside(i)return OF.groups.plays(i)end
local function dD(f1,me)return f1.currLevelNum==me.currLevelNum
and f1.currAreaIndex==me.currAreaIndex
and f1.currActNum==me.currActNum
end
local b4=300
local function cn(m,el)
local cB=el~=nil and el.pos or nil
local dE=el~=nil and el.angle or nil
local x,y,z=m.pos.x,m.pos.y,m.pos.z
if cB~=nil and type(cB.x)=="number"then
local dx,dy,dz=cB.x-x,cB.y-y,cB.z-z
if dx*dx+dy*dy+dz*dz<=b4*b4 then
x,y,z=cB.x,cB.y,cB.z
end
end
if dE~=nil and type(dE.y)=="number"then
return x,y,z,dE.x or 0,dE.y,dE.z or 0
end
return x,y,z,0,m.faceAngle.y,0
end
G.drawn_pose=cn
G.PROP_SLOTS=96
G.FX_SLOTS=48
local a5=G.PROP_SLOTS
local bP=a5+G.FX_SLOTS
local cQ=bP*al
local qx,qy,qz,bQ,aU,a8={},{},{},{},{},{}
local aw,aK,co,R={},{},{},{}
local cR,cS,bR,bh,cT={},{},{},{},{}for _,t in ipairs({R,qx,qy,qz,bQ,aU,a8,aw,co,bh})do G.ring.array(t,1,cQ,0)end
for _,t in ipairs({aK,cR,cS})do G.ring.array(t,1,cQ,1)end
G.ring.array(bR,1,cQ,-1)
local aQ,ax,O={},{},{}G.qown={}do
local first=a5*al+1
G.ring.array(G.qown,first,cQ,0,{__index=function(_,k)if type(k)=="number"and k>=first and k<=cQ then return 0 end
return nil
end})end
G.recordHidden=setmetatable({},{__mode="k"})
local cU={}for s=0,(MAX_PLAYERS or 16)-1 do cU[s]="held:"..s end
local T=0
local function X(p,index)return p*al+(index%al)+1
end
function G.prop_slot(name)
local p=ax[name]if p~=nil then return p end
if T>=G.PROP_SLOTS then return nil end
p=T
T=T+1
ax[name],aQ[p]=p,name
for i=0,al-1 do R[p*al+i+1]=0 end
return p
end
local function cV()for p=0,T-1 do
if aQ[p]~=nil then ax[aQ[p]]=nil end
aQ[p],O[p]=nil,nil
end
for p=a5,bP-1 do
O[p]=nil
for i=0,al-1 do R[p*al+i+1]=0 end
end
T=0
if G.forget_asked~=nil then G.forget_asked()end
end
G.forget_props=cV
G.preSlot=setmetatable({},{__mode="k"})
function G.watch(name,eo,model,fp,now)if type(name)~="string"or eo==nil then return false end
local p=G.prop_slot(name)if p==nil then return false end
if model==nil then model=OF.slots.model_of(eo)end
local was=O[p]O[p]={obj=eo,model=model,alive=fp,now=now==true,pre=now=="pre",preAt=was~=nil and was.preAt or nil}if now=="pre"then G.preSlot[eo]=p end
return true
end
function G.ride(name,eG,model)if eG==nil or not G.recording()then return false end
local p=ax[name]
local w=p~=nil and O[p]or nil
if w~=nil and w.obj==eG then return true end
return G.watch(name,eG,model)end
local function aL(w)
local o=w.obj
if o==nil or o.activeFlags==nil or o.activeFlags==0 then return false end
if w.fx then
if w.sync~=0 then return o.oSyncID==w.sync end
return o.oHomeX==w.hx and o.oHomeY==w.hy and o.oHomeZ==w.hz
end
if w.alive~=nil then
local ok,yes=pcall(w.alive,o)return ok and yes==true
end
return true
end
local bi={}
local function cC(o)
local h=o.header
local g=h~=nil and h.gfx or nil
local d2=g~=nil and g.node or nil
if d2==nil then return nil end
if OF.util.has_flag(tonumber(d2.flags)or 0,N)and not bi[o]and not G.recordHidden[o]then
return nil
end
if not OF.util.has_flag(tonumber(d2.flags)or 0,GRAPH_RENDER_ACTIVE or 1)then return nil end
return g
end
local function ag(p,o,model,index)
local g=cC(o)
local k=X(p,index)if g==nil or type(o.oPosX)~="number"or model==nil then R[k]=0 return end
qx[k],qy[k],qz[k]=o.oPosX,o.oPosY,o.oPosZ
local a=g.angle
if a~=nil and type(a.y)=="number"then
aU[k],bQ[k],a8[k]=a.x or 0,a.y,a.z or 0
else
aU[k],bQ[k],a8[k]=o.oFaceAnglePitch or 0,o.oFaceAngleYaw or 0,o.oFaceAngleRoll or 0
end
aw[k]=tonumber(model)or 0
local s=g.scale
aK[k]=s~=nil and tonumber(s.y)or 1
cR[k]=s~=nil and tonumber(s.x)or aK[k]cS[k]=s~=nil and tonumber(s.z)or aK[k]co[k]=tonumber(o.oAnimState)or 0
local dt=g.animInfo
local fN=dt~=nil and dt.curAnim or nil
if fN~=nil then
bR[k],bh[k],cT[k]=tonumber(dt.animID)or 0,tonumber(dt.animFrame)or 0,fN
else
bR[k],cT[k]=-1,nil
end
R[k]=aw[k]~=0 and 1 or 0
end
local function a0(p,index)
local k=X(p,index)if R[k]==1 then R[k]=2 end
end
local bq={}G.forget_asked=function()bq={}end
function G.token_model(modes,name,o)
local models=modes.tokenModel
local eH=models~=nil and models[name]or nil
local model=eH~=nil and eH.model or nil
if model==nil and modes.tokenBorn~=nil then model=modes.tokenBorn[name]end
if model==nil then
local asked=bq[name]if asked~=nil and asked.obj==o then
model=asked.model
else
model=OF.slots.model_of(o)bq[name]={obj=o,model=model}end
end
return model
end
do
local bI=-1
function G.props_drawn()
local index=written-1
if index<0 or bI==index or aJ~=a4()or not G.recording()then return 0 end
bI=index
local modes=OF.gamemodes
local tokens=modes~=nil and modes.tokens or nil
if type(tokens)~="table"then return 0 end
local moved=0
for name,o in pairs(tokens)do
local p=ax[name]if p~=nil and O[p]==nil and o~=nil and o.activeFlags~=0 then
local k=X(p,index)
local g=o.header~=nil and o.header.gfx or nil
local a=g~=nil and g.angle or nil
if(R[k]==0 and cC(o)~=nil)or(R[k]~=0 and(o.oPosX~=qx[k]or o.oPosY~=qy[k]or o.oPosZ~=qz[k]or(a~=nil and(a.y~=bQ[k]or a.x~=aU[k]or a.z~=a8[k]))))then
ag(p,o,G.token_model(modes,name,o),index)moved=moved+1
end
end
end
return moved
end
end
local function bS(index)for p=0,T-1 do R[X(p,index)]=0 end
local modes=OF.gamemodes
local tokens=modes~=nil and modes.tokens or nil
if type(tokens)=="table"then
local br=G.ball_of_mode~=nil and G.ball_of_mode()or nil
if br~=nil and ax[br]==nil and tokens[br]~=nil then G.prop_slot(br)end
local first=G.first_of_mode()if first~=nil then
for _,name in ipairs(first)do
if ax[name]==nil and tokens[name]~=nil then G.prop_slot(name)end
end
end
for name,o in pairs(tokens)do
local p=ax[name]or G.prop_slot(name)if p~=nil and O[p]==nil and o~=nil and o.activeFlags~=0 then
ag(p,o,G.token_model(modes,name,o),index)end
end
end
local dh=index>0 and index-1 or 0
for p=0,T-1 do
local w=O[p]if w~=nil then G.record_watched(p,w,index,dh)end
end
for p=a5,bP-1 do
R[X(p,index)]=0
local w=O[p]if w~=nil then G.record_watched(p,w,index,dh)end
end
end
G.record_props=bS
function G.drawn_before(ep)
local p=ep~=nil and G.preSlot[ep]or nil
local w=p~=nil and O[p]or nil
if w==nil or w.obj~=ep or not G.recording()or written==0 then return false end
local at=aE()-1
if at<0 then return false end
ag(p,ep,w.model,at)w.preAt=at
if w.fresh then a0(p,at)w.fresh=false end
return true
end
function G.watched(p)
local w=O[p]if w==nil or not aL(w)then return nil end
return w.obj,w.model
end
function G.prop_name(p)return aQ[p]end
function G.prop_span()return T,a5,bP
end
function G.record_watched(p,w,index,am)if not aL(w)then
if w.boomed then G.note_boom(p,am)end
if w.pre and w.preAt~=am then R[X(p,am)]=0 end
O[p]=nil
return false
end
if w.fx then
G.qown[X(p,index)]=w.owner+1
if not w.now then G.qown[X(p,am)]=w.owner+1 end
end
if w.now then
ag(p,w.obj,w.model,index)if w.fresh then a0(p,index)end
elseif w.pre then
if w.preAt~=am and am~=index then R[X(p,am)]=0 end
if am~=index then ag(p,w.obj,w.model,index)end
else
ag(p,w.obj,w.model,am)if w.fresh then a0(p,am)end
if am~=index then ag(p,w.obj,w.model,index)end
end
w.fresh=false
if w.boom~=nil then
local ok,yes=pcall(w.boom,w.obj)w.boomed=ok and yes==true
end
return true
end
function G.prop_at(name,at)
local p=type(name)=="number"and name or ax[name]if p==nil then return nil end
local i=math.floor(at)
local f=at-i
if i<written-al then i,f=written-al,0 end
local ka,kb=X(p,i),X(p,i+1)
local eq=i>=0 and i<written and R[ka]>=1
local er=f>0 and i+1<written and R[kb]>=1
if not eq and not er then return nil end
if not er then kb,f=ka,0 end
if not eq then ka,f=kb,0 end
local dx,dy,dz=qx[kb]-qx[ka],qy[kb]-qy[ka],qz[kb]-qz[ka]
local jump=dx*dx+dy*dy+dz*dz>G.JUMP*G.JUMP or(kb~=ka and R[kb]==2)or(f==0 and R[ka]==2)if jump or aw[kb]~=aw[ka]then
if f>=0.5 then ka=kb end
f=0
end
local fq=f>=0.5 and kb or ka
local fO=bh[fq]if bR[ka]==bR[kb]and bh[kb]>=bh[ka]then fO=math.floor(bh[ka]+(bh[kb]-bh[ka])*f+0.5)end
return qx[ka]+dx*f,qy[ka]+dy*f,qz[ka]+dz*f,G.lerp_angle(bQ[ka],bQ[kb],f),G.lerp_angle(aU[ka],aU[kb],f),G.lerp_angle(a8[ka],a8[kb],f),aw[ka],aK[ka]+(aK[kb]-aK[ka])*f,co[fq],jump,cR[ka]+(cR[kb]-cR[ka])*f,cS[ka]+(cS[kb]-cS[ka])*f,bR[fq],fO,cT[fq]end
G.RETIME_MOST=6
local bj,bT={},{}for s=0,ab-1 do bj[s],bT[s]=0,nil end
local function dF(s,a,b)if b-a<2 or b-a>G.RETIME_MOST+1 or a<written-al+1 then return false end
local db,d3=ad(s,a),ad(s,b)if P[db]~=1 or P[d3]~=1 then return false end
local dx,dy,dz=bM[d3]-bM[db],by[d3]-by[db],bN[d3]-bN[db]if dx*dx+dy*dy+dz*dz>G.JUMP*G.JUMP then return false end
for j=a+1,b-1 do
local k=ad(s,j)if P[k]==1 then
local f=(j-a)/(b-a)bM[k],by[k],bN[k]=bM[db]+dx*f,by[db]+dy*f,bN[db]+dz*f
aW[k]=G.lerp_angle(aW[db],aW[d3],f)av[k]=G.lerp_angle(av[db],av[d3],f)aD[k]=G.lerp_angle(aD[db],aD[d3],f)end
end
return true
end
G.retime=dF
local function cW(s,k,index,m)if s==0 then return end
local fs=ad(s,index-1)
local moving=m~=nil and((m.forwardVel or 0)~=0 or(m.vel~=nil and(m.vel.x~=0 or m.vel.z~=0 or m.vel.y~=0)))if index>0 and P[fs]==1 and moving and bM[k]==bM[fs]and by[k]==by[fs]and bN[k]==bN[fs]then
bj[s]=bj[s]+1
return
end
if bj[s]>0 and bT[s]~=nil then dF(s,bT[s],index)end
bj[s],bT[s]=0,index
end
local function bU()
local me=gNetworkPlayers[0]if me==nil then return end
aJ=a4()
local index=written
local b1=index>0 and index-1 or 0
for s=0,ab-1 do
local k=ad(s,b1)
local f2=gNetworkPlayers[s]
local m=gMarioStates[s]
local o=m~=nil and m.marioObj or nil
if f2~=nil and f2.connected and o~=nil and dD(f2,me)and inside(s)then
local dG=o.header~=nil and o.header.gfx or nil
local cv=dG~=nil and dG.animInfo or nil
bM[k],by[k],bN[k],av[k],aW[k],aD[k]=cn(m,dG)aS[k]=cv~=nil and cv.animID or 0
ay[k]=cv~=nil and cv.animFrame or 0
cu[k]=cv~=nil and cv.curAnim or nil
local d4=m.marioBodyState
bO[k]=d4~=nil and tonumber(d4.eyeState)or 0
local eI=dG~=nil and dG.node or nil
local eJ=(G.play.kind==nil and eI~=nil and OF.util.has_flag(tonumber(eI.flags)or 0,N))and 1 or 0
if eJ==1 and s==0 and OF.util.optional("get_first_person_enabled",false)==true then eJ=0 end
G.bdrawn[k]=math.floor(tonumber(o.oMarioParticleFlags)or 0)*2+eJ
G.note_body(s,k,d4,b1)G.note_aim(s,k,m)P[k]=1
cW(s,k,b1,m)
local du=m.heldObj
if du~=nil and du.activeFlags~=0 then
local name=cU[s]
local p=ax[name]
local w=p~=nil and O[p]or nil
if w==nil or w.obj~=du then G.watch(name,du)end
end
local row=gPlayerSyncTable[s]
local score=OF.util.row_score_or_nil(row)if type(score)=="number"then
if score>bp[s]and index>0 then
a_,a3=s,index
end
bp[s]=score
end
else
P[k]=0
bj[s],bT[s]=0,nil
end
if b1~=index then
local kn=ad(s,index)bM[kn],by[kn],bN[kn],aW[kn],aS[kn],ay[kn],P[kn]=bM[k],by[k],bN[k],aW[k],aS[k],ay[k],P[k]av[kn],aD[kn],bO[kn]=av[k],aD[k],bO[k]aX[kn],aY[kn],aH[kn]=aX[k],aY[k],aH[k]cu[kn]=cu[k]aI[kn],aZ[kn],bo[kn],bg[kn]=aI[k],aZ[k],bo[k],bg[k]G.bdrawn[kn]=G.bdrawn[k]%2
end
end
bS(index)written=written+1
end
G.GAP_FILL=30
local function b5()if written==0 then return false end
local index,eK=written,written-1
for s=0,ab-1 do
local k,kp=ad(s,index),ad(s,eK)bM[k],by[k],bN[k],aW[k],aS[k],ay[k],P[k]=bM[kp],by[kp],bN[kp],aW[kp],aS[kp],ay[kp],P[kp]av[k],aD[k],bO[k]=av[kp],aD[kp],bO[kp]aX[k],aY[k],aH[k]=aX[kp],aY[kp],aH[kp]cu[k]=cu[kp]aI[k],aZ[k],bo[k]=aI[kp],aZ[kp],bo[kp]bg[k]=bg[kp]-(bg[kp]&G.WPN_SHOT)G.bdrawn[k]=G.bdrawn[kp]%2
end
for p=0,bP-1 do
if p<T or p>=a5 then
local k,ce=X(p,index),X(p,eK)qx[k],qy[k],qz[k],bQ[k],aU[k],a8[k]=qx[ce],qy[ce],qz[ce],bQ[ce],aU[ce],a8[ce]aw[k],aK[k],co[k]=aw[ce],aK[ce],co[ce]R[k]=R[ce]>=1 and 1 or 0
cR[k],cS[k],bR[k],bh[k],cT[k]=cR[ce],cS[ce],bR[ce],bh[ce],cT[ce]end
end
written=written+1
return true
end
G.record_hold=b5
local function bs(v)v=math.floor(v or 0)%0x10000
if v>=0x8000 then v=v-0x10000 end
return v
end
function G.note_aim(s,k,m)
local ft,f3=nil,nil
if s==0 and G.play~=nil and G.play.kind~=nil then
aX[k],aY[k],aH[k]=bs(m.faceAngle.y or 0),0,0
return
elseif s==0 then
local L=gLakituState
if L~=nil and L.pos~=nil then
local dx,dy,dz=L.focus.x-L.pos.x,L.focus.y-L.pos.y,L.focus.z-L.pos.z
local h=math.sqrt(dx*dx+dz*dz)if h>1 then ft,f3=atan2s(dz,dx),atan2s(h,dy)end
end
elseif OF.util.asks(OF.spectate,"aim_of")then
ft,f3=OF.spectate.aim_of(s,m)end
if ft~=nil then
aX[k],aY[k],aH[k]=bs(ft),bs(f3 or 0),1
else
aX[k],aY[k],aH[k]=bs(m.faceAngle.y or 0),0,0
end
end
local function ae(v)v=v&0xFFFF
if v>=0x8000 then return v-0x10000 end
return v
end
do
local function cX(v)return math.floor(tonumber(v)or 0)&0xFFFF end
function G.note_body(s,k,bV,at)if bV==nil or bV.torsoAngle==nil then
aI[k],aZ[k],bo[k]=0,0,0
else
local t,h=bV.torsoAngle,bV.headAngle
aI[k]=cX(t.x)|(cX(t.y)<<16)|(cX(t.z)<<32)aZ[k]=cX(h.x)|(cX(h.y)<<16)|(cX(h.z)<<32)|(((tonumber(bV.allowPartRotation)or 0)~=0 and 1 or 0)<<48)|((math.floor(tonumber(bV.handState)or 0)&0xF)<<49)|((math.floor(tonumber(bV.punchState)or 0)&0xFF)<<53)bo[k]=math.floor(tonumber(bV.action)or 0)end
local W=OF.wpnanim
local st=W~=nil and W.seat_state~=nil and W.seat_state(s)or nil
local w=st~=nil and cX(st.word)or 0
if st~=nil and st.aimed==true then w=w+G.WPN_AIMED end
if cm[s]==at then w=w+G.WPN_SHOT end
local f4,eM,fP=false,0,0
if s==0 then
f4=OF.util.optional("get_first_person_enabled",false)==true or G.fpsHeld~=nil
eM=W~=nil and W.ads_share~=nil and W.ads_share()or 0
fP=tonumber(OF.util.optional("get_current_fov",0))or 0
elseif W~=nil and W.cam_state~=nil and W.aim_unpack~=nil and(w&0xF800)~=0 then
local gE=W.cam_state(s)
local hr=gE~=nil and gE.headRotation or nil
if hr~=nil then
local _
_,f4,eM=W.aim_unpack(hr.x)end
end
if f4 then w=w+G.WPN_FP end
w=w+math.floor(math.max(0,math.min(1,eM))*15+0.5)*G.WPN_ADS+math.floor(math.max(0,math.min(2047,fP*10)))*G.WPN_FOV
bg[k]=w
end
end
function G.note_shot(s)if type(s)~="number"or cm[s]==nil then return false end
cm[s]=aE()return true
end
local function aF(f5,at)
local i=math.floor(at+0.5)if i>=written then i=written-1 end
if i<0 or i<written-al then return nil end
local k=ad(f5,i)if P[k]~=1 then return nil end
return k
end
G.near_slot=aF
function G.weapon_at(f6,at)
local k=aF(f6,at)if k==nil then return nil end
local w=bg[k]
local W=OF.wpnanim
if W==nil or W.unpack==nil then return nil end
local fu,f7,shape=W.unpack(w&0xFFFF)return shape,fu,f7,(w&G.WPN_SHOT)~=0,(w&G.WPN_AIMED)~=0
end
function G.view_at(f8,at)
local k=aF(f8,at)if k==nil then return nil end
local w=bg[k]
local fQ=(w//G.WPN_FOV)/10
return(w&G.WPN_FP)~=0,((w//G.WPN_ADS)%16)/15,fQ>0 and fQ or nil
end
function G.body_at(f9,at)
local k=aF(f9,at)if k==nil then return nil end
local t,h=aI[k],aZ[k]return ae(t),ae(t>>16),ae(t>>32),ae(h),ae(h>>16),ae(h>>32),(h>>48)&1,(h>>49)&0xF,(h>>53)&0xFF,bo[k]end
function G.particles_at(ga,at)
local k=aF(ga,at)if k==nil then return nil end
return G.bdrawn[k]//2,G.bdrawn[k]%2==1
end
function G.armed_in(gb,from,gc)for i=from,from+gc-1 do
if i>=0 and i<written and i>=written-al then
local k=ad(gb,i)if P[k]==1 and(bg[k]&0xF800)~=0 then return true end
end
end
return false
end
function G.aim_at(gd,at)
local i=math.floor(at+0.5)if i>=written then i=written-1 end
if i<0 or i<written-al then return nil end
local k=ad(gd,i)if P[k]~=1 then return nil end
return aX[k],aY[k],aH[k]==1
end
function G.recording()
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.ACTIVE then return false end
if inside(0)then return true end
return OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()==true
end
function G.last_scorer()if a_==nil or a3<written-al then return nil end
return a_
end
function G.end_frames()
local modes=OF.gamemodes
if modes==nil then return 0 end
local pick=modes.option_now(G.OPT_END)if pick=="short"then return G.END_FRAMES end
if pick=="long"then return G.LONG_FRAMES end
return 0
end
function G.kill_cam_on()
local modes=OF.gamemodes
if modes==nil then return false end
return modes.option_now(G.OPT_KILL)=="on"end
local play={kind=nil,from=0,len=0,span=0,slow=0,t=0,shown=0,follow=nil,killer=nil,victim=nil,camYaw=0,started=0,fixed={on=false}}G.play=play
function G.fixed_lens(gF,py,hi,hj,hk,hl)
local L=play.fixed
if gF==nil or play.kind==nil then L.on=false return false end
L.on,L.px,L.py,L.pz,L.fx,L.fy,L.fz=true,gF,py,hi,hj,hk,hl
return true
end
G.SLOW_TAIL=20
G.KILL_SLOW_TAIL=0
G.KILL_TAIL=30
G.SLOW=0.5
G.JUMP=600
local U={}
local dH={}
local dI={}
local d5,d6,d7,a2={},{},{},{}for s=0,ab-1 do
d5[s],d6[s],d7[s],a2[s]=0,0,0,0
end
local bt=0xBD
G.ROOT_SCALE=bt
local function bW(id)
local a=dH[id]if a==nil then
a=OF.util.optional("get_mario_vanilla_animation",nil,id)if a==nil then return nil end
dH[id]=a
end
return a
end
G.anim_pointer=bW
function G.playing()return play.kind
end
function G.in_slow()return play.kind~=nil and play.slow>0 and play.t>play.span-play.slow
end
function G.standins()return U
end
function G.shown()if play.kind==nil then return nil end
return play.shown
end
function G.cursor(t)
local d8=play.span-play.slow
local at
if t<=d8 then
at=t
else
at=d8+(t-d8)*G.SLOW
end
if at>play.span-1 then at=play.span-1 end
if at<0 then at=0 end
return play.from+at
end
function G.standin_alive(o)return o~=nil and o.activeFlags~=0 and o.oBehParams==G.STANDIN_MARK
end
local function a9()for s=0,ab-1 do
local o=U[s]if o~=nil then
if G.standin_alive(o)then
OF.util.optional("obj_mark_for_deletion",nil,o)end
U[s]=nil
end
end
end
G.SPARE_PER_FRAME=2
G.SPARE_SCAN=16
G.SPARE_POOL_ROOM=200
G.spareStats={made=0,taken=0,spawned=0}G.seatSpare,G.propSpare={},{}do
local dJ,dK=G.seatSpare,G.propSpare
local bu=setmetatable({},{__mode="k"})
local function dc(o)o.oBehParams=G.STANDIN_MARK
o.oIntangibleTimer=-1
o.oInteractType=0
o.oCollisionDistance=0
o.oAnimState=0
local d9=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if d9~=nil then
local flags=tonumber(d9.flags)or 0
if not OF.util.has_flag(flags,N)then d9.flags=flags+N end
end
end
function G.make_spare(list,key,model,x,y,z)
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,dc)if o==nil then return false end
list[key],bu[o]=o,model
G.spareStats.made=G.spareStats.made+1
return true
end
function G.take_spare(list,key,model)
local o=list[key]if o==nil then return nil end
list[key]=nil
if not G.standin_alive(o)then return nil end
if model~=nil and bu[o]~=model then OF.slots.set_model(o,model)end
bu[o]=nil
G.spareStats.taken=G.spareStats.taken+1
return o
end
local function b6(list)for key,o in pairs(list)do
if G.standin_alive(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
list[key]=nil
end
end
function G.drop_spares()b6(dJ)b6(dK)end
function G.seat_setup(o,eN,scale)o.globalPlayerIndex=eN
o.hookRender=1
o.oBehParams=G.STANDIN_MARK
o.oIntangibleTimer=-1
o.oInteractType=0
o.oCollisionDistance=0
o.oAnimState=0
if scale~=nil and o.header~=nil then
local to=o.header.gfx.scale
to.x,to.y,to.z=scale.x,scale.y,scale.z
end
end
end
local function cw()a9()for s=0,ab-1 do
local ge=gNetworkPlayers[s]
local m=gMarioStates[s]
local eO=false
for index=play.from,play.from+play.span-1 do
if P[ad(s,index)]==1 then
eO=true
break
end
end
a2[s]=0
if eO and ge~=nil and ge.connected and m~=nil
and m.marioObj~=nil then
local model=OF.util.optional("obj_get_model_id_extended",nil,m.marioObj)
local k=ad(s,play.from)if model~=nil then
local dL=ge.globalIndex
local fR=m.marioObj.header.gfx
local eP=fR.animInfo
local root=eP~=nil and tonumber(eP.animYTrans)or 0
if root==nil or root==0 then root=bt end
dI[s]=root
local scale=fR.scale
local o=G.take_spare(G.seatSpare,s,model)if o~=nil then
G.seat_setup(o,dL,scale)U[s]=o
else
G.spareStats.spawned=G.spareStats.spawned+1
U[s]=OF.slots.spawn_non_sync(id_bhvStaticObject,model,bM[k],by[k],bN[k],
function(o2)G.seat_setup(o2,dL,scale)end)end
end
end
end
end
local eQ=65536
local function fold(value)value=math.floor(value+0.5)%eQ
if value>=0x8000 then value=value-eQ end
return value
end
G.fold=fold
function G.lerp_angle(a,b,f)
local d=fold(b-a)return fold(a+d*f)end
local bw=G.lerp_angle
function G.at(eR,at)
local i=math.floor(at)
local f=at-i
if i<written-al then i,f=written-al,0 end
local cf=ad(eR,i)
local cg=ad(eR,i+1)
local es=i>=0 and i<written and P[cf]==1
local et=f>0 and i+1<written and P[cg]==1
if not es and not et then return nil end
if not et then cg,f=cf,0 end
if not es then cf,f=cg,0 end
local dx,dy,dz=bM[cg]-bM[cf],by[cg]-by[cf],bN[cg]-bN[cf]
local jump=dx*dx+dy*dy+dz*dz>G.JUMP*G.JUMP
if jump then
if f>=0.5 then cf=cg end
f=0
end
local frame=ay[cf]
local ea=aS[cf]if f>0 then
if aS[cg]==ea and ay[cg]>=frame then
frame=frame+(ay[cg]-frame)*f
elseif f>=0.5 then
ea,frame=aS[cg],ay[cg]end
end
return bM[cf]+dx*f,by[cf]+dy*f,bN[cf]+dz*f,bw(aW[cf],aW[cg],f),ea,math.floor(frame+0.5),bw(av[cf],av[cg],f),bw(aD[cf],aD[cg],f),jump
end
local aV=G.at
function G.eye_at(gf,at)
local i=math.floor(at+0.5)if i>=written then i=written-1 end
if i<0 or i<written-al then return nil end
local k=ad(gf,i)if P[k]~=1 then return nil end
return bO[k]end
G.STANDIN_MARK=0x52504C59
local a6={body={},seats={},n=0}
local dM=-1
function G.standin_render(o)if play.kind==nil or o==nil or o.oBehParams~=G.STANDIN_MARK then
return false
end
local s=OF.util.local_from_global(o.globalPlayerIndex)if s==nil or U[s]==nil then return false end
local k=aF(s,play.shown or play.from)
local m=gMarioStates[s]
local aB=m~=nil and m.marioBodyState or nil
if k==nil or aB==nil or aB.torsoAngle==nil then return false end
local tick=a4()if tick~=dM then G.eyes_back()dM=tick end
local t,h=aB.torsoAngle,aB.headAngle
local r=a6.body[s]if r==nil then r={};a6.body[s]=r end
if not r.on then
r.on,r.body=true,aB
r.eye,r.act,r.part,r.hand,r.punch=aB.eyeState,aB.action,aB.allowPartRotation,aB.handState,aB.punchState
r.tx,r.ty,r.tz,r.hx,r.hy,r.hz=t.x,t.y,t.z,h.x,h.y,h.z
a6.n=a6.n+1
a6.seats[a6.n]=s
end
local eS=bO[k]r.put=eS
if aB.eyeState~=eS then aB.eyeState=eS end
local gg,eB=aI[k],aZ[k]t.x,t.y,t.z=ae(gg),ae(gg>>16),ae(gg>>32)h.x,h.y,h.z=ae(eB),ae(eB>>16),ae(eB>>32)aB.allowPartRotation=(eB>>48)&1
aB.handState=(eB>>49)&0xF
aB.punchState=(eB>>53)&0xFF
aB.action=bo[k]return true
end
function G.eyes_back()for n=a6.n,1,-1 do
local s=a6.seats[n]a6.seats[n]=nil
local r=a6.body[s]if r~=nil and r.on then
local b=r.body
if b.eyeState==r.put then b.eyeState=r.eye end
b.action,b.allowPartRotation,b.handState,b.punchState=r.act,r.part,r.hand,r.punch
local t,h=b.torsoAngle,b.headAngle
t.x,t.y,t.z,h.x,h.y,h.z=r.tx,r.ty,r.tz,r.hx,r.hy,r.hz
r.on,r.body=false,nil
end
end
a6.n=0
end
local function eT(o,s,at)
local dv=o.header.gfx.node
local flags=tonumber(dv.flags)or 0
local x,y,z,yaw,eb,frame,eu,eU,jump=aV(s,at)if x==nil then
if not OF.util.has_flag(flags,N)then
dv.flags=flags+N
end
a2[s]=0
return
end
local ih=math.floor(at+0.5)if ih>=written then ih=written-1 end
if ih>=0 and ih>=written-al and G.bdrawn[ad(s,ih)]%2==1 then
if not OF.util.has_flag(flags,N)then dv.flags=flags+N end
a2[s]=0
return
end
if OF.util.has_flag(flags,N)then flags=flags-N end
if OF.util.has_flag(flags,aC)then flags=flags-aC end
dv.flags=flags
local fS,fT,fU=x-d5[s],y-d6[s],z-d7[s]if a2[s]~=1 or jump
or fS*fS+fT*fT+fU*fU>G.JUMP*G.JUMP then
OF.util.optional("obj_skip_interpolation",nil,o)end
d5[s],d6[s],d7[s],a2[s]=x,y,z,1
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=eu,yaw,eU
o.oMoveAngleYaw=yaw
local cY=o.header.gfx
cY.pos.x,cY.pos.y,cY.pos.z=x,y,z
cY.angle.x,cY.angle.y,cY.angle.z=eu,yaw,eU
local bk=nil
local i=math.floor(at+0.5)if i>=written then i=written-1 end
if i>=0 and i>=written-al then bk=cu[ad(s,i)]end
if bk==nil and eb>=0 then bk=bW(eb)end
if bk~=nil then
local cZ=cY.animInfo
cZ.curAnim=bk
cZ.animID=eb
cZ.animAccel=0
cZ.animFrame=frame
cZ.animYTrans=dI[s]or bt
end
end
local ah={}G.propStand=ah
local function dN(p)
local w=O[p]if w~=nil then return aL(w)and w.obj or nil end
local modes=OF.gamemodes
local name=aQ[p]
local o=modes~=nil and modes.tokens~=nil and name~=nil and modes.tokens[name]or nil
if o~=nil and o.activeFlags~=0 then return o end
return nil
end
function G.hide_live(o)
local ec=o~=nil and o.header~=nil and o.header.gfx.node or nil
if ec==nil then return false end
local flags=tonumber(ec.flags)or 0
if not OF.util.has_flag(flags,N)then
ec.flags=flags+N
bi[o]=true
end
return true
end
local function cp()for p=0,T-1 do
if ah[p]~=nil or O[p]~=nil then G.hide_live(dN(p))end
end
for p=a5,bP-1 do
local w=O[p]if w~=nil and aL(w)then G.hide_live(w.obj)end
end
end
local function ba()for o in pairs(bi)do
bi[o]=nil
if o.activeFlags~=0 and o.header~=nil and not G.recordHidden[o]then
local eV=o.header.gfx.node
local flags=tonumber(eV.flags)or 0
if OF.util.has_flag(flags,N)then eV.flags=flags-N end
end
end
end
G.show_live_props=ba
local function aM()for p,o in pairs(ah)do
if G.standin_alive(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
ah[p]=nil
end
ba()end
local az
do
local function cG(o)o.oBehParams=G.STANDIN_MARK
o.oIntangibleTimer=-1
o.oInteractType=0
o.oCollisionDistance=0
end
az=function(p,k)
local o=p<a5 and G.take_spare(G.propSpare,p,aw[k])or nil
if o~=nil then
ah[p]=o
return o
end
G.spareStats.spawned=G.spareStats.spawned+1
ah[p]=OF.slots.spawn_non_sync(id_bhvStaticObject,aw[k],qx[k],qy[k],qz[k],cG)return ah[p]end
end
do
local bX,bY,cq=G.seatSpare,G.propSpare,G.make_spare
local bl=0
local aN=nil
local function room()if aN==nil then
local S=OF.spawner
aN=true
if OF.util.asks(S,"pool_count")then
aN=(S.pool_count()or 0)<(S.POOL_CAPACITY or 1200)-G.SPARE_POOL_ROOM
end
end
return aN
end
function G.spare_step()if written<=0 then return 0 end
aN=nil
local eW=written-1
local made,eX=0,ab+T
for _=1,math.min(G.SPARE_SCAN,eX)do
if made>=G.SPARE_PER_FRAME then break end
if bl>=eX then bl=0 end
local e=bl
bl=bl+1
if e<ab then
local o=bX[e]if o~=nil and not G.standin_alive(o)then bX[e],o=nil,nil end
if o==nil and P[ad(e,eW)]==1 then
local gG,m=gNetworkPlayers[e],gMarioStates[e]if gG~=nil and gG.connected and m~=nil and m.marioObj~=nil and room()then
local model=OF.slots.model_of(m.marioObj)if model~=nil and cq(bX,e,model,m.pos.x,m.pos.y,m.pos.z)then
made=made+1
end
end
end
else
local p=e-ab
local o=bY[p]if o~=nil and not G.standin_alive(o)then bY[p],o=nil,nil end
local k=X(p,eW)if o==nil and R[k]>=1 and(aw[k]or 0)~=0 and room()then
if cq(bY,p,aw[k],qx[k],qy[k],qz[k])then made=made+1 end
end
end
end
return made
end
end
local function bK()aM()for p=0,bP-1 do
local first=nil
if p<T or p>=a5 then
for index=play.from,play.from+play.span-1 do
if R[X(p,index)]>=1 then first=X(p,index)break end
end
end
if first~=nil then az(p,first)end
end
end
local bZ=setmetatable({},{__mode="k"})
local function dO(p,o,at)
local c_=o.header.gfx.node
local flags=tonumber(c_.flags)or 0
local x,y,z,yaw,ev,eY,model,scale,gh,jump,sx,sz,eZ,gH,fV=G.prop_at(p,at)if x~=nil and play.kind=="kill"and play.fp and play.ownGun~=nil then
local mine=p==play.ownGun or p==play.ownGunL
if not mine and p>=a5 then
local i=math.floor(at+0.5)mine=i>=0 and G.qown[X(p,i)]==play.killer+1
end
if mine then x=nil end
end
if x==nil then
if not OF.util.has_flag(flags,N)then c_.flags=flags+N end
return false
end
if OF.util.has_flag(flags,N)then
c_.flags=flags-N
jump=true
end
if model~=nil and model~=0 and bZ[o]~=model then
if OF.util.optional("obj_has_model_extended",1,o,model)==0 then
OF.slots.set_model(o,model)end
bZ[o]=model
end
if jump then OF.util.optional("obj_skip_interpolation",nil,o)end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=ev,yaw,eY
o.oAnimState=gh or 0
local bJ=o.header.gfx
bJ.pos.x,bJ.pos.y,bJ.pos.z=x,y,z
bJ.angle.x,bJ.angle.y,bJ.angle.z=ev,yaw,eY
if bJ.scale~=nil and scale~=nil then bJ.scale.x,bJ.scale.y,bJ.scale.z=sx or scale,scale,sz or scale end
if eZ~=nil and eZ>=0 and fV~=nil and bJ.animInfo~=nil then
local dw=bJ.animInfo
dw.curAnim=fV
dw.animID=eZ
dw.animAccel=0
dw.animFrame=gH or 0
local gI=tonumber(c_.flags)or 0
if OF.util.has_flag(gI,aC)then c_.flags=gI-aC end
end
return true
end
local function b7(at)
local i=math.floor(at+0.5)if i>=0 and i<written then
for p=0,bP-1 do
if(p<T or p>=a5)and ah[p]==nil and R[X(p,i)]>=1 then
az(p,X(p,i))end
end
end
for p,o in pairs(ah)do
if not G.standin_alive(o)then ah[p]=nil
else dO(p,o,at)end
end
cp()end
do
local c0={}for _,r in ipairs({{"PARTICLE_DUST","ACTIVE_PARTICLE_DUST","E_MODEL_MIST","id_bhvMistParticleSpawner"},{"PARTICLE_VERTICAL_STAR","ACTIVE_PARTICLE_V_STAR","E_MODEL_NONE","id_bhvVertStarParticleSpawner"},{"PARTICLE_HORIZONTAL_STAR","ACTIVE_PARTICLE_H_STAR","E_MODEL_NONE","id_bhvHorStarParticleSpawner"},{"PARTICLE_SPARKLES","ACTIVE_PARTICLE_SPARKLES","E_MODEL_SPARKLES","id_bhvSparkleParticleSpawner"},{"PARTICLE_BUBBLE","ACTIVE_PARTICLE_BUBBLE","E_MODEL_BUBBLE","id_bhvBubbleParticleSpawner"},{"PARTICLE_WATER_SPLASH","ACTIVE_PARTICLE_WATER_SPLASH","E_MODEL_WATER_SPLASH","id_bhvWaterSplash"},{"PARTICLE_IDLE_WATER_WAVE","ACTIVE_PARTICLE_IDLE_WATER_WAVE","E_MODEL_IDLE_WATER_WAVE","id_bhvIdleWaterWave"},{"PARTICLE_PLUNGE_BUBBLE","ACTIVE_PARTICLE_PLUNGE_BUBBLE","E_MODEL_WHITE_PARTICLE_SMALL","id_bhvPlungeBubble"},{"PARTICLE_WAVE_TRAIL","ACTIVE_PARTICLE_WAVE_TRAIL","E_MODEL_WAVE_TRAIL","id_bhvWaveTrail"},{"PARTICLE_FIRE","ACTIVE_PARTICLE_FIRE","E_MODEL_RED_FLAME","id_bhvFireParticleSpawner"},{"PARTICLE_SHALLOW_WATER_WAVE","ACTIVE_PARTICLE_SHALLOW_WATER_WAVE","E_MODEL_NONE","id_bhvShallowWaterWave"},{"PARTICLE_SHALLOW_WATER_SPLASH","ACTIVE_PARTICLE_SHALLOW_WATER_SPLASH","E_MODEL_NONE","id_bhvShallowWaterSplash"},{"PARTICLE_LEAF","ACTIVE_PARTICLE_LEAF","E_MODEL_NONE","id_bhvLeafParticleSpawner"},{"PARTICLE_SNOW","ACTIVE_PARTICLE_SNOW","E_MODEL_NONE","id_bhvSnowParticleSpawner"},{"PARTICLE_BREATH","ACTIVE_PARTICLE_BREATH","E_MODEL_NONE","id_bhvBreathParticleSpawner"},{"PARTICLE_DIRT","ACTIVE_PARTICLE_DIRT","E_MODEL_NONE","id_bhvDirtParticleSpawner"},{"PARTICLE_MIST_CIRCLE","ACTIVE_PARTICLE_MIST_CIRCLE","E_MODEL_NONE","id_bhvMistCircParticleSpawner"},{"PARTICLE_TRIANGLE","ACTIVE_PARTICLE_TRIANGLE","E_MODEL_NONE","id_bhvTriangleParticleSpawner"}})do
local e_,dP,model,bhv=rawget(_G,r[1]),rawget(_G,r[2]),rawget(_G,r[3]),rawget(_G,r[4])if type(e_)=="number"and type(dP)=="number"and type(model)=="number"and type(bhv)=="number"then
c0[#c0+1]={flag=e_,active=dP,model=model,bhv=bhv}end
end
G.PARTICLES=c0
local bx=nil
local b8=nil
local function dA(o)o.parentObj=bx end
local cJ=setmetatable({},{__mode="k"})G.ownFx=cJ
local function cH(o)
local q=o
for _=1,3 do
local di=q.parentObj
if di==nil or di==q then return false end
if di.oBehParams==G.STANDIN_MARK then return false end
if di.behavior~=nil and id_bhvMario~=nil and obj_has_behavior_id(di,id_bhvMario)~=0 then
return true
end
q=di
end
return false
end
G.PARTICLE_LISTS={OBJ_LIST_UNIMPORTANT or 8,OBJ_LIST_DEFAULT or 4}
function G.particles_frame(at)
local c1=math.floor(at+0.5)
local from=b8
if play.t==0 or from==nil or from>c1 then from=c1-1 end
b8=c1
if type(obj_get_first)=="function"then
for _,l in ipairs(G.PARTICLE_LISTS)do
local o=obj_get_first(l)
local guard=0
while o~=nil and guard<400 do
guard=guard+1
if o.activeFlags~=0 and not bi[o]and not cJ[o]then
local e0=o.parentObj
local mine=e0~=nil and e0~=o and cJ[e0]if not mine and(cH(o)or(o.behavior~=nil and G.is_effect(o)))then
G.hide_live(o)end
end
o=obj_get_next(o)end
end
end
if c1<=from or not OF.util.asks(OF.slots,"spawn_non_sync")then return 0 end
local made=0
local F=G.fx
F.spawning=true
for i=from+1,c1 do
if i>=0 and i<written and i>=written-al then
for s=0,ab-1 do
local o=U[s]
local k=ad(s,i)
local d=G.bdrawn[k]
local flags=d//2
if flags~=0 and o~=nil and P[k]==1 and d%2==0 and G.standin_alive(o)then
for j=1,#c0 do
local r=c0[j]if(flags&r.flag)~=0 and((tonumber(o.oActiveParticleFlags)or 0)&r.active)==0 then
o.oActiveParticleFlags=(tonumber(o.oActiveParticleFlags)or 0)|r.active
bx=o
local p=OF.slots.spawn_non_sync(r.bhv,r.model,o.oPosX,o.oPosY,o.oPosZ,dA)bx=nil
if p~=nil then
cJ[p]=true
p.oFaceAnglePitch,p.oFaceAngleYaw,p.oFaceAngleRoll=o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll
p.oMoveAnglePitch,p.oMoveAngleYaw,p.oMoveAngleRoll=o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll
made=made+1
end
end
end
end
end
end
end
F.spawning=false
return made
end
end
local function bz(a)return a*math.pi/32768
end
local function bA(hm,hn,gJ,gK)return fold(math.atan(gJ-hm,gK-hn)*32768/math.pi)end
local function cr(x,y,z,ed,fv,yaw)
local p,w=bz(fv),bz(yaw)return x+ed*math.cos(p)*math.sin(w),y+ed*math.sin(p),z+ed*math.cos(p)*math.cos(w)end
G.WALL_GAP=60
local bb=60
local ch=40
local c2=-10000
function G.clear_view(dQ,fy,fz,px,py,pz)
local dx,dy,dz=px-dQ,py-fy,pz-fz
local dj=OF.util.optional("collision_find_surface_on_ray",nil,dQ,fy,fz,dx,dy,dz)if dj~=nil and dj.surface~=nil and dj.hitPos~=nil then
local ho,hp,hq=dj.hitPos.x,dj.hitPos.y,dj.hitPos.z
local fw=math.sqrt((ho-dQ)^2+(hp-fy)^2+(hq-fz)^2)
local full=math.sqrt(dx*dx+dy*dy+dz*dz)if full>0 then
local keep=math.max(fw-G.WALL_GAP,0)/full
px,py,pz=dQ+dx*keep,fy+dy*keep,fz+dz*keep
end
end
local floor=OF.util.optional("find_floor_height",nil,px,py+50,pz)if type(floor)=="number"and floor>c2 and py<floor+bb then
py=floor+bb
end
local dB=OF.util.optional("find_ceil_height",nil,px,py,pz)if type(dB)=="number"and py>dB-ch and dB-ch>fy then
py=dB-ch
end
local hs,oy,hu=px-dQ,py-fy,pz-fz
for _,share in ipairs(G.SIGHT_STEPS)do
local back=OF.util.optional("collision_find_surface_on_ray",nil,px,py,pz,dQ-px,fy-py,fz-pz)if back==nil or back.surface==nil or back.hitPos==nil then break end
local h=back.hitPos
if(h.x-dQ)^2+(h.y-fy)^2+(h.z-fz)^2<G.SIGHT_NEAR*G.SIGHT_NEAR then break end
px,py,pz=dQ+hs*share,fy+oy*share,fz+hu*share
local under=OF.util.optional("find_floor_height",nil,px,py+50,pz)if type(under)=="number"and under>c2 and py<under+bb then py=under+bb end
end
return px,py,pz
end
G.SIGHT_STEPS={0.75,0.6,0.45}G.SIGHT_NEAR=160
local a1=G.clear_view
G.SIGHT_MARGIN=110
G.SIGHT_BODY={radius=37,height=170,margin=40}
function G.sight_blockers(x,y,z,fB,ee)
local out={}
local fW=(fB or 2000)+400
local function add(gL,gM,gN,r,h,e1,e2)if(gL-x)^2+(gN-z)^2>fW*fW then return end
out[#out+1]={x=gL,z=gN,r=r+(e2 and G.SIGHT_BODY.margin or G.SIGHT_MARGIN),lo=gM-(e1 or 0)-40,hi=gM-(e1 or 0)+h+80,soft=e2}end
if type(obj_get_first)=="function"and type(obj_get_next)=="function"and OBJ_LIST_POLELIKE~=nil then
local o,n=obj_get_first(OBJ_LIST_POLELIKE),0
while o~=nil and n<256 do
n=n+1
local r=tonumber(o.hitboxRadius)or 0
if r>0 and o.activeFlags~=0 and type(o.oPosX)=="number"then
add(o.oPosX,o.oPosY,o.oPosZ,r,tonumber(o.hitboxHeight)or 200,tonumber(o.hitboxDownOffset))end
o=obj_get_next(o)end
end
local me=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
for i=1,(ee and 0 or(MAX_PLAYERS or 16))-1 do
local np,m=gNetworkPlayers[i],gMarioStates[i]if me~=nil and np~=nil and np.connected and m~=nil and m.pos~=nil
and np.currCourseNum==me.currCourseNum and np.currActNum==me.currActNum
and np.currLevelNum==me.currLevelNum and np.currAreaIndex==me.currAreaIndex then
add(m.pos.x,m.pos.y,m.pos.z,G.SIGHT_BODY.radius,G.SIGHT_BODY.height,0,true)end
end
return out
end
function G.sight_free(x,y,z,dx,dy,dz,ef)
local dR=math.sqrt(dx*dx+dy*dy+dz*dz)if dR<=0 then return 0,false end
local free,floor=dR,false
local c3=OF.util.optional("collision_find_surface_on_ray",nil,x,y,z,dx,dy,dz)if c3~=nil and c3.surface~=nil and c3.hitPos~=nil then
free=math.sqrt((c3.hitPos.x-x)^2+(c3.hitPos.y-y)^2+(c3.hitPos.z-z)^2)
local n=c3.surface.normal
floor=n~=nil and type(n.y)=="number"and n.y>=0.7
end
local ux,uy,uz=dx/dR,dy/dR,dz/dR
local a=ux*ux+uz*uz
if a<1e-6 then return free,floor end
for _,c in ipairs(ef or{})do
local ox,oz=x-c.x,z-c.z
local b=2*(ox*ux+oz*uz)
local gO=ox*ox+oz*oz-c.r*c.r
local t=nil
if gO<=0 then
if b<0 and not c.soft then t=0 end
else
local e3=b*b-4*a*gO
if e3>=0 then
local t0=(-b-math.sqrt(e3))/(2*a)if t0>0 then t=t0 end
end
end
if t~=nil and t<free then
local gP=y+uy*t
if gP>=c.lo and gP<=c.hi then free,floor=t,false end
end
end
return free,floor
end
local holding=false
local function put(ew,x,y,z)if ew==nil then return end
ew.x,ew.y,ew.z=x,y,z
end
local ci=0.3
local bB=0.45
local J={px=0,py=0,pz=0,fx=0,fy=0,fz=0}G.cam=J
local dl={pos={},focus={},curPos={},curFocus={},goalPos={},goalFocus={}}
local cj,cx=false,nil
local function dS(s)for key,into in pairs(dl)do
local from=s[key]if from~=nil then into.x,into.y,into.z=from.x,from.y,from.z
else into.x=nil end
end
cx=s.yaw
cj=true
end
local function cy(s)if not cj then return end
cj=false
for key,from in pairs(dl)do
local into=s[key]if into~=nil and from.x~=nil then
into.x,into.y,into.z=from.x,from.y,from.z
end
end
if cx~=nil then s.yaw=cx end
end
local function b2(gQ,py,gR,gS,gT,gU,cut)
local s=gLakituState
if s==nil then return false end
if not holding then dS(s)end
if cut then
J.px,J.py,J.pz=gQ,py,gR
J.fx,J.fy,J.fz=gS,gT,gU
else
J.px=J.px+(gQ-J.px)*ci
J.py=J.py+(py-J.py)*ci
J.pz=J.pz+(gR-J.pz)*ci
J.fx=J.fx+(gS-J.fx)*bB
J.fy=J.fy+(gT-J.fy)*bB
J.fz=J.fz+(gU-J.fz)*bB
J.px,J.py,J.pz=a1(J.fx,J.fy,J.fz,J.px,J.py,J.pz)end
put(s.pos,J.px,J.py,J.pz)put(s.curPos,J.px,J.py,J.pz)put(s.goalPos,J.px,J.py,J.pz)put(s.focus,J.fx,J.fy,J.fz)put(s.curFocus,J.fx,J.fy,J.fz)put(s.goalFocus,J.fx,J.fy,J.fz)s.posHSpeed,s.posVSpeed=0,0
s.focHSpeed,s.focVSpeed=0,0
s.yaw=bA(J.fx,J.fz,J.px,J.pz)holding=true
if cut then OF.util.optional("skip_camera_interpolation",nil)end
return true
end
local function release()if not holding then return false end
holding=false
local s=gLakituState
if s==nil then return false end
cy(s)s.posHSpeed,s.posVSpeed=cL,cM
s.focHSpeed,s.focVSpeed=cN,cO
OF.util.optional("skip_camera_interpolation",nil)return true
end
function G.holds_camera()return holding
end
local function aO(from,to,step)
local d=fold(to-from)if d>step then d=step elseif d<-step then d=-step end
return fold(from+d)end
local dC=650
local dd=-0x0A00
local bC=100
local ex=0x30
local eF=70
local dT=80
local function bD(at,cut)
local e4=play.follow
if e4==nil then return false end
local x,y,z,yaw,_,_,_,_,jump=aV(e4,at)if x==nil then return false end
if jump then cut=true end
local gi,gj,gk=x,y+bC,z
local want=fold(yaw+play.t*ex)if cut then play.camYaw=want end
play.camYaw=aO(play.camYaw,want,0x280)
local gl,py,gm=cr(gi,gj,gk,-dC,dd,play.camYaw)gl,py,gm=a1(gi,gj,gk,gl,py,gm)return b2(gl,py,gm,gi,gj,gk,cut)end
G.BALL_SHOT={back=950,most=1500,spread=0.45,tilt=0x0C00,near=2600,lead=0.3}
local function b_(at,cut)
local eC,by,e5,_,_,_,_,_,_,fC=G.prop_at(play.ball or"",at)if eC==nil then return bD(at,cut)end
if fC then cut=true end
local B=G.BALL_SHOT
local fD,fE,fF=eC,by,e5
local cK=0
local want=nil
if play.follow~=nil then
local x,y,z=aV(play.follow,at)if x~=nil then
cK=math.sqrt((eC-x)^2+(e5-z)^2)if cK<B.near then
if cK>dT then want=bA(x,z,eC,e5)end
fD=eC+(x-eC)*B.lead
fE=math.max(by,y+bC)+(by-math.max(by,y+bC))*(1-B.lead)fF=e5+(z-e5)*B.lead
end
end
end
if want==nil then want=fold(play.camYaw+ex)end
if cut then play.camYaw=want end
play.camYaw=aO(play.camYaw,want,G.KILL_TURN)
local back=math.min(B.most,B.back+math.min(cK,B.near)*B.spread)
local gn,py,gp=cr(fD,fE,fF,-back,-B.tilt,play.camYaw)gn,py,gp=a1(fD,fE,fF,gn,py,gp)return b2(gn,py,gp,fD,fE,fF,cut)end
G.ball_shot=b_
G.KILL_BACK_LEAST,G.KILL_BACK_MOST=600,900
G.KILL_TILT=0x0C00
G.KILL_TURN=0x0222
G.KILL_EYE=120
G.KILL_KEEP_YAW,G.KILL_KEEP_PITCH=0x0C00,0x0800
G.KILL_AIM_TURN=0x0500
G.KILL_OTS={back=380,up=150,side=85,tilt=0x0500}
local function cs(v,fX,room)
local d=fold(v-fX)if d>room then d=room elseif d<-room then d=-room end
return fold(fX+d)end
G.killAim={}
function G.kill_aim(hv,hw,hA,hB,vy,vz,at)
local hC,hD,hE=hv,hw+G.KILL_EYE,hA
local dx,dy,dz=hB-hC,(vy+80)-hD,vz-hE
local eg=math.sqrt(dx*dx+dz*dz)
local e6=eg>1 and atan2s(dz,dx)or(play.camYaw or 0)
local e7=atan2s(math.max(eg,1),dy)
local eh,eD,real=G.aim_at(play.killer,at)if not real or eh==nil then eh,eD=e6,e7 end
local gq,gr=eh,eD
eh=cs(eh,e6,G.KILL_KEEP_YAW)eD=cs(eD,e7,G.KILL_KEEP_PITCH)
local d=G.killAim
d.toY,d.toP,d.rawY,d.rawP,d.real,d.ay,d.ap=e6,e7,gq,gr,real,eh,eD
return eh,eD,eg
end
G.KILL_FP_FOV=70
function G.kill_lens(at)
local hF,gV,e8=G.view_at(play.killer,at)if hF==nil then return false end
if e8==nil then
local shape=G.weapon_at(play.killer,at)
local W=OF.wpnanim
local spec=W~=nil and W.ads_spec~=nil and W.ads_spec(shape)or nil
local gs=spec~=nil and(1+(spec.zoom-1)*(gV or 0))or 1
e8=G.KILL_FP_FOV/gs
end
if not OF.util.asks(OF.modifiers,"lens_fov")then return false end
OF.modifiers.lens_fov(true,e8,"replaykill")play.fovHeld=true
return true
end
function G.pov_hands()if play.kind~="kill"or not play.fp or not play.armed or play.killer==nil then return nil end
local at=play.shown or play.from
local shape,fG,gt,gu=G.weapon_at(play.killer,at)if shape==nil then return nil end
local _,gW=G.view_at(play.killer,at)return play.killer,shape,fG,gt,gW or 0,gu
end
function G.view_shot(at)
local e9,shape,_,_,_,gv=G.pov_hands()
local i=math.floor(at+0.5)if e9==nil or not gv or play.shotShown==i then return false end
play.shotShown=i
if not OF.util.asks(OF.arms,"fx_shot")then return false end
G.ownSpawn=true
local ok=pcall(OF.arms.fx_shot,e9,shape,true)G.ownSpawn=false
return ok
end
local function dU(at,cut)
local kx,ky,kz,_,_,_,_,_,fH=aV(play.killer,at)
local vx,hG,hH,_,_,_,_,_,fI=aV(play.victim,at)if kx==nil or vx==nil then
play.follow=play.victim
return bD(at,cut)end
if fH or fI then cut=true end
local gX,gY,fJ=G.kill_aim(kx,ky,kz,vx,hG,hH,at)if cut or play.camPitch==nil then play.camYaw,play.camPitch=gX,gY end
play.camYaw=aO(play.camYaw,gX,G.KILL_AIM_TURN)play.camPitch=aO(play.camPitch,gY,G.KILL_AIM_TURN)
local m=gMarioStates[play.killer]
local fa=m~=nil and m.marioObj~=nil and m.marioObj.header.gfx or nil
local scale=tonumber(fa~=nil and fa.scale~=nil and fa.scale.y or 1)or 1
local ey=math.max(fJ,400)if play.fp then
local gZ,g_,g0=kx,ky+G.KILL_EYE*scale,kz
local yaw,ez=play.camYaw,play.camPitch
if play.armed then
local ry,rp,real=G.aim_at(play.killer,at)if real and ry~=nil then yaw,ez=ry,rp end
G.kill_lens(at)end
local hI,hJ,hK=cr(gZ,g_,g0,ey,ez,yaw)return b2(gZ,g_,g0,hI,hJ,hK,cut)end
local g1=G.KILL_OTS
local hx,hy,hz=kx,ky+G.KILL_EYE*scale,kz
local fc,py,fd=cr(hx,hy+g1.up*scale,hz,-g1.back*scale,-g1.tilt,play.camYaw)
local fe=bz(play.camYaw+0x4000)fc=fc+g1.side*math.sin(fe)fd=fd+g1.side*math.cos(fe)
local hL,hM,hN=cr(hx,hy,hz,ey,play.camPitch,play.camYaw)fc,py,fd=a1(hx,hy,hz,fc,py,fd)return b2(fc,py,fd,hL,hM,hN,cut)end
local function c4()if OF.util.asks(OF.spectate,"driving")and OF.spectate.driving()then
return true
end
if OF.util.asks(OF.camera,"driving")and OF.camera.driving()then
return true
end
return false
end
local bE={}for _,name in ipairs({"HUD_DISPLAY_FLAG_LIVES","HUD_DISPLAY_FLAG_COIN_COUNT","HUD_DISPLAY_FLAG_STAR_COUNT","HUD_DISPLAY_FLAG_CAMERA_AND_POWER","HUD_DISPLAY_FLAG_CAMERA","HUD_DISPLAY_FLAG_POWER","HUD_DISPLAY_FLAG_TIMER","HUD_DISPLAY_FLAG_KEYS"})do
local value=_G[name]if type(value)=="number"then bE[#bE+1]=value end
end
G.HUD_BITS=bE
G.HUD_HOLDER="replay"
local dm=false
local function c5(on)if not on and not dm then return end
dm=on
if not OF.util.asks(OF.util,"hud_hide")then return end
for _,bit in ipairs(bE)do
OF.util.hud_hide(bit,G.HUD_HOLDER,on)end
end
local function start(kind,g2,bd,b0)if play.kind~=nil then return false,"already playing"end
if OF.util.asks(OF.director,"yield")then OF.director.yield()end
if c4()then return false,"another camera has the picture"end
b0=b0 or 0
local ei=b0*(1/G.SLOW-1)
local ct=written-G.held()
local hf,ht=G.heldFrom,G.endedAt
if hf~=nil and ht~=nil then
if bd>=hf and bd<=ht then bd=hf end
if bd>ht and ht>ct then ct=ht end
end
if kind~="kill"and bd>written-1 then bd=written-1 end
local from=bd-math.floor(g2-ei)if from<ct then from=ct end
local c6=bd-from
if c6<G.LEAST then return false,"nothing recorded"end
if b0>math.floor(c6/3)then b0=math.floor(c6/3)end
play.kind=kind
G.heldFrom,G.endedAt=written,nil
play.from=from
play.span=c6
play.slow=b0
play.len=math.floor(c6-b0+b0/G.SLOW+0.5)play.t=0
play.shown=from
play.started=OF.util.optional("get_global_timer",0)or 0
if G.fx~=nil then G.fx.shownTo=from end
cw()bK()for s0=0,ab-1 do
local o=U[s0]if o~=nil then eT(o,s0,from)end
end
b7(from)return true
end
function G.stop()if play.kind==nil and not holding then return false end
if play.kind~=nil then G.endedAt=written end
play.kind=nil
play.follow,play.killer,play.victim,play.fp,play.catch=nil,nil,nil,nil,nil
play.ball,play.untilSec,play.ownLens=nil,nil,nil
play.fixed.on=false
play.armed,play.ownGun,play.ownGunL,play.shotShown=nil,nil,nil,nil
if play.fovHeld then
play.fovHeld=false
if OF.util.asks(OF.modifiers,"lens_fov")then OF.modifiers.lens_fov(false,nil,"replaykill")end
end
G.eyes_back()a9()aM()release()c5(false)return true
end
function G.decider()
local modes=OF.gamemodes
local mode=modes~=nil and OF.util.asks(modes,"current")and modes.current()or nil
if mode~=nil and type(mode.replayDecider)=="function"then
local ok,dV=pcall(mode.replayDecider)if ok and type(dV)=="number"then return dV end
end
if modes~=nil and OF.util.asks(modes,"winners")then
local list=modes.winners()if list[1]~=nil then return list[1]end
end
local dW=G.last_scorer()if dW~=nil then return dW end
return 0
end
function G.start_ending()if OF.output_muted~=nil and OF.output_muted("start")then return false end
local frames=G.end_frames()if frames<=0 then return false,"off"end
local gw=OF.groups.sees_round(0)or inside(0)if not gw then return false,"not taking part"end
if play.kind=="point"then G.stop()end
local ok,why=start("end",frames,written,G.SLOW_TAIL)if not ok then return false,why end
play.ball=G.ball_of_mode()play.follow=G.decider()if P[ad(play.follow,play.from)]~=1 then
for s=0,ab-1 do
if P[ad(s,play.from)]==1 then
play.follow=s
break
end
end
end
return true
end
function G.first_of_mode()
local modes=OF.gamemodes
local mode=modes~=nil and OF.util.asks(modes,"current")and modes.current()or nil
local list=mode~=nil and mode.replayFirst or nil
if type(list)=="function"then
local ok,ff=pcall(list)list=ok and ff or nil
end
if type(list)~="table"then return nil end
return list
end
function G.ball_of_mode()
local modes=OF.gamemodes
local mode=modes~=nil and OF.util.asks(modes,"current")and modes.current()or nil
local name=mode~=nil and mode.replayBall or nil
if type(name)=="function"then
local ok,fg=pcall(name)name=ok and fg or nil
end
if type(name)~="string"then return nil end
return name
end
G.POINT_FRAMES=75
G.pointHoldUntil=nil
function G.point_hold()return G.POINT_FRAMES/30
end
function G.start_point(de,ej,frames,ao,cD,bF)if OF.output_muted~=nil and OF.output_muted("start")then return false end
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.ACTIVE then return false,"no live round"end
local gx=OF.groups.sees_round(0)or inside(0)if not gx then return false,"not taking part"end
if type(ao)=="number"then
G.pointHoldUntil=type(cD)=="number"and cD or ao
end
frames=frames or G.POINT_FRAMES
if type(ao)=="number"then
local left=math.floor((ao-modes.since_start())*30)if left<frames then frames=left end
if frames<G.LEAST then return false,"no time left for it"end
end
bF=type(bF)=="table"and bF or{}
local fK=type(bF.endAt)=="number"and math.min(written,math.floor(bF.endAt))or written
local ok,why=start("point",frames,fK,type(bF.tail)=="number"and bF.tail or G.SLOW_TAIL)if not ok then return false,why end
play.ownLens=type(bF.ownLens)=="function"and bF.ownLens or nil
play.untilSec=type(ao)=="number"and ao or nil
play.ball=ej or G.ball_of_mode()play.follow=de
if play.follow==nil or P[ad(play.follow,play.from)]~=1 then
play.follow=nil
for s=0,ab-1 do
if P[ad(s,play.from)]==1 then play.follow=s break end
end
end
return true
end
function G.point_held()
local modes=OF.gamemodes
local c7=G.pointHoldUntil
if c7==nil then return play.kind=="point"end
if modes==nil or modes.state()~=modes.ACTIVE or modes.since_start()>=c7 then
G.pointHoldUntil=nil
return play.kind=="point"end
return true
end
local aR=nil
function G.hold_moment(m)
local modes=OF.gamemodes
if m==nil or m.playerIndex~=0 or modes==nil or modes.state()~=modes.MOMENT or not inside(0)then
aR=nil
return false
end
if aR==nil then aR={x=m.pos.x,y=m.pos.y,z=m.pos.z}end
if OF.util.asks(OF.input,"hold")then OF.input.hold(m)end
m.pos.x,m.pos.y,m.pos.z=aR.x,aR.y,aR.z
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
if(m.invincTimer or 0)<2 then m.invincTimer=2 end
m.hurtCounter=0
return true
end
function G.hold_mario(m)if G.hold_moment(m)then return true end
if m==nil or m.playerIndex~=0 or not G.point_held()or not inside(0)then return false end
if OF.util.asks(OF.input,"hold")then OF.input.hold(m)end
if(m.invincTimer or 0)<2 then m.invincTimer=2 end
m.hurtCounter=0
return true
end
G.WATCH_FRAMES=8*30
function G.start_watch(b9,frames)if OF.output_muted~=nil and OF.output_muted("start")then return false end
if b9==nil then return false,"Watch somebody first."end
if not G.recording()then return false,"Instant replay works inside a running round."end
local ok,why=start("watch",frames or G.WATCH_FRAMES,written,0)if not ok then return false,why end
play.follow=b9
return true
end
function G.start_kill(ai,cz,late)if OF.output_muted~=nil and OF.output_muted("start")then return false end
if not G.kill_cam_on()then return false,"off"end
if ai==nil or ai==0 then return false,"nobody"end
local frames=G.KILL_FRAMES-math.max(late or 0,0)
local ok,why=start("kill",frames,cz+G.KILL_TAIL,G.KILL_SLOW_TAIL)if not ok then return false,why end
play.killer,play.victim,play.follow=ai,0,0
play.fp=(gFirstPersonCamera~=nil and gFirstPersonCamera.enabled==true)or G.fpsHeld~=nil
or(OF.util.asks(OF.shooter,"kit_here")and OF.shooter.kit_here()==true)if G.armed_in(ai,play.from,play.span)then
local at=cz
for i=cz,play.from,-1 do
local _,_,_,gy=G.weapon_at(ai,i)if gy then at=i break end
end
play.fp=G.view_at(ai,at)==true
play.armed=true
end
play.ownGun=ax["gun"..ai]play.ownGunL=ax["gunL"..ai]play.shotShown=nil
return true
end
function G.start_catch(a7)if OF.output_muted~=nil and OF.output_muted("start")then return false end
if not G.kill_cam_on()then return false,"off"end
if a7==nil or a7==0 then return false,"nobody"end
local ok,why=start("kill",G.KILL_FRAMES,written,G.KILL_SLOW_TAIL)if not ok then return false,why end
play.killer,play.victim,play.follow=a7,0,0
play.catch=true
play.fp=(gFirstPersonCamera~=nil and gFirstPersonCamera.enabled==true)or G.fpsHeld~=nil
return true
end
local ap={by=nil,at=-9999}G.killNote=ap
local function now()return OF.util.optional("get_global_timer",0)or 0
end
function G.note_killer(ca)if type(ca)~="number"then return false end
ap.by,ap.at=ca,now()return true
end
function G.tell_victim(df)
local gz=OF.util.local_from_global(df)if gz==nil or gz==0 then return false end
return OF.util.send_raw(gz,{ofp=G.PACKET_WHO})end
local eA={}for _,name in ipairs({"ACT_STANDING_DEATH","ACT_DEATH_ON_BACK","ACT_DEATH_ON_STOMACH","ACT_ELECTROCUTION","ACT_SUFFOCATION","ACT_QUICKSAND_DEATH","ACT_DROWNING","ACT_WATER_DEATH"})do
local value=_G[name]if type(value)=="number"then eA[value]=true end
end
function G.dying(m)return m~=nil and eA[m.action]==true
end
local bn=nil
local bG=-9999
local skipped={}
local function ck()
local any=false
for i=0,ab-1 do
local gA=gNetworkPlayers[i]if gA~=nil and gA.connected and inside(i)then
any=true
if not skipped[gA.globalIndex]then return false end
end
end
return any
end
function G.extra_frames()
local frames=G.end_frames()if frames<=G.END_FRAMES then return 0 end
if ck()then return 0 end
return frames-G.END_FRAMES
end
function G.skip()if play.kind==nil then return false end
local kind=play.kind
G.stop()if kind=="end"then
local g3=gNetworkPlayers[0]if OF.util.is_host()then
if g3~=nil then skipped[g3.globalIndex]=true end
else
OF.util.send_to_host({ofp=G.PACKET_SKIP})end
end
return true
end
function G.plausible_killer(cb)if type(cb)~="number"then return false end
local li=OF.util.local_from_global(cb)if li==nil or li==0 then return false end
local fL,me=gNetworkPlayers[li],gNetworkPlayers[0]if fL==nil or me==nil or not fL.connected then return false end
if fL.currLevelNum~=me.currLevelNum or fL.currAreaIndex~=me.currAreaIndex then return false end
return inside(li)end
local function dX(data)if type(data)~="table"then return end
if data.ofp==G.PACKET_WHO then
local by=tonumber(data.from)if G.plausible_killer(by)then G.note_killer(by)end
elseif data.ofp==G.PACKET_SKIP then
if not OF.util.is_host()then return end
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.MOMENT then return end
local _,dY=OF.util.asked_by(data)if dY~=nil then skipped[dY]=true end
end
end
local bf=nil
local b3=nil
local function dZ()return OF.util.menu_has_screen()end
function G.b_pressed(m)
local dn=m.controller.buttonPressed or 0
if OF.util.has_flag(dn,B_BUTTON)or OF.util.has_flag(dn,A_BUTTON)then return true end
local A=OF.arms
if A~=nil and A.pad~=nil and OF.util.asks(A,"pad_fresh")and A.pad_fresh()then
return OF.util.has_flag(A.pad.edge or 0,B_BUTTON)or OF.util.has_flag(A.pad.edge or 0,A_BUTTON)end
return false
end
G.EFFECT_BHVS={}G.EFFECT_IDS={}for _,name in ipairs({"id_bhvExplosion","id_bhvBobombBullyDeathSmoke","id_bhvSparkleSpawn","id_bhvWhitePuff1","id_bhvWhitePuff2","id_bhvWhitePuffExplosion","id_bhvMistParticleSpawner","id_bhvHorStarParticleSpawner","id_bhvTriangleParticleSpawner","id_bhvBreakBoxTriangle","id_bhvWaterSplash","id_bhvWaterDroplet","id_bhvGoldenCoinSparkles","id_bhvCoinSparkles","id_bhvStarKeyCollectionPuffSpawner","id_bhvSparkle"})do
local v=rawget(_G,name)if type(v)=="number"then
G.EFFECT_BHVS[v]=true
G.EFFECT_IDS[#G.EFFECT_IDS+1]=v
end
end
function G.is_effect(o)for i=1,#G.EFFECT_IDS do
if obj_has_behavior_id(o,G.EFFECT_IDS[i])~=0 then return true end
end
return false
end
G.EFFECTS_MOST=256
local fx={n=0,at={},bhv={},model={},x={},y={},z={},shownTo=nil,spawning=false}G.fx=fx
function G.note_effect(bhv,model,x,y,z,at)if fx.spawning or not G.EFFECT_BHVS[bhv]or not G.recording()then return false end
local k=fx.n%G.EFFECTS_MOST+1
fx.n=fx.n+1
fx.at[k],fx.bhv[k],fx.model[k],fx.x[k],fx.y[k],fx.z[k]=at or aE(),bhv,model,x,y,z
return true
end
do
local dp={}for j=0,G.FX_SLOTS-1 do dp[j]={fx=true}end
local c8=0
function G.track(o,model,now,gB,owner)if G.ownSpawn then return nil end
if o==nil or o.activeFlags==nil or o.activeFlags==0 then return nil end
if not G.recording()then
if play.kind~=nil then G.hide_live(o)end
return nil
end
local best,d_,cl=nil,nil,nil
for j=0,G.FX_SLOTS-1 do
local w=O[a5+j]if w~=nil and w.obj==o then best=a5+j break end
end
for j=0,G.FX_SLOTS-1 do
if best~=nil then break end
local p=a5+j
local w=O[p]if w==nil then best=p break end
if not aL(w)then
if w.boomed then G.note_boom(p,aE()-1)end
O[p]=nil
best=p
break
end
if cl==nil or w.born<cl then d_,cl=p,w.born end
end
if best==nil then best=d_ end
if model==nil then model=OF.util.optional("obj_get_model_id_extended",nil,o)end
local w=dp[best-a5]c8=c8+1
w.obj,w.model,w.now,w.boom,w.boomed,w.fresh,w.born=o,model,now==true,gB,false,true,c8
w.sync=tonumber(o.oSyncID)or 0
w.owner=type(owner)=="number"and owner or-1
w.hx,w.hy,w.hz=o.oHomeX,o.oHomeY,o.oHomeZ
O[best]=w
if play.kind~=nil then G.hide_live(o)end
if aJ==a4()and written>0 then
local index=written-1
ag(best,o,model,index)a0(best,index)G.qown[X(best,index)]=w.owner+1
if w.now then w.fresh=false end
end
return best
end
end
G.BOOM_UP=100
function G.note_boom(p,at)
local w=O[p]if w~=nil then w.boomed=false end
if type(id_bhvExplosion)~="number"or type(E_MODEL_EXPLOSION)~="number"or at<0 then return false end
local k=X(p,at)if R[k]<1 then return false end
local x,y,z=qx[k],qy[k]+G.BOOM_UP,qz[k]if play.kind~=nil then
local e=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvExplosion)
local guard=0
while e~=nil and guard<32 do
guard=guard+1
local dx,dy,dz=(e.oPosX or 0)-qx[k],(e.oPosY or 0)-qy[k],(e.oPosZ or 0)-qz[k]if dx*dx+dy*dy+dz*dz<250*250 then G.hide_live(e)end
e=OF.util.optional("obj_get_next_with_same_behavior_id",nil,e)end
end
return G.note_effect(id_bhvExplosion,E_MODEL_EXPLOSION,x,y,z,at)end
function G.effects_frame(at)
local ek=math.floor(at+0.5)
local from=fx.shownTo
fx.shownTo=ek
if from==nil or ek<=from then return 0 end
local spawned=0
local first=math.max(1,fx.n-G.EFFECTS_MOST+1)fx.spawning=true
for n=first,fx.n do
local k=(n-1)%G.EFFECTS_MOST+1
local i=fx.at[k]if i~=nil and i>from and i<=ek then
if OF.util.asks(OF.slots,"spawn_non_sync")then
local o=OF.slots.spawn_non_sync(fx.bhv[k],fx.model[k],fx.x[k],fx.y[k],fx.z[k],nil)if o~=nil then G.ownFx[o]=true end
spawned=spawned+1
end
end
end
fx.spawning=false
return spawned
end
G.SOUNDS_MOST=96
do
local aG={n=0,at={},name={},seat={},vol={},shownTo=nil,playing=false}G.snd=aG
function G.note_sound(name,src,volume)if aG.playing or type(name)~="string"or written==0 or not G.recording()then return false end
local fh=0
if type(src)=="number"then fh=src elseif src~=nil then return false end
local k=aG.n%G.SOUNDS_MOST+1
aG.n=aG.n+1
aG.at[k],aG.name[k],aG.seat[k],aG.vol[k]=aE(),name,fh,volume or 1
return true
end
function G.sounds_frame(at)
local c9=math.floor(at+0.5)
local from=aG.shownTo
aG.shownTo=c9
if play.t==0 or from==nil or from>c9 then from=c9-1 end
if c9<=from or G.livePlay==nil or aG.n==0 then return 0 end
local played=0
aG.playing=true
for n=math.max(1,aG.n-G.SOUNDS_MOST+1),aG.n do
local k=(n-1)%G.SOUNDS_MOST+1
local i=aG.at[k]if i~=nil and i>from and i<=c9 then
local o=U[aG.seat[k]]if o~=nil and G.standin_alive(o)then
pcall(G.livePlay,aG.name[k],o,aG.vol[k])played=played+1
end
end
end
aG.playing=false
return played
end
end
G.LINES_MOST=96
local lines={}
local ak=false
G.lines=lines
local function cE(index)return index%al+1 end
function G.note_line(kind,g4,g5,g6,g7,hO,hP,hQ,hR,hS,g8,g9)if ak or written==0 or not G.recording()then return false end
local index=written-1
local k=cE(index)
local e=lines[k]if e==nil or e.at~=index then
e=e or{}e.at,e.n,e.closed=index,0,false
lines[k]=e
end
if e.closed then return false end
local first=e[1]if e.n>0 and first[1]==kind and first[2]==g4 and first[3]==g5 and first[4]==g6 and first[5]==g7 then
e.closed=true
return false
end
if e.n>=G.LINES_MOST then return false end
e.n=e.n+1
local r=e[e.n]or{}e[e.n]=r
r[1],r[2],r[3],r[4],r[5],r[6],r[7],r[8],r[9],r[10],r[11],r[12]=kind,g4,g5,g6,g7,hO,hP,hQ,hR,hS,g8,g9
return true
end
function G.draw_lines()if play.kind==nil then return 0 end
local index=math.floor((play.shown or play.from)+0.5)
local e=lines[cE(index)]if e==nil or e.at~=index then return 0 end
ak=true
local hX=OF.util
for j=1,e.n do
local r=e[j]if r[1]=="line"and G.liveLine~=nil then
pcall(G.liveLine,{x=r[2],y=r[3],z=r[4]},{x=r[5],y=r[6],z=r[7]},r[8],r[9],r[10],r[11],r[12])elseif r[1]=="ring"and G.liveRing~=nil then
pcall(G.liveRing,{x=r[2],y=r[3],z=r[4]},r[5],r[6],r[7],r[8],r[9],r[10],r[11],r[12])end
end
ak=false
return e.n
end
function G.wrap_recorders()
local fY=OF.util
if fY~=nil and G.liveLine==nil and type(fY.world_line)=="function"then
local live=fY.world_line
G.liveLine=live
fY.world_line=function(from,to,size,r,g,b,a)if from~=nil and to~=nil then
G.note_line("line",from.x,from.y,from.z,to.x,to.y,to.z,size,r,g,b,a)end
if play.kind~=nil and not ak then return false end
return live(from,to,size,r,g,b,a)end
end
if fY~=nil and G.liveRing==nil and type(fY.world_ring)=="function"then
local live=fY.world_ring
G.liveRing=live
fY.world_ring=function(at,d0,da,size,r,g,b,a,style)if at~=nil then G.note_line("ring",at.x,at.y,at.z,d0,da,size,r,g,b,a,style)end
if play.kind~=nil and not ak then return false end
return live(at,d0,da,size,r,g,b,a,style)end
end
local A=OF.arms
if A~=nil and G.livePlay==nil and type(A.play)=="function"then
local live=A.play
G.livePlay=live
A.play=function(name,src,volume)G.note_sound(name,src,volume)return live(name,src,volume)end
end
local S=OF.slots
if S~=nil and G.liveSpawn==nil and type(S.spawn_non_sync)=="function"then
local live=S.spawn_non_sync
G.liveSpawn=live
S.spawn_non_sync=function(bhv,e,x,y,z,fn,must)if G.EFFECT_BHVS[bhv]then
G.note_effect(bhv,e,x,y,z)
local o=live(bhv,e,x,y,z,fn,must)if o~=nil and play.kind~=nil and not fx.spawning then G.hide_live(o)end
return o
end
return live(bhv,e,x,y,z,fn,must)end
end
return G.liveLine~=nil
end
local function cA()
local m=gMarioStates[0]
local modes=OF.gamemodes
if play.kind=="kill"then
if modes.state()~=modes.ACTIVE or(not G.dying(m)and not play.catch)or OF.util.optional("is_transition_playing",false)then
return G.stop()end
end
if m~=nil and m.controller~=nil and not dZ()and G.b_pressed(m)then
return G.skip()end
if play.t>=play.len then
return G.stop()end
if play.kind=="point"and play.untilSec~=nil and modes~=nil and modes.state()==modes.ACTIVE
and modes.since_start()>=play.untilSec then
return G.stop()end
local at=G.cursor(play.t)play.shown=at
for s=0,ab-1 do
local o=U[s]if o~=nil then
local ha=gNetworkPlayers[s]if not G.standin_alive(o)then
U[s]=nil
elseif ha==nil or not ha.connected then
OF.util.optional("obj_mark_for_deletion",nil,o)U[s]=nil
else
eT(o,s,at)if play.kind=="kill"and play.fp and s==play.killer then
local fi=o.header.gfx.node
local flags=tonumber(fi.flags)or 0
if not OF.util.has_flag(flags,N)then fi.flags=flags+N end
end
end
end
end
b7(at)
local cut=play.t==0
G.effects_frame(at)G.particles_frame(at)G.sounds_frame(at)if play.ownLens~=nil then
local ok,hb,py,hT,hc,hU,hV,c=pcall(play.ownLens,at,cut)if ok and type(hb)=="number"and type(hc)=="number"then
b2(hb,py,hT,hc,hU,hV,cut or c==true)else
b_(at,cut)end
elseif play.fixed.on then
local L=play.fixed
b2(L.px,L.py,L.pz,L.fx,L.fy,L.fz,true)elseif play.kind=="kill"then
dU(at,cut)G.view_shot(at)elseif play.ball~=nil then b_(at,cut)else bD(at,cut)end
c5(true)play.t=play.t+1
return true
end
function G.left_round()
local hd=OF.groups
if not OF.util.asks(hd,"has_list")or not OF.util.asks(hd,"sees_round")then return false end
return hd.has_list(hd.MODE)and not hd.sees_round(0)end
local function update()
local modes=OF.gamemodes
if modes==nil then return end
local aT=modes.state()
local fj=G.ring
if not fj.made and aT~=modes.OFF then fj.step(G.RING_PER_FRAME)end
local left=G.left_round()if aT==modes.ACTIVE and not left then
if play.kind==nil and(G.end_frames()>0 or G.kill_cam_on())then G.spare_step()end
elseif(aT~=modes.MOMENT or left)and(next(G.seatSpare)~=nil or next(G.propSpare)~=nil)then
G.drop_spares()end
if aT~=bf then
if aT==modes.MOMENT and bf==modes.ACTIVE then
skipped={}G.start_ending()elseif aT==modes.ACTIVE and bf~=modes.ACTIVE then
G.empty()b3=nil
end
if aT~=modes.MOMENT and aT~=modes.ACTIVE then
G.stop()G.empty()ap.by,ap.at=nil,-9999
bn=nil
end
bf=aT
end
if G.recording()then
local t=now()if b3~=nil and t-b3>1 and t-b3<=G.GAP_FILL then
for _=1,t-b3-1 do b5()end
end
b3=t
bU()end
local m=gMarioStates[0]if aT==modes.ACTIVE and G.dying(m)then
if bn==nil then
bn=written
bG=now()end
if play.kind==nil and ap.by~=nil
and now()-ap.at<=G.KILL_FRESH
and now()-bG<=G.KILL_LATE then
local fk=OF.util.local_from_global(ap.by)ap.by=nil
G.start_kill(fk,bn,now()-bG)end
else
bn=nil
end
if play.kind~=nil and left then G.stop()end
if play.kind~=nil then cA()end
G.fps_frame()end
G.fpsHeld=nil
function G.fps_wants_off()if play.kind~=nil then return true end
if OF.util.asks(OF.director,"wants_eyes_off")and OF.director.wants_eyes_off()then return true end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)then
return true
end
local kit=OF.kit
if kit~=nil and OF.util.asks(kit.more,"start_bullet")and kit.more.bullet~=nil then return true end
return false
end
function G.fps_frame()if OF.util.binding("set_first_person_enabled")==nil or gFirstPersonCamera==nil then
return false
end
if G.fps_wants_off()then
if gFirstPersonCamera.enabled==true then
if G.fpsHeld==nil then
local mods=OF.modifiers
G.fpsHeld={dressed=mods~=nil and mods.eyesHeld~=nil}end
OF.util.optional("set_first_person_enabled",nil,false)return true
end
return false
end
if G.fpsHeld~=nil then
local fl=G.fpsHeld
G.fpsHeld=nil
local mods=OF.modifiers
if type(fl)=="table"and fl.dressed==true
and(mods==nil or mods.eyesHeld==nil)then
return true
end
OF.util.optional("set_first_person_enabled",nil,true)return true
end
return false
end
do
local function cI()if not holding then return false end
local s=gLakituState
if s==nil then return false end
put(s.pos,J.px,J.py,J.pz)put(s.curPos,J.px,J.py,J.pz)put(s.goalPos,J.px,J.py,J.pz)put(s.focus,J.fx,J.fy,J.fz)put(s.curFocus,J.fx,J.fy,J.fz)put(s.goalFocus,J.fx,J.fy,J.fz)s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
s.yaw=bA(J.fx,J.fz,J.px,J.pz)return true
end
G.reassert_lens=cI
end
local function cc(m)if play.kind==nil or m==nil or m.marioObj==nil then return end
if m.playerIndex==0 then G.reassert_lens()end
local fm=m.marioObj.header.gfx.node
local flags=tonumber(fm.flags)or 0
if not OF.util.has_flag(flags,N)then
fm.flags=flags+N
end
end
local aq={}
local eE={under=aq}
function G.caption_name(name)return OF.util.plain(tostring(name or""))end
G.NAME_LIFT,G.NAME_FADE,G.NAME_FAR=185,3500,5000
G.NAME_LEAST,G.NAME_MOST=0.85,1.5
local aA,bH={x=0,y=0,z=0},{x=0,y=0,z=0}
function G.blanks_tags()return play.kind~=nil
end
function G.name_spot(s)
local o=U[s]if not G.standin_alive(o)then return nil end
local dq=o.header.gfx
if OF.util.has_flag(tonumber(dq.node.flags)or 0,N)then return nil end
local sy=dq.scale~=nil and tonumber(dq.scale.y)or 1
aA.x,aA.y,aA.z=dq.pos.x,dq.pos.y+G.NAME_LIFT*(sy or 1),dq.pos.z
if not OF.util.world_screen(aA,bH)then return nil end
local L=gLakituState
local dx,dy,dz=aA.x-L.pos.x,aA.y-L.pos.y,aA.z-L.pos.z
return bH.x,bH.y,math.sqrt(dx*dx+dy*dy+dz*dz)end
G.nameBoxes={}
function G.name_place(x0,y0,w,h)
local aa=G.nameBoxes
for _=1,8 do
local fZ=false
for i=1,#aa,4 do
if x0<aa[i+2]and x0+w>aa[i]and y0<aa[i+3]and y0+h>aa[i+1]then
y0=aa[i+1]-h-2
fZ=true
end
end
if not fZ then break end
end
local n=#aa
aa[n+1],aa[n+2],aa[n+3],aa[n+4]=x0,y0,x0+w,y0+h
return y0
end
function G.draw_names()if play.kind==nil then return 0 end
local cF=G.nameBoxes
for i=#cF,1,-1 do cF[i]=nil end
local drawn=0
local shows=OF.util.asks(OF.onlook,"shows")and OF.onlook.shows or nil
for s=0,ab-1 do
local gC=gNetworkPlayers[s]if U[s]~=nil and gC~=nil and gC.connected and(shows==nil or s==0 or shows("name",s))then
local x,y,d=G.name_spot(s)if x~=nil and d<G.NAME_FAR then
local k=OF.util.clamp(1000/math.max(d,1),G.NAME_LEAST,G.NAME_MOST)
local a=255
if d>G.NAME_FADE then a=math.floor(255*(G.NAME_FAR-d)/(G.NAME_FAR-G.NAME_FADE))end
local name=G.caption_name(gC.name)
local w=OF.util.width(name,k)or 0
local ty=G.name_place(x-w/2,y-20*k,w,32*k)
local hW=djui_hud_get_screen_height~=nil and djui_hud_get_screen_height()or 0
local d1=(G.lowShare~=nil and(OF.hudPass or 0)-(G.lowPass or-9)<=1)and G.lowShare*hW or nil
if d1==nil or ty+32*k<=d1 then
OF.util.text(name,x-w/2,ty,k,255,255,255,a)drawn=drawn+1
end
end
end
end
return drawn
end
local function he()G.eyes_back()G.props_drawn()if OF.util.asks(OF.director,"hud")then OF.director.hud()end
if play.kind==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)G.draw_lines()G.draw_names()
local title=OF.lang.t(play.kind=="kill"and"Kill cam"or"Replay")for k=#aq,1,-1 do aq[k]=nil end
if play.kind=="kill"and play.killer~=nil then
local hg=gNetworkPlayers[play.killer]if hg~=nil then
aq[#aq+1]={scale=0.8,r=255,g=255,b=255,text=OF.lang.fill("Seen from @",G.caption_name(hg.name))}end
end
if play.slow>0 and play.t>play.span-play.slow then
aq[#aq+1]={scale=0.7,r=255,g=210,b=120,text=OF.lang.t("Slow motion")}end
aq[#aq+1]={scale=0.7,r=200,g=200,b=200,text=OF.util.say_buttons(OF.lang.t("B to skip"))}
local tr,tg,tb=255,90,70
if OF.util.asks(OF.edge,"legible_rgb")then tr,tg,tb=OF.edge.legible_rgb(tr,tg,tb)end
OF.util.banner_low(title,1.1,tr,tg,tb,255,eE)
local low=OF.util.hudStackLow
local sh=djui_hud_get_screen_height~=nil and djui_hud_get_screen_height()or 0
if type(low)=="number"and sh>0 then G.lowShare,G.lowPass=low/sh,OF.hudPass or 0 end
end
G.update=update
G.hide_bodies=cc
G.record=bU
G.hud=he
function G.spare_the_moment(m)if m==nil or m.playerIndex~=0 then return nil end
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.MOMENT then return nil end
if not inside(0)then return nil end
return false
end
hook_event(HOOK_ON_DEATH,function(m)return G.spare_the_moment(m)end)hook_event(HOOK_UPDATE,update)hook_event(HOOK_ON_MODS_LOADED,function()G.wrap_recorders()end)hook_event(HOOK_MARIO_UPDATE,cc)hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)G.hold_mario(m)end,OF.LOCAL_MARIO)hook_event(HOOK_ON_PACKET_RECEIVE,dX)hook_event(HOOK_ON_OBJECT_RENDER,G.standin_render,{route="other"})
function G.ready()return true
end
