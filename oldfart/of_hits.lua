OF=OF or{}
OF.hits=OF.hits or{}
local hits=OF.hits
hits.COVERED={"powerup weapons (of_powerups: every ball and gadget that strikes a monster of of_foes goes through foes.shot)","lobby guns (of_arms: off a round a bullet that meets no player meets enemies, bosses and parked rides)","Forge tank (of_tank: its shell meets enemies, players and rides; its blast strikes all three)","Forge plane (of_gm_skyaces: the rifle down the aim cursor)","AC-130 (of_gunship: the three guns)","mounted gun (of_forgeplay: the Forge's sentry gun)","Forge catapult (of_catapult: a thrown player, a ball with or without its rider and a thrown thing; a Bob-omb's blast)",}hits.RIDE_ARMOUR={tank=40,car=16,plane=0,skateboard=0,gunship=64,ball=0}hits.RIDE_REACH={tank=220,car=170,plane=170,gunship=900,skateboard=90}hits.PACKET_PLAYER="ofhitp"hits.PACKET_ENEMY="ofhite"hits.GAP=6
hits.REACH=40000
local function now()return get_global_timer~=nil and get_global_timer()or 0
end
local function asks(t,name)return t~=nil and type(t[name])=="function"end
function hits.fighting()
local A=OF.arms
if asks(A,"lobby_harm_ok")then return A.lobby_harm_ok()==true end
local aA=OF.powerups
return asks(aA,"room_is_fighting")and aA.room_is_fighting()==true
end
function hits.in_round(i)return not OF.groups.affects(i or 0)end
function hits.is_foe(o)
local F=OF.foes
if o==nil or F==nil or type(F.BHV)~="table"or obj_has_behavior_id==nil then return false end
for _,id in pairs(F.BHV)do
if type(id)=="number"and obj_has_behavior_id(o,id)~=0 then return true end
end
return false
end
function hits.ride_kind_of(i)
local m=gMarioStates[i]if m==nil then return nil end
local a=m.action
local tk,ss,sky,gs=OF.tank,OF.turbosoccer,OF.sky,OF.gunship
if tk~=nil and tk.ACT~=nil and a==tk.ACT then return"tank"end
if ss~=nil and ss.ACT_DRIVE~=nil and a==ss.ACT_DRIVE then return"car"end
if sky~=nil and sky.ACT_SKY_FREE~=nil and a==sky.ACT_SKY_FREE then return"plane"end
if gs~=nil and gs.ACT~=nil and a==gs.ACT then return"gunship"end
return nil
end
function hits.each_target(ad)
local aB=OF.powerups
if asks(aB,"each_enemy")then aB.each_enemy(ad)end
if type(id_bhvBowser)=="number"then
local o=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvBowser)
local guard=0
while o~=nil and guard<4 do
guard=guard+1
if(o.activeFlags or 0)~=0 then ad(o)end
o=OF.util.optional("obj_get_next_with_same_behavior_id",nil,o)end
end
end
function hits.enemy(o,x,y,z,power)if o==nil or(o.activeFlags or 0)==0 then return false end
power=math.max(1,math.min(4,math.floor(tonumber(power)or 1)))x,y,z=x or o.oPosX or 0,y or((o.oPosY or 0)+80),z or o.oPosZ or 0
if hits.is_foe(o)and asks(OF.foes,"shot")then
return OF.foes.shot(o,x,y,z,power)==true
end
local PU=OF.powerups
if not asks(PU,"homing_strike")then return false end
if asks(PU,"may_hit_enemy")and PU.may_hit_enemy(o)then
hits.struck=(hits.struck or 0)+1
if asks(PU,"shot_strike")then return PU.shot_strike(o)==true end
return PU.homing_strike(o)==true
end
local av=tonumber(o.oSyncID)or 0
if av==0 then return false end
OF.util.send_all({ofp=hits.PACKET_ENEMY,s=av,x=math.floor(x),y=math.floor(y),z=math.floor(z),p=power})return true
end
function hits.hear_enemy(data)if type(data)~="table"then return false end
local ae=OF.powerups
if not asks(ae,"each_enemy")or not asks(ae,"may_hit_enemy")then return false end
local found=nil
hits.each_target(function(o)if found==nil and(tonumber(o.oSyncID)or 0)==data.s then found=o end
end)if found==nil or not ae.may_hit_enemy(found)then return false end
local dx,dz=(found.oPosX or 0)-data.x,(found.oPosZ or 0)-data.z
if dx*dx+dz*dz>1200*1200 then return false end
hits.struck=(hits.struck or 0)+1
if asks(ae,"shot_strike")then return ae.shot_strike(found)==true end
return ae.homing_strike(found)==true
end
OF.packet_kind(hits.PACKET_ENEMY,{fields={s="int",x="int",y="int",z="int",p="int"}},hits.hear_enemy)hits.SHOOTER={tank=1,plane=2,gunship=3,gun=4,lobby=5,catapult=6}
function hits.player(T,ai,x,y,z,w,aj)if T==nil or T==0 or not hits.fighting()or hits.in_round(T)then return false end
local np=gNetworkPlayers[T]
local me=gNetworkPlayers[0]if np==nil or me==nil or not np.connected then return false end
hits.sent=(hits.sent or 0)+1
return OF.util.send_to_player(T,OF.packet_stamp({ofp=hits.PACKET_PLAYER,k=me.globalIndex,v=np.globalIndex,u=math.max(1,math.min(64,math.floor(ai or 4))),w=w or 0,x=math.floor(x or 0),y=math.floor(y or 0),z=math.floor(z or 0),t=aj and 1 or 0}))end
function hits.parked(a)if a==nil or not hits.fighting()then return false end
local S=OF.spawner
if not asks(S,"wreck_mark")then return false end
if asks(S,"is_wrecked")and S.is_wrecked(a.id)then return false end
if S.wreck_mark(a.id,a.x,a.y+60,a.z)then
OF.util.send_all({ofp=S.PACKET_WRECK,i=a.id,x=math.floor(a.x+0.5),y=math.floor(a.y+60.5),z=math.floor(a.z+0.5)})return true
end
return false
end
local function N()
local S=OF.spawner
if not asks(S,"parked_rides")then return{}end
local out={}for _,a in ipairs(S.parked_rides())do
if not(asks(S,"is_wrecked")and S.is_wrecked(a.id))then out[#out+1]=a end
end
local aC=OF.gunship
if asks(aC,"parked")then
for _,a in ipairs(aC.parked())do out[#out+1]=a end
end
return out
end
function hits.parked_near(x,y,z,r)if not hits.fighting()then return nil end
for _,a in ipairs(N())do
local dx,dy,dz=a.x-x,a.y+60-y,a.z-z
local rr=r+(hits.RIDE_REACH[a.kind or""]or 170)*0.6
if dx*dx+dz*dz<=rr*rr and math.abs(dy)<=math.max(rr*0.6,120)then return a end
end
return nil
end
function hits.near(x,y,z,r)
local ax=OF.powerups
local found=false
if asks(ax,"each_enemy")and asks(ax,"touches")then
hits.each_target(function(o)if not found and ax.touches(o,x,y,z,r)then found=true end
end)end
if found or not hits.fighting()then return found end
for i=1,(MAX_PLAYERS or 16)-1 do
local v,aD=gMarioStates[i],gNetworkPlayers[i]if v~=nil and v.pos~=nil and aD~=nil and aD.connected and not hits.in_round(i)and asks(OF.spawner,"same_room_as_me")and OF.spawner.same_room_as_me(i)then
local ag=hits.ride_kind_of(i)
local rr=r+(ag~=nil and(hits.RIDE_REACH[ag]or 150)or 50)
local dx,dy,dz=v.pos.x-x,v.pos.y+60-y,v.pos.z-z
if dx*dx+dy*dy+dz*dz<=rr*rr then return true end
end
end
return hits.parked_near(x,y,z,r)~=nil
end
function hits.meets_my_ride(x,y,z)
local ah=hits.ride_kind_of(0)
local m=gMarioStates[0]if ah==nil or m==nil or not hits.fighting()or hits.in_round(0)then return false end
local r=hits.RIDE_REACH[ah]or 150
local dx,dy,dz=m.pos.x-x,m.pos.y+40-y,m.pos.z-z
return dx*dx+dz*dz<=r*r and math.abs(dy)<=math.max(r*0.6,120)end
local function U(aH,aI,aJ,dx,dy,dz,x,y,z)return(x-aH)*dx+(y-aI)*dy+(z-aJ)*dz
end
function hits.ray(ex,ey,ez,dx,dy,dz,ak,O)O=O or{}
local pad=O.pad or 30
local best,G=nil,ak
local ay=OF.powerups
if asks(ay,"each_enemy")and asks(ay,"touches")then
hits.each_target(function(o)
local t=U(ex,ey,ez,dx,dy,dz,o.oPosX or 0,(o.oPosY or 0)+40,o.oPosZ or 0)if t>0 and t<G and ay.touches(o,ex+dx*t,ey+dy*t,ez+dz*t,pad)then
best,G={kind="enemy",o=o},t
end
end)end
if hits.fighting()then
for i=1,O.noPlayers and 0 or(MAX_PLAYERS or 16)-1 do
local v,aE=gMarioStates[i],gNetworkPlayers[i]if v~=nil and v.pos~=nil and aE~=nil and aE.connected and i~=O.skip
and not(O.skipSeats~=nil and O.skipSeats[i])and not hits.in_round(i)and asks(OF.spawner,"same_room_as_me")and OF.spawner.same_room_as_me(i)then
local X=hits.ride_kind_of(i)
local r=X~=nil and(hits.RIDE_REACH[X]or 150)or(O.body or 45)
local aw=X~=nil and 40 or 80
local t=U(ex,ey,ez,dx,dy,dz,v.pos.x,v.pos.y+aw,v.pos.z)if t>0 and t<G then
local px,py,pz=ex+dx*t-v.pos.x,ey+dy*t-(v.pos.y+aw),ez+dz*t-v.pos.z
if px*px+pz*pz<=r*r and math.abs(py)<=math.max(r,100)then
best,G={kind="player",seat=i,ride=X},t
end
end
end
end
for _,a in ipairs(N())do
local r=hits.RIDE_REACH[a.kind or""]or 170
local t=U(ex,ey,ez,dx,dy,dz,a.x,a.y+60,a.z)if t>0 and t<G then
local aF,py,aG=ex+dx*t-a.x,ey+dy*t-(a.y+60),ez+dz*t-a.z
if aF*aF+aG*aG<=r*r and math.abs(py)<=math.max(r*0.6,100)then
best,G={kind="parked",a=a},t
end
end
end
end
if best==nil then return nil end
best.t=G
best.x,best.y,best.z=ex+dx*G,ey+dy*G,ez+dz*G
return best
end
function hits.land(target,power,al,x,y,z,w,am)if target==nil then return false end
if target.kind=="enemy"then return hits.enemy(target.o,target.x,target.y,target.z,power)end
if target.kind=="player"then return hits.player(target.seat,al,x,y,z,w,am)end
if target.kind=="parked"then return hits.parked(target.a)end
return false
end
function hits.blast(x,y,z,r,power)
local az=OF.powerups
local list={}if asks(az,"each_enemy")and asks(az,"touches")then
hits.each_target(function(o)if az.touches(o,x,y,z,r)then list[#list+1]=o end
end)end
local n=0
for _,o in ipairs(list)do
if hits.enemy(o,x,y,z,power)then n=n+1 end
end
local aa=0
if hits.fighting()then
for _,a in ipairs(N())do
local dx,dy,dz=a.x-x,a.y+60-y,a.z-z
local rr=r+(hits.RIDE_REACH[a.kind or""]or 170)*0.5
if dx*dx+dy*dy+dz*dz<=rr*rr and hits.parked(a)then aa=aa+1 end
end
end
return n,aa
end
hits.armour={left=nil,key=nil}
function hits.my_ride(m)m=m or gMarioStates[0]
local S=OF.spawner
if m==nil or not asks(S,"ride_of")then return nil end
local r=S.ride_of(m)if r==nil then return nil end
local anchor=nil
if r.key=="tank"and asks(OF.tank,"mine")then
local t=OF.tank.mine()anchor=t~=nil and t.anchor~=nil and t.anchor%65536 or nil
elseif r.key=="car"and asks(OF.turbosoccer,"free_state")then
local f=OF.turbosoccer.free_state()anchor=f~=nil and f.anchor or nil
elseif r.key=="plane"and asks(OF.sky,"free_state")then
local f=OF.sky.free_state()anchor=f~=nil and f.anchor or nil
elseif r.key=="gunship"and asks(OF.gunship,"anchor_of_mine")then
anchor=OF.gunship.anchor_of_mine()end
return{key=r.key,anchor=anchor,row=r}end
function hits.take(m,R,x,y,z,ao)m=m or gMarioStates[0]if m==nil or m.playerIndex~=0 or m.pos==nil then return false end
R=math.max(1,math.floor(R or 4))
local J=hits.my_ride(m)if J~=nil and J.key~="mountgun"and J.key~="ball"and J.key~="catapult"then
if J.key=="gunship"and asks(OF.gunship,"take_hit")then
return OF.gunship.take_hit(m,R,x,y,z)end
if hits.armour.key~=J.key..tostring(J.anchor)then
hits.armour.key=J.key..tostring(J.anchor)hits.armour.left=hits.RIDE_ARMOUR[J.key]or 0
end
if hits.armour.left>0 then
hits.armour.left=hits.armour.left-R
if hits.armour.left>0 then
if OF.util.asks(OF.looks,"flash_player")then OF.looks.flash_player(0)end
OF.util.optional("play_sound",nil,SOUND_GENERAL_METAL_POUND or 0,m.marioObj~=nil and m.marioObj.header.gfx.cameraToObject or nil)
OF.util.optional("set_camera_shake_from_point",nil,SHAKE_POS_SMALL or 1,m.pos.x,m.pos.y,m.pos.z)return"ride"end
end
hits.armour.key,hits.armour.left=nil,nil
hits.wreck_mine(m,J)m.hurtCounter=math.min((m.hurtCounter or 0)+R,0x7F)m.invincTimer=30
return"wreck"end
if(tonumber(m.invincTimer)or 0)>0 then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then return false end
m.hurtCounter=math.min((m.hurtCounter or 0)+R,0x7F)m.invincTimer=20
if ao and type(x)=="number"then
local dx,dz=m.pos.x-x,m.pos.z-z
local l=math.max(1,math.sqrt(dx*dx+dz*dz))m.faceAngle.y=math.floor(math.atan(-dx,-dz)*0x8000/math.pi)%0x10000
OF.util.optional("set_mario_action",nil,m,ACT_THROWN_BACKWARD or ACT_FREEFALL,0)m.vel.y=30
m.forwardVel=-26
m.vel.x,m.vel.z=dx/l*26,dz/l*26
end
if OF.util.asks(OF.looks,"flash_player")then OF.looks.flash_player(0)end
if type(CHAR_SOUND_ATTACKED)=="number"then
OF.util.optional("play_character_sound",nil,m,CHAR_SOUND_ATTACKED)end
return"body"end
function hits.wreck_mine(m,P)P=P or hits.my_ride(m)if P==nil then return false end
local x,y,z=m.pos.x,m.pos.y,m.pos.z
if P.key=="plane"and asks(OF.sky,"shot_down")then
OF.sky.shot_down(m)else
pcall(P.row.exit,m,"shot")end
local S=OF.spawner
if P.anchor~=nil and asks(S,"wreck_mark")and S.wreck_mark(P.anchor,x,y+60,z)then
OF.util.send_all({ofp=S.PACKET_WRECK,i=P.anchor,x=math.floor(x+0.5),y=math.floor(y+60.5),z=math.floor(z+0.5)})elseif asks(OF.tank,"bang")then
OF.tank.bang(x,y+60,z,1)end
hits.wrecks=(hits.wrecks or 0)+1
return true
end
function hits.blast_me(x,y,z,ap,aq)
local m=gMarioStates[0]if m==nil or m.pos==nil or not hits.fighting()or hits.in_round(0)then return false end
local dx,dy,dz=m.pos.x-x,m.pos.y+60-y,m.pos.z-z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
local ab=hits.ride_kind_of(0)
local r=ap+(ab~=nil and(hits.RIDE_REACH[ab]or 150)*0.5 or 0)if d>=r then return false end
local k=1-d/r
return hits.take(m,math.max(2,math.floor(aq*(0.35+0.65*k)+0.5)),x,y,z,ab==nil)end
hits.heardAt={}
function hits.hear_player(data)
local me=gNetworkPlayers[0]if type(data)~="table"or me==nil or data.v~=me.globalIndex then return false end
if not hits.fighting()or hits.in_round(0)then return false end
local from=OF.util.local_from_global(data.k)if from==nil or from==0 then return false end
if not(asks(OF.spawner,"same_room_as_me")and OF.spawner.same_room_as_me(from))then return false end
local s,m=gMarioStates[from],gMarioStates[0]if s==nil or m==nil or s.pos==nil then return false end
local dx,dy,dz=s.pos.x-m.pos.x,s.pos.y-m.pos.y,s.pos.z-m.pos.z
if dx*dx+dy*dy+dz*dz>hits.REACH*hits.REACH then return false end
local t=now()if t-(hits.heardAt[data.k]or-1000)<hits.GAP then return false end
hits.heardAt[data.k]=t
hits.heard=(hits.heard or 0)+1
return hits.take(m,data.u,data.x,data.y,data.z,data.t==1)end
OF.packet_kind(hits.PACKET_PLAYER,{fields={k="gi",v="gi",u="int",w="int",x="int",y="int",z="int",t="int"}},hits.hear_player)hook_event(HOOK_ON_LEVEL_INIT,function()hits.armour.key,hits.armour.left=nil,nil
end)
function hits.ready()return true
end
