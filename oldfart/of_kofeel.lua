OF=OF or{}
OF.kofeel=OF.kofeel or{}
local G=OF.kofeel
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
local function api()return OF.gm_ko_api
end
local function has(value,bV)return OF.util.has_flag(value or 0,bV)end
G.TUMBLE_KB=78
G.TUMBLE_STICK=52
G.TUMBLE_REST=20
G.TUMBLE_FLICK=3
G.TUMBLE_DRIFT=0.7
G.TUMBLE_DRIFT_MOST=14
G.TRAIL_DUST=30
G.TRAIL_SPARK=62
G.TRAIL_FLAME=105
G.TRAIL_MOST=6
G.STAR_FRAMES=36
G.SCREEN_FRAMES=54
G.SCREEN_HIT=9
G.SCREEN_ONE_IN=5
G.BURST_FRAMES=36
G.BURST_MOST=4
G.TWINKLE_FRAMES=22
G.CARD_MOST=176
G.CARD_GAP=8
G.SHAKE_FRAMES=10
local aG=ACT_FLAG_AIR or(1<<11)
local ab=ACT_FLAG_INTANGIBLE or(1<<12)
local U=ACT_FLAG_INVULNERABLE or(1<<17)G.ACT_STAR=at_load("allocate_mario_action",(ACT_GROUP_AIRBORNE or(2<<6))|aG|ab|U)G.ACT_SCREEN=at_load("allocate_mario_action",(ACT_GROUP_AIRBORNE or(2<<6))|aG|ab|U)
local me={tumbling=false,restAgo=99,drift=0,edge=nil,finishing=false,dirX=0,dirY=0,dirZ=1}G.me=me
function G.leaving(m)if m==nil then return false end
local bt=m.action
return bt~=nil and(bt==G.ACT_STAR or bt==G.ACT_SCREEN)end
local function aH(b7)
local a=api()return a~=nil and a.air_kb(b7)end
function G.keep_tumbling(m,kb)if m==nil or not aH(m.action)then return false end
if(tonumber(kb)or 0)<G.TUMBLE_KB then
me.tumbling=false
return false
end
me.tumbling=true
me.restAgo=99
me.drift=0
return true
end
function G.tumbling()return me.tumbling end
function G.stop_tumbling()me.tumbling=false end
local function ay(m)me.tumbling=false
local vx,cm,vz=m.vel.x or 0,m.vel.y or 0,m.vel.z or 0
local across=math.sqrt(vx*vx+vz*vz)if across>1 then m.faceAngle.y=atan2s(vz,vx)end
set_mario_action(m,ACT_FREEFALL,0)m.forwardVel=across
m.vel.x,m.vel.y,m.vel.z=vx,cm,vz
return true
end
local aO=(A_BUTTON or 0x8000)|(B_BUTTON or 0x4000)|(X_BUTTON or 0x0040)|(Y_BUTTON or 0x0080)|(Z_TRIG or 0x2000)
function G.tumble_frame(m)if not me.tumbling or m==nil or m.playerIndex~=0 then return false end
local a=api()if a==nil or not a.fighting()or a.hitstun()>0 or not aH(m.action)then
me.tumbling=false
return false
end
local c=m.controller
if c==nil then return false end
local sx=tonumber(c.rawStickX or c.stickX)or 0
if OF.util.asks(OF.kokit,"raw")then sx=tonumber(OF.kokit.raw.x)or sx end
if(tonumber(c.buttonPressed)or 0)&aO~=0 then return ay(m)end
if math.abs(sx)<=G.TUMBLE_REST then
me.restAgo=0
else
me.restAgo=me.restAgo+1
end
if math.abs(sx)>=G.TUMBLE_STICK and me.restAgo<=G.TUMBLE_FLICK then
return ay(m)end
local aR=G.TUMBLE_DRIFT*sx/64
if math.abs(me.drift+aR)<=G.TUMBLE_DRIFT_MOST then
me.drift=me.drift+aR
local yaw=OF.gm_ko_stick_yaw~=nil and OF.gm_ko_stick_yaw(m,64,0)or 0x4000
m.vel.x=(m.vel.x or 0)+aR*sins(yaw)m.vel.z=(m.vel.z or 0)+aR*coss(yaw)end
return false
end
local function aC(m)
local s=gLakituState
local dx,dz=0,-1
if s~=nil and s.pos~=nil and s.focus~=nil then
dx,dz=(s.focus.x or 0)-(s.pos.x or 0),(s.focus.z or 0)-(s.pos.z or 0)end
local bu=math.sqrt(dx*dx+dz*dz)if bu<1 then return 0,-1 end
return dx/bu,dz/bu
end
function G.ko_show(m,edge)if me.finishing or m==nil or m.playerIndex~=0 then return false end
if G.leaving(m)then return true end
if type(edge)~="string"or string.find(edge,"top",1,true)==nil then return false end
if G.ACT_STAR==nil or G.ACT_SCREEN==nil then return false end
me.tumbling=false
me.edge=edge
local bw=math.random(1,G.SCREEN_ONE_IN)==1
me.dirX,me.dirZ=aC(m)set_mario_action(m,bw and G.ACT_SCREEN or G.ACT_STAR,0)m.actionTimer=0
if OF.gamemodes.hears_round()then
OF.util.optional("play_character_sound",nil,m,CHAR_SOUND_WAAAOOOW)end
return true
end
local function finish(m)
local a=api()me.finishing=true
if a~=nil and a.knock_out~=nil then a.knock_out(m,me.edge or"top")end
me.finishing=false
me.edge=nil
end
G.finish=finish
local function a7(m,name,fallback)
local id=rawget(_G,name)if id==nil then id=fallback end
if id~=nil then OF.util.optional("set_mario_animation",nil,m,id)end
end
local function ak(m)if OF.util.asks(OF.kit,"draw_at")then OF.kit.draw_at(m,m.faceAngle.y)end
end
G.drawn_here=ak
function G.act_star(m)a7(m,"MARIO_ANIM_AIR_FORWARD_KB",MARIO_ANIM_BACKWARD_AIR_KB)if m.playerIndex~=0 then ak(m)return false end
local t=m.actionTimer or 0
m.actionTimer=t+1
local speed=26+t*5
m.pos.x=m.pos.x+me.dirX*speed
m.pos.z=m.pos.z+me.dirZ*speed
m.pos.y=m.pos.y+math.max(0,22-t*0.6)m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.faceAngle.y=(math.floor(m.faceAngle.y)+0x1400)&0xFFFF
m.peakHeight=m.pos.y
ak(m)if t+1>=G.STAR_FRAMES then finish(m)end
return false
end
function G.act_screen(m)
local o=m.marioObj
local e=o~=nil and G.lensBodies[o]or nil
if e~=nil and e.t>=G.SCREEN_HIT then
a7(m,"MARIO_ANIM_SHOCKED",MARIO_ANIM_AIR_FORWARD_KB)else
a7(m,"MARIO_ANIM_AIR_FORWARD_KB",MARIO_ANIM_BACKWARD_AIR_KB)end
if e==nil and o~=nil and o.header~=nil and o.header.gfx~=nil then
local aS=o.header.gfx.node
if aS~=nil and aS.flags~=nil then
aS.flags=aS.flags|(GRAPH_RENDER_INVISIBLE or(1<<4))end
end
if m.playerIndex~=0 then return false end
local t=m.actionTimer or 0
m.actionTimer=t+1
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
if t+1>=G.SCREEN_FRAMES then finish(m)end
return false
end
if G.ACT_STAR~=nil then
at_load("hook_mario_action",G.ACT_STAR,{every_frame=G.act_star})end
if G.ACT_SCREEN~=nil then
at_load("hook_mario_action",G.ACT_SCREEN,{every_frame=G.act_screen})end
local J=0
local av=0
local aD={}G.seen=aD
local aa={}
local N={}
local R={}G.bursts,G.twinkles,G.cracks=aa,N,R
local bx={aa,N,R}
local function aP(i)
local s=aD[i]if s==nil then
s={x=0,y=0,z=0,show=nil,falls=nil,pct=nil,shake=0}aD[i]=s
end
return s
end
function G.trail(m)if m==nil or m.vel==nil or not aH(m.action)then return 0 end
if av>=G.TRAIL_MOST then return 0 end
local b8,vy,b9=m.vel.x or 0,m.vel.y or 0,m.vel.z or 0
local speed=math.sqrt(b8*b8+vy*vy+b9*b9)if speed<G.TRAIL_DUST then return 0 end
av=av+1
local flags=0
if(J+(m.playerIndex or 0))%2==0 then flags=flags|(PARTICLE_DUST or 0)end
if speed>=G.TRAIL_SPARK then flags=flags|(PARTICLE_SPARKLES or 0)end
if speed>=G.TRAIL_FLAME then flags=flags|(PARTICLE_FIRE or 0)end
m.particleFlags=(m.particleFlags or 0)|flags
return flags
end
local function ah(id)if id==nil or not OF.gamemodes.hears_round()then return end
OF.util.optional("play_sound",nil,id,gGlobalSoundSource)end
local function bh(kind)
OF.util.optional("set_camera_shake_from_hit",nil,kind)end
local function X(list,bW,most)list[#list+1]=bW
while#list>most do table.remove(list,1)end
end
function G.burst_at(i,x,y,z)
local a=api()
local box=a~=nil and a.box()or nil
local edge="side"if box~=nil then
local low=box.koBottom or box.wrapBottom or(box.y-600)if y<=low+50 then edge="bottom"end
if box.left~=nil and box.right~=nil then x=math.max(box.left,math.min(box.right,x))end
y=math.max(low,math.min(box.top or y,y))end
local r,g,b=255,230,120
if OF.util.asks(OF.util,"player_color")then
local ok,ca,cn,co=pcall(OF.util.player_color,i)if ok and ca~=nil then r,g,b=ca,cn,co end
end
X(aa,{x=x,y=y,z=z,t=0,r=r,g=g,b=b,edge=edge,seed=(i*37+J)%97},G.BURST_MOST)ah(rawget(_G,"SOUND_GENERAL_EXPLOSION6")or rawget(_G,"SOUND_GENERAL2_BOBOMB_EXPLOSION"))bh(SHAKE_LARGE_DAMAGE or 5)return edge
end
local function az(x,y,z)X(N,{x=x,y=y,z=z,t=0},G.BURST_MOST)if OF.util.asks(OF.slots,"spawn_non_sync")and id_bhvSparkleSpawn~=nil then
OF.slots.spawn_non_sync(id_bhvSparkleSpawn,E_MODEL_SPARKLES or E_MODEL_NONE or 0,x,y,z,nil)end
ah(rawget(_G,"SOUND_GENERAL_SHORT_STAR")or rawget(_G,"SOUND_MENU_STAR_SOUND"))end
G.lensBodies=G.lensBodies or{}
local function a4(i,x,y,z)
local m=gMarioStates[i]
local o=m~=nil and m.marioObj or nil
local e={i=i,o=o,x=x,y=y,z=z,t=0,seed=(i*53+J)%89}X(R,e,G.BURST_MOST)if o~=nil then G.lensBodies[o]=e end
return e
end
G.twinkle_at=az
function G.crack_at(x,y,z,o,bX)
local e={i=-1,o=o,pose=bX,x=x,y=y,z=z,t=0,seed=J%89}X(R,e,G.BURST_MOST)if o~=nil then
G.lensBodies[o]=e
e.hookWas=o.hookRender
o.hookRender=1
end
return e
end
G.LENS_FILL=0.72
G.BODY_TALL=160
G.LENS_NEAREST=130
local aA={x=0,y=0,z=0}
function G.lens_basis()
local s=gLakituState
if s==nil or s.pos==nil or s.focus==nil then return nil end
local cb,cc,cz=s.pos.x or 0,s.pos.y or 0,s.pos.z or 0
local fx,fy,fz=(s.focus.x or 0)-cb,(s.focus.y or 0)-cc,(s.focus.z or 0)-cz
local bi=math.sqrt(fx*fx+fy*fy+fz*fz)if bi<1 then return nil end
fx,fy,fz=fx/bi,fy/bi,fz/bi
local rx,rz=-fz,fx
local rl=math.sqrt(rx*rx+rz*rz)if rl<1e-3 then rx,rz=1,0 else rx,rz=rx/rl,rz/rl end
local cp,cq,cs=-rz*fy,rz*fx-rx*fz,rx*fy
aA.x,aA.y,aA.z=cb,cc,cz
return aA,fx,fy,fz,rx,rz,cp,cq,cs
end
local function bj(cd)return math.floor(cd*0x8000/math.pi+0.5)&0xFFFF
end
function G.lens_place(e,k)
local c,bH,ce,bI,cH,cI,ux,uy,uz=G.lens_basis()if c==nil then return nil end
k=(k~=nil and k>0)and k or 1
local bk=tonumber(OF.util.optional("get_current_fov",45))or 45
if bk<10 or bk>150 then bk=45 end
local aQ=math.tan(math.rad(bk)/2)
local bz=G.BODY_TALL*k
local aT=math.max(G.LENS_NEAREST,bz/(G.LENS_FILL*2*aQ))
local aI=2*aT*aQ
local a8=aI*0.08-bz*0.5
local ex=c.x+bH*aT+ux*a8
local ey=c.y+ce*aT+uy*a8
local ez=c.z+bI*aT+uz*a8
local yaw=atan2s(-bI,-bH)
local bJ=bj(math.atan(ce,math.sqrt(bH*bH+bI*bI)))
local a9=0
local cf,sy,sz=k,k,k
local t=e.t or 0
local x,y,z
local phase
if t<G.SCREEN_HIT then
phase="fly"
local u=t/G.SCREEN_HIT
local w=u*u
x=e.x+(ex-e.x)*w
y=e.y+(ey-e.y)*w
z=e.z+(ez-e.z)*w
a9=bj((1-w)*math.pi*3)yaw=(yaw+bj((1-w)*math.pi*2))&0xFFFF
else
phase="flat"
local after=t-G.SCREEN_HIT
local aJ=after<6 and(1-after/6)or 0
cf,sy=k*(1+0.12*aJ),k*(1+0.06*aJ)sz=k*(0.45-0.2*aJ)
local aU=0
if after>16 then
local u=math.min(1,(after-16)/math.max(1,G.SCREEN_FRAMES-G.SCREEN_HIT-16))aU=aI*1.1*u*u
a9=bj(u*0.35)end
x,y,z=ex-ux*aU,ey-uy*aU,ez-uz*aU
end
return x,y,z,bJ,yaw,a9,cf,sy,sz,phase
end
local function P(o,e)
local aw=o~=nil and o.header~=nil and o.header.gfx or nil
if aw~=nil and e.held~=nil then
aw.scale.x,aw.scale.y,aw.scale.z=e.held[1],e.held[2],e.held[3]aw.pos.x,aw.pos.y,aw.pos.z=e.held[4],e.held[5],e.held[6]aw.angle.x,aw.angle.y,aw.angle.z=e.held[7],e.held[8],e.held[9]
OF.util.optional("obj_skip_interpolation",nil,o)end
e.held=nil
if e.i<0 and o~=nil and e.hookWas~=nil then o.hookRender=e.hookWas end
if o~=nil and G.lensBodies[o]==e then G.lensBodies[o]=nil end
end
G.lens_let_go=P
function G.lens_render(o)
local e=G.lensBodies[o]if e==nil then return false end
local O=o.header~=nil and o.header.gfx or nil
if O==nil then return false end
local m=e.i>=0 and gMarioStates[e.i]or nil
if e.t>G.SCREEN_FRAMES or(m~=nil and m.action~=G.ACT_SCREEN and e.t>2)then
P(o,e)return false
end
if e.held==nil then
e.held={O.scale.x,O.scale.y,O.scale.z,O.pos.x,O.pos.y,O.pos.z,O.angle.x,O.angle.y,O.angle.z}
OF.util.optional("obj_skip_interpolation",nil,o)end
local k=math.abs(e.held[2])>0.01 and e.held[2]or(e.k or 1)e.k=k
local x,y,z,bK,yaw,bY,ct,cu,cv,phase=G.lens_place(e,k)if x==nil then return false end
O.pos.x,O.pos.y,O.pos.z=x,y,z
O.angle.x,O.angle.y,O.angle.z=bK,yaw,bY
O.scale.x,O.scale.y,O.scale.z=ct,cu,cv
local aV=O.node
if aV~=nil and aV.flags~=nil then
aV.flags=aV.flags&~(GRAPH_RENDER_INVISIBLE or(1<<4))end
if e.pose~=nil and e.posed~=phase then
e.posed=phase
pcall(e.pose,phase)end
return true
end
hook_event(HOOK_ON_OBJECT_RENDER,function(o)if o~=nil and next(G.lensBodies)~=nil then G.lens_render(o)end
end,{busyOf={G,"lensBodies"}})
local function ba(i)
local a=api()
local row=gPlayerSyncTable[i]if a==nil or row==nil or a.FALL_KEY==nil then return nil end
local bA=row[a.FALL_KEY]if type(bA)~="string"or OF.gm_ko_falls==nil then return nil end
local list=OF.gm_ko_falls(bA)
local a5=list[#list]return a5~=nil and a5.count or nil
end
G.KO_ZOOM_SPEED,G.KO_ZOOM_FRAMES,G.KO_ZOOM_GAP,G.KO_ZOOM_NEAR=130,18,60,0.55
G.DEAF_LAUNCH,G.DEAF_BURST_NEAR=0.55,900
local ai={seat=nil,at=-999}G.zoomState=ai
function G.ko_zoom()if ai.seat==nil then return nil end
local t=J-ai.at
if t<0 or t>=G.KO_ZOOM_FRAMES then
ai.seat=nil
return nil
end
local m=gMarioStates[ai.seat]if m==nil or m.pos==nil then return nil end
local k=math.min(1,t/4,(G.KO_ZOOM_FRAMES-t)/6)return m.pos.x,m.pos.y+80,k
end
function G.ko_launch(i,speed,was)if speed<G.KO_ZOOM_SPEED or(was or 0)>=G.KO_ZOOM_SPEED then return false end
if ai.seat==nil and J-ai.at>=G.KO_ZOOM_GAP then ai.seat,ai.at=i,J end
if i==0 and OF.util.asks(OF.gadgets,"ring_ears")then OF.gadgets.ring_ears(G.DEAF_LAUNCH)end
return true
end
G.STAGES={s=0,r=1}
local ad=false
function G.stage_frame(on)
local cl=OF.terrain
if cl==nil or type(cl.mode_preset)~="function"then return false end
if not on then
if not ad then return false end
ad=false
cl.mode_preset("trampoline",0)return true
end
local f=G.STAGES[OF.gamemodes.option_now("sg")or"s"]or G.STAGES.s
cl.mode_preset("trampoline",f)ad=f>0
return ad
end
function G.watch(i)
local m=gMarioStates[i]
local np=gNetworkPlayers[i]if m==nil or np==nil or not np.connected or m.pos==nil then return end
if i~=0 and not OF.groups.beside(i)then return end
local s=aP(i)
local bl=m.action
local aB=G.leaving(m)if aB and s.show~=bl then
s.show=bl
if bl==G.ACT_SCREEN then a4(i,s.x,s.y,s.z)end
elseif not aB and s.show~=nil then
if s.show==G.ACT_STAR then az(s.x,s.y,s.z)end
s.show=nil
s.showed=J
end
if aB or(ACT_DISAPPEARED==nil or bl~=ACT_DISAPPEARED)then
s.x,s.y,s.z=m.pos.x,m.pos.y,m.pos.z
end
local v=m.vel
local speed=v~=nil and math.sqrt((v.x or 0)^2+(v.y or 0)^2+(v.z or 0)^2)or 0
G.ko_launch(i,speed,s.spd)s.spd=speed
local count=ba(i)if count~=nil then
if s.falls~=nil and count>s.falls
and(s.showed==nil or J-s.showed>15)and not aB then
G.burst_at(i,s.x,s.y,s.z)
local bn=gMarioStates[0]if i~=0 and bn~=nil and OF.util.asks(OF.gadgets,"ring_ears")then
local d=math.sqrt((bn.pos.x-s.x)^2+(bn.pos.y-s.y)^2+(bn.pos.z-s.z)^2)if d<G.DEAF_BURST_NEAR then OF.gadgets.ring_ears(0.4*(1-d/G.DEAF_BURST_NEAR))end
end
end
s.falls=count
end
local a=api()
local bS=a~=nil and a.percent_of(i)or 0
if s.pct~=nil and bS>s.pct then s.shake=G.SHAKE_FRAMES end
s.pct=bS
if s.shake>0 then s.shake=s.shake-1 end
end
local function al()
local a=api()return a~=nil and OF.gamemodes.current()==a.mode
and OF.gamemodes.state()==OF.gamemodes.ACTIVE
end
G.round_on=al
hook_event(HOOK_UPDATE,function()J=J+1
av=0
if not al()then
G.stage_frame(false)ai.seat=nil
if next(aD)~=nil then G.forget()end
return
end
G.stage_frame(true)
local a=api()for _,entry in ipairs(OF.gamemodes.with_role(a.ROLE_FIGHT))do G.watch(entry.localIndex)end
for _,list in ipairs(bx)do
for _,e in ipairs(list)do e.t=e.t+1 end
end
for k=#aa,1,-1 do if aa[k].t>G.BURST_FRAMES then table.remove(aa,k)end end
for k=#N,1,-1 do if N[k].t>G.TWINKLE_FRAMES then table.remove(N,k)end end
for k=#R,1,-1 do
local c=R[k]if c.t==G.SCREEN_HIT then
bh(SHAKE_LARGE_DAMAGE or 5)ah(rawget(_G,"SOUND_ACTION_HIT_3")or rawget(_G,"SOUND_ACTION_HIT"))
local a6=c.i>=0 and gMarioStates[c.i]or nil
if a6~=nil and OF.gamemodes.hears_round()then
OF.util.optional("play_character_sound",nil,a6,CHAR_SOUND_ATTACKED)end
end
if c.t>G.SCREEN_FRAMES then
if c.o~=nil and G.lensBodies[c.o]==c then P(c.o,c)end
table.remove(R,k)end
end
end)hook_event(HOOK_MARIO_UPDATE,function(m)if m==nil or not al()then return end
G.trail(m)end)
function G.forget()for o,e in pairs(G.lensBodies)do P(o,e)end
for k in pairs(aD)do aD[k]=nil end
for _,list in ipairs(bx)do
for k=#list,1,-1 do list[k]=nil end
end
me.tumbling,me.edge,me.finishing=false,nil,false
local m=gMarioStates[0]if m~=nil and G.leaving(m)then set_mario_action(m,ACT_FREEFALL,0)end
end
local ae={x=0,y=0,z=0}
local am={x=0,y=0,z=0}
local function project(x,y,z)ae.x,ae.y,ae.z=x,y,z
if OF.util.world_screen(ae,am)then return am.x,am.y end
return nil
end
local function bb(u)u=math.max(0,math.min(1,u))return 1-(1-u)*(1-u)*(1-u)end
local function line(x0,y0,x1,y1,w,r,g,b,bL)djui_hud_set_color(OF.util.byte(r),OF.util.byte(g),OF.util.byte(b),OF.util.byte(bL))djui_hud_render_line(x0,y0,x1,y1,w)end
local function T(seed,k)
local v=math.sin(seed*12.9898+k*78.233)*43758.5453
return v-math.floor(v)end
local function aW(e,sw,sh)
local px,py=project(e.x,e.y,e.z)if px==nil then return end
px=math.max(0,math.min(sw,px))py=math.max(0,math.min(sh,py))
local u=e.t/G.BURST_FRAMES
local bZ=bb(e.t/7)
local aX=1-math.max(0,(u-0.25)/0.75)
local base=math.atan(sh/2-py,sw/2-px)
local bM=math.sqrt(sw*sw+sh*sh)*0.55
for k=1,11 do
local bB=(k-6)*0.11+(T(e.seed,k)-0.5)*0.08
local bo=base+bB
local bp=bM*bZ*(0.55+0.45*T(e.seed,k+20))*(1-math.abs(k-6)*0.06)
local width=(18-math.abs(k-6)*2.2)*(0.35+0.65*aX)
local cw,cA=px+math.cos(bo)*bp,py+math.sin(bo)*bp
line(px,py,cw,cA,width,e.r,e.g,e.b,210*aX)line(px,py,px+math.cos(bo)*bp*0.8,py+math.sin(bo)*bp*0.8,math.max(2,width*0.35),255,255,255,230*aX)end
local core=90*(1-u)+20
djui_hud_set_color(255,255,255,OF.util.byte(220*aX))djui_hud_render_rect(px-core/2,py-core/2,core,core)
OF.hud.unrotate()if e.t<6 then
djui_hud_set_color(255,255,255,OF.util.byte(80*(1-e.t/6)))djui_hud_render_rect(0,0,sw,sh)end
end
local function aK(e,cJ,cB)
local bC,py=project(e.x,e.y,e.z)if bC==nil then return end
local u=e.t/G.TWINKLE_FRAMES
local size=math.sin(math.min(1,u)*math.pi)*cB*0.06
if size<=0.5 then return end
local spin=u*0.9
for k=0,1 do
local bT=spin+k*math.pi/2
local dx,dy=math.cos(bT)*size,math.sin(bT)*size
line(bC-dx,py-dy,bC+dx,py+dy,math.max(2,size*0.16),255,250,200,240)end
for k=0,1 do
local bU=spin+math.pi/4+k*math.pi/2
local dx,dy=math.cos(bU)*size*0.45,math.sin(bU)*size*0.45
line(bC-dx,py-dy,bC+dx,py+dy,math.max(1,size*0.08),255,255,255,200)end
OF.hud.unrotate()end
local function aY(e,cg,b_)
local cx=cg/2
local cy=b_*0.42
local full=b_*0.46
local t=e.t
if t>=G.SCREEN_HIT then
local bD=math.max(0,1-(t-G.SCREEN_HIT)/(G.SCREEN_FRAMES-G.SCREEN_HIT))for k=1,9 do
local bq=k*(2*math.pi/9)+T(e.seed,k)*0.5
local br=full*(0.55+0.6*T(e.seed,k+9))
local mx=cx+math.cos(bq)*br*0.5+(T(e.seed,k+30)-0.5)*30
local my=cy+math.sin(bq)*br*0.5+(T(e.seed,k+40)-0.5)*30
line(cx,cy,mx,my,3,235,245,255,220*bD)line(mx,my,cx+math.cos(bq)*br,cy+math.sin(bq)*br,2,235,245,255,180*bD)end
OF.hud.unrotate()if t<G.SCREEN_HIT+4 then
djui_hud_set_color(255,255,255,OF.util.byte(110*(1-(t-G.SCREEN_HIT)/4)))djui_hud_render_rect(0,0,cg,b_)end
end
end
local ao={{0,255,255,255},{40,255,240,150},{80,255,190,70},{120,255,120,50},{160,240,50,40},{220,170,15,30},}
function G.heat(p)p=tonumber(p)or 0
if p<=ao[1][1]then return ao[1][2],ao[1][3],ao[1][4]end
for k=2,#ao do
local hi=ao[k]if p<=hi[1]then
local lo=ao[k-1]
local u=(p-lo[1])/(hi[1]-lo[1])return lo[2]+(hi[2]-lo[2])*u,lo[3]+(hi[3]-lo[3])*u,lo[4]+(hi[4]-lo[4])*u
end
end
local bd=ao[#ao]return bd[2],bd[3],bd[4]end
G.CARD_TALL=0.09
G.CARD_TALL_TWO=0.06
function G.strip_layout(n,b0,b1)
local out={}if n<=0 then return out end
local aL=OF.hud~=nil and OF.hud.MARGIN or 24
local aF=b0-aL
local aZ=OF.util
if aZ~=nil and aZ.roundMeterCorner==true and type(aZ.camera_icon_left)=="function"then
aF=math.min(aF,aZ.camera_icon_left(b0,b1)-G.CARD_GAP)end
local rows=n>8 and 2 or 1
local aM=math.ceil(n/rows)
local b2=b1*(rows>1 and G.CARD_TALL_TWO or G.CARD_TALL)
local w=math.min(G.CARD_MOST,b2*2,(aF-aL-(aM-1)*G.CARD_GAP)/aM)
local h=math.floor(w*0.5)
local k=0
for row=1,rows do
local a_=math.min(aM,n-k)
local total=a_*w+(a_-1)*G.CARD_GAP
local x=math.min(b0/2-total/2,aF-total)
local y=b1-aL-(rows-row+1)*h-(rows-row)*G.CARD_GAP
for _=1,a_ do
out[#out+1]={x=x,y=y,w=w,h=h}x=x+w+G.CARD_GAP
k=k+1
end
end
return out
end
local function a0(ch)return OF.util.short_name(ch~=nil and ch.name or"",10)end
local ag,ap,a1={},{},0
local aq,aN=nil,nil
local function aj(a)
local modes=OF.gamemodes
local fight,out=a.ROLE_FIGHT,a.ROLE_OUT
local n=0
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local role=modes.role(i)if role==fight then
n=n+1
ag[n],ap[n]=i,false
elseif out~=nil and role==out then
n=n+1
ag[n],ap[n]=i,true
end
end
a1=n
return n
end
G.strip_fighters=function()
local a=api()if a==nil then return{}end
local list={}for k=1,aj(a)do list[k]={localIndex=ag[k],out=ap[k]}end
return list
end
local function ax(n,b3,b4)
local a2=OF.util
local corner=false
if a2~=nil and a2.roundMeterCorner==true and type(a2.camera_icon_left)=="function"then
corner=a2.camera_icon_left(b3,b4)end
local bE=OF.hud~=nil and OF.hud.MARGIN or 24
local key=n.."|"..b3.."|"..b4.."|"..tostring(corner).."|"..bE.."|"..G.CARD_GAP.."|"..G.CARD_MOST.."|"..G.CARD_TALL.."|"..G.CARD_TALL_TWO
if aq==nil or aN~=key then
aq,aN=G.strip_layout(n,b3,b4),key
end
return aq
end
G.strip_cards=ax
function G.draw_strip(cC,cD)
local a=api()
local H=OF.hud
if a==nil or H==nil then return 0 end
local n=aj(a)
local bN=ax(n,cC,cD)
local b5=n>0 and a.on_hp()or false
local bf=n>0 and a.on_stocks()or false
local bg=b5 and a.hp_of or nil
local full=bg~=nil and(a.hp_full~=nil and a.hp_full()or 100)or nil
local aE=nil
for k=1,n do
local i,a3=ag[k],ap[k]
local card=bN[k]
local cE=gNetworkPlayers[i]
local s=aP(i)
local bO=a3 and 0.55 or 0.92
local pr,pg,pb=255,255,255
local ok,cr,cF,cG=pcall(OF.util.player_color,i)if ok and cr~=nil then pr,pg,pb=cr,cF,cG end
H.plate(card.x,card.y,card.w,card.h,{alpha=bO,lit=i==0,strip={pr,pg,pb}})
local ci,bs=card.x+card.w/2,"center"
local label,r,g,b
if a3 then
if aE==nil then aE=OF.lang.t("OUT")end
label,r,g,b=aE,150,150,160
elseif bg~=nil then
local hp=bg(i)label=tostring(hp)r,g,b=G.heat(200*(1-math.max(0,math.min(1,hp/math.max(1,full)))))else
local p=a.percent_of(i)label=tostring(p).."%"r,g,b=G.heat(p)end
local bF=card.w/G.CARD_MOST
local jx,jy=0,0
if s.shake>0 then
jx=(T(J,1)-0.5)*s.shake*1.6
jy=(T(J,2)-0.5)*s.shake*1.6
end
H.outlined(label,ci+jx,card.y+card.h*0.08+jy,"title",{r,g,b},255,bs,bF)
local bP=card.y+card.h*0.66
if n<=8 then
H.text(a0(cE),ci,bP,"body","ink2",220,bs,bF)end
if bf and not a3 then
local left=math.max(0,math.min(5,a.score_of(i)or 0))
local pip=math.floor(math.max(6,math.min(G.CARD_GAP*1.6,card.h*0.14))+0.5)
local bG=math.max(3,math.floor(pip*0.45))
local cj=card.x+(card.w-(left*(pip+bG)-bG))/2
local py=card.y-pip/2
for c=1,left do
local ck=cj+(c-1)*(pip+bG)H.rect(ck-1,py-1,pip+2,pip+2,{16,16,22},230)H.rect(ck,py,pip,pip,{pr,pg,pb},255)end
end
end
return n
end
function G.draw_actor_tags()
local H=OF.hud
local list=OF.kohit~=nil and type(OF.kohit.actors)=="function"and OF.kohit.actors()or nil
if H==nil or list==nil then return 0 end
local drawn=0
for _,t in ipairs(list)do
if t.pct~=nil then
local b6,py=project(t.x,t.y+(t.tall or 160)+60,t.z)if b6~=nil then
local r,g,b=G.heat(t.pct)H.outlined(tostring(math.floor(t.pct)).."%",b6,py-30,"title",{r,g,b},255,"center",0.6)if t.name~=nil then H.text(t.name,b6,py,"body","ink2",220,"center",0.8)end
drawn=drawn+1
end
end
end
return drawn
end
function G.draw()if OF.hud==nil or(OF.hud.blocked~=nil and OF.hud.blocked())then return end
local bQ,bR=OF.hud.screen()for _,e in ipairs(aa)do aW(e,bQ,bR)end
for _,e in ipairs(N)do aK(e,bQ,bR)end
G.draw_actor_tags()G.draw_strip(bQ,bR)for _,e in ipairs(R)do aY(e,bQ,bR)end
OF.hud.unrotate()end
hook_event(HOOK_ON_HUD_RENDER,function()if OF.util.menu_has_screen()then return end
if not al()then return end
pcall(G.draw)end,{group="MODE"})
local part={}
OF.gm_ko_parts=OF.gm_ko_parts or{}table.insert(OF.gm_ko_parts,part)
function part.cleanup()G.forget()return nil
end
function G.ready()return type(G.keep_tumbling)=="function"and type(G.draw)=="function"end
