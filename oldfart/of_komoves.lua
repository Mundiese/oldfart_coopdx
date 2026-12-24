OF=OF or{}
OF.komoves=OF.komoves or{}
local G=OF.komoves
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
local U=ACT_FLAG_STATIONARY or(1<<9)
local T=ACT_FLAG_AIR or(1<<11)G.STICK=40
G.TURN_STICK=40
G.RUN_START=20
G.RUN_EXTRA=1.0
G.RUN_CAP=32
G.DASH_START=28
G.DASH_FLICK=2
G.DASH_FROM={}for _,al in ipairs({ACT_IDLE,ACT_BRAKING_STOP,ACT_DECELERATING,ACT_STOP_CROUCHING,ACT_START_CROUCHING})do
if al~=nil then G.DASH_FROM[al]=true end
end
function G.run_speed_before(target)return(target-1.1)*43/42
end
local part={}
OF.gm_ko_parts=OF.gm_ko_parts or{}table.insert(OF.gm_ko_parts,part)
local function api()return OF.gm_ko_api
end
local function fighting()
local a=api()return a~=nil and a.fighting()end
local function has(value,ap)return OF.util.has_flag(value or 0,ap)end
local function R(m)
local aj=OF.gm_ko_stick_yaw~=nil and OF.gm_ko_stick_yaw(m,64,0)or 0x4000
local diff=((m.faceAngle.y or 0)-aj+0x8000)%0x10000-0x8000
return math.abs(diff)<0x4000
end
G.faces_right=R
local P={}for _,am in ipairs({ACT_IDLE,ACT_WALKING,ACT_BRAKING,ACT_BRAKING_STOP,ACT_TURNING_AROUND,ACT_FINISH_TURNING_AROUND,ACT_DECELERATING,ACT_START_CROUCHING,ACT_STOP_CROUCHING})do
if am~=nil then P[am]=true end
end
G.TURN_FROM=P
function G.snap_turn(m)
local c=m.controller
if c==nil or m.faceAngle==nil then return false end
if not P[m.action or 0]then return false end
if has(c.buttonDown,Z_TRIG or 0x2000)then return false end
local sx=tonumber(c.stickX)or 0
local aA=tonumber(c.stickY)or 0
if math.abs(sx)<G.TURN_STICK or math.abs(aA)>math.abs(sx)then return false end
if(sx>0)==R(m)then
local v=m.forwardVel or 0
local away=OF.util.asks(OF.kokit,"away")and OF.kokit.away.x or 99
if G.DASH_FROM[m.action or 0]and away<=G.DASH_FLICK and v<G.DASH_START then
m.forwardVel=G.DASH_START
set_mario_action(m,ACT_WALKING,0)return true
end
if m.action==ACT_WALKING then
local target=math.min(G.RUN_CAP,tonumber(m.intendedMag)or G.RUN_CAP)
local top=G.run_speed_before(target)if v<top then
m.forwardVel=math.min(top,v+G.RUN_EXTRA)elseif v<=target+0.5 then
m.forwardVel=top
end
end
return false
end
m.faceAngle.y=OF.gm_ko_stick_yaw(m,sx,0)m.forwardVel=math.max(G.RUN_START,math.abs(m.forwardVel or 0)*0.3)set_mario_action(m,ACT_WALKING,0)return true
end
function part.cleanup()return nil
end
G.SOFT_TYPES={[SURFACE_NO_CAM_COLLISION or 0x0076]=true,[SURFACE_NO_CAM_COLLISION_77 or 0x0077]=true}G.PLATE_MOST=40
G.TOP_DROP=85
G.SNAP_UP=78
G.DROP_HOLD=3
G.DROP_SPEED=-8
G.MARIO_TALL=160
local N=0
function G.soft_floor(m)if m==nil or m.pos==nil then return nil end
local floor=m.floor
if floor~=nil and G.SOFT_TYPES[floor.type or-1]then return"soft"end
local top=tonumber(m.floorHeight)if top==nil then return nil end
local under=OF.util.optional("find_ceil_height",nil,m.pos.x,top-G.PLATE_MOST-5,m.pos.z)if type(under)=="number"and under<top and top-under<=G.PLATE_MOST then
return"plate",under
end
return nil
end
function G.one_way(m,top)if m==nil or m.pos==nil then return false end
local floor=m.floor
if floor~=nil and G.SOFT_TYPES[floor.type or-1]then return true end
top=tonumber(top)or tonumber(m.floorHeight)if top==nil then return false end
local at=OF.util.optional("collision_find_floor",nil,m.pos.x,top-77,m.pos.z)if at~=nil and G.SOFT_TYPES[at.type or-1]then return true end
local under=OF.util.optional("find_ceil_height",nil,m.pos.x,top-G.PLATE_MOST-5,m.pos.z)return type(under)=="number"and under<top and top-under<=G.PLATE_MOST
end
function G.plate_above(m)if m==nil or m.pos==nil or m.vel==nil or(m.vel.y or 0)<=0 then return nil end
local ah=m.pos.y+G.MARIO_TALL
local aa=OF.util.optional("find_ceil_height",nil,m.pos.x,m.pos.y+80,m.pos.z)if type(aa)~="number"or aa<ah-4 or aa-ah>m.vel.y+8 then return nil end
local top=OF.util.optional("find_floor_height",nil,m.pos.x,aa+G.PLATE_MOST+5,m.pos.z)if type(top)=="number"and top>aa and top-aa<=G.PLATE_MOST then return top end
return nil
end
function G.rise_through(m)
local top=G.plate_above(m)if top==nil then return false end
m.pos.y=top+1
return true
end
local ab={}for _,ao in ipairs({ACT_START_CROUCHING,ACT_CROUCHING,ACT_STOP_CROUCHING})do
if ao~=nil then ab[ao]=true end
end
function G.raw_stick(c)
local raw=OF.kokit~=nil and OF.kokit.raw or nil
if raw~=nil and raw.y~=nil then return tonumber(raw.x)or 0,tonumber(raw.y)or 0 end
return tonumber(c.stickX)or 0,tonumber(c.stickY)or 0
end
function G.drop_through(m)
local c=m~=nil and m.controller or nil
if c==nil or m.action==nil then return false end
local aB,sy=G.raw_stick(c)if sy<=-G.STICK and-sy>=math.abs(aB)then N=N+1 else N=0 end
if N<G.DROP_HOLD then return false end
if has(m.action,T)then return false end
local group=m.action&(ACT_GROUP_MASK or 0x1C0)if group~=(ACT_GROUP_STATIONARY or 0)and group~=(ACT_GROUP_MOVING or 0x40)then return false end
if has(m.action,ACT_FLAG_CUSTOM_ACTION or(1<<30))then return false end
if has(c.buttonDown,Z_TRIG or 0x2000)and not ab[m.action]then return false end
if has(c.buttonPressed,A_BUTTON)or has(c.buttonPressed,B_BUTTON)then return false end
local kind,under=G.soft_floor(m)if kind==nil then return false end
if kind=="soft"then
local low=tonumber(m.floorHeight)or m.pos.y
for _=1,4 do
local f=OF.util.optional("find_floor_height",nil,m.pos.x,low-79,m.pos.z)if type(f)=="number"and f<low and f>low-G.PLATE_MOST then low=f else break end
end
m.pos.y=math.min(m.pos.y-G.TOP_DROP,low-G.SNAP_UP-2)else
m.pos.y=under-G.MARIO_TALL-1
end
m.vel.y=G.DROP_SPEED
N=0
set_mario_action(m,ACT_FREEFALL,0)return true
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 or not fighting()then return end
if not(OF.util.asks(OF.gm_ko_api,"flat_on")and OF.gm_ko_api.flat_on())then return end
if has(m.action or 0,T)then G.rise_through(m)else G.drop_through(m)end
end,OF.LOCAL_MARIO)G.ACT_REVIVE=at_load("allocate_mario_action",(ACT_GROUP_STATIONARY or 0)|U|(ACT_FLAG_INTANGIBLE or(1<<12)))G.REV_KEY="ofKoRev"G.REV_HEIGHT=650
G.REV_RISE=700
G.REV_DESCENT=30
G.REV_WAIT=150
G.REV_MIN=15
G.REV_STICK=24
G.REV_HOLD_GRACE=9999
G.REV_MODEL_SCALE=0.55
local J={pending=false,warped=false,t=0,x=0,yHold=0,yStart=0,z=0,seq=0}G.rev=J
function G.rev_y(t,ae,ak)
local u=math.max(0,math.min(1,(tonumber(t)or 0)/G.REV_DESCENT))
local aq=1-(1-u)*(1-u)return ae+(ak-ae)*aq
end
G.PLATFORM=true
function part.stock_lost(aw)
local a=api()if a==nil or G.ACT_REVIVE==nil or not G.PLATFORM then return nil end
if a.on_stocks()and a.stocks_left()<=0 then return nil end
J.pending=true
J.warped=false
return nil
end
hook_event(HOOK_ON_WARP,function()if J.pending then J.warped=true end
end)
local function ag()
local a=api()
local me=gNetworkPlayers[0]
local order={}for _,entry in ipairs(OF.gamemodes.with_role(a.ROLE_FIGHT))do
if entry.np~=nil then order[#order+1]=entry.np.globalIndex end
end
table.sort(order)for i,g in ipairs(order)do
if me~=nil and g==me.globalIndex then return i-1,#order end
end
return 0,math.max(1,#order)end
function G.revive_begin(m)
local a=api()if a==nil or m==nil or m.pos==nil or G.ACT_REVIVE==nil then return false end
local av,count=ag()
local x,X=m.pos.x,nil
if OF.gm_ko_spawn_x~=nil then x,X=OF.gm_ko_spawn_x(av,count)end
local box=a.box()X=X or(box~=nil and box.y)or m.pos.y
J.pending=false
J.t=0
J.x,J.z=x or m.pos.x,m.pos.z
J.yHold=X+G.REV_HEIGHT
J.yStart=J.yHold+G.REV_RISE
J.seq=J.seq+1
a.set_grace(G.REV_HOLD_GRACE)
OF.util.publish_row(0,G.REV_KEY,tostring(J.seq))set_mario_action(m,G.ACT_REVIVE,0)m.pos.x,m.pos.y,m.pos.z=J.x,J.yStart,J.z
return true
end
function G.revive_leave(m)
local a=api()
OF.util.publish_row(0,G.REV_KEY,"")if a~=nil then a.set_grace(a.RESPAWN_GRACE or 90)end
if OF.util.asks(OF.looks,"announce_shimmer")then
OF.looks.announce_shimmer(a~=nil and a.RESPAWN_GRACE or 90)end
if m~=nil and m.action==G.ACT_REVIVE then set_mario_action(m,ACT_FREEFALL,0)end
return true
end
function G.act_revive(m)m.forwardVel=0
if m.vel~=nil then m.vel.x,m.vel.y,m.vel.z=0,0,0 end
OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_FIRST_PERSON or 0xC0)if m.playerIndex~=0 then
if OF.util.asks(OF.kit,"draw_at")then OF.kit.draw_at(m,m.faceAngle.y)end
return false
end
local t=J.t
J.t=t+1
m.pos.x,m.pos.z=J.x,J.z
m.pos.y=G.rev_y(t,J.yStart,J.yHold)m.peakHeight=m.pos.y
if OF.util.asks(OF.kit,"draw_at")then OF.kit.draw_at(m,m.faceAngle.y)end
local a=api()if a~=nil then a.set_grace(G.REV_HOLD_GRACE)end
local c=m.controller
local moved=false
if c~=nil and t>=G.REV_MIN then
local ax,ay=tonumber(c.stickX)or 0,tonumber(c.stickY)or 0
moved=(tonumber(c.buttonPressed)or 0)~=0
or ax*ax+ay*ay>G.REV_STICK*G.REV_STICK
end
if moved or t>=G.REV_DESCENT+G.REV_WAIT then
G.revive_leave(m)return true
end
return false
end
if G.ACT_REVIVE~=nil then
at_load("hook_mario_action",G.ACT_REVIVE,{every_frame=G.act_revive})end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m==nil or m.playerIndex~=0 or not J.pending then return end
if not fighting()then J.pending=false return end
if not J.warped then return end
local ai=m.action or 0
if has(ai,T)or has(ai,ACT_FLAG_INTANGIBLE or(1<<12))then return end
if ACT_DISAPPEARED~=nil and ai==ACT_DISAPPEARED then return end
G.revive_begin(m)end,OF.LOCAL_MARIO)
local pictures={}G.pictures=pictures
function G.revive_watch()
local m=gMarioStates[0]
local row=gPlayerSyncTable[0]if m==nil or row==nil or J.pending then return false end
if type(row[G.REV_KEY])~="string"or row[G.REV_KEY]==""then return false end
if G.ACT_REVIVE~=nil and m.action==G.ACT_REVIVE then return false end
G.revive_leave(m)return true
end
function G.platform_frame()
local ad=OF.gamemodes.current()~=nil and OF.gamemodes.current().key=="knockout"and OF.gamemodes.state()==OF.gamemodes.ACTIVE
if ad then G.revive_watch()end
for i=0,(MAX_PLAYERS or 16)-1 do
local row=gPlayerSyncTable[i]
local np=gNetworkPlayers[i]
local m=gMarioStates[i]
local up=ad and row~=nil and np~=nil and np.connected
and type(row[G.REV_KEY])=="string"and row[G.REV_KEY]~=""and m~=nil and m.pos~=nil and(i==0 or OF.groups.beside(i))and G.ACT_REVIVE~=nil and m.action==G.ACT_REVIVE
local o=pictures[i]if up then
if not OF.util.owns(o)then
o,pictures[i]=nil,nil
local bhv=rawget(_G,"id_bhvStaticObject")
local model=rawget(_G,"E_MODEL_CHECKERBOARD_PLATFORM")if bhv~=nil and model~=nil and OF.util.asks(OF.slots,"spawn_non_sync")then
o=OF.slots.spawn_non_sync(bhv,model,m.pos.x,m.pos.y-2,m.pos.z,
function(az)OF.util.optional("obj_scale",nil,az,G.REV_MODEL_SCALE)end)pictures[i]=o
end
end
if o~=nil then o.oPosX,o.oPosY,o.oPosZ=m.pos.x,m.pos.y-2,m.pos.z end
elseif o~=nil then
if OF.util.owns(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
pictures[i]=nil
end
end
end
hook_event(HOOK_UPDATE,function()G.platform_frame()end)
local O=part.cleanup
function part.cleanup()J.pending=false
local m=gMarioStates[0]if m~=nil and G.ACT_REVIVE~=nil and m.action==G.ACT_REVIVE then
set_mario_action(m,ACT_FREEFALL,0)end
local row=gPlayerSyncTable[0]if row~=nil and type(row[G.REV_KEY])=="string"and row[G.REV_KEY]~=""then
OF.util.publish_row(0,G.REV_KEY,"")end
G.platform_frame()if O~=nil then return O()end
return nil
end
function G.ready()return true end
