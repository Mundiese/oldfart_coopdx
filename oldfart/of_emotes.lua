OF=OF or{}
OF.emotes=OF.emotes or{}
local G=OF.emotes
local am=-1
local function at_load(name)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then
G.missing=G.missing or{}G.missing[name]=true
return nil
end
return fn
end
local av=at_load("set_character_animation")
local aq=at_load("mario_set_forward_vel")
local aC=at_load("hook_mario_action")
local aS=at_load("play_character_sound")G.PLAYS_OVER={ACT_IDLE,ACT_PANTING,ACT_STANDING_AGAINST_WALL}
local ai={}for _,bR in ipairs(G.PLAYS_OVER)do ai[bR]=true end
function G.plays_over(bS)return ai[bS]==true
end
local aR=ACT_FLAG_CUSTOM_ACTION or 0x40000000
local bp=ACT_FLAG_IDLE or 0x400000
local bx=ACT_FLAG_AIR or 0x800
local bq=ACT_FLAG_SWIMMING or 0x2000
local aB=math.floor((ACT_GROUP_STATIONARY or 0)/0x40)%8
local function R(m)
local ag=m.action
if ag==nil or ai[ag]then return false end
local has=OF.util.has_flag
if not has(ag,aR)or not has(ag,bp)then return false end
if has(ag,bx)or has(ag,bq)then return false end
if OF.util.action_group(ag)~=aB then return false end
if OF.OWN_ACTIONS~=nil and OF.OWN_ACTIONS[ag]~=nil then return false end
return m.pos~=nil and m.floorHeight~=nil and m.pos.y<=m.floorHeight+4
end
G.foreign_idle=R
local function P(m)return ai[m.action]==true or R(m)end
G.stands_over=P
local aj=false
function G.ready()return aj end
G.HOLD_MAX=1200
G.GESTURE=90
G.POSE_TAIL=90
G.GESTURE_MIN=40
G.GAP=30
local aN=0x1D
local O=0xCD
local ay=0x22
local a7=0x30
local a8=0x7A
local aV=0x5E
local ak=0x59
local aD=0xB3
local br=36
local az=11
local T=33
local aA=42
local bL=34
local aO=24
local aW=15
local bz=6
local U=1
local bA=7
local a9=25
local ba=26
G.CATALOGUE={{id=1,key="wave",name="Wave",anim=aN,hold=true,says="Hello, and goodbye",voice=br},{id=7,key="cheer",name="High five",anim=O,swing={39,61},hold=true,says="Well done",voice=T,beats={{at=42,voice=az}}},{id=8,key="salute",name="Salute",anim=ay,swing={13,26},hold=true,says="Respect, or sorry",voice=U},{id=13,key="cough",name="Clear your throat",anim=a7,hold=true,says="Ahem - over here",voice=aO,beats={{at=25,voice=ba},{at=50,voice=a9},{at=71,voice=aO},}},{id=25,key="shock",name="Shocked",anim=a8,clip="of_emote_shock",swing={27,44},hold=true,says="You did what?",voice=bz,beats={{at=5,voice=aW}}},{id=44,key="capless",name="No idea",anim=aV,clip="of_emote_shrug",swing={11,33},hold=true,says="No idea at all",voice=bL},{id=54,key="lift",name="Flex muscles",anim=ak,clip="of_emote_flex",swing={36,53},hold=true,says="Give me a hand with this",voice=bA},{id=56,key="dance",name="Dance",anim=aD,clip="of_emote_dance",hold=true,says="Let's dance",voice=aA},{id=57,key="victory",name="Victory",anim=O,clip="of_win_stand",round=true,hold=true,says="We won",voice=T},{id=58,key="sit",name="Sit down",anim=ak,clip="of_fg_carpet_sit",hold=true,says="Taking a seat",silent=true},{id=60,key="clap",name="Applause",anim=O,clip="of_emote_clap",hold=true,says="Well played",voice=T},{id=61,key="follow",name="Follow me",anim=aN,clip="of_emote_follow",hold=true,says="This way",voice=az},{id=62,key="wait",name="Wait here",anim=ay,clip="of_emote_stop",hold=true,says="Hold on a second",voice=U},{id=63,key="sixseven",name="67",anim=O,clip="of_emote_sixseven",hold=true,says="Six seven",voice=U},{id=65,key="hooray",name="Hooray",anim=O,clip="of_win_stand",hold=true,says="Yes, yes, yes",voice=T},{id=66,key="dab",name="Dab",anim=O,clip="of_emote_dab",hold=true,says="Dab",voice=T},{id=67,key="twerk",name="Twerk",anim=aD,clip="of_emote_twerk",hold=true,says="Shake it",voice=aA},{id=68,key="pushups",name="Push-ups",anim=ak,clip="of_emote_pushups",hold=true,says="Feel the burn",voice=U},{id=69,key="teabag",name="Teabag",anim=ak,clip="of_emote_teabag",hold=true,says="Too easy",voice=U},}G.BY_KEY={}G.BY_ID={}for _,entry in ipairs(G.CATALOGUE)do
G.BY_KEY[entry.key]=entry
G.BY_ID[entry.id]=entry
end
G.DEFAULT_SLOTS={1,61,62,60,65,58,7,8,44}G.RETIRED_IDS={[6]=true,[21]=true,[22]=true,[23]=true,[26]=true,[28]=true,[29]=true,[31]=true,[36]=true,[37]=true,[38]=true,[40]=true,[41]=true,[42]=true,[45]=true,[46]=true,[47]=true,[48]=true,[49]=true,[50]=true,[52]=true,[2]=true,[3]=true,[4]=true,[5]=true,[9]=true,[11]=true,[12]=true,[14]=true,[15]=true,[16]=true,[17]=true,[18]=true,[19]=true,[20]=true,[24]=true,[27]=true,[30]=true,[32]=true,[33]=true,[34]=true,[35]=true,[39]=true,[43]=true,[51]=true,[53]=true,[55]=true,[10]=true,[59]=true,[64]=true}G.SLOTS=#G.DEFAULT_SLOTS
G.WHEEL={}for bB,id in ipairs(G.DEFAULT_SLOTS)do
G.WHEEL[bB]=G.BY_ID[id]end
G.PAGE2_SLOTS={66,67,68,56,13,63,69,54,25}G.WHEEL2={}for bC,id in ipairs(G.PAGE2_SLOTS)do
G.WHEEL2[bC]=G.BY_ID[id]end
G.page=1
function G.wheel()return G.page==2 and G.WHEEL2 or G.WHEEL
end
function G.entry_of(key)if type(key)~="string"then return nil end
return G.BY_KEY[key]end
function G.hears(b5)return true
end
function G.round_is_running(aE)if G.round_wheel(aE)then return false end
return not OF.groups.affects(aE)end
function G.round_wheel(bb)
local cf,modes=OF.groups,OF.gamemodes
if cf==nil or modes==nil or type(cf.mine)~="function"or type(modes.contract_value)~="function"then
return false
end
if cf.mine()~=cf.MODE or cf.of(bb or 0)~=cf.MODE then return false end
if modes.state()==modes.OFF then return false end
local mode=modes.current()
local v=mode~=nil and modes.contract_value(mode,"emotes")or"off"return v=="wheel"or v=="figure"end
function G.face_camera(m)
local modes=OF.gamemodes
if m==nil or modes==nil or type(modes.contract_value)~="function"then return false end
local mode=modes.current()if mode==nil or modes.contract_value(mode,"face")~="camera"then return false end
local L=rawget(_G,"gLakituState")if L==nil or L.pos==nil or m.faceAngle==nil then return false end
local yaw=OF.util.optional("atan2s",nil,L.pos.z-m.pos.z,L.pos.x-m.pos.x)if type(yaw)~="number"then return false end
m.faceAngle.y=yaw
if m.marioObj~=nil and m.marioObj.header~=nil and m.marioObj.header.gfx~=nil then
m.marioObj.header.gfx.angle.y=yaw
end
return true
end
function G.allowed_here()return not G.round_is_running()end
function G.allowed_for(X)if not G.dancing_the_win(X)then
if not G.allowed_here()then return false end
if G.round_is_running(X)then return false end
end
if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(X)then
return false
end
if OF.util.asks(OF.possess,"hides_from_world")and OF.possess.hides_from_world(X)then
return false
end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(X)then
return false
end
return true
end
function G.may()if not aj then
return false,"This build cannot play emotes."end
if G.round_is_running()then
return false,"Not while a round is running."end
if OF.util.asks(OF.perms,"can")and not OF.perms.can("fun_self")then
return false,"Your rank cannot do that.","fun_self"end
if OF.util.asks(OF.perms,"can")and not OF.perms.can("chat")then
return false,"Your rank cannot do that.","chat"end
if OF.util.asks(OF.mute,"is_muted")and OF.mute.is_muted(0)then
return false,"You are muted."end
if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(0)then
return false,"Not from in there."end
if OF.util.asks(OF.possess,"hides_from_world")and OF.possess.hides_from_world(0)then
return false,"Not while you are a thing."end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)then
return false,"Not while you are watching."end
return true
end
local aX={}
local aP=-10000
local bd=0
function G.clock()
local bE=OF.util.optional("get_global_timer",nil)if type(bE)=="number"then return bE end
return bd
end
local function aQ(bf)
local row=gPlayerSyncTable[bf]if row==nil then return nil end
return G.BY_ID[row.ofEmote or 0]end
function G.current(aF)
local entry=aQ(aF)if entry==nil then return nil end
local m=gMarioStates[aF]if m==nil or not P(m)then return nil end
return entry.key
end
function G.name_of(bg)
local key=G.current(bg)if key==nil then return nil end
return G.BY_KEY[key].name
end
function G.frames_held(bh)
local bF=aX[bh]if bF==nil then return 0 end
return bF.frames
end
local function aw(bi)aX[bi]=nil
end
G.WIN_DANCE="victory"
local J=false
function G.owe_win_dance()J=true
return true
end
function G.crowned(bj)
local modes=OF.gamemodes
if modes==nil or not OF.util.asks(modes,"is_over")then return false end
if not modes.is_over()then return false end
return OF.util.asks(modes,"won")and modes.won(bj)==true
end
function G.dancing_the_win(aG)if not G.crowned(aG)then return false end
local row=gPlayerSyncTable[aG]
local entry=G.BY_KEY[G.WIN_DANCE]return row~=nil and entry~=nil and row.ofEmote==entry.id
end
local aa=false
G.WIN_IDLE_AGAIN=20
local ae=0
function G.wears_win_pose()if J or(aa and G.crowned(0))then return true end
local modes=OF.gamemodes
if not G.crowned(0)or not OF.util.asks(modes,"current")then return false end
local mode=modes.current()return mode~=nil and OF.util.asks(modes,"contract_value")and modes.contract_value(mode,"victory")=="sit"end
function G.pay_win_dance(m)if aa and not G.crowned(0)then
aa=false
ae=0
local entry=G.BY_KEY[G.WIN_DANCE]
local row=gPlayerSyncTable[0]if entry~=nil and row~=nil and row.ofEmote==entry.id then G.stop()end
end
local again=false
if aa and not J and m~=nil then
local row=gPlayerSyncTable[0]if row~=nil and(row.ofEmote or 0)==0 and(m.action==ACT_IDLE or R(m))then
ae=ae+1
if ae>=G.WIN_IDLE_AGAIN then
J,again=true,true
end
else
ae=0
end
end
if not J then return false end
if not G.crowned(0)then
J=false
return false
end
if not aj or m==nil or not P(m)then return false end
ae=0
if not again then G.face_camera(m)end
local entry=G.BY_KEY[G.WIN_DANCE]if entry==nil then
J=false
return false
end
J=false
if gPlayerSyncTable[0]~=nil and(gPlayerSyncTable[0].ofEmote or 0)~=0 then
OF.util.publish_row(0,"ofEmote",0)end
aw(0)
OF.util.publish_row(0,"ofEmote",entry.id)aa=true
return true
end
function G.stop()
local row=gPlayerSyncTable[0]if row==nil or(row.ofEmote or 0)==0 then return false end
aw(0)
OF.util.publish_row(0,"ofEmote",0)return true
end
function G.play(key)
local entry=G.BY_KEY[key]if entry==nil then return false,"There is no emote by that name."end
local may,why,bM=G.may()if not may then return false,why,bM end
local m=gMarioStates[0]if m==nil then return false,"Not in a level."end
if not P(m)then
return false,"Stand still on the ground first."end
local now=G.clock()if now-aP<G.GAP then return false,"One at a time."end
aP=now
if gPlayerSyncTable[0]~=nil and(gPlayerSyncTable[0].ofEmote or 0)~=0 then
OF.util.publish_row(0,"ofEmote",0)end
aw(0)G.face_camera(m)
OF.util.publish_row(0,"ofEmote",entry.id)return true
end
function G.gesture_frames(loop,flags,ab)
local aL=math.floor(tonumber(loop)or 0)flags=math.floor(tonumber(flags)or 0)ab=math.floor(tonumber(ab)or 0)if(flags&1)~=0 and ab>=0 and aL>ab then
local bT=aL-ab
if bT>G.HOLD_MAX then return G.HOLD_MAX end
return bT
end
loop=aL-1
if loop<1 then return G.GESTURE end
local frames=loop
while frames<G.GESTURE_MIN do frames=frames+loop end
if frames>G.HOLD_MAX then return G.HOLD_MAX end
return frames
end
function G.pose_frames(loop,flags,ad,al)al=tonumber(al)if al==nil or al<0 then return G.HOLD_MAX end
local a3=math.floor(tonumber(loop)or 0)flags=math.floor(tonumber(flags)or 0)ad=math.floor(tonumber(ad)or 0)if(flags&1)==0 or ad<0 or a3<=ad then
return G.HOLD_MAX
end
local total=(a3-ad)+math.floor(al)if total>G.HOLD_MAX then return G.HOLD_MAX end
return total
end
local function bs(m)if m==nil then return nil end
local bU=m.marioObj
if bU==nil or bU.header==nil then return nil end
local bV=bU.header.gfx
if bV==nil or bV.animInfo==nil then return nil end
local bk=bV.animInfo.curAnim
if bk==nil then return nil end
local loop=bk.loopEnd
if type(loop)~="number"then return nil end
local flags=bk.flags
local start=bk.startFrame
return loop,type(flags)=="number"and flags or nil,type(start)=="number"and start or nil
end
local aY=20
G.CAMERA_BUTTONS=(U_CBUTTONS or 0x0008)|(D_CBUTTONS or 0x0004)|(L_CBUTTONS or 0x0002)|(R_CBUTTONS or 0x0001)
local function aH(m,index,entry,frames,ah)if not G.allowed_for(index)then return"room"end
local loop=ah~=nil and ah.loop or nil
local flags=ah~=nil and ah.flags or nil
local start=ah~=nil and ah.start or nil
local bG
if entry.hold then
bG=G.pose_frames(loop,flags,start,entry.holdFor)else
bG=G.gesture_frames(loop,flags,start)end
if frames>bG then
if not(entry.hold and bG>=G.HOLD_MAX)then return"done"end
end
if index~=0 then return nil end
local c=m.controller
if c~=nil then
local bN=c.buttonPressed or 0
local cb=c.stickMag or 0
if ah~=nil and not ah.armed then
if cb<=aY then ah.armed=true end
elseif cb>aY then
return"moved"end
if(bN&~G.CAMERA_BUTTONS)~=0 then return"moved"end
end
return nil
end
G.should_end=aH
function G.sound_beat(m,beat)if m==nil or type(beat)~="table"then return false end
if beat.voice~=nil then
if aS==nil then return false end
aS(m,beat.voice)return true
end
local sound=beat.sfx~=nil and _G[beat.sfx]or nil
local play=OF.shadowed.play_sound or _G.play_sound
if type(sound)~="number"or type(play)~="function"then return false end
local bH=m.marioObj
local at=bH~=nil and bH.header~=nil and bH.header.gfx~=nil
and bH.header.gfx.cameraToObject or nil
if at==nil then return false end
play(sound,at)return true
end
local aZ=at_load("smlua_anim_util_set_animation")
local a4=at_load("set_anim_to_frame")
function G.swing_frame(entry,bI)
local sw=entry~=nil and entry.swing or nil
if sw==nil then return nil end
local a,b=sw[1],sw[2]if bI<=b or b<=a then return nil end
local bW=b-a
local phase=((bI-b)/(bW*1.25))%2
return math.floor(b-bW*(0.5-0.5*math.cos(math.pi*phase))+0.5)end
local a_=-1
function G.clip_for(m,entry)if entry==nil or entry.clip==nil or aZ==nil then return nil end
local A=OF.anim
if A==nil or type(A.CLIPS)~="table"or A.CLIPS[entry.clip]==nil then return nil end
if type(A.available)~="function"or not A.available()then return nil end
local name=entry.clip
if type(A.cut_for)=="function"then name=A.cut_for(m,name)end
return name
end
function G.wear_clip(m,entry,frames)
local name=G.clip_for(m,entry)if name==nil then return false end
local bt=m.marioObj
if bt==nil or bt.header==nil or bt.header.gfx==nil then return false end
aZ(bt,name)
local a0=bt.header.gfx.animInfo
if a0~=nil and frames==1 then
a0.animID=a_
a0.animAccel=0
a0.animFrameAccelAssist=0
a0.animFrame=-1
end
if type(OF.anim.dress)=="function"then
OF.anim.dress(m,OF.anim.CLIPS[name],G.swing_frame(entry,frames-1)or(frames-1))end
return true
end
local function ax(m)if m==nil then return am end
local index=m.playerIndex or 0
local entry=aQ(index)if entry==nil then
aw(index)return am
end
local N=aX[index]if N==nil or N.id~=entry.id then
N={id=entry.id,frames=0,done=false,armed=false,voiced=false}aX[index]=N
end
if N.done then return am end
local frames=N.frames+1
N.frames=frames
local over=aH(m,index,entry,frames,N)if over~=nil then
N.done=true
N.frames=0
if index==0 then G.stop()end
return am
end
if entry.beats~=nil then
if G.hears(index)and not G.dancing_the_win(index)then
for _,beat in ipairs(entry.beats)do
if beat.at==frames-1 then G.sound_beat(m,beat)end
end
end
elseif not N.voiced then
N.voiced=true
if aS~=nil and entry.voice~=nil and G.hears(index)and not G.dancing_the_win(index)then
aS(m,entry.voice)end
end
if index==0 and entry.dust~=nil
and(entry.dustAt==nil or entry.dustAt==frames-1)then
m.particleFlags=OF.util.add_flag(m.particleFlags,entry.dust)end
if not G.wear_clip(m,entry,frames)then
av(m,entry.anim)end
local bJ=G.swing_frame(entry,frames-1)if bJ~=nil and a4~=nil then a4(m,bJ)end
m.actionState=0
m.actionTimer=0
if N.loop==nil then
N.loop,N.flags,N.start=bs(m)end
aq(m,0)return
end
G.act_emote=ax
if av~=nil and aq~=nil and aC~=nil then
aj=true
for _,bX in ipairs(G.PLAYS_OVER)do
if not pcall(aC,bX,{every_frame=ax})then
aj=false
end
end
end
G.open=false
G.choice=1
G.last=1
G.OPEN_FRAMES=6
G.phase=0
function G.appearance(phase)phase=math.floor(tonumber(phase)or 0)if phase<=0 then return 0 end
if phase>=G.OPEN_FRAMES then return 1 end
return phase/G.OPEN_FRAMES
end
function G.showing()return G.phase>0
end
local function bl()if G.open then
if G.phase<G.OPEN_FRAMES then
G.phase=G.phase+1
end
elseif G.phase>0 then
G.phase=G.phase-1
end
end
local aI=30
function G.sector(bY,bZ)
local x,y=bY or 0,bZ or 0
if(x*x+y*y)<(aI*aI)then return nil end
local b6=math.atan(x,y)
local bK=2*math.pi/#G.WHEEL
local index=math.floor((b6+bK/2)/bK)index=index%#G.WHEEL
return index+1
end
function G.close_wheel()G.open=false
G.phase=0
G.mouseAim,G.mouseFrom=nil,nil
end
G.MOUSE_DEAD=90
function G.mouse_aim(mx,my)
local H=OF.edgehud
local lw=H~=nil and H.last~=nil and H.last.wheel or nil
if lw==nil or lw.cx==nil or mx==nil or my==nil then return nil end
if G.mouseFrom==nil then G.mouseFrom={x=mx,y=my}return G.mouseAim end
if G.mouseAim==nil and mx==G.mouseFrom.x and my==G.mouseFrom.y then return nil end
local W,u=H.WHEEL,lw.u or 1
local dx,dy=(mx-lw.cx)*W.ry/W.rx,lw.cy-my
if dx*dx+dy*dy<(G.MOUSE_DEAD*u)^2 then return G.mouseAim end
local k=64/math.sqrt(dx*dx+dy*dy)G.mouseAim=G.sector(dx*k,dy*k)return G.mouseAim
end
local function bu(m)
local aM=G.round_wheel(0)
local cd=OF.input.blocked()or OF.util.menu_has_screen()or(OF.util.asks(OF.forge,"open")and OF.forge.open==true)or(not aM and OF.util.asks(OF.input,"dpad_held")and OF.input.dpad_held())if cd then
G.close_wheel()return
end
local b7,b_,bO=G.may()if not b7 then
local b=(not G.round_wheel(0))and OF.input.wheel_button()or nil
if b~=nil and OF.util.has_flag(m.controller.buttonPressed or 0,b)then
OF.util.report(false,b_,bO)end
G.close_wheel()return
end
local button=aM and(L_TRIG or 0x0020)or OF.input.wheel_button()if button==nil then
G.close_wheel()return
end
local b0=m.controller.buttonDown or 0
local a1=OF.util.has_flag(b0,button)
local a5=false
if aM then
local up=U_JPAD or 0x0800
if not G.open then a1=a1 and OF.util.has_flag(b0,up)end
if a1 then OF.input.take(m,up)end
else
a5=OF.util.asks(OF.quickslots,"claims")and OF.quickslots.claims(button)end
if a1 and not G.open and not a5 then
G.open=true
G.choice=nil
G.mouseAim,G.mouseFrom=nil,nil
end
if not G.open then return end
local zb=Z_TRIG or 0x2000
if button~=zb then
local b1=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
if OF.util.has_flag(m.controller.buttonPressed or 0,zb)or b1~=0 then
G.page=G.page==1 and 2 or 1
G.choice=nil
G.forget_lit()if OF.sounds~=nil then OF.sounds.ui("wheel_tick",OF.sounds.MOVE)end
end
OF.input.take(m,zb)end
if a1 then
local aT=G.sector(m.controller.stickX,m.controller.stickY)or G.sector(m.controller.extStickX,m.controller.extStickY)or G.mouseAim
if aT~=nil and aT~=G.choice and OF.sounds~=nil then
OF.sounds.ui("wheel_tick",OF.sounds.MOVE)end
if aT~=nil then G.choice=aT end
local b2=not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)and not OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING)
OF.input.claim(m,{button},b2 and"dead"or true)if OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
if OF.util.asks(OF.input,"hold_mouse_frame")then OF.input.hold_mouse_frame("emote")end
return
end
G.open=false
local entry=(G.choice~=nil and G.wheel()[G.choice])or G.BY_ID[G.last]or G.WHEEL[1]G.last=entry.id
local ok,why=G.play(entry.key)if not ok and why~=nil and OF.util.asks(OF.notify,"show")then
OF.notify.show(why,"bad",3)G.close_wheel()end
end
local function b8(m)if m==nil or m.controller==nil then return end
if not aj then return end
bd=bd+1
bu(m)bl()end
local function a2(m)
local row=gPlayerSyncTable[0]if row==nil or(row.ofEmote or 0)==0 then return end
if P(m)and G.allowed_for(0)then return end
aw(0)G.stop()end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or(m.playerIndex or 0)~=0 then return end
b8(m)end,{seat=OF.LOCAL_MARIO,pad=true})hook_event(HOOK_MARIO_UPDATE,function(m)if m==nil or(m.playerIndex or 0)~=0 then return end
G.pay_win_dance(m)a2(m)end,OF.LOCAL_MARIO)hook_event(HOOK_MARIO_UPDATE,function(m)if m==nil then return end
local row=gPlayerSyncTable[m.playerIndex or 0]if row==nil or(row.ofEmote or 0)==0 or not aj then return end
if R(m)then ax(m)end
end)hook_event(HOOK_ON_LEVEL_INIT,function()aX={}G.close_wheel()G.stop()end)
local bP=0.30
local b3=720
local b9=0.52
local bQ=0.70
local cc=0.80
local ca=0.44
local ch=9
local cg=6
local aJ=4
local aK={}
local bw={}
local function bD()for ao=1,#G.WHEEL do
local at=aK[ao]or 0
bw[ao]=at
if G.choice==ao then
if at<aJ then at=at+1 end
elseif at>0 then
at=at-1
end
aK[ao]=at
end
end
function G.forget_lit()aK={}bw={}end
local function bn(text,scale,face)
local a6=OF.hud
local w,h=OF.util.text_size(text,scale)
local dx,dy=w/2,h/2
if a6~=nil and type(a6.ink_at)=="function"then
local l,r=a6.ink_at(text,face,scale)if l~=nil and r~=nil then dx=(l+r)/2 end
end
if a6~=nil and type(a6.cap)=="function"and face==_G["FONT_MENU"]then
local top,base=a6.cap({face="title",scale=scale},1,text)if top~=nil and base~=nil then dy=(top+base)/2 end
end
return dx,dy,w,h
end
G.ink_middle=bn
function G.render_cut()
local H=OF.edgehud
local n=#G.WHEEL
local WS=H.wheel_reset(n)for ap,entry in ipairs(G.wheel())do
local name=OF.lang.t(entry.name)WS.names[ap]=name
WS.glyphs[ap]=string.upper(string.sub(name,1,1))WS.lit[ap]=(aK[ap]or 0)/aJ
end
local aU=G.choice~=nil and G.wheel()[G.choice]or nil
local bo=G.BY_ID[G.last]or G.WHEEL[1]WS.title=(OF.lang.t(aU~=nil and aU.name or bo.name))WS.sub=aU~=nil and OF.lang.t(aU.says)or OF.lang.t("Let go to play this again")
local z=OF.util.asks(OF.input,"button_word")and OF.input.button_word("Z")or"Z"WS.kicker=OF.lang.fill(G.page==2 and"Emote - page 2 - @ for page 1"or"Emote - page 1 - @ for page 2",z)
local ce=G.appearance(G.phase)WS.sel,WS.fade,WS.open,WS.wash=G.choice,ce,1,G.open==true
local drawn=H.wheel(WS)if G.open then
G.mouse_aim(tonumber(OF.util.optional("djui_hud_get_mouse_x",nil)),tonumber(OF.util.optional("djui_hud_get_mouse_y",nil)))end
return drawn
end
local function b4()if OF.util.asks(OF.spray,"draw_wheel")then OF.spray.draw_wheel()end
if not aj then return end
if not G.showing()then return end
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local face=OF.util.hud_face("A")djui_hud_set_font(face or FONT_NORMAL)bD()return G.render_cut()end
hook_event(HOOK_ON_HUD_RENDER,b4,{group="any"})
