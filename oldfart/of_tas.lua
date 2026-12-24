OF=OF or{}
OF.tas=OF.tas or{}
local G=OF.tas
G.MAX_FRAMES=30*60*10
G.PATH="tas/take.bin"G.OLD_PATH="tas/take.txt"G.FORM="OFTAS1"G.BIN_MAGIC="OFT2"G.HEAD_FORMAT="<i4i4i4I4B"G.START_FORMAT="<i4i4i4i4i4i4i4i4i4"G.FRAME_FORMAT="<i2i2i2I2I2i4i4i4i4"G.NO_YAW=-2147483648
local aI=5*30
G.mode="idle"G.take=nil
G.frame=0
G.driftAt=nil
G.driftBy=0
G.counted=0
local al=0
local ai=0
local ae,ad="tas_readout","tas_pad"
local T={}
local function word(key)if T[key]==nil then T[key]=OF.store.load(key)=="on"end
return T[key]end
local function R(key,on)T[key]=on==true
OF.util.store(key,on and"on"or"off")end
function G.forget_settings()T={}end
function G.readouts_on()return word(ae)end
function G.pad_on()if word(ad)then return true end
return OF.util.asks(OF.cheats,"is_on")and OF.cheats.is_on("inputs")==true
end
function G.pad_follows(on)R(ad,on==true)return true
end
function G.set_readouts(on)R(ae,on)G.counted=0
return true
end
function G.set_pad(on)R(ad,on)
local aj=OF.cheats
if OF.util.asks(aj,"set_mine")then
local wanted=nil
if on then
wanted=true
elseif OF.util.asks(aj,"room_level")and aj.room_level("inputs")~=nil then
wanted=false
end
local ok,why=aj.set_mine("inputs",wanted)R(ad,on)if not ok and why~=nil then return false,why end
end
return true
end
function G.reset_screen()
local moved=G.readouts_on()or G.pad_on()if G.readouts_on()then G.set_readouts(false)end
if G.pad_on()then G.set_pad(false)end
return moved
end
function G.refusal()if OF.groups.plays(0)then
return"TAS tools rest while you are in a race or a round."end
if OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()and OF.util.can_play(0)then
return"TAS tools rest while you are in a race or a round."end
return nil
end
local function ap(np)return{level=np.currLevelNum,area=np.currAreaIndex,act=np.currActNum,frames=0,sx={},sy={},mag={},down={},pressed={},yaw={},px={},py={},pz={}}end
local function J(aL)
local was=G.mode
G.mode="idle"if was=="rec"and G.take~=nil and G.take.frames>0 then
local ok,why=G.save()if not aL then
if ok then
OF.notify.show("Recorded @ frames","good",4,tostring(G.take.frames))else
OF.notify.show(why or"The take could not be saved.","warn",5)end
end
elseif was=="play"and not aL then
if G.driftAt~=nil then
OF.notify.show("Playback left your path at frame @","info",6,tostring(G.driftAt))else
OF.notify.show("Playback matched every frame","good",5)end
end
end
function G.record()
local why=G.refusal()if why~=nil then return false,why end
if G.mode~="idle"then J(true)end
local ba=gNetworkPlayers[0]if ba==nil then return false,"Nothing is loaded."end
local ok=OF.net.reload_here()if not ok then return false,"This map has no entry to start a take from."end
G.mode="armrec"al=ai
return true
end
function G.record_here()
local why=G.refusal()if why~=nil then return false,why end
if G.mode~="idle"then J(true)end
local a7=gNetworkPlayers[0]
local m=gMarioStates[0]if a7==nil or m==nil or m.pos==nil then return false,"Nothing is loaded."end
local take=ap(a7)take.start={x=m.pos.x,y=m.pos.y,z=m.pos.z,yaw=m.faceAngle.y,vx=m.vel.x,vy=m.vel.y,vz=m.vel.z,fwd=m.forwardVel,action=OF.act.of(m)}G.take=take
G.loaded=true
G.frame=0
G.mode="rec"return true
end
local X=false
function G.put_at_start(m)
local take=G.take
local st=take~=nil and take.start or nil
if st==nil or m==nil then return false end
m.pos.x,m.pos.y,m.pos.z=st.x,st.y,st.z
m.vel.x,m.vel.y,m.vel.z=st.vx,st.vy,st.vz
m.forwardVel=st.fwd
m.faceAngle.y=st.yaw
if type(st.action)=="number"and st.action~=0 and OF.act.of(m)~=st.action then
pcall(set_mario_action,m,st.action,0)end
return true
end
function G.play()
local why=G.refusal()if why~=nil then return false,why end
local take=G.load()if take==nil or take.frames==0 then return false,"There is no take to play."end
if G.mode~="idle"then J(true)end
local a_=gNetworkPlayers[0]if take.start~=nil and a_~=nil and a_.currLevelNum==take.level
and a_.currAreaIndex==take.area then
G.frame=0
G.driftAt,G.driftBy=nil,0
X=true
G.mode="play"return true
end
local ok=OF.net.warp_local(take.level,take.area,take.act,nil,"That take's entry cannot be reached from here.")if not ok then return false,"That take's entry cannot be reached from here."end
G.mode="armplay"al=ai
return true
end
function G.stop()if G.mode=="idle"then return false,"Nothing is recording or playing."end
J(false)return true
end
function G.forget()J(true)G.take=nil
G.loaded=true
local a0=OF.fsb.fs(false)if a0~=nil then
pcall(function()
local aO=false
for _,path in ipairs({G.PATH,G.OLD_PATH})do
if a0:get_file(path)~=nil then
a0:delete_file(path)aO=true
end
end
if aO then OF.fsb.mark("tas")end
end)end
return true
end
local function aN()if G.mode=="armrec"then
G.take=ap(gNetworkPlayers[0])G.loaded=true
G.frame=0
G.mode="rec"elseif G.mode=="armplay"then
G.frame=0
G.driftAt,G.driftBy=nil,0
X=G.take~=nil and G.take.start~=nil
G.mode="play"end
end
local function round(value)value=tonumber(value)or 0
if value>=0 then return math.floor(value+0.5)end
return-math.floor(-value+0.5)end
function G.decode(text)if type(text)~="string"then return nil end
local lines={}for line in string.gmatch(text.."\n","([^\n]*)\n")do lines[#lines+1]=line end
local P={}for piece in string.gmatch((lines[1]or"").."|","([^|]*)|")do P[#P+1]=piece end
local a1,level,area,a8,frames=P[1],P[2],P[3],P[4],P[5]if a1~=G.FORM or(#P~=5 and#P~=14)then return nil end
for k=2,#P do
if tonumber(P[k])==nil then return nil end
end
frames=tonumber(frames)if frames>G.MAX_FRAMES or#lines<frames+1 then return nil end
local take={level=tonumber(level),area=tonumber(area),act=tonumber(a8),frames=frames,sx={},sy={},mag={},down={},pressed={},yaw={},px={},py={},pz={}}if#P==14 then
local h=function(k)return tonumber(P[k])end
take.start={x=h(6),y=h(7),z=h(8),yaw=h(9),vx=h(10)/100,vy=h(11)/100,vz=h(12)/100,fwd=h(13)/100,action=h(14)}end
for i=1,frames do
local f={}for piece in string.gmatch(lines[i+1]..",","([^,]*),")do f[#f+1]=piece end
if#f~=9 then return nil end
local function n(k)return tonumber(f[k])end
if n(1)==nil or n(2)==nil or n(3)==nil or n(4)==nil or n(5)==nil then
return nil
end
take.sx[i],take.sy[i],take.mag[i]=n(1)/100,n(2)/100,n(3)/100
take.down[i],take.pressed[i]=n(4),n(5)take.yaw[i]=n(6)take.px[i],take.py[i],take.pz[i]=n(7)or 0,n(8)or 0,n(9)or 0
end
return take
end
local function short(v)v=round(v)if v>32767 then return 32767 elseif v<-32768 then return-32768 end
return v
end
local function aW(v)return math.floor(tonumber(v)or 0)%65536
end
function G.encode_bin(take)
local aq=take.start
local out={G.BIN_MAGIC,string.pack(G.HEAD_FORMAT,round(take.level),round(take.area),round(take.act),math.max(0,round(take.frames)),aq~=nil and 1 or 0)}if aq~=nil then
out[#out+1]=string.pack(G.START_FORMAT,round(aq.x),round(aq.y),round(aq.z),round(aq.yaw),round(aq.vx*100),round(aq.vy*100),round(aq.vz*100),round(aq.fwd*100),round(aq.action or 0))end
for i=1,take.frames do
local yaw=take.yaw[i]out[#out+1]=string.pack(G.FRAME_FORMAT,short((take.sx[i]or 0)*100),short((take.sy[i]or 0)*100),short((take.mag[i]or 0)*100),aW(take.down[i]),aW(take.pressed[i]),yaw~=nil and round(yaw)or G.NO_YAW,round(take.px[i]or 0),round(take.py[i]or 0),round(take.pz[i]or 0))end
return table.concat(out)end
function G.decode_bin(bytes)if type(bytes)~="string"or string.sub(bytes,1,#G.BIN_MAGIC)~=G.BIN_MAGIC then return nil end
local ok,take=pcall(function()
local at=#G.BIN_MAGIC+1
local level,area,aX,frames,av
level,area,aX,frames,av,at=string.unpack(G.HEAD_FORMAT,bytes,at)if frames>G.MAX_FRAMES then return nil end
local t={level=level,area=area,act=aX,frames=frames,sx={},sy={},mag={},down={},pressed={},yaw={},px={},py={},pz={}}if av==1 then
local x,y,z,yaw,vx,vy,vz,aY,aG
x,y,z,yaw,vx,vy,vz,aY,aG,at=string.unpack(G.START_FORMAT,bytes,at)t.start={x=x,y=y,z=z,yaw=yaw,vx=vx/100,vy=vy/100,vz=vz/100,fwd=aY/100,action=aG}end
if#bytes-at+1~=frames*string.packsize(G.FRAME_FORMAT)then return nil end
for i=1,frames do
local sx,sy,aZ,aP,aC,yaw,px,py,pz
sx,sy,aZ,aP,aC,yaw,px,py,pz,at=string.unpack(G.FRAME_FORMAT,bytes,at)t.sx[i],t.sy[i],t.mag[i]=sx/100,sy/100,aZ/100
t.down[i],t.pressed[i]=aP,aC
if yaw~=G.NO_YAW then t.yaw[i]=yaw end
t.px[i],t.py[i],t.pz[i]=px,py,pz
end
return t
end)if not ok then return nil end
return take
end
function G.save()
local take=G.take
if take==nil then return false,"There is no take."end
local fs=OF.fsb.fs(true)if fs==nil then return false,"This build keeps no files."end
local ok=pcall(function()
local file=fs:get_file(G.PATH)if file==nil then file=fs:create_file(G.PATH,false)end
file:set_text_mode(false)file:set_compression(0)file:rewind()
local size=tonumber(file.size)or 0
if size>0 then file:erase(size)end
file:rewind()if file:write_bytes(G.encode_bin(take))~=true then error("write")end
if fs:get_file(G.OLD_PATH)~=nil then fs:delete_file(G.OLD_PATH)end
end)if not ok then return false,"The take could not be saved."end
OF.fsb.mark("tas")return true
end
function G.load()if G.take~=nil or G.loaded then return G.take end
G.loaded=true
local a2=OF.fsb.fs(false)if a2==nil then return nil end
local bytes,text=nil,nil
pcall(function()
local file=a2:get_file(G.PATH)if file~=nil then
file:set_text_mode(false)file:rewind()bytes=file:read_bytes(tonumber(file.size)or 0)return
end
file=a2:get_file(G.OLD_PATH)if file==nil then return end
file:set_text_mode(true)file:rewind()text=file:read_string()end)if bytes~=nil then
G.take=G.decode_bin(bytes)else
G.take=G.decode(text)end
return G.take
end
G.seen={sx=0,sy=0,down=0}hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 then return end
local c=m.controller
if c==nil then return end
if G.mode=="rec"then
local take=G.take
if take.frames>=G.MAX_FRAMES then
J(false)else
local i=take.frames+1
take.frames=i
take.sx[i],take.sy[i],take.mag[i]=c.stickX,c.stickY,c.stickMag
take.down[i],take.pressed[i]=c.buttonDown,c.buttonPressed
G.frame=i
end
elseif G.mode=="play"then
local take=G.take
if X then
X=false
G.put_at_start(m)end
local i=G.frame+1
if take==nil or i>take.frames then
J(false)else
G.frame=i
c.stickX,c.stickY,c.stickMag=take.sx[i],take.sy[i],take.mag[i]c.buttonDown,c.buttonPressed=take.down[i],take.pressed[i]end
end
if G.readouts_on()then G.counted=G.counted+1 end
G.seen.sx,G.seen.sy,G.seen.down=c.stickX or 0,c.stickY or 0,c.buttonDown or 0
end,OF.LOCAL_MARIO)hook_event(HOOK_MARIO_OVERRIDE_GEOMETRY_INPUTS,function(m)if m==nil or m.playerIndex~=0 then return end
local take=G.take
if take==nil then return end
if G.mode=="rec"and G.frame>0 then
if(m.intendedMag or 0)>0 then take.yaw[G.frame]=m.intendedYaw end
elseif G.mode=="play"and G.frame>0 then
local yaw=take.yaw[G.frame]if yaw~=nil and(m.intendedMag or 0)>0 then m.intendedYaw=yaw end
end
end)hook_event(HOOK_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 then return end
local take=G.take
if take==nil or G.frame==0 then return end
local i=G.frame
if G.mode=="rec"then
take.px[i],take.py[i],take.pz[i]=m.pos.x,m.pos.y,m.pos.z
elseif G.mode=="play"and G.driftAt==nil and take.px[i]~=nil then
local dx,dy,dz=m.pos.x-take.px[i],m.pos.y-take.py[i],m.pos.z-take.pz[i]
local by=math.sqrt(dx*dx+dy*dy+dz*dz)if by>1 then G.driftAt,G.driftBy=i,by end
end
end,OF.LOCAL_MARIO)G.GHOST_KEY="tas_studio_ghost"G.ghost={at=nil,t=0,armed=false,solid=nil,obj=nil}
function G.ghosts()
local list=rawget(_G,"OldfartGhosts")return type(list)=="table"and list or{}end
function G.ghost_pose(part,t)
local d=part~=nil and part.rows or nil
if type(d)~="table"then return nil end
local n=#d//7
if n==0 or t<d[1]or t>d[(n-1)*7+1]then return nil end
local lo,hi=0,n-1
while hi-lo>1 do
local aQ=(lo+hi)//2
if d[aQ*7+1]<=t then lo=aQ else hi=aQ end
end
if n==1 then hi=0 end
local a,b=lo*7,hi*7
local fa,fb=d[a+1],d[b+1]
local u=fb>fa and(t-fa)/(fb-fa)or 0
if u<0 then u=0 elseif u>1 then u=1 end
local function aM(i)return d[a+i]+(d[b+i]-d[a+i])*u end
local turn=((d[b+5]-d[a+5]+0x8000)%0x10000)-0x8000
local frame=d[a+7]if d[a+6]==d[b+6]and d[b+7]>=d[a+7]then frame=aM(7)end
return aM(2),aM(3),aM(4),math.floor(d[a+5]+turn*u)%0x10000,d[a+6],math.floor(frame)end
local function O(g)
local a3=gNetworkPlayers[0]if g==nil or a3==nil or type(g.parts)~="table"then return nil,nil end
for i,p in ipairs(g.parts)do
if p.level==a3.currLevelNum and p.area==a3.currAreaIndex then return p,i end
end
return nil,nil
end
local function ag(g)
local p=g.parts[#g.parts]return p~=nil and p.rows[#p.rows-6]or 0
end
function G.ghost_solid()
local g=G.ghost.at~=nil and G.ghosts()[G.ghost.at]or nil
if G.ghost.solid~=nil then return G.ghost.solid end
return g~=nil and g.look=="solid"end
local function U()
local o=G.ghost.obj
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
G.ghost.obj=nil
if OF.util.asks(OF.ghostlook,"remove")then OF.ghostlook.remove(G.GHOST_KEY)end
end
local function ah(x,y,z,yaw,aR,frame)
local o=G.ghost.obj
if o==nil or o.activeFlags==0 then
local me=gNetworkPlayers[0]o=OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_MARIO,x,y,z,function(n)n.globalPlayerIndex=me~=nil and me.globalIndex or 0
n.oIntangibleTimer=-1
n.oInteractType=0
end)G.ghost.obj=o
if o==nil then return end
end
local ak=o.header.gfx
local flags=tonumber(ak.node.flags)or 0
if OF.util.has_flag(flags,GRAPH_RENDER_HAS_ANIMATION or 32)then ak.node.flags=flags-(GRAPH_RENDER_HAS_ANIMATION or 32)end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oMoveAngleYaw=yaw,yaw
ak.pos.x,ak.pos.y,ak.pos.z=x,y,z
ak.angle.x,ak.angle.y,ak.angle.z=0,yaw,0
local aD=OF.util.asks(OF.replay,"anim_pointer")and OF.replay.anim_pointer(aR)or nil
if aD~=nil then
local aw=ak.animInfo
aw.curAnim,aw.animID,aw.animAccel,aw.animFrame=aD,aR,0,frame
aw.animYTrans=(OF.replay and OF.replay.ROOT_SCALE)or 0xBD
end
end
local function aF(x,y,z,yaw,aS,frame)if G.ghost_solid()then
if OF.util.asks(OF.ghostlook,"remove")then OF.ghostlook.remove(G.GHOST_KEY)end
return ah(x,y,z,yaw,aS,frame)end
if G.ghost.obj~=nil then
local o=G.ghost.obj
G.ghost.obj=nil
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local me=gNetworkPlayers[0]if OF.util.asks(OF.ghostlook,"show")then
OF.ghostlook.show(G.GHOST_KEY,me~=nil and me.globalIndex or 0,E_MODEL_MARIO,x,y,z,0,yaw,0,aS,frame)end
end
function G.ghost_play(i)
local g=G.ghosts()[i]if g==nil or type(g.parts)~="table"or g.parts[1]==nil then return false,"There is no such ghost."end
if G.refusal()~=nil then return false,G.refusal()end
U()G.ghost.at,G.ghost.t=i,0
local _,k=O(g)G.ghost.armed=k~=1
if G.ghost.armed then
OF.notify.show(OF.lang.fill("The ghost waits for you in @.",
OF.util.level_name(g.parts[1].level,g.parts[1].area)or OF.lang.t("its level")),"info",4)else
OF.notify.show(OF.lang.fill("The ghost of @ runs.",tostring(g.name or"?")),"info",3)end
return true
end
function G.ghost_stop()
local was=G.ghost.at~=nil
U()G.ghost.at,G.ghost.armed,G.ghost.t=nil,false,0
return was
end
function G.set_ghost_solid(on)G.ghost.solid=on and true or false
return true
end
function G.ghost_step()
local gh=G.ghost
if gh.at==nil then return end
if G.refusal()~=nil then
G.ghost_stop()return
end
local g=G.ghosts()[gh.at]if g==nil then return G.ghost_stop()end
if gh.armed then return end
gh.t=gh.t+1
if gh.t>ag(g)then
G.ghost_stop()
OF.notify.show("The ghost reached its end.","info",3)return
end
local part=O(g)
local x,y,z,yaw,aT,frame=nil,nil,nil,nil,nil,nil
if part~=nil then x,y,z,yaw,aT,frame=G.ghost_pose(part,gh.t)end
if x==nil then
U()return
end
aF(x,y,z,yaw,aT,frame)end
local function ao()
local aU=G.ghost
local g=aU.at~=nil and G.ghosts()[aU.at]or nil
if g==nil then return end
local _,k=O(g)if k==1 then
aU.armed,aU.t=false,0
end
aU.obj=nil
end
hook_event(HOOK_ON_LEVEL_INIT,function()if G.mode=="armrec"or G.mode=="armplay"then aN()end
ao()end)hook_event(HOOK_UPDATE,function()ai=ai+1
G.ghost_step()if G.mode~="idle"and G.refusal()~=nil then
J(true)
OF.notify.show("TAS tools rest while you are in a race or a round.","info",5)end
if(G.mode=="armrec"or G.mode=="armplay")and ai-al>aI then
G.mode="idle"
OF.notify.show("The level entry never came, so nothing started.","warn",5)end
if not OF.util.menu_has_screen()and OF.util.asks(OF.input,"pressed")then
if G.mode~="idle"and OF.input.pressed(D_JPAD)and not(OF.util.asks(OF.quickslots,"claims")and OF.quickslots.claims(D_JPAD))then
G.stop()end
end
end)G.ROW_KEY="ofTasPlay"
local ab=false
function G.publish_playing()
local now=G.mode=="play"if now==ab then return false end
ab=now
OF.util.publish_row(0,"ofTasPlay",now)return true
end
function G.replaying(li)if li==nil or li==0 then return G.mode=="play"end
local row=gPlayerSyncTable[li]if row==nil or row[G.ROW_KEY]~=true then return false end
if OF.groups.plays(li)then return false end
if OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()and OF.util.can_play(li)then
return false
end
return true
end
function G.untouchable(a,b)return G.replaying(a)or G.replaying(b)end
hook_event(HOOK_ALLOW_INTERACT,function(m,o,ax)if m==nil or o==nil or ax~=INTERACT_PLAYER then return end
for j=0,MAX_PLAYERS-1 do
local other=gMarioStates[j]if other~=nil and other.marioObj==o then
if G.untouchable(m.playerIndex,j)then return false end
return
end
end
end)hook_event(HOOK_ALLOW_PVP_ATTACK,function(ay,aH)if ay==nil or aH==nil then return end
if G.untouchable(ay.playerIndex,aH.playerIndex)then return false end
end)hook_event(HOOK_UPDATE,function()G.publish_playing()end)
local function aB(aV)return string.format("0x%08X",math.floor(tonumber(aV)or 0)%0x100000000)end
function G.readout_lines(m)
local lines={}
local frame=G.counted
if G.mode=="rec"then
lines[#lines+1]=OF.lang.fill("Recording - frame @",tostring(G.frame))elseif G.mode=="play"then
lines[#lines+1]=OF.lang.fill("Playing - frame @ of @",tostring(G.frame),tostring(G.take and G.take.frames or 0))else
lines[#lines+1]=OF.lang.fill("Frame @",tostring(frame))end
local h=math.sqrt(m.vel.x*m.vel.x+m.vel.z*m.vel.z)lines[#lines+1]=string.format("Speed %.2f   H %.2f   Y %.2f",m.forwardVel,h,m.vel.y)lines[#lines+1]=string.format("X %.1f   Y %.1f   Z %.1f",m.pos.x,m.pos.y,m.pos.z)lines[#lines+1]=string.format("Facing %.0f   Action %s",m.faceAngle.y,aB(OF.act.of(m)))if G.mode=="play"and G.driftAt~=nil then
lines[#lines+1]=OF.lang.fill("Off the path since frame @",tostring(G.driftAt))end
return lines
end
G.PAD={{"A",A_BUTTON},{"B",B_BUTTON},{"Z",Z_TRIG},{"L",L_TRIG},{"R",R_TRIG},{"S",START_BUTTON},{"C^",U_CBUTTONS},{"Cv",D_CBUTTONS},{"C<",L_CBUTTONS},{"C>",R_CBUTTONS},}
local am={alpha=150}
local function az(m)
local lines=G.readout_lines(m)
local x,y,scale=16,djui_hud_get_screen_height()*0.28,0.8
local aA=0
for _,line in ipairs(lines)do
local w=OF.util.width(line,scale)if w>aA then aA=w end
end
local step=OF.util.line_height(scale)+1
OF.util.plate(x-6,y-4,aA+12,#lines*step+8,am)for i,line in ipairs(lines)do
OF.util.text(line,x,y+(i-1)*step,scale,230,230,230,255)end
end
local aa,N=64,0.6
function G.pad_rect()if not G.pad_on()then return nil end
local x=16
local y=djui_hud_get_screen_height()-aa-80
local detail=OF.util.line_height(N)+4
return x-6,y-6,aa+12+150,aa+12+detail
end
local function aJ()
local aK=G.seen
local size=aa
local x=16
local y=djui_hud_get_screen_height()-size-80
local bb,py,pw,ph=G.pad_rect()
local detail=OF.util.asks(OF.cheats,"inputs_detail")and OF.cheats.inputs_detail(gMarioStates[0])or nil
if detail~=nil then
pw=math.max(pw,OF.util.width(detail,N)+12)end
OF.util.plate(bb or(x-6),py or(y-6),pw or(size+162),ph or(size+12),am)if detail~=nil then
OF.util.text(detail,x,y+size+4,N,230,230,230,255)end
OF.util.rect(x,y,size,size,60,60,60,200)
local a4=x+size*0.5+(aK.sx/64)*(size*0.5)-4
local a5=y+size*0.5-(aK.sy/64)*(size*0.5)-4
OF.util.rect(a4,a5,8,8,255,255,255,255)for i,entry in ipairs(G.PAD)do
local col=(i-1)%5
local a6=y+math.floor((i-1)/5)*32
local a9=OF.util.has_flag(aK.down,entry[2])
local r,g,b=110,110,110
if a9 then r,g,b=255,230,90 end
OF.util.text(entry[1],x+size+12+col*30,a6,0.8,r,g,b,255)end
end
hook_event(HOOK_ON_HUD_RENDER,function()
local aE,pad=G.readouts_on(),G.pad_on()if not aE and not pad and G.mode=="idle"then return end
if OF.util.menu_has_screen()then return end
local m=gMarioStates[0]if m==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)if pad then aJ()end
if G.refusal()~=nil then return end
if aE or G.mode~="idle"then az(m)end
end,{group="FREE"})
function G.build_page(panel)
local rows={}
local why=G.refusal()if why~=nil then
table.insert(rows,panel.label_row("   "..OF.lang.t(why)))end
table.insert(rows,panel.with_help(panel.row(panel.tick(G.readouts_on(),OF.lang.t("Frame readouts on screen")),255,255,255,
function()OF.util.report(G.set_readouts(not G.readouts_on()))end),
OF.lang.t("a frame counter, your speed, position, facing and action")))table.insert(rows,panel.with_help(panel.row(panel.tick(G.pad_on(),OF.lang.t("Input display on screen")),255,255,255,
function()OF.util.report(G.set_pad(not G.pad_on()))end),
OF.lang.t("the stick and every button Mario was given, each frame")))table.insert(rows,panel.header_row(OF.lang.t("Record and replay")))if G.mode=="rec"or G.mode=="armrec"then
table.insert(rows,panel.with_help(panel.row(
OF.lang.t("Stop recording  (or D-pad down)"),255,140,90,
function()OF.util.report(G.stop())end),
OF.lang.t("keeps the take on this machine")))elseif G.mode=="play"or G.mode=="armplay"then
table.insert(rows,panel.with_help(panel.row(
OF.lang.t("Stop playback  (or D-pad down)"),255,140,90,
function()OF.util.report(G.stop())end),
OF.lang.t("hands the pad back to you")))else
table.insert(rows,panel.with_help(panel.pop_row(OF.lang.t("Record..."),{panel.with_help(panel.row(
OF.lang.t("Record from the level entry"),255,255,255,
function()OF.util.report(G.record());panel.close()end),
OF.lang.t("sends you back to where you entered, then records every frame")),panel.with_help(panel.row(
OF.lang.t("Record from where you stand"),255,255,255,
function()OF.util.report(G.record_here());panel.close()end),
OF.lang.t("starts at once, and playback puts you back here first")),}),OF.lang.t("from the level entry, or from where you stand")))
local take=G.load()if take~=nil and take.frames>0 then
table.insert(rows,panel.with_help(panel.row(
OF.lang.fill("Play it back  (@ frames)",tostring(take.frames)),255,255,255,
function()OF.util.report(G.play());panel.close()end),take.start~=nil
and OF.lang.fill("from where it began in @",
OF.util.level_name(take.level,take.area)or OF.lang.t("its level"))or OF.lang.fill("from the entry of @",
OF.util.level_name(take.level,take.area)or OF.lang.t("its level"))))table.insert(rows,panel.with_help(panel.confirm_row("tasforget",
OF.lang.t("Forget the take"),255,180,120,
function()OF.util.report(G.forget())end),
OF.lang.t("the recorded inputs go from this machine")))end
end
table.insert(rows,panel.label_row("   "..OF.lang.t("A take replays your inputs, not the world.")))table.insert(rows,panel.label_row("   "..OF.lang.t("Enemies and players can differ, so it shows")))table.insert(rows,panel.label_row("   "..OF.lang.t("the frame where you left the recorded path.")))table.insert(rows,panel.label_row("   "..OF.lang.t("A take is inputs only - for save states use the Practice room.")))table.insert(rows,panel.header_row(OF.lang.t("Studio ghosts")))
local list=G.ghosts()if#list==0 then
table.insert(rows,panel.label_row("   "..OF.lang.t("None here. The Studio saves a ghost from its Runs list")))table.insert(rows,panel.label_row("   "..OF.lang.t("file; put it into this mod's folder.")))end
for i,g in ipairs(list)do
local where=type(g.parts)=="table"and g.parts[1]~=nil
and(OF.util.level_name(g.parts[1].level,g.parts[1].area)or OF.lang.t("its level"))or"?"
local on=G.ghost.at==i
table.insert(rows,panel.with_help(panel.row(panel.tick(on,OF.lang.fill("Ghost: @",tostring(g.name or i))),255,255,255,
function()if on then G.ghost_stop()else OF.util.report(G.ghost_play(i))end
end),
OF.lang.fill("runs in @, from its entry",where)))end
if#list>0 then
table.insert(rows,panel.with_help(panel.row(panel.tick(G.ghost_solid(),OF.lang.t("Solid ghost")),255,255,255,
function()OF.util.report(G.set_ghost_solid(not G.ghost_solid()))end),
OF.lang.t("off: see-through, the mod's ghost look")))end
table.insert(rows,panel.back_row())return rows
end
