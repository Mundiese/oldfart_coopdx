OF=OF or{}
OF.groups=OF.groups or{}
OF.practice=OF.practice or{}
local G=OF.practice
local groups=OF.groups
local function asks(t,name)return t~=nil and type(t[name])=="function"end
local function opt(name,fallback,...)
local fn=rawget(_G,name)if type(fn)~="function"then return fallback end
local ok,a,b=pcall(fn,...)if not ok or a==nil then return fallback end
return a,b
end
G.SLOTS=3
G.CONFIRM_FRAMES=90
G.FIELDS=rawget(_G,"OBJECT_NUM_FIELDS")or(0x50+0x40)G.FIELD_FMT="<"..string.rep("I4",G.FIELDS)G.LISTS={2,4,5,6,8,9,10,11}G.GAPS={"enemies' random choices after a load (the random streams)","an object brought back starts its script again","six pointer fields (a star's spawner, some boss puzzles)","animations timed on the game's own clock","the camera mid-turn, or a cutscene (no save then)","a sign's text box: it stays as it is","the music's position","a macro coin after you change area","other mods' own state, and other areas of the level",}
local aJ={"id_bhvStaticObject","id_bhvMario"}
local SKIP={}for _,name in ipairs(aJ)do
local id=rawget(_G,name)if type(id)=="number"then SKIP[id]=true end
end
local aG=rawget(_G,"id_bhv_max_count")or 541
local av={}
local function aH(o,bhv)if bhv<aG then return bhv end
local v=av[bhv]if v==nil then
v=false
for id=0,aG-1 do
if not SKIP[id]and obj_has_behavior_id(o,id)~=0 then v=id break end
end
av[bhv]=v
end
return v or nil
end
G.game_id=aH
local X={}for _,name in ipairs({"ACT_STAR_DANCE_EXIT","ACT_STAR_DANCE_NO_EXIT","ACT_STAR_DANCE_WATER","ACT_FALL_AFTER_STAR_GRAB","ACT_GRABBED","ACT_HOLDING_BOWSER","ACT_RELEASING_BOWSER","ACT_READING_NPC_DIALOG","ACT_READING_SIGN","ACT_READING_AUTOMATIC_DIALOG","ACT_WAITING_FOR_DIALOG","ACT_ENTERING_STAR_DOOR","ACT_PULLING_DOOR","ACT_PUSHING_DOOR","ACT_EMERGE_FROM_PIPE","ACT_DISAPPEARED","ACT_RIDING_SHELL_GROUND","ACT_RIDING_SHELL_JUMP","ACT_RIDING_SHELL_FALL","ACT_IN_CANNON","ACT_SHOT_FROM_CANNON","ACT_SPECIAL_EXIT_AIRBORNE","ACT_SPECIAL_DEATH_EXIT","ACT_DEATH_EXIT","ACT_FALLING_DEATH_EXIT","ACT_STANDING_DEATH","ACT_QUICKSAND_DEATH","ACT_ELECTROCUTION","ACT_SUFFOCATION","ACT_DEATH_ON_STOMACH","ACT_DEATH_ON_BACK","ACT_EATEN_BY_BUBBA","ACT_DROWNING","ACT_WATER_DEATH","ACT_CREDITS_CUTSCENE","ACT_END_PEACH_CUTSCENE","ACT_INTRO_CUTSCENE","ACT_JUMBO_STAR_CUTSCENE"})do
local v=rawget(_G,name)if type(v)=="number"then X[v]=true end
end
local ab={"action","actionArg","actionState","actionTimer","prevAction","flags","health","hurtCounter","healCounter","invincTimer","capTimer","squishTimer","peakHeight","numCoins","forwardVel","slideVelX","slideVelZ","slideYaw","twirlYaw","wallKickTimer","doubleJumpTimer","intendedYaw","intendedMag","quicksandDepth","framesSinceA","framesSinceB"}
local ad={"pos","vel","faceAngle","angleVel"}G.state=G.state or{slots={},sel=1,arm=nil,pending=nil,frame=0,seg=0,segOn=false,ghostOn=false,ghost=nil,lastLoc=nil,inside=false,last=nil,saves=0,loads=0,refused=0,il=nil}
local S=G.state
local function here()return groups.mine~=nil and groups.mine()==groups.PRACTICE
end
G.here=here
local function say(text,kind)if text==nil or text==""then return end
if asks(OF.notify,"show")then OF.notify.show(OF.lang.t(text),kind or"info",3)end
end
local function round(v)v=tonumber(v)or 0
return math.floor(v+0.5)end
local function T()
local np=gNetworkPlayers[0]if np==nil then return nil end
local level=np.currLevelNum
return{level=level,area=np.currAreaIndex,act=np.currActNum,content=groups.content_act(np.currActNum,level),vanilla=groups.vanilla_of(level)}end
local function al()
local bA=gNetworkPlayers[0]if bA==nil then return 0 end
return(bA.currLevelNum or 0)*16+(bA.currAreaIndex or 0)end
local function walk()
local out,counts={},{}for _,list in ipairs(G.LISTS)do
local o=obj_get_first(list)while o~=nil do
if o.activeFlags~=0 then
local bhv=get_id_from_behavior(o.behavior)if type(bhv)=="number"then bhv=aH(o,bhv)end
if bhv~=nil and not SKIP[bhv]then
local br=tonumber(o.oSyncID)or 0
local key
if br>0 then
key=string.format("s%.0f:%.0f",br,bhv)else
local base=string.format("%.0f:%.0f:%.0f:%.0f:%.0f",bhv,math.floor(tonumber(o.oBehParams)or 0),round(o.oHomeX),round(o.oHomeY),round(o.oHomeZ))counts[base]=(counts[base]or 0)+1
key=base.."#"..counts[base]end
out[#out+1]={o=o,bhv=bhv,key=key}end
end
o=obj_get_next(o)end
end
return out
end
G.walk=walk
local function aR(o)
local v={}for i=0,G.FIELDS-1 do v[i+1]=obj_get_field_u32(o,i)end
return string.pack(G.FIELD_FMT,table.unpack(v))end
local function am(e,a1)
local o=e.o
local ai=o.header.gfx
local aK=ai.animInfo
local r={key=e.key,bhv=e.bhv,f=aR(o),af=o.activeFlags,at=o.areaTimer,att=o.areaTimerType,bdt=o.bhvDelayTimer,held=o.heldByPlayerIndex,model=opt("obj_get_model_id_extended",nil,o),g={ai.pos.x,ai.pos.y,ai.pos.z,ai.angle.x,ai.angle.y,ai.angle.z,ai.scale.x,ai.scale.y,ai.scale.z},anim=aK~=nil and aK.animID or nil,aframe=aK~=nil and aK.animFrame or nil}
local ax=o.parentObj
if ax~=nil and ax~=o then r.parent=a1[ax]end
local bb=o.platform
if bb~=nil then r.plat=a1[bb]end
return r
end
G.SYNC_FIELD=0x04
local function ay(o,r,aL,bK)
local bB={string.unpack(G.FIELD_FMT,r.f)}for i=0,G.FIELDS-1 do
if i~=G.SYNC_FIELD then obj_set_field_u32(o,i,bB[i+1])end
end
o.activeFlags=r.af
if(tonumber(r.att)or 0)~=0 and r.nat~=nil then
o.areaTimer=math.max(0,bK-(r.nat-r.at))else
o.areaTimer=r.at
end
o.bhvDelayTimer=r.bdt
o.heldByPlayerIndex=r.held
local ae=o.header.gfx
local g=r.g
ae.pos.x,ae.pos.y,ae.pos.z=g[1],g[2],g[3]ae.angle.x,ae.angle.y,ae.angle.z=g[4],g[5],g[6]ae.scale.x,ae.scale.y,ae.scale.z=g[7],g[8],g[9]if r.anim~=nil and ae.animInfo~=nil then
ae.animInfo.animFrame=r.aframe
end
if r.parent~=nil and aL[r.parent]~=nil then o.parentObj=aL[r.parent]end
if r.plat~=nil then o.platform=aL[r.plat]end
opt("obj_skip_interpolation",nil,o)end
function G.refusal(a8)if not here()then return"Only in the practice world."end
local m=gMarioStates[0]
local bC=gNetworkPlayers[0]if m==nil or bC==nil or not bC.currLevelSyncValid or not bC.currAreaSyncValid then
return"Wait until the level has loaded."end
if asks(groups,"warping")and groups.warping()then return"Wait until the warp has landed."end
if S.pending~=nil then return"A load is still landing."end
if a8 then return nil end
local group=m.action&(ACT_GROUP_MASK or 0x1C0)if group==(ACT_GROUP_CUTSCENE or 0x100)then return"Not while a dialog or a cutscene holds you."end
local bs=m.area~=nil and m.area.camera or nil
if bs~=nil and(tonumber(bs.cutscene)or 0)~=0 then return"Not during a cutscene."end
if X[m.action]then return"Not in this move - try again in a moment."end
if m.riddenObj~=nil then return"Not while riding something."end
return nil
end
function G.capture()
local why=G.refusal(false)if why~=nil then return nil,why end
local m=gMarioStates[0]
local R={place=T(),frame=S.frame,objs={},mario={}}for _,k in ipairs(ab)do R.mario[k]=m[k]end
for _,k in ipairs(ad)do
local v=m[k]R.mario[k]={v.x,v.y,v.z}end
local aU=m.marioObj~=nil and m.marioObj.header.gfx.animInfo or nil
if aU~=nil then R.mario.anim,R.mario.aframe=aU.animID,aU.animFrame end
R.hud={coins=opt("hud_get_value",nil,HUD_DISPLAY_COINS),timer=opt("hud_get_value",nil,HUD_DISPLAY_TIMER)}
local rs=OF.runsave
if asks(rs,"record_copy")then R.record=rs.record_copy()end
local bL=tonumber(opt("get_network_area_timer",0))or 0
local list=walk()
local a2={}for _,e in ipairs(list)do a2[e.o]=e.key end
for _,e in ipairs(list)do
local r=am(e,a2)r.nat=bL
R.objs[#R.objs+1]=r
if m.heldObj~=nil and m.heldObj==e.o then R.heldKey=e.key end
end
R.seg=S.seg
return R
end
local function aS(U)
local m=gMarioStates[0]for _,k in ipairs(ab)do
if U.mario[k]~=nil then m[k]=U.mario[k]end
end
for _,k in ipairs(ad)do
local v,s=m[k],U.mario[k]if s~=nil then v.x,v.y,v.z=s[1],s[2],s[3]end
end
local o=m.marioObj
if o~=nil then
o.oPosX,o.oPosY,o.oPosZ=m.pos.x,m.pos.y,m.pos.z
local aI=o.header.gfx
aI.pos.x,aI.pos.y,aI.pos.z=m.pos.x,m.pos.y,m.pos.z
aI.angle.y=m.faceAngle.y
if U.mario.anim~=nil and aI.animInfo~=nil then aI.animInfo.animFrame=U.mario.aframe end
opt("obj_skip_interpolation",nil,o)end
if U.hud~=nil then
if U.hud.coins~=nil then opt("hud_set_value",nil,HUD_DISPLAY_COINS,U.hud.coins)end
if U.hud.timer~=nil then opt("hud_set_value",nil,HUD_DISPLAY_TIMER,U.hud.timer)end
end
end
local function aa(J,first)
local m=gMarioStates[0]if first then J.spawnedKeys=nil end
local live=walk()
local O,used,mine={},{},{}for _,e in ipairs(live)do O[e.key]=e.o end
for _,s in ipairs(J.spawnedKeys or{})do
if s.o~=nil and s.o.activeFlags~=0 then mine[s.o]=s.key end
end
local want={}for _,r in ipairs(J.objs)do want[r.key]=r end
local N={matched=0,deleted=0,spawned=0,missing=0}
local bM=tonumber(opt("get_network_area_timer",0))or 0
for _,e in ipairs(live)do
if want[e.key]==nil and mine[e.o]==nil then
obj_mark_for_deletion(e.o)O[e.key]=nil
N.deleted=N.deleted+1
end
end
if first then
for _,r in ipairs(J.objs)do
if O[r.key]==nil and r.model~=nil then
local x,y,z=r.g[1],r.g[2],r.g[3]
local spawn=asks(OF.slots,"spawn_non_sync")and OF.slots.spawn_non_sync or spawn_non_sync_object
local o=spawn(r.bhv,r.model,x,y,z,function()end)if o~=nil then
O[r.key]=o
N.spawned=N.spawned+1
J.spawnedKeys=J.spawnedKeys or{}J.spawnedKeys[#J.spawnedKeys+1]={key=r.key,o=o}else
N.missing=N.missing+1
end
elseif O[r.key]==nil then
N.missing=N.missing+1
end
end
else
for o,key in pairs(mine)do O[key]=o end
end
for _,r in ipairs(J.objs)do
local o=O[r.key]if o~=nil and not used[o]then
used[o]=true
ay(o,r,O,bM)N.matched=N.matched+1
end
end
if first then
aS(J)m.heldObj=J.heldKey~=nil and O[J.heldKey]or nil
local bN=OF.runsave
if J.record~=nil and asks(bN,"record_put")then bN.record_put(J.record)end
end
return N
end
G.apply_pass=aa
function G.apply(bd)
local a3=aa(bd,true)S.pending={snap=bd,pass=2,at=S.frame+1}S.last={kind="load",stats=a3,frame=S.frame}return a3
end
local function ak(a,b)if a==nil or b==nil or a.area~=b.area then return false end
if a.vanilla~=nil and b.vanilla~=nil and a.content~=nil and b.content~=nil then
return a.vanilla==b.vanilla and a.content==b.content
end
return a.level==b.level and a.act==b.act
end
function G.slot(n)return S.slots[n]end
function G.save(n,bD)n=math.floor(tonumber(n)or S.sel)if n<1 or n>G.SLOTS then return false,"No such slot."end
if S.slots[n]~=nil and not bD then
if S.arm==nil or S.arm.slot~=n or S.frame-S.arm.frame>G.CONFIRM_FRAMES then
S.arm={slot=n,frame=S.frame}return false,OF.lang.fill("Slot @ holds a state - press again to save over it.",tostring(n))end
end
S.arm=nil
local aV,why=G.capture()if aV==nil then
S.refused=S.refused+1
return false,why
end
S.slots[n]=aV
S.saves=S.saves+1
S.last={kind="save",slot=n,objects=#aV.objs,frame=S.frame}say(OF.lang.fill("Saved to slot @",tostring(n)),"info")return true
end
function G.load(n)n=math.floor(tonumber(n)or S.sel)
local az=S.slots[n]if az==nil then return false,"That slot is empty."end
local why=G.refusal(true)if why~=nil then return false,why end
S.arm=nil
S.il=nil
S.loads=S.loads+1
local now=T()if ak(now,az.place)then
G.apply(az)G.segment_start()return true
end
local p=az.place
local ok=groups.warp(p.vanilla or p.level,p.area,p.content>0 and p.content or 1,nil,"practice load")if not ok then return false,"That place cannot be reached from here."end
S.pending={snap=az,pass=1,at=S.frame,warp=true}return true
end
function G.select(n)n=math.floor(tonumber(n)or 1)if n<1 then n=G.SLOTS end
if n>G.SLOTS then n=1 end
S.sel=n
return true
end
local function ao(bO)
local a9=OF.speedrun
if not asks(a9,"pb_read")or not asks(a9,"ghost_of")or not asks(a9,"ghost_point")then return nil end
local best=nil
for key,kept in pairs(a9.pb_read())do
if string.sub(key,1,3)=="il:"or string.sub(key,1,2)=="m."then
elseif best==nil or(tonumber(kept.time)or 0)<(tonumber(best.time)or 0)then
local g=a9.ghost_of(key)
local r=g~=nil and g.rec or nil
if r~=nil and(r.n or 0)>0 then
local first=nil
for i=0,r.n-1 do
local _,_,_,_,_,_,_,_,l=a9.ghost_point(r,i)if l==bO then first=i break end
end
if first~=nil then best={key=key,g=g,time=kept.time,first=first}end
end
end
end
return best
end
local function ap(b_,from,bf,bP)
local b0=OF.speedrun
local m=gMarioStates[0]
local r=b_.g.rec
local a4,aw=nil,nil
local lo,hi=math.max(0,from-bf),math.min(r.n-1,from+bf)for i=lo,hi do
local x,y,z,_,_,_,_,_,l=b0.ghost_point(r,i)if l==bP then
local dx,dy,dz=x-m.pos.x,y-m.pos.y,z-m.pos.z
local d=dx*dx+dy*dy+dz*dz
if aw==nil or d<aw then a4,aw=i,d end
end
end
return a4,aw
end
function G.segment_start()S.seg,S.segOn=0,true
S.ghostAt=nil
S.gap=nil
if not S.ghostOn or S.il~=nil then return end
local a5=al()
local gh=S.ghost
if gh==nil or gh.loc~=a5 then
gh=ao(a5)if gh~=nil then gh.loc=a5 end
S.ghost=gh
end
if gh==nil then return end
local i=ap(gh,gh.first,30*60,a5)S.ghostAt=i
end
function G.set_ghost(on)S.ghostOn=on==true
S.ghost=nil
if not S.ghostOn then
if asks(OF.speedrun,"practice_ghost_hide")then OF.speedrun.practice_ghost_hide(true)end
return true,"No ghost"end
G.segment_start()if S.il~=nil then
if S.il.gh==nil then return true,"Ghost on - no best on this star yet"end
return true,"Your best on this star races you"end
if S.ghost==nil then return true,"Ghost on - none of your kept runs passes through this room"end
return true,"Your best run races you from here"end
local function aM()
local aW=OF.speedrun
if S.il~=nil then return G.il_ghost_step()end
if not S.ghostOn or S.ghost==nil or S.ghostAt==nil or not asks(aW,"practice_ghost_place")then
if asks(aW,"practice_ghost_hide")then aW.practice_ghost_hide(not S.ghostOn)end
S.gap=nil
return
end
local bl=S.ghost
local every=aW.GHOST_EVERY or 2
local a6=S.ghostAt*every+S.seg
local x,y,z,yaw,bE,frame,bn,bF=aW.ghost_sample(bl.g,a6,bl.loc)if x==nil then
aW.practice_ghost_hide(false)S.gap=nil
return
end
aW.practice_ghost_place(x,y,z,yaw,bE,frame,bn,bF)if S.seg%6==0 then
local bt=math.floor(a6/every)
local i=ap(bl,bt,150,bl.loc)if i~=nil then S.gap=(bt-i)*every end
end
end
G.IL_PREFIX="il:"G.IL_MOST=30*60*20
G.IL_WARP_FRAMES=30*20
function G.il_key(level,star)
local bQ=OF.speedrun
local lk=asks(bQ,"level_key")and bQ.level_key(level)or tostring(level)return G.IL_PREFIX..tostring(lk).."_"..tostring(math.floor(tonumber(star)or 0))end
function G.il_best(level,star)
local bR=OF.speedrun
if not asks(bR,"pb_kept")then return nil end
local kept=bR.pb_kept(G.il_key(level,star))
local t=kept~=nil and tonumber(kept.time)or nil
if t==nil or t<=0 then return nil end
return t
end
local function ag(bS)
local bT=OF.speedrun
local short=asks(bT,"course_short")and bT.course_short(bS.level)or nil
return(short~=nil and short~=""and short or"?").." "..tostring(bS.star)end
function G.il_start(level,star)if not here()then return false,"Only in the practice world."end
level=math.floor(tonumber(level)or 0)star=math.floor(tonumber(star)or 0)if level<=0 or star<1 or star>7 then return false,"No such star."end
local why=G.refusal(true)if why~=nil then return false,why end
local bu=star<=6 and star or 1
local ok=groups.warp(level,1,bu,nil,"practice star")if not ok then return false,"That star cannot be reached from here."end
local tries=S.il~=nil and S.il.key==G.il_key(level,star)and S.il.tries or 0
S.pending,S.arm,S.gap=nil,nil,nil
S.il={level=level,star=star,act=bu,key=G.il_key(level,star),phase="warp",at=S.frame,t=0,rec=nil,gh=nil,result=nil,tries=tries+1}if asks(OF.speedrun,"practice_ghost_hide")then OF.speedrun.practice_ghost_hide(false)end
return true
end
function G.il_retry()
local bG=S.il
if bG==nil then return false,"Pick a star first."end
return G.il_start(bG.level,bG.star)end
function G.il_stop()S.il,S.gap=nil,nil
if asks(OF.speedrun,"practice_ghost_hide")then OF.speedrun.practice_ghost_hide(true)end
G.segment_start()return true,"Star practice off"end
function G.il_finish(frames)
local ah=S.il
if ah==nil or ah.phase~="run"then return false end
local sr=OF.speedrun
frames=math.floor(tonumber(frames)or ah.t)
local aN=G.il_best(ah.level,ah.star)
local new=frames>0 and(aN==nil or frames<aN)ah.phase,ah.result="done",{time=frames,prev=aN,new=new}if new and ah.rec~=nil and ah.rec.n>0 and asks(sr,"pb_put")then
sr.pb_put(ah.key,ah.rec,frames)if asks(sr,"ghost_set")then sr.ghost_set(ah.key,ah.rec,frames)end
end
ah.rec,S.gap=nil,nil
if asks(sr,"practice_ghost_hide")then sr.practice_ghost_hide(false)end
local fmt=asks(sr,"format_time")and sr.format_time or tostring
if new then
say(OF.lang.fill("@ in @ - your best on this star",ag(ah),fmt(frames)),"info")else
say(OF.lang.fill("@ - +@ on your best. L+B again",
OF.lang.fill("@ in @",ag(ah),fmt(frames)),fmt(frames-aN)),"info")end
return true
end
function G.il_interact(m,o,aA,aO)if m==nil or m.playerIndex~=0 or not here()then return end
local aX=S.il
if aX==nil or aX.phase~="run"then return end
if aA~=INTERACT_STAR_OR_KEY or aO==false then return end
local bU=o~=nil and(((tonumber(o.oBehParams)or 0)>>24)&0xFF)or-1
if bU+1==aX.star then
G.il_finish(aX.t)else
aX.phase,aX.result,aX.rec="done",nil,nil
say("Not the star you picked - L+B to try again.","warn")end
end
function G.il_step()
local il=S.il
if il==nil then return end
if il.phase=="warp"then
if S.frame-il.at>G.IL_WARP_FRAMES then
S.il=nil
say("The star's start did not land - try again.","warn")return
end
local p=T()if S.frame-il.at>=2 and asks(groups,"arrived")and groups.arrived()and p~=nil
and p.vanilla==groups.vanilla_of(il.level)and p.content==il.act then
il.phase,il.t="run",0
il.rec={n=0,chunks={},open={},from=0}
local bV=OF.speedrun
local g=asks(bV,"ghost_of")and bV.ghost_of(il.key)or nil
il.gh=(g~=nil and g.rec~=nil and(g.rec.n or 0)>0)and{g=g}or nil
S.gap=nil
end
return
end
if il.phase~="run"then return end
il.t=il.t+1
local bg=OF.speedrun
local every=bg~=nil and bg.GHOST_EVERY or 2
if il.rec~=nil and il.t%every==0 then
if il.t>G.IL_MOST or not asks(bg,"ghost_pack")then
il.rec=nil
else
bg.ghost_push(il.rec,il.t//every,bg.ghost_pack(gMarioStates[0]))end
end
end
function G.il_ghost_step()
local aY=OF.speedrun
local aZ=S.il
if not S.ghostOn or aZ.gh==nil or aZ.phase~="run"or not asks(aY,"practice_ghost_place")then
if asks(aY,"practice_ghost_hide")then aY.practice_ghost_hide(not S.ghostOn)end
S.gap=nil
return
end
local bw=al()
local x,y,z,yaw,bH,frame,bo,bI=aY.ghost_sample(aZ.gh.g,aZ.t,bw)if x==nil then
aY.practice_ghost_hide(false)S.gap=nil
return
end
aY.practice_ghost_place(x,y,z,yaw,bH,frame,bo,bI)if aZ.t%6==0 then
local every=aY.GHOST_EVERY or 2
local bx=math.floor(aZ.t/every)
local i=ap(aZ.gh,bx,150,bw)if i~=nil then S.gap=(bx-i)*every end
end
end
function G.il_state()return S.il end
hook_event(HOOK_ON_INTERACT,function(m,o,aB,aP)
local ok,bW=pcall(G.il_interact,m,o,aB,aP)if not ok and asks(groups,"fault")then groups.fault("practice star threw",bW)end
end)
local function a_(m)
local c=m.controller
if c==nil then return end
local L=L_TRIG or 0x0020
if(c.buttonDown&L)==0 then return end
local P=c.buttonPressed or 0
local b1,D=U_JPAD or 0x0800,D_JPAD or 0x0400
local LE,RI=L_JPAD or 0x0200,R_JPAD or 0x0100
local B=B_BUTTON or 0x4000
if S.il~=nil and(P&B)~=0 then
local ok,why=G.il_retry()if not ok then say(why,"warn")end
if asks(OF.input,"take")then OF.input.take(m,B)end
return
end
local any=P&(b1|D|LE|RI)if any==0 then return end
if(P&b1)~=0 then
local ok,why=G.save(S.sel)if not ok then say(why,"warn")end
elseif(P&D)~=0 then
local ok,why=G.load(S.sel)if not ok then say(why,"warn")end
elseif(P&LE)~=0 then
G.select(S.sel-1)say(OF.lang.fill("Slot @",tostring(S.sel)),"info")elseif(P&RI)~=0 then
G.select(S.sel+1)say(OF.lang.fill("Slot @",tostring(S.sel)),"info")end
if asks(OF.input,"take")then OF.input.take(m,b1|D|LE|RI)end
end
function G.cleanup()S.pending,S.arm,S.ghost,S.ghostAt,S.gap=nil,nil,nil,nil,nil
S.segOn,S.seg,S.lastLoc=false,0,nil
S.il=nil
if asks(OF.speedrun,"practice_ghost_hide")then OF.speedrun.practice_ghost_hide(true)end
end
local function aQ()S.frame=S.frame+1
local inside=here()if inside~=S.inside then
S.inside=inside
if not inside then G.cleanup()else G.segment_start()end
end
if not inside then return end
local p=S.pending
if p~=nil then
if p.warp then
if S.frame-p.at>30*20 then
S.pending=nil
say("The load did not land - try again.","warn")elseif asks(groups,"arrived")and groups.arrived()and ak(T(),p.snap.place)then
S.pending=nil
G.apply(p.snap)G.segment_start()end
elseif S.frame>=p.at then
S.pending=nil
local bp=aa(p.snap,false)if S.last~=nil then S.last.second=bp end
end
end
local bz=al()if bz~=S.lastLoc then
S.lastLoc=bz
if S.pending==nil then G.segment_start()end
end
if S.segOn then S.seg=S.seg+1 end
G.il_step()aM()end
hook_event(HOOK_UPDATE,function()
local ok,bX=pcall(aQ)if not ok and asks(groups,"fault")then groups.fault("practice frame threw",bX)end
end)hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 or not here()then return end
a_(m)end,OF.LOCAL_MARIO)
function G.gap_text(a7)if a7==nil then return nil end
if a7==0 then return"ghost 0.00"end
return string.format("ghost %s%.2f",a7>0 and"+"or"-",math.abs(a7)/30)end
function G.gap_tone(bh)if bh==nil or bh==0 then return nil end
return bh>0 and"bad"or"good"end
local function aC()if S.il~=nil then return G.il_hud_line()end
local bJ=S.slots[S.sel]
local text=OF.lang.fill("PRACTICE  slot @/@",tostring(S.sel),tostring(G.SLOTS))..(bJ~=nil and"*"or"").."   L+Up save  L+Down load"
local bi=S.seg/30
text=text..string.format("   %d:%05.2f",math.floor(bi/60),bi%60)if S.gap~=nil then text=text.."   "..G.gap_text(S.gap)end
return text
end
G.hud_line=aC
function G.il_hud_line()
local aD=S.il
local bY=OF.speedrun
local fmt=asks(bY,"format_time")and bY.format_time or tostring
local text=OF.lang.fill("PRACTICE  star @",ag(aD))if aD.phase=="warp"then return text.."   "..OF.lang.t("to the start...")end
local bq=aD.phase=="done"and aD.result~=nil and aD.result.time or aD.t
local aE=math.floor((tonumber(bq)or 0)*100/30)text=text..string.format("   %d:%02d.%02d",aE//6000,(aE//100)%60,aE%100)
local best=G.il_best(aD.level,aD.star)if aD.phase=="done"and aD.result~=nil and aD.result.new then
text=text.."   "..OF.lang.t("new best")elseif best~=nil then
text=text.."   "..OF.lang.fill("best @",fmt(best))end
if S.gap~=nil then text=text.."   "..G.gap_text(S.gap)end
return text.."   L+B "..OF.lang.t("again")end
hook_event(HOOK_ON_HUD_RENDER,function()if not here()then return end
if OF.util.menu_has_screen()then return end
if type(djui_hud_set_resolution)~="function"then return end
djui_hud_set_resolution(RESOLUTION_N64)djui_hud_set_font(FONT_NORMAL)
local text=aC()
local scale=0.25
local w=djui_hud_measure_text(text)*scale
local x=(djui_hud_get_screen_width()-w)/2
local y=djui_hud_get_screen_height()-16
djui_hud_set_color(0,0,0,150)djui_hud_render_rect(x-3,y-1,w+6,10)djui_hud_set_color(255,235,140,255)djui_hud_print_text(text,x,y,scale)
local bj=G.gap_tone(S.gap)
local aq=G.gap_text(S.gap)
local at=aq~=nil and string.find(text,aq,1,true)or nil
local c=bj~=nil and OF.hud~=nil and OF.hud.C~=nil and OF.hud.C[bj]or nil
if at~=nil and c~=nil then
local gx=x+djui_hud_measure_text(string.sub(text,1,at-1))*scale
djui_hud_set_color(c[1],c[2],c[3],255)djui_hud_print_text(aq,gx,y,scale)end
end,{group="any"})
function G.door(panel)return panel.with_help(panel.row(OF.lang.t("Practice world - your own copy..."),255,255,255,
function()panel.go("pworld")end),"a world only you are in: save states, your own ghost, no round reaches you")end
function G.build_page(panel)
local rows={}if not here()then
table.insert(rows,panel.label_row(OF.lang.t("A copy of the whole world, castle included, for you alone.")))table.insert(rows,panel.with_help(panel.row(OF.lang.t("Enter the practice world"),255,255,255,
function()
local ok,why=groups.ask_practice()
OF.util.report(ok,why)end),"you go in where you stand; leaving brings you back to this spot"))table.insert(rows,panel.back_row())return rows
end
table.insert(rows,panel.label_row(OF.lang.t("Practice world - only you are here.")))
local aF,aj={},{}for n=1,G.SLOTS do
local s=S.slots[n]
local bk=s==nil and OF.lang.t("empty")or(OF.util.level_name(s.place.vanilla or s.place.level,s.place.area)or OF.lang.t("somewhere"))table.insert(aF,panel.with_help(panel.with_right(panel.row(
OF.lang.fill("Save to slot @",tostring(n)),220,220,200,
function()
local ok,why=G.save(n)
OF.util.report(ok,why)end),bk),s==nil and"keeps where you stand and the whole level around you"or"holds a state: press twice to save over it"))if s~=nil then
table.insert(aj,panel.with_help(panel.with_right(panel.row(
OF.lang.fill("Load slot @",tostring(n)),220,220,200,
function()
local ok,why=G.load(n)
OF.util.report(ok,why)end),bk),"back to that moment: you, the enemies, the bosses, the coins and the clock"))end
end
table.insert(rows,panel.with_help(panel.pop_row(OF.lang.t("Save state..."),aF),"three slots; L+D-pad Up saves into the selected one"))if#aj>0 then
table.insert(rows,panel.with_help(panel.pop_row(OF.lang.t("Load state..."),aj),"L+D-pad Down loads the selected one, L+Left/Right picks it"))end
table.insert(rows,panel.with_help(panel.row(OF.lang.t("Practice one star..."),255,255,255,
function()panel.go("pstar")end),"a course and a star: the clock runs from its start to the grab, your best races you"))if S.il~=nil then
table.insert(rows,panel.with_help(panel.with_right(panel.row(OF.lang.t("Again from its start"),220,220,200,
function()
OF.util.report(G.il_retry())panel.close()end),ag(S.il)),"L+B does the same anywhere in the try"))table.insert(rows,panel.with_help(panel.row(OF.lang.t("Stop practising this star"),220,220,200,
function()OF.util.report(G.il_stop())end),"back to save states and the ghost of your runs"))end
table.insert(rows,panel.with_help(panel.row(panel.tick(S.ghostOn,OF.lang.t("Race my ghost")),220,220,200,
function()OF.util.report(G.set_ghost(not S.ghostOn))end),"your fastest kept run, set off where you stand at every load and room; on a star, your best on it"))
local a0={}for _,g in ipairs(G.GAPS)do a0[#a0+1]=panel.label_row(OF.lang.t(g))end
table.insert(rows,panel.with_help(panel.pop_row(OF.lang.t("What a load cannot put back..."),a0),"the engine keeps these out of a mod's reach"))table.insert(rows,panel.with_help(panel.row(OF.lang.t("Leave the practice world"),255,200,160,
function()groups.leave_me("leave")end),"back to the lobby, where you stood when you came in"))table.insert(rows,panel.back_row())return rows
end
function G.build_star_page(panel)
local rows={}if not here()then
table.insert(rows,panel.label_row(OF.lang.t("Only in the practice world.")))table.insert(rows,panel.back_row())return rows
end
local ba=OF.speedrun
local fmt=asks(ba,"format_time")and ba.format_time or tostring
local aT=panel.ilCourse
local course=nil
for _,c in ipairs(OF.COURSES or{})do if c.num==aT then course=c end end
if course==nil then
panel.ilCourse=nil
table.insert(rows,panel.label_row(OF.lang.t("Which course?")))for _,c in ipairs(OF.COURSES or{})do
local bZ=c.num
table.insert(rows,panel.with_help(panel.row(OF.lang.t(c.name).."...",255,255,255,
function()panel.ilCourse=bZ end),"opens its seven stars, with your best on each"))end
table.insert(rows,panel.back_row())return rows
end
table.insert(rows,panel.label_row(OF.lang.fill("@ - pick a star:",OF.lang.t(course.name))))for star=1,7 do
local name=asks(ba,"star_name")and ba.star_name(course.num,star)or nil
if name==nil or name==""then name=OF.lang.fill("Star @",star)end
if asks(ba,"star_title")then name=ba.star_title(name)or name end
local best=G.il_best(course.level,star)
local level=course.level
table.insert(rows,panel.with_help(panel.with_right(panel.row(star..". "..name,255,255,255,
function()
OF.util.report(G.il_start(level,star))panel.close()end),best~=nil and fmt(best)or""),"from the act's start to this star's grab; L+B starts it again"))end
table.insert(rows,panel.with_help(panel.row(OF.lang.t("< Other course"),180,180,180,
function()panel.ilCourse=nil end),"back to the fifteen courses without leaving the page"))table.insert(rows,panel.back_row())return rows
end
function G.ready()return true
end
