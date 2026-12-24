OF=OF or{}
OF.pointpick=OF.pointpick or{}
local G=OF.pointpick
G.CONE_DEG=18
G.REACH=6000
G.HOLD_FRAMES=10
G.BODY_LIFT=90
G.CLEAR_SLACK=80
G.STICK_STEP=50
G.STICK_REST=20
G.holding=false
G.frames=0
G.aiming=false
G.list={}G.target=nil
G.stickLatch=false
local J={x=0,y=0,z=0}
local N={x=0,y=0,z=0}
function G.allowed()if OF.jail~=nil and OF.jail.active then return false end
if OF.perms==nil or type(OF.perms.can)~="function"or not OF.perms.can("panel")then
return false
end
local panel=OF.panel
if not OF.util.asks(panel,"page_is_open")or not OF.util.asks(panel,"show")then
return false
end
return panel.page_is_open("player")==true
end
local function ag()
local s=gLakituState
if s==nil or s.pos==nil or s.focus==nil then return nil end
local dx,dy,dz=s.focus.x-s.pos.x,s.focus.y-s.pos.y,s.focus.z-s.pos.z
local U=math.sqrt(dx*dx+dy*dy+dz*dz)if U<1 then return nil end
return s.pos.x,s.pos.y,s.pos.z,dx/U,dy/U,dz/U
end
function G.clear(ex,ey,ez,ak,al,am)
local vx,vy,vz=ak-ex,al-ey,am-ez
local P=OF.util.optional("collision_find_surface_on_ray",nil,ex,ey,ez,vx,vy,vz)if P==nil or P.surface==nil or P.hitPos==nil then return true end
local hx,hy,hz=P.hitPos.x-ex,P.hitPos.y-ey,P.hitPos.z-ez
local d=math.sqrt(vx*vx+vy*vy+vz*vz)return math.sqrt(hx*hx+hy*hy+hz*hz)>=d-G.CLEAR_SLACK
end
function G.candidates()
local out={}
local aa,ah,ai,lx,ly,lz=ag()
local me=gNetworkPlayers[0]if aa==nil or me==nil then return out,nil end
local X=math.cos(math.rad(G.CONE_DEG))for i=1,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[i]
local m=gMarioStates[i]if np~=nil and np.connected and m~=nil and m.pos~=nil
and np.currLevelNum==me.currLevelNum and np.currAreaIndex==me.currAreaIndex
and np.currActNum==me.currActNum
and OF.util.optional("is_player_active",1,m)~=0 then
local tx,ty,tz=m.pos.x,m.pos.y+G.BODY_LIFT,m.pos.z
local ab,ad,ae=tx-aa,ty-ah,tz-ai
local d=math.sqrt(ab*ab+ad*ad+ae*ae)if d>1 and d<=G.REACH then
local c=(ab*lx+ad*ly+ae*lz)/d
if c>=X and G.clear(aa,ah,ai,tx,ty,tz)then
J.x,J.y,J.z=tx,ty,tz
if OF.util.world_screen(J,N)then
out[#out+1]={li=i,gi=np.globalIndex,cos=c,x=N.x,y=N.y}end
end
end
end
end
table.sort(out,function(a,b)if a.x~=b.x then return a.x<b.x end
return a.gi<b.gi
end)
local best,R=nil,-2
for n,e in ipairs(out)do
if e.cos>R then best,R=n,e.cos end
end
return out,best
end
local function O(ao)for n,e in ipairs(G.list)do
if e.gi==ao then return n end
end
return nil
end
function G.refresh()
local list,best=G.candidates()G.list=list
if G.target==nil or O(G.target)==nil then
G.target=best~=nil and list[best].gi or nil
end
end
function G.walk(m)
local x=(m~=nil and m.controller~=nil)and(m.controller.stickX or 0)or 0
if math.abs(x)<G.STICK_REST then
G.stickLatch=false
return 0
end
if G.stickLatch or math.abs(x)<G.STICK_STEP then return 0 end
G.stickLatch=true
local at=G.target~=nil and O(G.target)or nil
if at==nil or#G.list==0 then return 0 end
local step=x>0 and 1 or-1
local n=((at-1+step)%#G.list)+1
G.target=G.list[n].gi
OF.sounds.ui("move",OF.sounds.MOVE)return step
end
function G.pick(gi)
local panel=OF.panel
panel.show()if not panel.open then return false end
if gi==nil or OF.util.local_from_global(gi)==nil then return false end
if not panel.page_is_open("player")then return false end
panel.selected=gi
panel.go("player")return true
end
function G.reset()G.holding,G.frames,G.aiming=false,0,false
G.list,G.target,G.stickLatch={},nil,false
end
function G.step(m,T)
local input=OF.input
if not G.holding then
if not input.pressed(T)then return false end
if not G.allowed()then return false end
G.refresh()if G.target==nil then return false end
G.holding,G.frames,G.aiming,G.stickLatch=true,0,false,false
return true
end
if input.held(T)then
G.frames=G.frames+1
if G.frames>=G.HOLD_FRAMES then G.aiming=true end
if G.aiming then
G.refresh()G.walk(m)input.claim(m,{},true)end
return true
end
local aj=G.aiming and G.target or nil
G.reset()if aj~=nil and G.allowed()then
G.pick(aj)else
OF.panel.show()end
return true
end
function G.screen_of(e)
local m=gMarioStates[e.li]if m==nil or m.pos==nil then return nil end
J.x,J.y,J.z=m.pos.x,m.pos.y+G.BODY_LIFT,m.pos.z
if not OF.util.world_screen(J,N)then return nil end
return N.x,N.y
end
function G.hud()if not G.aiming or G.target==nil then return end
if OF.util.menu_has_screen()then return end
if djui_hud_set_resolution~=nil and RESOLUTION_DJUI~=nil then
djui_hud_set_resolution(RESOLUTION_DJUI)end
OF.edgegrid.point_pick(G,G.screen_of)return
end
hook_event(HOOK_ON_HUD_RENDER,G.hud,{group="any"})
function G.ready()return type(G.step)=="function"and type(G.hud)=="function"end
