OF=OF or{}
OF.claw=OF.claw or{}
local G=OF.claw
function G.no_setup(o)end
local J=OF.machines
local floor,aw,min,aF,aC=math.floor,math.max,math.min,math.sqrt,math.abs
G.DIM={half=80,base=70,top=232,head=272,rail=220,chuteX0=34,chuteZ0=34,reach=62,prongL=20}
local D=G.DIM
G.KEY="ofMcClaw"G.SLOTS={{-52,-50},{-10,-54},{30,-46},{-54,-6},{-14,-12},{22,-8},{-46,36},{-8,40}}G.HOME={(D.chuteX0+D.half)/2,(D.chuteZ0+D.half)/2}G.GRAB_R=9
G.SPEED=1.7
G.HOME_SPEED=3.2
G.DROP_SPEED=2.4
G.TIME=15*30
G.HANG=30
G.OPEN,G.SHUT=-0x1500,-0x0500
G.REFILL=10*30
G.TRY_LEAST=2*30
G.WIN_GAP=4*30
G.PRIZES={w={name="Wing Cap",model="E_MODEL_MARIOS_WING_CAP",k=0.55,up=4,give="wing",weight=2},m={name="Metal Cap",model="E_MODEL_MARIOS_METAL_CAP",k=0.55,up=4,give="metal",weight=2},u={name="1-Up Mushroom",model="E_MODEL_1UP",k=0.5,up=16,give="life",weight=3,sprite=true},s={name="Koopa Shell",model="E_MODEL_KOOPA_SHELL",k=0.32,up=3,obj="id_bhvKoopaShell",weight=2},h={name="Heart",model="E_MODEL_HEART",k=0.28,up=10,obj="id_bhvRecoveryHeart",weight=2},c={name="Coin bag",model="E_MODEL_YELLOW_COIN",k=0.32,up=2,coins=5,weight=3,sprite=true,spin=true},}G.ORDER={"w","m","u","s","h","c"}G.SOUNDS={move={file="sound/of_cm_whir.ogg",gain=0.5,fallback="SOUND_MENU_CHANGE_SELECT"},drop={file="sound/of_cm_drop.ogg",gain=0.8,fallback="SOUND_ACTION_SPIN"},grab={file="sound/of_cm_grab.ogg",gain=0.9,fallback="SOUND_ACTION_BOUNCE_OFF_OBJECT"},chute={file="sound/of_cm_chute.ogg",gain=0.9,fallback="SOUND_GENERAL_BOX_LANDING"},win={file="sound/of_cm_win.ogg",gain=1.0,fallback="SOUND_GENERAL_COLLECT_1UP"},miss={file="sound/of_cm_miss.ogg",gain=0.7,fallback="SOUND_MENU_CAMERA_BUZZ"},}G.SOUND_NAMES={"move","drop","grab","chute","win","miss"}
local function P(n)
local row=J.SPOTS[n]if row==nil or row.kind~="claw"then return nil end
return tonumber(string.match(row.key,"%d+"))end
G.claw_index=P
function G.pit(k)
local text=gGlobalSyncTable[G.KEY]
local n=#G.SLOTS
if type(text)~="string"or k==nil then return string.rep("-",n)end
local s=string.sub(text,(k-1)*n+1,k*n)if#s<n then s=s..string.rep("-",n-#s)end
return s
end
local function av()return{phase="move",x=0,z=0,y=0,open=1,timer=G.TIME,slot=nil,code=nil,t=0,heard={},prizes=0,tries=0}end
local function U()return D.rail-14 end
local function ag()return D.base+G.HANG end
local function ab(a2,name)a2.heard[name]=true end
function G.frame(T,k,ax)T.t=T.t+1
local ay=OF.util.has_flag(ax.pressed,A_BUTTON or 0x8000)if T.phase=="move"then
T.y=U()
local sx,sy=ax.stickX/64,ax.stickY/64
if aC(sx)>0.1 or aC(sy)>0.1 then
if T.t%10==0 then ab(T,"move")end
end
T.x=J.clamp(T.x+sx*G.SPEED,-D.reach,D.reach)T.z=J.clamp(T.z-sy*G.SPEED,-D.reach,D.reach)T.timer=T.timer-1
T.open=1
if ay or T.timer<=0 then
T.phase="down"T.tries=T.tries+1
ab(T,"drop")end
elseif T.phase=="down"then
T.y=T.y-G.DROP_SPEED
if T.y<=ag()then
T.y=ag()T.phase,T.wait="close",12
ab(T,"grab")end
elseif T.phase=="close"then
T.open=aw(0,T.open-0.1)T.wait=T.wait-1
if T.wait<=0 then
local aD=G.pit(k)
local best,bd=nil,G.GRAB_R*G.GRAB_R
for i,at in ipairs(G.SLOTS)do
local c=string.sub(aD,i,i)if c~="-"then
local d=(T.x-at[1])^2+(T.z-at[2])^2
if d<bd then best,bd=i,d end
end
end
T.slot=best
T.code=best~=nil and string.sub(aD,best,best)or nil
T.phase="up"end
elseif T.phase=="up"then
T.y=T.y+G.DROP_SPEED*0.8
if T.y>=U()then T.y,T.phase=U(),"home"end
elseif T.phase=="home"then
local dx,dz=G.HOME[1]-T.x,G.HOME[2]-T.z
local d=aF(dx*dx+dz*dz)if d<=G.HOME_SPEED then
T.x,T.z=G.HOME[1],G.HOME[2]T.phase,T.wait="release",14
else
T.x,T.z=T.x+dx/d*G.HOME_SPEED,T.z+dz/d*G.HOME_SPEED
end
elseif T.phase=="release"then
T.open=min(1,T.open+0.12)T.wait=T.wait-1
if T.wait==8 then
if T.slot~=nil then
ab(T,"chute")T.won=T.slot
T.hide={slot=T.slot,untilT=T.t+90}else
ab(T,"miss")end
end
if T.wait<=0 then
T.phase,T.timer,T.slot,T.code="move",G.TIME,nil,nil
T.fall=nil
end
end
end
local O={key="claw",name="Prize Claw",word="Play",body="of_cm_claw_geo",col="of_cm_claw_col",still_at_rest=true,lights={"of_cm_claw_bulbs_a_geo","of_cm_claw_bulbs_b_geo"},seats={{-10,D.half+46,180}},labelUp=300,sounds=G.SOUNDS,}G.def=O
function O.start(me)me.T=av()me.k=P(me.n)me.sent=0
J.ask("start",0,0)end
function O.stop(me)J.stream("-",0,true)end
function O.frame(m,me,aO)
local al=me.T
al.heard={}
local was=al.phase
G.frame(al,me.k,aO)if al.phase=="down"and was=="move"then J.ask("start",0,0)end
for name in pairs(al.heard)do J.sound(me.sp,name,al.x,D.rail-10,al.z)end
if al.won~=nil then
J.ask("win",al.won,0)al.won=nil
end
local f=J.now()if next(al.heard)~=nil or f%3==0 then
local d=string.format("%s,%.0f,%.0f,%.0f,%.0f,%.0f",string.sub(al.phase,1,1),floor(al.x),floor(al.y),floor(al.z),floor(al.open*100),al.slot or 0)
local aV=OF.util.asks(OF.cabinet,"sound_bits")and OF.cabinet.sound_bits(G.SOUND_NAMES,al.heard)or 0
J.stream(d,aV)end
end
local ah={}
function O.hear(sp,aW,from,d,sn,t)if d=="-"then
ah[sp.n]=nil
J.track_drop("cl"..sp.n)J.track_drop("clo"..sp.n)return
end
local ph,x,y,z,o,aG=string.match(d,"^(%a),(%-?%d+),(%-?%d+),(%-?%d+),(%d+),(%d+)$")if ph==nil then return end
local v=ah[sp.n]or{}ah[sp.n]=v
v.ph,v.tx,v.ty,v.tz,v.open,v.slot=ph,tonumber(x),tonumber(y),tonumber(z),tonumber(o)/100,tonumber(aG)J.track_put("cl"..sp.n,t,v.tx,v.ty,v.tz,0)J.track_put("clo"..sp.n,t,v.open,0,0,0)if(sn or 0)>0 and OF.util.asks(OF.cabinet,"each_sound")then
OF.cabinet.each_sound(G.SOUND_NAMES,sn,function(name)J.sound(sp,name,v.tx,D.rail-10,v.tz)end)end
end
function O.parts(X)
local aL={prizes={},codes={},prongs={}}aL.bridge=J.piece("of_cm_claw_bridge_geo",X.x,X.y,X.z)aL.carriage=J.piece("of_cm_claw_carriage_geo",X.x,X.y,X.z)aL.cable=J.piece("of_cm_cable_geo",X.x,X.y,X.z)aL.hub=J.piece("of_cm_claw_hub_geo",X.x,X.y,X.z)for i=1,3 do aL.prongs[i]=J.piece("of_cm_claw_prong_geo",X.x,X.y,X.z)end
return aL
end
function O.unparts(aM)J.drop(aM.bridge);J.drop(aM.carriage);J.drop(aM.cable);J.drop(aM.hub)for _,o in ipairs(aM.prongs)do J.drop(o)end
for _,o in pairs(aM.prizes)do J.drop(o)end
end
local function ae(code,aH)
local p=G.PRIZES[code]if p==nil then return nil end
local id=_G[p.model]if id==nil then return nil end
local o=J.piece(id,aH.x,aH.y,aH.z,p.k*J.K)if o~=nil and p.sprite then OF.util.optional("obj_set_billboard",nil,o)end
return o
end
function O.draw(R,ao,now)
local k=P(R.n)
local me=J.me()
local x,y,z,open,ai,phase=0,U(),0,1,nil,"m"if me~=nil and me.n==R.n and me.T~=nil then
local aN=me.T
x,y,z,open,ai,phase=aN.x,aN.y,aN.z,aN.open,aN.slot,string.sub(aN.phase,1,1)else
local v=ah[R.n]if v~=nil and J.view(R.n,1)~=nil then
local tx,ty,tz=J.track_at("cl"..R.n)
local to=J.track_at("clo"..R.n)v.x,v.y,v.z=tx or v.tx,ty or v.ty,tz or v.tz
x,y,z,open,ai,phase=v.x,v.y,v.z,to or v.open,(v.slot or 0)>0 and v.slot or nil,v.ph
else
x,z=G.HOME[1],G.HOME[2]end
end
J.place(ao.bridge,R,0,D.rail,z)J.place(ao.carriage,R,x,D.rail,z)
local aP=aw(1,(D.rail-4)-y)J.place(ao.cable,R,x,y,z)if not J.gone(ao.cable)then OF.util.optional("obj_scale_xyz",nil,ao.cable,1/J.K,aP/100/J.K,1/J.K)end
J.place(ao.hub,R,x,y,z)
local aA=G.SHUT+(G.OPEN-G.SHUT)*open
for i,o in ipairs(ao.prongs)do
if J.gone(o)then ao.prongs[i]=J.piece("of_cm_claw_prong_geo",R.x,R.y,R.z)o=ao.prongs[i]end
J.place(o,R,x,y-8,z,(i-1)*0x5555,aA,0)end
local aQ=G.pit(k)for i,at in ipairs(G.SLOTS)do
local c=string.sub(aQ,i,i)if c~=ao.codes[i]then
J.drop(ao.prizes[i])ao.prizes[i]=c~="-"and ae(c,R)or nil
ao.codes[i]=c
end
local o=ao.prizes[i]
local hidden=me~=nil and me.n==R.n and me.T~=nil and me.T.hide~=nil
and me.T.hide.slot==i and me.T.t<me.T.hide.untilT and ai~=i
if hidden and o~=nil then J.hide(o)elseif o~=nil then J.show(o,G.PRIZES[c]~=nil and G.PRIZES[c].k*J.K or 1)end
if o~=nil and not J.gone(o)and not hidden then
local p=G.PRIZES[c]if p.spin then o.oAnimState=floor(now)%8 end
if ai==i and(phase=="u"or phase=="h"or phase=="r"or phase=="c")then
local ap=y-G.HANG+4
if phase=="r"and open>0.4 then ap=D.base-8 end
J.place(o,R,x,ap+p.up,z,floor(now*200)%0x10000)else
J.place(o,R,at[1],D.base+p.up,at[2],(i*0x2345)%0x10000)end
end
end
end
function O.camera(me)
local aR,aU=me.sp,me.T
local px,py,pz=J.to_world(aR,-6,345,D.half+215)
local fx,fy,fz=J.to_world(aR,(aU~=nil and aU.x or 0)*0.35,100,(aU~=nil and aU.z or 0)*0.35-10)return px,py,pz,fx,fy,fz,0.15
end
function O.pose(m,a3,aX)return CHAR_ANIM_IDLE_HEAD_CENTER
end
function O.hud(me)
local H,sw,sh=J.hud_begin()if H==nil then return end
local aq=me.T
local aj=math.ceil(aw(0,aq.timer)/30)
local bottom=J.top(H,{label=OF.lang.t("Tries"),score=aq.tries},{label=OF.lang.t("Prizes"),score=me.prizes or 0},aq.phase=="move"and OF.lang.fill("@ s",tostring(aj))or OF.lang.t("Claw"),(aq.phase=="move"and aj<=5)and"warn"or"gold")
local aa,ak=nil,"ink"if me.won~=nil and J.now()-me.won.at<120 then
aa,ak=OF.lang.fill("You won: @",me.won.name),"gold"elseif aq.phase=="move"then
local aS=G.pit(me.k)for i,at in ipairs(G.SLOTS)do
local c=string.sub(aS,i,i)if c~="-"and(aq.x-at[1])^2+(aq.z-at[2])^2<(G.GRAB_R*1.6)^2 then
aa=OF.lang.fill("Over the @",G.PRIZES[c].name)end
end
aa=aa or OF.lang.t("Move the claw over a prize, A drops it")elseif aq.phase=="up"or aq.phase=="home"then
aa=aq.slot~=nil and OF.lang.fill("Holding the @",G.PRIZES[aq.code or"c"].name)or OF.lang.t("Nothing this time")ak=aq.slot~=nil and"gold"or"mute"end
J.line(H,sw,bottom+10,aa,ak=="gold"and"gold"or"accent",ak)
local counts,lines={},{}
local aE=G.pit(me.k)for i=1,#aE do
local c=string.sub(aE,i,i)if c~="-"then counts[c]=(counts[c]or 0)+1 end
end
for _,c in ipairs(G.ORDER)do
if counts[c]then lines[#lines+1]={OF.lang.fill("@ x@",G.PRIZES[c].name,tostring(counts[c]))}end
end
lines[#lines+1]={OF.lang.t("A fixed grip: aim, and it holds"),"mute"}J.card(H,sw,sh,OF.lang.t("In this case"),lines)if aq.phase=="move"and OF.util.asks(H,"labelled_bar")then
H.labelled_bar(floor(sw/2-110),floor(sh*0.82),220,aq.timer/G.TIME,aj<=5 and"warn"or"accent",
OF.lang.t("Time"),{h=8,figure=OF.lang.fill("@ s",tostring(aj))})end
H.hints({{"move",OF.lang.t("Move")},{"jump",OF.lang.t("Drop")},{"use",OF.lang.t("Step off")}})end
function O.watch(a4,aB)
local li=aB[1]if li==nil then return end
local H,aY,aZ=J.hud_begin()if H==nil then return end
local np=gNetworkPlayers[li]J.watch_plate(H,aY,aZ,np~=nil and np.name or"?",OF.lang.t("Prize Claw"))end
local N={pits=nil,refill={},tryAt={},wonAt={},dirty=false}G.Hs=N
local function am(code)
local p=G.PRIZES[code]if p==nil or p.give==nil then return false end
local PU=OF.powerups
if not OF.util.asks(PU,"lock_key")or not OF.util.asks(OF.perms,"lock_says")then return false end
local ok,aI=pcall(OF.perms.lock_says,PU.lock_key(p.give))return ok and aI~=nil
end
G.locked=am
function G.draw_prize()
local total,ad=0,{}for _,c in ipairs(G.ORDER)do
if not am(c)then
total=total+G.PRIZES[c].weight
ad[#ad+1]=c
end
end
if total<=0 then return"c"end
local r=math.random()*total
for _,c in ipairs(ad)do
r=r-G.PRIZES[c].weight
if r<=0 then return c end
end
return ad[#ad]end
function O.host_frame()
local f=J.now()
local n=#G.SLOTS
if N.pits==nil then
N.pits={}for k=1,16 do
local t={}for i=1,n do t[i]=G.draw_prize()end
N.pits[k]=t
end
N.dirty=true
end
for key,at in pairs(N.refill)do
if f>=at then
local k,i=floor(key/16),key%16
if N.pits[k]~=nil and N.pits[k][i]=="-"then
N.pits[k][i]=G.draw_prize()N.dirty=true
end
N.refill[key]=nil
end
end
if N.dirty then
N.dirty=false
local parts={}for k=1,16 do parts[k]=table.concat(N.pits[k])end
OF.util.publish(G.KEY,table.concat(parts))end
end
function G.hand_over(g,a_,code)
local p=G.PRIZES[code]if p==nil then return false end
if p.give~=nil and OF.util.asks(OF.powerups,"give")then
local ok,aJ=pcall(OF.powerups.give,g,p.give)return ok and aJ~=false
end
if p.coins~=nil then
J.pay(a_,p.coins)return true
end
return true
end
function O.host_ask(g,a0,n,a1,az,a,b)
local k=P(n)if k==nil or N.pits==nil then return false end
local f=J.now()if az=="start"then
N.tryAt[g]=f
return true
end
if az~="win"then return false end
local i=floor(a)
local code=N.pits[k][i]if code==nil or code=="-"then return false end
if N.tryAt[g]==nil or f-N.tryAt[g]<G.TRY_LEAST then return false end
if N.wonAt[g]~=nil and f-N.wonAt[g]<G.WIN_GAP then return false end
N.tryAt[g],N.wonAt[g]=nil,f
N.pits[k][i]="-"N.refill[k*16+i]=f+G.REFILL
N.dirty=true
G.hand_over(g,a0,code)J.tell(g,n,"won",i,0,code)return true
end
function O.tell(n,aK,a,b,c)if aK~="won"then return end
local me=J.me()
local p=G.PRIZES[c or""]if p==nil then return end
if me~=nil and me.n==n then
me.prizes=(me.prizes or 0)+1
me.won={name=p.name,at=J.now()}J.sound(me.sp,"win",0,60,D.half)end
local aT=J.spot(n)if p.obj~=nil and aT~=nil and type(spawn_sync_object)=="function"then
local bhv,model=_G[p.obj],_G[p.model]if bhv~=nil and model~=nil then
local x,y,z=J.to_world(aT,G.HOME[1],40,D.half+70)pcall(spawn_sync_object,bhv,model,x,y,z,G.no_setup)end
end
end
J.register_kind(O)
function G.ready()return true
end
