OF=OF or{}
OF.corpse=OF.corpse or{}
local G=OF.corpse
G.KEY="ofCorpse"G.ACTION="corpse"G.CLEAR_ACTION="corpseclear"G.PRESS_ACTION="corpsepress"G.MODE_FOUND=1
G.MODE_TAKE=2
G.STOPS={{key="fade",name="it fades",life=900,find=false,many=false},{key="stay",name="it stays",life=0,find=false,many=false},{key="grave",name="they stack up",life=0,find=true,many=true},}G.REACH=200
G.BEAM_HEIGHT=1000
G.BEAM_WIDTH=4
G.CEILING=64
local J="oBehParams2ndByte"
local U="oAction"
local ab="oHealth"
local O="oSubAction"
local P="oDamageOrCoinValue"
local N="oHomeX"
local X="oHomeZ"G.DECOY_SEAT=-1
G.BEHAVIOUR=nil
local ae=false
G.DROP_WINDOW=90
local R=0
local function ai(key)if key==nil or key==""then return nil end
for _,entry in ipairs(G.STOPS)do
if entry.key==key then return entry end
end
return nil
end
G.stop_at=ai
function G.stop()return ai(gGlobalSyncTable[G.KEY])end
function G.on()return G.stop()~=nil
end
function G.label()
local entry=G.stop()if entry==nil then return nil end
return entry.name
end
function G.round_holds()return not OF.groups.free_here()end
function G.in_force()if G.round_holds()then return nil end
return G.stop()end
function G.can_ask_host()if OF.util.is_host()then return true end
if not OF.util.asks(OF.net,"host_does")then return false end
local bh=OF.util.local_from_global(0)return bh~=nil and bh>0
end
function G.reset_options()
local was=gGlobalSyncTable[G.KEY]if not OF.util.is_host()or was==nil or was==""then return false end
return G.set("",0)==true
end
function G.set(key,ap)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if key==nil then key=""end
key=tostring(key)if key~=""and ai(key)==nil then
return false,"No such setting."end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.ACTION,key)end
return false,"No host to ask yet - try again in a second."end
local was=gGlobalSyncTable[G.KEY]if was==key or(was==nil and key=="")then
return false,"That is already the setting."end
if key==""then
OF.util.publish(G.KEY,nil)G.sweep()
OF.notify.send_all("Bodies are gone","info",4)else
OF.util.publish(G.KEY,key)if not ai(key).many then G.sweep()end
OF.notify.send_all("A body where you died: @","info",5,
OF.lang.t(ai(key).name))end
if ap~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(ap,OF.lang.t("what a death leaves"))end
if OF.util.asks(OF.actionlog,"by_hand")then
OF.actionlog.by_hand(OF.util.presser(ap),
OF.lang.fill("set what a death leaves: @",key==""and OF.lang.t("nothing")or OF.lang.t(ai(key).name)))end
return true
end
function G.cycle(aD)
local now=gGlobalSyncTable[G.KEY]
local at=0
for index,entry in ipairs(G.STOPS)do
if entry.key==now then at=index end
end
at=at+1
if at>#G.STOPS then return G.set("",aD)end
return G.set(G.STOPS[at].key,aD)end
function G.each()
local list={}if G.BEHAVIOUR==nil then return list end
local o=obj_get_first_with_behavior_id(G.BEHAVIOUR)while o~=nil do
if o.activeFlags~=0 then list[#list+1]=o end
o=obj_get_next_with_same_behavior_id(o)end
return list
end
function G.count()return#G.each()end
local function ao(o)if o==nil then return false end
if o.activeFlags==0 then return false end
obj_mark_for_deletion(o)return true
end
function G.sweep()if OF.util.asks(OF.persist,"forget_kind")and G.BEHAVIOUR~=nil then
OF.persist.forget_kind(G.BEHAVIOUR)end
local a4=0
for _,o in ipairs(G.each())do
if ao(o)then a4=a4+1 end
end
return a4
end
function G.clear(aE)if not OF.perms.can("speedrun")then
return false,"Your rank cannot do that.","speedrun"end
if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(G.CLEAR_ACTION,"")end
return false,"No host to ask yet - try again in a second."end
local here=G.count()if here<=0 then return false,"There is nothing here to clear."end
G.sweep()if OF.util.asks(OF.util,"tell_all")then
OF.util.tell_all({ofp=G.CLEAR_ACTION})end
OF.notify.send_all("The graveyard is cleared","info",4)if aE~=nil and OF.util.asks(OF.notify,"credit_named")then
OF.notify.credit_named(aE,OF.lang.t("cleared the graveyard"))end
return true
end
function G.make_room(aw)if aw==nil or(tonumber(aw[N])or 0)~=0 then return 0 end
local entry=G.stop()if entry==nil then return 0 end
local aP=0
local bw=aw[J]
local count,aF=0,nil
local id=tonumber(aw.oSyncID)or 0
for _,old in ipairs(G.each())do
if(tonumber(old[N])or 0)==0 then
count=count+1
if old~=aw and not(id~=0 and old.oSyncID==id)then
if not entry.many then
if old[J]==bw and ao(old)then aP=aP+1 end
elseif aF==nil then
aF=old
end
end
end
end
if entry.many and count>G.CEILING and aF~=nil and ao(aF)then
aP=aP+1
end
return aP
end
local function aZ(o)if o==nil then return end
o.oInteractType=0
o.oIntangibleTimer=-1
o.oCollisionDistance=0
o.oFlags=OF.util.add_flag(o.oFlags or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 1)o.oGravity=4.0
o.oBounciness=0.0
o.oBuoyancy=1.1
o.oDragStrength=10.0
o.oForwardVel=0.0
local a5=OF.util.optional("get_mario_vanilla_animation",nil,o[U])if a5~=nil and o.header~=nil and o.header.gfx~=nil
and o.header.gfx.animInfo~=nil then
local aL=o.header.gfx.animInfo
aL.curAnim=a5
aL.animID=o[U]aL.animAccel=0
aL.animYTrans=0xBD
local aU=(tonumber(a5.loopEnd)or 1)-1
if aU<0 then aU=0 end
aL.animFrame=aU
aL.animFrameAccelAssist=aU*0x10000
local a6=o.header.gfx.node
if a6~=nil then
local flags=tonumber(a6.flags)or 0
if(flags&GRAPH_RENDER_HAS_ANIMATION)~=0 then
a6.flags=flags-GRAPH_RENDER_HAS_ANIMATION
end
end
end
o.globalPlayerIndex=o[J]o.hookRender=1
local a7=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if a7~=nil and(a7.hookProcess or 0)==0 then a7.hookProcess=G.BODY_MARK end
G.make_room(o)end
function G.owner_away(aq)if aq==nil or aq==0 then return false end
local bd,me=gNetworkPlayers[aq],gNetworkPlayers[0]if bd==nil or me==nil or not bd.connected then return true end
return bd.currLevelNum~=me.currLevelNum or bd.currAreaIndex~=me.currAreaIndex
or bd.currActNum~=me.currActNum or bd.currCourseNum~=me.currCourseNum
end
G.EYES=MARIO_EYES_DEAD or 8
local aj={}
local function tick()return type(get_global_timer)=="function"and get_global_timer()or 0
end
function G.eyes_back()
local now=tick()for k=#aj,1,-1 do
local aV=aj[k]if aV.at==now and aV.body.eyeState==G.EYES then
aV.body.eyeState=aV.was
end
aj[k]=nil
end
end
G.BODY_MARK=0x55
local ag=nil
local ak={}
local ah=0
local function aB(o,bB)
local key=tostring(o.oSyncID)..":"..tostring(o[J])
local c=ak[key]if c==nil then
c=OF.util.palette_of(bB)if c==nil then return nil end
if ah>=64 then ak,ah={},0 end
ak[key],ah=c,ah+1
end
return c
end
function G.body_unrender(bi)if bi==nil or bi.hookProcess~=G.BODY_MARK or ag==nil then return false end
local saved=ag
ag=nil
OF.util.body_back(saved)return true
end
function G.body_render(o)if o==nil or G.BEHAVIOUR==nil then return false end
if obj_has_behavior_id(o,G.BEHAVIOUR)==0 then return false end
local li=OF.util.local_from_global(o.globalPlayerIndex)
local m=li~=nil and gMarioStates[li]or nil
if m~=nil and ag==nil and o.header.gfx.node.hookProcess==G.BODY_MARK then
local bA=gNetworkPlayers[li]ag=OF.util.body_hold(m,bA,G.EYES,aB(o,bA))if ag~=nil then return true end
end
local ax=m~=nil and m.marioBodyState or nil
if ax~=nil and ax.eyeState~=G.EYES then
aj[#aj+1]={body=ax,was=ax.eyeState,at=tick()}ax.eyeState=G.EYES
end
if not G.owner_away(li)then return false end
if ax==nil then return false end
local aW=tonumber(ax.modelState)or 0
if not OF.util.has_flag(aW,0x100)then return false end
ax.modelState=aW-aW%0x200
return true
end
local function a_(o)if o==nil then return end
local round=tonumber(o[N])or 0
if round~=0 then
if not G.round_is_live(round)then
G.drop_round_body(o)return
end
object_step()cur_obj_update_floor()
local under=o.oFloor
if under~=nil and under.object~=nil then
apply_platform_displacement(o,under.object)end
return
end
local entry=G.stop()if entry==nil then
ao(o)return
end
if entry.life>0 and o.oTimer>entry.life then
ao(o)return
end
object_step()cur_obj_update_floor()
local floor=o.oFloor
if floor~=nil and floor.object~=nil then
apply_platform_displacement(o,floor.object)end
end
G.QUIET=60
G.lastDeath=nil
function G.leave(m)if m==nil or m.marioObj==nil then return false end
if m.playerIndex~=0 then return false end
local now=get_global_timer()
local a8=G.lastDeath
G.lastDeath=now
if a8~=nil and now-a8<=G.QUIET and now>=a8 then return false end
local entry=G.in_force()if entry==nil then return false end
if G.BEHAVIOUR==nil then return false end
local mine=network_global_index_from_local(0)
local aC=G.each()if not entry.many then
for _,old in ipairs(aC)do
if old[J]==mine then ao(old)end
end
elseif#aC>=G.CEILING then
ao(aC[1])end
local model=OF.slots.model_of(m.marioObj)if model==nil then return false end
local a0=0
if m.marioObj.header~=nil and m.marioObj.header.gfx~=nil then
a0=tonumber(m.marioObj.header.gfx.animInfo.animID)or 0
end
local coins=tonumber(m.numCoins)or 0
if coins<0 then coins=0 end
local bf=(m.heldObj~=nil or R>0)and 1 or 0
local made=OF.slots.spawn_lobby(G.BEHAVIOUR,model,m.pos.x,m.pos.y,m.pos.z,
function(o)o[J]=mine
o[U]=a0
o[ab]=coins
o[O]=0
o[P]=bf
o.oMoveAngleYaw=m.faceAngle.y
o.oFaceAngleYaw=m.faceAngle.y
o.oAnimState=0
o.globalPlayerIndex=mine
o[N]=0
o[X]=0
end)if made==nil then return false end
if entry.life<=0 and OF.util.asks(OF.persist,"remember")then
OF.persist.remember(G.BEHAVIOUR,made,{uniq=(not entry.many)and mine or nil,model=model})end
return true
end
function G.round_mark()
local seed=OF.util.asks(OF,"packet_round")and tonumber(OF.packet_round())or 0
local modes=OF.gamemodes
local bj=modes~=nil and type(modes.current)=="function"and modes.current()or nil
local sub=bj~=nil and type(bj.body_round)=="function"and tonumber(bj.body_round())or 0
return((math.floor(seed or 0)+math.floor(sub or 0)*7919)%100000)+1
end
function G.round_is_live(mark)
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.ACTIVE then return false end
return mark==G.round_mark()end
function G.round_body(m)if m==nil or m.marioObj==nil or m.playerIndex~=0 then return nil end
if G.BEHAVIOUR==nil then return nil end
local model=OF.slots.model_of(m.marioObj)if model==nil then return nil end
local a1=0
if m.marioObj.header~=nil and m.marioObj.header.gfx~=nil
and m.marioObj.header.gfx.animInfo~=nil then
a1=tonumber(m.marioObj.header.gfx.animInfo.animID)or 0
end
local mine=network_global_index_from_local(0)
local mark=G.round_mark()return OF.slots.spawn_sync(G.BEHAVIOUR,model,m.pos.x,m.pos.y,m.pos.z,
function(o)o[J]=mine
o[U]=a1
o[ab]=0
o[O]=0
o[P]=0
o[N]=mark
o[X]=0
o.oMoveAngleYaw=m.faceAngle.y
o.oFaceAngleYaw=m.faceAngle.y
o.oAnimState=0
o.globalPlayerIndex=mine
end)end
function G.is_round_body(o)return o~=nil and(tonumber(o[N])or 0)~=0
end
function G.owner_of(o)if o==nil then return nil end
if(tonumber(o[X])or 0)==1 then return G.DECOY_SEAT end
return tonumber(o[J])end
function G.round_decoy(x,y,z,yaw,a2)if G.BEHAVIOUR==nil or not OF.util.asks(OF.slots,"spawn_sync")then return nil end
local bq=tonumber(a2)or 0
local m=gMarioStates[bq]or gMarioStates[0]if gNetworkPlayers[bq]==nil then bq=0 end
local model=m~=nil and OF.slots.model_of(m.marioObj)or nil
if model==nil then model=E_MODEL_MARIO end
if model==nil then return nil end
local mine=network_global_index_from_local(bq)
local mark=G.round_mark()return OF.slots.spawn_sync(G.BEHAVIOUR,model,x,y,z,function(o)o[J]=mine
o[U]=MARIO_ANIM_DYING_ON_BACK or 0
o[ab]=0
o[O]=0
o[P]=0
o[N]=mark
o[X]=1
o.oMoveAngleYaw=yaw or 0
o.oFaceAngleYaw=yaw or 0
o.oAnimState=0
o.globalPlayerIndex=mine
end)end
function G.round_bodies()
local list={}for _,o in ipairs(G.each())do
if G.is_round_body(o)and G.round_is_live(tonumber(o[N])or 0)then
list[#list+1]=o
end
end
return list
end
function G.drop_round_body(o)if o==nil or o.activeFlags==0 then return false end
if OF.util.asks(OF.slots,"delete_synced")then
return OF.slots.delete_synced(o)~=false
end
return false
end
function G.nearest(m)if m==nil then return nil end
if G.BEHAVIOUR==nil then return nil end
local best,al=nil,nil
local o=obj_get_first_with_behavior_id(G.BEHAVIOUR)while o~=nil do
if o.activeFlags~=0 and o[O]==0 then
local dx=o.oPosX-m.pos.x
local dy=o.oPosY-m.pos.y
local dz=o.oPosZ-m.pos.z
local bk=math.sqrt(dx*dx+dy*dy+dz*dz)if al==nil or bk<al then best,al=o,bk end
end
o=obj_get_next_with_same_behavior_id(o)end
if best==nil or al>G.REACH then return nil end
return best,al
end
local function aA(aG)aG=tonumber(aG)if aG==nil then return nil end
for _,o in ipairs(G.each())do
if o.oSyncID==aG then return o end
end
return nil
end
local function aM(aS)
local bl=OF.util.local_from_global(aS)if bl==nil then return nil end
local br=gNetworkPlayers[bl]if br==nil or br.name==nil or br.name==""then return nil end
return OF.util.name_safe(br.name)end
G.name_of=aM
function G.announce(aT,aQ,rest)
local a3=aM(aQ)
local aO=aM(aT)
local where=OF.util.level_name(gNetworkPlayers[0].currLevelNum,gNetworkPlayers[0].currAreaIndex)if a3~=nil and aO~=nil then
OF.util.chat(OF.lang.fill("@ found @'s body",a3,aO))elseif aO~=nil then
OF.util.chat(OF.lang.fill("@'s body has been found",aO))else
OF.util.chat(OF.lang.t("A body has been found."))end
rest=tonumber(rest)or 0
if rest>0 then
OF.util.chat(OF.lang.fill("In @ - @ body(s) still here",where,tostring(rest)))else
OF.util.chat(OF.lang.fill("In @ - and that was the last one here",where))end
end
local aN=1
local bg,a9=3,4
local function aa(aX,level,area,x,y,z)if G.BEHAVIOUR==nil or not OF.util.asks(OF.persist,"forget_one")then return false end
aX,level,area=tonumber(aX),tonumber(level),tonumber(area)x,y,z=tonumber(x),tonumber(y),tonumber(z)if aX==nil or level==nil or area==nil or x==nil or y==nil or z==nil then
return false
end
return OF.persist.forget_one(G.BEHAVIOUR,level,area,x,y,z,{[aN]=aX})end
local function ad(aH,bn)if not OF.util.is_host()then return false,"Only the host."end
local np=gNetworkPlayers[aH or-1]
local here=gNetworkPlayers[0]if np==nil or not np.connected or here==nil then return false,"That body is gone."end
if np.currLevelNum==here.currLevelNum and np.currAreaIndex==here.currAreaIndex
and np.currActNum==here.currActNum then
return false,"That body is gone."end
if G.BEHAVIOUR==nil or not OF.util.asks(OF.persist,"held_one")then return false,"That body is gone."end
local am=network_global_index_from_local(aH)
local level,area=np.currLevelNum,np.currAreaIndex
local aI=OF.persist.held_one(G.BEHAVIOUR,level,area,{[aN]=am})if aI==nil or(tonumber(aI.vals[a9])or 0)~=0 then return false,"That body is gone."end
local coins=math.max(0,math.floor(tonumber(aI.vals[bg])or 0))aa(am,level,area,aI.x,aI.y,aI.z)if OF.util.asks(OF.util,"tell_all")then
OF.util.tell_all({ofp=G.PRESS_ACTION,i=tonumber(bn)or 0,q=G.MODE_TAKE,w=am,c=coins,l=level,a=area,x=aI.x,y=aI.y,z=aI.z})end
return true
end
G.host_take_by_record=ad
function G.host_press(aJ,aK,mode)if not OF.util.is_host()then return false,"Only the host."end
local o=aA(aK)if o==nil then
if(tonumber(mode)or G.MODE_FOUND)==G.MODE_TAKE then
return ad(aJ,aK)end
return false,"That body is gone."end
if o[O]~=0 then return false,"That one is already reported."end
o[O]=1
local T=network_global_index_from_local(aJ or 0)mode=tonumber(mode)or G.MODE_FOUND
local here=gNetworkPlayers[0]
local level,area=here.currLevelNum,here.currAreaIndex
local bx=math.floor((tonumber(o.oPosX)or 0)+0.5)
local by=math.floor((tonumber(o.oPosY)or 0)+0.5)
local bz=math.floor((tonumber(o.oPosZ)or 0)+0.5)if mode==G.MODE_TAKE then
if o[J]~=T then
return false,"That body is not yours."end
ao(o)aa(T,level,area,bx,by,bz)if OF.util.asks(OF.util,"tell_all")then
OF.util.tell_all({ofp=G.PRESS_ACTION,i=aK,q=G.MODE_TAKE,w=T,l=level,a=area,x=bx,y=by,z=bz})end
return true
end
local aY=o[J]ao(o)aa(aY,level,area,bx,by,bz)
local rest=G.count()G.announce(aY,T,rest)if OF.util.asks(OF.util,"tell_all")then
OF.util.tell_all({ofp=G.PRESS_ACTION,i=aK,q=G.MODE_FOUND,w=aY,f=T,n=rest,l=level,a=area,x=bx,y=by,z=bz})end
return true
end
local function aR()if OF.util.is_host()then return true end
local bo=OF.util.local_from_global(0)
local host,me=bo~=nil and gNetworkPlayers[bo]or nil,gNetworkPlayers[0]if host==nil or me==nil then return false end
return host.currLevelNum==me.currLevelNum and host.currAreaIndex==me.currAreaIndex
and host.currActNum==me.currActNum
end
function G.press(m)if m==nil then return false end
if not OF.perms.can("corpse_find")then
return false,"Your rank cannot do that.","corpse_find"end
local entry=G.in_force()if entry==nil or not entry.find then return false end
local o=G.nearest(m)if o==nil then return false,"There is no body within reach."end
local mine=network_global_index_from_local(0)if o[J]==mine then
if not aR()then return G.ask_host(o,G.MODE_TAKE)end
local coins=tonumber(o[ab])or 0
if not OF.util.is_host()then o[O]=1 end
if coins>0 then
m.numCoins=(tonumber(m.numCoins)or 0)+coins
if OF.util.asks(OF.notify,"show")then
OF.notify.show("Taken back off your own body: @ coin(s)","good",4,coins)end
elseif OF.util.asks(OF.notify,"show")then
OF.notify.show("Your body had nothing on it","info",3)end
return G.ask_host(o,G.MODE_TAKE)end
return G.ask_host(o,G.MODE_FOUND)end
function G.ask_host(o,mode)if o==nil then return false end
if not OF.util.asks(OF.net,"host_does")then
return false,"No host to ask yet - try again in a second."end
return OF.net.host_does(G.PRESS_ACTION,o.oSyncID,mode)end
local function bb(m)if m==nil or m.playerIndex~=0 then return end
if m.heldObj~=nil then
R=G.DROP_WINDOW
elseif R>0 then
R=R-1
end
local entry=G.in_force()if entry==nil or not entry.find then
ae=false
return
end
local near=G.nearest(m)if near==nil then
ae=false
return
end
if not ae then
ae=true
if OF.util.asks(OF.notify,"show")then
OF.notify.show("A body - D-pad up","info",3)end
end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then return end
if OF.util.menu_has_screen()then return end
if not OF.util.asks(OF.input,"pressed")then return end
if OF.util.asks(OF.quickslots,"claims")and OF.quickslots.claims(U_JPAD)then return end
if OF.input.pressed(U_JPAD)then OF.util.report(G.press(m))end
end
G.watch=bb
function G.left_something(o)if o==nil then return false end
return(tonumber(o[P])or 0)==1
end
G.beamsDrawn=0
local function ay()G.beamsDrawn=0
if G.BEHAVIOUR==nil then return end
if OF.util.menu_has_screen()then return end
if G.in_force()==nil then return end
if not OF.util.asks(OF.util,"world_beam")then return end
local ba=OF.util.gold()
local o=obj_get_first_with_behavior_id(G.BEHAVIOUR)
local at={x=0,y=0,z=0}while o~=nil do
if o.activeFlags~=0 and G.left_something(o)then
at.x,at.y,at.z=o.oPosX,o.oPosY,o.oPosZ
if OF.util.world_beam(at,G.BEAM_HEIGHT,G.BEAM_WIDTH,ba.r,ba.g,ba.b,170)then
G.beamsDrawn=G.beamsDrawn+1
end
end
o=obj_get_next_with_same_behavior_id(o)end
end
G.render_beams=ay
function G.build_rows(panel)
local rows={}if not G.can_ask_host()then
table.insert(rows,panel.label_row(
OF.lang.t("Waiting for the host - this is the host's to set.")))end
local on=G.on()
local r,g,b=255,255,255
if on then r,g,b=OF.util.gold().r,OF.util.gold().g,OF.util.gold().b end
local az=panel.with_help(panel.gated_row("speedrun",panel.tick(on,OF.lang.t("A body where you died")),r,g,b,
function()OF.util.report(G.cycle(0))end),
OF.lang.t("leaves a body where you died - it fades, it stays, or they stack up and have to be found"))az=panel.level_right(az,on,G.label())
local at=0
local now=gGlobalSyncTable[G.KEY]for index,entry in ipairs(G.STOPS)do
if entry.key==now then at=index end
end
if OF.util.asks(panel,"with_slider")then
az=panel.with_slider(az,at,#G.STOPS,panel.may("speedrun")and function(wanted)
local entry=G.STOPS[wanted]
OF.util.report(G.set(entry~=nil and entry.key or"",0))end or nil)end
table.insert(rows,az)
local entry=G.stop()if entry~=nil then
table.insert(rows,panel.label_row(OF.lang.t("A light stands where somebody died holding something.")))end
if entry~=nil and entry.find then
table.insert(rows,panel.label_row(OF.lang.t("Stand within 200 of one and press D-pad up to report it.")))table.insert(rows,panel.label_row(OF.lang.t("Your own gives back the coins the death cost you.")))end
if entry~=nil and entry.many then
local here=panel.label_row(OF.lang.fill("Here now: @ of @",tostring(G.count()),tostring(G.CEILING)))table.insert(rows,here)table.insert(rows,panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Clear the graveyard"),255,140,90,
function()OF.util.report(G.clear(0))end),
OF.lang.t("every body in this level, off every screen in the lobby")))end
return rows
end
if type(hook_behavior)=="function"then
G.BEHAVIOUR=hook_behavior(nil,OBJ_LIST_UNIMPORTANT,false,aZ,a_,"of body")end
hook_event(HOOK_ON_DEATH,function(m)G.leave(m)end)hook_event(HOOK_MARIO_UPDATE,bb,OF.LOCAL_MARIO)hook_event(HOOK_ON_OBJECT_RENDER,G.body_render,{route="other"})hook_event(HOOK_ON_GEO_PROCESS,G.body_unrender,{route={marks={G.BODY_MARK}}})hook_event(HOOK_ON_HUD_RENDER,function()G.eyes_back()ay()end,{group="any"})hook_event(HOOK_ON_LEVEL_INIT,function()ae=false R=0 end)hook_event(HOOK_ON_SYNC_VALID,function()ae=false R=0 end)
local function av()
local entry=G.stop()return entry~=nil and entry.life<=0
end
hook_event(HOOK_ON_MODS_LOADED,function()if G.BEHAVIOUR~=nil and OF.util.asks(OF.persist,"carries")then
OF.persist.carries(G.BEHAVIOUR,{J,U,ab,O,P,N,X},av,aN)end
if OF.net==nil or OF.net.register_action==nil then return end
OF.net.register_action(G.ACTION,"speedrun",function(bs,key)if not OF.util.is_host()then return false,"Only the host."end
return G.set(tostring(key or""),bs)end)
OF.net.register_action(G.CLEAR_ACTION,"speedrun",function(bt)if not OF.util.is_host()then return false,"Only the host."end
return G.clear(bt)end)
OF.net.register_action(G.PRESS_ACTION,"corpse_find",
function(bu,bp,mode)return G.host_press(bu,bp,mode)end)end)hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if type(data)~="table"then return end
if data.ofp~=G.CLEAR_ACTION then return end
if not OF.util.from_host(data)then return end
G.sweep()end)hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if type(data)~="table"then return end
if data.ofp~=G.PRESS_ACTION then return end
if not OF.util.from_host(data)then return end
local o=nil
for _,one in ipairs(G.each())do
if one.oSyncID==tonumber(data.i)then o=one end
end
if o~=nil then ao(o)end
aa(data.w,data.l,data.a,data.x,data.y,data.z)if tonumber(data.q)==G.MODE_TAKE and data.c~=nil
and tonumber(data.w)==network_global_index_from_local(0)then
local coins=math.max(0,math.min(999,math.floor(tonumber(data.c)or 0)))
local m=gMarioStates[0]if m~=nil and coins>0 then
m.numCoins=(tonumber(m.numCoins)or 0)+coins
if OF.util.asks(OF.notify,"show")then
OF.notify.show("Taken back off your own body: @ coin(s)","good",4,coins)end
elseif OF.util.asks(OF.notify,"show")then
OF.notify.show("Your body had nothing on it","info",3)end
end
if tonumber(data.q)==G.MODE_FOUND then
G.announce(data.w,data.f,data.n)end
end)
function G.ready()return true
end
