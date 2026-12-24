local camera_is_frozen=OF.bind("camera_is_frozen",false)
local get_first_person_enabled=OF.bind("get_first_person_enabled",false)
OF=OF or{}
local studiocam={}
studiocam.VERSION=2
studiocam.FPS=30
studiocam.BEHIND={dist=1000,height=320,look=140}
studiocam.ENGINE_SPEEDS={0.3,0.3,0.8,0.3}
studiocam.CUT=1200
studiocam.SETTLE=0
studiocam.ARMED_MAX=30*40
studiocam.LOOK_UP=120
studiocam.PACKET="scamgo"
local function ad(u)
if u<0 then return 0 end
if u>1 then return 1 end
return u
end
function studiocam.ease(kind,u)
u=ad(u)
if kind=="linear"then return u end
if kind=="in"then return u*u end
if kind=="out"then return 1-(1-u)*(1-u)end
return u*u*(3-2*u)
end
local function U(k,field,c)
if field=="fov"then return k.fov or 45 end
return k[field][c]
end
local function N(keys,j,field,c)
if j<=1 or j>=#keys then return 0 end
local a,b=keys[j-1],keys[j+1]
local dt=(b.t or 0)-(a.t or 0)
if dt<=0 then return 0 end
return(U(b,field,c)-U(a,field,c))/dt
end
local function ae(p0,m0,p1,m1,h,s)
local s2=s*s
local s3=s2*s
return(2*s3-3*s2+1)*p0+(s3-2*s2+s)*h*m0+(-2*s3+3*s2)*p1+(s3-s2)*h*m1
end
function studiocam.last_time(path)
local keys=path.keys or{}
if#keys==0 then return 0 end
return keys[#keys].t or 0
end
function studiocam.length(path)
local n=studiocam.last_time(path)
if path.finish=="mario"then n=n+(path.blend or 1)end
return n
end
function studiocam.sample(path,t)
local keys=path.keys or{}
local n=#keys
if n==0 then return nil end
local first,J=keys[1],keys[n]
if n==1 or t<=(first.t or 0)then
return first.p[1],first.p[2],first.p[3],first.l[1],first.l[2],first.l[3],first.fov or 45
end
if t>=(J.t or 0)then
return J.p[1],J.p[2],J.p[3],J.l[1],J.l[2],J.l[3],J.fov or 45
end
local i=1
while i<n-1 and t>=keys[i+1].t do i=i+1 end
local a,b=keys[i],keys[i+1]
local h=b.t-a.t
local s=h>0 and(t-a.t)/h or 1
local out={}
for _,field in ipairs({"p","l"})do
for c=1,3 do
out[#out+1]=ae(U(a,field,c),N(keys,i,field,c),U(b,field,c),
N(keys,i+1,field,c),h,s)
end
end
local fov=ae(U(a,"fov"),N(keys,i,"fov"),U(b,"fov"),N(keys,i+1,"fov"),h,s)
return out[1],out[2],out[3],out[4],out[5],out[6],fov
end
function studiocam.behind(x,y,z,yaw)
local r=(yaw or 0)*math.pi/32768
local B=studiocam.BEHIND
return x-math.sin(r)*B.dist,y+B.height,z-math.cos(r)*B.dist,x,y+B.look,z
end
function studiocam.frame(path,t,mario)
local keys=path.keys or{}
if#keys==0 then return nil end
local x,y,z,lx,ly,lz,fov
if path.finish=="mario"and mario~=nil then
local aK,by,aL,aF,aG,aH=studiocam.behind(mario.x,mario.y,mario.z,mario.yaw)
local ext={}
for i,k in ipairs(keys)do ext[i]=k end
ext[#ext+1]={t=studiocam.last_time(path)+(path.blend or 1),p={aK,by,aL},
l={aF,aG,aH},fov=45}
x,y,z,lx,ly,lz,fov=studiocam.sample({keys=ext},t)
else
x,y,z,lx,ly,lz,fov=studiocam.sample(path,t)
end
return x,y,z,lx,ly,lz,fov,t>=studiocam.length(path)
end
function studiocam.inside(box,x,y,z)
return x>=box[1]and x<=box[4]and y>=box[2]and y<=box[5]and z>=box[3]and z<=box[6]
end
local function volume(box)
return(box[4]-box[1])*(box[5]-box[2])*(box[6]-box[3])
end
function studiocam.zone_at(zones,x,y,z)
local best=nil
for _,av in ipairs(zones or{})do
if studiocam.inside(av.box,x,y,z)then
if best==nil or(av.prio or 0)>(best.prio or 0)
or((av.prio or 0)==(best.prio or 0)and volume(av.box)<volume(best.box))then
best=av
end
end
end
return best
end
function studiocam.rail_point(rail,x,y,z)
local bx,by,bz,bd=nil,nil,nil,nil
for i=1,#rail-1 do
local a,b=rail[i],rail[i+1]
local dx,dy,dz=b[1]-a[1],b[2]-a[2],b[3]-a[3]
local aw=dx*dx+dy*dy+dz*dz
local u=0
if aw>0 then u=ad(((x-a[1])*dx+(y-a[2])*dy+(z-a[3])*dz)/aw)end
local px,py,pz=a[1]+dx*u,a[2]+dy*u,a[3]+dz*u
local d=(px-x)^2+(py-y)^2+(pz-z)^2
if bd==nil or d<bd then bx,by,bz,bd=px,py,pz,d end
end
if bx==nil and rail[1]~=nil then return rail[1][1],rail[1][2],rail[1][3]end
return bx,by,bz
end
local function aa(dx,dz,aM,aN)
local d=math.sqrt(dx*dx+dz*dz)
if d<1 then return aM,aN end
return dx/d,dz/d
end
function studiocam.zone_view(R,m,ax)
local mode=R.mode
if mode==nil or mode=="normal"then return nil end
local up=R.look or studiocam.LOOK_UP
local fx,fy,fz=m.x,m.y+up,m.z
local r=(m.yaw or 0)*math.pi/32768
local ah,ai=-math.sin(r),-math.cos(r)
local fov=R.fov or 45
if mode=="fixed"then
local at=R.at or{m.x,m.y+800,m.z}
local k=R.track or 0
return at[1]+(m.x-at[1])*k,at[2]+(m.y-at[2])*k,at[3]+(m.z-at[3])*k,fx,fy,fz,fov
elseif mode=="rail"then
local x,y,z=studiocam.rail_point(R.rail or{},m.x,m.y,m.z)
if x==nil then return nil end
return x,y+(R.height or 0),z,fx,fy,fz,fov
elseif mode=="side"or mode=="norotate"then
local yr=math.rad(R.yaw or 0)
local dx,dz=math.sin(yr),math.cos(yr)
local dist,h=R.dist or 1400,R.height or(mode=="side"and 0 or 500)
if mode=="side"then fy=m.y+up end
return fx-dx*dist,fy+h,fz-dz*dist,fx,fy,fz,fov
elseif mode=="radial"then
local c=R.at or{m.x,m.y,m.z}
local dx,dz=aa(m.x-c[1],m.z-c[3],ah,ai)
local dist=R.dist or 1200
return m.x+dx*dist,m.y+(R.height or 400),m.z+dz*dist,fx,fy,fz,fov
elseif mode=="distance"then
local dx,dz=ah,ai
if ax~=nil then dx,dz=aa(ax.x-m.x,ax.z-m.z,ah,ai)end
local dist=R.dist or 600
return m.x+dx*dist,m.y+(R.height or dist*0.35),m.z+dz*dist,fx,fy,fz,fov
end
return nil
end
function studiocam.trigger_step(st,triggers,x,y,z)
local out={}
for _,tr in ipairs(triggers or{})do
local was=st.inside[tr.id]==true
local now=studiocam.inside(tr.box,x,y,z)
st.inside[tr.id]=now
if now and not was then
local when=tr.when or"player"
if when=="each"then
out[#out+1]=tr
elseif when=="player"then
if not st.mine[tr.id]then
st.mine[tr.id]=true
out[#out+1]=tr
end
elseif when=="once"then
if not st.room[tr.id]then
st.room[tr.id]=true
out[#out+1]=tr
end
end
end
end
return out
end
local function aC(a,b,u)
local o={}
for i=1,7 do o[i]=a[i]+(b[i]-a[i])*u end
return o
end
function studiocam.new(host)
local P={host=host,play=nil,zone=nil,blendFrom=nil,blendT=0,blendN=0,
outT=0,outN=0,holding=false,lensFov=nil,here=nil,
intro=nil,settle=0,trig={inside={},mine={},room={}},skip=false}
local function call(name,...)
if host.call~=nil then return host.call(name,...)end
return nil
end
function P.where()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil then return nil end
for key,row in pairs(host.levels()or{})do
if row.level~=nil and row.level==np.currLevelNum and type(row.cam)=="table"then
return key,row.cam,np.currAreaIndex
end
end
return nil
end
local function mario()
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil then return nil end
return{x=m.pos.x,y=m.pos.y,z=m.pos.z,yaw=m.faceAngle~=nil and m.faceAngle.y or 0}
end
local function am()
local s=gLakituState
if s==nil or s.pos==nil then return nil end
return{s.pos.x,s.pos.y,s.pos.z,s.focus.x,s.focus.y,s.focus.z,P.lensFov or 45}
end
local function put(v,x,y,z)v.x,v.y,v.z=x,y,z end
local function aj(v)
local s=gLakituState
if s==nil or s.pos==nil then return end
local dx,dy,dz=v[1]-s.pos.x,v[2]-s.pos.y,v[3]-s.pos.z
local ay=dx*dx+dy*dy+dz*dz>studiocam.CUT*studiocam.CUT
put(s.pos,v[1],v[2],v[3]);put(s.curPos,v[1],v[2],v[3]);put(s.goalPos,v[1],v[2],v[3])
put(s.focus,v[4],v[5],v[6]);put(s.curFocus,v[4],v[5],v[6]);put(s.goalFocus,v[4],v[5],v[6])
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
local yaw=math.floor(math.atan(v[1]-v[4],v[3]-v[6])*32768/math.pi+0.5)
if yaw>=32768 then yaw=yaw-65536 end
s.yaw=yaw
local fov=math.floor((v[7]or 45)+0.5)
if fov==45 then fov=nil end
if fov~=P.lensFov then
if host.lens~=nil then host.lens(fov~=nil,fov)end
P.lensFov=fov
end
P.holding=true
if ay then call("skip_camera_interpolation")end
end
local function release(frames)
if not P.holding then return end
P.holding=false
if P.lensFov~=nil and host.lens~=nil then host.lens(false)end
P.lensFov=nil
P.outT,P.outN=0,frames or 0
if P.outN<=0 then
local s,E=gLakituState,studiocam.ENGINE_SPEEDS
if s~=nil then s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=E[1],E[2],E[3],E[4]end
end
end
local function ab()
if P.outN<=0 or P.holding then return end
P.outT=P.outT+1
local u=studiocam.ease("in",P.outT/P.outN)
local s,E=gLakituState,studiocam.ENGINE_SPEEDS
if s~=nil then
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=E[1]*u,E[2]*u,E[3]*u,E[4]*u
end
if P.outT>=P.outN then P.outN=0 end
end
function P.driving()return P.holding end
function P.playing()return P.play~=nil end
local function hud(on)
if(on==true)==(P.hudHeld==true)then return end
P.hudHeld=on==true
if host.hud~=nil then host.hud(on)end
end
function P.start(cam,id,intro)
local path=cam.paths~=nil and cam.paths[id]or nil
if path==nil or path.keys==nil or#path.keys==0 then return false end
P.play={path=path,t=0,intro=intro==true,cam=cam}
P.skip=false
if intro==true or path.hold then hud(true)end
return true
end
local function finish(cut,now)
local aD=P.play
P.play=nil
hud(false)
P.zone,P.blendFrom=nil,nil
if aD==nil then return end
local m=mario()
if cut and m~=nil and aD.path.finish=="mario"then
local aO,by,aP,aQ,aR,aS=studiocam.behind(m.x,m.y,m.z,m.yaw)
aj({aO,by,aP,aQ,aR,aS,45})
call("skip_camera_interpolation")
end
release((not cut and not now and aD.path.finish=="mario")and math.floor(studiocam.FPS/2)or 0)
if aD.path.finish~="mario"then call("skip_camera_interpolation")end
end
function P.stop()finish(false,true)end
local function ak()
local ao=P.play
if P.skip and ao.path.skip~=false then
finish(true)
return
end
local x,y,z,aT,aU,aV,fov,done=studiocam.frame(ao.path,ao.t,mario())
if x==nil then
finish(false)
return
end
aj({x,y,z,aT,aU,aV,fov})
if(ao.intro or ao.path.hold)and host.hud~=nil then host.hud(true,true)end
if done then
finish(false)
return
end
ao.t=ao.t+1/studiocam.FPS
end
local function al(cam,area)
local m=mario()
local zones=cam.zones~=nil and cam.zones[area]or nil
local zn=m~=nil and studiocam.zone_at(zones,m.x,m.y,m.z)or nil
if zn~=nil and(zn.mode==nil or zn.mode=="normal")then zn=nil end
if zn~=P.zone then
local blend=0
if zn~=nil then blend=zn.blend or 0.5 elseif P.zone~=nil then blend=P.zone.blend or 0.5 end
P.zone=zn
if zn==nil then
release(math.floor(blend*studiocam.FPS+0.5))
P.blendFrom=nil
return
end
P.blendFrom=am()
P.blendT,P.blendN=0,math.floor(blend*studiocam.FPS+0.5)
end
if zn==nil then return end
local s=gLakituState
local aI=s~=nil and s.pos~=nil and{x=s.pos.x,z=s.pos.z}or nil
local x,y,z,aW,aX,aY,fov=studiocam.zone_view(zn,m,aI)
if x==nil then return end
local v={x,y,z,aW,aX,aY,fov}
if P.blendFrom~=nil and P.blendT<P.blendN then
P.blendT=P.blendT+1
v=aC(P.blendFrom,v,studiocam.ease("smooth",P.blendT/P.blendN))
end
aj(v)
end
local function ap(key,cam,area)
local aZ=gNetworkPlayers[0]
local here=key~=nil and(key..":"..tostring(aZ.currLevelNum))or nil
if here~=P.here then
P.here=here
P.trig={inside={},mine={},room={}}
P.intro=nil
if cam~=nil and cam.intro~=nil and cam.paths~=nil and cam.paths[cam.intro]~=nil then
P.intro={id=cam.intro,wait=0}
end
P.settle=0
if P.play~=nil then P.stop()end
end
end
function P.tick()
local key,cam,area=P.where()
ap(key,cam,area)
local busy=host.busy~=nil and host.busy()==true
if busy then
P.settle=0
if P.play~=nil then P.stop()end
if P.holding then release(0)end
P.zone,P.blendFrom=nil,nil
if P.intro~=nil then
P.intro.wait=P.intro.wait+1
if P.intro.wait>studiocam.ARMED_MAX then P.intro=nil end
end
return
end
ab()
if cam==nil then
if P.holding then release(0)end
P.zone=nil
return
end
P.settle=P.settle+1
if P.intro~=nil and P.play==nil and P.settle>=studiocam.SETTLE then
local path=cam.paths[P.intro.id]
if path.area==nil or path.area==area then P.start(cam,P.intro.id,true)end
P.intro=nil
end
local m=mario()
if P.play==nil and m~=nil then
for _,aE in ipairs(studiocam.trigger_step(P.trig,cam.triggers~=nil and cam.triggers[area]or nil,
m.x,m.y,m.z))do
if P.start(cam,aE.path,false)and aE.when=="once"and host.send~=nil then
host.send({ofp=studiocam.PACKET,key=key,tr=aE.id,area=area,path=aE.path})
end
break
end
end
if P.play~=nil then
ak()
return
end
al(cam,area)
end
function P.packet(t)
if type(t)~="table"or t.ofp~=studiocam.PACKET then return false end
if t.tr==nil then return true end
local key,cam,area=P.where()
P.trig.room[t.tr]=true
if key~=t.key or area~=t.area or cam==nil or P.play~=nil then return true end
if host.busy~=nil and host.busy()==true then return true end
P.start(cam,t.path,false)
return true
end
function P.before_mario(m)
if m==nil or m.playerIndex~=0 or P.play==nil then return end
local c=m.controller
if c==nil then return end
local aq=B_BUTTON or 0x4000
if P.play.path.skip~=false and(c.buttonPressed&aq)~=0 then P.skip=true end
if P.play.intro or P.play.path.hold then
local keep=START_BUTTON or 0x1000
c.buttonPressed,c.buttonDown=c.buttonPressed&keep,c.buttonDown&keep
c.stickX,c.stickY,c.stickMag=0,0,0
end
end
function P.hud()
local pl=P.play
if pl==nil or djui_hud_set_resolution==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
local w,h=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local aJ=studiocam.length(pl.path)
local az=math.min(1,pl.t/0.4,math.max(0,(aJ-pl.t)/0.4))
if pl.intro or pl.path.bars then
local aA=math.floor(h*0.09*az)
djui_hud_set_color(0,0,0,255)
djui_hud_render_rect(0,0,w,aA)
djui_hud_render_rect(0,h-aA,w,aA)
end
local a=math.floor(230*az)
local scale=math.max(1,h/720)
if pl.path.skip~=false then
local text=(host.label~=nil and host.label("B")or"B").."  Skip"
local tw=djui_hud_measure_text(text)*scale
djui_hud_set_color(255,255,255,a)
djui_hud_print_text(text,w-tw-24*scale,h-44*scale,scale)
end
if pl.intro and type(pl.path.title)=="string"and pl.path.title~=""then
djui_hud_set_color(255,255,255,a)
djui_hud_print_text(pl.path.title,24*scale,h-52*scale,scale*1.4)
end
end
return P
end
function studiocam.join(me)
local list=rawget(_G,"OldfartStudioCamPlayers")
if list==nil then
list={}
_G.OldfartStudioCamPlayers=list
end
list[#list+1]=me
end
function studiocam.leads(me)
local best=nil
for _,p in ipairs(rawget(_G,"OldfartStudioCamPlayers")or{})do
if best==nil or p.version>best.version or(p.version==best.version and p.rank>best.rank)then
best=p
end
end
return best==me
end
OF.studiocam=studiocam
local function X()
local v=OF.venues
if v~=nil and(v.selecting~=nil or v.selectArrive~=nil or v.selectPassing==true)then return true end
if get_first_person_enabled()==true then return true end
if camera_is_frozen()==true then return true end
local cs=OF.camset
if cs~=nil and type(cs.camera_owned)=="function"and cs.camera_owned(true)then return true end
return false
end
local function busy()
if X()then return true end
local C=OF.campaths
return C~=nil and type(C.driving)=="function"and C.driving()==true
end
studiocam.mod_busy=X
local T={}
for _,name in ipairs({"HUD_DISPLAY_FLAG_LIVES","HUD_DISPLAY_FLAG_COIN_COUNT","HUD_DISPLAY_FLAG_STAR_COUNT",
"HUD_DISPLAY_FLAG_CAMERA_AND_POWER","HUD_DISPLAY_FLAG_CAMERA","HUD_DISPLAY_FLAG_POWER",
"HUD_DISPLAY_FLAG_KEYS","HUD_DISPLAY_FLAG_TIMER","HUD_DISPLAY_FLAG_CAP_TIMER"})do
if type(_G[name])=="number"then T[#T+1]=_G[name]end
end
local function ag(aB,on)
if not OF.util.asks(OF.util,"hud_hide")then return end
for _,bit in ipairs(T)do OF.util.hud_hide(bit,aB,on==true)end
end
local function hud(on)ag("studiocam",on)end
function studiocam.mod_hud(on)ag("campaths",on)end
local host={
busy=busy,
hud=hud,
lens=function(on,fov)
if OF.modifiers~=nil and type(OF.modifiers.lens_fov)=="function"then
OF.modifiers.lens_fov(on,fov,"studiocam")
end
end,
label=function(button)
if OF.input~=nil and type(OF.input.prompt_label)=="function"then
return OF.input.prompt_label(button=="B"and"attack"or button)
end
return button
end,
send=function(t)
OF.util.send_all(t)
end,
call=function(name,...)
return OF.util.optional(name,nil,...)
end,
levels=function()
return rawget(_G,"OldfartStudioCams")or{}
end,
}
local player=studiocam.new(host)
local me={version=studiocam.VERSION,rank=1,player=player}
studiocam.join(me)
function studiocam.driving()
if studiocam.leads(me)and player.driving()then return true end
local C=OF.campaths
return C~=nil and type(C.driving)=="function"and C.driving()==true
end
function studiocam.studio_holds()
return studiocam.leads(me)and(player.driving()or player.playing())
end
function studiocam.playing()
return studiocam.leads(me)and player.playing()
end
local function G(name)
local C=OF.campaths
return C~=nil and type(C[name])=="function"
end
hook_event(HOOK_UPDATE,function()
if studiocam.leads(me)then player.tick()end
if G("tick")then OF.campaths.tick()end
end)
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)
if studiocam.leads(me)then player.before_mario(m)end
if G("before_mario")then OF.campaths.before_mario(m)end
end)
hook_event(HOOK_ON_HUD_RENDER,function()
if OF.util.menu_has_screen()then return end
if studiocam.leads(me)then player.hud()end
if G("hud")then OF.campaths.hud()end
end,{group="any"})
hook_event(HOOK_ON_PACKET_RECEIVE,function(data)
if data==nil or data.ofp~=studiocam.PACKET then return end
if studiocam.leads(me)then player.packet(data)end
end)
