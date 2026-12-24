OF=OF or{}
OF.clones=OF.clones or{}
local G=OF.clones
G.KEY="clones"G.TOTAL=24
G.PER_MAX=5
G.OPTS_KEY="ofClonesOpts"G.OPTS_ACTION="cloneopt"G.OPTS={{key="count",name="How many each",start=3,help="how many run behind each player",steps={"one","two","three","four","five"}},{key="behind",name="How far behind",help="how long after you each one runs your path",start=2,steps={"close behind","a moment behind","far behind"}},{key="touch",name="What a touch costs",start=1,help="what a clone's touch does to its player",steps={"a wedge of health","three wedges","a knock and nothing else","you die","back to the level's entry"}},{key="where",name="Where they follow",start=1,help="which levels the clones follow you into",steps={"the fifteen courses","every level but the castle","everywhere"}},}G.FIRST={30,45,75}G.GAP={20,30,45}G.COST={1,3,0}G.TOUCH_DIES,G.TOUCH_RESETS=4,5
G.STAGGER={45,60,90}G.CLONE_COINS=3
G.COIN_CAP=999
G.HISTORY=75+45*4+2
G.REACH=60
G.BELOW=70
G.ABOVE=150
G.WATER_REACH=150
G.ARM=20
G.COOLDOWN=45
G.GRACE=90
G.WARP=1200
G.LIGHT={64,44,112}G.SHADE={10,4,26}G.MARK=0x434C4E45
G.LOOK_MARKS=G.LOOK_MARKS or{}G.OTHERS_ALPHA=153
G.CLONE_SCALE=1.0
function G.size_of(s)
local C=OF.cheats
if C~=nil and type(C.look_size_for)=="function"then
local ok,x,y,z,w=pcall(C.look_size_for,s)if ok and type(x)=="number"and type(y)=="number"and type(z)=="number"then
return x,y,z,(type(w)=="number"and w>0)and w or 1.0
end
end
local c=G.CLONE_SCALE
return c,c,c,1.0
end
local ad=GRAPH_RENDER_INVISIBLE or 16
local ah=GRAPH_RENDER_HAS_ANIMATION or 32
local ag=MAX_PLAYERS or 16
local HISTORY=G.HISTORY
local aF,ap,aG=nil,nil,nil
G.optParses=0
function G.opt(key)
local text=gGlobalSyncTable[G.OPTS_KEY]if type(text)~="string"then text=""end
if ap==nil or text~=aF or aG~=G.OPTS then
G.optParses=G.optParses+1
local steps={}for index,row in ipairs(G.OPTS)do
if steps[row.key]==nil then
local step=tonumber(string.sub(text,index,index))or row.start or 1
if step<1 or step>#row.steps then step=row.start or 1 end
steps[row.key]=step
end
end
aF,ap,aG=text,steps,G.OPTS
end
return ap[key]or 1
end
local function ay()return OF.modifiers~=nil and OF.modifiers.ROW_RANK or"twists"end
function G.set_opt(key,step,aV)if aV==nil and not OF.perms.can(ay())then
return false,"Your rank cannot do that."end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.OPTS_ACTION,tonumber(step),nil,tostring(key))end
return false,"No host to ask yet - try again in a second."end
local digits,found={},false
for index,row in ipairs(G.OPTS)do
local now=G.opt(row.key)if row.key==key then
now=math.floor(tonumber(step)or row.start or 1)if now<1 or now>#row.steps then now=row.start or 1 end
found=true
end
digits[index]=tostring(now)end
if not found then return false,"No such setting."end
OF.util.publish(G.OPTS_KEY,table.concat(digits))return true
end
function G.reset_opts(aW)if aW==nil and not OF.perms.can(ay())then
return false,"Your rank cannot do that."end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.OPTS_ACTION,0,nil,"reset")end
return false,"No host to ask yet - try again in a second."end
OF.util.publish(G.OPTS_KEY,nil)return true
end
function G.delay(k)
local step=G.opt("behind")return(G.FIRST[step]or 45)+(G.GAP[step]or 30)*((k or 1)-1)end
function G.arrive(k)
local step=G.opt("behind")k=k or 1
local at=G.delay(1)+(G.STAGGER[step]or 60)*(k-1)return math.max(at,G.delay(k))end
function G.follows_in(X)if X==nil or X<=0 then return false end
local where=G.opt("where")if where==3 then return true end
if where==2 then return X~=(LEVEL_CASTLE or 6)and X~=(LEVEL_CASTLE_GROUNDS or 16)and X~=(LEVEL_CASTLE_COURTYARD or 26)end
return(OF.util.course_of_level(X)or 0)>0
end
function G.lobby_on()
local ai=OF.modifiers
if ai==nil or type(ai.active)~="function"then return false end
return(ai.active()[G.KEY]or 0)>0
end
G.ROW="ofClones"
function G.my_wish()
local aj=OF.modifiers
if aj==nil or type(aj.mine_state)~="function"then return 0 end
local bi=aj.mine_state(G.KEY)if bi==true then return 1 end
if bi==false then return-1 end
return 0
end
function G.publish_wish()
local want=G.my_wish()
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[0]or nil
if row==nil or(tonumber(row[G.ROW])or 0)==want then return false end
OF.util.publish_row(0,"ofClones",want)return true
end
function G.wants(i)
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[i]or nil
local wish=row~=nil and tonumber(row[G.ROW])or 0
if wish>0 then return true end
if wish<0 then return false end
return G.lobby_on()end
function G.owner(i)if not G.wants(i)then return false end
local np=gNetworkPlayers[i]if np==nil or not np.connected then return false end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(i)then
return false
end
if not OF.groups.affects(i)then
return false
end
if i==0 and OF.util.asks(OF.modifiers,"in_force")and(OF.modifiers.in_force(G.KEY)or 0)<=0 then
return false
end
return G.follows_in(np.currLevelNum)end
function G.has(i)if not G.owner(i)then return false end
if i~=0 then
local bG,me=gNetworkPlayers[i],gNetworkPlayers[0]if me==nil or bG.currLevelNum~=me.currLevelNum
or bG.currAreaIndex~=me.currAreaIndex
or bG.currActNum~=me.currActNum then
return false
end
end
if not OF.groups.affects(i)then
return false
end
return true
end
function G.per_player()
local aH=0
for i=0,ag-1 do
if G.owner(i)then aH=aH+1 end
end
local wanted=G.opt("count")
local share=math.max(1,math.floor(G.TOTAL/math.max(1,aH)))return math.min(wanted,share,G.PER_MAX)end
local px,py,pz,aI,ba,aX,aY,aJ={},{},{},{},{},{},{},{}for k=1,ag*HISTORY do
px[k],py[k],pz[k]=0,0,0
aI[k],ba[k],aX[k],aY[k],aJ[k]=0,0,0,0,0
end
local written={}for s=0,ag-1 do written[s]=0 end
local function bo(bH,index)return bH*HISTORY+(index%HISTORY)+1
end
function G.written(bI)return written[bI or 0]or 0
end
local function record(s)
local m=gMarioStates[s]
local o=m~=nil and m.marioObj or nil
if o==nil then return false end
local bp=o.header~=nil and o.header.gfx or nil
local k=bo(s,written[s])
local x,y,z,aZ,yaw,bb
if OF.util.asks(OF.replay,"drawn_pose")then
x,y,z,aZ,yaw,bb=OF.replay.drawn_pose(m,bp)else
x,y,z,aZ,yaw,bb=m.pos.x,m.pos.y,m.pos.z,0,m.faceAngle.y,0
end
px[k],py[k],pz[k]=x,y,z
aI[k],ba[k],aX[k]=aZ,yaw,bb
local a_=bp~=nil and bp.animInfo or nil
aY[k]=a_~=nil and a_.animID or 0
aJ[k]=a_~=nil and a_.animFrame or 0
written[s]=written[s]+1
return true
end
G.record=record
function G.at(s,bx)
local n=written[s]or 0
local index=n-1-bx
if index<0 or index<n-HISTORY then return nil end
local k=bo(s,index)return px[k],py[k],pz[k],aI[k],ba[k],aX[k],aY[k],aJ[k]end
local J={}
local N={}
local az={}
local a4={}
local ae={}
local aK,al,ak={},{},{}for s=0,ag-1 do
J[s],N[s],ae[s],aK[s]={},{},{},0
end
function G.bodies(s)return J[s or 0]end
local function aw(o)return o~=nil and o.activeFlags~=0 and o.oBehParams==G.MARK
end
local function bd(s,k)
local o=J[s][k]if o~=nil and aw(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
J[s][k]=nil
N[s][k]=nil
end
local function bit(k)return math.floor(2^(k-1))end
function G.retired(s,k)return OF.util.has_flag(aK[s or 0]or 0,bit(k))end
G.GONE_ROW="ofClonesGone"G.ROUNDS=1000
local function P(s)
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[s]or nil
local v=row~=nil and tonumber(row[G.GONE_ROW])or 0
v=math.floor(v or 0)if v<0 then v=0 end
return v
end
local function split(v)return math.floor(v/32),v%32
end
local function U(v)if gPlayerSyncTable==nil or gPlayerSyncTable[0]==nil then return false end
if P(0)==v then return false end
OF.util.publish_row(0,"ofClonesGone",v)return true
end
G.puffs=0
function G.puff(s,x,y,z,sound)
local bhv=id_bhvBlackSmokeUpward or id_bhvStarKeyCollectionPuffSpawner
if bhv==nil or OF.slots==nil then return false end
local made=OF.slots.spawn_non_sync(bhv,E_MODEL_NONE or 0,x,y+40,z,nil)if made==nil then return false end
G.puffs=G.puffs+1
local m=gMarioStates[s]
local o=m~=nil and m.marioObj or nil
if sound~=nil and o~=nil and o.header~=nil then
OF.util.optional("play_sound",nil,sound,o.header.gfx.cameraToObject)end
return true
end
local function ao(s,k,bJ)
local o=J[s][k]if bJ and aw(o)and(N[s][k]or 0)>0 then
G.puff(s,o.oPosX,o.oPosY,o.oPosZ,SOUND_OBJ_DEFAULT_DEATH)end
bd(s,k)end
function G.read_gone(s)
local v=P(s)if al[s]==v then return false end
local first=al[s]==nil
local round,bC=split(v)if not first and round~=ak[s]then
for k in pairs(J[s])do ao(s,k,true)end
written[s]=0
ae[s]={}end
for k=1,G.PER_MAX do
if OF.util.has_flag(bC,bit(k))and not OF.util.has_flag(aK[s]or 0,bit(k))then
ao(s,k,not first)end
end
aK[s],al[s],ak[s]=bC,v,round
return true
end
function G.retire(k)if k==nil or k<1 or k>G.PER_MAX then return false end
local round,bD=split(P(0))if OF.util.has_flag(bD,bit(k))then return false end
U(round*32+bD+bit(k))G.read_gone(0)return true
end
function G.start_over()
local round=split(P(0))U(((round+1)%G.ROUNDS)*32)G.read_gone(0)return true
end
function G.forget(s)for k in pairs(J[s])do bd(s,k)end
written[s]=0
ae[s]={}aK[s]=0
al[s],ak[s]=nil,nil
if s==0 then
local round,bO=split(P(0))if bO~=0 then U(round*32)end
end
end
function G.clear()for s=0,ag-1 do G.forget(s)end
G.watch_reset()G.light_back()return true
end
local function aL(m)if m==nil or m.marioObj==nil then return nil end
return OF.slots.model_of(m.marioObj)end
local function spawn(s,k,x,y,z)
local m=gMarioStates[s]
local bP=gNetworkPlayers[s]
local model=aL(m)if model==nil or bP==nil or OF.slots==nil then return nil end
local bE=m.marioObj.header.gfx
local bq=bE.animInfo
local root=bq~=nil and tonumber(bq.animYTrans)or 0
if root==nil or root==0 then
root=OF.replay~=nil and OF.replay.ROOT_SCALE or 0xBD
end
a4[s]=root
local scale=bE.scale
local br=bP.globalIndex
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(o)o.globalPlayerIndex=br
o.oBehParams=G.MARK
o.hookRender=1
o.oIntangibleTimer=-1
o.oInteractType=0
o.oCollisionDistance=0
o.oAnimState=0
if o.header~=nil then
local to=o.header.gfx.scale
to.x,to.y,to.z=G.size_of(s)end
end)if o==nil then return nil end
az[s]=model
J[s][k]=o
N[s][k]=0
return o
end
G.JUMP=600
local function bK(o,s,bz,k)
local bf=o.header.gfx.node
local flags=tonumber(bf.flags)or 0
local x,y,z,bj,yaw,bs,bt,frame=G.at(s,bz)if x==nil then
if not OF.util.has_flag(flags,ad)then bf.flags=flags+ad end
N[s][k]=0
return false
end
if OF.util.has_flag(flags,ad)then flags=flags-ad end
if OF.util.has_flag(flags,ah)then flags=flags-ah end
bf.flags=flags
local dx,dy,dz=x-o.oPosX,y-o.oPosY,z-o.oPosZ
if(N[s][k]or 0)==0
or dx*dx+dy*dy+dz*dz>G.JUMP*G.JUMP then
OF.util.optional("obj_skip_interpolation",nil,o)end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=bj,yaw,bs
o.oMoveAngleYaw=yaw
local aB=o.header.gfx
local sc=aB.scale
if sc~=nil then sc.x,sc.y,sc.z=G.size_of(s)end
aB.pos.x,aB.pos.y,aB.pos.z=x,y,z
aB.angle.x,aB.angle.y,aB.angle.z=bj,yaw,bs
local aS=OF.util.asks(OF.replay,"anim_pointer")and OF.replay.anim_pointer(bt)or nil
if aS~=nil then
local aM=aB.animInfo
aM.curAnim=aS
aM.animID=bt
aM.animAccel=0
aM.animFrame=frame
aM.animYTrans=a4[s]or 0xBD
end
N[s][k]=(N[s][k]or 0)+1
return true
end
local function bu(s,count)
local m=gMarioStates[s]
local model=aL(m)for k=1,G.PER_MAX do
local o=J[s][k]if o~=nil and not aw(o)then
J[s][k],N[s][k]=nil,nil
o=nil
end
if k>count or G.retired(s,k)then
if o~=nil then bd(s,k)end
else
local bk=G.delay(k)if o==nil then
local x,y,z=nil,nil,nil
if G.written(s)>G.arrive(k)then
x,y,z=G.at(s,bk)end
if x~=nil then
o=spawn(s,k,x,y,z)if o~=nil and not ae[s][k]then
ae[s][k]=true
G.puff(s,x,y,z,SOUND_GENERAL_VANISH_SFX)end
end
elseif model~=nil and model~=az[s]and OF.slots~=nil then
OF.slots.set_model(o,model)az[s]=model
end
if o~=nil then bK(o,s,bk,k)end
end
end
end
local a5={}
local function aT(s)
local m=s~=nil and gMarioStates[s]or nil
return m~=nil and m.marioBodyState or nil
end
function G.drawn_state(s,ax)ax=tonumber(ax)or 0
if s==0 then return ax end
return ax-ax%0x200+0x100+G.OTHERS_ALPHA
end
local function bL(s)
local O=aT(s)if O==nil or a5[s]~=nil then return O~=nil end
a5[s]={O.lightR,O.lightG,O.lightB,O.shadeR,O.shadeG,O.shadeB,O.modelState}O.lightR,O.lightG,O.lightB=G.LIGHT[1],G.LIGHT[2],G.LIGHT[3]O.shadeR,O.shadeG,O.shadeB=G.SHADE[1],G.SHADE[2],G.SHADE[3]O.modelState=G.drawn_state(s,O.modelState)return true
end
local function a6(s)
local was=a5[s]if was==nil then return false end
a5[s]=nil
local R=aT(s)if R==nil then return false end
if R.lightR==G.LIGHT[1]and R.lightG==G.LIGHT[2]and R.lightB==G.LIGHT[3]and R.shadeR==G.SHADE[1]and R.shadeG==G.SHADE[2]and R.shadeB==G.SHADE[3]then
R.lightR,R.lightG,R.lightB=was[1],was[2],was[3]R.shadeR,R.shadeG,R.shadeB=was[4],was[5],was[6]end
if was[7]~=nil and R.modelState==G.drawn_state(s,was[7])then
R.modelState=was[7]end
return true
end
function G.light_back()for s in pairs(a5)do a6(s)end
end
function G.on_render(o)if o==nil or o.globalPlayerIndex==nil then return false end
local s=OF.util.local_from_global(o.globalPlayerIndex)if s==nil then return false end
if o.oBehParams==G.MARK or G.LOOK_MARKS[o.oBehParams]then return bL(s)end
a6(s)return false
end
local a0=-9999
local ab=-9999
local am=false
local aD,a1,a2=nil,nil,nil
local function T()return OF.util.optional("get_global_timer",0)or 0
end
local function has(value,bw)return bw~=nil and OF.util.has_flag(value or 0,bw)end
function G.vulnerable(m)if m==nil or(m.health or 0)<0x100 then return false end
if(tonumber(m.invincTimer)or 0)>0 then return false end
if T()-a0<G.COOLDOWN then return false end
if T()<ab then return false end
local aN=m.action or 0
if has(aN,ACT_FLAG_INTANGIBLE)or has(aN,ACT_FLAG_INVULNERABLE)then
return false
end
if OF.ragdoll~=nil and OF.ragdoll.ACTION~=nil and aN==OF.ragdoll.ACTION then
return false
end
return true
end
function G.touch(m)m=m or gMarioStates[0]if m==nil or not G.has(0)or not G.vulnerable(m)then return nil end
local a7=m.action or 0
local bQ=OF.util.has_flag(a7,ACT_FLAG_SWIMMING or 0x00002000)or OF.util.has_flag(a7,ACT_FLAG_METAL_WATER or 0x00004000)
local _,_,_,w=G.size_of(0)
local bl,bA,bB,a8=G.REACH*w,G.ABOVE*w,G.BELOW*w,G.WATER_REACH*w
for k=1,G.PER_MAX do
local o=J[0][k]if aw(o)and(N[0][k]or 0)>G.ARM and not G.retired(0,k)then
local dx,dz=o.oPosX-m.pos.x,o.oPosZ-m.pos.z
local dy=o.oPosY-m.pos.y
if dx*dx+dz*dz<bl*bl
and dy>-bA and dy<bB then
return o,k
end
if bQ and dx*dx+dy*dy+dz*dz<a8*a8 then
return o,k
end
end
end
return nil
end
function G.hit(m,o,k)
local aE=G.opt("touch")if aE==G.TOUCH_DIES or aE==G.TOUCH_RESETS then
a0=T()if k~=nil then G.retire(k)end
if aE==G.TOUCH_DIES then
m.hurtCounter=31
elseif OF.util.asks(OF.net,"reload_here")then
local bM,why=OF.net.reload_here()if not bM and why~=nil and OF.util.asks(OF.notify,"show")then
OF.notify.show(why,"info",4)end
end
if CHAR_SOUND_ATTACKED~=nil then
OF.util.optional("play_character_sound",nil,m,CHAR_SOUND_ATTACKED)end
return true
end
local bg=G.COST[aE]or 1
o.oDamageOrCoinValue=bg
o.oInteractionSubtype=0
a0=T()
local done=OF.util.optional("take_damage_and_knock_back",0,m,o)if k~=nil then G.retire(k)end
if done~=nil and done~=0 and done~=false then return true end
if not has(m.flags,MARIO_METAL_CAP)then
m.hurtCounter=(m.hurtCounter or 0)+4*bg
end
local bR=has(m.action,ACT_FLAG_AIR)m.faceAngle.y=OF.util.optional("obj_angle_to_object",m.faceAngle.y,m.marioObj,o)or m.faceAngle.y
m.forwardVel=-16
local bn=bR and ACT_BACKWARD_AIR_KB or ACT_BACKWARD_GROUND_KB
if bn~=nil then OF.util.optional("set_mario_action",nil,m,bn,bg)end
if CHAR_SOUND_ATTACKED~=nil then
OF.util.optional("play_character_sound",nil,m,CHAR_SOUND_ATTACKED)end
return true
end
function G.watch_reset()ab,am=-9999,false
aD,a1,a2=nil,nil,nil
end
function G.respawned()ab=T()+G.GRACE
if G.has(0)then
local round,bS=split(P(0))U(((round+1)%G.ROUNDS)*32+bS)G.read_gone(0)end
return true
end
function G.grace_left()return math.max(0,ab-T())end
function G.watch_respawn(m)if m==nil or m.pos==nil then return false end
local bN=(m.health or 0)<0x100 or(ACT_BUBBLED~=nil and m.action==ACT_BUBBLED)
local x,y,z=m.pos.x,m.pos.y,m.pos.z
local a9=false
if aD~=nil then
local dx,dy,dz=x-aD,y-a1,z-a2
a9=dx*dx+dy*dy+dz*dz>G.WARP*G.WARP
end
aD,a1,a2=x,y,z
local back=false
if bN then
am=true
elseif am or a9 then
am=false
back=true
G.respawned()end
return back
end
function G.chasing(s)s=s or 0
local n=0
for k=1,G.PER_MAX do
local o=J[s][k]if aw(o)and(N[s][k]or 0)>0 and not G.retired(s,k)then
n=n+1
end
end
return n
end
function G.star_keeps_you(o)if o~=nil and has(tonumber(o.oInteractionSubtype)or 0,INT_SUBTYPE_NO_EXIT or 0x400)then
return true
end
local level=gNetworkPlayers[0]~=nil and gNetworkPlayers[0].currLevelNum or nil
if level==(LEVEL_BOWSER_1 or 30)or level==(LEVEL_BOWSER_2 or 33)or level==(LEVEL_BOWSER_3 or 34)then
return false
end
local aO=gServerSettings
return aO~=nil and(tonumber(aO.stayInLevelAfterStar)or 0)~=0
end
local aq=nil
function G.star_back()
local one=aq
aq=nil
if one==nil then return false end
local m=gMarioStates[0]if m==nil then return false end
m.numCoins=math.max(0,(m.numCoins or 0)-one)return true
end
function G.star_allow(m,o,aP)G.star_back()if aP~=INTERACT_STAR_OR_KEY then return end
if m==nil or m.playerIndex~=0 or(m.health or 0)<0x100 then return end
if not G.has(0)then return end
local bF=G.chasing(0)*G.CLONE_COINS
if bF<=0 or G.star_keeps_you(o)then return end
local was=m.numCoins or 0
m.numCoins=math.min(G.COIN_CAP,was+bF)aq=m.numCoins-was
end
function G.star_taken(m,o,aQ,a3)
local aR=aq
aq=nil
if aQ~=INTERACT_STAR_OR_KEY then
if aR~=nil then aq=aR;G.star_back()end
return
end
if m==nil or m.playerIndex~=0 then return end
if a3~=true then
if aR~=nil then aq=aR;G.star_back()end
return
end
if not G.has(0)then return end
local aA=G.chasing(0)if aR==nil and aA>0 and G.star_keeps_you(o)then
G.drop_coins(m,aA*G.CLONE_COINS)end
if aA>0 or next(J[0])~=nil then G.start_over()end
end
function G.drop_coins(m,n)if m==nil or m.pos==nil or OF.slots==nil then return 0 end
local bhv,model=id_bhvSingleCoinGetsSpawned,E_MODEL_YELLOW_COIN
if bhv==nil or model==nil then return 0 end
local made=0
for _=1,math.min(n or 0,G.CLONE_COINS*G.PER_MAX)do
if OF.slots.spawn_non_sync(bhv,model,m.pos.x,m.pos.y+60,m.pos.z,nil)~=nil then
made=made+1
end
end
return made
end
local aU=nil
local function bh()
local me=gNetworkPlayers[0]if me==nil then return nil end
return tostring(me.currLevelNum).."/"..tostring(me.currAreaIndex).."/"..tostring(me.currActNum)end
local av={}
function G.update()G.light_back()G.star_back()G.publish_wish()
local room=bh()if room~=aU then
aU=room
G.clear()end
local per=G.per_player()for s=0,ag-1 do
if G.has(s)then
local bT=gNetworkPlayers[s]
local here=tostring(bT.currLevelNum).."/"..tostring(bT.currAreaIndex)if av[s]~=here then
G.forget(s)av[s]=here
end
G.read_gone(s)record(s)
local row=gPlayerSyncTable[s]if(row~=nil and row.ofPicking==true)or(gPlayerSyncTable[0]~=nil and gPlayerSyncTable[0].ofPicking==true)then
bu(s,0)else
bu(s,per)end
elseif written[s]~=0 or next(J[s])~=nil then
G.forget(s)av[s]=nil
end
end
local m=gMarioStates[0]G.watch_respawn(m)
local o,k=G.touch(m)if o~=nil then G.hit(m,o,k)end
end
function G.note()
local n=0
for s=0,ag-1 do
for _ in pairs(J[s])do n=n+1 end
end
if n==0 then return nil end
return OF.lang.fill("@ out",tostring(n))end
function G.build_page(panel)
local rows={}
local aa=OF.modifiers
table.insert(rows,panel.label_row(OF.lang.t("Dark copies run your path behind you - keep moving.")))
local entry=aa~=nil and aa.BY_KEY[G.KEY]or nil
if entry~=nil then table.insert(rows,aa.two_box_row(panel,entry))end
table.insert(rows,panel.with_help(panel.gated_confirm_row(ay(),"clonesreset",OF.lang.t("Reset the Cosmic Clones"),200,200,200,
function()OF.util.report(G.reset_opts())end),
OF.lang.t("every setting below, back to where it starts")))if aa~=nil and aa.round_holds()then
table.insert(rows,panel.label_row(
OF.lang.t("A round has these - the settings come back after it.")))end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("How they follow")),
OF.lang.t("how many, how far behind, the touch, and where")))for _,row in ipairs(G.OPTS)do
local key=row.key
local step=G.opt(key)
local built=panel.gated_row(ay(),OF.lang.t(row.name),255,255,255,
function()
OF.util.report(G.set_opt(key,step%#row.steps+1))end)built=panel.with_right(built,OF.lang.t(row.steps[step]))if panel.may(ay())then
built=panel.with_slider(built,step-1,#row.steps-1,function(wanted)
OF.util.report(G.set_opt(key,wanted+1))end)else
built=panel.with_slider(built,step-1,#row.steps-1,nil)end
table.insert(rows,panel.with_help(built,OF.lang.t(row.help)))end
table.insert(rows,panel.back_row())return rows
end
hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.asks(OF.net,"register_action")then
OF.net.register_action(G.OPTS_ACTION,ay(),
function(aC,x,_,z)if not OF.util.is_host()then return false,"Only the host."end
if tostring(z)=="reset"then return G.reset_opts(aC)end
return G.set_opt(tostring(z),tonumber(x),aC)end)end
end,{group="FREE"})hook_event(HOOK_UPDATE,G.update,{group="FREE"})hook_event(HOOK_ON_OBJECT_RENDER,G.on_render,{group="FREE"})
OF.add_interact("of_clones.lua",G.star_allow,{group="FREE"})hook_event(HOOK_ON_INTERACT,G.star_taken,{group="FREE"})
function G.ready()return true
end
