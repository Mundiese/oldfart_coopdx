OF=OF or{}
OF.quickchat=OF.quickchat or{}
local G=OF.quickchat
G.BUTTON=X_BUTTON or 0x0040
G.PACKET="ofQuickCall"G.LINES={{key="traitor",text="@ is a traitor!",aim="player",tone="bad"},{key="suspect",text="@ is suspicious",aim="player",tone="warn"},{key="with",text="I'm with @",aim="player",tone="info"},{key="innocent",text="@ is innocent",aim="player",tone="good"},{key="help",text="Help!",aim=nil,tone="bad"},{key="body",text="Check this body",aim="body",tone="warn"},{key="yes",text="Yes",aim=nil,tone="good"},{key="no",text="No",aim=nil,tone="bad"},}G.WHEEL_WORDS={"Traitor!","Suspicious","With them","Innocent","Help!","Check body","Yes","No"}G.GAP=40
G.BURST=4
G.WINDOW=10*30
G.HEARD_GAP=30
G.SHOWN_FRAMES=3*30
G.AIM_RANGE=4000
G.AIM_COS=0.978
G.STICK_DEAD=40
G.LABEL_NEAR=1500
G.SIDE_BUTTON=L_JPAD or 0x0200
G.SIDE_BUTTON_NAME="D-pad left"G.TAP_FRAMES=9
G.SIDE_LINES={{key="attack",text="Attack!",tone="bad"},{key="defend",text="Defend!",tone="info"},{key="help",text="Help!",tone="bad"},{key="omw",text="On my way",tone="good"},{key="wait",text="Wait",tone="warn"},{key="nice",text="Nice!",tone="good"},}G.SIDE_WORDS={"Attack!","Defend!","Help!","On my way","Wait","Nice!"}G.PING_PACKET="ofPing"G.PING_LIFE=6*30
G.PING_GAP=12
G.PING_BURST=3
G.PING_WINDOW=4*30
G.PING_HEARD_GAP=10
G.PING_RANGE=8000
G.PING_COS=0.985
G.PING_NEAR=900
G.PING_RING=90
G.PING_PLACE,G.PING_OBJECTIVE,G.PING_MATE,G.PING_ENEMY=1,2,3,4
local S={open=false,choice=nil,target=nil,sent={},heard={},shown={}}G.state=S
local al={pings={},sent={},heard={},count=0}G.pingState=al
local function J()return OF.util.optional("get_global_timer",0)or 0
end
function G.may()
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.ACTIVE then return false end
local bo=modes.current()if bo==nil or bo.quickChat~=true then return false end
local role=modes.role(0)if role==nil or role==""or role=="out"or role==modes.WAITING then return false end
return OF.util.can_play(0)end
function G.may_speak(aC)
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.ACTIVE then return false end
local bp=modes.current()if bp==nil or bp.quickChat~=true then return false end
local role=modes.role(aC)return role~=nil and role~=""and role~="out"and role~=modes.WAITING
end
function G.side_round()
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.ACTIVE then return false end
local bq=modes.current()if bq==nil or bq.quickChat==true then return false end
return OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()==true
end
function G.side_may_speak(P)if not G.side_round()then return false end
local modes=OF.gamemodes
local role=modes.role(P)if role==nil or role==""or role=="out"or role==modes.WAITING then return false end
if OF.teams.of(P)==OF.teams.NONE then return false end
if OF.util.asks(OF.jail,"is_jailed")and OF.jail.is_jailed(P)then return false end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(P)then return false end
return true
end
function G.side_yields()
local aY=OF.util.asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
if aY==nil or type(aY.comms_yields)~="function"then return false end
local ok,yes=pcall(aY.comms_yields)return ok and yes==true
end
function G.side_hold_taken()
local aZ=OF.util.asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
if aZ==nil or type(aZ.comms_hold)~="function"then return false end
local ok,yes=pcall(aZ.comms_hold)return ok and yes==true
end
G.CARD_WORD="Tap: ping for your side - hold: quick chat"
function G.card_line(mode)if mode==nil or mode.quickChat==true or mode.commsOff==true then return nil end
if not(OF.util.asks(OF.teams,"in_play")and OF.teams.in_play()==true)then return nil end
return{"watch",G.CARD_WORD}end
function G.side_may()if not G.side_may_speak(0)then return false end
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then return false end
if G.side_yields()then return false end
return OF.util.can_play(0)==true
end
function G.aimed()if not OF.util.asks(OF.util,"view_axis")then return nil end
local bE,bJ,bK,dx,dy,dz=OF.util.view_axis()if bE==nil then return nil end
local best,ap,az=nil,nil,G.AIM_COS
local function aq(x,y,z,kind,gi)
local tx,ty,tz=x-bE,y-bJ,z-bK
local a_=math.sqrt(tx*tx+ty*ty+tz*tz)if a_<1 or a_>G.AIM_RANGE then return end
local br=(tx*dx+ty*dy+tz*dz)/a_
if br>az then best,ap,az=gi,kind,br end
end
for _,entry in ipairs(OF.util.connected_players())do
local bw=entry.localIndex
local m=gMarioStates[bw]if bw~=0 and entry.np~=nil and m~=nil and m.pos~=nil and G.may_speak(bw)then
aq(m.pos.x,m.pos.y+100,m.pos.z,"player",entry.np.globalIndex)end
end
if OF.util.asks(OF.corpse,"round_bodies")then
for _,o in ipairs(OF.corpse.round_bodies())do
aq(o.oPosX,o.oPosY+40,o.oPosZ,"body",OF.corpse.owner_of(o))end
end
return ap,best
end
function G.sector(a0,a1,n)
local x,y=a0 or 0,a1 or 0
if(x*x+y*y)<G.STICK_DEAD*G.STICK_DEAD then return nil end
n=n or#G.LINES
local bj=math.atan(x,y)
local aN=2*math.pi/n
local index=math.floor((bj+aN/2)/aN)%n
return index+1
end
local function N(ay)
local bF=OF.util.local_from_global(tonumber(ay)or-1)
local np=bF~=nil and gNetworkPlayers[bF]or nil
if np==nil then return nil end
return OF.util.name_safe(np.name)end
function G.sentence(k,target)
local line=G.LINES[k]if line==nil then return nil end
if line.aim=="player"then
local who=N(target)if who==nil then return nil end
return OF.lang.fill(line.text,who)end
return OF.lang.t(line.text)end
function G.hear(data)if type(data)~="table"then return false end
local g=tonumber(data.g)
local k=tonumber(data.k)
local aD=tonumber(data.s)==1
local lines=aD and G.SIDE_LINES or G.LINES
if g==nil or k==nil or lines[k]==nil then return false end
local aI=OF.util.local_from_global(g)if aI==nil then return false end
if aD then
if not G.side_may_speak(aI)or(aI~=0 and not OF.teams.same(aI,0))then return false end
elseif not G.may_speak(aI)then
return false
end
local now=J()
local aJ=S.heard[g]if aJ~=nil and now>=aJ and now-aJ<G.HEARD_GAP then return false end
S.heard[g]=now
local text=aD and OF.lang.t(lines[k].text)or G.sentence(k,data.t)if text==nil then return false end
local who=N(g)or"?"
local line=lines[k]
local r,gg,b=230,230,230
if OF.util.asks(OF.hud,"colour")then r,gg,b=OF.hud.colour(line.tone)end
OF.util.chat(who..": "..text,(line.tone=="bad"or line.tone=="warn")and"warn"or"info",{bare=true})table.insert(S.shown,{li=aI,g=g,text=text,at=now,r=r,gg=gg,b=b})if not aD and line.aim=="body"and OF.util.asks(OF.turncoat,"body_called")then OF.turncoat.body_called(data.t,aI)end
while#S.shown>16 do table.remove(S.shown,1)end
return true
end
function G.relay(data,aF)if not OF.util.is_host()then return end
for _,entry in ipairs(OF.util.connected_players())do
local bx=entry.localIndex
if bx~=0 and(aF==nil or bx~=aF)then
OF.util.send_to_player(bx,{ofp=G.PACKET,g=data.g,k=data.k,t=data.t,b=data.b,r=data.r})end
end
end
local X={}
function G.pass_side(data,bG,a2,fields)if not OF.util.is_host()then return false end
local aU=OF.util.local_from_global(tonumber(data.g)or-1)if aU==nil or not G.side_may_speak(aU)then return false end
local key=tostring(data.ofp)..":"..tostring(data.g)
local now=J()
local aK=X[key]if aK~=nil and now>=aK and now-aK<bG then return false end
X[key]=now
if aU==0 or OF.teams.same(aU,0)then a2(data)end
for _,entry in ipairs(OF.util.connected_players())do
local to=entry.localIndex
if to~=0 and to~=aU and OF.teams.same(to,aU)then
local out={ofp=data.ofp,r=data.r}for _,name in ipairs(fields)do out[name]=data[name]end
OF.util.send_to_player(to,out)end
end
return true
end
local ag={"g","k","t","b","s"}
function G.receive(data)if OF.util.is_host()then
if not OF.util.asks(OF.pass,"owner")then return false end
local g=OF.pass.owner(data.pk)if g==nil then return false end
data.g=g
if tonumber(data.s)==1 then return G.pass_side(data,G.HEARD_GAP,G.hear,ag)end
if not G.hear(data)then return false end
G.relay(data,OF.util.local_from_global(g))return true
end
if not OF.util.from_host_effect(data)then return false end
return G.hear(data)end
OF.packet_kind(G.PACKET,{round=true,fields={g="gi",k="int",t="int",b="int?",s="int?"}},G.receive)
local function ah(list,bH,bk,a3)
local now=J()
local keep=0
for i=1,#list do
local at=list[i]if now>=at and now-at<a3 then keep=keep+1;list[keep]=at end
end
for i=#list,keep+1,-1 do list[i]=nil end
if keep>0 and now-list[keep]<bH then return false,"Too fast."end
if keep>=bk then return false,"Too many - wait a moment."end
list[keep+1]=now
return true
end
function G.send_side(k)if G.SIDE_LINES[k]==nil then return false end
if not G.side_may()then return false,"Not now."end
local ok,why=ah(S.sent,G.GAP,G.BURST,G.WINDOW)if not ok then return false,why end
local me=gNetworkPlayers[0]if me==nil then return false end
local data=OF.packet_stamp({ofp=G.PACKET,g=me.globalIndex,k=k,t=-1,s=1})S.heard[me.globalIndex]=nil
G.hear(data)if OF.util.is_host()then
G.pass_side(data,0,function()end,ag)else
OF.util.send_to_host(data)end
return true
end
local function R()return not OF.util.asks(OF.markers,"players_marked")or OF.markers.players_marked()~=false
end
function G.ping_aim()if not OF.util.asks(OF.util,"view_axis")then return nil,"Nothing to ping there."end
local ex,ey,ez,dx,dy,dz=OF.util.view_axis()if ex==nil then return nil,"Nothing to ping there."end
local T,aO,ao,aP,aQ,aA=nil,0,0,0,-1,G.PING_COS
local function av(x,y,z,kind,bL)
local bz,bA,bB=x-ex,y-ey,z-ez
local a4=math.sqrt(bz*bz+bA*bA+bB*bB)if a4<1 or a4>G.PING_RANGE then return false end
local bs=(bz*dx+bA*dy+bB*dz)/a4
if bs<=aA then return false end
if kind==G.PING_ENEMY and OF.util.asks(OF.markers,"clear_line")and not OF.markers.clear_line(ex,ey,ez,x,y,z)then
return false
end
T,aO,ao,aP,aQ,aA=kind,x,y,z,bL,bs
return true
end
if R()then
for _,entry in ipairs(OF.util.connected_players())do
local a5=entry.localIndex
local m=gMarioStates[a5]if a5~=0 and entry.np~=nil and m~=nil and m.pos~=nil and OF.groups.beside(a5)and G.side_may_speak(a5)then
local kind=OF.teams.same(a5,0)and G.PING_MATE or G.PING_ENEMY
av(m.pos.x,m.pos.y+100,m.pos.z,kind,entry.np.globalIndex)end
end
end
if T==nil and OF.util.asks(OF.markers,"targets")then
for _,t in ipairs(OF.markers.targets(0,true))do
local p=t.pos
if t.player==nil and type(p)=="table"and p.x~=nil then
av(p.x,(p.y or 0)+60,p.z,G.PING_OBJECTIVE,-1)end
end
if T==G.PING_OBJECTIVE then ao=ao-60 end
end
if T~=nil then return T,aO,ao,aP,aQ end
local aB=OF.util.optional("collision_find_surface_on_ray",nil,ex,ey,ez,dx*G.PING_RANGE,dy*G.PING_RANGE,dz*G.PING_RANGE)if aB==nil or aB.surface==nil or aB.hitPos==nil then return nil,"Nothing to ping there."end
return G.PING_PLACE,aB.hitPos.x,aB.hitPos.y,aB.hitPos.z,-1
end
function G.objective_label(x,y,z)
local best,aR=nil,G.PING_NEAR*G.PING_NEAR
if OF.util.asks(OF.markers,"targets")then
for _,t in ipairs(OF.markers.targets(0,true))do
local p=t.pos
if t.player==nil and type(p)=="table"and p.x~=nil and type(t.label)=="string"then
local d=(p.x-x)^2+((p.y or 0)-y)^2+(p.z-z)^2
if d<aR then best,aR=t.label,d end
end
end
end
return best
end
function G.ping_hear(data)if type(data)~="table"then return false end
local g,k=tonumber(data.g),tonumber(data.k)
local x,y,z=tonumber(data.x),tonumber(data.y),tonumber(data.z)if g==nil or k==nil or k<G.PING_PLACE or k>G.PING_ENEMY or x==nil or y==nil or z==nil then
return false
end
local li=OF.util.local_from_global(g)if li==nil or not G.side_may_speak(li)then return false end
if li~=0 and not OF.teams.same(li,0)then return false end
local now=J()
local aL=al.heard[g]if aL~=nil and now>=aL and now-aL<G.PING_HEARD_GAP then return false end
local target=nil
if k==G.PING_MATE or k==G.PING_ENEMY then
if not R()then return false end
target=OF.util.local_from_global(tonumber(data.t)or-1)if target==nil or target==li then return false end
if(k==G.PING_MATE)~=OF.teams.same(target,li)then return false end
end
al.heard[g]=now
local who=N(g)or"?"
local label,aw
if k==G.PING_MATE then
label,aw=OF.lang.fill("@: with @",who,N(data.t)or"?"),"info"elseif k==G.PING_ENEMY then
label,aw=OF.lang.fill("@: enemy!",who),"bad"elseif k==G.PING_OBJECTIVE then
local what=G.objective_label(x,y,z)label=what~=nil and OF.lang.fill("@: @",who,OF.lang.t(what))or OF.lang.fill("@: look here",who)aw="warn"else
label=OF.lang.fill("@: go here",who)
local r,bI,b=255,255,255
if OF.util.asks(OF.teams,"color_of")then r,bI,b=OF.teams.color_of(li)end
aw={r,bI,b}end
local O=al.pings[g]if O==nil then
O={pos={}}al.pings[g]=O
al.count=al.count+1
end
O.g,O.li,O.k,O.at=g,li,k,now
O.pos.x,O.pos.y,O.pos.z=x,y,z
O.target={id="ping:"..g..":"..now,label=label,tone=aw,priority=85,compass="offscreen",occlude=false,player=k==G.PING_MATE and target or nil,pos=k~=G.PING_MATE and O.pos or nil,lift=k==G.PING_ENEMY and 120 or nil,ring=k==G.PING_PLACE and{radius=G.PING_RING}or nil,urgent=k==G.PING_ENEMY,}return true
end
local ai={"g","k","x","y","z","t"}
function G.ping_receive(data)if OF.util.is_host()then
if not OF.util.asks(OF.pass,"owner")then return false end
local g=OF.pass.owner(data.pk)if g==nil then return false end
data.g=g
return G.pass_side(data,G.PING_HEARD_GAP,G.ping_hear,ai)end
if not OF.util.from_host_effect(data)then return false end
return G.ping_hear(data)end
OF.packet_kind(G.PING_PACKET,{round=true,fields={g="gi",k="int",x="int",y="int",z="int",t="int"}},G.ping_receive)
function G.ping_place()if not G.side_may()then return false,"Not now."end
local kind,x,y,z,bM=G.ping_aim()if kind==nil then return false,x end
local ok,why=ah(al.sent,G.PING_GAP,G.PING_BURST,G.PING_WINDOW)if not ok then return false,why end
local me=gNetworkPlayers[0]if me==nil then return false end
local data=OF.packet_stamp({ofp=G.PING_PACKET,g=me.globalIndex,k=kind,x=math.floor(x+0.5),y=math.floor(y+0.5),z=math.floor(z+0.5),t=bM or-1})al.heard[me.globalIndex]=nil
G.ping_hear(data)if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui("wheel_tick",OF.sounds.MOVE)end
if OF.util.is_host()then
G.pass_side(data,0,function()end,ai)else
OF.util.send_to_host(data)end
return true
end
function G.ping_tick()if al.count==0 then return 0 end
local now=J()for g,aM in pairs(al.pings)do
local bt=now-aM.at
if bt<0 or bt>G.PING_LIFE or OF.util.local_from_global(g)~=aM.li
or not G.side_may_speak(aM.li)then
al.pings[g]=nil
al.count=al.count-1
end
end
return al.count
end
function G.ping_targets(list)if al.count==0 then return list end
for _,bC in pairs(al.pings)do list[#list+1]=bC.target end
return list
end
function G.draw_map(aG,cx,cy,bN)if al.count==0 or djui_hud_render_line==nil then return false end
local now=J()for _,ak in pairs(al.pings)do
local x,z=ak.pos.x,ak.pos.z
if ak.k==G.PING_MATE then
local m=gMarioStates[ak.target.player or-1]if m~=nil and m.pos~=nil then x,z=m.pos.x,m.pos.z end
end
local sx,sy=aG(x,z)
local a6,a7=sx-cx,sy-cy
local l=math.sqrt(a6*a6+a7*a7)if l>bN-7 and l>0.01 then sx,sy=cx+a6/l*(bN-7),cy+a7/l*(bN-7)end
local a8=now-ak.at
local a9=math.min(1,(G.PING_LIFE-a8)/30)
local size=5+(a8<20 and(20-a8)*0.25 or 0)
local ax=ak.target.tone
local r,g,b=255,255,255
if type(ax)=="table"then r,g,b=ax[1],ax[2],ax[3]elseif OF.util.asks(OF.hud,"colour")then r,g,b=OF.hud.colour(ax)end
djui_hud_set_color(20,20,24,200*a9)djui_hud_render_line(sx,sy-size-1.5,sx+size+1.5,sy,4)djui_hud_render_line(sx+size+1.5,sy,sx,sy+size+1.5,4)djui_hud_render_line(sx,sy+size+1.5,sx-size-1.5,sy,4)djui_hud_render_line(sx-size-1.5,sy,sx,sy-size-1.5,4)djui_hud_set_color(r,g,b,255*a9)djui_hud_render_line(sx,sy-size,sx+size,sy,2)djui_hud_render_line(sx+size,sy,sx,sy+size,2)djui_hud_render_line(sx,sy+size,sx-size,sy,2)djui_hud_render_line(sx-size,sy,sx,sy-size,2)end
djui_hud_set_rotation(0,0,0)return true
end
function G.ping_forget()for g in pairs(al.pings)do al.pings[g]=nil end
for g in pairs(al.heard)do al.heard[g]=nil end
for g in pairs(X)do X[g]=nil end
al.sent,al.count={},0
return true
end
function G.send(k,kind,target)
local line=G.LINES[k]if line==nil then return false end
if not G.may()then return false,"Not now."end
if line.aim=="player"and(kind~="player"or target==nil)then
return false,"Look at somebody first."end
if line.aim=="body"and(kind~="body"or target==nil)then
return false,"Look at a body first."end
local now=J()
local keep={}for _,at in ipairs(S.sent)do
if now>=at and now-at<G.WINDOW then keep[#keep+1]=at end
end
S.sent=keep
if#keep>0 and now-keep[#keep]<G.GAP then return false,"Too fast."end
if#keep>=G.BURST then return false,"Too many - wait a moment."end
keep[#keep+1]=now
local me=gNetworkPlayers[0]if me==nil then return false end
local data=OF.packet_stamp({ofp=G.PACKET,g=me.globalIndex,k=k,t=tonumber(target)or-1,b=kind=="body"and 1 or 0})S.heard[me.globalIndex]=nil
G.hear(data)if OF.util.is_host()then
G.relay(data,nil)else
OF.util.send_to_host(data)end
return true
end
G.TEAM_LINES={{text="I'll take @",aim="player",tone="bad"},{text="Go now",tone="bad"},{text="Wait",tone="warn"},{text="Trap ready",tone="warn"},{text="Body here - hide it",tone="warn"},{text="Detective: @",aim="player",tone="info"},{text="Cover me",tone="info"},{text="Retreat",tone="good"},}G.TEAM_WORDS={"I'll take","Go now","Wait","Trap ready","Hide body","Detective","Cover me","Retreat"}
function G.team_may()
local ba=OF.util.asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
if ba==nil or type(ba.team_wheel)~="function"then return false end
local ok,yes=pcall(ba.team_wheel)return ok and yes==true
end
function G.send_team(k,kind,target)
local line=G.TEAM_LINES[k]if line==nil or not G.team_may()then return false,"Not now."end
local text=OF.lang.t(line.text)if line.aim=="player"then
if kind~="player"or target==nil then return false,"Look at somebody first."end
local who=N(target)if who==nil then return false,"Look at somebody first."end
text=OF.lang.fill(line.text,who)end
local bu=OF.gamemodes.current()if type(bu.team_line)~="function"then return false end
return bu.team_line(text)end
G.MOUSE_DEAD=12
G.MOUSE_MOST=60
local aa=nil
function G.hold_view(on)
local fp=gFirstPersonCamera
if on then
if aa~=nil or fp==nil then return false end
aa=true
OF.util.look_hold("quickchat",true,true)return true
end
if aa==nil then return false end
OF.util.look_free("quickchat")aa=nil
return true
end
function G.mouse_sector(dx,dy)S.mx=OF.util.clamp((S.mx or 0)+(tonumber(dx)or 0),-G.MOUSE_MOST,G.MOUSE_MOST)S.my=OF.util.clamp((S.my or 0)+(tonumber(dy)or 0),-G.MOUSE_MOST,G.MOUSE_MOST)if S.mx*S.mx+S.my*S.my<G.MOUSE_DEAD*G.MOUSE_DEAD then return nil end
local bl=math.atan(S.mx,-S.my)
local n=S.side and#G.SIDE_LINES or(S.team and#G.TEAM_LINES or#G.LINES)
local aS=2*math.pi/n
return math.floor((bl+aS/2)/aS)%n+1
end
local ab
local function am(m)if m==nil or m.playerIndex~=0 or m.controller==nil then return end
local bb=OF.util.menu_has_screen()or(OF.util.asks(OF.input,"blocked")and OF.input.blocked())G.ping_tick()if not bb and G.side_may()then return ab(m)end
if S.side or S.sideAt~=nil then
S.open,S.choice,S.side,S.sideAt,S.heldByRound=false,nil,false,nil,nil
G.hold_view(false)end
if not G.side_round()and(al.count>0 or#S.shown>0)and not G.may()then
G.ping_forget()S.shown={}end
if bb or not G.may()then
S.open,S.choice,S.team=false,nil,false
G.hold_view(false)return
end
local bd=OF.util.has_flag(m.controller.buttonDown or 0,G.BUTTON)if bd and not S.open then
S.open,S.choice,S.mx,S.my=true,nil,0,0
S.team=OF.util.has_flag(m.controller.buttonDown or 0,Z_TRIG or 0x2000)and G.team_may()S.kind,S.target=G.aimed()G.hold_view(true)end
if not S.open then return end
if bd then
local n=S.team and#G.TEAM_LINES or#G.LINES
local ad=G.sector(m.controller.stickX,m.controller.stickY,n)
local dx=tonumber(OF.util.optional("djui_hud_get_raw_mouse_x",0))or 0
local dy=tonumber(OF.util.optional("djui_hud_get_raw_mouse_y",0))or 0
if dx~=0 or dy~=0 or ad==nil then
local aV=G.mouse_sector(dx,dy)if ad==nil then ad=aV end
end
if ad~=nil and ad~=S.choice and OF.util.asks(OF.sounds,"ui")then
OF.sounds.ui("wheel_tick",OF.sounds.MOVE)end
if ad~=nil then S.choice=ad end
if OF.util.asks(OF.input,"claim")then OF.input.claim(m,{G.BUTTON},true)end
return
end
S.open=false
G.hold_view(false)if S.choice~=nil then
local ok,why
if S.team then ok,why=G.send_team(S.choice,S.kind,S.target)else ok,why=G.send(S.choice,S.kind,S.target)end
if not ok and why~=nil and OF.util.asks(OF.notify,"show")then
OF.notify.show(why,"bad",2)end
end
S.choice,S.team=nil,false
end
G.pad_frame=am
ab=function(m)
local c=m.controller
local now=J()
local bf=OF.util.has_flag(c.buttonDown or 0,G.SIDE_BUTTON)if S.sideAt==nil then
if not(bf and OF.util.has_flag(c.buttonPressed or 0,G.SIDE_BUTTON))then return end
S.sideAt,S.open,S.side,S.choice=now,false,true,nil
end
if bf then
if OF.util.asks(OF.input,"take")then OF.input.take(m,G.SIDE_BUTTON)end
if not S.open and not S.heldByRound and now-S.sideAt>=G.TAP_FRAMES then
if G.side_hold_taken()then
S.heldByRound=true
else
S.open,S.choice,S.mx,S.my,S.team,S.kind,S.target=true,nil,0,0,false,nil,nil
G.hold_view(true)end
end
if not S.open then return end
local n=#G.SIDE_LINES
local aT=G.sector(c.extStickX,c.extStickY,n)
local U=aT or G.sector(c.stickX,c.stickY,n)
local dx=tonumber(OF.util.optional("djui_hud_get_raw_mouse_x",0))or 0
local dy=tonumber(OF.util.optional("djui_hud_get_raw_mouse_y",0))or 0
if dx~=0 or dy~=0 or U==nil then
local aW=G.mouse_sector(dx,dy)if U==nil then U=aW end
end
if U~=nil and U~=S.choice and OF.util.asks(OF.sounds,"ui")then
OF.sounds.ui("wheel_tick",OF.sounds.MOVE)end
if U~=nil then S.choice=U end
if aT~=nil then
if OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
elseif OF.util.asks(OF.input,"claim")then
OF.input.claim(m,{G.SIDE_BUTTON},U~=nil)end
return
end
local aX,choice,aH=S.open,S.choice,S.heldByRound
S.open,S.choice,S.side,S.sideAt,S.heldByRound=false,nil,false,nil,nil
G.hold_view(false)
local ok,why=true,nil
if aH then
return
elseif aX then
if choice~=nil then ok,why=G.send_side(choice)end
else
ok,why=G.ping_place()end
if not ok and why~=nil and OF.util.asks(OF.notify,"show")then OF.notify.show(why,"bad",2)end
end
G.side_frame=ab
hook_event(HOOK_BEFORE_MARIO_UPDATE,am,{seat=OF.LOCAL_MARIO,pad=true})
function G.render_cut()
local H=OF.edgehud
local lines=S.side and G.SIDE_LINES or(S.team and G.TEAM_LINES or G.LINES)
local aE=S.side and G.SIDE_WORDS or(S.team and G.TEAM_WORDS or G.WHEEL_WORDS)
local WS=H.wheel_reset(#lines)for k,line in ipairs(lines)do
local word=OF.lang.t(aE[k])WS.names[k]=word
WS.glyphs[k]=string.upper(string.sub(word,1,1))WS.dim[k]=not(line.aim==nil or line.aim==S.kind)WS.lit[k]=S.choice==k and 1 or 0
end
local ae=OF.lang.t("Look at somebody to name them")if S.kind=="player"then
ae=N(S.target)or ae
elseif S.kind=="body"then
ae=OF.lang.t("a body")end
local named=S.kind=="player"and N(S.target)or nil
WS.kicker=(S.side and OF.lang.t("Your side only"))or(S.team and OF.lang.t("Traitors only")or(named~=nil and OF.lang.fill("To @",OF.util.plain(named)))or OF.lang.t("Quick chat"))WS.title=S.choice~=nil and aE[S.choice]~=nil and(OF.lang.t(aE[S.choice]))or OF.lang.t("Aim at a line")WS.sub=S.side and OF.lang.t("Let go to say it")or OF.util.plain(ae)WS.sel,WS.fade,WS.open,WS.wash=S.choice,1,1,false
return H.wheel(WS)end
local aj={x=0,y=0,z=0}
local function bg()
local bh=OF.hud
if bh==nil or type(bh.plate)~="function"or bh.blocked()then return end
local now=J()for at=#S.shown,1,-1 do
local e=S.shown[at]
local bi=now-e.at
if bi<0 or bi>G.SHOWN_FRAMES then
table.remove(S.shown,at)else
local m=gMarioStates[e.li]if m~=nil and m.pos~=nil and e.li~=0 and OF.util.asks(OF.util,"world_screen")then
local x,y,z=m.pos.x,m.pos.y+260,m.pos.z
if OF.util.asks(OF.tags,"head_point")then
local hx,hy,hz=OF.tags.head_point(m)if hx~=nil then x,y,z=hx,hy+60,hz end
end
local mm=gMarioStates[0]
local near=mm~=nil and mm.pos~=nil
and(m.pos.x-mm.pos.x)^2+(m.pos.y-mm.pos.y)^2+(m.pos.z-mm.pos.z)^2<=G.LABEL_NEAR^2
local bD=near or not OF.util.asks(OF.turncoat,"sees")or OF.turncoat.sees(x,y-60,z,"qc"..tostring(e.g))if bD and OF.util.world_screen({x=x,y=y,z=z},aj)then
local bn=255*math.min(1,(G.SHOWN_FRAMES-bi)/20)
OF.util.world_label(aj.x,aj.y,e.text,0.6,e.r,e.gg,e.b,bn)end
end
end
end
if not S.open then return end
return G.render_cut()end
G.render=bg
function G.forget()S.open,S.choice,S.target,S.kind,S.team,S.side,S.sideAt=false,nil,nil,nil,false,false,nil
S.heldByRound=nil
G.hold_view(false)S.sent,S.heard,S.shown={},{},{}G.ping_forget()return true
end
function G.ready()return true
end
