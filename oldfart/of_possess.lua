OF=OF or{}
OF.possess=OF.possess or{}
local G=OF.possess
local U="ofPossess"G.ROW_KEY=U
local aG=id_bhvStaticObject
local aQ=GRAPH_RENDER_INVISIBLE or 16
local aq=GRAPH_RENDER_ACTIVE or 1
local ap=GRAPH_RENDER_BILLBOARD or 4
local av=GRAPH_RENDER_CYLBOARD or 64
function G.catalogue()
local ak=OF.costumes
if ak==nil then return nil end
if type(ak.BY_KEY)~="table"then return nil end
return ak
end
function G.available()if aG==nil then return false end
if spawn_non_sync_object==nil then return false end
return G.catalogue()~=nil
end
local ab=nil
local ah=nil
local X=nil
function G.set_round_layer(fn,aT,aY)ab=fn
ah=fn~=nil and aT or nil
X=fn~=nil and aY or nil
end
local function O(name,a,b)if X==nil or type(X[name])~="function"then return nil end
local ok,value=pcall(X[name],a,b)if not ok then return nil end
return value
end
local function aS(key)
local aw=G.catalogue()
local entry=aw~=nil and aw.BY_KEY[key]or nil
if entry~=nil then return entry.model end
local model=O("model",key)if type(model)=="number"then return model end
return nil
end
local function T(aH)if ab==nil then return nil end
local ok,key=pcall(ab,aH)if not ok or type(key)~="string"or key==""then return nil end
local ax=G.catalogue()if ax==nil then return nil end
if ax.BY_KEY[key]==nil and type(O("model",key))~="number"then
return nil
end
return key
end
local function aD(aI,key)if ah==nil or key==nil then return 1 end
if T(aI)~=key then return 1 end
local ok,ay=pcall(ah,key)if not ok or type(ay)~="number"or ay<=0 then return 1 end
return ay
end
function G.round_prop(aJ)return T(aJ)end
function G.as(am)
local round=T(am)if round~=nil then return round end
local s=gPlayerSyncTable[am]if s==nil then return nil end
local key=s[U]if key==nil or key==""then return nil end
local az=G.catalogue()if az==nil or az.BY_KEY[key]==nil then return nil end
return key
end
function G.round_hides(aK)return not OF.groups.affects(aK)end
local function aE(aL)if not OF.util.asks(OF.spectate,"is_spectating")then return false end
return OF.spectate.is_spectating(aL)==true
end
function G.shown(N)if G.as(N)==nil then return false end
if not G.available()then return false end
if T(N)==nil and G.round_hides(N)then
return false
end
if aE(N)then return false end
local np=gNetworkPlayers[N]if np==nil or not np.connected then return false end
local m=gMarioStates[N]if m==nil or m.marioObj==nil then return false end
if is_player_active(m)==0 then return false end
local me=gNetworkPlayers[0]if me~=nil and np.currAreaIndex~=me.currAreaIndex then return false end
if me~=nil and np.currLevelNum~=me.currLevelNum then return false end
return true
end
local ai={}
local P={}G.props=ai
local function aM(ad)
local o=ai[ad]ai[ad]=nil
P[ad]=nil
if o==nil then return false end
if OF.util.owns(o)then obj_mark_for_deletion(o)end
return true
end
function G.forget_all()for i=0,MAX_PLAYERS-1 do
ai[i]=nil
P[i]=nil
end
end
G.TELEPORT_JUMP=400
local function aR(o)if o==nil then return end
o.oInteractType=0
o.oIntangibleTimer=-1
o.oCollisionDistance=0
o.oAnimState=0
end
local function aX(o,m)
local jump=math.abs(o.oPosX-m.pos.x)+math.abs(o.oPosZ-m.pos.z)+math.abs(o.oPosY-m.pos.y)if jump>G.TELEPORT_JUMP then
OF.util.skip_interpolation(o)G.skipped=(G.skipped or 0)+1
end
o.oPosX,o.oPosY,o.oPosZ=m.pos.x,m.pos.y,m.pos.z
local y=O("y",m.playerIndex,m)if type(y)=="number"then o.oPosY=y end
o.oFaceAngleYaw=m.faceAngle.y
local aN=m.marioObj.header.gfx
local ae=o.header.gfx
local aA=aD(m.playerIndex,P[m.playerIndex])ae.scale.x,ae.scale.y,ae.scale.z=aN.scale.x*aA,aN.scale.y*aA,aN.scale.z*aA
if(aN.node.flags&aq)~=0 then
ae.node.flags=ae.node.flags|aq
else
ae.node.flags=ae.node.flags&~aq
end
local J=OF.costumes
local key=P[m.playerIndex]
local aO=J~=nil and J.BILLBOARDED~=nil
and J.BILLBOARDED[key]if not aO and O("flat",key)==true then aO=true end
if aO then
local follows=(J~=nil and J.CAM_FOLLOWING~=nil
and J.CAM_FOLLOWING[key]==true)or O("cam",key)==true
local aU=not follows or J==nil or J.vanilla_turn==nil
or J.vanilla_turn()==J.FACING_FLAT
local on=aU and ap or av
local off=aU and av or ap
ae.node.flags=(ae.node.flags&~off)|on
end
O("pose",o,m)end
function G.keep_in_step()for i=0,MAX_PLAYERS-1 do
local want=G.shown(i)
local have=ai[i]if have~=nil and have.activeFlags==0 then
ai[i]=nil
P[i]=nil
have=nil
end
local key=G.as(i)if have~=nil and key~=nil and P[i]~=key then
aM(i)have=nil
end
if want and have==nil then
local m=gMarioStates[i]
local o=OF.slots.spawn_non_sync(aG,aS(key),m.pos.x,m.pos.y,m.pos.z,aR)if o~=nil then
ai[i]=o
P[i]=key
aX(o,m)end
elseif not want and have~=nil then
aM(i)end
end
end
local function aZ(m)if m==nil or m.marioObj==nil then return end
local o=ai[m.playerIndex]if o==nil or o.activeFlags==0 then return end
if not G.shown(m.playerIndex)then return end
aX(o,m)
local aV=m.marioObj.header.gfx.node
aV.flags=aV.flags|aQ
end
hook_event(HOOK_UPDATE,G.keep_in_step)hook_event(HOOK_MARIO_UPDATE,aZ)
function G.drop_all()for i=0,MAX_PLAYERS-1 do aM(i)end
end
hook_event(HOOK_ON_LEVEL_INIT,G.forget_all)hook_event(HOOK_ON_SYNC_VALID,G.drop_all)
OF.areaForgets=OF.areaForgets or{}
OF.areaForgets["possess props"]=G.forget_all
hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)if m==nil then return end
aM(m.playerIndex)if not OF.util.is_host()then return end
OF.util.publish_row(m.playerIndex,U,"")end)G.PACKET_SET="possset"G.PACKET_ASK="possask"
local function R(key)
OF.util.publish_row(0,U,key or"")end
local aB=false
local function aF()
local hiding=G.round_hides()if hiding==aB then return false end
aB=hiding
if not hiding then return false end
if G.as(0)==nil then return false end
OF.notify.show("A round is on, so you are yourself again until it ends","info",6)return true
end
hook_event(HOOK_UPDATE,aF)
function G.set(ag,key)if key~=nil then
local aC=G.catalogue()if aC==nil then
return false,"This build has nothing to be."end
if aC.BY_KEY[key]==nil then
return false,"There is nothing by that name."end
end
if ag==0 then
if key~=nil and not OF.perms.can("possess_self")then
return false,"Your rank cannot do that.","possess_self"end
R(key)return true
end
if not OF.perms.can("possess_other")then
return false,"Your rank cannot do that.","possess_other"end
local aj=network_global_index_from_local(ag)if aj==nil then return false,"They are not here."end
if not OF.util.is_host()then
OF.util.send_to_host({ofp=G.PACKET_ASK,who=aj,off=(key==nil)and 1 or 0,key=key or"off",})return true,"Asked the host."end
if not OF.util.send_to_player(ag,{ofp=G.PACKET_SET,off=(key==nil)and 1 or 0,key=key or"off",})then
return false,"They are not here to tell."end
return true
end
function G.release_all()if not OF.util.is_host()then return 0 end
local n=0
for i=0,MAX_PLAYERS-1 do
local a_=gNetworkPlayers[i]
local row=gPlayerSyncTable[i]if a_~=nil and a_.connected and row~=nil and row[U]~=nil and row[U]~=""then
if i==0 then
R(nil)n=n+1
elseif OF.util.send_to_player(i,{ofp=G.PACKET_SET,off=1,key="off"})then
n=n+1
end
end
end
return n
end
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if data==nil or data.ofp~=G.PACKET_SET then return end
if not OF.util.from_host(data)then return end
local key=data.key
if data.off==1 then key=nil end
local al=G.catalogue()if key~=nil and(al==nil or al.BY_KEY[key]==nil)then return end
R(key)if key==nil then
OF.notify.show("You are yourself again","info",5)else
OF.notify.show("The host made you a @ - the world stops seeing you","info",7,al.BY_KEY[key].name)end
end)hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if data==nil or data.ofp~=G.PACKET_ASK then return end
if not OF.util.is_host()then return end
local ao,aa=OF.util.asked_by(data)if ao==nil then return end
if OF.util.asks(OF.net,"do_budget")and not OF.net.do_budget(ao)then return end
if OF.perms.tier(ao)<OF.perms.required("possess_other",ao)then
OF.notify.send_to(aa,"Your rank cannot do that.","bad",5)return
end
local target=OF.util.local_from_global(data.who)
local may,aW=OF.util.may_touch(ao,target)if not may then
OF.util.tell_asker(aa,aW)return
end
local key=data.key
if data.off==1 then key=nil end
local ok,why=G.set(target,key)if not ok then OF.util.tell_asker(aa,why)end
end)
function G.hides_from_world(aP)return G.shown(aP)end
